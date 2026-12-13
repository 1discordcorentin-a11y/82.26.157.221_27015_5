-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/shotgun/weapon_sh_romeo870.all.lua
 
 
 

 
 
sound.Add({
    name =           "wfoly_plr_sh_romeo870_raise_first_01",
    channel =        CHAN_WPNFOLEY +1,
    volume =         1,
    sound = {"reloads/iw8_romeo870/wfoly_sh_romeo870_raise_first_lift.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sh_romeo870_raise_first_02",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"reloads/iw8_romeo870/wfoly_sh_romeo870_raise_first_chamber_e.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sh_romeo870_raise_first_03",
    channel =        CHAN_WPNFOLEY +3,
    volume =         1,
    sound = {"reloads/iw8_romeo870/wfoly_sh_romeo870_raise_first_shoulder.ogg"}              
})
 
sound.Add({
	name = "mount_enter_side_romeo870_vestlight_plr",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/mount/mount_enter_side_romeo870_vestlight_plr.ogg",
		}
})
 
sound.Add({
	name = "mount_enter_top_romeo870_vestlight_plr",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/mount/mount_enter_top_romeo870_vestlight_plr.ogg",
		}
})
 
sound.Add({
	name = "mount_exit_side_romeo870_vestlight_plr",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/mount/mount_exit_side_romeo870_vestlight_plr.ogg",
		}
})
 
sound.Add({
	name = "mount_exit_top_romeo870_vestlight_plr",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/mount/mount_exit_top_romeo870_vestlight_plr.ogg",
		}
})
 
sound.Add({
	name = "weap_romeo870_fire_plr_lfe",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {80,100},
	sound = 
		"^weapons/romeo870/weap_romeo870_fire_plr_01_wav.ogg",
		
})
 
sound.Add({
	name = "weap_romeo870_sup_plr_lfe",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = 
		"^weapons/romeo870/weap_romeo870_sup_plr_01_wav.ogg",
		
})
 
sound.Add({
	name = "weap_sh_romeo870_ads_down",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_dpapa12/wfoly_sh_dpapa12_ads_down.ogg",
		}
})
 
sound.Add({
	name = "weap_sh_romeo870_ads_up",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_dpapa12/wfoly_sh_dpapa12_ads_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_drop_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_drop.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_drop_quick_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_drop_quick.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_raise_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_raise_quick_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_raise_quick_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_raise_quick_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_raise_quick_shoulder.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_rechamber_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_rechamber_v2_01a.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_rechamber_v2_01b.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_rechamber_v2_01c.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_rechamber_015",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_rechamber_v2_02a.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_rechamber_v2_02b.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_rechamber_v2_02c.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_rechamber_v2_02d.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_01",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_empty_start_open_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_02",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_empty_start_twist.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_03",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_empty_start_sideload_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_04",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_empty_start_close_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_05",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_empty_start_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_06",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_empty_start_underload_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_ads_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_empty_start_fast_open_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_ads_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_empty_start_fast_twist.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_ads_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_empty_start_fast_sideload_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_ads_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_empty_start_fast_close.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_empty_start_ads_05",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_empty_start_fast_underload_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_end_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_end_turnover.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_end_fast_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_end_fast_twist.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_end_fast_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_end_fast_shoulder.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_loop_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_loop_loadportstart.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_loop_02",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_loop_loadportend.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_loop_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_loop_shellin_01.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_loop_shellin_02.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_loop_shellin_03.ogg",
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_loop_shellin_04.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_loop_fast_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_loop_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_start_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_start_twist.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_start_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_start_shellin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_start_fast_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_start_fast_twist.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo870_reload_start_fast_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_reload_start_fast_shellin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo871_caldb_reload_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo871_caldb_reload_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo871_caldb_reload_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_magup.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo871_caldb_reload_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo871_caldb_reload_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo871_caldb_reload_06",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_pump_foreend.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_magup.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_05",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_06",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_07",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_chamber.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo872_caldb_reload_empty_08",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_fast_pump_foreend.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_fast_magup.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_fast_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_fast_chamber.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_empty_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo874_caldb_reload_fast_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_fast_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo874_caldb_reload_fast_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo874_caldb_reload_fast_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_fast_magup.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo874_caldb_reload_fast_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_fast_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_romeo874_caldb_reload_fast_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_romeo870/wfoly_sh_romeo870_caldb_reload_fast_end.ogg",
		}
})

