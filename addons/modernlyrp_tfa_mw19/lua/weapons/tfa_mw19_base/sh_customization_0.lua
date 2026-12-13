-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/sh_customization.lua
 
 
local BaseClass = baseclass.Get("tfa_bash_base")

local U = MW2TFA.Utils
local SEQ = TFA.Enum.ANIMATION_SEQ

 
 
 

function SWEP:MW_GetData()
	return MW2TFA.Weapons[self.MWClass or ""]
end

function SWEP:MW_GetCustomization()
	local mw = self.MW or self:MW_GetData()
	return mw and mw.Customization or {}
end

function SWEP:GetAllAttachmentsInUse()
	return self.m_CustomizationInUse or {}
end

function SWEP:MW_HasAttachment(class)
	for _, att in pairs(self.m_CustomizationInUse or {}) do
		if att.ClassName == class then return true end
	end

	return false
end

 
 
 

function SWEP:MW_CreateAttachmentForUse(slot, class)
	local stored = MW2TFA.Atts[class]
	if stored == nil then return nil end

	local att = table.Copy(stored)
	att.Slot = slot
	att.Index = 1

	for ind, attClass in pairs(self:MW_GetCustomization()[slot] or {}) do
		if attClass == class then
			att.Index = ind
			break
		end
	end

	self.m_CustomizationInUse[slot] = att

	if isfunction(att.Init) then
		local ok, err = pcall(att.Init, att, self.MWProxy or MW2TFA.MakeProxy(self, self.MW or {}))
		if not ok then MW2TFA.Error("%s:Init failed: %s", class, tostring(err)) end
	end

	if CLIENT then
		self.MW_ModelsDirty = true
	end

	return att
end

function SWEP:MW_RemoveAttachment(att)
	if att == nil then return end

	if isfunction(att.OnRemove) then
		local ok, err = pcall(att.OnRemove, att, self.MWProxy or MW2TFA.MakeProxy(self, self.MW or {}))
		if not ok then MW2TFA.Error("%s:OnRemove failed: %s", tostring(att.ClassName), tostring(err)) end
	end

	if CLIENT then
		if IsValid(att.m_Model) then att.m_Model:Remove() end
		if IsValid(att.m_TpModel) then att.m_TpModel:Remove() end
		self.MW_ModelsDirty = true
	end

	if self.m_CustomizationInUse and att.Slot and self.m_CustomizationInUse[att.Slot] == att then
		self.m_CustomizationInUse[att.Slot] = nil
	end
end

function SWEP:MW_RemoveAllAttachments()
	for _, att in pairs(table.Copy(self.m_CustomizationInUse or {})) do
		self:MW_RemoveAttachment(att)
	end
end

 
 
 

local function blocks(inUse, att)
	if inUse.ExcludedAttachments ~= nil and table.HasValue(inUse.ExcludedAttachments, att.ClassName) then
		return true
	end

	if inUse.ExcludedCategories ~= nil then
		if table.HasValue(inUse.ExcludedCategories, att.Category) then return true end

		for _, alias in ipairs(att.CategoryAliases or {}) do
			if table.HasValue(inUse.ExcludedCategories, alias) then return true end
		end
	end

	if att.ExcludedByAttachments ~= nil and table.HasValue(att.ExcludedByAttachments, inUse.ClassName) then
		return true
	end

	if att.ExcludedByCategories ~= nil and table.HasValue(att.ExcludedByCategories, inUse.Category) and (inUse.Index or 1) > 1 then
		return true
	end

	return false
end

function SWEP:MW_GetBlockerAttachment(att, ignoreSlot)
	for slot, inUse in pairs(self.m_CustomizationInUse or {}) do
		if slot ~= ignoreSlot and inUse ~= att and blocks(inUse, att) then
			return inUse
		end
	end

	return nil
end

local function countNonCosmetic(self, except)
	local count = 0

	for _, inUse in pairs(self.m_CustomizationInUse or {}) do
		if inUse ~= except and (inUse.Index or 1) > 1 and not inUse.CosmeticChange then
			count = count + 1
		end
	end

	return count
end

