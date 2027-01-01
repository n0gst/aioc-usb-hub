// 3D-printable two-part case for the AIOC + CP2102 USB hub board.
// Coordinates: case X = board X - 100, case Y = 119 - board Y (KiCad mm), Z up.
// Board outline = 92 x 59 mm, origin at the board's lower-left corner.
// Seam = top surface of the PCB. Base = floor + standoffs + lower walls;
// Lid = upper walls + top with screw bosses. Four M3 screws go up from the
// bottom through base, PCB and into the lid bosses, clamping everything.
//
// Render one part:  openscad -D 'part="base"' -o base.stl aioc_hub_case.scad
//                    openscad -D 'part="lid"'  -o lid.stl  aioc_hub_case.scad
//                    part="assembly" shows both parts in place.

part = "assembly";            // "base" | "lid" | "assembly" | "exploded"
$fn = 48;

// ---------------- board
bw = 92;  bh = 59;  pcb_t = 1.6;
holes = [[3.5, 40.0], [88.5, 55.5], [3.5, 3.5], [88.5, 3.5]];   // H101..H104

// ---------------- case parameters
wall      = 2.2;
floor_t   = 2.4;
standoff  = 5.0;     // space under PCB (THT leads, wire tails)
headroom  = 10.0;    // space above PCB (USB-A sockets are ~7 mm tall)
top_t     = 2.0;
gap       = 0.5;     // PCB edge to inner wall
gap_left  = 1.6;     // USB-C receptacle overhangs the left board edge
r_out     = 3.0;     // outer corner radius
lip_h     = 1.6;     // alignment lip height (base) / recess depth (lid)
lip_t     = 1.0;
fit       = 0.2;     // lip clearance

zs   = floor_t + standoff + pcb_t;          // seam height = PCB top surface
ztop = zs + headroom + top_t;               // overall height

// inner cavity (board coords)
ix0 = -gap_left; iy0 = -gap; ix1 = bw + gap; iy1 = bh + gap;
ox0 = ix0 - wall; oy0 = iy0 - wall; ox1 = ix1 + wall; oy1 = iy1 + wall;

// ---------------- openings
usbc_y = 119 - 92.0;                // USB-C (J101) centre, left wall
usba_x = [114.1 - 100, 131.5 - 100];  // USB-A sockets J104 / J105, top wall
cable_y = [12.0, 29.5, 47.0];       // radio / spare / UART cable notches, right wall
cable_d = 6.5;                      // cable notch diameter (centred on the seam)

leds = [[7.0, 10.5, "PWR"], [42.0, 22.75, "AIOC"], [80.0, 20.5, "CP2102"]];

module rrect(x0, y0, x1, y1, r, h) {
    hull() for (x = [x0 + r, x1 - r], y = [y0 + r, y1 - r])
        translate([x, y, 0]) cylinder(r = r, h = h);
}
module rbox_yz(w, h, r, depth) {        // rounded slot in Y-Z plane, cut along X
    hull() for (y = [-w/2 + r, w/2 - r], z = [-h/2 + r, h/2 - r])
        translate([0, y, z]) rotate([0, 90, 0]) cylinder(r = r, h = depth, center = true);
}
module rbox_xz(w, h, r, depth) {        // rounded slot in X-Z plane, cut along Y
    hull() for (x = [-w/2 + r, w/2 - r], z = [-h/2 + r, h/2 - r])
        translate([x, 0, z]) rotate([90, 0, 0]) cylinder(r = r, h = depth, center = true);
}

// everything that is cut through BOTH halves at the walls
module wall_cutouts() {
    // USB-C input: 12.5 x 7.0 mm, room for the cable overmould
    translate([ox0 + wall/2, usbc_y, zs + 1.6]) rbox_yz(12.5, 7.0, 1.5, wall * 3 + gap_left * 2);
    // USB-A sockets: 15.5 x 9.0 mm openings
    for (x = usba_x) translate([x, oy1 - wall/2, zs + 3.5]) rbox_xz(15.5, 9.0, 1.2, wall * 3);
    // cable entry notches along the seam, opposite the USB-C input
    for (y = cable_y) translate([ox1 - wall/2, y, zs]) rotate([0, 90, 0]) cylinder(d = cable_d, h = wall * 3, center = true);
}

