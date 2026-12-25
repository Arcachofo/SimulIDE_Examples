/*
  The teacher of lesson 1.

  It shows the 5 steps of the lesson, and checks the challenge:
  it presses the switches of the student, and looks at the current of the lamp.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the challenge is in testResult().
*/

// ---- Linked components -----------------------------------------------------------

const int TEXT    = 0;                       // The big text: what the teacher says
const int COVER   = 1;                       // Hides ammeter A2
const int SWITCH1 = 2;
const int SWITCH2 = 3;

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "Press switch 1 (key 1). The lamp lights!\nPress it again: the lamp turns off.\n\nThe current goes out of the battery, through the lamp,\nand then through the switch. So the switch is after\nthe lamp... and it still turns it off. Strange?\n\nPlay with it, and then press Next (key N).",

    "A1 measures the current that goes into the lamp: 300 mA.\nA2 measures the current that comes out, but I have covered it.\n\nThe lamp makes light. So, how much current comes out?\n\nA   Nothing, the lamp uses all of it\nB   Less than 300 mA, the lamp uses a part of it\nC   300 mA, the same that goes in\n\nWhat do you think? Keys A, B or C.",

    "I have removed the cover. Turn on the lamp, and read A1 and A2.\n\nWere you right? Press Next (key N).",

    "All the current that goes in comes out, and returns to the battery.\nThe lamp doesn't use the current: it uses its energy.\n\nIt's like the chain of a bicycle. The pedals (battery) push the chain,\nand the chain moves the wheel (lamp). No piece of chain is lost.\nAnd if you cut the chain, it doesn't matter where: everything stops.\n\nVoltage (volts, V): how hard the battery pushes.\nCurrent (amperes, A): how much goes around. 300 mA = 0.3 A.\n\nPress Next (key N).",

    "Connect switch 2 too. The lamp must light\nonly if both switches are closed.\n\n1. Right click on a wire, and choose Remove.\n2. To make a new wire, click on a pin and then on another one.\n3. Turn on the simulation again, and press Check (key K)."
};

const int RIGHT_ANSWER = 2;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: it's the same!\n\n";
    return "Surprise! It's the same. Most people think like you.\n\n";
}

// ---- Challenge -------------------------------------------------------------------

// The 4 combinations of the switches, and the current of the lamp in each one
array<string> close1  = { "false", "true" , "false", "true" };
array<string> close2  = { "false", "false", "true" , "true" };
array<double> current = { 0, 0, 0, 0 };

const double LIGHT = 0.05;                   // Amperes: with less, the lamp is off

string testResult()
{
    bool none = current[0] > LIGHT;          // Does it light with...
    bool one  = current[1] > LIGHT;
    bool two  = current[2] > LIGHT;
    bool both = current[3] > LIGHT;

    for( int i=0; i<4; i++ )
        if( current[i] > 1 )
            return "Careful, a short circuit!\n\nThe current has found an easy way that goes around the lamp.\nA real battery would get very hot. Never do this at home!";

    if( one && current[3] < 0.8*current[1] )
        return "Careful, a short circuit!\n\nSwitch 2 connects the two sides of the battery.\nA real battery would get very hot. Never do this at home!";

    if( none ) return "The lamp lights with both switches open.\n\nThe current has a way that doesn't go through any switch.\nFind it with your finger, starting at the battery.";

    if( !both ) return "The lamp doesn't light, even with both switches closed.\n\nThe way is cut somewhere. Go around with your finger:\nyou must be able to go from one side of the battery\nto the other, and through the lamp.";

    if( one && two ) return "Now any of the switches lights the lamp.\n\nIt's a very useful circuit too (the light inside a car works like this,\nwith one switch in each door), but it isn't the one I asked for.\nThe current has 2 ways, and we want only one, through both switches.";

    if( one ) return "The lamp lights with only switch 1.\n\nIs switch 2 connected? The current has to go through it too:\nthere must be no other way.";

    if( two ) return "The lamp lights with only switch 2.\n\nSwitch 1 does nothing now. The current has to go through it too:\nthere must be no other way.";

    done = true;
    return "YES! It lights only if both are closed.\n\nThe two switches are in series: one after the other, in the same way.\nMany machines use this: the washing machine only works\nif the door is closed AND you press the button.\n\nWell done! Next lesson: how to choose the current.";
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 5;
array<string> pinName = { "Next", "A", "B", "C", "Check" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        currentPin;                    // 1 V = 1 A

int    step    = LOOK;                       // They keep their value if you restart the simulation
int    answer  = -1;
bool   done    = false;

int    pressed = -1;                         // Button pressed
int    test    = -1;                         // Present combination, -1: not testing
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
    test     = -1;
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
        showStep();
    }
    if( test >= 0 )                          // Testing: ignore the buttons
    {
        pressed = -1;
        testSwitches();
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
        step = MEASURE;
        showStep();
    }
}

void nextStep()
{
    if( step == GUESS )
    {
        say( text[GUESS]+"\n\nFirst your answer! It doesn't matter if it's wrong." );
        return;
    }
    step++;
    if( step > CHALLENGE ){                  // Start again
        step   = LOOK;
        answer = -1;
        done   = false;
    }
    showStep();
}

void showStep()
{
    bool cover = step < MEASURE;
    component.setPropStr( COVER, "Text"   , cover ? "    ?    " : "" );
    component.setPropStr( COVER, "Opacity", cover ? "1" : "0" );
    component.setPropStr( COVER, "Border" , cover ? "1" : "0" );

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
    step = CHALLENGE;
    showStep();
    say( "Let's see... I am pressing your switches." );
    test = 0;
    setSwitches();
}

void setSwitches()
{
    component.setPropStr( SWITCH1, "Checked", close1[test] );
    component.setPropStr( SWITCH2, "Checked", close2[test] );
    testTime = component.circTime();
}

void testSwitches()
{
    if( component.circTime() < testTime+SECOND ) return; // Give time to see the lamp

    double amps = currentPin.getVoltage();
    current[test] = amps < 0 ? -amps : amps;             // It doesn't matter if A2 is upside down
    test++;
    if( test < 4 )
    {
        setSwitches();
        return;
    }
    test = 0;                                // Finished: open both switches
    setSwitches();
    test = -1;
    say( testResult() );
}
