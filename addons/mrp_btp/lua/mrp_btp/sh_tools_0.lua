-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/sh_tools.lua














local B = MRP_BTP

local function strike(self, tr, heavy)
	if SERVER and B.ToolStrike then return B.ToolStrike(self, tr, heavy) end
end

local function register(class, def)
	def.Base = "mrp_outil_base"
	def.Category = "ModernlyRP"
	def.Spawnable = true
	def.AdminOnly = true
	def.OnStrike = def.OnStrike or strike
	def.Primary = def.Primary or { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none", Damage = 1 }
	def.Secondary = def.Secondary or { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none", Damage = 3 }
	weapons.Register(def, class)
end

register(B.Tools.sledge, {
	PrintName = "Masse",
	Instructions = "Clic : frapper. Clic droit : coup lourd, qui emporte un carreau voisin.",
	ViewModel = "models/weapons/tfa_nmrih/v_me_sledge.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_me_sledge.mdl",
	Pack = "tfa_nmrih_sledge",
	HoldType = "melee2",
	Reach = 90,
	SwingSound = "Weapon_Melee.FireaxeLight",
	Quick = { seq = "Attack_Quick", rate = 2.1, hit = 0.25, next = 0.5 },
	Heavy = { rate = 2.4, endRate = 2.1, hit = 0.22, next = 0.55 },
})

register(B.Tools.spade, {
	PrintName = "Pelle",
	Instructions = "Clic : pelletée. Clic droit : pelletée lourde, qui creuse plus.",
	ViewModel = "models/weapons/tfa_nmrih/v_me_spade.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_me_spade.mdl",
	Pack = "tfa_nmrih_spade",
	HoldType = "melee2",
	Reach = 85,
	SwingSound = "Weapon_Melee.FireaxeLight",
	Quick = { seq = "Attack_Quick", rate = 1.7, hit = 0.38, next = 0.62 },
	Heavy = { rate = 2.4, endRate = 1.8, hit = 0.22, next = 0.6 },
})

register(B.Tools.hammer, {
	PrintName = "Marteau",
	Instructions = "Clic : frapper (aligner un parpaing, démouler).",
	ViewModel = "models/weapons/tfa_nmrih/v_tool_barricade.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_tool_barricade.mdl",
	Pack = "tfa_nmrih_bcd",
	HoldType = "melee",
	Reach = 80,
	SwingSound = "Weapon_Melee.HammerSwing",
	Quick = { seq = { "Attack_Quick_1", "Attack_Quick_2" }, rate = 1.6, hit = 0.23, next = 0.5 },
})

register(B.Tools.saw, {
	PrintName = "Disqueuse",
	Instructions = "Clic tenu : la lame tourne. Le plein se fait au ferraillage.",
	ViewModel = "models/weapons/tfa_nmrih/v_me_abrasivesaw.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_me_abrasivesaw.mdl",
	Pack = "tfa_nmrih_asaw",
	HoldType = "shotgun",
	DrawAmmo = true,
	Primary = { ClipSize = 100, DefaultClip = 100, Automatic = true, Ammo = "gasoline" },
	Motor = {
		saw = "Weapon_AbrasiveSaw.SawLoop", idle = "Weapon_AbrasiveSaw.IdleLoop",
		drain = 60 / 15, idleDrain = 60 / 120, keep = 4,
	},
})

