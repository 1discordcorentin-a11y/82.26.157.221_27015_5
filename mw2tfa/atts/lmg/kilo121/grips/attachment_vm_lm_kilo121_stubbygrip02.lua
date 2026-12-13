-- oink.industries
-- lua source: mw2tfa/atts/lmg/kilo121/grips/attachment_vm_lm_kilo121_stubbygrip02.lua
 
 
ATTACHMENT.Base = "att_vm_stubbygrip02"
ATTACHMENT.Bodygroups ={
    ["tag_grip_hide"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end 
