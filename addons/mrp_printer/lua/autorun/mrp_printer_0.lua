-- oink.industries
-- lua source: addons/mrp_printer/lua/autorun/mrp_printer.lua
AddCSLuaFile()











MRP_Printer = MRP_Printer or {}

local SHARED = { "sh_anchors.lua", "sh_config.lua", "sh_settings.lua", "sh_catalog.lua", "sh_darkrp.lua" }
local SERVER_FILES = { "sv_data.lua", "sv_printer.lua", "sv_rack.lua", "sv_net.lua" }
local CLIENT_FILES = { "cl_model.lua", "cl_screen.lua", "cl_editor.lua" }

if not MRP or not MRP.Settings then
	ErrorNoHalt("[mrp_printer] mrp_core absent : addon non chargé\n")
	return
end

for _, f in ipairs(SHARED) do
	if SERVER then AddCSLuaFile("mrp_printer/" .. f) end
	include("mrp_printer/" .. f)
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_printer/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_printer/" .. f) end
else
	for _, f in ipairs(CLIENT_FILES) do include("mrp_printer/" .. f) end
end

