-- oink.industries
-- lua source: addons/mrp_voix/lua/mrp_talkie/sh_config.lua






















MRP_Talkie = MRP_Talkie or {}

local T = MRP_Talkie

T.TALKIE  = "weapon_mrp_talkie"
T.SCANNER = "weapon_mrp_scanner"

 
T.NW_CHAN = "mrp_talkie_ch"    
T.NW_TX   = "mrp_talkie_tx"    
T.NW_SCAN = "mrp_talkie_sc"    
T.NW_MUTE = "mrp_talkie_mu"    

 
 
 
 
 
 
 
 
 
 
 
 

local POLICE = "police, motard, acu, swat, commandantswat, chief"

T.CanauxDepart = {
	{ key = "police", freq = "101.1", label = "Police", help = "Trafic courant des agents",
		metiers = POLICE, scanner = true, actif = true },
	{ key = "cmd", freq = "101.5", label = "Commandement", help = "Chef de la police, maire et sa garde. Chiffré",
		metiers = "chief, mayor, gardemaire", scanner = false, actif = true },
	{ key = "ems", freq = "102.3", label = "Secours", help = "Médecins et ambulanciers",
		metiers = "medic, chefems", scanner = true, actif = true },
	{ key = "rfd", freq = "102.7", label = "Pompiers", help = "Pompiers du R.F.D.",
		metiers = "pompier, chefrfd", scanner = true, actif = true },
	 
	{ key = "brinks", freq = "103.7", label = "Brinks", help = "Convoyeurs de fonds",
		metiers = "convoyeur", scanner = true, actif = true },
	{ key = "inter", freq = "104.0", label = "Inter-services", help = "Police et secours ensemble",
		metiers = POLICE .. ", medic, chefems, pompier, chefrfd", scanner = false, actif = true },
}

T.Channels = T.Channels or {}
T.ById = T.ById or {}

local function metierDe(ply)
	local t = IsValid(ply) and RPExtraTeams and RPExtraTeams[ply:Team()]
	return t and t.command
