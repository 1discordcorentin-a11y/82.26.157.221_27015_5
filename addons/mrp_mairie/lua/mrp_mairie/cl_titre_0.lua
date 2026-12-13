-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/cl_titre.lua



















local M = MRP_Mairie

local function portee()
	return MRP_ID and MRP_ID.PlateRange and MRP_ID.PlateRange() or 320
end

 
local function metierDejaEcrit(ply)
	return MRP_ID and MRP_ID.Enabled and MRP_ID.Enabled() and MRP_ID.PlateShown and MRP_ID.PlateShown(ply)
		and MRP_ID.PlateJob and MRP_ID.PlateJob() or false
end








function M.TitreAffiche(ply)
	if not M.TitreActif() or not IsValid(ply) then return false end
	return M.TitreDe(ply) ~= nil and not metierDejaEcrit(ply)
end

 
local function hauteur(ply, baseY)
	local line = MRP_ID and MRP_ID.PlateLine and MRP_ID.PlateLine() or MRP.SH(13)
	local top = MRP_ID and MRP_ID.Enabled and MRP_ID.Enabled() and MRP_ID.PlateTop
		and MRP_ID.PlateTop(ply, baseY) or nil

	if top then return top - line end

	return baseY
end

local cible  

hook.Add("HUDPaint", "mrp_mairie.titre", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end
	if not M.TitreActif() then return end

	local me = LocalPlayer()
	if not IsValid(me) or not MRP.World or not MRP.World.AimedPlayer then return end

	local range = portee()

	 
	local tr = me:GetEyeTrace().Entity
	if IsValid(tr) and tr:IsPlayer() and tr ~= me and M.TitreDe(tr) then cible = tr end
	if not IsValid(cible) then cible = nil return end

	local niveau = MRP.World.AimedPlayer(cible, range)
	if niveau <= 0 then return end
	if not cible:Alive() or cible:GetNoDraw() then return end

	local titre = M.TitreDe(cible)
	if not titre or metierDejaEcrit(cible) then return end

	local eyes = EyePos()
	local head = cible:EyePos()
	head.z = head.z + 14

	if hook.Run("MRP.SightBlocked", eyes, head) then return end

	local screen = head:ToScreen()
	if not screen.visible then return end

	local y = hauteur(cible, screen.y)
	local fade = math.Clamp(1 - (eyes:Distance(head) / range), 0, 1)
	local alpha = (90 + fade * 165) * niveau

	MRP.Draw.Screen(function()
		MRP.Draw.TextShadow(titre, MRP.Font.HudText, screen.x, y,
			MRP.Alpha(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end)
end)

