-- oink.industries
-- lua source: addons/vip_appartements/lua/weapons/aptinst_drink/cl_init.lua
include("shared.lua")






local models = {}

 
 
 
local function liquidRest(path)
	local f = file.Open(path, "rb", "GAME")
	if not f then return end
	f:Seek(156)
	local count, offset = f:ReadLong(), f:ReadLong()
	local rest
	if count >= 2 then
		f:Seek(offset + 216 + 4)
		if f:ReadLong() == 0 then
			f:Seek(offset + 216 + 32)
			local pos = Vector(f:ReadFloat(), f:ReadFloat(), f:ReadFloat())
			local x, y, z, w = f:ReadFloat(), f:ReadFloat(), f:ReadFloat(), f:ReadFloat()
			rest = Matrix({
				{ 1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y), pos.x },
				{ 2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x), pos.y },
				{ 2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y), pos.z },
				{ 0, 0, 0, 1 },
			})
		end
	end
	f:Close()
	return rest
end

 
 
 
 
 
 
local function shrinkInBones(m, path)
	local rest = m:GetBoneCount() >= 2 and liquidRest(path)
	m:AddCallback("BuildBonePositions", function(ent)
		local base = ent:GetBoneMatrix(0)
		if not base then return end
		local s = ent.AptScale or 1
		base:Scale(Vector(s, s, s))
		ent:SetBoneMatrix(0, base)
		if rest then ent:SetBoneMatrix(1, base * rest) end
	end)
end

 
 
 
 
 
local cvFist = CreateClientConVar("aptinst_verre_poing", "", false, false)
local cvHold = CreateClientConVar("aptinst_verre_prise", "", false, false)

