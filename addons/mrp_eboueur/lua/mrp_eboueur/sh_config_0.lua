-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/sh_config.lua







local E = MRP_Eboueur

E.ID = "mrp_eboueur"
E.Tag = "@@S13@@"

E.JobCommand = "eboueur"
E.Privilege = "mrp_eboueur_manage"

 
 
E.VendorType = "eboueur_chef"

E.Classes = {
	conteneur = "mrp_eboueur_conteneur",
	sac = "mrp_eboueur_sac",
	gants = "mrp_eboueur_gants",
}












E.Models = {
	sac       = "models/modernlyrp/metiers/eboueur/sac.mdl",
	conteneur = "models/themask/sbmp/env_objects/trash/sm_dumpster_01.mdl",
	chef      = "models/mrp/character/corps/homme_v1.mdl",
	chef_f    = "models/mrp/character/corps/femme_v2.mdl",
}

 
 
E.RetiredModels = {
	["models/modernlyrp/metiers/eboueur/conteneur.mdl"] = true,
}

function E.Model(kind)
	return E.Models[kind] or "models/error.mdl"
end

 
E.NW = {
	benne = "MRPEboueurBenne",           
	cap = "MRPEboueurCap",               
	camion = "MRPEboueurCamion",         
	equipe = "MRPEboueurEquipe",         
	stock = "MRPEboueurStock",           
	brille = "MRPEboueurBrille",         
	monCamion = "MRPEboueurMonCamion",   
	combo = "MRPEboueurCombo",           
	comboFin = "MRPEboueurComboFin",     
	porte = "MRPEboueurPorte",           
	porteBrille = "MRPEboueurPorteBrille",  
}

E.Net = {
	tournee = "mrp_eboueur.Tournee",    
	fx = "mrp_eboueur.Fx",              
	staff = "mrp_eboueur.Staff",        
}







E.Collection = {
	{ id = "dentier",   nom = "Dentier",                  rarete = 1, modele = "models/modernlyrp/metiers/eboueur/objets/dentier.mdl",  icone = "smiley",
	  desc = "Quelqu'un mâche avec les gencives depuis ce matin." },
	{ id = "cles",      nom = "Trousseau de clés",        rarete = 1, modele = "models/modernlyrp/metiers/eboueur/objets/cles.mdl",     icone = "key",
	  desc = "Onze clés, aucune étiquette." },
	{ id = "console",   nom = "Console de poche",         rarete = 2, modele = "models/modernlyrp/metiers/eboueur/objets/console.mdl",  icone = "keyboard",
	  desc = "Encore une partie sauvegardée au dernier niveau." },
	{ id = "alliance",  nom = "Alliance gravée",          rarete = 2, modele = "models/modernlyrp/metiers/eboueur/objets/alliance.mdl", icone = "heart",
	  desc = "« M. & J. - 1998 ». Jetée exprès, ou pas." },
	{ id = "montre",    nom = "Montre de gousset",        rarete = 3, modele = "models/modernlyrp/metiers/eboueur/objets/montre.mdl",   icone = "clock",
	  desc = "Elle marche encore. Elle avance de deux minutes." },
	{ id = "bague",     nom = "Bague de fiançailles",     rarete = 4, modele = "models/modernlyrp/metiers/eboueur/objets/bague.mdl",    icone = "gold",
	  desc = "Un vrai diamant, dans un sac de restes de dinde." },
}

E.CollectionById = {}
for i, o in ipairs(E.Collection) do
	o.ordre = i
	E.CollectionById[o.id] = o
end

E.RareteNoms = { "Commun", "Peu commun", "Rare", "Très rare" }

