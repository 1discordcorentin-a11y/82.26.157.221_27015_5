-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/vgui/cl_job_preview.lua



































local L = MRP_F4.L

local ANIMATIONS = {
	"pose_standing_01",
	"pose_standing_02",
	"pose_standing_04",
}

 
local M = {
	Portrait  = 200,
	Chip      = 32,
	Footer    = 56,
	DescLines = 5,
}

 
local function plainText(desc)
	desc = tostring(desc or ""):Trim()

	desc = desc:gsub("<br%s*/?>", "\n")
	desc = desc:gsub("</p>", "\n")
	desc = desc:gsub("<[^>]->", "")
	desc = desc:gsub("&nbsp;", " ")
	desc = desc:gsub("&amp;", "&")
	desc = desc:gsub("&lt;", "<")
	desc = desc:gsub("&gt;", ">")
	desc = desc:gsub("\t", "")
	desc = desc:gsub("%s*\n%s*", " ")

	return desc:Trim()
end

 
local function lowerFirst(s)
	return (s:sub(1, 1):lower()) .. s:sub(2)
end

local PANEL = {}

function PANEL:Init()
	self.m_job = nil
	self.m_reason = nil

	self.m_look = nil

	self.Favorite = self:Add("MRPIconButton")
	self.Favorite:SetIcon("star")
	self.Favorite:SetButtonSize(M.Footer)
	self.Favorite:SetFilled(true)
	self.Favorite:SetRadius(MRP.Radius.MD)
	self.Favorite:SetIconHoverColor(MRP.Color.Warning)
	self.Favorite:MRPTooltip(L.Favorites)
	self.Favorite.Refresh = function(panel)
		local on = MRP_F4.IsFavorite(self.m_job and self.m_job.command)

		panel:SetIconColor(on and MRP.Color.Warning or MRP.Color.TextMuted)
	end
	self.Favorite.DoClick = function(panel)
		if not self.m_job then return end

		MRP_F4.ToggleFavorite(self.m_job.command)
		panel:Refresh()
		self:OnFavoriteChanged()
	end

	self.Take = self:Add("MRPButton")
	self.Take:SetVariant("primary")
	self.Take:SetTall(MRP.S(M.Footer))

	self:Clear()
end

 
function PANEL:OnFavoriteChanged() end

 
function PANEL:OnTaken() end

 
function PANEL:Clear()
	self.m_job = nil
	self.m_look = nil
	self.Favorite:SetVisible(false)
	self.Take:SetVisible(false)
end

 
 
 

function PANEL:SetupJob(job, reason, bypass)
	self.m_job = job
	self.m_reason = reason
	self.m_bypass = bypass

	self.m_desc = plainText(job.description)
	if self.m_desc == "" then self.m_desc = L.NoDescription end

	self:SetupStats(job)
	self:SetupConditions(job)
	self:SetupWeapons(job)
	self:SetupModels(job)
	self:SetupAction(job, reason, bypass)

	self.Favorite:SetVisible(true)
	self.Favorite:Refresh()
	self:InvalidateLayout(true)
end

