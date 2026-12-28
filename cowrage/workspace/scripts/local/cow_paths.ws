// Made by Animations/export_path.py, do not edit: the next export replaces this file.
// One element is one frame: X = meters to the right, Y = meters forward, Z = turn to the left in degrees,
// all counted from the place and direction of the cow in the first frame.

// Returns the number of frames per second, 0 = there is no path for this animation
function CowRagePath( animation : name, out path : array< Vector > ) : float
{
	path.Clear();

	if ( animation == 'cow_attack_sword_simple' )
	{
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.1828f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.4134f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.4911f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5382f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5624f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5713f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, 0.5726f, 0.00f ) );
		return 30.000f;
	}

	if ( animation == 'cow_counter' )
	{
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, -0.1132f, 0.00f ) );
		path.PushBack( Vector( 0.0000f, -0.3631f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.7053f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0958f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.4962f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.8933f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -2.2795f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -2.6475f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -2.9900f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.2994f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.5685f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.7898f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9583f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0781f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1557f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1974f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2099f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2095f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2083f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2064f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2041f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2014f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1985f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1955f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1926f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1899f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1876f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1857f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1845f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1841f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1841f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1841f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1841f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1841f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1841f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1591f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0994f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0282f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9686f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9436f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9436f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9436f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9436f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9438f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9443f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9451f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9463f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9476f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9492f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9509f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9528f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9549f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9570f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9591f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9613f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9634f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9655f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9675f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9694f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9712f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9728f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9741f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9753f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9761f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9768f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9780f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9804f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9849f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9923f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0034f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0190f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0398f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0667f, 0.00f ) );
		return 30.000f;
	}

	if ( animation == 'cow_parryreaction' )
	{
		path.PushBack( Vector( 0.0000f, 0.0000f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.0003f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.0026f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.0087f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.0205f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.0401f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.0693f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.1100f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.1642f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.2338f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.3208f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.4269f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.7859f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.8102f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.8349f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.8808f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.9055f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -0.9586f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0851f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.2356f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3605f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.4106f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.4059f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3997f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3920f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3830f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3728f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3616f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3494f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3363f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3224f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.3080f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.2930f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.2777f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.2621f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.2463f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.2304f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.2146f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1990f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1837f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1689f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1545f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1408f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1278f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1158f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.1047f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0947f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0859f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0785f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0725f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0681f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0654f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -1.0644f, 0.00f ) );
		return 30.000f;
	}

	return 0.0f;
}

