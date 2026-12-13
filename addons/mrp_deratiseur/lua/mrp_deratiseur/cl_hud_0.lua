-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/mrp_deratiseur/cl_hud.lua














local B = MRP_Deratiseur

local function S(n) return MRP.S(n) end

B.State = B.State or nil

 
 
 

net.Receive("mrp_deratiseur.State", function()
	if not net.ReadBool() then
		B.State = nil
		return
	end

	local st = {
		id = net.ReadUInt(16),
		state = net.ReadString(),
		pos = net.ReadVector(),
		radius = net.ReadFloat(),
		name = net.ReadString(),
		deadline = net.ReadFloat(),
		total = net.ReadUInt(8),
		caught = net.ReadUInt(8),
		traps = net.ReadUInt(8),
		partner = net.ReadString(),
		earned = net.ReadUInt(32),
		rats = net.ReadUInt(8),
		roaches = net.ReadUInt(8),
		kind = net.ReadString(),
		stop = net.ReadUInt(4),
		stops = net.ReadUInt(4),
	}
	if net.ReadBool() then st.nest = net.ReadVector() end

	local old = B.State
	st.shownCaught = old and old.id == st.id and old.shownCaught or st.caught
	st.popAt = old and old.caught ~= st.caught and RealTime() or (old and old.popAt or 0)
	B.State = st
end)

 
 
 

local floaters = {}

