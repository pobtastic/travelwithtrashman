#!/usr/bin/env python3
# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
import sys
import os
import re
import argparse
import datetime
from collections import OrderedDict

try:
    from skoolkit.snapshot import get_snapshot
    from skoolkit import tap2sna, sna2skool
except ImportError:
    SKOOLKIT_HOME = os.environ.get('SKOOLKIT_HOME')
    if not SKOOLKIT_HOME:
        sys.stderr.write('SKOOLKIT_HOME is not set; aborting\n')
        sys.exit(1)
    if not os.path.isdir(SKOOLKIT_HOME):
        sys.stderr.write('SKOOLKIT_HOME={}; directory not found\n'.format(SKOOLKIT_HOME))
        sys.exit(1)
    sys.path.insert(0, SKOOLKIT_HOME)
    from skoolkit.snapshot import get_snapshot
    from skoolkit import tap2sna, sna2skool

TWT_HOME = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD_DIR = '{}/sources'.format(TWT_HOME)
TWT_Z80 = '{}/TravelWithTrashman.z80'.format(TWT_HOME)


LOCATIONS = 0x8E82
LOCATION_COUNT = 14
LOCATION_NAME = 0x11

# Each <xx> is an offset from the start of the location, in hex.
LOCATION = """\
@ <00> label={label}_Location
W <00>,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ <02> label={label}_MapCoordinates
  <02>,$02 Map co-ordinates.
@ <04> label={label}_Destinations_First
W <04>,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  <06>,$02 Cost: "#MONEY".
@ <08> label={label}_Destinations_Second
W <08>,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  <0A>,$02 Cost: "#MONEY".
@ <0C> label={label}_Destinations_Third
W <0C>,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  <0E>,$02 Cost: "#MONEY".
@ <10> label={label}_State
  <10>,$01 State: #STATE(#PEEK(#PC)).
@ <11> label={label}_Name"""

# London is the first location, and doesn't have a sub-game.
LONDON = """\
@ <00> label=London_Location
D <00> Every location in the game, with the places which can be reached from it
. and what each flight costs.
N <00> Location #N$01: London (not a "real" location).
W <00>,$02 Data: #N((#PEEK(#PC+$01)*$0100)+#PEEK(#PC),$04,$04) (not a level).
"""

# Each <xx> is an offset from the start of the sub-game data, in hex. A pointer
# which is zero is marked as not being used, wherever there is an {unused_xx}.
SUBGAME = """\
b <00> Sub-Game Data: {name}
@ <00> label={label}_Data
D <00> #PUSHS #UDGTABLE {{ #LOCATION(${location:04X})({image}) }} UDGTABLE# #POPS
W <00>,$02 Tile map: #R${tile_map:04X}.
W <02>,$02 Tile graphics: #R${tiles:04X}.
W <04>,$02 Attribute map: #R${attribute_map:04X}.
W <06>,$02 Palette: #R${palette:04X}.
  <08>,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W <09>,$02 Collision map: #R${collision_map:04X}.
W <0B>,$02 Rubbish sprite.
@ <0D> label={label}_SubGame
W <0D>,$02 Location subgame routine.
@ <0F> label={label}_SetUp
W <0F>,$02 Initialisation routine.
W <11>,$02 Trashman's starting position.
W <13>,$02 Message for bumping into someone.
  <15>,$02 Running costs (in BCD).
  <17>,$02 Cash earned for each piece of rubbish (in BCD).
  <19>,$03 Points earned for each piece of rubbish (in BCD).
  <1C>,$02 Fine for bumping into someone (in BCD).
  <1E>,$01 Number of pieces of rubbish.
W <1F>,$02 First character.
W <21>,$02 Character sprites{unused_21}.
W <23>,$02 Falling rubbish{unused_23}.
W <25>,$02 Falling rubbish sprites{unused_25}.
W <27>,$02 First position where falling rubbish can land{unused_27}.
  <29>,$01 Mask for the random delay between falling rubbish.
  <2A>,$01 Attribute for Trashman.
  <2B>,$01 Number of frames between moves for Trashman.
"""


def set_addresses(template, start):
    return re.sub('<([0-9A-F]{2})>',
                  lambda m: '${:04X}'.format(start + int(m.group(1), 16)),
                  template)


