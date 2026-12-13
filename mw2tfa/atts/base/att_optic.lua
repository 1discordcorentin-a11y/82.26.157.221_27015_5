-- oink.industries
-- lua source: mw2tfa/atts/base/att_optic.lua
 
 
 
ATTACHMENT.Base = "att_sight_reticle"

if SERVER then return end

ATTACHMENT._RTTexture = GetRenderTarget("mw19_rt", 512, 512)

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
local ParallaxMaterial = Material("mw19_parallax.vmt")
local RefractTintMaterial = Material("mw19_refracttint.vmt")
local ThermalNoiseMaterial = Material("mw19_thermalnoise.vmt")
local sunMaterial = Material("mg/cursorglow")
local glintMaterial = Material("sprites/glow04_noz")

local function normalizeAngles(a)
	a.p = math.NormalizeAngle(a.p)
	a.y = math.NormalizeAngle(a.y)
	a.r = math.NormalizeAngle(a.r)
	return a
end

function ATTACHMENT:Init(weapon)
	BaseClass.Init(self, weapon)

	self.hideModel = ClientsideModel(self.Optic.HideModel, RENDERGROUP_VIEWMODEL)

	if IsValid(self.hideModel) then
		self.hideModel:SetMoveType(MOVETYPE_NONE)
		self.hideModel:SetNoDraw(true)
	end
end

function ATTACHMENT:OnRemove(weapon)
	BaseClass.OnRemove(self, weapon)

	if IsValid(self.hideModel) then
		self.hideModel:Remove()
	end
end

function ATTACHMENT:Render(weapon, model)
	if not IsValid(self.m_Model) then return end

	if not IsValid(self.hideModel) and self.Optic and self.Optic.HideModel then
		self:Init(weapon)
	end

	local canRemoveLens = weapon:GetAimModeDelta() < 0.5 and weapon:GetRenderAimDelta() > 0.9 and weapon:GetTacStanceDelta() < 0.5

	self.m_Model:SetBodygroup(self.m_Model:FindBodygroupByName(self.Optic.LensBodygroup or "lens"), canRemoveLens and 0 or 1)

	if not canRemoveLens or not IsValid(self.hideModel) then
		self.m_Model:DrawModel()

		if not self.m_bRemovedRT and self.Optic.LensHideMaterial then
			render.PushRenderTarget(self._RTTexture)
			render.PopRenderTarget()
			self.Optic.LensHideMaterial:SetTexture("$basetexture", self._RTTexture)
			self.m_bRemovedRT = true
		end

		return
	end

	self.m_bRemovedRT = false

	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(0)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilReferenceValue(MW2TFA.STENCIL_REF + 2)
	render.SetStencilCompareFunction(STENCIL_NEVER)
	render.SetStencilFailOperation(STENCIL_REPLACE)

	self.m_Model:SetupBones()
	self.m_Model:InvalidateBoneCache()
	local matrix = self.m_Model:GetBoneMatrix(0)

	if matrix then
		self.hideModel:SetPos(matrix:GetTranslation())
		self.hideModel:SetAngles(matrix:GetAngles())
	end

	self.hideModel:DrawModel()

	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render.SetStencilFailOperation(STENCIL_KEEP)

	self.m_Model:DrawModel()

	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilFailOperation(STENCIL_KEEP)

	if self.Optic.Thermal then
		self:DrawThermal(weapon)
	end

	render.SetStencilEnable(false)
	render.ClearStencil()

	self:DoReticleStencil(self.hideModel, self.Reticle, weapon)

	local att = MW2TFA.Utils.GetFastAttachment(self.m_Model, self.Reticle.Attachment or "reticle")

	render.PushRenderTarget(self._RTTexture)
	cam.Start2D()
		render.Clear(0, 0, 0, 0)

		local tintSize = ScrH() * 0.4
		surface.SetMaterial(RefractTintMaterial)
		surface.SetDrawColor(0, 0, 0, 255)
		surface.DrawTexturedRect(tintSize * -0.5, tintSize * -0.5, ScrW() + tintSize, ScrH() + tintSize)

		if not self.Optic.Thermal then
			self:DrawParallax(weapon, Angle(att.Ang))
		end
	cam.End2D()
	render.PopRenderTarget()

	if self.Optic.LensHideMaterial then
		self.Optic.LensHideMaterial:SetTexture("$basetexture", self._RTTexture)
	end
