# AIOC USB Hub

**Status: design complete, not yet built.** The board is fully routed and the fabrication files are ready, but no prototype has been made or tested yet. Treat it as untested until a build report appears here.

![Board, front](docs/pcb_front.png)

This board puts the AIOC (All-In-One-Cable) ham-radio interface and a CP2102 USB-to-UART bridge behind a CH334F 4-port USB 2.0 hub. One USB-C cable to a computer or phone gives you three devices: the AIOC sound card, serial port and HID PTT, plus a separate CP2102 serial port. The two leftover hub ports are full-size USB-A sockets on the top edge, so other devices can plug straight in.

The project is in KiCad 7 format and opens in KiCad 7, 8 and 9.

## Files

| Path | Contents |
|---|---|
| `aioc-cp2102-hub.kicad_pro` | The project file. Open this one. |
| `aioc-cp2102-hub.kicad_sch` | Root sheet: upstream USB-C, ESD, CH334F hub, spare USB-A ports 3 and 4 |
| `aioc.kicad_sch` | AIOC circuit (hub port 3). It is the original AIOC v1.2 schematic, changed as described below. |
| `cp2102.kicad_sch` | CP2102 USB-UART circuit (hub port 4) |
| `aioc-cp2102-hub.kicad_pcb` | 92 x 59 mm, 2-layer, 1.6 mm board. Fully routed, with GND pours on both layers. |
| `lib/` | Project libraries: AIOC symbols and footprints, the CH334F and CP2102 symbols, and the labeled solder-pad footprints |
| `fab/` | **Everything for ordering:** the Gerber + drill zip for JLCPCB, the BOM and CPL files for assembly, the schematic PDF and a STEP model of the board. See "Ordering" below. |
| `jlcpcb/BOM-JLCPCB.csv`, `CPL-JLCPCB.csv` | The same BOM and placement files as in `fab/` |
| `docs/` | Schematic PDF, board renders, DRC report |
| `case/` | 3D-printable two-part enclosure: STL files and the parametric OpenSCAD source. See `case/README.md`. |

## Architecture

```
USB-C (J101) -- USBLC6 ESD -- CH334F hub (U101, 12 MHz crystal Y101)
                                 |- Port 1 -> PTC + ESD              -> J104 USB-A socket "USB 3"
                                 |- Port 2 -> PTC + ESD              -> J105 USB-A socket "USB 4"
                                 |- Port 3 -> AIOC (STM32F373)       -> J3   radio pads
                                 '- Port 4 -> CP2102                 -> J201 UART pads
```

The hub ports are assigned this way so that no data lines cross on the board. The CH334F's port 1 and 2 pins face the USB-A sockets, and its port 3 and 4 pins face the AIOC and the CP2102. All four ports work the same, so the numbering doesn't matter to the computer.

Everything runs from USB 5 V (bus powered, PSELF pulled low). The AIOC keeps its MIC5330 regulators. The CH334F and the CP2102 each use their own internal 3.3 V regulator. Those two 3.3 V rails are deliberately kept as separate nets (`HUB_3V3`, `CP_3V3`) and are never tied to the AIOC `+3V3` rail.

## Solder pads

All pads are 1.9 mm through-hole pads with 1.0 mm drills on a 2.54 mm pitch. A wire up to about 20 AWG fits, and so does a standard pin header. Pad 1 is square. Every pad is labeled on both the top and bottom silkscreen.

**J3, AIOC RADIO:** `GND  MIC  SPK  PTT1  PTT2  TX  RX`

* MIC: audio out to the radio's mic input
* SPK: audio in from the radio's speaker output
* PTT1, PTT2: open-collector PTT outputs
* TX: serial data from the radio. RX: serial data to the radio.
* Kenwood K1 wiring is also printed on the back silkscreen:
  * 2.5 mm plug: T = SPK, R = TX, S = GND
  * 3.5 mm plug: T = PTT2, R = MIC, S = PTT1 and RX joined. The original AIOC joined these two with a split pad.

**J201, CP2102 UART:** `GND  5V  3V3  TXD  RXD  DTR  RTS  CTS  DSR`

* TXD is the CP2102 output. Connect it to the target's RX. RXD is the input.
* DTR, RTS, CTS and DSR are 3.3 V, active-low modem lines. DTR and RTS are what ESP32 and Arduino auto-reset circuits use.
* 3V3 comes from the CP2102's internal regulator, 100 mA maximum in total.
* 5V is USB 5 V through a 500 mA PTC fuse (F201).

## Spare USB ports (J104 "USB 3", J105 "USB 4")

These are right-angle, through-hole USB-A sockets on the top edge of the board. Devices plug straight into them. Each port is a full USB 2.0 downstream port with its own 500 mA PTC fuse, a 22 uF bulk capacitor and USBLC6-2SC6 ESD protection.

