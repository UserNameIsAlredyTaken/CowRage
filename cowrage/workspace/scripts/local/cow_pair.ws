// The attack of two cows: they run to a free place, stand face to face, one spins the other and throws it at Geralt.
// How they stand and when the second one is thrown is read from the animation by Animations/export_path.py,
// see CowRagePairInfo. The cows themselves are moved by the squad tree, see HoldPoint and PlayPair.

// Events of the animation, they work from either of the two cows. Kept in the flying one.
@addField(CNewNPC)
var cowRagePairThrown : bool;			// 'pair_fly_start': from here it flies to the place where Geralt is at this moment

@addField(CNewNPC)
var cowRagePairFallen : bool;			// 'pair_fall': it has hit the ground

@addField(CNewNPC)
var cowRagePairPlaying : bool;			// the animation is running

@addField(CNewNPC)
var cowRagePairLying : bool;			// it lies after the fall, a death now begins with the last pose

// The colliders of the flying cow: 0 = do not hit, 1 = inside of a 'pair_touch' event, 2 = this event has already hit
@addField(CNewNPC)
var cowRagePairTouch : int;

// While this event lasts, the flying cow hits Geralt with its colliders, one time in each event.
// Its type is CExtAnimDurationEvent or CPreAttackEvent, only the first one comes here, see OnPreAttackEvent.
@addMethod(CNewNPC)
event OnAnimEvent_CowRagePairTouch( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	CowRagePairTouchEvent( animEventType );
}

@addMethod(CNewNPC)
function CowRagePairTouchEvent( animEventType : EAnimationEventType )
{
	if ( cowRagePairPlaying )
		cowRageSquad.GetPair().TakeTouch( animEventType );
}

@addMethod(CNewNPC)
event OnAnimEvent_CowRagePairThrow( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( cowRagePairPlaying )
		cowRageSquad.GetPair().TakeEvent( false );
}

@addMethod(CNewNPC)
event OnAnimEvent_CowRagePairFall( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( cowRagePairPlaying )
		cowRageSquad.GetPair().TakeEvent( true );
}

// Where the cow must stand and look to be under its own body: in this animation the body goes away from the cow.
// False = the bones are not found or the body is upright, then only the place is right.
@addMethod(CNewNPC)
function CowRageBodyPlace( out place : Vector, out heading : float ) : bool
{
	var pelvis  : int;
	var spine   : int;
	var pos     : Vector;
	var dir     : Vector;

	place = GetWorldPosition();
	heading = GetHeading();
	pelvis = GetBoneIndex( 'pelvis' );
	spine = GetBoneIndex( 'spine1' );
	if ( pelvis < 0 || spine < 0 )
		return false;

	pos = GetBoneWorldPositionByIndex( pelvis );
	dir = GetBoneWorldPositionByIndex( spine ) - pos;
	dir.Z = 0.0f;
	if ( VecLength( dir ) > 0.05f )
		heading = VecHeading( dir );

	// the pelvis of a standing cow is 0.46 m behind its point
	pos += VecFromHeading( heading ) * 0.46f;
	place.X = pos.X;
	place.Y = pos.Y;
	CowRageOnGround( place );
	return VecLength( dir ) > 0.05f;
}

// ---------------------------------------------------------------- dust and shake

// Chosen by the console commands, 0 = as in the config file; lasts until the game is stopped
@addField(CR4Player)
var cowRageDust : int;

@addField(CR4Player)
var cowRageShake : int;

@addField(CR4Player)
var cowRageShakePower : float;

function CowRageDustCount() : int { return 11; }
function CowRageShakeCount() : int { return 4; }

// All of them are effects of the game: the file and the name of the effect in it
function CowRageDustFile( number : int, out effect : name ) : string
{
	switch ( number )
	{
		case 1 :	effect = 'dust';	return "fx\cutscenes\novigrad\cs305_convoy_in_ambush\falling_tree_dust.w2ent";
		case 2 :	effect = 'dust';	return "fx\cutscenes\novigrad\cs305_convoy_in_ambush\falling_man_dust.w2ent";
		case 3 :	effect = 'dust';	return "fx\cutscenes\novigrad\cs305_convoy_in_ambush\dust_and_leaves.w2ent";
		case 4 :	effect = 'fall';	return "dlc\bob\data\fx\quest\q701\q701_21_sharley_fall.w2ent";
		case 5 :	effect = 'quick_sand_hit';	return "dlc\ep1\data\gameplay\abilities\mage\quick_sand_hit.w2ent";
		case 6 :	effect = 'impact';	return "dlc\bob\data\fx\monsters\dettlaff\dettlaff_monster_ground.w2ent";
		case 7 :	effect = 'spawn';	return "fx\quest\q310\spawn_golem\spawn_golem.w2ent";
		case 8 :	effect = 'dust';	return "dlc\ep1\data\fx\quest\q601\q601_02b\q601_02b_statue_dust.w2ent";
		case 9 :	effect = 'dust';	return "dlc\ep1\data\fx\quest\q603\03_hostage_situation\q603_03_pushed_dust.w2ent";
		case 10 :	effect = 'dust';	return "fx\quest\sq201\sq201_dust\sq201_dust.w2ent";
		case 11 :	effect = 'dust';	return "fx\quest\q402\dopey\q401_dust.w2ent";
	}
	return "";
}

