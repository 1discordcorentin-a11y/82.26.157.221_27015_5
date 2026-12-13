-- oink.industries
-- lua source: mw2tfa/atts/shotgun/dpapa12/muzzles/attachment_vm_sh_dpapa12_comp.lua
 
 
ATTACHMENT.Base = "att_vm_compensator_shgn01"
ATTACHMENT.Name = "Compensator"
ATTACHMENT.Model = Model("models/viper/mw/attachments/dpapa12/attachment_vm_sh_dpapa12_comp.mdl")
ATTACHMENT.BonemergeToCategory = {"Barrels"}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
end 
