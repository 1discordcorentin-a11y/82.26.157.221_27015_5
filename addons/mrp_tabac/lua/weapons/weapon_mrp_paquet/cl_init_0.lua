-- oink.industries
-- lua source: addons/mrp_tabac/lua/weapons/weapon_mrp_paquet/cl_init.lua











include("shared.lua")

local T = MRP_Tabac
local V = T.Vape
local P = T.Paquet
local HANDS = "models/interactive_vape/c_vape_hands_v22.mdl"

function SWEP:PreDrawViewModel() return true end
function SWEP:DrawHUD() end

function SWEP:OnRemove()
	for _, key in ipairs({ "PQModel", "PQCig", "PQHands", "IVWorldHands" }) do
		if IsValid(self[key]) then self[key]:Remove() end
	end
end

local function clientModel(owner, key, model)
	if not IsValid(owner[key]) then
		owner[key] = ClientsideModel(model, RENDERGROUP_OPAQUE)
		if IsValid(owner[key]) then owner[key]:SetNoDraw(true) end
	end
	return owner[key]
end

 
function SWEP:Habiller(m, rabat, sortante)
	m:SetSkin(self:GetSkin())

	local group = m:FindBodygroupByName("cigs")
	if group and group >= 0 then
		m:SetBodygroup(group, math.Clamp(self:GetCount() - (sortante and 1 or 0), 0, 10))
	end

	local lid = m:LookupBone("lid")
	if lid then m:ManipulateBoneAngles(lid, LerpAngle(rabat, angle_zero, P.RabatOuvert)) end
end

 
 
 
function SWEP:DessinerPaquet(paquet, s)
	local m = clientModel(self, "PQModel", P.Model)
	if not IsValid(m) then return end

	local _, rabat, monte = P.Geste(self)
	local sortante = monte > 0 and self:GetCount() > 0

	self:Habiller(m, rabat, sortante)
	m:SetPos(paquet:GetTranslation())
	m:SetAngles(paquet:GetAngles())
	m:SetModelScale(s, 0)
	m:SetupBones()
	m:DrawModel()

	if not sortante then return end

	local place = P.Places[#P.Places - self:GetCount() + 1]
	local cig = place and clientModel(self, "PQCig", T.Cig.Model)
	if not IsValid(cig) then return end

	 
	 
	local pos = paquet * (Vector(place[1], place[2], P.BasCigarette + 2.6 + monte * P.Monte) * s)
	local _, ang = LocalToWorld(vector_origin, Angle(90, 0, 0), vector_origin, paquet:GetAngles())

	cig:SetPos(pos)
	cig:SetAngles(ang)
	cig:SetModelScale(s * 1.21, 0)
	cig:SetupBones()
	cig:DrawModel()
end

 
local function priseVers(device)
	local m = Matrix(device)
	m:SetScale(Vector(1, 1, 1))

	local local_ = Matrix()
	local_:SetTranslation(P.PrisePos)
	local_:SetAngles(P.PriseAng)
	return m * local_
end

 
local function doigts(hands)
	if hands.PQDoigts then return end
	hands.PQDoigts = true

	for name, a in pairs(P.Doigts) do
		local id = hands:LookupBone(name)
		if id then hands:ManipulateBoneAngles(id, a) end
	end
end

local function sansEchelle(m)
	m = Matrix(m)
	m:SetScale(Vector(1, 1, 1))
	return m
end

 
 
 
 
 
local function priseJoueur(p, hands)
	local hb, fb = hands:LookupBone("ValveBiped.Bip01_R_Hand"), hands:LookupBone("ValveBiped.Bip01_R_Finger1")
	local db = hands:LookupBone("IV.Device")
	local ph, pf = p:LookupBone("ValveBiped.Bip01_R_Hand"), p:LookupBone("ValveBiped.Bip01_R_Finger1")
	local dh, df, dd = hb and hands:GetBoneMatrix(hb), fb and hands:GetBoneMatrix(fb), db and hands:GetBoneMatrix(db)
	local jh, jf = ph and p:GetBoneMatrix(ph), pf and p:GetBoneMatrix(pf)
	if not (dh and df and dd and jh and jf) then return end

	local donneur = dh:GetTranslation():Distance(df:GetTranslation())
	if donneur < 0.01 then return end
	local k = math.Clamp(jh:GetTranslation():Distance(jf:GetTranslation()) / donneur, 0.6, 2)

	local dansMain = sansEchelle(dh):GetInverse() * priseVers(dd)
	dansMain:SetTranslation(dansMain:GetTranslation() * k)
	return sansEchelle(jh) * dansMain, k
end

function SWEP:DrawFirstPerson()
	local p = self:GetOwner()
	local a = EyeAngles()

	self.PQBob = self.PQBob or {}
	local bob = V.StepBob(self.PQBob, p:GetVelocity():Length2D(), p:OnGround(), FrameTime())

	local hands = clientModel(self, "PQHands", HANDS)
	if not IsValid(hands) then return end

	doigts(hands)

	local pouce = self:GetButtonAmount()
	local name = pouce > 0 and "press" or "idle"
	local sequence = hands:LookupSequence(name)
	if hands:GetSequence() ~= sequence then hands:ResetSequence(sequence) end
	hands:SetCycle(pouce)
	hands:SetPlaybackRate(0)

	local hp, ha = LocalToWorld(Vector(bob.x, bob.y, bob.z), Angle(bob.pitch, bob.yaw, bob.roll), EyePos(), a)
	hands:SetPos(hp)
	hands:SetAngles(ha)
	hands:InvalidateBoneCache()
	hands:SetupBones()
	hands:DrawModel()

	local bone = hands:LookupBone("IV.Device")
	local device = bone and hands:GetBoneMatrix(bone)
	if device then self:DessinerPaquet(priseVers(device), P.Echelle) end
end

function SWEP:DrawWorldModel()
	local p = self:GetOwner()

	if not IsValid(p) then
		 
		self:Habiller(self, 0, false)
		self:DrawModel()
		return
	end

	if p == LocalPlayer() and not p:ShouldDrawLocalPlayer() then return end

	 
	local hands = not T.EnMainABord(p, self) and V.PrepareThirdPerson(p, self)

	if IsValid(hands) then
		 
		 
		doigts(hands)

		local paquet, k = priseJoueur(p, hands)

		if paquet then
			self:DessinerPaquet(paquet, P.Echelle * k)
			return
		end
	end

	local bone = p:LookupBone("ValveBiped.Bip01_R_Hand")
	local hand = bone and p:GetBoneMatrix(bone)

	if hand then
		local m = Matrix(hand)
		m:SetScale(Vector(1, 1, 1))
		local local_ = Matrix()
		local_:SetTranslation(Vector(3.2, -1.2, -1.6))
		local_:SetAngles(Angle(0, 0, 90))
		self:DessinerPaquet(m * local_, P.Echelle * P.MainJoueur)
	end
end

 
 
 
 
hook.Remove("HUDPaint", "mrp_tabac.PaquetVue")
hook.Add("PostDrawEffects", "mrp_tabac.PaquetVue", function()
	if render.GetRenderTarget() then return end  
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() or GetViewEntity() ~= p or p:ShouldDrawLocalPlayer() then return end

	local w = p:GetActiveWeapon()
	if not P.Est(w) then return end

	cam.Start3D(EyePos(), EyeAngles(), V.HandFOV, 0, 0, ScrW(), ScrH(), 0.5, 128)
	render.ClearDepth()
	w:DrawFirstPerson()
	cam.End3D()
end)