// Shakes of the combat camera
function CowRageShakeName( number : int ) : name
{
	switch ( number )
	{
		case 1 :	return 'camera_shake_hit_lvl3_1';
		case 2 :	return 'camera_shake_hit_lvl1_1';
		case 3 :	return 'camera_shake_loop_lvl1_1';
		case 4 :	return 'camera_shake_loop_lvl1_5';
	}
	return '';
}

function CowRageDustNow() : int
{
	if ( thePlayer.cowRageDust > 0 )
		return thePlayer.cowRageDust;
	return Clamp( CowRagePairDust(), 1, CowRageDustCount() );
}

function CowRageShakeNow() : int
{
	if ( thePlayer.cowRageShake > 0 )
		return thePlayer.cowRageShake;
	return Clamp( CowRagePairShakeAnim(), 1, CowRageShakeCount() );
}

function CowRageShakePowerNow() : float
{
	if ( thePlayer.cowRageShakePower > 0.0f )
		return thePlayer.cowRageShakePower;
	return CowRagePairShake();
}

function CowRagePlayDust( place : Vector )
{
	CowRagePlayDustNumber( place, CowRageDustNow() );
}

function CowRagePlayDustNumber( place : Vector, number : int )
{
	var template : CEntityTemplate;
	var dust     : CEntity;
	var file     : string;
	var effect   : name;

	file = CowRageDustFile( number, effect );
	template = (CEntityTemplate)LoadResource( file, true );
	if ( template )
		dust = theGame.CreateEntity( template, place );
	if ( !dust )
	{
		LogChannel( 'CowRage', "dust is not found: " + file );
		return;
	}
	if ( !dust.PlayEffect( effect ) )
		LogChannel( 'CowRage', "no effect " + effect + " in " + file );
	dust.DestroyAfter( 8.0f );
}

// Weaker far from the place, nothing at 30 m, as the shakes of the monsters
function CowRagePlayShake( place : Vector )
{
	if ( CowRageShakePowerNow() > 0.0f )
		GCameraShake( CowRageShakePowerNow(), true, place, 30.0f, false, CowRageShakeName( CowRageShakeNow() ) );
}

// 4 m in front of Geralt
function CowRageTestPlace() : Vector
{
	var place : Vector;

	place = thePlayer.GetWorldPosition() + VecFromHeading( thePlayer.GetHeading() ) * 4.0f;
	CowRageOnGround( place );
	return place;
}

// Shows the dust with this number and leaves it for the attack. Without a number: the next one.
exec function cowdust( optional number : int )
{
	var geralt : CR4Player;
	var effect : name;
	var file   : string;

	geralt = thePlayer;
	if ( number <= 0 )
	{
		number = 1;
		if ( geralt.cowRageDust > 0 )
			number = geralt.cowRageDust % CowRageDustCount() + 1;
	}
	geralt.cowRageDust = Clamp( number, 1, CowRageDustCount() );
	CowRagePlayDust( CowRageTestPlace() );
	file = CowRageDustFile( geralt.cowRageDust, effect );
	theGame.GetGuiManager().ShowNotification( "dust " + geralt.cowRageDust + " of " + CowRageDustCount() + ": " + file );
	LogChannel( 'CowRage', "dust " + geralt.cowRageDust + ": " + file );
}

// The same for the shake of the camera. The second number is the strength, up to 1.
exec function cowshake( optional number : int, optional power : float )
{
	var geralt : CR4Player;

	geralt = thePlayer;
	if ( number <= 0 )
	{
		number = 1;
		if ( geralt.cowRageShake > 0 )
			number = geralt.cowRageShake % CowRageShakeCount() + 1;
	}
	geralt.cowRageShake = Clamp( number, 1, CowRageShakeCount() );
	if ( power > 0.0f )
		geralt.cowRageShakePower = MinF( 1.0f, power );
	CowRagePlayShake( thePlayer.GetWorldPosition() );
	theGame.GetGuiManager().ShowNotification( "shake " + geralt.cowRageShake + " of " + CowRageShakeCount() + ": " + CowRageShakeName( geralt.cowRageShake )
		+ ", strength " + CowRageShakePowerNow() );
}

