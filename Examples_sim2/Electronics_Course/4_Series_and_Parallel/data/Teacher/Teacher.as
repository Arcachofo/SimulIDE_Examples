/*
  The teacher of lesson 4.

  It shows the 5 steps of the lesson, and checks the challenge:
  it measures the current of the third battery, and calculates the resistance.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the challenge is in testResult().
*/

// ---- Linked components -----------------------------------------------------------

const int TEXT     = 0;                      // The big text: what the teacher says
const int COVER1   = 1;                      // They hide the ammeters A1 and A2
const int COVER2   = 2;
const int SWITCH1  = 3;
const int SWITCH2  = 4;
const int BATTERY  = 5;                      // Battery of the challenge
const int RESISTOR = 6;                      // The first of the 4 resistors

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "All the lamps are the same, and the batteries too.\nWhich lamps give more light?\n\nOn the left, the lamps are in series: one after the other.\nOn the right, they are in parallel: side by side.\n\nNow open and close the switches (keys 1 and 2).\nWhat happens to the other lamp in each circuit?\n\nPlay with it, and then press Next (key N).",

    "One lamp alone takes 300 mA from its battery.\n\nLook at the circuit on the right, with two lamps in parallel.\nI have covered the ammeter A2.\n\nHow much current does the battery give?\n\nA   300 mA, and the lamps share it\nB   600 mA, twice as much\nC   150 mA, half, because two lamps are more difficult\n\nWhat do you think? Keys A, B or C.",

    "I have removed the covers. Read A2.\n\nNow open switch 2 (key 2). What happens to A2? And to the lamp\nthat is still on?\n\nThen read A1, in the circuit on the left.\n\nPress Next (key N).",

    "In parallel, each lamp has its own way, with all the 4.5 V.\nThe currents add up:  300 + 300 = 600 mA\n\nIn series there is only one way, and it goes through both lamps.\nThe resistances add up:  15 + 15 = 30 Ω      4.5 V / 30 Ω = 150 mA\n\nIt's like the doors of a shop. Two doors, one after the other:\nit's more difficult to go in. Two doors, side by side: it's easier!\n\nIn series: more resistance.   In parallel: less resistance.\nTwo equal resistors in parallel have half the resistance.\n\nPress Next (key N).",

    "Look at the circuit below. There are 100 Ω between X and Y.\nI want 50 Ω. You can use the other 3 resistors, or some of them.\nDon't change their values!\n\n1. Click on a pin of a resistor, and then on a wire or another pin.\n2. Turn on the simulation again, and press Check (key K).\n\nA mistake? Ctrl+Z. To remove a wire: right click on it, Remove."
};

const int RIGHT_ANSWER = 1;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: 600 mA!\n\n";
    if( answer == 0 ) return "It was 600 mA. The battery doesn't always give the same current.\n\n";
    return "It was 600 mA. The second lamp opens a new way.\n\n";
}

// ---- Challenge -------------------------------------------------------------------

const double VOLTS = 5;                      // Battery of the challenge
const double OHMS  = 50;                     // We want this resistance between X and Y
const int RESISTORS = 4;                     // All of them have 100 ohms

bool near( double value, double good, double percent )
{
    double error = (value-good)*100/good;
    return error < percent && error > -percent;
}

