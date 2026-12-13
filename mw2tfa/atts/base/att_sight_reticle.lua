-- oink.industries
-- lua source: mw2tfa/atts/base/att_sight_reticle.lua
 
 
ATTACHMENT.Base = "att_sight"
ATTACHMENT.RenderOverride = true

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Render(weapon)
	BaseClass.Render(self, weapon)
	self:DoReticleStencil(self.m_Model, self.Reticle, weapon)
end

function ATTACHMENT:DoReticleStencil(model, ret, weapon)
	if not IsValid(model) or ret == nil then return end

	local viewEnt = GetViewEntity()
	if IsValid(viewEnt) and CurTime() < viewEnt:GetNWFloat("MW19_EMPEffect", CurTime()) then
		model:DrawModel()
		return
	end

	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(0)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilEnable(true)
	render.SetStencilReferenceValue(MW2TFA.STENCIL_REF + 1)

	if ret.Squash ~= nil then
		model:ManipulateBoneScale(0, Vector(Lerp(weapon:GetRenderAimDelta(), 1, ret.Squash), 1, 1))
	end

	model:DrawModel()
	render.SetStencilCompareFunction(STENCIL_EQUAL)

	local att = MW2TFA.Utils.GetFastAttachment(self.m_Model, ret.Attachment or "reticle")
	local vm = weapon:GetViewModel()
	local size = (ret.Size or 1) * (IsValid(vm) and vm.m_AdsFovMult or 1)

	render.SetMaterial(ret.Material)

	local offset = att.Ang:Forward() * 100

	if ret.Offset ~= nil then
		offset = offset + att.Ang:Right() * ret.Offset.x
		offset = offset + att.Ang:Up() * ret.Offset.y
	end

	render.DrawQuadEasy(att.Pos + offset, att.Ang:Forward():GetNegated(), size * 0.01, size * 0.01, ret.Color or color_white, -att.Ang.r + 180)

	render.SetStencilEnable(false)
	render.ClearStencil()
end

