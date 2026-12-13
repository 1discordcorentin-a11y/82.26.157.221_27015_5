-- oink.industries
-- lua source: addons/mrp_discord/lua/mrp_discord/cl_discord.lua









local D = MRP_Discord

local fenetre = nil
local attenteLien = 0          
local persos = nil             

local function argent(n)
	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or (string.Comma(n) .. " $")
end

 
local function ouvrirCompte()
	if attenteLien > CurTime() then return end
	attenteLien = CurTime() + 5
	net.Start(D.NET_LIEN)
	net.SendToServer()
end

 
 
 

local function nomSteam()
	local sid = LocalPlayer():SteamID64()
	local n = sid and steamworks and steamworks.GetPlayerName and steamworks.GetPlayerName(sid) or ""
	if n == "" or n == "[unknown]" then n = LocalPlayer():Nick() end
	return n
end

local function section(parent, titre)
	local t = parent:Add("MRPSectionTitle")
	t:Dock(TOP)
	t:DockMargin(0, MRP.S(MRP.Space.LG), 0, MRP.S(MRP.Space.XS))
	t:SetText(titre)
	return t
end

local function badge(parent, label, variante)
	local b = parent:Add("MRPBadge")
	b:SetVariant(variante)
	b:SetDot(true)
	b:SetLabel(label)
	b:Dock(LEFT)
	b:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
	return b
end

 
 
 

local function blocProfil(body, lie)
	local p = body:Add("Panel")
	p:Dock(TOP)
	p:SetTall(MRP.S(104))

	local photo = p:Add("MRPAvatar")
	photo:SetSize(MRP.S(104), MRP.S(104))
	photo:Dock(LEFT)
	photo:SetPlayer(LocalPlayer(), 184)
	if lie then photo:SetRingGradient(MRP.Grad.Brand) end

	local droite = p:Add("Panel")
	droite:Dock(FILL)
	droite:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)

	local nom = droite:Add("MRPLabel")
	nom:SetRole("H2")
	nom:SetText(nomSteam())
	nom:Dock(TOP)
	nom:DockMargin(0, MRP.S(18), 0, MRP.S(MRP.Space.SM))
	nom:SetTall(MRP.S(40))

	local puces = droite:Add("Panel")
	puces:Dock(TOP)
	puces:SetTall(MRP.S(30))
	badge(puces, "Steam", "success")
	badge(puces, "Discord", lie and "success" or "neutral")
