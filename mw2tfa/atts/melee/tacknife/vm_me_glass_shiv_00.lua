-- oink.industries
-- lua source: mw2tfa/atts/melee/tacknife/vm_me_glass_shiv_00.lua
 
 
ATTACHMENT.Base = "tac_knife_v0"
ATTACHMENT.Name = "Shard of The Great Bentley"
ATTACHMENT.Model = Model("models/zeron/vm_me_glass_shiv_00.mdl")
ATTACHMENT.Icon = Material("zeron/weapons/tacknife/icons/hud_icon_weapon_jup_me_glassshiv_mp.vmt")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
	weapon.PrintName = "Shard of The Great Bentley"
end

