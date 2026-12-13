-- oink.industries
-- lua source: mw2tfa/atts/dlc_smg/victor/grips/attachment_vm_sm_victor_stubbygrip02.lua
 
 
ATTACHMENT.Base = "att_vm_stubbygrip02"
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
    weapon:SetGripPoseParameter("grip_vertpro_offset")
end 
