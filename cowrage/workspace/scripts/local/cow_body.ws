// The outline of a lying cow, seen from above. Every bone carries a box around its part of the mesh (measured in Blender
// on t_02__cow_lod0), so the outline follows the real pose of the body, whatever animation it lies in.
class CCowRageBodyShape
{
	private var centers : array< Vector >;		// boxes of the bones in the world
	private var halfX   : array< Vector >;
	private var halfY   : array< Vector >;
	private var halfZ   : array< Vector >;

	private var dirs    : array< Vector >;		// 24 directions around
	private var points  : array< Vector >;		// the farthest point of the mesh in each of them
	private var borders : array< float >;		// how far it is along the direction
	private var middle  : Vector;

	private var skin    : array< Vector >;		// 200 vertices of the mesh in the world, not more than 13 cm from each other
	private var bone    : Matrix;				// the bone the next points belong to
	private var hasBone : bool;

	public function Build( body : CNewNPC ) : bool
	{
		var i, j  : int;
		var value : float;
		var dir   : Vector;
		var point : Vector;
		var low   : Vector;
		var high  : Vector;

		skin.Clear();
		TakeSkin( body );
		centers.Clear();
		halfX.Clear();
		halfY.Clear();
		halfZ.Clear();
		dirs.Clear();
		points.Clear();
		borders.Clear();

		AddBone( body, 'head', Vector( -0.371f, -0.251f, -0.202f ), Vector( 0.177f, 0.415f, 0.202f ) );
		AddBone( body, 'jaw', Vector( 0.087f, -0.036f, -0.088f ), Vector( 0.324f, 0.088f, 0.088f ) );
		AddBone( body, 'spine3', Vector( -0.011f, -0.373f, -0.310f ), Vector( 0.522f, 0.445f, 0.310f ) );
		AddBone( body, 'spine1', Vector( -0.260f, -0.343f, -0.328f ), Vector( 0.374f, 0.477f, 0.326f ) );
		AddBone( body, 'pelvis', Vector( -0.007f, -0.298f, -0.171f ), Vector( 0.316f, -0.104f, 0.171f ) );
		AddBone( body, 'tail4', Vector( 0.056f, -0.014f, -0.010f ), Vector( 0.073f, 0.010f, 0.010f ) );
		AddBone( body, 'tail3', Vector( 0.097f, -0.017f, -0.022f ), Vector( 0.245f, 0.019f, 0.022f ) );
		AddBone( body, 'l_toe2', Vector( -0.049f, -0.047f, -0.054f ), Vector( 0.107f, 0.047f, 0.050f ) );
		AddBone( body, 'l_horse', Vector( -0.013f, -0.060f, -0.061f ), Vector( 0.436f, 0.068f, 0.068f ) );
		AddBone( body, 'l_toe1', Vector( 0.055f, -0.047f, -0.031f ), Vector( 0.069f, -0.034f, 0.007f ) );
		AddBone( body, 'l_shin', Vector( 0.081f, -0.065f, -0.076f ), Vector( 0.293f, 0.120f, 0.074f ) );
		AddBone( body, 'l_thigh', Vector( 0.161f, -0.134f, -0.134f ), Vector( 0.396f, 0.182f, -0.024f ) );
		AddBone( body, 'udders', Vector( -0.042f, -0.225f, -0.161f ), Vector( 0.284f, 0.196f, 0.161f ) );
		AddBone( body, 'spine2', Vector( -0.141f, -0.359f, -0.346f ), Vector( 0.516f, 0.504f, 0.347f ) );
		AddBone( body, 'neck1', Vector( 0.003f, -0.171f, -0.146f ), Vector( 0.371f, 0.346f, 0.146f ) );
		AddBone( body, 'r_shoulder', Vector( 0.231f, 0.015f, -0.096f ), Vector( 0.288f, 0.068f, -0.063f ) );
		AddBone( body, 'r_bicep', Vector( 0.057f, -0.115f, -0.143f ), Vector( 0.295f, 0.121f, 0.065f ) );
		AddBone( body, 'r_forearm', Vector( -0.090f, -0.109f, -0.115f ), Vector( 0.348f, 0.099f, 0.064f ) );
		AddBone( body, 'l_bicep', Vector( 0.058f, -0.115f, -0.065f ), Vector( 0.295f, 0.121f, 0.143f ) );
		AddBone( body, 'l_shoulder', Vector( 0.231f, 0.015f, 0.063f ), Vector( 0.288f, 0.068f, 0.096f ) );
		AddBone( body, 'l_forearm', Vector( -0.090f, -0.103f, -0.064f ), Vector( 0.348f, 0.099f, 0.116f ) );
		AddBone( body, 'l_hand', Vector( 0.029f, -0.053f, -0.052f ), Vector( 0.287f, 0.036f, 0.047f ) );
		AddBone( body, 'l_finger1', Vector( 0.024f, 0.011f, -0.026f ), Vector( 0.063f, 0.046f, 0.045f ) );
		AddBone( body, 'l_finger2', Vector( -0.024f, -0.050f, -0.051f ), Vector( 0.101f, 0.042f, 0.054f ) );
		AddBone( body, 'r_finger1', Vector( 0.024f, 0.011f, -0.045f ), Vector( 0.063f, 0.046f, 0.026f ) );
		AddBone( body, 'r_hand', Vector( 0.029f, -0.053f, -0.047f ), Vector( 0.287f, 0.036f, 0.052f ) );
		AddBone( body, 'r_finger2', Vector( -0.024f, -0.050f, -0.054f ), Vector( 0.101f, 0.042f, 0.051f ) );
		AddBone( body, 'r_toe2', Vector( -0.049f, -0.047f, -0.050f ), Vector( 0.107f, 0.047f, 0.054f ) );
		AddBone( body, 'r_horse', Vector( -0.013f, -0.060f, -0.068f ), Vector( 0.436f, 0.068f, 0.061f ) );
		AddBone( body, 'r_toe1', Vector( 0.055f, -0.047f, -0.007f ), Vector( 0.069f, -0.034f, 0.031f ) );
		AddBone( body, 'r_shin', Vector( 0.081f, -0.065f, -0.078f ), Vector( 0.293f, 0.120f, 0.076f ) );
		AddBone( body, 'r_thigh', Vector( 0.161f, -0.134f, 0.024f ), Vector( 0.396f, 0.181f, 0.134f ) );
		AddBone( body, 'tail1', Vector( 0.085f, -0.027f, -0.039f ), Vector( 0.229f, 0.026f, 0.039f ) );
		AddBone( body, 'tail2', Vector( 0.072f, -0.019f, -0.026f ), Vector( 0.216f, 0.026f, 0.026f ) );
		AddBone( body, 'l_ear', Vector( 0.023f, -0.035f, -0.048f ), Vector( 0.154f, 0.028f, 0.052f ) );
		AddBone( body, 'r_ear', Vector( 0.023f, -0.035f, -0.052f ), Vector( 0.154f, 0.028f, 0.048f ) );

		if ( centers.Size() == 0 || skin.Size() == 0 )
			return false;

		for ( i = 0; i < 24; i += 1 )
		{
			dir = VecFromHeading( 15.0f * i );
			point = Vector( 0.0f, 0.0f, 0.0f );
			value = -1000000.0f;
			for ( j = 0; j < centers.Size(); j += 1 )
			{
				low = centers[j] + halfX[j] * Sign2( halfX[j], dir ) + halfY[j] * Sign2( halfY[j], dir ) + halfZ[j] * Sign2( halfZ[j], dir );
				if ( Along( low, dir ) > value )
				{
					value = Along( low, dir );
					point = low;
				}
			}
			point.Z = 0.0f;
			dirs.PushBack( dir );
			points.PushBack( point );
			borders.PushBack( value );
		}

		low = points[0];
		high = points[0];
		for ( i = 1; i < 24; i += 1 )
		{
			low.X = MinF( low.X, points[i].X );
			low.Y = MinF( low.Y, points[i].Y );
			high.X = MaxF( high.X, points[i].X );
			high.Y = MaxF( high.Y, points[i].Y );
		}
		middle = ( low + high ) * 0.5f;
		point = body.GetWorldPosition();
		middle.Z = point.Z;
		LogChannel( 'CowRage', "the body of cow " + body.cowRageSlot + ": " + centers.Size() + " bones, "
			+ ( high.X - low.X ) + " x " + ( high.Y - low.Y ) + " m, the middle is " + VecDistance2D( middle, body.GetWorldPosition() ) + " m from its point" );
		return true;
	}

