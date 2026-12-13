-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_world.lua


































































































MRP = MRP or {}
MRP.World = MRP.World or {}

local World = MRP.World

 
World.Plates = World.Plates or {}

 
 
local states = {}






local TONES = {
	default = { grad = "Brand",   color = "Primary" },
	info    = { grad = "Action",  color = "Info" },
	success = { grad = "Success", color = "Success" },
	warning = { grad = "Warning", color = "Warning" },
	danger  = { grad = "Danger",  color = "Danger" },
}

local MIN_WIDTH = 90     
local MAX_WIDTH = 260    
local OFFSET   = 3       












local MAX_DIST = 115     
local HIDE_MARGIN = 1.04 

























local SPEED_IN = 1.5
local SPEED_LOOK = 9






local SPEED_FOCUS = 8

 
 
 
 
local FOCUS_CONE = 6         
local FOCUS_KEEP = 1.6       
local PLATE_MARGIN = 24      

local revealKey = CreateClientConVar("mrp_plates_key", "ALT", true, false,
	"Touche tenue pour afficher toutes les plaques a portee (nom de touche : ALT, C, TAB...)")






















local ACTION_H = 26       
local ACTION_DRIFT = 3    

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function World.SideAnchor(ent)
	local mn, mx = ent:OBBMins(), ent:OBBMaxs()
	local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
	local any = false
	for i = 0, 7 do
		local c = Vector(bit.band(i, 1) > 0 and mx.x or mn.x, bit.band(i, 2) > 0 and mx.y or mn.y, bit.band(i, 4) > 0 and mx.z or mn.z)
		local sp = ent:LocalToWorld(c):ToScreen()
		if sp.visible then
			any = true
			x0, x1 = math.min(x0, sp.x), math.max(x1, sp.x)
			y0, y1 = math.min(y0, sp.y), math.max(y1, sp.y)
		end
	end
	if not any then return nil end
	return math.min(x1, ScrW() * 0.92), math.max(y0, 0), math.min(y1, ScrH()), math.max(x0, ScrW() * 0.08)
end















local parked = setmetatable({}, { __mode = "k" })     
local fullUpdated = setmetatable({}, { __mode = "k" })  

hook.Add("EntityRemoved", "MRP.World.FullUpdate", function(ent, fullUpdate)
	if fullUpdate then fullUpdated[ent] = FrameNumber() end
end)

hook.Add("Think", "MRP.World.FullUpdate", function()
	if not next(parked) then return end

	local now = FrameNumber()
	for ent, p in pairs(parked) do
		if now > p.frame then
			local f = fullUpdated[ent]
			if f and math.abs(f - p.frame) <= 1 and IsValid(ent) and not World.Plates[ent] then
				World.Plates[ent] = p.opts
				World.NearDirty = true
			end
			parked[ent] = nil
			fullUpdated[ent] = nil
		end
	end
end)

function World.Attach(ent, opts)
	if not IsValid(ent) then return end

	parked[ent] = nil
	opts = opts or {}
	 
	rawset(opts, "mrpEnt", ent)
	World.Plates[ent] = opts
	World.NearDirty = true    

	return World.Plates[ent]
end

 
function World.Detach(ent)
	 
	local opts = World.Plates[ent]
	if opts and IsValid(ent) then parked[ent] = { opts = opts, frame = FrameNumber() } end

	World.Plates[ent] = nil
	states[ent] = nil
end







 
 
 
local OVERRIDES = {
	{ nw = "mrp_plate_t", key = "title" },
	{ nw = "mrp_plate_s", key = "subtitle", soft = true },
}

function World.Override(opts, ent)
	for _, o in ipairs(OVERRIDES) do
		local text = ent:GetNW2String(o.nw, "")
		local saved, shown = "_own_" .. o.key, "_shown_" .. o.key
		local current = opts[o.key]

		 
		 
		local own = current

		if opts[shown] ~= nil and current == opts[shown] then own = opts[saved] or nil end

		local hasOwn = own ~= nil and own ~= ""

		if text ~= "" and not (o.soft and hasOwn) then
			opts[saved], opts[shown] = own == nil and false or own, text
			opts[o.key] = text
		else
			opts[o.key] = own
			opts[saved], opts[shown] = nil, nil
		end
	end
end

 
function World.OwnText(opts, key)
	local saved = opts["_own_" .. key]

	if saved ~= nil then return saved or nil end

	return opts[key]
