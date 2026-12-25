/*
  The teacher of lesson 8.

  It shows the 5 steps of the lesson, sets the generator and the oscilloscope,
  and makes the mystery signals of the challenge with its own pin.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the mystery signals are below them.
*/

// ---- Linked components -----------------------------------------------------------

const int GENERATOR = 0;
const int SCOPE     = 1;
const int COVER     = 2;                     // Hides the frequency meter
const int SCALE     = 3;                     // Text: how long is one division
const int SWITCH1   = 4;                     // Sound of your generator, or the mystery signal
const int SWITCH2   = 5;                     // Sound on and off
const int HZ1       = 6;                     // They hide the frequency that the oscilloscope writes
const int HZ2       = 7;
const int TEXT      = 8;                     // The big text: what the teacher says

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "The generator makes a voltage that goes up and down, all the time.\nLook at the voltmeter: it changes every moment.\n\nThe big screen is an oscilloscope: it draws the voltage.\nUp and down are volts. From left to right is time.\n\nPress key F a few times: each time, the wave is faster.\nCan the voltmeter follow it? And the oscilloscope?\n\nNow turn on the sound (key 2). When can you hear it?\n\nPlay with it, and then press Next (key N).",

    "Look at the oscilloscope, at one complete wave: from one top\nto the next one. Count the divisions: the spaces between\nthe vertical lines.\n\nEach division is 1 ms, a thousandth of a second.\n\nHow many waves are there in one second?\n\nA   200\nB   500\nC   2000\n\nWhat do you think? Keys A, B or C.",

    "I have removed the cover of the frequency meter: it counts the\nwaves in one second. That is the frequency, in hertz (Hz).\n\nNow press key F: there are 4 different waves.\nBefore you look at the meter, calculate:\n\n1. Count the divisions of one wave.\n2. How many milliseconds is that? Look at the red text\n    below the screen: the divisions are not always 1 ms!\n3. Divide 1000 by the milliseconds.\n\nThen press Next (key N).",

    "The time of one wave is the period, T.\nThe waves in one second are the frequency, f.\n\n      f = 1 / T\n      T = 2 ms = 0.002 s      f = 1 / 0.002 = 500 Hz\n\nOr, with milliseconds:  f = 1000 / T\n\nMore frequency: shorter waves, and a higher sound.\nWe can hear from 20 Hz to 20000 Hz. Radio, WiFi and computers\nuse millions of hertz: too fast for the ears, not for\nan oscilloscope.\n\nPress Next (key N)."
};

const int RIGHT_ANSWER = 1;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: 500 waves in one second!\n\n";
    return "It was 500: one wave takes 2 ms, and 2 ms x 500 = 1 second.\n\n";
}

// ---- Waves of the steps: frequency, and time of one division in ms ------------------------

array<double> lookHertz    = { 1, 5, 50, 500 };
array<double> lookSquare   = { 200, 50, 5, 1 };
array<double> measureHertz = { 500, 200, 1000, 2500 };
array<double> measureSquare= { 1, 1, 0.2, 0.2 };

// ---- Challenge: 3 mystery signals ----------------------------------------------------

array<double> jobHertz  = { 250, 400, 1250 };
array<double> jobSquare = { 1, 0.5, 0.2 };   // ms
const int JOBS = 3;

string jobText()
{
    return "Now I make a mystery signal, the one with square waves. The other\none is from your generator.\n\nMystery "+(job+1)+" of "+JOBS+": what is its frequency?\n\n1. Look at the oscilloscope, and calculate it.\n    Now one division is "+formatMs( jobSquare[job] )+".\n2. Double click on your generator, and write it in Frequency.\n    Careful with the unit: Hz or kHz.\n3. Press Check (key K).\n\nDo you want to compare the sounds? Key 2 is the sound,\nand key 1 changes between the two signals.";
}

bool near( double value, double good, double percent )
{
    double error = (value-good)*100/good;
    return error < percent && error > -percent;
}

