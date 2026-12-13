-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_tool.lua


















local B = MRP_Bucheron

local function strike(self, tr)
	if SERVER and B.AxeStrike then B.AxeStrike(self, tr) end
end

weapons.Register({
	Base = "mrp_outil_base",
	PrintName = "Hachette",
	Instructions = "Clic gauche : un coup. Frappez le tronc là où ondule la zone.",
	HintPrimary = "Couper le tronc",    
	Category = "ModernlyRP",
	Spawnable = true,
	AdminOnly = true,
	MRPJobTool = "Bûcheron",    
	ViewModel = "models/weapons/tfa_nmrih/v_me_hatchet.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_me_hatchet.mdl",
	Pack = "tfa_nmrih_hatchet",
	HoldType = "melee",
	Reach = 80,
	Quick = { seq = { "Attack_Quick", "Attack_Quick2" }, rate = 1.8, hit = 0.3, next = 0.55 },
	SwingSound = "Weapon_Melee.HatchetLight",
	OnStrike = strike,
}, B.HatchetClass)

weapons.Register({
	Base = "mrp_outil_base",
	PrintName = "Hache",
	Instructions = "Clic gauche : un coup. Frappez le tronc là où ondule la zone.",
	HintPrimary = "Couper le tronc",    
	Category = "ModernlyRP",
	Spawnable = true,
	AdminOnly = true,
	MRPJobTool = "Bûcheron",    
	ViewModel = "models/weapons/tfa_nmrih/v_me_axe_fire.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_me_axe_fire.mdl",
	Pack = "tfa_nmrih_fireaxe",
	HoldType = "melee2",
	Reach = 85,
	Quick = { seq = "Attack_Quick", rate = 1.6, hit = 0.32, next = 0.6 },
	SwingSound = "Weapon_Melee.FireaxeLight",
	OnStrike = strike,
}, B.AxeClass)

weapons.Register({
	Base = "mrp_outil_base",
	PrintName = "Tronçonneuse",
	Instructions = "Clic tenu : la lame tourne. Visez le ruban qui ondule sur le tronc.",
	HintPrimary = "Tenir pour scier le tronc",    
	Category = "ModernlyRP",
	Spawnable = true,
	AdminOnly = true,
	MRPJobTool = "Bûcheron",    
	ViewModel = "models/weapons/tfa_nmrih/v_me_chainsaw.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_me_chainsaw.mdl",
	Pack = "tfa_nmrih_chainsaw",
	HoldType = "shotgun",
	DrawAmmo = true,
	Primary = { ClipSize = 100, DefaultClip = 100, Automatic = true, Ammo = B.FuelAmmo },    
	Motor = {
		saw = "Weapon_Chainsaw.SawLoop", idle = "Weapon_Chainsaw.IdleLoop",
		drain = 100 / 15, idleDrain = 100 / 120, keep = 4,
	},
}, B.ChainsawClass)

