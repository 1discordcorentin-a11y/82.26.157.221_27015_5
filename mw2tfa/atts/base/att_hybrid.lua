-- oink.industries
-- lua source: mw2tfa/atts/base/att_hybrid.lua
 
ATTACHMENT.Base = "att_optic"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Render(weapon)
	if not IsValid(self.m_Model) then return end

	if weapon:GetAimModeDelta() > 0.3 then
		self.m_Model:SetBodygroup(self.m_Model:FindBodygroupByName(self.Optic.LensBodygroup or "lens"), 1)
		self:DoReticleStencil(self.m_Model, self.ReticleHybrid, weapon)
	else
		BaseClass.Render(self, weapon)
	end
end

