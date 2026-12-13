-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/sh_config.lua











MRP_Lean = MRP_Lean or {}
MRP_Lean.Config = MRP_Lean.Config or {}

local C = MRP_Lean.Config





C.Duration = 0.22







C.MinInterval = 0.1




























C.Bones = {
	{ "ValveBiped.Bip01_Pelvis",  20 },
	{ "ValveBiped.Bip01_L_Thigh", -20 },
	{ "ValveBiped.Bip01_R_Thigh", -20 },
	{ "ValveBiped.Bip01_Spine",    6 },
	{ "ValveBiped.Bip01_Spine1",   6 },
	{ "ValveBiped.Bip01_Spine2",   6 },
	{ "ValveBiped.Bip01_Neck1",   10 },
}

 
 
C.CameraRoll = 7

 
 
 
C.CameraRollADS = 0.5






C.Hull = 5







C.InLeft  = IN_GRENADE1
C.InRight = IN_GRENADE2









C.DefaultLeft  = 0
C.DefaultRight = 0

 
C.Forbidden = { [MOUSE_LEFT] = true, [MOUSE_RIGHT] = true }

