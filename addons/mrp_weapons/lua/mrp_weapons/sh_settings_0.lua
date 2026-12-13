-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_settings.lua








MRP_Weapons = MRP_Weapons or {}

local S = MRP_Weapons.Skins

 
 
S.DefaultPrice = 0.5

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_weapons", "Armes TFA",
	"Contrôle des accessoires TFA et skins d'armes : prix, dons du staff.",
	"weapon")

MRP.Settings.Register("mrp_weapons", {
	key = "skin_price", type = "number", default = S.DefaultPrice,
	min = 0, max = 100, decimals = 4, step = 0.1, suffix = " G",
	label = "Prix d'un skin (Gold)",
	help = "Un skin acheté appartient au compte, à vie, et se pose sur toute "
		.. "arme de ce modèle. Chaque Ultra acheté donne un bon pour un skin "
		.. "au choix, gardé lui aussi à vie.",
})

MRP.Settings.Register("mrp_weapons", {
	key = "skin_gift", type = "action",
	label = "Offrir un skin au joueur visé",
	help = "Visez un joueur, choisissez le skin : il lui appartient à vie, "
		.. "comme s'il l'avait acheté. Un skin déjà possédé n'est pas offert deux fois.",
	button = "Offrir un skin", icon = "plus", variant = "secondary",
	onClick = CLIENT and function()
		local choices = {}

		for _, e in ipairs(S.List()) do
			local info = MRP.Weapon.Info(e.class)

			choices[#choices + 1] = {
				label = ("%s - %s"):format(e.name, info and info.name or e.class),
				data = e.att,
			}
		end

		if #choices == 0 then
			return MRP.Notify("Aucun skin n'est installé sur ce serveur.", "warning")
		end

		MRP.Choose("Offrir un skin au joueur visé", choices, function(_, _, att)
			net.Start("mrp_weapons.SkinGift")
				MRP.Net.WriteString(att, MRP_Weapons.Config.MaxAttLength)
			net.SendToServer()
		end)
	end or nil,
})

MRP.Settings.Register("mrp_weapons", {
	key = "atelier", type = "action",
	label = "Accessoires libres sur mon arme",
	help = "Ouvre un petit menu sur l'arme TFA en main : toute pièce que l'arme "
		.. "accepte se monte, sans coffret ni achat. Réservé au privilège "
		.. "mrp_weapons_atelier. Les pièces tombent si l'arme passe à un autre joueur. "
		.. "Aussi dans la roue C (« Accessoires ») et en console : mrp_weapons_atelier.",
	button = "Ouvrir l'atelier", icon = "weapon", variant = "secondary",
	onClick = CLIENT and function()
		if MRP_Weapons.OpenAtelier then MRP_Weapons.OpenAtelier() end
	end or nil,
})




















local W = MRP_Weapons
local ID = "mrp_weapons"

local function reg(def) MRP.Settings.Register(ID, def) end

if MRP.Settings.Section then
	MRP.Settings.Section(ID, "equilibrage", "Équilibrage des armes",
		"Dégâts, recul, portée et précision des armes Modern Warfare, puis les grenades. "
		.. "Tout s'applique au tir ou à l'explosion suivante, sans redémarrer.")
end

 
local GLOBAUX = {
	{ key = "mw_degats_joueurs", stat = "pvp", default = 100, label = "Dégâts sur les joueurs (%)",
		help = "Toutes les armes Modern Warfare. Remplace la convar mw2tfa_sv_pvpdamage." },
	{ key = "mw_degats_pnj", stat = "pve", default = 100, label = "Dégâts sur les PNJ (%)",
		help = "Remplace la convar mw2tfa_sv_pvedamage." },
	{ key = "mw_recul", stat = "recoil", default = 100, label = "Recul (%)",
		help = "Remplace la convar mw2tfa_sv_recoil." },
	{ key = "mw_portee", stat = "range", default = 100, label = "Portée des balles (%)",
		help = "Distance à laquelle une balle fait ses dégâts minimum. Remplace la convar mw2tfa_sv_range." },
	{ key = "mw_precision", stat = "accuracy", default = 100, label = "Précision (%)",
		help = "Plus haut : tir plus groupé. Remplace la convar mw2tfa_sv_accuracy." },
	{ key = "mw_degats_loin", stat = "far", default = 25, label = "Au-delà de la portée : dégâts gardés (%)",
		help = "Part des dégâts minimum qu'une balle garde au-delà de sa portée. 0 : elle disparaît, comme dans "
			.. "Modern Warfare. Remplace la convar mw2tfa_sv_far_damage." },
}

