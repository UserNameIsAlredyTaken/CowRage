// Boss health bars of the squad: one for every living cow, one under another. They appear when the fight begins.
// The first bar is the usual boss bar of the game. The other two are the clips mcBossRow2 and mcBossRow3 added to
// gameplay\gui_new\swf\hud\hud_bossfocus.redswf; without that file only the first bar is shown.
// The bar of a dead cow stays empty on its place. All bars disappear together: when all cows are dead or far from Geralt.

@addField(CR4HudModuleBossFocus)
var cowRageSquad : CCowRageSquad;				// whose bars are on the screen, NULL = none

@addField(CR4HudModuleBossFocus)
var cowRageFirst : CNewNPC;						// the cow in the first bar

@addField(CR4HudModuleBossFocus)
var cowRageRows : array< CScriptedFlashSprite >;

@addField(CR4HudModuleBossFocus)
var cowRageRowCows : array< CNewNPC >;			// the cows in the added bars, NULL = nobody

@addField(CR4HudModuleBossFocus)
var cowRageRowHealth : array< int >;

// The added bars are visible in the file, so they are hidden as soon as the module is loaded: real bosses have one bar
@wrapMethod(CR4HudModuleBossFocus)
function OnConfigUI()
{
	wrappedMethod();
	CowRageFindRow( "mcBossRow2" );
	CowRageFindRow( "mcBossRow3" );
}

@addMethod(CR4HudModuleBossFocus)
function CowRageFindRow( rowName : string )
{
	var bar : CScriptedFlashSprite;
	var row : CScriptedFlashSprite;
	var nobody : CNewNPC;		// stays NULL

	bar = GetModuleFlash().GetChildFlashSprite( "mcBossFocus" );
	if ( bar )
		row = bar.GetChildFlashSprite( rowName );
	if ( !row )
	{
		LogChannel( 'CowRage', "boss bar: " + rowName + " is not found" );
		return;
	}

	// in the first bar the scale from 0 to 100 is set by the file itself
	bar = row.GetChildFlashSprite( "mcBossHealth" );
	bar.SetMemberFlashNumber( "maximum", 100.0f );
	bar.GetChildFlashSprite( "mcHealthBar" ).GotoAndStopFrameLabel( "health" );
	row.SetVisible( false );

	cowRageRows.PushBack( row );
	cowRageRowCows.PushBack( nobody );
	cowRageRowHealth.PushBack( -1 );
	LogChannel( 'CowRage', "boss bar: " + rowName + " is ready" );
}

@addMethod(CR4HudModuleBossFocus)
function CowRageSetRow( index : int, cow : CNewNPC )
{
	var row    : CScriptedFlashSprite;
	var health : int;

	// the body has been removed: the bar stays as it was, empty
	if ( !cow )
		return;

	row = cowRageRows[index];
	if ( cowRageRowCows[index] != cow )
	{
		cowRageRowCows[index] = cow;
		cowRageRowHealth[index] = -1;
		row.GetChildFlashTextField( "tfBossName" ).SetText( cow.GetDisplayName() );
		row.SetVisible( true );
	}

	health = cow.CowRageBarHealth();
	if ( cowRageRowHealth[index] != health )
	{
		cowRageRowHealth[index] = health;
		row.GetChildFlashSprite( "mcBossHealth" ).SetMemberFlashNumber( "value", health );
	}
}

@addMethod(CR4HudModuleBossFocus)
function CowRageHideRows()
{
	var nobody : CNewNPC;		// stays NULL
	var i      : int;

	for ( i = 0; i < cowRageRows.Size(); i += 1 )
	{
		cowRageRows[i].SetVisible( false );
		cowRageRowCows[i] = nobody;
	}
}

// Called every second by the cows of the squad. A real boss and another squad keep the bar.
@addMethod(CR4HudModuleBossFocus)
function CowRageShowSquad( squad : CCowRageSquad )
{
	var cows : array< CNewNPC >;
	var i    : int;

	if ( cowRageSquad || m_bossEntity || thePlayer.GetBossTag() != '' )
		return;

	cowRageSquad = squad;
	CowRageUpdateBars();
	if ( !cowRageSquad )
		return;

	// Geralt has come back and some bodies have been removed: their bars are shown as they were, empty
	squad.GetBarCows( cows );
	if ( !cows[0] )
		ShowElement( true );
	for ( i = 0; i < cowRageRows.Size() && i + 1 < cows.Size(); i += 1 )
		cowRageRows[i].SetVisible( true );
}

@addMethod(CR4HudModuleBossFocus)
function CowRageUpdateBars()
{
	var cows  : array< CNewNPC >;
	var i     : int;
	var taken : bool;

	if ( !cowRageSquad )
		return;

	// the game has given the first bar to somebody else or has hidden it
	taken = thePlayer.GetBossTag() != '' || ( cowRageFirst && m_bossEntity != cowRageFirst );
	if ( !taken )
		cowRageSquad.GetBarCows( cows );

	if ( cows.Size() == 0 )
	{
		cowRageSquad = NULL;
		CowRageHideRows();

		if ( !taken )
			ShowBossIndicator( false, '' );
		else if ( m_bossEntity == cowRageFirst )
			m_bossEntity = NULL;			// the module finds the boss by its tag
		cowRageFirst = NULL;
		return;
	}

	if ( cows[0] && cowRageFirst != cows[0] )
	{
		cowRageFirst = cows[0];
		ShowBossIndicator( true, '', cowRageFirst );
		cowRageFirst.RemoveTag( 'HideHealthBarModule' );		// the game hides the small bar of a boss, the cow keeps it
	}

	for ( i = 0; i < cowRageRows.Size() && i + 1 < cows.Size(); i += 1 )
		CowRageSetRow( i, cows[ i + 1 ] );
}

@wrapMethod(CR4HudModuleBossFocus)
function OnTick( timeDelta : float )
{
	CowRageUpdateBars();
	wrappedMethod( timeDelta );
}

// Health for the bars, from 0 to 100
@addMethod(CNewNPC)
function CowRageBarHealth() : int
{
	return CeilF( 100 * MaxF( 0.0f, GetHealthPercents() ) );
}

@addMethod(CNewNPC)
function CowRageShowBossBars()
{
	var hud    : CR4ScriptedHud;
	var module : CR4HudModuleBossFocus;

	hud = (CR4ScriptedHud)theGame.GetHud();
	if ( hud )
		module = (CR4HudModuleBossFocus)hud.GetHudModule( "BossFocusModule" );
	if ( module )
		module.CowRageShowSquad( cowRageSquad );
}
