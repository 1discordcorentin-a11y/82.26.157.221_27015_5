-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/ar/mw_sounds_ar_mike4.lua
 
 

 
sound.Add({
    name =           "mw19.mike4.fire",
    channel =        CHAN_WEAPON,
    level = 140,
    volume =         1,
    sound = "^viper/weapons/mike4/weap_mike4_fire_plr_01_wav.ogg"
})
sound.Add({
    name =           "mw19.mike4.fire.s",
    channel =        CHAN_WEAPON,
    level = 140,
    volume =         1,
    sound = "^viper/weapons/mike4/weap_mike4_sup_plr_01_wav.ogg"
})



sound.Add({
    name =           "mw19.mike4.fire.disconnector",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"viper/weapons/mike4/weap_mike4_fire_plr_disconnector_01.ogg",
             "viper/weapons/mike4/weap_mike4_fire_plr_disconnector_02.ogg",
             "viper/weapons/mike4/weap_mike4_fire_plr_disconnector_03.ogg",
             "viper/weapons/mike4/weap_mike4_fire_plr_disconnector_04.ogg",
             "viper/weapons/mike4/weap_mike4_fire_plr_disconnector_05.ogg",
             "viper/weapons/mike4/weap_mike4_fire_plr_disconnector_06.ogg"
            }              
})
sound.Add({
    name =           "mw19.mike4.fire.first",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"viper/weapons/mike4/weap_mike4_fire_dryfire_plr_01.ogg",
             "viper/weapons/mike4/weap_mike4_fire_dryfire_plr_02.ogg",
             "viper/weapons/mike4/weap_mike4_fire_dryfire_plr_03.ogg",
             "viper/weapons/mike4/weap_mike4_fire_dryfire_plr_04.ogg",
             "viper/weapons/mike4/weap_mike4_fire_dryfire_plr_05.ogg",
             "viper/weapons/mike4/weap_mike4_fire_dryfire_plr_06.ogg"
            }              
})



sound.Add({
    name =           "mw19.mike4.fire.last",
    channel =        CHAN_WPNFOLEY,
    volume =         1,
    sound = {"viper/weapons/mike4/weap_mike4_fire_last_plr_mech_01.ogg",
             "viper/weapons/mike4/weap_mike4_fire_last_plr_mech_02.ogg",
             "viper/weapons/mike4/weap_mike4_fire_last_plr_mech_03.ogg"
            }              
})



sound.Add({
    name =           "weap_ar_mike4_ads_up",
    channel =        CHAN_WPNFOLEY,
    volume =         1,
    sound = {"viper/weapons/mike4/wfoly_ar_mike4_ads_up.ogg"}              
})
sound.Add({
    name =           "weap_ar_mike4_ads_down",
    channel =        CHAN_WPNFOLEY,
    volume =         1,
    sound = {"viper/weapons/mike4/wfoly_ar_mike4_ads_down.ogg"}              
})



sound.Add({
    name =           "weap_ar_mike4_selector_off",
    channel =        CHAN_WPNFOLEY,
    volume =         1,
    sound = {"viper/weapons/mike4/weap_m4_selector_semi_on_01.ogg"}              
})
sound.Add({
    name =           "weap_ar_mike4_selector_on",
    channel =        CHAN_WPNFOLEY,
    volume =         1,
    sound = {"viper/weapons/mike4/weap_m4_selector_semi_on_03.ogg"}              
})



sound.Add({
    name =           "wfoly_ar_mike4_inspect_01",
    channel =        CHAN_WPNFOLEY +1,
    volume =         1,
    sound = {"viper/weapons/mike4/wfoly_ar_mike4_inspect_01.ogg"}              
})
sound.Add({
    name =           "wfoly_ar_mike4_inspect_02",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"viper/weapons/mike4/wfoly_ar_mike4_inspect_02.ogg"}              
})
sound.Add({
    name =           "wfoly_ar_mike4_inspect_03",
    channel =        CHAN_WPNFOLEY +3,
    volume =         1,
    sound = {"viper/weapons/mike4/wfoly_ar_mike4_inspect_03.ogg"}              
})
sound.Add({
    name =           "wfoly_ar_mike4_inspect_04",
    channel =        CHAN_WPNFOLEY +4,
    volume =         1,
    sound = {"viper/weapons/mike4/wfoly_ar_mike4_inspect_04.ogg"}              
})
sound.Add({
    name =           "wfoly_ar_mike4_inspect_05",
    channel =        CHAN_WPNFOLEY +5,
    volume =         1,
    sound = {"viper/weapons/mike4/wfoly_ar_mike4_inspect_05.ogg"}              
})



sound.Add({
    name =           "weap_mike4_raise_plr",
    channel =        CHAN_WPNFOLEY,
    volume =         1,
    sound = {"viper/weapons/mike4/wpfoly_mike4_raise_v2.ogg"}              
})
sound.Add({
    name =           "weap_mike4_drop_plr",
    channel =        CHAN_WPNFOLEY,
    volume =         1,
    sound = {"viper/weapons/mike4/wpfoly_mike4_drop_v2.ogg"}              
})