string jobResult( double hertz )
{
    double good   = jobHertz[job];
    double period = 1000/good;               // ms
    string s = "Your generator makes "+formatHertz( hertz )+".\n\n";

    if( near( hertz, good, 3 ) )
    {
        jobDone = true;
        hide( HZ2, false, "" );              // Now you can see it
        s = "YES! "+formatHertz( good )+".\n\n      "+formatFloat( period/jobSquare[job], "", 0, 0 )+" divisions x "+formatMs( jobSquare[job] )+" = "+formatMs( period )
          +"\n      f = 1000 / "+formatNumber( period )+" = "+formatHertz( good )+"\n\n";
        if( near( hertz, good, 0.01 ) ) s += "Look at the two waves: now they go together!\n\n";
        else s += "It's very close, but look at your wave: it moves slowly.\nWith exactly the same frequency, it stands still.\n\n";
        if( job < JOBS-1 ) return s+"Press Next (key N) for the next one.";
        done = true;
        return s+"Well done! Now you can see what nobody can see with their eyes.\nNext lesson: how to remove a sound, and keep the others.";
    }
    if( near( hertz, good*jobSquare[job], 3 ) ) // Calculated with divisions of 1 ms
        return s+"Good calculation, but look at the red text: now one division\nis not 1 ms.";
    if( near( hertz, good*2, 3 ) )
        return s+"It's twice as much. Did you count only half of a wave?\nA complete wave is the part up, and the part down.";
    if( near( hertz, good/2, 3 ) )
        return s+"It's the half. Did you count two waves?\nOne wave: from where it goes up, to the next time it goes up.";
    if( near( hertz, 1000/jobSquare[job], 3 ) )
        return s+"That would be right if one wave were one division.\nHow many divisions has one wave?";
    if( near( hertz, good/1000, 3 ) || near( hertz, good*1000, 3 ) )
        return s+"The number is right, but not the unit! It's a thousand times\nmore, or a thousand times less. Is it Hz or kHz?";
    if( near( hertz, period, 3 ) )
        return s+"That's the period, "+formatMs( period )+". Now divide 1000 by it.";

    s += hertz > good ? "It's too fast" : "It's too slow";
    return s+": compare the two waves.\n\nCount the divisions of one complete square wave. How many\nmilliseconds is it? Then divide 1000 by the milliseconds.";
}

string formatNumber( double v )              // Without zeros at the end
{
    string s = formatFloat( v, "", 0, 2 );
    while( s.substr( int( s.length() )-1 ) == "0" ) s = s.substr( 0, int( s.length() )-1 );
    if( s.substr( int( s.length() )-1 ) == "." ) s = s.substr( 0, int( s.length() )-1 );
    return s;
}
string formatMs( double ms ) { return formatNumber( ms )+" ms"; }

string formatHertz( double hertz )
{
    if( hertz >= 1000000 ) return formatNumber( hertz/1000000 )+" MHz";
    return formatNumber( hertz )+" Hz";
}

double getHertz()                            // The property has a number and a unit
{
    string s = component.getPropStr( GENERATOR, "Freq" );
    double v = parseFloat( s );
    if( s.findFirst( "kHz" ) >= 0 ) v *= 1000;
    if( s.findFirst( "MHz" ) >= 0 ) v *= 1000000;
    if( s.findFirst( "mHz" ) >= 0 ) v /= 1000;
    return v;
}

// ---- The mystery signal ------------------------------------------------------------

double mystery  = 250;                       // Hz
bool   playing  = false;
bool   high     = false;