local function floatText(pos, text, col)
	if MRP.Fx and MRP.Fx.FloatText then
		MRP.Fx.FloatText(pos, text, { couleur = col })
		return
	end
	floaters[#floaters + 1] = { pos = pos, text = text, col = col or MRP.Color.OverlayText, t0 = RealTime() }
	if #floaters > 12 then table.remove(floaters, 1) end
end

local function drawFloaters()
	local now = RealTime()
	for i = #floaters, 1, -1 do
		local f = floaters[i]
		local age = now - f.t0
		if age > 1.4 then
			table.remove(floaters, i)
		else
			local x, y
			if isvector(f.pos) then
				local sc = (f.pos + Vector(0, 0, 10 + age * 40)):ToScreen()
				if sc.visible then x, y = sc.x, sc.y end
			else
				x, y = f.pos.x, f.pos.y - age * S(60)
			end

			if x then
				surface.SetAlphaMultiplier(math.Clamp((1.4 - age) / 0.5, 0, 1))
				if MRP.Sticker then
					MRP.Sticker.Text(f.text, MRP.Font.HudValue, x, y, f.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				else
					draw.SimpleText(f.text, MRP.Font.HudValue, x, y, f.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				surface.SetAlphaMultiplier(1)
			end
		end
	end
end

 
 
 

local KIND = {}
for k, v in pairs({ start = 1, catch = 2, catch_other = 3, finish = 4, trap = 5, hint = 6 }) do KIND[v] = k end

local function fx(name, ...)
	local f = MRP.Fx and MRP.Fx[name]
	if f then return pcall(f, ...) end
	return false
end

local function screenTop() return { x = ScrW() / 2, y = ScrH() * 0.3 } end

net.Receive("mrp_deratiseur.Fx", function()
	local kind = KIND[net.ReadUInt(4)]

	if kind == "start" then
		local label, total = net.ReadString(), net.ReadUInt(8)
		local txt = total > 0 and ("%d nuisible%s à éliminer"):format(total, total > 1 and "s" or "") or "Trouvez le nid"
		if label ~= "" then txt = label .. " : " .. string.lower(string.sub(txt, 1, 1)) .. string.sub(txt, 2) end
		floatText(screenTop(), txt, MRP.Color.OverlayText)
		surface.PlaySound("buttons/button9.wav")

	elseif kind == "catch" or kind == "catch_other" then
		local pos, species, amount, combo, trap = net.ReadVector(), net.ReadString(), net.ReadUInt(20), net.ReadUInt(8), net.ReadBool()
		local sp = B.SpeciesByID[species]

		fx("Burst", pos, trap and "eclats" or "fumee", { nombre = 10 })
		sound.Play("garrysmod/balloon_pop_cute.wav", pos, 65, math.random(115, 135), 0.6)

		if kind == "catch" then
			floatText(pos, "+" .. MRP.Money(amount), MRP.Color.Success)
			if combo >= 2 then fx("Combo", combo, "Captures") end

			if sp and sp.rarete >= 3 then
				if not fx("Stamp", sp.nom .. " !", "rare") then
					floatText(screenTop(), sp.nom .. " !", MRP.Color.Rarity and MRP.Color.Rarity[sp.rarete] or MRP.Color.Warning)
				end
			end
		end

	elseif kind == "finish" then
		local success, stars, amount = net.ReadBool(), net.ReadUInt(2), net.ReadUInt(24)
		net.ReadString()

		if not fx("Stamp", success and "Dératisé !" or "Inachevé", success and "ok" or "ko") then
			floatText(screenTop(), success and "Dératisé !" or "Inachevé", success and MRP.Color.Success or MRP.Color.Warning)
		end
		if success then fx("Stars", stars, 3) end
		if not (MRP.Fx and MRP.Fx.Money) and amount > 0 then
			floatText({ x = ScrW() / 2, y = ScrH() * 0.36 }, "+" .. MRP.Money(amount), MRP.Color.Success)
		end

	elseif kind == "trap" then
		local left = net.ReadUInt(8)
		floatText(screenTop(), left > 0 and "Tapette posée, la plus ancienne est reprise" or "Tapette posée", MRP.Color.OverlaySoft)

	elseif kind == "hint" then
		local text, good = net.ReadString(), net.ReadBool()
		floatText(screenTop(), text, good and MRP.Color.Success or MRP.Color.Warning)
	end
end)

 
 
 

local function mmss(s)
	s = math.max(0, math.ceil(s))
	return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end






local cardD = {}
local cardKey = {}

local function stickerTexts(st, secs, dist)
	local c = cardKey
	if c.id == st.id and c.state == st.state and c.secs == secs and c.dist == dist and c.traps == st.traps
		and c.earned == st.earned and c.partner == st.partner and c.stop == st.stop and c.caught == st.caught
		and c.total == st.total and c.name == st.name then return end

	c.id, c.state, c.secs, c.dist, c.traps = st.id, st.state, secs, dist, st.traps
	c.earned, c.partner, c.stop, c.caught, c.total, c.name = st.earned, st.partner, st.stop, st.caught, st.total, st.name

	local k = B.KindsByID[st.kind or ""]
	local head = st.state == "route" and "EN ROUTE" or "TRAITEMENT EN COURS"
	if k and k.id ~= "classique" then
		head = string.upper(k.nom)
		if st.kind == "tournee" then head = head .. (" %d/%d"):format(st.stop, st.stops) end
	end

	local info
	if st.state == "route" then
		info = ("À %d m, sur place avant %s"):format(dist, mmss(secs))
	else
		info = ("Encore %s, %d tapette%s posée%s"):format(mmss(secs), st.traps, st.traps > 1 and "s" or "", st.traps > 1 and "s" or "")
		if st.earned > 0 then info = info .. ", " .. MRP.Money(st.earned) .. " gagnés" end
	end
	if st.partner ~= "" then info = info .. " (avec " .. st.partner .. ")" end

	cardD.title = st.name
	cardD.sub = info
	cardD.hint = (MRP.Upper and MRP.Upper(B.Company) or B.Company) .. "   " .. head
	c.count = ("%d/%d"):format(st.caught, st.total)
end

local function stickerCard(st, now, dt)
	local St = MRP.Sticker
	local SH = MRP.SH

	local left = st.deadline - CurTime()
	local secs = math.max(0, math.ceil(left))
	local dist = st.state == "route" and math.floor(LocalPlayer():GetPos():Distance(st.pos) * 0.01905) or -1
	stickerTexts(st, secs, dist)

	local work = st.state == "work"
	if work then st.shownCaught = st.shownCaught + (st.caught - st.shownCaught) * math.min(1, dt * 8) end

	cardD.icon = work and "target" or "home"
	cardD.tone = left < 30 and MRP.Color.Warning or MRP.Color.Primary
	cardD.frac = work and (st.total > 0 and math.Clamp(st.caught / st.total, 0, 1) or 0) or nil
	cardD.fracCol = MRP.Color.Success

	local w = SH(340)
	local font = MRP.Font.HudValue
	local gap = SH(14)
	local cw = work and MRP.TextWidth(cardKey.count, font) or 0
	local x = math.floor((ScrW() - w - (work and gap + cw or 0)) / 2)
	local y = SH(24)

	local h = St.Card("mrp_deratiseur", x, y, w, cardD)

	 
	if work then
		local cx, cy = x + w + gap + cw / 2, y + h / 2
		local p = St.Push(cx, cy, 1 + 0.35 * St.Bounce(now - (st.popAt or 0), 0.4))
		St.Text(cardKey.count, font, cx, cy, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		St.Pop(p)
	end
end

local function drawCard(st, now, dt)
	if MRP.Sticker and MRP.Sticker.Card then
		MRP.Draw.Screen(stickerCard, st, now, dt)
		return
	end

	local w, h = S(420), S(st.state == "work" and 112 or 84)
	local x, y = math.floor((ScrW() - w) / 2), S(24)
	local pad = S(14)

	MRP.Draw.RoundedBox(x, y, w, h, S(10), MRP.Color.OverlayBg)

	local k = B.KindsByID[st.kind or ""]
	local head = st.state == "route" and "EN ROUTE" or "TRAITEMENT EN COURS"
	if k and k.id ~= "classique" then
		head = string.upper(k.nom)
		if st.kind == "tournee" then head = head .. (" %d/%d"):format(st.stop, st.stops) end
	end
	draw.SimpleText(MRP.Upper and MRP.Upper(B.Company) or B.Company, MRP.Font.HudMicro, x + pad, y + pad, MRP.Color.OverlayMuted)
	draw.SimpleText(head, MRP.Font.HudMicro, x + w - pad, y + pad, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)

	draw.SimpleText(st.name, MRP.Font.HudTitle, x + pad, y + pad + S(18), MRP.Color.OverlayText)

	local left = st.deadline - CurTime()
	local info
	if st.state == "route" then
		local d = LocalPlayer():GetPos():Distance(st.pos) * 0.01905
		info = ("À %d m, sur place avant %s"):format(math.floor(d), mmss(left))
	else
		info = ("Encore %s, %d tapette%s posée%s"):format(mmss(left), st.traps, st.traps > 1 and "s" or "", st.traps > 1 and "s" or "")
		if st.earned > 0 then info = info .. ", " .. MRP.Money(st.earned) .. " gagnés" end
	end
	if st.partner ~= "" then info = info .. " (avec " .. st.partner .. ")" end

	draw.SimpleText(info, MRP.Font.HudText, x + pad, y + pad + S(44), left < 30 and MRP.Color.Warning or MRP.Color.OverlaySoft)

	if st.state == "work" then
		st.shownCaught = st.shownCaught + (st.caught - st.shownCaught) * math.min(1, dt * 8)

		local bx, by, bw, bh = x + pad, y + h - pad - S(14), w - pad * 2 - S(70), S(14)
		MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, MRP.Color.OverlayTrack)

		local frac = st.total > 0 and math.Clamp(st.shownCaught / st.total, 0, 1) or 0
		if frac > 0.01 then
			MRP.Draw.GradientRounded(bx, by, math.max(bh, bw * frac), bh, bh / 2, MRP.Grad.Brand)
		end

		local age = now - (st.popAt or 0)
		local scale = age < 0.5 and 1 + 0.35 * math.exp(-age * 9) or 1
		local font = scale > 1.05 and MRP.Font.HudNumber or MRP.Font.HudValue
		draw.SimpleText(("%d/%d"):format(st.caught, st.total), font, x + w - pad, by + bh / 2, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local siteDist = { m = -1, text = "" }

local function drawSiteMarker(st)
	local sc = (st.pos + Vector(0, 0, 60)):ToScreen()
	if not sc.visible then return end

	local r = S(18)
	local d = LocalPlayer():GetPos():Distance(st.pos) * 0.01905

	 
	if MRP.Sticker then
		local m = math.floor(d)
		if m ~= siteDist.m then siteDist.m, siteDist.text = m, m .. " m" end
		MRP.Sticker.Icon("home", sc.x, sc.y, r * 2, MRP.Color.Primary)
		MRP.Sticker.Text(siteDist.text, MRP.Font.HudMicro, sc.x, sc.y + r + S(5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
		return
	end

	MRP.Draw.RoundedBox(sc.x - r, sc.y - r, r * 2, r * 2, r, MRP.Color.OverlayBg)
	MRP.Icon("home", sc.x - S(10), sc.y - S(10), S(20), MRP.Color.OverlayText)

	draw.SimpleText(("%d m"):format(math.floor(d)), MRP.Font.HudMicro, sc.x, sc.y + r + S(4), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end

local lastPos = {}

local function drawPestMarkers(st, dt)
	local eye = EyePos()

	local hidden = st.kind == "cachette"
	for _, e in MRP.EachOfClass(B.Classes.pest) do
		if e:GetMission() == st.id and not (hidden and B.TakenBy(e:GetSpecies(), "piege")) then
			local pos = e:GetPos()
			local prev = lastPos[e]
			local speed = prev and dt > 0 and (pos - prev):Length2D() / dt or 0
			lastPos[e] = pos

			if pos:DistToSqr(eye) < 1100 * 1100 then
				local sc = (pos + Vector(0, 0, 22)):ToScreen()
				if sc.visible then
					local r = S(7)
					local dose = e:GetDose()
					if MRP.Sticker then
						MRP.Sticker.Circle(sc.x, sc.y, r, MRP.Color.OverlayBg)
					else
						MRP.Draw.RoundedBox(sc.x - r, sc.y - r, r * 2, r * 2, r, MRP.Color.OverlayBg)
					end
					if dose > 0 then
						MRP.Draw.Arc(sc.x, sc.y, r + S(3), S(3), 0, 360 * dose, MRP.Color.Success)
					end

					 
					if speed > 120 then
						local txt = MRP.Sticker and MRP.Sticker.Text or draw.SimpleText
						txt("!", MRP.Font.HudValue, sc.x, sc.y - S(16) - math.abs(math.sin(RealTime() * 14)) * S(5),
							MRP.Color.Warning, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
			end
		end
	end

	for e in pairs(lastPos) do
		if not IsValid(e) then lastPos[e] = nil end
	end
end

 
 
 

local nestEmitter, nestNextPuff, nestNextSound = nil, 0, 0

local function nestFx(st)
	local pos = st and st.state == "work" and st.nest
	if not pos or pos:DistToSqr(EyePos()) > 1600 * 1600 then return end

	local now = CurTime()
	if now > nestNextSound then
		nestNextSound = now + math.Rand(3, 5)
		sound.Play(B.Sounds.eat, pos, 62, math.random(70, 85), 0.7)
	end

	if now < nestNextPuff then return end
	nestNextPuff = now + 0.12

	nestEmitter = nestEmitter or ParticleEmitter(pos)
	if not nestEmitter then return end
	local p = nestEmitter:Add("particle/particle_smokegrenade", pos + VectorRand() * 6 + Vector(0, 0, 2))
	if not p then return end

	local c = MRP.Color.OverlayMuted
	p:SetVelocity(Vector(math.Rand(-6, 6), math.Rand(-6, 6), math.Rand(14, 26)))
	p:SetDieTime(math.Rand(1.6, 2.4))
	p:SetStartAlpha(70)
	p:SetEndAlpha(0)
	p:SetStartSize(3)
	p:SetEndSize(math.Rand(12, 18))
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-0.5, 0.5))
	p:SetColor(c.r, c.g, c.b)
	p:SetAirResistance(40)
end

hook.Add("Think", "MRP_Deratiseur.Nest", function()
	local ok = B.State and B.State.nest
	if ok then nestFx(B.State)
	elseif nestEmitter then nestEmitter:Finish() nestEmitter = nil end
end)

 
 
 







B.HudBas = 0.93

local function hint(st, wep)
	local tank = math.Clamp(wep:GetTank() / 100, 0, 1)

	if tank <= 0.02 then
		return "Réservoir vide", "Relâchez la gâchette, il se remplit tout seul", MRP.Color.Warning
	end

	if not st then
		return "Aucune intervention", "Touche " .. MRP.Keys.Bind("+reload") .. " pour demander une intervention au bureau"
	end

	if st.state == "route" then
		local sub = st.kind == "tournee" and st.stop > 1 and ("Bâtiment %d sur %d, suivez le repère"):format(st.stop, st.stops)
			or "Suivez le repère, les nuisibles sortent à votre arrivée"
		return ("En route vers « %s »"):format(st.name), sub
	end

	 
	if st.nest then
		return "Un nid crache des cafards", "Suivez la poussière et le grattement, puis noyez le nid de poison"
	end

	 
	if st.kind == "cachette" and st.rats > 0 then
		local t = ("%d rat%s planqué%s"):format(st.rats, st.rats > 1 and "s" or "", st.rats > 1 and "s" or "")
		return t, "Écoutez les couinements et posez une tapette tout près (clic droit au sol)"
	end

	 
	 
	local parts = {}
	if st.rats > 0 then parts[#parts + 1] = ("%d rat%s"):format(st.rats, st.rats > 1 and "s" or "") end
	if st.roaches > 0 then parts[#parts + 1] = ("%d cafard%s"):format(st.roaches, st.roaches > 1 and "s" or "") end
	local title = #parts > 0 and table.concat(parts, " et ") .. " à éliminer" or "C'est presque fini"

	local line
	if st.roaches > 0 and st.rats > 0 then
		line = "Poison sur les cafards (clic gauche tenu), tapette pour les rats (clic droit au sol)"
	elseif st.roaches > 0 then
		line = "Poison sur les cafards, clic gauche tenu"
	elseif st.rats > 0 then
		line = "Tapette pour les rats : clic droit au sol, autant que vous voulez"
	else
		line = "Le bâtiment est presque propre"
	end
	return title, line
end





local SK_TOOL = "mrp_deratiseur.tool"
local toolTitle

local function stickerTool(title, line, col, tank)
	local St = MRP.Sticker
	local SH = MRP.SH

	if title ~= toolTitle then
		if toolTitle then St.Mark(SK_TOOL) end
		toolTitle = title
	end

	local cx = math.floor(ScrW() / 2)
	local bw, bh = SH(300), SH(10)
	local by = math.floor(ScrH() * B.HudBas - bh)
	local ly = by - SH(10)
	local ty = ly - SH(20)

	local p = St.Push(cx, ty, 1 + 0.18 * St.Bounce(St.Since(SK_TOOL), 0.35))
	St.Text(title, MRP.Font.HudTitle, cx, ty, col or MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	St.Pop(p)

	St.Text(line, MRP.Font.HudText, cx, ly, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	St.Bar(cx - bw / 2, by, bw, bh, tank, tank < 0.2 and MRP.Color.Warning or MRP.Color.OverlayText)
end

local function drawTool(ply, st)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= B.Classes.sprayer or not wep.GetTank then return end

	local title, line, col = hint(st, wep)
	local tank = math.Clamp(wep:GetTank() / 100, 0, 1)

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerTool, title, line, col, tank)
		return
	end

	local pad = S(14)
	surface.SetFont(MRP.Font.HudText)
	local lw = surface.GetTextSize(line)
	surface.SetFont(MRP.Font.HudTitle)
	local tw = surface.GetTextSize(title)

	local w = math.max(S(360), math.max(lw, tw) + pad * 2)
	local h = S(76)
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(ScrH() * B.HudBas - h)

	MRP.Draw.RoundedBox(x, y, w, h, S(10), MRP.Color.OverlayBg)
	draw.SimpleText(title, MRP.Font.HudTitle, x + pad, y + pad, col or MRP.Color.OverlayText)
	draw.SimpleText(line, MRP.Font.HudText, x + pad, y + pad + S(22), MRP.Color.OverlaySoft)

	 
	local bx, bw, bh = x + pad, w - pad * 2, S(6)
	local by = y + h - pad - bh
	MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, MRP.Color.OverlayTrack)
	if tank > 0.01 then
		MRP.Draw.RoundedBox(bx, by, math.max(bh, bw * tank), bh, bh / 2, tank < 0.2 and MRP.Color.Warning or MRP.Color.OverlayText)
	end
end

 
 
 

local lastFrame = RealTime()

hook.Add("HUDPaint", "MRP_Deratiseur.HUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local now = RealTime()
	local dt = math.min(now - lastFrame, 0.1)
	lastFrame = now

	local st = B.State
	if st and ply:Alive() then
		local screen = MRP.Sticker and MRP.Draw.Screen
		if st.state == "route" then
			if screen then screen(drawSiteMarker, st) else drawSiteMarker(st) end
		elseif screen then
			screen(drawPestMarkers, st, dt)
		else
			drawPestMarkers(st, dt)
		end
		drawCard(st, now, dt)
	end

	if ply:Alive() and B.IsExterminator(ply) then drawTool(ply, st) end

	drawFloaters()
end)

