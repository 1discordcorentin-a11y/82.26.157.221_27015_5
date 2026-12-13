-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_fx.lua
























local Fx = MRP.Fx

local reduitVar = CreateClientConVar("mrp_fx_reduit", "0", true, false,
	"Effets des métiers réduits : moins de particules, pas de secousse", 0, 1)

 
function Fx.Reduit() return reduitVar:GetBool() end

local function S(n) return MRP.S(n) end
local function ST() return MRP.FxStyle end

 
local function pop(age, strength)
	if age < 0 or age > 0.6 then return 1 end
	return 1 + strength * math.exp(-age * 9) * math.cos(age * 26)
end
Fx.Pop = pop

local function scaled(cx, cy, sx, sy, rot, fn)
	local m = Matrix()
	m:Translate(Vector(cx, cy, 0))
	if rot and rot ~= 0 then m:Rotate(Angle(0, rot, 0)) end
	m:Scale(Vector(sx, sy or sx, 1))
	m:Translate(Vector(-cx, -cy, 0))
	cam.PushModelMatrix(m, true)
	local ok, err = pcall(fn)
	cam.PopModelMatrix()
	if not ok then ErrorNoHalt("[mrp_core] MRP.Fx : " .. tostring(err) .. "\n") end
end








local URL_CANAUX = 3
local urlChans, urlPending = {}, {}

local function urlOpen(file)
	urlChans[file] = urlChans[file] or {}
	if urlPending[file] or #urlChans[file] >= URL_CANAUX then return end
	urlPending[file] = true
	 
	sound.PlayURL(ST().SonsURL .. file, "noplay noblock", function(c)
		urlPending[file] = nil
		if not IsValid(c) then return end
		table.insert(urlChans[file], c)
		urlOpen(file)
	end)
end

function Fx.PrechargerSons()
	for _, st in pairs(ST()) do
		if istable(st) then
			for _, v in pairs(st) do
				if istable(v) and isstring(v.url) then urlOpen(v.url) end
			end
		end
	end
end
hook.Add("InitPostEntity", "MRP.Fx.Sons", function() Fx.PrechargerSons() end)
if IsValid(LocalPlayer()) then Fx.PrechargerSons() end

local function urlPlay(def, pitch)
	local list = urlChans[def.url]
	if not list then return urlOpen(def.url) end
	for _, c in ipairs(list) do
		if IsValid(c) and c:GetState() ~= GMOD_CHANNEL_PLAYING and pcall(c.SetTime, c, 0) then
			c:SetVolume(math.Clamp(tonumber(def.vol) or 0.5, 0, 1))
			c:SetPlaybackRate((pitch or 100) / 100)
			c:Play()
			return
		end
	end
	urlOpen(def.url)
end

local function sound(path, pitch)
	if istable(path) and isstring(path.url) then return urlPlay(path, pitch) end
	if not isstring(path) or path == "" then return end
	local ply = LocalPlayer()
	if pitch and IsValid(ply) then
		ply:EmitSound(path, 75, pitch, 0.6, CHAN_STATIC)
	else
		surface.PlaySound(path)
	end
end

 
 
 

local layers = {}

