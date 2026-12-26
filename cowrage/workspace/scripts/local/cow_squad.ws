// Cow squad.
// When Geralt hits a cow, two more cows spawn next to it. From then on the three cows
// hold points around Geralt: same radius, equal angle between neighbours, recalculated every frame.
// Until it is hit, a cow uses its normal behavior trees.
// Squad cows are enemies for Geralt: combat mode, target lock, minimap.
// Attack series: the cows go one after another; each spins in place, flies in an arc to the
// point where Geralt was at takeoff, bounces back and rests. No animations yet.

// ---------------------------------------------------------------- settings

function CowRageRadius() : float			{ return 7.0f; }	// distance from Geralt to a point, m; in the game: cowradius(7)
function CowRageAngle() : float				{ return 50.0f; }	// angle between neighbouring cows, degrees; the hit cow is in the middle; in the game: cowangle(50)
function CowRageStartDistance() : float		{ return 1.15f; }	// a standing cow starts moving when farther than this from its point
function CowRageStopDistance() : float		{ return 0.5f; }	// close enough to the point, stop
function CowRageRunDistance() : float		{ return 4.0f; }	// start running when farther than this
function CowRageWalkDistance() : float		{ return 2.5f; }	// go back to walking when closer than this
function CowRageTurnAngle() : float			{ return 30.0f; }	// a standing cow turns to Geralt above this angle
function CowRageCombatDistance() : float	{ return 20.0f; }	// Geralt enters combat at this distance; the game uses 10, but the cows stand right at that limit
function CowRageForgetDistance() : float	{ return 40.0f; }	// farther than this a cow is no longer his opponent

function CowRageSpeed() : float				{ return 10.0f; }	// movement speed multiplier, 1 = normal
function CowRageBrakeDistance() : float		{ return 3.0f; }	// closer than this the multiplier goes down, otherwise the cow overshoots the point

function CowRageSeriesPause() : float		{ return 7.0f; }	// from the end of one attack series to the start of the next, s
function CowRageSeriesDelay() : float		{ return 1.0f; }	// between the starts of neighbouring cows in a series, s
function CowRageSpinTime() : float			{ return 1.5f; }	// preparation, s
function CowRageSpinTurns() : float			{ return 2.0f; }	// full turns during the preparation
function CowRageFlyTime() : float			{ return 0.5f; }	// flight one way, s
function CowRageFlyHeight() : float			{ return 2.5f; }	// top of the arc, m
function CowRageRestTime() : float			{ return 5.0f; }	// after landing: no walking, no attacks, s

function CowRageDamage() : float			{ return 700.0f; }	// one hit: 20% of Geralt's starting vitality (3500, "ConGeralt" in geralt_stats.xml)
function CowRageHitRadius() : float			{ return 1.5f; }	// Geralt is hit if he is this close to the landing point, m

function CowRageSword() : name				{ return 'NPC Rusty No Mans Land sword'; }	// held in the "r_weapon" slot of cow_base.w2ent

function CowRageRaiseAnim() : name			{ return 'rasing'; }	// played once when the fight starts, from cow_animation.w2anims
function CowRageRaiseTime() : float			{ return 1.33f; }	// length of that animation, s
// The sword appears at the 'sword' event placed on the timeline of that animation
function CowRageIdleAnim() : name			{ return 'combat_idle'; }	// repeated after it while the cow stands
function CowRageOnlyWalk() : bool			{ return true; }	// true: after the first animation the cow only walks, see CowRageWalkMode; false: squad points and jumps

function CowRageWalkAnim() : name			{ return 'walk_f'; }	// repeated while the cow walks to Geralt, made in place
function CowRageGeraltSpeed() : float		{ return 2.2f; }	// Geralt's walk in combat, m/s, measured in the game
function CowRageWalkPart() : float			{ return 0.7f; }	// speed of the cow, part of Geralt's; in the game: cowspeed(0.7)
function CowRageWalkAnimSpeed() : float		{ return 2.4f; }	// speed the steps of the animation are made for, m/s; the playback is adjusted to the real speed
function CowRageWalkMode() : int			{ return 0; }		// 0: the cow holds its point around Geralt; 1: walks to Geralt; 2: test, forward - right - back - left in a circle
function CowRageClearance() : float			{ return 2.5f; }	// on the way to its point the cow goes around Geralt at this distance, m
function CowRageWalkTestTime() : float		{ return 2.0f; }	// how long the cow walks in each direction in the test, s
function CowRageWalkBackAnim() : name		{ return 'walk_b'; }
function CowRageWalkBackAnimSpeed() : float	{ return 2.4f; }	// same as CowRageWalkAnimSpeed
function CowRageWalkRightAnim() : name		{ return 'walk_r'; }
function CowRageWalkRightAnimSpeed() : float	{ return 2.1f; }
function CowRageWalkLeftAnim() : name		{ return 'walk_l'; }
function CowRageWalkLeftAnimSpeed() : float	{ return 2.1f; }
function CowRageWalkStop() : float			{ return 2.0f; }	// the cow stops this close to Geralt, m
function CowRageWalkStart() : float			{ return 2.5f; }	// and walks again when he is farther than this, m
function CowRageWalkTurn() : float			{ return 180.0f; }	// turning speed, degrees per second

function CowRageAttackAnim() : name			{ return 'cow_attack_sword_simple'; }	// played by cowattack; its path comes from Blender, see cow_paths.ws
function CowRagePathCatchUp() : float		{ return 3.0f; }	// a cow that was held back by an obstacle returns to its path at most this much faster, m/s
function CowRageAttackDistance() : float	{ return 2.0f; }	// a cow comes this close to Geralt and strikes, m
function CowRageAttackCooldown() : float	{ return 5.0f; }	// from the end of one cow's strike to the start of the next cow's approach, s
function CowRageAttackAim() : float			{ return 15.0f; }	// the strike starts only when Geralt is within this angle from the direction of the cow, degrees
function CowRageApproachTime() : float		{ return 10.0f; }	// a cow that could not reach Geralt in this time gives up and the turn passes on, s
function CowRageShowZones() : bool			{ return true; }	// draw the damage zone of the cows, see attack_zone.ws

// ---------------------------------------------------------------- console commands

// Values given in the game console, 0 = use the setting above. They last until the game is stopped.
@addField(CR4Player)
var cowRageRadius : float;