local function numbers(cv)
	local t = {}
	for n in cv:GetString():gmatch("[-%d%.]+") do t[#t + 1] = tonumber(n) end
	return t
end

 
 
local function holdOf(def)
	local hold = def.hold or {}
	local scale, grip = hold.scale or 1, hold.grip or 0
	local o = numbers(cvHold)
	return o[1] or scale, o[2] or grip
end

local function glassModel(self)
	local def = self:DrinkDef()
	local path = def and def.model
	if not path then return end
	local m = models[path]
	if not IsValid(m) then
		m = ClientsideModel(path, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return end
		m:SetNoDraw(true)
		shrinkInBones(m, path)
		models[path] = m
	end
	local scale, grip = holdOf(def)
	m.AptScale = scale
	return m, scale * grip
end

 
local function bump(self)
	local now = CurTime()
	local s = (now - self:GetSipAt()) / self.SipTime
	if s >= 0 and s <= 1 then return math.sin(s * math.pi), "sip" end
	local c = (now - self:GetCheersAt()) / self.CheersTime
	if c >= 0 and c <= 1 then return math.sin(c * math.pi), "cheers" end
	return 0
end

 
 
 
function SWEP:Bump() return bump(self) end

local HIDE = { "ValveBiped.Grenade_body", "ValveBiped.Pin" }

 
 
 
 
 
 
 
local FIST = { 1.62, -0.87, -1.0 }
local TILT = Vector(-0.11, -0.24, 0.96):GetNormalized()

local function fist(def)
	local f = def and def.hold and def.hold.fist or FIST
	local o = numbers(cvFist)
	return o[1] or f[1], o[2] or f[2], o[3] or f[3]
end

concommand.Add("aptinst_verre_valeurs", function(ply)
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	local def = IsValid(wep) and wep:GetClass() == "aptinst_drink" and wep:DrinkDef()
	if not def then print("Prendre un verre en main d'abord.") return end
	local scale, grip = holdOf(def)
	print(("%s : hold = { scale = %g, grip = %g, fist = { %g, %g, %g } }"):format(def.id, scale, grip, fist(def)))
end)

local function showGrenade(vm, scale)
	if not IsValid(vm) then return end
	for _, name in ipairs(HIDE) do
		local id = vm:LookupBone(name)
		if id then vm:ManipulateBoneScale(id, scale) end
	end
end

function SWEP:PreDrawViewModel(vm)
	 
	 
	showGrenade(vm, Vector(0, 0, 0))
end

function SWEP:Holster()
	showGrenade(self:GetOwner():GetViewModel(), Vector(1, 1, 1))
	return true
end

function SWEP:OnRemove()
	local owner = self:GetOwner()
	if IsValid(owner) and owner.GetViewModel then showGrenade(owner:GetViewModel(), Vector(1, 1, 1)) end
end

 
function SWEP:GetViewModelPosition(pos, ang)
	local b, kind = bump(self)
	if b <= 0 then return pos, ang end
	if kind == "sip" then
		pos = pos + ang:Up() * (5.5 * b) + ang:Right() * (-4.5 * b) + ang:Forward() * (-1.5 * b)
		ang:RotateAroundAxis(ang:Forward(), -18 * b)
	else
		pos = pos + ang:Forward() * (5 * b) + ang:Up() * (2.5 * b) + ang:Right() * (-2 * b)
	end
	return pos, ang
end

function SWEP:PostDrawViewModel(vm)
	local m, grip = glassModel(self)
	local bone = vm:LookupBone("ValveBiped.Grenade_body")
	local mat = bone and vm:GetBoneMatrix(bone)
	if not m or not mat then return end
	 
	 
	 
	 
	local va = vm:GetAngles()
	local up, right, fwd = fist(self:DrinkDef())
	local hand = mat:GetTranslation() + va:Up() * up + va:Right() * right + va:Forward() * fwd
	 
	local axis = va:Forward() * TILT.x + va:Right() * TILT.y + va:Up() * TILT.z
	local ang = va:Forward():AngleEx(axis)
	local b, kind = bump(self)
	 
	if kind == "sip" then ang:RotateAroundAxis(EyeAngles():Right(), 55 * b) end
	m:SetPos(hand - ang:Up() * grip)
	m:SetAngles(ang)
	m:SetupBones()
	m:DrawModel()
end








local HAND_FWD = 1.1

local function drawWorld(self)
	local owner = self:GetOwner()
	local m, grip = glassModel(self)
	if not m then return end
	if not IsValid(owner) then
		m:SetPos(self:GetPos())
		m:SetAngles(self:GetAngles())
		m:DrawModel()
		return
	end
	local b, kind = bump(self)
	local att = owner:LookupAttachment("anim_attachment_RH")
	local at = att and att > 0 and owner:GetAttachment(att)

	local B = MRP_Boissons
	if at and B and B.PoseDrink then
		local ang = Angle(at.Ang.p, at.Ang.y, at.Ang.r)
		if kind == "sip" then
			ang:RotateAroundAxis(ang:Right(), (B.SipPose and B.SipPose.tilt or 45) * b)
		end
		m:SetPos(at.Pos + ang:Forward() * HAND_FWD - ang:Up() * grip)
		m:SetAngles(ang)
		m:SetupBones()
		m:DrawModel()
		return
	end

	 
	 
	local pos
	if at then
		pos = at.Pos
	else
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local mat = bone and owner:GetBoneMatrix(bone)
		if not mat then return end
		local ha = mat:GetAngles()
		pos = mat:GetTranslation() + ha:Forward() * 3.5 + ha:Right() * 1.5
	end
	 
	if kind == "sip" then
		local hb = owner:LookupBone("ValveBiped.Bip01_Head1")
		local hm = hb and owner:GetBoneMatrix(hb)
		if hm then
			local mouth = hm:GetTranslation() + owner:GetForward() * 5 + Vector(0, 0, -3)
			pos = LerpVector(b * 0.85, pos, mouth)
		end
	end
	local ang = Angle(0, owner:EyeAngles().y, 0)
	if kind == "sip" then ang:RotateAroundAxis(owner:GetRight(), 55 * b) end
	m:SetPos(pos - ang:Up() * grip)
	m:SetAngles(ang)
	m:SetupBones()
	m:DrawModel()
end

 
 
 
SWEP.RenderGroup = RENDERGROUP_TRANSLUCENT
function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() drawWorld(self) end

function SWEP:DrawHUD()
	local sips = self:GetSips()
	local def = self:DrinkDef()
	if not def then return end
	 
	local x, y = ScrW() / 2, ScrH() - MRP.SH(111)
	local text = ("%s : %d gorgée%s"):format(def.name, sips, sips > 1 and "s" or "")
	local hint = "Clic gauche : boire   Clic droit : trinquer"
	MRP.Draw.TextShadow(text, MRP.Font.HudTitle, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	MRP.Draw.TextShadow(hint, MRP.Font.HudText, x, y + MRP.LineHeight("HudTitle"), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
end

