-- oink.industries
-- lua source: mw2tfa/atts/dlc_ar/sierra552/barrels/attachment_vm_ar_sierra552_barrel.lua
 
 
ATTACHMENT.Base = "att_barrel"
ATTACHMENT.Model = Model("models/viper/mw/attachments/sierra552/attachment_vm_ar_sierra552_barrel.mdl")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
     
end 
