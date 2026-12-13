-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/cl_util.lua









local P = MRP_Phone
local N = P.NET
local L = P.Limits

P.Prefs = P.Prefs or table.Copy(P.Defaults)
P.VIP = P.VIP or false
P.PrefsSerial = P.PrefsSerial or 0

 
 
 

function P.AccentOf(id) return MRP.AccentById[id] or MRP.Accent[1] end
function P.Accent() return P.AccentOf(P.Prefs.accent) end

local function find(list, id)
	for _, e in ipairs(list) do
		if e.id == id then return e end
	end
	return list[1]
end

function P.WallOf(id) return find(MRP.Phone.Walls, id) end
function P.Wall() return P.WallOf(P.Prefs.wall) end
function P.Frame() return find(MRP.Phone.Frames, P.Prefs.frame) end
function P.ShapeRadius() return find(MRP.Phone.Shapes, P.Prefs.shape).r end
function P.Grid() return P.GridById[P.Prefs.grid] or P.Grids[1] end

 
function P.Locked(kind, id)
	if P.VIP then return false end
	local set = P.Premium[kind]
	if set == true then return true end
	return istable(set) and set[id] == true
end





local ROLES = {
	s = { head = "Title", title = "SmallStrong", body = "Small",     sub = "Label",   caption = "Micro",   big = "H3", num = "Money" },
	m = { head = "H3",    title = "BodyStrong",  body = "Body",      sub = "Small",   caption = "Caption", big = "H2", num = "MoneyMedium" },
	l = { head = "H2",    title = "BodyLarge",   body = "BodyLarge", sub = "Body",    caption = "Small",   big = "H1", num = "MoneyMedium" },
}

function P.F(role)
	local set = ROLES[P.Prefs.text] or ROLES.m
	return MRP.Font[set[role] or role] or MRP.Font.Body
end

 
function P.S(n) return MRP.S(n * (P.Prefs.size or 1)) end

 
 
 
 
 
 
 

function P.Spring(state, target, cfg)
	cfg = cfg or MRP.Phone.Spring

	local dt = math.min(FrameTime(), 0.05)
	local steps = math.max(1, math.ceil(dt / (1 / 240)))
	local h = dt / steps

	for _ = 1, steps do
		local f = -cfg.stiffness * (state.x - target) - cfg.damping * state.v
		state.v = state.v + f * h
		state.x = state.x + state.v * h
	end

	if math.abs(state.x - target) < 0.0004 and math.abs(state.v) < 0.002 then
		state.x, state.v = target, 0
	end

	return state.x
end

function P.SpringAt(x) return { x = x, v = 0 } end

 
 
 

local pending = {}
local nextRid = 0






local queue = {}
local lastSend = 0
local SPACING = 0.16

