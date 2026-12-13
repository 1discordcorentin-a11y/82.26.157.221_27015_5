-- oink.industries
-- lua source: addons/mrp_medic/lua/autorun/mrp_medic.lua











AddCSLuaFile()

MRP_Medic = MRP_Medic or {}
MRP_Medic.Version = "0.2.0"

local SHARED = {
	"mrp_medic/sh_config.lua",
	"mrp_medic/sh_settings.lua",
	"mrp_medic/sh_state.lua",
	"mrp_medic/sh_wounds.lua",
	"mrp_medic/sh_darkrp.lua",
	"mrp_medic/sh_npc.lua",
}

local SERVER_FILES = {
	"mrp_medic/sv_fx.lua",
	"mrp_medic/sv_down.lua",
	"mrp_medic/sv_wounds.lua",
	"mrp_medic/sv_games.lua",
	"mrp_medic/sv_care.lua",
	"mrp_medic/sv_transport.lua",
	"mrp_medic/sv_hospital.lua",
	"mrp_medic/sv_npc.lua",
	"mrp_medic/sv_missions.lua",
}

local CLIENT_FILES = {
	"mrp_medic/cl_fx.lua",
	"mrp_medic/cl_wounds.lua",
	"mrp_medic/cl_down.lua",
	"mrp_medic/cl_medic.lua",
	"mrp_medic/cl_admin.lua",
	"mrp_medic/cl_npc.lua",
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if not MRP or not MRP.Net or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_medic] mrp_core introuvable : médecine non chargée.\n")
		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		for _, path in ipairs(CLIENT_FILES) do include(path) end
	end

	MRP_Medic.Booted = true

	hook.Run("MRP_Medic.Loaded")

	MsgC(Color(237, 107, 82), ("[mrp_medic] v%s chargée.\n"):format(MRP_Medic.Version))
end

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Medic.Boot", boot)
end

