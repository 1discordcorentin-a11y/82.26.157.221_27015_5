-- oink.industries
-- lua source: addons/mrp_spawns/lua/autorun/mrp_spawns.lua










AddCSLuaFile()

MRP_Spawns = MRP_Spawns or {}
MRP_Spawns.Version = "1.0.0"

local SHARED = {
	"mrp_spawns/sh_settings.lua",
}

local SERVER_FILES = {
	"mrp_spawns/sv_spawns.lua",
}

local CLIENT_FILES = {
	"mrp_spawns/cl_spawns.lua",
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if not MRP or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_spawns] mrp_core introuvable : spawns non chargés.\n")
		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		for _, path in ipairs(CLIENT_FILES) do include(path) end
	end

	MsgC(Color(237, 107, 82), ("[mrp_spawns] v%s chargée.\n"):format(MRP_Spawns.Version))
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Spawns.Boot", boot)
end

