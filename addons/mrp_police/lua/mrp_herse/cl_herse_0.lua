-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_herse/cl_herse.lua











local H = MRP_Herse

local holdStart, holdEnt
local ring

local function aimed(ply)
	local eye = ply:EyePos()
	local tr = util.TraceLine({ start = eye, endpos = eye + ply:GetAimVector() * H.UseRange, filter = ply })
	local ent = tr.Entity

	if IsValid(ent) and ent:GetClass() == H.Class and ent:GetFoldStart() <= 0 then return ent end
end






local function paint()
	local ply = LocalPlayer()
	if not IsValid(ply) or not H.IsAgent(ply) then return end
	if MRP.CountOfClass and MRP.CountOfClass(H.Class) == 0 then
		 
		holdStart, holdEnt = nil, nil
		if ring then MRP.HoldRing.Paint(ring, false) end
		return
	end

	local SH = MRP.SH
	local St = MRP.Sticker and MRP.Sticker.Key and MRP.Sticker

	 
	local range = H.Get("marker_range", 1500)

	if range > 0 then
		local eye = EyePos()
		local r2 = range * range
		local size = SH(19)

		for _, ent in MRP.EachOfClass(H.Class) do
			if not ent.GetAgent then continue end  
			local pos = ent:GetPos()
			local d2 = eye:DistToSqr(pos)

			if d2 < r2 and d2 > 60 * 60 then
				local sp = (pos + Vector(0, 0, 12)):ToScreen()

				if sp.visible then
					local a = math.Clamp((1 - math.sqrt(d2) / range) * 3, 0, 1)
					local tone = ent:GetAgent() == ply and MRP.Color.Warning or MRP.Color.Info

					surface.SetAlphaMultiplier(a)

					if St then
						local d = SH(24)
						St.Icon("warning", sp.x, sp.y, d, tone)
						St.Text("HERSE", MRP.Font.HudMicro, sp.x, sp.y + d / 2 + SH(5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
					else
						MRP.Draw.Circle(sp.x, sp.y, size / 2, MRP.Color.OverlayBg)
						MRP.Draw.Circle(sp.x, sp.y, size / 2, MRP.Alpha(tone, 40))
						MRP.Icon("warning", sp.x - size * 0.3, sp.y - size * 0.32, size * 0.6, tone)
						MRP.Draw.TextShadow("HERSE", MRP.Font.HudMicro, sp.x, sp.y + size / 2 + SH(4.5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
					end

					surface.SetAlphaMultiplier(1)
				end
			end
		end
	end

	 
	local ent = ply:KeyDown(IN_USE) and aimed(ply) or nil

	if not ent then
		holdStart, holdEnt = nil, nil
	elseif holdEnt ~= ent or not holdStart then
		holdStart, holdEnt = CurTime(), ent
	end

	if MRP.HoldRing then
		ring = ring or MRP.HoldRing.New()
		MRP.HoldRing.Paint(ring, ent ~= nil, holdStart or 0, (holdStart or 0) + H.HoldTime, "Reprendre la herse")
	end
end

hook.Add("HUDPaint", "mrp_herse.hud", function()
	if MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(paint) else paint() end
end)

