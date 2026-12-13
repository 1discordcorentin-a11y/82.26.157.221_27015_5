-- oink.industries
-- lua source: addons/mrp_flechettes/lua/mrp_flechettes/cl_rendu.lua















local F = MRP_Flechettes
local C, G, Rg = F.Config, F.Geo, F.Regles
local E = { LIBRE = 0, ATTENTE = 1, VISE = 2, PAUSE = 3, FIN = 4 }
F.E = E
local SUP = { [0] = "sisal", "liege", "dehors", "fil" }

F.Cl = F.Cl or {}

local RATE = { n = 0, mult = 0, pts = 0 }

local function etat(idx)
	local s = F.Cl[idx]
	if not s then
		s = { version = -1, etat = E.LIBRE, mode = 0, joueurs = {}, fleches = {}, scores = { 501, 501 }, cibles = { 1, 1 },
			volees = { 0, 0 }, lances = { 0, 0 }, tour = 1, voleeDe = 1, message = "", lancer = -1, graine = 0 }
		F.Cl[idx] = s
	end
	return s
end
F.ClEtat = etat

 
function F.SegmentDe(f)
	if f.sup ~= "sisal" then return RATE end
	return Rg.Segment(G, f.u, f.v)
end

 
 
 

local sonOk = {}
local function son(path, wpos, vol, pitch)
	if not path then return end
	if sonOk[path] == nil then sonOk[path] = file.Exists("sound/" .. path, "GAME") end
	if not sonOk[path] then return end
	sound.Play(path, wpos, 70, pitch or 100, math.Clamp(vol or 1, 0.05, 1))
end

 
 
 

 
local function inclinaison(inc)
	local p = 6 + (inc % 16) * 0.9
	local y = ((math.floor(inc / 16) % 16) - 7.5) * 0.9
	return p, y, (inc * 37) % 360
end

 
local function posePlantee(f)
	local p, y, r = inclinaison(f.inc)
	if f.sup == "sisal" or f.sup == "liege" then
		local x = (f.sup == "sisal" and G.XF or G.XCORK) - G.DART_IN
		return Vector(x, f.u, G.ZC + f.v), Angle(p, 180 + y, r)
	end
	 
	local x = 3 + (f.inc % 23) * 0.6
	local yy = math.Clamp(f.u * 0.7, -G.MAT_W2 + 2, G.MAT_W2 - 2)
	return Vector(x + 3, yy, 0.16 + 0.52), Angle(-4, (f.inc * 53) % 360, 45)
end

 
local function pointImpact(f)
	if f.sup == "sisal" then return Vector(G.XF, f.u, G.ZC + f.v) end
	if f.sup == "liege" then return Vector(G.XCORK, f.u, G.ZC + f.v) end
	if f.sup == "fil" then return Vector(G.XF + 0.1, f.u, G.ZC + f.v) end
	local inCab = math.abs(f.u) < G.CAB_W2 and f.v > G.CAB_Z0 - G.ZC and f.v < G.CAB_Z1 - G.ZC
	return Vector(inCab and G.CAB_D or 0.2, f.u, G.ZC + f.v)
end

 
 
 

 
function F.MainDe(ply)
	if not IsValid(ply) then return nil end
	if ply == LocalPlayer() and F.MainLocale then
		local p = F.MainLocale()
		if p then return p end
	end
	local id = ply:LookupAttachment("anim_attachment_RH")
	if id and id > 0 then
		local a = ply:GetAttachment(id)
		if a then return a.Pos end
	end
	return ply:EyePos() + ply:GetRight() * 7 - Vector(0, 0, 6)
end

