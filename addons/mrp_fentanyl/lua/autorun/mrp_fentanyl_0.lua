-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/autorun/mrp_fentanyl.lua
AddCSLuaFile()
















MRP_Fentanyl = MRP_Fentanyl or {}

local SHARED = { "sh_config.lua", "sh_anchors.lua", "sh_settings.lua", "sh_access.lua", "sh_actions.lua", "sh_dock.lua", "sh_manual.lua", "sh_darkrp.lua" }
local SERVER_FILES = { "sv_charge.lua", "sv_tasks.lua", "sv_focus.lua", "sv_lab.lua", "sv_dock.lua", "sv_manual.lua", "sv_overdose.lua", "sv_npc.lua", "sv_net.lua" }
local CLIENT_FILES = { "cl_core.lua", "cl_effects.lua", "cl_anim.lua", "cl_screens.lua", "cl_plates.lua", "cl_focus.lua", "cl_manual.lua", "cl_shop.lua" }

if not MRP or not MRP.Settings then
	ErrorNoHalt("[mrp_fentanyl] mrp_core absent : addon non chargé\n")
	return
end

for _, f in ipairs(SHARED) do
	if SERVER then AddCSLuaFile("mrp_fentanyl/" .. f) end
	include("mrp_fentanyl/" .. f)
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_fentanyl/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_fentanyl/" .. f) end
else
	for _, f in ipairs(CLIENT_FILES) do include("mrp_fentanyl/" .. f) end
end