end

local function drawEnt(ent)
	if IsValid(ent) and not ent:GetNoDraw() then
		ent:DrawModel()
	end
end

function ATTACHMENT:DrawThermal(weapon)
	local backgroundColor = self.Optic.ThermalBackgroundColor or Color(50, 50, 50, 240)
	local bodyColor = self.Optic.ThermalBodiesColor or Color(255, 255, 255, 150)

	cam.Start2D()
		surface.SetDrawColor(backgroundColor.r, backgroundColor.g, backgroundColor.b, backgroundColor.a)
		surface.DrawRect(0, 0, ScrW(), ScrH())

		local sun = util.GetSunInfo()

		if sun ~= nil and sun.obstruction > 0 then
			local pos = (EyePos() + sun.direction * 4096):ToScreen()
			local sunSize = ScrH()

			surface.SetMaterial(sunMaterial)
			surface.SetDrawColor(bodyColor.r, bodyColor.g, bodyColor.b, 255 * sun.obstruction)
			surface.DrawTexturedRect(pos.x - sunSize * 0.5, pos.y - sunSize * 0.5, sunSize, sunSize)
		end

		surface.SetMaterial(ThermalNoiseMaterial)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(ScrW() * 0.25, ScrH() * 0.25, ScrW() * 0.5, ScrH() * 0.5)
	cam.End2D()

	render.SetStencilPassOperation(STENCILOPERATION_INCR)

	render.SetBlend(0)
		local owner = weapon:GetOwner()

		if IsValid(owner) and owner.GetHands then
			drawEnt(owner:GetHands())
		end

		cam.Start3D()
			for _, e in ipairs(ents.GetAll()) do
				if (e:IsNPC() or e:IsPlayer() or e:IsNextBot()) and e:Health() > 0 then
					drawEnt(e)
				end
			end
		cam.End3D()
	render.SetBlend(1)

	render.SetStencilCompareFunction(STENCIL_LESS)

	cam.Start2D()
		surface.SetDrawColor(bodyColor.r, bodyColor.g, bodyColor.b, bodyColor.a)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()

	render.SetStencilEnable(false)
	render.ClearStencil()
end

function ATTACHMENT:DrawParallax(weapon, ang)
	ang:Sub(EyeAngles())
	local angDif = normalizeAngles(ang) * 100

	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(0)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilEnable(true)
	render.SetStencilReferenceValue(MW2TFA.STENCIL_REF + 2)

	local shake = weapon.Camera and weapon.Camera.Shake or 0
	local pSize = (self.Optic.ParallaxSize or 300) - 300 - shake * 200

	surface.SetMaterial(ParallaxMaterial)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawTexturedRect(ScrW() * -0.5 - pSize * 0.5 - angDif.y, ScrH() * -0.5 - pSize * 0.5 + angDif.p, ScrW() * 2 + pSize, ScrH() * 2 + pSize)

	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)

	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, ScrW(), ScrH())

	render.SetStencilEnable(false)
	render.ClearStencil()
end

 
function ATTACHMENT:WorldModelRender(weapon)
	if weapon:IsCarriedByLocalPlayer() or not IsValid(self.m_TpModel) then return end

	local pos, ang = self.m_TpModel:GetBonePosition(0)
	if not pos then return end

	if ang:Forward():Dot(EyeAngles():Forward()) > 0 then return end

	local dist = EyePos():Distance(pos)
	if dist < 1024 then return end

	local sizeFactor = dist * 0.01
	local scale = 6 * (0.5 - (weapon.Zoom and weapon.Zoom.FovMultiplier or 1)) * sizeFactor
	local randomSize = math.Rand(0, 2) * sizeFactor

	render.SetMaterial(glintMaterial)
	render.DrawSprite(pos + ang:Forward() * 10 + ang:Up() * 2, scale + randomSize * 2, scale * 0.5 + randomSize, color_white)
end

