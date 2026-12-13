-- oink.industries
-- lua source: mw2tfa/atts/ar/falpha/grips/attachment_vm_ar_falpha_bipodgrip.lua
 
 
ATTACHMENT.Base = "att_vm_bipodgrip"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_good_offset")
end
