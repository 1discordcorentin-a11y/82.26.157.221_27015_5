-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_base.lua























local S = MRP.Screen

MRP_METHLAB.E = MRP_METHLAB.E or {}
local E = MRP_METHLAB.E

E.UNITE = 0.1    

local function Col(role) return S.Col(role) end
E.Col = Col

 
 
 
 
function E.Debut(ent, pos, ang, largeur)
	local canevas = largeur / E.UNITE
	local tier = 1

	if S.Resolution then
		local fwd = ang:Forward()
		tier = S.Resolution(ent, pos - fwd * (largeur / 2), fwd, largeur, canevas) or 1
	end

	cam.Start3D2D(pos, ang, E.UNITE / (MRP.S(1) * tier))
	S.Begin(ent, nil, nil, tier)
end

function E.Fin()
	S.End()
	cam.End3D2D()
end

 
function E.Fond(x, y, w, h)
	S.Rect(x, y, w, h, MRP.Radius.LG, Col("Bg"))
	S.Outline(x, y, w, h, MRP.Radius.LG, 1, Col("Border"))
end

 
function E.Touche()
	return MRP.Keys.Bind("+use")
end

 
 
 
function E.Bouton(x, y, w, h, label, survol, opts)
	opts = opts or {}
	local r = MRP.Radius.MD
	local ink

	if opts.primary then
		S.Grad(x, y, w, h, r, survol and MRP.Grad.ActionHover or MRP.Grad.Brand)
		ink = MRP.Color.TextOnBrand
	elseif opts.danger then
		S.Rect(x, y, w, h, r, MRP.Alpha(MRP.Color.Danger, survol and 70 or 40))
		ink = MRP.Color.Danger
	else
		S.Rect(x, y, w, h, r, survol and Col("Track") or Col("Raise"))
		S.Outline(x, y, w, h, r, 1, Col("Border"))
		ink = Col("Text")
	end

	 
	if survol then
		S.Outline(x, y, w, h, r, 2, opts.primary and MRP.Color.TextOnBrand or MRP.Color.Primary)
	end

	local font = opts.font or MRP.Font.BodyStrong
	local tx = x + w / 2

	if opts.icon then
		local iw = math.min(h * 0.5, 18)
		local tw = S.TextW(label, font) + iw + 6
		local ix = x + (w - tw) / 2

		S.Icon(opts.icon, ix, y + (h - iw) / 2, iw, ink)
		tx = ix + iw + 6 + (tw - iw - 6) / 2
	end

	S.Text(S.Fit(label, font, w - 10), font, tx, y + h / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	if survol then
		local k = E.Touche()
		local kf = MRP.Font.Micro
		local kw = math.max(16, S.TextW(k, kf) + 8)

		S.Rect(x + w - kw - 4, y + 4, kw, 14, MRP.Radius.XS, opts.primary and MRP.Color.TextOnBrand or MRP.Color.Primary)
		S.Text(k, kf, x + w - kw / 2 - 4, y + 11, opts.primary and MRP.Color.Primary or MRP.Color.TextOnBrand,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
 
function E.Image(nom, cx, cy, taille, col, rot)
	local mat = zclib.Materials.Get(nom)
	if not mat then return end

	local K = S.K()

	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	surface.SetMaterial(mat)
	surface.DrawTexturedRectRotated(cx * K, cy * K, taille * K, taille * K, rot or 0)
end

 
function E.Besoin(image, nombre, consigne, W, H)
	local s = math.min(W, H) * 0.42

	E.Image(image, -W / 4, -4, s, Col("Text"))
	S.Text("×" .. tostring(nombre), MRP.Font.H1, W / 8, -6, MRP.Color.Primary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	S.Text(S.Fit(consigne, MRP.Font.Small, W - 12), MRP.Font.Small, 0, H / 2 - 12, Col("Soft"),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
function E.Attente(texte, W, H, tourne, image)
	if image then
		E.Image(image, 0, -10, math.min(W, H) * 0.45, Col("Soft"))
	elseif tourne then
		local a = (CurTime() * 240) % 360
		S.Arc(0, -10, 14, 3, a, a + 270, MRP.Color.Primary)
	end

	S.Text(S.Fit(texte, MRP.Font.Small, W - 12), MRP.Font.Small, 0, H / 2 - 12, Col("Soft"),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
 
 
function E.Avancement(frac, titre, W, H, detail)
	frac = math.Clamp(frac or 0, 0, 1)

	S.Text(titre, MRP.Font.Small, 0, -H / 2 + 14, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	S.Text(math.Round(frac * 100) .. " %", MRP.Font.H1, 0, -4, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	S.Bar(-W / 2 + 12, H / 2 - 18, W - 24, 6, frac, MRP.Color.Primary)

	if detail then
		S.Text(detail, MRP.Font.Micro, 0, H / 2 - 30, Col("Muted"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
function E.Viseur(pos, ang, W, H)
	local cx, cy = zmlab2.Interface.GetCursorPos(pos, ang)
	if not cx then return end

	cx, cy = cx / 2, cy / 2
	if math.abs(cx) > W / 2 or math.abs(cy) > H / 2 then return end

	S.Circle(cx, cy, 2.6, MRP.Alpha(MRP.Color.Black, 170))
	S.Circle(cx, cy, 1.8, MRP.Color.White)
end

 
 
 

function E.Grammes(n)
	return MRP.Number(math.Round(n or 0)) .. " " .. (zmlab2.config.UoM or "g")
end

function E.NomMeth(t)
	local d = zmlab2.config.MethTypes[t]
	return d and d.name or "Meth"
end

function E.CouleurMeth(t)
	local d = zmlab2.config.MethTypes[t]
	return d and d.color or MRP.Color.Primary
end

