-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_police.lua












AddCSLuaFile()

MRP_Police = MRP_Police or {}
MRP_Police.Version = "0.1.0"

local SHARED = {
	"mrp_police/sh_config.lua",
	"mrp_police/sh_settings.lua",
	"mrp_police/sh_state.lua",
	"mrp_police/sh_code.lua",
	"mrp_police/sh_accueil.lua",
	"mrp_police/sh_phone.lua",
	"mrp_police/sh_matraque.lua",
	"mrp_police/sh_detecteur.lua",
	"mrp_police/sh_taser.lua",
}

local SERVER_FILES = {
	"mrp_police/sv_journal.lua",
	"mrp_police/sv_cuffs.lua",
	"mrp_police/sv_actions.lua",
	"mrp_police/sv_code.lua",
	"mrp_police/sv_prison.lua",
	"mrp_police/sv_greffe.lua",
	"mrp_police/sv_plaintes.lua",
	"mrp_police/sv_poste.lua",
	"mrp_police/sv_portes.lua",
	"mrp_police/sv_admin.lua",
	"mrp_police/sv_setup.lua",
	"mrp_police/sv_matraque.lua",
	"mrp_police/sv_taser.lua",
	"mrp_police/sv_megaphone.lua",
	"mrp_police/sv_detecteur.lua",
	"mrp_police/sv_avis.lua",
	"mrp_police/sv_perquisition.lua",
}

local CLIENT_FILES = {
	"mrp_police/cl_pose.lua",
	"mrp_police/cl_hud.lua",
	"mrp_police/cl_greffe.lua",
	"mrp_police/cl_poste.lua",
	"mrp_police/cl_code.lua",
	"mrp_police/cl_setup.lua",
	"mrp_police/cl_admin.lua",
	"mrp_police/cl_matraque.lua",
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if not MRP or not MRP.Net or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_police] mrp_core introuvable : police non chargée.\n")
		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		for _, path in ipairs(CLIENT_FILES) do include(path) end
	end

	MRP_Police.Booted = true

	hook.Run("MRP_Police.Loaded")

	MsgC(Color(77, 157, 253), ("[mrp_police] v%s chargée.\n"):format(MRP_Police.Version))
end

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Police.Boot", boot)
end

