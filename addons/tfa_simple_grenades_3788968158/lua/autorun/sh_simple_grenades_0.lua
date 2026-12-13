-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/autorun/sh_simple_grenades.lua
 
 

local AMMO = {
	{ "ammo_m67g",    "Grenade M67" },
	{ "ammo_f1g",     "Grenade F1" },
	{ "ammo_m84g",    "Grenade assourdissante M84" },
	{ "ammo_molotov", "Cocktail Molotov" },
	{ "ammo_smoke_m18", "Fumigène", 2 },
	{ "ammo_gas_m18",   "Grenade lacrymogène", 2 },
}

for _, a in ipairs(AMMO) do
	game.AddAmmoType({ name = a[1], dmgtype = DMG_BLAST, tracer = TRACER_NONE, plydmg = 0, npcdmg = 0, force = 0, maxcarry = a[3] or 3 })
	if CLIENT then language.Add(a[1] .. "_ammo", a[2]) end
end

 
 
game.AddParticles("particles/explosion_fx_ins.pcf")
game.AddParticles("particles/explosion_fx_ins_b.pcf")
game.AddParticles("particles/weapon_fx_ins.pcf")

for _, p in ipairs({ "ins_grenade_explosion", "ins_flashbang_explosion", "ins_molotov_burst", "ins_molotov_flame" }) do
	PrecacheParticleSystem(p)
end

local function snd(name, path, chan)
	sound.Add({ name = name, channel = chan or CHAN_USER_BASE + 1, volume = 1, level = 75, pitch = 100, sound = path })
end

snd("Universal.GrenadeDraw",  "nades/smg1_draw.wav")
snd("Weapon_F1.PinPull",      "nades/f1/f1_pinpull.wav", CHAN_USER_BASE)
snd("Weapon_F1.ArmThrow",     "nades/f1/m67_throw_01.wav")
snd("Weapon_M67.PinPull",     "nades/f1/f1_pinpull.wav", CHAN_USER_BASE)
snd("Weapon_M67.ArmThrow",    "nades/f1/m67_throw_01.wav")
snd("Molotov.LighterOpen",    "nades/molotov/molotov_lighter_open.wav", CHAN_USER_BASE)
snd("Molotov.LighterStrike",  "nades/molotov/molotov_lighter_strike.wav")
snd("Molotov.Ignite",         "nades/molotov/molotov_ignite.wav")
snd("Molotov.LighterClose",   "nades/molotov/molotov_lighter_close.wav")

 
 
 
SimpleGrenades = SimpleGrenades or {}
SimpleGrenades.Clouds = {
	smoke = {
		fuse = 1.5,           
		duration = 40,        
		linger = 8,           
		radius = 250,         
		grow = 6,             
		color = { 235, 235, 232 }, alpha = 245,
		opaque = true,        
	},
	gas = {
		fuse = 1.5,
		duration = 35,
		linger = 6,
		radius = 310,         
		grow = 5,
		color = { 222, 214, 140 }, alpha = 70,
		opaque = false,
	},
}

