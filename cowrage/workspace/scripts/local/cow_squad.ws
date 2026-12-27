// Cow squad.
// When Geralt hits a cow, two more cows spawn next to it. From then on the three cows
// hold points around Geralt: same radius, equal angle between neighbours, recalculated every frame.
// Until it is hit, a cow uses its normal behavior trees.
// Squad cows are enemies for Geralt: combat mode, target lock, minimap.
// Attack series: the cows go one after another; each spins in place, flies in an arc to the
// point where Geralt was at takeoff, bounces back and rests. No animations yet.

// Settings: gameplay\cowrage\config.csv, see cow_config.ws
// The sword appears at the 'sword' event placed on the timeline of the first animation

// ---------------------------------------------------------------- console commands

// Values given in the game console, 0 = use the config file.
// They last until the game is stopped or this value is changed in the file.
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

// Without a number the command returns to the setting from the config file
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
	private var defeated    : bool;			// all cows are dead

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

	public function HasAlive() : bool
	{
		var i : int;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] && cows[i].IsAlive() )
				return true;
		}
		return false;
	}

	// Called when a cow has fallen. If all of them are lying dead, they play the last animation together, once.
	public function CowHasFallen()
	{
		var i : int;

		if ( defeated )
			return;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			// NULL = the body has been removed by the game
			if ( cows[i] && ( cows[i].IsAlive() || !cows[i].cowRageFallen ) )
				return;
		}

		defeated = true;
		LogChannel( 'CowRage', "all cows are dead, animation: " + CowRageTrueDeathAnim() );
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] )
				cows[i].CowRagePlayTrueDeath();
		}
	}

	// The place is found by the slot: the body may have been removed by the game
	public function ReplaceCow( body : CNewNPC, cow : CNewNPC )
	{
		var index : int;

		index = cow.cowRageSlot;
		if ( body && cows.FindFirst( body ) >= 0 )
			index = cows.FindFirst( body );

		if ( index < cows.Size() )
			cows[index] = cow;
	}

	// All cows in the order of their slots, dead ones too, while at least one of them is alive and near Geralt.
	// Otherwise the list is empty. NULL = the body of a dead cow has already been removed by the game.
	public function GetBarCows( out res : array< CNewNPC > )
	{
		var i : int;

		res.Clear();
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] && cows[i].IsAlive() && VecDistance( cows[i].GetWorldPosition(), thePlayer.GetWorldPosition() ) < 45.0f )
			{
				res = cows;
				return;
			}
		}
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

@addField(CNewNPC)
var cowRageParried : bool;				// Geralt has countered the strike, the reaction must follow

@addField(CNewNPC)
var cowRageStriking : bool;				// its own attack or counterattack is on, hits are not counted

@addField(CNewNPC)
var cowRageHitsTaken : int;				// hits since the last roll of the counterattack

@addField(CNewNPC)
var cowRageCounterOrder : bool;			// the roll has succeeded, the counterattack must begin

@addField(CNewNPC)
var cowRageCountering : bool;			// the counterattack is on

@addField(CNewNPC)
var cowRageCounterTurning : bool;		// inside of a 'counter_turn' event of its animation

@addField(CNewNPC)
var cowRageUdder : CEntity;				// the long udder, exists only while an animation with its scale is played

// The engine almost ignores the scale of a turned bone, so the long udder is a separate mesh fixed to the bone "udders".
// Its scale comes from Blender, see CowRageUdderScale in cow_paths.ws. The usual udder stays inside of it.
@addMethod(CNewNPC)
function CowRageCreateUdder()
{
	var template : CEntityTemplate;
	var path     : string;
	var bone     : int;
	var place    : Vector;
	var rotation : EulerAngles;

	CowRageRemoveUdder();
	bone = GetBoneIndex( 'udders' );
	path = "gameplay\cowrage\cow_udders\cow_udder_long_01.w2ent";
	if ( GetAppearance() == 'cow_02' )
		path = "gameplay\cowrage\cow_udders\cow_udder_long_02.w2ent";
	template = (CEntityTemplate)LoadResource( path, true );
	if ( !template || bone < 0 )
	{
		LogChannel( 'CowRage', "no long udder: " + path );
		return;
	}

	GetBoneWorldPositionAndRotationByIndex( bone, place, rotation );
	cowRageUdder = theGame.CreateEntity( template, place, rotation );
	if ( !cowRageUdder )
		return;
	cowRageUdder.SetHideInGame( true, true );
	if ( !cowRageUdder.CreateAttachmentAtBoneWS( this, 'udders', place, rotation ) )
		LogChannel( 'CowRage', "the long udder is not attached" );
}

