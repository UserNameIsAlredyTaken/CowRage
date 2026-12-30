// Settings of the mod. The values are in the file gameplay\cowrage\config.csv of the workspace: it is read again
// every second while the game is running, scripts do not have to be reloaded.
// The numbers here are used when the file or a line in it is missing. Settings that are rarely needed are only here;
// to change one while the game is running, add its line to the file.
// A new setting: a field with a default, a line in Set, a function at the end, a line in the file.

class CCowRageConfig
{
	public var radius : float;
	public var angle : float;
	public var combatDistance : float;
	public var forgetDistance : float;
	public var startDistance : float;
	public var stopDistance : float;
	public var geraltSpeed : float;
	public var walkPart : float;
	public var walkPartAway : float;
	public var walkTurn : float;
	public var clearance : float;
	public var attackDistance : float;
	public var attackCount : int;
	public var approachSpeed : float;
	public var attackTurn : float;
	public var swordDamage : float;
	public var seriesDamage : float;
	public var seriesChance : float;
	public var seriesPathScale : float;
	public var seriesAnim : name;
	public var attackPause : float;
	public var health : float;
	public var deathAnim : name;
	public var deathTime : float;
	public var trueDeathAnim : name;
	public var trueDeathTime : float;
	public var reviveHealth : float;
	public var reviveStartHealth : float;
	public var reviveDelay : float;
	public var reviveAnim : name;
	public var reviveTime : float;
	public var reviveDuration : float;
	public var reviveDeathBlend : float;
	public var wayFactor : float;
	public var sideChange : float;
	public var helpAnim : name;
	public var helpTime : float;
	public var reviveHitAnim : name;
	public var reviveHitTime : float;
	public var helpSpeed : float;
	public var helpDistance : float;
	public var helpReach : float;
	public var helpNearTime : float;
	public var pairCooldown : float;
	public var pairMinDistance : float;
	public var pairMaxDistance : float;
	public var pairFree : float;
	public var pairDamage : float;
	public var pairRadius : float;
	public var pairSelfDamage : float;
	public var pairSpinDamage : float;
	public var pairShake : float;
	public var pairThrowAnim : name;
	public var pairFlyAnim : name;
	public var pairDust : int;
	public var pairShakeAnim : int;
	public var pairPush : int;
	public var attackCooldown : float;
	public var attackAim : float;
	public var approachTime : float;
	public var routeOwnSteps : bool;
	public var pathScale : float;
	public var pathStop : float;
	public var pathCatchUp : float;
	public var showZones : bool;
	public var archer : bool;
	public var archerCooldown : float;
	public var archerDamage : float;
	public var zoneAngle : float;
	public var counterHits : int;
	public var counterChance : float;
	public var counterDamage : float;
	public var counterTurn : float;
	public var counterAnim : name;
	public var counterZoneAngle : float;
	public var counterSphereRadius : float;
	public var counterSphereOffset : float;
	public var sword : name;
	public var raiseAnim : name;
	public var raiseTime : float;
	public var idleAnim : name;
	public var attackAnim : name;
	public var parryAnim : name;
	public var hitLeftAnim : name;
	public var hitRightAnim : name;
	public var hitTime : float;
	public var walkAnim : name;
	public var walkBackAnim : name;
	public var walkRightAnim : name;
	public var walkLeftAnim : name;
	public var walkAnimSpeed : float;
	public var walkBackAnimSpeed : float;
	public var walkRightAnimSpeed : float;
	public var walkLeftAnimSpeed : float;
	public var onlyWalk : bool;
	public var walkMode : int;
	public var walkStop : float;
	public var walkStart : float;
	public var walkTestTime : float;
	public var runDistance : float;
	public var walkDistance : float;
	public var turnAngle : float;
	public var speed : float;
	public var brakeDistance : float;
	public var seriesPause : float;
	public var seriesDelay : float;
	public var spinTime : float;
	public var spinTurns : float;
	public var flyTime : float;
	public var flyHeight : float;
	public var restTime : float;
	public var damage : float;
	public var hitRadius : float;
	public var colliderDamage : float;
	public var colliderAttack : name;
	// The mega cow
	public var megaCooldown : float;
	public var megaGatherDistance : float;
	public var megaAttackCount : int;
	public var megaAttackPause : float;
	public var megaSecondChance : float;
	public var megaFallDamage : float;
	public var megaApproachSpeed : float;
	public var megaAttackDistance : float;
	public var megaAttackSpeed : float;
	public var megaAttackTurn : float;
	public var megaBlend : float;
	public var megaPathScale : float;
	public var megaPathStop : float;

	// The second attack of the mega cow
	public var mega2ApproachSpeed : float;
	public var mega2AttackDistance : float;
	public var mega2AttackSpeed : float;
	public var mega2AttackTurn : float;
	public var mega2PathScale : float;
	public var mega2PathStop : float;
	public var mega2Blend : float;
	public var mega2Damage : float;
	public var mega2Shake : float;
	public var mega2ShakeAnim : int;
	public var mega2Dust : int;

	public var colliderCows : string;
	public var colliderReaction : int;
	public var colliderParry : bool;
	public var colliderDodge : bool;
	public var showColliders : bool;
	public var colliderPause : float;

	// Capsules around the parts of the body, see CCowRageColliders in cow_tower.ws. The points are in the axes of the bone.
	public var colliderBones : array< name >;
	public var colliderSizes : array< float >;		// radius, 0 = this part does not hit
	public var colliderBegins : array< Vector >;
	public var colliderEnds : array< Vector >;