	private function TakeSkin( body : CNewNPC )
	{
		TakeBone( body, 'head' );
		AddPoint( 0.053f, 0.377f, 0.047f );
		AddPoint( -0.100f, -0.228f, 0.070f );
		AddPoint( -0.232f, 0.123f, -0.019f );
		AddPoint( 0.140f, 0.022f, 0.074f );
		AddPoint( -0.195f, -0.097f, -0.133f );
		AddPoint( 0.064f, -0.141f, -0.067f );
		AddPoint( 0.043f, 0.144f, -0.102f );
		AddPoint( -0.026f, 0.170f, 0.105f );
		AddPoint( -0.180f, -0.034f, 0.122f );
		AddPoint( 0.035f, -0.113f, 0.122f );
		AddPoint( -0.366f, 0.023f, 0.034f );
		AddPoint( -0.049f, -0.004f, -0.136f );
		AddPoint( 0.172f, -0.069f, 0.202f );
		AddPoint( 0.160f, -0.064f, -0.163f );
		AddPoint( 0.097f, 0.212f, 0.026f );
		AddPoint( 0.011f, 0.294f, -0.073f );
		AddPoint( -0.092f, -0.189f, -0.098f );
		AddPoint( -0.013f, 0.015f, 0.138f );
		AddPoint( -0.276f, 0.000f, -0.078f );
		AddPoint( 0.134f, 0.048f, -0.077f );
		AddPoint( -0.144f, 0.094f, 0.105f );
		AddPoint( 0.143f, -0.097f, 0.027f );
		TakeBone( body, 'l_toe2' );
		AddPoint( 0.007f, -0.047f, -0.009f );
		TakeBone( body, 'l_finger2' );
		AddPoint( 0.091f, -0.019f, -0.024f );
		TakeBone( body, 'r_hand' );
		AddPoint( 0.287f, -0.019f, -0.047f );
		AddPoint( 0.138f, 0.016f, 0.030f );
		TakeBone( body, 'spine3' );
		AddPoint( 0.098f, 0.408f, 0.095f );
		AddPoint( 0.114f, -0.373f, 0.000f );
		AddPoint( 0.323f, 0.161f, -0.255f );
		AddPoint( 0.330f, 0.111f, 0.249f );
		AddPoint( 0.420f, -0.215f, 0.122f );
		AddPoint( 0.058f, -0.129f, 0.254f );
		AddPoint( 0.290f, -0.179f, -0.184f );
		AddPoint( 0.380f, 0.370f, -0.044f );
		AddPoint( 0.118f, 0.235f, 0.299f );
		AddPoint( 0.027f, 0.370f, -0.149f );
		AddPoint( 0.121f, 0.027f, -0.300f );
		AddPoint( 0.318f, 0.332f, 0.170f );
		AddPoint( 0.189f, 0.339f, -0.281f );
		AddPoint( 0.220f, -0.238f, 0.170f );
		AddPoint( 0.522f, -0.249f, -0.044f );
		AddPoint( 0.309f, -0.324f, 0.000f );
		AddPoint( 0.038f, -0.288f, 0.150f );
		AddPoint( 0.201f, 0.419f, -0.073f );
		AddPoint( 0.179f, 0.014f, 0.291f );
		AddPoint( 0.110f, -0.201f, -0.212f );
		AddPoint( 0.400f, 0.021f, -0.174f );
		AddPoint( 0.342f, -0.045f, 0.198f );
		AddPoint( 0.073f, 0.208f, -0.296f );
		AddPoint( 0.281f, -0.042f, -0.236f );
		AddPoint( 0.206f, -0.322f, -0.104f );
		AddPoint( 0.262f, 0.429f, 0.059f );
		AddPoint( 0.319f, 0.332f, -0.170f );
		AddPoint( 0.217f, 0.343f, 0.271f );
		AddPoint( 0.415f, -0.134f, -0.160f );
		AddPoint( 0.063f, 0.426f, -0.032f );
		AddPoint( 0.046f, -0.328f, -0.105f );
		TakeBone( body, 'tail4' );
		AddPoint( 0.072f, 0.003f, -0.000f );
		TakeBone( body, 'spine1' );
		AddPoint( 0.069f, 0.142f, 0.324f );
		AddPoint( 0.374f, -0.340f, -0.038f );
		AddPoint( -0.065f, 0.059f, -0.314f );
		AddPoint( 0.068f, 0.435f, -0.135f );
		AddPoint( 0.192f, -0.212f, 0.256f );
		AddPoint( -0.179f, -0.073f, 0.261f );
		AddPoint( 0.053f, -0.253f, -0.222f );
		AddPoint( 0.078f, 0.435f, 0.193f );
		AddPoint( -0.217f, 0.256f, -0.085f );
		AddPoint( -0.245f, -0.049f, -0.093f );
		AddPoint( 0.320f, 0.468f, -0.042f );
		AddPoint( 0.218f, 0.002f, -0.314f );
		AddPoint( -0.152f, 0.408f, 0.118f );
		AddPoint( -0.187f, -0.231f, -0.224f );
		AddPoint( -0.085f, -0.290f, 0.197f );
		AddPoint( 0.282f, 0.376f, 0.227f );
		AddPoint( 0.257f, -0.212f, -0.253f );
		AddPoint( -0.222f, 0.212f, 0.134f );
		AddPoint( 0.218f, 0.002f, 0.312f );
		AddPoint( 0.005f, -0.087f, 0.294f );
		AddPoint( 0.147f, 0.325f, -0.265f );
		AddPoint( 0.278f, -0.314f, 0.126f );
		AddPoint( -0.103f, 0.398f, -0.106f );
		AddPoint( 0.142f, 0.158f, -0.315f );
		AddPoint( -0.216f, 0.075f, -0.231f );
		AddPoint( 0.074f, -0.080f, -0.290f );
		AddPoint( -0.250f, 0.086f, 0.000f );
		AddPoint( 0.222f, -0.316f, -0.131f );
		AddPoint( 0.262f, 0.395f, -0.179f );
		AddPoint( 0.228f, 0.418f, 0.082f );
		AddPoint( -0.124f, -0.086f, -0.285f );
		AddPoint( -0.216f, 0.075f, 0.231f );
		AddPoint( -0.227f, -0.205f, 0.200f );
		AddPoint( 0.197f, 0.267f, 0.290f );
		AddPoint( 0.053f, -0.253f, 0.222f );
		AddPoint( -0.129f, 0.189f, -0.284f );
		AddPoint( -0.166f, 0.196f, 0.254f );
		AddPoint( -0.176f, 0.318f, -0.191f );
		AddPoint( 0.343f, -0.290f, -0.165f );
		AddPoint( 0.203f, 0.411f, -0.044f );
		TakeBone( body, 'r_shin' );
		AddPoint( 0.230f, 0.029f, 0.059f );
		AddPoint( 0.083f, 0.090f, 0.047f );
		AddPoint( 0.206f, 0.029f, -0.074f );
		TakeBone( body, 'spine2' );
		AddPoint( -0.062f, 0.265f, -0.322f );
		AddPoint( 0.169f, -0.009f, 0.311f );
		AddPoint( 0.018f, 0.447f, 0.177f );
		AddPoint( 0.331f, 0.201f, -0.282f );
		AddPoint( 0.067f, -0.080f, -0.303f );
		AddPoint( 0.176f, 0.477f, -0.110f );
		AddPoint( 0.268f, 0.289f, 0.267f );
		AddPoint( 0.339f, -0.220f, -0.203f );
		AddPoint( 0.246f, -0.302f, 0.137f );
		AddPoint( -0.061f, 0.181f, 0.341f );
		AddPoint( 0.025f, -0.216f, 0.233f );
		AddPoint( 0.250f, 0.462f, 0.112f );
		AddPoint( 0.110f, -0.271f, -0.190f );
		AddPoint( 0.182f, 0.345f, -0.272f );
		AddPoint( 0.340f, -0.023f, -0.286f );
		AddPoint( 0.316f, -0.347f, -0.051f );
		AddPoint( 0.387f, 0.042f, 0.297f );
		AddPoint( 0.123f, 0.182f, -0.338f );
		AddPoint( 0.123f, 0.182f, 0.340f );
		AddPoint( 0.270f, -0.161f, 0.240f );
		AddPoint( 0.018f, 0.447f, -0.175f );
		AddPoint( 0.016f, 0.500f, 0.000f );
		AddPoint( -0.059f, 0.092f, -0.340f );
		AddPoint( 0.115f, 0.343f, 0.296f );
		AddPoint( 0.080f, -0.323f, 0.122f );
		AddPoint( 0.329f, 0.456f, -0.058f );
		AddPoint( -0.066f, -0.073f, 0.304f );
		AddPoint( 0.434f, 0.313f, 0.217f );
		AddPoint( -0.062f, 0.336f, 0.294f );
		AddPoint( 0.176f, -0.355f, 0.000f );
		AddPoint( 0.205f, -0.116f, -0.268f );
		AddPoint( 0.307f, 0.362f, -0.195f );
		AddPoint( 0.376f, 0.431f, 0.068f );
		AddPoint( 0.211f, 0.397f, 0.217f );
		TakeBone( body, 'l_bicep' );
		AddPoint( 0.286f, -0.115f, -0.065f );
		AddPoint( 0.190f, 0.076f, 0.127f );
		AddPoint( 0.058f, -0.013f, 0.132f );
		TakeBone( body, 'pelvis' );
		AddPoint( 0.048f, -0.293f, 0.000f );
		AddPoint( 0.284f, -0.152f, 0.041f );
		AddPoint( 0.187f, -0.235f, -0.064f );
		AddPoint( 0.161f, -0.242f, 0.074f );
		TakeBone( body, 'r_toe2' );
		AddPoint( 0.104f, -0.006f, -0.011f );
		TakeBone( body, 'r_bicep' );
		AddPoint( 0.286f, -0.115f, 0.065f );
		TakeBone( body, 'udders' );
		AddPoint( 0.124f, 0.102f, 0.117f );
		AddPoint( 0.279f, -0.061f, -0.061f );
		AddPoint( 0.095f, 0.110f, -0.123f );
		AddPoint( -0.042f, 0.196f, 0.080f );
		AddPoint( 0.159f, -0.113f, 0.109f );
		AddPoint( 0.145f, -0.184f, -0.056f );
		AddPoint( 0.273f, 0.054f, 0.054f );
		AddPoint( 0.135f, -0.047f, -0.146f );
		AddPoint( 0.080f, 0.184f, 0.000f );
		AddPoint( 0.216f, 0.053f, -0.083f );
		AddPoint( -0.013f, 0.176f, -0.109f );
		TakeBone( body, 'l_horse' );
		AddPoint( 0.043f, 0.021f, -0.055f );
		AddPoint( 0.253f, -0.008f, 0.034f );
		AddPoint( 0.368f, 0.001f, -0.037f );
		AddPoint( 0.118f, -0.003f, 0.052f );
		TakeBone( body, 'r_ear' );
		AddPoint( 0.141f, -0.035f, -0.034f );
		TakeBone( body, 'l_hand' );
		AddPoint( 0.034f, 0.020f, -0.040f );
		AddPoint( 0.214f, -0.001f, 0.034f );
		TakeBone( body, 'r_forearm' );
		AddPoint( 0.247f, -0.030f, -0.043f );
		AddPoint( -0.084f, -0.014f, -0.115f );
		AddPoint( 0.067f, 0.039f, 0.024f );
		AddPoint( -0.004f, -0.108f, -0.011f );
		AddPoint( 0.145f, -0.075f, 0.028f );
		TakeBone( body, 'l_thigh' );
		AddPoint( 0.345f, -0.051f, -0.087f );
		AddPoint( 0.347f, 0.150f, -0.031f );
		AddPoint( 0.161f, -0.018f, -0.134f );
		AddPoint( 0.246f, 0.097f, -0.105f );
		TakeBone( body, 'tail2' );
		AddPoint( 0.120f, 0.024f, -0.000f );
		TakeBone( body, 'r_horse' );
		AddPoint( 0.252f, -0.022f, -0.032f );
		AddPoint( 0.083f, 0.005f, -0.061f );
		AddPoint( 0.417f, -0.028f, 0.019f );
		TakeBone( body, 'jaw' );
		AddPoint( 0.277f, -0.023f, -0.077f );
		AddPoint( 0.171f, 0.011f, 0.078f );
		AddPoint( 0.121f, 0.015f, -0.088f );
		AddPoint( 0.303f, -0.021f, 0.059f );
		TakeBone( body, 'l_ear' );
		AddPoint( 0.153f, -0.024f, -0.013f );
		TakeBone( body, 'r_thigh' );
		AddPoint( 0.354f, -0.110f, 0.062f );
		AddPoint( 0.269f, 0.153f, 0.076f );
		TakeBone( body, 'neck1' );
		AddPoint( 0.207f, 0.152f, -0.064f );
		AddPoint( 0.252f, -0.034f, 0.146f );
		AddPoint( 0.138f, 0.118f, 0.105f );
		AddPoint( 0.358f, -0.171f, 0.089f );
		AddPoint( 0.284f, 0.157f, 0.052f );
		AddPoint( 0.085f, 0.200f, -0.060f );
		TakeBone( body, 'r_shoulder' );
		AddPoint( 0.288f, 0.015f, -0.063f );
		TakeBone( body, 'l_forearm' );
		AddPoint( -0.011f, 0.094f, -0.030f );
		AddPoint( 0.133f, -0.018f, -0.061f );
		AddPoint( -0.025f, 0.016f, 0.097f );
		AddPoint( 0.209f, -0.029f, 0.047f );
		TakeBone( body, 'l_shoulder' );
		AddPoint( 0.288f, 0.016f, 0.063f );
		TakeBone( body, 'l_shin' );
		AddPoint( 0.145f, -0.052f, -0.052f );
		AddPoint( 0.152f, 0.082f, -0.040f );
		AddPoint( 0.249f, 0.008f, 0.064f );
		TakeBone( body, 'tail3' );
		AddPoint( 0.099f, -0.009f, 0.015f );
		TakeBone( body, 'tail1' );
		AddPoint( 0.137f, 0.024f, -0.000f );
		TakeBone( body, 'r_finger2' );
		AddPoint( 0.081f, -0.014f, -0.033f );
	}

