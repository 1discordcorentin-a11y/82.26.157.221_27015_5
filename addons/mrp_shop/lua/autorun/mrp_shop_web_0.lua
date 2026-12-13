-- oink.industries
-- lua source: addons/mrp_shop/lua/autorun/mrp_shop_web.lua






if SERVER then include("mrp_shop/sv_web.lua") end

if not CLIENT then return end











local PW, PH = 960, 540           
local QUALITE = 85
local MORCEAU = 48000
local POSE = { default = 1.6, dance = 2.6, super = 2.6, car = 2.4, dealer = 2.4, tunepaint = 3 }    

local rt

 
 
 
local function cadrer(vue, l)
	 
	if l[1] == "model" and vue.GetCamPos and vue.GetLookAt then
		local cible = vue:GetLookAt()
		vue:SetCamPos(cible + (vue:GetCamPos() - cible) * 1.3)
	end

	 
	 
	 
	if l[1] == "acc" and vue.SetSpinning then
		local layout = vue.LayoutEntity
		vue:SetAmbientLight(Color(80, 80, 90))
		vue:SetDirectionalLight(BOX_FRONT, Color(255, 255, 255))
		vue:SetDirectionalLight(BOX_TOP, Color(230, 230, 235))
		vue:SetDirectionalLight(BOX_LEFT, Color(140, 140, 150))
		vue:SetDirectionalLight(BOX_RIGHT, Color(140, 140, 150))

		vue.LayoutEntity = function(self, ent)
			self.m_spin = 0
			layout(self, ent)

			local item = self.m_item
			if not item then return end

			local dir = Angle(6, 192, 0):Forward()
			self:SetCamPos(self:GetLookAt() - dir * math.max(item.size or 14, 4) * 2.8)
		end
	end

	 
	 
	 
	if (l[1] == "wep" or l[1] == "skin") and vue.SetSpin then
		local think = vue.Think
		vue.Think = function(self)
			if think then think(self) end
			self.m_yaw = 25
		end
	end

	 
	if l[1] == "tunepaint" then
		local think = vue.Think
		vue.Think = function(self)
			if think then think(self) end
			local demo = self.m_demo
			if IsValid(demo) and not demo.m_sansBandeau then
				demo.m_sansBandeau = true
				demo.SetBanner = function(d) d.m_banner = nil end
				demo.m_banner = nil
			end
		end
	end

	 
	if l[1] == "super" and vue.PaintScene and vue.PhotoReady then
		vue.Paint = function(self, w, h)
			surface.SetDrawColor(MRP.Color.Sunken)
			surface.DrawRect(0, 0, w, h)
			if self:PhotoReady() then self:PaintScene(w, h) end
		end
	end
end

local function envoyer(k, data)
	local n = data and math.ceil(#data / MORCEAU) or 0
	if n > 7 then n = 0 end

	if n == 0 then
		net.Start("mrp_shop.web_photo")
		MRP.Net.WriteString(k, 140)
		net.WriteUInt(0, 3)
		net.WriteUInt(0, 3)
		net.SendToServer()
		return
	end

	for i = 1, n do
		 
		timer.Simple((i - 1) * 0.12, function()
			local part = string.sub(data, (i - 1) * MORCEAU + 1, i * MORCEAU)

			net.Start("mrp_shop.web_photo")
			MRP.Net.WriteString(k, 140)
			net.WriteUInt(i, 3)
			net.WriteUInt(n, 3)
			net.WriteUInt(#part, 16)
			net.WriteData(part, #part)
			net.SendToServer()
		end)
	end
end

local function photographier(liste, i)
	local Shop = MRP_Shop
	local it = liste[i]
	if not it then
		hook.Remove("PostRender", "mrp_shop.web_photo")
		Shop.EnPhoto = nil
		return
	end
	Shop.EnPhoto = true

	local racine = vgui.Create("DPanel")
	racine:SetPos(0, 0)
	racine:SetSize(PW, PH)
	racine:SetPaintedManually(true)
	racine.Paint = function() end

	 
	local carte = vgui.Create("DPanel")
	carte:SetPaintedManually(true)
	carte.IsHovered = function() return true end

	local ok, vue = pcall(Shop.MakeVisual, racine, { k = it.k, s = it.s, l = it.l }, false, carte)
	if ok and IsValid(vue) then
		vue:Dock(FILL)
		pcall(cadrer, vue, it.l)
	end
	racine:InvalidateLayout(true)

	local fin = SysTime() + (POSE[it.l[1]] or POSE.default)

	hook.Add("PostRender", "mrp_shop.web_photo", function()
		local derniere = SysTime() >= fin
		local data

		render.PushRenderTarget(rt)
			render.Clear(22, 22, 28, 255, true, true)
			cam.Start2D()
				pcall(racine.PaintManual, racine)
			cam.End2D()
			if derniere then data = render.Capture({ format = "jpeg", quality = QUALITE, x = 0, y = 0, w = PW, h = PH }) end
		render.PopRenderTarget()

		if not derniere then return end

		hook.Remove("PostRender", "mrp_shop.web_photo")
		racine:Remove()
		carte:Remove()

		envoyer(it.k, ok and IsValid(vue) and data or nil)
		timer.Simple(0.5, function() photographier(liste, i + 1) end)
	end)
end

net.Receive("mrp_shop.web_photos", function()
	local liste = MRP.Net.ReadTable(60000)
	if not (istable(liste) and MRP_Shop and MRP_Shop.MakeVisual) then return end

	rt = rt or GetRenderTargetEx("mrp_shop_web_photo", PW, PH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
	photographier(liste, 1)
end)