local function addLayer(id, draw)
	if id then
		for i = #layers, 1, -1 do
			if layers[i].id == id then table.remove(layers, i) end
		end
	end
	layers[#layers + 1] = { id = id, draw = draw }
end













local WORLD = { floats = true }
local hudVar = GetConVar("cl_drawhud")

local function drawLayers(world, now, dt)
	for i = #layers, 1, -1 do
		local l = layers[i]
		if (WORLD[l.id] == true) == world then
			local ok, alive = pcall(l.draw, now, dt)
			surface.SetAlphaMultiplier(1)
			if not ok then
				ErrorNoHalt("[mrp_core] MRP.Fx : " .. tostring(alive) .. "\n")
				table.remove(layers, i)
			elseif not alive then
				table.remove(layers, i)
			end
		end
	end
end

local last = { [true] = RealTime(), [false] = RealTime() }

local function step(world)
	local now = RealTime()
	local dt = math.min(now - last[world], 0.05)
	last[world] = now
	 
	MRP.Draw.Screen(drawLayers, world, now, dt)
end

hook.Add("HUDPaint", "MRP.Fx", function() step(true) end)

hook.Add("PostRenderVGUI", "MRP.Fx", function()
	 
	 
	if gui.IsGameUIVisible() then last[false] = RealTime() return end
	 
	 
	if not hudVar:GetBool() or hook.Run("HUDShouldDraw", "CHudGMod") == false then
		last[false] = RealTime()
		return
	end
	step(false)
end)

 
 
 

local pay  

local function rainBills(p, cx, cy)
	local st = ST().Money
	local n = Fx.Reduit() and st.BillsReduced or st.Bills
	if p.opts.petit then n = math.floor(n / 2) end
	for _ = 1, n do
		local a = math.rad(math.random(200, 340))
		local sp = math.Rand(S(260), S(620))
		p.bills[#p.bills + 1] = {
			x = cx + math.Rand(-S(60), S(60)), y = cy,
			vx = math.cos(a) * sp, vy = math.sin(a) * sp,
			rot = math.random(0, 359), vr = math.Rand(-360, 360),
			w = S(math.random(46, 60)),
		}
	end
end

local function drawBills(p, dt, a)
	local g = S(ST().Money.Gravity)
	local col, ink = MRP.Color.Money, MRP.Color.OverlayInk
	draw.NoTexture()
	for _, b in ipairs(p.bills) do
		b.vy = b.vy + g * dt
		b.vx = b.vx * (1 - dt * 0.8)
		b.x, b.y = b.x + b.vx * dt, b.y + b.vy * dt
		b.rot = b.rot + b.vr * dt
		local h = b.w * 0.5
		local w = b.w * math.abs(math.cos(math.rad(b.rot * 1.7)))
		surface.SetDrawColor(col.r, col.g, col.b, 255 * a)
		surface.DrawTexturedRectRotated(b.x, b.y, math.max(w, 2), h, b.rot)
		surface.SetDrawColor(ink.r, ink.g, ink.b, 90 * a)
		surface.DrawTexturedRectRotated(b.x, b.y, math.max(w * 0.3, 1), h * 0.5, b.rot)
	end
end

 
 
 
function Fx.Money(montant, opts)
	montant = math.floor(tonumber(montant) or 0)
	if montant == 0 then return end
	opts = istable(opts) and opts or {}

	local st = ST().Money
	local now = RealTime()

	 
	if pay and now - pay.t0 < st.Count + st.Hold then
		pay.from = pay.shown
		pay.amount = pay.amount + montant
		pay.t0 = now
		pay.done = false
		pay.motif = isstring(opts.motif) and opts.motif or pay.motif
		pay.bump = now
		sound(st.SndCount)
	else
		pay = {
			amount = montant, from = 0, shown = 0, t0 = now, done = false, bills = {}, opts = opts,
			motif = isstring(opts.motif) and opts.motif or nil,
			titre = isstring(opts.titre) and opts.titre or nil,
		}
		sound(st.SndCount)

		local p = pay
		addLayer("money", function(t, dt)
			if pay ~= p then return false end
			local age = t - p.t0
			if age > st.Count + st.Hold + st.Fade then pay = nil return false end

			local a = math.Clamp(math.min((t - (p.born or p.t0)) * 6, (st.Count + st.Hold + st.Fade - age) / st.Fade), 0, 1)
			local cx, cy = ScrW() / 2, ScrH() * st.Y

			local k = math.Clamp(age / st.Count, 0, 1)
			p.shown = math.floor(p.from + (p.amount - p.from) * (1 - (1 - k) ^ 3))

			if k >= 1 and not p.done then
				p.done = true
				p.doneAt = t
				sound(st.SndDone)
				rainBills(p, cx, cy)
			end

			drawBills(p, dt, a)
			surface.SetAlphaMultiplier(a)

			if p.titre then
				draw.SimpleText(MRP.Upper(p.titre), MRP.Font.HudTitle, cx, cy - S(st.Size * 0.9),
					MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			local size = p.opts.petit and st.SizeSmall or st.Size
			local scale = pop(t - (p.born or p.t0), 0.5) * pop(t - (p.bump or -10), 0.25)
				* (p.doneAt and pop(t - p.doneAt, 0.3) or 1)
			local sign = p.amount < 0 and "-" or "+"
			scaled(cx, cy, scale, scale, 0, function()
				MRP.Draw.TextGradient(sign .. MRP.Money(math.abs(p.shown)), MRP.FontCustom(size, "extrabold"),
					cx, cy, MRP.Grad.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end)

			if p.motif then
				draw.SimpleText(p.motif, MRP.Font.HudText, cx, cy + S(size * 0.75),
					MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			return true
		end)
		pay.born = now
	end

	if isvector(opts.pos) then Fx.Burst(opts.pos, "billets", { n = 10 }) end
end

 
 
 
 
function Fx.Teinte(v)
	if IsColor(v) then return v end
	if istable(v) and tonumber(v.r) and tonumber(v.g) and tonumber(v.b) then
		return Color(math.Clamp(v.r, 0, 255), math.Clamp(v.g, 0, 255), math.Clamp(v.b, 0, 255))
	end
	return nil
end

 
 
 

local stampSeq = 0

 
 
 
function Fx.Stamp(texte, ton)
	texte = tostring(texte or "")
	if texte == "" then return end
	ton = Fx.Tons[ton] and ton or "ok"

	local st = ST().Stamp
	local col = ST().Tons[ton]
	local t0 = RealTime()
	stampSeq = stampSeq + 1
	local tilt = st.Tilt + math.Rand(-3, 3)
	local played = false

	addLayer("stamp", function(t)
		local age = t - t0
		local life = st.In + st.Hold + st.Fade
		if age > life then return false end

		 
		local k = math.Clamp(age / st.In, 0, 1)
		local scale = (2.4 - 1.4 * k * k) * (age > st.In and pop(age - st.In, 0.18) or 1)
		local a = math.Clamp(math.min(k * 1.5, (life - age) / st.Fade), 0, 1)

		if k >= 1 and not played then
			played = true
			sound(st.Snd)
			if not Fx.Reduit() then Fx.Shake(2, 0.15) end
		end

		local text = MRP.Upper(texte)
		local font = MRP.FontCustom(st.Size, "extrabold")
		local tw = MRP.TextWidth(text, font)
		local pad, bw = S(st.Pad), S(st.Border)
		local w, h = tw + pad * 2, S(st.Size) + pad * 1.2
		local cx, cy = ScrW() / 2, ScrH() * st.Y

		surface.SetAlphaMultiplier(a * 0.92)
		scaled(cx, cy, scale, scale, tilt, function()
			local x, y = cx - w / 2, cy - h / 2
			surface.SetDrawColor(col.r, col.g, col.b, 255)
			surface.DrawOutlinedRect(x, y, w, h, bw)
			surface.DrawOutlinedRect(x + bw * 2, y + bw * 2, w - bw * 4, h - bw * 4, math.max(1, math.floor(bw / 2)))
			draw.SimpleText(text, font, cx, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end)
		return true
	end)
end

 
 
 

local CONFETTI_DEFAUT = {
	N = 70, Life = 2.4, Fade = 0.6, Y = 0.44, Size = 9, Speed = 950, Gravity = 1500, Drag = 1.6,
	Light = 0.4, Dark = 0.72,
}

 
 
 
 
 
function Fx.Confetti(ton, opts)
	opts = istable(opts) and opts or {}
	ton = Fx.Tons[ton] and ton or "record"

	local st = ST().Confetti or CONFETTI_DEFAUT
	local base = Fx.Teinte(opts.teinte) or ST().Tons[ton]
	local light = Color(Lerp(st.Light, base.r, 255), Lerp(st.Light, base.g, 255), Lerp(st.Light, base.b, 255))
	local dark = Color(base.r * st.Dark, base.g * st.Dark, base.b * st.Dark)
	local cols = { base, light, dark, base }

	local n = math.Clamp(math.floor(tonumber(opts.n) or st.N), 1, 200)
	if Fx.Reduit() then n = math.ceil(n / 3) end

	local cx, cy = ScrW() / 2, ScrH() * st.Y
	local bits = {}

	for i = 1, n do
		local a = math.Rand(-math.pi * 0.95, -math.pi * 0.05)    
		local v = S(st.Speed) * math.Rand(0.35, 1)

		bits[i] = {
			x = cx + math.Rand(-S(40), S(40)), y = cy,
			vx = math.cos(a) * v, vy = math.sin(a) * v,
			rot = math.Rand(0, 360), spin = math.Rand(-540, 540),
			w = S(st.Size) * math.Rand(0.7, 1.3), h = S(st.Size) * math.Rand(0.35, 0.6),
			col = cols[(i % #cols) + 1], round = i % 5 == 0,
			flip = math.Rand(4, 9),
		}
		 
		if bits[i].round then bits[i].c = Color(bits[i].col.r, bits[i].col.g, bits[i].col.b) end
	end

	local t0, last = RealTime(), RealTime()

	addLayer(nil, function(t)
		local age = t - t0
		if age > st.Life then return false end

		local dt = math.min(t - last, 0.05)
		last = t

		local a = math.Clamp((st.Life - age) / st.Fade, 0, 1)
		local drag = math.max(0, 1 - st.Drag * dt)

		draw.NoTexture()

		for _, b in ipairs(bits) do
			b.vx = b.vx * drag
			b.vy = b.vy * drag + S(st.Gravity) * dt
			b.x, b.y = b.x + b.vx * dt, b.y + b.vy * dt
			b.rot = b.rot + b.spin * dt

			local col = b.col
			surface.SetDrawColor(col.r, col.g, col.b, 255 * a)

			if b.round then
				b.c.a = 255 * a
				MRP.Draw.Circle(b.x, b.y, b.h * 0.8, b.c)
			else
				 
				local w = b.w * math.abs(math.sin(age * b.flip + b.rot))
				surface.DrawTexturedRectRotated(b.x, b.y, math.max(1, w), b.h, b.rot)
			end
		end

		return true
	end)
end







local tagSeq = 0

 
 
 
function Fx.Tag(lignes, opts)
	if isstring(lignes) then lignes = { { lignes } } end
	if not istable(lignes) then return end
	opts = istable(opts) and opts or {}

	local st = ST().Tag
	local list = {}
	for i = 1, math.min(#lignes, st.Max) do
		local l = lignes[i]
		local texte = istable(l) and tostring(l[1] or l.texte or "") or tostring(l or "")
		local ton = istable(l) and (l[2] or l.ton) or nil
		if texte ~= "" then
			list[#list + 1] = {
				texte = MRP.Upper(texte), ton = Fx.Tons[ton] and ton or "record",
				tilt = st.Tilt + math.Rand(-2.5, 2.5), played = false,
				 
				size = #list == 0 and st.Size or st.SizeSub,
			}
		end
	end
	if #list == 0 then return end

	tagSeq = tagSeq + 1
	local t0 = RealTime()

	addLayer("tag", function(t)
		local life = st.In + st.Hold + st.Fade + st.Stagger * (#list - 1)
		local age = t - t0
		if age > life then return false end

		local y = ScrH() * st.Y
		for i, l in ipairs(list) do
			local la = age - st.Stagger * (i - 1)
			local font = MRP.FontCustom(l.size, "extrabold")
			local pad, bw = S(st.Pad), S(st.Border)
			local h = S(l.size) + pad * 1.1
			if la >= 0 then
				local k = math.Clamp(la / st.In, 0, 1)
				local scale = (2 - 1 * k * k) * (la > st.In and pop(la - st.In, 0.22) or 1)
				local a = math.Clamp(math.min(k * 1.6, (life - age) / st.Fade), 0, 1)

				if k >= 1 and not l.played then
					l.played = true
					if opts.son ~= false then sound(st.Snd, 100 + (i - 1) * 12) end
					if i == 1 and not Fx.Reduit() then Fx.Shake(1.2, 0.1) end
				end

				local col = ST().Tons[l.ton]
				local tw = MRP.TextWidth(l.texte, font)
				local w = tw + pad * 2
				local cx, cy = ScrW() / 2, y + h / 2

				surface.SetAlphaMultiplier(a * 0.94)
				scaled(cx, cy, scale, scale, l.tilt, function()
					local x, yy = cx - w / 2, cy - h / 2
					surface.SetDrawColor(col.r, col.g, col.b, 255)
					surface.DrawOutlinedRect(x, yy, w, h, bw)
					surface.DrawOutlinedRect(x + bw * 2, yy + bw * 2, w - bw * 4, h - bw * 4, math.max(1, math.floor(bw / 2)))
					draw.SimpleText(l.texte, font, cx, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end)
				surface.SetAlphaMultiplier(1)
			end
			y = y + h + S(st.Gap)
		end
		return true
	end)
end

 
 
 

local floats = {}

 
 
 
 
function Fx.FloatText(pos, texte, opts)
	texte = tostring(texte or "")
	if texte == "" then return end
	opts = istable(opts) and opts or {}

	local col = IsColor(opts.couleur) and opts.couleur
		or (isstring(opts.couleur) and MRP.Color[opts.couleur])
		or (opts.ton and ST().Tons[opts.ton])
		or MRP.Color.OverlayText
	if istable(col) and not IsColor(col) and col.r then col = Color(col.r, col.g, col.b, col.a or 255) end

	local f = {
		texte = texte, col = col, t0 = RealTime(), dx = math.Rand(-1, 1),
		vie = tonumber(opts.vie) or ST().Float.Life, taille = tonumber(opts.taille) or ST().Float.Size,
	}
	if isvector(pos) then
		f.world = pos
	elseif istable(pos) then
		local x, y = tonumber(pos.x or pos[1]) or 0.5, tonumber(pos.y or pos[2]) or 0.5
		f.sx, f.sy = x, y
	else
		f.sx, f.sy = 0.5, 0.4
	end
	floats[#floats + 1] = f
	if #floats > 24 then table.remove(floats, 1) end
end

addLayer("floats", function(t)
	local rise = ST() and ST().Float.Rise or 90
	for i = #floats, 1, -1 do
		local f = floats[i]
		local age = t - f.t0
		if age > f.vie then
			table.remove(floats, i)
		else
			local x, y
			if f.world then
				local sc = (f.world + Vector(0, 0, age * 30)):ToScreen()
				if sc.visible then x, y = sc.x, sc.y end
			else
				x = f.sx <= 1 and f.sx * ScrW() or f.sx
				y = f.sy <= 1 and f.sy * ScrH() or f.sy
				y = y - age * S(rise)
				x = x + f.dx * S(20) * age
			end
			if x then
				surface.SetAlphaMultiplier(math.Clamp((f.vie - age) / 0.35, 0, 1) * math.Clamp(age * 10, 0, 1))
				local s = pop(age, 0.4)
				local font = MRP.FontCustom(f.taille, "extrabold")
				scaled(x, y, s, s, 0, function()
					draw.SimpleText(MRP.Upper(f.texte), font, x, y, f.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end)
				surface.SetAlphaMultiplier(1)
			end
		end
	end
	return true  
end)

 
 
 

local combo

 
 
 
function Fx.Combo(n, libelle)
	n = math.floor(tonumber(n) or 0)
	local st = ST().Combo
	if n <= 1 then
		if combo then combo.t0 = math.min(combo.t0, RealTime() - st.Life + 0.3) end
		return
	end

	local now = RealTime()
	local fresh = not combo
	combo = combo or {}
	combo.n, combo.libelle, combo.t0 = n, isstring(libelle) and libelle or combo.libelle, now
	sound(st.Snd, math.min(90 + n * 8, 200))

	if fresh then
		local c = combo
		addLayer("combo", function(t)
			if combo ~= c then return false end
			local age = t - c.t0
			if age > st.Life then combo = nil return false end
			local a = math.Clamp(math.min(age * 8, (st.Life - age) / 0.4), 0, 1)
			local cx, cy = ScrW() * st.X, ScrH() * st.Y
			local s = pop(age, 0.6)
			surface.SetAlphaMultiplier(a)
			local col = c.n >= 5 and ST().Tons.record or MRP.Color.OverlayText
			scaled(cx, cy, s, s, -4, function()
				draw.SimpleText("x" .. c.n, MRP.FontCustom(st.Size, "extrabold"), cx, cy, col,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end)
			if c.libelle then
				draw.SimpleText(MRP.Upper(c.libelle), MRP.Font.HudMicro, cx, cy + S(st.Size * 0.62),
					MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			return true
		end)
	end
end

 
 
 

 
 
 
function Fx.Stars(note, max)
	max = math.Clamp(math.floor(tonumber(max) or 5), 1, 10)
	note = math.Clamp(tonumber(note) or 0, 0, max)
	local st = ST().Stars
	local t0 = RealTime()
	local played = 0
	local life = st.Step * max + st.Hold + st.Fade

	addLayer("stars", function(t)
		local age = t - t0
		if age > life then return false end
		local a = math.Clamp(math.min(age * 6, (life - age) / st.Fade), 0, 1)
		local size, gap = S(st.Size), S(st.Gap)
		local total = max * size + (max - 1) * gap
		local x0, cy = ScrW() / 2 - total / 2, ScrH() * st.Y

		surface.SetAlphaMultiplier(a)
		for i = 1, max do
			local x = x0 + (i - 1) * (size + gap)
			MRP.Icon("star", x, cy - size / 2, size, MRP.Color.OverlayTrack)

			local fill = math.Clamp(note - (i - 1), 0, 1)
			local at = st.Step * i
			if fill > 0 and age >= at then
				if played < i then
					played = i
					sound(st.Snd, 100 + i * 10)
				end
				local s = pop(age - at, 0.5)
				local col = ST().Tons.record
				if fill < 1 then
					render.SetScissorRect(x - size, cy - size, x + size * fill, cy + size, true)
				end
				scaled(x + size / 2, cy, s, s, 0, function()
					MRP.Icon("star", x, cy - size / 2, size, col)
				end)
				if fill < 1 then render.SetScissorRect(0, 0, 0, 0, false) end
			end
		end
		return true
	end)
end

 
 
 

 
 
 
 
 
function Fx.CadrerModele(mp, angles, vue, fov, cam3q)
	local ent = IsValid(mp) and mp:GetEntity()
	if not IsValid(ent) then return nil end

	local t = Fx.AnglesModele(angles)
	local base = t and Angle(t[1], t[2], t[3]) or Angle(0, 0, 0)
	ent:SetAngles(base)

	local mn, mx = ent:GetRenderBounds()
	local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, 1)
	local center = (mn + mx) / 2
	center:Rotate(base)

	mp:SetFOV(fov or 36)
	if Fx.VueModele(vue) == "profil" then
		mp:SetCamPos(center + Vector(0, size * 1.8, size * 0.3))
	else
		local k = isvector(cam3q) and cam3q or Vector(1.4, 1.0, 0.6)
		mp:SetCamPos(Vector(size * k.x, size * k.y, size * k.z))
	end
	mp:SetLookAt(center)

	return base
end

local cardQueue, cardPanel = {}, nil

local function nextCard()
	if IsValid(cardPanel) or #cardQueue == 0 then return end
	local def = table.remove(cardQueue, 1)
	local st = ST().Card
	local rar = math.Clamp(math.floor(tonumber(def.rarete) or 1), 1, 5)

	 
	local band, r = S(st.Band), S(st.Radius)
	local w = S(st.W)
	local imgSize = math.floor(w * 0.66)
	local labelY = band + S(15)
	local imgY = band + S(28)
	local titleY = imgY + imgSize + S(10)
	local subY = titleY + S(24)
	local hasSub = def.sous_titre and def.sous_titre ~= ""
	local h = (hasSub and subY or titleY) + S(def.record and 40 or 20)

	local p = vgui.Create("DPanel")
	cardPanel = p
	p:SetSize(w, h)
	p:SetMouseInputEnabled(false)
	p:SetKeyboardInputEnabled(false)
	p.t0 = RealTime()
	local endX = ScrW() - w - S(st.Margin)
	p:SetPos(ScrW(), ScrH() / 2 - h / 2)

	 
	 
	local hasModel = isstring(def.modele) and def.modele ~= "" and (file.Exists(def.modele, "GAME") or util.IsValidModel(def.modele))
	if hasModel then
		util.PrecacheModel(def.modele)
		local mp = vgui.Create("DModelPanel", p)
		mp:SetPos((w - imgSize) / 2, imgY)
		mp:SetSize(imgSize, imgSize)
		mp:SetModel(def.modele)
		mp:SetMouseInputEnabled(false)
		local base = Fx.CadrerModele(mp, def.modeleAngles, def.modeleVue, 38, Vector(1.5, 1.1, 0.7)) or Angle(0, 0, 0)
		local up = Vector(0, 0, 1)
		 
		function mp:LayoutEntity(e)
			local a = Angle(base.p, base.y, base.r)
			a:RotateAroundAxis(up, RealTime() * 40 % 360)
			e:SetAngles(a)
		end
	end

	local rarName = Fx.Raretes[rar] or ""
	function p:Paint(pw, ph)
		MRP.Draw.RoundedBox(0, 0, pw, ph, r, MRP.Color.OverlayBg)
		 
		 
		MRP.Draw.GradientRoundedEx(0, 0, pw, band, r, r, 0, 0, MRP.Grad.Rarity[rar])
		surface.SetDrawColor(MRP.Color.OverlayBorder)
		surface.DrawOutlinedRect(0, 0, pw, ph, 1)

		local col = MRP.Color.Rarity[rar]
		draw.SimpleText(MRP.Upper(def.nouveau and ("Nouveau - " .. rarName) or rarName), MRP.Font.HudMicro,
			pw / 2, labelY, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if not hasModel then
			local icon = isstring(def.icone) and def.icone ~= "" and def.icone or "star"
			local is = math.floor(imgSize * 0.6)
			MRP.Icon(icon, pw / 2 - is / 2, imgY + (imgSize - is) / 2, is, col)
		end

		draw.SimpleText(tostring(def.titre or ""), MRP.Font.HudTitle, pw / 2, titleY, MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if hasSub then
			draw.SimpleText(tostring(def.sous_titre), MRP.Font.HudText, pw / 2, subY, MRP.Color.OverlaySoft,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		if def.record then
			draw.SimpleText(MRP.Upper("Record !"), MRP.Font.HudStrong, pw / 2, ph - S(16), ST().Tons.record,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	function p:Think()
		local age = RealTime() - self.t0
		local life = st.In + st.Hold + st.Fade
		if age > life then
			self:Remove()
			cardPanel = nil
			timer.Simple(0.1, nextCard)
			return
		end
		local k = math.Clamp(age / st.In, 0, 1)
		local e = 1 - (1 - k) ^ 3
		local x = ScrW() + (endX - ScrW()) * e
		self:SetPos(x, ScrH() / 2 - h / 2)
		self:SetAlpha(255 * math.Clamp((life - age) / st.Fade, 0, 1))
		if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then self:SetAlpha(0) end
	end

	sound(st.Snd)
	if rar >= 3 then MRP.Play("Brand", true) end
end

 
 
 
function Fx.Card(def)
	if not istable(def) then return end
	cardQueue[#cardQueue + 1] = def
	if #cardQueue > 4 then table.remove(cardQueue, 1) end
	nextCard()
end

 
 
 

local parts = {}
local SMOKE = Material("particle/particle_smokegrenade")

 
local GENRES = {
	eclats     = { n = 18, speed = { 120, 260 }, up = 160, grav = 600, life = { 0.6, 1.1 }, size = { 2, 4 }, shape = "quad" },
	etincelles = { n = 24, speed = { 180, 360 }, up = 120, grav = 500, life = { 0.25, 0.6 }, size = { 1, 2 }, shape = "streak" },
	poussiere  = { n = 10, speed = { 30, 80 }, up = 30, grav = -10, life = { 0.8, 1.6 }, size = { 14, 26 }, shape = "soft", grow = 1.8 },
	eau        = { n = 26, speed = { 60, 160 }, up = 220, grav = 700, life = { 0.5, 1.0 }, size = { 2, 4 }, shape = "quad" },
	copeaux    = { n = 16, speed = { 90, 200 }, up = 150, grav = 500, life = { 0.7, 1.3 }, size = { 2, 4 }, shape = "chip" },
	feuilles   = { n = 12, speed = { 40, 110 }, up = 90, grav = 60, life = { 1.6, 2.6 }, size = { 3, 5 }, shape = "leaf", sway = true },
	billets    = { n = 12, speed = { 50, 130 }, up = 160, grav = 120, life = { 1.6, 2.4 }, size = { 5, 7 }, shape = "bill", sway = true },
	fumee      = { n = 8, speed = { 10, 40 }, up = 50, grav = -40, life = { 1.2, 2.2 }, size = { 16, 30 }, shape = "soft", grow = 2.2 },
	neige      = { n = 22, speed = { 70, 180 }, up = 170, grav = 520, life = { 0.8, 1.4 }, size = { 3, 6 }, shape = "quad" },
}

local function budget()
	local b = Fx.Num("fx_particules", 400)
	if Fx.Reduit() then b = math.floor(b / 3) end
	return b
end

 
 
 
 
 
function Fx.Burst(pos, genre, opts)
	if not isvector(pos) then return end
	local g = GENRES[genre]
	if not g then return end
	opts = istable(opts) and opts or {}

	local cap = budget()
	local n = math.floor(tonumber(opts.n) or g.n)
	if Fx.Reduit() then n = math.ceil(n / 3) end
	n = math.min(n, cap - #parts)
	if n <= 0 then return end

	local force = math.Clamp(tonumber(opts.force) or 1, 0.1, 4)
	local normal = isvector(opts.normale) and opts.normale:GetNormalized() or Vector(0, 0, 1)
	local palette = ST().Particules[genre] or { color_white }

	 
	local tr = util.TraceLine({ start = pos + Vector(0, 0, 8), endpos = pos - Vector(0, 0, 600), mask = MASK_SOLID_BRUSHONLY })
	local floor = tr.Hit and tr.HitPos.z + 0.5 or pos.z - 600

	local now = CurTime()
	local teinte = Fx.Teinte(opts.teinte)
	for _ = 1, n do
		local dir = (VectorRand() + normal * 1.2):GetNormalized()
		local sp = math.Rand(g.speed[1], g.speed[2]) * force
		local col = IsColor(opts.couleur) and opts.couleur or teinte or palette[math.random(#palette)]
		parts[#parts + 1] = {
			pos = pos + VectorRand() * 2,
			vel = dir * sp + Vector(0, 0, g.up * force * math.Rand(0.5, 1)),
			g = g, t0 = now, life = math.Rand(g.life[1], g.life[2]),
			size = math.Rand(g.size[1], g.size[2]), rot = math.random(0, 359), vr = math.Rand(-540, 540),
			col = col, floor = floor, phase = math.Rand(0, 6.28),
		}
	end
end

hook.Add("Think", "MRP.Fx.Particules", function()
	if #parts == 0 then return end
	local dt = FrameTime()
	local now = CurTime()
	for i = #parts, 1, -1 do
		local p = parts[i]
		if now - p.t0 > p.life then
			table.remove(parts, i)
		else
			local g = p.g
			p.vel.z = p.vel.z - g.grav * dt
			if g.sway then
				p.vel.x = p.vel.x * (1 - dt * 2) + math.sin(now * 5 + p.phase) * 40 * dt
				p.vel.y = p.vel.y * (1 - dt * 2) + math.cos(now * 4 + p.phase) * 40 * dt
				if p.vel.z < -60 then p.vel.z = -60 end
			end
			 
			local pos, vel = p.pos, p.vel
			pos.x, pos.y, pos.z = pos.x + vel.x * dt, pos.y + vel.y * dt, pos.z + vel.z * dt
			p.rot = p.rot + p.vr * dt
			if pos.z < p.floor then
				pos.z = p.floor
				vel:Mul(0.3)
				vel.z = 0
				p.vr = p.vr * 0.2
			end
		end
	end
end)

local partNormal = Vector()

 
local function partColor(p, a)
	local col = p.drawCol

	if not col then
		local c = p.col
		col = Color(c.r, c.g, c.b)
		p.drawCol = col
	end

	col.a = a

	return col
end

hook.Add("PostDrawTranslucentRenderables", "MRP.Fx.Particules", function(depth, sky)
	if sky or depth or #parts == 0 then return end
	local eye = EyePos()
	local now = CurTime()

	render.SetColorMaterial()
	for _, p in ipairs(parts) do
		local g = p.g
		if g.shape ~= "soft" then
			local age = (now - p.t0) / p.life
			local a = 255 * math.Clamp((1 - age) / 0.25, 0, 1)
			local col = partColor(p, a)
			local normal = partNormal
			normal:Set(eye)
			normal:Sub(p.pos)
			normal:Normalize()
			local w, h = p.size, p.size
			if g.shape == "streak" then w, h = p.size * 4, p.size * 0.6
			elseif g.shape == "chip" then w, h = p.size * 1.8, p.size * 0.7
			elseif g.shape == "leaf" then w, h = p.size * 1.4, p.size * 0.8
			elseif g.shape == "bill" then w, h = p.size * 2, p.size * math.abs(math.cos(math.rad(p.rot * 1.3)))
			end
			render.DrawQuadEasy(p.pos, normal, w, math.max(h, 0.3), col, p.rot)
		end
	end

	render.SetMaterial(SMOKE)
	for _, p in ipairs(parts) do
		local g = p.g
		if g.shape == "soft" then
			local age = (now - p.t0) / p.life
			local size = p.size * (1 + (g.grow or 1) * age)
			render.DrawSprite(p.pos, size, size, partColor(p, 160 * (1 - age)))
		end
	end
end)

 
 
 

 
 
 
function Fx.Shake(force, duree)
	if Fx.Reduit() then return end
	if MRP.Settings and MRP.Settings.Get("mrp_metiers", "fx_secousse") == false then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local st = ST().Shake
	force = math.Clamp(tonumber(force) or 2, 0.5, 10)
	util.ScreenShake(ply:GetPos(), force * st.Amplitude, st.Frequency, math.Clamp(tonumber(duree) or 0.3, 0.05, 2), 64)

	 
	 
	local cam = Glide and Glide.Camera
	if cam and cam.isActive and isfunction(cam.ViewPunch) then
		cam:ViewPunch(-math.min(force * 0.6, 3), math.Rand(-0.5, 0.5) * force * 0.3, 0)
	end
end

 
 
 

local ecran = {}

 
 
local function paquet(st, rMin, rMax, bord)
	local x, y = math.Rand(0, 1), math.Rand(0, 1)
	if bord then
		if math.random() < 0.5 then x = math.random() < 0.5 and math.Rand(0, 0.28) or math.Rand(0.72, 1)
		else y = math.random() < 0.5 and math.Rand(0, 0.25) or math.Rand(0.7, 1) end
	end

	local bosses = {}
	for i = 1, 14 do bosses[i] = math.Rand(0.78, 1.12) end

	return { x = x, y = y, r = math.Rand(rMin, rMax), b = bosses, rot = math.Rand(0, 6.28),
		t0 = RealTime() + math.Rand(0, 0.12), vie = math.Rand(st.Vie[1], st.Vie[2]), g = math.Rand(0.4, 1) }
end

 
 
 
function Fx.Ecran(genre, force)
	local st = ST().Ecran and ST().Ecran[genre]
	if not st then return end

	force = math.Clamp(tonumber(force) or 1, 0.3, 3)
	local reduit = Fx.Reduit()
	local k = reduit and 0.35 or 1

	local e = { st = st, t0 = RealTime(), flash = not reduit and (st.Flash or 0) > 0, paquets = {}, miettes = {} }
	for i = 1, math.max(1, math.floor(st.Paquets * force * k)) do
		e.paquets[i] = paquet(st, st.Rayon[1] * math.min(force, 1.6), st.Rayon[2] * math.min(force, 1.6), i > 2)
	end
	for i = 1, math.floor(st.Miettes * force * k) do
		e.miettes[i] = paquet(st, st.RayonMiette[1], st.RayonMiette[2], false)
	end
	ecran[#ecran + 1] = e

	surface.PlaySound(st.Sons[math.random(#st.Sons)])
	if st.SonImpact then surface.PlaySound(st.SonImpact) end
end

local function blob(cx, cy, r, p, mul)
	local poly = {}
	local n = #p.b
	for q = 1, n do
		local an = p.rot + q / n * math.pi * 2
		local rr = r * p.b[q] * mul
		poly[q] = { x = cx + math.cos(an) * rr, y = cy + math.sin(an) * rr }
	end
	surface.DrawPoly(poly)
end

local function dessinerPaquet(p, st, w, h, now, rim)
	local age = now - p.t0
	if age < 0 or age > p.vie then return end

	local a = math.Clamp((p.vie - age) / (p.vie * 0.45), 0, 1)
	local r = p.r * h * pop(age, 0.35) * math.Clamp(age / 0.06, 0.3, 1)
	local cy = p.y * h + math.max(age - 0.5, 0) ^ 1.6 * st.Glisse * h * p.g
	local cx = p.x * w

	if rim then
		surface.SetDrawColor(st.Ombre.r, st.Ombre.g, st.Ombre.b, 200 * a)
		blob(cx + r * 0.06, cy + r * 0.1, r, p, 1.02)
		surface.SetDrawColor(st.Bord.r, st.Bord.g, st.Bord.b, 235 * a)
		blob(cx, cy, r, p, 1)
	end
	surface.SetDrawColor(st.Fond.r, st.Fond.g, st.Fond.b, 250 * a)
	blob(cx - r * 0.05, cy - r * 0.06, r, p, rim and 0.84 or 1)
end

hook.Add("HUDPaintBackground", "MRP.Fx.Ecran", function()
	if #ecran == 0 then return end

	local w, h, now = ScrW(), ScrH(), RealTime()
	draw.NoTexture()

	for i = #ecran, 1, -1 do
		local e, st = ecran[i], ecran[i].st
		local age = now - e.t0
		local fini = true

		if e.flash and age < st.FlashVie then
			surface.SetDrawColor(st.Fond.r, st.Fond.g, st.Fond.b, st.Flash * (1 - age / st.FlashVie))
			surface.DrawRect(0, 0, w, h)
		end

		for _, m in ipairs(e.miettes) do
			if now - m.t0 <= m.vie then fini = false dessinerPaquet(m, st, w, h, now, false) end
		end
		for _, p in ipairs(e.paquets) do
			if now - p.t0 <= p.vie then fini = false dessinerPaquet(p, st, w, h, now, true) end
		end

		if fini then table.remove(ecran, i) end
	end
end)

 
 
 

net.Receive(Fx.NET, function()
	local nom = net.ReadString()
	local nargs = Fx.Names[nom]
	if not nargs or not isfunction(Fx[nom]) then return end

	local data = MRP.Net.ReadTable(16000)
	if not istable(data) then return end

	 
	 
	if MRP.Keys and MRP.Keys.Fill then
		local function fill(t, depth)
			for k, v in pairs(t) do
				if isstring(v) then
					t[k] = MRP.Keys.Fill(v)
				elseif istable(v) and depth < 3 then
					fill(v, depth + 1)
				end
			end
		end

		fill(data, 0)
	end

	local ok, err = pcall(Fx[nom], data[1], data[2], data[3])
	if not ok then ErrorNoHalt(("[mrp_core] MRP.Fx.%s : %s\n"):format(nom, tostring(err))) end
end)

 
 
 

local DEMO = {
	Money = function() Fx.Money(math.random(80, 900), { motif = "Livraison réussie", titre = "Paie" }) end,
	Stamp = function()
		local s = { { "Pile poil !", "ok" }, { "Raté", "ko" }, { "Record !", "record" }, { "Prise rare !", "rare" } }
		local c = s[math.random(#s)]
		Fx.Stamp(c[1], c[2])
	end,
	Confetti = function() Fx.Stamp("+0,1 G", "record") Fx.Confetti("record") end,
	Tag = function()
		Fx.Tag({ { "Triple kill", "record" }, { "Headshot", "ko" }, { "Longue distance", "rare" } })
	end,
	FloatText = function()
		local tr = LocalPlayer():GetEyeTrace()
		Fx.FloatText(tr.HitPos + Vector(0, 0, 20), "+25 $", { ton = "ok" })
		Fx.FloatText({ 0.5, 0.55 }, "Parfait !", { ton = "record" })
	end,
	Combo = function()
		for i = 2, 6 do timer.Simple((i - 2) * 0.45, function() Fx.Combo(i, "Paniers") end) end
	end,
	Stars = function() Fx.Stars(math.random(5, 10) / 2, 5) end,
	Card = function()
		local r = math.random(1, 4)
		Fx.Card({ titre = ({ "Truite", "Brochet", "Silure", "Esturgeon doré" })[r], sous_titre = "42 cm, 1,3 kg",
			rarete = r, icone = "star", nouveau = math.random() < 0.5, record = r >= 3 })
	end,
	Burst = function()
		local tr = LocalPlayer():GetEyeTrace()
		local i = 0
		for _, g in ipairs(Fx.Genres) do
			timer.Simple(i * 0.35, function() Fx.Burst(tr.HitPos + Vector(0, 0, 4), g, { normale = tr.HitNormal }) end)
			i = i + 1
		end
	end,
	Shake = function() Fx.Shake(4, 0.4) end,
	Ecran = function() Fx.Ecran("neige", 1) end,
}
Fx.Demo = DEMO

concommand.Add("mrp_fx_demo", function(_, _, args)
	local name = args[1]
	if name and DEMO[name] then return DEMO[name]() end
	local i = 0
	for _, n in ipairs({ "Money", "Stamp", "FloatText", "Combo", "Stars", "Card", "Burst", "Shake", "Ecran" }) do
		timer.Simple(i * 1.6, DEMO[n])
		i = i + 1
	end
end, function() return { "mrp_fx_demo Money", "mrp_fx_demo Stamp", "mrp_fx_demo FloatText", "mrp_fx_demo Combo",
	"mrp_fx_demo Stars", "mrp_fx_demo Card", "mrp_fx_demo Burst", "mrp_fx_demo Shake", "mrp_fx_demo Ecran" } end,
	"Démonstration des effets des métiers (MRP.Fx)")

