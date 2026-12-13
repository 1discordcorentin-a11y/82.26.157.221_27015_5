-- oink.industries
-- lua source: mw2tfa/atts/pistol/cpapa/mags/attachment_vm_pi_cpapa_mag.lua
 
 
ATTACHMENT.Base = "att_magazine"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_pi_cpapa_mag.mdl")
ATTACHMENT.ShowOnWorldModel = false

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
end
