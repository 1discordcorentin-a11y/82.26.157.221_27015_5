-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_falpha.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_falpha"
SWEP.ClassName = "mg_falpha"

PrecacheParticleSystem("mwb_muzzle_ar_6")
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
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falima.raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.75,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falima.drop")) end},
            {Time = 0, Callback = function(self) self:DisableGrip() end},
        }
    },

    ["Holster_Railcrust"] = {
        Sequences = {"holster_railcrust"},
        Length = 0.75,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falima.drop")) end},
            {Time = 0, Callback = function(self) self:DisableGrip() end},
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.35,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.1")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.2")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.3")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.4")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.5")) end},
            {Time = 1.1, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Equip_Railcrust"] = {
        Sequences = {"draw_first_railcrust"},
        Length = 1.35,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.1")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.2")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.3")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.4")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("mw19.falima.equip.5")) end},
            {Time = 1.1, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.5,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DisableGrip() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_01")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_02")) end},
            {Time = 1.16, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_03")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_04")) end},
            {Time = 1.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_05")) end},
            {Time = 2.16, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 1.7,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
             
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_02")) end},
            {Time = 0.56, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_03")) end},
            {Time = 0.86, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_04")) end},
            {Time = 1.56, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_05")) end},
            {Time = 1.6, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Railcrust"] = {
        Sequences = {"Reload_Railcrust"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.5,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DisableGrip() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_01")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_02")) end},
            {Time = 1.16, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_03")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_04")) end},
            {Time = 1.76, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_05")) end},
            {Time = 2.16, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Fast_Railcrust"] = {
        Sequences = {"Reload_Fast_Railcrust"},
        Length = 1.7,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
             
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_02")) end},
            {Time = 0.56, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_03")) end},
            {Time = 0.86, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_04")) end},
            {Time = 1.56, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_fast_05")) end},
            {Time = 1.6, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 2.8,
        Fps = 30,
        MagLength = 1.55,
        NextSequence = "Idle",
        Events = {
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_02")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 10, 40)) end},
            {Time = 1.26, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_03")) end},
            {Time = 2.06, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_04")) end},
            {Time = 2.63, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 2.05,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-15, 10, 40)) end},
            {Time = 0.86, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_03")) end},
            {Time = 1.23, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_04")) end},
            {Time = 1.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_05")) end},
            {Time = 1.96, Callback = function(self) self:EnableGrip() end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_06")) end},
        }
    },

    ["Reload_Empty_Xmag"] = {
        Sequences = {"reload_empty_xmag2"},
        Length = 2.8,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_02")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 10, 40)) end},
            {Time = 1.26, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_03")) end},
            {Time = 2.06, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_04")) end},
            {Time = 2.63, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"reload_empty_xmag_fast"},
        Length = 2.05,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-15, 10, 40)) end},
            {Time = 0.86, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_03")) end},
            {Time = 1.23, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_04")) end},
            {Time = 1.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_05")) end},
            {Time = 1.96, Callback = function(self) self:EnableGrip() end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_06")) end},
        }
    },

    ["Reload_Empty_XmagLrg"] = {
        Sequences = {"reload_empty_xmag2"},
        Length = 2.8,
        Fps = 30,
        MagLength = 1.3,
        NextSequence = "Idle",
        Events = {
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_02")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 10, 40)) end},
            {Time = 1.26, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_03")) end},
            {Time = 2.06, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_04")) end},
            {Time = 2.63, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_XmagLrg_Fast"] = {
        Sequences = {"reload_empty_xmag2_fast"},
        Length = 2.05,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-15, 10, 40)) end},
            {Time = 0.86, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_03")) end},
            {Time = 1.23, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_04")) end},
            {Time = 1.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_05")) end},
            {Time = 1.96, Callback = function(self) self:EnableGrip() end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_06")) end},
        }
    },

    ["Reload_Empty_Fast_Railcrust"] = {
        Sequences = {"Reload_Empty_Fast_Railcrust"},
        Length = 2.05,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-15, 10, 40)) end},
            {Time = 0.86, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_03")) end},
            {Time = 1.23, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_04")) end},
            {Time = 1.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_05")) end},
            {Time = 1.96, Callback = function(self) self:EnableGrip() end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_fast_06")) end},
        }
    },

    ["Reload_Empty_Railcrust"] = {
        Sequences = {"reload_empty_railcrust"},
        Length = 2.8,
        Fps = 30,
        MagLength = 1.55,
        NextSequence = "Idle",
        Events = {
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0,  Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_01")) end},
            {Time = 0.066, Callback = function(self) self:DisableGrip() end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_02")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 10, 40)) end},
            {Time = 1.26, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_03")) end},
            {Time = 2.06, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_falpha_reload_empty_04")) end},
            {Time = 2.63, Callback = function(self) self:EnableGrip() end}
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
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.225,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falpha.ads.up")) end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.225,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falpha.ads.down")) end}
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
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.767, Callback = function(self) self:EnableGrip() end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("Flipsight.Down")) end}
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop",  
         
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Sprint_Out"] = {
        Sequences = {"sprint_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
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
        Sequences = {"semi_on"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falpha.selector.off")) end}
        }
    },
    
    ["Firemode_Semi"] = {
        Sequences = {"semi_off"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falpha.selector.on")) end}
        }
    },

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.falpha.inspect.01")) end},
            {Time = 0.13, Callback = function(self) self:DisableGrip() end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("mw19.falpha.inspect.02")) end},
            {Time = 2.36, Callback = function(self) self:DoSound(Sound("mw19.falpha.inspect.03")) end},
            {Time = 3.6, Callback = function(self) self:DoSound(Sound("mw19.falpha.inspect.04")) end},
            {Time = 4.26, Callback = function(self) self:DoSound(Sound("mw19.falpha.inspect.05")) end},
            {Time = 4.2, Callback = function(self) self:EnableGrip() end}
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
    self.Primary.Sound = Sound("mw19.falpha.fire.s")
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
    {"att_receiver", "attachment_vm_ar_falpha_railcust"},

    {"att_perk", "attachment_vm_ar_falpha_perk_soh", "att_perk_mw_burst", "att_perk_fmj", "att_perk_ricochet", "att_perk_headshot"}, 

    {"attachment_vm_ar_falpha_barrel", "attachment_vm_ar_falpha_barlong2", "attachment_vm_ar_falpha_barrellong_alt", "attachment_vm_ar_falpha_barshort"},

    {"attachment_vm_ar_falpha_stock", "attachment_vm_ar_falpha_stock_light", "attachment_vm_ar_falpha_stock_stable", "attachment_vm_ar_falpha_stock_tactical_v1"},

    {"attachment_vm_ar_falpha_mag", "attachment_vm_ar_falpha_xmags", "attachment_vm_ar_falpha_xmags2"},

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


    {"att_laser", "attachment_vm_ar_falpha_laser01", "attachment_vm_ar_falpha_laser02", "attachment_vm_ar_falpha_laser03"},
    
    {"att_grip", "attachment_vm_ar_falpha_angledgrip01", "attachment_vm_ar_falpha_angledgrip02", "attachment_vm_ar_falpha_stubbygrip01", 
    "attachment_vm_ar_falpha_stubbygrip02", "attachment_vm_ar_falpha_vertgrip01", "attachment_vm_ar_falpha_vertgrip02", 
    "attachment_vm_ar_falpha_vertgrip03", "attachment_vm_ar_falpha_bipodgrip"},
}

 

   

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 


if CLIENT then
    killicon.Add( "mg_falpha", "VGUI/entities/mg_falpha", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_ar_falpha")
end

SWEP.Base = "mg_base"
SWEP.GripPoseParameters = {"grip_ang_offset", "grip_vert_offset", "grip_vert_good_offset"}

SWEP.PrintName = "FR 5.56"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Assault Rifles"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_falpha.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_falpha.mdl")

SWEP.Slot = 2
SWEP.HoldType = "Rifle"
SWEP.Trigger = {
    PressedSound = Sound("mw19.falpha.fire.first"),
    ReleasedSound = Sound("mw19.falpha.fire.disconnector"),
    Time = 0
}

SWEP.Primary.Sound = Sound("mw19.falpha.fire")
SWEP.Primary.Ammo = "Ar2"
SWEP.Primary.ClipSize = 30
SWEP.Primary.Automatic = true
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 937  
SWEP.CanChamberRound = true  
  
SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_ar_6",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
}

SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_AR.Outside"),
            Reflection = Sound("Reflection_AR.Outside")
        },

        Inside = { 
            Layer = Sound("Atmo_AR.Inside"),
            Reflection = Sound("Reflection_AR.Inside")
        }
    }
}

SWEP.Firemodes = {
    [1] = {
        Name = "Automatic",
        OnSet = function()
            return "Firemode_Auto"
        end
    },

    [2] = {
        Name = "Semi Auto",
        OnSet = function(self)
            self.Primary.Automatic = false
            self.Primary.BurstRounds = 1

            return "Firemode_Semi"
        end
    },
}

SWEP.BarrelSmoke = {
    Particle = "mw_fas2_muzzleflash_ar_smoke_barrel",
    Attachment = "muzzle",
    ShotTemperatureIncrease = 45,
    TemperatureThreshold = 125,  
    TemperatureCooldown = 100  
}

SWEP.Cone = {
    Hip = 0.45,  
    TacStance = 0.2,  
    Ads = 0,  
    Increase = 0.06,  
    TacStanceMultiplier = 0.7,  
    AdsMultiplier = 0,  
    Max = 1.7,  
}

SWEP.Recoil = {
    Vertical = {0.2, 0.45},  
    Horizontal = {-0.4, 0.7},  
    Shake = 1.75,  
    AdsMultiplier = 0.5,  
    Seed = 489765,  
}

SWEP.Bullet = {
    Damage = {21, 12},  
    DropOffStartRange = 15,  
    EffectiveRange = 35,  
    Range = 180,
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.7,  
        MaxCount = 3,  
        Thickness = 14,  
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
    Pos = Vector(-1.5,-7,-1)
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
            [0] = {Pos = Vector(0, 2, 2), Angles = Angle(30, 0, -30)},
            [1] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 20, 0)},
            [1] = {Pos = Vector(3, 0, 3), Angles = Angle(10, -20, 0)}
        }
    }
}

SWEP.Shell = "mwb_shelleject_556"
local BaseClass = MW2TFA.MWWeaponShim

SWEP.b_WeirdBurst = false
local hyperRPM = 1250

function SWEP:Think(fromFallback)
    if self.b_WeirdBurst && (self:GetSprayRounds() > 2 || self:GetSprayRounds() <= 0) then
        self.b_WeirdBurst = false
        local original = weapons.GetStored(self:GetClass())
        self.Primary.RPM = original.Primary.RPM
    elseif self:GetSprayRounds() == 1 then
        self.b_WeirdBurst = true
        self.Primary.RPM = hyperRPM
    end

    BaseClass.Think(self, fromFallback)
end

return MW2TFA.RegisterWeapon("mg_falpha", SWEP)