string testResult( double amps )
{
    for( int i=0; i<RESISTORS; i++ )
        if( changed( component.getPropStr( RESISTOR+i, "Resistance" ) ) )
            return "Very clever! But one resistor doesn't have 100 Ω now.\n\nChange it back to 100 Ω, and use more than one resistor.";

    if( amps < 0.0001 )
        return "No current flows from X to Y.\n\nThe way is cut somewhere. Go with your finger from X to Y:\nyou must find a way through some resistor.";

    if( amps > 1 )
        return "Careful, a short circuit!\n\nThere is a wire from X to Y, and the current goes around the resistors.\nA real battery would get very hot. Never do this at home!";

    double ohms = VOLTS/amps;
    string measured = "I measure "+formatFloat( ohms, "", 0, near( ohms, int( ohms+0.5 ), 0.1 ) ? 0 : 1 )+" Ω between X and Y.\n\n";

    if( near( ohms, OHMS, 0.5 ) )
    {
        done = true;
        return "YES! 50 Ω.\n\nYou have added a resistor, and now there is less resistance:\nthe current has two ways, and each one takes 50 mA.\n\n      R = V / I = 5 V / 0.1 A = 50 Ω\n\nWell done! Next lesson: how to make a new voltage with 2 resistors.\n\nDo you want more? Try to make 150 Ω, 75 Ω and 250 Ω.\nPress K, and I will measure them.";
    }
    if( done )                               // More challenges
    {
        if( near( ohms, 150, 0.5 ) ) return measured+"Excellent! Two in parallel (50 Ω), and one more in series.\n\n      50 + 100 = 150 Ω";
        if( near( ohms, 75 , 0.5 ) ) return measured+"Excellent! Three in series (300 Ω), and one more in parallel.\n\n      5 V / 300 Ω = 16.7 mA      5 V / 100 Ω = 50 mA\n      5 V / 66.7 mA = 75 Ω\n\nThis one is difficult, even for people with experience!";
        if( near( ohms, 250, 0.5 ) ) return measured+"Excellent! Two in parallel (50 Ω), and two more in series.\n\n      50 + 100 + 100 = 250 Ω";
        return measured+"Try to make 150 Ω, 75 Ω or 250 Ω.\n\nIn series, the resistances add up.\nTwo equal resistors in parallel have half the resistance.";
    }
    measured += "I want 50 Ω. ";

    if( near( ohms, 100, 0.5 ) )
        return measured+"It's the same as with one resistor.\n\nThe current needs a second way from X to Y.\nHow were the lamps on the right?";

    if( near( ohms, 200, 0.5 ) || near( ohms, 300, 0.5 ) || near( ohms, 400, 0.5 ) )
        return measured+"They are in series, one after the other,\nand their resistances add up. You need less, not more!\n\nHow were the lamps on the right?";

    if( ohms < OHMS )
        return measured+"Now it's too little: there are too many ways.\n\nHow many do you need to have half of 100 Ω?";

    return measured+"It's too much.\n\nYou don't need so many resistors. The current must have two ways\nfrom X to Y, and each way goes through only one resistor.";
}

bool changed( string ohms )                  // "": The student removed this resistor
{
    if( ohms == "" ) return false;
    return !near( parseFloat( ohms ), 100, 0.1 ) || ohms.findFirst( " Ω" ) < 0;
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 5;
array<string> pinName = { "Next", "A", "B", "C", "Check" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        currentPin;                    // 1 V = 1 A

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
    if( step < WHY )                         // All the lamps on
    {
        component.setPropStr( SWITCH1, "Checked", "true" );
        component.setPropStr( SWITCH2, "Checked", "true" );
    }
    showStep();
}

void showStep()
{
    showCover( COVER1, step < MEASURE );
    showCover( COVER2, step < MEASURE );

    string s = text[step];
    if( step == MEASURE ) s = "Your answer is "+answerName[answer]+". Let's see!\n\n"+s;
    if( step == WHY )     s = verdict()+s;
    if( step == CHALLENGE && done ) s += "\n\nYou have done it already!";
    say( s );
}

void showCover( int index, bool cover )
{
    component.setPropStr( index, "Text"   , cover ? "   ?   " : "" );
    component.setPropStr( index, "Opacity", cover ? "1" : "0" );
    component.setPropStr( index, "Border" , cover ? "1" : "0" );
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
    component.setPropStr( BATTERY, "Voltage", "5 V" ); // Maybe the student changed it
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
    say( testResult( amps ) );
}