	default radius = 7.0f;
	default angle = 50.0f;
	default combatDistance = 20.0f;
	default forgetDistance = 40.0f;
	default startDistance = 1.15f;
	default stopDistance = 0.5f;
	default geraltSpeed = 2.2f;
	default walkPart = 0.7f;			// on the way to its point: towards Geralt
	default walkPartAway = 0.0f;		// the same away from Geralt, 0 = as walkPart
	default walkTurn = 180.0f;
	default clearance = 2.5f;
	default attackDistance = 2.0f;
	default attackCount = 2;			// usual strikes in one attack
	default attackPause = 1.0f;			// between them the cow runs after Geralt, s
	default seriesChance = 0.5f;		// of the long animation instead of the usual strikes
	default seriesDamage = 0.05f;		// one strike of it, part of Geralt's starting vitality
	default seriesPathScale = 1.0f;		// as PathScale, but for it
	default seriesAnim = 'cow_attack_sword_series';	// needs a path in cow_paths.ws
	default approachSpeed = 2.0f;
	default attackTurn = 180.0f;
	default swordDamage = 0.1f;
	default health = 500.0f;			// 0 = as it is set in the entity
	default deathAnim = 'death';
	default deathTime = 1.767f;			// length of the animation, s
	default trueDeathAnim = 'truedeath';	// all cows play it when the last one has fallen
	default trueDeathTime = 1.2f;		// length of the animation, s
	default reviveHealth = 0.5f;		// at the end of the animation
	default reviveStartHealth = 0.1f;	// from the start of the animation to its 'heal' event
	default reviveDelay = 10.0f;		// from the death to the start of the animation, s
	default reviveAnim = 'resurect';
	default reviveTime = 4.0f;			// length of the animation as it was exported, s
	default reviveDuration = 4.0f;		// how long the cow really rises, s: the animation is played slower or faster
	default reviveDeathBlend = 0.3f;	// from the pose in which the rising cow was killed to the death animation, s
	default wayFactor = 1.5f;			// longest way from a cow to Geralt, 1 = straight
	default sideChange = 0.05f;			// the cows go to another side only if it has more free place, part of the third of the circle
	default helpAnim = 'friendrevive';	// another cow plays it near the body, then the body rises
	default helpTime = 2.667f;			// length of the animation, s
	default reviveHitAnim = 'revive_hit';	// the body plays it at the event of helpAnim, then rises
	default reviveHitTime = 0.7f;		// length of the animation, s; 0 = the body rises without it
	default helpSpeed = 3.0f;			// how fast this cow runs to the body, 1 = Geralt's walk in combat
	default helpDistance = 0.5f;		// from the point of the helper to the nearest point of the mesh of the body, m
	default helpReach = 0.72f;			// how far the mesh goes forward from the point of the cow in this animation, m
	default pairCooldown = 30.0f;	// from the end of one attack of two cows to the next one, s
	default pairMinDistance = 10.0f;	// from Geralt to the place where the cows meet, m
	default pairMaxDistance = 15.0f;	// the same, the largest
	default pairFree = 5.0f;	// nothing stands closer to this place, m
	default pairDamage = 0.1f;	// part of Geralt's starting vitality
	default pairRadius = 3.0f;	// how far the damage goes from the place of the fall, m
	default pairSpinDamage = 0.1f;
	default pairSelfDamage = 20.0f;	// health the thrown cow loses at the fall
	default pairShake = 1.0f;	// shake of the camera at the fall, 1 = the strongest one of the game
	default pairThrowAnim = 'pair_throw';
	default pairFlyAnim = 'pair_fly';
	default pairDust = 1;		// number of the effect, see CowRageDustFile
	default pairShakeAnim = 1;	// see CowRageShakeName
	default pairPush = 2;		// what happens to Geralt: 0 = nothing, 1 = short stagger, 2 = long stagger, 3 = knockdown, 4 = heavy knockdown
	default helpNearTime = 2.0f;		// after so many seconds near the body the helper takes the nearest place, s
	default attackCooldown = 2.0f;
	default attackAim = 15.0f;
	default approachTime = 10.0f;
	default routeOwnSteps = true;		// how the cow walks around obstacles: with its own steps or as the game does it
	default pathScale = 1.0f;
	default pathStop = 1.5f;
	default pathCatchUp = 3.0f;
	default showZones = true;
	default archerCooldown = 4.0f;		// from one arrow of the bandit to the next one, s
	default archerDamage = 0.13f;		// one arrow, part of Geralt's starting vitality
	default archer = false;				// a bandit with a bow instead of the third cow
	default zoneAngle = 60.0f;
	default counterHits = 4;			// hits outside of the cow's own attack before the roll
	default counterChance = 0.5f;
	default counterDamage = 0.1f;
	default counterSphereRadius = 0.17f;	// of the usual udder, m; grows together with it
	default counterSphereOffset = 0.13f;	// from the bone 'udders' along it, m; grows too
	default counterTurn = 60.0f;		// only inside of the 'counter_turn' events
	default counterAnim = 'cow_counter';	// needs a path in cow_paths.ws
	default counterZoneAngle = 60.0f;	// only for the drawing, the same as rangeAngle of the zone cow_counter
	default sword = 'NPC Rusty No Mans Land sword';
	default raiseAnim = 'rasing';
	default raiseTime = 1.33f;
	default idleAnim = 'combat_idle';
	default parryAnim = 'cow_parryreaction';	// after Geralt's counterattack, needs a path in cow_paths.ws
	default hitLeftAnim = 'hit_r_add';	// Geralt's sword goes from left to right. Additive: lies over any other animation
	default hitRightAnim = 'hit_l_add';	// from right to left
	default hitTime = 0.667f;			// a new reaction does not begin earlier than this after the previous one, s; 0 = no reaction
	default attackAnim = 'cow_attack_sword_simple';
	default walkAnim = 'walk_f';
	default walkBackAnim = 'walk_b';
	default walkRightAnim = 'walk_r';
	default walkLeftAnim = 'walk_l';
	default walkAnimSpeed = 2.4f;
	default walkBackAnimSpeed = 2.4f;
	default walkRightAnimSpeed = 2.1f;
	default walkLeftAnimSpeed = 2.1f;
	default onlyWalk = true;
	default walkMode = 0;
	default walkStop = 2.0f;
	default walkStart = 2.5f;
	default walkTestTime = 2.0f;
	default runDistance = 4.0f;
	default walkDistance = 2.5f;
	default turnAngle = 30.0f;
	default speed = 10.0f;
	default brakeDistance = 3.0f;
	default seriesPause = 7.0f;
	default seriesDelay = 1.0f;
	default spinTime = 1.5f;
	default spinTurns = 2.0f;
	default flyTime = 0.5f;
	default flyHeight = 2.5f;
	default restTime = 5.0f;
	default damage = 700.0f;
	default hitRadius = 1.5f;
	default colliderDamage = 0.01f;
	default colliderAttack = 'attack_heavy';
	default megaCooldown = 50.0f;
	default megaGatherDistance = 10.0f;
	default megaAttackCount = 3;
	default megaAttackPause = 2.0f;
	default megaSecondChance = 0.5f;
	default megaFallDamage = 50.0f;
	default megaApproachSpeed = 2.0f;
	default megaAttackDistance = 3.0f;
	default megaAttackSpeed = 1.0f;
	default megaAttackTurn = 0.0f;
	default megaBlend = 0.1f;
	default megaPathScale = 1.0f;
	default megaPathStop = 1.5f;
	default mega2ApproachSpeed = 2.0f;
	default mega2AttackDistance = 3.0f;
	default mega2AttackSpeed = 1.0f;
	default mega2AttackTurn = 0.0f;
	default mega2PathScale = 1.0f;
	default mega2PathStop = 1.5f;
	default mega2Blend = 0.1f;
	default mega2Damage = 0.1f;
	default mega2Shake = 0.3f;
	default mega2ShakeAnim = 1;
	default mega2Dust = 6;
	default colliderCows = "2 3";			// 1 = the lower one
	default colliderReaction = 2;
	default colliderParry = false;
	default colliderDodge = true;
	default showColliders = false;
	default colliderPause = 0.7f;

	public var text     : string;		// all values as they are in the file, to notice changes
	public var problem  : string;		// the first line that could not be used
	public var nextRead : float;

