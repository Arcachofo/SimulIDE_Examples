/*
  Find the fault!

  This script breaks one part of the circuit, and you have to find it.
  The fault is real: the script changes a property of the part,
  so all the voltages are the ones that you would measure in a real circuit.

  Do you want to create your own faults? Add them in createFaults().
*/

// ---- Linked components: first the parts, in the same order as the buttons ---------

array<string> partName = { "the bell chip", "the cable", "R1", "C1", "C2", "the speaker" };
const int PARTS = 6;
const int CHIP  = 0;
const int DOOR  = 6;
const int KNOB  = 7;
const int TEXT  = 8;

// ---- Faults ----------------------------------------------------------------------

array<int>    part;                          // Which part is broken: 0 to 5
array<string> property;                      // Which property changes
array<string> good;                          // Value when the part works
array<string> bad;                           // Value when it is broken
array<string> hint;                          // Shown after 2 mistakes
array<string> answer;                        // Shown when the fault is found

void addFault( int p, string prop, string goodVal, string badVal, string h, string a )
{
    part.insertLast( p );
    property.insertLast( prop );
    good.insertLast( goodVal );
    bad.insertLast( badVal );
    hint.insertLast( h );
    answer.insertLast( a );
}

void createFaults()
{
    addFault( 0, "Semi_Ampli", "2.5 V", "0 V",
              "Point A has 2.5 V. But does it move?",
              "The bell chip is stuck: its output is always at 2.5 V.\nThat is DC, and DC makes no sound." );

    addFault( 0, "Semi_Ampli", "2.5 V", "0.25 V",
              "How many volts are there between the top and the bottom\nof the wave at point A?",
              "The bell chip is weak: its wave has only 0.5 V,\nand not 5 V. All the other parts do their job." );

    addFault( 1, "Resistance", "0.01 Ω", "1000000000000 Ω",
              "Which waves arrive to the house? Compare A and B.",
              "The cable is broken: the wave is good at point A,\nbut it doesn't arrive to point B." );

    addFault( 1, "Resistance", "0.01 Ω", "10000 Ω",
              "Compare A and B: a cable shouldn't change anything.",
              "The cable is rusty: now it is a resistor of 10 kΩ.\nWith C1 it makes a filter that is too strong,\nand almost nothing arrives." );

    addFault( 2, "Resistance", "1000 Ω", "1000000000000 Ω",
              "Point B is good. What is there at point C?",
              "R1 is open: the wave is good at point B,\nbut nothing passes to point C." );

    addFault( 3, "Capacitance", "330 nF", "1 pF",
              "The door opens, but listen! And look at the corners\nof the wave at point C.",
              "C1 is open: without it there is no filter. The corners\nare hard again, and the sound isn't sweet any more." );

    addFault( 4, "Capacitance", "1 µF", "1 pF",
              "Point C is good. What is there at point D?",
              "C2 is open: the wave is good at point C,\nbut nothing passes to the speaker." );

    addFault( 4, "Capacitance", "1 µF", "10 nF",
              "Point C is good. Which part changes the wave\nbetween C and D?",
              "Somebody put 10 nF instead of 1 µF in C2.\nIt is too small: these notes are too slow for it,\nand they don't pass." );

    addFault( 5, "Impedance", "10000 Ω", "0.1 Ω",
              "Point D is always at 0 V. But look at point C too:\nis its wave as big as before?",
              "The speaker is shorted: it takes all the current, and point D\nstays at 0 V. It also makes the wave at point C smaller.\nWith C2 open, point C would be good." );
}

// ---- Game ------------------------------------------------------------------------

array<IoPin@> pin( PARTS+1 );                // 6 parts + New
array<bool>   wasDown( PARTS+1 );

array<int> order;                            // Faults in random order
int  next;                                   // Position in the list above
int  fault   = -1;                           // Present fault, -1: everything works
int  pressed = -1;                           // Button pressed
int  found;
int  mistakes;
int  tries;                                  // Mistakes in this fault
bool starting;
uint seed;

int random( int n )                          // 0 to n-1
{
    seed = seed*1103515245+12345;
    return int( ( ( seed>>16 ) & 0x7FFF ) % uint( n ) );
}

void reset()
{
    if( part.length() == 0 ) createFaults();

    for( int i=0; i<=PARTS; i++ )
    {
        @pin[i] = component.getPin( i<PARTS ? "P"+(i+1) : "New" );
        pin[i].setPinMode( 1 );              // Input
        pin[i].changeCallBack( element, true );
        wasDown[i] = false;
    }
    fault    = -1;
    pressed  = -1;
    found    = 0;
    mistakes = 0;
    next     = int( part.length() );         // List finished: create a new one
    starting = true;

    @soundPin = component.getPin( "Sound" );
    soundPin.setPinMode( 1 );
    sum     = 0;
    samples = 0;
    note    = 0;
    component.addEvent( SAMPLE );
}

