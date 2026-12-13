-- oink.industries
-- lua source: addons/mrp_livreur/lua/mrp_livreur/cl_hud.lua















local L = MRP_Livreur
local Draw = MRP.Draw

L.State = L.State or { active = false }
L.Hand = L.Hand or false

net.Receive("mrp_livreur.State", function()
	L.State = net.ReadTable() or { active = false }
	L.Hand = net.ReadBool()
	L.Combo = net.ReadUInt(8)
end)

local function overlay() return MRP.Overlay and MRP.Overlay.Active() end

local function metres(a, b) return math.max(0, math.floor(a:Distance(b) * L.U2M)) end

local function handKind()
	local me = LocalPlayer()
	return IsValid(me) and me:GetNW2String("mrpLivKind", "") or ""
end
L.HandKind = handKind

 
function L.ExpressLeft(a)
	if a.kind ~= "express" or not a.deadline then return nil end
	local left = a.deadline - CurTime()
	return left > 0 and left or nil
end






function L.NextAddress()
	local st = L.State
	if not st.active or not st.addresses then return nil end

	local me = LocalPlayer()
	local mine = me:GetNW2Int("mrpLivAddr", 0)
	if L.Hand and mine > 0 then
		for _, a in ipairs(st.addresses) do
			if a.id == mine and not a.done and isvector(a.pos) then return a, me:GetPos():Distance(a.pos) end
		end
	end

	local stock = st.stock or 0
	local best, bestScore, bestD
	for _, a in ipairs(st.addresses) do
		if not a.done and isvector(a.pos) and (a.kind == "enlevement" or stock > 0 or L.Hand) then
			local d = me:GetPos():Distance(a.pos)
			local score = L.ExpressLeft(a) and d * 0.25 or d
			if not bestScore or score < bestScore then best, bestScore, bestD = a, score, d end
		end
	end
	return best, bestD
end

local function pendingCount()
	local n = 0
	for _, a in ipairs(L.State.addresses or {}) do if not a.done then n = n + 1 end end
	return n
end

local function pendingDeliveries()
	local n = 0
	for _, a in ipairs(L.State.addresses or {}) do if not a.done and a.kind ~= "enlevement" then n = n + 1 end end
	return n
end

local function chrono(sec)
	sec = math.max(0, math.floor(sec))
	return ("%d:%02d"):format(math.floor(sec / 60), sec % 60)
end

 
 
 

local function card()
	local st = L.State
	if not st.active or overlay() then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end

	local addr, dist = L.NextAddress()
	local title, sub, icon
	local tone = MRP.Color.Primary
	local kind = handKind()

	if L.Hand and kind == "retour" then
		title = "Colis repris"
		sub = "Chargez-le à l'arrière du fourgon (clic droit)"
		icon = "box"
		tone = MRP.Color.Success
	elseif addr then
		local k = L.Kinds[addr.kind or "normal"] or L.Kinds.normal
		title = (addr.kind and addr.kind ~= "normal") and (k.nom .. " - " .. addr.name) or addr.name
		local extra
		if addr.kind == "express" then
			local left = L.ExpressLeft(addr)
			extra = left and ("chrono " .. chrono(left)) or "hors délai"
		elseif addr.kind == "enlevement" then
			extra = "colis à reprendre devant la porte"
		end
		sub = ("%d m - %s"):format(math.floor((dist or 0) * L.U2M),
			extra or (("%d colis au fourgon%s"):format(st.stock or 0, L.Hand and ", colis en main" or "")))
		icon = addr.kind == "enlevement" and "box" or "home"
		if k.tone and MRP.Color[k.tone] then tone = MRP.Color[k.tone] end
	elseif (st.stock or 0) > 0 or L.Hand then
		title = "Plus d'adresse pour ces colis"
		sub = "Rapportez-les au dépôt"
		icon = "box"
	else
		local n = pendingDeliveries()
		title = "Fourgon vide"
		local where = isvector(st.depot) and ("dépôt à %d m"):format(metres(me:GetPos(), st.depot)) or "au dépôt"
		if n > 0 then
			sub = ("%d adresse%s en attente : rechargez, %s"):format(n, n > 1 and "s" or "", where)
		elseif (st.pickups or 0) > 0 then
			sub = ("%d enlèvement%s à déposer, %s"):format(st.pickups, st.pickups > 1 and "s" or "", where)
		else
			sub = isvector(st.depot) and ("Dépôt à %d m : recharger ou rendre"):format(metres(me:GetPos(), st.depot)) or "Retournez au dépôt"
		end
		icon = "box"
	end

	local total = #(st.addresses or {})
	local done = total - pendingCount()
	local w = MRP.SH(300)
	local x = ScrW() - w - MRP.SH(24)
	local y = math.floor(ScrH() * 0.30)

	 
	if MRP.Sticker and MRP.Sticker.Card then
		MRP.Sticker.Card("mrp_livreur", x, y, w, {
			icon = icon, tone = tone, title = title, sub = sub,
			frac = total > 0 and done / total or nil, fracCol = MRP.Color.Success,
		})
		return
	end

	local pad = MRP.SH(12)
	local box = MRP.SH(34)
	local h = pad * 2 + box + MRP.SH(14)
	local r = MRP.SH(MRP.Radius.LG)

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	Draw.RoundedBox(x + pad, y + pad, box, box, MRP.SH(MRP.Radius.MD), tone)
	local ic = MRP.SH(18)
	MRP.Icon(icon, x + pad + (box - ic) / 2, y + pad + (box - ic) / 2, ic, MRP.Color.OverlayInk)

	local tx = x + pad + box + MRP.SH(10)
	local tw = w - (tx - x) - pad

	draw.SimpleText(MRP.Truncate(title, MRP.Font.HudTitle, tw), MRP.Font.HudTitle, tx, y + pad, MRP.Color.OverlayText)
	draw.SimpleText(MRP.Truncate(sub, MRP.Font.HudText, tw), MRP.Font.HudText, tx, y + pad + MRP.SH(18), MRP.Color.OverlayMuted)

	 
	local by = y + pad + box + MRP.SH(6)
	local bw = w - pad * 2
	local bh = MRP.SH(6)
	Draw.RoundedBox(x + pad, by, bw, bh, bh / 2, MRP.Color.OverlayTrack)
	if total > 0 and done > 0 then
		Draw.RoundedBox(x + pad, by, math.max(bh, bw * done / total), bh, bh / 2, MRP.Color.Success)
	end
