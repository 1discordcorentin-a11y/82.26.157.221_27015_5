-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_demo_weapon.lua


















local DIST = 70       
local DROP = 12       
local STEP = 2.6      

local demo = nil

 
 
 

 
 
 
 
 
 
 
 
local function buildSets(class)
	local sets = { {} }
	local current = {}

	for _, slot in ipairs(MRP.Weapon.Slots(class)) do
		for _, id in ipairs(slot.atts) do
			local try = table.Copy(current)
			table.insert(try, id)

			if MRP.Weapon.Validate(class, try) then
				current = try
				table.insert(sets, table.Copy(current))
				break
			end
		end
	end

	return sets
end

 
 
 

local function close()
	if not demo then return end

	hook.Remove("PostDrawOpaqueRenderables", "MRP.WeaponDemo")
	hook.Remove("HUDPaint", "MRP.WeaponDemo")
	timer.Remove("MRP.WeaponDemo")

	if demo.display then demo.display:Remove() end

	demo = nil

	MRP.Cam.Release()
end

 
local function frame(offset, dist, height)
	local dir = Angle(0, demo.yaw + offset, 0):Forward()
	local pos = demo.origin - dir * dist + Vector(0, 0, height)

	return pos, (demo.origin - pos):Angle()
end

local function open(class)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local display = MRP.Weapon.Display(class)

	if not display then
		MRP.Notify("Aucune arme sous ce nom : " .. class, "danger")
		return
	end

	local eyes = ply:EyeAngles()

	demo = {
		class = class,
		display = display,
		yaw = eyes.y,
		origin = ply:EyePos() + Angle(0, eyes.y, 0):Forward() * DIST - Vector(0, 0, DROP),
		sets = buildSets(class),
		index = 1,
	}

	display:SetAttachments(demo.sets[1])

	local pos, ang = frame(0, 30, 5)
	MRP.Cam.Take({ pos = pos, ang = ang, fov = 50, duration = MRP.Duration.Slow })

	 
	 
	hook.Add("PostDrawOpaqueRenderables", "MRP.WeaponDemo", function()
		if not demo then return end

		 
		 
		 
		 
		demo.display:SetTransform(demo.origin, Angle(0, RealTime() * 24 % 360, 0), 1)
		demo.display:Draw()
	end)

	 
	 
	timer.Create("MRP.WeaponDemo", STEP, 0, function()
		if not demo then return end

		demo.index = demo.index % #demo.sets + 1
		demo.display:SetAttachments(demo.sets[demo.index])

		local side = (demo.index % 2 == 0) and 55 or -55
		local p, a = frame(side, 33, demo.index % 3 == 0 and 13 or 3)

		MRP.Cam.MoveTo({ pos = p, ang = a, duration = 0.9 })
	end)

	hook.Add("HUDPaint", "MRP.WeaponDemo", function()
		if not demo then return end

		local set = demo.sets[demo.index] or {}
		local x, y = MRP.SH(40), MRP.SH(120)
		local w = MRP.SH(360)
		local h = MRP.SH(60) + MRP.SH(24) * math.max(#set, 1)

		 
		local r = MRP.SH(MRP.Radius.LG)

		MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
		MRP.Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

		draw.SimpleText(demo.display:GetName(), MRP.Font.HudTitle,
			x + MRP.SH(18), y + MRP.SH(16), MRP.Color.OverlayText)

		draw.SimpleText(("configuration %d / %d"):format(demo.index, #demo.sets),
			MRP.Font.HudText, x + MRP.SH(18), y + MRP.SH(40), MRP.Color.OverlayMuted)

		local line = y + MRP.SH(62)

		if #set == 0 then
			draw.SimpleText("arme nue", MRP.Font.HudText,
				x + MRP.SH(18), line, MRP.Color.OverlaySoft)
		end

		for _, id in ipairs(set) do
			local info = MRP.Weapon.AttInfo(id)

			draw.SimpleText(info and info.name or id, MRP.Font.HudText,
				x + MRP.SH(18), line, MRP.Color.OverlaySoft)

			line = line + MRP.SH(24)
		end

		draw.SimpleText("mrp_weapon_demo pour refermer", MRP.Font.HudText,
			x + MRP.SH(18), y + h + MRP.SH(8), MRP.Color.OverlayMuted)
	end)
end

 
 
 

concommand.Add("mrp_weapon_demo", function(_, _, args)
	if demo then return close() end

	local class = args[1]

	 
	 
	if not class or class == "" then
		for _, w in ipairs(weapons.GetList()) do
			local c = w.ClassName or ""

			if isstring(w.Base) and string.find(w.Base, "tfa") and w.WorldModel
				and w.WorldModel ~= "" and not string.find(c, "_base") then
				class = c
				break
			end
		end
	end

	if not class then
		MRP.Notify("Aucune arme TFA installee", "warning")
		return
	end

	open(class)
end)

