-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/sh_config.lua








local P = MRP_Perf
local S = MRP.Settings

P.ID = "mrp_perf"

P.Net = {
	Stats = MRP.Net.Register("mrp_perf.Stats"),   
	Staff = MRP.Net.Register("mrp_perf.Staff"),
	Report = MRP.Net.Register("mrp_perf.Report"),  
	Releve = MRP.Net.Register("mrp_perf.Releve"),  
}

 
 
P.PRIV = MRP.RegisterPrivilege("mrp_perf_status", "admin",
	"Voir l'état des performances du serveur (mrp_perf_status, onglet Serveur du module)")

function P.Setting(key)
	return S.Get(P.ID, key)
end

S.Addon(P.ID, "Performances",
	"Ce que le serveur fait pour tenir la charge, et le module que les joueurs ouvrent depuis le F4 ou le menu Échap pour gagner des images par seconde.",
	"gauge")

 
 
 

S.Register(P.ID, {
	key = "seats", type = "bool", default = true,
	label = "Sièges économes en réseau",
	help = "Places des véhicules Glide, chaises du casino, des ordinateurs et de la carte : un siège ne recalcule son animation que quand quelqu'un monte ou descend. Sans ça, chaque siège envoie des mises à jour à chaque tick, même vide.",
})

S.Register(P.ID, {
	key = "watch", type = "bool", default = true,
	label = "Garde anti-ralentissement",
	help = "Surveille la vitesse réelle du serveur. Quand elle reste sous le seuil plusieurs secondes de suite, le staff est prévenu et, selon la réaction choisie, les props de joueurs en mouvement sont gelés.",
})

S.Register(P.ID, {
	key = "watch_speed", type = "number", default = 75, min = 40, max = 95, suffix = " %",
	label = "Seuil de ralentissement",
	help = "Part de la vitesse normale en dessous de laquelle le serveur est jugé en difficulté. À 75 %, un serveur à 66 ticks est en alerte sous 50 ticks par seconde.",
})

S.Register(P.ID, {
	key = "watch_delay", type = "number", default = 3, min = 1, max = 15, suffix = " s",
	label = "Durée avant de réagir",
	help = "Un à-coup isolé (sauvegarde, connexion d'un joueur) ne doit pas déclencher la garde : il faut que le ralentissement dure.",
})

S.Register(P.ID, {
	key = "watch_action", type = "choice", default = "freeze",
	choices = {
		{ value = "notify", label = "Prévenir le staff seulement" },
		{ value = "freeze", label = "Prévenir et geler les props en mouvement" },
	},
	label = "Réaction",
	help = "Seuls les props posés par des joueurs et qui bougent sont gelés : ni les véhicules, ni les props de la carte, ni ce qu'un joueur tient. Leurs propriétaires sont prévenus.",
})

S.Register(P.ID, {
	key = "gc_pace", type = "bool", default = true,
	label = "Ramasse-miettes piloté",
	help = "Le nettoyage de la mémoire Lua se fait par petites tranches à chaque tick (1 ms au plus), dès que la mémoire a grossi d'un quart. Coupé, il attend que la mémoire double et rattrape d'un coup : des à-coups de 100 à 150 ms.",
})

 
 
 

S.Register(P.ID, {
	key = "player_module", type = "bool", default = true,
	label = "Module Performances des joueurs",
	help = "La fenêtre Performances, ouverte depuis le F4, le menu Échap ou une touche au choix du joueur. Coupé, chaque joueur retrouve ses réglages d'origine et le module disparaît des menus.",
})

S.Register(P.ID, {
	key = "suggest", type = "bool", default = true,
	label = "Proposer le module aux joueurs en difficulté",
	help = "Un joueur qui n'a rien activé et dont le jeu reste sous le seuil ci-dessous reçoit une notification, au plus une fois par semaine.",
})

S.Register(P.ID, {
	key = "default_preset", type = "choice", default = "off",
	choices = {
		{ value = "off", label = "Aucun : rien sans action du joueur" },
		{ value = "balanced", label = "Équilibré : multicœur, flou coupé, joueurs à plus de 115 m masqués" },
		{ value = "performance", label = "Performances" },
	},
	label = "Préréglage des nouveaux joueurs",
	help = "Ce que reçoit un joueur qui n'a encore rien choisi dans Performances. Dès qu'il choisit, son choix l'emporte. « Équilibré » allume le rendu multicœur chez tout le monde : la garde anti-plantage le coupe chez ceux qu'il fait planter.",
})