for _, g in ipairs(GLOBAUX) do
	reg({ key = g.key, type = "number", default = g.default, min = g.stat == "far" and 0 or 1,
		max = g.stat == "far" and 100 or 500, decimals = 0, suffix = " %", label = g.label, help = g.help })
end

 
function W.BalanceWeapons()
	local out = {}

	for _, w in ipairs(weapons.GetList()) do
		local class = w.ClassName

		if isstring(class) and string.find(class, "^tfa_mw19_") and class ~= "tfa_mw19_base"
			and not string.find(class, "^tfa_mw19_shield_") then
			local nom = isstring(w.PrintName) and w.PrintName ~= "" and w.PrintName or class
			if CLIENT and string.sub(nom, 1, 1) == "#" then nom = language.GetPhrase(string.sub(nom, 2)) end
			out[#out + 1] = { value = class, label = nom }
		end
	end

	table.sort(out, function(a, b) return a.label < b.label end)

	return out
end

reg({
	key = "armes_equilibrage", type = "rows", default = {}, maxrows = 128, maxkey = 64,
	label = "Réglage par arme",
	help = "Une ligne par arme à corriger, par-dessus les réglages globaux : 100 % ne change rien. "
		.. "Décocher Actif ignore la ligne sans la perdre. Une arme sans ligne suit les réglages globaux.",
	addlabel = "Ajouter une arme",
	options = CLIENT and function() return W.BalanceWeapons() end or nil,
	columns = {
		{ key = "degats", label = "Dégâts (%)", type = "number", min = 1, max = 500, decimals = 0, default = 100 },
		{ key = "recul", label = "Recul (%)", type = "number", min = 1, max = 500, decimals = 0, default = 100 },
		{ key = "portee", label = "Portée (%)", type = "number", min = 1, max = 500, decimals = 0, default = 100 },
		{ key = "precision", label = "Précision (%)", type = "number", min = 1, max = 500, decimals = 0, default = 100 },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})







local STAT_COL = { pvp = "degats", pve = "degats", recoil = "recul", range = "portee", accuracy = "precision" }
local GLOBAL_OF = {}
for _, g in ipairs(GLOBAUX) do GLOBAL_OF[g.stat] = g end

local cache = {}
local gachette = {}  

local function globalMul(stat)
	local g = GLOBAL_OF[stat]
	if not g then return 1 end

	local v = tonumber(MRP.Settings.Get(ID, g.key))
	if not v or v ~= v then v = g.default end

	return math.max(0, v) / 100
end

local function rowFor(class)
	local rows = MRP.Settings.Get(ID, "armes_equilibrage")
	if not istable(rows) then return nil end

	for _, row in ipairs(rows) do
		if row.key == class and row.actif ~= false then return row end
	end

	return nil
end

function W.StatMul(class, stat)
	local key = tostring(class) .. "|" .. stat
	local v = cache[key]
	if v then return v end

	v = globalMul(stat)

	local col = STAT_COL[stat]
	local row = col and rowFor(class)

	if row then
		local r = tonumber(row[col])
		if r and r == r then v = v * math.max(0, r) / 100 end
	end

	cache[key] = v

	return v
end

MW2TFA = MW2TFA or {}
MW2TFA.StatMul = function(wep, stat)
	local class = IsValid(wep) and wep:GetClass() or ""

	return W.StatMul(class, stat)
end

 
 
 
 

local FAMILLES = {
	{
		key = "grenades_frag", source = "config", ids = { "m67", "f1" },
		label = "Grenades à fragmentation",
		help = "Retard avant l'explosion, souffle (dégâts au centre et rayon, sans traverser les murs), "
			.. "puis les éclats (nombre, dégâts de chacun, portée).",
		columns = {
			{ key = "fuse", label = "Retard (s)", min = 0.5, max = 15, decimals = 1 },
			{ key = "blastDamage", label = "Souffle : dégâts", min = 0, max = 1000, decimals = 0 },
			{ key = "blastRadius", label = "Souffle : rayon (u)", min = 0, max = 3000, decimals = 0 },
			{ key = "shards", label = "Éclats", min = 0, max = 100, decimals = 0 },
			{ key = "shardDamage", label = "Éclat : dégâts", min = 0, max = 200, decimals = 0 },
			{ key = "shardRange", label = "Éclats : portée (u)", min = 0, max = 5000, decimals = 0 },
		},
	},
	{
		key = "grenade_flash", source = "config", ids = { "m84" },
		label = "Grenade assourdissante",
		help = "Rayon d'effet, aveuglement à bout portant face à l'éclair (dos tourné : la part indiquée), "
			.. "acouphène à bout portant.",
		columns = {
			{ key = "fuse", label = "Retard (s)", min = 0.5, max = 15, decimals = 1 },
			{ key = "radius", label = "Rayon (u)", min = 0, max = 3000, decimals = 0 },
			{ key = "blindMax", label = "Aveuglement (s)", min = 0, max = 30, decimals = 1 },
			{ key = "backFactor", label = "Dos tourné (part)", min = 0, max = 1, decimals = 2 },
			{ key = "deafMax", label = "Acouphène (s)", min = 0, max = 30, decimals = 1 },
		},
	},
	{
		key = "grenade_molotov", source = "config", ids = { "molotov" },
		label = "Cocktail Molotov",
		help = "Durée du feu, rayon, dégâts à chaque intervalle, et durée pendant laquelle une victime brûle.",
		columns = {
			{ key = "duration", label = "Durée (s)", min = 1, max = 60, decimals = 0 },
			{ key = "radius", label = "Rayon (u)", min = 10, max = 1000, decimals = 0 },
			{ key = "damage", label = "Dégâts", min = 0, max = 200, decimals = 0 },
			{ key = "tick", label = "Intervalle (s)", min = 0.1, max = 5, decimals = 1 },
			{ key = "igniteTime", label = "Brûle (s)", min = 0, max = 30, decimals = 1 },
		},
	},
	{
		key = "grenades_nuages", source = "clouds", ids = { "smoke", "gas" },
		label = "Fumigène et grenade lacrymogène",
		help = "Retard avant le premier jet, durée d'émission, temps de dissipation, rayon d'une bouffée et "
			.. "temps pour l'atteindre, opacité (0 à 255).",
		columns = {
			{ key = "fuse", label = "Retard (s)", min = 0, max = 15, decimals = 1 },
			{ key = "duration", label = "Émission (s)", min = 1, max = 300, decimals = 0 },
			{ key = "linger", label = "Dissipation (s)", min = 0, max = 60, decimals = 0 },
			{ key = "radius", label = "Rayon (u)", min = 20, max = 2000, decimals = 0 },
			{ key = "grow", label = "Croissance (s)", min = 0.5, max = 60, decimals = 1 },
			{ key = "alpha", label = "Opacité", min = 0, max = 255, decimals = 0 },
		},
	},
}

local NOMS = { m67 = "M67", f1 = "F1", m84 = "M84 assourdissante", molotov = "Molotov",
	smoke = "Fumigène", gas = "Lacrymogène" }

local function sourceTable(fam)
	local SG = SimpleGrenades
	if not SG then return nil end

	return fam.source == "clouds" and SG.Clouds or SG.Config
end

 
 
 
local function departDe(fam)
	local depart = {}
	local src = sourceTable(fam)

	for _, id in ipairs(fam.ids) do
		local cfg = src and src[id]

		if istable(cfg) then
			local row = { key = id }
			for _, col in ipairs(fam.columns) do row[col.key] = tonumber(cfg[col.key]) or col.min end
			depart[#depart + 1] = row
		end
	end

	return depart
end

local DEFS = {}

for _, fam in ipairs(FAMILLES) do
	local cols = {}
	for _, col in ipairs(fam.columns) do
		cols[#cols + 1] = { key = col.key, label = col.label, type = "number", min = col.min, max = col.max,
			decimals = col.decimals, default = col.min }
	end

	local def = {
		key = fam.key, type = "rows", default = {}, maxrows = #fam.ids, maxkey = 16,
		label = fam.label, help = fam.help,
		options = CLIENT and function()
			local out = {}
			for _, id in ipairs(fam.ids) do out[#out + 1] = { value = id, label = NOMS[id] or id } end
			return out
		end or nil,
		columns = cols,
	}

	DEFS[fam.key] = { def = def, fam = fam }
	reg(def)
end

local function poserDepart()
	for _, e in pairs(DEFS) do
		 
		 
		if SERVER or e.fam.source == "clouds" then
			local depart = departDe(e.fam)

			if #depart > 0 then
				e.def.default = depart
				if SERVER then e.def.depart = true end
			end
		end
	end
end

hook.Add("Initialize", "mrp_weapons.EquilibrageDepart", poserDepart)
if SimpleGrenades then poserDepart() end

 
function W.ApplyGrenades()
	for _, fam in ipairs(FAMILLES) do
		local src = sourceTable(fam)
		local rows = MRP.Settings.Get(ID, fam.key)

		if src and istable(rows) then
			for _, row in ipairs(rows) do
				local cfg = src[row.key]

				if istable(cfg) then
					for _, col in ipairs(fam.columns) do
						local v = tonumber(row[col.key])
						if v and v == v then cfg[col.key] = math.Clamp(v, col.min, col.max) end
					end
				end
			end
		end
	end
end

local GRENADES = {}
for _, fam in ipairs(FAMILLES) do GRENADES[fam.key] = true end

hook.Add("MRP.SettingChanged", "mrp_weapons.Equilibrage", function(addon, key)
	if addon ~= ID then return end

	cache = {}
	gachette = {}

	if GRENADES[key] then W.ApplyGrenades() end
end)

hook.Add(SERVER and "MRP.SettingsLoaded" or "MRP.SettingsSynced", "mrp_weapons.Equilibrage", function()
	cache = {}
	gachette = {}
	W.ApplyGrenades()
end)

 
 
 
 
 
 
 
MRP.Settings.Section(ID, "gachette", "Gâchette",
	"Comment les armes Modern Warfare répondent au clic. Tout s'applique au tir suivant, sans redémarrer.")

reg({
	key = "mw_tir_simple", type = "bool", default = true,
	label = "Tir au coup par coup simplifié",
	help = "Pistolets, fusils semi-automatiques, fusils à pompe : chaque clic tire dès que la cadence de l'arme "
		.. "le permet, sans délai de gâchette, et un clic donné un peu trop tôt part dès que l'arme est prête. "
		.. "Décoché : la gâchette de Modern Warfare (un clic trop tôt est perdu, le S&W 686 attend l'appui tenu).",
})

reg({
	key = "mw_tir_memoire", type = "number", default = 0.35, min = 0, max = 1, decimals = 2, step = 0.05,
	suffix = " s",
	label = "Clic gardé en mémoire",
	help = "Avec le tir simplifié : combien de temps un clic donné avant que l'arme soit prête attend pour partir. "
		.. "Plus haut que l'écart entre deux tirs de l'arme, aucun clic n'est perdu. 0 : un clic trop tôt est perdu.",
})

reg({
	key = "mw_tir_delai_auto", type = "bool", default = true,
	label = "Délai de gâchette des automatiques",
	help = "Les mitrailleuses qui en ont un (PKM, MG 34, H&K MG5, M249 SAW) attendent un "
		.. "instant à l'appui avant le premier tir, comme dans Modern Warfare. Décoché : elles tirent dès l'appui.",
})

reg({
	key = "armes_gachette", type = "rows", default = {}, maxrows = 128, maxkey = 64,
	label = "Gâchette par arme",
	help = "Une ligne par arme qui doit tirer autrement que les réglages ci-dessus. Tir simplifié et clic gardé "
		.. "valent pour le coup par coup, le délai pour le tir automatique. Décocher Actif ignore la ligne "
		.. "sans la perdre. Une arme sans ligne suit les réglages ci-dessus.",
	addlabel = "Ajouter une arme",
	options = CLIENT and function() return W.BalanceWeapons() end or nil,
	columns = {
		{ key = "simple", label = "Tir simplifié", type = "bool", default = true },
		{ key = "memoire", label = "Clic gardé (s)", type = "number", min = 0, max = 1, decimals = 2, default = 0.35 },
		{ key = "delai_auto", label = "Délai des automatiques", type = "bool", default = true },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

local function gachetteRow(class)
	local rows = MRP.Settings.Get(ID, "armes_gachette")
	if not istable(rows) then return nil end

	for _, row in ipairs(rows) do
		if row.key == class and row.actif ~= false then return row end
	end

	return nil
end

 
function W.TriggerRule(class)
	local r = gachette[class]

	if not r then
		local simple = MRP.Settings.Get(ID, "mw_tir_simple") ~= false
		local memoire = tonumber(MRP.Settings.Get(ID, "mw_tir_memoire"))
		local auto = MRP.Settings.Get(ID, "mw_tir_delai_auto") ~= false
		local row = gachetteRow(class)

		if row then
			if isbool(row.simple) then simple = row.simple end
			if isbool(row.delai_auto) then auto = row.delai_auto end

			local m = tonumber(row.memoire)
			if m then memoire = m end
		end

		if not memoire or memoire ~= memoire then memoire = 0 end

		r = { simple, math.Clamp(memoire, 0, 1), auto }
		gachette[class] = r
	end

	return r[1], r[2], r[3]
end

MW2TFA.TriggerRule = function(wep)
	return W.TriggerRule(IsValid(wep) and wep:GetClass() or "")
end

 
 
 
 
MRP.Settings.Section(ID, "technique", "Technique",
	"Les accessoires offerts à tous, et de quoi isoler un défaut d'arme sans tout couper. "
	.. "Les interrupteurs restent cochés en temps normal.")

reg({
	key = "acc_offerts", type = "rows", default = {}, maxrows = 128, maxkey = 96,
	label = "Accessoires offerts",
	help = "Permis sur toutes les armes, sans achat : un accessoire dont une arme a besoin pour être correcte. "
		.. "Décocher Actif le retire sans perdre la ligne.",
	addlabel = "Ajouter un accessoire",
	options = CLIENT and function()
		local out = {}
		local atts = istable(TFA) and istable(TFA.Attachments) and TFA.Attachments.Atts

		for id, att in pairs(istable(atts) and atts or {}) do
			if isstring(id) and istable(att) then
				local name = isstring(att.Name) and att.Name ~= "" and att.Name or id
				out[#out + 1] = { value = id, label = name .. " (" .. id .. ")" }
			end
		end

		table.sort(out, function(a, b) return a.label < b.label end)

		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

for _, s in ipairs({
	{ "Gate", "Coffret obligatoire",
		"Un accessoire hors du coffret de l'arme (acheté à l'armurier) est refusé. Décoché : tout ce que l'arme accepte se pose." },
	{ "StripDefaults", "Arme livrée nue",
		"Les accessoires que le script de l'arme pose d'office sont retirés à son apparition." },
	{ "RevalidateOnEquip", "Revoir l'arme reçue",
		"Une arme ramassée, sortie de l'inventaire ou donnée par un autre addon repasse au crible de son coffret." },
	{ "KillClientPersist", "Ignorer les accessoires gardés par le jeu du joueur",
		"TFA remet sinon, à chaque apparition d'arme, les accessoires que le joueur avait choisis ailleurs." },
	{ "HideTFAMenu", "Masquer les accessoires du menu TFA",
		"L'équipement passe par l'armurier ; le menu d'inspection garde les statistiques et la courbe de dégâts." },
}) do
	reg({ key = W.SwitchKeys[s[1]], type = "bool", default = W.Config[s[1]] ~= false, label = s[2], help = s[3] })
end

