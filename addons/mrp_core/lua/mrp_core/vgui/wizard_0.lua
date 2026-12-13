-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/wizard.lua

































 
 
 
 
 
 
 
 

local function layoutFooter(footer, w, h)
	local wiz = footer:GetParent()
	if not IsValid(wiz) or not IsValid(wiz.Next) then return end

	local gap = MRP.S(MRP.Space.SM)
	local right = w

	wiz.Next:SetPos(right - wiz.Next:GetWide(), (h - wiz.Next:GetTall()) / 2)
	right = right - wiz.Next:GetWide()

	if wiz.Back:IsVisible() then
		right = right - gap
		wiz.Back:SetPos(right - wiz.Back:GetWide(), (h - wiz.Back:GetTall()) / 2)
		right = right - wiz.Back:GetWide()
	end

	if wiz.Skip:IsVisible() then
		right = right - gap
		wiz.Skip:SetPos(right - wiz.Skip:GetWide(), (h - wiz.Skip:GetTall()) / 2)
		right = right - wiz.Skip:GetWide()
	end

	local left = 0

	 
	 
	if wiz.OptOut:IsVisible() then
		local wide = math.min(wiz.OptOut:ContentWidth(), math.max(0, right - gap * 2))

		wiz.OptOut:SetWide(wide)
		wiz.OptOut:SetPos(0, (h - wiz.OptOut:GetTall()) / 2)
		left = wide + gap
	end

	 
	 
	local room = math.max(0, right - left - gap * 2)
	local width = math.min(MRP.S(300), room)
	local tall = MRP.S(24)

	wiz.Progress:SetVisible(width > MRP.S(80))
	wiz.Progress:SetSize(width, tall)
	wiz.Progress:SetPos(left + gap + (room - width) / 2, (h - tall) / 2)
end

local PANEL = {}

AccessorFunc(PANEL, "m_ratio",       "ImageRatio")
AccessorFunc(PANEL, "m_finishLabel", "FinishLabel")
AccessorFunc(PANEL, "m_nextLabel",   "NextLabel")
AccessorFunc(PANEL, "m_backLabel",   "BackLabel")
AccessorFunc(PANEL, "m_skipLabel",   "SkipLabel")
AccessorFunc(PANEL, "m_optOutLabel", "OptOutLabel")

function PANEL:Init()
	self.m_steps = {}
	self.m_index = 0
	self.m_ratio = 16 / 9
	self.m_optOut = false

	self.m_finishLabel = "Terminer"
	self.m_nextLabel = "Suivant"
	self.m_backLabel = "Précédent"
	self.m_skipLabel = nil
	self.m_optOutLabel = nil

	 
	self.Footer = vgui.Create("Panel", self)
	self.Footer:Dock(BOTTOM)
	self.Footer:SetTall(MRP.S(60))
	self.Footer.Paint = function() end
	self.Footer.PerformLayout = layoutFooter

	self.Progress = vgui.Create("MRPSteps", self.Footer)
	self.Progress.OnStepClicked = function(_, index) self:GoTo(index) end

	self.Back = vgui.Create("MRPButton", self.Footer)
	self.Back:SetVariant("secondary")
	self.Back:SetIcon("chevronleft")
	self.Back:SetLabel(self.m_backLabel)
	self.Back.DoClick = function() self:GoPrevious() end

	self.Next = vgui.Create("MRPButton", self.Footer)
	self.Next:SetIcon("chevronright")
	self.Next:SetIconRight(true)
	self.Next:SetLabel(self.m_nextLabel)
	self.Next.DoClick = function() self:GoNext() end

	self.Skip = vgui.Create("MRPButton", self.Footer)
	self.Skip:SetVariant("ghost")
	self.Skip:SetButtonSize("sm")
	self.Skip:SetVisible(false)
	self.Skip.DoClick = function() self:Skip_() end

	 
	 
	 
	self.OptOut = vgui.Create("MRPCheckBox", self.Footer)
	self.OptOut:SetCompact(true)
	self.OptOut:SetVisible(false)
	self.OptOut.OnChange = function(_, checked) self.m_optOut = checked end

	 
	self.Stage = vgui.Create("Panel", self)
	self.Stage:Dock(FILL)
	self.Stage:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	self.Stage.Paint = function() end

	 
	 
	self.Stage.PerformLayout = function(stage, w, h)
		for _, child in ipairs(stage:GetChildren()) do
			child:SetSize(w, h)
		end
	end
