-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_pot/cl_init.lua





include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Initialize()
    zgo2.Pot.Initialize(self)
end

function ENT:Draw()
	zgo2.Pot.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Think()
    zgo2.Pot.Think(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