	// Measured on the mesh of the cow. 'sword' is not a bone: it is the sword in the hand, its blade goes along Z.
	public function SetDefaultColliders()
	{
		AddCollider( 'head', 0.23f, Vector( -0.11f, 0.20f, 0.00f, 1.0f ), Vector( -0.03f, -0.01f, 0.00f, 1.0f ) );
		AddCollider( 'jaw', 0.07f, Vector( 0.14f, 0.02f, 0.00f, 1.0f ), Vector( 0.26f, 0.01f, 0.00f, 1.0f ) );
		AddCollider( 'neck1', 0.12f, Vector( 0.09f, 0.20f, 0.00f, 1.0f ), Vector( 0.28f, -0.08f, 0.00f, 1.0f ) );
		AddCollider( 'spine3', 0.28f, Vector( 0.22f, 0.18f, 0.00f, 1.0f ), Vector( 0.22f, -0.10f, 0.00f, 1.0f ) );
		AddCollider( 'spine2', 0.37f, Vector( 0.17f, 0.16f, 0.00f, 1.0f ), Vector( 0.17f, 0.01f, 0.00f, 1.0f ) );
		AddCollider( 'spine1', 0.36f, Vector( 0.04f, -0.03f, 0.00f, 1.0f ), Vector( 0.07f, 0.14f, 0.00f, 1.0f ) );
		AddCollider( 'udders', 0.16f, Vector( 0.10f, 0.05f, 0.00f, 1.0f ), Vector( 0.10f, -0.05f, 0.00f, 1.0f ) );
		AddCollider( 'l_bicep', 0.13f, Vector( 0.09f, 0.03f, 0.05f, 1.0f ), Vector( 0.21f, -0.03f, 0.02f, 1.0f ) );
		AddCollider( 'r_bicep', 0.13f, Vector( 0.09f, 0.03f, -0.05f, 1.0f ), Vector( 0.21f, -0.03f, -0.02f, 1.0f ) );
		AddCollider( 'l_forearm', 0.07f, Vector( -0.03f, 0.00f, 0.03f, 1.0f ), Vector( 0.26f, -0.03f, -0.01f, 1.0f ) );
		AddCollider( 'r_forearm', 0.07f, Vector( -0.03f, 0.00f, -0.03f, 1.0f ), Vector( 0.26f, -0.03f, 0.01f, 1.0f ) );
		AddCollider( 'l_hand', 0.06f, Vector( 0.08f, -0.01f, 0.00f, 1.0f ), Vector( 0.32f, -0.04f, 0.00f, 1.0f ) );
		AddCollider( 'r_hand', 0.06f, Vector( 0.08f, -0.01f, 0.00f, 1.0f ), Vector( 0.32f, -0.04f, 0.00f, 1.0f ) );
		AddCollider( 'l_thigh', 0.09f, Vector( 0.26f, -0.07f, -0.07f, 1.0f ), Vector( 0.28f, 0.10f, -0.07f, 1.0f ) );
		AddCollider( 'r_thigh', 0.09f, Vector( 0.26f, -0.07f, 0.07f, 1.0f ), Vector( 0.28f, 0.10f, 0.07f, 1.0f ) );
		AddCollider( 'l_shin', 0.08f, Vector( 0.15f, 0.03f, -0.01f, 1.0f ), Vector( 0.22f, 0.01f, 0.00f, 1.0f ) );
		AddCollider( 'r_shin', 0.08f, Vector( 0.15f, 0.03f, 0.01f, 1.0f ), Vector( 0.22f, 0.01f, 0.00f, 1.0f ) );
		AddCollider( 'l_horse', 0.06f, Vector( 0.04f, -0.01f, 0.00f, 1.0f ), Vector( 0.46f, 0.05f, 0.00f, 1.0f ) );
		AddCollider( 'r_horse', 0.06f, Vector( 0.04f, -0.01f, 0.00f, 1.0f ), Vector( 0.46f, 0.05f, 0.00f, 1.0f ) );
		AddCollider( 'sword', 0.05f, Vector( 0.00f, 0.00f, 0.00f, 1.0f ), Vector( 0.00f, 0.00f, 0.83f, 1.0f ) );
	}

	private function AddCollider( bone : name, size : float, begin : Vector, end : Vector )
	{
		colliderBones.PushBack( bone );
		colliderSizes.PushBack( size );
		colliderBegins.PushBack( begin );
		colliderEnds.PushBack( end );
	}

	// "radius x y z x y z", numbers are separated by spaces
	private function SetCollider( key : string, value : string ) : bool
	{
		var numbers : array< float >;
		var bone    : string;
		var rest    : string;
		var word    : string;
		var next    : string;
		var i       : int;

		bone = StrRight( key, StrLen( key ) - 9 );		// without "collider_"
		for ( i = 0; i < colliderBones.Size(); i += 1 )
		{
			if ( StrLower( NameToString( colliderBones[i] ) ) == bone )
				break;
		}
		if ( i == colliderBones.Size() )
			return false;

		rest = Trim( StrReplaceAll( value, ",", "." ) );
		while ( rest != "" )
		{
			if ( !StrSplitFirst( rest, " ", word, next ) )
			{
				word = rest;
				next = "";
			}
			if ( StrFindFirst( "0123456789.-", StrLeft( word, 1 ) ) < 0 )
				break;
			numbers.PushBack( StringToFloat( word, 0.0f ) );
			rest = Trim( next );
		}
		if ( rest != "" || numbers.Size() != 7 )
		{
			Bad( key, value );
			return true;
		}

		colliderSizes[i] = MaxF( 0.0f, numbers[0] );
		colliderBegins[i] = Vector( numbers[1], numbers[2], numbers[3], 1.0f );
		colliderEnds[i] = Vector( numbers[4], numbers[5], numbers[6], 1.0f );
		return true;
	}

