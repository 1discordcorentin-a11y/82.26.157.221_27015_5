-- oink.industries
-- lua source: mw2tfa/atts/lmg/kilo121/grips/attachment_vm_lm_kilo121_angledgrip01.lua
 
 
ATTACHMENT.Base = "att_vm_angledgrip01"
ATTACHMENT.Bodygroups ={
    ["tag_grip_hide"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_ang_offset")
end 
