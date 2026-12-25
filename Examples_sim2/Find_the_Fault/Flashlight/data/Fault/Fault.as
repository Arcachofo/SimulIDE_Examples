/*
  Find the fault!

  This script breaks one part of the circuit, and you have to find it.
  The fault is real: the script changes a property of the part,
  so all the voltages are the ones that you would measure in a real circuit.

  Do you want to create your own faults? Add them in createFaults().
*/

// ---- Linked components: same order as the buttons. The last one is the text ------

array<string> partName = { "the battery", "the spring", "R1", "LED1", "R2", "LED2" };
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
    addFault( 0, "Voltage", "6 V", "1 V",
              "How many volts does the battery give?",
              "The battery is empty: it gives only 1 V,\nand each LED needs 2 V." );

    addFault( 0, "Resistance", "0.001 Ω", "200 Ω",
              "Measure the + of the battery with the switch open,\nand then closed. And point D.",
              "The battery is old: it still gives 6 V when nobody uses it,\nbut the LEDs are a load, and its voltage goes down.\nAlways test a battery with a load!" );

    addFault( 1, "Resistance", "0.01 Ω", "1000000000000 Ω",
              "Which voltage should there be at point D?",
              "The spring doesn't touch the battery: the loop is open.\nThe + arrives everywhere, but the current can't go back,\nso even point D has voltage." );

    addFault( 1, "Resistance", "0.01 Ω", "200 Ω",
              "Measure the + of the battery with the switch open,\nand then closed. And point D.",
              "The spring is rusty: now it is a resistor. It takes some volts,\nand you can see them at point D, which should be at 0 V.\nIn a real flashlight, just clean it!" );

    addFault( 2, "Resistance", "200 Ω", "1000000000000 Ω",
              "LED2 works, so the battery and the spring are fine.\nIs there voltage at point B?",
              "R1 is open: there are 6 V at point A,\nbut they don't arrive to point B." );

    addFault( 2, "Resistance", "200 Ω", "0.1 Ω",
              "How many volts should R1 take? Measure points A and B.",
              "R1 is shorted: nothing limits the current,\nand LED1 gets too much. It would burn!" );

    addFault( 3, "Threshold", "2 V", "100 V",
              "LED2 works, so the battery and the spring are fine.\nIs there voltage at point B?",
              "LED1 is open: the 6 V arrive to point B,\nbut no current goes through the LED." );

    addFault( 4, "Resistance", "200 Ω", "1000000000000 Ω",
              "LED1 works, so the battery and the spring are fine.\nIs there voltage at point C?",
              "R2 is open: there are 6 V at point A,\nbut they don't arrive to point C." );

    addFault( 4, "Resistance", "200 Ω", "2000 Ω",
              "LED1 has 20 mA. How much is left for LED2?\nUse the ammeter, and Ohm's law.",
              "Somebody put 2 kΩ instead of 200 Ω in R2: LED2 gets\n4 V / 2000 Ω = 2 mA, ten times less than LED1." );

    addFault( 5, "Threshold", "2 V", "100 V",
              "LED1 works, so the battery and the spring are fine.\nIs there voltage at point C?",
              "LED2 is open: the 6 V arrive to point C,\nbut no current goes through the LED." );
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
        say( "This flashlight works well.\n\nClose the switch (key S). Measure points A, B, C and D\nwith the probe, look at the ammeter, and write\neverything down. You will need it!\n\nThen press New fault (key N)." );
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
    say( "Something is broken!\n\nFirst look at the LEDs, then measure, with the switch\nopen and closed. Which part is it? Keys 1 to 6." );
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
    else             s += "\n\nThink: one LED, or both? Which voltage is wrong?";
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
