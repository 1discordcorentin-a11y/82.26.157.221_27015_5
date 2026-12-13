-- oink.industries
-- lua source: mw2tfa/atts/mw_base/warheads/att_warhead_mas.lua
 
 
ATTACHMENT.Base = "att_ammo"
ATTACHMENT.Name = "Mobile Air-Strike"
ATTACHMENT.Category = "WARHEADS"
ATTACHMENT.Icon = Material("vgui/perkicons/warhead_icon")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)

    weapon.Projectile.Class = "mg_javelin_airstrike_warhead"
end

