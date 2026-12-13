-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_settings.lua










MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_tuning", "Préparation automobile",
	"Les pièces, leurs prix, et qui les monte : l'atelier ou le mécanicien.",
	"tool")

local function register(def) MRP.Settings.Register("mrp_tuning", def) end

 
MRP.Settings.PoseButton("mrp_tuning",
	"Le préparateur, les garages de service et les sorties de dépanneuse se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}) ; le préparateur y change aussi de modèle ou de nom.")

register({
	key = "edit", type = "action",
	label = "Catalogue des pièces",
	help = "Prix par rareté, échelle des effets, pièce retirée de la vente. "
		.. "Une pièce retirée reste montée sur les voitures qui l'ont déjà.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() T.OpenEditor() end or nil,
})

register({
	key = "paint_editor", type = "action",
	label = "Nuancier de carrosserie",
	help = "Prix par famille, par motif et par couche ; monnaie (dollars ou Gold), accès Ultra et niveau ; "
		.. "remise Ultra ; teintes ajoutées ou retirées du nuancier.",
	button = "Ouvrir le nuancier", icon = "edit", variant = "primary",
	onClick = CLIENT and function() T.OpenPaintEditor() end or nil,
})

register({
	key = "bodykit_editor", type = "action",
	label = "Kit carrosserie",
	help = "Les bodygroups de chaque véhicule vendu (pare-chocs, aileron, capot...) : en vente ou non, nom, catégorie, "
		.. "vue, prix, accès Ultra et niveau, noms des variantes ; part du prix du véhicule par défaut et dictionnaire.",
	button = "Ouvrir le kit carrosserie", icon = "edit", variant = "primary",
	onClick = CLIENT and function() T.OpenBodyKitEditor() end or nil,
})

register({
	key = "paint_reset", type = "action",
	label = "Remettre d'usine la carrosserie visée",
	help = "Visez une voiture (moins de 400 unités) : toutes ses couches de carrosserie sont retirées. "
		.. "Le joueur garde ses teintes débloquées.",
	button = "Remettre d'usine", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		net.Start("mrp_tuning.PaintReset")
		net.SendToServer()
	end or nil,
})






register({
	key = "photo_enabled", type = "bool", default = true,
	label = "Photo de la cabine vers Discord",
	help = "Le bouton Photo sous la voiture, à la cabine de peinture du PNJ : la voiture, telle qu'on l'essaie, "
		.. "part sur le salon Discord des photos (webhook ci-dessous), avec le nom RP du joueur et la voiture.",
})

register({
	key = "photo_cooldown", type = "number", default = 120,
	min = 10, max = 3600, decimals = 0, suffix = " s",
	label = "Photo : délai entre deux envois",
	help = "Par joueur, compté dès le début de l'envoi.",
})

register({
	key = "photo_per_day", type = "number", default = 5,
	min = 1, max = 50, decimals = 0, suffix = " photos",
	label = "Photo : envois par joueur et par jour",
	help = "Au-delà, la cabine refuse jusqu'au lendemain. Chaque photo envoyée est notée dans les logs (Tuning), "
		.. "avec le joueur et la voiture : l'image vient de son jeu, le serveur ne peut pas en vérifier le contenu.",
})

register({
	key = "photo_webhook", type = "action",
	label = "Salon Discord des photos",
	help = "L'adresse du webhook du salon où partent les photos de la cabine. Gardée sur le serveur, jamais envoyée "
		.. "aux joueurs. Vide pour couper. En console serveur : mrp_tuning_photo_webhook <adresse>.",
	button = "Poser le webhook", icon = "image",
	onClick = CLIENT and function()
		MRP.Prompt("Salon des photos de voitures", "Adresse du webhook Discord", function(v)
			net.Start("mrp_tuning.PhotoWebhook")
				MRP.Net.WriteString(string.Trim(v or ""), 200)
			net.SendToServer()
		end, { placeholder = "https://discord.com/api/webhooks/…", confirmLabel = "Enregistrer" })
	end or nil,
})

register({
	key = "adaptable_rate", type = "number", default = 7,
	min = 0, max = 50, decimals = 1, suffix = " %",
	label = "Prix d'une pièce Adaptable",
	help = "En part du prix de la voiture au concessionnaire : 7 % d'une voiture à 125 000 $ font 8 750 $ "
		.. "la pièce. À 0, ou pour une voiture hors catalogue ou vendue en Gold, le prix du catalogue des pièces.",
})

