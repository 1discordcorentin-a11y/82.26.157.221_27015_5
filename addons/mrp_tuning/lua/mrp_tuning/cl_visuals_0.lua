-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_visuals.lua




















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
T.LookTune = T.LookTune or {}



 
 
 

 
 
 
 
 
 
 
 
function T.ExhaustPlacements(lookKey, class)
	local def = T.ExhaustLooks[lookKey]
	if not def or def.showcase then return {} end

	local measured = class and T.ExhaustAnchors and T.ExhaustAnchors[class]
	if not (measured and istable(measured.tips) and #measured.tips > 0) then return {} end

	local tune = T.LookTune[lookKey] or {}
	local ang = def.angle or angle_zero
	local extra = tune.offset or vector_origin

	local out = {}

	for _, e in ipairs(measured.tips) do
		 
		 
		local scale = (e.scale or 1) * (tune.scale or 1)

		 
		 
		local tip = Vector(def.tip) * scale
		tip:Rotate(ang)

		out[#out + 1] = { model = def.model, pos = e.pos - tip + extra, ang = ang, scale = scale }
	end

	return out
end

 
 
 

local tracked = {}    












T.VisualModels = T.VisualModels or {}    

 
 
for m in pairs(T.VisualModels) do
	if IsValid(m) then m:Remove() end
end

T.VisualModels = {}

local function clear(ent)
	local t = tracked[ent]
	if not t then return end

	for _, m in ipairs(t.models) do
		T.VisualModels[m] = nil
		if IsValid(m) then m:Remove() end
	end

	tracked[ent] = nil
end

local function build(ent, look)
	clear(ent)

	local models = {}

	for _, p in ipairs(T.ExhaustPlacements(look, ent:GetClass())) do
		local m = ClientsideModel(p.model, RENDERGROUP_OPAQUE)

		if IsValid(m) then
			m:SetModelScale(p.scale)
			m:SetParent(ent)
			m:SetLocalPos(p.pos)
			m:SetLocalAngles(p.ang)
			models[#models + 1] = m
			T.VisualModels[m] = ent
		end
	end

	tracked[ent] = { look = look, models = models }
end

 
 
local function intact(t)
	for _, m in ipairs(t.models) do
		if not IsValid(m) then return false end
	end

	return true
end









local function scan()
	for ent in pairs(tracked) do
		if not IsValid(ent) or ent:IsDormant() then clear(ent) end
	end

	 
	for m, ent in pairs(T.VisualModels) do
		local t = IsValid(ent) and tracked[ent]

		if not IsValid(m) or not t or not table.HasValue(t.models, m) then
			T.VisualModels[m] = nil
			if IsValid(m) then m:Remove() end
		end
	end

	for _, ent in MRP.EachWith("IsGlideVehicle") do
		if not ent:IsDormant() then
			local look = ent:GetNW2String(T.NW_EXHAUST, "")
			local current = tracked[ent]

			if look == "" or not T.ExhaustLooks[look] then
				if current then clear(ent) end
			elseif not current or current.look ~= look or not intact(current) then
				build(ent, look)
			end
		end
	end
end

timer.Create("MRP_Tuning.Visuals", 0.5, 0, scan)

hook.Add("EntityRemoved", "mrp_tuning.Visuals", function(ent)
	if tracked[ent] then clear(ent) end
end)

 
function T.RebuildVisuals()
	for ent in pairs(tracked) do clear(ent) end
	scan()
end

 
 
 



















local NW_BASE = T.NW_BASEWHEEL or "mrp_tuning.basewheel"
local NW_RIM = T.NW_RIM or "mrp_tuning.rim"
local RIM_BONE_NAMES = { "Wheel_FL", "Wheel_FR", "Wheel_RL", "Wheel_RR" }

 
T.RimDrawable = T.RimDrawable or {}
local DRAWABLE = T.RimDrawable

 
 
local function drawable(model, budget)
	if model == "" then return false end

	local known = DRAWABLE[model]
	if known ~= nil then return known end
	if budget.left <= 0 then return nil end

	budget.left = budget.left - 1

	local ok = util.IsValidModel(model)

	if ok then
		local good, meshes = pcall(util.GetModelMeshes, model)
		ok = good and istable(meshes) and #meshes > 0
	end

	DRAWABLE[model] = ok == true

	return DRAWABLE[model]
end

local function noDraw() end

 
 
 
local SAVED = { "GetModelScale2", "GetModelAngle", "GetModelOffset", "RenderOverride" }

local function save(w)
	if w.mrpRimOrig then return end

	local tbl = w:GetTable()
	local orig = {}

	for _, k in ipairs(SAVED) do orig[k] = tbl[k] or false end

	w.mrpRimOrig = orig
end

 
 
local function fallback(w, car, info)
	local model, hidden = string.match(info, "^(.*)|([01])$")
	if not model then return end

	save(w)

	if hidden == "1" then
		 
		 
		w.RenderOverride = noDraw

		local s = car:GetNW2Float(T.NW_WHEEL or "mrp_tuning.wheel", 1)

		for _, name in ipairs(RIM_BONE_NAMES) do
			local bone = car:LookupBone(name)
			if bone then car:ManipulateBoneScale(bone, Vector(1, s, s)) end
		end
	else
		if not util.IsValidModel(model) then return end

		if w:GetModel() ~= model then w:SetModel(model) end

		 
		 
		local mins, maxs = w:GetModelBounds()
		local box = maxs - mins
		local ms = w:GetNW2Vector(NW_BASE .. ".s", Vector(0.3, 1, 1))
		local d = (w.GetRadius and w:GetRadius() or 15) * 2

		if box.x > 0 and box.y > 0 and box.z > 0 then
			local sc = Vector(ms.x * d / box.x, ms.y * d / box.y, ms.z * d / box.z)
			local ang = w:GetNW2Angle(NW_BASE .. ".a", angle_zero)
			local off = w:GetNW2Vector(NW_BASE .. ".o", vector_origin)

			 
			 
			w.GetModelScale2 = function() return sc end
			w.GetModelAngle = function() return ang end
			w.GetModelOffset = function() return off end
			w.modelCD = 0
		end
	end

	w.mrpRimFallback = true
end

 
 
local function restore(w, car)
	local orig = w.mrpRimOrig or {}

	for _, k in ipairs(SAVED) do
		local v = orig[k]
		w[k] = (v ~= false) and v or nil
	end

	w.mrpRimOrig = nil
	w.modelCD = 0
	w.mrpRimFallback = nil

	local rim = IsValid(car) and car:GetNW2String(NW_RIM, "") or ""
	if rim ~= "" and w:GetModel() ~= rim then w:SetModel(rim) end
end

local function rimScan()
	local budget = { left = 1 }

	local each = MRP.EachOfClass or function(c) return ipairs(ents.FindByClass(c)) end

	for _, w in each("glide_wheel") do
		if IsValid(w) then
			local car = w:GetParent()
			local info = w:GetNW2String(NW_BASE, "")
			local rim = IsValid(car) and car:GetNW2String(NW_RIM, "") or ""

			if rim ~= "" and info ~= "" then
				local ok = drawable(rim, budget)

				if ok == false then
					fallback(w, car, info)
				elseif ok == true and w.mrpRimFallback then
					restore(w, car)
				end
			elseif w.mrpRimFallback then
				restore(w, car)
			end
		end
	end
end

timer.Create("MRP_Tuning.Rims", 1, 0, function()
	local ok, err = pcall(rimScan)
	if not ok then ErrorNoHalt("[mrp_tuning] jantes : " .. tostring(err) .. "\n") end
end)

concommand.Add("mrp_tuning_rims", function()
	for _, w in ipairs(ents.FindByClass("glide_wheel")) do
		local car = w:GetParent()
		local rim = IsValid(car) and car:GetNW2String(NW_RIM, "") or ""

		if rim ~= "" then
			print(("[mrp_tuning] %s roue %d : jante %s, dessinable %s, repli %s, origine « %s »"):format(
				tostring(car), w:EntIndex(), rim, tostring(DRAWABLE[rim]),
				tostring(w.mrpRimFallback == true), w:GetNW2String(NW_BASE, "")))
		end
	end
end)

 
 
 












concommand.Add("mrp_tuning_look_tune", function(_, _, args)
	local look = args[1]

	if not look or not T.ExhaustLooks[look] then
		print("usage : mrp_tuning_look_tune carbon <x> <y> <z> [échelle]")

		return
	end

	local offset = Vector(tonumber(args[2]) or 0, tonumber(args[3]) or 0, tonumber(args[4]) or 0)
	local scale = tonumber(args[5]) or 1

	T.LookTune[look] = { offset = offset, scale = scale }
	T.RebuildVisuals()

	print(("[mrp_tuning] %s : décalage %s, échelle %.2f"):format(look, tostring(offset), scale))
	print("  à reporter dans T.ExhaustAnchors : pos et scale de chaque sortie")
end)

