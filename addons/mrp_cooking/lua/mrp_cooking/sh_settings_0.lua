-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_settings.lua










local C = MRP_Cooking
local ID = "mrp_cooking"

MRP.Settings.Addon(ID, "Cuisine", "Faim, postes du cuisinier, commandes et livraisons", "food")

local function reg(def) MRP.Settings.Register(ID, def) end

MRP.RegisterPrivilege(C.Privilege, "superadmin", "Gérer la cuisine (recettes, postes posés)")
MRP.RegisterPrivilege(C.PrivilegeFeed, "admin", "Rassasier tout le monde d'un coup (secours, mrp_config > Cuisine)")

reg({
	key = "rassasier", type = "action",
	label = "Rassasier tout le monde",
	help = "Secours : la faim de chaque joueur connecté remonte à 100 %. Pour un moment où personne ne peut manger (pas de cuisinier, cuisine en panne). Même geste en console : mrp_cooking_rassasier.",
	button = "Rassasier", icon = "food", variant = "secondary",
	onClick = CLIENT and function()
		MRP.Confirm("Rassasier tout le monde ?", "La faim de chaque joueur connecté remonte à 100 %.", function()
			net.Start(C.Net.Rassasier)
			net.SendToServer()
		end, { confirmLabel = "Rassasier" })
	end or nil,
})

reg({
	key = "edit", type = "action",
	label = "Recettes",
	help = "Créer un plat ou un bac, régler ses étapes, sa faim rendue, ses prix et sa prime de livraison.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() C.OpenEditor() end or nil,
})

 
 
 
 

 
 
local function staff(index)
	net.Start(C.Net.Staff)
		net.WriteUInt(index, 4)
	net.SendToServer()
end

reg({
	key = "place", type = "action",
	label = "Poser un poste",
	help = "Sans l'acheter, pour un essai ou un événement. Visez le sol avant d'ouvrir ce menu, puis choisissez le poste : il s'y pose à plat, tourné vers vous. Il vous appartient : seul son propriétaire, cuisinier, peut y travailler.",
	button = "Poser ici", icon = "plus", variant = "secondary",
	onClick = CLIENT and function()
		local choices = {}
		for i, kind in ipairs(C.StationOrder) do
			choices[i] = { label = C.Stations[kind].name, icon = C.Stations[kind].icon }
		end

		MRP.Choose("Poser un poste", choices, function(index) staff(index) end)
	end or nil,
})

reg({
	key = "remove", type = "action",
	label = "Retirer le poste visé",
	help = "Visez un poste de près avant d'ouvrir ce menu : il disparaît, acheté ou posé. Ce qui est posé dessus retombe, les commandes d'une passe sont annulées et remboursées. Un poste acheté au F4 n'est pas remboursé à son cuisinier.",
	button = "Retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Retirer le poste visé", "Le poste que vous visez disparaît. S'il a été acheté au F4, son cuisinier n'est pas remboursé.",
			function() staff(0) end, { confirmLabel = "Retirer", variant = "danger" })
	end or nil,
})

 
 
 

reg({
	key = "hunger", type = "bool", default = true,
	label = "Faim pilotée par la cuisine",
	help = "Coupé, la faim suit le réglage de DarkRP (hungerspeed), sans pause ni plancher.",
})

reg({
	key = "hunger_minutes", type = "number", default = 60, min = 5, max = 480,
	label = "Vitesse de la faim : ventre plein → vide (min)",
	help = "Minutes de jeu pour passer de 100 % à 0 %. Plus petit, la faim descend plus vite ; plus grand, plus lentement. Pris en compte dans les 10 s, sans redémarrage. DarkRP d'origine : un peu plus de 8.",
})

reg({
	key = "hunger_pause", type = "bool", default = true,
	label = "Pas de cuisinier, pas de faim",
	help = "La faim s'arrête tant qu'aucun cuisinier n'est connecté.",
})

reg({
	key = "starve_damage", type = "number", default = 2, min = 0, max = 20,
	label = "Dégâts de famine (PV / 10 s)",
	help = "Subis à 0 % de faim. 0 : on a faim, mais on n'en meurt pas.",
})

 
 
 

reg({
	key = "category", type = "text", default = "Cuisine", maxlen = 32,
	label = "Catégorie du F4",
})

 
 
