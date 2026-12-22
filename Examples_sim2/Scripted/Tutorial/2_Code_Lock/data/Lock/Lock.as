/*
  Lesson 2: Code lock

  Press the 3 keys in the right order to open the lock.
*/

IoPin@ key1Pin  = component.getPin("K1");
IoPin@ key2Pin  = component.getPin("K2");
IoPin@ key3Pin  = component.getPin("K3");
IoPin@ openPin  = component.getPin("Open");
IoPin@ wrongPin = component.getPin("Wrong");

const uint64 SECOND = 1000000000000;         // Picoseconds

array<int>  code    = { 2, 1, 3 };           // The secret code!
array<bool> wasDown = { false, false, false };

int  count;                                  // Keys pressed until now
bool mistake;

void reset()
{
    key1Pin.setPinMode( 1 );                 // Input
    key2Pin.setPinMode( 1 );
    key3Pin.setPinMode( 1 );
    openPin.setPinMode( 3 );                 // Output
    wrongPin.setPinMode( 3 );

    key1Pin.changeCallBack( element, true ); // Call voltChanged() when this pin changes
    key2Pin.changeCallBack( element, true );
    key3Pin.changeCallBack( element, true );

    startAgain();
}

void voltChanged()                           // Some key changed. Which one?
{
    checkKey( key1Pin, 1 );
    checkKey( key2Pin, 2 );
    checkKey( key3Pin, 3 );
}

void checkKey( IoPin@ pin, int key )
{
    bool down    = pin.getInpState();
    bool pressed = down && !wasDown[key-1];  // It is down now, but it wasn't before
    wasDown[key-1] = down;

    if( pressed ) keyPressed( key );
}

void keyPressed( int key )
{
    if( count == 3 ) return;                 // Showing the result: wait

    if( key != code[count] ) mistake = true;
    count++;

    if( count < 3 )
    {
        component.showValue( count == 1 ? "*" : "* *" );
        return;
    }
    openPin.setOutState( !mistake );
    wrongPin.setOutState( mistake );
    component.showValue( mistake ? "Wrong!" : "Open!" );
    component.addEvent( SECOND*2 );
}

void runEvent()
{
    startAgain();
}

void startAgain()
{
    count   = 0;
    mistake = false;
    openPin.setOutState( false );
    wrongPin.setOutState( false );
    component.showValue("Code?");
}
