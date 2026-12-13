-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_config.lua











local F = MRP_Fentanyl

F.Privilege = "mrp_fentanyl_manage"
F.NaloxoneClass = "mrp_fentanyl_naloxone"

 
 
 
 
 

local V4 = "models/modernlyrp/fentanyl/v4/"

F.Models = {
	reactor  = V4 .. "reactor.mdl",
	hood     = V4 .. "hood.mdl",
	dryer    = V4 .. "dryer.mdl",
	press    = V4 .. "press.mdl",
	scale    = V4 .. "scale.mdl",

	crate    = V4 .. "drum.mdl",       
	solvent  = V4 .. "solvent.mdl",
	binder   = V4 .. "binder.mdl",
	ppe      = V4 .. "ppe.mdl",
	paste    = V4 .. "tray.mdl",
	drytray  = V4 .. "tray.mdl",       
	powder   = V4 .. "jar.mdl",
	jar      = V4 .. "jar.mdl",        
	pills    = V4 .. "pills.mdl",
	bags     = V4 .. "bags.mdl",

	naloxone = "models/modernlyrp/fentanyl/naloxone_spray.mdl",    
	npc      = "models/player/group03/male_04.mdl",
}

 
 
F.FallbackModels = {
	reactor = "models/props_c17/furnitureboiler001a.mdl",
	hood    = "models/props_c17/trappropeller_engine.mdl",
	dryer   = "models/props/cs_office/microwave.mdl",
	press   = "models/props_lab/reciever_cart.mdl",
	crate   = "models/props_c17/oildrum001.mdl",
	solvent = "models/props_junk/metalgascan.mdl",
	binder  = "models/props_lab/box01a.mdl",
	ppe     = "models/props_c17/suitcase001a.mdl",
	paste   = "models/props_c17/metalpot001a.mdl",
	powder  = "models/props_lab/jar01a.mdl",
	pills   = "models/props_lab/jar01b.mdl",
	jar     = "models/props_lab/jar01a.mdl",
	drytray = "models/props_c17/metalpot001a.mdl",
	scale   = "models/props_lab/reciever01a.mdl",
	bags    = "models/props_junk/cardboard_box004a.mdl",
}

 
 
F.LegacyModels = {}

 
 
function F.ModelFor(kind)
	local m = F.Models[kind]
	if m and util.IsValidModel(m) then return m end

	local old = F.LegacyModels[kind]
	if old and util.IsValidModel(old) then return old end

	return F.FallbackModels[kind] or m
end

 
 
 
 
F.ShopModels = {
	jar = V4 .. "jar_empty.mdl",
}

 
 
function F.ShopModel(kind)
	local m = F.ShopModels[kind]
	if m and util.IsValidModel(m) then return m end
	return F.ModelFor(kind)
end

 
 
