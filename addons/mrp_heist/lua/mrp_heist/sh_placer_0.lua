-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/sh_placer.lua































MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

H.Placers = H.Placers or {}

 
H.PlacerNet = "mrp_heist.Placer"
H.PlacerOp = { STATE = 1, PLACE = 2, REMOVE = 3 }

H.PlacerReach = 1500    

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function H.RegisterPlacer(id, def)
	assert(isstring(id) and istable(def) and istable(def.kinds), "outil de pose invalide")

	def.id = id
	H.Placers[id] = def

	hook.Run("MRP_Heist.PlacerRegistered", id, def)
end

 
function H.PlacerPoseKind(id, kind)
	return ("heist.%s.%s"):format(id, kind)
end

 
 
 
 
 
 
function H.PlacementFor(def, kind, tr, ply, mins, turn)
	local k = def.kinds[kind]
	if not k then return nil, "Sorte inconnue." end
	if not tr.Hit or tr.HitSky then return nil, "Visez une surface." end

	turn = turn or 0

	if k.ceiling then
		local pos, ang = H.Camera.Mount(tr, ply)
		if not pos then return nil, ang end

		ang.y = ang.y + turn

		return pos, ang
	end

	if k.wall then
		if math.abs(tr.HitNormal.z) > 0.7 then return nil, "Visez un mur." end

		 
		return tr.HitPos + tr.HitNormal * -mins.x, tr.HitNormal:Angle()
	end

	if tr.HitNormal.z < 0.7 then return nil, "Visez le sol." end

	 
	return tr.HitPos + Vector(0, 0, -mins.z), Angle(0, ply:EyeAngles().y + 180 + (k.yaw or 0) + turn, 0)
end

 
local function room(def, kind, count)
	local max = def.kinds[kind].max or 1

	 
	return max == 1 or count < max
end

H.PlacerRoom = room

 
 
H.RegisterPlacer("bank", {
	title = "Banque",
	privilege = "mrp_heist_manage",
	tab = "mrp_heist",
	kinds = H.Kinds, order = H.KindOrder, models = H.Models, required = H.RequiredKinds,
	classes = { mrp_heist_station = true, mrp_heist_door = true, mrp_heist_camera = true },

	 
	pointTitle = function(point) return point.kind == "entry" and H.EntryTitle and H.EntryTitle(point) or nil end,

	count = function(kind) return #H.PointsOf(kind) end,
	points = function(kind) return H.PointsOf(kind) end,
	add = function(kind, pos, ang, cb) H.AddPoint(kind, pos, ang, cb) end,
	update = function(id, pos, ang, cb) H.UpdatePoint(id, pos, ang, cb) end,
	remove = function(id, cb) H.RemovePoint(id, cb) end,
	pointOfEntity = function(ent) return H.PointOfEntity(ent) end,
})

