-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/sh_tracker.lua




















local TR = MRP_GPS.Tracker or {}

MRP_GPS.Tracker = TR

TR.AmmoType = "mrp_gps_dart"

 
 
game.AddAmmoType({ name = TR.AmmoType, dmgtype = DMG_GENERIC, maxcarry = 24 })

if CLIENT then language.Add(TR.AmmoType .. "_ammo", "Capsules GPS") end

 
 
 

local DEFAULTS = {
	tracker_battery        = 30,     
	tracker_battery_police = 60,     
	tracker_max            = 2,      
	tracker_pose_time      = 4,      
	tracker_pulse          = 5,      
	tracker_notify_owner   = false,  
	tracker_illegal        = true,   
	search_time            = 6,      
	search_chance          = 60,     
	mechanic_time          = 3,      
	launcher_speed         = 2600,   
	launcher_range         = 2500,   
	launcher_gravity       = 35,     
	launcher_reload        = 1.5,    
	police_jobs            = "",     
}

TR.Defaults = DEFAULTS

function TR.Get(key)
	local v = MRP.Settings and MRP.Settings.Get("mrp_gps", key)

	if v == nil then return DEFAULTS[key] end

	return v
end

if MRP.Settings then
	local function num(key, label, help, min, max, decimals)
		MRP.Settings.Register("mrp_gps", { key = key, type = "number", default = DEFAULTS[key],
			min = min, max = max, decimals = decimals, label = label, help = help })
	end

	local function bool(key, label, help)
		MRP.Settings.Register("mrp_gps", { key = key, type = "bool", default = DEFAULTS[key],
			label = label, help = help })
	end

	num("tracker_battery", "Traceur civil : batterie (minutes)", "Au-delà, il s'éteint et disparaît du GPS. Il reste trouvable.", 1, 600)
	num("tracker_battery_police", "Traceur police : batterie (minutes)", "Même chose pour un traceur tiré par la police.", 1, 600)
	num("tracker_max", "Traceurs civils actifs par joueur", "Au-delà, la pose est refusée.", 1, 10)
	num("tracker_pose_time", "Temps de pose à la main (secondes)", "Clic gauche tenu, au contact du véhicule.", 1, 20)
	num("tracker_pulse", "Position toutes les… (secondes)", "1 : quasi continu. Plus long : une impulsion, plus de jeu.", 1, 60)
	bool("tracker_notify_owner", "Prévenir le propriétaire à la pose", "Sinon, il ne l'apprend qu'en trouvant le traceur.")
	bool("tracker_illegal", "Traceur civil illégal", "Trouvé par un policier en service : son poseur devient recherché.")
	num("search_time", "Fouille d'un véhicule (secondes)", "Roue {touche:+menu_context}, « Fouiller », au contact du véhicule.", 1, 30)
	num("search_chance", "Fouille : chances de trouver (%)", "Par traceur caché. Un mécanicien trouve toujours.", 0, 100)
	num("mechanic_time", "Fouille par un mécanicien (secondes)", "Le mécanicien trouve toujours.", 1, 30)
	num("launcher_speed", "Lance-traceur : vitesse (unités/s)", "Temps de vol : il faut anticiper une voiture qui roule.", 500, 8000)
	num("launcher_range", "Lance-traceur : portée (unités)", "Au-delà, la capsule tombe.", 200, 10000)
	num("launcher_gravity", "Lance-traceur : gravité (%)", "Part de la gravité du monde appliquée à la capsule.", 0, 100)
	num("launcher_reload", "Lance-traceur : délai entre deux tirs (secondes)", "La cassette porte quatre capsules ; les recharges viennent de l'armurerie.", 0.5, 30, 1)

	MRP.Settings.Register("mrp_gps", { key = "police_jobs", type = "jobs", default = "", maxlen = 200,
		label = "Métiers du lance-traceur", help = "Vide : toute la police (isCP)." })
end

 
 
 

 
function TR.VehicleOf(ent)
	for _ = 1, 4 do
		if not IsValid(ent) then return nil end
		if ent.IsGlideVehicle then return ent end

		ent = ent:GetParent()
	end
end

 
function TR.IsPolice(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local list = TR.Get("police_jobs")

	if isstring(list) and string.Trim(list) ~= "" then
		local job = ply.getJobTable and ply:getJobTable()
		local cmd = job and job.command and string.lower(job.command)

		for item in string.gmatch(string.lower(list), "[^,%s]+") do
			if item == cmd then return true end
		end

		return false
	end

	return ply.isCP and ply:isCP() == true or false
end

 
function TR.OnDuty(ply)
	if not IsValid(ply) then return false end

	return MRP.EnService(ply, ply.isCP and ply:isCP() == true or false)
end

function TR.IsMechanic(ply)
	return MRP_Tuning and MRP_Tuning.IsMechanic and MRP_Tuning.IsMechanic(ply) == true or false
end

 
TR.Reach = 110

 
 
 
 
 
 
 
 
 
 

local SND = "modernlyrp/gps/"

TR.Sounds = {
	["MRPGPS.Launcher.Fire"]    = { { "lanceur_tir1.ogg", "lanceur_tir2.ogg" }, 85, { 96, 104 }, CHAN_WEAPON },
	["MRPGPS.Launcher.Empty"]   = { "lanceur_vide.ogg",      60, 100 },
	["MRPGPS.Launcher.Deploy"]  = { "lanceur_sortie.ogg",    60, 100 },
	["MRPGPS.Launcher.Holster"] = { "lanceur_rangement.ogg", 55, 100 },
	["MRPGPS.Launcher.Eject"]   = { "cassette_ejecte.ogg",   65, { 98, 102 } },
	["MRPGPS.Launcher.Insert"]  = { "cassette_insere.ogg",   65, { 98, 102 } },
	["MRPGPS.Launcher.Arm"]     = { "lanceur_arme2.ogg",     65, 100, nil, 0.8 },
	["MRPGPS.Launcher.Lock"]    = { "telemetre_bip2.ogg",    50, 100, CHAN_STATIC, 0.45 },
	["MRPGPS.Dart.Fly"]         = { "capsule_vol.ogg",       75, { 95, 105 } },
	["MRPGPS.Dart.Hit"]         = { { "capsule_impact1.ogg", "capsule_impact2.ogg" }, 75, { 95, 105 } },
	["MRPGPS.Dart.Miss"]        = { "capsule_sol.ogg",       70, { 92, 108 } },
	["MRPGPS.Tracker.Active"]   = { "traceur_active2.ogg",   60, 100, nil, 0.5 },
	["MRPGPS.Tracker.Pose"]     = { "traceur_pose2.ogg",     55, { 97, 103 } },
	["MRPGPS.Tracker.Pull"]     = { "traceur_arrache.ogg",   65, { 95, 105 } },
	["MRPGPS.Tracker.Battery"]  = { "traceur_batterie2.ogg", 60, 100, nil, 0.5 },
	["MRPGPS.Box.Open"]         = { "boite_ouvre.ogg",       60, { 97, 103 } },
	["MRPGPS.Search.Loop"]      = { "fouille_boucle.wav",    60, 100, CHAN_STATIC },
}

for name, def in pairs(TR.Sounds) do
	local files = def[1]

	if istable(files) then
		local list = {}
		for i, f in ipairs(files) do list[i] = SND .. f end
		files = list
	else
		files = SND .. files
	end

	sound.Add({
		name = name,
		channel = def[4] or CHAN_AUTO,
		volume = def[5] or 1,
		level = def[2],
		pitch = def[3],
		sound = files,
	})
end

