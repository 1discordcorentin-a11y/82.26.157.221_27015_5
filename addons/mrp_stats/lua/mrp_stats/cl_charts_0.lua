-- oink.industries
-- lua source: addons/mrp_stats/lua/mrp_stats/cl_charts.lua


















local S = MRP.S






MRP_Stats.Series = {
	Main   = MRP.Color.Primary,      
	Alt    = MRP.Color.Info,         
	Third  = MRP.Color.Rarity[4],    
	Money  = MRP.Color.Money,
	Warn   = MRP.Color.Warning,
}

local SERIES = MRP_Stats.Series

 
 
local function hoverOf(col)
	return MRP.Mix(col, MRP.Color.Text, 0.3)
end

 
 
local function emptyZone(x, y, w, h)
	local pad = S(MRP.Space.SM)
	local s = math.min(S(38), h - pad * 2)
	local tx = x + pad + s + pad
	local room = x + w - pad - tx
	local cy = y + h / 2

	MRP.Draw.Dashed(x, y, w, h, S(MRP.Radius.MD))
	MRP.Draw.IconTile("gauge", x + pad, cy - s / 2, s, true)
	MRP.Draw.Text(MRP.Truncate(MRP.Upper("Aucune donnée"), MRP.Font.Micro, room), MRP.Font.Micro,
		tx, cy - S(10), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(MRP.Truncate("Rien d'enregistré sur cette période pour l'instant", MRP.Font.Small, room), MRP.Font.Small,
		tx, cy + S(11), MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function fmtNum(v, dec)
	if v == nil then return "-" end
	if dec and dec > 0 and v ~= math.floor(v) then
		return (string.format("%." .. dec .. "f", v):gsub("%.", ","))
	end
	return MRP.Number(math.Round(v))
end

MRP_Stats.Fmt = fmtNum

 
 
 

local TILE = {}

AccessorFunc(TILE, "m_label", "Label")
AccessorFunc(TILE, "m_value", "Value")
AccessorFunc(TILE, "m_hint",  "Hint")
 
AccessorFunc(TILE, "m_tone",  "Tone")

function TILE:Init()
	self.m_label, self.m_value, self.m_hint = "", "-", nil
	self:SetTall(S(122))
end

function TILE:Paint(w, h)
	local r = S(MRP.Radius.LG)
	local pad = S(MRP.Space.MD)

	 
	 
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), MRP.Color.Border)

	local y = pad
	draw.SimpleText(MRP.Upper(self.m_label), MRP.Font.Label, pad + S(MRP.Space.XXS), y, MRP.Color.TextMuted)
	y = y + S(24)

	MRP.Draw.Text(MRP.Truncate(self.m_value, MRP.Font.MoneyMedium, w - pad * 2), MRP.Font.MoneyMedium,
		pad, y, self.m_tone or MRP.Color.Text)
	y = y + S(44)

	if self.m_hint then
		draw.SimpleText(MRP.Truncate(self.m_hint, MRP.Font.Small, w - pad * 2), MRP.Font.Small, pad, y, MRP.Color.TextSoft)
	end
end

vgui.Register("MRPStatsTile", TILE, "Panel")

 
 
 

local BARS = {}

function BARS:Init()
	self.m_title = ""
	self.m_points = {}
	self.m_fmt = function(v) return fmtNum(v, 1) end
	self.m_unit = ""
	self:SetTall(S(280))
	self:SetMouseInputEnabled(true)
end

 
 
function BARS:SetData(title, points, fmt, col)
	self.m_title = title
	self.m_points = points or {}
	self.m_fmt = fmt or self.m_fmt
	self.m_col = col
end

