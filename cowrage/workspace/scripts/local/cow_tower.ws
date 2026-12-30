// The mega cow: an ability of the squad, used once in MegaCooldown while all three cows are alive.
// The cow with the most health becomes the lower one, all three run to a place MegaGatherDistance away from Geralt, play megacow_start_*
// and sit on each other.
// The mega cow goes after Geralt as one cow, see LeadTower in cow_squad.ws, attacks MegaAttackCount times with MegaAttackPause
// between the attacks and falls apart with megacow_finish_*. When the lower cow is killed, it falls apart with megacow_finish_death_*:
// then the upper ones lose MegaFallDamage.
// Each animation is made of three, one for each cow, see tower_cows in Animations/export_path.py. All of them are counted
// from the place of the lower cow, so for the game the three cows stand in one point, look in one direction and begin
// their animations in the same frame. The lower cow walks, the other two are attached to it.

// Place in the mega cow: 0 = the lower one, 1 = the middle one, 2 = the upper one. Outside of it nothing depends on this.
@addField(CNewNPC)
var cowRageTowerRole : int;

// Stands at its place and waits for the others or is already in the tower
@addField(CNewNPC)
var cowRageTowerReady : bool;

// The hit that is counted now is made by a collider, its damage is ColliderDamage. An attack event has SwordDamage.
@addField(CNewNPC)
var cowRageColliderHit : bool;

@addField(CNewNPC)
var cowRageColliderDamage : float;		// of this hit, part of the health of Geralt

// The second attack: 0 = this cow does not hit, 1 = inside of its 'mega_touch' event, 2 = the hit of this event is already made
@addField(CNewNPC)
var cowRageMegaTouch : int;

// From the 'mega_touch' event, if it is CPreAttackEvent, see OnPreAttackEvent
@addField(CNewNPC)
var cowRageMegaAttack : name;

@addField(CNewNPC)
var cowRageMegaParry : bool;

// Event of megacow_attack_2_*: while it lasts, the colliders of this cow hit. The events of the cows that go at the same
// time are one blow: Geralt is hit one time, by the cow that touches him first.
// Its type is CPreAttackEvent or CExtAnimDurationEvent, only the second one comes here.
@addMethod(CNewNPC)
event OnAnimEvent_CowRageMegaTouch( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	CowRageMegaTouchEvent( animEventType );
}

@addMethod(CNewNPC)
function CowRageMegaTouchEvent( animEventType : EAnimationEventType )
{
	if ( !cowRageTowerReady )
		return;
	if ( animEventType == AET_Tick )
	{
		LogChannel( 'CowRage', "the 'mega_touch' event has no length, its type must be CPreAttackEvent or CExtAnimDurationEvent" );
		return;
	}

	if ( animEventType == AET_DurationEnd )
		cowRageMegaTouch = 0;
	else if ( cowRageMegaTouch == 0 || animEventType == AET_DurationStart )
	{
		cowRageMegaTouch = 1;
		if ( cowRageSquad.GetTower().HasJustHit() )
			cowRageMegaTouch = 2;
		LogChannel( 'CowRage', "mega cow: 'mega_touch' event of cow " + ( cowRageTowerRole + 1 ) );
		CowRageGetColliders().Reset();
	}
}

@addField(CNewNPC)
var cowRageMegaTurn : bool;				// inside of its 'mega_turn' event

// Event of megacow_attack_2_*: the mega cow turns to Geralt only while it lasts in one of the cows.
// Its type is CExtAnimDurationEvent or CPreAttackEvent, only the first one comes here.
@addMethod(CNewNPC)
event OnAnimEvent_CowRageMegaTurn( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	CowRageMegaTurnEvent( animEventType );
}

@addMethod(CNewNPC)
function CowRageMegaTurnEvent( animEventType : EAnimationEventType )
{
	if ( !cowRageTowerReady )
		return;
	if ( animEventType == AET_Tick )
	{
		LogChannel( 'CowRage', "the 'mega_turn' event has no length, its type must be CExtAnimDurationEvent" );
		return;
	}
	if ( animEventType == AET_DurationStart )
		LogChannel( 'CowRage', "mega cow: 'mega_turn' event of cow " + ( cowRageTowerRole + 1 ) );
	cowRageMegaTurn = animEventType != AET_DurationEnd;
}

// Event of megacow_attack_2_*: dust and shake under the body of this cow
@addMethod(CNewNPC)
event OnAnimEvent_CowRageMegaFall( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( cowRageTowerReady && animEventType != AET_Duration && animEventType != AET_DurationEnd )
		cowRageSquad.GetTower().Fall( this );
}

@addField(CNewNPC)
var cowRageTowerHurt : bool;			// its 'mega_damage' event has come

@addField(CNewNPC)
var cowRageTowerLying : bool;			// killed by the fall: the body stays in the pose of that moment

@addField(CNewNPC)
var cowRageTowerBody : bool;			// killed as the lower one: the body goes to this place when its animation ends

@addField(CNewNPC)
var cowRageTowerBodyPlace : Vector;

// Event of megacow_finish_death_2 and _3: the cow has hit the ground and loses MegaFallDamage.
// If it dies, it stays in the pose of this moment, see CowRagePlayDeath.
@addMethod(CNewNPC)
event OnAnimEvent_CowRageMegaDamage( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	var health : float;

	if ( animEventType == AET_Duration || animEventType == AET_DurationEnd || cowRageTowerHurt || !IsAlive()
		|| !cowRageSquad.GetTower().IsFalling( this ) )
		return false;

	cowRageTowerHurt = true;
	health = GetStat( BCS_Vitality );
	LogChannel( 'CowRage', "mega cow: 'mega_damage' event of cow " + ( cowRageTowerRole + 1 ) + " at " + cowRageSquad.GetTower().GetFinishTime()
		+ " s, health " + health + ", the fall takes " + CowRageMegaFallDamage() );
	if ( CowRageMegaFallDamage() <= 0.0f )
		return false;
	if ( health <= CowRageMegaFallDamage() )
	{
		cowRageTowerLying = true;
		Kill( 'CowRage', true, thePlayer );
	}
	else
		ForceSetStat( BCS_Vitality, health - CowRageMegaFallDamage() );
}

// The body of the lower cow has no tree any more, so it moves the tower itself until the last animation ends
@addMethod(CNewNPC)
timer function CowRageTowerBodyTimer( delta : float, id : int )
{
	if ( cowRageSquad.GetTower().IsFinishing() )
		cowRageSquad.GetTower().Update( this, theGame.GetEngineTimeAsSeconds(), delta );
	else
		RemoveTimer( 'CowRageTowerBodyTimer' );
}

// The next animations of a body begin with the last pose of the usual death animation. There the pelvis is 1.162 m behind the point
// of the cow and the head looks back. So the body is put where this pose lies in the same place.
@addMethod(CNewNPC)
function CowRageLieAsKilled()
{
	var pelvis : int;
	var spine  : int;
	var place  : Vector;
	var pos    : Vector;
	var dir    : Vector;
	var turn   : EulerAngles;

	if ( !cowRageTowerLying )
		return;
	cowRageTowerLying = false;
	pelvis = GetBoneIndex( 'pelvis' );
	spine = GetBoneIndex( 'spine3' );
	if ( pelvis >= 0 && spine >= 0 )
	{
		pos = GetBoneWorldPositionByIndex( pelvis );
		dir = pos - GetBoneWorldPositionByIndex( spine );
		dir.Z = 0.0f;
		turn = GetWorldRotation();
		if ( VecLength( dir ) > 0.05f )
			turn.Yaw = VecHeading( dir );
		place = pos + VecFromHeading( turn.Yaw ) * 1.162f;
		pos = GetWorldPosition();
		place.Z = pos.Z;
		CowRageOnGround( place );
		TeleportWithRotation( place, turn );
	}
	CowRageHoldPose( CowRageDeathAnim(), MaxF( 0.0f, CowRageDeathTime() - 0.02f ) );
}

