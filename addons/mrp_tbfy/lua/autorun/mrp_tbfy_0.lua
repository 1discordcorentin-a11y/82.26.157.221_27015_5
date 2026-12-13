-- oink.industries
-- lua source: addons/mrp_tbfy/lua/autorun/mrp_tbfy.lua



































AddCSLuaFile()

MRP_TBFY = MRP_TBFY or {}
MRP_TBFY.Version = "0.5.0"

 
 
local MATRAQUE = "mrp_tbfy/sh_matraque.lua"
local avecMatraque = file.Exists(MATRAQUE, "LUA")

if SERVER then
	if avecMatraque then AddCSLuaFile(MATRAQUE) end
	AddCSLuaFile("mrp_tbfy/sh_textes.lua")
	AddCSLuaFile("mrp_tbfy/cl_hud.lua")
	AddCSLuaFile("mrp_tbfy/cl_menus.lua")
end

include("mrp_tbfy/sh_textes.lua")
if avecMatraque then include(MATRAQUE) end

if SERVER then
	 
	include("mrp_tbfy/sv_serveur.lua")
	include("mrp_tbfy/sv_connexion.lua")
else
	include("mrp_tbfy/cl_hud.lua")
	include("mrp_tbfy/cl_menus.lua")
end

 
function MRP_TBFY.AuDemarrage(id, fn)
	local function run() if RKS_GetLang then fn() end end

	hook.Add("Initialize", "MRP_TBFY." .. id, function() run() end)
	hook.Add("InitPostEntity", "MRP_TBFY." .. id, function() run() end)

	run()
end

























MRP_TBFY.Reglages = {
	attache_duree   = { type = "number", defaut = 3,  min = 1, max = 30,  label = "Temps pour attacher (s)" },
	baillonner      = { type = "bool",   defaut = true, label = "Bâillonner" },
	bander          = { type = "bool",   defaut = true, label = "Bander les yeux" },
	fouiller        = { type = "bool",   defaut = true, label = "Fouiller et voler" },
	assommer        = { type = "bool",   defaut = true, label = "Assommer" },
	assomme_duree   = { type = "number", defaut = 20, min = 5, max = 120, label = "Durée d'un assommage (s)" },
	vol_armes       = { type = "bool",   defaut = true, label = "Voler les armes d'un joueur attaché",
		aide = "Jamais les armes données par son métier." },
	lenteur_attache = { type = "number", defaut = 3,  min = 1, max = 10,  label = "Lenteur d'un joueur attaché",
		aide = "2 : il avance deux fois moins vite." },
	lenteur_trainer = { type = "number", defaut = 3,  min = 1, max = 10,  label = "Lenteur de celui qui traîne" },
}

local ORDRE_REGLAGES = { "attache_duree", "baillonner", "bander", "fouiller", "assommer", "assomme_duree", "vol_armes", "lenteur_attache", "lenteur_trainer" }

local function reglage(cle)
	local d = MRP_TBFY.Reglages[cle]
	local v = MRP and MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_tbfy", cle)
	if v == nil then return d.defaut end
	return v
end

MRP_TBFY.Reglage = reglage

local reglagesDeclares = false

function MRP_TBFY.DeclarerReglages()
	local S = MRP and MRP.Settings
	if reglagesDeclares or not (S and S.Register and S.Addon) then return end
	reglagesDeclares = true

	S.Addon("mrp_tbfy", "Enlèvement", "Attacher, bâillonner, bander, fouiller, assommer : ce que permettent "
		.. "les métiers qui ont droit à l'illégal (Métiers > Droits des métiers).", "lock")

	for _, cle in ipairs(ORDRE_REGLAGES) do
		local d = MRP_TBFY.Reglages[cle]
		S.Register("mrp_tbfy", { key = cle, type = d.type, default = d.defaut, min = d.min, max = d.max, decimals = 0,
			label = d.label, help = d.aide })
	end
end

function MRP_TBFY.PoserRegles()
	if not RKidnapConfig then return end

	RKidnapConfig.KnockoutTime = tonumber(reglage("assomme_duree")) or 20
	RKidnapConfig.AllowStealingWeapons = reglage("vol_armes") ~= false
	RKidnapConfig.RestrainedMovePenalty = tonumber(reglage("lenteur_attache")) or 3
	RKidnapConfig.DraggingMovePenalty = tonumber(reglage("lenteur_trainer")) or 3

	local function droits()
		return {
			RestrainTime = tonumber(reglage("attache_duree")) or 3,
			CanGag = reglage("baillonner") ~= false, CanBlind = reglage("bander") ~= false,
			CanSteal = reglage("fouiller") ~= false, CanKnockout = reglage("assommer") ~= false,
		}
	end
	local jobs = {}
	local J = MRP.Jobs

	if J and J.MetierPeut and RPExtraTeams then
		for t, job in pairs(RPExtraTeams) do
			if istable(job) and isstring(job.command) and J.MetierPeut(job.command, "illegal") then jobs[t] = droits() end
		end
	end

	local citoyen = TEAM_CITOYEN
	if next(jobs) == nil and isnumber(citoyen) and citoyen > 0 then jobs[citoyen] = droits() end
	if next(jobs) ~= nil then RKidnapConfig.Jobs = jobs end

	local configs = TBFY_SH and TBFY_SH.Configs and TBFY_SH.Configs.rkidnap
	local abri = configs and configs.RESTRAINS_BlacklistedJobs
	local staff = TEAM_MRP_STAFF

	if istable(abri) and isnumber(staff) and staff > 0 then
		if not istable(abri.Val) then abri.Val = {} end
		abri.Val[staff] = true
	end
end

local function poserReglesPlusTard(delai)
	timer.Simple(delai, function()
		if MRP_TBFY.PoserRegles then MRP_TBFY.PoserRegles() end
	end)
end

 
hook.Add("MRP.SettingChanged", "MRP_TBFY.Regles", function(addon, key)
	if not MRP_TBFY.PoserRegles then return end
	if (addon == "mrp_metiers" and key == "droit_illegal_exclus") or addon == "mrp_tbfy" then MRP_TBFY.PoserRegles() end
end)

MRP_TBFY.DeclarerReglages()
hook.Add("Initialize", "MRP_TBFY.Reglages", function() MRP_TBFY.DeclarerReglages() end)

hook.Add("loadCustomDarkRPItems", "MRP_TBFY.ReglesApresRKS", function() poserReglesPlusTard(5) end)
hook.Add("InitPostEntity", "MRP_TBFY.ReglesApresRKS", function() poserReglesPlusTard(10) end)









MRP_TBFY.Force = MRP_TBFY.Force or {}

function MRP_TBFY.PoserForce()
	if not SERVER then return end

	local hooks = hook.GetTable().playerCanChangeTeam or {}

	for _, nom in ipairs({ "TBFY_NoChangeJobSurrender", "RKS_RestrictTeamChange" }) do
		local fn = hooks[nom]

		if isfunction(fn) and fn ~= MRP_TBFY.Force[nom] then
			local orig = fn
			local env = function(ply, team, force)
				if force then return end
				return orig(ply, team, force)
			end

			MRP_TBFY.Force[nom] = env
			hook.Add("playerCanChangeTeam", nom, env)
		end
	end
end

for _, id in ipairs({ "Textes", "HUD", "Menus", "Serveur", "Connexion", "Regles", "Matraque", "Force" }) do
	local fn = MRP_TBFY["Poser" .. id]
	if fn then MRP_TBFY.AuDemarrage(id, fn) end
end

