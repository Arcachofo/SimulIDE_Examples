/*
  The teacher of lesson 10.

  It shows the 5 steps of the lesson, turns the wheel, measures the flash of
  the LED, and looks for dangerous voltages at the transistor.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the challenge is in testResult().
*/

// ---- Linked components -----------------------------------------------------------

const int SWITCH1 = 0;
const int R1      = 1;
const int L1      = 2;
const int FLASH   = 3;                       // Text: how long the LED was on
const int SWITCH2 = 4;
const int RB      = 5;                       // Resistor at the base of the transistor
const int HIGHEST = 6;                       // Text: the highest voltage at the transistor
const int BURNED  = 7;                       // Text
const int DOT     = 8;                       // The first of the 3 dots of the wheel
const int TEXT    = 11;                      // The big text: what the teacher says

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "L1 is a coil: a long wire with many turns, around a piece of iron.\nThis one is very big: 50 henries (H).\n\nClose switch 1 (key 1), and look at the ammeter.\nWith a resistor, the current would start at once. Here it grows\nlittle by little, like a heavy wheel that starts to turn.\n\nAnd look at the LED: it's off, because it's backwards.\nThe battery can't light it.\n\nLeave the switch closed, and press Next (key N).",

    "The wheel is turning, and there is a current of about 20 mA\nin the coil. The LED is backwards, so it's off.\n\nNow you are going to open the switch: the battery will be\ndisconnected.\n\nWhat will the LED do?\n\nA   Nothing: it's backwards, and there is no battery\nB   It will light for a moment\nC   It will light, and stay on\n\nWhat do you think? Keys A, B or C.",

    "1. Open switch 1 (key 1), and look at the LED and at the wheel!\n\n2. Close it, wait until the wheel turns fast, and open it again.\n    Look at the voltmeter: which sign has the voltage now?\n\n3. Double click on L1, and change it to 100 H.\n    Close, wait 2 seconds, and open. How long is the flash?\n\nThen press Next (key N).",

    "A heavy wheel doesn't stop at once, and the current of a coil\ndoesn't either. When you open the switch, the coil keeps pushing\nits current, and looks for another way. It finds the LED!\n\nFor that, the coil makes its own voltage, with the opposite sign.\nThat's why the LED isn't backwards for the coil.\n\nAnd if there is no other way? The voltage goes up and up, until\nthe current jumps through the air: a spark!\nThis is how a car lights its fuel, with a battery of only 12 V.\n\nPress Next (key N).",

    "Look at the circuit below. A relay is a switch moved by a coil:\nT1 turns on the coil, and the relay turns on the lamp.\n\nClose switch 2 (key 2), and open it again. What a pity!\nT1 can hold 40 V, and look at the highest voltage.\n\nProtect it with the diode D1. The current of the coil needs\nanother way, like the LED before.\n\n1. Which side of D1 goes to the battery? Think, and rotate it\n    if you need to: right click on it.\n2. Connect it to both sides of the coil of the relay.\n3. Press Check (key K). I will put in a new transistor."
};

const int RIGHT_ANSWER = 1;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: a flash, without a battery!\n\n";
    if( answer == 0 ) return "It did light! The coil can do what the battery can't.\n\n";
    return "It did light, but only until the coil had no energy left.\n\n";
}

// ---- Challenge -------------------------------------------------------------------

const double MAX_VOLTS = 40;                 // The transistor burns above this
const string NEW_RB    = "10 kΩ";
const string BROKEN_RB = "1000 GΩ";          // A burned transistor doesn't conduct any more

string testResult( double lampVolts, double t1Volts, double highest )
{
    if( lampVolts < 6 )
    {
        if( t1Volts > 6 )
            return "The lamp is off: the relay doesn't work.\n\nD1 is backwards! The current goes through it, and not through\nthe coil. In a real circuit, something would burn.\n\nThe bar of the diode must look to the + of the battery.\nRight click on it, and rotate it 180 degrees.";
        return "The lamp is off: the relay doesn't work.\n\nIs some wire missing? Use Ctrl+Z until all the wires\nare back, and try again.";
    }
    if( highest > MAX_VOLTS )
        return "Burned again: "+formatFloat( highest, "", 0, 0 )+" V, with a battery of 12 V!\n\nThe current of the coil still has no other way.\nIs D1 connected to both sides of the coil?";

    done = true;
    string s = "YES! The highest voltage was only "+formatFloat( highest, "", 0, 1 )+" V. T1 is safe!\n\n";
    if( highest > 14 ) s += "It works! With only the diode, it would be even lower: 12.6 V.\n\n";
    else s += "While T1 is on, the diode does nothing. When T1 turns off,\nthe current goes round through D1 until the energy is gone.\n\n";
    return s+"You will find this diode next to every relay and every motor.\nIf somebody forgets it, the transistor dies young.\n\nWell done! You have finished part 2 of the course.";
}