@addField(CR4Player)
var cowRageAngle : float;

@addField(CR4Player)
var cowRageWalkPart : float;

function CowRageRadiusNow() : float
{
	if ( thePlayer.cowRageRadius > 0.0f )
		return thePlayer.cowRageRadius;
	return CowRageRadius();
}

function CowRageAngleNow() : float
{
	if ( thePlayer.cowRageAngle > 0.0f )
		return thePlayer.cowRageAngle;
	return CowRageAngle();
}

function CowRageWalkPartNow() : float
{
	if ( thePlayer.cowRageWalkPart > 0.0f )
		return thePlayer.cowRageWalkPart;
	return CowRageWalkPart();
}

function CowRageShowValues()
{
	var text : string;

	text = "cows: angle " + CowRageAngleNow() + ", radius " + CowRageRadiusNow() + ", speed " + CowRageWalkPartNow();
	theGame.GetGuiManager().ShowNotification( text );
	LogChannel( 'CowRage', text );
}

// Without a number the command returns to the setting from this file
exec function cowangle( optional degrees : float )
{
	var geralt : CR4Player;

	geralt = thePlayer;
	geralt.cowRageAngle = degrees;
	CowRageShowValues();
}

exec function cowradius( optional meters : float )
{
	var geralt : CR4Player;

	geralt = thePlayer;
	geralt.cowRageRadius = meters;
	CowRageShowValues();
}

exec function cowspeed( optional part : float )
{
	var geralt : CR4Player;

	geralt = thePlayer;
	geralt.cowRageWalkPart = part;
	CowRageShowValues();
}

// One attack of one cow: 0 is the cow that was hit, 1 and 2 are the others
exec function cowattack( optional slot : int )
{
	var cows : array< CNewNPC >;
	var cow  : CNewNPC;
	var path : array< Vector >;
	var i    : int;

	if ( CowRagePath( CowRageAttackAnim(), path ) <= 0.0f )
	{
		theGame.GetGuiManager().ShowNotification( "cows: no path for the animation " + CowRageAttackAnim() );
		return;
	}

	theGame.GetNPCsByTag( 'cow', cows );
	for ( i = 0; i < cows.Size(); i += 1 )
	{
		cow = cows[i];
		if ( cow.cowRageSquad && cow.cowRageSlot == slot && cow.IsAlive() )
			cow.cowRageAttackOrder = true;
	}
}

// ---------------------------------------------------------------- squad

class CCowRageSquad
{
	private var baseAngle   : float;		// world direction of slot 0, does not follow Geralt's rotation
	private var cows        : array< CNewNPC >;
	private var series      : int;			// number of the current attack series, 0 = none yet
	private var seriesStart : float;
	private var nextSeries  : float;		// when the next series starts
	private var attacker    : CNewNPC;		// the cow whose turn it is now, NULL = none
	private var turn        : int;			// index of the cow that goes next
	private var nextAttack  : float;		// when the next cow may go

	public function Setup( angle : float )
	{
		baseAngle = angle;
		nextSeries = theGame.GetEngineTimeAsSeconds() + CowRageSeriesPause();
		nextAttack = theGame.GetEngineTimeAsSeconds() + CowRageAttackCooldown();
	}

	// Every waiting cow asks this each frame. True = this cow goes to attack now and must call EndTurn later.
	// The cows go one after another; those that cannot fight at the moment are skipped.
	public function StartTurn( cow : CNewNPC, now : float ) : bool
	{
		var i     : int;
		var index : int;

		if ( attacker )
		{
			// killed or knocked down on the way
			if ( !IsReady( attacker, now ) )
				EndTurn( attacker, now );
			return false;
		}

		if ( now < nextAttack || !thePlayer.IsAlive() )
			return false;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			index = turn + i;
			if ( index >= cows.Size() )
				index -= cows.Size();

			if ( IsReady( cows[index], now ) )
			{
				if ( cows[index] != cow )
					return false;

				attacker = cow;
				turn = index + 1;
				if ( turn >= cows.Size() )
					turn = 0;
				return true;
			}
		}
		return false;
	}

	public function EndTurn( cow : CNewNPC, now : float )
	{
		if ( attacker != cow )
			return;

		attacker = NULL;
		nextAttack = now + CowRageAttackCooldown();
	}

	private function IsReady( cow : CNewNPC, now : float ) : bool
	{
		return cow && cow.IsAlive() && cow.cowRageRaised && now - cow.cowRageLastTick < 1.0f;
	}

	public function AddCow( cow : CNewNPC )
	{
		cows.PushBack( cow );
	}

	// Is it this cow's turn to attack? Dead cows are skipped, so they leave no gap in a series.
	public function IsTurn( cow : CNewNPC, now : float ) : bool
	{
		var i     : int;
		var alive : int;
		var order : int;
		var due   : float;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] == cow )
				order = alive;
			if ( cows[i] && cows[i].IsAlive() )
				alive += 1;
		}

		if ( now >= nextSeries )
		{
			series += 1;
			seriesStart = now;
			nextSeries = now + CowRageSeriesDelay() * ( alive - 1 ) + CowRageSpinTime() + 2.0f * CowRageFlyTime() + CowRageSeriesPause();
		}

		if ( series == 0 || cow.cowRageSeries == series )
			return false;

		// a cow that missed its turn (knocked down, stunned) skips the series
		due = seriesStart + CowRageSeriesDelay() * order;
		return now >= due && now < due + 2.0f;
	}

	public function GetSeries() : int
	{
		return series;
	}

	public function GetSlotAngle( slot : int ) : float
	{
		// slot 0 in the middle, 1 and 2 on its sides
		if ( slot == 2 )
			return AngleNormalize( baseAngle - CowRageAngleNow() );
		return AngleNormalize( baseAngle + CowRageAngleNow() * slot );
	}

	// Point for the slot at this moment. Returns false if there is no free place near it.
	public function GetPoint( slot : int, out point : Vector ) : bool
	{
		var world   : CWorld;
		var pos     : Vector;
		var safePos : Vector;
		var z       : float;

		world = theGame.GetWorld();
		pos = thePlayer.GetWorldPosition() + VecFromHeading( GetSlotAngle( slot ) ) * CowRageRadiusNow();

		if ( world.NavigationComputeZ( pos, pos.Z - 10.0f, pos.Z + 10.0f, z ) )
			pos.Z = z;

		if ( world.NavigationCircleTest( pos, 1.0f ) )
		{
			point = pos;
			return true;
		}

		if ( world.NavigationFindSafeSpot( pos, 1.0f, 10.0f, safePos ) )
		{
			point = safePos;
			return true;
		}

		return false;
	}
}

