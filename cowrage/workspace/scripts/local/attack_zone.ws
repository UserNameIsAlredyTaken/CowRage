// Test: shows the damage zone of attacks. Cows of the squad: always, see CowRageShowZones in cow_squad.ws.
// A bandit with a sword: console command banditzone
//
// Yellow = the attack event is running, there is no damage yet, Geralt is outside of the zone.
// Red    = the same, but Geralt is in the zone: he is hit if he stays there until the end of the event.
// White  = the zone at the moment of the hit, stays where it was for a second.

@addField(CNewNPC)
var cowRageZoneShown : bool;			// this npc draws its zone

@addField(CNewNPC)
var cowRageZoneActive : bool;			// the attack event is running

@addField(CNewNPC)
var cowRageZoneHit : bool;				// Geralt is in the zone

@addField(CNewNPC)
var cowRageZoneName : name;

@addField(CNewNPC)
var cowRageZonePos : Vector;

@addField(CNewNPC)
var cowRageZoneHeading : float;

@addField(CNewNPC)
var cowRageZoneEnd : float;				// when the white zone disappears

exec function banditzone()
{
	var template : CEntityTemplate;
	var bandit   : CNewNPC;
	var pos      : Vector;
	var safePos  : Vector;
	var rot      : EulerAngles;

	template = (CEntityTemplate)LoadResource( "living_world\enemy_templates\novigrad_bandit_sword.w2ent", true );
	if ( !template )
	{
		theGame.GetGuiManager().ShowNotification( "bandit template not found" );
		return;
	}

	pos = thePlayer.GetWorldPosition() + VecFromHeading( thePlayer.GetHeading() ) * 5.0f;
	if ( theGame.GetWorld().NavigationFindSafeSpot( pos, 0.5f, 5.0f, safePos ) )
		pos = safePos;
	rot = thePlayer.GetWorldRotation();
	rot.Yaw += 180.0f;

	bandit = (CNewNPC)theGame.CreateEntity( template, pos, rot );
	if ( !bandit )
	{
		theGame.GetGuiManager().ShowNotification( "bandit was not created" );
		return;
	}

	bandit.SetTemporaryAttitudeGroup( 'hostile_to_player', AGP_Default );
	bandit.CowRageShowZone();
}

@addMethod(CNewNPC)
function CowRageShowZone()
{
	cowRageZoneShown = true;
	EnableVisualDebug( SHOW_AIRanges, true );
	theGame.SetShowFlag( SHOW_AIRanges, true );
}

@wrapMethod(CNewNPC)
function OnVisualDebug( frame : CScriptedRenderFrame, flag : EShowFlags )
{
	wrappedMethod( frame, flag );

	if ( cowRageZoneShown && flag == SHOW_AIRanges )
		CowRageDrawZone( frame );
}

// Called every frame while the show flag is on
@addMethod(CNewNPC)
function CowRageDrawZone( frame : CScriptedRenderFrame )
{
	var data    : CPreAttackEventData;
	var targets : array< CGameplayEntity >;
	var now     : float;

	now = theGame.GetEngineTimeAsSeconds();

	if ( IsAlive() && GetCurrentAttackData( data ) )
	{
		cowRageZoneActive = true;
		cowRageZoneName = data.rangeName;
		cowRageZonePos = GetWorldPosition();
		cowRageZoneHeading = GetHeading();

		// the same question the game asks at the moment of the hit
		GatherEntitiesInAttackRange( targets, data.rangeName );
		cowRageZoneHit = targets.Contains( thePlayer );

		if ( cowRageZoneHit )
			CowRageDrawSector( frame, Color( 255, 0, 0 ), "Geralt is in the zone" );
		else
			CowRageDrawSector( frame, Color( 255, 255, 0 ), "attack" );
		return;
	}

	if ( cowRageZoneActive )
	{
		cowRageZoneActive = false;
		cowRageZoneEnd = now + 1.0f;
	}

	if ( now < cowRageZoneEnd )
	{
		if ( cowRageZoneHit )
			CowRageDrawSector( frame, Color( 255, 255, 255 ), "end of the event: Geralt was in the zone" );
		else
			CowRageDrawSector( frame, Color( 255, 255, 255 ), "end of the event: Geralt was outside" );
	}
}

// Full angle of the zone. Scripts cannot read it from the zone, so it is copied here from the template.
// All sword attacks of this bandit use NarrowSlash160.
function CowRageZoneAngle( zone : name ) : float
{
	if ( zone == 'NarrowSlash160' )
		return 60.0f;
	if ( zone == 'cow_sword' )
		return 60.0f;		// must be the same as rangeAngle of this zone in cow_base.w2ent
	return 0.0f;
}

@addMethod(CNewNPC)
function CowRageDrawSector( frame : CScriptedRenderFrame, color : Color, text : string )
{
	var range  : CAIAttackRange;
	var center : Vector;
	var low    : Vector;
	var high   : Vector;
	var point  : Vector;
	var last   : Vector;
	var up     : Vector;
	var angle  : float;
	var i      : int;

	frame.DrawText( NameToString( cowRageZoneName ) + ": " + text, cowRageZonePos + Vector( 0.0f, 0.0f, 2.2f ), color );

	range = theGame.GetAttackRangeForEntity( this, cowRageZoneName );
	angle = CowRageZoneAngle( cowRageZoneName );
	if ( !range || angle <= 0.0f )
		return;

	// "position" is taken as the middle of the height
	center = cowRageZonePos;
	center.Z += range.position.Z;
	up = Vector( 0.0f, 0.0f, range.height * 0.5f );
	low = center - up;
	high = center + up;
	frame.DrawLine( low, high, color );

	for ( i = 0; i <= 12; i += 1 )
	{
		point = VecFromHeading( cowRageZoneHeading + angle * ( i / 12.0f - 0.5f ) ) * range.rangeMax;
		if ( i > 0 )
		{
			frame.DrawLine( low + last, low + point, color );
			frame.DrawLine( high + last, high + point, color );
		}
		if ( i == 0 || i == 12 )
		{
			frame.DrawLine( low, low + point, color );
			frame.DrawLine( high, high + point, color );
		}
		if ( i == 0 || i == 4 || i == 8 || i == 12 )
			frame.DrawLine( low + point, high + point, color );
		last = point;
	}
}
