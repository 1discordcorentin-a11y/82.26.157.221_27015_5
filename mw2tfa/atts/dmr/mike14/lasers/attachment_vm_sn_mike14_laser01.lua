-- oink.industries
-- lua source: mw2tfa/atts/dmr/mike14/lasers/attachment_vm_sn_mike14_laser01.lua
 
 
ATTACHMENT.Base = "att_vm_laser01_cylinder"
ATTACHMENT.Bodygroups ={
    ["laser"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.LaserAimAngles = Angle(-0.3, 0.05, -45)
    weapon.LaserAimPos = Vector(-2, 0, -1)
end 
