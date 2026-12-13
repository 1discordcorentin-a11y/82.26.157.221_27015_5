-- oink.industries
-- lua source: mw2tfa/atts/shotgun/romeo870/perks/attachment_vm_sh_romeo870_perk_slamfire.lua
 
 
ATTACHMENT.Base = "att_perk"
ATTACHMENT.Name = "Slamfire"
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/perks/perk_icon_slamfire.vmt")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
     
     
     
    weapon.Primary.RPM = 450
    weapon.Animations.Rechamber.Length = 0.3
    weapon.Cone.Hip = weapon.Cone.Hip * 1.85
    weapon.Cone.Ads = weapon.Cone.Ads * 1.85
    weapon.Cone.TacStance = weapon.Cone.TacStance * 1.85

    weapon.Firemodes[1].OnSet = function(weapon)
        weapon.Primary.Automatic = true
        return "Firemode_Semi"
    end
end
