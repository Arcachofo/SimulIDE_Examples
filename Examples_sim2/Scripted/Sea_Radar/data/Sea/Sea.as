/*
  The sea: this script does the job of the physics.

  It measures the servo signal to know where the antenna is pointing, and looks for
  the first thing in that direction. The distance goes to the sensor as a voltage:
  1 V is 1 meter.

  Linked components:
     0: the sea (Rectangle)
     1: the beam (Rectangle)
     2 and next: ships and islands (Image, Rectangle or Ellipse).
        The script reads their real position, size and angle.
        If the label is "Patrol", the ship sails by itself.
*/

IoPin@ servoPin = component.getPin("Servo");
IoPin@ trigPin  = component.getPin("Trig");
IoPin@ distPin  = component.getPin("Dist");

const double SCALE   = 50;           // Pixels per meter
const double RANGE   = 4;            // Meters
const double NOTHING = 4.5;          // Distance when there is nothing: out of range
const double SPEED   = 10;           // Patrol: pixels per second
const int    MARGIN  = 12;           // From the antenna to the coast

class Thing{                         // Ship or island
    double x, y;                     // Center
    double halfW, halfH;
    double cosA, sinA;               // Angle
    bool   round;
}
array<Thing> things( 32 );
int nThings;

double antennaX, antennaY;
double angle;                        // Antenna: 0 left, 90 up, 180 right
uint64 pulseStart;
uint64 lastTime;

string shownBeam;

void reset()                         // Simulation starts
{
    servoPin.setPinMode( 1 );        // input
    trigPin.setPinMode( 1 );
    distPin.setPinMode( 3 );         // output
    distPin.setVoltage( NOTHING );

    servoPin.changeCallBack( element, true );
    trigPin.changeCallBack( element, true );

    angle      = 90;
    pulseStart = 0;
    lastTime   = component.circTime();
    shownBeam  = "";
    readThings( 0 );
}

void updateStep()                    // 20 times per second
{
    uint64 now = component.circTime();
    readThings( double( now-lastTime )/1e12 );
    lastTime = now;
    drawBeam( lookAt( angle ) );
}

void voltChanged()                   // Servo or Trig changed
{
    if( servoPin.getInpState() )
    {
        if( pulseStart == 0 ) pulseStart = component.circTime();
    }
    else if( pulseStart > 0 )        // End of pulse: 1 ms is 0 degrees, 2 ms is 180
    {
        double us = double( component.circTime()-pulseStart )/1e6;
        pulseStart = 0;
        angle = (us-1000)*180/1000;
        if( angle < 0   ) angle = 0;
        if( angle > 180 ) angle = 180;
    }
    if( trigPin.getInpState() ) distPin.setVoltage( lookAt( angle ) );
}

// ---- Things in the sea ----------------------------------------------------

void readThings( double seconds )
{
    double seaX, seaY;
    readPos( 0, seaX, seaY );
    double seaW = readNumber( 0, "H_size" );
    double seaH = readNumber( 0, "V_size" );
    antennaX = seaX;
    antennaY = seaY+seaH/2-MARGIN;

    nThings = 0;
    for( int i=2; i<34; i++ )
    {
        string type = component.getPropStr( i, "itemtype" );
        if( type == "" ) break;                         // No more linked components

        Thing@ t = things[nThings];
        nThings++;
        readPos( i, t.x, t.y );
        double a = readNumber( i, "rotation" );
        t.cosA  = cosine( a );
        t.sinA  = sine( a );
        t.halfW = readNumber( i, "H_size" )/2;
        t.halfH = readNumber( i, "V_size" )/2;
        t.round = ( type == "Ellipse" );

        if( component.getPropStr( i, "label" ) != "Patrol" ) continue;

        t.x += t.cosA*SPEED*seconds;                    // Sail to where it is pointing
        t.y += t.sinA*SPEED*seconds;
        component.setPropStr( i, "Pos", ""+t.x+","+t.y );

        bool edge = ( t.x > seaX+seaW/2-t.halfW && t.cosA > 0 )
                 || ( t.x < seaX-seaW/2+t.halfW && t.cosA < 0 )
                 || ( t.y > seaY+seaH/2-t.halfW && t.sinA > 0.01 )
                 || ( t.y < seaY-seaH/2+t.halfW && t.sinA < -0.01 );
        if( edge ) turnTo( i, a >= 180 ? a-180 : a+180 );
    }
}

