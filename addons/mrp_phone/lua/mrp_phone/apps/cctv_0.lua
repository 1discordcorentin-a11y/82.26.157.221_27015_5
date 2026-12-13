-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/cctv.lua


















local P = MRP_Phone

local app = P.RegisterApp("cctv", {
	name = "Caméras",
	icon = "eye",
	accent = "indigo",
	order = 23,
	folder = "patrimoine",
	desc = "Voir ses caméras de surveillance en direct, où que l'on soit.",
	keepAwake = true,
	 
	 
	available = function()
		local C = MRP_CCTV
		return C ~= nil and (SERVER and C.Visible ~= nil or CLIENT and C.PaintFeed ~= nil)
	end,
	rates = { watch = 1 },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/cctv.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local function feedOf(s, index, count)
	return {
		pos = Vector(s.x, s.y, s.z), ang = Angle(s.p, s.yaw, 0),
		label = s.label, state = s.state, index = index, count = count,
	}
end

local function fonts()
	return { small = P.F("caption"), strong = P.F("title"), big = P.F("big") }
end







local VIEW = {}

function VIEW:Init()
	self:SetMouseInputEnabled(false)
end

function VIEW:PerformLayout(w)
	local C = MRP_CCTV
	local h = math.floor(w * C.FeedH / C.FeedW)
	if self:GetTall() ~= h then self:SetTall(h) end
end

function VIEW:Paint(w, h)
	MRP_CCTV.PaintFeed(w, h, self.feed, fonts())
end

vgui.Register("MRPPhoneCctvView", VIEW, "Panel")

local STATE_TEXT = {
	[1] = { "En direct", "success" },
	[2] = { "Signal perdu", "warning" },
	[3] = { "Détruite", "danger" },
}

local function toneColor(tone)
	if tone == "success" then return MRP.Color.Success end
	if tone == "warning" then return MRP.Color.Warning end
	if tone == "danger" then return MRP.Color.Danger end
	return MRP.Color.TextMuted
end

 
local function live(page, A, list, pos)
	local view = page:Add("MRPPhoneCctvView", MRP.Space.SM)

	local nav = page:Add("Panel", MRP.Space.MD)
	nav:SetTall(P.S(44))

	local info = page:Group()
	local rowState = info:Row({ icon = "eye", accent = "indigo", title = "État" })
	local rowHP = info:Row({ icon = "shield", accent = "graphite", title = "Santé" })
	local rowDist = info:Row({ icon = "pin", accent = "graphite", title = "Distance" })

	local current

	local function show(s)
		current = s
		view.feed = feedOf(s, pos, #list)
		A:SetTitle(page, s.label)

		local st = STATE_TEXT[s.state] or STATE_TEXT[1]
		rowState:SetValue(st[1])
		rowHP:SetValue(math.floor((s.hp or 0) / math.max(s.maxHP or 1, 1) * 100) .. " %")
		rowDist:SetValue((s.dist or 0) .. " m")
	end

	local function watch()
		if not current then return end

		A:Request("watch", { index = current.index }, function(ok, msg, res)
			if not IsValid(view) then return end

			if ok and res and res.snap then
				show(res.snap)
			elseif not ok then
				view.feed = { state = MRP_CCTV.FEED_NONE }
				if msg then P.OS.Toast(msg, "warning") end
			end
		end)
	end

	local function go(step)
		pos = ((pos - 1 + step) % #list) + 1
		show(list[pos])
		watch()
	end

	if #list > 1 then
		local prev = UI.Button(nav, "Précédente", "chevronleft", function() go(-1) end, "ghost")
		local nextB = UI.Button(nav, "Suivante", "chevronright", function() go(1) end, "ghost")

		nav.PerformLayout = function(_, w, h)
			local gap = MRP.S(MRP.Space.SM)
			prev:SetPos(0, 0)
			prev:SetSize((w - gap) / 2, h)
			nextB:SetPos((w + gap) / 2, 0)
			nextB:SetSize((w - gap) / 2, h)
		end
	else
		nav:SetVisible(false)
	end

	show(list[pos])
	watch()

	 
	 
	local nextWatch = RealTime() + 2
	view.Think = function()
		if RealTime() < nextWatch then return end
		nextWatch = RealTime() + 2

		if A:Top() == page then watch() end
	end
end





local CARD = {}

function CARD:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(72))
end

function CARD:DoClick()
	MRP.Play("Click")
	if self.OnOpen then self:OnOpen() end
end

function CARD:Paint(w, h)
	local s = self.s
	if not s then return end

	local r = P.S(T.Card)
	local pad = P.S(T.Pad)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

	Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	local icon = P.S(36)
	UI.IconChip(pad, (h - icon) / 2, icon, "eye", P.AccentOf("indigo"))

	local x = pad + icon + MRP.S(MRP.Space.SM)
	local st = STATE_TEXT[s.state] or STATE_TEXT[1]

	Draw.Text(MRP.Truncate(s.label or "", P.F("title"), w - x - pad - P.S(60)), P.F("title"), x, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	Draw.Text(st[1], P.F("sub"), x, h / 2, toneColor(st[2]), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	 
	if s.by then
		surface.SetFont(P.F("sub"))
		local sw = surface.GetTextSize(st[1])
		local by = MRP.Truncate(" - " .. s.by, P.F("sub"), w - x - sw - pad - P.S(60))
		Draw.Text(by, P.F("sub"), x + sw, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	Draw.Text((s.dist or 0) .. " m", P.F("sub"), w - pad, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPPhoneCctvCard", CARD, "DButton")

function app.build(page, A)
	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local cards = {}
	local note
	local lastData

	local function render(data)
		lastData = data
		local list = data.list or {}

		for _, c in ipairs(cards) do c:Remove() end
		cards = {}
		if IsValid(note) then note:Remove() note = nil end

		if #list == 0 then
			state:SetVisible(true)
			state:Setup("empty", (data.pending or 0) > 0
				and "Vos caméras ne sont pas encore fixées : posez-les au plafond, près de vos portes."
				or ("Aucune caméra. Elles s'achètent au menu %s, rubrique Vidéosurveillance."):format(MRP.Keys.Bind("gm_showspare2")), "eye")
			page:InvalidateLayout(true)
			return
		end

		state:SetVisible(false)

		for i, s in ipairs(list) do
			local card = page:Add("MRPPhoneCctvCard", MRP.Space.SM)
			card.s = s
			card.OnOpen = function()
				A:Push(s.label, function(pg) live(pg, A, list, i) end)
			end
			cards[i] = card
		end

		if (data.pending or 0) > 0 then
			note = page:Add("MRPPanel")
			note:SetMouseInputEnabled(false)
			note:SetTall(P.S(40))
			local text = data.pending == 1 and "1 caméra n'est pas encore fixée." or (data.pending .. " caméras ne sont pas encore fixées.")
			note.Paint = function(_, w, h)
				Draw.Text(text, P.F("caption"), P.S(6), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		page:InvalidateLayout(true)
	end

	local function refresh()
		A:Request("fetch", nil, function(ok, msg, data)
			if ok then
				 
				local sig = util.TableToJSON(data)
				if sig == page.mrpSig then return end
				page.mrpSig = sig
				render(data)
			elseif not lastData then
				state:Setup("error", msg or "Pas de réseau.")
			end
		end)
	end

	refresh()
	A:Every(5, refresh)
end