function SWEP:MW_IsAttachmentAllowed(att, ignoreSlot)
	if att.Index ~= nil and att.Index <= 1 then return true end

	if not att.CosmeticChange then
		local limit = MW2TFA.CV.CustomizationLimit:GetInt()

		if limit > 0 and countNonCosmetic(self, att) >= limit then
			return false
		end
	end

	if hook.Run("MW2TFA_AllowAttachment", self, att) == false then
		return false
	end

	return self:MW_GetBlockerAttachment(att, ignoreSlot) == nil
end

 
function SWEP:MW_CanAttachClass(class)
	local stored = MW2TFA.Atts[class]
	if not stored then return false end

	local slot, index

	for s, atts in pairs(self:MW_GetCustomization()) do
		for i, c in ipairs(atts) do
			if c == class then
				slot, index = s, i
				break
			end
		end

		if slot then break end
	end

	if not slot then return false end

	local candidate = setmetatable({Index = index, Slot = slot}, {__index = stored})

	return self:MW_IsAttachmentAllowed(candidate, slot)
end

 
 
 

function SWEP:MW_GetSelectedClass(slot)
	local cust = self:MW_GetCustomization()[slot]
	if not cust then return nil end

	local tfaSlot = self.Attachments and self.Attachments[slot]

	if tfaSlot and tfaSlot.sel and tfaSlot.atts then
		local entry = tfaSlot.atts[tfaSlot.sel]
		if istable(entry) then entry = entry[1] end

		local class = MW2TFA.ClassFromTFAId(entry)

		if class and MW2TFA.Atts[class] then
			return class
		end
	end

	return cust[1]
end

function SWEP:MW_GetTFASelection()
	local sel = {}

	for cat, slot in pairs(self.Attachments or {}) do
		if istable(slot) and slot.sel and slot.atts then
			local entry = slot.atts[slot.sel]
			if istable(entry) then entry = entry[1] end
			if isstring(entry) then sel[cat] = entry end
		end
	end

	return sel
end

 
function SWEP:BuildAttachmentCache()
	BaseClass.BuildAttachmentCache(self)

	if self.MW_InBuild then return end
	self:MW_BuildCustomizedGun()
end

 
 
 

local function isUnderbarrel(att)
	local base = att.Base

	while base ~= nil do
		if base == "att_underbarrel" then return true end
		local b = MW2TFA.Atts[base]
		base = b and b.Base or nil
	end

	return false
end

