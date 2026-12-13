-- oink.industries
-- lua source: addons/mrp_keypad/lua/mrp_keypad/cl_ecran.lua


























local K = MRP_Keypad
local S = MRP.Screen
local Col = S.Col

 
local PT = 0.03





K.Surfaces = {
	ecran = {
		origin = Vector(1.164184, -3.578613, 6.865723),
		right = Vector(0, 1, 0), down = Vector(0, 0, -1),
		canvas = 240, canvasH = 120,
		width = 240 * PT, height = 120 * PT,
	},
	pave = {
		origin = Vector(1.22, -3.177233, 1.159668),
		right = Vector(0, 1, 0), down = Vector(0, 0, -1),
		canvas = 212, canvasH = 237,
		width = 212 * PT, height = 237 * PT,
	},
}

local TOUCHE_W, TOUCHE_H = 62, 51
local GOUTTIERE_X, GOUTTIERE_Y = 13, 11

local CODE_MAX = 4

 
 
 

 
function K.AjouterChiffre(ent, chiffre)
	if not IsValid(ent) or ent:GetClass() ~= "s_keypad" or ent:GetSkin() ~= 0 then return end
	if ent:GetBodygroup(2) ~= 0 then return end
	if ent:GetPos():DistToSqr(LocalPlayer():GetPos()) > sKeypad.config.MaxDistance then return end

	local code = tostring(ent.Code or "")
	if #code >= CODE_MAX then return end

	ent.Code = code .. chiffre
end

 
function K.Valider(ent)
	if not IsValid(ent) or not ent.Code or ent.Code == "" then return end

	local code = tonumber(ent.Code)
	ent.Code = nil
	if not code then return end

	net.Start("sK:Handeler")
		net.WriteUInt(1, 2)
		net.WriteUInt(math.Clamp(code, 0, 9999), 14)
	net.SendToServer()
end

local function codeMasque()
	 
	if MRP.Streamer and MRP.Streamer() then return true end

	local cv = GetConVar("skeypad_hidecode")
	return cv and cv:GetBool() or false
end

 
 
 

local MODES = {
	[0] = { "Code", "lock" },
	[1] = { "Empreinte", "user" },
	[2] = { "Carte", "license" },
}