@addMethod(CNewNPC)
function CowRageScaleUdder( scale : Vector )
{
	var mesh : CComponent;

	if ( !cowRageUdder )
		return;
	mesh = cowRageUdder.GetComponentByClassName( 'CMeshComponent' );
	if ( !mesh )
		return;
	scale.W = 1.0f;
	mesh.SetScale( scale );
	cowRageUdder.SetHideInGame( scale.X < 1.05f, true );
}

@addMethod(CNewNPC)
function CowRageRemoveUdder()
{
	if ( cowRageUdder )
		cowRageUdder.Destroy();
	cowRageUdder = NULL;
}

@addField(CNewNPC)
var cowRageHitUntil : float;			// no new reaction to a hit before this time

@addField(CNewNPC)
var cowRageOverGraph : bool;			// the looped animation lies over the graph and hides it

@addField(CNewNPC)
var cowRageReviveSpeedOn : bool;		// the speed of the revive animation is changed

@addField(CNewNPC)
var cowRageReviveSpeedId : int;

@addField(CNewNPC)
var cowRageDead : bool;					// the death animation is on

@addField(CNewNPC)
var cowRageFallen : bool;				// the death animation has ended, the body is lying

@addField(CNewNPC)
var cowRageReviving : bool;				// a revived cow, until its animation ends

@addField(CNewNPC)
var cowRageWaiting : bool;				// a revived cow that is not shown yet, the body is still on the screen

@addField(CNewNPC)
var cowRageBody : CNewNPC;				// the body this cow replaces

@addField(CNewNPC)
var cowRageReviveLeft : float;			// part of the maximum health that the rising cow has not got back yet

@addField(CNewNPC)
var cowRageHealing : bool;				// the 'heal' event of the revive animation has fired

// ---------------------------------------------------------------- health and death

// Before the damage is taken, so the very first hit already meets the right health
@wrapMethod(CNewNPC)
function OnTakeDamage( action : W3DamageAction )
{
	if ( HasTag( 'cow' ) )
		CowRageUpdateHealth();

	wrappedMethod( action );
}

// Brings the maximum to the value from the settings, the part of health that is left stays the same
@addMethod(CNewNPC)
function CowRageUpdateHealth()
{
	var part : float;

	if ( CowRageHealth() <= 0.0f || !IsAlive() || !abilityManager || !abilityManager.IsInitialized() )
		return;
	if ( AbsF( GetStatMax( BCS_Vitality ) - CowRageHealth() ) < 0.5f )
		return;

	part = GetHealthPercents();
	if ( part <= 0.0f )
		return;

	abilityManager.SetStatPointMax( BCS_Vitality, CowRageHealth() );
	ForceSetStat( BCS_Vitality, CowRageHealth() * part );
	LogChannel( 'CowRage', "cow health: " + GetCurrentHealth() + " of " + GetMaxHealth() );
}

@wrapMethod(CNewNPC)
function OnDeath( damageAction : W3DamageAction )
{
	wrappedMethod( damageAction );

	if ( HasTag( 'cow' ) && !cowRageDead )
		CowRagePlayDeath();
}

// Speed of the revive animation, 1 = as it was exported
@addMethod(CNewNPC)
function CowRageSetReviveSpeed( mult : float )
{
	if ( cowRageReviveSpeedOn )
		ResetAnimationSpeedMultiplier( cowRageReviveSpeedId );
	cowRageReviveSpeedOn = mult != 1.0f;
	if ( cowRageReviveSpeedOn )
		cowRageReviveSpeedId = SetAnimationSpeedMultiplier( mult, -1 );
}

// The animation lies over the behavior graph. A cow killed while it was rising is different: the slot of the graph
// blends from the pose of that moment. The ragdoll is not switched on: it would take the body away from the animation.
@addMethod(CNewNPC)
function CowRagePlayDeath()
{
	var component : CAnimatedComponent;
	var blended   : bool;

	component = GetRootAnimatedComponent();
	if ( !component )
		return;

	PauseRagdoll( true );
	SetBehaviorVariable( 'HasRagdoll', 0.0f );
	CowRageSetReviveSpeed( 1.0f );
	if ( cowRageReviving && !cowRageWaiting && !cowRageOverGraph )
		blended = CowRagePlaySlot( CowRageDeathAnim(), 'NPC_ANIM_SLOT', CowRageReviveDeathBlend(), 0.0f );
	if ( !blended )
	{
		CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
		component.PlayAnimationOnSkeleton( CowRageDeathAnim(), 0.0f, true, false, 1.0f, false );
	}
	cowRageDead = true;
	AddTimer( 'CowRageDeathEndTimer', MaxF( 0.1f, CowRageDeathTime() - 0.07f ), false );
	if ( blended )
		LogChannel( 'CowRage', "death animation: " + CowRageDeathAnim() + ", killed while rising, blend " + CowRageReviveDeathBlend() );
	else
		LogChannel( 'CowRage', "death animation: " + CowRageDeathAnim() );

	if ( cowRageSquad )
		AddTimer( 'CowRageReviveTimer', MaxF( 0.1f, CowRageReviveDelay() ), false );
}