// The lower cow has been killed, but megacow_finish_death_* is not played: the upper cows get on the ground at once, see Break.
// It is not done at once: the death of the lower cow is still being counted then.
@addMethod(CNewNPC)
timer function CowRageTowerFallTimer( delta : float, id : int )
{
	var health : float;

	if ( !IsAlive() )
		return;
	health = GetStat( BCS_Vitality );
	LogChannel( 'CowRage', "cow " + cowRageSlot + ": health before the fall " + health + ", the fall takes " + CowRageMegaFallDamage() );
	if ( CowRageMegaFallDamage() <= 0.0f )
		return;
	if ( health <= CowRageMegaFallDamage() )
		Kill( 'CowRage', true, thePlayer );
	else
		ForceSetStat( BCS_Vitality, health - CowRageMegaFallDamage() );
}

// The mega cow without waiting for MegaCooldown
exec function megacow()
{
	var cows : array< CNewNPC >;
	var i    : int;
	var text : string;

	text = "mega cow: hit a cow first";
	theGame.GetNPCsByTag( 'cow', cows );
	for ( i = 0; i < cows.Size(); i += 1 )
	{
		if ( cows[i].cowRageSquad && cows[i].IsAlive() )
		{
			text = cows[i].cowRageSquad.GetTower().Order();
			break;
		}
	}
	theGame.GetGuiManager().ShowNotification( text );
	LogChannel( 'CowRage', text );
}

// "step": 0 = forward, 1 = right, 2 = back, 3 = left, the same numbers as in StartStep
function CowRageTowerAnim( slot : int, step : int ) : name
{
	switch ( step * 3 + slot )
	{
		case 0 :	return 'megacow_walk_f_1';
		case 1 :	return 'megacow_walk_f_2';
		case 2 :	return 'megacow_walk_f_3';
		case 3 :	return 'megacow_walk_r_1';
		case 4 :	return 'megacow_walk_r_2';
		case 5 :	return 'megacow_walk_r_3';
		case 6 :	return 'megacow_walk_b_1';
		case 7 :	return 'megacow_walk_b_2';
		case 8 :	return 'megacow_walk_b_3';
		case 9 :	return 'megacow_walk_l_1';
		case 10 :	return 'megacow_walk_l_2';
		case 11 :	return 'megacow_walk_l_3';
		default :	return '';
	}
	return '';
}

// attack: 0 = megacow_attack_1, 1 = megacow_attack_2
function CowRageTowerAttackAnim( attack : int, slot : int ) : name
{
	switch ( attack * 3 + slot )
	{
		case 0 :	return 'megacow_attack_1_1';
		case 1 :	return 'megacow_attack_1_2';
		case 2 :	return 'megacow_attack_1_3';
		case 3 :	return 'megacow_attack_2_1';
		case 4 :	return 'megacow_attack_2_2';
		case 5 :	return 'megacow_attack_2_3';
		default :	return '';
	}
	return '';
}

function CowRageTowerStartAnim( role : int ) : name
{
	switch ( role )
	{
		case 0 :	return 'megacow_start_1';
		case 1 :	return 'megacow_start_2';
		case 2 :	return 'megacow_start_3';
		default :	return '';
	}
	return '';
}

// kind: 1 = the time of the mega cow is over, 2 = the lower cow is killed
function CowRageTowerFinishAnim( kind : int, role : int ) : name
{
	switch ( ( kind - 1 ) * 3 + role )
	{
		case 0 :	return 'megacow_finish_1';
		case 1 :	return 'megacow_finish_2';
		case 2 :	return 'megacow_finish_3';
		case 3 :	return 'megacow_finish_death_1';
		case 4 :	return 'megacow_finish_death_2';
		case 5 :	return 'megacow_finish_death_3';
		default :	return '';
	}
	return '';
}

// When the body of an upper cow goes down in the animation: X = from, Y = to, seconds. In this time the cow gets to the height of
// the ground under its last place. Measured in Megacow_finish.blend and Megacow_finish_death.blend, matters only on a slope.
function CowRageTowerFallTime( kind : int, role : int ) : Vector
{
	if ( kind == 2 )
		return Vector( 1.4f, 1.7f, 0.0f, 0.0f );
	if ( role == 1 )
		return Vector( 1.0f, 1.6f, 0.0f, 0.0f );
	return Vector( 0.3f, 0.7f, 0.0f, 0.0f );
}

// Only if megacow_start_2 and _3 have no own ways in cow_paths.ws, see own_way in export_path.py: then all of the animation is
// counted from the lower cow. Where the upper cows stand in its first frame, from the lower cow: X = to the right, Y = forward, m,
// Z = how far the cow is turned to the left. Measured in Megacow_start.blend: change it if the cows are moved there.
function CowRageTowerStartPlace( role : int ) : Vector
{
	if ( role == 1 )
		return Vector( 0.992f, 0.956f, 91.5f, 0.0f );
	if ( role == 2 )
		return Vector( -0.888f, 1.027f, -100.8f, 0.0f );
	return Vector( 0.0f, 0.0f, 0.0f, 0.0f );
}

// The hooves go with the same speed as in the walk of one cow
function CowRageTowerAnimSpeed( step : int ) : float
{
	switch ( step )
	{
		case 1 :	return CowRageWalkRightAnimSpeed();
		case 2 :	return CowRageWalkBackAnimSpeed();
		case 3 :	return CowRageWalkLeftAnimSpeed();
		default :	return CowRageWalkAnimSpeed();
	}
	return CowRageWalkAnimSpeed();
}

class CCowRageTower
{
	private var squad     : CCowRageSquad;
	private var cows      : array< CNewNPC >;	// from the lower one to the upper one
	private var phase     : int;			// 0 = there is no mega cow, 1 = the cows run to their places, 2 = they are at their places or in the tower
	private var built     : bool;			// the upper cows are attached to the lower one
	private var next      : float;			// when the mega cow may be used again
	private var nextTry   : float;
	private var noPlace   : bool;			// it is already written to the log

	private var places    : array< Vector >;	// for the start animation
	private var headings  : array< float >;
	private var ready     : array< bool >;
	private var startAt   : float;			// all cows are ready, 0 = not yet

	private var step      : int;			// see CowRageTowerAnim
	private var speed     : float;
	private var teleports : bool;			// the attachment does not hold the cows, they are moved every frame
	private var checkTime : float;
	private var lastBlow  : float;			// when Geralt hit the mega cow

	private var starting      : bool;				// the start animation is played
	private var startEnd      : float;
	private var startBegin    : float;
	private var startFps      : float;
	private var startOwn      : bool;				// the upper cows have their own ways, from their places to the lower cow
	private var startMiddle   : array< Vector >;	// the way of the middle cow
	private var startUpper    : array< Vector >;
	private var startPlaces   : array< Vector >;	// where the cows really stood
	private var startTurns    : array< float >;
	private var loopAt        : float;				// when the walk is put under the start animation, the idle one under the last animation

	private var dying         : bool;				// the lower cow is being killed now, see LowerDies
	private var finish        : int;				// the last animation is played, see CowRageTowerFinishAnim, 0 = not yet
	private var finishStart   : float;
	private var finishEnd     : float;
	private var finishTick    : float;				// this frame is already done
	private var finishFps     : float;
	private var finishLow     : array< Vector >;	// the ways of the cows
	private var finishMiddle  : array< Vector >;
	private var finishUpper   : array< Vector >;
	private var finishPlace   : Vector;				// where the tower stood
	private var finishHeading : float;
	private var finishShifts  : array< Vector >;	// from the last place of the way to a free place on the ground
	private var attacksLeft   : int;
	private var attacking     : bool;				// the attack is played instead of a walk
	private var standing      : bool;				// between the attacks: goes after Geralt
	private var standStart    : float;
	private var nextAttack    : float;
	private var attackStart   : float;
	private var attackPath    : array< Vector >;	// the way of the lower cow made in Blender
	private var attackFps     : float;
	private var attackPlace   : Vector;				// where the lower cow must be now
	private var attackLast    : Vector;				// point of the path in the previous frame
	private var attackHeading : float;
	private var attackInGraph : bool;				// played in the slot of the graph
	private var nextTouch     : float;				// the colliders do not hit before this time
	private var lastTouch     : float;				// time of the last hit in the second attack
	private var touches       : int;				// hits in this attack
	private var attackSpeed   : float;				// MegaAttackSpeed at the start
	private var attackKind    : int;				// the attack that is played or is the next one: 0 = the first, 1 = the second
	private var dust          : CResource;			// of the second attack, is kept loaded

