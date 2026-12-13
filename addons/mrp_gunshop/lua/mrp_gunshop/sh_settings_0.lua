-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/sh_settings.lua












MRP_GunShop = MRP_GunShop or {}

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_gunshop", "Armurier",
	"Le catalogue, les vitrines posées sur la map, et le PNJ qui les vend.",
	"shield")

local function register(def) MRP.Settings.Register("mrp_gunshop", def) end

 
 
 
MRP.Settings.PoseButton("mrp_gunshop",
	"L'armurier se pose, se déplace, change de modèle ou de nom et se retire dans l'éditeur de pose ({touche:@mrp_pose}). "
		.. "Les présentoirs d'armes y ont leur carte, qui ouvre leur mode pose (aussi depuis le catalogue).")

register({
	key = "edit", type = "action",
	label = "Catalogue",
	help = "Armes, armures, prix, munitions, accessoires proposés et conditions. Les "
		.. "accessoires se cochent dans la liste de l'arme : aucun identifiant "
		.. "à retenir.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_GunShop.OpenEditor() end or nil,
})

register({
	key = "seed", type = "action",
	label = "Armes installées",
	help = "Ajoute au catalogue les armes TFA présentes sur le serveur que personne ne vend "
		.. "(ni l'arsenal de la police, ni les armes blanches), désactivées le temps de régler "
		.. "leur prix. Rien n'est écrasé : les prix et les accessoires déjà réglés restent. "
		.. "Le catalogue tient 64 armes au plus.",
	button = "Ajouter les manquantes", icon = "weapon", variant = "secondary",
	onClick = CLIENT and function()
		net.Start("mrp_gunshop.Seed")
		net.SendToServer()
	end or nil,
})









register({
	key = "armor_cap", type = "number", default = 100,
	min = 1, max = 255, decimals = 0, suffix = " pts",
	label = "Plafond d'armure",
	help = "L'armurier n'ajoute jamais d'armure au-delà : un gilet de 50 points "
		.. "acheté à 80 n'en rend que 20, et un joueur déjà au plafond se voit "
		.. "refuser l'achat, sans être débité.",
})







