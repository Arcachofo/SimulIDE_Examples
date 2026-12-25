/*
  The teacher of lesson 2.

  It shows the 5 steps of the lesson, and checks the challenge:
  it sets the voltage source, and measures the current and the voltage.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the challenge is in testResult().
*/

// ---- Linked components -----------------------------------------------------------

const int TEXT     = 0;                      // The big text: what the teacher says
const int COVER    = 1;                      // Hides the ammeter
const int SOURCE   = 2;
const int RESISTOR = 3;

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "Turn the dial of the voltage source: 1 V, 2 V, 3 V...\nWhat happens to the current in the ammeter?\n\nThe voltage pushes the current, and the resistor makes the way\ndifficult. How difficult? That is its resistance: 100 ohms (Ω).\n\nPlay with it, and then press Next (key N).",

    "With 6 V and 100 Ω, the current is 60 mA.\n\nNow I have changed the resistor: it has 200 Ω, twice as much.\nThe voltage is still 6 V. And I have covered the ammeter!\n\nHow much current flows now?\n\nA   30 mA, half\nB   60 mA, the same, because the voltage is the same\nC   120 mA, twice as much\n\nWhat do you think? Keys A, B or C.",

    "I have removed the cover. Read the ammeter.\n\nTurn the dial too: how many volts do you need now to get 60 mA?\n\nThen press Next (key N).",

    "Twice the resistance, half the current. It's Ohm's law:\n\n      I = V / R          6 V / 200 Ω = 0.03 A = 30 mA\n\nI: current (amperes)   V: voltage (volts)   R: resistance (ohms)\n\nIt's like water in a pipe. With more pressure (voltage) there is\nmore water. With a narrow pipe (more resistance) there is less.\n\nIt's the same law in 3 ways. If you know two of them, you know all:\n\n      I = V / R          V = R x I          R = V / I\n\nPress Next (key N).",

    "The source gives 9 V now. I want exactly 20 mA.\nWhich resistor do you need?\n\nI have covered the ammeter again: don't try, calculate!\n\n1. Double click on the resistor, and change its Resistance.\n2. Press Check (key K), and I will measure it."
};

const int RIGHT_ANSWER = 0;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: 30 mA!\n\n";
    if( answer == 1 ) return "It was 30 mA. The voltage is the same, but the way is more difficult.\n\n";
    return "It was 30 mA. More resistance makes the way more difficult.\n\n";
}

// ---- Challenge -------------------------------------------------------------------

const double VOLTS = 9;                      // The source gives this voltage
const double AMPS  = 0.02;                   // And we want this current

bool near( double value, double good, double percent )
{
    double error = (value-good)*100/good;
    return error < percent && error > -percent;
}

string testResult( double volts, double amps )
{
    if( !near( volts, VOLTS, 1 ) )
        return "I can't measure the 9 V in the resistor. Is some wire missing?\n\nUse Ctrl+Z until all the wires are back, and try again.";

    if( amps < 0.000002 )
        return "No current flows.\n\nIs the resistor well connected? Or maybe its resistance is too big.";

    string measured = "I measure "+showAmps( amps )+", and I want 20 mA.\n\n";
    double ohms = volts/amps;

    if( near( amps, AMPS, 0.5 ) )
    {
        done = true;
        return "YES! 20 mA.\n\n      R = V / I = 9 V / 0.02 A = 450 Ω\n\nYou can't buy a resistor of 450 Ω: they are made only in some values.\nThe nearest is 470 Ω. It gives 19 mA, and that is good enough\nfor almost everything.\n\nWell done! Next lesson: how to light an LED without burning it.";
    }
    if( near( ohms, 470, 0.5 ) )
        return measured+"Very close! 470 Ω is the one that you would buy in a shop,\nand in a real circuit I would say yes.\nBut now I want exactly 20 mA. What does the calculator say?";

    if( near( ohms, 0.45, 2 ) )
        return measured+"What a lot of current! Did you calculate 9 / 20?\nThe law needs amperes, and 20 mA is not 20 A: it's 0.02 A.";

    if( near( ohms, 180, 0.5 ) )
        return measured+"Did you calculate 9 x 20? It's a division: R = V / I.\nAnd use amperes: 20 mA is 0.02 A.";

    if( amps > AMPS )
        return measured+"It's too much. Do you need more resistance, or less?\n\nUse R = V / I. You know V (9 V) and I (20 mA = 0.02 A).";

    return measured+"It's too little. Do you need more resistance, or less?\n\nUse R = V / I. You know V (9 V) and I (20 mA = 0.02 A).";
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
bool   testing = false;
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
    testing  = false;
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
    if( testing )                            // Ignore the buttons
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
    if( step == LOOK )      setCircuit( "0 V", "100 Ω" );
    if( step == GUESS )     setCircuit( "6 V", "200 Ω" );
    if( step == CHALLENGE ) setCircuit( "9 V", "100 Ω" );
    showStep();
}

void setCircuit( string volts, string ohms )
{
    setSource( volts );
    component.setPropStr( RESISTOR, "Resistance", ohms );
}

void setSource( string volts )
{
    component.setPropStr( SOURCE, "Running"   , "true" );
    component.setPropStr( SOURCE, "Value_Volt", volts );
}

void showStep()
{
    showCover( step == GUESS || ( step == CHALLENGE && !done ) );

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
    setSource( "9 V" );                      // Maybe the student moved the dial
    say( "Let's see... I am measuring." );
    testTime = component.circTime();
    testing  = true;
}

void test()
{
    if( component.circTime() < testTime+SECOND ) return; // Give time to the meters

    testing = false;
    double amps = currentPin.getVoltage();
    if( amps < 0 ) amps = -amps;             // It doesn't matter if the ammeter is upside down

    string result = testResult( voltagePin.getVoltage(), amps );
    showCover( !done );
    say( result );
}
