/*
  A street crossing with cars and pedestrians.

  The drivers look at the voltage of the traffic lights:
     Red:             stop at the line
     Yellow:          stop, if there is enough distance to brake
     Green:           go, without looking!
     Flashing or off: be careful, the main street goes first

  If the lights of both streets are green... crash!

  Pins:
     MainR..SideG:  inputs, lights for the cars
     Walk, Stop:    inputs, lights for the pedestrians
     Button:        input, low when someone presses the button: a pedestrian arrives
     Car:           output, high when a car is waiting in the side street
     Traffic:       analog input, 0 to 5 V: amount of cars

  Linked components:
     0 to 9:   cars (Rectangle)
     10 to 12: pedestrians (Ellipse)
*/

IoPin@ mainR   = component.getPin("MainR");
IoPin@ mainY   = component.getPin("MainY");
IoPin@ mainG   = component.getPin("MainG");
IoPin@ sideR   = component.getPin("SideR");
IoPin@ sideY   = component.getPin("SideY");
IoPin@ sideG   = component.getPin("SideG");
IoPin@ walkPin = component.getPin("Walk");
IoPin@ stopPin = component.getPin("Stop");
IoPin@ button  = component.getPin("Button");
IoPin@ carPin  = component.getPin("Car");
IoPin@ traffic = component.getPin("Traffic");

const int LEFT = 520;                        // Position of the picture in the circuit
const int TOP  = -128;

const int SIZE   = 320;                      // Pixels
const int CENTER = 160;
const int ROAD   = 36;                       // Half of the width
const int LANE   = 18;                       // From the center of the road
const int BOX_IN  = CENTER-ROAD;             // The square where both streets cross
const int BOX_OUT = CENTER+ROAD;
const int ZEBRA   = 102;                     // Pedestrian crossing

const uint64 PERIOD = 20000000000;           // Move everything each 20 ms
const double DT     = 0.02;                  // Seconds

const double SPEED = 80;                     // Pixels per second
const double ACCEL = 60;
const double BRAKE = 150;
const int    LEN   = 28;                     // Size of a car
const int    WIDE  = 14;
const int    GAP   = 7;                      // Distance to next car

const int CARS = 10;
const int PEOPLE = 3;

// Lanes: 0 = main, down   1 = main, up   2 = side, right   3 = side, left
const array<int> CAR_LANE  = { 0,0,0, 1,1,1, 2,2, 3,3 };
const array<int> STOP_LINE = { 84, 116, 116, 116 };  // Distance from the border
const array<string> PAINT  = { "#d03030","#3060d0","#e8e8e8","#e0b020","#30a090","#b050c0","#303038" };

enum Rule{ STOP, YELLOW, GO, CAREFUL };

array<double> pos( CARS );                   // Front of the car: distance from the border
array<double> speed( CARS );
array<double> wait( CARS );                  // Seconds to appear
array<double> crash( CARS );                 // Seconds since crash
array<bool>   active( CARS );
array<string> paint( CARS );

array<double> personX( PEOPLE );
array<int>    person( PEOPLE );              // 0: not here, 1: waiting, 2: walking

array<string> shown( CARS+PEOPLE );          // To change only what moved
array<int>    rule( 2 );                     // For each street
array<double> dark( 2 );                     // Seconds with the lights off
double redTime;                              // Seconds since the pedestrian red light is off
bool   lastButton;
int    lastLights;
uint   seed = 2026;

double random()                              // 0 to 1
{
    seed = seed*1103515245+12345;
    return double( ( seed>>16 ) & 0x7FFF )/32768;
}

void reset()
{
    mainR.setPinMode( 1 );                   // Input
    mainY.setPinMode( 1 );
    mainG.setPinMode( 1 );
    sideR.setPinMode( 1 );
    sideY.setPinMode( 1 );
    sideG.setPinMode( 1 );
    walkPin.setPinMode( 1 );
    stopPin.setPinMode( 1 );
    button.setPinMode( 1 );
    traffic.setPinMode( 1 );
    carPin.setPinMode( 3 );                  // Output

    for( int i=0; i<CARS; i++ )
    {
        active[i] = false;
        crash[i]  = 0;
        wait[i]   = random()*( i<6 ? 6 : 12 );
        paint[i]  = "#ffffff";
    }
    for( int i=0; i<PEOPLE; i++ ) person[i] = 0;
    for( uint i=0; i<shown.length(); i++ ) shown[i] = "";
    for( int i=0; i<2; i++ ){ rule[i] = CAREFUL; dark[i] = 0; }
    redTime    = 0;
    lastButton = false;
    lastLights = -1;

    drawStreets();
    component.addEvent( PERIOD );
}

