-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_lee.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_lee"
SWEP.ClassName = "mg_lee"

PrecacheParticleSystem("AC_muzzle_shotgun")
PrecacheParticleSystem("AC_muzzle_shotgun_db")
PrecacheParticleSystem("AC_muzzle_pistol_suppressed")
PrecacheParticleSystem("AC_muzzle_pistol_ejection")
PrecacheParticleSystem("AC_muzzle_pistol_smoke_barrel")
PrecacheParticleSystem("AC_muzzle_minigun_smoke_barrel")

 
SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.85,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:LeaveSling() end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_raise_01")) end},
            {Time = 0.6, Callback = function(self) self:TouchSling() end},
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.8,
        Fps = 30,
        Events = {
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_drop_01")) end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_drop_02")) end},
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0.867, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_raise_first_03")) end},
            {Time = 0.567, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_drop_02")) end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_raise_first_01")) end},
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 3.5,
        MagLength = 2,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0.8, Callback = function(self) self:LeaveSling() end},
            {Time = 2.7, Callback = function(self) self:TouchSling() end},
            {Time = 2.8, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_06")) end},
            {Time = 2.233, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_05")) end},
            {Time = 1.0, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_03")) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_01")) end},
            {Time = 3.067, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_07")) end},
            {Time = 1.233, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_04")) end},
            {Time = 1.767, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_045")) end},
            {Time = 3.4, Callback = function(self) self:LeaveSling() end},
            {Time = 3.5, Callback = function(self) self:TouchSling() end},
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 3.75,
        MagLength = 2,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {
                Time = 0.35, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 0.8, Callback = function(self) self:LeaveSling() end},
            {Time = 2.7, Callback = function(self) self:TouchSling() end},
            {Time = 2.833, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_06")) end},
            {Time = 1.367, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_04")) end},
            {Time = 1.9, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_045")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_01")) end},
            {Time = 3.433, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_07")) end},
            {Time = 2.5, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_05")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_03")) end},
            {Time = 3.4, Callback = function(self) self:LeaveSling() end},
            {Time = 3.5, Callback = function(self) self:TouchSling() end},
        }
    },

    ["reload_fast"] = {
        Sequences = {"reload_fast"},
        Length = 2.5,
        MagLength = 1.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0, Callback = function(self)  end},
            {Time = 0, Callback = function(self)  end},
            {Time = 0.367, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_fast_02")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_fast_03")) end},
            {Time = 0.167, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_fast_01")) end},
            {Time = 2.4, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_fast_06")) end},
            {Time = 2.1, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_fast_04")) end},
            {Time = 2.167, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_fast_05")) end},
            {Time = 1.333, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_fast_035")) end},
            {Time = 2.3, Callback = function(self) self:LeaveSling() end},
            {Time = 2.35, Callback = function(self) self:TouchSling() end},
        }
    },

    ["reload_empty_fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 2.7,
        MagLength = 1.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0, Callback = function(self) end},
            {
                Time = 0.35, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 0.8, Callback = function(self) self:LeaveSling() end},
            {Time = 2.7, Callback = function(self) self:TouchSling() end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_fast_02")) end},
            {Time = 1.567, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_fast_035")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_fast_01")) end},
            {Time = 1.167, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_fast_03")) end},
            {Time = 1.833, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_fast_04")) end},
            {Time = 1.967, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_empty_fast_05")) end},
            {Time = 2.3, Callback = function(self) self:LeaveSling() end},
            {Time = 2.35, Callback = function(self) self:TouchSling() end},
        }
    },

    ["reload_start_scope"] = {
        Sequences = {"reload_start"},
        Length = 1.56,
        Fps = 30,
        MagLength = 1.56,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_02")) end},
            {Time = 0.867, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_03")) end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_01")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_04")) end},        
        }
    },

    ["reload_loop_scope"] = {
        Sequences = {"reload_loop"},
        Length = 0.55,
        Fps = 30,
        MagLength = 0.33,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:LeaveSling() end},
            {Time = 0.04, Callback = function(self) self:TouchSling() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_loop_01")) end},  
        }
    },

    ["reload_end_scope"] = {
        Sequences = {"reload_end"},
        Length = 1.13,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0.75, Callback = function(self) self:LeaveSling() end},
            {Time = 0.9, Callback = function(self) self:TouchSling() end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_end_01")) end},
            {Time = 0.833, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_end_03")) end},
            {Time = 0.267, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_end_02")) end},
        }
    },

    ["reload_start_fast_scope"] = {
        Sequences = {"reload_start_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_02")) end},
            {Time = 0.767, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_03")) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_01")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_start_04")) end},    
        }
    },

    ["reload_loop_fast_scope"] = {
        Sequences = {"reload_loop_fast"},
        Length = 0.45,
        Fps = 30,
        MagLength = 0.25,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_loop_fast_01")) end},  
        }
    },

    ["reload_end_fast_scope"] = {
        Sequences = {"reload_end_fast"},
        Length = 0.86,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {Time = 0.45, Callback = function(self) self:LeaveSling() end},
            {Time = 0.5, Callback = function(self) self:TouchSling() end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_end_01")) end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_end_03")) end},
            {Time = 0.267, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_reload_scope_end_02")) end},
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
                end
            },
            {Time = 0, Callback = function(self) self:EnableGrip() self:TouchSling() end},
        }
    },

    ["Rechamber"] = {
        Sequences = {"rechamber"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {
                Time = 0.25, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1, Callback = function(self) self:LeaveSling() end},
            {Time = 1.1, Callback = function(self) self:TouchSling() end},
            {Time = 0.767, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_04")) end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_01")) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_03")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_02")) end},
            {Time = 1.033, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_scope_05")) end},
        }
    },

    ["rechamber_scope"] = {
        Sequences = {"rechamber_scope"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:TouchSling() end},
            {
                Time = 0.25, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1, Callback = function(self) self:LeaveSling() end},
            {Time = 1.1, Callback = function(self) self:TouchSling() end},
            {Time = 0.767, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_04")) end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_01")) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_03")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_02")) end},
            {Time = 1.033, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_kilo98_rechamber_scope_05")) end},
        }
    },

    ["Fire_Last"] = {
        Sequences = {"fire"},
        Fps = 60,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0, 
                Callback = function(self) 
                    self:DoParticle("MuzzleFlash", "muzzle")
                end
            },
            {Time = 0, Callback = function(self) self:EnableGrip() self:TouchSling() end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:TouchSling() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.sbeta.ads.up")) end},
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:TouchSling() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.sbeta.ads.down")) end},
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 24,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:TouchSling() end},
        }
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop",  
         
        Events = {
        {Time = 0, Callback = function(self) self:EnableGrip() self:TouchSling() end},
        }
    },

    ["Sprint_Out"] = {
        Sequences = {"sprint_out"},
        Length = 0.3,
        Fps = 24,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:TouchSling() end},
        }
    },

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:LeaveSling() end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_sbeta_inspect_02")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_sbeta_inspect_01")) end},
            {Time = 4.2, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_sbeta_inspect_04")) end},
            {Time = 2.4, Callback = function(self) self:DoSound(Sound("ps_wfoly_plr_sn_sbeta_inspect_03")) end},
            {Time = 4, Callback = function(self) self:TouchSling() end},
        }
    },

    ["Jog_Out"] = {
        Sequences = {"jog_out"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Jump"] = {
        Sequences = {"jump"},
        Fps = 15,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Land"] = {
        Sequences = {"jump_land"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["HybridOn"] = {
        Sequences = {"hybrid_toggle_off"},
        Fps = 30,
        Length = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.15, Callback = function(self) self:DoSound(Sound("Flipsight.Up")) end}
        }
    },

    ["HybridOff"] = {
        Sequences = {"hybrid_toggle_on"},
        Fps = 30,
        Length = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("Flipsight.Down")) end}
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
}
 
 
function SWEP:doSuppressorStats()
    self.Primary.Sound = Sound("mw19.sbeta.fire.s")
    self.Reverb = {
        RoomScale = 50000,
        Sounds = {
            Outside = {
                Layer = Sound("Atmo_Sniper_Sup.Outside"),
                Reflection = Sound("Reflection_Shotgun.Outside")
            },
    
            Inside = { 
                Layer = Sound("Atmo_DMR_Sup.Inside"),
                Reflection = Sound("Reflection_Sniper.Inside")
            }
        }
    }
    self.ParticleEffects.MuzzleFlash = "AC_muzzle_pistol_suppressed"