void voltChanged()                           // Some button changed. Which one?
{
    for( int i=0; i<=PARTS; i++ )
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
        repair();
        say( "This bell works well.\n\nPress the door button (key S), and look at the oscilloscope:\nhow is the wave at points A, B, C and D? How big is it?\nWrite it down. You will need it!\n\nThen press New fault (key N)." );
    }
    dingDong();
    moveDoor();

    if( pressed < 0 ) return;
    int button = pressed;
    pressed = -1;

    if     ( button == PARTS ) newFault();
    else if( fault < 0 )       say( "Everything works now.\n\nPress New fault (key N)." );
    else                       check( button );
}

void newFault()
{
    if( fault >= 0 )
    {
        say( "Not yet! First find this one.\n\n"+hint[fault] );
        return;
    }
    if( next >= int( part.length() ) ) shuffle();
    fault = order[next];
    next++;
    tries = 0;
    component.setPropStr( part[fault], property[fault], bad[fault] );
    say( "Something is broken!\n\nFirst listen, and look at the door. Then look at the waves,\nfrom A to D. Which part is it? Keys 1 to 6." );
}

void check( int button )
{
    if( button == part[fault] )
    {
        found++;
        say( "YES! "+answer[fault]+"\n\nI have repaired it. Another one? Key N." );
        repair();
        fault = -1;
        return;
    }
    mistakes++;
    tries++;
    string s = "No, "+partName[button]+" is fine.";
    if( tries >= 2 ) s += "\n\nHint: "+hint[fault];
    else             s += "\n\nThink: where is the first wave that is wrong?";
    say( s );
}

void repair()
{
    for( uint i=0; i<part.length(); i++ ) component.setPropStr( part[i], property[i], good[i] );
}

void shuffle()                               // The time when you press the button makes it random
{
    seed = uint( component.circTime()/1000000 );
    int last = order.length() > 0 ? order[order.length()-1] : -1;

    order.resize( part.length() );
    for( uint i=0; i<order.length(); i++ ) order[i] = int( i );
    for( int i=int( order.length() )-1; i>0; i-- )
    {
        int j = random( i+1 );
        int o = order[i];
        order[i] = order[j];
        order[j] = o;
    }
    if( order[0] == last )                   // Don't repeat the last fault
    {
        order[0] = order[1];
        order[1] = last;
    }
    next = 0;
}

void say( string s )
{
    component.setPropStr( TEXT, "Text", s+"\n\nFound: "+found+"     Mistakes: "+mistakes );
}

// ---- Bell and door ----------------------------------------------------------------

const uint64 SAMPLE = 100000000;             // 100 us
const uint64 NOTE   = 500000000000;          // Half a second for each note
const double LOUD   = 1.0;                   // Volts: somebody hears the bell

const int DOOR_X = -56, DOOR_Y = 192;        // Center of the closed door
const int DOOR_W = 100;

IoPin@ soundPin;                             // Voltage at the speaker
double sum;                                  // The average volume since the last updateStep()
int    samples;
int    note;                                 // 0: ding, 1: dong
int    open = 0;                             // Door: 0 = closed, 10 = open
int    drawn = -1;

void runEvent()                              // Measure the speaker
{
    component.addEvent( SAMPLE );
    double v = soundPin.getVoltage();
    sum += v < 0 ? -v : v;
    samples++;
}

void dingDong()
{
    int n = int( ( component.circTime()/NOTE )%2 );
    if( n == note ) return;
    note = n;
    component.setPropStr( CHIP, "Freq", note == 0 ? "500 Hz" : "400 Hz" );
}

void moveDoor()                              // It opens if the speaker really sounds
{
    if( samples < 100 ) return;              // 10 ms: some waves
    bool loud = sum/samples > LOUD;
    sum     = 0;
    samples = 0;

    if( loud  && open < 10 ) open++;
    if( !loud && open > 0  ) open--;
    if( open == drawn ) return;
    drawn = open;

    int w = DOOR_W-open*8;                   // The left side stays in its place
    int x = DOOR_X-( DOOR_W-w )/2;
    component.setPropStr( DOOR, "H_size", w+" _px" );
    component.setPropStr( DOOR, "Pos", x+","+DOOR_Y );
    component.setPropStr( KNOB, "Pos", ( DOOR_X-DOOR_W/2+w-( open < 8 ? 14 : 10 ) )+",200" );
}
