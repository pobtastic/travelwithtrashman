Travel With Trashman disassembly
================================

A disassembly of the [Spectrum](https://en.wikipedia.org/wiki/ZX_Spectrum)
version of
[Travel With Trashman](https://en.wikipedia.org/wiki/Trashman_(video_game)),
created using [SkoolKit](https://skoolkit.ca).

Decide which number base you prefer and then click the corresponding link below
to browse the latest release:

* [Travel With Trashman disassembly](https://pobtastic.github.io/travelwithtrashman/) (hexadecimal; mirror [here](https://skoolkit.arcadegeek.co.uk/twt/))
* [Travel With Trashman disassembly](https://pobtastic.github.io/travelwithtrashman/dec/) (decimal; mirror [here](https://skoolkit.arcadegeek.co.uk/twt/dec/))

To build the current development version of the disassembly, first obtain
[SkoolKit](https://github.com/skoolkid/skoolkit). Then:

    $ skool2html.py -H sources/twt.skool

This builds the hexadecimal version. For decimal, use `-D` instead of `-H`.

To build an assembly language source file that can be fed to an assembler:

    $ skool2asm.py -H sources/twt.skool > twt.asm

Disclaimer
----------

You will need to own the original game in order to disassemble the game code.

1984 [New Generation Software](https://en.wikipedia.org/wiki/New_Generation_Software)
