-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_ecrans.lua





















MRP_GROWOP = MRP_GROWOP or {}
local U = MRP_GROWOP.UI
local E = {}
MRP_GROWOP.Ecrans = E

local function proche(ent)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return false end
	return zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI)
end

local function S() return MRP.Screen end

 
 
 

function E.Lampe(Lamp)
	if zgo2.Lamp.EmittingLight(Lamp) then zgo2.Lamp.PixVisLight(Lamp) end
	if not proche(Lamp) then return end

	local ply = LocalPlayer()

	local v, a = zgo2.Lamp.GetUI_Switch(Lamp)
	U.Ecran(Lamp, Lamp:LocalToWorld(v), Lamp:LocalToWorldAngles(a), 0.05, function()
		U.Pastille(0, 0, 100, "sun", Lamp:GetLightSwitch(), Lamp:OnLightSwitch(ply))
	end)

	if zgo2.Lamp.CanChangeColor(Lamp) then
		local vc, ac = zgo2.Lamp.GetUI_Color(Lamp)
		U.Ecran(Lamp, Lamp:LocalToWorld(vc), Lamp:LocalToWorldAngles(ac), 0.05, function()
			 
			S().Circle(0, 0, 50, Lamp.LightColor or S().Col("Raise"))
			if Lamp:OnColorChange(ply) then S().Arc(0, 0, 53, 6, 0, 360, S().Col("Text")) end
			S().Icon("palette", -25, -25, 50, MRP.Color.Ink)
		end)
	end

	if Lamp:GetPower() > 0 then
		local vp, ap = zgo2.Lamp.GetUI_Power(Lamp)
		U.Ecran(Lamp, Lamp:LocalToWorld(vp), Lamp:LocalToWorldAngles(ap), 0.05, function()
			U.JaugeEcran(-125, 0, 250, 50, Lamp:GetPower() / zgo2.config.Battery.Power, MRP.Color.Warning, "gauge")
		end)
	end
end

 
 
 

function E.Groupe(Generator)
	if zgo2.config.Cable.AlwaysRender then zgo2.PowerLines.PreDraw() end
	if not proche(Generator) then return end

	local dat = zgo2.Generator.GetData(Generator:GetGeneratorID())
	if not dat then return end

	local ply = LocalPlayer()
	U.Ecran(Generator, Generator:LocalToWorld(dat.UIPos.vec), Generator:LocalToWorldAngles(dat.UIPos.ang), dat.UIPos.scale, function()
		U.JaugeEcran(-300, -20, 600, 60, Generator:GetPower() / 1000, MRP.Color.Warning, "gauge")
		U.JaugeEcran(-300, 50, 600, 40, Generator:GetFuel() / math.max(1, zgo2.Generator.GetFuelCapacity(Generator)), MRP.Color.Info, nil)
		U.Etiquette(MRP.Number(zgo2.Generator.GetPowerNeed(Generator)) .. " / " .. MRP.Number(dat.PowerRate or 0),
			U.Police("BodyStrong", 2), 0, 130)
		U.Pastille(-150, 200, 100, "check", Generator:GetTurnedOn(), Generator:OnSwitch(ply))
		U.Pastille(150, 200, 100, "plus", false, Generator:OnConnect(ply))
	end)
end

 
 
 

local ui_ang = Angle(0, 0, 90)
local ui_ang01 = Angle(180, 270, -90)
local ui_ang02 = Angle(0, 180, 90)
local power_vec, power_ang = Vector(12.4, -3.8, 19.8), Angle(0, 90, 90)
local ui_vec = Vector(0, 13.8, 10)

