-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/sh_config.lua









MRP_Bank = MRP_Bank or {}

 
MRP_Bank.Kind = {
	PERSONAL = "personal",   
	SAVINGS  = "savings",    
	JOINT    = "joint",      
	SYSTEM   = "system",     
}






MRP_Bank.Right = {
	DEPOSIT  = 1,    
	WITHDRAW = 2,    
	TRANSFER = 4,    
	MANAGE   = 8,    
}

MRP_Bank.RightList = {
	{ key = "DEPOSIT",  label = "Verser" },
	{ key = "WITHDRAW", label = "Retirer" },
	{ key = "TRANSFER", label = "Virer" },
	{ key = "MANAGE",   label = "Gérer" },
}

MRP_Bank.Limits = {
	 
	 
	MaxBalance = 1000000000000,
	MaxAmount  = 1000000000,      

	NameMin = 3, NameMax = 28,    
	MemoMax = 48,                 

	JointPerOwner = 3,            
	JointMembers  = 8,            

	PinLength = 4,
	PinTries  = 3,                
	PinLock   = 600,              

	HistoryPage = 10,             

	NumberDigits = 8,             
}





MRP_Bank.Reach = {
	Use     = 85,     
	Session = 110,    
	Hack    = 140,    
	Nearby  = 350,    
}

MRP_Bank.SessionIdle = 120    

 
 
 
MRP_Bank.QuickAmounts = { 100, 500, 1000, 2500, 5000, 10000 }

 
MRP_Bank.Class = {
	ATM      = "mrp_bank_atm",
	Terminal = "mrp_bank_terminal",
	Card     = "mrp_bank_atm_card",    
	HackTool = "mrp_bank_hacktool",
	Counter  = "mrp_bank_counter",     
	Cassette = "mrp_bank_cassette",    
	Depot    = "mrp_bank_depot",       
	FundBag  = "mrp_bank_fundbag",     
	ConvoyCard = "mrp_bank_convoy_card",  
}












MRP_Bank.MissionTypes = {
	{ key = "ravitaillement:banque", kind = "ravitaillement", point = "banque", from = "depot", to = "banque",
		title = "Ravitaillement de la banque" },
	{ key = "ravitaillement:casino", kind = "ravitaillement", point = "casino", from = "depot", to = "casino",
		title = "Ravitaillement du casino" },
	{ key = "ravitaillement:mairie", kind = "ravitaillement", point = "mairie", from = "depot", to = "mairie",
		title = "Ravitaillement de la mairie" },
	{ key = "collecte:casino", kind = "collecte", point = "casino", from = "casino", to = "banque",
		title = "Collecte au casino" },
	{ key = "collecte:mairie", kind = "collecte", point = "mairie", from = "mairie", to = "banque",
		title = "Collecte à la mairie" },
}

MRP_Bank.ConvoyCardModel = {
	view = "models/modernlyrp/convoyeur/carte_v.mdl",
	world = "models/modernlyrp/convoyeur/carte_w.mdl",
	brand = "BRINKS",    
}






MRP_Bank.DepotModel = "models/brinks/security/brinks_homme_01.mdl"
MRP_Bank.FundBagModel = "models/sports_bag/sports_bag.mdl"








MRP_Bank.CounterModel = "models/player/gman_high.mdl"
MRP_Bank.CounterLegacyModel = "models/props_interiors/furniture_desk01a.mdl"







MRP_Bank.CassetteModel = "models/modernlyrp/bank/cassette.mdl"
MRP_Bank.CassetteFallback = "models/props_c17/briefcase001a.mdl"
MRP_Bank.CassetteSkin = { Idle = 0, Alarm = 1, Inked = 2 }







MRP_Bank.TerminalModel = "models/payment_terminal/payment_terminal.mdl"
MRP_Bank.TerminalScreen = {
	origin = Vector(-1.89, -1.14, 1.113),
	right = Vector(0, 1, 0),
	down = Vector(1, 0, 0),
	width = 2.28,
	canvasW = 456, canvasH = 142,
}

 
MRP_Bank.CounterRange = 220

 
MRP_Bank.SystemAccounts = {
	fees = "Frais bancaires",    
	loans = "Prêts",             
}