function SWEP:MW_BuildCustomizedGun()
	local data = self:MW_GetData()

	if not data then
		MW2TFA.Error("%s: no MW data registered for %s", self:GetClass(), tostring(self.MWClass))
		return
	end

	self.MW_InBuild = true
	self.m_CustomizationInUse = self.m_CustomizationInUse or {}

	local cust = data.Customization or {}

	 
	for slot = 1, #cust do
		local class = self:MW_GetSelectedClass(slot)
		local cur = self.m_CustomizationInUse[slot]

		if class == nil then
			if cur then self:MW_RemoveAttachment(cur) end
		elseif cur == nil or cur.ClassName ~= class then
			if cur then self:MW_RemoveAttachment(cur) end
			self:MW_CreateAttachmentForUse(slot, class)
		end
	end

	for slot, att in pairs(table.Copy(self.m_CustomizationInUse)) do
		if slot > #cust then self:MW_RemoveAttachment(att) end
	end

	 
	for slot = 1, #cust do
		local att = self.m_CustomizationInUse[slot]

		if att and (att.Index or 1) > 1 and not self:MW_IsAttachmentAllowed(att) then
			self:MW_RemoveAttachment(att)
			self:MW_CreateAttachmentForUse(slot, cust[slot][1])

			if SERVER and self.Attachments and self.Attachments[slot] and self.Attachments[slot].sel then
				timer.Simple(0, function()
					if IsValid(self) and self.SetTFAAttachment then
						self:SetTFAAttachment(slot, 0, true, true)
					end
				end)
			end
		end
	end

	 
	local stats = U.DeepCopy(data)
	stats.reticle = nil
	stats.flashlight = nil
	stats.laser = nil
	stats.bipod = nil
	stats.underbarrel = nil

	local statsProxy = MW2TFA.MakeProxy(self, stats)

	 
	if isfunction(stats.PreAttachments) then
		local ok, err = pcall(stats.PreAttachments, statsProxy)
		if not ok then MW2TFA.Error("%s:PreAttachments failed: %s", self:GetClass(), tostring(err)) end
	end

	for slot = 1, #cust do
		local att = self.m_CustomizationInUse[slot]

		if att then
			if att.Flashlight ~= nil then stats.flashlight = att end
			if att.Laser ~= nil then stats.laser = att end
			if att.Reticle ~= nil then stats.reticle = att end
			if att.Bipod then stats.bipod = att end
			if stats.underbarrel == nil and isUnderbarrel(att) then stats.underbarrel = att end

			if isfunction(att.Stats) then
				local ok, err = pcall(att.Stats, att, statsProxy)
				if not ok then MW2TFA.Error("%s:Stats failed: %s", tostring(att.ClassName), tostring(err)) end
			end
		end
	end

	 
	self.MW = stats
	self.MWProxy = MW2TFA.MakeProxy(self, stats)

	for slot = 1, #cust do
		local att = self.m_CustomizationInUse[slot]

		if att and isfunction(att.PostProcess) then
			local ok, err = pcall(att.PostProcess, att, self.MWProxy)
			if not ok then MW2TFA.Error("%s:PostProcess failed: %s", tostring(att.ClassName), tostring(err)) end
		end
	end

	for slot = 1, #cust do
		local att = self.m_CustomizationInUse[slot]
		if att and isfunction(self.MW.PostAttachment) then
			pcall(self.MW.PostAttachment, self.MWProxy, att)
		end
	end

	self.MW_BuildId = (self.MW_BuildId or 0) + 1

	 
	 
	 
	self.MW_PrimaryBeforeFiremode = table.Copy(self.MW.Primary or {})
	self:MW_ApplyFiremodeStats()

	hook.Run("MW2TFA_OnBuildCustomizedGun", self)

	 
	self:MW_ApplyToTFA()

	 
	if SERVER and IsValid(self:GetOwner()) and self:GetOwner():IsPlayer() then
		local maxClip = self:MW_GetMaxClipWithChamber()

		if self:Clip1() > maxClip then
			local diff = self:Clip1() - maxClip
			self:SetClip1(maxClip)
			self:GetOwner():GiveAmmo(diff, self:GetPrimaryAmmoType(), true)
		end
	end

	if CLIENT then
		self.MW_ModelsDirty = true
	end

	self.MW_InBuild = false
end

 
 
 

