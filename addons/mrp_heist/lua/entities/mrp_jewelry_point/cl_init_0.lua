-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_jewelry_point/cl_init.lua
include("shared.lua")










local J = MRP_Jewelry

local ICONS = { backdoor = "lock", alarm = "shield", panic = "bell" }

local function plateText(ent)
	local kind = ent:GetKind()
	local me = LocalPlayer()

	if kind == "panic" then
		if not J.IsJeweler(me) then return nil end
		return "Tenir {touche:+use} pour prévenir la police", "danger"
	end

	if not J.IsRobberJob(me) then return nil end

	if kind == "backdoor" then
		return "{touche:+use} avec un crochet, boutique fermée", "default"
	end

	if kind == "alarm" then
		local p = ent:GetProgress()

		if p >= 1 then return "Désarmée", "success" end
		if p > 0 then return ("Piratage : %d %%"):format(math.floor(p * 100)), "warning" end

		return "{touche:+use} avec un boîtier de piratage", "default"
	end

	return nil
end

function ENT:Initialize()
	self.mrpAttached = false
end

function ENT:Think()
	local want = plateText(self) ~= nil

	if want and not self.mrpAttached then
		self.mrpAttached = true

		MRP.World.Attach(self, {
			icon = ICONS[self:GetKind()] or "info",
			offset = 8,
			maxDist = 220,
			update = function(plate, ent)
				local def = J.Kinds[ent:GetKind()]

				plate.title = def and def.label or "Bijouterie"
				plate.subtitle, plate.tone = plateText(ent)

				if ent:GetKind() == "alarm" and ent:GetProgress() > 0 and ent:GetProgress() < 1 then
					plate.progress = ent:GetProgress()
				else
					plate.progress = nil
				end
			end,
		})
	elseif not want and self.mrpAttached then
		self.mrpAttached = false
		MRP.World.Detach(self)
	end

	self:SetNextClientThink(CurTime() + 0.25)

	return true
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

function ENT:Draw()
	self:DrawModel()
end

 
 
 
local glint

local function drawBeacon(ent)
	local st = MRP.Sync and MRP.Sync.Get(J.SYNC)
	if not (st and st.siren) then return end

	local id = ent:LookupAttachment("beacon")
	local att = id and id > 0 and ent:GetAttachment(id)
	if not att then return end

	 
	local k = (math.sin(CurTime() * math.pi * 4) + 1) / 2
	local led = J.Look.led
	local size = 6 + 14 * k

	glint = glint or Material(J.GlintMaterial)

	render.SetMaterial(glint)
	render.DrawSprite(att.Pos, size, size, Color(led.r, led.g, led.b, 120 + 135 * k))

	local dl = DynamicLight(ent:EntIndex())

	if dl then
		dl.pos = att.Pos + ent:GetForward() * 4
		dl.r, dl.g, dl.b = led.r, led.g, led.b
		dl.brightness = 1 + 2 * k
		dl.decay = 1000
		dl.size = 180
		dl.dietime = CurTime() + 0.1
	end
end

function ENT:DrawTranslucent()
	local kind = self:GetKind()

	if kind == "alarm" then return drawBeacon(self) end
	if kind ~= "camera" then return end

	local H = MRP_Heist

	if H and H.Camera and H.Camera.DrawLed then H.Camera.DrawLed(self) end
end

