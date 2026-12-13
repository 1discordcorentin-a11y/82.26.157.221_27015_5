-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/sh_settings.lua











MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

if CLIENT then
	 
	function C.Admin(op, data)
		net.Start("mrp_concession.Admin")
			MRP.Net.WriteString(op, 32)
			MRP.Net.WriteTable(data or {})
		net.SendToServer()
	end
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_concession", "Concession automobile",
	"Les catalogues de véhicules (vente et service), leurs prix, et le garage des joueurs.",
	"key")

local function register(def) MRP.Settings.Register("mrp_concession", def) end

 
MRP.Settings.PoseButton("mrp_concession",
	"Les concessionnaires, les garages et leurs sorties de véhicule se posent, se déplacent et se retirent dans "
		.. "l'éditeur de pose ({touche:@mrp_pose}) ; le PNJ y choisit son catalogue, et change de modèle ou de nom. "
		.. "Le concessionnaire vend ; le garage (type « Garage ») sort, range et revend les véhicules achetés dans son "
		.. "catalogue. Tant qu'aucun garage n'est posé pour un catalogue, son concessionnaire garde l'onglet « Mon garage ». "
		.. "Chaque sortie se rattache à son PNJ (champ « Concessionnaire ») ; sans sortie, le véhicule apparaît devant le PNJ.")

register({
	key = "catalog", type = "action",
	label = "Catalogues des concessions",
	help = "Créer un catalogue, de vente (on achète, le véhicule va au garage) ou de service (on sort un "
		.. "véhicule prêté), choisir ses métiers, ses véhicules et leurs prix. Chaque PNJ montre le catalogue "
		.. "choisi dans sa fiche de l'éditeur de pose ({touche:@mrp_pose}). Un véhicule a le même prix dans tous les catalogues où il est vendu ; "
		.. "retiré de la vente, il reste dans le garage de ceux qui l'ont acheté.",
	button = "Gérer les catalogues", icon = "edit", variant = "primary",
	onClick = CLIENT and function() C.Admin("cat_list") end or nil,
})

register({
	key = "respec", type = "action",
	label = "Refaire les fiches techniques",
	help = "Remesure chaque véhicule en vente : à faire après avoir changé un réglage "
		.. "dans « Réglage des véhicules », ou après la mise à jour d'un pack.",
	button = "Remesurer", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function() C.Admin("respec") end or nil,
})

 
register({
	key = "gift", type = "action",
	label = "Offrir un véhicule à un joueur",
	help = "Un joueur connecté, un véhicule Glide du serveur (en vente ou non), sa couleur et sa livrée : il entre "
		.. "dans le garage du personnage joué, sans rien payer, et lui seul le sort. Droit ULX "
		.. "« mrp_concession_offrir » (XGUI, ModernlyRP) ; chaque don s'écrit aux journaux.",
	button = "Offrir un véhicule", icon = "plus", variant = "secondary",
	onClick = CLIENT and function() if C.GiftOpen then C.GiftOpen() end end or nil,
})

register({
	key = "gift_take", type = "action",
	label = "Retirer un véhicule offert",
	help = "La liste des véhicules offerts encore dans un garage, joueur connecté ou non. Sorti, le véhicule "
		.. "disparaît ; les pièces de tuning montées partent avec lui.",
	button = "Retirer un véhicule offert", icon = "trash", variant = "secondary",
	onClick = CLIENT and function() if C.GiftTakeOpen then C.GiftTakeOpen() end end or nil,
})

register({
	key = "gift_resale", type = "bool", default = false,
	label = "Les véhicules offerts se revendent",
	help = "Décoché : un véhicule offert par l'équipe ne se revend pas au garage. Coché : il se revend comme les "
		.. "autres ; rien n'ayant été payé, le joueur ne touche que sa part des pièces de tuning montées.",
})

 
register({
	key = "max_owned", type = "number", default = 0,
	min = 0, max = 100, decimals = 0,
	label = "Véhicules achetés au plus, par personnage",
	help = "Le nombre de véhicules qu'un personnage peut avoir dans son garage. Garage plein, il en vend un "
		.. "pour en acheter un autre ; ceux qu'il a déjà ne lui sont jamais retirés. 0 : pas de limite.",
})

register({
	key = "max_owned_gold", type = "bool", default = true,
	label = "Les véhicules de prestige comptent",
	help = "Coché : les véhicules payés en Gold comptent dans ce plafond, et ne s'achètent plus garage plein. "
		.. "Décoché : ils sont à part, ni comptés ni bloqués.",
})

register({
	key = "max_out", type = "number", default = 1,
	min = 1, max = 5, decimals = 0,
	label = "Véhicules sortis à la fois",
	help = "Par joueur. Sortir un véhicule de plus demande d'en ranger un.",
})

register({
	key = "respawn_delay", type = "number", default = 60,
	min = 0, max = 1800, decimals = 0, suffix = " s",
	label = "Délai après une destruction",
	help = "Temps à attendre avant de ressortir un véhicule détruit.",
})

register({
	key = "respawn_delay_removed", type = "number", default = 0,
	min = 0, max = 1800, decimals = 0, suffix = " s",
	label = "Délai après un retrait",
	help = "Véhicule retiré sans être détruit (destructeur, nettoyage par l'équipe) : il rentre au garage et se ressort après ce temps. 0 : tout de suite.",
})

register({
	key = "store_distance", type = "number", default = 1500,
	min = 200, max = 6000, decimals = 0, suffix = " u",
	label = "Distance pour ranger",
	help = "Un véhicule se range s'il est à moins de cette distance du garage.",
})

