-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_mcharlie.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_mcharlie"
SWEP.ClassName = "mg_mcharlie"

PrecacheParticleSystem("mwb_muzzle_ar_2")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("mwb_shell_eject")
PrecacheParticleSystem("mw_fas2_muzzleflash_ar_smoke_barrel")
 


local function fillMagBeforeMagin(self)
    local am = math.min(self:Clip1() + self:GetOwner():GetAmmoCount(self:GetPrimaryAmmoType()), self:GetMaxClip1())
    self:UpdateMagPoseParam(self:GetMaxClip1() - am) 
end

SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end}
        }
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.55,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_mcharlie.raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.6,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_mcharlie.drop")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() self:AllowRuntimeMagPoseParam(true) end},
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.166,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() self:AllowRuntimeMagPoseParam(true) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_raise_first_01")) end},
            {Time = 0.03, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_raise_first_02")) end},
            {Time = 0.466, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_raise_first_03")) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_raise_first_04")) end},
            {Time = 0.9, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.3,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_01")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_02")) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_03")) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_04")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_045")) end},
            {Time = 1.9, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Fast"] = {
         Sequences = {"reload_fast"},
         Length = 1.3,
         Fps = 30,
         MagLength = 1,
         NextSequence = "Idle",
         Events = {
             {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
             {Time = 0.1, Callback = function(self) self:DisableGrip() end},
             {Time = 0.267, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
             {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_fast_01")) end},
             {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_fast_02")) end},
             {Time = 0.6, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_fast_03")) fillMagBeforeMagin(self) end},
             {Time = 0.733, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_fast_04")) end},
             {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_fast_045")) end},
             {Time = 0.966, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_fast_05")) end},
             {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_fast_06")) end},
             {Time = 1.1, Callback = function(self) self:EnableGrip() end},
         }
     },

    ["Reload_Xmag"] = {
        Sequences = {"reload_xmag"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.3,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_01")) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_02")) end},
            {Time = 0.766, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_03")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_04")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_045")) end},
            {Time = 1.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_05")) end},
            {Time = 1.933, Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 1.9, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Xmag_Fast"] = {
         Sequences = {"reload_xmag_fast"},
         Length = 1.3,
         Fps = 30,
         MagLength = 1,
         NextSequence = "Idle",
         Events = {
             {Time = 0.066, Callback = function(self) self:DisableGrip() end},
             {Time = 0.267, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 0, 40)) end},
             {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_01")) end},
             {Time = 0.266, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_02")) end},
             {Time = 0.6, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_03")) end},
             {Time = 0.833, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_04")) end},
             {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_045")) end},
             {Time = 1.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_05")) end},
             {Time = 1.167, Callback = function(self) self:EnableGrip() end}
         }
     },

    ["Reload_XmagLrg"] = {
        Sequences = {"reload_xmaglrg"},
        Length = 2.3,
        Fps = 30,
        MagLength = 1.3,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.15, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_01")) end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_02")) end},
            {Time = 0.766, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_03")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_04")) end},
            {Time = 1.333, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_045")) end},
            {Time = 1.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_05")) end},
            {Time = 1.9, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_XmagLrg_Fast"] = {
        Sequences = {"reload_xmaglrg_fast"},
        Length = 1.3,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.8, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_01")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_02")) end},
            {Time = 0.6, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_03")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_04")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_045")) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_fast_05")) end},
            {Time = 1.1, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 2.5,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_01")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.53, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_03")) end},
            {Time = 1.1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 1.366, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_04")) end},
            {Time = 1.366, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_045")) end},
            {Time = 1.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_05")) end},
            {Time = 1.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_06")) end},
            {Time = 2.15, Callback = function(self) self:EnableGrip() end},
            {Time = 2, Callback = function(self) end},
            {Time = 2, Callback = function(self) end},
            {Time = 2, Callback = function(self) end}
         }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 1.7,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_fast_01")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_fast_02")) end},
            {Time = 0.566, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_fast_03")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_fast_035")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_fast_04")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_reload_empty_fast_05")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("")) end},
            {Time = 1.5, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload_Empty_Xmag"] = {
        Sequences = {"reload_empty_xmag"},
        Length = 2.5,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_01")) end},
            {Time = 0.766, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_02")) end},
            {Time = 1.366, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_03")) end},
            {Time = 1.466, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_035")) end},
            {Time = 1.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_04")) end},
            {Time = 1.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_05")) end},
            {Time = 2.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_06")) end},
            {Time = 2.15, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"reload_empty_xmag_fast"},
        Length = 1.7,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_01")) end},
            {Time = 0.166, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_02")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_03")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_035")) end},
            {Time = 1.266, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_04")) end},
            {Time = 1.366, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_05")) end},
            {Time = 1.566, Callback = function(self) end},
            {Time = 1.4, Callback = function(self) self:EnableGrip() end}
        }
    },

  ["Reload_Empty_XmagLrg"] = {
        Sequences = {"reload_empty_xmaglrg"},
        Length = 2.5,
        Fps = 30,
        MagLength = 1.4,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.067, Callback = function(self) self:DisableGrip() end},
            {Time = 1.25, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_01")) end},
            {Time = 0.766, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_02")) end},
            {Time = 1.366, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_03")) end},
            {Time = 1.466, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_035")) end},
            {Time = 1.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_04")) end},
            {Time = 1.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_05")) end},
            {Time = 2.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_06")) end},
            {Time = 2.23, Callback = function(self) self:EnableGrip() end}
        }
    },

   ["Reload_Empty_XmagLrg_Fast"] = {
        Sequences = {"reload_empty_xmaglrg_fast"},
        Length = 1.7,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.0, Callback = function(self) self:AllowRuntimeMagPoseParam(false) end},
            {Time = 0.067, Callback = function(self) self:DisableGrip() end},
            {Time = 0.9, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(0, 0, 40)) fillMagBeforeMagin(self) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_01")) end},
            {Time = 0.166, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_02")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_03")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_035")) end},
            {Time = 1.266, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_04")) end},
            {Time = 1.366, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_mcharlie_xmag_reload_empty_fast_05")) end},
            {Time = 1.4, Callback = function(self) self:EnableGrip() end}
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
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_mcharlie.fire.last")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_mcharlie.ads.up")) end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_mcharlie.ads.down")) end}
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
        }
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop",  
         
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
        }
    },

    ["Sprint_Out"] = {
        Sequences = {"sprint_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end},
        }
    },

    ["Firemode_Auto"] = {
        Sequences = {"semi_on"},
        Length = 0.75,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("weap_ar_mcharlie_selector_off")) end}
        }
    },
    
    ["Firemode_Semi"] = {
        Sequences = {"semi_off"},
        Length = 0.75,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("weap_ar_mcharlie_selector_on")) end}
        }
    },

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 4.366,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.13, Callback = function(self) self:DisableGrip() self:AllowRuntimeMagPoseParam(true) end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_ar_mcharlie_inspect_01")) end},
            {Time = 1.366, Callback = function(self) self:DoSound(Sound("wfoly_ar_mcharlie_inspect_02")) end},
            {Time = 2.466, Callback = function(self) self:DoSound(Sound("wfoly_ar_mcharlie_inspect_03")) end},
            {Time = 3.6, Callback = function(self) self:DoSound(Sound("wfoly_ar_mcharlie_inspect_04")) end},
            {Time = 4.233, Callback = function(self) self:DoSound(Sound("wfoly_ar_mcharlie_inspect_05")) end},
            {Time = 4.3, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Jog_Out"] = {
        Sequences = {"jog_out"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end}
        }
    },

    ["Jump"] = {
        Sequences = {"jump"},
        Fps = 15,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end}
        }
    },

    ["Land"] = {
        Sequences = {"jump_land"},
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() self:AllowRuntimeMagPoseParam(true) end}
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
            {Time = 0, Callback = function(self) self:DisableGrip() self:AllowRuntimeMagPoseParam(true) end},
            {Time = 0.767, Callback = function(self) self:EnableGrip() end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("Flipsight.Down")) end}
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
}
 
 


