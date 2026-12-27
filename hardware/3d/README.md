# Kid Call: 3D-printable parts

Phone cradle and rain hood for a pen post. Clamps to a 40 mm post. Keep the microphone end of the phone open and out of reach of goats.

**Status:** CAD available: drafted in OpenSCAD and rendered to STL. Not sliced, printed or fit-checked.

Source: `kid-call.scad` (OpenSCAD 2021.01 or later). Board and sensor sizes are nominal: measure yours and edit the source before printing.

| File | Size X × Y × Z (mm) | Solid volume, before (cm³) | Revision 3 (cm³) | Saved |
|---|---|---|---|---|
| `stl/cradle.stl` | 86 × 18 × 40 | 22.1 | 18.7 | 15% |
| `stl/post-clamp.stl` | 66 × 50 × 24 | 37.2 | 31.3 | 16% |
| `stl/hood.stl` | 108 × 50 × 40 | 31.4 | 30.9 | 2% |
| **All** | | 90.8 | 80.9 | 11% |

**Revision 3 (2026-12-18):** The cradle has rounded edges and pointed windows in the back and side walls, clear of the screw holes. The post clamp loses the empty corners of its tab, gets chamfered ring edges, rounded plate corners and pockets for the clamp screw head and a captive M4 nut, so an M4 × 16 screw is enough (it needed a 50 mm through-bolt before). The hood and its tab are rounded. Hole sizes and positions, seats, fits and overall sizes are unchanged; checked with `parts_check.json` (OasisAgritech parts checker). Solid volume is the plastic in a fully solid part; real prints use less with infill.

## Printing

- Stage 1, bench and demo: PLA+, indoors only. It softens at about 55–60 °C: never outdoors or in a barn, and never left in a parked vehicle or closed trunk in a warm climate.
- Stage 2, field trial, once the geometry is settled: ASA for sun and barns, or PETG for shade. Set `material_profile` to `ASA_FIELD` or `PETG_FIELD` and export again; the STL files are `PLA_BENCH`.
- Guide: https://oasisagritech.org/designs/print-guide/

3D view: https://oasisagritech.org/designs/kid-call/

Licence: CERN-OHL-P-2.0 (hardware).
