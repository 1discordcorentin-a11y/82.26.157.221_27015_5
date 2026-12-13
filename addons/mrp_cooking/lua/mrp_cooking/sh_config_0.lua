-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_config.lua













local C = MRP_Cooking

C.Version = "0.4.0"
C.Privilege = "mrp_cooking_manage"
C.Table = "mrp_cooking_catalog"
C.SyncKey = "mrp_cooking.catalog"

C.Net = {
	Act      = "mrp_cooking.Act",        
	Manage   = "mrp_cooking.Manage",     
	Want     = "mrp_cooking.Want",       
	State    = "mrp_cooking.State",      
	Save     = "mrp_cooking.Save",       
	Delete   = "mrp_cooking.Delete",
	CutBegin = "mrp_cooking.CutBegin",   
	CutEnd   = "mrp_cooking.CutEnd",     
	PanView  = "mrp_cooking.PanView",    
	FridgeView = "mrp_cooking.FridgeView",  
	RollBegin = "mrp_cooking.RollBegin",    
	RollEnd   = "mrp_cooking.RollEnd",      
	PourBegin = "mrp_cooking.PourBegin",    
	PourEnd   = "mrp_cooking.PourEnd",      
	OvenView  = "mrp_cooking.OvenView",     
	Staff     = "mrp_cooking.Staff",        
	Rassasier = "mrp_cooking.Rassasier",    
}

 
 
C.PrivilegeFeed = "mrp_cooking_rassasier"

 
 
 
local V3 = "models/modernlyrp/cooking/v3/%s.mdl"
function C.FoodMdl(name) return V3:format(name) end
C.Kit = C.FoodMdl

 
 
 

C.Stations = {
	fridge = { class = "mrp_cooking_fridge", name = "Réfrigérateur", icon = "food",
		model = C.Kit("frigo"), price = 1000, max = 1, sort = 0 },  
	board = { class = "mrp_cooking_board", name = "Plan de travail", icon = "food",
		model = C.Kit("plan_travail"), price = 500, max = 1, sort = 1 },  
	stove = { class = "mrp_cooking_stove", name = "Fourneau", icon = "gauge",
		model = C.Kit("fourneau"), price = 1000, max = 1, sort = 2 },  
	oven  = { class = "mrp_cooking_oven", name = "Four", icon = "clock",
		model = C.Kit("four"), price = 1500, max = 1, sort = 3 },  
	pass  = { class = "mrp_cooking_pass", name = "Passe", icon = "bag",
		model = C.Kit("passe_comptoir"), price = 1500, max = 1, sort = 4 },  
	kiosk = { class = "mrp_cooking_kiosk", name = "Borne de commande", icon = "phone",
		model = C.Kit("borne"), price = 1000, max = 2, sort = 5 },  
}

C.StationOrder = { "fridge", "board", "stove", "oven", "pass", "kiosk" }

C.FoodClass = "mrp_cooking_food"
C.DeliveryClass = "mrp_cooking_delivery"
 
C.DeliveryModel = C.Kit("carton")
C.PlateClass = "mrp_cooking_plate"
 
 
 
C.KnifeClass = "mrp_cooking_couteau"
C.OldKnifeClass = "tfa_nmrih_kknife"      

C.ClassToKind = {}
for kind, def in pairs(C.Stations) do C.ClassToKind[def.class] = kind end






C.Screens = {
	board = {
		front = { origin = Vector(-9.77, -19.5, 58.12), right = Vector(0, 1, 0), down = Vector(0.2079, 0, -0.9781), width = 20, height = 12.5 },
	},
	stove = {
		front = { origin = Vector(-9.856, -10, 61.16), right = Vector(0, 1, 0), down = Vector(0.1736, 0, -0.9848), width = 20, height = 12.5 },
	},
	oven = {
		front = { origin = Vector(-8.856, -14, 60.36), right = Vector(0, 1, 0), down = Vector(0.1736, 0, -0.9848), width = 20, height = 12.5 },
	},
	pass = {
		front = { origin = Vector(1.03, -11, 57.175), right = Vector(0, 1, 0), down = Vector(0, 0, -1), width = 22, height = 13.75 },
		back = { origin = Vector(-1.03, 11, 57.175), right = Vector(0, -1, 0), down = Vector(0, 0, -1), width = 22, height = 13.75 },
	},
	kiosk = {
		 
		front = { origin = Vector(2.58, -8, 63.377), right = Vector(0, 1, 0), down = Vector(0.1392, 0, -0.9903), width = 16, height = 27 },
	},
}

 
 
 

