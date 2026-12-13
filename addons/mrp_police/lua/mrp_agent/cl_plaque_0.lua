-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_agent/cl_plaque.lua

















local M = MRP_Agent

local FONDU = 0.15  

local function portee()
	return MRP_ID and MRP_ID.PlateRange and MRP_ID.PlateRange() or 320
end

 
 
 

local cache = setmetatable({}, { __mode = "k" })

 
 
local NW_INDICATIF = "mrp_indicatif"

local function texte(ply)
	local raw = ply:GetNW2String(M.NW_PLAQUE, "")
	local ind = M.Get("plaque_indicatif", true) and ply:GetNW2String(NW_INDICATIF, "") or ""
	local cle = raw .. "#" .. ind
	local c = cache[ply]

	if c and c.raw == cle then return c.txt end

	local abrev, _, mat = string.match(raw, "^(.-)|(.-)|(%d+)$")
	abrev, mat = abrev or "", tonumber(mat) or 0

	local txt = abrev
	if mat > 0 then txt = (txt ~= "" and txt .. " " or "") .. ("%02d"):format(mat) end
	if ind ~= "" then txt = (txt ~= "" and txt .. "  " or "") .. ind end

	cache[ply] = { raw = cle, txt = txt }
	return txt
end









local function hautDuGrade(ply, baseY)
	local line = MRP_ID and MRP_ID.PlateLine and MRP_ID.PlateLine() or MRP.SH(13)
	local top = MRP_ID and MRP_ID.Enabled and MRP_ID.Enabled() and MRP_ID.PlateTop
		and MRP_ID.PlateTop(ply, baseY) or nil

	local y = top and top - line or baseY

	 
	 
	 
	if MRP_Mairie and MRP_Mairie.TitreAffiche and MRP_Mairie.TitreAffiche(ply) then
		y = y - line
	end

	return y
end

 
 
 

local cible, niveau = nil, 0  

 
local function vise(me)
	local ent = me:GetEyeTrace().Entity
	if not IsValid(ent) or not ent:IsPlayer() or ent == me then return nil end
	if not ent:Alive() or ent:GetNoDraw() then return nil end
	if ent:GetNW2String(M.NW_PLAQUE, "") == "" then return nil end
	if ent:EyePos():DistToSqr(EyePos()) > portee() ^ 2 then return nil end
	return ent
end

hook.Add("HUDPaint", "mrp_agent.plaques", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	 
	local ply = M.Membre(me) and me:Alive() and vise(me) or nil
	local pas = FrameTime() / FONDU

	if ply then
		if ply ~= cible then cible, niveau = ply, 0 end
		niveau = math.min(1, niveau + pas)
	else
		niveau = math.max(0, niveau - pas)
	end

	if niveau <= 0 or not IsValid(cible) then return end
	if cible:GetNW2String(M.NW_PLAQUE, "") == "" then return end

	local txt = texte(cible)
	if txt == "" then return end

	local eyes = EyePos()
	local head = cible:EyePos()
	head.z = head.z + 14

	local tr = util.TraceLine({ start = eyes, endpos = head, filter = { me, cible }, mask = MASK_OPAQUE })
	if tr.Hit or hook.Run("MRP.SightBlocked", eyes, head) then return end

	local screen = head:ToScreen()
	if not screen.visible then return end

	 
	local y = hautDuGrade(cible, screen.y)

	local fade = math.Clamp(1 - (eyes:Distance(head) / portee()), 0, 1)
	local alpha = (90 + fade * 165) * niveau

	MRP.Draw.Screen(function()
		MRP.Draw.TextShadow(txt, MRP.Font.HudText, screen.x, y,
			MRP.Alpha(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end)
end)