net.Receive("mrp_flechettes.Etat", function()
	local idx = net.ReadUInt(16)
	local s = etat(idx)
	local avant = s.etat
	local avantFleches = #s.fleches
	s.version = net.ReadUInt(31)
	s.etat = net.ReadUInt(3)
	s.mode = net.ReadUInt(1)
	local p1, p2 = net.ReadEntity(), net.ReadEntity()
	s.joueurs = { IsValid(p1) and p1 or nil, IsValid(p2) and p2 or nil }
	s.solo = net.ReadBool()
	s.tour = net.ReadUInt(2)
	s.voleeDe = net.ReadUInt(2)
	s.doubleFin = net.ReadBool()
	for j = 1, 2 do
		s.scores[j] = net.ReadUInt(9)
		s.cibles[j] = net.ReadUInt(5)
		s.volees[j] = net.ReadUInt(6)
		s.lances[j] = net.ReadUInt(8)
	end
	s.echeance = CurTime() + net.ReadFloat()
	local gagnant = net.ReadUInt(2)
	s.gagnant = gagnant > 0 and gagnant or nil
	local message = MRP.Net.ReadString(160)
	if message ~= s.message then
		s.message = message
		s.msgT = RealTime()
	end
	s.graine = net.ReadUInt(16)
	local lancer = net.ReadUInt(16)
	local age = net.ReadFloat()
	local n = net.ReadUInt(2)
	local fl = {}
	for i = 1, n do
		fl[i] = { u = net.ReadInt(16) / 200, v = net.ReadInt(16) / 200, sup = SUP[net.ReadUInt(2)] or "sisal",
			skin = net.ReadUInt(1), inc = net.ReadUInt(8) }
	end

	 
	local ent = Entity(idx)
	if s.lancer >= 0 and lancer ~= s.lancer and n > 0 and age < 1.2 and IsValid(ent) then
		local f = fl[n]
		local lanceur = s.joueurs[s.voleeDe]
		local depart = F.MainDe(lanceur)
		if depart then
			f.vol = { t0 = RealTime() - math.min(age, 0.25), de = depart }
			son(F.Sons.Lancer, depart, 0.5, math.random(96, 106))
		end
		if IsValid(lanceur) and lanceur ~= LocalPlayer() then
			lanceur:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_THROW, true)
		end
	end
	 
	for i, f in ipairs(fl) do
		local old = s.fleches[i]
		if old and old.vol and not f.vol and math.abs(old.u - f.u) < 0.01 and math.abs(old.v - f.v) < 0.01 then f.vol = old.vol end
	end
	if avantFleches > 0 and n == 0 and IsValid(ent) and (avant == E.PAUSE or avant == E.FIN or avant == E.VISE) then
		son(F.Sons.Retirer, ent:LocalToWorld(Vector(G.XF + 4, 0, G.ZC)), 0.7, math.random(96, 104))
	end
	s.fleches = fl
	s.lancer = lancer
	hook.Run("MRP_Flechettes.Etat", idx, s, avant)
end)

 
 
 

local function csFleche()
	local cs = F.FlecheCS
	if IsValid(cs) then return cs end
	 
	if not file.Exists(C.ModelFleche, "GAME") then return nil end
	cs = ClientsideModel(C.ModelFleche, RENDERGROUP_OTHER)
	if not IsValid(cs) then return nil end
	cs:SetNoDraw(true)
	F.FlecheCS = cs
	return cs
end

local matSecours = Material("models/debug/debugwhite")

 
function F.DessinFleche(wpos, wang, skin)
	local cs = csFleche()
	if cs then
		cs:SetPos(wpos)
		cs:SetAngles(wang)
		cs:SetSkin(skin or 0)
		cs:SetupBones()
		cs:DrawModel()
		return
	end
	local col = F.Teintes.Ailettes[(skin or 0) + 1]
	render.SetColorMaterial()
	local queue = wpos - wang:Forward() * G.DART_LEN
	render.DrawBeam(wpos, queue, 0.25, 0, 1, F.Teintes.Noir)
	render.SetMaterial(matSecours)
	render.DrawSphere(queue, 0.45, 8, 6, col)
