-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_holsters_data.lua


























MRP_Weapons = MRP_Weapons or {}
MRP_Weapons.Holsters = MRP_Weapons.Holsters or {}

local H = MRP_Weapons.Holsters

H.Slots = {
	dos1 = { name = "Dos (gauche)", bone = "ValveBiped.Bip01_Spine2", pos = Vector(-2.21, -4.43, 0.18), ang = Angle(-35.1, -2.9, 180), anchor = "center" },
	dos2 = { name = "Dos (droite)", bone = "ValveBiped.Bip01_Spine2", pos = Vector(-3.36, -7.18, 0.18), ang = Angle(34.9, -2.9, -0), anchor = "center" },
	cuisse = { name = "Hanche droite", bone = "ValveBiped.Bip01_Pelvis", pos = Vector(-8.05, 2.86, -4.59), ang = Angle(-8.5, -90.5, 3.2), anchor = "butt" },
	hanche = { name = "Hanche gauche", bone = "ValveBiped.Bip01_L_Thigh", pos = Vector(-3.2, 2.93, 5.09), ang = Angle(-3.3, 12.9, 96.6), anchor = "butt" },
	ceinture = { name = "Ceinture", bone = "ValveBiped.Bip01_Pelvis", pos = Vector(3.76, 1.86, 4.43), ang = Angle(0, -90, 3.2), anchor = "butt" },
}