void turnTo( int index, double a )   // Turn the ship, but keep its label horizontal
{
    int x = int( -20*cosine( a ) + 12*sine( a ) );
    int y = int(  20*sine( a )   + 12*cosine( a ) );
    component.setPropStr( index, "rotation", ""+a );
    component.setPropStr( index, "labelrot", ""+int( -a ) );
    component.setPropStr( index, "idLabPos", ""+x+","+y );
    component.setPropStr( index, "label", component.getPropStr( index, "label" ) ); // Redraw label
}

double lookAt( double a )            // Distance in meters to the first thing
{
    double dx = -cosine( a );
    double dy = -sine( a );
    double nearest = NOTHING*SCALE;

    for( int i=0; i<nThings; i++ )
    {
        double d = distanceTo( things[i], dx, dy );
        if( d >= 0 && d < nearest ) nearest = d;
    }
    return nearest/SCALE;
}

double distanceTo( Thing@ t, double dx, double dy )    // -1: the ray doesn't touch it
{
    // See it from the thing: now it is in the center and not rotated
    double rx = antennaX-t.x;
    double ry = antennaY-t.y;
    double x  =  rx*t.cosA + ry*t.sinA;
    double y  = -rx*t.sinA + ry*t.cosA;
    double vx =  dx*t.cosA + dy*t.sinA;
    double vy = -dx*t.sinA + dy*t.cosA;

    if( t.round )
    {
        x /= t.halfW;  vx /= t.halfW;                   // Now it is a circle of radius 1
        y /= t.halfH;  vy /= t.halfH;
        double a = vx*vx + vy*vy;
        double b = x*vx + y*vy;
        double c = x*x + y*y - 1;
        if( c < 0 ) return 0;                           // Antenna is inside
        double q = b*b - a*c;
        if( q < 0 || b > 0 ) return -1;
        return ( -b-squareRoot( q ) )/a;
    }
    enter = 0;                                          // Rectangle: check width and height
    exit  = 1e9;
    if( !cross( x, vx, t.halfW ) ) return -1;
    if( !cross( y, vy, t.halfH ) ) return -1;
    return enter;
}

double enter, exit;                  // Where the ray goes in and out of the rectangle

bool cross( double p, double v, double half )
{
    if( v < 1e-9 && v > -1e-9 ) return p > -half && p < half;
    double d1 = ( -half-p )/v;
    double d2 = (  half-p )/v;
    if( d1 > d2 ){ double d = d1; d1 = d2; d2 = d; }
    if( d1 > enter ) enter = d1;
    if( d2 < exit  ) exit  = d2;
    return enter <= exit;
}

void drawBeam( double meters )       // It stops at the first thing
{
    if( meters > RANGE ) meters = RANGE;
    double length = meters*SCALE;
    if( length < 2 ) length = 2;

    string pos = ""+( antennaX-cosine( angle )*length/2 )+","+( antennaY-sine( angle )*length/2 );
    string beam = pos+","+int( length );
    if( beam == shownBeam ) return;
    shownBeam = beam;

    component.setPropStr( 1, "H_size"  , ""+int( length ) );
    component.setPropStr( 1, "rotation", ""+angle );
    component.setPropStr( 1, "Pos"     , pos );
}

// ---- Tools ----------------------------------------------------------------

double readNumber( int index, string property )
{
    return parseFloat( component.getPropStr( index, property ) );
}

void readPos( int index, double &out x, double &out y )
{
    string pos = component.getPropStr( index, "Pos" );  // Example: "-120,40"
    int comma  = pos.findFirst(",");
    x = parseFloat( pos.substr( 0, comma ) );
    y = parseFloat( pos.substr( comma+1, -1 ) );
}

double sine( double degrees )
{
    while( degrees >  180 ) degrees -= 360;
    while( degrees < -180 ) degrees += 360;
    if( degrees >  90 ) degrees =  180-degrees;
    if( degrees < -90 ) degrees = -180-degrees;
    double x  = degrees*3.14159265358979/180;
    double x2 = x*x;
    return x*( 1-x2/6*( 1-x2/20*( 1-x2/42*( 1-x2/72*( 1-x2/110 ) ) ) ) );
}

double cosine( double degrees ) { return sine( degrees+90 ); }

double squareRoot( double v )
{
    if( v <= 0 ) return 0;
    double r = v > 1 ? v : 1.0;
    for( int i=0; i<40; i++ ) r = ( r+v/r )/2;
    return r;
}
