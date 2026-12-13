-- oink.industries
-- lua source: addons/mrp_classement/lua/mrp_classement/sh_config.lua







local C = MRP_Classement

C.Class = "mrp_classement_ecran"
 
 
 
 
C.Model = "models/hunter/plates/plate4x8.mdl"
C.Pitch = 90

 
C.Places = 10







C.Periodes = {
	{ id = "toujours", label = "Depuis toujours" },
	{ id = "mois",     label = "Ce mois-ci" },
	{ id = "semaine",  label = "Cette semaine" },
	{ id = "saison",   label = "Cette saison" },
}

C.Net = {
	Donnees = "mrp_classement.Donnees",    
	Masquer = "mrp_classement.Masquer",    
	Etat    = "mrp_classement.Etat",       
	Demander = "mrp_classement.Demander",  
}

 
 
 
 
 
 
 

