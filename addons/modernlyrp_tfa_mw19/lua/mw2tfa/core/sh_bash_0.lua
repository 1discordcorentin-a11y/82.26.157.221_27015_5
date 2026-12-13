-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_bash.lua
 
 
 
 

 
hook.Add("TFA_CanBash", "MW2TFA_NoBash", function(wep)
	if wep.IsMW2TFAWeapon and not wep.IsMW2TFAMelee then return false end
end)

 
hook.Remove("TFA_CanBash", "MW2TFA_BashCooldown")
hook.Remove("TFA_PostBash", "MW2TFA_BashCooldown")

