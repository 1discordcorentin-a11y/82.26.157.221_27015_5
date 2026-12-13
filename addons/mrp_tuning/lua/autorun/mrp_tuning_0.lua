-- oink.industries
-- lua source: addons/mrp_tuning/lua/autorun/mrp_tuning.lua
AddCSLuaFile()

























MRP_Tuning = MRP_Tuning or {}
MRP_Tuning.Version = "1.29.3"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_model.lua",     
	"sh_stickers.lua",  
	"sh_paint.lua",     
	"sh_settings.lua",  
	"sh_unlocks.lua",   
	"sh_competition.lua",  
	"sh_type.lua",      
	"sh_hooks.lua",     
	"sh_job.lua",       
	"sh_wrench.lua",    
	"sh_spanner.lua",   
	"sh_spray.lua",     
	"sh_points.lua",    
	"sh_repair.lua",    
	"sh_tariff.lua",    
	"sh_kit.lua",       
	"sh_nitro.lua",     
	"sh_bodykit.lua",   
	"sh_tow.lua",       
	"sh_lift.lua",      
	"sh_garage.lua",    
	"sh_shelf.lua",     
	"sh_booth.lua",     
	"sh_compressor.lua",  
	"sh_tablet.lua",    
	"sh_service.lua",   
}

local CLIENT_FILES = {
	"cl_state.lua",     
	"cl_visuals.lua",   
	"cl_sound.lua",     
	"cl_paintfx.lua",   
	"cl_stickers.lua",  
	"cl_paintui.lua",   
	"cl_paintstudio.lua",  
	"cl_painteditor.lua",  
	"cl_bodykit.lua",   
	"cl_viewer.lua",    
	"cl_atelier.lua",   
	"cl_atelierzone.lua",  
	"cl_quote.lua",     
	"cl_editor.lua",    
	"cl_work.lua",      
	"cl_menu.lua",      
	"cl_nitro.lua",     
	"cl_tow.lua",       
	"cl_lift.lua",      
	"cl_session.lua",   
	"cl_garage.lua",    
	"cl_compressor.lua",  
	"cl_calls.lua",     
	"cl_requests.lua",  
	"cl_shelf.lua",     
	"cl_booth.lua",     
	"cl_stats.lua",     
	"cl_kit.lua",       
	"cl_tablet3d.lua",  
	"cl_tablet.lua",    
	"cl_service.lua",   
}

local SERVER_FILES = {
	"sv_data.lua",      
	"sv_apply.lua",     
	"sv_shop.lua",      
	"sv_paint.lua",     
	"sv_bodykit.lua",   
	"sv_unlocks.lua",   
	"sv_condition.lua", 
	"sv_points.lua",    
	"sv_mechanic.lua",  
	"sv_admin.lua",     
	"sv_nitro.lua",     
	"sv_tow_shapes.lua",  
	"sv_tow.lua",       
	"sv_lift.lua",      
	"sv_session.lua",   
	"sv_garage.lua",    
	"sv_compressor.lua",  
	"sv_calls.lua",     
	"sv_tariff.lua",    
	"sv_stats.lua",     
	"sv_shelf.lua",     
	"sv_booth.lua",     
	"sv_kit.lua",       
	"sv_worklock.lua",  
	"sv_service.lua",   
	"sv_atelierzone.lua",  
	"sv_requests.lua",  
}

local function boot()
	if MRP_Tuning.Booted then return end
	MRP_Tuning.Booted = true

	if SERVER then
		for _, f in ipairs(SHARED_FILES) do include("mrp_tuning/" .. f) end
		for _, f in ipairs(SERVER_FILES) do include("mrp_tuning/" .. f) end

		MsgC(Color(0, 100, 253), "[mrp_tuning] ", color_white,
			"préparation automobile chargée (v" .. MRP_Tuning.Version .. ")\n")

		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_tuning/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do include("mrp_tuning/" .. f) end
end

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_tuning/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_tuning/" .. f) end
end







MRP_Tuning.Booted = nil

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "mrp_tuning.Boot", boot)
end

