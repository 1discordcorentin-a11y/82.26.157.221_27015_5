-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_state.lua















MRP_Gang.State = nil
MRP_Gang.Invite = nil

local listeners = {}

 
 
 
function MRP_Gang.OnChange(id, fn)
	listeners[id] = fn
end

function MRP_Gang.StopListening(id)
	listeners[id] = nil
end

local function fire()
	for id, fn in pairs(listeners) do
		if not fn then listeners[id] = nil end

		local ok, err = pcall(fn, MRP_Gang.State)

		if not ok then
			ErrorNoHalt(("[mrp_gang] abonne %s : %s\n"):format(tostring(id), tostring(err)))
			listeners[id] = nil
		end
	end
end

 
MRP_Gang.Notify = fire

 
 
 

net.Receive("mrp_gang.State", function()
	if not net.ReadBool() then
		MRP_Gang.State = nil

		return fire()
	end

	local state = MRP.Net.ReadTable(65000)

	if not istable(state) then return end

	 
	 
	local order = {}

	for _, rank in ipairs(state.ranks or {}) do order[rank.id] = rank.order end

	table.sort(state.members or {}, function(a, b)
		local oa, ob = order[a.rank] or 999, order[b.rank] or 999

		if oa ~= ob then return oa < ob end
		if a.online ~= b.online then return a.online end

		return string.lower(a.nick or "") < string.lower(b.nick or "")
	end)

	MRP_Gang.State = state

	fire()
end)

net.Receive("mrp_gang.Invite", function()
	local invite = {
		id = net.ReadUInt(32),
		name = MRP.Net.ReadString(MRP_Gang.Limits.NameMax),
		tag = MRP.Net.ReadString(MRP_Gang.Limits.TagMax),
		color = net.ReadUInt(8),
		from = MRP.Net.ReadString(64),
		ttl = net.ReadUInt(16),
	}

	MRP_Gang.Invite = invite

	MRP.Confirm(("Invitation de « %s »"):format(invite.name),
		("%s vous propose de rejoindre « %s » [%s].\n\nVous n'appartiendrez qu'à celle-ci : " ..
			"on ne fait pas partie de deux organisations à la fois.")
			:format(invite.from, invite.name, invite.tag),
		function()
			MRP_Gang.Send("invite_answer", { gang = invite.id, accept = true })
			MRP_Gang.Invite = nil
		end, {
			confirmLabel = "Rejoindre",
			cancelLabel = "Décliner",
			onCancel = function()
				MRP_Gang.Send("invite_answer", { gang = invite.id, accept = false })
				MRP_Gang.Invite = nil
			end,
		})
end)

 
 
 

 
function MRP_Gang.Send(action, data)
	net.Start("mrp_gang.Act")
		MRP.Net.WriteString(action, 24)
		MRP.Net.WriteTable(data or {})
	net.SendToServer()
end

 
 
 

 
function MRP_Gang.Directory()
	return MRP.Sync.Get("mrp_gang.directory") or {}
end

 
function MRP_Gang.Mine()
	return MRP_Gang.State
end

 
function MRP_Gang.Me()
	local state = MRP_Gang.State

	if not state then return nil end

	local sid = MRP_Gang.KeyOf(LocalPlayer())

	for _, member in ipairs(state.members or {}) do
		if member.steamid == sid then return member end
	end

	return nil
end

 
function MRP_Gang.Rank(rankId)
	local state = MRP_Gang.State

	if not state then return nil end

	for _, rank in ipairs(state.ranks or {}) do
		if rank.id == rankId then return rank end
	end

	return nil
end

 
function MRP_Gang.MyRank()
	local me = MRP_Gang.Me()

	return me and MRP_Gang.Rank(me.rank) or nil
end

 
 
 
 
function MRP_Gang.Can(permKey)
	local rank = MRP_Gang.MyRank()

	if not rank then return false end
	if rank.order == 0 then return true end

	return MRP_Gang.HasPerm(rank.perms, permKey)
end

 
function MRP_Gang.IsLeader()
	local rank = MRP_Gang.MyRank()

	return rank ~= nil and rank.order == 0
end

 
function MRP_Gang.Asleep()
	local state = MRP_Gang.State

	return state ~= nil and state.me ~= nil and state.me.asleep == true
end

 
function MRP_Gang.OrderOf(member)
	local rank = member and MRP_Gang.Rank(member.rank)

	return rank and rank.order or 9999
end

 
function MRP_Gang.Outranks(member)
	local mine = MRP_Gang.MyRank()

	if not mine or not member then return false end

	return mine.order < MRP_Gang.OrderOf(member)
end

 
 
 

 
 
 
 
 
 
 
 
function MRP_Gang.TagOf(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end

	local state = MRP_Gang.State

	if state then
		local sid = MRP_Gang.KeyOf(ply)

		for _, member in ipairs(state.members or {}) do
			if member.steamid == sid then
				 
				 
				 
				if member.asleep then return nil end

				return state.tag, MRP_Gang.Color(state.color), state.name, true
			end
		end
	end

	local tag = ply:GetNWString("mrp_gang_tag", "")

	if tag == "" then return nil end

	return tag, MRP_Gang.Color(ply:GetNWInt("mrp_gang_color", 1)), nil, false
end

 
function MRP_Gang.IsMate(ply)
	if not IsValid(ply) or not MRP_Gang.State then return false end

	local sid = MRP_Gang.KeyOf(ply)

	for _, member in ipairs(MRP_Gang.State.members or {}) do
		if member.steamid == sid then return not member.asleep end
	end

	return false
end

 
 
 

MRP.Sync.OnChange("mrp_gang.directory", "mrp_gang.state", function()
	fire()
end)

 
 
hook.Add("InitPostEntity", "mrp_gang.Ask", function()
	timer.Simple(2, function() MRP_Gang.Send("refresh", {}) end)
end)

