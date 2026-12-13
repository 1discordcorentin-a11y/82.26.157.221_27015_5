-- oink.industries
-- lua source: mw2tfa/atts/lmg/mkilo3/lasers/attachment_vm_lm_mkilo3_laser03_cylinder.lua
 
 
ATTACHMENT.Base = "att_vm_laser03_cylinder"
ATTACHMENT.Bodygroups ={
    ["laser"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.LaserAimAngles = Angle(-0.3, 0.05, -15)
    weapon.LaserAimPos = Vector(1, 0, -3)
end 
