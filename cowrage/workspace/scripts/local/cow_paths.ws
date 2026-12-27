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
		path.PushBack( Vector( -0.0000f, -4.2099f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2098f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2096f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2092f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2085f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2074f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2059f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2039f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.2014f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1982f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1943f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1896f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1841f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.1552f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0951f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -4.0254f, 0.00f ) );
		path.PushBack( Vector( -0.0000f, -3.9676f, 0.00f ) );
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
		scales.PushBack( Vector( 2.9513f, 1.0000f, 1.1201f ) );
		scales.PushBack( Vector( 7.6042f, 1.0001f, 1.4065f ) );
		scales.PushBack( Vector( 13.1578f, 1.0003f, 1.7483f ) );
		scales.PushBack( Vector( 17.8108f, 1.0004f, 2.0346f ) );
		scales.PushBack( Vector( 19.7620f, 1.0004f, 2.1547f ) );
		scales.PushBack( Vector( 19.7620f, 1.0004f, 2.1547f ) );
		scales.PushBack( Vector( 19.7620f, 1.0004f, 2.1547f ) );
		scales.PushBack( Vector( 19.7620f, 1.0004f, 2.1547f ) );
		scales.PushBack( Vector( 19.6596f, 1.0018f, 2.1472f ) );
		scales.PushBack( Vector( 19.3646f, 1.0058f, 2.1255f ) );
		scales.PushBack( Vector( 18.8958f, 1.0122f, 2.0912f ) );
		scales.PushBack( Vector( 18.2717f, 1.0206f, 2.0457f ) );
		scales.PushBack( Vector( 17.5111f, 1.0309f, 1.9905f ) );
		scales.PushBack( Vector( 16.6325f, 1.0426f, 1.9272f ) );
		scales.PushBack( Vector( 15.6545f, 1.0556f, 1.8571f ) );
		scales.PushBack( Vector( 14.5960f, 1.0695f, 1.7818f ) );
		scales.PushBack( Vector( 13.4753f, 1.0842f, 1.7028f ) );
		scales.PushBack( Vector( 12.3113f, 1.0992f, 1.6215f ) );
		scales.PushBack( Vector( 11.1225f, 1.1144f, 1.5394f ) );
		scales.PushBack( Vector( 9.9276f, 1.1295f, 1.4581f ) );
		scales.PushBack( Vector( 8.7452f, 1.1441f, 1.3789f ) );
		scales.PushBack( Vector( 7.5939f, 1.1580f, 1.3034f ) );
		scales.PushBack( Vector( 6.4925f, 1.1710f, 1.2330f ) );
		scales.PushBack( Vector( 5.4594f, 1.1828f, 1.1693f ) );
		scales.PushBack( Vector( 4.5135f, 1.1930f, 1.1137f ) );
		scales.PushBack( Vector( 3.6732f, 1.2014f, 1.0678f ) );
		scales.PushBack( Vector( 2.9573f, 1.2078f, 1.0329f ) );
		scales.PushBack( Vector( 2.3843f, 1.2118f, 1.0105f ) );
		scales.PushBack( Vector( 1.9730f, 1.2132f, 1.0023f ) );
		scales.PushBack( Vector( 1.6833f, 1.2059f, 1.0016f ) );
		scales.PushBack( Vector( 1.4578f, 1.1863f, 1.0011f ) );
		scales.PushBack( Vector( 1.2883f, 1.1579f, 1.0007f ) );
		scales.PushBack( Vector( 1.1668f, 1.1243f, 1.0004f ) );
		scales.PushBack( Vector( 1.0854f, 1.0889f, 1.0002f ) );
		scales.PushBack( Vector( 1.0360f, 1.0553f, 1.0001f ) );
		scales.PushBack( Vector( 1.0107f, 1.0269f, 1.0000f ) );
		scales.PushBack( Vector( 1.0013f, 1.0073f, 1.0000f ) );
		scales.PushBack( Vector( 1.0000f, 1.0000f, 1.0000f ) );
	}
}
