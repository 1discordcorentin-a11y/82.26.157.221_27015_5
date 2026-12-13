-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_garage.lua









































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local Draw = MRP.Draw

 
local OP_BUY, OP_PLACE, OP_STORE, OP_SELL_ENT, OP_SELL_STOCK, OP_STATE, OP_KIT = 1, 2, 3, 4, 5, 6, 7

T.Garage = T.Garage or { ready = false, owned = {}, stored = {}, consumables = {}, placed = {} }

 
 
 

 
 
local function resolvePlaced()
	local changed = false

	for _, row in ipairs(T.Garage.placed or {}) do
		if not IsValid(row.ent) and row.idx then
			local ent = Entity(row.idx)

			if IsValid(ent) then
				row.ent = ent
				changed = true
			end
		end
	end

	return changed
end

net.Receive("mrp_tuning.Garage", function()
	local data = MRP.Net.ReadTable()
	if not istable(data) then return end

	local g = T.Garage

	g.ready = data.ready == true
	g.owned = istable(data.owned) and data.owned or {}
	g.stored = istable(data.stored) and data.stored or {}
	g.consumables = istable(data.consumables) and data.consumables or {}
	g.placed = {}

	for _, row in ipairs(istable(data.placed) and data.placed or {}) do
		local idx = tonumber(row.idx)

		if idx and isstring(row.id) then
			g.placed[#g.placed + 1] = { idx = idx, id = row.id, pos = row.pos, ent = Entity(idx) }
		end
	end

	if data.zones ~= nil then g.zones = data.zones end

	hook.Run("MRP_Tuning.Garage", g)
end)

 
timer.Create("mrp_tuning.GarageResolve", 1, 0, function()
	if resolvePlaced() then hook.Run("MRP_Tuning.Garage", T.Garage) end
end)

local function send(op, write)
	net.Start("mrp_tuning.GarageAct")
		net.WriteUInt(op, 3)
		if write then write() end
	net.SendToServer()
end

 
function T.GarageRequest()
	send(OP_STATE)
end

 
function T.GarageOwnedCount(id) return tonumber(T.Garage.owned[id]) or 0 end
function T.GarageStoredCount(id) return tonumber(T.Garage.stored[id]) or 0 end
function T.GarageSupply(id) return tonumber(T.Garage.consumables[id]) or 0 end

function T.GaragePlacedCount(id)
	local n = 0

	for _, row in ipairs(T.Garage.placed or {}) do
		if row.id == id then n = n + 1 end
	end

	return n
end

 
 
hook.Add("InitPostEntity", "mrp_tuning.Garage", function()
	timer.Simple(2, function() T.GarageRequest() end)
end)

if IsValid(LocalPlayer()) then T.GarageRequest() end

 
 
 

function T.GarageBuy(id, n)
	local item = T.GarageItemByID[id]
	if not item then return end

	if item.kind == "entity" then return T.GarageStartPlacement(id, false) end

	send(OP_BUY, function()
		MRP.Net.WriteString(id, 32)
		net.WriteUInt(math.Clamp(math.floor(tonumber(n) or 1), 1, 100), 7)
	end)
end

function T.GaragePlaceStored(id)
	return T.GarageStartPlacement(id, true)
end

function T.GarageStore(ent)
	if not IsValid(ent) then return end

	send(OP_STORE, function() net.WriteEntity(ent) end)
end

function T.GarageSell(what, n)
	if isentity(what) then
		if not IsValid(what) then return end

		return send(OP_SELL_ENT, function() net.WriteEntity(what) end)
	end

	if not isstring(what) or not T.GarageItemByID[what] then return end

	send(OP_SELL_STOCK, function()
		MRP.Net.WriteString(what, 32)
		net.WriteUInt(math.Clamp(math.floor(tonumber(n) or 1), 1, 100), 7)
	end)
end

function T.GarageUseKit(car)
	if not IsValid(car) then return end

	send(OP_KIT, function() net.WriteEntity(car) end)
end

 
 
 

local placing    

local ROT_STEP, ROT_FINE = 15, 5

 
 
local function endPlacement(placed)
	if not placing then return end

	local id = placing.id

	if IsValid(placing.ghost) then placing.ghost:Remove() end

	placing = nil

	hook.Run("MRP_Tuning.PlacementEnd", id, placed and true or false)
end

 
function T.GaragePlacing()
	return placing and placing.id or nil
end

 
function T.GarageIsPlacing()
	return placing ~= nil
end

function T.GarageCancelPlacement(silent)
	if not placing then return end

	local fromStock = placing.fromStock

	endPlacement()

	if not silent then
		MRP.Notify(fromStock and "Pose annulée : l'objet reste dans votre inventaire."
			or "Pose annulée : rien n'a été débité.", "info")
	end
end

function T.GarageStartPlacement(id, fromStock)
	local item = T.GarageItemByID[id]
	local me = LocalPlayer()

	if not item or item.kind ~= "entity" or not IsValid(me) then return end

	if not T.IsMechanic(me) then return MRP.Notify("Réservé au mécanicien en service.", "warning") end
	if not T.Garage.ready then return MRP.Notify("Votre inventaire arrive, réessayez dans un instant.", "warning") end

	if fromStock then
		if T.GarageStoredCount(id) < 1 then return MRP.Notify("Plus rien de tel dans votre inventaire.", "warning") end
	else
		local max = T.GarageMax(id)

		if T.GarageOwnedCount(id) >= max then
			return MRP.Notify(T.GarageStoredCount(id) > 0
				and ("Limite atteinte (%d) : reposez celui de votre inventaire (Mes objets)."):format(max)
				or ("Limite atteinte : %d par mécanicien."):format(max), "warning")
		end

		local price = T.GaragePrice(id)

		if price > 0 and MRP.PeutPayer and not MRP.PeutPayer(me, price) then
			return MRP.Notify(("Il faut %s."):format(T.Money(price)), "warning")
		end
	end

	local ghost = ClientsideModel(T.GarageModel(id), RENDERGROUP_TRANSLUCENT)

	if not IsValid(ghost) then
		return MRP.Notify("Modèle introuvable : reconnectez-vous pour télécharger le contenu.", "danger")
	end

	 
	 
	if placing and IsValid(placing.ghost) then placing.ghost:Remove() end

	 
	 
	ghost:SetNoDraw(true)
	ghost:DrawShadow(false)

	placing = { id = id, fromStock = fromStock and true or false, rot = 0, ghost = ghost, nextCheck = 0 }

	 
	T.GarageRequest()

	hook.Run("MRP_Tuning.GaragePlacement", id, placing.fromStock)
end

 
 
local function aimPoint(me, id)
	local eye = me:GetShootPos()
	local reach = T.GarageReachFor and T.GarageReachFor(id) or T.GaragePlaceReach
	local tr = util.TraceLine({
		start = eye,
		endpos = eye + me:GetAimVector() * reach,
		mask = MASK_PLAYERSOLID_BRUSHONLY,
		filter = me,
	})

	local down = util.TraceLine({
		start = tr.HitPos + tr.HitNormal * 4 + Vector(0, 0, 8),
		endpos = tr.HitPos - Vector(0, 0, 200),
		mask = MASK_PLAYERSOLID_BRUSHONLY,
	})

	return down.Hit and down.HitPos or tr.HitPos
end

local ghostAng = Angle(0, 0, 0)

hook.Add("Think", "mrp_tuning.GaragePlace", function()
	if not placing then return end

	local me = LocalPlayer()
	local ghost = placing.ghost

	if not IsValid(me) or not me:Alive() or not IsValid(ghost) or not T.IsMechanic(me) or me:InVehicle() then
		return T.GarageCancelPlacement(true)
	end

	local item = T.GarageItemByID[placing.id]
	local pos = aimPoint(me, placing.id)
	local yaw = math.NormalizeAngle(me:EyeAngles().y + (item.yaw or 0) + placing.rot)

	 
	 
	placing.pos, placing.yaw = pos, yaw
	placing.origin = T.GarageOriginFor and T.GarageOriginFor(placing.id, pos, yaw) or pos

	 
	local now = RealTime()

	if now >= placing.nextCheck then
		placing.nextCheck = now + 0.1

		local zones = T.Garage.zones
		if zones == nil then zones = true end    

		local ok, why, ground = T.GarageCheckSpot(me, placing.id, pos, yaw, ghost:OBBMins(), ghost:OBBMaxs(), zones)

		placing.valid, placing.why, placing.ground = ok, why, ground
	end

	 
	 
	 
	ghostAng.y = yaw

	ghost:SetPos(placing.origin)
	ghost:SetAngles(ghostAng)
end)















local matGhost = Material("models/debug/debugwhite")
local GHOST_BLEND = 0.42
local edgeCol, footCol = Color(255, 255, 255, 255), Color(255, 255, 255, 50)
local footMin, footMax = Vector(), Vector()

hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.GaragePlace", function(depth, sky)
	if not placing or depth or sky or not placing.origin then return end

	local ghost = placing.ghost
	if not IsValid(ghost) then return end

	local col = placing.valid and MRP.Color.Success or MRP.Color.Danger
	local r, g, b = col.r / 255, col.g / 255, col.b / 255

	 
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(r * 0.55, g * 0.55, b * 0.55)
	render.SetModelLighting(BOX_TOP, r, g, b)
	render.SetModelLighting(BOX_FRONT, r * 0.8, g * 0.8, b * 0.8)
	render.SetModelLighting(BOX_BACK, r * 0.8, g * 0.8, b * 0.8)
	render.MaterialOverride(matGhost)
	render.SetBlend(GHOST_BLEND)

	ghost:SetupBones()
	ghost:DrawModel()

	render.SetBlend(1)
	render.MaterialOverride()
	render.SuppressEngineLighting(false)

	 
	local mins, maxs = ghost:OBBMins(), ghost:OBBMaxs()

	edgeCol.r, edgeCol.g, edgeCol.b = col.r, col.g, col.b
	footCol.r, footCol.g, footCol.b = col.r, col.g, col.b

	footMin.x, footMin.y, footMin.z = mins.x, mins.y, mins.z
	footMax.x, footMax.y, footMax.z = maxs.x, maxs.y, mins.z + 0.6

	render.DrawWireframeBox(placing.origin, ghostAng, mins, maxs, edgeCol, true)
	render.SetColorMaterial()
	render.DrawBox(placing.origin, ghostAng, footMin, footMax, footCol)
end)

