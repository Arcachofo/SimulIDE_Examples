/*
  The teacher of lesson 7.

  It shows the 5 steps of the lesson, fills the blue tank, writes the voltage
  of the capacitor every second, and measures how long the LED is on.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the challenge is in testResult().
*/

// ---- Linked components -----------------------------------------------------------

const int SWITCH1 = 0;
const int R1      = 1;
const int FILL    = 2;                       // The blue water of the tank
const int NOTES   = 3;                       // Text: the voltage every second
const int SWITCH2 = 4;
const int C2      = 5;
const int R2      = 6;
const int CLOCK   = 7;                       // Text: how long the LED is on
const int TEXT    = 8;                       // The big text: what the teacher says

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "C1 is a capacitor: it stores electric charge, like a tank stores\nwater. The blue tank shows how full it is.\n\nMove switch 1 (key 1): the battery fills C1 through the resistor.\nLook at the tank, and at the voltmeter. Does it fill\nalways at the same speed?\n\nMove the switch again: now C1 empties through the resistor.\nWhere does this current come from? The battery is not connected!\n\nPlay with it, and then press Next (key N).",

    "I have emptied C1. The battery has 9 V.\n\nWhen you move the switch, C1 starts to fill.\nAfter 1 second, it has 5.7 V.\n\nHow many volts will it have after 2 seconds?\n\nA   9 V: it's full\nB   7.8 V: a bit more\nC   11.4 V: twice as much\n\nWhat do you think? Keys A, B or C.",

    "Move switch 1 (key 1), and I will write the voltage every second\nin the notebook.\n\nThen do it again with a bigger resistor:\n\n1. Move the switch back, and wait until C1 is empty.\n2. Double click on R1, and change it to 2 kΩ.\n3. Move the switch, and compare. How long does it need now\n    for the same 5.7 V?\n\nThen press Next (key N).",

    "At the beginning C1 is empty, and a lot of current flows. When it\nfills, there are less volts left for the resistor, so less current\nflows, and it fills more slowly.\n\nThere is a special time:\n\n      T = R x C\n      T = 1000 Ω x 0.001 F = 1 second     (1000 µF = 0.001 F)\n\nIn each T, it fills 63 % of what is still empty. After 5 T, we say\nthat it's full. Twice the resistance, or twice the capacitor:\ntwice the time.\n\nPress Next (key N).",

    "Look at the circuit below. Close switch 2 (key 2), and open it again:\nthe LED goes on without a battery! C2 feeds it, but not for long.\nThe black display shows for how long.\n\nI want the LED on for 5 seconds after opening the switch.\n(Below 1 mA, I say that it's off.)\n\n1. Measure how long it is now. How many times longer do you need?\n2. Double click on C2, and change its Capacitance.\n3. Press Check (key K), and I will measure it."
};

const int RIGHT_ANSWER = 1;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: 7.8 V. In the second second, it fills less.\n\n";
    if( answer == 0 ) return "It was 7.8 V. It takes about 5 seconds to be full.\n\n";
    return "It was 7.8 V. It can never have more than the battery!\n\n";
}

const string EMPTY = "My notebook\n\nMove switch 1 (key 1)";
const string WAIT  = "My notebook\n\nFirst empty C1:\nswitch 1, and wait";

// ---- Challenge -------------------------------------------------------------------

const double GOAL    = 5;                    // Seconds
const double LED_OFF = 0.001;                // Below this current, the LED is off
const double LED_MAX = 0.045;                // Above this current, it burns

string testResult( double firstAmps, double time, bool stillOn )
{
    if( firstAmps < 0.00001 )
        return "The LED doesn't light. Is some wire missing?\n\nUse Ctrl+Z until all the wires are back, and try again.";
    if( firstAmps > LED_MAX )
        return "The LED has "+formatFloat( firstAmps*1000, "", 0, 0 )+" mA: too much, it burns!\n\nR2 also protects the LED. Remember lesson 3.\nPut 1 kΩ again, and change C2.";
    if( firstAmps < LED_OFF*1.5 )
        return "The LED has only "+formatFloat( firstAmps*1000, "", 0, 1 )+" mA, almost no light.\n\nR2 is too big. Put 1 kΩ again, and change C2.";

    if( stillOn )
        return "After "+formatFloat( GOAL*1.1, "", 0, 1 )+" seconds, the LED is still on. It's too long.\n\nDo you need a bigger capacitor, or a smaller one?";

    string measured = "The LED was on for "+formatFloat( time, "", 0, 1 )+" seconds.\n\n";
    if( time < 0.1 )
        return "The LED goes off at once.\n\nIs C2 well connected? Or maybe it's too small: check the unit, µF.";
    if( time < GOAL*0.9 )
        return measured+"I want 5 seconds: that's "+formatFloat( GOAL/time, "", 0, 1 )+" times longer.\n\nThe time is R x C. So how much bigger must C2 be?";

    done = true;
    string s = "YES! "+measured;
    if( firstAmps < 0.004 ) s += "You have used a bigger R2. It works, but the LED gives less light.\nWith a bigger C2, you keep the light. You can try it too!\n\n";
    else s += "In a shop you won't find every value. But capacitors in parallel add up:\n2200 µF and 470 µF make 2670 µF.\n\n";
    return s+"This is how the light of a car goes off slowly when you close the door.\n\nWell done! Next lesson: how to see a voltage that changes very fast.";
}

// ---- The capacitor: tank and notebook -----------------------------------------------

const double BATTERY = 9;                    // Volts
const int    LINES   = 6;                    // Seconds in the notebook
const uint64 SAMPLE  = 1000000000;           // Look at the voltage every ms

