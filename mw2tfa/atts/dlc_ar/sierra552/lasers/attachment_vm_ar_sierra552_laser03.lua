-- oink.industries
-- lua source: mw2tfa/atts/dlc_ar/sierra552/lasers/attachment_vm_ar_sierra552_laser03.lua
 
 
ATTACHMENT.Base = "att_vm_laser03_cylinder"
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
