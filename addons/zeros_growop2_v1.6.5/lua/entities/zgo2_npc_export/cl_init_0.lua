-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_npc_export/cl_init.lua





include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Initialize()
	zgo2.NPC.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Draw()
	self:DrawModel()
	zgo2.NPC.Draw(self)
end

