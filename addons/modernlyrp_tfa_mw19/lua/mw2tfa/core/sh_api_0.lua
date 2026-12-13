-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_api.lua
 
 
 
 
 
 
 
 
 
 
 

MW2TFA.API = MW2TFA.API or {}
local API = MW2TFA.API

local rawget = rawget
local isfunction = isfunction

local function ent(proxy)
	return rawget(proxy, "_ent")
end

local boundCache = setmetatable({}, {__mode = "k"})

local function bind(e, key, fn)
	local cache = boundCache[e]

	if not cache then
		cache = {}
		boundCache[e] = cache
	end

	local wrapped = cache[key]

	if not wrapped or cache[key .. "#fn"] ~= fn then
		wrapped = function(_, ...)
			return fn(e, ...)
		end

		cache[key] = wrapped
		cache[key .. "#fn"] = fn
	end

	return wrapped
end

function MW2TFA.MakeProxy(e, store)
	local proxy = {_ent = e, _store = store}

	return setmetatable(proxy, {
		__index = function(_, k)
			local v = store[k]
			if v ~= nil then return v end

			v = API[k]
			if v ~= nil then return v end

			v = e[k]

			if isfunction(v) then
				return bind(e, k, v)
			end

			return v
		end,

		__newindex = function(_, k, v)
			store[k] = v
		end
	})
end

function MW2TFA.IsProxy(t)
	return istable(t) and rawget(t, "_ent") ~= nil
end

 
 
function MW2TFA.Entity(t)
	if MW2TFA.IsProxy(t) then return rawget(t, "_ent") end
	return t
end

 
 
 

function API:GetAllAttachmentsInUse()
	return ent(self).m_CustomizationInUse or {}
end

function API:GetAttachmentInUseForSlot(slot)
	return (ent(self).m_CustomizationInUse or {})[slot]
end

function API:GetAttachmentInUseByCategory(cat)
	for _, att in pairs(ent(self).m_CustomizationInUse or {}) do
		if att.Category == cat then
			return att
		end
	end

	return nil
end

function API:HasAttachment(class)
	for _, att in pairs(ent(self).m_CustomizationInUse or {}) do
		if att.ClassName == class then
			return true
		end
	end

	return false
end

function API:GetStoredAttachment(class)
	return MW2TFA.Atts[class]
end

function API:GetSight()
	return self.reticle
end

function API:GetLaser()
	return self.laser
end

function API:GetFlashlightAttachment()
	return self.flashlight
end

function API:GetBipod()
	return self.bipod
end

function API:GetUnderbarrel()
	return self.underbarrel
end

local function setGrip(self, listName, field, value)
	local list = self[listName]

	if list == nil or not table.HasValue(list, value) then
		MW2TFA.Debug("grip pose parameter %s is not listed in %s", tostring(value), listName)
		return
	end

	self[field] = value
end

function API:SetGripPoseParameter(value)
	setGrip(self, "GripPoseParameters", "m_GripPoseParameter", value)
end

function API:SetGripPoseParameter2(value)
	setGrip(self, "GripPoseParameters2", "m_GripPoseParameter2", value)
end

function API:SetGripPoseParameter3(value)
	setGrip(self, "GripPoseParameters3", "m_GripPoseParameter3", value)
end

function API:SetViewModel(path)
	self.VModel = path
end

function API:SetWorldModel(path)
	self.WorldModel = path
end

function API:GetViewModel()
	return ent(self):MW_GetViewModel()
end

function API:GetAimDelta()
	return ent(self):MW_GetAimDelta()
end

 
function API:GetRenderAimDelta()
	return ent(self):MW_GetRenderAimDelta()
end

function API:GetAimModeDelta()
	return ent(self):MW_GetAimModeDelta()
end

function API:GetAimMode()
	return ent(self):MW_GetAimMode()
end

function API:GetTacStanceDelta()
	return ent(self):MW_GetTacStanceDelta()
end

function API:HasFlag(flag)
	return ent(self):MW_HasFlag(flag)
end

function API:GetFiremode()
	return ent(self):MW_GetFiremode()
end

function API:GetSprayRounds()
	return ent(self):MW_GetSprayRounds()
end

function API:GetMaxClip1WithChamber()
	return ent(self):MW_GetMaxClipWithChamber()
end

 
function API:GetAnimation(key)
	local A = self.Animations
	if not A or key == nil then return nil end
	if A[key] ~= nil then return A[key] end

	local lower = string.lower(key)

	for k, v in pairs(A) do
		if string.lower(k) == lower then return v end
	end

	return nil
end

function API:MoveVElement(model, att)
	return ent(self):MW_MoveVElement(model, att)
end

function API:AttachmentFunction(name)
	for _, att in pairs(ent(self).m_CustomizationInUse or {}) do
		if isfunction(att[name]) then
			att[name](att, self)
		end
	end
end

function API:IsCarriedByLocalPlayer()
	local e = ent(self)
	return CLIENT and IsValid(e) and e:GetOwner() == LocalPlayer()
end

 
function API:MakeLight() end
function API:RegisterTask() end
function API:TrySetTask() return false end
function API:EnableGrip() end
function API:DisableGrip() end
function API:DoSound() end
function API:MakeEnvironmentDust() end  

 
 
MW2TFA.MWWeaponShim = setmetatable({}, {
	__index = function()
		return function() end
	end
})

