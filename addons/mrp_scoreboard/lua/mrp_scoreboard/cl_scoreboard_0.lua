-- oink.industries
-- lua source: addons/mrp_scoreboard/lua/mrp_scoreboard/cl_scoreboard.lua















local SB = MRP_Scoreboard

local function get(key) return MRP.Settings.Get("mrp_scoreboard", key) end
local function on(key) return MRP.Settings.On("mrp_scoreboard", key) end














SB.Away = SB.Away or { list = {}, byId = {} }







SB.Memo = SB.Memo or { open = {}, collapsed = {}, filter = nil }

local NET_AWAY = SB.Net and SB.Net.Away or "mrp_scoreboard.Away"
local NET_AWAY_ASK = SB.Net and SB.Net.AwayAsk or "mrp_scoreboard.AwayAsk"

local function setAway(list)
	local byId = {}

	for _, entry in ipairs(list) do byId[entry.userid] = entry end

	SB.Away = { list = list, byId = byId }
end

net.Receive(NET_AWAY, function()
	local list = {}

	for i = 1, net.ReadUInt(8) do
		list[i] = {
			userid = net.ReadUInt(16),
			sid64 = MRP.Net.ReadString(20),
			name = MRP.Net.ReadString(128),
			sees = net.ReadBool(),
		}
	end

	setAway(list)
end)

 
 
gameevent.Listen("player_disconnect")

hook.Add("player_disconnect", "mrp_scoreboard.Away", function(data)
	local id = istable(data) and tonumber(data.userid)
	if not id or not SB.Away.byId[id] then return end

	local list = {}

	for _, entry in ipairs(SB.Away.list) do
		if entry.userid ~= id then list[#list + 1] = entry end
	end

	setAway(list)
end)

 
 
 
local function askAway()
	if util.NetworkStringToID(NET_AWAY_ASK) == 0 then return end

	net.Start(NET_AWAY_ASK)
	net.SendToServer()
end

 
local function away()
	if not vgui.GetControlTable("MRPScoreAfk") then return {} end

	return SB.Away.list
end

local function isAway(ply)
	return SB.Away.byId[ply:UserID()] ~= nil
end









local function listed()
	local out = {}

	for _, ply in ipairs(player.GetAll()) do
		if not isAway(ply) and hook.Run("MRP.HidePlayer", ply) ~= true then out[#out + 1] = ply end
	end

	return out
end

local function isListed(ply)
	return not isAway(ply) and hook.Run("MRP.HidePlayer", ply) ~= true
end

 
local function population()
	return #listed() + #away()
end








local function enVille()
	local n = #away()

	for _, ply in ipairs(player.GetAll()) do
		if not isAway(ply) then n = n + 1 end
	end

	return n
end






hook.Add("InitPostEntity", "mrp_scoreboard.FAdmin", function()
	hook.Remove("ScoreboardShow", "FAdmin_scoreboard")
	hook.Remove("ScoreboardHide", "FAdmin_scoreboard")
end)

 
 
 
 
 
 
 
 

local WIDTH_MAX = 880    
local WIDTH_FRAC = 0.54  
local HEADER = 76
local ALL = "__all"

local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)
	self:SetAlpha(0)
	self:AlphaTo(255, MRP.Duration.Base)

	self.m_filter = SB.Memo.filter or ALL

	self.Board = vgui.Create("Panel", self)
	self.Board:SetWide(math.min(ScrW() * WIDTH_FRAC, MRP.S(WIDTH_MAX)))
	self.Board.Paint = function(_, w, h) self:PaintBoard(w, h) end

	self:BuildHeader()
	self:BuildChips()
	self:BuildColumns()
	self:BuildFooter()

	self.List = vgui.Create("MRPScrollPanel", self.Board)
	self.List:Dock(FILL)
	self.List:DockMargin(MRP.S(MRP.Space.LG), 0, MRP.S(MRP.Space.LG), MRP.S(MRP.Space.LG))
	self.List:SetItemSpacing(MRP.Space.XS)
	self.List:SetMemory("mrp_scoreboard")

	





	self.m_rows = {}
	self.m_groups = {}

	self:Sync()

	 
	 
	if MRP.Vif and MRP.Vif.OpenWindow then MRP.Vif.OpenWindow(self.Board) end
end






local MIN_H = 220

function PANEL:WantedBoardHeight(maxH)
	local h = 0

	for _, part in ipairs({ self.Header, self.Chips, self.Columns, self.Footer }) do
		if IsValid(part) and part:IsVisible() then
			local _, top, _, bottom = part:GetDockMargin()

			h = h + part:GetTall() + top + bottom
		end
	end

	local _, top, _, bottom = self.List:GetDockMargin()

	h = h + self.List:GetCanvas():GetTall() + top + bottom

	return math.Clamp(math.ceil(h), math.min(MRP.S(MIN_H), maxH), maxH)
end

function PANEL:PerformLayout(w, h)
	local margin = MRP.S(80)
	local boardH = self:WantedBoardHeight(h - margin * 2)

	self.m_boardH = boardH
	self.Board:SetTall(boardH)
	self.Board:SetPos((w - self.Board:GetWide()) / 2, math.max(margin, (h - boardH) / 2))
end











local BLUR = 3         
local BLUR_PASSES = 2  

function PANEL:Paint()
	local k = self:GetAlpha() / 255

	if k > 0.01 then MRP.Draw.Blur(self, BLUR * k, BLUR_PASSES) end
end

function PANEL:PaintBoard(w, h)
	local r = MRP.S(MRP.Radius.XL)

	 
	 
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Base)

	 
	if MRP.Vif and MRP.Vif.Confetti then MRP.Vif.Confetti(self.Board, w, h) end

	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
	MRP.Draw.Spark(0, 0)