	public function Setup( owner : CCowRageSquad, now : float )
	{
		squad = owner;
		next = now + CowRageMegaCooldown();
	}

	// The next one does not wait for MegaCooldown
	public function Order() : string
	{
		if ( phase != 0 )
			return "mega cow: it is already here";
		next = 0.0f;
		nextTry = 0.0f;
		return "mega cow: begins when all three cows are alive and free";
	}

	public function IsActive() : bool
	{
		return phase != 0;
	}

	public function IsDue( now : float ) : bool
	{
		return phase == 0 && now >= next && now >= nextTry;
	}

	// All three cows are free. They run to a point MegaGatherDistance away from Geralt, the one nearest to all three,
	// where the start animation has enough place and nothing is on the way to Geralt. The lower cow looks at him if possible.
	public function Start( all : array< CNewNPC >, now : float ) : bool
	{
		var low     : int;
		var i, j    : int;
		var geralt  : Vector;
		var spot    : Vector;
		var pos     : Vector;
		var first   : Vector;
		var second  : Vector;
		var test1   : Vector;
		var test2   : Vector;
		var heading : float;
		var look    : float;
		var turn    : float;
		var way     : float;
		var best    : float;
		var radius  : float;
		var found   : bool;
		var other   : CNewNPC;

		nextTry = now + 1.0f;
		for ( i = 1; i < 3; i += 1 )
		{
			if ( all[i].GetStat( BCS_Vitality ) > all[low].GetStat( BCS_Vitality ) )
				low = i;
		}

		LoadStart();
		geralt = thePlayer.GetWorldPosition();
		radius = all[low].GetRadius();
		best = -1.0f;
		for ( i = 0; i < 36; i += 1 )
		{
			spot = geralt + VecFromHeading( 10.0f * i ) * CowRageMegaGatherDistance();
			way = VecDistance2D( all[0].GetWorldPosition(), spot ) + VecDistance2D( all[1].GetWorldPosition(), spot )
				+ VecDistance2D( all[2].GetWorldPosition(), spot );

			// the checks of the place are slow, so only a better one is checked
			if ( ( best >= 0.0f && way >= best ) || !CowRageOnGround( spot ) || !IsFree( geralt, spot, radius ) )
				continue;

			found = false;
			for ( j = 0; j < 12 && !found; j += 1 )
			{
				turn = 30.0f * ( ( j + 1 ) / 2 );
				if ( j % 2 == 1 )
					turn = -turn;
				look = AngleNormalize( VecHeading( geralt - spot ) + turn );
				test1 = StartPlace( spot, look, 1 );
				test2 = StartPlace( spot, look, 2 );
				found = IsFree( spot, test1, radius ) && IsFree( spot, test2, radius );
			}
			if ( !found )
				continue;

			best = way;
			pos = spot;
			first = test1;
			second = test2;
			heading = look;
		}
		if ( best < 0.0f )
		{
			if ( !noPlace )
				LogChannel( 'CowRage', "mega cow: no free place " + CowRageMegaGatherDistance() + " m around Geralt, the cows go on with the usual attacks and look again every second" );
			noPlace = true;
			return false;
		}
		noPlace = false;

		cows.Clear();
		cows.PushBack( all[low] );
		for ( i = 0; i < 3; i += 1 )
		{
			if ( i != low )
				cows.PushBack( all[i] );
		}
		// the shorter way for both
		if ( VecDistance2D( cows[1].GetWorldPosition(), second ) + VecDistance2D( cows[2].GetWorldPosition(), first )
			< VecDistance2D( cows[1].GetWorldPosition(), first ) + VecDistance2D( cows[2].GetWorldPosition(), second ) )
		{
			other = cows[1];
			cows[1] = cows[2];
			cows[2] = other;
		}

		places.Clear();
		places.PushBack( pos );
		places.PushBack( first );
		places.PushBack( second );
		headings.Clear();
		ready.Clear();
		for ( i = 0; i < 3; i += 1 )
		{
			cows[i].cowRageTowerRole = i;
			headings.PushBack( StartHeading( heading, i ) );
			ready.PushBack( false );
		}
		phase = 1;
		built = false;
		finish = 0;
		dying = false;
		starting = false;
		attacking = false;
		standing = false;
		startAt = 0.0f;
		LogChannel( 'CowRage', "mega cow: the lower one is cow " + cows[0].cowRageSlot + ", health " + cows[0].GetStat( BCS_Vitality )
			+ ", the middle one is cow " + cows[1].cowRageSlot + ", health " + cows[1].GetStat( BCS_Vitality )
			+ ", the upper one is cow " + cows[2].cowRageSlot + ", health " + cows[2].GetStat( BCS_Vitality ) );
		LogChannel( 'CowRage', "mega cow: the place is " + VecDistance2D( pos, geralt ) + " m from Geralt, " + VecDistance2D( pos, cows[0].GetWorldPosition() ) + " m from the lower cow" );
		return true;
	}

	// The ways end in the place of the lower cow, so they also say where the upper cows begin
	private function LoadStart()
	{
		startFps = CowRagePath( CowRageTowerStartAnim( 1 ), startMiddle );
		startOwn = CowRagePath( CowRageTowerStartAnim( 2 ), startUpper ) > 0.0f && startFps > 0.0f
			&& startMiddle.Size() > 1 && startUpper.Size() > 1;
		if ( startOwn )
			startOwn = VecLength2D( StartWayEnd( 1 ) ) > 0.1f && VecLength2D( StartWayEnd( 2 ) ) > 0.1f;
	}

	private function StartWayEnd( role : int ) : Vector
	{
		if ( role == 1 )
			return startMiddle[ startMiddle.Size() - 1 ];
		if ( role == 2 )
			return startUpper[ startUpper.Size() - 1 ];
		return Vector( 0.0f, 0.0f, 0.0f, 0.0f );
	}

	// Where the cow looks in the first frame, "heading" = where the lower one looks
	private function StartHeading( heading : float, role : int ) : float
	{
		var turn : Vector;

		if ( startOwn )
		{
			turn = StartWayEnd( role );
			return AngleNormalize( heading - turn.Z );
		}
		turn = CowRageTowerStartPlace( role );
		return AngleNormalize( heading + turn.Z );
	}

	private function StartPlace( pos : Vector, heading : float, role : int ) : Vector
	{
		var place : Vector;

		if ( startOwn )
			place = pos + CowRagePathStep( StartWayEnd( role ), Vector( 0.0f, 0.0f, 0.0f, 0.0f ), StartHeading( heading, role ) );
		else
			place = pos + CowRagePathStep( Vector( 0.0f, 0.0f, 0.0f, 0.0f ), CowRageTowerStartPlace( role ), heading );
		CowRageOnGround( place );
		return place;
	}

	private function IsFree( from : Vector, place : Vector, radius : float ) : bool
	{
		return theGame.GetWorld().NavigationCircleTest( place, radius ) && CowRageStraightWay( from, place, radius );
	}

	// The part of the cow while the cows run together, -1 = this cow does not run
	public function GetRunRole( cow : CNewNPC ) : int
	{
		if ( phase != 1 )
			return -1;
		return cows.FindFirst( cow );
	}

	public function GetPlace( role : int ) : Vector
	{
		return places[role];
	}

	public function GetHeading( role : int ) : float
	{
		return headings[role];
	}

	public function SetReady( role : int, value : bool, now : float )
	{
		ready[role] = value;
		if ( startAt <= 0.0f && ready[0] && ready[1] && ready[2] )
			startAt = now + 0.05f;		// all cows must see it in the same frame
	}

	public function IsStarted() : bool
	{
		return startAt > 0.0f;
	}

	// Called every frame while the cows run
	public function Check( now : float )
	{
		if ( phase != 1 )
			return;
		if ( !thePlayer.IsAlive() )
			Break( "Geralt is dead" );
		else if ( !AreFit( now ) )
			Break( "one of the cows cannot go on" );
		else if ( startAt > 0.0f && now >= startAt )
			phase = 2;
	}

