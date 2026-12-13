-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_p320.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_p320"
SWEP.ClassName = "mg_p320"

PrecacheParticleSystem("mwb_muzzle_pl_4")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("mwb_shell_eject")
PrecacheParticleSystem("AC_muzzle_pistol_smoke_barrel")
 


SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.45,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.25,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Drop")) end}
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.16, Callback = function(self) self:DoSound(Sound("MW19_P320.Raise_Open")) end},
            {Time = 0.6, Callback = function(self) self:DoSound(Sound("MW19_P320.Raise_Clse")) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_P320.Raise_First_End")) end}
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start")) end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_P320.Maginsert")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End")) end}
        }
    },

    ["Reload_Xmag"] = {
        Sequences = {"reload_xmag"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start")) end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_P320.Maginsert")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End")) end}
        }
    },

    ["Reload_XmagLrg"] = {
        Sequences = {"reload_xmaglrg"},
        Length = 1.5,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start")) end},
            {Time = 0.33, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_P320.Maginsert")) end},
            {Time = 1.03, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End")) end}
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 1,
        Fps = 30,
        MagLength = 0.6,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Xmag_Fast")) end},
            {Time = 0.85, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.53, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Xmag_Fast")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Xmag_Fast")) end}
        }
    },

    ["Reload_Xmag_Fast"] = {
        Sequences = {"reload_xmag_fast"},
        Length = 1,
        Fps = 30,
        MagLength = 0.6,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Xmag_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Xmag_Fast")) end},
            {Time = 0.85, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.53, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Xmag_Fast")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Xmag_Fast")) end}
        }
    },

    ["Reload_XmagLrg_Fast"] = {
        Sequences = {"reload_xmaglrg_fast"},
        Length = 1,
        Fps = 30,
        MagLength = 0.6,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Xmag_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Xmag_Fast")) end},
            {Time = 0.85, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.53, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Xmag_Fast")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Xmag_Fast")) end}
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 2,
        Fps = 30,
        MagLength = 1.3,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Empty")) end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Empty")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("MW19_P320.Maginsert_Empty")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Empty")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_P320.Charge")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Empty")) end}
        }
    },

    ["Reload_Empty_Xmag"] = {
        Sequences = {"reload_empty_xmag"},
        Length = 2,
        Fps = 30,
        MagLength = 1.3,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Empty_Xmag")) end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Empty_Xmag")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("MW19_P320.Maginsert_Empty_Xmag")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Empty_Xmag")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_P320.Charge")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Empty_Xmag")) end}
        }
    },

    ["Reload_Empty_XmagLrg"] = {
        Sequences = {"reload_empty_xmaglrg"},
        Length = 2,
        Fps = 30,
        MagLength = 1.3,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Empty_Xmag")) end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Empty_Xmag")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("MW19_P320.Maginsert_Empty_Xmag")) end},
            {Time = 1.33, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Empty_Xmag")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_P320.Charge")) end},
            {Time = 1.63, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Empty_Xmag")) end}
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 1.25,
        Fps = 30,
        MagLength = 0.6,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Empty_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Empty_Fast")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Empty_Fast")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("MW19_P320.Charge_Fast")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Empty_Fast")) end}
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"reload_empty_xmag_fast"},
        Length = 1.25,
        Fps = 30,
        MagLength = 0.6,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Empty_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Empty_Xmag_Fast")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Empty_Xmag_Fast")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("MW19_P320.Charge_Xmag_Fast")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Empty_Xmag_Fast")) end}
        }
    },

    ["Reload_Empty_XmagLrg_Fast"] = {
        Sequences = {"reload_empty_xmaglrg_fast"},
        Length = 1.25,
        Fps = 30,
        MagLength = 0.6,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_Start_Empty_Fast")) end},
            {Time = 1, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_P320.Magout_Empty_Xmag_Fast")) end},
            {Time = 0.5, Callback = function(self) self:DoSound(Sound("MW19_P320.Magin_Empty_Xmag_Fast")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("MW19_P320.Charge_Xmag_Fast")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_P320.Reload_End_Empty_Xmag_Fast")) end}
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Lastshot")) end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.ADS_Up")) end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.ADS_Down")) end}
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Inspect01")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_P320.Inspect02")) end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("MW19_P320.Inspect03")) end},
        }
    },

    ["Firemode_Auto"] = {
        Sequences = {"semi_off"},
        Length = 0.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Selectfire")) end}
        }
    },
    
    ["Firemode_Semi"] = {
        Sequences = {"semi_on"},
        Length = 0.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_P320.Selectfire")) end}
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
    self.Primary.Sound = Sound("weap_papa320_sup_plr")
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

    {"att_perk", "att_vm_pi_papa320_soh", "att_perk_fmj", "att_perk_ricochet", "att_perk_fastswap"},

    {"att_receiver"},

    {"attachment_vm_pi_papa320_mag", "attachment_vm_pi_papa320_mag_ext", "attachment_vm_pi_papa320_mag_ext2"},

    {"att_muzzle", "attachment_vm_pi_papa320_silencer", "att_vm_flashhider01_pstl", "att_vm_compensator01_pstl", "att_vm_muzzlebrake01_pstl",
    "att_vm_silencer01_pstl", "att_vm_silencer02_pstl", "att_vm_silencer04_pstl", "att_vm_oil_filter_suppressor"},

    {"att_sight", "att_vm_minireddot01", "att_vm_minireddot02", "att_vm_minireddot03"},

    {"attachment_vm_pi_papa320_slide", "attachment_vm_pi_papa320_slide_vented", "attachment_vm_pi_papa320_slide_black", 
     "attachment_vm_pi_papa320_barrel_ext"},

    {"att_laser", "att_vm_pi_papa320_laser01", "att_vm_pi_papa320_laser02", "att_vm_pi_papa320_laser03", "attachment_vm_laser_pstl_shoothouse"}
}

 

   

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
           
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 


 

