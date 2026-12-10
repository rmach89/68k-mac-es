#!/usr/bin/env python3
"""Game-list details for the "Mac OS" entry of 68k Macintosh. Fills only
fields that are empty, so your own edits (and art you set) are kept."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mobygames as m  # noqa: E402

FIELDS = (
    ("name", "Mac OS Desktop"),
    # ES sorts by sortname when there is one: "!" comes before any letter or
    # number, so the desktop stays at the top of 68k Macintosh
    ("sortname", "!Mac OS Desktop"),
    ("desc", "The classic Mac OS of the 68k Macintosh era, as it ran on Apple's Quadra "
             "and Centris computers with Motorola 68040 processors. This 68k Macintosh runs "
             "whichever version you installed, from System 7.5.3 (1996) to Mac OS 8.1 (1998), "
             "the last release for 68k Macs. Picking it starts the Mac OS desktop: install and "
             "run programs, move files through the Unix disk, then choose Special > Shut Down "
             "to return to EmulationStation."),
    ("developer", "Apple Computer"),
    ("publisher", "Apple Computer"),
    ("releasedate", "19910513T000000"),
    ("genre", "Operating System"),
    ("players", "1"),
    ("lang", "en"),
    # the Mac OS 8.1 box (copied into images/ by install.sh)
    ("image", "./images/Mac OS-box3d.png"),
    ("boxart", "./images/Mac OS-box3d.png"),
    ("thumbnail", "./images/Mac OS-box3d.png"),
)


def main():
    force = "--force" in sys.argv
    tree = m.load_gamelist()
    game = m.entry_for(tree, "Mac OS.68k")
    for tag, value in FIELDS:
        m.set_field(game, tag, value, force)
    m.save_gamelist(tree)


if __name__ == "__main__":
    main()
