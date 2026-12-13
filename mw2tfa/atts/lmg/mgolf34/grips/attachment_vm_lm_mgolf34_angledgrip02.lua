-- oink.industries
-- lua source: mw2tfa/atts/lmg/mgolf34/grips/attachment_vm_lm_mgolf34_angledgrip02.lua
 
 
ATTACHMENT.Base = "att_vm_angledgrip02"
ATTACHMENT.Bodygroups ={
    ["tag_grip_show"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_ang_offset")
end 
