/*
  The teacher of lesson 6.

  It shows the 5 steps of the lesson, calculates the power, and heats the resistor:
  if the resistor takes more power than it can, it burns.

  Do you want to translate the lesson, or make your own?
  All the texts are here at the top, and the jobs of the challenge are below them.
*/

// ---- Linked components -----------------------------------------------------------

const int COVER_AMPS  = 0;                   // Hides the ammeter
const int COVER_POWER = 1;                   // Hides the power
const int SOURCE      = 2;
const int RESISTOR    = 3;
const int GLOW        = 4;                   // The color behind the resistor
const int SIZE        = 5;                   // Text: how many watts the resistor can take
const int POWER       = 6;                   // Text: the power now
const int TEXT        = 7;                   // The big text: what the teacher says

// ---- Texts -----------------------------------------------------------------------

const int LOOK = 0, GUESS = 1, MEASURE = 2, WHY = 3, CHALLENGE = 4;

array<string> title = { "LOOK", "GUESS", "MEASURE", "WHY?", "CHALLENGE" };

array<string> text = {

    "When current flows through a resistor, it gets hot. How hot? It depends\non the power, in watts (W): the new meter shows it.\n\nThis small resistor has 100 Ω, and it can take 1/4 W.\n\nTurn the dial slowly from 0 V to 5 V. Look at the power,\nand at the color of the resistor.\n\nThen go on, above 5 V. What happens?\n\nPlay with it, and then press Next (key N).",

    "With 5 V, the power was 0.25 W.\n\nI have put a bigger resistor. It has 100 Ω too, but it can take 2 W.\nAnd now the source gives 10 V, twice as much.\nI have covered two meters!\n\nHow much power does the resistor take now?\n\nA   0.25 W, the same, because it still has 100 Ω\nB   0.5 W, twice as much\nC   1 W, four times as much\n\nWhat do you think? Keys A, B or C.",

    "I have removed the covers. Read the three meters.\n\nNow multiply the volts by the amperes (100 mA is 0.1 A).\nWhat do you get?\n\nTry it with other voltages too. This big resistor doesn't burn.\n\nThen press Next (key N).",

    "Power is voltage by current:\n\n      P = V x I\n\n      5 V:    5 V x 0.05 A = 0.25 W\n      10 V:  10 V x 0.1 A = 1 W\n\nTwice the volts push twice the current, and 2 x 2 = 4.\n\nThe power becomes heat, and a small resistor can't get rid of much.\nThat's why there are sizes: 1/4 W, 1/2 W, 1 W, 2 W...\n\nPress Next (key N)."
};

const int RIGHT_ANSWER = 2;                  // A: 0, B: 1, C: 2
array<string> answerName = { "A", "B", "C" };

string verdict()                             // Text of the step WHY? depends on the answer
{
    if( answer == RIGHT_ANSWER ) return "You were right: 1 W, four times as much!\n\n";
    if( answer == 1 ) return "It was 1 W. The voltage is twice, but the current is twice too.\n\n";
    return "It was 1 W. The resistance is the same, but not the current.\n\n";
}

const string BURNED = "\n\nYou have BURNED it! Don't worry, here it's free.\nTurn the dial back to 0 V, and I will put a new one.";

// ---- Challenge: 3 jobs --------------------------------------------------------------

array<string> jobVolts = { "12 V"  , "9 V"  , "9 V"   };
array<string> jobOhms  = { "1 kΩ"  , "150 Ω", "220 Ω" };
array<string> jobName  = { "1 kΩ"  , "150 Ω", "220 Ω" };
array<int>    jobRight = { 0, 2, 1 };        // The smallest resistor that doesn't burn. A: 0, B: 1, C: 2
array<string> jobAnswer = {
    "I = 12 V / 1000 Ω = 0.012 A\n      P = 12 V x 0.012 A = 0.144 W",
    "I = 9 V / 150 Ω = 0.06 A\n      P = 9 V x 0.06 A = 0.54 W",
    "I = 9 V / 220 Ω = 0.041 A\n      P = 9 V x 0.041 A = 0.37 W"
};
const int JOBS = 3;

