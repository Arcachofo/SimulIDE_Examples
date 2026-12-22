/*
  Lesson 5: Theremin

  A musical instrument that you play without touching it:
  the closer the hand is to the antenna, the higher the sound.

  Linked components:
     0: the antenna (Rectangle)
     1: the hand (Image)
     2: the text (Text)
*/

IoPin@ outPin = component.getPin("Out");

const int ANTENNA = 0;                       // Numbers of the linked components
const int HAND    = 1;
const int TEXT    = 2;

const double RANGE = 300;                    // Farther than this (pixels): silence
const double LOW   = 200;                    // Hertz
const double HIGH  = 1200;

double frequency;
bool   state;
bool   playing;

void reset()
{
    outPin.setPinMode( 3 );                  // Output
    state   = false;
    playing = false;
}

void updateStep()                            // Called 20 times per second
{
    double x  = readX( HAND ) - readX( ANTENNA );
    double y  = readY( HAND ) - readY( ANTENNA );
    double distance = squareRoot( x*x + y*y );

    if( distance > RANGE )
    {
        frequency = 0;
        component.setPropStr( TEXT, "Text", "Silence" );
        return;
    }
    frequency = HIGH - ( HIGH-LOW )*distance/RANGE;
    component.setPropStr( TEXT, "Text", ""+int( frequency )+" Hz" );

    if( playing ) return;
    playing = true;
    runEvent();                              // Start the sound
}

void runEvent()                              // Change the output 2 times in each wave
{
    if( frequency == 0 )
    {
        playing = false;
        outPin.setOutState( false );
        return;
    }
    state = !state;
    outPin.setOutState( state );
    component.addEvent( uint64( 1e12/frequency/2 ) );
}

// ---- Tools: you can use them in your own scripts ----

double readX( int index )                    // Pos is a text like this: "-120,40"
{
    string pos = component.getPropStr( index, "Pos" );
    return parseFloat( pos.substr( 0, pos.findFirst(",") ) );
}

double readY( int index )
{
    string pos = component.getPropStr( index, "Pos" );
    return parseFloat( pos.substr( pos.findFirst(",")+1, -1 ) );
}

double squareRoot( double v )                // Scripts don't have it
{
    if( v <= 0 ) return 0;
    double r = v > 1 ? v : 1.0;
    for( int i=0; i<40; i++ ) r = ( r+v/r )/2;
    return r;
}