// The chosen dust and shake together, as in the attack
exec function cowfall()
{
	CowRagePlayDust( CowRageTestPlace() );
	CowRagePlayShake( CowRageTestPlace() );
	theGame.GetGuiManager().ShowNotification( "dust " + CowRageDustNow() + ", shake " + CowRageShakeNow() + ", strength " + CowRageShakePowerNow() );
}

// ---------------------------------------------------------------- zone of the fall

@addField(CNewNPC)
var cowRageFallState : int;				// 0 = no zone, 1 = the cow is flying there, 2 = it has fallen

@addField(CNewNPC)
var cowRageFallPlace : Vector;

@addField(CNewNPC)
var cowRageFallHit : bool;				// Geralt was in the zone at the moment of the fall

@addField(CNewNPC)
var cowRageFallEnd : float;				// when the white zone disappears

// The question of the damage, the zone on the screen asks the same
function CowRageInFall( place : Vector ) : bool
{
	var geralt : Vector;

	geralt = thePlayer.GetWorldPosition();
	return VecDistance2D( geralt, place ) <= CowRagePairRadius() && AbsF( geralt.Z - place.Z ) < 2.5f;
}

// The same colors as the other zones, see attack_zone.ws
@addMethod(CNewNPC)
function CowRageDrawFall( frame : CScriptedRenderFrame )
{
	if ( cowRageFallState == 1 )
	{
		if ( CowRageInFall( cowRageFallPlace ) )
			CowRageDrawCircle( frame, Color( 255, 0, 0 ), "fall: Geralt is in the zone" );
		else
			CowRageDrawCircle( frame, Color( 255, 255, 0 ), "fall" );
	}
	else if ( cowRageFallState == 2 )
	{
		if ( theGame.GetEngineTimeAsSeconds() >= cowRageFallEnd )
			cowRageFallState = 0;
		else if ( cowRageFallHit )
			CowRageDrawCircle( frame, Color( 255, 255, 255 ), "fall: Geralt was in the zone" );
		else
			CowRageDrawCircle( frame, Color( 255, 255, 255 ), "fall: Geralt was outside" );
	}
}

@addMethod(CNewNPC)
function CowRageDrawCircle( frame : CScriptedRenderFrame, color : Color, text : string )
{
	var up    : Vector;
	var point : Vector;
	var last  : Vector;
	var i     : int;

	up = Vector( 0.0f, 0.0f, 2.5f, 0.0f );
	frame.DrawText( text, cowRageFallPlace + up, color );
	for ( i = 0; i <= 24; i += 1 )
	{
		point = cowRageFallPlace + VecFromHeading( 15.0f * i ) * CowRagePairRadius();
		point.Z += 0.1f;		// not under the ground
		if ( i > 0 )
		{
			frame.DrawLine( last, point, color );
			frame.DrawLine( last + up, point + up, color );
		}
		if ( i % 6 == 0 )
			frame.DrawLine( point, point + up, color );
		last = point;
	}
}

// ---------------------------------------------------------------- the pair

class CCowRagePair
{
	private var cows     : array< CNewNPC >;	// 0 = throws, 1 = flies
	private var places   : array< Vector >;
	private var headings : array< float >;
	private var ready    : array< bool >;		// stands at its place
	private var left     : array< bool >;		// has finished its part
	private var active   : bool;
	private var thrown   : bool;			// the second cow is in the air on its own, the first one is not needed any more
	private var startAt  : float;			// both cows begin the animation in the first frame after this time, 0 = not yet
	private var next     : float;			// when the next attack may begin
	private var nextTry  : float;
	private var noPlace  : bool;			// it is already written to the log

	public function Setup( now : float )
	{
		next = now + CowRagePairCooldown();
	}

	public function IsActive() : bool
	{
		return active;
	}

	public function IsDue( now : float ) : bool
	{
		return !active && now >= next && now >= nextTry;
	}

	public function Order()
	{
		next = 0.0f;
		nextTry = 0.0f;
	}

