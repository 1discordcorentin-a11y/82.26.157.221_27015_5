-- oink.industries
-- lua source: mw2tfa/atts/melee/tacknife/att_vm_p33_me_tac_knife02_v0.lua
 
 
ATTACHMENT.Base = "tac_knife_v0"
ATTACHMENT.Name = "Scratch"
ATTACHMENT.Model = Model("models/zeron/att_vm_p33_me_tac_knife02_v0.mdl")
ATTACHMENT.Icon = Material("zeron/weapons/tacknife/icons/hud_icon_weapon_me_knife02.vmt")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
	weapon.PrintName = "Scratch"
end

