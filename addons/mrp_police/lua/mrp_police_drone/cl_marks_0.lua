-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police_drone/cl_marks.lua












MRP_Drone = MRP_Drone or {}

local MAX_MARKS = 12
local FADE = 3

local marks = {}

net.Receive("mrp_police_drone.Mark", function()
	local kind = net.ReadUInt(2)
	local pos = net.ReadVector()
	local text = MRP.Net.ReadString(40)
	local author = net.ReadEntity()
	local duration = math.Clamp(net.ReadFloat(), 1, 120)

	table.insert(marks, 1, {
		kind = kind,
		pos = pos,
		text = text,
		born = CurTime(),
		die = CurTime() + duration,
	})

	if #marks > MAX_MARKS then marks[#marks] = nil end

	local ply = LocalPlayer()

	if author ~= ply then
		MRP.Notify({
			title = "Drone",
			text = IsValid(author) and ("%s : %s"):format(author:Nick(), string.lower(text)) or text,
			kind = kind == MRP_Drone.KIND_PERSON and "warning" or "info",
			icon = "shield",
			life = 5,
		})
	else
		surface.PlaySound("npc/scanner/scanner_blip1.wav")
	end
end)

local function paintMarks()
	if #marks == 0 then return end

	 
	 
	if MRP.Overlay and MRP.Overlay.Active() and not MRP.Overlay.Has("mrp_police_drone") then return end

	local now = CurTime()
	local eye = EyePos()
	 
	local SH = MRP.SH
	local size = SH(19)

	for i = #marks, 1, -1 do
		local m = marks[i]

		if now >= m.die then
			table.remove(marks, i)
		else
			local sp = (m.pos + Vector(0, 0, m.kind == MRP_Drone.KIND_PERSON and 40 or 4)):ToScreen()

			if sp.visible then
				local a = math.min(1, (m.die - now) / FADE, (now - m.born) / 0.25)
				 
				 
				local tone = m.kind == MRP_Drone.KIND_PERSON and MRP.Color.Danger or MRP.Color.Info
				local x, y = sp.x - size / 2, sp.y - size / 2

				local St = MRP.Sticker and MRP.Sticker.Key and MRP.Sticker

				if St then
					 
					 
					local d = SH(26)
					local dist = eye:Distance(m.pos) * MRP_Drone.UnitToMeter

					surface.SetAlphaMultiplier(a)

					local pushed = St.Push(sp.x, sp.y, 1 + 0.35 * St.Bounce(now - m.born, 0.35))
					St.Icon(m.kind == MRP_Drone.KIND_PERSON and "user" or "pin", sp.x, sp.y, d, tone)
					St.Pop(pushed)

					St.Text(MRP.Upper(m.text), MRP.Font.HudMicro, sp.x, sp.y + d / 2 + SH(5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
					St.Text(("%d m"):format(math.floor(dist + 0.5)), MRP.Font.HudText, sp.x, sp.y + d / 2 + SH(18), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)

					surface.SetAlphaMultiplier(1)
					continue
				end

				surface.SetAlphaMultiplier(a)

				MRP.Draw.Circle(sp.x, sp.y, size / 2, MRP.Color.OverlayBg)
				MRP.Draw.Circle(sp.x, sp.y, size / 2, MRP.Alpha(tone, 40))
				MRP.Icon(m.kind == MRP_Drone.KIND_PERSON and "user" or "pin", sp.x - size * 0.3, sp.y - size * 0.3, size * 0.6, tone)

				local dist = eye:Distance(m.pos) * MRP_Drone.UnitToMeter

				MRP.Draw.TextShadow(MRP.Upper(m.text), MRP.Font.HudMicro, sp.x, y + size + SH(4.5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
				MRP.Draw.TextShadow(("%d m"):format(math.floor(dist + 0.5)), MRP.Font.HudText, sp.x, y + size + SH(18), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)

				surface.SetAlphaMultiplier(1)
			end
		end
	end
end

hook.Add("HUDPaint", "mrp_police_drone.marks", function()
	if MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(paintMarks) else paintMarks() end
end)

