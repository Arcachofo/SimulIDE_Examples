/*
  The teacher of lesson 3.

  It shows the 5 steps of the lesson, and checks the challenge:
  it sets the voltage source, and measures the current and the two voltages.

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

    "The part with an arrow is an LED: it makes light when current flows.\nThe current can only go in the direction of the arrow.\n\nTurn the dial slowly from 0 V to 5 V, and look at the LED.\nHow many volts does it need to turn on?\n\nThen go on up to 12 V, and look at the two voltmeters.\nOne of them almost stops. Which one?\n\nPlay with it, and then press Next (key N).",

    "With 5 V, the current was 10 mA.\n\nNow the source gives 10 V, twice as much. The resistor is the same,\n300 Ω. And I have covered the ammeter!\n\nHow much current flows now?\n\nA   10 mA, the same, because the LED is the same\nB   20 mA, twice as much\nC   More than 20 mA\n\nWhat do you think? Keys A, B or C.",

    "I have removed the cover. Read the ammeter.\n\nNow look at the voltmeters. With 5 V, the resistor had 3 V\nand the LED had 2 V. How do they share the 10 V?\n\nTurn the dial, and add the two voltages. What do you get?\n\nThen press Next (key N).",

    "The LED takes about 2 V, and the resistor gets the rest:\n\n      5 V:    5 - 2 = 3 V      3 V / 300 Ω = 10 mA\n      10 V:  10 - 2 = 8 V      8 V / 300 Ω = 27 mA\n\nOhm's law is for the resistor, with the voltage of the resistor:\n\n      I = (V - 2) / R          R = (V - 2) / I\n\nThe LED can't stop the current. That is the job of the resistor.\nDo you want to see it? Change the resistor to 10 Ω (double click\non it). A real LED burns, but here it's free!\n\nPress Next (key N).",

    "The same LED, but now with 9 V. I want exactly 10 mA.\nWhich resistor do you need?\n\nI have covered the ammeter again: don't try, calculate!\n\n1. Double click on the resistor, and change its Resistance.\n2. Press Check (key K), and I will measure it."
};

const int RIGHT_ANSWER = 2;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: almost 27 mA, more than twice!\n\n";
    if( answer == 1 ) return "It was almost 27 mA. Twice is right for a resistor alone, but not with an LED.\n\n";
    return "It was almost 27 mA. The LED doesn't decide the current.\n\n";
}

// ---- Challenge -------------------------------------------------------------------

const double VOLTS = 9;                      // The source gives this voltage
const double AMPS  = 0.01;                   // And we want this current
const double LED   = 2;                      // The LED takes this voltage
const double LED_R = 0.6;                    // Property "Resistance" of the LED
const double BURNT = 0.06;                   // The LED can't take this current

bool near( double value, double good, double percent )
{
    double error = (value-good)*100/good;
    return error < percent && error > -percent;
}

string testResult( double resVolts, double ledVolts, double amps )
{
    if( !near( resVolts+ledVolts, VOLTS, 1 ) )
        return "I can't measure the 9 V. Is some wire missing?\n\nUse Ctrl+Z until all the wires are back, and try again.";

    if( amps < 0.000002 )
    {
        if( ledVolts > VOLTS/2 )
            return "No current flows, and the LED has all the voltage.\n\nIs it well connected? Maybe it's upside down: the arrow must point\nto the ground.";
        return "No current flows.\n\nIs the resistor well connected? Or maybe its resistance is too big.";
    }
    double takes = ledVolts-LED_R*amps;      // Voltage of the LED, without its small resistance

    if( takes < 0.5 )
        return "The current doesn't go through the LED. Is there a wire that\njumps over it?";

    if( !near( takes, LED, 3 ) )
        return "This LED takes "+formatFloat( takes, "", 0, 1 )+" V. Did you change its color? Good idea:\neach color takes a different voltage!\n\nBut now I want the orange one, with 2 V.";

    string measured = "I measure "+showAmps( amps )+", and I want 10 mA.\n\n";
    if( amps > BURNT ) measured += "You have burned the LED! Don't worry, here it's free.\n\n";
    double ohms = resVolts/amps;

    if( near( amps, AMPS, 0.5 ) )
    {
        done = true;
        return "YES! 10 mA.\n\n      Voltage of the resistor:  9 V - 2 V = 7 V\n      R = V / I = 7 V / 0.01 A = 700 Ω\n\nIn a shop you will find 680 Ω. It gives 10.3 mA, and that is perfect\nfor a real LED.\n\nWell done! Now you can light any LED without burning it.\nNext lesson: what happens with more than one lamp?";
    }
    if( near( ohms, 680, 0.5 ) )
        return measured+"Very close! 680 Ω is the one that you would buy in a shop,\nand in a real circuit I would say yes.\nBut now I want exactly 10 mA. What does the calculator say?";

    if( near( ohms, 900, 0.5 ) )
        return measured+"Did you calculate 9 V / 0.01 A? You forgot the LED!\nIt takes 2 V. How many volts are left for the resistor?";

    if( near( ohms, 200, 0.5 ) )
        return measured+"Did you calculate 2 V / 0.01 A? Those 2 V are for the LED.\nHow many volts are left for the resistor?";

    if( near( ohms, 1100, 0.5 ) )
        return measured+"Did you add the 2 V of the LED? The LED takes them from the 9 V.\nHow many volts are left for the resistor?";

    if( near( ohms, 0.7, 2 ) || near( ohms, 0.9, 2 ) )
        return measured+"Did you divide by 10? The law needs amperes,\nand 10 mA is not 10 A: it's 0.01 A.";

    if( near( ohms, 70, 0.5 ) || near( ohms, 90, 0.5 ) )
        return measured+"Did you multiply by 10? It's a division: R = V / I.\nAnd use amperes: 10 mA is 0.01 A.";

    string help = "First: how many volts are left for the resistor?\nThen use R = V / I, with I = 0.01 A.";

    if( amps > AMPS ) return measured+"It's too much. Do you need more resistance, or less?\n\n"+help;
    return measured+"It's too little. Do you need more resistance, or less?\n\n"+help;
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
IoPin@        resVoltPin;                    // Voltage of the resistor
IoPin@        ledVoltPin;                    // Voltage of the LED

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
    @resVoltPin = component.getPin( "V_Res" );
    resVoltPin.setPinMode( 1 );
    @ledVoltPin = component.getPin( "V_LED" );
    ledVoltPin.setPinMode( 1 );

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
    if( step == LOOK )      setCircuit( "0 V", "300 Ω" );
    if( step == GUESS )     setCircuit( "10 V", "300 Ω" );
    if( step == CHALLENGE ) setCircuit( "9 V", "300 Ω" );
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

    string result = testResult( resVoltPin.getVoltage(), ledVoltPin.getVoltage(), amps );
    showCover( !done );
    say( result );
}