local function confirm()
	if not placing or placing.waiting and RealTime() < placing.waiting then return end

	if not placing.valid then
		surface.PlaySound("buttons/button10.wav")

		return MRP.Notify(placing.why or "Impossible de poser ici.", "warning")
	end

	placing.waiting = RealTime() + 2

	local id, fromStock, pos, yaw = placing.id, placing.fromStock, placing.pos, placing.yaw

	send(OP_PLACE, function()
		MRP.Net.WriteString(id, 32)
		net.WriteBool(fromStock)
		net.WriteVector(pos)
		net.WriteFloat(yaw)
	end)
end

 
 
net.Receive("mrp_tuning.GarageReply", function()
	local ok = net.ReadBool()

	if ok then
		endPlacement(true)
	elseif placing then
		placing.waiting = nil
	end
end)








local function rotate(dir)
	local step = input.IsKeyDown(KEY_LSHIFT) and ROT_FINE or ROT_STEP

	placing.rot = (placing.rot + dir * step) % 360
end

hook.Add("PlayerBindPress", "mrp_tuning.GaragePlace", function(_ply, bind, pressed)
	if not placing or vgui.CursorVisible() then return end

	bind = string.lower(bind or "")

	local up, down = bind:find("invprev", 1, true), bind:find("invnext", 1, true)

	if up or down then
		if pressed then
			rotate(up and 1 or -1)
			placing.wheelAt = RealTime()
		end

		return true
	end

	if not pressed then return end

	if bind:find("+attack2", 1, true) then
		T.GarageCancelPlacement()

		return true
	end

	if bind:find("+attack", 1, true) then
		confirm()

		return true
	end

	if bind:find("+reload", 1, true) then
		placing.rot = (placing.rot + 90) % 360

		return true
	end
end)

