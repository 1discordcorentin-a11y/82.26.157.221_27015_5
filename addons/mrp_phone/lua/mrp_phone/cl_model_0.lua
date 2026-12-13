-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/cl_model.lua


















local P = MRP_Phone
local Draw = MRP.Draw
local T = MRP.Phone
local M = P.Model

 
 
 

local function frameOf(id)
	for _, f in ipairs(T.Frames) do
		if f.id == id then return f end
	end
	return T.Frames[1]
end

 
function P.CaseColor(frameId, accentId)
	local f = frameOf(frameId)
	local c = f.col

	if f.id == "accent" or not c then c = P.AccentOf(accentId).col end

	return Vector(c.r / 255, c.g / 255, c.b / 255)
end

local DEFAULT_CASE = Vector(0.88, 0.89, 0.91)

matproxy.Add({
	name = "IPhoneCaseColor",
	init = function(self, _, values)
		self.ResultTo = values.resultvar
	end,
	bind = function(self, mat, ent)
		if not self.ResultTo then return end
		mat:SetVector(self.ResultTo, (IsValid(ent) and ent.MRPCaseColor) or DEFAULT_CASE)
	end,
})

 
 
 
 
 
 

function P.HasModel()
	if P.hasModel == nil then
		P.hasModel = file.Exists(M.path, "GAME") and util.IsValidModel(M.path)
	end
	return P.hasModel
end

 
 
 

local rts = {}

 
 
 
 
function P.ScreenRT(name, w, h)
	local key = name .. w .. "x" .. h
	local e = rts[key]
	if e then return e.rt, e.mat end

	local rt = GetRenderTargetEx("mrp_phone_" .. key, w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)   

	local mat = CreateMaterial("mrp_phone_" .. key, "UnlitGeneric", {
		["$basetexture"] = rt:GetName(),
		["$model"] = 1,
	})

	rts[key] = { rt = rt, mat = mat }
	return rt, mat
end

local DAYS = { "Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi" }
local MONTHS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août",
	"septembre", "octobre", "novembre", "décembre" }

function P.ClockText()
	return (MRP.Time and MRP.Time.Clock and MRP.Time.Clock()) or os.date("%H:%M")
end

 
 
 
 
 
function P.DrawLockScreen(w, h, o)
	o = o or {}
	local alpha = o.alpha or 1
	local oy = o.oy or 0

	if o.wall then
		P.DrawWall(0, 0, w, h, o.wall, o.url, o.time)
		Draw.Box(0, 0, w, h, T.Scrim)
	end

	surface.SetAlphaMultiplier(alpha)

	local now = os.date("*t")
	local date = ("%s %d %s"):format(DAYS[now.wday], now.day, MONTHS[now.month])
	local period = MRP.Time and MRP.Time.Period and MRP.Time.Period()
	if period then date = date .. ", " .. string.lower(period) end

	local cy = P.S(T.StatusBar) + P.S(26) + oy
	Draw.TextShadow(date, P.F("sub"), w / 2, cy, T.OnWallSoft, TEXT_ALIGN_CENTER)
	Draw.TextShadow(P.ClockText(), MRP.Font.Display, w / 2, cy + draw.GetFontHeight(P.F("sub")), T.OnWall, TEXT_ALIGN_CENTER)

	if o.notifs then
		local y = cy + P.S(100)
		local pad = P.S(10)
		local nh = P.NotifHeight(w)
		local shown = 0

		for _, it in ipairs(P.Notifs) do
			if shown >= 3 then break end
			if not it.read then
				P.DrawNotif(it, pad, y, w - pad * 2, nh, true, alpha)
				y = y + nh + MRP.S(MRP.Space.XS)
				shown = shown + 1
			end
		end
	end

	if o.hint then
		Draw.TextShadow(o.hint, P.F("caption"), w / 2, h - P.S(T.HomeBar) - P.S(30) + oy, T.OnWallSoft, TEXT_ALIGN_CENTER)
	end

	surface.SetAlphaMultiplier(1)
end

 
 
 
 
function P.RenderLock(rt, lw, lh, o)
	local tw, th = rt:Width(), rt:Height()

	render.PushRenderTarget(rt)
	render.Clear(0, 0, 0, 255, true, true)
	cam.Start2D()
		local m = Matrix()
		m:Scale(Vector(tw / lw, th / lh, 1))
		cam.PushModelMatrix(m, true)
			P.DrawLockScreen(lw, lh, o)
		cam.PopModelMatrix()
	cam.End2D()
	render.PopRenderTarget()
end

 
 
 

function P.HandModel()
	if IsValid(P.handModel) then return P.handModel end
	if not P.HasModel() then return nil end

	local mdl = ClientsideModel(M.path, RENDERGROUP_OPAQUE)
	if not IsValid(mdl) then return nil end

	mdl:SetNoDraw(true)
	P.handModel = mdl

	return mdl
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local wmVar = CreateClientConVar("mrp_phone_wm_v6", "5.5 -2 1 54 1 0", true, false,
	"Téléphone dans la main : avant droite haut (unités, repère du regard), inclinaison lacet roulis (degrés).")

 
local calib = {}
cvars.AddChangeCallback("mrp_phone_wm_v6", function() calib = {} end, "mrp_phone")

