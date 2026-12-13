-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_trader.lua















local M = MRP_Miner

local SRC_RAW, SRC_CRUSHED, SRC_INGOT, SRC_GROUND, SRC_INV = 0, 1, 2, 3, 4
local ACT_OFFER, ACT_ACCEPT, ACT_TAKE, ACT_DELIVER, ACT_ABANDON, ACT_REFRESH = 1, 2, 3, 4, 5, 6
local KIND_NAMES = { raw = "minerais bruts", crushed = "concassés", ingot = "lingots" }
local TIER_NAMES = { normal = "Contrat", long = "Contrat long", hard = "Épreuve" }

M.Trader = M.Trader or { log = {}, sel = {} }
local T = M.Trader

local function act(id, write)
	if not IsValid(T.npc) then return end
	net.Start("mrp_miner.TraderAct")
		net.WriteUInt(id, 4)
		net.WriteEntity(T.npc)
		if write then write() end
	net.SendToServer()
end

local function readContract()
	if not net.ReadBool() then return nil end
	return {
		kind = net.ReadString(), ore = net.ReadUInt(3), qty = net.ReadUInt(16), done = net.ReadUInt(16),
		tier = net.ReadString(), money = net.ReadUInt(32), xp = net.ReadUInt(32), gold = net.ReadUInt(32),
		point = net.ReadBool(),
	}
end

 
 
 

local SOURCES = {
	{ src = SRC_INV,     kind = "ingot",   label = "Lingots de l'inventaire" },
	{ src = SRC_INGOT,   kind = "ingot",   label = "Lingots du sac" },
	{ src = SRC_GROUND,  kind = "ingot",   label = "Posés devant lui (lingots, caisses)" },
	{ src = SRC_CRUSHED, kind = "crushed", label = "Concassé" },
	{ src = SRC_RAW,     kind = "raw",     label = "Minerai brut" },
}

local function stock(src, ore)
	if src == SRC_GROUND then return T.ground and T.ground[ore] or 0 end
	if src == SRC_INV then return T.inv and T.inv[ore] or 0 end
	local kind = ({ [SRC_RAW] = "raw", [SRC_CRUSHED] = "crushed", [SRC_INGOT] = "ingot" })[src]
	return M.Bag[kind] and M.Bag[kind][ore] or 0
end