H.Defaults = {
	mrp_police_matraque = { cat = "melee", rot = Angle(0, -90, 0), center = Vector(5.42, 0, 0.04), butt = Vector(-6.1, 0, 0.04) },
	tfa_mw19_357 = { cat = "pistol", rot = Angle(0, 0, 0), center = Vector(3.64, -1.07, 1.26), butt = Vector(-1.3, -1.07, 1.26) },
	tfa_mw19_akilo47 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(7.07, -0.88, 0.53), butt = Vector(-11.17, -0.88, 0.53) },
	tfa_mw19_alpha50 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(6.36, -0.64, -0.9), butt = Vector(-19.94, -0.64, -0.9) },
	tfa_mw19_anovember94 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(7.81, -1.82, -0.08), butt = Vector(-10.23, -1.82, -0.08) },
	tfa_mw19_augolf = { cat = "long", rot = Angle(0, 0, 0), center = Vector(-2.33, -0.09, -0.66), butt = Vector(-16.34, -0.09, -0.66) },
	tfa_mw19_beta = { cat = "long", rot = Angle(0, 0, -180), center = Vector(3.02, 0.49, -0.9), butt = Vector(-11.7, 0.49, -0.9) },
	tfa_mw19_charlie725 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(10.73, 0.09, -1.54), butt = Vector(-12.27, 0.09, -1.54) },
	tfa_mw19_deagle = { cat = "pistol", rot = Angle(0, 0, 0), center = Vector(2.7, -0.45, 1), butt = Vector(-2.6, -0.45, 1) },
	tfa_mw19_delta = { cat = "long", rot = Angle(0, 0, 0), center = Vector(3.23, -0.35, 0.11), butt = Vector(-10.49, -0.35, 0.11) },
	tfa_mw19_dpapa12 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(2.58, -8.15, 3.57), butt = Vector(-13.28, -8.15, 3.57) },
	tfa_mw19_falima = { cat = "long", rot = Angle(0, 0, 0), center = Vector(9.24, -1.22, 1.57), butt = Vector(-12.21, -1.22, 1.57) },
	tfa_mw19_falpha = { cat = "long", rot = Angle(0, 0, 0), center = Vector(3.27, -0.57, 3.47), butt = Vector(-12.46, -0.57, 3.47) },
	tfa_mw19_galima = { cat = "long", rot = Angle(0, 0, 0), center = Vector(5.82, -1.44, 0.33), butt = Vector(-9.77, -1.44, 0.33) },
	tfa_mw19_glock = { cat = "pistol", rot = Angle(0, 0, 0), center = Vector(-7.24, -0.02, 0.23), butt = Vector(-11.34, -0.02, 0.23) },
	tfa_mw19_hdromeo = { cat = "long", rot = Angle(0, 0, 0), center = Vector(4.54, -0.69, -0.34), butt = Vector(-21.81, -0.69, -0.34) },
	tfa_mw19_kilo121 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(3.25, -0.09, -2.25), butt = Vector(-19.86, -0.09, -2.25) },
	tfa_mw19_kilo98 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(11.62, -1.08, -0.55), butt = Vector(-10.89, -1.08, -0.55) },
	tfa_mw19_m1911 = { cat = "pistol", rot = Angle(0, 0, 0), center = Vector(2.11, -0.13, 0.81), butt = Vector(-2.24, -0.13, 0.81) },
	tfa_mw19_m9 = { cat = "pistol", rot = Angle(0, 0, 0), center = Vector(-6.4, 0.04, 0.6), butt = Vector(-10.86, 0.04, 0.6) },
	tfa_mw19_makarov = { cat = "pistol", rot = Angle(0, 0, 0), center = Vector(1.48, -0.56, 0.69), butt = Vector(-1.83, -0.56, 0.69) },
	tfa_mw19_mcharlie = { cat = "long", rot = Angle(0, 0, 0), center = Vector(5.21, -0.66, 2.5), butt = Vector(-9.72, -0.66, 2.5) },
	tfa_mw19_mgolf34 = { cat = "long", rot = Angle(0, 0, -90), center = Vector(4.21, -0.14, -1.26), butt = Vector(-19.78, -0.14, -1.26) },
	tfa_mw19_mgolf36 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(-2.02, -0, -0.78), butt = Vector(-19.92, -0, -0.78) },
	tfa_mw19_mike14 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(10.27, -0.82, 0.82), butt = Vector(-7.56, -0.82, 0.82) },
	tfa_mw19_mike4 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(5.5, -0.69, 1.41), butt = Vector(-10.23, -0.69, 1.41) },
	tfa_mw19_mkilo3 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(-0.51, 0.83, -0.78), butt = Vector(-20, 0.83, -0.78) },
	tfa_mw19_mpapa5 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(2.8, -0.27, 0.53), butt = Vector(-11.05, -0.27, 0.53) },
	tfa_mw19_mpapa7 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(-1.65, -0.46, 0.14), butt = Vector(-12.85, -0.46, 0.14) },
	tfa_mw19_oscar12 = { cat = "long", rot = Angle(0, 0, 90), center = Vector(3.96, -1.62, 1.79), butt = Vector(-9.73, -1.62, 1.79) },
	tfa_mw19_p320 = { cat = "pistol", rot = Angle(0, 0, 0), center = Vector(2.34, -0.93, 1.03), butt = Vector(-1.43, -0.93, 1.03) },
	tfa_mw19_papa90 = { cat = "long", rot = Angle(0, 0, -180), center = Vector(-1.6, 0.6, -1.59), butt = Vector(-11.39, 0.6, -1.59) },
	tfa_mw19_pkilo = { cat = "long", rot = Angle(0, 0, 0), center = Vector(1.69, -0.85, -2.33), butt = Vector(-24.25, -0.85, -2.33) },
	tfa_mw19_romeo870 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(6.56, -5.98, -1.47), butt = Vector(-10.32, -5.98, -1.47) },
	tfa_mw19_sbeta = { cat = "long", rot = Angle(0, 0, 0), center = Vector(7.08, -3.7, -0.61), butt = Vector(-11.27, -3.7, -0.61) },
	tfa_mw19_scharlie = { cat = "long", rot = Angle(0, 0, 0), center = Vector(6.86, -0.55, 2.44), butt = Vector(-10.11, -0.55, 2.44) },
	tfa_mw19_secho = { cat = "long", rot = Angle(0, 0, 0), center = Vector(1.77, -0.41, 1.2), butt = Vector(-9.51, -0.41, 1.2) },
	tfa_mw19_sierra552 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(2.59, -3.2, 0.05), butt = Vector(-11.42, -3.2, 0.05) },
	tfa_mw19_uzulu = { cat = "long", rot = Angle(0, 0, 0), center = Vector(-2.13, -1.83, 1.13), butt = Vector(-15.3, -1.83, 1.13) },
	tfa_mw19_victor = { cat = "long", rot = Angle(0, 0, 0), center = Vector(0.7, -0.24, -1.72), butt = Vector(-10.15, -0.24, -1.72) },
	tfa_mw19_xmike109 = { cat = "long", rot = Angle(0, 0, 0), center = Vector(4.08, -0.62, -1.99), butt = Vector(-20.01, -0.62, -1.99) },
	tfa_nmrih_asaw = { cat = "big", rot = Angle(0, 0, 0), center = Vector(14.74, 0.86, 3.48), butt = Vector(-0.98, 0.86, 3.48), off = true },
	tfa_nmrih_bat = { cat = "big", rot = Angle(0, 90, 90), center = Vector(5.32, 0, 0), butt = Vector(-9.72, 0, 0) },
	tfa_nmrih_bcd = { cat = "melee", rot = Angle(-90, -180, 0), center = Vector(4.08, 0.07, 0.03), butt = Vector(-2.95, 0.07, 0.03) },
	tfa_nmrih_chainsaw = { cat = "big", rot = Angle(0, 0, 0), center = Vector(22.77, 1.68, -0.62), butt = Vector(3.61, 1.68, -0.62), off = true },
	tfa_nmrih_cleaver = { cat = "melee", rot = Angle(-90, -180, 0), center = Vector(5.7, -1.04, 4.21), butt = Vector(-1.31, -1.04, 4.21) },
	tfa_nmrih_crowbar = { cat = "big", rot = Angle(-90, 0, 0), center = Vector(1.7, 0, 0.79), butt = Vector(-13.42, 0, 0.79) },
	tfa_nmrih_etool = { cat = "big", rot = Angle(0, 90, 90), center = Vector(3.08, -0.89, 2.06), butt = Vector(-11.57, -0.89, 2.06) },
	tfa_nmrih_fireaxe = { cat = "big", rot = Angle(-90, -180, 0), center = Vector(0.13, -0, 0.04), butt = Vector(-15.26, -0, 0.04) },
	tfa_nmrih_fubar = { cat = "big", rot = Angle(-90, -180, 0), center = Vector(4.2, -1.03, 4.11), butt = Vector(-15.36, -1.03, 4.11) },
	tfa_nmrih_hatchet = { cat = "melee", rot = Angle(-90, -180, 0), center = Vector(0.1, -0, 2.26), butt = Vector(-9.09, -0, 2.26) },
	tfa_nmrih_kknife = { cat = "melee", rot = Angle(0, 90, 90), center = Vector(5.88, 0.81, -2.3), butt = Vector(-1.46, 0.81, -2.3) },
	tfa_nmrih_lpipe = { cat = "melee", rot = Angle(-90, -180, 0), center = Vector(0, -0, 0.57), butt = Vector(-12.91, -0, 0.57) },
	tfa_nmrih_machete = { cat = "melee", rot = Angle(0, -90, 0), center = Vector(11.37, -0.7, 3.29), butt = Vector(-1.61, -0.7, 3.29) },
	tfa_nmrih_pickaxe = { cat = "big", rot = Angle(-90, -180, 0), center = Vector(6.02, -0.95, 2.89), butt = Vector(-11.2, -0.95, 2.89) },
	tfa_nmrih_sledge = { cat = "big", rot = Angle(-90, -180, 0), center = Vector(2.41, 0, -0.36), butt = Vector(-15.32, 0, -0.36) },
	tfa_nmrih_spade = { cat = "big", rot = Angle(-90, -180, 0), center = Vector(2.92, 0.02, -0.35), butt = Vector(-15.97, 0.02, -0.35) },
	tfa_nmrih_wrench = { cat = "melee", rot = Angle(-90, -180, 0), center = Vector(5.72, 0, 0.36), butt = Vector(-1.27, 0, 0.36) },
	weapon_f1gnade = { cat = "grenade", rot = Angle(0, -90, 90), center = Vector(0.49, -0.01, -0.35), butt = Vector(-3.04, -0.01, -0.35) },
	weapon_gasnade = { cat = "grenade", rot = Angle(-90, 0, 0), center = Vector(0.63, 0, -0.04), butt = Vector(-3.14, 0, -0.04) },
	weapon_m67gnade = { cat = "grenade", rot = Angle(0, 90, 90), center = Vector(0.37, -0.01, 0.01), butt = Vector(-1.85, -0.01, 0.01) },
	weapon_m84nade = { cat = "grenade", rot = Angle(0, -90, 90), center = Vector(0.7, 0.33, -0.34), butt = Vector(-2.95, 0.33, -0.34) },
	weapon_molotovgnade = { cat = "grenade", rot = Angle(0, 90, 90), center = Vector(0.56, 0.01, -0.43), butt = Vector(-5.32, 0.01, -0.43) },
	weapon_smokenade = { cat = "grenade", rot = Angle(-90, 0, 0), center = Vector(0.63, 0, -0.04), butt = Vector(-3.14, 0, -0.04) },
}

