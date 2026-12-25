/*
  The teacher of lesson 5.

  It shows the 5 steps of the lesson, and checks the challenge:
  it measures the output without and with the load, and the current of the battery.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the challenge is in testResult().
*/

// ---- Linked components -----------------------------------------------------------

const int TEXT     = 0;                      // The big text: what the teacher says
const int COVER    = 1;                      // Hides the voltmeter of the output
const int SWITCH   = 2;                      // Connects the load
const int R1       = 3;
const int R2       = 4;
const int LOAD     = 5;
const int BATTERY  = 6;

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "Look at the circuit on the left. The part with the dial is\na potentiometer: a resistor with a contact that moves along it.\nSo it is like two resistors: one above the contact, one below.\n\nTurn the dial, and look at the voltmeter.\nWhat is the highest voltage? And the lowest?\nWhere is the dial when you have 4.5 V?\n\nPlay with it, and then press Next (key N).",

    "Now the circuit on the right. R1 and R2 are equal, so they share\nthe 9 V: 4.5 V for each one. The output is the voltage of R2.\n\nI have closed the switch, and now a load is connected to the output.\nIt has 1 kΩ, the same as R2. And I have covered the voltmeter!\n\nHow many volts are there at the output now?\n\nA   3 V\nB   2.25 V, half\nC   4.5 V, the same, because R1 and R2 haven't changed\n\nRemember lesson 4! Keys A, B or C.",

    "I have removed the cover. Read the voltmeter.\n\nOpen and close the switch (key 1), to compare.\nLook at the ammeter too: when does the battery give more current?\n\nThen press Next (key N).",

    "The same current goes through R1 and R2. The one with more\nresistance gets more volts:\n\n      Output = 9 V x R2 / (R1 + R2) = 9 x 1000 / 2000 = 4.5 V\n\nThe load is in parallel with R2. Together they have 500 Ω:\n\n      Output = 9 x 500 / 1500 = 3 V\n\nThe load always lowers the voltage. How much? If R1 and R2 are\nsmall, only a little. But then the battery gives more current,\nall the time. You have to find the middle.\n\nPress Next (key N).",

    "I want 3 V at the output, and when the load is connected,\nit can't be less than 2.8 V.\nBut the battery can't give more than 100 mA!\n\n1. Double click on R1 and on R2, and change their Resistance.\n2. Press Check (key K), and I will measure it without and with load.\n\nFirst find the 3 V. Then think about the load."
};

const int RIGHT_ANSWER = 0;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: 3 V!\n\n";
    if( answer == 1 ) return "It was 3 V. It goes down, but not to half.\n\n";
    return "It was 3 V. R1 and R2 are the same, but the load opens a new way.\n\n";
}

// ---- Challenge -------------------------------------------------------------------

const double VOLTS    = 9;                   // Battery
const double OUTPUT   = 3;                   // We want this voltage at the output
const double MIN_LOAD = 2.8;                 // Minimum with the load
const double MAX_AMPS = 0.1;                 // Maximum current of the battery

bool near( double value, double good, double percent )
{
    double error = (value-good)*100/good;
    return error < percent && error > -percent;
}

string testResult( double free, double loaded, double amps ) // Output without load, with load, and current of the battery
{
    if( amps < 0.000002 && free < 0.1 )
        return "No current flows through R1.\n\nIs some wire missing? Or maybe its resistance is too big.";

    if( free > 0.99*VOLTS )
        return "The output has all the 9 V.\n\nIs R2 well connected? Or maybe R1 is too small.";

    if( free < 0.01*VOLTS )
        return "There is no voltage at the output.\n\nIs R2 too small? Or is there a wire that jumps over it?";

    string measured = "Without load:  "+showVolts( free )+"\nWith load:  "+showVolts( loaded )+"\nBattery:  "+showAmps( amps )+"\n\n";

    if( free/amps > 100000 || amps < 0.00002 )
        return measured+"These resistors are so big that even my voltmeter changes the voltage!\nIt has 10 MΩ inside, so it is a small load too.\n\nMake R1 and R2 much smaller.";

    if( !near( free, OUTPUT, 3 ) )
    {
        if( near( free, 6, 1 ) )
            return measured+"It's upside down! Now R1 has the 3 V, and R2 has 6 V.\nThe output is the voltage of R2, the one below.";

        if( near( free, 2.25, 1 ) )
            return measured+"Is R1 three times R2? Then there are 4 parts, and R2 has only one.\nHow many volts do you want in R1, and how many in R2?";

        string more = free > OUTPUT ? "The output is too high. " : "The output is too low. ";
        return measured+more+"First we need 3 V without load.\n\nThey share the 9 V: 3 V for R2, and the rest for R1.\nHow many volts is that? So, how big must R1 be, compared with R2?";
    }
    if( loaded < MIN_LOAD )
        return measured+"Without load it's perfect! But the load pulls the voltage down too much.\n\nThe load has 1 kΩ. R2 must be much smaller than that.\nMake R1 and R2 smaller, but keep the same proportion.";

    if( amps > MAX_AMPS*1.005 )
        return measured+"The voltages are perfect! But the battery gives too much current,\nand it won't last long.\n\nMake R1 and R2 bigger, but keep the same proportion.";

    if( free-loaded < 0.02 )
        return measured+"The voltage is the same with load. Is the load well connected?\n\nUse Ctrl+Z until all the wires are back, and try again.";

    done = true;
    return measured+"YES! That's a good divider.\n\nR1 is twice R2, so it gets twice the voltage: 6 V and 3 V.\nAnd they are small, so the load doesn't change much.\n\nBut look: the load needs only 3 mA, and the battery gives "+showAmps( amps )+"!\nDividers are good to make a signal smaller, not to feed a circuit.\n\nWell done! Next lesson: where does all that energy go?";
}

