// Engine/src/Modules/Box3D_Physics/mod.odin
//
// Stub Box3D physics module — full implementation pending.

package BF_Box3D_Physics

import "core:log"
import "../../Core"

// === MODULE_IDENTITY (parsed by rbs) ===
IDENTITY :: Core.Lib_Descriptor {
	api_version      = Core.LIB_API_VERSION,
	name             = "BF_Box3D_Physics",
	version          = Core.Version{0, 0, 1},
	author           = "armscream",
	description      = "Box3D for Bifrost Engine, stub module.",
	component_kind   = .Module,
	type             = .Physics,
	flags            = {.Runtime},
	capabilities     = {.Physics},
	dependencies     = {
		{
			name            = "BF_DAG",
			min_version     = Core.Version{0, 0, 1},
			max_version     = Core.Version{9, 9, 9},
			has_max_version = true,
			has_min_version = true,
			optional        = false,
		},
	},
	dependency_count = 1,
}
// === END MODULE_IDENTITY ===

MODULE_API := Core.LIB_API {
	descriptor = IDENTITY,
	load       = module_load,
	register   = module_register,
	activate   = module_activate,
	deactivate = module_deactivate,
	unload     = module_unload,
}

when #config(BUILDING_BOX3D_PHYSICS_DLL, false) {
	@(export)
	bifrost_lib_get_api :: proc() -> ^Core.LIB_API {
		return &MODULE_API
	}
}

module_load :: proc(ctx: ^Core.Lib_Context) -> bool {
	_ = ctx
	log.warn("[BOX3D] stub module loaded — implementation pending")
	return true
}
module_register :: proc(ctx: ^Core.Lib_Context) -> bool {
	_ = ctx
	return true
}
module_activate :: proc(ctx: ^Core.Lib_Context) -> bool {
	_ = ctx
	return true
}
module_deactivate :: proc(ctx: ^Core.Lib_Context) {
	_ = ctx
}
module_unload :: proc(ctx: ^Core.Lib_Context) {
	_ = ctx
	log.warn("[BOX3D] stub module unloaded")
}
