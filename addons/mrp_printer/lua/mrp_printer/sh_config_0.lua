-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/sh_config.lua









MRP_Printer = MRP_Printer or {}

local P = MRP_Printer

P.Class = "mrp_printer"
P.RackClass = "mrp_printer_rack"
P.RackItem = "@rack"           
P.SyncKey = "mrp_printer.catalog"
P.Privilege = "mrp_printer_manage"
P.Table = "mrp_printer_types"

P.Net = {
	Action = "mrp_printer.Action",
	Save   = "mrp_printer.Save",
	Delete = "mrp_printer.Delete",
	Steam  = "mrp_printer.Steam",     
}






P.Actions = { "collect", "toggle", "recharge", "repair", "upgrade", "steal", "seize",
	"rack_collect", "rack_recharge", "rack_repair", "rack_eject" }
P.ActionID = {}
for i, name in ipairs(P.Actions) do P.ActionID[name] = i end

 
P.ACT_NONE, P.ACT_STEAL, P.ACT_SEIZE = 0, 1, 2









P.Upgrades = {
	{ key = "overclock", label = "Overclock",  icon = "gauge",  max = 3,
	  help = "Plus de billets par cycle" },
	{ key = "storage",   label = "Réserve",    icon = "layers", max = 2, share = 0.05,
	  help = "Plus de place avant l'arrêt" },
	{ key = "armor",     label = "Blindage",   icon = "shield", max = 3, share = 0.04,
	  help = "+15 % de résistance par niveau" },
	{ key = "silent",    label = "Silencieux", icon = "mic",    max = 1, share = 0.03,
	  help = "Le ronronnement ne s'entend plus de loin" },
	{ key = "alerts",    label = "Alertes",    icon = "bell",   max = 1, share = 0.01,
	  help = "Prévient quand la réserve est pleine, la batterie basse ou la machine attaquée" },
}
P.UpgradeByKey = {}
for i, def in ipairs(P.Upgrades) do
	def.index = i
	P.UpgradeByKey[def.key] = def
end

P.ArmorStep = 0.15          























P.DefaultModel = "models/modernlyrp/printer/printer.mdl"

 
 
P.ModelAlias = {
	["models/money_printer/money_printer.mdl"] = "models/modernlyrp/printer/printer.mdl",
	["models/modernlyrp/printer/v1/printer.mdl"] = "models/modernlyrp/printer/printer.mdl",
	["models/modernlyrp/printer/v2/printer.mdl"] = "models/modernlyrp/printer/printer.mdl",
	["models/modernlyrp/printer/v3/printer.mdl"] = "models/modernlyrp/printer/printer.mdl",
	["models/printer_rack/printer_rack.mdl"] = "models/modernlyrp/printer/rack.mdl",
	["models/modernlyrp/printer/v1/rack.mdl"] = "models/modernlyrp/printer/rack.mdl",
	["models/modernlyrp/printer/v2/rack.mdl"] = "models/modernlyrp/printer/rack.mdl",
}










P.BodySkins = {
	["models/modernlyrp/printer/printer.mdl"] = {
		bronze = 1, argent = 2, ["or"] = 3, emeraude = 4, platine = 5, diamant = 6,
	},
}

 
P.AnchorKey = {
	["models/modernlyrp/printer/printer.mdl"] = "printer",
	["models/modernlyrp/printer/rack.mdl"] = "rack",
}

 
local function anchoredScreen(key, extra)
	local a = P.Anchors and P.Anchors[key] and P.Anchors[key].screen
	if not a then return nil end

	local out = { origin = a.origin, right = a.right, down = a.down, width = a.width, height = a.height }
	for k, v in pairs(extra) do out[k] = v end
	return out
end

P.Screens = {
	 
	 
	 
	 
	["models/modernlyrp/printer/printer.mdl"] = anchoredScreen("printer", { inset = 0.1, canvas = 320 }),
}








P.LoopSounds = {
	{ value = "02", label = "Ronronnement feutré", file = "modernlyrp/printer/printer_loop_02.wav", volume = 0.17 },
}
P.LoopSilencer = 0.3









P.SteamSound = "modernlyrp/printer/steam_burst_01.ogg"
P.SteamVents = {
	 
	["models/modernlyrp/printer/printer.mdl"] = P.Anchors and P.Anchors.printer and P.Anchors.printer.vents,
}
 
P.Steam = {
	duration = 0.6,      
	bursts = 12,         
	particles = 5,       
	speed = { 45, 95 },
	drag = 150,          
	life = { 1.4, 2.4 },
	size = { 3, 22 },    
	alpha = 170,
	shade = 235,         
	rise = 25,           
}






P.Swatches = {
	{ name = "Bronze",   r = 205, g = 127, b = 50 },
	{ name = "Argent",   r = 192, g = 192, b = 192 },
	{ name = "Or",       r = 255, g = 190, b = 35 },
	{ name = "Émeraude", r = 35,  g = 190, b = 105 },
	{ name = "Platine",  r = 75,  g = 220, b = 220 },
	{ name = "Diamant",  r = 35,  g = 75,  b = 190 },
	{ name = "Rubis",    r = 200, g = 30,  b = 60 },
	{ name = "Améthyste",r = 140, g = 80,  b = 220 },
	{ name = "Onyx",     r = 40,  g = 40,  b = 46 },
	{ name = "Ivoire",   r = 225, g = 214, b = 190 },
}