array<double> note( LINES );
int    noted;                                // Lines written. -1: not started
uint64 startTime;
uint64 lastTime;
double lastVolts;
string lastNotes;
int    lastLevel = -1;

void runEvent()                              // In the simulation: exact times
{
    component.addEvent( SAMPLE );
    double volts = capPin.getVoltage();
    uint64 now   = component.circTime();

    if( lastVolts < 0.05 && volts > lastVolts+0.0005 && noted != 0 ) // It was empty, and starts to fill
    {
        noted = 0;
        startTime = lastTime;
    }
    if( noted >= 0 && noted < LINES )
    {
        if( now >= startTime+SECOND*uint64( noted+1 ) ) note[noted++] = volts;
        else if( volts < lastVolts-0.0005 ) noted = -1; // The student moved the switch
    }
    lastVolts = volts;
    lastTime  = now;
}

void showTank()
{
    int level = int( lastVolts/BATTERY*40+0.5 )*2; // Pixels, up to 80
    if( level > 80 ) level = 80;
    if( level < 0  ) level = 0;
    if( level == lastLevel ) return;
    lastLevel = level;

    component.setPropStr( FILL, "Opacity", level > 0 ? "1" : "0" );
    component.setPropStr( FILL, "V_size" , (level > 0 ? level : 1)+" _px" );
    component.setPropStr( FILL, "Pos"    , "-304,"+(8-level/2) );
}

void showNotes()
{
    string s = "";
    if( step == MEASURE || step == WHY )
    {
        if( noted < 0 ) s = lastVolts < 0.05 ? EMPTY : WAIT;
        else{
            s = "My notebook\n";
            for( int i=0; i<noted; i++ ) s += "\nAfter "+(i+1)+" s:   "+formatFloat( note[i], "", 0, 1 )+" V";
        }
    }
    if( s == lastNotes ) return;
    lastNotes = s;
    component.setPropStr( NOTES, "Text"   , s );
    component.setPropStr( NOTES, "Opacity", s == "" ? "0" : "1" );
    component.setPropStr( NOTES, "Border" , s == "" ? "0" : "1" );
}

// ---- The LED: how long is it on? ------------------------------------------------------

double maxAmps;                              // With the switch closed
uint64 openTime;                             // The current starts to go down
double ledTime;                              // Seconds
bool   ledOn;
string lastClock;

void updateLed( double amps )
{
    uint64 now = component.circTime();
    if( amps > LED_OFF )
    {
        if( !ledOn ) maxAmps = 0;
        ledOn = true;
        if( amps > maxAmps*0.999 )           // Not going down: the switch is closed
        {
            if( amps > maxAmps ) maxAmps = amps;
            openTime = now;
        }
        ledTime = double( now-openTime )/SECOND;
    }
    else ledOn = false;                      // The time stays in the display

    string s = formatFloat( ledTime, "", 0, 1 )+" s";
    if( s != lastClock ) component.setPropStr( CLOCK, "Text", s );
    lastClock = s;
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 5;
array<string> pinName = { "Next", "A", "B", "C", "Check" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        capPin;                        // Voltage of C1
IoPin@        ledPin;                        // Current of the LED: 1 V = 1 A

int    step    = -1;                         // They keep their value if you restart the simulation
int    answer  = -1;
bool   done    = false;

int    pressed = -1;                         // Button pressed
int    testing = 0;                          // 0: no, 1: switch closed, 2: switch open
double testAmps;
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
    @capPin = component.getPin( "V_Cap" );
    capPin.setPinMode( 1 );
    @ledPin = component.getPin( "I_LED" );
    ledPin.setPinMode( 1 );

    pressed   = -1;
    testing   = 0;
    starting  = true;
    noted     = -1;
    lastVolts = 0;
    lastTime  = 0;
    lastLevel = -1;
    lastNotes = "?";
    lastClock = "";
    ledOn     = false;
    ledTime   = 0;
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
        if( step < 0 ) startStep( LOOK );
        else           showStep();           // Restarted: don't touch the circuit of the student
    }
    double amps = ledPin.getVoltage();
    if( amps < 0 ) amps = -amps;             // It doesn't matter if the ammeter is upside down

    showTank();
    showNotes();
    updateLed( amps );

    if( testing > 0 )                        // Ignore the buttons
    {
        pressed = -1;
        test( amps );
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
        component.setPropStr( SWITCH1, "Checked", "false" );
        component.setPropStr( R1, "Resistance", "1 kΩ" );
        noted = -1;
    }
    if( step == LOOK || step == CHALLENGE )
    {
        component.setPropStr( SWITCH2, "Checked", "false" );
        component.setPropStr( C2, "Capacitance", "1000 µF" );
        component.setPropStr( R2, "Resistance", "1 kΩ" );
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
    say( "Let's see... I close the switch for 1 second, and then I open it." );
    component.setPropStr( SWITCH2, "Checked", "true" );
    testTime = component.circTime();
    testing  = 1;
}

void test( double amps )
{
    double time = double( component.circTime()-testTime )/SECOND;
    if( testing == 1 )                       // Filling C2
    {
        if( time < 1 ) return;
        testAmps = amps;
        testTime = component.circTime();
        testing  = 2;
        component.setPropStr( SWITCH2, "Checked", "false" );
        return;
    }
    if( time < 0.3 ) return;                 // Give time to the ammeter
    bool tooLong = ledTime > GOAL*1.1 && ledOn;
    if( ledOn && !tooLong && time < GOAL*1.2 ) return;

    testing = 0;
    say( testResult( testAmps, ledTime, tooLong || ledOn ) );
}
