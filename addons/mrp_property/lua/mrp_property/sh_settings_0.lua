-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/sh_settings.lua







local DEFAULTS = {
	sell_ratio      = 50,      
	leave_ratio     = 0,       
	death_release   = false,   
	max_owned       = 1,       
	max_coowners    = 4,
	invite_ttl      = 60,      

	tax_pct         = 1.5,     
	tax_period      = 10,      
	tax_grace       = 1,       

	block_doors     = true,    

	bell_cooldown   = 8,
	alarm_price     = 2500,
	alarm_duration  = 45,      
	alarm_police    = true,
	notify_owner    = true,    

	guard_minutes   = 10,      

	zone_build      = true,    
	zone_cleanup    = true,    
}

MRP_Property.Defaults = DEFAULTS

local function setting(key)
	if not MRP.Settings then return DEFAULTS[key] end

	local value = MRP.Settings.Get("mrp_property", key)

	if value == nil then return DEFAULTS[key] end

	return value
end

local function int(key, min)
	return math.max(min or 0, math.floor(tonumber(setting(key)) or 0))
end

local function pct(key)
	return math.Clamp(tonumber(setting(key)) or 0, 0, 100) / 100
end

function MRP_Property.SellRatio()     return pct("sell_ratio") end
function MRP_Property.LeaveRatio()    return pct("leave_ratio") end
function MRP_Property.DeathRelease()  return setting("death_release") == true end
function MRP_Property.MaxOwned()      return int("max_owned", 1) end
function MRP_Property.MaxCoowners()   return int("max_coowners") end
function MRP_Property.InviteTTL()     return int("invite_ttl", 10) end
function MRP_Property.TaxPct()        return math.max(0, tonumber(setting("tax_pct")) or 0) end
function MRP_Property.TaxPeriod()     return int("tax_period", 1) * 60 end
function MRP_Property.TaxGrace()      return int("tax_grace") end
function MRP_Property.BlockDoors()    return setting("block_doors") == true end
function MRP_Property.BellCooldown()  return int("bell_cooldown", 1) end
function MRP_Property.AlarmPrice()    return int("alarm_price") end
function MRP_Property.AlarmDuration() return int("alarm_duration", 5) end
function MRP_Property.AlarmPolice()   return setting("alarm_police") == true end
function MRP_Property.NotifyOwner()   return setting("notify_owner") == true end
function MRP_Property.GuardMinutes()  return int("guard_minutes") end
function MRP_Property.ZoneBuild()     return setting("zone_build") == true end
function MRP_Property.ZoneCleanup()   return setting("zone_cleanup") == true end

 
 
 
 
 
 
 
 
 
 

 
 
 
MRP_Property.ArmorDefault = {
	{ key = "1", nom = "Porte renforcée",   prix = 4500,  coups = 6,  actif = true },
	{ key = "2", nom = "Porte blindée",     prix = 10500, coups = 9,  actif = true },
	{ key = "3", nom = "Porte de sécurité", prix = 21000, coups = 13, actif = true },
}

 
 
 
 
 
function MRP_Property.ArmorTiers()
	local rows = setting("armor_tiers")
	if not istable(rows) then rows = MRP_Property.ArmorDefault end

	local out = {}

	for _, row in ipairs(rows) do
		local level = tonumber(row.key)

		if level and level >= 1 and row.actif ~= false then
			out[#out + 1] = {
				level = math.floor(level),
				name = isstring(row.nom) and row.nom ~= "" and row.nom or ("Blindage %d"):format(level),
				price = math.max(0, math.floor(tonumber(row.prix) or 0)),
				hits = math.max(1, math.floor(tonumber(row.coups) or 1)),
			}
		end
	end

	table.sort(out, function(a, b) return a.level < b.level end)

	return out
