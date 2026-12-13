-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/cl_wheel.lua







































MRP_Emotes = MRP_Emotes or {}

local Draw = MRP.Draw
local fade = MRP.Fade

local FALLBACK_MODEL = "models/player/group01/male_07.mdl"

 
 
 








local function arcGradient(cx, cy, radius, thickness, from, to, grad)
	return Draw.GradientArc(cx, cy, radius, thickness, from, to, grad)
end

 
 
 

local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)

	self:MakePopup()

	




	self:SetKeyboardInputEnabled(false)

	self.tab = "gestes"
	self.page = 1
	self.hover = nil
	self.opened = SysTime()

	




	input.SetCursorPos(ScrW() / 2, ScrH() / 2)

	self:BuildPreview()
end

 
 
 
 
 
 
function PANEL:BuildPreview()
	local size = MRP.S(MRP_Emotes.Metrics.Preview)

	local view = vgui.Create("DModelPanel", self)
	view:SetSize(size, size)
	view:SetMouseInputEnabled(false)

	local ply = LocalPlayer()
	local model = IsValid(ply) and ply:GetModel() or FALLBACK_MODEL

	if not util.IsValidModel(model) then model = FALLBACK_MODEL end

	view:SetModel(model)
	view:SetFOV(38)
	view:SetCamPos(Vector(62, 0, 62))
	view:SetLookAt(Vector(0, 0, 60))
	view:SetAnimated(true)

	 
	 
	view.Paint = function() end

	





	view.LayoutEntity = function(panel, ent)
		panel:RunAnimation()

		local pose = self:HoveredPose()

		if not pose then
			if panel.mrpPose then self:ClearPreview(ent) end
			panel.mrpPose = nil

			return
		end

		





		if MRP_Emotes.IsDance(pose) then
			if panel.mrpPose ~= pose then
				self:ClearPreview(ent)

				panel.mrpPose = pose
				panel.mrpBones = nil

				MRP_Emotes.DanceStart(ent, pose, SysTime(), { sys = true, follow = true })
			end

			return
		end

		if panel.mrpPose ~= pose then
			self:ClearPreview(ent)

			panel.mrpPose = pose
			panel.mrpStart = SysTime()
			panel.mrpBones = {}
			panel.mrpAngles = {}
			panel.mrpBuf = {}

			for i = 1, pose.count do
				panel.mrpBones[i] = ent:LookupBone(pose.bones_[i]) or false
				panel.mrpAngles[i] = Angle(0, 0, 0)
			end
		end

		 
		 
		if pose.loopFrom then
			MRP_Emotes.Sample(pose, SysTime() - panel.mrpStart, panel.mrpBuf)
		else
			local cycle = pose.length + 1.1
			local t = (SysTime() - panel.mrpStart) % cycle

			MRP_Emotes.Sample(pose, math.min(t, pose.length), panel.mrpBuf)
		end

		for i = 1, pose.count do
			local id = panel.mrpBones[i]

			if id then
				local o = (i - 1) * 3
				local ang = panel.mrpAngles[i]

				ang:SetUnpacked(panel.mrpBuf[o + 1], panel.mrpBuf[o + 2],
					panel.mrpBuf[o + 3])

				ent:ManipulateBoneAngles(id, ang)
			end
		end
	end

	self.view = view
end

 
 
 
function PANEL:ClearPreview(ent)
	if IsValid(ent) then MRP_Emotes.DanceRemove(ent) end

	local panel = self.view
	if not (panel and panel.mrpBones and IsValid(ent)) then return end

	local zero = Angle(0, 0, 0)

	for i = 1, #panel.mrpBones do
		local id = panel.mrpBones[i]

		if id then ent:ManipulateBoneAngles(id, zero) end
	end
end

 
 
 
 
 
 
 
 
 

 
function MRP_Emotes.FamilyOf(pose)
	local id = MRP_Emotes.FamilyByCat and MRP_Emotes.FamilyByCat[pose.cat or ""]

	if id then return id end

	return MRP_Emotes.IsDance(pose) and "danses" or "gestes"
end

local function familyDef(id)
	for _, family in ipairs(MRP_Emotes.Families or {}) do
		if family.id == id then return family end
	end
