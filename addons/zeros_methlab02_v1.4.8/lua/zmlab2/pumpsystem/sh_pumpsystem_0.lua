-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/zmlab2/pumpsystem/sh_pumpsystem.lua





zmlab2 = zmlab2 or {}
zmlab2.PumpSystem = zmlab2.PumpSystem or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

 
function zmlab2.PumpSystem.GetTime(From,To)
    return 4
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

 
function zmlab2.PumpSystem.AllowConnection(From_ent,To_ent)
     
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

    if To_ent.AllowConnection then
        return To_ent:AllowConnection(From_ent)
    else
        return false
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

