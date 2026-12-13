-- oink.industries
-- lua source: mw2tfa/atts/shotgun/charlie725/grips/attachment_vm_sh_charlie725_angledgrip02.lua
 
 
ATTACHMENT.Base = "att_vm_angledgrip02"


local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
end

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_ang_offset")

end 
