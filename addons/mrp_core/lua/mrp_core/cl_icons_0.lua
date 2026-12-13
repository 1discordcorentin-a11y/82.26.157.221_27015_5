-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_icons.lua






















local Draw = MRP.Draw

local IMAGE_DIR = "modernlyrp/icons/"

local images = {}
local imageOK = {}
local angles = {}

MRP.Icons = images

 
 
 
 
 
 
 
function MRP.IconImage(name, file, angle)
	images[name] = Draw.Mat(IMAGE_DIR .. file, "smooth mips")
	angles[name] = angle
	imageOK[name] = nil
end

 
 
 
 
local function usableImage(name)
	local ok = imageOK[name]
	if ok ~= nil then return ok and images[name] end

	local mat = images[name]

	if not mat then
		imageOK[name] = false
		return nil
	end

	ok = not mat:IsError()
	imageOK[name] = ok

	return ok and mat
end

 
 
 
 
 
function MRP.Icon(name, x, y, size, col)
	local mat = usableImage(name)

	 
	 
	 
	if not mat then return false end

	 
	 
	local s = math.floor(size + 0.5)

	x = math.floor(x + 0.5)
	y = math.floor(y + 0.5)

	local angle = angles[name]

	if angle then
		col = col or MRP.Color.White

		surface.SetDrawColor(col.r, col.g, col.b, col.a)
		surface.SetMaterial(mat)
		surface.DrawTexturedRectRotated(x + s / 2, y + s / 2, s, s, angle)

		return true
	end

	Draw.Image(mat, x, y, s, s, col)

	return true
end

 
function MRP.HasIcon(name)
	return images[name] ~= nil
end





















 
 
 
 
 
 
 
function MRP.IconFile(key, old)
	local new = "ic26_" .. key .. ".png"

	return file.Exists("materials/" .. IMAGE_DIR .. new, "GAME") and new or old
end

local ic = MRP.IconFile

 
MRP.IconImage("home",     ic("home",     "home.png"))
MRP.IconImage("menu",     ic("menu",     "menu_bars.png"))
MRP.IconImage("more",     ic("more",     "more_dots.png"))
MRP.IconImage("search",   ic("search",   "search_solid.png"))
MRP.IconImage("filter",   ic("filter",   "filter_solid.png"))
MRP.IconImage("external", ic("external", "external.png"))
MRP.IconImage("logout",   ic("logout",   "logout_solid.png"))

 
MRP.IconImage("close",   ic("close",   "close.png"))
MRP.IconImage("check",   ic("check",   "check.png"))
MRP.IconImage("play",    ic("play",    "chevronright.png"))    
MRP.IconImage("plus",    ic("plus",    "plus.png"))
MRP.IconImage("minus",   ic("minus",   "minus_bar.png"))
MRP.IconImage("trash",   ic("trash",   "trash.png"))
MRP.IconImage("edit",    ic("edit",    "edit.png"))
MRP.IconImage("refresh", ic("refresh", "refresh_arrow.png"))
MRP.IconImage("pin",     ic("pin",     "pin.png"))

 
MRP.IconImage("info",    ic("info",    "info_letter.png"))
MRP.IconImage("warning", ic("warning", "warning_triangle.png"))
MRP.IconImage("error",   ic("error",   "error.png"))
MRP.IconImage("success", ic("success", "success_badge.png"))

 
MRP.IconImage("user",     ic("user",     "user.png"))
MRP.IconImage("users",    ic("users",    "users.png"))
MRP.IconImage("star",     ic("star",     "star.png"))
MRP.IconImage("sparkle",  ic("sparkle",  "star.png"))
MRP.IconImage("heart",    ic("heart",    "heart.png"))
MRP.IconImage("shield",   ic("shield",   "shield.png"))
MRP.IconImage("food",     ic("food",     "food_drumstick.png"))
MRP.IconImage("clock",    ic("clock",    "clock.png"))
MRP.IconImage("moon",     ic("moon",     "moon_full.png"))
MRP.IconImage("sun",      ic("sun",      "moon_full.png"))    
MRP.IconImage("calendar", ic("calendar", "calendar_grid.png"))
MRP.IconImage("bell",     ic("bell",     "bell_solid.png"))
MRP.IconImage("eye",      ic("eye",      "eye_view_02.png"))   
MRP.IconImage("message",  ic("message",  "message_bubble.png"))
MRP.IconImage("settings", ic("settings", "settings_cog.png"))
MRP.IconImage("lock",     ic("lock",     "lock_solid.png"))
MRP.IconImage("unlock",   ic("unlock",   "unlock_solid.png"))
MRP.IconImage("smiley",   ic("smiley",   "smiley.png"))
MRP.IconImage("layers",   ic("layers",   "layers.png"))
MRP.IconImage("gauge",    ic("gauge",    "gauge_dial.png"))
MRP.IconImage("box",       ic("box",       "layers.png"))      
MRP.IconImage("briefcase", ic("briefcase", "bag_case.png"))    
MRP.IconImage("flag",      ic("flag",      "pin.png"))         
MRP.IconImage("target",    ic("target_v2", "ic26_target.png"))  

 
MRP.IconImage("money",   ic("wallet",  "wallet_solid.png"))
MRP.IconImage("wallet",  ic("wallet",  "wallet_solid.png"))
MRP.IconImage("bank",    ic("bank",    "bank.png"))
MRP.IconImage("ammo",    ic("ammo",    "ammo_mag.png"))
MRP.IconImage("license", ic("license", "license.png"))
MRP.IconImage("mic",     ic("mic",     "mic.png"))

 
MRP.IconImage("weapon",  ic("weapon",  "weapon_pistol.png"))         
MRP.IconImage("melee",   ic("melee",   "weapon_knife.png"))          
MRP.IconImage("grenade", ic("grenade", "weapon_grenade_lever.png"))  
MRP.IconImage("medkit",  ic("medkit",  "medkit_case.png"))           
MRP.IconImage("tool",    ic("tool",    "tool_spanner.png"))          
MRP.IconImage("key",     ic("key",     "key_fob.png"))               

 
MRP.IconImage("keyboard", ic("keyboard", file.Exists("materials/modernlyrp/icons/keyboard_keys.png", "GAME")
	and "keyboard_keys.png" or "key_fob.png"))