	// 0 = throws, 1 = flies, -1 = does not take part
	public function GetRole( cow : CNewNPC ) : int
	{
		var i : int;

		if ( !active )
			return -1;
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] == cow && !left[i] )
				return i;
		}
		return -1;
	}

	public function GetPlace( role : int ) : Vector
	{
		return places[role];
	}

	public function GetHeading( role : int ) : float
	{
		return headings[role];
	}

	// Looks for the place and gives the parts to the two nearest of the free cows. False = there is no such place now.
	// The place is PairMinDistance..PairMaxDistance away from Geralt, nothing stands closer to it than PairFree,
	// and nothing is on the way from it to Geralt.
	public function Start( free : array< CNewNPC >, now : float ) : bool
	{
		var geralt  : Vector;
		var spot    : Vector;
		var second  : Vector;
		var place   : Vector;
		var pelvis  : Vector;
		var front   : Vector;
		var right   : Vector;
		var aim     : float;
		var t1, t2, t3, t4 : float;
		var heading : float;
		var dist    : float;
		var best    : float;
		var a, b    : int;
		var bestA   : int;
		var bestB   : int;
		var nowA    : int;
		var nowB    : int;
		var near    : float;
		var i, j    : int;

		nextTry = now + 1.0f;
		if ( free.Size() < 2 )
			return false;
		if ( !CowRagePairInfo( CowRagePairThrowAnim(), place, aim, pelvis, t1, t2, t3, t4 ) )
		{
			LogChannel( 'CowRage', "pair: no data for the animation " + CowRagePairThrowAnim() );
			next = now + MaxF( 5.0f, CowRagePairCooldown() );
			return false;
		}

		geralt = thePlayer.GetWorldPosition();
		best = -1.0f;
		for ( i = 0; i < 24; i += 1 )
		{
			for ( j = 0; j < 3; j += 1 )
			{
				dist = CowRagePairMinDistance() + ( CowRagePairMaxDistance() - CowRagePairMinDistance() ) * 0.5f * j;
				spot = geralt + VecFromHeading( 15.0f * i ) * dist;
				if ( !CowRageOnGround( spot ) )
					continue;

				// the first cow is turned so that the throw goes to Geralt
				heading = AngleNormalize( VecHeading( geralt - spot ) - aim );
				front = VecFromHeading( heading );
				right.X = front.Y;
				right.Y = -front.X;
				second = spot + right * place.X + front * place.Y;

				near = -1.0f;
				for ( a = 0; a < free.Size(); a += 1 )
				{
					for ( b = 0; b < free.Size(); b += 1 )
					{
						dist = VecDistance2D( free[a].GetWorldPosition(), spot ) + VecDistance2D( free[b].GetWorldPosition(), second );
						if ( a != b && ( near < 0.0f || dist < near ) )
						{
							near = dist;
							nowA = a;
							nowB = b;
						}
					}
				}

				// the checks of the place are slow, so only a better one is checked
				if ( ( best >= 0.0f && near >= best ) || !IsFree( spot ) || !CanThrow( spot, geralt ) )
					continue;

				best = near;
				bestA = nowA;
				bestB = nowB;
				places.Clear();
				places.PushBack( spot );
				places.PushBack( second );
				headings.Clear();
				headings.PushBack( heading );
				headings.PushBack( AngleNormalize( heading + place.Z ) );
			}
		}

		if ( best < 0.0f )
		{
			if ( !noPlace )
				LogChannel( 'CowRage', "pair: no free place around Geralt, the cows go on with the usual attacks and look again every second" );
			noPlace = true;
			return false;
		}

		noPlace = false;
		cows.Clear();
		cows.PushBack( free[bestA] );
		cows.PushBack( free[bestB] );
		ready.Clear();
		ready.PushBack( false );
		ready.PushBack( false );
		left.Clear();
		left.PushBack( false );
		left.PushBack( false );
		CowRageOnGround( places[1] );
		active = true;
		thrown = false;
		startAt = 0.0f;
		LogChannel( 'CowRage', "pair: cow " + cows[0].cowRageSlot + " throws cow " + cows[1].cowRageSlot + ", the place is "
			+ VecDistance2D( places[0], geralt ) + " m from Geralt" );
		return true;
	}

	private function Groups( terrain : bool ) : array< name >
	{
		var res : array< name >;

		if ( terrain )
			res.PushBack( 'Terrain' );
		res.PushBack( 'Static' );
		res.PushBack( 'Foliage' );
		res.PushBack( 'Destructible' );
		res.PushBack( 'RigidBody' );
		res.PushBack( 'Dangles' );
		res.PushBack( 'Door' );
		res.PushBack( 'Boat' );
		return res;
	}

	// The navmesh shows what stands on the ground, the rays what hangs over it
	private function IsFree( spot : Vector ) : bool
	{
		var world  : CWorld;
		var groups : array< name >;
		var end    : Vector;
		var pos    : Vector;
		var normal : Vector;
		var up     : Vector;
		var i      : int;

		world = theGame.GetWorld();
		if ( !world.NavigationCircleTest( spot, CowRagePairFree() ) )
			return false;

		groups = Groups( false );
		up = Vector( 0.0f, 0.0f, 1.0f, 0.0f );
		if ( world.StaticTrace( spot + up * 0.5f, spot + up * 5.0f, pos, normal, groups ) )
			return false;
		for ( i = 0; i < 8; i += 1 )
		{
			end = spot + VecFromHeading( 45.0f * i ) * CowRagePairFree();
			CowRageOnGround( end );
			if ( world.StaticTrace( spot + up, end + up, pos, normal, groups )
				|| world.StaticTrace( spot + up * 2.5f, end + up * 2.5f, pos, normal, groups ) )
				return false;
		}
		return true;
	}

	private function CanThrow( spot : Vector, geralt : Vector ) : bool
	{
		var pos    : Vector;
		var normal : Vector;

		return !theGame.GetWorld().SweepTest( spot + Vector( 0.0f, 0.0f, 2.5f, 0.0f ), geralt + Vector( 0.0f, 0.0f, 1.5f, 0.0f ), 0.5f, pos, normal, Groups( true ) );
	}

	public function SetReady( role : int, value : bool, now : float )
	{
		ready[role] = value;
		if ( startAt <= 0.0f && ready[0] && ready[1] )
			startAt = now + 0.05f;		// both cows must see it in the same frame
	}

	public function IsTime( now : float ) : bool
	{
		return active && startAt > 0.0f && now >= startAt;
	}

	public function IsStarted() : bool
	{
		return startAt > 0.0f;
	}

	public function TakeEvent( fall : bool )
	{
		if ( !active || !cows[1] )
			return;
		if ( fall )
			cows[1].cowRagePairFallen = true;
		else
			cows[1].cowRagePairThrown = true;
	}

	public function TakeTouch( type : EAnimationEventType )
	{
		var cow : CNewNPC;

		if ( !active || !cows[1] || !cows[1].cowRagePairPlaying )
			return;
		cow = cows[1];
		if ( type == AET_Tick )
			LogChannel( 'CowRage', "the 'pair_touch' event has no length, its type must be CExtAnimDurationEvent or CPreAttackEvent" );
		else if ( type == AET_DurationEnd )
			cow.cowRagePairTouch = 0;
		else if ( cow.cowRagePairTouch == 0 || type == AET_DurationStart )
		{
			cow.cowRagePairTouch = 1;
			cow.CowRageGetColliders().Reset();
			LogChannel( 'CowRage', "pair: 'pair_touch' event, the colliders of cow " + cow.cowRageSlot + " hit" );
		}
	}

	public function SetThrown()
	{
		thrown = true;
	}

	// Called every frame. Before the throw the attack stops if one of the cows is killed or knocked down.
	public function Check( now : float )
	{
		var i : int;

		if ( !active )
			return;

		if ( !thePlayer.IsAlive() && startAt <= 0.0f )
		{
			Cancel( "Geralt is dead", now );
			return;
		}

		for ( i = 0; i < 2; i += 1 )
		{
			if ( left[i] || ( cows[i] && cows[i].IsAlive() && now - cows[i].cowRageLastTick < 1.0f ) )
				continue;
			if ( !thrown )
			{
				Cancel( "one of the cows cannot go on", now );
				return;
			}
			left[i] = true;
		}
		if ( left[0] && left[1] )
			End( now );
	}

	public function Cancel( reason : string, now : float )
	{
		if ( !active )
			return;
		LogChannel( 'CowRage', "pair: stopped, " + reason );
		End( now );
	}

	// The cow has played its part to the end
	public function Leave( cow : CNewNPC, now : float )
	{
		var role : int;

		role = GetRole( cow );
		if ( role < 0 )
			return;
		left[role] = true;
		if ( left[0] && left[1] )
			End( now );
	}

	// The tree of the cow is interrupted
	public function Interrupt( cow : CNewNPC, now : float )
	{
		if ( GetRole( cow ) < 0 )
			return;
		if ( thrown )
			Leave( cow, now );
		else
			Cancel( "cow " + cow.cowRageSlot + " is interrupted", now );
	}

	private function End( now : float )
	{
		active = false;
		next = now + CowRagePairCooldown();
	}
}