if CLIENT then
    killicon.Add( "mg_p320", "VGUI/entities/mg_p320", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_pi_papa320")
end

SWEP.Base = "mg_base"

SWEP.PrintName = "M19"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Pistols"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_p320.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_p320.mdl")
SWEP.Trigger = {
    PressedSound = Sound("weap_papa320_fire_first"),
    ReleasedSound = Sound("weap_papa320_fire_disconnector"),
    Time = 0
}

SWEP.Slot = 1
SWEP.HoldType = "Pistol"

SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_pl_4",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
}

 
SWEP.Primary.Sound = Sound("weap_papa320_fire_plr")
SWEP.Primary.Ammo = "Pistol"  
SWEP.Primary.ClipSize = 17   
SWEP.Primary.Automatic = false 
SWEP.Primary.BurstRounds = 1   
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 331 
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
    Ads = 0,  
    Increase = 0.1,  
    AdsMultiplier = 0,  
    Max = 1.3,  
}

SWEP.Recoil = {
    Vertical = {0.07, 0.17},  
    Horizontal = {-0.034, 0.09},  
    Shake = 1.36,  
    AdsMultiplier = 0.5,  
    Seed = 610312  
}

SWEP.Bullet = {
    Damage = {27, 18},  
    DropOffStartRange = 10,
    EffectiveRange = 28,  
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
    Angles = Angle(0, 90, -90),
    Pos = Vector(4, -3, -3)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0.15, 0, 0)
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
            [0] = {Pos = Vector(-1, 0, 0), Angles = Angle(-10, -30, 0)},
            [1] = {Pos = Vector(-4, 0, 0), Angles = Angle(0, 30, 0)}
        }
    }
}

SWEP.Shell = "mwb_shelleject_9mm"

return MW2TFA.RegisterWeapon("mg_p320", SWEP)