	// False = there is no such setting
	private function Set( key : string, value : string, asName : name ) : bool
	{
		if ( key == "radius" ) { radius = Number( key, value, radius ); return true; }
		if ( key == "angle" ) { angle = Number( key, value, angle ); return true; }
		if ( key == "combatdistance" ) { combatDistance = Number( key, value, combatDistance ); return true; }
		if ( key == "forgetdistance" ) { forgetDistance = Number( key, value, forgetDistance ); return true; }
		if ( key == "startdistance" ) { startDistance = Number( key, value, startDistance ); return true; }
		if ( key == "stopdistance" ) { stopDistance = Number( key, value, stopDistance ); return true; }
		if ( key == "geraltspeed" ) { geraltSpeed = Number( key, value, geraltSpeed ); return true; }
		if ( key == "walkpartaway" ) { walkPartAway = MaxF( 0.0f, Number( key, value, walkPartAway ) ); return true; }
		if ( key == "walkpart" ) { walkPart = Number( key, value, walkPart ); return true; }
		if ( key == "walkturn" ) { walkTurn = Number( key, value, walkTurn ); return true; }
		if ( key == "clearance" ) { clearance = Number( key, value, clearance ); return true; }
		if ( key == "attackdistance" ) { attackDistance = Number( key, value, attackDistance ); return true; }
		if ( key == "attackcount" ) { attackCount = Max( 1, RoundMath( Number( key, value, attackCount ) ) ); return true; }
		if ( key == "approachspeed" ) { approachSpeed = MaxF( 0.0f, Number( key, value, approachSpeed ) ); return true; }
		if ( key == "attackturn" ) { attackTurn = MaxF( 0.0f, Number( key, value, attackTurn ) ); return true; }
		if ( key == "sworddamage" ) { swordDamage = MaxF( 0.0f, Number( key, value, swordDamage ) ); return true; }
		if ( key == "seriesdamage" ) { seriesDamage = MaxF( 0.0f, Number( key, value, seriesDamage ) ); return true; }
		if ( key == "serieschance" ) { seriesChance = ClampF( Number( key, value, seriesChance ), 0.0f, 1.0f ); return true; }
		if ( key == "seriespathscale" ) { seriesPathScale = MaxF( 0.0f, Number( key, value, seriesPathScale ) ); return true; }
		if ( key == "seriesanim" ) { seriesAnim = Word( key, value, asName, seriesAnim ); return true; }
		if ( key == "attackpause" ) { attackPause = MaxF( 0.0f, Number( key, value, attackPause ) ); return true; }
		if ( key == "health" ) { health = MaxF( 0.0f, Number( key, value, health ) ); return true; }
		if ( key == "deathanim" ) { deathAnim = Word( key, value, asName, deathAnim ); return true; }
		if ( key == "deathtime" ) { deathTime = MaxF( 0.0f, Number( key, value, deathTime ) ); return true; }
		if ( key == "truedeathanim" ) { trueDeathAnim = Word( key, value, asName, trueDeathAnim ); return true; }
		if ( key == "truedeathtime" ) { trueDeathTime = MaxF( 0.0f, Number( key, value, trueDeathTime ) ); return true; }
		if ( key == "revivehealth" ) { reviveHealth = ClampF( Number( key, value, reviveHealth ), 0.01f, 1.0f ); return true; }
		if ( key == "revivestarthealth" ) { reviveStartHealth = ClampF( Number( key, value, reviveStartHealth ), 0.01f, 1.0f ); return true; }
		if ( key == "revivedelay" ) { reviveDelay = MaxF( 0.0f, Number( key, value, reviveDelay ) ); return true; }
		if ( key == "reviveanim" ) { reviveAnim = Word( key, value, asName, reviveAnim ); return true; }
		if ( key == "revivetime" ) { reviveTime = MaxF( 0.0f, Number( key, value, reviveTime ) ); return true; }
		if ( key == "reviveduration" ) { reviveDuration = MaxF( 0.1f, Number( key, value, reviveDuration ) ); return true; }
		if ( key == "revivedeathblend" ) { reviveDeathBlend = MaxF( 0.0f, Number( key, value, reviveDeathBlend ) ); return true; }
		if ( key == "wayfactor" ) { wayFactor = MaxF( 1.0f, Number( key, value, wayFactor ) ); return true; }
		if ( key == "sidechange" ) { sideChange = MaxF( 0.0f, Number( key, value, sideChange ) ); return true; }
		if ( key == "helpanim" ) { helpAnim = Word( key, value, asName, helpAnim ); return true; }
		if ( key == "helptime" ) { helpTime = MaxF( 0.0f, Number( key, value, helpTime ) ); return true; }
		if ( key == "revivehitanim" ) { reviveHitAnim = Word( key, value, asName, reviveHitAnim ); return true; }
		if ( key == "revivehittime" ) { reviveHitTime = MaxF( 0.0f, Number( key, value, reviveHitTime ) ); return true; }
		if ( key == "helpspeed" ) { helpSpeed = MaxF( 0.1f, Number( key, value, helpSpeed ) ); return true; }
		if ( key == "helpdistance" ) { helpDistance = MaxF( 0.0f, Number( key, value, helpDistance ) ); return true; }
		if ( key == "helpreach" ) { helpReach = MaxF( 0.0f, Number( key, value, helpReach ) ); return true; }
		if ( key == "helpneartime" ) { helpNearTime = MaxF( 0.0f, Number( key, value, helpNearTime ) ); return true; }
		if ( key == "paircooldown" ) { pairCooldown = MaxF( 0.0f, Number( key, value, pairCooldown ) ); return true; }
		if ( key == "pairmindistance" ) { pairMinDistance = MaxF( 0.0f, Number( key, value, pairMinDistance ) ); return true; }
		if ( key == "pairmaxdistance" ) { pairMaxDistance = MaxF( 0.0f, Number( key, value, pairMaxDistance ) ); return true; }
		if ( key == "pairfree" ) { pairFree = MaxF( 0.0f, Number( key, value, pairFree ) ); return true; }
		if ( key == "pairdamage" ) { pairDamage = MaxF( 0.0f, Number( key, value, pairDamage ) ); return true; }
		if ( key == "pairradius" ) { pairRadius = MaxF( 0.0f, Number( key, value, pairRadius ) ); return true; }
		if ( key == "pairspindamage" ) { pairSpinDamage = MaxF( 0.0f, Number( key, value, pairSpinDamage ) ); return true; }
		if ( key == "pairselfdamage" ) { pairSelfDamage = MaxF( 0.0f, Number( key, value, pairSelfDamage ) ); return true; }
		if ( key == "pairshake" ) { pairShake = ClampF( Number( key, value, pairShake ), 0.0f, 1.0f ); return true; }
		if ( key == "pairthrowanim" ) { pairThrowAnim = Word( key, value, asName, pairThrowAnim ); return true; }
		if ( key == "pairflyanim" ) { pairFlyAnim = Word( key, value, asName, pairFlyAnim ); return true; }
		if ( key == "pairdust" ) { pairDust = RoundMath( Number( key, value, pairDust ) ); return true; }
		if ( key == "pairshakeanim" ) { pairShakeAnim = RoundMath( Number( key, value, pairShakeAnim ) ); return true; }
		if ( key == "pairpush" ) { pairPush = Clamp( RoundMath( Number( key, value, pairPush ) ), 0, 4 ); return true; }
		if ( key == "attackcooldown" ) { attackCooldown = Number( key, value, attackCooldown ); return true; }
		if ( key == "attackaim" ) { attackAim = Number( key, value, attackAim ); return true; }
		if ( key == "approachtime" ) { approachTime = Number( key, value, approachTime ); return true; }
		if ( key == "routeownsteps" ) { routeOwnSteps = Flag( key, value, routeOwnSteps ); return true; }
		if ( key == "pathscale" ) { pathScale = Number( key, value, pathScale ); return true; }
		if ( key == "pathstop" ) { pathStop = Number( key, value, pathStop ); return true; }
		if ( key == "pathcatchup" ) { pathCatchUp = Number( key, value, pathCatchUp ); return true; }
		if ( key == "archercooldown" ) { archerCooldown = MaxF( 0.0f, Number( key, value, archerCooldown ) ); return true; }
		if ( key == "archerdamage" ) { archerDamage = MaxF( 0.0f, Number( key, value, archerDamage ) ); return true; }
		if ( key == "archer" ) { archer = Flag( key, value, archer ); return true; }
		if ( key == "showzones" ) { showZones = Flag( key, value, showZones ); return true; }
		if ( key == "zoneangle" ) { zoneAngle = Number( key, value, zoneAngle ); return true; }
		if ( key == "counterhits" ) { counterHits = Max( 1, RoundMath( Number( key, value, counterHits ) ) ); return true; }
		if ( key == "counterchance" ) { counterChance = ClampF( Number( key, value, counterChance ), 0.0f, 1.0f ); return true; }
		if ( key == "counterdamage" ) { counterDamage = MaxF( 0.0f, Number( key, value, counterDamage ) ); return true; }
		if ( key == "counterturn" ) { counterTurn = MaxF( 0.0f, Number( key, value, counterTurn ) ); return true; }
		if ( key == "counteranim" ) { counterAnim = Word( key, value, asName, counterAnim ); return true; }
		if ( key == "countersphereradius" ) { counterSphereRadius = MaxF( 0.01f, Number( key, value, counterSphereRadius ) ); return true; }
		if ( key == "countersphereoffset" ) { counterSphereOffset = Number( key, value, counterSphereOffset ); return true; }
		if ( key == "counterzoneangle" ) { counterZoneAngle = Number( key, value, counterZoneAngle ); return true; }
		if ( key == "sword" ) { sword = Word( key, value, asName, sword ); return true; }
		if ( key == "raiseanim" ) { raiseAnim = Word( key, value, asName, raiseAnim ); return true; }
		if ( key == "raisetime" ) { raiseTime = Number( key, value, raiseTime ); return true; }
		if ( key == "idleanim" ) { idleAnim = Word( key, value, asName, idleAnim ); return true; }
		if ( key == "parryanim" ) { parryAnim = Word( key, value, asName, parryAnim ); return true; }
		if ( key == "hitleftanim" ) { hitLeftAnim = Word( key, value, asName, hitLeftAnim ); return true; }
		if ( key == "hitrightanim" ) { hitRightAnim = Word( key, value, asName, hitRightAnim ); return true; }
		if ( key == "hittime" ) { hitTime = MaxF( 0.0f, Number( key, value, hitTime ) ); return true; }
		if ( key == "attackanim" ) { attackAnim = Word( key, value, asName, attackAnim ); return true; }
		if ( key == "walkanim" ) { walkAnim = Word( key, value, asName, walkAnim ); return true; }
		if ( key == "walkbackanim" ) { walkBackAnim = Word( key, value, asName, walkBackAnim ); return true; }
		if ( key == "walkrightanim" ) { walkRightAnim = Word( key, value, asName, walkRightAnim ); return true; }
		if ( key == "walkleftanim" ) { walkLeftAnim = Word( key, value, asName, walkLeftAnim ); return true; }
		if ( key == "walkanimspeed" ) { walkAnimSpeed = MaxF( 0.01f, Number( key, value, walkAnimSpeed ) ); return true; }
		if ( key == "walkbackanimspeed" ) { walkBackAnimSpeed = MaxF( 0.01f, Number( key, value, walkBackAnimSpeed ) ); return true; }
		if ( key == "walkrightanimspeed" ) { walkRightAnimSpeed = MaxF( 0.01f, Number( key, value, walkRightAnimSpeed ) ); return true; }
		if ( key == "walkleftanimspeed" ) { walkLeftAnimSpeed = MaxF( 0.01f, Number( key, value, walkLeftAnimSpeed ) ); return true; }
		if ( key == "onlywalk" ) { onlyWalk = Flag( key, value, onlyWalk ); return true; }
		if ( key == "walkmode" ) { walkMode = RoundMath( Number( key, value, walkMode ) ); return true; }
		if ( key == "walkstop" ) { walkStop = Number( key, value, walkStop ); return true; }
		if ( key == "walkstart" ) { walkStart = Number( key, value, walkStart ); return true; }
		if ( key == "walktesttime" ) { walkTestTime = Number( key, value, walkTestTime ); return true; }
		if ( key == "rundistance" ) { runDistance = Number( key, value, runDistance ); return true; }
		if ( key == "walkdistance" ) { walkDistance = Number( key, value, walkDistance ); return true; }
		if ( key == "turnangle" ) { turnAngle = Number( key, value, turnAngle ); return true; }
		if ( key == "speed" ) { speed = Number( key, value, speed ); return true; }
		if ( key == "brakedistance" ) { brakeDistance = MaxF( 0.01f, Number( key, value, brakeDistance ) ); return true; }
		if ( key == "seriespause" ) { seriesPause = Number( key, value, seriesPause ); return true; }
		if ( key == "seriesdelay" ) { seriesDelay = Number( key, value, seriesDelay ); return true; }
		if ( key == "spintime" ) { spinTime = MaxF( 0.01f, Number( key, value, spinTime ) ); return true; }
		if ( key == "spinturns" ) { spinTurns = Number( key, value, spinTurns ); return true; }
		if ( key == "flytime" ) { flyTime = MaxF( 0.01f, Number( key, value, flyTime ) ); return true; }
		if ( key == "flyheight" ) { flyHeight = Number( key, value, flyHeight ); return true; }
		if ( key == "resttime" ) { restTime = Number( key, value, restTime ); return true; }
		if ( key == "damage" ) { damage = Number( key, value, damage ); return true; }
		if ( key == "colliderdamage" ) { colliderDamage = MaxF( 0.0f, Number( key, value, colliderDamage ) ); return true; }
		if ( key == "colliderattack" ) { colliderAttack = Word( key, value, asName, colliderAttack ); return true; }
		if ( key == "megacooldown" ) { megaCooldown = MaxF( 0.0f, Number( key, value, megaCooldown ) ); return true; }
		if ( key == "megagatherdistance" ) { megaGatherDistance = MaxF( 1.0f, Number( key, value, megaGatherDistance ) ); return true; }
		if ( key == "megaattackcount" ) { megaAttackCount = Max( 1, RoundMath( Number( key, value, megaAttackCount ) ) ); return true; }
		if ( key == "megaattackpause" ) { megaAttackPause = MaxF( 0.0f, Number( key, value, megaAttackPause ) ); return true; }
		if ( key == "megasecondchance" ) { megaSecondChance = ClampF( Number( key, value, megaSecondChance ), 0.0f, 1.0f ); return true; }
		if ( key == "megafalldamage" ) { megaFallDamage = MaxF( 0.0f, Number( key, value, megaFallDamage ) ); return true; }
		if ( key == "megaapproachspeed" ) { megaApproachSpeed = MaxF( 0.1f, Number( key, value, megaApproachSpeed ) ); return true; }
		if ( key == "megaattackdistance" ) { megaAttackDistance = MaxF( 0.1f, Number( key, value, megaAttackDistance ) ); return true; }
		if ( key == "megaattackspeed" ) { megaAttackSpeed = ClampF( Number( key, value, megaAttackSpeed ), 0.1f, 5.0f ); return true; }
		if ( key == "megaattackturn" ) { megaAttackTurn = MaxF( 0.0f, Number( key, value, megaAttackTurn ) ); return true; }
		if ( key == "megablend" ) { megaBlend = MaxF( 0.0f, Number( key, value, megaBlend ) ); return true; }
		if ( key == "megapathscale" ) { megaPathScale = MaxF( 0.0f, Number( key, value, megaPathScale ) ); return true; }
		if ( key == "megapathstop" ) { megaPathStop = MaxF( 0.0f, Number( key, value, megaPathStop ) ); return true; }
		if ( key == "mega2approachspeed" ) { mega2ApproachSpeed = MaxF( 0.1f, Number( key, value, mega2ApproachSpeed ) ); return true; }
		if ( key == "mega2attackdistance" ) { mega2AttackDistance = MaxF( 0.1f, Number( key, value, mega2AttackDistance ) ); return true; }
		if ( key == "mega2attackspeed" ) { mega2AttackSpeed = ClampF( Number( key, value, mega2AttackSpeed ), 0.1f, 5.0f ); return true; }
		if ( key == "mega2attackturn" ) { mega2AttackTurn = MaxF( 0.0f, Number( key, value, mega2AttackTurn ) ); return true; }
		if ( key == "mega2pathscale" ) { mega2PathScale = MaxF( 0.0f, Number( key, value, mega2PathScale ) ); return true; }
		if ( key == "mega2pathstop" ) { mega2PathStop = MaxF( 0.0f, Number( key, value, mega2PathStop ) ); return true; }
		if ( key == "mega2blend" ) { mega2Blend = MaxF( 0.0f, Number( key, value, mega2Blend ) ); return true; }
		if ( key == "mega2damage" ) { mega2Damage = MaxF( 0.0f, Number( key, value, mega2Damage ) ); return true; }
		if ( key == "mega2shake" ) { mega2Shake = ClampF( Number( key, value, mega2Shake ), 0.0f, 1.0f ); return true; }
		if ( key == "mega2shakeanim" ) { mega2ShakeAnim = RoundMath( Number( key, value, mega2ShakeAnim ) ); return true; }
		if ( key == "mega2dust" ) { mega2Dust = RoundMath( Number( key, value, mega2Dust ) ); return true; }
		if ( key == "collidercows" ) { colliderCows = value; return true; }
		if ( key == "colliderreaction" ) { colliderReaction = Clamp( RoundMath( Number( key, value, colliderReaction ) ), 0, 2 ); return true; }
		if ( key == "colliderparry" ) { colliderParry = Flag( key, value, colliderParry ); return true; }
		if ( key == "colliderdodge" ) { colliderDodge = Flag( key, value, colliderDodge ); return true; }
		if ( key == "showcolliders" ) { showColliders = Flag( key, value, showColliders ); return true; }
		if ( key == "colliderpause" ) { colliderPause = MaxF( 0.0f, Number( key, value, colliderPause ) ); return true; }
		if ( StrBeginsWith( key, "collider_" ) )
			return SetCollider( key, value );
		if ( key == "hitradius" ) { hitRadius = Number( key, value, hitRadius ); return true; }
		return false;
	}