local function wmOffset()
	local v = string.Explode(" ", wmVar:GetString())
	return Vector(tonumber(v[1]) or 0, tonumber(v[2]) or 0, tonumber(v[3]) or 0),
		Angle(tonumber(v[4]) or 0, tonumber(v[5]) or 0, tonumber(v[6]) or 0)
end

 
 
local wallScreens = {}
local WALL_W, WALL_H = 256, 512
local LOGICAL_W, LOGICAL_H = 282, 612

local function wallMaterial(wallId)
	local e = wallScreens[wallId]

	if not e then
		local rt, mat = P.ScreenRT("wall_" .. wallId, WALL_W, WALL_H)
		e = { rt = rt, mat = mat, next = 0 }
		wallScreens[wallId] = e
	end

	local wall = P.WallOf(wallId)
	local now = RealTime()

	if now >= e.next then
		e.next = now + (wall.animated and 0.1 or 5)
		P.RenderLock(e.rt, LOGICAL_W, LOGICAL_H, { wall = wall })
	end

	return "!" .. e.mat:GetName()
end

 
 
 
 
 
 
 
 
 
local selfieVar = CreateClientConVar("mrp_phone_selfie_v1", "1 1 2.5 0 0 0", true, false,
	"Téléphone tenu bras tendu : avant gauche haut (unités, repère de la main), inclinaison lacet roulis (degrés).")

 
function P.SelfieAnchor(ply)
	local att = ply:LookupAttachment("anim_attachment_RH")
	local hd = ply:LookupBone("ValveBiped.Bip01_Head1")
	if not att or att <= 0 or not hd then return nil end

	 
	 
	if ply:IsDormant() then return nil end
	if ply ~= LocalPlayer() or not ply:ShouldDrawLocalPlayer() then ply:SetupBones() end

	local a, md = ply:GetAttachment(att), ply:GetBoneMatrix(hd)
	if not a or not md then return nil end

	local v = string.Explode(" ", selfieVar:GetString())
	local off = Vector(tonumber(v[1]) or 0, tonumber(v[2]) or 0, tonumber(v[3]) or 0)
	local rot = Angle(tonumber(v[4]) or 0, tonumber(v[5]) or 0, tonumber(v[6]) or 0)
	local pos, ang = LocalToWorld(off, rot, a.Pos, a.Ang)

	local face = md:GetTranslation() + Vector(0, 0, 3) + Angle(0, ply:EyeAngles().y, 0):Forward() * 2
	local lens = pos + ang:Up() * 2.7 - ang:Forward() * 0.6

	return pos, ang, lens, face
end

local DRAW_DIST = 900 * 900
local SCREEN_DIST = 400 * 400

 
 
function P.DrawWorldPhone(wep)
	if not P.HasModel() then return end

	local owner = wep:GetOwner()
	local pos, ang

	if IsValid(owner) then
		if owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer() then return end
		if owner == P.CamSubject then return end

		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		if not bone then return end

		local m = owner:GetBoneMatrix(bone)
		if not m then return end

		pos, ang = m:GetTranslation(), m:GetAngles()
	else
		pos, ang = wep:GetPos(), wep:GetAngles()
	end

	local d2 = EyePos():DistToSqr(pos)
	if d2 > DRAW_DIST then return end

	local mdl = wep.MRPPhoneModel
	if not IsValid(mdl) then
		mdl = ClientsideModel(M.path, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return end
		mdl:SetNoDraw(true)
		wep.MRPPhoneModel = mdl
		wep:CallOnRemove("mrp_phone.model", function() if IsValid(mdl) then mdl:Remove() end end)
	end

	local selfie = IsValid(owner) and wep.GetSelfie and wep:GetSelfie()
	if selfie then
		local sp, sa = P.SelfieAnchor(owner)
		if sp then pos, ang = sp, sa else selfie = false end
		wep.MRPCalibSince = nil
	end

	if IsValid(owner) and not selfie then
		local key = owner:GetModel() or ""
		local c = calib[key]

		if c then
			 
			pos, ang = LocalToWorld(c.pos, c.ang, pos, ang)
		else
			 
			local off, rot = wmOffset()
			local look = Angle(0, owner:EyeAngles().y, 0)

			local wpos = pos + look:Forward() * off.x + look:Right() * off.y + Vector(0, 0, off.z)
			 
			local wang = Angle(rot.p, look.y + rot.y, rot.r)

			 
			 
			 
			 
			local still = math.abs(owner:EyeAngles().p) < 8 and owner:OnGround() and not owner:Crouching()
				and owner:GetVelocity():Length2DSqr() < 4

			if not still then
				wep.MRPCalibSince = nil
			elseif not wep.MRPCalibSince then
				wep.MRPCalibSince = RealTime()
			elseif RealTime() - wep.MRPCalibSince > 0.6 then
				local lp, la = WorldToLocal(wpos, wang, pos, ang)
				calib[key] = { pos = lp, ang = la }
			end

			pos, ang = wpos, wang
		end
	end

	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	mdl.MRPCaseColor = P.CaseColor(wep:GetNW2String("mrp_case", P.Defaults.frame), wep:GetNW2String("mrp_accent", P.Defaults.accent))

	 
	if d2 < SCREEN_DIST then
		mdl:SetSubMaterial(M.screen, wallMaterial(wep:GetNW2String("mrp_wall", P.Defaults.wall)))
	else
		mdl:SetSubMaterial(M.screen, nil)
	end

	mdl:DrawModel()
end