register({
	key = "dealer_close", type = "bool", default = true,
	label = "Fermer l'armurier quand un vendeur est en ville",
	help = "Le PNJ baisse le rideau et renvoie vers lui. Les armes passent "
		.. "par ses cargaisons F4, les accessoires et les munitions par ses caisses.",
})

 
 
 
register({
	key = "underground_shop", type = "choice", default = "marche_noir", maxlen = 32,
	label = "Armurerie du marché noir",
	help = "L'armurerie clandestine du catalogue. Ses PNJ ne ferment pas quand un "
		.. "vendeur d'armes est en ville et ne se braquent pas ; le receleur vend "
		.. "ses armes.",
	choices = function()
		local out, seen = { { value = "", label = "Aucune" } }, { [""] = true }

		for _, shop in ipairs((MRP_GunShop.Catalog or {}).shops or {}) do
			if isstring(shop.key) and not seen[shop.key] then
				seen[shop.key] = true
				out[#out + 1] = { value = shop.key, label = (shop.label ~= "" and shop.label or shop.key) }
			end
		end

		local current = MRP.Settings.Get("mrp_gunshop", "underground_shop")

		for _, key in ipairs({ "marche_noir", current }) do
			if isstring(key) and not seen[key] then
				seen[key] = true
				out[#out + 1] = { value = key, label = key .. " (pas au catalogue)" }
			end
		end

		return out
	end,
})

register({
	key = "dealer_jobs", type = "jobs", default = "gun", maxlen = 200,
	label = "Métiers de vendeur d'armes",
	help = "Un vendeur "
		.. "mort ou en cellule ne compte pas : sinon la ville entière "
		.. "resterait fermée pendant qu'il dort en prison.",
})

register({
	key = "dealer_pistols", type = "bool", default = true,
	label = "Le vendeur d'armes ne porte que des pistolets",
	help = "Ramassage, F4, PNJ, sac, armes à vie : tant qu'il exerce, aucune arme "
		.. "longue ne va dans ses mains. Ses fusils sont de la marchandise, qu'un "
		.. "autre joueur ramasse. Mêlée, grenades et outils restent permis.",
})

register({
	key = "f4_ratio", type = "number", default = 0.7,
	min = 0.1, max = 1.5, decimals = 2, suffix = " x",
	label = "Prix des armes au F4",
	help = "Part du prix du PNJ que l'armurier paie pour une arme au F4. 0,7 : "
		.. "30 % de marge s'il revend au prix du PNJ. Les armes du F4 suivent le "
		.. "catalogue toutes seules (hors marché noir et armes à vie).",
})

register({
	key = "f4_armor_max", type = "number", default = 3,
	min = 1, max = 20, decimals = 0,
	label = "Gilets posés en même temps",
	help = "Par vendeur : les gilets achetés au F4 et pas encore enfilés. Les "
		.. "gilets du F4 suivent les armures du catalogue, au même prix que les armes.",
})












register({
	key = "cam_adapt", type = "number", default = 0.75,
	min = 0, max = 1, decimals = 2,
	label = "Adaptation à la taille de l'arme",
	help = "1 : chaque arme remplit la zone pareil, un pistolet paraît alors "
		.. "énorme. 0 : un pistolet occupe moins de place qu'un fusil, à sa "
		.. "vraie mesure. Entre les deux, les petites armes restent petites sans "
		.. "être perdues. L'arme reste centrée dans tous les cas.",
})

register({
	key = "cam_distance", type = "number", default = 1,
	min = 0.4, max = 2.5, decimals = 2, suffix = " x",
	label = "Recul de la caméra",
	help = "Pour toutes les armes, au centre de la zone libre : au-dessus de 1, "
		.. "l'arme paraît plus petite ; en dessous, plus grande. La molette "
		.. "rapproche ou éloigne à partir de là.",
})

register({
	key = "display_clearance", type = "number", default = 0.6,
	min = 0.1, max = 1.5, decimals = 2, suffix = " x",
	label = "Dégagement des vitrines",
	help = "De combien l'arme s'écarte du mur ou du comptoir qu'elle touche. "
		.. "1 : la demi-boîte du modèle entière, géométriquement exact mais "
		.. "visiblement trop, parce qu'une arme n'est pas une boîte.",
})

register({
	key = "reload", type = "action",
	label = "Relire la base",
	help = "Recharge catalogue et vitrines depuis la base de données, sans "
		.. "redémarrer. Utile après une modification faite en dehors du jeu.",
	button = "Relire", icon = "refresh", variant = "ghost",
	onClick = CLIENT and function()
		LocalPlayer():ConCommand("mrp_gunshop_reload")
	end or nil,
})
















MRP.Settings.Section("mrp_gunshop", "braquage", "Braquage de l'armurerie",
	"En plus des règles communes des commerces (onglet Vendeurs).")

register({
	key = "rob_min_police", type = "number", default = 2,
	min = 0, max = 16, decimals = 0,
	label = "Policiers requis",
	help = "Policiers en service vivants (Métiers > Droits des métiers) pour que l'armurier se laisse braquer. "
		.. "Banque 4, casino et bijouterie 3, armurerie de la police 2. 0 : aucun minimum.",
})










MRP.Settings.Section("mrp_gunshop", "caisses", "Caisses du vendeur d'armes",
	"Posées gratuitement par le vendeur. Prix : ceux du catalogue pour l'arme que le client tient.")

register({
	key = "case_cost", type = "number", default = 0.7,
	min = 0.1, max = 1, decimals = 2, suffix = " x",
	label = "Part de l'armurerie sur les ventes",
	help = "Ce que le vendeur ne touche pas sur une vente de ses caisses. 0,7 : il "
		.. "garde 30 % du prix payé par le client.",
})

register({
	key = "att_stock", type = "number", default = 10,
	min = 1, max = 100, decimals = 0,
	label = "Accessoires par caisse",
	help = "Une caisse vide disparaît. Le vendeur en repose une depuis son comptoir.",
})

register({
	key = "att_max", type = "number", default = 2,
	min = 1, max = 10, decimals = 0,
	label = "Caisses d'accessoires posées en même temps",
	help = "Par vendeur.",
})

register({
	key = "ammo_stock", type = "number", default = 20,
	min = 1, max = 200, decimals = 0,
	label = "Recharges par caisse de munitions",
	help = "Une caisse vide disparaît.",
})

register({
	key = "ammo_reserve", type = "number", default = 5,
	min = 1, max = 50, decimals = 0,
	label = "Recharges en réserve, au plus",
	help = "Par joueur et par type de munition. 5 : un Beretta (30 cartouches par recharge) "
		.. "se remplit jusqu'à 150 cartouches en réserve.",
})

register({
	key = "ammo_max", type = "number", default = 2,
	min = 1, max = 10, decimals = 0,
	label = "Caisses de munitions posées en même temps",
	help = "Par vendeur. Toutes ses caisses partent avec lui quand il quitte le métier ou le serveur.",
})

 
function MRP_GunShop.RobMinPolice()
	local v = tonumber(MRP.Settings.Get("mrp_gunshop", "rob_min_police"))
	if not v or v ~= v then v = 2 end

	return math.Clamp(math.floor(v), 0, 16)
end


