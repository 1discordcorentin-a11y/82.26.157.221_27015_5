-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_plate/cl_init.lua
include("shared.lua")

local C = MRP_Cooking
 
 
local G = setmetatable({}, { __index = function(_, k) return C.Game[k] end })








local HOLD = 1.2

local function useDown()
	local key = input.LookupBinding("+use")
	local code = key and input.GetKeyCode(key)
	return code and code > 0 and input.IsKeyDown(code)
end

 
local function holdEmpty(plate, ent)
	local from = plate.mrpEmptyFrom
	if not from then return end

	local row
	for _, a in ipairs(plate.actions or {}) do if a.empty then row = a end end

	if not row or not useDown() then
		plate.mrpEmptyFrom = nil
		if row then row.label = "Maintenir pour vider" end
		return
	end

	local k = (RealTime() - from) / HOLD
	if k >= 1 then
		plate.mrpEmptyFrom = nil
		row.label = "Maintenir pour vider"
		C.Send(ent, "empty")
		return
	end

	row.label = ("Vider… %d %%"):format(math.floor(k * 100))
end

local function rebuildActions(plate, ent)
	local me = LocalPlayer()
	 
	local carrying = me:GetNW2Bool("MRPCooking.Carry", false)
	 
	 
	local baked = ent:GetBake() > 0
	 
	 
	local sig = ent:GetDishID() .. "|" .. ent:GetStars() .. "|" .. tostring(ent:GetServed()) .. "|" .. ent:GetLayers()
		.. "|" .. tostring(carrying) .. "|" .. tostring(baked)

	if plate.mrpSig == sig then return end
	plate.mrpSig = sig
	plate.actions = nil

	if C.OwnerOf(ent) ~= me or ent:GetServed() or carrying then return end

	 
	 
	if (ent:GetLayers() ~= "" or baked) and (ent:GetDishID() == "" or ent:GetStars() <= 0) then
		plate.actions = { { label = "Maintenir pour vider", icon = "trash", tone = "danger", empty = true,
			onUse = function() plate.mrpEmptyFrom = RealTime() end } }
	end
end

 
 
 
 
 
local function wantPanel(ent)
	return not ent:GetServed() and (not C.OnPass(ent) or ent:GetDishID() == "")
end

function ENT:Think()
	local want = wantPanel(self)
	if want ~= (self.mrpPanel == true) then
		if want then self:mrpAttach() else MRP.World.Detach(self) end
		self.mrpPanel = want
	end
	self:SetNextClientThink(CurTime() + 0.25)
	return true
end

function ENT:Initialize()
	self.mrpPanel = false
end

