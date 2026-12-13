-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/sh_reglages.lua















 
 
 
MRP_METHLAB.ACTIONS = {
	ENREGISTRER = 4,   
	PUBLIC = 5,        
	TOUT_RETIRER = 6,  
}

if not (MRP and MRP.Settings and MRP.Settings.Register) then return end

local A = MRP_METHLAB.ACTIONS

local function envoyer(action)
	net.Start(MRP_METHLAB.NET_STAFF)
	net.WriteUInt(action, 4)
	net.SendToServer()
end

MRP.Settings.Addon("mrp_methlab", "Labo de meth",
	"Labo public de Zero's Methlab 2. La meth se vend au revendeur de GrowOP (onglet Culture).", "money")

local function reg(def) MRP.Settings.Register("mrp_methlab", def) end

reg({
	key = "public", type = "action",
	label = "Enregistrer le labo public",
	help = "Retient TOUTES les machines et tentes de la map comme labo " ..
		"public, y compris celles des joueurs. À faire sur une map vide de " ..
		"labos privés.",
	button = "Enregistrer le labo", icon = "home", variant = "secondary",
	onClick = CLIENT and function()
		MRP.Confirm("Labo public",
			"Toutes les machines et tentes présentes sur la map seront enregistrées comme labo public, " ..
			"celles des joueurs comprises. Continuer ?",
			function() envoyer(A.PUBLIC) end, { confirmLabel = "Enregistrer" })
	end or nil,
})

reg({
	key = "tout_retirer", type = "action",
	label = "Retirer les anciens acheteurs et points",
	help = "La meth se vend désormais au revendeur de GrowOP : supprime les acheteurs " ..
		"et points de livraison zmlab2 encore posés, et leur sauvegarde.",
	button = "Tout retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Retirer acheteurs et points",
			"Tous les acheteurs et points de livraison disparaissent, et la sauvegarde de la map est effacée.",
			function() envoyer(A.TOUT_RETIRER) end, { confirmLabel = "Tout retirer", variant = "danger" })
	end or nil,
})











MRP_METHLAB.FUMEE_DEFAUT = { densite = 35, distance = 1200, nuages = 4 }

if MRP.Settings.Section then
	MRP.Settings.Section("mrp_methlab", "fumee", "Fumée des machines",
		"La fumée des machines et de la pollution pèse sur les FPS des joueurs qui regardent un labo. "
		.. "Moins de fumée, c'est plus d'images par seconde.")
end

reg({
	key = "fumee_densite", type = "number", default = MRP_METHLAB.FUMEE_DEFAUT.densite,
	min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Densité de la fumée",
	help = "Fréquence à laquelle les machines relancent leur fumée (mélangeur, filtre, ventilation). "
		.. "100 : comme l'addon d'origine. Plus bas, la fumée s'éclaircit sans jamais s'interrompre. "
		.. "0 : plus de fumée du tout, pollution comprise.",
})

reg({
	key = "fumee_distance", type = "number", default = MRP_METHLAB.FUMEE_DEFAUT.distance,
	min = 200, max = 3000, decimals = 0, suffix = " u",
	label = "Distance de la fumée",
	help = "Au-delà, un joueur ne voit plus la fumée d'un labo. L'addon d'origine allait jusqu'à 2 000 pour la pollution.",
})

reg({
	key = "fumee_nuages", type = "number", default = MRP_METHLAB.FUMEE_DEFAUT.nuages,
	min = 1, max = 11, decimals = 0,
	label = "Nuages par zone polluée",
	help = "Nuages de gaz toxique dessinés autour d'un labo pollué, chaque seconde. "
		.. "11 : comme l'addon d'origine. La zone garde sa taille et ses dégâts.",
})

