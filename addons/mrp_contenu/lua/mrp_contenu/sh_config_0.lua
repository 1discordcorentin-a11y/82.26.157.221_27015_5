-- oink.industries
-- lua source: addons/mrp_contenu/lua/mrp_contenu/sh_config.lua








local C = MRP_Contenu

C.ID = "mrp_contenu"













C.DefautConnexion = table.concat({
	"3819401437",  
	"3826312302",  
	"3826323923",  
	"3160065772",  
	"1246554779",  
	"2840031720",  
	"1598105059",  
	"1898519232",  
	"2832823698",  
	"2486834214",  
	"2532060111",  
	"804809965",   
	"1900873878",  
	"1910270104",  
	"3443196310",  
	"2125384232",  
	"2414556240",  
	"1595332211",  
	"2064194474",  
	"2350858257",  
	"2865739201",  
	"3152189815",  
	"2206993805",  
	"3814974754",  
	"3678577040",  
	"3673926486",  
	 
	 
	 
}, ", ")

C.DefautJeu = table.concat({
	"3826325516",  
	"3826328665",  
	"3826318228",  
	"3826320165",  
}, ", ")

MRP.Settings.Addon(C.ID, "Contenu", "Ce que chaque joueur télécharge : à la connexion, puis en jeu.", "box")

local function reg(def) MRP.Settings.Register(C.ID, def) end

reg({
	key = "enabled", type = "bool", default = true,
	label = "Envoyer le contenu aux joueurs",
	help = "Décoché, plus rien n'est demandé : seuls les joueurs abonnés à la collection ont nos modèles.",
})

reg({
	key = "ids_connexion", type = "text", default = C.DefautConnexion, maxlen = 2000,
	label = "À la connexion",
	help = "Identifiants Workshop, séparés par des virgules. Téléchargés avant l'entrée en jeu. Ce qu'on voit dans les premières secondes, et toutes les icônes et polices. Un ajout vaut pour les joueurs qui se connectent ensuite ; un retrait, après le prochain redémarrage.",
})

reg({
	key = "ids_jeu", type = "text", default = C.DefautJeu, maxlen = 2000,
	label = "En jeu, dans cet ordre",
	help = "Identifiants Workshop téléchargés une fois en jeu, un par un. Un modèle croisé trop tôt se répare seul quand son paquet arrive ; une icône ou une police, non.",
})

reg({
	key = "calme", type = "bool", default = true,
	label = "Monter au calme",
	help = "Un paquet prêt attend que le joueur ne soit ni en véhicule ni en train de tirer (2 min au plus), le montage pouvant figer le jeu un instant.",
})

reg({
	key = "collection", type = "text", default = "3816772514", maxlen = 20,
	label = "Collection pour les joueurs",
	help = "Proposée à un joueur dont un téléchargement a échoué.",
})

reg({
	key = "etat", type = "action",
	label = "Mon contenu",
	help = "Ce qui est monté chez toi, paquet par paquet. Le détail s'écrit aussi dans ta console.",
	button = "Vérifier", icon = "box", variant = "secondary",
	onClick = CLIENT and function()
		if C.Diagnostic then C.Diagnostic() end
	end or nil,
})

 
function C.Liste(key)
	local v = MRP.Settings.Get(C.ID, key)
	if not isstring(v) then return {} end

	local out, vu = {}, {}
	for id in string.gmatch(v, "%d+") do
		if #id >= 6 and #id <= 20 and not vu[id] then
			vu[id] = true
			out[#out + 1] = id
		end
	end

	return out
end

function C.Actif()
	return MRP.Settings.Get(C.ID, "enabled") ~= false
end