end

 
 
 

function PANEL:BuildHeader()
	local head = vgui.Create("Panel", self.Board)
	head:Dock(TOP)
	head:SetTall(MRP.S(HEADER))
	self.Header = head

	





	head.Paint = function(_, w, h)
		local pad = MRP.S(MRP.Space.XL)
		local lh = math.min(MRP.S(MRP.LogoSize.Menu), h - MRP.S(MRP.Space.LG))
		local x = pad
		local drawn = on("show_logo") and MRP.Logo.DrawWord(x, (h - lh) / 2, lh) or 0

		if drawn > 0 then
			x = x + drawn + MRP.S(MRP.Space.MD)
		else
			MRP.Draw.Text(get("title") or "", MRP.Font.H2, x, h / 2, MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + MRP.TextWidth(get("title") or "", MRP.Font.H2) + MRP.S(MRP.Space.MD)
		end

		local sub = get("subtitle") or ""

		if sub ~= "" then
			MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, math.max(0, (head.m_right or w) - x - MRP.S(MRP.Space.MD))),
				MRP.Font.Small, x, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		MRP.Draw.Box(0, h - MRP.S(1), w, MRP.S(1), MRP.Color.Border)
	end

	





	local stats = vgui.Create("Panel", head)
	stats:SetMouseInputEnabled(false)
	stats:SetTall(MRP.S(46))
	self.Stats = stats

	stats.Items = function()
		local players = enVille()
		local slots = game.MaxPlayers()
		local items = {
			{
				kind = "gauge", value = players, frac = slots > 0 and players / slots or 0,
				big = tostring(players), small = ("sur %d en ville"):format(slots),
			},
		}

		






		local A = MRP_Admin

		if A and isfunction(A.IsOnDuty) then
			local staff = 0

			for _, ply in ipairs(player.GetAll()) do
				if A.IsOnDuty(ply) then staff = staff + 1 end
			end

			items[#items + 1] = {
				kind = "icon", icon = "shield", fill = MRP.Color.Info,
				big = tostring(staff), small = staff > 1 and "staffs en service" or "staff en service",
			}
		end

		




		local P = MRP_Police

		if P and isfunction(P.Effectif) and isfunction(P.EffectifActif) and P.EffectifActif() then
			local cops = P.Effectif(listed())

			items[#items + 1] = {
				kind = "icon", icon = "license", fill = MRP.Color.Warning,
				big = tostring(cops), small = cops > 1 and "policiers en ligne" or "policier en ligne",
			}
		end

		return items
	end

	local DISC = 36

	local function itemWidth(item)
		return MRP.S(DISC) + MRP.S(MRP.Space.SM)
			+ math.max(MRP.TextWidth(item.big, MRP.Font.Title), MRP.TextWidth(item.small, MRP.Font.Micro))
	end

	stats.Measure = function()
		local w = 0

		for i, item in ipairs(stats.Items()) do
			w = w + itemWidth(item) + (i > 1 and MRP.S(MRP.Space.XL) or 0)
		end

		return w
	end

	stats.Paint = function(panel, w, h)
		local x = 0
		local d = MRP.S(DISC)
		local cy = h / 2
		local St = MRP.Sticker

		for i, item in ipairs(panel.Items()) do
			if i > 1 then x = x + MRP.S(MRP.Space.XL) end

			local cx = x + d / 2

			if item.kind == "gauge" then
				local thick = MRP.S(5)
				local shown = MRP.Motion(panel, "gauge", math.Clamp(item.frac, 0, 1), MRP.Speed.Base)

				MRP.Draw.Arc(cx, cy, d / 2, thick, 0, 360, MRP.Color.ControlBg)

				if shown > 0.003 then
					MRP.Draw.GradientArc(cx, cy, d / 2, thick, -90, -90 + 360 * math.max(shown, 0.02), MRP.Grad.Ruban)
				end

				MRP.Icon("users", cx - MRP.S(9), cy - MRP.S(9), MRP.S(18), MRP.Color.Text)
			elseif St and St.Icon then
				St.Icon(item.icon, cx, cy, d - MRP.S(4), item.fill)
			else
				MRP.Draw.Circle(cx, cy, d / 2, item.fill)
				MRP.Icon(item.icon, cx - MRP.S(11), cy - MRP.S(11), MRP.S(22), MRP.Color.TextInverse)
			end

			local tx = x + d + MRP.S(MRP.Space.SM)

			MRP.Draw.Text(item.big, MRP.Font.Title, tx, cy + MRP.S(2), MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(item.small, MRP.Font.Micro, tx, cy + MRP.S(2), MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			x = tx + math.max(MRP.TextWidth(item.big, MRP.Font.Title), MRP.TextWidth(item.small, MRP.Font.Micro))
		end
	end

	head.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.XL)
		local gap = MRP.S(MRP.Space.XL)
		local right = w - pad

		local sw = stats.Measure()

		stats:SetWide(sw)
		stats:SetPos(right - sw, (h - stats:GetTall()) / 2)
		right = right - sw - gap

		head.m_right = right
	end

	 
	head.Think = function(panel)
		local sw = stats.Measure()

		if math.abs(sw - stats:GetWide()) >= 1 then panel:InvalidateLayout() end
	end
end

 
 
 

function PANEL:BuildChips()
	local chips = vgui.Create("Panel", self.Board)
	chips:Dock(TOP)
	chips:SetTall(MRP.S(38))
	chips:DockMargin(MRP.S(MRP.Space.LG), MRP.S(MRP.Space.LG), MRP.S(MRP.Space.LG), MRP.S(MRP.Space.MD))
	chips.PerformLayout = function(panel, w)
		local x = 0
		local gap = MRP.S(MRP.Space.XS)

		for _, chip in ipairs(panel:GetChildren()) do
			chip:SetVisible(x + chip:GetWide() <= w)
			chip:SetPos(x, 0)
			x = x + chip:GetWide() + gap
		end
	end
	self.Chips = chips
end

 
local function chipPaint(panel, w, h)
	local hover = MRP.Motion(panel, "hover", panel:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local on = MRP.Motion(panel, "on", panel.m_active and 1 or 0, MRP.Speed.Fast)

	MRP.Draw.RoundedBox(0, 0, w, h, h / 2, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover))

	if on > 0.01 then
		MRP.Draw.RoundedBox(0, 0, w, h, h / 2, MRP.Alpha(MRP.Color.Text, 255 * on))
	end

	MRP.Draw.Text(panel.m_label, MRP.Font.SmallStrong, w / 2, h / 2,
		MRP.Mix(MRP.Color.TextSoft, MRP.Color.TextInverse, on), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
function PANEL:RefreshChips(wanted)
	self.Chips:Clear()

	local total = population()
	local valid = { [ALL] = true }

	local function add(id, label)
		local chip = vgui.Create("DButton", self.Chips)

		chip:SetText("")
		chip:SetCursor("hand")
		chip:SetTall(self.Chips:GetTall())
		chip:SetWide(MRP.TextWidth(label, MRP.Font.SmallStrong) + MRP.S(MRP.Space.MD) * 2)
		chip.m_label = label
		chip.m_active = self.m_filter == id
		chip.Paint = chipPaint
		chip.DoClick = function()
			if self.m_filter == id then return end

			MRP.Play("Tab")
			self.m_filter = id
			SB.Memo.filter = id
			self:ApplyFilter()
			self:RefreshChips(self.m_wanted)
		end
	end

	add(ALL, ("Tous (%d)"):format(total))

	 
	 
	local grouped = false

	for _, group in ipairs(wanted or {}) do
		if group.title then grouped = true break end
	end

	if self.Chips:IsVisible() ~= grouped then
		self.Chips:SetVisible(grouped)
		self.Board:InvalidateLayout()
		self:InvalidateLayout()
	end

	for _, group in ipairs(wanted or {}) do
		if group.title then
			add(group.key, ("%s (%d)"):format(group.title, #group.players))
			valid[group.key] = true
		end
	end

	 
	if not valid[self.m_filter] then
		self.m_filter = ALL
		self:ApplyFilter()
	end
end

 
function PANEL:ApplyFilter()
	for key, entry in pairs(self.m_groups) do
		if IsValid(entry.panel) then
			entry.panel:SetVisible(self.m_filter == ALL or self.m_filter == key)
		end
	end

	self.List:InvalidateLayout()
end

 
 
 






function PANEL:BuildColumns()
	local bar = vgui.Create("Panel", self.Board)
	bar:Dock(TOP)
	bar:DockMargin(MRP.S(MRP.Space.LG), 0, MRP.S(MRP.Space.LG), MRP.S(MRP.Space.XS))
	bar:SetTall(MRP.S(26))
	self.Columns = bar
	bar.Paint = function(_, w, h)
		local cols = SB.Layout(w)
		local mid = h / 2
		local col = MRP.Color.TextSoft
		local font = MRP.Font.Label

		MRP.Draw.Text("JOUEUR", font, cols.name.x, mid, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if on("show_job") and cols.job then
			MRP.Draw.Text("MÉTIER", font, cols.job.x + cols.job.w / 2, mid,
				col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		if cols.rank then
			MRP.Draw.Text("TAGS", font, cols.rank.x, mid, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		if cols.frags then
			MRP.Draw.Text("K", font, cols.frags.x, mid, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			MRP.Draw.Text("M", font, cols.deaths.x, mid, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		if cols.ping then
			MRP.Draw.Text("PING", font, cols.ping.x, mid, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

 
 
 

function PANEL:BuildFooter()
	local foot = vgui.Create("Panel", self.Board)
	foot:Dock(BOTTOM)
	foot:SetTall(MRP.S(38))
	foot:SetMouseInputEnabled(false)
	self.Footer = foot

	foot.Paint = function(_, w, h)
		local pad = MRP.S(MRP.Space.XL)
		local s = MRP.S(18)
		local text = "Cliquez sur un joueur pour voir ce que vous pouvez faire"

		MRP.Draw.Box(0, 0, w, MRP.S(1), MRP.Color.BorderSoft)
		MRP.Icon("info", pad, (h - s) / 2, s, MRP.Color.TextMuted)
		MRP.Draw.Text(text, MRP.Font.Small, pad + s + MRP.S(MRP.Space.SM), h / 2,
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local sub = get("subtitle") or ""

		if sub == "" then sub = get("title") or "" end

		MRP.Draw.Text(sub, MRP.Font.SmallStrong, w - pad, h / 2, MRP.Color.TextSoft,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
 
 






local function signature()
	local parts = { SB.AdminView() and "admin" or "joueur" }

	for _, ply in ipairs(listed()) do
		parts[#parts + 1] = ("%d:%d"):format(ply:UserID(), ply:Team())
	end

	 
	for _, entry in ipairs(away()) do
		parts[#parts + 1] = ("afk%d:%d:%s"):format(entry.userid, entry.sees and 1 or 0, entry.name)
	end

	table.sort(parts)

	return table.concat(parts, ",")
end























local function awayGroup(titled)
	local list = away()

	if #list == 0 then return nil end

	if titled then
		return { key = "afkcat", title = SB.AFK_LABEL or "AFK Farm", color = MRP.Color.TextDisabled,
			afk = true, players = list }
	end

	return { key = "afk", title = nil, afk = true, players = list }
end

local function plan()
	if not (SB.AdminView() and on("group_jobs") and DarkRP and DarkRP.getCategories) then
		local everyone = {}

		for _, ply in ipairs(listed()) do everyone[#everyone + 1] = ply end

		 
		table.sort(everyone, function(a, b) return a:UserID() < b:UserID() end)

		local groups = { { key = "*", title = nil, players = everyone } }
		local afk = awayGroup(false)

		if afk then groups[#groups + 1] = afk end

		return groups
	end

	local categories = {}

	for index, category in ipairs(DarkRP.getCategories().jobs or {}) do
		categories[#categories + 1] = { index = index, category = category }
	end

	table.sort(categories, function(a, b)
		local sa = a.category.sortOrder or a.index
		local sb = b.category.sortOrder or b.index

		if sa == sb then return a.index < b.index end

		return sa < sb
	end)

	local groups = {}

	for _, entry in ipairs(categories) do
		local category = entry.category
		local players = {}

		for _, job in pairs(category.members or {}) do
			for _, ply in ipairs(team.GetPlayers(job.team)) do
				if isListed(ply) then players[#players + 1] = ply end
			end
		end

		if #players > 0 then
			 
			 
			table.sort(players, function(a, b) return a:UserID() < b:UserID() end)

			groups[#groups + 1] = {
				key = "cat" .. entry.index,
				title = category.name,
				color = category.color,
				players = players,
			}
		end
	end

	local afk = awayGroup(true)

	if afk then groups[#groups + 1] = afk end

	return groups
end






local function rowKey(ply)
	local id = ply:SteamID64()

	if not id or id == "" or id == "NULL" then
		return "uid" .. ply:UserID()
	end

	return id
end













function PANEL:Sync()
	self.m_signature = signature()

	local wanted = plan()
	local seenGroups, seenRows = {}, {}

	for index, group in ipairs(wanted) do
		seenGroups[group.key] = true

		local holder = self:EnsureGroup(group, index)

		for position, ply in ipairs(group.players) do
			 
			 
			local key = group.afk and ("afk:" .. ply.userid) or rowKey(ply)

			seenRows[key] = true

			local row = self.m_rows[key]

			if not IsValid(row) then
				row = holder:Add(group.afk and "MRPScoreAfk" or "MRPScoreRow")
				row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XXS))

				if group.afk then row:SetEntry(ply) else row:SetPlayer(ply) end

				self.m_rows[key] = row

				 
				row.m_memoKey = key
				if row.SetOpen and SB.Memo.open[key] then row:SetOpen(true, true) end

				 
				 
				 
				if MRP.Vif and MRP.Vif.Enter then
					local delay = self.m_synced and 0 or math.min(position * 0.025, 0.2)

					MRP.Vif.Enter(row, { delay = delay, dy = 12 })
				end

			elseif row:GetParent() ~= holder then
				




				row:SetParent(holder)
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XXS))

				holder:InvalidateLayout()
			end

			 
			if group.afk then row:SetEntry(ply) end

			row:SetZPos(position)
		end
	end

	 
	 
	for key, row in pairs(self.m_rows) do
		if not seenRows[key] then
			if IsValid(row) then
				local parent = row:GetParent()

				row:Remove()

				if IsValid(parent) then parent:InvalidateLayout() end
			end

			self.m_rows[key] = nil
		end
	end

	for key, entry in pairs(self.m_groups) do
		if not seenGroups[key] then
			if IsValid(entry.panel) then entry.panel:Remove() end

			self.m_groups[key] = nil
		end
	end
	self.m_wanted = wanted
	self.m_synced = true
	self:RefreshChips(wanted)
	self:ApplyFilter()
	self:InvalidateLayout()
end








function PANEL:EnsureGroup(group, order)
	local entry = self.m_groups[group.key]

	if entry and IsValid(entry.column) then
		entry.panel:SetZPos(order)

		if entry.panel ~= entry.column then
			entry.panel:SetCount(#group.players)
		end

		return entry.column
	end

	 
	 
	if not group.title then
		local column = self.List:Add("MRPColumn")

		column:Dock(TOP)
		column:SetGap(MRP.Space.XXS)
		column:SetZPos(order)

		self.m_groups[group.key] = { panel = column, column = column }

		return column
	end

	local category = self.List:Add("MRPCategory")

	category:Dock(TOP)
	category:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	category:SetTitle(group.title)
	category:SetCount(#group.players)
	category:SetAccent(group.color)
	category:SetZPos(order)

	if SB.Memo.collapsed[group.key] then category:SetExpanded(false, true) end

	category.OnToggled = function(_, expanded)
		SB.Memo.collapsed[group.key] = (not expanded) or nil
	end

	local column = category:Add("MRPColumn")

	column:SetGap(MRP.Space.XXS)

	self.m_groups[group.key] = { panel = category, column = column }

	return column
end








function PANEL:Think()
	 
	 
	 
	local now, count, admin = RealTime(), player.GetCount(), SB.AdminView()

	if now >= (self.m_sigAt or 0) or count ~= self.m_sigCount or admin ~= self.m_sigAdmin then
		self.m_sigAt, self.m_sigCount, self.m_sigAdmin = now + 0.25, count, admin

		if signature() ~= self.m_signature then self:Sync() end
	end

	 
	local want = self:WantedBoardHeight(self:GetTall() - MRP.S(80) * 2)

	if self.m_boardH and math.abs(want - self.m_boardH) >= 1 then self:InvalidateLayout(true) end
end

vgui.Register("MRPScoreboard", PANEL, "EditablePanel")

 
 
 

SB.Panel = SB.Panel or nil

 
local function close()
	gui.EnableScreenClicker(false)

	if IsValid(SB.Panel) then
		SB.Panel:Remove()
		SB.Panel = nil
	end
end






local function fadeOut()
	gui.EnableScreenClicker(false)

	local panel = SB.Panel
	if not IsValid(panel) then return end

	panel.m_closing = true
	panel:SetMouseInputEnabled(false)
	panel:Stop()
	panel:AlphaTo(0, MRP.Duration.Base, 0, function(_, p)
		if IsValid(p) and p.m_closing then
			p:Remove()

			if SB.Panel == p then SB.Panel = nil end
		end
	end)
end

hook.Add("ScoreboardShow", "mrp_scoreboard", function()
	if not on("enabled") then return end

	local old = SB.Panel

	if IsValid(old) and old.m_closing then
		old.m_closing = false
		old:Stop()
		old:SetMouseInputEnabled(true)
		old:AlphaTo(255, MRP.Duration.Base)

		gui.EnableScreenClicker(true)

		return true
	end

	close()

	askAway()

	SB.Panel = vgui.Create("MRPScoreboard")

	gui.EnableScreenClicker(true)

	return true
end)

hook.Add("ScoreboardHide", "mrp_scoreboard", function()
	if not on("enabled") then return end

	fadeOut()

	return true
end)

 
 
close()

