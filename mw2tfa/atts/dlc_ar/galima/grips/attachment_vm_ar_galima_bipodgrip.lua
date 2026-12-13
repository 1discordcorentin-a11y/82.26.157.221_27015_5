-- oink.industries
-- lua source: mw2tfa/atts/dlc_ar/galima/grips/attachment_vm_ar_galima_bipodgrip.lua
 
 
ATTACHMENT.Base = "att_vm_bipodgrip"
ATTACHMENT.AttachmentBodygroups = {
    ["grip_hide"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end
