-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_banalise.lua
AddCSLuaFile()















MRP_Banalise = MRP_Banalise or {}
MRP_Banalise.Version = "1.0.0"

local SHARED = { "mrp_banalise/sh_config.lua" }
local SERVER_FILES = { "mrp_banalise/sv_banalise.lua" }
local CLIENT_FILES = { "mrp_banalise/cl_banalise.lua" }

local function load()
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
		for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
	end

	for _, f in ipairs(SHARED) do include(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(f) end
		print(("[mrp_banalise] gyrophares banalisés v%s chargés"):format(MRP_Banalise.Version))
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

	hook.Add("Initialize", "mrp_banalise.load", function()
		hook.Remove("Initialize", "mrp_banalise.load")
		load()
	end)
end

