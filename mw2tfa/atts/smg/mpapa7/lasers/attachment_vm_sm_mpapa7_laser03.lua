-- oink.industries
-- lua source: mw2tfa/atts/smg/mpapa7/lasers/attachment_vm_sm_mpapa7_laser03.lua
 
 
ATTACHMENT.Base = "att_vm_laser03_cylinder"
ATTACHMENT.AttachmentBodygroups ={
    ["tag_laser"] = 1,
    ["tag_rail"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
        weapon.LaserAimAngles = Angle(-0.3, 0.05, -45)
        weapon.LaserAimPos = Vector(-2, 0, 0)
end 
