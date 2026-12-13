-- oink.industries
-- lua source: mw2tfa/atts/pistol/mike1911/mags/attachment_vm_pi_mike1911_v1_mag.lua
 
 
ATTACHMENT.Base = "att_magazine"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_pi_mike1911_v1_mag.mdl")


local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
end
