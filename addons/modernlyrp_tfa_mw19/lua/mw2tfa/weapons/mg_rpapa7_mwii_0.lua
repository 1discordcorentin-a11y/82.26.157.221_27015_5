-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_rpapa7_mwii.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_rpapa7_mwii"
SWEP.ClassName = "mg_rpapa7_mwii"

PrecacheParticleSystem("AC_muzzle_rifle")
PrecacheParticleSystem("mw_fas2_muzzleflash_suppressed")
PrecacheParticleSystem("mw_ins2_shell_eject")
PrecacheParticleSystem("mw_fas2_muzzleflash_ar_smoke_barrel")
PrecacheParticleSystem("mw_ins2_ins_weapon_rpg_frontblast")
 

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
        Length = 33/30,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.raise")) end}
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 20/30,
        Fps = 30,
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.drop")) end},
            {Time = 0.1, Callback = function(self) self:DisableGrip() end},
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 49/30,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("mw19_kilo433.raise.first.start")) end},
            {Time = 0.2, Callback = function(self) self:DoSound(Sound("mw19_kilo433.raise.first.open")) end},
            {Time = 0.76, Callback = function(self) self:DoSound(Sound("mw19_kilo433.raise.first.close")) end},
            {Time = 1, Callback = function(self) self:DoSound(Sound("mw19_kilo433.raise.first.end")) end},
            {Time = 0.95, Callback = function(self) self:EnableGrip() end}
        }
    },
 
    ["Reload"] = {
        Sequences = {"reload"},
        Length = 75/30,
        Fps = 30,
        MagLength = 44/30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.16, Callback = function(self) self:DisableGrip() end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_01")) end},
            {Time = 0.3, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_02")) end},
            {Time = 0.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_03")) end},
            {Time = 0.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_04")) end},
            {Time = 1.13, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_05")) end},
            {Time = 1.43, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_055")) end},
            {Time = 1.66, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_06")) end},
            {Time = 2.13, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_07")) end},
            {Time = 2.25, Callback = function(self) self:EnableGrip() end}
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload"},
        Length = 82/30,
        Fps = 30,
        MagLength = 41/30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_01")) end},
            {Time = 0.2, Callback = function(self) self:DisableGrip() end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_02")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_03")) end},
            {Time = 0.9, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_04")) end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_045")) end},
            {Time = 1.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_05")) end},
            {Time = 1.93, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_06")) end},
            {Time = 2.36, Callback = function(self) self:EnableGrip() end},
            {Time = 2.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_07")) end},
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 63/30,
        Fps = 30,
        MagLength = 26/30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.066, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_01")) end},
            {Time = 0.2, Callback = function(self) self:DisableGrip() end},
            {Time = 0.46, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_02")) end},
            {Time = 0.83, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_03")) end},
            {Time = 0.9, Callback = function(self) self:DoSpatialSound(Sound("MW_MagazineDrop.AR.Poly"), Vector(0, 0, 40)) end},
            {Time = 1.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_04")) end},
            {Time = 1.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_045")) end},
            {Time = 1.7, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_05")) end},
            {Time = 1.93, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_06")) end},
            {Time = 2.36, Callback = function(self) self:EnableGrip() end},
            {Time = 2.4, Callback = function(self) self:DoSound(Sound("wfoly_plr_ar_kilo433_reload_empty_07")) end},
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
        Length = 0.4,
        Fps = 24,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.ads.up")) end}
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.4,
        Fps = 24,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.ads.down")) end}
        }
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 24,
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
        Length = 0.4,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Inspect"] = {
        Sequences = {"Inspect"},
        Length = 188/30,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19_kilo433.inspect.1")) end},
            {Time = 0.13, Callback = function(self) self:DisableGrip() end},
            {Time = 1.3, Callback = function(self) self:DoSound(Sound("mw19_kilo433.inspect.2")) end},
            {Time = 2.36, Callback = function(self) self:DoSound(Sound("mw19_kilo433.inspect.3")) end},
            {Time = 3.6, Callback = function(self) self:DoSound(Sound("mw19_kilo433.inspect.4")) end},
            {Time = 4.26, Callback = function(self) self:DoSound(Sound("mw19_kilo433.inspect.5")) end},
            {Time = 4.35, Callback = function(self) self:EnableGrip() end},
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
        Sequences = {"melee_miss_01"},
        Length = 1,  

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
        Sequences = {"melee_hit_01"},
        Length = 1,  

        Damage = 75,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DisableGrip() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Flesh_Medium")) end},
            {Time = 0.8, Callback = function(self) self:EnableGrip() end}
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
    self.Primary.Sound = Sound("ar_augolf_fire_sup")
    self.Reverb = {
        RoomScale = 50000,
    Sounds = {
        Outside = {
            Layer = Sound("la_rpapa7_atmo_ex"),
            Reflection = Sound("la_rpapa7_reflection")
        },

        Inside = { 
            Layer = Sound("la_rpapa7_atmo_in"),
            Reflection = Sound("la_rpapa7_reflection")
        }
    }
    }
    self.ParticleEffects.MuzzleFlash = "mw_fas2_muzzleflash_suppressed"
end

SWEP.Customization = {

    {"att_perk", "att_vm_p30_la_rpapa7_perk_soh"}, 

    {"att_receiver", "att_vm_p30_la_rpapa7_v2"}, 
	
	 
	
}

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 


if CLIENT then
    killicon.Add( "mg_rpapa7_mwii", "VGUI/entities/mg_rpapa7_mwii", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_rpapa7_mwii")
end

 
 
SWEP.BulletList = {
	 
    [1] = {"tag_rocket2", "tag_rocket"}
}
SWEP.LauncherRocketBone = "j_mag1"
SWEP.Base = "mg_base"
SWEP.UseLauncherLogic = true

SWEP.PrintName = "RPG-7 (MWII)"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Launchers"
SWEP.Spawnable = true
SWEP.VModel = Model("models/zeron/v_rpapa7.mdl")
SWEP.WorldModel = Model("models/zeron/w_rpapa7.mdl")

SWEP.Slot = 4
SWEP.HoldType = "Rifle"
SWEP.FreezeInspectDelta = 0.2	

SWEP.Explosive = {
    BlastRadius = 360,
    ImpactBlastRatio = 2.2,
}

SWEP.Projectile = {
    Class = "mg_warhead_rpapa7",  
    Model = "models/zeron/projectile_rpapa7_missile.mdl",  
    Speed = 4950,
    Gravity = 1.5,
    Fuel = 300,
    Stability = 5000,  
    Penetrate = false
}

SWEP.Primary.Sound = Sound("la_rpapa7_fire")
SWEP.Primary.Ammo = "RPG_Round"
SWEP.Primary.ClipSize = 1
SWEP.Primary.Automatic = false
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 240
SWEP.CanChamberRound = false
SWEP.CanDisableAimReload = true
SWEP.Purpose = "An infantry-carried launcher that fires a rocket-propelled grenade for high damage. Unguided missile requires manual aiming."
  
SWEP.ParticleEffects = {
    ["MuzzleFlash"] = "mw_ins2_ins_weapon_rpg_frontblast",
    ["MuzzleFlash_Suppressed"] = "mw_ins2_ins_weapon_rpg_frontblast",
    ["Ejection"] = "mw_ins2_shell_eject", 
}

SWEP.Trigger = {
    PressedSound = Sound("rpapa7_trig"),
    ReleasedSound = Sound("rpapa7_trig_rel"),
    Time = 0.03
}

SWEP.Reverb = { 
    RoomScale = 50000,  
     

    Sounds = {
        Outside = {
            Layer = Sound("la_rpapa7_atmo_ex"),
            Reflection = Sound("la_rpapa7_reflection")
        },

        Inside = { 
            Layer = Sound("la_rpapa7_atmo_in"),
            Reflection = Sound("la_rpapa7_reflection")
        }
    }
}

SWEP.Firemodes = {
    [1] = {
        Name = "Dumb-Fire",
        OnSet = function()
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
    Hip = 0.91,  
    Ads = 0.05,  
    Increase = 0.065,  
    AdsMultiplier = 0.05,  
    Max = 1.2,  
    Decrease = 0.5,  
    Seed = 2332532  
}

SWEP.Recoil = {
    Vertical = {2, 6},  
    Horizontal = {-2, 2},  
    Shake = 5.74,  
    AdsMultiplier = 1.90,  
    Seed = 69438610112,  
    ViewModelMultiplier = 1
}

SWEP.Bullet = {
    Damage = {385, 385},  
    DropOffStartRange = 23,  
    EffectiveRange = 45,  
    Range = 200,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1,  
    HeadshotMultiplier = 1,
    Penetration = {
        DamageMultiplier = 0.65,  
        MaxCount = 3,  
        Thickness = 10,  
    }
}

SWEP.Zoom = {
    FovMultiplier = 0.95,
    ViewModelFovMultiplier = 1,
    Blur = {
        EyeFocusDistance = 9
    }
}

SWEP.WorldModelOffsets = {
    Bone = "tag_launcher_offset",
    Angles = Angle(180,90,0),
    Pos = Vector(-5.8 ,-1, -4)
}

SWEP.ViewModelOffsets = {
    Aim = {
        Angles = Angle(0, -0.1, -22),
        Pos = Vector(0.012, 2, 0)
    },
    Idle = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0.2, 0, -1)
    },
	Sprint = {
        Angles = Angle(0, 0, 0),
        Pos = Vector(0, 0, -1)
    }, 
    Inspection = {
        Bone = "tag_sling",
        X = {
            [0] = {Pos = Vector(0, 0, 2), Angles = Angle(40, 0, -30)},
            [1] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 0, 0)}
        },
        Y = {
            [0] = {Pos = Vector(0, 0, 0), Angles = Angle(-10, 20, 0)},
            [1] = {Pos = Vector(3, 0, 3), Angles = Angle(10, -20, 0)}
        }
    },
    
    RecoilMultiplier = 0.5,
    KickMultiplier = 0.4,
    AimKickMultiplier = 1
}

SWEP.Shell = "mwb_shelleject_7625x"



return MW2TFA.RegisterWeapon("mg_rpapa7_mwii", SWEP)