// The game cannot bring an animal back to life, so a new cow takes the place of the body: the same look and slot.
// It is created hidden and is shown in the first pose of the animation at the moment when the body is removed.
@addMethod(CNewNPC)
timer function CowRageReviveTimer( delta : float, id : int )
{
	var template : CEntityTemplate;
	var copy     : CNewNPC;

	// the squad could have been defeated while this body was waiting
	if ( !cowRageSquad.HasAlive() )
	{
		LogChannel( 'CowRage', "no living cows, nobody is revived" );
		return;
	}

	template = (CEntityTemplate)LoadResource( "cow" );
	if ( !template )
		return;

	EnableCharacterCollisions( false );
	copy = (CNewNPC)theGame.CreateEntity( template, GetWorldPosition(), GetWorldRotation() );
	if ( !copy )
	{
		LogChannel( 'CowRage', "revived cow was not created" );
		return;
	}

	copy.SetHideInGame( true, true );
	if ( IsNameValid( GetAppearance() ) )
		copy.SetAppearance( GetAppearance() );
	copy.cowRageReviving = true;
	copy.cowRageWaiting = true;
	copy.cowRageBody = this;
	copy.cowRageSwordTime = true;		// it has had the sword already
	copy.CowRageJoin( cowRageSquad, cowRageSlot );
	copy.CowRageGiveSword();
}

// The body stays in the last pose of the animation
@addMethod(CNewNPC)
timer function CowRageDeathEndTimer( delta : float, id : int )
{
	CowRageHoldPose( CowRageDeathAnim(), MaxF( 0.0f, CowRageDeathTime() - 0.02f ) );
	cowRageFallen = true;
	if ( cowRageSquad )
		cowRageSquad.CowHasFallen();
}

// Begins with the last pose of the death animation
@addMethod(CNewNPC)
function CowRagePlayTrueDeath()
{
	var component : CAnimatedComponent;

	component = GetRootAnimatedComponent();
	if ( !component )
		return;

	component.PlayAnimationOnSkeleton( CowRageTrueDeathAnim(), 0.0f, true, false, 1.0f, false );
	AddTimer( 'CowRageTrueDeathEndTimer', MaxF( 0.1f, CowRageTrueDeathTime() - 0.07f ), false );
}

@addMethod(CNewNPC)
timer function CowRageTrueDeathEndTimer( delta : float, id : int )
{
	CowRageHoldPose( CowRageTrueDeathAnim(), MaxF( 0.0f, CowRageTrueDeathTime() - 0.02f ) );
}

// ---------------------------------------------------------------- hit and split

@wrapMethod(CNewNPC)
function ReactToBeingHit( damageAction : W3DamageAction, optional buffNotApplied : bool ) : bool
{
	var ret : bool;

	ret = wrappedMethod( damageAction, buffNotApplied );

	if ( HasTag( 'cow' ) && IsAlive() && damageAction.attacker == thePlayer && damageAction.DealsAnyDamage() )
	{
		if ( !cowRageSquad )
			CowRageSplit();
		else if ( !damageAction.IsDoTDamage() )
		{
			CowRagePlayHit( CowRageChooseHit( damageAction.GetSwingDirection() ) );
			if ( damageAction.IsActionMelee() )
				CowRageCountHit();
		}
	}

	return ret;
}

// Every CounterHits hits taken outside of its own attack are one roll. The count begins again after any roll.
// The counterattack itself is played by the squad tree, see HoldPoint.
@addMethod(CNewNPC)
function CowRageCountHit()
{
	if ( !cowRageRaised || cowRageStriking || cowRageCounterOrder )
		return;

	cowRageHitsTaken += 1;
	if ( cowRageHitsTaken < CowRageCounterHits() )
		return;

	cowRageHitsTaken = 0;
	cowRageCounterOrder = RandF() < CowRageCounterChance();
	if ( cowRageCounterOrder )
		LogChannel( 'CowRage', "cow " + cowRageSlot + ": enough hits, counterattack" );
	else
		LogChannel( 'CowRage', "cow " + cowRageSlot + ": enough hits, but no counterattack this time" );
}

