-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_admin.lua























local M = MRP_Miner

local OP_LIST, OP_PLACE, OP_REMOVE, OP_REMOVE_AIMED, OP_RELOAD = 0, 1, 2, 3, 4
local OP_MOVE = 5    

M.PlacedList = M.PlacedList or {}

local ed    
local moveTrace

local function admin(op, write)
	net.Start(ed and ed.mode == "build" and "mrp_miner.Build" or "mrp_miner.Admin")
		net.WriteUInt(op, 3)
		if write then write() end
	net.SendToServer()
end

local function placeName(kind, variant)
	if kind == "rock" then
		return variant == M.STONE and "Rocher" or ("Gisement de " .. string.lower((M.Ores[variant] or M.Ores[1]).name))
	end
	if kind == "part" then return (M.Parts[variant] or M.Parts[1]).name end
	return M.Placeable[kind] and M.Placeable[kind].name or kind
end

 
local function buildCatalog()
	local out = {}
	local allowed = {}
	for _, b in ipairs(M.BuildKinds or {}) do allowed[b.kind] = true end
	for _, k in ipairs({ { "crusher", "Concasseur" }, { "smelter", "Fonderie" }, { "press", "Presse à lingots" }, { "packer", "Emballeur" }, { "splitter", "Répartiteur" }, { "hub", "Centrale de tri" }, { "plant", "Centrale à charbon" }, { "pole", "Poteau électrique" } }) do
		if allowed[k[1]] then out[#out + 1] = { kind = k[1], variant = 1, name = k[2] } end
	end
	for i, part in ipairs(M.Parts) do
		if not part.hidden then out[#out + 1] = { kind = "part", variant = i, name = part.name } end
	end
	for _, it in ipairs(out) do
		it.model = M.PlaceModel(it.kind, it.variant)
		it.price = M.Int("build_price_" .. it.kind)
		it.sub = it.price > 0 and MRP.Money(it.price) or "Gratuit"
	end
	return out
end

 
local function catalog(mode)
	if mode == "build" then return buildCatalog() end
	local out = {
		{ kind = "rock", variant = M.STONE, name = "Rocher", sub = "Filons au hasard", material = M.StoneMaterial },
	}
	for i, o in ipairs(M.Ores) do
		out[#out + 1] = { kind = "rock", variant = i, name = o.name, sub = "Gisement" }
	end
	out[#out + 1] = { kind = "coal", variant = 1, name = "Charbon", sub = "Gisement - combustible", material = M.CoalMaterial }
	out[#out + 1] = { kind = "plant", variant = 1, name = "Centrale à charbon", sub = "Électricité" }
	out[#out + 1] = { kind = "pole", variant = 1, name = "Poteau électrique", sub = "Électricité" }
	out[#out + 1] = { kind = "crusher", variant = 1, name = "Concasseur", sub = "Machine" }
	out[#out + 1] = { kind = "smelter", variant = 1, name = "Fonderie", sub = "Machine" }
	out[#out + 1] = { kind = "press", variant = 1, name = "Presse", sub = "Machine" }
	out[#out + 1] = { kind = "packer", variant = 1, name = "Emballeur", sub = "Met les lingots en caisse" }
	out[#out + 1] = { kind = "buyer", variant = 1, name = "Négociant", sub = "PNJ" }
	out[#out + 1] = { kind = "splitter", variant = 1, name = "Répartiteur", sub = "Tri des minerais" }
	out[#out + 1] = { kind = "hub", variant = 1, name = "Centrale", sub = "Tri général" }
	for i, part in ipairs(M.Parts) do
		if not part.hidden then out[#out + 1] = { kind = "part", variant = i, name = part.name, sub = part.sub } end
	end
	for _, it in ipairs(out) do
		it.model = it.variant == M.STONE and M.Model("rock", 1) or M.PlaceModel(it.kind, it.variant)
	end
	return out
end

 
 
 
 
 
 
 
 
 

local ATLAS, CELL = 1024, 128
local PER_ROW = ATLAS / CELL
local atlasMat
local atlases = {}    

 
 
 
 
function M.RenderIconAtlas(name, items, zoom)
	zoom = zoom or 1
	local a = atlases[name]
	if not a then
		local rt = GetRenderTargetEx(name, ATLAS, ATLAS, RT_SIZE_NO_CHANGE,
			MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
		a = { rt = rt, mat = CreateMaterial(name, "UnlitGeneric", {
			["$basetexture"] = rt:GetName(), ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
		}) }
		atlases[name] = a
	end
	local atlasRT = a.rt

	 
	local bg = MRP.Color.OverlayRaise
	render.PushRenderTarget(atlasRT)
	render.Clear(bg.r, bg.g, bg.b, 255, true, true)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.42, 0.42, 0.45)
	render.SetModelLighting(BOX_TOP, 1, 1, 1)
	render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
	render.SetModelLighting(BOX_RIGHT, 0.65, 0.65, 0.68)

	for i, it in ipairs(items) do
		local e = ClientsideModel(it.model, RENDERGROUP_OPAQUE)
		if IsValid(e) then
			e:SetNoDraw(true)
			if it.material then e:SetMaterial(it.material) end
			if e:SkinCount() > M.S_READY then e:SetSkin(M.S_READY) end    
			e:SetAngles(Angle(0, 25, 0))
			e:SetupBones()

			local mn, mx = e:GetRenderBounds()
			local size = math.max((mx - mn):Length(), 8)
			local center = e:LocalToWorld((mn + mx) / 2)
			local eye = center + Vector(size * 0.95, size * 0.95, size * 0.7) * zoom
			local x, y = ((i - 1) % PER_ROW) * CELL, math.floor((i - 1) / PER_ROW) * CELL

			cam.Start3D(eye, (center - eye):Angle(), 30, x, y, CELL, CELL, 1, size * 6 * zoom)
				e:DrawModel()
			cam.End3D()
			e:Remove()
		end
	end

	render.SuppressEngineLighting(false)
	render.PopRenderTarget()
	return a.mat
end

local function renderIcons(items)
	atlasMat = M.RenderIconAtlas("mrp_miner_editor_icons", items)
end

 
function M.DrawEditorIcon(i, x, y, size, mat)
	mat = mat or atlasMat
	if not mat then return end
	local u, v = ((i - 1) % PER_ROW) * CELL / ATLAS, math.floor((i - 1) / PER_ROW) * CELL / ATLAS
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(x, y, size, size, u, v, u + CELL / ATLAS, v + CELL / ATLAS)
end

 
 
 

local TILE_W, TILE_H, GAP, PAD = 132, 150, 10, 12

local function buildBar()
	local bar = vgui.Create("Panel")
	bar:SetMouseInputEnabled(false)
	bar:SetKeyboardInputEnabled(false)
	bar:SetZPos(-10)

	local canvas = vgui.Create("Panel", bar)
	canvas:SetMouseInputEnabled(false)
	bar.Canvas = canvas
	bar.Scroll = 0

	bar.Tiles = {}
	for i, it in ipairs(ed.items) do
		local tile = vgui.Create("Panel", canvas)
		tile:SetMouseInputEnabled(false)

		tile.Item = i
		function tile:Paint(w, h)
			local selected = ed and ed.sel == i
			local r = MRP.S(MRP.Radius.LG)

			 
			 
			local sticker = MRP.Sticker ~= nil

			MRP.Draw.RoundedBox(0, 0, w, h, r, sticker and MRP.Color.OverlayBg or MRP.Color.OverlayRaise)
			if selected then
				 
				MRP.Draw.GradientOutline(0, 0, w, h, r, MRP.S(2), MRP.Grad.Brand)
			elseif sticker then
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(1), MRP.Brand.Paper)
			else
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(1), MRP.Color.OverlayBorder)
			end

			 
			local sz = math.min(w - MRP.S(24), h - MRP.S(56))
			M.DrawEditorIcon(i, (w - sz) / 2, MRP.S(14), sz)

			local pad = MRP.S(8)
			MRP.Draw.Text(i <= 10 and tostring(i % 10) or "", MRP.Font.WorldMicro, pad, pad, MRP.Sticker and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted)
			MRP.Draw.Text(it.name, MRP.Font.WorldBodyStrong, w / 2, h - MRP.S(30), selected and MRP.Color.OverlayText or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(it.sub, MRP.Font.WorldMicro, w / 2, h - MRP.S(13), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		bar.Tiles[i] = tile
	end

	function bar:Paint(w, h)
		 
		if not MRP.Sticker then
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.XL), MRP.Color.OverlayBg)
			MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.XL), MRP.S(1), MRP.Color.OverlayBorder)
		end

		 
		local cw = self.Canvas:GetWide()
		local view = w - MRP.S(PAD) * 2
		if cw > view then
			local th = MRP.S(3)
			local tw = math.max(MRP.S(40), view * view / cw)
			local tx = MRP.S(PAD) + (view - tw) * (self.Scroll / (cw - view))
			MRP.Draw.RoundedBox(MRP.S(PAD), h - MRP.S(7), view, th, th / 2, MRP.Color.OverlayTrack)
			MRP.Draw.RoundedBox(tx, h - MRP.S(7), tw, th, th / 2, MRP.Color.OverlayText)
		end
	end

	function bar:Think()
		local tw, th, gap, pad = MRP.S(TILE_W), MRP.S(TILE_H), MRP.S(GAP), MRP.S(PAD)
		local n = #self.Tiles
		local full = n * tw + (n - 1) * gap
		local w = math.min(full + pad * 2, ScrW() - MRP.S(80))
		local h = th + pad * 2

		if self:GetWide() ~= w or self:GetTall() ~= h then self:SetSize(w, h) end
		local bx, by = (ScrW() - w) / 2, ScrH() - h - MRP.S(24)
		local cx, cy = self:GetPos()
		if cx ~= bx or cy ~= by then self:SetPos(bx, by) end

		 
		if self.laidW ~= w or self.laidTW ~= tw then
			self.laidW, self.laidTW = w, tw
			self.Canvas:SetSize(full, th)
			for i, tile in ipairs(self.Tiles) do
				tile:SetSize(tw, th)
				tile:SetPos((i - 1) * (tw + gap), 0)
			end
		end

		 
		local view = w - pad * 2
		local target = 0
		if full > view and ed then
			local center = (ed.sel - 0.5) * (tw + gap)
			target = math.Clamp(center - view / 2, 0, full - view)
		end
		self.Scroll = Lerp(math.min(1, FrameTime() * 12), self.Scroll, target)
		self.Canvas:SetPos(pad - self.Scroll, pad)
	end

	return bar
end

 
 
 

local function setGhost()
	if IsValid(ed.ghost) then ed.ghost:Remove() end

	local it = ed.items[ed.sel]
	local ghost = ClientsideModel(it.model, RENDERGROUP_TRANSLUCENT)
	if IsValid(ghost) then
		 
		 
		ghost:SetNoDraw(true)
		ghost:DrawShadow(false)
		if it.material then ghost:SetMaterial(it.material) end
		 
		if ghost:SkinCount() > M.S_READY then ghost:SetSkin(M.S_READY) end
	end
	ed.ghost = ghost
end

local function select(i)
	local n = #ed.items
	i = ((i - 1) % n) + 1
	if i == ed.sel then return end
	ed.sel = i
	setGhost()
	surface.PlaySound("ui/buttonrollover.wav")
end

local function rot2(v, yaw)
	local r = math.rad(yaw)
	local c, s = math.cos(r), math.sin(r)
	return Vector(v.x * c - v.y * s, v.x * s + v.y * c, 0)
end







local MAGNET = 80       

 
local RAMP_OF = { hopper = "conveyor_rise", crusher_in = "conveyor_rise_c" }

local function rampName(type)
	for _, part in ipairs(M.Parts) do
		if part.id == RAMP_OF[type] then return part.name end
	end
end

local function findSnap(it, hit)
	ed.wrongRamp = nil
	local mine = M.PortsOf(it.kind, it.variant)
	if not mine then return nil end

	local found, wrong = {}, nil

	for _, p in ipairs(M.PlacedList) do
		local theirs = p.id ~= ed.moveId and M.PortsOf(p.kind, p.variant)
		if theirs and p.pos:DistToSqr(hit) < 300 * 300 then
			for _, wp in ipairs(theirs) do
				local d = (p.pos + M.Rot2(wp.pos, p.yaw) - hit):Length2DSqr()
				if d < MAGNET * MAGNET then
					for _, gp in ipairs(mine) do
						if gp.type == wp.type then
							local pos, yaw = M.SnapPose(p.pos, p.yaw, wp, gp)
							found[#found + 1] = { pos = pos, yaw = yaw, d = d }
						elseif RAMP_OF[gp.type] and RAMP_OF[wp.type] then
							 
							 
							wrong = rampName(it.kind == "part" and wp.type or gp.type)
						end
					end
				end
			end
		end
	end

	if #found == 0 then
		ed.wrongRamp = wrong
		return nil
	end
	table.sort(found, function(a, b) return a.d < b.d end)

	 
	local near = {}
	for _, f in ipairs(found) do
		if f.d <= found[1].d + 1 then near[#near + 1] = f end
	end

	return near[(math.floor(ed.turn / 15) % #near) + 1]
end

 
 
moveTrace = function(me)
	local filter = { me }
	if IsValid(ed.moveEnt) then
		filter[2] = ed.moveEnt
		for _, c in ipairs(ed.moveEnt:GetChildren()) do filter[#filter + 1] = c end
	end
	return util.TraceLine({ start = me:EyePos(), endpos = me:EyePos() + me:GetAimVector() * 4096, filter = filter })
end

local function aimYaw(tr)
	 
	return (LocalPlayer():GetPos() - tr.HitPos):Angle().y + ed.turn
end

 
 
 

local hint = { icon = "pin", maxWidth = 640 }

function M.StopEditor()
	if not ed then return end
	if IsValid(ed.ghost) then ed.ghost:Remove() end
	if IsValid(ed.bar) then ed.bar:Remove() end
	ed = nil
	hook.Remove("Think", "MRP_Miner.Editor")
	hook.Remove("PlayerBindPress", "MRP_Miner.Editor")
	hook.Remove("HUDPaint", "MRP_Miner.Editor")
	hook.Remove("PostDrawTranslucentRenderables", "MRP_Miner.EditorGhost")
end

function M.EditorActive() return ed ~= nil end

 
 
function M.QuitEditor()
	local wep = LocalPlayer():GetActiveWeapon()
	if IsValid(wep) and (wep:GetClass() == M.ToolClass or wep:GetClass() == M.KitClass) then wep.mrpClosed = true end
	M.StopEditor()
end

 
 
 
local function useKey()
	local name = input.LookupBinding("+use") or "e"
	return input.GetKeyCode(name)
end

 
local function myCount(kind)
	local n = 0
	for _, p in ipairs(M.PlacedList) do
		if p.mine and p.kind == kind then n = n + 1 end
	end
	return n
end

M.MyBuildCount = myCount

 
 
local function buildBlock(it)
	if ed.mode ~= "build" or ed.moveId then return nil end
	local max = M.Int("build_max_" .. it.kind)
	if myCount(it.kind) >= max then return ("maximum atteint (%d)"):format(max) end
	if it.price > 0 and not (MRP.PeutPayer and MRP.PeutPayer(LocalPlayer(), it.price) or LocalPlayer():canAfford(it.price)) then return "pas assez d'argent" end
	return nil
end










 
 
 
local function leave(why)
	local cb = ed and ed.onLeave
	M.StopEditor()
	if cb then cb(why) end
end

function M.StartEditor(mode, opts)
	M.StopEditor()

	mode = mode == "build" and "build" or "admin"
	ed = { mode = mode, items = catalog(mode), sel = 1, turn = 0 }
	if opts and opts.item then
		ed.items, ed.single, ed.onLeave = { opts.item }, true, opts.onLeave
		if opts.move then ed.moveId, ed.moveEnt = opts.move.id, opts.move.ent end
	end
	local key = useKey()
	ed.useDown = key and key > 0 and input.IsKeyDown(key) or false
	if not ed.single then
		ed.bar = buildBar()
		 
		ed.iconsPending = true
	end
	setGhost()
	 
	 
	if not ed.single then admin(OP_LIST) end

	hook.Add("Think", "MRP_Miner.Editor", function()
		local me = LocalPlayer()
		if not ed or not IsValid(me) or not me:Alive() then return M.StopEditor() end

		local key = useKey()
		if key and key > 0 then
			local down = input.IsKeyDown(key)
			if down and not ed.useDown and not gui.IsGameUIVisible() and not IsValid(vgui.GetKeyboardFocus()) then
				ed.useDown = true
				return M.QuitEditor()
			end
			ed.useDown = down
		end

		if not IsValid(ed.ghost) then return end

		local tr = ed.moveId and moveTrace(me) or me:GetEyeTrace()
		local range = ed.mode == "build" and M.Num("build_range") or 1500
		local ok = tr.Hit and tr.HitNormal.z >= 0.7 and tr.HitPos:DistToSqr(me:EyePos()) <= range * range
		local yaw = aimYaw(tr)
		local it = ed.items[ed.sel]
		local pos = tr.HitPos

		ed.snap = tr.Hit and findSnap(it, tr.HitPos) or nil
		if ed.snap then
			pos, yaw, ok = ed.snap.pos, ed.snap.yaw, true
		end

		ed.block = buildBlock(it)
		if ed.block then ok = false end
		ed.ok = ok
		ed.yaw = yaw
		ed.ghost:SetPos(pos)
		ed.ghost:SetAngles(Angle(0, yaw, 0))
	end)

	 
	hook.Add("PostDrawTranslucentRenderables", "MRP_Miner.EditorGhost", function(_, sky)
		if sky or not ed or not IsValid(ed.ghost) then return end
		local c = ed.ok and MRP.Color.Success or MRP.Color.Danger
		render.SetBlend(0.45)
		render.SetColorModulation(0.55 + 0.45 * c.r / 255, 0.55 + 0.45 * c.g / 255, 0.55 + 0.45 * c.b / 255)
		ed.ghost:SetupBones()
		ed.ghost:DrawModel()
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
	end)

	hook.Add("PlayerBindPress", "MRP_Miner.Editor", function(_, bind, pressed)
		if not ed then return end
		bind = string.lower(bind)

		local slot = tonumber(string.match(bind, "^slot(%d+)$") or "")
		if slot then
			 
			if pressed and ed.items[slot] then select(slot) end
			return true
		end

		 
		local shift = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
		 
		if string.find(bind, "invprev", 1, true) then
			if pressed then if shift or ed.single then ed.turn = ed.turn - 15 else select(ed.sel - 1) end end
			return true
		elseif string.find(bind, "invnext", 1, true) then
			if pressed then if shift or ed.single then ed.turn = ed.turn + 15 else select(ed.sel + 1) end end
			return true
		elseif string.find(bind, "+attack2", 1, true) then
			if pressed then
				if ed.single then leave("cancel") else admin(OP_REMOVE_AIMED) end
			end
			return true
		elseif string.find(bind, "+attack", 1, true) then
			 
			 
			if pressed and ed.ok and CurTime() >= (ed.nextPlace or 0) then
				ed.nextPlace = CurTime() + 0.45
				local it = ed.items[ed.sel]
				local snap = ed.snap
				local yaw = snap and snap.yaw or aimYaw(ed.moveId and moveTrace(LocalPlayer()) or LocalPlayer():GetEyeTrace())
				if ed.moveId then
					local id = ed.moveId
					admin(OP_MOVE, function()
						net.WriteUInt(id, 32)
						net.WriteFloat(yaw)
						net.WriteBool(snap ~= nil)
						if snap then net.WriteVector(snap.pos) end
					end)
				else
					admin(OP_PLACE, function()
						MRP.Net.WriteString(it.kind, 16)
						net.WriteUInt(it.variant, 4)
						net.WriteFloat(yaw)
						net.WriteBool(snap ~= nil)
						if snap then net.WriteVector(snap.pos) end
					end)
				end
				 
				if ed.single then leave("placed") end
			end
			return true
		elseif string.find(bind, "+reload", 1, true) then
			if pressed then
				local back = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
				ed.turn = ed.turn + (back and -15 or 15)
			end
			return true
		elseif string.find(bind, "+use", 1, true) then
			if pressed then M.QuitEditor() end
			return true
		end
	end)

	hook.Add("HUDPaint", "MRP_Miner.Editor", function()
		if ed and ed.iconsPending then
			ed.iconsPending = false
			renderIcons(ed.items)
		end
		if not ed or not MRP.World or not MRP.World.DrawPlate then return end

		local it = ed.items[ed.sel]
		local count = {}
		for _, p in ipairs(M.PlacedList) do count[p.kind] = (count[p.kind] or 0) + 1 end

		local quit = MRP.Keys.Bind("+use")
		local turn = MRP.Keys.Bind("+reload")
		if ed.moveId then
			hint.title = ("Déplacer : %s%s"):format(placeName(it.kind, it.variant), ed.snap and " - raccordé" or "")
			hint.subtitle = ("Clic : poser ici (sans frais), clic droit : annuler, %s ou molette : tourner, %s : ranger l'outil, visez un point blanc pour raccorder"):format(turn, quit)
		elseif ed.single then
			hint.title = ("%s - %s - vous en avez %d/%d%s"):format(placeName(it.kind, it.variant), it.sub, myCount(it.kind), M.Int("build_max_" .. it.kind), ed.snap and " - raccordé" or "")
			hint.subtitle = (ed.block and ("Impossible : " .. ed.block .. " - ") or "") .. ("Clic : construire, clic droit : retour au menu, %s ou molette : tourner, %s : ranger l'outil, visez un point blanc pour raccorder"):format(turn, quit)
		elseif ed.mode == "build" then
			hint.title = ("Construction - %s - %s - vous en avez %d/%d%s"):format(placeName(it.kind, it.variant), it.sub, myCount(it.kind), M.Int("build_max_" .. it.kind), ed.snap and " - raccordé" or "")
			hint.subtitle = (ed.block and ("Impossible : " .. ed.block .. " - ") or "") .. ("Clic : construire, clic droit : reprendre la vôtre (%d %% rendus), molette : choisir, %s ou Maj + molette : tourner, %s : quitter, visez un point blanc pour raccorder"):format(
				M.Int("build_refund"), turn, quit)
		else
			hint.title = "Éditeur de mine - " .. placeName(it.kind, it.variant) .. (ed.snap and " - raccordé" or "")
			hint.subtitle = ("Clic : poser, clic droit : retirer, molette : choisir, %s : tourner, %s : quitter, visez un point blanc pour raccorder - posés : %d gisements, %d concasseurs, %d fonderies, %d presses, %d négociants"):format(
				turn, quit, count.rock or 0, count.crusher or 0, count.smelter or 0, count.press or 0, count.buyer or 0)
		end
		if ed.wrongRamp then hint.subtitle = "Ici, il faut la " .. ed.wrongRamp .. " - " .. hint.subtitle end
		hint.tone = ed.ok and "success" or "danger"

		 
		 
		local mine = M.PortsOf(it.kind, it.variant)
		if mine then
			local types = {}
			for _, gp in ipairs(mine) do types[gp.type] = true end

			local eye = LocalPlayer():EyePos()
			for _, p in ipairs(M.PlacedList) do
				local theirs = M.PortsOf(p.kind, p.variant)
				if theirs and p.pos:DistToSqr(eye) < 900 * 900 then
					for _, wp in ipairs(theirs) do
						if types[wp.type] then
							local at = (p.pos + M.Rot2(wp.pos, p.yaw) + Vector(0, 0, wp.z or 10)):ToScreen()
							if at.visible then
								 
								if MRP.Sticker then
									MRP.Sticker.Circle(at.x, at.y, MRP.S(5), ed.snap and MRP.Color.Success or MRP.Color.OverlayBg)
								else
									MRP.Draw.Circle(at.x, at.y, MRP.S(7), MRP.Color.OverlayBg)
									MRP.Draw.Circle(at.x, at.y, MRP.S(4), ed.snap and MRP.Color.OverlayText or MRP.Color.OverlaySoft)
								end
							end
						end
					end
				end
			end
		end

		local w, h = MRP.World.PlateWidth(hint), MRP.World.PlateHeight(hint)
		local top = IsValid(ed.bar) and ed.bar:GetY() or ScrH()
		MRP.World.DrawPlate((ScrW() - w) / 2, top - h - MRP.S(12), hint, 255)
	end)

	surface.PlaySound("buttons/button14.wav")
end

 
function M.OpenAdmin()
	if ed then return M.StopEditor() end

	if not MRP.HasAccess(LocalPlayer(), M.Privilege) then
		return MRP.Notify("Réservé aux administrateurs de la mine.", "danger")
	end

	 
	for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(p) and p.SetSubtitle and p.Close and p:IsVisible() then p:Close() end
	end

	M.StartEditor()
end

net.Receive("mrp_miner.Placed", function()
	local n = net.ReadUInt(10)
	local out = {}

	for i = 1, n do
		out[i] = {
			id = net.ReadUInt(32),
			kind = net.ReadString(),
			variant = net.ReadUInt(4),
			pos = net.ReadVector(),
			yaw = net.ReadFloat(),
			mine = net.ReadBool(),
		}
	end

	M.PlacedList = out
end)

concommand.Add("mrp_miner_menu", function() M.OpenAdmin() end)

 
 
 
if file.Exists("mrp_miner/cl_kit.lua", "LUA") then include("mrp_miner/cl_kit.lua") end

