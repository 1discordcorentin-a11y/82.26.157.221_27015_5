-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/00_home.lua




local P = MRP_Phone

 
 
P.RegisterWidget("clock", {
	name = "Horloge",
	order = 1,
	sizes = { { 4, 1 }, { 5, 1 }, { 2, 2 } },
	resize = { ["4x2"] = { 4, 1 } },
})

 
P.RegisterWidget("clock_analog", {
	name = "Horloge à aiguilles",
	order = 2,
	vip = true,
	sizes = { { 2, 2 } },
})

if SERVER then return end

local Draw = MRP.Draw
local T = MRP.Phone

local DAYS = { "Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi" }
local MONTHS = { "janv.", "févr.", "mars", "avril", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc." }

P.Widgets.clock.draw = function(x, y, w, h, _, it)
	local clock = (MRP.Time and MRP.Time.Clock and MRP.Time.Clock()) or os.date("%H:%M")
	local period = MRP.Time and MRP.Time.Period and MRP.Time.Period() or ""
	local now = os.date("*t")
	local date = ("%s %d %s"):format(DAYS[now.wday], now.day, MONTHS[now.month])
	local pad = P.S(16)

	if (it.w or 2) >= 4 then
		 
		local big = draw.GetFontHeight(MRP.Font.Display) <= h * 0.9 and MRP.Font.Display or P.F("big")
		Draw.TextShadow(clock, big, x + pad, y + h / 2, T.OnWall, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local tx = x + w - pad
		local fh = draw.GetFontHeight(P.F("title"))
		local dy = period ~= "" and fh * 0.5 or 0
		Draw.TextShadow(date, P.F("title"), tx, y + h / 2 - dy, T.OnWall, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		if period ~= "" then
			Draw.TextShadow(period, P.F("sub"), tx, y + h / 2 + dy, T.OnWallSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	else
		Draw.TextShadow(clock, P.F("big"), x + w / 2, y + h * 0.42, T.OnWall, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		Draw.TextShadow(DAYS[now.wday], P.F("caption"), x + w / 2, y + h * 0.72, T.OnWallSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end







local function hand(cx, cy, len, thick, deg, col)
	local rad = math.rad(deg)
	local mx, my = cx + math.sin(rad) * len / 2, cy - math.cos(rad) * len / 2

	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	surface.DrawTexturedRectRotated(mx, my, len, thick, 90 - deg)
end

P.Widgets.clock_analog.draw = function(x, y, w, h)
	local hours = MRP.Time and MRP.Time.Hours and MRP.Time.Hours()

	if not hours then
		local now = os.date("*t")
		hours = now.hour + now.min / 60 + now.sec / 3600
	end

	local cx, cy = x + w / 2, y + h / 2
	local r = math.min(w, h) / 2 - P.S(10)
	local accent = P.Accent().col

	Draw.Circle(cx, cy, r, T.Glass)

	for i = 0, 11 do
		local a = math.rad(i * 30)
		local big = i % 3 == 0
		Draw.Circle(cx + math.sin(a) * r * 0.82, cy - math.cos(a) * r * 0.82, big and P.S(2.6) or P.S(1.5), big and T.OnWall or T.OnWallSoft)
	end

	local h12 = hours % 12
	local minutes = (hours * 60) % 60

	hand(cx, cy, r * 0.5, P.S(5), h12 * 30, T.OnWall)
	hand(cx, cy, r * 0.76, P.S(3.5), minutes * 6, accent)
	Draw.Circle(cx, cy, P.S(4.5), T.OnWall)
	Draw.Circle(cx, cy, P.S(2), accent)
end