void runEvent()                              // In the simulation: exact times
{
    high = playing && !high;
    mysteryPin.setOutState( high );
    component.addEvent( uint64( double( SECOND )/mystery/2 ) );
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 6;
array<string> pinName = { "Next", "A", "B", "C", "Faster", "Check" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        mysteryPin;

int    step    = -1;                         // They keep their value if you restart the simulation
int    answer  = -1;
int    wave    = 0;                          // Position in the list of waves
int    job     = 0;
bool   jobDone = false;
bool   done    = false;

int    pressed = -1;                         // Button pressed
bool   starting;
string lastScale;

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
    @mysteryPin = component.getPin( "Mystery" );
    mysteryPin.setPinMode( 3 );              // Output
    mysteryPin.setOutState( false );

    pressed  = -1;
    starting = true;
    high     = false;
    component.addEvent( 1000000000 );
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
    showScale();

    if( pressed < 0 ) return;
    int button = pressed;
    pressed = -1;

    if     ( button == 0 ) nextStep();
    else if( button == 4 ) faster();
    else if( button == 5 ) check();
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
    if( step != CHALLENGE )
    {
        startStep( step+1 );
        return;
    }
    if( !jobDone )
    {
        say( jobText()+"\n\nFirst this one! Press Check (key K)." );
        return;
    }
    jobDone = false;
    if( !done )
    {
        job++;
        startStep( CHALLENGE );
        return;
    }
    answer = -1;                             // Start again
    job    = 0;
    done   = false;
    startStep( LOOK );
}

void faster()
{
    if( step == LOOK )
    {
        wave = ( wave+1 )%int( lookHertz.length() );
        setWave( lookHertz[wave], lookSquare[wave] );
    }
    if( step == MEASURE || step == WHY )
    {
        wave = ( wave+1 )%int( measureHertz.length() );
        setWave( measureHertz[wave], measureSquare[wave] );
    }
}

void check()
{
    if( step != CHALLENGE )                  // Not there yet: go to the challenge
    {
        startStep( CHALLENGE );
        return;
    }
    if( !jobDone ) say( jobResult( getHertz() ) );
}

void startStep( int newStep )                // Prepare the circuit for this step
{
    step = newStep;
    if( step != WHY ) wave = 0;

    if( step == LOOK )
    {
        component.setPropStr( SWITCH1, "Checked", "false" );
        component.setPropStr( SWITCH2, "Checked", "false" );
        setWave( lookHertz[0], lookSquare[0] );
    }
    if( step == GUESS || step == MEASURE ) setWave( 500, 1 );
    if( step == CHALLENGE )
    {
        mystery = jobHertz[job];
        setWave( 500, jobSquare[job] );
    }
    playing = step == CHALLENGE;
    component.setPropStr( SCOPE, "HideCh", playing ? "false,false,true,true," : "false,true,true,true," );
    component.setPropStr( SCOPE, "Tracks", playing ? "2" : "1" );
    showStep();
}

void setWave( double hertz, double divMs )
{
    component.setPropStr( GENERATOR, "Freq", formatFloat( hertz, "", 0, 0 )+" Hz" );
    component.setPropStr( SCOPE, "TimDiv", formatInt( int64( divMs*1000000000+0.5 ) ) );
    string trigger = "4";                    // Slow waves: the drawing moves
    if( hertz > 20 ) trigger = "0";          // Fast waves: it stands still
    if( step == CHALLENGE ) trigger = "1";   // It follows the mystery signal
    component.setPropStr( SCOPE, "Trigger", trigger );
}

void showScale()                             // The student can change it with the mouse wheel
{
    string s = component.getPropStr( SCOPE, "TimDiv" );
    if( s == lastScale ) return;
    lastScale = s;
    component.setPropStr( SCALE, "Text", "1 division is "+formatMs( parseFloat( s )/1000000000 ) );
}

const string HIDDEN_HZ = "      ? Hz      ";

void hide( int cover, bool on, string s )    // Show or remove a grey cover
{
    component.setPropStr( cover, "Text"   , on ? s : "" );
    component.setPropStr( cover, "Opacity", on ? "1" : "0" );
    component.setPropStr( cover, "Border" , on ? "1" : "0" );
}

void showStep()
{
    hide( COVER, step == GUESS, "          ?          " );
    hide( HZ1  , step == GUESS, HIDDEN_HZ );
    hide( HZ2  , step == CHALLENGE && !jobDone, HIDDEN_HZ );

    string s;
    if( step == CHALLENGE ) s = jobDone ? "You have found this one!\n\nPress Next (key N)." : jobText();
    else                    s = text[step];
    if( step == MEASURE ) s = "Your answer is "+answerName[answer]+". Let's see!\n\n"+s;
    if( step == WHY )     s = verdict()+s;
    say( s );
}

void say( string s )
{
    component.setPropStr( TEXT, "Text", "Step "+(step+1)+" of 5: "+title[step]+"\n\n"+s );
}
