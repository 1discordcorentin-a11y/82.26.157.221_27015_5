-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/sh_config.lua








local M = MRP_Medic

M.Config = {
	Class = {
		Down     = "mrp_medic_down",       
		Bed      = "mrp_medic_lit",
		Stretcher = "mrp_medic_brancard",
		Bandages = "mrp_medic_bandages",   
	},

	 
	 
	 
	 
	 
	OldTools = { "med_kit" },

	 
	 
	Models = {
		Bandage   = "models/medicmod/bandage/bandage.mdl",
		Bed       = "models/medicmod/hospital_bed/hospital_bed.mdl",
		Stretcher = "models/medicmod/stretcher/stretcher.mdl",
	},

	Sounds = {
		Heal      = "items/smallmedkit1.wav",
		Bandage   = "items/medshot4.wav",
		Stable    = "items/suitchargeok1.wav",
		Charge    = "buttons/blip1.wav",
		Shock     = "ambient/energy/zap1.wav",
		Miss      = "weapons/stunstick/spark1.wav",
		Revive    = "player/pl_drown1.wav",
		Flatline  = "hl1/fvox/flatline.wav",
		Heartbeat = "player/heartbeat1.wav",
		Fall      = "vo/npc/male01/pain0%d.wav",    
		Beep      = "buttons/blip2.wav",
		Good      = "buttons/button14.wav",
		Ready     = "items/suitchargeok1.wav",
		Clear     = "vo/npc/male01/getdown02.wav",  
		Stitch    = "physics/flesh/flesh_impact_bullet3.wav",
		Bullet    = "physics/metal/metal_solid_impact_bullet1.wav",
		Splint    = "physics/wood/wood_plank_impact_hard4.wav",
		Tourniquet = "physics/cardboard/cardboard_box_impact_soft2.wav",
		Saved     = "garrysmod/save_load3.wav",
	},

	 
	 
	 
	 
	 
	 
	Defib = {
		Zone   = { 0.30, 0.25, 0.22, 0.20, 0.20 },
		Period = { 3.00, 2.70, 2.40, 2.20, 2.20 },
		Tolerance = 0.03,
	},

	 
	 
	 
	Surface = {
		["models/medicmod/stretcher/stretcher.mdl"] = 4,
	},
}










M.MissionGenreOrder = { "malaise", "accident", "noyade" }

M.MissionGenres = {
	malaise  = { label = "Malaise",  icon = "heart",   prime = 900,  poids = 50 },
	accident = { label = "Accident", icon = "warning", prime = 1200, poids = 50 },
	noyade   = { label = "Noyade",   icon = "info",    prime = 1400, poids = 0, eau = true },
}

 
M.Net = {
	Admin = "mrp_medic.Admin",    
	Act   = "mrp_medic.Act",      
	NPC   = "mrp_medic.NPC",      
}

 
M.NW = {
	 
	Down    = "MRPMed.Down",      
	Grave   = "MRPMed.Grave",     
	End     = "MRPMed.End",       
	Left    = "MRPMed.Left",      
	Pause   = "MRPMed.Pause",     
	Rag     = "MRPMed.Rag",       
	Carrier = "MRPMed.Carrier",   
	GiveUp  = "MRPMed.GiveUp",    
	Hold    = "MRPMed.Hold",      
	Called  = "MRPMed.Called",    
	Wake    = "MRPMed.Wake",      
	Since   = "MRPMed.Since",     

	 
	Patient = "MRPMed.Patient",

	 
	Drag    = "MRPMed.Drag",      
	GTarget = "MRPMed.GTarget",   
	GStart  = "MRPMed.GStart",
	GEnd    = "MRPMed.GEnd",
	GKind   = "MRPMed.GKind",
	DTarget = "MRPMed.DTarget",   
	DStart  = "MRPMed.DStart",
	DPeriod = "MRPMed.DPeriod",
	DZone   = "MRPMed.DZone",
	DWidth  = "MRPMed.DWidth",
	DHits   = "MRPMed.DHits",

	 
	 
	 
	Aboard  = "MRPMed.Aboard",    
	AboardP = "MRPMed.AboardP",   

	 
	Bandages = "MRPMed.Bandages",  
	Kit      = "MRPMed.Kit",       

	 
	 
	Wounds  = "MRPMed.Wounds",
	Fight   = "MRPMed.Fight",     
	FightT0 = "MRPMed.FightT0",   
	Gained  = "MRPMed.Gained",    

	 
	 
	MG       = "MRPMed.MG",
	MGTarget = "MRPMed.MGTarget",
	MGStart  = "MRPMed.MGStart",
	MGSeed   = "MRPMed.MGSeed",
	MGStep   = "MRPMed.MGStep",
	MGHits   = "MRPMed.MGHits",
	MGHold   = "MRPMed.MGHold",
	MGWound  = "MRPMed.MGWound",
	MGPhase  = "MRPMed.MGPhase",
	MGFail   = "MRPMed.MGFail",     
	MGFailWhy = "MRPMed.MGFailWhy",  
	MGCursor = "MRPMed.MGCursor",   

	 
	Victim  = "MRPMed.Victim",    
	VName   = "MRPMed.VName",
	VPlace   = "MRPMed.VPlace",     
}

