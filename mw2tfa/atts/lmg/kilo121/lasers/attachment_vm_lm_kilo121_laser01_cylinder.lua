-- oink.industries
-- lua source: mw2tfa/atts/lmg/kilo121/lasers/attachment_vm_lm_kilo121_laser01_cylinder.lua
 
 
ATTACHMENT.Base = "att_vm_laser01_cylinder"
ATTACHMENT.BonemergeToCategory = {"Barrels"}
ATTACHMENT.AttachmentBodygroups ={
    ["laser"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.LaserAimAngles = Angle(-0.3, 0.05, -15)
    weapon.LaserAimPos = Vector(-1, 0, -2)
end 
