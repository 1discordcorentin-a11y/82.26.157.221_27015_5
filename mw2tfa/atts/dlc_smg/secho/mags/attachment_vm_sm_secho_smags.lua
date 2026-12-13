-- oink.industries
-- lua source: mw2tfa/atts/dlc_smg/secho/mags/attachment_vm_sm_secho_smags.lua
 
 
ATTACHMENT.Base = "att_magazine"
ATTACHMENT.Name = "9mm Hollow Point 12-R Mags"
ATTACHMENT.Model = Model("models/viper/mw/attachments/secho/attachment_vm_sm_secho_smags.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/secho/icon_attachment_sm_secho_smags.vmt")

 
ATTACHMENT.BulletList = {
    [0] = {"j_bullet1"},
    [1] = {"j_bullet2"},
    [2] = {"j_bullet3"},
    [3] = {"j_bullet4"},
    [4] = {"j_bullet5"},
    [5] = {"j_bullet6"},
    [6] = {"j_bullet7"},
    [7] = {"j_bullet8"},
    [8] = {"j_bullet9"},
    [9] = {"j_bullet10"},
    [10] = {"j_bullet11"},
    [11] = {"j_bullet12"}
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Firemodes[1] = {
        Name = "3rnd Burst",
        OnSet = function(weapon)
            weapon.Primary.Automatic = false
            weapon.Primary.BurstRounds = 3
            weapon.Primary.BurstDelay = 0.15
            weapon.Primary.RPM = 1400
            return "Firemode_Auto"
        end
    }

    weapon.Primary.ClipSize = 12
    weapon.Bullet.Damage[1] = weapon.Bullet.Damage[1] * 1.3
    weapon.Bullet.Damage[2] = weapon.Bullet.Damage[2] * 1.3
    weapon.Animations.Ads_In.Fps = weapon.Animations.Ads_In.Fps * 1.1
    weapon.Animations.Ads_Out.Fps = weapon.Animations.Ads_Out.Fps * 1.1

    weapon.Animations.Reload = weapon.Animations.Reload_Smag
    weapon.Animations.Reload_Empty = weapon.Animations.Reload_Empty_Smag
    weapon.Animations.Inspect = weapon.Animations.Inspect_Smag
end

