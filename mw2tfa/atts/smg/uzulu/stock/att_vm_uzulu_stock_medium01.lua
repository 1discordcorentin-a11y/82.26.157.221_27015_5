-- oink.industries
-- lua source: mw2tfa/atts/smg/uzulu/stock/att_vm_uzulu_stock_medium01.lua
 
 
ATTACHMENT.Base = "att_vm_stock_medium01"
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Equip = weapon.Animations.Equip_No_Stock
end