void runEvent()
{
    component.addEvent( PERIOD );

    setRule( 0, mainR.getInpState(), mainY.getInpState(), mainG.getInpState() );
    setRule( 1, sideR.getInpState(), sideY.getInpState(), sideG.getInpState() );

    for( int i=0; i<CARS; i++ ) moveCar( i );
    checkCrash();
    movePeople();

    bool waiting = false;                    // Sensor under the side street
    for( int i=0; i<CARS; i++ )
    {
        int line = STOP_LINE[CAR_LANE[i]];
        if( CAR_LANE[i] > 1 && active[i] && pos[i] > line-40 && pos[i] < line+4 ) waiting = true;
    }
    carPin.setOutState( waiting );
}

// ---- Drivers ---------------------------------------------------------------------

void setRule( int street, bool red, bool yellow, bool green )
{
    if( red || yellow || green ) dark[street] = 0;
    else                         dark[street] += DT;

    if     ( green ) rule[street] = GO;
    else if( red )   rule[street] = STOP;
    else if( yellow ){ if( rule[street] != CAREFUL ) rule[street] = YELLOW; }
    else if( dark[street] > 0.3 ) rule[street] = CAREFUL;
}

void moveCar( int i )
{
    int lane = CAR_LANE[i];

    if( !active[i] )
    {
        wait[i] -= DT;
        if( wait[i] > 0 ) return;
        for( int k=0; k<CARS; k++ )          // Is there a car at the entrance?
            if( active[k] && CAR_LANE[k] == lane && pos[k] < LEN+GAP+20 ) return;

        active[i] = true;
        pos[i]    = 0;
        speed[i]  = SPEED;
        paint[i]  = PAINT[ int( random()*PAINT.length() ) ];
    }
    if( crash[i] > 0 )
    {
        crash[i] += DT;
        if( crash[i] > 3 ) leave( i );       // The crane takes it away
        return;
    }
    double limit = min( speed[i]+ACCEL*DT, SPEED );

    for( int k=0; k<CARS; k++ )              // Car in front of this one
    {
        if( k == i || !active[k] || CAR_LANE[k] != lane || pos[k] < pos[i] ) continue;
        double space = pos[k]-LEN-GAP-pos[i];
        limit = min( limit, safeSpeed( space, speed[k] ) );
    }
    double line = STOP_LINE[lane]-pos[i];    // Distance to the stop line
    if( line >= 0 && mustStop( lane ) )
    {
        double needed = speed[i]*speed[i]/( 2*BRAKE );
        if( needed < line+3 ) limit = min( limit, safeSpeed( line, 0 ) );
    }
    speed[i] = limit;
    pos[i]  += speed[i]*DT;

    if( pos[i] > SIZE+LEN ) leave( i );
}

double safeSpeed( double space, double front )  // Maximum speed to be able to stop
{
    if( space <= 1 ) return 0;               // 1 pixel of margin
    return sqrt( front*front + 2*BRAKE*( space-1 ) );
}

bool mustStop( int lane )
{
    int street = lane/2;
    if( rule[street] == GO ) return false;
    if( rule[street] != CAREFUL ) return true;

    for( int k=0; k<CARS; k++ )              // Look at the cars of the other street
    {
        if( !active[k] || CAR_LANE[k]/2 == street || pos[k]-LEN > BOX_OUT ) continue;
        double line2 = STOP_LINE[CAR_LANE[k]];
        if( pos[k] > line2+1 ) return true;  // Already crossing
        if( street == 1 && pos[k] > line2-55 ) return true; // Main street goes first, if it's near
    }
    return false;
}

void leave( int i )
{
    double cars = traffic.getVoltage()/5;
    double time = CAR_LANE[i] < 2 ? 12 : 24; // Few cars
    active[i] = false;
    crash[i]  = 0;
    wait[i]   = ( 0.3+random() )*( 1+time*( 1-cars ) );
}

