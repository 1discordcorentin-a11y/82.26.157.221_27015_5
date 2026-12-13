-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_cctv_public/cl_init.lua
include("shared.lua")






local C = MRP_CCTV
local glow = Material("sprites/light_glow02_add")

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	if self:GetBroken() then return end

	local now = CurTime()
	local on

	if self:GetJammed() then
		on = math.sin(now * 37 + self:EntIndex()) * math.sin(now * 11) > 0.35
	else
		on = (now + self:EntIndex() * 0.37) % 2 < 1.2
	end

	if not on then return end

	render.SetMaterial(glow)
	render.DrawSprite(self:LocalToWorld(C.LedPos), 3, 3, MRP.Color.Danger)
end

