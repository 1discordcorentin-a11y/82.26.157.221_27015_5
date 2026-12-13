-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_glock.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_glock"
SWEP.ClassName = "mg_glock"

PrecacheParticleSystem("mwb_muzzle_pl_0")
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
        Length = 0.2,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.3,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Drop")) end}
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Raise_First_Up")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Raise_First_Slide")) end}
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 1.45,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.25, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert")) end},
            {Time = 0.95, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End")) end}
        }
    },

    ["Reload_XmagLrg"] = {
        Sequences = {"reload_xmaglrg"},
        Length = 1.45,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.25, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert")) end},
            {Time = 0.95, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End")) end}
        }
    },

    ["Reload_Xmag"] = {
        Sequences = {"reload_xmag"},
        Length = 1.45,
        Fps = 30,
        MagLength = 1,
        NextSequence = "Idle",
        Events = {
            {Time = 0.25, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout")) end},
            {Time = 0.8, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert")) end},
            {Time = 0.95, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End")) end}
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 1.13,
        Fps = 30,
        MagLength = 0.7,
        NextSequence = "Idle",
        Events = {
            {Time = 0.15, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.56, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Fast")) end}
        }
    },

    ["Reload_XmagLrg_Fast"] = {
        Sequences = {"reload_xmaglrg_fast"},
        Length = 1.13,
        Fps = 30,
        MagLength = 0.7,
        NextSequence = "Idle",
        Events = {
            {Time = 0.15, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.56, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Fast")) end}
        }
    },

    ["Reload_Xmag_Fast"] = {
        Sequences = {"reload_xmag_fast"},
        Length = 1.13,
        Fps = 30,
        MagLength = 0.7,
        NextSequence = "Idle",
        Events = {
            {Time = 0.15, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.56, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Fast")) end},
            {Time = 0.93, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Fast")) end}
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload_empty"},
        Length = 1.5,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_Start_Empty")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Empty")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Empty")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Empty")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Charge")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Empty")) end}
        }
    },

    ["Reload_Empty_Xmag"] = {
        Sequences = {"reload_empty_xmag"},
        Length = 1.85,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_Start_Empty")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Empty")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Empty")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Empty")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Charge")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Empty")) end}
        }
    },

    ["Reload_Empty_XmagLrg"] = {
        Sequences = {"reload_empty_xmaglrg"},
        Length = 1.85,
        Fps = 30,
        MagLength = 0.8,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_Start_Empty")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Empty")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Empty")) end},
            {Time = 0.9, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Empty")) end},
            {Time = 1.2, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Charge")) end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Empty")) end}
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_empty_fast"},
        Length = 1.1,
        Fps = 30,
        MagLength = 0.7,
        NextSequence = "Idle",
        Events = {
            {Time = 0.26, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Empty_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Empty_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Empty_Fast")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Charge_Fast")) end},
            {Time = 1.06, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Empty_Fast")) end}
        }
    },

    ["Reload_Empty_Xmag_Fast"] = {
        Sequences = {"reload_empty_xmag_fast"},
        Length = 1.1,
        Fps = 30,
        MagLength = 0.7,
        NextSequence = "Idle",
        Events = {
            {Time = 0.26, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Empty_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Empty_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Empty_Fast")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Charge_Fast")) end},
            {Time = 1.06, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Empty_Fast")) end}
        }
    },

    ["Reload_Empty_XmagLrg_Fast"] = {
        Sequences = {"reload_empty_xmaglrg_fast"},
        Length = 1.1,
        Fps = 30,
        MagLength = 0.7,
        NextSequence = "Idle",
        Events = {
            {Time = 0.26, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magout_Empty_Fast")) end},
            {Time = 0.7, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.SMG.Poly"), Vector(0, 0, 0)) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Maginsert_Empty_Fast")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Magin_Empty_Fast")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Charge_Fast")) end},
            {Time = 1.06, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Reload_End_Empty_Fast")) end}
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Lastshot")) end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.ADS_Up")) end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.3,
        Fps = 45,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.ADS_Down")) end}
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Inspect01")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Inspect02")) end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Inspect03")) end},
            {Time = 3.65, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Inspect04")) end}
        }
    },

    ["Firemode_Auto"] = {
        Sequences = {"semi_off"},
        Length = 0.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Selectfire")) end}
        }
    },
    
    ["Firemode_Semi"] = {
        Sequences = {"semi_on"},
        Length = 0.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_GLOCK.Selectfire")) end}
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
        Length = 0.4,  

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
    self.Primary.Sound = Sound("weap_golf21_sup_plr")
    self.Reverb.Sounds.Outside.Layer = Sound("Atmo_Pistol_Mag_Sup.Outside")
    self.Reverb.Sounds.Outside.Reflection = Sound("Reflection_ARSUP.Outside")
    self.Reverb.Sounds.Inside.Layer = Sound("Atmo_Pistol_Sup.Inside")
    self.Reverb.Sounds.Inside.Reflection = Sound("Reflection_ARSUP.Inside")
    self.ParticleEffects.MuzzleFlash = "mwb_suppressor_0"
end 
 
SWEP.Customization = {
    {"att_perk", "att_vm_pi_golf21_soh", "att_perk_fmj", "att_perk_ricochet", "att_perk_fastswap"}, 

    {"att_stock", "att_vm_pi_golf21_stock"},

    {"att_receiver"},
    
    {"att_vm_pi_golf21_slide", "att_vm_pi_golf21_slide_black", "att_vm_pi_golf21_slide_long", "att_vm_pi_golf21_slide_auto"},

    {"att_muzzle", "att_vm_flashhider01_pstl", "att_vm_compensator01_pstl", "att_vm_muzzlebrake01_pstl", "attachment_vm_pi_mike1911_muzzlebrake",
    "att_vm_silencer01_pstl", "att_vm_silencer02_pstl", "att_vm_silencer04_pstl", "att_vm_oil_filter_suppressor"},

    {"att_sight", "att_vm_minireddot01", "att_vm_minireddot02", "att_vm_minireddot03"},

    {"att_vm_pi_golf21_mag", "att_vm_pi_golf21_mag_xmags", "att_vm_pi_golf21_mag_xxmags"},

    {"att_laser", "att_vm_laser01_pstl", "att_vm_laser02_pstl", "att_vm_laser03_pstl"}
}

 

   




























































































































































































































































































 
    
if CLIENT then
    killicon.Add( "mg_glock", "VGUI/entities/mg_glock", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_pi_golf21")
end
  
SWEP.Base = "mg_base"

SWEP.PrintName = "X16" 
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Pistols"
SWEP.Spawnable = true 
SWEP.VModel = Model("models/viper/mw/weapons/v_glock.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_glock.mdl")
SWEP.Trigger = {
    PressedSound = Sound("weap_golf21_fire_first"),
    ReleasedSound = Sound("weap_golf21_fire_disconnector"),
    Time = 0
}
SWEP.Slot = 1
SWEP.HoldType = "Pistol"

SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_pl_0",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
    ["Ejection"] = "mwb_shell_eject", 
}


SWEP.Primary.Sound = Sound("weap_golf21_fire_plr")
SWEP.Primary.Ammo = "Pistol" 
SWEP.Primary.ClipSize = 13
SWEP.Primary.Automatic = false
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 309 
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
    Vertical = {0.1, 0.4},  
    Horizontal = {-0.05, 0.1},  
    Shake = 2,  
    AdsMultiplier = 0.5,  
    Seed = 610312  
}

SWEP.Bullet = {
    Damage = {31, 14},  
    EffectiveRange = 22,  
    DropOffStartRange = 7,
    Range = 100,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.6,  
        MaxCount = 3,  
        Thickness = 6,  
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
    Pos = Vector(12, -1.5, -3)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0.15, 0, 0)
    },
    TacStance = {
        Angles = Angle(-0.3, 0.05, -45),
        Pos = Vector(-2.25, 0, -1.75)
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
            [0] = {Pos = Vector(2, -3, 0), Angles = Angle(-30, -60, 0)},
            [1] = {Pos = Vector(-4, 0, 0), Angles = Angle(0, 30, 0)}
        }
    }
}

SWEP.Shell = "mwb_shelleject_45"

return MW2TFA.RegisterWeapon("mg_glock", SWEP)

