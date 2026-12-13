-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_tfa_atts.lua
 
 
 

 
local function getDescription(att, class)
	return MW2TFA.BuildDescriptionLines(att, class)
end

local function iconPath(att)
	local icon = att.Icon

	if isstring(icon) then return icon end

	if icon and not isnumber(icon) and icon.GetName then
		local ok, name = pcall(icon.GetName, icon)
		if ok and isstring(name) and name ~= "" and name ~= "___error" then
			return name
		end
	end

	return "entities/tfa_qmark.png"
end

function MW2TFA.BuildTFAAttachment(class, att)
	local tfaAtt = {
		TFADataVersion = 1,
		Name = att.Name or class,
		Description = getDescription(att, class),
		Icon = iconPath(att),
		WeaponTable = {},
		MWClass = class,
		MWCategory = att.Category,

		CanAttach = function(self, wep)
			if wep.MW_CanAttachClass then
				return wep:MW_CanAttachClass(class)
			end

			return true
		end
	}

	if att.UIColor then
		tfaAtt.MWUIColor = att.UIColor
	end

	return tfaAtt
end

 
function MW2TFA.RegisterTFAAttachments()
	if not TFA or not TFA.Attachments or not TFA.Attachments.Register then return end

	local count = 0

	for class, att in pairs(MW2TFA.Atts) do
		if att.ClassName ~= nil then
			local id = MW2TFA.TFAIdFromClass(class)
			local tfaAtt = MW2TFA.BuildTFAAttachment(class, att)

			if TFA.Attachments.RegisterFromTable then
				TFA.Attachments.RegisterFromTable(id, tfaAtt)
			else
				TFA.Attachments.Register(id, tfaAtt)
			end

			count = count + 1
		end
	end

	MW2TFA.Debug("registered %d TFA attachments", count)
end