	private function AreFit( now : float ) : bool
	{
		var i : int;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( !cows[i] || !cows[i].IsAlive() || !cows[i].cowRageRaised || now - cows[i].cowRageLastTick > 1.0f )
				return false;
		}
		return true;
	}

	// All three cows must go to the tower or stay in it
	public function IsWanted() : bool
	{
		if ( finish > 0 )
			return phase == 2;
		return phase == 2 && AreFit( theGame.GetEngineTimeAsSeconds() );
	}

	// The cow that plays the reaction to a hit: only the lower one reacts, whichever of them is hit
	public function GetReacting( cow : CNewNPC ) : CNewNPC
	{
		if ( built && cow.cowRageTowerReady && cows[0] && cows[0].IsAlive() )
			return cows[0];
		return cow;
	}

	// ------------------------------------------------ hits of Geralt

	public function IsUpper( cow : CNewNPC ) : bool
	{
		return built && !cow.cowRageTowerLying && cows.FindFirst( cow ) > 0;		// a cow killed by the fall takes this damage itself
	}

	// An upper cow in the animation of the death of the lower one
	public function IsFalling( cow : CNewNPC ) : bool
	{
		return finish == 2 && cows.FindFirst( cow ) > 0;
	}

	public function IsFinishing() : bool
	{
		return finish > 0;
	}

	// Of the last animation, s
	public function GetFinishTime() : float
	{
		return ClampF( theGame.GetEngineTimeAsSeconds() - finishStart, 0.0f, finishEnd - finishStart );
	}

	// The cows stand in one point, so one blow can hit all three. Only the lower cow loses health and only once.
	public function IsSameBlow( cow : CNewNPC, action : W3DamageAction ) : bool
	{
		var now  : float;
		var same : bool;

		if ( !built || cows.FindFirst( cow ) != 0 || action.IsDoTDamage() )
			return false;
		now = theGame.GetEngineTimeAsSeconds();
		same = now < lastBlow + 0.1f;
		if ( !same )
			lastBlow = now;
		return same;
	}

	// An upper cow is hit: the lower one takes it
	public function TakeBlow( cow : CNewNPC, action : W3DamageAction )
	{
		var low : CNewNPC;

		low = cows[0];
		if ( low && low.IsAlive() && !action.IsDoTDamage() && action.DealsAnyDamage() )
		{
			action.victim = low;
			low.OnTakeDamage( action );
			action.victim = cow;
			if ( low.IsAlive() )
				low.CowRagePlayHit( CowRageChooseHit( action.GetSwingDirection() ) );
		}
		action.SetAllProcessedDamageAs( 0.0f );
	}

	// ------------------------------------------------ the tower

	// Called every frame by each cow that is ready, all the work is done in the call of the lower one
	public function Update( cow : CNewNPC, now : float, delta : float )
	{
		var i : int;

		if ( phase == 2 && finish > 0 )
		{
			// the lower cow can be dead, so the first cow in this frame does the work
			if ( now != finishTick )
			{
				finishTick = now;
				PlayFinish( now, delta );
			}
			return;
		}
		if ( phase != 2 || cow != cows[0] )
			return;
		if ( !built )
		{
			for ( i = 0; i < cows.Size(); i += 1 )
			{
				if ( !cows[i].cowRageTowerReady )
					return;
			}
			Build( now );
			return;
		}
		if ( !starting || !startOwn )
			Hold();
		if ( starting )
			PlayStart( now, delta );
		else if ( !attacking && !thePlayer.IsAlive() )
			Finish( "Geralt is dead", now );
		else if ( attacking )
			Attack( cow, now, delta );
	}

	// The start animation begins where the cows stand. The upper cows go under their bodies to the lower one during it.
	private function Build( now : float )
	{
		var i      : int;
		var path   : array< Vector >;
		var fps    : float;
		var blend  : float;
		var played : bool;

		for ( i = 1; i < cows.Size(); i += 1 )
		{
			cows[i].RemoveTimer( 'CowRageCollisionsTimer' );
			cows[i].EnableCharacterCollisions( false );
			cows[i].AddBuffImmunity_AllCritical( 'CowRageTower', true );
		}
		cows[0].RemoveTimer( 'CowRageCollisionsTimer' );
		cows[0].EnableCharacterCollisions( true );

		built = true;
		teleports = false;
		checkTime = now;
		lastBlow = 0.0f;
		step = 0;
		speed = 1.0f;
		attacking = false;
		standing = false;
		attacksLeft = CowRageMegaAttackCount();
		LogChannel( 'CowRage', "mega cow: is built" );

		fps = CowRagePath( CowRageTowerStartAnim( 0 ), path );
		played = fps > 0.0f && path.Size() > 1;
		for ( i = 0; i < cows.Size() && played; i += 1 )
		{
			blend = 0.2f;
			if ( i > 0 && !startOwn )
				blend = 0.0f;		// the cow is moved to the lower one in this frame
			played = cows[i].CowRagePlaySlot( CowRageTowerStartAnim( i ), 'NPC_ANIM_SLOT', blend, 0.1f );
		}
		if ( played )
		{
			starting = true;
			startBegin = now;
			startPlaces.Clear();
			startTurns.Clear();
			for ( i = 0; i < cows.Size(); i += 1 )
			{
				startPlaces.PushBack( cows[i].GetWorldPosition() );
				startTurns.PushBack( cows[i].GetHeading() );
			}
			if ( !startOwn )
				Attach();
			startEnd = now + ( path.Size() - 1 ) / fps;
			loopAt = now + 0.5f;
			return;
		}

		LogChannel( 'CowRage', "mega cow: the animations megacow_start_1..3 did not start: they are not imported or have no path, the tower stands at once" );
		for ( i = 0; i < cows.Size(); i += 1 )
			cows[i].CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
		Attach();
		SetLoops();
		StartStand( now, 0.0f );
	}

	private function Attach()
	{
		var i : int;

		for ( i = 1; i < cows.Size(); i += 1 )
		{
			cows[i].TeleportWithRotation( cows[0].GetWorldPosition(), cows[0].GetWorldRotation() );
			if ( !cows[i].CreateAttachment( cows[0] ) )
				LogChannel( 'CowRage', "mega cow: cow " + i + " was not attached" );
		}
		checkTime = theGame.GetEngineTimeAsSeconds();
	}

	// The place of an upper cow in this frame of the start animation. In the first 0.3 s the difference between the place
	// where the cow really stood and the one from Blender goes away.
	private function MoveOnStart( role : int, time : float )
	{
		var low     : Vector;
		var point   : Vector;
		var place   : Vector;
		var rot     : EulerAngles;
		var heading : float;
		var part    : float;

		low = cows[0].GetWorldPosition();
		heading = StartHeading( cows[0].GetHeading(), role );
		if ( role == 1 )
			point = CowRagePathPoint( startMiddle, time * startFps );
		else
			point = CowRagePathPoint( startUpper, time * startFps );

		place = low + CowRagePathStep( StartWayEnd( role ), point, heading );
		part = ClampF( time / MaxF( 0.1f, startEnd - startBegin ), 0.0f, 1.0f );
		place.Z = startPlaces[role].Z + ( low.Z - startPlaces[role].Z ) * part;
		part = MaxF( 0.0f, 1.0f - time / 0.3f );
		if ( part > 0.0f )
		{
			low = low + CowRagePathStep( StartWayEnd( role ), Vector( 0.0f, 0.0f, 0.0f, 0.0f ), heading );
			low = startPlaces[role] - low;
			low.Z = 0.0f;
			place += low * part;
		}
		rot = cows[role].GetWorldRotation();
		rot.Yaw = AngleNormalize( heading + point.Z + AngleDistance( startTurns[role], heading ) * part );
		cows[role].TeleportWithRotation( place, rot );
	}

	// Stops one frame before the end, as the attack
	private function PlayStart( now : float, delta : float )
	{
		if ( loopAt > 0.0f && now >= loopAt )
		{
			loopAt = 0.0f;
			SetLoops();			// under the slot, it is seen when the slot ends
		}
		if ( now + delta < startEnd )
		{
			if ( startOwn )
			{
				MoveOnStart( 1, now - startBegin );
				MoveOnStart( 2, now - startBegin );
			}
			return;
		}
		starting = false;
		if ( startOwn )
			Attach();
		StartStand( now, 0.0f );
	}

	private function SetLoops()
	{
		var i : int;

		for ( i = 0; i < cows.Size(); i += 1 )
			cows[i].CowRageSetLoop( CowRageTowerAnim( i, step ) );
	}

	private function SetSpeed( value : float )
	{
		var i : int;

		if ( value == speed )
			return;
		speed = value;
		for ( i = 0; i < cows.Size(); i += 1 )
			cows[i].CowRageSetReviveSpeed( speed );
	}

	// The upper cows must be exactly in the point of the lower one
	private function Hold()
	{
		var i : int;

		for ( i = 1; i < cows.Size(); i += 1 )
		{
			if ( !teleports && VecDistance( cows[i].GetWorldPosition(), cows[0].GetWorldPosition() ) > 0.15f
				&& theGame.GetEngineTimeAsSeconds() > checkTime + 0.5f )
			{
				LogChannel( 'CowRage', "mega cow: cow " + i + " is " + VecDistance( cows[i].GetWorldPosition(), cows[0].GetWorldPosition() )
					+ " m away from the lower one, the cows are moved without the attachment" );
				teleports = true;
				cows[1].BreakAttachment();
				cows[2].BreakAttachment();
			}
			if ( teleports )
				cows[i].TeleportWithRotation( cows[0].GetWorldPosition(), cows[0].GetWorldRotation() );
		}
	}

	// ------------------------------------------------ between the attacks

	// The next attack is chosen now, so the mega cow goes with its speed and to its distance.
	private function StartStand( now : float, pause : float )
	{
		attackKind = 0;
		if ( RandF() < CowRageMegaSecondChance() )
			attackKind = 1;
		standing = true;
		standStart = now;
		nextAttack = now + pause;
		LogChannel( 'CowRage', "mega cow: goes after Geralt, in " + pause + " s attack " + ( attackKind + 1 ) + ", attacks left " + attacksLeft );
	}

	// The lower cow leads the tower now, see LeadTower
	public function IsStanding() : bool
	{
		return phase == 2 && built && standing && !attacking;
	}

	public function IsAttackTime( now : float ) : bool
	{
		return now >= nextAttack;
	}

	public function GetDistance() : float
	{
		return CowRageMegaAttackDistance( attackKind );
	}

	public function GetWalkSpeed() : float
	{
		return CowRageGeraltSpeed() * CowRageMegaApproachSpeed( attackKind );
	}

	public function SetWalk( newStep : int, walkSpeed : float )
	{
		step = newStep;
		SetLoops();
		SetSpeed( walkSpeed / CowRageTowerAnimSpeed( step ) );
	}

	// There is no standing animation of the mega cow, so it is a pose of the walk, almost stopped after the blend from the attack ends.
	// The speed is the same for everything the cow plays, so for the time of the reaction to a hit it is normal.
	public function StandStill( now : float )
	{
		if ( now < cows[0].cowRageHitUntil || now < standStart + 0.15f )
			SetSpeed( 1.0f );
		else
			SetSpeed( 0.001f );
	}

	private function AfterAttack( now : float )
	{
		attacksLeft -= 1;
		if ( attacksLeft > 0 )
			StartStand( now, CowRageMegaAttackPause() );
		else
			Finish( "all attacks are made", now );
	}

	// The three animations of the attack begin in the same frame
	public function StartAttack( now : float )
	{
		var i      : int;
		var played : bool;
		var effect : name;

		attackFps = CowRagePath( CowRageTowerAttackAnim( attackKind, 0 ), attackPath );
		if ( attackFps <= 0.0f || attackPath.Size() < 2 )
		{
			LogChannel( 'CowRage', "mega cow: no path for the animation " + CowRageTowerAttackAnim( attackKind, 0 ) );
			AfterAttack( now );
			return;
		}

		attacking = true;
		standing = false;
		attackStart = now;
		attackPlace = cows[0].GetWorldPosition();
		attackLast = attackPath[0];
		attackHeading = cows[0].GetHeading();
		attackInGraph = !cows[0].cowRageOverGraph;
		nextTouch = now;
		attackSpeed = CowRageMegaAttackSpeed( attackKind );
		speed = attackSpeed;
		touches = 0;
		lastTouch = 0.0f;
		if ( attackKind == 1 )
			dust = LoadResource( CowRageDustFile( DustNumber(), effect ), true );		// from the disk now, not at the fall
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			cows[i].CowRageSetReviveSpeed( attackSpeed );
			cows[i].cowRageMegaTouch = 0;
			cows[i].cowRageMegaTurn = false;
			cows[i].cowRageMegaAttack = '';
			cows[i].CowRageGetColliders().Reset();
			played = true;
			if ( attackInGraph )
				played = cows[i].CowRagePlaySlot( CowRageTowerAttackAnim( attackKind, i ), 'NPC_ANIM_SLOT', CowRageMegaBlend( attackKind ), CowRageMegaBlend( attackKind ) );
			else
				cows[i].CowRageSetLoop( CowRageTowerAttackAnim( attackKind, i ) );		// the walk lies over the graph and hides its slots
			if ( !played )
				LogChannel( 'CowRage', "mega cow: the animation " + CowRageTowerAttackAnim( attackKind, i ) + " did not start" );
		}
		LogChannel( 'CowRage', "mega cow: attack " + ( attackKind + 1 ) + ", to Geralt " + VecDistance2D( thePlayer.GetWorldPosition(), attackPlace ) + " m" );
	}

	// The lower cow goes along the path from Blender and turns to Geralt not faster than MegaAttackTurn.
	// It does not come closer to him than MegaPathStop, as in the attacks of one cow, see PlayWithPath.
	private function Attack( cow : CNewNPC, now : float, delta : float )
	{
		var mover    : CMovementAdjustor;
		var time     : float;
		var pos      : Vector;
		var next     : Vector;
		var velocity : Vector;
		var move     : Vector;
		var toGeralt : Vector;
		var turn     : EulerAngles;
		var toHero   : float;
		var ahead    : float;
		var allowed  : float;
		var part     : int;
		var i        : int;

		time = ( now - attackStart ) * attackSpeed;		// of the animation
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( !CanTouch( cows[i] ) )
				continue;
			part = cows[i].CowRageGetColliders().Update( now >= nextTouch && thePlayer.IsAlive() );
			if ( part >= 0 && attackKind == 1 )
			{
				EndTouches( now );
				touches += 1;
				Hit( cows[i], part, time );
			}
			else if ( part >= 0 )
			{
				nextTouch = now + CowRageColliderPause();
				touches += 1;
				Hit( cows[i], part, time );
			}
		}

		// stops one frame before the end, as PlayWithPath
		if ( time + delta * attackSpeed >= ( attackPath.Size() - 1 ) / attackFps )
		{
			attacking = false;
			LogChannel( 'CowRage', "mega cow: end of the attack, touched Geralt " + touches + " times" );
			AfterAttack( now );
			return;
		}

		// under the slot, it is seen when the slot ends
		if ( attackInGraph && time > 0.5f )
		{
			step = 0;
			SetLoops();
		}

		pos = CowRagePathPoint( attackPath, time * attackFps );
		next = CowRagePathPoint( attackPath, ( time + delta * attackSpeed ) * attackFps );
		attackPlace += CowRagePathStep( attackLast, pos, attackHeading ) * CowRageMegaPathScale( attackKind );
		attackLast = pos;

		toGeralt = thePlayer.GetWorldPosition() - cow.GetWorldPosition();
		toGeralt.Z = 0.0f;
		toHero = VecLength( toGeralt );
		if ( toHero > 0.1f && thePlayer.IsAlive() )
			attackHeading += ClampF( AngleDistance( VecHeading( toGeralt ), attackHeading + next.Z ), -TurnSpeed() * delta, TurnSpeed() * delta );

		velocity = ( attackPlace - cow.GetWorldPosition() ) * ( 1.0f / delta );
		velocity.Z = 0.0f;
		if ( VecLength( velocity ) > CowRagePathCatchUp() )
			velocity = velocity * ( CowRagePathCatchUp() / VecLength( velocity ) );
		velocity += CowRagePathStep( pos, next, attackHeading ) * ( CowRageMegaPathScale( attackKind ) / delta );

		if ( CowRageMegaPathStop( attackKind ) > 0.0f && toHero > 0.1f )
		{
			move = velocity * delta;
			ahead = ( move.X * toGeralt.X + move.Y * toGeralt.Y ) / toHero;
			allowed = MaxF( 0.0f, toHero - CowRageMegaPathStop( attackKind ) );
			if ( ahead > 0.0f && ahead > allowed )
			{
				attackPlace = attackPlace - move * ( 1.0f - allowed / ahead );
				velocity = velocity * ( allowed / ahead );
			}
		}

		mover = cow.GetMovingAgentComponent().GetMovementAdjustor();
		mover.AddOneFrameTranslationVelocity( velocity );
		turn.Yaw = AngleDistance( attackHeading + next.Z, cow.GetHeading() ) / delta;
		mover.AddOneFrameRotationVelocity( turn );
	}

	private function Hit( cow : CNewNPC, part : int, time : float )
	{
		var config : CCowRageConfig;
		var damage : float;
		var attack : name;
		var parry  : bool;

		config = CowRageConfig();
		damage = CowRageColliderDamage();
		attack = CowRageColliderAttack();
		parry = config.colliderParry;
		if ( attackKind == 1 )
		{
			damage = CowRageMega2Damage();
			if ( cow.cowRageMegaAttack != '' )
			{
				attack = cow.cowRageMegaAttack;
				parry = cow.cowRageMegaParry;
			}
		}
		LogChannel( 'CowRage', "mega cow: cow " + ( cow.cowRageTowerRole + 1 ) + " touched Geralt with " + config.colliderBones[part] + ", time " + time );
		cow.CowRageColliderTouch( damage, attack, parry, CowRageTowerAttackAnim( attackKind, cow.cowRageTowerRole ), time );
	}

	// The blow is made, the other cows do not hit in their events that go now
	private function EndTouches( now : float )
	{
		var i : int;

		lastTouch = now;
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i].cowRageMegaTouch == 1 )
				cows[i].cowRageMegaTouch = 2;
		}
	}

	// The events of one blow can begin some frames later in the other cows
	public function HasJustHit() : bool
	{
		return attacking && theGame.GetEngineTimeAsSeconds() < lastTouch + 0.1f;
	}

	// Degrees in a second. The second attack turns only inside of the 'mega_turn' events.
	private function TurnSpeed() : float
	{
		var i : int;

		if ( attackKind != 1 )
			return CowRageMegaAttackTurn( attackKind );
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i].cowRageMegaTurn )
				return CowRageMegaAttackTurn( attackKind );
		}
		return 0.0f;
	}

	// The attack where the events say which cow hits and when
	public function IsEventAttack() : bool
	{
		return attacking && attackKind == 1;
	}

	// A touch of this cow can hit Geralt now
	public function CanTouch( cow : CNewNPC ) : bool
	{
		if ( !attacking || !cow.cowRageTowerReady )
			return false;
		if ( attackKind == 1 )
			return cow.cowRageMegaTouch == 1;
		return cow.CowRageHasColliders();
	}

	// The effects chosen by cowdust and cowshake in the console are used here too, as in the attack of two cows
	private function DustNumber() : int
	{
		if ( thePlayer.cowRageDust > 0 )
			return thePlayer.cowRageDust;
		return Clamp( CowRageMega2Dust(), 1, CowRageDustCount() );
	}

	// Event 'mega_fall': the point of the ground under the middle of the body
	public function Fall( cow : CNewNPC )
	{
		var feet  : Vector;
		var place : Vector;
		var bone  : int;
		var power : float;
		var anim  : int;

		if ( !IsEventAttack() )
			return;

		feet = cow.GetWorldPosition();
		place = feet;
		bone = cow.GetBoneIndex( 'spine2' );
		if ( bone >= 0 )
			place = cow.GetBoneWorldPositionByIndex( bone );
		place.Z = feet.Z;
		CowRageOnGround( place );
		CowRagePlayDustNumber( place, DustNumber() );

		power = CowRageMega2Shake();
		if ( thePlayer.cowRageShakePower > 0.0f )
			power = thePlayer.cowRageShakePower;
		anim = Clamp( CowRageMega2ShakeAnim(), 1, CowRageShakeCount() );
		if ( thePlayer.cowRageShake > 0 )
			anim = thePlayer.cowRageShake;
		if ( power > 0.0f )
			GCameraShake( power, true, place, 30.0f, false, CowRageShakeName( anim ) );
		LogChannel( 'CowRage', "mega cow: 'mega_fall' event of cow " + ( cow.cowRageTowerRole + 1 ) + ", to Geralt "
			+ VecDistance2D( thePlayer.GetWorldPosition(), place ) + " m" );
	}

	// ------------------------------------------------ the end

	// The time is over
	private function Finish( reason : string, now : float )
	{
		if ( !StartFinish( 1, now ) )
			Break( reason );
		else
			LogChannel( 'CowRage', "mega cow: " + reason );
	}

	// Called before the game counts the death: it can stop the tree of this cow at once, and that must not break the tower
	public function LowerDies( cow : CNewNPC )
	{
		dying = false;
		if ( phase != 2 || !built || starting || finish > 0 || cows.Size() < 3 || cow.cowRageOverGraph )
			return;
		dying = cow == cows[0] && cows[1] && cows[1].IsAlive() && cows[2] && cows[2].IsAlive();
	}

	// The lower cow plays its part of the common animation instead of the usual death. "time" = its length.
	public function StartDeath( cow : CNewNPC, out time : float ) : bool
	{
		if ( !dying || cow != cows[0] )
			return false;
		dying = false;
		if ( !StartFinish( 2, theGame.GetEngineTimeAsSeconds() ) )
		{
			Break( "cow " + cow.cowRageSlot + " is killed" );
			return false;
		}
		time = finishEnd - finishStart;

		// the last pose is the same as in the usual death animation, but there it is counted from the place where the cow stood
		cow.cowRageTowerBody = true;
		cow.cowRageTowerBodyPlace = finishPlace;
		cow.AddTimer( 'CowRageTowerBodyTimer', 0.0f, true );
		return true;
	}

	// All three animations begin in the same frame, from the pose of the tower
	private function StartFinish( kind : int, now : float ) : bool
	{
		var i      : int;
		var played : bool;

		finishFps = CowRagePath( CowRageTowerFinishAnim( kind, 0 ), finishLow );
		if ( finishFps <= 0.0f || finishLow.Size() < 2
			|| CowRagePath( CowRageTowerFinishAnim( kind, 1 ), finishMiddle ) <= 0.0f || finishMiddle.Size() < 2
			|| CowRagePath( CowRageTowerFinishAnim( kind, 2 ), finishUpper ) <= 0.0f || finishUpper.Size() < 2 )
		{
			LogChannel( 'CowRage', "mega cow: no path for the animations " + CowRageTowerFinishAnim( kind, 0 ) + ", _2, _3" );
			return false;
		}

		finishPlace = cows[0].GetWorldPosition();
		finishHeading = cows[0].GetHeading();
		played = true;
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( i > 0 && cows[i].HasAttachment() )
				cows[i].BreakAttachment();
			cows[i].cowRageMegaTouch = 0;
			cows[i].cowRageMegaTurn = false;
			cows[i].cowRageTowerHurt = false;
			cows[i].CowRageSetReviveSpeed( 1.0f );
			if ( cows[i].cowRageOverGraph )
				cows[i].CowRageSetLoop( CowRageIdleAnim() );		// it hides the slots
			if ( !cows[i].CowRagePlaySlot( CowRageTowerFinishAnim( kind, i ), 'NPC_ANIM_SLOT', 0.2f, 0.2f ) )
			{
				played = false;
				LogChannel( 'CowRage', "mega cow: the animation " + CowRageTowerFinishAnim( kind, i ) + " did not start" );
			}
		}
		if ( !played )
			return false;

		finish = kind;
		attacking = false;
		standing = false;
		speed = 1.0f;
		finishStart = now;
		finishEnd = now + ( finishLow.Size() - 1 ) / finishFps;
		finishTick = now;
		loopAt = now + 0.5f;
		finishShifts.Clear();
		for ( i = 0; i < cows.Size(); i += 1 )
			finishShifts.PushBack( FinishShift( i ) );
		LogChannel( 'CowRage', "mega cow: falls apart, animation " + CowRageTowerFinishAnim( kind, 0 ) + ", _2, _3" );
		return true;
	}

	private function FinishPoint( role : int, time : float ) : Vector
	{
		if ( role == 1 )
			return CowRagePathPoint( finishMiddle, time * finishFps );
		if ( role == 2 )
			return CowRagePathPoint( finishUpper, time * finishFps );
		return CowRagePathPoint( finishLow, time * finishFps );
	}

	// The last place of an upper cow can be in a wall or behind an edge: then it comes down nearer to the tower
	private function FinishShift( role : int ) : Vector
	{
		var way   : Vector;
		var place : Vector;
		var i     : int;

		if ( role == 0 )
			return Vector( 0.0f, 0.0f, 0.0f, 0.0f );
		way = CowRagePathStep( Vector( 0.0f, 0.0f, 0.0f, 0.0f ), FinishPoint( role, finishEnd - finishStart ), finishHeading );
		for ( i = 4; i > 0; i -= 1 )
		{
			place = finishPlace + way * ( 0.25f * i );
			if ( CowRageOnGround( place ) && IsFree( finishPlace, place, cows[role].GetRadius() ) )
				return place - finishPlace - way;
		}
		LogChannel( 'CowRage', "mega cow: no free place for cow " + cows[role].cowRageSlot + ", it comes down where the tower stood" );
		return way * -1.0f;
	}

	private function MoveOnFinish( role : int, time : float )
	{
		var point : Vector;
		var place : Vector;
		var fall  : Vector;
		var rot   : EulerAngles;
		var part  : float;

		point = FinishPoint( role, time );
		place = finishPlace + CowRagePathStep( Vector( 0.0f, 0.0f, 0.0f, 0.0f ), point, finishHeading );
		if ( role > 0 )
		{
			fall = CowRageTowerFallTime( finish, role );
			part = ClampF( ( time - fall.X ) / ( fall.Y - fall.X ), 0.0f, 1.0f );
			place += finishShifts[role] * part;
		}
		rot = cows[role].GetWorldRotation();
		rot.Yaw = AngleNormalize( finishHeading + point.Z );
		cows[role].TeleportWithRotation( place, rot );
	}

	private function PlayFinish( now : float, delta : float )
	{
		var i    : int;
		var time : float;

		if ( loopAt > 0.0f && now >= loopAt )
		{
			loopAt = 0.0f;
			for ( i = 0; i < cows.Size(); i += 1 )
			{
				if ( cows[i] )
					cows[i].CowRageSetLoop( CowRageIdleAnim() );		// under the slot, it is seen when the slot ends
			}
		}

		// stops one frame before the end, as the other animations
		time = now - finishStart;
		if ( now + delta >= finishEnd )
			time = finishEnd - finishStart;
		for ( i = 1; i < cows.Size(); i += 1 )
		{
			if ( cows[i] && cows[i].IsAlive() && cows[i].cowRageTowerReady )
				MoveOnFinish( i, time );
		}
		// the lower cow stands on its place until it is killed, the lying body is moved in CowRageDeathEndTimer
		if ( finish == 2 && cows[0] && !cows[0].cowRageFallen )
			MoveOnFinish( 0, time );

		if ( now + delta >= finishEnd )
		{
			loopAt = -1.0f;			// played to the end, see Break
			Break( "it has fallen apart" );
		}
	}

	// The cow leaves the tower or its tree is interrupted
	public function Leave( cow : CNewNPC )
	{
		var i : int;

		if ( phase == 0 || cows.FindFirst( cow ) < 0 || ( dying && cow == cows[0] ) )
			return;
		if ( finish > 0 )
		{
			// the others play the last animation to the end, the body of the lower cow too
			cow.cowRageTowerReady = false;
			if ( finish == 2 )
				return;
			for ( i = 0; i < cows.Size(); i += 1 )
			{
				if ( cows[i] && cows[i].IsAlive() && cows[i].cowRageTowerReady )
					return;
			}
			Break( "all cows are interrupted" );
			return;
		}
		if ( cow.IsAlive() )
			Break( "cow " + cow.cowRageSlot + " is interrupted" );
		else
			Break( "cow " + cow.cowRageSlot + " is killed" );
	}

	// The end of the ability: all cows are on the ground. A dead cow keeps its death animation.
	// If the last animation was not played, the upper cows get to their places of the start animation, if they are free:
	// three bodies do not fit in one point.
	public function Break( reason : string )
	{
		var i      : int;
		var now    : float;
		var killed : bool;
		var was    : bool;
		var played : bool;			// the last animation, to the end
		var pos    : Vector;
		var place  : Vector;
		var turn   : EulerAngles;

		if ( phase == 0 )
			return;
		now = theGame.GetEngineTimeAsSeconds();
		was = built;
		played = finish > 0 && loopAt < 0.0f;
		phase = 0;
		built = false;
		next = now + CowRageMegaCooldown();
		squad.DelayAttacks( now );
		LogChannel( 'CowRage', "mega cow: the end, " + reason );

		killed = was && ( !cows[0] || !cows[0].IsAlive() );
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( !cows[i] )
				continue;
			cows[i].cowRageTowerReady = false;
			cows[i].cowRageMegaTouch = 0;
			cows[i].cowRageMegaTurn = false;
			if ( !was )
				continue;
			if ( i > 0 )
			{
				if ( cows[i].HasAttachment() )
					cows[i].BreakAttachment();
				cows[i].RemoveBuffImmunity_AllCritical( 'CowRageTower' );
			}
			cows[i].CowRageSetReviveSpeed( 1.0f );
			if ( !cows[i].IsAlive() )
				continue;
			if ( !played )
				cows[i].CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
			cows[i].CowRageSetLoop( CowRageIdleAnim() );
			if ( i > 0 && finish == 2 && !cows[i].cowRageTowerHurt )
				LogChannel( 'CowRage', "no 'mega_damage' event in the animation " + CowRageTowerFinishAnim( 2, i ) + ", the cow lost no health" );
			if ( i > 0 && finish == 0 )
			{
				pos = cows[i].GetWorldPosition();
				turn = cows[i].GetWorldRotation();
				place = StartPlace( pos, cows[i].GetHeading(), i );
				// during the start animation they have their own places already
				if ( !( starting && startOwn ) && IsFree( pos, place, cows[i].GetRadius() ) )
					cows[i].TeleportWithRotation( place, turn );
				if ( killed )
					cows[i].AddTimer( 'CowRageTowerFallTimer', 0.05f, false );
			}
			// they are still too close, so they collide with nobody until they go apart
			cows[i].EnableCharacterCollisions( false );
			cows[i].AddTimer( 'CowRageCollisionsTimer', 0.5f, true );
		}
		cows.Clear();
		starting = false;
		attacking = false;
		standing = false;
		dying = false;
		finish = 0;
		loopAt = 0.0f;
	}
}

