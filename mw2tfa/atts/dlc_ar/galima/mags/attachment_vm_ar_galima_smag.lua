-- oink.industries
-- lua source: mw2tfa/atts/dlc_ar/galima/mags/attachment_vm_ar_galima_smag.lua
 
 
ATTACHMENT.Base = "att_magazine"
ATTACHMENT.Name = "M67 10-R Mags"
ATTACHMENT.Model = Model("models/viper/mw/attachments/galima/attachment_vm_ar_galima_smag.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/galima/icon_attachment_ar_galima_smag.vmt")


local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Primary.ClipSize = 10
    weapon.Primary.RPM = 285
    weapon.Bullet.Damage[1] = weapon.Bullet.Damage[1] * 1.55
    weapon.Bullet.Damage[2] = weapon.Bullet.Damage[2] * 1.55
    weapon.Animations.Ads_In.Fps = weapon.Animations.Ads_In.Fps * 1.1
    weapon.Animations.Ads_Out.Fps = weapon.Animations.Ads_Out.Fps * 1.1
    
    weapon.Firemodes[1] = {
        Name = "Semi Auto",
        OnSet = function(weapon)
            weapon.Primary.Automatic = false
            return "Firemode_Semi"
        end
    }

    weapon.Animations.Reload = weapon.Animations.reload_smag
    weapon.Animations.Reload_Empty = weapon.Animations.reload_empty_smag
    weapon.Animations.Reload.Fps = weapon.Animations.Reload.Fps * 1.15
    weapon.Animations.Reload_Fast.Fps = weapon.Animations.Reload_Fast.Fps * 1.15
    weapon.Animations.Reload_Empty.Fps = weapon.Animations.Reload_Empty.Fps * 1.15
    weapon.Animations.Reload_Empty_Fast.Fps = weapon.Animations.Reload_Empty_Fast.Fps * 1.15
end


function ATTACHMENT:PostProcess(weapon)
    BaseClass.PostProcess(self, weapon)
    weapon.Firemodes[2] = nil
end