end

local function disableShotgunReload(self)
    if (self:HasAttachment("attachment_vm_sn_kilo98_nostrippers")) then
        return
    end

    self.Animations.Reload_Start = nil
    self.Animations.Reload_Loop = nil
    self.Animations.Reload_End = nil
end

SWEP.Customization = {
    {"att_perk", "attachment_vm_sn_kilo98_perk_soh", "att_perk_fmj", "attachment_vm_sn_kilo98_perk_bolt", "attachment_vm_sn_lee_perk_bolt", "att_perk_ricochet"}, 

    {"attachment_vm_sn_kilo98_nostrip"},
 
    {"att_muzzle", "att_vm_breacher01_s", "att_vm_breacher02_s", "att_vm_compensator01_s", 
    "att_vm_compensator02_s", "att_vm_flashhider01_s", "att_vm_flashhider02_s", 
    "att_vm_flashhider03_s", "att_vm_flashhider04_s", "att_vm_muzzlebrake01_s",
    "att_vm_muzzlebrake02_s", "att_vm_muzzlebrake03_s",
    "att_vm_silencer01_s", "att_vm_silencer02_s", "att_vm_silencer03_s",
    "att_vm_silencer04_s"},

    {"att_sight", "att_vm_minireddot01_tall", "att_vm_minireddot02_tall", "att_vm_minireddot03_tall",
    "att_vm_holo_west01", "att_vm_holo_west02", "att_vm_holo_east01", "att_vm_reflex_east01",
    "att_vm_reflex_east02_tall", "att_vm_reflex_west02_tall", "att_vm_reflex_west03",
    "att_vm_thermal_east01", "att_vm_thermal_west01",
    "att_vm_hybrid_west01", "att_vm_hybrid_west02_thermal", "att_vm_4x_east01_tall", "att_vm_2x_west01",
    "att_vm_4x_west01_tall", "att_vm_4x_west02_tall", "att_vm_reflex_west04", "att_vm_hybrid_west02", 
    "att_vm_scope_mike14", "att_vm_scope_vz"},
     

    {"att_laser", "attachment_vm_sn_kilo98_laser01", "attachment_vm_sn_kilo98_laser02", 
    "attachment_vm_sn_kilo98_laser03"},
}

 
 
 


 
 
 
 
 
 
 
 
 
                 
                 
                 
                 
                 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

