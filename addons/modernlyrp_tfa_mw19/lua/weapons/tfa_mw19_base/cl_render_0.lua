-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/cl_render.lua
 
 
local BaseClass = baseclass.Get("tfa_bash_base")

local U = MW2TFA.Utils

MW2TFA.STENCIL_REF = 69

 
 
 

local function isDepthPass(flags)
	flags = flags or 0
	return bit.band(flags, STUDIO_SSAODEPTHTEXTURE) ~= 0 or bit.band(flags, STUDIO_SHADOWDEPTHTEXTURE) ~= 0
end

function SWEP:MW_AttachmentModels(tp)
	local list = {}

	for slot = 1, table.maxn(self.m_CustomizationInUse or {}) do
		local att = self.m_CustomizationInUse[slot]
		local m = att and (tp and att.m_TpModel or att.m_Model)

		if IsValid(m) then
			list[#list + 1] = {att = att, model = m}
		end
	end

	return list
end

local function depth(ent, root)
	local d = 0
	local p = ent:GetParent()

	while IsValid(p) and p ~= root and d < 16 do
		d = d + 1
		p = p:GetParent()
	end

	return d
end

 
local function findAttachment(self, root, attName, tp)
	local bestEnt, bestId = root, IsValid(root) and U.LookupAttachmentCached(root, attName) or nil
	local bestDepth = -1

	for _, e in ipairs(self:MW_AttachmentModels(tp)) do
		local id = U.LookupAttachmentCached(e.model, attName)

		if id then
			local d = depth(e.model, root)

			if d >= bestDepth then
				bestEnt, bestId, bestDepth = e.model, id, d
			end
		end
	end

	return bestEnt, bestId
end

function SWEP:MW_FindViewModelAttachment(attName)
	return findAttachment(self, self.OwnerViewModel, attName, false)
end

function SWEP:MW_FindWorldAttachment(attName)
	return findAttachment(self, self, attName, true)
end

function SWEP:MW_GetTracerOrigin()
	if self:IsCarriedByLocalPlayer() and not self:GetOwner():ShouldDrawLocalPlayer() then
		local ent, id = self:MW_FindViewModelAttachment("muzzle")
		local att = id and IsValid(ent) and ent:GetAttachment(id)
		if att then return att.Pos end
	end

	local ent, id = self:MW_FindWorldAttachment("muzzle")
	local att = id and IsValid(ent) and ent:GetAttachment(id)
	if att then return att.Pos end

	return self:GetPos()
end

 
 
 

local function doAttBodygroups(self, model)
	if not IsValid(model) then return end

	for i = 0, model:GetNumBodyGroups() - 1 do
		model:SetBodygroup(i, 0)
	end

	for _, att in pairs(self.m_CustomizationInUse or {}) do
		if att.AttachmentBodygroups ~= nil then
			for name, value in pairs(att.AttachmentBodygroups) do
				if self:MW_IsBodygroupAllowed(name) then
					local id = model:FindBodygroupByName(name)
					if id ~= -1 then
						model:SetBodygroup(id, value)
					end
				end
			end
		end
	end
end

local function doMaterialOverride(att, model, funcName)
	if not IsValid(model) or not isfunction(att[funcName]) then return end

	for i, mat in ipairs(model:GetMaterials()) do
		local originalPath, originalName = string.GetPathFromFilename(mat), string.GetFileFromFilename(mat)
		local ok, path, name = pcall(att[funcName], att, originalPath, originalName)

		if ok and (path ~= originalPath or name ~= originalName) and path and name then
			local material = Material(path .. name)

			if not material:IsError() then
				model:SetSubMaterial(i - 1, path .. name)
			end
		end
	end
end

function SWEP:MW_GetTotalAttachmentOffset(current)
	local pos, ang = Vector(), Angle()
	local offsets = current.VElement and current.VElement.Offsets

	if offsets ~= nil then
		for _, att in pairs(self.m_CustomizationInUse or {}) do
			local o = offsets[att.ClassName]
			if o ~= nil then
				pos:Add(o[1])
				ang:Add(o[2])
			end
		end
	end

	return pos, ang
end

 
function SWEP:MW_VElementOffset(att)
	local ve = att.VElement
	local oPos, oAng = self:MW_GetTotalAttachmentOffset(att)

	local ang = Angle()
	ang:RotateAroundAxis(ang:Forward(), (ve.Angles or angle_zero).r + oAng.r)
	ang:RotateAroundAxis(ang:Right(), (ve.Angles or angle_zero).y + oAng.y)
	ang:RotateAroundAxis(ang:Up(), (ve.Angles or angle_zero).p + oAng.p)

	local p = ve.Position or vector_origin
	local pos = Vector()
	MW2TFA.Math.VectorAddAndMul(pos, ang:Forward(), p.y + oPos.y)
	MW2TFA.Math.VectorAddAndMul(pos, ang:Right(), p.x + oPos.x)
	MW2TFA.Math.VectorAddAndMul(pos, ang:Up(), p.z + oPos.z)

	return pos, ang
end

function SWEP:MW_MoveVElement(model, att)
	local attModel = model == self.OwnerViewModel and att.m_Model or att.m_TpModel
	if not IsValid(attModel) or not att.VElement then return end

	if model == self.OwnerViewModel then
		return self:MW_PlaceVElement(model, att)
	end

	local pos, ang = self:MW_VElementOffset(att)
	attModel:SetLocalPos(pos)
	attModel:SetLocalAngles(ang)
end

 
 
 
function SWEP:MW_PlaceVElement(vm, att)
	local m = att.m_Model
	if not IsValid(m) or not att.VElement then return end

	local bone = U.LookupBoneCached(vm, att.VElement.Bone)
	local mat = bone and vm:GetBoneMatrix(bone)
	if not mat then return end

	local lpos, lang = self:MW_VElementOffset(att)
	local pos, ang = LocalToWorld(lpos, lang, mat:GetTranslation(), mat:GetAngles())

	m:SetPos(pos)
	m:SetAngles(ang)
end

function SWEP:MW_CreateAttachmentModel(att, vm)
	local proxy = self.MWProxy

	doMaterialOverride(att, vm, "OverrideWeaponMaterial")
	doMaterialOverride(att, self, "OverrideWeaponMaterial")

	for _, other in pairs(self.m_CustomizationInUse) do
		if other ~= att then
			doMaterialOverride(att, other.m_Model, "OverrideAttachmentsMaterial")
			doMaterialOverride(att, other.m_TpModel, "OverrideAttachmentsMaterial")
		end
	end

	if att.Model == nil then return end

	if not IsValid(att.m_Model) then
		local m = ClientsideModel(att.Model, RENDERGROUP_VIEWMODEL)
		if not IsValid(m) then return end

		m:SetNoDraw(true)
		m:SetMoveType(MOVETYPE_NONE)
		m:SetNotSolid(true)
		m:DrawShadow(false)
		m:AddEffects(EF_PARENT_ANIMATES)
		m.bAttachmentRenderOverride = att.RenderOverride
		m.MW2TFA_Owner = self
		att.m_Model = m
	end

	local m = att.m_Model

	if att.VElement == nil then
		if m:GetParent() ~= vm then
			m:SetParent(vm)
		end

		if not m:IsEffectActive(EF_BONEMERGE) then
			m:AddEffects(EF_BONEMERGE)
			m:AddEffects(EF_BONEMERGE_FASTCULL)
			m:SetLocalPos(vector_origin)
			m:SetLocalAngles(angle_zero)
		end
	else
		if IsValid(m:GetParent()) then
			m:SetParent(NULL)
		end
		self:MW_PlaceVElement(vm, att)
	end

	if not IsValid(att.m_TpModel) then
		local tp = ClientsideModel(att.Model, RENDERGROUP_OPAQUE)

		if IsValid(tp) then
			tp:SetNoDraw(true)
			tp:SetMoveType(MOVETYPE_NONE)
			tp:SetNotSolid(true)
			tp:DrawShadow(false)
			tp:AddEffects(EF_PARENT_ANIMATES)
			tp.ShowOnWorldModel = att.ShowOnWorldModel
			tp.MW2TFA_Owner = self
			att.m_TpModel = tp

			if att.VElement == nil then
				tp:AddEffects(EF_BONEMERGE)
				tp:AddEffects(EF_BONEMERGE_FASTCULL)
				tp:SetParent(self)
			else
				local bone = U.LookupBoneCached(self, att.VElement.Bone)
				if bone then
					tp:FollowBone(self, bone)
				end
			end

			if isfunction(att.PostInitModels) then
				local ok, err = pcall(att.PostInitModels, att, proxy)
				if not ok then MW2TFA.Error("%s:PostInitModels failed: %s", tostring(att.ClassName), tostring(err)) end
			end
		end
	end

	if att.VElement ~= nil then
		self:MW_MoveVElement(self, att)
	end

	doAttBodygroups(self, att.m_Model)
	doAttBodygroups(self, att.m_TpModel)
	doMaterialOverride(att, att.m_Model, "OverrideMaterial")
	doMaterialOverride(att, att.m_TpModel, "OverrideMaterial")
end

function SWEP:MW_SetBonemergeParents(vm)
	for _, att in pairs(self.m_CustomizationInUse) do
		if att.Model ~= nil and att.VElement == nil and IsValid(att.m_Model) then
			for _, parent in pairs(self.m_CustomizationInUse) do
				if parent ~= att and parent.Model ~= nil and IsValid(parent.m_Model) then
					if att.BonemergeToCategory ~= nil and table.HasValue(att.BonemergeToCategory, parent.Category) then
						att.m_Model:SetParent(parent.m_Model)
						if IsValid(att.m_TpModel) and IsValid(parent.m_TpModel) then
							att.m_TpModel:SetParent(parent.m_TpModel)
						end

						att.m_Model:SetupBones()
						parent.m_Model:SetupBones()

						if not U.CheckMatchingBones(att.m_Model, parent.m_Model) then
							att.m_Model:SetParent(vm)
							if IsValid(att.m_TpModel) then att.m_TpModel:SetParent(self) end
						else
							break
						end
					end

					if att.BonemergeToAttachment ~= nil and table.HasValue(att.BonemergeToAttachment, parent.ClassName) and U.CheckMatchingBones(att.m_Model, parent.m_Model) then
						att.m_Model:SetParent(parent.m_Model)
						if IsValid(att.m_TpModel) and IsValid(parent.m_TpModel) then
							att.m_TpModel:SetParent(parent.m_TpModel)
						end
						break
					end
				end
			end
		end
	end
end

 
 
 
 
 

local skinMatCache = {}

local function skinMaterial(p)
	local m = skinMatCache[p]
	if not m then
		m = Material(p)
		skinMatCache[p] = m
	end
	return m
end

function SWEP:MW_GetSkin()
	for _, att in pairs(self.m_CustomizationInUse or {}) do
		if istable(att.Skin) then return att end
	end
end

 
function SWEP:MW_SkinBegin(ent)
	 
	 
	local universel = hook.Run("MRP.SkinArme", self, ent)
	if universel ~= nil then return universel end

	local skin = self:MW_GetSkin()
	if not skin or not IsValid(ent) then return false end

	 
	local model = ent:GetModel()

	if ent.m_MW2TFASkinFor ~= skin or ent.m_MW2TFASkinModel ~= model then
		local list = {}
		for i, m in ipairs(ent:GetMaterials()) do
			local r = skin.Skin[string.lower(string.Replace(m, "\\", "/"))]
			if r then list[#list + 1] = {i - 1, skinMaterial(r)} end
		end
		ent.m_MW2TFASkinFor, ent.m_MW2TFASkinModel, ent.m_MW2TFASkinList = skin, model, list
	end

	if #ent.m_MW2TFASkinList == 0 then return false end

	for _, o in ipairs(ent.m_MW2TFASkinList) do
		render.MaterialOverrideByIndex(o[1], o[2])
	end

	return true
end

function SWEP:MW_SkinEnd(active)
	if active then render.MaterialOverrideByIndex() end
end

 
 
 
 
 
 
local function rigModel(self, key, model)
	self.MW_AimRig = self.MW_AimRig or {}
	local e = self.MW_AimRig[key]
	if IsValid(e) and e:GetModel() == model then return e end
	if IsValid(e) then e:Remove() end

	e = ClientsideModel(model, RENDERGROUP_OTHER)
	if not IsValid(e) then return nil end

	e:SetNoDraw(true)
	e:DrawShadow(false)
	self.MW_AimRig[key] = e
	return e
end

function SWEP:MW_RemoveAimRig()
	for _, e in pairs(self.MW_AimRig or {}) do
		if IsValid(e) then e:Remove() end
	end

	self.MW_AimRig = nil
end

 
 
 
 
 
local CALIB_TIME = 1  
local CALIB_GAIN = 0.15
local CALIB_MAX = 2

function SWEP:MW_CalibrateAim()
	local s = self:MW_GetSight()
	if not s or not s.Reticle or not s.AimPos or not IsValid(s.m_Model) then return end
	if s.AimCorrDone then return end

	local steady = self:GetIronSights() and self:GetMWAimMode() == 0 and not self:GetMWTacStance()
		and self:GetMWAimDelta() >= 1 and self:MW_GetRenderAimDelta() >= 1
		and self:GetStatus() == TFA.Enum.STATUS_IDLE and (not self.Camera or (self.Camera.Shake or 0) < 0.05)

	if not steady then
		self.MW_CalibSince = nil
		return
	end

	self.MW_CalibSince = self.MW_CalibSince or RealTime()
	local t = RealTime() - self.MW_CalibSince
	if t < 0.3 then return end  
	if t > 0.3 + CALIB_TIME then
		s.AimCorrDone = true
		return
	end

	local id = s.m_Model:LookupAttachment(s.Reticle.Attachment or "reticle")
	local a = id and id > 0 and s.m_Model:GetAttachment(id)
	if not a then return end

	local view = render.GetViewSetup()
	local lp = WorldToLocal(a.Pos, angle_zero, view.origin, view.angles)
	if lp.x <= 0 then return end

	 
	local c = s.AimCorr or Vector()
	c.x = math.Clamp(c.x + lp.y * CALIB_GAIN, -CALIB_MAX, CALIB_MAX)
	c.z = math.Clamp(c.z - lp.z * CALIB_GAIN, -CALIB_MAX, CALIB_MAX)
	s.AimCorr = c
	s.AimCorrN = (s.AimCorrN or 0) + 1
end

 
function SWEP:MW_GenerateAimOffset(vm)
	local inUse = self.m_CustomizationInUse or {}
	local sight

	for _, att in pairs(inUse) do
		if att.Model ~= nil and att.Reticle ~= nil and IsValid(att.m_Model) then
			sight = att
			break
		end
	end

	if not sight then return true end

	local base = rigModel(self, "base", vm:GetModel())
	if not base then return false end

	base:SetPos(vector_origin)
	base:SetAngles(angle_zero)

	local idle = self:MW_GetAnim("Idle")
	local seq = idle and idle.Sequences and idle.Sequences[1] and base:LookupSequence(idle.Sequences[1]) or -1
	if seq < 0 then seq = base:LookupSequence("idle") end
	if seq >= 0 then
		base:ResetSequence(seq)
		base:SetCycle(0)
	end

	for i = 0, base:GetNumPoseParameters() - 1 do
		base:SetPoseParameter(base:GetPoseParameterName(i), 0)
	end

	base:InvalidateBoneCache()
	base:SetupBones()

	 
	local chain = {sight}
	for _ = 1, 8 do
		local p = chain[1].m_Model:GetParent()
		if not IsValid(p) or p == vm then break end

		local found
		for _, o in pairs(inUse) do
			if o.m_Model == p then found = o break end
		end

		if not found then break end
		table.insert(chain, 1, found)
	end

	local prev = base

	for _, a in ipairs(chain) do
		local e = rigModel(self, a, a.Model)
		if not e then return false end

		if a.VElement ~= nil then
			if IsValid(e:GetParent()) then e:SetParent(NULL) end

			local bone = base:LookupBone(a.VElement.Bone)
			local m = bone and base:GetBoneMatrix(bone)
			if not m then return false end

			local lpos, lang = self:MW_VElementOffset(a)
			local pos, ang = LocalToWorld(lpos, lang, m:GetTranslation(), m:GetAngles())
			e:SetPos(pos)
			e:SetAngles(ang)
		else
			if e:GetParent() ~= prev then e:SetParent(prev) end
			if not e:IsEffectActive(EF_BONEMERGE) then e:AddEffects(EF_BONEMERGE) end
		end

		e:InvalidateBoneCache()
		e:SetupBones()
		prev = e
	end

	local rigSight = prev
	local offs = self.MW.ViewModelOffsets or {}
	local alignName = offs.Aim and offs.Aim.AlignAttachment or "align"

	 
	local data
	local alignId = base:LookupAttachment(alignName)
	if alignId and alignId > 0 then data = base:GetAttachment(alignId) end

	if not data then
		local bone = base:LookupBone("tag_align_gun")
		local m = bone and base:GetBoneMatrix(bone)
		if m then data = {Pos = m:GetTranslation(), Ang = m:GetAngles()} end
	end

	local rid = rigSight:LookupAttachment(sight.Reticle.Attachment or "reticle")
	local reticleData = rid and rid > 0 and rigSight:GetAttachment(rid)

	if not data or not reticleData then return false end

	local localPos = WorldToLocal(data.Pos, data.Ang, reticleData.Pos, reticleData.Ang)
	local newPos = Vector(-localPos.y, localPos.x + 4, localPos.z)

	 
	if not sight.AimPos or sight.AimPos:DistToSqr(newPos) > 0.0025 then
		sight.AimCorr = nil
		sight.AimCorrN = 0
		sight.AimCorrDone = nil
	end

	sight.AimPos = newPos
	 
	 
	 
	sight.AimAng = Angle(0, 0, 0)
	self.MW_AimMeasured = newPos

	if sight.ReticleHybrid ~= nil then
		local id2 = rigSight:LookupAttachment(sight.ReticleHybrid.Attachment or "reticle2")
		local r2 = id2 and id2 > 0 and rigSight:GetAttachment(id2)

		if r2 then
			local lp, la = WorldToLocal(r2.Pos, r2.Ang, reticleData.Pos, reticleData.Ang)
			sight.HybridAimPos = sight.AimPos + Vector(lp.y, -lp.x, -lp.z)
			sight.HybridAimAng = sight.AimAng + Angle(la.p, la.y, -la.r)
		end
	end

	return true
end

function SWEP:MW_UpdateModels(vm)
	if not self.MW or not IsValid(vm) then return false end
	if vm:GetModel() ~= self.ViewModel and string.lower(vm:GetModel() or "") ~= string.lower(self.ViewModel or "") then return false end

	for slot = 1, table.maxn(self.m_CustomizationInUse) do
		local att = self.m_CustomizationInUse[slot]
		if att then
			self:MW_CreateAttachmentModel(att, vm)
		end
	end

	self:MW_SetBonemergeParents(vm)

	for _, att in pairs(self.m_CustomizationInUse) do
		if isfunction(att.Appearance) then
			pcall(att.Appearance, att, vm, "Weapon")
			pcall(att.Appearance, att, self, "Weapon")

			for _, other in pairs(self.m_CustomizationInUse) do
				if other.Model ~= nil then
					if IsValid(other.m_Model) then pcall(att.Appearance, att, other.m_Model, other.Category) end
					if IsValid(other.m_TpModel) then pcall(att.Appearance, att, other.m_TpModel, other.Category) end
				end
			end
		end
	end

	self.MW_AimOffsetDirty = true
	self.MW_BodygroupsDirty = true
	return true
end

 
function SWEP:MW_EnsureWorldModels()
	if not self.MW_ModelsDirty and not self.MW_WorldModelsDirty then return end

	local owner = self:GetOwner()
	local vm = self.OwnerViewModel

	if self:IsCarriedByLocalPlayer() and IsValid(vm) and owner:GetActiveWeapon() == self and not owner:ShouldDrawLocalPlayer() then
		return  
	end

	local inUse = self.m_CustomizationInUse or {}

	for slot = 1, table.maxn(inUse) do
		local att = inUse[slot]

		if att and att.Model ~= nil and not IsValid(att.m_TpModel) then
			local tp = ClientsideModel(att.Model, RENDERGROUP_OPAQUE)

			if IsValid(tp) then
				tp:SetNoDraw(true)
				tp:SetNotSolid(true)
				tp:DrawShadow(false)
				tp:AddEffects(EF_PARENT_ANIMATES)
				tp.MW2TFA_Owner = self
				att.m_TpModel = tp
			end
		end
	end

	for slot = 1, table.maxn(inUse) do
		local att = inUse[slot]
		local tp = att and att.m_TpModel

		if IsValid(tp) then
			if att.VElement == nil then
				tp:SetParent(self)

				if not tp:IsEffectActive(EF_BONEMERGE) then
					tp:AddEffects(EF_BONEMERGE)
					tp:AddEffects(EF_BONEMERGE_FASTCULL)
				end
			else
				local bone = U.LookupBoneCached(self, att.VElement.Bone)
				if bone then tp:FollowBone(self, bone) end
				self:MW_MoveVElement(self, att)
			end

			doAttBodygroups(self, tp)
			doMaterialOverride(att, tp, "OverrideMaterial")
		end
	end

	 
	for _, att in pairs(inUse) do
		if att.Model ~= nil and att.VElement == nil and IsValid(att.m_TpModel) then
			for _, parent in pairs(inUse) do
				local wanted = (att.BonemergeToCategory and table.HasValue(att.BonemergeToCategory, parent.Category)) or (att.BonemergeToAttachment and table.HasValue(att.BonemergeToAttachment, parent.ClassName))

				if parent ~= att and IsValid(parent.m_TpModel) and wanted then
					att.m_TpModel:SetParent(parent.m_TpModel)

					if not U.CheckMatchingBones(att.m_TpModel, parent.m_TpModel) then
						att.m_TpModel:SetParent(self)
					else
						break
					end
				end
			end
		end
	end

	 
	 
	for _, att in pairs(inUse) do
		if isfunction(att.Appearance) then
			pcall(att.Appearance, att, self, "Weapon")
			for _, other in pairs(inUse) do
				if IsValid(other.m_TpModel) then pcall(att.Appearance, att, other.m_TpModel, other.Category) end
			end
		end
	end

	self.MW_WorldModelsDirty = false
	self.MW_ModelsDirty = false
end

function SWEP:MW_MissingViewModels()
	for _, att in pairs(self.m_CustomizationInUse or {}) do
		if att.Model ~= nil and not IsValid(att.m_Model) then
			return true
		end

		 
		 
		if att.Model ~= nil and att.VElement == nil and not IsValid(att.m_Model:GetParent()) then
			return true
		end
	end

	return false
end

 
 
function SWEP:MW_LostWorldModels()
	local inUse = self.m_CustomizationInUse or {}
	local parents = {[self] = true}

	for _, att in pairs(inUse) do
		if att.Model ~= nil then
			if not IsValid(att.m_TpModel) then return true end
			parents[att.m_TpModel] = true
		end
	end

	 
	for _, att in pairs(inUse) do
		 
		if att.Model ~= nil and not att.MW_TpManual and not parents[att.m_TpModel:GetParent()] then
			return true
		end
	end

	return false
end

 
 
 

local function drawOrder(self, tp)
	local list = self:MW_AttachmentModels(tp)
	local root = tp and self or self.OwnerViewModel

	table.sort(list, function(a, b)
		local da, db = depth(a.model, root), depth(b.model, root)
		if da ~= db then return da < db end
		return (a.att.Slot or 0) < (b.att.Slot or 0)
	end)

	return list
end

function SWEP:ViewModelDrawn(vm, flags)
	 
	 
	self:MW_SkinEnd(self.MW_VMSkinActive)
	self.MW_VMSkinActive = false

	BaseClass.ViewModelDrawn(self, vm, flags)

	if not self.MW or not IsValid(vm) then return end

	if self.MW_ModelsDirty or self:MW_MissingViewModels() then
		if self:MW_UpdateModels(vm) then
			self.MW_ModelsDirty = false
		end
	end

	vm.m_AdsFovMult = self.MW_AdsFovMult or 1

	local depthPass = isDepthPass(flags)

	 
	for _, e in ipairs(drawOrder(self, false)) do
		local m = e.model

		if e.att.VElement then
			self:MW_PlaceVElement(vm, e.att)
		end

		m:InvalidateBoneCache()

		if not m.bAttachmentRenderOverride then
			local skinned = self:MW_SkinBegin(m)
			m:DrawModel(flags)
			self:MW_SkinEnd(skinned)
		else
			m:SetupBones()
		end
	end

	 
	 
	local sig = vm:GetModel()
	for slot = 1, table.maxn(self.m_CustomizationInUse or {}) do
		local att = self.m_CustomizationInUse[slot]
		sig = sig .. "|" .. (att and att.ClassName or "-")
		if att and IsValid(att.m_Model) then
			local p = att.m_Model:GetParent()
			sig = sig .. (IsValid(p) and p:EntIndex() .. tostring(p:GetModel()) or "")
		end
	end

	 
	 
	 
	local aimingNow = self:GetIronSights()
	if aimingNow and not self.MW_AimWasAiming then self.MW_AimOffsetDirty = true end
	self.MW_AimWasAiming = aimingNow

	if sig ~= self.MW_AimSig or self.MW_AimOffsetDirty then
		self.MW_AimSig = sig
		self.MW_AimOffsetDirty = false
		self.MW_AimTries = 60
		self.MW_AimStable = 0
		self.MW_AimLast = nil
	end

	if (self.MW_AimTries or 0) > 0 and not depthPass then
		self.MW_AimMeasured = nil

		if self:MW_GenerateAimOffset(vm) then
			local p = self.MW_AimMeasured

			if not p then
				self.MW_AimTries = 0  
			else
				if self.MW_AimLast and self.MW_AimLast:DistToSqr(p) < 0.0004 then
					self.MW_AimStable = (self.MW_AimStable or 0) + 1
				else
					self.MW_AimStable = 0
				end

				self.MW_AimLast = Vector(p)
				self.MW_AimTries = self.MW_AimStable >= 2 and 0 or self.MW_AimTries - 1
			end
		else
			self.MW_AimTries = self.MW_AimTries - 1
		end
	end

	if not depthPass and (self.MW_AimTries or 0) == 0 then
		self:MW_CalibrateAim()
	end

	if not depthPass then
		 
		for name, ps in pairs(self.MW_Particles or {}) do
			if not ps:IsValid() or ps:IsFinished() then
				self.MW_Particles[name] = nil
			else
				ps:Render()
			end
		end
	end

	 
	local inUse = self.m_CustomizationInUse or {}

	for slot = table.maxn(inUse), 1, -1 do
		local att = inUse[slot]

		if att and IsValid(att.m_Model) and isfunction(att.Render) then
			local ok, err = pcall(att.Render, att, self.MWProxy, att.m_Model, flags)

			if not ok and not self.MW_RenderErrorShown then
				self.MW_RenderErrorShown = true
				MW2TFA.Error("%s:Render failed: %s", tostring(att.ClassName), tostring(err))
			end
		end
	end

	 
	for shell in pairs(self.MW_Shells or {}) do
		if IsValid(shell) then
			shell:DrawModel(flags)
		else
			self.MW_Shells[shell] = nil
		end
	end

	if not depthPass then
		self:MW_UpdateCameraMatrix(vm)
	end
end