// The same rule as in the graph of the werewolf: the side is the direction of the sword, a random one if there is none
function CowRageChooseHit( swing : EAttackSwingDirection ) : name
{
	if ( swing == ASD_LeftRight )
		return CowRageHitLeftAnim();
	if ( swing == ASD_RightLeft )
		return CowRageHitRightAnim();
	if ( RandRange( 2 ) == 0 )
		return CowRageHitLeftAnim();
	return CowRageHitRightAnim();
}

// The reaction is added to whatever the cow is doing and does not stop it: the slot HIT_ADD_SLOT of the graph
// adds the animation to the pose from all the nodes below. The animation itself must be additive.
@addMethod(CNewNPC)
function CowRagePlayHit( animation : name )
{
	var now : float;

	now = theGame.GetEngineTimeAsSeconds();
	if ( !cowRageRaised || cowRageDead || CowRageHitTime() <= 0.0f || now < cowRageHitUntil )
		return;

	if ( CowRagePlaySlot( animation, 'HIT_ADD_SLOT', 0.0f, 0.0f ) )
	{
		cowRageHitUntil = now + CowRageHitTime();
		LogChannel( 'CowRage', "cow " + cowRageSlot + ": hit, animation " + animation );
	}
	else
		LogChannel( 'CowRage', "cow " + cowRageSlot + ": hit, but the animation " + animation + " did not start: it is not imported or the graph is old" );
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
	if ( !cowRageReviving )
		squad.AddCow( this );			// a revived cow takes the place of the body later
	SetAttitude( thePlayer, AIA_Hostile );
	CowRageUpdateEnemy();
	AddAnimEventCallback( 'sword', 'OnAnimEvent_CowRageSword' );
	AddAnimEventCallback( 'heal', 'OnAnimEvent_CowRageHeal' );
	AddAnimEventCallback( 'counter_turn', 'OnAnimEvent_CowRageCounterTurn' );
	CowRageTakeControl();
	AddTimer( 'CowRageWatchdogTimer', 1.0f, true );
	CowRageUpdateHealth();
	CowRageShowZone();
	if ( slot == 0 )
		CowRageShowBossBars();
}

@addMethod(CNewNPC)
event OnAnimEvent_CowRageSword( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( cowRageSwordTime )
		return false;

	cowRageSwordTime = true;
	CowRageGiveSword();
}

// The rising cow begins to get its health back
@addMethod(CNewNPC)
event OnAnimEvent_CowRageHeal( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( !cowRageReviving || cowRageHealing || !IsAlive() )
		return false;

	cowRageHealing = true;
	LogChannel( 'CowRage', "cow " + cowRageSlot + ": 'heal' event, health " + GetCurrentHealth() );
}

// During the counterattack the cow turns to Geralt only inside of these events
@addMethod(CNewNPC)
event OnAnimEvent_CowRageCounterTurn( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( animEventType == AET_Tick )
		LogChannel( 'CowRage', "the 'counter_turn' event has no length, its type must be CExtAnimDurationEvent" );
	cowRageCounterTurning = cowRageCountering && ( animEventType == AET_DurationStart
		|| animEventType == AET_DurationStartInTheMiddle || animEventType == AET_Duration );
}

// Moves a part of cowRageReviveLeft to the health
@addMethod(CNewNPC)
function CowRageHeal( part : float )
{
	part = MinF( part, cowRageReviveLeft );
	if ( part <= 0.0f || !IsAlive() || GetStat( BCS_Vitality ) <= 0.0f )
		return;

	cowRageReviveLeft -= part;
	ForceSetStat( BCS_Vitality, MinF( GetStatMax( BCS_Vitality ), GetStat( BCS_Vitality ) + GetStatMax( BCS_Vitality ) * part ) );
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

	CowRageUpdateHealth();
	CowRageGiveSword();
	CowRageShowBossBars();

	if ( theGame.GetEngineTimeAsSeconds() - cowRageLastTick > 3.0f )
	{
		LogChannel( 'CowRage', "squad tree is not running, starting it again" );
		CancelAIBehavior( cowRageBehaviorId );
		CowRageTakeControl();
	}
}

// Number of the animation in the switch of the graph animal_exploration.w2beh, 0 = it is not there.
// The names are written in the graph too: change them in both places.
function CowRageGraphLoop( animation : name ) : int
{
	switch ( animation )
	{
		case 'combat_idle' :	return 1;
		case 'walk_f' :			return 2;
		case 'walk_r' :			return 3;
		case 'walk_b' :			return 4;
		case 'walk_l' :			return 5;
	}
	return 0;
}