	private function TakeBone( body : CNewNPC, boneName : name )
	{
		var index : int;

		index = body.GetBoneIndex( boneName );
		hasBone = index >= 0;
		if ( hasBone )
			bone = body.GetBoneWorldMatrixByIndex( index );
	}

	private function AddPoint( x : float, y : float, z : float )
	{
		if ( hasBone )
			skin.PushBack( VecTransform( bone, Vector( x, y, z, 1.0f ) ) );
	}

	private function AddBone( body : CNewNPC, boneName : name, low : Vector, high : Vector )
	{
		var index  : int;
		var place  : Matrix;
		var center : Vector;
		var half   : Vector;
		var point  : Vector;

		index = body.GetBoneIndex( boneName );
		if ( index < 0 )
			return;

		place = body.GetBoneWorldMatrixByIndex( index );
		half = ( high - low ) * 0.5f;
		center = ( high + low ) * 0.5f;
		center.W = 1.0f;
		point = VecTransform( place, center );
		centers.PushBack( point );
		halfX.PushBack( VecTransform( place, Vector( center.X + half.X, center.Y, center.Z, 1.0f ) ) - point );
		halfY.PushBack( VecTransform( place, Vector( center.X, center.Y + half.Y, center.Z, 1.0f ) ) - point );
		halfZ.PushBack( VecTransform( place, Vector( center.X, center.Y, center.Z + half.Z, 1.0f ) ) - point );
	}

