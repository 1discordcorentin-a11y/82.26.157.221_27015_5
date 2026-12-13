-- oink.industries
-- lua source: addons/mrp_billard/lua/mrp_billard/cl_jeu.lua


























local B = MRP_Billard
local C, G, Sim = B.Config, B.Geo, B.Sim
local E = B.E

local R = G.R
local ZB = G.ZBed + R

local function me() return LocalPlayer() end

local function etatDe(ent) return IsValid(ent) and B.Cl[ent:EntIndex()] or nil end

local function monTour(s)
	return s and (s.etat == E.VISE or s.etat == E.ATTENTE or s.etat == E.PLACE) and s.joueurs[s.tour] == me()
end

local function joue(s)
	return s and (s.joueurs[1] == me() or s.joueurs[2] == me())
end

local function nomDe(p) return IsValid(p) and p:Nick() or "?" end

 
 
 

B.Visee = B.Visee                      

local BLEND = 0.35

local function versBlanche(ent, s)
	 
	local p = s.vis[0] or s.pos[0]
	if not p then return 0 end
	local lp = ent:WorldToLocal(me():GetPos())
	local dx, dy = p[1] - lp.x, p[2] - lp.y
	if s.casse or dx * dx + dy * dy < 1 then return 0 end
	return math.deg(math.atan2(dy, dx))
end

function B.Viser(ent)
	local s = etatDe(ent)
	if not monTour(s) or B.Visee then return end
	B.Visee = {
		ent = ent, ang = versBlanche(ent, s), pitch = 16, dist = 34, recul = 0,
		t0 = RealTime(), viewAng = me():EyeAngles(), btn = {}, nextSend = 0,
		dessus = false,
	}
	if MRP.HideSelf then MRP.HideSelf("mrp_billard", true) end
	if MRP.World and MRP.World.Detach then MRP.World.Detach(ent) end
end

function B.SortirVisee(ent)
	local V = B.Visee
	if not V or (ent and V.ent ~= ent) or V.sortie then return end
	V.sortie = RealTime()
	V.charge = false
end

local function finirSortie()
	local V = B.Visee
	B.Visee = nil
	if MRP.HideSelf then MRP.HideSelf("mrp_billard", false) end
	if V and IsValid(V.ent) and B.Plaque then B.Plaque(V.ent) end
end

 
if B.Visee then finirSortie() end

function B.QueueLocale(ent)
	local V = B.Visee
	return V and V.ent == ent and not V.sortie
end

function B.ReculLocal(idx)
	local V = B.Visee
	if V and IsValid(V.ent) and V.ent:EntIndex() == idx then return V.reculTir end
end

 
 
 

local function guide(s, cx, cy, ang)
	local rad = math.rad(ang)
	local dx, dy = math.cos(rad), math.sin(rad)
	local best, hit = math.huge, nil
	local D = 2 * R
	for n = 1, 15 do
		local p = s.vis[n]
		if p then
			local vx, vy = p[1] - cx, p[2] - cy
			local along = vx * dx + vy * dy
			local perp2 = vx * vx + vy * vy - along * along
			if along > 0 and perp2 < D * D then
				local t = along - math.sqrt(D * D - perp2)
				if t < best then best, hit = t, n end
			end
		end
	end
	local lx, ly = G.L2 - R, G.W2 - R
	local tx = dx > 1e-6 and (lx - cx) / dx or (dx < -1e-6 and (-lx - cx) / dx or math.huge)
	local ty = dy > 1e-6 and (ly - cy) / dy or (dy < -1e-6 and (-ly - cy) / dy or math.huge)
	local tc = math.max(0, math.min(tx, ty))
	local out = { dx = dx, dy = dy }
	if hit and best < tc then
		local gx, gy = cx + dx * best, cy + dy * best
		local p = s.vis[hit]
		local ox, oy = p[1] - gx, p[2] - gy
		local L = math.sqrt(ox * ox + oy * oy)
		ox, oy = ox / L, oy / L
		local dot = dx * ox + dy * oy
		local tx2, ty2 = dx - dot * ox, dy - dot * oy
		local L2 = math.sqrt(tx2 * tx2 + ty2 * ty2)
		out.gx, out.gy, out.ball = gx, gy, hit
		out.obj = { p[1], p[2], ox, oy, dot }
		if L2 > 1e-3 then out.devie = { tx2 / L2, ty2 / L2, L2 } end
	else
		out.gx, out.gy = cx + dx * tc, cy + dy * tc
		out.rebond = { tx < ty and -dx or dx, tx < ty and dy or -dy }
	end
	return out