function BARS:Paint(w, h)
	local r = S(MRP.Radius.LG)
	local pad = S(MRP.Space.MD)
	local pts = self.m_points
	local n = #pts

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	draw.SimpleText(self.m_title, MRP.Font.Title, pad, pad, MRP.Color.Text)

	local top = pad + S(40)
	local bottom = h - pad - S(24)
	local left = pad + S(48)
	local right = w - pad
	local ch = bottom - top

	if n == 0 then
		emptyZone(pad, top, w - pad * 2, h - pad - top)
		return
	end

	local maxV = 0
	for _, p in ipairs(pts) do if p.value and p.value > maxV then maxV = p.value end end

	 
	local step = 1
	if maxV > 0 then
		local raw = maxV / 4
		local mag = 10 ^ math.floor(math.log10(raw))
		local f = raw / mag
		step = (f <= 1 and 1 or f <= 2 and 2 or f <= 5 and 5 or 10) * mag
	end
	local top_v = math.max(step, math.ceil(maxV / step) * step)

	for i = 0, 4 do
		local v = top_v * i / 4
		local y = bottom - ch * i / 4
		surface.SetDrawColor(MRP.Color.BorderSoft)
		surface.DrawRect(left, math.floor(y), right - left, 1)
		draw.SimpleText(self.m_fmt(v), MRP.Font.Caption, left - S(MRP.Space.XS), y, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local slot = (right - left) / n
	local bw = math.max(1, math.floor(slot * 0.68))
	local mx, my = self:CursorPos()
	local hover

	if self:IsHovered() and mx >= left and mx < right and my >= top and my <= bottom + S(24) then
		hover = math.Clamp(math.floor((mx - left) / slot) + 1, 1, n)
	end

	for i, p in ipairs(pts) do
		local v = p.value or 0
		local bh = top_v > 0 and math.floor(ch * v / top_v) or 0
		local x = math.floor(left + (i - 1) * slot + (slot - bw) / 2)

		if bh > 0 then
			local br = math.min(S(MRP.Radius.XS), math.floor(bw / 2), bh)
			local col = self.m_col or SERIES.Main
			MRP.Draw.RoundedBox(x, bottom - bh, bw, bh, br, i == hover and hoverOf(col) or col)
		end
	end

	 
	surface.SetFont(MRP.Font.Caption)
	local lw = surface.GetTextSize("00/00") + S(MRP.Space.SM)
	local every = math.max(1, math.ceil(lw / slot))

	for i, p in ipairs(pts) do
		if (i - 1) % every == 0 or i == n then
			if i == n and (i - 1) % every ~= 0 and (i - 1) % every < every / 2 then break end
			draw.SimpleText(p.label or "", MRP.Font.Caption, left + (i - 0.5) * slot, bottom + S(MRP.Space.XS),
				MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end

	 
	if hover then
		local p = pts[hover]
		local txt = ("%s  %s"):format(p.tip or p.label or "", self.m_fmt(p.value or 0) .. self.m_unit)
		draw.SimpleText(txt, MRP.Font.SmallStrong, right, pad + S(3), MRP.Color.Text, TEXT_ALIGN_RIGHT)
	end
end

vgui.Register("MRPStatsBars", BARS, "Panel")

 
 
 

local HB = {}

local ROW = 38

function HB:Init()
	self.m_title = ""
	self.m_rows = {}
end

 
 
function HB:SetData(title, rows, col)
	self.m_title = title
	self.m_rows = rows or {}
	self.m_col = col
	 
	self:SetTall(S(MRP.Space.MD) * 2 + S(40) + (#self.m_rows > 0 and #self.m_rows * S(ROW) or S(60)))
end

function HB:Paint(w, h)
	local r = S(MRP.Radius.LG)
	local pad = S(MRP.Space.MD)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	draw.SimpleText(self.m_title, MRP.Font.Title, pad, pad, MRP.Color.Text)

	local rows = self.m_rows
	local y = pad + S(40)

	if #rows == 0 then
		emptyZone(pad, y, w - pad * 2, h - pad - y)
		return
	end

	local maxV = 0
	for _, row in ipairs(rows) do if row.value > maxV then maxV = row.value end end

	local labelW = math.floor(w * 0.30)
	local valueW = S(170)
	local barX = pad + labelW + S(MRP.Space.SM)
	local barW = w - barX - valueW - pad
	local barH = S(12)

	for _, row in ipairs(rows) do
		local cy = y + S(ROW) / 2

		draw.SimpleText(MRP.Truncate(row.label, MRP.Font.Body, labelW), MRP.Font.Body, pad, cy, MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		MRP.Draw.RoundedBox(barX, cy - barH / 2, barW, barH, barH / 2, MRP.Color.Sunken)

		local fw = maxV > 0 and math.floor(barW * row.value / maxV) or 0
		if fw > 0 then
			MRP.Draw.RoundedBox(barX, cy - barH / 2, math.max(fw, barH), barH, barH / 2, self.m_col or SERIES.Main)
		end

		draw.SimpleText(row.text or fmtNum(row.value), MRP.Font.BodyStrong, w - pad, cy, MRP.Color.TextSoft,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		y = y + S(ROW)
	end
end

vgui.Register("MRPStatsHBars", HB, "Panel")

