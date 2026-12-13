-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_charlie725.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_charlie725"
SWEP.ClassName = "mg_charlie725"

PrecacheParticleSystem("mwb_muzzle_sg_1")
PrecacheParticleSystem("mwb_muzzle_sg_3")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("mwb_shell_eject")
PrecacheParticleSystem("mwb_airflow_eject")
 


SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30,
        Events = {
        {Time = 0, Callback = function(self) self:EnableGrip() end},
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.charlie725.raise")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end} 
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.925,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.charlie725.drop")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end} 
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 0.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_raise_first_03")) end},
            {Time = 0.733, Callback = function(self) self:EnableGrip() end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_raise_first_02")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_raise_first_01")) end},
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 2.45,
        Fps = 30,
        MagLength = 1.35,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_02")) end},
            {Time = 2.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_06")) end},
            {Time = 1.267, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_04")) end},
            {Time = 1.733, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_05")) end},
            {Time = 0.567, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_03")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_01")) end},
            {Time = 2.233, Callback = function(self) self:EnableGrip() end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
        }
    },

    ["reload_scope"] = {
        Sequences = {"reload_scope"},
        Length = 2.45,
        Fps = 30,
        MagLength = 1.35,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_02")) end},
            {Time = 2.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_06")) end},
            {Time = 1.267, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_04")) end},
            {Time = 1.733, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_05")) end},
            {Time = 0.567, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_03")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_01")) end},
            {Time = 2.233, Callback = function(self) self:EnableGrip() end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
        }
    },
    
    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 1.75,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 20, 0)) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.367, Callback = function(self) self:EnableGrip() end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_02")) end},
            {Time = 0.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_03")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_01")) end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_06")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_04")) end},
            {Time = 1.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_05")) end},
        }
    },
    
    ["reload_scope_fast"] = {
        Sequences = {"reload_scope_fast"},
        Length = 1.75,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 20, 0)) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.367, Callback = function(self) self:EnableGrip() end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_02")) end},
            {Time = 0.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_03")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_01")) end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_06")) end},
            {Time = 0.933, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_04")) end},
            {Time = 1.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_fast_05")) end},
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 2.7,
        Fps = 30,
        MagLength = 1.5,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {
                Time = 0.35, 
                Callback = function(self) 
                    if (self.bShowShell2) then
                        self:DoParticle("Overheating", "shell_eject2")
                    end
                    self.bShowShell2 = false
                end
            },
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_045")) end},
            {Time = 2.367, Callback = function(self) self:EnableGrip() end},
            {Time = 2.333, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_06")) end},
            {Time = 1.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_04")) end},
            {Time = 2.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_05")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_03")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_01")) end},
        }
    },

    ["reload_empty_scope"] = {
        Sequences = {"reload_empty_scope"},
        Length = 2.7,
        Fps = 30,
        MagLength = 1.5,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {
                Time = 0.35, 
                Callback = function(self) 
                    if (self.bShowShell2) then
                        self:DoParticle("Overheating", "shell_eject2")
                    end
                    self.bShowShell2 = false
                end
            },
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_045")) end},
            {Time = 2.367, Callback = function(self) self:EnableGrip() end},
            {Time = 2.333, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_06")) end},
            {Time = 1.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_04")) end},
            {Time = 2.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_05")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_02")) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_03")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_01")) end},
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 2,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.15, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell2) then
                        self:DoParticle("Overheating", "shell_eject2")
                    end
                    self.bShowShell2 = false
                end
            },
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 0, Callback = function(self) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.433, Callback = function(self) self:EnableGrip() end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_02")) end},
            {Time = 0.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_03")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_01")) end},
            {Time = 1.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_06")) end},
            {Time = 1.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_04")) end},
            {Time = 1.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_05")) end},
        }
    },

    ["reload_empty_scope_fast"] = {
        Sequences = {"reload_empty_scope_fast"},
        Length = 2,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
            {
                Time = 0.15, 
                Callback = function(self) 
                    if (self.bShowShell1) then
                        self:DoParticle("Overheating", "shell_eject1")
                    end
                    self.bShowShell1 = false
                end
            },
            {
                Time = 0.25, 
                Callback = function(self) 
                    if (self.bShowShell2) then
                        self:DoParticle("Overheating", "shell_eject2")
                    end
                    self.bShowShell2 = false
                end
            },
            {Time = 0.75, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_Casings.Shotgun"), Vector(35, 90, 0)) end},
            {Time = 0, Callback = function(self) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
            {Time = 1.433, Callback = function(self) self:EnableGrip() end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_02")) end},
            {Time = 0.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_03")) end},
            {Time = 0.0, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_01")) end},
            {Time = 1.533, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_06")) end},
            {Time = 1.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_04")) end},
            {Time = 1.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_reload_empty_fast_05")) end},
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
            {Time = 0, Callback = function(self) self:EnableGrip() end} 
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.charlie725.ads.up")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end} 
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.charlie725.ads.down")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end} 
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end} ,
            {Time = 0, Callback = function(self) self:EnableGrip() end} 
        }
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop",  
         
        Events = {
        {Time = 0, Callback = function(self) self:EnableGrip() end} 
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

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 3.667, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_04")) end},
            {Time = 4.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_05")) end},
            {Time = 1.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_02")) end},
            {Time = 2.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_03")) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_01")) end},
            {Time = 0.133, Callback = function(self) self:DisableGrip() end},
            {Time = 4.467, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["inspect_scope"] = {
        Sequences = {"inspect_scope"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 3.667, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_04")) end},
            {Time = 4.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_05")) end},
            {Time = 1.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_02")) end},
            {Time = 2.5, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_03")) end},
            {Time = 0.033, Callback = function(self) self:DoSound(Sound("wfoly_plr_sh_charlie725_inspect_01")) end},
            {Time = 0.133, Callback = function(self) self:DisableGrip() end},
            {Time = 4.467, Callback = function(self) self:EnableGrip() end},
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
            {Time = 0, Callback = function(self) self:EnableGrip() end} 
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
    self.Primary.Sound = Sound("mw19.charlie725.fire.s")
    self.Reverb = {
        RoomScale = 50000,
        Sounds = {
            Outside = {
                Layer = Sound("Atmo_Shotgun2.Outside"),
                Reflection = Sound("Reflection_ARSUP.Outside")
            },
    
            Inside = { 
                Layer = Sound("Reflection_ARSUP.Inside"),
                Reflection = Sound("Reflection_ShotgunSUP.Inside")
            }
        }
    }
    self.ParticleEffects.MuzzleFlash = "mwb_suppressor_0"
end

function SWEP:doDBStats()
    self.Primary.TrailingSound = Sound("wpn_shotgun_fire_lyr")
    self.ParticleEffects.MuzzleFlash = "AC_muzzle_shotgun_db"
end

SWEP.Customization = {
    {"att_perk", "attachment_vm_sh_charlie725_perk_soh", "att_perk_hip"}, 

    {"att_receiver"},

    {"attachment_vm_sh_charlie725_barrel", "attachment_vm_sh_charlie725_barrel_sawnoff", "attachment_vm_sh_charlie725_barrel_mid",
    "attachment_vm_sh_charlie725_barrel_long"},

    {"attachment_vm_sh_charlie725_guard", "attachment_vm_sh_charlie725_forendtactical", "attachment_vm_sh_charlie725_forendstable",
    "attachment_vm_sh_charlie725_foreendlight"},

    {"att_ammo_default", "att_ammo_db", "att_ammo_flechette",
    "att_ammo_he", "att_ammo_slugs"},

    {"attachment_vm_sh_charlie725_stock", "attachment_vm_sh_charlie725_stock_sawnoff", "attachment_vm_sh_charlie725_stocklight", 
    "attachment_vm_sh_charlie725_stockstable","attachment_vm_sh_charlie725_stocktactical"},

    {"att_muzzle", "attachment_vm_sh_charlie725_comp", "attachment_vm_sh_charlie725_flashhider", "attachment_vm_sh_charlie725_muzzlebrake", 
    "attachment_vm_sh_charlie725_muzzlemelee", "attachment_vm_sh_charlie725_silencer01", "attachment_vm_sh_charlie725_silencer02", 
    "attachment_vm_sh_charlie725_silencer03"},

    {"att_sight", "att_vm_2x_west02_holo", "att_vm_2x_west02", "att_vm_reflex_02", "att_vm_minireddot01_tall", "att_vm_minireddot02_tall", "att_vm_minireddot03_tall",
    "att_vm_holo_west01", "att_vm_holo_west02", "att_vm_holo_east01", "att_vm_reflex_east01",
    "att_vm_reflex_east02_tall", "att_vm_reflex_west02_tall", "att_vm_reflex_west03",
    "att_vm_thermal_east01", "att_vm_thermal_west01", "att_vm_thermal_east01_hybrid",
    "att_vm_hybrid_west01", "att_vm_reflex_west04", "att_vm_charlie725_2x_west01",
    "att_vm_hybrid_west03", "att_vm_4x_east01_tall",
    "att_vm_4x_west01_tall", "att_vm_4x_west02_tall",
    "att_vm_charlie725_scope_mike14", "att_vm_charlie725_scope_vz", "attachment_vm_sn_charlie725_scope"},

    {"att_laser", "attachment_vm_sh_charlie725_laser01", "attachment_vm_sh_charlie725_laser02", "attachment_vm_sh_charlie725_laser03"},
    
    {"att_grip", "attachment_vm_sh_charlie725_angledgrip01", "attachment_vm_sh_charlie725_angledgrip02", "attachment_vm_sh_charlie725_stubbygrip01", 
    "attachment_vm_sh_charlie725_stubbygrip02", "attachment_vm_sh_charlie725_vertgrip01", "attachment_vm_sh_charlie725_vertgrip02", 
    "attachment_vm_sh_charlie725_vertgrip03"},
}

 

   

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

if CLIENT then
    killicon.Add( "mg_charlie725", "VGUI/entities/mg_charlie725", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_sh_charlie725")
end

SWEP.Base = "mg_base"
SWEP.GripPoseParameters = {"grip_ang_offset", "grip_vert_offset"}

SWEP.PrintName = "725"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Shotguns"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_charlie725.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_charlie725.mdl")

SWEP.Trigger = {
    PressedSound = Sound("weap_sh_charlie725_fire_first_plr"),
    ReleasedSound = Sound("weap_sh_charlie725_disconnector_plr"),
    Time = 0
}

SWEP.Slot = 3 
SWEP.HoldType = "Rifle"

SWEP.Primary.Sound = Sound("mw19.charlie725.fire")
SWEP.Primary.Ammo = "Buckshot"
SWEP.Primary.ClipSize = 2
SWEP.Primary.Automatic = true
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 343  
SWEP.CanChamberRound = false  
SWEP.CanDisableAimReload = true
  
SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_sg_1",
    ["MuzzleFlash_DB"] = "mwb_muzzle_sg_3",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
    ["Overheating"] = "mwb_airflow_eject", 
}

SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_Sniper.Outside"),
            Reflection = Sound("Reflection_Shotgun.Outside")
        },

        Inside = { 
            Layer = Sound("Atmo_Shotgun.Inside"),
            Reflection = Sound("Reflection_Sniper.Inside")
        }
    }
}

SWEP.Firemodes = {

    [1] = {
        Name = "Break-Action",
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
    TemperatureCooldown = 100  
}

SWEP.Cone = {
    Hip = 0.5,  
    Ads = 0.25,  
    TacStance = 0.35,  
    Increase = 0.12,  
    TacStanceMultiplier = 0.7,  
    AdsMultiplier = 0,  
    Max = 2.3,  
}

SWEP.Recoil = {
    Vertical = {4, 3.5},  
    Horizontal = {-0.8, 1.8},  
    Shake = 4,  
    AdsMultiplier = 0.5,  
    Seed = 79852,  
}

SWEP.Bullet = {
    Damage = {132, 51},  
    EffectiveRange = 20,  
    DropOffStartRange = 20,
    Range = 40,  
    Tracer = false,  
    NumBullets = 6,  
    PhysicsMultiplier = 1.7,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.97,  
        MaxCount = 0,  
        Thickness = 16,  
    }
}

SWEP.Zoom = {
    IdleSway = 0.1,
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 15
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_sling",
    Angles = Angle(0,100,-90),
    Pos = Vector(7,-2,-9)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 3, 0)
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
            [0] = {Pos = Vector(0, 3, 3), Angles = Angle(40, 0, -30)},
            [1] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 20, 0)},
            [1] = {Pos = Vector(4, 0, 1.5), Angles = Angle(10, -20, 0)}
        }
    },
}

SWEP.Shell = "mwb_shelleject_12g"

local BaseClass = MW2TFA.MWWeaponShim

return MW2TFA.RegisterWeapon("mg_charlie725", SWEP)