array<double> sizeWatts = { 0.25, 0.5, 1 };
array<string> sizeName  = { "1/4 W", "1/2 W", "1 W" };

string jobText()
{
    return "Now you choose the resistor. I want the smallest one that doesn't\nburn: the big ones cost more. No meters: calculate!\n\nJob "+(job+1)+" of "+JOBS+":   "+jobVolts[job]+",  "+jobName[job]+"\n\nFirst the current, I = V / R. Then the power, P = V x I.\n\nA   1/4 W\nB   1/2 W\nC   1 W\n\nPress A, B or C, and I will turn it on.";
}

string jobResult( int size, double volts, double amps )
{
    if( volts < parseFloat( jobVolts[job] )*0.98 && !burnt )
        return "I can't measure the "+jobVolts[job]+". Is some wire missing, or have you turned\nthe dial?\n\nUse Ctrl+Z until all the wires are back, and choose again.";
    if( amps < 0.001 && !burnt )
        return "No current flows. Is some wire missing?\n\nUse Ctrl+Z until all the wires are back, and choose again.";

    if( burnt )
        return "The resistor of "+sizeName[size]+" has BURNED!\n\nIt had "+jobVolts[job]+" and "+jobName[job]+". How much current is that, in amperes?\nMultiply it by the volts: that's the power.\n\nThen choose again: A (1/4 W), B (1/2 W) or C (1 W).";

    if( size > jobRight[job] )
        return "It works: "+sizeName[size]+" doesn't burn. But a smaller one is enough here.\n\nHow much current is it, in amperes? Multiply it by the volts:\nthat's the power.\n\nThen choose again: A (1/4 W), B (1/2 W) or C (1 W).";

    jobDone = true;
    string s = "YES! "+sizeName[size]+" is the right one.\n\n      "+jobAnswer[job]+"\n\n";
    if( job < JOBS-1 ) return s+"Press Next (key N) for the next job.";
    done = true;
    return s+"Well done! But touch this resistor... it's very hot! In real life,\nchoose one that can take twice the power that you calculate.\n\nYou have finished part 1. You are ready for the exam:\nthe flashlight, in the folder Find_the_Fault.";
}

// ---- Heat ------------------------------------------------------------------------

const double HEAT_TIME = 0.6;                // Seconds. A real resistor needs much more
const double LIMIT     = 1.04;               // It burns 4 % above its power

double canTake = 0.25;                       // Watts
double heat    = 0;                          // 0: cold, 1: the most that it can take
bool   burnt   = false;
uint64 lastTime;
string lastPower;
int    lastColor = -1;

void updateHeat( double watts )
{
    uint64 now = component.circTime();
    double t = double( now-lastTime )/SECOND/HEAT_TIME;
    lastTime = now;
    if( t > 0.5 ) t = 0.5;

    if( !burnt )
    {
        heat += ( watts/canTake-heat )*t;
        if( heat > LIMIT ) burn();
    }
    int color = burnt ? 100 : int( heat*20 );   // Change the drawing only when it's necessary
    if( color == lastColor ) return;
    lastColor = color;

    string c = "#ffd000";                    // Yellow, orange, red, and black
    if( heat > 0.5 ) c = "#ff9000";
    if( heat > 0.8 ) c = "#ff3000";
    if( burnt )      c = "#202020";
    component.setPropStr( GLOW, "Color"  , c );
    component.setPropStr( GLOW, "Opacity", burnt ? "0.7" : formatFloat( heat*0.8, "", 0, 2 ) );
}

void burn()
{
    burnt = true;
    component.setPropStr( RESISTOR, "Resistance", "1000 GΩ" );
    component.setPropStr( SIZE, "Text", "BURNED" );
}

void newResistor( string ohms, double watts, string name )
{
    burnt     = false;
    heat      = 0;
    canTake   = watts;
    lastColor = -1;
    component.setPropStr( RESISTOR, "Resistance", ohms );
    component.setPropStr( SIZE, "Text", name );
}

void showPower( double watts )
{
    string s = formatFloat( watts, "", 0, 3 )+" W";
    if( s != lastPower ) component.setPropStr( POWER, "Text", s );
    lastPower = s;
}

// ---- The lesson ------------------------------------------------------------------

