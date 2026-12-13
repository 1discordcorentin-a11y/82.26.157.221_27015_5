-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_calls.lua















































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local Draw = MRP.Draw

 
local OP_CALL, OP_CANCEL, OP_TAKE, OP_CLOSE, OP_SYNC = 1, 2, 3, 4, 5

local M_PER_UNIT = 0.01905
local ARRIVE = 220           
local CALLER = "Un client"   






T.CallReasons = {
	{ label = "Panne",      icon = "tool",    help = "La voiture ne démarre plus, ou s'arrête." },
	{ label = "Crevaison",  icon = "gauge",   help = "Un ou plusieurs pneus à plat." },
	{ label = "Accident",   icon = "warning", help = "Voiture accidentée, à réparer sur place." },
	{ label = "Remorquage", icon = "key",     help = "La voiture doit partir au garage." },
	{ label = "Autre",      icon = "more",    help = "Le dépanneur verra sur place." },
}

T.Calls = T.Calls or {}
T.CallById = T.CallById or {}

local function reasonLabel(i)
	local r = T.CallReasons[i]

	return r and r.label or "Autre"
end

local function cut(text, max)
	text = tostring(text or "")

	if MRP.Cut then return MRP.Cut(text, max) end

	return string.sub(text, 1, max)
end

 
 
 

 
 
local lastMine

