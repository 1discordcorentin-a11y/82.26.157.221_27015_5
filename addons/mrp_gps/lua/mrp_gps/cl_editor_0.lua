-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/cl_editor.lua
























local Ed = MRP_GPS.Editor or {}

MRP_GPS.Editor = Ed

local L = MRP_GPS.Limits
local Geo = MRP_GPS.Geo
local Rules = MRP_GPS.Rules
local NET = MRP_GPS.Net

local SHOW = CreateClientConVar("mrp_gps_show", "0", false, false,
	"Afficher les tracés du GPS sans tenir l'outil (administration)")

local GRAB_DIST = 96           
local DRAW_DIST = 12000        
local LABEL_DIST = 8000

 
 
 

function Ed.Holding()
	local me = LocalPlayer()

	if not IsValid(me) then return false end

	local w = me:GetActiveWeapon()

	return IsValid(w) and w:GetClass() == "mrp_gps_tool"
end

local function check()
	local d = Ed.Draft

	if not d then
		Ed.Check = nil
		return
	end

	local shape, err = Rules.Clean(d)

	Ed.Check = { ok = shape ~= nil, err = err }
end

 
function Ed.Changed(dirty)
	if dirty ~= false then Ed.Dirty = true end

	check()

	if IsValid(Ed.Panel) then Ed.Panel:Sync() end
end

function Ed.New(kind)
	kind = MRP_GPS.Kinds[kind] and kind or "zone"

	Ed.Draft = {
		kind = kind,
		name = "",
		accent = MRP_GPS.AccentDefault[kind],
		prio = 0,
		width = L.WidthDef,
		ptype = kind == "poi" and "autre" or nil,
		pts = {},
	}

	Ed.Grab = nil
	Ed.Dirty = false
	Ed.Changed(false)
end

 
function Ed.Load(shape)
	local pts = {}

	for i, p in ipairs(shape.pts) do pts[i] = { p[1], p[2], p[3] or 0 } end

	Ed.Draft = {
		id = shape.id,
		kind = shape.kind,
		name = shape.name,
		accent = shape.accent,
		prio = shape.prio or 0,
		width = shape.width or L.WidthDef,
		ptype = shape.ptype,
		zmin = shape.zmin,
		zmax = shape.zmax,
		pts = pts,
	}

	Ed.Grab = nil
	Ed.Dirty = false
	Ed.Changed(false)
