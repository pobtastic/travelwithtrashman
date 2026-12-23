# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
"""HtmlWriter for Travel With Trashman.

Title-case headers on the game index, and working links between the hexadecimal
and decimal versions of the "Source Code Remnants" page.
"""

from skoolkit.skoolhtml import HtmlWriter, T_LAYOUT


class TravelWithTrashmanHtmlWriter(HtmlWriter):
    def init_page(self, skoolkit, game):
        # SkoolKit's tools/publish.py sets 'Path', but it only converts the
        # address in the file name for the pages of the main disassembly.
        HtmlWriter.init_page(self, skoolkit, game)
        if 'Path' in skoolkit and skoolkit['page_id'].startswith('sourcecode-Asm'):
            folder, name = skoolkit['Path'].rsplit('/', 1)
            address = name[:-len('.html')]
            if game['alt_base'] == 'decimal':
                address = str(int(address, 16))
            else:
                address = '{:04X}'.format(int(address))
            skoolkit['Path'] = '{}/{}.html'.format(folder, address)

    def format_template(self, name, fields):
        if name == T_LAYOUT and self._get_page_id() == 'GameIndex':
            for section in fields['sections']:
                if section['header'] == 'Other code':
                    section['header'] = 'Other Code'
        return HtmlWriter.format_template(self, name, fields)