end

 
 
 

local WAYPOINT_ID = "mrp_livreur.tournee"

timer.Create("MRP_Livreur.Waypoint", 0.5, 0, function()
	local P = MRP_Phone
	local me = LocalPlayer()
	if not IsValid(me) or not (P and P.SetWaypoint) then return end

	local wp = P.Waypoint
	local ours = wp and wp.id == WAYPOINT_ID
	if wp and not ours then return end    

	local st = L.State
	local target, label

	if st.active then
		local addr, dist = L.NextAddress()
		local van = st.van and Entity(st.van)
		if L.Hand and handKind() == "retour" and IsValid(van) then
			if me:GetPos():Distance(van:GetPos()) < 400 then return end
			target, label = van:GetPos(), "Fourgon"
		elseif addr then
			if dist and dist < 400 then return end    
			target, label = addr.pos, addr.name
		elseif isvector(st.depot) and not L.Hand and (st.stock or 0) == 0 then    
			if me:GetPos():Distance(st.depot) < 400 then return end
			target, label = st.depot, L.DepotName
		end
	end

	if not target then
		if ours then P.SetWaypoint(nil) end
		return
	end

	if not ours or wp.pos:DistToSqr(target) > 1 then P.SetWaypoint(target, label, WAYPOINT_ID, { job = true }) end
end)

 
 
 






local SOL = CreateMaterial("mrp_livreur_sol", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$nocull"] = 1,
})

local UP = Vector(0, 0, 1)
local trig = {}

local function unitCircle(segs)
	local t = trig[segs]
	if t then return t end
	t = {}
	for i = 0, segs do
		local a = (i / segs) * math.pi * 2
		t[i] = { math.cos(a), math.sin(a) }
	end
	trig[segs] = t
	return t
end

 
 
