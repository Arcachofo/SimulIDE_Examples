/*
  The teacher of lesson 9.

  It shows the 5 steps of the lesson, measures how much of the wave passes
  the filter, plays the melody, and checks the filter of the challenge.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the challenge is in testResult().
*/

// ---- Linked components -----------------------------------------------------------

const int GENERATOR = 0;
const int R1        = 1;
const int C1        = 2;
const int SCOPE     = 3;
const int PASSES    = 4;                     // Text: how much passes, in %
const int MELODY    = 5;                     // Generator
const int WHISTLE   = 6;                     // Generator
const int C2        = 7;
const int R2        = 8;
const int SWITCH1   = 9;                     // Hear it before or after the filter
const int SWITCH2   = 10;                    // Sound on and off
const int BAR       = 11;                    // The first of 5 bars
const int TEXT      = 16;                    // The big text: what the teacher says

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "A wave enters through R1, and C1 goes to ground.\nIn the oscilloscope, yellow is what enters (In),\nand the other one is what comes out (Out).\n\nNow it's a slow wave, 16 Hz, and almost all of it passes.\n\nPress key F: each time, the wave is faster. Look at Out,\nand at the blue bars: they show how much passes.\n\nThis circuit is a filter. What does it let pass?\n\nPlay with it, and then press Next (key N).",

    "Now the wave has 160 Hz, and about 70 % of it passes.\nC1 is 1 µF.\n\nI'm going to put a capacitor 10 times bigger: 10 µF.\nWhat will happen with Out?\n\nA   It will be bigger\nB   The same, only R1 matters\nC   It will be smaller\n\nWhat do you think? Keys A, B or C.",

    "1. Double click on C1, and change it to 10 µF.\n    How much passes now?\n\n2. Press key F, to see all the frequencies again.\n    Which ones can still pass?\n\n3. Put 1 µF again, and change R1 to 2 kΩ.\n    Do you see something similar?\n\nThen press Next (key N).",

    "Remember lesson 7: C1 needs time to fill and to empty.\n\nIf the wave is slow, C1 has enough time, and Out follows it.\nIf the wave is fast, C1 has only started to fill when the wave\ngoes down again. So Out almost doesn't move.\n\nWith a bigger R or a bigger C, it needs more time, so it stops\nmore waves. The limit is the cutoff frequency:\n\n      f = 1 / (6.28 x R x C)\n      f = 1 / (6.28 x 1000 Ω x 0.000001 F) = 159 Hz\n\nThere, about 70 % passes. For waves 10 times faster, only 10 %.\n\nPress Next (key N).",

    "Look at the circuit below: a melody, but with a horrible whistle!\nTurn down the volume of your computer, and turn on the sound (key 2).\nKey 1: hear it before the filter, or after it.\n\nThe melody goes up to 392 Hz. The whistle has 4000 Hz.\n\nNow the filter does nothing, because C2 is too small.\n\n1. Choose a cutoff frequency between the melody and the whistle.\n2. Double click on C2, and change its Capacitance.\n3. Press Check (key K), and I will measure it.\n\nI want less than 20 % of the whistle,\nand at least 70 % of the melody."
};

const int RIGHT_ANSWER = 2;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: smaller! Only 10 % passes.\n\n";
    if( answer == 0 ) return "It was smaller, only 10 %. The wave doesn't pass through C1\nto Out: C1 takes it to ground.\n\n";
    return "It was smaller, only 10 %. R1 and C1 work as a team.\n\n";
}

// ---- Waves of the steps, and the melody --------------------------------------------

array<double> hertz    = { 16, 50, 160, 500, 1600 };
array<string> division = { "12500000000", "4000000000", "1250000000", "400000000", "125000000" }; // ps, for 2 waves

const int BARS = 5;
const int BAR_X = 152, BAR_STEP = 52, BAR_BOTTOM = -2; // Position of the bars in the circuit

// Ode to Joy, Beethoven. E, F, G, D, C
array<int> notes = { 330,330,349,392,392,349,330,294,262,262,294,330,330,294,294,0,
                     330,330,349,392,392,349,330,294,262,262,294,330,294,262,262,0 };
const double NOTE_TIME = 0.4;                // Seconds

const string MELODY_VOLTS  = "3.5 V";        // The 2 resistors of 100 Ω leave the half
const string WHISTLE_VOLTS = "1.5 V";
const double MELODY_TOP    = 1.75;
const double WHISTLE_TOP   = 0.75;
const double MELODY_HZ     = 392;            // The highest note: the most difficult
const double WHISTLE_HZ    = 4000;

// ---- Challenge -------------------------------------------------------------------

const double MELODY_MIN  = 70;               // %
const double WHISTLE_MAX = 20;

