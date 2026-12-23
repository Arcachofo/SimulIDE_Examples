/*
  Find the fault!

  This script breaks one part of the circuit, and you have to find it.
  The fault is real: the script changes a property of the part,
  so all the voltages are the ones that you would measure in a real circuit.

  Do you want to create your own faults? Add them in createFaults().
*/

// ---- Linked components: same order as the buttons. The last one is the text ------

array<string> partName = { "R1", "the LDR", "R2", "Q1", "R3", "the LED" };
const int PARTS = 6;
const int TEXT  = 6;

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
    addFault( 0, "Resistance", "22000 Ω", "1000000000 Ω",
              "Point A must change with the light. Does it?",
              "R1 is open: no current comes from the 9 V,\nso point A is always at exactly 0 V." );

    addFault( 0, "Resistance", "22000 Ω", "1 Ω",
              "How much voltage is there across R1?",
              "R1 is shorted: point A is always at 9 V,\nand the LDR can't pull it down." );

    addFault( 1, "Gamma", "0.8582", "0",
              "Turn the light up and down, and look at point A.",
              "The LDR doesn't react to the light: point A\nalways has the voltage of the night." );

    addFault( 1, "R1", "127410 Ω", "1000 Ω",
              "Is point A at exactly 0 V in the dark? Look well!",
              "The LDR is almost shorted: point A stays low in the dark,\nbut not at exactly 0 V, because R1 still gives current." );

    addFault( 2, "Resistance", "10000 Ω", "1000000000 Ω",
              "Measure both sides of R2.",
              "R2 is open: there is a lot of voltage at point A,\nbut almost nothing arrives to the base of Q1." );

    addFault( 3, "Gain", "200", "1",
              "Is the LED completely off in the dark? Look well!",
              "Q1 is worn out: current goes into its base, but it doesn't\namplify it, so the LED gets almost nothing." );

    addFault( 3, "Vcrit", "0.6 V", "15 V",
              "A base that works never goes much above 0.6 V.",
              "The base of Q1 is open: no current goes into it,\nso its voltage is the same as point A." );

    addFault( 4, "Resistance", "330 Ω", "1000000000 Ω",
              "Follow the 9 V from the top to the LED.",
              "R3 is open: there are 9 V above it,\nbut they don't arrive to the LED." );

    addFault( 4, "Resistance", "330 Ω", "1 Ω",
              "How much voltage should there be across R3?",
              "R3 is shorted: nothing limits the current,\nand the LED gets too much." );

    addFault( 5, "Threshold", "2 V", "100 V",
              "Which part has 9 V on one side, and nothing on the other?",
              "The LED is open: the 9 V arrive to it,\nbut they don't get through." );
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
        say( "This night light works well.\n\nMeasure it with light and in the dark, and write down\nthe voltages. You will need them!\n\nThen press New fault (key N)." );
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
    say( "Something is broken!\n\nTest it with light and in the dark, and measure\nwith the probe. Which part is it? Keys 1 to 6." );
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