local function groundRing(center, normal, rIn, rOut, col, segs)
	segs = segs or 64
	normal = normal or UP
	local ang = normal:Angle()
	local u, v = ang:Right(), ang:Up()
	local o = center + normal * 1.2

	local feather = math.min((rOut - rIn) * 0.35, 1.5)
	local rr = { math.max(0, rIn - (rIn > 0 and feather or 0)), rIn, rOut, rOut + feather }
	local aa = { rIn > 0 and 0 or col.a, col.a, col.a, 0 }
	local bands = rIn > 0 and 3 or 2
	local first = rIn > 0 and 1 or 2

	local cs = unitCircle(segs)
	local r, g, b = col.r, col.g, col.b

	render.SetMaterial(SOL)
	mesh.Begin(MATERIAL_QUADS, segs * bands)
	for i = 0, segs - 1 do
		local c1, c2 = cs[i], cs[i + 1]
		local d1 = u * c1[1] + v * c1[2]
		local d2 = u * c2[1] + v * c2[2]
		for k = first, 3 do
			local ri, ro, ai, ao = rr[k], rr[k + 1], aa[k], aa[k + 1]
			mesh.Position(o + d1 * ri) mesh.Color(r, g, b, ai) mesh.AdvanceVertex()
			mesh.Position(o + d1 * ro) mesh.Color(r, g, b, ao) mesh.AdvanceVertex()
			mesh.Position(o + d2 * ro) mesh.Color(r, g, b, ao) mesh.AdvanceVertex()
			mesh.Position(o + d2 * ri) mesh.Color(r, g, b, ai) mesh.AdvanceVertex()
		end
	end
	mesh.End()
end

local function withAlpha(c, a) return Color(c.r, c.g, c.b, a) end

local function drawMats()
	local st = L.State
	if not st.active then return end

	local me = LocalPlayer()
	local _, mult = L.Visee(me)
	local perfect = L.Num("perfect_radius") * mult
	local ok = math.max(perfect, L.Num("ok_radius"))

	for _, a in ipairs(st.addresses or {}) do
		if not a.done and isvector(a.pos) and me:GetPos():DistToSqr(a.pos) < 1800 * 1800 then
			local pulse = 0.6 + 0.4 * math.sin(CurTime() * 3)
			local k = L.Kinds[a.kind or "normal"]
			local tc = k and k.tone and MRP.Color[k.tone]
			if a.kind == "enlevement" then
				groundRing(a.pos, UP, 27, 31, withAlpha(MRP.Color.Success, 140 + 100 * pulse), 48)
			else
				groundRing(a.pos, UP, ok - 2, ok + 2, withAlpha(tc or MRP.Color.Success, 150), 72)
				groundRing(a.pos, UP, perfect - 1.5, perfect + 1.5, withAlpha(MRP.Color.Primary, 140 + 100 * pulse), 48)
			end
		end
	end
end

 
 
