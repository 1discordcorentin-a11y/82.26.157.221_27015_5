-- oink.industries
-- lua source: mw2tfa/atts/ar/falima/grips/attachment_vm_ar_falima_vertgrip03.lua
 
 
ATTACHMENT.Base = "att_vm_vertgrip03"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end
