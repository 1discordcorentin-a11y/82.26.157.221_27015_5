-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_setup.lua
 
 

MW2TFA.Category = MW2TFA.Category or "ModernlyRP | TFA MW"

 
 
 
MW2TFA.ExtraSlots = MW2TFA.ExtraSlots or {}

function MW2TFA.AddCustomizationSlot(mwClass, classes)
	MW2TFA.ExtraSlots[mwClass] = MW2TFA.ExtraSlots[mwClass] or {}
	table.insert(MW2TFA.ExtraSlots[mwClass], classes)
end

 
MW2TFA.HoldTypes = {
	BoltAction = {Idle = {"ar2", "ar2"}, Aim = {"rpg", "ar2"}, Down = {"passive", "knife"}},
	BigGun = {Idle = {"ar2", "ar2"}, Aim = {"rpg", "ar2"}, Down = {"passive", "knife"}},
	Rifle = {Idle = {"ar2", "ar2"}, Aim = {"rpg", "ar2"}, Down = {"passive", "knife"}},
	RifleWithVerticalGrip = {Idle = {"smg", "smg"}, Aim = {"rpg", "smg"}, Down = {"passive", "knife"}},
	RPG = {Idle = {"rpg", "rpg"}, Aim = {"rpg", "rpg"}, Down = {"passive", "knife"}},
	TinyGun = {Idle = {"rpg", "ar2"}, Aim = {"rpg", "ar2"}, Down = {"passive", "normal"}},
	Saw = {Idle = {"physgun", "physgun"}, Aim = {"physgun", "physgun"}, Down = {"physgun", "physgun"}},
	Bipod = {Idle = {"rpg", "rpg"}, Aim = {"rpg", "rpg"}, Down = {"passive", "knife"}},
	Shotgun = {Idle = {"crossbow", "crossbow"}, Aim = {"ar2", "crossbow"}, Down = {"passive", "knife"}},
	Pistol = {Idle = {"revolver", "pistol"}, Aim = {"revolver", "pistol"}, Down = {"normal", "knife"}},
	Revolver = {Idle = {"revolver", "pistol"}, Aim = {"revolver", "pistol"}, Down = {"normal", "knife"}},
	AmmoBox = {Idle = {"fist", "fist"}, Aim = {"fist", "fist"}, Down = {"normal", "knife"}},
	Shield = {Idle = {"fist", "fist"}, Aim = {"fist", "fist"}, Down = {"knife", "knife"}},
	Knife = {Idle = {"knife", "knife"}, Aim = {"knife", "knife"}, Down = {"normal", "normal"}}
}

 
function MW2TFA.TranslateHoldType(mwHoldType)
	local ht = MW2TFA.HoldTypes[mwHoldType or "Rifle"] or MW2TFA.HoldTypes.Rifle
	return ht.Idle[1], ht.Aim[1], ht.Down[1], ht.Idle[2]
end

local function firstDamage(data)
	local b = data.Bullet
	return b and istable(b.Damage) and b.Damage[1] or 30
end

