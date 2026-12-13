-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_m9.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_m9"
SWEP.ClassName = "mg_m9"

PrecacheParticleSystem("mwb_muzzle_pl_1")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("mwb_shell_eject")
PrecacheParticleSystem("AC_muzzle_pistol_smoke_barrel")
 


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
        Length = 0.2,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.35,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Drop")) end}
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 0.8,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Raise_First.Up")) end},
            {Time = 0.4, Callback = function(self) self:DoSound(Sound("MW19_M9.Raise_First.Hammer")) end},
            {Time = 0.53, Callback = function(self) self:DoSound(Sound("MW19_M9.Raise_First.End")) end}
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) end}, 
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start")) end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout")) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("MW19_M9.Maginsert")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin")) end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End")) end},
            {Time = 1.53, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Xmag"] = {
        Sequences = {"reload_xmag"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) end},
            {Time = 0, Callback = function(self) end},
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Xmag")) end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Xmag")) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Xmag")) end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Xmag")) end},
            {Time = 1.53, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_XmagLrg"] = {
        Sequences = {"reload_xmaglrg"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) end},
            {Time = 0, Callback = function(self) end},
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_XmagLrg")) end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_XmagLrg")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_XmagLrg")) end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_XmagLrg")) end},
            {Time = 1.53, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.26, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Fast")) end},
            {Time = 0.6, Callback = function(self) self:DoSound(Sound("MW19_M9.Maginsert_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Fast")) end},
            {Time = 1, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Xmag_Fast"] = {
        Sequences = {"reload_xmag_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Xmag_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.26, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Xmag_Fast")) end},
            {Time = 0.6, Callback = function(self) self:DoSound(Sound("MW19_M9.Maginsert_Xmag_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Xmag_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Xmag_Fast")) end},
            {Time = 1, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_XmagLrg_Fast"] = {
        Sequences = {"reload_xmaglrg_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_XmagLrg_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.26, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_XmagLrg_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_XmagLrg_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_XmagLrg_Fast")) end},
            {Time = 1, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 1.8,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Empty")) end},
            {Time = 0.23, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Empty")) end},
            {Time = 0.5, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Empty")) end},
            {Time = 1.26, Callback = function(self) self:DoSound(Sound("MW19_M9.Charge")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Empty")) end},
            {Time = 1.63, Callback = function(self) self:EnableGrip() end}
        }
    }, 

    ["Reload_Empty_Xmag"] = {
        Sequences = {"reload_empty_xmag"},
        Length = 1.8,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Empty_Xmag")) end},
            {Time = 0.23, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Empty_Xmag")) end},
            {Time = 0.5, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Empty_Xmag")) end},
            {Time = 1.26, Callback = function(self) self:DoSound(Sound("MW19_M9.Charge_Xmag")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Empty")) end},
            {Time = 1.63, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_XmagLrg"] = {
        Sequences = {"reload_empty_xmaglrg"},
        Length = 1.8,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Empty_Xmag")) end},
            {Time = 0.23, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Empty_XmagLrg")) end},
            {Time = 0.5, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Empty_XmagLrg")) end},
            {Time = 1.26, Callback = function(self) self:DoSound(Sound("MW19_M9.Charge_XmagLrg")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Empty")) end},
            {Time = 1.63, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Empty_Fast")) end},
            {Time = 0.23, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Empty_Fast")) end},
            {Time = 0.5, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Empty_Fast")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_M9.Charge_Fast")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Empty_Fast")) end},
            {Time = 1, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"reload_empty_xmag_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Empty_Xmag_Fast")) end},
            {Time = 0.23, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Empty_Xmag_Fast")) end},
            {Time = 0.5, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Empty_Xmag_Fast")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_M9.Charge_Fast")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Empty_Xmag_Fast")) end},
            {Time = 1, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty_XmagLrg_Fast"] = {
        Sequences = {"reload_empty_xmaglrg_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_Start_Empty_XmagLrg_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_M9.Magout_Empty_XmagLrg_Fast")) end},
            {Time = 0.5, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("MW19_M9.Magin_Empty_XmagLrg_Fast")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("MW19_M9.Charge_Empty_XmagLrg_Fast")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_M9.Reload_End_Empty_XmagLrg_Fast")) end},
            {Time = 1, Callback = function(self) self:EnableGrip() end}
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
                self:EnableGrip() 
                end},
                {Time = 0, Callback = function(self) self:EnableGrip() end}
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
                    self:DoParticle("Ejection", "shell_eject")
                    self:DoEjection("shell_eject")
                end
            },
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Lastshot")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.ADS_Up")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.ADS_Down")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end}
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
        Length = 0.2,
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
            {Time = 0.066, Callback = function(self) self:DisableGrip() end}, 
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M9.Inspect01")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_M9.Inspect02")) end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("MW19_M9.Inspect03")) end},
            {Time = 3.65, Callback = function(self) self:DoSound(Sound("MW19_M9.Inspect04")) end},
            {Time = 3.9, Callback = function(self) self:EnableGrip() end}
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Miss_Small")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Melee_Hit"] = {
        Sequences = {"melee_hit_01", "melee_hit_02", "melee_hit_03"},
        Length = 0.3,  

        Damage = 45,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Flesh_Small")) end},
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
        Length = 0.2,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },
}
 
 


function SWEP:doSuppressorStats()
    self.Primary.Sound = Sound("weap_mike9a3_sup_plr")
    self.Reverb = {
        RoomScale = 50000,
        Sounds = {
            Outside = {
                Layer = Sound("Atmo_Pistol_Mag_Sup.Outside"),
                Reflection = Sound("Reflection_ARSUP.Outside")
            },
    
            Inside = { 
                Layer = Sound("Atmo_Pistol_Sup.Inside"),
                Reflection = Sound("Reflection_ARSUP.Inside")
            }
        }
    }
    self.ParticleEffects.MuzzleFlash = "mwb_suppressor_0"
end

SWEP.Customization = {

    {"att_perk", "att_vm_pi_mike9_soh", "att_perk_fmj", "att_perk_ricochet", "att_perk_fastswap"},

    {"att_receiver"},

    {"attachment_vm_pi_mike9_mag", "attachment_vm_pi_mike9_xmags", "attachment_vm_pi_mike9_xmagslrg"},
    
    {"attachment_vm_pi_mike9_pgrip",
     "attachment_vm_pi_mike9_pstlgrpcust", "attachment_vm_pi_mike9_pstlgrplght"},

    {"att_grip", "attachment_vm_pi_mike9_gripvert"},

    {"att_stock", "attachment_vm_pi_mike9_stock"},

    {"att_muzzle", "att_vm_flashhider01_pstl", "att_vm_compensator01_pstl", "att_vm_muzzlebrake01_pstl", "attachment_vm_pi_mike9_compensator",
    "att_vm_silencer01_pstl", "att_vm_silencer02_pstl", "att_vm_silencer04_pstl", "att_vm_oil_filter_suppressor"},

    {"att_sight", "att_vm_minireddot01", "att_vm_minireddot02", "att_vm_minireddot03", "att_vm_holo_west02", "att_vm_holo_east01", "att_vm_reflex_east01",
    "att_vm_reflex_east02_tall", "att_vm_reflex_west02_tall", "att_vm_reflex_west03",
    "att_vm_4x_east01_tall", "att_vm_4x_west01_tall", "attachment_vm_pi_mike9_scope"},

    {"attachment_vm_pi_mike9_barrel", "attachment_vm_pi_mike9_barrel_black", 
    "attachment_vm_pi_mike9_barlong" , "attachment_vm_pi_mike9_barlight",
    "attachment_vm_pi_mike9_barauto"},

    {"att_laser", "att_vm_pi_mike9_laser01", "att_vm_pi_mike9_laser02", "att_vm_pi_mike9_laser03"}
}

 

   

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 

 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
          
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 


 

if CLIENT then
    killicon.Add( "mg_m9", "VGUI/entities/mg_m9", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_pi_mike9")
end

SWEP.Base = "mg_base"

SWEP.PrintName = "Renetti"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Pistols"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_m9.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_m9.mdl")
SWEP.Trigger = {
    PressedSound = Sound("weap_mike9a3_fire_first"),
    ReleasedSound = Sound("weap_mike9a3_fire_disconnector"),
    Time = 0
}
SWEP.Slot = 1
SWEP.HoldType = "Pistol"
 
SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_pl_1",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
}


SWEP.Primary.Sound = Sound("weap_mike9a3_fire_plr")
SWEP.Primary.Ammo = "Pistol"
SWEP.Primary.ClipSize = 15 
SWEP.Primary.Automatic = false
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 315
SWEP.CanChamberRound = true

SWEP.Reverb = {
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("Atmo_Pistol.Outside"),
            Reflection = Sound("Reflection_Pistol.Outside")
        },

        Inside = { 
            Layer = Sound("Atmo_Pistol.Inside"),
            Reflection = Sound("Reflection_Pistol.Inside")
        }
    }
}

SWEP.Firemodes = {
    [1] = {
        Name = "Semi Auto",
        OnSet = function()
            return nil
        end
    },
}

SWEP.BarrelSmoke = {
    Particle = "AC_muzzle_pistol_smoke_barrel",
    Attachment = "muzzle",
    ShotTemperatureIncrease = 20,
    TemperatureThreshold = 100,  
    TemperatureCooldown = 40  
}

SWEP.Cone = {
    Hip = 0.3,  
    TacStance = false,  
    Ads = 0,  
    Increase = 0.1,  
    TacStanceMultiplier = 0.8,  
    AdsMultiplier = 0,  
    Max = 1.3,  
}

SWEP.Recoil = {
    Vertical = {0.05, 0.2},  
    Horizontal = {-0.08, 0.12},  
    Shake = 2,  
    AdsMultiplier = 0.5,  
    Seed = 610312  
}
 
SWEP.Bullet = {
    Damage = {28, 17},  
    EffectiveRange = 25,  
    DropOffStartRange = 10,  
    Range = 100,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.75,  
        MaxCount = 3,  
        Thickness = 7,  
    } 
}

SWEP.Zoom = {
    IdleSway = 0.2,
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 15
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_pistol_offset", 
    Angles = Angle(0, 0, 180),
    Pos = Vector(12.5, -1, -3.3)
}

SWEP.ViewModelOffsets = { 
    Aim = { 
        Angles = Angle(0, 0, 0),
        Pos = Vector(0.15, -2, -0.05)
    },
    TacStance = {
        Angles = Angle(-0.3, 0.05, -45),
        Pos = Vector(-2.25, 0, -1.5)
    },
    Idle = { 
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, 0)
    },
    Inspection = {
        Bone = "tag_pistol_offset",
        X = {
            [0] = {Pos = Vector(0, 2, -2), Angles = Angle(30, 0, -30)},
            [1] = {Pos = Vector(0, 0, 0), Angles = Angle(0, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(2, 0, 0), Angles = Angle(-30, -30, 0)},
            [1] = {Pos = Vector(-4, 0, 0), Angles = Angle(0, 30, 0)}
        }
    }
}
 
SWEP.Shell = "mwb_shelleject_9mm"
  
SWEP.GripPoseParameters = {"grip_offset"}

return MW2TFA.RegisterWeapon("mg_m9", SWEP)