net.Receive("mrp_tuning.CallList", function()
	local n = net.ReadUInt(8)
	local list, byId = {}, {}
	local mine

	for _ = 1, n do
		local c = { caller = CALLER }

		c.id = net.ReadUInt(16)
		c.reasonId = net.ReadUInt(4)
		c.reason = reasonLabel(c.reasonId)
		c.pos = net.ReadVector()
		c.place = cut(net.ReadString(), 80)
		c.car = cut(net.ReadString(), 48)
		c.at = net.ReadUInt(32)
		c.born = net.ReadFloat()

		local st = net.ReadUInt(2)

		c.status = st == 0 and "open" or "taken"
		c.mine = st == 2
		c.taker = (st == 2 and "Vous") or (st == 1 and "Un collègue") or nil

		if c.mine then mine = c.id end

		list[#list + 1] = c
		byId[c.id] = c
	end

	 
	 
	local function rank(c) return c.mine and 0 or (c.status == "open" and 1 or 2) end

	table.sort(list, function(a, b)
		local ra, rb = rank(a), rank(b)

		if ra ~= rb then return ra < rb end

		return a.born > b.born
	end)

	T.Calls = list
	T.CallById = byId

	if mine and mine ~= lastMine then T.CallMarker = mine end
	if T.CallMarker and not byId[T.CallMarker] then T.CallMarker = nil end

	lastMine = mine

	hook.Run("MRP_Tuning.Calls", list)
end)

net.Receive("mrp_tuning.CallMine", function()
	if not net.ReadBool() then
		T.MyCall = nil
	else
		local c = {}

		c.id = net.ReadUInt(16)
		c.reasonId = net.ReadUInt(4)
		c.reason = reasonLabel(c.reasonId)
		c.taken = net.ReadBool()
		c.taker = cut(net.ReadString(), 48)
		c.born = net.ReadFloat()

		if c.taker == "" then c.taker = nil end

		T.MyCall = c
	end

	hook.Run("MRP_Tuning.MyCall", T.MyCall)
end)

 
 
 

local function send(op, write)
	net.Start("mrp_tuning.CallOp")
		net.WriteUInt(op, 3)

		if write then write() end
	net.SendToServer()
end

local function validId(id)
	id = math.floor(tonumber(id) or 0)

	return id >= 1 and id <= 65535 and id or nil
end

 
function T.CallMechanic(reason)
	reason = math.Clamp(math.floor(tonumber(reason) or #T.CallReasons), 1, #T.CallReasons)

	send(OP_CALL, function() net.WriteUInt(reason, 4) end)
end

 
function T.CallCancel()
	send(OP_CANCEL)
end

 
function T.CallTake(id)
	id = validId(id)
	if not id then return end

	send(OP_TAKE, function() net.WriteUInt(id, 16) end)
end

 
function T.CallClose(id)
	id = validId(id)
	if not id then return end

	send(OP_CLOSE, function() net.WriteUInt(id, 16) end)
end






function T.CallWaypoint(id)
	local c = id and T.CallById[id]

	if not c then
		T.CallMarker = nil
		return false
	end

	T.CallMarker = c.id

	MRP.Notify({
		title = "Dépannage",
		text = ("Repère posé : %s, à %d m."):format(c.place ~= "" and c.place or c.reason, T.CallDistance(c)),
		kind = "info", icon = "pin",
	})

	return true
end

 
function T.CallDistance(c)
	local me = LocalPlayer()
	if not IsValid(me) or not c or not isvector(c.pos) then return 0 end

	return math.floor(me:GetPos():Distance(c.pos) * M_PER_UNIT)
end

 
function T.CallAge(c)
	return math.max(0, CurTime() - ((c and c.born) or CurTime()))
end

 
function T.CallAgeText(c)
	local s = T.CallAge(c)

	if s < 60 then return "à l'instant" end

	return ("il y a %d min"):format(math.floor(s / 60))
end

 
local function sync() send(OP_SYNC) end

hook.Add("InitPostEntity", "mrp_tuning.Calls", function()
	timer.Simple(3, sync)
end)

if IsValid(LocalPlayer()) then timer.Simple(0, sync) end

 
 
 

local function isMechanic()
	local me = LocalPlayer()

	return IsValid(me) and T.IsTower and T.IsTower(me) or false
end

 
function T.OpenCallDialog()
	if isMechanic() then
		return MRP.Notify("Vous êtes dépanneur : les appels arrivent sur votre tablette.", "warning")
	end

	if T.MyCall then
		return MRP.Notify("Votre appel est déjà en cours.", "info")
	end

	local choices = {}

	for i, r in ipairs(T.CallReasons) do
		choices[#choices + 1] = { label = r.label, icon = r.icon, data = i }
	end

	MRP.Choose("Appeler un dépanneur", choices, function(_, _, reason)
		T.CallMechanic(reason)
	end, { subtitle = "Votre position part aux dépanneurs en service. Votre nom ne leur est pas donné." })
end

 
function T.ConfirmCallCancel()
	if not T.MyCall then return MRP.Notify("Vous n'avez aucun appel en cours.", "info") end

	local msg = T.MyCall.taken and "Un dépanneur a pris votre appel et se déplace. L'annuler le prévient."
		or "Votre appel n'est pas encore pris. L'annuler le retire de la liste des dépanneurs."

	MRP.Confirm("Annuler l'appel", msg, function() T.CallCancel() end,
		{ confirmLabel = "Annuler l'appel", cancelLabel = "Garder", variant = "danger" })
end

 
local function describe(c)
	local where = c.place ~= "" and c.place or "position transmise"
	local tail = c.mine and " - le vôtre" or (c.status == "taken" and " - pris" or "")

	return ("%s - %s - %d m%s"):format(c.reason, where, T.CallDistance(c), tail)
end





function T.OpenCallsList()
	if not isMechanic() then return MRP.Notify("Réservé aux dépanneurs en service.", "warning") end

	if #T.Calls == 0 then
		return MRP.Notify("Aucun appel de dépannage en attente.", "info")
	end

	local choices = {}

	for _, c in ipairs(T.Calls) do
		choices[#choices + 1] = { label = describe(c), icon = c.mine and "pin" or "tool", data = c.id }
	end

	MRP.Choose("Appels de dépannage", choices, function(_, _, id)
		local c = T.CallById[id]
		if not c then return MRP.Notify("Cet appel n'existe plus.", "warning") end

		local acts = {}

		if c.status == "open" then
			acts[#acts + 1] = { label = "Prendre l'appel", icon = "check", data = "take" }
		elseif c.mine then
			acts[#acts + 1] = { label = "Clore l'appel", icon = "close", data = "close" }
		end

		acts[#acts + 1] = { label = "Afficher le repère", icon = "pin", data = "mark" }

		MRP.Choose(c.reason .. " - " .. T.CallAgeText(c), acts, function(_, _, what)
			if what == "take" then T.CallTake(c.id)
			elseif what == "close" then T.CallClose(c.id)
			else T.CallWaypoint(c.id) end
		end, { subtitle = c.car ~= "" and ("Voiture : " .. c.car) or nil })
	end)
end

concommand.Add("mrp_tuning_call", function() T.OpenCallDialog() end)
concommand.Add("mrp_tuning_calls", function() T.OpenCallsList() end)

 
 
 








local arrived = {}






local K_CALL = "tuning.call.marker"
local callSeen

local function stMarker(St, id, c, x, y, dist)
	if id ~= callSeen then St.Mark(K_CALL) callSeen = id end

	local s = MRP.SH(30)
	local pushed = St.Push(x, y, 1 + 0.35 * St.Bounce(St.Since(K_CALL), 0.35))

	St.Icon("tool", x, y, s, MRP.Color.Primary)
	St.Pop(pushed)

	local line = ("%s - %d m"):format(c.reason, math.floor(dist * M_PER_UNIT))
	local font, small = MRP.Font.HudStrong, MRP.Font.HudMicro
	local _, h1 = MRP.TextSize(line, font)
	local by = y + s / 2 + MRP.SH(6)

	St.Text(line, font, x, by, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	if c.place ~= "" then
		St.Text(c.place, small, x, by + h1 + MRP.SH(2), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

hook.Add("HUDPaint", "mrp_tuning.CallMarker", function()
	if MRP and MRP.Overlay and MRP.Overlay.Active() then return end   
	local id = T.CallMarker
	if not id then return end

	local c = T.CallById[id]

	if not c then
		T.CallMarker = nil
		return
	end

	if MRP.Overlay and MRP.Overlay.Active() then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end

	local dist = me:GetPos():Distance(c.pos)

	if dist < ARRIVE then
		if not arrived[id] then
			arrived[id] = true

			if c.mine then
				MRP.Notify({ title = "Dépannage", text = "Vous êtes sur place. Pensez à clore l'appel une fois le travail fait.",
					kind = "success", icon = "pin" })
			end
		end

		return
	end

	local sp = (c.pos + Vector(0, 0, 60)):ToScreen()
	local sw, sh = ScrW(), ScrH()
	local m = MRP.SH(34)
	local x, y = sp.x, sp.y

	if not sp.visible then x, y = sw - x, sh - m * 2 end

	x, y = math.Clamp(x, m, sw - m), math.Clamp(y, m, sh - m * 2)

	local St = MRP.Sticker

	if St and St.Key then
		if MRP.Draw.Screen then MRP.Draw.Screen(stMarker, St, id, c, x, y, dist) else stMarker(St, id, c, x, y, dist) end
		return
	end

	local s = MRP.SH(26)

	Draw.Circle(x, y, s / 2, MRP.Color.Primary)
	MRP.Icon("tool", x - s * 0.3, y - s * 0.3, s * 0.6, MRP.Color.TextOnBrand)

	local line = ("%s - %d m"):format(c.reason, math.floor(dist * M_PER_UNIT))
	local font, small = MRP.Font.HudStrong, MRP.Font.HudMicro
	local w1, h1 = MRP.TextSize(line, font)
	local w2, h2 = 0, 0

	if c.place ~= "" then w2, h2 = MRP.TextSize(c.place, small) end

	local padX, padY = MRP.SH(10), MRP.SH(5)
	local bw = math.max(w1, w2) + padX * 2
	local bh = h1 + (h2 > 0 and h2 + MRP.SH(2) or 0) + padY * 2
	local bx, by = math.floor(x - bw / 2), math.floor(y + s / 2 + MRP.SH(6))

	Draw.RoundedBox(bx, by, bw, bh, math.min(bh / 2, MRP.SH(10)), MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(line, font, x, by + padY, MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	if h2 > 0 then
		Draw.Text(c.place, small, x, by + padY + h1 + MRP.SH(2), MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end)

 
hook.Add("MRP_GPS.MapMarkers", "mrp_tuning.Calls", function(add)
	for _, c in ipairs(T.Calls) do
		local col = (c.mine and MRP.Color.Primary) or (c.status == "open" and MRP.Color.Warning) or MRP.Color.TextMuted

		add({
			pos = c.pos, icon = "tool", col = col,
			label = "Dépannage - " .. c.reason,
			showLabel = c.mine or c.id == T.CallMarker,
		})
	end
end)

 
 
 







if MRP_Context and MRP_Context.Unprovide then
	MRP_Context.Unprovide("mrp_tuning.call")
	MRP_Context.Unprovide("mrp_tuning.callcancel")
end

