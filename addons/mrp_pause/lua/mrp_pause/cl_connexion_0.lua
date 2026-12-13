-- oink.industries
-- lua source: addons/mrp_pause/lua/mrp_pause/cl_connexion.lua




























local NB = string.char(0xC2, 0xA0)    

local SHOW_AFTER = 5      
local BACK_UNDER = 1      
local BACK_HOLD  = 1.8    
local FADE       = 0.35   
local ARM_DELAY  = 15     

 
local CARD_W   = 680
local PAD      = 36
local ICON_BOX = 36

 
local LH_TIGHT = 1.2
local LH_TEXT  = 1.3

local CAUSES = {
	{ icon = "clock",   title = "Un décrochage",
	  text = "Souvent réglé en quelques secondes" .. NB .. ": restez sur cet écran." },
	{ icon = "refresh", title = "Un redémarrage",
	  text = "Après une mise à jour ou la nuit. Comptez une à deux minutes." },
	{ icon = "warning", title = "Un plantage",
	  text = "Le serveur repart seul en quelques minutes. Reconnectez-vous ensuite." },
}

local function setting(key, fallback)
	if not MRP_Pause.Setting then return fallback end
	return MRP_Pause.Setting(key, fallback)
end

local function timeoutLimit()
	local cv = GetConVar("cl_timeout")
	return cv and cv:GetFloat() or 30
end

local function lh(role, mult) return MRP.LineHeight(role, mult) end

local function caption(text, x, y, col)
	MRP.Draw.Text(MRP.Upper(text), MRP.Font.Label, x, y, col or MRP.Color.TextMuted)
end

 
 
 

local CARD = {}

function CARD:Init()
	self.m_wrap = {}
end

