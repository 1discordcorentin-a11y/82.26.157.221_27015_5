-- oink.industries
-- lua source: mw2tfa/atts/shotgun/dpapa12/muzzles/attachment_vm_sh_dpapa12_muzzlemelee.lua
 
 
ATTACHMENT.Base = "att_vm_breacher02_shgn"
ATTACHMENT.Name = "Breacher Device"
ATTACHMENT.Model = Model("models/viper/mw/attachments/dpapa12/attachment_vm_sh_dpapa12_muzzlemelee.mdl")
ATTACHMENT.BonemergeToCategory = {"Barrels"}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
end 