register({
	key = "store_broken_far", type = "bool", default = true,
	label = "Ranger de loin un véhicule en panne",
	help = "Moteur à zéro (il ne démarre plus), épave ou panne sèche : le propriétaire le range depuis le "
		.. "garage, où qu'il soit. Moteur et carrosserie ressortent dans le même état ; le réservoir "
		.. "ressort toujours plein (Daykew, 24 et 25/11/2026).",
})

register({
	key = "store_broken_tower", type = "bool", default = true,
	label = "Dépanneur en ville : pas de rangement de loin",
	help = "Tant qu'un dépanneur est en ville, un véhicule en panne ne se range plus de loin : le propriétaire "
		.. "appelle le dépanneur (Urgences, sur le téléphone), qui le ramène (Daykew, 24/11/2026).",
})

register({
	key = "abandon_delay", type = "number", default = 5,
	min = 0, max = 120, decimals = 0, suffix = " min",
	label = "Panne abandonnée : retour au garage",
	help = "Un véhicule en panne que personne ne vient chercher rentre seul au garage après ce délai, "
		.. "toujours en panne. Le délai s'arrête tant qu'une dépanneuse le porte ou qu'un mécanicien est à côté. "
		.. "0 : jamais (Daykew, 24/11/2026).",
})

register({
	key = "abandon_delay_tower", type = "number", default = 15,
	min = 0, max = 120, decimals = 0, suffix = " min",
	label = "Panne abandonnée, dépanneur en ville",
	help = "Le même délai quand un dépanneur est en ville : plus long, le temps qu'il arrive. 0 : jamais.",
})

register({
	key = "nuancier", type = "rows", depart = true, maxrows = 64, maxkey = 4,
	default = (function()
		local rows = {}
		for n, p in ipairs(MRP_Concession.PaintDefaults or {}) do
			rows[n] = { key = tostring(n), nom = p.name, rouge = p.col.r, vert = p.col.g, bleu = p.col.b, actif = true }
		end
		return rows
	end)(),
	label = "Nuancier",
	help = "Les couleurs de carrosserie proposées à l'achat. La clé est le numéro de la couleur, gardé par chaque "
		.. "véhicule peint : en ajouter avec un numéro neuf, ne jamais en réutiliser un. Décocher Actif la retire du "
		.. "choix, les véhicules déjà peints la gardent. Le numéro 1 (Origine, sans teinte) existe toujours.",
	addlabel = "Ajouter une couleur",
	keylabel = "Numéro neuf de la couleur, puis Entrée",
	columns = {
		{ key = "nom", label = "Nom", type = "text", maxlen = 32, default = "" },
		{ key = "rouge", label = "Rouge", type = "number", min = 0, max = 255, decimals = 0, default = 255 },
		{ key = "vert", label = "Vert", type = "number", min = 0, max = 255, decimals = 0, default = 255 },
		{ key = "bleu", label = "Bleu", type = "number", min = 0, max = 255, decimals = 0, default = 255 },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

register({
	key = "custom_paint", type = "bool", default = true,
	label = "Peinture personnalisée",
	help = "En plus du nuancier, le joueur compose sa propre teinte de carrosserie.",
})

register({
	key = "custom_paint_price", type = "number", default = 0,
	min = 0, max = 1000000, decimals = 0,
	label = "Supplément peinture personnalisée",
	help = "Ajouté au prix du véhicule quand l'acheteur choisit sa propre teinte. 0 : gratuit.",
})

register({
	key = "resale_percent", type = "number", default = 50,
	min = 0, max = 95, decimals = 0, suffix = " %",
	label = "Reprise d'un véhicule",
	help = "Ce que le concessionnaire rend quand un joueur lui revend un véhicule rangé : ce pourcentage "
		.. "du prix du véhicule (le plus bas entre le prix payé et le prix du catalogue) et des pièces de "
		.. "tuning montées, qui partent avec lui. Les véhicules de prestige ne se revendent pas. 0 : pas de revente.",
})

register({
	key = "license_to_buy", type = "bool", default = false,
	label = "Permis exigé pour acheter",
	help = "Un joueur sans aucun permis (mrp_permis) ne peut pas acheter. "
		.. "Le permis reste de toute façon exigé pour conduire.",
})

 
register({
	key = "job_lock", type = "bool", default = true,
	label = "Véhicules de service réservés à leurs métiers",
	help = "Un véhicule sorti par une concession de service ne s'ouvre qu'aux métiers de cette concession "
		.. "(ceux du catalogue et du véhicule) : un citoyen ne vole pas une voiture de police. Le suspect "
		.. "menotté installé par un agent et le blessé chargé par un ambulancier passent toujours ; "
		.. "l'équipe passe avec le droit ULX « mrp_concession_vehicule_service » (XGUI, ModernlyRP). "
		.. "Les véhicules achetés restent à leur propriétaire, quel que soit son métier.",
})

register({
	key = "job_lock_passengers", type = "bool", default = true,
	label = "Les passagers aussi",
	help = "Coché : un autre métier ne monte ni au volant ni à l'arrière. Décoché : il ne prend pas le "
		.. "volant, mais peut monter comme passager.",
})

register({
	key = "job_lock_guests", type = "bool", default = true,
	label = "Passagers du conducteur",
	help = "Coché : quand le propriétaire du véhicule est au volant, dans un métier de la concession, "
		.. "n'importe qui peut monter à l'arrière (un agent qui dépose quelqu'un). Le passager ne prend "
		.. "jamais le volant, même en changeant de place ou une fois le conducteur descendu. "
		.. "Sans conducteur, ou avec un autre au volant, le véhicule reste fermé.",
})

register({
	key = "job_lock_cp", type = "bool", default = true,
	label = "Forces de l'ordre entre elles",
	help = "Coché : tout métier des forces de l'ordre monte dans un véhicule de police, quelle que soit "
		.. "la concession (un agent dans la voiture du S.W.A.T.). Décoché : chacun les siens.",
})