function CARD:Setup(screen)
	self.m_screen = screen

	local function button(variant, icon, label, run, size)
		local b = vgui.Create("MRPButton", self)
		b:SetVariant(variant)
		if icon then b:SetIcon(icon) end
		b:SetLabel(label)
		if size then b:SetButtonSize(size) end
		b:SizeToLabel()
		b.DoClick = function()
			if screen.m_state ~= "lost" then return end
			MRP_Pause.Sound("click")
			run()
		end

		return b
	end

	self.m_reconnect = button("primary", "refresh", "Se reconnecter", function() screen:Reconnect() end, "lg")
	self.m_quit = button("secondary", "logout", "Se déconnecter", function() screen:Quit() end, "lg")

	self.m_address = game.GetIPAddress and game.GetIPAddress() or ""
	if self.m_address == "" or string.StartWith(self.m_address, "loopback") then self.m_address = nil end

	if self.m_address then
		self.m_copy = button("ghost", nil, "Copier", function() self:CopyAddress() end, "sm")
	end

	self.m_links = {}

	local discord = MRP_Pause.Network and MRP_Pause.Network("discord")
	if discord then
		local url = discord.url
		self.m_links[#self.m_links + 1] = button("secondary", discord.icon, discord.label, function() gui.OpenURL(url) end, "sm")
	end

	local site = MRP_Pause.URL and MRP_Pause.URL("site_url")
	if site then
		self.m_links[#self.m_links + 1] = button("secondary", "external", "Site", function() gui.OpenURL(site) end, "sm")
	end
end

function CARD:CopyAddress()
	if not self.m_address then return end

	SetClipboardText(self.m_address)
	self.m_copy:SetLabel("Copiée")
	self.m_copy:SizeToLabel()
	self:InvalidateLayout()

	timer.Simple(2, function()
		if not IsValid(self) or not IsValid(self.m_copy) then return end
		self.m_copy:SetLabel("Copier")
		self.m_copy:SizeToLabel()
		self:InvalidateLayout()
	end)
end

 
function CARD:Measure(w)
	local pad = MRP.S(PAD)
	local inner = w - pad * 2
	local W = self.m_wrap
	local L = {}

	W.sub = MRP.WrapText("Cet écran se ferme tout seul dès que la connexion revient.", MRP.Font.Body, inner)

	local textW = inner - MRP.S(ICON_BOX) - MRP.S(MRP.Space.MD)
	W.causes = {}
	for i, c in ipairs(CAUSES) do W.causes[i] = MRP.WrapText(c.text, MRP.Font.Small, textW) end

	local y = pad

	 
	L.chip = y
	y = y + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.XS)
	L.title = y
	y = y + lh("H1", 1.15) + MRP.S(MRP.Space.XXS)
	L.sub = y
	y = y + #W.sub * lh("Body", LH_TEXT) + MRP.S(MRP.Space.LG)

	 
	local ip = MRP.S(MRP.Space.MD)
	L.gauge = y
	L.gaugeH = ip * 2 + lh("BodyStrong", LH_TIGHT) + MRP.S(MRP.Space.SM) + MRP.S(8)
	y = y + L.gaugeH + MRP.S(MRP.Space.MD)

	 
	L.buttons = y
	y = y + self.m_reconnect:GetTall() + MRP.S(MRP.Space.XL)

	 
	L.rule1 = y
	y = y + MRP.S(MRP.Space.LG)
	L.causesCap = y
	y = y + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.SM)

	L.causes = {}
	for i in ipairs(CAUSES) do
		L.causes[i] = y
		local rowH = math.max(MRP.S(ICON_BOX), lh("BodyStrong", LH_TIGHT) + #W.causes[i] * lh("Small", LH_TEXT))
		y = y + rowH + (i < #CAUSES and MRP.S(MRP.Space.MD) or 0)
	end

	 
	y = y + MRP.S(MRP.Space.LG)
	L.rule2 = y
	y = y + MRP.S(MRP.Space.MD)
	L.foot = y
	L.footH = MRP.S(42)
	y = y + L.footH + pad

	self.m_L = L

	return y
end

 
function CARD:AddressWidth()
	surface.SetFont(MRP.Font.Small)
	local lw = surface.GetTextSize("Adresse")
	surface.SetFont(MRP.Font.BodyStrong)
	local aw = surface.GetTextSize(self.m_address or "")

	return lw + MRP.S(MRP.Space.SM) + aw
end

function CARD:PerformLayout(w, h)
	local L = self.m_L
	if not L then return end

	local pad = MRP.S(PAD)
	local inner = w - pad * 2
	local gap = MRP.S(MRP.Space.SM)

	local bw = math.floor((inner - gap) / 2)
	self.m_reconnect:SetWide(bw)
	self.m_reconnect:SetPos(pad, L.buttons)
	self.m_quit:SetWide(bw)
	self.m_quit:SetPos(pad + bw + gap, L.buttons)

	local fy = L.foot + L.footH / 2

	if self.m_copy then
		self.m_copy:SetPos(pad + self:AddressWidth() + MRP.S(MRP.Space.XS), fy - self.m_copy:GetTall() / 2)
	end

	local x = w - pad
	for i = #self.m_links, 1, -1 do
		local b = self.m_links[i]
		x = x - b:GetWide()
		b:SetPos(x, fy - b:GetTall() / 2)
		x = x - gap
	end
end

function CARD:Paint(w, h)
	local screen = self.m_screen
	if not IsValid(screen) then return end

	 
	if screen.m_state ~= "lost" then return self:PaintBack(w, h) end

	local r = MRP.S(MRP.Radius.XL)
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	local L, W = self.m_L, self.m_wrap
	if not L then return end

	local pad = MRP.S(PAD)
	local inner = w - pad * 2
	local now = RealTime()
	local since = math.floor(screen.m_since)

	 
	local chipH = lh("Label", LH_TIGHT)
	local dotR = MRP.S(5)
	local pulse = (now * 0.8) % 1
	local dx, dy = pad + dotR, L.chip + chipH / 2
	MRP.Draw.Circle(dx, dy, dotR + MRP.S(8) * pulse, MRP.Fade(MRP.Color.Warning, (1 - pulse) * 0.35))
	MRP.Draw.Circle(dx, dy, dotR, MRP.Color.Warning)
	caption("Connexion perdue", pad + dotR * 2 + MRP.S(MRP.Space.SM), L.chip + (chipH - lh("Label", 1)) / 2, MRP.Color.Warning)

	MRP.Draw.Text("Le serveur ne répond plus", MRP.Font.H1, pad, L.title, MRP.Color.Text)

	local y = L.sub
	for _, line in ipairs(W.sub) do
		MRP.Draw.Text(line, MRP.Font.Body, pad, y, MRP.Color.TextMuted)
		y = y + lh("Body", LH_TEXT)
	end

	 
	local ip = MRP.S(MRP.Space.MD)
	MRP.Draw.RoundedBox(pad, L.gauge, inner, L.gaugeH, MRP.S(MRP.Radius.LG), MRP.Color.ControlBg)

	local limit = timeoutLimit()
	local unlimited = limit <= 0 or limit >= 3600
	local left = math.max(0, math.ceil(limit - screen.m_since))

	local gy = L.gauge + ip
	if unlimited then
		MRP.Draw.Text("Sans nouvelles depuis", MRP.Font.BodyStrong, pad + ip, gy, MRP.Color.Text)
		MRP.Draw.Text(since .. " s", MRP.Font.BodyStrong, pad + inner - ip, gy, MRP.Color.Accent, TEXT_ALIGN_RIGHT)
	else
		MRP.Draw.Text("Déconnexion automatique dans", MRP.Font.BodyStrong, pad + ip, gy, MRP.Color.Text)
		MRP.Draw.Text(left .. " s", MRP.Font.BodyStrong, pad + inner - ip, gy, MRP.Color.Accent, TEXT_ALIGN_RIGHT)
	end

	local by = gy + lh("BodyStrong", LH_TIGHT) + MRP.S(MRP.Space.SM)
	local bw, bh = inner - ip * 2, MRP.S(8)
	MRP.Draw.RoundedBox(pad + ip, by, bw, bh, bh / 2, MRP.Color.Surface)
	local frac = unlimited and ((now * 0.25) % 1) or math.Clamp(left / math.max(1, limit), 0, 1)
	if frac > 0 then
		MRP.Draw.RoundedBox(pad + ip, by, math.max(bh, bw * frac), bh, bh / 2, MRP.Color.Accent)
	end

	 
	MRP.Draw.Box(pad, L.rule1, inner, MRP.S(1), MRP.Color.BorderSoft)
	caption("Ce qui se passe sans doute", pad, L.causesCap)

	local is = MRP.S(ICON_BOX)
	local ii = MRP.S(20)
	local tx = pad + is + MRP.S(MRP.Space.MD)
	for i, c in ipairs(CAUSES) do
		local cy = L.causes[i]
		MRP.Draw.RoundedBox(pad, cy, is, is, MRP.S(MRP.Radius.MD), MRP.Color.PrimarySoft)
		MRP.Icon(c.icon, pad + (is - ii) / 2, cy + (is - ii) / 2, ii, MRP.Color.Accent)

		MRP.Draw.Text(c.title, MRP.Font.BodyStrong, tx, cy, MRP.Color.Text)
		local ty = cy + lh("BodyStrong", LH_TIGHT)
		for _, line in ipairs(W.causes[i]) do
			MRP.Draw.Text(line, MRP.Font.Small, tx, ty, MRP.Color.TextMuted)
			ty = ty + lh("Small", LH_TEXT)
		end
	end

	 
	MRP.Draw.Box(pad, L.rule2, inner, MRP.S(1), MRP.Color.BorderSoft)
	local fy = L.foot + L.footH / 2
	if self.m_address then
		surface.SetFont(MRP.Font.Small)
		local lw = surface.GetTextSize("Adresse")
		MRP.Draw.Text("Adresse", MRP.Font.Small, pad, fy, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(self.m_address, MRP.Font.BodyStrong, pad + lw + MRP.S(MRP.Space.SM), fy, MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.Text("Les nouvelles du serveur sont sur le Discord.", MRP.Font.Small, pad, fy, MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

function CARD:PaintBack(w, h)
	local screen = self.m_screen
	local t = RealTime() - screen.m_stateAt
	local k = math.min(1, t / 0.35)
	local ease = 1 - (1 - k) ^ 3

	local cx = w / 2
	local block = MRP.S(96) + MRP.S(MRP.Space.LG) + lh("H1", 1.15) + MRP.S(MRP.Space.XXS) + lh("Body", LH_TEXT)
	local y = (h - block) / 2

	local d = MRP.S(96) * (0.75 + 0.25 * ease)
	MRP.Draw.Circle(cx, y + MRP.S(48), d / 2, MRP.Color.SuccessSoft)
	local is = MRP.S(44) * (0.75 + 0.25 * ease)
	MRP.Icon("check", cx - is / 2, y + MRP.S(48) - is / 2, is, MRP.Color.Success)

	y = y + MRP.S(96) + MRP.S(MRP.Space.LG)
	MRP.Draw.Text("Connexion rétablie", MRP.Font.H1, cx, y, MRP.Color.Text, TEXT_ALIGN_CENTER)
	y = y + lh("H1", 1.15) + MRP.S(MRP.Space.XXS)
	MRP.Draw.Text("Bon retour en ville.", MRP.Font.Body, cx, y, MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPConnexionCarte", CARD, "EditablePanel")

 
 
 

local LOST = {}

function LOST:Init()
	self.m_born = RealTime()
	self.m_since = 0
	self.m_state = "lost"       
	self.m_stateAt = RealTime()
	self.m_preview = false
	self.m_previewT0 = RealTime()

	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:SetAlpha(0)

	self.m_card = vgui.Create("MRPConnexionCarte", self)
	self.m_card:Setup(self)

	if MRP.Vif and MRP.Vif.OpenWindow then MRP.Vif.OpenWindow(self.m_card) end
end

function LOST:SetPreview(on)
	self.m_preview = on and true or false
	self.m_previewT0 = RealTime()

	if on and not IsValid(self.m_close) then
		local b = vgui.Create("MRPButton", self)
		b:SetVariant("ghost")
		b:SetIcon("close")
		b:SetLabel("Fermer l'aperçu")
		b:SetButtonSize("sm")
		b:SizeToLabel()
		b.DoClick = function() self:Restore() end
		self.m_close = b
		self:InvalidateLayout()
	end
end

 
function LOST:Since()
	if self.m_preview then
		 
		local span = math.max(10, math.min(timeoutLimit(), 600) - SHOW_AFTER - 1)
		return SHOW_AFTER + (RealTime() - self.m_previewT0) % span
	end

	local _, since = GetTimeoutInfo()
	return tonumber(since) or 0
end

function LOST:Reconnect()
	if self.m_preview then
		if MRP.Notify then MRP.Notify("Aperçu" .. NB .. ": ce bouton relancerait la connexion.", "info") end
		return self:Restore()
	end

	RunConsoleCommand("retry")
end

function LOST:Quit()
	if self.m_preview then
		if MRP.Notify then MRP.Notify("Aperçu" .. NB .. ": ce bouton ramènerait au menu principal.", "info") end
		return
	end

	RunConsoleCommand("disconnect")
end

 
function LOST:Restore()
	if self.m_state ~= "lost" then return end

	self.m_state = "back"
	self.m_stateAt = RealTime()

	for _, b in ipairs(self.m_card:GetChildren()) do b:SetVisible(false) end
	if IsValid(self.m_close) then self.m_close:SetVisible(false) end

	MRP_Pause.Sound("close")
end

function LOST:Think()
	local now = RealTime()

	if self.m_state == "lost" then
		self.m_since = self:Since()

		if not self.m_preview then
			local timing, since = GetTimeoutInfo()
			if not timing and (tonumber(since) or 0) < BACK_UNDER then self:Restore() end
		end
	elseif self.m_state == "back" and now - self.m_stateAt > BACK_HOLD then
		self.m_state = "closing"
		self.m_stateAt = now
	end

	local a
	if self.m_state == "closing" then
		a = 1 - (now - self.m_stateAt) / FADE
		if a <= 0 then
			self:Remove()
			return
		end
	else
		a = math.min(1, (now - self.m_born) / FADE)
	end

	self:SetAlpha(math.Clamp(a, 0, 1) * 255)

	 
	if self:GetWide() ~= ScrW() or self:GetTall() ~= ScrH() then
		self:SetSize(ScrW(), ScrH())
	end
end

function LOST:PerformLayout(w, h)
	local card = self.m_card
	local cw = math.min(MRP.S(CARD_W), w - MRP.S(32))
	local ch = card:Measure(cw)

	local logo = MRP.S(MRP.LogoSize.Screen)
	local gapLogo = MRP.S(MRP.Space.XL)
	local hintH = MRP.S(MRP.Space.LG) + lh("Micro", LH_TIGHT)
	local total = logo + gapLogo + ch + hintH

	local top = math.max(MRP.S(24), math.floor((h - total) / 2))

	self.m_logoY = top
	card:SetSize(cw, ch)
	card:SetPos(math.floor((w - cw) / 2), top + logo + gapLogo)
	card:InvalidateLayout(true)

	self.m_hintY = top + logo + gapLogo + ch + MRP.S(MRP.Space.LG)

	if IsValid(self.m_close) then
		local m = MRP.S(MRP.Space.XL)
		self.m_close:SetPos(m, h - m - self.m_close:GetTall())
	end
end

function LOST:Paint(w, h)
	MRP.Draw.Ambient(0, 0, w, h)

	local size = MRP.S(MRP.LogoSize.Screen)
	local lw = MRP.Logo.WordWidth and MRP.Logo.WordWidth(size) or 0
	if not MRP.Logo.DrawWord((w - lw) / 2, self.m_logoY or 0, size) then
		MRP.Draw.Text("ModernlyRP", MRP.Font.H1, w / 2, (self.m_logoY or 0) + size / 2, MRP.Color.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function LOST:PaintOver(w, h)
	 
	 
	local card = self.m_card
	if IsValid(card) and self.m_state == "lost" then
		local cx, cy = card:GetPos()
		MRP.Draw.Spark(cx, cy)
	end

	if self.m_state == "lost" and self.m_hintY then
		MRP.Draw.Text("Maj + Échap" .. NB .. ": menu de Garry's Mod", MRP.Font.Micro, w / 2, self.m_hintY,
			MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPConnexionPerdue", LOST, "EditablePanel")

 
 
 

MRP_Pause.Lost = MRP_Pause.Lost or {}
local Lost = MRP_Pause.Lost

local armedAt

local function open(preview)
	if IsValid(Lost.Panel) then
		if preview then Lost.Panel:SetPreview(true) end
		return Lost.Panel
	end

	local p = vgui.Create("MRPConnexionPerdue")
	p:MakePopup()
	p:SetKeyboardInputEnabled(false)    
	if preview then p:SetPreview(true) end

	Lost.Panel = p
	MRP_Pause.Sound("open")

	return p
end

Lost.Open = open

 
function Lost.Preview()
	if IsValid(MRP_Pause.Menu) and MRP_Pause.Menu.Close then MRP_Pause.Menu:Close(true) end
	return open(true)
end

concommand.Add("mrp_connexion_test", function() Lost.Preview() end, nil, "Aperçu de l'écran « Connexion perdue ».")

local nextCheck = 0

hook.Add("Think", "MRP_Pause.Connexion", function()
	if not GetTimeoutInfo then return end

	local now = RealTime()
	if now < nextCheck then return end
	nextCheck = now + 0.25

	if not armedAt then
		if IsValid(LocalPlayer()) then armedAt = now + ARM_DELAY end
		return
	end
	if now < armedAt or IsValid(Lost.Panel) then return end
	if setting("lost_enabled", true) == false then return end

	local timing, since = GetTimeoutInfo()
	if timing and (tonumber(since) or 0) >= SHOW_AFTER then open(false) end
end)

