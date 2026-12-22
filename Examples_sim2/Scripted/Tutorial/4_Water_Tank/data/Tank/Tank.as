/*
  Lesson 4: Water tank

  The script calculates how much water there is, and draws it.

  Linked components:
     0: the water (Rectangle)
*/

IoPin@ pumpPin  = component.getPin("Pump");
IoPin@ drainPin = component.getPin("Drain");
IoPin@ fullPin  = component.getPin("Full");

const int WATER   = 0;                       // Number of the linked component
const int CENTER  = 200;                     // Position of the tank in the circuit
const int BOTTOM  = 100;
const int HEIGHT  = 160;                     // Pixels

double level;                                // Percent
uint64 lastTime;

void reset()
{
    pumpPin.setPinMode( 1 );                 // Input
    drainPin.setPinMode( 1 );
    fullPin.setPinMode( 3 );                 // Output

    level    = 30;
    lastTime = component.circTime();
}

void updateStep()                            // Called 20 times per second
{
    uint64 now = component.circTime();
    double seconds = double( now-lastTime )/1e12;
    lastTime = now;

    if( pumpPin.getInpState()  ) level += 20*seconds;  // 20 percent each second
    if( drainPin.getInpState() ) level -= 12*seconds;
    if( level < 0   ) level = 0;
    if( level > 100 ) level = 100;

    fullPin.setOutState( level > 90 );
    component.showValue( ""+int( level )+" %" );
    drawWater();
}

void drawWater()
{
    int h = int( HEIGHT*level/100 );
    int y = BOTTOM-h/2;                      // The position is the center of the rectangle

    component.setPropStr( WATER, "V_size", ""+h );
    component.setPropStr( WATER, "Pos"   , ""+CENTER+","+y );
}
