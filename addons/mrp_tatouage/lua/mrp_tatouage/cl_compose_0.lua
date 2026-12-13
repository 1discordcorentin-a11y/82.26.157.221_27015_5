-- oink.industries
-- lua source: addons/mrp_tatouage/lua/mrp_tatouage/cl_compose.lua



























local T = MRP_Tat

 
 
 

local TEXTURES = { "$basetexture", "$bumpmap", "$phongexponenttexture", "$lightwarptexture", "$detail", "$envmapmask" }
local NUMBERS = { "$phong", "$phongexponent", "$phongboost", "$phongalbedotint", "$basemapalphaphongmask",
	"$rimlight", "$rimlightexponent", "$rimlightboost", "$detailscale", "$detailblendfactor", "$detailblendmode",
	"$alphatestreference" }
local VECTORS = { "$phongfresnelranges", "$phongtint", "$color2" }
local FLAGS = { ["$alphatest"] = 256, ["$nocull"] = 8192, ["$translucent"] = 2097152, ["$halflambert"] = 134217728 }

 
local function baseParams(base)
	local kv = {}

	for _, key in ipairs(TEXTURES) do
		local defined = base:GetString(key)
		local tex = defined and defined ~= "" and base:GetTexture(key)

		if tex and not tex:IsError() and tex:GetName() ~= "error" then kv[key] = (tex:GetName():gsub("\\", "/")) end
	end

	for _, key in ipairs(NUMBERS) do
		local v = base:GetFloat(key)
		if v and v ~= 0 then kv[key] = v end
	end

	for _, key in ipairs(VECTORS) do
		local v = base:GetVector(key)
		if v and (v.x ~= 0 or v.y ~= 0 or v.z ~= 0) then kv[key] = ("[%f %f %f]"):format(v.x, v.y, v.z) end
	end

	local flags = base:GetInt("$flags") or 0

	for key, flag in pairs(FLAGS) do
		if bit.band(flags, flag) ~= 0 then kv[key] = 1 end
	end

	return kv
end

