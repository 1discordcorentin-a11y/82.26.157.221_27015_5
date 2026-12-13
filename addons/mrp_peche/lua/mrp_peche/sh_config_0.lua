-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/sh_config.lua









local P = MRP_Peche

P.Version = "0.1.0"
P.Tag = "@@S12@@"                          

P.JobCommand = "pecheur"
P.CanneClass = "mrp_peche_canne"
P.CrieeClass = "mrp_peche_criee"
P.Privilege = "mrp_peche_manage"
P.Metier = "peche"                          

 
 
 
 
 
 
 
P.Models = {
	 
	 
	canne     = { "models/modernlyrp/metiers/peche/canne_v2.mdl", "models/modernlyrp/metiers/peche/canne_complete.mdl", "models/modernlyrp/metiers/peche/canne.mdl" },
	bouchon   = { "models/modernlyrp/metiers/peche/bouchon.mdl" },
	glaciere  = { "models/modernlyrp/metiers/peche/glaciere.mdl" },
	criee     = { "models/mrp/character/corps/homme_v1.mdl", "models/mrp/character/corps/femme_v2.mdl" },
	poisson   = { "models/mark2580/gtav/decor/figfish.mdl" },
}

 
 
function P.CanneFusion(mdl)
	return isstring(mdl) and string.find(mdl, "modernlyrp/metiers/peche/canne", 1, true) ~= nil
end






P.NomsNiveaux = {
	canne = { "Classic - bambou", "Glass Master - fibre de verre", "Carbon Elite - carbone", "Rockford Pro Signature" },
	moulinet = { "Moulinet de base", "Moulinet alu - nylon vert", "Noir et or - tresse jaune", "Pro rouge et or - tresse corail" },
	appats = { "Maïs doux", "+ Vers de terre", "+ Cuillère tournante", "+ Leurre de traîne" },
}
P.Lignes = { Color(232, 236, 236), Color(70, 150, 92), Color(242, 214, 40), Color(237, 107, 82) }

 
P.S = {
	IDLE   = 0,    
	CHARGE = 1,    
	VOL    = 2,    
	ATTENTE = 3,   
	TOUCHE = 4,    
	DUEL   = 5,    
	PRISE  = 6,    
}

 
 
 
P.Eaux = {
	{ id = "lac", nom = "Lac" },
	{ id = "riviere", nom = "Rivière" },
	{ id = "mer", nom = "Mer" },
	{ id = "large", nom = "Large" },
	{ id = "libre", nom = "Eau libre" },
}

 
 
P.Richesses = {
	{ id = 1, nom = "Ordinaire" },
	{ id = 2, nom = "Bon coin" },
	{ id = 3, nom = "Coin d'exception" },
}









P.Appats = {
	{ id = "mais", nom = "Maïs doux", anime = 0.8 },      
	{ id = "vers", nom = "Vers de terre", anime = 1 },
	{ id = "cuillere", nom = "Cuillère tournante", anime = 1.6 },
	{ id = "traine", nom = "Leurre de traîne", anime = 1.6 },
}








P.Ameliorations = {
	{ id = "canne", nom = "Canne", desc = "Lance plus loin, là où mordent les gros.",
	  niveaux = { { prix = 6000, valeur = 1.25 }, { prix = 18000, valeur = 1.5 }, { prix = 45000, valeur = 1.8 } } },
	{ id = "moulinet", nom = "Moulinet", desc = "La ligne tient mieux, on remonte plus vite.",
	  niveaux = { { prix = 5000, valeur = 1.2 }, { prix = 15000, valeur = 1.45 }, { prix = 40000, valeur = 1.75 } } },
	{ id = "appats", nom = "Boîte d'appâts", desc = "Débloque un appât de plus (touche de rechargement pour changer).",
	  niveaux = { { prix = 3000, valeur = 1 }, { prix = 12000, valeur = 2 }, { prix = 35000, valeur = 3 } } },
}

P.AmeliorationById = {}
for _, a in ipairs(P.Ameliorations) do P.AmeliorationById[a.id] = a end

 
function P.Model(key)
	local list = P.Models[key]
	if not list then return "models/error.mdl" end

	for _, m in ipairs(list) do
		if util.IsValidModel(m) then return m end
	end

	return list[#list]
end

 
P.FX = {
	PLOUF = 1,      
	RATE = 2,       
	TOUCHE = 3,     
	FERRE = 4,      
	CASSE = 5,      
	FILE = 6,       
	PRISE = 7,      
	VENTE = 8,      
	APPAT = 9,      
	INFO = 10,      
	EFFROI = 11,    
}

