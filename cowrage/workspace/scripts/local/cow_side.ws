// The side of Geralt where the cows stand. Once a second the navmesh is measured in a circle around him, its radius is
// the distance of the cows + 5 m. The third of the circle with the largest free area wins, its middle is the direction
// to the central cow. A third is taken only if every cow can come from its point to Geralt by a way that is
// not longer than 1.5 of the straight one: there is no fence between them.
// The measurement is spread over the whole second, a few sectors in a frame.
class CCowRageSide
{
	private var center   : Vector;				// where Geralt was at the start of the measurement
	private var radius   : float;				// the distance of the cows at that moment
	private var body     : float;				// radius of a cow for the tests of the way
	private var started  : float;
	private var lastCall : float;
	private var sector   : int;					// the next one to measure, 5 degrees each
	private var free     : array< float >;		// free area of every sector, m2
	private var ways     : array< int >;		// the way from the point in the direction 5 * i: 2 = straight, 1 = not longer than 1.5, 0 = none

	private var known    : bool;				// the first measurement has been finished
	private var heading  : float;				// world direction to the central cow
	private var spread   : float;				// angle between the cows

	public function Setup( angle : float )
	{
		heading = angle;
		started = -1.0f;
	}

	public function GetHeading() : float
	{
		return heading;
	}

	// Called every frame by every cow that holds its point
	public function Update( cow : CNewNPC, now : float )
	{
		var steps : int;

		if ( now == lastCall || !thePlayer.IsAlive() )
			return;

		// all cows were busy for some time, the first half of the measurement is old
		if ( started >= 0.0f && now - lastCall > 0.5f )
			started = -1.0f;
		lastCall = now;

		if ( started < 0.0f || ( sector >= 72 && now - started >= 1.0f ) )
		{
			started = now;
			sector = 0;
			free.Clear();
			ways.Clear();
			center = thePlayer.GetWorldPosition();
			radius = CowRageRadiusNow();
			spread = CowRageAngleNow();
			body = MinF( cow.GetRadius(), 0.4f );
		}

		// ready in 0.9 s, not more than 6 sectors in a frame
		while ( sector < 72 && steps < 6 && sector <= ( now - started ) * 80.0f )
		{
			free.PushBack( FreeArea( 5.0f * sector + 2.5f ) );
			ways.PushBack( FindWay( 5.0f * sector ) );
			sector += 1;
			steps += 1;
			if ( sector == 72 )
				Choose();
		}
	}

	// Free part of a sector. A place is free if a circle of 0.5 m stands on the navmesh there, so nothing is lost between the tests.
	private function FreeArea( angle : float ) : float
	{
		var dir  : Vector;
		var far  : float;
		var area : float;

		dir = VecFromHeading( angle );
		for ( far = 0.5f; far < radius + 5.0f; far += 1.0f )
		{
			if ( IsFree( center + dir * far, 0.5f ) )
				area += far * 0.0872665f;		// 5 degrees of a ring that is 1 m wide
		}
		return area;
	}

	private function IsFree( point : Vector, size : float ) : bool
	{
		return CowRageOnGround( point ) && theGame.GetWorld().NavigationCircleTest( point, size );
	}

	private function FindWay( angle : float ) : int
	{
		var from    : Vector;
		var dir     : Vector;
		var side    : Vector;
		var turn    : Vector;
		var i, j    : int;
		var along   : float;
		var aside   : float;
		var limit   : float;

		dir = VecFromHeading( angle );
		from = center + dir * radius;
		if ( !CowRageOnGround( from ) || !IsFree( from, 1.0f ) )
			return 0;
		if ( CowRageStraightWay( from, center, body ) )
			return 2;

		// The game does not tell the length of a way, so it is looked for here: two straight lines with one turn between them
		side.X = dir.Y;
		side.Y = -dir.X;
		limit = CowRageWayFactor();
		for ( i = 0; i < 6; i += 1 )
		{
			aside = 0.15f * ( i / 2 + 1 );
			if ( i % 2 == 1 )
				aside = -aside;
			for ( j = 0; j < 3; j += 1 )
			{
				along = 0.25f * ( j + 1 );
				if ( SqrtF( along * along + aside * aside ) + SqrtF( ( 1.0f - along ) * ( 1.0f - along ) + aside * aside ) > limit )
					continue;

				turn = center + dir * ( radius * along ) + side * ( radius * aside );
				if ( CowRageOnGround( turn ) && IsFree( turn, body ) && CowRageStraightWay( from, turn, body ) && CowRageStraightWay( turn, center, body ) )
					return 1;
			}
		}
		return 0;
	}

