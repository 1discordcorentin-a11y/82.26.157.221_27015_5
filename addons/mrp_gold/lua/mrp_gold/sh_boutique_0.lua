-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/sh_boutique.lua








if not MRP.Settings then return end

local ADDON = "mrp_gold"

MRP_Gold.Boutique = MRP_Gold.Boutique or {}
MRP_Gold.Boutique.Privilege = "mrp_gold_tebex"

local function run(geste)
	return SERVER and function(ply, args) return MRP_Gold.Boutique.Geste(geste, ply, args) end or nil
end

MRP.Settings.Section(ADDON, "boutique", "Boutique du site")

MRP.Settings.Register(ADDON, {
	key = "relais_site", type = "bool", default = true,
	label = "Livrer les achats du site en jeu",
	help = "Toutes les 30 secondes, les joueurs connectés reçoivent ce qu'ils ont acheté sur le site, et voient "
		.. "leur nouveau solde de Gold. Coupé : ils le reçoivent à leur prochaine connexion.",
})

MRP.Settings.Register(ADDON, {
	key = "paquets_voir", type = "action",
	label = "Paquets de Gold (Tebex)",
	help = "Le Gold que crédite chaque paquet vendu chez Tebex. Le montant vient d'ici, jamais du paiement.",
	button = "Afficher", icon = "gold", variant = "secondary",
	privilege = "mrp_gold_view",
	run = run("paquets_voir"),
})

MRP.Settings.Register(ADDON, {
	key = "paquet_regler", type = "action",
	label = "Régler un paquet de Gold",
	help = "L'identifiant du paquet chez Tebex, puis le Gold qu'il crédite. 0 : le paquet n'est plus livré.",
	button = "Régler…", icon = "edit", variant = "secondary",
	privilege = MRP_Gold.Boutique.Privilege,
	ask = {
		{ type = "text", label = "Identifiant du paquet chez Tebex", max = 12 },
		{ type = "text", label = "Gold crédité (0 pour le couper)", max = 12 },
	},
	run = run("paquet_regler"),
})

MRP.Settings.Register(ADDON, {
	key = "catalogue_publier", type = "action",
	label = "Envoyer le catalogue au site",
	help = "Le site reçoit les articles et les prix du moment. Il le fait seul toutes les 10 minutes "
		.. "tant qu'un joueur est connecté ; un nouvel article reste caché jusqu'à sa validation sur le site.",
	button = "Envoyer", icon = "upload", variant = "secondary",
	privilege = "mrp_shop_manage",
	run = run("catalogue_publier"),
})

MRP.Settings.Register(ADDON, {
	key = "photos_prendre", type = "action",
	label = "Photographier la boutique",
	help = "Votre jeu prend en photo, en arrière-plan, chaque article du site comme sa carte en jeu, et le site "
		.. "les montre à la place des icônes. Seuls les articles sans photo, ou dont le visuel a changé, sont repris.",
	button = "Photographier", icon = "camera", variant = "secondary",
	privilege = "mrp_shop_manage",
	run = run("photos_prendre"),
})

MRP.Settings.Register(ADDON, {
	key = "photos_reprendre", type = "action",
	label = "Reprendre toutes les photos",
	help = "Comme « Photographier la boutique », mais chaque article est repris, même si sa photo est à jour : "
		.. "pour remplacer des photos ratées.",
	button = "Tout reprendre", icon = "refresh", variant = "secondary",
	privilege = "mrp_shop_manage",
	confirm = "Reprendre la photo de chaque article du site ? Votre jeu y passe quelques minutes.",
	run = run("photos_reprendre"),
})

MRP.Settings.Register(ADDON, {
	key = "controle_voir", type = "action",
	label = "Paiements Tebex à vérifier",
	help = "Chaque achat de Gold est relu chez Tebex dix minutes après. Un paiement introuvable, pour un autre "
		.. "paquet ou un autre joueur, ou remboursé sans que le Gold soit repris, apparaît ici. Rien n'est repris tout seul.",
	button = "Afficher", icon = "shield", variant = "secondary",
	privilege = "mrp_gold_view",
	run = run("controle_voir"),
})

MRP.Settings.Register(ADDON, {
	key = "controle_lancer", type = "action",
	label = "Relire les paiements maintenant",
	help = "Le contrôle passe seul toutes les dix minutes ; ce bouton le lance tout de suite.",
	button = "Relire", icon = "refresh", variant = "secondary",
	privilege = MRP_Gold.Boutique.Privilege,
	run = run("controle_lancer"),
})

