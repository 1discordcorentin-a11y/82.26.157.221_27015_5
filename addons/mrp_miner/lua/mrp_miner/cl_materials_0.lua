-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_materials.lua












local M = MRP_Miner

 
 
function M.OreTexture(id)
	if file.Exists("materials/models/industrial_mining/v3/ore_" .. id .. ".vtf", "GAME") then
		return "models/industrial_mining/v3/ore_" .. id
	end
end

function M.ApplyOreLook()
	for _, o in ipairs(M.Ores) do
		local look = M.OreLook[o.id]
		local mat = Material("models/industrial_mining/ore_" .. o.id)

		 
		 
		local base = M.OreTexture(o.id)
		local ready = base ~= nil

		if ready and look and mat and not mat:IsError() then
			mat:SetTexture("$basetexture", base)
			mat:SetTexture("$bumpmap", base .. "_normal")
			mat:SetFloat("$phongboost", look.boost)
			mat:SetFloat("$phongexponent", look.exp)
			mat:SetVector("$envmaptint", look.env)
			mat:SetVector("$phongfresnelranges", Vector(0.6, 0.85, 1))
			mat:Recompute()
		end
	end

	 
	if file.Exists("materials/models/industrial_mining/v3/ore_stone.vtf", "GAME") then
		local stone = Material("models/industrial_mining/v2/stone")
		if stone and not stone:IsError() then
			stone:SetTexture("$basetexture", "models/industrial_mining/v3/ore_stone")
			stone:SetTexture("$bumpmap", "models/industrial_mining/v3/ore_stone_normal")
			stone:Recompute()
		end
	end
end








local function filonMaterial(o)
	local base = M.OreTexture(o.id)
	if not base then return nil end
	local look = M.OreLook[o.id] or {}
	local env = look.env or Vector(0.6, 0.6, 0.6)
	local k = M.FilonScale or 0.24
	local tr = ("center .5 .5 scale %.3f %.3f rotate 0 translate 0 0"):format(k, k)
	return CreateMaterial("mrp_miner_filon_" .. o.id .. "_b", "VertexLitGeneric", {
		["$basetexture"] = base,
		["$bumpmap"] = base .. "_normal",
		["$basetexturetransform"] = tr,
		["$bumptransform"] = tr,
		["$model"] = "1",
		["$phong"] = "1",
		["$phongboost"] = tostring(look.boost or 4),
		["$phongexponent"] = tostring(look.exp or 18),
		["$phongfresnelranges"] = "[0.6 0.85 1]",
		["$phongalbedotint"] = "1",
		["$envmap"] = "env_cubemap",
		["$normalmapalphaenvmapmask"] = "1",
		["$envmaptint"] = ("[%.2f %.2f %.2f]"):format(math.min(env.x, 1) * 0.4, math.min(env.y, 1) * 0.4, math.min(env.z, 1) * 0.4),
	})
end

 
function M.FilonMaterial(index)
	local o = M.Ores[index]
	if not o then return nil end
	M.FilonMats = M.FilonMats or {}
	if M.FilonMats[o.id] == nil then M.FilonMats[o.id] = filonMaterial(o) or false end
	return M.FilonMats[o.id] and ("!mrp_miner_filon_" .. o.id .. "_b") or nil
end

M.ApplyOreLook()
hook.Add("InitPostEntity", "MRP_Miner.OreLook", function() M.ApplyOreLook() end)








local MACH = {
	mach_paint      = { boost = 1.2, exp = 24 },
	mach_steel      = { boost = 2.5, exp = 40 },
	mach_chrome     = { boost = 6,   exp = 80 },
	mach_red        = { boost = 2,   exp = 32 },
	mach_rubber     = { boost = 0.2, exp = 8 },
	mach_refractory = { boost = 0,   exp = 8 },
	mach_safety     = { boost = 0.8, exp = 24 },
}

function M.ApplyMachineLook()
	if not file.Exists("materials/models/industrial_mining/v4/mach_paint.vtf", "GAME") then return end
	for name, look in pairs(MACH) do
		local mat = Material("models/industrial_mining/" .. name)
		if mat and not mat:IsError() then
			mat:SetTexture("$basetexture", "models/industrial_mining/v4/" .. name)
			mat:SetFloat("$phongboost", look.boost)
			mat:SetFloat("$phongexponent", look.exp)
			mat:Recompute()
		end
	end
end

M.ApplyMachineLook()
hook.Add("InitPostEntity", "MRP_Miner.MachineLook", function() M.ApplyMachineLook() end)