local function sendOne(q)
	lastSend = RealTime()

	nextRid = nextRid % 65535 + 1
	pending[nextRid] = { cb = q.cb, at = RealTime() }

	net.Start(N.Req)
		net.WriteUInt(nextRid, 16)
		MRP.Net.WriteString(q.app, L.Id)
		MRP.Net.WriteString(q.action, L.Id)

		if q.data then
			net.WriteUInt(#q.data, 16)
			net.WriteData(q.data, #q.data)
		else
			net.WriteUInt(0, 16)
		end
	net.SendToServer()
end

hook.Add("Think", "mrp_phone.Queue", function()
	if #queue > 0 and RealTime() - lastSend >= SPACING then
		sendOne(table.remove(queue, 1))
	end
end)

 
 
 
function P.Request(app, action, args, cb)
	local data

	if args and next(args) then
		local json = util.TableToJSON(args)
		data = json and util.Compress(json)

		if not data or #data > L.Args then
			if cb then cb(false, "Demande trop longue.", {}) end
			return
		end
	end

	 
	for _, q in ipairs(queue) do
		if q.app == app and q.action == action and q.data == data then
			local prev = q.cb
			q.cb = function(...) if prev then prev(...) end if cb then cb(...) end end
			return
		end
	end

	local q = { app = app, action = action, data = data, cb = cb }

	if #queue == 0 and RealTime() - lastSend >= SPACING then
		sendOne(q)
	else
		queue[#queue + 1] = q
	end
end

net.Receive(N.Res, function()
	local rid = net.ReadUInt(16)
	local ok = net.ReadBool()
	local msg = net.ReadString()
	local data = MRP.Net.ReadTable() or {}

	local p = pending[rid]
	if not p then return end
	pending[rid] = nil

	if p.cb then p.cb(ok, msg ~= "" and msg or nil, data) end
end)

 
timer.Create("mrp_phone.Timeout", 1, 0, function()
	local now = RealTime()

	for rid, p in pairs(pending) do
		if now - p.at > L.Timeout then
			pending[rid] = nil
			if p.cb then p.cb(false, "Pas de réseau.", {}) end
		end
	end
end)





P.Listeners = P.Listeners or {}

function P.Listen(app, owner, fn)
	P.Listeners[app] = P.Listeners[app] or {}
	P.Listeners[app][owner] = fn
end

net.Receive(N.Push, function()
	local app = net.ReadString()
	local data = MRP.Net.ReadTable() or {}

	for owner, fn in pairs(P.Listeners[app] or {}) do
		if (isstring(owner) or IsValid(owner)) then
			fn(data)
		else
			P.Listeners[app][owner] = nil
		end
	end

	hook.Run("MRP_Phone.Push", app, data)
end)

 
 
 

local function changed()
	P.PrefsSerial = P.PrefsSerial + 1
	hook.Run("MRP_Phone.PrefsChanged", P.Prefs)
end

net.Receive(N.Prefs, function()
	local prefs = MRP.Net.ReadTable() or {}
	P.VIP = net.ReadBool()

	 
	 
	if timer.Exists("mrp_phone.Save") then return end

	P.Prefs = P.CleanPrefs(prefs, LocalPlayer(), true)
	P.PrefsLoaded = true
	changed()
end)

local function send()
	local json = util.TableToJSON(P.Prefs)
	local data = json and util.Compress(json)
	if not data or #data > L.Prefs then return end

	net.Start(N.Save)
		net.WriteUInt(#data, 16)
		net.WriteData(data, #data)
	net.SendToServer()
end

 
 
 
function P.SetPref(key, value)
	P.Prefs[key] = value
	changed()

	timer.Create("mrp_phone.Save", 0.6, 1, send)
end

 
function P.SetLayout(pages, dock)
	P.Prefs.pages = pages
	P.Prefs.dock = dock
	changed()

	timer.Create("mrp_phone.Save", 0.6, 1, send)
end

 
function P.ResetLayout()
	P.SetLayout(nil, nil)
end

 
 
 

 
 
 
 
function P.Layout()
	local ply = LocalPlayer()
	local grid = P.Grid()
	local apps = P.AppsFor(ply)
	local open = {}
	for _, a in ipairs(apps) do open[a.id] = true end

	if not P.Prefs.pages and not P.Prefs.dock then
		return P.DefaultLayout(apps, grid)
	end

	local pages, dock = {}, {}

	for _, id in ipairs(P.Prefs.dock or {}) do
		if open[id] then dock[#dock + 1] = id end
	end

	for i, page in ipairs(P.Prefs.pages or {}) do
		pages[i] = {}

		for _, it in ipairs(page) do
			if it.t == "f" then
				 
				 
				local copy = table.Copy(it)
				copy.apps = {}
				for _, id in ipairs(it.apps or {}) do
					if open[id] then copy.apps[#copy.apps + 1] = id end
				end
				if #copy.apps > 0 then pages[i][#pages[i] + 1] = copy end
			elseif it.t == "w" or open[it.id] then
				pages[i][#pages[i] + 1] = table.Copy(it)
			end
		end
	end

	if #pages == 0 then pages[1] = {} end

	return P.PlaceMissing(pages, dock, apps, grid)
end

 
 
 

 
function P.PlayTone(tone)
	tone = tone or P.Tones[1]

	if tone.fallback and not file.Exists("sound/" .. tone.sound, "GAME") then
		return MRP.Play(tone.fallback, true)
	end

	MRP.Play(tone.sound, true)
end

 
function P.Sfx(key)
	local def = P.Sounds[key]
	if def then P.PlayTone(def) end
end

function P.Ring()
	if P.Prefs.silent then return end

	P.PlayTone(P.ToneById[P.Prefs.tone] or P.Tones[1])
end

 
 
 

local function ready()
	net.Start(N.Ready)
	net.SendToServer()
end

hook.Add("InitPostEntity", "mrp_phone.Ready", function()
	timer.Simple(1, ready)
end)

 
if IsValid(LocalPlayer()) then timer.Simple(0.5, ready) end

