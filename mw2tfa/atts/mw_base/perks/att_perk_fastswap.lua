-- oink.industries
-- lua source: mw2tfa/atts/mw_base/perks/att_perk_fastswap.lua
 
 
ATTACHMENT.Base = "att_perk"
ATTACHMENT.Name = "Amped"
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/perks/perk_icon_fastswap.vmt")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    
    weapon.Animations.Draw.Fps = weapon.Animations.Draw.Fps * 1.5
    weapon.Animations.Holster.Fps = weapon.Animations.Holster.Fps * 1.5
end
