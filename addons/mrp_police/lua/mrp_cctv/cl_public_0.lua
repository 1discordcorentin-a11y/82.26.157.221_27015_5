-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/cl_public.lua
















local C = MRP_CCTV
local NET = C.Net

local Pub = C.Pub or {}
C.Pub = Pub

Pub.lists = Pub.lists or {}        

 
 
 

function C.PublicRequest(bat)
	Pub.askedAt = RealTime()

	net.Start(NET.PubList)
		MRP.Net.WriteString(bat, 32)
	net.SendToServer()
end

net.Receive(NET.PubList, function()
	local bat = MRP.Net.ReadString(32)
	local list = MRP.Net.ReadTable(60000)
	if not istable(list) then return end

	local now = RealTime()
	for _, s in ipairs(list) do s.recvAt = now end

	Pub.lists[bat] = list
end)

local function sendWatch(index)
	Pub.sent = index

	net.Start(NET.PubWatch)
		net.WriteUInt(index, 16)
	net.SendToServer()
end

 
 
 
 
function Pub.Want(bat, index)
	Pub.wantBat, Pub.wantIndex, Pub.wantAt = bat, index or 0, RealTime()

	if index and index ~= 0 and Pub.sent ~= index then sendWatch(index) end
end

local REFRESH = 3    

timer.Create("MRP_CCTV.PubWatch", 1, 0, function()
	local fresh = Pub.wantAt and RealTime() - Pub.wantAt < 1.5

	if fresh and (Pub.wantIndex or 0) ~= 0 then
		sendWatch(Pub.wantIndex)
	elseif (Pub.sent or 0) ~= 0 then
		sendWatch(0)
	end

	if fresh and Pub.wantBat and RealTime() - (Pub.askedAt or 0) >= REFRESH then
		C.PublicRequest(Pub.wantBat)
	end
end)

 
 
 

local function duration(sec)
	sec = math.max(0, math.ceil(sec))
	if sec >= 60 then return ("%d min"):format(math.ceil(sec / 60)) end
	return ("%d s"):format(sec)
end

 
 
 
 
function C.PublicFeed(s, pos, count)
	local state, label = s.state, s.label
	local repairIn = s.repairIn and (s.repairIn - (RealTime() - (s.recvAt or RealTime())))

	local ent = Entity(s.index or 0)
	if IsValid(ent) and ent:GetClass() == C.PublicClass and not ent:IsDormant() then
		state, label = C.PublicFeedState(ent), ent:GetLabel()
		repairIn = ent:GetBroken() and (ent:GetRepairAt() - CurTime()) or nil
	end

	return {
		pos = Vector(s.x, s.y, s.z), ang = Angle(s.p, s.yaw, 0),
		label = label, state = state, index = pos, count = count,
		sub = state == C.FEED_BROKEN and repairIn and ("Remise en service dans " .. duration(repairIn)) or nil,
	}
end

local STATE = {
	[1] = { "En direct", "Success" },
	[2] = { "Signal perdu", "Warning" },
	[3] = { "Détruite", "Danger" },
}

local function stateOf(feed)
	local st = STATE[feed.state] or STATE[1]
	return st[1], MRP.Color[st[2]]
end

 
local function find(list, index)
	for i, s in ipairs(list or {}) do
		if s.index == index then return i end
	end
end

 
 
 

local SC = MRP.Screen
local ROW, PER = 30, 7

 
Pub.ecran = Pub.ecran or {}

 
local VUES = {
	mairie = function() return MRP_Mairie and MRP_Mairie.PosteVue end,
	police = function() return MRP_Police and MRP_Police.PosteVue end,
}

local hotVue

 
local function hit(id, x, y, w, h)
	if not SC.Hover(x, y, w, h) then return false, false end

	local V = hotVue and hotVue()
	SC.HotEnt = V and V.ent
	SC.HotID = id
	SC.HotFrame = FrameNumber()

	if SC.Click then
		SC.Click = false
		MRP.Play("Click")
		return true, true
	end

	return false, true
end

 
 
