-- oink.industries
-- lua source: addons/mrp_glide/lua/entities/mrp_glide_pump/cl_init.lua
include( "shared.lua" )

local NET_MENU = ENT.NetMenu
local NET_BUY = ENT.NetBuy
local NET_NOZZLE = ENT.NetNozzle

 
 
 
 
 
 
 
 
 
 
 
 
function ENT:Initialize()
	MRP.World.Attach( self, {
		title = self.PrintName,
		icon = self.Icon,

		 
		 
		offset = 8,

		update = function( plate, ent )
			local Fuel = MRP_Glide and MRP_Glide.Fuel
			if not Fuel then return end

			local credit = ent:GetCredit()
			local holder = ent:GetHolder()

			 
			 
			if IsValid( holder ) then
				plate.subtitle = holder == LocalPlayer()
					and ent.Words.plate_mine or "Occupée"
				plate.tone = "warning"
			else
				plate.subtitle = ent.Words.plate_free
				plate.tone = "default"
			end

			 
			 
			 
			 
			plate.progress = math.Clamp( credit / ent:MaxCredit(), 0, 1 )
		end,
	} )
end

function ENT:OnRemove()
	MRP.World.Detach( self )
end

 
 
 

 
 
 
 
 
 
local function openMenu( pump )
	if not IsValid( pump ) then return end
	if IsValid( MRP_Glide.PumpMenu ) then MRP_Glide.PumpMenu:Remove() end

	local Fuel = MRP_Glide.Fuel
	local ply = LocalPlayer()

	local unit = pump:Unit()
	local function money( v )
		return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney( v ) or ( v .. " $" )
	end

	local frame = vgui.Create( "MRPFrame" )
	frame:SetTitle( pump.PrintName )
	frame:SetSubtitle( ( "%s le %s" ):format( money( pump:UnitPrice() ), pump.Electric and "kWh" or "litre" ) )

	 
	 
	local subtitle
	frame:SetResponsiveSize( 0.30, 0.42, 420, 340, 560, 460 )
	frame:Open()

	MRP_Glide.PumpMenu = frame

	 
	 
	local credit = vgui.Create( "MRPLabel", frame.Body )
	credit:Dock( TOP )
	credit:SetRole( "H3" )

	 
	 
	 
	 
	local buy = vgui.Create( "MRPButton", frame.Body )
	buy:Dock( BOTTOM )
	buy:SetLabel( "Payer" )
	buy:SetFullWidth( true )

	local take = vgui.Create( "MRPButton", frame.Body )
	take:Dock( BOTTOM )
	take:DockMargin( 0, 0, 0, MRP.S( MRP.Space.SM ) )
	take:SetVariant( "secondary" )
	take:SetFullWidth( true )
	take:SetLabel( pump.Words.grab )

	 
	 
	local J = MRP_Glide.Jerrycan
	local carries = J and not pump.Electric and ply:HasWeapon( J.Class )

	local function canHint()
		local can = ply:GetWeapon( J.Class )
		if not ( IsValid( can ) and can.GetLitres ) then return "" end

		return ( "Jerrycan : %.0f / %.0f L. En main, vise la pompe et maintiens le clic." ):format(
			can:GetLitres(), can:Capacity() )
	end

	 
	 
	local hint
	if isfunction( pump.MenuHint ) or carries then
		hint = vgui.Create( "MRPLabel", frame.Body )
		hint:Dock( BOTTOM )
		hint:DockMargin( 0, 0, 0, MRP.S( MRP.Space.SM ) )
		hint:SetRole( "Body" )
		hint:SetContentAlignment( 5 )
	end

	local price = vgui.Create( "MRPLabel", frame.Body )
	price:Dock( BOTTOM )
	price:DockMargin( 0, 0, 0, MRP.S( MRP.Space.MD ) )
	price:SetRole( "H3" )
	price:SetContentAlignment( 5 )

	local slider = vgui.Create( "MRPSlider", frame.Body )
	slider:Dock( TOP )
	slider:DockMargin( 0, MRP.S( MRP.Space.LG ), 0, 0 )
	slider:SetLabel( pump.Words.slider )
	slider:SetMin( 0 )
	slider:SetDecimals( 0 )
	slider:SetSuffix( " " .. unit )

	 
	 
	 
	local function refresh()
		if not IsValid( pump ) then frame:Close() return end

		 
		 
		local veh = pump:NearestVehicle()
		local mult = IsValid( veh ) and Fuel.MultOf( veh ) or 1
		local forCan = carries and not IsValid( veh )

		local have = pump:GetCredit() / mult
		local room = math.max( pump:MaxCredit() - have, 0 )
		local cash = ( isfunction( ply.getDarkRPVar ) and ( ply:getDarkRPVar( "money" ) or 0 ) or 0 )
			+ math.max( 0, istable( MRP_Bank ) and tonumber( MRP_Bank.MyBalance ) or 0 )    
		local max = ( IsValid( veh ) or forCan ) and math.floor( math.min( room, Fuel.Affordable( cash, pump.Electric, mult ),
			pump:MaxPurchase() ) ) or 0

		local sub = IsValid( veh )
			and ( "%s le %s pour %s" ):format( money( math.Round( pump:UnitPrice( veh ) ) ),
				pump.Electric and "kWh" or "litre", veh.PrintName or "ce véhicule" )
			or forCan and ( "%s le litre pour ton jerrycan" ):format( money( math.Round( pump:UnitPrice() ) ) )
			or ( "Dès %s le %s" ):format( money( pump:UnitPrice() ), pump.Electric and "kWh" or "litre" )

		if sub ~= subtitle then subtitle = sub frame:SetSubtitle( sub ) end

		credit:SetText( ( "%.0f %s en réserve" ):format( have, unit ) )
		slider:SetMax( max )

		if slider:GetValue() > max then slider:SetValue( max, true ) end

		local litres = math.floor( slider:GetValue() )
		price:SetText( litres > 0
			and ( "%d %s pour %s" ):format( litres, unit, money( math.ceil( Fuel.Price( litres, pump.Electric, mult ) ) ) )
			or ( not ( IsValid( veh ) or forCan ) and "Gare ton véhicule à côté" or ( max > 0 and "Choisis un volume" or "Rien à acheter ici" ) ) )

		if hint then
			hint:SetText( ( isfunction( pump.MenuHint ) and pump:MenuHint( have + litres ) ) or ( carries and canHint() ) or "" )
		end

		buy:SetEnabled( litres > 0 )
		take:SetLabel( IsValid( pump:GetHolder() ) and pump:GetHolder() == ply
			and pump.Words.hang or pump.Words.grab )
	end

	slider.OnValueChanged = refresh
	frame.Body.Think = refresh
	refresh()

	 
	 
	 
	 
	 
	local gap = MRP.S( MRP.Space.XL )
	local needed = frame:HeaderHeight() + frame:BodyPadding() * 2
		+ credit:GetTall()
		+ MRP.S( MRP.Space.LG ) + slider:GetTall()
		+ gap
		+ price:GetTall() + MRP.S( MRP.Space.MD )
		+ ( hint and ( hint:GetTall() + MRP.S( MRP.Space.SM ) ) or 0 )
		+ take:GetTall() + MRP.S( MRP.Space.SM )
		+ buy:GetTall()

	if frame:GetTall() < needed then
		frame:SetTall( math.ceil( needed ) )
		frame:Center()
	end

	function buy:DoClick()
		local litres = math.floor( slider:GetValue() )
		if litres < 1 then return end

		net.Start( NET_BUY )
			net.WriteEntity( pump )
			net.WriteUInt( litres, 16 )
		net.SendToServer()

		slider:SetValue( 0, true )
	end

	function take:DoClick()
		net.Start( NET_NOZZLE )
			net.WriteEntity( pump )
		net.SendToServer()

		frame:Close()
	end
