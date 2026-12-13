-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/messages.lua












local P = MRP_Phone
local S = P.Social
local L = P.Limits

local app = P.RegisterApp("messages", {
	name = "Messages",
	icon = "message",
	accent = "lagon",
	order = 11,
	dock = true,
	desc = "Écrire aux personnes que le personnage connaît, même hors ligne.",
	available = function() return MRP_ID ~= nil end,
	rates = { send = 1, thread = 0.3 },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/messages.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

 
local openWith

hook.Add("MRP_Phone.ShouldNotify", "mrp_phone.messages", function(it)
	if it.app == "messages" and it.ref and it.ref == openWith and P.OS.app and P.OS.app.id == "messages" then
		return false
	end
end)

P.Listen("messages", "badge", function(data)
	if data.kind == "unread" then
		P.Badges.messages = data.n or 0
	end
end)

 
 
 

local THREAD = {}

function THREAD:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(64))
end

function THREAD:Setup(t) self.t = t return self end

function THREAD:DoClick()
	MRP.Play("Click")
	if self.OnPick then self:OnPick(self.t) end
end

function THREAD:Paint(w, h)
	local t = self.t
	if not t then return end

	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, P.S(MRP.Radius.XL), MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	local s = P.S(44)
	local pad = P.S(8)
	S.DrawAvatar(pad, (h - s) / 2, s, t.id, t.name, t.on)

	local x = pad + s + P.S(12)
	local right = w - pad
	local fh = draw.GetFontHeight(P.F("title"))
	local top = (h - fh - draw.GetFontHeight(P.F("sub"))) / 2

	local ago = P.Ago(t.at)
	local aw = MRP.TextWidth(ago, P.F("caption"))
	Draw.Text(ago, P.F("caption"), right, top + P.S(2), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)

	local strong = t.unread > 0
	Draw.Text(MRP.Truncate(t.name, P.F("title"), right - x - aw - P.S(8)), P.F("title"), x, top, MRP.Color.Text)

	local preview = (t.mine and "Vous : " or "") .. MRP.CleanLine(t.last or "", 120)
	local pw = right - x

	if strong then
		local label = tostring(t.unread)
		local bs = P.S(20)
		local bw = math.max(bs, MRP.TextWidth(label, MRP.Font.Micro) + P.S(10))
		 
		Draw.RoundedBox(right - bw, top + fh, bw, bs, bs / 2, P.Accent().col)
		Draw.Text(label, MRP.Font.Micro, right - bw / 2, top + fh + bs / 2, P.Accent().ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		pw = pw - bw - P.S(8)
	end

	Draw.Text(MRP.Truncate(preview, P.F("sub"), pw), P.F("sub"), x, top + fh, strong and MRP.Color.Text or MRP.Color.TextMuted)
end

vgui.Register("MRPPhoneThreadRow", THREAD, "DButton")

 
 
 

local BUBBLE = {}

function BUBBLE:Init()
	self.m = {}
	self.lines = {}
	self.t = P.SpringAt(0)
	self:SetTall(P.S(40))
end

function BUBBLE:Setup(m)
	self.m = m
	self.lastW = nil
	self:InvalidateLayout(true)
	return self
end

function BUBBLE:Metrics(w)
	local maxw = w * 0.74
	local pad = P.S(10)
	local lines = MRP.WrapText(self.m.text or "", P.F("body"), maxw - pad * 2)
	local lh = draw.GetFontHeight(P.F("body"))
	local tw = 0
	for _, l in ipairs(lines) do tw = math.max(tw, MRP.TextWidth(l, P.F("body"))) end

	local timeW = MRP.TextWidth("00:00", MRP.Font.Micro)
	local bw = math.min(maxw, math.max(tw, timeW) + pad * 2)
	local bh = #lines * lh + pad * 2 + draw.GetFontHeight(MRP.Font.Micro) * 0.8

	return lines, lh, bw, bh, pad
end

function BUBBLE:PerformLayout(w)
	if w <= 0 or self.lastW == w then return end
	self.lastW = w

	local _, _, _, bh = self:Metrics(w)
	self:SetTall(math.ceil(bh + P.S(6)))

	local parent = self:GetParent()
	if IsValid(parent) then parent:InvalidateLayout() end
end

function BUBBLE:Paint(w, h)
	local m = self.m
	local lines, lh, bw, bh, pad = self:Metrics(w)
	local t = P.Spring(self.t, 1, T.Spring)

	 
	local slide = (1 - t) * P.S(24) * (m.me and 1 or -1)
	local x = (m.me and (w - bw) or 0) + slide
	local r = P.S(T.Card)
	local alpha = math.Clamp(t * 1.5, 0, 1) * (m.pending and 0.6 or 1)

	surface.SetAlphaMultiplier(alpha)

	local ink
	if m.failed then
		Draw.RoundedBox(x, 0, bw, bh, r, MRP.Color.DangerSoft)
		ink = MRP.Color.Danger
	elseif m.me then
		 
		 
		Draw.RoundedBox(x, 0, bw, bh, r, P.Accent().col)
		ink = P.Accent().ink
	else
		Draw.RoundedBox(x, 0, bw, bh, r, MRP.Color.Surface)
		ink = MRP.Color.Text
	end

	for i, l in ipairs(lines) do
		Draw.Text(l, P.F("body"), x + pad, pad + (i - 1) * lh, ink)
	end

	local stamp = m.failed and "Échec" or m.pending and "…" or os.date("%H:%M", m.at or os.time())
	Draw.Text(stamp, MRP.Font.Micro, x + bw - pad, bh - P.S(4), MRP.Alpha(ink, 170), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

	surface.SetAlphaMultiplier(1)
end

vgui.Register("MRPPhoneBubble", BUBBLE, "Panel")

 
 
 
 
 
 
 
 
 
 
 
 
 
 

function UI.Chat(page, A, opts)
	 
	if IsValid(page.Scroll) then page.Scroll:Remove() end

	local foot = vgui.Create("MRPPanel", page)
	foot:Dock(BOTTOM)
	foot:SetTall(P.S(64))
	foot:DockPadding(P.S(10), P.S(8), P.S(10), P.S(12))
	foot.Paint = function(_, w, h)
		Draw.Box(0, 0, w, h, MRP.Color.Base)
		Draw.Box(0, 0, w, MRP.S(1), MRP.Color.BorderSoft)
	end

	local sendBtn = vgui.Create("DButton", foot)
	sendBtn:Dock(RIGHT)
	sendBtn:SetWide(P.S(44))
	sendBtn:DockMargin(P.S(8), 0, 0, 0)
	sendBtn:SetText("")
	sendBtn:SetCursor("hand")

	local entry = vgui.Create("MRPTextEntry", foot)
	entry:Dock(FILL)
	entry:SetPlaceholder(opts.placeholder or "Message")
	entry:SetMaximumCharCount(opts.max or L.Msg)

	 
	 
	sendBtn.Paint = function(self, w, h)
		local s = math.min(w, h)
		local has = string.Trim(entry:GetValue() or "") ~= ""
		local hover = MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
		surface.SetAlphaMultiplier(has and 1 or 0.45)
		Draw.GradientRounded((w - s) / 2, (h - s) / 2, s, s, P.S(MRP.Radius.MD), P.Accent().grad)
		MRP.Icon("arrowup", (w - s) / 2 + s * 0.25, (h - s) / 2 + s * 0.25 - hover * P.S(2), s * 0.5, P.Accent().ink)
		surface.SetAlphaMultiplier(1)
	end

	local list = vgui.Create("MRPScrollPanel", page)
	list:Dock(FILL)
	list:GetCanvas():DockPadding(P.S(10), P.S(10), P.S(10), P.S(10))

	local state = vgui.Create("MRPPhoneState", list:GetCanvas())
	state:Dock(TOP)
	state:Setup("loading")

	local bubbles = {}

	local function toBottom()
		 
		timer.Simple(0, function()
			if not IsValid(list) then return end
			list:InvalidateLayout(true)
			local last = bubbles[#bubbles]
			if IsValid(last) then list:ScrollToChild(last) end
		end)
	end

	local chat = {}

	function chat.add(m)
		if IsValid(state) then state:Remove() end

		local b = vgui.Create("MRPPhoneBubble", list:GetCanvas())
		b:Dock(TOP)
		b:DockMargin(0, 0, 0, P.S(4))
		b:Setup(m)
		bubbles[#bubbles + 1] = b
		toBottom()

		return b
	end

	function chat.reload()
		opts.load(function(ok, msg, data)
			if not IsValid(list) then return end
			if not ok then
				if IsValid(state) then state:Setup("error", msg or "Pas de réseau.") end
				return
			end

			if data.title then A:SetTitle(page, data.title) end

			for _, b in ipairs(bubbles) do if IsValid(b) then b:Remove() end end
			bubbles = {}

			if #data.msgs == 0 then
				if not IsValid(state) then
					state = vgui.Create("MRPPhoneState", list:GetCanvas())
					state:Dock(TOP)
				end
				state:Setup("empty", opts.empty or "Aucun message.", "message")
				return
			end

			for _, m in ipairs(data.msgs) do chat.add(m).t = P.SpringAt(1) end
		end)
	end

	local function send()
		local text = string.Trim(entry:GetValue() or "")
		if text == "" then return end

		 
		 
		entry:SetText("")

		local m = { me = true, text = text, pending = true, at = os.time() }
		local b = chat.add(m)

		opts.send(text, function(ok, msg, res)
			m.pending = nil

			if ok then
				m.at = (res and res.at) or m.at
				P.Sfx("msgSent")
			else
				m.failed = true
				P.OS.Toast(msg or "Message non envoyé.", "warning")
			end

			if IsValid(b) then b:Setup(m) end
		end)

		entry:RequestFocus()
	end

	sendBtn.DoClick = send
	entry.OnEnter = send

	chat.reload()

	return chat
end

local function chat(page, A, with, name)
	openWith = with
	page.OnRemove = function() if openWith == with then openWith = nil end end

	local c = UI.Chat(page, A, {
		empty = "Aucun message pour l'instant.",
		load = function(cb)
			A:Request("thread", { with = with }, function(ok, msg, data)
				if ok then
					data.title = data.name or name
					P.Badges.messages = math.max(0, (P.Badges.messages or 0) - 1)
				end
				cb(ok, msg, data)
			end)
		end,
		send = function(text, cb) A:Request("send", { to = with, text = text }, cb) end,
	})

	 
	P.Listen("messages", page, function(data)
		if data.kind ~= "msg" or data.from ~= with then return end

		c.add({ me = false, text = data.text, at = data.at })
		P.Sfx("msgIn")
		A:Request("thread", { with = with }, function() end)    
	end)
end

 
 
 

function app.build(page, A)
	local head = page:Add("MRPRow", MRP.Space.SM)
	head:SetTall(P.S(44))
	head:SetAlign("right")

	local new = UI.Button(head, "Nouveau", "edit", function()
		A:Push("Nouveau message", function(pg)
			S.BuildList(pg, A, "contacts", function(c)
				A:Push(c.name, function(p2) chat(p2, A, c.id, c.name) end)
			end, nil, { people = true })
		end)
	end)
	new:SetButtonSize("sm")
	new:SizeToLabel()

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local rows = {}

	local function render(data)
		for _, r in ipairs(rows) do r:Remove() end
		rows = {}

		local list = data.list or {}
		P.Badges.messages = data.unread or 0

		if #list == 0 then
			state:SetVisible(true)
			state:Setup("empty", "Aucune conversation. Écrivez à quelqu'un que vous connaissez.", "message")
			page:InvalidateLayout(true)
			return
		end

		state:SetVisible(false)

		for _, t in ipairs(list) do
			local r = page:Add("MRPPhoneThreadRow", 0)
			r:Setup(t)
			r.OnPick = function(_, th)
				th.unread = 0
				A:Push(th.name, function(pg) chat(pg, A, th.id, th.name) end)
			end
			rows[#rows + 1] = r
		end

		page:InvalidateLayout(true)
	end

	local function refresh()
		A:Request("fetch", nil, function(ok, msg, data)
			if not IsValid(page) then return end
			if ok then render(data) elseif #rows == 0 then state:Setup("error", msg or "Pas de réseau.") end
		end)
	end

	refresh()

	 
	P.Listen("messages", page, function(data)
		if data.kind == "msg" then refresh() end
	end)

	 
	local function openRef(ref)
		if not S.IsRef(ref) then return end
		A:Push("Conversation", function(pg) chat(pg, A, ref, "") end)
	end

	A.OnRef = function(_, ref) openRef(ref) end
	if A.Ref then openRef(A.Ref) end
end