sound.Add({
    name =           "weap_mike4_raise_first_01",
    channel =        CHAN_WPNFOLEY +1,
    volume =         1,
    sound = {"viper/weapons/mike4/wpfoly_mike4_raise_first_01.ogg"}              
})
sound.Add({
    name =           "weap_mike4_raise_first_02",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"viper/weapons/mike4/wpfoly_mike4_raise_first_02.ogg"}              
})
sound.Add({
    name =           "weap_mike4_raise_first_03",
    channel =        CHAN_WPNFOLEY +3,
    volume =         1,
    sound = {"viper/weapons/mike4/wpfoly_mike4_raise_first_03.ogg"}              
})




 
sound.Add({
	name = "weap_mike4_reload_empty_chamber_plr",
	channel = CHAN_WPNFOLEY + 9,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_chamber_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_end_plr",
	channel = CHAN_WPNFOLEY + 10,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_end_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_fast_chamber_plr",
	channel = CHAN_WPNFOLEY + 1,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_fast_chamber_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_fast_end_plr",
	channel = CHAN_WPNFOLEY + 2,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_fast_end_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_fast_lift_plr",
	channel = CHAN_WPNFOLEY + 3,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_fast_lift_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_fast_magin_plr",
	channel = CHAN_WPNFOLEY + 4,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_fast_magin_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_fast_magout_plr",
	channel = CHAN_WPNFOLEY + 5,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_fast_magout_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_lift_plr",
	channel = CHAN_WPNFOLEY + 6,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_lift_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_magin_plr",
	channel = CHAN_WPNFOLEY + 7,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_magin_plr_02",
	channel = CHAN_WPNFOLEY + 8,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_empty_magout_plr",
	channel = CHAN_WPNFOLEY + 9,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_empty_magout_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_end_plr",
	channel = CHAN_WPNFOLEY + 10,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_end_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_fast_end_plr",
	channel = CHAN_WPNFOLEY + 1,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_fast_end_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_fast_lift_plr",
	channel = CHAN_WPNFOLEY + 2,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_fast_lift_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_fast_magin_plr",
	channel = CHAN_WPNFOLEY + 3,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_fast_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_fast_magin_plr_02",
	channel = CHAN_WPNFOLEY + 4,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_fast_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_fast_magout_plr",
	channel = CHAN_WPNFOLEY + 5,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_fast_magout_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_lift_plr",
	channel = CHAN_WPNFOLEY + 6,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_lift_v2.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_magin_plr",
	channel = CHAN_WPNFOLEY + 7,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_magin_plr_02",
	channel = CHAN_WPNFOLEY + 8,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "weap_mike4_reload_magout_plr",
	channel = CHAN_WPNFOLEY + 9,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_magout_v2.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_drop",
	channel = CHAN_WPNFOLEY + 10,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_drop.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_fromgrenade",
	channel = CHAN_WPNFOLEY + 1,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_fromgrenade.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_raise",
	channel = CHAN_WPNFOLEY + 2,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_01",
	channel = CHAN_WPNFOLEY + 3,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_02",
	channel = CHAN_WPNFOLEY + 4,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_open_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_03",
	channel = CHAN_WPNFOLEY + 5,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_shellout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_04",
	channel = CHAN_WPNFOLEY + 6,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_shellin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_05",
	channel = CHAN_WPNFOLEY + 7,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_close_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_06",
	channel = CHAN_WPNFOLEY + 8,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_fast_01",
	channel = CHAN_WPNFOLEY + 9,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_fast_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_fast_02",
	channel = CHAN_WPNFOLEY + 10,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_fast_open_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_fast_03",
	channel = CHAN_WPNFOLEY + 1,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_fast_shellout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_fast_04",
	channel = CHAN_WPNFOLEY + 2,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_fast_shellin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_fast_05",
	channel = CHAN_WPNFOLEY + 3,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_fast_close_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_reload_fast_06",
	channel = CHAN_WPNFOLEY + 4,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_gl_togrenade",
	channel = CHAN_WPNFOLEY + 5,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_gl_togrenade.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_inspect_01",
	channel = CHAN_WPNFOLEY + 6,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_inspect_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_inspect_02",
	channel = CHAN_WPNFOLEY + 7,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_inspect_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_inspect_03",
	channel = CHAN_WPNFOLEY + 8,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_inspect_03.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_inspect_04",
	channel = CHAN_WPNFOLEY + 9,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_inspect_04.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_inspect_05",
	channel = CHAN_WPNFOLEY + 10,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_inspect_05.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_reload_empty_xmag_in",
	channel = CHAN_WPNFOLEY + 1,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_reload_empty_xmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_reload_empty_xmag_out",
	channel = CHAN_WPNFOLEY + 2,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_reload_empty_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_reload_xmag_in",
	channel = CHAN_WPNFOLEY + 3,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wfoly_ar_mike4_reload_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_ar_mike4_reload_xmag_out",
	channel = CHAN_WPNFOLEY + 4,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"viper/weapons/mike4/wpfoly_mike4_reload_magout_v2.ogg",
		}
})