local function selection()
	local out, value, count = {}, 0, 0
	for _, s in ipairs(SOURCES) do
		for i = 1, M.ORES do
			local key = s.src * 10 + i
			local q = math.min(T.sel[key] or 0, stock(s.src, i))
			if q > 0 then
				out[#out + 1] = { src = s.src, ore = i, qty = q }
				value = value + M.SellPrice(LocalPlayer(), s.kind, i) * q
				count = count + q
			end
		end
	end
	return out, value, count
end

 
 
 

local function bubble(parent, text, mine)
	local b = parent:Add("Panel")
	b:Dock(TOP)
	b:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	b.lines = {}
	function b:PerformLayout(w)
		local maxW = w * 0.78 - MRP.S(24)
		self.lines = MRP.WrapText(text, MRP.Font.Body, maxW)
		local lh = draw.GetFontHeight(MRP.Font.Body)
		local tw = 0
		surface.SetFont(MRP.Font.Body)
		for _, l in ipairs(self.lines) do tw = math.max(tw, surface.GetTextSize(l)) end
		self.bw = tw + MRP.S(24)
		self:SetTall(#self.lines * lh + MRP.S(18))
	end
	function b:Paint(w, h)
		local C = MRP.Color
		local x = mine and (w - self.bw) or 0
		MRP.Draw.RoundedBox(x, 0, self.bw, h, MRP.Radius.LG, mine and C.PrimarySoft or C.Sunken)
		local lh = draw.GetFontHeight(MRP.Font.Body)
		for k, l in ipairs(self.lines) do
			MRP.Draw.Text(l, MRP.Font.Body, x + MRP.S(12), MRP.S(9) + (k - 1) * lh, C.Text)
		end
	end
	return b
end

 
 
 

local Pages = {}

function Pages.sell(page)
	local left = vgui.Create("MRPPanel", page)
	left:Dock(LEFT)
	 
	left.Think = function(self)
		local w = math.floor(page:GetWide() * 0.52)
		if w > 0 and self:GetWide() ~= w then self:SetWide(w) end
	end
	left:DockMargin(0, 0, MRP.Space.MD, 0)
	left:SetVariant("elevated")
	left:SetPadding(MRP.Space.MD)

	local title = vgui.Create("MRPLabel", left)
	title:Dock(TOP)
	title:SetRole("H3")
	title:SetText("Votre marchandise")

	local total = vgui.Create("MRPLabel", left)
	total:Dock(BOTTOM)
	total:DockMargin(0, MRP.Space.SM, 0, 0)
	total:SetRole("BodyStrong")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(0, MRP.Space.SM, 0, 0)

	local function refreshTotal()
		local _, value, count = selection()
		total:SetText(count > 0 and ("%d pièce%s choisie%s, valeur au cours : %s"):format(count, count > 1 and "s" or "", count > 1 and "s" or "", MRP.Money(math.floor(value))) or "Choisissez ce que vous vendez.")
		if T.onSelection then T.onSelection() end
	end

	local any = false
	for _, s in ipairs(SOURCES) do
		for i, o in ipairs(M.Ores) do
			local have = stock(s.src, i)
			if have > 0 then
				any = true
				local key = s.src * 10 + i
				T.sel[key] = math.min(T.sel[key] or 0, have)

				local row = list:Add("Panel")
				row:Dock(TOP)
				row:SetTall(MRP.S(58))
				row:DockMargin(0, 0, 0, MRP.S(6))
				local ctl
				function row:Paint(w, h)
					local C = MRP.Color
					MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.MD, C.Surface)
					MRP.Draw.Circle(MRP.S(18), h / 2, MRP.S(6), o.color)
					 
					local sx, sy = self:LocalToScreen(0, 0)
					local stop = IsValid(ctl) and ctl:GetX() - MRP.S(8) or w
					render.SetScissorRect(sx, sy, sx + stop, sy + h, true)
					MRP.Draw.Text(("%s - %s"):format(o.name, s.label), MRP.Font.BodyStrong, MRP.S(34), h * 0.34, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(("%d en stock, %s la pièce"):format(stock(s.src, i), MRP.Money(math.floor(M.SellPrice(LocalPlayer(), s.kind, i)))), MRP.Font.Small, MRP.S(34), h * 0.7, C.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					render.SetScissorRect(0, 0, 0, 0, false)
				end

				ctl = vgui.Create("Panel", row)
				ctl:Dock(RIGHT)
				ctl:SetWide(MRP.S(230))
				ctl:DockMargin(0, MRP.S(12), MRP.S(8), MRP.S(12))

				local function btn(label, fn)
					local b = vgui.Create("MRPButton", ctl)
					b:Dock(RIGHT)
					b:DockMargin(MRP.S(4), 0, 0, 0)
					b:SetVariant("ghost")
					b:SetButtonSize("sm")
					b:SetLabel(label)
					b:SizeToLabel()
					b.DoClick = function() fn() refreshTotal() MRP.Play("Click") end
					return b
				end
				btn("Tout", function() T.sel[key] = stock(s.src, i) end)
				btn("+", function() T.sel[key] = math.min(stock(s.src, i), (T.sel[key] or 0) + (input.IsKeyDown(KEY_LSHIFT) and 10 or 1)) end)
				 
				local qty = vgui.Create("MRPTextEntry", ctl)
				qty:Dock(RIGHT)
				qty:SetWide(MRP.S(60))
				qty:DockMargin(MRP.S(4), 0, 0, 0)
				qty:SetRadius(MRP.Radius.SM)
				qty:SetRole("BodyStrong")
				qty:SetNumeric(true)
				qty:SetUpdateOnType(true)
				qty:SelectAllOnFocus(true)
				qty:SetValue(tostring(T.sel[key] or 0))
				qty.OnValueChange = function(_, text)
					local n = math.floor(tonumber(text) or 0)
					T.sel[key] = math.Clamp(n, 0, stock(s.src, i))
					refreshTotal()
				end
				local function settle()
					qty:SetValue(tostring(T.sel[key] or 0))
				end
				qty.OnEnter, qty.OnLoseFocus = settle, settle
				qty.Think = function(self)
					local v = tostring(T.sel[key] or 0)
					if not self:HasFocus() and self:GetValue() ~= v then self:SetValue(v) end
				end
				btn("−", function() T.sel[key] = math.max(0, (T.sel[key] or 0) - (input.IsKeyDown(KEY_LSHIFT) and 10 or 1)) end)
			end
		end
	end
	if not any then
		local empty = list:Add("MRPEmptyState")
		empty:SetIcon("bag")
		empty:SetTitle("Rien à vendre")
		empty:SetDescription("Minez, concassez, fondez : le négociant achète tout. Les lingots posés devant lui comptent aussi.")
		empty:SetTall(MRP.S(220))
	end

	 
	local right = vgui.Create("MRPPanel", page)
	right:Dock(FILL)
	right:SetVariant("elevated")
	right:SetPadding(MRP.Space.MD)

	local controls = vgui.Create("Panel", right)
	controls:Dock(BOTTOM)
	controls:SetTall(MRP.S(118))
	controls:DockMargin(0, MRP.Space.SM, 0, 0)

	local slider = vgui.Create("MRPSlider", controls)
	slider:Dock(TOP)
	slider:SetMin(80)
	slider:SetMax(150)
	slider:SetDecimals(0)
	slider:SetSuffix(" %")
	slider:SetLabel("Votre prix, en % du cours")
	slider:SetValue(T.pct or 108, true)
	slider.OnValueChanged = function(_, v) T.pct = v if T.onSelection then T.onSelection() end end

	local buttons = vgui.Create("MRPRow", controls)
	buttons:Dock(BOTTOM)
	buttons:SetGap(MRP.Space.SM)
	buttons:SetAlign("right")

	local acceptB = buttons:Add("MRPButton")
	acceptB:SetVariant("outline")
	acceptB:SetLabel("Accepter son prix")
	acceptB:SizeToLabel()
	acceptB.DoClick = function()
		if not T.counter or T.counter <= 0 then return end
		T.log[#T.log + 1] = { text = ("D'accord pour %s."):format(MRP.Money(T.counter)), mine = true }
		act(ACT_ACCEPT)
		T.counter = nil
		if T.onLog then T.onLog() end
	end

	local offerB = buttons:Add("MRPButton")
	offerB:SetVariant("primary")
	offerB:SetLabel("Proposer")
	offerB:SizeToLabel()
	offerB.DoClick = function()
		local items, value, count = selection()
		if count <= 0 then return MRP.Play("Warning") end
		local pct = T.pct or 108
		T.log[#T.log + 1] = { text = ("Je vous propose %d pièce%s pour %s."):format(count, count > 1 and "s" or "", MRP.Money(math.floor(value * pct / 100))), mine = true }
		act(ACT_OFFER, function()
			net.WriteUInt(math.min(#items, 31), 5)
			for k = 1, math.min(#items, 31) do
				net.WriteUInt(items[k].src, 3)
				net.WriteUInt(items[k].ore, 3)
				net.WriteUInt(math.min(items[k].qty, 65535), 16)
			end
			net.WriteUInt(math.Clamp(math.Round(pct * 10), 500, 2000), 11)
		end)
		if T.onLog then T.onLog() end
	end

	local priceL = vgui.Create("MRPLabel", controls)
	priceL:Dock(FILL)
	priceL:SetRole("Small")
	priceL:SetColor(MRP.Color.TextMuted)

	T.onSelection = function()
		local _, value, count = selection()
		priceL:SetText(count > 0 and ("Vous demandez %s (cours : %s)."):format(MRP.Money(math.floor(value * (T.pct or 108) / 100)), MRP.Money(math.floor(value))) or "")
		offerB:SetEnabled(count > 0)
	end
	acceptB.Think = function(self)
		local has = T.counter and T.counter > 0
		self:SetEnabled(has == true)
		local label = has and ("Accepter " .. MRP.Money(T.counter)) or "Accepter son prix"
		if self:GetLabel() ~= label then self:SetLabel(label) self:SizeToLabel() buttons:InvalidateLayout() end
	end

	local chat = vgui.Create("MRPScrollPanel", right)
	chat:Dock(FILL)

	T.onLog = function()
		if not IsValid(chat) then return end
		chat:Clear()
		for k = math.max(1, #T.log - 30), #T.log do bubble(chat, T.log[k].text, T.log[k].mine) end
		timer.Simple(0, function()
			if IsValid(chat) and chat.GetVBar and IsValid(chat:GetVBar()) then chat:GetVBar():AnimateTo(1e6, 0.2) end
		end)
	end

	refreshTotal()
	T.onLog()
end

local function contractText(c)
	return ("Livrer %d %s de %s"):format(c.qty, KIND_NAMES[c.kind] or c.kind, string.lower((M.Ores[c.ore] or M.Ores[1]).name))
end

local function rewardText(c)
	local parts = { MRP.Money(c.money) }
	if c.xp > 0 then parts[#parts + 1] = ("%d XP de mineur"):format(c.xp) end
	if c.gold > 0 then parts[#parts + 1] = MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(c.gold) or (c.gold .. " µG") end
	if c.point then parts[#parts + 1] = "1 point de talent" end
	return table.concat(parts, ", ")
end

 
 
function Pages.contracts(page, remote)
	local T = remote or T
	local info = vgui.Create("MRPLabel", page)
	info:Dock(TOP)
	info:SetRole("Small")
	info:SetColor(MRP.Color.TextMuted)
	info:SetWrap(true)
	info:SetAutoHeight(true)
	info:SetText(("Un contrat à la fois, livré en une ou plusieurs fois. Nouvelles propositions dans %s. Points de talent gagnés aux épreuves : %d / %d.%s"):format(
		MRP.Clock(T.refreshIn or 0), T.bonus or 0, M.Int("contract_points"),
		M.MyLevel() >= M.Int("max_level") and " Au niveau maximum, les contrats paient en gold." or ""))

	if T.active then
		local a = T.active
		local card = vgui.Create("MRPPanel", page)
		card:Dock(TOP)
		card:DockMargin(0, MRP.Space.MD, 0, 0)
		card:SetVariant("gradient")
		card:SetPadding(MRP.Space.LG)
		card:SetTall(MRP.S(176))

		local t = vgui.Create("MRPLabel", card)
		t:Dock(TOP)
		t:SetRole("H3")
		t:SetColor(MRP.Color.TextOnBrand)
		t:SetText(("En cours : %s"):format(contractText(a)))
		local r = vgui.Create("MRPLabel", card)
		r:Dock(TOP)
		r:SetColor(MRP.Color.TextOnBrand)
		r:SetText(("%s - récompense : %s"):format(TIER_NAMES[a.tier] or "Contrat", rewardText(a)))

		 
		 
		local foot = vgui.Create("Panel", card)
		foot:Dock(BOTTOM)
		foot:SetTall(MRP.S(48))

		local row = vgui.Create("MRPRow", foot)
		row:Dock(FILL)
		row:SetGap(MRP.Space.SM)
		row:SetAlign("right")

		 
		 
		local bar = vgui.Create("Panel", foot)
		bar:Dock(LEFT)
		bar:DockMargin(0, 0, MRP.Space.LG, 0)
		bar.Think = function(self)
			local w = math.floor(foot:GetWide() * 0.5)
			if w > 0 and self:GetWide() ~= w then self:SetWide(w) end
		end
		local frac = a.qty > 0 and math.Clamp(a.done / a.qty, 0, 1) or 0
		local label = ("%d / %d livrés"):format(a.done, a.qty)
		function bar:Paint(w, h)
			local ink = MRP.Color.TextOnBrand
			local barH = MRP.S(10)
			local lh = draw.GetFontHeight(MRP.Font.SmallStrong)
			local y = math.floor((h - lh - MRP.S(6) - barH) / 2)
			MRP.Draw.Text(label, MRP.Font.SmallStrong, 0, y, ink)
			local by = y + lh + MRP.S(6)
			MRP.Draw.RoundedBox(0, by, w, barH, barH / 2, MRP.Alpha(ink, 50))
			local shown = MRP.Motion(self, "fill", frac, MRP.Speed.Base)
			if w * shown > 1 then MRP.Draw.RoundedBox(0, by, math.max(barH, w * shown), barH, barH / 2, ink) end
		end

		local ab = row:Add("MRPButton")
		ab:SetVariant("ghost")
		ab:SetLabel("Abandonner")
		ab:SizeToLabel()
		ab.armed = 0
		ab.DoClick = function(self)
			if CurTime() < self.armed then
				if remote then M.BureauSend("abandonner") else act(ACT_ABANDON) end
			else self.armed = CurTime() + 3 self:SetLabel("Confirmer l'abandon ?") self:SizeToLabel() row:InvalidateLayout() end
		end
		local dv = row:Add("MRPButton")
		dv:SetVariant("secondary")
		dv:SetIcon("check")
		dv:SetLabel(remote and "À livrer au négociant" or "Livrer ce que j'ai")
		dv:SizeToLabel()
		if remote then dv:SetEnabled(false) else dv.DoClick = function() act(ACT_DELIVER) end end
	end

	local grid = vgui.Create("MRPGrid", page)
	grid:Dock(FILL)
	grid:DockMargin(0, MRP.Space.MD, 0, 0)
	grid:SetColumns(3)
	grid:SetGap(MRP.Space.MD)
	grid:SetRowHeight(250)

	for k, o in ipairs(T.offers or {}) do
		local card = vgui.Create("MRPPanel", grid)
		card:SetVariant(o.tier == "hard" and "outline" or "elevated")
		card:SetPadding(MRP.Space.LG)

		local badge = vgui.Create("MRPBadge", card)
		badge:Dock(TOP)
		badge:SetVariant(o.tier == "hard" and "brand" or (o.tier == "long" and "warning" or "neutral"))
		badge:SetLabel(TIER_NAMES[o.tier] or "Contrat")

		local t = vgui.Create("MRPLabel", card)
		t:Dock(TOP)
		t:DockMargin(0, MRP.Space.SM, 0, 0)
		t:SetRole("BodyStrong")
		t:SetWrap(true)
		t:SetAutoHeight(true)
		t:SetText(contractText(o))

		local r = vgui.Create("MRPLabel", card)
		r:Dock(TOP)
		r:DockMargin(0, MRP.Space.SM, 0, 0)
		r:SetRole("Small")
		r:SetColor(MRP.Color.TextMuted)
		r:SetWrap(true)
		r:SetAutoHeight(true)
		r:SetText("Récompense : " .. rewardText(o) .. (o.tier == "hard" and ". Long et difficile : à réserver aux mineurs aguerris." or "."))

		local b = vgui.Create("MRPButton", card)
		b:Dock(BOTTOM)
		b:SetVariant(o.tier == "hard" and "primary" or "secondary")
		b:SetLabel(T.active and "Un contrat est déjà en cours" or ((T.cooldown or 0) > 0 and "Après un abandon, patientez" or "Accepter ce contrat"))
		b:SetEnabled(not T.active and (T.cooldown or 0) <= 0)
		b.DoClick = function()
			if remote then return M.BureauSend("prendre" .. k) end
			act(ACT_TAKE, function() net.WriteUInt(k, 2) end)
		end
	end
end

function Pages.market(page)
	local list = vgui.Create("MRPScrollPanel", page)
	list:Dock(FILL)
	local head = list:Add("MRPLabel")
	head:Dock(TOP)
	head:SetRole("Small")
	head:SetColor(MRP.Color.TextMuted)
	head:SetText(("Vos prix, talents compris. Le cours change dans %s."):format(MRP.Clock(math.max(0, GetGlobal2Float("mrpMinerMarketEnd", 0) - CurTime()))))
	for i, o in ipairs(M.Ores) do
		local row = list:Add("MRPListItem")
		row:SetCursor("arrow")
		row:SetLabel(("%s : lingot %s, concassé %s, brut %s"):format(o.name,
			MRP.Money(math.floor(M.SellPrice(LocalPlayer(), "ingot", i))), MRP.Money(math.floor(M.SellPrice(LocalPlayer(), "crushed", i))), MRP.Money(math.floor(M.SellPrice(LocalPlayer(), "raw", i)))))
		row:SetMeta(("cours %d %%"):format(math.Round(M.Market(i) * 100)))
	end
end

 
 
 

local function build()
	local f = T.frame
	if not IsValid(f) then return end
	local page = T.page
	page:Clear()
	page:InvalidateLayout(true)
	local tab = T.tabs:GetActiveTab()
	timer.Simple(0, function() if IsValid(page) and Pages[tab] then Pages[tab](page) end end)
end

local function open()
	if IsValid(T.frame) then return build() end

	T.log, T.counter = {}, nil

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Négociant en métaux")
	f:SetSubtitle("Vente négociée et contrats")
	f:SetVeil(false)
	f:SetResponsiveSize(0.62, 0.78, 1040, 680, 1420, 940)
	f:Open()
	T.frame = f

	local tabs = vgui.Create("MRPTabs", f.Body)
	tabs:Dock(TOP)
	tabs:DockMargin(0, 0, 0, MRP.Space.MD)
	tabs:AddTab("sell", "Vendre", "money")
	tabs:AddTab("contracts", "Contrats", "license")
	tabs:AddTab("market", "Cours", "gauge")
	tabs.OnTabChanged = function() build() end
	T.tabs = tabs

	local page = vgui.Create("Panel", f.Body)
	page:Dock(FILL)
	T.page = page

	hook.Add("MRP_Miner.BagChanged", f, function() if tabs:GetActiveTab() == "sell" then build() end end)
	f.Think = function()
		if not IsValid(T.npc) or LocalPlayer():GetPos():DistToSqr(T.npc:GetPos()) > 300 * 300 then f:Close() end
		 
		if M.JobOnly() and not M.IsMiner(LocalPlayer()) then f:Close() end
	end
	f.OnClose = function() hook.Remove("MRP_Miner.BagChanged", f) T.onLog, T.onSelection = nil, nil end

	build()
end

net.Receive("mrp_miner.Trader", function()
	local op = net.ReadUInt(2)

	if op == 1 then
		local text = MRP.Net.ReadString(200)
		local counter = net.ReadUInt(32)
		local final = net.ReadBool()
		T.log[#T.log + 1] = { text = text, mine = false }
		T.counter = counter > 0 and counter or nil
		T.final = final
		if T.onLog then T.onLog() end
		return
	end

	T.npc = net.ReadEntity()
	T.ground = {}
	for i = 1, M.ORES do T.ground[i] = net.ReadUInt(10) end
	T.inv = {}
	for i = 1, M.ORES do T.inv[i] = net.ReadUInt(16) end
	T.offers = {}
	for k = 1, net.ReadUInt(2) do T.offers[k] = readContract() end
	T.active = readContract()
	T.cooldown = net.ReadUInt(16)
	T.refreshIn = net.ReadUInt(16)
	T.bonus = net.ReadUInt(8)

	if op == 0 then open() elseif IsValid(T.frame) then build() end
end)

 
 
 
 
 
 
 

M.Contrats = M.Contrats or nil

function M.BureauSend(id)
	net.Start("mrp_metiers.Bureau")
		MRP.Net.WriteString("action", 16)
		MRP.Net.WriteString("mineur", 32)
		MRP.Net.WriteString(id, 48)
	net.SendToServer()
end

net.Receive("mrp_miner.Contrats", function()
	local d = { offers = {} }
	for k = 1, net.ReadUInt(2) do d.offers[k] = readContract() end
	d.active = readContract()
	d.cooldown = net.ReadUInt(16)
	d.refreshIn = net.ReadUInt(16)
	d.bonus = net.ReadUInt(8)
	M.Contrats = d
	hook.Run("MRP_Miner.ContratsChanged", d)
end)

local function buildContrats(body)
	local holder = vgui.Create("Panel", body)
	holder:Dock(FILL)
	local function fill()
		if not IsValid(holder) then return end
		holder:Clear()
		if not M.Contrats then
			local e = vgui.Create("MRPEmptyState", holder)
			e:Dock(FILL)
			e:SetIcon("briefcase")
			e:SetTitle("Chargement des contrats")
			return
		end
		Pages.contracts(holder, M.Contrats)
	end
	fill()
	hook.Add("MRP_Miner.ContratsChanged", holder, fill)
	M.BureauSend("contrats")
end

local function attachBureauTabs()
	local MM = MRP.Metiers
	if not (MM and MM.Bureau) then return end
	MM.Bureau("mineur", {
		actions = {
			{ id = "talents", label = "Arbre des talents", icon = "star",
			  enabled = function() return M.Bool("talents", true) end,
			  why = function() return "Les talents sont fermés sur ce serveur." end,
			  client = function() M.OpenTalents() end },
			{ id = "sac", label = "Mon sac de minerai", icon = "bag",
			  client = function() M.OpenBag() end },
		},
		onglets = {
			{ id = "contrats", label = "Contrats", icon = "briefcase", build = buildContrats,
			  onShow = function() M.BureauSend("contrats") end },
		},
	})
end

hook.Add("Initialize", "MRP_Miner.BureauOnglets", attachBureauTabs)
attachBureauTabs()