// Scale of the bone 'udders' in every frame, along the axes of the bone in the game. Empty = it does not change
function CowRageUdderScale( animation : name, out scales : array< Vector > )
{
	scales.Clear();

	if ( animation == 'cow_counter' )
	{
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
		scales.PushBack( Vector( 1.4003f, 1.3697f, 1.3695f ) );
		scales.PushBack( Vector( 2.3550f, 2.2512f, 2.2507f ) );
		scales.PushBack( Vector( 3.4945f, 3.3033f, 3.3024f ) );
		scales.PushBack( Vector( 4.4492f, 4.1848f, 4.1835f ) );
		scales.PushBack( Vector( 4.8495f, 4.5545f, 4.5531f ) );
		scales.PushBack( Vector( 4.8495f, 4.5545f, 4.5531f ) );
		scales.PushBack( Vector( 4.8495f, 4.5545f, 4.5531f ) );
		scales.PushBack( Vector( 4.8495f, 4.5545f, 4.5531f ) );
		scales.PushBack( Vector( 4.8385f, 4.5357f, 4.5297f ) );
		scales.PushBack( Vector( 4.8064f, 4.4816f, 4.4627f ) );
		scales.PushBack( Vector( 4.7545f, 4.3955f, 4.3567f ) );
		scales.PushBack( Vector( 4.6842f, 4.2808f, 4.2161f ) );
		scales.PushBack( Vector( 4.5968f, 4.1409f, 4.0457f ) );
		scales.PushBack( Vector( 4.4937f, 3.9791f, 3.8500f ) );
		scales.PushBack( Vector( 4.3762f, 3.7988f, 3.6337f ) );
		scales.PushBack( Vector( 4.2457f, 3.6033f, 3.4012f ) );
		scales.PushBack( Vector( 4.1034f, 3.3961f, 3.1572f ) );
		scales.PushBack( Vector( 3.9508f, 3.1804f, 2.9063f ) );
		scales.PushBack( Vector( 3.7892f, 2.9596f, 2.6530f ) );
		scales.PushBack( Vector( 3.6199f, 2.7372f, 2.4020f ) );
		scales.PushBack( Vector( 3.4442f, 2.5164f, 2.1579f ) );
		scales.PushBack( Vector( 3.2636f, 2.3006f, 1.9252f ) );
		scales.PushBack( Vector( 3.0794f, 2.0932f, 1.7085f ) );
		scales.PushBack( Vector( 2.8929f, 1.8976f, 1.5125f ) );
		scales.PushBack( Vector( 2.7054f, 1.7170f, 1.3416f ) );
		scales.PushBack( Vector( 2.5183f, 1.5550f, 1.2006f ) );
		scales.PushBack( Vector( 2.3330f, 1.4147f, 1.0940f ) );
		scales.PushBack( Vector( 2.1508f, 1.2997f, 1.0263f ) );
		scales.PushBack( Vector( 1.9730f, 1.2132f, 1.0023f ) );
		scales.PushBack( Vector( 1.8012f, 1.1498f, 1.0016f ) );
		scales.PushBack( Vector( 1.6383f, 1.1003f, 1.0011f ) );
		scales.PushBack( Vector( 1.4872f, 1.0632f, 1.0007f ) );
		scales.PushBack( Vector( 1.3510f, 1.0366f, 1.0004f ) );
		scales.PushBack( Vector( 1.2327f, 1.0187f, 1.0002f ) );
		scales.PushBack( Vector( 1.1355f, 1.0079f, 1.0001f ) );
		scales.PushBack( Vector( 1.0622f, 1.0023f, 1.0000f ) );
		scales.PushBack( Vector( 1.0161f, 1.0003f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
	}
}

// How far the bone 'udders' is moved along itself in every frame, m. Empty = it does not move
function CowRageUdderMove( animation : name, out moves : array< float > )
{
	moves.Clear();

	if ( animation == 'cow_counter' )
	{
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.0000f );
		moves.PushBack( 0.4028f );
		moves.PushBack( 1.3632f );
		moves.PushBack( 2.5088f );
		moves.PushBack( 3.4678f );
		moves.PushBack( 3.8696f );
		moves.PushBack( 3.8696f );
		moves.PushBack( 3.8696f );
		moves.PushBack( 3.8696f );
		moves.PushBack( 3.8464f );
		moves.PushBack( 3.7796f );
		moves.PushBack( 3.6737f );
		moves.PushBack( 3.5331f );
		moves.PushBack( 3.3620f );
		moves.PushBack( 3.1650f );
		moves.PushBack( 2.9463f );
		moves.PushBack( 2.7104f );
		moves.PushBack( 2.4617f );
		moves.PushBack( 2.2045f );
		moves.PushBack( 1.9432f );
		moves.PushBack( 1.6822f );
		moves.PushBack( 1.4260f );
		moves.PushBack( 1.1789f );
		moves.PushBack( 0.9453f );
		moves.PushBack( 0.7297f );
		moves.PushBack( 0.5366f );
		moves.PushBack( 0.3702f );
		moves.PushBack( 0.2352f );
		moves.PushBack( 0.1360f );
		moves.PushBack( 0.0769f );
		moves.PushBack( 0.0412f );
		moves.PushBack( 0.0112f );
		moves.PushBack( -0.0099f );
		moves.PushBack( -0.0205f );
		moves.PushBack( -0.0214f );
		moves.PushBack( -0.0160f );
		moves.PushBack( -0.0084f );
		moves.PushBack( -0.0023f );
		moves.PushBack( 0.0000f );
	}
}
