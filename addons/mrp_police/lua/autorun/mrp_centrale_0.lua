-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_centrale.lua
AddCSLuaFile()















MRP_Centrale = MRP_Centrale or {}
MRP_Centrale.Version = "1.0.0"

local SHARED = { "mrp_centrale/sh_config.lua" }
local SERVER_FILES = { "mrp_centrale/sv_adresse.lua", "mrp_centrale/sv_centrale.lua", "mrp_centrale/sv_sources.lua" }
local CLIENT_FILES = { "mrp_centrale/cl_centrale.lua" }

local function load()
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
		for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
	end

	for _, f in ipairs(SHARED) do include(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(f) end
		print(("[mrp_centrale] centrale radio v%s chargée"):format(MRP_Centrale.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include(f) end
	end
end

 
if MRP and MRP.Settings then
	load()
else
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
		for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
	end

	hook.Add("Initialize", "mrp_centrale.load", function()
		hook.Remove("Initialize", "mrp_centrale.load")
		load()
	end)
end

