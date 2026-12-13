-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/cl_ui.lua
























MRP_Pass = MRP_Pass or {}
MRP_Pass.UI = MRP_Pass.UI or {}

local Me = MRP_Pass.Me

local COL_W   = 148    
local CARD_H  = 124
local RAIL_H  = 46
local GUTTER  = 112
local FOOT_H  = 34

local function S(v) return MRP.S(v) end






local function tintFor(track)
	return track == "vip" and MRP.Color.Rarity[5] or MRP.Color.Accent
end

 
local function tintTile(x, y, size, icon, iconSize, col)
	MRP.Draw.RoundedBox(x, y, size, size, S(MRP.Radius.MD), MRP.Alpha(col, 40))
	MRP.Icon(icon, x + (size - iconSize) * 0.5, y + (size - iconSize) * 0.5, iconSize, col)
end

 
 
 

 
 
 
function MRP_Pass.RewardName(r, track)
	if not istable(r) then return "" end
	if isstring(r.label) and r.label ~= "" then return r.label end

	 
	 
	 
	if r.kind == "xp" and track and MRP_Level and MRP_Level.Preview then
		if track == "vip" and Me.direction and not MRP.IsVIP(LocalPlayer()) then
			return ("XP réservée aux %s"):format(MRP.UltraName())
		end

		return MRP_Pass.Kinds.xp.text(MRP_Level.Preview(r.value))
	end

	if r.kind == "item" then
		local w = weapons.Get(r.value)
		local name = w and w.PrintName

		 
		if not name then name = scripted_ents.GetMember(r.value, "PrintName") end

		if isstring(name) and name:sub(1, 1) == "#" then name = language.GetPhrase(name:sub(2)) end

		return isstring(name) and name ~= "" and name or r.value
	end

	if r.kind == "dance" then
		local p = MRP_Emotes and MRP_Emotes.Find and MRP_Emotes.Find(r.value)

		return p and p.name or "Danse"
	end

	if r.kind == "accessory" then
		local a = MRP_Accessories and MRP_Accessories.Get and MRP_Accessories.Get(r.value)

		return a and a.name or "Accessoire"
	end

	return MRP_Pass.RewardText(r)
end

 
function MRP_Pass.RewardKind(r)
	local kind = istable(r) and MRP_Pass.Kinds[r.kind]

	if not kind then return "" end

	 
	 
	if r.kind == "gold" then return r.track == "vip" and "Gold rendu" or "Gold en poche" end

	return kind.label
end

 
 
 

local HEADER = {}

function HEADER:Init()
	self:SetTall(S(116))
end