end

 
local function dessinVol(ent, f)
	local vol = f.vol
	local t = RealTime() - vol.t0
	local impact = ent:LocalToWorld(pointImpact(f))
	local poseL, angL = posePlantee(f)
	if t < C.Vol then
		local u = t / C.Vol
		local p = LerpVector(u, vol.de, impact) + Vector(0, 0, math.sin(u * math.pi) * 2.2)
		local u2 = math.min(1, u + 0.05)
		local p2 = LerpVector(u2, vol.de, impact) + Vector(0, 0, math.sin(u2 * math.pi) * 2.2)
		local dir = (p2 - p):GetNormalized()
		if dir:LengthSqr() < 0.5 then dir = (impact - vol.de):GetNormalized() end
		local a = dir:Angle()
		a.r = (t * 900) % 360
		F.DessinFleche(p, a, f.skin)
		return
	end
	if not vol.touche then
		vol.touche = true
		local vf = f.sup == "sisal" and F.Sons.Sisal[math.random(#F.Sons.Sisal)] or (f.sup == "liege" and F.Sons.Sisal[1])
			or (f.sup == "fil" and F.Sons.Fil) or F.Sons.Bois
		son(vf, impact, f.sup == "liege" and 0.6 or 0.9, f.sup == "liege" and 80 or math.random(95, 105))
	end
	if f.sup == "sisal" or f.sup == "liege" then
		f.vol = nil
		return
	end
	 
	local tc = t - C.Vol
	local chute = 0.45
	local sol = ent:LocalToWorld(poseL)
	if tc < chute then
		local u = tc / chute
		local p = LerpVector(u, impact + ent:GetForward() * 1.5, sol) + Vector(0, 0, (1 - u) * u * 6)
		local a = LerpAngle(u, ent:LocalToWorldAngles(Angle(-40, 0, 0)), ent:LocalToWorldAngles(angL))
		F.DessinFleche(p, a, f.skin)
		return
	end
	if not vol.sol then
		vol.sol = true
		son(F.Sons.Sol, sol, 0.7, math.random(95, 108))
	end
	f.vol = nil
end

 
local function dessinSecours(ent)
	render.SetMaterial(matSecours)
	local a, p = ent:GetAngles(), ent:GetPos()
	local T = F.Teintes
	render.DrawBox(p, a, Vector(0, -G.CAB_W2, G.CAB_Z0), Vector(G.XCORK, G.CAB_W2, G.CAB_Z1), T.Liege, T.Liege)
	for _, b in ipairs({
		{ Vector(0, -G.CAB_W2, G.CAB_Z0), Vector(G.CAB_D, -G.CAB_W2 + G.WOOD, G.CAB_Z1) },
		{ Vector(0, G.CAB_W2 - G.WOOD, G.CAB_Z0), Vector(G.CAB_D, G.CAB_W2, G.CAB_Z1) },
		{ Vector(0, -G.CAB_W2, G.CAB_Z1 - G.WOOD), Vector(G.CAB_D, G.CAB_W2, G.CAB_Z1) },
		{ Vector(0, -G.CAB_W2, G.CAB_Z0), Vector(G.CAB_D, G.CAB_W2, G.CAB_Z0 + G.WOOD) },
	}) do
		render.DrawBox(p, a, b[1], b[2], T.Bois, T.Bois)
	end
	render.SetColorMaterial()
	local x = G.XF
	local function pt(r, deg) return ent:LocalToWorld(Vector(x, r * math.sin(math.rad(deg)), G.ZC + r * math.cos(math.rad(deg)))) end
	local bands = { { 0, G.R_OUTER, "b" }, { G.R_OUTER, G.R_T_IN, "s" }, { G.R_T_IN, G.R_T_OUT, "a" }, { G.R_T_OUT, G.R_D_IN, "s" },
		{ G.R_D_IN, G.R_D_OUT, "a" }, { G.R_D_OUT, G.R_BOARD, "n" } }
	for k = 0, 19 do
		local a0, a1 = 18 * k - 9, 18 * k + 9
		for _, b in ipairs(bands) do
			local col = (b[3] == "s" and (k % 2 == 0 and T.Noir or T.Creme)) or (b[3] == "a" and (k % 2 == 0 and T.Rouge or T.Vert))
				or (b[3] == "b" and T.Vert) or T.Noir
			render.DrawQuad(pt(b[1], a0), pt(b[2], a0), pt(b[2], a1), pt(b[1], a1), col)
			render.DrawQuad(pt(b[1], a1), pt(b[2], a1), pt(b[2], a0), pt(b[1], a0), col)     
		end
	end
end

function F.Draw(ent)
	local ok = F.CibleOk
	if ok == nil then
		ok = file.Exists(C.ModelCible, "GAME")
		F.CibleOk = ok
	end
	if ok and ent:GetModel() == C.ModelCible then ent:DrawModel() else dessinSecours(ent) end

	local idx = ent:EntIndex()
	local s = F.Cl[idx]
	if not s or s.version ~= ent:GetVersion() then
		if RealTime() > (F.ClAsk and F.ClAsk[idx] or 0) then
			F.ClAsk = F.ClAsk or {}
			F.ClAsk[idx] = RealTime() + 1.5
			net.Start("mrp_flechettes.Demande")
				net.WriteEntity(ent)
			net.SendToServer()
		end
		if not s then return end
	end

	if EyePos():DistToSqr(ent:GetPos()) > 2200 * 2200 then return end

	for _, f in ipairs(s.fleches) do
		if f.vol then
			dessinVol(ent, f)
		else
			local pl, al = posePlantee(f)
			F.DessinFleche(ent:LocalToWorld(pl), ent:LocalToWorldAngles(al), f.skin)
		end
	end
	if F.DessinLocal then F.DessinLocal(ent, s) end
end

function F.ClInit(ent)
	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	ent:SetRenderBounds(mins - Vector(10, 30, 0), maxs + Vector(10, 30, 10))
	if F.Plaque then F.Plaque(ent) end
end

function F.ClRemove(ent, fullUpdate)
	if fullUpdate then return end
	F.Cl[ent:EntIndex()] = nil
	if F.SortirVisee then F.SortirVisee(ent) end
end

 
if IsValid(F.FlecheCS) then F.FlecheCS:Remove() end
F.FlecheCS, F.CibleOk = nil, nil

