-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_makarov.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_makarov"
SWEP.ClassName = "mg_makarov"

PrecacheParticleSystem("mwb_muzzle_pl_3")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("AC_muzzle_pistol_smoke_barrel")
 


SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.4,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Drop")) end}
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Start")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Magout")) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Magin")) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.End")) end}
        }
    },

    ["Equip_Drum"] = {
        Sequences = {"draw_first_drum"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Start")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Magout")) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Magin")) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.End")) end}
        }
    },

    ["Equip_Drum"] = {
        Sequences = {"draw_first_drum"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Start")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Magout")) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.Magin")) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.First_Raise.End")) end}
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 1.66,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin")) end},
            {Time = 1.36, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End")) end}
        }
    },

    ["Reload_Xmag"] = {
        Sequences = {"reload_xmag"},
        Length = 1.66,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin")) end},
            {Time = 1.36, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End")) end}
        }
    },

    ["Reload_XmagLrg"] = {
        Sequences = {"reload_xmaglrg"},
        Length = 2.06,
        Fps = 30,
        MagLength = 1.5,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Xmaglrg")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Xmaglrg")) end},
            {Time = 1.23, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Maginsert_Xmaglrg")) end},
            {Time = 1.56, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Xmaglrg")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Xmaglrg")) end}
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Fast")) end},
            {Time = 0.95, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Fast")) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Fast")) end}
        }
    },

    ["Reload_Xmag_Fast"] = {
        Sequences = {"reload_xmag_fast"},
        Length = 1.2,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Fast")) end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Fast")) end},
            {Time = 0.95, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Fast")) end}
        }
    },

    ["Reload_XmagLrg_Fast"] = {
        Sequences = {"reload_xmaglrg_fast"},
        Length = 1.6,
        Fps = 30,
        MagLength = 1.15,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Fast_XmagLrg")) end},
            {Time = 0.23, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Fast_XmagLrg")) end},
            {Time = 0.95, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Maginsert_Fast_XmagLrg")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Fast_XmagLrg")) end},
            {Time = 1.23, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Fast_XmagLrg")) end}
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 2.26,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Empty")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Empty")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Maginsert_Empty")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Empty")) end},
            {Time = 1.56, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Charge")) end},
            {Time = 1.86, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Empty")) end}
        }
    },

    ["Reload_Empty_Xmag"] = {
        Sequences = {"reload_empty_xmag"},
        Length = 2.26,
        Fps = 30,
        MagLength = 1.1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Empty")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Empty")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Maginsert_Empty")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Empty")) end},
            {Time = 1.56, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Charge")) end},
            {Time = 1.86, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Empty")) end}
        }
    },

    ["Reload_Empty_XmagLrg"] = {
        Sequences = {"reload_empty_xmaglrg"},
        Length = 2.53,
        Fps = 30,
        MagLength = 1.5,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Empty_XmagLrg")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Empty_XmagLrg")) end},
            {Time = 1.23, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Maginsert_Empty_XmagLrg")) end},
            {Time = 1.53, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Empty_XmagLrg")) end},
            {Time = 1.73, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Charge_XmagLrg")) end},
            {Time = 2.33, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Empty_XmagLrg")) end}
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 1.36,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Empty_Fast")) end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Empty_Fast")) end},
            {Time = 0.95, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Empty_Fast")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Charge_Fast")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Empty_Fast")) end}
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"reload_empty_xmag_fast"},
        Length = 1.36,
        Fps = 30,
        MagLength = 0.9,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_Empty_Fast")) end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_Empty_Fast")) end},
            {Time = 0.95, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_Empty_Fast")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Charge_Fast")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_Empty_Fast")) end}
        }
    },

    ["Reload_Empty_XmagLrg_Fast"] = {
        Sequences = {"reload_empty_xmaglrg_fast"},
        Length = 1.8,
        Fps = 30,
        MagLength = 1.15,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_Start_XmagLrg_Fast")) end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magout_XmagLrg_Fast")) end},
            {Time = 0.95, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Metal"), Vector(0, 0, 0)) end},
            {Time = 1.06, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Magin_XmagLrg_Fast")) end},
            {Time = 1.46, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Charge_XmagLrg_Fast")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Reload_End_XmagLrg_Fast")) end}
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
            }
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Lastshot")) end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M1911.ADS_Up")) end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_M1911.ADS_Down")) end}
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 30
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 30,
        NextSequence = "Sprint_Loop"  
         
    },

    ["Sprint_Out"] = {
        Sequences = {"sprint_out"},
        Length = 0.2,
        Fps = 30,
        NextSequence = "Idle",
    },

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect01")) end},
            {Time = 1.16, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect02")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect03")) end},
            {Time = 3.1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect04")) end}
        }
    },

    ["Inspect_Xmag"] = {
        Sequences = {"inspect_xmag"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect01")) end},
            {Time = 1.16, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect02")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect03")) end},
            {Time = 3.1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect04")) end}
        }
    },

    ["Inspect_Drum"] = {
        Sequences = {"inspect_drum"},
        Length = 5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect01_Drum")) end},
            {Time = 1.16, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect02_Drum")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect03_Drum")) end},
            {Time = 3.1, Callback = function(self) self:DoSound(Sound("MW19_Makarov.Inspect04_Drum")) end}
        }
    },

    ["Jog_Out"] = {
        Sequences = {"jog_out"},
        Fps = 30,
        NextSequence = "Idle"
    },

    ["Jump"] = {
        Sequences = {"jump"},
        Fps = 15,
        NextSequence = "Idle"
    },

    ["Land"] = {
        Sequences = {"jump_land"},
        Fps = 30,
        NextSequence = "Idle"
    },

    ["Melee"] = {
        Sequences = {"melee_miss_01", "melee_miss_02", "melee_miss_03"},
        Length = 0.6,  

        Size = 15,
        Range = 40,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Miss_Small")) end}
        }
    },

    ["Melee_Hit"] = {
        Sequences = {"melee_hit_01", "melee_hit_02", "melee_hit_03"},
        Length = 0.3,  

        Damage = 45,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Flesh_Small")) end}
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
    self.Primary.Sound = Sound("weap_mike_sup_plr")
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

    {"att_perk", "att_vm_pi_mike_soh", "att_perk_fmj", "att_perk_ricochet", "att_perk_fastswap"},

    {"att_stock", "attachment_vm_pi_mike_stockl", "attachment_vm_pi_mike_stockh"},

    {"attachment_vm_pi_mike_mag", "attachment_vm_pi_mike_xmags", "attachment_vm_pi_mike_drummag"},
    
    {"attachment_vm_pi_mike_grip", "attachment_vm_pi_mike_pistolgrip01", 
    "attachment_vm_pi_mike_pistolgrip02", "attachment_vm_pi_mike_pistolgrip03"},

    {"att_muzzle", "att_vm_flashhider01_pstl", "att_vm_compensator01_pstl", "att_vm_muzzlebrake01_pstl", 
    "att_vm_silencer01_pstl", "att_vm_silencer02_pstl", "att_vm_silencer04_pstl", "att_vm_oil_filter_suppressor"},

    {"att_sight", "att_vm_minireddot01", "att_vm_minireddot02", "att_vm_minireddot03"},

    {"attachment_vm_pi_mike_barrel", "attachment_vm_pi_mike_barsil", "attachment_vm_pi_mike_barlight", "attachment_vm_pi_mike_barauto"},

    {"att_laser", "att_vm_pi_mike_laser01", "att_vm_pi_mike_laser02", "att_vm_pi_mike_laser03"}
}

 

   

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
        
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

