// BF_Box3D_Physics/Box3D.odin
//
// Box3D-backed world and AABB source. The engine keeps one AABB representation
// (BF_Math.AABB) whose layout is identical to b3.AABB; conversion is a zero-cost
// transmute, so there is no second bounds system to keep in sync. Object bounds
// come from Box3D's shape/body queries, not a parallel CPU AABB derivation.

package BF_Box3D_Physics

import "base:runtime"
import "core:log"
import "core:sync"
import b3 "vendor:box3d"
import Core "../../Core"
import mth "../../Core/BF_Math"

PHYSICS_WORLD_SERVICE_NAME :: "BF_Box3D_Physics.World"

// BF_Math.AABB and b3.AABB must stay byte-identical; the physics boundary casts
// between them instead of copying into a second bounds type.
#assert(size_of(mth.AABB) == size_of(b3.AABB))
#assert(align_of(mth.AABB) == align_of(b3.AABB))
#assert(offset_of(mth.AABB, min) == offset_of(b3.AABB, lowerBound))
#assert(offset_of(mth.AABB, max) == offset_of(b3.AABB, upperBound))

aabb_to_box3d :: #force_inline proc(a: mth.AABB) -> b3.AABB {
	return transmute(b3.AABB)a
}

aabb_from_box3d :: #force_inline proc(a: b3.AABB) -> mth.AABB {
	return transmute(mth.AABB)a
}

Physics_World :: struct {
	allocator:   runtime.Allocator,
	lock:        sync.Mutex,
	world:       b3.WorldId,
	initialized: bool,
}

@(private)
PHYSICS: Physics_World

physics_world_init :: proc(allocator := context.allocator) -> bool {
	sync.mutex_lock(&PHYSICS.lock)
	defer sync.mutex_unlock(&PHYSICS.lock)
	if PHYSICS.initialized do return true

	def := b3.DefaultWorldDef()
	def.gravity = {0, -9.81, 0}
	world := b3.CreateWorld(def)
	if world == b3.nullWorldId {
		log.error("[BOX3D] failed to create world")
		return false
	}
	PHYSICS.allocator = allocator
	PHYSICS.world = world
	PHYSICS.initialized = true
	return true
}

physics_world_shutdown :: proc() {
	sync.mutex_lock(&PHYSICS.lock)
	defer sync.mutex_unlock(&PHYSICS.lock)
	if !PHYSICS.initialized do return
	b3.DestroyWorld(PHYSICS.world)
	PHYSICS = {allocator = PHYSICS.allocator}
}

physics_world_destroy :: proc(instance: rawptr) {
	_ = instance
	physics_world_shutdown()
}

physics_world_step :: proc(time_step: f32, sub_steps: int = 4) {
	if !(time_step > 0) do return
	sync.mutex_lock(&PHYSICS.lock)
	world := PHYSICS.world
	initialized := PHYSICS.initialized
	sync.mutex_unlock(&PHYSICS.lock)
	if initialized do b3.World_Step(world, time_step, i32(max(sub_steps, 1)))
}

// physics_box_aabb returns the AABB Box3D computes for a rotated box. This is
// the bounds source for rigid objects; callers store the result as mth.AABB.
physics_box_aabb :: proc(position: mth.Vec3, rotation: quaternion128, half_extents: mth.Vec3) -> mth.AABB {
	hull := b3.MakeBoxHull(half_extents.x, half_extents.y, half_extents.z)
	transform := b3.Transform {
		p = position,
		q = b3.Quat(rotation),
	}
	return aabb_from_box3d(b3.ComputeHullAABB(hull.base, transform))
}

// physics_sphere_aabb is the sphere equivalent of physics_box_aabb.
physics_sphere_aabb :: proc(center: mth.Vec3, radius: f32) -> mth.AABB {
	sphere := b3.Sphere {
		center      = center,
		radius      = radius,
	}
	return aabb_from_box3d(b3.ComputeSphereAABB(sphere, b3.Transform_identity))
}

physics_box_body_create :: proc(
	position: mth.Vec3,
	rotation: quaternion128,
	half_extents: mth.Vec3,
	is_dynamic: bool,
) -> b3.BodyId {
	sync.mutex_lock(&PHYSICS.lock)
	world := PHYSICS.world
	initialized := PHYSICS.initialized
	sync.mutex_unlock(&PHYSICS.lock)
	if !initialized do return b3.nullBodyId

	def := b3.DefaultBodyDef()
	def.type = is_dynamic ? .dynamicBody : .staticBody
	def.position = position
	def.rotation = b3.Quat(rotation)
	body := b3.CreateBody(world, def)
	if body == b3.nullBodyId do return body

	shape_def := b3.DefaultShapeDef()
	hull := b3.MakeBoxHull(half_extents.x, half_extents.y, half_extents.z)
	_ = b3.CreateHullShape(body, shape_def, &hull.base)
	return body
}

physics_body_destroy :: proc(body: b3.BodyId) {
	if body == b3.nullBodyId do return
	b3.DestroyBody(body)
}

physics_body_aabb :: proc(body: b3.BodyId) -> (aabb: mth.AABB, ok: bool) {
	if body == b3.nullBodyId do return {}, false
	return aabb_from_box3d(b3.Body_ComputeAABB(body)), true
}
