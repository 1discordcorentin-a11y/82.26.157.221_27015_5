-- oink.industries
-- lua source: addons/mrp_egouts/lua/mrp_egouts/cl_bouches.lua






local E = MRP_Egouts
local B = E.Bouches
local ring

 
local function useKey()
	return MRP.Keys.Bind("+use")
end

local function hint(text, a)
	local font = MRP.Font and MRP.Font.HudText or "DermaDefault"
	local cx, cy = ScrW() / 2, ScrH() / 2 + MRP.SH(46)
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(text)
	local pad = MRP.SH(10)
	MRP.Draw.RoundedBox(cx - tw / 2 - pad, cy - th / 2 - pad / 2, tw + pad * 2, th + pad, MRP.SH(8),
		MRP.Alpha(MRP.Color.OverlayBg, 230 * a))
	MRP.Draw.Text(text, font, cx, cy, MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "mrp_egouts.Bouches", function()
	if not MRP.Draw then return end
	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	local now = CurTime()
	local s, e = ply:GetNW2Float("EgoutsHoldStart", 0), ply:GetNW2Float("EgoutsHoldEnd", 0)
	local holding = e > s and now < e + 0.2

	 
	if MRP.HoldRing then
		ring = ring or MRP.HoldRing.New()
		if MRP.HoldRing.Paint(ring, holding, s, e, "Soulever la plaque") then return end
	end

	 
	if ply:GetNW2Int("AptInstID", 0) == 0 then
		local b = B.Aimed(ply)
		if IsValid(b) then
			local k = useKey()
			hint(b:IsOpen() and ("[" .. k .. "] Descendre") or ("Tenir [" .. k .. "] : soulever la plaque"), 1)
		end
	elseif E.SewerShell then
		local sh = E.SewerShell(ply)
		if IsValid(sh) and B.AimedLadder(ply, sh:GetPos()) then hint("[" .. useKey() .. "] Remonter", 1) end
	end
end)

 
 
 
 
local SIGN_SCALE = 0.2
local SIGN_H = 26         
local VIEW = 900          

 
 
local function bright(lp)
	local c = AptInst.LightAt and AptInst.LightAt(E.Style, lp)
	if not istable(c) then return 0.45 end
	local s = 0
	for i = 1, 18 do s = s + (c[i] or 0) end
	 
	return math.Clamp(s / 18 * 12 + 0.45, 0.45, 1)
end

local function tinted(col, k, a)
	return Color(col.r * k, col.g * k, col.b * k, (a or col.a or 255))
end