S.Register(P.ID, {
	key = "cull_min", type = "choice", default = "0",
	choices = {
		{ value = "0", label = "Aucune limite (jusqu'à 50 m)" },
		{ value = "4000", label = "Pas en deçà de 75 m" },
		{ value = "6000", label = "Pas en deçà de 115 m" },
		{ value = "off", label = "Interdit : tout le monde voit tout le monde" },
	},
	label = "Masquage des joueurs lointains",
	help = "Les joueurs peuvent ne plus dessiner les autres au-delà d'une distance. C'est un désavantage pour eux, mais le staff peut vouloir que tout le monde voie la même chose.",
})

S.Register(P.ID, {
	key = "suggest_fps", type = "number", default = 40, min = 20, max = 90, suffix = " FPS",
	label = "Seuil de proposition",
	help = "Images par seconde en dessous desquelles le module est proposé.",
})

 
 
 

S.Register(P.ID, {
	key = "releve", type = "bool", default = true,
	label = "Relevé des joueurs",
	help = "Toutes les 10 minutes de jeu, chaque joueur envoie une ligne : jeu en 32 ou 64 bits, images par seconde (médiane et 1 % les plus lentes), nombre de gels de plus de 100 ms et de plus d'une demi-seconde, et son ramasse-miettes (mémoire Lua au creux et au plus haut, déchets, cycles, gels qui tombent sur un cycle). Gardé dans data/mrp_perf/releves_*.csv, résumé par le bouton ci-dessous. Coût nul en jeu.",
})

S.Register(P.ID, {
	key = "journal", type = "bool", default = true,
	label = "Journal des performances",
	help = "Toutes les 10 minutes, tant qu'un joueur est connecté, une ligne est ajoutée dans data/mrp_perf/ : vitesse moyenne et minimale, joueurs, entités, sièges, props en mouvement, mémoire Lua. C'est ce qui permet de caler le seuil de la garde sur une semaine réelle.",
})

 
 
local function staffAction(action, arg, target, label)
	net.Start(P.Net.Staff)
		MRP.Net.WriteString(action, 16)
		net.WriteUInt(arg or 0, 8)
		MRP.Net.WriteString(target or "", 20)
		MRP.Net.WriteString(label or "", 16)
	net.SendToServer()
end

 
 
P.Scenarios = {
	{ id = "spawn", label = "Arrivée au spawn" },
	{ id = "centre", label = "Centre-ville avec du monde" },
	{ id = "casino", label = "Casino" },
	{ id = "commissariat", label = "Commissariat" },
	{ id = "appartement", label = "Appartement" },
	{ id = "conduite", label = "Conduite" },
	{ id = "telephone", label = "Téléphone ouvert" },
	{ id = "inventaire", label = "Inventaire ouvert" },
	{ id = "f4", label = "Menu F4 ouvert" },
	{ id = "libre", label = "Autre" },
}

S.Register(P.ID, {
	key = "probe", type = "bool", default = true,
	label = "Sonde de pics",
	help = "Quand un tick dure plus que le seuil ci-dessous, le serveur note ce qui a tourné dedans (hooks, messages, minuteurs, SQL, fichiers, ramasse-miettes, temps processeur) dans data/mrp_perf/pics_*.csv, et chronomètre fonction par fonction la connexion, la réapparition, la mort et le changement de métier de chaque joueur (data/mrp_perf/evenements_*.csv). Coût : un quart de microseconde par appel de hook venu du moteur, environ 2 ms par seconde à 24 joueurs.",
})

S.Register(P.ID, {
	key = "probe_ms", type = "number", default = 100, min = 50, max = 2000, suffix = " ms",
	label = "Seuil de la sonde",
	help = "Durée d'un tick au-delà de laquelle il est relevé. Un tick normal dure 45 ms à 22 ticks par seconde.",
})

S.Register(P.ID, {
	key = "profile", type = "action",
	label = "Profil des hooks et du réseau",
	help = "Pendant 30 secondes, chaque hook et chaque message réseau est chronométré. Le classement (quel addon coûte, et combien) s'affiche dans votre console et dans l'onglet Serveur du module, et il est gardé dans data/mrp_perf/. À lancer aux heures pleines.",
	button = "Profiler 30 s", icon = "gauge", variant = "primary",
	onClick = CLIENT and function() staffAction("profile", 30) end or nil,
})

S.Register(P.ID, {
	key = "journal_read", type = "action",
	label = "Lire le journal",
	help = "Les dernières 24 heures heure par heure (vitesse moyenne, pire vitesse, joueurs au plus haut), dans votre console.",
	button = "Afficher en console", icon = "layers", variant = "secondary",
	onClick = CLIENT and function() staffAction("journal", 24) end or nil,
})

