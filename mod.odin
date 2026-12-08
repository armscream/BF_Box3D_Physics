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
	flags            = {.Runtime, .Provides_Service},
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
	if !physics_world_init() {
		log.error("[BOX3D] world init failed")
		return false
	}
	log.info("[BOX3D] loaded")
	return true
}

module_register :: proc(ctx: ^Core.Lib_Context) -> bool {
	api_raw := Core.lib_context_query(
		ctx,
		Core.CORE_LIB_INTERFACE_COMPONENT_REGISTRATION,
		Core.COMPONENT_REGISTRATION_API_VERSION,
	)
	if api_raw == nil {
		log.error("[BOX3D] component registration interface unavailable")
		return false
	}
	api := cast(^Core.Component_Registration_API)api_raw
	if !api.add_service(ctx, Core.Service_Registration {
		name     = PHYSICS_WORLD_SERVICE_NAME,
		instance = cast(rawptr)&PHYSICS,
		destroy  = physics_world_destroy,
	}) {
		log.error("[BOX3D] failed to register world service")
		return false
	}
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
	physics_world_shutdown()
	log.info("[BOX3D] unloaded")
}