C.Anchor = {
	 
	 
	cut = Vector(3, -9, 36.85),
	 
	bins = { Vector(-9.5, 4, 36.2), Vector(-9.5, 10.5, 36.2), Vector(-9.5, 17, 36.2), Vector(-9.5, 23, 36.2) },
	 
	burners = { Vector(2, -6.4, 37.85), Vector(2, 6.4, 37.85) },
	panFloor = 0.25,
	 
	knobs = { Vector(15.75, -9, 30.8), Vector(15.75, -3, 30.8), Vector(15.75, 3, 30.8), Vector(15.75, 9, 30.8) },
	 
	printer = Vector(7.6, -24, 39.05),
	 
	 
	tickets = { x = 6.4, z = 36.03, y0 = -17, y1 = 17 },
	counterTop = 36.0,
}

C.BinCapacity = 24           
C.BinSlots = 4
C.Slots = 2                  
C.HeatLevels = 3

 
C.Anchor.fridgeOut = Vector(22, 0, 44)






 
 
C.Anchor.oven = {
	{ hinge = Vector(15.37, -3, 19.2), sole = Vector(2, -3, 20.5), knob = Vector(14.88, 9.8, 23.0), lamp = Vector(15.05, 12.35, 24.4) },
	{ hinge = Vector(15.37, -3, 32.0), sole = Vector(2, -3, 33.3), knob = Vector(14.88, 9.8, 35.8), lamp = Vector(15.05, 12.35, 37.2) },
}
C.OvenDoor = { width = 21, height = 11.2, depth = 0.9 }
 
 
 
C.OvenPlaceholder = false

 
 
C.Anchor.fridgeDoor = Vector(14.31, 14.5, 40)
C.FridgeDoorOpen = 100           

 
C.Anchor.potWater = 2.4

 
C.PizzaRadius = 6
C.RollSectors = 12
C.SauceGrid = 12

C.SnapRadius = 16            
C.Reach = 110                

 
 
 

C.Actions = {
	"take",       
	"bin",        
	"flip",       
	"heat",       
	"pull",       
	"plate",      
	"serve",      
	"empty",      
	"order",      
	"cancel",     
	"panview",    
	"knife",      
	"close",      
	"stir",       
	"drain",      
	"tool",       
	"oven",       
	"ovenheat",   
	"ovenpull",   
	"roll",       
	"rolltake",   
}

C.ActionID = {}
for i, name in ipairs(C.Actions) do C.ActionID[name] = i end

C.ManageOps = { "open", "menu", "price", "crate" }
C.KindName = { [0] = "player", "npc", "cook" }

 
 
 