if CLIENT then
    killicon.Add( "mg_makarov", "VGUI/entities/mg_makarov", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_pi_mike")
end

SWEP.Base = "mg_base"

SWEP.PrintName = "Sykov"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Pistols"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_makarov.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_makarov.mdl")
SWEP.Trigger = {
    PressedSound = Sound("weap_mike_fire_first"),
    ReleasedSound = Sound("weap_mike_fire_disconnector"),
    Time = 0
}
SWEP.Slot = 1
SWEP.HoldType = "Pistol"

SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_pl_3",
    ["MuzzleFlash_Suppressor"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject",
}

SWEP.Primary.Sound = Sound("weap_mike_fire_plr")
SWEP.Primary.Ammo = "Pistol"
SWEP.Primary.ClipSize = 12
SWEP.Primary.Automatic = false
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 335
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
    }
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
    TacStanceMultiplier = 0.7,  
    AdsMultiplier = 0,  
    Max = 1.3,  
}

SWEP.Recoil = {
    Vertical = {0, 0.05},  
    Horizontal = {-0.5, 1},  
    Shake = 1.6,  
    AdsMultiplier = 0.5,  
    Seed = 6954  
}

SWEP.Bullet = {
    Damage = {25, 15},  
    DropOffStartRange = 8,
    EffectiveRange = 25,  
    Range = 100,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.6,  
        MaxCount = 3,  
        Thickness = 5,  
    }
}

SWEP.Zoom = {
    IdleSway = 0.2,
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 13
    } 
}
 
SWEP.WorldModelOffsets = { 
    Bone = "tag_pistol_offset",
    Angles = Angle(0, 90, -90),
    Pos = Vector(3, -3, -1.5)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0.15, 0, 0)
    },
    TacStance = {
        Angles = Angle(-0.3, 0.05, -45),
        Pos = Vector(-2, 0, -1.25)
    },
    Idle = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, 0)
    },
    Inspection = {
        Bone = "tag_pistol_offset",
        X = {
            [0] = {Pos = Vector(-2, 2, 0), Angles = Angle(30, 0, -30)},
            [1] = {Pos = Vector(-1, 0, 0), Angles = Angle(0, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, -30, 0)},
            [1] = {Pos = Vector(0, 0, 1), Angles = Angle(0, 30, 0)}
        }
    }
}

SWEP.Shell = "mwb_shelleject_9mm"

local BaseClass = MW2TFA.MWWeaponShim

return MW2TFA.RegisterWeapon("mg_makarov", SWEP)