@addField(CNewNPC)
var cowRageColliders : CCowRageColliders;

@addMethod(CNewNPC)
function CowRageGetColliders() : CCowRageColliders
{
	if ( !cowRageColliders )
	{
		cowRageColliders = new CCowRageColliders in this;
		cowRageColliders.Setup( this );
	}
	return cowRageColliders;
}

// A collider touches Geralt. Dodge, Quen and his reaction are counted by the game as for any other hit, see CowRageTouchHit.
// The damage is a part of his health, it is set in ReduceDamage.
@addMethod(CNewNPC)
function CowRageColliderTouch( damage : float, attack : name, parry : bool, animation : name, time : float )
{
	var data   : CPreAttackEventData;
	var config : CCowRageConfig;

	config = CowRageConfig();
	data.attackName = attack;
	data.weaponSlot = 'r_weapon';
	data.hitReactionType = config.colliderReaction;		// the same numbers as in EHitReactionType
	data.swingType = (int)AST_Horizontal;
	data.swingDir = (int)ASD_LeftRight;
	data.Damage_Hostile = true;
	data.Can_Parry_Attack = parry;
	data.canBeDodged = config.colliderDodge;
	cowRageColliderDamage = damage;
	cowRageColliderHit = true;
	CowRageTouchHit( thePlayer, data, animation, time );
	cowRageColliderHit = false;
}

