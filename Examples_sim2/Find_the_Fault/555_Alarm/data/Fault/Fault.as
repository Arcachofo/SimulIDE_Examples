/*
  Find the fault!

  This script breaks one part of the circuit, and you have to find it.
  The fault is real: the script changes a property of the part,
  so all the voltages are the ones that you would measure in a real circuit.

  Do you want to create your own faults? Add them in createFaults().
*/

// ---- Linked components: same order as the buttons. The last one is the text ------

array<string> partName = { "R1", "R2", "C1", "R3", "the LED", "R4", "R5", "C2", "C3", "R6" };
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
    addFault( 0, "Resistance", "10 kΩ", "1000000000 Ω",
              "The LED and the tone never change, and C1 doesn't charge.\nMeasure between R1 and R2, and compare it with C1.",
              "R1 is open: the 9 V don't arrive to the point between\nR1 and R2. C1 can't charge, so OUT 1 stays high forever." );

    addFault( 0, "Resistance", "10 kΩ", "330 kΩ",
              "Look at the times of OUT 1. High: C1 charges through R1 and R2.\nLow: it discharges only through R2. Which time is wrong?",
              "R1 has 330 kΩ. C1 charges very slowly, but it discharges\nas always: only the time high is wrong." );

    addFault( 1, "Resistance", "68 kΩ", "1000000000000 Ω",
              "The LED and the tone never change, and C1 doesn't charge.\nMeasure between R1 and R2, and compare it with C1.",
              "R2 is open: C1 can't charge or discharge. Its voltage\nis frozen, and the 555 waits forever." );

    addFault( 1, "Resistance", "68 kΩ", "330 kΩ",
              "Look at the times of OUT 1. High: C1 charges through R1 and R2.\nLow: it discharges only through R2. Which time is wrong?",
              "R2 has 330 kΩ. C1 charges and discharges through it:\nboth times are longer, and almost equal." );

    addFault( 2, "Capacitance", "10 µF", "1 µF",
              "How fast does it blink? Both times of OUT 1 are wrong,\nand in the same proportion.",
              "C1 is dry: it has only 1 µF. With 10 times less capacitance,\nit blinks 10 times faster." );

    addFault( 3, "Resistance", "470 Ω", "1000000000 Ω",
              "The sound is good, so OUT 1 is good.\nMeasure both sides of the LED when it should be on.",
              "R3 is open: the voltage of OUT 1 doesn't arrive to the LED." );

    addFault( 4, "Threshold", "2 V", "100 V",
              "The sound is good, so OUT 1 is good.\nMeasure both sides of the LED when it should be on.",
              "The LED is open: the voltage arrives to it,\nbut no current goes through." );

    addFault( 5, "Resistance", "10 kΩ", "1000000000 Ω",
              "The LED is good, but OUT 2 has no tone: C2 doesn't charge.\nMeasure between R4 and R5 while the LED is on.",
              "R4 is open: the 9 V don't arrive to the point between\nR4 and R5. C2 can't charge, so there is no tone." );

    addFault( 5, "Resistance", "10 kΩ", "330 kΩ",
              "Look at the times of OUT 2. High: C2 charges through R4 and R5.\nLow: it discharges only through R5. Which time is wrong?",
              "R4 has 330 kΩ. C2 charges slowly, but it discharges\nas always: only the time high is wrong, and the tone is lower." );

    addFault( 6, "Resistance", "68 kΩ", "1000000000000 Ω",
              "The LED is good, but OUT 2 has no tone: C2 doesn't charge.\nMeasure between R4 and R5 while the LED is on.",
              "R5 is open: C2 can't charge or discharge. Its voltage\nis frozen, and the second 555 waits forever." );

    addFault( 6, "Resistance", "68 kΩ", "330 kΩ",
              "Look at the times of OUT 2. High: C2 charges through R4 and R5.\nLow: it discharges only through R5. Which time is wrong?",
              "R5 has 330 kΩ. C2 charges and discharges through it:\nboth times are longer, and the tone is lower." );

    addFault( 7, "Capacitance", "10 nF", "2.2 nF",
              "The tone is too high. Both times of OUT 2 are wrong,\nand in the same proportion.",
              "C2 is cracked: it has only 2.2 nF. With less capacitance\nboth times are shorter, and the tone is higher." );

    addFault( 8, "Capacitance", "47 µF", "0.000001 µF",
              "OUT 2 is good. Follow the tone to the speaker:\nwhere is it lost?",
              "C3 is open: the tone is good at OUT 2,\nbut it doesn't arrive to AC." );

    addFault( 8, "Capacitance", "47 µF", "0.47 µF",
              "OUT 2 is good. Compare its shape with SPK.",
              "C3 is dry: it has only 0.47 µF. The voltage at the speaker\nfalls too soon, and each wave is only a short peak." );

    addFault( 9, "Resistance", "47 Ω", "1000000000 Ω",
              "OUT 2 is good. Follow the tone to the speaker:\nwhere is it lost?",
              "R6 is open: the tone is good at AC,\nbut it doesn't arrive to the speaker." );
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
        say( "This alarm works well.\n\nListen to it, and look at the times of OUT 1 and OUT 2\nin the Oscilloscopes (press Expand to see more).\n\nThen press New fault (key N)." );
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
    say( "Something is broken!\n\nLook at the LED, listen to the tone and measure\nthe times. Which part is it? Keys 1 to 9, and 0." );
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
    else             s += "\n\nThink: is the LED good? Is the tone good?\nWhich half of the circuit is wrong?";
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
