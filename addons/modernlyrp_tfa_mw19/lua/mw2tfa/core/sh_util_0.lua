-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_util.lua
 
 

MW2TFA.Utils = MW2TFA.Utils or {}
MW2TFA.Math = MW2TFA.Math or {}

local U = MW2TFA.Utils
local M = MW2TFA.Math

local clamp = math.Clamp
local lerp = Lerp

 
 
 

function MW2TFA.Print(...)
	MsgC(Color(255, 170, 0), "[MW2TFA] ", color_white, string.format(...), "\n")
end

function MW2TFA.Error(...)
	MsgC(Color(255, 60, 60), "[MW2TFA] ", color_white, string.format(...), "\n")
end

function MW2TFA.Debug(...)
	if CLIENT and MW2TFA.CV.Debug and MW2TFA.CV.Debug:GetInt() <= 0 then return end
	if SERVER and not GetConVar("developer"):GetBool() then return end
	MsgC(Color(120, 200, 255), "[MW2TFA] ", color_white, string.format(...), "\n")
end

 
 
 

 
 
function U.DeepCopy(original, holder)
	holder = holder or {}

	for index, value in pairs(original) do
		if istable(value) then
			if not istable(holder[index]) then
				holder[index] = {}
			end

			local mt = getmetatable(value)
			U.DeepCopy(value, holder[index])

			if mt and not getmetatable(holder[index]) then
				setmetatable(holder[index], mt)
			end
		elseif isvector(value) then
			holder[index] = Vector(value.x, value.y, value.z)
		elseif isangle(value) then
			holder[index] = Angle(value.p, value.y, value.r)
		else
			holder[index] = value
		end
	end

	return holder
end

 
 
 

local cachedBones = {}

function U.LookupBoneCached(ent, boneName)
	local model = ent:GetModel()
	if model == nil then return nil end

	local cache = cachedBones[model]
	if not cache then
		cache = {}
		cachedBones[model] = cache
	end

	local id = cache[boneName]

	 
	 
	 
	if id then
		local name = id < ent:GetBoneCount() and ent:GetBoneName(id)
		if name ~= boneName and name ~= "__INVALIDBONE__" then id = nil end
	end

	if id == nil then
		id = ent:LookupBone(boneName)

		 
		 
		if id ~= nil or ent:GetBoneCount() > 0 then
			cache[boneName] = id or false
		end
	end

	return id or nil
end

local cachedAttachments = {}

function U.LookupAttachmentCached(ent, attName)
	local model = ent:GetModel()
	if model == nil then return nil end

	local cache = cachedAttachments[model]
	if not cache then
		cache = {}
		cachedAttachments[model] = cache
	end

	local id = cache[attName]
	if id == nil then
		id = ent:LookupAttachment(attName) or 0
		cache[attName] = id
	end

	return id > 0 and id or nil
end

function U.CheckMatchingBones(model1, model2)
	for b = 0, model1:GetBoneCount() - 1 do
		if U.LookupBoneCached(model2, model1:GetBoneName(b)) ~= nil then
			return true
		end
	end

	return false
end

function U.IsAttachmentBasedOn(current, base)
	while current ~= nil do
		if current == base then return true end
		local att = MW2TFA.Atts[current]
		if att == nil then return false end
		current = att.Base
	end

	return false
end

 
 
local function requireAttachment(ent, attName)
	ent.m_AttachmentRequests = ent.m_AttachmentRequests or {}
	ent.m_AttachmentDeliveries = ent.m_AttachmentDeliveries or {}

	local attId = U.LookupAttachmentCached(ent, attName)
	if attId == nil then return nil end

	if ent.m_AttachmentRequests[attId] == nil then
		ent.m_AttachmentRequests[attId] = Matrix()
		ent.m_AttachmentDeliveries[attId] = {Pos = Vector(), Ang = Angle()}

		timer.Simple(0, function()
			if not IsValid(ent) then return end

			local attData = ent:GetAttachment(attId)
			local worldMatrix = ent:GetBoneMatrix(0)
			if not attData or not worldMatrix then
				ent.m_AttachmentRequests[attId] = nil
				return
			end

			local computeMatrix = Matrix()
			computeMatrix:SetTranslation(attData.Pos)
			computeMatrix:SetAngles(attData.Ang)

			ent.m_AttachmentRequests[attId] = worldMatrix:GetInverse() * computeMatrix
		end)
	end

	if not ent.m_bMW2TFAFastAttachment then
		ent:AddCallback("BuildBonePositions", function(e)
			local matrix = e:GetBoneMatrix(0)
			if matrix == nil then return end

			for id, localMat in pairs(e.m_AttachmentRequests) do
				local newMatrix = matrix * localMat
				local delivery = e.m_AttachmentDeliveries[id]
				delivery.Pos = newMatrix:GetTranslation()
				delivery.Ang = newMatrix:GetAngles()
			end
		end)

		ent.m_bMW2TFAFastAttachment = true
	end

	return attId