// This cow is in ColliderCows, 1 = the lower one
@addMethod(CNewNPC)
function CowRageHasColliders() : bool
{
	var config : CCowRageConfig;

	config = CowRageConfig();
	return StrFindFirst( config.colliderCows, IntToString( cowRageTowerRole + 1 ) ) >= 0;
}

// Capsules that go with the bones of one cow, their list is in the settings: lines Collider_... of config.csv
class CCowRageColliders
{
	private var cow    : CNewNPC;
	private var bones  : array< int >;		// index of the bone, -1 = the sword or there is no such bone
	private var begins : array< Vector >;	// in the world, in the previous frame
	private var ends   : array< Vector >;
	private var known  : array< bool >;
	private var hitPart : int;				// it is drawn red
	private var hitEnd  : float;

	public function Setup( npc : CNewNPC )
	{
		var config : CCowRageConfig;
		var i      : int;

		cow = npc;
		config = CowRageConfig();
		for ( i = 0; i < config.colliderBones.Size(); i += 1 )
		{
			if ( config.colliderBones[i] == 'sword' )
				bones.PushBack( -1 );
			else
				bones.PushBack( cow.GetBoneIndex( config.colliderBones[i] ) );
			begins.PushBack( Vector( 0.0f, 0.0f, 0.0f ) );
			ends.PushBack( Vector( 0.0f, 0.0f, 0.0f ) );
			known.PushBack( false );
		}
		hitPart = -1;
	}

