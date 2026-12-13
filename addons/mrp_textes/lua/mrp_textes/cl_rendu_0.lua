-- oink.industries
-- lua source: addons/mrp_textes/lua/mrp_textes/cl_rendu.lua












local T = MRP_Textes

T.Liste = T.Liste or {}

local PX = 96  

local cvDistance = CreateClientConVar("mrp_textes_distance", "1", true, false,
	"Distance d'affichage des textes, en part du réglage du serveur (0,25 à 1).", 0.25, 1)
local cvLumieres = CreateClientConVar("mrp_textes_lumieres", "1", true, false,
	"Les néons éclairent les murs autour d'eux (0 : non).", 0, 1)

 
 
 

local function creerPolices()
	for i, p in ipairs(T.Polices) do
		local base = { font = p.famille, size = PX, weight = p.poids or 500, extended = true, antialias = true }
		surface.CreateFont("MRP_Textes.P" .. i, base)
		surface.CreateFont("MRP_Textes.O" .. i, table.Merge(table.Copy(base), { outline = true }))
		surface.CreateFont("MRP_Textes.G" .. i, table.Merge(table.Copy(base), { blursize = 10, additive = true }))
	end
end
creerPolices()

 
 
 

 
 
 
function T.Mesurer(c)
	if c._m then return c._m end

	local m = { l = {}, h = 0, w = 0 }
	surface.SetFont("MRP_Textes.P" .. c.po)

	for i, l in ipairs(c.li) do
		local wpx, hpx = surface.GetTextSize(l.t ~= "" and l.t or " ")
		local hauteur = l.s * T.UNITE
		local sc = hauteur / math.max(hpx, 1)
		m.l[i] = { wpx = wpx, hpx = hpx, sc = sc, h = hauteur, w = wpx * sc }
		m.h = m.h + hauteur
		m.w = math.max(m.w, wpx * sc)
	end

	c._m = m
	return m
end

 
 
 

local blanc = Color(255, 255, 255)
local tmp = Color(0, 0, 0)

 
local function bruit(n)
	n = (n * 7919) % 104729
	return (n % 97) / 97
end

local function alphaEffet(fx, now, graine)
	if fx == 2 then
		return ((now * 1.4 + graine * 0.37) % 1) < 0.6 and 1 or 0.12
	elseif fx == 3 then
		return 0.6 + 0.4 * math.sin(now * 3 + graine)
	elseif fx == 4 then
		local k = math.floor(now * 14 + graine * 7)
		if bruit(k) < 0.07 then return 0.15 end
		if bruit(k + 3) < 0.05 then return 0.55 end
	end
	return 1
end

local function couleurLigne(l, fx, i, now, graine)
	if fx == 1 then
		local h = HSVToColor((now * 90 + i * 40 + graine * 13) % 360, 0.75, 1)
		tmp.r, tmp.g, tmp.b, tmp.a = h.r, h.g, h.b, l.c.a
		return tmp
	end
	tmp.r, tmp.g, tmp.b, tmp.a = l.c.r, l.c.g, l.c.b, l.c.a
	return tmp
end

local plaque = Color(0, 0, 0)

 
 
 
function T.Dessiner(c, pos, ang, alpha, graine)
	local m = T.Mesurer(c)
	local now = CurTime()
	local fxA = alphaEffet(c.fx, now, graine or 0)
	local down, nrm = ang:Right(), ang:Up()

	 
	if c.st == 3 then
		local pad = (m.l[1] and m.l[1].h or 8) * 0.35
		local k = 0.1
		local w, h = (m.w + pad * 2) / k, (m.h + pad * 2) / k
		plaque.r, plaque.g, plaque.b, plaque.a = c.fd.r, c.fd.g, c.fd.b, c.fd.a * alpha
		cam.Start3D2D(pos, ang, k)
			draw.RoundedBox(math.min(pad / k * 0.6, 40), -w / 2, -h / 2, w, h, plaque)
		cam.End3D2D()
	end

	local base = pos + nrm * 0.08
	local y = -m.h / 2

	for i, l in ipairs(c.li) do
		local ml = m.l[i]
		if l.t ~= "" then
			local col = couleurLigne(l, c.fx, i, now, graine or 0)
			local a = col.a * alpha * fxA
			local x0, y0 = -ml.wpx / 2, -ml.hpx / 2

			cam.Start3D2D(base + down * (y + ml.h / 2), ang, ml.sc)
				if c.st == 2 then
					 
					surface.SetFont("MRP_Textes.G" .. c.po)
					surface.SetTextColor(col.r, col.g, col.b, a)
					surface.SetTextPos(x0, y0) surface.DrawText(l.t)
					surface.SetTextPos(x0, y0) surface.DrawText(l.t)
					surface.SetFont("MRP_Textes.P" .. c.po)
					surface.SetTextColor(Lerp(0.55, col.r, blanc.r), Lerp(0.55, col.g, blanc.g), Lerp(0.55, col.b, blanc.b), a)
					surface.SetTextPos(x0, y0) surface.DrawText(l.t)
				else
					surface.SetFont((c.st == 1 and "MRP_Textes.O" or "MRP_Textes.P") .. c.po)
					surface.SetTextColor(col.r, col.g, col.b, a)
					surface.SetTextPos(x0, y0) surface.DrawText(l.t)
				end
			cam.End3D2D()
		end
		y = y + ml.h
	end
