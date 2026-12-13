-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_id/cl_world.lua






















MRP_ID = MRP_ID or {}

local pmeta = FindMetaTable("Player")

 
 
 
 
 
 
 
 
 
 
 
 

local function silence() end

local function restore()
	if MRP_ID.BaseDrawInfo then pmeta.drawPlayerInfo = MRP_ID.BaseDrawInfo end
	if MRP_ID.BaseDrawWanted then pmeta.drawWantedInfo = MRP_ID.BaseDrawWanted end
end

 
 
 
function MRP_ID.InstallWorld()
	if not MRP_ID.Enabled() then return restore() end

	if pmeta.drawPlayerInfo ~= silence then
		MRP_ID.BaseDrawInfo = MRP_ID.Keep(pmeta.drawPlayerInfo, MRP_ID.BaseDrawInfo)
		pmeta.drawPlayerInfo = MRP_ID.Mark(silence)
	end

	if pmeta.drawWantedInfo ~= silence then
		MRP_ID.BaseDrawWanted = MRP_ID.Keep(pmeta.drawWantedInfo, MRP_ID.BaseDrawWanted)
		pmeta.drawWantedInfo = MRP_ID.Mark(silence)
	end
end

hook.Add("InitPostEntity", "MRP_ID.World", MRP_ID.InstallWorld)
hook.Add("MRP.SettingsSynced", "MRP_ID.World", MRP_ID.InstallWorld)
hook.Add("MRP.SettingChanged", "MRP_ID.World", function(addon)
	if addon == "mrp_id" then MRP_ID.InstallWorld() end
end)

 
 
 

local NEXT_SCAN = 0
local VISIBLE = {}

 
 
 
 
 
 
 
 
 
local function plateFor(ply)
	if MRP_ID.Hidden(ply) then return false end
	if MRP_ID.Met(ply) then return true end

	 
	 
	if MRP_ID.IsPublic ~= nil and MRP_ID.IsPublic(ply) and MRP_ID.Knows(ply) then return true end

	 
	return MRP_ID.AreColleagues ~= nil and MRP_ID.AreColleagues(LocalPlayer(), ply) and MRP_ID.Knows(ply)
end

MRP_ID.PlateFor = plateFor

 
local function scan()
	local me = LocalPlayer()

	if not IsValid(me) then return end

	local range = MRP_ID.PlateRange()
	local rangeSqr = range * range
	local eyes = EyePos()

	VISIBLE = {}

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= me and ply:Alive() and not ply:GetNoDraw() and plateFor(ply) then
			if ply:EyePos():DistToSqr(eyes) <= rangeSqr then
				VISIBLE[#VISIBLE + 1] = ply
			end
		end
	end
end








function MRP_ID.PlateShown(ply)
	if not MRP_ID.Enabled() then return false end
	if not IsValid(ply) or ply == LocalPlayer() then return false end
	if not ply:Alive() or ply:GetNoDraw() then return false end
	if not plateFor(ply) then return false end

	local carrier = MRP_ID.Carrier and MRP_ID.Carrier() or nil

	return ply ~= carrier
end

 
local function hasGangTag(ply)
	if not MRP_Gang or not MRP_Gang.TagOf or not MRP_Gang.WorldTags then return false end
	if not MRP_Gang.WorldTags() then return false end

	local tag, _, _, mate = MRP_Gang.TagOf(ply)

	return tag ~= nil and mate == true
end













function MRP_ID.PlateLine()
	return MRP.SH(13)
end

function MRP_ID.PlateTop(ply, baseY)
	local line = MRP_ID.PlateLine()
	local y = baseY

	if not MRP_ID.PlateShown(ply) then
		 
		return nil
	end

	if hasGangTag(ply) then y = y - line end
	if ply:getDarkRPVar("wanted") then y = y - line end

	return y
end

hook.Add("HUDPaint", "MRP_ID.Plates", function()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end
	if not MRP_ID.Enabled() then return end

	local now = CurTime()

	if now > NEXT_SCAN then
		NEXT_SCAN = now + 0.5
		scan()
	end

	local range = MRP_ID.PlateRange()
	local eyes = EyePos()
	local showJob = MRP_ID.PlateJob()
	 
	local line = MRP_ID.PlateLine()

	local carrier = MRP_ID.Carrier and MRP_ID.Carrier() or nil

	for _, ply in ipairs(VISIBLE) do
		 
		 
		 
		 
		 
		 
		 
		local aimed = IsValid(ply) and ply ~= carrier and MRP.World.AimedPlayer(ply, range) or 0

		if aimed > 0 then
			local head = ply:EyePos()

			head.z = head.z + 14

			 
			 
			if not hook.Run("MRP.SightBlocked", eyes, head) then
				local screen = head:ToScreen()

				if screen.visible then
					local fade = math.Clamp(1 - (eyes:Distance(head) / range), 0, 1)
					local alpha = (90 + fade * 165) * aimed
					local y = screen.y

					 
					 
					 
					local tagged = hasGangTag(ply)
					if tagged then y = y - line end

					MRP.Draw.TextShadow(ply:Nick(), MRP.Font.HudStrong,
						screen.x, y, MRP.Alpha(MRP.JobColor(ply), alpha),
						TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

					if showJob then
						local job = ply:getDarkRPVar("job")

						if job then
							MRP.Draw.TextShadow(job, MRP.Font.HudText,
								screen.x, (tagged and screen.y or y) + line,
								MRP.Alpha(MRP.Color.OverlaySoft, alpha),
								TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end
					end

					if ply:getDarkRPVar("wanted") then
						MRP.Draw.TextShadow("RECHERCHÉ", MRP.Font.HudText,
							screen.x, y - line,
							MRP.Alpha(MRP.Color.Danger, alpha),
							TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
			end
		end
	end
end)