end

 
function MRP_Property.ArmorTier(level)
	level = tonumber(level) or 0
	if level <= 0 then return nil end

	local best

	for _, tier in ipairs(MRP_Property.ArmorTiers()) do
		if tier.level <= level then best = tier end
	end

	return best
end

 
function MRP_Property.NextArmorTier(level)
	level = tonumber(level) or 0

	for _, tier in ipairs(MRP_Property.ArmorTiers()) do
		if tier.level > level then return tier end
	end

	return nil
end

 
function MRP_Property.BaseRamHits()
	local ram = BES and BES.CONFIG and BES.CONFIG.DoorRam

	if not ram then return 7 end

	return math.max(1, math.ceil((tonumber(ram.DoorHealth) or 100) / math.max(1, tonumber(ram.DamagePerHit) or 15)))
end

 
function MRP_Property.TaxFor(price)
	return math.floor(price * MRP_Property.TaxPct() / 100 * MRP_Property.TaxPeriod() / 3600)
end

 
function MRP_Property.TaxPerHour(price)
	return math.floor(price * MRP_Property.TaxPct() / 100)
end

 
 
 

local S = MRP.Settings

S.Addon("mrp_property", "Immobilier",
	"Propriétés vendues au panneau : prix de revente, taxe foncière, alarme.", "home")

 
 
 
MRP_Property.AllowOrgs, MRP_Property.MaxOrg = nil, nil

for _, key in ipairs({ "allow_orgs", "max_org" }) do
	if S.Defs.mrp_property then S.Defs.mrp_property[key] = nil end
	if S.Order.mrp_property then table.RemoveByValue(S.Order.mrp_property, key) end
end

local function num(key, min, max, suffix, label, help, decimals)
	S.Register("mrp_property", {
		key = key, type = "number", default = DEFAULTS[key],
		min = min, max = max, decimals = decimals or 0, suffix = suffix,
		label = label, help = help,
	})
end

local function bool(key, label, help)
	S.Register("mrp_property", { key = key, type = "bool", default = DEFAULTS[key], label = label, help = help })
end

S.Register("mrp_property", {
	key = "editor", type = "action",
	label = "Propriétés de la carte",
	help = "Liste, prix, noms et catégories. La création se fait avec l'outil immobilier, " ..
		"qu'on prend depuis cet éditeur.",
	button = "Ouvrir l'éditeur", icon = "home", variant = "primary",
	onClick = CLIENT and function() MRP_Property.OpenEditor() end or nil,
})

 
S.Register("mrp_property", {
	key = "categories", type = "rows", default = MRP_Property.CategoriesDepart, depart = true,
	maxrows = 24, maxkey = 16, lowerkey = true,
	label = "Catégories de biens",
	help = "Proposées à la pose d'un panneau, avec leur prix conseillé (un milieu de gamme : le prix réel " ..
		"se règle bien par bien). Couper une catégorie la retire de la pose ; les biens déjà rangés " ..
		"dedans gardent son nom. L'identifiant est rangé avec chaque bien : on ne le change plus, on " ..
		"coupe la ligne et on en ajoute une autre.",
	addlabel = "Ajouter une catégorie…",
	allowfree = true,
	keylabel = "Identifiant d'une nouvelle catégorie (ex. loft), puis Entrée",
	columns = {
		{ key = "nom", label = "Nom", type = "text", maxlen = 32, default = "" },
		{ key = "prix", label = "Prix conseillé", type = "number", min = 0, max = 100000000, default = 10000, suffix = " $" },
		{ key = "actif", label = "Proposée", type = "bool", default = true },
	},
})

num("sell_ratio", 0, 100, " %", "Revente",
	"Part du prix d'achat rendue quand le propriétaire revend au panneau.")

num("leave_ratio", 0, 100, " %", "Remboursement en fin de session",
	"Part du prix rendue quand la propriété se libère d'elle-même : déconnexion, " ..
	"changement de personnage, saisie pour taxe impayée.")