end

 
 
 

local proches = {}
local prochainTri = 0

function T.Invalider() prochainTri = 0 end

function T.DistanceMax()
	return T.Num("distance") * math.Clamp(cvDistance:GetFloat(), 0.25, 1)
end

local function trier()
	local eye = EyePos()
	local max = T.DistanceMax()
	local max2 = max * max
	local n = 0
	for _, t in pairs(T.Liste) do
		if t.pos:DistToSqr(eye) < max2 then
			n = n + 1
			proches[n] = t
		end
	end
	for i = n + 1, #proches do proches[i] = nil end
end

 
 
 

function T.OutilEnMain()
	local ply = LocalPlayer()
	if not IsValid(ply) then return false end
	local w = ply:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == "gmod_tool" and GetConVarString("gmod_toolmode") == T.OUTIL
end

 
function T.Direction()
	if vgui.CursorVisible() and T.EditeurOuvert and T.EditeurOuvert() then
		local mx, my = input.GetCursorPos()
		local p = vgui.GetHoveredPanel()
		if IsValid(p) and p ~= vgui.GetWorldPanel() then return nil end
		return gui.ScreenToVector(mx, my)
	end
	return LocalPlayer():EyeAngles():Forward()
end

function T.TraceVisee(dir)
	dir = dir or T.Direction()
	if not dir then return nil end
	local eye = LocalPlayer():EyePos()
	return util.TraceLine({ start = eye, endpos = eye + dir * T.PORTEE, filter = LocalPlayer(), mask = MASK_SOLID_BRUSHONLY })
end

 
 
 

hook.Add("PostDrawTranslucentRenderables", "MRP_Textes.Rendu", function(depth, skybox, skybox3d)
	if depth or skybox or skybox3d then return end

	local now = RealTime()
	if now >= prochainTri then
		prochainTri = now + 0.2
		trier()
	end

	local eye = EyePos()
	local regard = EyeVector()
	local max = T.DistanceMax()
	local fondu = max * 0.2
	local edite = T.Edition

	for i = 1, #proches do
		local t = proches[i]
		local vers = t.pos - eye
		 
		if vers:Dot(t.n) < 0 then
			local d = vers:Length()
			 
			if d < 200 or vers:Dot(regard) > d * 0.25 then
				local a = math.Clamp((max - d) / fondu, 0, 1)
				if a > 0 then
					local c = (edite == t.id and T.Apercu) or t.c
					T.Dessiner(c, t.pos, t.ang, a, t.id)
				end
			end
		end
	end

	 
	if not edite and T.Apercu and T.OutilEnMain() then
		local tr = T.TraceVisee()
		local pos, ang = T.Placement(tr, LocalPlayer():EyeAngles().y)
		if pos then T.Dessiner(T.Apercu, pos, ang, 0.55, 0) end
	end
end)

 
 
 

local lumineux = {}

hook.Add("Think", "MRP_Textes.Lumieres", function()
	if not cvLumieres:GetBool() or #proches == 0 then return end

	local eye = EyePos()
	local n = 0
	for i = 1, #proches do
		local t = proches[i]
		if t.c.st == 2 then
			local d = t.pos:DistToSqr(eye)
			if d < 900 * 900 then
				n = n + 1
				lumineux[n] = t
				t._d = d
			end
		end
	end
	for i = n + 1, #lumineux do lumineux[i] = nil end
	if n == 0 then return end
	if n > 1 then table.sort(lumineux, function(a, b) return a._d < b._d end) end

	local now = CurTime()
	for k = 1, math.min(3, n) do
		local t = lumineux[k]
		local l = t.c.li[1]
		local dl = DynamicLight(52400 + k)
		if dl and l then
			local col = couleurLigne(l, t.c.fx, 1, now, t.id)
			local m = T.Mesurer(t.c)
			dl.pos = t.pos + t.n * 10
			dl.r, dl.g, dl.b = col.r, col.g, col.b
			dl.brightness = 1.2 * alphaEffet(t.c.fx, now, t.id)
			dl.decay = 2000
			dl.size = math.Clamp(m.w * 1.6 + 60, 80, 320)
			dl.dietime = now + 0.15
		end
	end
end)

 
 
 

net.Receive(T.Net.Lot, function()
	local n = net.ReadUInt(6)
	for _ = 1, n do
		local t = {
			id = net.ReadUInt(16), sid = net.ReadString(), nom = net.ReadString(),
			pos = net.ReadVector(), ang = net.ReadAngle(), perm = net.ReadBool(),
		}
		t.c = T.LireContenu()
		t.n = t.ang:Up()
		T.Liste[t.id] = t
	end
	T.Invalider()
	if T.ListeChangee then T.ListeChangee() end
end)

net.Receive(T.Net.Retirer, function()
	local n = net.ReadUInt(12)
	for _ = 1, n do
		local id = net.ReadUInt(16)
		T.Liste[id] = nil
		if T.Edition == id and T.FinEdition then T.FinEdition() end
	end
	T.Invalider()
	if T.ListeChangee then T.ListeChangee() end
end)

local function demander()
	net.Start(T.Net.Demande)
	net.SendToServer()
end

hook.Add("InitPostEntity", "MRP_Textes.Demande", demander)
 
if IsValid(LocalPlayer()) and next(T.Liste) == nil then timer.Simple(1, demander) end

