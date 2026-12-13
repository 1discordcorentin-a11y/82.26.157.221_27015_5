-- oink.industries
-- lua source: mw2tfa/atts/dmr/crossbow/perks/attachment_vm_sn_crossbow_perk_none.lua
 
 
ATTACHMENT.Base = "att_perk"
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Projectile.PickUp = false
end