end

 
local function tuile(parent, titre, detail, lie, poserPhoto)
	local t = parent:Add("MRPPanel")
	t:SetVariant(lie and "elevated" or "outline")

	local photo = poserPhoto(t)
	photo:SetSize(MRP.S(48), MRP.S(48))

	function t:PerformLayout(w, h)
		photo:SetPos(MRP.S(MRP.Space.MD), (h - photo:GetTall()) / 2)
	end
	function t:PaintOver(w, h)
		local x = MRP.S(MRP.Space.MD) + MRP.S(48) + MRP.S(MRP.Space.SM)
		draw.SimpleText(titre, MRP.Font.BodyStrong, x, h / 2 - MRP.S(2), lie and MRP.Color.Text or MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(detail, MRP.Font.Small, x, h / 2 + MRP.S(2), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	return t
end

local function blocComptes(body, lie)
	section(body, "Comptes liés")
	local rang = body:Add("Panel")
	rang:Dock(TOP)
	rang:SetTall(MRP.S(80))

	local steam = tuile(rang, "Steam", nomSteam(), true, function(t)
		local a = t:Add("MRPAvatar")
		a:SetPlayer(LocalPlayer(), 64)
		return a
	end)

	local nom = LocalPlayer():GetNW2String(D.NW_NOM, "")
	local discord = tuile(rang, "Discord", lie and (nom ~= "" and nom or "Lié") or "Pas encore lié", lie, function(t)
		local img = t:Add("MRPImage")
		img:SetRadius(24)
		img:SetFit("cover")
		img:SetIcon("message")
		if lie and persos and persos.avatar ~= "" then img:SetURL(persos.avatar) end
		return img
	end)

	function rang:PerformLayout(w, h)
		local gap = MRP.S(MRP.Space.SM)
		local l = (w - gap) / 2
		steam:SetPos(0, 0) steam:SetSize(l, h)
		discord:SetPos(l + gap, 0) discord:SetSize(w - l - gap, h)
	end
end

 
local function blocRecompense(body)
	local m = D.RewardMoney()
	if m <= 0 then return end
	section(body, "À la liaison")
	local p = body:Add("MRPPanel")
	p:SetVariant("sunken")
	p:Dock(TOP)
	p:SetTall(MRP.S(84))
	function p:PaintOver(w, h)
		local x = MRP.S(MRP.Space.MD)
		draw.SimpleText("+" .. argent(m), MRP.Font.Display, x, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("une seule fois", MRP.Font.Small, w - x, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local construire

local function boutonCompte(body, lie)
	local b = body:Add("MRPButton")
	b:Dock(BOTTOM)
	b:SetVariant(lie and "outline" or "primary")
	b:SetIcon(lie and "user" or "message")
	local libelle = lie and "Ouvrir mon compte" or "Lier mon Discord"
	b:SetLabel(libelle)
	function b:Think()
		local attend = attenteLien > CurTime()
		if self.m_attend ~= attend then
			self.m_attend = attend
			self:SetLabel(attend and "Ouverture…" or libelle)
			self:SetEnabled(not attend)
		end
	end
	function b:DoClick() ouvrirCompte() end
	return b
end

 
 
 

local function nomPerso(id)
	for _, p in ipairs(persos and persos.liste or {}) do
		if p.id == id then return p end
	end
end

local function blocPerso(body)
	section(body, "Montré sur Discord")
	local p = body:Add("MRPPanel")
	p:SetVariant("sunken")
	p:Dock(TOP)
	p:SetTall(MRP.S(72))

	local changer = p:Add("MRPButton")
	changer:SetVariant("secondary")
	changer:SetButtonSize("sm")
	changer:SetLabel("Changer")
	changer:SetWide(MRP.S(130))
	changer:Dock(RIGHT)
	changer:DockMargin(0, MRP.S(18), MRP.S(MRP.Space.MD), MRP.S(18))
	function changer:DoClick()
		if not persos then return end
		local choix = { { label = "Le dernier personnage joué", data = 0, icon = "refresh" } }
		for _, c in ipairs(persos.liste) do
			choix[#choix + 1] = { label = ("%s - niveau %d"):format(c.nom, c.niveau), data = c.id, icon = "user" }
		end
		MRP.Choose("Personnage montré sur Discord", choix, function(_, _, id)
			net.Start(D.NET_CHOIX)
			net.WriteUInt(id or 0, 32)
			net.SendToServer()
		end, { subtitle = "Ton pseudo et ton rôle de niveau sur le Discord suivent ce personnage." })
	end
	function p:Think()
		local reste = persos and math.ceil((persos.libre - CurTime()) / 60) or 0
		changer:SetEnabled(persos ~= nil and #persos.liste > 0 and reste <= 0)
		local libelle = reste > 0 and ("Dans %d min"):format(reste) or "Changer"
		if changer.m_libelle ~= libelle then changer.m_libelle = libelle changer:SetLabel(libelle) end
	end

	function p:PaintOver(w, h)
		local x = MRP.S(MRP.Space.MD)
		local titre, detail = "…", nil
		if persos then
			local c = persos.choix > 0 and nomPerso(persos.choix)
			if c then
				titre, detail = c.nom, ("Niveau %d"):format(c.niveau)
			else
				titre, detail = "Le dernier joué", "Suit le personnage que tu joues"
			end
		end
		draw.SimpleText(titre, MRP.Font.BodyStrong, x, h / 2 - MRP.S(2), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		if detail then draw.SimpleText(detail, MRP.Font.Small, x, h / 2 + MRP.S(2), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
	end
end

construire = function(f)
	f.Body:Clear()
	local lie = D.IsLinked(LocalPlayer())
	f.m_lie = lie
	f.m_avatar = persos and persos.avatar or ""
	blocProfil(f.Body, lie)
	blocComptes(f.Body, lie)
	if lie then blocPerso(f.Body) else blocRecompense(f.Body) end
	boutonCompte(f.Body, lie)
	 
	if lie then
		net.Start(D.NET_PERSOS)
		net.SendToServer()
	end
end

function D.Open()
	if not D.Enabled() then return end
	if IsValid(fenetre) then fenetre:MakePopup() return fenetre end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Mon compte")
	f:SetSubtitle("Steam et Discord, réunis")
	f:SetResponsiveSize(0.3, 0.6, 500, 560, 600, 700)
	f:Open()
	fenetre = f

	construire(f)

	 
	 
	local think = f.Think
	function f:Think(...)
		if think then think(self, ...) end
		if D.IsLinked(LocalPlayer()) ~= self.m_lie then return construire(self) end
		if self.m_lie and persos and persos.avatar ~= self.m_avatar then
			self.m_avatar = persos.avatar
			construire(self)
		end
	end

	return f
end

concommand.Add("mrp_discord", function() D.Open() end)

 
 
 

 
net.Receive(D.NET_LIEN, function()
	local url = net.ReadString()
	attenteLien = 0
	if not string.match(url, "^https?://[%w%.%-:]+/api/compte/jeu%?t=") then return end
	gui.OpenURL(url)
end)

net.Receive(D.NET_PERSOS, function()
	local t = { choix = net.ReadUInt(32), liste = {} }
	t.libre = CurTime() + net.ReadUInt(17)    
	for _ = 1, net.ReadUInt(6) do
		t.liste[#t.liste + 1] = { id = net.ReadUInt(32), nom = net.ReadString(), niveau = net.ReadUInt(16) }
	end
	t.avatar = net.ReadString()    
	if not string.match(t.avatar, "^https://cdn%.discordapp%.com/avatars/") then t.avatar = "" end
	persos = t
end)

 
net.Receive(D.NET_ANNONCE, function()
	local titre, texte = net.ReadString(), net.ReadString()
	MRP.Notify(titre ~= "" and titre or texte, "brand", 10)
	chat.AddText(MRP.Color.Accent, "Annonce : ", MRP.Color.Text, titre ~= "" and texte ~= "" and (titre .. " - " .. texte) or (titre .. texte))
end)

 
 
 
if MRP.Arrivee and MRP.Arrivee.Register then
	MRP.Arrivee.Register("discord", {
		label = "Compte et Discord", order = 30,
		delay = function() return D.OpenDelay() end,
		wanted = function() return D.Enabled() and not D.IsLinked(LocalPlayer()) end,
		open = function() return D.Open() end,
	})
end

net.Receive(D.NET_OUVRIR, function()
	if D.IsLinked(LocalPlayer()) then return end
	if MRP.Arrivee and MRP.Arrivee.Request then return MRP.Arrivee.Request("discord") end
	D.Open()
end)

 
 
 

 
 
local function poserEntree()
	if not MRP_Pause or not MRP_Pause.AddEntry then return end
	local def
	def = MRP_Pause.AddEntry({
		id = "compte", group = "links", order = 55,
		label = "Mon compte", icon = "user", hint = "Ton Steam et ton Discord, réunis sur le site.",
		canSee = function()
			if not D.Enabled() then return false end
			local m = D.RewardMoney()
			def.hint = (not D.IsLinked(LocalPlayer()) and m > 0)
				and ("Lie ton Discord et reçois %s."):format(argent(m))
				or "Ton Steam et ton Discord, réunis sur le site."
			return true
		end,
		run = function() D.Open() end,
	})
end

hook.Add("InitPostEntity", "MRP_Discord.Pause", function() poserEntree() end)
if IsValid(LocalPlayer()) then timer.Simple(0, poserEntree) end

 
 
 

local function booster(ply)
	if MRP.Settings.Get(D.ID, "booster_title") == false or not D.IsBooster(ply) then return end
	return "Booster", MRP.Color.Accent
end

 
 
 
hook.Remove("MRP.PlayerMention", "MRP_Discord.Booster")
hook.Add("MRP.PlayerTags", "MRP_Discord.Booster", function(ply, add)
	local label = booster(ply)
	if label then add(label, "info", "zap", "booste le serveur Discord") end
end)
hook.Add("MRP_Chat.Badge", "MRP_Discord.Booster", booster)