	private function Along( v : Vector, dir : Vector ) : float
	{
		return v.X * dir.X + v.Y * dir.Y;
	}

	private function Sign2( v : Vector, dir : Vector ) : float
	{
		if ( Along( v, dir ) < 0.0f )
			return -1.0f;
		return 1.0f;
	}

	public function GetMiddle() : Vector
	{
		return middle;
	}

	// The point in this direction from the middle, where the nearest vertex of the mesh is exactly at this distance
	public function PlaceAt( dir : Vector, distance : float ) : Vector
	{
		var i     : int;
		var ahead : float;
		var aside : float;
		var far   : float;
		var edge  : float;
		var found : bool;
		var v     : Vector;

		for ( i = 0; i < skin.Size(); i += 1 )
		{
			v = skin[i] - middle;
			ahead = Along( v, dir );
			aside = AbsF( v.X * dir.Y - v.Y * dir.X );
			edge = MaxF( edge, ahead );
			if ( aside < distance )
			{
				ahead += SqrtF( distance * distance - aside * aside );
				if ( !found || ahead > far )
					far = ahead;
				found = true;
			}
		}
		if ( !found )
			far = edge + distance;
		return middle + dir * far;
	}

	// The cow runs around the body to this point and goes straight from it to the place, which may be closer to the mesh
	public function GateTo( place : Vector, dir : Vector, margin : float ) : Vector
	{
		var i    : int;
		var part : float;
		var far  : float;
		var res  : Vector;

		far = 1000000.0f;
		for ( i = 0; i < dirs.Size(); i += 1 )
		{
			part = Along( dir, dirs[i] );
			if ( part > 0.01f )
				far = MinF( far, ( borders[i] + margin + 0.1f - Along( middle, dirs[i] ) ) / part );
		}
		if ( Along( place - middle, dir ) >= far )
			return place;
		res = middle + dir * far;
		res.Z = place.Z;
		return res;
	}

