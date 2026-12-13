-- oink.industries
-- lua source: mw2tfa/atts/dmr/lee/perks/attachment_vm_sn_lee_perk_bolt.lua
 
 
ATTACHMENT.Base = "att_perk_bolt"
ATTACHMENT.Name = "Mad Minute"
ATTACHMENT.UIColor = Color(255, 84, 112)
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.rechamber_scope.Fps = weapon.Animations.rechamber_scope.Fps * 2.5
	weapon.Animations.Rechamber.Fps = weapon.Animations.Rechamber.Fps * 2.5
	weapon.Animations.Fire.Fps = weapon.Animations.Fire.Fps * 2.5
     
    weapon.Animations.reload_end_scope.Fps = weapon.Animations.reload_end_scope.Fps * 0.7
     
    weapon.Animations.reload_end_fast_scope.Fps = weapon.Animations.reload_end_fast_scope.Fps * 0.7
	weapon.Recoil.Shake = weapon.Recoil.Shake*2
	weapon.Cone.Ads = weapon.Cone.Ads*5
	weapon.Cone.Hip = weapon.Cone.Hip*2
	weapon.Recoil.Vertical[1] = weapon.Recoil.Vertical[1]*4 
    weapon.Recoil.Vertical[2] = weapon.Recoil.Vertical[2]*4 
    weapon.Recoil.Horizontal[1] = weapon.Recoil.Horizontal[1]*4 
    weapon.Recoil.Horizontal[2] = weapon.Recoil.Horizontal[2]*4
end

