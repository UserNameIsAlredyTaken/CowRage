// The bandit with a bow instead of the third cow, Archer=true in the config.
// He is an usual bandit of the game with the usual combat of an archer, but its tactic is the one of the game that holds a place:
// npc_tactic_holdground_ranged goes, with the face to the enemy, to the node with the given tag and shoots from there.
// The node is an empty entity that stays at the point of the cow he has replaced.
// This tactic does not shoot until he has come, so when it is time to shoot the node is moved to him, and while he aims
// and shoots he slides to the real point: the game has no animation of a bowman that walks and aims.

@addField(CNewNPC)
var cowRageArcherSquad : CCowRageSquad;		// only the archer has it

@addField(CNewNPC)
var cowRageArcherSlot : int;

@addField(CNewNPC)
var cowRageArcherNode : CEntity;			// the tree goes to it

@addField(CNewNPC)
var cowRageArcherPoint : CEntity;			// the point in the squad

@addField(CNewNPC)
var cowRageArcherShot : float;				// time of the last arrow, 0 = none yet

@addField(CNewNPC)
var cowRageArcherWait : float;				// since when he is ready to shoot but does not aim, 0 = he is not waiting

@addField(CNewNPC)
var cowRageArcherRetry : float;				// the shot is impossible now, until this time he goes to the point

@addField(CNewNPC)
var cowRageArcherSlides : bool;

@addField(CNewNPC)
var cowRageArcherSent : bool;				// the style is sent once, when his combat has begun

@addField(CNewNPC)
var cowRageArcherFast : bool;				// he is late and walks faster

@addField(CNewNPC)
var cowRageArcherSpeedId : int;

@addField(CNewNPC)
var cowRageArcherLog : float;				// time of the next line in the log

@addField(CNewNPC)
var cowRageArcherLast : Vector;				// where he was at the previous line

function CowRageArcherTag() : name { return 'cow_rage_archer_point'; }

// False = he was not created
function CowRageCreateArcher( squad : CCowRageSquad, slot : int ) : bool
{
	var template : CEntityTemplate;
	var bandit   : CNewNPC;
	var pos      : Vector;
	var safePos  : Vector;
	var rot      : EulerAngles;

	template = (CEntityTemplate)LoadResource( "living_world\enemy_templates\novigrad_bandit_ranged.w2ent", true );
	if ( !template )
	{
		LogChannel( 'CowRage', "archer template not found, a cow comes instead" );
		return false;
	}

	pos = thePlayer.GetWorldPosition() + VecFromHeading( squad.GetSlotAngle( slot ) ) * CowRageRadiusNow();
	if ( theGame.GetWorld().NavigationFindSafeSpot( pos, 0.5f, 5.0f, safePos ) )
		pos = safePos;
	rot.Yaw = VecHeading( thePlayer.GetWorldPosition() - pos );

	bandit = (CNewNPC)theGame.CreateEntity( template, pos, rot );
	if ( !bandit )
	{
		LogChannel( 'CowRage', "archer was not created, a cow comes instead" );
		return false;
	}

	bandit.SetTemporaryAttitudeGroup( 'hostile_to_player', AGP_Default );
	bandit.SetAttitude( thePlayer, AIA_Hostile );
	squad.SetArcher( bandit );
	bandit.NoticeActor( thePlayer );
	LogChannel( 'CowRage', "archer instead of cow " + slot + ", to Geralt " + VecDistance2D( pos, thePlayer.GetWorldPosition() ) + " m, level " + bandit.GetLevel() );
	bandit.CowRageHoldPlace( squad, slot );
	return true;
}

// The usual combat of his template goes on, only the style of it is given from outside: a bow with the tactic of the place.
// The quest block "CombatManager: Human" of the game does the same with the same event. If the style is not taken,
// he fights as he did before.
@addMethod(CNewNPC)
function CowRageHoldPlace( squad : CCowRageSquad, slot : int )
{
	var template : CEntityTemplate;
	var old      : array< CEntity >;
	var tags     : array< name >;
	var i        : int;

	cowRageArcherSquad = squad;
	cowRageArcherSlot = slot;
	AddTag( 'cow_rage_archer' );

	// the tree takes the nearest node with the tag, so there must be only one
	theGame.GetEntitiesByTag( CowRageArcherTag(), old );
	for ( i = 0; i < old.Size(); i += 1 )
	{
		old[i].RemoveTag( CowRageArcherTag() );
		old[i].Destroy();
	}

	template = (CEntityTemplate)LoadResource( "gameplay\abilities\sorceresses\fx_dummy_entity.w2ent", true );
	if ( template )
	{
		cowRageArcherNode = theGame.CreateEntity( template, GetWorldPosition(), GetWorldRotation() );
		cowRageArcherPoint = theGame.CreateEntity( template, GetWorldPosition(), GetWorldRotation() );
	}
	if ( !cowRageArcherNode || !cowRageArcherPoint )
	{
		LogChannel( 'CowRage', "archer: the entity of the point was not created, he does not hold the place" );
		return;
	}
	tags.PushBack( CowRageArcherTag() );
	cowRageArcherNode.SetTags( tags );

	cowRageArcherLast = GetWorldPosition();
	AddTimer( 'CowRageArcherTimer', 0.1f, true );
}