// ---- Look at the voltages, in the simulation -------------------------------------------

const uint64 SAMPLE = 50000000;              // 50 us. The spike of the relay is very short

double t1Highest;
double flashTime;                            // Seconds
uint64 flashStart;
bool   flashing;

void runEvent()
{
    component.addEvent( SAMPLE );

    double v = t1Pin.getVoltage();
    if( v > t1Highest ) t1Highest = v;

    bool on = coilPin.getVoltage() < -1.5;   // The coil lights the LED
    if( on && !flashing ) flashStart = component.circTime();
    if( on ) flashTime = double( component.circTime()-flashStart )/SECOND;
    flashing = on;
}

// ---- The wheel -----------------------------------------------------------------------

const double WHEEL_X = 32, WHEEL_Y = -32, RADIUS = 44;
const double FULL_CURRENT = 0.0205;          // Ampere
const double FULL_SPEED   = 0.3;             // Radians in each update of the screen

double wheelX = 1, wheelY = 0;               // Direction of the first dot

void turnWheel( double amps )
{
    double a = amps/FULL_CURRENT*FULL_SPEED;
    if( a >  0.6 ) a =  0.6;                 // More would look like it turns backwards
    if( a < -0.6 ) a = -0.6;
    if( a < 0.002 && a > -0.002 ) return;

    double x = wheelX-wheelY*a;              // Rotate a little...
    double y = wheelY+wheelX*a;
    double k = x*x+y*y;                      // ...and keep the same radius: k = 1/sqrt( k )
    double r = 1;
    for( int i=0; i<4; i++ ) r = r*( 3-k*r*r )/2;
    wheelX = x*r;
    wheelY = y*r;

    const double C = -0.5, S = 0.866;        // 120 degrees between dots
    x = wheelX;
    y = wheelY;
    for( int i=0; i<3; i++ )
    {
        int px = int( WHEEL_X+RADIUS*x+1000.5 )-1000;
        int py = int( WHEEL_Y+RADIUS*y+1000.5 )-1000;
        component.setPropStr( DOT+i, "Pos", px+","+py );
        double t = x*C-y*S;
        y = y*C+x*S;
        x = t;
    }
}

// ---- The displays ----------------------------------------------------------------------

string lastFlash;
string lastHighest;
bool   burned;

void showNumbers()
{
    string s = formatFloat( flashTime, "", 0, 1 )+" s";
    if( s != lastFlash ) component.setPropStr( FLASH, "Text", s );
    lastFlash = s;

    s = formatFloat( t1Highest, "", 0, t1Highest < 100 ? 1 : 0 )+" V";
    if( s != lastHighest ) component.setPropStr( HIGHEST, "Text", s );
    lastHighest = s;

    if( t1Highest > MAX_VOLTS && !burned )
    {
        burned = true;
        component.setPropStr( BURNED, "Text", "BURNED!" );
        component.setPropStr( RB, "Resistance", BROKEN_RB );
    }
}