local function bandeau(W, mode, ton)
	local m = MODES[mode] or MODES[0]

	S.Rect(0, 0, W, 4, MRP.Radius.None, ton)
	S.Icon(m[2], 12, 13, 16, Col("Muted"))
	S.Text(MRP.Upper(m[1]), MRP.Font.Micro, 34, 21, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function centre(W, H, icone, texte, col)
	local font = MRP.Font.BodyStrong
	local iw = 22
	local tw = S.TextW(texte, font)
	local x = (W - iw - 8 - tw) / 2
	local cy = H / 2 + 12

	S.Icon(icone, x, cy - iw / 2, iw, col)
	S.Text(texte, font, x + iw + 8, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function cases(W, H, ent)
	local code = tostring(ent.Code or "")
	local masque = codeMasque()
	local cw, ch, gap = 40, 50, 10
	local total = CODE_MAX * cw + (CODE_MAX - 1) * gap
	local x0 = (W - total) / 2
	local y = H / 2 + 12 - ch / 2

	for i = 1, CODE_MAX do
		local x = x0 + (i - 1) * (cw + gap)
		local chiffre = string.sub(code, i, i)
		local courante = i == #code + 1

		S.Rect(x, y, cw, ch, MRP.Radius.SM, Col("Raise"))
		S.Outline(x, y, cw, ch, MRP.Radius.SM, courante and 2 or 1, courante and MRP.Color.Primary or Col("Border"))

		if chiffre ~= "" then
			S.Text(masque and "•" or chiffre, MRP.Font.H3, x + cw / 2, y + ch / 2, Col("Text"),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

 
 
function K.DessinerEcran(ent)
	local surf = K.Surfaces.ecran
	local o, ang, right, _, normal = S.Place(ent, surf)
	if (EyePos() - o):Dot(normal) <= 0 then return end

	local W, H = surf.canvas, surf.canvasH
	local tier = S.Resolution(ent, o, right, surf.width, W)
	local skin = ent:GetSkin()
	local mode = ent:GetBodygroup(2)

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		 
		 
		S.Begin(ent, nil, nil, tier)

		S.Rect(0, 0, W, H, MRP.Radius.SM, Col("Bg"))

		if skin == 1 then
			bandeau(W, mode, MRP.Color.Success)
			centre(W, H, "check", "Accès autorisé", MRP.Color.Success)
		elseif skin == 2 then
			bandeau(W, mode, MRP.Color.Danger)
			centre(W, H, "close", "Accès refusé", MRP.Color.Danger)
		elseif mode == 0 then
			bandeau(W, mode, Col("Border"))
			cases(W, H, ent)
		elseif mode == 1 then
			bandeau(W, mode, Col("Border"))
			centre(W, H, "user", "Posez la main", Col("Text"))
		else
			bandeau(W, mode, Col("Border"))
			centre(W, H, "license", "Insérez la carte", Col("Text"))
		end

		S.End()
	cam.End3D2D()

	 
	if skin ~= 0 then ent.Code = nil end
end

 
 
 

local function touche(col, ligne)
	return col * (TOUCHE_W + GOUTTIERE_X), ligne * (TOUCHE_H + GOUTTIERE_Y)
end

 
 
function K.DessinerPave(ent)
	if ent:GetSkin() ~= 0 or ent:GetBodygroup(2) ~= 0 then return end

	local surf = K.Surfaces.pave
	local o, ang, right, down, normal = S.Place(ent, surf)
	if (EyePos() - o):Dot(normal) <= 0 then return end

	local W, H = surf.canvas, surf.canvasH
	local cx, cy = S.Aim(ent, o, right, down, normal, surf.width, W, H)
	local tier = S.Resolution(ent, o, right, surf.width, W)
	local font = MRP.Font.H3

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(ent, cx, cy, tier)

		for i = 1, 9 do
			local x, y = touche((i - 1) % 3, math.floor((i - 1) / 3))
			if S.Button("k" .. i, x, y, TOUCHE_W, TOUCHE_H, tostring(i), { font = font }) then
				K.AjouterChiffre(ent, i)
			end
		end

		local x, y = touche(0, 3)
		if S.IconButton("effacer", x, y, TOUCHE_W, TOUCHE_H, "close", { size = 0.42 }) then
			ent.Code = nil
		end

		x, y = touche(1, 3)
		if S.Button("k0", x, y, TOUCHE_W, TOUCHE_H, "0", { font = font }) then
			K.AjouterChiffre(ent, 0)
		end

		x, y = touche(2, 3)
		if S.Button("ok", x, y, TOUCHE_W, TOUCHE_H, "OK", { variant = "primary", font = MRP.Font.BodyStrong,
			disabled = not ent.Code or ent.Code == "" }) then
			K.Valider(ent)
		end

		S.End()
	cam.End3D2D()
end

 
 
 

local function fente(ent)
	local pos = ent:LocalToWorld(Vector(1.164121, 0.010070, -2.142578))
	local ang = ent:LocalToWorldAngles(Angle(90, 0, 0))
	local taille = 158
	local k = MRP.S(1)

	 
	 
	cam.Start3D2D(pos, ang, PT / k)
		local x, y, t = -taille / 2 * k, -taille / 2 * k, taille * k
		MRP.Draw.RoundedBox(x, y, t, t, MRP.Radius.LG * k, MRP.Color.Surface)
		MRP.Draw.Outline(x, y, t, t, MRP.Radius.LG * k, k, MRP.Color.Border)
		MRP.Icon("license", x + t * 0.22, y + t * 0.22, t * 0.56, MRP.Color.TextSoft)
	cam.End3D2D()
end

 
 
 

 
 
 
local modeleOk

hook.Add("MRP_Contenu.Monte", "MRP_Keypad.Modele", function() modeleOk = nil end)

function K.DessinerClavier(self)
	if modeleOk == nil then modeleOk = util.IsValidModel("models/sterling/stromic_skeypad.mdl") end

	if modeleOk then
		self:DrawModel()
	else
		local pos, ang, mins, maxs = self:GetPos(), self:GetAngles(), self:OBBMins(), self:OBBMaxs()
		if not pos or not ang or not mins or not maxs then return end
		render.DrawBox(pos, ang, mins, maxs - Vector(0.25, 0, 0), MRP.Color.Surface)
	end

	local d = MRP.Device.DrawDist
	if EyePos():DistToSqr(self:GetPos()) > d * d then return end

	K.DessinerPave(self)
	K.DessinerEcran(self)

	if self:GetBodygroup(2) == 2 then fente(self) end
end

 
function K.DrawScreen(ent) if IsValid(ent) then K.DessinerEcran(ent) end end
function K.DrawKeypad(ent) if IsValid(ent) then K.DessinerPave(ent) end end

 
 
 

local function bouge(a, b)
	return a:DistToSqr(b) > 0.01
end





local defile, defileT = "", 0
local function codeDefilant()
	if CurTime() - defileT > 0.15 then
		defileT = CurTime()
		defile = string.format("%05X", math.random(0, 0xFFFFF))
	end
	return defile
end

function K.DessinerCracker(self)
	self:DrawModel()

	 
	if not self.startPos then self.startPos = self:GetPos() end
	if self.dropped or bouge(self:GetPos(), self.startPos) then self.dropped = true return end

	 
	 
	 
	local pos, ang
	if self:GetModel() == "models/modernlyrp/heist/cracker.mdl" then
		pos = self:LocalToWorld(Vector(-1.7, 0, 0.23))
		ang = (-self:GetRight()):AngleEx(self:GetUp())
	else
		pos = self:LocalToWorld(Vector(1.38, 0.68, 4.316))
		ang = self:LocalToWorldAngles(Angle(0, -90, 0))
	end
	local k = MRP.S(1)
	local font = MRP.Font.HudStrong
	local texte = codeDefilant()
	local w = MRP.TextWidth(texte, font) + MRP.S(MRP.Space.SM) * 2
	local h = MRP.S(26)

	cam.Start3D2D(pos, ang, 0.017 / k)
		MRP.Draw.RoundedBox(-w / 2, -h / 2, w, h, MRP.S(MRP.Radius.XS), MRP.Color.OverlayBg)
		MRP.Draw.Text(texte, font, 0, 0, MRP.Color.Success, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

