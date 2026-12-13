-- oink.industries
-- lua source: addons/mrp_tuto/lua/mrp_tuto/sh_config.lua



















MRP_Tuto = MRP_Tuto or {}

 
MRP_Tuto.SyncKey = "mrp_tuto.config"

MRP_Tuto.Config = {
	 
	 
	 
	OpenDelay = 4,

	 
	 
	 
	ReplayOnUpdate = true,

	 
	ChatCommands  = { "tuto", "tutoriel" },
	EditCommands  = { "tutoedit" },
	GuideCommands = { "guide" },    

	 
	EditPrivilege = "mrp_tuto_edit",

	 
	 
	MaxSteps   = 12,
	MaxTitle   = 90,
	MaxBody    = 1400,
	MaxCaption = 40,
	MaxURL     = 400,

	 
	 
	 
	ImageDomains = {},
}

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Tuto.Topics = MRP_Tuto.Topics or {}

for key in pairs(MRP_Tuto.Topics) do MRP_Tuto.Topics[key] = nil end

MRP_Tuto.Topics.weed = {
	name = "Culture de cannabis",
	aliases = { "cannabis", "culture", "growop" },
	jobs = { "citoyen" },
}

MRP_Tuto.Topics.meth = {
	name = "Laboratoire de meth",
	aliases = { "methlab", "labo", "laboratoire" },
	jobs = { "citoyen" },
}

 
function MRP_Tuto.TopicKey(word)
	if not isstring(word) then return nil end

	if MRP_Tuto.Topics[word] then return word end

	for key, topic in pairs(MRP_Tuto.Topics) do
		for _, alias in ipairs(topic.aliases or {}) do
			if alias == word then return key end
		end
	end

	return nil
