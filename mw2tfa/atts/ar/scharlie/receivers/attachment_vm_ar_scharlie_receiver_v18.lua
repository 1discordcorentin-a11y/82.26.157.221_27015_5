-- oink.industries
-- lua source: mw2tfa/atts/ar/scharlie/receivers/attachment_vm_ar_scharlie_receiver_v18.lua
 
 
ATTACHMENT.Base = "att_receiver"
ATTACHMENT.Name = "Black Adder"
ATTACHMENT.UIColor = CUSTOMIZATION_COLOR_EPIC
ATTACHMENT.CosmeticChange = true
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_ar_scharlie_receiver_v18.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/scharlie/icon_attachment_ar_scharlie_receiver.vmt")
ATTACHMENT.Bodygroups = {
    ["receiver"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
     
     
     
     
     
     
     
end
