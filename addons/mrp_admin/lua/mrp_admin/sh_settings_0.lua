-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/sh_settings.lua





































local A = MRP_Admin

 
local STAFF = { "moderateur_test", "moderateur", "admin", "superadmin" }

 
A.SettingDefaults = {
	duty_groups    = STAFF,
	wheel_groups   = STAFF,
	physgun_groups = STAFF,
	vision_groups  = STAFF,
	sanction_groups = STAFF,  
	jail_durations = "1 min, 5 min, 10 min, 30 min",  
	exempt_groups  = { "superadmin" },
	ultra_groups   = { "admin", "superadmin" },
	duty_powers    = true,    
	duty_teleport  = true,    
	duty_observe   = true,    
	duty_weapons   = { { key = "glide_instant_repair", value = "Réparation des véhicules" },
		{ key = "mrp_construction_inspecteur", value = "Inspection des fading doors" },
		{ key = "mrp_inventory_staff", value = "Fouille des joueurs" } },  
	physgun_props_duty = true,  
	faim_poste     = true,    
	immunite       = true,    
	ghost          = true,    
	noshadow       = true,
	lamp           = true,    
	silent         = true,    
	annonce_poste  = false,   
	sreport_duty   = true,    
	sreport_hors_poste = true,  
	sreport_prise_poste = true,  
	noclip_max     = 5,       
	undermap       = true,    
	undermap_delay = 1,       
	undermap_floor_auto = true,   
	undermap_floor_margin = 128,  
	undermap_floor = -1000,       
	annonce_duree  = 12,      
	undermap_bots  = true,    
	undermap_notify = true,   
	undermap_exempt_groups = { "admin", "superadmin" },
	tp_silent      = true,    
	echo_powers    = true,    
	echo_observe   = true,    
	echo_actions   = true,    
	echo_ranks     = true,    
	echo_sanctions = false,   
	hide_chat_cmd  = true,    
	tp_relay       = true,    
	refund_deaths  = 3,       
	refund_exclude = { { key = "mrp_medic_down", value = "À terre (mrp_medic)" } },  
	achats_jours   = 14,      
	achats_plafond = 50000,   
	portes_auto    = true,    
	portes_auto_min = 15,     
	portes_auto_portee = 300,  
	portes_auto_joueurs = false,  
	portes_groupes = {},      
}

 
A.PortesSansGroupe = "__sans_groupe"    
A.PortesDesJoueurs = "__joueurs"        

 
function A.Setting(key)
	local v = MRP.Settings and MRP.Settings.Get("mrp_admin", key)

	if v == nil then return A.SettingDefaults[key] end

	return v
end

 
 
 
function A.InGroups(ply, key)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local list = A.Setting(key)

	if not istable(list) then return false end

	local group = string.lower(ply:GetUserGroup() or "")

	for _, g in ipairs(list) do
		if g == group then return true end
	end

	return false
end











 
 
A.Sanctions = {
	{ id = "warn",   label = "Avertir",          icon = "warning" },
	{ id = "freeze", label = "Geler",            undo = "Dégeler",        icon = "lock",    gesture = "freeze" },
	{ id = "jail",   label = "Cellule",          undo = "Libérer",        icon = "key",     gesture = "jail" },
	{ id = "mute",   label = "Couper le chat",   undo = "Rendre le chat", icon = "message", gesture = "mute" },
	{ id = "gag",    label = "Couper la voix",   undo = "Rendre la voix", icon = "mic",     gesture = "gag" },
	{ id = "strip",  label = "Désarmer",         icon = "weapon",  gesture = "strip" },
	{ id = "slay",   label = "Tuer",             icon = "combat",  gesture = "slay" },
	{ id = "kick",   label = "Exclure",          icon = "logout",  gesture = "kick" },
	{ id = "ban",    label = "Bannir",           icon = "error",   gesture = "ban" },
}

 
function A.CanSanctionMenu(ply)
	return IsValid(ply) and MRP.HasAccess(ply, "mrp_admin_menu") == true
