-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_scharlie.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_scharlie"
SWEP.ClassName = "mg_scharlie"

PrecacheParticleSystem("mwb_muzzle_ar_8")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("mwb_shell_eject")
PrecacheParticleSystem("mw_fas2_muzzleflash_ar_smoke_barrel")
 


SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_raise")) end},
            {Time = 0.25, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.75,
        Fps = 30,
        Events = {
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_down")) end}
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_raise_first_01")) end},
            {Time = 0.13, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_raise_first_02")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_raise_first_03")) end},
            {Time = 1.04, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 2.367,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_01")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_02")) end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_03")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_035")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_04")) end},
            {Time = 1.8, Callback = function(self) self:EnableGrip() end},
            {Time = 1.8, Callback = function(self) end},
        }
    },

   ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1.05,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_03")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_035")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_04")) end},
            {Time = 1.33, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_DMR"] = {
        Sequences = {"Reload_DMR"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_01")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_02")) end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_03")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_035")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_04")) end},
            {Time = 1.8, Callback = function(self) self:EnableGrip() end},
            {Time = 1.8, Callback = function(self) end},
        }
    },

   ["Reload_DMR_Fast"] = {
        Sequences = {"reload_fast_dmr"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1.05,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_03")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_035")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_04")) end},
            {Time = 1.33, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Xmag"] = {
        Sequences = {"reload_xmags"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_01")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_02")) end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_03")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_035")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_04")) end},
            {Time = 1.8, Callback = function(self) self:EnableGrip() end},
            {Time = 1.8, Callback = function(self) end},
        }
    },

   ["Reload_Xmag_Fast"] = {
        Sequences = {"reload_xmags_fast"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1.05,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_03")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_035")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_04")) end},
            {Time = 1.33, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_XmagLrg"] = {
        Sequences = {"reload_xmagslrg"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_01")) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_02")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_03")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_035")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_04")) end},
            {Time = 1.8, Callback = function(self) self:EnableGrip() end},
            {Time = 1.8, Callback = function(self) end},
        }
    },

    ["Reload_XmagLrg_Fast"] = {
        Sequences = {"reload_xmagslrg_fast"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1.05,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_03")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_035")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_fast_04")) end},
            {Time = 1.33, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 2.7,
        Fps = 30,
        MagLength = 1.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_01")) end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_02")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(-10, 0, 40)) end},
            {Time = 1.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_03")) end},
            {Time = 1.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_035")) end},
            {Time = 2.16, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_04")) end},
            {Time = 2.23, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_05")) end},
            {Time = 2.43, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 1.8,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.16, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_03")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_035")) end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_04")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_05")) end},
            {Time = 1.66, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Empty_DMR"] = {
        Sequences = {"Reload_Empty_DMR"},
        Length = 2.7,
        Fps = 30,
        MagLength = 1.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_01")) end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_02")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(-10, 0, 40)) end},
            {Time = 1.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_03")) end},
            {Time = 1.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_035")) end},
            {Time = 2.16, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_04")) end},
            {Time = 2.23, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_05")) end},
            {Time = 2.43, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Empty_DMR_Fast"] = {
        Sequences = {"reload_empty_fast_dmr"},
        Length = 1.8,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.16, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_03")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_035")) end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_04")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_reload_empty_fast_05")) end},
            {Time = 1.66, Callback = function(self) self:EnableGrip() end},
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
                    self:DoParticle("Ejection", "shell_eject")
                    self:DoEjection("shell_eject")
                end
            },
            {Time = 0, Callback = function(self) self:EnableGrip() end},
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
                    self:DoParticle("Ejection", "shell_eject")
                    self:DoEjection("shell_eject")
                end
            },
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.fire.last")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_ads_up")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_ads_down")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop"  
         
    },

    ["Sprint_Out"] = {
        Sequences = {"sprint_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Super_Sprint_In"] = {
        Sequences = {"super_sprint_in"},
        Fps = 30,
         
    },

    ["Super_Sprint_Out"] = {
        Sequences = {"super_sprint_out"},
        Length = 0.3,
        Fps = 30,

         
    },
    
    ["Firemode_Auto"] = {
        Sequences = {"semi_off"},
        Length = 0.75,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.semi.off")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },
    
    ["Firemode_Semi"] = {
        Sequences = {"semi_on"},
        Length = 0.75,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.semi.on")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_inspect_01")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.36, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_inspect_02")) end},
            {Time = 2.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_inspect_03")) end},
            {Time = 2.53, Callback = function(self) self:EnableGrip() end},
            {Time = 4.23, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_scharlie_inspect_04")) end},
        }
    },

    ["Jog_Out"] = {
        Sequences = {"jog_out"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Jump"] = {
        Sequences = {"jump"},
        Fps = 15,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Land"] = {
        Sequences = {"jump_land"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["HybridOn"] = {
        Sequences = {"hybrid_toggle_on"},
        Fps = 30,
        Length = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.15, Callback = function(self) self:DoSound(Sound("Flipsight.Up")) end}
        }
    },

    ["HybridOff"] = {
        Sequences = {"hybrid_toggle_off"},
        Fps = 30,
        Length = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.767, Callback = function(self) self:EnableGrip() end},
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
            {Time = 0.8, Callback = function(self) self:EnableGrip() end}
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
            {Time = 0.8, Callback = function(self) self:EnableGrip() end}
        }
    },
}
 
 


