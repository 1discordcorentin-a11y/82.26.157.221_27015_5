-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_lift.lua
















































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.LiftClass = "mrp_tuning_lift"
 
 
T.LiftModel = "models/modernlyrp/tuning/pont_4c_01.mdl"
 
 
T.LiftPrice = 15000

if SERVER then util.PrecacheModel(T.LiftModel) end






T.LiftGeom = {
	RunX = 132,           
	RunIn = 19,           
	RunOut = 53,          
	Top0 = 10,            
	FlangeZ = 5.5,        
	PostX = 112,          
	PostY = 70,
	Post = 12,            
	PostH = 152.5,        
	CrossW = 12,          
	RampL = 52,           
	Box = Vector(112, 78.6, 52),        
	BoxSize = Vector(10, 5.2, 16),
	Lamp = Vector(112, 81.9, 58.2),     
}

T.LiftConfig = {
	 
	 
	 
	High = 94,
	Low = 18,
	Paint = 10,    
	 
	Speed = 14,
	MinTime = 1.2,
	 
	SeatTime = 0.9,
	 
	 
	 
	StillSpeed = 12,
	StillTime = 1.0,
	OccupiedTime = 2.0,
	 
	 
	Eye = 64,
	LookDown = 12,
	 
	BoxReach = 95,
	 
	Headroom = 6,
}

 
T.NW_LIFT_A    = "mrpLiftA"      
T.NW_LIFT_B    = "mrpLiftB"      
T.NW_LIFT_T    = "mrpLiftT"      
T.NW_LIFT_D    = "mrpLiftD"      
T.NW_LIFT_CAR  = "mrpLiftCar"    
T.NW_LIFT_SEAT = "mrpLiftSeat"   
T.NW_LIFT_ON   = "mrpLiftOn"     

 
 
 

local function easeK(k)
	k = math.Clamp(k, 0, 1)

	return k * k * (3 - 2 * k)
end

function T.IsLift(ent)
	return IsValid(ent) and ent:GetClass() == T.LiftClass
end

 
function T.LiftDeck(lift, at)
	local b = lift:GetNW2Float(T.NW_LIFT_B, 0)
	local dur = lift:GetNW2Float(T.NW_LIFT_D, 0)

	if dur <= 0 then return b end

	local k = ((at or CurTime()) - lift:GetNW2Float(T.NW_LIFT_T, 0)) / dur
	if k >= 1 then return b end

	return Lerp(easeK(k), lift:GetNW2Float(T.NW_LIFT_A, 0), b)
end

 
function T.LiftMoving(lift)
	local dur = lift:GetNW2Float(T.NW_LIFT_D, 0)

	return dur > 0 and CurTime() < lift:GetNW2Float(T.NW_LIFT_T, 0) + dur
end

 
function T.LiftCar(lift)
	local car = IsValid(lift) and lift:GetNW2Entity(T.NW_LIFT_CAR) or NULL

	return IsValid(car) and car or nil
end

 
 
 
function T.LiftUnder(car)
	if not IsValid(car) then return nil end

	local lift = car:GetNW2Entity(T.NW_LIFT_ON)

	if T.IsLift(lift) and lift:GetNW2Entity(T.NW_LIFT_CAR) == car then return lift end

	return nil
end

 
 
function T.LiftHolds(car)
	local lift = T.LiftUnder(car)
	if not lift then return false end

	return T.LiftMoving(lift) or T.LiftDeck(lift) > 0.5
end

 
 
function T.LiftCarGround(car)
	local ground

	for _, w in pairs(car.wheels or {}) do
		if IsValid(w) then
			local r = w.GetRadius and w:GetRadius() or 15
			local z = car:WorldToLocal(w:GetPos()).z - r

			if not ground or z < ground then ground = z end
		end
	end

	return ground or car:OBBMins().z
end

local SPRAY_SLOTS = { paint = true, gradient = true, gradient_custom = true, finish = true }

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function T.LiftHeightFor(order)
	local C = T.LiftConfig

	if not istable(order) then return 0 end
	 
	 
	 
	if order.items or order.tool == "spray" then return C.Paint or 0 end

	local slot = isstring(order.slot) and order.slot or ""

	if SPRAY_SLOTS[slot] or slot:find("^paint") then return C.Paint or 0 end

	local car = order.ent
	local ground = IsValid(car) and T.LiftCarGround(car) or 0
	local under, top = false, nil

	for _, p in ipairs(order.points or {}) do
		local n = p.normal

		if p.kind == "under" or (p.kind == "impact" and n and n.z < -0.5) then under = true end

		if n and n.z > 0.5 and p.pos then
			local up = p.pos.z - ground

			if not top or up > top then top = up end
		end
	end

	if under then return C.High end

	local low = C.Low

	if top then low = math.Clamp(C.Eye - C.LookDown - T.LiftGeom.Top0 - top, 0, low) end

	return math.floor(low)