end

 
 
 
function A.JailDurations()
	local raw = A.Setting("jail_durations")
	local out, seen = {}, {}

	for part in string.gmatch(isstring(raw) and raw or "", "[^,;]+") do
		local n, unit = string.match(string.lower(string.Trim(part)), "^(%d+)%s*(%a*)$")
		n = tonumber(n)

		local mult = ({ [""] = 60, s = 1, sec = 1, min = 60, mn = 60, m = 60, h = 3600 })[unit or ""]

		if n and n > 0 and mult then
			local secs = math.min(n * mult, 24 * 3600)

			if not seen[secs] then
				seen[secs] = true
				out[#out + 1] = secs
			end
		end
	end

	table.sort(out)

	return out
end

 
function A.JailText(secs)
	if secs <= 0 then return "jusqu'à libération" end
	if secs < 60 then return secs .. " s" end
	if secs < 3600 then return math.floor(secs / 60) .. " min" end

	local h, m = math.floor(secs / 3600), math.floor((secs % 3600) / 60)

	return h .. " h" .. (m > 0 and (" " .. m) or "")
end







A.PRIV_SOLDES = "mrp_admin_soldes"
MRP.RegisterPrivilege(A.PRIV_SOLDES, "admin", "Voir les soldes bancaires des joueurs (menu des sanctions, vision staff)")















A.PRIV_REMBOURSER_VOIR = "mrp_admin_rembourser_voir"
MRP.RegisterPrivilege(A.PRIV_REMBOURSER_VOIR, "admin", "Voir ce qu'un joueur avait sur lui à ses dernières morts (menu des sanctions)")

A.PRIV_REMBOURSER = "mrp_admin_rembourser"
MRP.RegisterPrivilege(A.PRIV_REMBOURSER, "admin", "Rembourser à un joueur les armes perdues à sa mort (menu des sanctions)")

A.PRIV_REMBOURSER_EQUIP = "mrp_admin_rembourser_equipement"
MRP.RegisterPrivilege(A.PRIV_REMBOURSER_EQUIP, "admin", "Rembourser à un joueur les munitions et l'armure perdues à sa mort (menu des sanctions)")









A.PRIV_ACHATS = "mrp_admin_rembourser_achats"
MRP.RegisterPrivilege(A.PRIV_ACHATS, "admin", "Rembourser en dollars un achat d'un joueur, jusqu'au plafond (Modernly Menu, Économie)")

A.PRIV_ACHATS_GROS = "mrp_admin_rembourser_achats_gros"
MRP.RegisterPrivilege(A.PRIV_ACHATS_GROS, "superadmin", "Rembourser en dollars un achat au-delà du plafond (Modernly Menu, Économie)")

 
 
 
 
function A.AchatsDroits(qui)
	if qui == nil then return { voir = true, rembourser = true, gros = true } end

	local function a(priv)
		if isentity(qui) then return IsValid(qui) and MRP.HasAccess(qui, priv) == true end

		local Mod = A.Mod

		return isstring(qui) and istable(Mod) and isfunction(Mod.GroupAccess) and isfunction(Mod.GroupOfID)
			and Mod.GroupAccess(Mod.GroupOfID(qui), priv) == true
	end

	local gros = a(A.PRIV_ACHATS_GROS)
	local rembourser = gros or a(A.PRIV_ACHATS)

	return { voir = rembourser or a(A.PRIV_REMBOURSER_VOIR), rembourser = rembourser, gros = gros }
end

 
function A.RefundRights(ply)
	if not IsValid(ply) then return { voir = true, armes = true, equipement = true } end

	local armes = MRP.HasAccess(ply, A.PRIV_REMBOURSER)
	local equipement = MRP.HasAccess(ply, A.PRIV_REMBOURSER_EQUIP)

	return {
		armes = armes,
		equipement = equipement,
		voir = armes or equipement or MRP.HasAccess(ply, A.PRIV_REMBOURSER_VOIR),
	}
end

 
 
A.DefaultScale = {
	{ key = "Refus d'obtempérer au staff",        value = "exclusion" },
	{ key = "Nom RP inapproprié",                 value = "exclusion" },
	{ key = "Meurtre sans raison (RDM) répété",   value = "3 j" },
	{ key = "Freekill / prop kill",               value = "3 j" },
	{ key = "Insultes",                           value = "7 j" },
	{ key = "Troll, anti-RP volontaire",          value = "7 j" },
	{ key = "Exploitation de bug",                value = "14 j" },
	{ key = "Propos racistes, discriminatoires",  value = "30 j" },
	{ key = "Mass RDM, freekill de masse",        value = "définitif" },
	{ key = "Contournement de ban",               value = "définitif" },
	{ key = "Triche (cheat, script)",             value = "définitif" },
}

local UNITS = {
	min = 1, mn = 1, m = 1,
	h = 60,
	j = 1440, d = 1440,
	sem = 10080, w = 10080,
}

 
 
 
function A.ParsePenalty(text)
	if not isstring(text) then return nil end

	local s = string.lower(string.Trim(text))

	if s == "exclusion" or s == "kick" or s == "exclure" then return { kind = "kick" } end

	if s == "définitif" or s == "definitif" or s == "perm" or s == "0" then
		return { kind = "ban", minutes = 0 }
	end

	local n, unit = string.match(s, "^(%d+)%s*(%a*)$")

	n = tonumber(n)

	if not n or n <= 0 then return nil end

	local mult = UNITS[unit ~= "" and unit or "min"]

	if not mult then return nil end

	return { kind = "ban", minutes = math.min(n * mult, 10 * 365 * 1440) }
end

 
function A.Scale()
	local raw = MRP.Settings and MRP.Settings.Get("mrp_admin", "scale")

	if not istable(raw) then raw = A.DefaultScale end

	local out = {}

	for _, row in ipairs(raw) do
		local p = A.ParsePenalty(row.value)

		if p and isstring(row.key) and row.key ~= "" then
			out[#out + 1] = { label = row.key, kind = p.kind, minutes = p.minutes }
		end
	end

	return out
end

 
function A.PenaltyText(p)
	if p.kind == "kick" then return "exclusion" end
	if p.minutes == 0 then return "définitif" end

	local m = p.minutes

	if m % 1440 == 0 then return (m / 1440) .. (m == 1440 and " jour" or " jours") end
	if m % 60 == 0 then return (m / 60) .. (m == 60 and " heure" or " heures") end

	return m .. " min"
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_admin", "Administration",
	"Prise de poste du staff, sanction en visant, discrétion. Réglage à part : les droits des commandes ULX " ..
	"(ban, kick, freeze…) et leurs plafonds se règlent dans XGUI.", "shield")

local function groupsSetting(key, label, help)
	MRP.Settings.Register("mrp_admin", {
		key = key, type = "groups", default = A.SettingDefaults[key], maxrows = 32,
		label = label, help = help,
	})
end

local function boolSetting(key, label, help)
	MRP.Settings.Register("mrp_admin", {
		key = key, type = "bool", default = A.SettingDefaults[key],
		label = label, help = help,
	})
end

MRP.Settings.Section("mrp_admin", "groupes", "Par groupe",
	"Un groupe a la fonction s'il est dans la liste, sans héritage.")

groupsSetting("duty_groups", "Prendre son poste",
	"Les groupes qui voient « Mon poste » dans la roue ({touche:+menu_context}) et peuvent passer en service.")
groupsSetting("wheel_groups", "Roue du joueur visé",
	"En poste, tenir {touche:+menu_context} en visant un joueur ouvre la roue des gestes sur lui. Chaque geste reste soumis au droit ULX du groupe.")
groupsSetting("physgun_groups", "Geler au physgun",
	"Clic droit sur un joueur tenu au physgun : ulx freeze. Attraper un joueur reste le droit ULX « ulx physgunplayer ».")
groupsSetting("vision_groups", "Vision staff détaillée",
	"En poste, SteamID, arme en main, argent, soldes bancaires (avec le droit mrp_admin_soldes, XGUI) et temps de jeu du joueur visé, en plus du nom, du métier et de la vie.")
groupsSetting("exempt_groups", "Dispensé du poste",
	"Ces groupes gardent hors poste ce qui est réservé au poste (section suivante).")
groupsSetting("ultra_groups", "Haute direction (accès Ultra)",
	"Passent les contrôles réservés à l'Ultra sans devenir VIP : pas d'étiquette, pas de statut.")

MRP.Settings.Section("mrp_admin", "poste", "Réservé au poste",
	"Refusé hors poste, même tapé en chat ou en console (ULX, FAdmin, FSpectate, touche {touche:noclip}), sauf aux groupes dispensés.")

boolSetting("duty_powers", "Noclip, god, invisibilité",
	"Touche {touche:noclip}, ulx noclip, ulx god, ulx cloak.")
boolSetting("duty_teleport", "Téléportations",
	"ulx goto, bring, teleport, send, return.")
boolSetting("duty_observe", "Observation",
	"ulx spectate et l'observation de DarkRP (FSpectate).")
boolSetting("physgun_props_duty", "Physgun sur les props des joueurs",
	"Prendre au physgun les props et objets des autres joueurs, que gProtect réserve sinon au Super Admin. " ..
	"Qui peut le faire : l'accès « mrp_admin_physgun_props » (XGUI, catégorie ModernlyRP ; Admin et Super Admin au départ). " ..
	"Allumé : seulement en poste. Éteint : aussi hors poste.")

MRP.Settings.Section("mrp_admin", "equipement", "Équipement en poste",
	"Ce que le staff reçoit en prenant son poste, en plus du physgun et de l'outil. Repris en quittant le poste, " ..
	"comme tout ce qui a été donné pendant le service.")

 
local function weaponOptions()
	local out = {}

	for _, w in ipairs(weapons.GetList()) do
		local class = w.ClassName

		if isstring(class) and class ~= "" and not string.find(class, "_base", 1, true) then
			local name = isstring(w.PrintName) and language.GetPhrase(w.PrintName) or class

			out[#out + 1] = { value = class, label = name .. " (" .. class .. ")", suggest = name }
		end
	end

	table.sort(out, function(a, b) return string.lower(a.label) < string.lower(b.label) end)

	return out
end

MRP.Settings.Register("mrp_admin", {
	key = "duty_weapons", type = "pairlist", default = A.SettingDefaults.duty_weapons,
	maxrows = 16, maxkey = 64, maxlen = 48, lowerkey = true, allowfree = true,
	label = "Armes données en poste",
	help = "Données à la prise de poste et à chaque réapparition en service, reprises en le quittant. " ..
		"Par défaut l'outil de réparation instantanée des véhicules (glide_instant_repair), l'inspection des fading doors (mrp_construction_inspecteur) et la fouille des joueurs (mrp_inventory_staff). " ..
		"Le nom à droite n'est qu'un rappel pour l'équipe.",
	valuelabel = "Rappel",
	addlabel = "Ajouter une arme…",
	keylabel = "… ou saisir une classe, puis Entrée",
	options = CLIENT and weaponOptions or nil,
})

MRP.Settings.Section("mrp_admin", "noclip", "Noclip en poste")

MRP.Settings.Register("mrp_admin", {
	key = "noclip_max", type = "number", default = A.SettingDefaults.noclip_max,
	min = 1, max = 10, decimals = 1,
	label = "Vitesse du noclip : plafond",
	help = "En poste, chacun règle la vitesse de son noclip dans Paramètres du poste ({touche:+menu_context}, Mon poste), " ..
		"de 0,2 fois à ce plafond (fois la vitesse normale). Le serveur borne la valeur ; la vitesse des autres joueurs ne change pas.",
})

MRP.Settings.Section("mrp_admin", "immunite", "Immunité en poste")

boolSetting("immunite", "Intouchable en poste",
	"Personne ne peut menotter, taser, attacher, assommer, fouiller, arrêter, faire rechercher ni destituer un staff en poste. " ..
	"Les dégâts suivent l'interrupteur Invulnérable de ses Paramètres du poste.")

boolSetting("faim_poste", "Pas de faim en poste",
	"En poste, la faim ne descend plus, même quand un cuisinier est en ligne. Elle reprend où elle en était à la fin du poste. " ..
	"Le staff est celui de la liste « Prendre son poste ».")

MRP.Settings.Section("mrp_admin", "discretion", "Discrétion en poste",
	"Ce qui trahirait un staff invisible.")

boolSetting("ghost", "Traversable",
	"On le traverse sans accroc et les balles passent : un joueur observé ne bute sur rien.")
boolSetting("noshadow", "Sans ombre", "Ni son ombre ni celle de son arme.")
boolSetting("lamp", "Lampe locale",
	"Sa vraie lampe torche est refusée (elle éclaire chez tous). Il en a une que lui seul voit.")
boolSetting("silent", "Pas silencieux", "Aucun bruit de pas.")
boolSetting("annonce_poste", "Annoncer les prises de poste au staff",
	"Une notification au staff connecté quand quelqu'un prend ou quitte son poste. Le salon Discord du staff reçoit l'annonce dans tous les cas.")

MRP.Settings.Section("mrp_admin", "sreport", "Tickets")

boolSetting("sreport_duty", "Tickets sReport seulement en poste",
	"Hors poste, le staff ne reçoit aucun ticket : ni fenêtre, ni notification, ni son, même si XGUI lui donne les droits de sReport. " ..
	"À la prise de poste, les tickets ouverts arrivent à l'écran ; en la quittant, ils en partent. Éteint : sReport retrouve ses réglages d'origine.")

boolSetting("sreport_hors_poste", "Tickets hors poste, au choix de chacun",
	"Chaque membre du staff peut cocher « Voir les tickets hors poste » dans Paramètres du poste ({touche:+menu_context}, Mon poste) : " ..
	"il reçoit alors les tickets même en jouant son personnage, utile quand personne n'est en poste. Éteint : personne ne les voit hors poste.")

boolSetting("sreport_prise_poste", "Prendre un ticket met en poste",
	"Un membre du staff hors poste qui prend un ticket passe aussitôt en poste, comme s'il avait cliqué « Prendre mon poste ».")

 
 
local function sitPosGeste(cmd, done)
	return CLIENT and function()
		if not istable(sReport) or not sReport.HasPermission(LocalPlayer(), "sReport_ManageSitPos") then
			return MRP.Notify("sReport ne te laisse pas régler les places d'entretien (droit sReport_ManageSitPos).", "error")
		end

		RunConsoleCommand(cmd)
		MRP.Notify(done, "success")
	end or nil
end

MRP.Settings.Register("mrp_admin", {
	key = "sitpos_ajouter", type = "action",
	label = "Places d'entretien : poser ici",
	help = "Un entretien (C en poste en visant un joueur, « Entretien », ou un ticket) amène le staff et le joueur " ..
		"à une de ces places, et les ramène à la fin. Sans place sur la carte, personne n'est déplacé. " ..
		"Plusieurs places : chaque entretien en tire une au hasard.",
	button = "Poser ici", icon = "pin", variant = "primary",
	onClick = sitPosGeste("sreport_addsitpos", "Place d'entretien posée là où tu te tiens."),
})

MRP.Settings.Register("mrp_admin", {
	key = "sitpos_retirer", type = "action",
	label = "Places d'entretien : tout retirer",
	button = "Retirer", icon = "close", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Retirer les places d'entretien ?", "Les entretiens ne déplaceront plus personne jusqu'à la prochaine place posée.",
			sitPosGeste("sreport_clearsitpos", "Places d'entretien retirées."), { confirmLabel = "Retirer", variant = "danger" })
	end or nil,
})

MRP.Settings.Section("mrp_admin", "echo", "Commandes ULX silencieuses",
	"Ce qui n'est plus annoncé dans le chat. Le journal d'ULX garde chaque ligne, et rien n'est modifié dans ULX.")

boolSetting("hide_chat_cmd", "Commande tapée dans le tchat",
	"« !hp Julian 100 » ne s'affiche plus dans le tchat : la commande s'exécute, le message disparaît. Pour toute commande ULX tapée dans le tchat.")
boolSetting("tp_silent", "Téléportations", "ulx goto, bring, teleport, send, return.")
boolSetting("echo_powers", "Pouvoirs du staff", "ulx noclip, god, cloak, hp, armor.")
boolSetting("echo_observe", "Observation", "ulx spectate.")
boolSetting("echo_actions", "Gestes sur un joueur",
	"ulx freeze, jail, strip, slay, slap, whip, ignite, blind, ragdoll, gimp, mute, gag, et leurs inverses.")
boolSetting("echo_ranks", "Rangs et droits", "ulx adduser, removeuser, userallow, groupallow…, depuis XGUI comme en console.")
boolSetting("echo_sanctions", "Exclusions et bans",
	"ulx kick, ban, banid, unban. Éteint par défaut : une sanction annoncée dissuade.")

MRP.Settings.Section("mrp_admin", "teleport", "Téléportations",
	"Les commandes ULX, sans rien modifier d'ULX. Leur droit se règle toujours dans XGUI.")

boolSetting("tp_relay", "Rejoindre un mort ou un véhicule",
	"ulx goto sur un joueur mort, ou en véhicule sans être en noclip : ULX refuse, l'admin est posé à côté du corps " ..
	"ou du véhicule. ulx return le ramène.")

MRP.Settings.Section("mrp_admin", "sousmap", "Sous la carte",
	"Un joueur passé sous la carte (moto qui traverse le terrain, bug de collision) est remis sur le dernier sol ferme " ..
	"où il tenait debout, avec son véhicule s'il conduit. Deux cas seulement : sous le terrain sans aucun sol en dessous, " ..
	"ou plus bas que le plancher de la carte. Toujours épargnés : les appartements, hangars et égouts, le noclip, " ..
	"le staff en poste, les morts et les spectateurs.")

boolSetting("undermap", "Sécurité sous la carte (remise sur la terre ferme)",
	"Allumé : un joueur sous le terrain ou sous le plancher de la carte est remis sur le dernier sol ferme. " ..
	"Éteint : plus aucun contrôle, à pied comme en véhicule.")

local function sousmapGeste(op)
	return CLIENT and function()
		net.Start("mrp_admin.sousmap")
			net.WriteUInt(op, 2)
		net.SendToServer()
	end or nil
end

MRP.Settings.Register("mrp_admin", {
	key = "undermap_tester", type = "action",
	label = "Tester ma position",
	help = "Dit si l'endroit où tu te tiens (ou ton véhicule) compte comme sous la carte, pourquoi, et à quelle hauteur est le plancher.",
	button = "Tester", icon = "pin", variant = "primary",
	onClick = sousmapGeste(1),
})

boolSetting("undermap_floor_auto", "Plancher mesuré sur la carte",
	"Allumé : le plancher est le sol réel le plus bas de la carte, mesuré à chaque démarrage, moins la marge ci-dessous. " ..
	"Éteint : le plancher manuel.")

MRP.Settings.Register("mrp_admin", {
	key = "undermap_floor_margin", type = "number", default = A.SettingDefaults.undermap_floor_margin,
	min = 0, max = 4000, decimals = 0,
	label = "Marge sous le sol le plus bas",
	help = "Sous le sol réel le plus bas de la carte, de combien il faut descendre pour être sous le plancher (unités Source, 72 = un joueur).",
})

MRP.Settings.Register("mrp_admin", {
	key = "undermap_floor", type = "number", default = A.SettingDefaults.undermap_floor,
	min = -32768, max = 32768, decimals = 0,
	label = "Plancher manuel (hauteur)",
	help = "Seulement si le plancher mesuré est éteint. « Tester ma position » donne la hauteur où tu te tiens.",
})

MRP.Settings.Register("mrp_admin", {
	key = "undermap_mesurer", type = "action",
	label = "Remesurer la carte",
	help = "Relance la mesure du sol le plus bas (faite à chaque démarrage). Quelques secondes.",
	button = "Mesurer", icon = "refresh",
	onClick = sousmapGeste(2),
})

MRP.Settings.Register("mrp_admin", {
	key = "undermap_delay", type = "number", default = A.SettingDefaults.undermap_delay,
	min = 0, max = 10, decimals = 1,
	label = "Délai avant le retour (s)",
	help = "Le temps passé sous la carte avant d'être remis en haut. Un instant de glitch ne déclenche rien.",
})

groupsSetting("undermap_exempt_groups", "Groupes épargnés",
	"Jamais remis en haut, même hors noclip et hors poste.")
boolSetting("undermap_bots", "Épargner les bots",
	"Les bots des bancs de performance, placés hors de la carte.")
boolSetting("undermap_notify", "Prévenir le staff en poste",
	"Une notification aux staffs en service, avec le nom du joueur et le nombre de fois depuis sa connexion.")

MRP.Settings.Section("mrp_admin", "portes", "Portes de la carte",
	"À intervalle régulier, les portes de la carte reviennent à leur état de référence : celles qui sont verrouillées " ..
	"au démarrage, par une zone de groupe de portes verrouillée ou par /forcelock, sont refermées et reverrouillées si " ..
	"on les a laissées ouvertes (braquage, crochet, bélier). Les zones et les /forcelock changés en jeu sont suivis au " ..
	"passage suivant. Toujours épargnées : une porte avec quelqu'un à côté, les portes à digicode (tenues ouvertes " ..
	"pendant un braquage), les portes de prison et le portail du commissariat (ils se referment seuls) et, sauf " ..
	"réglage, celles d'un joueur.")

boolSetting("portes_auto", "Remise en état des portes",
	"L'interrupteur général. Allumé : chaque groupe de portes est remis en état à son intervalle. Éteint : plus " ..
	"aucune porte ne bouge, quels que soient les réglages par groupe.")

MRP.Settings.Register("mrp_admin", {
	key = "portes_auto_min", type = "number", default = A.SettingDefaults.portes_auto_min,
	min = 1, max = 240, decimals = 0,
	label = "Toutes les (minutes)",
	help = "Le temps entre deux passages, pour les groupes de portes absents de la liste ci-dessous.",
})

MRP.Settings.Register("mrp_admin", {
	key = "portes_groupes", type = "rows", default = A.SettingDefaults.portes_groupes, maxrows = 64, maxkey = 64,
	label = "Par groupe de portes",
	help = "Une ligne par groupe de portes qui ne suit pas les réglages généraux : décoché, ses portes restent comme " ..
		"on les laisse (une mairie ou un casino ouverts au public) ; sinon, son propre intervalle. Un groupe absent de " ..
		"la liste est remis en état à l'intervalle général.",
	addlabel = "Choisir un groupe de portes…",
	options = CLIENT and function()
		local out = { { value = A.PortesSansGroupe, label = "Portes sans groupe" } }
		for _, c in ipairs(MRP.Settings.DoorGroupChoices(false)) do out[#out + 1] = c end
		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Remise en état", type = "bool", default = true },
		{ key = "minutes", label = "Toutes les (minutes)", type = "number", min = 1, max = 240, decimals = 0,
			default = A.SettingDefaults.portes_auto_min },
	},
})

MRP.Settings.Register("mrp_admin", {
	key = "portes_auto_portee", type = "number", default = A.SettingDefaults.portes_auto_portee,
	min = 0, max = 2000, decimals = 0,
	label = "Laissée si quelqu'un est à moins de",
	help = "En unités (72 = un joueur). Une porte qu'on est en train d'utiliser ne se referme pas au nez de personne.",
})

boolSetting("portes_auto_joueurs", "Portes des joueurs aussi",
	"Allumé : une porte possédée par un joueur, laissée déverrouillée, se reverrouille aussi. Éteint : son propriétaire décide.")

MRP.Settings.Register("mrp_admin", {
	key = "portes_auto_maintenant", type = "action",
	label = "Remettre les portes en état maintenant",
	help = "Le même passage, tout de suite. Le compte des portes refermées s'affiche.",
	button = "Remettre en état", icon = "lock", variant = "primary",
	onClick = CLIENT and function()
		net.Start("mrp_admin.portes")
		net.SendToServer()
	end or nil,
})

MRP.Settings.Section("mrp_admin", "sanctions", "Sanctions et service")

 
 
 
MRP.Settings.Register("mrp_admin", {
	key = "sanction_groups", type = "groups", default = A.SettingDefaults.sanction_groups, maxrows = 32, hidden = true,
	label = "Ancien menu des sanctions : groupes",
	help = "Remplacé par l'accès ULX mrp_admin_menu (XGUI, catégorie ModernlyRP).",
})

MRP.Settings.Register("mrp_admin", {
	key = "sanctions_droits", type = "action",
	label = "Sanctions de chaque groupe",
	help = "Ce qu'ULX donne aujourd'hui à chaque groupe du staff, lu en direct dans ses droits (XGUI), avec le plafond de ban. " ..
		"C'est ce que le Modernly Menu montre à chacun. Qui a sa page Droits y arrive, et y coche les cases.",
	button = "Voir les droits", icon = "lock",
	 
	onClick = CLIENT and function()
		if A.Menu and A.Menu.Open and MRP.HasAccess(LocalPlayer(), "mrp_admin_menu_droits") then return A.Menu.Open("droits") end
		if A.RequestSanctionRights then A.RequestSanctionRights() end
	end or nil,
})

MRP.Settings.Register("mrp_admin", {
	key = "refund_deaths", type = "number", default = A.SettingDefaults.refund_deaths,
	min = 1, max = 10, decimals = 0, suffix = " morts",
	label = "Remboursements : morts retenues",
	help = "Modernly Menu, fiche du joueur, onglet Assistance, « Rembourser une mort » : les armes, les munitions et l'armure " ..
		"que le joueur avait sur lui à ses dernières morts, gardées par le serveur jusqu'au redémarrage. " ..
		"Qui voit et qui rend se règle grade par grade dans XGUI (catégorie ModernlyRP) : mrp_admin_rembourser_voir, " ..
		"mrp_admin_rembourser (les armes), mrp_admin_rembourser_equipement (munitions et armure). " ..
		"Ne sont jamais proposées : les armes du métier et celles données à l'apparition, les armes à vie (rendues d'office), " ..
		"les prêts de l'armurerie (rendus au stock) et la liste ci-dessous.",
})

MRP.Settings.Register("mrp_admin", {
	key = "refund_exclude", type = "pairlist", default = A.SettingDefaults.refund_exclude,
	maxrows = 32, maxkey = 64, maxlen = 48, lowerkey = true, allowfree = true,
	label = "Remboursements : armes jamais proposées",
	help = "Classes d'armes qui ne se remboursent pas. Le nom à droite n'est qu'un rappel.",
	valuelabel = "Rappel",
	addlabel = "Ajouter une arme…",
	keylabel = "… ou saisir une classe, puis Entrée",
	options = CLIENT and weaponOptions or nil,
})

MRP.Settings.Register("mrp_admin", {
	key = "achats_jours", type = "number", default = A.SettingDefaults.achats_jours,
	min = 1, max = 90, decimals = 0, suffix = " jours",
	label = "Remboursements : achats gardés",
	help = "Modernly Menu, fiche du joueur, onglet Économie, « Achats en dollars » : ce qu'il a acheté (F4, magasins, armurier) " ..
		"et le prix payé. Le staff en rend la valeur en dollars, joueur absent compris (versée à sa prochaine connexion). " ..
		"Droits dans XGUI (catégorie ModernlyRP) : mrp_admin_rembourser_achats, mrp_admin_rembourser_achats_gros.",
})

MRP.Settings.Register("mrp_admin", {
	key = "achats_plafond", type = "number", default = A.SettingDefaults.achats_plafond,
	min = 0, max = 10000000, decimals = 0, suffix = " $",
	label = "Remboursements : plafond d'un achat",
	help = "Au-delà, rembourser l'achat demande l'accès mrp_admin_rembourser_achats_gros (Super Admin au départ).",
})

MRP.Settings.Register("mrp_admin", {
	key = "jail_durations", type = "text", default = A.SettingDefaults.jail_durations, maxlen = 120,
	label = "Cellule : durées proposées",
	help = "Séparées par des virgules : « 30 s », « 5 min », « 1 h ». « Jusqu'à libération » est toujours proposé.",
})

MRP.Settings.Register("mrp_admin", {
	key = "scale",
	type = "pairlist",
	default = A.DefaultScale,
	maxrows = 24, maxkey = 48, maxlen = 16, allowfree = true,
	label = "Barème des sanctions",
	help = "Les pastilles de « Exclure » et « Bannir » dans la roue du joueur visé (C en poste). " ..
		"Peine : « exclusion », une durée (« 30 min », « 6 h », « 3 j ») ou « définitif ». " ..
		"Chaque rang ne voit que ce qu'ULX lui permet.",
	valuelabel = "Peine",
	addlabel = "Ajouter un motif…",
	keylabel = "… ou saisir un motif, puis Entrée",
})

MRP.Settings.Section("mrp_admin", "annonce", "Annonces à tout le serveur",
	"Un message en grand, en haut de l'écran de chaque joueur connecté : redémarrage, événement, consigne. " ..
	"Signé « Annonce du staff ». Droit mrp_admin_annonce (XGUI).")

MRP.Settings.Register("mrp_admin", {
	key = "annonce", type = "action",
	label = "Faire une annonce",
	help = "Écrivez le message : il s'affiche aussitôt chez tout le monde, et reste aussi dans le tchat.",
	button = "Annoncer", icon = "bell", variant = "primary",
	onClick = CLIENT and function() A.AskAnnonce() end or nil,
})

MRP.Settings.Register("mrp_admin", {
	key = "annonce_duree", type = "number", default = A.SettingDefaults.annonce_duree, min = 4, max = 60,
	label = "Durée d'affichage (s)",
})

MRP.Settings.Register("mrp_admin", {
	key = "hours", type = "action",
	label = "Heures de service",
	help = "Le temps passé en poste par chaque membre du staff, depuis le début.",
	button = "Voir les heures", icon = "clock",
	onClick = CLIENT and function() A.RequestHours() end or nil,
})

MRP.Settings.Register("mrp_admin", {
	key = "webhook", type = "action",
	label = "Salon Discord des prises de poste",
	help = "L'adresse du webhook du salon prise-de-poste. Gardée sur le serveur, jamais envoyée aux joueurs. " ..
		"Vide pour couper.",
	button = "Poser le webhook", icon = "message",
	onClick = CLIENT and function() A.AskWebhook() end or nil,
})