function SWEP:doSuppressorStats()
    self.Primary.Sound = Sound("mw19.scharlie.fire.s")
    self.Reverb = {
        RoomScale = 50000,
        Sounds = {
            Outside = {
                Layer = Sound("Atmo_AR_Sup.Outside"),
                Reflection = Sound("Reflection_ARSUP.Outside")
            },
    
            Inside = { 
                Layer = Sound("Atmo_AR_Sup.Inside"),
                Reflection = Sound("Reflection_ARSUP.Inside")
            }
        }
    }
    self.ParticleEffects.MuzzleFlash = "mwb_suppressor_0"
end

SWEP.Customization = {
    {"att_perk", "attachment_vm_ar_scharlie_perk_soh", "att_perk_fmj", "att_perk_ricochet", "att_perk_headshot"}, 

    {"att_receiver"}, 

    {"attachment_vm_ar_scharlie_barrel", "attachment_vm_ar_scharlie_barrel_pdw", "attachment_vm_ar_scharlie_barrel_mid", "attachment_vm_ar_scharlie_barrel_long"},

    {"attachment_vm_ar_scharlie_mag", "attachment_vm_ar_scharlie_mag_dmr", "attachment_vm_ar_scharlie_mmags", "attachment_vm_ar_scharlie_xmags"},

    {"attachment_vm_ar_scharlie_stock", "attachment_vm_ar_scharlie_stock_light", "attachment_vm_ar_scharlie_stock_dmr", "att_vm_stock_heavy01", 
    "att_vm_stock_heavy02", "att_vm_stock_light01", "att_vm_stock_medium01", "att_vm_stock_no"},

    {"att_muzzle", "att_vm_breacher01", "att_vm_breacher02", "att_vm_compensator01", 
    "att_vm_compensator02", "att_vm_flashhider01", "att_vm_flashhider02", 
    "att_vm_flashhider03", "att_vm_flashhider04", "att_vm_muzzlebrake01",
    "att_vm_muzzlebrake02", "att_vm_muzzlebrake03",
    "att_vm_silencer01", "att_vm_silencer02", "att_vm_silencer03",
    "att_vm_silencer04", "att_vm_silencer05", "att_vm_silencer06"},

    {"att_sight", "att_vm_2x_west02_holo", "att_vm_2x_west02", "att_vm_reflex_02", "att_vm_minireddot01_tall", "att_vm_minireddot02_tall", "att_vm_minireddot03_tall",
    "att_vm_holo_west01", "att_vm_holo_west02", "att_vm_holo_east01", "att_vm_reflex_east01",
    "att_vm_reflex_east02_tall", "att_vm_reflex_west02_tall", "att_vm_reflex_west03",
    "att_vm_thermal_east01", "att_vm_thermal_west01", "att_vm_thermal_east01_hybrid",
    "att_vm_hybrid_west01", "att_vm_hybrid_west02", "att_vm_hybrid_west02_thermal", "att_vm_reflex_west04", "att_vm_2x_west01",
    "att_vm_hybrid_west03", "att_vm_4x_east01_tall",
    "att_vm_4x_west01_tall", "att_vm_4x_west02_tall",
    "att_vm_scope_mike14", "att_vm_scope_vz"},

    {"att_laser", "attachment_vm_ar_scharlie_laser01", "attachment_vm_ar_scharlie_laser02", "attachment_vm_ar_scharlie_laser03"},
    
    {"att_grip", "attachment_vm_ar_scharlie_bipodgrip", "attachment_vm_ar_scharlie_angledgrip01", "attachment_vm_ar_scharlie_angledgrip02", "attachment_vm_ar_scharlie_stubbygrip01", 
    "attachment_vm_ar_scharlie_stubbygrip02", "attachment_vm_ar_scharlie_vertgrip01", "attachment_vm_ar_scharlie_vertgrip02", 
    "attachment_vm_ar_scharlie_vertgrip03"},
}

 

   

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 

 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