// Plays an animation once in a slot of the graph, '' stops the one that is played there
@addMethod(CNewNPC)
function CowRagePlaySlot( animation : name, slot : name, blendIn : float, blendOut : float ) : bool
{
	var component : CAnimatedComponent;
	var settings  : SAnimatedComponentSlotAnimationSettings;

	component = GetRootAnimatedComponent();
	if ( !component || cowRageDead )
		return false;

	settings.blendIn = blendIn;
	settings.blendOut = blendOut;
	return component.PlaySlotAnimationAsync( animation, slot, settings );
}

// Looped animation, the engine repeats it by itself without a gap. '' returns the usual behavior of the graph.
// The graph plays it, so slots work over it. An animation that is not in the graph is played over the graph:
// it hides everything in the graph, the reactions to hits too.
@addMethod(CNewNPC)
function CowRageSetLoop( animation : name )
{
	var component : CAnimatedComponent;
	var loop      : int;
	var inGraph   : bool;

	// a dead cow keeps its death animation
	if ( cowRageLoop == animation || cowRageDead )
		return;

	component = GetRootAnimatedComponent();
	if ( !component )
		return;

	loop = CowRageGraphLoop( animation );
	inGraph = SetBehaviorVariable( 'CowRageLoop', loop ) && ( loop > 0 || animation == '' );

	if ( !inGraph && animation != '' )
		component.PlayAnimationOnSkeleton( animation, 0.0f, true, true, 1.0f, false );
	else if ( cowRageOverGraph )
		component.PlayAnimationOnSkeleton( cowRageLoop, 0.0f, true, false, 0.0f, false );

	cowRageOverGraph = !inGraph && animation != '';
	cowRageLoop = animation;
	if ( cowRageOverGraph )
		LogChannel( 'CowRage', "looped animation: " + animation + ", over the graph" );
	else
		LogChannel( 'CowRage', "looped animation: " + animation );
}

// One still pose of an animation, until another one is played
@addMethod(CNewNPC)
function CowRageHoldPose( animation : name, time : float )
{
	var component : CAnimatedComponent;

	component = GetRootAnimatedComponent();
	if ( component )
		component.PlayAnimationOnSkeleton( animation, time, true, true, 1.0f, true );
}

// The revived cow appears in the same frame in which the body disappears
@addMethod(CNewNPC)
function CowRageReplaceBody()
{
	cowRageSquad.ReplaceCow( cowRageBody, this );
	SetHideInGame( false, true );
	if ( cowRageBody )
	{
		cowRageBody.SetHideInGame( true, true );
		cowRageBody.DestroyAfter( 0.1f );
	}
	cowRageBody = NULL;
	cowRageWaiting = false;
}

// ---------------------------------------------------------------- counterattack

// Geralt answers a countered animal with a side step and a slash, a human with a push or a kick and a short stun.
// The game asks IsHuman right after this check, in the same frame, so the cow is a human for that frame only.

@addField(CActor)
var cowRageHumanTime : float;			// the frame of the counterattack

@wrapMethod(CR4Player)
function CheckCounterSpamming( attacker : CActor ) : bool
{
	var valid : bool;
	var cow   : CNewNPC;

	valid = wrappedMethod( attacker );
	if ( valid && attacker.HasTag( 'cow' ) )
	{
		attacker.cowRageHumanTime = theGame.GetEngineTimeAsSeconds();
		cow = (CNewNPC)attacker;
		if ( cow )
			cow.cowRageParried = true;
		LogChannel( 'CowRage', "the cow is countered like a human" );
	}

	return valid;
}

@wrapMethod(CActor)
function IsHuman() : bool
{
	var human : bool;

	human = wrappedMethod();
	if ( cowRageHumanTime > 0.0f && cowRageHumanTime == theGame.GetEngineTimeAsSeconds() )
		return true;

	return human;
}

// ---------------------------------------------------------------- damage of the sword

