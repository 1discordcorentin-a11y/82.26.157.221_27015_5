-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_radar.lua
AddCSLuaFile()





















MRP_Radar = MRP_Radar or {}
MRP_Radar.Version = "1.0.0"

local SHARED = { "mrp_radar/sh_config.lua" }
local SERVER_FILES = { "mrp_radar/sv_radar.lua" }

local function load()
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
	end

	for _, f in ipairs(SHARED) do include(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(f) end
		print(("[mrp_radar] radar de vitesse v%s charge"):format(MRP_Radar.Version))
	end
end

 
 
if MRP and MRP.Settings then
	load()
else
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
	end

	hook.Add("Initialize", "mrp_radar.load", function()
		hook.Remove("Initialize", "mrp_radar.load")
		load()
	end)
end

