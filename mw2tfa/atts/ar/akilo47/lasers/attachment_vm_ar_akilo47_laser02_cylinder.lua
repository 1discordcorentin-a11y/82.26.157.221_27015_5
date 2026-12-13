-- oink.industries
-- lua source: mw2tfa/atts/ar/akilo47/lasers/attachment_vm_ar_akilo47_laser02_cylinder.lua
 
 
ATTACHMENT.Base = "att_vm_laser02_cylinder"
ATTACHMENT.BonemergeToCategory = {"Barrels"}
ATTACHMENT.AttachmentBodygroups ={
    ["laser"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
        weapon.LaserAimAngles = Angle(-0.3, 0.05, -45)
        weapon.LaserAimPos = Vector(-2, 0, 0)
end 