// Called after armor, critical hits and difficulty have been counted, before parry, dodge and Quen:
// those work as with any other enemy. 3500 = Geralt's starting vitality, "ConGeralt" in geralt_stats.xml.
// The compiler accepts only one call of wrappedMethod in a function.
@wrapMethod(CR4Player)
function ReduceDamage( out damageData : W3DamageAction )
{
	var cow   : CNewNPC;
	var sword : bool;
	var part  : float;

	cow = (CNewNPC)damageData.attacker;
	sword = cow && cow.cowRageSquad && (W3Action_Attack)damageData && damageData.IsActionMelee();
	if ( sword )
	{
		part = CowRageSwordDamage();
		if ( cow.cowRageCountering )
			part = CowRageCounterDamage();
		damageData.processedDmg.vitalityDamage = part * 3500.0f;
	}

	wrappedMethod( damageData );

	if ( sword )
	{
		if ( part <= 0.0f )
			damageData.processedDmg.vitalityDamage = 0.0f;		// the game raises it to at least 1
		LogChannel( 'CowRage', "sword hit, damage before dodge and Quen: " + damageData.processedDmg.vitalityDamage );
	}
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

		if ( npc.cowRageReviving )
			Revive( npc );
		else if ( !npc.cowRageRaised )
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
		EndStrike( npc );
		npc.CowRageSetReviveSpeed( 1.0f );
		if ( npc.IsAlive() )		// the death animation begins from the pose of the slot
			npc.CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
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

		// the graph updates the animation under the slot only during the blend, so there must be one
		fadeOut = 0.1f;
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

			// what the cow does after this animation; not earlier, or it would be seen during the first blend
			if ( playing && time > 0.3f && CowRageOnlyWalk() )
				npc.CowRageSetLoop( CowRageIdleAnim() );
		}

		if ( playing && npc.IsAlive() && !npc.cowRageSwordTime )
			LogChannel( 'CowRage', "no 'sword' event in the first animation, the cow has no sword" );

		npc.cowRageRaised = true;
	}

	// ------------------------------------------------ return to life

	// The cow has a small part of its health until the 'heal' event of the animation. From the event to the end of the
	// animation it gets the rest back evenly; damage is taken off as usual.
	// If this is interrupted (knockdown, stun), the animation is played again and the rest is given after its event.
	private latent function Revive( npc : CNewNPC )
	{
		var start  : float;
		var time   : float;
		var delta  : float;
		var length : float;

		npc.ActionCancelAll();

		if ( npc.cowRageWaiting )
		{
			// a cow that has just been created is not ready at once
			start = theGame.GetEngineTimeAsSeconds();
			while ( time < 0.3f || ( time < 3.0f && npc.GetHealthPercents() <= 0.0f ) )
			{
				SleepOneFrame();
				npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
				time = npc.cowRageLastTick - start;
			}

			npc.CowRageUpdateHealth();
			npc.ForceSetStat( BCS_Vitality, npc.GetStatMax( BCS_Vitality ) * CowRageReviveStartHealth() );
			npc.cowRageReviveLeft = CowRageReviveHealth() - CowRageReviveStartHealth();
		}

		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": revive animation " + CowRageReviveAnim() );
		npc.cowRageHealing = false;
		length = CowRageReviveDuration();	// read once: a change of the settings works from the next time
		npc.CowRageSetReviveSpeed( MaxF( 0.01f, CowRageReviveTime() / length ) );
		if ( npc.CowRagePlaySlot( CowRageReviveAnim(), 'NPC_ANIM_SLOT', 0.0f, 0.1f ) )
			npc.CowRageSetLoop( CowRageIdleAnim() );
		else
			npc.CowRageSetLoop( CowRageReviveAnim() );

		if ( npc.cowRageWaiting )
		{
			// the hidden cow must already be in the first pose when it is shown
			SleepOneFrame();
			npc.CowRageReplaceBody();
		}

		start = theGame.GetEngineTimeAsSeconds();
		time = 0.0f;
		delta = 0.0f;

		// stops one frame before the end: the engine would begin the animation again
		while ( time + delta < length && npc.IsAlive() )
		{
			SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			delta = npc.cowRageLastTick - start - time;

			if ( npc.cowRageHealing )
				npc.CowRageHeal( npc.cowRageReviveLeft * MinF( 1.0f, delta / MaxF( 0.001f, length - time ) ) );
			time += delta;
		}

		npc.CowRageSetReviveSpeed( 1.0f );
		if ( !npc.IsAlive() )
			return;

		if ( !npc.cowRageHealing )
			LogChannel( 'CowRage', "no 'heal' event in the animation " + CowRageReviveAnim() + ", all the health is given at its end" );
		npc.CowRageHeal( npc.cowRageReviveLeft );		// what is left for the last frame
		npc.cowRageReviveLeft = 0.0f;
		npc.cowRageReviving = false;
		npc.cowRageRaised = true;
		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": revived, health " + npc.GetCurrentHealth() + " of " + npc.GetMaxHealth() );
	}

	private function EndStrike( npc : CNewNPC )
	{
		npc.cowRageStriking = false;
		npc.cowRageCountering = false;
		npc.cowRageCounterTurning = false;
		npc.CowRageRemoveUdder();
	}

	// ------------------------------------------------ hold the point

	// The cow faces Geralt all the time and walks to its own point around him, straight, every frame.
	// The animation is chosen by the direction of the walk relative to the body.
	// When its turn comes, the cow walks straight to Geralt, strikes and goes back to its point.
	// Hits do not stop the cow: the reaction is added over the walk and the attack, see CowRagePlayHit.
	// A counterattack does not wait for the turn of the cow and does not take it away.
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
		var counter  : bool;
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

			if ( npc.cowRageCounterOrder && !thePlayer.IsAlive() )
				npc.cowRageCounterOrder = false;

			if ( npc.cowRageCounterOrder || strike || npc.cowRageAttackOrder )
			{
				counter = npc.cowRageCounterOrder;
				npc.cowRageCounterOrder = false;
				walking = false;
				ResetSpeed( npc );
				npc.cowRageParried = false;
				npc.cowRageCounterTurning = false;
				npc.cowRageCountering = counter;
				npc.cowRageStriking = true;
				if ( counter )
					PlayWithPath( npc, CowRageCounterAnim(), 1, true );
				else
				{
					npc.cowRageAttackOrder = false;
					going = false;
					PlayWithPath( npc, CowRageAttackAnim(), CowRageAttackCount(), true );
				}
				EndStrike( npc );
				if ( npc.cowRageParried && npc.IsAlive() )
				{
					// the rest of the series is dropped
					npc.cowRageParried = false;
					LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": parried, animation " + CowRageParryAnim() );
					PlayWithPath( npc, CowRageParryAnim(), 1, false );
				}
				npc.CowRageSetLoop( CowRageIdleAnim() );
				last = theGame.GetEngineTimeAsSeconds();
				if ( going )
					giveUp += last - now;		// the approach goes on after the counterattack
				else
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
			if ( going )
				newSpeed = CowRageGeraltSpeed() * CowRageApproachSpeed();
			else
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
			if ( going )
				mover.AddOneFrameTranslationVelocity( dir * MinF( speed, dist / delta ) );	// not past the place of the strike
			else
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

	// Plays the animation "count" times in a row and leads the cow along the path made in Blender for it.
	// All this time the cow turns to Geralt, not faster than CowRageAttackTurn; the path turns together with it.
	// In a counterattack it turns only inside of the 'counter_turn' events, not faster than CowRageCounterTurn.
	// Every frame the cow is sent to the place where it must be by the end of that frame, so errors do not add up.
	// Obstacles still stop it.
	// An attack ends at once when Geralt counters it. Only usual attacks use PathScale from the settings.
	private latent function PlayWithPath( npc : CNewNPC, animation : name, count : int, attack : bool )
	{
		var mover    : CMovementAdjustor;
		var path     : array< Vector >;
		var udder    : array< Vector >;	// scale of the udder by frames, empty = it does not change
		var place    : Vector;		// where the cow must be now
		var begin    : Vector;		// where it stood at the start
		var last     : Vector;		// point of the path in the previous frame
		var pos      : Vector;		// now
		var next     : Vector;		// by the end of the coming frame
		var error    : Vector;
		var velocity : Vector;
		var turn     : EulerAngles;
		var fps      : float;
		var length   : float;
		var heading  : float;		// direction of the path; the turn made in Blender is added to it
		var first    : float;		// the same at the start
		var limit    : float;
		var start    : float;
		var time     : float;
		var newTime  : float;
		var delta    : float;
		var maxError : float;
		var data     : CPreAttackEventData;
		var hasEvent : bool;
		var played   : int;
		var scale    : float;
		var stop     : float;
		var toGeralt : Vector;
		var toHero   : float;
		var move     : Vector;		// the way for the coming frame
		var ahead    : float;		// how much of it is directed to Geralt
		var allowed  : float;
		var held     : bool;		// the cow was stopped near Geralt
		var inSlot   : bool;		// played by the graph, otherwise over it

		fps = CowRagePath( animation, path );
		if ( fps <= 0.0f || path.Size() < 2 )
		{
			LogChannel( 'CowRage', "no path for the animation " + animation );
			return;
		}

		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		length = ( path.Size() - 1 ) / fps;
		scale = 1.0f;
		if ( attack && !npc.cowRageCountering )
			scale = CowRagePathScale();
		stop = CowRagePathStop();
		place = npc.GetWorldPosition();
		begin = place;
		last = path[0];
		heading = npc.GetHeading();
		first = heading;

		CowRageUdderScale( animation, udder );
		if ( udder.Size() > 1 )
			npc.CowRageCreateUdder();

		inSlot = PlayOnce( npc, animation, count == 1 );
		if ( inSlot )
			npc.CowRageSetLoop( CowRageIdleAnim() );	// under the slot, it is seen when the slot ends
		else
			npc.CowRageSetLoop( animation );
		start = theGame.GetEngineTimeAsSeconds();

		// stops one frame before the end: the engine would begin the animation again
		while ( time + delta < length * ( count - played ) && npc.IsAlive() && !( attack && npc.cowRageParried ) )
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

			// A slot does not repeat the animation. It is played again one frame before the end, or the pose under the slot
			// would be seen between the repeats.
			if ( inSlot && time + delta >= length && played < count - 1 )
			{
				PlayOnce( npc, animation, played == count - 2 );
				start = npc.cowRageLastTick - length;
				time = length;
			}

			// the animation has begun again, so the path begins again too
			if ( time >= length && played < count - 1 )
			{
				LogPath( npc, animation, begin, place, first, maxError, held );
				played += 1;
				start += length;
				time -= length;
				maxError = 0.0f;
				held = false;
				place = npc.GetWorldPosition();
				begin = place;
				last = path[0];
				heading = npc.GetHeading();
				first = heading;
			}

			if ( udder.Size() > 1 )
				npc.CowRageScaleUdder( PathPoint( udder, time * fps ) );

			// where the cow must be now and how far it is from there
			pos = PathPoint( path, time * fps );
			place += PathStep( last, pos, heading ) * scale;
			last = pos;
			error = place - npc.GetWorldPosition();
			error.Z = 0.0f;
			maxError = MaxF( maxError, VecLength( error ) );

			// the turn to Geralt
			next = PathPoint( path, ( time + delta ) * fps );
			toGeralt = thePlayer.GetWorldPosition() - npc.GetWorldPosition();
			toGeralt.Z = 0.0f;
			toHero = VecLength( toGeralt );
			if ( toHero > 0.1f && thePlayer.IsAlive() )
			{
				limit = CowRageAttackTurn() * delta;
				if ( npc.cowRageCountering )
				{
					limit = 0.0f;
					if ( npc.cowRageCounterTurning )
						limit = CowRageCounterTurn() * delta;
				}
				heading += ClampF( AngleDistance( VecHeading( toGeralt ), heading + next.Z ), -limit, limit );
			}

			// the way for the coming frame and the correction
			velocity = error * ( 1.0f / delta );
			if ( VecLength( velocity ) > CowRagePathCatchUp() )
				velocity = velocity * ( CowRagePathCatchUp() / VecLength( velocity ) );
			velocity += PathStep( pos, next, heading ) * ( scale / delta );

			// Too close to Geralt: only the part of the way that is left to the limit. The path goes on from the place
			// where the cow was stopped, so it does not jump forward when Geralt steps back. The way back is not limited.
			if ( stop > 0.0f && toHero > 0.1f )
			{
				move = velocity * delta;
				ahead = ( move.X * toGeralt.X + move.Y * toGeralt.Y ) / toHero;
				allowed = MaxF( 0.0f, toHero - stop );
				if ( ahead > 0.0f && ahead > allowed )
				{
					held = true;
					place = place - move * ( 1.0f - allowed / ahead );
					velocity = velocity * ( allowed / ahead );
				}
			}
			mover.AddOneFrameTranslationVelocity( velocity );

			turn.Yaw = AngleDistance( heading + next.Z, npc.GetHeading() ) / delta;
			mover.AddOneFrameRotationVelocity( turn );
		}

		npc.CowRageRemoveUdder();

		if ( attack && !hasEvent && !npc.cowRageParried )
			LogChannel( 'CowRage', "the attack event did not come from " + animation + ", there was no damage" );

		LogPath( npc, animation, begin, place, first, maxError, held );
	}

	// The graph updates the idle animation under the slot only during the blend, so the last repeat has one
	private function PlayOnce( npc : CNewNPC, animation : name, last : bool ) : bool
	{
		if ( last )
			return npc.CowRagePlaySlot( animation, 'NPC_ANIM_SLOT', 0.0f, 0.1f );
		return npc.CowRagePlaySlot( animation, 'NPC_ANIM_SLOT', 0.0f, 0.0f );
	}

	// Real numbers, to compare with the path
	private function LogPath( npc : CNewNPC, animation : name, begin : Vector, place : Vector, first : float, maxError : float, held : bool )
	{
		var note : string;

		if ( held )
			note = "; stopped near Geralt";
		LogChannel( 'CowRage', "path " + animation + ": moved " + VecDistance2D( npc.GetWorldPosition(), begin ) + " m, must be " + VecDistance2D( place, begin )
			+ "; turned " + AngleDistance( npc.GetHeading(), first ) + " degrees; largest error " + maxError + " m" + note );
	}

	// The way between two points of the path in the world, when the path is directed to "heading"
	private function PathStep( from : Vector, to : Vector, heading : float ) : Vector
	{
		var front : Vector;
		var right : Vector;

		front = VecFromHeading( heading );
		right.X = front.Y;
		right.Y = -front.X;
		return right * ( to.X - from.X ) + front * ( to.Y - from.Y );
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
