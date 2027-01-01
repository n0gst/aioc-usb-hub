# 3D-printable case

The case comes in two parts that meet at the top surface of the PCB. Four M3 screws go up through the base and the PCB into bosses in the lid, so they clamp all three together.

| File | What it is |
|---|---|
| `aioc_hub_case_base.stl` | Base: floor, standoffs and lower walls. Print it as oriented, floor down. |
| `aioc_hub_case_lid.stl` | Lid: already flipped top-down for printing, so the flat top is on the bed. |
| `aioc_hub_case.scad` | Parametric OpenSCAD source. All dimensions are variables at the top of the file. |

Outside size: 98.5 x 64.4 x 22.6 mm.

## Openings

* **Left wall, USB-C input:** a 12.5 x 7 mm opening, sized to fit the cable's plastic plug body.
* **Top wall, USB 3 and USB 4:** two 15.5 x 9 mm openings for USB-A plugs.
* **Right wall, opposite the USB-C input:** three 6.5 mm round cable holes centred on the seam between base and lid. Each half of a hole is a notch in one part, so you can lay the cables in before closing the case. The lid labels them, from front to back:
  * **RADIO**, beside the AIOC radio pads
  * **AUX**, a spare hole
  * **UART**, beside the CP2102 pads
* **Lid top:** 2.2 mm light windows over the power LED, the AIOC status LEDs and the CP2102 LED. The lid also has engraved labels.

## Printing

* Material: PLA or PETG.
* Layer height: 0.2 mm.
* Walls: 3 perimeters.
* Infill: 20 %.
* Supports: none needed.
* The base and lid have a 1.6 mm alignment lip with 0.2 mm of clearance. If your printer runs tight, raise `fit` in the .scad file.

## Hardware

* **Screws:** 4 x M3 x 14 or M3 x 16 pan-head screws. Thread-forming screws are best. The heads sit in 6.5 mm counterbores under the base.
* **Heat-set inserts (optional):** change the lid pilot-hole diameter from 2.6 to 4.0 mm in the .scad file. Then use M3 x 4 mm inserts and machine screws.
* **Feet:** optional stick-on rubber feet.

## Assembly

1. Solder the radio and UART wires to their pads.
2. Set the PCB on the base standoffs.
3. Lay the cables in the half-notches on the right wall. A small zip-tie around each cable just inside the wall helps with strain relief.
4. Put the lid on and screw everything together from below.

## Things to check

* The USB-A openings assume a socket about 7 mm tall, the usual size. If your sockets are taller, increase `headroom` in the .scad file.
* The cable holes are sized for a 3.5 mm audio cable or a small wire bundle. Change `cable_d` and `cable_y` to resize or move them.
