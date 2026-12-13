-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_agent.lua
AddCSLuaFile()



















MRP_Agent = MRP_Agent or {}
MRP_Agent.Version = "1.0.0"

local SHARED = { "mrp_agent/sh_config.lua" }
local SERVER_FILES = {
	"mrp_agent/sv_matricule.lua",
	"mrp_agent/sv_formations.lua",
	"mrp_agent/sv_badge.lua",
}
local CLIENT_FILES = {
	"mrp_agent/cl_matricule.lua",
	"mrp_agent/cl_plaque.lua",
	"mrp_agent/cl_badge.lua",
	"mrp_agent/cl_formations.lua",
}

local function load()
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
		for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
	end

	for _, f in ipairs(SHARED) do include(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(f) end
		print(("[mrp_agent] agents du R.P.D. v%s chargés"):format(MRP_Agent.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include(f) end
	end
end

if MRP and MRP.Settings and MRP.Net then
	load()
else
	if SERVER then
		for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
		for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
	end

	hook.Add("Initialize", "mrp_agent.load", function()
		hook.Remove("Initialize", "mrp_agent.load")
		load()
	end)
end

