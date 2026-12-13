-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_herse.lua
AddCSLuaFile()





















MRP_Herse = MRP_Herse or {}
MRP_Herse.Version = "1.0.0"

local SHARED = { "mrp_herse/sh_config.lua" }
local SERVER_FILES = { "mrp_herse/sv_herse.lua" }
local CLIENT_FILES = { "mrp_herse/cl_herse.lua" }

local function load()
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
		for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
	end

	for _, f in ipairs(SHARED) do include(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(f) end
		print(("[mrp_herse] herse de police v%s chargee"):format(MRP_Herse.Version))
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

	hook.Add("Initialize", "mrp_herse.load", function()
		hook.Remove("Initialize", "mrp_herse.load")
		load()
	end)
end