const int BUTTONS = 4;
array<string> pinName = { "Next", "A", "B", "C" };
array<IoPin@> pin( BUTTONS );
array<bool>   wasDown( BUTTONS );
IoPin@        currentPin;                    // 1 V = 1 A
IoPin@        voltagePin;                    // Voltage of the resistor

int    step    = -1;                         // They keep their value if you restart the simulation
int    answer  = -1;
int    job     = 0;
bool   jobDone = false;
bool   done    = false;

int    pressed = -1;                         // Button pressed
bool   testing = false;
int    chosen;                               // Resistor in the test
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

    pressed   = -1;
    testing   = false;
    starting  = true;
    lastTime  = 0;
    lastPower = "";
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
        startStep( step < 0 ? LOOK : step );
        return;                              // The meters are not ready yet
    }
    double volts = positive( voltagePin.getVoltage() ); // It doesn't matter if a meter is upside down
    double amps  = positive( currentPin.getVoltage() );
    bool wasBurnt = burnt;

    updateHeat( volts*amps );
    showPower( volts*amps );

    if( testing )                            // Ignore the buttons
    {
        pressed = -1;
        if( !burnt && component.circTime() < testTime+4*SECOND ) return;
        testing = false;
        string result = jobResult( chosen, volts, amps );
        showCovers( !jobDone );
        say( result );
        return;
    }
    if( step != CHALLENGE )
    {
        if( burnt && !wasBurnt ) showStep();
        if( burnt && volts < 0.3 )
        {
            putResistor();
            showStep();
        }
    }
    if( pressed < 0 ) return;
    int button = pressed;
    pressed = -1;

    if( button == 0 ) nextStep();
    else if( step == GUESS )
    {
        answer = button-1;
        startStep( MEASURE );
    }
    else if( step == CHALLENGE && !jobDone ) startTest( button-1 );
}

double positive( double v ) { return v < 0 ? -v : v; }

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
        say( jobText()+"\n\nFirst your answer!" );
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

void startStep( int newStep )                // Prepare the circuit for this step
{
    step = newStep;
    putResistor();
    if     ( step == LOOK )      setSource( "0 V" );
    else if( step == CHALLENGE ) setSource( "0 V" );
    else                         setSource( "10 V" );
    showStep();
}

void putResistor()
{
    if     ( step == LOOK )      newResistor( "100 Ω", 0.25, "1/4 W" );
    else if( step == CHALLENGE ) newResistor( jobOhms[job], 1, "? W" );
    else                         newResistor( "100 Ω", 2, "2 W" );
}

void setSource( string volts )
{
    component.setPropStr( SOURCE, "Running"   , "true" );
    component.setPropStr( SOURCE, "Value_Volt", volts );
}

void showStep()
{
    showCovers( step == GUESS || ( step == CHALLENGE && !jobDone ) );

    string s;
    if( step == CHALLENGE ) s = jobDone ? "You have finished this job!\n\nPress Next (key N)." : jobText();
    else                    s = text[step];
    if( step == MEASURE ) s = "Your answer is "+answerName[answer]+". Let's see!\n\n"+s;
    if( step == WHY )     s = verdict()+s;
    if( burnt )           s += BURNED;
    say( s );
}

void showCovers( bool cover )
{
    showCover( COVER_AMPS , cover, "   ?   " );
    showCover( COVER_POWER, cover, "      ?      " );
}

void showCover( int c, bool cover, string s )
{
    component.setPropStr( c, "Text"   , cover ? s : "" );
    component.setPropStr( c, "Opacity", cover ? "1" : "0" );
    component.setPropStr( c, "Border" , cover ? "1" : "0" );
}

void say( string s )
{
    component.setPropStr( TEXT, "Text", "Step "+(step+1)+" of 5: "+title[step]+"\n\n"+s );
}

void startTest( int size )
{
    chosen = size;
    newResistor( jobOhms[job], sizeWatts[size], sizeName[size] );
    setSource( jobVolts[job] );
    showCovers( true );
    say( "Let's see... I turn on the "+jobVolts[job]+", with a resistor of "+sizeName[size]+"." );
    testTime = component.circTime();
    testing  = true;
}