C.Containers = {
	{ id = "assiette", name = "Assiette", model = C.Kit("assiette"), base = 0.24 },
	{ id = "bol", name = "Bol", model = C.Kit("bol"), base = 0.335 },
	{ id = "planche", name = "Planche", model = C.Kit("planche_service"), base = 0.6 },
	 
	 
	{ id = "pizza", name = "Pizza", model = C.Kit("pelle_pizza"), base = 0.45, rolled = true,
	   
	   
	   
	  box = { Vector(-6.9, -6.9, 0), Vector(12.73, 6.9, 0.45) } },
}

 
function C.PassContainers()
	local out = {}
	for _, c in ipairs(C.Containers) do if not c.rolled then out[#out + 1] = c end end
	return out
end














local delivered = {}

 
 
function C.ContainerModel(cont)
	if not cont.box or delivered[cont.model] then return cont.model, false end
	if not file.Exists(cont.model, "GAME") then return cont.model, true end

	delivered[cont.model] = true
	return cont.model, false
end

C.ContainerByID = {}
for i, c in ipairs(C.Containers) do
	c.index = i
	C.ContainerByID[c.id] = c
end

 
 
 

C.Limits = {
	name = 32, label = 24, model = 120,
	dishes = 24, parts = 10,
	ticketId = 250,
	cuts = 24,
	strokes = 60,      
	pours = 120,
}

C.MaxLag = 0.12
C.Burn = 1.35

 
C.Sounds = {
	chop       = "MRPCooking.Chop",
	chopTomato = "MRPCooking.ChopTomato",
	snap       = "MRPCooking.Plate",
	bin        = "MRPCooking.Bin",
	plate      = "MRPCooking.Plate",
	sear       = "MRPCooking.Sear",
	cold       = "MRPCooking.PlaceCold",
	flip       = "MRPCooking.Toss",
	knob       = "MRPCooking.Knob",
	ignite     = "MRPCooking.Ignite",
	burn       = "ambient/fire/ignite.wav",
	ready      = "MRPCooking.Bell",
	eat        = "npc/barnacle/barnacle_crunch2.wav",
	fridgeOpen  = "MRPCooking.FridgeOpen",
	fridgeClose = "MRPCooking.FridgeClose",
	print      = "MRPCooking.Ticket",
	roll       = "MRPCooking.Roll",
	pour       = "MRPCooking.Pour",
	stir       = "MRPCooking.Stir",
	drain      = "MRPCooking.Drain",
	plunge     = "MRPCooking.Plunge",
	ovenOpen   = "MRPCooking.OvenOpen",
	ovenClose  = "MRPCooking.OvenClose",
	ovenDing   = "MRPCooking.OvenDing",
}

C.BoilLoop = "modernlyrp/cooking/ebullition_boucle_01.wav"

 
C.Tools = { [0] = "poele", "casserole" }
C.ToolName = { [0] = "Poêle", "Casserole" }

 
C.KnobOfSlot = { 1, 4 }

 
 
 

function C.OwnerOf(ent)
	if not IsValid(ent) or not ent.Getowning_ent then return nil end
	local o = ent:Getowning_ent()
	return IsValid(o) and o or nil
end

 
 
 
 
 
function C.IsCook(ply)
	if not IsValid(ply) or not ply.getJobTable then return false end
	local job = ply:getJobTable()
	return istable(job) and job.cook == true
end

 
function C.StationsOf(owner, kind)
	local out = {}
	if not IsValid(owner) then return out end

	local classes = {}
	if kind then
		classes[1] = C.Stations[kind].class
	else
		for _, k in ipairs(C.StationOrder) do classes[#classes + 1] = C.Stations[k].class end
	end

	for _, class in ipairs(classes) do
		for _, ent in MRP.EachOfClass(class) do
			if C.OwnerOf(ent) == owner then out[#out + 1] = ent end
		end
	end

	return out
end

function C.PassOf(owner)
	return C.StationsOf(owner, "pass")[1]
end








C.PassSlots = { Vector(-4.5, -15, 0), Vector(-4.5, 0, 0), Vector(-4.5, 15, 0) }













C.PassCounterModel = C.Kit("passe_comptoir")
C.PassLift = 34.75

function C.PassIsCounter(pass)
	return IsValid(pass) and pass:GetModel() == C.PassCounterModel
end

function C.PassToWorld(pass, v)
	if C.PassIsCounter(pass) then v = v - Vector(0, 0, C.PassLift) end
	return pass:LocalToWorld(v)
end

function C.PassToLocal(pass, pos)
	local v = pass:WorldToLocal(pos)
	if C.PassIsCounter(pass) then v.z = v.z + C.PassLift end
	return v
end

 
C.Screens.pass_counter = {}
for side, surf in pairs(C.Screens.pass) do
	local copy = table.Copy(surf)
	copy.origin = surf.origin - Vector(0, 0, C.PassLift)
	C.Screens.pass_counter[side] = copy
end

function C.ScreensOf(ent)
	if ent.Kind == "pass" and C.PassIsCounter(ent) then return C.Screens.pass_counter end
	return C.Screens[ent.Kind]
end

 
function C.OnPass(plate, owner)
	local pass = C.PassOf(owner or C.OwnerOf(plate))
	if not IsValid(pass) then return false end

	local lp = C.PassToLocal(pass, plate:GetPos())
	local mins, maxs = pass:OBBMins(), pass:OBBMaxs()

	return lp.x > mins.x - 2 and lp.x < maxs.x + 2 and lp.y > mins.y and lp.y < maxs.y
		and lp.z > C.Anchor.counterTop - 3 and lp.z < C.Anchor.counterTop + 8
end

