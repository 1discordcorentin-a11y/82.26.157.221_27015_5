-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_ecrans.lua























local S = MRP.Screen
local E = MRP_METHLAB.E
local Col = function(r) return S.Col(r) end

local function lp() return LocalPlayer() end

 
 
 

local function nettoyage(W, H)
	E.Attente("Nettoyez la cuve (" .. E.Touche() .. ")", W, H, false, "icon_sponge")
end

local function transfert(W, H)
	E.Attente("Transfert en cours", W, H, true)
end

local PAGES = {}

 
PAGES.zmlab2_machine_furnace = {
	[0] = function(M, W, H)
		E.Besoin("icon_acid", zmlab2.config.Furnace.Capacity - M:GetAcidAmount(), "Ajoutez de l'acide", W, H)
	end,
	[1] = function(M, W, H)
		E.Bouton(-50, -20, 100, 40, zmlab2.language["Start"], M:OnStart(lp()), { primary = true })
	end,
	[2] = function(M, W, H)
		 
		 
		local froid, chaud = M:OnDecrease(lp()), M:OnIncrease(lp())

		S.Rect(-72.5, -7.5, 25, 25, MRP.Radius.MD, froid and Col("Track") or Col("Raise"))
		S.Outline(-72.5, -7.5, 25, 25, MRP.Radius.MD, froid and 2 or 1, froid and MRP.Color.Primary or Col("Border"))
		E.Image("icon_cold", -60, 5, 16, MRP.Color.Info)

		S.Rect(47.5, -7.5, 25, 25, MRP.Radius.MD, chaud and Col("Track") or Col("Raise"))
		S.Outline(47.5, -7.5, 25, 25, MRP.Radius.MD, chaud and 2 or 1, chaud and MRP.Color.Primary or Col("Border"))
		E.Image("icon_hot", 60, 5, 16, MRP.Color.Danger)

		 
		local cran = math.Clamp(M:GetHeater(), 0, 2)
		for i = 0, 2 do
			local x = -30 + i * 20
			S.Rect(x - 7, 2, 14, 6, 3, i <= cran and MRP.Color.Primary or Col("Track"))
		end

		 
		local temp = M:GetTemperatur()
		S.Text(temp .. " °C", MRP.Font.H3, 0, -24, temp > 70 and MRP.Color.Danger or Col("Text"),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local duree = zmlab2.config.Furnace.HeatingCylce_Duration
		local t = math.Clamp(CurTime() - M:GetHeatingStart(), 0, duree)
		S.Bar(-70, 26, 140, 6, t / duree, MRP.Color.Primary)
	end,
	[4] = function(M, W, H)
		E.Bouton(-60, -20, 120, 40, zmlab2.language["Move Liquid"], M:OnStart(lp()), { primary = true })
	end,
	[5] = function(M, W, H) transfert(W, H) end,
	[6] = function(M, W, H) nettoyage(W, H) end,
}

 
PAGES.zmlab2_machine_mixer = {
	[-1] = function(M, W, H)
		local survol = M:OnMethType(lp())
		local col = E.CouleurMeth(M:GetMethType())

		S.Rect(-45, -45, 90, 40, MRP.Radius.MD, survol and Col("Track") or Col("Raise"))
		S.Outline(-45, -45, 90, 40, MRP.Radius.MD, survol and 2 or 1, survol and MRP.Color.Primary or Col("Border"))
		S.Rect(-45, -45, 4, 40, 2, col)
		S.Text("Type", MRP.Font.Micro, 0, -35, Col("Muted"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.Text(S.Fit(E.NomMeth(M:GetMethType()), MRP.Font.BodyStrong, 80), MRP.Font.BodyStrong, 0, -19,
			Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		E.Bouton(-45, 5, 90, 40, zmlab2.language["Start"], M:OnStart(lp()), { primary = true })
	end,
	[0] = function(M, W, H) E.Besoin("icon_bee", M:GetNeedAmount(), "Versez la méthylamine", W, H) end,
	[1] = function(M, W, H) E.Attente("En attente d'acide chaud", W, H, false, "icon_pipe_on") end,
	[2] = function(M, W, H)
		E.Bouton(-50, -20, 100, 40, zmlab2.language["Start"], M:OnCenterButton(lp()), { primary = true })
	end,
	[3] = function(M, W, H)
		E.Avancement((CurTime() - M:GetProcessStart()) / zmlab2.Meth.GetMixTime(M:GetMethType()), "Mélange", W, H)
	end,
	[4] = function(M, W, H) E.Besoin("icon_alu", M:GetNeedAmount(), "Ajoutez l'aluminium", W, H) end,
	[5] = function(M, W, H)
		E.Bouton(-50, -20, 100, 40, zmlab2.language["Start"], M:OnCenterButton(lp()), { primary = true })
	end,
	[6] = function(M, W, H)
		E.Avancement((CurTime() - M:GetProcessStart()) / zmlab2.Meth.GetMixTime(M:GetMethType()), "Mélange", W, H)
	end,
	[7] = function(M, W, H)
		E.Bouton(-45, -40, 90, 40, "Aspiration", M:OnCenterButton(lp()), { primary = true })
		E.Attente("Raccordez le tuyau d'aspiration", W, H, false)
	end,
	[8] = function(M, W, H)
		E.Avancement((CurTime() - M:GetProcessStart()) / zmlab2.Meth.GetVentTime(M:GetMethType()), "Ventilation", W, H,
			"Qualité " .. M:GetMethQuality() .. " %")
	end,
	[9] = function(M, W, H)
		E.Bouton(-50, -20, 100, 40, zmlab2.language["Move Liquid"], M:OnCenterButton(lp()), { primary = true })
	end,
	[10] = function(M, W, H) transfert(W, H) end,
	[11] = function(M, W, H) nettoyage(W, H) end,
}

 
PAGES.zmlab2_machine_filter = {
	[0] = function(M, W, H) E.Attente("En attente du mélange", W, H, false, "icon_pipe_on") end,
	[1] = function(M, W, H)
		E.Bouton(-45, -20, 90, 40, zmlab2.language["Start"], M:OnStart(lp()), { primary = true })
	end,
	[2] = function(M, W, H)
		E.Avancement(M:GetProgress() / zmlab2.Meth.GetFilterTime(M:GetMethType()), "Filtrage", W, H,
			"Qualité " .. M:GetMethQuality() .. " %")
	end,
	[4] = function(M, W, H)
		E.Bouton(-45, -20, 90, 40, zmlab2.language["Move Liquid"], M:OnStart(lp()), { primary = true })
	end,
	[5] = function(M, W, H) transfert(W, H) end,
	[6] = function(M, W, H) nettoyage(W, H) end,
}

 
PAGES.zmlab2_machine_filler = {
	[0] = function(M, W, H) E.Attente("En attente du mélange filtré", W, H, false, "icon_pipe_on") end,
	[1] = function(M, W, H) E.Besoin("icon_tray", 1, "Posez une plaque vide", W, H) end,
	[2] = function(M, W, H)
		local d = zmlab2.config.MethTypes[M:GetMethType()]
		local total = d and d.batch_size or 1
		E.Avancement(1 - M:GetMethAmount() / total, "Remplissage", W, H, E.Grammes(M:GetMethAmount()) .. " restants")
	end,
	[3] = function(M, W, H) nettoyage(W, H) end,
}

 
PAGES.zmlab2_machine_frezzer = {
	[0] = function(M, W, H) E.Besoin("icon_lox", 1, "Branchez l'oxygène", W, H) end,
	[1] = function(M, W, H)
		E.Bouton(-37.5, -32.5, 75, 30, zmlab2.language["Start"], M:OnStart(lp()), { primary = true })
		E.Bouton(-37.5, 2.5, 75, 30, zmlab2.language["Drop"], M:OnDropTray(lp()))
	end,
	[2] = function(M, W, H)
		E.Avancement((CurTime() - M:GetFrezzeStart()) / zmlab2.config.Frezzer.Time, "Congélation", W, H)
	end,
}

 
local function ventilation(M, W, H)
	local marche = M:GetProcessState() == 1
	local survol = M:OnStart(lp())

	S.Rect(-32.5, -15, 65, 30, MRP.Radius.MD, survol and Col("Track") or Col("Raise"))
	S.Outline(-32.5, -15, 65, 30, MRP.Radius.MD, survol and 2 or 1, survol and MRP.Color.Primary or Col("Border"))
	S.Circle(-22, 0, 4, marche and MRP.Color.Success or Col("Muted"))
	S.Text(S.Fit(marche and zmlab2.language["Enabled"] or zmlab2.language["Disabled"], MRP.Font.SmallStrong, 46),
		MRP.Font.SmallStrong, 6, 0, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
PAGES.zmlab2_machine_ventilation = { [0] = ventilation, [1] = ventilation }

MRP_METHLAB.Pages = PAGES

 
 
 

local function incident(M, W, H)
	local tuyau = M.GameID == "hoseon"
	local survol = tuyau and M:OnCenterButton(lp()) or (not tuyau and M:OnErrorButton(lp()))

	S.Rect(-W / 2, -H / 2, W, H, MRP.Radius.LG, MRP.Alpha(tuyau and MRP.Color.Primary or MRP.Color.Danger, 34))

	S.Icon(tuyau and "tool" or "warning", -8, -H / 2 + 6, 16, tuyau and MRP.Color.Primary or MRP.Color.Danger)
	S.Text(tuyau and "Aspiration" or zmlab2.language["ERROR"], MRP.Font.SmallStrong, 0, -H / 2 + 30,
		Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	local k = E.Touche()
	local s = math.min(W, H) * 0.32
	S.Rect(-s / 2, -s / 2 + 6, s, s, MRP.Radius.LG, survol and MRP.Color.Primary or Col("Raise"))
	S.Outline(-s / 2, -s / 2 + 6, s, s, MRP.Radius.LG, survol and 2 or 1, survol and Col("Text") or Col("Border"))
	S.Text(k, MRP.Font.H2, 0, 6, survol and MRP.Color.TextOnBrand or Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	if not tuyau and M.GetErrorStart then
		local delai = zmlab2.config.MiniGame.RespondTime
		local reste = 1 - math.Clamp((CurTime() - M:GetErrorStart()) / delai, 0, 1)
		S.Bar(-W / 2 + 10, H / 2 - 12, W - 20, 5, reste, MRP.Color.Danger)
	end
end

 
 
 

local function Draw(Machine, data)
	local W, H = data.w / 2, data.h / 2
	local pos = Machine:LocalToWorld(data.pos)
	local ang = Machine:LocalToWorldAngles(data.ang)

	E.Debut(Machine, pos, ang, data.w * 0.05)
		E.Fond(-W / 2, -H / 2, W, H)

		if Machine.GetErrorStart and Machine:GetErrorStart() >= 0 then
			incident(Machine, W, H)
		else
			local pages = PAGES[Machine:GetClass()]
			local page = pages and pages[Machine:GetProcessState()]

			if page then
				page(Machine, W, H)
			else
				transfert(W, H)
			end
		end

		E.Viseur(pos, ang, W, H)
	E.Fin()

	data.OverwriteColor = nil
end

 
 
 
 
 
local function DrawLiquid(Machine, ax, ay, w, h, size, color, turbulence)
	local r = math.min(w / 2, MRP.Radius.LG)

	MRP.Draw.RoundedBox(ax, ay, w, h, r, MRP.Color.OverlayBg)

	local frac = math.Clamp(size or 0, 0, 1)
	if frac > 0.01 then
		 
		local houle = (turbulence or 0) * 3 * math.sin(CurTime() * 6)
		local fh = math.Clamp(h * frac + houle, 2, h)
		MRP.Draw.RoundedBox(ax + 3, ay + 3, w - 6, fh - 6, math.max(1, r - 3), color or MRP.Color.Primary)
	end

	MRP.Draw.Outline(ax, ay, w, h, r, 1, MRP.Color.OverlayBorder)
end

 
local function DrawScalar(Machine, Pos, Ang, Active)
	cam.Start3D2D(Machine:LocalToWorld(Pos), Machine:LocalToWorldAngles(Ang), 1)
		local a = Active and (0.6 + 0.4 * math.abs(math.sin(CurTime() * 4))) or 1
		local col = Active and MRP.Color.Success or MRP.Color.OverlayMuted
		MRP.Draw.Circle(0, 0, 1.6, MRP.Color.OverlayBg)
		MRP.Draw.Circle(0, 0, 1.1, MRP.Alpha(col, 255 * a))
	cam.End3D2D()
end

 
 
 

local ECRAN_FOUR = { pos = Vector(-17.5, 12.9, 54.3), ang = Angle(0, 180, 90), x = 0, y = 0, w = 340, h = 162 }

local function FurnaceDrawUI(Furnace)
	Draw(Furnace, ECRAN_FOUR)

	 
	cam.Start3D2D(Furnace:LocalToWorld(Vector(-30.5, 10.5, 16)), Furnace:LocalToWorldAngles(Angle(0, 0, -90)), 0.1)
		local turb = 0
		if Furnace:GetProcessState() == 2 then
			turb = Furnace:GetTemperatur() > 50 and 1.25 or Furnace:GetTemperatur() > 25 and 0.5 or 0
		end

		Furnace.SmoothBar = Lerp(FrameTime() * 0.5, Furnace.SmoothBar or 0,
			Furnace:GetAcidAmount() / zmlab2.config.Furnace.Capacity)
		DrawLiquid(Furnace, 130, 35, 40, 170, Furnace.SmoothBar, zmlab2.colors["acid"], turb)
	cam.End3D2D()

	 
	cam.Start3D2D(Furnace:LocalToWorld(Vector(-7.55, 10.1, 65.1)), Furnace:LocalToWorldAngles(Angle(0, 180, 90)), 0.1)
		local chauffe = Furnace:GetProcessState() == 2
		local cible = chauffe and Furnace:GetTemperatur() / 100 or 0
		Furnace.SmoothTemp = Lerp(1.5 * FrameTime(), Furnace.SmoothTemp or 0, cible)

		local t = Furnace.SmoothTemp
		local col = (chauffe and Furnace:GetTemperatur() > 70) and MRP.Color.Danger or MRP.Color.Primary

		MRP.Draw.Circle(-19, 20, 24, MRP.Color.OverlayBg)
		MRP.Draw.Arc(-19, 20, 20, 4, 135, 405, MRP.Color.OverlayTrack)
		if t > 0.01 then MRP.Draw.Arc(-19, 20, 20, 4, 135, 135 + 270 * t, col) end
	cam.End3D2D()
end

 
 
 

local function EquipmentDrawUI(Equipment)
	if not zclib.util.InDistance(Equipment:GetPos(), lp():GetPos(), 500) then return end
	if zclib.Convar.Get("zmlab2_cl_drawui") ~= 1 then return end

	local pos = Equipment:LocalToWorld(Vector(0, 13.5, 40))
	local ang = Equipment:LocalToWorldAngles(Angle(0, 180, 90))
	local L = zmlab2.language

	E.Debut(Equipment, pos, ang, 22)
		 
		if zmlab2.config.Equipment.RepairOnly == false then
			E.Bouton(-110, -100, 220, 60, L["Equipment_Build"], Equipment:OnBuild(lp()), { primary = true, icon = "plus", font = MRP.Font.H3 })
			E.Bouton(-110, -30, 220, 60, L["Equipment_Move"], Equipment:OnMove(lp()), { icon = "arrowright", font = MRP.Font.H3 })
			E.Bouton(-110, 110, 220, 60, L["Equipment_Remove"], Equipment:OnRemoveButton(lp()), { danger = true, icon = "trash", font = MRP.Font.H3 })
		end
		E.Bouton(-110, 40, 220, 60, L["Equipment_Repair"], Equipment:OnRepair(lp()), { icon = "tool", font = MRP.Font.H3 })
	E.Fin()
end

 
 
 

local function TableDraw(Table)
	if not zclib.util.InDistance(lp():GetPos(), Table:GetPos(), 1000) then return end
	if Table.IsAutobreaking ~= false or zclib.Convar.Get("zmlab2_cl_drawui") ~= 1 then return end

	local pos = Table:LocalToWorld(Vector(0, 0, 36.3))
	local ang = Table:LocalToWorldAngles(Angle(0, 180, 0))

	E.Debut(Table, pos, ang, 50)
		if IsValid(Table:GetCrate()) then
			 
			E.Bouton(-202.5, 85, 150, 40, "Retirer la caisse", Table:OnDrop_Crate(lp()))
		else
			S.Rect(-230, -70, 200, 140, MRP.Radius.LG, MRP.Alpha(Col("Bg"), 200))
			S.Outline(-230, -70, 200, 140, MRP.Radius.LG, 2, MRP.Color.Warning)
			S.Icon("box", -142, -34, 24, MRP.Color.Warning)
			S.Text(zmlab2.language["MissingCrate"], MRP.Font.H3, -130, 12, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		if IsValid(Table:GetTray()) then
			 
			E.Bouton(47.5, 85, 150, 40, "Retirer la plaque", Table:OnDrop_Tray(lp()))
		end
	E.Fin()
end

 
 
 

local function bouton_icone(x, image, survol, recharge, actif)
	local s = 45
	S.Rect(x - s / 2, -s / 2, s, s, MRP.Radius.LG, survol and Col("Track") or Col("Raise"))
	S.Outline(x - s / 2, -s / 2, s, s, MRP.Radius.LG, survol and 2 or 1, survol and MRP.Color.Primary or Col("Border"))

	if recharge < 1 then
		 
		E.Image(image, x, 0, 28, Col("Muted"))
		S.Bar(x - 16, s / 2 - 8, 32, 4, recharge, MRP.Color.Primary)
	else
		E.Image(image, x, 0, 28, actif and MRP.Color.Primary or Col("Text"))
	end
end

local function TentDrawControllPanel(Tent)
	local attach = Tent:GetAttachment(1)
	if attach == nil then return end

	E.Debut(Tent, attach.Pos, attach.Ang, 16)
		E.Fond(-80, -62.5, 160, 125)

		S.Text("Laboratoire", MRP.Font.Micro, 0, -50, Col("Muted"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		bouton_icone(-50, "icon_light", Tent:OnLightButton(lp()), 1)
		bouton_icone(0, "icon_fire_extinguisher", Tent:OnExtinquisher(lp()), zmlab2.Tent.GetNextExtinguish(Tent))
		if Tent:GetIsPublic() == false then
			bouton_icone(50, "icon_fold", Tent:OnFoldButton(lp()), 1)
		end

		S.Text("Lumière", MRP.Font.Micro, -50, 36, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.Text("Extincteur", MRP.Font.Micro, 0, 36, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if Tent:GetIsPublic() == false then
			S.Text("Plier", MRP.Font.Micro, 50, 36, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		local cx, cy = zmlab2.Interface.GetCursorPos(attach.Pos, attach.Ang)
		if cx and math.abs(cx) < 160 and math.abs(cy) < 125 then
			S.Circle(cx / 2, cy / 2, 2.6, MRP.Alpha(MRP.Color.Black, 170))
			S.Circle(cx / 2, cy / 2, 1.8, MRP.Color.White)
		end
	E.Fin()
end

 
 
 

local function TentDoorDrawIndicator(TentDoor, pos, ang, state)
	local wpos, wang = TentDoor:LocalToWorld(pos), TentDoor:LocalToWorldAngles(ang)

	E.Debut(TentDoor, wpos, wang, 20)
		local next = TentDoor:GetNextInteraction()

		S.Circle(0, 0, 70, MRP.Alpha(Col("Bg"), 220))

		if next > CurTime() then
			 
			local reste = math.Clamp((next - CurTime()) / 10, 0, 1)
			S.Arc(0, 0, 64, 8, -90, -90 + 360 * (1 - reste), MRP.Color.Warning)
			S.Icon("unlock", -40, -40, 80, MRP.Color.Warning)
		else
			local survol = TentDoor:OnLockButton(lp())
			S.Arc(0, 0, 64, survol and 8 or 3, 0, 360, survol and MRP.Color.Primary or Col("Border"))
			S.Icon(state and "lock" or "unlock", -40, -40, 80, state and Col("Text") or Col("Muted"))
		end
	E.Fin()
end

 
 
 

function MRP_METHLAB.PoserEcrans()
	local I = zmlab2.Interface
	local R = MRP_METHLAB.Remplacer

	R("Interface.Draw", I, "Draw", Draw)
	R("Interface.DrawLiquid", I, "DrawLiquid", DrawLiquid)
	R("Interface.DrawScalar", I, "DrawScalar", DrawScalar)
	R("Furnace.DrawUI", zmlab2.Furnace, "DrawUI", FurnaceDrawUI)
	R("Equipment.DrawUI", zmlab2.Equipment, "DrawUI", EquipmentDrawUI)
	R("Table.Draw", zmlab2.Table, "Draw", TableDraw)
	R("Tent.DrawControllPanel", zmlab2.Tent, "DrawControllPanel", TentDrawControllPanel)
	R("TentDoor.DrawIndicator", zmlab2.TentDoor, "DrawIndicator", TentDoorDrawIndicator)
end

