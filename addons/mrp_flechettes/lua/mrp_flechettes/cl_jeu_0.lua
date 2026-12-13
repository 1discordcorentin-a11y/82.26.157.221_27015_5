-- oink.industries
-- lua source: addons/mrp_flechettes/lua/mrp_flechettes/cl_jeu.lua



























local F = MRP_Flechettes
local C, G, Rg = F.Config, F.Geo, F.Regles
local E = F.E

local function me() return LocalPlayer() end

local function etatDe(ent) return IsValid(ent) and F.Cl[ent:EntIndex()] or nil end

local function monTour(s)
	return s and (s.etat == E.VISE or s.etat == E.ATTENTE) and s.joueurs[s.tour] == me()
end

local function joue(s)
	return s and (s.joueurs[1] == me() or s.joueurs[2] == me())
end

local function nomDe(p) return IsValid(p) and p:Nick() or "?" end

local function cle(bind, defaut)
	return (MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind(bind, defaut)) or defaut
end

local function avertir(texte)
	if MRP.Notify then MRP.Notify(texte, "warning") end
end

 
function F.DerriereLaLigneLocal(ent)
	if not IsValid(ent) then return false end
	local lp = ent:WorldToLocal(me():GetPos())
	return lp.x >= G.OCHE_X + G.OCHE_D - 4 and lp.x <= G.OCHE_X + C.Recul and math.abs(lp.y) <= C.LargeurTir and math.abs(lp.z) < 40
end

 
 
 

F.Visee = F.Visee
local BLEND = 0.3

function F.Viser(ent)
	local s = etatDe(ent)
	if not monTour(s) or F.Visee then return end
	if not F.DerriereLaLigneLocal(ent) then return avertir("Placez-vous derrière la ligne de tir, sur le tapis.") end
	F.Visee = { ent = ent, t0 = RealTime(), fov = 26, btn = {}, arme = false }
	if MRP.World and MRP.World.Detach then MRP.World.Detach(ent) end
end

function F.SortirVisee(ent)
	local V = F.Visee
	if not V or (ent and V.ent ~= ent) or V.sortie then return end
	V.sortie = RealTime()
	V.arme = false
end

local function finirSortie()
	local V = F.Visee
	F.Visee = nil
	if V and IsValid(V.ent) and F.Plaque then F.Plaque(V.ent) end
end

 
if F.Visee then finirSortie() end

 
local function pointVise(ent)
	local o = ent:WorldToLocal(me():EyePos())
	local d = ent:WorldToLocalAngles(me():EyeAngles()):Forward()
	if d.x > -0.05 then return nil end
	local t = (G.XF - o.x) / d.x
	local p = o + d * t
	return p.y, p.z - G.ZC
end

 
local function reticule(V, s)
	local u, v = pointVise(V.ent)
	if not u then return nil end
	if not V.arme then return u, v, u, v end
	local du, dv = F.Derive(V.graine or s.graine, RealTime() - V.tArme)
	return u + du, v + dv, u, v
end

 
function F.MainLocale()
	local V = F.Visee
	if not V then return nil end
	local a = me():EyeAngles()
	return me():EyePos() + a:Forward() * 10 + a:Right() * 3.5 - a:Up() * 3.5
end

 
 
 

local function anneau(ent, u, v, r, w, col, n)
	n = n or 28
	local prev
	for i = 0, n do
		local a = i / n * math.pi * 2
		local p = ent:LocalToWorld(Vector(G.XF + 0.09, u + math.cos(a) * r, G.ZC + v + math.sin(a) * r))
		if prev then render.DrawBeam(prev, p, w, 0, 1, col) end
		prev = p
	end
end

local function couleurs()
	local B_ = MRP.Brand or {}
	return MRP.Fade(B_.Paper or color_white, 0.8), B_.Peach or color_white, B_.Coral or color_white
end

