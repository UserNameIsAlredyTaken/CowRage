// The mega cow: an ability of the squad, used once in MegaCooldown while all three cows are alive.
// The cow with the most health becomes the lower one, the other two run to it, play megacow_start_* and sit on it.
// The mega cow goes after Geralt as one cow, see LeadTower in cow_squad.ws, attacks MegaAttackCount times with MegaAttackPause
// between the attacks and falls apart. It also falls apart when the lower cow is killed: then the upper ones lose MegaFallDamage.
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

// The lower cow has been killed, the upper ones have fallen on the ground, see Break.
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

// Where the upper cows stand in the first frame of megacow_start_*, from the lower cow: X = to the right, Y = forward, m,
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
	private var phase     : int;			// 0 = there is no mega cow, 1 = the cows run to the lower one, 2 = they are at their places or in the tower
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
	private var loopAt        : float;				// when the walk is put under the start animation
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

	// All three cows are free. The lower one stays where it is and turns so that there is a place for the other two,
	// to Geralt if possible.
	public function Start( all : array< CNewNPC >, now : float ) : bool
	{
		var low     : int;
		var i       : int;
		var pos     : Vector;
		var first   : Vector;
		var second  : Vector;
		var heading : float;
		var turn    : float;
		var found   : bool;
		var other   : CNewNPC;

		nextTry = now + 1.0f;
		for ( i = 1; i < 3; i += 1 )
		{
			if ( all[i].GetStat( BCS_Vitality ) > all[low].GetStat( BCS_Vitality ) )
				low = i;
		}

		pos = all[low].GetWorldPosition();
		heading = VecHeading( thePlayer.GetWorldPosition() - pos );
		for ( i = 0; i < 24 && !found; i += 1 )
		{
			turn = 15.0f * ( ( i + 1 ) / 2 );
			if ( i % 2 == 1 )
				turn = -turn;
			first = StartPlace( pos, AngleNormalize( heading + turn ), 1 );
			second = StartPlace( pos, AngleNormalize( heading + turn ), 2 );
			found = IsFree( pos, first, all[low].GetRadius() ) && IsFree( pos, second, all[low].GetRadius() );
		}
		if ( !found )
		{
			if ( !noPlace )
				LogChannel( 'CowRage', "mega cow: no free place around cow " + all[low].cowRageSlot + ", the cows go on with the usual attacks and look again every second" );
			noPlace = true;
			return false;
		}
		noPlace = false;
		heading = AngleNormalize( heading + turn );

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
			headings.PushBack( AngleNormalize( heading + CowRageTowerStartPlace( i ).Z ) );
			ready.PushBack( false );
		}
		phase = 1;
		built = false;
		starting = false;
		attacking = false;
		standing = false;
		startAt = 0.0f;
		LogChannel( 'CowRage', "mega cow: the lower one is cow " + cows[0].cowRageSlot + ", health " + cows[0].GetStat( BCS_Vitality )
			+ ", the middle one is cow " + cows[1].cowRageSlot + ", health " + cows[1].GetStat( BCS_Vitality )
			+ ", the upper one is cow " + cows[2].cowRageSlot + ", health " + cows[2].GetStat( BCS_Vitality ) );
		return true;
	}

	private function StartPlace( pos : Vector, heading : float, role : int ) : Vector
	{
		var place : Vector;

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
		return built && cows.FindFirst( cow ) > 0;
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
		Hold();
		if ( starting )
			PlayStart( now, delta );
		else if ( !attacking && !thePlayer.IsAlive() )
			Break( "Geralt is dead" );
		else if ( attacking )
			Attack( cow, now, delta );
		else if ( CowRageMegaApproachTime() > 0.0f && now >= nextAttack + CowRageMegaApproachTime() )
			Break( "did not reach Geralt" );
	}

	// The bodies do not move here: the start animation begins where the cows stand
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
			cows[i].TeleportWithRotation( cows[0].GetWorldPosition(), cows[0].GetWorldRotation() );
			if ( !cows[i].CreateAttachment( cows[0] ) )
				LogChannel( 'CowRage', "mega cow: cow " + i + " was not attached" );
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
			blend = 0.0f;			// the entity of an upper cow has just been moved
			if ( i == 0 )
				blend = 0.2f;
			played = cows[i].CowRagePlaySlot( CowRageTowerStartAnim( i ), 'NPC_ANIM_SLOT', blend, 0.1f );
		}
		if ( played )
		{
			starting = true;
			startEnd = now + ( path.Size() - 1 ) / fps;
			loopAt = now + 0.5f;
			return;
		}

		LogChannel( 'CowRage', "mega cow: the animations megacow_start_1..3 did not start: they are not imported or have no path, the tower stands at once" );
		for ( i = 0; i < cows.Size(); i += 1 )
			cows[i].CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
		SetLoops();
		StartStand( now, 0.0f );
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
			return;
		starting = false;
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
			Break( "all attacks are made" );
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

	// Dodge, Quen and the reaction of Geralt are counted by the game as for any other hit, see CowRageTouchHit.
	// The damage is set in ReduceDamage.
	private function Hit( cow : CNewNPC, part : int, time : float )
	{
		var data   : CPreAttackEventData;
		var config : CCowRageConfig;

		config = CowRageConfig();
		data.attackName = CowRageColliderAttack();
		data.weaponSlot = 'r_weapon';
		data.hitReactionType = config.colliderReaction;		// the same numbers as in EHitReactionType
		data.swingType = (int)AST_Horizontal;
		data.swingDir = (int)ASD_LeftRight;
		data.Damage_Hostile = true;
		data.Can_Parry_Attack = config.colliderParry;
		data.canBeDodged = config.colliderDodge;
		LogChannel( 'CowRage', "mega cow: cow " + ( cow.cowRageTowerRole + 1 ) + " touched Geralt with " + config.colliderBones[part] + ", time " + time );
		cow.cowRageColliderDamage = CowRageColliderDamage();
		if ( attackKind == 1 )
		{
			cow.cowRageColliderDamage = CowRageMega2Damage();
			if ( cow.cowRageMegaAttack != '' )
			{
				data.attackName = cow.cowRageMegaAttack;
				data.Can_Parry_Attack = cow.cowRageMegaParry;
			}
		}
		cow.cowRageColliderHit = true;
		cow.CowRageTouchHit( thePlayer, data, CowRageTowerAttackAnim( attackKind, cow.cowRageTowerRole ), time );
		cow.cowRageColliderHit = false;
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

	// The cow leaves the tower or its tree is interrupted
	public function Leave( cow : CNewNPC )
	{
		if ( phase == 0 || cows.FindFirst( cow ) < 0 )
			return;
		if ( cow.IsAlive() )
			Break( "cow " + cow.cowRageSlot + " is interrupted" );
		else
			Break( "cow " + cow.cowRageSlot + " is killed" );
	}

	// The end of the ability: all cows are on the ground. A dead cow keeps its death animation.
	// The upper cows get to their places of the start animation, if they are free: three bodies do not fit in one point.
	public function Break( reason : string )
	{
		var i      : int;
		var now    : float;
		var killed : bool;
		var was    : bool;
		var pos    : Vector;
		var place  : Vector;
		var turn   : EulerAngles;

		if ( phase == 0 )
			return;
		now = theGame.GetEngineTimeAsSeconds();
		was = built;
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
			cows[i].CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
			cows[i].CowRageSetLoop( CowRageIdleAnim() );
			if ( i > 0 )
			{
				pos = cows[i].GetWorldPosition();
				turn = cows[i].GetWorldRotation();
				place = StartPlace( pos, cows[i].GetHeading(), i );
				if ( IsFree( pos, place, cows[i].GetRadius() ) )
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