void checkCrash()
{
    for( int a=0; a<CARS; a++ )
    {
        if( !active[a] || CAR_LANE[a] > 1 ) continue;
        for( int b=0; b<CARS; b++ )
        {
            if( !active[b] || CAR_LANE[b] < 2 ) continue;

            if( abs( carX( a )-carX( b ) ) > ( LEN+WIDE )/2-2 ) continue;
            if( abs( carY( a )-carY( b ) ) > ( LEN+WIDE )/2-2 ) continue;
            if( crash[a] == 0 ) crash[a] = DT;
            if( crash[b] == 0 ) crash[b] = DT;
            speed[a] = 0;
            speed[b] = 0;
        }
    }
}

double carX( int i )                         // Center of the car
{
    int lane = CAR_LANE[i];
    if( lane == 0 ) return CENTER-LANE;
    if( lane == 1 ) return CENTER+LANE;
    double p = pos[i]-LEN/2;
    return lane == 2 ? p : SIZE-p;
}

double carY( int i )
{
    int lane = CAR_LANE[i];
    if( lane == 2 ) return CENTER+LANE;
    if( lane == 3 ) return CENTER-LANE;
    double p = pos[i]-LEN/2;
    return lane == 0 ? p : SIZE-p;
}

// ---- Pedestrians -----------------------------------------------------------------

void movePeople()
{
    bool pressed = !button.getInpState();
    if( pressed && !lastButton )             // Someone arrives and presses the button
    {
        for( int i=0; i<PEOPLE; i++ )
        {
            if( person[i] != 0 ) continue;
            person[i]  = 1;
            personX[i] = BOX_IN-10-i*12;
            break;
        }
    }
    lastButton = pressed;

    if( stopPin.getInpState() ) redTime = 0;
    else                        redTime += DT;
    bool walk = walkPin.getInpState() && redTime > 0.5 && redTime < 3;

    for( int i=0; i<PEOPLE; i++ )
    {
        if( person[i] == 1 && walk ) person[i] = 2;
        if( person[i] != 2 ) continue;
        personX[i] += 26*DT;
        if( personX[i] > BOX_OUT+50 ) person[i] = 0;
    }
}

// ---- Picture ---------------------------------------------------------------------

void updateStep()                            // 20 times per second
{
    for( int i=0; i<CARS; i++ ) showCar( i );

    for( int i=0; i<PEOPLE; i++ )
        show( CARS+i, person[i] != 0, int( personX[i] ), ZEBRA+i*3-3, 9, 9, "#ffe0a0" );

    showLights();
}

void showCar( int i )
{
    int front = int( min( pos[i], SIZE ) );  // Only the part inside of the picture
    int back  = int( max( pos[i]-LEN, 0 ) );
    int size  = front-back;
    int p     = ( front+back )/2;
    string color = paint[i];
    if( crash[i] > 0 ) color = int( crash[i]*8 )%2 == 0 ? "#ff0000" : "#ffff00";
    bool visible = active[i] && size > 1;

    switch( CAR_LANE[i] )
    {
        case 0: show( i, visible, CENTER-LANE, p     , WIDE, size, color ); break;
        case 1: show( i, visible, CENTER+LANE, SIZE-p, WIDE, size, color ); break;
        case 2: show( i, visible, p     , CENTER+LANE, size, WIDE, color ); break;
        case 3: show( i, visible, SIZE-p, CENTER-LANE, size, WIDE, color ); break;
    }
}

void show( int index, bool visible, int x, int y, int w, int h, string color )
{
    string now = visible ? ""+x+","+y+","+w+","+h+color : "no";
    if( shown[index] == now ) return;
    bool wasVisible = shown[index] != "no" && shown[index] != "";
    shown[index] = now;

    if( visible != wasVisible || !visible )
    {
        component.setPropStr( index, "Opacity", visible ? "1" : "0" );
        component.setPropStr( index, "Border" , visible ? "1" : "0" );
    }
    if( !visible ) return;
    component.setPropStr( index, "H_size", ""+w );
    component.setPropStr( index, "V_size", ""+h );
    component.setPropStr( index, "Color" , color );
    component.setPropStr( index, "Pos"   , ""+( LEFT+x )+","+( TOP+y ) );
}

