-- oink.industries
-- lua source: addons/mrp_scoreboard/lua/mrp_scoreboard/cl_row.lua














local SB = MRP_Scoreboard

local function get(key) return MRP.Settings.Get("mrp_scoreboard", key) end
local function on(key) return MRP.Settings.On("mrp_scoreboard", key) end

local AVATAR = 34  

 
 
 










 
 
 
 
local alwaysRaw, alwaysSet, alwaysTeam = nil, {}, {}

function SB.RingAlways(ply)
	if not IsValid(ply) then return false end

	local raw = tostring(MRP.Settings.Get("mrp_scoreboard", "ring_jobs_always") or "")

	if raw ~= alwaysRaw then
		alwaysRaw, alwaysSet, alwaysTeam = raw, {}, {}

		for cmd in string.gmatch(raw, "[^,;%s]+") do alwaysSet[string.lower(cmd)] = true end
	end

	local t = ply:Team()
	local yes = alwaysTeam[t]

	if yes == nil then
		local job = RPExtraTeams and RPExtraTeams[t]
		local cmd = job and job.command

		yes = isstring(cmd) and alwaysSet[string.lower(cmd)] == true
		alwaysTeam[t] = yes
	end

	return yes
end

 
function SB.RingColor(ply, always)
	if SB.AdminView() then
		if MRP.Settings.Get("mrp_scoreboard", "ring_color_staff") ~= false then return MRP.JobColor(ply) end

		return MRP.Color.BorderStrong
	end

	if not IsValid(ply) then return MRP.Color.BorderStrong end

	 
	 
	if always == nil then always = SB.RingAlways(ply) end
	if always then return MRP.JobColor(ply) end

	return MRP.Color.BorderStrong
end

 
 
 
 
 
 
 
 
 
 
 
 
 







function SB.Knows(ply)
	if not MRP_ID or not MRP_ID.Knows or not MRP_ID.Enabled then return true end
	if not MRP_ID.Enabled() then return true end

	return MRP_ID.Knows(ply)
end









function SB.Sees(ply)
	return SB.AdminView() or SB.Knows(ply)
end

 
function SB.UnknownLabel()
	if MRP_ID and MRP_ID.UnknownLabel then return MRP_ID.UnknownLabel() end

	return "Inconnu"
end















function SB.DisplayName(ply)
	if not SB.Knows(ply) then
		if SB.AdminView() and ply.SteamName then return ply:SteamName() end

		return SB.UnknownLabel()
	end

	if on("steam_name") and ply.SteamName then return ply:SteamName() end

	 
	 
	local name = ply:Nick()

	if MRP_ID and MRP_ID.MASKED and name == MRP_ID.MASKED then
		if SB.AdminView() and ply.SteamName then return ply:SteamName() end

		return SB.UnknownLabel()
	end

	return name
end








function SB.Mention(ply)
	





	if not SB.Sees(ply) then return nil end

	local tags = get("tags")

	if istable(tags) then
		local id = string.lower(ply:SteamID() or "")

		for _, row in ipairs(tags) do
			if row.key == id and row.value ~= "" then
				return row.value, MRP.Color.Text
			end
		end
	end

	local ranks = get("ranks")

	if istable(ranks) then
		local group = string.lower(ply:GetUserGroup() or "")

		for _, row in ipairs(ranks) do
			if row.group == group then
				local c = row.color

				return row.label, Color(c.r or 255, c.g or 255, c.b or 255)
			end
		end
	end

	 
	 
	local label, col = hook.Run("MRP.PlayerMention", ply)

	if isstring(label) and label ~= "" then
		return string.sub(label, 1, 24), IsColor(col) and col or MRP.Color.Text
	end

	return nil
end
































 
 
local LEVEL_ICONS = { "muscle", "fire", "100", "crown" }