// ---------------------------------------------------------------- cow data

@addField(CNewNPC)
var cowRageSquad : CCowRageSquad;		// NULL = ordinary cow

@addField(CNewNPC)
var cowRageSlot : int;

@addField(CNewNPC)
var cowRageBehaviorId : int;

@addField(CNewNPC)
var cowRageLastTick : float;			// when the squad task was last running

@addField(CNewNPC)
var cowRageSeries : int;				// last attack series this cow took part in

@addField(CNewNPC)
var cowRageRestUntil : float;

@addField(CNewNPC)
var cowRageSwordTries : int;

@addField(CNewNPC)
var cowRageSwordTime : bool;			// the 'sword' animation event has fired

@addField(CNewNPC)
var cowRageRaised : bool;				// the first animation has been played

@addField(CNewNPC)
var cowRageLoop : name;				// the looped animation that is on now, '' = none

@addField(CNewNPC)
var cowRageAttackOrder : bool;			// set by cowattack

// ---------------------------------------------------------------- hit and split

@wrapMethod(CNewNPC)
function ReactToBeingHit( damageAction : W3DamageAction, optional buffNotApplied : bool ) : bool
{
	var ret : bool;

	ret = wrappedMethod( damageAction, buffNotApplied );

	if ( HasTag( 'cow' ) && !cowRageSquad && IsAlive() && damageAction.attacker == thePlayer && damageAction.DealsAnyDamage() )
		CowRageSplit();

	return ret;
}

@addMethod(CNewNPC)
function CowRageSplit()
{
	var squad    : CCowRageSquad;
	var template : CEntityTemplate;
	var copy     : CNewNPC;
	var pos      : Vector;
	var safePos  : Vector;
	var i        : int;

	squad = new CCowRageSquad in thePlayer;
	squad.Setup( VecHeading( GetWorldPosition() - thePlayer.GetWorldPosition() ) );
	CowRageJoin( squad, 0 );

	template = (CEntityTemplate)LoadResource( "cow" );
	if ( !template )
	{
		LogChannel( 'CowRage', "cow template not found" );
		return;
	}

	for ( i = 1; i < 3; i += 1 )
	{
		// each copy appears on the side of its own point
		pos = GetWorldPosition() + VecFromHeading( squad.GetSlotAngle( i ) ) * 2.5f;
		if ( theGame.GetWorld().NavigationFindSafeSpot( pos, 1.0f, 5.0f, safePos ) )
			pos = safePos;

		copy = (CNewNPC)theGame.CreateEntity( template, pos, GetWorldRotation() );
		if ( copy )
			copy.CowRageJoin( squad, i );
		else
			LogChannel( 'CowRage', "cow was not created" );
	}
}

@addMethod(CNewNPC)
function CowRageJoin( squad : CCowRageSquad, slot : int )
{
	cowRageSquad = squad;
	cowRageSlot = slot;
	squad.AddCow( this );
	SetAttitude( thePlayer, AIA_Hostile );
	CowRageUpdateEnemy();
	AddAnimEventCallback( 'sword', 'OnAnimEvent_CowRageSword' );
	CowRageTakeControl();
	AddTimer( 'CowRageWatchdogTimer', 1.0f, true );
	if ( CowRageShowZones() )
		CowRageShowZone();
}

@addMethod(CNewNPC)
event OnAnimEvent_CowRageSword( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( cowRageSwordTime )
		return false;

	cowRageSwordTime = true;
	CowRageGiveSword();
}

// Puts the sword into the "r_weapon" slot. Called again by the watchdog until the cow holds it:
// a cow that has just been created may not be ready to take it at once.
@addMethod(CNewNPC)
function CowRageGiveSword()
{
	var inv : CInventoryComponent;
	var ids : array< SItemUniqueId >;

	if ( !cowRageSwordTime || cowRageSwordTries > 5 )
		return;

	inv = GetInventory();
	if ( !inv )
		return;

	ids = inv.GetItemsIds( CowRageSword() );
	if ( ids.Size() == 0 )
		ids = inv.AddAnItem( CowRageSword(), 1, true, true );

	if ( ids.Size() > 0 && inv.IsItemHeld( ids[0] ) )
		return;

	cowRageSwordTries += 1;
	if ( cowRageSwordTries > 5 )
		LogChannel( 'CowRage', "the cow could not take the sword" );
	else if ( ids.Size() > 0 )
		inv.MountItem( ids[0], true );
}

// Replaces the normal trees (flee, eat, wander) with the squad tree
@addMethod(CNewNPC)
function CowRageTakeControl()
{
	var squadTree : CAICowSquadAction;

	squadTree = new CAICowSquadAction in this;
	squadTree.OnCreated();
	cowRageLastTick = theGame.GetEngineTimeAsSeconds();
	cowRageBehaviorId = ForceAIBehavior( squadTree, BTAP_AboveCombat );
}

// Keeps this cow on the list of Geralt's opponents while it is near
@addMethod(CNewNPC)
function CowRageUpdateEnemy()
{
	var geralt  : CR4Player;
	var enemies : array< CActor >;
	var listed  : bool;
	var near    : bool;

	geralt = thePlayer;
	enemies = geralt.GetHostileEnemies();
	listed = enemies.Contains( this );
	near = IsAlive() && VecDistance( GetWorldPosition(), thePlayer.GetWorldPosition() ) < CowRageForgetDistance();

	if ( near )
	{
		// player states reset this value to 10, so it is set again every second
		if ( geralt.findMoveTargetDistMin < CowRageCombatDistance() )
			geralt.findMoveTargetDistMin = CowRageCombatDistance();

		if ( !listed )
			geralt.OnBecomeAwareAndCanAttack( this );
	}
	else if ( listed )
	{
		// other squad cows raise it again within a second
		if ( geralt.findMoveTargetDistMin == CowRageCombatDistance() )
			geralt.findMoveTargetDistMin = 10.0f;

		geralt.OnBecomeUnawareOrCannotAttack( this );
	}
}