function E.Pompe(Pump)
	if zgo2.config.Cable.AlwaysRender then zgo2.Waterlines.PreDraw() end
	if not proche(Pump) then return end

	local ply = LocalPlayer()

	U.Ecran(Pump, Pump:LocalToWorld(Pump.SwitchPos), Pump:LocalToWorldAngles(ui_ang01), 0.05, function()
		U.Pastille(0, 0, 100, "check", Pump:GetTurnedOn(), Pump:OnSwitch(ply))
	end)
	U.Ecran(Pump, Pump:LocalToWorld(Pump.InputPos), Pump:LocalToWorldAngles(ui_ang), 0.05, function()
		U.Pastille(0, 0, 100, "plus", false, Pump:OnConnect_Input(ply))
	end)
	U.Ecran(Pump, Pump:LocalToWorld(Pump.OutputPos), Pump:LocalToWorldAngles(ui_ang02), 0.05, function()
		U.Pastille(0, 0, 100, "plus", false, Pump:OnConnect_Output(ply))
	end)
	U.Ecran(Pump, Pump:LocalToWorld(ui_vec), Pump:LocalToWorldAngles(ui_ang02), 0.05, function()
		S().Rect(-200, -50, 400, 100, 50, S().Col("Bg"))
		S().Icon("gauge", -180, -30, 60, MRP.Color.Info)
		S().Text(MRP.Number(Pump:GetWaterTransferRate()) .. " / s", U.Police("H2", 2), 40, 0, S().Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end)

	if Pump:GetPower() > 0 then
		U.Ecran(Pump, Pump:LocalToWorld(power_vec), Pump:LocalToWorldAngles(power_ang), 0.05, function()
			U.JaugeEcran(-50, 0, 100, 30, Pump:GetPower() / zgo2.config.Battery.Power, MRP.Color.Warning, nil)
		end)
	end
end

 
 
 

local c_vec, c_ang = Vector(-7.8, 0, 40.5), Angle(0, -90, 90)
local c_vec01, c_ang01 = Vector(5.6, -28.2, 6), Angle(0, 0, 90)
local c_vec02, c_ang02 = Vector(4.2, -15, 31.7), Angle(0, 0, 90)

function E.Effeuilleuse(Clipper)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end

	 
	local aide
	if Clipper:GetStickCount() > 0 and proche(Clipper) and MRP.Keys and MRP.Keys.Bind then
		aide = MRP.Keys.Bind("+speed") .. " + " .. MRP.Keys.Bind("+use") .. " : reprendre les branches"
	end

	U.Ecran(Clipper, Clipper:LocalToWorld(c_vec), Clipper:LocalToWorldAngles(c_ang), 0.05, function()
		U.JaugeEcran(-185, 50, 370, 25, (Clipper:GetProgress() or 0) / 100, MRP.Color.Success, nil)
		if aide then U.Etiquette(aide, U.Police("Small", 2), 0, 105, nil, false) end
	end)

	if Clipper:GetPower() > 0 then
		U.Ecran(Clipper, Clipper:LocalToWorld(c_vec01), Clipper:LocalToWorldAngles(c_ang01), 0.05, function()
			U.JaugeEcran(-125, 0, 250, 50, Clipper:GetPower() / zgo2.config.Battery.Power, MRP.Color.Warning, "gauge")
		end)
	end

	if Clipper:GetHasMotor() then
		U.Ecran(Clipper, Clipper:LocalToWorld(c_vec02), Clipper:LocalToWorldAngles(c_ang02), 0.05, function()
			U.Pastille(0, 0, 100, "check", Clipper:GetMotorSwitch(), Clipper:OnMotorSwitch(LocalPlayer()))
		end)
	end
end

 
 
 

local p_vec, p_ang = Vector(17.2, 0, 24.8), Angle(0, 90, 90)

function E.Presse(Packer)
	if not proche(Packer) then return end
	if Packer:GetPoseParameter("p_fill") < 0.8 then return end

	U.Ecran(Packer, Packer:LocalToWorld(p_vec), Packer:LocalToWorldAngles(p_ang), 0.1, function()
		local plante = zgo2.Plant.GetData(Packer:GetWeedID())
		if plante then
			U.JaugeEcran(-150, -60, 300, 30, math.Clamp(Packer:GetWeedAmount() / zgo2.config.Packer.Capacity, 0, 1), MRP.Color.Success, nil)
			U.Etiquette(plante.name or "", U.Police("Small", 1.5), 0, -78, nil, false)
		end

		if Packer:GetProgress() <= 0 then
			local vise = Packer:OnDrop(LocalPlayer())
			S().Rect(-100, 10, 200, 60, 12, vise and MRP.Color.Primary or S().Col("Raise"))
			S().Text(U.L("Drop", "Déposer"), U.Police("BodyStrong", 1.6), 0, 40, vise and MRP.Color.TextOnBrand or S().Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end)
end

 
 
 

local function geste(ent, txt, x, y, vise)
	local police = U.Police("BodyStrong", 1.4)
	local tw = S().TextW(txt, police) + 30
	S().Rect(x - tw / 2, y - 2, tw, 34, 17, vise and MRP.Color.Primary or S().Col("Raise"))
	S().Text(txt, police, x, y + 15, vise and MRP.Color.TextOnBrand or S().Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function E.TableARouler(DoobyTable)
	local ply = LocalPlayer()

	if (DoobyTable.LastWeedAmount or 0) > 0 then
		U.Ecran(DoobyTable, DoobyTable:LocalToWorld(Vector(2, 17, 17)), Angle(0, EyeAngles().y - 90, -EyeAngles().x + 90), 0.1, function()
			U.Etiquette(zgo2.Plant.GetName(DoobyTable:GetWeedID()) or "", U.Police("BodyStrong", 1.5), 0, 10)
			U.Etiquette(U.Grammes(DoobyTable.LastWeedAmount), U.Police("Small", 1.5), 0, 45, S().Col("Soft"), false)
		end)
	end

	local etape = DoobyTable.DoobyProgress or 0
	 
	local cle = MRP.Keys.Bind("+use")

	U.Ecran(DoobyTable, DoobyTable:LocalToWorld(Vector(0, 0, 5)), DoobyTable:LocalToWorldAngles(Angle(0, -90, 0)), 0.1, function()
		if etape == 0 and DoobyTable:GetWeedAmount() >= zgo2.config.DoobyTable.WeedPerJoint then
			geste(DoobyTable, U.L("Start", "Lancer"), -170, 55, DoobyTable:OnStartButton(ply))
			geste(DoobyTable, U.L("Remove", "Retirer"), -170, 15, DoobyTable:OnRemoveButton(ply))
		elseif etape >= 1 and etape < 5 then
			geste(DoobyTable, cle, 170, 40, DoobyTable:OnGrinder(ply))
		elseif etape == 5 then
			geste(DoobyTable, cle, 0, -30, DoobyTable:OnPaper(ply))
		elseif etape == 6 then
			geste(DoobyTable, cle, 170, 40, DoobyTable:OnGrinder(ply))
		end
	end)

	if etape >= 7 and etape < 11 then
		local pos = DoobyTable:GetGamePos()
		U.Ecran(DoobyTable, DoobyTable:LocalToWorld(Vector(pos.x, pos.y, 6)), DoobyTable:LocalToWorldAngles(Angle(0, -90, 0)), 0.1, function()
			geste(DoobyTable, cle, 0, -10, DoobyTable:OnHitButton(ply))
		end)
	end
end

 
 
 

function E.Batteur(Mixer)
	if not Mixer:GetHasBowl() then return end

	if Mixer:GetHasDough() and Mixer.MixStart then
		local duree = zgo2.Edible.GetMixDuration(Mixer:GetEdibleID())
		U.Ecran(Mixer, Mixer:LocalToWorld(Vector(-11, 11, 16)), Mixer:LocalToWorldAngles(Angle(0, 180, 90)), 0.08, function()
			U.JaugeEcran(-90, -10, 180, 24, (CurTime() - Mixer.MixStart) / math.max(1, duree), MRP.Color.Info, "clock")
		end)
	end

	if Mixer:GetHasDough() == false then
		U.Ecran(Mixer, Mixer:LocalToWorld(Vector(-5, 12, 25)), Mixer:LocalToWorldAngles(Angle(0, 180, 90)), 0.1, function()
			geste(Mixer, U.L("Remove", "Retirer"), -10, 75, Mixer:OnRemoveButton(LocalPlayer()))
		end)
	end
end

function E.Four(Oven)
	if not LocalPlayer().zgo2_Initialized or not proche(Oven) then return end
	if not (Oven:GetIsBaking() and Oven.BakeStart) then return end

	U.Ecran(Oven, Oven:LocalToWorld(Vector(0, 9, 1.3)), Oven:LocalToWorldAngles(Angle(0, 180, 90)), 0.1, function()
		local duree = zgo2.Edible.GetBakeDuration(Oven:GetEdibleID())
		U.JaugeEcran(-100, -55, 160, 22, (CurTime() - Oven.BakeStart) / math.max(1, duree), MRP.Color.Warning, "clock")
	end)
end

 
 
 

local s_vec, s_ang = Vector(0, 19.7, 35.2), Angle(0, 180, 90)

function E.Hybrideur(Splicer)
	if not proche(Splicer) then return end
	if Splicer:GetSpliceStart() <= 0 then return end
	if (Splicer.CapSmooth or 0) > -89 then return end

	U.Ecran(Splicer, Splicer:LocalToWorld(s_vec), Splicer:LocalToWorldAngles(s_ang), 0.05, function()
		local frac = (CurTime() - Splicer:GetSpliceStart()) / math.max(1, zgo2.config.Splicer.SpliceTime)
		U.JaugeEcran(-200, -40, 400, 80, frac, MRP.Color.Primary, "sparkle")
		U.Etiquette(U.L("Splicing", "Hybridation") .. (Splicer.PointText or ""), U.Police("BodyStrong", 2), 0, 75)
	end)

	 
	 
	if not Splicer.NextPointChange or CurTime() > Splicer.NextPointChange then
		Splicer.NextPointChange = CurTime() + 0.5
		Splicer.PointCount = (Splicer.PointCount or 0) + 1
		if Splicer.PointCount == 3 then
			Splicer.PointCount = 0
			Splicer.PointText = ""
		end
		zclib.Effect.ParticleEffect("zgo2_scan", Splicer:LocalToWorld(Vector(0, 1.8, 33.5)), Splicer:GetAngles(), Splicer)
		Splicer.PointText = (Splicer.PointText or "") .. "."
	end
end

 
 
 

 
function E.DrawBar(w, h, icon, color, x, y, progress)
	local Draw = MRP.Draw
	local r = h / 2
	local bx = x - w / 2
	Draw.RoundedBox(bx, y, w, h, r, MRP.Color.OverlayBg)
	local pad = h * 0.18
	Draw.RoundedBox(bx + h, y + h * 0.35, w - h - pad, h * 0.3, h * 0.15, MRP.Color.OverlayTrack)
	local f = math.Clamp(tonumber(progress) or 0, 0, 1)
	if f > 0 then
		Draw.RoundedBox(bx + h, y + h * 0.35, math.max(h * 0.3, (w - h - pad) * f), h * 0.3, h * 0.15, U.TonDe(color))
	end
	if icon then
		surface.SetDrawColor(MRP.Color.OverlayText)
		surface.SetMaterial(icon)
		surface.DrawTexturedRect(bx + pad, y + pad, h - pad * 2, h - pad * 2)
	end
end

function E.DrawButton(x, y, w, h, icon, color, hover)
	local Draw = MRP.Draw
	local actif = color and zclib.colors and color == zclib.colors["orange01"]
	Draw.RoundedBox(x - w / 2, y - h / 2, w, h, h / 2, actif and MRP.Color.Primary or MRP.Color.OverlayRaise)
	if hover then Draw.Outline(x - w / 2, y - h / 2, w, h, h / 2, math.max(1, h * 0.06), MRP.Color.OverlayText) end
	if icon then
		surface.SetDrawColor(actif and MRP.Color.OverlayInk or MRP.Color.OverlayText)
		surface.SetMaterial(icon)
		surface.DrawTexturedRect(x - w * 0.3, y - h * 0.3, w * 0.6, h * 0.6)
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local function poserPresse(Packer)
	if Packer.SmoothFill == nil then return end
	Packer:SetPoseParameter("p_fill", Packer.SmoothFill)
	Packer:SetPoseParameter("p_close", math.Clamp(Packer.SmoothClose or 0, 0, 1))
	Packer:SetPoseParameter("p_press", math.Clamp(Packer.SmoothProg or 0, 0, 1))
	Packer:InvalidateBoneCache()
end

local function rendrePresse(self, flags)
	poserPresse(self)
	self:DrawModel(flags)
	if zgo2.Packer.OnDraw then zgo2.Packer.OnDraw(self) end
end

 
function E.PresseThink(Packer)
	if zgo2.Packer.List[Packer] == nil then zgo2.Packer.List[Packer] = true end
	if zgo2.Plant.UpdateMaterials[Packer] == nil then zgo2.Plant.UpdateMaterials[Packer] = true end
	if Packer.RenderOverride ~= rendrePresse then Packer.RenderOverride = rendrePresse end

	local capacite = zgo2.config.Packer.Capacity
	Packer.SmoothFill = Lerp(FrameTime() * 15, Packer.SmoothFill or 0, Packer:GetWeedAmount() > 0 and 1 or 0)
	Packer.SmoothClose = Lerp(FrameTime() * 2, Packer.SmoothClose or 0, Packer:GetWeedAmount() >= capacite and 1 or 0)
	Packer.SmoothProg = Lerp(FrameTime() * 2, Packer.SmoothProg or 0, Packer:GetProgress() / 100)
	poserPresse(Packer)

	local DiffProg = math.abs(Packer.SmoothProg - (Packer.LastProg or 0))
	zclib.util.LoopedSound(Packer, "zgo2_press_weed", DiffProg > 0.0001 and Packer:GetWeedAmount() > 0)

	if not Packer.NextProgCheck or Packer.NextProgCheck > CurTime() then
		Packer.LastProg = Packer.SmoothProg
		Packer.NextProgCheck = CurTime() + 0.2
	end
end

local GrowColor = Color(106, 181, 109, 255)

 
 
function E.PlanteUpdate(Plant, PlantData, grow_scale)
	if not IsValid(Plant) then return end

	local mesh = zgo2.Plant.GetMesh(PlantData)
	if mesh and Plant:GetModel() ~= mesh then Plant:SetModel(mesh) end

	if not PlantData then return end

	local width, height = zgo2.Plant.GetFinalSize(Plant, PlantData)
	local vmat = Matrix()
	vmat:Scale(Vector(width, width, height) * grow_scale)
	Plant:EnableMatrix("RenderMultiply", vmat)

	local PotScale = 1
	if not zgo2.Plant.InsideTent(Plant) and IsValid(Plant:GetParent()) then
		PotScale = Plant:GetParent():GetModelScale()
	end

	local echelle = PlantData.style.scale * PotScale
	if Plant:GetModelScale() ~= echelle then Plant:SetModelScale(echelle) end
	Plant:SetupBones()

	Plant:SetColor(zclib.util.LerpColor(grow_scale, GrowColor, color_white))
end

 
 
 

function MRP_GROWOP.PoserEcrans()
	if isfunction(zgo2.Packer.OnThink) and zgo2.config.Packer then zgo2.Packer.OnThink = E.PresseThink end
	if isfunction(zgo2.Plant.Update) and isfunction(zgo2.Plant.GetFinalSize) and isfunction(zgo2.Plant.InsideTent) then
		zgo2.Plant.Update = E.PlanteUpdate
	end
	zgo2.Lamp.OnDraw = E.Lampe
	zgo2.Generator.OnDraw = E.Groupe
	zgo2.Pump.OnDraw = E.Pompe
	zgo2.Clipper.OnDraw = E.Effeuilleuse
	zgo2.Packer.OnDraw = E.Presse
	zgo2.DoobyTable.DrawScreenUI = E.TableARouler
	zgo2.Mixer.DrawScreenUI = E.Batteur
	zgo2.Oven.Draw = E.Four
	zgo2.Splicer.OnDraw = E.Hybrideur
	zgo2.util.DrawBar = E.DrawBar
	zgo2.util.DrawButton = E.DrawButton
	return true
end

