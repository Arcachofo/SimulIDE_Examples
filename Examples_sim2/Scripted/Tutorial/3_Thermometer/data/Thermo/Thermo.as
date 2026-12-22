/*
  Lesson 3: Thermometer

  A temperature sensor made by us: 0.1 Volts for each degree.
  It also turns on a fan when it is hotter than the limit.
*/

IoPin@ limitPin = component.getPin("Limit");
IoPin@ outPin   = component.getPin("Out");
IoPin@ fanPin   = component.getPin("Fan");

double temperature = 25;

// The property Temperature (see Thermo.mcu) uses these 2 functions

double getTemperature()
{
    return temperature;
}

void setTemperature( double t )
{
    temperature = t;
}

void reset()
{
    limitPin.setPinMode( 1 );                // Input
    outPin.setPinMode( 3 );                  // Output
    fanPin.setPinMode( 3 );
}

void updateStep()                            // Called 20 times per second
{
    outPin.setVoltage( temperature/10 );     // Any voltage

    double limit = limitPin.getVoltage()*10; // In degrees
    fanPin.setOutState( temperature > limit ); // Only high or low

    component.showValue( ""+int( temperature+0.5 )+" ºC, limit "+int( limit+0.5 ) );
}