P.Limits = {
	types    = 32,            
	name     = 32,            
	price    = 10000000,
	max      = 20,
	level    = 100,
	income   = 100000,        
	upgrade  = 10000000,
	storage  = 10000000,
	drain    = 10,            
	health   = 5000,
	skin     = 31,
	sort     = 999,
	jobs     = 48,
	model    = 128,
}












P.Defaults = {
	{ id = "bronze",   name = "Imprimante Bronze",   color = { r = 205, g = 127, b = 50 },
	  price = 12300,  max = 2, level = 1,  income = { 35, 37, 38, 40 },     overclock = { 1050, 550, 1100 },
	  storage = 4800,  storageStep = 1200,  drain = 0.25, recharge = 4800,  repair = 2250,  health = 100 },
	{ id = "argent",   name = "Imprimante Argent",   color = { r = 192, g = 192, b = 192 },
	  price = 24650,  max = 2, level = 5,  income = { 70, 73, 77, 80 },     overclock = { 1600, 2150, 1600 },
	  storage = 9600,  storageStep = 2400,  drain = 0.25, recharge = 9500,  repair = 4500,  health = 110 },
	{ id = "or",       name = "Imprimante Or",       color = { r = 255, g = 190, b = 35 },
	  price = 37000,  max = 1, level = 15, income = { 105, 110, 115, 120 }, overclock = { 2650, 2650, 2700 },
	  storage = 14400, storageStep = 3600,  drain = 0.25, recharge = 14300, repair = 6750,  health = 120 },
	{ id = "emeraude", name = "Imprimante Émeraude", color = { r = 35, g = 190, b = 105 },
	  price = 61500,  max = 1, level = 25, income = { 175, 183, 192, 200 }, overclock = { 4300, 4900, 4300 },
	  storage = 23760, storageStep = 5940,  drain = 0.25, recharge = 24400, repair = 11250, health = 135 },
	{ id = "platine",  name = "Imprimante Platine",  color = { r = 75, g = 220, b = 220 },
	  price = 97950,  max = 1, level = 40, income = { 279, 293, 306, 320 }, overclock = { 7550, 7000, 7500 },
	  storage = 38160, storageStep = 9540,  drain = 0.25, recharge = 38900, repair = 18000, health = 150 },
	{ id = "diamant",  name = "Imprimante Diamant",  color = { r = 35, g = 75, b = 190 },
	  price = 161700, max = 1, level = 75, income = { 453, 476, 498, 520 }, overclock = { 12450, 11900, 11950 },
	  storage = 62760, storageStep = 15690, drain = 0.25, recharge = 61700, repair = 29700, health = 170 },
}

for i, def in ipairs(P.Defaults) do
	def.sort = i
	def.f4 = true
	def.tint = true
	def.skin = 0
	def.model = ""
	def.jobs = {}
end

 
P.Charter = {
	roiMin = 1.45,            
	roiMax = 4.0,
	energyMin = 0.25,
	energyMax = 0.35,
}












P.RackModel = "models/modernlyrp/printer/rack.mdl"

 
local function anchoredSlots(key)
	local att = P.Anchors and P.Anchors[key] and P.Anchors[key].attachments or {}
	local out = {}
	for i = 1, 6 do
		out[i] = { pos = att["printer_" .. i] or Vector(0, 0, 0), ang = Angle(0, 0, 0) }
	end
	return out
end

P.Racks = {
	







	["models/modernlyrp/printer/rack.mdl"] = {
		slots = anchoredSlots("rack"),
		attachments = "printer_%d",
		lift = 0,
		screen = anchoredScreen("rack", { canvas = 320, inset = 0.1 }),
		eject = Vector(46, 0, 2),
	},

	["models/props_wasteland/kitchen_counter001d.mdl"] = {
		 
		 
		 
		slots = {
			{ pos = Vector(18.4, -43, 20.55),  ang = Angle(0, 0, 0) },
			{ pos = Vector(18.4, 0, 20.55),    ang = Angle(0, 0, 0) },
			{ pos = Vector(18.4, 43, 20.55),   ang = Angle(0, 0, 0) },
			{ pos = Vector(-18.4, 43, 20.55),  ang = Angle(0, 180, 0) },
			{ pos = Vector(-18.4, 0, 20.55),   ang = Angle(0, 180, 0) },
			{ pos = Vector(-18.4, -43, 20.55), ang = Angle(0, 180, 0) },
		},
		 
		screen = {
			origin = Vector(32.7, -20, 17), right = Vector(0, 1, 0), down = Vector(0, 0, -1),
			width = 40, height = 25, canvas = 360,
		},
		 
		eject = Vector(56, 0, -6),
	},
}

P.RackSlots = 6               
P.RackEjectDamage = 0.4       