function SWEP:doSuppressorStats()
    self.Primary.Sound = Sound("mw19_mcharlie.fire.s")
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

function SWEP:doCalConversionStats()
    local bSup1 = self:HasAttachment("attachment_vm_silencer_east01")
    local bSup2 = self:HasAttachment("attachment_vm_silencer02")
    local bSup3 = self:HasAttachment("attachment_vm_silencer03")
    local bSup4 = self:HasAttachment("attachment_vm_silencer04")
    local bSup4 = self:HasAttachment("attachment_vm_silencer05")
    local bSup4 = self:HasAttachment("attachment_vm_silencer06")
    local bSup5 = self:HasAttachment("attachment_vm_ar_mcharlie_suppressorbarrel")
    local bSup6 = self:HasAttachment("attachment_vm_ar_mcharlie_magsub")

    if (!bSup1 && !bSup2 && !bSup3 && !bSup4 && !bSup5 && !bSup6) then
    self.Primary.Sound = Sound("mw19_mcharlie.fire.cal")
    end
end

SWEP.Customization = {
    {"att_perk", "attachment_vm_ar_mcharlie_perk_soh", "att_perk_mw_burst", "att_perk_fmj", "att_perk_ricochet", "att_perk_headshot"}, 

    {"attachment_vm_ar_mcharlie_barrel", "attachment_vm_ar_mcharlie_longbarrel", "attachment_vm_ar_mcharlie_shortbarrel", "attachment_vm_ar_mcharlie_suppressorbarrel"},

    {"attachment_vm_ar_mcharlie_stock", "attachment_vm_ar_mcharlie_stock_v2", "attachment_vm_ar_mcharlie_lightstock", "att_vm_stock_heavy01", 
    "att_vm_stock_heavy02", "att_vm_stock_light01", "att_vm_stock_medium01", "att_vm_stock_no"},

    {"attachment_vm_ar_mcharlie_receiver"},

    {"attachment_vm_ar_mcharlie_mag", "attachment_vm_ar_mcharlie_magsub", "attachment_vm_ar_mcharlie_xmags", "attachment_vm_ar_mcharlie_xmags2"},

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


    {"att_laser", "attachment_vm_ar_mcharlie_laser01", "attachment_vm_ar_mcharlie_laser02", "attachment_vm_ar_mcharlie_laser03"},
    
    {"att_grip", "attachment_vm_ar_mcharlie_bipodgrip", "attachment_vm_ar_mcharlie_angledgrip01", "attachment_vm_ar_mcharlie_angledgrip02", "attachment_vm_ar_mcharlie_stubbygrip01", 
    "attachment_vm_ar_mcharlie_stubbygrip02", "attachment_vm_ar_mcharlie_vertgrip01", "attachment_vm_ar_mcharlie_vertgrip02", 
    "attachment_vm_ar_mcharlie_vertgrip03"},
}

 

   

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 


