-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/sh_config.lua











MRP_F4 = MRP_F4 or {}






MRP_F4.Config = MRP_F4.Config or {}

local defaults = {
	 
	 
	Title = "Menu",
	Subtitle = "Métiers, entités et actions rapides",

	




	Window = {
		 
		fracW = 0.86, fracH = 0.86,
		minW = 980, minH = 620,
		maxW = 1680, maxH = 1020,
	},

	



	JobColumns  = { sm = 1, md = 1, lg = 2, xl = 2 },
	ItemColumns = { sm = 1, md = 2, lg = 2, xl = 3 },

	




}

for key, value in pairs(defaults) do
	MRP_F4.Config[key] = value
end










local ID = "mrp_f4"

 
local VARIANTES = {
	{ value = "neutral", label = "Neutre" },
	{ value = "brand",   label = "Ruban" },
	{ value = "aurora",  label = "Aurore" },
	{ value = "success", label = "Vert" },
	{ value = "warning", label = "Orange" },
	{ value = "danger",  label = "Rouge" },
	{ value = "info",    label = "Bleu" },
}

if MRP and MRP.Settings then
	local S = MRP.Settings
	local function reg(def) S.Register(ID, def) end

	S.Addon(ID, "Menu F4", "Ce que le joueur voit dans le menu F4", "users")

	S.Section(ID, "staff", "Staff en ligne", "Le bloc de l'accueil qui dit quels membres de l'équipe sont joignables.")

	reg({ key = "staff_visible", type = "bool", default = true,
		label = "Montrer le staff en ligne",
		help = "Le bloc « Staff en ligne » de l'accueil." })

	reg({ key = "staff_service_seul", type = "bool", default = false,
		label = "Seulement le staff en service",
		help = "Un membre de l'équipe qui joue en civil n'est pas annoncé : seul celui qui a pris son service (menu d'administration) compte." })

	reg({
		key = "staff_rangs", type = "rows", depart = true, maxrows = 16, maxkey = 32, lowerkey = true, allowfree = true,
		default = {
			{ key = "superadmin",      intitule = "Fondateur",       variante = "danger" },
			{ key = "admin",           intitule = "Administrateur",  variante = "warning" },
			{ key = "moderator",       intitule = "Modérateur",      variante = "info" },
			{ key = "moderateur",      intitule = "Modérateur",      variante = "info" },
			{ key = "moderateur_test", intitule = "Modérateur Test", variante = "neutral" },
		},
		label = "Rangs du staff",
		help = "Les rangs annoncés comme staff, avec l'intitulé et la couleur de leur pastille. Un rang absent d'ici n'est pas annoncé.",
		addlabel = "Ajouter un rang…",
		keylabel = "… ou saisir un rang, puis Entrée",
		options = CLIENT and function()
			local out = {}
			for _, g in ipairs(MRP.Mod and MRP.Mod.Groups and MRP.Mod.Groups() or {}) do
				local name = istable(g) and (g.name or g.id) or g
				if isstring(name) then out[#out + 1] = { value = name, label = name } end
			end
			return out
		end or nil,
		columns = {
			{ key = "intitule", label = "Intitulé", type = "text", default = "Staff", maxlen = 24 },
			{ key = "variante", label = "Couleur", type = "choice", default = "neutral", choices = VARIANTES },
		},
	})

	S.Section(ID, "boutique", "Rayons de la boutique", "Le regroupement ne touche que l'affichage : les règles d'achat restent celles de la catégorie d'origine.")

	reg({
		key = "rayons", type = "rows", depart = true, maxrows = 48, maxkey = 48, allowfree = true,
		default = {
			{ key = "Commerce",         rayon = "Divers", fin = 0 },
			{ key = "Sécurité",         rayon = "Divers", fin = 0 },
			{ key = "Santé",            rayon = "Divers", fin = 0 },
			{ key = "Communication",    rayon = "Divers", fin = 0 },
			{ key = "Other",            rayon = "Divers", fin = 0 },
			{ key = "Matériel illégal", rayon = "",       fin = 1 },
			{ key = "Divers",           rayon = "",       fin = 2 },
		},
		label = "Catégories et rayons",
		help = "Une catégorie de la boutique peut rejoindre un autre rayon (vide : elle garde le sien). « En fin de liste » range un rayon en bas, dans cet ordre (0 : à sa place).",
		addlabel = "Ajouter une catégorie…",
		keylabel = "… ou saisir un nom de rayon, puis Entrée",
		options = CLIENT and function()
			local out, seen = {}, {}
			local cats = DarkRP and DarkRP.getCategories and DarkRP.getCategories() or {}
			for _, kind in ipairs({ "entities", "shipments", "weapons", "ammo", "vehicles" }) do
				for _, cat in ipairs(cats[kind] or {}) do
					if isstring(cat.name) and not seen[cat.name] then
						seen[cat.name] = true
						out[#out + 1] = { value = cat.name, label = cat.name }
					end
				end
			end
			return out
		end or nil,
		columns = {
			{ key = "rayon", label = "Rayon où l'afficher", type = "text", default = "", maxlen = 48 },
			{ key = "fin", label = "En fin de liste (rang)", type = "number", min = 0, max = 20, decimals = 0, default = 0 },
		},
	})

	S.Section(ID, "affichage", "Affichage", nil)

	reg({ key = "metiers_indisponibles", type = "bool", default = true,
		label = "Montrer les métiers indisponibles",
		help = "Grisés, avec la raison. Décoché : masqués." })

	reg({ key = "metiers_autre_origine", type = "bool", default = false,
		label = "Montrer les métiers réservés à un autre métier",
		help = "Ceux qu'on ne prend qu'en venant d'un métier précis : ils encombrent la liste sans être accessibles." })

	reg({ key = "articles_indisponibles", type = "bool", default = true,
		label = "Montrer les articles indisponibles",
		help = "Grisés, avec la raison. Décoché : masqués." })

	reg({ key = "apercu_3d", type = "bool", default = false,
		label = "Aperçu 3D des métiers",
		help = "Le personnage en 3D au lieu d'une image fixe : plus vivant, plus coûteux sur une grille de cinquante métiers." })

	reg({ key = "fermer_au_changement", type = "bool", default = true,
		label = "Fermer le menu au changement de métier",
		help = "Son contenu (limites, disponibilités, prix) ne vaut plus." })

	reg({ key = "reglement_url", type = "text", default = "https://modernlyrp.fr/reglement/", maxlen = 200,
		label = "Lien du règlement",
		help = "Le bouton « Règlement » de l'en-tête (adresse https ; vide : pas de bouton). Discord et les autres réseaux viennent de la liste du menu Échap." })
end

 
function MRP_F4.Opt(key, fallback)
	local v = MRP and MRP.Settings and MRP.Settings.Get(ID, key)
	if v == nil then return fallback end
	return v
end

 
 
function MRP_F4.StaffRanks()
	local out = {}

	for _, r in ipairs(MRP_F4.Opt("staff_rangs", {}) or {}) do
		if istable(r) and isstring(r.key) then
			out[r.key] = { name = tostring(r.intitule or r.key), variant = tostring(r.variante or "neutral") }
		end
	end

	return out
end

 
 
 
function MRP_F4.ShopLayout()
	local groups, last = {}, {}

	for i, r in ipairs(MRP_F4.Opt("rayons", {}) or {}) do
		if istable(r) and isstring(r.key) then
			local into = string.Trim(tostring(r.rayon or ""))
			if into ~= "" and into ~= r.key then groups[r.key] = into end

			local rank = tonumber(r.fin) or 0
			if rank > 0 then last[#last + 1] = { name = r.key, rank = rank, i = i } end
		end
	end

	table.sort(last, function(a, b) if a.rank ~= b.rank then return a.rank < b.rank end return a.i < b.i end)

	local names = {}
	for k, l in ipairs(last) do names[k] = l.name end

	return groups, names
end








 
 
 
local BASE_TABS = {
	{ id = "dashboard", label = "Accueil",  icon = "home",   class = "MRPF4Dashboard", order = 1 },
	{ id = "jobs",      label = "Métiers",  icon = "users",  class = "MRPF4Jobs",      order = 2 },
	{ id = "shop",      label = "Entités",  icon = "wallet", class = "MRPF4Shop",      order = 3 },
}

do
	local isBase = {}
	for _, def in ipairs(BASE_TABS) do isBase[def.id] = true end

	local tabs = table.Copy(BASE_TABS)

	for _, def in ipairs(MRP_F4.Config.Tabs or {}) do
		if not isBase[def.id] then tabs[#tabs + 1] = def end
	end

	MRP_F4.Config.Tabs = tabs
end

 
 
 
function MRP_F4.AddTab(def)
	if not def or not def.id then return end

	MRP_F4.RemoveTab(def.id)

	def.order = def.order or 99
	table.insert(MRP_F4.Config.Tabs, def)
end

 
function MRP_F4.RemoveTab(id)
	for i, def in ipairs(MRP_F4.Config.Tabs) do
		if def.id == id then
			table.remove(MRP_F4.Config.Tabs, i)
			return true
		end
	end

	return false
end

 
function MRP_F4.SortedTabs(ply)
	local out = {}

	for _, def in ipairs(MRP_F4.Config.Tabs) do
		if not def.canSee or def.canSee(ply) then
			out[#out + 1] = def
		end
	end

	table.sort(out, function(a, b) return (a.order or 99) < (b.order or 99) end)

	return out
end












local function isPolice(ply) return ply.isCP and ply:isCP() end
local function isMayor(ply) return ply.isMayor and ply:isMayor() end

MRP_F4.Config.Actions = {
	{
		category = "Général", label = "Donner de l'argent", icon = "money",
		run = function()
			MRP.Prompt("Donner de l'argent", "Montant à donner au joueur visé", function(value)
				RunConsoleCommand("darkrp", "give", tostring(math.floor(value)))
			end, { numeric = true, min = 1, placeholder = "0" })
		end,
	},
	{
		category = "Général", label = "Jeter de l'argent", icon = "wallet",
		run = function()
			MRP.Prompt("Jeter de l'argent", "Montant à poser au sol", function(value)
				RunConsoleCommand("darkrp", "dropmoney", tostring(math.floor(value)))
			end, { numeric = true, min = 1, placeholder = "0" })
		end,
	},
	{
		category = "Général", label = "Jeter son arme", icon = "trash",
		run = function() RunConsoleCommand("darkrp", "dropweapon") end,
	},
	{
		category = "Général", label = "Vendre ses portes", icon = "home",
		run = function()
			MRP.Confirm("Vendre ses portes",
				"Toutes vos portes seront revendues. Cette action est définitive.",
				function() RunConsoleCommand("darkrp", "sellalldoors") end,
				{ confirmLabel = "Vendre", variant = "danger" })
		end,
	},

	{
		 
		 
		category = "Général", label = "Touches", icon = "keyboard",
		canSee = function() return MRP.Keys ~= nil end,
		run = function()
			MRP_F4.Close()
			MRP.Keys.Open()
		end,
	},

	{
		category = "Police", label = "Mandat de perquisition", icon = "search",
		 
		canSee = function(ply)
			local P = MRP_Police
			return isPolice(ply) and not (P and P.MandatsActifs and not P.MandatsActifs())
		end,
		run = function()
			MRP_F4.ChoosePlayer("Mandat de perquisition", function(ply)
				local name = ply:Nick()

				MRP.Prompt("Mandat de perquisition", "Motif", function(reason)
					RunConsoleCommand("darkrp", "warrant", name, reason)
				end, { placeholder = "Motif" })
			end)
		end,
	},
	{
		category = "Police", label = "Déclarer recherché", icon = "warning",
		canSee = isPolice,
		run = function()
			MRP_F4.ChoosePlayer("Déclarer recherché", function(ply)
				local name = ply:Nick()

				MRP.Prompt("Déclarer recherché", "Motif", function(reason)
					RunConsoleCommand("darkrp", "wanted", name, reason)
				end, { placeholder = "Motif" })
			end)
		end,
	},

	{
		category = "Mairie", label = "État d'urgence", icon = "shield",
		canSee = isMayor,
		run = function()
			if GetGlobalBool("DarkRP_LockDown") then
				RunConsoleCommand("darkrp", "unlockdown")
			else
				RunConsoleCommand("darkrp", "lockdown")
			end
		end,
	},
	{
		category = "Mairie", label = "Donner un permis", icon = "check",
		canSee = isMayor,
		run = function() RunConsoleCommand("darkrp", "givelicense") end,
	},
}

 
 
 
function MRP_F4.AddAction(def)
	if not def or not def.run then return end

	table.insert(MRP_F4.Config.Actions, def)
end