// The squad tree can be interrupted (knockdown, stun). If it is silent for 3 seconds, start it again.
@addMethod(CNewNPC)
timer function CowRageWatchdogTimer( delta : float, id : int )
{
	CowRageUpdateEnemy();

	if ( !IsAlive() )
	{
		RemoveTimer( 'CowRageWatchdogTimer' );
		CancelAIBehavior( cowRageBehaviorId );
		return;
	}

	CowRageGiveSword();

	if ( theGame.GetEngineTimeAsSeconds() - cowRageLastTick > 3.0f )
	{
		LogChannel( 'CowRage', "squad tree is not running, starting it again" );
		CancelAIBehavior( cowRageBehaviorId );
		CowRageTakeControl();
	}
}

// The engine repeats the animation by itself, without a gap between the repeats.
// It lies over the behavior graph of the cow, so it has to be taken off in the end: '' does that.
@addMethod(CNewNPC)
function CowRageSetLoop( animation : name )
{
	var component : CAnimatedComponent;

	if ( cowRageLoop == animation )
		return;

	component = GetRootAnimatedComponent();
	if ( !component )
		return;

	if ( animation != '' )
		component.PlayAnimationOnSkeleton( animation, 0.0f, true, true, 1.0f, false );
	else
		component.PlayAnimationOnSkeleton( cowRageLoop, 0.0f, true, false, 0.0f, false );

	cowRageLoop = animation;
	LogChannel( 'CowRage', "looped animation: " + animation );
}

// ---------------------------------------------------------------- squad tree

// The tree has a single node that runs CBTTaskCowSquad.
// Orders to move must come from inside a tree: the engine rejects them from timers.
class CAICowSquadAction extends IAIActionTree
{
	default aiTreeName = "gameplay\trees\scripted_actions\cow_squad.w2behtree";
}

class CBTTaskCowSquad extends IBehTreeTask
{
	var moving     : bool;
	var moveType   : EMoveType;
	var retryDelay : float;			// pause before giving the next order
	var stuckTime  : float;
	var stuckPos   : Vector;
	var lookTime   : float;			// time left until the look-at is renewed
	var speedOn    : bool;
	var speedId    : int;
	var flying     : bool;
	var wasPhysical : bool;			// physical movement state before the flight

	latent function Main() : EBTNodeStatus
	{
		var npc   : CNewNPC;
		var now   : float;
		var last  : float;
		var point : Vector;

		npc = GetNPC();
		moving = false;
		retryDelay = 0.0f;
		lookTime = 0.0f;
		last = theGame.GetEngineTimeAsSeconds();
		SetIsInCombat( true );

		if ( !npc.cowRageRaised )
			Raise( npc );

		if ( CowRageOnlyWalk() )
		{
			if ( CowRageWalkMode() == 0 )
				HoldPoint( npc );
			else if ( CowRageWalkMode() == 1 )
				WalkToGeralt( npc );
			else
				WalkTest( npc );
		}

		last = theGame.GetEngineTimeAsSeconds();
		while ( npc.IsAlive() && npc.cowRageSquad )
		{
			now = theGame.GetEngineTimeAsSeconds();
			npc.cowRageLastTick = now;
			retryDelay -= now - last;

			if ( CanAttack( npc, now ) )
			{
				Attack( npc );
				now = theGame.GetEngineTimeAsSeconds();
			}
			else if ( now < npc.cowRageRestUntil )
				Look( npc, now - last );	// rest: only the head moves
			else if ( npc.cowRageSquad.GetPoint( npc.cowRageSlot, point ) )
				Update( npc, point, now - last );
			else
				Watch( npc, now - last );	// nowhere to go: stand and watch

			last = now;
			SleepOneFrame();
		}

		return BTNS_Completed;
	}

	function OnDeactivate()
	{
		var npc : CNewNPC;

		npc = GetNPC();
		npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
		npc.CowRageSetLoop( '' );
		SetIsInCombat( false );
		ResetSpeed( GetNPC() );
		SetFlying( GetNPC(), false );
		GetNPC().ActionCancelAll();
		GetNPC().DisableLookAt();
	}

	// ------------------------------------------------ start of the fight

	// If this is interrupted (knockdown, stun), the animation is played again when the tree restarts.
	private latent function Raise( npc : CNewNPC )
	{
		var start   : float;
		var time    : float;
		var frame   : float;
		var fadeOut : float;
		var playing : bool;

		// the idle animation follows at once, so there must be no blend to the normal pose
		if ( !CowRageOnlyWalk() )
			fadeOut = 0.2f;

		npc.ActionCancelAll();

		// a cow that has just been created may not be ready to play it at once
		start = theGame.GetEngineTimeAsSeconds();
		while ( !playing && time < 1.0f && npc.IsAlive() )
		{
			playing = npc.ActionPlaySlotAnimationAsync( 'NPC_ANIM_SLOT', CowRageRaiseAnim(), 0.2f, fadeOut );
			if ( !playing )
				SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			time = npc.cowRageLastTick - start;
		}

		if ( !playing )
			LogChannel( 'CowRage', "the first animation did not start" );

		start = theGame.GetEngineTimeAsSeconds();
		time = 0.0f;
		while ( time + frame < CowRageRaiseTime() && npc.IsAlive() )
		{
			SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			frame = npc.cowRageLastTick - start - time;
			time += frame;
		}

		if ( playing && npc.IsAlive() && !npc.cowRageSwordTime )
			LogChannel( 'CowRage', "no 'sword' event in the first animation, the cow has no sword" );

		npc.cowRageRaised = true;
	}

	// ------------------------------------------------ hold the point

