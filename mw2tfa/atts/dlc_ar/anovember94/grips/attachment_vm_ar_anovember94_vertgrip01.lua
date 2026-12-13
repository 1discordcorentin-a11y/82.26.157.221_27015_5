-- oink.industries
-- lua source: mw2tfa/atts/dlc_ar/anovember94/grips/attachment_vm_ar_anovember94_vertgrip01.lua
 
 
ATTACHMENT.Base = "att_vm_vertgrip01"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vertbutawesome_offset")
end
