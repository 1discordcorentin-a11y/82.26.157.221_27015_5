-- oink.industries
-- lua source: addons/mrp_concession/lua/autorun/mrp_concession.lua
AddCSLuaFile()























MRP_Concession = MRP_Concession or {}
MRP_Concession.Version = "1.8.0"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_type.lua",      
	"sh_settings.lua",  
	"sh_service.lua",   
	"sh_fence.lua",     
}

local CLIENT_FILES = {
	"cl_viewer.lua",    
	"cl_window.lua",    
	"cl_editor.lua",    
	"cl_service.lua",   
	"cl_fence.lua",     
	"cl_gift.lua",      
}

local SERVER_FILES = {
	"sv_data.lua",      
	"sv_specs.lua",     
	"sv_garage.lua",    
	"sv_admin.lua",     
	"sv_catalogs.lua",  
	"sv_service.lua",   
	"sv_fence.lua",     
	"sv_gift.lua",      
}

local DIR = "mrp_concession/"

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile(DIR .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(DIR .. f) end
end







local function boot()
	if not (MRP and MRP.Net and MRP.Sync) then
		if SERVER then
			MsgC(Color(240, 68, 90), "[mrp_concession] mrp_core introuvable : concessionnaire non chargé.\n")
		end

		return
	end

	for _, f in ipairs(SHARED_FILES) do include(DIR .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(DIR .. f) end

		MsgC(Color(237, 107, 82), "[mrp_concession] ", color_white,
			"concessionnaire chargé (v" .. MRP_Concession.Version .. ")\n")
	else
		for _, f in ipairs(CLIENT_FILES) do include(DIR .. f) end
	end
end

if MRP and MRP.Net and MRP.Sync and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "mrp_concession.Boot", boot)
end