end

 
function World.Get(ent)
	return World.Plates[ent]
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function World.HasKeys(opts)
	return (opts.actions ~= nil and #opts.actions > 0) or (opts.tabs ~= nil and #opts.tabs > 0) or opts.menu == true
end

function World.Distances(opts)
	 
	 
	 
	 
	 
	 
	 
	 
	 
	local tuned = MRP.Settings and MRP.Settings.Get("mrp_core", "plate_dist")
	local own = opts.maxDist

	if own and not opts.always and World.HasKeys(opts) then own = nil end

	local appear = own or (isnumber(tuned) and tuned) or MAX_DIST
	local hide = (own and opts.hideDist) or appear * HIDE_MARGIN

	return appear, math.max(hide, appear)
end

 
 
 















local TILE = 28           
local ICON = 14           

local function padding() return MRP.S(MRP.Space.SM) end

 
local function textInset(opts)
	return padding() + (opts.icon and (MRP.S(TILE) + MRP.S(MRP.Space.SM)) or 0)
end

 
 
 
 
 
 
 
 
 
local BAR_H = 6    

local function barHeight(opts)
	if opts.progressLabel then
		return math.max(MRP.S(BAR_H), MRP.LineHeight("WorldBodyStrong", 1.2))
	end

	return MRP.S(BAR_H)
end

 
 
 
local function labelWidth(opts)
	local label = opts.progressLabel
	if not label or label == "" then return 0 end

	local wide = MRP.TextWidth(tostring(label), MRP.Font.WorldBodyStrong)

	opts._labelW = math.max(opts._labelW or 0, wide)
	return opts._labelW
end

 
 
 
 
 
 
 
function World.PlateWidth(opts)
	if opts.width then return MRP.S(opts.width) end

	local pad = padding()
	local wide = MRP.TextWidth(opts.title or "", MRP.Font.PlateTitle)

	if opts.subtitle and opts.subtitle ~= "" then
		wide = math.max(wide, MRP.TextWidth(opts.subtitle, MRP.Font.WorldBody))
	end

	wide = wide + textInset(opts) - pad

	 
	 
	if opts.progress then
		local lw = labelWidth(opts)

		wide = math.max(wide, MRP.S(130) + (lw > 0 and (lw + MRP.S(MRP.Space.SM)) or 0))
	end

	





	for _, act in ipairs(World.Rows(opts) or {}) do
		local row = World.KeyWidth() + MRP.S(MRP.Space.SM)
			+ MRP.TextWidth(act.label or "", MRP.Font.WorldBodyStrong)
			+ (act.icon and (MRP.S(ICON) + MRP.S(MRP.Space.XS)) or 0)

		wide = math.max(wide, row)
	end

	return math.Clamp(wide + pad * 2,
		MRP.S(opts.minWidth or MIN_WIDTH), MRP.S(opts.maxWidth or MAX_WIDTH))
end

 
 
 
 
 
 
 
 
local useKey, useKeyAt = nil, -math.huge

function World.UseKey()
	local now = RealTime()

	if not useKey or now - useKeyAt > 1 then
		useKey, useKeyAt = MRP.Upper(MRP.Keys.Bind("+use")), now
	end

	return useKey
end

 
function World.KeyWidth()
	return math.max(MRP.S(20), MRP.TextWidth(World.UseKey(), MRP.Font.WorldMicro) + MRP.S(MRP.Space.XS) * 2)
end

 
 
 
function World.ActionsHeight(opts)
	local list = World.Rows(opts)

	if not list or #list == 0 then return 0 end

	return MRP.S(MRP.Space.XS) + #list * MRP.S(ACTION_H) + MRP.S(MRP.Space.XS)
end

 
 
 
 
 
 
 
function World.SubtitleLines(opts)
	local text = opts.subtitle
	if not text or text == "" then return nil end

	local inner = World.PlateWidth(opts) - textInset(opts) - padding()
	local cache = opts._subLines

	if cache and cache.text == text and cache.width == inner then return cache.lines end

	local lines = MRP.WrapText(text, MRP.Font.WorldBody, inner)
	opts._subLines = { text = text, width = inner, lines = lines }
	return lines
end

 
 
local function headHeight(opts)
	local text = MRP.LineHeight("PlateTitle", 1.25)
	local lines = World.SubtitleLines(opts)

	if lines then text = text + MRP.LineHeight("WorldBody", 1.3) * math.max(1, #lines) end

	return math.max(text, opts.icon and MRP.S(TILE) or 0)
end

 
function World.PlateHeight(opts)
	local pad = padding()
	local tall = pad * 2 + headHeight(opts)

	if opts.progress then
		tall = tall + barHeight(opts) + MRP.S(MRP.Space.SM)
	end

	return tall + World.ActionsHeight(opts)
end

 
 
 
 
 
 
 
 
function World.DrawPlate(x, y, opts, alpha, hover, ent)
	local tone = TONES[opts.tone or "default"] or TONES.default
	local accent = MRP.Color[tone.color] or MRP.Color.Primary

	local w = World.PlateWidth(opts)
	local h = World.PlateHeight(opts)
	local pad = padding()
	local radius = MRP.S(MRP.Radius.LG)

	 
	 
	 
	 
	 
	 
	local vif = MRP.Vif ~= nil

	if vif then
		MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, alpha))
		MRP.Draw.Outline(x, y, w, h, radius, MRP.S(World.BubbleLine or 1.5), MRP.Alpha(accent, alpha * 0.85))
	else
		MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, alpha * 0.94))
		MRP.Draw.Outline(x, y, w, h, radius, MRP.S(1), MRP.Fade(MRP.Color.OverlayBorder, alpha / 255))
	end

	local head = headHeight(opts)
	local top = y + pad

	 
	if opts.icon then
		local tile = MRP.S(TILE)
		local ty = top + (head - tile) / 2

		 
		MRP.Draw.RoundedBox(x + pad, ty, tile, tile, MRP.S(MRP.Radius.MD),
			vif and MRP.Alpha(accent, alpha * 0.22) or MRP.Fade(MRP.Color.OverlayRaise, alpha / 255))

		local s = MRP.S(ICON)

		MRP.Icon(opts.icon, x + pad + (tile - s) / 2, ty + (tile - s) / 2, s,
			MRP.Alpha((opts.tone or vif) and accent or MRP.Color.OverlayText, alpha))
	end

	 
	local tx = x + textInset(opts)
	local titleH = MRP.LineHeight("PlateTitle", 1.25)
	local lines = World.SubtitleLines(opts)
	local textH = titleH + (lines and MRP.LineHeight("WorldBody", 1.3) * #lines or 0)
	local ty = top + (head - textH) / 2

	MRP.Draw.Text(opts.title or "", MRP.Font.PlateTitle, tx, ty,
		MRP.Alpha(MRP.Color.OverlayText, alpha))

	ty = ty + titleH

	if lines then
		for _, line in ipairs(lines) do
			MRP.Draw.Text(line, MRP.Font.WorldBody, tx, ty,
				MRP.Alpha(MRP.Color.OverlaySoft, alpha))

			ty = ty + MRP.LineHeight("WorldBody", 1.3)
		end
	end

	 
	if opts.progress then
		local rowY = top + head + MRP.S(MRP.Space.SM)
		local rowH = barHeight(opts)
		local lw = labelWidth(opts)
		local barH = MRP.S(BAR_H)
		local barY = rowY + (rowH - barH) / 2
		local barW = w - pad * 2 - (lw > 0 and (lw + MRP.S(MRP.Space.SM)) or 0)
		local frac = math.Clamp(opts.progress, 0, 1)

		MRP.Draw.RoundedBox(x + pad, barY, barW, barH, barH / 2,
			MRP.Fade(MRP.Color.OverlayTrack, alpha / 255))

		 
		 
		if frac > 0 then
			MRP.Draw.RoundedBox(x + pad, barY, math.max(barW * frac, barH), barH, barH / 2,
				MRP.Alpha(opts.tone and accent or MRP.Color.OverlayText, alpha))
		end

		if lw > 0 then
			MRP.Draw.Text(tostring(opts.progressLabel), MRP.Font.WorldBodyStrong, x + w - pad, rowY + rowH / 2,
				MRP.Alpha(MRP.Color.OverlayText, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	 
	local rows = World.Rows(opts)
	if rows then
		local sepY = y + h - World.ActionsHeight(opts) + MRP.S(MRP.Space.XS) / 2

		MRP.Draw.Box(x + pad, sepY, w - pad * 2, MRP.S(1),
			MRP.Fade(MRP.Color.OverlayBorder, alpha / 255))

		for i, act in ipairs(rows) do
			World.DrawAction(x, y, opts, i, act, accent, alpha, hover == i, ent)
		end
	end
end

 
 
 
 
 
 
 
 
 
 
 
function World.ActionRect(x, y, opts, index)
	local list = World.Rows(opts)

	if not list or not list[index] then return nil end

	local rowH = MRP.S(ACTION_H)
	local top = y + World.PlateHeight(opts) - World.ActionsHeight(opts)
		+ MRP.S(MRP.Space.XS)

	return x, top + (index - 1) * rowH, World.PlateWidth(opts), rowH
end

 
 
 
 
 
 
 
function World.DrawAction(x, y, opts, index, act, accent, alpha, hovered, ent)
	local rx, ry, rw, rh = World.ActionRect(x, y, opts, index)

	if not rx then return end

	local pad = padding()
	local on = World.ActionEnabled(act, ent)
	local tone = TONES[act.tone or opts.tone or "default"] or TONES.default

	if hovered then
		 
		MRP.Draw.RoundedBox(rx + MRP.S(4), ry, rw - MRP.S(8), rh, MRP.S(MRP.Radius.SM),
			MRP.Fade(MRP.Color.OverlayRaise, alpha / 255 * (on and 1 or 0.5)))
	end

	local ink = MRP.Color.OverlaySoft

	if not on then
		ink = MRP.Color.OverlayMuted
	elseif hovered then
		ink = MRP.Color.OverlayText
	end

	local mid = ry + rh / 2
	local tx = rx + pad

	 
	local key = World.UseKey()
	local kw = World.KeyWidth()
	local kh = MRP.S(20)
	local kr = MRP.S(MRP.Radius.SM)

	if hovered and on then
		MRP.Draw.RoundedBox(tx, mid - kh / 2, kw, kh, kr, MRP.Alpha(MRP.Color.OverlayText, alpha))
		MRP.Draw.Text(key, MRP.Font.WorldMicro, tx + kw / 2, mid,
			MRP.Alpha(MRP.Color.OverlayInk, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.Outline(tx, mid - kh / 2, kw, kh, kr, MRP.S(1), MRP.Fade(MRP.Color.OverlayTrack, alpha / 255))
		MRP.Draw.Text(key, MRP.Font.WorldMicro, tx + kw / 2, mid,
			MRP.Alpha(ink, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	tx = tx + kw + MRP.S(MRP.Space.SM)

	if act.icon then
		local size = MRP.S(ICON)
		local col = (on and hovered and act.tone) and (MRP.Color[tone.color] or accent) or ink

		MRP.Icon(act.icon, tx, mid - size / 2, size, MRP.Alpha(col, alpha))

		tx = tx + size + MRP.S(MRP.Space.XS)
	end

	MRP.Draw.Text(act.label or "", MRP.Font.WorldBodyStrong, tx, mid,
		MRP.Alpha(ink, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

end

 
 
 
 
function World.ActionEnabled(act, ent)
	if not act.enabled then return true end

	return act.enabled(ent) ~= false
end

 
 
 

 
 
 
 
 
local function seed(state)
	state.ox = MRP.S(math.random(-10, 10))
	state.oy = MRP.S(math.random(12, 18))

	 
	 
	state.spring = nil
	state.born = RealTime()
end

local function stateOf(ent)
	local state = states[ent]

	if not state then
		state = { anim = 0, look = 0, ox = 0, oy = 0 }
		states[ent] = state

		seed(state)
	end

	return state
end

 
 
 

 
 
local occEnt, occMe, occSeat, occRide











local function hides(e)
	if e == occEnt or e == occMe then return false end
	if e:IsPlayer() or e:IsNPC() or e:IsNextBot() or e:IsWeapon() or e:IsRagdoll() then return false end
	if occRide and (e == occRide or e == occSeat or e:GetParent() == occRide) then return false end
	if World.Plates[e] or e:GetParent() == occEnt then return false end
	if e:GetNoDraw() then return false end
	 
	 
	 
	if e.MRPWorldNoOcclude then return false end

	local _, _, _, alpha = e:GetColor4Part()
	return alpha >= 250
end












 
 
 
local OCC_KEEP = 0.1
local occIn = { filter = hides, mask = MASK_OPAQUE_AND_NPCS }
local occOut = {}
occIn.output = occOut
local occCache = setmetatable({}, { __mode = "k" })    

local function occluded(ent, pos, eye)
	local now = RealTime()
	local c = occCache[ent]

	if c and now < c.t then return c.hit end

	occEnt, occMe = ent, LocalPlayer()
	occSeat = occMe:InVehicle() and occMe:GetVehicle() or nil
	occRide = IsValid(occSeat) and (IsValid(occSeat:GetParent()) and occSeat:GetParent() or occSeat) or nil

	occIn.start, occIn.endpos = eye, pos
	util.TraceLine(occIn)

	local hit = occOut.Hit and occOut.Fraction < 0.98

	if not c then
		c = {}
		occCache[ent] = c
	end

	c.t, c.hit = now + OCC_KEEP, hit

	return hit
end













local vuCache = setmetatable({}, { __mode = "k" })
function World.Visible(pos, ent, cle)
	local now = CurTime()
	local c = cle ~= nil and vuCache[cle]
	if c and c.t > now then return c.v end

	local me = LocalPlayer()
	if not IsValid(me) then return false end
	local v = not occluded(IsValid(ent) and ent or nil, pos, EyePos())

	if cle ~= nil then
		if c then c.t, c.v = now + 0.15, v
		else vuCache[cle] = { t = now + 0.15, v = v } end
	end
	return v
end








World.Hover = World.Hover or {}

 
 
 
function World.Hovered()
	local h = World.Hover

	if not IsValid(h.ent) then return nil end

	return h.ent, h.act, h.index
end










local frame = {}

 
local function inside(px, py, x, y, w, h)
	return px >= x and px <= x + w and py >= y and py <= y + h
end

 
 
 

World.Focus = World.Focus or nil       
local lastRects = {}                   

 
 
local revealCode, revealAt = nil, -math.huge

function World.Revealing()
	if vgui.CursorVisible() or gui.IsGameUIVisible() then return false end

	local now = RealTime()

	if not revealCode or now - revealAt > 1 then
		local code = input.GetKeyCode(string.upper(revealKey:GetString() or "ALT"))
		if not code or code <= 0 then code = KEY_LALT end
		revealCode, revealAt = code, now
	end

	local code = revealCode
	return input.IsKeyDown(code) or (code == KEY_LALT and input.IsKeyDown(KEY_RALT))
end

local function isVehicle(ent)
	return ent:IsVehicle() or ent.IsGlideVehicle == true
end

local function inAnyVehicle(ply)
	if ply:InVehicle() then return true end
	return ply.GlideGetVehicle ~= nil and IsValid(ply:GlideGetVehicle())
end

 
 
local function aimedPlated()
	local ent = LocalPlayer():GetEyeTrace().Entity
	for _ = 1, 3 do
		if not IsValid(ent) then return nil end
		if World.Plates[ent] then return ent end
		ent = ent:GetParent()
	end
end







 
local candList, candPool = {}, {}

 
local function isOff(state)
	if not state then return true end
	if state.anim > 0.001 or state.look > 0.001 then return false end

	state.anim = 0

	return true
end

local function pickFocus(cands, eye, aim)
	local traced = aimedPlated()
	local prev = World.Focus
	local best, bestScore

	local hx, hy = ScrW() * 0.5, ScrH() * 0.5
	local margin = MRP.S(PLATE_MARGIN)

	for _, c in ipairs(cands) do
		local ent = c.ent
		local score

		if ent == traced then
			score = -1
		else
			local dir = c.center - eye
			local dist = dir:Length()
			if dist > 0 then
				local ang = math.deg(math.acos(math.Clamp(aim:Dot(dir / dist), -1, 1)))
				local cone = math.max(FOCUS_CONE, math.deg(math.atan(c.radius / dist)))
				if ent == prev then cone = cone * FOCUS_KEEP end
				if ang <= cone then score = ang end
			end
		end

		 
		 
		 
		local r = lastRects[ent]
		if ent == prev and r and inside(hx, hy, r.x - margin, r.y - margin, r.w + margin * 2, r.h + margin * 2) then
			score = -2
		end

		if score and (not bestScore or score < bestScore) then best, bestScore = ent, score end
	end

	World.Focus = best
	return best
end

















local NEAR_EVERY = 0.25     
local NEAR_MARGIN = 600     
local nearList, nearCount, nearNext = {}, 0, 0
local nearEye = Vector()

local function refreshNear(eye)
	nearCount = 0

	for ent, opts in pairs(World.Plates) do
		if not IsValid(ent) then
			World.Plates[ent] = nil
			states[ent] = nil
			lastRects[ent] = nil
		else
			local state = states[ent]
			local appear, hide = World.Distances(opts)
			local reach = math.max(appear, hide) + ent:BoundingRadius() + NEAR_MARGIN

			if (state and state.anim > 0.001) or eye:DistToSqr(ent:WorldSpaceCenter()) <= reach * reach then
				nearCount = nearCount + 1
				nearList[nearCount] = ent
			end
		end
	end

	for i = nearCount + 1, #nearList do nearList[i] = nil end

	nearEye:Set(eye)
	nearNext = RealTime() + NEAR_EVERY
	World.NearDirty = false
end

local rectOf = setmetatable({}, { __mode = "k" })    
















local function plateStyle()
	return (MRP.VifStyle and MRP.VifStyle.Plate) or {}
end

 
local function springTo(state, tx, ty)
	local st = plateStyle()
	local sp = state.spring

	if not sp then
		sp = { x = tx, y = ty + MRP.S(st.Rise or 22), vx = 0, vy = 0 }
		state.spring = sp
	end

	 
	if math.abs(tx - sp.x) > MRP.S(500) or math.abs(ty - sp.y) > MRP.S(500) then
		sp.x, sp.y, sp.vx, sp.vy = tx, ty, 0, 0
	end

	local dt = math.min(FrameTime(), 0.05)
	local k, d = st.Stiffness or 260, st.Damping or 20

	sp.vx = sp.vx + ((tx - sp.x) * k - sp.vx * d) * dt
	sp.vy = sp.vy + ((ty - sp.y) * k - sp.vy * d) * dt
	sp.x = sp.x + sp.vx * dt
	sp.y = sp.y + sp.vy * dt

	return sp.x, sp.y, sp.vx
end

local BUBBLE_MAT, BUBBLE_VEC, BUBBLE_ANG = Matrix(), Vector(), Angle()

 
local function pushBubble(px, py, scale, tilt)
	BUBBLE_MAT:Identity()
	BUBBLE_VEC:SetUnpacked(px, py, 0)
	BUBBLE_MAT:Translate(BUBBLE_VEC)
	BUBBLE_ANG:SetUnpacked(0, tilt, 0)
	BUBBLE_MAT:Rotate(BUBBLE_ANG)
	BUBBLE_VEC:SetUnpacked(scale, scale, 1)
	BUBBLE_MAT:Scale(BUBBLE_VEC)
	BUBBLE_VEC:SetUnpacked(-px, -py, 0)
	BUBBLE_MAT:Translate(BUBBLE_VEC)

	cam.PushModelMatrix(BUBBLE_MAT, true)
end

local tailTri = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

World.BubbleLine = 1    

 
 
 
 
 
local function drawTail(x, y, w, h, tipX, alpha, accent)
	local st = plateStyle()
	local half, len = MRP.S(st.TailWidth or 9), MRP.S(st.TailLength or 11)
	local r = MRP.S(MRP.Radius.LG)
	local line = MRP.S(World.BubbleLine)
	local bx = math.Clamp(tipX, x + r + half, x + w - r - half)
	local base = y + h - line / 2
	local tipY = y + h + len

	local bg = MRP.Alpha(MRP.Color.OverlayBg, alpha)

	tailTri[1].x, tailTri[1].y = bx - half - line, y + h - line - MRP.S(1)
	tailTri[2].x, tailTri[2].y = bx + half + line, y + h - line - MRP.S(1)
	tailTri[3].x, tailTri[3].y = bx, tipY

	draw.NoTexture()
	surface.SetDrawColor(bg.r, bg.g, bg.b, bg.a)
	surface.DrawPoly(tailTri)

	local edge = MRP.Alpha(accent, alpha * 0.85)

	MRP.Draw.Stroke(bx - half, base, bx, tipY - line / 2, line, edge, true)
	MRP.Draw.Stroke(bx + half, base, bx, tipY - line / 2, line, edge, true)
end

local function drawAll()
	 
	if MRP.Overlay and MRP.Overlay.Active() then
		World.Hover.ent = nil
		World.FocusLive = false

		return
	end

	if not MRP.Draw or not MRP.World then return end

	local eye = EyePos()
	local aim = EyeVector()
	local count = 0
	local me = LocalPlayer()
	local reveal = World.Revealing()
	local driving = inAnyVehicle(me)

	 
	 
	if World.NearDirty or RealTime() >= nearNext or eye:DistToSqr(nearEye) > (NEAR_MARGIN / 2) ^ 2 then
		refreshNear(eye)
	end

	 
	 
	 
	local cands = candList
	local nc = 0
	for i = 1, nearCount do
		local ent = nearList[i]
		local opts = World.Plates[ent]

		if opts and IsValid(ent) and not (driving and isVehicle(ent)) and not ent:IsDormant() then
			local appear, hide = World.Distances(opts)
			local state = states[ent]
			local limit = (state and state.anim > 0.01) and hide or appear
			local center = ent:WorldSpaceCenter()
			if eye:DistToSqr(center) <= (limit + ent:BoundingRadius()) ^ 2 then
				nc = nc + 1

				local c = candPool[nc]

				if not c then
					c = {}
					candPool[nc] = c
				end

				c.ent, c.center, c.radius = ent, center, ent:BoundingRadius() * 0.6
				cands[nc] = c
			end
		end
	end
	for k = nc + 1, #cands do cands[k] = nil end
	local focus = pickFocus(cands, eye, aim)

	 
	for i = 1, nearCount do
		local ent = nearList[i]
		local opts = World.Plates[ent]

		if not opts then
			 
		elseif not IsValid(ent) then
			World.Plates[ent] = nil
			states[ent] = nil
			lastRects[ent] = nil
		elseif ent ~= focus and not reveal and not opts.always and isOff(states[ent]) then
			





		else
			local state = stateOf(ent)
			 
			 
			local cx, cy = 0, 0
			if opts.center then local c = ent:OBBCenter() cx, cy = c.x, c.y end
			local head = ent:LocalToWorld(Vector(cx, cy, ent:OBBMaxs().z + (opts.offset or OFFSET)))

			local appear, hide = World.Distances(opts)

			 
			 
			local limit = state.anim > 0.01 and hide or appear

			 
			 
			local from = head

			if not opts.always and ent.NearestPoint and World.HasKeys(opts) then from = ent:NearestPoint(eye) end

			local inRange = eye:DistToSqr(from) <= limit * limit
			 
			 
			 
			local hidden = (driving and isVehicle(ent)) or ent:IsDormant()

			 
			local near = inRange and not hidden and (ent == focus or reveal or opts.always == true)


			







			if near and state.anim <= 0.001 then seed(state) end

			local speed = opts.always and (opts.speed or SPEED_IN) or math.max(opts.speed or 0, SPEED_FOCUS)
			state.anim = MRP.Approach(state.anim, near and 1 or 0, speed)

			local screen = state.anim > 0.004 and head:ToScreen() or nil
			local visible = screen and screen.visible or false

			if visible and opts.occlude ~= false and occluded(ent, head, eye) then
				visible = false
			end

			state.look = MRP.Approach(state.look, visible and 1 or 0, SPEED_LOOK)

			local alpha = MRP.Ease.InOutQuad(state.anim) * state.look

			if alpha > 0.004 and screen then
				if opts.update then opts.update(opts, ent) end

				World.Override(opts, ent)

				 
				 
				local rest = 1 - MRP.Ease.OutCubic(state.anim)

				local w = World.PlateWidth(opts)
				local h = World.PlateHeight(opts)

				 
				 
				count = count + 1

				local slot = frame[count]

				if not slot then
					slot = {}
					frame[count] = slot
				end

				slot.ent = ent
				slot.opts = opts
				slot.alpha = 255 * alpha
				slot.x = screen.x - w / 2 + state.ox * rest
				slot.y = screen.y - h - MRP.S(MRP.Space.XXS) + state.oy * rest

				 
				 
				if opts.side then
					local sx, sy0, sy1 = World.SideAnchor(ent)
					if sx then
						local gap = MRP.S(MRP.Space.LG)
						local x = sx + gap
						if x + w > ScrW() - gap then x = select(4, World.SideAnchor(ent)) - gap - w end
						slot.x = math.Clamp(x, gap, ScrW() - w - gap) + state.ox * rest
						slot.y = math.Clamp((sy0 + sy1) / 2 - h / 2, gap, ScrH() - h - gap) + state.oy * rest
					end
				end
				slot.w = w
				slot.h = h
				slot.dist = eye:DistToSqr(head)

				 
				 
				 
				local drift = math.max(math.abs(state.ox * rest), math.abs(state.oy * rest))

				 
				slot.vif = nil

				if MRP.Vif and not MRP.Vif.Reduced then
					local st = plateStyle()
					local tail = opts.side and 0 or MRP.S(st.TailLength or 11)
					local tx = opts.side and (slot.x - state.ox * rest) or (screen.x - w / 2)
					local ty = opts.side and (slot.y - state.oy * rest) or (screen.y - h - tail)
					local px, py, vx = springTo(state, tx, ty)
					local t = math.Clamp((RealTime() - (state.born or 0)) / (st.Pop or 0.38), 0, 1)

					slot.x, slot.y = px, py
					slot.vif = true
					slot.tail = not opts.side
					slot.tipX, slot.tipY = screen.x, py + h + tail
					slot.tilt = math.Clamp(-vx * (st.Lean or 0.012), -(st.LeanMax or 7), st.LeanMax or 7)
					local from = st.PopFrom or 0.85
					slot.scale = from + (1 - from) * MRP.Vif.Ease.pop(t)

					drift = math.max(math.abs(tx - px), math.abs(ty - py))
				end

				slot.live = drift <= MRP.S(ACTION_DRIFT)
					and alpha > 0.85
					and World.Rows(opts) ~= nil
			end
		end
	end

	 
	




	local hx, hy = ScrW() * 0.5, ScrH() * 0.5
	local best, bestAct, bestIndex, bestDist = nil, nil, nil, nil

	if not vgui.CursorVisible() then
		for i = 1, count do
			local slot = frame[i]

			 
			 
			 
			 
			 
			if slot.live and (isVehicle(slot.ent) or slot.opts.select == false) and inside(hx, hy, slot.x, slot.y, slot.w, slot.h) then
				local rows = World.Rows(slot.opts)
				for index in ipairs(rows) do
					local rx, ry, rw, rh = World.ActionRect(slot.x, slot.y, slot.opts, index)

					if rx and inside(hx, hy, rx, ry, rw, rh) then
						 
						 
						if not bestDist or slot.dist < bestDist then
							best, bestAct, bestIndex, bestDist =
								slot.ent, rows[index], index, slot.dist
						end

						break
					end
				end
			end
		end
	end

	 
	local aimed = best ~= nil
	if aimed and states[best] then states[best].sel, states[best].selT = bestIndex, RealTime() end
	World.FocusLive = false

	 
	 
	 
	 
	if not aimed and IsValid(focus) and not isVehicle(focus) and not vgui.CursorVisible() then
		for i = 1, count do
			local slot = frame[i]
			if slot.ent == focus then
				 
				if World.SelectsOnFocus(slot.opts) then
					World.FocusLive = true
					local idx = World.SelectedIndex(slot.opts, focus)
					if idx then best, bestAct, bestIndex = focus, World.Rows(slot.opts)[idx], idx end
				end
				break
			end
		end
	end

	 
	 
	 
	if aimed and (World.Hover.ent ~= best or World.Hover.index ~= bestIndex) then
		MRP.Play("Hover")
	end

	World.Hover.ent = best
	World.Hover.act = bestAct
	World.Hover.index = bestIndex

	 
	for k in pairs(lastRects) do lastRects[k] = nil end

	for i = 1, count do
		local slot = frame[i]
		local hover = slot.ent == best and bestIndex or nil

		local rect = rectOf[slot.ent]

		if not rect then
			rect = {}
			rectOf[slot.ent] = rect
		end

		rect.x, rect.y, rect.w, rect.h = slot.x, slot.y, slot.w, slot.h
		lastRects[slot.ent] = rect

		if slot.vif then
			local tipX = slot.tail and slot.tipX or slot.x + slot.w / 2
			local tipY = slot.tail and slot.tipY or slot.y + slot.h / 2

			pushBubble(tipX, tipY, math.max(slot.scale or 1, 0.01), slot.tilt or 0)
			render.PushFilterMag(TEXFILTER.ANISOTROPIC)
			render.PushFilterMin(TEXFILTER.ANISOTROPIC)

			World.DrawPlate(slot.x, slot.y, slot.opts, slot.alpha, hover, slot.ent)

			if slot.tail then
				local tone = TONES[slot.opts.tone or "default"] or TONES.default

				drawTail(slot.x, slot.y, slot.w, slot.h, slot.tipX, slot.alpha,
					MRP.Color[tone.color] or MRP.Color.Primary)
			end

			render.PopFilterMin()
			render.PopFilterMag()
			cam.PopModelMatrix()
		else
			World.DrawPlate(slot.x, slot.y, slot.opts, slot.alpha, hover, slot.ent)
		end

		 
		 
		 
		slot.ent = nil
		slot.opts = nil
	end
end

 
hook.Add("HUDPaint", "MRP.World", function()
	local screen = MRP.Draw.Screen

	if screen then screen(drawAll) else drawAll() end
end)

local SEL_HOLD = 4    


















local menuRows = setmetatable({}, { __mode = "k" })
local shownCache = setmetatable({}, { __mode = "k" })

 
 
 
 
 
function World.ShownActions(opts)
	local list = opts.actions
	if not list then return nil end

	local filtered = false
	for _, act in ipairs(list) do
		if act.visible then filtered = true break end
	end
	if not filtered then return list end

	local fr = FrameNumber()
	local c = shownCache[opts]
	if c and c.fr == fr and c.src == list then return c.list end

	local out = {}
	for _, act in ipairs(list) do
		local ok, v = true, true
		if act.visible then ok, v = pcall(act.visible, opts.mrpEnt) end
		if not ok or v ~= false then out[#out + 1] = act end
	end
	shownCache[opts] = { fr = fr, src = list, list = out }
	return out
end

function World.Rows(opts)
	local list = World.ShownActions(opts)
	local tabs = opts.tabs

	if (not list or #list == 0) and not (tabs and #tabs > 0) then return nil end
	if list and #list == 1 and not (tabs and #tabs > 0) and not opts.menu then return list end
	 
	 
	if not MRP.Interact then return list end

	local rows = menuRows[opts]
	if not rows then
		rows = { {
			label = "Interagir", icon = "menu", menu = true,
			onUse = function(ent) if MRP.Interact then MRP.Interact.FromPlate(ent, opts) end end,
		} }
		menuRows[opts] = rows
	end
	rows[1].label = opts.menuLabel or "Interagir"
	rows[1].icon = opts.menuIcon or "menu"

	return rows
end

 
function World.SelectsOnFocus(opts)
	 
	if opts.select == false then return false end
	return World.Rows(opts) ~= nil
end

 
 
 
function World.SelectedIndex(opts, ent)
	local list = World.Rows(opts) or {}
	local st = stateOf(ent)

	if st.sel and list[st.sel] then
		if World.ActionEnabled(list[st.sel], ent) or RealTime() - (st.selT or 0) < SEL_HOLD then
			return st.sel
		end
	end

	for i, act in ipairs(list) do
		if World.ActionEnabled(act, ent) then return i end
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
 

hook.Add("PlayerBindPress", "MRP.World", function(ply, bind, pressed)
	if not pressed or bind ~= "+use" then return end

	local ent, act = World.Hovered()

	if not ent or not act then return end
	if not World.ActionEnabled(act, ent) then
		MRP.Play("Warning")
		local why = act.why and act.why(ent)
		if isstring(why) and why ~= "" then MRP.Notify(why, "warning", 3) end
		return true
	end

	MRP.Play("Click")

	if act.onUse then act.onUse(ent, act) end

	return true
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local stack = { frame = -1, cur = {}, last = {} }

 
function World.StackBottom()
	local hud = MRP_HUD and MRP_HUD.Config and MRP_HUD.Config.MarginY or 28

	return ScrH() - MRP.SH(hud)
end

function World.UnderReticle(key, h, order)
	order = order or 50

	local frame = FrameNumber()

	if frame ~= stack.frame then
		 
		 
		stack.last, stack.cur = stack.cur, stack.last

		for _, e in pairs(stack.cur) do e.live = false end

		 
		for _, e in pairs(stack.last) do
			if e.frame ~= frame - 1 then e.live = false end
		end

		stack.frame = frame
	end

	local e = stack.cur[key]

	if not e then
		e = {}
		stack.cur[key] = e
	end

	e.h, e.order, e.frame, e.live = h, order, frame, true

	 
	 
	local y = World.StackBottom() - h
	local gap = MRP.SH(MRP.Space.XS)

	for k, o in pairs(stack.last) do
		if o.live and k ~= key and (o.order > order or (o.order == order and k > key)) then
			y = y - o.h - gap
		end
	end

	return y
end

 
function World.DrawPlateUnderReticle(key, opts, alpha, order)
	local w = World.PlateWidth(opts)
	local y = World.UnderReticle(key, World.PlateHeight(opts), order)

	World.DrawPlate(ScrW() / 2 - w / 2, y, opts, alpha or 255)
end



















local AIM_CONE = 0.996       
local AIM_LINGER = 0.5       
local AIM_MAX = 2000         
local AIM_MASK = MASK_SOLID  

local aim = { frame = -1, ply = nil, lostAt = 0 }
 
 
 
local aimFilter = {}
local aimTrace = { filter = aimFilter, mask = AIM_MASK, output = {} }

 
local function playerOf(ent)
	if not IsValid(ent) then return nil end
	if ent:IsPlayer() then return ent end

	 
	for _, ply in player.Iterator() do
		if ply:InVehicle() then
			local seat = ply:GetVehicle()
			if seat == ent or (IsValid(seat) and seat:GetParent() == ent) then return ply end
		end
	end
end

 
local function clearTo(me, ply, eye, pos)
	aimTrace.start = eye
	aimTrace.endpos = pos
	aimFilter[1] = me
	aimFilter[2] = ply
	aimFilter[3] = ply:InVehicle() and ply:GetVehicle() or nil
	aimTrace.filter = aimFilter

	return not util.TraceLine(aimTrace).Hit
end

local function updateAim()
	local frame = FrameNumber()
	if aim.frame == frame then return end
	aim.frame = frame

	local me = LocalPlayer()
	if not IsValid(me) then aim.ply = nil return end

	local eye = EyePos()
	local found = nil

	 
	local tr = util.TraceLine({
		start = eye,
		endpos = eye + EyeAngles():Forward() * AIM_MAX,
		filter = me,
		mask = bit.bor(AIM_MASK, CONTENTS_HITBOX, CONTENTS_MONSTER),
	})
	local hit = playerOf(tr.Entity)
	if hit and hit ~= me then found = hit end

	 
	if not found then
		local fwd = EyeAngles():Forward()
		local best, bestDot = nil, AIM_CONE

		for _, ply in player.Iterator() do
			if ply ~= me and ply:Alive() then
				local pos = ply:WorldSpaceCenter()
				local dir = pos - eye
				local dist = dir:Length()

				if dist > 1 and dist <= AIM_MAX then
					dir:Mul(1 / dist)
					local dot = fwd:Dot(dir)
					if dot > bestDot and clearTo(me, ply, eye, ply:EyePos()) then best, bestDot = ply, dot end
				end
			end
		end

		found = best
	end

	if found then
		aim.ply, aim.lostAt = found, nil
	elseif aim.ply and not aim.lostAt then
		aim.lostAt = RealTime()
	end
end

 
 
 
 
function MRP.World.AimedPlayer(ply, range)
	updateAim()

	if not IsValid(ply) or aim.ply ~= ply then return 0 end

	local eye = EyePos()
	if range and ply:EyePos():DistToSqr(eye) > range * range then return 0 end

	 
	if aim.lostAt then
		local f = 1 - (RealTime() - aim.lostAt) / AIM_LINGER
		if f <= 0 then aim.ply = nil return 0 end
		if not clearTo(LocalPlayer(), ply, eye, ply:EyePos()) then aim.ply = nil return 0 end

		return f
	end

	return 1
end

