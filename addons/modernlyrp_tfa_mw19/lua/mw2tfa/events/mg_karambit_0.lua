-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_karambit.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_karambit", {
	["draw"] = {{0.23529, "iw9_knife_raise_01"}, {0.70588, "Viewmodel.Small"}},
	["draw_first"] = {{0.06061, "iw9_knife_pullout_01"}, {0.39394, "Viewmodel.Medium"}},
	["holster"] = {{0.8, "Viewmodel.Small"}},
	["inspect"] = {{0.00962, "wpn_cc_karambit_inspect_start_01"}, {0.13462, "wpn_cc_karambit_inspect_start_02"}, {0.27244, "wpn_cc_karambit_inspect_start_03"}, {0.35256, "wpn_cc_karambit_inspect_start_04"}, {0.375, "wpn_cc_karambit_inspect_middle_01"}, {0.58333, "wpn_cc_karambit_inspect_middle_02"}, {0.64744, "wpn_cc_karambit_inspect_end_01"}, {0.72436, "wpn_cc_karambit_inspect_end_02"}, {0.80128, "wpn_cc_karambit_inspect_end_03"}, {0.90705, "wpn_cc_karambit_inspect_end_04"}},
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

