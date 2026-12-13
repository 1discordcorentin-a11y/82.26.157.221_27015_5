-- oink.industries
-- lua source: mw2tfa/atts/shotgun/dpapa12/perks/attachment_vm_sh_dpapa12_perk_slamfire.lua
 
 
ATTACHMENT.Base = "att_perk"
ATTACHMENT.Name = "Slamfire"
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/perks/perk_icon_slamfire.vmt")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
     
     
     
    weapon.Primary.RPM = 450
    weapon.Animations.Rechamber.Length = 0.3
    weapon.Cone.Hip = 1.3 
    weapon.Cone.Max = 7.5 
    weapon.Primary.Automatic = true 
end