string testResult( double melody, double whistle )
{
    string s = "After the filter:\n\n      Melody    "+percent( melody )+"\n      Whistle   "+percent( whistle )+"\n\n";

    if( melody < 1 && whistle < 1 )
        return s+"There is only silence! Is some wire missing? Or is C2\nmuch too big? Check the unit: nF or µF.";
    if( melody < MELODY_MIN && whistle > melody )
        return s+"It's the opposite: the whistle passes better than the melody!\n\nHave you exchanged R2 and C2? That's also a filter, but it stops\nthe slow waves. Here, the capacitor must go to ground.";
    if( whistle > 98 )
        return s+"The filter does nothing. Is C2 well connected?\nIf it is, it's much too small.";
    if( melody < MELODY_MIN )
        return s+"The whistle is gone, but you are losing the melody too.\nThe cutoff frequency is too low.\n\nDo you need a bigger capacitor, or a smaller one?";
    if( whistle > WHISTLE_MAX )
        return s+"The melody is fine, but I can still hear the whistle.\nThe cutoff frequency is too high.\n\nDo you need a bigger capacitor, or a smaller one?";

    done = true;
    return s+"YES! What a relief for my ears. Hear the difference with key 1.\n\nYou can't remove it completely: this simple filter also touches\nthe melody a little. Better filters have more parts.\n\nThe bass and treble controls of a radio work like this.\n\nWell done! Next lesson: the coil, a part that doesn't like changes.";
}

string percent( double v ) { return formatFloat( v, "", 0, 0 )+" %"; }

// ---- Measure a wave: from its lowest to its highest point -----------------------------

const int POINTS = 50;                       // In each wave

int    measuring = 0;                        // 0: no, 1: start, 2: measuring, 3: ready
int    points;
uint64 pointTime;
double inMin, inMax, outMin, outMax;
double inSize, outSize;                      // Results: volts
IoPin@ measured;                             // Out or After

void measure( IoPin@ p, double hz )
{
    @measured = p;
    pointTime = uint64( double( SECOND )/hz/POINTS );
    measuring = 1;
}

void runEvent()                              // In the simulation: exact times
{
    if( measuring == 1 )
    {
        measuring = 2;
        points = 0;
    }
    if( measuring != 2 )
    {
        component.addEvent( SECOND/500 );
        return;
    }
    double vIn  = inPin.getVoltage();
    double vOut = measured.getVoltage();
    if( points <= POINTS )                   // The first wave doesn't count: something has changed
    {
        inMin  = inMax  = vIn;
        outMin = outMax = vOut;
    }
    if( vIn  < inMin  ) inMin  = vIn;
    if( vIn  > inMax  ) inMax  = vIn;
    if( vOut < outMin ) outMin = vOut;
    if( vOut > outMax ) outMax = vOut;

    points++;
    if( points > POINTS*3 )
    {
        inSize  = inMax-inMin;
        outSize = outMax-outMin;
        measuring = 3;
    }
    component.addEvent( pointTime );
}

// ---- The bars ------------------------------------------------------------------------

array<double> passes( BARS );                // %. -1: not measured
array<int>    lastLevel( BARS );
string lastFilter;
string lastPasses;

void clearBars()
{
    for( int i=0; i<BARS; i++ ) passes[i] = -1;
}

void showBars()
{
    string f = component.getPropStr( R1, "Resistance" )+component.getPropStr( C1, "Capacitance" );
    if( f != lastFilter )                    // The student changed the filter: measure again
    {
        if( lastFilter != "" ) clearBars();
        lastFilter = f;
        measuring  = 0;
    }
    if( measuring == 3 && inSize > 0.1 ) passes[wave] = outSize*100/inSize;
    if( measuring == 0 || measuring == 3 ) measure( outPin, hertz[wave] );

    for( int i=0; i<BARS; i++ )
    {
        int level = passes[i] < 0 ? 0 : int( passes[i]/2+0.5 )*2; // Pixels, up to 100
        if( level > 100 ) level = 100;
        if( level == lastLevel[i] ) continue;
        lastLevel[i] = level;
        component.setPropStr( BAR+i, "Opacity", level > 0 ? "1" : "0" );
        component.setPropStr( BAR+i, "V_size" , (level > 0 ? level : 1)+" _px" );
        component.setPropStr( BAR+i, "Pos"    , (BAR_X+BAR_STEP*i)+","+(BAR_BOTTOM-level/2) );
    }
    string s = passes[wave] < 0 ? "..." : percent( passes[wave] );
    if( s != lastPasses ) component.setPropStr( PASSES, "Text", s );
    lastPasses = s;
}

// ---- The melody ----------------------------------------------------------------------

int lastNote;

void playMelody()
{
    double t = double( component.circTime() )/SECOND/NOTE_TIME;
    int position = int( t );
    int note = notes[ position%int( notes.length() ) ];
    if( t-position > 0.8 ) note = 0;         // A short silence between the notes

    if( note == lastNote ) return;
    lastNote = note;
    if( note > 0 ) component.setPropStr( MELODY, "Freq", note+" Hz" );
    component.setPropStr( MELODY, "Semi_Ampli", note > 0 ? MELODY_VOLTS : "0 V" );
}