local function drawPage(bat, x, y, w, h)
	local Col = SC.Col
	Pub.ecran[bat] = Pub.ecran[bat] or { sel = nil, page = 1 }
	local M = Pub.ecran[bat]
	hotVue = VUES[bat]

	 
	if C.Rendering then
		SC.Rect(x, y, w, h, 0, MRP.Color.Cinema)
		return true
	end

	local list = Pub.lists[bat]
	if not list then
		if RealTime() - (Pub.askedAt or 0) > 1 then C.PublicRequest(bat) end
		SC.Text("Recherche des caméras…", MRP.Font.Body, x, y + 20, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		Pub.Want(bat, 0)
		return true
	end

	if #list == 0 then
		Pub.Want(bat, 0)
		SC.Text("Aucune caméra : " .. string.lower((C.Batiments[bat] or {}).label or bat), MRP.Font.BodyStrong, x + w / 2, y + h / 2 - 12, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		SC.Text("Le staff les pose au plafond.", MRP.Font.Small, x + w / 2, y + h / 2 + 14, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end

	local sel = find(list, M.sel)
	if not sel then sel, M.sel = 1, list[1].index end

	 
	local lw = 170
	local pages = math.ceil(#list / PER)
	M.page = math.Clamp(M.page or 1, 1, pages)

	for k = 1, PER do
		local i = (M.page - 1) * PER + k
		local s = list[i]
		if not s then break end

		local ry = y + (k - 1) * (ROW + 4)
		local feed = C.PublicFeed(s, i, #list)
		local _, col = stateOf(feed)
		local pressed, hover = hit("cctv.cam." .. i, x, ry, lw, ROW)

		if pressed then M.sel, sel = s.index, i end

		if i == sel then
			SC.Rect(x, ry, lw, ROW, MRP.Radius.MD, Col("Track"))
		elseif hover then
			SC.Outline(x, ry, lw, ROW, MRP.Radius.MD, 1, MRP.Color.Primary)
		end

		SC.Circle(x + 12, ry + ROW / 2, 4, col)
		SC.Text(SC.Fit(feed.label or "?", MRP.Font.Small, lw - 30), MRP.Font.Small, x + 24, ry + ROW / 2,
			i == sel and Col("Text") or Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if pages > 1 then
		local py = y + h - 30
		if SC.Arrow("cctv.prev", x, py, 30, 30, "left", M.page <= 1) then M.page = M.page - 1 end
		SC.Dots(x + lw / 2, py + 15, M.page, pages)
		if SC.Arrow("cctv.next", x + lw - 30, py, 30, 30, "right", M.page >= pages) then M.page = M.page + 1 end
	end

	 
	local fx = x + lw + 12
	local fw = w - lw - 12
	local fh = math.min(h - 26, fw * C.FeedH / C.FeedW)
	fw = math.floor(fh * C.FeedW / C.FeedH)

	local feed = C.PublicFeed(list[sel], sel, #list)
	Pub.Want(bat, feed.state == C.FEED_BROKEN and 0 or list[sel].index)

	C.DrawFeedCanvas(fx, y, fw, fh, feed)

	local text, col = stateOf(feed)
	SC.Text(("Caméra %d / %d"):format(sel, #list), MRP.Font.SmallStrong, fx, y + fh + 14, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	SC.Text(text, MRP.Font.Small, fx + fw, y + fh + 14, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

hook.Add("MRP_Mairie.PosteOnglets", "MRP_CCTV.Public", function(t)
	t[#t + 1] = { "cameras", "camera" }
end)

hook.Add("MRP_Mairie.PostePage", "MRP_CCTV.Public", function(id, _, x, y, w, h)
	if id ~= "cameras" then return end
	drawPage("mairie", x, y, w, h)
	return true
end)

 
 
hook.Add("MRP_Police.PosteOnglets", "MRP_CCTV.Public", function(t, s)
	if s.poste then t[#t + 1] = { "cameras", "Caméras", "camera" } end
end)

hook.Add("MRP_Police.PostePage", "MRP_CCTV.Public", function(id, _, x, y, w, h)
	if id ~= "cameras" then return end
	drawPage("police", x, y, w, h)
	return true
end)

 
 
 

local function adminSend(action, write)
	net.Start(NET.PubAdmin)
	MRP.Net.WriteString(action, 12)
	if write then write() end
	net.SendToServer()
end

 
function C.AdminPose()
	local choices = {}
	for _, id in ipairs(C.BatimentOrder) do
		local b = C.Batiments[id]
		choices[#choices + 1] = { label = b.label, data = id, icon = b.icon }
	end

	MRP.Choose("Bâtiment de la caméra", choices, function(_, label, bat)
		MRP.Prompt("Nom de la caméra", "Affiché sur les postes (" .. label .. ")", function(name)
			adminSend("pose", function()
				MRP.Net.WriteString(bat, 32)
				MRP.Net.WriteString(name or "", C.NameMax * 4)
			end)
		end, { allowEmpty = true, placeholder = "Vide : « " .. label .. " 1 », « 2 »…" })
	end, { subtitle = "Elle sera posée là où vous visiez." })
end

function C.AdminRename()
	MRP.Prompt("Renommer la caméra visée", "Nom affiché sur les postes", function(name)
		adminSend("rename", function() MRP.Net.WriteString(name or "", C.NameMax * 4) end)
	end)
end

function C.AdminRemove()
	MRP.Confirm("Retirer la caméra visée ?", "Elle disparaît de la carte et de la base.", function()
		adminSend("remove")
	end, { confirmLabel = "Retirer", variant = "danger" })
end

local STATE = {
	live = { "En service", "Success" },
	jammed = { "Brouillée", "Warning" },
	broken = { "Détruite", "Danger" },
}

local listFrame

local function openList(rows)
	if IsValid(listFrame) then listFrame:Remove() end

	listFrame = vgui.Create("MRPFrame")
	listFrame:SetTitle("Caméras des bâtiments")
	listFrame:SetSubtitle(game.GetMap())
	listFrame:SetResponsiveSize(0.3, 0.5, 460, 360, 640, 720)
	listFrame:Open()

	local scroll = vgui.Create("MRPScrollPanel", listFrame.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	if #rows == 0 then
		local empty = vgui.Create("MRPEmptyState", scroll)
		empty:Dock(TOP)
		empty:SetTall(MRP.S(220))
		empty:SetIcon("camera")
		empty:SetTitle("Aucune caméra de bâtiment")
		empty:SetDescription("Posez-en depuis mrp_config, onglet Vidéosurveillance.")
		return
	end

	for _, r in ipairs(rows) do
		local b = C.Batiments[r.bat]
		local st = STATE[r.state] or STATE.live

		local item = scroll:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(r.label .. "  ·  " .. (b and b.label or r.bat))
		item:SetIcon(b and b.icon or "camera")
		item:SetMeta(st[1])
		item:SetMetaColor(MRP.Color[st[2]])
	end
end

net.Receive(NET.PubAdmin, function()
	local rows = MRP.Net.ReadTable(32000)
	if istable(rows) then openList(rows) end
end)

function C.AdminList()
	adminSend("list")
end

