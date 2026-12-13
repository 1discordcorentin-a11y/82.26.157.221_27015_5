-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_paintfx.lua














































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.NW_PAINT = "mrp_tuning.paintjob"
T.NW_PAINT_PREVIEW = "mrp_tuning.paintpreview"

local QUALITY = CreateClientConVar("mrp_tuning_paint_quality", "1", true, false,
	"Qualité de la carrosserie : 0 économie, 1 normale, 2 élevée", 0, 2)

local function quality() return math.Clamp(QUALITY:GetInt(), 0, 2) end

 
 
local PATTERN_DIST = { 1500, 3000, 5000 }
local GLASS_DIST = { 2500, 4000, 6000 }
local NEON_DIST = { 1500, 2500, 4000 }

local function patternDist() return PATTERN_DIST[quality() + 1] end
local function glassDist() return GLASS_DIST[quality() + 1] end
local function neonDist() return NEON_DIST[quality() + 1] end

local OFFSET = 0.04             
local GLASS_OFFSET = 0.05       
local BUILD_BUDGET = 0.004      
local CHUNK = 21845             

 
local SCRATCH = Matrix()

 
 
 

local jobCache = {}    
local jobCacheSize = 0

 
function T.ParsePaintJob(word)
	if not word or word == "" then return nil end

	local cached = jobCache[word]
	if cached ~= nil then return cached or nil end

	 
	jobCacheSize = (jobCacheSize or 0) + 1
	if jobCacheSize > 3000 then jobCache, jobCacheSize = {}, 1 end

	local job, any = {}, false

	for part in string.gmatch(word, "[^|]+") do
		local layer, code = string.match(part, "^(%a+):([%w_]+)$")
		local spec, canon

		if layer then spec, canon = T.ParsePaint(layer, code) end

		if spec then
			spec.code = canon
			job[layer] = spec
			any = true
		end
	end

	jobCache[word] = any and job or false

	return any and job or nil
