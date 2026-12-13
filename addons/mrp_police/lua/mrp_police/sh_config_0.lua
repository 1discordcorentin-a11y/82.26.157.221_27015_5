-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_config.lua








local P = MRP_Police

 
 
P.Action = {
	Identify = 1,
	Unmask   = 2,
	Uncuff   = 3,
	Escort   = 4,
	Fine     = 5,    
	Frisk    = 6,    
	Seize    = 7,    
	FineFree = 8,    
}

 
P.OpPlainte = { Prendre = 1, Classer = 2, Avis = 3 }

P.PlainteMax = 300    

 
 
P.Setup = {
	ETAT = 1, POSER = 2, RETIRER = 3, PORTE = 4,
	POSTE = 1, CELLULE = 2, ACCUEIL = 3,
}

P.Config = {
	 
	CuffTool   = "weapon_mrp_cuffs",
	CuffedHold = "mrp_police_menotte",

	 
	 
	Carnet     = "mrp_police_carnet",

	 
	 
	Baton = "mrp_police_matraque",

	 
	 
	 
	 
	 
	ViewModel     = "models/sterling/c_enhanced_handcuffs.mdl",
	WorldModel    = "models/sterling/w_enhanced_handcuffs.mdl",
	ViewFallback  = "models/weapons/c_arms.mdl",
	ViewModelFOV  = 85,

	 
	 
	 
	 
	 
	WristModel    = "models/sterling/enhanced_handcuffs.mdl",

	 
	 
	 
	 
	Pose = {
		["ValveBiped.Bip01_R_UpperArm"] = Angle(-40, 18, -9),
		["ValveBiped.Bip01_L_Hand"]     = Angle(0, 0, 119),
		["ValveBiped.Bip01_L_Forearm"]  = Angle(18, 32, 64),
		["ValveBiped.Bip01_L_UpperArm"] = Angle(27, 26, -6),
		["ValveBiped.Bip01_R_Forearm"]  = Angle(0, 53, 3),
		["ValveBiped.Bip01_R_Hand"]     = Angle(45, 34, -15),
		["ValveBiped.Bip01_L_Finger01"] = Angle(0, 50, 0),
		["ValveBiped.Bip01_R_Finger0"]  = Angle(10, 2, 0),
		["ValveBiped.Bip01_R_Finger1"]  = Angle(-10, 0, 0),
		["ValveBiped.Bip01_R_Finger11"] = Angle(0, -40, 0),
		["ValveBiped.Bip01_R_Finger12"] = Angle(0, -30, 0),
	},

	 
	 
	PosteClass = "mrp_police_pc",
	PosteModel = "models/unconid/pc_models/monitors/lcd_acer_16x9.mdl",
	 
	 
	 
	Ecran = {
		origin = Vector(1.6224, -14.138, 20.7215),
		right  = Vector(0, 1, 0),
		down   = Vector(0, 0, -1),
		width  = 28.276,
		height = 15.901,
	},
	PosteRange = 150,

	 
	CuffsForward = 1.2,

	 
	 
	 
	CuffsSpacing = 7.7,

	 
	 
	Sounds = {
		Start   = "modernlyrp/police/cuff_start_01.ogg",
		Lock    = "modernlyrp/police/cuff_lock_01.ogg",
		Unlock  = "modernlyrp/police/cuff_unlock_01.ogg",
		Fail    = "npc/vort/claw_swing1.wav",
		Door    = "modernlyrp/police/cell_door_01.ogg",
	},

	 
	MaxReason = 120,
	MaxLogNick = 64,
}

