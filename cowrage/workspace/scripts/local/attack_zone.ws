// Test: shows the damage zone of attacks of the squad cows. Console command cowzones turns it on and off,
// ShowZones in the config file is the state at the start of the game.
// A bandit with a sword: console command banditzone
//
// Yellow = the attack event is running, there is no damage yet, Geralt is outside of the zone.
// Red    = the same, but Geralt is in the zone: he is hit if he stays there until the end of the event.
// White  = the zone at the moment of the hit, stays where it was for a second.
//
// Colliders of the mega cow, see CCowRageColliders in cow_tower.ws: console command cowcolliders, ShowColliders in the config file.
// They are drawn on the cows from colliderCows, in the tower and out of it, in the second attack on all three cows.
// Console command cowactive draws them only while they hit.
// Grey = there is no attack now, yellow = they hit, red = this part has touched Geralt.
//
// The counterattack has a sphere on the udder instead of a zone: red = it has touched Geralt, he is hit at that moment.

import class CBoxAttackRange extends CAIAttackRange
{
	import var rangeWidth : float;
}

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

@addField(CNewNPC)
var cowRageZoneSphere : bool;			// the last zone was the sphere on the udder

@addField(CNewNPC)
var cowRageZoneSize : float;			// its radius

@addField(CR4Player)
var cowRageZonesMode : int;				// 0 = as in the config file, 1 = on, 2 = off; lasts until the game is stopped

@addField(CR4Player)
var cowRageCollidersMode : int;			// the same for the colliders, 3 = only while they hit

function CowRageCollidersNow() : bool
{
	if ( thePlayer.cowRageCollidersMode == 0 )
		return CowRageShowColliders();
	return thePlayer.cowRageCollidersMode != 2;
}

// Something of this has to be drawn
function CowRageDrawsNow() : bool
{
	return CowRageZonesNow() || CowRageCollidersNow();
}

// Shows and hides the colliders
exec function cowcolliders()
{
	var geralt : CR4Player;
	var text   : string;

	geralt = thePlayer;
	if ( CowRageCollidersNow() && geralt.cowRageCollidersMode != 3 )
	{
		geralt.cowRageCollidersMode = 2;
		text = "colliders: off";
	}
	else
	{
		geralt.cowRageCollidersMode = 1;
		text = "colliders: on, cows " + CowRageConfig().colliderCows;
	}
	theGame.SetShowFlag( SHOW_AIRanges, CowRageDrawsNow() );
	theGame.GetGuiManager().ShowNotification( text );
	LogChannel( 'CowRage', text );
}

// Shows the colliders only while they hit, the second call hides them
exec function cowactive()
{
	var geralt : CR4Player;
	var text   : string;

	geralt = thePlayer;
	if ( geralt.cowRageCollidersMode == 3 )
	{
		geralt.cowRageCollidersMode = 2;
		text = "active colliders: off";
	}
	else
	{
		geralt.cowRageCollidersMode = 3;
		text = "active colliders: on";
	}
	theGame.SetShowFlag( SHOW_AIRanges, CowRageDrawsNow() );
	theGame.GetGuiManager().ShowNotification( text );
	LogChannel( 'CowRage', text );
}

function CowRageZonesNow() : bool
{
	if ( thePlayer.cowRageZonesMode == 0 )
		return CowRageShowZones();
	return thePlayer.cowRageZonesMode == 1;
}

function CowRageSetZones( enable : bool )
{
	var geralt : CR4Player;

	geralt = thePlayer;
	if ( enable )
		geralt.cowRageZonesMode = 1;
	else
		geralt.cowRageZonesMode = 2;
	theGame.SetShowFlag( SHOW_AIRanges, CowRageDrawsNow() );
}

// Turns the drawing of all zones on and off, the damage does not change
exec function cowzones()
{
	CowRageSetZones( !CowRageZonesNow() );

	if ( CowRageZonesNow() )
		theGame.GetGuiManager().ShowNotification( "attack zones: on" );
	else
		theGame.GetGuiManager().ShowNotification( "attack zones: off" );
}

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
	CowRageSetZones( true );
	bandit.CowRageShowZone();
}

@addMethod(CNewNPC)
function CowRageShowZone()
{
	cowRageZoneShown = true;
	EnableVisualDebug( SHOW_AIRanges, true );
	if ( CowRageDrawsNow() )
		theGame.SetShowFlag( SHOW_AIRanges, true );
}