if CLIENT then
     
    killicon.Add( "mg_lee", "VGUI/entities/mg_lee", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_sn_lee")
end

SWEP.Base = "mg_base" 

SWEP.PrintName = "Lee-Enfield Rifle No. 4"
SWEP.Category = "Modern Warfare - Customs"
SWEP.SubCategory = "Marksman Rifles"
SWEP.Spawnable = true
SWEP.VModel = Model("models/zeron/weapons/lee/v_lee.mdl") 
SWEP.WorldModel = Model("models/zeron/weapons/lee/w_lee.mdl")

SWEP.Slot = 3 
SWEP.HoldType = "Rifle"

SWEP.Primary.Sound = Sound("mw19.sbeta.fire")
SWEP.Primary.Ammo = "357"
SWEP.Primary.ClipSize = 10
SWEP.Primary.Automatic = true
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 333  
SWEP.CanChamberRound = false
SWEP.CanDisableAimReload = false
SWEP.ReloadRechambers = true
SWEP.Projectile = {
    Class = "mg_sniper_bullet",  
    Speed = 27000, 
    Gravity = 8,
    Penetrate = true
}

SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "AC_muzzle_shotgun",
    ["MuzzleFlash_DB"] = "AC_muzzle_shotgun_db",
    ["MuzzleFlash_Suppressed"] = "AC_muzzle_pistol_suppressed",
    ["Ejection"] = "AC_muzzle_pistol_ejection", 
    ["Overheating"] = "AC_muzzle_pistol_smoke_barrel", 
}

SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_DMR.Outside"),
            Reflection = Sound("Reflection_Shotgun.Outside")
        },

        Inside = { 
            Layer = Sound("Atmo_Shotgun.Inside"),
            Reflection = Sound("Reflection_Shotgun.Inside")
        }
    }
}