class TravelWithTrashman:
    def __init__(self, snapshot):
        self.snapshot = snapshot

    def get_address(self, address):
        return (self.snapshot[address + 0x01] * 0x100) + self.snapshot[address]

    def read_locations(self):
        """Return the address, name and name length of each location."""
        locations = []
        addr = LOCATIONS
        for _ in range(LOCATION_COUNT):
            start = addr
            addr += LOCATION_NAME
            # Bit 7 is set on the last character of the name.
            while self.snapshot[addr] < 0x80:
                addr += 0x01
            addr += 0x01
            name = ''.join(
                chr(b & 0x7F) for b in self.snapshot[start + LOCATION_NAME:addr])
            locations.append(
                (start, name.strip(), addr - start - LOCATION_NAME))
        return locations

    def get_locations(self):
        lines = [f'b ${LOCATIONS:04X} Table: Locations']
        for number, (start, name, length) in enumerate(self.read_locations(), 1):
            entry = LOCATION.format(label=name.replace(' ', ''))
            if number == 1:
                entry = LONDON + entry.split('\n', 2)[2]
            else:
                lines.append(f'N ${start:04X} Location #N${number:02X}: {name}.')
            lines.append(set_addresses(entry, start))
            image = name.replace(' ', '-').lower()
            text = (f'T ${start + LOCATION_NAME:04X},${length:02X},'
                    f'${length - 1:02X}:$01')
            font = f'#FONT#($F840,attr=$4E,chars=0(#STR(#PC)))(location-{image})'
            separator = ' ' if len(text) + len(font) < 80 else '\n. '
            lines.append(text + separator + font)
        return '\n'.join(lines) + '\n'

    def get_location_data(self):
        blocks = []
        # Skip London, as it doesn't have a sub-game.
        for location, name, _ in self.read_locations()[1:]:
            start = self.get_address(location)
            unused = {
                f'unused_{offset:02X}':
                    '' if self.get_address(start + offset) else ' (not used)'
                for offset in (0x21, 0x23, 0x25, 0x27)
            }
            blocks.append((start, set_addresses(SUBGAME, start).format(
                name=name,
                label=name.replace(' ', ''),
                image=name.replace(' ', '-').lower(),
                location=location,
                tile_map=self.get_address(start),
                tiles=self.get_address(start + 0x02),
                attribute_map=self.get_address(start + 0x04),
                palette=self.get_address(start + 0x06),
                collision_map=self.get_address(start + 0x09),
                **unused)))
        return '\n'.join(block for _, block in sorted(blocks))

    def get_source_code_data(self):
        lines = []
        addr = 0x7800
        start = 0x7800
        end = 0x8000
        count = 0x00
        now = datetime.datetime.now()

        lines.append(f'; Copyright New Generation Software 1984, {now.strftime("%Y")} ArcadeGeek LTD.')
        lines.append('; NOTE: Disassembly is Work-In-Progress.')
        lines.append('; Label naming is loosely based on Action_ActionName_SubAction e.g. Print_HighScore_Loop.')
        lines.append('')
        lines.append(f't ${addr:04X} Source Code Remnants')
        lines.append(f'@ ${addr:04X} label=SourceCode_Remnants')
        lines.append(f'D ${addr:04X} Lines of source code, left in memory from when the game was written. The')
        lines.append(". game doesn't use them, and writes over them while it runs.")

        while addr < end:
            if self.snapshot[addr] == 0x0D:
                lines.append(f'  ${start:04X},${count:02X} "#STR(#PC,$04,${count:02X})".')
                lines.append(f'B ${addr:04X},$01 Newline.')
                start = addr + 0x01
                count = 0x00
            else:
                count+=0x01
            addr+=0x01

        # The last line is cut short, so it has no newline.
        if count:
            lines.append(f'  ${start:04X},${count:02X} "#STR(#PC,$04,${count:02X})".')

        lines.append('')
        lines.append('i $8000')

        return '\n'.join(lines) + '\n'

def run(subcommand):
    if not os.path.isdir(BUILD_DIR):
        os.mkdir(BUILD_DIR)
    if not os.path.isfile(TWT_Z80):
        tap2sna.main(('-d', BUILD_DIR, '@{}/twt.t2s'.format(TWT_HOME)))
    twt = TravelWithTrashman(get_snapshot(TWT_Z80))
    ctlfile = '{}/{}.ctl'.format(BUILD_DIR, subcommand)
    with open(ctlfile, 'wt') as f:
        f.write(getattr(twt, methods[subcommand][0])())

###############################################################################
# Begin
###############################################################################
methods = OrderedDict((
    ('locations', ('get_locations', 'Table: Locations')),
    ('location_data', ('get_location_data', 'Location Data')),
    ('source_code', ('get_source_code_data', 'Source Code Remnants'))
))
subcommands = '\n'.join('  {} - {}'.format(k, v[1]) for k, v in methods.items())
parser = argparse.ArgumentParser(
    usage='%(prog)s SUBCOMMAND',
    description="Produce a skool file snippet for \"Travel With Trashman\". SUBCOMMAND must be one of:\n\n{}".format(
        subcommands),
    formatter_class=argparse.RawTextHelpFormatter,
    add_help=False
)
parser.add_argument('subcommand', help=argparse.SUPPRESS, nargs='?')
namespace, unknown_args = parser.parse_known_args()
if unknown_args or namespace.subcommand not in methods:
    parser.exit(2, parser.format_help())
run(namespace.subcommand)