@addMethod(CNewNPC)
function CowRageArcherStyle()
{
	var style  : CAINpcBowCombatStyle;
	var tactic : CAINpcHoldGroundRangedTacticTree;
	var hold   : CAINpcHoldGroundRangedTacticTreeParams;
	var res    : int;

	style = new CAINpcBowCombatStyle in this;
	style.OnCreated();
	style.params.minCombatStyleDistance = 0.0f;

	tactic = new CAINpcHoldGroundRangedTacticTree in style.params;
	tactic.OnCreated();
	hold = (CAINpcHoldGroundRangedTacticTreeParams)tactic.params;
	hold.holdPositionTag = CowRageArcherTag();
	hold.maxDistanceToHoldGroundPosition = CowRageStartDistance();
	style.params.combatTacticTree = tactic;

	res = ForceAIBehavior( style, BTAP_AboveCombat, 'AI_DynamicCombatStyle' );
	LogChannel( 'CowRage', "archer: the style with the place is sent, result " + res );
}

// Sends the style once more, if he has not taken it
exec function cowarcher()
{
	var bandits : array< CNewNPC >;
	var i       : int;

	theGame.GetNPCsByTag( 'cow_rage_archer', bandits );
	for ( i = 0; i < bandits.Size(); i += 1 )
	{
		if ( bandits[i].cowRageArcherSquad && bandits[i].IsAlive() )
			bandits[i].CowRageArcherStyle();
	}
	theGame.GetGuiManager().ShowNotification( "archers: " + bandits.Size() );
}

// With a bow he does not take a knife when Geralt is near, otherwise he would leave the place
@wrapMethod(CBehTreeCombatStyleManager)
function CheckIfShouldSwitchToMelee( sqrDist : float )
{
	var bandit : CNewNPC;

	bandit = GetNPC();
	if ( bandit && bandit.cowRageArcherSquad )
		return;

	wrappedMethod( sqrDist );
}

// The point goes with Geralt as the points of the cows
@addMethod(CNewNPC)
timer function CowRageArcherTimer( delta : float, id : int )
{
	var now   : float;
	var dist  : float;
	var hero  : float;
	var point : Vector;
	var aims  : bool;
	var stays : bool;

	if ( !IsAlive() || !cowRageArcherPoint || !cowRageArcherNode )
	{
		if ( cowRageArcherPoint )
			cowRageArcherPoint.Destroy();
		if ( cowRageArcherNode )
			cowRageArcherNode.Destroy();
		CowRageArcherSlide( false );
		CowRageArcherSpeed( false );
		RemoveTimer( 'CowRageArcherTimer' );
		return;
	}

	now = theGame.GetEngineTimeAsSeconds();
	cowRageArcherSquad.UpdateSide( this, now );		// nobody else does it when the cows are dead
	if ( cowRageArcherSquad.GetPoint( cowRageArcherSlot, point ) )
		cowRageArcherPoint.Teleport( point );

	dist = VecDistance2D( cowRageArcherPoint.GetWorldPosition(), GetWorldPosition() );
	hero = VecDistance2D( thePlayer.GetWorldPosition(), GetWorldPosition() );
	aims = CowRageArcherAims();

	if ( !cowRageArcherSent && IsInCombat() )
	{
		cowRageArcherSent = true;
		CowRageArcherStyle();
	}

	// the tree begins to aim only from 6 m
	stays = aims;
	if ( aims )
		cowRageArcherWait = 0.0f;
	else if ( hero > 6.0f && now >= cowRageArcherRetry && CowRageArcherReady() )
	{
		if ( cowRageArcherWait <= 0.0f )
			cowRageArcherWait = now;
		stays = now - cowRageArcherWait < 1.0f;
		if ( !stays )
		{
			// somebody is on the way of the arrow
			cowRageArcherWait = 0.0f;
			cowRageArcherRetry = now + 1.0f;
		}
	}
	else
		cowRageArcherWait = 0.0f;

	if ( stays )
		cowRageArcherNode.Teleport( GetWorldPosition() );
	else
		cowRageArcherNode.Teleport( cowRageArcherPoint.GetWorldPosition() );

	if ( !aims || dist <= CowRageStopDistance() )
		CowRageArcherSlide( false );
	else if ( dist > CowRageStartDistance() )
		CowRageArcherSlide( true );

	// the animations of the shot keep their speed
	if ( !stays && dist > 2.5f )
		CowRageArcherSpeed( true );
	else if ( stays || dist <= CowRageStartDistance() )
		CowRageArcherSpeed( false );

	if ( now >= cowRageArcherLog )
	{
		LogChannel( 'CowRage', "archer: moved " + VecDistance2D( cowRageArcherLast, GetWorldPosition() ) + " m, to the point " + dist
			+ " m, to Geralt " + hero + " m, aims " + aims + ", slides " + cowRageArcherSlides
			+ ", in combat " + IsInCombat() + ", style " + CowRageArcherStyleNow() );
		cowRageArcherLast = GetWorldPosition();
		cowRageArcherLog = now + 2.0f;
	}
}

