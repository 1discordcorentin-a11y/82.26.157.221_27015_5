-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_hints.lua






















































MRP.Hints = MRP.Hints or {}

local H = MRP.Hints

 
 
H.Sets = H.Sets or {}            
H.Providers = H.Providers or {}  

local Sets, Providers = H.Sets, H.Providers

local REFRESH = 0.25             
local MAX_ITEMS = 6              

local function style() return MRP.HintStyle or {} end
local function SH(n) return MRP.SH and MRP.SH(n) or MRP.S(n) end

local function opt(key, fallback)
	if not MRP.Settings then return fallback end
	local v = MRP.Settings.Get("mrp_core", key)
	if v == nil then return fallback end
	return v
end

local dirty = true
local function touch() dirty = true end

 
 
 

local cvHints = GetConVar("mrp_hints") or CreateClientConVar("mrp_hints", "1", true, false,
	"Indications de touches en bas de l'écran (1 : affichées, 0 : coupées)", 0, 1)

if MRP.Keys and MRP.Keys.Option then
	MRP.Keys.Option({
		id = "hints",
		group = "Général",
		label = "Indications de touches à l'écran",
		help = "Une rangée discrète en bas de l'écran rappelle les touches de l'outil en main et de ce que vous visez.",
		convar = "mrp_hints",
		default = 1,
		order = 1,
	})
end

 
function H.Enabled()
	return cvHints:GetBool() and opt("hints_on", true) == true
end

 
 
 

local function validList(list)
	return istable(list) and #list > 0
end

 
 
 
 
function H.Set(id, list, opts)
	if not isstring(id) then return end
	if not validList(list) then return H.Clear(id) end

	opts = opts or {}

	local old = Sets[id]
	local now = RealTime()

	Sets[id] = {
		list = list,
		opts = opts,
		 
		at = (old and old.list == list) and old.at or now,
		untilT = isnumber(opts.ttl) and opts.ttl > 0 and (now + opts.ttl) or nil,
	}

	if old == nil or old.list ~= list then touch() end
end

 
function H.Clear(id)
	if Sets[id] then
		Sets[id] = nil
		touch()
	end
end

 
function H.Provide(id, fn, opts)
	if not isstring(id) or not isfunction(fn) then return end

	local old = Providers[id]

	Providers[id] = { fn = fn, opts = opts or {}, at = old and old.at or 0, sig = old and old.sig, list = old and old.list }
	touch()
end

function H.Unprovide(id)
	if Providers[id] then
		Providers[id] = nil
		touch()
	end
end

 
 
 

 
 
local NONE = "\1"

function H.KeyName(e)
	local K = MRP.Keys
	if not K then return nil end

	if isstring(e.keyText) and e.keyText ~= "" then
		return K.Fill and K.Fill(e.keyText) or e.keyText
	end

	local key = e.key

	if isnumber(key) then
		if key <= 0 then return nil end
		return K.Name(key, true)
	end

	if isstring(key) and string.sub(key, 1, 1) == "@" then
		 
		local id = string.sub(key, 2)
		if K.Get(id) <= 0 then return nil end
		return K.Of(id)
	end

	local bind = isstring(key) and key or e.bind

	if isstring(bind) and bind ~= "" then
		 
		local name = K.Bind(bind, NONE)
		if name == NONE then return nil end
		return name
	end
end

 
 
 

 
H.Provide("arme", function(ply)
	if opt("hints_weapon", true) ~= true then return nil end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return nil end

	local h = wep.MRPHints
	if isfunction(h) then h = h(wep, ply) end

	return validList(h) and h or nil
end)

 
local worldEntry = { bind = "+use", text = "" }
local worldList = { worldEntry }

H.Provide("monde", function()
	if opt("hints_world", true) ~= true then return nil end

	local W = MRP.World
	if not W or not W.Hovered then return nil end

	local ent, act = W.Hovered()
	if not ent or not istable(act) or not isstring(act.label) or act.label == "" then return nil end
	if W.ActionEnabled and not W.ActionEnabled(act, ent) then return nil end

	worldEntry.text = act.label
	return worldList
end)

 
 
 

 
 
local function signature(list)
	local parts = {}
	for i, e in ipairs(list) do
		parts[i] = tostring(e.bind or e.keyText or e.key or "") .. "=" .. tostring(e.text or "")
	end
	return table.concat(parts, "\1")
end

local broken = {}

local function evalProviders(ply)
	local now = RealTime()

	for id, p in pairs(Providers) do
		if not broken[id] then
			local ok, list = pcall(p.fn, ply)

			if not ok then
				broken[id] = true
				ErrorNoHalt("[mrp_core] indications « " .. id .. " » : " .. tostring(list) .. "\n")
				list = nil
			end

			if not validList(list) then list = nil end

			local sig = list and signature(list) or nil

			if sig ~= p.sig then
				p.sig = sig
				p.at = now
				dirty = true
			end

			p.list = list
		end
	end
