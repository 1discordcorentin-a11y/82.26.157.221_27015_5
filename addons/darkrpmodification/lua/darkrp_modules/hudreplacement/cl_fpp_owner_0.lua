-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/hudreplacement/cl_fpp_owner.lua







local getPrivateSetting = FPP and FPP.getPrivateSetting
if not getPrivateSetting then return end

function FPP.getPrivateSetting(setting)
    if setting == "HideOwner" then return true end
    return getPrivateSetting(setting)
end