function MW2TFA.SetupWeapon(SWEP, data, opts)
	opts = opts or {}

	if not istable(data) or not data.MWClass then
		MW2TFA.Error("SetupWeapon: invalid MW data for %s", tostring(SWEP.Folder))
		return
	end

	SWEP.Base = SWEP.Base or "tfa_mw19_base"
	SWEP.MWClass = data.MWClass
	SWEP.IsMW2TFAWeapon = true
	SWEP.TFADataVersion = 1

	SWEP.PrintName = data.PrintName or data.MWClass
	SWEP.Category = opts.Category or MW2TFA.Category
	SWEP.SubCategory = opts.SubCategory or data.SubCategory
	SWEP.Spawnable = data.Spawnable ~= false
	SWEP.AdminSpawnable = true
	SWEP.Slot = data.Slot or 2
	SWEP.SlotPos = data.SlotPos or 0
	SWEP.Weight = data.Weight or 5

	SWEP.ViewModel = data.VModel
	SWEP.WorldModel = data.WorldModel
	SWEP.UseHands = true
	SWEP.ViewModelFOV = 64

	local idle, aim, down, crouch = MW2TFA.TranslateHoldType(data.HoldType)
	SWEP.HoldType = idle
	SWEP.DefaultHoldType = idle
	SWEP.IronSightHoldTypeOverride = aim
	SWEP.SprintHoldTypeOverride = down
	SWEP.CrouchHoldTypeOverride = crouch

	if CLIENT and data.WepSelectIcon then
		SWEP.WepSelectIcon = data.WepSelectIcon
	end

	 
	local P = data.Primary or {}
	SWEP.Primary.ClipSize = P.ClipSize or 30
	SWEP.Primary.DefaultClip = P.ClipSize or 30
	SWEP.MW_StaticDefaultClip = SWEP.Primary.DefaultClip  
	SWEP.Primary.Ammo = P.Ammo or "ar2"
	SWEP.Primary.Automatic = P.Automatic ~= false
	SWEP.Primary.RPM = P.RPM or 600
	SWEP.Primary.RPM_Semi = P.RPM or 600
	SWEP.Primary.Sound = P.Sound or "Weapon_AR2.Single"
	SWEP.Primary.Damage = firstDamage(data)
	SWEP.Primary.NumShots = data.Bullet and data.Bullet.NumBullets or 1
	SWEP.Primary.DisableChambering = not data.CanChamberRound
	SWEP.Primary.FiresUnderwater = false  

	local fms = data.Firemodes or {}
	SWEP.SelectiveFire = #fms > 1

	 
	if data.Customization and not data.MW2TFA_ExtraSlotsMerged then
		data.MW2TFA_ExtraSlotsMerged = true
		for _, list in ipairs(MW2TFA.ExtraSlots[data.MWClass] or {}) do
			table.insert(data.Customization, table.Copy(list))
		end
	end

	 
	 
	SWEP.Attachments = {}

	for slot, atts in ipairs(data.Customization or {}) do
		local list = {}

		for i = 2, #atts do
			list[#list + 1] = MW2TFA.TFAIdFromClass(atts[i])
		end

		if #list > 0 then
			SWEP.Attachments[slot] = {atts = list, order = slot}
		end
	end

	 
	if istable(opts.ExtraAttachments) and #opts.ExtraAttachments > 0 then
		local slot = #(data.Customization or {}) + 1
		SWEP.Attachments[slot] = {atts = table.Copy(opts.ExtraAttachments), order = slot}
		SWEP.MWExtraSlot = slot
	end

	if CLIENT and opts.KillIcon then
		killicon.Add(opts.Class or "", opts.KillIcon, Color(255, 0, 0, 255))
	end
end

 
 
function MW2TFA.SetupMelee(SWEP, data)
	SWEP.Primary.ClipSize = -1
	SWEP.Primary.DefaultClip = 0
	SWEP.Primary.Ammo = "none"
	SWEP.Primary.Automatic = true
	SWEP.MW_StaticDefaultClip = nil

	local A = data and data.Animations or {}
	local melee = A.Melee or {}
	local rpm = data and data.Primary and data.Primary.RPM

	SWEP.Secondary.CanBash = true
	SWEP.Secondary.IronSightsEnabled = false
	SWEP.Secondary.BashDelay = melee.Delay or 0.25
	SWEP.Secondary.BashEnd = math.max(melee.Length or 0.35, rpm and 60 / rpm or 0)

	 
	 
	if istable(data) then
		data.Zoom = data.Zoom or {FovMultiplier = 1, ViewModelFovMultiplier = 1, MovementMultiplier = 1, IdleSway = 0.1}
		data.Cone = data.Cone or {Hip = 0, Ads = 0, TacStance = 0, Increase = 0, Max = 0}
		data.Recoil = data.Recoil or {Shake = 0}
	end
end

