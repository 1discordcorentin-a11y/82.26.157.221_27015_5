-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_session.lua







































































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local S = function(v) return MRP.S(v) end

T.NW_PAINT_PREVIEW = T.NW_PAINT_PREVIEW or "mrp_tuning.paintpreview"

local NW_SESSION = "mrp_tuning.session"
local NW_SESSION_OWNER = "mrp_tuning.sessionowner"

local NW_SESSION_ID = "mrp_tuning.sessid"

 
T.SESSION_SET, T.SESSION_REMOVE, T.SESSION_KEEP, T.SESSION_CLEAR = 0, 1, 2, 3

 
 
T.SESSION_RECAP = "recap"
T.SESSION_STICKERS = "stickers"

 
T.SESSION_STICKER_ADD, T.SESSION_STICKER_REMOVE = 0, 1

 
 
local function isStep(focus)
	return isstring(focus) and ((T.PaintLayerByID[focus] ~= nil and not (T.IsStickerLayer and T.IsStickerLayer(focus)))
		or focus == T.SESSION_RECAP or focus == T.SESSION_STICKERS)
end

 
 
T.SessionReactions = {
	{ id = 1, label = "J'aime", icon = "like" },
	{ id = 2, label = "Pas convaincu", icon = "minus" },
	{ id = 3, label = "Celle-ci !", icon = "star" },
	{ id = 4, label = "Prêt pour le devis", icon = "check", client = true },
	{ id = 5, label = "Autre chose ?", icon = "refresh", client = true },
}






function T.SessionVoiceBridge(listener, talker)
	local id = listener:GetNW2Int(NW_SESSION_ID, 0)

	return id ~= 0 and id == talker:GetNW2Int(NW_SESSION_ID, 0)
end

local function voiceBridge()
	if MRP_Voice and MRP_Voice.AddBridge then
		MRP_Voice.AddBridge("mrp_tuning_session", T.SessionVoiceBridge)
	end
end

voiceBridge()
hook.Add("Initialize", "mrp_tuning.SessionVoice", voiceBridge)

 
local function composer(sess)
	return sess ~= nil and sess.role == "mech"
end

 







local function hasHand(sess)
	return sess ~= nil and sess.role == "client"
end

 
local OVERLAY = "mrp_tuning_session"

local NOTICE_LIFE = 6          
local REACT_COOLDOWN = 1.3    
local POINTER_EVERY = 0.2     
local POINTER_LIFE = 8        
local BUBBLE_LIFE = 5         
local HELP_LIFE = 14          

 
 
 








local PRESETS = {
	overview  = { yaw = 35, pitch = 14, dist = 2.1 },
	primary   = { yaw = 35, pitch = 14, dist = 2.1 },
	secondary = { yaw = 60, pitch = 10, dist = 2.0 },
	pearl     = { yaw = 30, pitch = 18, dist = 1.9 },
	rims      = { yaw = 90, pitch = 6, dist = 0.95, wheel = true },
	pattern   = { yaw = 40, pitch = 24, dist = 2.0 },
	glass     = { yaw = 90, pitch = 8, dist = 1.9 },
	neon      = { yaw = 55, pitch = 4, dist = 2.0, low = true },
	headlight = { yaw = 22, pitch = 8, dist = 1.8 },
	smoke     = { yaw = 150, pitch = 10, dist = 2.0 },
	recap     = { yaw = 35, pitch = 14, dist = 2.1 },
	stickers  = { yaw = 55, pitch = 16, dist = 2.0 },
}

local HULL = Vector(5, 5, 5)
local PITCH_MIN, PITCH_MAX = -8, 72

 
 
local OVERVIEW_DIST = 2.1









local function freeZone(sess)
	local sw = math.max(ScrW(), 1)

	if IsValid(sess.view) then return math.Clamp(sess.view:GetWide() / sw, 0.3, 1) end
	if IsValid(sess.studio) then return math.Clamp(sess.studio:GetPos() / sw, 0.3, 1) end

	return 0.62
end

 
 
local function tanHalfH(fov)
	return math.tan(math.rad(math.Clamp(fov or 75, 20, 140) / 2)) * (ScrW() / math.max(ScrH(), 1)) * 0.75
end

local function viewFov(cam)
	if cam.fov then return cam.fov end

	local me = LocalPlayer()

	return IsValid(me) and me:GetFOV() or 75
end

 
 
local function fitDistance(sess, r)
	local d = r * 1.25 / (freeZone(sess) * tanHalfH(viewFov(sess.cam)))

	return math.Clamp(d, r * 1.4, r * 3.2)
end

local function carRadius(car)
	local r = car:BoundingRadius()

	return (r and r > 20) and r or 120
end

 
local function frontWheel(car)
	local best

	for _, w in ipairs(car:GetChildren()) do
		if IsValid(w) and w:GetClass() == "glide_wheel" then
			local lp = car:WorldToLocal(w:GetPos())

			if not best or lp.x > best.x + 4 or (math.abs(lp.x - best.x) <= 4 and lp.y > best.y) then best = lp end
		end
	end

	return best
end

 
local function applyPreset(sess, layerID, instant)
	local car = sess.ent
	if not IsValid(car) then return end

	local p = PRESETS[layerID] or PRESETS.overview
	local cam = sess.cam
	local mins, maxs = car:OBBMins(), car:OBBMaxs()
	local r = carRadius(car)

	local target = (mins + maxs) * 0.5
	local yaw = p.yaw

	if p.wheel then
		local w = frontWheel(car)

		if w then
			target = w
			yaw = w.y >= 0 and 90 or -90
		end
	elseif p.low then
		target = Vector(target.x, target.y, mins.z + (maxs.z - mins.z) * 0.25)
	end

	 
	 
	local dist = p.wheel and p.dist * r or fitDistance(sess, r) * p.dist / OVERVIEW_DIST

	cam.tYaw, cam.tPitch, cam.tDist, cam.tTarget = yaw, p.pitch, dist, target
	cam.minDist, cam.maxDist = r * (p.wheel and 0.45 or 0.7), r * 4

	if instant or not cam.target then
		cam.yaw, cam.pitch, cam.dist, cam.target = cam.tYaw, cam.tPitch, cam.tDist, cam.tTarget
	end
end