if CLIENT then
    killicon.Add( "mg_scharlie", "VGUI/entities/mg_scharlie", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_ar_scharlie")
end

SWEP.Base = "mg_base"
SWEP.GripPoseParameters = {"grip_ang_offset", "grip_vert_offset", "grip_vert_pro_offset", "grip_vert_large_offset", "grenade_launcher_offset"}

SWEP.PrintName = "FN SCAR 17"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Assault Rifles"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_scharlie.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_scharlie.mdl")

SWEP.Slot = 2
SWEP.HoldType = "Rifle"

SWEP.Primary.Sound = Sound("mw19.scharlie.fire")

SWEP.Trigger = {
    PressedSound = Sound("mw19.scharlie.fire.first"),
    ReleasedSound = Sound("mw19.scharlie.disconnector"),
    Time = 0
}

SWEP.Primary.Ammo = "Ar2"
SWEP.Primary.ClipSize = 20
SWEP.Primary.Automatic = true
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 573
SWEP.CanChamberRound = true  
  
SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_ar_8",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
}

SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_LMG.Outside"),
            Reflection = Sound("Reflection_AR.Outside")
        },

        Inside = { 
            Layer = Sound("Atmo_LMG.Inside"),
            Reflection = Sound("Reflection_AR.Inside")
        }
    }
}

SWEP.Firemodes = {
    [1] = {
        Name = "Full Auto",
        OnSet = function()
            return "Firemode_Auto"
        end
    },

    [2] = {
        Name = "Semi Auto",
        OnSet = function(self)
            self.Primary.Automatic = false
            self.Primary.RPM = 450 

            return "Firemode_Semi"
        end
    },

}

SWEP.BarrelSmoke = {
    Particle = "mw_fas2_muzzleflash_ar_smoke_barrel",
    Attachment = "muzzle",
    ShotTemperatureIncrease = 35,
    TemperatureThreshold = 100,  
    TemperatureCooldown = 100  
}

SWEP.Cone = {
    Hip = 0.45,  
    TacStance = 0.2,  
    Ads = 0,  
    Increase = 0.08,  
    TacStanceMultiplier = 0.7,  
    AdsMultiplier = 0,  
    Max = 1.7,  
}

SWEP.Recoil = {
    Vertical = {1, 0.8},  
    Horizontal = {-1.25, 1.4},  
    Shake = 1.25,  
    AdsMultiplier = 0.5,  
    Seed = 984135  
}

SWEP.Bullet = {
    Damage = {36, 17},  
    DropOffStartRange = 22,  
    EffectiveRange = 49,  
    Range = 180,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.9,  
        MaxCount = 4,  
        Thickness = 21,  
    }
}

SWEP.Zoom = {
    IdleSway = 0.1,
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 7
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_sling",
    Angles = Angle(0, 95, -90),
    Pos = Vector(2,-5,-3)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, 0)
    },
    TacStance = {
        Angles = Angle(-0.3, 0.05, -45),
        Pos = Vector(-2, 0, 0)
    },
    Idle = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, 0)
    },
    Inspection = {
        Bone = "tag_sling",
        X = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(40, 0, -30)},
            [1] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 20, 0)},
            [1] = {Pos = Vector(3, 0, 3), Angles = Angle(10, -20, 0)}
        }
    }
}

SWEP.Shell = "mwb_shelleject_7625x"

return MW2TFA.RegisterWeapon("mg_scharlie", SWEP)

