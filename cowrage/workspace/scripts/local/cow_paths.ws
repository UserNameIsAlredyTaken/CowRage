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

	return 0.0f;
}