local function simulate(ply, power, carry)
	local pos = L.ThrowOrigin(ply)
	local vel = L.ThrowVelocity(ply, power) + carry
	local g = physenv.GetGravity()
	local dt = 0.02
	local pts = { pos }
	local hit
	local tr = {}
	local q = { output = tr, filter = ply, mask = MASK_SOLID }

	for _ = 1, 200 do
		local nextVel = vel + g * dt
		local nextPos = pos + (vel + nextVel) * 0.5 * dt
		q.start, q.endpos = pos, nextPos
		util.TraceLine(q)
		if tr.Hit then
			pts[#pts + 1] = tr.HitPos
			hit = { HitPos = tr.HitPos, HitNormal = tr.HitNormal }
			break
		end
		pts[#pts + 1] = nextPos
		pos, vel = nextPos, nextVel
	end

	return pts, hit
end







local carried, carriedAt = Vector(), 0
local function carriedVelocity(ply)
	local now = RealTime()
	local k = 1 - math.exp(-math.min(now - carriedAt, 0.25) * 12)
	carriedAt = now
	carried = LerpVector(k, carried, ply:GetVelocity() * 0.5)
	return carried
end

 
 
local function predict(pos, me)
	local _, mult = L.Visee(me)
	local perfect = L.Num("perfect_radius") * mult
	local ok = math.max(perfect, L.Num("ok_radius"))
	local near = math.max(ok, L.Num("near_radius"))

	local bestD
	local mine = me:GetNW2Int("mrpLivAddr", 0)
	for _, a in ipairs(L.State.addresses or {}) do
		if not a.done and isvector(a.pos) and a.kind ~= "enlevement" and (mine == 0 or a.id == mine) then
			local d = pos:Distance(a.pos)
			if not bestD or d < bestD then bestD = d end
		end
	end
	if not bestD or bestD > near then return MRP.Color.OverlayText end
	if bestD <= perfect then return MRP.Color.Primary end
	if bestD <= ok then return MRP.Color.Success end
	return MRP.Color.Warning
end

local RING_RADIUS = { [0] = 34, [1] = 26, [2] = 18, [3] = 12 }    

local function drawArc()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or me:InVehicle() then return end

	local wep = me:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= L.SwepClass or not wep:HasParcel() then return end
	if L.KindNoThrow(handKind()) then return end

	local arc, _, lvl = L.Visee(me)
	local pts, hit = simulate(me, wep:Power(), carriedVelocity(me))
	local base = MRP.Color.Primary

	 
	 
	 
	 
	 
	local lens, total = { 0 }, 0
	for i = 2, #pts do
		total = total + pts[i]:Distance(pts[i - 1])
		lens[i] = total
	end
	local shown = total * arc
	local NEAR = 40

	if shown > 1 then
		local last = 1
		while last < #pts and lens[last + 1] <= shown do last = last + 1 end
		local tip
		if last < #pts and lens[last] < shown then
			local f = (shown - lens[last]) / (lens[last + 1] - lens[last])
			tip = LerpVector(f, pts[last], pts[last + 1])
		end

		render.SetColorMaterial()
		render.StartBeam(last + (tip and 1 or 0))
		 
		 
		for i = 1, last do
			local fade = math.min(1, lens[i] / NEAR)
			render.AddBeam(pts[i], 1.6, 0, withAlpha(base, 230 * fade * (1 - (lens[i] / shown) * 0.85)))
		end
		if tip then render.AddBeam(tip, 1.6, 1, withAlpha(base, 230 * 0.15)) end
		render.EndBeam()

		local BEAD = 26
		local j = 1
		for d = NEAR + BEAD, shown, BEAD do
			while j < #pts - 1 and lens[j + 1] < d do j = j + 1 end
			local seg = lens[j + 1] - lens[j]
			local p = seg > 0 and LerpVector((d - lens[j]) / seg, pts[j], pts[j + 1]) or pts[j]
			render.DrawSphere(p, 2.2, 8, 8, withAlpha(base, 255 * (1 - (d / shown) * 0.6)))
		end
	end

	 
	 
	if hit then
		local col = predict(hit.HitPos, me)
		local pulse = 0.85 + 0.15 * math.sin(CurTime() * 4)
		local r = RING_RADIUS[math.Clamp(lvl, 0, 3)]
		groundRing(hit.HitPos, hit.HitNormal, r - 2, r + 2, withAlpha(col, 235 * pulse), 64)
		groundRing(hit.HitPos, hit.HitNormal, r * 0.45 - 1.2, r * 0.45 + 1.2, withAlpha(col, 170 * pulse), 40)
		groundRing(hit.HitPos, hit.HitNormal, 0, lvl >= 3 and 3 or 2.4, withAlpha(col, 255), 20)
	end
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Livreur.World", function(depth, sky)
	if depth or sky then return end
	drawMats()
	drawArc()
end)

 
 
 

function L.DrawChargeGauge(wep)
	if not wep:HasParcel() then return end

	local p = wep:Power()
	local w, h = MRP.SH(120), MRP.SH(6)
	local x, y = math.floor((ScrW() - w) / 2), math.floor(ScrH() / 2 + MRP.SH(28))

	local kind = wep:ParcelKind()
	local k = L.Kinds[kind]
	if k and kind ~= "normal" then
		draw.SimpleText(k.nom, MRP.Font.HudTitle, ScrW() / 2, y - MRP.SH(24), MRP.Color[k.tone] or MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	end

	 
	 
	 
	local hinted = MRP.Hints and MRP.Hints.ShowsSource and MRP.Hints.ShowsSource("arme")
	local function aide(texte)
		if hinted then return end
		draw.SimpleText(MRP.Keys and MRP.Keys.Fill(texte) or texte, MRP.Font.HudText, ScrW() / 2, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	end

	if kind == "encombrant" then
		aide("{touche:+attack} sur le paillasson : poser")
		return
	elseif kind == "retour" then
		aide("{touche:+attack2} à l'arrière du fourgon : charger")
		return
	end

	if wep:GetChargeStart() <= 0 then
		aide("Tenez {touche:+attack} pour lancer")
		return
	end

	local danger = L.BreakSpeed(kind)
	local speed = Lerp(p, L.Num("throw_min"), L.Num("throw_max"))
	local col = speed >= danger and MRP.Color.Danger or MRP.Color.Primary

	Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)
	Draw.RoundedBox(x, y, math.max(h, w * p), h, h / 2, col)

	 
	 
	local frac = math.Clamp((danger - L.Num("throw_min")) / math.max(1, L.Num("throw_max") - L.Num("throw_min")), 0, 1)
	if frac < 1 then
		surface.SetDrawColor(MRP.Color.Danger)
		surface.DrawRect(x + w * frac, y - MRP.SH(3), math.max(1, MRP.SH(2)), h + MRP.SH(6))
	end
end

hook.Add("HUDPaint", "MRP_Livreur.Card", card)

