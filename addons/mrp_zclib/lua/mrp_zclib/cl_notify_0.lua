-- oink.industries
-- lua source: addons/mrp_zclib/lua/mrp_zclib/cl_notify.lua
















MRP_ZCLIB = MRP_ZCLIB or {}

 
local TYPES = { [0] = "info", [1] = "danger", [2] = "info", [3] = "info", [4] = "info" }

 
function MRP_ZCLIB.TypeNotif(msg, msgType)
	local kind = TYPES[tonumber(msgType) or 0] or "info"

	 
	 
	if kind == "info" and isstring(msg) then
		local premier = string.sub(msg, 1, 1)
		if premier == "+" then kind = "success" end
	end

	return kind
end

function MRP_ZCLIB.Notifier(msg, msgType)
	if not isstring(msg) or msg == "" then return end
	if not MRP or not isfunction(MRP.Notify) then return end

	MRP.Notify(msg, MRP_ZCLIB.TypeNotif(msg, msgType))
end

function MRP_ZCLIB.PoserNotify()
	if not zclib or not zclib.vgui or not zclib.PanelNotify then return end
	if not MRP or not isfunction(MRP.Notify) then return end

	zclib.vgui.Notify = function(msg, msgType) MRP_ZCLIB.Notifier(msg, msgType) end
	zclib.PanelNotify.Create = function(_, msg, msgType) MRP_ZCLIB.Notifier(msg, msgType) end
end

