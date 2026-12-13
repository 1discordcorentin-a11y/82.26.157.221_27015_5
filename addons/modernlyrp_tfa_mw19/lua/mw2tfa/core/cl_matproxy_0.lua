-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/cl_matproxy.lua
 
 

local function has(name)
	return matproxy.ProxyList ~= nil and matproxy.ProxyList[name] ~= nil
end

local lastPos = Vector()
local lastValue = 0
local lerp = Lerp

if not has("MwEnvMapTint") then
	matproxy.Add({
		name = "MwEnvMapTint",

		init = function(self, mat, values)
			local color = {1, 1, 1}

			if values.color ~= nil then
				color = string.Explode(" ", string.Replace(string.Replace(values.color, "[", ""), "]", ""))
			end

			self.min = values.min or 0
			self.max = values.max or 1
			self.color = Vector(tonumber(color[1]) or 1, tonumber(color[2]) or 1, tonumber(color[3]) or 1)

			if values.envmap ~= "env_cubemap" then
				mat:SetTexture("$envmap", values.envmap or "viper/shared/envmaps/specularity_50")
			else
				mat:SetString("$envmap", "env_cubemap")
			end
		end,

		bind = function(self, mat, ent)
			if not IsValid(ent) then return end

			if not lastPos:IsEqualTol(ent:GetPos(), 1) then
				local c = render.GetLightColor(ent:GetPos())
				lastValue = c.x * 0.2126 + c.y * 0.7152 + c.z * 0.0722
				lastValue = math.min(lastValue * 2, 1)
				lastPos = ent:GetPos()
			end

			ent.m_MwEnvMapTint = lerp(10 * RealFrameTime(), ent.m_MwEnvMapTint or 0, lastValue)
			mat:SetVector("$envmaptint", self.color * lerp(ent.m_MwEnvMapTint, self.min, self.max))
		end
	})
end

if not has("MwCamo") then
	matproxy.Add({
		name = "MwCamo",
		init = function() end,
		bind = function() end
	})
end

if not has("MwSight") then
	matproxy.Add({
		name = "MwSight",
		init = function() end,

		bind = function(self, mat, ent)
			if not IsValid(ent) then return end

			if ent.mw_Aim == nil then
				mat:SetInt("$cloakpassenabled", 0)
				mat:SetFloat("$cloakfactor", 0)
			else
				mat:SetInt("$cloakpassenabled", 1)
				mat:SetFloat("$cloakfactor", math.Round(ent.mw_Aim))
			end
		end
	})
end