@wrapMethod(CNewNPC)
function OnVisualDebug( frame : CScriptedRenderFrame, flag : EShowFlags )
{
	wrappedMethod( frame, flag );

	if ( cowRageZoneShown && flag == SHOW_AIRanges && CowRageZonesNow() )
	{
		CowRageDrawFall( frame );
		CowRageDrawZone( frame );
	}
	if ( cowRageZoneShown && flag == SHOW_AIRanges && cowRageSquad && IsAlive() && thePlayer.cowRageCollidersMode == 3 )
	{
		// after the hit they are left till the end of the event
		if ( cowRagePairTouch > 0 || cowRageSquad.GetTower().CanTouch( this )
			|| ( cowRageMegaTouch == 2 && cowRageSquad.GetTower().IsEventAttack() ) )
			CowRageGetColliders().Draw( frame, true );
	}
	else if ( cowRageZoneShown && flag == SHOW_AIRanges && cowRageSquad && IsAlive() && CowRageCollidersNow()
		&& ( CowRageHasColliders() || cowRagePairTouch > 0 || cowRageSquad.GetTower().IsEventAttack() ) )
		CowRageGetColliders().Draw( frame, cowRagePairTouch > 0 || cowRageSquad.GetTower().CanTouch( this )
			|| ( cowRageMegaTouch == 2 && cowRageSquad.GetTower().IsEventAttack() ) );
}

// Called every frame while the show flag is on
@addMethod(CNewNPC)
function CowRageDrawZone( frame : CScriptedRenderFrame )
{
	var data    : CPreAttackEventData;
	var targets : array< CGameplayEntity >;
	var now     : float;

	now = theGame.GetEngineTimeAsSeconds();

	if ( IsAlive() && cowRageSphereOn )
	{
		cowRageZoneActive = true;
		cowRageZoneSphere = true;
		cowRageZoneHit = cowRageSphereHit;
		cowRageZonePos = cowRageSpherePos;
		cowRageZoneSize = cowRageSphereSize;
		if ( cowRageZoneHit )
			CowRageDrawSphere( frame, Color( 255, 0, 0 ), "the udder touched Geralt" );
		else
			CowRageDrawSphere( frame, Color( 255, 255, 0 ), "udder" );
		return;
	}

	if ( IsAlive() && !cowRageSphereReady && GetCurrentAttackData( data ) )
	{
		cowRageZoneSphere = false;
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

	if ( now < cowRageZoneEnd && cowRageZoneSphere )
	{
		if ( cowRageZoneHit )
			CowRageDrawSphere( frame, Color( 255, 255, 255 ), "end of the event: Geralt was touched" );
		else
			CowRageDrawSphere( frame, Color( 255, 255, 255 ), "end of the event: Geralt was not touched" );
	}
	else if ( now < cowRageZoneEnd )
	{
		if ( cowRageZoneHit )
			CowRageDrawSector( frame, Color( 255, 255, 255 ), "end of the event: Geralt was in the zone" );
		else
			CowRageDrawSector( frame, Color( 255, 255, 255 ), "end of the event: Geralt was outside" );
	}
}

// Full angle of the zone. Scripts cannot read it from the zone, so it is copied here from the template.
// All sword attacks of this bandit use NarrowSlash160.
function CowRageAngleOfZone( zone : name ) : float
{
	if ( zone == 'NarrowSlash160' )
		return 60.0f;
	if ( zone == 'cow_sword' )
		return CowRageZoneAngle();
	if ( zone == 'cow_counter' )
		return CowRageCounterZoneAngle();
	return 0.0f;
}

@addMethod(CNewNPC)
function CowRageDrawSphere( frame : CScriptedRenderFrame, color : Color, text : string )
{
	frame.DrawSphere( cowRageZonePos, cowRageZoneSize, color );
	frame.DrawText( text, cowRageZonePos + Vector( 0.0f, 0.0f, cowRageZoneSize + 0.2f ), color );
}

// The box begins at "position" and goes forward for rangeMax, half of the width is on each side,
// half of the height is above and below. All sizes are read from the zone itself.
@addMethod(CNewNPC)
function CowRageDrawBox( frame : CScriptedRenderFrame, color : Color, box : CBoxAttackRange )
{
	var front   : Vector;
	var right   : Vector;
	var up      : Vector;
	var center  : Vector;
	var corners : array< Vector >;
	var i       : int;
	var k       : int;

	front = VecFromHeading( cowRageZoneHeading + box.angleOffset );
	right.X = front.Y;
	right.Y = -front.X;
	up = Vector( 0.0f, 0.0f, box.height * 0.5f );
	center = cowRageZonePos + right * box.position.X + front * box.position.Y;
	center.Z += box.position.Z;
	right = right * ( box.rangeWidth * 0.5f );
	front = front * box.rangeMax;

	corners.PushBack( center - right );
	corners.PushBack( center + right );
	corners.PushBack( center + right + front );
	corners.PushBack( center - right + front );
	for ( i = 0; i < 4; i += 1 )
	{
		k = ( i + 1 ) % 4;
		frame.DrawLine( corners[i] - up, corners[k] - up, color );
		frame.DrawLine( corners[i] + up, corners[k] + up, color );
		frame.DrawLine( corners[i] - up, corners[i] + up, color );
	}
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
	if ( (CBoxAttackRange)range )
	{
		CowRageDrawBox( frame, color, (CBoxAttackRange)range );
		return;
	}
	angle = CowRageAngleOfZone( cowRageZoneName );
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
