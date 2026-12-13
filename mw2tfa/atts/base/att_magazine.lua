-- oink.industries
-- lua source: mw2tfa/atts/base/att_magazine.lua
 
 
ATTACHMENT.Base = "att_base"
ATTACHMENT.Name = "Default Magazine"
ATTACHMENT.Category = "Magazines"

ATTACHMENT.BulletList = {}
ATTACHMENT.ReserveBulletList = {}
ATTACHMENT.PoseParameter = "bullets_offset"

local small = Vector()

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:SetMagFollowerPoseParam(weapon, val)
	if not IsValid(self.m_Model) then return end

	local ppid = self.m_Model:LookupPoseParameter(self.PoseParameter)
	if not ppid or ppid < 0 then return end

	local min, max = self.m_Model:GetPoseParameterRange(ppid)
	self.m_Model:SetPoseParameter(self.PoseParameter, math.Clamp(val, min or 0, max or 1))
end

function ATTACHMENT:Render(weapon)
	BaseClass.Render(self, weapon)

	if not weapon:IsCarriedByLocalPlayer() or not IsValid(self.m_Model) then return end

	if not weapon:HasFlag("Reloading") then
		self.m_Model._clip = weapon:Clip1()
		self.m_Model._ammo = weapon:Ammo1()
		self:SetMagFollowerPoseParam(weapon, weapon:GetMaxClip1() - weapon:Clip1())
	end
end

local function cacheBones(model, bones)
	for _, name in pairs(bones) do
		model.cachedBones[name] = {id = model:LookupBone(name), remove = false}
	end
end

function ATTACHMENT:PostInitModels(weapon)
	BaseClass.PostInitModels(self, weapon)

	if SERVER or not IsValid(self.m_Model) then return end
	if table.IsEmpty(self.BulletList) and table.IsEmpty(self.ReserveBulletList) then return end

	local m = self.m_Model
	m._requestedReset = false
	m._clip = -1
	m._lastClip = -1
	m._ammo = -1
	m._lastAmmo = -1
	m.BulletList = table.Copy(self.BulletList)
	m.ReserveBulletList = table.Copy(self.ReserveBulletList)

	m:SetupBones()
	m.cachedBones = {}

	for _, bones in pairs(m.BulletList) do
		cacheBones(m, bones)
	end

	for _, bones in pairs(m.ReserveBulletList) do
		cacheBones(m, bones)
	end

	m:AddCallback("BuildBonePositions", function(ent)
		local function scaleBones(e, bones, remove)
			for _, bone in pairs(bones) do
				if e.cachedBones[bone] then
					e.cachedBones[bone].remove = remove
				end
			end
		end

		if ent._lastClip ~= ent._clip then
			for i, bones in pairs(ent.BulletList) do
				scaleBones(ent, bones, ent._clip <= i)
			end

			ent._lastClip = ent._clip
		end

		if ent._lastAmmo ~= ent._ammo + ent._clip then
			for i, bones in pairs(ent.ReserveBulletList) do
				scaleBones(ent, bones, weapon:Clip1() + weapon:Ammo1() < i)
			end

			ent._lastAmmo = ent._ammo + ent._clip
		end

		if ent._requestedReset then
			for i, bones in pairs(ent.BulletList) do
				scaleBones(ent, bones, weapon:Clip1() + weapon:Ammo1() < i)
			end

			ent._requestedReset = false
		end

		for _, boneStuff in pairs(ent.cachedBones) do
			if boneStuff.remove and boneStuff.id then
				local mat = ent:GetBoneMatrix(boneStuff.id)

				if mat ~= nil then
					mat:SetScale(small)
					ent:SetBoneMatrix(boneStuff.id, mat)
				end
			end
		end
	end)
end

function ATTACHMENT:ResetBullets(weapon)
	if not IsValid(self.m_Model) then return end

	self.m_Model._requestedReset = true
	self:SetMagFollowerPoseParam(weapon, weapon:GetMaxClip1() - (weapon:Clip1() + weapon:Ammo1()))
end

