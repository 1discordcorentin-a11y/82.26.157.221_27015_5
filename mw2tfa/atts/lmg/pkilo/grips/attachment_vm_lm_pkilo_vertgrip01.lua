-- oink.industries
-- lua source: mw2tfa/atts/lmg/pkilo/grips/attachment_vm_lm_pkilo_vertgrip01.lua
 
 
ATTACHMENT.Base = "att_vm_vertgrip01"
ATTACHMENT.Bodygroups ={
    ["tag_grip_hide"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end 