register({
	key = "sport_rate", type = "number", default = 10,
	min = 0, max = 50, decimals = 1, suffix = " %",
	label = "Prix d'une pièce Sport",
	help = "En part du prix de la voiture au concessionnaire : 10 % d'une voiture à 125 000 $ font 12 500 $ "
		.. "la pièce. À 0, ou pour une voiture hors catalogue ou vendue en Gold, le prix du catalogue des pièces.",
})

register({
	key = "prepa_rate", type = "number", default = 13,
	min = 0, max = 50, decimals = 1, suffix = " %",
	label = "Prix d'une pièce Préparation",
	help = "En part du prix de la voiture au concessionnaire : 13 % d'une voiture à 125 000 $ font 16 250 $ "
		.. "la pièce. À 0, ou pour une voiture hors catalogue ou vendue en Gold, le prix du catalogue des pièces. "
		.. "Le montage Compétition n'en dépend pas.",
})

 
register({
	key = "alarm_duration", type = "number", default = 60,
	min = 5, max = 300, decimals = 0, suffix = " s",
	label = "Alarme : durée",
	help = "Après un crochetage, l'alarme sonne jusqu'à ce que le propriétaire verrouille ou déverrouille, "
		.. "et au plus tard pendant cette durée.",
})

register({
	key = "alarm_volume", type = "number", default = 80,
	min = 10, max = 100, decimals = 0, suffix = " %",
	label = "Alarme : volume",
	help = "Prend effet au prochain déclenchement.",
})








 
 
 
 
register({
	key = "mechanic_close", type = "bool", default = false,
	label = "Fermer l'atelier quand un mécanicien est en service",
	help = "Le PNJ renvoie vers lui. Un mécanicien mort ou en cellule ne compte "
		.. "pas : la ville ne reste pas sans atelier pendant qu'il dort en prison.",
})

register({
	key = "mechanic_jobs", type = "jobs", default = "mecano", maxlen = 200,
	label = "Métiers de mécanicien",
	help = "Ceux qui ont l'atelier et la tablette : réparer et personnaliser.",
})

register({
	key = "work_lock", type = "bool", default = true,
	label = "Voiture verrouillée pendant le travail du mécanicien",
	help = "Tant qu'une intervention est ouverte (pièce, carrosserie, réparation) ou qu'un kit de réparation "
		.. "est en train de servir dessus, personne ne prend le volant, sauf le mécanicien qui y travaille, "
		.. "et la dépanneuse ne l'accroche pas. Celui qui était au volant à l'acceptation du devis descend. "
		.. "Daykew, 03/12/2026.",
})

register({
	key = "tow_jobs", type = "jobs", default = "depanneur", maxlen = 200,
	label = "Métiers de dépanneur",
	help = "Ceux qui conduisent la dépanneuse et reçoivent les appels de panne (séparés du mécanicien le 17/10/2026).",
})

register({
	key = "npc_labour", type = "number", default = 400,
	min = 0, max = 20000, decimals = 0, suffix = " $",
	label = "Main-d'œuvre de l'atelier",
	help = "Facturée par pièce montée ou déposée au PNJ. C'est elle que le "
		.. "mécanicien bat, ou justifie par son service.",
})

register({
	key = "labour_max", type = "number", default = 5000,
	min = 0, max = 100000, decimals = 0, suffix = " $",
	label = "Main-d'œuvre maximale d'un mécanicien",
	help = "Plafond de ce qu'un mécanicien peut demander pour une intervention. "
		.. "Le client voit le montant avant d'accepter ; la borne évite seulement "
		.. "qu'un devis ne serve à vider un compte d'un clic distrait.",
})

register({
	key = "mechanic_lift", type = "bool", default = true,
	label = "Le dessous de caisse se travaille sur un pont",
	help = "Ligne d'échappement, transmission, suspensions : ces points se "
		.. "serrent par-dessous, l'œil plus bas que le plancher. Décoché, ils "
		.. "passent au bas de caisse, sur le côté, pour une carte sans pont "
		.. "élévateur. Vaut pour les interventions ouvertes ensuite.",
})

 
 
 
 



















register({
	key = "car_ref", type = "number", default = 150000,
	min = 1000, max = 100000000, decimals = 0, suffix = " $",
	label = "Selon la voiture : prix du catalogue jusqu'à",
	help = "Une voiture qui coûte jusqu'à ce montant paie cosmétiques et réparations au prix du catalogue "
		.. "(le plancher). Au-dessus, ils montent en proportion du prix de la voiture.",
})

