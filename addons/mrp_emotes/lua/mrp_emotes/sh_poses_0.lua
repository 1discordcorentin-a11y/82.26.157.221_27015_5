-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/sh_poses.lua





























































MRP_Emotes = MRP_Emotes or {}






MRP_Emotes.Poses = MRP_Emotes.Poses or {}

local B = "ValveBiped.Bip01_"























local function sixSeven(rightY, leftY)
	return {
		[B .. "R_UpperArm"] = {   0,    -15,   0 },
		[B .. "L_UpperArm"] = {   0,    -15,   0 },
		[B .. "R_Forearm"]  = {  22, rightY,   0 },
		[B .. "L_Forearm"]  = { -22,  leftY,   0 },
		[B .. "R_Hand"]     = {   0,      0,  90 },
		[B .. "L_Hand"]     = {   0,      0, -90 },
	}
end

local SIX_SEVEN = {
	id = "sixseven", name = "Six-seven", cat = "Attitude",
	kind = "hold", exit = 0.3,
	loop = 0.25,
	 
	 
	gold = 200000,
	frames = {
		{ t = 0 },
		{ t = 0.25, bones = sixSeven( -80,  -80) },
		{ t = 0.40, bones = sixSeven(-100,  -60) },
		{ t = 0.70, bones = sixSeven( -60, -100) },
		{ t = 0.85, bones = sixSeven( -80,  -80) },
	},
}

local list = {

	 

	{
		id = "middlefinger", name = "Doigt d'honneur", cat = "Attitude",
		kind = "hold", enter = 0.26, exit = 0.26,
		bones = {
			[B .. "R_UpperArm"] = {  15, -55,  0 },
			[B .. "R_Forearm"]  = {   0, -55,  0 },
			[B .. "R_Hand"]     = {  20,  20, 90 },

			 
			[B .. "R_Finger1"]  = {  20, -40,  0 },
			[B .. "R_Finger11"] = {   0, -70,  0 },
			[B .. "R_Finger12"] = {   0, -70,  0 },
			[B .. "R_Finger3"]  = {   0, -30,  0 },
			[B .. "R_Finger31"] = {   0, -70,  0 },
			[B .. "R_Finger32"] = {   0, -70,  0 },
			[B .. "R_Finger4"]  = { -10, -40,  0 },
			[B .. "R_Finger41"] = {   0, -70,  0 },
			[B .. "R_Finger42"] = {   0, -70,  0 },
		},
	},

	






	{
		id = "facepunch", name = "Coup de poing", cat = "Attitude",
		kind = "once", enter = 0.1, hold = 0.22, exit = 0.28,
		icon = "fist",
		bones = {
			[B .. "R_UpperArm"] = {  20,  -70, -35 },
			[B .. "R_Forearm"]  = {   0, -110,   0 },
			[B .. "R_Hand"]     = {  20,   20,  90 },
			[B .. "Head1"]      = {   0,  -40,   0 },

			 
			 
			[B .. "R_Finger1"]  = {  20, -40,   0 },
			[B .. "R_Finger11"] = {   0, -70,   0 },
			[B .. "R_Finger12"] = {   0, -70,   0 },
			[B .. "R_Finger2"]  = {   8, -40, -25 },
			[B .. "R_Finger21"] = {  20, -90,   0 },
			[B .. "R_Finger22"] = {  20, -90,   0 },
			[B .. "R_Finger3"]  = {   0, -30,   0 },
			[B .. "R_Finger31"] = {   0, -70,   0 },
			[B .. "R_Finger32"] = {   0, -70,   0 },
			[B .. "R_Finger4"]  = { -10, -40,   0 },
			[B .. "R_Finger41"] = {   0, -70,   0 },
			[B .. "R_Finger42"] = {   0, -70,   0 },
		},
	},

	 
	SIX_SEVEN,

	 

	{
		id = "salute", name = "Salut militaire", cat = "Signaux",
		kind = "hold", enter = 0.18, exit = 0.45,
		






		bones = {
			[B .. "R_UpperArm"] = { 80,  -95, -77.5 },
			[B .. "R_Forearm"]  = { 35, -125,    -5 },
		},
	},

	




	{
		id = "surrender", name = "Mains en l'air", cat = "Signaux",
		kind = "hold", enter = 0.34, exit = 0.34,
		noattack = true,
		bones = {
			[B .. "L_UpperArm"] = { -70, -180,  70 },
			[B .. "R_UpperArm"] = {  70, -180, -70 },
			[B .. "L_Forearm"]  = {  25,  -65,  25 },
			[B .. "R_Forearm"]  = { -25,  -65, -25 },
		},
	},

}









table.Empty(MRP_Emotes.Poses)

for i, pose in ipairs(list) do
	MRP_Emotes.Poses[i] = pose
end

 
 
 
if MRP_Emotes.AppendDances then MRP_Emotes.AppendDances() end