string showVolts( double volts )
{
    return formatFloat( volts, "", 0, 2 )+" V";
}

string showAmps( double amps )
{
    if( amps >= 1    ) return formatFloat( amps, "", 0, 1 )+" A";
    if( amps < 0.001 ) return formatFloat( amps*1000, "", 0, 3 )+" mA";
    return formatFloat( amps*1000, "", 0, 1 )+" mA";
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 5;
array<string> pinName = { "Next", "A", "B", "C", "Check" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        currentPin;                    // 1 V = 1 A
IoPin@        voltagePin;

int    step    = -1;                         // They keep their value if you restart the simulation
int    answer  = -1;
bool   done    = false;

int    pressed = -1;                         // Button pressed
int    testing = 0;                          // 1: measuring without load, 2: with load
double freeVolts;                            // Measured without load
double freeAmps;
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
    @currentPin = component.getPin( "Current" );
    currentPin.setPinMode( 1 );
    @voltagePin = component.getPin( "Voltage" );
    voltagePin.setPinMode( 1 );

    pressed  = -1;
    testing  = 0;
    starting = true;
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
        if( step < 0 ) startStep( LOOK );
        else           showStep();           // Restarted: don't touch the circuit of the student
    }
    if( testing > 0 )                          // Ignore the buttons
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
    if( step == LOOK || step == GUESS || step == CHALLENGE )
    {
        component.setPropStr( R1, "Resistance", "1 kΩ" );
        component.setPropStr( R2, "Resistance", "1 kΩ" );
        setLoad( step == GUESS );
    }
    showStep();
}

void setLoad( bool connected )
{
    component.setPropStr( SWITCH, "Checked", connected ? "true" : "false" );
}

void showStep()
{
    showCover( step < MEASURE );

    string s = text[step];
    if( step == MEASURE ) s = "Your answer is "+answerName[answer]+". Let's see!\n\n"+s;
    if( step == WHY )     s = verdict()+s;
    if( step == CHALLENGE && done ) s += "\n\nYou have done it already!";
    say( s );
}

void showCover( bool cover )
{
    component.setPropStr( COVER, "Text"   , cover ? "   ?   " : "" );
    component.setPropStr( COVER, "Opacity", cover ? "1" : "0" );
    component.setPropStr( COVER, "Border" , cover ? "1" : "0" );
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
    component.setPropStr( BATTERY, "Voltage"   , "9 V"  ); // Maybe the student changed them
    component.setPropStr( LOAD   , "Resistance", "1 kΩ" );
    setLoad( false );
    say( "Let's see... I am measuring without load." );
    testTime = component.circTime();
    testing  = 1;
}

void test()
{
    if( component.circTime() < testTime+SECOND ) return; // Give time to the meters

    double volts = voltagePin.getVoltage();
    double amps  = currentPin.getVoltage();
    if( volts < 0 ) volts = -volts;          // It doesn't matter if a meter is upside down
    if( amps  < 0 ) amps  = -amps;

    if( testing == 1 )
    {
        freeVolts = volts;
        freeAmps  = amps;
        setLoad( true );
        say( "Now I am measuring with load." );
        testTime = component.circTime();
        testing  = 2;
        return;
    }
    testing = 0;
    say( testResult( freeVolts, volts, freeAmps ) );
}