end

 
 
 







local function boxPiece(lo, hi, deck)
	local pts = {}

	for i = 0, 7 do
		pts[#pts + 1] = Vector(bit.band(i, 1) > 0 and hi.x or lo.x, bit.band(i, 2) > 0 and hi.y or lo.y,
			bit.band(i, 4) > 0 and hi.z or lo.z)
	end

	return {
		deck = deck, line = not deck, pts = pts,
		lo = lo, hi = hi,
		planes = {
			{ 1, 0, 0, hi.x }, { -1, 0, 0, -lo.x },
			{ 0, 1, 0, hi.y }, { 0, -1, 0, -lo.y },
			{ 0, 0, 1, hi.z }, { 0, 0, -1, -lo.z },
		},
	}
end

 
local function rampPiece(s)
	local G = T.LiftGeom
	local loY, hiY = math.min(s * G.RunIn, s * G.RunOut), math.max(s * G.RunIn, s * G.RunOut)
	local x0, x1 = -G.RunX - G.RampL, -G.RunX
	local len = math.sqrt(G.Top0 * G.Top0 + G.RampL * G.RampL)
	local nx, nz = -G.Top0 / len, G.RampL / len

	return {
		line = true, pts = {
			Vector(x0, loY, 0), Vector(x1, loY, 0), Vector(x0, hiY, 0), Vector(x1, hiY, 0),
			Vector(x1, loY, G.Top0), Vector(x1, hiY, G.Top0),
		},
		lo = Vector(x0, loY, 0), hi = Vector(x1, hiY, G.Top0),
		planes = {
			{ nx, 0, nz, nx * x0 },               
			{ 1, 0, 0, x1 }, { 0, 0, -1, 0 },
			{ 0, 1, 0, hiY }, { 0, -1, 0, -loY },
		},
	}
end

local pieces