void showLights()
{
    int m = ( mainR.getInpState() ? 1:0 ) + ( mainY.getInpState() ? 2:0 ) + ( mainG.getInpState() ? 4:0 );
    int s = ( sideR.getInpState() ? 1:0 ) + ( sideY.getInpState() ? 2:0 ) + ( sideG.getInpState() ? 4:0 );
    int w = ( stopPin.getInpState() ? 1:0 ) + ( walkPin.getInpState() ? 4:0 );

    int all = m + s*8 + w*64;
    if( all == lastLights ) return;
    lastLights = all;

    drawLights( BOX_IN-16 , 52         , m, true );
    drawLights( BOX_OUT+6 , BOX_OUT+10 , m, true );
    drawLights( BOX_IN-24 , BOX_OUT+6  , s, true );
    drawLights( BOX_OUT+14, BOX_IN-34  , s, true );
    drawLights( BOX_OUT+30, BOX_IN-34  , w, false );
}

void drawLights( int x, int y, int lights, bool cars )
{
    rect( x, y, 11, cars ? 31 : 21, 0x181818 );
    rect( x+2, y+2, 7, 7, ( lights & 1 ) > 0 ? 0xFF3020 : 0x502020 );
    if( cars ) rect( x+2, y+12, 7, 7, ( lights & 2 ) > 0 ? 0xFFD020 : 0x504820 );
    rect( x+2, cars ? y+22 : y+12, 7, 7, ( lights & 4 ) > 0 ? 0x30FF50 : 0x204828 );
}

void drawStreets()
{
    const int ASPHALT = 0x585C60;
    const int WALKWAY = 0xB8B4A8;
    const int WHITE   = 0xF0F0F0;

    screen.fillData( 0x78A860 );             // Grass

    rect( BOX_IN-22, 0, 2*ROAD+44, SIZE, WALKWAY );
    rect( 0, BOX_IN-22, SIZE, 2*ROAD+44, WALKWAY );
    rect( BOX_IN, 0, 2*ROAD, SIZE, ASPHALT );
    rect( 0, BOX_IN, SIZE, 2*ROAD, ASPHALT );

    for( int i=4; i<SIZE; i+=16 )            // Lines in the center
    {
        if( i > 72 && i < BOX_OUT+4 ) continue;
        rect( CENTER-1, i, 2, 9, WHITE );
    }
    for( int i=4; i<SIZE; i+=16 )
    {
        if( i > BOX_IN-16 && i < BOX_OUT+4 ) continue;
        rect( i, CENTER-1, 9, 2, WHITE );
    }
    for( int i=BOX_IN+4; i<BOX_OUT-4; i+=10 ) rect( i, ZEBRA-10, 5, 20, WHITE );

    rect( BOX_IN     , 86       , ROAD-2, 3, WHITE ); // Stop lines
    rect( CENTER+2   , BOX_OUT+5, ROAD-2, 3, WHITE );
    rect( BOX_IN-8   , CENTER+2 , 3, ROAD-2, WHITE );
    rect( BOX_OUT+5  , BOX_IN   , 3, ROAD-2, WHITE );

    frame( BOX_IN-46 , CENTER+7 , 32, 22, 0x303438 ); // Car sensors
    frame( BOX_OUT+14, BOX_IN+7 , 32, 22, 0x303438 );
}

void rect( int x, int y, int w, int h, int color )
{
    for( int i=0; i<h; i++ ) screen.drawLine( x, y+i, x+w-1, y+i, color );
}

void frame( int x, int y, int w, int h, int color )
{
    rect( x, y, w, 1, color );
    rect( x, y+h-1, w, 1, color );
    rect( x, y, 1, h, color );
    rect( x+w-1, y, 1, h, color );
}

double sqrt( double a )                      // Newton's method
{
    if( a <= 0 ) return 0;
    double r = max( a, 1 );
    for( int i=0; i<20; i++ ) r = ( r+a/r )/2;
    return r;
}

double min( double a, double b ) { return a < b ? a : b; }
double max( double a, double b ) { return a > b ? a : b; }
double abs( double a ) { return a < 0 ? -a : a; }