function ENT:mrpAttach()
	MRP.World.Attach(self, {
		icon = "food",
		maxDist = 90,
		speed = 9,
		 
		select = false,
		update = function(plate, ent)
			local dish = C.Dish(ent:GetDishID())
			local cont = C.ContainerByID[ent:GetContainer()]
			local n = #ent:LayerList()

			if dish then
				 
				plate.title = dish.name
				plate.subtitle = ("Prêt (%s) : posez-le sur la passe pour servir"):format(G.StarText(ent:GetStars()))
				plate.tone = "info"
			elseif IsValid(ent:GetOven()) then
				plate.title = "Pizza au four"
				plate.subtitle = ("Cuisson : %s"):format(string.lower((G.CookState(ent:GetBake()))))
				plate.tone = "warning"
			else
				 
				local prog = C.Progress(ent:GetContainer(), ent:LayerList(), ent:GetBake() >= 0.6)
				local p = prog[1]

				plate.title = p and (p.dish.name .. ", " .. (cont and cont.name or "")) or (cont and cont.name or "Assiette")

				if ent:GetBake() > 0 and not (p and p.oven) then
					 
					 
					 
					plate.subtitle = n == 0 and "Passée au four sans sauce : videz-la pour la jeter"
						or "Passée au four avant d'être garnie : videz-la pour la jeter"
					plate.tone = "warning"
				elseif p and p.oven then
					plate.subtitle = "Garnie : lâchez-la devant le four pour l'enfourner"
					plate.tone = "info"
				elseif p and p.next then
					plate.subtitle = "Suivant : " .. C.PartLabel(p.next)
					plate.tone = "info"
				elseif p and p.left then
					local names = {}
					for _, part in ipairs(p.left) do names[#names + 1] = C.PartLabel(part) end
					plate.subtitle = "Reste : " .. table.concat(names, ", ")
					plate.tone = "info"
				elseif cont and cont.rolled and n == 0 then
					plate.subtitle = "Lâchez la sauce tomate au-dessus pour la verser"
					plate.tone = "info"
				else
					plate.subtitle = n == 0 and "Aucun plat de la carte ne se dresse ici"
						or "Ces couches ne forment aucun plat : videz l'assiette"
					plate.tone = n == 0 and "default" or "warning"
				end
			end

			rebuildActions(plate, ent)
			holdEmpty(plate, ent)
		end,
	})
end

 
 
local function steam(self)
	if not self:GetServed() or self:GetGone() > 0 then return end
	if (self.mrpSteamNext or 0) > CurTime() then return end
	self.mrpSteamNext = CurTime() + 0.18
	if EyePos():DistToSqr(self:GetPos()) > 400 * 400 then return end

	self.mrpSteam = self.mrpSteam or ParticleEmitter(self:GetPos())
	local p = self.mrpSteam:Add("particle/smokesprites_0001", self:GetPos() + Vector(math.Rand(-2.5, 2.5), math.Rand(-2.5, 2.5), 2))
	if p then
		p:SetVelocity(Vector(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(6, 11)))
		p:SetDieTime(math.Rand(1.4, 2.2))
		p:SetStartAlpha(26)
		p:SetEndAlpha(0)
		p:SetStartSize(1.2)
		p:SetEndSize(5)
		p:SetRoll(math.Rand(0, 360))
		p:SetColor(245, 245, 245)
	end
end

function ENT:Draw()
	 
	local cont = C.ContainerByID[self:GetContainer()] or C.Containers[1]
	local _, placeholder = C.ContainerModel(cont)

	 
	 
	 
	local slide = C.PizzaSlide and C.PizzaSlide(self)

	if not placeholder then
		if slide then
			C.DrawPart(self, "peel", self:GetModel(), slide, self:GetAngles())
		else
			self:DrawModel()
		end
	end

	C.DrawPlate(self, slide)
	steam(self)
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	C.FreeParts(self)
	if self.mrpSteam then self.mrpSteam:Finish() self.mrpSteam = nil end
	if C.FreeLookMeshes then C.FreeLookMeshes(self) end
end








local eatRing
local EAT_HINT = 90 * 90

local function cookCanEat(ent, me)
	if not IsValid(ent) or ent:GetClass() ~= C.PlateClass then return false end
	if C.OwnerOf(ent) ~= me or IsValid(ent:GetOven()) or ent:GetGone() > 0 then return false end
	if ent:GetDishID() == "" or ent:GetStars() <= 0 or ent:GetEnergy() <= 0 then return false end

	local customer = ent:GetCustomer()
	if IsValid(customer) and customer ~= me then return false end

	local hunger = me.getDarkRPVar and me:getDarkRPVar("Energy")
	return hunger ~= nil and hunger < 99
end

local function eatHint(text)
	local font = MRP.Font and MRP.Font.HudText or "DermaDefault"
	local cx, cy = ScrW() / 2, ScrH() / 2 + MRP.SH(46)
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(text)
	local pad = MRP.SH(10)

	MRP.Draw.RoundedBox(cx - tw / 2 - pad, cy - th / 2 - pad / 2, tw + pad * 2, th + pad, MRP.SH(8), MRP.Color.OverlayBg)
	MRP.Draw.Text(text, font, cx, cy, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Cooking.EatHold", function()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or not C.PlateClass then return end

	local from, to = me:GetNW2Float("MRPCooking.EatFrom", 0), me:GetNW2Float("MRPCooking.EatTo", 0)
	local holding = to > from and CurTime() < to + 0.2

	if MRP.HoldRing then
		eatRing = eatRing or MRP.HoldRing.New()
		if MRP.HoldRing.Paint(eatRing, holding, from, to, "Manger") then return end
	end

	if me:GetNW2Bool("MRPCooking.Carry", false) or vgui.CursorVisible() then return end

	local tr = me:GetEyeTrace()
	if tr.HitPos:DistToSqr(me:EyePos()) > EAT_HINT or not cookCanEat(tr.Entity, me) then return end

	local key = MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind("+use") or "E"
	eatHint(("Tenir [%s] : manger"):format(key))
end)

