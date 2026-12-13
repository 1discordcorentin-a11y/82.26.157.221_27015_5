-- oink.industries
-- lua source: addons/mrp_events/lua/autorun/mrp_events.lua
AddCSLuaFile()





























MRP_Events = MRP_Events or {}
MRP_Events.Version = "1.0.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_effects.lua",    
	"sh_catalog.lua",    
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_effects.lua",    
	"sv_spawn.lua",      
	"sv_admin.lua",      
}

local CLIENT_FILES = {
	"cl_events.lua",     
	"cl_editor.lua",     
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_events/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_events/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_events/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_events/" .. f) end

	print(("[mrp_events] événements v%s chargés"):format(MRP_Events.Version))

	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_events/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_events/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_events] ", color_white,
	"événements chargés (v" .. MRP_Events.Version .. ")\n")