function SWEP:MW_GetFiremode()
	local fms = self.MW and self.MW.Firemodes or {}
	local idx = self.GetFireMode and self:GetFireMode() or 1

	if idx < 1 or idx > #fms then
		idx = math.Clamp(self.MW_LastRealFiremode or 1, 1, math.max(#fms, 1))
	else
		self.MW_LastRealFiremode = idx
	end

	return idx
end

function SWEP:MW_ApplyFiremodeStats()
	local fms = self.MW.Firemodes
	local idx = self:MW_GetFiremode()

	 
	if not istable(fms) or #fms == 0 then
		self.MW_AppliedFiremode = idx
		return
	end
	local fm = fms[idx] or fms[1]

	self.MW.m_FiremodeAnim = nil

	if isfunction(fm.OnSet) then
		local ok, anim = pcall(fm.OnSet, self.MWProxy)

		if ok then
			self.MW.m_FiremodeAnim = anim
		else
			MW2TFA.Error("firemode %d OnSet failed: %s", idx, tostring(anim))
		end
	end

	self.MW_AppliedFiremode = idx
end

 
function SWEP:MW_BuildTFAFireModes()
	local names, anims = {}, {}
	local fms = self.MW.Firemodes or {}

	for i, fm in ipairs(fms) do
		local scratch = U.DeepCopy(self.MW)
		if self.MW_PrimaryBeforeFiremode then scratch.Primary = U.DeepCopy(self.MW_PrimaryBeforeFiremode) end
		local proxy = MW2TFA.MakeProxy(self, scratch)
		local anim

		if isfunction(fm.OnSet) then
			local ok, ret = pcall(fm.OnSet, proxy)
			if ok then anim = ret end
		end

		local P = scratch.Primary or {}
		local name

		if (P.BurstRounds or 1) > 1 then
			name = tostring(P.BurstRounds) .. "Burst"
		elseif P.Automatic then
			name = "Automatic"
		else
			name = "Single"
		end

		 
		local base, n = name, 2
		while table.HasValue(names, name) do
			name = base .. "_" .. n
			n = n + 1
		end

		names[i] = name
		anims[i] = anim
	end

	if #names == 0 then
		names[1] = self.MW.Primary.Automatic and "Automatic" or "Single"
	end

	return names, anims
end

 
 
 

 
function SWEP:MW_GetAnimLength(key, field)
	local anim = self:MW_GetAnim(key)
	if not anim then return 0 end

	local rate = (anim.Fps or 30) / 30
	local len = anim[field or "Length"]

	if istable(len) then len = len[1] end

	if len == nil then
		local vm = self:MW_GetViewModel()
		if IsValid(vm) and anim.Sequences then
			local seq = vm:LookupSequence(anim.Sequences[1])
			if seq and seq >= 0 then len = vm:SequenceDuration(seq) end
		end
	end

	return (len or 0) / math.max(rate, 0.001)
end

local function animEntry(anim, enabled)
	if not anim or not anim.Sequences or not anim.Sequences[1] then return nil end

	return {
		type = SEQ,
		value = anim.Sequences[1],
		enabled = enabled ~= false,
		mw_sequences = anim.Sequences
	}
end

function SWEP:MW_ApplyToTFA()
	local mw = self.MW
	local P = self.Primary_TFA

	if not P then return end

	local mwP = mw.Primary or {}
	local bullet = mw.Bullet or {}

	 
	if mw.VModel and self.ViewModel ~= mw.VModel then
		self.ViewModel = mw.VModel

		local vm = self:MW_GetViewModel()
		if IsValid(vm) and vm:GetModel() ~= mw.VModel and self:GetOwner():GetActiveWeapon() == self then
			vm:SetWeaponModel(mw.VModel, self)
		end
	end

	if mw.WorldModel and self.WorldModel ~= mw.WorldModel then
		self.WorldModel = mw.WorldModel
		self:SetModel(mw.WorldModel)
	end

	if mw.PrintName then
		self.PrintName = MW2TFA.RealConversionNames and MW2TFA.RealConversionNames[mw.PrintName] or mw.PrintName
	end

	 
	P.ClipSize = mwP.ClipSize or P.ClipSize
	P.Ammo = mwP.Ammo or P.Ammo
	P.Automatic = mwP.Automatic and true or false
	P.RPM = mwP.RPM or P.RPM
	P.RPM_Semi = P.RPM
	P.RPM_Burst = P.RPM
	P.BurstDelay = mwP.BurstDelay or 0
	P.DisableChambering = not mw.CanChamberRound
	P.Sound = mwP.Sound or P.Sound
	P.NumShots = bullet.NumBullets or 1

	 
	local dmg = bullet.Damage or {30, 30}
	P.Damage = dmg[1] or 30

	local startM = bullet.DropOffStartRange or 0
	local rampM = bullet.EffectiveRange or 0
	local maxM = bullet.Range or 200
	local endFrac = (dmg[2] or dmg[1] or 1) / math.max(dmg[1] or 1, 0.001)

	P.RangeFalloffLUT = {
		bezier = false,
		range_func = "linear",
		units = "meters",
		lut = {
			{range = 0, damage = 1},
			{range = math.max(startM, 0.01), damage = 1},
			{range = math.max(startM + rampM, startM + 0.02), damage = endFrac},
			{range = math.max(maxM, startM + rampM + 0.03), damage = endFrac}
		}
	}
	P.Range = MW2TFA.Math.MetersToHU(maxM)

	 
	local cone = mw.Cone or {}
	local function tfaCone(c)
		return math.deg(math.atan((c or 0) * 0.1)) / 45
	end

	P.Spread = tfaCone(cone.Hip)
	P.IronAccuracy = tfaCone(cone.Ads)

	 
	local names, anims = self:MW_BuildTFAFireModes()
	local fireModes = table.Copy(names)
	fireModes[#fireModes + 1] = "Safe"

	self.FireModes = fireModes
	self.SelectiveFire = #names > 1
	self.MW_FireModeAnims = anims
	self.BurstCountCache = {}
	self.FireModeCache = {}

	for k, v in ipairs(fireModes) do
		self.FireModeCache[v] = k
	end

	if self.GetFireMode and self:GetFireMode() > #fireModes then
		self:SetFireMode(1)
	end

	 
	local idle, aim, down, crouch = MW2TFA.TranslateHoldType(mw.HoldType)
	self.HoldType = idle
	self.DefaultHoldType = idle
	self.IronSightHoldTypeOverride = aim
	self.SprintHoldTypeOverride = down
	self.CrouchHoldTypeOverride = crouch

	 
	self:MW_BuildTFAAnimations(anims)

	 
	self.IronSightTime = math.max(self:MW_GetAnimLength("Ads_In"), 0.05)
	self.Secondary_TFA = self.Secondary_TFA or {}

	 
	self.IronSightsReloadEnabled = not mw.CanDisableAimReload
	self:MW_EvaluateCanAim()
	self.Secondary_TFA.IronSightsInSound = nil
	self.Secondary_TFA.IronSightsOutSound = nil

	 
	if mw.flashlight then
		self.FlashlightAttachmentName = "mw2tfa_flashlight"
		self.FlashlightSoundToggleOn = "MW.Flashlight"
		self.FlashlightSoundToggleOff = "MW.Flashlight"
	else
		self.FlashlightAttachmentName = nil

		if self.GetFlashlightEnabled and self:GetFlashlightEnabled() then
			self:SetFlashlightEnabled(false)
		end
	end

	 
	P.Sound_DryFire = "common/null.wav"

	 
	self.Secondary_TFA.CanBash = false

	self:ClearStatCache()
end

 
 
 
 

function SWEP:MW_IsBodygroupAllowed(name)
	for _, att in pairs(self.m_CustomizationInUse or {}) do
		if att.BlockedBodygroups ~= nil and table.HasValue(att.BlockedBodygroups, name) then
			return false
		end
	end

	return true
end

function SWEP:MW_CollectBodygroupNames()
	local names = {}
	local inUse = self.m_CustomizationInUse or {}

	for slot = 1, table.maxn(inUse) do
		local att = inUse[slot]

		if att and att.Bodygroups ~= nil then
			for name, value in pairs(att.Bodygroups) do
				if self:MW_IsBodygroupAllowed(name) then
					names[name] = value
				end
			end
		end
	end

	return names
end

local function resolveBodygroups(ent, target, names)
	for i = 0, ent:GetNumBodyGroups() - 1 do
		target[i] = 0
	end

	for name, value in pairs(names) do
		local id = ent:FindBodygroupByName(name)

		if id ~= -1 then
			target[id] = value
		end
	end
end

function SWEP:ProcessBodygroups()
	if self.MW then
		local names = self.MW_BodygroupNames

		if names == nil or self.MW_BodygroupsBuildId ~= self.MW_BuildId then
			names = self:MW_CollectBodygroupNames()
			self.MW_BodygroupNames = names
			self.MW_BodygroupsBuildId = self.MW_BuildId
			self.MW_BodygroupsVMModel = nil
			self.MW_BodygroupsWMModel = nil
		end

		self.ViewModelBodygroups = self.ViewModelBodygroups or {}
		self.WorldModelBodygroups = self.WorldModelBodygroups or {}

		local vm = self.OwnerViewModel

		if IsValid(vm) and self.MW_BodygroupsVMModel ~= vm:GetModel() then
			resolveBodygroups(vm, self.ViewModelBodygroups, names)
			self.MW_BodygroupsVMModel = vm:GetModel()
		end

		if self.MW_BodygroupsWMModel ~= self:GetModel() then
			resolveBodygroups(self, self.WorldModelBodygroups, names)
			self.MW_BodygroupsWMModel = self:GetModel()
		end
	end

	return BaseClass.ProcessBodygroups(self)
end

