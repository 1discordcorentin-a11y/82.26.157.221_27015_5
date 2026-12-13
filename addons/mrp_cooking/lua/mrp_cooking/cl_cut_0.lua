-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_cut.lua




















local C = MRP_Cooking
local G = C.Game

 
 
 

C.View = C.View or {}
local V = C.View

 
function V.Close(instant)
	local cur = V.current
	V.current = nil

	if IsValid(V.panel) then V.panel:Remove() end
	V.panel = nil

	if MRP.Overlay and MRP.Overlay.Has("mrp_cooking.view") then MRP.Overlay.Leave("mrp_cooking.view") end

	if MRP.Cam and MRP.Cam.Active() then
		MRP.Cam.Release(instant and { instant = true } or { duration = MRP.Duration.Base })
	end

	if cur and cur.onClose then cur.onClose(cur) end
end

 
local function typing(me)
	if IsValid(vgui.GetKeyboardFocus()) then return true end
	return IsValid(me) and me:IsTyping()
end

 
 
 
function V.Open(opts)
	V.Close(true)

	V.current = opts

	MRP.Cam.Take({ pos = opts.pos, ang = opts.ang, fov = opts.fov or 52, duration = MRP.Duration.Slow, drawviewer = false, hidePlayers = true })

	 
	 
	if MRP.Overlay then MRP.Overlay.Enter("mrp_cooking.view") end

	local pnl = vgui.Create("DPanel")
	pnl:SetSize(ScrW(), ScrH())
	pnl:SetPos(0, 0)
	pnl:MakePopup()
	pnl:SetKeyboardInputEnabled(false)
	pnl:SetCursor("blank")
	pnl.Paint = function(_, w, h) if opts.paint then opts.paint(w, h) end end
	pnl.OnMousePressed = function(_, code)
		local x, y = input.GetCursorPos()
		if opts.press then opts.press(code, x, y) end
	end
	pnl.OnMouseReleased = function(_, code)
		local x, y = input.GetCursorPos()
		if opts.release then opts.release(code, x, y) end
	end
	pnl.OnCursorMoved = function(_, x, y) if opts.move then opts.move(x, y) end end
	pnl.OnMouseWheeled = function(_, d) if opts.wheel then opts.wheel(d) end end
	 
	 
	 
	local jumpKey = input.GetKeyCode(input.LookupBinding("+jump") or "SPACE")
	if not jumpKey or jumpKey <= 0 then jumpKey = KEY_SPACE end
	local jumpArmed = false

	pnl.Think = function()
		local me = LocalPlayer()
		local ent = opts.ent

		 
		 
		 
		 
		if typing(me) then jumpArmed = false
		elseif not input.IsKeyDown(jumpKey) then jumpArmed = true
		elseif jumpArmed then
			jumpArmed = false
			if opts.quit then return opts.quit() end
			return V.Close()
		end

		 
		if gui.IsGameUIVisible() then
			gui.HideGameUI()
			return V.Close()
		end

		if not IsValid(ent) or not IsValid(me) or not me:Alive()
			or me:EyePos():DistToSqr(ent:WorldSpaceCenter()) > (opts.reach or 160) ^ 2 then
			return V.Close()
		end

		if opts.think then opts.think() end
	end

	V.panel = pnl
end

function V.Active(kind)
	return V.current ~= nil and (kind == nil or V.current.kind == kind)
end

 
 
hook.Add("CreateMove", "MRP_Cooking.View", function(cmd)
	if not V.current then return end
	cmd:ClearMovement()
	cmd:ClearButtons()
end)

 
 
 
hook.Add("PreDrawViewModel", "MRP_Cooking.View", function()
	if V.current then return true end
end)