function F.DessinLocal(ent, s)
	local V = F.Visee
	if not V or V.ent ~= ent or V.sortie or V.attente then return end
	if not (s.etat == E.VISE or s.etat == E.ATTENTE) then return end
	local ru, rv, au, av = reticule(V, s)
	if not ru then return end
	local paper, peach, coral = couleurs()
	render.SetColorMaterial()
	if V.arme then
		anneau(ent, au, av, 0.12, 0.03, paper, 12)
		anneau(ent, ru, rv, F.Amplitude(RealTime() - V.tArme) * 0.6 + 0.18, 0.05, coral)
		anneau(ent, ru, rv, 0.06, 0.06, peach, 10)
	else
		anneau(ent, au, av, 0.35, 0.04, paper)
		anneau(ent, au, av, 0.05, 0.05, paper, 8)
	end
end

 
 
 

local function lisse(a, b, u)
	u = u * u * (3 - 2 * u)
	return a + (b - a) * u
end

hook.Add("CalcView", "MRP_Flechettes.Visee", function(ply, origin, angles, fov)
	local V = F.Visee
	if not V then return end
	if not IsValid(V.ent) or not etatDe(V.ent) then
		finirSortie()
		return
	end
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
	V.fovVu = Lerp(math.min(1, FrameTime() * 10), V.fovVu or V.fov, V.fov)
	return { origin = origin, angles = angles, fov = lisse(fov, V.fovVu, u), drawviewer = false }
end)

 
hook.Add("AdjustMouseSensitivity", "MRP_Flechettes.Visee", function()
	local V = F.Visee
	if not V or V.sortie then return end
	return math.Clamp((V.fovVu or V.fov) / 75, 0.12, 1)
end)

 
 
 

local function lancer(V, s, tenu)
	local _, _, u, v = reticule(V, s)
	if not u then return end
	net.Start("mrp_flechettes.Lancer")
		net.WriteEntity(V.ent)
		net.WriteFloat(u)
		net.WriteFloat(v)
		net.WriteFloat(tenu)
	net.SendToServer()
	V.attente = RealTime()
	V.lancerVu = s.lancer
end

local function quitterPartie(ent)
	if not IsValid(ent) then return end
	MRP.Confirm("Quitter la partie ?", "À deux, l'adversaire gagne la partie.", function()
		net.Start("mrp_flechettes.Action")
			net.WriteEntity(ent)
			MRP.Net.WriteString("quitter", 12)
		net.SendToServer()
	end, { confirmLabel = "Quitter", variant = "danger" })
end

local function front(V, key, now)
	local was = V.btn[key]
	V.btn[key] = now
	return now and not was, (not now) and was
end

hook.Add("CreateMove", "MRP_Flechettes.Visee", function(cmd)
	local V = F.Visee
	if not V then return end
	if V.sortie then
		cmd:ClearButtons()
		cmd:ClearMovement()
		return
	end
	local s = etatDe(V.ent)
	local pAtt, rAtt = front(V, "att", cmd:KeyDown(IN_ATTACK))
	local pAtt2 = front(V, "att2", cmd:KeyDown(IN_ATTACK2))
	local pUse = front(V, "use", cmd:KeyDown(IN_USE))
	local pReload = front(V, "reload", cmd:KeyDown(IN_RELOAD))
	local wheel = cmd:GetMouseWheel()
	if wheel ~= 0 then V.fov = math.Clamp(V.fov - wheel * 3, 14, 50) end

	if pUse then
		F.SortirVisee()
	elseif pReload then
		quitterPartie(V.ent)
	elseif s and monTour(s) and not V.attente and #s.fleches < Rg.PAR_VOLEE then
		if pAtt then
			V.arme, V.tArme, V.graine = true, RealTime(), s.graine
		elseif rAtt and V.arme then
			V.arme = false
			local tenu = RealTime() - V.tArme
			if tenu > 0.08 then lancer(V, s, tenu) end
		elseif pAtt2 and V.arme then
			V.arme = false
		end
	elseif V.arme and (rAtt or not s or not monTour(s)) then
		V.arme = false
	end

	cmd:ClearButtons()
	cmd:ClearMovement()
end)

