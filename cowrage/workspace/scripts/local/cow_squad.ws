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

// Speed of a cow that takes its point: "towards" is 1 when it goes straight to Geralt, -1 when straight away from him.
// Sideways the speed is the same as towards him, from there to straight away it changes gradually, in steps of 0.05.
function CowRageWalkPartFor( towards : float ) : float
{
	var away : float;
	var part : float;

	away = CowRageWalkPartAway();
	if ( thePlayer.cowRageWalkPart > 0.0f || away <= 0.0f || away == CowRageWalkPart() )
		return CowRageWalkPartNow();

	part = CowRageWalkPart() + ( away - CowRageWalkPart() ) * ClampF( -towards, 0.0f, 1.0f );
	return MaxF( 0.05f, 0.05f * RoundF( part * 20.0f ) );
}

function CowRageShowValues()
{
	var text : string;

	text = "cows: angle " + CowRageAngleNow() + ", radius " + CowRageRadiusNow() + ", speed " + CowRageWalkPartNow() + ", away from Geralt " + CowRageWalkPartFor( -1.0f );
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

// The attack of two cows as soon as two of them are free, without waiting for PairCooldown
exec function cowpair()
{
	var cows : array< CNewNPC >;
	var i    : int;

	theGame.GetNPCsByTag( 'cow', cows );
	for ( i = 0; i < cows.Size(); i += 1 )
	{
		if ( cows[i].cowRageSquad )
			cows[i].cowRageSquad.GetPair().Order();
	}
}

// ---------------------------------------------------------------- squad

class CCowRageSquad
{
	private var side        : CCowRageSide;	// world direction of slot 0, does not follow Geralt's rotation
	private var shifts      : array< float >;	// how far each cow is moved from its angle to have a straight way to Geralt
	private var shiftTimes  : array< float >;	// time of the next check
	private var cows        : array< CNewNPC >;
	private var series      : int;			// number of the current attack series, 0 = none yet
	private var seriesStart : float;
	private var nextSeries  : float;		// when the next series starts
	private var attacker    : CNewNPC;		// the cow whose turn it is now, NULL = none
	private var turn        : int;			// index of the cow that goes next
	private var nextAttack  : float;		// when the next cow may go
	private var archer      : CNewNPC;		// the bandit instead of the third cow, fights by the AI of the game
	private var rush        : CNewNPC;		// the cow that has fallen on Geralt: it does not wait for nextAttack
	private var defeated    : bool;			// all cows are dead
	private var pair        : CCowRagePair;	// the attack of two cows
	private var tower       : CCowRageTower;	// the mega cow, see cow_tower.ws

	public function Setup( angle : float )
	{
		side = new CCowRageSide in this;
		side.Setup( angle );
		pair = new CCowRagePair in this;
		pair.Setup( theGame.GetEngineTimeAsSeconds() );
		tower = new CCowRageTower in this;
		tower.Setup( this, theGame.GetEngineTimeAsSeconds() );
		nextSeries = theGame.GetEngineTimeAsSeconds() + CowRageSeriesPause();
		nextAttack = theGame.GetEngineTimeAsSeconds() + CowRageAttackCooldown();
	}

	public function GetPair() : CCowRagePair
	{
		return pair;
	}

	public function GetTower() : CCowRageTower
	{
		return tower;
	}

	// In the order of their slots
	public function GetCows( out res : array< CNewNPC > )
	{
		res = cows;
	}

	// After the mega cow the attacks begin with the usual pause
	public function DelayAttacks( now : float )
	{
		nextAttack = MaxF( nextAttack, now + CowRageAttackCooldown() );
	}

	// The mega cow goes before all other attacks when its time has come, but does not stop those that have already begun.
	// All three cows must be alive and free.
	private function StartTower( now : float ) : bool
	{
		var i : int;

		if ( !tower.IsDue( now ) || cows.Size() < 3 )
			return false;
		for ( i = 0; i < 3; i += 1 )
		{
			if ( !IsReady( cows[i], now ) || cows[i].cowRageStriking || cows[i].cowRageCounterOrder || cows[i].cowRageAttackOrder )
				return false;
		}
		return tower.Start( cows, now );
	}

	// The attack of two cows goes first when its time has come, but the attacks that have already begun are not stopped.
	// If there are no two free cows or no place for it, the usual attacks go on.
	private function StartPair( now : float ) : bool
	{
		var free : array< CNewNPC >;
		var i    : int;

		if ( !pair.IsDue( now ) )
			return false;
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( IsReady( cows[i], now ) && !cows[i].cowRageStriking && !cows[i].cowRageCounterOrder && !cows[i].cowRageAttackOrder )
				free.PushBack( cows[i] );
		}
		return pair.Start( free, now );
	}

	// Every waiting cow asks this each frame. True = this cow goes to attack now and must call EndTurn later.
	// The cows go one after another; those that cannot fight at the moment are skipped.
	public function StartTurn( cow : CNewNPC, now : float ) : bool
	{
		var i     : int;
		var index : int;

		// the third cow only holds its point
		if ( pair.IsActive() )
		{
			pair.Check( now );
			nextAttack = MaxF( nextAttack, now + CowRageAttackCooldown() );
			return false;
		}

		if ( tower.IsActive() )
		{
			tower.Check( now );
			DelayAttacks( now );
			return false;
		}

		if ( attacker )
		{
			// killed or knocked down on the way
			if ( !IsReady( attacker, now ) )
				EndTurn( attacker, now );
			return false;
		}

		// killed, knocked down or busy with a body: the usual pause for everybody
		if ( rush && !IsReady( rush, now ) )
			rush = NULL;

		if ( !thePlayer.IsAlive() || StartTower( now ) || StartPair( now ) || ( now < nextAttack && rush != cow ) )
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
				rush = NULL;
				turn = index + 1;
				if ( turn >= cows.Size() )
					turn = 0;
				return true;
			}
		}
		return false;
	}

	// This cow attacks as soon as the attack of two cows is over, without AttackCooldown. The order goes on after it.
	public function SetNextTurn( cow : CNewNPC )
	{
		var i : int;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] == cow )
			{
				turn = i;
				rush = cow;
				LogChannel( 'CowRage', "cow " + cow.cowRageSlot + ": attacks next" );
				return;
			}
		}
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
		return cow && cow.IsAlive() && cow.cowRageRaised && !cow.cowRageHelpBody && pair.GetRole( cow ) < 0 && now - cow.cowRageLastTick < 1.0f;
	}

	// The living cow nearest to the body that does not attack, does not go to attack and does not help another body.
	// While it helps, it is not ready for StartTurn, so the other cows attack without it. NULL = everybody is busy now.
	public function FindHelper( body : CNewNPC ) : CNewNPC
	{
		var best     : CNewNPC;
		var bestDist : float;
		var dist     : float;
		var now      : float;
		var i        : int;

		now = theGame.GetEngineTimeAsSeconds();
		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( !IsReady( cows[i], now ) || cows[i] == attacker || cows[i].cowRageStriking
				|| cows[i].cowRageCounterOrder || cows[i].cowRageAttackOrder )
				continue;

			dist = VecDistance2D( cows[i].GetWorldPosition(), body.GetWorldPosition() );
			if ( !best || dist < bestDist )
			{
				best = cows[i];
				bestDist = dist;
			}
		}
		return best;
	}

	// No other cow is closer than this
	public function IsApart( cow : CNewNPC, distance : float ) : bool
	{
		var i : int;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] && cows[i] != cow && VecDistance2D( cows[i].GetWorldPosition(), cow.GetWorldPosition() ) < distance )
				return false;
		}
		return true;
	}

	public function AddCow( cow : CNewNPC )
	{
		cows.PushBack( cow );
	}

	// He is not in the list of cows: no turns, no help, no pair attack and no bar on the screen
	public function SetArcher( bandit : CNewNPC )
	{
		var i : int;

		archer = bandit;
		for ( i = 0; i < cows.Size(); i += 1 )
			MakeFriends( cows[i] );
	}

	// The cow and the archer do not fight each other
	public function MakeFriends( cow : CNewNPC )
	{
		if ( !archer || !cow )
			return;
		archer.SetAttitude( cow, AIA_Friendly );
		cow.SetAttitude( archer, AIA_Friendly );
	}

	// A body that is already rising counts too: nothing can stop it
	public function HasAlive() : bool
	{
		var i : int;

		for ( i = 0; i < cows.Size(); i += 1 )
		{
			if ( cows[i] && ( cows[i].IsAlive() || cows[i].cowRageRiseOrdered ) )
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
			if ( cows[i] && ( cows[i].IsAlive() || !cows[i].cowRageFallen || cows[i].cowRageRiseOrdered ) )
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
			if ( cows[i] && ( cows[i].IsAlive() || cows[i].cowRageRiseOrdered ) && VecDistance( cows[i].GetWorldPosition(), thePlayer.GetWorldPosition() ) < 45.0f )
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

	public function UpdateSide( cow : CNewNPC, now : float )
	{
		side.Update( cow, now );
	}

	public function GetSlotAngle( slot : int ) : float
	{
		// slot 0 in the middle, 1 and 2 on its sides
		if ( slot == 2 )
			return AngleNormalize( side.GetHeading() - CowRageAngleNow() );
		return AngleNormalize( side.GetHeading() + CowRageAngleNow() * slot );
	}

	// The nearest angle to the place of the slot, up to 15 degrees away, with a free point and a straight way to Geralt.
	// 0 if there is none.
	private function GetShift( slot : int ) : float
	{
		var now   : float;
		var angle : float;
		var pos   : Vector;
		var i     : int;

		while ( shifts.Size() <= slot )
		{
			shifts.PushBack( 0.0f );
			shiftTimes.PushBack( 0.0f );
		}

		now = theGame.GetEngineTimeAsSeconds();
		if ( now < shiftTimes[slot] )
			return shifts[slot];

		shiftTimes[slot] = now + 0.3f;
		shifts[slot] = 0.0f;
		for ( i = 0; i < 7; i += 1 )
		{
			angle = 5.0f * ( ( i + 1 ) / 2 );
			if ( i % 2 == 1 )
				angle = -angle;
			pos = thePlayer.GetWorldPosition() + VecFromHeading( GetSlotAngle( slot ) + angle ) * CowRageRadiusNow();
			if ( CowRageOnGround( pos ) && theGame.GetWorld().NavigationCircleTest( pos, 1.0f ) && CowRageStraightWay( pos, thePlayer.GetWorldPosition(), 0.4f ) )
			{
				shifts[slot] = angle;
				return angle;
			}
		}
		return 0.0f;
	}

	// Point for the slot at this moment. Returns false if there is no free place near it.
	public function GetPoint( slot : int, out point : Vector ) : bool
	{
		var world   : CWorld;
		var pos     : Vector;
		var safePos : Vector;
		var z       : float;

		world = theGame.GetWorld();
		pos = thePlayer.GetWorldPosition() + VecFromHeading( AngleNormalize( GetSlotAngle( slot ) + GetShift( slot ) ) ) * CowRageRadiusNow();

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
var cowRageComboOn : bool;				// this attack is the long animation with several strikes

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

@addField(CNewNPC)
var cowRageNeck : CEntity;				// the part between the body and the long udder, exists together with it

// The engine almost ignores the scale of a turned bone, so the long udder is a separate mesh fixed to the bone "udders".
// Its scale comes from Blender, see CowRageUdderScale in cow_paths.ws. The usual udder stays inside of it.
// The part between the body and the udder is one more mesh: it is as wide as the udder, but its length is the distance
// for which the bone is moved from the body, see CowRageUdderMove.
@addMethod(CNewNPC)
function CowRageCreateUdder()
{
	var suffix : string;

	CowRageRemoveUdder();
	suffix = "01.w2ent";
	if ( GetAppearance() == 'cow_02' )
		suffix = "02.w2ent";
	cowRageUdder = CowRageAttachUdder( "gameplay\cowrage\cow_udders\cow_udder_long_" + suffix );
	cowRageNeck = CowRageAttachUdder( "gameplay\cowrage\cow_udders\cow_udder_neck_" + suffix );
}

// A hidden mesh on the bone "udders"
@addMethod(CNewNPC)
function CowRageAttachUdder( path : string ) : CEntity
{
	var template : CEntityTemplate;
	var part     : CEntity;
	var bone     : int;
	var place    : Vector;
	var rotation : EulerAngles;

	bone = GetBoneIndex( 'udders' );
	template = (CEntityTemplate)LoadResource( path, true );
	if ( !template || bone < 0 )
	{
		LogChannel( 'CowRage', "no long udder: " + path );
		return NULL;
	}

	GetBoneWorldPositionAndRotationByIndex( bone, place, rotation );
	part = theGame.CreateEntity( template, place, rotation );
	if ( !part )
		return NULL;
	part.SetHideInGame( true, true );
	if ( !part.CreateAttachmentAtBoneWS( this, 'udders', place, rotation ) )
		LogChannel( 'CowRage', "the long udder is not attached: " + path );
	return part;
}

@addMethod(CNewNPC)
function CowRageScaleUdder( scale : Vector, move : float )
{
	var hide : bool;

	hide = scale.X < 1.05f;
	CowRageScalePart( cowRageUdder, scale, hide );
	scale.X = MaxF( 0.01f, move );			// the neck is 1 m long for 1 m of the way
	CowRageScalePart( cowRageNeck, scale, hide || move < 0.05f );
}

@addMethod(CNewNPC)
function CowRageScalePart( part : CEntity, scale : Vector, hide : bool )
{
	var mesh : CComponent;

	if ( !part )
		return;
	mesh = part.GetComponentByClassName( 'CMeshComponent' );
	if ( !mesh )
		return;
	scale.W = 1.0f;
	mesh.SetScale( scale );
	part.SetHideInGame( hide, true );
}

@addMethod(CNewNPC)
function CowRageRemoveUdder()
{
	if ( cowRageUdder )
		cowRageUdder.Destroy();
	cowRageUdder = NULL;
	if ( cowRageNeck )
		cowRageNeck.Destroy();
	cowRageNeck = NULL;
}

// ---------------------------------------------------------------- sphere on the udder

// In the counterattack the udder itself hits: a sphere goes with the bone "udders" and grows together with the udder.
// Geralt is hit at the moment when the sphere touches him, once, while the attack event of the animation is running.
// The zone from the event is not asked. Parry, dodge, damage and the fall are counted by the game as for any other hit.

@addField(CNewNPC)
var cowRageSphereReady : bool;			// the sphere exists, its place is known

@addField(CNewNPC)
var cowRageSphereOn : bool;				// the attack event is running

@addField(CNewNPC)
var cowRageSphereHit : bool;			// Geralt was touched in this event

@addField(CNewNPC)
var cowRageSpherePos : Vector;

@addField(CNewNPC)
var cowRageSphereSize : float;			// radius now

@addField(CNewNPC)
var cowRageSphereData : CPreAttackEventData;

@addField(CNewNPC)
var cowRageSphereInfo : SAnimationEventAnimInfo;

@wrapMethod(CNewNPC)
function OnPreAttackEvent( animEventName : name, animEventType : EAnimationEventType, data : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
{
	if ( animEventType == AET_DurationEnd && cowRageSphereOn )
	{
		cowRageSphereOn = false;
		CowRageSkipZone();
		if ( !cowRageSphereHit )
			LogChannel( 'CowRage', "cow " + cowRageSlot + ": the udder did not touch Geralt" );
	}

	// 'mega_touch' only says when the colliders hit, the game must not look for targets in its zone
	if ( animEventName == 'mega_touch' )
	{
		cowRageMegaAttack = data.attackName;
		cowRageMegaParry = data.Can_Parry_Attack;
		CowRageMegaTouchEvent( animEventType );
	}
	else if ( animEventName == 'pair_touch' )
		CowRagePairTouchEvent( animEventType );
	else if ( animEventName == 'mega_turn' )
		CowRageMegaTurnEvent( animEventType );
	else
		wrappedMethod( animEventName, animEventType, data, animInfo );

	if ( animEventType == AET_DurationStart && cowRageCountering && cowRageSphereReady )
	{
		cowRageSphereOn = true;
		cowRageSphereHit = false;
		cowRageSphereData = data;
		cowRageSphereInfo = animInfo;
	}
}

// At the end of the event the game does not look for targets in the zone
@addMethod(CActor)
function CowRageSkipZone()
{
	ignoreAttack = true;
}

// The same steps as the game makes when a weapon touches somebody, see OnCollisionFromItem
@addMethod(CActor)
function CowRageTouchHit( target : CGameplayEntity, data : CPreAttackEventData, animation : name, time : float ) : bool
{
	var parriedBy : array< CActor >;
	var weaponId  : SItemUniqueId;
	var parried   : bool;
	var countered : bool;

	weaponId = GetInventory().GetItemFromSlot( data.weaponSlot );
	if ( !GetInventory().IsIdValid( weaponId ) || data.attackName == '' )
	{
		LogChannel( 'CowRage', "the cow touched Geralt, but there is no hit: there is no attackName or the slot " + data.weaponSlot + " is empty" );
		return false;
	}

	hitTargets.Clear();
	hitTargets.PushBack( target );
	parriedBy = TestParryAndCounter( data, weaponId, parried, countered );
	DoAttack( data, weaponId, parried, countered, parriedBy, animation, time );
	return true;
}

// Called every frame of the animation with the scale of the udder in this frame
@addMethod(CNewNPC)
function CowRageMoveSphere( scale : Vector )
{
	var bone   : int;
	var pos    : Vector;
	var size   : float;
	var part   : float;
	var i      : int;
	var count  : int;

	bone = GetBoneIndex( 'udders' );
	if ( bone < 0 )
		return;

	pos = VecTransform( GetBoneWorldMatrixByIndex( bone ), Vector( CowRageCounterSphereOffset() * scale.X, 0.0f, 0.0f, 1.0f ) );
	size = CowRageCounterSphereRadius() * ( scale.X + scale.Y + scale.Z ) / 3.0f;

	if ( cowRageSphereOn && !cowRageSphereHit && thePlayer.IsAlive() )
	{
		// the way since the last frame is checked too, a fast sphere must not jump over Geralt
		count = 1;
		if ( cowRageSphereReady )
			count = Clamp( CeilF( VecDistance( pos, cowRageSpherePos ) / 0.1f ), 1, 20 );
		for ( i = 1; i <= count && !cowRageSphereHit; i += 1 )
		{
			part = (float)i / (float)count;
			if ( CowRageTouchesGeralt( cowRageSpherePos + ( pos - cowRageSpherePos ) * part, cowRageSphereSize + ( size - cowRageSphereSize ) * part ) )
				cowRageSphereHit = true;
		}
		if ( cowRageSphereHit )
		{
			LogChannel( 'CowRage', "cow " + cowRageSlot + ": the udder touched Geralt, radius " + size );
			CowRageTouchHit( thePlayer, cowRageSphereData, GetAnimNameFromEventAnimInfo( cowRageSphereInfo ), GetLocalAnimTimeFromEventAnimInfo( cowRageSphereInfo ) );
		}
	}

	cowRageSpherePos = pos;
	cowRageSphereSize = size;
	cowRageSphereReady = true;
}

@addMethod(CNewNPC)
function CowRageStopSphere()
{
	if ( cowRageSphereOn )
		CowRageSkipZone();
	cowRageSphereOn = false;
	cowRageSphereReady = false;
}

function CowRageTouchesGeralt( center : Vector, size : float ) : bool
{
	var low    : Vector;
	var high   : Vector;
	var radius : float;

	radius = CowRageGeraltBody( low, high );
	low.Z = ClampF( center.Z, low.Z, high.Z );
	return VecDistance( center, low ) <= size + radius;
}

// Geralt is his own capsule, as in the physics of the game. Returns its radius and the ends of its middle line.
function CowRageGeraltBody( out low : Vector, out high : Vector ) : float
{
	var body   : CMovingPhysicalAgentComponent;
	var radius : float;
	var height : float;

	radius = 0.4f;
	height = 1.8f;
	body = (CMovingPhysicalAgentComponent)thePlayer.GetMovingAgentComponent();
	if ( body && body.GetCapsuleRadius() > 0.0f && body.GetCapsuleHeight() > 0.0f )
	{
		radius = body.GetCapsuleRadius();
		height = body.GetCapsuleHeight();
	}

	low = thePlayer.GetWorldPosition();
	high = low;
	low.Z += radius;
	high.Z += MaxF( radius, height - radius );
	return radius;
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
var cowRageWantsHelp : bool;			// this body waits until another cow plays its animation near it

@addField(CNewNPC)
var cowRageHelpFails : int;				// how many times a helper could not reach its place

@addField(CNewNPC)
var cowRageHelper : CNewNPC;			// the cow that was sent to this body

@addField(CNewNPC)
var cowRageHelpBody : CNewNPC;			// this cow is busy with this body, see HoldPoint

@addField(CNewNPC)
var cowRageRiseOrdered : bool;			// this body will rise whatever happens to the others, its new cow is created

@addField(CNewNPC)
var cowRageReviveHitEnd : float;		// until this time the body plays the hit, the new cow waits

@addField(CNewNPC)
var cowRageReviveHitStart : float;

@addField(CNewNPC)
var cowRageReviveHitLast : float;		// time of the last frame

@addField(CNewNPC)
var cowRageReviveHitSlow : float;		// the longest frame during the animation

@addField(CNewNPC)
var cowRageReviveHitFrames : int;

@addField(CNewNPC)
var cowRageReviveLeft : float;			// part of the maximum health that the rising cow has not got back yet

@addField(CNewNPC)
var cowRageHealing : bool;				// the 'heal' event of the revive animation has fired

@addField(CNewNPC)
var cowRageReviveTurning : bool;		// the 'revive_turn' event of the revive animation has fired

// ---------------------------------------------------------------- health and death

// Before the damage is taken, so the very first hit already meets the right health
@wrapMethod(CNewNPC)
function OnTakeDamage( action : W3DamageAction )
{
	if ( HasTag( 'cow' ) )
		CowRageUpdateHealth();

	// the mega cow loses the health of its lower cow
	if ( cowRageSquad && cowRageSquad.GetTower().IsUpper( this ) )
		cowRageSquad.GetTower().TakeBlow( this, action );
	else if ( !cowRageSquad || !cowRageSquad.GetTower().IsSameBlow( this, action ) )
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
	if ( cowRageSquad && HasTag( 'cow' ) && !cowRageDead )
		cowRageSquad.GetTower().LowerDies( this );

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
	var place     : Vector;
	var turn      : EulerAngles;
	var heading   : float;
	var lying     : bool;
	var tower     : bool;
	var time      : float;

	component = GetRootAnimatedComponent();
	if ( !component )
		return;

	if ( cowRagePairPlaying )
	{
		// its body is not where the cow stands for the game
		CowRageBodyPlace( place, heading );
		turn = GetWorldRotation();
		turn.Yaw = heading;
		TeleportWithRotation( place, turn );
		lying = cowRagePairLying;
		cowRagePairPlaying = false;
		cowRagePairLying = false;
	}

	PauseRagdoll( true );
	SetBehaviorVariable( 'HasRagdoll', 0.0f );
	CowRageSetReviveSpeed( 1.0f );
	time = CowRageDeathTime();
	if ( cowRageSquad )
		tower = cowRageSquad.GetTower().StartDeath( this, time );		// the lower one of the mega cow, "time" is changed there
	if ( !tower )
		time = CowRageDeathTime();
	if ( !tower && cowRageReviving && !cowRageWaiting && !cowRageOverGraph )
		blended = CowRagePlaySlot( CowRageDeathAnim(), 'NPC_ANIM_SLOT', CowRageReviveDeathBlend(), 0.0f );
	if ( !blended && !tower )
	{
		CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
		if ( cowRageTowerLying )
			CowRageHoldPose( CowRageTowerFinishAnim( 2, cowRageTowerRole ), cowRageSquad.GetTower().GetFinishTime() );
		else if ( lying )
			CowRageHoldPose( CowRageDeathAnim(), MaxF( 0.0f, CowRageDeathTime() - 0.02f ) );
		else
			component.PlayAnimationOnSkeleton( CowRageDeathAnim(), 0.0f, true, false, 1.0f, false );
	}
	cowRageDead = true;
	if ( lying || cowRageTowerLying )
		AddTimer( 'CowRageDeathEndTimer', 0.1f, false );
	else
		AddTimer( 'CowRageDeathEndTimer', MaxF( 0.1f, time - 0.07f ), false );
	if ( cowRageTowerLying )
		LogChannel( 'CowRage', "cow " + cowRageSlot + ": killed by the fall, stays in this pose" );
	else if ( tower )
		LogChannel( 'CowRage', "death animation: " + CowRageTowerFinishAnim( 2, 0 ) + ", " + time + " s" );
	else if ( blended )
		LogChannel( 'CowRage', "death animation: " + CowRageDeathAnim() + ", killed while rising, blend " + CowRageReviveDeathBlend() );
	else
		LogChannel( 'CowRage', "death animation: " + CowRageDeathAnim() );

	if ( cowRageSquad )
		AddTimer( 'CowRageReviveTimer', MaxF( 0.1f, CowRageReviveDelay() ), false );
}

// It is time to rise, but the body waits for another cow
@addMethod(CNewNPC)
timer function CowRageReviveTimer( delta : float, id : int )
{
	// only cows that hold their points can help
	if ( !CowRageOnlyWalk() || CowRageWalkMode() != 0 )
	{
		CowRageRiseNow();
		return;
	}

	RemoveTimer( 'CowRageCollisionsTimer' );	// it could have been killed as a helper
	EnableCharacterCollisions( false );			// the helper comes closer than the bodies of two cows allow
	cowRageWantsHelp = true;
	AddTimer( 'CowRageHelpTimer', 0.2f, true );
}

// Sends the nearest free cow, and one more if the first was killed on the way
@addMethod(CNewNPC)
timer function CowRageHelpTimer( delta : float, id : int )
{
	if ( !cowRageWantsHelp || !cowRageSquad.HasAlive() )
	{
		if ( cowRageWantsHelp )
			LogChannel( 'CowRage', "no living cows, nobody is revived" );
		cowRageWantsHelp = false;
		RemoveTimer( 'CowRageHelpTimer' );
		return;
	}

	// the place of the helper is found by the pose of the body, so it must have fallen already
	if ( !cowRageFallen || ( cowRageHelper && cowRageHelper.IsAlive() && cowRageHelper.cowRageHelpBody == this ) )
		return;

	cowRageHelper = cowRageSquad.FindHelper( this );
	if ( cowRageHelper )
	{
		cowRageHelper.cowRageHelpBody = this;
		LogChannel( 'CowRage', "cow " + cowRageHelper.cowRageSlot + ": runs to revive cow " + cowRageSlot );
	}
}

// The helper stood closer to the risen cow than their bodies allow, so it collides with nobody until it goes away
@addMethod(CNewNPC)
timer function CowRageCollisionsTimer( delta : float, id : int )
{
	if ( cowRageSquad && !cowRageSquad.IsApart( this, 1.4f ) )
		return;
	EnableCharacterCollisions( true );
	RemoveTimer( 'CowRageCollisionsTimer' );
}

// The game cannot bring an animal back to life, so a new cow takes the place of the body: the same look and slot.
// It is created hidden and is shown in the first pose of the animation at the moment when the body is removed.
@addMethod(CNewNPC)
function CowRageRiseNow()
{
	var template : CEntityTemplate;
	var copy     : CNewNPC;

	cowRageWantsHelp = false;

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
	CowRageLieAsKilled();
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
	cowRageRiseOrdered = true;
}

// The helper has struck its body. From now on the body rises even if the helper is killed.
@addMethod(CNewNPC)
function CowRageStrikeBody()
{
	if ( !cowRageHelpBody || !cowRageHelpBody.cowRageWantsHelp )
		return;

	EnableCharacterCollisions( false );
	AddTimer( 'CowRageCollisionsTimer', 0.5f, true );
	cowRageHelpBody.CowRageTakeReviveHit();
}

// The new cow is created at once, but stays hidden until the hit has ended, see Revive
@addMethod(CNewNPC)
function CowRageTakeReviveHit()
{
	var component : CAnimatedComponent;

	CowRageRiseNow();
	component = GetRootAnimatedComponent();
	if ( !cowRageRiseOrdered || !component || CowRageReviveHitTime() <= 0.0f )
		return;

	LogChannel( 'CowRage', "cow " + cowRageSlot + ": hit by the helper, animation " + CowRageReviveHitAnim() );
	cowRageReviveHitFrames = 0;
	cowRageReviveHitSlow = 0.0f;
	cowRageReviveHitEnd = theGame.GetEngineTimeAsSeconds() + CowRageReviveHitTime() + 1.0f;		// the timer sets the real end
	AddTimer( 'CowRageReviveHitTimer', 0.0f, true );
}

// Every frame. The new cow is created in the frame of the hit and this frame can be long, so the animation begins
// two frames later: otherwise its first poses are skipped. Near the end the poses are set one by one: when
// the animation is over, the engine shows the pose of the graph, and a long frame would let it be seen.
@addMethod(CNewNPC)
timer function CowRageReviveHitTimer( delta : float, id : int )
{
	var component : CAnimatedComponent;
	var now       : float;
	var step      : float;
	var time      : float;
	var last      : float;

	now = theGame.GetEngineTimeAsSeconds();
	component = GetRootAnimatedComponent();
	cowRageReviveHitFrames += 1;
	if ( cowRageReviveHitFrames < 3 && component )
		return;

	if ( cowRageReviveHitFrames == 3 && component )
	{
		component.PlayAnimationOnSkeleton( CowRageReviveHitAnim(), 0.0f, true, false, 1.0f, false );
		cowRageReviveHitStart = now;
		cowRageReviveHitLast = now;
		cowRageReviveHitEnd = now + CowRageReviveHitTime() + 1.0f;
		return;
	}

	step = now - cowRageReviveHitLast;
	cowRageReviveHitLast = now;
	cowRageReviveHitSlow = MaxF( cowRageReviveHitSlow, step );
	time = now - cowRageReviveHitStart;
	last = MaxF( 0.0f, CowRageReviveHitTime() - 0.002f );		// the pose with which the next animation begins

	if ( time >= last || !component )
	{
		CowRageHoldPose( CowRageReviveHitAnim(), last );
		cowRageReviveHitEnd = now;
		RemoveTimer( 'CowRageReviveHitTimer' );
		LogChannel( 'CowRage', "cow " + cowRageSlot + ": " + CowRageReviveHitAnim() + " has ended, frames " + ( cowRageReviveHitFrames - 3 )
			+ ", the longest one " + cowRageReviveHitSlow + " s" );
	}
	else if ( time + MaxF( 0.06f, step * 3.0f ) >= last )
		CowRageHoldPose( CowRageReviveHitAnim(), time );
}

// The body stays in the last pose of the animation
@addMethod(CNewNPC)
timer function CowRageDeathEndTimer( delta : float, id : int )
{
	if ( cowRageTowerBody )
	{
		cowRageTowerBody = false;
		TeleportWithRotation( cowRageTowerBodyPlace, GetWorldRotation() );
	}
	if ( !cowRageTowerLying )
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

	CowRageLieAsKilled();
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
			cowRageSquad.GetTower().GetReacting( this ).CowRagePlayHit( CowRageChooseHit( damageAction.GetSwingDirection() ) );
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
	if ( !cowRageRaised || cowRageTowerReady || cowRageStriking || cowRageCounterOrder || cowRageHelpBody || cowRageSquad.GetPair().IsActive()
		|| cowRageSquad.GetTower().IsActive() )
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
		if ( i == 2 && CowRageArcher() && CowRageCreateArcher( squad, i ) )
			continue;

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
	cowRageTowerRole = slot;
	if ( !cowRageReviving )
		squad.AddCow( this );			// a revived cow takes the place of the body later
	SetAttitude( thePlayer, AIA_Hostile );
	ChangeThreatLevel( 5 );		// the highest in the game, the combat music counts it
	squad.MakeFriends( this );
	CowRageUpdateEnemy();
	AddAnimEventCallback( 'sword', 'OnAnimEvent_CowRageSword' );
	AddAnimEventCallback( 'heal', 'OnAnimEvent_CowRageHeal' );
	AddAnimEventCallback( 'revieve_hit_reaction', 'OnAnimEvent_CowRageReviveHit' );
	AddAnimEventCallback( 'revive_hit_reaction', 'OnAnimEvent_CowRageReviveHit' );		// the same event, if its name is corrected
	AddAnimEventCallback( 'revive_turn', 'OnAnimEvent_CowRageReviveTurn' );
	AddAnimEventCallback( 'counter_turn', 'OnAnimEvent_CowRageCounterTurn' );
	AddAnimEventCallback( 'pair_fly_start', 'OnAnimEvent_CowRagePairThrow' );
	AddAnimEventCallback( 'pair_fall', 'OnAnimEvent_CowRagePairFall' );
	AddAnimEventCallback( 'pair_touch', 'OnAnimEvent_CowRagePairTouch' );
	AddAnimEventCallback( 'mega_touch', 'OnAnimEvent_CowRageMegaTouch' );
	AddAnimEventCallback( 'mega_turn', 'OnAnimEvent_CowRageMegaTurn' );
	AddAnimEventCallback( 'mega_fall', 'OnAnimEvent_CowRageMegaFall' );
	AddAnimEventCallback( 'mega_damage', 'OnAnimEvent_CowRageMegaDamage' );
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

// The event of the helper: its hoof has come to the body
@addMethod(CNewNPC)
event OnAnimEvent_CowRageReviveHit( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( !IsAlive() )
		return false;

	CowRageStrikeBody();
}

// From this moment to the end of the animation the rising cow turns to Geralt
@addMethod(CNewNPC)
event OnAnimEvent_CowRageReviveTurn( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
{
	if ( !cowRageReviving || cowRageReviveTurning || !IsAlive() )
		return false;

	cowRageReviveTurning = true;
	LogChannel( 'CowRage', "cow " + cowRageSlot + ": 'revive_turn' event" );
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

	if ( GetThreatLevel() != 5 )
		ChangeThreatLevel( 5 );		// the game sets it itself when the cow appears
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
		case 'megacow_walk_f_1' :	return 6;
		case 'megacow_walk_f_2' :	return 7;
		case 'megacow_walk_f_3' :	return 8;
		case 'megacow_walk_r_1' :	return 9;
		case 'megacow_walk_r_2' :	return 10;
		case 'megacow_walk_r_3' :	return 11;
		case 'megacow_walk_b_1' :	return 12;
		case 'megacow_walk_b_2' :	return 13;
		case 'megacow_walk_b_3' :	return 14;
		case 'megacow_walk_l_1' :	return 15;
		case 'megacow_walk_l_2' :	return 16;
		case 'megacow_walk_l_3' :	return 17;
		default :				return 0;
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
	inGraph = SetBehaviorVariable( 'CowRageLoops', loop ) && ( loop > 0 || animation == '' );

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
	var arrow : bool;
	var part  : float;

	cow = (CNewNPC)damageData.attacker;
	sword = cow && cow.cowRageSquad && (W3Action_Attack)damageData && damageData.IsActionMelee();
	if ( sword )
	{
		part = CowRageSwordDamage();
		if ( cow.cowRageCountering )
			part = CowRageCounterDamage();
		else if ( cow.cowRageComboOn )
			part = CowRageSeriesDamage();
		if ( cow.cowRageTowerReady )
			part = CowRageSwordDamage();		// the attack event of the mega cow, as one usual strike
		if ( cow.cowRageColliderHit )
			part = cow.cowRageColliderDamage;
	}
	arrow = cow && cow.cowRageArcherSquad && damageData.IsActionRanged();
	if ( arrow )
		part = CowRageArcherDamage();
	if ( sword || arrow )
		damageData.processedDmg.vitalityDamage = part * 3500.0f;

	wrappedMethod( damageData );

	if ( sword || arrow )
	{
		if ( part <= 0.0f )
			damageData.processedDmg.vitalityDamage = 0.0f;		// the game raises it to at least 1
		if ( arrow )
			LogChannel( 'CowRage', "arrow hit, damage before dodge and Quen: " + damageData.processedDmg.vitalityDamage );
		else
			LogChannel( 'CowRage', "sword hit, damage before dodge and Quen: " + damageData.processedDmg.vitalityDamage );
	}
}

// The way between two points of the path in the world, when the path is directed to "heading"
function CowRagePathStep( from : Vector, to : Vector, heading : float ) : Vector
{
	var front : Vector;
	var right : Vector;

	front = VecFromHeading( heading );
	right.X = front.Y;
	right.Y = -front.X;
	return right * ( to.X - from.X ) + front * ( to.Y - from.Y );
}

// Between two frames the place is counted proportionally
function CowRagePathPoint( out path : array< Vector >, frame : float ) : Vector
{
	var i : int;

	i = FloorF( frame );
	if ( i >= path.Size() - 1 )
		return path[ path.Size() - 1 ];
	return path[i] + ( path[ i + 1 ] - path[i] ) * ( frame - i );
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
	var routed     : bool;			// the straight way is blocked, the cow follows the route of the game
	var routeCheck : float;			// time of the next check of the straight way
	var routeClear : float;			// since when the straight way is free again, 0 = it is not
	var routeOrder : float;			// time of the last order to move
	var routeGoal  : Vector;		// where the order leads
	var probeTime  : float;			// since when the way is measured, 0 = begin again
	var probePos   : Vector;
	var probeFails : int;			// how many times the cow did not move, without 3 good seconds between them
	var probeLast  : float;			// time of the last of them
	var bypassEnd  : float;			// until this time the cow goes along bypassDir
	var bypassDir  : Vector;
	var bypassSide : float;			// 1 = left, -1 = right
	var leaving    : bool;			// goes to leaveTo, the navmesh does not hold it
	var leaveTo    : Vector;
	var helpShape    : CCowRageBodyShape;
	var helpKnown    : bool;		// the outline of the body is measured
	var helpGate     : Vector;		// the last point outside of the margin on the way to the place
	var helpArrived  : bool;		// stands at the place and only turns to the body
	var helpPassed   : bool;		// has come to it, goes straight to the place
	var helpPlace    : Vector;
	var helpFace     : Vector;		// the helper looks there during the animation
	var helpNext     : Vector;		// the next point of the way around the body
	var helpNextTime : float;
	var helpNear     : float;		// how long the helper has been near the body without reaching its place, s
	var helpLast     : float;		// time of the last count
	var helpNearest  : bool;		// has given up its first place
	var pairAir    : bool;			// this cow is in the air now: it cannot be killed or knocked down
	var pairClose  : bool;			// it does not collide with the other cow of the pair
	var flying     : bool;
	var wasPhysical : bool;			// physical movement state before the flight
	var towerWalks : bool;			// this cow leads the mega cow and walks
	var towerStep  : int;			// same numbers as in StartStep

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
		EndBypass( npc );
		LeaveTower( npc );
		npc.CowRageSetReviveSpeed( 1.0f );
		if ( npc.IsAlive() )		// the death animation begins from the pose of the slot
			npc.CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
		npc.CowRageSetLoop( '' );
		SetIsInCombat( false );
		ResetSpeed( GetNPC() );
		EndPair( npc );
		if ( npc.cowRageSquad )
			npc.cowRageSquad.GetPair().Interrupt( npc, npc.cowRageLastTick );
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
			npc.cowRageSquad.UpdateSide( npc, npc.cowRageLastTick );	// the side is known when the cows begin to walk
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
	// The cow faces Geralt from the 'revive_turn' event.
	private latent function Revive( npc : CNewNPC )
	{
		var start  : float;
		var time   : float;
		var delta  : float;
		var length : float;

		npc.ActionCancelAll();

		if ( npc.cowRageWaiting )
		{
			// a cow that has just been created is not ready at once, and the body must play the hit to the end
			start = theGame.GetEngineTimeAsSeconds();
			while ( time < 0.3f || ( time < 3.0f && npc.GetHealthPercents() <= 0.0f )
				|| ( npc.cowRageBody && npc.cowRageLastTick < npc.cowRageBody.cowRageReviveHitEnd ) )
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
		npc.cowRageReviveTurning = false;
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

			if ( npc.cowRageReviveTurning )
				FaceGeralt( npc, delta );

			if ( npc.cowRageHealing )
				npc.CowRageHeal( npc.cowRageReviveLeft * MinF( 1.0f, delta / MaxF( 0.001f, length - time ) ) );
			time += delta;
		}

		npc.CowRageSetReviveSpeed( 1.0f );
		if ( !npc.IsAlive() )
			return;

		if ( !npc.cowRageReviveTurning )
			LogChannel( 'CowRage', "no 'revive_turn' event in the animation " + CowRageReviveAnim() + ", the cow did not turn during it" );
		if ( !npc.cowRageHealing )
			LogChannel( 'CowRage', "no 'heal' event in the animation " + CowRageReviveAnim() + ", all the health is given at its end" );
		npc.CowRageHeal( npc.cowRageReviveLeft );		// what is left for the last frame
		npc.cowRageReviveLeft = 0.0f;
		npc.cowRageReviving = false;
		npc.cowRageRaised = true;
		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": revived, health " + npc.GetCurrentHealth() + " of " + npc.GetMaxHealth() );
	}

	// Turns the cow to Geralt for the coming frame, not faster than WalkTurn. The revived cow begins in the direction
	// of the body, so it turns from there without a jump.
	private function FaceGeralt( npc : CNewNPC, delta : float )
	{
		var toGeralt : Vector;
		var turn     : EulerAngles;

		toGeralt = thePlayer.GetWorldPosition() - npc.GetWorldPosition();
		toGeralt.Z = 0.0f;
		if ( delta <= 0.0f || VecLength( toGeralt ) <= 0.1f )
			return;

		turn.Yaw = ClampF( AngleDistance( VecHeading( toGeralt ), npc.GetHeading() ) / delta, -CowRageWalkTurn(), CowRageWalkTurn() );
		npc.GetMovingAgentComponent().GetMovementAdjustor().AddOneFrameRotationVelocity( turn );
	}

	private function EndStrike( npc : CNewNPC )
	{
		npc.cowRageStriking = false;
		npc.cowRageComboOn = false;
		npc.cowRageCountering = false;
		npc.CowRageStopSphere();
		npc.cowRageCounterTurning = false;
		npc.CowRageRemoveUdder();
	}

	// ------------------------------------------------ hold the point

	// The cow faces Geralt all the time and walks to its own point around him, straight, every frame.
	// The animation is chosen by the direction of the walk relative to the body.
	// When its turn comes, the cow walks straight to Geralt, strikes and goes back to its point.
	// The attack is chosen when it begins: one long animation or AttackCount usual strikes. Between the strikes
	// the cow runs after Geralt for AttackPause and strikes at the end of this time wherever he is.
	// If something is in the way, it goes around by the route of the game, see UpdateRoute.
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
		var left     : int;			// how many usual strikes are left in this attack, 0 = it has not begun
		var nextHit  : float;		// when the next of them begins
		var anim     : name;
		var toHero   : float;
		var stopAt   : float;
		var startAt  : float;
		var goal     : Vector;		// where the cow goes now
		var ahead    : Vector;		// the nearest point of the route
		var body     : CNewNPC;		// the cow runs to it to revive it
		var helping  : bool;
		var helpEnd  : float;		// when the cow stops trying to come closer, 0 = it has just been sent
		var toBody   : Vector;		// to the place beside the body
		var far      : float;		// distance to it
		var toNext   : Vector;		// to the next point of the way around the body
		var toLook   : Vector;		// the cow is turned there
		var pair     : CCowRagePair;
		var role     : int;			// in the attack of two cows, -1 = this cow does not take part
		var oldRole  : int;
		var tower    : CCowRageTower;
		var towerRole : int;		// while the cows run together for the mega cow, -1 = they do not
		var oldTower : int;

		var checkTime : float;
		var checkCow  : Vector;

		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		npc.ActionCancelAll();
		npc.CowRageSetLoop( CowRageIdleAnim() );
		last = theGame.GetEngineTimeAsSeconds();
		npc.cowRageSquad.EndTurn( npc, last );		// if the attack was interrupted
		routed = false;
		routeCheck = 0.0f;
		pair = npc.cowRageSquad.GetPair();
		oldRole = -1;
		oldTower = -1;
		tower = npc.cowRageSquad.GetTower();

		while ( npc.IsAlive() && npc.cowRageSquad )
		{
			SleepOneFrame();
			now = theGame.GetEngineTimeAsSeconds();
			npc.cowRageLastTick = now;
			delta = now - last;
			last = now;
			if ( delta <= 0.0f )
				continue;

			npc.cowRageSquad.UpdateSide( npc, now );
			tower.Check( now );
			if ( tower.IsWanted() )
			{
				going = false;
				walking = false;
				left = 0;
				helpEnd = 0.0f;
				npc.cowRageSquad.EndTurn( npc, now );
				pair.Interrupt( npc, now );
				EndPair( npc );
				EndBypass( npc );
				StopRoute( npc );
				ResetSpeed( npc );
				npc.CowRageSetLoop( CowRageIdleAnim() );
				StayInTower( npc );
				last = theGame.GetEngineTimeAsSeconds();
				continue;
			}
			if ( !going && npc.cowRageSquad.StartTurn( npc, now ) )
			{
				going = true;
				giveUp = now + CowRageApproachTime();
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": goes to attack" );
			}
			else if ( going && ( now >= giveUp || !thePlayer.IsAlive() ) )
			{
				going = false;
				left = 0;
				npc.cowRageSquad.EndTurn( npc, now );
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": did not reach Geralt" );
			}

			toGeralt = thePlayer.GetWorldPosition() - npc.GetWorldPosition();
			toGeralt.Z = 0.0f;
			toHero = VecLength( toGeralt );
			strike = going && toHero <= CowRageAttackDistance() + 0.02f
				&& ( toHero <= 0.1f || AbsF( AngleDistance( VecHeading( toGeralt ), npc.GetHeading() ) ) <= CowRageAttackAim() );
			if ( left > 0 )
				strike = going && now >= nextHit;

			// the way to the place of the pair attack is the same as to the body, only there is no body
			pair.Check( now );
			role = pair.GetRole( npc );
			towerRole = tower.GetRunRole( npc );
			if ( role != oldRole || towerRole != oldTower )
				helpEnd = 0.0f;
			oldRole = role;
			oldTower = towerRole;
			if ( role < 0 && towerRole < 0 && pairClose )
				EndPair( npc );

			body = npc.cowRageHelpBody;
			helping = role >= 0 || towerRole >= 0 || ( body && body.cowRageWantsHelp );
			toLook = toGeralt;
			if ( helping )
			{
				if ( helpEnd <= 0.0f )
				{
					helpEnd = now + 15.0f;
					if ( role >= 0 )
						StartRun( pair.GetPlace( role ), pair.GetHeading( role ) );
					else if ( towerRole >= 0 )
						StartRun( tower.GetPlace( towerRole ), tower.GetHeading( towerRole ) );
					else
						StartHelp( npc, body );
				}
				UpdateHelp( npc, now );
				toBody = helpPlace - npc.GetWorldPosition();
				toBody.Z = 0.0f;
				far = VecLength( toBody );
				// once it has come, it does not correct its place any more, unless it is pushed away
				if ( far <= 0.08f )
					helpArrived = true;
				else if ( far > 0.3f )
					helpArrived = false;
				toNext = helpNext - npc.GetWorldPosition();
				toNext.Z = 0.0f;
				toLook = helpFace;
				if ( far > 2.0f && VecLength( toNext ) > 0.1f )
					toLook = toNext;
			}
			else
			{
				npc.cowRageHelpBody = NULL;
				helpEnd = 0.0f;
			}

			if ( npc.cowRageCounterOrder && !thePlayer.IsAlive() )
				npc.cowRageCounterOrder = false;

			if ( role < 0 && towerRole < 0 && ( npc.cowRageCounterOrder || strike || npc.cowRageAttackOrder ) )
			{
				counter = npc.cowRageCounterOrder;
				npc.cowRageCounterOrder = false;
				walking = false;
				EndBypass( npc );
				StopRoute( npc );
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
					anim = CowRageAttackAnim();
					if ( left > 0 )
						left -= 1;
					else if ( RandF() < CowRageSeriesChance() )
					{
						npc.cowRageComboOn = true;
						anim = CowRageSeriesAnim();
					}
					else
						left = CowRageAttackCount() - 1;
					LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": attack " + anim + ", strikes after it " + left );
					PlayWithPath( npc, anim, 1, true );
					if ( !thePlayer.IsAlive() )
						left = 0;
					if ( left > 0 )
					{
						going = true;
						nextHit = theGame.GetEngineTimeAsSeconds() + CowRageAttackPause();
						giveUp = nextHit + CowRageApproachTime();
					}
				}
				EndStrike( npc );
				if ( npc.cowRageParried && npc.IsAlive() )
				{
					// the long animation is dropped, the usual strikes that are left go on after the reaction
					npc.cowRageParried = false;
					LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": parried, animation " + CowRageParryAnim() );
					PlayWithPath( npc, CowRageParryAnim(), 1, false );
					if ( going && left > 0 )
					{
						nextHit = theGame.GetEngineTimeAsSeconds() + CowRageAttackPause();
						giveUp = nextHit + CowRageApproachTime();
					}
				}
				npc.CowRageSetLoop( CowRageIdleAnim() );
				last = theGame.GetEngineTimeAsSeconds();
				if ( going && counter )
				{
					giveUp += last - now;		// the approach goes on after the counterattack
					nextHit += last - now;
				}
				else if ( !going )
					npc.cowRageSquad.EndTurn( npc, last );
				continue;
			}

			if ( role >= 0 )
			{
				if ( far < 3.0f && !pairClose )
				{
					pairClose = true;
					npc.RemoveTimer( 'CowRageCollisionsTimer' );
					npc.EnableCharacterCollisions( false );
				}
				pair.SetReady( role, helpArrived && AbsF( AngleDistance( VecHeading( helpFace ), npc.GetHeading() ) ) <= 3.0f, now );
				if ( pair.IsTime( now ) )
				{
					walking = false;
					EndBypass( npc );
					StopRoute( npc );
					ResetSpeed( npc );
					npc.CowRageSetLoop( CowRageIdleAnim() );
					PlayPair( npc, pair, role );
					last = theGame.GetEngineTimeAsSeconds();
					continue;
				}
				if ( now >= helpEnd && !pair.IsStarted() )
				{
					pair.Cancel( "cow " + npc.cowRageSlot + " has waited too long, to its place " + far + " m", now );
					continue;
				}
			}

			if ( towerRole >= 0 )
			{
				if ( far < 3.0f && !pairClose )
				{
					pairClose = true;
					npc.RemoveTimer( 'CowRageCollisionsTimer' );
					npc.EnableCharacterCollisions( false );
				}
				tower.SetReady( towerRole, helpArrived && AbsF( AngleDistance( VecHeading( helpFace ), npc.GetHeading() ) ) <= 3.0f, now );
				if ( now >= helpEnd && !tower.IsStarted() )
				{
					tower.Break( "cow " + npc.cowRageSlot + " has waited too long, to its place " + far + " m" );
					continue;
				}
			}

			if ( role < 0 && towerRole < 0 && helping && now >= helpEnd )
			{
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": cannot reach the place beside the body, " + far + " m are left" );
				body.cowRageHelpFails += 1;
				npc.cowRageHelpBody = NULL;		// the body asks for help again
				continue;
			}
			if ( role < 0 && towerRole < 0 && helping && helpArrived && AbsF( AngleDistance( VecHeading( helpFace ), npc.GetHeading() ) ) <= 3.0f )
			{
				walking = false;
				EndBypass( npc );
				StopRoute( npc );
				ResetSpeed( npc );
				npc.CowRageSetLoop( CowRageIdleAnim() );
				HelpBody( npc, body );
				last = theGame.GetEngineTimeAsSeconds();
				continue;
			}

			if ( VecLength( toLook ) > 0.1f && ( !routed || CowRageRouteOwnSteps() ) )
			{
				angle = AngleDistance( VecHeading( toLook ), npc.GetHeading() );
				turn.Yaw = ClampF( angle / delta, -CowRageWalkTurn(), CowRageWalkTurn() );
				// the velocity works one frame later, so an exact step would swing the cow around the right angle
				if ( helping )
					turn.Yaw = ClampF( angle / MaxF( delta, 0.1f ), -CowRageWalkTurn(), CowRageWalkTurn() );
				mover.AddOneFrameRotationVelocity( turn );
			}

			if ( going )
			{
				hasPoint = true;
				dist = toHero - CowRageAttackDistance();
				stopAt = 0.0f;
				startAt = 0.01f;
			}
			else if ( helping )
			{
				hasPoint = !helpArrived;
				dist = far;
				stopAt = 0.0f;
				startAt = 0.0f;
				point = helpNext;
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
			{
				EndBypass( npc );
				StopRoute( npc );
				continue;
			}

			goal = point;
			if ( going && toHero > CowRageAttackDistance() )
				goal = thePlayer.GetWorldPosition() - toGeralt * ( CowRageAttackDistance() / toHero );
			else if ( going )
				goal = npc.GetWorldPosition();
			UpdateRoute( npc, goal, going, now );

			if ( routed && !CowRageRouteOwnSteps() )
			{
				// the game moves and turns the cow, with its usual animations
				walking = false;
				EndBypass( npc );
				ResetSpeed( npc );
				npc.CowRageSetLoop( '' );
				continue;
			}

			if ( going )
				dir = toGeralt * ( 1.0f / toHero );
			else if ( helping && VecLength( toNext ) > 0.01f )
				dir = toNext * ( 1.0f / VecLength( toNext ) );
			else if ( helping )
				dir = toBody * ( 1.0f / far );
			else
				dir = toPoint * ( 1.0f / dist );
			if ( routed && RoutePoint( npc, ahead ) )
				dir = ahead;
			if ( !walking )
				probeTime = 0.0f;
			dir = Unstick( npc, dir, speed, now );
			if ( !going && ( !helping || far > 1.5f ) )
				dir = AroundGeralt( dir, toGeralt );
			if ( helping && !helpPassed )
				dir = helpShape.Slide( npc.GetWorldPosition(), dir, MinF( CowRageGeraltSpeed() * CowRageHelpSpeed() * delta, MaxF( 0.02f, VecLength( toNext ) ) ), HelpMargin() );
			newStep = ChooseStep( npc, dir, step, walking );
			if ( going )
				newSpeed = CowRageGeraltSpeed() * CowRageApproachSpeed();
			else if ( helping )
				newSpeed = CowRageGeraltSpeed() * CowRageHelpSpeed();
			else
				newSpeed = CowRageGeraltSpeed() * CowRageWalkPartFor( ( dir.X * toGeralt.X + dir.Y * toGeralt.Y ) / MaxF( 0.1f, toHero ) );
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
			if ( leaving && !helping )
				mover.AddOneFrameTranslationVelocity( ( leaveTo - npc.GetWorldPosition() ) * ( speed / MaxF( 0.1f, VecDistance( leaveTo, npc.GetWorldPosition() ) ) ) );
			else if ( helping && now >= bypassEnd )
			{
				// slows down before the place for the same reason, on the way around the body it does not
				if ( helpPassed )
					mover.AddOneFrameTranslationVelocity( dir * MinF( speed, VecLength( toNext ) / MaxF( delta, 0.12f ) ) );
				else
					mover.AddOneFrameTranslationVelocity( dir * speed );
			}
			else if ( going && left == 0 && now >= bypassEnd && !routed )
				// a little closer than the place of the strike: a cow that slows down there stays behind Geralt while he goes away
				mover.AddOneFrameTranslationVelocity( dir * MinF( speed, ( dist + 0.3f ) / delta ) );
			else if ( going && now >= bypassEnd && !routed )
				mover.AddOneFrameTranslationVelocity( dir * MinF( speed, dist / delta ) );	// not past the place of the strike
			else
				mover.AddOneFrameTranslationVelocity( dir * speed );

			// real numbers, to compare with the settings
			if ( now - checkTime >= 2.0f )
			{
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": moved " + VecDistance2D( npc.GetWorldPosition(), checkCow ) / ( now - checkTime )
					+ " m/s, must be " + speed + "; to the point " + dist + " m, to Geralt " + VecLength( toGeralt ) + " m" );
				if ( VecDistance2D( npc.GetWorldPosition(), checkCow ) < 0.3f * speed * ( now - checkTime ) )
				{
					if ( routed )
						LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": is stuck on the route of the game" );
					else
						LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": is stuck, but the navmesh shows no obstacle here" );
				}
				checkTime = now;
				checkCow = npc.GetWorldPosition();
			}
		}

		EndBypass( npc );
		StopRoute( npc );
		ResetSpeed( npc );
		npc.CowRageSetLoop( '' );
	}

	// The mega cow: the lower cow leads the tower, the others only stay in it
	private latent function StayInTower( npc : CNewNPC )
	{
		var tower : CCowRageTower;
		var now   : float;
		var last  : float;

		tower = npc.cowRageSquad.GetTower();
		towerWalks = false;
		npc.cowRageTowerReady = true;
		last = theGame.GetEngineTimeAsSeconds();
		while ( npc.IsAlive() && tower.IsWanted() )
		{
			SleepOneFrame();
			now = theGame.GetEngineTimeAsSeconds();
			npc.cowRageLastTick = now;
			npc.cowRageCounterOrder = false;
			npc.cowRageAttackOrder = false;
			if ( now > last && tower.IsWanted() )
			{
				tower.Update( npc, now, now - last );
				if ( npc.cowRageTowerRole == 0 && tower.IsStanding() )
					LeadTower( npc, tower, now, now - last );
			}
			last = now;
		}
		EndBypass( npc );
		StopRoute( npc );
		tower.Leave( npc );
	}

	// Between the attacks the mega cow goes after Geralt as one cow does: looks at him all the time, the animation is chosen by
	// the direction of the walk, obstacles are passed by the route of the game. The upper cows are attached and follow.
	private function LeadTower( npc : CNewNPC, tower : CCowRageTower, now : float, delta : float )
	{
		var mover    : CMovementAdjustor;
		var toGeralt : Vector;
		var dir      : Vector;
		var ahead    : Vector;
		var turn     : EulerAngles;
		var dist     : float;
		var left     : float;		// to the place of the attack
		var speed    : float;
		var gap      : float;

		toGeralt = thePlayer.GetWorldPosition() - npc.GetWorldPosition();
		toGeralt.Z = 0.0f;
		dist = VecLength( toGeralt );
		left = dist - tower.GetDistance();

		if ( left <= 0.0f && tower.IsAttackTime( now ) )
		{
			EndBypass( npc );
			StopRoute( npc );
			towerWalks = false;
			tower.StartAttack( now );
			return;
		}

		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		if ( dist > 0.1f )
		{
			turn.Yaw = ClampF( AngleDistance( VecHeading( toGeralt ), npc.GetHeading() ) / delta, -CowRageWalkTurn(), CowRageWalkTurn() );
			mover.AddOneFrameRotationVelocity( turn );
		}

		// before the time of the attack it does not start again after every small step of Geralt
		if ( !towerWalks && !tower.IsAttackTime( now ) )
			gap = CowRageStartDistance();
		if ( left <= gap )
		{
			EndBypass( npc );
			StopRoute( npc );
			towerWalks = false;
			tower.StandStill( now );
			return;
		}

		speed = tower.GetWalkSpeed();
		UpdateRoute( npc, npc.GetWorldPosition() + toGeralt * ( left / dist ), true, now );
		dir = toGeralt * ( 1.0f / dist );
		if ( routed && RoutePoint( npc, ahead ) )
			dir = ahead;
		if ( !towerWalks )
			probeTime = 0.0f;
		dir = Unstick( npc, dir, speed, now );
		towerStep = ChooseStep( npc, dir, towerStep, towerWalks );
		towerWalks = true;
		tower.SetWalk( towerStep, speed );

		if ( leaving )
			mover.AddOneFrameTranslationVelocity( ( leaveTo - npc.GetWorldPosition() ) * ( speed / MaxF( 0.1f, VecDistance( leaveTo, npc.GetWorldPosition() ) ) ) );
		else if ( routed || now < bypassEnd )
			mover.AddOneFrameTranslationVelocity( dir * speed );
		else
			mover.AddOneFrameTranslationVelocity( dir * MinF( speed, ( left + 0.1f ) / delta ) );
	}

	private function LeaveTower( npc : CNewNPC )
	{
		if ( npc.cowRageSquad )
			npc.cowRageSquad.GetTower().Leave( npc );
	}

	// The helper starts. Its place is chosen once, by the position of Geralt at this moment, and does not move any more:
	// to the left or to the right of the line from Geralt to the body, the helper looks at the body across this line.
	// If both places are inside obstacles, those turned by 30 and then by 60 degrees are tried.
	private function StartHelp( npc : CNewNPC, body : CNewNPC )
	{
		var pos    : Vector;
		var middle : Vector;
		var dir    : Vector;
		var place  : Vector;
		var z      : float;
		var angle  : float;
		var first  : float;
		var dist   : float;
		var best   : float;
		var order  : int;
		var i, j   : int;

		if ( !helpShape )
			helpShape = new CCowRageBodyShape in this;
		helpKnown = helpShape.Build( body );
		if ( !helpKnown )
			LogChannel( 'CowRage', "the bones of the body are not found, its place is used instead of the mesh" );
		helpNear = 0.0f;
		helpLast = 0.0f;
		helpNearest = false;
		helpArrived = false;

		pos = npc.GetWorldPosition();
		middle = body.GetWorldPosition();
		if ( helpKnown )
			middle = helpShape.GetMiddle();
		first = VecHeading( thePlayer.GetWorldPosition() - middle );

		best = -1.0f;
		for ( i = 0; i < 3 && best < 0.0f; i += 1 )
		{
			order = ( i + body.cowRageHelpFails ) % 3;
			for ( j = 0; j < 4; j += 1 )
			{
				angle = 90.0f + 30.0f * order;
				if ( j >= 2 )
					angle = 90.0f - 30.0f * order;
				if ( j % 2 == 1 )
					angle = -angle;

				dir = VecFromHeading( AngleNormalize( first + angle ) );
				if ( helpKnown )
					place = helpShape.PlaceAt( dir, HelpNeed() );
				else
					place = middle + dir * ( 1.5f + HelpNeed() );
				if ( theGame.GetWorld().NavigationComputeZ( place, place.Z - 3.0f, place.Z + 3.0f, z ) )
					place.Z = z;

				// the very first one is kept if all of them are inside obstacles
				dist = VecDistance2D( place, pos );
				if ( i == 0 && j == 0 )
					SetHelpPlace( place, dir );
				if ( ( best < 0.0f || dist < best ) && theGame.GetWorld().NavigationCircleTest( place, npc.GetRadius() ) )
				{
					best = dist;
					SetHelpPlace( place, dir );
				}
			}
		}
	}

	// ------------------------------------------------ attack of two cows

	private function StartRun( place : Vector, heading : float )
	{
		helpKnown = false;		// there is no body to go around
		helpNear = 0.0f;
		helpLast = 0.0f;
		helpNearest = false;
		SetHelpPlace( place, VecFromHeading( heading ) * -1.0f );
	}

	// Both cows begin this in the same frame. Until the throw they stand still for the game and the animation carries
	// the bodies, so they do not lose each other. From the 'pair_fly_start' event the second cow is moved to the place where
	// Geralt was at that moment, over what the animation does, and is there when its body comes to the ground.
	private latent function PlayPair( npc : CNewNPC, pair : CCowRagePair, role : int )
	{
		var path      : array< Vector >;
		var animation : name;
		var fps       : float;
		var length    : float;
		var start     : float;
		var time      : float;
		var newTime   : float;
		var delta     : float;
		var base      : Vector;
		var from      : Vector;
		var fromTurn  : float;
		var heading   : float;
		var place     : Vector;
		var now       : Vector;		// the point of the path
		var error     : Vector;
		var part      : float;
		var rot       : EulerAngles;
		var turn      : EulerAngles;
		var pelvis    : Vector;
		var target    : Vector;
		var shift     : Vector;		// from the end of the animation to the target
		var aim       : float;
		var lift, thrown, land, up : float;
		var aimed     : bool;
		var aimTime   : float;
		var landed    : bool;
		var health    : float;
		var mover     : CMovementAdjustor;
		var dust      : CResource;
		var effect    : name;

		animation = CowRagePairThrowAnim();
		if ( role == 1 )
			animation = CowRagePairFlyAnim();
		fps = CowRagePath( animation, path );
		CowRagePairInfo( CowRagePairThrowAnim(), place, aim, pelvis, lift, thrown, land, up );
		base = pair.GetPlace( role );
		heading = pair.GetHeading( role );
		if ( fps <= 0.0f || path.Size() < 2 || !npc.CowRagePlaySlot( animation, 'NPC_ANIM_SLOT', 0.2f, 0.1f ) )
		{
			pair.Cancel( "the animation " + animation + " did not start: it is not imported or has no path", theGame.GetEngineTimeAsSeconds() );
			return;
		}

		length = ( path.Size() - 1 ) / fps;
		from = npc.GetWorldPosition();
		fromTurn = AngleDistance( npc.GetHeading(), heading );
		rot = npc.GetWorldRotation();
		mover = npc.GetMovingAgentComponent().GetMovementAdjustor();
		npc.cowRagePairThrown = false;
		npc.cowRagePairFallen = false;
		npc.cowRagePairLying = false;
		npc.cowRagePairTouch = 0;
		npc.cowRagePairPlaying = true;
		if ( role == 1 )
		{
			SetFlying( npc, true );
			// read from the disk now, not at the moment of the fall
			dust = LoadResource( CowRageDustFile( CowRageDustNow(), effect ), true );
		}
		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": pair animation " + animation + ", from its place " + VecDistance2D( from, base ) + " m, "
			+ fromTurn + " degrees" );
		start = theGame.GetEngineTimeAsSeconds();

		while ( time + delta < length && npc.IsAlive() && pair.GetRole( npc ) >= 0 )
		{
			SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			newTime = npc.cowRageLastTick - start;
			delta = newTime - time;
			time = newTime;
			pair.Check( npc.cowRageLastTick );
			if ( delta <= 0.0f || pair.GetRole( npc ) < 0 )
				continue;

			now = CowRagePathPoint( path, time * fps );
			place = base + CowRagePathStep( path[0], now, heading );

			if ( role == 0 )
			{
				// slowly, for the velocity works one frame later
				error = place - npc.GetWorldPosition();
				error.Z = 0.0f;
				mover.AddOneFrameTranslationVelocity( error * ( 1.0f / MaxF( delta, 0.12f ) ) );
				turn.Yaw = AngleDistance( heading + now.Z, npc.GetHeading() ) / MaxF( delta, 0.1f );
				mover.AddOneFrameRotationVelocity( turn );
				continue;
			}

			TouchInPair( npc, animation, time );
			if ( !pairAir && !landed && time >= lift )
			{
				pairAir = true;
				npc.SetImmortalityMode( AIM_Immortal, AIC_SyncedAnim );
				npc.AddBuffImmunity_AllCritical( 'CowRagePair', true );
			}

			if ( !aimed && ( npc.cowRagePairThrown || time >= land - 0.25f ) )
			{
				if ( !npc.cowRagePairThrown )
					LogChannel( 'CowRage', "no 'pair_fly_start' event in the animations of the pair, the cow aims at Geralt later than it is thrown" );
				aimed = true;
				aimTime = time;
				pair.SetThrown();
				target = thePlayer.GetWorldPosition();
				CowRageOnGround( target );
				now = CowRagePathPoint( path, land * fps );
				npc.cowRageFallPlace = target;
				npc.cowRageFallState = 1;
				shift = target - base - CowRagePathStep( path[0], now, heading ) - CowRagePathStep( Vector( 0.0f, 0.0f, 0.0f ), pelvis, heading + now.Z );
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": thrown at " + time + " s, to Geralt " + VecDistance2D( target, base ) + " m" );
				now = CowRagePathPoint( path, time * fps );
			}

			if ( aimed )
			{
				part = 1.0f;
				if ( !npc.cowRagePairFallen && time < land )
					part = ClampF( ( time - aimTime ) / MaxF( 0.01f, land - aimTime ), 0.0f, 1.0f );
				place += shift * part;
			}

			// only the event decides when it is
			if ( aimed && !landed && npc.cowRagePairFallen )
			{
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": 'pair_fall' event at " + time + " s" );
				landed = true;
				npc.cowRagePairLying = true;
				npc.TeleportWithRotation( place, rot );
				FallOnGround( npc, target );
				EndAir( npc );
				// the fall hurts the cow too; 1 is left if it was killed in the air
				if ( npc.IsAlive() )
				{
					health = npc.GetStat( BCS_Vitality );
					LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": health before the fall " + health + ", the fall takes " + CowRagePairSelfDamage() );
					if ( health <= MaxF( 1.5f, CowRagePairSelfDamage() ) )
						npc.Kill( 'CowRage', true, thePlayer );
					else
						npc.ForceSetStat( BCS_Vitality, health - CowRagePairSelfDamage() );
				}
				if ( !npc.IsAlive() )
					continue;
				npc.cowRageSquad.SetNextTurn( npc );
			}

			if ( landed )
			{
				CowRageOnGround( place );
				if ( time >= up )
					npc.cowRagePairLying = false;
			}

			// from the place where it really stood
			if ( time < 0.3f )
				place += ( from - base ) * ( 1.0f - time / 0.3f );
			rot.Yaw = AngleNormalize( heading + now.Z + fromTurn * MaxF( 0.0f, 1.0f - time / 0.3f ) );
			npc.TeleportWithRotation( place, rot );
		}

		if ( aimed && !landed )
			LogChannel( 'CowRage', "no 'pair_fall' event in the animations of the pair: no dust, no damage" );
		if ( npc.IsAlive() && pair.GetRole( npc ) < 0 )
			LeaveSpin( npc );
		EndPair( npc );
		pair.Leave( npc, theGame.GetEngineTimeAsSeconds() );
	}

	// The other cow is lost before the throw: this one stands up under its own body in a third of a second.
	// The pose comes back to the cow as fast as the cow goes to the body, so on the screen the body stays in its place.
	private latent function LeaveSpin( npc : CNewNPC )
	{
		var from    : Vector;
		var to      : Vector;
		var heading : float;
		var first   : float;
		var rot     : EulerAngles;
		var start   : float;
		var part    : float;

		npc.CowRageBodyPlace( to, heading );
		from = npc.GetWorldPosition();
		first = npc.GetHeading();
		rot = npc.GetWorldRotation();
		npc.CowRagePlaySlot( CowRageIdleAnim(), 'NPC_ANIM_SLOT', 0.3f, 0.2f );
		start = theGame.GetEngineTimeAsSeconds();
		while ( part < 1.0f && npc.IsAlive() )
		{
			SleepOneFrame();
			npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
			part = MinF( 1.0f, ( npc.cowRageLastTick - start ) / 0.3f );
			rot.Yaw = AngleNormalize( first + AngleDistance( heading, first ) * part );
			npc.TeleportWithRotation( from + ( to - from ) * part, rot );
		}
		if ( npc.IsAlive() )
			npc.CowRagePlaySlot( '', 'NPC_ANIM_SLOT', 0.0f, 0.0f );
	}

	// The flying cow hits Geralt with its body inside of the 'pair_touch' events
	private function TouchInPair( npc : CNewNPC, animation : name, time : float )
	{
		var config : CCowRageConfig;
		var part   : int;

		if ( npc.cowRagePairTouch != 1 )
			return;
		part = npc.CowRageGetColliders().Update( thePlayer.IsAlive() );
		if ( part < 0 )
			return;
		npc.cowRagePairTouch = 2;
		config = CowRageConfig();
		LogChannel( 'CowRage', "pair: cow " + npc.cowRageSlot + " touched Geralt with " + config.colliderBones[part] + ", time " + time );
		npc.CowRageColliderTouch( CowRagePairSpinDamage(), CowRageColliderAttack(), config.colliderParry, animation, time );
	}

	private function EndAir( npc : CNewNPC )
	{
		if ( !pairAir )
			return;
		pairAir = false;
		npc.SetImmortalityMode( AIM_None, AIC_SyncedAnim );
		npc.RemoveBuffImmunity_AllCritical( 'CowRagePair' );
	}

	// Everything that the attack of two cows has changed in this cow
	private function EndPair( npc : CNewNPC )
	{
		EndAir( npc );
		SetFlying( npc, false );
		npc.cowRagePairPlaying = false;
		npc.cowRagePairLying = false;
		npc.cowRagePairTouch = 0;
		if ( npc.cowRageFallState == 1 )
			npc.cowRageFallState = 0;
		if ( pairClose && npc.IsAlive() )
		{
			npc.EnableCharacterCollisions( false );
			npc.AddTimer( 'CowRageCollisionsTimer', 0.5f, true );
		}
		pairClose = false;
	}

	// Dust, shake and damage around the place of the fall
	private function FallOnGround( npc : CNewNPC, place : Vector )
	{
		CowRagePlayDust( place );
		CowRagePlayShake( place );

		npc.cowRageFallHit = CowRageInFall( place );
		npc.cowRageFallState = 2;
		npc.cowRageFallEnd = theGame.GetEngineTimeAsSeconds() + 1.0f;
		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": fell, to Geralt " + VecDistance2D( thePlayer.GetWorldPosition(), place ) + " m, the damage reaches " + CowRagePairRadius() + " m" );
		if ( thePlayer.IsAlive() && npc.cowRageFallHit )
			Hit( npc, CowRagePairDamage() * 3500.0f, CowRagePairPush() );
	}

	private function SetHelpPlace( place : Vector, dir : Vector )
	{
		helpPlace = place;
		helpFace = dir * -1.0f;
		helpGate = place;
		helpArrived = false;
		if ( helpKnown )
			helpGate = helpShape.GateTo( place, dir, HelpMargin() );
		helpPassed = false;
		helpNextTime = 0.0f;
	}

	// From the point of the helper to the mesh of the body
	private function HelpNeed() : float
	{
		return MaxF( 0.1f, CowRageHelpDistance() );
	}

	// The nearest place beside the mesh the cow can walk straight to.
	// If there is none, or it did not reach that one too, it stays where it is, if this is not too close to the mesh.
	private function TakeNearestPlace( npc : CNewNPC )
	{
		var pos   : Vector;
		var place : Vector;
		var near  : Vector;
		var dir   : Vector;
		var face  : Vector;
		var dist  : float;
		var best  : float;
		var found : bool;
		var i     : int;

		pos = npc.GetWorldPosition();
		near = helpShape.NearestPlace( pos, HelpNeed(), face );
		best = -1.0f;
		if ( !helpNearest )
		{
			found = CanWalk( npc, pos, near );
			for ( i = 0; i < 24 && !found; i += 1 )
			{
				dir = VecFromHeading( 15.0f * i );
				place = helpShape.PlaceAt( dir, HelpNeed() );
				place.Z = pos.Z;
				dist = VecDistance2D( place, pos );
				if ( ( best < 0.0f || dist < best ) && CanWalk( npc, pos, place ) )
				{
					best = dist;
					SetHelpPlace( place, dir );
				}
			}
		}
		if ( best < 0.0f )
		{
			helpPlace = near;
			if ( !found && helpShape.DistanceTo( pos ) >= MinF( HelpNeed(), CowRageHelpReach() ) )
				helpPlace = pos;
			helpFace = face;
			helpGate = helpPlace;
			helpPassed = true;
			helpArrived = false;
			helpNextTime = 0.0f;
		}

		helpNearest = true;
		EndBypass( npc );
		StopRoute( npc );
		routeCheck = 0.0f;
		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": cannot come to its place beside the body, takes the nearest one, " + VecDistance2D( helpPlace, pos )
			+ " m; straight way " + ( found || best >= 0.0f ) + ", to the mesh " + helpShape.DistanceTo( pos ) + " m" );
	}

	private function CanWalk( npc : CNewNPC, from : Vector, place : Vector ) : bool
	{
		var z : float;

		if ( theGame.GetWorld().NavigationComputeZ( place, place.Z - 3.0f, place.Z + 3.0f, z ) )
			place.Z = z;
		return theGame.GetWorld().NavigationCircleTest( place, npc.GetRadius() )
			&& theGame.GetWorld().NavigationLineTest( from, place, npc.GetRadius(), false, true );
	}

	// How close the point of the running cow may come to the mesh of the body, half of a cow
	private function HelpMargin() : float
	{
		return 0.8f;
	}

	// The next point of the way: around the body to the gate, from there straight to the place
	private function UpdateHelp( npc : CNewNPC, now : float )
	{
		var pos : Vector;

		pos = npc.GetWorldPosition();

		// the time is not reset when the cow runs away and comes back: it is still the same failure
		if ( helpKnown && helpLast > 0.0f && helpShape.DistanceTo( pos ) < 3.0f )
			helpNear += MinF( 0.1f, now - helpLast );
		helpLast = now;
		if ( helpKnown && helpNear > CowRageHelpNearTime() )
		{
			helpNear = 0.0f;
			TakeNearestPlace( npc );
		}

		if ( !helpKnown || VecDistance2D( helpGate, pos ) < 0.3f )
			helpPassed = true;
		if ( helpPassed )
			helpNext = helpPlace;
		else if ( now >= helpNextTime || VecDistance2D( helpNext, pos ) < 0.3f )
		{
			helpNextTime = now + 0.1f;
			helpNext = helpShape.NextPoint( pos, helpGate, HelpMargin() );
		}
	}

	// The cow stands near the body and plays its animation. At the 'revieve_hit_reaction' event the body takes the hit
	// and begins to rise, see CowRageStrikeBody. If this is interrupted before the event (death, knockdown, stun),
	// the body does not rise: this cow comes back or another one is sent, and the animation is played again.
	private latent function HelpBody( npc : CNewNPC, body : CNewNPC )
	{
		var start : float;
		var time  : float;

		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": revives cow " + body.cowRageSlot + ", animation " + CowRageHelpAnim() );
		if ( npc.CowRagePlaySlot( CowRageHelpAnim(), 'NPC_ANIM_SLOT', 0.2f, 0.2f ) )
		{
			start = theGame.GetEngineTimeAsSeconds();
			while ( time < CowRageHelpTime() && npc.IsAlive() )
			{
				SleepOneFrame();
				npc.cowRageLastTick = theGame.GetEngineTimeAsSeconds();
				time = npc.cowRageLastTick - start;
			}
		}
		else
			LogChannel( 'CowRage', "the animation " + CowRageHelpAnim() + " did not start: it is not imported, the body rises without it" );

		if ( !npc.IsAlive() )
			return;

		if ( body && body.cowRageWantsHelp )
		{
			LogChannel( 'CowRage', "no 'revieve_hit_reaction' event in the animation " + CowRageHelpAnim() + ", the body takes the hit at its end" );
			npc.CowRageStrikeBody();
		}
		npc.cowRageHelpBody = NULL;
	}

	// The cow goes straight while the navmesh is free for its size. If something is in the way, the game gets the usual
	// order to move, because it counts the full route only for such an order. Without RouteOwnSteps the order itself moves
	// the cow, with it the cow walks to the nearest point of the route with its own steps, facing Geralt.
	private function UpdateRoute( npc : CNewNPC, goal : Vector, going : bool, now : float )
	{
		var free : bool;
		var type : EMoveType;

		if ( now < routeCheck )
			return;
		routeCheck = now + 0.15f;

		free = theGame.GetWorld().NavigationLineTest( npc.GetWorldPosition(), goal, npc.GetRadius(), false, true );
		if ( !routed && free )
			return;

		if ( !free )
			routeClear = 0.0f;
		else if ( routeClear <= 0.0f )
			routeClear = now;
		else if ( now - routeClear >= 0.4f )
		{
			StopRoute( npc );
			return;
		}

		// the place of the strike may be inside an obstacle, then there is no route to it; Geralt himself can be reached
		type = MT_Walk;
		if ( npc.cowRageHelpBody )
			type = MT_Run;
		if ( going )
		{
			type = MT_Run;
			goal = thePlayer.GetWorldPosition();
		}

		if ( !routed || ( !npc.IsCurrentActionInProgress() && now - routeOrder >= 0.5f ) )
		{
			if ( !routed )
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": the straight way is blocked, takes the route" );
			routed = true;
			routeOrder = now;
			routeGoal = goal;
			npc.ActionCancelAll();
			npc.ActionMoveToAsync( goal, type, 1.0f, 0.3f );
		}
		else if ( VecDistance2D( goal, routeGoal ) > 0.3f )
		{
			routeGoal = goal;
			npc.ActionMoveToChangeTargetAsync( goal, type, 1.0f, 0.3f );
		}
	}

	// Direction to a point of the route. A far point cuts the corners, so the farthest one with a free way to it is taken.
	private function RoutePoint( npc : CNewNPC, out dir : Vector ) : bool
	{
		var pos   : Vector;
		var point : Vector;
		var step  : float;
		var found : bool;

		pos = npc.GetWorldPosition();
		for ( step = 1.5f; step > 0.4f; step -= 0.5f )
		{
			if ( !npc.GetMovingAgentComponent().GetPathPointInDistance( step, point ) )
				continue;
			if ( VecDistance2D( point, pos ) < 0.1f || VecDistance2D( point, pos ) > step + 1.0f )
				continue;

			found = true;
			dir = point - pos;
			dir.Z = 0.0f;
			dir = dir * ( 1.0f / VecLength( dir ) );
			if ( theGame.GetWorld().NavigationLineTest( pos, point, npc.GetRadius(), false, true ) )
				return true;
		}
		return found;
	}

	// Watches whether the cow really moves. If it does not, the cow goes aside for a second, where the navmesh is free.
	// If there is no free side or this has not helped, it goes to the nearest free place and the navmesh does not hold it.
	private function Unstick( npc : CNewNPC, dir : Vector, speed : float, now : float ) : Vector
	{
		var world : CWorld;
		var pos   : Vector;
		var side  : Vector;
		var spot  : Vector;
		var angle : float;
		var moved : float;
		var i     : int;

		world = theGame.GetWorld();
		pos = npc.GetWorldPosition();

		if ( leaving && ( VecDistance2D( pos, leaveTo ) < 0.15f || now >= bypassEnd ) )
		{
			LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": left the obstacle, " + VecDistance2D( pos, leaveTo ) + " m to the free place" );
			EndBypass( npc );
		}

		if ( probeTime <= 0.0f )
		{
			probeTime = now;
			probePos = pos;
		}
		else if ( !leaving && now - probeTime >= 0.5f )
		{
			moved = VecDistance2D( pos, probePos );
			if ( moved >= 0.2f * speed * ( now - probeTime ) )
			{
				if ( now - probeLast >= 3.0f )
					probeFails = 0;
			}
			else
			{
				probeFails += 1;
				probeLast = now;
				LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": does not move, time " + probeFails + "; route " + routed
					+ ", order works " + npc.IsCurrentActionInProgress() + ", place is free " + world.NavigationCircleTest( pos, npc.GetRadius() ) );

				bypassEnd = 0.0f;
				if ( bypassSide == 0.0f )
					bypassSide = 1.0f;
				if ( probeFails <= 2 )
				{
					// 45, 90 and 135 degrees, first to the side of the last time
					for ( i = 0; i < 6 && bypassEnd <= 0.0f; i += 1 )
					{
						angle = 45.0f * ( i / 2 + 1 ) * bypassSide;
						if ( i % 2 == 1 )
							angle = -angle;
						side = VecFromHeading( AngleNormalize( VecHeading( dir ) + angle ) );
						if ( world.NavigationLineTest( pos, pos + side * 1.5f, npc.GetRadius(), false, true ) )
						{
							bypassDir = side;
							bypassEnd = now + 1.0f;
						}
					}
					bypassSide = -bypassSide;		// if this does not help, the other side is the next
				}
				if ( bypassEnd <= 0.0f && world.NavigationFindSafeSpot( pos, npc.GetRadius() + 0.3f, 5.0f, spot ) )
				{
					leaving = true;
					leaveTo = spot;
					bypassEnd = now + 2.0f;
					probeFails = 0;
					HoldOnNavmesh( npc, false );
				}
			}
			probeTime = now;
			probePos = pos;
		}

		if ( leaving )
		{
			probeTime = 0.0f;
			side = leaveTo - pos;
			side.Z = 0.0f;
			if ( VecLength( side ) > 0.01f )
				return side * ( 1.0f / VecLength( side ) );
			return dir;
		}
		if ( now < bypassEnd )
			return bypassDir;
		return dir;
	}

	private function EndBypass( npc : CNewNPC )
	{
		if ( leaving )
			HoldOnNavmesh( npc, true );
		leaving = false;
		bypassEnd = 0.0f;
		probeTime = 0.0f;
		probeFails = 0;
	}

	private function HoldOnNavmesh( npc : CNewNPC, hold : bool )
	{
		var mover : CMovingPhysicalAgentComponent;

		mover = (CMovingPhysicalAgentComponent)npc.GetMovingAgentComponent();
		if ( mover )
			mover.SnapToNavigableSpace( hold );
	}

	private function StopRoute( npc : CNewNPC )
	{
		if ( !routed )
			return;
		routed = false;
		routeClear = 0.0f;
		npc.ActionCancelAll();
		if ( npc.cowRageLoop == '' )
			npc.CowRageSetLoop( CowRageIdleAnim() );
		LogChannel( 'CowRage', "cow " + npc.cowRageSlot + ": leaves the route" );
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
		var moves    : array< float >;	// how far the udder is from the body by frames, empty = always on its place
		var part     : int;
		var far      : float;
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
		if ( npc.cowRageComboOn && attack )
			scale = CowRageSeriesPathScale();
		stop = CowRagePathStop();
		place = npc.GetWorldPosition();
		begin = place;
		last = path[0];
		heading = npc.GetHeading();
		first = heading;

		CowRageUdderScale( animation, udder );
		CowRageUdderMove( animation, moves );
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
			{
				far = 0.0f;
				if ( moves.Size() > 1 )
				{
					part = Clamp( FloorF( time * fps ), 0, moves.Size() - 2 );
					far = moves[part] + ( moves[part + 1] - moves[part] ) * ClampF( time * fps - part, 0.0f, 1.0f );
				}
				npc.CowRageScaleUdder( CowRagePathPoint( udder, time * fps ), far );
				if ( npc.cowRageCountering )
					npc.CowRageMoveSphere( CowRagePathPoint( udder, time * fps ) );
			}

			// where the cow must be now and how far it is from there
			pos = CowRagePathPoint( path, time * fps );
			place += CowRagePathStep( last, pos, heading ) * scale;
			last = pos;
			error = place - npc.GetWorldPosition();
			error.Z = 0.0f;
			maxError = MaxF( maxError, VecLength( error ) );

			// the turn to Geralt
			next = CowRagePathPoint( path, ( time + delta ) * fps );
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
			velocity += CowRagePathStep( pos, next, heading ) * ( scale / delta );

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

		npc.CowRageStopSphere();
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
			Hit( npc, CowRageDamage(), 0 );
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

	// Exactly this damage on any difficulty and in any armor. Quen absorbs it.
	private function Hit( npc : CNewNPC, damage : float, push : int )
	{
		var action : W3DamageAction;
		var mult   : float;
		var type   : name;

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
		// the usual effects of the game, they push Geralt away from the cow
		switch ( push )
		{
			case 1 :	action.AddEffectInfo( EET_Stagger );		break;
			case 2 :	action.AddEffectInfo( EET_LongStagger );	break;
			case 3 :	action.AddEffectInfo( EET_Knockdown );		break;
			case 4 :	action.AddEffectInfo( EET_HeavyKnockdown );	break;
		}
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