end

 
local function playable(pose)
	if not pose then return false end
	if MRP_Emotes.IsDance(pose) and not MRP_Emotes.DancesEnabled() then return false end

	return MRP_Emotes.HasDance(pose)
end






local lists = {}

local function loadList(key, max)
	if lists[key] then return lists[key] end

	local out, seen = {}, {}

	for i = 1, max do
		local id = MRP.Recall.Get("emotes." .. key .. "." .. i)

		if id and not seen[id] and MRP_Emotes.Find(id) then
			out[#out + 1] = id
			seen[id] = true
		end
	end

	lists[key] = out

	return out
end

local function saveList(key, max)
	local list = lists[key] or {}

	for i = 1, max do MRP.Recall.Set("emotes." .. key .. "." .. i, list[i]) end
end

local function maxFav() return MRP_Emotes.Config.MaxFavorites or 8 end
local function maxRecent() return MRP_Emotes.Config.MaxRecent or 8 end

function MRP_Emotes.Favorites() return loadList("fav", maxFav()) end
function MRP_Emotes.Recents() return loadList("recent", maxRecent()) end

function MRP_Emotes.IsFavorite(pose)
	return pose ~= nil and table.HasValue(MRP_Emotes.Favorites(), pose.id)
end

 
 
 
function MRP_Emotes.ToggleFavorite(pose)
	local list = MRP_Emotes.Favorites()

	for i, id in ipairs(list) do
		if id == pose.id then
			table.remove(list, i)
			saveList("fav", maxFav())

			return false
		end
	end

	if #list >= maxFav() then return nil end

	list[#list + 1] = pose.id
	saveList("fav", maxFav())

	return true
end

 
function MRP_Emotes.PushRecent(pose)
	local list = MRP_Emotes.Recents()

	table.RemoveByValue(list, pose.id)
	table.insert(list, 1, pose.id)

	while #list > maxRecent() do list[#list] = nil end

	saveList("recent", maxRecent())
end

 
local function posesOf(tab)
	local out = {}

	if tab == "fav" or tab == "recent" then
		for _, id in ipairs(tab == "fav" and MRP_Emotes.Favorites() or MRP_Emotes.Recents()) do
			local pose = MRP_Emotes.Find(id)

			if playable(pose) then out[#out + 1] = pose end
		end

		return out
	end

	for _, pose in ipairs(MRP_Emotes.Poses or {}) do
		if MRP_Emotes.FamilyOf(pose) == tab and playable(pose) then out[#out + 1] = pose end
	end

	return out
end

 
local function shopReady()
	local shop = MRP_Shop

	return shop ~= nil and isfunction(shop.Open) and (not shop.Enabled or shop.Enabled())
end

 
local function lockedCount()
	local n = 0

	for _, pose in ipairs(MRP_Emotes.Poses or {}) do
		if MRP_Emotes.Sellable(pose) and not MRP_Emotes.HasDance(pose)
			and (not MRP_Emotes.IsDance(pose) or MRP_Emotes.DancesEnabled())
			and (MRP_Emotes.Price(pose, "money") or MRP_Emotes.Price(pose, "gold")) then
			n = n + 1
		end
	end

	return n
end

 
function PANEL:Tabs()
	local frame = FrameNumber()

	if self.m_tabsFrame == frame then return self.m_tabList end

	local tabs = {
		{ id = "fav", name = "Favoris", icon = "star" },
		{ id = "recent", name = "Récentes", icon = "clock" },
	}

	for _, family in ipairs(MRP_Emotes.Families or {}) do
		if #posesOf(family.id) > 0 then
			tabs[#tabs + 1] = { id = family.id, name = family.name, icon = family.icon }
		end
	end

	if shopReady() then
		tabs[#tabs + 1] = { id = "shop", name = "Boutique", icon = "bag", shop = true, count = lockedCount() }
	end

	self.m_tabsFrame, self.m_tabList = frame, tabs

	return tabs
end

 
function PANEL:AllSlots()
	local frame = FrameNumber()

	if self.m_allFrame ~= frame then
		self.m_allFrame, self.m_all = frame, posesOf(self.tab)
	end

	return self.m_all
end

function PANEL:PageCount()
	return math.max(1, math.ceil(#self:AllSlots() / (MRP_Emotes.Config.PageSize or 12)))
end

 
 
 
 
function PANEL:Slots()
	local all = self:AllSlots()
	local pages = self:PageCount()

	if pages <= 1 then return all end

	local size = math.ceil(#all / pages)

	self.page = math.Clamp(self.page or 1, 1, pages)

	local out = {}

	for i = (self.page - 1) * size + 1, math.min(#all, self.page * size) do
		out[#out + 1] = all[i]
	end

	return out
end

 
function PANEL:IsMixed()
	return self.tab == "fav" or self.tab == "recent"
end

function PANEL:SetTab(id)
	self.m_allFrame = nil

	if id == self.tab then return end

	self.tab = id
	self.page = 1
	self.hover = nil

	MRP_Emotes.LastTab = id
	MRP.Recall.Set("emotes.tab", id)
end

 
function PANEL:HoveredPose()
	return self.hover and self:Slots()[self.hover] or nil
end

function PANEL:Think()
	local slots = self:Slots()
	local count = #slots

	if count == 0 then
		self.hover = nil

		return
	end

	local cx, cy = ScrW() / 2, ScrH() / 2
	local mx, my = input.GetCursorPos()

	local dx, dy = mx - cx, my - cy
	local dist = math.sqrt(dx * dx + dy * dy)

	 
	 
	 
	if dist < MRP.S(MRP_Emotes.Metrics.Dead) or self:TabAt(mx, my) then
		self.hover = nil

		return
	end

	





	local step = 360 / count
	local ang = math.deg(math.atan2(dy, dx)) + 90 + step / 2

	ang = ang % 360

	self.hover = math.floor(ang / step) + 1
end

 
 
 





local function rarityColor(pose)
	local tier = pose.tier

	if tier == "exclusive" then return MRP.Brand.Coral end
	if tier == "populaire" then return MRP.Brand.Peach end
	if tier == "commune" then return MRP.Color.OverlayMuted end
end






local wraps = {}

local function wrap(text, font, width)
	local key = text .. "\0" .. font .. "\0" .. math.floor(width)
	local hit = wraps[key]

	if hit then return hit end

	surface.SetFont(font)

	local out

	if surface.GetTextSize(text) <= width then
		out = { text }
	else
		local words = string.Explode(" ", text)

		if #words < 2 then
			out = { MRP.Truncate(text, font, width) }
		else
			local best, bestW

			for i = 1, #words - 1 do
				local a = table.concat(words, " ", 1, i)
				local b = table.concat(words, " ", i + 1)
				local w = math.max(surface.GetTextSize(a), surface.GetTextSize(b))

				if not bestW or w < bestW then best, bestW = { a, b }, w end
			end

			out = { MRP.Truncate(best[1], font, width), MRP.Truncate(best[2], font, width) }
		end
	end

	wraps[key] = out

	return out
end

function PANEL:Paint(w, h)
	local M = MRP_Emotes.Metrics

	





	local open = math.Clamp((SysTime() - self.opened) / MRP.Duration.Fast, 0, 1)

	






	surface.SetAlphaMultiplier(open)

	local cx = w / 2
	local cy = h / 2 - MRP.S(M.Rise) * (1 - open)

	local inner = MRP.S(M.Inner)
	local outer = MRP.S(M.Outer)
	local thick = outer - inner

	local slots = self:Slots()
	local count = #slots

	if count > 0 then
		local step = 360 / count
		local gap = MRP.S(M.Gap) / outer * 57.3    

		for i = 1, count do
			local mid = -90 + (i - 1) * step
			local from = mid - step / 2 + gap / 2
			local to = mid + step / 2 - gap / 2

			self:PaintSlot(cx, cy, inner, outer, thick, from, to,
				slots[i], i == self.hover)
		end
	else
		 
		 
		Draw.Arc(cx, cy, outer, thick, 0, 360, fade(MRP.Color.OverlayGlass, 0.5))
	end

	self:PaintHub(cx, cy, inner)
	self:PaintTabs(cx, cy, outer)

	surface.SetAlphaMultiplier(1)

	 
	if IsValid(self.view) then
		local size = self.view:GetWide()

		self.view:SetPos(cx - size / 2, cy - size / 2 - MRP.S(14))
		self.view:SetAlpha(open * 255)
	end
end

 
 
 
 
 
function PANEL:PaintSlot(cx, cy, inner, outer, thick, from, to, pose, on)
	local M = MRP_Emotes.Metrics

	local lift = MRP.MotionHover(self, "s" .. pose.id, on, MRP.Speed.Fast)
	local radius = outer + MRP.S(M.Bulge) * lift

	if lift < 0.99 then
		Draw.ArcRaw(cx, cy, radius, thick, from, to,
			fade(MRP.Color.OverlayGlass, 1 - lift * 0.5), 1)
	end

	if lift > 0.01 then
		arcGradient(cx, cy, radius, thick, from, to, MRP.Grad.Action)
	end

	 
	 
	local rarity = rarityColor(pose)

	if rarity and lift < 0.99 then
		Draw.Arc(cx, cy, radius, MRP.S(M.Rarity), from, to, fade(rarity, 1 - lift))
	end

	local mid = math.rad((from + to) / 2)
	local r = radius - thick / 2

	local tx = cx + math.cos(mid) * r
	local ty = cy + math.sin(mid) * r

	local col = MRP.Mix(MRP.Color.OverlaySoft, MRP.Color.TextOnBrand, lift)

	 
	 
	if self.tab ~= "fav" and MRP_Emotes.IsFavorite(pose) then
		local s = MRP.S(14)
		local sr = radius - MRP.S(M.Rarity) - MRP.S(14)

		MRP.Icon("star", cx + math.cos(mid) * sr - s / 2, cy + math.sin(mid) * sr - s / 2, s,
			MRP.Mix(MRP.Brand.Peach, MRP.Color.TextOnBrand, lift))
	end

	





	local chord = 2 * r * math.sin(math.rad(to - from) / 2)
	local width = math.max(MRP.S(40), math.min(thick, chord) - MRP.S(14))

	local font = MRP.Font.Title
	local lines = wrap(pose.name or "", font, width)
	local lineH = draw.GetFontHeight(font) * 0.92

	local iconS = self:IsMixed() and MRP.S(18) or 0
	local iconGap = iconS > 0 and MRP.S(4) or 0
	local total = #lines * lineH + iconS + iconGap
	local y = ty - total / 2

	if iconS > 0 then
		local family = familyDef(MRP_Emotes.FamilyOf(pose))

		if family then
			MRP.Icon(family.icon, tx - iconS / 2, y, iconS,
				MRP.Mix(MRP.Color.OverlayMuted, MRP.Color.TextOnBrand, lift))
		end

		y = y + iconS + iconGap
	end

	for i, line in ipairs(lines) do
		Draw.Text(line, font, tx, y + (i - 0.5) * lineH, col,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
 
function PANEL:PaintHub(cx, cy, inner)
	Draw.Circle(cx, cy, inner, fade(MRP.Color.OverlayBg, 0.92))

	local pose = self:HoveredPose()
	local playing = MRP_Emotes.Playing[LocalPlayer()]

	local label, tone, sub, subTone

	if pose then
		label, tone = pose.name, MRP.Color.OverlayText

		local tier = MRP_Emotes.Tiers[pose.tier or ""]

		if tier then sub, subTone = tier.name, rarityColor(pose) or MRP.Color.OverlayMuted end
	elseif playing and not playing.stop then
		label, tone = "Arrêter", MRP.Color.Danger
	elseif #self:AllSlots() == 0 and self.tab == "fav" then
		label, tone = "Aucun favori", MRP.Color.OverlayMuted
	elseif #self:AllSlots() == 0 and self.tab == "recent" then
		label, tone = "Rien de récent", MRP.Color.OverlayMuted
	else
		label, tone = "Choisir une émote", MRP.Color.OverlayMuted
	end

	local nameY = cy + inner - MRP.S(sub and 44 or 30)

	Draw.Text(MRP.Truncate(label, MRP.Font.H3, inner * 1.7), MRP.Font.H3, cx, nameY,
		tone, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if sub then
		Draw.Text(sub, MRP.Font.SmallStrong, cx, nameY + MRP.S(24), subTone,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
function PANEL:TabAt(mx, my)
	for i, rect in ipairs(self.tabRects or {}) do
		if mx >= rect.x and mx <= rect.x + rect.w and my >= rect.y and my <= rect.y + rect.h then
			return i, rect.tab
		end
	end
end

 
 
 
function PANEL:PaintTabs(cx, cy, outer)
	local M = MRP_Emotes.Metrics
	local tabs = self:Tabs()

	local y = cy + outer + MRP.S(M.Bulge) + MRP.S(MRP.Space.SM)

	 
	local pages = self:PageCount()

	if pages > 1 then
		Draw.Text(("Page %d / %d (molette)"):format(self.page or 1, pages), MRP.Font.Caption,
			cx, y + MRP.S(10), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	y = y + MRP.S(28)

	local h = MRP.S(M.Tabs)
	local pad = MRP.S(MRP.Space.MD)
	local gap = MRP.S(MRP.Space.XS)
	local iconS = MRP.S(18)
	local iconGap = MRP.S(MRP.Space.XS)
	local font = MRP.Font.SmallStrong

	 
	 
	local widths, total = {}, 0

	for i, tab in ipairs(tabs) do
		local wdt = MRP.TextWidth(tab.name, font) + pad * 2 + iconS + iconGap

		if tab.count and tab.count > 0 then
			wdt = wdt + iconGap + math.max(h * 0.55, MRP.TextWidth(tostring(tab.count), MRP.Font.Micro) + MRP.S(10))
		end

		widths[i] = wdt
		total = total + wdt + (i > 1 and gap or 0)
	end

	local mx, my = input.GetCursorPos()
	local x = cx - total / 2

	self.tabRects = {}

	for i, tab in ipairs(tabs) do
		local wdt = widths[i]
		local on = tab.id == self.tab
		local over = mx >= x and mx <= x + wdt and my >= y and my <= y + h

		local lift = MRP.Motion(self, "t" .. tab.id, on and 1 or 0, MRP.Speed.Fast)
		local hover = MRP.MotionHover(self, "th" .. tab.id, over and not on, MRP.Speed.Fast)
		local r = MRP.S(MRP.Radius.MD)

		




		Draw.RoundedBox(x, y, wdt, h, r,
			MRP.Mix(MRP.Color.OverlayGlass, MRP.Color.OverlayRaise, math.max(lift, hover * 0.6)))

		if lift > 0.01 then
			Draw.Outline(x, y, wdt, h, r, MRP.S(MRP.Stroke.Thin), fade(MRP.Color.OverlayText, lift))
		end

		local col = MRP.Mix(MRP.Color.OverlaySoft, MRP.Color.OverlayText, math.max(lift, hover))
		local ix = x + pad

		MRP.Icon(tab.icon, ix, y + (h - iconS) / 2, iconS,
			tab.id == "fav" and MRP.Mix(col, MRP.Brand.Peach, 0.7) or col)

		Draw.Text(tab.name, font, ix + iconS + iconGap, y + h / 2, col,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		 
		if tab.count and tab.count > 0 then
			local text = tostring(tab.count)
			local bh = h * 0.55
			local bw = math.max(bh, MRP.TextWidth(text, MRP.Font.Micro) + MRP.S(10))
			local bx = x + wdt - pad - bw

			Draw.RoundedBox(bx, y + (h - bh) / 2, bw, bh, bh / 2, MRP.Brand.Coral)
			Draw.Text(text, MRP.Font.Micro, bx + bw / 2, y + h / 2, MRP.Color.TextOnBrand,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		 
		 
		self.tabRects[i] = { x = x, y = y, w = wdt, h = h, tab = tab }

		x = x + wdt + gap
	end

	 
	local hint

	if self:HoveredPose() then
		hint = MRP_Emotes.IsFavorite(self:HoveredPose()) and "Clic droit : retirer des favoris"
			or "Clic droit : épingler aux favoris"
	elseif self.tab == "fav" and #self:AllSlots() == 0 then
		hint = "Clic droit sur une émote pour l'épingler ici"
	end

	if hint then
		Draw.Text(hint, MRP.Font.Caption, cx, y + h + MRP.S(MRP.Space.MD), MRP.Color.OverlayMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
 
 

 
 
 
function PANEL:OnMouseWheeled(delta)
	local pages = self:PageCount()

	if pages > 1 then
		self.page = (((self.page or 1) - delta - 1) % pages) + 1
		self.hover = nil

		return MRP.Play("Tab")
	end

	local list = {}

	for _, tab in ipairs(self:Tabs()) do
		if not tab.shop then list[#list + 1] = tab.id end
	end

	if #list < 2 then return end

	local at = 1

	for i, id in ipairs(list) do
		if id == self.tab then at = i end
	end

	self:SetTab(list[((at - delta - 1) % #list) + 1])

	MRP.Play("Tab")
end

function PANEL:OnMousePressed(code)
	local mx, my = input.GetCursorPos()
	local _, tab = self:TabAt(mx, my)

	if code == MOUSE_RIGHT then
		if tab then return end

		local pose = self:HoveredPose()

		 
		if not pose then return MRP_Emotes.Close() end

		local added = MRP_Emotes.ToggleFavorite(pose)

		if added == nil then
			return MRP.Notify and MRP.Notify(("%d favoris au plus : retirez-en un d'abord."):format(maxFav()), "warning")
		end

		self.m_allFrame = nil

		return MRP.Play(added and "Select" or "Close")
	end

	if code ~= MOUSE_LEFT then return end

	if tab then
		if tab.shop then return MRP_Emotes.OpenShop() end

		self:SetTab(tab.id)

		return MRP.Play("Tab")
	end

	MRP_Emotes.Confirm()
end

 
 
 







local function wheel() return MRP_Emotes.Wheel end

 
function MRP_Emotes.IsOpen()
	return IsValid(MRP_Emotes.Wheel)
end

function MRP_Emotes.Open()
	if IsValid(MRP_Emotes.Wheel) then return end
	if not MRP_Emotes.Enabled() then return end

	local ply = LocalPlayer()
	if not (IsValid(ply) and ply:Alive()) then return end

	local panel = vgui.Create("MRPEmoteWheel")

	MRP_Emotes.Wheel = panel

	



	panel.tab = MRP_Emotes.LastTab or MRP.Recall.Get("emotes.tab")
	panel.page = 1

	 
	 
	local known = false

	for _, tab in ipairs(panel:Tabs()) do
		if tab.id == panel.tab and not tab.shop then known = true end
	end

	if not known then
		panel.tab = #MRP_Emotes.Favorites() > 0 and "fav" or "gestes"
	end

	MRP.Play("Open")
end

function MRP_Emotes.Close()
	if not IsValid(MRP_Emotes.Wheel) then return end

	MRP_Emotes.Wheel:Remove()
	MRP_Emotes.Wheel = nil
end

 
 
 
 
 
 
function MRP_Emotes.Confirm()
	local panel = wheel()
	if not IsValid(panel) then return end

	local pose = panel:HoveredPose()
	local index = 0

	 
	 
	if pose and not MRP_Emotes.HasDance(pose) then return MRP_Emotes.OpenShop() end

	if pose then
		index = pose.index

		MRP_Emotes.PushRecent(pose)
	elseif not MRP_Emotes.Playing[LocalPlayer()] then
		 
		return MRP_Emotes.Close()
	end

	





	if MRP_Emotes.GuardAttack then MRP_Emotes.GuardAttack() end

	net.Start("mrp_emotes.Play")
		net.WriteUInt(index, MRP_Emotes.Bits)
	net.SendToServer()

	MRP.Play(index > 0 and "Select" or "Close")

	MRP_Emotes.Close()
end

 
 
 
function MRP_Emotes.OpenShop()
	if MRP_Emotes.GuardAttack then MRP_Emotes.GuardAttack() end

	MRP_Emotes.Close()

	if not (MRP_Shop and MRP_Shop.Open) then return end

	MRP.Play("Open")
	MRP_Shop.Open({ cat = "expression" })
end

function PANEL:OnRemove()
	if IsValid(self.view) and IsValid(self.view.Entity) then
		MRP_Emotes.DanceRemove(self.view.Entity)
	end
end

vgui.Register("MRPEmoteWheel", PANEL, "EditablePanel")






MRP_Emotes.Close()

