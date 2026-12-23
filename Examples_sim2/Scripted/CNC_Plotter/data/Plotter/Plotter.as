/*
  The mechanics of the plotter: this script does the job of the belts and the pen.

  It reads the real angle of the motors, moves the pen, and draws on the paper.
  The paper is 200 x 152 mm. One turn of the motor is 40 mm.

  Linked components:
     0: motor X (Stepper)
     1: motor Y (Stepper)
     2: pen (Servo): down when the angle is less than 60
     3: bridge (Rectangle)
     4: pen holder (Rectangle)
*/

IoPin@ limXPin  = component.getPin("LimX");  // High: pen at the left end
IoPin@ limYPin  = component.getPin("LimY");  // High: pen at the bottom end
IoPin@ paperPin = component.getPin("Paper"); // Rising: new sheet of paper

const double TURN   = 40;                    // mm
const double WIDTH  = 200;                   // mm
const double HEIGHT = 152;
const int    SCALE  = 2;                     // Pixels per mm

const int    LEFT   = 568;                 // Position of the paper in the circuit
const int    BOTTOM = 176;

const int    PAPER  = 0xFFFFF0;
const int    INK    = 0x1030A0;

const uint64 PERIOD = 1000000000;            // Look at the motors each 1 ms

double posX, posY;                           // Pen: mm
array<double> angles( 2 );                   // Last angle of the motors
int    lastX, lastY;                         // Pen: pixels
bool   penDown;
bool   lastPaper;

void reset()
{
    limXPin.setPinMode( 3 );                 // Output
    limYPin.setPinMode( 3 );
    paperPin.setPinMode( 1 );                // Input
    paperPin.changeCallBack( element, true );

    posX   = 70;                             // The Arduino doesn't know where the pen is
    posY   = 50;
    angles[0] = readAngle( 0 );
    angles[1] = readAngle( 1 );
    lastX  = int( posX*SCALE );
    lastY  = int( ( HEIGHT-posY )*SCALE );
    penDown   = false;
    lastPaper = false;

    clear();
    component.addEvent( PERIOD );
}

void clear()                                 // New sheet of paper
{
    screen.setBackground( PAPER );
    screen.fillData( PAPER );
}

void voltChanged()
{
    bool paper = paperPin.getInpState();
    if( paper && !lastPaper ) clear();
    lastPaper = paper;
}

void runEvent()
{
    component.addEvent( PERIOD );

    posX = move( posX, 0, WIDTH );
    posY = move( posY, 1, HEIGHT );

    limXPin.setOutState( posX <= 0 );
    limYPin.setOutState( posY <= 0 );

    int x = int( posX*SCALE );
    int y = int( ( HEIGHT-posY )*SCALE );

    bool down = readAngle( 2 ) < 60;
    if( down && ( !penDown || x != lastX || y != lastY ) )
    {
        if( !penDown ){ lastX = x; lastY = y; }  // The pen touches the paper here
        screen.drawLine( lastX  , lastY  , x  , y  , INK );
        screen.drawLine( lastX+1, lastY  , x+1, y  , INK );
        screen.drawLine( lastX  , lastY+1, x  , y+1, INK );
    }
    penDown = down;
    lastX = x;
    lastY = y;
}

double move( double pos, int motor, double size )
{
    double now   = readAngle( motor );
    double delta = now-angles[motor];
    if( delta >  180 ) delta -= 360;         // From 359 to 0 degrees
    if( delta < -180 ) delta += 360;
    angles[motor] = now;

    pos += delta*TURN/360;
    if( pos < 0    ) pos = 0;                // It can't go further: the motor loses steps
    if( pos > size ) pos = size;
    return pos;
}

double readAngle( int index )
{
    return parseFloat( component.getPropStr( index, "Angle" ) );
}

void updateStep()                            // 20 times per second: show the machine
{
    component.setPropStr( 3, "Pos", ""+( LEFT+lastX )+","+( BOTTOM-152 ) );
    component.setPropStr( 4, "Pos", ""+( LEFT+lastX )+","+( BOTTOM-304+lastY ) );
    component.setPropStr( 4, "Color", penDown ? "#ff3030" : "#30c030" );
}
