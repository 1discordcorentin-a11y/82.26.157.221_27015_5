-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_pump/cl_init.lua





include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Initialize()
	zgo2.Pump.Initialize(self)
end

function ENT:Draw()
	self:DrawModel()
	zgo2.Pump.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Think()
	zgo2.Pump.OnThink(self)
end