	// Number of the side the point is behind, "outside" is how far it is from the mesh widened by the margin; < 0 = inside
	private function NearSide( pos : Vector, margin : float, out outside : float ) : int
	{
		var i     : int;
		var best  : int;
		var value : float;

		outside = -1000000.0f;
		for ( i = 0; i < dirs.Size(); i += 1 )
		{
			value = Along( pos, dirs[i] ) - borders[i] - margin;
			if ( value > outside )
			{
				outside = value;
				best = i;
			}
		}
		return best;
	}

	// From the point to the nearest vertex of the mesh
	public function DistanceTo( pos : Vector ) : float
	{
		return VecDistance2D( pos, NearestVertex( pos ) );
	}

	private function NearestVertex( pos : Vector ) : Vector
	{
		var i    : int;
		var dist : float;
		var best : float;
		var res  : Vector;

		best = 1000000.0f;
		for ( i = 0; i < skin.Size(); i += 1 )
		{
			dist = VecDistance2D( pos, skin[i] );
			if ( dist < best )
			{
				best = dist;
				res = skin[i];
			}
		}
		return res;
	}

	// The nearest point that is at this distance from the mesh
	public function NearestPlace( pos : Vector, distance : float, out face : Vector ) : Vector
	{
		var side    : int;
		var outside : float;
		var vertex  : Vector;
		var away    : Vector;
		var res     : Vector;

		vertex = NearestVertex( pos );
		away = pos - vertex;
		away.Z = 0.0f;
		side = NearSide( pos, 0.0f, outside );
		if ( outside < -0.4f || VecLength( away ) < 0.05f )
		{
			// the cow stands in the body itself
			face = dirs[side] * -1.0f;
			return pos + dirs[side] * ( distance - outside );
		}
		away = away * ( 1.0f / VecLength( away ) );
		face = away * -1.0f;
		res = vertex + away * distance;
		res.Z = pos.Z;
		return res;
	}

