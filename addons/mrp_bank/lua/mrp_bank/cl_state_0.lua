-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_state.lua









local NET = MRP_Bank.NET

MRP_Bank.State = MRP_Bank.State or nil        
MRP_Bank.HistoryPage = MRP_Bank.HistoryPage or nil
MRP_Bank.MyBalance = MRP_Bank.MyBalance or nil
MRP_Bank.KeyLights = MRP_Bank.KeyLights or {}    
MRP_Bank.Alerts = MRP_Bank.Alerts or {}           

 
function MRP_Bank.Send(tbl)
	net.Start(NET.Action)
		MRP.Net.WriteTable(tbl)
	net.SendToServer()
end

net.Receive(NET.State, function()
	local state = MRP.Net.ReadTable(65000)
	if not istable(state) then return end

	if state.stage == "closed" then
		MRP_Bank.State = nil

		if MRP_Bank.Interact then MRP_Bank.Interact.Stop() end
		if state.why and state.why ~= "" then MRP.Notify(state.why, "info") end

		return
	end

	local previous = MRP_Bank.State
	MRP_Bank.State = state

	local atm = Entity(state.atm or 0)

	if MRP_Bank.Interact and IsValid(atm) and not MRP_Bank.Interact.Active() then
		MRP_Bank.Interact.Start(atm)
	end

	if MRP_Bank.UI then MRP_Bank.UI.OnState(state, previous) end
end)

net.Receive(NET.Result, function()
	local res = MRP.Net.ReadTable(4096)
	if not istable(res) then return end

	 
	if isstring(res.op) and res.op:sub(1, 5) == "term_" then
		if res.msg ~= "" then MRP.Notify(res.msg, res.ok and "success" or "danger") end
		if MRP_Bank.TerminalResult then MRP_Bank.TerminalResult(res) end
		return
	end

	if MRP_Bank.UI then MRP_Bank.UI.OnResult(res) end
end)

net.Receive(NET.History, function()
	local page = MRP.Net.ReadTable(65000)
	if not istable(page) then return end

	MRP_Bank.HistoryPage = page
end)

net.Receive(NET.Balance, function()
	if net.ReadBool() then
		MRP_Bank.MyBalance = net.ReadDouble()
	else
		MRP_Bank.MyBalance = nil
	end
end)

net.Receive(NET.Key, function()
	local atm = net.ReadEntity()
	local key = net.ReadUInt(4)

	if not IsValid(atm) then return end

	 
	if MRP.Streamer and MRP.Streamer() then key = 15 end

	MRP_Bank.KeyLights[atm] = MRP_Bank.KeyLights[atm] or {}
	MRP_Bank.KeyLights[atm][key] = CurTime()

	atm:EmitSound("buttons/button16.wav", 55, (MRP.Streamer and MRP.Streamer()) and 120 or 110 + key * 3, 0.5)
end)

net.Receive(NET.Alert, function()
	local pos = net.ReadVector()
	local untilT = net.ReadFloat()

	table.insert(MRP_Bank.Alerts, { pos = pos, untilT = untilT })

	surface.PlaySound("ambient/alarms/klaxon1.wav")
end)