local V3 = "materials/models/industrial_mining/v3/"
M.PureReady = file.Exists(V3 .. "pure_iron.vtf", "GAME")

for _, o in ipairs(M.Ores) do
	local look = M.OreLook[o.id]
	local env = look and look.env or Vector(0.6, 0.6, 0.6)

	CreateMaterial("mrp_miner_pure_" .. o.id, "VertexLitGeneric", {
		["$basetexture"] = "models/industrial_mining/v3/pure_" .. o.id,
		["$bumpmap"] = "models/industrial_mining/v3/pure_" .. o.id .. "_normal",
		["$model"] = "1",
		["$phong"] = "1",
		["$phongboost"] = tostring(look and look.boost or 4),
		["$phongexponent"] = "30",
		["$phongfresnelranges"] = "[0.6 0.85 1]",
		["$phongalbedotint"] = "1",
		["$envmap"] = "env_cubemap",
		["$normalmapalphaenvmapmask"] = "1",
		["$envmaptint"] = ("[%.2f %.2f %.2f]"):format(math.min(env.x, 1) * 0.5, math.min(env.y, 1) * 0.5, math.min(env.z, 1) * 0.5),
	})
end

 
function M.PureMaterial(index)
	if index == M.COAL_SLOT then return "models/industrial_mining/v5/coal" end    
	local o = M.Ores[index]
	return M.PureReady and o and ("!mrp_miner_pure_" .. o.id) or nil
end

function M.ApplyIngotLook()
	if not file.Exists(V3 .. "cast_iron.vtf", "GAME") then return end
	for _, o in ipairs(M.Ores) do
		local mat = Material("models/industrial_mining/v2/ingot_" .. o.id)
		if mat and not mat:IsError() then
			mat:SetTexture("$basetexture", "models/industrial_mining/v3/cast_" .. o.id)
			mat:SetTexture("$bumpmap", "models/industrial_mining/v3/cast_" .. o.id .. "_normal")
			mat:Recompute()
		end
	end
end

M.ApplyIngotLook()
hook.Add("InitPostEntity", "MRP_Miner.IngotLook", function() M.ApplyIngotLook() end)

 
 
 
M.LavaMaterial = CreateMaterial("mrp_miner_lava2", "UnlitGeneric", {
	["$basetexture"] = "models/industrial_mining/v3/lava",
	["$model"] = "1",
	["$nocull"] = "1",
	["$vertexcolor"] = "1",
	["Proxies"] = {
		["TextureScroll"] = { ["texturescrollvar"] = "$basetexturetransform", ["texturescrollrate"] = "0.012", ["texturescrollangle"] = "35" },
	},
})

M.LavaGlowMaterial = CreateMaterial("mrp_miner_lava2_glow", "UnlitGeneric", {
	["$basetexture"] = "models/industrial_mining/v3/lava_glow",
	["$model"] = "1",
	["$nocull"] = "1",
	["$additive"] = "1",
	["$vertexcolor"] = "1",
	["Proxies"] = {
		["TextureScroll"] = { ["texturescrollvar"] = "$basetexturetransform", ["texturescrollrate"] = "0.03", ["texturescrollangle"] = "215" },
	},
})

 
 
 
if file.Exists("materials/models/industrial_mining/v5/belt.vtf", "GAME") then
	CreateMaterial("mrp_miner_belt_rev5", "VertexLitGeneric", {
		["$basetexture"] = "models/industrial_mining/v5/belt",
		["$bumpmap"] = "models/industrial_mining/v5/belt_n",
		["$model"] = "1",
		["$phong"] = "1",
		["$phongboost"] = "0.25",
		["$phongexponent"] = "8",
		["$phongfresnelranges"] = "[0.2 0.5 1]",
		["Proxies"] = {
			["TextureScroll"] = { ["texturescrollvar"] = "$basetexturetransform", ["texturescrollrate"] = "1.2", ["texturescrollangle"] = "0" },
		},
	})
end
CreateMaterial("mrp_miner_belt_rev", "VertexLitGeneric", {
	["$basetexture"] = "models/industrial_mining/v2/belt",
	["$model"] = "1",
	["Proxies"] = {
		["TextureScroll"] = { ["texturescrollvar"] = "$basetexturetransform", ["texturescrollrate"] = "0.8", ["texturescrollangle"] = "0" },
	},
})

 
M.CrackMaterial = Material("models/industrial_mining/v2/cracks")

