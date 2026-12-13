-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/smg/weapon_sm_uzulu.all.lua
 
 
 

 
 
sound.Add({
    name =           "ps_wfoly_plr_sm_uzulu_raise_first_01",
    channel =        CHAN_WPNFOLEY +1,
    volume =         1,
    sound = {"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_start.ogg"}              
})
sound.Add({
    name =           "ps_wfoly_plr_sm_uzulu_raise_first_02",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_stock.ogg"}              
})
sound.Add({
    name =           "ps_wfoly_plr_sm_uzulu_raise_first_03",
    channel =        CHAN_WPNFOLEY +3,
    volume =         1,
    sound = {"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_extend.ogg"}              
})
sound.Add({
    name =           "ps_wfoly_plr_sm_uzulu_raise_first_04",
    channel =        CHAN_WPNFOLEY +4,
    volume =         1,
    sound = {"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_end.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sm_uzulu_raise_first_nostock_01",
    channel =        CHAN_WPNFOLEY +1,
    volume =         1,
    sound = {"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_start.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sm_uzulu_raise_first_nostock_02",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_charge_01.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sm_uzulu_raise_first_nostock_03",
    channel =        CHAN_WPNFOLEY +3,
    volume =         1,
    sound = {"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_end.ogg"}              
})
 
sound.Add({
	name = "weap_uzulu_disconnector_plr",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/uzulu/weap_uzulu_disconnector_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_uzulu_fire_first_plr",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/uzulu/weap_uzulu_prefire_plr_01.ogg",
		}
})

sound.Add({
	name = "weap_sm_uzulu_ads_down",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/weap_sm_uzulu_ads_down.ogg",
		}
})
 
sound.Add({
	name = "weap_sm_uzulu_ads_up",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/weap_sm_uzulu_ads_up.ogg",
		}
})
 
sound.Add({
	name = "weap_sm_uzulu_selector_off",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/selector/weap_sm_uzulu_selector_off.ogg",
		}
})
 
sound.Add({
	name = "weap_sm_uzulu_selector_on",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/selector/weap_sm_uzulu_selector_on.ogg",
		}
})
 
sound.Add({
	name = "weap_uzulu_fire_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {80,110},
	sound = 
		"^weapons/uzulu/weap_uzulu_fire_plr_01_wav.ogg",
		
})
 
sound.Add({
	name = "weap_uzulu_sub_fire_plr",
	channel = CHAN_WEAPON,
	volume = 1,
	pitch = {80,110},
	sound = {
		"weapons/uzulu/weap_uzulu1911_fire_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_uzulu_sup_fire_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/uzulu/weap_uzulu_sup_fire_plr_01.ogg",
		}
})

 
sound.Add({
	name = "wfoly_plr_sm_uzulu_drop_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_drop_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_drop_quick_01",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_drop_quick_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_hybrid_scope_side_off",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_uzulu_hybrid_scope_side_off.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_hybrid_scope_side_on",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_uzulu_hybrid_scope_side_on.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_hybrid_scope_snap_closed",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_ar_falpha_hybrid_scope_snap_closed.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_hybrid_scope_snap_open",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_ar_falpha_hybrid_scope_snap_open.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_hybrid_scope_top_in",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_uzulu_hybrid_scope_top_in.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_hybrid_scope_top_out",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_uzulu_hybrid_scope_top_out.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_idle_active_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_idle_active_idle1.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_idle_active_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_idle_active_idle2.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_idle_active_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_idle_active_idle3.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_idle_active_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_idle_active_idle4.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_inspect_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_inspect_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_inspect_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_inspect_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_inspect_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_inspect_03.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_inspect_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_inspect_04.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_inspect_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_inspect_05.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_raise_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_raise_first_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_raise_first_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_stock.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_raise_first_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_extend.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_raise_first_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_first_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_raise_quick_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_raise_quick_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_shake.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_05",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_06",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_07",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_06",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_07",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_08",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_06",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_07",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_fast_08",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_07",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_08",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_05",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_06",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_07",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_scope_fast_08",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_scope_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_06",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_07",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmag_08",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_06",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_07",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xmeg_fast_08",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xmag_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_05",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_06",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_07",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmag_08",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_07",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_empty_xxmeg_fast_08",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_empty_xxmag_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_fast_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_fast_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_fast_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_fast_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_fast_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_fast_05",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_fast_06",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmag_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmag_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmag_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmag_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmag_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmag_06",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmeg_fast_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmeg_fast_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmeg_fast_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmeg_fast_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_fast_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmeg_fast_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmeg_fast_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_fast_shake.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xmeg_fast_07",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xmag_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmag_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmag_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmag_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmag_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmag_05",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmag_06",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmeg_fast_01",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmeg_fast_02",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmeg_fast_03",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmeg_fast_04",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_fast_rattle.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmeg_fast_05",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_uzulu_reload_xxmeg_fast_06",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_uzulu/wfoly_plr_sm_uzulu_reload_xxmag_fast_end.ogg",
		}
})