function PANEL:SetupStats(job)
	local stats = {}
	local max = job.max or 0
	local count = job.team and #team.GetPlayers(job.team) or 0

	stats[#stats + 1] = MRP_F4.Money(job.salary or 0) .. " / " .. L.Pay
	stats[#stats + 1] = max > 0 and ("%d/%d %s"):format(count, max, L.Places) or L.Unlimited

	 
	 
	self.m_stats = stats
end

 
function PANEL:SetupConditions(job)
	local texts, tones = {}, {}
	local list = MRP_F4.JobConditions and MRP_F4.JobConditions(job, LocalPlayer()) or {}
	local lifted = MRP_F4.BetaLifted and MRP_F4.BetaLifted(job)

	for _, c in ipairs(list) do
		texts[#texts + 1] = c.text

		if c.met then
			tones[#tones + 1] = "Success"
		elseif lifted then
			tones[#tones + 1] = "Info"
		else
			tones[#tones + 1] = "Warning"
		end
	end

	self.m_conds = texts
	self.m_condTones = tones
end

function PANEL:SetupWeapons(job)
	local out = {}

	for _, class in ipairs(job.weapons or {}) do
		local swep = weapons.Get(class)

		out[#out + 1] = language.GetPhrase(swep and swep.PrintName or class)
	end

	self.m_weapons = out
end

function PANEL:SetupAction(job, reason, bypass)
	local ply = LocalPlayer()
	local current = job.team == ply:Team()
	local vote = job.vote or (job.RequiresVote and job.RequiresVote(ply, job.team))

	self.Take:SetVisible(true)
	self.Take:SetIcon(nil)
	self.Take.MRPGuide = "f4.take:" .. tostring(job.command)    

	 
	 
	if current then
		self.Take:SetLabel(L.CurrentJob)
		self.Take:SetEnabled(false)
	elseif reason and bypass then
		 
		 
		self.Take:SetLabel(L.TakeAnyway or "Prendre quand même (passe-droit)")
		self.Take:SetEnabled(true)
	elseif reason then
		self.Take:SetLabel(reason)
		self.Take:SetEnabled(false)
	else
		self.Take:SetLabel(vote and L.RequestVote or (L.Become .. " " .. lowerFirst(job.name or "")))
		self.Take:SetEnabled(true)
	end

	self.Take.DoClick = function()
		RunConsoleCommand("darkrp", vote and ("vote" .. job.command) or job.command)

		self:OnTaken()
	end
end

 
 
function PANEL:SetupModels(job)
	self.m_look = MRP.Look.Of(LocalPlayer(), job.team)
	self.m_pose = ANIMATIONS[tonumber(util.CRC(job.command or job.name or "")) % #ANIMATIONS + 1]
end

 
 
 

 
 
local function flow(texts, w, font, chipH, gap)
	local rows, row, rowW = {}, {}, 0
	local pad = MRP.S(MRP.Space.SM)

	for _, text in ipairs(texts) do
		local cw = MRP.TextWidth(text, font) + pad * 2

		if #row > 0 and rowW + gap + cw > w then
			rows[#rows + 1] = { items = row, w = rowW }
			row, rowW = {}, 0
		end

		row[#row + 1] = { text = text, w = cw }
		rowW = rowW + (#row > 1 and gap or 0) + cw
	end

	if #row > 0 then rows[#rows + 1] = { items = row, w = rowW } end

	local out = {}

	for i, r in ipairs(rows) do
		local x = (w - r.w) / 2
		local y = (i - 1) * (chipH + gap)

		for _, item in ipairs(r.items) do
			out[#out + 1] = { x = x, y = y, w = item.w, text = item.text }
			x = x + item.w + gap
		end
	end

	return out, #rows > 0 and (#rows * chipH + (#rows - 1) * gap) or 0
end








function PANEL:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.LG)
	local inner = w - pad * 2
	local gap = MRP.S(MRP.Space.MD)

	 
	local fh = MRP.S(M.Footer)

	self.Favorite:SetPos(pad, h - pad - fh)
	self.Take:SetPos(pad + fh + MRP.S(MRP.Space.SM), h - pad - fh)
	self.Take:SetSize(inner - fh - MRP.S(MRP.Space.SM), fh)

	if not self.m_job then return end

	local limit = h - pad - fh - MRP.S(MRP.Space.LG)
	local chipH = MRP.S(M.Chip)
	local cgap = MRP.S(MRP.Space.XS)
	local all = MRP.WrapText(self.m_desc or "", MRP.Font.Body, inner)
	local stats, sh = flow(self.m_stats or {}, inner, MRP.Font.Caption, chipH, cgap)
	local conds, ch = flow(self.m_conds or {}, inner, MRP.Font.SmallStrong, chipH, cgap)
	local weaps, wh = flow(self.m_weapons or {}, inner, MRP.Font.Caption, chipH, cgap)
	local textH = MRP.LineHeight("SmallStrong", 1.3) + MRP.LineHeight("H2", 1.2) + MRP.S(MRP.Space.XS)
	local lineH = MRP.LineHeight("Body", 1.45)

	local function total(d, n)
		return pad + d + MRP.S(MRP.Space.SM) + textH + n * lineH + gap
			+ ch + (ch > 0 and MRP.S(MRP.Space.SM) or 0)
			+ sh + (sh > 0 and MRP.S(MRP.Space.SM) or 0) + wh
	end

	local d = math.min(MRP.S(M.Portrait), inner * 0.6)
	local n = math.min(#all, M.DescLines)

	while n > 2 and total(d, n) > limit do n = n - 1 end
	while d > MRP.S(110) and total(d, n) > limit do d = d - MRP.S(10) end
	while n > 0 and total(d, n) > limit do n = n - 1 end

	 
	local y = pad

	self.m_portrait = { x = (w - d) / 2, y = y, d = d }
	y = y + d + MRP.S(MRP.Space.SM)

	 
	self.m_catY = y
	y = y + MRP.LineHeight("SmallStrong", 1.3)
	self.m_nameY = y
	y = y + MRP.LineHeight("H2", 1.2)

	local lines = { unpack(all, 1, n) }

	if n > 0 and n < #all then
		lines[n] = MRP.Truncate(lines[n] .. " ...", MRP.Font.Body, inner)
	end

	self.m_descLines = lines
	self.m_descY = y + MRP.S(MRP.Space.XS)
	y = self.m_descY + n * lineH + gap

	 
	 
	for i, c in ipairs(conds) do c.tone = self.m_condTones and self.m_condTones[i] end

	self.m_condChips = conds
	self.m_condY = y
	y = y + ch + (ch > 0 and MRP.S(MRP.Space.SM) or 0)

	 
	self.m_statChips = stats
	self.m_statY = y
	y = y + sh + (sh > 0 and MRP.S(MRP.Space.SM) or 0)

	local kept = {}

	for _, c in ipairs(weaps) do
		if y + c.y + chipH <= limit then kept[#kept + 1] = c end
	end

	self.m_weapChips = kept
	self.m_weapY = y
end

 
 
 

function PANEL:Paint(w, h)
	local r = MRP.S(MRP.Radius.LG)

	 
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	local job = self.m_job

	if not job then
		 
		local pad = MRP.S(MRP.Space.LG)
		local gap = MRP.S(MRP.Space.SM)
		local s = MRP.S(38)
		local cw, ch = w - pad * 2, h - pad * 2

		MRP.Draw.Dashed(pad, pad, cw, ch, MRP.S(MRP.Radius.MD))

		local title = MRP.Upper("Aucun métier choisi")
		local text = string.TrimRight(L.PickJob, ".")

		surface.SetFont(MRP.Font.Micro)
		local tw = surface.GetTextSize(title)
		surface.SetFont(MRP.Font.Small)
		tw = math.max(tw, (surface.GetTextSize(text)))

		local room = cw - s - gap * 3
		local gx = pad + math.max(gap, (cw - s - gap - math.min(tw, room)) / 2)
		local tx = gx + s + gap

		MRP.Draw.IconTile("briefcase", gx, h / 2 - s / 2, s, true)
		MRP.Draw.Text(MRP.Truncate(title, MRP.Font.Micro, room), MRP.Font.Micro, tx, h / 2 - MRP.S(10),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(text, MRP.Font.Small, room), MRP.Font.Small, tx, h / 2 + MRP.S(11),
			MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local pad = MRP.S(MRP.Space.LG)
	local p = self.m_portrait

	if p then
		MRP.Draw.Circle(p.x + p.d / 2, p.y + p.d / 2, p.d / 2, MRP.Color.SurfaceHover)

		MRP.Draw.MaskStart()
			MRP.Draw.Circle(p.x + p.d / 2, p.y + p.d / 2, p.d / 2, color_white)
		MRP.Draw.MaskContent()
			MRP.Look.DrawStill(self.m_look, p.x, p.y, p.d, p.d, { sequence = self.m_pose })
		MRP.Draw.MaskEnd()
	end

	local cat = job.category or ""

	MRP.Draw.Text(cat, MRP.Font.SmallStrong, w / 2, self.m_catY or 0, MRP.Color.Accent, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(MRP.Truncate(job.name or "", MRP.Font.H2, w - pad * 2), MRP.Font.H2,
		w / 2, self.m_nameY or 0, MRP.Color.Text, TEXT_ALIGN_CENTER)

	local lh = MRP.LineHeight("Body", 1.45)

	for i, line in ipairs(self.m_descLines or {}) do
		MRP.Draw.Text(line, MRP.Font.Body, w / 2, self.m_descY + (i - 1) * lh,
			MRP.Color.TextSoft, TEXT_ALIGN_CENTER)
	end

	local chipH = MRP.S(M.Chip)

	 
	for _, c in ipairs(self.m_condChips or {}) do
		local x, y = pad + c.x, self.m_condY + c.y
		local tone = c.tone or "Warning"
		local col = MRP.Color[tone] or MRP.Color.Warning
		local soft = MRP.Color[tone .. "Soft"] or MRP.Color.ControlBg

		MRP.Draw.RoundedBox(x, y, c.w, chipH, chipH / 2, soft)
		MRP.Draw.Outline(x, y, c.w, chipH, chipH / 2, MRP.S(MRP.Stroke.Thin), col)
		MRP.Draw.Text(c.text, MRP.Font.SmallStrong, x + c.w / 2, y + chipH / 2, col,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	 
	for _, c in ipairs(self.m_statChips or {}) do
		local x, y = pad + c.x, self.m_statY + c.y

		MRP.Draw.RoundedBox(x, y, c.w, chipH, chipH / 2, MRP.Color.ControlBg)
		MRP.Draw.Text(c.text, MRP.Font.Caption, x + c.w / 2, y + chipH / 2, MRP.Color.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	 
	for _, c in ipairs(self.m_weapChips or {}) do
		local x, y = pad + c.x, self.m_weapY + c.y

		MRP.Draw.Outline(x, y, c.w, chipH, chipH / 2, MRP.S(MRP.Stroke.Thin), MRP.Color.Border)
		MRP.Draw.Text(c.text, MRP.Font.Caption, x + c.w / 2, y + chipH / 2, MRP.Color.TextSoft,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPF4JobPreview", PANEL, "Panel")

