-- oink.industries
-- lua source: mw2tfa/atts/smg/augolf/grips/attachment_vm_sm_augolf_angledgrip02.lua
 
 
ATTACHMENT.Base = "att_vm_angledgrip02"
ATTACHMENT.Bodygroups = {
    ["tag_grip_hide"] = 1,
    ["tag_grip_attach"] = 1
}


local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
end

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_ang_offset")

end 