module base() {
    difference() {
        union() {
            // floor + lower walls up to the seam
            difference() {
                rrect(ox0, oy0, ox1, oy1, r_out, zs);
                translate([0, 0, floor_t]) rrect(ix0, iy0, ix1, iy1, 1.0, zs);
            }
            // alignment lip (inner part of the wall, above the seam)
            translate([0, 0, zs]) difference() {
                rrect(ix0 - lip_t, iy0 - lip_t, ix1 + lip_t, iy1 + lip_t, r_out - wall + lip_t, lip_h);
                translate([0, 0, -1]) rrect(ix0, iy0, ix1, iy1, 1.0, lip_h + 2);
            }
            // PCB standoffs
            for (h = holes) translate([h[0], h[1], 0]) cylinder(d = 6.0, h = floor_t + standoff);
        }
        wall_cutouts();
        for (h = holes) translate([h[0], h[1], -1]) {
            cylinder(d = 3.4, h = 50);                 // M3 clearance
            cylinder(d = 6.5, h = 1 + 2.0);            // screw-head counterbore from below
        }
        // engraved label under the floor
        translate([bw/2, bh/2, -0.01]) mirror([1, 0, 0]) linear_extrude(0.6)
            text("AIOC + CP2102 USB HUB", size = 4, halign = "center", valign = "center");
    }
}

module lid() {
    difference() {
        union() {
            // upper walls + top
            difference() {
                translate([0, 0, zs]) rrect(ox0, oy0, ox1, oy1, r_out, ztop - zs);
                translate([0, 0, zs - 1]) rrect(ix0, iy0, ix1, iy1, 1.0, ztop - top_t - zs + 1);
            }
            // screw bosses that press down on the PCB
            for (h = holes) translate([h[0], h[1], zs]) cylinder(d = 5.6, h = ztop - zs);
        }
        // recess for the base lip
        translate([0, 0, zs - 1]) rrect(ix0 - lip_t - fit, iy0 - lip_t - fit, ix1 + lip_t + fit, iy1 + lip_t + fit,
                                        r_out - wall + lip_t + fit, lip_h + fit + 1);
        wall_cutouts();
        // M3 pilot holes for thread-forming screws (use 4.0 mm for heat-set inserts)
        for (h = holes) translate([h[0], h[1], zs - 1]) cylinder(d = 2.6, h = headroom + 1);
        // LED windows + labels
        for (l = leds) {
            translate([l[0], l[1], ztop - top_t - 1]) cylinder(d = 2.2, h = top_t + 2);
            translate([l[0] + 2.2, l[1], ztop - 0.6]) linear_extrude(1)
                text(l[2], size = 2.6, halign = "left", valign = "center");
        }
        // top-surface labels
        translate([bw/2 + 8, 34, ztop - 0.6]) linear_extrude(1)
            text("AIOC + CP2102 USB HUB", size = 3.5, halign = "center", valign = "center");
        for (i = [0:1]) translate([usba_x[i], bh - 4.5, ztop - 0.6]) linear_extrude(1)
            text(str("USB ", i + 3), size = 3, halign = "center", valign = "center");
        translate([4, usbc_y - 9.5, ztop - 0.6]) linear_extrude(1)
            text("USB-C", size = 3, halign = "left", valign = "center");
        for (c = [[cable_y[0], "RADIO"], [cable_y[1], "AUX"], [cable_y[2], "UART"]])
            translate([bw - 2, c[0], ztop - 0.6]) linear_extrude(1)
                text(c[1], size = 2.6, halign = "right", valign = "center");
    }
}

module pcb_ghost() {
    color("green", 0.6) translate([0, 0, floor_t + standoff]) cube([bw, bh, pcb_t]);
}

if (part == "base") base();
else if (part == "lid") translate([0, 0, ztop]) rotate([180, 0, 0]) lid();   // printed top-down
else if (part == "exploded") { color("SlateGray") base(); pcb_ghost(); color("LightSteelBlue") translate([0, 0, 22]) lid(); }
else { color("SlateGray") base(); pcb_ghost(); color("LightSteelBlue", 0.55) lid(); }
