-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/cl_face.lua

















local S = MRP_Style

local FADE = 0.25

 
 
local flexIds = {}

local function flexId(ent, name)
	local model = ent:GetModel() or ""
	local byName = flexIds[model]

	if not byName then
		byName = {}
		flexIds[model] = byName
	end

	local id = byName[name]

	if id == nil then
		id = ent:GetFlexIDByName(name) or false
		byName[name] = id
	end

	return id or nil
end

 
 
 
local function apply(ent, from, to, t)
	local fromFlex = from and from.flex
	local toFlex = to and to.flex

	if fromFlex then
		for name, w in pairs(fromFlex) do
			local id = flexId(ent, name)

			if id then
				local target = toFlex and toFlex[name] or 0
				ent:SetFlexWeight(id, Lerp(t, w, target))
			end
		end
	end

	if toFlex then
		for name, w in pairs(toFlex) do
			if not (fromFlex and fromFlex[name]) then
				local id = flexId(ent, name)
				if id then ent:SetFlexWeight(id, w * t) end
			end
		end
	end
end

 
function S.ApplyFace(ent, item, previous)
	if previous and previous ~= item then apply(ent, previous, nil, 1) end
	if item then apply(ent, nil, item, 1) end
end





S.Faces = S.Faces or setmetatable({}, { __mode = "k" })

local Faces = S.Faces

hook.Add("PrePlayerDraw", "MRP_Style.Face", function(ply)
	local item = S.WornItem(ply, "face")
	local f = Faces[ply]

	if not f then
		if not item then return end

		f = { cur = nil, at = 0 }
		Faces[ply] = f
	end

	local now = RealTime()

	if f.cur ~= item then
		f.prev, f.cur, f.at = f.cur, item, now
	end

	local t = math.Clamp((now - f.at) / FADE, 0, 1)

	if t < 1 then
		apply(ply, f.prev, f.cur, t)
		return
	end

	if f.prev then
		apply(ply, f.prev, f.cur, 1)
		f.prev = nil
	end

	if not f.cur then
		Faces[ply] = nil
		return
	end

	apply(ply, nil, f.cur, 1)
end)

