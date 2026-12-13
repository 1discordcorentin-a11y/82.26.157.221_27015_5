-- oink.industries
-- lua source: mw2tfa/atts/pistol/mike/grips/attachment_vm_pi_mike_grip.lua
 
 
ATTACHMENT.Base = "att_pistolgrip"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_pi_mike_grip.mdl")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)

end