// The tree only walks. When the point is far, the walk is faster together with the legs.
@addMethod(CNewNPC)
function CowRageArcherSpeed( fast : bool )
{
	if ( fast == cowRageArcherFast )
		return;
	cowRageArcherFast = fast;
	if ( fast )
		cowRageArcherSpeedId = SetAnimationSpeedMultiplier( 1.6f, -1 );
	else
		ResetAnimationSpeedMultiplier( cowRageArcherSpeedId );
}

// ---------------------------------------------------------------- shots

// True from the beginning of aiming to the end of the animation of the shot
@addMethod(CNewNPC)
function CowRageArcherAims() : bool
{
	var storage : CBaseAICombatStorage;

	storage = (CBaseAICombatStorage)GetScriptStorageObject( 'CombatData' );
	return storage && storage.GetIsAiming();
}

@addMethod(CNewNPC)
function CowRageArcherStyleNow() : string
{
	var storage : CHumanAICombatStorage;

	storage = (CHumanAICombatStorage)GetScriptStorageObject( 'CombatData' );
	if ( !storage )
		return "none";
	return "" + storage.GetActiveCombatStyle();
}

// He begins to aim 2 s before the time of the shot
@addMethod(CNewNPC)
function CowRageArcherReady() : bool
{
	return cowRageArcherShot <= 0.0f || theGame.GetEngineTimeAsSeconds() >= cowRageArcherShot + CowRageArcherCooldown() - 2.0f;
}

// The legs do not walk here, the body is moved over its animation as fast as Geralt walks
@addMethod(CNewNPC)
function CowRageArcherSlide( enable : bool )
{
	var mover  : CMovementAdjustor;
	var ticket : SMovementAdjustmentRequestTicket;

	if ( enable == cowRageArcherSlides )
		return;
	cowRageArcherSlides = enable;

	mover = GetMovingAgentComponent().GetMovementAdjustor();
	mover.CancelByName( 'CowRageArcherSlide' );
	if ( !enable )
		return;
	ticket = mover.CreateNewRequest( 'CowRageArcherSlide' );
	mover.Continuous( ticket );
	mover.KeepActiveFor( ticket, 60.0f );
	mover.MaxLocationAdjustmentSpeed( ticket, CowRageGeraltSpeed() );
	mover.SlideTowards( ticket, cowRageArcherPoint, 0.0f, CowRageStopDistance() );
}

// The tree of the archer asks this before it aims and once more before the shot
@wrapMethod(CBTCondCleanShot)
function IsAvailable() : bool
{
	var bandit : CNewNPC;

	bandit = (CNewNPC)GetActor();
	if ( bandit && bandit.cowRageArcherSquad && !bandit.CowRageArcherReady() )
		return false;

	return wrappedMethod();
}

// How long he aims: to the time of the shot. The arrow leaves the bow 0.2 s after the beginning of the animation.
@wrapMethod(CBTTaskXMLBasedDuration)
function OnActivate() : EBTNodeStatus
{
	var bandit : CNewNPC;
	var status : EBTNodeStatus;

	status = wrappedMethod();
	bandit = (CNewNPC)GetActor();
	if ( bandit && bandit.cowRageArcherSquad && xmlStatName == 'aim_duration' )
		duration = MaxF( 0.05f, bandit.cowRageArcherShot + CowRageArcherCooldown() - 0.2f - theGame.GetEngineTimeAsSeconds() );
	return status;
}

@wrapMethod(CBTTaskShoot)
function ShootProjectile()
{
	var bandit : CNewNPC;
	var now    : float;

	wrappedMethod();
	bandit = GetNPC();
	if ( bandit && bandit.cowRageArcherSquad )
	{
		now = theGame.GetEngineTimeAsSeconds();
		LogChannel( 'CowRage', "archer: shot, " + ( now - bandit.cowRageArcherShot ) + " s after the previous one, slides " + bandit.cowRageArcherSlides );
		bandit.cowRageArcherShot = now;
	}
}

// ---------------------------------------------------------------- he does not hurt the cows

function CowRageArcherHitsCow( attacker : CNode, victim : CNode ) : bool
{
	var bandit : CNewNPC;
	var cow    : CNewNPC;

	bandit = (CNewNPC)attacker;
	cow = (CNewNPC)victim;
	return bandit && cow && bandit.cowRageArcherSquad && cow.HasTag( 'cow' );
}

// No damage, no effects and no reaction, whatever he hits the cow with
@wrapMethod(W3DamageManager)
function ProcessAction( act : W3DamageAction )
{
	if ( act && CowRageArcherHitsCow( act.attacker, act.victim ) )
		return;

	wrappedMethod( act );
}

// The arrow flies through the cow
@wrapMethod(W3ArrowProjectile)
function OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
{
	if ( collidingComponent && CowRageArcherHitsCow( caster, collidingComponent.GetEntity() ) )
		return false;

	wrappedMethod( pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex );
}
