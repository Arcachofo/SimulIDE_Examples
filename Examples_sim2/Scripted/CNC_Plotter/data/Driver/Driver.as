/*
  Stepper motor driver, like the A4988 in half step mode.

  Each pulse in STEP moves the motor half a step, DIR is the direction.
  EN low: motor powered.
*/

IoPin@ stepPin = component.getPin("STEP");
IoPin@ dirPin  = component.getPin("DIR");
IoPin@ enPin   = component.getPin("EN");
IoPin@ a1Pin   = component.getPin("A1");
IoPin@ a2Pin   = component.getPin("A2");
IoPin@ b1Pin   = component.getPin("B1");
IoPin@ b2Pin   = component.getPin("B2");

// Current in the 2 coils: 8 half steps
const array<int> COIL_A = { 1, 1, 0,-1,-1,-1, 0, 1 };
const array<int> COIL_B = { 0, 1, 1, 1, 0,-1,-1,-1 };

int  phase;
bool lastStep;

void reset()
{
    stepPin.setPinMode( 1 );                 // Input
    dirPin.setPinMode( 1 );
    enPin.setPinMode( 1 );

    a1Pin.setPinMode( 3 );                   // Output
    a2Pin.setPinMode( 3 );
    b1Pin.setPinMode( 3 );
    b2Pin.setPinMode( 3 );
    a1Pin.setOutHighV( 12 );                 // Motor supply
    a2Pin.setOutHighV( 12 );
    b1Pin.setOutHighV( 12 );
    b2Pin.setOutHighV( 12 );

    stepPin.changeCallBack( element, true );
    enPin.changeCallBack( element, true );

    phase    = 0;
    lastStep = false;
    setCoils();
}

void voltChanged()                           // STEP or EN changed
{
    bool step = stepPin.getInpState();

    if( step && !lastStep )
    {
        if( dirPin.getInpState() ) phase = (phase+1) & 7;
        else                       phase = (phase+7) & 7;
    }
    lastStep = step;
    setCoils();
}

void setCoils()
{
    bool on = enPin.getInpState();           // The pin is inverted in the package: 0 V is true
    a1Pin.setOutState( on && COIL_A[phase] > 0 );
    a2Pin.setOutState( on && COIL_A[phase] < 0 );
    b1Pin.setOutState( on && COIL_B[phase] > 0 );
    b2Pin.setOutState( on && COIL_B[phase] < 0 );
}
