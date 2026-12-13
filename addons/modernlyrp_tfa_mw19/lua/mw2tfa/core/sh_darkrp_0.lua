-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_darkrp.lua
 
 
if CLIENT then return end

hook.Add("onDarkRPWeaponDropped", "MW2TFA_KeepAttachments", function(ply, spawned, wep)
	if not MW2TFA.CV.KeepAttachmentsOnDrop:GetBool() then return end
	if not IsValid(wep) or not wep.IsMW2TFAWeapon or not IsValid(spawned) then return end

	spawned.MW2TFA_Attachments = wep:MW_GetTFASelection()
end)

hook.Add("playerPickedUpWeapon", "MW2TFA_KeepAttachments", function(ply, spawned, wep)
	if not IsValid(spawned) or not spawned.MW2TFA_Attachments then return end
	if not IsValid(wep) or not wep.IsMW2TFAWeapon then return end

	local atts = spawned.MW2TFA_Attachments

	 
	timer.Simple(0.5, function()
		if not IsValid(wep) or not wep.SetTFAAttachment then return end

		for cat, id in pairs(atts) do
			wep:SetTFAAttachment(cat, id, true, true)
		end
	end)
end)