end

 
 
local offCache, offSrc = {}, false

local function cutByStaff(id)
	local src = opt("indications_coupees", nil)

	if src ~= offSrc then
		offSrc, offCache = src, {}
		for _, r in ipairs(istable(src) and src or {}) do
			local part = isstring(r.key) and string.Trim(r.key) or ""
			if part ~= "" and r.coupee ~= false then offCache[#offCache + 1] = part end
		end
	end

	for _, pre in ipairs(offCache) do
		if string.sub(id, 1, #pre) == pre then return true end
	end

	return false
end

local function inVehicle(ply)
	if ply:InVehicle() then return true end
	local g = ply.GlideGetVehicle and ply:GlideGetVehicle()
	return IsValid(g)
end

local merged = {}                
local sources = {}

local function rebuild(ply)
	local now = RealTime()
	local vehicle = inVehicle(ply)

	for k in pairs(sources) do sources[k] = nil end

	for id, s in pairs(Sets) do
		if s.untilT and now > s.untilT then
			Sets[id] = nil
		elseif (not vehicle or s.opts.vehicle) and not cutByStaff(id) then
			sources[#sources + 1] = { id = id, list = s.list, pri = tonumber(s.opts.priority) or 0, at = s.at }
		end
	end

	for id, p in pairs(Providers) do
		if p.list and (not vehicle or p.opts.vehicle) and not cutByStaff(id) then
			sources[#sources + 1] = { id = id, list = p.list, pri = tonumber(p.opts.priority) or 0, at = p.at }
		end
	end

	table.sort(sources, function(a, b)
		if a.pri ~= b.pri then return a.pri > b.pri end
		if a.at ~= b.at then return a.at > b.at end
		return a.id < b.id
	end)

	local max = math.Clamp(math.floor(tonumber(opt("hints_max", 4)) or 4), 1, MAX_ITEMS)
	local seen, out = {}, {}

	for _, src in ipairs(sources) do
		for _, e in ipairs(src.list) do
			if #out >= max then break end

			local text = istable(e) and e.text
			local name = istable(e) and H.KeyName(e)

			if isstring(text) and text ~= "" and isstring(name) and name ~= "" and not seen[name] then
				seen[name] = true
				out[#out + 1] = { name = name, text = text, uid = name .. "\1" .. text, src = src.id }
			end
		end

		if #out >= max then break end
	end

	merged = out
	dirty = false
end

 
function H.Current() return merged end

 
 
 

local function hidden(ply)
	if not ply:Alive() then return true end
	if vgui.CursorVisible() or gui.IsGameUIVisible() then return true end
	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return true end
	if MRP_HUD and MRP_HUD.IsBlackout and MRP_HUD.IsBlackout() then return true end
	if MRP.Keys and MRP.Keys.IsCapturing and MRP.Keys.IsCapturing() then return true end
	if hook.Run("HUDShouldDraw", "MRPHints") == false then return true end
	return false
end

 
 
 

local shown = {}                 
local vis = 0                    
local fontKey, fontText, fontScale

local function fonts()
	local s = math.Clamp(tonumber(opt("hints_scale", 1)) or 1, 0.8, 1.4)

	if s ~= fontScale or not fontText then
		local st, hud = style(), MRP.HudScale or 1
		fontScale = s
		fontText = MRP.FontCustom(math.Round((st.Font or 12.5) * hud * s), "medium", { face = "text", hud = true })
		fontKey = MRP.FontCustom(math.Round((st.KeyFont or 12) * hud * s), "semibold", { face = "text", hud = true })
		for _, it in ipairs(shown) do it.w = nil end
	end

	return fontKey, fontText, s
end

local function ease(t) return 1 - (1 - t) ^ 3 end

local function measure(it, kf, tf, s)
	if it.w then return it.w end

	local st = style()
	local padX = SH((st.KeyPadX or 5.5) * s)
	it.kw = math.max(SH((st.KeyMin or 17) * s), MRP.TextWidth(it.name, kf) + padX * 2)
	it.tw = MRP.TextWidth(it.text, tf)
	it.w = it.kw + SH((st.TextGap or 5) * s) + it.tw

	return it.w
end

 
 
 
local function sync()
	local byUid = {}
	for i, it in ipairs(shown) do it.oldIndex = i byUid[it.uid] = it end

	local row = {}
	local keep = {}
	local kf, tf, s = fonts()
	local st = style()
	local gap = SH((st.ItemGap or 13) * s)
	local maxW = ScrW() * (st.MaxWidth or 0.42)
	local total = 0

	for _, m in ipairs(merged) do
		local it = byUid[m.uid] or { name = m.name, text = m.text, uid = m.uid, a = 0 }
		it.src = m.src
		local w = measure(it, kf, tf, s) + (#row > 0 and gap or 0)

		 
		if #row > 0 and total + w > maxW then break end

		total = total + w
		it.on = true
		keep[it] = true
		row[#row + 1] = it
	end

	for _, it in ipairs(shown) do
		if not keep[it] and it.a > 0.01 then
			it.on = false
			table.insert(row, math.min(it.oldIndex, #row + 1), it)
		end
	end

	shown = row
end

local function paintRow(alphaMul)
	local St = MRP.Sticker
	local st = style()
	local kf, tf, s = fonts()
	local kh = SH((st.KeyH or 17) * s)
	local gap = SH((st.ItemGap or 13) * s)
	local textGap = SH((st.TextGap or 5) * s)

	 
	local total, count = 0, 0

	for _, it in ipairs(shown) do
		local w = measure(it, kf, tf, s)
		local e = ease(it.a)

		total = total + (w + (count > 0 and gap or 0)) * e
		count = count + 1
	end

	if count == 0 then return end

	local pos = opt("hints_pos", "bas_centre")
	local x, y

	if pos == "bas_droite" then
		local right = ScrW() - SH(st.MarginX or 28)
		local bottom
		local ar = MRP_HUD and MRP_HUD.AmmoRect

		if ar and ar.visible and ar.h > 0 then
			bottom = ar.y - SH(MRP.Space.SM)
		elseif MRP.World and MRP.World.StackBottom then
			bottom = MRP.World.StackBottom()
		else
			bottom = ScrH() - SH(28)
		end

		x, y = right - total, bottom - kh
	else
		x = (ScrW() - total) / 2
		y = MRP.World and MRP.World.UnderReticle and MRP.World.UnderReticle("mrp_core.hints", kh, 95)
			or (ScrH() - SH(28) - kh)
	end

	local cy = y + kh / 2
	local textCol = MRP.Color.OverlayText
	local rise = SH(st.Rise or 4)

	for _, it in ipairs(shown) do
		local e = ease(it.a)
		local a = it.a * alphaMul

		if a > 0.01 then
			local dy = (1 - e) * rise

			if St and St.Pill then
				St.Pill(x, y + dy, it.kw, kh, MRP.Color.OverlayBg, a)
			else
				MRP.Draw.RoundedBox(x, y + dy, it.kw, kh, kh / 2, MRP.Fade(MRP.Color.OverlayBg, a))
			end

			MRP.Draw.Text(it.name, kf, math.Round(x + it.kw / 2), math.Round(cy + dy),
				MRP.Fade(textCol, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			if St and St.Text then
				St.Text(it.text, tf, x + it.kw + textGap, cy + dy, MRP.Fade(textCol, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			else
				MRP.Draw.Text(it.text, tf, math.Round(x + it.kw + textGap), math.Round(cy + dy),
					MRP.Fade(textCol, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		x = x + (it.w + gap) * e
	end
end

local nextEval = 0

local function think(ply)
	local now = RealTime()

	if now >= nextEval then
		nextEval = now + REFRESH
		evalProviders(ply)
		dirty = true    
	end

	if dirty then
		rebuild(ply)
		sync()
	end
end

hook.Add("HUDPaint", "MRP.Hints", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not MRP.Draw or not MRP.Keys then return end

	if not H.Enabled() then
		vis = 0
		return
	end

	think(ply)

	local st = style()
	local speed = 3 / math.max(st.Fade or 0.15, 0.01)    

	vis = MRP.Approach(vis, hidden(ply) and 0 or 1, speed)

	local any = false
	for i = #shown, 1, -1 do
		local it = shown[i]
		it.a = MRP.Approach(it.a, it.on and 1 or 0, speed)
		if not it.on and it.a <= 0.01 then
			table.remove(shown, i)
		else
			any = true
		end
	end

	if not any or vis <= 0.01 then return end

	local alpha = vis * math.Clamp(tonumber(opt("hints_alpha", 0.85)) or 0.85, 0.2, 1)

	if MRP.Draw.Screen then
		MRP.Draw.Screen(paintRow, alpha)
	else
		paintRow(alpha)
	end
end)

 
 
function H.ShowsSource(id)
	if vis <= 0.5 then return false end
	for _, it in ipairs(shown) do
		if it.on and it.src == id and it.a > 0.5 then return true end
	end
	return false
end

 
function H.Refresh()
	for _, it in ipairs(shown) do it.w = nil end
	touch()
end

 
 
 

net.Receive("MRP.Hints", function()
	local id = net.ReadString()
	local n = net.ReadUInt(3)

	if n == 0 then return H.Clear(id) end

	local ttl = net.ReadFloat()
	local priority = net.ReadInt(8)
	local vehicle = net.ReadBool()
	local list = {}

	for i = 1, n do
		local kind = net.ReadUInt(2)    
		local key = net.ReadString()
		local text = net.ReadString()
		local e = { text = text }

		if kind == 1 then e.key = key elseif kind == 2 then e.keyText = key else e.bind = key end

		list[i] = e
	end

	H.Set(id, list, { ttl = ttl > 0 and ttl or nil, priority = priority, vehicle = vehicle })
end)

