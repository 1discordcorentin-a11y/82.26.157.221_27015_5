-- oink.industries
-- lua source: addons/mrp_radio/lua/autorun/mrp_radio.lua
AddCSLuaFile()





















MRP_Radio = MRP_Radio or {}
MRP_Radio.Version = "1.1.0"

local SHARED = { "sh_config.lua", "sh_stations.lua", "sh_settings.lua" }
local SERVER_FILES = { "sv_stations.lua", "sv_vehicle.lua", "sv_poste.lua" }
local CLIENT_FILES = { "cl_player.lua", "cl_ui.lua", "cl_vehicle.lua", "cl_poste.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_radio/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_radio/" .. f) end
end

 
 
local function boot()
	if not MRP then
		ErrorNoHalt("[mrp_radio] mrp_core absent : l'addon ne se charge pas\n")
		return
	end
	for _, f in ipairs(SHARED) do include("mrp_radio/" .. f) end
	for _, f in ipairs(SERVER and SERVER_FILES or CLIENT_FILES) do include("mrp_radio/" .. f) end
	print(("[mrp_radio] radio chargée (v%s)"):format(MRP_Radio.Version))
end

if MRP then boot() else hook.Add("Initialize", "mrp_radio.Boot", boot) end

