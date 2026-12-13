-- oink.industries
-- lua source: mw2tfa/atts/mw_base/base/att_grip.lua
 
 
ATTACHMENT.Base = "att_base"
ATTACHMENT.Name = "Default"
ATTACHMENT.Category = "Grips"

function ATTACHMENT:ChangeRecoil(var, mul)
    return var < 0 && var / mul || var * mul
end