end

local function trait(ent, x1, y1, x2, y2, w, col)
	render.DrawBeam(ent:LocalToWorld(Vector(x1, y1, G.ZBed + 0.07)), ent:LocalToWorld(Vector(x2, y2, G.ZBed + 0.07)), w, 0, 1, col)
end

local function anneau(ent, x, y, r, w, col)
	local prev
	for i = 0, 24 do
		local a = i / 24 * math.pi * 2
		local p = ent:LocalToWorld(Vector(x + math.cos(a) * r, y + math.sin(a) * r, G.ZBed + 0.07))
		if prev then render.DrawBeam(prev, p, w, 0, 1, col) end
		prev = p
	end
end

local function couleurs()
	local B_ = MRP.Brand or {}
	return MRP.Fade(B_.Paper or color_white, 0.75), B_.Peach or color_white, B_.Coral or color_white
end

 
function B.DessinLocal(ent, s)
	local V = B.Visee
	if not V or V.ent ~= ent or V.sortie then return end

	if V.place then
		local ok = Sim.FreeSpot(G, s.pos, V.place[1], V.place[2], 0)
		local cs = B.BouleCS
		local wpos = ent:LocalToWorld(Vector(V.place[1], V.place[2], ZB))
		if IsValid(cs) then
			render.SetBlend(ok and 0.85 or 0.35)
			cs:SetPos(wpos)
			cs:SetAngles(ent:GetAngles())
			cs:SetSkin(0)
			cs:SetupBones()
			cs:DrawModel()
			render.SetBlend(1)
		end
		render.SetColorMaterial()
		local _, peach, coral = couleurs()
		anneau(ent, V.place[1], V.place[2], R + 0.25, 0.12, ok and peach or coral)
		return
	end

	if V.attente or s.etat == E.ROULE then return end
	local p = s.vis[0]
	if not p then return end

	B.DessinQueue(ent, p[1], p[2], V.ang, 1 + V.recul * 9, 1)

	local g = guide(s, p[1], p[2], V.ang)
	local paper, peach, coral = couleurs()
	render.SetColorMaterial()
	trait(ent, p[1] + g.dx * R, p[2] + g.dy * R, g.gx - g.dx * R * 0.9, g.gy - g.dy * R * 0.9, 0.09, paper)
	anneau(ent, g.gx, g.gy, R, 0.09, peach)
	if g.obj then
		local o = g.obj
		local len = 6 + 10 * o[5]
		trait(ent, o[1], o[2], o[1] + o[3] * len, o[2] + o[4] * len, 0.12, coral)
		if g.devie then
			local d = g.devie
			trait(ent, g.gx, g.gy, g.gx + d[1] * 5 * d[3], g.gy + d[2] * 5 * d[3], 0.07, paper)
		end
	elseif g.rebond then
		trait(ent, g.gx, g.gy, g.gx + g.rebond[1] * 6, g.gy + g.rebond[2] * 6, 0.07, paper)
	end
end

function B.CacheBalle(ent, n)
	local V = B.Visee
	return n == 0 and V and V.ent == ent and V.place ~= nil and not V.sortie
end

 
 
 

