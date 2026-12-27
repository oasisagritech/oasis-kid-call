// Kid Call: phone cradle and rain hood for a pen post
// CAD drafted and rendered to STL. Not sliced or printed. Licence: CERN-OHL-P-2.0.
// Clamps to a 40 mm post. Keep the microphone end of the phone open and out of reach of goats.
// Revision 3 (2026-12-18): cradle with rounded edges and pointed windows in the back and sides (print without support);
// rounded hood and tab; clamp plate filleted to the ring. Phone pocket, slots, screw holes and post bore are unchanged.
include <oasis_lib.scad>
part = "all";  // "all" or one of: cradle, post-clamp, hood
phone_w = 78; phone_t = 12;
module ext_y(y0, y1) { translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(height = y1 - y0) children(); }
module ext_x(x0, x1) { translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = x1 - x0) children(); }
// window with rounded lower corners and a pointed roof steeper than 45 degrees (no bridging)
module arch(cx, w, z0, z1, rise) {
  hull() { for (s = [-1, 1]) translate([cx + s * (w/2 - 2), z0 + 2]) circle(r=2);
           for (s = [-1, 1]) translate([cx + s * (w/2 - 2), z1 - 2]) circle(r=2);
           translate([cx, z1 + rise - 0.5]) circle(r=0.5); }
}
module cradle() {
  difference() {
    rbox_soft(phone_w + 8, phone_t + 6, 40, 3, top=1.2);
    translate([4, 3, 4]) cube([phone_w, phone_t, 50]);
    translate([14, -1, 12]) cube([phone_w - 20, 6, 50]);
    translate([(phone_w+8)/2 - 9, 2, -1]) cube([18, phone_t + 2, 8]);
    for (x=[-15, 15]) translate([(phone_w+8)/2 + x, phone_t + 4.5, 20]) rotate([90,0,0]) hole(4.3, 10);
    // windows in the back wall, clear of the screw holes, and in both side walls
    ext_y(phone_t + 2, phone_t + 7) { arch(43, 16, 10, 24, 10); arch(14, 12, 10, 26, 7); arch(72, 12, 10, 26, 7); }
    ext_x(-1, phone_w + 9) arch(phone_t / 2 + 3, 6, 10, 24, 4);
  }
}
// ring and jaws as one filleted plan: the empty corners of the clamp tab (outside the ring, in front of the jaws) are cut away
module clamp_keep_2d() {
  offset(r=-2.5) offset(r=2.5) union() { circle(r=25, $fn=96); translate([23, -25]) square([11, 50]); translate([-40, -25]) square([40, 50]); }
}
module post_clamp() {
  intersection() { rod_clamp(40, w=24, t=5); translate([0, 0, -1]) linear_extrude(26) clamp_keep_2d(); }
  // web and plate as one filleted profile; plate corners rounded
  linear_extrude(24) offset(r=-3) offset(r=3) union() {
    translate([-29, -6]) square([5.5, 12]);
    translate([-33, -22]) hull() { translate([2.5, 2.5]) circle(r=2.5); translate([2.5, 41.5]) circle(r=2.5); translate([3, 0]) square([2, 44]); }
  }
}
// cutters: 1.5 mm chamfer on the ring's top and bottom outer edges (clear of the jaws and web), rounded plate corners
module post_clamp_trim() {
  for (z = [0, 24]) translate([0, 0, z]) mirror([0, 0, z ? 0 : 1]) mirror([0, 0, 1]) difference() {
    rotate_extrude($fn=96) polygon([[23.5, -0.01], [25.1, -0.01], [25.1, 1.6]]);
    translate([17, -30, -1]) cube([30, 60, 4]);
    translate([-30, -9, -1]) cube([10, 18, 4]);
  }
  translate([-34, -22, 0]) ext_x(0, 7) difference() {
    translate([-1, -1]) square([46, 26]);
    offset(r=6) offset(delta=-6) square([44, 24]);
  }
}
module post_clamp_holes() { for (y=[7, 37]) translate([-33 + 2.5, -22 + y, 12]) rotate([0,90,0]) hole(4.3, 20); }
module hood() {
  difference() {
    union() {
      rbox_soft(phone_w + 30, 50, 24, 3, ch=0.01, top=1.2);
      translate([(phone_w+30)/2 - 20, 46, -16]) hull() {                   // tab, rounded lower corners
        translate([0, 0, 15]) cube([40, 4, 2]);
        for (x = [3, 37]) translate([x, 0, 3]) rotate([-90, 0, 0]) cylinder(r=3, h=4);
      }
    }
    translate([3, -1, -1]) cube([phone_w + 24, 48, 22]);
    for (x=[5, 35]) translate([(phone_w+30)/2 - 20 + x, 48, -10]) rotate([90,0,0]) hole(4.3, 10);
  }
}
// clamp screw: head and nut sit in pockets 6 mm from the slot, so an M4 x 16 screw is enough (was a 50 mm through-hole).
// Pockets have pointed roofs so they print without support.
module teardrop_y(d, y0, y1) { translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) hull() { circle(d=d); translate([0, d/2 * 1.41]) circle(r=0.3); } }
module post_clamp_final() {
  difference() {
    post_clamp(); post_clamp_holes(); post_clamp_trim();
    translate([28, 0, 12]) {
      teardrop_y(7.6, 6, 30);                                                      // screw head
      translate([0, -6, 0]) rotate([90, 0, 0]) linear_extrude(24) hull() {         // captive M4 nut (7 mm AF)
        circle(d=7.4 / cos(30), $fn=6); translate([0, 6.2]) circle(r=0.3); }
    }
  }
}

mat_scale() if (part == "cradle") cradle();
mat_scale() if (part == "post-clamp") post_clamp_final();
mat_scale() if (part == "hood") hood();
mat_scale() if (part == "all") {
  translate([0, 0, 0]) cradle();
  translate([140, 40, 0]) post_clamp_final();
  translate([0, 60, 0]) hood();
}
