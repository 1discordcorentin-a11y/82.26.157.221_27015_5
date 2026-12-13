-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_charge_posee/cl_init.lua
include("shared.lua")







local GLOW = Material("sprites/light_glow02_add")

 
function ENT:Voyant()
	local reste = self:GetBoum() - CurTime()
	if reste <= 0.6 then return true end

	local periode = math.Clamp(reste * 0.17, 0.09, 0.85)

	return (CurTime() - self:GetDebut()) % periode < periode * 0.35
end







local ECRAN_COIN = Vector(-2.05, -4.5, 3.70)
local ECRAN_L, ECRAN_H = 6.0, 3.5  
local VOYANT = Vector(-2.0, 3.1, 4.0)

function ENT:Draw()
	self:DrawModel()

	local reste = math.max(0, self:GetBoum() - CurTime())
	local s = MRP.S(1)
	local scale = 0.02 / s
	local w, h = ECRAN_L / 0.02 * s, ECRAN_H / 0.02 * s

	 
	cam.Start3D2D(self:LocalToWorld(ECRAN_COIN), (-self:GetRight()):AngleEx(self:GetUp()), scale)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.XS), MRP.Color.OverlayBg)
		MRP.Draw.Text(("%04.1f"):format(reste), MRP.Font.MoneyLarge, w / 2, h / 2, MRP.Color.Danger,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:DrawTranslucent()
	if not self:Voyant() then return end

	render.SetMaterial(GLOW)
	render.DrawSprite(self:LocalToWorld(VOYANT), 10, 10, MRP.Color.Danger)
end

function ENT:Think()
	if not self:Voyant() then return end

	local d = DynamicLight(self:EntIndex())
	if not d then return end

	local col = MRP.Color.Danger
	d.pos = self:GetPos() + self:GetUp() * 6
	d.r, d.g, d.b = col.r, col.g, col.b
	d.brightness = 2
	d.decay = 1200
	d.size = 90
	d.dietime = CurTime() + 0.1
end

