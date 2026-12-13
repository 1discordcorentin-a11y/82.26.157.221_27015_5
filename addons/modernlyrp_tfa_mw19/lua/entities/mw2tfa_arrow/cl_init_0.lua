-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/entities/mw2tfa_arrow/cl_init.lua
include("shared.lua")

killicon.Add("mw2tfa_arrow", "VGUI/entities/mg_crossbow", Color(255, 0, 0, 255))

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.bTracerOn = false

function ENT:Initialize()
	 
	if self:GetWhistle() then
		self:EmitSound("MW19_Crossbow.Bone")
	end
end

function ENT:DrawTranslucent(flags)
	if self:GetVelocity():LengthSqr() > 0 or self:GetNailed() then
		self:DrawModel(flags)

		if not self.bTracerOn and not self:GetNailed() then
			ParticleEffectAttach("arrow_trail", PATTACH_ABSORIGIN_FOLLOW, self, 0)
			self.bTracerOn = true
		end
	end
end