hook.Add("CreateMove", "mrp_tuning.GaragePlace", function(cmd)
	if not placing then return end

	 
	cmd:RemoveKey(IN_ATTACK)
	cmd:RemoveKey(IN_ATTACK2)
	cmd:RemoveKey(IN_RELOAD)

	local wheel = cmd:GetMouseWheel()

	if wheel ~= 0 and not vgui.CursorVisible() and RealTime() - (placing.wheelAt or 0) > 0.15 then
		rotate(wheel > 0 and 1 or -1)
	end
end)

 
local function pill(text, font, y, col)
	local w, h = MRP.TextSize(text, font)
	local padX, padY = MRP.SH(12), MRP.SH(6)
	local x = math.floor((ScrW() - w) / 2) - padX

	Draw.RoundedBox(x, y, w + padX * 2, h + padY * 2, MRP.SH(MRP.Radius and MRP.Radius.MD or 8), MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(text, font, x + padX, y + padY, col)

	return h + padY * 2
end







local POSE_TOUCHES = {
	{ "Clic gauche", "poser" }, { "Molette", "tourner (Maj : finement)" },
	{ "{touche:+reload}", "quart de tour" }, { "Clic droit", "annuler" },
}
local K_ETAT = "tuning.garage.etat"
local etatVu

local function stRow(St, list, y)
	local font, keyFont = MRP.Font.HudText, MRP.Font.HudStrong
	local gap, inner = MRP.SH(14), MRP.SH(6)
	local total = 0

	for i, h in ipairs(list) do
		total = total + MRP.TextWidth(h[1], keyFont) + MRP.SH(12) + inner + MRP.TextWidth(h[2], font) + (i > 1 and gap or 0)
	end

	local x = (ScrW() - total) / 2
	local cy = y + MRP.SH(11)

	for i, h in ipairs(list) do
		if i > 1 then x = x + gap end
		x = x + St.Key(h[1], x, cy, false) + inner
		St.Text(h[2], font, x, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + MRP.TextWidth(h[2], font)
	end

	return MRP.SH(22)
end

local function stLine(St, text, font, y, col)
	local _, th = MRP.TextSize(text, font)
	St.Text(text, font, ScrW() / 2, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	return th
end

local function stEtat(St, icon, tone, text, y)
	if text ~= etatVu then St.Mark(K_ETAT) etatVu = text end

	local font = MRP.Font.HudText
	local tw, th = MRP.TextSize(text, font)
	local d = math.max(th, MRP.SH(22))
	local x = (ScrW() - (d + MRP.SH(8) + tw)) / 2
	local cy = y + d / 2
	local age = St.Since(K_ETAT)
	local pushed = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(age, 0.3))

	St.Icon(icon, x + d / 2, cy, d, tone)
	St.Text(text, font, x + d + MRP.SH(8), cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	St.Pop(pushed)
end

local function stPlace(St, item, title)
	local y = math.floor(ScrH() * 0.78)
	local gap = MRP.SH(6)

	y = y + stLine(St, title, MRP.Font.HudStrong, y, MRP.Color.OverlayText) + gap
	y = y + stRow(St, POSE_TOUCHES, y) + gap

	if item.aimAt then
		y = y + stLine(St, "Visez le sol là où sera l'entrée : la cabine s'étend devant vous", MRP.Font.HudText, y,
			MRP.Color.OverlaySoft) + gap
	end

	if placing.waiting and RealTime() < placing.waiting then
		stEtat(St, "clock", MRP.Color.OverlayBg, "Pose en cours…", y)
	elseif placing.valid then
		stEtat(St, "check", MRP.Color.Success, "Emplacement libre : clic gauche pour poser", y)
	elseif placing.why then
		stEtat(St, "warning", MRP.Color.Danger, placing.why, y)
	end
end

hook.Add("HUDPaint", "mrp_tuning.GaragePlace", function()
	if not placing then etatVu = nil return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local item = T.GarageItemByID[placing.id]
	if not item then return end

	local title = placing.fromStock and ("%s - depuis votre inventaire"):format(item.name)
		or ("%s - %s, débité à la pose"):format(item.name, T.Money(T.GaragePrice(placing.id)))

	local St = MRP.Sticker

	if St and St.Key then
		if MRP.Draw.Screen then MRP.Draw.Screen(stPlace, St, item, title) else stPlace(St, item, title) end
		return
	end

	local y = math.floor(ScrH() * 0.78)
	local gap = MRP.SH(6)

	y = y + pill(title, MRP.Font.HudStrong, y, MRP.Color.Text) + gap
	y = y + pill(("Clic gauche : poser, molette : tourner (Maj : finement), %s : quart de tour, clic droit : annuler"):format(MRP.Keys.Bind("+reload")),
		MRP.Font.HudText, y, MRP.Color.TextSoft) + gap

	 
	if item.aimAt then
		y = y + pill("Visez le sol là où sera l'entrée : la cabine s'étend devant vous", MRP.Font.HudText, y,
			MRP.Color.TextSoft) + gap
	end

	 
	 
	if placing.waiting and RealTime() < placing.waiting then
		pill("Pose en cours…", MRP.Font.HudText, y, MRP.Color.TextMuted)
	elseif placing.valid then
		pill("Emplacement libre : clic gauche pour poser", MRP.Font.HudText, y, MRP.Color.Success)
	elseif placing.why then
		pill(placing.why, MRP.Font.HudText, y, MRP.Color.Danger)
	end
end)

 
 
 

function T.GarageAdminAimed()
	net.Start("mrp_tuning.GarageAdmin")
		net.WriteUInt(1, 2)
	net.SendToServer()
end

function T.GarageAdminPlayers()
	net.Start("mrp_tuning.GarageAdmin")
		net.WriteUInt(2, 2)
	net.SendToServer()
end

 
net.Receive("mrp_tuning.GarageAdmin", function()
	local list = MRP.Net.ReadTable()
	if not istable(list) or #list == 0 then return end

	local choices = {}

	for _, row in ipairs(list) do
		local n = tonumber(row.n) or 0

		choices[#choices + 1] = {
			label = ("%s - %d objet%s posé%s"):format(tostring(row.name or "?"), n, n > 1 and "s" or "", n > 1 and "s" or ""),
			data = tonumber(row.uid) or 0,
			icon = "user",
		}
	end

	MRP.Choose("Ranger les objets de garage de…", choices, function(_, _, uid)
		net.Start("mrp_tuning.GarageAdmin")
			net.WriteUInt(3, 2)
			net.WriteUInt(math.Clamp(uid or 0, 0, 65535), 16)
		net.SendToServer()
	end, { subtitle = "Tout revient dans son inventaire, sans perte." })
end)