local postes = {}
for _, kind in ipairs(C.StationOrder) do
	postes[#postes + 1] = { key = kind, prix = C.Stations[kind].price }
end

reg({
	key = "postes", type = "rows", default = postes, depart = true, maxrows = 32, maxkey = 32,
	label = "Prix des postes",
	help = "Ce que coûte chaque poste de cuisine au F4.",
	options = CLIENT and function()
		local out = {}
		for _, kind in ipairs(C.StationOrder) do out[#out + 1] = { value = kind, label = C.Stations[kind].name } end
		return out
	end or nil,
	columns = { { key = "prix", label = "Prix ($)", type = "number", min = 0, max = 100000, decimals = 0, default = 500 } },
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(postes) do
			local v = ancien("price_" .. r.key)
			if v ~= nil then vu = true end
			out[#out + 1] = { key = r.key, prix = tonumber(v) or r.prix }
		end
		return vu and out or nil
	end,
})

reg({
	key = "crate_price", type = "number", default = 600, min = 0, max = 20000,  
	label = "Prix d'une livraison de produits ($)",
	help = "Le coût de revient du cuisinier : c'est ce qui retire l'argent du jeu.",
})

reg({
	key = "crate_units", type = "number", default = 40, min = 5, max = 200,
	label = "Produits par livraison",
})

reg({
	key = "fridge_capacity", type = "number", default = 120, min = 20, max = 500,
	label = "Contenance du frigo (produits)",
})

 
 
 

reg({
	key = "tickets_max", type = "number", default = 6, min = 1, max = 12,
	label = "Tickets en cours au plus",
})

reg({
	key = "ticket_ttl", type = "number", default = 600, min = 120, max = 3600,
	label = "Durée d'un ticket client (s)",
	help = "Passé ce délai, le ticket est annulé et le client remboursé.",
})

 
 
 

reg({
	key = "dish_ttl", type = "number", default = 600, min = 60, max = 3600,
	label = "Durée de vie d'un plat (s)",
	help = "Comptée depuis le service (en préparation : depuis la dernière couche). Un plat commandé est réservé à son client le temps réglé ci-dessous.",
})

reg({
	key = "dish_max", type = "number", default = 8, min = 1, max = 30,
	label = "Plats posés au plus par cuisine",
})

 
 
reg({
	key = "reserve_time", type = "number", default = 120, min = 0, max = 3600,
	label = "Plat réservé à son client (s)",
	help = "Passé ce délai après le service, un plat que son client n'est pas venu prendre ne lui est plus réservé : n'importe qui peut le manger (réglage suivant). Le client, lui, peut toujours le manger sans repayer. 0 : réservé jusqu'à la fin de sa durée de vie.",
})

reg({
	key = "reserve_after", type = "choice", default = "free",
	choices = {
		{ value = "free", label = "N'importe qui le mange gratuitement" },
		{ value = "sale", label = "Il se vend au prix de la borne" },
	},
	label = "Plat non réclamé",
	help = "Ce que devient un plat commandé que son client n'a pas pris à temps (délai ci-dessus), ou dont le client s'est déconnecté (délai ci-dessous).",
})

reg({
	key = "guest_grace", type = "number", default = 180, min = 0, max = 1800,
	label = "Client déconnecté : plat gardé (s)",
	help = "Un client qui se déconnecte retrouve son plat sans repayer s'il revient dans ce délai. Le plus court de ce délai et du précédent s'applique.",
})

 
 
 

MRP.Settings.Section(ID, "pret", "Plats tout prêts",
	"Les plats de la carte en vente au F4, déjà dressés : le cuisinier les pose sur son comptoir, chacun achète et mange tout de suite (deux appuis sur la touche utiliser), au prix de sa borne. Pour les moments où cuisiner prend trop de temps.")

reg({
	key = "pret_on", type = "bool", default = true,
	label = "Plats tout prêts au F4",
})

reg({
	key = "pret_cost_pct", type = "number", default = 35, min = 0, max = 100,
	label = "Prix d'achat au F4 (% du prix du plat)",
	help = "Ce que paie le cuisinier pour un plat tout prêt, en part du prix du plat au catalogue. Il le revend au prix de sa borne : la différence est sa marge.",
})

reg({
	key = "pret_max", type = "number", default = 4, min = 1, max = 20,
	label = "Plats tout prêts posés au plus, par plat",
})

 
 
 

local function get(key, lo, hi, def)
	local v = tonumber(MRP.Settings.Get(ID, key))
	if not v or v ~= v then return def end
	return math.Clamp(v, lo, hi)
end

local function flag(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v == true
end

function C.HungerOn() return flag("hunger", true) end
function C.HungerMinutes() return get("hunger_minutes", 5, 480, 60) end
function C.HungerPause() return flag("hunger_pause", true) end
function C.StarveDamage() return get("starve_damage", 0, 20, 2) end

function C.CategoryName()
	local v = MRP.Settings.Get(ID, "category")
	return isstring(v) and v ~= "" and v or "Cuisine"
end

function C.StationPrice(kind)
	local def = C.Stations[kind]
	local rows = MRP.Settings.Get(ID, "postes")
	for _, row in ipairs(istable(rows) and rows or {}) do
		if row.key == kind and tonumber(row.prix) then return math.floor(math.Clamp(tonumber(row.prix), 0, 100000)) end
	end
	return math.floor(def and def.price or 0)
end

function C.CratePrice() return math.floor(get("crate_price", 0, 20000, 600)) end  
function C.CrateUnits() return math.floor(get("crate_units", 5, 200, 40)) end
function C.FridgeCapacity() return math.floor(get("fridge_capacity", 20, 500, 120)) end

function C.TicketsMax() return math.floor(get("tickets_max", 1, 12, 6)) end
function C.TicketTTL() return get("ticket_ttl", 120, 3600, 600) end

function C.DishTTL() return get("dish_ttl", 60, 3600, 600) end
function C.PretOn() return flag("pret_on", true) end
function C.PretCostPct() return get("pret_cost_pct", 0, 100, 35) end
function C.PretMax() return math.floor(get("pret_max", 1, 20, 4)) end
function C.DishMax() return math.floor(get("dish_max", 1, 30, 8)) end
function C.ReserveTime() return get("reserve_time", 0, 3600, 120) end
function C.GuestGrace() return get("guest_grace", 0, 1800, 180) end
 
function C.UnclaimedFree() return MRP.Settings.Get(ID, "reserve_after") ~= "sale" end

