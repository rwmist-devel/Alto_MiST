# Xerox Alto for MiST, SiDi, SiDi128 and Poseidon

[Versión en español](README_es.md)

The Xerox Alto II XM, the computer of Xerox PARC (1973) that introduced the bitmapped screen, the mouse and the windows,
for the boards of the MiST family. It has 256K words of memory, two Diablo 31 disk drives of 2.5 MB, and a portrait screen of
606x808 pixels.

It is the Calypso core by Manuel Teira
([teiram/calypso-ports](https://github.com/teiram/calypso-ports/tree/master/alto), version 0.3). He wrote it from the Alto
Hardware Manual, and it runs the original microcode of Xerox.

| | Poseidon | SiDi128 | MiST | SiDi |
|---|---|---|---|---|
| FPGA | EP4CGX150 | 10CL120 | EP3C25 | EP4CE22 |
| Video | VGA 6 bits | VGA 8 bits | VGA 6 bits | VGA 6 bits |
| HDMI | – | 1920x1080 | – | – |

![The Executive with the list of files](docs/executive.png)

## Video

The picture has a dot for each pixel of the Alto. *Screen* chooses the mode that looks best in the monitor:

| Mode | Pixel clock | Frequency |
|---|---|---|
| 1440x900 (the first one) | 106.7 MHz | 60 Hz |
| 1280x1024 | 106.7 MHz | 59 Hz |
| 1152x864 | 106.7 MHz | 74 Hz |
| 1600x900 | 106.7 MHz | 59 Hz |

It needs a monitor with one of these modes in its VGA input. There is no 15 kHz mode for a television, as 808 lines do not
fit in it.

If the monitor puts the picture at one side, it took the edge of the page as the edge of the screen. Choose *White Frame* or
*Gray* in *Border*, and use the auto-adjust of the monitor.

## HDMI (SiDi128)

The SiDi128 build also drives the HDMI connector (ITE IT6613 transmitter): always 1920x1080 at 60 Hz, the mode of any
television, whatever *VGA Screen* is. The Alto has no sound.

- The timing of the picture never changes nor stops, so the TV does not lose sync with a reset or the options of the OSD.
- The ARM of the board configures the transmitter 1 to 2 s after loading the core, first for another mode and then for this
  one. The picture can take some seconds.

## Status

Compiles and meets timing on the four boards (MiST with Quartus 13.1, the others with 17.0):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Logic elements | 4,761 (19 %) | 4,722 (21 %) | 5,501 (5 %) | 4,744 (3 %) |
| M9K memory blocks | 37 of 66 | 37 of 66 | 42 of 432 | 37 of 720 |
| Worst setup / hold | 7.87 / 0.12 ns | 6.57 / 0.14 ns | 1.32 / 0.13 ns | 7.66 / 0.09 ns |

Not tested on the boards yet. In simulation the core gives the same result as the palo simulator in each microinstruction: the Executive, two disks with writes, and Galaxian.

The Ethernet interface is there because some programs need it, but it is not connected to any network.

## How to run

The core needs no ROM files. It needs a disk image, that is not included: a `.dsk` file of 2,601,648 bytes, as the ones of
[ContrAlto](https://github.com/livingcomputermuseum/ContrAlto/tree/master/Contralto/Disk) (the `.dsk44` ones are for another
drive and do not work). `allgames.dsk` is a good one to start.

1. Choose the image with *Disk Drive 0*. The Alto starts by itself, and shows the Executive after some 9 seconds.
2. Type `?` for the list of files, or the name of a program and Return to run it.

| To run | Type |
|---|---|
| A game in a `.boot` file | `bootfrom galaxian.boot` |
| Smalltalk-76 | `resume xmsmall.boot` |
| Smalltalk-80 (disk `maststlk.dsk`, about a minute) | `altost80 altost80feb8.im` |

In the commands with an arrow, leave a space at each side of it: `copy new.txt ← old.txt`. Chess waits about a minute for a
network server before it shows the board. To leave a program without an exit, choose *Reset*.

### Disks

- The programs write to the disks, and the changes go to the files on the SD card: keep a copy of the images. **Do not switch
  off the board while the LED is on.**
- *Disk Drive 1* is for a second disk. The disks can be changed with the Alto on. Choose *Reset* to start from another disk in
  the drive 0.
- The size of the images is not a multiple of 512 bytes. The firmware of the board reads the last piece since November 2026.
  With an older one, make the file bigger, 2,601,984 bytes: `truncate -s 2601984 disk.dsk`, or in Windows, as administrator,
  `fsutil file seteof disk.dsk 2601984`.

### Control Store

It chooses between two versions of the Alto II: 3K words of RAM for microcode, or 1K with a second ROM for the programs written
in Mesa. It changes with the next *Reset*. Smalltalk-80 and Othello need the 3K, and the Mesa programs run in both.

## Keyboard and mouse

The letters, numbers and symbols are in the places of a US keyboard.

| Key | Alto |
|---|---|
| ` or cursor left | ← |
| Delete | DEL |
| F10 | LF |
| Caps Lock | LOCK |
| F7, F8, F9 | Blank keys: top, middle and bottom |

The Alto uses the three buttons of the mouse. Alt works as the middle one.

## OSD

| Option | Notes |
|---|---|
| Disk Drive 0, Disk Drive 1 | `.DSK` |
| Screen, or VGA Screen in the SiDi128 | the mode of the VGA |
| Border | Gray, White Frame or Black |
| Control Store | 3K RAM, or 2K ROM + 1K RAM |
| Reset | restarts the Alto from the drive 0 |

The LED lights while a disk loads and while there are changes that are not on the SD card yet.

## Changes from the Calypso core

- HDMI output on the SiDi128: a second picture of 1920x1080 with its own reads of the frame buffer (`rtl/alto_video.sv`) and
  two clocks, 74.25 MHz for two pixels and 148.5 MHz for the pins (`rtl/alto_hdmi.sv`). `rtl/user_io_hdmi.v` is the
  `user_io.v` of mist-modules with one more bit, that asks the ARM for that mode.
- Board top (`rtl/alto_mist_top.sv`) for the four boards, chosen with a macro in each `.qsf`: 27 or 50 MHz clock, 6 or 8 bit
  VGA. A PLL gives 47.06 MHz to the Alto (47.01 from 27 MHz) and 53.33 MHz to the picture.
- The SDRAM is refreshed twice as often: the chips of these boards have 8192 rows, and the one of the Calypso 4096.
- `SDRAM_CLK` is the memory clock inverted in the DDIO register of the pin; the SDRAM controller
  (`rtl/alto_sdram.sv`) takes the read data on the falling edge and registers it on the next rising
  one, without more latency. The model of the chip in `sim/` works the same way.
- `sim/build.sh` builds a test that runs the core together with the
  [palo](https://github.com/hsnaves/palo) simulator and compares each microinstruction, the memory, the disks and the pictures.
  `sim/osd.sh` checks the timing of the VGA and the HDMI with the OSD.

## Building

```
git clone --recursive https://github.com/rwmist-devel/Alto_MiST.git
```

Each board has its project in `boards/<board>/` (`alto_<board>.qpf`):

- Poseidon, SiDi128, SiDi: Quartus Prime Lite 17.0.
- MiST: Quartus II 13.1 (the last one with Cyclone III).

The PLLs (`pll.v` of each board, and `pll_hdmi.v` in the SiDi128) and the
`.qsf` files are generated by `tools/mkall.sh`. The timing constraints are common to
every board (`boards/alto.sdc`).

GitHub Actions (`.github/workflows/build.yml`) compiles the four boards and keeps the
`.rbf` files as an artifact; a `v*` tag also creates a release.

## Credits

- **Manuel Teira (teiram)**: the core, for the Calypso.
- **Xerox PARC**: the Alto and its microcode.
- **Living Computers: Museum + Labs** ([ContrAlto](https://github.com/livingcomputermuseum/ContrAlto)) and **hsnaves**
  ([palo](https://github.com/hsnaves/palo)): the simulators that were the reference.
- **mist-devel**: mist-modules and the MiST firmware.

## Thanks

- To the **[Retro-Wiki](https://www.retrowiki.es) FPGA-dev Team**.
- To **Ron (RetroCripta)**, for his ideas and for testing the builds.

## AI assistance and resources

Parts of this port were developed with the assistance of Claude (Anthropic): code,
simulation and documentation. Access was provided by
[Advanced Computer Trading, S.L.](https://www.actsl.com), which authorised its publication.
Design decisions, integration, hardware testing and the final review were done by the author.

## License

This program is free software: you can redistribute it and/or modify it under the terms of
the GNU General Public License as published by the Free Software Foundation, either version
3 of the License, or (at your option) any later version. See [LICENSE](LICENSE).

Version 3 is needed because the mist-modules files are GPL v3 or later. The top of the Calypso
core is GPL v2 or later; its other files have no notice (calypso-ports has no LICENSE
file), and third-party files keep their own notices. The microcode of the computer, in
`rom/`, belongs to its owners.

## Disclaimer

This project is provided "as is", without warranty of any kind. In no event shall the
authors be liable for any damage arising from its use; use it at your own risk.

---

Port by Shaeon (Carlos Palmero).