hook.Add("PlayerBindPress", "MRP_Flechettes.Visee", function(_, bind)
	if not F.Visee or F.Visee.sortie then return end
	 
	if bind:find("invnext", 1, true) or bind:find("invprev", 1, true) or bind:find("slot", 1, true)
		or bind:find("lastinv", 1, true) or bind:find("+menu", 1, true) then
		return true
	end
end)

 
hook.Add("Think", "MRP_Flechettes.Visee", function()
	local V = F.Visee
	if not V or V.sortie then return end
	local ent = V.ent
	local s = etatDe(ent)
	if not IsValid(ent) or not s or not me():Alive() then return F.SortirVisee() end
	if V.attente and (s.lancer ~= V.lancerVu or RealTime() - V.attente > 1.5) then V.attente = nil end
	if not V.attente and s.etat ~= E.PAUSE and not monTour(s) then
		 
		V.passe = V.passe or RealTime()
		if RealTime() - V.passe > C.Vol + 0.6 then return F.SortirVisee() end
	else
		V.passe = nil
	end
	if not F.DerriereLaLigneLocal(ent) then return F.SortirVisee() end
end)

 
 
 

local function action(ent, quoi)
	net.Start("mrp_flechettes.Action")
		net.WriteEntity(ent)
		MRP.Net.WriteString(quoi, 12)
	net.SendToServer()
end

local A_501 = { label = "Jouer au 501", icon = "play", onUse = function(ent) action(ent, "501") end }
local A_HORLOGE = { label = "Tour de l'horloge", icon = "clock", onUse = function(ent) action(ent, "horloge") end }
local A_REJOINDRE = { label = "Rejoindre la partie", icon = "users", onUse = function(ent) action(ent, "rejoindre") end }
local A_LANCER = { label = "Lancer", icon = "target", tone = "success", onUse = function(ent) F.Viser(ent) end }
 
local A_SEUL = { label = "Lancer seul", icon = "target", onUse = function(ent) F.Viser(ent) end }
local A_QUITTER = { label = "Quitter la partie", icon = "users", onUse = function(ent) quitterPartie(ent) end }
local L_LIBRE, L_REJOINDRE, L_LANCER, L_QUITTER, L_RIEN = { A_501, A_HORLOGE }, { A_REJOINDRE }, { A_LANCER, A_QUITTER }, { A_QUITTER }, {}
local L_SEUL = { A_SEUL, A_QUITTER }

F.Plaques = F.Plaques or {}

function F.Plaque(ent)
	if not (MRP.World and MRP.World.Attach) then return end
	local opts = F.Plaques[ent:EntIndex()]
	if not opts or opts.ent ~= ent then
		opts = {
			ent = ent, icon = "target", title = "Fléchettes", subtitle = "Cible libre", center = true, select = true, speed = 6,
			maxDist = 190, actions = L_LIBRE,
			update = function(plate, e)
				local s = etatDe(e)
				if not s then return end
				local p1, p2 = s.joueurs[1], s.joueurs[2]
				local mode = Rg.NOMS[s.mode] or "501"
				if s.etat == E.LIBRE then
					plate.subtitle, plate.tone = "Cible libre", "default"
				elseif s.etat == E.ATTENTE then
					plate.subtitle, plate.tone = nomDe(p1) .. " attend un adversaire (" .. mode .. ")", "info"
				elseif s.etat == E.FIN then
					plate.subtitle, plate.tone = s.message ~= "" and s.message or "Partie terminée", "success"
				elseif s.solo then
					plate.subtitle, plate.tone = nomDe(p1) .. " joue seul (" .. mode .. ")", "default"
				else
					plate.subtitle, plate.tone = nomDe(p1) .. " contre " .. nomDe(p2) .. " (" .. mode .. ")", "default"
				end
				local list
				if monTour(s) then
					list = s.etat == E.ATTENTE and L_SEUL or L_LANCER
				elseif joue(s) and s.etat ~= E.FIN then
					list = L_QUITTER
				elseif s.etat == E.LIBRE then
					list = L_LIBRE
				elseif s.etat == E.ATTENTE and p1 ~= me() then
					list = L_REJOINDRE
				else
					list = L_RIEN
				end
				if plate.actions ~= list then plate.actions = list end
			end,
		}
		F.Plaques[ent:EntIndex()] = opts
	end
	MRP.World.Attach(ent, opts)
end

 
for _, ent in ipairs(ents.FindByClass(C.Class)) do
	if not (F.Visee and F.Visee.ent == ent) then F.Plaque(ent) end
end

 
 
 
 
 
 
 
 
 

