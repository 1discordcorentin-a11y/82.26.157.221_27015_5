-- oink.industries
-- lua source: addons/mrp_saisons/lua/mrp_saisons/sh_avent.lua























local S = MRP_Saisons
local ID = S.ID

S.Avent = S.Avent or {}
local A = S.Avent

A.Types = {
	{ value = "orange", label = "Orange (rien)" },
	{ value = "argent", label = "Argent en jeu" },
	{ value = "gold", label = "Gold" },
	{ value = "ultra", label = "Ultra de la saison" },
	{ value = "bon", label = "Bon de la boutique" },
	{ value = "skin", label = "Skin d'arme précis" },
	{ value = "tuning", label = "Amélioration auto" },
}

A.TypeLabel = {}
for _, t in ipairs(A.Types) do A.TypeLabel[t.value] = t.label end

 
 
 
 
A.Seed = {
	{ key = "orange", nom = "Une orange", type = "orange", valeur = "", poids = 260, stock = 0, par_joueur = 0, jours = "", actif = true },
	{ key = "argent_10000", nom = "10 000 $", type = "argent", valeur = "10000", poids = 250, stock = 0, par_joueur = 0, jours = "", actif = true },
	{ key = "argent_25000", nom = "25 000 $", type = "argent", valeur = "25000", poids = 170, stock = 0, par_joueur = 0, jours = "", actif = true },
	{ key = "argent_50000", nom = "50 000 $", type = "argent", valeur = "50000", poids = 80, stock = 0, par_joueur = 0, jours = "", actif = true },
	{ key = "argent_100000", nom = "100 000 $", type = "argent", valeur = "100000", poids = 20, stock = 0, par_joueur = 2, jours = "", actif = true },
	{ key = "bon_skin", nom = "Un skin d'arme au choix", type = "bon", valeur = "skin", poids = 90, stock = 0, par_joueur = 2, jours = "", actif = true },
	{ key = "tuning:nitro", nom = "Le nitro débloqué", type = "tuning", valeur = "nitro", poids = 45, stock = 0, par_joueur = 1, jours = "", actif = true },
	{ key = "tuning:chrome", nom = "La finition Chrome débloquée", type = "tuning", valeur = "chrome", poids = 30, stock = 0, par_joueur = 1, jours = "", actif = true },
	{ key = "gold_0_5", nom = "0,5 Gold", type = "gold", valeur = "0.5", poids = 20, stock = 0, par_joueur = 1, jours = "", actif = true },
	{ key = "gold_1", nom = "1 Gold", type = "gold", valeur = "1", poids = 5, stock = 10, par_joueur = 1, jours = "", actif = true },
	{ key = "ultra", nom = "L'Ultra de la saison", type = "ultra", valeur = "", poids = 2, stock = 1, par_joueur = 1, jours = "", actif = true },
}

 
 
 

function A.Enabled() return S.Setting("avent_on", true) == true end
function A.CatchUp() return S.Setting("avent_rattrapage", false) == true end

 
function A.GoldUG(valeur)
	local n = tonumber((string.gsub(tostring(valeur or ""), ",", ".")))
	if not n or n ~= n or n <= 0 or n > 100 then return nil end

	return math.floor(n * ((MRP_Gold and MRP_Gold.UG) or 1000000) + 0.5)
end

 
function A.Money(valeur)
	local n = tonumber((string.gsub(tostring(valeur or ""), "[%s ]", "")))
	if not n or n ~= n or n < 1 or n > 10000000 then return nil end

	return math.floor(n)
end

 
function A.ParseDays(text)
	text = string.Trim(tostring(text or ""))
	if text == "" then return nil end

	local set, any = {}, false

	for part in string.gmatch(text, "[^,;]+") do
		local a, b = string.match(part, "^%s*(%d+)%s*%-%s*(%d+)%s*$")

		a, b = tonumber(a), tonumber(b)

		if not a then
			a = tonumber(string.match(part, "^%s*(%d+)%s*$"))
			b = a
		end

		if a and b then
			for d = math.max(1, math.min(a, b)), math.min(24, math.max(a, b)) do
				set[d] = true
				any = true
			end
		end
	end

	return any and set or {}