MRP.IconImage("bag",     ic("bag",     "bag_case.png"))              

 
 
MRP.IconImage("gold", ic("gold", file.Exists("materials/modernlyrp/icons/gold_ingots.png", "GAME")
	and "gold_ingots.png" or "wallet_solid.png"))
MRP.IconImage("vip", ic("vip", file.Exists("materials/modernlyrp/icons/vip_crown.png", "GAME")
	and "vip_crown.png" or "star.png"))
MRP.IconImage("fist",    ic("fist",    "hand_fist_side.png"))        

 
MRP.IconImage("printer", ic("printer", "printer.png"))               
MRP.IconImage("phone",   ic("phone",   "phone_solid.png"))           
MRP.IconImage("image",   ic("image",   "image_photo.png"))           
MRP.IconImage("palette", ic("palette", "palette.png"))               
MRP.IconImage("camera",  ic("camera",  "camera_solid.png"))          
MRP.IconImage("like",    ic("like",    "heart_like.png"))            
MRP.IconImage("fil",     "fil_logo.png")                             

 
 
 
MRP.IconImage("inventory", ic("inventory", "bag_case.png"))          
MRP.IconImage("combat",    ic("combat",    "hand_fist_side.png"))    
MRP.IconImage("mobile",    ic("mobile",    "phone_solid.png"))       






local chevron = ic("chevron", "chevronright.png")
local arrow = ic("arrow", "arrowup_solid.png")

MRP.IconImage("chevronright", chevron)
MRP.IconImage("chevronup",    chevron,  90)
MRP.IconImage("chevronleft",  chevron, 180)
MRP.IconImage("chevrondown",  chevron, -90)

MRP.IconImage("arrowup",    arrow)
MRP.IconImage("arrowleft",  arrow,  90)
MRP.IconImage("arrowdown",  arrow, 180)
MRP.IconImage("arrowright", arrow, -90)






hook.Add("MRP.ScreenChanged", "MRP.IconImages", function()
	for name in pairs(images) do imageOK[name] = nil end
end)

