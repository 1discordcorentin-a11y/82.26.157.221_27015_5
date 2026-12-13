-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_delta.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_delta"
SWEP.ClassName = "mg_delta"

PrecacheParticleSystem("mwb_muzzle_sr_1")
PrecacheParticleSystem("AC_muzzle_shotgun_db")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("mwb_shell_eject")
PrecacheParticleSystem("AC_muzzle_minigun_smoke_barrel")
 


SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30,
        Events = {
        {Time = 0, Callback = function(self) self:EnableGrip() end},
        {Time = 0, Callback = function(self) self:EnableGrip2() end},
    }
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.7,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_raise_01")) end},
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.8,
        Fps = 30,
        Events = {
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_drop_01")) end},
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_raise_first_02")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_raise_first_01")) end},
            {Time = 0.9, Callback = function(self) self:EnableGrip() end},
            {Time = 1.033, Callback = function(self) self:EnableGrip() end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_raise_first_03")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
        }
    },

    ["Reload_Xmag"] = {
        Sequences = {"reload_xmag"},
        Length = 3.25,
        MagLength = 2.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.6, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_xmag_02")) end},
            {Time = 0.867, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_xmag_03")) end},
            {Time = 0.233, Callback = function(self) self:DisableGrip() end},
            {Time = 0.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_xmag_01")) end},
            {Time = 2.667, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_xmag_06")) end},
            {Time = 1.567, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_xmag_04")) end},
            {Time = 1.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_xmag_05")) end},
            {Time = 2.367, Callback = function(self) self:EnableGrip() end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 2.633, Callback = function(self) self:EnableGrip() end},
            {Time = 2.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_xmag_055")) end},
        
        }
    },

    ["Reload_Xmag_Fast"] = {
        Sequences = {"reload_xmag_fast"},
        Length = 2.1,
        MagLength = 1.56,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.133, Callback = function(self) self:DisableGrip() end},
            {Time = 1.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_fast_xmag_045")) end},
            {Time = 1.767, Callback = function(self) self:EnableGrip() end},
            {Time = 1.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_fast_xmag_05")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_04")) end},
            {Time = 0.233, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_01")) end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_02")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_03")) end},
            {Time = 1.733, Callback = function(self) self:EnableGrip() end},
        
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 3.25,
        MagLength = 2.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.233, Callback = function(self) self:DisableGrip() end},
            {Time = 2.367, Callback = function(self) self:EnableGrip() end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 1.867, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_05")) end},
            {Time = 1.6, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_04")) end},
            {Time = 2.6, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_06")) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_01")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_03")) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_02")) end},
            {Time = 2.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_055")) end},
            {Time = 2.633, Callback = function(self) self:EnableGrip() end},
        
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 2.1,
        MagLength = 1.56,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.133, Callback = function(self) self:DisableGrip() end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 1.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_fast_05")) end},
            {Time = 1.733, Callback = function(self) self:EnableGrip() end},
            {Time = 1.767, Callback = function(self) self:EnableGrip() end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_04")) end},
            {Time = 0.833, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_03")) end},
            {Time = 0.767, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_02")) end},
            {Time = 0.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_01")) end},
            {Time = 1.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_fast_045")) end},
        
        }
    },

    ["Reload_Empty_Xmag"] = {
        Sequences = {"reload_empty_xmag"},
        Length = 4.3,
        MagLength = 2.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.333, Callback = function(self) self:DisableGrip() end},
            {Time = 2.267, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_045")) end},
            {Time = 2.833, Callback = function(self) self:DisableGrip() end},
            {Time = 3.467, Callback = function(self) self:EnableGrip() end},
            {Time = 3.5, Callback = function(self) self:EnableGrip() end},
            {Time = 3.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_06")) end},
            {Time = 3.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_07")) end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_04")) end},
            {Time = 2.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_05")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_02")) end},
            {Time = 0.967, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_03")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_xmag_01")) end},
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"reload_empty_xmag_fast"},
        Length = 2.7,
        MagLength = 1.6,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_04")) end},
            {Time = 2.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_06")) end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_02")) end},
            {Time = 0.233, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_01")) end},
            {Time = 1.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_045")) end},
            {Time = 2.367, Callback = function(self) self:EnableGrip() end},
            {Time = 2.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_05")) end},
            {Time = 0.167, Callback = function(self) self:DisableGrip() end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_xmag_03")) end},
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 4.3,
        MagLength = 2.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 2.267, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_045")) end},
            {Time = 0.333, Callback = function(self) self:DisableGrip() end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_01")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_03")) end},
            {Time = 0.833, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_02")) end},
            {Time = 2.733, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_05")) end},
            {Time = 3.5, Callback = function(self) self:EnableGrip() end},
            {Time = 3.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_06")) end},
            {Time = 2.833, Callback = function(self) self:DisableGrip() end},
            {Time = 3.467, Callback = function(self) self:EnableGrip() end},
            {Time = 1.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_04")) end},
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 2.7,
        MagLength = 1.6,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.167, Callback = function(self) end},
            {Time = 0.167, Callback = function(self) end},
            {Time = 0.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_01")) end},
            {Time = 0.167, Callback = function(self) self:DisableGrip() end},
            {Time = 2.367, Callback = function(self) self:EnableGrip() end},
            {Time = 2.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_06")) end},
            {Time = 2.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_05")) end},
            {Time = 0.833, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_03")) end},
            {Time = 0.767, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_02")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_04")) end},
            {Time = 1.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_reload_empty_fast_045")) end},
        }
    },

    ["Fire"] = {
        Sequences = {"fire"},
        Fps = 60,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0, 
                Callback = function(self) 
                    self:DoParticle("MuzzleFlash", "muzzle")
                    self:DoEjection("shell_eject")
                end
            },
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Fire_Last"] = {
        Sequences = {"fire_last"},
        Fps = 60,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0, 
                Callback = function(self) 
                    self:DoParticle("MuzzleFlash", "muzzle")
                    self:DoEjection("shell_eject")
                end
            },
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.25,
        Fps = 25,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("weap_sn_delta_ads_up")) end},
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.25,
        Fps = 25,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("weap_sn_delta_ads_down")) end},
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop",  
         
        Events = {
        {Time = 0, Callback = function(self) self:EnableGrip() end},
        {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Sprint_Out"] = {
        Sequences = {"sprint_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 3.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_inspect_03")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_inspect_01")) end},
            {Time = 1.767, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_delta_inspect_02")) end},
        }
    },

    ["Jog_Out"] = {
        Sequences = {"jog_out"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Jump"] = {
        Sequences = {"jump"},
        Fps = 15,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Land"] = {
        Sequences = {"jump_land"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },


    ["Melee"] = {
        Sequences = {"melee_miss_01", "melee_miss_02", "melee_miss_03"},
        Length = 0.6,  

        Size = 15,
        Range = 40,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Miss_Medium")) end},
            {Time = 0.8, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Melee_Hit"] = {
        Sequences = {"melee_hit_01", "melee_hit_02", "melee_hit_03"},
        Length = 0.3,  

        Damage = 45,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Flesh_Medium")) end},
            {Time = 0.8, Callback = function(self) self:EnableGrip() end},
        }
    },

    
    ["Super_Sprint_In"] = {
        Sequences = {"super_sprint_in"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
         
    },

    ["Super_Sprint_Loop"] = {
        Sequences = {"super_sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop",  
         
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Super_Sprint_Out"] = {
        Sequences = {"super_sprint_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },
}
 
 


function SWEP:doSuppressorStats()
    self.Primary.Sound = Sound("weap_delta_fire_plr_sup")
    self.Reverb = {
        RoomScale = 50000,
        Sounds = {
            Outside = {
                Layer = Sound("Atmo_Sniper_Sup.Outside"),
                Reflection = Sound("Reflection_Sniper.Outside")
            },
    
            Inside = { 
                Layer = Sound("Atmo_DMR_Sup.Inside"),
                Reflection = Sound("Reflection_ARSUP.Inside")
            }
        }
    }
    self.ParticleEffects.MuzzleFlash = "mwb_suppressor_0"
end

SWEP.Customization = {
    {"att_perk", "attachment_vm_sn_delta_perk_soh", "att_perk_steadywalk", "attachment_vm_ar_delta_perk_fullauto", "att_perk_scopesway"}, 

    {"attachment_vm_sn_delta_receiver"}, 

    {"attachment_vm_sn_delta_stock", "attachment_vm_sn_delta_stock_short", 
    "attachment_vm_sn_delta_stock_light", "att_vm_stock_heavy01", 
    "att_vm_stock_heavy02", "att_vm_stock_light01", "att_vm_stock_medium01", "att_vm_stock_no"},

    {"attachment_vm_sn_delta_mag",  "attachment_vm_sn_delta_xmags", "attachment_vm_sn_delta_xmags2"},
   
    {"attachment_vm_sn_delta_barrel", "attachment_vm_sn_delta_barlong", 
    "attachment_vm_sn_delta_barshort"},

    {"att_muzzle", "att_vm_breacher01", "att_vm_breacher02", "att_vm_compensator01", 
    "att_vm_compensator02", "att_vm_flashhider01", "att_vm_flashhider02", 
    "att_vm_flashhider03", "att_vm_flashhider04", "att_vm_muzzlebrake01",
    "att_vm_muzzlebrake02", "att_vm_muzzlebrake03",
    "att_vm_silencer01", "att_vm_silencer02", "att_vm_silencer03",
    "att_vm_silencer04", "att_vm_silencer05", "att_vm_silencer06"}, 

    {"attachment_vm_sn_delta_irons", "att_vm_2x_west02_holo", "att_vm_2x_west02", "att_vm_reflex_02", "attachment_vm_sn_delta_scope", "attachment_vm_thermalsnpr_west01_delta_v3",
    "att_vm_minireddot01_tall", "att_vm_minireddot02_tall", "att_vm_minireddot03_tall",
    "att_vm_holo_west01", "att_vm_holo_west02", "att_vm_holo_east01", "att_vm_reflex_east01",
    "att_vm_reflex_east02_tall", "att_vm_reflex_west02_tall", "att_vm_reflex_west03",
    "att_vm_thermal_east01", "att_vm_thermal_west01", "att_vm_thermal_east01_hybrid",
    "att_vm_hybrid_west01", "att_vm_hybrid_west03", "att_vm_4x_east01_tall", "att_vm_2x_west01",
    "att_vm_4x_west01_tall", "att_vm_4x_west02_tall", "att_vm_reflex_west04"},

    {"att_laser", "attachment_vm_sn_delta_laser01", "attachment_vm_sn_delta_laser02", 
    "attachment_vm_sn_delta_laser03"},
}

 

   
 

if CLIENT then
    killicon.Add( "mg_delta", "VGUI/entities/mg_delta", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_sn_delta")
end

 
 

SWEP.Base = "mg_base" 

SWEP.PrintName = "Dragunov"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Sniper Rifles"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/vm_sn_delta.mdl") 
SWEP.WorldModel = Model("models/viper/mw/weapons/w_delta.mdl") 
SWEP.Trigger = {
    PressedSound = Sound("weap_delta_fire_first"),
    ReleasedSound = Sound("weap_delta_fire_disconnector"),
    Time = 0
}

SWEP.Slot = 3 
SWEP.HoldType = "BigGun"

SWEP.Primary.Sound = Sound("weap_delta_fire_plr")
SWEP.Primary.Ammo = "357"
SWEP.Primary.ClipSize = 10
SWEP.Primary.Automatic = false
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 297  
SWEP.CanChamberRound = true
SWEP.CanDisableAimReload = false


SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_sr_1",
    ["MuzzleFlash_DB"] = "mw_fas2_muzzleflash_slug",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
    ["Overheating"] = "AC_muzzle_pistol_smoke_barrel", 
}

SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_Sniper2.Outside"),
            Reflection = Sound("Reflection_Sniper.Outside")
        },

        Inside = { 
            Layer = Sound("Atmo_Shotgun.Inside"),
            Reflection = Sound("Reflection_Shotgun.Inside")
        }
    }
}

SWEP.Firemodes = {

    [1] = {
        Name = "Semi-Automatic",
        OnSet = function(self)
            self.Primary.Automatic = false
            return "Firemode_Semi"
        end
    },

}

SWEP.BarrelSmoke = {
    Particle = "AC_muzzle_minigun_smoke_barrel",
    Attachment = "muzzle",
    ShotTemperatureIncrease = 75,
    TemperatureThreshold = 100,  
    TemperatureCooldown = 65  
}

SWEP.Cone = {
    Hip = 1.5,  
    Ads = 0,  
    Increase = 3,  
    AdsMultiplier = 0,  
    Max = 3,  
}

SWEP.Recoil = {
    Vertical = {6, 8},  
    Horizontal = {-3, 3},  
    Shake = 3,  
    AdsMultiplier = 0.35,  
    Seed = 3584,  
}

SWEP.Bullet = {
    Damage = {101, 65},  
    EffectiveRange = 200,  
    DropOffStartRange = 30,
    Range = 350,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1.25,  
    HeadshotMultiplier = 2,
    Penetration = {
        DamageMultiplier = 1,  
        MaxCount = 3,  
        Thickness = 32,  
    }
}

SWEP.Zoom = {
    IdleSway = 0.2,
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    MovementMultiplier = 1,
    BreathingMultiplier = 1,
    Blur = {
        EyeFocusDistance = 10
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_sling",
    Angles = Angle(10,5,180),
    Pos = Vector(10,-2, -4)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, -0.09)
    },
    Idle = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, 0)
    },
    Inspection = {
        Bone = "tag_sling",
        X = {
            [0] = {Pos = Vector(0, 3, 3), Angles = Angle(40, 0, -30)},
            [1] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 20, 0)},
            [1] = {Pos = Vector(4, 0, 1.5), Angles = Angle(10, -20, 0)}
        }
    },
    
    RecoilMultiplier = 1.75,
    KickMultiplier = 3.3,
    AimKickMultiplier = 0.45
}

SWEP.Shell = "mwb_shelleject_7625x"

return MW2TFA.RegisterWeapon("mg_delta", SWEP)

