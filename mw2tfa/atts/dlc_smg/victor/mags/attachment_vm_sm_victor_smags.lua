-- oink.industries
-- lua source: mw2tfa/atts/dlc_smg/victor/mags/attachment_vm_sm_victor_smags.lua
 
 
ATTACHMENT.Base = "att_magazine"
ATTACHMENT.Name = "9mm Hollow Point 12-R Mags"
ATTACHMENT.Model = Model("models/viper/mw/attachments/victor/attachment_vm_sm_victor_smags.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/victor/icon_attachment_sm_victor_smags.vmt")

ATTACHMENT.BulletList = {
    [0] = {"j_bullet1"},
    [1] = {"j_bullet2"},
    [2] = {"j_bullet3"},
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Firemodes[1] = {
        Name = "2rnd Burst",
        OnSet = function(weapon)
            weapon.Primary.Automatic = false
            weapon.Primary.BurstRounds = 2
            weapon.Primary.BurstDelay = 0.075
            weapon.Primary.RPM = 1000
            return "Firemode_Auto"
        end
    }
    
    weapon.Primary.ClipSize = 12
    weapon.Bullet.Damage[1] = weapon.Bullet.Damage[1] * 1.4
    weapon.Bullet.Damage[2] = weapon.Bullet.Damage[2] * 1.4
    weapon.Animations.Ads_In.Fps = weapon.Animations.Ads_In.Fps * 1.1
    weapon.Animations.Ads_Out.Fps = weapon.Animations.Ads_Out.Fps * 1.1


    weapon.Animations.Reload = weapon.Animations.Reload_Smag
    weapon.Animations.Reload_Empty = weapon.Animations.Reload_Empty_Smag
    weapon.Animations.Reload.Fps = weapon.Animations.Reload.Fps * 1.1
    weapon.Animations.Reload_Empty.Fps = weapon.Animations.Reload_Empty.Fps * 1.1
end