SWEP.Firemodes = {

    [1] = {
        Name = "Bolt Action",
        OnSet = function(self)
            self.Primary.Automatic = true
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
    Hip = 1,  
    Ads = 0.033,  
    Increase = 0.086,  
    AdsMultiplier = 0.025,  
    Max = 2.5,  
    Decrease = 1,  
    Seed = 6985  
}

SWEP.Recoil = {
    Vertical = {7, 10},  
    Horizontal = {-4.75, 4.75},  
    Shake = 2,  
    AdsMultiplier = 0.05,  
    Seed = 4253452354,  
}

SWEP.Bullet = {
    Damage = {112, 55},  
    EffectiveRange = 300,  
    DropOffStartRange = 45,
    Range = 500,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1.25,  
    HeadshotMultiplier = 2,
    Penetration = {
        DamageMultiplier = 0.85,  
        MaxCount = 6,  
        Thickness = 25,  
    }
}

SWEP.Zoom = {
    FovMultiplier = 0.91,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 10
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_sling",
    Angles = Angle(0,100, -85),
    Pos = Vector(-1,-1,4)
}

SWEP.ViewModelOffsets = {
    Aim = {
		Bone = "tag_align_gun",
        Angles = Angle(0.12, 0.05, 0),
        Pos = Vector(-0.014, 0, -0.4)
    },
    Idle = {
        Angles = Angle(0, 3, -3),
        Pos = Vector(0.1 , 0.2, -0.2)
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
    KickMultiplier = 1.3,
    AimKickMultiplier = 0
}

SWEP.Shell = {
    Model = Model("models/viper/mw/shells/vfx_shell_ar_lod0.mdl"),
    Scale = 1,
    Force = 150,
    SpinForce = 250,
    Sound = Sound("MW_Casings.308")
}

local BaseClass = MW2TFA.MWWeaponShim

local excludedAtts = {"weapon_vm_scope_kilo98", "att_vm_scope_vz_kilo98", "att_vm_scope_kilo98"}

function SWEP:PostAttachment(att)
    BaseClass.PostAttachment(self, att)

    if (!self:HasAttachment("attachment_vm_sn_kilo98_nostrip")) then
        if (att.Category == "Sights") then
            if (!table.HasValue(excludedAtts, att.ClassName)) then
weapon.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0.12, 0.05, 0),
        Pos = Vector(-0.0, 0, -0)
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
    KickMultiplier = 1.3,
    AimKickMultiplier = 0
}
            end
        end
    end
end

function SWEP:PostAttachment(att)
    BaseClass.PostAttachment(self, att)

    if (!self:HasAttachment("att_sight")) then
        if (att.Category == "Sights") then
            if (!table.HasValue(excludedAtts, att.ClassName)) then
self.ViewModelOffsets.Aim.Pos = self.ViewModelOffsets.Aim.Pos + Vector(-0.001, 1, 0.34)
self.ViewModelOffsets.Aim.Angles = self.ViewModelOffsets.Aim.Angles - Angle(0.12, 0.05, 0)
            end
        end
    end
end


 
SWEP.m_slingTarget = 1
SWEP.m_slingLerp = 1
function SWEP:TouchSling()
    self.m_slingTarget = 1
end

function SWEP:LeaveSling()
    self.m_slingTarget = 0
end

function SWEP:PostDrawViewModel(viewmodel, player, weapon)
    BaseClass.PostDrawViewModel(self, viewmodel, player, weapon)

    if (self:HasAttachment("attachment_vm_sn_kilo98_sling")) then
        self.m_slingLerp = Lerp(FrameTime() * 15, self.m_slingLerp, self.m_slingTarget)

        local slingBone1 = self:LookupBoneCached(self.m_ViewModel, "j_sling_02")
        local slingBone2 = self:LookupBoneCached(self.m_ViewModel, "j_sling_03")

        local target = Vector(0, -0.4, 0)
        target:Mul(self.m_slingLerp)
        self.m_ViewModel:ManipulateBonePosition(slingBone1, target)

        target:Mul(0.75)
        self.m_ViewModel:ManipulateBonePosition(slingBone2, target)
    end
end

return MW2TFA.RegisterWeapon("mg_lee", SWEP)