local function scoreDe(s, j)
	if s.mode == Rg.HORLOGE then
		local c = s.cibles[j] or 1
		if c > Rg.TAUREAU then return "Fini" end
		if c == Rg.TAUREAU then return "Taureau" end
		return tostring(c)
	end
	return tostring(s.scores[j] or Rg.DEPART)
end

 
local function lignes(texte, font, maxW)
	local out, cur = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = cur == "" and mot or (cur .. " " .. mot)
		if cur ~= "" and MRP.TextWidth(essai, font) > maxW then
			out[#out + 1] = cur
			cur = mot
			if #out >= 3 then return out end
		else
			cur = essai
		end
	end
	if cur ~= "" and #out < 3 then out[#out + 1] = cur end
	return out
end

 
local function court(texte, font, maxW)
	if MRP.TextWidth(texte, font) <= maxW then return texte end
	local n = utf8 and utf8.len(texte) or #texte
	while n > 1 do
		n = n - 1
		local t = (utf8 and utf8.offset and string.sub(texte, 1, (utf8.offset(texte, n + 1) or (#texte + 1)) - 1) or string.sub(texte, 1, n)) .. "…"
		if MRP.TextWidth(t, font) <= maxW then return t end
	end
	return texte
end

F.HUDRect = F.HUDRect or {}

local function hudPartie(s)
	local St = MRP.Sticker
	local rect = F.HUDRect
	rect.visible = false                                

	local margin = MRP_HUD and MRP_HUD.Config and MRP.SH(MRP_HUD.Config.MarginX) or MRP.SH(MRP.Space.MD)
	local dessous = MRP_HUD and MRP_HUD.TopLeftBottom and MRP_HUD.TopLeftBottom()
	local x = margin
	local y = dessous and (dessous + MRP.SH(MRP.Space.MD))
		or (MRP_HUD and MRP_HUD.TopLeftY and MRP_HUD.TopLeftY()) or MRP.SH(MRP.Space.MD)
	local w = MRP.SH(267)
	local iconD, gap = MRP.SH(34), MRP.SH(10)
	local textX = x + iconD + gap
	local droite = x + w
	local innerW = droite - textX
	local headH = MRP.SH(19)
	local enJeu = s.etat == E.VISE or s.etat == E.ATTENTE or s.etat == E.PAUSE

	 
	local age = s.msgT and (RealTime() - s.msgT) or 10
	local pushed = St.Push(x + iconD / 2, y + iconD / 2, 1 + 0.3 * St.Bounce(age, 0.35))
	St.Icon("target", x + iconD / 2, y + iconD / 2, iconD, MRP.Brand.Peach)
	St.Pop(pushed)

	 
	local titre = "Fléchettes - " .. (Rg.NOMS[s.mode] or "501")
	St.Text(titre, MRP.Font.HudMicro, textX, y + headH / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if s.etat == E.VISE and s.echeance and not s.solo then
		local left = math.max(0, math.ceil(s.echeance - CurTime()))
		if left <= 15 then
			local txt = left .. " s"
			local pw = MRP.TextWidth(txt, MRP.Font.HudStrong) + MRP.SH(10) + MRP.SH(4.5) + MRP.SH(8) * 2
			local fill = left <= 8 and MRP.Color.Danger or MRP.Color.OverlayBg
			local fg = left <= 8 and St.InkOn(fill) or MRP.Color.OverlayText
			St.Pill(droite - pw, y, pw, headH, fill)
			MRP.Icon("clock", droite - pw + MRP.SH(8), y + (headH - MRP.SH(10)) / 2, MRP.SH(10), fg)
			MRP.Draw.Text(txt, MRP.Font.HudStrong, math.Round(droite - MRP.SH(8)), math.Round(y + headH / 2), fg,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
	local ry = y + headH + MRP.SH(4)

	 
	local rowH = MRP.SH(24)
	local cols = (s.solo or not s.joueurs[2]) and { 1 } or { 1, 2 }
	for _, j in ipairs(cols) do
		local cy = ry + rowH / 2
		local actif = enJeu and s.tour == j and s.etat ~= E.PAUSE
		local score = scoreDe(s, j)
		local sw = MRP.TextWidth(score, MRP.Font.HudValue)
		St.Circle(textX + MRP.SH(5), cy, MRP.SH(5), F.Teintes.Ailettes[(s.solo and 1 or j)])
		local nx = textX + MRP.SH(20)
		local name = court(nomDe(s.joueurs[j]), MRP.Font.HudStrong, droite - nx - sw - MRP.SH(22))
		local tw = MRP.TextWidth(name, MRP.Font.HudStrong)
		if actif then St.Pill(nx - MRP.SH(7), cy - MRP.SH(10), tw + MRP.SH(14), MRP.SH(20), MRP.Brand.Coral) end
		St.Text(name, MRP.Font.HudStrong, nx, cy, actif and St.InkOn(MRP.Brand.Coral) or MRP.Color.OverlayText,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		St.Text(score, MRP.Font.HudValue, droite, cy, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		ry = ry + rowH + MRP.SH(2)
	end
	if s.mode == Rg.M501 and s.doubleFin then
		local txt = "Double pour finir"
		local tw = MRP.TextWidth(txt, MRP.Font.HudMicro) + MRP.SH(8) * 2
		St.Pill(textX, ry, tw, MRP.SH(16), MRP.Color.OverlayBg)
		MRP.Draw.Text(txt, MRP.Font.HudMicro, math.Round(textX + tw / 2), math.Round(ry + MRP.SH(8)), MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		ry = ry + MRP.SH(16) + MRP.SH(6)
	end

	 
	if (s.etat == E.VISE or s.etat == E.PAUSE) or #s.fleches > 0 then
		local cw, ch, g = MRP.SH(44), MRP.SH(20), MRP.SH(5)
		local total = 0
		for k = 1, Rg.PAR_VOLEE do
			local f = s.fleches[k]
			local bx = textX + (k - 1) * (cw + g)
			local cy = ry + ch / 2
			if f and not f.vol then
				local seg = F.SegmentDe(f)
				total = total + seg.pts
				local fort = seg.mult == 3 or (seg.n == 25 and seg.mult == 2)
				local fill = fort and MRP.Brand.Peach or MRP.Color.OverlayBg
				St.Pill(bx, ry, cw, ch, fill)
				St.Text(Rg.Court(seg), MRP.Font.HudStrong, bx + cw / 2, cy, fort and St.InkOn(fill) or MRP.Color.OverlayText,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				St.Pill(bx, ry, cw, ch, MRP.Color.OverlayBg, 0.45)
			end
		end
		if s.mode == Rg.M501 and total > 0 then
			St.Text("= " .. total, MRP.Font.HudStrong, droite, ry + ch / 2, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		ry = ry + ch + MRP.SH(6)
	end

	 
	if s.message ~= "" and s.msgT and age < 5 then
		local a = math.Clamp(5 - age, 0, 1)
		local lineH = MRP.LineHeight and MRP.LineHeight("HudText", 1.25) or MRP.SH(17)
		for i, l in ipairs(lignes(s.message, MRP.Font.HudText, innerW)) do
			St.Text(l, MRP.Font.HudText, textX, ry + (i - 1) * lineH + lineH / 2, MRP.Fade(MRP.Color.OverlaySoft, a),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			ry = ry + lineH
		end
	end

	 
	rect.x, rect.y, rect.w = x, y, w
	rect.h = math.max(iconD, ry - y)
	rect.visible, rect.frame = true, FrameNumber()
	if MRP_HUD and MRP_HUD.TopLeftColumn then MRP_HUD.TopLeftColumn.flechettes = rect end
end

local function rangeeTouches(items, y)
	local St = MRP.Sticker
	local w = ScrW()
	local font = MRP.Font.HudText
	local gap, sep = MRP.SH(6), MRP.SH(16)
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
end

local function hudVisee(V, s)
	local St = MRP.Sticker
	local w, h = ScrW(), ScrH()
	local y = h - MRP.SH(70)
	if V.arme then
		rangeeTouches({ { cle("+attack", "Clic gauche"), "Relâcher : lancer" }, { cle("+attack2", "Clic droit"), "Baisser le bras" } }, y)
		 
		local t = RealTime() - V.tArme
		local f = F.Stabilite(t)
		local bw, bh = MRP.SH(260), MRP.SH(14)
		local bx, by = (w - bw) / 2, y - MRP.SH(40)
		St.Pill(bx, by, bw, bh, MRP.Color.OverlayBg)
		if f > 0.003 then
			local inset = bh * 0.18
			local ih = bh - inset * 2
			MRP.Draw.GradientRounded(bx + inset, by + inset, math.max((bw - inset * 2) * f, ih), ih, ih / 2, MRP.Grad.Ruban, 0)
		end
		local mot = t < C.Calme * 0.6 and "La main se pose…" or (t > C.Tenue and "Ça tremble : lâchez !" or "Stable")
		St.Text(mot, MRP.Font.HudStrong, w / 2, by - MRP.SH(12), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif not V.attente then
		rangeeTouches({
			{ cle("+attack", "Clic gauche"), "Tenir pour armer, relâcher pour lancer" },
			{ cle("+use", "E"), "Lever les yeux" },
			{ cle("+reload", "R"), "Quitter" },
		}, y)
	end
	 
	local reste = Rg.PAR_VOLEE - #s.fleches
	local r = MRP.SH(6)
	for k = 1, Rg.PAR_VOLEE do
		St.Circle(w / 2 + (k - 2) * r * 3, y - MRP.SH(V.arme and 78 or 32), r, F.Teintes.Ailettes[(s.solo and 1 or s.tour)], k <= reste and 1 or 0.2)
	end
end

local function hudInvite(s, ent)
	local St = MRP.Sticker
	local w, h = ScrW(), ScrH()
	local y = h - MRP.SH(70)
	local k = cle("+use", "E")
	local txt
	if s.etat == E.ATTENTE then
		 
		txt = "En attente d'un adversaire : il doit rejoindre avant votre premier lancer"
		k = nil
	elseif F.DerriereLaLigneLocal(ent) then
		txt = "À vous de lancer : regardez la cible"
	else
		txt = "À vous de lancer : placez-vous derrière la ligne de tir"
		k = nil
	end
	local tw = MRP.TextWidth(txt, MRP.Font.HudText)
	if k then
		local kw = MRP.TextWidth(k, MRP.Font.HudStrong) + MRP.SH(12)
		local x = (w - kw - MRP.SH(6) - tw) / 2
		St.Key(k, x, y, true)
		St.Text(txt, MRP.Font.HudText, x + kw + MRP.SH(6), y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		St.Text(txt, MRP.Font.HudText, w / 2, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function cibleProche()
	local V = F.Visee
	if V and IsValid(V.ent) then return V.ent end
	local best, bd
	local portee = F.PorteeSpectateurs and F.PorteeSpectateurs() or 400
	local it, st, i0
	if MRP.EachOfClass then it, st, i0 = MRP.EachOfClass(C.Class) else it, st, i0 = ipairs(ents.FindByClass(C.Class)) end
	for _, ent in it, st, i0 do
		local s = etatDe(ent)
		if s then
			local d = EyePos():DistToSqr(ent:LocalToWorld(Vector(G.OCHE_X * 0.5, 0, G.ZC * 0.5)))
			if joue(s) or (s.etat ~= E.LIBRE and d < portee * portee) then
				if joue(s) then d = d - 1e9 end
				if not bd or d < bd then best, bd = ent, d end
			end
		end
	end
	return best
end

local function hud()
	local ent = cibleProche()
	if not IsValid(ent) then return end
	local s = etatDe(ent)
	if not s or s.etat == E.LIBRE then return end
	hudPartie(s)
	local V = F.Visee
	if V and V.ent == ent and not V.sortie then
		hudVisee(V, s)
	elseif monTour(s) then
		hudInvite(s, ent)
	end
end

hook.Add("HUDPaint", "MRP_Flechettes.Hud", function()
	if not (MRP.Sticker and MRP.Draw and MRP.Draw.Screen) then return end
	MRP.Draw.Screen(hud)
end)

 
hook.Add("HUDShouldDraw", "MRP_Flechettes.Visee", function(name)
	local V = F.Visee
	if V and not V.sortie and (name == "CHudCrosshair" or name == "CHudWeaponSelection") then return false end
end)