S.Register(P.ID, {
	key = "status", type = "action",
	label = "État du serveur",
	help = "La même lecture que la commande mrp_perf_status, dans votre console.",
	button = "Afficher en console", icon = "layers", variant = "secondary",
	onClick = CLIENT and function() staffAction("status") end or nil,
})

S.Register(P.ID, {
	key = "client_profile", type = "action",
	label = "Profil du jeu d'un joueur",
	help = "Mesure pendant quelques secondes ce qui coûte dans le jeu d'un joueur connecté, ou dans le vôtre : durée des images, chaque hook, panneau et entité dessinée, déchets Lua. Rien ne s'ouvre chez lui. Le résultat arrive dans votre console et dans data/mrp_perf/clients/ sur le serveur.",
	button = "Mesurer un joueur", icon = "gauge", variant = "secondary",
	onClick = CLIENT and function()
		local choices = {}
		local me = LocalPlayer()

		for _, ply in player.Iterator() do
			if not ply:IsBot() then
				choices[#choices + 1] = { label = ply == me and ("Moi (" .. MRP.NomStaff(ply) .. ")") or MRP.NomStaff(ply),
					data = ply:SteamID64(), icon = "user", me = ply == me }
			end
		end

		table.sort(choices, function(a, b)
			if a.me ~= b.me then return a.me end

			return a.label:lower() < b.label:lower()
		end)

		MRP.Choose("Profil du jeu de...", choices, function(_, who, sid)
			local scenarios = {}

			for _, sc in ipairs(P.Scenarios) do
				scenarios[#scenarios + 1] = { label = sc.label, data = sc.id, icon = "target" }
			end

			MRP.Choose("Scénario", scenarios, function(_, scLabel, scenario)
				MRP.Choose("Durée de la mesure", {
					{ label = "10 secondes", data = 10, icon = "gauge" },
					{ label = "20 secondes", data = 20, icon = "gauge" },
					{ label = "30 secondes", data = 30, icon = "gauge" },
					{ label = "60 secondes", data = 60, icon = "gauge" },
				}, function(_, _, seconds)
					MRP.Choose("Détail", {
						{ label = "Par hook, panneau et entité", data = false, icon = "gauge" },
						{ label = "Et ligne par ligne (ralentit un peu le jeu)", data = true, icon = "layers" },
					}, function(_, _, lines)
						staffAction(lines and "clientl" or "client", seconds, sid, scenario)
					end)
				end, { subtitle = sid == LocalPlayer():SteamID64()
					and (scLabel .. " : la mesure part 5 s après ce clic. Fermez ce menu et jouez normalement.")
					or (who .. ", " .. scLabel .. " : la mesure part tout de suite, rien ne s'affiche chez lui.") })
			end, { subtitle = "Le même nom avant et après un correctif, pour comparer." })
		end, { subtitle = "Joueurs connectés" })
	end or nil,
})

S.Register(P.ID, {
	key = "probe_read", type = "action",
	label = "Lire la sonde de pics",
	help = "Les pics des dernières 24 heures, rangés par cause (attente, Lua, ramasse-miettes, moteur), puis les plus longs avec ce qui a tourné dedans, dans votre console.",
	button = "Afficher en console", icon = "layers", variant = "secondary",
	onClick = CLIENT and function() staffAction("pics", 24) end or nil,
})

S.Register(P.ID, {
	key = "releve_read", type = "action",
	label = "Lire le relevé des joueurs",
	help = "Les 7 derniers jours : part des jeux en 32 bits, images par seconde et gels par heure de jeu, en 32 et en 64 bits, puis les joueurs qui gèlent le plus. Dans votre console.",
	button = "Afficher en console", icon = "layers", variant = "secondary",
	onClick = CLIENT and function() staffAction("releve", 7) end or nil,
})

S.Register(P.ID, {
	key = "budget_read", type = "action",
	label = "Budget de connexion",
	help = "Ce que coûtent, fonction par fonction, l'arrivée d'un joueur, sa réapparition, sa mort, son changement de métier et son départ, d'après les derniers vrais joueurs. Dans votre console.",
	button = "Afficher en console", icon = "layers", variant = "secondary",
	onClick = CLIENT and function() staffAction("budget") end or nil,
})

 
 
 
if SERVER then AddCSLuaFile("mrp_perf/sh_patches.lua") end
if SERVER or file.Exists("mrp_perf/sh_patches.lua", "LUA") then include("mrp_perf/sh_patches.lua") end

 
 
 
if SERVER then
	AddCSLuaFile("mrp_perf/cl_releve.lua")
elseif file.Exists("mrp_perf/cl_releve.lua", "LUA") then
	include("mrp_perf/cl_releve.lua")
end