bool("death_release", "Perdre ses propriétés à la mort",
	"Mourir libère tout ce qu'on possède à son nom, comme une fin de session (même " ..
	"remboursement), et rend les clés de copropriétaire. Coupé : la possession dure la session.")

num("max_owned", 1, 10, "", "Propriétés par joueur",
	"Nombre de propriétés qu'un joueur peut posséder à son nom en même temps, pendant sa session. " ..
	"Passer à 2 ou 3 permet d'en tenir plusieurs ; revenir à 1 ne reprend rien à ceux qui en ont déjà plus, " ..
	"ils ne peuvent simplement plus en acheter.")

num("max_coowners", 0, 16, "", "Copropriétaires",
	"Joueurs qu'un propriétaire peut inviter. Ils ont les clés, pas le droit de revendre.")

num("invite_ttl", 10, 600, " s", "Durée d'une invitation",
	"Temps laissé à l'invité pour accepter les clés.")

num("tax_pct", 0, 20, " %", "Taxe foncière",
	"Part du prix d'achat prélevée par heure de possession, au prorata de chaque période. " ..
	"C'est un puits d'argent : il frappe en proportion de ce qu'on possède. 0 : pas de taxe.", 2)

num("tax_period", 1, 60, " min", "Période de la taxe",
	"Intervalle entre deux prélèvements.")

num("tax_grace", 0, 10, "", "Impayés tolérés",
	"Prélèvements manqués d'affilée avant la saisie de la propriété. La saisie rembourse " ..
	"comme une fin de session.")

bool("block_doors", "Portes hors propriété non achetables",
	"Coupe l'achat de portes à l'unité ({touche:gm_showteam}) sur toute la carte : l'immobilier ne passe " ..
	"que par les panneaux. Les portes d'une propriété ne s'achètent jamais à l'unité.")

num("bell_cooldown", 1, 120, " s", "Délai de la sonnette",
	"Temps avant qu'un même visiteur puisse sonner à nouveau.")

num("alarm_price", 0, 1000000, " $", "Prix de l'alarme",
	"Posée pour la durée de la possession. Un crochetage ou un coup de bélier la déclenche.")

num("alarm_duration", 5, 300, " s", "Durée de la sirène",
	"Temps pendant lequel la sirène sonne et le marqueur reste chez la police.")

bool("alarm_police", "L'alarme prévient la police",
	"Les policiers en service reçoivent la position de l'effraction.")

S.Register("mrp_property", {
	key = "armor_tiers", type = "rows", default = MRP_Property.ArmorDefault, maxrows = 10, maxkey = 2,
	label = "Paliers de blindage des portes",
	help = "Améliorations achetées au panneau par le propriétaire, dans l'ordre, comme l'alarme : chaque palier " ..
		"rend toutes les portes de la propriété plus dures à enfoncer au bélier. « Coups » est le nombre de coups " ..
		"parfaits qu'il faut alors (une porte ordinaire en demande sa solidité divisée par les dégâts d'un coup, " ..
		"réglés dans l'onglet Clés, crochet et menottes : 4 coups avec 100 et 30). " ..
		"Le prix est celui du passage à ce palier. Tout repart à zéro à la revente et en fin de session. " ..
		"Couper un palier le retire de la vente ; ceux qui l'ont gardent le palier actif juste en dessous.",
	addlabel = "Ajouter un palier…",
	columns = {
		{ key = "nom", label = "Nom", type = "text", maxlen = 32, default = "" },
		{ key = "prix", label = "Prix", type = "number", min = 0, max = 1000000, default = 2000, suffix = " $" },
		{ key = "coups", label = "Coups de bélier", type = "number", min = 1, max = 200, default = 12, suffix = " coups" },
		{ key = "actif", label = "En vente", type = "bool", default = true },
	},
	options = CLIENT and function()
		local out = {}
		for i = 1, 10 do out[i] = { value = tostring(i), label = ("Palier %d"):format(i) } end
		return out
	end or nil,
})

