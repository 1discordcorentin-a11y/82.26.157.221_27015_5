-- oink.industries
-- lua source: mw2tfa/atts/mw_base/perks/att_perk_nodrop.lua
 
 
ATTACHMENT.Base = "att_perk"
ATTACHMENT.Name = "Rifled Barrel"
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/perks/perk_icon_recon.vmt")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)

    if (weapon.Projectile != nil) then
        weapon.Projectile.Gravity = weapon.Projectile.Gravity * 0.75
        weapon.Projectile.Speed = weapon.Projectile.Speed * 1.25
    end
end
