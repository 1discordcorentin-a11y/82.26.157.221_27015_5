-- oink.industries
-- lua source: mw2tfa/atts/base/att_base.lua
 
ATTACHMENT.Name = "Attachment"
ATTACHMENT.Category = "Attachments"
ATTACHMENT.Icon = Material("mg/genericattachment")
ATTACHMENT.RenderOverride = false
ATTACHMENT.ShowOnWorldModel = true

function ATTACHMENT:Render(weapon)
	if self == weapon.bipod then
		local deployed = weapon:HasFlag("BipodDeployed") and 1 or 0

		if IsValid(self.m_Model) then
			self.m_Model:SetPoseParameter("bipod", deployed)
		end

		if IsValid(self.m_TpModel) then
			self.m_TpModel:SetPoseParameter("bipod", deployed)
		end
	end
end

function ATTACHMENT:Stats(weapon)
end

function ATTACHMENT:PostProcess(weapon)
end

function ATTACHMENT:Appearance(model, category)
end

function ATTACHMENT:Init(weapon)
end

function ATTACHMENT:PostInitModels(weapon)
end

function ATTACHMENT:OnRemove(weapon)
	if CLIENT then
		if IsValid(self.m_Model) then
			self.m_Model:Remove()
		end

		if IsValid(self.m_TpModel) then
			self.m_TpModel:Remove()
		end
	end
end

 
function ATTACHMENT:OverrideMaterial(path, mat)
	return path, mat
end

function ATTACHMENT:OverrideWeaponMaterial(path, mat)
	return path, mat
end

function ATTACHMENT:OverrideAttachmentsMaterial(path, mat)
	return path, mat
end

function ATTACHMENT:EnablePlayerColor(weapon)
	if not CLIENT then return end

	for _, m in ipairs({self.m_Model, self.m_TpModel}) do
		if IsValid(m) then
			m.plyColor = Vector()

			function m:GetPlayerColor()
				local owner = IsValid(weapon) and weapon:GetOwner()

				if IsValid(owner) and owner.GetPlayerColor ~= nil then
					self.plyColor = owner:GetPlayerColor()
				end

				return self.plyColor
			end
		end
	end
end

