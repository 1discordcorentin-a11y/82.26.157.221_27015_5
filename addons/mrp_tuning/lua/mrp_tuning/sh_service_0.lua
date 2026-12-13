-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_service.lua
































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.Service = T.Service or {}

local S = T.Service

S.VendorType = "service_garage"

 
 
S.Presets = {
	{ value = "police",   label = "Police",               title = "Garage - Police",   setting = "svc_jobs_police",   default = "police, motard, acu, swat, commandantswat, chief" },
	{ value = "secours",  label = "Secours médicaux",     title = "Garage - Secours",  setting = "svc_jobs_secours",  default = "medic, chefems" },
	{ value = "pompiers", label = "Pompiers",             title = "Garage - Pompiers", setting = "svc_jobs_pompiers", default = "pompier, chefrfd" },
	{ value = "mairie",   label = "Mairie",               title = "Garage - Mairie",   setting = "svc_jobs_mairie",   default = "mayor" },
	{ value = "tous",     label = "Tous les services",    title = "Garage de service" },
	{ value = "perso",    label = "Métiers choisis",      title = "Garage de service" },
}

S.PresetByID = {}
for _, p in ipairs(S.Presets) do S.PresetByID[p.value] = p end

S.Choices = {}
for _, p in ipairs(S.Presets) do S.Choices[#S.Choices + 1] = { value = p.value, label = p.label } end

 
S.MinTime = 3

 
 
 

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_tuning", key)
	if v == nil then return fallback end
	return v
end

function S.MaxTime()     return math.max(S.MinTime, tonumber(setting("svc_max_time", 45)) or 45) end
function S.Cooldown()    return math.max(0, tonumber(setting("svc_cooldown", 120)) or 120) end
function S.Radius()      return math.Clamp(tonumber(setting("svc_radius", 500)) or 500, 100, 2000) end
function S.Refuel()      return setting("svc_refuel", true) == true end
function S.RefuseWanted() return setting("svc_refuse_wanted", true) == true end

 
function S.JobSet(text)
	local set = {}

	for name in string.gmatch(string.lower(tostring(text or "")), "[^,;]+") do
		name = string.Trim(name)
		if name ~= "" then set[name] = true end
	end

	return set
end

 
function S.JobsOf(data)
	data = istable(data) and data or {}

	local preset = S.PresetByID[data.service or ""] or S.PresetByID.police

	if preset.value == "perso" then return S.JobSet(data.jobs) end

	if preset.value == "tous" then
		local set = {}

		for _, p in ipairs(S.Presets) do
			if p.setting then
				for k in pairs(S.JobSet(setting(p.setting, p.default))) do set[k] = true end
			end
		end

		return set
	end

	return S.JobSet(setting(preset.setting, preset.default))
end

 
function S.PlayerHasJob(ply, set)
	if not IsValid(ply) then return false end

	local job = ply.getJobTable and ply:getJobTable()
	local command = job and string.lower(job.command or "") or ""
	local name = string.lower(team.GetName(ply:Team()) or "")

	return (command ~= "" and set[command]) or (name ~= "" and set[name]) or false
end

if MRP.Settings then
	local function register(def) MRP.Settings.Register("mrp_tuning", def) end

	register({ key = "svc_section", type = "section", label = "Garages de service" })

	register({
		key = "svc_help", type = "action",
		label = "Garages de service",
		help = "Un PNJ par base (commissariat, hôpital, caserne, mairie) : on gare le véhicule devant lui, "
			.. "on appuie sur {touche:+use}, il le remet en état et fait le plein, gratuitement. Ils se posent dans "
			.. "l'éditeur de pose ({touche:@mrp_pose}), type « Garage de service » ; la fiche du PNJ ({touche:+use} en visant) choisit le service.",
		button = "Ouvrir l'éditeur de pose", icon = "tool",
		onClick = CLIENT and function() RunConsoleCommand("mrp_pose", "mrp_tuning") end or nil,
	})

	register({
		key = "svc_max_time", type = "number", default = 45, min = S.MinTime, max = 300, decimals = 0, suffix = " s",
		label = "Durée d'une remise en état complète",
		help = "Le temps pour une épave. Une réparation plus légère prend moins, au barème des réparations "
			.. "(1,5 s par 10 % de carrosserie, 2 s par 10 % de moteur, 5 s par pneu).",
	})

	register({
		key = "svc_cooldown", type = "number", default = 120, min = 0, max = 1800, decimals = 0, suffix = " s",
		label = "Délai entre deux passages d'un même véhicule",
		help = "Compté à la fin d'une remise en état. Évite de revenir au garage à chaque accrochage d'une poursuite.",
	})

	register({
		key = "svc_radius", type = "number", default = 500, min = 100, max = 2000, decimals = 0, suffix = " u",
		label = "Distance du véhicule au PNJ",
		help = "Le véhicule doit être garé à moins de cette distance du PNJ, et y rester pendant le travail.",
	})

	register({
		key = "svc_refuel", type = "bool", default = true,
		label = "Faire aussi le plein",
	})

	register({
		key = "svc_refuse_wanted", type = "bool", default = true,
		label = "Refuser un conducteur recherché",
	})

	for _, p in ipairs(S.Presets) do
		if p.setting then
			register({
				key = p.setting, type = "jobs", default = p.default, maxlen = 200,
				label = "Métiers : " .. p.label,
				help = "Les métiers servis par un garage réglé sur « " .. p.label .. " ».",
			})
		end
	end
end

 
 
 

local function registerVendor()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	MRP.Vendor.Register(S.VendorType, {
		label = "Garage de service",
		icon = "tool",
		defaultTitle = "Garage de service",
		model = "models/player/Group02/male_04.mdl",
		models = {
			"models/player/Group02/male_04.mdl",
			"models/player/Group02/male_06.mdl",
			"models/player/Group02/male_08.mdl",
		},
		robbable = false,
		tab = "mrp_tuning",

		 
		ownPose = true,

		canOpen = SERVER and function(ply, npc, entry)
			if not S.PlayerHasJob(ply, S.JobsOf(entry.data)) then
				return false, "Ce garage ne sert que les véhicules de son service."
			end
		end or nil,

		onOpen = SERVER and function(ply, npc, entry)
			if S.Start then S.Start(ply, npc, entry) end
		end or nil,

		 
		serves = SERVER and function(ply, npc, entry)
			local set = S.JobsOf(entry.data)

			if next(set) == nil then return nil end    

			return S.PlayerHasJob(ply, set)
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then registerVendor() end

hook.Add("MRP.VendorLoaded", "mrp_tuning.Service", registerVendor)