function HEADER:Paint(w, h)
	local cat = MRP_Pass.GetCatalog()
	local pad = S(18)
	local r = S(MRP.Radius.LG)

	MRP.PaintSurface(self, 0, 0, w, h, "surface", r)
	MRP.Draw.RoundedBox(0, S(14), S(3), h - S(28), S(MRP.Radius.XS), MRP.Color.Primary)

	local season = Me.received and Me.season or MRP_Pass.Season()

	draw.SimpleText(("SAISON %d"):format(season), MRP.Font.Micro, pad, pad,
		MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	draw.SimpleText(MRP.Truncate(cat and cat.name or "Passe de saison", MRP.Font.H2, w * 0.55),
		MRP.Font.H2, pad, pad + S(16), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local left = MRP_Pass.TimeLeft()
	local _, _, finish = MRP_Pass.SeasonAt()

	draw.SimpleText(("Se termine dans %s, le %s"):format(MRP_Pass.Remaining(left), MRP_Pass.Date(finish)),
		MRP.Font.Small, pad, pad + S(50), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	 
	local count = MRP_Pass.TierCount()
	local reached = MRP_Pass.Reached()
	local done, need = MRP_Pass.Progress()
	local right = w - pad

	draw.SimpleText(("Palier %d sur %d"):format(reached, count), MRP.Font.Title, right, pad + S(4),
		MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	local sub

	if reached >= count and count > 0 then
		sub = "Saison terminée : bravo"
	else
		sub = ("%s / %s points"):format(MRP.Number(done), MRP.Number(need))
	end

	draw.SimpleText(sub, MRP.Font.Small, right, pad + S(34), MRP.Color.TextSoft,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	if MRP_Pass.Capped() then
		local _, start = MRP_Pass.SeasonAt()
		local open = start + MRP_Pass.WeeksOpen() * 7 * 86400 - MRP_Pass.Now()

		draw.SimpleText(("Plafond de la semaine atteint : il s'ouvre dans %s"):format(MRP_Pass.Remaining(open)),
			MRP.Font.Small, right, pad + S(54), MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	elseif not Me.enabled then
		draw.SimpleText("Passe fermé pour le moment", MRP.Font.Small, right, pad + S(54),
			MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	 
	local barW = math.min(S(360), w * 0.4)
	local barH = S(6)
	local bx, by = right - barW, h - pad - barH
	local frac = MRP.Motion(self, "frac", need > 0 and done / need or 0, MRP.Speed.Base)

	MRP.Draw.RoundedBox(bx, by, barW, barH, barH * 0.5, MRP.Color.ControlBg)

	 
	if frac > 0 then
		MRP.Draw.RoundedBox(bx, by, math.max(barH, barW * frac), barH, barH * 0.5, MRP.Color.Text)
	end
end

vgui.Register("MRPPassHeader", HEADER, "EditablePanel")

 
 
 

local VIP = {}

function VIP:Init()
	self:SetTall(S(96))

	self.Button = vgui.Create("MRPButton", self)
	self.Button.DoClick = function(b)
		if b.m_action == "claim" then
			MRP_Pass.ClaimAll()
			MRP.Play("Click")
		elseif b.m_action == "ultra" then
			MRP_Pass.GoUltra()
		end
	end

	self:Refresh()
end

 
 
function VIP:Refresh()
	local b = self.Button
	local label, show, enabled, action, icon = nil, true, true, nil, nil
	local ready = Me.received and MRP_Pass.ReadyCount() or 0

	if not Me.received then
		label, enabled = "Chargement…", false
	elseif ready > 0 then
		label, action, icon = ready > 1 and ("Tout récupérer (%d)"):format(ready) or "Récupérer", "claim", "check"
	elseif not Me.vip then
		label, action, icon = "Devenir Ultra", "ultra", "vip"
	else
		show = false
	end

	b.m_action = action
	if icon and b.m_icon ~= icon then b.m_icon = icon b:SetIcon(icon) end

	b:SetVisible(show)

	if not show then return end

	if b:GetLabel() ~= label then
		b:SetLabel(label)
		b:SizeToLabel(MRP.Space.MD)
		self:InvalidateLayout()
	end

	 
	b:SetEnabled(enabled)
	b:SetVariant("primary")
end

function VIP:PerformLayout(w, h)
	local b = self.Button

	b:SetPos(w - b:GetWide() - S(18), (h - b:GetTall()) * 0.5)
end

function VIP:Think()
	if (self.m_next or 0) > RealTime() then return end

	self.m_next = RealTime() + 0.25
	self:Refresh()
end

function VIP:Paint(w, h)
	local pad = S(18)
	local r = S(MRP.Radius.LG)
	local gold = MRP.Color.Rarity[5]

	MRP.PaintSurface(self, 0, 0, w, h, "surface", r)

	if Me.vip then MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), gold) end

	local box = S(48)
	local bx, by = pad, (h - box) * 0.5

	if Me.vip then
		tintTile(bx, by, box, "vip", S(22), gold)
	else
		MRP.Draw.RoundedBox(bx, by, box, box, S(MRP.Radius.MD), MRP.Color.ControlBg)
		MRP.Icon("lock", bx + box * 0.5 - S(11), by + box * 0.5 - S(11), S(22), MRP.Color.TextMuted)
	end

	local tx = bx + box + S(16)
	local textW = w - tx - (self.Button:IsVisible() and (self.Button:GetWide() + S(36)) or pad)
	local title, line1, line2

	local _, _, finish = MRP_Pass.SeasonAt()

	if Me.direction then
		title = ("Piste Ultra, saison %d"):format(Me.season)
		line1 = ("Ouverte à la haute direction jusqu'au %s, dans %s."):format(MRP_Pass.Date(finish),
			MRP_Pass.Remaining(MRP_Pass.TimeLeft()))
		line2 = "Accès de la haute direction : la piste Ultra ne rend pas de Gold."
	elseif Me.vip then
		title = ("Ultra de la saison %d"):format(Me.season)
		line1 = ("Jusqu'au %s, dans %s.%s"):format(MRP_Pass.Date(finish), MRP_Pass.Remaining(MRP_Pass.TimeLeft()),
			Me.vipNext and " La saison suivante est déjà payée." or "")

		if Me.gift then
			line2 = "Offert par le staff : la piste Ultra ne rend pas de Gold."
		elseif Me.paye > 0 then
			line2 = ("Gold rendu : %s sur %s"):format(MRP_Pass.Gold(Me.rendu), MRP_Pass.Gold(Me.paye))
		end
	elseif Me.vipNext then
		 
		title = "Piste Ultra"
		line1 = ("Votre Ultra de la saison %d est payé : il commence dans %s."):format(Me.season + 1,
			MRP_Pass.Remaining(MRP_Pass.TimeLeft()))
		line2 = "La piste Ultra de cette saison reste réservée aux Ultra de cette saison."
	else
		title = "Piste Ultra"
		line1 = "Réservée aux Ultra. L'Ultra s'obtient dans la boutique du menu Échap."
		line2 = "Les paliers déjà franchis restent à récupérer une fois Ultra."
	end

	draw.SimpleText(title, MRP.Font.BodyStrong, tx, S(16), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(MRP.Truncate(line1, MRP.Font.Small, textW), MRP.Font.Small, tx, S(42),
		MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if line2 then
		draw.SimpleText(MRP.Truncate(line2, MRP.Font.Small, textW), MRP.Font.Small, tx, S(64),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

vgui.Register("MRPPassVIP", VIP, "EditablePanel")

 
 
 

local TRACK = {}









local PREVIEW = {}

function PREVIEW:Init()
	self:SetMouseInputEnabled(false)
	self:SetAlpha(0)

	self.View = vgui.Create("MRPWeaponView", self)
	self.View:SetSpin(true)
end

function PREVIEW:SetReward(class, track)
	self.m_track = track
	self.View:SetWeapon(class)

	local w = weapons.Get(class)
	local name = MRP_Pass.RewardName({ kind = "item", value = class })

	self.m_name = name
	self.m_sub = (w and w.Category and w.Category ~= "" and (w.Category .. ", ") or "")
		.. (track == "vip" and "piste Ultra" or "piste gratuite")
end

function PREVIEW:PerformLayout(w, h)
	local pad = S(10)

	self.View:SetPos(pad, pad)
	self.View:SetSize(w - pad * 2, h - pad * 2 - S(42))
end

function PREVIEW:Paint(w, h)
	local r = S(MRP.Radius.LG)

	MRP.Draw.Shadow(0, 0, w, h, r, MRP.Elevation.Medium)
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Elevated)
	MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), MRP.Color.BorderStrong)

	draw.SimpleText(MRP.Truncate(self.m_name or "", MRP.Font.BodyStrong, w - S(24)), MRP.Font.BodyStrong,
		w * 0.5, h - S(44), MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	draw.SimpleText(MRP.Truncate(self.m_sub or "", MRP.Font.Micro, w - S(24)), MRP.Font.Micro,
		w * 0.5, h - S(20), MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

vgui.Register("MRPPassPreview", PREVIEW, "EditablePanel")

function TRACK:Init()
	self.m_scroll, self.m_target, self.m_vel = 0, 0, 0
	self.m_hover = nil
	self.m_focused = false

	self:SetMouseInputEnabled(true)
	self:SetTall(S(CARD_H * 2 + RAIL_H + FOOT_H + 28))

	self.Preview = vgui.Create("MRPPassPreview", self)
	self.Preview:SetVisible(false)
end

 
local function weaponUnder(hover)
	local cat = MRP_Pass.GetCatalog()
	local tier = hover and cat and cat.tiers[hover.index]
	local reward = tier and tier[hover.track]

	if not reward or reward.kind ~= "item" or not weapons.Get(reward.value) then return nil end

	return reward.value
end

 
function TRACK:UpdatePreview()
	local p = self.Preview
	local hover = self.m_hover
	local class = weaponUnder(hover)
	local show = class ~= nil and not self.m_drag

	local a = MRP.Motion(self, "preview", show and 1 or 0, MRP.Speed.Fast)

	if show then
		if p.View:GetWeapon() ~= class or p.m_track ~= hover.track then p:SetReward(class, hover.track) end

		local r = hover.rect
		local pw = math.min(S(COL_W) * 2.2, self:GetWide() - S(GUTTER) - S(16))
		local ph = math.min(r.h + S(RAIL_H), self:GetTall() - S(16))
		local px = math.Clamp(r.x + r.w * 0.5 - pw * 0.5, S(GUTTER) + S(8), self:GetWide() - pw - S(8))
		local py = hover.track == "free" and (r.y + r.h + S(6)) or (r.y - ph - S(6))

		p:SetSize(pw, ph)
		p:SetPos(px, math.Clamp(py, S(8), self:GetTall() - ph - S(8)))
	end

	p:SetVisible(a > 0.01)
	p:SetAlpha(255 * a)

	 
	 
	p.View:SetVisible(a > 0.7)

	 
	if a <= 0.01 and p.View:GetWeapon() then p.View:SetWeapon(nil) end
end

function TRACK:MaxScroll()
	local n = MRP_Pass.TierCount()

	return math.max(0, S(GUTTER) + n * S(COL_W) + S(12) - self:GetWide())
end

 
function TRACK:ColumnCenter(index)
	return S(GUTTER) + (index - 0.5) * S(COL_W)
end

 
function TRACK:FocusTier(index, instant)
	local visible = self:GetWide() - S(GUTTER)
	local target = self:ColumnCenter(index) - S(GUTTER) - visible * 0.5

	self.m_target = math.Clamp(target, 0, self:MaxScroll())
	self.m_vel = 0

	if instant then self.m_scroll = self.m_target end
end

function TRACK:OnMouseWheeled(delta)
	self.m_target = math.Clamp(self.m_target - delta * S(COL_W) * 1.5, 0, self:MaxScroll())
	self.m_vel = 0

	return true
end

function TRACK:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	self.m_drag = { x = gui.MouseX(), scroll = self.m_target, last = gui.MouseX(), t = RealTime() }
	self.m_moved = false
	self.m_vel = 0
	self:MouseCapture(true)
end

function TRACK:OnMouseReleased(code)
	if code ~= MOUSE_LEFT or not self.m_drag then return end

	self:MouseCapture(false)
	self.m_drag = nil

	 
	 
	if not self.m_moved and self.m_hover then
		local h = self.m_hover

		if MRP_Pass.TierState(h.index, h.track) == "ready" then
			MRP_Pass.Claim(h.track, h.index)
		else
			self:FocusTier(h.index)
		end

		MRP.Play("Click")
	end
end

function TRACK:Think()
	local dt = FrameTime()
	local max = self:MaxScroll()

	if not self.m_focused and self:GetWide() > 0 and MRP_Pass.TierCount() > 0 and Me.received then
		self.m_focused = true
		self:FocusTier(math.max(1, MRP_Pass.Reached()), true)
	end

	if self.m_drag then
		local mx = gui.MouseX()
		local dx = mx - self.m_drag.x

		if math.abs(dx) > S(4) then self.m_moved = true end

		self.m_target = math.Clamp(self.m_drag.scroll - dx, 0, max)

		 
		local now = RealTime()

		if now > self.m_drag.t then
			local v = -(mx - self.m_drag.last) / math.max(now - self.m_drag.t, 0.001)
			self.m_vel = Lerp(0.35, self.m_vel, v)
			self.m_drag.last, self.m_drag.t = mx, now
		end
	elseif self.m_vel ~= 0 then
		self.m_target = math.Clamp(self.m_target + self.m_vel * dt, 0, max)
		self.m_vel = self.m_vel * math.exp(-5 * dt)

		if math.abs(self.m_vel) < S(20) then self.m_vel = 0 end
	end

	self.m_scroll = Lerp(math.min(1, dt * 14), self.m_scroll, self.m_target)

	self:SetCursor(self.m_drag and self.m_moved and "sizewe" or (self.m_hover and "hand" or "arrow"))

	self:UpdatePreview()
end

 
local function drawCard(x, y, w, h, reward, state, track, hovered)
	local r = S(MRP.Radius.MD)
	local lit = state == "claimed" or state == "next" or state == "ready"

	MRP.Draw.RoundedBox(x, y, w, h, r, hovered and MRP.Color.SurfaceHover or MRP.Color.Surface)

	 
	 
	if state == "next" then MRP.Draw.Outline(x, y, w, h, r, S(MRP.Stroke.Thin), MRP.Color.Text) end
	if state == "ready" and reward then MRP.Draw.Outline(x, y, w, h, r, S(MRP.Stroke.Thin), tintFor(track)) end

	if not reward then
		local d = S(6)
		MRP.Draw.RoundedBox(x + w * 0.5 - d * 0.5, y + h * 0.5 - d * 0.5, d, d, d * 0.5, MRP.Color.BorderSoft)
		return
	end

	local box = S(46)
	local bx, by = x + (w - box) * 0.5, y + S(12)

	if lit then
		tintTile(bx, by, box, MRP_Pass.RewardIcon(reward), S(22), tintFor(track))
	else
		MRP.Draw.RoundedBox(bx, by, box, box, S(MRP.Radius.MD), MRP.Color.ControlBg)
		MRP.Icon(MRP_Pass.RewardIcon(reward), bx + box * 0.5 - S(11), by + box * 0.5 - S(11), S(22),
			MRP.Color.TextMuted)
	end

	local name = MRP.Truncate(MRP_Pass.RewardName(reward, track), MRP.Font.SmallStrong, w - S(16))

	draw.SimpleText(name, MRP.Font.SmallStrong, x + w * 0.5, y + h - S(50),
		state == "future" and MRP.Color.TextSoft or MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	local kindText = MRP_Pass.RewardKind({ kind = reward.kind, track = track })
	local kindCol = MRP.Color.TextMuted

	if state == "ready" then kindText, kindCol = "Récupérer", tintFor(track) end

	draw.SimpleText(kindText, state == "ready" and MRP.Font.SmallStrong or MRP.Font.Micro, x + w * 0.5,
		y + h - S(27), kindCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	if state == "claimed" then
		local c = S(20)
		local cx, cy = x + w - c - S(8), y + S(8)

		MRP.Draw.RoundedBox(cx, cy, c, c, c * 0.5, MRP.Color.Success)
		MRP.Icon("check", cx + S(4), cy + S(4), c - S(8), MRP.Color.White)
	elseif state == "locked" then
		local c = S(20)
		local cx, cy = x + w - c - S(8), y + S(8)

		MRP.Draw.RoundedBox(cx, cy, c, c, c * 0.5, MRP.Color.ControlBg)
		MRP.Icon("lock", cx + S(4), cy + S(4), c - S(8), MRP.Color.TextMuted)
	end
end

function TRACK:Paint(w, h)
	local cat = MRP_Pass.GetCatalog()
	local radius = S(MRP.Radius.LG)

	MRP.PaintSurface(self, 0, 0, w, h, "sunken", radius)

	if not cat then
		draw.SimpleText("Les paliers de la saison arrivent…", MRP.Font.Body, w * 0.5, h * 0.5,
			MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local n = #cat.tiers
	local colW = S(COL_W)
	local gutter = S(GUTTER)
	local top = S(14)
	local gap = S(6)

	 
	 
	local cardH = math.Clamp((h - S(RAIL_H + FOOT_H) - top * 2) * 0.5, S(96), S(CARD_H))
	local railY = top + cardH + S(RAIL_H) * 0.5
	local vipY = top + cardH + S(RAIL_H)
	local scroll = self.m_scroll
	local mx, my = self:CursorPos()
	local inside = mx >= gutter and mx <= w and my >= 0 and my <= h

	local first = math.max(1, math.floor((scroll) / colW))
	local last = math.min(n, math.ceil((scroll + w - gutter) / colW) + 1)

	self.m_hover = nil

	 
	local railH = S(4)
	local x0 = gutter + colW * 0.5 - scroll
	local x1 = gutter + (n - 0.5) * colW - scroll
	local progress = Me.points / Me.tierPoints
	local px = math.Clamp(gutter + (progress - 0.5) * colW - scroll, x0, x1)

	MRP.Draw.RoundedBox(x0, railY - railH * 0.5, math.max(0, x1 - x0), railH, railH * 0.5, MRP.Color.ControlBg)

	if px > x0 then
		MRP.Draw.RoundedBox(x0, railY - railH * 0.5, px - x0, railH, railH * 0.5, MRP.Color.Text)
	end

	 
	local reached = MRP_Pass.Reached()

	for i = first, last do
		local cx = gutter + (i - 1) * colW - scroll
		local tier = cat.tiers[i] or {}
		local cardW = colW - gap * 2

		for _, track in ipairs(MRP_Pass.Tracks) do
			local y = track == "vip" and vipY or top
			local hovered = inside and mx >= cx + gap and mx <= cx + gap + cardW and my >= y and my <= y + cardH

			if hovered then
				self.m_hover = { index = i, track = track, rect = { x = cx + gap, y = y, w = cardW, h = cardH } }
			end

			drawCard(cx + gap, y, cardW, cardH, tier[track], MRP_Pass.TierState(i, track), track, hovered)
		end

		 
		local b = S(30)
		local bx = cx + colW * 0.5 - b * 0.5

		 
		if i <= reached then
			MRP.Draw.RoundedBox(bx, railY - b * 0.5, b, b, b * 0.5, MRP.Color.Text)
			draw.SimpleText(i, MRP.Font.SmallStrong, bx + b * 0.5, railY, MRP.Color.TextInverse,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			MRP.Draw.RoundedBox(bx, railY - b * 0.5, b, b, b * 0.5, MRP.Color.Elevated)
			draw.SimpleText(i, MRP.Font.SmallStrong, bx + b * 0.5, railY,
				i == reached + 1 and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	 
	 
	MRP.Draw.RoundedBox(0, 0, gutter, h, radius, MRP.Color.Elevated)
	MRP.Draw.RoundedBox(gutter - S(1), S(10), S(1), h - S(20), 0, MRP.Color.BorderSoft)

	local function lane(y, icon, label, col)
		local cy = y + cardH * 0.5

		tintTile(gutter * 0.5 - S(18), cy - S(30), S(36), icon, S(18), col)
		draw.SimpleText(label, MRP.Font.SmallStrong, gutter * 0.5, cy + S(16), MRP.Color.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	lane(top, "star", "Gratuit", tintFor("free"))
	lane(vipY, "vip", "Ultra", tintFor("vip"))

	 
	local focus = self.m_hover
	local text

	if focus then
		local reward = cat.tiers[focus.index] and cat.tiers[focus.index][focus.track]
		local state = MRP_Pass.TierState(focus.index, focus.track)
		local where = focus.track == "vip" and "piste Ultra" or "piste gratuite"

		if reward then
			text = ("Palier %d, %s : %s"):format(focus.index, where, MRP_Pass.RewardName(reward, focus.track))

			if reward.kind ~= "money" and reward.kind ~= "xp" and reward.kind ~= "gold" then
				text = text .. " (" .. string.lower(MRP_Pass.RewardKind({ kind = reward.kind, track = focus.track })) .. ")"
			end

			if state == "claimed" then text = text .. ". Récupéré."
			elseif state == "ready" then text = text .. ". Cliquez pour le récupérer."
			elseif state == "locked" then text = text .. ". Atteint : réservé aux Ultra."
			else
				local missing = focus.index * Me.tierPoints - Me.points
				text = text .. (". Encore %s points."):format(MRP.Number(math.max(missing, 0)))
			end
		else
			text = ("Palier %d, %s : rien à ce palier."):format(focus.index, where)
		end
	else
		text = "Faites glisser la frise, ou utilisez la molette. Les points viennent de l'XP gagnée en jouant et des quêtes."
	end

	draw.SimpleText(MRP.Truncate(text, MRP.Font.Small, w - gutter - S(32)), MRP.Font.Small,
		gutter + S(16), h - S(FOOT_H) * 0.5 - S(4), MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPPassTrack", TRACK, "EditablePanel")

 
 
 

 
 
 
function MRP_Pass.UI.Build(parent)
	MRP_Pass.Ask()

	local header = vgui.Create("MRPPassHeader", parent)
	header:Dock(TOP)
	header:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local vip = vgui.Create("MRPPassVIP", parent)
	vip:Dock(TOP)
	vip:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local track = vgui.Create("MRPPassTrack", parent)
	track:Dock(FILL)

	 
	hook.Add("MRP_Pass.Given", track, function(_, list)
		if IsValid(track) and list[#list] then track:FocusTier(list[#list].index) end
	end)

	return header, vip, track
end