register({
	key = "car_max", type = "number", default = 1500000,
	min = 1000, max = 100000000, decimals = 0, suffix = " $",
	label = "Selon la voiture : plafond",
	help = "Au-delà de ce prix de voiture, rien ne monte plus : une voiture plus chère paie comme celle-ci "
		.. "(avec les réglages d'usine, dix fois le catalogue). Le kit carrosserie s'y arrête aussi.",
})











register({
	key = "repair_body", type = "number", default = 120,
	min = 0, max = 100000, decimals = 0, suffix = " $",
	label = "Carrosserie : prix par tranche de 10 %",
	help = "Une voiture à 64 % de carrosserie paie quatre tranches. Prix d'une voiture bon marché : "
		.. "il monte avec le prix de la voiture (réglages « Selon la voiture »).",
})

register({
	key = "repair_engine", type = "number", default = 200,
	min = 0, max = 100000, decimals = 0, suffix = " $",
	label = "Moteur : prix par tranche de 10 %",
	help = "Un moteur mort (épave, noyé) paie les dix tranches. Prix d'une voiture bon marché : "
		.. "il monte avec le prix de la voiture (réglages « Selon la voiture »).",
})

register({
	key = "repair_tyres", type = "number", default = 250,
	min = 0, max = 100000, decimals = 0, suffix = " $",
	label = "Prix d'un pneu crevé",
})

register({
	key = "npc_repair_factor", type = "number", default = 1.5,
	min = 1.05, max = 10, decimals = 2, suffix = " ×",
	label = "Majoration des réparations à l'atelier (PNJ)",
	help = "Le PNJ ne répare que quand aucun mécanicien n'est en service, et plus cher : "
		.. "le mécanicien doit rester le meilleur choix. Quel que soit ce réglage, un poste réparé au PNJ "
		.. "ne coûte jamais moins que chez un mécanicien au tarif de référence (pièces et main-d'œuvre).",
})

register({
	key = "atelier_radius", type = "number", default = 600,
	min = 100, max = 3000, decimals = 0, suffix = " u",
	label = "Atelier (PNJ) sans zone : distance acceptée",
	help = "L'atelier ne travaille que sur une voiture sortie et garée dans sa zone "
		.. "(« Zone de l'atelier » ci-dessous). Un atelier sans zone prend les voitures garées "
		.. "à cette distance de lui (52 u ≈ 1 m).",
})

register({
	key = "atelier_zone_tool", type = "action",
	label = "Zone de l'atelier",
	help = "Tracez où les voitures sont acceptées par l'atelier (PNJ), comme une zone d'immobilier : "
		.. "clic gauche sur un coin puis sur le coin opposé, molette pour la hauteur, clic gauche pour valider. "
		.. "Clic droit retire la boîte visée. Plusieurs boîtes s'additionnent ; chacune sert l'atelier le plus proche.",
	button = "Prendre l'outil", icon = "tool", variant = "primary",
	onClick = CLIENT and function() T.TakeZoneTool() end or nil,
})
















local function kitAdmin(id)
	return CLIENT and function()
		net.Start("mrp_tuning.KitAdmin")
			MRP.Net.WriteString(id, 16)
		net.SendToServer()
	end or nil
end

register({
	key = "kit_give", type = "action",
	label = "Me donner un kit de réparation",
	help = "Pour essayer : la caisse à outils arrive dans vos mains (une seule sur soi). "
		.. "Clic gauche maintenu sur l'avant d'une voiture au moteur abîmé.",
	button = "Donner", icon = "tool", variant = "secondary",
	onClick = kitAdmin("repairkit"),
})

register({
	key = "wheel_give", type = "action",
	label = "Me donner une roue de secours",
	help = "Pour essayer : la roue arrive dans vos mains (une seule sur soi). "
		.. "Clic gauche maintenu sur une roue crevée.",
	button = "Donner", icon = "tool", variant = "secondary",
	onClick = kitAdmin("sparewheel"),
})

register({
	key = "kit_factor", type = "number", default = 2,
	min = 1.2, max = 5, decimals = 1, suffix = " ×",
	label = "Kit et roue de secours : facteur de prix",
	help = "Le kit coûte ce facteur fois la réparation complète du moteur chez un mécanicien "
		.. "(pièces et main-d'œuvre de référence) ; la roue de secours, ce facteur fois un pneu changé. "
		.. "Le prix ne descend jamais sous celui du mécanicien le plus cher possible.",
})