	private function Bad( key : string, value : string )
	{
		if ( problem == "" )
			problem = key + "=" + value;
	}

	// "1,5" is the same as "1.5"
	private function Number( key : string, value : string, old : float ) : float
	{
		value = StrReplace( value, ",", "." );
		if ( value == "" || StrFindFirst( "0123456789.-", StrLeft( value, 1 ) ) < 0 )
		{
			Bad( key, value );
			return old;
		}
		return StringToFloat( value, old );
	}

	private function Flag( key : string, value : string, old : bool ) : bool
	{
		value = StrLower( value );
		if ( value == "true" || value == "1" )
			return true;
		if ( value == "false" || value == "0" )
			return false;
		Bad( key, value );
		return old;
	}

	// The engine makes the name from the text exactly as it is in the file, so spaces around it are an error
	private function Word( key : string, value : string, asName : name, old : name ) : name
	{
		if ( value == "" || NameToString( asName ) != value )
		{
			Bad( key, value );
			return old;
		}
		return asName;
	}

	private function Trim( value : string ) : string
	{
		while ( StrLen( value ) > 0 && ( StrLeft( value, 1 ) == " " || StrLeft( value, 1 ) == StrChar( 9 ) ) )
			value = StrRight( value, StrLen( value ) - 1 );
		while ( StrLen( value ) > 0 && ( StrRight( value, 1 ) == " " || StrRight( value, 1 ) == StrChar( 9 ) ) )
			value = StrLeft( value, StrLen( value ) - 1 );
		return value;
	}

