-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_balisage.lua
AddCSLuaFile()


















MRP_Balisage = MRP_Balisage or {}
MRP_Balisage.Version = "1.0.0"

local SHARED = { "mrp_balisage/sh_config.lua" }
local SERVER_FILES = { "mrp_balisage/sv_balisage.lua" }
local CLIENT_FILES = { "mrp_balisage/cl_balisage.lua" }

local function load()
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
		for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
	end

	for _, f in ipairs(SHARED) do include(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(f) end
		print(("[mrp_balisage] balisage de police v%s chargé"):format(MRP_Balisage.Version))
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

	hook.Add("Initialize", "mrp_balisage.load", function()
		hook.Remove("Initialize", "mrp_balisage.load")
		load()
	end)
end