end

local emptyAttachment = {Pos = Vector(), Ang = Angle()}

function U.GetFastAttachment(ent, attName)
	local attId = requireAttachment(ent, attName)
	if attId == nil then return emptyAttachment end
	return ent.m_AttachmentDeliveries[attId]
end

 
 
function U.FindAttachmentInChildren(ent, attName, children)
	local foundEnt, foundId = ent, U.LookupAttachmentCached(ent, attName)

	if children then
		for _, c in ipairs(children(ent)) do
			local ce, ca = U.FindAttachmentInChildren(c, attName, children)

			if ca ~= nil then
				foundEnt, foundId = ce, ca
			end
		end
	end

	return foundEnt, foundId
end

 
 
 

M.ZeroVector = Vector(0, 0, 0)
M.ZeroAngle = Angle(0, 0, 0)

function M.SafeLerp(rate, current, target)
	return lerp(clamp(rate, 0, 1), current, target)
end

function M.SafeLerpVector(rate, current, target)
	current.x = M.SafeLerp(rate, current.x, target.x)
	current.y = M.SafeLerp(rate, current.y, target.y)
	current.z = M.SafeLerp(rate, current.z, target.z)
end

function M.SafeLerpAngle(rate, current, target)
	current.p = M.SafeLerp(rate, current.p, target.p)
	current.y = M.SafeLerp(rate, current.y, target.y)
	current.r = M.SafeLerp(rate, current.r, target.r)
end

function M.CosineInterp(rate, current, target)
	rate = (1 - math.cos(rate * math.pi)) * 0.5
	return current * (1 - rate) + target * rate
end

function M.VectorAddAndMul(current, add, mul)
	current.x = current.x + add.x * mul
	current.y = current.y + add.y * mul
	current.z = current.z + add.z * mul
end

function M.AngleAddAndMul(current, add, mul)
	current.p = current.p + add.p * mul
	current.y = current.y + add.y * mul
	current.r = current.r + add.r * mul
end

function M.btn(b)
	return b and 1 or 0
end

 
local function frameStep()
	return clamp(RealFrameTime(), 0, 0.034)
end

function M.NumberDecay(target, current, vel, springConstant, wobbleConstant)
	local force = (target - current) * springConstant + (-vel * wobbleConstant) * math.sqrt(springConstant)
	local rft = frameStep()
	vel = vel + force * rft
	current = current + vel * rft
	return current, vel
end

function M.VectorDecay(target, current, vel, springConstant, wobbleConstant)
	local sq = math.sqrt(springConstant)
	local rft = frameStep()

	vel.x = vel.x + ((target.x - current.x) * springConstant - vel.x * wobbleConstant * sq) * rft
	vel.y = vel.y + ((target.y - current.y) * springConstant - vel.y * wobbleConstant * sq) * rft
	vel.z = vel.z + ((target.z - current.z) * springConstant - vel.z * wobbleConstant * sq) * rft

	current.x = current.x + vel.x * rft
	current.y = current.y + vel.y * rft
	current.z = current.z + vel.z * rft
end

function M.AngleDecay(target, current, vel, springConstant, wobbleConstant)
	local sq = math.sqrt(springConstant)
	local rft = frameStep()

	vel.p = vel.p + ((target.p - current.p) * springConstant - vel.p * wobbleConstant * sq) * rft
	vel.y = vel.y + ((target.y - current.y) * springConstant - vel.y * wobbleConstant * sq) * rft
	vel.r = vel.r + ((target.r - current.r) * springConstant - vel.r * wobbleConstant * sq) * rft

	current.p = current.p + vel.p * rft
	current.y = current.y + vel.y * rft
	current.r = current.r + vel.r * rft
end

function M.CreateVectorSpring(springConstant, wobbleConstant)
	return {
		target = Vector(), lerp = Vector(), vel = Vector(), sc = springConstant, wc = wobbleConstant,
		SetTarget = function(s, t) s.target = t end,
		Decay = function(s, sc, wc) M.VectorDecay(s.target, s.lerp, s.vel, s.sc or sc, s.wc or wc) end,
		GetValue = function(s) return s.lerp end
	}
end

function M.CreateAngleSpring(springConstant, wobbleConstant)
	return {
		target = Angle(), lerp = Angle(), vel = Angle(), sc = springConstant, wc = wobbleConstant,
		SetTarget = function(s, t) s.target = t end,
		Decay = function(s, sc, wc) M.AngleDecay(s.target, s.lerp, s.vel, s.sc or sc, s.wc or wc) end,
		GetValue = function(s) return s.lerp end
	}
end

 
function M.MetersToHU(m)
	return m * 100 / 2.54
end

 
 
 
 
 
 
 

