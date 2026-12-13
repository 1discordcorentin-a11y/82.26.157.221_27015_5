-- oink.industries
-- lua source: mw2tfa/atts/dlc_ar/sierra552/grips/attachment_vm_ar_sierra552_vertgrip03.lua
 
 
ATTACHMENT.Base = "att_vm_vertgrip03"
ATTACHMENT.AttachmentBodygroups = {
    ["tag_grip_hide"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end
