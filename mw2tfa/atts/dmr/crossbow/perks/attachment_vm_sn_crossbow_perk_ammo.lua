-- oink.industries
-- lua source: mw2tfa/atts/dmr/crossbow/perks/attachment_vm_sn_crossbow_perk_ammo.lua
 
 
ATTACHMENT.Base = "att_perk"
ATTACHMENT.Name = "Resourceful"
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/perks/perk_icon_wounding.vmt")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Projectile.PickUp = true
end