end

 
 
 
function A.Lots()
	local out, bad = {}, {}

	for _, row in ipairs(S.Setting("avent_lots", A.Seed) or {}) do
		if istable(row) and isstring(row.key) then
			local t, v = row.type, tostring(row.valeur or "")
			local why

			if not A.TypeLabel[t] then why = "type inconnu"
			elseif t == "argent" and not A.Money(v) then why = "montant illisible"
			elseif t == "gold" and not A.GoldUG(v) then why = "montant de gold illisible"
			elseif t == "bon" and v ~= "skin" and v ~= "half" then why = "bon inconnu (skin ou half)"
			elseif t == "skin" and v == "" then why = "skin manquant"
			elseif t == "tuning" and (v == "" or not string.match(v, "^[%w_:%-]+$")) then why = "déblocage manquant" end

			if why then
				bad[#bad + 1] = ("%s : %s"):format(row.key, why)
			else
				out[#out + 1] = {
					id = row.key,
					nom = (isstring(row.nom) and row.nom ~= "") and row.nom or row.key,
					type = t,
					valeur = v,
					poids = math.max(0, math.floor(tonumber(row.poids) or 0)),
					stock = math.max(0, math.floor(tonumber(row.stock) or 0)),
					par_joueur = math.max(0, math.floor(tonumber(row.par_joueur) or 0)),
					jours = isstring(row.jours) and row.jours or "",
					actif = row.actif ~= false,
				}
			end
		end
	end

	return out, bad
end

 
 
 

local function presets()
	local out = {}
	local function add(key, label) out[#out + 1] = { value = key, label = label } end

	add("orange", "Une orange (rien)")

	for _, n in ipairs({ 5000, 10000, 25000, 50000, 100000, 250000 }) do
		add("argent_" .. n, (MRP.Money and MRP.Money(n)) or (n .. " $"))
	end

	add("gold_0_5", "0,5 Gold")
	add("gold_1", "1 Gold")
	add("ultra", "L'Ultra de la saison")

	add("bon_skin", "Bon : un skin d'arme au choix")
	add("bon_half", "Bon : un article à 0,5 G au choix")

	local T = MRP_Tuning

	if T then
		if T.NITRO_KEY then add("tuning:" .. T.NITRO_KEY, "Amélioration auto : nitro") end

		for _, c in ipairs(T.Unlocks or {}) do
			if isstring(c.id) and isstring(c.name) then add("tuning:" .. c.id, "Amélioration auto : " .. c.name) end
		end

		if istable(T.Slots) and isfunction(T.CompKey) then
			for _, slot in ipairs(T.Slots) do
				if slot.kind == "tier" and isstring(slot.id) then
					add("tuning:" .. T.CompKey(slot.id), "Pièce Compétition : " .. tostring(slot.name or slot.label or slot.id))
				end
			end
		end
	end

	local W = MRP_Weapons and MRP_Weapons.Skins

	if W and isfunction(W.List) then
		local ok, list = pcall(W.List)

		if ok and istable(list) then
			for _, e in ipairs(list) do
				if isstring(e.att) then
					local arme = e.class and weapons.Get(e.class)
					local nomArme = arme and arme.PrintName or e.class or "arme"

					add("skin:" .. e.att, ("Skin : %s (%s)"):format(tostring(e.name or e.att), tostring(nomArme)))
				end
			end
		end
	end

	return out
end

A.Presets = presets

 
function A.SeedFor(key)
	for _, row in ipairs(A.Seed) do
		if row.key == key then
			local copy = table.Copy(row)
			copy.key = nil
			return copy
		end
	end

	key = tostring(key or "")

	local n = string.match(key, "^argent_(%d+)$")
	if n then
		return { nom = (MRP.Money and MRP.Money(tonumber(n))) or (n .. " $"), type = "argent", valeur = n,
			poids = 100, stock = 0, par_joueur = 0, jours = "", actif = true }
	end

	local g = string.match(key, "^gold_([%d_]+)$")
	if g then
		local v = string.gsub(g, "_", ".")
		return { nom = string.gsub(v, "%.", ",") .. " Gold", type = "gold", valeur = v,
			poids = 5, stock = 0, par_joueur = 1, jours = "", actif = true }
	end

	local u = string.match(key, "^tuning:(.+)$")
	if u then
		local nom = u

		for _, p in ipairs(presets()) do
			if p.value == key then nom = string.gsub(p.label, "^Amélioration auto : ", "") end
		end

		return { nom = nom, type = "tuning", valeur = u, poids = 30, stock = 0, par_joueur = 1, jours = "", actif = true }
	end

	local s = string.match(key, "^skin:(.+)$")
	if s then
		local nom = "Skin " .. s

		for _, p in ipairs(presets()) do
			if p.value == key then nom = string.gsub(p.label, "^Skin : ", "Skin ") end
		end

		return { nom = nom, type = "skin", valeur = s, poids = 20, stock = 0, par_joueur = 1, jours = "", actif = true }
	end

	if key == "bon_half" then
		return { nom = "Un article à 0,5 G au choix", type = "bon", valeur = "half", poids = 20, stock = 0, par_joueur = 1, jours = "", actif = true }
	end
end

 
 
 

if not MRP.Settings then return end

local function reg(def) MRP.Settings.Register(ID, def) end

local function send(op)
	net.Start(S.NetAdmin)
	net.WriteString(op)
	net.WriteString("")
	net.WriteString("")
	net.SendToServer()
end

MRP.Settings.Section(ID, "avent", "Calendrier de l'Avent",
	"Une case par jour sur le site (modernlyrp.fr/avent/), du 1er au 24 décembre, pour chaque joueur qui a lié Steam et Discord à son compte. "
	.. "Le site tire le lot, le jeu le livre tout seul dans la minute, même hors ligne (sauf un skin précis, livré à la connexion).")

reg({ key = "avent_on", type = "bool", default = true,
	label = "Calendrier ouvert",
	help = "Décoché : le site montre le calendrier fermé, plus aucune case ne s'ouvre. Les lots déjà gagnés sont livrés quand même." })

reg({ key = "avent_rattrapage", type = "bool", default = false,
	label = "Rattraper les jours manqués",
	help = "Coché : un joueur peut ouvrir les cases des jours passés. Décoché : seulement la case du jour." })

reg({ key = "avent_etat", type = "action",
	label = "État du calendrier",
	help = "Cases ouvertes, lots sortis et stock restant (lus sur le site), livraisons en attente, lignes écartées.",
	button = "Afficher", icon = "info", variant = "secondary",
	onClick = CLIENT and function() send("avent_etat") end or nil })

reg({ key = "avent_sync", type = "action",
	label = "Envoyer les lots au site maintenant",
	help = "Le jeu les envoie seul à chaque changement et toutes les 10 minutes.",
	button = "Envoyer", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function() send("avent_sync") end or nil })

reg({ key = "avent_lots", type = "rows", default = A.Seed, depart = true,
	maxrows = 64, maxkey = 48, allowfree = true,
	label = "Lots du calendrier",
	keylabel = "… ou une clé (argent_75000, gold_0_5), puis Entrée",
	addlabel = "Ajouter un lot…",
	help = "Chaque case tire un lot au hasard, selon son poids (sur la somme des poids). « Stock » : combien peuvent sortir pour tout le "
		.. "serveur (0 : sans limite). « Par joueur » : combien un même joueur peut en gagner (0 : sans limite). « Jours » : 24, 1-12 ou "
		.. "5, 20-24 (vide : tous). Un lot épuisé ou déjà gagné assez de fois n'est plus tiré : la case tire parmi les autres.",
	columns = {
		{ key = "nom", label = "Nom affiché", type = "text", maxlen = 40, default = "" },
		{ key = "type", label = "Type", type = "choice", choices = A.Types, default = "orange" },
		{ key = "valeur", label = "Valeur", type = "text", maxlen = 48, default = "" },
		{ key = "poids", label = "Poids", type = "number", min = 0, max = 100000, decimals = 0, default = 10 },
		{ key = "stock", label = "Stock", type = "number", min = 0, max = 1000000, decimals = 0, default = 0 },
		{ key = "par_joueur", label = "Par joueur", type = "number", min = 0, max = 24, decimals = 0, default = 0 },
		{ key = "jours", label = "Jours", type = "text", maxlen = 32, default = "" },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
	options = CLIENT and presets or nil,
	seed = A.SeedFor })

