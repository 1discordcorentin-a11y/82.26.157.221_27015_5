-- oink.industries
-- lua source: mw2tfa/atts/lmg/mgolf36/lasers/attachment_vm_lm_mgolf36_laser02.lua
 
 
ATTACHMENT.Base = "att_vm_laser02"
ATTACHMENT.BonemergeToCategory = {"Barrels"}

ATTACHMENT.Bodygroups ={
    ["laser"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.LaserAimAngles = Angle(-0.3, 0.05, -45)
    weapon.LaserAimPos = Vector(-2, 0, 0)
end 
