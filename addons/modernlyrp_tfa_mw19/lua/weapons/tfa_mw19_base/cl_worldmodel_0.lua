-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/cl_worldmodel.lua
 
local BaseClass = baseclass.Get("tfa_bash_base")

local U = MW2TFA.Utils

local zeroAng = Angle()
local zeroVec = Vector()

 
 
 
 
 
 
local function isAncestor(ent, of)
	local p, n = of:GetParent(), 0
	while IsValid(p) and n < 16 do
		if p == ent then return true end
		p, n = p:GetParent(), n + 1
	end
	return false
end

 
 
 
 
local function sameParents(cache, inUse)
	local keys, n = cache.keys, 0

	for slot = 1, table.maxn(inUse) do
		local att = inUse[slot]
		local tp = att and att.m_TpModel

		if IsValid(tp) then
			n = n + 1
			local k = keys[n]

			if not k or k.att ~= att or k.tp ~= tp or k.parent ~= tp:GetParent() or k.manual ~= att.MW_TpManual
				or k.bonemerge ~= tp:IsEffectActive(EF_BONEMERGE) then
				return false
			end
		end
	end

	return n == #keys
end

function SWEP:MW_ResolveWorldParents()
	local inUse = self.m_CustomizationInUse or {}
	local cache = self.MW_ParentsCache

	if cache and cache.until_ > RealTime() and sameParents(cache, inUse) then return end

	self:MW_ResolveWorldParentsNow(inUse)

	local keys = {}

	for slot = 1, table.maxn(inUse) do
		local att = inUse[slot]
		local tp = att and att.m_TpModel

		if IsValid(tp) then
			keys[#keys + 1] = {att = att, tp = tp, parent = tp:GetParent(), manual = att.MW_TpManual,
				bonemerge = tp:IsEffectActive(EF_BONEMERGE)}
		end
	end

	self.MW_ParentsCache = {keys = keys, until_ = RealTime() + 0.5}
end

function SWEP:MW_ResolveWorldParentsNow(inUse)
	for slot = 1, table.maxn(inUse) do
		local att = inUse[slot]
		local tp = att and att.m_TpModel

		if IsValid(tp) then
			local want

			if att.VElement ~= nil then
				local bone = U.LookupBoneCached(self, att.VElement.Bone)

				local wb = U.ModelBones(self:GetModel())
				local detached = bone and wb and wb.byName[att.VElement.Bone] and U.IsDetachedBone(wb, wb.byName[att.VElement.Bone])

				if bone and (detached or self:GetBoneName(bone) == "__INVALIDBONE__") then
					 
					att.MW_TpManual = {ent = self, bone = att.VElement.Bone, ve = true, donor = self.ViewModel}
					if IsValid(tp:GetParent()) then tp:SetParent(NULL) end
				else
					att.MW_TpManual = nil
					if bone and tp:GetParent() ~= self then
						tp:FollowBone(self, bone)
						self:MW_MoveVElement(self, att)
					end
				end
			else
				for pslot = 1, table.maxn(inUse) do
					local parent = inUse[pslot]
					local pm = parent and parent ~= att and parent.m_TpModel

					if IsValid(pm) and not isAncestor(tp, pm) then
						local wanted = (att.BonemergeToCategory and table.HasValue(att.BonemergeToCategory, parent.Category))
							or (att.BonemergeToAttachment and table.HasValue(att.BonemergeToAttachment, parent.ClassName))

						if wanted and U.CheckMatchingBones(tp, pm) then
							want = pm
							break
						end
					end
				end

				want = want or self

				 
				 
				 
				local partBones = U.ModelBones(tp:GetModel())
				local rootName = partBones and partBones[0] and partBones[0].name
				local wantBone = rootName and want:LookupBone(rootName)

				 
				 
				local wantBones = wantBone and U.ModelBones(want:GetModel())
				local detached = wantBones and wantBones.byName[rootName] and U.IsDetachedBone(wantBones, wantBones.byName[rootName])

				if wantBone and (detached or want:GetBoneName(wantBone) == "__INVALIDBONE__") and not att.MW_TpNoManual then
					att.MW_TpManual = {ent = want, bone = rootName, donor = want == self and self.ViewModel or nil}
					if IsValid(tp:GetParent()) then tp:SetParent(NULL) end
					if tp:IsEffectActive(EF_BONEMERGE) then tp:RemoveEffects(EF_BONEMERGE) end
				else
					att.MW_TpManual = nil

					if tp:GetParent() ~= want then
						tp:SetParent(want)
					end

					if not tp:IsEffectActive(EF_BONEMERGE) then
						tp:AddEffects(EF_BONEMERGE)
						tp:AddEffects(EF_BONEMERGE_FASTCULL)
					end
				end
			end

		end
	end
