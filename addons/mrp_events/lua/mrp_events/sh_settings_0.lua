-- oink.industries
-- lua source: addons/mrp_events/lua/mrp_events/sh_settings.lua

















MRP_Events = MRP_Events or {}

local CFG = MRP_Events.Config

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_events", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

 
 
 

function MRP_Events.Enabled()       return setting("enabled", true) == true end
function MRP_Events.GlobalMax()     return math.floor(num("global_max", 6, 1, 64)) end
function MRP_Events.SpeedFactor()   return num("speed", 1, 0.05, 10) end
function MRP_Events.SpotClearance() return num("clearance", CFG.SpotClearance, 16, 1024) end
function MRP_Events.UseDistance()   return num("use_distance", 128, 48, 512) end
function MRP_Events.SearchMove()    return num("search_move", 48, 8, 512) end
function MRP_Events.AllowDead()     return setting("allow_dead", false) == true end
function MRP_Events.MarkerRange()   return math.floor(num("marker_range", 220, 64, 1024)) end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_events", "Événements",
	"Ce qui apparaît tout seul sur la map, et ce que ça rapporte.", "sparkle")

local function register(def) MRP.Settings.Register("mrp_events", def) end

 
 
MRP.Settings.PoseButton("mrp_events",
	"Les lieux d'apparition se posent, se déplacent, changent de groupe et se retirent dans "
		.. "l'éditeur de pose ({touche:@mrp_pose}), qui les montre avec leur groupe.")

register({
	key = "enabled", type = "bool", default = true,
	label = "Événements actifs",
	help = "Décoché, plus rien n'apparaît. Ce qui est déjà posé reste " ..
		"jusqu'à sa disparition normale.",
})

register({
	key = "speed", type = "number", default = 1,
	min = 0.05, max = 10, decimals = 2, suffix = " ×",
	label = "Rythme général",
	help = "Multiplie tous les intervalles. 0,10 fait passer une heure " ..
		"d'attente à six minutes : c'est le réglage des tests, pas celui " ..
		"d'un serveur en production.",
})

register({
	key = "global_max", type = "number", default = 6,
	min = 1, max = 64, decimals = 0,
	label = "Entités posées en même temps",
	help = "Tous événements confondus. C'est le garde-fou qui empêche " ..
		"quinze cycles mal réglés de couvrir la map.",
})

register({
	key = "clearance", type = "number", default = CFG.SpotClearance,
	min = 16, max = 1024, decimals = 0, suffix = " u",
	label = "Distance entre deux apparitions",
	help = "Un lieu situé à moins de cette distance d'une entité déjà " ..
		"posée est considéré occupé.",
})

register({
	key = "use_distance", type = "number", default = 128,
	min = 48, max = 512, decimals = 0, suffix = " u",
	label = "Distance d'utilisation",
	help = "Au-delà, le serveur interrompt la fouille : c'est aussi ce qui " ..
		"empêche de fouiller à travers un mur.",
})

register({
	key = "search_move", type = "number", default = 48,
	min = 8, max = 512, decimals = 0, suffix = " u",
	label = "Tolérance de mouvement",
	help = "S'éloigner de plus que cela de l'endroit où la fouille a " ..
		"commencé l'interrompt.",
})

register({
	key = "allow_dead", type = "bool", default = false,
	label = "Récupérer en étant mort",
	help = "Décoché, un joueur mort ne déclenche rien, même en tombant dessus.",
})

register({
	key = "marker_range", type = "number", default = 220,
	min = 64, max = 1024, decimals = 0, suffix = " u",
	label = "Distance d'affichage de la plaque",
	help = "À partir de quelle distance l'étiquette au-dessus de l'entité " ..
		"apparaît.",
})

 
 
 
 
 
 

register({
	key = "edit", type = "action",
	label = "Événements",
	help = "Modèles, cycles, déclencheurs et effets. Même fenêtre que la " ..
		"commande mrp_events_editor.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_Events.OpenEditor() end or nil,
})

register({
	key = "clear", type = "action",
	label = "Retirer ce qui est posé",
	help = "Efface les entités d'événement présentes sur la map, sans " ..
		"jouer leurs effets de disparition. Les cycles repartent.",
	button = "Nettoyer", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Retirer ce qui est posé",
			"Les entités d'événement en place disparaîtront sans rien laisser.",
			function()
				net.Start("mrp_events.Spot")
					MRP.Net.WriteString("clear", 16)
					MRP.Net.WriteString("", 1)
				net.SendToServer()
			end)
	end or nil,
})

 
 
local function spotAction(action, value)
	net.Start("mrp_events.Spot")
		MRP.Net.WriteString(action, 16)
		MRP.Net.WriteString(value or "", 32)
	net.SendToServer()
end

register({
	key = "fire", type = "action",
	label = "Déclencher un événement",
	help = "Le pose tout de suite sur un lieu libre de son groupe, puis son cycle repart (geste de mrp_events_fire).",
	button = "Choisir…", icon = "play", variant = "secondary",
	onClick = CLIENT and function() spotAction("firelist") end or nil,
})

register({
	key = "purge", type = "action",
	label = "Ramasser ce que les effets ont posé",
	help = "Armes, munitions et entités laissées au sol par les événements (geste de mrp_events_purge).",
	button = "Ramasser", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Ramasser ce que les effets ont posé",
			"Tout ce que les événements ont laissé au sol disparaît, même ce qu'un joueur n'a pas encore ramassé.",
			function() spotAction("purge") end)
	end or nil,
})

register({
	key = "status", type = "action",
	label = "État des cycles",
	help = "Chaque événement, son prochain passage et ce qui l'empêche ; le détail part dans la console (geste de mrp_events_status).",
	button = "Voir l'état", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() spotAction("status") end or nil,
})

if CLIENT then
	 
	net.Receive("mrp_events.FireList", function()
		local list = MRP.Net.ReadTable() or {}

		if #list == 0 then return MRP.Notify("Aucun événement enregistré.", "info") end

		local choices = {}
		for i, e in ipairs(list) do
			choices[i] = { label = e.name .. (e.why and (" - " .. e.why) or ""), icon = e.why and "warning" or "play" }
		end

		MRP.Choose("Déclencher un événement", choices, function(index)
			local e = list[index]
			if e then spotAction("fire", tostring(e.id)) end
		end)
	end)
end


