-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_charlie725.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_charlie725", {
	["ads_in"] = {{0.3, "weap_sh_charlie725_ads_up"}},
	["ads_out"] = {{0.3, "weap_sh_charlie725_ads_down"}},
	["draw"] = {{0, "wfoly_plr_sh_charlie725_raise_01"}, {0.45833, "Viewmodel.Small"}},
	["draw_first"] = {{0.07143, "wfoly_plr_sh_charlie725_raise_first_01"}, {0.14286, "wfoly_plr_sh_charlie725_raise_first_02"}, {0.2381, "Viewmodel.Medium"}, {0.45238, "wfoly_plr_sh_charlie725_raise_first_03"}, {0.64286, "Viewmodel.Small"}},
	["holster"] = {{0, "wfoly_plr_sh_charlie725_drop_01"}, {0.58621, "Viewmodel.Small"}},
	["inspect"] = {{0.00625, "wfoly_plr_sh_charlie725_inspect_01"}, {0.28125, "wfoly_plr_sh_charlie725_inspect_02"}, {0.46875, "wfoly_plr_sh_charlie725_inspect_03"}, {0.6875, "wfoly_plr_sh_charlie725_inspect_04"}, {0.81875, "wfoly_plr_sh_charlie725_inspect_05"}},
	["inspect_scope"] = {{0.00625, "wfoly_plr_sh_charlie725_inspect_01"}, {0.28125, "wfoly_plr_sh_charlie725_inspect_02"}, {0.46875, "wfoly_plr_sh_charlie725_inspect_03"}, {0.6875, "wfoly_plr_sh_charlie725_inspect_04"}, {0.81875, "wfoly_plr_sh_charlie725_inspect_05"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0, "wfoly_plr_sh_charlie725_reload_01"}, {0.06742, "wfoly_plr_sh_charlie725_reload_02"}, {0.06742, "Viewmodel.Small"}, {0.1236, "Viewmodel.Medium"}, {0.19101, "wfoly_plr_sh_charlie725_reload_03"}, {0.42697, "wfoly_plr_sh_charlie725_reload_04"}, {0.46067, "Viewmodel.Small"}, {0.58427, "wfoly_plr_sh_charlie725_reload_05"}, {0.64045, "Viewmodel.Medium"}, {0.74157, "wfoly_plr_sh_charlie725_reload_06"}, {0.83146, "Viewmodel.Small"}},
	["reload_empty"] = {{0, "wfoly_plr_sh_charlie725_reload_empty_01"}, {0.06452, "Viewmodel.Small"}, {0.06452, "wfoly_plr_sh_charlie725_reload_empty_02"}, {0.11828, "Viewmodel.Medium"}, {0.22581, "wfoly_plr_sh_charlie725_reload_empty_03"}, {0.37634, "wfoly_plr_sh_charlie725_reload_empty_04"}, {0.48387, "Viewmodel.Small"}, {0.48387, "wfoly_plr_sh_charlie725_reload_empty_045"}, {0.64516, "Viewmodel.Medium"}, {0.64516, "wfoly_plr_sh_charlie725_reload_empty_05"}, {0.75269, "wfoly_plr_sh_charlie725_reload_empty_06"}, {0.83871, "Viewmodel.Small"}},
	["reload_empty_fast"] = {{0, "wfoly_plr_sh_charlie725_reload_empty_fast_01"}, {0.04478, "wfoly_plr_sh_charlie725_reload_empty_fast_02"}, {0.0597, "Viewmodel.Small"}, {0.1194, "Viewmodel.Medium"}, {0.23881, "wfoly_plr_sh_charlie725_reload_empty_fast_03"}, {0.46269, "wfoly_plr_sh_charlie725_reload_empty_fast_04"}, {0.49254, "Viewmodel.Small"}, {0.65672, "wfoly_plr_sh_charlie725_reload_empty_fast_05"}, {0.68657, "wfoly_plr_sh_charlie725_reload_empty_fast_06"}, {0.73134, "Viewmodel.Medium"}},
	["reload_empty_scope"] = {{0, "wfoly_plr_sh_charlie725_reload_empty_01"}, {0.06452, "Viewmodel.Small"}, {0.06452, "wfoly_plr_sh_charlie725_reload_empty_02"}, {0.11828, "Viewmodel.Medium"}, {0.22581, "wfoly_plr_sh_charlie725_reload_empty_03"}, {0.37634, "wfoly_plr_sh_charlie725_reload_empty_04"}, {0.48387, "Viewmodel.Small"}, {0.48387, "wfoly_plr_sh_charlie725_reload_empty_045"}, {0.64516, "Viewmodel.Medium"}, {0.64516, "wfoly_plr_sh_charlie725_reload_empty_05"}, {0.75269, "wfoly_plr_sh_charlie725_reload_empty_06"}, {0.83871, "Viewmodel.Small"}},
	["reload_empty_scope_fast"] = {{0, "wfoly_plr_sh_charlie725_reload_empty_fast_01"}, {0.04478, "wfoly_plr_sh_charlie725_reload_empty_fast_02"}, {0.0597, "Viewmodel.Small"}, {0.1194, "Viewmodel.Medium"}, {0.23881, "wfoly_plr_sh_charlie725_reload_empty_fast_03"}, {0.46269, "wfoly_plr_sh_charlie725_reload_empty_fast_04"}, {0.49254, "Viewmodel.Small"}, {0.65672, "wfoly_plr_sh_charlie725_reload_empty_fast_05"}, {0.68657, "wfoly_plr_sh_charlie725_reload_empty_fast_06"}, {0.73134, "Viewmodel.Medium"}},
	["reload_fast"] = {{0.04615, "wfoly_plr_sh_charlie725_reload_fast_01"}, {0.06154, "Viewmodel.Small"}, {0.06154, "wfoly_plr_sh_charlie725_reload_fast_02"}, {0.12308, "Viewmodel.Medium"}, {0.24615, "wfoly_plr_sh_charlie725_reload_fast_03"}, {0.43077, "wfoly_plr_sh_charlie725_reload_fast_04"}, {0.47692, "Viewmodel.Small"}, {0.63077, "wfoly_plr_sh_charlie725_reload_fast_05"}, {0.64615, "wfoly_plr_sh_charlie725_reload_fast_06"}, {0.72308, "Viewmodel.Medium"}},
	["reload_scope"] = {{0, "wfoly_plr_sh_charlie725_reload_01"}, {0.06742, "wfoly_plr_sh_charlie725_reload_02"}, {0.06742, "Viewmodel.Small"}, {0.1236, "Viewmodel.Medium"}, {0.19101, "wfoly_plr_sh_charlie725_reload_03"}, {0.42697, "wfoly_plr_sh_charlie725_reload_04"}, {0.46067, "Viewmodel.Small"}, {0.58427, "wfoly_plr_sh_charlie725_reload_05"}, {0.64045, "Viewmodel.Medium"}, {0.74157, "wfoly_plr_sh_charlie725_reload_06"}, {0.83146, "Viewmodel.Small"}},
	["reload_scope_fast"] = {{0.04615, "wfoly_plr_sh_charlie725_reload_fast_01"}, {0.06154, "Viewmodel.Small"}, {0.06154, "wfoly_plr_sh_charlie725_reload_fast_02"}, {0.12308, "Viewmodel.Medium"}, {0.24615, "wfoly_plr_sh_charlie725_reload_fast_03"}, {0.43077, "wfoly_plr_sh_charlie725_reload_fast_04"}, {0.47692, "Viewmodel.Small"}, {0.63077, "wfoly_plr_sh_charlie725_reload_fast_05"}, {0.64615, "wfoly_plr_sh_charlie725_reload_fast_06"}, {0.72308, "Viewmodel.Medium"}},
})

