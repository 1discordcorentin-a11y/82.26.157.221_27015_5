-- oink.industries
-- lua source: addons/mrp_legiste/lua/entities/mrp_legiste_sac/cl_init.lua
include("shared.lua")







local SPHERE = "models/hunter/misc/sphere1x1.mdl"    
local DIAM = 47.45

function ENT:Initialize()
	local d = self.Demi
	self:SetRenderBounds(-d * 1.2, d * 1.2)
end

local function forme(self)
	if IsValid(self.legForme) then return self.legForme end
	local m = ClientsideModel(SPHERE, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	m:SetMaterial("models/shiny")
	local d = self.Demi
	local mat = Matrix()
	mat:Scale(Vector(d.x * 2 / DIAM, d.y * 2 / DIAM, d.z * 2 / DIAM))
	m:EnableMatrix("RenderMultiply", mat)
	self.legForme = m
	return m
end

function ENT:Draw()
	local m = forme(self)
	if not IsValid(m) then return end

	local t = MRP.Legiste
	m:SetPos(self:GetPos())
	m:SetAngles(self:GetAngles())
	m:SetupBones()

	local c = t.Housse
	render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
	m:DrawModel()
	render.SetColorModulation(1, 1, 1)

	 
	local d = self.Demi
	render.SetColorMaterial()
	render.DrawBox(self:GetPos(), self:GetAngles(), Vector(-d.x * 0.8, -0.6, d.z - 0.4), Vector(d.x * 0.8, 0.6, d.z + 0.3), t.Zip)
end

function ENT:OnRemove()
	if IsValid(self.legForme) then self.legForme:Remove() end
end

