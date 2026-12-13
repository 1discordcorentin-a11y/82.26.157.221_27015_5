-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/mrp_commandes/sh_commandes.lua
















local RETIREES = { "cheque", "check" }

local function retirer()
    if not DarkRP or not DarkRP.removeChatCommand then return end

    for _, commande in ipairs(RETIREES) do
        DarkRP.removeChatCommand(commande)
    end
end

retirer()

 
 
hook.Add("DarkRPFinishedLoading", "MRP.Commandes.Retirer", function() retirer() end)