hook.Add("PreDrawPlayerHands", "MRP_Cooking.View", function()
	if V.current then return true end
end)

 
 
 
if V.current or IsValid(V.panel) then V.Close(true) end







 
function V.Hint(w, h, text)
	local font = MRP.Font.HudStrong
	local tw = MRP.TextWidth(text, font) + MRP.SH(30)
	local th = MRP.SH(34)
	local x, y = (w - tw) / 2, h - th - MRP.SH(30)
	local r = MRP.SH(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, tw, th, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, tw, th, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text(text, font, w / 2, y + th / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
function V.Title(w, title, sub)
	MRP.Draw.TextShadow(title, MRP.Font.HudValue, w / 2, MRP.SH(34), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if sub then
		MRP.Draw.TextShadow(sub, MRP.Font.HudStrong, w / 2, MRP.SH(62), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
function V.Cursor(x, y, pressed)
	local r = MRP.S(pressed and 7 or 9)
	MRP.Draw.Circle(x, y, r + MRP.S(2), MRP.Color.OverlayBg)
	MRP.Draw.Circle(x, y, r, pressed and MRP.Color.Primary or MRP.Color.OverlayText)
end








function V.Button(r, label, hot, variant)
	local x, y, w, h = r[1], r[2], r[3], r[4]
	local rad = MRP.S(MRP.Radius.MD)
	local tint = variant == "success" and MRP.Color.Success or variant == "danger" and MRP.Color.Danger or nil
	local ink

	if variant == "primary" then
		MRP.Draw.GradientRounded(x, y, w, h, rad, hot and MRP.Grad.ActionHover or MRP.Grad.Action)
		ink = MRP.Color.OverlayInk
	elseif tint then
		MRP.Draw.RoundedBox(x, y, w, h, rad, MRP.Color.OverlayBg)
		MRP.Draw.RoundedBox(x, y, w, h, rad, MRP.Alpha(tint, hot and 70 or 40))
		ink = tint
	else
		MRP.Draw.RoundedBox(x, y, w, h, rad, MRP.Color.OverlayRaise)
		ink = MRP.Color.OverlayText
	end

	if hot and variant ~= "primary" then
		MRP.Draw.Outline(x, y, w, h, rad, MRP.S(MRP.Stroke.Thin), MRP.Color.Primary)
	end

	MRP.Draw.Text(label, MRP.Font.BodyStrong, x + w / 2, y + h / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
 
 

C.CutView = C.CutView or {}
local CV = C.CutView












local function knifeModel()
	local w = weapons.GetStored(C.KnifeClass)
	return w and w.WorldModel or "models/weapons/tfa_nmrih/w_me_kitknife.mdl"
end

C.CutKnife = { roll = -90, along = 5, lift = 1 }

 
 
local function frame(food)
	local mins, maxs = food:OBBMins(), food:OBBMaxs()
	local cx, cy = (mins.x + maxs.x) / 2, (mins.y + maxs.y) / 2
	local top = maxs.z * 0.8

	return {
		A = food:LocalToWorld(Vector(cx, mins.y, top)),
		B = food:LocalToWorld(Vector(cx, maxs.y, top)),
		F = food:LocalToWorld(Vector(maxs.x, cy, top)),
		K = food:LocalToWorld(Vector(mins.x, cy, top)),
		y0 = mins.y, y1 = maxs.y, x0 = mins.x, x1 = maxs.x, top = maxs.z,
	}
end

local function toScreen(v)
	local s = v:ToScreen()
	return s.x, s.y
end

 
local function intersect(ax, ay, bx, by, cx, cy, dx, dy)
	local rx, ry = bx - ax, by - ay
	local sx, sy = dx - cx, dy - cy
	local den = rx * sy - ry * sx
	if math.abs(den) < 1e-6 then return nil end

	local t = ((cx - ax) * sy - (cy - ay) * sx) / den
	local u = ((cx - ax) * ry - (cy - ay) * rx) / den
	if t < 0 or t > 1 or u < 0 or u > 1 then return nil end

	return t
end

 
 
 

local function send(board, formIndex, cuts, times)
	net.Start(C.Net.CutEnd)
		net.WriteEntity(board)
		net.WriteUInt(formIndex, 3)
		net.WriteUInt(math.min(#cuts, C.Limits.cuts), 5)
		for i = 1, math.min(#cuts, C.Limits.cuts) do
			net.WriteUInt(math.Clamp(math.floor(cuts[i] * 65535 + 0.5), 0, 65535), 16)
			net.WriteUInt(math.Clamp(math.floor(times[i] * 1000), 0, 1048575), 20)
		end
	net.SendToServer()
end

local function finish(abort)
	if not CV.active then return end
	CV.active = false

	if IsValid(CV.board) then
		if abort or #CV.cuts == 0 then
			send(CV.board, CV.formIndex, {}, {})
		else
			send(CV.board, CV.formIndex, CV.order, CV.times)
		end
	end

	V.Close()
end

C.FinishCutView = finish

local function openCut(board, food)
	local form, formIndex = C.CutForm(food:GetFoodID())
	if not form then return end
	local spot = board:LocalToWorld(C.Anchor.cut) + Vector(0, 0, 1.5)
	local camPos = spot + board:GetForward() * 12 + Vector(0, 0, 15)

	CV.active = true
	CV.board, CV.food = board, food
	CV.formIndex, CV.form = formIndex, form
	CV.cuts, CV.order, CV.times = {}, {}, {}
	CV.start = SysTime()
	CV.stroke = nil
	CV.chop = 0
	CV.mx, CV.my = ScrW() / 2, ScrH() / 2
	CV.done = nil

	V.Open({
		kind = "cut", ent = board, reach = 140,
		quit = function() finish(false) end,
		pos = camPos, ang = (spot - camPos):Angle(), fov = 50,

		press = function(code, x, y)
			if code == MOUSE_RIGHT then return finish(false) end
			if code ~= MOUSE_LEFT or CV.done then return end
			CV.stroke = { x0 = x, y0 = y, x1 = x, y1 = y }
		end,

		move = function(x, y)
			CV.mx, CV.my = x, y
			if CV.stroke then CV.stroke.x1, CV.stroke.y1 = x, y end
		end,

		release = function(code, x, y)
			if code ~= MOUSE_LEFT or not CV.stroke then return end
			local s = CV.stroke
			CV.stroke = nil
			if not IsValid(CV.food) then return end

			local fr = frame(CV.food)
			local ax, ay = toScreen(fr.A)
			local bx, by = toScreen(fr.B)
			local fx, fy = toScreen(fr.F)
			local kx, ky = toScreen(fr.K)

			 
			 
			local t = intersect(ax, ay, bx, by, s.x0, s.y0, x, y)
			local len = math.sqrt((x - s.x0) ^ 2 + (y - s.y0) ^ 2)
			local depth = math.sqrt((fx - kx) ^ 2 + (fy - ky) ^ 2)
			local axis = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)

			if not t or len < math.max(depth * 0.7, MRP.S(30)) then return end

			local cos = math.abs(((bx - ax) * (x - s.x0) + (by - ay) * (y - s.y0)) / (axis * len))
			if cos > 0.7 then return end

			 
			for _, c in ipairs(CV.cuts) do
				if math.abs(c - t) < 0.015 then return end
			end

			CV.order[#CV.order + 1] = t
			CV.times[#CV.times + 1] = SysTime() - CV.start
			CV.cuts[#CV.cuts + 1] = t
			table.sort(CV.cuts)
			CV.chop = CurTime()

			if IsValid(CV.food) then
				C.PlayAt(CV.food:GetFoodID() == "tomate" and "ChopTomato" or "Chop", CV.food:WorldSpaceCenter())
			end

			if #CV.cuts >= CV.form.cuts then CV.done = CurTime() end
		end,

		think = function()
			if CV.done and CurTime() - CV.done > 0.5 then finish(false) end
			if not IsValid(CV.food) or CV.food:GetForm() ~= "" then finish(true) end
		end,

		paint = function(w, h)
			if not IsValid(CV.food) then return end

			local fr = frame(CV.food)

			 
			 
			 
			local thin, thick = MRP.S(3), MRP.S(6)
			for _, u in ipairs(G.IdealCuts(CV.form.cuts)) do
				local near = false
				for _, c in ipairs(CV.cuts) do if math.abs(c - u) < 0.04 then near = true end end

				local p = LerpVector(u, fr.A, fr.B)
				local x1, y1 = toScreen(p + (fr.F - fr.K) * 0.6)
				local x2, y2 = toScreen(p - (fr.F - fr.K) * 0.6)
				local col = near and MRP.Color.Success or MRP.Brand.Coral
				local steps = 8
				for k = 0, steps - 1, 2 do
					local ax, ay = x1 + (x2 - x1) * k / steps, y1 + (y2 - y1) * k / steps
					local bx, by = x1 + (x2 - x1) * (k + 1) / steps, y1 + (y2 - y1) * (k + 1) / steps
					MRP.Draw.Stroke(ax, ay, bx, by, thick, MRP.Alpha(MRP.Brand.Ink, 200), true)
					MRP.Draw.Stroke(ax, ay, bx, by, thin, col, true)
				end
			end

			 
			local s = CV.stroke
			if s then
				MRP.Draw.Stroke(s.x0, s.y0, s.x1, s.y1, thick, MRP.Alpha(MRP.Brand.Ink, 200), true)
				MRP.Draw.Stroke(s.x0, s.y0, s.x1, s.y1, thin, MRP.Brand.Peach, true)
			end

			local left = CV.form.cuts - #CV.cuts
			V.Title(w, ("%s : %s"):format(CV.form.verb, C.Foods[CV.food:GetFoodID()].name),
				left > 0 and ("Coup %d sur %d"):format(#CV.cuts + 1, CV.form.cuts) or "Terminé")
			V.Hint(w, h, "Clic enfoncé, glissez en travers de l'ingrédient ; {touche:+jump} ou clic droit : terminer ; Échap : annuler")
			V.Cursor(CV.mx, CV.my, s ~= nil)
		end,

		onClose = function()
			if CV.active then
				CV.active = false
				if IsValid(CV.board) then send(CV.board, CV.formIndex, {}, {}) end
			end
			if IsValid(CV.knife) then CV.knife:Remove() end
			CV.knife = nil
		end,
	})
end

net.Receive(C.Net.CutBegin, function()
	local board = net.ReadEntity()
	local food = net.ReadEntity()
	if not IsValid(board) or not IsValid(food) then return end
	openCut(board, food)
end)

 
 
 







hook.Add("PostDrawTranslucentRenderables", "MRP_Cooking.CutKnife", function(depth, sky)
	if depth or sky or not CV.active or not IsValid(CV.food) or not IsValid(CV.board) then return end

	local fr = frame(CV.food)
	local ax, ay = toScreen(fr.A)
	local bx, by = toScreen(fr.B)
	local fx, fy = toScreen(fr.F)
	local kx, ky = toScreen(fr.K)

	 
	local function project(px, py, x0, y0, x1, y1)
		local dx, dy = x1 - x0, y1 - y0
		local l2 = dx * dx + dy * dy
		if l2 < 1 then return 0.5 end
		return ((px - x0) * dx + (py - y0) * dy) / l2
	end

	local u = math.Clamp(project(CV.mx, CV.my, ax, ay, bx, by), -0.4, 1.4)
	local v = math.Clamp(project(CV.mx, CV.my, kx, ky, fx, fy), -0.6, 1.6)

	local along = CV.food:GetAngles():Right() * -1
	local across = CV.food:GetAngles():Forward()
	local center = LerpVector(0.5, fr.A, fr.B)
	local pos = center + along * ((fr.y1 - fr.y0) * (u - 0.5)) + across * ((fr.x1 - fr.x0) * (v - 0.5))

	 
	local lift = 3.2
	if CV.stroke then
		local s = CV.stroke
		local progress = math.Clamp(math.sqrt((s.x1 - s.x0) ^ 2 + (s.y1 - s.y0) ^ 2) / math.max(1, math.sqrt((fx - kx) ^ 2 + (fy - ky) ^ 2)), 0, 1)
		lift = 1.4 - progress * 1.6
	end
	local chop = CurTime() - CV.chop
	if chop < 0.15 then lift = math.min(lift, -1.2 + chop * 10) end

	if not IsValid(CV.knife) then
		CV.knife = ClientsideModel(knifeModel(), RENDERGROUP_OPAQUE)
		if not IsValid(CV.knife) then return end
		CV.knife:SetNoDraw(true)
	end

	 
	 
	 
	local tune = C.CutKnife
	local back = -CV.board:GetForward()
	local up = CV.board:GetUp()
	local ang = up:Cross(back):AngleEx(back)
	if tune.roll ~= 0 then ang:RotateAroundAxis(back, tune.roll) end

	CV.knife:SetPos(pos + Vector(0, 0, fr.top * 0.2 + lift + tune.lift) - back * tune.along)
	CV.knife:SetAngles(ang)
	CV.knife:SetupBones()
	CV.knife:DrawModel()
end)

concommand.Add("mrp_cooking_knife_tune", function(_, _, args)
	local t = C.CutKnife
	if args[1] and t[args[1]] ~= nil then t[args[1]] = tonumber(args[2]) or t[args[1]] end
	print("couteau de la decoupe :", t.roll, t.along, t.lift)
end)

