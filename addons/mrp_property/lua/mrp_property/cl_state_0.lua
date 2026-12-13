-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/cl_state.lua







local P = MRP_Property
local NET = P.Net

P.Public = P.Public or {}     
P.ByBoard = P.ByBoard or {}   
P.ByDoor = P.ByDoor or {}     
P.Alerts = P.Alerts or {}     
P.ToolDraft = P.ToolDraft or { doors = {}, editing = 0, corners = {}, boxes = {} }

 
 
 

local function rebuild(data)
	local byId, byBoard, byDoor = {}, {}, {}

	for _, entry in ipairs(data and data.list or {}) do
		byId[entry.id] = entry

		if entry.b and entry.b > 0 then byBoard[entry.b] = entry end

		for _, idx in ipairs(entry.d or {}) do byDoor[idx] = entry end
	end

	P.Public, P.ByBoard, P.ByDoor = byId, byBoard, byDoor
end

MRP.Sync.OnChange(P.SyncName, "MRP_Property.State", rebuild)

rebuild(MRP.Sync.Get(P.SyncName))

 
function P.OfBoard(ent)
	if not IsValid(ent) then return nil end

	return P.Public[ent:GetPropertyId()] or P.ByBoard[ent:EntIndex()]
end

 
function P.OfDoor(ent)
	if not IsValid(ent) then return nil end

	local entry = P.ByDoor[ent:EntIndex()]

	if not entry and IsValid(ent:GetParent()) then entry = P.ByDoor[ent:GetParent():EntIndex()] end

	return entry
end

 
function P.GuardLeftOf(entry)
	if not entry or not entry.o or not entry.g then return 0 end

	return math.max(0, entry.g - CurTime())
end

 
function P.FormatCountdown(seconds)
	seconds = math.ceil(seconds)

	return ("%02d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

 
 
 

function P.Act(action, id, arg)
	net.Start(NET.Act)
		MRP.Net.WriteString(action, 16)
		net.WriteUInt(id or 0, 32)
		net.WriteUInt(math.max(0, math.floor(arg or 0)), 32)
	net.SendToServer()
end

function P.AdminSend(action, data)
	net.Start(NET.Admin)
		MRP.Net.WriteString(action, 16)
		MRP.Net.WriteTable(data or {})
	net.SendToServer()
end

 
 
 

net.Receive(NET.Detail, function()
	local open = net.ReadBool()
	local detail = MRP.Net.ReadTable()

	if not detail then return end

	if P.ShowDetail then P.ShowDetail(detail, open) end
end)

net.Receive(NET.Invite, function()
	local id = net.ReadUInt(32)
	local name = MRP.Net.ReadString(64)
	local from = MRP.Net.ReadString(64)
	local ttl = net.ReadUInt(16)

	MRP.Play("Brand", true)

	MRP.Confirm("Clés de " .. name,
		("%s vous propose les clés de %s. Vous pourrez ouvrir et verrouiller ses portes, " ..
		"sans pouvoir la revendre. L'invitation expire dans %d secondes."):format(from, name, ttl),
		function() P.Act("accept", id) end,
		{
			confirmLabel = "Accepter les clés",
			cancelLabel = "Refuser",
			onCancel = function() P.Act("decline", id) end,
		})
end)

net.Receive(NET.Alert, function()
	local pos = net.ReadVector()
	local untilT = net.ReadFloat()
	local name = MRP.Net.ReadString(64)

	table.insert(P.Alerts, { pos = pos, untilT = untilT, name = name })

	while #P.Alerts > 8 do table.remove(P.Alerts, 1) end
end)

net.Receive(NET.Draft, function()
	local draft = { editing = net.ReadUInt(32), doors = {} }

	for i = 1, net.ReadUInt(8) do draft.doors[i] = net.ReadUInt(16) end

	if net.ReadBool() then
		draft.pos = net.ReadVector()
		draft.ang = net.ReadAngle()
	end

	draft.zone = net.ReadBool()
	draft.corners, draft.boxes = {}, {}

	for i = 1, net.ReadUInt(2) do draft.corners[i] = net.ReadVector() end

	for i = 1, net.ReadUInt(5) do draft.boxes[i] = { mins = net.ReadVector(), maxs = net.ReadVector() } end

	 
	 
	local L = P.Limits
	local before = #((P.ToolDraft or {}).corners or {})

	if #draft.corners == 0 then
		P.ZoneHeight = L.ZoneHeight
	elseif #draft.corners == 2 and before < 2 then
		local dz = math.abs(draft.corners[1].z - draft.corners[2].z) + L.ZoneStep

		P.ZoneHeight = math.Clamp(math.max(L.ZoneHeight, math.ceil(dz / L.ZoneStep) * L.ZoneStep), L.ZoneHMin, L.ZoneHMax)
	end

	P.ToolDraft = draft

	if P.OnDraftChanged then P.OnDraftChanged(draft) end
end)

net.Receive(NET.Catalog, function()
	local data = MRP.Net.ReadTable()

	if not data then return end

	P.CatalogData = data

	if P.OnCatalog then P.OnCatalog(data) end
end)

