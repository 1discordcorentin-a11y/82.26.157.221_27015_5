-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/contacts.lua












local P = MRP_Phone

local app = P.RegisterApp("contacts", {
	name = "Contacts",
	icon = "users",
	accent = "lilas",
	order = 12,
	folder = "social",
	desc = "Les personnes que le personnage connaît (mrp_id).",
	available = function() return MRP_ID ~= nil end,
	rates = { fetch = 1 },
})

P.Social = P.Social or {}
local S = P.Social

 
function S.IsRef(v)
	return isstring(v) and #v > 0 and #v <= P.Limits.Ref and string.match(v, "^[%w:_%-]+$") ~= nil
end

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/contacts.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

 
function S.AccentOf(id)
	local h = 0
	for i = 1, #(id or "") do h = (h * 31 + string.byte(id, i)) % 9973 end
	return MRP.Accent[h % #MRP.Accent + 1]
end

function S.Initials(name)
	local out = {}
	for word in string.gmatch(name or "", "%S+") do
		local chars = MRP.Chars(word)
		if chars[1] then out[#out + 1] = MRP.Upper(chars[1]) end
		if #out >= 2 then break end
	end
	return table.concat(out)
end

 
 
function S.DrawAvatar(x, y, s, id, name, online)
	local accent = S.AccentOf(id)
	Draw.Circle(x + s / 2, y + s / 2, s / 2, accent.col)
	Draw.Text(S.Initials(name), s > P.S(40) and P.F("big") or P.F("title"), x + s / 2, y + s / 2, accent.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if online then
		local d = s * 0.3
		Draw.Circle(x + s - d * 0.45, y + s - d * 0.45, d / 2 + MRP.S(2), MRP.Color.Surface)
		Draw.Circle(x + s - d * 0.45, y + s - d * 0.45, d / 2, MRP.Color.Success)
	end
end

 
 
 

local ROW = {}

function ROW:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(58))
end

function ROW:Setup(c, sub)
	self.c = c
	self.sub = sub
	return self
end

function ROW:DoClick()
	MRP.Play("Click")
	if self.OnPick then self:OnPick(self.c) end
end

function ROW:Paint(w, h)
	local c = self.c
	if not c then return end

	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, P.S(MRP.Radius.XL), MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	local s = P.S(40)
	local pad = P.S(8)
	S.DrawAvatar(pad, (h - s) / 2, s, c.id, c.name, c.on)

	local x = pad + s + P.S(12)
	local fh = draw.GetFontHeight(P.F("title"))
	local top = (h - fh - draw.GetFontHeight(P.F("sub"))) / 2

	Draw.Text(MRP.Truncate(c.name, P.F("title"), w - x - pad), P.F("title"), x, top, MRP.Color.Text)
	Draw.Text(self.sub or (c.on and "En ligne" or ("Rencontré " .. P.Ago(c.at))), P.F("sub"), x, top + fh,
		c.on and MRP.Color.Success or MRP.Color.TextMuted)
end

vgui.Register("MRPPhoneContactRow", ROW, "DButton")

 
 
 
 
function S.BuildList(page, A, appId, onPick, onLoaded, opts)
	local search = page:Add("MRPTextEntry", MRP.Space.SM)
	search:SetPlaceholder("Rechercher")
	search:SetIcon("search")
	search:SetUpdateOnType(true)

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local rows = {}

	local function filter()
		local q = MRP.Fold(search:GetValue() or "")
		for _, r in ipairs(rows) do
			r:SetVisible(q == "" or string.find(MRP.Fold(r.c.name), q, 1, true) ~= nil)
		end
		page:InvalidateLayout(true)
	end

	search.OnValueChange = filter

	local function load()
		P.Request(appId or "contacts", "fetch", (opts and opts.people) and { people = true } or nil, function(ok, msg, data)
			if not IsValid(page) then return end

			if not ok then return state:Setup("error", msg or "Pas de réseau.") end

			for _, r in ipairs(rows) do if IsValid(r) then r:Remove() end end
			rows = {}

			local list = data.list or {}
			if #list == 0 then
				state:SetVisible(true)
				return state:Setup("empty", "Personne encore. On se présente en face à face.", "users")
			end

			state:SetVisible(false)

			for _, c in ipairs(list) do
				local r = page:Add("MRPPhoneContactRow", 0)
				r:Setup(c, c.pnj and (c.sub or "Numéro") or nil)
				r.OnPick = function(_, contact) onPick(contact) end
				rows[#rows + 1] = r
			end

			filter()
			if onLoaded then onLoaded(list) end
		end)
	end

	load()

	 
	 
	 
	local key = "list_" .. tostring(page)
	P.Listen("contacts", key, function(d)
		if d.kind == "added" and IsValid(page) then load() end
	end)

	local prevRemove = page.OnRemove
	page.OnRemove = function(pnl)
		if P.Listeners.contacts then P.Listeners.contacts[key] = nil end
		if prevRemove then prevRemove(pnl) end
	end
end

 
 
 

 
 
local function cardPNJ(page, A, c)
	local head = page:Add("MRPPanel")
	head:SetTall(P.S(170))
	head.Paint = function(_, w, h)
		local s = P.S(84)
		S.DrawAvatar((w - s) / 2, P.S(10), s, c.id, c.name)
		Draw.Text(c.name, P.F("head"), w / 2, P.S(104), MRP.Color.Text, TEXT_ALIGN_CENTER)
		Draw.Text(c.sub or "", P.F("sub"), w / 2, P.S(104) + draw.GetFontHeight(P.F("head")), MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
	end

	local g = page:Group()

	g:Row({ icon = "phone", accent = "menthe", title = "Appeler", chevron = true, onClick = function()
		if P.Call then P.Call(c.id, c.name) end
	end })
end

local function card(page, A, c)
	if c.pnj then return cardPNJ(page, A, c) end

	local head = page:Add("MRPPanel")
	head:SetTall(P.S(170))
	head.Paint = function(_, w, h)
		local s = P.S(84)
		S.DrawAvatar((w - s) / 2, P.S(10), s, c.id, c.name, c.on)
		Draw.Text(c.name, P.F("head"), w / 2, P.S(104), MRP.Color.Text, TEXT_ALIGN_CENTER)
		Draw.Text(c.on and "En ligne" or ("Rencontré " .. P.Ago(c.at)), P.F("sub"), w / 2, P.S(104) + draw.GetFontHeight(P.F("head")),
			c.on and MRP.Color.Success or MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
	end

	local g = page:Group()

	g:Row({ icon = "message", accent = "lagon", title = "Message", chevron = true, onClick = function()
		P.OS.OpenApp("messages", nil, c.id)
	end })

	if P.Apps.calls then
		g:Row({ icon = "phone", accent = "menthe", title = "Appeler", chevron = true, onClick = function()
			if P.Call then P.Call(c.id, c.name) end
		end })
		g:Row({ icon = "camera", accent = "menthe", title = "Appel vidéo", chevron = true, onClick = function()
			if P.Call then P.Call(c.id, c.name, true) end
		end })
	end
end

function app.build(page, A)
	local list = {}

	local function open(c) A:Push(c.name, function(pg) card(pg, A, c) end) end

	 
	local function openRef(ref)
		for _, c in ipairs(list) do
			if c.id == ref then return open(c) end
		end
		A.pendingRef = ref
	end

	A.OnRef = function(_, ref) openRef(ref) end
	if A.Ref then A.pendingRef = A.Ref end

	S.BuildList(page, A, "contacts", open, function(l)
		list = l
		if A.pendingRef then
			local ref = A.pendingRef
			A.pendingRef = nil
			openRef(ref)
			A.pendingRef = nil
		end
	end)
end

