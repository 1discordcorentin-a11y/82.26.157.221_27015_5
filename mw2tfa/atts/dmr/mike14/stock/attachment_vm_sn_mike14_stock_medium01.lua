-- oink.industries
-- lua source: mw2tfa/atts/dmr/mike14/stock/attachment_vm_sn_mike14_stock_medium01.lua
 
 
ATTACHMENT.Base = "att_vm_stock_medium01"
ATTACHMENT.Bodygroups = {
    ["tag_stock"] = 2
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon:SetGripPoseParameter2("grip_pistolgrip_offset")
end 
