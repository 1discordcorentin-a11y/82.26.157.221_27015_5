-- oink.industries
-- lua source: mw2tfa/atts/ar/falima/stock/attachment_vm_ar_falima_stockno.lua
 
 
ATTACHMENT.Base = "att_vm_stock_no"
ATTACHMENT.Bodygroups ={
    ["tag_stock"] = 1
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
end
