-- oink.industries
-- lua source: mw2tfa/atts/launchers/rpapa7/att_vm_p30_la_rpapa7_v2.lua
 
 
ATTACHMENT.Base = "att_receiver"
ATTACHMENT.Name = "Wakeup Call"
ATTACHMENT.Icon = Material("zeron/weapons/rpg7/icons/icon_atts_rpapa7.vmt")
ATTACHMENT.UIColor = Color(255, 84, 112)
ATTACHMENT.CosmeticChange = true
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetViewModel("models/zeron/v_rpapa7_v2.mdl")
	weapon.WorldModel = Model("models/zeron/w_rpapa7_v2.mdl")
end