end

 
 
 
function MRP_Tuto.KeyAllowsJob(key, job)
	if key == job then return true end

	local topic = MRP_Tuto.Topics[key]

	if not topic or not job then return false end
	if not topic.jobs then return true end

	for _, allowed in ipairs(topic.jobs) do
		if allowed == job then return true end
	end

	return false
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Tuto.Defaults = {
	citoyen = {
		title = "Citoyen",
		subtitle = "Vos premiers pas à Modernly",
		steps = {
			{
				caption = "Bienvenue",
				title = "Vous êtes citoyen",
				image = "https://modernlyrp.fr/devlog/img/tuto/citoyen_role.png",
				icon = "home",
				text = "Le citoyen est le point de départ de tout le monde. " ..
					"Vous pouvez acheter un logement, vous habiller, rouler, et " ..
					"changer de métier quand vous le voulez.\n\n" ..
					"Le citoyen n'a pas de salaire : pour gagner votre vie, " ..
					"prenez un métier.\n\n" ..
					"Prenez le temps de faire le tour de la ville avant de " ..
					"choisir une voie.",
			},
			{
				caption = "Se loger",
				title = "Acheter un logement",
				image = "https://modernlyrp.fr/devlog/img/tuto/citoyen_porte_photo.png",
				icon = "lock",
				text = "Un logement s'achète entier, au panneau posé sur sa " ..
					"façade : approchez-vous et appuyez sur {touche:+use} pour voir son prix " ..
					"et l'acheter. Vous recevez les clés de toutes ses portes.\n\n" ..
					"L'appli Propriétés du téléphone liste les biens à vendre et " ..
					"vous y guide. Le bien est à vous le temps de votre session : " ..
					"revendu au panneau, il rend la moitié de son prix ; laissé " ..
					"en partant, il ne rend rien.",
			},
			{
				caption = "Gagner sa vie",
				title = "Un métier au menu {touche:gm_showspare2}",
				image = "https://modernlyrp.fr/devlog/img/tuto/citoyen_f4.png",
				icon = "money",
				text = "Pour gagner votre vie, il faut un métier : ouvrez le " ..
					"menu {touche:gm_showspare2}, onglet Métiers, et prenez celui qui vous tente.\n\n" ..
					"Le reste s'achète en ville, auprès des commerçants : " ..
					"vêtements, voitures, armes.",
			},
			{
				caption = "Rester en vie",
				title = "Ce qui est interdit",
				image = "https://modernlyrp.fr/devlog/img/tuto/citoyen_regles.png",
				icon = "shield",
				text = "Pas de RDM : on ne tue pas sans raison collée à la " ..
					"situation. Pas de FailRP : votre personnage a une vie, " ..
					"des peurs et des limites.\n\n" ..
					"En cas de problème, appelez un membre du staff plutôt " ..
					"que de vous faire justice.",
			},
			{
				caption = "À côté",
				title = "Cultiver, cuisiner en douce",
				image = "https://modernlyrp.fr/devlog/img/tuto/citoyen_activites.png",
				icon = "target",
				text = "En citoyen, deux activités illégales vous sont ouvertes " ..
					"sans changer de métier : la culture de cannabis et le " ..
					"laboratoire de meth.\n\n" ..
					"Chacune a sa fiche, avec un parcours guidé : tapez /tuto " ..
					"weed ou /tuto meth.",
			},
		},
		guides = {
			{
				id = "premiers_pas",
				title = "Premiers pas",
				desc = "Le tour des endroits utiles de la ville, en cinq étapes.",
				icon = "home",
				steps = {
					{
						title = "Ouvrez le menu {touche:gm_showspare2}",
						text = "Métiers, boutique et actions rapides : tout part de là.",
						verb = "tuto.ui",
						target = { kind = "f4", value = "" },
					},
					{
						title = "Passez à la mairie",
						text = "Le guichet de la mairie s'occupe de vos papiers et de vos démarches.",
						verb = "tuto.use",
						target = { kind = "vendor", value = "mairie_guichet" },
					},
					{
						title = "Trouvez votre style",
						text = "La boutique de vêtements change votre tenue quand vous le voulez.",
						verb = "tuto.near",
						target = { kind = "vendor", value = "clothes" },
						radius = 5,
					},
					{
						title = "Jetez un œil aux voitures",
						text = "La concession automobile vend les véhicules de la ville.",
						verb = "tuto.near",
						target = { kind = "vendor", value = "concession" },
						radius = 6,
					},
					{
						title = "Choisissez un métier",
						text = "Menu {touche:gm_showspare2}, onglet Métiers : prenez celui qui vous tente.",
						verb = "job.take",
						target = { kind = "f4", value = "" },
					},
				},
			},
		},
	},

	police = {
		title = "Police",
		subtitle = "Faire respecter la loi sans l'inventer",
		steps = {
			{
				caption = "Votre rôle",
				title = "Vous êtes agent",
				image = "https://modernlyrp.fr/devlog/img/tuto/police_role_photo.png",
				icon = "shield",
				text = "Vous protégez la ville et appliquez les lois du maire. " ..
					"Vous n'êtes pas au dessus d'elles : un agent qui abuse " ..
					"est sanctionné comme n'importe qui.",
			},
			{
				caption = "Sur le terrain",
				title = "Fouiller, arrêter, verbaliser",
				image = "https://modernlyrp.fr/devlog/img/tuto/police_terrain_photo.png",
				icon = "license",
				text = "Une fouille se demande avant de se faire. Une " ..
					"arrestation suppose un motif que vous pouvez énoncer. " ..
					"Annoncez toujours ce que vous faites avant de le faire.",
			},
			{
				caption = "Le mandat",
				title = "Entrer chez quelqu'un",
				icon = "lock",
				text = "Une porte fermée ne s'ouvre qu'avec un mandat, pour un " ..
					"motif réel : menu {touche:gm_showspare2}, « Mandat de perquisition ». Le maire " ..
					"doit l'accepter s'il est en ville, et le mandat vaut trois " ..
					"minutes.\n\n" ..
					"Sans mandat, pas d'entrée : c'est la règle qui sépare la " ..
					"police du gang.",
			},
		},
		guides = {
			{
				id = "prise_de_poste",
				title = "Prise de poste",
				desc = "De l'armurerie à la patrouille : ce que fait un agent en arrivant.",
				icon = "shield",
				steps = {
					{
						title = "Prenez votre service",
						text = "À l'armurerie du commissariat : tenue, équipement, et vous voilà en service.",
						verb = "duty.start",
						target = { kind = "class", value = "mrp_armory" },
					},
					{
						title = "Récupérez un véhicule",
						text = "Le concessionnaire de service vous confie une voiture de patrouille.",
						verb = "tuto.use",
						target = { kind = "vendor", value = "concession_service" },
					},
					{
						title = "Le poste de police",
						text = "Plaintes, fichier et détenus : tout est sur cet écran.",
						verb = "tuto.use",
						target = { kind = "class", value = "mrp_police_pc" },
					},
					{
						title = "Les cellules",
						text = "C'est ici qu'un interpellé est écroué.",
						verb = "tuto.near",
						target = { kind = "vendor", value = "police_greffe" },
						radius = 6,
					},
					{
						title = "En patrouille",
						text = "Vous êtes prêt. L'appli Fichier du téléphone garde les plaintes sous la main.",
						verb = "tuto.manual",
					},
				},
			},
		},
	},

	medic = {
		title = "Ambulancier",
		subtitle = "Soigner d'abord",
		steps = {
			{
				caption = "Votre rôle",
				title = "Vous êtes ambulancier",
				image = "https://modernlyrp.fr/devlog/img/tuto/medic_role_photo.png",
				icon = "heart",
				text = "Vous soignez tout le monde, sans distinction de camp. " ..
					"Un blessé est un blessé, même s'il vient de braquer la " ..
					"banque.",
			},
			{
				caption = "Les gestes",
				title = "Une plaque pour tout",
				icon = "eye",
				text = "Regardez un blessé, une ambulance ou un lit d'hôpital : une plaque apparaît avec ce que vous pouvez faire. La molette choisit la ligne, {touche:+use} la lance, quelle que soit l'arme en main.\n\n" ..
					"Quand un blessé appelle les secours, un point GPS vous mène jusqu'à lui. Le bas de l'écran rappelle toujours les touches utiles.",
			},
			{
				caption = "Soigner",
				title = "Un geste par blessure",
				icon = "medkit",
				text = "Sur la plaque du blessé, « Soigner » lance le geste de sa prochaine blessure : compresser, poser un garrot, extraire une balle, recoudre ou poser une attelle.\n\n" ..
					"En haut du geste, une phrase dit quoi faire, et les touches sont en bas de l'écran. Raté ? Le geste reprend aussitôt, le blessé perd seulement quelques secondes.\n\n" ..
					"Chaque blessure soignée lui redonne du temps. Toutes soignées, il est stabilisé.",
			},
			{
				caption = "Réanimer",
				title = "Le défibrillateur",
				icon = "heart",
				text = "Ses blessures soignées, choisissez « Réanimer » sur sa plaque.\n\n" ..
					"Un curseur passe sur une barre : {touche:+use} quand il est dans le vert, à chaque choc. La ligne repart, le blessé se relève et vous règle la facture.\n\n" ..
					"La plupart des blessés se soignent et se réaniment ainsi, sur place.",
			},
			{
				caption = "L'hôpital",
				title = "Quand la rue est dangereuse",
				icon = "pin",
				text = "Des tirs autour de vous ? « Mettre sur un brancard », puis poussez-le contre l'arrière de l'ambulance : il monte tout seul, et son temps ne file plus à bord.\n\n" ..
					"Un point GPS vous mène à l'hôpital. Visez l'ambulance : « Sortir le blessé », poussez-le jusqu'à un lit, puis « Coucher le blessé ». Le lit le remet sur pied à pleine vie.",
			},
			{
				caption = "Se faire connaître",
				title = "Annoncer vos soins",
				icon = "message",
				text = "Annoncez votre présence dans le chat de ville et " ..
					"restez joignable. Beaucoup de joueurs ne pensent à " ..
					"l'ambulancier qu'une fois par terre.",
			},
		},
		guides = {
			{
				id = "premiere_garde",
				title = "Première garde",
				desc = "L'hôpital, l'ambulance, et votre premier patient.",
				icon = "medkit",
				steps = {
					{
						title = "Rejoignez l'hôpital",
						text = "Le service des soins, c'est votre base.",
						verb = "tuto.near",
						target = { kind = "vendor", value = "medic_soigneur" },
						radius = 8,
					},
					{
						title = "Sortez l'ambulance",
						text = "La concession de service vous confie le véhicule du métier.",
						verb = "tuto.use",
						target = { kind = "vendor", value = "concession_service" },
					},
					{
						title = "Réanimez un blessé",
						text = "Un joueur à terre attend souvent plus longtemps qu'il ne le dit.",
						verb = "medic.revive",
					},
				},
			},
		},
	},
}

 
 
 
 
 
 
 
 
 
 
 
 

 
function MRP_Tuto.Cut(text, maxChars)
	return MRP.Cut(text, maxChars)
end

 
 
 
function MRP_Tuto.Clean(text, maxChars)
	return MRP.Clean(text, maxChars)
end

 
 
 
function MRP_Tuto.ValidImage(url)
	 
	local allowed = MRP_Tuto.ImageDomains and MRP_Tuto.ImageDomains()
		or MRP_Tuto.Config.ImageDomains

	return MRP.ValidURL(url, MRP_Tuto.Config.MaxURL, allowed)
end

