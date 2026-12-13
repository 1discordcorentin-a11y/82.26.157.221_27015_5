-- oink.industries
-- lua source: addons/mrp_intro/lua/mrp_intro/sh_settings.lua










MRP_Intro = MRP_Intro or {}

local CFG = MRP_Intro.Config

 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_intro", key)

	if value == nil then return fallback end

	return value
end

 
function MRP_Intro.Enabled()
	return setting("enabled", CFG.Enabled) == true
end

 
 
 
function MRP_Intro.NewcomerMinutes()
	return math.Clamp(tonumber(setting("newcomer_minutes", CFG.NewcomerMinutes)) or 60, 0, 6000)
end

 
function MRP_Intro.MusicVolume()
	return math.Clamp(tonumber(setting("music_volume", CFG.MusicVolume)) or 70, 0, 100) / 100
end

 
function MRP_Intro.VoiceVolume()
	return math.Clamp(tonumber(setting("voice_volume", CFG.VoiceVolume)) or 100, 0, 100) / 100
end

 
function MRP_Intro.MusicUnderVoice()
	return math.Clamp(tonumber(setting("music_under_voice", CFG.MusicUnderVoice)) or 35, 0, 100) / 100
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_intro", "Cinématique d'arrivée",
	"Ce que voit un joueur à sa toute première connexion.", "star")

MRP.Settings.Register("mrp_intro", {
	key = "enabled",
	type = "bool",
	default = CFG.Enabled,
	label = "Lancer l'intro aux nouveaux joueurs",
	help = "Éteinte, personne ne la reçoit automatiquement ; /intro la rejoue toujours.",
})

MRP.Settings.Register("mrp_intro", {
	key = "newcomer_minutes",
	type = "number",
	default = CFG.NewcomerMinutes,
	min = 0, max = 600, decimals = 0, suffix = " min",
	label = "Nouveau joueur jusqu'à",
	help = "Au-delà de ce temps de jeu, un joueur est un habitué : il ne la " ..
		"reçoit pas, même s'il ne l'a jamais vue. C'est ce qui évite de la " ..
		"montrer à tous ceux qui jouaient avant son installation. 0 : aucune limite.",
})

MRP.Settings.Register("mrp_intro", {
	key = "music_volume",
	type = "number",
	default = CFG.MusicVolume,
	min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Volume de la musique",
	help = "S'ajoute au volume général du joueur.",
})

MRP.Settings.Register("mrp_intro", {
	key = "voice_volume",
	type = "number",
	default = CFG.VoiceVolume,
	min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Volume de la voix off",
	help = "La voix qui accompagne les plans qui en ont une.",
})

MRP.Settings.Register("mrp_intro", {
	key = "music_under_voice",
	type = "number",
	default = CFG.MusicUnderVoice,
	min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Musique sous la voix",
	help = "Ce qu'il reste de la musique pendant que la voix parle. Elle descend " ..
		"et remonte en douceur ; 100 % : elle ne bouge pas.",
})

MRP.Settings.Register("mrp_intro", {
	key = "edit",
	type = "action",
	label = "Plans de l'intro",
	help = "Cadrer les plans en se plaçant dans la ville, écrire leurs textes. " ..
		"Même fenêtre que la commande /introedit.",
	button = "Ouvrir l'éditeur",
	icon = "edit",
	variant = "primary",
	onClick = CLIENT and function() MRP_Intro.OpenEditor() end or nil,
})

MRP.Settings.Register("mrp_intro", {
	key = "play",
	type = "action",
	label = "Voir l'intro",
	help = "La lance pour vous, comme un joueur qui arrive : caméra, musique, textes.",
	button = "Lancer",
	icon = "chevronright",
	variant = "secondary",
	onClick = CLIENT and function() RunConsoleCommand("mrp_intro") end or nil,
})

