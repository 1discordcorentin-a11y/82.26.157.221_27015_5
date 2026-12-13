-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/cl_hud.lua











local E = MRP_Eboueur

E.Tournee = E.Tournee or { list = {}, complete = false }

 
 
 

net.Receive(E.Net.tournee, function()
	local t = { list = {} }
	local n = net.ReadUInt(8)
	for i = 1, n do
		local ent, done = net.ReadEntity(), net.ReadBool()
		t.list[i] = { ent = ent, done = done }
	end
	t.complete = net.ReadBool()
	if net.ReadBool() then t.dump = net.ReadVector() end
	t.truck = net.ReadEntity()
	E.Tournee = t
end)

 
local floats = {}

local FALLBACK = {
	FloatText = function(pos, texte)
		if isvector(pos) then floats[#floats + 1] = { pos = pos, text = tostring(texte), born = CurTime() } end
	end,
	Stamp = function(texte) MRP.Notify(tostring(texte), "success", 3) end,
	Combo = function(n, libelle) MRP.Notify(("%s x%d"):format(libelle or "Combo", n or 1), "info", 2) end,
	Card = function(def) if istable(def) then MRP.Notify(("Objet perdu : %s"):format(def.titre or "?"), "success", 6) end end,
	Shake = function(force, duree) util.ScreenShake(LocalPlayer():GetPos(), force or 2, 5, duree or 0.4, 200) end,
}

net.Receive(E.Net.fx, function()
	local name = net.ReadString()
	local args = net.ReadTable() or {}
	if MRP.Fx and isfunction(MRP.Fx[name]) then
		local ok, err = pcall(MRP.Fx[name], unpack(args))
		if not ok then ErrorNoHalt("[mrp_eboueur] effet " .. name .. " : " .. tostring(err) .. "\n") end
	elseif FALLBACK[name] then
		FALLBACK[name](unpack(args))
	end
end)

 
 
 

local function S(n) return MRP.S(n) end

local function myTruck()
	local t = LocalPlayer():GetNW2Entity(E.NW.monCamion)
	return IsValid(t) and t or nil
end

 
local reloadKey, reloadKeyAt = "R", 0
local function reloadKeyName()
	if CurTime() > reloadKeyAt then
		reloadKeyAt = CurTime() + 2
		local b = input.LookupBinding("+reload", true)
		reloadKey = b and string.upper(b) or "R"
	end
	return reloadKey
end







function E.DumpHint(lp, truck, gloves)
	if not truck then return end
	local load = truck:GetNW2Int(E.NW.benne, 0)
	if load <= 0 then return end

	local t = E.Tournee
	local full = load >= truck:GetNW2Int(E.NW.cap, 1)
	local atDump = t.dump and truck:GetPos():DistToSqr(t.dump) <= E.Num("vidage_rayon") ^ 2

	if not atDump then
		 
		if (full or t.complete) and gloves then return "au point de vidage : vider la benne", false end
		return
	end

	if lp:InVehicle() then return "descendez du camion, gants en main, pour vider la benne", false end
	local eye = lp:EyePos()
	if eye:DistToSqr(truck:NearestPoint(eye)) > E.Num("vidage_portee") ^ 2 then
		return "approchez-vous du camion pour vider la benne", false
	end
	if not gloves then return "sortez les gants pour vider la benne", false end
	return "vider la benne", true
end

 
local function drawHint(text, on, cx, y)
	local key = reloadKeyName()
	if MRP.Sticker then
		local St, SH = MRP.Sticker, MRP.SH
		local font = on and MRP.Font.HudStrong or MRP.Font.HudMicro
		local kw = MRP.TextWidth(key, MRP.Font.HudStrong) + SH(6) * 2
		local total = kw + SH(6) + MRP.TextWidth(text, font)
		local x = cx - total / 2
		St.Key(key, x, y, on)
		St.Text(text, font, x + kw + SH(6), y, on and MRP.Color.OverlayText or MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end
	draw.SimpleText(key .. " : " .. text, on and MRP.Font.HudStrong or MRP.Font.HudMicro, cx, y,
		on and MRP.Brand.Coral or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function remaining()
	local left, total = 0, 0
	for _, c in ipairs(E.Tournee.list) do
		if IsValid(c.ent) then
			total = total + 1
			if not c.done then left = left + 1 end
		end
	end
	return left, total
end







local SK_COMBO = "mrp_eboueur.combo"
local stk = { d = {}, load = -1, cap = -1, left = -1, total = -1, complete = nil, combo = -1, lastCombo = 0 }

local function stickerTexts(truck, load, cap, left, total, complete)
	local has = truck ~= nil
	if has == stk.has and load == stk.load and cap == stk.cap and left == stk.left and total == stk.total and complete == stk.complete then return end
	stk.has, stk.load, stk.cap, stk.left, stk.total, stk.complete = has, load, cap, left, total, complete

	local d = stk.d
	if not truck then
		d.title, d.sub, d.hint = "Pas de camion", "Passez au dépôt", nil
		return
	end

	if complete then d.title, d.sub = "Tournée bouclée", "Au vidage, puis " .. reloadKeyName()
	elseif load >= cap then d.title, d.sub = "Benne pleine", "Au vidage, puis " .. reloadKeyName()
	elseif total == 0 then d.title, d.sub = "Tournée", "Aucun conteneur"
	else d.title, d.sub = "Tournée", ("%d sur %d à faire"):format(left, total) end

	d.hint = ("Benne %d / %d"):format(load, cap)
end

local function stickerCard(lp, truck, combo, showCombo)
	local St = MRP.Sticker
	local SH = MRP.SH
	local w = SH(260)
	local x = ScrW() - w - SH(24)
	local y = math.floor(ScrH() * 0.36)
	local d = stk.d

	local load, cap = 0, 1
	if truck then load, cap = truck:GetNW2Int(E.NW.benne, 0), math.max(truck:GetNW2Int(E.NW.cap, 1), 1) end
	local left, total = remaining()

	stickerTexts(truck, load, cap, left, total, E.Tournee.complete == true)

	local alert = truck and (E.Tournee.complete or load >= cap)
	d.icon = truck and "trash" or "home"
	d.tone = alert and MRP.Brand.Coral or (truck and MRP.Color.Primary or MRP.Color.OverlayBg)
	d.frac = truck and math.Clamp(load / cap, 0, 1) or nil
	d.fracCol = load >= cap and MRP.Brand.Coral or MRP.Color.Success

	local h = St.Card("mrp_eboueur", x, y, w, d)

	 
	if combo > stk.lastCombo and combo >= 2 then St.Mark(SK_COMBO) end
	stk.lastCombo = combo
	if not showCombo then return end

	if combo ~= stk.combo then
		stk.combo = combo
		stk.comboText = ("Combo x%d  +%d %%"):format(combo, math.floor(E.ComboBonus(combo) * 100 + 0.5))
	end

	local font = MRP.Font.HudStrong
	local ph = SH(22)
	local pw = MRP.TextWidth(stk.comboText, font) + SH(12) * 2
	local px = x + SH(34) + SH(10)
	local py = y + h + SH(10)
	local p = St.Push(px + pw / 2, py + ph / 2, 1 + 0.25 * St.Bounce(St.Since(SK_COMBO), 0.35))

	St.Pill(px, py, pw, ph, MRP.Brand.Peach)
	MRP.Draw.Text(stk.comboText, font, math.Round(px + pw / 2), math.Round(py + ph / 2), St.InkOn(MRP.Brand.Peach), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	St.Pop(p)
end

local function drawCard(lp, truck)
	local carried = lp:GetNW2Int(E.NW.porte, 0)
	if not truck and carried <= 0 then return end

	local w = S(260)
	local pad = S(MRP.Space.MD)
	local x = ScrW() - w - S(24)
	local y = ScrH() * 0.36
	local lineH = S(22)

	local combo = lp:GetNW2Int(E.NW.combo, 0)
	local comboLeft = lp:GetNW2Float(E.NW.comboFin, 0) - CurTime()
	local showCombo = combo >= 2 and comboLeft > 0

	 
	if MRP.Sticker and MRP.Sticker.Card then
		MRP.Draw.Screen(stickerCard, lp, truck, combo, showCombo)
		return
	end

	local h = pad * 2 + S(24) + (truck and (S(14) + S(8) + lineH * 2) or lineH) + (showCombo and lineH + S(6) or 0)

	MRP.Draw.RoundedBox(x, y, w, h, S(MRP.Radius.LG), MRP.Color.OverlayBg)
	local cy = y + pad

	draw.SimpleText("Tournée", MRP.Font.HudTitle, x + pad, cy, MRP.Color.OverlayText)
	cy = cy + S(24)

	if truck then
		local load, cap = truck:GetNW2Int(E.NW.benne, 0), math.max(truck:GetNW2Int(E.NW.cap, 1), 1)
		local f = math.Clamp(load / cap, 0, 1)
		local bw = w - pad * 2

		 
		MRP.Draw.RoundedBox(x + pad, cy, bw, S(14), S(MRP.Radius.XS), MRP.Color.OverlayTrack)
		if f > 0 then MRP.Draw.GradientRounded(x + pad, cy, math.max(bw * f, S(8)), S(14), S(MRP.Radius.XS), MRP.Grad.Brand) end
		cy = cy + S(14) + S(8)

		draw.SimpleText("Benne", MRP.Font.HudText, x + pad, cy, MRP.Color.OverlaySoft)
		draw.SimpleText(("%d / %d"):format(load, cap), MRP.Font.HudStrong, x + w - pad, cy, load >= cap and MRP.Brand.Coral or MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)
		cy = cy + lineH

		local left, total = remaining()
		local txt
		if E.Tournee.complete then txt = "Bouclée : au vidage"
		elseif total == 0 then txt = "Aucun conteneur"
		else txt = ("%d sur %d à faire"):format(left, total) end
		draw.SimpleText("Conteneurs", MRP.Font.HudText, x + pad, cy, MRP.Color.OverlaySoft)
		draw.SimpleText(txt, MRP.Font.HudStrong, x + w - pad, cy, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)
		cy = cy + lineH
	else
		draw.SimpleText("Pas de camion : passez au dépôt", MRP.Font.HudText, x + pad, cy, MRP.Color.OverlaySoft)
		cy = cy + lineH
	end

	if showCombo then
		cy = cy + S(6)
		draw.SimpleText(("Combo x%d"):format(combo), MRP.Font.HudStrong, x + pad, cy, MRP.Brand.Peach)
		local bonus = math.floor(E.ComboBonus(combo) * 100 + 0.5)
		draw.SimpleText(("+%d %%"):format(bonus), MRP.Font.HudStrong, x + w - pad, cy, MRP.Brand.Peach, TEXT_ALIGN_RIGHT)
	end
end

 
 
 

 
local distCache = {}
local NOLABEL = {}

local function distLabel(label, m)
	local byLabel = distCache[label or NOLABEL]
	if not byLabel then byLabel = {} distCache[label or NOLABEL] = byLabel end
	local str = byLabel[m]
	if not str then
		str = label and (label .. " - " .. m .. " m") or (m .. " m")
		byLabel[m] = str
	end
	return str
end

local function marker(pos, icon, label, col)
	local sp = pos:ToScreen()
	if not sp.visible then return end
	local x = math.Clamp(sp.x, S(40), ScrW() - S(40))
	local y = math.Clamp(sp.y, S(40), ScrH() - S(60))
	local r = S(17)

	 
	if MRP.Sticker then
		local St = MRP.Sticker
		St.Icon(icon, x, y, r * 2, col or MRP.Color.OverlayBg)
		St.Text(distLabel(label, math.floor(LocalPlayer():GetPos():Distance(pos) * 0.01905)), MRP.Font.HudMicro, x, y + r + S(4), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
		return
	end

	MRP.Draw.RoundedBox(x - r, y - r, r * 2, r * 2, r, MRP.Color.OverlayBg)
	MRP.Icon(icon, x - S(10), y - S(10), S(20), col or MRP.Color.OverlayText)

	local m = math.floor(LocalPlayer():GetPos():Distance(pos) * 0.01905)
	draw.SimpleText(label and (label .. " - " .. m .. " m") or (m .. " m"), MRP.Font.HudMicro, x, y + r + S(3), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end

local function drawMarkers(lp, truck)
	if not truck then return end
	local t = E.Tournee
	local full = truck:GetNW2Int(E.NW.benne, 0) >= truck:GetNW2Int(E.NW.cap, 1)

	if not t.complete and not full then
		for _, c in ipairs(t.list) do
			if IsValid(c.ent) and not c.done then
				marker(c.ent:WorldSpaceCenter() + Vector(0, 0, 50), "trash", nil, c.ent:GetNW2Bool(E.NW.brille, false) and MRP.Brand.Peach or nil)
			end
		end
	end

	if (t.complete or full) and t.dump then marker(t.dump + Vector(0, 0, 60), "flag", "Vidage", MRP.Brand.Peach) end

	if not lp:InVehicle() and lp:GetPos():DistToSqr(truck:GetPos()) > 700 * 700 then
		marker(truck:WorldSpaceCenter() + Vector(0, 0, 90), "home", "Camion")
	end
end

 
 
 

local function drawFloats()
	local now = CurTime()
	for i = #floats, 1, -1 do
		local f = floats[i]
		local age = now - f.born
		if age > 1.4 then
			table.remove(floats, i)
		else
			local sp = (f.pos + Vector(0, 0, age * 40)):ToScreen()
			if sp.visible then
				local a = 255 * (1 - age / 1.4)
				local c = MRP.Color.OverlayText
				if MRP.Sticker then
					surface.SetAlphaMultiplier(a / 255)
					MRP.Sticker.Text(f.text, MRP.Font.HudValue, sp.x, sp.y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					surface.SetAlphaMultiplier(1)
				else
					draw.SimpleText(f.text, MRP.Font.HudValue, sp.x, sp.y, Color(c.r, c.g, c.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end
	end
end

hook.Add("HUDPaint", "MRP_Eboueur.HUD", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	if #floats > 0 then drawFloats() end
	if not E.IsEboueur(lp) or not lp:Alive() then return end

	local truck = myTruck()
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(drawMarkers, lp, truck)
	else
		drawMarkers(lp, truck)
	end
	drawCard(lp, truck)

	 
	 
	local wep = lp:GetActiveWeapon()
	if IsValid(wep) and wep.MRPEboueur then return end
	local text, on = E.DumpHint(lp, truck, false)
	if not text then return end
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(drawHint, text, on, ScrW() / 2, ScrH() * 0.72)
	else
		drawHint(text, on, ScrW() / 2, ScrH() * 0.72)
	end
end)

 
 
 





local function stickerGloves(wep, cx, cy, charge)
	local St = MRP.Sticker
	local SH = MRP.SH

	if charge then
		local r, th = SH(20), SH(5)
		local b = SH(0.75)
		MRP.Draw.Arc(cx, cy, r, th, 0, 360, MRP.Color.OverlayBg)
		MRP.Draw.Arc(cx, cy, r + b, b, 0, 360, MRP.Brand.Paper)
		MRP.Draw.Arc(cx, cy, r - th, b, 0, 360, MRP.Brand.Paper)
		if charge > 0.003 then
			local inset = th * 0.2
			MRP.Draw.Arc(cx, cy, r - inset, th - inset * 2, -90, -90 + 360 * charge, charge >= 1 and MRP.Color.Success or MRP.Brand.Coral)
		end
	elseif wep:Carried() > 0 then
		local y = cy + SH(30)
		local font = MRP.Font.HudMicro
		local text = "tenu : viser, relâcher : lancer"
		local kw = MRP.TextWidth("Clic", MRP.Font.HudStrong) + SH(6) * 2
		local total = kw + SH(6) + MRP.TextWidth(text, font)
		local x = cx - total / 2
		St.Key("Clic", x, y, false)
		St.Text(text, font, x + kw + SH(6), y, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if not charge then
		local text, on = E.DumpHint(LocalPlayer(), myTruck(), true)
		if text then drawHint(text, on, cx, cy + SH(wep:Carried() > 0 and 54 or 30)) end
	end
end

function E.DrawGlovesHUD(wep)
	local cx, cy = ScrW() / 2, ScrH() / 2
	local charge = wep:CurrentCharge()

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerGloves, wep, cx, cy, charge)
		return
	end

	if charge then
		local r, th = S(26), S(4)
		MRP.Draw.Arc(cx, cy, r, th, 0, 360, MRP.Color.OverlayTrack)
		MRP.Draw.Arc(cx, cy, r, th, 0, 360 * charge, MRP.Brand.Coral)
	elseif wep:Carried() > 0 then
		draw.SimpleText("Clic tenu : viser, relâcher : lancer", MRP.Font.HudMicro, cx, cy + S(34), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
	end

	if not charge then
		local text, on = E.DumpHint(LocalPlayer(), myTruck(), true)
		if text then drawHint(text, on, cx, cy + S(wep:Carried() > 0 and 58 or 34)) end
	end
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Eboueur.Arc", function(depth, sky)
	if depth or sky then return end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return end
	local wep = lp:GetActiveWeapon()
	if not IsValid(wep) or not wep.MRPEboueur then return end
	local charge = wep:CurrentCharge()
	if not charge then return end

	local pts, land = E.Trajectory(E.ThrowOrigin(lp), E.ThrowVelocity(lp, charge), lp, 45, 0.035)

	 
	local good = false
	for _, p in ipairs(pts) do
		local truck = myTruck()
		if truck and E.InBenne(truck, p) then good = true break end
	end

	local col = good and MRP.Color.Success or MRP.Brand.Peach
	render.SetColorMaterial()
	for i = 2, #pts do
		local a = 255 * (1 - (i / #pts) * 0.5)
		render.DrawBeam(pts[i - 1], pts[i], 1.6, 0, 1, Color(col.r, col.g, col.b, a))
	end
	if land then render.DrawSphere(land, 5, 10, 10, Color(col.r, col.g, col.b, 200)) end
end)