end

 
 
function SWEP:MW_PlaceManualPart(att, model)
	local man = att.MW_TpManual
	if not man or not IsValid(man.ent) then return end

	if not man.ve then
		if not self:MW_PlaceManualPartFromBones(att, model) then
			 
			att.MW_TpManual = nil
			att.MW_TpNoManual = true
			model:SetParent(man.ent)
			model:AddEffects(EF_BONEMERGE)
		end
		return
	end

	local m = U.BoneMatrixForPart(man.ent, man.bone, man.donor)
	if not m then return end

	do
		local lpos, lang = self:MW_VElementOffset(att)
		local off = Matrix()
		off:SetTranslation(lpos)
		off:SetAngles(lang)
		m = m * off
		model:SetPos(m:GetTranslation())
		model:SetAngles(m:GetAngles())
		return
	end
end

 
 
 
function SWEP:MW_PlaceManualPartFromBones(att, model)
	local man = att.MW_TpManual
	local bones = U.ModelBones(model:GetModel())
	if not bones then return false end

	local function try(i)
		local bone = bones[i]
		if not bone then return false end
		local m = U.BoneMatrixForPart(man.ent, bone.name, man.donor)
		local ms = m and U.ModelSpaceMatrix(bones, i)
		if not ms then return false end
		local o = m * ms:GetInverseTR()
		model:SetPos(o:GetTranslation())
		model:SetAngles(o:GetAngles())
		man.idx = i
		return true
	end

	if man.idx and try(man.idx) then return true end
	for i = 0, 255 do
		if not bones[i] then break end
		if try(i) then return true end
	end
	return false
end

 
 
 
 
function SWEP:MW_RequestAttachments()
	if self:IsCarriedByLocalPlayer() then return end
	if not self.HasInitAttachments or (self.AttachmentCount or 0) < 1 then return end
	if (self.MW_AttReqCount or 0) >= 2 or RealTime() < (self.MW_AttReqAt or 0) then return end

	net.Start("TFA_Attachment_Request")
	net.WriteEntity(self)
	net.SendToServer()

	self.MW_AttReqCount = (self.MW_AttReqCount or 0) + 1
	self.MW_AttReqAt = RealTime() + 2
end

hook.Add("NotifyShouldTransmit", "MW2TFA_ReRequestAttachments", function(ent, notDormant)
	if notDormant and ent.IsMW2TFAWeapon then
		ent.MW_AttReqCount = 0
		ent.MW_AttReqAt = 0
	end
end)

 
 
 
 
 
local function partsDepth(self, ent)
	local d, p = 0, ent:GetParent()
	while IsValid(p) and p ~= self and d < 16 do
		d = d + 1
		p = p:GetParent()
	end
	return d
end

local function partDepth(self, e)
	local man = e.att.MW_TpManual
	if man and IsValid(man.ent) and man.ent ~= self then return partsDepth(self, man.ent) + 1 end
	return partsDepth(self, e.model)
end

local function manualOf(att)
	local man = att.MW_TpManual
	local ent = man and man.ent
	if IsValid(ent) then return ent, ent:GetParent() end
	return nil, nil
end