// The generator always has 4000 Hz: the time step of the simulation follows the fastest wave,
// and it's better if it doesn't change while the capacitors are working.
void setWhistle( bool on )
{
    component.setPropStr( WHISTLE, "Semi_Ampli", on ? WHISTLE_VOLTS : "0 V" );
}

void silence()
{
    component.setPropStr( MELODY, "Semi_Ampli", "0 V" );
    lastNote = 0;
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 6;
array<string> pinName = { "Next", "A", "B", "C", "Faster", "Check" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        inPin;
IoPin@        outPin;
IoPin@        afterPin;

int    step    = -1;                         // They keep their value if you restart the simulation
int    answer  = -1;
int    wave    = 0;                          // Position in the list of waves
bool   done    = false;

int    pressed = -1;                         // Button pressed
int    testing = 0;                          // 0: no, 1: melody, 2: whistle
double testMelody;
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
    @inPin    = component.getPin( "In" );
    @outPin   = component.getPin( "Out" );
    @afterPin = component.getPin( "After" );
    inPin.setPinMode( 1 );
    outPin.setPinMode( 1 );
    afterPin.setPinMode( 1 );

    if( step < 0 ) clearBars();
    for( int i=0; i<BARS; i++ ) lastLevel[i] = -1;
    pressed    = -1;
    testing    = 0;
    measuring  = 0;
    lastNote   = -1;
    lastPasses = "";
    starting   = true;
    component.addEvent( SECOND/500 );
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
        else{                                // Restarted: don't touch the circuit of the student
            setWhistle( step == CHALLENGE );
            showStep();
        }
    }
    if( testing > 0 )                        // Ignore the buttons
    {
        pressed = -1;
        test();
        return;
    }
    if( step == CHALLENGE ) playMelody();
    else                    showBars();

    if( pressed < 0 ) return;
    int button = pressed;
    pressed = -1;

    if     ( button == 0 ) nextStep();
    else if( button == 4 ) faster();
    else if( button == 5 ) startTest();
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

void faster()
{
    if( step == GUESS || step == CHALLENGE ) return;
    setWave( ( wave+1 )%BARS );
}

void setWave( int w )
{
    wave = w;
    measuring = 0;
    component.setPropStr( GENERATOR, "Freq", formatFloat( hertz[wave], "", 0, 0 )+" Hz" );
    component.setPropStr( SCOPE, "TimDiv", division[wave] );
}

void startStep( int newStep )                // Prepare the circuit for this step
{
    step = newStep;
    if( step != WHY )
    {
        component.setPropStr( R1, "Resistance", "1 kΩ" );
        component.setPropStr( C1, "Capacitance", "1 µF" );
    }
    if( step == LOOK )
    {
        clearBars();
        setWave( 0 );
        component.setPropStr( SWITCH1, "Checked", "false" );
        component.setPropStr( SWITCH2, "Checked", "false" );
    }
    if( step == GUESS || step == MEASURE ) setWave( 2 ); // 160 Hz
    if( step == CHALLENGE )
    {
        setWave( 0 );
        component.setPropStr( C2, "Capacitance", "10 nF" );
        component.setPropStr( R2, "Resistance", "1 kΩ" );
        component.setPropStr( SCOPE, "TimDiv", "1000000000" );
        lastNote = -1;
        lastPasses = "";
        component.setPropStr( PASSES, "Text", "..." );
    }
    else silence();

    bool low = step == CHALLENGE;            // The oscilloscope looks at the circuit below
    component.setPropStr( SCOPE, "HideCh" , low ? "true,true,false,false," : "false,false,true,true," );
    component.setPropStr( SCOPE, "Tracks" , low ? "2" : "1" );
    component.setPropStr( SCOPE, "Trigger", low ? "3" : "0" );
    setWhistle( low );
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
    say( "Let's see... First only the melody, and then only the whistle." );
    setWhistle( false );
    component.setPropStr( MELODY, "Freq", "392 Hz" );
    component.setPropStr( MELODY, "Semi_Ampli", MELODY_VOLTS );
    measuring = 0;
    testTime  = component.circTime();
    testing   = 1;
}

void test()
{
    if( component.circTime()-testTime < SECOND*3/10 ) return; // Time to hear it
    if( measuring == 0 ) measure( afterPin, testing == 1 ? MELODY_HZ : WHISTLE_HZ );
    if( measuring != 3 ) return;
    measuring = 0;

    if( testing == 1 )
    {
        testMelody = outSize*50/MELODY_TOP;
        silence();
        setWhistle( true );
        testTime = component.circTime();
        testing  = 2;
        return;
    }
    testing  = 0;
    lastNote = -1;
    say( testResult( testMelody, outSize*50/WHISTLE_TOP ) );
}
