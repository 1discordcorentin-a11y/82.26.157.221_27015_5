-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/sh_sounds.lua



















MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

local DIR = "modernlyrp/heist/"

local function files(base, n)
	if n == 1 then return DIR .. base .. "_01.ogg" end

	local out = {}
	for i = 1, n do out[i] = ("%s%s_%02d.ogg"):format(DIR, base, i) end
	return out
end






local SOUNDS = {
	 
	GlassHit       = { "glass_hit", 2,       75, 1.0,  { 95, 105 } },
	GlassShatter   = { "glass_shatter", 1,   90, 1.0,  { 95, 103 } },
	GlassCutDone   = { "glass_cut_done", 1,  60, 0.9,  100 },
	GlassCutMiss   = { "glass_cut_miss", 1,  65, 0.9,  { 95, 105 } },
	JewelGrab      = { "jewel_grab", 2,      60, 0.8,  { 95, 108 } },
	ShutterDown    = { "shutter_down", 1,    80, 1.0,  100 },
	LaserCut       = { "laser_cut", 1,       60, 0.7,  { 97, 103 } },
	LaserTouch     = { "laser_touch", 1,     70, 0.9,  100 },
	PanicPress     = { "panic_press", 1,     55, 0.8,  100 },
	InkBurst       = { "ink_burst", 1,       80, 1.0,  100 },
	CameraBreak    = { "camera_break", 1,    75, 1.0,  { 95, 105 } },

	 
	HackOk         = { "hack_ok", 1,         60, 0.7,  100 },
	HackFail       = { "hack_fail", 1,       65, 0.8,  100 },
	HackDone       = { "hack_done", 1,       70, 0.9,  100 },
	KeypadUnlock   = { "keypad_unlock", 1,   70, 1.0,  100 },
	DeviceFry      = { "device_fry", 1,      70, 0.9,  { 95, 105 } },

	 
	BreakerOff     = { "breaker_off", 1,     80, 1.0,  100 },
	PowerRestore   = { "power_restore", 1,   80, 1.0,  100 },
	DrillJam       = { "drill_jam", 1,       80, 1.0,  100 },
	DrillRestart   = { "drill_restart", 1,   80, 1.0,  100 },
	DrillFall      = { "drill_fall", 1,      85, 1.0,  100 },
	VaultWheel     = { "vault_wheel", 1,     80, 1.0,  100 },
	VaultOpen      = { "vault_open", 1,      85, 1.0,  100 },
	CashGrab       = { "cash_grab", 2,       60, 0.8,  { 95, 108 } },
	GoldGrab       = { "gold_grab", 3,       65, 0.9,  { 95, 105 } },
	CashCount      = { "cash_count", 1,      60, 0.8,  100 },

	 
	BagZip         = { "bag_zip", 1,         60, 0.8,  { 95, 105 } },
	BagDrop        = { "bag_drop", 2,        65, 0.9,  { 95, 105 } },
	MaskOn         = { "mask_on", 1,         55, 0.8,  100 },
	MaskOff        = { "mask_off", 1,        55, 0.8,  100 },
	PageTurn       = { "page_turn", 2,       50, 0.6,  { 95, 105 } },
	BookOpen       = { "book_open", 1,       50, 0.7,  100 },
	BookClose      = { "book_close", 1,      50, 0.7,  100 },
}

for name, d in pairs(SOUNDS) do
	sound.Add({
		name = "MRPHeist." .. name,
		channel = CHAN_AUTO,
		level = d[3],
		volume = d[4],
		pitch = d[5],
		sound = files(d[1], d[2]),
	})
end

 
H.SoundLoops = {
	glassCut      = { DIR .. "glass_cut_loop_01.wav",      65, 0.8 },
	laserHum      = { DIR .. "laser_hum_loop_01.wav",      60, 0.35 },
	jewelrySiren  = { DIR .. "jewelry_siren_loop_01.wav",  100, 1.0 },
	bankAlarm     = { DIR .. "bank_alarm_loop_01.wav",     100, 1.0 },
	drill         = { DIR .. "drill_loop_01.wav",          80, 0.8 },
	drillGrind    = { DIR .. "drill_grind_loop_01.wav",    75, 0.55 },
}

 
 
 
function H.LoopSound(ent, key)
	local def = H.SoundLoops[key]
	if not (def and IsValid(ent)) then return nil end

	local snd = CreateSound(ent, def[1])
	snd:SetSoundLevel(def[2])

	return snd, def[3]
end