F.ModelKey = {}
for kind, path in pairs(F.Models) do
	if string.sub(path, 1, #V4) == V4 then
		F.ModelKey[kind] = string.match(path, "([%w_]+)%.mdl$")
	end
end

 
 
 

F.StationOrder = { "reactor", "hood", "dryer", "scale", "press" }

 
 
 
 
 

F.Stations = {
	reactor = { name = "Réacteur",           class = "mrp_fentanyl_reactor", icon = "gauge",  price = 90000, max = 2 },
	hood    = { name = "Hotte d'extraction", class = "mrp_fentanyl_hood",    icon = "refresh",   price = 35000, max = 2 },
	dryer   = { name = "Étuve",              class = "mrp_fentanyl_dryer",   icon = "clock",   price = 50000, max = 2 },
	press   = { name = "Presse à cachets",   class = "mrp_fentanyl_press",   icon = "tool",   price = 90000, max = 1 },
	scale   = { name = "Balance de précision", class = "mrp_fentanyl_scale", icon = "gauge", price = 15000, max = 2 },
}

 
 
 
 
 
 
 
 
 
 
 
 

F.ItemOrder = { "crate", "solvent", "binder", "jar", "bags", "ppe", "paste", "drytray", "powder", "pills" }

F.Items = {
	crate   = { name = "Fût de précurseurs", class = "mrp_fentanyl_crate",   icon = "layers", price = 6600, units = 3, buy = true, max = 3,
	            goes = "pour le réacteur, avant le solvant" },
	solvent = { name = "Bidon de solvant",   class = "mrp_fentanyl_solvent", icon = "gauge",  price = 2200, units = 3, buy = true, max = 3,
	            goes = "pour le réacteur, après les précurseurs" },
	binder  = { name = "Sac de liant",       class = "mrp_fentanyl_binder",  icon = "bag",    price = 1300, units = 3, buy = true, max = 3,
	            goes = "pour la presse, après la poudre" },
	jar     = { name = "Bocal vide",         class = "mrp_fentanyl_jar",     icon = "layers", price = 600, buy = true, max = 6,
	            goes = "pour la balance, avant le plateau sec" },
	bags    = { name = "Boîte de sachets",   class = "mrp_fentanyl_bags",    icon = "bag",    price = 1100, units = 5, buy = true, max = 3,
	            goes = "pour la presse, quand les cachets sont prêts" },
	ppe     = { name = "Kit de protection",  class = "mrp_fentanyl_ppe",     icon = "shield", price = 2500, units = 1, buy = true, max = 2 },
	paste   = { name = "Bac de pâte humide", class = "mrp_fentanyl_paste",   icon = "clock",
	            goes = "pour l'étuve" },
	drytray = { name = "Plateau de poudre sèche", class = "mrp_fentanyl_drytray", icon = "warning",
	            goes = "pour la balance, dans un bocal vide" },
	powder  = { name = "Bocal de poudre",    class = "mrp_fentanyl_powder",  icon = "warning",
	            goes = "pour la presse" },
	pills   = { name = "Sachet de cachets",  class = "mrp_fentanyl_pills",   icon = "medkit",
	            goes = "pour l'acheteur" },
}

 
 
 

F.R_IDLE     = 0    
F.R_HEATING  = 1
F.R_REACTING = 2
F.R_READY    = 3    
F.R_OVERDONE = 4    
F.R_RUINED   = 5    
F.R_DRAINING = 6    

F.ReactorLabel = {
	[F.R_IDLE]     = "À l'arrêt",
	[F.R_HEATING]  = "Chauffe",
	[F.R_REACTING] = "Réaction",
	[F.R_READY]    = "Prêt à vidanger",
	[F.R_OVERDONE] = "Surchauffe : vidangez",
	[F.R_RUINED]   = "Lot perdu : fumée toxique",
	[F.R_DRAINING] = "Vidange en cours",
}

 
F.S_EMPTY = 0
F.S_RUN   = 1
F.S_DONE  = 2

 
 
 

F.DOSE_LOW    = 1
F.DOSE_NORMAL = 2
F.DOSE_HIGH   = 3

F.Doses = {
	[F.DOSE_LOW]    = { name = "Faible", key = "low" },
	[F.DOSE_NORMAL] = { name = "Normal", key = "normal" },
	[F.DOSE_HIGH]   = { name = "Fort",   key = "high" },
}

 
 
 

F.UseRange    = 150    
F.ItemRange   = 110    
F.PlateRange  = 170    
F.HintRange   = 160    
F.FocusRange  = 200    
F.HoodRange   = 220    
F.FumeRange   = 250    
F.SmokeRange  = 300    
F.NpcRange    = 120
F.ReviveRange = 90

 
function F.Reach(ent)
	return ent.MRPFentanylStation and F.UseRange or F.ItemRange
end

 
F.Gestures = {
	place = ACT_GMOD_GESTURE_ITEM_PLACE,
	give  = ACT_GMOD_GESTURE_ITEM_GIVE,
	drop  = ACT_GMOD_GESTURE_ITEM_DROP,
	melee = ACT_GMOD_GESTURE_MELEE_SHOVE_1HAND,
	use   = ACT_GMOD_GESTURE_BECON,
}

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

F.Sockets = {
	reactor = {
		{ target = "funnel", side = 1, focus = "pour", radius = 4,
		  accepts = { crate = "Prec", solvent = "Solv" } },
	},
	dryer = {
		{ target = "door", side = 1, focus = "door",
		  accepts = { paste = "insert" } },
	},
	press = {
		{ target = "hopper", side = 1, focus = "hopper", radius = 3.8,
		  accepts = { powder = "LoadA", binder = "LoadB" } },
		 
		{ target = "out", side = 1, focus = "out",
		  accepts = { bags = "bag" } },
	},
	 
	 
	scale = {
		{ target = "plate", side = 1, focus = "plate", radius = 2.6,
		  accepts = { jar = "seat", drytray = "fill" } },
	},
}

F.MaxCharges = 3                        
F.DryerSlots = 3                        
F.DryerSlotAttach = { "tray_1", "tray_2", "tray_3" }
F.DryerTrayYaw = 0                      

 
 
 
F.Imposed = {
	reactor = { shelf = Vector(0, 0, 5) },
}

 
F.A_NONE   = 0
F.A_POUR   = 1    
F.A_INSERT = 2    
F.A_EJECT  = 3    
F.A_DRAIN  = 4    
F.A_BAG    = 5    

 
F.Ejects = {
	reactor = { time = 1.4 },    
	dryer   = { time = 2.6 },    
}
F.InsertTime = 3
F.BagTime    = 5
F.SeatTime   = 0.8    










F.Pours = {
	crate   = { col = { 200, 190, 170 }, liquid = false, loop = "pourGranules", tilt = 105, sway = 1.3 },
	solvent = { col = { 170, 200, 230 }, liquid = true,  loop = "pourLiquid",   tilt = 100, sway = 1.1 },
	binder  = { col = { 240, 238, 232 }, liquid = false, loop = "pourGranules", tilt = 110, sway = 1.2 },
	powder  = { col = { 245, 245, 245 }, liquid = false, loop = "pourPowder",   tilt = 115, sway = 0.9 },
	drytray = { col = { 245, 245, 245 }, liquid = false, loop = "pourPowder",   tilt = 60,  sway = 1.1 },
	paste   = { col = { 200, 170, 120 }, liquid = true,  loop = "drain" },    
}






F.Bones = {
	reactor = { liquid = "liquid", stir = "stir", needle = "needle", knob = "knob", valve = "valve" },
	hood    = { rotor = "rotor", switch = "switch" },
	dryer   = { door = "door", handle = "handle", knob = "knob" },
	press   = { wheel = "wheel", punch = "punch", shoe = "shoe", pills = "pills", dose = "dose" },
	scale   = { pan = "pan" },
	paste   = { fill = "fill" },
	drytray = { fill = "fill" },
	powder  = { fill = "fill", lid = "lid" },
	jar     = { fill = "fill", lid = "lid" },
	crate   = { lid = "lid" },
	solvent = { cap = "cap" },
}














F.Courses = {
	reactor = { needle = { "max", "full" }, knob = { "max", "on" }, valve = { "open" }, stir = "spin" },
	hood    = { switch = { "on" }, rotor = "spin" },
	dryer   = { door = { "open" }, handle = { "open" }, knob = { "max", "on" } },
	press   = { wheel = "spin", punch = { "down" }, shoe = { "fwd" }, dose = { "low", "normal", "high", all = true } },
	scale   = { pan = { "down" } },
	jar     = { lid = { "open" } },
	drum    = { lid = { "open" } },
	solvent = { cap = { "open", "off" } },
}





F.Skins = {
	reactor = { off = 0, heat = 1, ready = 2, ruined = 3 },
	hood    = { off = 0, on = 1 },
	dryer   = { empty = 0, run = 1, done = 2 },
	press   = { empty = 0, run = 1, done = 2 },
	tray    = { paste = 0, cake = 1 },
}

 
F.PillsBody = { name = "pills", full = 0, half = 1, low = 2 }

function F.PillsBodyFor(units)
	if units >= 40 then return F.PillsBody.full end
	if units >= 15 then return F.PillsBody.half end
	return F.PillsBody.low
end

 
 
 
 
 
 
 
 
 
 
 
 

local S = "modernlyrp/fentanyl/"

F.Sounds = {
	 
	hood         = { S .. "hood_loop_01.wav", level = 72, volume = 0.6, pitch = { 100, 100 }, loop = true },
	switchOn     = { S .. "hood_switch_on_01.ogg", level = 62, volume = 1, pitch = { 97, 103 } },
	switchOff    = { S .. "hood_switch_off_01.ogg", level = 62, volume = 1, pitch = { 97, 103 } },

	 
	heatOn       = { S .. "reactor_heat_on_01.ogg", level = 64, volume = 1, pitch = { 98, 102 } },
	boil         = { S .. "reactor_boil_loop_01.wav", level = 73, volume = 1, pitch = { 100, 100 }, loop = true },
	overheat     = { S .. "reactor_overheat_loop_01.wav", level = 78, volume = 0.7, pitch = { 100, 100 }, loop = true },
	ready        = { S .. "reactor_ready_01.ogg", level = 76, volume = 0.7, pitch = { 100, 100 } },
	valveOpen    = { S .. "reactor_valve_open_01.ogg", level = 64, volume = 1, pitch = { 96, 104 } },
	valveClose   = { S .. "reactor_valve_close_01.ogg", level = 64, volume = 1, pitch = { 96, 104 } },
	drain        = { S .. "drain_loop_02.wav", level = 68, volume = 1, pitch = { 100, 100 }, loop = true },
	purge        = { S .. "reactor_purge_01.ogg", level = 70, volume = 1, pitch = { 95, 105 } },
	ruined       = { S .. "reactor_ruined_loop_02.wav", level = 74, volume = 0.5, pitch = { 100, 100 }, loop = true },
	burst        = { S .. "reactor_burst_01.ogg", level = 87, volume = 1, pitch = { 96, 104 } },

	 
	pourGranules = { S .. "pour_granules_loop_01.wav", level = 64, volume = 0.8, pitch = { 100, 100 }, loop = true },
	pourLiquid   = { S .. "pour_liquid_loop_02.wav", level = 66, volume = 0.6, pitch = { 100, 100 }, loop = true },
	pourPowder   = { S .. "pour_powder_loop_02.wav", level = 62, volume = 0.5, pitch = { 100, 100 }, loop = true },
	drumLid      = { S .. "drum_lid_01.ogg", level = 64, volume = 1, pitch = { 96, 104 } },
	capOff       = { S .. "cap_off_01.ogg", level = 58, volume = 1, pitch = { 96, 104 } },

	 
	dryer        = { S .. "dryer_soft_loop_01.wav", level = 62, volume = 1, pitch = { 100, 100 }, loop = true },
	latch        = { S .. "dryer_latch_01.ogg", S .. "dryer_latch_02.ogg", level = 60, volume = 1, pitch = { 97, 103 } },
	doorOpen     = { S .. "door_open_02.ogg", level = 64, volume = 1, pitch = { 96, 104 } },
	doorClose    = { S .. "door_close_01.ogg", level = 68, volume = 1, pitch = { 96, 104 } },
	traySlide    = { S .. "tray_slide_01.ogg", level = 60, volume = 1, pitch = { 96, 104 } },
	knob         = { S .. "dryer_knob_01.ogg", level = 58, volume = 1, pitch = { 98, 102 } },
	dry          = { S .. "dryer_ding_01.ogg", level = 70, volume = 0.9, pitch = { 100, 100 } },

	 
	beep         = { S .. "scale_beep_02.ogg", level = 62, volume = 0.7, pitch = { 100, 100 } },
	jarSet       = { S .. "jar_set_01.ogg", level = 60, volume = 1, pitch = { 96, 104 } },
	lidOff       = { S .. "jar_lid_off_01.ogg", level = 58, volume = 1, pitch = { 97, 103 } },
	lidOn        = { S .. "jar_lid_on_01.ogg", level = 58, volume = 1, pitch = { 97, 103 } },
	shake        = { S .. "jar_shake_01.ogg", level = 64, volume = 1, pitch = { 97, 103 } },

	 
	motorStart   = { S .. "press_start_01.ogg", level = 66, volume = 0.7, pitch = { 100, 100 } },
	motor        = { S .. "press_motor_loop_01.wav", level = 64, volume = 0.45, pitch = { 100, 100 }, loop = true },
	motorStop    = { S .. "press_stop_01.ogg", level = 66, volume = 0.8, pitch = { 100, 100 } },
	stamp        = { S .. "press_stamp_a_02.ogg", S .. "press_stamp_b_02.ogg", S .. "press_stamp_c_02.ogg", level = 75, volume = 1, pitch = { 97, 103 } },
	dose         = { S .. "press_dose_01.ogg", S .. "press_dose_02.ogg", level = 58, volume = 1, pitch = { 98, 102 } },
	pillsTray    = { S .. "pills_tray_01.ogg", S .. "pills_tray_02.ogg", S .. "pills_tray_03.ogg", level = 56, volume = 1, pitch = { 95, 105 } },
	pressDone    = { S .. "press_done_01.ogg", level = 72, volume = 0.9, pitch = { 100, 100 } },
	zipOpen      = { S .. "bag_zip_open_01.ogg", level = 56, volume = 1, pitch = { 96, 104 } },
	bagFill      = { S .. "bag_fill_01.ogg", level = 58, volume = 1, pitch = { 96, 104 } },
	zipClose     = { S .. "bag_zip_close_01.ogg", level = 56, volume = 1, pitch = { 96, 104 } },

	 
	outTray      = { S .. "out_tray_01.ogg", level = 62, volume = 0.7, pitch = { 96, 104 } },
	outJar       = { S .. "out_jar_01.ogg", level = 60, volume = 1, pitch = { 96, 104 } },
	outBag       = { S .. "out_bag_01.ogg", level = 56, volume = 1, pitch = { 95, 105 } },

	 
	wear         = { S .. "wear_01.ogg", level = 60, volume = 1, pitch = { 97, 103 } },
	swallow      = { S .. "swallow_01.ogg", level = 55, volume = 1, pitch = { 97, 103 } },
	clamp        = { S .. "clamp_01.ogg", level = 66, volume = 1, pitch = { 96, 104 } },    
	smash        = { S .. "smash_02.ogg", level = 85, volume = 1, pitch = { 96, 104 } },
}

 
 
function F.Sound(ent, key)
	local def = F.Sounds[key]
	if not def or def.loop or not IsValid(ent) then return end

	local i = 1
	if #def > 1 then
		 
		local last = ent.mrpSndLast
		if not last then
			last = {}
			ent.mrpSndLast = last
		end

		local prev = last[key]
		i = math.random(1, #def - (prev and 1 or 0))
		if prev and i >= prev then i = i + 1 end
		last[key] = i
	end

	local lo, hi = def.pitch[1], def.pitch[2]
	ent:EmitSound(def[i], F.SoundLevel(def.level), lo == hi and lo or math.random(lo, hi), F.SoundVolume(def.volume))
	return def[i]
end

 
 
 
function F.SoundLevel(level)
	return math.Clamp(math.floor(level + F.Num("sound_range") + 0.5), 40, 120)
end

function F.SoundVolume(volume)
	return math.Clamp((volume or 1) * F.Num("sound_volume") / 100, 0, 1)
end

 
 
function F.SoundReach() return F.Num("sound_reach") end