hook.Add("CalcView", "mrp_tuning.Session", function(_ply, _origin, _angles, fov)
	local sess = T.Session
	local cam = sess and sess.cam
	if not cam or not cam.target then return end

	local car = sess.ent
	if not IsValid(car) then return end

	 
	local k = 1 - math.exp(-FrameTime() * 9)

	cam.yaw = cam.yaw + math.AngleDifference(cam.tYaw, cam.yaw) * k
	cam.pitch = Lerp(k, cam.pitch, cam.tPitch)
	cam.dist = Lerp(k, cam.dist, cam.tDist)
	cam.target = LerpVector(k, cam.target, cam.tTarget)

	cam.fov = fov

	local center = car:LocalToWorld(cam.target)
	local orbit = Angle(cam.pitch, car:GetAngles().y + 180 + cam.yaw, 0)

	










	local off = math.deg(math.atan((1 - freeZone(sess)) * tanHalfH(fov)))
	local ang = Angle(cam.pitch, orbit.y - off, 0)
	local want = center - orbit:Forward() * cam.dist

	 
	 
	local tr = util.TraceHull({
		start = center,
		endpos = want,
		mins = -HULL,
		maxs = HULL,
		mask = MASK_SOLID_BRUSHONLY,
	})

	return { origin = tr.HitPos, angles = ang, fov = fov, drawviewer = false }
end)

 
 
 

 
 
local function inSession()
	return T.Session ~= nil and T.Session.ui == true
end

hook.Add("PrePlayerDraw", "mrp_tuning.Session", function()
	if inSession() then return true end
end)

hook.Add("PreDrawViewModel", "mrp_tuning.Session", function()
	if inSession() then return true end
end)

hook.Add("PreDrawPlayerHands", "mrp_tuning.Session", function()
	if inSession() then return true end
end)

hook.Add("HUDShouldDraw", "mrp_tuning.Session", function(name)
	if name == "CHudCrosshair" and inSession() then return false end
end)






 
 
T.SessionHidden = T.SessionHidden or {}
T.SessionNoDraw = T.SessionNoDraw or function() end

local hidden = T.SessionHidden
local noDraw = T.SessionNoDraw
local nextHide = 0

local function hideAttachments()
	for _, p in ipairs(player.GetAll()) do
		for _, child in ipairs(p:GetChildren()) do
			if IsValid(child) and child.RenderOverride ~= noDraw then
				hidden[child] = { prev = child.RenderOverride }
				child.RenderOverride = noDraw
			end
		end

		local w = p:GetActiveWeapon()

		if IsValid(w) and w.RenderOverride ~= noDraw then
			hidden[w] = { prev = w.RenderOverride }
			w.RenderOverride = noDraw
		end
	end
end

local function restoreAttachments()
	for ent, rec in pairs(hidden) do
		if IsValid(ent) and ent.RenderOverride == noDraw then ent.RenderOverride = rec.prev end
	end

	table.Empty(hidden)
end

 
hook.Add("StartCommand", "mrp_tuning.Session", function(ply, cmd)
	if ply == LocalPlayer() and inSession() then
		cmd:ClearMovement()
		cmd:ClearButtons()
	end
end)

 
 
local ALLOWED_BINDS = { "voicerecord", "mrp_voice_mode", "messagemode", "toggleconsole", "showscores", "jpeg", "screenshot" }

hook.Add("PlayerBindPress", "mrp_tuning.Session", function(_ply, bind)
	if not inSession() then return end

	bind = string.lower(bind or "")

	for _, b in ipairs(ALLOWED_BINDS) do
		if string.find(bind, b, 1, true) then return end
	end

	return true
end)

 
 
hook.Add("OnTextEntryGetFocus", "mrp_tuning.Session", function(pnl)
	local studio = T.Session and T.Session.studio

	if IsValid(studio) and IsValid(pnl) and (pnl == studio or pnl:HasParent(studio)) then
		studio:SetKeyboardInputEnabled(true)
	end
end)

