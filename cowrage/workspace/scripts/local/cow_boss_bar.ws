// Boss health bar for cows (NPCs tagged 'cow')

// Which actor the boss bar is currently showing
@addMethod(CR4HudModuleBossFocus)
function CowRageGetBoss() : CActor
{
	return m_bossEntity;
}

@addMethod(CNewNPC)
function CowRageShowBossBar( enable : bool )
{
	var hud    : CR4ScriptedHud;
	var module : CR4HudModuleBossFocus;

	hud = (CR4ScriptedHud)theGame.GetHud();
	if ( !hud )
		return;

	module = (CR4HudModuleBossFocus)hud.GetHudModule( "BossFocusModule" );
	if ( !module )
		return;

	if ( enable )
	{
		// do not steal the bar from a real boss or another cow
		if ( !module.CowRageGetBoss() && thePlayer.GetBossTag() == '' )
			module.ShowBossIndicator( true, '', this );
	}
	else if ( module.CowRageGetBoss() == this )
	{
		module.ShowBossIndicator( false, '' );
	}
}

@addMethod(CNewNPC)
timer function CowRageBossBarTimer( delta : float, id : int )
{
	if ( !IsAlive() || VecDistance( GetWorldPosition(), thePlayer.GetWorldPosition() ) >= 45.0f )
		CowRageShowBossBar( false );
	else if ( thePlayer.GetDisplayTarget() == this )
		CowRageShowBossBar( true );
}

@wrapMethod(CNewNPC)
function OnSpawned( spawnData : SEntitySpawnData )
{
	wrappedMethod( spawnData );

	if ( HasTag( 'cow' ) )
		AddTimer( 'CowRageBossBarTimer', 0.5f, true );
}

@wrapMethod(CNewNPC)
function OnDeath( damageAction : W3DamageAction )
{
	wrappedMethod( damageAction );

	if ( HasTag( 'cow' ) )
	{
		RemoveTimer( 'CowRageBossBarTimer' );
		CowRageShowBossBar( false );
	}
}