	// The cow faces Geralt all the time and walks to its own point around him, straight, every frame.
	// The animation is chosen by the direction of the walk relative to the body.
	// When its turn comes, the cow walks straight to Geralt, strikes and goes back to its point.
	private latent function HoldPoint( npc : CNewNPC )
	{
		var mover    : CMovementAdjustor;
		var point    : Vector;
		var toPoint  : Vector;
		var toGeralt : Vector;
		var dir      : Vector;
		var turn     : EulerAngles;
		var angle    : float;
		var dist     : float;
		var speed    : float;
		var newSpeed : float;
		var now      : float;
		var last     : float;
		var delta    : float;
		var step     : int;			// same numbers as in StartStep
		var newStep  : int;
		var hasPoint : bool;
		var walking  : bool;
		var going    : bool;		// it is this cow's turn: it walks to Geralt
		var strike   : bool;
		var giveUp   : float;		// when the approach is stopped
		var toHero   : float;
		var stopAt   : float;
		var startAt  : float;

		var checkTime : float;
		var checkCow  : Vector;

		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		npc.ActionCancelAll();
		npc.CowRageSetLoop( CowRageIdleAnim() );
		last = theGame.GetEngineTimeAsSeconds();
		npc.cowRageSquad.EndTurn( npc, last );		// if the attack was interrupted

		while ( npc.IsAlive() && npc.cowRageSquad )
		{
			SleepOneFrame();
			now = theGame.GetEngineTimeAsSeconds();
			npc.cowRageLastTick = now;
			delta = now - last;
			last = now;
			if ( delta <= 0.0f )
				continue;

			if ( !going && npc.cowRageSquad.StartTurn( npc, now ) )
			{
				going = true;
				giveUp = now + CowRageApproachTime();
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": goes to attack" );
			}
			else if ( going && ( now >= giveUp || !thePlayer.IsAlive() ) )
			{
				going = false;
				npc.cowRageSquad.EndTurn( npc, now );
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": did not reach Geralt" );
			}

			toGeralt = thePlayer.GetWorldPosition() - npc.GetWorldPosition();
			toGeralt.Z = 0.0f;
			toHero = VecLength( toGeralt );
			strike = going && toHero <= CowRageAttackDistance() + 0.02f
				&& ( toHero <= 0.1f || AbsF( AngleDistance( VecHeading( toGeralt ), npc.GetHeading() ) ) <= CowRageAttackAim() );

			if ( strike || npc.cowRageAttackOrder )
			{
				npc.cowRageAttackOrder = false;
				going = false;
				walking = false;
				ResetSpeed( npc );
				PlayWithPath( npc, CowRageAttackAnim() );
				npc.CowRageSetLoop( CowRageIdleAnim() );
				last = theGame.GetEngineTimeAsSeconds();
				npc.cowRageSquad.EndTurn( npc, last );
				continue;
			}

			if ( toHero > 0.1f )
			{
				angle = AngleDistance( VecHeading( toGeralt ), npc.GetHeading() );
				turn.Yaw = ClampF( angle / delta, -CowRageWalkTurn(), CowRageWalkTurn() );
				mover.AddOneFrameRotationVelocity( turn );
			}

			if ( going )
			{
				hasPoint = true;
				dist = toHero - CowRageAttackDistance();
				stopAt = 0.0f;
				startAt = 0.01f;
			}
			else
			{
				hasPoint = thePlayer.IsAlive() && npc.cowRageSquad.GetPoint( npc.cowRageSlot, point );
				toPoint = point - npc.GetWorldPosition();
				toPoint.Z = 0.0f;
				dist = VecLength( toPoint );
				stopAt = CowRageStopDistance();
				startAt = CowRageStartDistance();
			}

			if ( walking && ( !hasPoint || dist <= stopAt ) )
			{
				walking = false;
				ResetSpeed( npc );
				npc.CowRageSetLoop( CowRageIdleAnim() );
			}

			if ( !hasPoint || ( !walking && dist < startAt ) )
				continue;

			if ( going )
				dir = toGeralt * ( 1.0f / toHero );
			else
				dir = AroundGeralt( toPoint * ( 1.0f / dist ), toGeralt );
			newStep = ChooseStep( npc, dir, step, walking );
			newSpeed = CowRageGeraltSpeed() * CowRageWalkPartNow();
			if ( !walking )
			{
				checkTime = now;
				checkCow = npc.GetWorldPosition();
			}
			if ( !walking || newStep != step || newSpeed != speed )
			{
				walking = true;
				step = newStep;
				speed = newSpeed;
				StartStep( npc, step, speed );
			}
			mover.AddOneFrameTranslationVelocity( dir * speed );

