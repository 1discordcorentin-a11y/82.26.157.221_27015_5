-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/mrp_jobs/_retraits.lua





































































local RETRAITS = {
     
    { "zmlab2_MethCook",       "zeros_methlab02, labo de meth (illégal joué en Citoyen)" },
    { "zgo2_amateur",          "zeros_growop2, culture, palier amateur" },
    { "zgo2_basic",            "zeros_growop2, culture, palier intermédiaire" },
    { "zgo2_pro",              "zeros_growop2, culture, palier professionnel" },
     
     
     
    { "cityworker",            "darkrp-city-worker, agent municipal (fermé le 07/12/2026)" },

     
     
     
     
     
}

 
 
local retardataires = {}

for _, retrait in ipairs(RETRAITS) do
    if not MRP.Jobs.Retirer(retrait[1], retrait[2], true) then
        retardataires[#retardataires + 1] = retrait
    end
end

 
if #retardataires > 0 then
    hook.Add("loadCustomDarkRPItems", "MRP.Jobs.RetraitsTardifs", function()
        for _, retrait in ipairs(retardataires) do
            MRP.Jobs.Retirer(retrait[1], retrait[2] .. " [déclaré tardivement]")
        end
    end)
end

