-- oink.industries
-- lua source: mw2tfa/atts/melee/tacknife/vm_jup_jp23_me_knife_6001.lua
 
 
ATTACHMENT.Base = "tac_knife_v0"
ATTACHMENT.Name = "Spooky Candy"
ATTACHMENT.Model = Model("models/zeron/vm_jup_jp23_me_knife_6001.mdl")
ATTACHMENT.Icon = Material("zeron/weapons/tacknife/icons/hud_icon_weapon_jup_jp23_me_knife_mp.vmt")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
	weapon.PrintName = "Spooky Candy"
end

