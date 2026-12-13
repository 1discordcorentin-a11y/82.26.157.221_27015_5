-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_tac_knife.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_tac_knife", {
	["draw"] = {{0.23529, "iw9_knife_raise_01"}, {0.70588, "Viewmodel.Small"}},
	["draw_first"] = {{0.05714, "iw9_knife_pullout_01"}, {0.37143, "Viewmodel.Medium"}},
	["holster"] = {{0.8, "Viewmodel.Small"}},
	["inspect"] = {{0.00377, "iw9_weap_knife_inspect_01a"}, {0.06038, "iw9_weap_knife_inspect_01b"}, {0.09434, "Viewmodel.Small"}, {0.09434, "iw9_weap_knife_inspect_01c"}, {0.1283, "iw9_weap_knife_inspect_01d"}, {0.18868, "iw9_weap_knife_inspect_02a"}, {0.20377, "Viewmodel.Small"}, {0.24151, "Viewmodel.Small"}, {0.26792, "iw9_weap_knife_inspect_02b"}, {0.29811, "Viewmodel.Small"}, {0.33208, "iw9_weap_knife_inspect_03a"}, {0.38113, "Viewmodel.Small"}, {0.39245, "iw9_weap_knife_inspect_03b"}, {0.44151, "Viewmodel.Small"}, {0.44906, "iw9_weap_knife_inspect_04a"}, {0.55094, "iw9_weap_knife_inspect_04b"}, {0.71321, "iw9_weap_knife_inspect_05"}, {0.81509, "iw9_weap_knife_inspect_06a"}, {0.91698, "iw9_weap_knife_inspect_06b"}},
	["melee_hit_01"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Medium"}, {0.32, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Medium"}, {0.32, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Medium"}, {0.32, "Viewmodel.Small"}},
	["melee_hit_04"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Large"}, {0.32, "Viewmodel.Small"}},
	["melee_hit_05"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Large"}, {0.32, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Medium"}, {0.32, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Medium"}, {0.32, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Medium"}, {0.32, "Viewmodel.Small"}},
	["melee_miss_04"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Large"}, {0.32, "Viewmodel.Small"}},
	["melee_miss_05"] = {{0.04, "tacknife_miss"}, {0.28, "Viewmodel.Large"}, {0.32, "Viewmodel.Small"}},
})