function SB.Tags(ply)
	local out = {}

	local function add(label, look, icon, desc)
		if not isstring(label) then return end

		label = string.Trim(label)
		if label == "" then return end

		for _, t in ipairs(out) do
			if t.label == label then return end
		end

		out[#out + 1] = {
			label = label,
			look = look or "neutral",
			icon = isstring(icon) and icon or "sparkles",
			desc = isstring(desc) and desc or nil,
		}
	end

	local known = SB.Sees(ply)

	if known then
		




		local tags = get("tags")
		local id = string.lower(ply:SteamID() or "")
		local personal = false

		if istable(tags) then
			for _, row in ipairs(tags) do
				if row.key == id and isstring(row.value) then
					for _, part in ipairs(string.Explode(",", row.value)) do
						local icon, rest = string.match(part, "^%s*:([%w_]+):%s*(.*)$")

						add(rest or part, "info", icon or "trophy", "remis par l'équipe")
						personal = true
					end
				end
			end
		end

		if not personal then
			local label, col = SB.Mention(ply)

			if label then add(label, col, "crown", "rang sur le serveur") end
		end
	end

	if on("tag_ultra") and MRP.IsVIP and MRP.IsVIP(ply) then
		add(MRP.UltraName(), "brand", "gem", "soutient le serveur")
	end

	if on("tag_pionnier") and ply:GetNW2Bool(SB.NW_PIONNIER, false) then
		add("Pionnier", "warning", "comet", "arrivé pendant le premier mois du serveur")
	end

	 
	hook.Run("MRP.PlayerTags", ply, add, known)

	 
	 
	local P = MRP.Playtime
	local seconds = P and P.Get and P.Get(ply) or 0

	if seconds > 0 then
		local hours = seconds / 3600
		local veteran = tonumber(get("veteran_hours")) or 200
		local newbie = tonumber(get("nouveau_hours")) or 3

		if on("tag_veteran") and hours >= veteran then
			add("Vétéran", "neutral", "medal", ("plus de %d h de jeu"):format(veteran))
		elseif on("tag_nouveau") and hours < newbie then
			add("Nouveau", "success", "wave", "vient d'arriver, accueillez-le !")
		end
	end

	if on("tag_level") then
		local level = ply:GetNWInt("mrp_level", 0)
		local reached, index

		for i, step in ipairs(SB.LevelSteps()) do
			if level >= step then reached, index = step, i end
		end

		if reached then
			add("Niveau " .. reached, "neutral",
				LEVEL_ICONS[math.min(index, #LEVEL_ICONS)],
				("a atteint le niveau %d"):format(reached))
		end
	end

	return out
end

 
function SB.TagTip(tag)
	if not tag.desc then return tag.label end

	return tag.label .. " : " .. tag.desc
end

 
local TAG_LOOKS = {
	neutral = "ControlBg",
	brand   = "PrimarySoft",
	success = "SuccessSoft",
	warning = "WarningSoft",
	danger  = "DangerSoft",
	info    = "InfoSoft",
}

local function tagBg(look)
	if IsColor(look) then return ColorAlpha(look, 60) end

	return MRP.Color[TAG_LOOKS[look] or "ControlBg"]
end

 
 
local EMOJI_DIR = "modernlyrp/emoji/"
local emojiMats = {}

local function emoji(name)
	local mat = emojiMats[name]
	if mat ~= nil then return mat or nil end

	if file.Exists("materials/" .. EMOJI_DIR .. name .. ".png", "GAME") then
		mat = Material(EMOJI_DIR .. name .. ".png", "smooth mips")
	end

	emojiMats[name] = mat or false

	if not mat and name ~= "sparkles" then return emoji("sparkles") end

	return mat
end

 
 
 
 
 
 
 
 
 
local TAG_POP = setmetatable({}, { __index = function(t, i) local k = "tagPop" .. i t[i] = k return k end })

local function zoneAt(zones, n)
	local z = zones[n]

	if not z then
		z = {}
		zones[n] = z
	end

	return z
end

function SB.DrawTags(tags, x, mid, width, panel, hovered)
	local size = MRP.S(28)
	local glyph = MRP.S(18)
	local gap = MRP.S(6)
	local right = x + width
	local zones = panel and panel.m_tagZoneBuf or {}
	local n = 0

	if panel then panel.m_tagZoneBuf = zones end

	for i, tag in ipairs(tags) do
		local last = i == #tags
		local limit = last and right or (right - size - gap)

		if x + size > limit then
			 
			 
			local label = "+" .. (#tags - i + 1)

			MRP.Draw.RoundedBox(x, mid - size / 2, size, size, size / 2, MRP.Color.ControlBg)
			MRP.Draw.Text(label, MRP.Font.Micro, x + size / 2, mid, MRP.Color.TextSoft,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			n = n + 1
			local z = zoneAt(zones, n)
			z.x, z.w, z.tags, z.from, z.tag, z.index = x, size, tags, i, nil, nil

			break
		end

		 
		local pushed

		if panel and MRP.Vif and MRP.Vif.PopBegin then
			pushed = MRP.Vif.PopBegin(panel, TAG_POP[i], hovered == i, x + size / 2, mid, 0.22)
		end

		MRP.Draw.RoundedBox(x, mid - size / 2, size, size, size / 2, tagBg(tag.look))

		local mat = emoji(tag.icon)

		if mat then
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(mat)
			surface.DrawTexturedRect(x + (size - glyph) / 2, mid - glyph / 2, glyph, glyph)
		end

		if pushed then MRP.Vif.EndPress(pushed) end

		n = n + 1
		local z = zoneAt(zones, n)
		z.x, z.w, z.tags, z.from, z.tag, z.index = x, size, nil, nil, tag, i

		x = x + size + gap
	end

	for k = #zones, n + 1, -1 do zones[k] = nil end

	return zones
end

 
function SB.ZoneTip(z)
	if z.tag then return SB.TagTip(z.tag) end
	if not z.tags then return nil end

	local names = {}

	for j = z.from, #z.tags do names[#names + 1] = z.tags[j].label end

	return table.concat(names, ", ")
end

 
function SB.Stats(ply)
	local money = ply.getDarkRPVar and ply:getDarkRPVar("money") or nil

	return money, ply:Frags(), ply:Deaths()
end

 
function SB.SeesInfo()
	return on("info_public") or SB.AdminView()
		or MRP.HasAccess(LocalPlayer(), "mrp_scoreboard_info")
end

 
 
 









 
function SB.ShowsJob()
	return SB.AdminView() and on("show_job")
end








local layoutCache = { [true] = {}, [false] = {} }

local function forgetLayout()
	layoutCache = { [true] = {}, [false] = {} }
end

hook.Add("MRP.SettingChanged", "MRP_Scoreboard.Layout", function(addon)
	if addon == "mrp_scoreboard" then forgetLayout() end
end)
hook.Add("OnScreenSizeChanged", "MRP_Scoreboard.Layout", forgetLayout)

local buildLayout

function SB.Layout(w)
	local byWidth = layoutCache[SB.AdminView() == true]
	local out = byWidth[w]

	if not out then
		out = buildLayout(w)
		byWidth[w] = out
	end

	return out
end

function buildLayout(w)
	local pad = MRP.S(MRP.Space.MD)
	local cur = w - pad
	local out = {}

	if on("show_ping") then
		local width = MRP.S(84)  

		cur = cur - width
		out.ping = { x = cur + width / 2, w = width }
	end

	if on("show_kd") then
		local width = MRP.S(48)

		cur = cur - width
		out.deaths = { x = cur + width / 2, w = width }

		cur = cur - width
		out.frags = { x = cur + width / 2, w = width }
	end

	if on("show_rank") then
		local width = MRP.S(300)  

		cur = cur - width
		out.rank = { x = cur, w = width }
	end

	 
	 
	local nameX = pad + MRP.S(AVATAR) + pad

	out.avatar = { x = pad, w = MRP.S(AVATAR) }
	out.name = { x = nameX, w = MRP.S(230) }

	 
	if SB.ShowsJob() then
		local jobX = nameX + out.name.w

		if out.rank then
			 
			 
			 
			 
			 
			local right = out.rank.x + out.rank.w
			local room = math.max(0, right - jobX)
			local jobW = math.min(MRP.S(180), math.floor(room * 0.5))
			local tagX = jobX + jobW + pad

			out.job = { x = jobX, w = jobW }
			out.rank = { x = tagX, w = math.max(0, right - tagX) }
		else
			out.job = { x = jobX, w = math.max(MRP.S(60), cur - jobX - pad) }
		end
	elseif out.rank then
		 
		 
		local tagX = nameX + out.name.w + pad
		local right = out.rank.x + out.rank.w

		if tagX < out.rank.x then
			out.rank = { x = tagX, w = right - tagX }
		end
	end

	return out
end

 
 
 

local ROW_H = 52    
local OPEN_H = 108  

local PANEL = {}

function PANEL:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(MRP.S(ROW_H))

	self.m_open = false

	self.m_avatar = vgui.Create("MRPAvatar", self)
	self.m_avatar:SetSize(MRP.S(AVATAR), MRP.S(AVATAR))

	




	self.Drawer = vgui.Create("Panel", self)
	self.Drawer:SetVisible(false)
	self.Drawer:SetMouseInputEnabled(true)
	self.Drawer.OnMousePressed = function() end
	self.Drawer.Paint = function(_, w, h) self:PaintDrawer(w, h) end
end

function PANEL:SetPlayer(ply)
	self.m_ply = ply
	self.m_tags = nil

	self.m_avatar:SetPlayer(ply)
	self.m_avatar:SetRingColor(SB.RingColor(ply))

	 
	 
	self.m_knew = SB.Sees(ply)

	self:BuildDrawer()

	return self
end

function PANEL:GetPlayer() return self.m_ply end

function PANEL:DoClick()
	self:SetOpen(not self.m_open)
end

 
function PANEL:SetOpen(state, instant)
	if self.m_open == state then return end

	self.m_open = state

	 
	if self.m_memoKey then SB.Memo.open[self.m_memoKey] = state or nil end

	self.Drawer:SetVisible(state)

	if instant then
		self:SetTall(self:WantedHeight())
	else
		self:SizeTo(self:GetWide(), self:WantedHeight(), MRP.Duration.Fast, 0, -1)
	end
end

 
function PANEL:WantedHeight()
	return MRP.S(self.m_open and (ROW_H + OPEN_H) or ROW_H)
end










function PANEL:Think()
	






	local knows = SB.Sees(self.m_ply)

	if knows ~= self.m_knew then
		self.m_knew = knows

		self:BuildDrawer()
	end

	if math.abs(self:GetTall() - self:WantedHeight()) < 1 then return end

	local parent = self:GetParent()

	if IsValid(parent) then parent:InvalidateLayout() end
end

function PANEL:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.MD)

	self.m_avatar:SetPos(pad, (MRP.S(ROW_H) - self.m_avatar:GetTall()) / 2)

	self.Drawer:SetPos(0, MRP.S(ROW_H))
	self.Drawer:SetSize(w, MRP.S(OPEN_H))
end

 
 
 

 
 
 
 
local function pingLook(ping)
	if ping <= 0 then return MRP.Color.TextDisabled, 0 end
	if ping < 90 then return MRP.Color.Success, 4 end
	if ping < 150 then return MRP.Color.Success, 3 end
	if ping < 240 then return MRP.Color.Warning, 2 end

	return MRP.Color.Danger, 1
end






local function drawPing(x, y, height, bars, col)
	local bar = MRP.S(3)
	local gap = MRP.S(2)
	local left = x - (bar * 4 + gap * 3) / 2

	for i = 1, 4 do
		local h = height * (0.3 + 0.7 * (i - 1) / 3)

		MRP.Draw.RoundedBox(left + (i - 1) * (bar + gap), y + height - h, bar, h,
			MRP.S(1), i <= bars and col or MRP.Alpha(MRP.Color.TextDisabled, 70))
	end
end





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

function PANEL:Paint(w, h)
	local ply = self.m_ply
	if not IsValid(ply) then return end

	local hover = MRP.Motion(self, "hover", (self:IsHovered() or self.m_open) and 1 or 0,
		MRP.Speed.Fast)
	local radius = MRP.S(MRP.Radius.MD)
	local rowH = MRP.S(ROW_H)

	




	 
	local cardOpts = self.m_cardOpts

	if not cardOpts then
		cardOpts = { radius = MRP.Radius.MD, spark = false }
		self.m_cardOpts = cardOpts
	end

	cardOpts.selected = self.m_open

	local card = vif("CardBegin", self, w, h, cardOpts)
	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, radius, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hover))

		if self.m_open then
			MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
		else
			MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Hair),
				MRP.Mix(MRP.Color.Border, MRP.Color.BorderStrong, hover))
		end
	end

	











	local known = SB.Sees(ply)
	local always = SB.RingAlways(ply)
	local ringCol = SB.RingColor(ply, always)

	





	local outlineCol = always and MRP.JobColor(ply) or nil

	self.m_avatar:SetVisible(known)
	self.m_avatar:SetRingColor(MRP.Color.BorderStrong)

	if not known then
		local box = self.m_avatar
		local size = box:GetTall()
		local x, y = box:GetX(), box:GetY()

		MRP.Draw.FramedBox(x, y, size, size, size / 2, MRP.S(MRP.Stroke.Thin), MRP.Color.Sunken, MRP.Color.BorderStrong)

		local glyph = size * 0.5

		MRP.Icon("user", x + (size - glyph) / 2, y + (size - glyph) / 2, glyph,
			MRP.Color.TextMuted)
	end

	 
	 

	local cols = SB.Layout(w)
	local mid = rowH / 2

	 
	local nameCol = MRP.Mix(MRP.Color.Text, MRP.Color.Accent, hover)
	local name = MRP.Truncate(SB.DisplayName(ply), MRP.Font.BodyStrong, cols.name.w)

	



	if ply == LocalPlayer() then
		local you = "Vous"
		local tw = MRP.TextWidth(you, MRP.Font.Micro)
		local nw = math.min(MRP.TextWidth(name, MRP.Font.BodyStrong), cols.name.w)
		local ph = MRP.S(20)
		local pw = tw + MRP.S(MRP.Space.SM) * 2

		name = MRP.Truncate(SB.DisplayName(ply), MRP.Font.BodyStrong, cols.name.w - pw - MRP.S(MRP.Space.SM))
		nw = MRP.TextWidth(name, MRP.Font.BodyStrong)

		local px = cols.name.x + nw + MRP.S(MRP.Space.SM)

		MRP.Draw.RoundedBox(px, mid - ph / 2, pw, ph, ph / 2, MRP.Color.PrimarySoft)
		MRP.Draw.Text(you, MRP.Font.Micro, px + pw / 2, mid, MRP.Color.Accent,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if not self.m_open and not outlineCol then
			MRP.Draw.Outline(0, 0, w, rowH, radius, MRP.S(MRP.Stroke.Hair),
				MRP.Alpha(MRP.Color.Primary, 90))
		end
	end

	MRP.Draw.Text(name, MRP.Font.BodyStrong, cols.name.x, mid, nameCol,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	 
	if cols.job and ply.getDarkRPVar then
		local job = ply:getDarkRPVar("job") or team.GetName(ply:Team()) or ""

		local text = MRP.Truncate(job, MRP.Font.Body, cols.job.w - MRP.S(16))
		local tw = MRP.TextWidth(text, MRP.Font.Body)
		local dot = MRP.S(8)
		local x = cols.job.x + (cols.job.w - tw - dot - MRP.S(8)) / 2

		MRP.Draw.Circle(x + dot / 2, mid, dot / 2, ringCol)
		MRP.Draw.Text(text, MRP.Font.Body, x + dot + MRP.S(8), mid, MRP.Color.TextSoft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if cols.rank then
		 
		local now = RealTime()

		if not self.m_tags or now >= (self.m_tagsAt or 0) then
			self.m_tags = SB.Tags(ply)
			self.m_tagsAt = now + 0.5
		end

		local tags = self.m_tags

		self.m_tagZones = SB.DrawTags(tags, cols.rank.x, mid, cols.rank.w, self, self.m_tagHover)
	else
		self.m_tagZones = nil
	end

	 
	 
	local zone

	if self.m_tagZones and self:IsHovered() then
		local mx, my = self:CursorPos()
		local half = MRP.S(14)

		if math.abs(my - mid) <= half then
			for _, z in ipairs(self.m_tagZones) do
				if mx >= z.x and mx <= z.x + z.w then zone = z break end
			end
		end
	end

	self.m_tagHover = zone and zone.index or nil
	self.MRPTooltipText = zone and SB.ZoneTip(zone) or nil
	self.MRPTooltipAnchorX = zone and (zone.x + zone.w / 2) or nil

	local _, frags, deaths = SB.Stats(ply)

	if cols.frags then
		MRP.Draw.Text(frags, MRP.Font.Body, cols.frags.x, mid, MRP.Color.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		MRP.Draw.Text(deaths, MRP.Font.Body, cols.deaths.x, mid, MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if cols.ping then
		local ping = ply:Ping()
		local col, bars = pingLook(ping)

		local label = ping > 0 and tostring(ping) or "-"

		drawPing(cols.ping.x - MRP.S(16), mid - MRP.S(7), MRP.S(14), bars, col)
		MRP.Draw.Text(label, MRP.Font.Micro, cols.ping.x - MRP.S(2), mid, MRP.Color.TextSoft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	





	if outlineCol then
		MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Thin), outlineCol)
	end

	vif("CardEnd", self, card)
end

 
 
 

function PANEL:PaintDrawer(w, h)
	local ply = self.m_ply
	if not IsValid(ply) then return end

	 
	MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Sunken)

	local pad = MRP.S(MRP.Space.MD)
	local line = MRP.S(26)

	MRP.Draw.RoundedBox(pad, 0, w - pad * 2, MRP.S(1), 0, MRP.Color.BorderSoft)

	if not SB.SeesInfo() then return end

	local money, _, _ = SB.Stats(ply)
	local x = pad

	if on("show_money") and money then
		local icon = MRP.S(16)

		MRP.Icon("money", x, line - icon / 2, icon, MRP.Color.Money)

		x = x + icon + MRP.S(6)

		local text = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(money)
			or MRP.Money(money)

		MRP.Draw.Text(text, MRP.Font.BodyStrong, x, line, MRP.Color.Money,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		x = x + MRP.TextWidth(text, MRP.Font.BodyStrong) + MRP.S(MRP.Space.LG)
	end

	if on("show_props") then
		local icon = MRP.S(16)

		MRP.Icon("layers", x, line - icon / 2, icon, MRP.Color.TextMuted)

		x = x + icon + MRP.S(6)

		MRP.Draw.Text(("%d props"):format(ply:GetCount("props") or 0), MRP.Font.Body,
			x, line, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
 
local function send(id, ply, argument)
	if not IsValid(ply) then return end

	net.Start(SB.Net.Action)
		MRP.Net.WriteString(id, 24)
		net.WriteUInt(ply:UserID(), 16)
		net.WriteUInt(math.Clamp(math.floor(argument or 0), 0, 65535), 16)
	net.SendToServer()
end







local function runMod(action, ply)
	local M = SB.Mod()

	if not M or not IsValid(ply) then return end

	local what = action.mod

	if what == "freeze" then
		return M.Run("freeze", ply, M.IsFrozen(ply))
	end

	if what == "kick" or what == "ban" then
		local reason = string.Trim(tostring(get(what .. "_reason") or ""))
		local args = {}

		if what == "ban" then args[#args + 1] = SB.BanMinutes() end
		if reason ~= "" then args[#args + 1] = reason end

		return M.Run(what, ply, false, unpack(args))
	end

	M.Run(what, ply)
end









local function jobMenu(ply)
	local entries = {}
	local categories = DarkRP and DarkRP.getCategories and DarkRP.getCategories().jobs

	local function add(job)
		if not job or not job.team then return end

		entries[#entries + 1] = {
			label = job.name or team.GetName(job.team),
			icon = "license",
			enabled = ply:Team() ~= job.team,
			onClick = function() send("setteam", ply, job.team) end,
		}
	end

	if categories then
		for _, category in pairs(categories) do
			if #entries > 0 then entries[#entries + 1] = { separator = true } end

			for _, job in pairs(category.members or {}) do add(job) end
		end
	else
		for _, job in pairs(RPExtraTeams or {}) do add(job) end
	end

	if #entries == 0 then
		return MRP.Notify("Aucun métier déclaré", "warning")
	end

	MRP.Menu(entries)
end

 
local function report(ply)
	local mode = get("report_mode")

	if mode == "url" then
		local url = get("report_url")

		if isstring(url) and url ~= "" then gui.OpenURL(url) end

		return
	end

	if mode == "staff" then
		net.Start(SB.Net.Report)
			net.WriteUInt(ply:UserID(), 16)
		net.SendToServer()

		return
	end

	 
	 
	LocalPlayer():ConCommand(("say %s %s"):format(
		get("report_command") or "/report", ply:Nick()))
end

function PANEL:BuildDrawer()
	local ply = self.m_ply

	self.Drawer:Clear()

	local row = vgui.Create("MRPRow", self.Drawer)
	row:Dock(BOTTOM)
	row:DockMargin(MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM))
	row:SetTall(MRP.S(42))

	local function add(icon, tip, fn, danger)
		local b = row:Add("MRPIconButton")

		b:SetButtonSize(38)
		b:SetIcon(icon)
		b:MRPTooltip(tip)
		b.DoClick = fn

		if danger then
			b:SetIconHoverColor(MRP.Color.Danger)
		end

		return b
	end

	







	if SB.Sees(ply) then
		add("user", "Voir le profil Steam", function() ply:ShowProfile() end)

		add("layers", "Copier le SteamID", function()
			SetClipboardText(("%s | %s | %s")
				:format(SB.DisplayName(ply), ply:SteamID(), ply:SteamID64()))

			MRP.Notify("SteamID copié", "success")
		end)
	end

	local mute = add("mic", "Rendre muet", function()
		ply:SetMuted(not ply:IsMuted())
	end)

	 
	 
	mute.Think = function(self)
		local muted = IsValid(ply) and ply:IsMuted()

		self:SetIcon(muted and "close" or "mic")
		self:SetIconColor(muted and MRP.Color.Warning or MRP.Color.TextMuted)
	end

	if get("report_mode") ~= "none" then
		add("warning", "Signaler ce joueur", function() report(ply) end)
	end

	 
	 
	local menu = SB.FicheMenu()

	if menu then
		add("shield", "Ouvrir sa fiche", function()
			if IsValid(ply) then menu.OpenFiche({ uid = ply:UserID(), sid = ply:SteamID64() }) end
		end)
	end

	if MRP.HasAccess(LocalPlayer(), "mrp_scoreboard_cleanup") then
		add("trash", "Nettoyer ses props", function()
			MRP.Confirm("Nettoyer les props",
				("Retirer tous les props de %s ?"):format(ply:Nick()),
				function() send("cleanup", ply) end)
		end, true)
	end

	





	local lp = LocalPlayer()

	






	local A = MRP_Admin

	if ply ~= lp and A and isfunction(A.EntretienItem) then
		local item = A.EntretienItem(ply)

		if item then
			add(item.icon or "users", item.label, function()
				local now = IsValid(ply) and A.EntretienItem(ply)

				if not now then
					return MRP.Notify("Entretien impossible avec ce joueur pour le moment.", "warning")
				end

				now.run()
			end)
		end
	end

	for _, action in ipairs(SB.Actions) do
		if action.mod then
			if not SB.ModAllows(action, lp, ply) then continue end
		elseif not (action.priv and MRP.HasAccess(lp, action.priv)) then
			continue
		end

		local function go()
			if action.mod then return runMod(action, ply) end

			send(action.id, ply)
		end

		add(action.icon, action.label, function()
			if action.menu then
				return jobMenu(ply)
			end

			if action.danger then
				MRP.Confirm(action.label,
					("%s : %s ?"):format(ply:Nick(), string.lower(action.label)), go)

				return
			end

			go()
		end, action.danger)
	end
end

vgui.Register("MRPScoreRow", PANEL, "DButton")

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
function SB.FicheMenu()
	local Menu = MRP_Admin and MRP_Admin.Menu

	if Menu and isfunction(Menu.CanOpen) and isfunction(Menu.OpenFiche) and Menu.CanOpen() then return Menu end
end

local AWAY = {}

function AWAY:Init()
	self:SetTall(MRP.S(ROW_H))

	 
	 
	self:SetMouseInputEnabled(false)

	self.m_avatar = vgui.Create("MRPAvatar", self)
	self.m_avatar:SetSize(MRP.S(AVATAR), MRP.S(AVATAR))
	self.m_avatar:SetVisible(false)
end

 
 
function AWAY:SetEntry(entry)
	local sid = entry.sid64
	local shows = entry.sees == true and isstring(sid) and #sid == 17

	if shows and self.m_sid ~= sid then
		self.m_sid = sid
		self.m_avatar:SetSteamID(sid)
	end

	self.m_entry = entry
	self.m_avatar:SetVisible(shows)

	local menu = SB.FicheMenu() ~= nil and isnumber(entry.userid)

	if menu ~= self.m_click then
		self.m_click = menu
		self:SetMouseInputEnabled(menu)
		self:SetCursor(menu and "hand" or "arrow")
		self:SetTooltip(menu and "Ouvrir sa fiche (Modernly Menu)" or false)
	end

	return self
end

function AWAY:OnMousePressed(code)
	local entry = self.m_entry
	local menu = self.m_click and SB.FicheMenu()

	if code ~= MOUSE_LEFT or not entry or not menu then return end

	menu.OpenFiche({ uid = entry.userid, sid = entry.sid64 })
end

function AWAY:GetEntry() return self.m_entry end

function AWAY:WantedHeight() return MRP.S(ROW_H) end

function AWAY:PerformLayout()
	local pad = MRP.S(MRP.Space.MD)

	self.m_avatar:SetPos(pad, (MRP.S(ROW_H) - self.m_avatar:GetTall()) / 2)
end

function AWAY:Paint(w, h)
	local entry = self.m_entry
	if not entry then return end

	local radius = MRP.S(MRP.Radius.MD)
	local mid = h / 2
	local cols = SB.Layout(w)

	 
	MRP.Draw.RoundedBox(0, 0, w, h, radius, MRP.Color.Sunken)

	local hover = self.m_click and self:IsHovered()

	MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(hover and MRP.Stroke.Thin or MRP.Stroke.Hair),
		hover and MRP.Color.TextMuted or MRP.Color.BorderSoft)

	 
	if not self.m_avatar:IsVisible() then
		local box = self.m_avatar
		local size = box:GetTall()
		local x, y = box:GetX(), box:GetY()
		local glyph = size * 0.5

		MRP.Draw.RoundedBox(x, y, size, size, size / 2, MRP.Color.ControlBg)
		MRP.Icon("user", x + (size - glyph) / 2, y + (size - glyph) / 2, glyph,
			MRP.Color.TextDisabled)
	end

	local name = MRP.Truncate(entry.name or "", MRP.Font.BodyStrong, cols.name.w)

	MRP.Draw.Text(name, MRP.Font.BodyStrong, cols.name.x, mid, MRP.Color.TextDisabled,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	local label = SB.AFK_LABEL or "AFK Farm"
	local font = MRP.Font.Micro
	local icon = MRP.S(14)
	local ph = MRP.S(24)
	local inner = MRP.S(MRP.Space.SM)
	local gap = MRP.S(6)
	local pw = inner + icon + gap + MRP.TextWidth(label, font) + inner
	local x = cols.rank and cols.rank.x
		or (cols.name.x + math.min(MRP.TextWidth(name, MRP.Font.BodyStrong), cols.name.w)
			+ MRP.S(MRP.Space.SM))

	MRP.Draw.RoundedBox(x, mid - ph / 2, pw, ph, ph / 2, MRP.Color.ControlBg)
	MRP.Icon("moon", x + inner, mid - icon / 2, icon, MRP.Color.TextMuted)
	MRP.Draw.Text(label, font, x + inner + icon + gap, mid, MRP.Color.TextMuted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
function AWAY:PaintOver()
	local box = self.m_avatar
	if not box:IsVisible() then return end

	local size = box:GetTall()

	MRP.Draw.RoundedBox(box:GetX(), box:GetY(), size, size, size / 2,
		MRP.Alpha(MRP.Color.Sunken, 150))
end

vgui.Register("MRPScoreAfk", AWAY, "Panel")