register({
	key = "kit_time", type = "number", default = 25,
	min = 5, max = 120, decimals = 0, suffix = " s",
	label = "Kit de réparation : durée",
	help = "Clic gauche maintenu sur l'avant de la voiture. Bouger, changer d'arme ou prendre un coup annule ; "
		.. "le kit n'est consommé qu'à la fin.",
})

register({
	key = "wheel_time", type = "number", default = 15,
	min = 5, max = 120, decimals = 0, suffix = " s",
	label = "Roue de secours : durée",
	help = "Clic gauche maintenu sur la roue crevée.",
})

register({
	key = "kit_move", type = "number", default = 40,
	min = 10, max = 200, decimals = 0, suffix = " u",
	label = "Kit et roue : déplacement toléré",
	help = "Au-delà de cette distance depuis l'endroit où il a commencé, le joueur a « bougé » : le geste est annulé.",
})

register({
	key = "kit_npc_always", type = "bool", default = false,
	label = "Le PNJ vend kit et roue même avec un mécanicien en ville",
	help = "Décoché (voulu) : dès qu'un joueur a le métier de mécanicien, le PNJ ne vend plus ni kit ni roue de "
		.. "secours et renvoie vers lui. À cocher seulement pour un essai.",
})

register({
	key = "kit_f4", type = "bool", default = true,
	label = "Kit de réparation au F4",
	help = "Vendu au F4 (rubrique Véhicules) tant qu'aucun mécanicien n'est en ville : un joueur en panne loin de "
		.. "tout se dépanne seul. Daykew, 24/11/2026.",
})

register({
	key = "kit_f4_price", type = "number", default = 9000,
	min = 0, max = 200000, decimals = 0, suffix = " $",
	label = "Prix du kit de réparation (F4 et atelier)",
	help = "Le même prix au F4 et au PNJ de l'atelier ; un mécanicien le revend à ce prix au plus.",
})

register({
	key = "kit_mech", type = "bool", default = true,
	label = "Kit de réparation illimité pour le mécanicien",
	help = "Le mécanicien porte en permanence un kit de réparation (donné avec le métier) qui ne s'use pas : "
		.. "il remet un moteur à neuf à la volée, hors de son garage. Il ne se lâche pas et ne se range pas ; "
		.. "il part quand on quitte le métier. Daykew, 03/12/2026.",
})

register({
	key = "kit_resale_min", type = "number", default = 80,
	min = 50, max = 100, decimals = 0, suffix = " %",
	label = "Revente par le mécanicien : prix minimal",
	help = "Le mécanicien revend un kit ou une roue de son stock de fournitures à un joueur, "
		.. "entre ce pourcentage du prix du PNJ et le prix du PNJ.",
})

register({
	key = "kit_mech_share", type = "number", default = 35,
	min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Revente par le mécanicien : sa part",
	help = "Ce que le mécanicien encaisse sur le prix payé par le joueur ; le reste part à la ville, comme les "
		.. "pièces d'une réparation. À 35 %, un kit revendu rapporte à peu près une réparation au tarif plafond.",
})


















