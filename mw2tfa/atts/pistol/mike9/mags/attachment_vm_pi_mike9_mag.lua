-- oink.industries
-- lua source: mw2tfa/atts/pistol/mike9/mags/attachment_vm_pi_mike9_mag.lua
 
 
ATTACHMENT.Base = "att_magazine"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_pi_mike9_mag.mdl")

 
ATTACHMENT.BulletList = {
    [0] = {"j_bullet1"},
}


local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
end