local function plate(text, wu, k)
	local wpx, hpx = wu / SIGN_SCALE, SIGN_H / SIGN_SCALE
	local font = MRP.Font and MRP.Font.HudValue or "DermaLarge"
	MRP.Draw.RoundedBox(-wpx / 2, -hpx / 2, wpx, hpx, MRP.SH and 10 or 10, tinted(MRP.Color.OverlayBg, k, 245))
	local peach = (MRP.Brand and MRP.Brand.Peach) or MRP.Color.Accent
	surface.SetDrawColor(tinted(peach, k))
	surface.DrawRect(-wpx / 2 + 12, hpx / 2 - 10, wpx - 24, 4)
	surface.SetFont(font)
	local tw = surface.GetTextSize(text)
	 
	local th = select(2, surface.GetTextSize(text))
	local sx = math.min((wpx - 60) / math.max(tw, 1), (hpx - 34) / math.max(th, 1))
	local m = Matrix()
	m:Scale(Vector(sx, sx, 1))
	cam.PushModelMatrix(m, true)
	draw.SimpleText(text, font, 0, -4 / sx, tinted(MRP.Color.OverlayText, k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.PopModelMatrix()
end

local function drawSigns(sh, eye)
	local base = sh:GetPos()
	for _, sg in ipairs(E.Geo.signs or {}) do
		local lp = Vector(sg.pos[1], sg.pos[2], sg.pos[3])
		local wp = base + lp
		 
		 
		local fwd = Angle(0, sg.yaw, 0):Forward()
		if wp:DistToSqr(eye) < VIEW * VIEW and (eye - wp):Dot(fwd) > 0 then
			local k = bright(lp)
			local wu = math.min(sg.w, 200) * 0.6
			cam.Start3D2D(wp + fwd * 0.3, Angle(0, sg.yaw + 90, 90), SIGN_SCALE)
				plate(sg.text, wu, k)
			cam.End3D2D()
		end
	end
end

 
local PLAN_W, PLAN_H, PLAN_S = 190, 140, 0.25
local function drawPlan(sh, eye)
	local G = E.Geo
	local V
	for _, r in ipairs(G.plan and G.plan.rooms or {}) do if r.key == "V" then V = r end end
	if not V then return end
	local lp = Vector(V.pos[1] + 120, V.pos[2] + V.size[2] - 1, 110)  
	local wp = sh:GetPos() + lp
	if wp:DistToSqr(eye) > VIEW * VIEW then return end
	local k = bright(lp)
	local W, H = PLAN_W / PLAN_S, PLAN_H / PLAN_S
	local bg, ink = MRP.Color.OverlayBg, MRP.Color.OverlayText
	local peach = (MRP.Brand and MRP.Brand.Peach) or MRP.Color.Accent
	local coral = (MRP.Brand and MRP.Brand.Coral) or peach
	cam.Start3D2D(wp, Angle(0, 0, 90), PLAN_S)
		local x0, y0 = -W / 2, -H / 2
		MRP.Draw.RoundedBox(x0, y0, W, H, 14, tinted(bg, k, 250))
		local title = MRP.Font and MRP.Font.HudValue or "DermaLarge"
		local small = MRP.Font and MRP.Font.HudStrong or "DermaDefaultBold"
		draw.SimpleText("Égouts de Rockford", title, x0 + 24, y0 + 18, tinted(ink, k))
		 
		local mx, my, mw, mh = x0 + 24, y0 + 70, W * 0.66, H - 100
		local minx, miny, maxx, maxy = math.huge, math.huge, -math.huge, -math.huge
		for _, s in ipairs(G.plan.segs) do
			minx, maxx = math.min(minx, s[1], s[3]), math.max(maxx, s[1], s[3])
			miny, maxy = math.min(miny, s[2], s[4]), math.max(maxy, s[2], s[4])
		end
		local sc = math.min(mw / (maxx - minx), mh / (maxy - miny))
		local function P(x, y) return mx + (x - minx) * sc, my + (maxy - y) * sc end
		for _, s in ipairs(G.plan.segs) do
			local ax, ay = P(s[1], s[2])
			local bx, by = P(s[3], s[4])
			local t = s[5] == "collecteur" and 8 or 4
			surface.SetDrawColor(tinted(s[5] == "collecteur" and ink or Color(ink.r * 0.6, ink.g * 0.6, ink.b * 0.6), k))
			surface.DrawRect(math.min(ax, bx) - t / 2, math.min(ay, by) - t / 2, math.abs(bx - ax) + t, math.abs(by - ay) + t)
		end
		local sorties = B.Sorties()
		local list = {}
		for num, lb in pairs(sorties) do
			local cx, cy = P(lb.pos[1], lb.pos[2])
			MRP.Draw.Circle(cx, cy, 13, tinted(coral, k))
			draw.SimpleText(tostring(num), small, cx, cy, tinted(bg, 1), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			list[#list + 1] = num
		end
		 
		local hx, hy = P(V.pos[1], V.pos[2])
		local pulse = 0.5 + 0.5 * math.sin(CurTime() * 3)
		MRP.Draw.Circle(hx, hy, 9 + 5 * pulse, tinted(peach, k, 200))
		draw.SimpleText("Vous êtes ici", small, hx - 24, hy, tinted(peach, k), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		 
		table.sort(list)
		local lx, ly = x0 + 24 + mw + 30, y0 + 74
		for i, num in ipairs(list) do
			draw.SimpleText(num .. "  " .. sorties[num].name, small, lx, ly + (i - 1) * 34, tinted(ink, k))
		end
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "mrp_egouts.Plaques", function(depth, sky)
	if depth or sky or not MRP.Draw then return end
	local ply = LocalPlayer()
	local sh = IsValid(ply) and E.SewerShell and E.SewerShell(ply)
	if not IsValid(sh) or not E.Geo or not E.Geo.signs then return end
	local eye = EyePos()
	drawSigns(sh, eye)
	drawPlan(sh, eye)
end)

 
 
 
local wasDown = false
timer.Create("mrp_egouts.BalisePNJ", 0.5, 0, function()
	local lp = LocalPlayer()
	local down = IsValid(lp) and E.SewerShell and E.SewerShell(lp) ~= nil or false
	local P = MRP_Phone
	if down and not wasDown and P and P.PNJMarks then
		for id, m in pairs(P.PNJMarks) do
			if (m.untilT or 0) > RealTime() and isstring(m.place) and string.find(m.place, "^Égouts") then
				net.Start("mrp_egouts.PNJ") net.WriteString(id) net.SendToServer()
			end
		end
	elseif wasDown and not down and P and P.Waypoint and P.Waypoint.egouts then
		 
		 
		local id = P.Waypoint.id
		local m = P.PNJMarks and P.PNJMarks[id]
		local left = m and (m.untilT or 0) - RealTime() or 0
		if m and isvector(m.pos) and left > 30 and m.pos:Distance(lp:GetPos()) > 300 then
			P.SetWaypoint(m.pos, m.label, id)
			if P.Waypoint then P.Waypoint.life = left end
		else
			P.SetWaypoint(nil)
		end
	end
	wasDown = down
end)

net.Receive("mrp_egouts.PNJ", function()
	local id, ok = net.ReadString(), net.ReadBool()
	local P = MRP_Phone
	if not (P and P.SetWaypoint) then return end
	local m = P.PNJMarks and P.PNJMarks[id]
	if not ok then
		MRP.Notify({ title = m and m.label or "Balise", text = "Il n'est plus là.", kind = "info", icon = "pin" })
		return
	end
	local pos, name = net.ReadVector(), net.ReadString()
	P.SetWaypoint(pos, name ~= "" and name or (m and m.label), id)
	if P.Waypoint then
		P.Waypoint.egouts = true
		P.Waypoint.life = math.max(30, ((m and m.untilT) or (RealTime() + 600)) - RealTime())
	end
end)

