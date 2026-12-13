-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/sh_staff.lua


















MRP_GROWOP = MRP_GROWOP or {}

MRP_GROWOP.PRIV_STAFF = "mrp_growop.staff"

 
MRP_GROWOP.ACTIONS_STAFF = {
	 
	 
	 
	{ id = 4, key = "labo_sauver", label = "Sauvegarder les installations publiques",
		help = "Pots, lampes, cuves et machines posés par le staff réapparaissent à chaque redémarrage.",
		button = "Sauvegarder", icon = "check", variant = "secondary" },
	{ id = 5, key = "labo_retirer", label = "Retirer les installations publiques",
		help = "Efface la sauvegarde et retire ces installations de la map.",
		button = "Retirer", icon = "trash", variant = "danger",
		confirm = "Toutes les installations publiques sauvegardées seront retirées." },
	{ id = 6, key = "zones_retirer", label = "Retirer les points de dépôt",
		help = "Tous les points où les joueurs déposent leur marchandise (export et livraison de meth). Un par un, ils se posent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).",
		button = "Retirer", icon = "trash", variant = "danger",
		confirm = "Tous les points de dépôt de cette map seront retirés." },
	{ id = 7, key = "anciens_pnj", label = "Retirer les anciens acheteurs de meth",
		help = "Le revendeur prend la meth : retire les acheteurs de meth, leurs points de livraison et leurs sauvegardes. L'exportateur se gère dans l'éditeur de pose ({touche:@mrp_pose}).",
		button = "Retirer", icon = "trash", variant = "danger",
		confirm = "Les acheteurs de meth et les points de livraison zmlab2 de cette map seront retirés." },
}

 
MRP_GROWOP.EDITEURS_STAFF = {
	{ key = "edit_plantes", label = "Variétés", help = "Croissance, rendement, prix et apparence des souches.",
		cmd = "zgo2_plant_editor" },
	{ key = "edit_pots", label = "Pots", help = "Bonus et apparence des pots.", cmd = "zgo2_pot_editor" },
	{ key = "edit_bongs", label = "Bongs", help = "Les bongs vendus par le revendeur.", cmd = "zgo2_bong_editor" },
}

function MRP_GROWOP.PoserStaff()
	if not MRP or not MRP.Settings then return false end

	MRP.Settings.Addon("mrp_growop", "Culture",
		"Revendeur, installations publiques et éditeurs de GrowOP.", "sparkle")

	 
	 
	 
	MRP.Settings.PoseButton("mrp_growop",
		"Le revendeur, l'exportateur et les points de dépôt (export et livraison de meth) se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}), " ..
		"enregistrés pour cette map à chaque geste.")

	for _, a in ipairs(MRP_GROWOP.ACTIONS_STAFF) do
		MRP.Settings.Register("mrp_growop", {
			key = a.key, type = "action", label = a.label, help = a.help,
			button = a.button, icon = a.icon, variant = a.variant,
			onClick = CLIENT and function()
				local function go()
					net.Start("mrp_growop.Staff")
						net.WriteUInt(a.id, 4)
					net.SendToServer()
				end
				if a.confirm then
					MRP.Confirm(a.label, a.confirm, go, { confirmLabel = a.button, variant = "danger" })
				else
					go()
				end
			end or nil,
		})
	end

	for _, e in ipairs(MRP_GROWOP.EDITEURS_STAFF) do
		MRP.Settings.Register("mrp_growop", {
			key = e.key, type = "action", label = "Éditeur : " .. e.label, help = e.help,
			button = "Ouvrir l'éditeur", icon = "edit", variant = "secondary",
			onClick = CLIENT and function()
				 
				 
				 
				 
				 
				local p = vgui.GetHoveredPanel()
				while IsValid(p) and not (isfunction(p.SetSubtitle) and isfunction(p.Close)) do
					p = p:GetParent()
				end
				if IsValid(p) then p:Close() end
				timer.Simple(0.25, function() RunConsoleCommand(e.cmd) end)
			end or nil,
		})
	end

	MRP_GROWOP.PoserReglages()
	return true
end

 
 
 
 
 
 
 
 
 
 
 