function T.RegisterTariffSettings(kinds)
	local depart = {}

	for _, k in ipairs(kinds) do
		depart[#depart + 1] = { key = k.id, min = k.min, max = k.max }
	end

	register({
		key = "tarifs", type = "rows", default = depart, depart = true, maxrows = 32, maxkey = 32,
		label = "Tarifs de main-d'œuvre",
		help = "Par type de travail, la fourchette dans laquelle le mécanicien choisit sa main-d'œuvre depuis la "
			.. "tablette. Le plancher empêche de casser les prix ; le plafond ne dépasse jamais la main-d'œuvre "
			.. "maximale d'un mécanicien. Le milieu de la fourchette est le tarif de référence : celui d'un "
			.. "mécanicien qui n'a rien réglé, et celui dont partent le prix du kit et le plancher du PNJ.",
		options = CLIENT and function()
			local out = {}
			for _, k in ipairs(kinds) do out[#out + 1] = { value = k.id, label = k.name .. " (" .. k.unit .. ")" } end
			return out
		end or nil,
		columns = {
			{ key = "min", label = "Plancher ($)", type = "number", min = 0, max = 20000, decimals = 0, default = 0 },
			{ key = "max", label = "Plafond ($)", type = "number", min = 0, max = 100000, decimals = 0, default = 1000 },
		},
		migrer = function(ancien)
			local out, vu = {}, false
			for _, k in ipairs(kinds) do
				local lo, hi = ancien("tariff_min_" .. k.id), ancien("tariff_max_" .. k.id)
				if lo ~= nil or hi ~= nil then vu = true end
				out[#out + 1] = { key = k.id, min = tonumber(lo) or k.min, max = tonumber(hi) or k.max }
			end
			return vu and out or nil
		end,
	})
end

 
 
 
 
 
function T.RegisterLabourCoefSettings(defaults)
	local COEF = {
		key = "coef", label = "Main-d'œuvre (%)", type = "number", default = 100,
		min = T.LabourCoefMin or 10, max = T.LabourCoefMax or 1000, decimals = 0,
	}

	 
	local function vehicles()
		local out = {}

		for class, stored in pairs(scripted_ents.GetList()) do
			if not string.StartsWith(class, "base_") and T.LabourCategoryOf(class) then out[class] = stored.t end
		end

		return out
	end

	register({
		key = "labour_coef_category", type = "rows", default = table.Copy(defaults), maxrows = 64, maxkey = 64,
		label = "Main-d'œuvre par catégorie de voiture",
		help = "Les tarifs du mécanicien valent pour une voiture ordinaire (100 %). Sur le pont, le devis les multiplie "
			.. "par le pourcentage de la catégorie de la voiture : 200 % sur une supercar, c'est deux fois plus pour le "
			.. "mécanicien. Une catégorie absente reste à 100 %. Toute voiture installée est rangée d'elle-même dans sa catégorie.",
		addlabel = "Ajouter une catégorie…",
		columns = { COEF },
		options = CLIENT and function()
			local count = {}

			for class in pairs(vehicles()) do
				local cat = T.LabourCategoryOf(class)
				count[cat] = (count[cat] or 0) + 1
			end

			local out = {}

			for cat, n in SortedPairs(count) do
				out[#out + 1] = { value = cat, label = ("%s (%d voiture%s)"):format(T.LabourCategoryName(cat), n, n > 1 and "s" or "") }
			end

			return out
		end or nil,
	})

	register({
		key = "labour_coef_vehicle", type = "rows", default = {}, maxrows = 128, maxkey = 64, lowerkey = true,
		label = "Main-d'œuvre par voiture",
		help = "Pour une voiture qui ne suit pas sa catégorie : son pourcentage remplace celui de la catégorie.",
		addlabel = "Ajouter une voiture…",
		columns = { COEF },
		options = CLIENT and function()
			local out = {}

			for class, t in SortedPairs(vehicles()) do
				local name = isstring(t.PrintName) and t.PrintName ~= "" and t.PrintName or class
				out[#out + 1] = { value = class, label = ("%s - %s"):format(name, T.LabourCategoryName(T.LabourCategoryOf(class))) }
			end

			table.SortByMember(out, "label", true)

			return out
		end or nil,
		seed = function(class)
			return { coef = (T.LabourCoef(class)) }
		end,
	})
end







register({
	key = "tow_enabled", type = "bool", default = true,
	label = "Dépanneuse du dépanneur",
	help = "La dépanneuse se sort au PNJ « Concession de service » des dépanneurs (ligne de son catalogue). Décoché, le camion sort encore mais sans crochet.",
})

register({
	key = "tow_class", type = "text", default = "glide_towtruck", maxlen = 64,
	label = "Modèle de la dépanneuse",
	help = "Classe Glide reconnue comme dépanneuse quand elle sort d'une concession de service. glide_towtruck (International S1900) a sa flèche animée ; une autre classe reçoit un bras fixe sous son pare-chocs arrière.",
})

register({
	key = "tow_cable", type = "number", default = 450,
	min = 150, max = 1000, decimals = 0, suffix = " u",
	label = "Longueur du câble",
	help = "Jusqu'où le dépanneur emporte le crochet depuis le bras. Au-delà, il revient sur la dépanneuse.",
})








register({
	key = "calls_cooldown", type = "number", default = 60,
	min = 10, max = 900, decimals = 0, suffix = " s",
	label = "Appels de dépannage : délai entre deux appels",
	help = "Temps qu'un joueur attend avant de rappeler un mécanicien.",
})

register({
	key = "calls_life", type = "number", default = 600,
	min = 60, max = 3600, decimals = 0, suffix = " s",
	label = "Appels de dépannage : durée de vie",
	help = "Un appel sans nouvelle depuis ce temps (depuis l'appel, puis depuis sa prise en charge) expire.",
})

register({
	key = "compressor_range", type = "number", default = 600,
	min = 150, max = 2000, decimals = 0, suffix = " u",
	label = "Portée du compresseur",
	help = "Distance jusqu'où un compresseur allumé alimente le pistolet à peinture et les outils pneumatiques "
		.. "(600 u, une dizaine de mètres de tuyau).",
})












function T.RegisterUnlockSettings(cats)
	register({
		key = "unlock_admin", type = "action",
		label = "Débloquer / retirer une catégorie à un joueur",
		help = "Chrome, caméléon, motifs premium, fumée multicolore : choisissez un joueur connecté, "
			.. "puis la catégorie à lui débloquer (offerte, sans Gold) ou à lui retirer. "
			.. "Ce qui est déjà posé sur ses voitures n'est jamais retiré.",
		button = "Choisir un joueur", icon = "users", variant = "secondary",
		onClick = CLIENT and function() if T.UnlockAdminOpen then T.UnlockAdminOpen() end end or nil,
	})

	 
	 
	 
	local depart = {}

	for _, cat in ipairs(cats) do
		depart[#depart + 1] = { key = cat.id, gold = cat.kind == "pack" and 0 or cat.gold }
	end

	register({
		key = "finitions_gold", type = "rows", default = depart, depart = true, maxrows = 32, maxkey = 32,
		label = "Boutique : prix des finitions premium",
		help = ("Prix en Gold de chaque catégorie, payé une fois pour toutes. La pose est ensuite offerte : seule "
			.. "la main-d'œuvre du mécanicien se paie. Pour un pack, 0 : automatique, %d %% de la somme des groupes "
			.. "de motifs (un joueur qui a déjà des groupes paie la même part de ce qui lui manque)."):format(
				math.floor((T.UnlockPackRatio or 0) * 100 + 0.5)),
		options = CLIENT and function()
			local out = {}
			for _, cat in ipairs(cats) do out[#out + 1] = { value = cat.id, label = cat.name } end
			return out
		end or nil,
		columns = {
			{ key = "gold", label = "Prix (G)", type = "number", min = 0, max = 100, decimals = 2, default = 1 },
		},
		migrer = function(ancien)
			local out, vu = {}, false
			for _, cat in ipairs(cats) do
				local g = ancien("unlock_gold_" .. cat.id)
				if g ~= nil then vu = true end
				out[#out + 1] = { key = cat.id, gold = tonumber(g) or (cat.kind == "pack" and 0 or cat.gold) }
			end
			return vu and out or nil
		end,
	})

	 
	 
end











function T.RegisterGarageSettings(items)
	register({
		key = "garage_remove_aimed", type = "action",
		label = "Ranger l'objet de garage visé",
		help = "Visez un pont élévateur ou un compresseur posé (moins de 600 unités) : il disparaît "
			.. "et revient dans l'inventaire de son propriétaire, sans perte. Un pont qui porte une voiture "
			.. "la repose d'abord au sol.",
		button = "Ranger", icon = "trash", variant = "danger",
		onClick = CLIENT and function() if T.GarageAdminAimed then T.GarageAdminAimed() end end or nil,
	})

	register({
		key = "garage_remove_player", type = "action",
		label = "Ranger tous les objets de garage d'un joueur",
		help = "La liste des joueurs qui ont des objets posés s'ouvre : choisissez-en un, tous ses objets "
			.. "reviennent dans son inventaire, sans perte.",
		button = "Choisir un joueur", icon = "users", variant = "danger",
		onClick = CLIENT and function() if T.GarageAdminPlayers then T.GarageAdminPlayers() end end or nil,
	})

	register({
		key = "garage_resale", type = "number", default = 50,
		min = 0, max = 100, decimals = 0, suffix = " %",
		label = "Garage : taux de revente",
		help = "Ce que rend un objet ou une fourniture revendu depuis la tablette, en part de son prix actuel. "
			.. "Ranger un objet, lui, est toujours gratuit et sans perte.",
	})

	register({
		key = "garage_compressor_required", type = "bool", default = true,
		label = "Le pistolet à peinture exige un compresseur",
		help = "Le pistolet ne peint qu'avec de l'air : une cabine de peinture en marche (son compresseur intégré), "
			.. "le mécanicien dedans ou tout autour. Décoché : il peint partout (carte sans garage, dépannage).",
	})

	register({
		key = "garage_pneumatic", type = "number", default = 1.5,
		min = 1, max = 4, decimals = 2, suffix = " ×",
		label = "Bonus pneumatique",
		help = "Avec de l'air (dans ou autour d'une cabine de peinture en marche) : chaque coup de cliquet, "
			.. "et chaque coup de clé sur un pneu, avance le travail d'autant de fois plus.",
	})

	register({
		key = "garage_zone_check", type = "bool", default = true,
		label = "Poser seulement au garage ou dans une propriété",
		help = "Un objet de garage se pose près de l'atelier (PNJ) ou d'une sortie de dépanneuse, "
			.. "ou près des portes dont le mécanicien a les clés (propriété achetée, portes du métier). "
			.. "Décoché : partout.",
	})

	register({
		key = "garage_zone_radius", type = "number", default = 1200,
		min = 100, max = 10000, decimals = 0, suffix = " u",
		label = "Garage : rayon autour de l'atelier",
		help = "Autour de chaque PNJ de l'atelier et de chaque sortie de dépanneuse.",
	})

	register({
		key = "garage_zone_pad", type = "number", default = 700,
		min = 100, max = 5000, decimals = 0, suffix = " u",
		label = "Garage : marge autour des portes",
		help = "La zone d'une propriété : la boîte de ses portes (et de ses autres portes à clé), "
			.. "élargie d'autant à l'horizontale.",
	})

	 
	 
	 
	 
	 
	local depart = {}

	for _, item in ipairs(items) do
		depart[#depart + 1] = { key = item.id, prix = item.price, limite = item.max or 0 }
	end

	register({
		key = "garage_articles", type = "rows", default = depart, depart = true, maxrows = 64, maxkey = 32,
		label = "Garage : prix et limites des articles",
		help = "Prix d'achat au Magasin de la tablette (un objet) ou d'une unité (une fourniture). Limite : par "
			.. "mécanicien, posés et rangés compris pour un objet, unités en stock pour une fourniture ; 0 : "
			.. "l'article ne s'achète plus. Baisser une limite ne retire rien. Les fournitures rangées sur un "
			.. "meuble suivent la place des meubles, pas cette limite.",
		options = CLIENT and function()
			local out = {}
			for _, item in ipairs(items) do out[#out + 1] = { value = item.id, label = item.name } end
			return out
		end or nil,
		columns = {
			{ key = "prix", label = "Prix ($)", type = "number", min = 0, max = 1000000, decimals = 0, default = 0 },
			{ key = "limite", label = "Limite", type = "number", min = 0, max = 100, decimals = 0, default = 1 },
		},
		migrer = function(ancien)
			local out, vu = {}, false
			for _, item in ipairs(items) do
				local p, m = ancien("garage_price_" .. item.id), ancien("garage_max_" .. item.id)
				if p ~= nil or m ~= nil then vu = true end
				out[#out + 1] = { key = item.id, prix = tonumber(p) or item.price, limite = tonumber(m) or item.max or 0 }
			end
			return vu and out or nil
		end,
	})
end

 
 
 

local function setting(key, fallback)
	local value = MRP.Settings.Get("mrp_tuning", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(math.floor(value), min, max)
end

 
 
 
 
function T.RowValue(list, id, col)
	local rows = MRP.Settings.Get("mrp_tuning", list)
	if not istable(rows) then return nil end

	for _, row in ipairs(rows) do
		if row.key == id then
			local v = tonumber(row[col])
			if v and v == v then return v end
			return nil
		end
	end

	return nil
end

function T.CloseWhenMechanic() return setting("mechanic_close", false) == true end
function T.NPCLabour()         return num("npc_labour", 400, 0, 20000) end
function T.LabourMax()         return num("labour_max", 5000, 0, 100000) end
function T.LiftRequired()      return setting("mechanic_lift", true) == true end
function T.AtelierRadius()     return num("atelier_radius", 600, 100, 3000) end
function T.MarginMax()         return 0 end    
function T.TowEnabled()        return setting("tow_enabled", true) == true end
function T.TowCable()          return num("tow_cable", 450, 150, 1000) end

function T.TowClass()
	local class = setting("tow_class", "glide_towtruck")

	if not isstring(class) or string.Trim(class) == "" then return "glide_towtruck" end

	return string.Trim(class)
end

 
 
 
function T.CarValue(class)
	local car = T.VehiclePrice and T.VehiclePrice(class) or 0
	if car <= 0 then return 0 end

	return math.min(car, num("car_max", 1500000, 1000, 100000000))
end

 
 
 
 
function T.CarFactor(class)
	local car = T.CarValue(class)
	if car <= 0 then return 1 end

	return math.max(1, car / num("car_ref", 150000, 1000, 100000000))
end

 
 
function T.CarFactorMax()
	return math.max(1, num("car_max", 1500000, 1000, 100000000) / num("car_ref", 150000, 1000, 100000000))
end

 
 
local REPAIR_DEFAULTS = { body = 120, engine = 200, tyres = 250 }

function T.RepairPrice(kind, class)
	local def = REPAIR_DEFAULTS[kind] or 0
	local price = num("repair_" .. kind, def, 0, 100000)

	if kind == "tyres" or not class then return price end

	return math.floor(price * T.CarFactor(class) + 0.5)
end

 
 
 
function T.NPCRepairFactor()
	local v = tonumber(setting("npc_repair_factor", 1.5))

	if not v or v ~= v then return 1.5 end

	return math.Clamp(v, 1.05, 10)
end

 
function T.KitFactor()
	local v = tonumber(setting("kit_factor", 2))

	if not v or v ~= v then return 2 end

	return math.Clamp(v, 1.2, 5)
end

function T.KitMoveMax()      return num("kit_move", 40, 10, 200) end
function T.KitNPCAlways()    return setting("kit_npc_always", false) == true end
function T.KitF4()           return setting("kit_f4", true) == true end
function T.KitF4Price()      return num("kit_f4_price", 9000, 0, 200000) end
function T.KitResaleMin()    return num("kit_resale_min", 80, 50, 100) / 100 end
function T.KitMechShare()    return num("kit_mech_share", 35, 0, 100) / 100 end
function T.KitMechFree()     return setting("kit_mech", true) == true end
function T.WorkLockOn()      return setting("work_lock", true) == true end

 
function T.KitTime(id)
	if id == "sparewheel" then return num("wheel_time", 15, 5, 120) end

	return num("kit_time", 25, 5, 120)
end

 
 
 
local function jobList(key, default)
	local raw = setting(key, default)

	if not isstring(raw) then return {} end

	local out = {}

	for _, part in ipairs(string.Explode(",", raw)) do
		local name = string.lower(string.Trim(part))

		if name ~= "" then out[#out + 1] = name end
	end

	return out
end

local function hasJob(ply, jobs)
	if not IsValid(ply) or not ply:IsPlayer() or #jobs == 0 then return false end

	local teamName = string.lower(team.GetName(ply:Team() or 0) or "")
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local command = job and isstring(job.command) and string.lower(job.command) or ""

	for _, name in ipairs(jobs) do
		if name == teamName or (command ~= "" and name == command) then return true end
	end

	return false
end

 
function T.MechanicJobs() return jobList("mechanic_jobs", "mecano") end

 
function T.TowJobs() return jobList("tow_jobs", "depanneur") end

 
function T.IsMechanic(ply) return hasJob(ply, T.MechanicJobs()) end

 
function T.IsTower(ply) return hasJob(ply, T.TowJobs()) end

 
 
 
function T.MechanicInTown()
	for _, ply in ipairs(player.GetAll()) do
		if T.IsMechanic(ply) then return true end
	end

	return false
end

 
function T.Mechanics()
	local out = {}

	for _, ply in ipairs(player.GetAll()) do
		if T.IsMechanic(ply) and ply:Alive()
			and not (ply.isArrested and ply:isArrested()) then
			out[#out + 1] = ply
		end
	end

	return out
end

 
function T.PhotoEnabled()
	return not MRP.Settings or MRP.Settings.Get("mrp_tuning", "photo_enabled") ~= false
end

function T.PhotoCooldown()
	local v = MRP.Settings and tonumber(MRP.Settings.Get("mrp_tuning", "photo_cooldown"))

	return math.Clamp(v or 120, 10, 3600)
end

function T.PhotoPerDay()
	local v = MRP.Settings and tonumber(MRP.Settings.Get("mrp_tuning", "photo_per_day"))

	return math.Clamp(math.floor(v or 5), 1, 50)
end

