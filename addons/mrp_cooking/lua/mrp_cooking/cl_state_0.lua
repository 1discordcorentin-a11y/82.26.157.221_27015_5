-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_state.lua











local C = MRP_Cooking

C.KState = C.KState or {}      

net.Receive(C.Net.State, function()
	local owner = net.ReadEntity()
	local open = net.ReadBool()

	local st = { open = open, tickets = {}, menu = {}, received = CurTime() }

	for _ = 1, net.ReadUInt(4) do
		st.tickets[#st.tickets + 1] = {
			id = net.ReadUInt(8),
			dish = net.ReadString(),
			kind = C.KindName[net.ReadUInt(2)] or "player",
			who = net.ReadString(),
			expires = net.ReadFloat(),
			customer = net.ReadEntity(),
		}
	end

	for _ = 1, net.ReadUInt(5) do
		local id = net.ReadString()
		st.menu[id] = { on = net.ReadBool(), price = net.ReadUInt(17) }
	end

	if not IsValid(owner) then return end

	if not open and #st.tickets == 0 and next(st.menu) == nil then
		C.KState[owner:EntIndex()] = nil
	else
		C.KState[owner:EntIndex()] = st
	end

	hook.Run("MRP_Cooking.StateChanged", owner, st)
end)

 
function C.StateOf(entOrOwner)
	local owner = IsValid(entOrOwner) and (entOrOwner:IsPlayer() and entOrOwner or C.OwnerOf(entOrOwner))
	if not owner then return nil end

	local st = C.KState[owner:EntIndex()]

	 
	 
	if not st and (C.lastWant or 0) < CurTime() - 10 then
		C.lastWant = CurTime()
		net.Start(C.Net.Want)
		net.SendToServer()
	end

	return st
end

 
 
 

function C.Send(ent, action, arg)
	net.Start(C.Net.Act)
		net.WriteEntity(ent)
		net.WriteUInt(C.ActionID[action], 5)
		net.WriteUInt(math.Clamp(arg or 0, 0, 255), 8)
	net.SendToServer()
end

function C.SendManage(op, arg, value)
	local index
	for i, name in ipairs(C.ManageOps) do
		if name == op then index = i break end
	end
	if not index then return end

	net.Start(C.Net.Manage)
		net.WriteUInt(index, 3)
		net.WriteUInt(math.Clamp(arg or 0, 0, 255), 8)
		net.WriteUInt(math.Clamp(math.floor(value or 0), 0, 131071), 17)
	net.SendToServer()
end

function C.DishIndex(id)
	for i, d in ipairs(C.Dishes()) do
		if d.id == id then return i end
	end
end

