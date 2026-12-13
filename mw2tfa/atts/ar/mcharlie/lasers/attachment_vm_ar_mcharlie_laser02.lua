-- oink.industries
-- lua source: mw2tfa/atts/ar/mcharlie/lasers/attachment_vm_ar_mcharlie_laser02.lua
 
 
ATTACHMENT.Base = "att_vm_laser02"
ATTACHMENT.AttachmentBodygroups ={
    ["laser"] = 1
}

ATTACHMENT.BonemergeToCategory = {"Barrels"}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
        weapon.LaserAimAngles = Angle(-0.3, 0.05, -45)
        weapon.LaserAimPos = Vector(-2, 0, 0)
end 
