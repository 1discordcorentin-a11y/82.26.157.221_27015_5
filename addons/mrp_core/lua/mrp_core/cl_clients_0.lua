-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_clients.lua








local Cl = MRP.Clients
local NW = Cl.NW
local ENT = Cl.ENT

function ENT:Draw() self:DrawModel() end

scripted_ents.Register(ENT, Cl.Class)

local function S(n) return MRP.S(n) end

local MOOD = {
	content = { icon = "smiley", col = "Success" },
	impatient = { icon = "clock", col = "Warning" },
	fache = { icon = "error", col = "Danger" },
}

local MAX_DIST = 900 ^ 2

local function patienceColor(k)
	local ok, warn, bad = MRP.Color.Success, MRP.Color.Warning, MRP.Color.Danger
	if k > 0.5 then return ok end
	if k > 0.25 then return warn end
	return bad
end

local HEAD_UP = Vector(0, 0, 84)

 
local TIP = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function paintClients()
	local eye = EyePos()

	 
	 
	for _, ent in MRP.EachOfClass(Cl.Class) do
		if IsValid(ent) and not ent:GetNoDraw() and ent:GetPos():DistToSqr(eye) < MAX_DIST then
			local icon = ent:GetNW2String(NW.Icon, "")
			local text = ent:GetNW2String(NW.Text, "")
			local mood = ent:GetNW2String(NW.Mood, "")
			local patEnd = ent:GetNW2Float(NW.PatEnd, 0)
			local patLen = ent:GetNW2Float(NW.PatLen, 0)

			if icon ~= "" or text ~= "" or patEnd > 0 or MOOD[mood] then
				local head = ent:GetPos()
				head:Add(HEAD_UP)
				local sc = head:ToScreen()
				if sc.visible then
					local d = math.sqrt(ent:GetPos():DistToSqr(eye))
					local a = math.Clamp((900 - d) / 200, 0, 1)
					local _, _, _, ea = ent:GetColor4Part()
					surface.SetAlphaMultiplier(a * ea / 255)

					local font = MRP.Font.HudStrong
					local isz = S(22)
					local tw = text ~= "" and MRP.TextWidth(text, font) or 0
					local pad = S(10)
					local w = pad * 2 + (icon ~= "" and isz or 0) + (icon ~= "" and tw > 0 and S(8) or 0) + tw
					local h = S(36)
					w = math.max(w, h)
					local x, y = math.floor(sc.x - w / 2), math.floor(sc.y - h)

					if icon ~= "" or text ~= "" then
						MRP.Draw.RoundedBox(x, y, w, h, S(10), MRP.Color.OverlayBg)
						 
						draw.NoTexture()
						surface.SetDrawColor(MRP.Color.OverlayBg)
						TIP[1].x, TIP[1].y = sc.x - S(7), y + h
						TIP[2].x, TIP[2].y = sc.x + S(7), y + h
						TIP[3].x, TIP[3].y = sc.x, y + h + S(8)
						surface.DrawPoly(TIP)
						local cx = x + pad
						if icon ~= "" then
							MRP.Icon(icon, cx, y + (h - isz) / 2, isz, MRP.Color.OverlayText)
							cx = cx + isz + S(8)
						end
						if tw > 0 then
							draw.SimpleText(text, font, cx, y + h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						end
					end

					 
					local m = MOOD[mood]
					if m then
						local ms = S(24)
						local mx = (icon ~= "" or text ~= "") and (x - ms - S(6)) or (sc.x - ms / 2)
						MRP.Draw.RoundedBox(mx, y + (h - ms) / 2, ms, ms, ms / 2, MRP.Color.OverlayBg)
						MRP.Icon(m.icon, mx + S(4), y + (h - ms) / 2 + S(4), ms - S(8), MRP.Color[m.col] or MRP.Color.OverlayText)
					end

					 
					if patEnd > 0 and patLen > 0 then
						local k = math.Clamp((patEnd - CurTime()) / patLen, 0, 1)
						local bw, bh = math.max(w, S(80)), S(6)
						local bx, by = math.floor(sc.x - bw / 2), y + h + S(12)
						MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, MRP.Color.OverlayTrack)
						if k > 0 then MRP.Draw.RoundedBox(bx, by, math.max(bh, bw * k), bh, bh / 2, patienceColor(k)) end
					end

					surface.SetAlphaMultiplier(1)
				end
			end
		end
	end
end

 
hook.Add("HUDPaint", "MRP.Clients", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end
	MRP.Draw.Screen(paintClients)
end)

