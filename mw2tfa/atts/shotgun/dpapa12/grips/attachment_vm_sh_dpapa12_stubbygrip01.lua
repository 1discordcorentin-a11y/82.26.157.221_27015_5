-- oink.industries
-- lua source: mw2tfa/atts/shotgun/dpapa12/grips/attachment_vm_sh_dpapa12_stubbygrip01.lua
 
 
ATTACHMENT.Base = "att_vm_stubbygrip01"
ATTACHMENT.AttachmentBodygroups = {
    ["tag_grip_hide"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
end 
