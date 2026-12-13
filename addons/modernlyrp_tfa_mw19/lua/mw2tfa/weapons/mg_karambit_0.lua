-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/weapons/mg_karambit.lua
 
 
 
AddCSLuaFile()

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Folder = "weapons/mg_karambit"
SWEP.ClassName = "mg_karambit"



SWEP.Base = "mg_base"

 
 
SWEP.Animations = {
    ["Idle"] = { 
        Sequences = {"idle"},
        Fps = 30
         
    },

    ["Draw"] = {
        Sequences = {"draw"},
        Length = 0.5,
        Fps = 30,
        NextSequence = "Idle"
    },

    ["Holster"] = {
        Sequences = {"holster"},
        Length = 15/30,
        Fps = 30
    },

    ["Equip"] = {
        Sequences = {"draw_First"},
        Length = 35/30,
        Fps = 30,
        NextSequence = "Idle"
    },

    ["Ads_In"] = {
        Sequences = {"idle"},
        Length = 0.000001,
        Fps = 30,
        NextSequence = "Idle"
    },

    ["Ads_Out"] = {
        Sequences = {"idle"},
        Length = 0.000001,
        Fps = 30,
        NextSequence = "Idle"
    },

    ["Reload"] = {
        Sequences = {"idle"},
        Length = 0.000001,
        Fps = 30,
        NextSequence = "Idle"
    },

    ["Sprint_In"] = {
        Sequences = {"sprint_in"},
        Fps = 50
         
    },

    ["Sprint_Loop"] = {
        Sequences = {"sprint_loop"},
        Fps = 26,
        NextSequence = "Sprint_Loop"  
         
    },

    ["Sprint_Out"] = {
        Sequences = {"sprint_out"},
        Length = 0.3,
        Fps = 30,
        NextSequence = "Idle",
    },

    ["Inspect"] = {
        Sequences = {"inspect"},
        Length = 300/30,
        Fps = 30,
        NextSequence = "Idle"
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
        Sequences = {"melee_hit_01", "melee_hit_02", "melee_hit_03", "melee_hit_04", "melee_hit_05"},
        Length = 0.35,  

        Size = 15,
        Range = 40,
        Delay = 0.25,

        Fps = 30,
        NextSequence = "Idle"
    },

    ["Melee_Hit"] = {
        Sequences = {"melee_miss_01", "melee_miss_02", "melee_miss_03", "melee_miss_04", "melee_miss_05"},
        Length = 0.35,  

        Damage = 69,
        DamageType = DMG_SLASH,

        Fps = 30,
        NextSequence = "Idle"
    },
}
 

if CLIENT then
	killicon.Add( "mg_tac_knife", "VGUI/entities/mg_karambit", Color(255, 0, 0, 255))
	SWEP.WepSelectIcon = surface.GetTextureID("VGUI/spawnicons/icon_karambit")
end

SWEP.PrintName = "Karambit"
SWEP.Category = "Modern Warfare"
SWEP.SubCategory = "Melee"
SWEP.Spawnable = true
SWEP.VModel = Model("models/zeron/v_karambit.mdl")	
SWEP.WorldModel = Model("models/zeron/w_tac_knife.mdl")
SWEP.FreezeInspectDelta = 0.5
SWEP.Purpose = "A small, curved talon-style blade. Extremely sharp and discreet for fast and deadly melee attacks."

SWEP.Slot = 0
SWEP.HoldType = "Knife"
SWEP.Primary.RPM = 170

SWEP.HoldTypes = {
	Knife = {
		Idle = {Crouching = "knife", Standing = "knife"},
		Aim = {Crouching = "knife", Standing = "knife"},
		Down = {Crouching = "normal", Standing = "normal"},
		Attack = ACT_HL2MP_GESTURE_RANGE_ATTACK_KNIFE,
		Draw = ACT_HL2MP_GESTURE_RANGE_ATTACK_KNIFE,
		Deploy = ACT_GMOD_GESTURE_ITEM_PLACE,
		Melee = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE
	}
}

SWEP.Bullet = {
	Damage = {69, 0},  
	DropOffStartRange = 0.8,
	EffectiveRange = 0.8,  
	Range = 0.8,  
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

SWEP.WorldModelOffsets = {
	Bone = "tag_sling",
	Angles = Angle(180, 270, 0),
	Pos = Vector(3.1, -1.8, 0.3)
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
	Sprint = {
		Angles = Angle(0, 0, 0),
		Pos = Vector(0, 0, 0)
	},
	Inspection = {
		Bone = "tag_knife_offset",
		X = {
			[0] = {Pos = Vector(0, 2, -2), Angles = Angle(30, 0, -30)},
			[1] = {Pos = Vector(0, 0, 0), Angles = Angle(0, 0, 0)}
		},
		Y = {
			[0] = {Pos = Vector(-1, 0, 0), Angles = Angle(-10, -30, 0)},
			[1] = {Pos = Vector(-4, 0, 0), Angles = Angle(0, 30, 0)}
		}
	},
	Sprint = {  
		Angles = Angle(0, 0, 0),
		Pos = Vector(0, -3, -5.5)
	},

	RecoilMultiplier = 1,
	KickMultiplier = 1
}

SWEP.Customization = {
	{"vm_jup_jp23_me_karambit_000", "att_vm_p23_me_talon", "att_vm_p23_me_cs2karambit"},
}

 
 

SWEP.MeleeDamageType = DMG_CLUB + DMG_ALWAYSGIB

SWEP.MeleeSounds = {
	Flesh = "tacknife_hit",
	Cement = "tacknife_hit_cement",
	Metal = "tacknife_hit_metal",
	Soft = "tacknife_hit_soft",
	Wood = "tacknife_hit_wood",
}

return MW2TFA.RegisterWeapon("mg_karambit", SWEP)