local origMat = CreateMaterial("mrp_tat_orig", "UnlitGeneric",
	{ ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
local inkMat = CreateMaterial("mrp_tat_ink", "UnlitGeneric",
	{ ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1 })

local INK_ALPHA = 238    

local function target(name, w, h)
	return GetRenderTargetEx(name, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 2, IMAGE_FORMAT_RGBA8888)
end













local S = T.ComposeState

if not S then
	S = { pools = {}, made = {}, comps = {}, dirty = {}, refresh = {} }
	T.ComposeState = S

	for _, ply in player.Iterator() do ply.mrpTatKey = nil end
end

local pools, made, comps, dirty, refresh = S.pools, S.made, S.comps, S.dirty, S.refresh

local function poolSize(w, h)
	local area = w * h
	if area <= 512 * 512 then return 64 end
	if area <= 1024 * 1024 then return 32 end
	return 12
end

local function takeSlot(name, key, w, h)
	pools[key] = pools[key] or {}
	local pool = pools[key]
	local best, bestT

	for i = 1, poolSize(w, h) do
		local s = pool[i]

		if not s then
			pool[i] = { rt = target(("mrp_tat2_%s_%d"):format(key, i), w, h) }
			best = i
			break
		end

		if not bestT or s.used < bestT then best, bestT = i, s.used end
	end

	local s = pool[best]

	 
	if s.name then made[s.name], comps[s.name], dirty[s.name], refresh[s.name] = nil, nil, nil, nil end

	s.name, s.used = name, RealTime()

	return s
end

local designTex = {}

local function designTexture(id)
	local t = designTex[id]
	if t then return t end

	local path = T.DesignDir .. (T.DesignImage(id) or id) .. ".png"
	if not file.Exists("materials/" .. path, "GAME") then return nil end

	local m = Material(path, "smooth mips")
	t = m and not m:IsError() and m:GetTexture("$basetexture")
	if not t or t:IsError() then return nil end

	designTex[id] = t

	return t
end

T.DesignTexture = designTexture

 
 
 

local function quad(mat, w, h)
	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_QUADS, 1)
	mesh.Position(Vector(0, 0, 0)) mesh.TexCoord(0, 0, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
	mesh.Position(Vector(w, 0, 0)) mesh.TexCoord(0, 1, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
	mesh.Position(Vector(w, h, 0)) mesh.TexCoord(0, 1, 1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
	mesh.Position(Vector(0, h, 0)) mesh.TexCoord(0, 0, 1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
	mesh.End()
end

local MAX_TRIS = 10000    

local function triangles(tris, w, h, alpha)
	local n = 0

	while n < #tris do
		local count = math.min(#tris - n, MAX_TRIS)

		mesh.Begin(MATERIAL_TRIANGLES, count)

		for k = n + 1, n + count do
			local t = tris[k]
			local x1, y1, x2, y2, x3, y3 = t[1] * w, t[2] * h, t[5] * w, t[6] * h, t[9] * w, t[10] * h
			local s1, t1, s2, t2, s3, t3 = t[3], t[4], t[7], t[8], t[11], t[12]

			 
			 
			if (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1) < 0 then
				x2, y2, s2, t2, x3, y3, s3, t3 = x3, y3, s3, t3, x2, y2, s2, t2
			end

			mesh.Position(Vector(x1, y1, 0)) mesh.TexCoord(0, s1, t1) mesh.Color(255, 255, 255, alpha) mesh.AdvanceVertex()
			mesh.Position(Vector(x2, y2, 0)) mesh.TexCoord(0, s2, t2) mesh.Color(255, 255, 255, alpha) mesh.AdvanceVertex()
			mesh.Position(Vector(x3, y3, 0)) mesh.TexCoord(0, s3, t3) mesh.Color(255, 255, 255, alpha) mesh.AdvanceVertex()
		end

		mesh.End()
		n = n + count
	end
end

local function paint(c)
	render.PushRenderTarget(c.slot.rt)

	local ok, err = pcall(function()
		render.Clear(0, 0, 0, 255)
		cam.Start2D()

		 
		render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
		origMat:SetTexture("$basetexture", c.base)
		quad(origMat, c.w, c.h)

		 
		render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
			BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)

		for _, layer in ipairs(c.layers) do
			inkMat:SetTexture("$basetexture", layer.tex)
			render.SetMaterial(inkMat)
			triangles(layer.tris, c.w, c.h, layer.alpha or INK_ALPHA)
		end

		cam.End2D()
	end)

	render.OverrideBlend(false)
	render.PopRenderTarget()

	if not ok then ErrorNoHalt("[mrp_tatouage] peinture : " .. tostring(err) .. "\n") end
end










local REFRESH_PER_FRAME = 3

hook.Add("PreRender", "MRP_Tat.Paint", function()
	if next(dirty) then
		for name in pairs(dirty) do
			local c = comps[name]
			if c then paint(c) end
			dirty[name] = nil
			refresh[name] = nil
		end
	end

	if not next(refresh) then return end

	local n = 0

	for name in pairs(refresh) do
		local c = comps[name]
		refresh[name] = nil

		if c then
			paint(c)
			n = n + 1
			if n >= REFRESH_PER_FRAME then break end
		end
	end
end)

local function repaintAll()
	for name in pairs(comps) do refresh[name] = true end
end

hook.Add("OnScreenSizeChanged", "MRP_Tat.Paint", repaintAll)
timer.Create("MRP_Tat.Repaint", 20, 0, repaintAll)

 
 
 

local projCache = {}

local function zoneKey(z)
	return ("%s|%s|%.3f|%.1f|%.2f|%.1f|%.2f|%.2f|%s|%.2f|%.2f"):format(z.id, z.bone, z.along or 0.5,
		z.around or 0, z.size or 4, z.rot or 0, z.up or 0, z.side or 0, z.flip and "m" or "", z.sw or 1, z.sh or 1)
end

local projCount = 0

local function projection(bind, body, z)
	local key = bind.model .. "#" .. body .. "#" .. zoneKey(z)
	local p = projCache[key]

	if not p then
		 
		if projCount > 600 then
			projCache, projCount = {}, 0
		end

		p = T.ProjectZone(bind, z)
		projCache[key] = p
		projCount = projCount + 1
	end

	return p
end

local function isSkin(name)
	name = string.lower(name or "")

	return name:find("mrp_peau_", 1, true) ~= nil or name:find("facemap", 1, true) ~= nil
end

local function normName(s)
	return string.lower((s or ""):gsub("\\", "/"))
end

 
 
 
 
function T.SlotSub(ent, idx)
	local own = ent.mrpTatSkin and ent.mrpTatSkin[idx]
	if own then return own end

	return ent:GetSubMaterial(idx) or ""
end

 
 
 
 
 
 
 
function T.Compose(ent, list, live)
	local body = T.BodyMask(ent)
	local bind = T.Bind(ent, body)
	if not bind then return nil end

	 
	 
	 
	local slotOf = {}
	for k, m in ipairs(ent:GetMaterials()) do
		local n = normName(m)
		slotOf[n] = k - 1
		slotOf[n:match("([^/]+)$") or n] = k - 1
	end

	local perSlot = {}

	for _, t in ipairs(list) do
		local z = T.ItemZone(bind, t)
		local tex = designTexture(t.design)

		if z and tex then
			for meshIdx, tris in pairs(projection(bind, body, z)) do
				local m = bind.meshes[meshIdx]
				local mn = m and normName(m.material)
				local idx = mn and isSkin(mn) and (slotOf[mn] or slotOf[mn:match("([^/]+)$") or mn])

				 
				 
				 
				 
				local sub = idx and T.SlotSub(ent, idx) or ""
				local ours = idx and ent.mrpTatSubs and ent.mrpTatSubs[idx]
				local tone = sub ~= "" and sub:sub(1, 1) ~= "!" and isSkin(sub)

				if idx and (sub == "" or ours or tone or sub:sub(1, 8) == "!mrptat_") then
					local s = perSlot[idx]

					if not s then
						s = { path = tone and sub or ent:GetMaterials()[idx + 1], layers = {}, sig = {} }
						perSlot[idx] = s
					end

					 
					local op = math.Clamp(tonumber(t.op) or 100, 10, 100)

					s.layers[#s.layers + 1] = { tex = tex, tris = tris, alpha = math.Round(INK_ALPHA * op / 100) }
					s.sig[#s.sig + 1] = t.design .. "@" .. zoneKey(z) .. "@" .. op
				end
			end
		end
	end

	local out = {}

	for idx, s in pairs(perSlot) do
		 
		 
		local over = hook.Run("MRP_Tat.FaceTexture", ent, s.path)
		if not istable(over) or not over.base then over = nil end
		local name = live and ("mrptat_" .. live .. "_" .. idx)
			or ("mrptat_" .. util.CRC(bind.model .. "#" .. body .. "#" .. idx .. "#" .. s.path .. "#"
				.. table.concat(s.sig, ",") .. (over and ("#" .. tostring(over.key)) or "")))

		local c = live and made[name] and comps[name]

		if c then
			 
			local base = Material(s.path)
			local tex = over and over.base or base and not base:IsError() and base:GetTexture("$basetexture")

			if tex and not tex:IsError() and tex:Width() == c.w and tex:Height() == c.h then
				c.base, c.layers = tex, s.layers
				c.slot.used = RealTime()
				dirty[name] = true
			else
				made[name], comps[name] = nil, nil
			end
		end

		if made[name] == nil then
			local base = Material(s.path)
			local tex = over and over.base or base and not base:IsError() and base:GetTexture("$basetexture")

			if tex and not tex:IsError() then
				local w, h = math.Clamp(tex:Width(), 16, 2048), math.Clamp(tex:Height(), 16, 2048)
				local key = w .. "x" .. h
				local slot = takeSlot(name, key, w, h)

				comps[name] = { slot = slot, w = w, h = h, base = tex, layers = s.layers }
				dirty[name] = true

				local kv = baseParams(base)
				kv["$basetexture"] = slot.rt:GetName()

				local mat = CreateMaterial(name, "VertexLitGeneric", kv)
				mat:SetTexture("$basetexture", slot.rt)
				if over and over.bump then mat:SetTexture("$bumpmap", over.bump) end

				 
				 
				local defined = base:GetString("$color2")
				if defined and defined ~= "" then mat:SetVector("$color2", base:GetVector("$color2")) end

				made[name] = true
			end
		elseif comps[name] then
			comps[name].slot.used = RealTime()
		end

		if made[name] then out[idx] = "!" .. name end
	end

	return out
end

 
function T.ItemVisible(ent, it)
	local body = T.BodyMask(ent)
	local bind = T.Bind(ent, body)
	local z = bind and T.ItemZone(bind, it)
	if not z then return false end

	for meshIdx in pairs(projection(bind, body, z)) do
		local m = bind.meshes[meshIdx]

		if m and isSkin(normName(m.material)) then return true end
	end

	return false
end

local MAX_SUB = 31    

local function isOurs(name)
	name = name or ""

	return name:sub(1, 8) == "!mrptat_" or name:sub(1, 7) == "mrptat_"
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function T.ApplySubs(ent, subs)
	local mine = ent.mrpTatSubs or {}
	local prev = ent.mrpTatPrev or {}
	local swap = {}

	for idx in pairs(mine) do
		if not subs[idx] then
			if idx <= MAX_SUB then
				local cur = T.SlotSub(ent, idx)
				ent:SetSubMaterial(idx, isOurs(cur) and (prev[idx] or "") or cur)
			end
			prev[idx] = nil
		end
	end

	for idx, name in pairs(subs) do
		if idx > MAX_SUB then
			 
			 
			 
			local path = ent:GetMaterials()[idx + 1]
			if path then swap[#swap + 1] = { mat = Material(path), tat = Material(name) } end
		else
			if not mine[idx] then
				local cur = T.SlotSub(ent, idx)
				prev[idx] = isOurs(cur) and "" or cur
			end

			 
			ent:SetSubMaterial(idx, name)
		end
	end

	ent.mrpTatSubs = subs
	ent.mrpTatPrev = prev
	ent.mrpTatSwap = swap[1] and swap or nil
end









local swapped

function T.SwapEnd()
	if not swapped then return end

	for _, s in ipairs(swapped) do
		if s.orig then s.mat:SetTexture("$basetexture", s.orig) end
		s.orig = nil
	end

	swapped = nil
end

function T.SwapBegin(ent)
	T.SwapEnd()

	local list = IsValid(ent) and ent.mrpTatSwap
	if not list then return end

	for _, s in ipairs(list) do
		local tex = s.tat:GetTexture("$basetexture")

		if tex and not tex:IsError() then
			s.orig = s.mat:GetTexture("$basetexture")
			s.mat:SetTexture("$basetexture", tex)
		end
	end

	swapped = list
end









hook.Remove("PrePlayerDraw", "MRP_Tat.Swap")

local function wrapGamemode()
	local gm = GAMEMODE
	if not gm or gm.mrpTatSwap then return end

	local orig = gm.PrePlayerDraw
	gm.mrpTatSwap = true

	function gm:PrePlayerDraw(ply, flags)
		local r = orig and orig(self, ply, flags)

		if r == true then T.SwapEnd() else T.SwapBegin(ply) end

		return r
	end
end

if GAMEMODE then wrapGamemode() end
hook.Add("PostGamemodeLoaded", "MRP_Tat.Swap", wrapGamemode)

 
hook.Add("PostPlayerDraw", "MRP_Tat.Swap", function() T.SwapEnd() end)
hook.Add("MRP.RagdollDraw", "MRP_Tat.Swap", function(rag) T.SwapBegin(rag) end)
hook.Add("MRP.RagdollPostDraw", "MRP_Tat.Swap", function() T.SwapEnd() end)
hook.Add("PostDrawOpaqueRenderables", "MRP_Tat.Swap", function() T.SwapEnd() end)
hook.Add("PostDrawTranslucentRenderables", "MRP_Tat.Swap", function() T.SwapEnd() end)
 
hook.Add("PreDrawHUD", "MRP_Tat.Swap", function() T.SwapEnd() end)
hook.Add("PostRender", "MRP_Tat.Swap", function() T.SwapEnd() end)

 
 
 

local nextScan = 0
local BUDGET = 2

 
 
local function subsKey(ply)
	local t = {}

	for i = 0, 31 do t[#t + 1] = ply:GetSubMaterial(i) end

	return util.CRC(table.concat(t, ","))
end    

hook.Add("Think", "MRP_Tat.Round", function()
	local now = RealTime()
	if now < nextScan then return end
	nextScan = now + 0.5

	local lp = LocalPlayer()
	if not IsValid(lp) or not T.WornText then return end

	local range = T.Distance() ^ 2
	local origin = lp:GetPos()
	local budget = BUDGET

	for _, ply in player.Iterator() do
		local text = T.WornText(ply)
		local near = ply == lp or ply:GetPos():DistToSqr(origin) <= range

		if text ~= "" and near and not ply:IsDormant() then
			 
			local key = ply:GetModel() .. "#" .. T.BodyMask(ply) .. "#" .. subsKey(ply) .. "#" .. text
				.. "#" .. tostring(hook.Run("MRP_Tat.KeyExtra", ply) or "")

			if ply.mrpTatKey ~= key then
				if budget > 0 then
					budget = budget - 1

					local subs = T.Compose(ply, T.ParseItems(text))

					if subs then
						ply.mrpTatKey = key
						T.ApplySubs(ply, subs)
					end
				end
			else
				 
				T.ApplySubs(ply, ply.mrpTatSubs or {})
			end
		elseif ply.mrpTatSubs and next(ply.mrpTatSubs) then
			T.ApplySubs(ply, {})
			ply.mrpTatKey = nil
		end
	end
end)

 
 
 
 
 
 
 
hook.Add("MRP.RagdollAppear", "MRP_Tat", function(rag, ply)
	if not ply.mrpTatSubs then return end
	if rag:GetModel() ~= ply:GetModel() or T.BodyMask(rag) ~= T.BodyMask(ply) then return end

	for idx, name in pairs(ply.mrpTatSubs) do
		if idx <= MAX_SUB then rag:SetSubMaterial(idx, name) end
	end

	rag.mrpTatSwap = ply.mrpTatSwap
end)