end

 
 
 

 
 
 
function PANEL:SetSteps(steps)
	self.m_steps = steps or {}
	self.m_index = 0

	self.Progress:SetCount(math.max(1, #self.m_steps))
	self.Progress:SetReached(1)

	 
	 
	for _, step in ipairs(self.m_steps) do
		if step.image then MRP.Image(step.image) end
	end

	self:GoTo(1)

	return self
end

function PANEL:AddStep(step)
	self.m_steps[#self.m_steps + 1] = step
	self.Progress:SetCount(#self.m_steps)

	if self.m_index == 0 then self:GoTo(1) end

	return self
end

function PANEL:GetSteps() return self.m_steps end
function PANEL:GetIndex() return self.m_index end
function PANEL:GetStepCount() return #self.m_steps end

 
function PANEL:GetOptOut() return self.m_optOut end

 
function PANEL:SetOptOutLabel(text)
	self.m_optOutLabel = text

	self.OptOut:SetLabel(text or "")
	self.OptOut:SetVisible(text ~= nil)
	self.Footer:InvalidateLayout()

	return self
end

 
function PANEL:SetSkipLabel(text)
	self.m_skipLabel = text

	self.Skip:SetLabel(text or "")
	self.Skip:SizeToLabel()
	self.Skip:SetVisible(text ~= nil)
	self.Footer:InvalidateLayout()

	return self
end

 
 
 

 
 
 
 
 
 
 
local ICON_TILE = 120
local IMAGE_MIN = 180
local MARK = 20
local FADE = 104
 
 
local LEADING = 1.28

local function wrapped(parent, role, text, color)
	local label = parent:Add("MRPLabel")

	label:SetRole(role)
	label:SetWrap(true)
	label:SetAutoHeight(true)
	label:SetText(text or "")
	label:SetColor(color or MRP.Color.Text)
	label:Dock(TOP)

	return label
end

MRP.WrappedLabel = wrapped

 
local function paragraphs(text)
	local out = {}

	text = string.gsub(text or "", "\r", "")

	for _, p in ipairs(string.Explode("\n%s*\n", text, true)) do
		p = string.Trim(p)

		if p ~= "" then out[#out + 1] = p end
	end

	return out
end

 
 
 
local function openZoom(step)
	local f = vgui.Create("MRPFrame")
	f:SetTitle(step.title or "Illustration")
	f:SetSubtitle("Cliquez sur l'image ou appuyez sur Échap pour revenir")
	f:SetSound(false)
	f:SetResponsiveSize(0.86, 0.9, 640, 480, 1800, 1040)
	f:Open()

	local big = vgui.Create("MRPImage", f.Body)
	big:Dock(FILL)
	big:SetFit("contain")
	big:SetRadius(MRP.Radius.LG)
	big:SetURL(step.image)
	big:SetCursor("hand")
	big.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT then f:Close() end
	end

	return f
end

MRP.WizardZoom = openZoom

 
 
 
 
local function textCard(list, step)
	local paras = paragraphs(step.text)

	if not step.caption and not step.title and #paras == 0 then return end

	local pad = MRP.S(MRP.Space.MD)
	local card = list:Add("Panel")
	card:DockPadding(pad, pad, pad, pad)
	card.m_points = {}

	if step.caption then
		local caption = card:Add("MRPSectionTitle")
		caption:Dock(TOP)
		caption:SetText(step.caption)
		caption:SetTall(MRP.S(20))
		caption:DockMargin(0, 0, 0, MRP.S(MRP.Space.XXS))
	end

	if step.title then wrapped(card, "H2", step.title) end

	if #paras > 0 and (step.caption or step.title) then
		local rule = card:Add("MRPDivider")
		rule:Dock(TOP)
		rule:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.SM))
	end

	 
	 
	local marked = #paras > 1

	for i, text in ipairs(paras) do
		local label = wrapped(card, "Body", text, MRP.Color.TextSoft)
		label:SetLeading(LEADING)

		label:DockMargin(marked and MRP.S(MARK) or 0, 0, 0, i < #paras and MRP.S(MRP.Space.SM) or 0)

		if marked then card.m_points[#card.m_points + 1] = label end
	end

	card.Paint = function(s, w, h)
		MRP.PaintSurface(s, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.LG))

		local dot = MRP.S(6)
		local half = MRP.LineHeight("Body", LEADING) / 2

		for _, label in ipairs(s.m_points) do
			if IsValid(label) then
				local _, y = label:GetPos()

				MRP.Draw.RoundedBox(pad + MRP.S(2), y + half - dot / 2, dot, dot, dot / 2, MRP.Color.Accent)
			end
		end
	end

	card.PerformLayout = function(s, w, h)
		local _, top, _, bottom = s:GetDockPadding()
		local total = top + bottom

		for _, child in ipairs(s:GetChildren()) do
			if child:IsVisible() then
				local _, mt, _, mb = child:GetDockMargin()
				total = total + child:GetTall() + mt + mb
			end
		end

		if total ~= h then
			s:SetTall(total)

			local parent = s:GetParent()
			if IsValid(parent) then parent:InvalidateLayout() end
		end
	end

	return card
end

function PANEL:BuildPage(step)
	local page = vgui.Create("Panel", self.Stage)
	page:SetSize(self.Stage:GetWide(), self.Stage:GetTall())
	page.Paint = function() end

	local list = vgui.Create("MRPScrollPanel", page)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	local img

	if step.image or step.icon then
		img = list:Add("MRPImage")
		img:SetIcon(step.icon or "star")
		img:SetRadius(MRP.Radius.LG)

		 
		 
		 
		 
		 
		if step.image then
			img:SetFit(step.fit or "contain")
			img:SetRatio(self.m_ratio)
			img:SetURL(step.image)

			 
			local zoom = vgui.Create("MRPButton", img)
			zoom:SetVariant("secondary")
			zoom:SetButtonSize("sm")
			zoom:SetIcon("search")
			zoom:SetLabel("Agrandir")
			zoom:SizeToLabel()
			zoom:SetVisible(false)
			zoom.DoClick = function() openZoom(step) end

			local baseLayout = img.PerformLayout

			img.PerformLayout = function(s, w, h)
				if baseLayout then baseLayout(s, w, h) end

				local m = MRP.S(MRP.Space.SM)
				zoom:SetPos(s:GetWide() - zoom:GetWide() - m, s:GetTall() - zoom:GetTall() - m)
			end

			img.Think = function(s)
				local ok = s:GetState() == "ok"
				if zoom:IsVisible() ~= ok then zoom:SetVisible(ok) end
			end

			img:SetCursor("hand")
			img.OnMousePressed = function(s, code)
				if code == MOUSE_LEFT and s:GetState() == "ok" then openZoom(step) end
			end
		else
			img:SetFit(step.fit or "cover")
			img:SetTall(MRP.S(ICON_TILE))
		end

		img:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
	end

	textCard(list, step)

	if isfunction(step.build) then step.build(list, step) end

	page.List = list

	 
	 
	 
	 
	 
	local base = MRP.Color.Base
	local fade = vgui.Create("Panel", page)
	fade:SetMouseInputEnabled(false)
	fade:SetKeyboardInputEnabled(false)
	 
	fade.m_grad = { angle = 90, { col = MRP.Alpha(base, 0), pos = 0 }, { col = base, pos = 0.55 }, { col = base, pos = 1 } }
	fade.Paint = function(f, w, h)
		local a = page.m_hint
		if a <= 0.01 then return end

		surface.SetAlphaMultiplier(a)
		MRP.Draw.PaintGradient(0, 0, w, h, f.m_grad)
		surface.SetAlphaMultiplier(1)
	end

	local more = vgui.Create("MRPButton", page)
	more:SetVariant("secondary")
	more:SetButtonSize("sm")
	more:SetIcon("chevrondown")
	more:SetIconRight(true)
	more:SetLabel("Lire la suite")
	more:SizeToLabel()
	more:SetVisible(false)
	more.DoClick = function()
		local bar = list.VBar
		bar:AnimateTo(bar.CanvasSize or 0, MRP.Duration.Base, 0, 0.5)
	end

	page.m_hint = 0

	page.PerformLayout = function(_, w, h)
		local fh = MRP.S(FADE)
		local barW = list.VBar:IsVisible() and list.VBar:GetWide() or 0

		fade:SetPos(0, h - fh)
		fade:SetSize(w - barW, fh)
		more:SetPos((w - more:GetWide()) / 2, h - more:GetTall() - MRP.S(MRP.Space.XS))
	end

	












	local COOL = 3
	local cool, settle = 0, RealTime() + 0.3

	page.Think = function(s)
		if cool > 0 then
			cool = cool - 1
			return
		end

		local over = list:GetCanvas():GetTall() - list:GetTall()

		if img and over > 0 then
			local target = math.max(MRP.S(IMAGE_MIN), img:GetTall() - over)

			if target < img:GetTall() then
				img:SetRatio(nil)
				img:SetTall(target)
				list:InvalidateLayout()

				cool = COOL
				settle = RealTime() + 0.25

				return
			end
		end

		if RealTime() < settle then return end

		local bar = list.VBar
		local size = bar.Enabled and (bar.CanvasSize or 0) or 0
		local below = size > 1 and bar:GetScroll() < size - MRP.S(4)

		s.m_hint = MRP.Approach(s.m_hint, below and 1 or 0, MRP.Speed.Fast)

		local show = s.m_hint > 0.01
		if more:IsVisible() ~= show then more:SetVisible(show) end
		if show then more:SetAlpha(255 * s.m_hint) end
	end

	return page
end

 
 
 

 
function PANEL:OnStep(index, step) end

 
function PANEL:OnFinish(optOut) end

 
function PANEL:OnSkip(optOut) end

function PANEL:Skip_()
	self:OnSkip(self.m_optOut)
end

 
 
 
function PANEL:GoTo(index, instant)
	local count = #self.m_steps
	if count == 0 then return end

	index = math.Clamp(math.floor(index or 1), 1, count)
	if index == self.m_index then return end

	local forward = index > self.m_index
	local previous = self.Page

	self.m_index = index
	self.Page = self:BuildPage(self.m_steps[index])

	self.Progress:SetActive(index)
	self:UpdateFooter()
	self:OnStep(index, self.m_steps[index])

	if not previous or instant then
		if IsValid(previous) then previous:Remove() end

		self.Page:SetPos(0, 0)

		return
	end

	local shift = self.Stage:GetWide() * 0.12
	local direction = forward and 1 or -1

	 
	 
	local page = self.Page

	page:SetPos(direction * shift, 0)
	page:SetAlpha(0)

	MRP.Tween(MRP.Duration.Base, MRP.Ease.OutExpo, function(t)
		if IsValid(page) then
			page:SetPos(direction * shift * (1 - t), 0)
			page:SetAlpha(255 * t)
		end

		if IsValid(previous) then
			previous:SetPos(-direction * shift * t, 0)
			previous:SetAlpha(255 * (1 - t))
		end
	end, function()
		if IsValid(previous) then previous:Remove() end
	end, self)
end

function PANEL:GoNext()
	if self.m_index >= #self.m_steps then
		return self:OnFinish(self.m_optOut)
	end

	self:GoTo(self.m_index + 1)
end

function PANEL:GoPrevious()
	self:GoTo(self.m_index - 1)
end

 
 
 
function PANEL:UpdateFooter()
	local last = self.m_index >= #self.m_steps

	self.Next:SetLabel(last and self.m_finishLabel or self.m_nextLabel)
	self.Next:SetIcon(last and "check" or "chevronright")
	self.Next:SizeToLabel()

	self.Back:SetVisible(self.m_index > 1)
	self.Back:SizeToLabel()

	self.Footer:InvalidateLayout()
end

 
 
 
function PANEL:BindKeys(frame)
	local previous = frame.OnKeyCodePressed

	frame.OnKeyCodePressed = function(win, key)
		if not IsValid(self) then
			return previous and previous(win, key)
		end

		if key == KEY_RIGHT or key == KEY_ENTER or key == KEY_SPACE then
			self:GoNext()
			return true
		end

		if key == KEY_LEFT or key == KEY_BACKSPACE then
			self:GoPrevious()
			return true
		end

		return previous and previous(win, key)
	end

	return self
end

 
 
 

function PANEL:PerformLayout()
	if IsValid(self.Footer) then self.Footer:SetTall(MRP.S(60)) end
end

vgui.Register("MRPWizard", PANEL, "Panel")

