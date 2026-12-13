-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_tableau.lua












local B = MRP_BTP
local S = MRP.Screen

local W = 360    

local function surfaceOf(ent)
	if ent.mrpSurf then return ent.mrpSurf end

	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	ent.mrpSurf = {
		origin = Vector(mins.x, maxs.y, maxs.z),
		right = Vector(1, 0, 0),
		down = Vector(0, -1, 0),
		width = maxs.x - mins.x,
		height = maxs.y - mins.y,
	}

	return ent.mrpSurf
end

local function orders()
	local out = {}
	for _, class in ipairs(B.PostClasses) do
		for _, e in MRP.EachOfClass(class) do
			if e.GetState and e:GetState() == B.S_ORDERED then out[#out + 1] = e end
		end
	end
	table.sort(out, function(a, b) return B.PostName(a) < B.PostName(b) end)
	return out
end

local function card(e, x, y, w)
	local kind = B.Kinds[e.MRPBTPKind] or B.Kinds.dalle
	local h = 92

	S.Rect(x, y, w, h, MRP.Radius.LG, S.Col("Raise"))
	S.Icon(kind.icon, x + 14, y + 16, 26, MRP.Color.Warning)
	S.Text(kind.order, MRP.Font.BodyStrong, x + 50, y + 14, S.Col("Text"))
	S.Text(B.PostName(e), MRP.Font.Small, x + 50, y + 40, S.Col("Muted"))
	S.Text(MRP.Money(e:GetPrime()), MRP.Font.Money, x + w - 14, y + 14, MRP.Color.Success, TEXT_ALIGN_RIGHT)

	S.Bar(x + 14, y + h - 18, w - 28, 8, e:GetProgress(), MRP.Color.Warning)

	return h
end

function B.DrawTableau(ent)
	local D = MRP.Device
	local eye = EyePos()
	if eye:DistToSqr(ent:GetPos()) > D.DrawDist * D.DrawDist then return end

	local surf = surfaceOf(ent)
	local o, ang, right, _, normal = S.Place(ent, surf)
	if (eye - o):Dot(normal) <= 0 then return end

	local H = math.floor(W * surf.height / surf.width)
	local tier = S.Resolution and S.Resolution(ent, o, right, surf.width, W) or 1
	local pad = D.CompactPad + 6

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(ent, nil, nil, tier)

		S.Rect(0, 0, W, H, MRP.Radius.XL, S.Col("Bg"))

		 
		S.Grad(0, 0, W, 96, MRP.Radius.XL, MRP.Grad.Brand)
		S.Text("Chantier", MRP.Font.H3, pad, 20, MRP.Color.TextOnBrand)
		S.Text("Commandes ouvertes", MRP.Font.Small, pad, 56, MRP.Color.TextOnBrand)

		local list = orders()
		local y = 96 + pad

		if #list == 0 then
			S.Text("Aucune commande pour l'instant.", MRP.Font.Body, pad, y, S.Col("Soft"))
			S.Text("Le chef en ouvre une d'ici peu.", MRP.Font.Small, pad, y + 30, S.Col("Muted"))
		else
			for _, e in ipairs(list) do
				if y + 92 > H - 90 then break end
				y = y + card(e, pad, y, W - pad * 2) + D.Gap
			end
		end

		 
		local team = math.floor(B.Num("team_bonus") + 0.5)
		S.Wrap(("Payé à la tâche, au prorata du travail. À plusieurs sur une commande : +%d %% par ouvrier en plus."):format(team),
			MRP.Font.Small, pad, H - 80, W - pad * 2, S.Col("Muted"), 3, 22)

		S.End()
	cam.End3D2D()
end

