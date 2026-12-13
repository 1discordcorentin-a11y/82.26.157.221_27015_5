-- oink.industries
-- lua source: mw2tfa/atts/ar/akilo47/grips/attachment_vm_ar_akilo47_bipodgrip.lua
 
 
ATTACHMENT.Base = "att_vm_bipodgrip"
ATTACHMENT.BonemergeToCategory = {"Barrels"}
ATTACHMENT.AttachmentBodygroups ={
    ["handguard"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter("grip_vert_offset")
end
