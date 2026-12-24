/*
  Find the fault!

  This script breaks one part of the circuit, and you have to find it.
  The fault is real: the script changes a property of the part,
  so all the voltages are the ones that you would measure in a real circuit.

  Do you want to create your own faults? Add them in createFaults().
*/

// ---- Linked components: same order as the buttons. The last one is the text ------

array<string> partName = { "F1", "D1", "D2", "D3", "D4", "C1", "U1", "R1", "the LED", "the load" };
const int PARTS = 10;
const int TEXT  = 10;

// ---- Faults ----------------------------------------------------------------------

array<int>    part;                          // Which part is broken: 0 to 9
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
    addFault( 0, "Resistance", "0.1 Ω", "1000000000 Ω",
              "There is almost nothing at RAW. Follow the voltage\nfrom the transformer.",
              "F1 has blown: the 9 V AC leave the transformer,\nbut they don't arrive to the diodes." );

    addFault( 1, "Resistance", "0.05 Ω", "1000000000 Ω",
              "One half of the waves is missing: a diode is open.\nDoes one AC wave go far below 0 V? It's D3 (AC A) or D4 (AC B).\nIf not, it's D1 (AC A) or D2 (AC B): look at the top of the waves,\nthe bad side is round and the good side has a small step.",
              "D1 is open: AC A can't push its current to RAW,\nso one half of the wave is lost." );

    addFault( 2, "Resistance", "0.05 Ω", "1000000000 Ω",
              "One half of the waves is missing: a diode is open.\nDoes one AC wave go far below 0 V? It's D3 (AC A) or D4 (AC B).\nIf not, it's D1 (AC A) or D2 (AC B): look at the top of the waves,\nthe bad side is round and the good side has a small step.",
              "D2 is open: AC B can't push its current to RAW,\nso one half of the wave is lost." );

    addFault( 3, "Resistance", "0.05 Ω", "1000000000 Ω",
              "One half of the waves is missing: a diode is open.\nDoes one AC wave go far below 0 V? It's D3 (AC A) or D4 (AC B).\nIf not, it's D1 (AC A) or D2 (AC B): look at the top of the waves,\nthe bad side is round and the good side has a small step.",
              "D3 is open: the current can't return to AC A,\nso one half of the wave is lost." );

    addFault( 4, "Resistance", "0.05 Ω", "1000000000 Ω",
              "One half of the waves is missing: a diode is open.\nDoes one AC wave go far below 0 V? It's D3 (AC A) or D4 (AC B).\nIf not, it's D1 (AC A) or D2 (AC B): look at the top of the waves,\nthe bad side is round and the good side has a small step.",
              "D4 is open: the current can't return to AC B,\nso one half of the wave is lost." );

    addFault( 5, "Capacitance", "1000 µF", "0.000001 µF",
              "Look at RAW: does it go down to almost 0 V between two waves?",
              "C1 is open: nothing keeps the voltage between two waves." );

    addFault( 5, "Capacitance", "1000 µF", "100 µF",
              "How much ripple is there at RAW? Is it still 100 Hz?",
              "C1 is dry: it has lost most of its capacitance. It's the most\ncommon fault in old equipment!" );

    addFault( 6, "Voltage", "5 V", "100 V",
              "Compare RAW and OUT.",
              "U1 is shorted: it doesn't regulate, and OUT follows RAW.\nDangerous: this can burn everything after it!" );

    addFault( 6, "Voltage", "5 V", "0 V",
              "OUT is 0 V. Look at the ripple at RAW: is there much current,\nor no current?",
              "U1 is dead: there is a good voltage at its input,\nand nothing at its output. RAW has almost no\nripple, because nobody takes current." );

    addFault( 7, "Resistance", "330 Ω", "1000000000 Ω",
              "OUT is good. Measure both sides of the LED.",
              "R1 is open: the 5 V don't arrive to the LED." );

    addFault( 7, "Resistance", "330 Ω", "10 Ω",
              "OUT is good. How much voltage should R1 have?",
              "R1 is shorted: nothing limits the current,\nand the LED gets too much." );

    addFault( 8, "Threshold", "2 V", "100 V",
              "OUT is good. Measure both sides of the LED.",
              "The LED is open: the 5 V arrive to it,\nbut no current goes through." );

    addFault( 9, "Resistance", "33 Ω", "0.1 Ω",
              "OUT is almost 0 V. But look at the ripple at RAW: is there\nmuch current, or no current? Who takes it?",
              "The load is shorted: it takes all the current, and U1\nlimits it to 0.5 A to protect itself. U1 was fine! Many\npeople change the regulator, and the new one\n\"doesn't work\" either." );
}

// ---- Game ------------------------------------------------------------------------

array<IoPin@> pin( PARTS+1 );                // 10 parts + New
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
        say( "This power supply works well.\n\nWrite down the voltages at AC A, AC B, RAW and OUT,\nand look at their waves (press Expand to see more).\n\nThen press New fault (key N)." );
    }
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
    say( "Something is broken!\n\nLook at the LED and the oscilloscope, and measure\nwith the probe. Which part is it? Keys 1 to 9, and 0." );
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
    else             s += "\n\nThink: where is the first voltage that is wrong?";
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