bool("notify_owner", "Prévenir le propriétaire",
	"Le propriétaire et ses copropriétaires sont prévenus d'un crochetage, même sans alarme.")

num("guard_minutes", 0, 60, " min", "Période d'installation",
	"Après l'achat, temps pendant lequel la propriété ne se cambriole pas : crochet refusé sur ses " ..
	"portes, crochet et cracker refusés sur les claviers de ceux qui en ont les clés. Le panneau " ..
	"affiche le compte à rebours. Le bélier de la police n'est pas concerné. Un joueur recherché " ..
	"ne peut pas acheter, et perd sa protection s'il le devient. Revendre puis racheter ne " ..
	"relance pas le compte à rebours. 0 : système coupé.")

bool("zone_build", "Construction réservée à la zone",
	"Dans la zone d'une propriété (pièces et cour close), seuls ceux qui en ont les clés posent " ..
	"des props ou utilisent l'outil. Une propriété à vendre ne se construit pas. L'équipe passe partout.")

bool("zone_cleanup", "Ménage à la libération",
	"Quand une propriété se libère (revente, fin de session, saisie), les props posés dans sa zone " ..
	"par ceux qui en avaient les clés disparaissent. Le décor posé par l'équipe reste.")

S.Register("mrp_property", {
	key = "guard_lift", type = "action",
	label = "Lever la protection visée",
	help = "Visez le panneau ou une porte d'une propriété en installation : elle devient " ..
		"cambriolable tout de suite. Ceux qui en ont les clés sont prévenus.",
	button = "Lever", icon = "shield",
	onClick = CLIENT and function() MRP_Property.AdminSend("guard_lift") end or nil,
})

 
 
 
 
S.Register("mrp_property", {
	key = "door_group", type = "action",
	label = "Groupe de service de la porte visée",
	help = "Visez une porte de la carte : elle n'ouvre plus qu'aux métiers du service choisi " ..
		"(R.P.D., S.W.A.T., E.M.S., R.F.D., Mairie), verrouillée par défaut. « Aucun » la rend ordinaire. " ..
		"Gardé par la position de la porte, pas par son numéro : une mise à jour de la carte ne le déplace pas.",
	button = "Choisir le service", icon = "lock",
	onClick = CLIENT and function()
		local choices = {}
		local names = table.GetKeys(RPExtraTeamDoors or {})

		table.sort(names)

		for _, name in ipairs(names) do choices[#choices + 1] = { label = name, data = name } end

		choices[#choices + 1] = { label = "Aucun (porte ordinaire)", data = "" }

		MRP.Choose("Porte visée : quel service ?", choices, function(_, _, name)
			if name == "" then return MRP_Property.AdminSend("door_group", { group = "" }) end

			MRP.Choose("La porte", {
				{ label = "Verrouillée", data = true, icon = "lock" },
				{ label = "Ouverte", data = false, icon = "unlock" },
			}, function(_, _, locked)
				MRP_Property.AdminSend("door_group", { group = name, locked = locked ~= false })
			end)
		end)
	end or nil,
})

S.Register("mrp_property", {
	key = "guard_reset", type = "action",
	label = "Remettre le délai d'un joueur",
	help = "Le prochain achat de ce joueur ouvrira une période d'installation complète, " ..
		"même s'il vient de revendre ou de perdre sa protection.",
	button = "Choisir le joueur", icon = "user",
	onClick = CLIENT and function()
		local choices = {}

		for _, ply in ipairs(player.GetHumans()) do
			choices[#choices + 1] = { label = MRP.NomStaff(ply), data = ply:UserID() }
		end

		if #choices == 0 then return end

		MRP.Choose("Remettre le délai de…", choices, function(_, _, uid)
			MRP_Property.AdminSend("guard_reset", { uid = uid })
		end)
	end or nil,
})