* **Footprint:** KiCad `Connector_USB:USB_A_Molex_67643_Horizontal`. That is the standard USB-A right-angle layout: signal pins 2.5 / 2.0 / 2.5 mm apart and two shell tabs 13.14 mm apart. The socket flange sits flush with the board edge.
* **Part:** Molex 67643-2910, or any standard 90-degree through-hole USB-A female socket with the same pin layout. Check the datasheet of any substitute against the footprint before ordering.
* **Assembly:** the sockets are not in the JLCPCB BOM. Solder them by hand, or add them as JLCPCB through-hole assembly parts. JLCPCB's C2344 (Jing Extension 902-131A1021D10100) is a likely match, but its pin layout has not been checked against the footprint.
* **Current:** both sockets share the single upstream USB connection. A typical USB 2.0 host port gives 500 mA for the whole board, so power-hungry devices need a powered host port or charger.

## Changes to the original AIOC

* The AIOC's own USB-C connector (J1) and its CC resistors (R6, R7) were removed. VBUS, USB-DP and USB-DN now come in from hub port 3 through hierarchical pins.
* The K1-plug contact pads and the plug-specific board outline were replaced by the labeled pad row J3.
* The tooling holes H1 and H2 were removed. The new board has M3 mounting holes H101 to H104: three at the corners, and H101 on the left edge, below the USB-A sockets.
* Everything else is unchanged: the circuit, reference designators, footprints, LCSC numbers and layout. The SWD header J2 is kept for firmware flashing. The AIOC firmware should work unmodified, because the MCU's USB connection simply moves behind the hub.

## Routing

The board is fully routed. The original AIOC routing is kept as it was, and the rest was routed with Freerouting. A few connections were placed by hand:
* the cross-over joins under the USB-C connector, which link both rows of D+ and D- contacts so the plug works either way up
* ground connections at the three ESD chips

Ground is a pour on both layers, tied together with about 120 stitching vias.

Design rules: 0.2 mm minimum track width and clearance, 0.6 / 0.3 mm vias, 1.6 mm FR-4. These are well within JLCPCB's standard 2-layer process.

**DRC results** (`docs/drc_report.txt`): 0 unconnected items, and no clearance or short-circuit errors. The warnings that remain are cosmetic or inherited from the original AIOC design:
* **Hole clearance (8):** inside the USB-C footprint's own layout (its plastic locating holes sit close to the contacts). This matches the original AIOC board.
* **Courtyard overlaps (2):** R12, R13 and Q1, from the original AIOC layout.
* **Silkscreen (about 30):** silkscreen trimmed at solder-mask openings and the board edge, the USB-A outlines that run past the edge, and the AIOC's original 0.4 mm back-side text. JLCPCB trims or ignores these automatically.
* **Small things:** 4 tiny unused stubs of the original AIOC traces, and one GND pin on the SWD header with a single thermal spoke.
* **Library-not-found warnings:** these appear only because the standard KiCad libraries weren't installed on the machine that ran the check. They go away on a normal KiCad install.

**USB signal quality:** USB 2.0 needs 90 ohm differential pairs, which a 2-layer 1.6 mm board can't fully match. The data lines are kept short and each pair runs together, which works fine in practice:
* The upstream link is about 15 mm.
* The AIOC and CP2102 run at 12 Mbit/s, which is very tolerant.

## Ordering from JLCPCB

1. **Upload the Gerbers:** upload `fab/aioc-cp2102-hub-gerbers-JLCPCB.zip`. The defaults are fine: 2 layers, 1.6 mm, HASL or ENIG, any colour.
2. **Turn on PCB Assembly:** choose top side, then upload `fab/BOM-JLCPCB.csv` and `fab/CPL-JLCPCB.csv`.
3. **Check the placement preview carefully.** Rotation conventions differ between KiCad footprints and JLCPCB's part models. Fix any part shown turned 90 or 180 degrees, especially:
   * U101 (CH334F) and U201 (CP2102), where the pin-1 dot should line up with the silkscreen marker
   * U1, U2 and the SOT-23-6 ESD chips
   * Y1 and Y101 (crystals)
   * J101 (USB-C)
4. **Hand-solder after the boards arrive:**
   * the two USB-A sockets (J104, J105)
   * optionally, a 1.27 mm 7-pin header at J2 for SWD flashing of the AIOC
   * your radio and UART wires on the labeled pads
5. **Flash the AIOC firmware** from https://github.com/skuep/AIOC using its DFU bootloader. To enter the bootloader, bridge the bootloader pins on J2 (marked BLD on the back) while plugging in. The AIOC README has the full procedure.

## Before ordering, please check

* **Open the project in KiCad and run ERC and DRC once.** In version 7, KiCad's command-line tools cannot run ERC. The netlist was checked by script, and the board was confirmed to match the schematic net for net. Running "Update PCB from Schematic" (F8) should report no changes.
* **CH334F exposed pad:** the footprint uses a 4x4 mm QFN-24 with a 2.6 mm exposed pad. Check this against the WCH datasheet. The CH334F has internal crystal load capacitors, so C105 and C106 are left unpopulated (DNP).
* **CP2102 vs CP2102N:** Silicon Labs recommends the CP2102N for new designs. This board uses the original CP2102-GMR (LCSC C6568).

## Credits and license

Made by N0GST (https://n0gst.com).

The AIOC is by Simon Kueppers, https://github.com/skuep/AIOC, MIT License. The whole project is released under the MIT License (see LICENSE). The AIOC portions keep Simon Kueppers' copyright and license (LICENSE-AIOC.md), and the back silkscreen credits the original design. The CP2102 section was drawn from the Silicon Labs CP2102 datasheet.