if CLIENT then
    killicon.Add( "mg_mcharlie", "VGUI/entities/mg_mcharlie", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_ar_mcharlie")
end

SWEP.Base = "mg_base"
SWEP.GripPoseParameters = {"grip_barshort_offset", "grip_griphip_offset", "grip_gripvert_offset", 
"grip_gripang_offset", "grip_gripvertpro_offset", "grip_vert_barshort_offset", "grip_vertpro_barshort_offset", "grip_ang_barshort_offset"}

SWEP.PrintName = "M13"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Assault Rifles"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_mcharlie.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_mcharlie.mdl")

SWEP.Slot = 2
SWEP.HoldType = "Rifle"
SWEP.Trigger = {
    PressedSound = Sound("mw19.mcharlie.fire.first"),
    ReleasedSound = Sound("mw19.mike4.fire.disconnector"),
    Time = 0
}

SWEP.Primary.Sound = Sound("mw19_mcharlie.Fire")
SWEP.Primary.Ammo = "Ar2"
SWEP.Primary.ClipSize = 30
SWEP.Primary.Automatic = true
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 891
SWEP.CanChamberRound = true  
  
SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_ar_2",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
}

SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_AR3.Outside"),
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
        Name = "Full Auto",
        OnSet = function()
            return "Firemode_Auto"
        end
    },

    [2] = {
        Name = "Semi Auto",
        OnSet = function(self)
            self.Primary.Automatic = false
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
    Increase = 0.06,  
    TacStanceMultiplier = 0.7,  
    AdsMultiplier = 0,  
    Max = 1.7,  
}

SWEP.Recoil = {
    Vertical = {0.5, 0.75},  
    Horizontal = {-0.9, 0.9},  
    Shake = 1.4,  
    AdsMultiplier = 0.5,  
    Seed = 6589132,  
}

SWEP.Bullet = {
    Damage = {25, 13},  
    DropOffStartRange = 15,  
    EffectiveRange = 40,  
    Range = 180,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.8,  
        MaxCount = 3,  
        Thickness = 12,  
    }
}

SWEP.Zoom = {
    IdleSway = 0.1,
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 7.5
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_sling",
    Angles = Angle(0, 95, -90),
    Pos = Vector(3,-6,-3.5)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, -1, 0)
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
            [0] = {Pos = Vector(0, 0, 3), Angles = Angle(40, 0, -30)},
            [1] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 20, 0)},
            [1] = {Pos = Vector(4, 0, 1.5), Angles = Angle(10, -20, 0)}
        }
    }
}

SWEP.Shell = "mwb_shelleject_556"

return MW2TFA.RegisterWeapon("mg_mcharlie", SWEP)