local function vueCible(V, s)
	local ent = V.ent
	if V.place or V.dessus then
		 
		 
		 
		local base = ent:LocalToWorld(Vector(0, 0, G.ZBed + 8))
		local tr = util.TraceHull({ start = base, endpos = base + ent:GetUp() * 104, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6),
			filter = function(e) return not (e:IsPlayer() or e == ent) end, mask = MASK_SOLID })
		local h = math.max(26, (tr.Hit and (tr.HitPos - base):Length() - 4 or 104)) + 8
		 
		local fov = math.Clamp(math.deg(2 * math.atan(56 / h)), 50, 120)
		return ent:LocalToWorld(Vector(0, 0, G.ZBed + h)), ent:LocalToWorldAngles(Angle(90, 90, 0)), fov
	end
	if V.figee then return V.figee[1], V.figee[2], 58 end

	local p = s.vis[0] or s.pos[0] or { -G.L2 / 2, 0 }
	local rad, pr = math.rad(V.ang), math.rad(V.pitch)
	local dx, dy = math.cos(rad), math.sin(rad)
	local ball = Vector(p[1], p[2], ZB)
	local camL = ball + Vector(-dx * math.cos(pr) * V.dist, -dy * math.cos(pr) * V.dist, math.sin(pr) * V.dist + 1.2)
	local lookL = ball + Vector(dx * V.dist * 0.45, dy * V.dist * 0.45, 0)

	local bw, cw = ent:LocalToWorld(ball), ent:LocalToWorld(camL)
	local tr = util.TraceHull({ start = bw + ent:GetUp() * 3, endpos = cw, mins = Vector(-2, -2, -2), maxs = Vector(2, 2, 2),
		filter = function(e) return not (e:IsPlayer() or e == ent) end, mask = MASK_SOLID })
	cw = tr.HitPos
	return cw, (ent:LocalToWorld(lookL) - cw):Angle(), 58
end

local function lisse(a, b, u)
	u = u * u * (3 - 2 * u)
	return a + (b - a) * u
end

hook.Add("CalcView", "MRP_Billard.Visee", function(ply, origin, angles, fov)
	local V = B.Visee
	if not V then return end
	local s = etatDe(V.ent)
	if not IsValid(V.ent) or not s then
		finirSortie()
		return
	end

	local pos, ang, f = vueCible(V, s)
	V.cam = V.cam or { pos, ang, f }
	 
	local k = math.min(1, FrameTime() * (V.dessus and 10 or 22))
	V.cam[1] = LerpVector(k, V.cam[1], pos)
	V.cam[2] = LerpAngle(k, V.cam[2], ang)
	V.cam[3] = Lerp(k, V.cam[3], f)

	local u
	if V.sortie then
		u = 1 - math.Clamp((RealTime() - V.sortie) / BLEND, 0, 1)
		if u <= 0 then
			finirSortie()
			return
		end
	else
		u = math.Clamp((RealTime() - V.t0) / BLEND, 0, 1)
	end
	u = u * u * (3 - 2 * u)
	return {
		origin = LerpVector(u, origin, V.cam[1]),
		angles = LerpAngle(u, angles, V.cam[2]),
		fov = lisse(fov, V.cam[3], u),
		drawviewer = false,
	}
end)

 
 
 

local function tirer(V)
	net.Start("mrp_billard.Tir")
		net.WriteEntity(V.ent)
		net.WriteFloat(V.ang)
		net.WriteUInt(math.floor(math.Clamp(V.recul, 0, 1) * 1023 + 0.5), 10)
	net.SendToServer()
	V.reculTir = V.recul
	V.attente = RealTime()
	V.figee = V.cam and { V.cam[1], V.cam[2] } or nil
	V.recul = 0
end

local function poser(V)
	net.Start("mrp_billard.Place")
		net.WriteEntity(V.ent)
		net.WriteFloat(V.place[1])
		net.WriteFloat(V.place[2])
	net.SendToServer()
	V.attente = RealTime()
end

local function quitterPartie(ent)
	if not IsValid(ent) then return end
	MRP.Confirm("Quitter la partie ?", "À deux, l'adversaire gagne la partie.", function()
		net.Start("mrp_billard.Action")
			net.WriteEntity(ent)
			MRP.Net.WriteString("quitter", 12)
		net.SendToServer()
	end, { confirmLabel = "Quitter", variant = "danger" })
end

