-- oink.industries
-- lua source: mw2tfa/atts/lmg/mgolf34/grips/attachment_vm_lm_mgolf34_stubbygrip01.lua
 
 
ATTACHMENT.Base = "att_vm_stubbygrip01"
ATTACHMENT.Bodygroups ={
    ["tag_grip_show"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end 
