# 68k Mac for Batocera

Classic 68k Macintosh games on Batocera (x86_64, version 40 or newer), powered by [Basilisk II](https://github.com/kanjitalk755/macemu). It emulates a Quadra-class Mac (Motorola 68040) running System 7.5.3 up to Mac OS 8.1, and adds two systems to EmulationStation:

- **68k Macintosh** (`/userdata/roms/mac68k`): your games, ready to play.
- **68k Macintosh Install** (`/userdata/roms/mac68kinstall`): drop games in here to add them. It works like Batocera's Windows installers.

It is separate from [Power Mac (SheepShaver)](https://github.com/rmach89/Powerpc-bato). It has its own emulator, folders, saves and Macintosh HD, and the two can be installed side by side.

## Which games run

The 68k era: **roughly 1988 to 1997**.

| Years | Games | Runs here? |
|---|---|---|
| 1984-1987 | Early black-and-white games for the Mac 128K/512K/Plus/SE (Dark Castle, Shufflepuck Café, the first Uninvited/Déjà Vu) | **Some.** Many work in black-and-white mode under System 7. Games that rely on the original 24-bit Mac Plus hardware or need System 6 won't. Use Mini vMac (Batocera's *Macintosh* system) for those. |
| **1988-1994** | **The core 68k color era**: Mac II, LC, Quadra and Centris games (Prince of Persia, Lemmings, Spectre, SimCity 2000, Myst, Marathon, Warcraft...) | **Yes.** This is what Basilisk II is made for. |
| 1994-1997 | "Fat" games with both 68k and PowerPC code (Marathon 2, Doom II, Warcraft II...) | **Yes.** They run their 68k code here. |
| 1996-1998 | Late games that still had a 68k version (Escape Velocity, Marathon Infinity...), many needing System 7.5-8.1 and a fast 68040 | **Mostly.** The JIT makes this Mac much faster than a real Quadra. |
| 1997 on | PowerPC-only games (Bugdom, Nanosaur, Diablo, Unreal, Quake III...) | **No.** Use SheepShaver / Power Mac for those. The installer skips PowerPC-only programs on a disc. |

Rule of thumb: if the box says it runs on a **68030 or 68040 Mac**, or on **System 7**, it runs here. If it says **"PowerPC required"**, it doesn't.

## Install

In SSH or Xterm:

```bash
curl -L https://github.com/rmach89/68k-mac-es/raw/main/install.sh | bash
```

Optional settings for the install command:
- `BASILISK_ROM=/path/or/link`: your 68k Mac ROM file.
- `BASILISK_OS=/path/or/link`: your Mac OS install CD (or floppy) image.
- `BASILISK_MOBY_KEY=...`: your MobyGames API key, for the scraper.

To uninstall, use **F1 > Applications > 68k Mac Uninstall**, or run `bash /userdata/system/add-ons/basilisk/uninstall.sh`. Your games, saves and Mac OS disk are kept.

## 1. Set up Mac OS (once)

You need two things of your own, both in `/userdata/bios/basilisk/` (see the `info.txt` there):

1. **A 68k Mac ROM** file, any name. A **Quadra 650** (or 610/800) ROM, 1 MB, works best. Quadra 700/900/950, Centris, LC 475 and IIci ROMs also work. Mac Plus, SE, Classic and Mac II/IIx/SE30 ROMs don't (they aren't "32-bit clean"). Neither do PowerPC "Mac OS ROM" files. The add-on checks the file and says what's wrong with it.
2. **A Mac OS install image**: System 7.5.3, 7.6.1, Mac OS 8.0 or 8.1. Either a CD image (`.iso` `.toast` `.cdr` `.img` `.dmg`), or a complete set of install floppy images (`.image` `.img` `.dsk`). Put every disk of the set there.

Then open **F1 > Applications > 68k Mac**. The add-on creates a formatted 2 GB Macintosh HD and starts up from your install media. Basilisk II opens the installer and answers its dialogs. Mac OS shuts down back to ES when it is done (5-15 minutes). If it gets stuck, finish by hand: run the installer, pick Macintosh HD, click Install, then Special > Shut Down. (ES option *Automatic Mac OS install* turns this off.)

Mac OS 8.1 is the newest that runs on a 68k Mac and works best with late games. System 7.5.3 is lighter and fine for older ones.

## 2. Add games

Copy a game into `/userdata/roms/mac68kinstall`, refresh the game list, and pick it in **68k Macintosh Install**. The `info.txt` in each folder explains this too.

| You drop in | What happens |
|---|---|
| A ready-made game disk (`.dsk` `.hfv` `.hda`) or a game floppy (`.image` `.img`) | Added to 68k Macintosh instantly. Nothing boots. Disk Copy 4.2 `.image` files are converted automatically. |
| A CD whose game runs from the CD (`.iso` `.toast` `.cdr` `.img` `.dmg`) | Added instantly. Nothing boots. |
| A CD or floppy with an installer | Mac OS starts and **opens the installer for you**. Click through it; it installs on Macintosh HD. When the installer quits, Mac OS **shuts down by itself** and you're back in ES with the game in 68k Macintosh. |
| An installer on several floppies | Name them alike (`Lemmings Disk 1.image`, `Lemmings Disk 2.image`...) and pick disk 1. Every disk of the set is in the Mac at once, so the installer finds each one without asking you to swap. |
| A CD rip (`.cue` + `.bin`) | Mac OS starts with the CD. Install the game, then Special > Shut Down. |
| An archive (`.sit` `.hqx` `.sea` `.cpt`, MacBinary `.bin`) | Copied onto Macintosh HD. Mac OS starts, StuffIt Expander unpacks it and Mac OS shuts down by itself. If it held an installer, that opens next. (StuffIt Expander comes with Mac OS 7.6 to 8.1. On System 7.5.3, unpack it yourself or install Expander first.) |