	// The next frame is the first one: nothing is known about the movement
	public function Reset()
	{
		var i : int;

		for ( i = 0; i < known.Size(); i += 1 )
			known[i] = false;
		hitPart = -1;
	}

	// Where the capsule is now, false = it is switched off
	private function GetPlace( config : CCowRageConfig, part : int, out begin : Vector, out end : Vector ) : bool
	{
		var sword : CItemEntity;
		var place : Matrix;

		if ( config.colliderSizes[part] <= 0.0f )
			return false;

		if ( bones[part] >= 0 )
			place = cow.GetBoneWorldMatrixByIndex( bones[part] );
		else
		{
			if ( config.colliderBones[part] != 'sword' )
				return false;
			sword = cow.GetInventory().GetItemEntityUnsafe( cow.GetInventory().GetItemFromSlot( 'r_weapon' ) );
			if ( !sword )
				return false;
			place = sword.GetLocalToWorld();
		}
		begin = VecTransform( place, config.colliderBegins[part] );
		end = VecTransform( place, config.colliderEnds[part] );
		return true;
	}

	// Called every frame of the attack. Returns the part that touches Geralt, -1 = none.
	// The whole way since the last frame is checked, so a fast part
	// does not jump over Geralt.
	public function Update( hits : bool ) : int
	{
		var config   : CCowRageConfig;
		var low      : Vector;
		var high     : Vector;
		var begin    : Vector;
		var end      : Vector;
		var radius   : float;
		var reach    : float;
		var way      : float;
		var share    : float;
		var count    : int;
		var i        : int;
		var k        : int;
		var res      : int;

		res = -1;
		config = CowRageConfig();
		radius = CowRageGeraltBody( low, high );
		for ( i = 0; i < bones.Size(); i += 1 )
		{
			if ( !GetPlace( config, i, begin, end ) )
			{
				known[i] = false;
				continue;
			}

			way = 0.0f;
			if ( known[i] )
				way = MaxF( VecDistance( begin, begins[i] ), VecDistance( end, ends[i] ) );

			reach = radius + config.colliderSizes[i];
			if ( hits && res < 0 && known[i] && CowRageLinesDistance( begin, end, low, high ) <= reach + way )
			{
				count = Clamp( CeilF( way / 0.1f ), 1, 10 );
				for ( k = 1; k <= count && res < 0; k += 1 )
				{
					share = (float)k / (float)count;
					if ( CowRageLinesDistance( begins[i] + ( begin - begins[i] ) * share, ends[i] + ( end - ends[i] ) * share, low, high ) <= reach )
						res = i;
				}
			}

			begins[i] = begin;
			ends[i] = end;
			known[i] = true;
		}

		if ( res >= 0 )
		{
			hitPart = res;
			hitEnd = theGame.GetEngineTimeAsSeconds() + config.colliderPause;
		}
		return res;
	}