			// real numbers, to compare with the settings
			if ( now - checkTime >= 2.0f )
			{
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": moved " + VecDistance2D( npc.GetWorldPosition(), checkCow ) / ( now - checkTime )
					+ " m/s, must be " + speed + "; to the point " + dist + " m, to Geralt " + VecLength( toGeralt ) + " m" );
				checkTime = now;
				checkCow = npc.GetWorldPosition();
			}
		}

		ResetSpeed( npc );
		npc.CowRageSetLoop( '' );
	}

	// Plays the animation once and leads the cow along the path made in Blender for it.
	// The path starts from the place and direction the cow has now. Every frame the cow is sent to the place
	// where it must be by the end of that frame, so errors do not add up. Obstacles still stop it.
	private latent function PlayWithPath( npc : CNewNPC, animation : name )
	{
		var mover    : CMovementAdjustor;
		var path     : array< Vector >;
		var home     : Vector;
		var front    : Vector;
		var right    : Vector;
		var pos      : Vector;
		var next     : Vector;
		var error    : Vector;
		var velocity : Vector;
		var turn     : EulerAngles;
		var fps      : float;
		var length   : float;
		var heading  : float;
		var start    : float;
		var time     : float;
		var newTime  : float;
		var delta    : float;
		var maxError : float;
		var data     : CPreAttackEventData;
		var hasEvent : bool;

		fps = CowRagePath( animation, path );
		if ( fps <= 0.0f || path.Size() < 2 )
			return;

		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		length = ( path.Size() - 1 ) / fps;
		home = npc.GetWorldPosition();
		heading = npc.GetHeading();
		front = VecFromHeading( heading );
		right.X = front.Y;
		right.Y = -front.X;

		npc.CowRageSetLoop( animation );
		start = theGame.GetEngineTimeAsSeconds();

		// stops one frame before the end: the engine would begin the animation again
		while ( time + delta < length && npc.IsAlive() )
		{
			SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			newTime = npc.cowRageLastTick - start;
			delta = newTime - time;
			time = newTime;
			if ( npc.GetCurrentAttackData( data ) )
				hasEvent = true;
			if ( delta <= 0.0f )
				continue;

			// where the cow must be now and how far it is from there
			pos = PathPoint( path, time * fps );
			error = home + right * pos.X + front * pos.Y - npc.GetWorldPosition();
			error.Z = 0.0f;
			maxError = MaxF( maxError, VecLength( error ) );

			// the way for the coming frame and the correction
			next = PathPoint( path, ( time + delta ) * fps );
			velocity = error * ( 1.0f / delta );
			if ( VecLength( velocity ) > CowRagePathCatchUp() )
				velocity = velocity * ( CowRagePathCatchUp() / VecLength( velocity ) );
			velocity += ( right * ( next.X - pos.X ) + front * ( next.Y - pos.Y ) ) * ( 1.0f / delta );
			mover.AddOneFrameTranslationVelocity( velocity );

			turn.Yaw = AngleDistance( heading + next.Z, npc.GetHeading() ) / delta;
			mover.AddOneFrameRotationVelocity( turn );
		}

		if ( !hasEvent )
			LogChannel( 'CowRage', "the attack event did not come from " + animation + ", there was no damage" );

		// real numbers, to compare with the path
		pos = npc.GetWorldPosition() - home;
		next = path[ path.Size() - 1 ];
		LogChannel( 'CowRage', "path " + animation + ": forward " + ( pos.X * front.X + pos.Y * front.Y ) + " m, must be " + next.Y
			+ "; right " + ( pos.X * right.X + pos.Y * right.Y ) + " m, must be " + next.X + "; largest error " + maxError + " m" );
	}

	// Between two frames the place is counted proportionally
	private function PathPoint( out path : array< Vector >, frame : float ) : Vector
	{
		var i : int;

		i = FloorF( frame );
		if ( i >= path.Size() - 1 )
			return path[ path.Size() - 1 ];
		return path[i] + ( path[ i + 1 ] - path[i] ) * ( frame - i );
	}

	// If Geralt is close and in the way, the direction bends along a circle around him.
	private function AroundGeralt( dir : Vector, toGeralt : Vector ) : Vector
	{
		var side    : Vector;
		var res     : Vector;
		var dist    : float;
		var ahead   : float;
		var lateral : float;
		var bend    : float;		// 0 = straight, 1 = no approach to Geralt at all

		dist = VecLength( toGeralt );
		if ( dist < 0.1f || dist >= CowRageClearance() )
			return dir;

		toGeralt = toGeralt * ( 1.0f / dist );
		ahead = dir.X * toGeralt.X + dir.Y * toGeralt.Y;
		if ( ahead <= 0.0f )
			return dir;

		side.X = toGeralt.Y;
		side.Y = -toGeralt.X;
		lateral = dir.X * side.X + dir.Y * side.Y;

		// grows smoothly over half a meter, otherwise the direction would shake at the border
		bend = MinF( 1.0f, ( CowRageClearance() - dist ) / 0.5f );
		if ( lateral >= 0.0f )
			lateral = MaxF( lateral, bend );
		else
			lateral = MinF( lateral, -bend );

		res = toGeralt * ( ahead * ( 1.0f - bend ) ) + side * lateral;
		return res * ( 1.0f / VecLength( res ) );
	}

	// 0 = forward, 1 = right, 2 = back, 3 = left.
	// The current direction is kept up to 55 degrees, not 45, so that two animations do not flicker on a diagonal.
	private function ChooseStep( npc : CNewNPC, dir : Vector, step : int, walking : bool ) : int
	{
		var face  : Vector;
		var front : float;
		var side  : float;
		var kept  : float;

		face = npc.GetHeadingVector();
		front = dir.X * face.X + dir.Y * face.Y;
		side = dir.X * face.Y - dir.Y * face.X;

		if ( step == 0 )
			kept = front;
		else if ( step == 1 )
			kept = side;
		else if ( step == 2 )
			kept = -front;
		else
			kept = -side;

		if ( walking && kept > 0.57f )
			return step;

		if ( AbsF( front ) >= AbsF( side ) )
		{
			if ( front >= 0.0f )
				return 0;
			return 2;
		}
		if ( side >= 0.0f )
			return 1;
		return 3;
	}

	// ------------------------------------------------ walk to Geralt

	// The animations are made in place, so the cow is moved here, every frame, straight to Geralt.
	private latent function WalkToGeralt( npc : CNewNPC )
	{
		var mover    : CMovementAdjustor;
		var toGeralt : Vector;
		var velocity : Vector;
		var turn     : EulerAngles;
		var angle    : float;
		var dist     : float;
		var speed    : float;
		var now      : float;
		var last     : float;
		var delta    : float;
		var walking  : bool;

		var checkTime : float;
		var checkCow  : Vector;
		var checkHero : Vector;

		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		speed = CowRageGeraltSpeed() * CowRageWalkPart();
		npc.ActionCancelAll();
		npc.CowRageSetLoop( CowRageIdleAnim() );
		last = theGame.GetEngineTimeAsSeconds();

		while ( npc.IsAlive() && npc.cowRageSquad )
		{
			SleepOneFrame();
			now = theGame.GetEngineTimeAsSeconds();
			npc.cowRageLastTick = now;
			delta = now - last;
			last = now;
			if ( delta <= 0.0f )
				continue;

			toGeralt = thePlayer.GetWorldPosition() - npc.GetWorldPosition();
			toGeralt.Z = 0.0f;
			dist = VecLength( toGeralt );

			if ( walking && ( dist <= CowRageWalkStop() || !thePlayer.IsAlive() ) )
			{
				walking = false;
				ResetSpeed( npc );
				npc.CowRageSetLoop( CowRageIdleAnim() );
			}
			else if ( !walking && dist >= CowRageWalkStart() && thePlayer.IsAlive() )
			{
				walking = true;
				npc.CowRageSetLoop( CowRageWalkAnim() );
				SetPlayback( npc, speed / CowRageWalkAnimSpeed() );
				checkTime = now;
				checkCow = npc.GetWorldPosition();
				checkHero = thePlayer.GetWorldPosition();
			}

			if ( dist > 0.1f )
			{
				angle = AngleDistance( VecHeading( toGeralt ), npc.GetHeading() );
				turn.Yaw = ClampF( angle / delta, -CowRageWalkTurn(), CowRageWalkTurn() );
				mover.AddOneFrameRotationVelocity( turn );
			}

			if ( walking )
			{
				velocity = toGeralt * ( speed / dist );
				mover.AddOneFrameTranslationVelocity( velocity );

				// real speeds, to compare with the settings
				if ( now - checkTime >= 2.0f )
				{
					LogChannel( 'CowRage', "speed, m/s: cow " + VecDistance2D( npc.GetWorldPosition(), checkCow ) / ( now - checkTime )
						+ ", must be " + speed + ", Geralt " + VecDistance2D( thePlayer.GetWorldPosition(), checkHero ) / ( now - checkTime ) );
					checkTime = now;
					checkCow = npc.GetWorldPosition();
					checkHero = thePlayer.GetWorldPosition();
				}
			}
		}

		ResetSpeed( npc );
		npc.CowRageSetLoop( '' );
	}

	// Test: forward, right, back, left and again. The cow faces Geralt all the time, the directions are counted from that.
	private latent function WalkTest( npc : CNewNPC )
	{
		var mover    : CMovementAdjustor;
		var toGeralt : Vector;
		var dir      : Vector;
		var turn     : EulerAngles;
		var angle    : float;
		var dist     : float;
		var speed    : float;
		var now      : float;
		var last     : float;
		var delta    : float;
		var step     : int;			// 0 = forward, 1 = right, 2 = back, 3 = left
		var stepEnd  : float;
		var started  : bool;

		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		speed = CowRageGeraltSpeed() * CowRageWalkPart();
		npc.ActionCancelAll();
		last = theGame.GetEngineTimeAsSeconds();

		while ( npc.IsAlive() && npc.cowRageSquad )
		{
			toGeralt = thePlayer.GetWorldPosition() - npc.GetWorldPosition();
			toGeralt.Z = 0.0f;
			dist = VecLength( toGeralt );

			// the next direction: the time is over, or there is no more room in front
			if ( !started )
			{
				started = true;
				StartStep( npc, step, speed );
				stepEnd = last + CowRageWalkTestTime();
			}
			else if ( last >= stepEnd || ( step == 0 && dist <= CowRageWalkStop() ) )
			{
				step += 1;
				if ( step > 3 )
					step = 0;
				StartStep( npc, step, speed );
				stepEnd = last + CowRageWalkTestTime();
			}

			SleepOneFrame();
			now = theGame.GetEngineTimeAsSeconds();
			npc.cowRageLastTick = now;
			delta = now - last;
			last = now;

			if ( delta > 0.0f && dist > 0.1f )
			{
				angle = AngleDistance( VecHeading( toGeralt ), npc.GetHeading() );
				turn.Yaw = ClampF( angle / delta, -CowRageWalkTurn(), CowRageWalkTurn() );
				mover.AddOneFrameRotationVelocity( turn );

				dir = toGeralt * ( 1.0f / dist );
				if ( step == 1 || step == 3 )
				{
					dir.X = toGeralt.Y / dist;
					dir.Y = -toGeralt.X / dist;
				}
				if ( step >= 2 )
					dir = dir * -1.0f;
				mover.AddOneFrameTranslationVelocity( dir * speed );
			}
		}

		ResetSpeed( npc );
		npc.CowRageSetLoop( '' );
	}

	private function StartStep( npc : CNewNPC, step : int, speed : float )
	{
		if ( step == 0 )
		{
			npc.CowRageSetLoop( CowRageWalkAnim() );
			SetPlayback( npc, speed / CowRageWalkAnimSpeed() );
		}
		else if ( step == 1 )
		{
			npc.CowRageSetLoop( CowRageWalkRightAnim() );
			SetPlayback( npc, speed / CowRageWalkRightAnimSpeed() );
		}
		else if ( step == 2 )
		{
			npc.CowRageSetLoop( CowRageWalkBackAnim() );
			SetPlayback( npc, speed / CowRageWalkBackAnimSpeed() );
		}
		else
		{
			npc.CowRageSetLoop( CowRageWalkLeftAnim() );
			SetPlayback( npc, speed / CowRageWalkLeftAnimSpeed() );
		}
	}

	// ------------------------------------------------ attack

	private function CanAttack( npc : CNewNPC, now : float ) : bool
	{
		// asked first: this call also starts the next series
		if ( !npc.cowRageSquad.IsTurn( npc, now ) )
			return false;

		return now >= npc.cowRageRestUntil
			&& thePlayer.IsAlive()
			&& VecDistance( npc.GetWorldPosition(), thePlayer.GetWorldPosition() ) < CowRageForgetDistance();
	}

	// Spin, flight to Geralt, flight back. The cow is placed by hand every frame.
	private latent function Attack( npc : CNewNPC )
	{
		var home     : Vector;
		var target   : Vector;
		var rot      : EulerAngles;
		var startYaw : float;
		var start    : float;
		var time     : float;

		npc.cowRageSeries = npc.cowRageSquad.GetSeries();
		Stop( npc );
		npc.DisableLookAt();

		home = npc.GetWorldPosition();
		rot = npc.GetWorldRotation();
		startYaw = rot.Yaw;
		start = theGame.GetEngineTimeAsSeconds();

		// also covers an attack that gets interrupted
		npc.cowRageRestUntil = start + CowRageSpinTime() + 2.0f * CowRageFlyTime() + CowRageRestTime();

		time = 0.0f;
		while ( time < CowRageSpinTime() && npc.IsAlive() )
		{
			rot.Yaw = AngleNormalize( startYaw + 360.0f * CowRageSpinTurns() * time / CowRageSpinTime() );
			npc.TeleportWithRotation( home, rot );
			SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			time = npc.cowRageLastTick - start;
		}

		if ( !npc.IsAlive() )
			return;

		// the point is fixed here: Geralt can leave it while the cow is in the air
		target = thePlayer.GetWorldPosition();
		rot.Yaw = VecHeading( target - home );

		SetFlying( npc, true );
		Fly( npc, home, target, rot );
		if ( npc.IsAlive() && VecDistance( thePlayer.GetWorldPosition(), target ) <= CowRageHitRadius() )
			Hit( npc );
		Fly( npc, target, home, rot );
		SetFlying( npc, false );
	}

	private latent function Fly( npc : CNewNPC, from : Vector, to : Vector, rot : EulerAngles )
	{
		var pos   : Vector;
		var start : float;
		var part  : float;

		start = theGame.GetEngineTimeAsSeconds();
		part = 0.0f;
		while ( part < 1.0f && npc.IsAlive() )
		{
			SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			part = MinF( 1.0f, ( npc.cowRageLastTick - start ) / CowRageFlyTime() );

			pos = from + ( to - from ) * part;
			pos.Z += 4.0f * CowRageFlyHeight() * part * ( 1.0f - part );
			npc.TeleportWithRotation( pos, rot );
		}
	}

	// Exactly CowRageDamage on any difficulty and in any armor. Quen absorbs it.
	private function Hit( npc : CNewNPC )
	{
		var action : W3DamageAction;
		var damage : float;
		var mult   : float;
		var type   : name;

		damage = CowRageDamage();
		type = theGame.params.DAMAGE_NAME_FORCE;	// no armor in the game reduces it

		if ( !npc.IgnoresDifficultySettings() )
		{
			// the game multiplies the damage by this value, so divide by it in advance
			mult = CalculateAttributeValue( npc.GetAttributeValue( theGame.params.DIFFICULTY_DMG_MULTIPLIER ) );
			if ( mult > 0.0f )
				damage /= mult;
			else
				LogChannel( 'CowRage', "difficulty multiplier is 0, the hit deals no damage" );
		}

		action = new W3DamageAction in theGame.damageMgr;
		action.Initialize( npc, thePlayer, npc, "CowRage", EHRT_Light, CPS_Undefined, true, false, false, false );
		action.AddDamage( type, damage );
		action.SetPointResistIgnored( true );
		theGame.damageMgr.ProcessAction( action );
		LogChannel( 'CowRage', "hit, vitality damage: " + action.processedDmg.vitalityDamage );
		delete action;
	}

	// In flight: no gravity, no snapping to the navmesh, no pushing against other characters
	private function SetFlying( npc : CNewNPC, enable : bool )
	{
		var mover : CMovingPhysicalAgentComponent;

		if ( flying == enable )
			return;

		flying = enable;
		npc.EnableCharacterCollisions( !enable );

		mover = (CMovingPhysicalAgentComponent)npc.GetMovingAgentComponent();
		if ( mover )
		{
			if ( enable )
			{
				wasPhysical = mover.IsPhysicalMovementEnabled();
				npc.EnablePhysicalMovement( true );
			}
			else
				npc.EnablePhysicalMovement( wasPhysical );

			mover.SetAnimatedMovement( enable );
			mover.SnapToNavigableSpace( !enable );
			mover.SetGravity( !enable );
		}
	}

	// ------------------------------------------------ movement

	// The whole animation is faster, so the feet still match the ground
	private function UpdateSpeed( npc : CNewNPC, dist : float )
	{
		SetPlayback( npc, MaxF( 1.0f, CowRageSpeed() * MinF( 1.0f, dist / CowRageBrakeDistance() ) ) );
	}

	private function SetPlayback( npc : CNewNPC, mult : float )
	{
		if ( speedOn )
			speedId = npc.SetAnimationSpeedMultiplier( mult, speedId );
		else
			speedId = npc.SetAnimationSpeedMultiplier( mult, -1 );
		speedOn = true;
	}

	private function ResetSpeed( npc : CNewNPC )
	{
		if ( speedOn )
			npc.ResetAnimationSpeedMultiplier( speedId );
		speedOn = false;
	}

	private function Update( npc : CNewNPC, point : Vector, delta : float )
	{
		var dist : float;

		dist = VecDistance2D( point, npc.GetWorldPosition() );

		if ( moving )
		{
			if ( dist <= CowRageStopDistance() )
				Stop( npc );
			else
				Move( npc, point, dist, delta );
		}
		else if ( dist >= CowRageStartDistance() )
		{
			npc.DisableLookAt();
			npc.ActionCancelAll();

			moving = true;
			moveType = MT_Walk;
			UpdateMoveType( dist );
			stuckTime = 0.0f;
			stuckPos = npc.GetWorldPosition();
			UpdateSpeed( npc, dist );
			npc.ActionMoveToAsync( point, moveType, 1.0f, 0.3f );
		}
		else
		{
			Watch( npc, delta );
		}
	}

	private function UpdateMoveType( dist : float )
	{
		if ( dist > CowRageRunDistance() )
			moveType = MT_Run;
		else if ( dist < CowRageWalkDistance() )
			moveType = MT_Walk;
	}

	private function Move( npc : CNewNPC, point : Vector, dist : float, delta : float )
	{
		UpdateMoveType( dist );
		UpdateSpeed( npc, dist );

		if ( VecDistance2D( stuckPos, npc.GetWorldPosition() ) > 0.3f )
		{
			stuckPos = npc.GetWorldPosition();
			stuckTime = 0.0f;
		}
		else
		{
			stuckTime += delta;
		}

		if ( stuckTime > 2.0f )
		{
			// has not moved for 2 seconds: give the order from scratch
			stuckTime = 0.0f;
			npc.ActionCancelAll();
			npc.ActionMoveToAsync( point, moveType, 1.0f, 0.3f );
		}
		else
		{
			npc.ActionMoveToChangeTargetAsync( point, moveType, 1.0f, 0.3f );
		}
	}

	private function Stop( npc : CNewNPC )
	{
		moving = false;
		retryDelay = 0.0f;
		lookTime = 0.0f;
		ResetSpeed( npc );
		npc.ActionCancelAll();
	}

	private function Look( npc : CNewNPC, delta : float )
	{
		lookTime -= delta;
		if ( lookTime <= 0.0f )
		{
			lookTime = 900.0f;
			npc.EnableDynamicLookAt( thePlayer, 999.0f );
		}
	}

	// Standing on the point: head follows Geralt, body turns only when the angle is large
	private function Watch( npc : CNewNPC, delta : float )
	{
		var heading : float;

		if ( moving )
			Stop( npc );

		Look( npc, delta );

		heading = VecHeading( thePlayer.GetWorldPosition() - npc.GetWorldPosition() );
		if ( retryDelay <= 0.0f && AbsF( AngleDistance( heading, npc.GetHeading() ) ) > CowRageTurnAngle() )
		{
			retryDelay = 2.0f;
			npc.ActionRotateToAsync( thePlayer.GetWorldPosition() );
		}
	}
}

// Referenced by cow_squad.w2behtree: do not rename the class or remove eventName
class CBTTaskCowSquadDef extends IBehTreeTaskDefinition
{
	default instanceClass = 'CBTTaskCowSquad';

	editable var eventName : name;		// not used
}