Keep the CD images in the Install folder, because games that check for their CD use them.

## 3. Play

Pick a game in **68k Macintosh**. Mac OS boots, **opens the game by itself**, and when you quit the game, **shuts down and returns to ES**.

**Controller:**
- Left stick = mouse, A = click, D-pad and right stick = arrow keys, B = Return, X = Space, Y = Cmd+period, Start = Esc, Select = Tab.
- L1/R1/L2/R2 = Cmd/Option/Ctrl/Shift.
- **Hotkey+Select** shuts Mac OS down cleanly (and closes Basilisk II anyway after 20 s if Mac OS doesn't respond). **Hotkey+Start** and **Alt+F4** quit at once, even when Mac OS is stuck. Ctrl+Esc on a keyboard works too.

**Settings** (per system or per game in ES):
- RAM (128 MB by default)
- Mac screen resolution (640×480 by default, what most 68k games were made for)
- **Colors** (256 by default, which most 68k games need)
- **Mac model** (Quadra 900 or IIci; Auto picks by your ROM)
- Integer scaling
- Return to ES when the game quits
- JIT
- Sound, sound buffer and audio driver
- Idle wait
- Boot from CD

A game that complains about the number of colors usually wants 256 or thousands. Set **Colors** for that game in ES.

## Shared folder

`/userdata/saves/mac68k/shared` appears in Mac OS as the **Unix** disk. Use it to move files in and out (over the network share, SSH or a USB drive), for example to copy a game, a patch or a saved game onto Macintosh HD.

## Art

**F1 > 68k Mac Scraper** (and every newly added game, automatically) tries Mac art from every source. Art from another system's release (steps 6 and 7) is only used when you run the scraper yourself and answer yes; it lists the games first:

1. **LaunchBox Games Database**, Mac list (free, no account)
2. **MobyGames**, Mac releases (free API key)
3. **IGDB**, Mac releases (free Twitch app: Client ID + Client Secret from dev.twitch.tv)
4. **Macintosh Garden** (no key)
5. **SteamGridDB**: covers for games still without one, and logos and backgrounds (free API key)
6. **LaunchBox**, other platforms (DOS, Amiga, Windows...), if you say yes
7. **IGDB**, other platforms, if you say yes

Sources that need a key ask for it once when the scraper runs in its window, check it, and keep it (asked again only if the service rejects it; `scrape --new-key` to change them). A source without a key is skipped. Each game gets its front cover, a 3D box, back cover, screenshot, background, logo and details where the source has them.

## Where things live

| Path | What |
|---|---|
| `/userdata/roms/mac68k/` | Your games (`.68k` files) and `Mac OS.68k` (the desktop) |
| `/userdata/roms/mac68kinstall/` | Game CDs, floppies, disks and archives to add |
| `/userdata/saves/mac68k/System.dsk` | Macintosh HD (2 GB, HFS): Mac OS, installed games and their saves |
| `/userdata/saves/mac68k/games/` | Ready-made game disks and floppies, with their saves |
| `/userdata/saves/mac68k/shared/` | The Mac's **Unix** disk, for moving files in and out |
| `/userdata/saves/mac68k/xpram` | The Mac's PRAM (startup disk, sound volume, monitor settings) |
| `/userdata/bios/basilisk/` | Your 68k Mac ROM and Mac OS install images |
| `/userdata/system/add-ons/basilisk/` | The emulator and the add-on's tools |
| `/userdata/system/services/basilisk` | Service that links the add-on into Batocera at every boot. No batocera-save-overlay. |

## How it's built

- `basilisk/extra/BasiliskII` is Basilisk II 1.1, built for x86_64 with SDL2, the JIT compiler and BIN/CUE support. It comes from [kanjitalk755/macemu](https://github.com/kanjitalk755/macemu) commit `cd4d150`, with `batocera.patch`, the same changes as the Power Mac add-on:
  - **Clean shutdown on a signal** (Hotkey+Select).
  - **Shutdown when a given program quits.** It watches Mac OS's current-program name in memory; this is how games and installers return you to ES.
  - **Automatic Mac OS install** and the **game mode** splash screen.
- Rebuild it with `basilisk/extra/build-basilisk.sh`. It's GPL-2.0; see `basilisk/extra/COPYING`.
- To open a game at startup, `macimage.py` writes a Mac alias into Macintosh HD's Startup Items. It edits the disk with an undo log and rolls back if a change doesn't check out.

## Floppy with a question mark

The Mac found no disk it can start from. Run:

    python3 /userdata/system/add-ons/basilisk/macimage.py info /userdata/saves/mac68k/System.dsk

The "startup check" at the end says what is wrong. The launcher repairs the two
common cases by itself before each start: a System Folder that isn't blessed, and
missing boot blocks (copied back from the disk's own System file).

A blinking question mark right after setup usually means the install media didn't
start up. Check that the CD image or the first install floppy is a bootable Mac
OS disk.
