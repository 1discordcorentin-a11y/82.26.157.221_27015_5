-- oink.industries
-- lua source: addons/skeypad_1.3.36/lua/s_keypad/integration/sh_wdphone.lua
hook.Add("PostGamemodeLoaded", "sK:WDPhoneIntegration", function()
    if wdEntInfo then
        if CLIENT then
            wdEntInfo["s_keypad"] = {slib.getLang("skeypad", sKeypad.config.Language, "tool_name"), Vector(0, 0, 5)}
        else
            wdEntInfo["s_keypad"] = function( ent, ply )
                ent:Process(true)
            
                local vPoint = ent:GetPos()
                local effectdata = EffectData()
                effectdata:SetStart(vPoint)
                effectdata:SetOrigin(vPoint)
                effectdata:SetScale(1)
                util.Effect("cball_explode", effectdata)
            
                ent:EmitSound("buttons/button19.wav", 100, 100)
            end
        end
    
        wdEntList[#wdEntList + 1] = "s_keypad"
    end
end)