end

 
function Ed.Replace(fn)
	if not (Ed.Dirty and Ed.Draft and #Ed.Draft.pts > 0) then return fn() end

	MRP.Confirm("Abandonner le tracé en cours",
		"Le tracé en cours n'est pas enregistré. Le remplacer quand même ?", fn,
		{ confirmLabel = "Remplacer", variant = "danger" })
end

 
 
 

 
 
 
local function nearestVertex(pos, dist)
	local best, bestD, bestShape, bestIndex = nil, dist * dist, nil, nil

	local function try(p, shape, i)
		local v = Vector(p[1], p[2], p[3] or 0)
		local d = v:DistToSqr(pos)

		if d < bestD then best, bestD, bestShape, bestIndex = v, d, shape, i end
	end

	for _, s in ipairs(MRP_GPS.Shapes()) do
		if not (Ed.Draft and Ed.Draft.id == s.id) then
			for i, p in ipairs(s.pts) do try(p, s, i) end
		end
	end

	if Ed.Draft then
		for i, p in ipairs(Ed.Draft.pts) do
			if i ~= Ed.Grab then try(p, Ed.Draft, i) end
		end
	end

	return best, bestShape, bestIndex
end

 
 
 
 
function Ed.Aim()
	local me = LocalPlayer()
	local start = me:EyePos()

	local tr = util.TraceLine({
		start = start,
		endpos = start + me:GetAimVector() * 30000,
		filter = me,
		mask = MASK_PLAYERSOLID_BRUSHONLY,
	})

	if not tr.Hit or tr.HitSky then return nil end

	local pos = tr.HitPos

	if not me:KeyDown(IN_SPEED) then
		local v = nearestVertex(pos, L.SnapDist)

		if v then return v, true end
	end

	return pos, false
end

 
 
 

local function toPoint(v) return { math.Round(v.x), math.Round(v.y), math.Round(v.z) } end

function Ed.Primary()
	local pos = Ed.Aim()

	if not pos then return end

	if not Ed.Draft then Ed.New("zone") end

	local d = Ed.Draft

	if Ed.Grab and d.pts[Ed.Grab] then
		d.pts[Ed.Grab] = toPoint(pos)
		Ed.Grab = nil
		MRP.Play("Select")
		return Ed.Changed()
	end

	 
	if d.kind == "poi" then
		d.pts = { toPoint(pos) }
		MRP.Play("Click")
		return Ed.Changed()
	end

	if #d.pts >= MRP_GPS.Kinds[d.kind].maxPts then
		MRP.Notify(("%d points au plus."):format(MRP_GPS.Kinds[d.kind].maxPts), "warning")
		return
	end

	d.pts[#d.pts + 1] = toPoint(pos)
	MRP.Play("Click")
	Ed.Changed()
end

function Ed.Secondary()
	local d = Ed.Draft

	if not d then return end

	if Ed.Grab then
		Ed.Grab = nil
		MRP.Play("ToggleOff")
		return
	end

	if #d.pts == 0 then return end

	d.pts[#d.pts] = nil
	MRP.Play("ToggleOff")
	Ed.Changed()
end

 
 
 
 
function Ed.Flip(pos)
	local d = Ed.Draft

	if not (d and d.kind == "street" and #d.pts >= 2) then return end

	local n = #d.pts
	local r = GRAB_DIST * GRAB_DIST

	local function near(i)
		local p = d.pts[i]

		return Vector(p[1], p[2], p[3]):DistToSqr(pos) < r
	end

	if near(n) then
		MRP.Notify("Vous partez déjà de ce bout de la rue.", "info")
		return
	end

	if not near(1) then
		MRP.Notify("Visez le premier point de la rue pour repartir de ce bout.", "warning")
		return
	end

	for i = 1, math.floor(n / 2) do
		d.pts[i], d.pts[n + 1 - i] = d.pts[n + 1 - i], d.pts[i]
	end

	MRP.Play("Select")
	MRP.Notify("Vous repartez de l'autre bout de la rue.", "info")
	Ed.Changed(false)
end

function Ed.Use()
	local me = LocalPlayer()
	local start = me:EyePos()
	local tr = util.TraceLine({
		start = start, endpos = start + me:GetAimVector() * 30000,
		filter = me, mask = MASK_PLAYERSOLID_BRUSHONLY,
	})

	if not tr.Hit then return end

	local pos = tr.HitPos
	local d = Ed.Draft

	if Ed.Grab then
		Ed.Grab = nil
		return
	end

	if me:KeyDown(IN_WALK) and d and d.kind == "street" and #d.pts >= 2 then return Ed.Flip(pos) end

	 
	if d and #d.pts > 0 then
		local bestI, bestD = nil, GRAB_DIST * GRAB_DIST

		for i, p in ipairs(d.pts) do
			local dist = Vector(p[1], p[2], p[3]):DistToSqr(pos)

			if dist < bestD then bestI, bestD = i, dist end
		end

		if bestI then
			Ed.Grab = bestI
			MRP.Play("Select")
			return
		end

		 
		local n = #d.pts
		local last = d.kind == "zone" and n or n - 1

		for i = 1, last do
			local a, b = d.pts[i], d.pts[i % n + 1]
			local mid = Vector((a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2)

			if mid:DistToSqr(pos) < GRAB_DIST * GRAB_DIST then
				if n >= MRP_GPS.Kinds[d.kind].maxPts then return end

				table.insert(d.pts, i + 1, toPoint(mid))
				Ed.Grab = i + 1
				MRP.Play("Select")
				return Ed.Changed()
			end
		end

		return
	end

	 
	local _, shape = nearestVertex(pos, GRAB_DIST)

	if shape and shape.id and shape ~= d then
		Ed.Load(shape)
		MRP.Play("Select")
		MRP.Notify(("« %s » repris dans l'outil."):format(shape.name), "info")
	end
end








Ed.WidthStep, Ed.WidthStepFast = 32, 128

function Ed.Widen(dir, fast)
	local d = Ed.Draft
	if not (d and d.kind == "street") then return false end

	local step = fast and Ed.WidthStepFast or Ed.WidthStep
	local cur = d.width or L.WidthDef
	 
	local nextW = (dir > 0) and (math.floor(cur / step) + 1) * step or (math.ceil(cur / step) - 1) * step
	nextW = math.Clamp(nextW, L.WidthMin, L.WidthMax)

	if nextW == cur then
		MRP.Play("Warning")
		return true
	end

	d.width = nextW
	Ed.Changed()
	MRP.Play("Tab")

	return true
end

 
 
hook.Add("MRP.WeaponSelectBlocked", "mrp_gps.Editor", function(bind)
	if bind ~= "invnext" and bind ~= "invprev" then return end
	if not Ed.Holding() or not LocalPlayer():KeyDown(IN_WALK) then return end

	local d = Ed.Draft
	if d and d.kind == "street" then return true end
end)

hook.Add("PlayerBindPress", "mrp_gps.Editor", function(me, bind, pressed)
	if not pressed or not Ed.Holding() then return end

	 
	local wheel = bind:find("invprev", 1, true) and 1 or bind:find("invnext", 1, true) and -1
	if wheel and IsValid(me) and me:KeyDown(IN_WALK) and Ed.Widen(wheel, me:KeyDown(IN_SPEED)) then return true end

	if bind:find("+reload", 1, true) then
		Ed.TogglePanel()
		return true
	end

	if bind:find("+use", 1, true) then
		Ed.Use()
		return true
	end
end)

 
 
 

local reqId, pending = 0, {}

local function send(payload, cb)
	reqId = reqId % 65535 + 1
	pending[reqId] = cb

	net.Start(NET.Edit)
		net.WriteUInt(reqId, 16)
		MRP.Net.WriteTable(payload)
	net.SendToServer()
end

net.Receive(NET.Reply, function()
	local req = net.ReadUInt(16)
	local ok = net.ReadBool()
	local msg = MRP.Net.ReadString(160)
	local id = net.ReadUInt(32)

	local cb = pending[req]
	pending[req] = nil

	if msg ~= "" then MRP.Notify(msg, ok and "success" or "danger") end

	if cb then cb(ok, id) end
end)

function Ed.Save()
	local d = Ed.Draft

	if not d then return end

	local shape, err = Rules.Clean(d)

	if not shape then return MRP.Notify(err, "danger") end

	send({ op = "save", id = d.id, shape = shape }, function(ok, id)
		if ok and Ed.Draft == d then
			d.id = id
			Ed.Dirty = false
			Ed.Changed(false)
		end
	end)
end

function Ed.Delete()
	local d = Ed.Draft

	if not (d and d.id) then return end

	MRP.Confirm("Supprimer le tracé",
		("« %s » disparaîtra de la carte pour tout le monde."):format(d.name), function()
		send({ op = "delete", id = d.id }, function(ok)
			if ok and Ed.Draft == d then Ed.New(d.kind) end
		end)
	end, { confirmLabel = "Supprimer", variant = "danger" })
end

 
 
 

local UP = Vector(0, 0, 6)
local POST = Vector(0, 0, 72)

local function vec(p) return Vector(p[1], p[2], p[3] or 0) end

local function near(s, eye)
	local x0, y0, x1, y1 = Geo.BBox(s.pts, s.width or 0)
	local dx = math.max(x0 - eye.x, 0, eye.x - x1)
	local dy = math.max(y0 - eye.y, 0, eye.y - y1)

	return dx * dx + dy * dy < DRAW_DIST * DRAW_DIST
end

 
local function streetEdges(pts, half, col)
	for i = 1, #pts - 1 do
		local a, b = vec(pts[i]) + UP, vec(pts[i + 1]) + UP
		local dir = b - a
		dir.z = 0

		local len = dir:Length()

		if len > 0 then
			local n = Vector(-dir.y / len * half, dir.x / len * half, 0)

			render.DrawLine(a + n, b + n, col, true)
			render.DrawLine(a - n, b - n, col, true)
		end
	end
end

local function drawShape(s, col, depth)
	local pts = s.pts
	local n = #pts

	if s.kind == "zone" then
		for i = 1, n do
			local a, b = vec(pts[i]) + UP, vec(pts[i % n + 1]) + UP

			render.DrawLine(a, b, col, depth)
			render.DrawLine(a, a + POST, col, depth)
		end
	elseif s.kind == "poi" then
		 
		local v = vec(pts[1]) + UP

		render.DrawLine(v, v + POST * 2, col, depth)
		render.DrawLine(v - Vector(24, 0, 0), v + Vector(24, 0, 0), col, depth)
		render.DrawLine(v - Vector(0, 24, 0), v + Vector(0, 24, 0), col, depth)
	else
		for i = 1, n - 1 do
			render.DrawLine(vec(pts[i]) + UP, vec(pts[i + 1]) + UP, col, depth)
		end

		streetEdges(pts, (s.width or L.WidthDef) / 2, MRP.Alpha(col, 110))
	end
end

local function visible() return Ed.Holding() or SHOW:GetBool() end

hook.Add("PostDrawTranslucentRenderables", "mrp_gps.Editor", function(_, skybox)
	if skybox or not visible() then return end

	local eye = EyePos()
	local d = Ed.Draft

	for _, s in ipairs(MRP_GPS.Shapes()) do
		if not (d and d.id == s.id) and near(s, eye) then
			drawShape(s, MRP.Alpha(MRP_GPS.Color(s), 200), true)
		end
	end

	if not Ed.Holding() then return end

	render.SetColorMaterial()

	 
	cam.IgnoreZ(true)

	local col = d and MRP_GPS.Color(d) or MRP.Color.Text
	local aim, snapped = Ed.Aim()

	if d and #d.pts > 0 then
		local pts = {}

		for i, p in ipairs(d.pts) do
			pts[i] = (i == Ed.Grab and aim) and { aim.x, aim.y, aim.z } or p
		end

		local n = #pts

		for i = 1, n - 1 do
			render.DrawBeam(vec(pts[i]) + UP, vec(pts[i + 1]) + UP, 4, 0, 1, col)
		end

		if d.kind == "zone" and n > 2 then
			render.DrawBeam(vec(pts[n]) + UP, vec(pts[1]) + UP, 4, 0, 1, MRP.Alpha(col, 140))
		end

		if d.kind == "street" then
			streetEdges(pts, (d.width or L.WidthDef) / 2, MRP.Alpha(col, 160))
		end

		for i, p in ipairs(pts) do
			local v = vec(p) + UP

			render.DrawSphere(v, i == Ed.Grab and 9 or 6, 10, 10,
				i == Ed.Grab and MRP.Color.Warning or col)
			render.DrawLine(v, v + POST, col, false)
		end

		 
		if aim and not Ed.Grab then
			render.DrawLine(vec(pts[n]) + UP, aim + UP, MRP.Alpha(col, 160), false)

			if d.kind == "zone" and n > 1 then
				render.DrawLine(aim + UP, vec(pts[1]) + UP, MRP.Alpha(col, 90), false)
			end
		end
	end

	if aim then
		render.DrawSphere(aim + UP, snapped and 10 or 5, 12, 12,
			snapped and MRP.Color.Success or MRP.Color.Text)
	end

	cam.IgnoreZ(false)
end)

 
 
 

local function centroid(pts)
	local x, y, z = 0, 0, 0

	for _, p in ipairs(pts) do x, y, z = x + p[1], y + p[2], z + (p[3] or 0) end

	local n = math.max(#pts, 1)

	return Vector(x / n, y / n, z / n + 96)
end

 
local function paintLabels()
	local eye = EyePos()

	for _, s in ipairs(MRP_GPS.Shapes()) do
		local c = centroid(s.pts)

		if c:DistToSqr(eye) < LABEL_DIST * LABEL_DIST then
			local sc = c:ToScreen()

			if sc.visible then
				 
				local text = MRP.Sticker and MRP.Sticker.Text or MRP.Draw.Text

				text(s.name, MRP.Font.HudStrong, sc.x, sc.y, MRP_GPS.Color(s),
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				text(MRP_GPS.Kinds[s.kind].label, MRP.Font.HudMicro, sc.x, sc.y + MRP.SH(14),
					MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end
end

local HINTS = {
	{ "Clic gauche", "poser" },
	{ "Clic droit", "retirer" },
	{ "{touche:+use}", "saisir, insérer, reprendre" },
	{ "{touche:+reload}", "panneau" },
	{ "{touche:+speed}", "sans aimant" },
}

 
local HINTS_STREET = {
	{ "Clic gauche", "poser" },
	{ "Clic droit", "retirer" },
	{ "{touche:+use}", "saisir" },
	{ "{touche:+walk} + {touche:+use}", "repartir du bout" },
	{ "{touche:+walk} + molette", "largeur ({touche:+speed} : x4)" },
	{ "{touche:+reload}", "panneau" },
}







local cardSeen = { n = -1 }

local function hintsWidth(hints)
	local hw = 0

	for _, hint in ipairs(hints) do
		hw = hw + MRP.TextWidth(hint[1], MRP.Font.HudStrong) + MRP.SH(6) * 2 + MRP.SH(5)
			+ MRP.TextWidth(hint[2], MRP.Font.HudMicro) + MRP.SH(14)
	end

	return hw
end

local function paintCardSticker(d, hints, title, x, y, w, h, pad)
	local St = MRP.Sticker
	local iconD = MRP.SH(30)
	local icx, icy = x + iconD / 2, y + pad + MRP.SH(10)
	local n = d and #d.pts or 0

	if cardSeen.n ~= n then
		if cardSeen.n >= 0 then St.Mark("mrp_gps.editor") end
		cardSeen.n = n
	end

	local age = St.Since("mrp_gps.editor")
	local pushed = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35))

	St.Icon(d and "pin" or "edit", icx, icy, iconD, d and MRP_GPS.Color(d) or MRP.Color.OverlayBg)

	St.Pop(pushed)

	local tx = x + iconD + MRP.SH(10)

	St.Text(title, MRP.Font.HudTitle, tx, y + pad, MRP.Color.OverlayText)

	if d then
		local kind = MRP_GPS.Kinds[d.kind]
		local count = ("%d / %d points"):format(#d.pts, kind.maxPts)
		if d.kind == "street" then
			count = ("largeur %d u   %s"):format(d.width or L.WidthDef, count)
		end

		St.Text(count, MRP.Font.HudText, x + w, y + pad, MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)

		local c = Ed.Check
		local state, col

		if Ed.Grab then
			state, col = "Point saisi : clic gauche pour le poser, clic droit pour le lâcher", MRP.Color.Warning
		elseif c and c.ok then
			state, col = Ed.Dirty and ("Prêt : " .. MRP.Keys.Bind("+reload") .. ", puis Enregistrer") or "Enregistré", MRP.Color.Success
		else
			state, col = c and c.err or "", MRP.Color.OverlayMuted
		end

		St.Text(state, MRP.Font.HudText, tx, y + pad + MRP.SH(22), col)
	end

	 
	local hx = tx
	local hcy = y + h - pad - MRP.SH(7)

	for _, hint in ipairs(hints) do
		hx = hx + St.Key(hint[1], hx, hcy, false) + MRP.SH(5)

		St.Text(MRP.Keys.Fill(hint[2]), MRP.Font.HudMicro, hx, hcy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		hx = hx + MRP.TextWidth(hint[2], MRP.Font.HudMicro) + MRP.SH(14)
	end

	local aim = Ed.Aim()

	if aim then
		local where = MRP_GPS.Describe(aim) or "Hors de tout tracé"

		St.Text("Visé : " .. where, MRP.Font.HudText, ScrW() / 2, y - MRP.SH(10),
			MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
end

local function paintCard()
	local d = Ed.Draft
	local pad = MRP.SH(MRP.Space.SM)
	local hints = (d and d.kind == "street") and HINTS_STREET or HINTS

	 
	local hw = 0

	for _, hint in ipairs(hints) do
		hw = hw + MRP.TextWidth(hint[1], MRP.Font.HudMicro) + MRP.SH(4)
			+ MRP.TextWidth(hint[2], MRP.Font.HudMicro) + MRP.SH(14)
	end

	local sticker = MRP.Sticker ~= nil and MRP.Sticker.Key ~= nil

	if sticker then hw = hintsWidth(hints) + MRP.SH(40) end

	local w = math.max(MRP.SH(560), hw + pad * 2)
	local h = MRP.SH(86)
	local x = (ScrW() - w) / 2
	local y = ScrH() - h - MRP.SH(120)
	local r = MRP.SH(MRP.Radius.LG)

	 
	if sticker then
		local title

		if d then
			local kind = MRP_GPS.Kinds[d.kind]
			local name = d.name ~= "" and ("« " .. d.name .. " »") or "sans nom"

			title = ("%s %s%s"):format(kind.label, name, d.id and "" or " (nouveau)")
		else
			title = "Aucun tracé en cours"
		end

		paintCardSticker(d, hints, title, x, y, w, h, pad)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	 
	local title

	if d then
		local kind = MRP_GPS.Kinds[d.kind]
		local name = d.name ~= "" and ("« " .. d.name .. " »") or "sans nom"

		title = ("%s %s%s"):format(kind.label, name, d.id and "" or " (nouveau)")
	else
		title = "Aucun tracé en cours"
	end

	if d then
		MRP.Draw.RoundedBox(x, y + pad, MRP.SH(3), MRP.SH(18), MRP.SH(MRP.Radius.XS), MRP_GPS.Color(d))
	end

	MRP.Draw.Text(title, MRP.Font.HudTitle, x + pad + MRP.SH(4), y + pad, MRP.Color.OverlayText)

	if d then
		local kind = MRP_GPS.Kinds[d.kind]
		local count = ("%d / %d points"):format(#d.pts, kind.maxPts)
		if d.kind == "street" then
			count = ("largeur %d u   %s"):format(d.width or L.WidthDef, count)
		end

		MRP.Draw.Text(count, MRP.Font.HudText, x + w - pad, y + pad, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)

		 
		local c = Ed.Check
		local state, col

		if Ed.Grab then
			state, col = "Point saisi : clic gauche pour le poser, clic droit pour le lâcher", MRP.Color.Warning
		elseif c and c.ok then
			state, col = Ed.Dirty and ("Prêt : " .. MRP.Keys.Bind("+reload") .. ", puis Enregistrer") or "Enregistré", MRP.Color.Success
		else
			state, col = c and c.err or "", MRP.Color.OverlayMuted
		end

		MRP.Draw.Text(state, MRP.Font.HudText, x + pad + MRP.SH(4), y + pad + MRP.SH(22), col)
	end

	 
	local hx = x + pad + MRP.SH(4)
	local hy = y + h - pad - MRP.SH(14)

	for _, hint in ipairs(hints) do
		MRP.Draw.Text(hint[1], MRP.Font.HudMicro, hx, hy, MRP.Color.OverlayText)
		hx = hx + MRP.TextWidth(hint[1], MRP.Font.HudMicro) + MRP.SH(4)

		MRP.Draw.Text(hint[2], MRP.Font.HudMicro, hx, hy, MRP.Color.OverlayMuted)
		hx = hx + MRP.TextWidth(hint[2], MRP.Font.HudMicro) + MRP.SH(14)
	end

	 
	local aim = Ed.Aim()

	if aim then
		local where = MRP_GPS.Describe(aim) or "Hors de tout tracé"

		MRP.Draw.Text("Visé : " .. where, MRP.Font.HudText, ScrW() / 2, y - MRP.SH(10),
			MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
end

hook.Add("HUDPaint", "mrp_gps.Editor", function()
	if not visible() then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintLabels)
		if Ed.Holding() then MRP.Draw.Screen(paintCard) end
		return
	end

	paintLabels()

	if Ed.Holding() then paintCard() end
end)

 
 
 

local SWATCH = {}

function SWATCH:Init()
	self:SetCursor("hand")
end

function SWATCH:OnMousePressed()
	if self.OnPick then self:OnPick(self.Accent) end
end

function SWATCH:Paint(w, h)
	local a = MRP.AccentById and MRP.AccentById[self.Accent]
	local col = a and a.col or MRP.Color.TextSoft

	if self.Selected then
		MRP.Draw.Outline(0, 0, w, h, h / 2, MRP.S(2), MRP.Color.Text)
	end

	local inset = MRP.S(5)

	MRP.Draw.RoundedBox(inset, inset, w - inset * 2, h - inset * 2, (h - inset * 2) / 2, col)
end

vgui.Register("MRPGPSSwatch", SWATCH, "Panel")

local function label(parent, text, role, col)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole(role or "Label")
	l:SetText(text)
	if col then l:SetColor(col) end
	l:SetTall(MRP.S(26))
	l:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.XXS))

	return l
end

local function buildList(f)
	local list = f.List

	list:Clear()

	local byKind = {}

	for _, kind in ipairs(MRP_GPS.KindOrder) do byKind[kind] = {} end

	for _, s in ipairs(MRP_GPS.Shapes()) do
		local t = byKind[s.kind]

		if t then t[#t + 1] = s end
	end

	local any = false

	for _, kind in ipairs(MRP_GPS.KindOrder) do
		local shapes = byKind[kind]

		table.sort(shapes, function(a, b) return a.name:lower() < b.name:lower() end)

		if #shapes > 0 then
			any = true

			local t = list:Add("MRPSectionTitle")
			t:Dock(TOP)
			t:SetText(("%s (%d)"):format(MRP_GPS.Kinds[kind].plural, #shapes))
			t:SetTall(MRP.S(30))

			for _, s in ipairs(shapes) do
				local row = list:Add("MRPListItem")
				row:Dock(TOP)
				row:SetLabel(s.name)
				row:SetMeta(("%d pts"):format(#s.pts))
				row:SetMetaColor(MRP_GPS.Color(s))
				row:SetSelected(Ed.Draft and Ed.Draft.id == s.id)
				row.DoClick = function()
					Ed.Replace(function() Ed.Load(s) end)
				end
			end
		end
	end

	if not any then
		local e = list:Add("MRPEmptyState")
		e:Dock(TOP)
		e:SetTall(MRP.S(220))
		e:SetIcon("pin")
		e:SetTitle("Rien de tracé")
		e:SetDescription(("Aucun quartier ni aucune rue sur %s. Fermez ce panneau et posez des points au sol."):format(game.GetMap()))
	end
end

local function buildForm(f)
	local form = f.Form

	form:Clear()

	local d = Ed.Draft

	if not d then Ed.New("zone") d = Ed.Draft end

	local kindDef = MRP_GPS.Kinds[d.kind]

	 
	label(form, "Type")

	local row = vgui.Create("Panel", form)
	row:Dock(TOP)
	row:SetTall(MRP.S(44))

	for _, kind in ipairs(MRP_GPS.KindOrder) do
		local b = vgui.Create("MRPButton", row)
		b:Dock(LEFT)
		b:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
		b:SetLabel(MRP_GPS.Kinds[kind].label)
		b:SetIcon(MRP_GPS.Kinds[kind].icon)
		b:SetVariant(d.kind == kind and "secondary" or "ghost")
		b:SizeToLabel()
		b:SetEnabled(d.id == nil or d.kind == kind)
		b.DoClick = function()
			if d.kind == kind or d.id then return end

			d.kind = kind
			d.accent = MRP_GPS.AccentDefault[kind]

			 
			if kind == "poi" and #d.pts > 1 then d.pts = { d.pts[#d.pts] } end
			if kind == "poi" then d.ptype = d.ptype or "autre" end

			Ed.Changed()
			buildForm(f)
		end
	end

	label(form, "Nom")

	local name = vgui.Create("MRPTextEntry", form)
	name:Dock(TOP)
	name:SetPlaceholder(d.kind == "zone" and "Centre-ville, Port, Les Hauts…"
		or d.kind == "poi" and "Mairie, Hôpital, Garage Dupont…" or "Rue des Lilas, Avenue…")
	name:SetValue(d.name or "")
	name.OnChange = function(self)
		d.name = self:GetValue()
		Ed.Changed()
	end

	 
	if d.kind == "poi" then
		label(form, "Type de lieu")

		local types = MRP_GPS.POIOrder
		local perRow = 2
		local typeButtons = {}

		for i = 1, #types, perRow do
			local trow = vgui.Create("Panel", form)
			trow:Dock(TOP)
			trow:SetTall(MRP.S(46))
			trow:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

			for j = i, math.min(i + perRow - 1, #types) do
				local id = types[j]
				local def = MRP_GPS.POITypes[id]

				local b = vgui.Create("MRPButton", trow)
				b:Dock(LEFT)
				b:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
				b:SetLabel(def.label)
				b:SetIcon(def.icon)
				b:SetVariant(d.ptype == id and "secondary" or "ghost")
				b:SizeToLabel()
				b.TypeId = id
				b.DoClick = function()
					d.ptype = id
					Ed.Changed()

					for _, other in ipairs(typeButtons) do
						other:SetVariant(other.TypeId == id and "secondary" or "ghost")
					end
				end

				typeButtons[#typeButtons + 1] = b
			end
		end
	end

	 
	if d.kind ~= "poi" then
		label(form, "Teinte sur la carte")

		local swatches = vgui.Create("Panel", form)
		swatches:Dock(TOP)
		swatches:SetTall(MRP.S(34))

		for _, id in ipairs(MRP_GPS.Accents) do
			local s = vgui.Create("MRPGPSSwatch", swatches)
			s:Dock(LEFT)
			s:SetWide(MRP.S(34))
			s:DockMargin(0, 0, MRP.S(2), 0)
			s.Accent = id
			s.Selected = d.accent == id
			s.OnPick = function(_, acc)
				d.accent = acc
				Ed.Changed()

				for _, other in ipairs(swatches:GetChildren()) do other.Selected = other.Accent == acc end
			end
		end

		local prio = vgui.Create("MRPSlider", form)
		prio:Dock(TOP)
		prio:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		prio:SetLabel("Priorité (l'emporte sur un tracé qui le recouvre)")
		prio:SetMin(L.PrioMin)
		prio:SetMax(L.PrioMax)
		prio:SetDecimals(0)
		prio:SetValue(d.prio or 0, true)
		prio.OnValueChanged = function(_, v)
			d.prio = math.Round(v)
			Ed.Changed()
		end
	end

	if d.kind == "street" then
		local width = vgui.Create("MRPSlider", form)
		width:Dock(TOP)
		width:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		width:SetLabel("Largeur de la rue")
		width:SetSuffix(" u")
		width:SetMin(L.WidthMin)
		width:SetMax(L.WidthMax)
		width:SetDecimals(0)
		width:SetValue(d.width or L.WidthDef, true)
		form.WidthSlider = width
		width.OnValueChanged = function(_, v)
			d.width = math.Round(v)
			Ed.Changed()
		end
	end

	 
	 
	local band = label(form, "", "Small", MRP.Color.TextSoft)

	local function bandText()
		if d.zmin and d.zmax then
			return ("Hauteur : de %d à %d"):format(d.zmin, d.zmax)
		end

		return "Hauteur : toutes (par défaut)"
	end

	band:SetText(bandText())

	local hrow = vgui.Create("Panel", form)
	hrow:Dock(TOP)
	hrow:SetTall(MRP.S(40))

	local function zbtn(text, fn)
		local b = vgui.Create("MRPButton", hrow)
		b:Dock(LEFT)
		b:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
		b:SetVariant("ghost")
		b:SetButtonSize("sm")
		b:SetLabel(text)
		b:SizeToLabel()
		b.DoClick = function()
			fn(math.Round(LocalPlayer():GetPos().z))
			band:SetText(bandText())
			Ed.Changed()
		end
	end

	zbtn("Plancher à mes pieds", function(z)
		d.zmin = z - 32
		d.zmax = math.max(d.zmax or (z + 512), d.zmin + 64)
	end)
	zbtn("Plafond à mes pieds", function(z)
		d.zmax = z + 32
		d.zmin = math.min(d.zmin or (z - 512), d.zmax - 64)
	end)
	zbtn("Sans limite", function() d.zmin, d.zmax = nil, nil end)

	 
	f.Status = label(form, "", "BodyStrong")

	local actions = vgui.Create("Panel", form)
	actions:Dock(TOP)
	actions:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	actions:SetTall(MRP.S(54))

	local save = vgui.Create("MRPButton", actions)
	save:Dock(LEFT)
	save:SetVariant("primary")
	save:SetIcon("check")
	save:SetLabel(d.id and "Enregistrer" or "Créer le tracé")
	save:SizeToLabel()
	save.DoClick = function() Ed.Save() end
	f.SaveButton = save

	local new = vgui.Create("MRPButton", actions)
	new:Dock(LEFT)
	new:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
	new:SetVariant("secondary")
	new:SetIcon("plus")
	new:SetLabel("Nouveau")
	new:SizeToLabel()
	new.DoClick = function()
		Ed.Replace(function()
			Ed.New(d.kind)
			buildForm(f)
		end)
	end

	if d.id then
		local del = vgui.Create("MRPButton", actions)
		del:Dock(RIGHT)
		del:SetVariant("danger")
		del:SetIcon("trash")
		del:SetLabel("Supprimer")
		del:SizeToLabel()
		del.DoClick = function() Ed.Delete() end
	end

	local hint = label(form, "Fermez le panneau pour poser des points : clic gauche au sol, " ..
		"clic droit pour retirer le dernier, {touche:+use} pour saisir un point.", "Small", MRP.Color.TextMuted)
	hint:SetWrap(true)
	hint:SetTall(MRP.S(48))

	f:Sync()
end

function Ed.OpenPanel()
	if IsValid(Ed.Panel) then return end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Quartiers et rues")
	f:SetSubtitle(("Tracés de %s"):format(game.GetMap()))
	f:SetIcon("pin")
	f:SetVeil(false)
	f:SetResponsiveSize(0.5, 0.72, 760, 560, 1100, 860)
	f:Open()

	Ed.Panel = f

	local left = vgui.Create("MRPScrollPanel", f.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(300))
	left:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)
	f.List = left

	local form = vgui.Create("MRPScrollPanel", f.Body)
	form:Dock(FILL)
	f.Form = form

	function f:Sync()
		local d = Ed.Draft

		if not (d and IsValid(self.Status)) then return end

		local c = Ed.Check

		if c and c.ok then
			self.Status:SetText(Ed.Dirty and ("Prêt à enregistrer (%d points)"):format(#d.pts) or "Enregistré")
			self.Status:SetColor(MRP.Color.Success)
		else
			self.Status:SetText(c and c.err or "")
			self.Status:SetColor(MRP.Color.Warning)
		end

		if IsValid(self.SaveButton) then self.SaveButton:SetEnabled(c and c.ok and Ed.Dirty or false) end

		 
		local ws = IsValid(self.Form) and self.Form.WidthSlider
		if IsValid(ws) and d.width and math.Round(ws:GetValue()) ~= d.width then ws:SetValue(d.width, true) end
	end

	buildList(f)
	buildForm(f)

	MRP_GPS.Editor.RebuildList = function()
		if IsValid(f) then buildList(f) end
	end
end

function Ed.TogglePanel()
	if IsValid(Ed.Panel) then
		Ed.Panel:Close()
	else
		Ed.OpenPanel()
	end
end

hook.Add("MRP_GPS.Changed", "mrp_gps.Editor", function()
	if IsValid(Ed.Panel) then
		buildList(Ed.Panel)

		 
		if Ed.Draft and Ed.Draft.id and IsValid(Ed.Panel.SaveButton)
			and Ed.Panel.SaveButton:GetLabel() ~= "Enregistrer" then
			buildForm(Ed.Panel)
		end
	end
end)

 
hook.Add("Think", "mrp_gps.Editor", function()
	if IsValid(Ed.Panel) and not Ed.Holding() then Ed.Panel:Close() end
end)