	public function Draw( frame : CScriptedRenderFrame, attacking : bool )
	{
		var config : CCowRageConfig;
		var begin  : Vector;
		var end    : Vector;
		var color  : Color;
		var i      : int;

		config = CowRageConfig();
		for ( i = 0; i < bones.Size(); i += 1 )
		{
			if ( !GetPlace( config, i, begin, end ) )
				continue;
			color = Color( 128, 128, 128 );
			if ( attacking && i == hitPart && theGame.GetEngineTimeAsSeconds() < hitEnd )
			{
				color = Color( 255, 0, 0 );
				frame.DrawText( NameToString( config.colliderBones[i] ), end, color );
			}
			else if ( attacking )
				color = Color( 255, 255, 0 );
			DrawCapsule( frame, begin, end, config.colliderSizes[i], color );
		}
	}

	private function DrawCapsule( frame : CScriptedRenderFrame, begin : Vector, end : Vector, size : float, color : Color )
	{
		var dir   : Vector;
		var side  : Vector;
		var other : Vector;

		frame.DrawSphere( begin, size, color );
		frame.DrawSphere( end, size, color );
		dir = end - begin;
		dir.W = 0.0f;
		if ( VecLength( dir ) < 0.01f )
			return;
		dir = VecNormalize( dir );
		if ( AbsF( dir.Z ) < 0.9f )
			side = VecNormalize( VecCross( dir, Vector( 0.0f, 0.0f, 1.0f ) ) ) * size;
		else
			side = VecNormalize( VecCross( dir, Vector( 1.0f, 0.0f, 0.0f ) ) ) * size;
		other = VecCross( dir, side );
		frame.DrawLine( begin + side, end + side, color );
		frame.DrawLine( begin - side, end - side, color );
		frame.DrawLine( begin + other, end + other, color );
		frame.DrawLine( begin - other, end - other, color );
	}
}

function CowRageDot( a : Vector, b : Vector ) : float
{
	return a.X * b.X + a.Y * b.Y + a.Z * b.Z;
}

// The shortest distance between two pieces of lines. The second one, Geralt, must not be a point.
function CowRageLinesDistance( a : Vector, b : Vector, c : Vector, d : Vector ) : float
{
	var first  : Vector;
	var second : Vector;
	var from   : Vector;
	var aa     : float;
	var bb     : float;
	var ab     : float;
	var af     : float;
	var bf     : float;
	var bottom : float;
	var s      : float;
	var t      : float;

	first = b - a;
	second = d - c;
	from = a - c;
	aa = CowRageDot( first, first );
	bb = MaxF( 0.0001f, CowRageDot( second, second ) );
	ab = CowRageDot( first, second );
	af = CowRageDot( first, from );
	bf = CowRageDot( second, from );
	bottom = aa * bb - ab * ab;
	s = 0.0f;
	if ( bottom > 0.000001f )
		s = ClampF( ( ab * bf - af * bb ) / bottom, 0.0f, 1.0f );
	t = ClampF( ( ab * s + bf ) / bb, 0.0f, 1.0f );
	s = 0.0f;
	if ( aa > 0.000001f )
		s = ClampF( ( t * ab - af ) / aa, 0.0f, 1.0f );
	from = from + first * s - second * t;
	return SqrtF( CowRageDot( from, from ) );
}