hook.Add("OnTextEntryLoseFocus", "mrp_tuning.Session", function(pnl)
	local studio = T.Session and T.Session.studio

	if IsValid(studio) and IsValid(pnl) and (pnl == studio or pnl:HasParent(studio)) then
		studio:SetKeyboardInputEnabled(false)
	end
end)

 
 
 

 
function T.SessionWord(codes)
	local parts = {}

	for _, layer in ipairs(T.JobLayers or T.PaintLayers) do
		local code = codes and codes[layer.id]

		if code and code ~= "1" then
			local spec, canon = T.ParsePaint(layer.id, code)
			if spec then parts[#parts + 1] = layer.id .. ":" .. canon end
		end
	end

	return #parts > 0 and table.concat(parts, "|") or "none"
end

 
 
function T.SessionLocalPreview(codes)
	local sess = T.Session
	if not sess or not IsValid(sess.ent) or not isfunction(T.SetLocalPaintPreview) then return end

	local word = codes and T.SessionWord(codes) or nil
	if word == sess.localWord then return end

	sess.localWord = word
	T.SetLocalPaintPreview(sess.ent, word)
end

 
 
 

function T.SessionSendCart(op, layerID, code)
	if not T.Session then return end

	net.Start("mrp_tuning.SessionCart")
		net.WriteUInt(op, 2)
		MRP.Net.WriteString(layerID or "", 16)
		MRP.Net.WriteString(code or "", 16)
	net.SendToServer()
end

 
 
 

 
function T.SessionStep()
	local sess = T.Session

	return sess and sess.mechFocus or nil
end

 
function T.SessionHasHand()
	return hasHand(T.Session)
end

 
function T.SessionCanEditStickers()
	local sess = T.Session

	return composer(sess) or hasHand(sess)
end

 
 
function T.SessionCanGiveHand()
	local sess = T.Session

	return composer(sess) and not sess.self and sess.clientIn == true and sess.myFocus == T.SESSION_STICKERS
end

 
function T.SessionGiveHand(on)
	local sess = T.Session
	if not composer(sess) then return end

	net.Start("mrp_tuning.SessionHand")
		net.WriteBool(on == true)
	net.SendToServer()
end

local function sendSticker(op, place, id, hex, size)
	local sess = T.Session
	if not T.SessionCanEditStickers() then return false end

	net.Start("mrp_tuning.SessionSticker")
		net.WriteUInt(op, 2)
		MRP.Net.WriteString(tostring(place or ""), 16)
		MRP.Net.WriteString(tostring(id or ""), 24)
		MRP.Net.WriteString(isstring(hex) and hex or "", 7)
		net.WriteUInt(math.Clamp(math.floor(tonumber(size) or 0), 0, 7), 3)
	net.SendToServer()

	return sess ~= nil
end

 
 
 
 
function T.SessionStickerAdd(id, place, hex, size)
	return sendSticker(T.SESSION_STICKER_ADD, place, id, hex, size)
end

 
function T.SessionStickerRemove(place)
	return sendSticker(T.SESSION_STICKER_REMOVE, place)
end

 
 
 
function T.SessionStickers()
	local sess = T.Session
	if not sess or not T.StickerList then return {} end

	local job = {}

	for _, layer in ipairs(T.StickerLayers or {}) do
		local v = sess.cart and sess.cart[layer.id]
		if v == nil then v = sess.fitted and sess.fitted[layer.id] end

		job[layer.id] = v
	end

	local list = T.StickerList(job)

	for _, e in ipairs(list) do
		local inCart = sess.cart and sess.cart[e.layer] ~= nil
		e.by = inCart and sess.cartBy[e.layer] or nil
		e.fitted = not inCart
	end

	return list
end

function T.SessionStickerCount()
	return #T.SessionStickers()
end

function T.SessionStickerMax()
	local sess = T.Session

	return sess and sess.stickerMax or T.StickerMax or 6
end

 
 
function T.SessionQuoteSend(labour, margin, buy)
	net.Start("mrp_tuning.SessionQuote")
		net.WriteUInt(math.max(0, math.floor(tonumber(labour) or 0)), 32)
		net.WriteUInt(math.Clamp(math.floor(tonumber(margin) or 0), 0, 255), 8)
		net.WriteBool(buy == true)
	net.SendToServer()
end

 
 
 
function T.SessionStartRequest(car)
	net.Start("mrp_tuning.SessionStart")
		net.WriteEntity(IsValid(car) and car or NULL)
	net.SendToServer()
end

 
 
function T.SessionLeaveRequest()
	net.Start("mrp_tuning.SessionLeave")
	net.SendToServer()

	 
	if T.Session then T.SessionLeft = { id = T.Session.id, untilT = RealTime() + 1.5 } end

	if T.SessionClose then T.SessionClose() end
end

 
 
function T.SessionPoint(layerID, code)
	local sess = T.Session
	if not composer(sess) and not hasHand(sess) then return end

	sess.myLayer, sess.myCode = layerID, code
	sess.ptrDirty = true
end

 
 
function T.SessionFocus(layerID)
	local sess = T.Session
	if not sess then return end

	if sess.myFocus ~= layerID then
		sess.myFocus = layerID
		if composer(sess) then sess.ptrDirty = true end

		if sess.cam then applyPreset(sess, layerID, false) end
	end
end

 
function T.SessionRecenter()
	local sess = T.Session
	if not sess then return end

	if IsValid(sess.viewer) and IsValid(sess.studio) and sess.studio.RecenterView then
		sess.studio:RecenterView()
	elseif sess.cam then
		applyPreset(sess, sess.myFocus or "overview", false)
	end
end

function T.SessionReact(id)
	local sess = T.Session
	if not sess or sess.role == "spectator" then return end

	local r = T.SessionReactions[id]
	if not r then return end

	if RealTime() < (sess.reactNext or 0) then return end
	sess.reactNext = RealTime() + REACT_COOLDOWN

	 
	 
	 
	local layerID, code = sess.myLayer, sess.myCode

	if not layerID and not composer(sess) then
		local p = T.SessionMechPointer()
		if p then layerID, code = p.layer, p.code end
	end

	if not layerID and sess.myFocus and T.PaintLayerByID[sess.myFocus] and IsValid(sess.studio) and sess.studio.Result then
		layerID, code = sess.myFocus, sess.studio:Result()[sess.myFocus]
	end

	net.Start("mrp_tuning.SessionReact")
		net.WriteUInt(id, 3)
		MRP.Net.WriteString(layerID or "", 16)
		MRP.Net.WriteString(code or "", 16)
	net.SendToServer()
end

 
 
 
 
 
 
 
function T.SessionSuggest(layerID, code)
	local sess = T.Session
	if not sess or sess.role ~= "client" or not isstring(layerID) or not isstring(code) then return false end

	if RealTime() < (sess.reactNext or 0) then return false end
	sess.reactNext = RealTime() + REACT_COOLDOWN

	net.Start("mrp_tuning.SessionReact")
		net.WriteUInt(3, 3)
		MRP.Net.WriteString(layerID, 16)
		MRP.Net.WriteString(code, 16)
	net.SendToServer()

	return true
end










local voiceHeld, voiceCode, voiceNext = false, nil, 0

hook.Add("Think", "mrp_tuning.SessionVoiceKey", function()
	local sess = T.Session
	local on = false

	if sess and sess.ui then
		local now = RealTime()

		if now >= voiceNext then
			voiceNext = now + 1

			local key = input.LookupBinding("+voicerecord", true)
			local code = key and input.GetKeyCode(key) or nil

			voiceCode = (code and code >= MOUSE_FIRST and code <= MOUSE_LAST) and code or nil
		end

		on = voiceCode ~= nil and input.IsMouseDown(voiceCode)
	elseif not voiceHeld then
		return
	end

	if on ~= voiceHeld then
		voiceHeld = on
		if permissions and permissions.EnableVoiceChat then permissions.EnableVoiceChat(on) end
	end
end)

hook.Add("Think", "mrp_tuning.Session", function()
	local sess = T.Session
	if not sess then return end

	local now = RealTime()

	 
	 
	if sess.ui and sess.studio ~= nil and not IsValid(sess.studio) and not sess.closing then
		T.SessionLeaveRequest()
		return
	end

	if sess.ptrDirty and now >= (sess.ptrNext or 0) and (composer(sess) or hasHand(sess)) then
		sess.ptrDirty = false
		sess.ptrNext = now + POINTER_EVERY

		net.Start("mrp_tuning.SessionPointer")
			MRP.Net.WriteString(sess.myFocus or "", 16)
			MRP.Net.WriteString(sess.myLayer or "", 16)
			MRP.Net.WriteString(sess.myCode or "", 16)
		net.SendToServer()
	end

	if sess.ui and now >= nextHide then
		nextHide = now + 0.25

		 
		if sess.cam then hideAttachments() end

		 
		 
		local q = T.QuoteUI
		if IsValid(q) and q:IsKeyboardInputEnabled() then q:SetKeyboardInputEnabled(false) end
	end
end)

 
 
 

local function memberName(sess, ply)
	if not IsValid(ply) then return "?" end

	local m = sess.memberByIdx and sess.memberByIdx[ply:EntIndex()]

	return m and m.name or ply:Nick()
end

 
function T.SessionPointersOn(layerID, code)
	local sess = T.Session
	if not sess or not layerID then return nil end

	local out
	local now = RealTime()

	for idx, p in pairs(sess.pointers) do
		if p.layer == layerID and p.code == code and now - p.t < POINTER_LIFE and sess.memberByIdx[idx] then
			out = out or {}
			out[#out + 1] = sess.memberByIdx[idx].name
		end
	end

	return out
end

 
function T.SessionFocusOn(layerID)
	local sess = T.Session
	if not sess then return nil end

	local out

	for idx, p in pairs(sess.pointers) do
		if p.focus == layerID and sess.memberByIdx[idx] then
			out = out or {}
			out[#out + 1] = sess.memberByIdx[idx].name
		end
	end

	return out
end

 
function T.SessionPresence()
	local sess = T.Session
	local out = {}
	if not sess then return out end

	local me = LocalPlayer():EntIndex()
	local now = RealTime()

	for _, m in ipairs(sess.members) do
		if m.idx ~= me then
			local p = sess.pointers[m.idx]
			local fresh = p and now - p.t < POINTER_LIFE

			out[#out + 1] = {
				name = m.name, role = m.role,
				focus = p and p.focus or nil,
				layer = fresh and p.layer or nil,
				code = fresh and p.code or nil,
			}
		end
	end

	return out
end

 
function T.SessionMechPointer()
	local sess = T.Session
	if not sess or not IsValid(sess.mech) then return nil end

	return sess.pointers[sess.mech:EntIndex()]
end

net.Receive("mrp_tuning.SessionPointer", function()
	local ply = net.ReadEntity()
	local focus = net.ReadString()
	local layerID = net.ReadString()
	local code = net.ReadString()

	local sess = T.Session
	if not sess or not IsValid(ply) then return end

	local layer = T.PaintLayerByID[layerID] and layerID or nil

	sess.pointers[ply:EntIndex()] = {
		focus = isStep(focus) and focus or nil,
		layer = layer,
		code = layer and code ~= "" and code or nil,
		t = RealTime(),
	}

	 
	sess.presence = nil

	 
	if IsValid(sess.studio) and sess.studio.OnSessionPointer then sess.studio:OnSessionPointer(ply) end
end)

net.Receive("mrp_tuning.SessionReact", function()
	local ply = net.ReadEntity()
	local id = net.ReadUInt(3)
	local layerID = net.ReadString()
	local code = net.ReadString()

	local sess = T.Session
	local r = T.SessionReactions[id]
	if not sess or not r then return end

	local item

	if T.PaintLayerByID[layerID] and code ~= "" then
		item = code == "1" and (T.PaintLayerByID[layerID].name .. " d'origine") or T.PaintName(layerID, code)
	end

	table.insert(sess.bubbles, 1, {
		name = ply == LocalPlayer() and "Vous" or memberName(sess, ply),
		label = r.label,
		icon = r.icon,
		item = item,
		t = RealTime(),
	})

	while #sess.bubbles > 5 do table.remove(sess.bubbles) end

	 
	 
	if id == 3 and item and code ~= "1" and sess.role == "mech" and ply ~= LocalPlayer() and ply == sess.owner
		and IsValid(sess.studio) and sess.studio.OnClientSuggest then
		sess.studio:OnClientSuggest(layerID, code, item)
	end

	if ply ~= LocalPlayer() then MRP.Play(id == 4 and "Brand" or "Info") end
end)

 
 
 












local function wrapNotify()
	if T.SessionNotifyWrap or not isfunction(MRP.Notify) then return end

	local orig = MRP.Notify

	local function wrapper(data, kind, life)
		local sess = T.Session
		local text = istable(data) and data.text or data

		 
		if sess and sess.ui and text ~= nil and text ~= "" and not (istable(data) and data.id) then
			sess.notices = sess.notices or {}

			table.insert(sess.notices, 1, { text = tostring(text), kind = istable(data) and data.kind or kind, t = RealTime() })

			while #sess.notices > 3 do table.remove(sess.notices) end
		end

		return orig(data, kind, life)
	end

	T.SessionNotifyOrig, T.SessionNotifyWrap = orig, wrapper
	MRP.Notify = wrapper
end

local function unwrapNotify()
	if not T.SessionNotifyWrap then return end

	if MRP.Notify == T.SessionNotifyWrap then MRP.Notify = T.SessionNotifyOrig end

	T.SessionNotifyOrig, T.SessionNotifyWrap = nil, nil
end

local NONE = {}

local NOTICE_COLOR = { success = "Success", danger = "Danger", error = "Danger", warning = "Warning" }
local NOTICE_ICON = { success = "check", danger = "warning", error = "warning", warning = "warning" }

 
 
 










local VIEW = {}

function VIEW:Init()
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(false)
	self:SetCursor("sizeall")
end

function VIEW:OnMousePressed(code)
	if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end

	local x, y = input.GetCursorPos()
	self.m_drag = { x = x, y = y }
	self:MouseCapture(true)

	local sess = T.Session
	if sess then sess.helpUntil = math.min(sess.helpUntil or 0, RealTime() + 3) end
end

function VIEW:OnMouseReleased()
	self.m_drag = nil
	self:MouseCapture(false)
end

function VIEW:OnCursorMoved()
	local drag = self.m_drag
	local sess = T.Session
	if not drag or not sess or not sess.cam then return end

	local x, y = input.GetCursorPos()
	local cam = sess.cam

	cam.tYaw = cam.tYaw - (x - drag.x) * 0.35
	cam.tPitch = math.Clamp(cam.tPitch + (y - drag.y) * 0.3, PITCH_MIN, PITCH_MAX)

	drag.x, drag.y = x, y
end

function VIEW:OnMouseWheeled(delta)
	local sess = T.Session
	local cam = sess and sess.cam
	if not cam then return end

	cam.tDist = math.Clamp(cam.tDist * (1 - delta * 0.1), cam.minDist or 40, cam.maxDist or 600)

	return true
end

 
local function pill(x, y, w, h)
	MRP.Draw.RoundedBox(x, y, w, h, S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Surface, 235))
	MRP.Draw.Outline(x, y, w, h, S(MRP.Radius.MD), S(MRP.Stroke.Hair), MRP.Color.Border)
end

local ROLE_NAME = { mech = "mécanicien", client = "client", spectator = "spectateur" }







local function presenceLines(sess, now)
	if sess.presence and now < (sess.presenceUntil or 0) then return sess.presence end

	local out = {}

	for _, p in ipairs(T.SessionPresence()) do
		if p.role ~= "spectator" then
			local what

			 
			local composing = p.role == "client" and sess.clientEdit == true and sess.mechFocus == T.SESSION_STICKERS

			if p.layer and p.code then
				what = (composing and "essaie : " or "montre : ") .. (p.code == "1" and "retour d'origine" or T.PaintName(p.layer, p.code))
			elseif composing then
				what = "compose ses stickers"
			elseif p.focus == T.SESSION_RECAP then
				what = "relit le récapitulatif"
			elseif p.focus == T.SESSION_STICKERS then
				what = "regarde : Stickers"
			elseif p.focus and T.PaintLayerByID[p.focus] then
				what = "regarde : " .. T.PaintLayerByID[p.focus].name
			else
				what = "dans la cabine"
			end

			out[#out + 1] = { text = ("%s (%s) %s"):format(p.name, ROLE_NAME[p.role] or p.role, what), mech = p.role == "mech" }
		end
	end

	sess.presence, sess.presenceUntil = out, now + 0.5

	return out
end

 
local function helpLines(sess)
	local key = sess.role .. "|" .. tostring(IsValid(sess.viewer))
	if sess.helpKey == key then return sess.helpLines end

	local lines = {
		{ "target", "Clic maintenu et glisser : tourner autour de la voiture" },
		{ "search", IsValid(sess.viewer) and "Molette : s'approcher ou reculer, double-clic : recadrer" or "Molette : s'approcher ou reculer" },
		{ "mic", "Vous vous entendez tous à pleine voix dans la cabine : parlez comme d'habitude" },
		{ "eye", sess.role == "spectator" and "Vous regardez : le mécanicien compose pour son client"
			or (composer(sess) and "Ce que vous survolez, le client le voit sur sa voiture ; le projet, toute la rue le voit"
			or "Le mécanicien compose : vous suivez ses étapes en direct, réagissez, puis répondez à son devis") },
	}

	sess.helpKey, sess.helpLines = key, lines

	return lines
end

 
function VIEW:PaintOver(w, h)
	local sess = T.Session
	if not sess then return end

	local pad = S(MRP.Space.LG)
	local now = RealTime()
	local y = pad

	 
	local studio = sess.studio
	local title, sub

	if IsValid(studio) and studio.BannerText then title, sub = studio:BannerText() end

	if title then
		 
		local maxW = math.min(w * 0.56, S(760))
		local tw = math.min(maxW - S(MRP.Space.MD) * 2, math.max(MRP.TextWidth(title, MRP.Font.BodyStrong), sub and MRP.TextWidth(sub, MRP.Font.Small) or 0))
		local bh = S(MRP.Space.SM) * 2 + draw.GetFontHeight(MRP.Font.BodyStrong) + (sub and draw.GetFontHeight(MRP.Font.Small) or 0)

		pill(pad, y, tw + S(MRP.Space.MD) * 2, bh)
		MRP.Draw.Text(MRP.Truncate(title, MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, pad + S(MRP.Space.MD), y + S(MRP.Space.SM), MRP.Color.Text)

		if sub then
			MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, tw), MRP.Font.Small, pad + S(MRP.Space.MD),
				y + S(MRP.Space.SM) + draw.GetFontHeight(MRP.Font.BodyStrong), MRP.Color.TextSoft)
		end

		y = y + bh + S(MRP.Space.SM)
	end

	 
	local lineH = draw.GetFontHeight(MRP.Font.Small) + S(MRP.Space.XS) * 2

	for _, p in ipairs(presenceLines(sess, now)) do
		local text = p.text
		local tw = math.min(MRP.TextWidth(text, MRP.Font.Small), w - pad * 2 - S(40))
		local dot = S(8)

		pill(pad, y, tw + S(MRP.Space.MD) * 2 + dot + S(MRP.Space.XS), lineH)
		MRP.Draw.RoundedBox(pad + S(MRP.Space.MD), y + (lineH - dot) / 2, dot, dot, dot / 2,
			p.mech and MRP.Color.Primary or MRP.Color.Info)
		MRP.Draw.Text(MRP.Truncate(text, MRP.Font.Small, tw), MRP.Font.Small, pad + S(MRP.Space.MD) + dot + S(MRP.Space.XS),
			y + lineH / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		y = y + lineH + S(MRP.Space.XXS)
	end

	 
	 
	local ny = pad

	for _, n in ipairs(sess.notices or NONE) do
		local age = now - n.t

		if age < NOTICE_LIFE then
			local a = math.Clamp((NOTICE_LIFE - age) / 0.6, 0, 1)
			local font = MRP.Font.SmallStrong
			local icon = S(16)
			local maxW = math.min(S(520), w * 0.38)
			local tw = math.min(MRP.TextWidth(n.text, font), maxW)
			local nh = draw.GetFontHeight(font) + S(MRP.Space.SM) * 2
			local nw = tw + icon + S(MRP.Space.MD) * 2 + S(MRP.Space.SM)
			local nx = w - pad - nw
			local col = MRP.Color[NOTICE_COLOR[n.kind] or "Info"] or MRP.Color.Accent

			surface.SetAlphaMultiplier(a)
			pill(nx, ny, nw, nh)
			MRP.Icon(NOTICE_ICON[n.kind] or "info", nx + S(MRP.Space.MD), ny + (nh - icon) / 2, icon, col)
			MRP.Draw.Text(MRP.Truncate(n.text, font, tw), font, nx + S(MRP.Space.MD) + icon + S(MRP.Space.SM), ny + nh / 2,
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetAlphaMultiplier(1)

			ny = ny + nh + S(MRP.Space.XS)
		end
	end

	 
	local by = h - pad
	local bh = draw.GetFontHeight(MRP.Font.BodyStrong) + S(MRP.Space.SM) * 2

	for _, b in ipairs(sess.bubbles) do
		local age = now - b.t

		if age < BUBBLE_LIFE then
			local a = math.Clamp((BUBBLE_LIFE - age) / 0.6, 0, 1)
			local text = b.name .. " : " .. b.label .. (b.item and (" - " .. b.item) or "")
			local icon = S(22)
			local tw = math.min(MRP.TextWidth(text, MRP.Font.BodyStrong), w * 0.6)
			local bw = tw + icon + S(MRP.Space.MD) * 2 + S(MRP.Space.SM)

			by = by - bh

			surface.SetAlphaMultiplier(a)
			pill(pad, by, bw, bh)
			MRP.Icon(b.icon, pad + S(MRP.Space.MD), by + (bh - icon) / 2, icon, MRP.Color.Accent)
			MRP.Draw.Text(MRP.Truncate(text, MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong,
				pad + S(MRP.Space.MD) + icon + S(MRP.Space.SM), by + bh / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetAlphaMultiplier(1)

			by = by - S(MRP.Space.XS)
		end
	end

	




	if now < (sess.helpUntil or 0) then
		local a = math.Clamp((sess.helpUntil - now) / 0.8, 0, 1)
		local lines = helpLines(sess)

		local font = MRP.Font.Small
		local lh = draw.GetFontHeight(font) + S(MRP.Space.XS)
		local icon = S(18)
		local tw = 0
		for _, l in ipairs(lines) do tw = math.max(tw, MRP.TextWidth(l[2], font)) end
		tw = math.min(tw, w - pad * 2 - icon - S(MRP.Space.MD) * 3)

		local bw = tw + icon + S(MRP.Space.MD) * 3
		local bh2 = lh * #lines + S(MRP.Space.MD) * 2
		local bx = (w - bw) / 2
		local by2 = math.max(y, math.min(h - pad, by) - bh2 - S(MRP.Space.SM))

		surface.SetAlphaMultiplier(a)
		pill(bx, by2, bw, bh2)

		for i, l in ipairs(lines) do
			local ly = by2 + S(MRP.Space.MD) + (i - 1) * lh
			MRP.Icon(l[1], bx + S(MRP.Space.MD), ly + (lh - icon) / 2, icon, MRP.Color.Accent)
			MRP.Draw.Text(MRP.Truncate(l[2], font, tw), font, bx + S(MRP.Space.MD) * 2 + icon, ly + lh / 2,
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		surface.SetAlphaMultiplier(1)
	end
end

vgui.Register("MRPTuningSessionView", VIEW, "Panel")

 
function T.SessionHelp()
	if T.Session then T.Session.helpUntil = RealTime() + HELP_LIFE end
end

 
 
 

local function closeUI(sess)
	if not sess then return end

	sess.closing = true

	if MRP.Overlay then MRP.Overlay.Leave(OVERLAY) end
	unwrapNotify()

	if IsValid(sess.studio) then sess.studio:Remove() end
	if IsValid(sess.view) then sess.view:Remove() end
	if IsValid(sess.confirm) then sess.confirm:Remove() end

	 
	local atelier = sess.atelier

	if IsValid(atelier) then
		atelier:SetVisible(true)
		if IsValid(atelier.m_backdrop) then atelier.m_backdrop:SetVisible(true) end
	end

	if IsValid(sess.ent) and isfunction(T.SetLocalPaintPreview) and sess.localWord ~= nil then
		T.SetLocalPaintPreview(sess.ent, nil)
	end

	restoreAttachments()

	if T.Session == sess then T.Session = nil end
end

 
function T.SessionClose()
	if T.Session then closeUI(T.Session) end
end

 
 
local function viewerModelOk(class)
	local model = isstring(class) and class ~= ""
		and (scripted_ents.GetMember(class, "ChassisModel") or scripted_ents.GetMember(class, "Model")) or nil

	return isstring(model) and model ~= "" and file.Exists(model, "GAME")
end








local function syncViewer(sess)
	local viewer, car = sess.viewer, sess.ent
	if not (IsValid(viewer) and IsValid(car)) then return nil end

	local groups = {}
	for i = 0, car:GetNumBodyGroups() - 1 do groups[i] = car:GetBodygroup(i) end

	viewer:SetAppearance(car:GetSkin(), groups)

	 
	 
	if viewer.SetKeptSkin and T.NW_SKIN then
		local kept = car:GetNW2Int(T.NW_SKIN, -1)
		viewer:SetKeptSkin(kept >= 0 and kept or nil)
	end

	local rim = car:GetNW2String(T.NW_RIM or "mrp_tuning.rim", "")
	local exhaust = car:GetNW2String(T.NW_EXHAUST or "mrp_tuning.exhaust", "")
	 
	 
	local scale = T.NW_WHEEL and car:GetNW2Float(T.NW_WHEEL, 0) or 0

	if scale <= 0 then
		scale = 1

		local bone = car:LookupBone("Wheel_FL")

		if bone then
			local m = car:GetManipulateBoneScale(bone)
			if m and m.z > 0.5 then scale = m.z end
		end
	end

	local col = car:GetColor()

	viewer:SetLooks(exhaust ~= "" and exhaust or nil, scale, nil, nil, { col.r, col.g, col.b }, rim ~= "" and rim or nil, sess.fitted)

	return Color(col.r, col.g, col.b)
end

 
local function buildViewer(sess, view)
	local viewer = vgui.Create("MRPTuningViewer", view)
	viewer:Dock(FILL)
	viewer:SetStudio(true)

	 
	viewer.m_touched = true

	viewer:SetVehicleClass(sess.class)

	 
	local press = viewer.OnMousePressed

	viewer.OnMousePressed = function(pnl, code)
		local s = T.Session
		if s then s.helpUntil = math.min(s.helpUntil or 0, RealTime() + 3) end

		return press(pnl, code)
	end

	return viewer
end

local function openUI(sess)
	 
	if IsValid(T.UI) and T.UI:IsVisible() then
		sess.atelier = T.UI
		T.UI:SetVisible(false)
		if IsValid(T.UI.m_backdrop) then T.UI.m_backdrop:SetVisible(false) end
	end

	if IsValid(T.StudioUI) then T.StudioUI:Remove() end

	sess.ui = true
	sess.helpUntil = RealTime() + HELP_LIFE

	local studio = T.OpenSessionStudio and T.OpenSessionStudio(sess)

	if not IsValid(studio) then
		sess.ui = nil
		return
	end

	sess.studio = studio

	local margin = S(MRP.Space.MD)
	local sx = studio:GetPos()
	local view = vgui.Create("MRPTuningSessionView")

	sess.view = view

	if viewerModelOk(sess.class) then
		 
		view:SetPos(margin, margin)
		view:SetSize(math.max(S(200), sx - margin * 2), ScrH() - margin * 2)

		sess.viewer = buildViewer(sess, view)

		local tint = syncViewer(sess)

		if studio.AttachViewer then studio:AttachViewer(sess.viewer, tint) end
	else
		 
		view:SetPos(0, 0)
		view:SetSize(math.max(S(200), sx - margin), ScrH())

		sess.cam = {}
		applyPreset(sess, sess.myFocus or "overview", true)
	end

	view:MakePopup()
	view:SetKeyboardInputEnabled(false)

	 
	studio:MoveToFront()

	







	if MRP.Overlay then MRP.Overlay.Enter(OVERLAY) end

	 
	wrapNotify()
end









local NO_WORLD = CreateClientConVar("mrp_tuning_studio_noworld", "1", true, false,
	"Cabine de peinture partagée : ne pas dessiner le monde derrière (0 : le dessiner).", 0, 1)

hook.Add("RenderScene", "mrp_tuning.Session", function()
	local sess = T.Session
	if not (sess and sess.ui and IsValid(sess.viewer)) or not NO_WORLD:GetBool() then return end

	local c = MRP.Color.Base
	render.Clear(c.r, c.g, c.b, 255, true, true)

	return true
end)

 
local function entOf(i)
	i = math.floor(tonumber(i) or 0)

	return i > 0 and Entity(i) or NULL
end

 
local function readState(data)
	if not istable(data) or not tonumber(data.id) then return nil end

	local st = {
		id = tonumber(data.id),
		ent = entOf(data.ent),
		mech = entOf(data.mech),
		owner = entOf(data.owner),
		role = (data.role == "mech" or data.role == "client") and data.role or "spectator",
		self = data.self == true,
		class = isstring(data.class) and data.class or "",
		name = tostring(data.name or "voiture"),
		vip = data.vip == true,
		level = tonumber(data.level),
		labourMax = tonumber(data.labourMax) or 0,
		clientIn = data.clientIn == true,
		invited = data.invited == true,
		quote = data.quote == true,
		mechFocus = isStep(data.mechFocus) and data.mechFocus or nil,
		clientEdit = data.clientEdit == true,
		stickerMax = math.Clamp(math.floor(tonumber(data.stickerMax) or T.StickerMax or 6), 0, 7),
		members = {},
		memberByIdx = {},
		cart = {},
		cartBy = {},
		fitted = {},
		owned = {},
	}

	for _, m in ipairs(istable(data.members) and data.members or {}) do
		local idx = istable(m) and tonumber(m.idx)

		if idx then
			local row = { idx = idx, role = tostring(m.role or "spectator"), name = tostring(m.name or "?") }
			st.members[#st.members + 1] = row
			st.memberByIdx[idx] = row
		end
	end

	for layerID, v in pairs(istable(data.cart) and data.cart or {}) do
		if T.PaintLayerByID[layerID] and istable(v) and isstring(v[1]) then
			st.cart[layerID] = v[1]
			st.cartBy[layerID] = v[2] == "mech" and "mech" or "client"
		end
	end

	for layerID, code in pairs(istable(data.fitted) and data.fitted or {}) do
		if T.PaintLayerByID[layerID] and isstring(code) then st.fitted[layerID] = code end
	end

	for key, qty in pairs(istable(data.owned) and data.owned or {}) do
		if isstring(key) and tonumber(qty) then st.owned[key] = tonumber(qty) end
	end

	return st
end

net.Receive("mrp_tuning.Session", function()
	local st = readState(MRP.Net.ReadTable(60000))
	if not st then return end

	if IsValid(T.SessionInviteUI) then T.SessionInviteUI:Close() end

	local left = T.SessionLeft
	 
	 
	 
	if not T.Session and left and left.id == st.id and RealTime() < left.untilT then
		net.Start("mrp_tuning.SessionLeave")
		net.SendToServer()

		return
	end

	local sess = T.Session

	if sess and sess.id ~= st.id then
		closeUI(sess)
		sess = nil
	end

	local fresh = sess == nil

	if fresh then
		sess = { pointers = {}, bubbles = {} }
		T.Session = sess
	end

	for k, v in pairs(st) do sess[k] = v end

	 
	for idx in pairs(sess.pointers) do
		if not sess.memberByIdx[idx] then sess.pointers[idx] = nil end
	end

	sess.presence = nil

	if fresh then
		openUI(sess)

		 
		 
		if not sess.ui then T.SessionLeaveRequest() end
	elseif IsValid(sess.studio) and sess.studio.OnSessionState then
		 
		if IsValid(sess.viewer) then
			local tint = syncViewer(sess)
			if tint then sess.studio.m_baseTint = tint end
		end

		sess.studio:OnSessionState()
	end
end)

net.Receive("mrp_tuning.SessionEnd", function()
	local why = net.ReadString()

	if IsValid(T.SessionInviteUI) then T.SessionInviteUI:Close() end

	if T.Session then closeUI(T.Session) end

	if why ~= "" then MRP.Notify(why, "info") end
end)

net.Receive("mrp_tuning.SessionInvite", function()
	local id = net.ReadUInt(32)
	local mech = net.ReadString()
	local car = net.ReadString()
	local life = net.ReadUInt(8)

	if IsValid(T.SessionInviteUI) then T.SessionInviteUI:Remove() end

	local answered = false

	local function answer(ok)
		if answered then return end
		answered = true

		net.Start("mrp_tuning.SessionInvite")
			net.WriteUInt(id, 32)
			net.WriteBool(ok)
		net.SendToServer()
	end

	T.SessionInviteUI = MRP.Confirm("Cabine de peinture",
		("%s vous invite dans sa cabine de peinture pour composer la carrosserie de votre %s. Vous tournerez autour de votre voiture, le menu à côté ; les passants verront l'essai en direct. Vous pourrez partir à tout moment.")
			:format(mech, car),
		function() answer(true) end,
		{ confirmLabel = "Rejoindre", cancelLabel = "Refuser", onCancel = function() answer(false) end })

	timer.Create("MRP_Tuning.SessionInvite", math.max(life, 5), 1, function()
		if IsValid(T.SessionInviteUI) then T.SessionInviteUI:Close() end
	end)
end)

 
hook.Add("OnPauseMenuShow", "mrp_tuning.Session", function()
	local sess = T.Session
	if not sess or not sess.ui then return end

	 
	 
	if IsValid(T.LabourUI) or IsValid(sess.confirm) or IsValid(T.QuoteUI) then return false end

	 
	 
	if MRP_Chat and isfunction(MRP_Chat.IsOpen) and MRP_Chat.IsOpen() then return end

	 
	local focus = vgui.GetKeyboardFocus()

	if IsValid(focus) and IsValid(sess.studio) and focus:HasParent(sess.studio) then
		focus:KillFocus()
		sess.studio:SetKeyboardInputEnabled(false)

		return false
	end

	if sess.role == "mech" and not sess.self then
		sess.confirm = MRP.Confirm("Fermer la cabine ?", "Le client et les spectateurs en sortiront aussi. Le panier est perdu s'il n'est pas parti en devis.",
			function() T.SessionLeaveRequest() end, { confirmLabel = "Fermer la cabine", variant = "danger" })
	else
		T.SessionLeaveRequest()
	end

	return false
end)

 
 
 






local smokeMat = Material("particle/particle_smokegrenade")
local smokeColor = Color(220, 220, 220, 255)
local PUFFS = 10

 
 
 
local RAINBOW_SPEED = 0.3
local RAINBOW_STEP = 0.137

 
local function hsv255(h, s, v)
	h = (h % 1) * 6

	local i = math.floor(h)
	local f = h - i
	local p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
	local r, g, b

	if i == 0 then r, g, b = v, t, p
	elseif i == 1 then r, g, b = q, v, p
	elseif i == 2 then r, g, b = p, v, t
	elseif i == 3 then r, g, b = p, q, v
	elseif i == 4 then r, g, b = t, p, v
	else r, g, b = v, p, q end

	return math.floor(r * 255), math.floor(g * 255), math.floor(b * 255)
end

local function rearWheels(sess)
	local now = RealTime()

	if sess.rearNext and now < sess.rearNext then return sess.rear end
	sess.rearNext = now + 1

	local car = sess.ent
	local list = {}

	for _, w in ipairs(car:GetChildren()) do
		if IsValid(w) and w:GetClass() == "glide_wheel" then
			local lp = car:WorldToLocal(w:GetPos())
			if lp.x < 0 then list[#list + 1] = { pos = lp, radius = w.GetRadius and w:GetRadius() or 14 } end
		end
	end

	 
	if #list == 0 then
		local mins, maxs = car:OBBMins(), car:OBBMaxs()
		local x = mins.x + (maxs.x - mins.x) * 0.2
		list = { { pos = Vector(x, maxs.y * 0.8, mins.z + 14), radius = 14 }, { pos = Vector(x, mins.y * 0.8, mins.z + 14), radius = 14 } }
	end

	sess.rear = list

	return list
end

hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.SessionSmoke", function(depth, sky)
	if depth or sky then return end

	local sess = T.Session
	if not sess or not sess.cam or sess.myFocus ~= "smoke" or not IsValid(sess.ent) then return end

	local car = sess.ent
	local codes = IsValid(sess.studio) and sess.studio.m_previewCodes or nil
	local spec = codes and codes.smoke and T.ParsePaint("smoke", codes.smoke)
	local rainbow = spec ~= nil and spec.rainbow == true
	local c = spec and not rainbow and T.HexRGB(spec.a)

	smokeColor.r, smokeColor.g, smokeColor.b = c and c[1] or 220, c and c[2] or 220, c and c[3] or 220

	local now = RealTime()
	local back = -car:GetForward()
	local up = vector_up

	render.SetMaterial(smokeMat)

	for wi, w in ipairs(rearWheels(sess)) do
		local base = car:LocalToWorld(Vector(w.pos.x, w.pos.y, w.pos.z - w.radius * 0.7))

		for i = 1, PUFFS do
			local phase = (now * 0.45 + i / PUFFS + wi * 0.37) % 1
			local seed = (i * 7.31 + wi * 3.17) % 1
			local side = (seed - 0.5) * 30 * phase
			local pos = base + back * (phase * 90) + up * (phase * 55 + 4) + car:GetRight() * side
			local size = 18 + phase * 70

			 
			 
			 
			if rainbow then
				local born = now * 0.45 - phase
				smokeColor.r, smokeColor.g, smokeColor.b = hsv255(born * RAINBOW_SPEED + i * RAINBOW_STEP + wi * 0.37, 0.8, 1)
			end

			smokeColor.a = math.floor(170 * (1 - phase) * math.min(phase * 6, 1))

			render.DrawSprite(pos, size, size, smokeColor)
		end
	end
end)

 
 
 

local HINT_RANGE = 220

local K_SESSION = "tuning.session.hint"
local sessionSeen = 0

local function stSessionHint(St, mine, host, text, y, th)
	local now = RealTime()
	if now - sessionSeen > 0.3 then St.Mark(K_SESSION) end
	sessionSeen = now

	local font = MRP.Font.HudStrong
	local cy = y + th / 2
	local pushed = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(St.Since(K_SESSION), 0.3))

	if mine then
		St.Text(text, font, ScrW() / 2, cy, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		 
		local lead = ("Essai de carrosserie en cours chez %s"):format(host)
		local lw = MRP.TextWidth(lead, font)
		local useKey = MRP.Upper(MRP.Keys.Bind("+use"))
		local kw = MRP.TextWidth(useKey, font) + MRP.SH(12)
		local gap = MRP.SH(10)
		local act = "regarder"
		local aw = MRP.TextWidth(act, font)
		local x = (ScrW() - (lw + gap + kw + MRP.SH(6) + aw)) / 2

		St.Text(lead, font, x, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + lw + gap
		x = x + St.Key(useKey, x, cy, true, MRP.Brand.Coral) + MRP.SH(6)
		St.Text(act, font, x, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	St.Pop(pushed)
end

hook.Add("HUDPaint", "mrp_tuning.SessionHint", function()
	if T.Session then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	local tr = ply:GetEyeTrace()
	local ent = tr.Entity

	for _ = 1, 3 do
		if not IsValid(ent) or ent.IsGlideVehicle then break end
		ent = ent:GetParent()
	end

	if not IsValid(ent) or not ent.IsGlideVehicle then return end

	local host = ent:GetNW2String(NW_SESSION, "")
	if host == "" or tr.HitPos:DistToSqr(tr.StartPos) > HINT_RANGE * HINT_RANGE then return end

	local mine = ent:GetNW2Entity(NW_SESSION_OWNER, NULL) == ply
	local text = mine and ("Votre voiture est dans la cabine de peinture de %s : demandez-lui de vous réinviter"):format(host)
		or ("Essai de carrosserie en cours chez %s (%s : regarder)"):format(host, MRP.Keys.Bind("+use"))

	local font = MRP.Font.HudStrong
	local tw = MRP.TextWidth(text, font)
	local pad = S(MRP.Space.MD)
	local th = draw.GetFontHeight(font) + S(MRP.Space.SM) * 2
	local x = (ScrW() - tw) / 2 - pad
	local y = ScrH() * 0.64

	local St = MRP.Sticker

	if St and St.Key then
		 
		 
		if MRP.Draw.Screen then
			MRP.Draw.Screen(stSessionHint, St, mine, host, text, y, th)
		else
			stSessionHint(St, mine, host, text, y, th)
		end
		return
	end

	pill(x, y, tw + pad * 2, th)
	MRP.Draw.Text(text, font, ScrW() / 2, y + th / 2, MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

 
 
 
if T.Session and not IsValid(T.Session.studio) then
	T.SessionLeaveRequest()

	restoreAttachments()
	T.Session = nil
end

 
 
if not T.Session then
	if MRP.Overlay then MRP.Overlay.Leave(OVERLAY) end
	unwrapNotify()
end

