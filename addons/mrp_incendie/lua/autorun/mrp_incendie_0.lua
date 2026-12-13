-- oink.industries
-- lua source: addons/mrp_incendie/lua/autorun/mrp_incendie.lua
AddCSLuaFile()

























MRP_Incendie = MRP_Incendie or {}

local DIR = "mrp_incendie/"

local SHARED = { "sh_config.lua", "sh_settings.lua", "sh_core.lua" }
local SERVER_FILES = { "sv_fires.lua", "sv_place.lua", "sv_tools.lua", "sv_staff.lua" }
local CLIENT_FILES = { "cl_hud.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile(DIR .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(DIR .. f) end

	 
	resource.AddWorkshop("1598105059")
end

local function boot()
	if MRP_Incendie.Booted then return end

	if not (MRP and MRP.Net and MRP.Settings) then
		if SERVER then MsgC(Color(240, 68, 90), "[mrp_incendie] mrp_core introuvable : incendies non chargés.\n") end
		return
	end

	MRP_Incendie.Booted = true

	for _, f in ipairs(SHARED) do include(DIR .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include(DIR .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include(DIR .. f) end
	end

	MsgC(Color(237, 107, 82), "[mrp_incendie] chargé.\n")
end

if MRP and MRP.Net and MRP.Settings then boot() else hook.Add("Initialize", "MRP_Incendie.Boot", boot) end

