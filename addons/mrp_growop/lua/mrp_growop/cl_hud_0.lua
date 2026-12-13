-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_hud.lua

















MRP_GROWOP = MRP_GROWOP or {}
local U = MRP_GROWOP.UI
local H = {}
MRP_GROWOP.HUD = H

local function cache() return MRP.Overlay and MRP.Overlay.Active() end

 
 
 
local function carte(id, opts)
	local St = MRP.Sticker
	if St and St.Card then
		local w = MRP.SH(300)
		local x = math.floor((ScrW() - w) / 2)
		local y = math.floor(opts.y or (ScrH() * 0.80))
		if not opts.icon then opts.icon = "info" end
		if opts.frac and not opts.fracCol then opts.fracCol = opts.tone or MRP.Color.Primary end
		return St.Card(id, x, y, w, opts)
	end
	return U.CarteHUD(opts)
end

 
 
 

function H.Bong(Bong)
	if cache() then return end

	local defonce = LocalPlayer().zgo2_screeneffect_duration
	local id = Bong:GetWeedID()

	if id ~= -1 then
		local herbe = zgo2.Plant.GetData(id)
		local bong = zgo2.Bong.GetData(Bong:GetBongID())
		if herbe and bong then
			carte("mrp_growop.bong", {
				icon = "sparkle", tone = MRP.Color.Primary,
				title = herbe.name or "Bong",
				sub = U.Grammes(Bong:GetWeedAmount()) .. " sur " .. U.Grammes(bong.capacity or 0),
				frac = (Bong:GetWeedAmount() or 0) / math.max(1, bong.capacity or 1),
			})
		end
	end

	if defonce and defonce > 0 then
		local max = zgo2.config.HighEffect.MaxDuration or 60
		carte("mrp_growop.effet", {
			icon = "clock", tone = MRP.Color.Info,
			title = "Effet en cours",
			sub = "Encore " .. U.Duree(defonce),
			frac = defonce / math.max(1, max),
			y = ScrH() * 0.80 - MRP.SH(80),
		})
	end
end

function H.Joint(Joint)
	local id = Joint:GetWeedID()

	if Joint.LastWeed ~= id then
		Joint.LastWeed = id
		if id ~= -1 then Joint.WeedLevel = Joint:GetWeedAmount() end
	end
	Joint.LastWeedAmount = Joint:GetWeedAmount()

	if Joint.LastWeed == -1 then return end

	 
	Joint.WeedLevel = math.Clamp((Joint.WeedLevel or 0) - 2 * FrameTime(), Joint.LastWeedAmount, zgo2.config.DoobyTable.WeedPerJoint)

	if cache() then return end
	carte("mrp_growop.joint", {
		icon = "sparkle", tone = MRP.Color.Primary,
		title = zgo2.Plant.GetName(id) or "Joint",
		sub = U.Grammes(Joint.WeedLevel) .. " restants",
		frac = Joint.WeedLevel / math.max(1, zgo2.config.DoobyTable.WeedPerJoint),
	})
end

 
 
 

local decalage = Vector(0, 0, 24)

 
 
 
local function vu(pos, Dryline, cle)
	local W = MRP.World
	if not (W and W.Visible) then return true end
	return W.Visible(pos, Dryline, cle)
end

local function stickerSechage()
	local St = MRP.Sticker
	for Dryline in pairs(zgo2.Dryline.List or {}) do
		if IsValid(Dryline) and Dryline.WeedBranches then
			for spot, data in pairs(Dryline.WeedBranches) do
				if IsValid(data.ent) then
					local pos = data.ent:GetPos() + decalage
					if zclib.util.InDistance(pos, LocalPlayer():GetPos(), 200) then
						local duree = zgo2.Dryline.GetTime(Dryline, spot)
						local f = math.Clamp((CurTime() - data.time) / math.max(1, duree), 0, 1)
						local p = f < 1 and pos:ToScreen()
						if p and p.visible and vu(pos, Dryline, data.ent) then
							local w, h = MRP.SH(80), MRP.SH(10)
							St.Bar(p.x - w / 2, p.y - h / 2, w, h, f, MRP.Color.Success)
						end
					end
				end
			end
		end
	end
end