end

 
function T.RebuildChannels()
	local rows = MRP and MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_talkie", "canaux")
	if not istable(rows) then rows = T.CanauxDepart end

	local list, byId = {}, {}

	for _, row in ipairs(rows) do
		if istable(row) and isstring(row.key) and row.key ~= "" and row.actif ~= false then
			local set = {}
			for cmd in string.gmatch(tostring(row.metiers or ""), "[^,%s]+") do set[cmd] = true end

			local ch = {
				id = row.key, freq = tostring(row.freq or ""), label = tostring(row.label or row.key),
				help = tostring(row.help or ""), scannable = row.scanner == true, order = #list + 1,
				allow = function(ply)
					local cmd = metierDe(ply)
					return cmd ~= nil and set[cmd] == true
				end,
			}

			list[#list + 1] = ch
			byId[ch.id] = ch
		end
	end

	 
	table.Empty(T.Channels)
	table.Empty(T.ById)
	for i, ch in ipairs(list) do T.Channels[i] = ch end
	for id, ch in pairs(byId) do T.ById[id] = ch end
end

T.RebuildChannels()

hook.Add("MRP.SettingChanged", "MRP_Talkie.Canaux", function(addon, key)
	if addon == "mrp_talkie" and key == "canaux" then T.RebuildChannels() end
end)

hook.Add("MRP.SettingsLoaded", "MRP_Talkie.Canaux", function() T.RebuildChannels() end)

 
 
 
 
 
 

T.FREE_MIN = 1400
T.FREE_MAX = 1499

 
function T.FreeId(text)
	local n = tonumber((string.gsub(tostring(text or ""), ",", ".")))
	if not n then return nil end

	local tenths = math.floor(n * 10 + 0.5)
	if tenths < T.FREE_MIN or tenths > T.FREE_MAX then return nil end

	return "f" .. tenths
end

 
function T.FreeTenths(id)
	if not isstring(id) then return nil end

	local tenths = tonumber(string.match(id, "^f(%d%d%d%d)$"))
	if not tenths or tenths < T.FREE_MIN or tenths > T.FREE_MAX then return nil end

	return tenths
end

 
function T.FreqOf(id)
	local ch = T.ById[id]
	if ch then return ch.freq end

	local tenths = T.FreeTenths(id)
	return tenths and string.format("%.1f", tenths / 10) or "?"
end

 
function T.LabelOf(id)
	local ch = T.ById[id]
	if ch then return ch.label end

	return T.FreeTenths(id) and "Bande libre" or "Inconnu"
end

 
 
 

 
function T.JobAllows(ply, ch)
	return ch ~= nil and ch.allow ~= nil and ch.allow(ply) == true
end

 
function T.IsServiceJob(ply)
	if not IsValid(ply) then return false end

	for _, ch in ipairs(T.Channels) do
		if T.JobAllows(ply, ch) then return true end
	end

	return false
end

 
 
function T.ServiceAllows(ply, ch)
	return T.JobAllows(ply, ch) and T.HasTalkie(ply)
end

 
function T.HasService(ply)
	return T.IsServiceJob(ply) and T.HasTalkie(ply)
end

function T.HasTalkie(ply)
	return IsValid(ply) and ply:HasWeapon(T.TALKIE)
end

function T.HasScanner(ply)
	return IsValid(ply) and ply:HasWeapon(T.SCANNER)
end

 
function T.CanTune(ply, id)
	if not IsValid(ply) or not isstring(id) then return false end

	local ch = T.ById[id]
	if ch then return T.ServiceAllows(ply, ch) end

	if not T.FreeEnabled() or not T.FreeTenths(id) then return false end

	return T.HasTalkie(ply)
end

 
function T.CanScan(ply, id)
	if not T.HasScanner(ply) or not isstring(id) then return false end

	local ch = T.ById[id]
	if ch then return ch.scannable == true end

	return T.FreeEnabled() and T.FreeTenths(id) ~= nil
end

 
function T.HasAny(ply)
	return T.HasTalkie(ply) or T.HasScanner(ply)
end

 
 
 

function T.ChannelOf(ply)
	local id = IsValid(ply) and ply:GetNW2String(T.NW_CHAN, "") or ""
	return id ~= "" and id or nil
end

function T.ScanOf(ply)
	local id = IsValid(ply) and ply:GetNW2String(T.NW_SCAN, "") or ""
	return id ~= "" and id or nil
end











T.Air = T.Air or {}    

function T.TransmittingOn(ply)
	if not IsValid(ply) then return nil end

	if CLIENT and ply ~= LocalPlayer() then return T.Air[ply] end

	if not ply:GetNW2Bool(T.NW_TX, false) then return nil end

	return T.ChannelOf(ply)
end













function T.Hears(listener, talker)
	if not T.Enabled() or listener == talker then return false end

	 
	 
	if not listener:Alive() then return false end

	local id = T.TransmittingOn(talker)
	if not id then return false end

	if SERVER and (not talker:Alive() or not T.CanTune(talker, id)) then return false end

	if T.ChannelOf(listener) == id and T.CanTune(listener, id) then return true end
	if T.ScanOf(listener) == id and T.CanScan(listener, id) then return true end

	return false
end






function T.Transmitting(talker)
	return T.Enabled() and T.TransmittingOn(talker) ~= nil
end






local function bridge()
	if MRP_Voice and MRP_Voice.AddBridge then
		MRP_Voice.AddBridge("talkie", T.Hears, T.Transmitting)
	end
end

bridge()
hook.Add("Initialize", "MRP_Talkie.Bridge", bridge)

 
 
 

T.Defaults = {
	enabled           = true,
	urgence_cooldown  = 60,
	urgence_time      = 90,
	talkie_price      = 450,
	scanner_price     = 2500,
	beeps             = true,
	static_bed        = true,    
	static_volume     = 0.35,
	 
	 
	 
	 
	bande_libre       = false,
	alternat          = false,
	 
	 
	 
	 
	touches_hud       = true,
}

 
T.Sound = {
	On     = "modernlyrp/talkie/radio_on.ogg",        
	Off    = "modernlyrp/talkie/radio_off.ogg",       
	Static = "modernlyrp/talkie/radio_souffle.wav",   
	 
	 
	Urgence = "modernlyrp/talkie/urgence_01.ogg",
}

function T.Opt(key)
	if MRP and MRP.Settings then
		local v = MRP.Settings.Get("mrp_talkie", key)
		if v ~= nil then return v end
	end

	return T.Defaults[key]
end

function T.Enabled() return T.Opt("enabled") == true end

 
function T.FreeEnabled() return T.Opt("bande_libre") == true end

 
 
function T.PushToTalk() return T.Opt("alternat") == true end

 
 
 
function T.Muted(ply)
	return IsValid(ply) and ply:GetNW2Bool(T.NW_MUTE, false) == true
end

 
 
function T.ShowsKeys(ply)
	if not T.Enabled() or T.Opt("touches_hud") ~= true then return false end

	return IsValid(ply) and T.HasTalkie(ply) == true
end

 
 
 
function T.CanBuyScanner(ply)
	if MRP and MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "illegal") end

	return metierDe(ply) == "citoyen"
end

