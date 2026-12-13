-- oink.industries
-- lua source: addons/sreport_1.6.27/lua/autorun/sreports_loader.lua
if slib and slib.loadFolder then slib.loadFolder("s_report/", true) end
hook.Add("slib:loadedUtils", "sR:Initialize", function() slib.loadFolder("s_report/", true) end)