function H.Sechage()
	if not MRP or not MRP.Draw or cache() then return end
	if MRP.Sticker and MRP.Draw.Screen then
		if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
		return MRP.Draw.Screen(stickerSechage)
	end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end

	for Dryline in pairs(zgo2.Dryline.List or {}) do
		if not IsValid(Dryline) or not Dryline.WeedBranches then continue end

		for spot, data in pairs(Dryline.WeedBranches) do
			if not IsValid(data.ent) then continue end
			local pos = data.ent:GetPos() + decalage
			if not zclib.util.InDistance(pos, LocalPlayer():GetPos(), 200) then continue end

			local duree = zgo2.Dryline.GetTime(Dryline, spot)
			local f = math.Clamp((CurTime() - data.time) / math.max(1, duree), 0, 1)
			if f >= 1 then continue end

			local p = pos:ToScreen()
			if not p.visible or not vu(pos, Dryline, data.ent) then continue end

			local w, h = MRP.SH(90), MRP.SH(18)
			local x, y = p.x - w / 2, p.y - h / 2
			MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayBg)
			local bh = MRP.SH(5)
			local bx, bw = x + MRP.SH(7), w - MRP.SH(14)
			MRP.Draw.RoundedBox(bx, y + (h - bh) / 2, bw, bh, bh / 2, MRP.Color.OverlayTrack)
			MRP.Draw.RoundedBox(bx, y + (h - bh) / 2, math.max(bh, bw * f), bh, bh / 2, MRP.Color.Success)
		end
	end
end

 
 
 

local trouvailles, duree = {}, 0

local function recevoirDetecteur()
	trouvailles = {}
	for _, v in ipairs(ents.FindInSphere(LocalPlayer():GetPos(), zgo2.config.Sniffer.distance)) do
		local d = IsValid(v) and zgo2.Sniffer.Items[v:GetClass()]
		if d and d.check and d.check(v) then
			trouvailles[#trouvailles + 1] = { pos = v:GetPos() + Vector(0, 0, 15), nom = v.PrintName }
		end
	end

	duree = zgo2.config.Sniffer.duration * 100

	timer.Remove("zgo2_sniffer_counter")
	timer.Create("zgo2_sniffer_counter", 0.1, 0, function()
		if duree > 0 then duree = duree - 10 else timer.Remove("zgo2_sniffer_counter") end
	end)

	if #trouvailles == 0 then MRP.Notify("Rien d'illégal à proximité.", "info", 3)
	else MRP.Notify(#trouvailles .. MRP_GROWOP.NB .. (#trouvailles > 1 and "produits illicites repérés." or "produit illicite repéré."), "warning", 4) end
end

 
local function stickerDetecteur(ply, a)
	local St = MRP.Sticker
	local mul = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(mul * a)
	for _, t in ipairs(trouvailles) do
		local d = ply:GetPos():Distance(t.pos)
		if d >= 100 and d <= zgo2.config.Sniffer.distance then
			local p = t.pos:ToScreen()
			if p.visible then
				local s = MRP.SH(30)
				St.Icon("warning", p.x, p.y, s, MRP.Color.Danger)
				St.Text(MRP.Number(math.Round(d * 0.019)) .. MRP_GROWOP.NB .. "m", MRP.Font.HudMicro, p.x, p.y + s * 0.5 + MRP.SH(4),
					MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
			end
		end
	end
	surface.SetAlphaMultiplier(mul)
end

function H.Detecteur()
	if duree <= 0 or cache() then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	if MRP.Sticker and MRP.Draw.Screen then
		return MRP.Draw.Screen(stickerDetecteur, ply, math.Clamp(duree / 300, 0, 1))
	end

	local a = math.Clamp(duree / 300, 0, 1)
	for _, t in ipairs(trouvailles) do
		local d = ply:GetPos():Distance(t.pos)
		if d < 100 or d > zgo2.config.Sniffer.distance then continue end
		local p = t.pos:ToScreen()
		if not p.visible then continue end

		local s = MRP.SH(30)
		MRP.Draw.Circle(p.x, p.y, s / 2, MRP.Alpha(MRP.Color.OverlayBg, 230 * a))
		MRP.Icon("warning", p.x - s * 0.3, p.y - s * 0.32, s * 0.6, MRP.Alpha(MRP.Color.Danger, 255 * a))
		MRP.Draw.Text(MRP.Number(math.Round(d * 0.019)) .. MRP_GROWOP.NB .. "m", MRP.Font.HudMicro, p.x, p.y + s * 0.7,
			MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_CENTER)
	end
end

 
 
 

function MRP_GROWOP.PoserHUD()
	zgo2.Bong.DrawHUD = H.Bong
	zgo2.Joint.DrawHUD = H.Joint

	 
	zclib.Hook.Add("HUDPaint", "zgo2_Dryline_draw", function() H.Sechage() end)

	net.Receive("zgo2_sniffer_check", recevoirDetecteur)
	zclib.Hook.Remove("HUDPaint", "zgo2_Sniffer")
	zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer")
	hook.Add("HUDPaint", "MRP_GROWOP.Detecteur", function() H.Detecteur() end)
	 
	 
	hook.Remove("RenderScreenspaceEffects", "MRP_GROWOP.Detecteur")

	return true
end