	// Does the straight way go through the mesh widened by the margin?
	public function Crosses( from : Vector, to : Vector, margin : float ) : bool
	{
		var i     : int;
		var a     : float;
		var b     : float;
		var tIn : float;
		var tOut : float;

		tOut = 1.0f;
		for ( i = 0; i < dirs.Size(); i += 1 )
		{
			a = Along( from, dirs[i] ) - borders[i] - margin;
			b = Along( to, dirs[i] ) - borders[i] - margin;
			if ( a >= 0.0f && b >= 0.0f )
				return false;
			if ( a > 0.0f )
				tIn = MaxF( tIn, a / ( a - b ) );
			else if ( b > 0.0f )
				tOut = MinF( tOut, a / ( a - b ) );
			if ( tIn >= tOut )
				return false;
		}
		return true;
	}

	// Where to go now to come to the goal around the mesh: the goal itself or the nearest corner of the shortest way
	public function NextPoint( pos : Vector, goal : Vector, margin : float ) : Vector
	{
		var corners : array< Vector >;
		var free    : array< bool >;
		var count   : int;
		var side    : int;
		var i, j, k : int;
		var turn    : int;
		var passed  : int;
		var a, b    : float;
		var cross   : float;
		var outside : float;
		var way     : float;
		var best    : float;
		var res     : Vector;

		if ( !Crosses( pos, goal, margin ) )
			return goal;

		side = NearSide( pos, margin, outside );
		if ( outside < 0.0f )
		{
			res = pos + dirs[side] * ( 0.15f - outside );
			res.Z = goal.Z;
			return res;
		}

		count = dirs.Size();
		for ( i = 0; i < count; i += 1 )
		{
			// where two neighbouring sides meet, 10 cm outside of the margin
			j = ( i + 1 ) % count;
			a = borders[i] + margin + 0.1f;
			b = borders[j] + margin + 0.1f;
			cross = dirs[i].X * dirs[j].Y - dirs[i].Y * dirs[j].X;
			res.X = ( a * dirs[j].Y - b * dirs[i].Y ) / cross;
			res.Y = ( b * dirs[i].X - a * dirs[j].X ) / cross;
			res.Z = goal.Z;
			corners.PushBack( res );
			free.PushBack( !Crosses( res, goal, margin ) );
		}

		res = goal;
		best = 1000000.0f;
		for ( i = 0; i < count; i += 1 )
		{
			if ( Crosses( pos, corners[i], margin ) )
				continue;

			for ( turn = 1; turn < count; turn += count - 2 )		// both ways around
			{
				way = VecDistance2D( pos, corners[i] );
				if ( way < 0.1f )
					way += 0.2f;			// it stands at this corner already
				j = i;
				passed = 0;
				while ( !free[j] && way < best && passed < count )
				{
					passed += 1;
					k = ( j + turn ) % count;
					way += VecDistance2D( corners[j], corners[k] );
					j = k;
				}
				way += VecDistance2D( corners[j], goal );
				if ( free[j] && way < best )
				{
					best = way;
					res = corners[i];
				}
			}
		}
		return res;
	}

	// The same direction, but along the mesh instead of into it. "step" is the way of this frame.
	public function Slide( pos : Vector, dir : Vector, step : float, margin : float ) : Vector
	{
		var side    : int;
		var outside : float;
		var into    : float;
		var res     : Vector;

		NearSide( pos + dir * step, margin, outside );
		if ( outside >= 0.0f )
			return dir;

		side = NearSide( pos, margin, outside );
		into = Along( dir, dirs[side] );
		res = dir;
		if ( into < 0.0f )
			res = dir - dirs[side] * into;
		if ( outside < 0.0f )
			res = res + dirs[side] * 0.5f;		// already too close
		res.Z = 0.0f;
		if ( VecLength( res ) < 0.05f )
			res = Vector( dirs[side].Y, -dirs[side].X, 0.0f );
		return res * ( 1.0f / VecLength( res ) );
	}
}
