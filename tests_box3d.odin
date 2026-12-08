package BF_Box3D_Physics

import "core:testing"
import mth "../../Core/BF_Math"

@(test)
test_box3d_aabb_layout_matches_engine_aabb :: proc(t: ^testing.T) {
	testing.expect_value(t, size_of(mth.AABB), size_of(b3_aabb_probe))
}

// b3_aabb_probe is the same layout as b3.AABB without importing the vendor
// package into the test's global scope. The compile-time asserts in Box3D.odin
// are the authoritative check.
@(private)
b3_aabb_probe :: struct {
	lowerBound: [3]f32,
	upperBound: [3]f32,
}

@(test)
test_box3d_box_aabb_is_exact :: proc(t: ^testing.T) {
	a := physics_box_aabb({0, 0, 0}, quaternion(1), {2, 3, 4})
	testing.expect(t, abs(a.min.x + 2) < 1e-4)
	testing.expect(t, abs(a.min.y + 3) < 1e-4)
	testing.expect(t, abs(a.min.z + 4) < 1e-4)
	testing.expect(t, abs(a.max.x - 2) < 1e-4)
	testing.expect(t, abs(a.max.y - 3) < 1e-4)
	testing.expect(t, abs(a.max.z - 4) < 1e-4)
}

@(test)
test_box3d_sphere_aabb_is_exact :: proc(t: ^testing.T) {
	a := physics_sphere_aabb({10, 0, -5}, 2)
	testing.expect(t, abs(a.min.x - 8) < 1e-4)
	testing.expect(t, abs(a.min.y + 2) < 1e-4)
	testing.expect(t, abs(a.min.z + 7) < 1e-4)
	testing.expect(t, abs(a.max.x - 12) < 1e-4)
	testing.expect(t, abs(a.max.y - 2) < 1e-4)
	testing.expect(t, abs(a.max.z + 3) < 1e-4)
}