if MRP and MRP.Settings then
	local Settings = MRP.Settings

	Settings.Addon("mrp_talkie", "Radio",
		"Radio des métiers, talkies civils et scanner.", "mic")

	Settings.Register("mrp_talkie", {
		key = "enabled", type = "bool", default = T.Defaults.enabled,
		label = "Radio",
		help = "Coupée, plus personne n'émet ni ne reçoit (la voix de proximité reste)",
	})

	Settings.Register("mrp_talkie", {
		key = "alternat", type = "bool", default = T.Defaults.alternat,
		label = "Touche dédiée pour parler à la radio",
		help = "Coupé (par défaut) : radio allumée, le joueur parle avec sa touche de voix habituelle "
			.. "et une seule touche allume ou éteint la radio. Activé : il faut tenir la touche « Parler à la radio »",
	})

	Settings.Register("mrp_talkie", {
		key = "touches_hud", type = "bool", default = T.Defaults.touches_hud,
		label = "Rappel des touches dans le HUD",
		help = "Affiche les touches « Allumer / éteindre la radio » et « Couper mon micro radio » "
			.. "à tout joueur qui a un talkie sur lui, quel que soit son métier",
	})

	Settings.Register("mrp_talkie", {
		key = "bande_libre", type = "bool", default = T.Defaults.bande_libre,
		label = "Bande libre",
		help = "Cent fréquences ouvertes à tous les talkies (140.0 à 149.9). Coupée par défaut : "
			.. "la radio n'a que les canaux du métier",
	})

	Settings.Register("mrp_talkie", {
		key = "beeps", type = "bool", default = T.Defaults.beeps,
		label = "Bips d'alternat",
		help = "Un déclic au début et à la fin de chaque émission",
	})

	Settings.Register("mrp_talkie", {
		key = "static_bed", type = "bool", default = T.Defaults.static_bed,
		label = "Souffle de fond",
		help = "Un léger grésillement chez ceux qui écoutent par radio, le temps de l'émission",
	})

	Settings.Register("mrp_talkie", {
		key = "static_volume", type = "number", default = T.Defaults.static_volume,
		min = 0.05, max = 1, decimals = 2,
		label = "Volume du souffle",
	})

	Settings.Register("mrp_talkie", {
		key = "urgence_cooldown", type = "number", default = T.Defaults.urgence_cooldown,
		min = 10, max = 600, decimals = 0, suffix = " s",
		label = "Délai entre deux urgences",
		help = "Par joueur : le bouton d'urgence ne se spamme pas",
	})

	Settings.Register("mrp_talkie", {
		key = "urgence_time", type = "number", default = T.Defaults.urgence_time,
		min = 15, max = 300, decimals = 0, suffix = " s",
		label = "Durée du marqueur d'urgence",
		help = "Temps pendant lequel la position de l'agent reste affichée à son canal",
	})

	Settings.Register("mrp_talkie", {
		key = "talkie_price", type = "number", default = T.Defaults.talkie_price,
		min = 0, max = 100000, decimals = 0, suffix = " $",
		label = "Prix du talkie civil",
		help = "Au F4, rubrique Communication. Bande libre seulement",
	})

	Settings.Register("mrp_talkie", {
		key = "scanner_price", type = "number", default = T.Defaults.scanner_price,
		min = 0, max = 500000, decimals = 0, suffix = " $",
		label = "Prix du scanner",
		help = "Écoute Police, Secours et Brinks (et la bande libre si elle est ouverte), sans pouvoir émettre",
	})

	Settings.Register("mrp_talkie", {
		key = "canaux", type = "rows", default = T.CanauxDepart, depart = true, maxrows = 24, maxkey = 12, lowerkey = true,
		label = "Canaux de service",
		help = "Un canal par ligne : son identifiant court (ne plus le changer une fois en service), sa fréquence, "
			.. "les métiers qui l'ouvrent avec leur talkie, et s'il se capte au scanner. L'ordre est celui du menu ; "
			.. "le premier canal d'un métier est celui sur lequel sa radio s'allume. Décocher Actif retire un canal "
			.. "sans l'effacer. Le scanner s'achète selon le droit « illégal » (Métiers > Droits des métiers).",
		addlabel = "Ajouter un canal",
		columns = {
			{ key = "freq", label = "Fréquence", type = "text", maxlen = 8, default = "" },
			{ key = "label", label = "Nom", type = "text", maxlen = 24, default = "" },
			{ key = "help", label = "Description", type = "text", maxlen = 64, default = "" },
			{ key = "metiers", label = "Métiers", type = "jobs", maxrows = 64, default = "" },
			{ key = "scanner", label = "Se capte au scanner", type = "bool", default = false },
			{ key = "actif", label = "Actif", type = "bool", default = true },
		},
	})
end

