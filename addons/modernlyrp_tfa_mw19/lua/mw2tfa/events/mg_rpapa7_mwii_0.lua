-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_rpapa7_mwii.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_rpapa7_mwii", {
	["ads_in"] = {{0.07143, "p30_la_rpapa7_raise_quick_hip_rattle"}},
	["ads_out"] = {{0.07143, "p30_la_rpapa7_drop_quick_hip_rattle"}},
	["draw"] = {{0, "p30_la_rpapa7_raise_hip_rattle"}, {0.55263, "Viewmodel.Medium"}},
	["draw_first"] = {{0, "p30_la_rpapa7_raise_hip_rattle"}, {0.28846, "p30_la_rpapa7_reload_fast_hip_safetyclick"}, {0.40385, "Viewmodel.Medium"}, {0.76923, "Viewmodel.Small"}},
	["holster"] = {{0, "p30_la_rpapa7_drop_hip_rattle"}},
	["inspect"] = {{0, "p30_la_rpapa7_inspect_hip_raise"}, {0.2767, "p30_la_rpapa7_inspect_hip_rotate"}, {0.78155, "p30_la_rpapa7_inspect_hip_end"}},
	["melee_hit_01"] = {{0.10256, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0.10256, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0, "p30_la_rpapa7_reload_hip_raise"}, {0.16484, "p30_la_rpapa7_reload_hip_magin"}, {0.18681, "Viewmodel.Small"}, {0.2967, "p30_la_rpapa7_reload_hip_magin2"}, {0.31868, "Viewmodel.Small"}, {0.3956, "p30_la_rpapa7_reload_hip_magin3"}, {0.45055, "Viewmodel.Medium"}, {0.49451, "p30_la_rpapa7_reload_hip_end"}, {0.68132, "p30_la_rpapa7_reload_hip_safetyclick"}, {0.73626, "Viewmodel.Medium"}},
	["reload_fast"] = {{0, "p30_la_rpapa7_reload_fast_hip_start"}, {0.20833, "Viewmodel.Small"}, {0.20833, "p30_la_rpapa7_reload_fast_hip_magin"}, {0.36111, "Viewmodel.Medium"}, {0.58333, "p30_la_rpapa7_reload_fast_hip_safetyclick"}, {0.61111, "Viewmodel.Medium"}, {0.61111, "p30_la_rpapa7_reload_fast_hip_end"}},
})