hook.Add("InputMouseApply", "MRP_Billard.Visee", function(cmd, x, y)
	local V = B.Visee
	if not V or V.sortie then return end
	local s = etatDe(V.ent)
	if V.place then
		 
		local cam = V.cam and V.cam[2] or V.ent:LocalToWorldAngles(Angle(90, 90, 0))
		local right = V.ent:WorldToLocal(V.ent:GetPos() + cam:Right())
		local up = V.ent:WorldToLocal(V.ent:GetPos() + cam:Up())
		local k = 0.035 * (V.fine and 0.25 or 1)
		local px = V.place[1] + (right.x * x - up.x * y) * k
		local py = V.place[2] + (right.y * x - up.y * y) * k
		V.place[1] = math.Clamp(px, -G.L2 + R, G.L2 - R)
		V.place[2] = math.Clamp(py, -G.W2 + R, G.W2 - R)
	elseif V.charge then
		V.recul = math.Clamp(V.recul + y * 0.0022, 0, 1)
	elseif not V.attente and s and s.etat ~= E.ROULE then
		V.ang = (V.ang - x * 0.022 * (V.fine and 0.12 or 0.6)) % 360
		if not V.dessus then V.pitch = math.Clamp(V.pitch + y * 0.02, 6, 70) end
	end
	cmd:SetMouseX(0)
	cmd:SetMouseY(0)
	return true
end)

local function front(V, key, now)
	local was = V.btn[key]
	V.btn[key] = now
	return now and not was, (not now) and was
end

hook.Add("CreateMove", "MRP_Billard.Visee", function(cmd)
	local V = B.Visee
	if not V then return end
	if V.sortie then
		cmd:ClearButtons()
		cmd:ClearMovement()
		return
	end

	local s = etatDe(V.ent)
	if not s then
		cmd:ClearButtons()
		cmd:ClearMovement()
		return
	end
	local att = cmd:KeyDown(IN_ATTACK)
	local pAtt, rAtt = front(V, "att", att)
	local pAtt2 = front(V, "att2", cmd:KeyDown(IN_ATTACK2))
	local pUse = front(V, "use", cmd:KeyDown(IN_USE))
	local pReload = front(V, "reload", cmd:KeyDown(IN_RELOAD))
	V.fine = cmd:KeyDown(IN_SPEED)

	local wheel = cmd:GetMouseWheel()
	if wheel ~= 0 and not V.dessus and not V.place then V.dist = math.Clamp(V.dist - wheel * 3, 14, 80) end

	if pUse then
		B.SortirVisee()
	elseif pReload then
		quitterPartie(V.ent)
	elseif V.place then
		if pAtt and not V.attente and Sim.FreeSpot(G, s.pos, V.place[1], V.place[2], 0) then poser(V) end
	else
		if pAtt2 and not V.charge then V.dessus = not V.dessus end
	end
	if not V.place and not V.attente and s and s.etat ~= E.ROULE then
		if pAtt then
			V.charge, V.recul = true, 0
		elseif rAtt and V.charge then
			V.charge = false
			if V.recul > 0.015 then tirer(V) else V.recul = 0 end
		end
	end

	cmd:ClearButtons()
	cmd:ClearMovement()
	cmd:SetViewAngles(V.viewAng)
end)

hook.Add("PlayerBindPress", "MRP_Billard.Visee", function(_, bind, pressed)
	if not B.Visee or B.Visee.sortie then return end
	 
	if bind:find("invnext", 1, true) or bind:find("invprev", 1, true) or bind:find("slot", 1, true)
		or bind:find("lastinv", 1, true) or bind:find("+menu", 1, true) then
		return true
	end
end)

 
hook.Add("Think", "MRP_Billard.Visee", function()
	local V = B.Visee
	if not V or V.sortie then return end
	local ent = V.ent
	local s = etatDe(ent)
	if not IsValid(ent) or not s or not me():Alive() then return B.SortirVisee() end

	local rejeu = s.rejeu and not s.rejeu.fini
	if s.etat == E.PLACE and monTour(s) then
		if not V.place then
			local p = s.pos[0] or { -G.L2 / 2, 0 }
			V.place = { p[1], p[2] }
			V.attente, V.figee = nil, nil
		end
	elseif V.place and not V.attente then
		V.place = nil
	end
	if V.place and V.attente and s.etat ~= E.PLACE then V.place, V.attente = nil, nil end

	if V.attente and not rejeu and (s.etat == E.VISE or s.etat == E.ATTENTE) and RealTime() - V.attente > 0.4 then
		V.attente, V.figee = nil, nil                    
	end
	if not rejeu and not monTour(s) and s.etat ~= E.ROULE and (not V.attente or RealTime() - V.attente > 1) then
		return B.SortirVisee()                           
	end
	if V.attente and RealTime() - V.attente > 6 and s.etat ~= E.ROULE and not rejeu and not monTour(s) then
		return B.SortirVisee()
	end

	 
	if RealTime() > V.nextSend and not V.attente then
		local mode = V.place and 2 or (V.charge and 1 or 0)
		local sig = string.format("%.1f %.2f %d %.1f %.1f", V.ang, V.recul, mode, V.place and V.place[1] or 0, V.place and V.place[2] or 0)
		if sig ~= V.lastSig or RealTime() > (V.lastSent or 0) + 1 then
			V.lastSig, V.lastSent = sig, RealTime()
			net.Start("mrp_billard.Vise", true)
				net.WriteEntity(ent)
				net.WriteFloat(V.ang)
				net.WriteUInt(math.floor(V.recul * 255), 8)
				net.WriteUInt(mode, 2)
				net.WriteFloat(V.place and V.place[1] or 0)
				net.WriteFloat(V.place and V.place[2] or 0)
			net.SendToServer()
		end
		V.nextSend = RealTime() + 1 / C.ViseeHz
	end
end)

 
 
 

