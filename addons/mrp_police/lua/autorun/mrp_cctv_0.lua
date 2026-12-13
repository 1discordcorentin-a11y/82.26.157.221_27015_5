-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_cctv.lua
AddCSLuaFile()
















MRP_CCTV = MRP_CCTV or {}

local SHARED = { "sh_config.lua", "sh_settings.lua", "sh_mount.lua", "sh_darkrp.lua", "sh_public.lua" }
local SERVER_FILES = { "sv_cctv.lua", "sv_net.lua", "sv_public.lua" }
local CLIENT_FILES = { "cl_feed.lua", "cl_menu.lua", "cl_public.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_cctv/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_cctv/" .. f) end
end











local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) or not MRP.Settings then
		ErrorNoHalt("[mrp_cctv] mrp_core absent : addon non chargé\n")
		return
	end

	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_cctv/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_cctv/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_cctv/" .. f) end
	end
end

if istable(MRP) and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_CCTV.Boot", boot)
end

