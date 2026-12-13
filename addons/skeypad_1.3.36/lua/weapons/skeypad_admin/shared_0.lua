-- oink.industries
-- lua source: addons/skeypad_1.3.36/lua/weapons/skeypad_admin/shared.lua
SWEP.Category = "sKeypad"
SWEP.Author = "Stromic"
SWEP.PrintName = "Keypad Checker"
SWEP.Slot = 4
SWEP.SlotPos = 24
SWEP.DrawAmmo = false

SWEP.DrawCrosshair = true
SWEP.Weight = 2
SWEP.AutoSwitchTo = true
SWEP.UseHands = true
SWEP.AutoSwitchFrom = true
SWEP.HoldType = "none"
SWEP.ShowWorldModel = false
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.ViewModel = ""
SWEP.WorldModel = ""

SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.Ammo ="none"

local keypad_data, halos

if SERVER then
	util.AddNetworkString("sK:AdminChecker")
else
	net.Receive("sK:AdminChecker", function()
		keypad_data = net.ReadTable()
	end)
end

function SWEP:PrimaryAttack()
	if CLIENT then return true end
	local owner = self:GetOwner()
	local ent = owner:GetEyeTrace().Entity
	if !IsValid(ent) then return end
	local class = ent:GetClass()

	local data

	if sKeypad.config.WhitelistedEnts[class] and ent.keypads then
		data = {}
		for k,v in pairs(ent.keypads) do
			data[k] = k.data
		end
	elseif class == "s_keypad" then
		data = {[ent] = ent.data}
	end

	if !data then return end
	net.Start("sK:AdminChecker")
	net.WriteTable(data)
	net.Send(owner)
end

function SWEP:SecondaryAttack()
	if SERVER then return end

	kp_Halos, door_Halos, keypad_data = nil, nil, nil

	return true
end

local font = CLIENT and slib.createFont("Roboto", 16)

local bg_col = Color(34,34,34,240)

function SWEP:DrawHUD()
	if keypad_data and istable(keypad_data) then
		kp_Halos, door_Halos = {}, {}
		for ent, v in pairs(keypad_data) do
			if !IsValid(ent) then continue end
			
			table.insert(kp_Halos, ent)
			local p = ent:LocalToWorld(ent:OBBCenter()):ToScreen()

			for i,z in pairs(v.doors) do
				local ent = isnumber(z) and Entity(z) or z

				if !IsValid(ent) then continue end
				
				table.insert(door_Halos, ent)

				cam.Start3D(EyePos(), EyeAngles())
					render.SetMaterial(sKeypad.config.BeamMat)
					render.DrawBeam(ent:GetPos(), ent:GetPos(), 2, 0.01, 20, sKeypad.config.BeamColor)

					ent:DrawModel() -- Override in cam perspective.
				cam.End3D()
			end

			local infos = {slib.getLang("skeypad", sKeypad.config.Language, "code")..v.code, slib.getLang("skeypad", sKeypad.config.Language, "timer")..v.timer, slib.getLang("skeypad", sKeypad.config.Language, "inverted")..tostring(v.toggle or false)}
			local longest = 0

			surface.SetFont(font)
			for k,v in ipairs(infos) do
				local w = surface.GetTextSize(v)
				if w > longest then
					longest = w
				end
			end

			local y = 130
			surface.SetDrawColor(bg_col)
			surface.DrawRect(p.x - 60, p.y - y, longest + 12, (#infos * 22) + 10)

			for k,v in ipairs(infos) do
				draw.SimpleTextOutlined(v, font, p.x, 5 + p.y - y + ((k - 1) * 22), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
			end
		end
	end
end

local green, red = Color(0,255,0), Color(255,0,0)
hook.Add("PreDrawHalos", "sK:DrawHalos", function()
	if kp_Halos then
		halo.Add(kp_Halos, green, 5, 5, 2)
	end

	if door_Halos then
		halo.Add(door_Halos, red, 5, 5, 2)
	end
end )
