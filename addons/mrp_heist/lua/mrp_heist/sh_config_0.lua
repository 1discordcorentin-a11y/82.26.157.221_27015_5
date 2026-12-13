-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/sh_config.lua











MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

 
 
 

H.PHASE_IDLE     = 0    
H.PHASE_SECURITY = 1    
H.PHASE_DRILL    = 2    
H.PHASE_LOOT     = 3    
H.PHASE_COOLDOWN = 4    

H.PhaseLabel = {
	[H.PHASE_IDLE]     = "Au repos",
	[H.PHASE_SECURITY] = "Salle de sécurité",
	[H.PHASE_DRILL]    = "Porte du coffre",
	[H.PHASE_LOOT]     = "Coffre ouvert",
	[H.PHASE_COOLDOWN] = "Remise en état",
}

 
function H.IsActivePhase(phase)
	return phase == H.PHASE_SECURITY or phase == H.PHASE_DRILL or phase == H.PHASE_LOOT
end

 
 
 








H.Kinds = {
	entry    = { label = "Digicode de la banque", wall = true, max = 2, access = true },
	breaker  = { label = "Disjoncteur",          wall = true,  max = 1 },
	terminal = { label = "Terminal de sécurité", wall = false, max = 1 },
	vault    = { label = "Porte du coffre",      wall = false, max = 1, class = "mrp_heist_door", yaw = 180 },
	rack     = { label = "Étagère du coffre",    wall = false, max = 3 },
	camera   = { label = "Caméra",               wall = true,  max = 8, class = "mrp_heist_camera", ceiling = true },
}

H.KindOrder = { "breaker", "terminal", "vault", "rack", "camera" }

 
 
 
 
 
 
 
 
 
 
H.RequiredKinds = { "breaker", "terminal", "vault", "rack" }







H.Swing = {
	door  = { hinge = "origin", angle = -95,  time = 1.2 },

	









	vault = { hinge = "origin", angle = -100, time = 7, spin = 2.2, turns = 1.5, outward = 1 },
}

 
 
 

H.Models = {
	entry    = "models/keypad/wall_keypad.mdl",             
	breaker  = "models/modernlyrp/heist/disjoncteur.mdl",    
	terminal = "models/modernlyrp/heist/terminal.mdl",       
	vault    = "models/mark2580/gtav/interior/pacific_bank/pac_bank_vaultdoor.mdl",    
	rack     = "models/modernlyrp/heist/rack.mdl",           
	camera   = "models/modernlyrp/gtav/electrical/cctv_cam_06a.mdl",    
	bag      = "models/sports_bag/sports_bag.mdl",    

	 
	 
	 
	bagWorn      = "models/sportbag3/sportbag3.mdl",
	bagWornEmpty = "models/sportbag3/sportbag3_empty.mdl",
	drill    = "models/thermal_drill/industrial_drill_animated.mdl",    
	gold     = "models/hunter/blocks/cube025x05x025.mdl",
	cash     = "models/props/cs_assault/money.mdl",
	cracker  = "models/modernlyrp/heist/cracker.mdl",    
}






H.GoldMaterial = "models/shiny"
H.GoldColor = Color(255, 196, 60)





H.Look = {
	accessOk     = Color(70, 235, 120),
	accessDenied = Color(245, 60, 60),
}







function H.ItemHidesFace(item)
	if not istable(item) then return false end
	if item.hidesFace ~= nil then return item.hidesFace == true end
	if item.slot == "face" then return true end

	for _, slot in ipairs(item.also or {}) do
		if slot == "face" then return true end
	end

	return false
end

 
function H.IsMasked(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("MRPHeistMasked", false) or false
end








H.DrillRPM = 150
H.DrillTip = Vector(0, -16, 9.26)

 
 
H.DrillYaw = 90






H.DrillBite = -1

 
 
 

H.BagClass = "mrp_heist_bag"    
H.CrackerClass = "mrp_heist_cracker"       
H.CrackerDevice = "mrp_heist_crackbox"     

 
 
H.WeightCash = 1
H.WeightGold = 3

 
function H.BagSummary(cash, gold)
	local parts = {}

	if gold > 0 then parts[#parts + 1] = ("%d lingot%s"):format(gold, gold > 1 and "s" or "") end
	if cash > 0 then parts[#parts + 1] = ("%d liasse%s"):format(cash, cash > 1 and "s" or "") end

	return #parts > 0 and table.concat(parts, ", ") or "vide"
end

 
 
 

H.GAME_NONE  = 0
H.GAME_HACK  = 1    
H.GAME_DRILL = 2    
H.GAME_KEYPAD = 3   






H.GAME_BITS = 4
H.GAME_MAX  = 2 ^ H.GAME_BITS - 1

 
 
 

H.UseRange     = 96      
H.SnapRange    = 140     
H.MaxRobbers   = 8       
H.MaxBagWeight = 30      
H.MaxRackItems = 40      






H.NW_ALLURE = "MRPHeistAllure"

hook.Add("SetupMove", "MRP_Heist.Allure", function(ply, mv)
	local f = ply:GetNW2Float(H.NW_ALLURE, 1)
	if f >= 1 then return end

	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * f)
	mv:SetMaxSpeed(mv:GetMaxSpeed() * f)
end)