	public function Fill( table : C2dArray )
	{
		var i     : int;
		var key   : string;
		var value : string;

		text = CowRageConfigText( table );
		for ( i = 0; i < table.GetNumRows(); i += 1 )
		{
			key = Trim( table.GetValueAt( 0, i ) );
			if ( key == "" || StrLeft( key, 1 ) == "#" )
				continue;
			value = Trim( table.GetValueAt( 1, i ) );
			if ( !Set( StrLower( key ), value, table.GetValueAtAsName( 1, i ) ) )
				Bad( key, value );
		}
	}
}

@addField(CR4Player)
var cowRageConfig : CCowRageConfig;

// "" = the file has no settings, for example it is being saved right now
function CowRageConfigText( table : C2dArray ) : string
{
	var i   : int;
	var key : string;
	var res : string;

	for ( i = 0; i < table.GetNumRows(); i += 1 )
	{
		key = table.GetValueAt( 0, i );
		if ( key != "" && StrLeft( key, 1 ) != "#" )
			res = res + key + "=" + table.GetValueAt( 1, i ) + ";";
	}
	return res;
}

// LoadCSVDirect opens the file on the disk every time, LoadCSV would keep the first version in memory.
// Returns what happened, for cowconfig.
function CowRageReadConfig() : string
{
	var geralt : CR4Player;
	var table  : C2dArray;
	var old    : CCowRageConfig;
	var fresh  : CCowRageConfig;
	var text   : string;

	geralt = thePlayer;
	old = geralt.cowRageConfig;
	table = LoadCSVDirect( "gameplay\cowrage\config.csv", "=" );
	if ( table )
		text = CowRageConfigText( table );

	if ( old )
	{
		old.nextRead = theGame.GetEngineTimeAsSeconds() + 1.0f;
		if ( text == "" )
			return "cows: the config file is not found or empty";
		if ( text == old.text )
			return CowRageConfigState( old );
	}

	fresh = new CCowRageConfig in geralt;
	fresh.SetDefaultColliders();
	fresh.nextRead = theGame.GetEngineTimeAsSeconds() + 1.0f;
	if ( text != "" )
		fresh.Fill( table );
	geralt.cowRageConfig = fresh;

	// a value changed in the file is stronger than the one given in the console before
	if ( old )
	{
		if ( old.radius != fresh.radius )
			geralt.cowRageRadius = 0.0f;
		if ( old.angle != fresh.angle )
			geralt.cowRageAngle = 0.0f;
		if ( old.walkPart != fresh.walkPart || old.walkPartAway != fresh.walkPartAway )
			geralt.cowRageWalkPart = 0.0f;
		if ( old.showZones != fresh.showZones )
		{
			geralt.cowRageZonesMode = 0;
			theGame.SetShowFlag( SHOW_AIRanges, CowRageDrawsNow() );
		}
		if ( old.showColliders != fresh.showColliders )
		{
			geralt.cowRageCollidersMode = 0;
			theGame.SetShowFlag( SHOW_AIRanges, CowRageDrawsNow() );
		}
	}

	if ( text == "" )
		text = "cows: the config file is not found or empty, default settings are used";
	else
		text = CowRageConfigState( fresh );
	LogChannel( 'CowRage', text );
	if ( old || fresh.problem != "" || fresh.text == "" )
		theGame.GetGuiManager().ShowNotification( text );
	return text;
}

