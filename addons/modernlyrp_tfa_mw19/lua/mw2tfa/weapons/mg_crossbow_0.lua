-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_crossbow.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_crossbow"
SWEP.ClassName = "mg_crossbow"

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
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_raise_01")) end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 0.6,
        Fps = 30,
        Events = {
            {Time = 0.067, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_drop_01")) end},
        }
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 1.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0.333, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_raise_first_01")) end},
            {Time = 0.567, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_raise_first_02")) end},
            {Time = 0.7, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Reload"] = {
        Sequences = {"reload"},
        Length = 3.1,
        MagLength = 2.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 2.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_04")) end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_01")) end},
            {Time = 0.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_02")) end},
            {Time = 1.833, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_03")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 2.767, Callback = function(self) self:EnableGrip() end},
            {Time = 2.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_045")) end},
            {Time = 2.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_05")) end},
        
        }
    },

    ["Reload_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 2.26,
        MagLength = 1.66,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 1.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_04")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_01")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 2.033, Callback = function(self) self:EnableGrip() end},
            {Time = 1.667, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_045")) end},
            {Time = 0.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_02")) end},
            {Time = 1.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_03")) end},
            {Time = 1.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_05")) end},
        
        }
    },

    ["Reload_Empty"] = {
        Sequences = {"reload"},
        Length = 3.1,
        MagLength = 2.3,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 2.167, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_04")) end},
            {Time = 0.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_01")) end},
            {Time = 0.433, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_02")) end},
            {Time = 1.833, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_03")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 2.767, Callback = function(self) self:EnableGrip() end},
            {Time = 2.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_045")) end},
            {Time = 2.633, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_05")) end},
        }
    },

    ["Reload_Empty_Fast"] = {
        Sequences = {"reload_fast"},
        Length = 2.26,
        MagLength = 1.66,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 1.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_04")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_01")) end},
            {Time = 0.0, Callback = function(self) self:DisableGrip() end},
            {Time = 2.033, Callback = function(self) self:EnableGrip() end},
            {Time = 1.667, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_045")) end},
            {Time = 0.467, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_02")) end},
            {Time = 1.133, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_03")) end},
            {Time = 1.8, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_reload_fast_05")) end},
        }
    },

    ["Fire"] = {
        Sequences = {"fire"},
        Fps = 60,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Fire_Last"] = {
        Sequences = {"fire"},
        Fps = 60,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end},
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
        }
    },

    ["Ads_In"] = {
        Sequences = {"ads_in"},
        Length = 0.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.sksierra.ads.up")) end},
        }
    },

    ["Ads_Out"] = {
        Sequences = {"ads_out"},
        Length = 0.25,
        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:EnableGrip() end}, 
            {Time = 0, Callback = function(self) self:EnableGrip2() end},
            {Time = 0, Callback = function(self) self:DoSound(Sound("mw19.sksierra.ads.down")) end},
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
            {Time = 4.3, Callback = function(self) self:EnableGrip() end},
            {Time = 3.333, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_inspect_04")) end},
            {Time = 4.233, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_inspect_05")) end},
            {Time = 0.1, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_inspect_01")) end},
            {Time = 1.333, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_inspect_02")) end},
            {Time = 2.367, Callback = function(self) self:DoSound(Sound("wfoly_plr_sn_crossbow_inspect_03")) end},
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

    ["Melee"] = {
        Sequences = {"melee_miss_01", "melee_miss_02"},
        Length = 0.6,  

        Size = 15,
        Range = 40,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Miss_Medium")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
        }
    },

    ["Melee_Hit"] = {
        Sequences = {"melee_hit_01", "melee_hit_02"},
        Length = 0.3,  

        Damage = 45,

        Fps = 30,
        NextSequence = "Idle",
        Events = {
            {Time = 0, Callback = function(self) self:DoSound(Sound("MW_Melee.Flesh_Medium")) end},
            {Time = 0, Callback = function(self) self:EnableGrip() end},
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
    self.Primary.Sound = Sound("weap_crossbow_sup_plr")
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
    {"attachment_vm_sn_crossbow_perk_none", "attachment_vm_sn_crossbow_perk_soh", "attachment_vm_sn_crossbow_perk_ammo"}, 

    {"attachment_vm_sn_crossbow_stock", "attachment_vm_sn_crossbow_stock_tac", 
    "attachment_vm_sn_crossbow_stock_light", "attachment_vm_sn_crossbow_stock_heavy"},

     
     
    {"attachment_vm_sn_crossbow_mag", "attachment_vm_sn_crossbow_mag_skullbolt"},

    {"attachment_vm_sn_crossbow_arms", "attachment_vm_sn_crossbow_arms_tac", 
    "attachment_vm_sn_crossbow_arms_light", "attachment_vm_sn_crossbow_arms_heavy"},

    {"attachment_vm_sn_crossbow_wire", "attachment_vm_sn_crossbow_wire_tac", 
    "attachment_vm_sn_crossbow_wire_light", "attachment_vm_sn_crossbow_wire_heavy"},

    {"att_sight", "att_vm_2x_west02_holo", "att_vm_2x_west02", "att_vm_reflex_02", "att_vm_minireddot01_tall", "att_vm_minireddot02_tall", "att_vm_minireddot03_tall",
    "att_vm_holo_west01", "att_vm_holo_west02", "att_vm_holo_east01", "att_vm_reflex_east01",
    "att_vm_reflex_east02_tall", "att_vm_reflex_west02_tall", "att_vm_reflex_west03",
    "att_vm_thermal_east01", "att_vm_thermal_west01", "att_vm_thermal_east01_hybrid",
    "att_vm_hybrid_west01", "att_vm_hybrid_west03", "att_vm_4x_east01_tall", "att_vm_2x_west01",
    "att_vm_4x_west01_tall", "att_vm_4x_west02_tall", "att_vm_reflex_west04",
    "att_vm_scope_mike14", "att_vm_scope_vz", "attachment_vm_sn_crossbow_scope"},

    {"att_laser", "attachment_vm_sn_crossbow_laser01", "attachment_vm_sn_crossbow_laser02", 
    "attachment_vm_sn_crossbow_laser03"},

    {"att_grip", "attachment_vm_sn_crossbow_angledgrip01", "attachment_vm_sn_crossbow_stubbygrip01", 
    "attachment_vm_sn_crossbow_vertgrip01"},
}

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
    
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

if CLIENT then
    killicon.Add( "mg_crossbow", "VGUI/entities/mg_crossbow", Color(255, 0, 0, 255))
    SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_cac_weapon_sn_crossbow")
end

SWEP.GripPoseParameters = {"grip_ang_offset", "grip_vert_offset", "grip_vertpro_offset"}
 

SWEP.Base = "mg_base" 

SWEP.PrintName = "Crossbow"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Marksman Rifles"
SWEP.Spawnable = true
SWEP.VModel = Model("models/viper/mw/weapons/v_crossbow.mdl") 
SWEP.WorldModel = Model("models/viper/mw/weapons/w_crossbow.mdl") 
SWEP.Trigger = {
    PressedSound = Sound("mw19.sksierra.fire.first"),
    ReleasedSound = Sound("mw19.sksierra.disconnector"),
    Time = 0
}

SWEP.Slot = 3 
SWEP.HoldType = "Rifle"

SWEP.Primary.Sound = Sound("weap_crossbow_fire_plr")
SWEP.Primary.Ammo = "XBowBolt"
SWEP.Primary.ClipSize = 1
SWEP.Primary.Automatic = true
SWEP.Primary.BurstRounds = 1
SWEP.Primary.BurstDelay = 0
SWEP.Primary.RPM = 328  
SWEP.CanChamberRound = false
SWEP.CanDisableAimReload = false
SWEP.ReloadRechambers = true
SWEP.Projectile = {
    Class = "mg_arrow",  
    Speed = 8500, 
    Gravity = 1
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
            Layer = Sound(""),
            Reflection = Sound("")
        },

        Inside = { 
            Layer = Sound(""),
            Reflection = Sound("")
        }
    }
}

SWEP.Firemodes = {

    [1] = {
        Name = "Semi-Automatic",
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
    Hip = 0.35,  
    TacStance = 0.2,  
    Ads = 0,  
    Increase = 0.1,  
    TacStanceMultiplier = 1,  
    AdsMultiplier = 0,  
    Max = 2.5,  
}

SWEP.Recoil = {
    Vertical = {0, 0},  
    Horizontal = {0, 0},  
    Shake = 3,  
    AdsMultiplier = 0.05,  
    Seed = 3584,  
}

SWEP.Bullet = {
    Damage = {150, 90},  
    EffectiveRange = 100,  
    DropOffStartRange = 10,
    Range = 100,  
    Tracer = false,  
    NumBullets = 1,  
    PhysicsMultiplier = 1.25,  
    Penetration = {
        DamageMultiplier = 0.85,  
        MaxCount = 12,  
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
    Pos = Vector(9,-1,-3.5)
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
    AimKickMultiplier = 1
}

local BaseClass = MW2TFA.MWWeaponShim

function SWEP:PostAttachment(attachment)
    BaseClass.PostAttachment(self, attachment)

    if (!self:HasAttachment("attachment_vm_sn_crossbow_mag_gordonbolt")) then
        self.Projectile.Velocity = nil
        self.Primary.TrailingSound = nil
    end
end

return MW2TFA.RegisterWeapon("mg_crossbow", SWEP)