local ID = "mrp_growop"

 
local CIBLES = {
	prix_mult       = { { "WeedPriceMultiplicator" }, 1 },
	revendeur_part  = { { "NPC", "QuickSell", "Rate" }, 75 },
	thc_bonus       = { { "Plant", "thc_bonus_boost" }, 10 },
	thc_bonus_duree = { { "Plant", "thc_bonus_time" }, 300 },
	main_eau        = { { "Watertank", "UseAmount" }, 200 },
	pompe_debit     = { { "Pump", "TransferRate" }, 25 },
	pompe_pots      = { { "Pump", "PotLimit" }, 12 },
	pompe_batterie  = { { "Pump", "PowerUsage" }, 1 },
}

local function lireCfg(chemin)
	local t = zgo2 and zgo2.config
	for _, k in ipairs(chemin) do
		if not istable(t) then return nil end
		t = t[k]
	end
	return t
end

local function ecrireCfg(chemin, v)
	local t = zgo2 and zgo2.config
	for i = 1, #chemin - 1 do
		if not istable(t) then return end
		t = t[chemin[i]]
	end
	if istable(t) then t[chemin[#chemin]] = v end
end

 
MRP_GROWOP.CfgOrigine = MRP_GROWOP.CfgOrigine or {}

local function defaut(cle)
	local c = CIBLES[cle]
	if MRP_GROWOP.CfgOrigine[cle] == nil then
		local v = tonumber(lireCfg(c[1]))
		if v then MRP_GROWOP.CfgOrigine[cle] = v end
	end
	return MRP_GROWOP.CfgOrigine[cle] or c[2]
end

 
function MRP_GROWOP.Reglage(cle, secours)
	if MRP and MRP.Settings and MRP.Settings.Get then
		local ok, v = pcall(MRP.Settings.Get, ID, cle)
		if ok and v ~= nil then return v end
	end
	return secours
end

 
function MRP_GROWOP.AppliquerReglages()
	if not (zgo2 and zgo2.config) then return end
	for cle, c in pairs(CIBLES) do
		local v = tonumber(MRP_GROWOP.Reglage(cle, nil))
		if v then ecrireCfg(c[1], v) end
	end
end

local function num(cle, min, max, decimals, label, help, suffix)
	MRP.Settings.Register(ID, {
		key = cle, type = "number", default = defaut(cle), min = min, max = max,
		decimals = decimals, suffix = suffix, label = label, help = help,
	})
end

function MRP_GROWOP.PoserReglages()
	if not (MRP and MRP.Settings and MRP.Settings.Register) then return false end

	if MRP.Settings.Section then
		MRP.Settings.Section(ID, "vente", "Vente de l'herbe",
			"Ce que rapporte l'herbe, partout où elle se vend : revendeur, point de dépôt, marchés.")
	end
	num("prix_mult", 0, 5, 2, "Multiplicateur du prix de l'herbe",
		"Appliqué au prix au gramme de chaque variété (celles créées à l'hybrideur comprises), dans toutes les ventes. 1 : les prix de l'éditeur des variétés.")
	num("revendeur_part", 0, 100, 0, "Part payée par le revendeur (vente rapide)",
		"En pour cent du prix au gramme. Le point de dépôt et les marchés paient le prix plein, au cours de la ville.", " %")
	MRP.Settings.Register(ID, {
		key = "thc_effet", type = "number", default = 1, min = 0, max = 10, decimals = 2, suffix = " %",
		label = "Effet du THC sur le prix (par point)",
		help = "Chaque point de THC au-dessus de celui de la variété ajoute ce pourcentage au prix, chaque point en dessous le retire. 0 : le THC ne compte pas.",
	})
	MRP.Settings.Register(ID, {
		key = "thc_ecart_max", type = "number", default = 25, min = 0, max = 100, decimals = 0, suffix = " %",
		label = "Écart de prix maximal dû au THC",
		help = "Le THC ne peut ni monter ni baisser le prix de plus de ce pourcentage.",
	})
	MRP.Settings.Register(ID, {
		key = "thc_50_neutre", type = "bool", default = true,
		label = "Un THC de 50 % exactement ne change pas le prix",
		help = "Avant le prix au THC, la presse rendait tous ses bocaux à 50 %. Coché, une herbe à 50 % exactement se vend comme une herbe au THC de sa variété : le stock pressé avant ce changement garde sa valeur. "
			.. "Décoché, 50 % compte comme les autres valeurs.",
	})
	num("thc_bonus", 0, 50, 0, "Bonus de THC d'une plante laissée mûre",
		"Points de THC gagnés par une plante prête qu'on attend avant de récolter.", " pts")
	num("thc_bonus_duree", 0, 3600, 0, "Attente pour le bonus de THC complet",
		"Secondes passées mûre avant la récolte pour toucher tout le bonus (il monte peu à peu).", " s")

	if MRP.Settings.Section then
		MRP.Settings.Section(ID, "arrosage", "Arrosage",
			"Arrosage à la main depuis une cuve, et pompe qui arrose seule les pots qui lui sont branchés.")
	end
	num("main_eau", 1, 5000, 0, "Eau versée à chaque arrosage à la main",
		"Ce qu'un clic sur un pot, depuis la cuve, retire de la cuve et verse dans le pot.")
	num("pompe_debit", 1, 1000, 0, "Débit de la pompe, par pot et par seconde",
		"La pompe partage l'eau de la cuve entre tous les pots qui en ont besoin, sans en perdre. Quand la cuve manque d'eau, chaque pot en reçoit une part égale.")
	num("pompe_pots", 1, 64, 0, "Pots branchés au plus sur une pompe", "")
	num("pompe_batterie", 0, 50, 2, "Batterie consommée par seconde de pompage",
		"Seulement quand la pompe verse de l'eau : à l'arrêt, cuve vide ou pots pleins, elle ne consomme rien.")

	if MRP_GROWOP.PoserReglagesHybrideur then MRP_GROWOP.PoserReglagesHybrideur() end

	MRP_GROWOP.AppliquerReglages()
	 
	if MRP_GROWOP.PoserCargaisonTHC then pcall(MRP_GROWOP.PoserCargaisonTHC) end
	return true
end

 
function MRP_GROWOP.PoserReglagesHybrideur()
	if MRP.Settings.Section then
		MRP.Settings.Section(ID, "hybrideur", "Hybrideur",
			"Les variétés que les joueurs créent en croisant des branches.")
	end
	MRP.Settings.Register(ID, {
		key = "hybride_lignee", type = "bool", default = true,
		label = "Un croisement, une seule variété",
		help = "Croiser les mêmes variétés redonne la variété déjà créée (et ses graines) au lieu d'en ajouter une nouvelle à chaque fois. "
			.. "Un croisement d'une seule variété avec elle-même est refusé, et un nom déjà pris aussi. Coupé : chaque croisement crée une variété, comme à l'origine.",
	})
end

hook.Add("MRP.SettingChanged", "MRP_GROWOP.Reglages", function(addon)
	if addon == ID and MRP_GROWOP.AppliquerReglages then MRP_GROWOP.AppliquerReglages() end
end)

 
 
 
 
 
 
 
 
 

 
MRP_GROWOP.THC_PRESSE = 50

 
 
 
function MRP_GROWOP.FacteurTHC(id, thc)
	thc = tonumber(thc)
	if not thc or thc <= 0 then return 1 end
	local effet = tonumber(MRP_GROWOP.Reglage("thc_effet", 1)) or 0
	if effet <= 0 then return 1 end
	 
	 
	 
	if math.abs(thc - MRP_GROWOP.THC_PRESSE) < 1e-6 and MRP_GROWOP.Reglage("thc_50_neutre", true) ~= false then
		return 1
	end
	local plante = zgo2 and zgo2.Plant and zgo2.Plant.GetData(id)
	local base = plante and plante.weed and tonumber(plante.weed.thc) or 50
	local ecart = (tonumber(MRP_GROWOP.Reglage("thc_ecart_max", 25)) or 25) / 100
	return math.Clamp(1 + effet / 100 * (thc - base), 1 - ecart, 1 + ecart)
end

 
function MRP_GROWOP.PrixGramme(id, thc)
	if not (zgo2 and zgo2.Plant and zgo2.Plant.GetData(id)) then return 0 end
	return zgo2.Plant.GetSellValue(id) * MRP_GROWOP.FacteurTHC(id, thc)
end