end

 
function T.JobFromCodes(codes)
	local parts = {}

	for _, layer in ipairs(T.PaintLayers) do
		local code = codes and codes[layer.id]
		if code then parts[#parts + 1] = layer.id .. ":" .. code end
	end

	return T.ParsePaintJob(table.concat(parts, "|"))
end

 
 
 





T.PaintZonePatterns = {
	primary = { "^moonlight/skin$", "/skin$", "/base_body$", "/body_paint$", "_main_body1$", "towtruck_paint1$",
		 
		 
		 
		"^veronss/nodamage_lod0$", "^lamsestoelemento10/nodamage_lod0$", "/1982_ford_e_150_commercial_van/body_primary$" },
	 
	secondary = { "/base_body_secondary$", "/body_paint2$" },
	glass = { "/glass$", "glassstandart$", "/windows$", "glasswindows2$", "_glass%d*$", "glass_500ox$", "/vh_glass$" },
	 
	 
	 
	seats = { "/siege_[^/]+$" },
}


























T.PaintBaseRemap = {
	["veronss/nodamage_lod0"] = "modernlyrp/tuning/remap/veronss_body_02",
	 
	 
	["moonlight/carbon"] = "modernlyrp/tuning/remap/blanc_01",
	["veronss/carbon"] = "modernlyrp/tuning/remap/blanc_01",
	["lamsestoelemento10/nodamage_lod0"] = "modernlyrp/tuning/remap/sesto_body",
	["models/glide/exid/1987_jeep_wrangler/whl"] = "modernlyrp/tuning/remap/jeep_whl_01",
	 
	 
	 
	["models/glide/dirt_s/rmi/rmi_wheel"] = "modernlyrp/tuning/remap/roue_zenden_rmi_01",  
	["models/glide/dirt_s/dbu/dbu_wheel"] = "modernlyrp/tuning/remap/roue_burton_dbu_01",  
	["models/glide/dirt_s/rco/rco_wheel"] = "modernlyrp/tuning/remap/roue_duke_rco_01",  
	["models/glide/dirt_s/rsp/rsp_wheel"] = "modernlyrp/tuning/remap/roue_larock_rsp_01",  
	["models/glide/dirt_s/dco/dco_wheel"] = "modernlyrp/tuning/remap/roue_robson_dco_01",  
	["models/glide/exid/1986_gmc_sierra/wheel256"] = "modernlyrp/tuning/remap/roue_gmc_wheel256_01",  
	["lamreuvelto23/lamborghini_revuelto_2024_wheel1b_diffuseaoso"] = "modernlyrp/tuning/remap/roue_revuelto_wheel_01",  
}











T.PaintZoneByModel = {
	["models/bugatti/veronss.mdl"] = { primary = "/carbon$", secondary = "^veronss/nodamage_lod0$" },
}

 
T.PaintBaseRemapMasked = {
	["models/glide/exid/1987_jeep_wrangler/whl"] = true,
	["models/glide/dirt_s/rmi/rmi_wheel"] = true,
	["models/glide/dirt_s/dbu/dbu_wheel"] = true,
	["models/glide/dirt_s/rco/rco_wheel"] = true,
	["models/glide/dirt_s/rsp/rsp_wheel"] = true,
	["models/glide/dirt_s/dco/dco_wheel"] = true,
	["models/glide/exid/1986_gmc_sierra/wheel256"] = true,
	["lamreuvelto23/lamborghini_revuelto_2024_wheel1b_diffuseaoso"] = true,
}

T.PaintZoneInfo = T.PaintZoneInfo or {}    

 
local function baseName(path)
	return string.match(path, "([^/]+)$") or path
end

 
local function isLampName(name)
	local b = baseName(name)

	return string.find(b, "light", 1, true) ~= nil or string.find(b, "lamp", 1, true) ~= nil
end

local function zonesOf(ent)
	local model = ent:GetModel()
	if not model then return nil end

	local known = T.PaintZoneInfo[model]
	if known and known.glassNames and known.seats then return known end

	local info = { glass = {}, glassNames = {}, seats = {} }
	local mats = ent:GetMaterials() or {}

	for i, name in ipairs(mats) do
		local low, index = string.lower(name), i - 1

		for zone, patterns in pairs(T.PaintZonePatterns) do
			for _, p in ipairs(patterns) do
				if string.find(low, p) then
					if zone == "glass" then
						 
						 
						if not isLampName(low) then
							info.glass[#info.glass + 1] = { index = index, name = low }
							info.glassNames[low] = true
						end
					elseif zone == "seats" then
						 
						if index <= 31 then info.seats[#info.seats + 1] = { index = index, name = low } end
					elseif not info[zone] and index <= 31 then
						info[zone] = { index = index, name = low }
					end

					break
				end
			end
		end
	end

	 
	local over = T.PaintZoneByModel[string.lower(model)]

	for zone, pattern in pairs(over or {}) do
		info[zone] = nil

		for i, name in ipairs(mats) do
			local low = string.lower(name)

			if i - 1 <= 31 and string.find(low, pattern) then
				info[zone] = { index = i - 1, name = low }
				break
			end
		end
	end

	 
	 
	for i, name in ipairs(mats) do
		local low = string.lower(name)

		if not info.spare and i - 1 <= 31 and T.PaintBaseRemapMasked[low] then info.spare = { index = i - 1, name = low } end
	end

	 
	if #mats > 0 then T.PaintZoneInfo[model] = info end

	return info
end

 
function T.ModelHasZone(ent, zone)
	local z = IsValid(ent) and zonesOf(ent)
	if not z then return false end

	if zone == "glass" then return #z.glass > 0 end
	if zone == "seats" then return #z.seats > 0 end

	return z[zone] ~= nil
end

 
 
 







T.PaintFxTextures = T.PaintFxTextures or {}    










local RT_VERSION = "3"    

local function texture(key, size, paint)
	local entry = T.PaintFxTextures[key]

	if not entry then
		entry = {
			rt = GetRenderTargetEx("mrp_tuning_tex" .. RT_VERSION .. "_" .. string.gsub(key, "[^%w]", "_"), size, size,
				RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 256, 0, IMAGE_FORMAT_BGRA8888),
			size = size,
		}

		T.PaintFxTextures[key] = entry
	end

	if not entry.paint then entry.paint = paint end

	return entry
end

 
 
hook.Add("OnScreenSizeChanged", "mrp_tuning.PaintFxTex", function()
	for _, entry in pairs(T.PaintFxTextures) do
		if not entry.keep then entry.painted = nil end
	end
end)

hook.Add("PreRender", "mrp_tuning.PaintFxTex", function()
	local now = RealTime()
	local budget = 2    

	for _, entry in pairs(T.PaintFxTextures) do
		if budget <= 0 then break end

		if entry.paint and not entry.painted then
			render.PushRenderTarget(entry.rt)
			render.OverrideAlphaWriteEnable(true, true)
			render.Clear(0, 0, 0, 0, true, true)
			cam.Start2D()
				local ok, err = pcall(entry.paint, entry.size, entry.size)
				if not ok then ErrorNoHalt("[mrp_tuning] texture : " .. tostring(err) .. "\n") end
			cam.End2D()
			render.OverrideAlphaWriteEnable(false)
			render.PopRenderTarget()

			entry.painted = now
			entry.ready = true
			budget = budget - 1
		end
	end
end)

 
local function hash(x, y, seed)
	local n = math.sin(x * 127.1 + y * 311.7 + seed * 74.7) * 43758.5453

	return n - math.floor(n)
end

local function smoothNoise(x, y, seed)
	local ix, iy = math.floor(x), math.floor(y)
	local fx, fy = x - ix, y - iy
	local function s(t) return t * t * (3 - 2 * t) end

	local a, b = hash(ix, iy, seed), hash(ix + 1, iy, seed)
	local c, d = hash(ix, iy + 1, seed), hash(ix + 1, iy + 1, seed)

	return Lerp(s(fy), Lerp(s(fx), a, b), Lerp(s(fx), c, d))
end

 
local function brushedTexture()
	return texture("brushed", 256, function(w, h)
		for y = 0, h - 1, 2 do
			local v = 175 + (hash(0, y, 3) - 0.5) * 70 + (smoothNoise(0, y / 24, 5) - 0.5) * 40
			surface.SetDrawColor(v, v, v, 255)
			surface.DrawRect(0, y, w, 2)
		end
	end)
end

 
 
 

local textureExists = {}

 
 
local missingWarned = {}

local function hasTexture(path)
	if not path then return false end

	local known = textureExists[path]
	if known == nil then
		known = file.Exists("materials/" .. path .. ".vtf", "GAME")
		textureExists[path] = known
	end

	return known
end

local textureEmpty = {}

 
 
 
 
 
 
local function emptyTexture(path)
	local known = textureEmpty[path]
	if known ~= nil then return known end

	known = false

	local f = file.Open("materials/" .. path .. ".vtf", "rb", "GAME")

	if f then
		if f:Read(3) == "VTF" then
			f:Seek(16)
			local w, h = f:ReadUShort(), f:ReadUShort()
			known = (w or 0) > 0 and (w or 0) <= 8 and (h or 0) <= 8
		end

		f:Close()
	end

	textureEmpty[path] = known

	return known
end

 
 
local patternPaths = {}    

local function patternPath(def, texface)
	local byFace = patternPaths[def.id]
	if not byFace then byFace = {} patternPaths[def.id] = byFace end

	local path = byFace[texface]

	if path == nil then
		path = T.PatternTexture(def, texface) or false
		byFace[texface] = path
	end

	return path or nil
end

 
 
 
local TEXFACE = { top = "top", left = "side", right = "side", front = "front", back = "front" }

 
function T.PatternTextureReady(id)
	local def = T.PatternByID[id]
	if not def then return false end

	if def.livery then
		return hasTexture(T.PatternTexture(def, "top")) or hasTexture(T.PatternTexture(def, "side"))
			or hasTexture(T.PatternTexture(def, "front"))
	end

	return hasTexture(T.PatternTexture(def))
end

local previewMats = {}

 
 
 
 
 
 
 
function T.PatternPreviewMaterial(id)
	local def = T.PatternByID[id]
	local key = def and def.id or "?"

	local mat = previewMats[key]
	if mat then return mat end

	 
	 
	local path = def and T.PatternTexture(def, "side")

	if def and def.livery and not (hasTexture(path) and not emptyTexture(path)) then
		for _, face in ipairs({ "top", "front" }) do
			local other = T.PatternTexture(def, face)

			if hasTexture(other) and not emptyTexture(other) then path = other break end
		end
	end

	local ok = hasTexture(path)

	mat = CreateMaterial("mrp_tuning_patprev_" .. key, "UnlitGeneric", {
		["$basetexture"] = ok and path or "models/debug/debugwhite",
		["$color"] = ok and "[1 1 1]" or "[0.42 0.42 0.45]",
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$translucent"] = 1,
		["$nocull"] = 1,
	})

	previewMats[key] = mat

	return mat
end

 
 
 

T.PaintFxMats = T.PaintFxMats or {}    
















local FX_VERSION = "4"

local function makeMaterial(key, build)
	key = FX_VERSION .. "|" .. key

	local mat = T.PaintFxMats[key]
	if mat ~= nil then return mat end

	local ok, params = pcall(build)
	if not ok or not params then
		ErrorNoHalt("[mrp_tuning] matière " .. key .. " : " .. tostring(params) .. "\n")
		T.PaintFxMats[key] = false

		return false
	end

	mat = CreateMaterial("mrp_tuning_m_" .. util.CRC(key), "VertexLitGeneric", params)
	T.PaintFxMats[key] = mat

	return mat
end

local function vec(c, k)
	k = k or 1

	return ("[%.3f %.3f %.3f]"):format(c[1] / 255 * k, c[2] / 255 * k, c[3] / 255 * k)
end

local function mix(c1, c2, t)
	return { Lerp(t, c1[1], c2[1]), Lerp(t, c1[2], c2[2]), Lerp(t, c1[3], c2[3]) }
end

local FLAT_NORMAL = "models/flat_normal"
local FLAKE_NORMAL = "phoenix_storms/mat/mat_phx_metallic_normal"












local CARBON_TEX, CARBON_NORMAL = "modernlyrp/tuning/finish/carbon", "modernlyrp/tuning/finish/carbon_n"
local BRUSHED_TEX, BRUSHED_NORMAL = "modernlyrp/tuning/finish/brushed", "modernlyrp/tuning/finish/brushed_n"

 
 
local function lift(c, floor)
	local m = math.max(c[1], c[2], c[3])
	if m <= 0 or m >= floor then return c end

	local k = floor / m

	return { c[1] * k, c[2] * k, c[3] * k }
end







local function familyParams(spec, pearl, baseName)
	local fam = T.PaintFamilyByID[spec.family]
	local c = T.HexRGB(spec.a)
	local base = Material(baseName)
	local remap = T.PaintBaseRemap[baseName]

	






	if remap and not hasTexture(remap) then
		if not missingWarned[remap] then
			missingWarned[remap] = true
			MsgC(MRP.Color and MRP.Color.Warning or color_white, "[mrp_tuning] ", color_white,
				"texture absente : materials/" .. remap .. ".vtf (contenu à mettre à jour)\n")
		end

		remap = not T.PaintBaseRemapMasked[baseName] and "models/debug/debugwhite" or nil
	end

	local p = {
		["$basetexture"] = remap or base:GetString("$basetexture") or "models/debug/debugwhite",
		["$color2"] = vec(c),
		["$nodecal"] = 1,
	}

	 
	local masked = remap ~= nil and T.PaintBaseRemapMasked[baseName] == true

	




	local bump = base:GetString("$bumpmap")
	p["$bumpmap"] = (bump and bump ~= "") and bump or FLAT_NORMAL

	local key = fam.key
	local pc = pearl and T.HexRGB(pearl)

	if key == "classic" then
		p["$envmap"] = "env_cubemap"
		p["$envmaptint"] = vec(pc and mix({ 77, 77, 79 }, pc, 0.4) or { 77, 77, 79 })
		p["$envmapfresnel"] = 1
		p["$phong"] = 1
		p["$phongexponent"] = 14
		p["$phongboost"] = 3
		p["$phongfresnelranges"] = "[0.2 0.5 1]"
		p["$phongtint"] = vec(pc and mix({ 255, 255, 255 }, pc, 0.5) or { 255, 255, 255 })
		p["$rimlight"] = 1
		p["$rimlightexponent"] = 2
		p["$rimlightboost"] = pc and 1 or 0.6
	elseif key == "metallic" then
		









		local metal = mix({ 120, 120, 124 }, c, 0.45)

		






		p["$bumpmap"] = FLAT_NORMAL
		p["$envmap"] = "env_cubemap"
		p["$envmaptint"] = vec(pc and mix(metal, pc, 0.4) or metal, 0.7)
		p["$envmapfresnel"] = 0.55
		p["$phong"] = 1
		p["$phongexponent"] = 30
		p["$phongboost"] = 5
		p["$phongfresnelranges"] = "[0.35 0.65 1]"
		p["$phongtint"] = vec(pc and mix({ 255, 255, 255 }, pc, 0.5) or mix({ 255, 255, 255 }, c, 0.35))
		p["$rimlight"] = 1
		p["$rimlightexponent"] = 4
		p["$rimlightboost"] = pc and 1 or 0.8
	elseif key == "matte" then
		p["$phong"] = 1
		p["$phongexponent"] = 2
		p["$phongboost"] = pc and 0.6 or 0.3
		p["$phongfresnelranges"] = "[0.2 0.3 0.5]"
		p["$phongtint"] = vec(pc and mix({ 255, 255, 255 }, pc, 0.5) or { 255, 255, 255 })
	elseif key == "satin" then
		p["$envmap"] = "env_cubemap"
		p["$envmaptint"] = vec(pc and mix({ 15, 15, 15 }, pc, 0.4) or { 15, 15, 15 })
		p["$envmapfresnel"] = 1
		p["$phong"] = 1
		p["$phongexponent"] = 6
		p["$phongboost"] = 1.2
		p["$phongfresnelranges"] = "[0.1 0.3 1]"
		p["$phongtint"] = vec(pc and mix({ 255, 255, 255 }, pc, 0.5) or { 255, 255, 255 })
	elseif key == "chrome" then
		




		





		p["$color2"] = vec(c, 0.16)
		p["$envmap"] = "env_cubemap"
		p["$envmaptint"] = vec(c, 1.25)
		p["$envmapcontrast"] = 0.35
		p["$envmapsaturation"] = 1
		p["$bumpmap"] = nil
	elseif key == "brushed" then
		








		if hasTexture(BRUSHED_TEX) then
			p["$basetexture"] = BRUSHED_TEX
			p["$basetexturetransform"] = "center 0 0 scale 9 9 rotate 0 translate 0 0"
			p["$bumpmap"] = hasTexture(BRUSHED_NORMAL) and BRUSHED_NORMAL or FLAT_NORMAL
		else
			 
			p["$basetexture"] = brushedTexture().rt:GetName()
			p["$basetexturetransform"] = "center 0 0 scale 6 6 rotate 0 translate 0 0"
			p["$bumpmap"] = FLAT_NORMAL
		end

		local metal = lift(c, 150)

		p["$color2"] = vec(metal, 0.95)
		p["$envmap"] = "env_cubemap"
		p["$envmaptint"] = vec(metal, 0.75)
		p["$envmapfresnel"] = 0.35
		p["$phong"] = 1
		p["$phongexponent"] = 16
		p["$phongboost"] = 3.5
		p["$phongfresnelranges"] = "[0.7 0.85 1]"
		p["$phongtint"] = vec(mix(metal, { 255, 255, 255 }, 0.35))
		p["$rimlight"] = 1
		p["$rimlightexponent"] = 3
		p["$rimlightboost"] = 0.8
	elseif key == "carbon" then
		







		local tint = c

		if hasTexture(CARBON_TEX) then
			p["$basetexture"] = CARBON_TEX
			p["$basetexturetransform"] = "center 0 0 scale 22 22 rotate 0 translate 0 0"
			p["$bumpmap"] = hasTexture(CARBON_NORMAL) and CARBON_NORMAL or FLAT_NORMAL
		elseif hasTexture("moonlight/carbon") then
			 
			 
			p["$basetexture"] = "moonlight/carbon"
			p["$basetexturetransform"] = "center 0 0 scale 40 40 rotate 0 translate 0 0"
			tint = mix(lift(c, 230), { 255, 255, 255 }, 0.25)
		end

		p["$color2"] = vec(tint, 1.15)
		p["$envmap"] = "env_cubemap"
		p["$envmaptint"] = vec(mix({ 70, 70, 72 }, tint, 0.3))
		p["$envmapfresnel"] = 1
		p["$phong"] = 1
		p["$phongexponent"] = 22
		p["$phongboost"] = 3.5
		p["$phongfresnelranges"] = "[0.3 0.6 1]"
		p["$phongtint"] = vec(mix({ 255, 255, 255 }, tint, 0.2))
	elseif key == "chameleon" then
		





		local cb = T.HexRGB(spec.b)

		p["$color2"] = vec(c, 0.45)
		p["$envmap"] = "env_cubemap"
		p["$envmaptint"] = vec(cb, 1.6)
		p["$envmapfresnel"] = 1
		p["$phong"] = 1
		p["$phongexponent"] = 4
		p["$phongboost"] = 3
		p["$phongfresnelranges"] = "[0 0.5 1]"
		p["$phongtint"] = vec(cb)
		p["$rimlight"] = 1
		p["$rimlightexponent"] = 2
		p["$rimlightboost"] = 1
	end

	 
	 
	if masked then
		p["$blendtintbytexture"] = 1
		if p["$envmap"] then p["$basealphaenvmapmask"] = 1 end
		if p["$phong"] then p["$basemapalphaphongmask"] = 1 end
	end

	return p
end

local function liveVec(s)
	local r, g, b = string.match(s or "", "^%[([%d%.%-]+) ([%d%.%-]+) ([%d%.%-]+)%]$")

	return Vector(tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1)
end










local liveState = {}    

 
 
 
local liveMats = {}       
local livePatMats = {}    

local function liveNS(live)
	return live == true and "s" or tostring(live)
end

local function applyLiveTints(mat, spec, pearl, baseName)
	local st = liveState[mat]

	if st and st.code == spec.code and st.pearl == pearl then return end

	local p = familyParams(spec, pearl, baseName)

	for _, k in ipairs({ "$color2", "$envmaptint", "$phongtint" }) do
		if p[k] then mat:SetVector(k, liveVec(p[k])) end
	end

	liveState[mat] = { code = spec.code, pearl = pearl }
end








local brightness = {}

local function textureBrightness(path)
	local known = brightness[path]
	if known then return known end

	local v = 1
	local f = file.Open("materials/" .. path .. ".vtf", "rb", "GAME")

	if f then
		if f:Read(3) == "VTF" then
			f:Seek(32)
			v = math.max(f:ReadFloat() or 1, f:ReadFloat() or 1, f:ReadFloat() or 1)
		end

		f:Close()
	end

	brightness[path] = v

	return v
end

local RIM_BRIGHT = 0.45    

 
 
local function paintMaterial(spec, pearl, baseName, live, rim)
	local prefix = rim and "rim" or "paint"

	local function build()
		local p = familyParams(spec, pearl, baseName)

		if rim then
			 
			 
			p["$nocull"] = 1

			 
			 
			 
			local key = T.PaintFamilyByID[spec.family].key
			local tex = p["$basetexture"]

			if key ~= "brushed" and key ~= "carbon" and isstring(tex) and not T.PaintBaseRemap[baseName]
				and textureBrightness(string.lower(tex)) < RIM_BRIGHT then
				p["$basetexture"] = "models/debug/debugwhite"
			end
		end

		return p
	end

	if not live then
		 
		 
		local byKind = spec.mrpMats

		if not byKind then
			byKind = {}
			spec.mrpMats = byKind
		end

		local byBase = byKind[prefix]
		if not byBase then byBase = {} byKind[prefix] = byBase end

		local byPearl = byBase[baseName]
		if not byPearl then byPearl = {} byBase[baseName] = byPearl end

		local mat = byPearl[pearl or "-"]
		if mat ~= nil then return mat end

		mat = makeMaterial(prefix .. "|" .. baseName .. "|" .. spec.code .. "|" .. (pearl or ""), build)
		byPearl[pearl or "-"] = mat

		return mat
	end

	local byPrefix = liveMats[prefix]
	if not byPrefix then byPrefix = {} liveMats[prefix] = byPrefix end

	local byNS = byPrefix[live]
	if not byNS then byNS = {} byPrefix[live] = byNS end

	local byBase = byNS[baseName]
	if not byBase then byBase = {} byNS[baseName] = byBase end

	local mat = byBase[spec.family]

	if mat == nil then
		mat = makeMaterial(prefix .. "live|" .. liveNS(live) .. "|" .. baseName .. "|" .. spec.family, build)
		byBase[spec.family] = mat
	end

	if mat then applyLiveTints(mat, spec, pearl, baseName) end

	return mat
end










local SEAT_SHINE = { c = { 1, 1 }, s = { 0.55, 0.6 }, t = { 0.15, 0.35 } }    

local function seatParams(spec, baseName)
	local base = Material(baseName)
	local c = T.HexRGB(spec.a) or { 255, 255, 255 }
	local tex = base:GetString("$basetexture")
	local bump = base:GetString("$bumpmap")

	local p = {
		["$basetexture"] = (tex and tex ~= "") and tex or "models/debug/debugwhite",
		["$bumpmap"] = (bump and bump ~= "") and bump or FLAT_NORMAL,
		["$color2"] = vec(c),
		["$nodecal"] = 1,
	}

	for _, k in ipairs({ "$alphatest", "$nocull", "$halflambert", "$translucent" }) do
		if base:GetInt(k) == 1 then p[k] = 1 end
	end

	local ref = base:GetFloat("$alphatestreference")
	if p["$alphatest"] and ref and ref > 0 then p["$alphatestreference"] = ref end

	local shine = SEAT_SHINE[spec.family] or SEAT_SHINE.c
	local exp = base:GetFloat("$phongexponent")
	local boost = base:GetFloat("$phongboost")

	p["$phong"] = 1
	p["$phongexponent"] = math.max(1, (exp and exp > 0 and exp or 20) * shine[2])
	p["$phongboost"] = (boost and boost > 0 and boost or 1) * shine[1]

	local fr = base:GetVector("$phongfresnelranges")
	p["$phongfresnelranges"] = fr and ("[%.3f %.3f %.3f]"):format(fr.x, fr.y, fr.z) or "[0.2 0.5 1]"

	return p
end

local seatMats = {}        
local seatLiveMats = {}    

 
 
 
local function seatMaterial(spec, baseName, live)
	if not live then
		local byCode = seatMats[baseName]
		if not byCode then byCode = {} seatMats[baseName] = byCode end

		local mat = byCode[spec.code]
		if mat ~= nil then return mat end

		mat = makeMaterial("seat|" .. baseName .. "|" .. spec.code, function() return seatParams(spec, baseName) end)
		byCode[spec.code] = mat

		return mat
	end

	local byNS = seatLiveMats[live]
	if not byNS then byNS = {} seatLiveMats[live] = byNS end

	local byBase = byNS[baseName]
	if not byBase then byBase = {} byNS[baseName] = byBase end

	local mat = byBase[spec.family]

	if mat == nil then
		mat = makeMaterial("seatlive|" .. liveNS(live) .. "|" .. baseName .. "|" .. spec.family,
			function() return seatParams(spec, baseName) end)
		byBase[spec.family] = mat
	end

	if mat and liveState[mat] ~= spec.code then
		mat:SetVector("$color2", liveVec(vec(T.HexRGB(spec.a) or { 255, 255, 255 })))
		liveState[mat] = spec.code
	end

	return mat
end







local glassMats = {}    

local function glassTintMaterial(level)
	local known = glassMats[level]
	if known ~= nil then return known end

	local tint = T.WindowTints[level]
	if not tint then return false end

	glassMats[level] = makeMaterial("glasstint|" .. level .. "|" .. tint.alpha, function()
		return {
			["$basetexture"] = "models/debug/debugwhite",
			["$color2"] = "[0.015 0.017 0.02]",
			["$translucent"] = 1,
			["$alpha"] = tint.alpha,
			["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[0.35 0.35 0.37]",
			["$envmapfresnel"] = 1,
			["$nodecal"] = 1,
		}
	end)

	return glassMats[level]
end















































local CENTER = { 0.5, 0.5 }

local function patternTransform(def, face, aspectU, aspectV, size)
	local k = (T.PatternSizes[size] or T.PatternSizes[T.PatternDefaults.size]).scale

	if not def.livery then
		local s = (def.scale or 1) / k

		return s * aspectU, s * aspectV, 0, 0
	end

	local a = def.anchor and def.anchor[TEXFACE[face]] or CENTER
	local au, av = a[1], a[2]
	local sv, tv = 1 / k, av * (1 - 1 / k)

	 
	if face == "right" and not def.readable then return -1 / k, sv, (1 - au) / k + au, tv end

	return 1 / k, sv, au * (1 - 1 / k), tv
end

 
 
 
local ZONE_PARTS = {}

for mask = 1, 15 do
	local parts = {}

	if bit.band(mask, 1) ~= 0 then parts.hood, parts.front = true, true end
	if bit.band(mask, 2) ~= 0 then parts.top = true end
	if bit.band(mask, 4) ~= 0 then parts.left, parts.right = true, true end
	if bit.band(mask, 8) ~= 0 then parts.trunk, parts.back = true, true end

	ZONE_PARTS[mask] = parts
end

 
 
 
 
local function patternParams(path, family, hex, alpha, pearl, su, sv, tu, tv)
	local p = familyParams({ family = family, a = hex, code = "" }, pearl, "models/debug/debugwhite")

	p["$basetexture"] = path
	p["$basetexturetransform"] = ("center 0 0 scale %.4f %.4f rotate 0 translate %.4f %.4f"):format(su, sv, tu, tv)
	 
	 
	p["$translucent"] = 1
	p["$alpha"] = alpha
	p["$detail"] = nil
	p["$bumptransform"] = nil
	p["$bumpmap"] = FLAT_NORMAL

	return p
end

 
local PATTERN_TINTS = { "$color2", "$envmaptint", "$phongtint" }

 
 
 
 
 
 
local function patternMaterial(job, face, aspect, live, cache)
	local spec = job.pattern
	local def = T.PatternByID[spec.pattern]
	if not def then return nil end

	if not live and cache then
		local byFace = cache[job]
		local mat = byFace and byFace[face]
		if mat ~= nil then return mat or nil end
	end

	local path = patternPath(def, TEXFACE[face])
	 
	local ok = hasTexture(path) and not (def.livery and emptyTexture(path))
	local su, sv, tu, tv = patternTransform(def, face, aspect[1], aspect[2], spec.size)
	local family = T.PaintFamilyByID[spec.finish] and spec.finish or "c"
	local hex = spec.hex
	local alpha = (T.PatternOpacities[spec.opacity] or T.PatternOpacities[#T.PatternOpacities]).alpha
	local pearl = job.pearl and job.pearl.a
	local mat = false

	if ok and not live then
		 
		 
		local key = ("pat|%s|%s|%s|%.2f|%s|%.3f|%.3f|%.3f|%.3f"):format(path, family, hex, alpha, pearl or "", su, sv, tu, tv)
		mat = makeMaterial(key, function() return patternParams(path, family, hex, alpha, pearl, su, sv, tu, tv) end)
	elseif ok then
		 
		 
		 
		 
		 
		local byNS = livePatMats[live]
		if not byNS then byNS = {} livePatMats[live] = byNS end

		local byFace = byNS[face]
		if not byFace then byFace = {} byNS[face] = byFace end

		mat = byFace[family]

		if mat == nil then
			mat = makeMaterial(("livepat|%s|%s|%s"):format(liveNS(live), face, family), function()
				return patternParams(path, family, hex, alpha, pearl, su, sv, tu, tv)
			end)
			byFace[family] = mat
		end

		if mat then
			local st = liveState[mat]

			if not st or st.path ~= path or st.su ~= su or st.sv ~= sv or st.tu ~= tu or st.tv ~= tv
				or st.pearl ~= pearl or st.hex ~= hex or st.alpha ~= alpha then
				if not st or st.path ~= path then mat:SetTexture("$basetexture", path) end

				mat:SetMatrix("$basetexturetransform", Matrix({
					{ su, 0, 0, tu }, { 0, sv, 0, tv }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 },
				}))

				if not st or st.pearl ~= pearl or st.hex ~= hex then
					local p = patternParams(path, family, hex, alpha, pearl, su, sv, tu, tv)

					for _, k in ipairs(PATTERN_TINTS) do
						if p[k] then mat:SetVector(k, liveVec(p[k])) end
					end
				end

				if not st or st.alpha ~= alpha then mat:SetFloat("$alpha", alpha) end

				st = st or {}
				st.path, st.su, st.sv, st.tu, st.tv = path, su, sv, tu, tv
				st.pearl, st.hex, st.alpha = pearl, hex, alpha
				liveState[mat] = st
			end
		end
	end

	if not live and cache then
		cache[job] = cache[job] or {}
		cache[job][face] = mat
	end

	return mat or nil
end

 
 
 


























local building = {}    

 
 
local HEAVY, PAUSE_MIN, PAUSE_MAX = 0.03, 0.15, 1
local pauseUntil = 0

local function heavy(dt)
	if dt > HEAVY then pauseUntil = math.max(pauseUntil, RealTime() + math.Clamp(PAUSE_MIN + dt, PAUSE_MIN, PAUSE_MAX)) end
end

 
 
local urgent = {}

local function queue(key, fn, done, isUrgent)
	if building[key] or urgent[key] then return end

	local list = isUrgent and urgent or building

	list[key] = { co = coroutine.create(fn), done = done }
end

 
T.PaintFxQueue = queue

 
function T.PaintFxBuilding(key)
	return building[key] ~= nil or urgent[key] ~= nil
end

hook.Add("Think", "mrp_tuning.PaintFxBuild", function()
	if RealTime() < pauseUntil then return end

	local list = urgent
	local key, job = next(urgent)

	if not key then
		list = building
		key, job = next(building)
	end

	if not key then return end

	local t0 = SysTime()
	local ok, result = coroutine.resume(job.co)

	heavy(SysTime() - t0)

	if not ok then
		ErrorNoHalt("[mrp_tuning] carrosserie, construction " .. key .. " : " .. tostring(result) .. "\n")
		list[key] = nil
		job.done(false)
	elseif coroutine.status(job.co) == "dead" then
		list[key] = nil
		job.done(result)
	end
end)

 
 
 
local READ_KEEP = 10
local reads = {}    

function T.PaintFxReadMeshes(model, body)
	local key = model .. "#" .. (body or 0)
	local r = reads[key]

	if not r then
		local t0 = SysTime()
		local meshes, bind = util.GetModelMeshes(model, 0, body or 0)

		r = { meshes = meshes or false, bind = bind or false }
		reads[key] = r
		heavy(SysTime() - t0)

		if coroutine.running() then coroutine.yield() end
	end

	r.at = RealTime()

	return r.meshes or nil, r.bind or nil
end

timer.Create("MRP_Tuning.PaintFxReads", 2, 0, function()
	local now = RealTime()

	for key, r in pairs(reads) do
		if now - (r.at or 0) > READ_KEEP then reads[key] = nil end
	end
end)







local GEO_DIR = "mrp_tuning/geo"

local function geoFile(kind, key)
	return ("%s/%s_%s.dat"):format(GEO_DIR, kind, util.CRC(key))
end

function T.PaintFxGeoLoad(kind, key)
	local raw = file.Read(geoFile(kind, key), "DATA")
	if not raw or raw == "" then return nil end

	local json = util.Decompress(raw)
	local t = json and util.JSONToTable(json)

	return (istable(t) and t.key == key) and t or nil
end

function T.PaintFxGeoSave(kind, key, t)
	t.key = key

	local json = util.TableToJSON(t)
	local raw = json and util.Compress(json)
	if not raw then return end

	file.CreateDir(GEO_DIR)
	file.Write(geoFile(kind, key), raw)
end

 
local function round(x, d)
	local k = 10 ^ d

	return math.floor(x * k + 0.5) / k
end

 
 
local function boneMatrices(rel, bind)
	local out = {}

	for b, r in pairs(rel) do
		if bind[b] then out[b] = (r * bind[b].matrix):ToTable() end
	end

	return out
end

local function boneOf(v)
	return v.weights and v.weights[1] and v.weights[1].bone or 0
end

 
local function place(m, p)
	local x, y, z = p.x, p.y, p.z

	return m[1][1] * x + m[1][2] * y + m[1][3] * z + m[1][4],
		m[2][1] * x + m[2][2] * y + m[2][3] * z + m[2][4],
		m[3][1] * x + m[3][2] * y + m[3][3] * z + m[3][4]
end

 
local function turn(m, n)
	local x, y, z = n.x, n.y, n.z

	return m[1][1] * x + m[1][2] * y + m[1][3] * z,
		m[2][1] * x + m[2][2] * y + m[2][3] * z,
		m[3][1] * x + m[3][2] * y + m[3][3] * z
end

 
local function relBones(ent)
	ent:SetupBones()

	local inv = ent:GetWorldTransformMatrix():GetInverse()
	local rel = {}

	for b = 0, ent:GetBoneCount() - 1 do
		local m = ent:GetBoneMatrix(b)
		if m then rel[b] = inv * m end
	end

	return rel
end

 
 
local fmtMat

local function meshFormat()
	if not fmtMat then
		fmtMat = CreateMaterial("mrp_tuning_meshfmt", "VertexLitGeneric", {
			["$basetexture"] = "models/debug/debugwhite", ["$phong"] = 1, ["$phongboost"] = 1,
			["$bumpmap"] = "models/flat_normal",
		})
	end

	return fmtMat
end

 
local PART_FACE = { hood = "top", trunk = "top" }

 
local function buildGroups(lists)
	local groups = {}

	for bone, byKey in pairs(lists) do
		for key, list in pairs(byKey) do
			 
			 
			local group = { bone = bone, face = PART_FACE[key] or key, part = key, meshes = {} }

			for first = 1, #list, CHUNK * 3 do
				local part = {}

				for k = first, math.min(first + CHUNK * 3 - 1, #list) do part[#part + 1] = list[k] end

				local m = Mesh(meshFormat())
				m:BuildFromTriangles(part)
				group.meshes[#group.meshes + 1] = m

				coroutine.yield()
			end

			groups[#groups + 1] = group
		end
	end

	return groups
end

 
 
 
 
local function drawGroups(ent, data, matFor, a, b)
	 
	 
	local lastBone, bm

	for _, group in ipairs(data.groups) do
		local mat = matFor(group, data, a, b)
		local ref = mat and data.bind[group.bone]

		if ref and group.bone ~= lastBone then
			lastBone, bm = group.bone, ent:GetBoneMatrix(group.bone)
		end

		if ref and bm then
			render.SetMaterial(mat)
			SCRATCH:Set(bm)
			SCRATCH:Mul(ref.matrix)
			cam.PushModelMatrix(SCRATCH)

			for _, m in ipairs(group.meshes) do m:Draw() end

			cam.PopModelMatrix()
		end
	end
end

 
 
 

T.PaintFxMeshes = T.PaintFxMeshes or {}    







local MESH_VERSION = 3

if T.PaintFxMeshesVersion ~= MESH_VERSION then
	for _, data in pairs(T.PaintFxMeshes) do
		for _, group in ipairs(data and data.groups or {}) do
			for _, m in ipairs(group.meshes) do
				if m.Destroy then m:Destroy() end
			end
		end
	end

	T.PaintFxMeshes = {}
	T.PaintFxMeshesVersion = MESH_VERSION
end












































local ROOF_MIN, ROOF_MAX, ROOF_DEFAULT = 0.70, 0.92, 0.82
local HOOD_FRONT = 0.30    
 
function T.PaintFaceUV(face, p, xmin, xmax, ymin, ymax, zmin, zmax)
	local dx, dy, dz = xmax - xmin, ymax - ymin, zmax - zmin

	if face == "top" then return (xmax - p.x) / dx, (p.y - ymin) / dy end
	if face == "left" then return (xmax - p.x) / dx, (zmax - p.z) / dz end
	if face == "right" then return (p.x - xmin) / dx, (zmax - p.z) / dz end

	return (zmax - p.z) / dz, (p.y - ymin) / dy
end

local function build(model, rel, paintName)
	local meshes, bind = T.PaintFxReadMeshes(model, 0)

	if not meshes or not bind then return false end

	local M = boneMatrices(rel, bind)
	local verts, where = {}, {}
	local xmin, xmax, ymin, ymax, zmin, zmax = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	local spent0 = SysTime()

	for _, m in ipairs(meshes) do
		if string.lower(m.material or "") == paintName then
			for _, v in ipairs(m.triangles) do
				local b = boneOf(v)
				local mb = M[b]

				if mb then
					local px, py, pz = place(mb, v.pos)
					local p = Vector(px, py, pz)

					verts[#verts + 1] = v
					where[#where + 1] = { b, p, mb }

					xmin, xmax = math.min(xmin, px), math.max(xmax, px)
					ymin, ymax = math.min(ymin, py), math.max(ymax, py)
					zmin, zmax = math.min(zmin, pz), math.max(zmax, pz)
				end

				 
				 
				if SysTime() - spent0 > BUILD_BUDGET then
					coroutine.yield()
					spent0 = SysTime()
				end
			end
		end
	end

	if #verts < 3 or xmax <= xmin or ymax <= ymin or zmax <= zmin then return false end

	coroutine.yield()

	local dx, dy, dz = xmax - xmin, ymax - ymin, zmax - zmin
	local lists = {}    
	local spent = SysTime()

	local function push(i, part)
		local bone = where[i][1]
		lists[bone] = lists[bone] or {}
		lists[bone][part] = lists[bone][part] or {}

		local list = lists[bone][part]
		local face = PART_FACE[part] or part

		for k = 0, 2 do
			local v, p = verts[i + k], where[i + k][2]
			local u, w = T.PaintFaceUV(face, p, xmin, xmax, ymin, ymax, zmin, zmax)

			list[#list + 1] = { pos = v.pos + v.normal * OFFSET, normal = v.normal, u = u, v = w }
		end
	end

	 
	 
	local tops, topN = {}, 0    
	local hoodZ, hoodArea = 0, 0
	local hoodFrom = xmax - HOOD_FRONT * dx

	for i = 1, #verts - 2, 3 do
		local p1, p2, p3 = where[i][2], where[i + 1][2], where[i + 2][2]
		local n = (p2 - p1):Cross(p3 - p1)

		









		local sx, sy, sz = 0, 0, 0

		for k = 0, 2 do
			local nv = verts[i + k].normal

			if nv then
				local nx, ny, nz = turn(where[i + k][3], nv)
				sx, sy, sz = sx + nx, sy + ny, sz + nz
			end
		end

		 
		if n.x * sx + n.y * sy + n.z * sz <= 0 then n:Mul(-1) end

		local ax, ay, az = math.abs(n.x), math.abs(n.y), math.abs(n.z)
		local face = (az >= ay and az >= ax) and "top"
			or (ay >= ax and (n.y >= 0 and "left" or "right"))
			or (n.x >= 0 and "front" or "back")

		if face == "top" then
			local cx, cz = (p1.x + p2.x + p3.x) / 3, (p1.z + p2.z + p3.z) / 3

			tops[topN + 1], tops[topN + 2], tops[topN + 3] = i, cx, cz
			topN = topN + 3

			 
			 
			if n.z > 0 and cx >= hoodFrom then
				hoodZ, hoodArea = hoodZ + cz * n.z, hoodArea + n.z
			end
		else
			push(i, face)
		end

		if SysTime() - spent > BUILD_BUDGET then
			coroutine.yield()
			spent = SysTime()
		end
	end

	 
	local roofFrom = zmin + ROOF_DEFAULT * dz

	if hoodArea > 0 then
		roofFrom = math.Clamp((hoodZ / hoodArea + zmax) / 2, zmin + ROOF_MIN * dz, zmin + ROOF_MAX * dz)
	end

	local roofX, roofN = 0, 0

	for k = 1, topN, 3 do
		if tops[k + 2] >= roofFrom then roofX, roofN = roofX + tops[k + 1], roofN + 1 end
	end

	roofX = roofN > 0 and roofX / roofN or (xmin + xmax) / 2

	for k = 1, topN, 3 do
		local cx, cz = tops[k + 1], tops[k + 2]

		push(tops[k], cz >= roofFrom and "top" or (cx >= roofX and "hood" or "trunk"))

		if SysTime() - spent > BUILD_BUDGET then
			coroutine.yield()
			spent = SysTime()
		end
	end

	local groups = buildGroups(lists)

	 
	 
	local aspect = {
		top = { 1, dy / dx },
		left = { 1, dz / dx }, right = { 1, dz / dx },
		front = { dz / dx, dy / dx }, back = { dz / dx, dy / dx },
	}

	return { groups = groups, bind = bind, aspect = aspect,
		bounds = { xmin, xmax, ymin, ymax, zmin, zmax },
		 
		roofFrom = roofFrom, roofX = roofX,
		 
		 
		patMats = setmetatable({}, { __mode = "k" }) }
end

local function paintMesh(ent, paintName)
	local model = ent:GetModel()
	local done = T.PaintFxMeshes[model]

	if done ~= nil then return done or nil end

	local key = "paint|" .. model
	if building[key] then return nil end

	local rel = relBones(ent)

	queue(key, function() return build(model, rel, paintName) end, function(result)
		T.PaintFxMeshes[model] = result or false
	end)

	return nil
end

 
function T.PaintMeshReady(ent)
	return IsValid(ent) and T.PaintFxMeshes[ent:GetModel()] ~= nil
end

 
 
 























T.PaintFxGlass = T.PaintFxGlass or {}    

local GLASS_TOP, GLASS_MID = 0.80, 0.50
local GLASS_SPAN_Z, GLASS_SPAN_X = 0.08, 0.12

 
 
local GLASS_CACHE = 1

local function glassKey(model, body, names)
	local list = {}
	for n in pairs(names) do list[#list + 1] = n end
	table.sort(list)

	return ("%s#%d|%s|g%d|o%s"):format(model, body or 0, table.concat(list, ","), GLASS_CACHE, tostring(GLASS_OFFSET))
end

 
local function loadGlass(t)
	if not istable(t.bones) then return false end

	local lists, bind, any = {}, {}, false
	local spent = SysTime()

	for _, e in ipairs(t.bones) do
		local d, m = e.d, e.m

		if isnumber(e.b) and istable(d) and istable(m) and #m == 16 and #d % 24 == 0 then
			local list = {}

			for i = 1, #d, 8 do
				list[#list + 1] = { pos = Vector(d[i], d[i + 1], d[i + 2]), normal = Vector(d[i + 3], d[i + 4], d[i + 5]),
					u = d[i + 6], v = d[i + 7] }

				if SysTime() - spent > BUILD_BUDGET then
					coroutine.yield()
					spent = SysTime()
				end
			end

			lists[e.b] = { glass = list }
			bind[e.b] = { matrix = Matrix({ { m[1], m[2], m[3], m[4] }, { m[5], m[6], m[7], m[8] },
				{ m[9], m[10], m[11], m[12] }, { m[13], m[14], m[15], m[16] } }) }
			any = true
		end
	end

	if not any then return false end

	return { groups = buildGroups(lists), bind = bind }
end

 
local function saveGlass(key, lists, bind)
	local bones = {}

	for bone, byKey in pairs(lists) do
		local ref = bind[bone]
		local list = byKey.glass

		if ref and ref.matrix and list then
			local m, d = {}, {}

			for _, row in ipairs(ref.matrix:ToTable()) do
				for _, x in ipairs(row) do m[#m + 1] = x end
			end

			for _, v in ipairs(list) do
				d[#d + 1], d[#d + 2], d[#d + 3] = round(v.pos.x, 3), round(v.pos.y, 3), round(v.pos.z, 3)
				d[#d + 1], d[#d + 2], d[#d + 3] = round(v.normal.x, 4), round(v.normal.y, 4), round(v.normal.z, 4)
				d[#d + 1], d[#d + 2] = round(v.u, 5), round(v.v, 5)
			end

			bones[#bones + 1] = { b = bone, m = m, d = d }
		end
	end

	if #bones > 0 then T.PaintFxGeoSave("glass", key, { bones = bones }) end
end

local function buildGlass(model, rel, names, body, cacheKey)
	local cached = T.PaintFxGeoLoad("glass", cacheKey)
	if cached then return loadGlass(cached) end

	local meshes, bind = T.PaintFxReadMeshes(model, body or 0)

	if not meshes or not bind then return false end

	local M = boneMatrices(rel, bind)
	local spent = SysTime()

	 
	local zmin, xmin, xmax, gtop = math.huge, math.huge, -math.huge, -math.huge
	local tris = {}    

	for _, m in ipairs(meshes) do
		local isGlass = names[string.lower(m.material or "")]
		local t = m.triangles

		for i = 1, #t - 2, 3 do
			local v1, v2, v3 = t[i], t[i + 1], t[i + 2]
			local b = boneOf(v1)
			local mb = M[b]

			if mb then
				local x1, _, z1 = place(mb, v1.pos)
				local x2, _, z2 = place(M[boneOf(v2)] or mb, v2.pos)
				local x3, _, z3 = place(M[boneOf(v3)] or mb, v3.pos)

				zmin = math.min(zmin, z1, z2, z3)
				xmin, xmax = math.min(xmin, x1, x2, x3), math.max(xmax, x1, x2, x3)

				if isGlass then
					tris[#tris + 1] = { b, v1, v2, v3, z1, z2, z3, x1, x2, x3 }
					gtop = math.max(gtop, z1, z2, z3)
				end
			end

			if SysTime() - spent > BUILD_BUDGET then
				coroutine.yield()
				spent = SysTime()
			end
		end
	end

	local H, L = gtop - zmin, xmax - xmin
	if #tris == 0 or H <= 0 or L <= 0 then return false end

	 
	local parent, ids = {}, {}

	local function find(i)
		while parent[i] ~= i do
			parent[i] = parent[parent[i]]
			i = parent[i]
		end

		return i
	end

	local function id(p)
		local k = math.floor(p.x * 20 + 0.5) .. ":" .. math.floor(p.y * 20 + 0.5) .. ":" .. math.floor(p.z * 20 + 0.5)
		local i = ids[k]

		if not i then
			i = #parent + 1
			parent[i] = i
			ids[k] = i
		end

		return i
	end

	for n, tri in ipairs(tris) do
		local a, b, c = id(tri[2].pos), id(tri[3].pos), id(tri[4].pos)

		parent[find(b)] = find(a)
		parent[find(c)] = find(a)
		tri.root = a

		if n % 500 == 0 and SysTime() - spent > BUILD_BUDGET then
			coroutine.yield()
			spent = SysTime()
		end
	end

	 
	local pieces = {}

	for _, tri in ipairs(tris) do
		local r = find(tri.root)
		local pc = pieces[r]

		if not pc then
			pc = { top = -math.huge, bot = math.huge, sum = 0, n = 0, x0 = math.huge, x1 = -math.huge }
			pieces[r] = pc
		end

		pc.top = math.max(pc.top, tri[5], tri[6], tri[7])
		pc.bot = math.min(pc.bot, tri[5], tri[6], tri[7])
		pc.sum = pc.sum + tri[5] + tri[6] + tri[7]
		pc.n = pc.n + 3
		pc.x0 = math.min(pc.x0, tri[8], tri[9], tri[10])
		pc.x1 = math.max(pc.x1, tri[8], tri[9], tri[10])
		tri.piece = pc
	end

	for _, pc in pairs(pieces) do
		local top = (pc.top - zmin) / H
		local mid = (pc.sum / pc.n - zmin) / H

		pc.window = top >= GLASS_TOP and mid >= GLASS_MID
			and ((pc.top - pc.bot) / H >= GLASS_SPAN_Z or (pc.x1 - pc.x0) / L >= GLASS_SPAN_X)
	end

	coroutine.yield()

	 
	local lists, any = {}, false

	for _, tri in ipairs(tris) do
		if tri.piece.window then
			local bone = tri[1]
			lists[bone] = lists[bone] or { glass = {} }

			local list = lists[bone].glass

			for k = 2, 4 do
				local v = tri[k]
				list[#list + 1] = { pos = v.pos + v.normal * GLASS_OFFSET, normal = v.normal, u = v.u or 0, v = v.v or 0 }
			end

			any = true
		end
	end

	if not any then return false end

	saveGlass(cacheKey, lists, bind)

	return { groups = buildGroups(lists), bind = bind }
end










local function bodyMask(ent)
	local lights = {}

	for _, l in ipairs(ent.LightBodygroups or {}) do
		if l.bodyGroupId then lights[l.bodyGroupId] = true end
	end

	local mask, base = 0, 1

	for _, bg in ipairs(ent:GetBodyGroups() or {}) do
		local num = math.max(1, tonumber(bg.num) or 1)

		if not lights[bg.id] then mask = mask + ent:GetBodygroup(bg.id) * base end

		base = base * num
	end

	return mask
end

local function glassMesh(ent, zones)
	local model = ent:GetModel()
	local body = bodyMask(ent)
	local slot = model .. "#" .. body
	local done = T.PaintFxGlass[slot]

	if done ~= nil then return done or nil end

	local key = "glass|" .. slot
	if building[key] then return nil end

	local rel, names = relBones(ent), zones.glassNames
	local cacheKey = glassKey(model, body, names or {})

	queue(key, function() return buildGlass(model, rel, names, body, cacheKey) end, function(result)
		T.PaintFxGlass[slot] = result or false
	end)

	return nil
end

 
 
 
















T.PaintWheelInfo = T.PaintWheelInfo or {}    

local TIRE_NAMES = { "tire", "tyre", "tread", "rubber", "pneu", "gomma", "sidewall", "bort", "potenza", "pzero", "slick" }
local KEEP_NAMES = { "brake", "tormoz", "disc", "disk", "caliper", "rotor", "badge", "logo", "decal", "emblem",
	"nodamage", "glass", "light", "lamp" }

local function nameHas(name, list)
	for _, w in ipairs(list) do
		if string.find(name, w, 1, true) then return true end
	end

	return false
end

local wheelInfoFor    

local function buildWheel(model, names)
	local meshes = util.GetModelMeshes(model, 0, 0)

	coroutine.yield()

	if not meshes then return false end

	 
	local mn, mx = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }

	for _, m in ipairs(meshes) do
		for _, v in ipairs(m.triangles) do
			local p = v.pos
			mn[1], mn[2], mn[3] = math.min(mn[1], p.x), math.min(mn[2], p.y), math.min(mn[3], p.z)
			mx[1], mx[2], mx[3] = math.max(mx[1], p.x), math.max(mx[2], p.y), math.max(mx[3], p.z)
		end
	end

	local size = { mx[1] - mn[1], mx[2] - mn[2], mx[3] - mn[3] }
	local axis = (size[1] <= size[2] and size[1] <= size[3]) and 1 or (size[2] <= size[3] and 2 or 3)
	local cx, cy, cz = (mn[1] + mx[1]) / 2, (mn[2] + mx[2]) / 2, (mn[3] + mx[3]) / 2

	local function radius(p)
		local dx, dy, dz = p.x - cx, p.y - cy, p.z - cz

		if axis == 1 then return math.sqrt(dy * dy + dz * dz) end
		if axis == 2 then return math.sqrt(dx * dx + dz * dz) end

		return math.sqrt(dx * dx + dy * dy)
	end

	local R = 0

	for _, m in ipairs(meshes) do
		for _, v in ipairs(m.triangles) do R = math.max(R, radius(v.pos)) end
	end

	if R <= 0 then return false end

	coroutine.yield()

	 
	local stats = {}

	for _, m in ipairs(meshes) do
		local name = string.lower(m.material or "")
		local s = stats[name] or { n = 0, sum = 0, outer = 0 }
		stats[name] = s

		for _, v in ipairs(m.triangles) do
			local r = radius(v.pos) / R

			s.n = s.n + 1
			s.sum = s.sum + r
			if r > 0.85 then s.outer = s.outer + 1 end
		end
	end

	local paint, tires, masked = {}, 0, false

	for i, name in ipairs(names) do
		local s = stats[name]
		local short = baseName(name)

		if i <= 32 and s and s.n > 0 and not nameHas(short, KEEP_NAMES) then
			local tire = nameHas(short, TIRE_NAMES) or s.outer / s.n >= 0.25 or s.sum / s.n >= 0.75

			 
			 
			if T.PaintBaseRemapMasked[name] and hasTexture(T.PaintBaseRemap[name]) then
				masked, tire = true, false
			end

			if tire then
				tires = tires + 1
			else
				paint[#paint + 1] = { index = i - 1, name = name }
			end
		end
	end

	





	local separable = tires > 0 or masked

	return { paint = separable and paint or {}, separable = separable }
end

 
 
function T.WheelPaintable(ent)
	if not IsValid(ent) then return nil end

	local info = wheelInfoFor and wheelInfoFor(ent)
	if info == nil then return nil end

	return info and info.separable == true and #info.paint > 0
end

local function wheelInfo(ent)
	return wheelInfoFor(ent)
end

function wheelInfoFor(ent)
	local model = ent:GetModel()
	if not model then return nil end

	local info = T.PaintWheelInfo[model]
	if info ~= nil then return info or nil end

	local key = "wheel|" .. model
	if building[key] then return nil end

	local mats = ent:GetMaterials()
	if not mats or #mats == 0 then return nil end

	local names = {}
	for i, n in ipairs(mats) do names[i] = string.lower(n) end

	queue(key, function() return buildWheel(model, names) end, function(result)
		T.PaintWheelInfo[model] = result or false
	end)

	return nil
end

 
 
 
 
 
 
 
 
 
 
function T.DrawPaintedWheel(wheel, job, live, flags)
	if not IsValid(wheel) then return end

	local rims = job and job.rims
	local info = rims and wheelInfo(wheel)

	if not info or #info.paint == 0 then
		wheel:DrawModel(flags)
		return
	end

	for _, m in ipairs(info.paint) do
		local mat = paintMaterial(rims, nil, m.name, live, true)
		if mat then render.MaterialOverrideByIndex(m.index, mat) end
	end

	 
	local r, g, b = render.GetColorModulation()
	render.SetColorModulation(1, 1, 1)

	wheel:DrawModel(flags)

	render.MaterialOverrideByIndex()
	render.SetColorModulation(r, g, b)
end

 
 
 

 
 
 
function T.PaintFxPre(ent, job, live)
	if not job then return nil end

	local zones = zonesOf(ent)
	if not zones then return nil end

	local any = false
	local pearl = job.pearl and job.pearl.a

	 
	 
	 
	local primary = job.primary
	local seats = job.seats and zones.seats and #zones.seats > 0

	 
	 
	 
	if not primary and (job.secondary and zones.secondary or seats and not job.skin) and zones.primary then
		 
		 
		local c = ent:GetColor()
		local base = ent.mrpBasePrimary

		if not base or base.r ~= c.r or base.g ~= c.g or base.b ~= c.b then
			local h = T.RGBHex(c.r, c.g, c.b)
			base = { family = "c", a = h, code = "c" .. h, r = c.r, g = c.g, b = c.b }
			ent.mrpBasePrimary = base
		end

		primary = base
	end

	if primary and zones.primary then
		local mat = paintMaterial(primary, pearl, zones.primary.name, live)
		if mat then render.MaterialOverrideByIndex(zones.primary.index, mat) any = true end
	end

	if job.secondary and zones.secondary then
		local mat = paintMaterial(job.secondary, pearl, zones.secondary.name, live)
		if mat then render.MaterialOverrideByIndex(zones.secondary.index, mat) any = true end
	end

	if seats then
		for _, z in ipairs(zones.seats) do
			local mat = seatMaterial(job.seats, z.name, live)
			if mat then render.MaterialOverrideByIndex(z.index, mat) any = true end
		end
	end

	 
	if job.rims and zones.spare then
		local mat = paintMaterial(job.rims, nil, zones.spare.name, live, true)
		if mat then render.MaterialOverrideByIndex(zones.spare.index, mat) any = true end
	end

	if not any then return nil end

	local r, g, b = render.GetColorModulation()

	 
	render.SetColorModulation(1, 1, 1)

	return { r = r, g = g, b = b }
end

local function patternFor(group, data, job, live)
	 
	local parts = ZONE_PARTS[job.pattern.zone]
	if parts and not parts[group.part] then return nil end

	return patternMaterial(job, group.face, data.aspect[group.face], live, data.patMats)
end

local function fixedMat(_group, _data, mat)
	return mat
end

local function drawPattern(ent, job, zones, live)
	local data = paintMesh(ent, zones.primary.name)
	if not data then return end

	drawGroups(ent, data, patternFor, job, live)
end

local function drawGlass(ent, job, zones)
	if #zones.glass == 0 then return end

	local mat = glassTintMaterial(job.glass.level)
	if not mat then return end

	local data = glassMesh(ent, zones)
	if not data then return end

	drawGroups(ent, data, fixedMat, mat)
end

 
 
 
 
 
 
function T.PaintFxPost(ent, job, state, drawPattern_, live, pass)
	if state then
		render.MaterialOverrideByIndex()
		render.SetColorModulation(state.r, state.g, state.b)
	end

	if not (job and drawPattern_) then return end

	local wantPattern = job.pattern and pass ~= "translucent"
	local wantGlass = job.glass and pass ~= "opaque"
	if not (wantPattern or wantGlass) then return end

	local zones = zonesOf(ent)
	if not zones then return end

	local r, g, b = render.GetColorModulation()
	local blend = render.GetBlend()
	render.SetColorModulation(1, 1, 1)

	if wantPattern and zones.primary then
		render.SetBlend(1)
		if render.DepthRange then render.DepthRange(0, 0.99998) end

		drawPattern(ent, job, zones, live)

		if render.DepthRange then render.DepthRange(0, 1) end
		render.SetBlend(blend)
	end

	if wantGlass then drawGlass(ent, job, zones) end

	render.SetColorModulation(r, g, b)
end

 
 
 

local REVEAL_RT = 128











local REVEAL_BRUSH = 0.15
local REVEAL_FLOW = 26
local REVEAL_RINGS = { { 1.0, 0.35 }, { 0.7, 0.6 }, { 0.42, 1.0 } }    
local revealDab = Color(255, 255, 255, 255)
T.PaintReveal = T.PaintReveal or {}    

local function revealOf(car)
	local word = car:GetNW2String("mrp_tuning.paintnext", "")
	if word == "" then
		T.PaintReveal[car] = nil
		return nil
	end

	local r = T.PaintReveal[car]

	if not r or r.word ~= word then
		r = { word = word, job = T.ParsePaintJob(word), masks = {}, ops = {} }

		for face in pairs(TEXFACE) do
			local key = ("reveal_%d_%s"):format(car:EntIndex(), face)
			local entry = texture(key, REVEAL_RT, function() end)

			 
			 
			entry.keep = true
			entry.ready = nil
			entry.paint = function() end
			 
			 
			 
			 
			entry.painted = RealTime() + 1e9
			r.masks[face] = entry
		end

		T.PaintReveal[car] = r
	end

	return r
end

 
function T.SprayReveal(car, pos, normal)
	 
	 
	if not IsValid(car) or EyePos():DistToSqr(car:GetPos()) > patternDist() ^ 2 then return end

	local r = revealOf(car)
	if not r then return end

	local zones = zonesOf(car)
	local data = zones and zones.primary and paintMesh(car, zones.primary.name)
	if not data then return end

	local p = car:WorldToLocal(pos)
	local n = car:WorldToLocal(pos + normal) - p
	local ax, ay, az = math.abs(n.x), math.abs(n.y), math.abs(n.z)
	local face = (az >= ay and az >= ax) and "top"
		or (ay >= ax and (n.y >= 0 and "left" or "right"))
		or (n.x >= 0 and "front" or "back")

	local b = data.bounds
	local u, v = T.PaintFaceUV(face, p, b[1], b[2], b[3], b[4], b[5], b[6])

	r.ops[#r.ops + 1] = { face = face, u = u, v = v }
end

 
hook.Add("PreRender", "mrp_tuning.PaintReveal", function()
	for car, r in pairs(T.PaintReveal) do
		if not IsValid(car) then
			T.PaintReveal[car] = nil
		elseif #r.ops > 0 then
			local byFace = {}
			for _, op in ipairs(r.ops) do
				byFace[op.face] = byFace[op.face] or {}
				table.insert(byFace[op.face], op)
			end
			r.ops = {}

			for face, ops in pairs(byFace) do
				local entry = r.masks[face]

				render.PushRenderTarget(entry.rt)
				render.OverrideAlphaWriteEnable(true, true)

				if not entry.ready then render.Clear(255, 255, 255, 0, true, true) end

				 
				 
				render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)

				cam.Start2D()
					for _, op in ipairs(ops) do
						for _, ring in ipairs(REVEAL_RINGS) do
							local rad = REVEAL_RT * REVEAL_BRUSH * ring[1]
							local a = REVEAL_FLOW * ring[2]

							revealDab.r, revealDab.g, revealDab.b, revealDab.a = a, a, a, a
							draw.RoundedBox(rad, op.u * REVEAL_RT - rad, op.v * REVEAL_RT - rad, rad * 2, rad * 2, revealDab)
						end
					end
				cam.End2D()

				render.OverrideBlend(false)

				render.OverrideAlphaWriteEnable(false)
				render.PopRenderTarget()

				entry.ready = true
				entry.painted = RealTime() + 1e9    
			end
		end
	end
end)

 
 
local function revealFor(group, _data, r, zones)
	local mask = r.masks[group.face]
	if not (mask and mask.ready) then return nil end

	local mats = r.mats
	if not mats then mats = {} r.mats = mats end

	local mat = mats[group.face]
	if mat ~= nil then return mat or nil end

	local job = r.job
	local pearl = job.pearl and job.pearl.a
	local rtName = mask.rt:GetName()    

	mat = makeMaterial(("reveal|%s|%s|%s"):format(rtName, job.primary.code, pearl or ""), function()
		local p = familyParams(job.primary, pearl, zones.primary.name)

		p["$basetexture"] = rtName
		p["$basetexturetransform"] = nil
		p["$detail"] = nil
		p["$bumptransform"] = nil
		p["$bumpmap"] = FLAT_NORMAL
		p["$alphatest"] = 1
		p["$alphatestreference"] = 0.5

		return p
	end)

	mats[group.face] = mat

	return mat or nil
end

 
local function drawReveal(ent)
	local r = T.PaintReveal[ent]
	local job = r and r.job
	if not job or not job.primary then return end

	if EyePos():DistToSqr(ent:GetPos()) > patternDist() ^ 2 then return end

	local zones = zonesOf(ent)
	local data = zones and zones.primary and paintMesh(ent, zones.primary.name)
	if not data then return end

	local cr, cg, cb = render.GetColorModulation()
	render.SetColorModulation(1, 1, 1)

	if render.DepthRange then render.DepthRange(0, 0.99997) end

	drawGroups(ent, data, revealFor, r, zones)

	if render.DepthRange then render.DepthRange(0, 1) end

	render.SetColorModulation(cr, cg, cb)
end

 
 
 

local STUDIO_TRANSLUCENT = STUDIO_TRANSPARENCY or 0x80000000










 
 
T.Bench = T.Bench or { skip = {}, cpu = 0 }

local SKIP = T.Bench.skip

local function override(self, flags)
	if SKIP.wcar then return end

	local job = self.mrpPaintJob
	local live = self.mrpPaintLive
	local translucent = flags and bit.band(flags, STUDIO_TRANSLUCENT) ~= 0
	local state = not SKIP.wpaint and T.PaintFxPre(self, job, live) or nil

	local prev = self.mrpPaintPrev

	if prev then
		prev(self, flags)
	elseif translucent and self.DrawTranslucent then
		self:DrawTranslucent(flags)
	elseif self.Draw then
		self:Draw(flags)
	else
		self:DrawModel(flags)
	end

	local pass = flags and (translucent and "translucent" or "opaque") or nil
	local near = false

	if job and (job.pattern or job.glass) and not SKIP.wpattern then
		local d = translucent and glassDist() or patternDist()
		near = EyePos():DistToSqr(self:GetPos()) < d * d
	end

	T.PaintFxPost(self, job, state, near, live, pass)

	if not translucent and T.PaintReveal[self] then drawReveal(self) end
end

 
local function wheelOverride(self, flags)
	local car = self:GetParent()
	local ok = IsValid(car) and not SKIP.wwheels

	T.DrawPaintedWheel(self, ok and car.mrpPaintJob or nil, ok and car.mrpPaintLive or nil, flags)
end

 
local function setHeadlights(ent, hex)
	if ent.mrpHeadlightHex == hex then return end

	ent.mrpHeadlightHex = hex

	






	local tbl = ent:GetTable()
	local own = tbl.mrpHeadlightOwn or {}

	for _, field in ipairs({ "Headlights", "LightSprites" }) do
		local cur = rawget(tbl, field)
		if cur ~= nil and cur == own[field] then tbl[field] = own["base" .. field] end
	end

	own = { baseHeadlights = rawget(tbl, "Headlights"), baseLightSprites = rawget(tbl, "LightSprites") }
	tbl.mrpHeadlightOwn = own

	local cls = { Headlights = ent.Headlights, LightSprites = ent.LightSprites }

	if hex then
		local c = T.HexRGB(hex)
		local color = Color(c[1], c[2], c[3])

		if istable(cls.Headlights) then
			local hl = table.Copy(cls.Headlights)
			for _, v in ipairs(hl) do v.color = color end
			ent.Headlights = hl
			own.Headlights = hl
		end

		if istable(cls.LightSprites) then
			local ls = table.Copy(cls.LightSprites)
			for _, v in ipairs(ls) do
				if v.type == "headlight" then v.color = color end
			end
			ent.LightSprites = ls
			own.LightSprites = ls
		end
	end

	







	local active = rawget(tbl, "activeHeadlights")
	local hl = ent.Headlights
	local inPlace = istable(active) and next(active) ~= nil and istable(hl)

	if inPlace then
		for index, light in pairs(active) do
			local data = hl[index]
			local col = istable(data) and data.color

			if IsValid(light) and IsColor(col) then
				light:SetColor(col)
				light:Update()
			else
				inPlace = false
			end
		end
	end

	 
	 
	if not inPlace then ent.headlightState = 0 end
end

local tracked = {}    
local neonCars = {}   

local setRainbow      

local function install(ent, job, live)
	if ent.RenderOverride ~= override then
		ent.mrpPaintPrev = ent.RenderOverride
		ent.RenderOverride = override
	end

	ent.mrpPaintJob = job
	ent.mrpPaintLive = live
	tracked[ent] = true
	neonCars[ent] = job.neon and true or nil

	setHeadlights(ent, job.headlight and job.headlight.a or nil)
	setRainbow(ent, job.smoke ~= nil and job.smoke.rainbow == true)
end

local function uninstall(ent)
	tracked[ent] = nil
	neonCars[ent] = nil
	if not IsValid(ent) then return end

	if ent.RenderOverride == override then ent.RenderOverride = ent.mrpPaintPrev end

	ent.mrpPaintPrev = nil
	ent.mrpPaintJob = nil
	ent.mrpPaintLive = nil
	ent.mrpPaintWord = nil

	setHeadlights(ent, nil)
	setRainbow(ent, false)
end

 
 
for _, ent in ipairs(ents.GetAll()) do
	 
	if ent.mrpRainbowFn then
		if ent.GetTireSmokeColor == ent.mrpRainbowFn then ent.GetTireSmokeColor = ent.mrpRainbowPrev end
		ent.mrpRainbowFn, ent.mrpRainbowPrev = nil, nil
	end

	if ent.mrpPaintJob or ent.mrpPaintFx then
		ent.RenderOverride = ent.mrpPaintPrev
		ent.mrpPaintPrev, ent.mrpPaintJob, ent.mrpPaintFx, ent.mrpPaintWord, ent.mrpPaintLive = nil, nil, nil, nil, nil
	end

	if ent.mrpWheelPainted then
		ent.RenderOverride = nil
		ent.mrpWheelPainted = nil
	end
end

 
 
 
 
local function refresh(ent, preview)
	 
	 
	 
	 
	 
	if ent.mrpLocalPreview and not (T.Session and T.Session.ent == ent) then ent.mrpLocalPreview = nil end

	preview = ent.mrpLocalPreview or preview or ent:GetNW2String(T.NW_PAINT_PREVIEW, "")

	local word, live = preview, nil

	if word ~= "" then
		 
		live = "w" .. ent:EntIndex()
	else
		word = ent:GetNW2String(T.NW_PAINT, "")
	end

	 
	 
	if ent:GetNW2String("mrp_tuning.paintnext", "") ~= "" then
		revealOf(ent)
		if word == "" then word = "none" end
	elseif T.PaintReveal[ent] then
		 
		T.PaintReveal[ent] = nil
	end

	if word == "none" then
		if ent.mrpPaintWord ~= "none" or ent.RenderOverride ~= override or ent.mrpPaintLive ~= live then
			ent.mrpPaintWord = "none"
			install(ent, {}, live)
		end
	elseif word ~= "" then
		if ent.mrpPaintWord ~= word or ent.RenderOverride ~= override or ent.mrpPaintLive ~= live then
			local job = T.ParsePaintJob(word)

			if job then
				ent.mrpPaintWord = word
				install(ent, job, live)
			end
		end
	elseif tracked[ent] then
		uninstall(ent)
	end
end

 
 
 
 
 
 
function T.SetLocalPaintPreview(ent, word)
	if not IsValid(ent) then return end

	ent.mrpLocalPreview = (isstring(word) and word ~= "") and word or nil
	refresh(ent)
end

 
 
local function previewProxy(ent, _name, _old, new)
	if IsValid(ent) then refresh(ent, isstring(new) and new or "") end
end

local function scan()
	for ent in pairs(tracked) do
		if not IsValid(ent) then tracked[ent] = nil end
	end

	 
	 
	 
	for _, ent in MRP.EachWith("IsGlideVehicle") do
		if ent.mrpPreviewProxy ~= previewProxy then
			ent.mrpPreviewProxy = previewProxy
			ent:SetNW2VarProxy(T.NW_PAINT_PREVIEW, previewProxy)
		end

		refresh(ent)

		 
		 
		if ent.mrpRainbowFn and ent.GetTireSmokeColor ~= ent.mrpRainbowFn then setRainbow(ent, true) end
	end

	for _, ent in MRP.EachOfClass("glide_wheel") do
		 
		 
		 
		 
		local car = ent:GetParent()
		local hidden = ent:GetRenderMode() == RENDERMODE_TRANSCOLOR and ent:GetColor().a == 0
		local wants = not hidden and IsValid(car) and car.mrpPaintJob and car.mrpPaintJob.rims

		if wants and ent.RenderOverride ~= wheelOverride then
			ent.RenderOverride = wheelOverride
			ent.mrpWheelPainted = true
		elseif not wants and ent.RenderOverride == wheelOverride then
			ent.RenderOverride = nil
			ent.mrpWheelPainted = nil
		end
	end
end

timer.Create("MRP_Tuning.PaintFx", 0.5, 0, scan)
timer.Remove("MRP_Tuning.PaintFx.Legacy")

hook.Add("EntityRemoved", "mrp_tuning.PaintFx", function(ent, fullUpdate)
	tracked[ent] = nil
	neonCars[ent] = nil

	 
	 
	 
	 
	if fullUpdate and IsValid(ent) then
		ent.mrpPaintWord = nil
		ent.mrpHeadlightHex = nil
	end
end)

 
 
 


















local glow = Material("glide/effects/light_glow")
local NEON_REACH = 120                       
local NEON_LIFT = 1.5                        












local NEON_SEG = 32           
local NEON_MARGIN = 96        
 
 
 
 
local NEON_FOOT = 0.45
local NEON_ROUND = 3          
local NEON_EDGE = 0.92        
 
 
 
 
local NEON_FILL_LEVEL = 1

















local NEON_STEPS = {}
local NEON_TAIL = math.exp(-3.2)
for k = 0, 10 do
	local t = k / 10
	local v = (math.exp(-3.2 * t * t) - NEON_TAIL) / (1 - NEON_TAIL)

	NEON_STEPS[#NEON_STEPS + 1] = { t, k == 10 and 0 or v }
end












local seenTrace = {}
local seenQuery = { mask = MASK_SOLID, output = seenTrace }
local seenEnd = Vector()

local function seenFrom(eye, ent, filter, p)
	seenQuery.start = eye
	seenEnd:Set(p)
	seenQuery.endpos = seenEnd
	seenQuery.filter = filter
	util.TraceLine(seenQuery)

	return not seenTrace.Hit or seenTrace.Fraction > 0.98
end

function T.CarSeen(ent)
	if not IsValid(ent) then return false end

	local now = RealTime()
	if ent.mrpSeenAt and now - ent.mrpSeenAt < 0.1 then return ent.mrpSeen end

	local eye = EyePos()
	local me = LocalPlayer()
	local filter = { ent, me, IsValid(me) and me:GetVehicle() or nil }

	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local c = (mins + maxs) * 0.5
	local points = {
		c,
		Vector(maxs.x * 0.85, c.y, c.z),
		Vector(mins.x * 0.85, c.y, c.z),
		Vector(c.x, c.y, maxs.z * 0.95),
		Vector(c.x, maxs.y * 0.9, c.z),
		Vector(c.x, mins.y * 0.9, c.z),
	}

	local seen = false

	for _, p in ipairs(points) do
		if seenFrom(eye, ent, filter, ent:LocalToWorld(p)) then seen = true break end
	end

	ent.mrpSeen, ent.mrpSeenAt = seen, now

	return seen
end

local NEON_MAT = CreateMaterial("mrp_tuning_neon_add", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$additive"] = 1, ["$nocull"] = 1,
})

 
local NEON_P = Vector()

 
 
local NO, NF, NL = Vector(), Vector(), Vector()

local function neonVertex(x, y, r, g, b, a)
	NEON_P:SetUnpacked(NO.x + NF.x * x + NL.x * y, NO.y + NF.y * x + NL.y * y, NO.z + NF.z * x + NL.z * y)
	mesh.Position(NEON_P)
	mesh.Color(r, g, b, a)
	mesh.AdvanceVertex()
end

 
local NEON_RING = {}
for i = 0, NEON_SEG - 1 do
	local t = i / NEON_SEG * math.pi * 2
	local c, s2 = math.cos(t), math.sin(t)
	local e = 2 / NEON_ROUND

	NEON_RING[i + 1] = { (c < 0 and -1 or 1) * math.abs(c) ^ e, (s2 < 0 and -1 or 1) * math.abs(s2) ^ e }
end

local neonColor = Color(255, 255, 255, 230)
local neonPos = Vector()
local neonEnd = Vector()
local neonTrace = {}
local neonQuery = { start = neonPos, endpos = neonEnd, mask = MASK_SOLID_BRUSHONLY, output = neonTrace }











local NEON_OVERHANG_CAR = 2.6     
local NEON_OVERHANG_BIKE = 1.3    
local NEON_BIKE_HALF_WIDTH = 13   

 
 
local function neonFootprint(ent)
	local size = ent.mrpNeonSize
	if size and (size.final or RealTime() < size.retry) then return size end

	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local hx, hy = (maxs.x - mins.x) / 2, (maxs.y - mins.y) / 2
	local ox, oy = (maxs.x + mins.x) / 2, (maxs.y + mins.y) / 2

	local wheels, final = ent.wheels, false
	local n, x0, x1, y0, y1, rad = 0, math.huge, -math.huge, math.huge, -math.huge, 0

	if istable(wheels) then
		for _, w in pairs(wheels) do
			if IsValid(w) then
				local lp = ent:WorldToLocal(w:GetPos())
				local r = w.GetRadius and w:GetRadius() or 0

				n = n + 1
				x0, x1 = math.min(x0, lp.x), math.max(x1, lp.x)
				y0, y1 = math.min(y0, lp.y), math.max(y1, lp.y)
				rad = math.max(rad, r)
			end
		end
	end

	if n >= 2 and rad > 0 then
		local bike = n <= 2 or (y1 - y0) < rad
		local wx = (x1 - x0) / 2 + rad * (bike and NEON_OVERHANG_BIKE or NEON_OVERHANG_CAR)
		local wy = bike and NEON_BIKE_HALF_WIDTH or (y1 - y0) / 2 + rad * 0.8 + 4

		if wx < hx then hx, ox = wx, (x0 + x1) / 2 end
		if wy < hy then hy, oy = wy, (y0 + y1) / 2 end

		final = true
	end

	size = { hx, hy, ox, oy, final = final, retry = RealTime() + 0.5 }
	ent.mrpNeonSize = size

	return size
end

 
 
local function neonMargin(hy)
	return math.Clamp(hy * 2.4, 24, NEON_MARGIN)
end








local NEON_SWITCH = 0.35

local function neonLit(ent, now)
	local on = true
	if ent.GetEngineState then on = ent:GetEngineState() == 2 end

	 
	if not on and (ent.mrpLocalPreview or (T.Session and T.Session.ent == ent)
		or ent:GetNW2String(T.NW_PAINT_PREVIEW, "") ~= "") then
		on = true
	end

	local lit = ent.mrpNeonLit
	local last = ent.mrpNeonLitAt or now
	ent.mrpNeonLitAt = now

	if lit == nil then
		lit = on and 1 or 0
	else
		local step = (now - last) / NEON_SWITCH
		lit = on and math.min(1, lit + step) or math.max(0, lit - step)
	end

	ent.mrpNeonLit = lit

	return lit
end

hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.Neons", function(depth, skybox)
	if depth or skybox or next(neonCars) == nil or SKIP.wneon then return end

	local eye = EyePos()
	local maxD = neonDist()
	local maxSq = maxD * maxD
	local fadeFrom = maxD * 0.75
	local now = RealTime()
	local bound = false

	for ent in pairs(neonCars) do
		local job = IsValid(ent) and ent.mrpPaintJob
		local neon = job and job.neon

		if not neon then
			neonCars[ent] = nil
		elseif not ent:IsDormant() and not ent:GetNoDraw() and neonLit(ent, now) > 0 then
			local center = ent:WorldSpaceCenter()
			local dSq = eye:DistToSqr(center)

			 
			if dSq < maxSq and T.CarSeen(ent) then
				if not ent.mrpNeonNext or now > ent.mrpNeonNext then
					ent.mrpNeonNext = now + 0.1

					neonPos:Set(center)
					neonEnd:Set(center)
					neonEnd.z = neonEnd.z - NEON_REACH
					neonQuery.filter = ent
					util.TraceLine(neonQuery)

					if neonTrace.Hit then
						ent.mrpNeonDrop = center.z - neonTrace.HitPos.z
						ent.mrpNeonNormal = ent.mrpNeonNormal or Vector()
						ent.mrpNeonNormal:Set(neonTrace.HitNormal)
					else
						ent.mrpNeonDrop = nil
					end
				end

				local drop, n = ent.mrpNeonDrop, ent.mrpNeonNormal

				if drop and n then
					 
					 
					local c = neon.rgb
					if not c then c = T.HexRGB(neon.a) or { 255, 255, 255 } neon.rgb = c end

					local d = math.sqrt(dSq)
					local fade = d > fadeFrom and math.Clamp((maxD - d) / (maxD - fadeFrom), 0, 1) or 1
					fade = fade * ent.mrpNeonLit

					neonPos.x = center.x + n.x * NEON_LIFT
					neonPos.y = center.y + n.y * NEON_LIFT
					neonPos.z = center.z - drop + n.z * NEON_LIFT

					local size = neonFootprint(ent)
					local hx, hy, ox, oy = size[1], size[2], size[3], size[4]
					local margin = neonMargin(hy)
					local ang = ent:GetAngles()
					local f, r = ang:Forward(), ang:Right()

					 
					 
					local fn = f:Dot(n)
					NF:SetUnpacked(f.x - n.x * fn, f.y - n.y * fn, f.z - n.z * fn)
					NF:Normalize()
					NL:Set(n:Cross(NF))

					 
					 
					local lx = ent:GetPos()
					local bx, by, bz = lx.x + f.x * ox - r.x * oy, lx.y + f.y * ox - r.y * oy, lx.z + f.z * ox - r.z * oy
					local hzx, hzy, hzz = center.x, center.y, center.z - drop
					local off = (bx - hzx) * n.x + (by - hzy) * n.y + (bz - hzz) * n.z - NEON_LIFT
					NO:SetUnpacked(bx - n.x * off, by - n.y * off, bz - n.z * off)
					








					local k = fade * NEON_FOOT
					local cr, cg, cb = c[1] * k, c[2] * k, c[3] * k
					local fk = NEON_FILL_LEVEL * NEON_FOOT * fade
					local fr, fg, fb = c[1] * fk, c[2] * fk, c[3] * fk
					local steps = #NEON_STEPS

					render.SetMaterial(NEON_MAT)
					mesh.Begin(MATERIAL_QUADS, NEON_SEG * steps)

					for i = 1, NEON_SEG do
						local p, q = NEON_RING[i], NEON_RING[i % NEON_SEG + 1]

						 
						for st = 1, steps - 1 do
							local s0, s1 = NEON_STEPS[st], NEON_STEPS[st + 1]
							 
							 
							 
							 
							local d0 = nil
							if st > 1 then d0 = margin * s0[1] end
							local d1 = margin * s1[1]

							local ax0, ay0, bx0, by0
							if d0 then
								ax0, ay0, bx0, by0 = p[1] * (hx + d0), p[2] * (hy + d0), q[1] * (hx + d0), q[2] * (hy + d0)
							else
								ax0, ay0, bx0, by0 = p[1] * hx * NEON_EDGE, p[2] * hy * NEON_EDGE, q[1] * hx * NEON_EDGE, q[2] * hy * NEON_EDGE
							end

							local ax1, ay1 = p[1] * (hx + d1), p[2] * (hy + d1)
							local bx1, by1 = q[1] * (hx + d1), q[2] * (hy + d1)
							local l0, l1 = s0[2], s1[2]

							neonVertex(ax0, ay0, cr * l0, cg * l0, cb * l0, 255)
							neonVertex(bx0, by0, cr * l0, cg * l0, cb * l0, 255)
							neonVertex(bx1, by1, cr * l1, cg * l1, cb * l1, 255)
							neonVertex(ax1, ay1, cr * l1, cg * l1, cb * l1, 255)
						end

						 
						local ax, ay = p[1] * hx * NEON_EDGE, p[2] * hy * NEON_EDGE
						local bx, by = q[1] * hx * NEON_EDGE, q[2] * hy * NEON_EDGE

						neonVertex(0, 0, fr, fg, fb, 255)
						neonVertex(0, 0, fr, fg, fb, 255)
						neonVertex(bx, by, fr, fg, fb, 255)
						neonVertex(ax, ay, fr, fg, fb, 255)
					end

					mesh.End()
				end
			end
		end
	end
end)

 
 
 




























local RAINBOW_SPEED = 0.3        
local RAINBOW_STEP = 0.137       
local RAINBOW_SAT = 0.85
local GLIDE_PARTICLE_CD = 0.05   

local SPARK_MAT = Material("sprites/light_glow02_add")
local SPARK_GRAVITY = Vector(0, 0, -320)
local sparkPos = Vector()
local sparkVel = Vector()

 
local function hsv(h, s, v)
	h = (h % 1) * 6

	local i = math.floor(h)
	local f = h - i
	local p, q, u = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))

	if i == 0 then return v, u, p end
	if i == 1 then return q, v, p end
	if i == 2 then return p, v, u end
	if i == 3 then return p, q, v end
	if i == 4 then return u, p, v end

	return v, p, q
end

 
local function wheelsOf(car)
	local now = RealTime()
	local list = car.mrpRainbowWheels

	if list and now < (car.mrpRainbowWheelsAt or 0) then return list end

	list = list or {}
	for i = #list, 1, -1 do list[i] = nil end

	for _, child in ipairs(car:GetChildren()) do
		if IsValid(child) and child:GetClass() == "glide_wheel" then list[#list + 1] = child end
	end

	car.mrpRainbowWheels, car.mrpRainbowWheelsAt = list, now + 2

	return list
end








local function emittingWheel(car, now)
	local due = now + GLIDE_PARTICLE_CD

	for _, w in ipairs(wheelsOf(car)) do
		local cd = IsValid(w) and w.particleCD

		if cd and math.abs(cd - due) < 1e-4 and w.mrpSparkAt ~= now then
			local fs = w.GetForwardSlip and math.abs(w:GetForwardSlip()) * 0.04 or 0
			local ss = w.GetSideSlip and math.abs(w:GetSideSlip()) or 0

			if fs > 0.28 or ss > 0.45 then return w end
		end
	end
end

 
local function twinkle(p)
	p:SetStartAlpha(math.random(110, 255))
	p:SetNextThink(CurTime() + math.Rand(0.04, 0.09))
end

 
local function sparkle(car, h)
	 
	 
	local now = CurTime()
	local w = emittingWheel(car, now)
	if not w then return end

	w.mrpSparkAt = now

	local pos = w:GetPos()
	local maxD = neonDist()
	if EyePos():DistToSqr(pos) > maxD * maxD then return end

	local emitter = T.RainbowSparkEmitter

	if not IsValid(emitter) then
		emitter = ParticleEmitter(pos, false)
		T.RainbowSparkEmitter = emitter
	end

	if not emitter then return end

	emitter:SetPos(pos)

	local up = car:GetUp()
	local radius = w.GetRadius and w:GetRadius() or 12

	sparkPos:Set(up)
	sparkPos:Mul(-(radius - 2))
	sparkPos:Add(pos)

	local cfg = Glide and Glide.Config
	local count = (cfg and cfg.reduceTireParticles) and 1 or 3

	for k = 1, count do
		local p = emitter:Add(SPARK_MAT, sparkPos)

		if p then
			local r, g, b = hsv(h + k * 0.09, 0.6, 1)

			p:SetDieTime(math.Rand(0.6, 1.1))
			p:SetStartAlpha(255)
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(3, 5.5))
			p:SetEndSize(0.5)
			p:SetColor(r * 255, g * 255, b * 255)
			p:SetRoll(math.Rand(0, 6.28))
			p:SetRollDelta(math.Rand(-4, 4))

			sparkVel.x = math.Rand(-70, 70)
			sparkVel.y = math.Rand(-70, 70)
			sparkVel.z = math.Rand(80, 160)

			p:SetVelocity(sparkVel)
			p:SetGravity(SPARK_GRAVITY)
			p:SetAirResistance(25)
			p:SetCollide(true)
			p:SetBounce(0.35)
			p:SetLighting(false)
			p:SetThinkFunction(twinkle)
			p:SetNextThink(CurTime() + math.Rand(0.03, 0.08))
		end
	end
end

 
 
 
 
local function rainbowSmokeColor(car)
	local n = ((car.mrpRainbowN or 0) + 1) % 1000
	car.mrpRainbowN = n

	local h = RealTime() * RAINBOW_SPEED + n * RAINBOW_STEP
	local r, g, b = hsv(h, RAINBOW_SAT, 1)

	local v = car.mrpRainbowVec
	if not v then v = Vector() car.mrpRainbowVec = v end

	v.x, v.y, v.z = r, g, b

	sparkle(car, h)

	return v
end

 
setRainbow = function(ent, on)
	if on then
		 
		local cur = ent.GetTireSmokeColor
		if not cur then return end

		if cur ~= rainbowSmokeColor then
			ent.mrpRainbowPrev = cur
			ent.GetTireSmokeColor = rainbowSmokeColor
		end

		ent.mrpRainbowFn = rainbowSmokeColor
	elseif ent.mrpRainbowFn then
		if ent.GetTireSmokeColor == ent.mrpRainbowFn then ent.GetTireSmokeColor = ent.mrpRainbowPrev end

		ent.mrpRainbowFn, ent.mrpRainbowPrev = nil, nil
	end
end

 
 
 








concommand.Add("mrp_tuning_paint_diag", function()
	local out = { "[mrp_tuning] diagnostic carrosserie (matières v" .. FX_VERSION .. ", maillages v" .. MESH_VERSION .. ")" }
	local function add(s) out[#out + 1] = "  " .. s end

	add("qualité : " .. quality())

	for _, path in ipairs({ CARBON_TEX, CARBON_NORMAL, BRUSHED_TEX, BRUSHED_NORMAL }) do
		add(("texture %s : %s"):format(path, file.Exists("materials/" .. path .. ".vtf", "GAME") and "présente" or "ABSENTE"))
	end

	local missing = {}

	for _, p in ipairs(T.Patterns or {}) do
		if not T.PatternTextureReady(p.id) then missing[#missing + 1] = p.id end
	end

	add(("motifs : %d au catalogue, %d sans texture%s"):format(#(T.Patterns or {}), #missing,
		#missing > 0 and (" (" .. table.concat(missing, " ") .. ")") or ""))

	for model, data in pairs(T.PaintFxMeshes) do
		if data then
			local faces = {}

			for _, g in ipairs(data.groups) do faces[g.face] = (faces[g.face] or 0) + #g.meshes end

			local parts = {}
			for face, n in pairs(faces) do parts[#parts + 1] = face .. "=" .. n end

			add(("maillage %s : %d groupes (%s)"):format(model, #data.groups, table.concat(parts, " ")))
		else
			add("maillage " .. model .. " : REFUSÉ (carrosserie introuvable dans le modèle)")
		end
	end

	for key in pairs(building) do add("en construction : " .. key) end

	local bad = 0

	for key, mat in pairs(T.PaintFxMats) do
		if mat == false then
			bad = bad + 1
			add("matière en échec : " .. key)
		elseif mat:IsError() then
			bad = bad + 1
			add("matière en erreur : " .. key)
		end
	end

	add(("matières : %d créées, %d en échec"):format(table.Count(T.PaintFxMats), bad))

	for _, ent in ents.Iterator() do
		if ent.IsGlideVehicle and (ent.mrpPaintJob or ent:GetNW2String(T.NW_PAINT, "") ~= "") then
			local z = zonesOf(ent)
			local job = ent.mrpPaintJob or {}

			add(("voiture %s [%d] : principale=%s secondaire=%s vitres=%d motif=%s essai=%s"):format(
				ent:GetClass(), ent:EntIndex(), z and z.primary and z.primary.name or "AUCUNE",
				z and z.secondary and z.secondary.name or "-", z and #z.glass or 0,
				job.pattern and job.pattern.pattern or "-", tostring(ent.mrpPaintLive or "-")))
		end
	end

	print(table.concat(out, "\n"))
end)

 
 
 











local WORLD_STEPS = {
	{ "tout (référence)" },
	{ "sans le HUD", "hud" },
	{ "sans la caisse préparée", "wcar" },
	{ "sans la peinture (matière d'usine)", "wpaint" },
	{ "sans motif ni vitres teintées", "wpattern" },
	{ "sans les jantes peintes", "wwheels" },
	{ "sans les néons", "wneon" },
	{ "sans les stickers", "wstickers" },
	{ "sans rien de la préparation", "wall" },
	{ "tout (référence, fin)" },
}

local WORLD_ALL = { "wpaint", "wpattern", "wwheels", "wneon", "wstickers" }
local WORLD_SETTLE, WORLD_MEASURE = 0.5, 2
local WORLD_OVERLAY = "mrp_tuning.bench"

concommand.Add("mrp_tuning_world_bench", function()
	local B = T.Bench

	if B.on then return print("[mrp_tuning] mesure déjà en cours.") end

	 
	local eye = EyePos()
	local cars = {}

	for ent in pairs(tracked) do
		if IsValid(ent) and not ent:IsDormant() then
			cars[#cars + 1] = { ent = ent, d = math.floor(eye:Distance(ent:GetPos())) }
		end
	end

	table.sort(cars, function(a, b) return a.d < b.d end)

	local fpsMax = GetConVar("fps_max")
	local out = {
		("[mrp_tuning] mesure en jeu - %dx%d, fps_max %s, qualité carrosserie %d, %d voiture(s) préparée(s) chargée(s)"):format(
			ScrW(), ScrH(), fpsMax and fpsMax:GetString() or "?", quality(), #cars),
	}

	for i = 1, math.min(#cars, 3) do
		local c = cars[i]

		out[#out + 1] = ("  à %d u. : %s - %s"):format(c.d, c.ent:GetModel() or "?", tostring(c.ent.mrpPaintWord))
	end

	if #cars == 0 then out[#out + 1] = "  aucune voiture préparée chargée : la mesure ne montrera aucun écart." end

	local index, phaseEnd, measuring = 0, 0, false
	local frames, started = 0, 0

	local function finish()
		hook.Remove("Think", "mrp_tuning.WorldBench")
		table.Empty(B.skip)
		if MRP.Overlay then MRP.Overlay.Leave(WORLD_OVERLAY) end
		B.on = nil

		local text = table.concat(out, "\n")

		print(text)
		file.Write("mrp_tuning_bench_monde.txt", text)
		SetClipboardText(text)

		if MRP.Notify then MRP.Notify("Mesure terminée : résultat copié dans le presse-papiers (et en console).", "success") end
	end

	local function nextStep()
		index = index + 1

		local step = WORLD_STEPS[index]
		if not step then return finish() end

		table.Empty(B.skip)
		if MRP.Overlay then MRP.Overlay.Leave(WORLD_OVERLAY) end

		local what = step[2]

		if what == "hud" then
			if MRP.Overlay then MRP.Overlay.Enter(WORLD_OVERLAY) end
		elseif what == "wall" then
			for _, k in ipairs(WORLD_ALL) do B.skip[k] = true end
		elseif what then
			B.skip[what] = true
		end

		measuring = false
		phaseEnd = SysTime() + WORLD_SETTLE
	end

	B.on = true
	nextStep()

	if MRP.Notify then MRP.Notify("Mesure en cours (25 s) : ne bougez pas, caméra fixe.", "info") end

	hook.Add("Think", "mrp_tuning.WorldBench", function()
		local now = SysTime()

		if measuring then frames = frames + 1 end
		if now < phaseEnd then return end

		if not measuring then
			measuring, frames, started = true, 0, now
			phaseEnd = now + WORLD_MEASURE

			return
		end

		local ms = (now - started) / math.max(frames, 1) * 1000

		out[#out + 1] = ("  %-36s %6.1f ips  %6.2f ms/image"):format(WORLD_STEPS[index][1], 1000 / ms, ms)

		nextStep()
	end)
end)








local ZONE_VERSION = 3

if T.PaintZoneVersion ~= ZONE_VERSION then
	T.PaintZoneVersion = ZONE_VERSION

	for model in pairs(T.PaintZoneByModel) do
		T.PaintZoneInfo[model] = nil
		if T.PaintFxMeshes then T.PaintFxMeshes[model] = nil end
		if T.StickerGeo then T.StickerGeo[model] = nil end
	end

	T.PaintWheelInfo = {}
end

