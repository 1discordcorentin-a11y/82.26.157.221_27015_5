-- oink.industries
-- lua source: addons/mrp_trotloc/lua/mrp_trotloc/cl_stations.lua

















local L = MRP_TrotLoc

L.ClientStations = L.ClientStations or {}

local VIEW = 2200            
local FADE = 400             
local GROUND = 1.2           
local SCALE = 0.25           
local LINE = 4               

net.Receive("mrp_trotloc.Stations", function()
	local list = {}
	for i = 1, net.ReadUInt(8) do
		list[i] = { uid = net.ReadUInt(16), name = net.ReadString(), pos = net.ReadVector(), yaw = net.ReadFloat(),
			places = net.ReadUInt(4), actif = net.ReadBool() }
	end
	L.ClientStations = list
end)

local function accent()
	local a = MRP.AccentById and MRP.AccentById.menthe
	return a and a.col or MRP.Color.Money
end

 
 
 

local near = {}
local lastEye              

 
function L.RefreshNear(eye)
	near = {}

	local me = LocalPlayer()
	if not IsValid(me) or MRP.Settings.Get(L.ID, "enabled") == false then return end
	if me:GetNW2Int("AptInstID", 0) ~= 0 then return end

	eye = eye or lastEye or me:EyePos()
	for _, s in ipairs(L.ClientStations) do
		local d = s.actif ~= false and eye:Distance(s.pos) or math.huge
		if d < VIEW then near[#near + 1] = { s = s, d = d } end
	end
end

timer.Create("mrp_trotloc.Near", 0.5, 0, function() L.RefreshNear() end)

 
 
 

local function rect(x, y, w, h) surface.DrawRect(math.floor(x), math.floor(y), math.ceil(w), math.ceil(h)) end

local textCol = Color(255, 255, 255)
local font

 
 
local function drawFloor(s, hw, hd, col, alpha)
	local pw, ph = hw / SCALE, hd / SCALE
	local lw = LINE / SCALE

	 
	surface.SetDrawColor(col.r, col.g, col.b, 22 * alpha)
	rect(-pw, -ph, pw * 2, ph * 2)

	 
	surface.SetDrawColor(col.r, col.g, col.b, 230 * alpha)
	rect(-pw, -ph, pw * 2, lw)
	rect(-pw, ph - lw, pw * 2, lw)
	rect(-pw, -ph, lw, ph * 2)
	rect(pw - lw, -ph, lw, ph * 2)

	 
	 
	local n = L.SlotsOf(s)
	local gap = L.SlotGap / SCALE
	local len = L.TrotHalfLength * 2 / SCALE
	surface.SetDrawColor(col.r, col.g, col.b, 150 * alpha)
	for i = 0, n do
		local x = (i - n / 2) * gap
		rect(x - lw / 4, -len / 2, lw / 2, len)
	end

	 
	font = font or MRP.FontCustom(44, "bold")
	textCol.r, textCol.g, textCol.b, textCol.a = col.r, col.g, col.b, 230 * alpha
	draw.SimpleText("TROTTINETTES", font, 0, (ph - lw + len / 2) / 2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local lift = Vector(0, 0, GROUND)
local flat = Angle()

hook.Add("PostDrawTranslucentRenderables", "mrp_trotloc.Stations", function(depth, skybox)
	if depth or skybox then return end
	local eye = EyePos()
	lastEye = eye
	if #near == 0 or not MRP.Draw then return end

	local col = accent()

	for _, n in ipairs(near) do
		local s = n.s
		 
		local fa = math.Clamp((VIEW - eye:Distance(s.pos)) / FADE, 0, 1)
		if fa > 0 then
			local hw, hd = L.ZoneHalf(s)
			 
			 
			flat.y = s.yaw + 90
			cam.Start3D2D(s.pos + lift, flat, SCALE)
				drawFloor(s, hw, hd, col, fa)
			cam.End3D2D()
		end
	end
end)