function SWEP:MW_TpPartsOrder()
	local cache = self.MW_TpOrderCache
	local inUse = self.m_CustomizationInUse or {}

	if cache and cache.until_ > RealTime() then
		local keys, n, same = cache.keys, 0, true

		for slot = 1, table.maxn(inUse) do
			local att = inUse[slot]
			local m = att and att.m_TpModel

			if IsValid(m) then
				n = n + 1
				local k = keys[n]
				local man, manParent = manualOf(att)

				if not k or k.att ~= att or k.model ~= m or k.parent ~= m:GetParent() or k.man ~= man or k.manParent ~= manParent then
					same = false
					break
				end
			end
		end

		if same and n == #keys then return cache.list end
	end

	local keys = {}

	for slot = 1, table.maxn(inUse) do
		local att = inUse[slot]
		local m = att and att.m_TpModel

		if IsValid(m) then
			local man, manParent = manualOf(att)
			keys[#keys + 1] = {att = att, model = m, parent = m:GetParent(), man = man, manParent = manParent}
		end
	end

	local list = self:MW_AttachmentModels(true)

	table.sort(list, function(a, b)
		local da, db = partDepth(self, a), partDepth(self, b)
		if da ~= db then return da < db end
		return (a.att.Slot or 0) < (b.att.Slot or 0)
	end)

	self.MW_TpOrderCache = {list = list, keys = keys, until_ = RealTime() + 2}

	return list
end

function SWEP:DrawWorldModel(flags)
	if not self.MW then return BaseClass.DrawWorldModel(self, flags) end

	self:MW_RequestAttachments()

	self:ProcessBodygroups()
	 
	if not self.MW_WorldModelsDirty and (self.MW_NextLostCheck or 0) < RealTime() then
		self.MW_NextLostCheck = RealTime() + 0.5
		if self:MW_LostWorldModels() then self.MW_WorldModelsDirty = true end
	end
	self:MW_EnsureWorldModels()
	self:MW_ResolveWorldParents()

	 
	local offs = self.MW.WorldModelOffsets
	local bone = offs and offs.Bone and U.LookupBoneCached(self, offs.Bone)

	if bone and bone > 0 then
		if IsValid(self:GetOwner()) then
			self:ManipulateBoneAngles(bone, offs.Angles or zeroAng)
			self:ManipulateBonePosition(bone, offs.Pos or zeroVec)
		else
			self:ManipulateBoneAngles(bone, zeroAng)
			self:ManipulateBonePosition(bone, zeroVec)
		end
	end

	self:SetupBones()
	local skinned = self:MW_SkinBegin(self)
	self:DrawModel(flags)
	self:MW_SkinEnd(skinned)

	local list = self:MW_TpPartsOrder()

	for _, e in ipairs(list) do
		local att = e.att

		if not att.DisableWorldModelRender and att.ShowOnWorldModel ~= false then
			if att.MW_TpManual then self:MW_PlaceManualPart(att, e.model) end
			e.model:InvalidateBoneCache()
			local partSkinned = self:MW_SkinBegin(e.model)
			e.model:DrawModel(flags)
			self:MW_SkinEnd(partSkinned)

			if isfunction(att.WorldModelRender) then
				pcall(att.WorldModelRender, att, self.MWProxy)
			elseif not att.RenderOverride and isfunction(att.Render) then
				pcall(att.Render, att, self.MWProxy, e.model, flags)
			end
		end
	end
end

function SWEP:DrawWorldModelTranslucent(flags)
	self:DrawWorldModel(flags)
end

 
 
function SWEP:MW_ThirdPersonShootEffects()
	if not self.MW or self:IsFirstPerson() then return end

	self:MW_EnsureWorldModels()

	local pe = self.MW.ParticleEffects or {}
	local name = pe.MuzzleFlash

	if name and name ~= "" then
		local ent, att = self:MW_FindWorldAttachment("muzzle")

		if att then
			ent:StopParticlesNamed(name)
			ParticleEffectAttach(name, PATTACH_POINT_FOLLOW, ent, att)
		end
	end

	 
	local shell = self.MW.Shell
	local ent, att = self:MW_FindWorldAttachment("shell_eject")

	if att then
		if pe.Ejection and pe.Ejection ~= "" then
			ent:StopParticlesNamed(pe.Ejection)
			ParticleEffectAttach(pe.Ejection, PATTACH_POINT_FOLLOW, ent, att)
		end

		if shell then
			local a = ent:GetAttachment(att)

			if a then
				local data = EffectData()
				data:SetEntity(self)
				data:SetOrigin(a.Pos)
				data:SetAngles(a.Ang)
				data:SetFlags(0)

				local owner = self:GetOwner()
				if IsValid(owner) then
					data:SetNormal(owner:GetVelocity():GetNormalized())
					data:SetMagnitude(owner:GetVelocity():Length())
				end

				if istable(shell) and shell[1] then
					for _, s in ipairs(shell) do
						util.Effect(MW2TFA.TranslateShellEffect(s), data)
					end
				elseif istable(shell) then
					util.Effect("mw2tfa_shelleject_comp", data)
				else
					util.Effect(MW2TFA.TranslateShellEffect(shell), data)
				end
			end
		end
	end
end

 
function SWEP:DoImpactEffect(tr, dmgtype)
	if not self.MW then return BaseClass.DoImpactEffect(self, tr, dmgtype) end
end

 
hook.Add("EntityRemoved", "MW2TFA_CleanupModels", function(ent, fullUpdate)
	if not ent.IsMW2TFAWeapon then return end

	for _, att in pairs(ent.m_CustomizationInUse or {}) do
		if IsValid(att.m_Model) then att.m_Model:Remove() end
		if IsValid(att.m_TpModel) then att.m_TpModel:Remove() end
		if not fullUpdate and IsValid(att.hideModel) then att.hideModel:Remove() end
	end

	if ent.MW_StopViewModelEffects then
		ent:MW_StopViewModelEffects()
	end

	 
	if fullUpdate then
		ent.MW_ModelsDirty = true
		ent.MW_WorldModelsDirty = true
	end
end)

