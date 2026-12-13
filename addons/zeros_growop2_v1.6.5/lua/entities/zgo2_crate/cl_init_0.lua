-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_crate/cl_init.lua





include("shared.lua")

function ENT:Draw()
	self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	 
end

function ENT:Initialize()
	zgo2.Crate.Initialize(self)
end

function ENT:OnRemove()
	zgo2.Crate.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Think()
    zgo2.Crate.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

