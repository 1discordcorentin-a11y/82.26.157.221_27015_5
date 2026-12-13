-- oink.industries
-- lua source: addons/mrp_egouts/lua/entities/mrp_egouts_bouche/shared.lua









ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bouche d'égout"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

ENT.Model = "models/hunter/tubes/circle2x2.mdl"
ENT.Scale = 0.5       
ENT.Slide = 0.8       

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Sortie")
	self:NetworkVar("Float", 0, "OpenAt")
	self:NetworkVar("Float", 1, "CloseAt")
end

 
function ENT:OpenFrac()
	local now, oa, ca = CurTime(), self:GetOpenAt(), self:GetCloseAt()
	if oa <= 0 or now < oa then return 0 end
	if now < ca then return math.Clamp((now - oa) / self.Slide, 0, 1) end
	return math.Clamp(1 - (now - ca) / self.Slide, 0, 1)
end

 
function ENT:IsOpen()
	local now = CurTime()
	return now >= self:GetOpenAt() + self.Slide * 0.75 and now < self:GetCloseAt()
end

