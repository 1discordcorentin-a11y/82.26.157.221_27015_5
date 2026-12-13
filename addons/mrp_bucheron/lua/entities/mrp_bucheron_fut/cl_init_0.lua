-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_fut/cl_init.lua
include("shared.lua")

local B = MRP_Bucheron

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "trunk") end
end

 
 
function ENT:Draw()
	local kind = self:GetKind()
	if self.mrpEchelle ~= kind and B and B.TrunkScale and kind > 0 then
		self.mrpEchelle = kind
		local lx, ry = B.TrunkScale(kind)
		local m = Matrix()
		m:Scale(Vector(lx, ry, ry))
		self:EnableMatrix("RenderMultiply", m)
		local lo, hi = self:GetModelRenderBounds()
		self:SetRenderBounds(Vector(lo.x * lx, lo.y * ry, lo.z * ry), Vector(hi.x * lx, hi.y * ry, hi.z * ry))
	end
	self:DrawModel()
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

