// Kid Call: phone cradle and rain hood for a pen post
// CAD drafted and rendered to STL. Not sliced or printed. Licence: CERN-OHL-P-2.0.
// Clamps to a 40 mm post. Keep the microphone end of the phone open and out of reach of goats.
include <oasis_lib.scad>
part = "all";  // "all" or one of: cradle, post-clamp, hood
phone_w = 78; phone_t = 12;
module cradle() {
  difference() {
    cube([phone_w + 8, phone_t + 6, 40]);
    translate([4, 3, 4]) cube([phone_w, phone_t, 50]);
    translate([14, -1, 12]) cube([phone_w - 20, 6, 50]);
    translate([(phone_w+8)/2 - 9, 2, -1]) cube([18, phone_t + 2, 8]);
    for (x=[-15, 15]) translate([(phone_w+8)/2 + x, phone_t + 4.5, 20]) rotate([90,0,0]) hole(4.3, 10);
  }
}
module post_clamp() {
  rod_clamp(40, w=24, t=5);
  translate([-29, -6, 0]) cube([5, 12, 24]);                              // web
  translate([-33, -22, 0]) difference() { cube([5, 44, 24]); for (y=[7, 37]) translate([2.5, y, 12]) rotate([0,90,0]) hole(4.3, 20); }
}
module hood() { difference() { cube([phone_w + 30, 50, 24]); translate([3, -1, -1]) cube([phone_w + 24, 48, 22]); } translate([(phone_w+30)/2 - 20, 46, -16]) difference() { cube([40, 4, 17]); for (x=[5, 35]) translate([x, 2, 6]) rotate([90,0,0]) hole(4.3, 10); } }

if (part == "cradle") cradle();
if (part == "post-clamp") post_clamp();
if (part == "hood") hood();
if (part == "all") {
  translate([0, 0, 0]) cradle();
  translate([140, 40, 0]) post_clamp();
  translate([0, 60, 0]) hood();
}
