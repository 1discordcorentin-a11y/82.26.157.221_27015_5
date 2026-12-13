-- oink.industries
-- lua source: mw2tfa/atts/ar/scharlie/grips/attachment_vm_ar_scharlie_stubbygrip01.lua
 
 
ATTACHMENT.Base = "att_vm_stubbygrip01"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end