local function action(ent, quoi)
	net.Start("mrp_billard.Action")
		net.WriteEntity(ent)
		MRP.Net.WriteString(quoi, 12)
	net.SendToServer()
end

local A_JOUER = { label = "Jouer au billard", icon = "play", onUse = function(ent) action(ent, "jouer") end }
local A_VISER = { label = "Viser", icon = "target", tone = "success", onUse = function(ent) B.Viser(ent) end }
local A_QUITTER = { label = "Quitter la partie", icon = "users", onUse = function(ent) quitterPartie(ent) end }
local L_JOUER, L_VISER, L_QUITTER, L_RIEN = { A_JOUER }, { A_VISER }, { A_QUITTER }, {}

B.Plaques = B.Plaques or {}

function B.Plaque(ent)
	if not (MRP.World and MRP.World.Attach) then return end
	local opts = B.Plaques[ent:EntIndex()]
	if not opts or opts.ent ~= ent then
		opts = {
			ent = ent, icon = "star", title = "Billard", subtitle = "Table libre", center = true, select = true, speed = 6,
			actions = L_JOUER,
			update = function(plate, e)
				local s = etatDe(e)
				if not s then return end
				local p1, p2 = s.joueurs[1], s.joueurs[2]
				if s.etat == E.LIBRE then
					plate.subtitle, plate.tone = "Table libre", "default"
				elseif s.etat == E.ATTENTE then
					plate.subtitle, plate.tone = nomDe(p1) .. " cherche un adversaire", "info"
				elseif s.etat == E.FIN then
					plate.subtitle, plate.tone = s.message ~= "" and s.message or "Partie terminée", "success"
				elseif s.solo then
					plate.subtitle, plate.tone = nomDe(p1) .. " joue seul", "default"
				else
					plate.subtitle, plate.tone = nomDe(p1) .. " contre " .. nomDe(p2), "default"
				end
				local list
				if monTour(s) then
					list = L_VISER
				elseif joue(s) and s.etat ~= E.FIN then
					list = L_QUITTER
				elseif s.etat == E.LIBRE or (s.etat == E.ATTENTE and p1 ~= me()) then
					list = L_JOUER
				else
					list = L_RIEN
				end
				if plate.actions ~= list then plate.actions = list end
			end,
		}
		B.Plaques[ent:EntIndex()] = opts
	end
	MRP.World.Attach(ent, opts)
end

 
for _, ent in ipairs(ents.FindByClass(C.Class)) do
	if not (B.Visee and B.Visee.ent == ent) then B.Plaque(ent) end
end

 
 
 

