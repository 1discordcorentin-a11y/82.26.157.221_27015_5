-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/zmlab2/minigame/cl_minigame.lua





if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.MiniGame = zmlab2.MiniGame or {}




net.Receive("zmlab2.MiniGame.GameID", function(len)
    zclib.Debug_Net("zmlab2.MiniGame.GameID",len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	local MiniGame_Ent = net.ReadEntity()
	local GameID = net.ReadString()
	if MiniGame_Ent and IsValid(MiniGame_Ent) and MiniGame_Ent:IsValid() and GameID then
		MiniGame_Ent.GameID = GameID
	end
end)




net.Receive("zmlab2_MiniGame", function(len)
    zclib.Debug_Net("zmlab2_MiniGame",len)

	local GameID = net.ReadString()
    local MiniGame_Ent = net.ReadEntity()

	zmlab2.MiniGame.List[GameID]:OnStart(MiniGame_Ent,ply)
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	zmlab2.MiniGame.List[GameID]:Interface(MiniGame_Ent,ply)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                        




function zmlab2.MiniGame.Finish(GameID,Machine,Result)

	zmlab2.MiniGame.List[ GameID ]:OnFinish(Machine, LocalPlayer(), Result)

	net.Start("zmlab2_MiniGame")
	net.WriteString(GameID)
	net.WriteEntity(Machine)
	net.WriteBool(Result)
	net.SendToServer()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

