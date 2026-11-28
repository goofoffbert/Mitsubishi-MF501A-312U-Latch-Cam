// ================================================================
// Mitsubishi MF501A-312U Slide-On Spindle Latch Cam (Glue/UV Seal)
// ================================================================

// --- 1. SHAFT & POCKET DIMENSIONS ---
shaft_d         = 3.7;   // Full round shaft diameter (mm)
pocket_thick    = 2.7;   // Thickness across the recessed flat notch (mm)
bore_tol        = 0.08;  // Tight, zero-wobble clearance once closed (mm)
flat_angle      = 0;     // D-flat orientation (90 deg CCW from original)

// --- 2. CAM BODY & FLEX SLIT ---
cam_length      = 5.0;   // Axial length of the recessed pocket (mm)
barrel_od       = 6.6;   // Slightly thicker outer wall for clamping strength (mm)
flex_slit       = 0.45;  // Narrow kerf slot (~1 nozzle width) to flex over 3.5mm shaft, then glue shut
chamfer         = 0.35;  // Inner bore entry chamfer to help slide over shaft end (mm)

// --- 3. STEPPED CATCH LUG ---
lug_height      = 5.5;   // Distance from shaft center to lug tip (mm)
lug_width       = 4.2;   // Width of main lug body (mm)
step_x          = 1.1;   // X offset of upper notch step (mm)
step_y          = 4.2;   // Y position of step shoulder (mm)
side_bump_x     = 3.5;   // Side shoulder protrusion (mm)
side_bump_y     = 2.2;   // Side shoulder height (mm)

$fn = 80;

module d_bore_2d(d, flat, tol, angle) {
    r = (d + tol) / 2;
    flat_y = -((flat + tol) - r);
    rotate([0, 0, angle])
        intersection() {
            circle(r = r);
            translate([-r - 1, flat_y])
                square([d + tol + 2, d + tol + 2]);
        }
}

module split_cam_2d() {
    difference() {
        union() {
            // Reinforced cylindrical collar (no wire groove)
            circle(d = barrel_od);

            // Stepped catch lug
            polygon(points = [
                [-lug_width/2, 0],
                [-lug_width/2, lug_height - 0.6],
                [-lug_width/2 + 0.6, lug_height],
                [step_x, lug_height],
                [step_x, step_y],
                [lug_width/2 + 0.3, step_y],
                [side_bump_x, side_bump_y],
                [side_bump_x, -0.5],
                [0, -barrel_od/2]
            ]);
        }

        // Tight D-shaped bore
        d_bore_2d(shaft_d, pocket_thick, bore_tol, flat_angle);

        // Narrow flex slit on the open barrel side (-90 deg) for sliding over shaft & wicking glue
        rotate([0, 0, -90])
            translate([-flex_slit/2, 0])
                square([flex_slit, barrel_od]);
    }
}

difference() {
    linear_extrude(height = cam_length)
        split_cam_2d();

    // Entry chamfers on both ends of the bore so it glides smoothly over the shaft tip
    translate([0, 0, -0.01])
        cylinder(h = chamfer, d1 = shaft_d + bore_tol + (chamfer * 2), d2 = shaft_d + bore_tol);
    translate([0, 0, cam_length - chamfer + 0.01])
        cylinder(h = chamfer, d1 = shaft_d + bore_tol, d2 = shaft_d + bore_tol + (chamfer * 2));
}