if CLIENT then
	local boneCache = {}

	local function i32(s, o)
		local a, b, c, d = string.byte(s, o + 1, o + 4)
		local n = a + b * 256 + c * 65536 + d * 16777216
		if n >= 2147483648 then n = n - 4294967296 end
		return n
	end

	local function f32(s, o)
		local a, b, c, d = string.byte(s, o + 1, o + 4)
		local sign = d >= 128 and -1 or 1
		local exp = (d % 128) * 2 + math.floor(c / 128)
		local mant = ((c % 128) * 65536) + b * 256 + a
		if exp == 0 then
			if mant == 0 then return 0 end
			return sign * math.ldexp(mant, -149)
		elseif exp == 255 then
			return 0
		end
		return sign * math.ldexp(mant + 8388608, exp - 150)
	end

	local function cstr(s, o)
		local e = string.find(s, "\0", o + 1, true)
		return string.sub(s, o + 1, (e or (o + 1)) - 1)
	end

	 
	function U.ModelBones(model)
		if not model or model == "" then return nil end
		local cached = boneCache[model]
		if cached ~= nil then return cached or nil end

		local data = file.Read(model, "GAME")
		if not data or #data < 168 or string.sub(data, 1, 4) ~= "IDST" then
			boneCache[model] = false
			return nil
		end

		local count, index = i32(data, 156), i32(data, 160)
		local out = {byName = {}}

		for i = 0, count - 1 do
			local b = index + i * 216
			if b + 72 > #data then break end

			local name = cstr(data, b + i32(data, b))
			local pos = Vector(f32(data, b + 32), f32(data, b + 36), f32(data, b + 40))
			 
			local ang = Angle(math.deg(f32(data, b + 64)), math.deg(f32(data, b + 68)), math.deg(f32(data, b + 60)))
			local m = Matrix()
			m:SetTranslation(pos)
			m:SetAngles(ang)

			out[i] = {name = name, parent = i32(data, b + 4), localMatrix = m}
			out.byName[name] = i
		end

		boneCache[model] = out
		return out
	end

	 
	function U.ModelSpaceMatrix(bones, i)
		local bone = bones and bones[i]
		if not bone then return nil end
		if bone.modelMatrix then return bone.modelMatrix end
		local m = bone.localMatrix
		if bone.parent >= 0 then
			local pm = U.ModelSpaceMatrix(bones, bone.parent)
			if pm then m = pm * m end
		end
		bone.modelMatrix = m
		return m
	end

	 
	 
	function U.IsDetachedBone(bones, i)
		local cur = i
		for _ = 1, 64 do
			local bone = bones and bones[cur]
			if not bone then return false end
			if bone.parent < 0 then return cur ~= 0 end
			cur = bone.parent
		end
		return false
	end

	 
	 
	 
	 
	 
	function U.BoneMatrixFromDonor(ent, name, donorModel)
		local donor = U.ModelBones(donorModel)
		local bones = U.ModelBones(ent:GetModel())
		local di = donor and donor.byName[name]
		if not di or not bones then return nil end

		local cur = donor[di].parent
		for _ = 1, 64 do
			if not cur or cur < 0 then return nil end
			local anc = donor[cur]
			local ei = bones.byName[anc.name]
			if ei and not U.IsDetachedBone(bones, ei) then
				local w = U.BoneMatrixRobust(ent, anc.name)
				local msa, msb = U.ModelSpaceMatrix(donor, cur), U.ModelSpaceMatrix(donor, di)
				if w and msa and msb then return w * msa:GetInverseTR() * msb end
				return nil
			end
			cur = anc.parent
		end
	end

	 
	 
	function U.BoneMatrixForPart(ent, name, donorModel)
		local bones = U.ModelBones(ent:GetModel())
		local i = bones and bones.byName[name]
		if not i then return nil end
		if U.IsDetachedBone(bones, i) then
			return donorModel and U.BoneMatrixFromDonor(ent, name, donorModel) or nil
		end
		return U.BoneMatrixRobust(ent, name)
	end

	 
	 
	function U.BoneMatrixRobust(ent, name)
		local id = ent:LookupBone(name)
		 
		if id and ent:GetBoneName(id) ~= "__INVALIDBONE__" then
			local m = ent:GetBoneMatrix(id)
			if m then return m end
		end

		local bones = U.ModelBones(ent:GetModel())
		local i = bones and bones.byName[name]
		if not i then return nil end

		local chain = {}
		local cur = i
		for _ = 1, 64 do
			local bone = bones[cur]
			if not bone then return nil end
			local m = ent:GetBoneName(cur) ~= "__INVALIDBONE__" and ent:GetBoneMatrix(cur)
			if m and cur ~= i then
				for k = #chain, 1, -1 do m = m * chain[k] end
				return m
			end
			chain[#chain + 1] = bone.localMatrix
			cur = bone.parent
			if cur < 0 then return nil end
		end
	end
end

