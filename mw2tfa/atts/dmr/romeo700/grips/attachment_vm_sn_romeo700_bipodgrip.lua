-- oink.industries
-- lua source: mw2tfa/atts/dmr/romeo700/grips/attachment_vm_sn_romeo700_bipodgrip.lua
 
 
ATTACHMENT.Base = "att_vm_bipodgrip"
ATTACHMENT.AttachmentBodygroups = {
    ["ub_rail"] = 1
}


local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
end

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")

end