void newTransistor()
{
    burned    = false;
    t1Highest = 0;
    component.setPropStr( BURNED, "Text", " " );
    component.setPropStr( RB, "Resistance", NEW_RB );
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 5;
array<string> pinName = { "Next", "A", "B", "C", "Check" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        currentPin;                    // 1 V = 1 A
IoPin@        coilPin;
IoPin@        t1Pin;
IoPin@        lampPin;

int    step    = -1;                         // They keep their value if you restart the simulation
int    answer  = -1;
bool   done    = false;

int    pressed = -1;                         // Button pressed
int    testing = 0;                          // 0: no, 1: switch open, 2: closed, 3: open again
double testLamp, testT1;
uint64 testTime;
bool   starting;

const uint64 SECOND = 1000000000000;         // Picoseconds

void reset()
{
    for( int i=0; i<BUTTONS; i++ )
    {
        @pin[i] = component.getPin( pinName[i] );
        pin[i].setPinMode( 1 );              // Input
        pin[i].changeCallBack( element, true );
        wasDown[i] = false;
    }
    @currentPin = component.getPin( "I_Coil" );
    @coilPin    = component.getPin( "V_Coil" );
    @t1Pin      = component.getPin( "V_T1" );
    @lampPin    = component.getPin( "V_Lamp" );
    currentPin.setPinMode( 1 );
    coilPin.setPinMode( 1 );
    t1Pin.setPinMode( 1 );
    lampPin.setPinMode( 1 );

    pressed     = -1;
    testing     = 0;
    starting    = true;
    flashing    = false;
    lastFlash   = "";
    lastHighest = "";
    component.addEvent( SAMPLE );
}

void voltChanged()                           // Some button changed. Which one?
{
    for( int i=0; i<BUTTONS; i++ )
    {
        bool down = pin[i].getInpState();
        if( down && !wasDown[i] ) pressed = i;
        wasDown[i] = down;
    }
}

void updateStep()                            // Properties must be changed here
{
    if( starting )
    {
        starting = false;
        newTransistor();
        if( step < 0 ) startStep( LOOK );
        else           showStep();           // Restarted: don't touch the circuit of the student
    }
    turnWheel( currentPin.getVoltage() );
    showNumbers();

    if( testing > 0 )                        // Ignore the buttons
    {
        pressed = -1;
        test();
        return;
    }
    if( pressed < 0 ) return;
    int button = pressed;
    pressed = -1;

    if     ( button == 0 )         nextStep();
    else if( button == BUTTONS-1 ) startTest();
    else if( step == GUESS )
    {
        answer = button-1;
        startStep( MEASURE );
    }
}

void nextStep()
{
    if( step == GUESS )
    {
        say( text[GUESS]+"\n\nFirst your answer! It doesn't matter if it's wrong." );
        return;
    }
    if( step == CHALLENGE ){                 // Start again
        answer = -1;
        done   = false;
        startStep( LOOK );
    }
    else startStep( step+1 );
}

void startStep( int newStep )                // Prepare the circuit for this step
{
    step = newStep;
    if( step != WHY )
    {
        component.setPropStr( R1, "Resistance", "220 Ω" );
        component.setPropStr( L1, "Inductance", "50 H" );
        flashTime = 0;
        component.setPropStr( SWITCH1, "Checked", (step == GUESS || step == MEASURE) ? "true" : "false" );
    }
    if( step == LOOK || step == CHALLENGE )
    {
        component.setPropStr( SWITCH2, "Checked", "false" );
        newTransistor();
    }
    showStep();
}

void showStep()
{
    string s = text[step];
    if( step == MEASURE ) s = "Your answer is "+answerName[answer]+". Let's see!\n\n"+s;
    if( step == WHY )     s = verdict()+s;
    if( step == CHALLENGE && done ) s += "\n\nYou have done it already!";
    say( s );
}

void say( string s )
{
    component.setPropStr( TEXT, "Text", "Step "+(step+1)+" of 5: "+title[step]+"\n\n"+s );
}

void startTest()
{
    if( step != CHALLENGE )                  // Not there yet: go to the challenge
    {
        startStep( CHALLENGE );
        return;
    }
    say( "A new transistor... I close switch 2 for a moment, and then I open it.\n\nFingers crossed!" );
    component.setPropStr( SWITCH2, "Checked", "false" );
    newTransistor();
    nextTest( 1 );
}

void nextTest( int n )
{
    testing  = n;
    testTime = component.circTime();
}

void test()
{
    if( component.circTime()-testTime < SECOND/2 ) return;
    if( testing == 1 )
    {
        component.setPropStr( SWITCH2, "Checked", "true" );
        t1Highest = 0;
        nextTest( 2 );
    }
    else if( testing == 2 )
    {
        testLamp = lampPin.getVoltage();
        testT1   = t1Pin.getVoltage();
        component.setPropStr( SWITCH2, "Checked", "false" );
        nextTest( 3 );
    }
    else{
        testing = 0;
        say( testResult( testLamp, testT1, t1Highest ) );
    }
}
