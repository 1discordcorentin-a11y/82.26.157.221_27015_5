-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_357.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_357"
SWEP.ClassName = "mg_357"

PrecacheParticleSystem("mwb_muzzle_pl_5")
PrecacheParticleSystem("mwb_suppressor_0")
PrecacheParticleSystem("AC_muzzle_pistol_smoke_barrel")
 


SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_357.Raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.4,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_357.Drop")) end}
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.5,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_357.Raise_First.Up")) end},
            {Time = 0.4, Callback = function(self) self:DoSound(Sound("MW19_357.Raise_First.Open")) end},
            {Time = 0.4, Callback = function(self) self:DoSound(Sound("MW19_357.Raise_First.Close")) end},
            {Time = 0.53, Callback = function(self) self:DoSound(Sound("MW19_357.Raise_First.End")) end}
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 3,
        Fps = 30,
        MagLength = 2.2,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_Start")) end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("MW19_357.Open")) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_357.Ejectorrod")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_357.Shelleject")) end},
            {Time = 1.96, Callback = function(self) self:DoSound(Sound("MW19_357.Speedloader")) end},
            {Time = 2.56, Callback = function(self) self:DoSound(Sound("MW19_357.Close")) end},
            {Time = 2.7, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_End")) end}
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 2,
        Fps = 30,
        MagLength = 1.33,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_Start_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_357.Open_Fast")) end},
            {Time = 0.4, Callback = function(self) self:DoSound(Sound("MW19_357.Ejectorrod_Fast")) end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("MW19_357.Shelleject_Fast")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_357.Speedloader_Fast")) end},
            {Time = 1.45, Callback = function(self) self:DoSound(Sound("MW19_357.Close_Fast")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_End_Fast")) end}
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload"},
        Length = 3,
        Fps = 30,
        MagLength = 2.2,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_Start")) end},
            {Time = 0.36, Callback = function(self) self:DoSound(Sound("MW19_357.Open")) end},
            {Time = 0.63, Callback = function(self) self:DoSound(Sound("MW19_357.Ejectorrod")) end},
            {Time = 0.73, Callback = function(self) self:DoSound(Sound("MW19_357.Shelleject")) end},
            {Time = 1.96, Callback = function(self) self:DoSound(Sound("MW19_357.Speedloader")) end},
            {Time = 2.56, Callback = function(self) self:DoSound(Sound("MW19_357.Close")) end},
            {Time = 2.7, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_End")) end}
        }
    },


    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 2,
        Fps = 30,
        MagLength = 1.33,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_Start_Fast")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("MW19_357.Open_Fast")) end},
            {Time = 0.4, Callback = function(self) self:DoSound(Sound("MW19_357.Ejectorrod_Fast")) end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("MW19_357.Shelleject_Fast")) end},
            {Time = 0.96, Callback = function(self) self:DoSound(Sound("MW19_357.Speedloader_Fast")) end},
            {Time = 1.45, Callback = function(self) self:DoSound(Sound("MW19_357.Close_Fast")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("MW19_357.Reload_End_Fast")) end}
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
            }
        }
    },

    ["Charge"] = {
        Sequences = {"charge"},
        Fps = 60,
        NextSequence = "Idle"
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
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW19_357.Inspect01")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("MW19_357.Inspect02")) end},
            {Time = 2, Callback = function(self) self:DoSound(Sound("MW19_357.Inspect03")) end},
            {Time = 3.65, Callback = function(self) self:DoSound(Sound("MW19_357.Inspect04")) end}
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
        Sequences = {"melee_miss_01", "melee_miss_02"},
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
        Sequences = {"melee_hit_01", "melee_hit_02"},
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
    self.Primary.Sound = Sound("MW19_Deagle.Fire_S")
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

    {"att_perk", "att_vm_pi_cpapa_soh", "att_perk_fmj", "att_perk_ricochet", "att_perk_fastswap"},

    {"att_receiver"},

    {"attachment_vm_pi_cpapa_mag", "attachment_vm_pi_cpapa_loader_snake"},
    
    {"att_stock", "att_vm_pi_cpapa_stock01", "att_vm_pi_cpapa_stock02"},

    {"att_muzzle", "att_vm_flashhider01_pstl", "att_vm_compensator01_pstl", "att_vm_muzzlebrake01_pstl", "att_vm_oil_filter_suppressor"},

    {"att_sight", "attachment_vm_pi_cpapa_scope", "att_vm_minireddot01", "att_vm_minireddot02", "att_vm_minireddot03"},

    {"att_vm_pi_cpapa_barrel01", "att_vm_pi_cpapa_barrel_long", "att_vm_pi_cpapa_barrel_short", "att_vm_pi_cpapa_barrel02"},

    {"att_laser", "att_vm_pi_cpapa_laser01", "att_vm_pi_cpapa_laser02", "att_vm_pi_cpapa_laser03"}
}

 

   










































































































































































































































































































































































 


  

if CLIENT then
    killicon.Add( "mg_357", "VGUI/entities/mg_357", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_pi_cpapa")
end

SWEP.Base = "mg_base"
 
SWEP.PrintName = ".357"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Pistols"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_357.mdl")
SWEP.WorldModel = Model("models/viper/mw/weapons/w_357.mdl")


SWEP.Slot = 1
SWEP.HoldType = "Revolver"

SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mwb_muzzle_pl_5",
    ["MuzzleFlash_Suppressed"] = "mwb_suppressor_0",
}

SWEP.Trigger = {
    PressedSound = Sound("wfoly_plr_pi_cpapa_charge_in_01"),
    PressedAnimation = "Charge",
    Time = 0.075
}

SWEP.Primary.Sound = Sound("weap_cpapa_fire_plr")
SWEP.Primary.Ammo = "357"
SWEP.Primary.ClipSize = 6
SWEP.Primary.Automatic = false
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 139
SWEP.CanChamberRound = false
SWEP.CanDisableAimReload = true

SWEP.Reverb = {
    RoomScale = 50000,  
     
 
    Sounds = {  
        Outside = {  
            Layer = Sound("Atmo_Pistol_Mag.Outside"),
            Reflection = Sound("Reflection_Pistol.Outside")
        },

        Inside = { 
            Layer = Sound("Atmo_Shotgun.Inside"),
            Reflection = Sound("Reflection_Shotgun.Inside")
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
    ShotTemperatureIncrease = 100,
    TemperatureThreshold = 100,  
    TemperatureCooldown = 100  
}
  
SWEP.Cone = {
    Hip = 0.3,  
    TacStance = false,  
    Ads = 0,  
    Increase = 0.1,  
    TacStanceMultiplier = 0.9,  
    AdsMultiplier = 0,  
    Max = 1.3,  
}

SWEP.Recoil = {
    Vertical = {0.1, 0.2},  
    Horizontal = {-0.2, 0.2},  
    Shake = 2.4,  
    AdsMultiplier = 0.75,  
    Seed = 610312  
}

SWEP.Bullet = {
    Damage = {100, 28},  
    EffectiveRange = 35,  
    DropOffStartRange = 12,  
    Range = 100,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 0.5,  
    HeadshotMultiplier = 1,  
    Penetration = {
        DamageMultiplier = 0.95,  
        MaxCount = 6,  
        Thickness = 14,  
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
    Pos = Vector(4.5, -3, -2.5)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, -4, 0)
    },
    TacStance = {
        Angles = Angle(-0.3, 0.05, -45),
        Pos = Vector(-1.5, 2, -1)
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

SWEP.Shell = "mwb_shelleject_50bmg"

return MW2TFA.RegisterWeapon("mg_357", SWEP)