end

net.Receive( NET_MENU, function()
	openMenu( net.ReadEntity() )
end )

 
 
 
 
 
 
 
 
 
 
local HOSE = Material( "cable/cable2" )

function ENT:Draw()
	self:DrawModel()

	local holder = self:GetHolder()
	if not IsValid( holder ) then return end

	 
	 
	 
	 
	 
	 
	local to

	local wep = holder.GetActiveWeapon and holder:GetActiveWeapon()
	if IsValid( wep ) and isfunction( wep.HoseInlet ) then to = wep:HoseInlet() end

	if not to then
		to = holder:GetPos() + Vector( 0, 0, 40 )

		local hand = holder.LookupAttachment and holder:LookupAttachment( "anim_attachment_RH" )
		if hand and hand > 0 then
			local att = holder:GetAttachment( hand )
			if att then to = att.Pos end
		end
	end

	local from = self:HosePos( to )

	 
	 
	 
	 
	 
	 
	local mid = ( from + to ) * 0.5
	mid.z = mid.z - math.min( from:Distance( to ) * 0.22, 45 )

	render.SetMaterial( HOSE )

	local steps = 12
	local prev = from

	for i = 1, steps do
		local t = i / steps

		 
		 
		local a = LerpVector( t, from, mid )
		local b = LerpVector( t, mid, to )
		local point = LerpVector( t, a, b )

		render.DrawBeam( prev, point, self.HoseWidth, 0, 1, color_white )
		prev = point
	end
end

