-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_ragdoll.lua

























local R = MRP.Ragdoll
local NW = R.NW
local GREY = Vector(0.24, 0.34, 0.41)

 
function R.OwnerOf(rag)
	local p = rag.mrpRagOwner
	if IsValid(p) then return p end

	p = rag:GetNW2Entity(NW.Player)
	return IsValid(p) and p or nil
end

 
function R.ScaleOf(rag)
	return rag.mrpRagScale or rag:GetNW2Float(NW.Scale, 1)
end

local function playerColor(self)
	local c = self:GetNW2Vector(NW.Color)
	if c and not c:IsZero() then return c end

	local p = R.OwnerOf(self)
	return p and p.GetPlayerColor and p:GetPlayerColor() or GREY
end

local function shrink(ent, count)
	local s = R.ScaleOf(ent)

	if s and math.abs(s - 1) >= 0.01 then
		local pelvis = ent:LookupBone("ValveBiped.Bip01_Pelvis") or 0
		local pm = ent:GetBoneMatrix(pelvis)

		if pm then
			local root = pm:GetTranslation()
			local sv = Vector(s, s, s)

			for i = 0, count - 1 do
				local m = ent:GetBoneMatrix(i)

				if m then
					m:SetTranslation(root + (m:GetTranslation() - root) * s)
					m:Scale(sv)
					ent:SetBoneMatrix(i, m)
				end
			end
		end
	end

	hook.Run("MRP.RagdollBones", ent, count)
end

local function draw(self, flags)
	if not self.mrpRagAppeared then
		local p = R.OwnerOf(self)

		if p then
			self.mrpRagAppeared = true
			hook.Run("MRP.RagdollAppear", self, p)
		end
	end

	if hook.Run("MRP.RagdollDraw", self, flags) == false then return end

	self:DrawModel(flags)

	hook.Run("MRP.RagdollPostDraw", self, flags)
end

 
function R.Watch(rag)
	if not IsValid(rag) then return end

	rag.GetPlayerColor = playerColor
	rag.RenderOverride = draw

	if rag.mrpRagBones then rag:RemoveCallback("BuildBonePositions", rag.mrpRagBones) end
	rag.mrpRagBones = rag:AddCallback("BuildBonePositions", shrink)
end

hook.Add("NetworkEntityCreated", "MRP.Ragdoll", function(ent)
	if ent:GetClass() == "prop_ragdoll" then R.Watch(ent) end
end)

 
local function adopt(ply, rag)
	if rag.mrpRagOwner == ply then return end

	rag.mrpRagOwner = ply
	rag.mrpRagScale = ply:GetModelScale() or 1
	if math.abs((rag:GetModelScale() or 1) - 1) > 0.001 then rag:SetModelScale(1, 0) end

	R.Watch(rag)
end

hook.Add("CreateClientsideRagdoll", "MRP.Ragdoll", function(owner, rag)
	if IsValid(owner) and owner:IsPlayer() and IsValid(rag) then adopt(owner, rag) end
end)

 
timer.Create("MRP.Ragdoll.Engine", 0.1, 0, function()
	for _, ply in player.Iterator() do
		if not ply:Alive() then
			local rag = ply:GetRagdollEntity()
			if IsValid(rag) then adopt(ply, rag) end
		end
	end
end)

 
for _, ent in ipairs(ents.FindByClass("prop_ragdoll")) do R.Watch(ent) end

