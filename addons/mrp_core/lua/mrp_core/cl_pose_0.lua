-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_pose.lua






















local P = MRP.Pose

P.C = P.C or {}
P.UI = P.UI or {}

local C = P.C
local UIT = MRP.PoseUI

C.open = C.open or false
C.mode = C.mode or "aim"
C.catalog = C.catalog or {}
C.byId = C.byId or {}
C.tabs = C.tabs or {}
C.near = C.near or {}
C.lists = C.lists or {}
C.pending = C.pending or {}
C.seq = C.seq or 0
C.turn = C.turn or 0

local HOOK = "MRP.Pose"

 
 
 

 
 
 






local SPACING = 0.07

C.outbox = C.outbox or {}

local lastSent = 0

local function flush()
	 
	 
	while C.outbox[1] do
		local dt = RealTime() - lastSent

		if dt >= 0 and dt < (P.RequestSpacing or SPACING) then break end

		local data = table.remove(C.outbox, 1)

		lastSent = RealTime()

		 
		if C.pending[data.seq] then C.pending[data.seq].at = RealTime() end

		net.Start(P.NET)
			MRP.Net.WriteTable(data)
		net.SendToServer()
	end
end

P.FlushRequests = flush

function P.Request(op, data, cb)
	data = data or {}
	data.op = op

	C.seq = C.seq % 65535 + 1
	data.seq = C.seq

	if cb then C.pending[C.seq] = { cb = cb, at = RealTime() } end

	 
	if op == "near" then
		for _, q in ipairs(C.outbox) do
			if q.op == "near" then return end
		end
	end

	C.outbox[#C.outbox + 1] = data
	flush()
end

 
function P.AskRow(kindId, ref)
	local s = C.sheet

	if s and s.kind == kindId and s.ref == ref then
		s.askedAt, s.asks = RealTime(), (s.asks or 0) + 1
	end

	P.Request("get", { kind = kindId, ref = ref })
end

 
local function readRow(row)
	if not istable(row) then return nil end

	row.pos = P.ReadVec(row.pos) or Vector()
	row.ang = P.ReadAng(row.ang) or Angle()

	return row
end

local function sortTabs()
	local tabs, byTab = {}, {}

	for _, kind in ipairs(C.catalog) do
		local t = byTab[kind.tab]

		if not t then
			t = { id = kind.tab, title = kind.tabTitle or kind.tab, icon = kind.tabIcon, kinds = {} }
			byTab[kind.tab] = t
			tabs[#tabs + 1] = t
		end

		t.kinds[#t.kinds + 1] = kind
	end

	table.sort(tabs, function(a, b) return MRP.Fold(a.title) < MRP.Fold(b.title) end)

	for _, t in ipairs(tabs) do
		table.sort(t.kinds, function(a, b)
			if (a.order or 100) ~= (b.order or 100) then return (a.order or 100) < (b.order or 100) end

			return MRP.Fold(a.label) < MRP.Fold(b.label)
		end)
	end

	C.tabs, C.tabById = tabs, byTab
end

 
local function patchList(list, kindId, ref, row)
	for i = #list, 1, -1 do
		if list[i].kind == kindId and list[i].ref == ref then table.remove(list, i) end
	end

	if row then list[#list + 1] = row end
end

local HANDLERS = {}

function HANDLERS.catalog(msg)
	C.catalog = istable(msg.kinds) and msg.kinds or {}
	C.byId = {}
	C.classKind = {}
	C.owners = istable(msg.owners) and msg.owners or {}

	for _, kind in ipairs(C.catalog) do
		C.byId[kind.id] = kind

		for _, class in ipairs(kind.classes or {}) do C.classKind[class] = kind end
	end

	sortTabs()

	 
	if not C.tab or not C.tabById[C.tab] then
		C.tab = C.tabs[1] and C.tabs[1].id or nil
	end

	if C.tab then P.Request("list", { tab = C.tab }) end

	P.UI.Refresh()
end

 
 
function HANDLERS.counts(msg)
	for kindId, n in pairs(istable(msg.counts) and msg.counts or {}) do
		if C.byId[kindId] and isnumber(n) then C.byId[kindId].count = n end
	end

	P.UI.Refresh()
end

function HANDLERS.near(msg)
	local rows = {}

	for _, r in ipairs(istable(msg.rows) and msg.rows or {}) do rows[#rows + 1] = readRow(r) end

	C.near = rows
end

function HANDLERS.list(msg)
	local rows = {}

	for _, r in ipairs(istable(msg.rows) and msg.rows or {}) do rows[#rows + 1] = readRow(r) end

	C.lists[msg.tab] = rows

	for kindId, n in pairs(istable(msg.counts) and msg.counts or {}) do
		if C.byId[kindId] then C.byId[kindId].count = n end
	end

	P.UI.Refresh()
end

function HANDLERS.row(msg)
	local s = C.sheet

	if s and s.kind == msg.kind and s.ref == msg.ref then
		if not msg.row then
			P.CloseSheet()
			return
		end

		s.row = readRow(msg.row)
		P.UI.UpdateSheet()
	end
end

function HANDLERS.picked(msg)
	if msg.kind and C.byId[msg.kind] then
		P.SelectTab(C.byId[msg.kind].tab)

		if msg.row then P.OpenSheet(msg.kind, msg.ref, readRow(msg.row)) end

		return
	end

	 
	if isstring(msg.tab) and MRP.OpenConfig then MRP.OpenConfig(msg.tab) end
end

function HANDLERS.delta(msg)
	local kind = C.byId[msg.kind]
	if not kind then return end

	if isnumber(msg.count) then kind.count = msg.count end

	if msg.ref then
		local row = msg.row and readRow(msg.row) or nil

		patchList(C.near, msg.kind, msg.ref, row and row.pos:DistToSqr(LocalPlayer():GetPos()) < P.NearRange ^ 2 and table.Copy(row) or nil)

		if C.lists[kind.tab] then patchList(C.lists[kind.tab], msg.kind, msg.ref, row) end

		local s = C.sheet

		if s and s.kind == msg.kind and s.ref == msg.ref then
			if row then
				P.AskRow(msg.kind, msg.ref)
			else
				P.CloseSheet()
			end
		end
	end

	P.UI.Refresh()
end

 
 
function HANDLERS.choices(msg)
	local kind = C.byId[msg.kind]
	if not kind or not istable(msg.fields) then return end

	for _, def in ipairs(kind.fields or {}) do
		local list = msg.fields[def.key]

		if istable(list) then def.choices = list end
	end

	if C.sheet and C.sheet.kind == msg.kind then P.UI.ShowSheet() end
end

function HANDLERS.ack(msg)
	local p = C.pending[msg.seq]
	if not p then return end

	C.pending[msg.seq] = nil

	p.cb(msg.ok == true, msg.reason, msg.ref)
end

net.Receive(P.NET, function()
	local msg = MRP.Net.ReadTable(64000)
	if not istable(msg) or not isstring(msg.op) then return end

	local h = HANDLERS[msg.op]

	if h then h(msg) end
end)

 
local function refused(reason)
	MRP.Notify(reason or "Geste refusé.", "warning")
	MRP.Play("Danger")
end

 
 
 

function P.SelectTab(tab)
	if not C.tabById or not C.tabById[tab] then
		C.tab = tab
		return
	end

	if C.tab ~= tab then
		C.tab = tab
		C.kind, C.tool, C.draft = nil, nil, nil
	end

	P.Request("list", { tab = tab })
	P.UI.Refresh()
end

 
function P.SelectKind(kindId)
	local kind = C.byId[kindId]
	if not kind then return end

	if kind.category == "delegated" then
		if isstring(kind.command) then
			P.Close()
			RunConsoleCommand(kind.command)
		end

		return
	end

	 
	 
	if kind.category == "tag" then
		C.kind, C.tool, C.grab, C.draft = kindId, "tag", nil, nil

		P.CloseSheet()
		P.UI.Refresh()
		P.SetMode("aim")

		return
	end

	C.kind = kindId
	C.tool = "place"
	C.grab = nil
	C.turn = 0

	 
	 
	C.draft = {
		fields = table.Copy(kind.defaults or {}),
		look = kind.look and kind.model and { model = string.lower(kind.model) } or nil,
	}

	C.sheet = { kind = kindId, draft = true }

	P.UI.Refresh()
	P.UI.ShowSheet()

	 
	P.SetMode("aim")
end

function P.StopTool()
	C.tool, C.kind, C.grab = nil, nil, nil

	if C.sheet and C.sheet.draft then P.CloseSheet() end

	P.UI.Refresh()
end







function P.OpenSheet(kindId, ref, row)
	local s = C.sheet
	local fresh = not (s and not s.draft and s.kind == kindId and s.ref == ref)

	C.sheet = { kind = kindId, ref = ref, row = row }

	if not row then P.AskRow(kindId, ref) end

	if fresh and C.open and C.mode ~= "cursor" and not C.grab then
		P.SetMode("cursor")
		C.sheetCursor = true
	end

	P.UI.ShowSheet()
end

function P.CloseSheet()
	C.sheet = nil
	P.UI.HideSheet()

	 
	if C.sheetCursor then
		C.sheetCursor = nil

		if C.open and C.mode == "cursor" then P.SetMode("aim") end
	end
end

 
 
 

local lastAction = 0

local function debounce()
	if RealTime() - lastAction < 0.25 then return false end

	lastAction = RealTime()

	return true
end

function P.Place()
	local kind = C.byId[C.kind or ""]
	if not kind or not debounce() then return end

	if C.fitErr or not C.fitPos then
		return refused(C.fitErr or "Visez un endroit.")
	end

	local draft = C.draft or {}

	P.Request("add", {
		kind = kind.id, pos = P.PackVec(C.fitPos), ang = P.PackAng(C.fitAng),
		fields = draft.fields, look = draft.look,
	}, function(ok, reason, ref)
		if not ok then return refused(reason) end

		MRP.Play("Success")

		





		if ref ~= nil and C.open and C.kind == kind.id and C.sheet and C.sheet.draft then
			C.sheet = { kind = kind.id, ref = tostring(ref), placed = true }
			P.AskRow(kind.id, tostring(ref))
			P.UI.ShowSheet()
		end
	end)
end

 
function P.EditDraft()
	if not (C.tool == "place" and C.kind and C.byId[C.kind]) then return end

	C.sheet = { kind = C.kind, draft = true }
	P.UI.ShowSheet()
end








function P.TagKindFor(ent)
	if not IsValid(ent) or ent:IsPlayer() or not C.tab then return nil end

	local class = ent:GetClass()

	for _, kind in ipairs(C.catalog or {}) do
		if kind.category == "tag" and kind.tab == C.tab then
			for _, c in ipairs(kind.classes or {}) do
				if c == class then return kind end
			end
		end
	end
end

 
 
function P.Tag(kind, ent)
	kind = kind or C.byId[C.kind or ""]
	if not kind or not debounce() then return end

	ent = ent or C.tagTarget

	if not IsValid(ent) then return refused("Visez une entité de la carte.") end

	P.Request("tag", { kind = kind.id, ent = ent:EntIndex() }, function(ok, reason)
		if not ok then return refused(reason) end

		MRP.Play("Success")
	end)
end

function P.Grab(hover)
	if not hover or not debounce() then return end

	local kind = C.byId[hover.kind]
	if not kind or not kind.caps.move then return refused("Ce type ne se déplace pas.") end

	local ent = IsValid(hover.ent) and hover.ent or nil

	C.grab = {
		kind = hover.kind, ref = hover.ref, ent = ent,
		model = ent and ent:GetModel() or kind.model,
	}
	C.turn = 0

	MRP.Play("Select")
end






function P.StartMove(kindId, ref, ent, model, fromSheet)
	local kind = C.byId[kindId]
	if not kind or not kind.caps.move then return refused("Ce type ne se déplace pas.") end

	ent = IsValid(ent) and ent or nil

	C.grab = { kind = kindId, ref = ref, ent = ent, reopen = fromSheet,
		model = model or (ent and ent:GetModel()) or kind.model }
	C.turn = 0

	if fromSheet then P.CloseSheet() end

	P.SetMode("aim")
	MRP.Play("Select")
end

function P.Drop()
	local g = C.grab
	if not g or not debounce() then return end

	if C.fitErr or not C.fitPos then
		return refused(C.fitErr or "Visez un endroit.")
	end

	P.Request("move", {
		kind = g.kind, ref = g.ref, pos = P.PackVec(C.fitPos), ang = P.PackAng(C.fitAng),
	}, function(ok, reason, newRef)
		if g.reopen then P.OpenSheet(g.kind, ok and newRef and tostring(newRef) or g.ref) end

		if not ok then return refused(reason) end

		MRP.Play("Success")
	end)

	C.grab = nil
end

function P.Remove(kindId, ref)
	local kind = C.byId[kindId]

	if kind and kind.caps and kind.caps.remove == false then return refused("Cet objet ne se retire pas ici.") end
	if not debounce() then return end

	P.Request("remove", { kind = kindId, ref = ref }, function(ok, reason)
		if not ok then return refused(reason) end

		MRP.Notify("Retiré. Ctrl+Z pour annuler.", "info", 3)
	end)
end

function P.Undo()
	if not debounce() then return end

	P.Request("undo", {}, function(ok, reason)
		if not ok then return refused(reason) end

		MRP.Notify("Dernier geste annulé.", "info", 3)
	end)
end

function P.GoTo(kindId, ref)
	P.Request("goto", { kind = kindId, ref = ref }, function(ok, reason)
		if not ok then refused(reason) end
	end)
end

 
 
 

 
 
 
 
function P.SetMode(mode, auto)
	C.mode = mode
	C.autoCursor = auto or nil
	 
	C.cursorGone = false

	if auto then return end

	gui.EnableScreenClicker(mode == "cursor")

	P.UI.SetInteractive(mode == "cursor")
end

function P.IsOpen()
	return C.open == true
end

function P.ToggleMode()
	 
	C.sheetCursor = nil
	P.SetMode(C.mode == "cursor" and "aim" or "cursor")
	MRP.Play("Tab")
end

 
 
 

 
function P.VisibleRows()
	local out, seen = {}, {}

	local function add(list)
		for _, r in ipairs(list or {}) do
			local id = r.kind .. "\0" .. r.ref

			if not seen[id] then
				seen[id] = true
				out[#out + 1] = r
			end
		end
	end

	add(C.lists[C.tab or ""])
	add(C.near)

	return out
end

 
local function findHover(eye, dir, tr)
	local ent = tr.Entity

	if IsValid(ent) then
		local kindId = ent:GetNW2String("mrp_pose_kind", "")

		if kindId ~= "" and C.byId[kindId] then
			return { kind = kindId, ref = ent:GetNW2String("mrp_pose_ref", ""), ent = ent }
		end
	end

	







	local best, bestT
	local maxT = (tr.HitPos - eye):Length() + 16

	local function take(r, t)
		if not bestT or t < bestT then best, bestT = r, t end
	end

	for _, r in ipairs(P.VisibleRows()) do
		local t = (r.pos - eye):Dot(dir)

		if t > 0 and t < maxT then
			local radius = math.max(UIT.PointSize * 1.5, t * 0.025)

			if (eye + dir * t):DistToSqr(r.pos) < radius * radius then take(r, t) end
		end

		local zone = r.zone

		if zone and isnumber(zone.radius) and dir.z < -0.02 then
			 
			local tp = (r.pos.z - eye.z) / dir.z

			if tp > 0 and tp < maxT + 32 then
				local hit = eye + dir * tp
				local dx, dy = hit.x - r.pos.x, hit.y - r.pos.y

				if dx * dx + dy * dy <= zone.radius * zone.radius then take(r, tp) end
			end
		elseif zone and zone.mins and zone.maxs then
			local mins, maxs = P.ReadVec(zone.mins), P.ReadVec(zone.maxs)

			if mins and maxs then
				local hit = util.IntersectRayWithOBB(eye, dir * (maxT + 32), Vector(), Angle(), mins, maxs)

				if hit then take(r, (hit - eye):Length()) end
			end
		end
	end

	if best then return { kind = best.kind, ref = best.ref, row = best } end
end

local ghost, ghostModel

local function setGhost(model)
	if model == ghostModel and IsValid(ghost) then return ghost end

	if IsValid(ghost) then ghost:Remove() end

	ghost, ghostModel = nil, model

	if isstring(model) and model ~= "" and util.IsValidModel(model) then
		ghost = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)

		if IsValid(ghost) then ghost:SetNoDraw(true) end
	end

	return ghost
end

 
 
 
 
 
local function ghostSource()
	local kind, model

	if C.grab then
		kind, model = C.byId[C.grab.kind], C.grab.model
	elseif C.tool == "place" and C.kind then
		local draft = C.draft or {}

		kind = C.byId[C.kind]
		model = (draft.look and draft.look.model) or kind and kind.model
	else
		return
	end

	if kind and kind.rules and kind.rules.ghost == "point" then model = nil end

	return kind, model
end

local function updateAim()
	local ply = LocalPlayer()
	local eye = ply:EyePos()
	local dir = ply:GetAimVector()

	local kind, model = ghostSource()
	local range = kind and kind.rules and kind.rules.range or P.DefaultRange

	local filter = { ply }

	if IsValid(ghost) then filter[#filter + 1] = ghost end
	if C.grab and IsValid(C.grab.ent) then filter[#filter + 1] = C.grab.ent end

	local tr = util.TraceLine({ start = eye, endpos = eye + dir * math.max(range, 600), filter = filter })

	C.trace = tr
	C.hover = (not C.grab and not C.tool) and findHover(eye, dir, tr) or nil

	 
	local target = tr.Entity

	C.tagTarget = (C.tool == "tag" and IsValid(target) and not target:IsPlayer()) and target or nil

	if not kind then
		C.fitPos, C.fitAng, C.fitErr = nil, nil, nil
		setGhost(nil)
		return
	end

	local g = setGhost(model)
	local mins, maxs

	if IsValid(g) then mins, maxs = g:GetModelBounds() end

	 
	 
	 
	if mins and kind.category == "npc" then mins = Vector(mins.x, mins.y, 0) end

	local pos, ang = P.Fit(kind.rules, tr, eye, ply:EyeAngles().y, mins, maxs, C.turn)

	C.fitPos, C.fitAng, C.fitErr = pos, pos and ang or nil, not pos and ang or nil

	if pos and pos:DistToSqr(eye) > range * range then
		C.fitErr = "Trop loin : approchez-vous."
	end

	if IsValid(g) and pos then
		g:SetPos(pos)
		g:SetAngles(C.fitAng)

		local look = C.grab and nil or (C.draft and C.draft.look)

		if look and look.skin then g:SetSkin(look.skin) end

		for id, v in pairs(look and look.bg or {}) do g:SetBodygroup(tonumber(id) or 0, v) end
	end
end

 
 
 

 
 
 
 
function P.Identify(ent)
	if not IsValid(ent) or ent:IsPlayer() then return nil end

	local kindId = ent:GetNW2String("mrp_pose_kind", "")
	local kind = kindId ~= "" and C.byId[kindId] or nil

	if kind then
		return { ent = ent, kind = kind.id, ref = ent:GetNW2String("mrp_pose_ref", ""), tab = kind.tab,
			tabTitle = kind.tabTitle, label = kind.label }
	end

	local class = ent:GetClass()

	kind = C.classKind and C.classKind[class]

	 
	 
	 
	 
	 
	if kind and kind.category ~= "tag" then
		return { ent = ent, kind = kind.id, tab = kind.tab, tabTitle = kind.tabTitle, label = kind.label }
	end

	for _, o in ipairs(C.owners or {}) do
		if string.find(class, o.match) then
			return { ent = ent, tab = o.tab, tabTitle = o.title, label = class }
		end
	end
end

 
local function updatePill()
	if C.mode == "aim" then
		local tr = C.trace
		local info = C.hover and IsValid(C.hover.ent) and P.Identify(C.hover.ent)
			or (tr and P.Identify(tr.Entity))

		 
		 
		if C.tool or C.grab then info = nil end

		C.pill = info
	elseif C.pill and (not IsValid(C.pill.ent)
		or C.pill.ent:GetPos():DistToSqr(LocalPlayer():GetPos()) > 4000 * 4000) then
		C.pill = nil
	end

	P.UI.UpdatePill()
end

 
 
 

MRP.Keys.Register({
	id = "mrp_pose", group = "Staff", label = "Éditeur de pose",
	help = "Poser, déplacer et retirer PNJ et entités (staff)",
	convar = "mrp_pose_key", default = KEY_F7, order = 10,
	visible = function() return MRP.HasAccess(LocalPlayer(), P.Privilege) end,
})

local function ctrlDown()
	return input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
end

local function shiftDown()
	return input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
end

local function turnBy(delta)
	C.turn = math.NormalizeAngle(C.turn + delta * (shiftDown() and UIT.TurnFine or UIT.TurnStep))
end

 
 
hook.Add("PlayerButtonDown", HOOK .. ".Key", function(ply, button)
	if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if MRP.Keys.IsCapturing and MRP.Keys.IsCapturing() then return end
	 
	if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end

	local key = MRP.Keys.Get("mrp_pose")

	if key > 0 and button == key then
		if not MRP.HasAccess(LocalPlayer(), P.Privilege) then return end

		P.Toggle()
		return
	end

	if not C.open or C.mode ~= "aim" then return end

	if button == KEY_DELETE and C.hover then
		P.Remove(C.hover.kind, C.hover.ref)
	end
end)

local BINDS = {}

BINDS["+attack"] = function()
	if C.grab then return P.Drop() end
	if C.tool == "place" then return P.Place() end
	if C.tool == "tag" then return P.Tag() end
	if C.hover then return P.Grab(C.hover) end

	local ent = C.trace and C.trace.Entity
	local kind = P.TagKindFor(ent)

	if kind then return P.Tag(kind, ent) end
end

BINDS["+attack2"] = function()
	if C.grab then
		local g = C.grab

		C.grab = nil
		if g.reopen then P.OpenSheet(g.kind, g.ref) end
		MRP.Play("Close")
		return
	end

	if C.tool then return P.StopTool() end
end

BINDS["invnext"] = function() if C.grab or C.tool then turnBy(-1) end end
BINDS["invprev"] = function() if C.grab or C.tool then turnBy(1) end end

BINDS["+reload"] = function() C.turn = 0 end

BINDS["+use"] = function()
	if not C.hover then return false end

	P.OpenSheet(C.hover.kind, C.hover.ref)

	return true
end

BINDS["gmod_undo"] = function()
	if ctrlDown() then P.Undo() end
end

hook.Add("PlayerBindPress", HOOK .. ".SaveKey", function(_, bind, pressed, code)
	if not pressed then return end

	local key = MRP.Keys.Get("mrp_pose")

	 
	if key > 0 and code == key and MRP.HasAccess(LocalPlayer(), P.Privilege) then return true end
end)

local function onBind(_, bind, pressed)
	if not C.open then return end

	bind = string.lower(bind or "")

	local fn = BINDS[bind]

	if not fn then return end

	 
	if C.mode ~= "aim" then return end

	if not pressed then return true end

	local result = fn()

	if result == false then return end

	return true
end

 
 
 

local function colorFor(row)
	if C.hover and C.hover.kind == row.kind and C.hover.ref == row.ref then return MRP.Color.Warning end

	local kind = C.byId[row.kind]

	return (kind and kind.tab == C.tab) and MRP.Color.Accent or MRP.Color.Info
end

local function drawPoint(pos, col, alpha)
	render.SetColorMaterial()
	render.DrawSphere(pos, UIT.PointSize, 12, 12, Color(col.r, col.g, col.b, alpha))
	render.DrawLine(pos, pos + Vector(0, 0, 48), Color(col.r, col.g, col.b, 255), false)
end

local function drawWorld(depth, skybox)
	if skybox or not C.open then return end

	 
	cam.IgnoreZ(true)

	for _, r in ipairs(P.VisibleRows()) do
		local zone = r.zone

		if zone then
			local col = colorFor(r)
			local c = Color(col.r, col.g, col.b, 200)

			if isnumber(zone.radius) then
				local segs, prev = 48

				for i = 0, segs do
					local a = i / segs * math.pi * 2
					local p = r.pos + Vector(math.cos(a) * zone.radius, math.sin(a) * zone.radius, 4)

					if prev then render.DrawLine(prev, p, c, false) end

					prev = p
				end
			elseif zone.mins and zone.maxs then
				local mins, maxs = P.ReadVec(zone.mins), P.ReadVec(zone.maxs)

				if mins and maxs then render.DrawWireframeBox(Vector(), Angle(), mins, maxs, c, false) end
			end
		end
	end

	for _, r in ipairs(P.VisibleRows()) do
		if not r.ent or not IsValid(Entity(r.ent)) then
			local kind = C.byId[r.kind]

			if kind and (kind.category == "point" or kind.category == "zone" or not kind.model) then
				drawPoint(r.pos, colorFor(r), 70)
			end
		end
	end

	cam.IgnoreZ(false)

	 
	local kind = ghostSource()

	if not kind or not C.fitPos then return end

	local col = C.fitErr and MRP.Color.Danger or MRP.Color.Accent

	if IsValid(ghost) then
		render.SetBlend(UIT.GhostAlpha)
		render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)

		ghost:DrawModel()

		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
	else
		drawPoint(C.fitPos, col, 140)
	end
end

local function drawHalos()
	if not C.open then return end

	local groups = {}

	local n = 0

	for _, r in ipairs(P.VisibleRows()) do
		if n >= UIT.MarkMax then break end

		local ent = r.ent and Entity(r.ent)

		if IsValid(ent) and not (C.grab and C.grab.ent == ent) then
			local col = colorFor(r)

			groups[col] = groups[col] or {}
			table.insert(groups[col], ent)
			n = n + 1
		end
	end

	 
	if IsValid(C.tagTarget) then
		groups[MRP.Color.Warning] = groups[MRP.Color.Warning] or {}
		table.insert(groups[MRP.Color.Warning], C.tagTarget)
	end

	 
	if C.hover and IsValid(C.hover.ent) then
		groups[MRP.Color.Warning] = groups[MRP.Color.Warning] or {}
		table.insert(groups[MRP.Color.Warning], C.hover.ent)
	end

	for col, list in pairs(groups) do
		halo.Add(list, col, 2, 2, 1, true, true)
	end
end

 
local function label(text, x, y, col, font)
	font = font or MRP.Font.Caption

	local w, h = MRP.TextWidth(text, font) + MRP.S(MRP.Space.SM) * 2, MRP.S(26)

	 
	if MRP.Sticker and MRP.Sticker.Pill then
		MRP.Sticker.Pill(x - w / 2, y - h / 2, w, h, MRP.Color.OverlayBg)
		MRP.Draw.Text(text, font, math.Round(x), math.Round(y), col or MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	MRP.Draw.RoundedBox(x - w / 2, y - h / 2, w, h, MRP.S(MRP.Radius.SM), MRP.Color.OverlayBg)
	MRP.Draw.Text(text, font, x, y, col or MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawHUD()
	if not C.open then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local eye = LocalPlayer():EyePos()

	 
	for _, r in ipairs(P.VisibleRows()) do
		local d2 = r.pos:DistToSqr(eye)

		if d2 < UIT.MarkRange * UIT.MarkRange then
			local kind = C.byId[r.kind]
			local top = r.pos + Vector(0, 0, (kind and kind.category == "npc") and 82 or 30)
			local sp = top:ToScreen()

			if sp.visible then
				local text = kind and kind.label or r.kind

				if r.title and r.title ~= "" and r.title ~= text then text = text .. " - " .. r.title end

				label(text, sp.x, sp.y, colorFor(r))
			end
		end
	end

	 
	local cx, cy = ScrW() / 2, ScrH() / 2 + MRP.S(48)

	if C.mode ~= "aim" then return end

	if C.tool == "tag" then
		local kind = C.byId[C.kind or ""]

		if kind and kind.tagHint == false then return end

		label(IsValid(C.tagTarget) and ((kind and kind.label or "") .. "  -  " .. (kind and kind.tagHint or "clic : marquer / démarquer"))
			or "Visez une entité de la carte", cx, cy)
	elseif (C.tool == "place" or C.grab) and C.fitErr then
		label(C.fitErr, cx, cy, MRP.Color.Danger)
	elseif C.hover and not C.pill then
		local kind = C.byId[C.hover.kind]

		label((kind and kind.label or "?") .. "  -  clic : déplacer, E : fiche, Suppr : retirer", cx, cy)
	elseif not C.hover and not C.grab then
		local kind = P.TagKindFor(C.trace and C.trace.Entity)

		if kind and kind.tagHint ~= false then label(kind.label .. "  -  " .. (kind.tagHint or "clic : marquer / démarquer"), cx, cy) end
	end
end

 
local function drawHUDScreen()
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(drawHUD)
	else
		drawHUD()
	end
end

local function think()
	if not C.open then return end

	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then return P.Close() end

	 
	 
	 
	if gui.IsGameUIVisible() and not gui.IsConsoleVisible() then
		gui.HideGameUI()
		return P.Close()
	end

	





	local visible = vgui.CursorVisible()

	if C.mode == "aim" and visible then
		






		if C.cursorGone then
			P.SetMode("cursor", true)
		else
			gui.EnableScreenClicker(false)
			P.UI.SetInteractive(false, true)
		end
	elseif C.mode == "aim" then
		C.cursorGone = true
	elseif C.mode == "cursor" and not visible then
		if C.autoCursor then
			P.SetMode("aim")
		else
			 
			gui.EnableScreenClicker(true)
		end
	end

	





	local spare = input.LookupBinding("gm_showspare1")
	local code = spare and input.GetKeyCode(spare) or 0
	local down = code > 0 and input.IsKeyDown(code)

	if down and not C.spareDown and IsValid(vgui.GetKeyboardFocus()) then P.ToggleMode() end

	C.spareDown = down

	if C.mode == "aim" then updateAim() end

	updatePill()

	





	local now = RealTime()
	local pos = ply:GetPos()

	if not C.nearAt or now - C.nearAt > 10 or (C.nearPos and pos:DistToSqr(C.nearPos) > 260 * 260) then
		C.nearAt, C.nearPos = now, pos
		P.Request("near")
	end

	flush()

	 
	local s = C.sheet

	if s and not s.draft and not s.row and s.ref and s.askedAt and now - s.askedAt > 1.5 then
		if (s.asks or 0) < 4 then
			P.AskRow(s.kind, s.ref)
		elseif not s.failed then
			s.failed = true
			P.UI.ShowSheet()
		end
	end

	 
	for seq, p in pairs(C.pending) do
		if now - p.at > 5 then
			C.pending[seq] = nil
			p.cb(false, "Le serveur n'a pas répondu.")
		end
	end
end

local function createMove(cmd)
	if not C.open or C.mode ~= "aim" then return end

	cmd:RemoveKey(IN_ATTACK)
	cmd:RemoveKey(IN_ATTACK2)
	cmd:RemoveKey(IN_RELOAD)

	if C.hover then cmd:RemoveKey(IN_USE) end
end

 
 
 

local function addHooks()
	hook.Add("Think", HOOK, think)
	hook.Add("PlayerBindPress", HOOK, onBind)
	hook.Add("CreateMove", HOOK, createMove)
	hook.Add("PostDrawTranslucentRenderables", HOOK, drawWorld)
	hook.Add("PreDrawHalos", HOOK, drawHalos)
	hook.Add("HUDPaint", HOOK, drawHUDScreen)

	 
	hook.Add("ShowSpare1", HOOK, function()
		if not C.open then return end

		P.ToggleMode()

		return true
	end)
end

local function removeHooks()
	for _, name in ipairs({ "Think", "PlayerBindPress", "CreateMove", "PostDrawTranslucentRenderables",
		"PreDrawHalos", "HUDPaint", "ShowSpare1" }) do
		hook.Remove(name, HOOK)
	end
end

 
 
 
 
function P.Open(tab)
	if not MRP.HasAccess(LocalPlayer(), P.Privilege) then
		return MRP.Notify("L'éditeur de pose est réservé au staff.", "warning")
	end

	if C.open then
		if tab then P.SelectTab(tab) end
		return
	end

	 
	 
	if MRP.ConfigWindow and IsValid(MRP.ConfigWindow.frame) then MRP.ConfigWindow.frame:Remove() end

	C.open = true
	C.tool, C.kind, C.grab, C.draft, C.sheet, C.hover = nil, nil, nil, nil, nil, nil
	C.sheetCursor = nil
	C.turn = 0
	C.tab = tab or C.tab or MRP.Recall.Get("pose.tab")

	 
	 
	C.nearAt, C.nearPos = RealTime(), LocalPlayer():GetPos()

	addHooks()

	P.UI.Build()
	P.SetMode("aim")

	P.Request("hello")

	 
	if not tab then
		local ent = LocalPlayer():GetEyeTrace().Entity

		if IsValid(ent) and ent:GetNW2String("mrp_pose_kind", "") ~= "" then
			P.Request("pick", { ent = ent:EntIndex() })
		end
	end

	MRP.Play("Open")
end

function P.Close()
	if not C.open then return end

	C.open = false

	removeHooks()

	if C.mode == "cursor" then gui.EnableScreenClicker(false) end

	C.mode = "aim"

	setGhost(nil)

	if C.tab then MRP.Recall.Set("pose.tab", C.tab) end

	C.tool, C.kind, C.grab, C.draft, C.sheet, C.hover = nil, nil, nil, nil, nil, nil
	C.sheetCursor = nil

	 
	P.UI.ReleaseForeign()
	P.UI.Destroy()
	P.Request("bye")

	MRP.Play("Close")
end

function P.Toggle()
	if C.open then P.Close() else P.Open() end
end

concommand.Add("mrp_pose", function(_, _, args)
	P.Open(args and args[1])
end)

 
 
 
 
local function diag()
	local hovered = vgui.GetHoveredPanel()
	local chain = {}
	local p = hovered

	while IsValid(p) and #chain < 6 do
		chain[#chain + 1] = (p:GetName() or "?") .. "/" .. p:GetClassName()
		p = p:GetParent()
	end

	print(("[mrp_pose] ouvert=%s mode=%s curseur=%s auto=%s outil=%s type=%s"):format(
		tostring(C.open), tostring(C.mode), tostring(vgui.CursorVisible()), tostring(C.autoCursor),
		tostring(C.tool), tostring(C.kind)))
	print("[mrp_pose] survole : " .. (#chain > 0 and table.concat(chain, " < ") or "rien"))
	print("[mrp_pose] crochet F3 : " .. tostring(hook.GetTable().ShowSpare1 and hook.GetTable().ShowSpare1[HOOK] ~= nil))

	for _, line in ipairs(P.UI.Diag and P.UI.Diag() or {}) do print("[mrp_pose] " .. line) end

	 
	 
	for _, panel in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(panel) and panel:IsVisible() and panel:IsMouseInputEnabled() then
			print(("[mrp_pose] prend la souris : %s/%s %dx%d"):format(panel:GetName() or "?",
				panel:GetClassName(), panel:GetWide(), panel:GetTall()))
		end
	end
end

concommand.Add("mrp_pose_diag", function(_, _, args)
	local delay = math.Clamp(tonumber(args and args[1]) or 0, 0, 30)

	if delay <= 0 then return diag() end

	print(("[mrp_pose] releve dans %d s"):format(delay))
	timer.Simple(delay, diag)
end)

 
if C.open then
	removeHooks()
	addHooks()
end