function T.LiftPieces()
	if pieces then return pieces end

	local G = T.LiftGeom
	local h = G.Post / 2
	local list = {}

	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			local x, y = sx * G.PostX, sy * G.PostY

			list[#list + 1] = boxPiece(Vector(x - h, y - h, 0), Vector(x + h, y + h, G.PostH))
		end
	end

	local b, bs = G.Box, G.BoxSize / 2
	list[#list + 1] = boxPiece(Vector(b.x - bs.x, G.PostY + h, b.z - bs.z), Vector(b.x + bs.x, b.y + bs.y, b.z + bs.z))

	for _, s in ipairs({ -1, 1 }) do list[#list + 1] = rampPiece(s) end

	 
	for _, s in ipairs({ -1, 1 }) do
		local loY, hiY = math.min(s * G.RunIn, s * G.RunOut), math.max(s * G.RunIn, s * G.RunOut)

		list[#list + 1] = boxPiece(Vector(-G.RunX, loY, G.FlangeZ), Vector(G.RunX, hiY, G.Top0), true)
	end

	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * G.PostX

		list[#list + 1] = boxPiece(Vector(x - G.CrossW / 2, -G.PostY + h, 0.3),
			Vector(x + G.CrossW / 2, G.PostY - h, G.FlangeZ), true)
	end

	pieces = list

	return list
end

 
function T.LiftConvexes(h)
	local out = {}
	local up = Vector(0, 0, h or 0)

	for _, p in ipairs(T.LiftPieces()) do
		local pts = {}

		for i, v in ipairs(p.pts) do pts[i] = p.deck and (v + up) or Vector(v) end

		out[#out + 1] = pts
	end

	return out
end














local SKIN = 0.5
local DIST_EPS = 0.03125
local huge = math.huge
local abs = math.abs

local function clip(piece, sx, sy, sz, dx, dy, dz, ex, ey, ez, zoff, len)
	local tin, tout, inPlane = -huge, huge, nil
	local planes = piece.planes

	for i = 1, #planes do
		local p = planes[i]
		local nx, ny, nz = p[1], p[2], p[3]
		local dist = p[4] + nz * zoff + abs(nx) * ex + abs(ny) * ey + abs(nz) * ez
		local denom = nx * dx + ny * dy + nz * dz
		local num = dist - (nx * sx + ny * sy + nz * sz)

		if denom == 0 then
			if num < 0 then return nil end
		elseif denom < 0 then
			local t = num / denom
			if t > tin then tin, inPlane = t, p end
		else
			local t = num / denom
			if t < tout then tout = t end
		end

		if tin > tout then return nil end
	end

	if not inPlane or tout < 0 or tin > 1 then return nil end
	if tin < -SKIN / len then return nil end

	return math.max(0, tin - DIST_EPS / len), inPlane
end

 
 
 
function T.LiftTrace(lift, start, delta, box, extents)
	local len = delta:Length()
	if len < 1e-4 then return nil end

	local ls = lift:WorldToLocal(start)
	local yaw = math.rad(lift:GetAngles().y)
	local c, s = math.cos(yaw), math.sin(yaw)
	 
	local dx, dy, dz = delta.x * c + delta.y * s, -delta.x * s + delta.y * c, delta.z
	local ex, ey, ez = 0, 0, 0

	if box and extents then
		ex = abs(c) * extents.x + abs(s) * extents.y
		ey = abs(s) * extents.x + abs(c) * extents.y
		ez = extents.z

		










		ls.z = ls.z + ez
	end

	local h = T.LiftDeck(lift)
	local best, bestPlane
	local list = T.LiftPieces()

	 
	 
	local x0, x1 = math.min(ls.x, ls.x + dx) - ex, math.max(ls.x, ls.x + dx) + ex
	local y0, y1 = math.min(ls.y, ls.y + dy) - ey, math.max(ls.y, ls.y + dy) + ey
	local z0, z1 = math.min(ls.z, ls.z + dz) - ez, math.max(ls.z, ls.z + dz) + ez

	for i = 1, #list do
		local piece = list[i]

		if piece.line or box then
			local zoff = piece.deck and h or 0
			local lo, hi = piece.lo, piece.hi

			if x1 >= lo.x and x0 <= hi.x and y1 >= lo.y and y0 <= hi.y and z1 >= lo.z + zoff and z0 <= hi.z + zoff then
				local f, p = clip(piece, ls.x, ls.y, ls.z, dx, dy, dz, ex, ey, ez, zoff, len)

				if f and (not best or f < best) then best, bestPlane = f, p end
			end
		end
	end

	if not best then return nil end

	local nx, ny = bestPlane[1], bestPlane[2]

	return best, Vector(nx * c - ny * s, nx * s + ny * c, bestPlane[3])
end

local boxAim

 
function T.LiftAimsBox(lift, ply)
	local G, C = T.LiftGeom, T.LiftConfig

	if not boxAim then
		local bs = G.BoxSize / 2 + Vector(3, 3, 3)

		boxAim = boxPiece(G.Box - bs, G.Box + bs)
	end

	local piece = boxAim
	local start = ply:GetShootPos()
	local delta = ply:GetAimVector() * C.BoxReach
	local ls = lift:WorldToLocal(start)
	local ld = lift:WorldToLocal(start + delta) - ls

	return clip(piece, ls.x, ls.y, ls.z, ld.x, ld.y, ld.z, 0, 0, 0, 0, C.BoxReach) ~= nil
end

 
 
 

local ENT = {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pont élévateur"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
 
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	 
	 
	self:NetworkVar("Entity", 0, "owning_ent")
end

function ENT:Initialize()
	self:SetModel(T.LiftModel)
	self:EnableCustomCollisions(true)

	if SERVER then
		if T.LiftInitServer then T.LiftInitServer(self) end
	elseif T.LiftInitClient then
		T.LiftInitClient(self)
	end
end





function ENT:TestCollision(startpos, delta, isbox, extents, mask)
	local f, n = T.LiftTrace(self, startpos, delta, isbox, extents)
	if not f then return end

	return { HitPos = startpos + delta * f, Fraction = f, Normal = n }
end

if SERVER then
	function ENT:Use(activator)
		if T.LiftUse then T.LiftUse(self, activator) end
	end

	function ENT:Think()
		local wait = T.LiftThink and T.LiftThink(self) or 0.25

		self:NextThink(CurTime() + wait)

		return true
	end

	function ENT:OnRemove()
		if T.LiftRemoved then T.LiftRemoved(self) end
	end
else
	function ENT:Draw(flags)
		if T.LiftDraw then T.LiftDraw(self, flags) else self:DrawModel(flags) end
	end

	 
	 
	function ENT:DrawTranslucent()
		if T.LiftDrawLamp then T.LiftDrawLamp(self) end
	end

	function ENT:OnRemove(fullUpdate)
		if T.LiftRemovedClient then T.LiftRemovedClient(self, fullUpdate) end
	end
end

scripted_ents.Register(ENT, T.LiftClass)

 
 
 

















 
 
hook.Remove("loadCustomDarkRPItems", "mrp_tuning.lift")

