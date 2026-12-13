-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/smg/weapon_sm_mpapa7.all.lua
 
 
 

 
 
sound.Add({
    name =           "wfoly_plr_sm_mpapa7_raise_first_01",
    channel =        CHAN_WPNFOLEY +1,
    volume =         1,
    sound = {"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_raise_first_lift.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sm_mpapa7_raise_first_02",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_raise_first_charge.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sm_mpapa7_raise_first_03",
    channel =        CHAN_WPNFOLEY +3,
    volume =         1,
    sound = {"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_raise_first_end.ogg"}              
})

 
sound.Add({
	name = "weap_mpapa7_fire_plr_lfe",
	channel = CHAN_WEAPON +1,
	level = 140,
	volume = 1,
	pitch = {80,110},
	sound = 
		"^weapons/mpapa7/weap_mpapa7_fire_plr_01_wav.ogg",
		
})
 
sound.Add({
	name = "weap_mpapa7_fire_plr_sup",
	channel = CHAN_WEAPON,
	volume = 1,
	pitch = {80,110},
	sound = {
		"weapons/mpapa7/weap_mpapa7_sup_fire_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_mpapa7_selector_off",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/selector/weap_mpapa7_selector_off.ogg",
		}
})
sound.Add({
	name = "weap_mpapa7_disconnector_plr",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/mpapa7/weap_golf21_disconnector_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_mpapa7_fire_first_plr",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/mpapa7/weap_mpapa7_fire_first_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_mpapa7_selector_on",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/selector/weap_mpapa7_selector_on.ogg",
		}
})
 
sound.Add({
	name = "weap_mpapa7_sup_fire_plr_lfe",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/mpapa7/weap_mpapa7_sup_fire_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_sm_mpapa7_ads_down",
	channel = CHAN_WPNFOLEY + 10,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/weap_sm_mpapa7_ads_down.ogg",
		}
})
 
sound.Add({
	name = "weap_sm_mpapa7_ads_up",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/weap_sm_mpapa7_ads_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_drop_01",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_drop.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_drop_quick_01",
	channel = CHAN_WPNFOLEY + 3,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_drop_quick.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_gun_butt_hit_01_01",
	channel = CHAN_WPNFOLEY + 4,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_gun_butt_hit_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_gun_butt_hit_02_01",
	channel = CHAN_WPNFOLEY + 5,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_gun_butt_hit_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_hybrid_scope_side_off",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_mpapa7_hybrid_side_off.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_hybrid_scope_side_on",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_mpapa7_hybrid_side_on.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_hybrid_scope_snap_closed",
	channel = CHAN_WPNFOLEY + 8,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_ar_falpha_hybrid_scope_snap_closed.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_hybrid_scope_snap_open",
	channel = CHAN_WPNFOLEY + 9,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_ar_falpha_hybrid_scope_snap_open.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_hybrid_scope_top_in",
	channel = CHAN_WPNFOLEY + 10,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_mpapa7_hybrid_top_in.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_hybrid_scope_top_out",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/hybrid_scope/wfoly_plr_sm_mpapa7_hybrid_top_out.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_inspect_01",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_sm_mpapa7_inspect_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_inspect_02",
	channel = CHAN_WPNFOLEY + 3,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_sm_mpapa7_inspect_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_inspect_03",
	channel = CHAN_WPNFOLEY + 4,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_sm_mpapa7_inspect_03.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_inspect_04",
	channel = CHAN_WPNFOLEY + 5,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_sm_mpapa7_inspect_04.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_inspect_05",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_sm_mpapa7_inspect_05.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_raise_01",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_raise_quick_01",
	channel = CHAN_WPNFOLEY + 8,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_raise_quick.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_01",
	channel = CHAN_WPNFOLEY + 9,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_02",
	channel = CHAN_WPNFOLEY + 10,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_mag_release.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_03",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_04",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_05",
	channel = CHAN_WPNFOLEY + 3,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_055",
	channel = CHAN_WPNFOLEY + 4,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_06",
	channel = CHAN_WPNFOLEY + 5,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_01",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_02",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_03",
	channel = CHAN_WPNFOLEY + 8,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_035",
	channel = CHAN_WPNFOLEY + 9,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_04",
	channel = CHAN_WPNFOLEY + 10,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_05",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_bolt_release.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_06",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 3,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 4,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 5,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_035",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_bolt_release.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 8,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 9,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 10,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_045",
	channel = CHAN_WPNFOLEY + 3,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_05",
	channel = CHAN_WPNFOLEY + 4,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_bolt_release.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_06",
	channel = CHAN_WPNFOLEY + 5,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_fast_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_xmag_01",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_xmag_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_xmag_02",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_xmag_03",
	channel = CHAN_WPNFOLEY + 8,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_xmag_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_xmag_04",
	channel = CHAN_WPNFOLEY + 9,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_xmag_045",
	channel = CHAN_WPNFOLEY + 10,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_xmag_05",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_xmag_bolt_release.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_empty_xmag_06",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_empty_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_01",
	channel = CHAN_WPNFOLEY + 3,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_02",
	channel = CHAN_WPNFOLEY + 4,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_03",
	channel = CHAN_WPNFOLEY + 5,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_035",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_04",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 8,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_xmag_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 9,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 10,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_xmag_035",
	channel = CHAN_WPNFOLEY + 1,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 2,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_fast_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_xmag_01",
	channel = CHAN_WPNFOLEY + 3,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_xmag_lift.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_xmag_02",
	channel = CHAN_WPNFOLEY + 4,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_xmag_03",
	channel = CHAN_WPNFOLEY + 5,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_xmag_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_xmag_04",
	channel = CHAN_WPNFOLEY + 6,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_xmag_045",
	channel = CHAN_WPNFOLEY + 7,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sm_mpapa7_reload_xmag_05",
	channel = CHAN_WPNFOLEY + 8,

	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mpapa7/wfoly_plr_sm_mpapa7_reload_xmag_end.ogg",
		}
})

