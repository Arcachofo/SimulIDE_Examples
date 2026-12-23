/*
  Find the fault!

  This script breaks one part of the circuit, and you have to find it.
  The fault is real: the script changes a property of the part,
  so all the voltages are the ones that you would measure in a real circuit.

  Do you want to create your own faults? Add them in createFaults().
*/

// ---- Linked components: same order as the buttons. The last one is the text ------

array<string> partName = { "C1", "R1", "R2", "Q1", "R3", "R4", "R5", "C2", "C3" };
const int PARTS = 9;
const int TEXT  = 9;

// ---- Faults ----------------------------------------------------------------------

array<int>    part;                          // Which part is broken: 0 to 8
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
    addFault( 0, "Capacitance", "1 µF", "0.000001 µF",
              "Compare the signal at both sides of C1.",
              "C1 is open: all the DC voltages are right,\nbut the signal doesn't arrive to the base." );

    addFault( 1, "Resistance", "47000 Ω", "1000000000 Ω",
              "Where does the base get its voltage from?",
              "R1 is open: the base has no voltage,\nso Q1 is always off." );

    addFault( 1, "Resistance", "47000 Ω", "100000 Ω",
              "Does it sound clean? Then measure the base.",
              "R1 has a much higher value than it should: the base\nvoltage is too low, and Q1 cuts part of the signal." );

    addFault( 2, "Resistance", "10000 Ω", "1000000000 Ω",
              "Is the voltage at the base too high or too low?",
              "R2 is open: nothing holds the base down, so Q1\nis always fully on, and it can't amplify." );

    addFault( 3, "Vcrit", "0.6 V", "15 V",
              "How much voltage is there between base and emitter?",
              "The base of Q1 is open: its voltage is right,\nbut no current goes through Q1." );

    addFault( 4, "Resistance", "2200 Ω", "1000000000 Ω",
              "Follow the 9 V from the top to the collector.",
              "R3 is open: the 9 V don't arrive to the collector." );

    addFault( 4, "Resistance", "2200 Ω", "1 Ω",
              "How much voltage should there be across R3?",
              "R3 is shorted: the collector is always at 9 V,\nso the signal can't appear there." );

    addFault( 5, "Resistance", "470 Ω", "1000000000 Ω",
              "Where does the current of Q1 go to?",
              "R4 is open: the current of Q1 can't get to ground." );

    addFault( 6, "Resistance", "47 Ω", "1000000000 Ω",
              "The sound is weak. With the tone on, look at the\nvoltage between R5 and C2: is it still, or does it move?",
              "R5 is open. The voltage between R5 and C2 is still, so C2\nworks, but without R5 it can't help Q1 to amplify." );

    addFault( 6, "Resistance", "47 Ω", "1 Ω",
              "All the DC voltages are right, but... how does it sound?",
              "R5 is shorted: Q1 amplifies too much,\nand the sound is distorted." );

    addFault( 7, "Capacitance", "100 µF", "0.000001 µF",
              "The sound is weak. With the tone on, look at the\nvoltage between R5 and C2: is it still, or does it move?",
              "C2 is open: the voltage between R5 and C2 moves with\nthe tone. A good C2 holds it still, and Q1 amplifies more." );

    addFault( 8, "Capacitance", "10 µF", "0.000001 µF",
              "Follow the signal: where do you see it for the last time?",
              "C3 is open: the collector has a good signal,\nbut it doesn't arrive to the headphones." );
}

// ---- Game ------------------------------------------------------------------------

array<IoPin@> pin( PARTS+1 );                // 9 parts + New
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
        say( "This amplifier works well.\n\nWrite down the DC voltages (tone off), and look at the\nsignals (tone on). You will need them!\n\nThen press New fault (key N)." );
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
    say( "Something is broken!\n\nListen, look at the oscilloscope, and measure\nwith the probe. Which part is it? Keys 1 to 9." );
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
