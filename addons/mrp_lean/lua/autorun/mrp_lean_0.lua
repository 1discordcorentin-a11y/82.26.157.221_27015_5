-- oink.industries
-- lua source: addons/mrp_lean/lua/autorun/mrp_lean.lua
AddCSLuaFile()































MRP_Lean = MRP_Lean or {}
MRP_Lean.Version = "2.0.2"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_prone.lua",      
	"sh_lean.lua",       
}

local SERVER_FILES = {
	"sv_lean.lua",       
	"sv_prone.lua",      
}

local CLIENT_FILES = {
	"cl_input.lua",      
	"cl_view.lua",       
	"cl_menu.lua",       
	"cl_prone.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_lean/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_lean/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_lean/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_lean/" .. f) end

	print(("[mrp_lean] postures v%s chargees"):format(MRP_Lean.Version))
else
	for _, f in ipairs(SHARED_FILES) do include("mrp_lean/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do include("mrp_lean/" .. f) end
end

