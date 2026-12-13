-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/cl_plates.lua







local E = MRP_Eboueur

local DESCRIBE = {
	conteneur = function(plate, ent)
		local n, max = ent:GetNW2Int(E.NW.stock, 0), math.max(E.Int("conteneur_max"), 1)
		plate.title = "Conteneur"

		 
		if not E.IsEboueur(LocalPlayer()) then
			plate.subtitle = E.Bool("cachette") and (("%s : se cacher dedans"):format(MRP.Keys.Bind("+use"))) or "Ordures ménagères"
			plate.tone = "default"
			plate.progress = nil
			return
		end

		if n <= 0 then
			plate.subtitle = "Vide"
			plate.tone = "default"
		else
			plate.subtitle = n == 1 and "1 sac" or (n .. " sacs")
			if ent:GetNW2Bool(E.NW.brille, false) then
				plate.subtitle = plate.subtitle .. ", quelque chose brille"
				plate.tone = "warning"
			else
				plate.tone = "default"
			end
		end
		plate.progress = n / max
	end,
}

function E.AttachPlate(ent, kind)
	if not (MRP.World and MRP.World.Attach) or not DESCRIBE[kind] then return end

	 
	MRP.World.Attach(ent, { icon = "trash", speed = 9, maxDist = 260, update = DESCRIBE[kind] })
end

 
 
 

local GLOW = Material("sprites/light_glow02_add")

function E.DrawShine(ent)
	local t = CurTime()
	local pos = ent:WorldSpaceCenter() + Vector(0, 0, ent:OBBMaxs().z * 0.5 + 6)
	local a = 120 + math.sin(t * 4 + ent:EntIndex()) * 80
	local col = MRP.Brand and MRP.Brand.Peach or color_white

	render.SetMaterial(GLOW)
	render.DrawSprite(pos, 26, 26, Color(col.r, col.g, col.b, a))

	if (ent.mrpEbSpark or 0) < t and LocalPlayer():GetPos():DistToSqr(pos) < 1200 * 1200 then
		ent.mrpEbSpark = t + math.Rand(1.2, 2.2)
		if MRP.Fx and MRP.Fx.Burst then MRP.Fx.Burst(pos, "etincelles", { n = 4, force = 0.4 }) end
	end
end

