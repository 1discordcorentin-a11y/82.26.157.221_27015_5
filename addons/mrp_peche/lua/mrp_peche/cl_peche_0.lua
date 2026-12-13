-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/cl_peche.lua

















local P = MRP_Peche
local S = P.S

local FUSION = P.CanneFusionnee
local ROD = P.CanneModele

 
 
 

local function fx() return MRP.Fx end

local function burst(pos, genre, opts)
	if fx() and fx().Burst then fx().Burst(pos, genre, opts) end
end

local function float(pos, texte, ton)
	if fx() and fx().FloatText then return fx().FloatText(pos, texte, { ton = ton }) end
	if MRP.Notify then MRP.Notify(texte, ton == "ko" and "warning" or "info", 3) end
end

local function stamp(texte, ton)
	if fx() and fx().Stamp then return fx().Stamp(texte, ton) end
	if MRP.Notify then MRP.Notify(texte, ton == "ko" and "warning" or "success", 3) end
end

local function splash(pos, scale)
	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetScale(scale or 4)
	ed:SetFlags(0)
	util.Effect("watersplash", ed, true, true)
end

local function ligneCouleur(wep)
	return P.Lignes[math.Clamp(wep:GetMoulinetLvl() + 1, 1, #P.Lignes)] or color_white
end

 
 
local function bobberPos(wep, tip)
	local st = wep:GetState()
	local target = wep:GetBobber()
	local now = CurTime()

	if st == S.VOL then
		local from = tip or wep:GetCastFrom()
		local t0, t1 = wep:GetStateAt(), wep:GetStateEnd()
		local f = math.Clamp((now - t0) / math.max(0.05, t1 - t0), 0, 1)
		local p = LerpVector(f, from, target)
		p.z = p.z + math.sin(f * math.pi) * math.min(220, from:Distance(target) * 0.25)
		return p
	end

	if st == S.ATTENTE then
		 
		local g = P.Grignote and P.Grignote(wep) or 0
		local base = P.BouchonLisse and P.BouchonLisse(wep, target) or target
		return base + Vector(0, 0, math.sin(now * 2.2) * 0.8 - g * 2.2)
	end

	if st == S.TOUCHE then
		return target + Vector(0, 0, -4 - math.abs(math.sin(now * 14)) * 3)
	end

	if st == S.DUEL then
		local line = math.Clamp(wep:GetLine(), 0, 1.5)
		local base = tip and Vector(tip.x, tip.y, target.z) or target
		local p = LerpVector(line, base, target)
		p.z = target.z
		if wep:GetRush() == 1 then
			p = p + Vector(math.sin(now * 9) * 14, math.cos(now * 7) * 14, 0)
		end
		return p
	end

	return target
end

P.BobberPos = bobberPos

 
 
 

local CHAINE = { "bobine", "g1", "g2", "g3", "g4", "g5", "g6", "g7", "bout" }
local OS_PLI = { "canne_1", "canne_2", "canne_3", "canne_4" }
local PLI_PART = { 0.6, 0.9, 1.2, 1.5 }    
P.PliDegres = 9                            
P.PliSigne = 1                             

local function bodygroup(ent, nom, v)
	local id = ent:FindBodygroupByName(nom)
	if id and id >= 0 then ent:SetBodygroup(id, v) end
end

local function niveaux(ent, wep)
	bodygroup(ent, "canne", math.Clamp(wep:GetCanneLvl(), 0, 3))
	bodygroup(ent, "moulinet", math.Clamp(wep:GetMoulinetLvl(), 0, 3))
end
P.AppliquerNiveaux = function(ent, canne, moulinet)
	bodygroup(ent, "canne", math.Clamp(canne or 0, 0, 3))
	bodygroup(ent, "moulinet", math.Clamp(moulinet or 0, 0, 3))
end

local function pliCible(wep)
	local st, now = wep:GetState(), CurTime()

	if st == S.DUEL then
		local b = 0.3 + 0.7 * math.Clamp(wep:GetTension(), 0, 1)
		if wep:GetRush() == 1 then b = b + 0.15 * math.sin(now * 22) end
		return b
	end
	if st == S.TOUCHE then return 0.16 + 0.14 * math.abs(math.sin(now * 14)) end
	if st == S.ATTENTE then return 0.05 + 0.02 * math.sin(now * 2.2) end
	if st == S.PRISE then return 0.55 end

	return 0
end

local function plier(ent, wep)
	local now = RealTime()
	if wep.mrpPliT ~= now then
		wep.mrpPliT = now
		wep.mrpPli = Lerp(math.min(1, FrameTime() * 9), wep.mrpPli or 0, pliCible(wep))
	end

	ent.mrpOsPli = ent.mrpOsPli or {}
	for i, nom in ipairs(OS_PLI) do
		local id = ent.mrpOsPli[i]
		if id == nil then id = ent:LookupBone(nom) or false ent.mrpOsPli[i] = id end
		if id then ent:ManipulateBoneAngles(id, Angle(wep.mrpPli * P.PliDegres * PLI_PART[i] * P.PliSigne, 0, 0)) end
	end
end

 
local function chaine(ent)
	if not ent.mrpAtt then
		ent.mrpAtt = {}
		for i, nom in ipairs(CHAINE) do
			local id = ent:LookupAttachment(nom)
			ent.mrpAtt[i] = (id and id > 0) and id or false
		end
	end

	local out = {}
	for i = 1, #CHAINE do
		local id = ent.mrpAtt[i]
		if id then
			local a = ent:GetAttachment(id)
			if a then out[#out + 1] = a.Pos end
		end
	end

	return out
end

local function beam(points, w, col)
	if #points < 2 then return end
	render.SetColorMaterial()
	render.StartBeam(#points)
	for i, p in ipairs(points) do render.AddBeam(p, w, i / #points, col) end
	render.EndBeam()
end

 
 
 

local csBouchon

local function bouchonModele()
	if IsValid(csBouchon) then return csBouchon end
	local m = P.Model("bouchon")
	if not string.find(m, "modernlyrp", 1, true) then return nil end
	csBouchon = ClientsideModel(m, RENDERGROUP_OPAQUE)
	if IsValid(csBouchon) then csBouchon:SetNoDraw(true) end
	return csBouchon
end

local function dessinerBouchon(pos, echelle)
	local mdl = bouchonModele()
	if IsValid(mdl) then
		mdl:SetModelScale(echelle or 1, 0)
		mdl:SetPos(pos - Vector(0, 0, 1.5 * (echelle or 1)))
		mdl:SetAngles(Angle(0, 0, 0))
		mdl:SetupBones()
		mdl:DrawModel()
		return
	end

	 
	local s = echelle or 1
	render.SetColorMaterial()
	render.DrawSphere(pos + Vector(0, 0, 0.6 * s), 1.1 * s, 10, 10, MRP.Brand.Coral)
	render.DrawSphere(pos - Vector(0, 0, 0.4 * s), 1.0 * s, 10, 10, MRP.Brand.Paper)
end

 
local function pendre(wep, tip, longueur, w, echelle)
	local now = CurTime()
	local st = wep:GetState()
	local swing = st == S.CHARGE and 2.5 or 0.8
	local bas = tip + Vector(math.sin(now * 1.7) * swing * 0.4, math.cos(now * 1.3) * swing * 0.4, -longueur)
	beam({ tip, bas }, w, ligneCouleur(wep))
	dessinerBouchon(bas, echelle)
end

 
 
 

local function handPos(ply)
	local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	if bone then
		local m = ply:GetBoneMatrix(bone)
		if m then return m:GetTranslation() end
	end
	return ply:GetPos() + Vector(0, 0, 40)
end

 
local LEVEL_COL = { MRP.Brand.Paper, MRP.Brand.Peach, MRP.Brand.Coral, MRP.Brand.CoralInk }

local function rodDir(ply, wep)
	local ang = ply:EyeAngles()
	local st = wep:GetState()
	local pitch = -38
	if st == S.DUEL then pitch = -55 + wep:GetTension() * 30 end
	if st == S.CHARGE then pitch = -70 end
	return Angle(ang.p * 0.3 + pitch, ang.y, 0):Forward()
end

local function drawRodRepli(wep, hand, dir, scale)
	local len = (70 + wep:GetCanneLvl() * 8) * (scale or 1)
	local tip = hand + dir * len
	render.SetColorMaterial()
	local col = LEVEL_COL[math.Clamp(wep:GetCanneLvl() + 1, 1, 4)]
	local w0 = 0.9 * (scale or 1)
	render.StartBeam(3)
		render.AddBeam(hand - dir * 10 * (scale or 1), w0, 0, MRP.Brand.Ink)
		render.AddBeam(hand + dir * len * 0.4, w0 * 0.6, 0.5, MRP.Brand.Ink)
		render.AddBeam(tip, w0 * 0.25, 1, col)
	render.EndBeam()
	render.DrawSphere(hand + dir * 4 * (scale or 1) - Vector(0, 0, 2.2 * (scale or 1)), 1.6 * (scale or 1), 8, 8, LEVEL_COL[math.Clamp(wep:GetMoulinetLvl() + 1, 1, 4)])
	return tip
end








P.TenueMonde = { repos = 64, charge = 100, vol = 38, touche = 56, duel = 52, duelTension = 22, prise = 78 }

local function elevationMonde(wep)
	local t, st = P.TenueMonde, wep:GetState()
	if st == S.CHARGE then return t.charge end
	if st == S.VOL then return CurTime() - wep:GetStateAt() < 0.35 and t.vol or t.repos end
	if st == S.TOUCHE then return t.touche end
	if st == S.DUEL then return t.duel + t.duelTension * math.Clamp(wep:GetTension(), 0, 1) end
	if st == S.PRISE then return t.prise end
	return t.repos
end

local function canneMonde(wep)
	if IsValid(wep.mrpMonde) then return wep.mrpMonde end
	local mdl = ClientsideModel(ROD, RENDERGROUP_OPAQUE)
	if not IsValid(mdl) then return end
	mdl:SetNoDraw(true)
	wep.mrpMonde = mdl
	wep:CallOnRemove("mrp_peche_monde", function(w) if IsValid(w.mrpMonde) then w.mrpMonde:Remove() end end)
	return mdl
end

 
local function osModele(mdl)
	if mdl.mrpOs ~= nil then return mdl.mrpOs end
	local b, c = mdl:LookupBone("ValveBiped.Bip01_R_Hand"), mdl:LookupBone("canne_1")
	if not b or not c then mdl.mrpOs = false return false end
	mdl:SetPos(vector_origin)
	mdl:SetAngles(angle_zero)
	mdl:InvalidateBoneCache()
	mdl:SetupBones()
	local mb, mc = mdl:GetBoneMatrix(b), mdl:GetBoneMatrix(c)
	if not mb or not mc then return nil end
	mdl.mrpOs = { inv = mb:GetInverseTR(), c1 = mc }
	return mdl.mrpOs
end

local function poserMonde(mdl, ply, wep)
	local os = osModele(mdl)
	if not os then return false end
	local hb = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local hm = hb and ply:GetBoneMatrix(hb)
	if not hm then return false end

	 
	local E0 = hm * os.inv
	local C = E0 * os.c1
	local axe = C:GetForward()
	local grip = C:GetTranslation() - axe * 14           

	 
	local now = RealTime()
	if wep.mrpElevT ~= now then
		wep.mrpElevT = now
		wep.mrpElev = Lerp(math.min(1, FrameTime() * 7), wep.mrpElev or P.TenueMonde.repos, elevationMonde(wep))
	end
	local r = math.rad(wep.mrpElev)

	local plat = Vector(axe.x, axe.y, 0)
	if plat:LengthSqr() < 1e-4 then plat = ply:GetForward() plat.z = 0 end
	plat:Normalize()
	local cible = plat * math.cos(r) + Vector(0, 0, math.sin(r))

	 
	local A, p0 = E0:GetAngles(), E0:GetTranslation()
	local k = axe:Cross(cible)
	local sn = k:Length()
	if sn > 1e-4 then
		local gl = WorldToLocal(grip, angle_zero, p0, A)
		k:Mul(1 / sn)
		A:RotateAroundAxis(k, math.deg(math.atan2(sn, axe:Dot(cible))))
		p0 = grip - LocalToWorld(gl, angle_zero, vector_origin, A)
	end

	mdl:SetPos(p0)
	mdl:SetAngles(A)
	return true
end

function P.DrawRodWorld(wep)
	local ply = wep:GetOwner()

	if FUSION then
		local mdl = IsValid(ply) and canneMonde(wep)
		if mdl and poserMonde(mdl, ply, wep) then
			if not wep.mrpSansOmbre then wep.mrpSansOmbre = true wep:DrawShadow(false) end
			niveaux(mdl, wep)
			plier(mdl, wep)
			mdl:InvalidateBoneCache()
			mdl:SetupBones()
			mdl:DrawModel()

			local pts = chaine(mdl)
			wep.mrpChaine = pts
			wep.mrpTip = pts[#pts] or handPos(ply)
			return
		end

		 
		niveaux(wep, wep)
		if IsValid(ply) then plier(wep, wep) end
		wep:DrawModel()
		if not IsValid(ply) then return end

		local pts = chaine(wep)
		wep.mrpChaine = pts
		wep.mrpTip = pts[#pts] or handPos(ply)
		return
	end

	if not IsValid(ply) then return end
	wep.mrpChaine = nil
	wep.mrpTip = drawRodRepli(wep, handPos(ply), rodDir(ply, wep), 1)
end

 
 
 

local HIDE = "!mrp_peche_vm_cache"
CreateMaterial("mrp_peche_vm_cache", "VertexLitGeneric", {
	["$basetexture"] = "tools/toolsinvisible",
	["$no_draw"] = 1,
})

local function canneVue(wep)
	if IsValid(wep.mrpVue) then return wep.mrpVue end
	local mdl = ClientsideModel(ROD, RENDERGROUP_VIEWMODEL)
	if not IsValid(mdl) then return end
	mdl:SetNoDraw(true)
	wep.mrpVue = mdl
	return mdl
end

function P.LacherVue(wep)
	if IsValid(wep.mrpVue) then wep.mrpVue:Remove() end
	wep.mrpVue = nil
	local owner = wep:GetOwner()
	local vm = IsValid(owner) and owner.GetViewModel and owner:GetViewModel()
	if IsValid(vm) then vm:SetMaterial("") end
end

 
 
function P.PreDrawRodView(wep, vm)
	if vm:GetModel() == P.MainsVue then vm:SetMaterial(HIDE) end
end












local function scionOeil(p)
	local eye, ea = EyePos(), EyeAngles()
	local v = p - eye
	return { f = v:Dot(ea:Forward()), r = v:Dot(ea:Right()), u = v:Dot(ea:Up()) }
end










local MUZZLE_MAIN = Vector(12.063, -1.531, -3.421)    

local function mesurerRapport(wep, vm)
	local id = vm:LookupAttachment("muzzle")
	local hb = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	if not id or id <= 0 or not hb then return end
	local a, hm = vm:GetAttachment(id), vm:GetBoneMatrix(hb)
	if not a or not hm then return end
	local brut = LocalToWorld(MUZZLE_MAIN, angle_zero, hm:GetTranslation(), hm:GetAngles())
	local eye, ea = EyePos(), EyeAngles()
	local R, U = ea:Right(), ea:Up()
	local vb, vc = brut - eye, a.Pos - eye
	local br, bu = vb:Dot(R), vb:Dot(U)
	local den = br * br + bu * bu
	if den < 1 then return end
	local k = (vc:Dot(R) * br + vc:Dot(U) * bu) / den
	if k > 0.2 and k < 6 and math.abs(k - 1) > 0.01 then
		wep.mrpK, wep.mrpKT = k, RealTime()
	end
	local vs = render.GetViewSetup and render.GetViewSetup()
	if vs and vs.fov then wep.mrpFovArme = vs.fov end
end

local function rapportChamps(wep)
	if wep.mrpK and RealTime() - (wep.mrpKT or 0) < 1 then return wep.mrpK end
	local vs = render.GetViewSetup and render.GetViewSetup()
	 
	if vs and vs.fov and wep.mrpFovArme and wep.mrpFovArme > 1 then
		local k = math.tan(math.rad(vs.fov / 2)) / math.tan(math.rad(wep.mrpFovArme / 2))
		if math.abs(k - 1) > 0.02 then return k end
	end
	if vs and vs.fov and vs.fov_viewmodel and vs.fov_viewmodel > 1 then
		local k = math.tan(math.rad(vs.fov / 2)) / math.tan(math.rad(vs.fov_viewmodel / 2))
		if math.abs(k - 1) > 0.02 then return k end
	end
	 
	local me = LocalPlayer()
	local fw = IsValid(me) and me:GetFOV() or 75
	local fv = wep.ViewModelFOV or 58
	return math.tan(math.rad(fw / 2)) / math.tan(math.rad(fv / 2))
end

local function versMonde(wep, t)
	local eye, ea = EyePos(), EyeAngles()
	local k = rapportChamps(wep)
	return eye + ea:Forward() * t.f + ea:Right() * (t.r * k) + ea:Up() * (t.u * k)
end
















P.Tenue = { avant = 0, gauche = 0, haut = 0, incl = 42, penche = -6, roulis = 0, vmRoulis = 5, vmTangage = 22 }

local POING = Vector(25.1, -5.65, -7.63)            
 
local MAIN_IDLE = Matrix()
MAIN_IDLE:SetTranslation(Vector(20.9012, -7.0235, -7.6377))
MAIN_IDLE:SetAngles(Vector(0.99993, 0.01153, 0.00111):AngleEx(Vector(0.00129, -0.01544, -0.99988)))
local MAIN_IDLE_INV = MAIN_IDLE:GetInverseTR()

 
local function repereCanne(mdl)
	if mdl.mrpRepere ~= nil then return mdl.mrpRepere end
	local b = mdl:LookupBone("canne_1")
	if not b then mdl.mrpRepere = false return false end
	mdl:SetPos(vector_origin)
	mdl:SetAngles(angle_zero)
	mdl:InvalidateBoneCache()
	mdl:SetupBones()
	local m = mdl:GetBoneMatrix(b)
	if not m then return nil end
	mdl.mrpRepere = m:GetInverseTR()
	return mdl.mrpRepere
end

local function poserVue(mdl, vm)
	local inv = repereCanne(mdl)
	if not inv then return false end

	local hb = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	local hm = hb and vm:GetBoneMatrix(hb)
	if not hm then return false end

	local t = P.Tenue
	 
	local grip = POING + Vector(t.avant, t.gauche, t.haut)
	local d = Vector(math.tan(math.rad(t.incl)), math.tan(math.rad(t.penche)), 1)
	d:Normalize()
	local s = Vector(1, 0, 0) - d * d.x             
	s:Normalize()
	local c = d:Cross(s)
	local r = math.rad(t.roulis)
	local s2 = s * math.cos(r) + c * math.sin(r)
	s2:Normalize()

	 
	local W = Matrix()
	W:SetAngles(d:AngleEx(-s2))
	W:SetTranslation(grip + d * 14)
	 
	local E = hm * MAIN_IDLE_INV * W * inv
	mdl:SetPos(E:GetTranslation())
	mdl:SetAngles(E:GetAngles())
	return true
end

function P.DrawRodView(wep, vm)
	local ply = wep:GetOwner()
	if not IsValid(ply) or not IsValid(vm) then return end

	vm:SetMaterial("")

	if not FUSION or vm:GetModel() ~= P.MainsVue then
		 
		local hand
		local bone = vm:LookupBone("ValveBiped.Bip01_R_Hand")
		if bone then
			local m = vm:GetBoneMatrix(bone)
			if m then hand = m:GetTranslation() end
		end
		hand = hand or (EyePos() + EyeAngles():Forward() * 20 + EyeAngles():Right() * 8 - EyeAngles():Up() * 10)
		local tip = drawRodRepli(wep, hand, rodDir(ply, wep), 0.6)
		wep.mrpTipOeil = scionOeil(tip)
		wep.mrpTipOeilT = RealTime()
		return
	end

	mesurerRapport(wep, vm)

	local mdl = canneVue(wep)
	if not mdl then return end

	niveaux(mdl, wep)

	if poserVue(mdl, vm) then
		if mdl:GetParent() == vm then
			mdl:RemoveEffects(EF_BONEMERGE)
			mdl:SetParent(NULL)
			poserVue(mdl, vm)
		end
	elseif mdl:GetParent() ~= vm then
		 
		mdl:SetParent(vm)
		mdl:AddEffects(EF_BONEMERGE)
	end

	plier(mdl, wep)
	mdl:InvalidateBoneCache()
	mdl:SetupBones()
	mdl:DrawModel()

	 
	local pts = chaine(mdl)
	local tip = pts[#pts]
	if not tip then
		 
		local mn, mx = mdl:GetRenderBounds()
		tip = mdl:LocalToWorld(Vector(mx.x, (mn.y + mx.y) / 2, (mn.z + mx.z) / 2))
	else
		beam(pts, 0.05, ligneCouleur(wep))
	end

	local st = wep:GetState()
	if st == S.IDLE or st == S.CHARGE or st == S.PRISE then
		pendre(wep, tip, 7, 0.05, 0.45)
	end

	wep.mrpTipOeil = scionOeil(tip)
	wep.mrpTipOeilT = RealTime()
end

 
concommand.Add("mrp_peche_tenue", function(_, _, args)
	local k, v = args[1], tonumber(args[2] or "")
	if k and v and P.Tenue[k] ~= nil then P.Tenue[k] = v end
	local t = {}
	for cle, val in SortedPairs(P.Tenue) do t[#t + 1] = cle .. " " .. val end
	print("[mrp_peche] tenue : " .. table.concat(t, ", "))
end)

 
concommand.Add("mrp_peche_vue_diag", function()
	local w = LocalPlayer():GetActiveWeapon()
	if not IsValid(w) or w:GetClass() ~= P.CanneClass then print("[mrp_peche] sortir la canne d'abord") return end
	local vs = render.GetViewSetup and render.GetViewSetup() or {}
	print(("[mrp_peche] k mesure %s (il y a %.1f s), champ de l'arme pendant son dessin %s, vue : fov %s fov_viewmodel %s, GetFOV %s, ViewModelFOV %s, rapport retenu %.3f"):format(
		tostring(w.mrpK), RealTime() - (w.mrpKT or 0), tostring(w.mrpFovArme), tostring(vs.fov), tostring(vs.fov_viewmodel),
		tostring(LocalPlayer():GetFOV()), tostring(w.ViewModelFOV), rapportChamps(w)))
end)

 
P.VueDecalage = { droite = 0, haut = 0, avant = 0, tangage = 0 }

local function ease(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end

function P.ViewModelPose(wep, pos, ang)
	if not FUSION then return pos, ang end

	 
	local t = P.Tenue
	if (t.vmRoulis or 0) ~= 0 or (t.vmTangage or 0) ~= 0 then
		local Mv = Matrix()
		Mv:SetTranslation(pos)
		Mv:SetAngles(ang)
		Mv:Translate(POING)
		Mv:Rotate(Angle(t.vmTangage or 0, 0, -(t.vmRoulis or 0)))
		Mv:Translate(-POING)
		pos, ang = Mv:GetTranslation(), Mv:GetAngles()
	end

	local d = P.VueDecalage
	local st, now = wep:GetState(), CurTime()
	local pitch, back, roll, up = d.tangage, 0, 0, 0

	if st == S.CHARGE then
		local k = ease(math.min(1, (now - wep:GetStateAt()) / 0.35))
		pitch = pitch + 28 * k
		back = back + 3 * k
	elseif st == S.VOL then
		local f = (now - wep:GetStateAt()) / 0.45
		if f < 1 then pitch = pitch + 28 * (1 - ease(f * 1.6)) - 14 * math.sin(math.Clamp(f, 0, 1) * math.pi) end
	elseif st == S.TOUCHE then
		pitch = pitch - 4 * math.abs(math.sin(now * 14))
	elseif st == S.DUEL then
		local t = math.Clamp(wep:GetTension(), 0, 1)
		pitch = pitch + 4 + 8 * t
		back = back + 2 + 2 * t
		roll = math.sin(now * 31) * t * 1.6
		up = math.sin(now * 23) * t * 0.35
	elseif st == S.PRISE then
		local f = ease((now - wep:GetStateAt()) / 0.5)
		pitch = pitch + 24 * f
		back = back + 3 * f
	end

	ang:RotateAroundAxis(ang:Right(), pitch)
	ang:RotateAroundAxis(ang:Forward(), roll)
	pos = pos + ang:Right() * d.droite + ang:Up() * (d.haut + up) + ang:Forward() * (d.avant - back)

	return pos, ang
end

 
 
 







local function pecheurDe(wep)
	local ply = wep:GetOwner()
	if IsValid(ply) and ply:IsPlayer() and not ply:IsDormant() and ply:GetActiveWeapon() == wep then return ply end
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Peche.Lignes", function(depth, sky)
	if depth or sky then return end
	if P.VueEauEnCours then return end    

	local me = LocalPlayer()

	for _, wep in MRP.EachOfClass(P.CanneClass) do
		local ply = pecheurDe(wep)
		if ply then
			local st = wep:GetState()
			local firstPerson = ply == me and not ply:ShouldDrawLocalPlayer()
			local col = ligneCouleur(wep)

			 
			if not firstPerson and wep.mrpChaine and #wep.mrpChaine > 1 and ply:GetPos():DistToSqr(EyePos()) < 1500 * 1500 then
				beam(wep.mrpChaine, 0.12, col)
			end

			local tip
			if firstPerson and wep.mrpTipOeil and RealTime() - (wep.mrpTipOeilT or 0) < 0.5 then
				tip = versMonde(wep, wep.mrpTipOeil)
			end
			tip = tip or wep.mrpTip or handPos(ply)

			if st >= S.VOL and st <= S.DUEL then
				local bob = bobberPos(wep, tip)
				if bob:DistToSqr(EyePos()) < 4000 * 4000 then
					local sag = 30
					if st == S.DUEL then sag = 30 * (1 - math.Clamp(wep:GetTension(), 0, 1)) end
					if st == S.TOUCHE then sag = 4 end
					if st == S.VOL then sag = 0 end

					local mid = (tip + bob) / 2 - Vector(0, 0, sag)
					local pts = {}
					for i = 0, 12 do
						local t = i / 12
						pts[#pts + 1] = (1 - t) * (1 - t) * tip + 2 * (1 - t) * t * mid + t * t * bob
					end
					beam(pts, firstPerson and 0.22 or 0.3, col)
					dessinerBouchon(bob, 1)
				end
			elseif not firstPerson and (st == S.IDLE or st == S.CHARGE or st == S.PRISE) and wep.mrpTip and ply:GetPos():DistToSqr(EyePos()) < 1500 * 1500 then
				pendre(wep, wep.mrpTip, 10, 0.12, 0.8)
			end
		end
	end
end)

 
 
 








local SND = "mrp_peche/"
local SONS = {
	lancer = SND .. "lancer.wav",
	plouf = SND .. "plouf.wav",
	ferre = SND .. "ferrage.wav",
	casse = SND .. "casse.wav",
	sortie = SND .. "sortie.wav",
	moulinet = SND .. "moulinet.wav",
	frein = SND .. "frein.wav",
}
P.Sons = SONS

 
local function boucle(ply, cle, actif, vol, pitch)
	ply.mrpPecheSons = ply.mrpPecheSons or {}
	ply.mrpPecheOn = ply.mrpPecheOn or {}
	local s = ply.mrpPecheSons[cle]
	if actif then
		if not s then
			s = CreateSound(ply, SONS[cle])
			ply.mrpPecheSons[cle] = s
		end
		if not ply.mrpPecheOn[cle] or not s:IsPlaying() then
			s:Stop()
			s:PlayEx(vol, pitch)
		else
			s:ChangeVolume(vol, 0.12)
			s:ChangePitch(pitch, 0.12)
		end
		ply.mrpPecheOn[cle] = true
	elseif s and ply.mrpPecheOn[cle] then
		s:FadeOut(0.2)
		ply.mrpPecheOn[cle] = false
	end
end

local function couperBoucles(ply)
	if not ply.mrpPecheSons then return end
	for cle, s in pairs(ply.mrpPecheSons) do
		if ply.mrpPecheOn[cle] then s:FadeOut(0.2) ply.mrpPecheOn[cle] = false end
	end
end

 
 
 
P.Sonores = P.Sonores or {}
local sonores = P.Sonores
local passage = 0

hook.Add("Think", "MRP_Peche.Gestes", function()
	local now, dt = CurTime(), FrameTime()
	passage = passage + 1

	for _, wep in MRP.EachOfClass(P.CanneClass) do
		local ply = pecheurDe(wep)
		if ply then
			sonores[ply] = passage
			local st = wep:GetState()
			if wep.mrpEtatVu ~= st then
				local avant = wep.mrpEtatVu
				wep.mrpEtatVu = st
				if avant ~= nil then
					if st == S.VOL then
						ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_THROW, true)
						ply:EmitSound(SONS.lancer, 70, math.random(96, 104), 0.9)
					elseif st == S.DUEL then
						ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_PLACE, true)
					elseif st == S.PRISE then
						ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_GIVE, true)
					elseif st == S.IDLE and (avant == S.ATTENTE or avant == S.VOL or avant == S.TOUCHE) then
						 
						wep.mrpRembobine = now + 1.1
					end
				end
			end

			 
			 
			local ligne = wep:GetLine()
			local prec = wep.mrpLignePrec or ligne
			wep.mrpLignePrec = ligne
			local v = (ligne - prec) / math.max(dt, 0.001)
			wep.mrpLigneV = Lerp(math.min(1, dt * 6), wep.mrpLigneV or 0, v)

			 
			local b = wep:GetBobber()
			if st == S.ATTENTE and wep.mrpBobPrec and b:DistToSqr(wep.mrpBobPrec) > 1 then wep.mrpMouline = now + 0.3 end
			wep.mrpBobPrec = b
			local mouline = (wep.mrpMouline or 0) > now

			 
			local g = st == S.ATTENTE and P.Grignote and P.Grignote(wep) or 0
			if g > 0.6 and not wep.mrpTic then
				wep.mrpTic = true
				sound.Play(SONS.plouf, b, 52, math.random(165, 185), 0.3)
			elseif g < 0.2 then
				wep.mrpTic = false
			end

			local duel = st == S.DUEL
			local remonte = duel and wep.mrpLigneV < -0.02
			local file = duel and (wep:GetRush() == 1 or wep.mrpLigneV > 0.02)
			local vide = (wep.mrpRembobine or 0) > now
			local t = math.Clamp(wep:GetTension(), 0, 1)

			boucle(ply, "moulinet", remonte or vide or mouline, (vide or mouline) and 0.5 or 0.7, vide and 125 or (mouline and 108 or (95 + t * 20)))
			boucle(ply, "frein", file and not remonte, 0.45 + 0.4 * t, 92 + t * 22)
		end
	end

	for ply, vu in pairs(sonores) do
		if vu ~= passage then
			if IsValid(ply) then couperBoucles(ply) end
			sonores[ply] = nil
		end
	end
end)

 
 
 

local jumps = {}









local centres = {}
function P.CentreModele(mdl)
	local m = mdl:GetModel() or ""
	local c = centres[m]
	if not c then
		local mn, mx = mdl:GetModelRenderBounds()
		if not mn then return { centre = Vector(0, 0, 0), nez = 8, demi = Vector(4, 2, 2) } end
		c = { centre = (mn + mx) * 0.5, nez = mx.x, demi = (mx - mn) * 0.5 }
		centres[m] = c
	end
	return c
end

 
function P.PoserModele(mdl, point, ang, echelle, auNez)
	local c = P.CentreModele(mdl)
	local v = Vector(auNez and c.nez or c.centre.x, c.centre.y, c.centre.z) * (echelle or 1)
	v:Rotate(ang)
	mdl:SetPos(point - v)
	mdl:SetAngles(ang)
end

 
local function demiHauteur(mdl, echelle, roulis)
	local d = P.CentreModele(mdl).demi
	local r = math.rad(roulis or 0)
	return (math.abs(math.cos(r)) * d.z + math.abs(math.sin(r)) * d.y) * (echelle or 1)
end







local function jump(from, to, e, taille)
	local m, echelle = P.ModeleEspece(e, taille)
	local mdl = ClientsideModel(m, RENDERGROUP_OPAQUE)
	if not IsValid(mdl) then return end

	mdl:SetNoDraw(true)
	mdl:SetModelScale(echelle, 0)

	if (e.skin or 0) > 0 then mdl:SetSkin(e.skin) end
	jumps[#jumps + 1] = { mdl = mdl, from = from, to = to, t0 = CurTime(), dur = 1.1, h = 60 + e.rarete * 25, roulis = e.roulis or 0, echelle = echelle }
end

hook.Add("PostDrawOpaqueRenderables", "MRP_Peche.Poissons", function(depth, sky)
	if depth or sky then return end

	local now = CurTime()

	for i = #jumps, 1, -1 do
		local j = jumps[i]
		local f = (now - j.t0) / j.dur

		if f >= 1 or not IsValid(j.mdl) then
			if IsValid(j.mdl) then j.mdl:Remove() end
			table.remove(jumps, i)
		else
			local p = LerpVector(f, j.from, j.to)
			p.z = p.z + math.sin(f * math.pi) * j.h
			 
			P.PoserModele(j.mdl, p, Angle(math.sin(now * 20) * 25, (j.to - j.from):Angle().y + f * 300, j.roulis + math.sin(now * 28) * 30), j.echelle)
			j.mdl:SetupBones()
			j.mdl:DrawModel()
		end
	end
end)

 
 
 











local VUE_EAU = CreateClientConVar("mrp_peche_vue_eau", "1", true, false, "Petite vue sous l'eau de l'hamecon pendant l'attente (0 : coupee)")

local GRIGNOTE = 0.6    

local APPAT_COULEUR = {
	mais = Color(246, 206, 64), vers = Color(190, 110, 104),
	cuillere = Color(214, 220, 226), traine = Color(237, 107, 82),
}
local ACIER = Color(196, 202, 208)

 
function P.BouchonLisse(wep, target)
	local now = RealTime()
	if wep.mrpLisseT ~= now then
		wep.mrpLisseT = now
		local p = wep.mrpLisse
		if not p or p:DistToSqr(target) > 200 * 200 then p = target end
		wep.mrpLisse = LerpVector(math.min(1, FrameTime() * 6), p, target)
	end
	return wep.mrpLisse
end

 
local function approcheF(wep)
	if wep:GetState() ~= S.ATTENTE or not wep.GetApproche then return nil end
	local a, fin = wep:GetApproche(), wep:GetStateEnd()
	if a <= 0 or fin <= a then return nil end
	return math.Clamp((CurTime() - a) / (fin - a), 0, 1)
end

 
function P.Grignote(wep)
	local f = approcheF(wep)
	if not f or f < GRIGNOTE then return 0 end
	local g = (f - GRIGNOTE) / (1 - GRIGNOTE)
	return math.max(0, math.sin(g * math.pi * 7)) ^ 6
end

 
function P.EtatPoisson(wep)
	local st = wep:GetState()
	if st == S.TOUCHE and wep.GetPoisson and wep:GetPoisson() > 0 then return "mord" end
	local f = approcheF(wep)
	if not f then return nil end
	return f < GRIGNOTE and "approche" or "goute"
end

 
local function profHamecon(wep, bob)
	local cle = math.floor(bob.x / 8) * 100000 + math.floor(bob.y / 8)
	if wep.mrpProfCle ~= cle then
		wep.mrpProfCle = cle
		local tr = util.TraceLine({ start = bob - Vector(0, 0, 2), endpos = bob - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
		local fond = tr.Hit and (bob.z - tr.HitPos.z) or 400
		wep.mrpProf = math.Clamp(fond * 0.55, 5, 24)
	end
	return wep.mrpProf
end

 
local function bouchonCalme(wep)
	return P.BouchonLisse(wep, wep:GetBobber())
end

 
local function versPecheur(wep, p)
	local ply = wep:GetOwner()
	local o = IsValid(ply) and ply:GetPos() or p
	local v = Vector(o.x - p.x, o.y - p.y, 0)
	if v:LengthSqr() < 1 then v = Vector(1, 0, 0) end
	v:Normalize()
	return v
end

 
local function poissonVenu(wep)
	local i = wep.GetPoisson and wep:GetPoisson() or 0
	local e = P.Especes[i]
	if not e then return nil end
	local pv = wep.mrpVenu
	if pv and pv.id == e.id and IsValid(pv.mdl) then return pv end
	if pv and IsValid(pv.mdl) then pv.mdl:Remove() end

	local m, echelle, vrai = P.ModeleEspece(e)
	if not vrai then wep.mrpVenu = nil return nil end
	local mdl = ClientsideModel(m, RENDERGROUP_OPAQUE)
	if not IsValid(mdl) then return nil end
	mdl:SetNoDraw(true)
	mdl:SetModelScale(echelle, 0)
	if (e.skin or 0) > 0 then mdl:SetSkin(e.skin) end
	pv = { id = e.id, mdl = mdl, L = (e.longueur or 16) * echelle, nez = P.CentreModele(mdl).nez * echelle, roulis = e.roulis or 0, echelle = echelle }
	wep.mrpVenu = pv
	if not wep.mrpVenuRetire then
		wep.mrpVenuRetire = true
		wep:CallOnRemove("mrp_peche_venu", function(w) if w.mrpVenu and IsValid(w.mrpVenu.mdl) then w.mrpVenu.mdl:Remove() end end)
	end
	return pv
end

local fuites = {}    

 
local function placerVenu(wep, pv, h, now)
	 
	local a = wep:GetApproche()
	if wep.mrpCoteA ~= a then
		wep.mrpCoteA = a
		local v = versPecheur(wep, h)
		local cote = Vector(-v.y, v.x, 0)
		if math.floor(a * 7) % 2 == 0 then cote = -cote end
		 
		local function eau(c) return bit.band(util.PointContents(h + c * (pv.L * 2.4 + 40) - Vector(0, 0, 5)), CONTENTS_WATER) ~= 0 end
		if not eau(cote) and eau(-cote) then cote = -cote end
		wep.mrpCote, wep.mrpVers = cote, v
	end
	local cote, v = wep.mrpCote, wep.mrpVers

	local depart = h + cote * (pv.L * 2.4 + 40) - v * 18 - Vector(0, 0, 5)
	local attente = h + cote * math.min(pv.L * 0.35, 10)
	local nez, frem

	if wep:GetState() == S.TOUCHE then
		 
		nez = h
		frem = 22
	else
		local f = approcheF(wep) or 1
		if f < GRIGNOTE then
			local k = f / GRIGNOTE
			k = k * k * (3 - 2 * k)
			nez = LerpVector(k, depart, attente) + v * math.sin(k * math.pi) * pv.L * 0.4
			frem = 9
		else
			nez = LerpVector(P.Grignote(wep), attente, h) + Vector(0, 0, math.sin(now * 3) * 0.6)
			frem = 4
		end
	end

	local u = -cote
	local yaw = u:Angle().y + math.sin(now * (frem > 10 and 26 or 9)) * frem
	local ang = Angle(0, yaw, pv.roulis or 0)
	P.PoserModele(pv.mdl, nez, ang, pv.echelle, true)
	local org = pv.mdl:GetPos()
	local c = P.CentreModele(pv.mdl).centre * pv.echelle
	c:Rotate(ang)
	pv.centre = org + c
	pv.mdl:SetupBones()
	pv.mdl:DrawModel()
	pv.yaw, pv.pos = yaw, org
end

local function hamecon(wep, bob, h)
	beam({ bob - Vector(0, 0, 1), h }, 0.07, ligneCouleur(wep))
	local v = wep.mrpVers or versPecheur(wep, h)
	render.SetColorMaterial()
	render.StartBeam(4)
		render.AddBeam(h, 0.12, 0, ACIER)
		render.AddBeam(h - Vector(0, 0, 1.6), 0.12, 0.33, ACIER)
		render.AddBeam(h - Vector(0, 0, 2.1) + v * 0.6, 0.12, 0.66, ACIER)
		render.AddBeam(h - Vector(0, 0, 1.3) + v * 1.0, 0.1, 1, ACIER)
	render.EndBeam()
	local a = P.Appats[math.max(1, wep:GetBait())] or P.Appats[1]
	render.DrawSphere(h - Vector(0, 0, 1.5), 0.75, 8, 8, APPAT_COULEUR[a.id] or ACIER)
end

hook.Add("PostDrawOpaqueRenderables", "MRP_Peche.SousLEau", function(depth, sky)
	if depth or sky then return end
	local now, eye = CurTime(), EyePos()

	for _, wep in MRP.EachOfClass(P.CanneClass) do
		if pecheurDe(wep) then
			local st = wep:GetState()
			local vu = false
			if (st == S.ATTENTE or st == S.TOUCHE) and wep:GetBobber():DistToSqr(eye) < 1800 * 1800 then
				local calme = bouchonCalme(wep)
				local h = calme - Vector(0, 0, profHamecon(wep, calme))
				local pv = (approcheF(wep) or st == S.TOUCHE) and poissonVenu(wep)
				if pv then
					if st == S.TOUCHE then
						 
						h = h + Vector(0, 0, -2 - math.abs(math.sin(now * 14)) * 3)
					end
					placerVenu(wep, pv, h, now)
					vu = true
				end
				hamecon(wep, bobberPos(wep), h)
			end

			 
			local pv = wep.mrpVenu
			if not vu and pv and IsValid(pv.mdl) then
				if st == S.DUEL or st == S.PRISE or not pv.pos then
					pv.mdl:Remove()
				else
					fuites[#fuites + 1] = { mdl = pv.mdl, depart = pv.centre or pv.pos, yaw = (pv.yaw or 0) + 180, t0 = now, roulis = pv.roulis or 0, echelle = pv.echelle }
				end
				wep.mrpVenu = nil
			end
		end
	end

	for i = #fuites, 1, -1 do
		local fu = fuites[i]
		local t = now - fu.t0
		if t > 1 or not IsValid(fu.mdl) then
			if IsValid(fu.mdl) then fu.mdl:Remove() end
			table.remove(fuites, i)
		else
			 
			local yaw = fu.yaw - 180 * math.max(0, 1 - t * 5)
			P.PoserModele(fu.mdl, fu.depart + Angle(0, fu.yaw, 0):Forward() * (60 * t + 190 * t * t),
				Angle(0, yaw + math.sin(now * 30) * 14, fu.roulis), fu.echelle)
			fu.mdl:SetupBones()
			fu.mdl:DrawModel()
		end
	end
end)






local function cameraEau(wep)
	local calme = bouchonCalme(wep)
	local h = calme - Vector(0, 0, profHamecon(wep, calme))
	local v = versPecheur(wep, h)
	local L = wep.mrpVenu and wep.mrpVenu.L or 0
	wep.mrpRecul = Lerp(math.min(1, FrameTime() * 2), wep.mrpRecul or 46, math.max(46, L * 1.15 + 18))
	local cam = h + v * wep.mrpRecul + Vector(0, 0, 2)
	local tr = util.TraceLine({ start = h, endpos = cam, mask = MASK_SOLID_BRUSHONLY })
	if tr.Hit then cam = h + (tr.HitPos - h) * 0.85 end
	if bit.band(util.PointContents(cam), CONTENTS_WATER) == 0 then return nil end
	return cam, (h - Vector(0, 0, 1) - cam):Angle()
end









local VUE_HZ = 30
local EAU_RT = { "_rt_WaterReflection", "_rt_WaterRefraction" }
local eauRT

local function texturesEau()
	if eauRT ~= nil then return eauRT end
	eauRT = false
	local l = {}
	for _, nom in ipairs(EAU_RT) do
		local t = CreateMaterial("mrp_peche_" .. nom, "UnlitGeneric", { ["$basetexture"] = nom }):GetTexture("$basetexture")
		if not t or t:IsError() then return eauRT end
		l[#l + 1] = { src = t, nom = nom }
	end
	eauRT = l
	return eauRT
end

local function copieEau(sens)
	local l = texturesEau()
	if not l then return end
	for _, e in ipairs(l) do
		local w, h = e.src:Width(), e.src:Height()
		if not e.bak or e.w ~= w or e.h ~= h then
			e.w, e.h = w, h
			e.bak = GetRenderTargetEx("mrp_peche_bak" .. e.nom .. "_" .. w .. "x" .. h, w, h,
				RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
		end
		if sens then render.CopyTexture(e.src, e.bak) else render.CopyTexture(e.bak, e.src) end
	end
end

 
function P.VueEau(wep, x, y, w, h)
	if not VUE_EAU:GetBool() then return false end
	local st = wep:GetState()
	if st ~= S.ATTENTE and st ~= S.TOUCHE then return false end
	if st == S.ATTENTE and CurTime() - wep:GetStateAt() < 0.6 then return false end

	local cam, ang = cameraEau(wep)
	if not cam then return false end

	 
	 
	 
	w, h = math.floor(w), math.floor(h)
	local v = P.VueRT
	if not v or v.w ~= w or v.h ~= h then
		local rt = GetRenderTargetEx("mrp_peche_vue_" .. w .. "x" .. h, w, h, RT_SIZE_LITERAL,
			MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGB888)
		v = { w = w, h = h, rt = rt, t = 0,
			mat = CreateMaterial("mrp_peche_vue_" .. w .. "x" .. h, "UnlitGeneric", { ["$basetexture"] = rt:GetName() }) }
		P.VueRT = v
	end

	local ok, err = true, nil
	local now = RealTime()
	if now - v.t >= 1 / VUE_HZ or v.wep ~= wep then
		v.t, v.wep = now, wep
		P.VueEauEnCours = true
		copieEau(true)
		render.PushRenderTarget(v.rt)
		ok, err = pcall(render.RenderView, {
			origin = cam, angles = ang, x = 0, y = 0, w = w, h = h,
			fov = 64, znear = 1, zfar = 2500,
			drawviewmodel = false, drawhud = false, dopostprocess = false, drawmonitors = false,
		})
		render.PopRenderTarget()
		copieEau(false)
		P.VueEauEnCours = false
	end
	if not ok and not P.VueEauErr then
		P.VueEauErr = true
		ErrorNoHalt("[mrp_peche] vue sous l'eau : " .. tostring(err) .. "\n")
	end
	if ok then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(v.mat)
		surface.DrawTexturedRect(math.floor(x), math.floor(y), w, h)
	end
	return ok
end






hook.Add("PlayerBindPress", "MRP_Peche.Molette", function(ply, bind, pressed)
	if not pressed then return end
	if not (string.find(bind, "invnext", 1, true) or string.find(bind, "invprev", 1, true)) then return end
	local w = ply:GetActiveWeapon()
	if not IsValid(w) or w:GetClass() ~= P.CanneClass then return end
	local st = w:GetState()
	if st < S.VOL or st > S.DUEL then return end

	if st == S.ATTENTE then
		net.Start("mrp_peche.Moulinet")
		net.SendToServer()
		w.mrpMouline = CurTime() + 0.3
	end
	return true
end)

 
 
 

local FX = P.FX


local function son(pos, s, lvl, pitch)
	if istable(s) then s = s[math.random(#s)] end
	sound.Play(s, pos, lvl or 70, pitch or 100, 0.8)
end

net.Receive("mrp_peche.Fx", function()
	local kind = net.ReadUInt(5)
	local ply = net.ReadEntity()
	local pos = net.ReadVector()
	local data = net.ReadTable() or {}

	local mine = ply == LocalPlayer()

	if kind == FX.PLOUF then
		splash(pos, 3)
		burst(pos, "eau", { n = 10 })
		son(pos, SONS.plouf, 68, math.random(95, 106))
		if P.Effrayer then P.Effrayer(pos) end
		if mine then
			local eau
			for _, e in ipairs(P.Eaux) do if e.id == data[2] then eau = e.nom end end
			float(pos + Vector(0, 0, 20), data[1] or eau or "Plouf", "ok")
		end
	elseif kind == FX.RATE then
		if mine then float(pos, tostring(data[1] or "Raté"), "ko") end
	elseif kind == FX.TOUCHE then
		splash(pos, 2)
		son(pos, SONS.plouf, 60, 135)
		if mine and fx() and fx().Shake then fx().Shake(0.6, 0.25) end
	elseif kind == FX.FERRE then
		splash(pos, 5)
		burst(pos, "eau", { n = 18, force = 1.4 })
		if mine then
			stamp("Ferré !", "ok")
		end
		if IsValid(ply) then ply:EmitSound(SONS.ferre, 70, 100, 0.9) end
	elseif kind == FX.CASSE then
		if mine then
			stamp("Ligne cassée", "ko")
		end
		if IsValid(ply) then ply:EmitSound(SONS.casse, 72, math.random(95, 105), 1) end
	elseif kind == FX.FILE then
		splash(pos, 2)
		if mine then float(pos + Vector(0, 0, 16), tostring(data[1] or "Il a filé !"), "ko") end
	elseif kind == FX.PRISE then
		local e = P.Especes[data[1] or 1] or P.Especes[1]
		splash(pos, 7)
		burst(pos, "eau", { n = 26, force = 1.8 })
		son(pos, SONS.sortie, 78)
		if P.Effrayer then P.Effrayer(pos) end

		if IsValid(ply) then jump(pos, ply:GetPos() + Vector(0, 0, 40), e, tonumber(data[2]) or 30) end

		if mine then
			float(pos + Vector(0, 0, 30), ("%s - %d cm - %.1f kg"):format(e.nom, data[2] or 0, data[3] or 0),
				e.rarete >= 3 and "rare" or "ok")
		end
	elseif kind == FX.APPAT then
		if mine then
			local a = P.Appats[data[1] or 1] or P.Appats[1]
			float({ x = ScrW() / 2, y = ScrH() * 0.62 }, ("Appât : %s (%d/%d)"):format(a.nom, data[1] or 1, data[2] or 1), "ok")
		end
	elseif kind == FX.EFFROI then
		splash(pos, 1.5)
		if P.Effrayer then P.Effrayer(pos) end
		if mine then float(pos + Vector(0, 0, 16), tostring(data[1] or "Ils s'écartent."), "ko") end
	elseif kind == FX.INFO then
		if mine then
			if MRP.Notify then MRP.Notify(tostring(data[1] or ""), "info", 4) end
		end
	end
	 
end)

 
 
 











if P.ViderBancsAvant then P.ViderBancsAvant() end    

P.CoinsVus = P.CoinsVus or {}
local bancs = {}           
local effrois = {}         

local function eauEn(x, y, zRef)
	local haut = util.TraceLine({ start = Vector(x, y, zRef + 160), endpos = Vector(x, y, zRef - 300), mask = MASK_WATER })
	if not haut.Hit then return nil end
	local fond = util.TraceLine({ start = haut.HitPos - Vector(0, 0, 2), endpos = haut.HitPos - Vector(0, 0, 800), mask = MASK_SOLID_BRUSHONLY })
	local z0 = fond.Hit and fond.HitPos.z or haut.HitPos.z - 800
	return haut.HitPos.z, haut.HitPos.z - z0
end

 
local function pointDEau(b)
	local c = b.coin
	for _ = 1, 10 do
		local a, r = math.Rand(0, math.pi * 2), math.sqrt(math.Rand(0.02, 1)) * c.rayon
		local x, y = c.pos.x + math.cos(a) * r, c.pos.y + math.sin(a) * r
		local surf, prof = eauEn(x, y, b.surface or c.pos.z)
		if surf and prof >= 28 then
			return Vector(x, y, surf - math.Clamp(prof * 0.35, 12, 46))
		end
	end
end

 
local function tirerEspece(coin)
	return P.Tirer and P.Tirer(coin.eau, false, false, 1, 0, coin.richesse) or nil
end

local function viderBanc(b)
	for _, f in ipairs(b.poissons or {}) do
		if IsValid(f.mdl) then f.mdl:Remove() end
	end
	b.poissons = {}
end

local function peuplerBanc(b)
	viderBanc(b)
	local c = b.coin

	 
	local surf = eauEn(c.pos.x, c.pos.y, c.pos.z)
	for _ = 1, 12 do
		if surf then break end
		local a, r = math.Rand(0, math.pi * 2), math.Rand(0.2, 1) * c.rayon
		surf = eauEn(c.pos.x + math.cos(a) * r, c.pos.y + math.sin(a) * r, c.pos.z)
	end
	if not surf then return end
	b.surface = surf

	local n = math.Clamp(math.floor(P.Int("poissons_par_coin") * math.Clamp(c.rayon / 800, 0.4, 1.5) + 0.5), 0, 20)
	for _ = 1, n do
		local e = tirerEspece(c)
		if not e then break end
		local taille = math.Rand(e.taille[1], (e.taille[1] + e.taille[2]) / 2)
		local m, echelle, vrai = P.ModeleEspece(e, taille)
		local p = pointDEau(b)
		if p and vrai then
			local mdl = ClientsideModel(m, RENDERGROUP_OPAQUE)
			if IsValid(mdl) then
				mdl:SetModelScale(echelle, 0)
				if (e.skin or 0) > 0 then mdl:SetSkin(e.skin) end
				local L = (e.longueur or 16) * echelle
				P.PoserModele(mdl, p, Angle(0, 0, e.roulis or 0), echelle)
				b.poissons[#b.poissons + 1] = {
					mdl = mdl, pos = p, yaw = math.Rand(0, 360), vit = 0, roulis = e.roulis or 0,
					echelle = echelle, demiH = demiHauteur(mdl, echelle, e.roulis),
					croisiere = math.Rand(10, 22) + L * 0.3, cible = pointDEau(b) or p,
					phase = math.Rand(0, 10), pause = 0,
				}
			end
		end
	end
end

 
function P.Effrayer(pos)
	effrois[#effrois + 1] = { pos = pos, t = CurTime() }
	if #effrois > 8 then table.remove(effrois, 1) end
end

local function rebatir()
	for _, b in pairs(bancs) do viderBanc(b) end
	bancs = {}
	for _, c in ipairs(P.CoinsVus) do bancs[c.id] = { coin = c, poissons = {}, actif = false } end
end
P.RebatirBancs = rebatir
P.ViderBancsAvant = function() for _, b in pairs(bancs) do viderBanc(b) end end

net.Receive("mrp_peche.Coins", function()
	local n = net.ReadUInt(10)
	local t = {}
	for i = 1, n do
		t[i] = { id = net.ReadUInt(32), pos = net.ReadVector(), rayon = net.ReadUInt(13), eau = net.ReadString(), richesse = net.ReadUInt(2) }
	end
	P.CoinsVus = t
	rebatir()
end)

local function demanderCoins()
	net.Start("mrp_peche.CoinsDemande")
	net.SendToServer()
end
hook.Add("InitPostEntity", "MRP_Peche.Coins", demanderCoins)
if IsValid(LocalPlayer()) then timer.Simple(1, demanderCoins) end

 
local function bouchonsALEau()
	local out = {}
	for _, w in MRP.EachOfClass(P.CanneClass) do
		local ply = w:GetOwner()
		if IsValid(ply) and ply:IsPlayer() and ply:GetActiveWeapon() == w then
			local st = w:GetState()
			if st == S.ATTENTE or st == S.TOUCHE then out[#out + 1] = w:GetBobber() end
		end
	end
	return out
end

local prochainTri = 0

hook.Add("Think", "MRP_Peche.Bancs", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end
	local now, dt = CurTime(), math.min(FrameTime(), 0.1)

	 
	if now >= prochainTri then
		prochainTri = now + 1
		local visibles = MRP.Settings and MRP.Settings.Get(P.SettingsID or "mrp_peche", "poissons_visibles") ~= false
		local eye = me:EyePos()
		local loin = P.Int("poissons_distance")
		for _, b in pairs(bancs) do
			local proche = visibles and eye:Distance(b.coin.pos) < loin + b.coin.rayon
			if proche and not b.actif then
				b.actif = true
				peuplerBanc(b)
			elseif not proche and b.actif then
				b.actif = false
				viderBanc(b)
			end
		end
	end

	local bobs
	for _, b in pairs(bancs) do
		if b.actif and #b.poissons > 0 then
			bobs = bobs or bouchonsALEau()
			for _, f in ipairs(b.poissons) do
				if IsValid(f.mdl) then
					 
					local fuite
					for _, ef in ipairs(effrois) do
						if now - ef.t < 1.6 and f.pos:DistToSqr(ef.pos) < 260 * 260 then fuite = ef.pos break end
					end

					local vise = f.cible
					local vmax = f.croisiere
					if fuite then
						local away = f.pos - fuite
						away.z = 0
						away:Normalize()
						vise = f.pos + away * 200
						vmax = f.croisiere * 4.5
					elseif f.pause > now then
						vmax = 2
					else
						 
						if f.curieux == nil then f.curieux = math.random() < 0.25 end
						if f.curieux then
							for _, bp in ipairs(bobs) do
								if bp:DistToSqr(b.coin.pos) < (b.coin.rayon + 100) ^ 2 then
									local tour = now * 0.6 + f.phase
									vise = bp + Vector(math.cos(tour) * 36, math.sin(tour) * 36, -18)
									vmax = f.croisiere * 0.7
									break
								end
							end
						end
						if vise == f.cible and f.pos:DistToSqr(f.cible) < 30 * 30 then
							f.cible = pointDEau(b) or f.cible
							if math.random() < 0.4 then f.pause = now + math.Rand(1, 4) end
						end
					end

					 
					local d = vise - f.pos
					local ecart = math.NormalizeAngle(d:Angle().y - f.yaw)
					local tourne = (fuite and 260 or 70) * dt
					f.yaw = f.yaw + math.Clamp(ecart, -tourne, tourne)
					local alig = math.max(0, math.cos(math.rad(ecart)))
					f.vit = Lerp(math.min(1, dt * 1.5), f.vit, vmax * (0.35 + 0.65 * alig))

					local np = f.pos + Angle(0, f.yaw, 0):Forward() * f.vit * dt
					np.z = Lerp(math.min(1, dt * 0.8), f.pos.z, vise.z)
					 
					local plafond = b.surface and b.surface - 4 - (f.demiH or 4)
					if plafond and np.z > plafond then np.z = plafond end
					f.pos = np

					 
					local battement = math.sin(now * (4 + f.vit * 0.25) + f.phase) * (4 + f.vit * 0.15)
					local tangage = math.Clamp((vise.z - np.z) * -0.8, -15, 15)
					P.PoserModele(f.mdl, np, Angle(tangage, f.yaw + battement, f.roulis or 0), f.echelle)
				end
			end
		end
	end
end)

hook.Add("ShutDown", "MRP_Peche.Bancs", function()
	for _, b in pairs(bancs) do viderBanc(b) end
end)

if #P.CoinsVus > 0 then rebatir() end