function CowRageConfigState( config : CCowRageConfig ) : string
{
	if ( config.problem != "" )
		return "cows: config loaded, but this line is wrong: " + config.problem;
	return "cows: config loaded";
}

function CowRageConfig() : CCowRageConfig
{
	if ( !thePlayer.cowRageConfig || theGame.GetEngineTimeAsSeconds() >= thePlayer.cowRageConfig.nextRead )
		CowRageReadConfig();
	return thePlayer.cowRageConfig;
}

// Reads the file at once and shows whether it is fine
exec function cowconfig()
{
	theGame.GetGuiManager().ShowNotification( CowRageReadConfig() );
}

// ---------------------------------------------------------------- settings for the other scripts

function CowRageRadius() : float { return CowRageConfig().radius; }
function CowRageAngle() : float { return CowRageConfig().angle; }
function CowRageCombatDistance() : float { return CowRageConfig().combatDistance; }
function CowRageForgetDistance() : float { return CowRageConfig().forgetDistance; }
function CowRageStartDistance() : float { return CowRageConfig().startDistance; }
function CowRageStopDistance() : float { return CowRageConfig().stopDistance; }
function CowRageGeraltSpeed() : float { return CowRageConfig().geraltSpeed; }
function CowRageWalkPartAway() : float { return CowRageConfig().walkPartAway; }
function CowRageWalkPart() : float { return CowRageConfig().walkPart; }
function CowRageWalkTurn() : float { return CowRageConfig().walkTurn; }
function CowRageClearance() : float { return CowRageConfig().clearance; }
function CowRageAttackDistance() : float { return CowRageConfig().attackDistance; }
function CowRageAttackCount() : int { return CowRageConfig().attackCount; }
function CowRageApproachSpeed() : float { return CowRageConfig().approachSpeed; }
function CowRageAttackTurn() : float { return CowRageConfig().attackTurn; }
function CowRageSeriesDamage() : float { return CowRageConfig().seriesDamage; }
function CowRageSeriesChance() : float { return CowRageConfig().seriesChance; }
function CowRageSeriesPathScale() : float { return CowRageConfig().seriesPathScale; }
function CowRageSeriesAnim() : name { return CowRageConfig().seriesAnim; }
function CowRageAttackPause() : float { return CowRageConfig().attackPause; }
function CowRageSwordDamage() : float { return CowRageConfig().swordDamage; }
function CowRageHealth() : float { return CowRageConfig().health; }
function CowRageDeathAnim() : name { return CowRageConfig().deathAnim; }
function CowRageDeathTime() : float { return CowRageConfig().deathTime; }
function CowRageTrueDeathAnim() : name { return CowRageConfig().trueDeathAnim; }
function CowRageTrueDeathTime() : float { return CowRageConfig().trueDeathTime; }
function CowRageReviveHealth() : float { return CowRageConfig().reviveHealth; }
function CowRageReviveStartHealth() : float { return MinF( CowRageConfig().reviveStartHealth, CowRageConfig().reviveHealth ); }
function CowRageWayFactor() : float { return CowRageConfig().wayFactor; }
function CowRageSideChange() : float { return CowRageConfig().sideChange; }
function CowRageHelpAnim() : name { return CowRageConfig().helpAnim; }
function CowRageHelpTime() : float { return CowRageConfig().helpTime; }
function CowRageReviveHitAnim() : name { return CowRageConfig().reviveHitAnim; }
function CowRageReviveHitTime() : float { return CowRageConfig().reviveHitTime; }
function CowRageHelpSpeed() : float { return CowRageConfig().helpSpeed; }
function CowRageHelpDistance() : float { return CowRageConfig().helpDistance; }
function CowRageHelpReach() : float { return CowRageConfig().helpReach; }
function CowRagePairCooldown() : float { return CowRageConfig().pairCooldown; }
function CowRagePairMinDistance() : float { return CowRageConfig().pairMinDistance; }
function CowRagePairMaxDistance() : float { return CowRageConfig().pairMaxDistance; }
function CowRagePairFree() : float { return CowRageConfig().pairFree; }
function CowRagePairDamage() : float { return CowRageConfig().pairDamage; }
function CowRagePairRadius() : float { return CowRageConfig().pairRadius; }
function CowRagePairSpinDamage() : float { return CowRageConfig().pairSpinDamage; }
function CowRagePairSelfDamage() : float { return CowRageConfig().pairSelfDamage; }
function CowRagePairShake() : float { return CowRageConfig().pairShake; }
function CowRagePairThrowAnim() : name { return CowRageConfig().pairThrowAnim; }
function CowRagePairFlyAnim() : name { return CowRageConfig().pairFlyAnim; }
function CowRagePairDust() : int { return CowRageConfig().pairDust; }
function CowRagePairShakeAnim() : int { return CowRageConfig().pairShakeAnim; }
function CowRagePairPush() : int { return CowRageConfig().pairPush; }
function CowRageHelpNearTime() : float { return CowRageConfig().helpNearTime; }
function CowRageReviveDelay() : float { return CowRageConfig().reviveDelay; }
function CowRageReviveAnim() : name { return CowRageConfig().reviveAnim; }
function CowRageReviveTime() : float { return CowRageConfig().reviveTime; }
function CowRageReviveDuration() : float { return CowRageConfig().reviveDuration; }
function CowRageReviveDeathBlend() : float { return CowRageConfig().reviveDeathBlend; }
function CowRageAttackCooldown() : float { return CowRageConfig().attackCooldown; }
function CowRageAttackAim() : float { return CowRageConfig().attackAim; }
function CowRageRouteOwnSteps() : bool { return CowRageConfig().routeOwnSteps; }
function CowRageApproachTime() : float { return CowRageConfig().approachTime; }
function CowRagePathScale() : float { return CowRageConfig().pathScale; }
function CowRagePathStop() : float { return CowRageConfig().pathStop; }
function CowRagePathCatchUp() : float { return CowRageConfig().pathCatchUp; }
function CowRageArcherCooldown() : float { return CowRageConfig().archerCooldown; }
function CowRageArcherDamage() : float { return CowRageConfig().archerDamage; }
function CowRageArcher() : bool { return CowRageConfig().archer; }
function CowRageShowZones() : bool { return CowRageConfig().showZones; }
function CowRageZoneAngle() : float { return CowRageConfig().zoneAngle; }
function CowRageCounterHits() : int { return CowRageConfig().counterHits; }
function CowRageCounterChance() : float { return CowRageConfig().counterChance; }
function CowRageCounterDamage() : float { return CowRageConfig().counterDamage; }
function CowRageCounterTurn() : float { return CowRageConfig().counterTurn; }
function CowRageCounterAnim() : name { return CowRageConfig().counterAnim; }
function CowRageCounterSphereRadius() : float { return CowRageConfig().counterSphereRadius; }
function CowRageCounterSphereOffset() : float { return CowRageConfig().counterSphereOffset; }
function CowRageCounterZoneAngle() : float { return CowRageConfig().counterZoneAngle; }
function CowRageSword() : name { return CowRageConfig().sword; }
function CowRageRaiseAnim() : name { return CowRageConfig().raiseAnim; }
function CowRageRaiseTime() : float { return CowRageConfig().raiseTime; }
function CowRageIdleAnim() : name { return CowRageConfig().idleAnim; }
function CowRageParryAnim() : name { return CowRageConfig().parryAnim; }
function CowRageHitLeftAnim() : name { return CowRageConfig().hitLeftAnim; }
function CowRageHitRightAnim() : name { return CowRageConfig().hitRightAnim; }
function CowRageHitTime() : float { return CowRageConfig().hitTime; }
function CowRageAttackAnim() : name { return CowRageConfig().attackAnim; }
function CowRageWalkAnim() : name { return CowRageConfig().walkAnim; }
function CowRageWalkBackAnim() : name { return CowRageConfig().walkBackAnim; }
function CowRageWalkRightAnim() : name { return CowRageConfig().walkRightAnim; }
function CowRageWalkLeftAnim() : name { return CowRageConfig().walkLeftAnim; }
function CowRageWalkAnimSpeed() : float { return CowRageConfig().walkAnimSpeed; }
function CowRageWalkBackAnimSpeed() : float { return CowRageConfig().walkBackAnimSpeed; }
function CowRageWalkRightAnimSpeed() : float { return CowRageConfig().walkRightAnimSpeed; }
function CowRageWalkLeftAnimSpeed() : float { return CowRageConfig().walkLeftAnimSpeed; }
function CowRageOnlyWalk() : bool { return CowRageConfig().onlyWalk; }
function CowRageWalkMode() : int { return CowRageConfig().walkMode; }
function CowRageWalkStop() : float { return CowRageConfig().walkStop; }
function CowRageWalkStart() : float { return CowRageConfig().walkStart; }
function CowRageWalkTestTime() : float { return CowRageConfig().walkTestTime; }
function CowRageRunDistance() : float { return CowRageConfig().runDistance; }
function CowRageWalkDistance() : float { return CowRageConfig().walkDistance; }
function CowRageTurnAngle() : float { return CowRageConfig().turnAngle; }
function CowRageSpeed() : float { return CowRageConfig().speed; }
function CowRageBrakeDistance() : float { return CowRageConfig().brakeDistance; }
function CowRageSeriesPause() : float { return CowRageConfig().seriesPause; }
function CowRageSeriesDelay() : float { return CowRageConfig().seriesDelay; }
function CowRageSpinTime() : float { return CowRageConfig().spinTime; }
function CowRageSpinTurns() : float { return CowRageConfig().spinTurns; }
function CowRageFlyTime() : float { return CowRageConfig().flyTime; }
function CowRageFlyHeight() : float { return CowRageConfig().flyHeight; }
function CowRageRestTime() : float { return CowRageConfig().restTime; }
function CowRageDamage() : float { return CowRageConfig().damage; }
function CowRageColliderDamage() : float { return CowRageConfig().colliderDamage; }
function CowRageColliderAttack() : name { return CowRageConfig().colliderAttack; }
function CowRageMegaCooldown() : float { return CowRageConfig().megaCooldown; }
function CowRageMegaGatherDistance() : float { return CowRageConfig().megaGatherDistance; }
function CowRageMegaAttackCount() : int { return CowRageConfig().megaAttackCount; }
function CowRageMegaAttackPause() : float { return CowRageConfig().megaAttackPause; }
function CowRageMegaSecondChance() : float { return CowRageConfig().megaSecondChance; }
function CowRageMegaFallDamage() : float { return CowRageConfig().megaFallDamage; }
function CowRageMegaApproachSpeed( attack : int ) : float
{
	if ( attack == 1 )
		return CowRageConfig().mega2ApproachSpeed;
	return CowRageConfig().megaApproachSpeed;
}
function CowRageMegaAttackDistance( attack : int ) : float
{
	if ( attack == 1 )
		return CowRageConfig().mega2AttackDistance;
	return CowRageConfig().megaAttackDistance;
}
function CowRageMegaAttackSpeed( attack : int ) : float
{
	if ( attack == 1 )
		return CowRageConfig().mega2AttackSpeed;
	return CowRageConfig().megaAttackSpeed;
}
function CowRageMegaAttackTurn( attack : int ) : float
{
	if ( attack == 1 )
		return CowRageConfig().mega2AttackTurn;
	return CowRageConfig().megaAttackTurn;
}
function CowRageMegaBlend( attack : int ) : float
{
	if ( attack == 1 )
		return CowRageConfig().mega2Blend;
	return CowRageConfig().megaBlend;
}
function CowRageMegaPathScale( attack : int ) : float
{
	if ( attack == 1 )
		return CowRageConfig().mega2PathScale;
	return CowRageConfig().megaPathScale;
}
function CowRageMegaPathStop( attack : int ) : float
{
	if ( attack == 1 )
		return CowRageConfig().mega2PathStop;
	return CowRageConfig().megaPathStop;
}
function CowRageMega2Damage() : float { return CowRageConfig().mega2Damage; }
function CowRageMega2Shake() : float { return CowRageConfig().mega2Shake; }
function CowRageMega2ShakeAnim() : int { return CowRageConfig().mega2ShakeAnim; }
function CowRageMega2Dust() : int { return CowRageConfig().mega2Dust; }
function CowRageShowColliders() : bool { return CowRageConfig().showColliders; }
function CowRageColliderPause() : float { return CowRageConfig().colliderPause; }
function CowRageHitRadius() : float { return CowRageConfig().hitRadius; }
