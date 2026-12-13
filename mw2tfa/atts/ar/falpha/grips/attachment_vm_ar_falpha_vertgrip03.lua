-- oink.industries
-- lua source: mw2tfa/atts/ar/falpha/grips/attachment_vm_ar_falpha_vertgrip03.lua
 
 
ATTACHMENT.Base = "att_vm_vertgrip03"
ATTACHMENT.Bodygroups = {
    ["tag_grip_hide"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_good_offset")
end
