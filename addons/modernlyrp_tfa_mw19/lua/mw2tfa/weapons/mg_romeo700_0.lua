-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_romeo700.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_romeo700"
SWEP.ClassName = "mg_romeo700"

PrecacheParticleSystem("mwb_muzzle_dmr_3")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("mwb_shell_eject")


 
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
        Length = 0.85,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_01")) end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["draw_grip"] = {
        Sequences = {"draw_grip"},
        Length = 0.85,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_01")) end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.6,
        Fps = 30,
        Events = {
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_drop_01")) end},
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_first_03")) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_first_01")) end},
            {Time = 0.8, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_first_02")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip2() end},
        }
    },

    ["draw_first_grip"] = {
        Sequences = {"draw_first_grip"},
        Length = 1.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_first_03")) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_first_01")) end},
            {Time = 0.8, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_raise_first_02")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip2() end},
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 2.83,
        MagLength = 2.06,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 2.333, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 2.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_05")) end},
            {Time = 2.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_04")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_01")) end},
            {Time = 1.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_03")) end},
            {Time = 0.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_02")) end},
            {Time = 0.133, Callback = function(self) self:DisableGrip2() end},
        
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 2,
        MagLength = 1.4,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 1.4, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-10, 0, 40)) end},
            {Time = 0.033, Callback = function(self) self:DisableGrip() end},
            {Time = 1.333, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_04")) end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_02")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_01")) end},
            {Time = 0.833, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_03")) end},
            {Time = 1.567, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_05")) end},
            {Time = 1.6, Callback = function(self) self:EnableGrip() end},
        
        }
    },

    ["Reload_Xmag"] = {
        Sequences = {"Reload_Xmag"},
        Length = 2.83,
        MagLength = 2.06,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.167, Callback = function(self)  end},
            {Time = 0.167, Callback = function(self) self:DisableGrip2() end},
            {Time = 2.533, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_xmags_01")) end},
            {Time = 0.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_xmags_02")) end},
            {Time = 1.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_xmags_03")) end},
            {Time = 2.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_xmags_05")) end},
            {Time = 2.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_xmags_04")) end},
        
        }
    },

    ["Reload_Xmag_Fast"] = {
        Sequences = {"Reload_Xmag_Fast"},
        Length = 2,
        MagLength = 1.4,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 1.4, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-10, 0, 40)) end},
            {Time = 1.6, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_xmags_05")) end},
            {Time = 0.033, Callback = function(self) self:DisableGrip() end},
            {Time = 1.733, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 1.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_xmags_04")) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_xmags_02")) end},
            {Time = 1.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_xmags_03")) end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_fast_xmags_01")) end},
        
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"Reload_Empty"},
        Length = 3.8,
        MagLength = 2.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.6, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1.8, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(30, 0, 40)) end},
            {Time = 1.0, Callback = function(self) end},
            {Time = 1.0, Callback = function(self) end},
            {Time = 1.0, Callback = function(self) end},
            {Time = 1.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_02")) end},
            {Time = 2.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_05")) end},
            {Time = 2.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_04")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 3.5, Callback = function(self) self:EnableGrip2() end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_01")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip2() end},
            {Time = 3.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_06")) end},
            {Time = 1.567, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_03")) end},
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"Reload_Empty_Fast"},
        Length = 2.8,
        MagLength = 1.43,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {
                Time = 2.06, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1.4, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-10, 0, 40)) end},
            {Time = 0.033, Callback = function(self) self:DisableGrip() end},
            {Time = 1.7, Callback = function(self) end},
            {Time = 1.7, Callback = function(self) self:DisableGrip2() end},
            {Time = 1.6, Callback = function(self) self:EnableGrip() end},
            {Time = 2.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_07")) end},
            {Time = 2.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_06")) end},
            {Time = 1.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_05")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_04")) end},
            {Time = 1.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_03")) end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_02")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_01")) end},
            {Time = 2.6, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Reload_Empty_Xmag"] = {
        Sequences = {"Reload_Empty_Xmag"},
        Length = 3.8,
        MagLength = 2.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.6, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1.8, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(30, 0, 40)) end},
            {Time = 1.7, Callback = function(self) end},
            {Time = 1.7, Callback = function(self) end},
            {Time = 1.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_xmags_04")) end},
            {Time = 0.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_xmags_02")) end},
            {Time = 1.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_xmags_03")) end},
            {Time = 2.567, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_xmags_05")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 3.767, Callback = function(self) self:EnableGrip2() end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_xmags_01")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip2() end},
            {Time = 3.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_xmags_07")) end},
            {Time = 2.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_xmags_06")) end},
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"Reload_Empty_Xmag_Fast"},
        Length = 2.8,
        MagLength = 1.43,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {
                Time = 2.06, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1.4, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Metal"), Vector(-10, 0, 40)) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 1.7, Callback = function(self) end},
            {Time = 2.8, Callback = function(self) self:EnableGrip2() end},
            {Time = 1.867, Callback = function(self) self:DisableGrip2() end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_xmags_02")) end},
            {Time = 1.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_xmags_03")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_xmags_01")) end},
            {Time = 2.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_xmags_06")) end},
            {Time = 2.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_xmags_07")) end},
            {Time = 1.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_xmags_04")) end},
            {Time = 1.867, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_reload_empty_fast_xmags_05")) end},
            {Time = 1.7, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Rechamber"] = {
        Sequences = {"rechamber"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.5, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1.033, Callback = function(self) self:EnableGrip2() end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_02")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip2() end},
            {Time = 0.0, Callback = function(self) 
                if (self:HasAttachment("attachment_vm_sn_romeo700_perk_bolt")) then
                    self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_01_fast")) 
                else
                    self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_01")) 
                end
            end},
        }
    },

    ["rechamber_bolthvy"] = {
        Sequences = {"rechamber_bolthvy"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.5, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 1.267, Callback = function(self) self:EnableGrip2() end},
            {Time = 0.167, Callback = function(self) 
                if (self:HasAttachment("attachment_vm_sn_romeo700_perk_bolt")) then
                    self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_bolthvy_01_fast")) 
                else
                    self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_bolthvy_01")) 
                end 
            end},
            {Time = 0.0, Callback = function(self) self:DisableGrip2() end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_bolthvy_02")) end},
        }
    },

    ["rechamber_boltl"] = {
        Sequences = {"rechamber_boltl"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.5, 
                Callback = function(self) 
                    self:DoEjection("shell_eject")
                    self:DoParticle("Ejection", "shell_eject")
                end
            },
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_boltl_02")) end},
            {Time = 0.067, Callback = function(self) 
                if (self:HasAttachment("attachment_vm_sn_romeo700_perk_bolt")) then
                    self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_boltl_01_fast")) 
                else
                    self:DoSound(Sound("wfoly_plr_sn_romeo700_rechamber_boltl_01"))
                end 
            end},
            {Time = 0.867, Callback = function(self) self:EnableGrip2() end},
            {Time = 0.0, Callback = function(self) self:DisableGrip2() end},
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
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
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
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.275,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("weap_sn_sksierra_ads_up")) end},
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.275,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("weap_sn_sksierra_ads_up")) end},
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
            {Time = 0.133, Callback = function(self) self:DisableGrip() end},
            {Time = 2.633, Callback = function(self) self:DisableGrip2() end},
            {Time = 2.4, Callback = function(self) self:EnableGrip() end},
            {Time = 3.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_07")) end},
            {Time = 2.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_06")) end},
            {Time = 2.267, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_05")) end},
            {Time = 1.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_03")) end},
            {Time = 0.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_02")) end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_01")) end},
            {Time = 4.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_08")) end},
            {Time = 4.4, Callback = function(self) self:EnableGrip2() end},
            {Time = 2.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_04")) end},
        }
    },

    ["inspect_xmag"] = {
        Sequences = {"inspect_xmag"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.133, Callback = function(self) self:DisableGrip() end},
            {Time = 2.633, Callback = function(self) self:DisableGrip2() end},
            {Time = 2.4, Callback = function(self) self:EnableGrip() end},
            {Time = 3.9, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_07")) end},
            {Time = 2.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_06")) end},
            {Time = 2.267, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_05")) end},
            {Time = 1.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_03")) end},
            {Time = 0.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_02")) end},
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_01")) end},
            {Time = 4.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_08")) end},
            {Time = 4.4, Callback = function(self) self:EnableGrip2() end},
            {Time = 2.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_romeo700_inspect_04")) end},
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

    ["HybridOn"] = {
        Sequences = {"hybrid_toggle_off"},
        Fps = 30,
        Length = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.15, Callback = function(self) self:DoSound(Sound("Flipsight.Up")) end},	
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DisableGrip2() end},
            {Time = 0.833, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["HybridOff"] = {
        Sequences = {"hybrid_toggle_on"},
        Fps = 30,
        Length = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("Flipsight.Down")) end},
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.767, Callback = function(self) self:EnableGrip() end},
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
    self.Primary.Sound = Sound("weap_romeo700_sup_plr")
    self.Reverb = {
        RoomScale = 50000,
        Sounds = {
            Outside = {
                Layer = Sound("Atmo_DMR_Sup.Outside"),
                Reflection = Sound("Reflection_Sniper.Outside")
            },
    
            Inside = { 
                Layer = Sound("Atmo_DMR_Sup.Inside"),
                Reflection = Sound("Reflection_Sniper.Inside")
            }
        }
    }
    self.ParticleEffects.MuzzleFlash = "mwb_suppressor_0"
end

SWEP.Customization = {
    {"att_perk", "attachment_vm_sn_romeo700_perk_soh", "att_perk_fmj", "attachment_vm_sn_romeo700_perk_bolt", "att_perk_ricochet"}, 

    {"attachment_vm_sn_romeo700_stock", "attachment_vm_sn_romeo700_stockhvy", 
    "attachment_vm_sn_romeo700_stockskel", "attachment_vm_sn_romeo700_stocksn", "attachment_vm_sn_romeo700_stocktac"},

    {"attachment_vm_sn_romeo700_mag", "attachment_vm_sn_romeo700_magcalcust1", "attachment_vm_sn_romeo700_magcalcust2", "attachment_vm_sn_romeo700_xmags"},
   
    {"attachment_vm_sn_romeo700_barrel", "attachment_vm_sn_romeo700_barshort", 
    "attachment_vm_sn_romeo700_barsil", "attachment_vm_sn_romeo700_barlong", "attachment_vm_sn_romeo700_barhvy"},

    {"attachment_vm_sn_romeo700_bolt", "attachment_vm_sn_romeo700_bolthvy", "attachment_vm_sn_romeo700_boltl"},

    {"att_muzzle", "att_vm_breacher01", "att_vm_breacher02", "att_vm_compensator01", 
    "att_vm_compensator02", "att_vm_flashhider01", "att_vm_flashhider02", 
    "att_vm_flashhider03", "att_vm_flashhider04", "att_vm_muzzlebrake01",
    "att_vm_muzzlebrake02", "att_vm_muzzlebrake03",
    "att_vm_silencer01", "att_vm_silencer02", "att_vm_silencer03",
    "att_vm_silencer04", "att_vm_silencer05", "att_vm_silencer06"},

    {"attachment_vm_sn_romeo700_irons", "att_vm_2x_west02_holo", "att_vm_2x_west02", "att_vm_reflex_02", "att_vm_minireddot01_tall", "att_vm_minireddot02_tall", "att_vm_minireddot03_tall",
    "att_vm_holo_west01", "att_vm_holo_west02", "att_vm_holo_east01", "att_vm_reflex_east01",
    "att_vm_reflex_east02_tall", "att_vm_reflex_west02_tall", "att_vm_reflex_west03",
    "att_vm_thermal_east01", "att_vm_thermal_west01",
    "att_vm_hybrid_west01", "att_vm_4x_east01_tall", "att_vm_2x_west01",
    "att_vm_4x_west01_tall", "att_vm_4x_west02_tall", "att_vm_reflex_west04",
    "att_vm_scope_mike14", "att_vm_scope_vz", "attachment_vm_sn_romeo700_scope"},

    {"att_laser", "attachment_vm_sn_romeo700_laser01", "attachment_vm_sn_romeo700_laser02", 
    "attachment_vm_sn_romeo700_laser03"},

    {"att_grip", "attachment_vm_sn_romeo700_bipodgrip", "attachment_vm_sn_romeo700_angledgrip01", "attachment_vm_sn_romeo700_angledgrip02", "attachment_vm_sn_romeo700_stubbygrip01", 
    "attachment_vm_sn_romeo700_stubbygrip02", "attachment_vm_sn_romeo700_vertgrip01", "attachment_vm_sn_romeo700_vertgrip02", 
    "attachment_vm_sn_romeo700_vertgrip03"},
}

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

if CLIENT then
    killicon.Add( "mg_romeo700", "VGUI/entities/mg_romeo700", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_sn_romeo700")
end

SWEP.GripPoseParameters = {"grip_ang_offset", "grip_vert_offset", "grip_vertpro_offset", "grip_stockhvy_offset", "grip_stocktac_offset", "grip_stockskel_offset", "grip_stocksn_offset"}
SWEP.GripPoseParameters2 = {"grip_pistolgrip_offset"}

SWEP.Base = "mg_base" 

SWEP.PrintName = "SPR"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Marksman Rifles"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_romeo700.mdl") 
SWEP.WorldModel = Model("models/viper/mw/weapons/w_romeo700.mdl") 
SWEP.Trigger = {
    PressedSound = Sound("mw19.sksierra.fire.first"),
    ReleasedSound = Sound("mw19.sksierra.disconnector"),
    Time = 0
}

SWEP.Slot = 3 
SWEP.HoldType = "BoltAction"

SWEP.Primary.Sound = Sound("weap_romeo700_fire_plr")
SWEP.Primary.Ammo = "357"
SWEP.Primary.ClipSize = 5
SWEP.Primary.Automatic = true
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 328  
SWEP.CanChamberRound = true
SWEP.CanDisableAimReload = false
SWEP.EmptyReloadRechambers = true
SWEP.Projectile = {
    Class = "mg_sniper_bullet",  
    Speed = 30000, 
    Gravity = 8,
    Penetrate = true
}
SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_dmr_3",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
}


SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_Sniper.Outside"),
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
        Name = "Bolt-Action",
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
    Hip = 1,  
    TacStance = 0.2,  
    Ads = 0,  
    Increase = 0.1,  
    TacStanceMultiplier = 1,  
    AdsMultiplier = 0,  
    Max = 2.5,  
}

SWEP.Recoil = {
    Vertical = {7, 10},  
    Horizontal = {-1.75, 2.75},  
    Shake = 3,  
    AdsMultiplier = 0.05,  
    Seed = 3584,  
}
SWEP.Bullet = {
    Damage = {102, 85},  
    EffectiveRange = 250,  
    DropOffStartRange = 30,
    Range = 300,  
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
    IdleSway = 0.2,
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 10
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_sling",
    Angles = Angle(15,0,-180),
    Pos = Vector(9,-1,-1.5)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, 0)
    },
    TacStance = {
        Angles = Angle(-0.3, 0.05, -45),
        Pos = Vector(-2, 2, -1)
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
    
    RecoilMultiplier = 1,
    KickMultiplier = 1,
    AimKickMultiplier = 0.75
}

SWEP.Shell = "mwb_shelleject_7625x"

return MW2TFA.RegisterWeapon("mg_romeo700", SWEP)