	// A cow looks for a straight way itself, up to 15 degrees from its place, see GetPoint
	private function HasWay( angle : float ) : bool
	{
		var index : int;
		var i     : int;

		index = RoundF( angle / 5.0f );
		if ( ways[ ( index + 144 ) % 72 ] > 0 )
			return true;
		for ( i = -3; i <= 3; i += 1 )
		{
			if ( ways[ ( index + i + 144 ) % 72 ] == 2 )
				return true;
		}
		return false;
	}

	private function CountWays( angle : float ) : int
	{
		var count : int;

		if ( HasWay( angle ) )
			count += 1;
		if ( HasWay( angle + spread ) )
			count += 1;
		if ( HasWay( angle - spread ) )
			count += 1;
		return count;
	}

	// Free area of the third with its middle in the direction 5 * index
	private function ThirdArea( index : int ) : float
	{
		var i    : int;
		var area : float;

		for ( i = 0; i < 24; i += 1 )
			area += free[ ( index + i + 60 ) % 72 ];
		return area;
	}

	private function Choose()
	{
		var i         : int;
		var count     : int;
		var bestCount : int;
		var best      : int;
		var current   : int;
		var area      : float;
		var bestArea  : float;
		var turn      : float;
		var bestTurn  : float;
		var third     : float;

		bestCount = -1;
		for ( i = 0; i < 72; i += 1 )
		{
			count = CountWays( 5.0f * i );
			if ( count < bestCount )
				continue;

			// equal thirds, for example in an open field: the one that is closer to the present direction
			area = ThirdArea( i );
			turn = AbsF( AngleDistance( 5.0f * i, heading ) );
			if ( count > bestCount || area > bestArea + 0.01f || ( area > bestArea - 0.01f && turn < bestTurn ) )
			{
				best = i;
				bestCount = count;
				bestArea = area;
				bestTurn = turn;
			}
		}

		// Small differences do not count, otherwise the cows would run around Geralt all the time
		current = ( RoundF( heading / 5.0f ) + 144 ) % 72;
		third = 1.0472f * ( radius + 5.0f ) * ( radius + 5.0f );
		if ( known || bestArea < 0.01f )
		{
			if ( CountWays( 5.0f * current ) >= bestCount && ThirdArea( current ) >= bestArea - third * CowRageSideChange() )
			{
				known = true;
				return;
			}
		}
		known = true;
		if ( best == current )
			return;

		LogChannel( 'CowRage', "the side of the cows: " + heading + " -> " + ( 5 * best ) + " degrees; free " + ThirdArea( current ) + " -> " + bestArea
			+ " of " + third + " m2; ways to Geralt " + CountWays( 5.0f * current ) + " -> " + bestCount + " of 3" );
		heading = AngleNormalize( 5.0f * best );
	}
}

// Puts the point on the navmesh, false = there is none
function CowRageOnGround( out point : Vector ) : bool
{
	var z : float;

	if ( !theGame.GetWorld().NavigationComputeZ( point, point.Z - 10.0f, point.Z + 10.0f, z ) )
		return false;
	point.Z = z;
	return true;
}

function CowRageStraightWay( from : Vector, to : Vector, size : float ) : bool
{
	return theGame.GetWorld().NavigationLineTest( from, to, size, false, true );
}
