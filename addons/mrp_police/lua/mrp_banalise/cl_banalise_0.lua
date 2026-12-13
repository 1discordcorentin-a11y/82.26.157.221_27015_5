-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_banalise/cl_banalise.lua













local B = MRP_Banalise

local RED = Glide and Glide.DEFAULT_SIREN_COLOR_A or Color(255, 0, 0)
local BLUE = Glide and Glide.DEFAULT_SIREN_COLOR_B or Color(0, 0, 255)

local FWD, BACK = Vector(1, 0, 0), Vector(-1, 0, 0)

local STYLE = {
	f = { dir = FWD, size = 34, radius = 90, phase = 0 },
	w = { dir = FWD, size = 26, radius = 0, phase = 0.5 },
	r = { dir = BACK, size = 32, radius = 90, phase = 0 },
}

 
local function sides(ent, types)
	local acc = {}

	for _, v in ipairs(ent.LightSprites or {}) do
		if types[v.type] and isvector(v.offset) and math.abs(v.offset.y) > 2 then
			local k = v.offset.y > 0 and 1 or -1
			local a = acc[k] or { sum = Vector(), n = 0 }
			a.sum = a.sum + v.offset
			a.n = a.n + 1
			acc[k] = a
		end
	end

	if not (acc[1] and acc[-1]) then return nil end

	return { [1] = acc[1].sum / acc[1].n, [-1] = acc[-1].sum / acc[-1].n }
end

local HEAD = { headlight = true }
local TAIL = { taillight = true, brake = true }

 
 
 
local function refine(ent, list)
	local head, tail = sides(ent, HEAD), sides(ent, TAIL)
	local out = {}

	for _, l in ipairs(list) do
		local k = l.pos.y > 0 and 1 or -1
		local pos = l.pos

		if l.kind == "f" and head then
			local h = head[k]
			pos = Vector(h.x + 1, h.y * 0.5, h.z - 3)

		elseif l.kind == "r" and tail then
			local t = tail[k]
			pos = Vector(t.x - 0.5, t.y * 0.75, t.z)
		end

		out[#out + 1] = { kind = l.kind, pos = pos }
	end

	return out
end

local function build(ent, list)
	local lights = {}

	for _, l in ipairs(refine(ent, list)) do
		local st = STYLE[l.kind]
		local left = l.pos.y > 0
		local t0 = (st.phase + (left and 0 or 0.5)) % 1

		for _, dt in ipairs({ 0, 0.15 }) do
			lights[#lights + 1] = {
				offset = l.pos,
				dir = st.dir,
				time = t0 + dt,
				duration = 0.1,
				size = st.size,
				lightRadius = st.radius,
				color = left and RED or BLUE,
			}
		end
	end

	return lights
end

local function apply(ent)
	if not IsValid(ent) or not ent.IsGlideVehicle then return end

	local str = ent:GetNW2String(B.NW, "")

	if str == "" then
		if ent.mrpBanalise then
			ent.mrpBanalise = nil
			ent.CanSwitchSiren = false
			ent.SirenLights = {}
			ent.mrpSirenType = nil
		end

		return
	end

	if ent.mrpBanalise == str then return end

	ent.mrpBanalise = str
	ent.CanSwitchSiren = true
	ent.SirenLights = build(ent, B.Decode(str))
	ent.mrpSirenType = "police"
	ent.lastSirenState = nil
end

B.Apply = apply

hook.Add("EntityNetworkedVarChanged", "mrp_banalise", function(ent, name)
	if name ~= B.NW then return end

	 
	timer.Simple(0, function() apply(ent) end)
end)

hook.Add("NetworkEntityCreated", "mrp_banalise", function(ent)
	timer.Simple(0, function()
		if IsValid(ent) and ent:GetNW2String(B.NW, "") ~= "" then apply(ent) end
	end)
end)