local function boulePastille(St, n, cx, cy, r, tombee)
	local col = B.Teintes[n] or color_white
	local a = tombee and 0.22 or 1
	if n >= 9 then
		St.Circle(cx, cy, r, MRP.Brand.Paper, a)
		MRP.Draw.Circle(cx, cy, r * 0.72, MRP.Fade(col, a))
	else
		St.Circle(cx, cy, r, col, a)
	end
	if r >= MRP.SH(7) then
		MRP.Draw.Text(tostring(n), MRP.Font.HudMicro, cx, cy, MRP.Fade(St.InkOn(n >= 9 and col or col), a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function rangee(St, s, fam, x, cy, r, alignDroite)
	local gap = r * 2 + MRP.SH(3)
	local nums = {}
	if fam then
		for n = 1, 15 do if B.Regles.Famille(n) == fam then nums[#nums + 1] = n end end
		nums[#nums + 1] = 8
	end
	local w = #nums * gap
	local x0 = alignDroite and (x - w) or x
	for i, n in ipairs(nums) do
		local ok = s.pos[n] ~= nil
		if n == 8 then
			 
			boulePastille(St, n, x0 + (i - 0.5) * gap, cy, r, not ok)
		else
			boulePastille(St, n, x0 + (i - 0.5) * gap, cy, r, not ok)
		end
	end
	return w
end

local function hudPartie(s, ent)
	local St = MRP.Sticker
	local w, h = ScrW(), ScrH()
	local top = MRP.SH(26)
	local font, small = MRP.Font.HudTitle, MRP.Font.HudText
	local r = MRP.SH(8)
	local sep = MRP.SH(MRP.Space.SM)
	local ty = top + MRP.SH(10)

	local function nomPill(p, actif, x, alignDroite)
		local name = nomDe(p)
		local tw = MRP.TextWidth(name, font) + MRP.SH(10) * 2
		local ph = MRP.SH(22)
		local px = alignDroite and (x - tw) or x
		St.Pill(px, ty - ph / 2, tw, ph, actif and MRP.Brand.Coral or MRP.Color.OverlayBg)
		St.Text(name, font, px + tw / 2, ty, actif and St.InkOn(MRP.Brand.Coral) or MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return tw
	end

	local enJeu = s.etat == E.VISE or s.etat == E.PLACE or s.etat == E.ATTENTE
	if s.solo or s.etat == E.ATTENTE or not s.joueurs[2] then
		local p = s.joueurs[1]
		local nw = MRP.TextWidth(nomDe(p), font) + MRP.SH(20)
		local fam = s.familles[1]
		local rw = fam and (8 * (r * 2 + MRP.SH(3))) or MRP.TextWidth("Table ouverte", small)
		local x = (w - nw - sep - rw) / 2
		nomPill(p, enJeu, x, false)
		if fam then rangee(St, s, fam, x + nw + sep, ty, r, false)
		else St.Text("Table ouverte", small, x + nw + sep, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	else
		local mid = w / 2
		local vs = "contre"
		St.Text(vs, small, mid, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local half = MRP.TextWidth(vs, small) / 2 + sep
		local w1 = nomPill(s.joueurs[1], enJeu and s.tour == 1, mid - half, true)
		local w2 = nomPill(s.joueurs[2], enJeu and s.tour == 2, mid + half, false)
		local f1, f2 = s.familles[1], s.familles[2]
		if f1 then rangee(St, s, f1, mid - half - w1 - sep, ty, r, true)
		else St.Text("Table ouverte", small, mid - half - w1 - sep, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
		if f2 then rangee(St, s, f2, mid + half + w2 + sep, ty, r, false) end
	end

	 
	local y2 = ty + MRP.SH(24)
	if enJeu and s.echeance and not s.solo then
		local left = math.max(0, math.ceil(s.echeance - CurTime()))
		if left <= 20 then
			St.Text(left .. " s pour jouer", small, w / 2, y2, left <= 10 and MRP.Brand.Coral or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			y2 = y2 + MRP.SH(20)
		end
	end

	 
	if s.message ~= "" and s.msgT and RealTime() - s.msgT < 5 then
		local age = RealTime() - s.msgT
		St.Mark("mrp_billard.msg")
		local pushed = St.Push(w / 2, y2, 1 + 0.12 * St.Bounce(age, 0.35))
		St.Text(s.message, MRP.Font.HudStrong, w / 2, y2, MRP.Fade(MRP.Color.OverlayText, math.Clamp(5 - age, 0, 1)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		St.Pop(pushed)
	end
end

local function cle(bind, defaut)
	return (MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind(bind, defaut)) or defaut
end

local function hudVisee(V)
	local St = MRP.Sticker
	local w, h = ScrW(), ScrH()
	local y = h - MRP.SH(70)
	local font = MRP.Font.HudText
	local gap, sep = MRP.SH(6), MRP.SH(16)

	local items
	if V.place then
		items = { { cle("+attack", "Clic gauche"), "Poser la blanche" }, { cle("+speed", "Maj"), "Précision" }, { cle("+use", "E"), "Lever les yeux" } }
	elseif V.attente then
		items = {}
	else
		items = {
			{ cle("+attack", "Clic gauche"), "Tenir et tirer la souris : frapper" },
			{ cle("+attack2", "Clic droit"), V.dessus and "Vue de la queue" or "Vue de dessus" },
			{ cle("+speed", "Maj"), "Visée fine" },
			{ cle("+use", "E"), "Lever les yeux" },
			{ cle("+reload", "R"), "Quitter" },
		}
	end
	local total = 0
	for _, it in ipairs(items) do
		it.kw = MRP.TextWidth(it[1], MRP.Font.HudStrong) + MRP.SH(6) * 2
		it.tw = MRP.TextWidth(it[2], font)
		total = total + it.kw + gap + it.tw + sep
	end
	local x = (w - total + sep) / 2
	for _, it in ipairs(items) do
		St.Key(it[1], x, y, false)
		St.Text(it[2], font, x + it.kw + gap, y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + it.kw + gap + it.tw + sep
	end

	 
	if V.charge or (V.recul > 0) then
		local bw, bh = MRP.SH(260), MRP.SH(14)
		local bx, by = (w - bw) / 2, y - MRP.SH(40)
		St.Pill(bx, by, bw, bh, MRP.Color.OverlayBg)
		local f = math.Clamp(V.recul, 0, 1)
		if f > 0.003 then
			local inset = bh * 0.18
			local ih = bh - inset * 2
			MRP.Draw.GradientRounded(bx + inset, by + inset, math.max((bw - inset * 2) * f, ih), ih, ih / 2, MRP.Grad.Ruban, 0)
		end
		St.Text("Force " .. math.floor(f * 100 + 0.5) .. " %", MRP.Font.HudStrong, w / 2, by - MRP.SH(12), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function hudInvite(s)
	local St = MRP.Sticker
	local w, h = ScrW(), ScrH()
	local y = h - MRP.SH(70)
	local k = cle("+use", "E")
	local txt = s.etat == E.PLACE and "À vous : blanche en main, regardez la table" or "À vous de jouer : regardez la table"
	local kw = MRP.TextWidth(k, MRP.Font.HudStrong) + MRP.SH(12)
	local tw = MRP.TextWidth(txt, MRP.Font.HudText)
	local x = (w - kw - MRP.SH(6) - tw) / 2
	St.Key(k, x, y, true)
	St.Text(txt, MRP.Font.HudText, x + kw + MRP.SH(6), y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function tableProche()
	local V = B.Visee
	if V and IsValid(V.ent) then return V.ent end
	local best, bd
	 
	local it, st, i0
	if MRP.EachOfClass then it, st, i0 = MRP.EachOfClass(C.Class) else it, st, i0 = ipairs(ents.FindByClass(C.Class)) end
	for _, ent in it, st, i0 do
		local s = etatDe(ent)
		if s and (joue(s) or (s.etat ~= E.LIBRE and EyePos():DistToSqr(ent:GetPos()) < 260 * 260)) then
			local d = EyePos():DistToSqr(ent:GetPos())
			if joue(s) then d = d - 1e9 end
			if not bd or d < bd then best, bd = ent, d end
		end
	end
	return best
end

local function hud()
	local ent = tableProche()
	if not IsValid(ent) then return end
	local s = etatDe(ent)
	if not s or s.etat == E.LIBRE then return end
	hudPartie(s, ent)
	local V = B.Visee
	if V and V.ent == ent and not V.sortie then
		hudVisee(V)
	elseif monTour(s) and EyePos():DistToSqr(ent:GetPos()) < 300 * 300 then
		hudInvite(s)
	end
end

hook.Add("HUDPaint", "MRP_Billard.Hud", function()
	if not (MRP.Sticker and MRP.Draw and MRP.Draw.Screen) then return end
	MRP.Draw.Screen(hud)
end)

 
hook.Add("HUDShouldDraw", "MRP_Billard.Visee", function(name)
	local V = B.Visee
	if V and not V.sortie and (name == "CHudCrosshair" or name == "CHudWeaponSelection") then return false end
end)

