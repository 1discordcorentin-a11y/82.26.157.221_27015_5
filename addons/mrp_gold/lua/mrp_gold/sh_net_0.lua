-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/sh_net.lua













































MRP_Gold = MRP_Gold or {}

MRP_Gold.Net = {
	Sync      = MRP.Net.Register("mrp_gold.Sync"),
	BankOpen  = MRP.Net.Register("mrp_gold.BankOpen"),
	BankClose = MRP.Net.Register("mrp_gold.BankClose"),
	Deposer   = MRP.Net.Register("mrp_gold.Deposer"),
	Retirer   = MRP.Net.Register("mrp_gold.Retirer"),

	Demande     = MRP.Net.Register("mrp_gold.Demande"),

	FouilleVu   = MRP.Net.Register("mrp_gold.FouilleVu"),
	FouillePrix = MRP.Net.Register("mrp_gold.FouillePrix"),

	Admin       = MRP.Net.Register("mrp_gold.Admin"),

	AchatsListe    = MRP.Net.Register("mrp_gold.AchatsListe"),
	MesAchats      = MRP.Net.Register("mrp_gold.MesAchats"),
	MesAchatsListe = MRP.Net.Register("mrp_gold.MesAchatsListe"),

	Manque   = MRP.Net.Register("mrp_gold.Manque"),
	Obtenir  = MRP.Net.Register("mrp_gold.Obtenir"),
	Reprise  = MRP.Net.Register("mrp_gold.Reprise"),
	Lien     = MRP.Net.Register("mrp_gold.Lien"),
}

 
 
 
 
MRP_Gold.NET_BITS = 32

 
 

