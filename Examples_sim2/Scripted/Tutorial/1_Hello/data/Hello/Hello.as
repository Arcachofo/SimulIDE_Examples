/*
  Lesson 1: Hello script

  This component says hello and blinks an LED.
*/

IoPin@ outPin = component.getPin("Out");     // A pin of this component

const uint64 SECOND = 1000000000000;         // SimulIDE counts time in picoseconds!

bool on;

void reset()                                 // Called when the simulation starts
{
    component.showValue("Hello!");           // Text next to the component

    outPin.setPinMode( 3 );                  // 1: input, 3: output
    on = false;
    outPin.setOutState( on );

    component.addEvent( SECOND/2 );          // Call runEvent() after half a second
}

void runEvent()                              // The time is over
{
    on = !on;
    outPin.setOutState( on );

    component.addEvent( SECOND/2 );          // And again...
}
