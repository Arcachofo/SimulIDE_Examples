# Lesson 3: Thermometer

Open `thermometer.sim2` and start the simulation. Double click on the component and change its **Temperature**: the voltmeter changes too. If it is hotter than the limit, the fan turns on. Move the slider to change the limit.

You have made a sensor similar to a real one, the LM35.

## How it works

### Voltages

Until now the pins were only high or low. But they can have any voltage:

```cpp
outPin.setVoltage( temperature/10 );         // Write: 25 degrees are 2.5 V
double limit = limitPin.getVoltage()*10;     // Read:   3 V are 30 degrees
```

We do it in `updateStep()`, that is called 20 times per second. For slow things like temperature, it is the easiest way.

### Your own properties

The property Temperature is defined in `Thermo.mcu`:

```xml
<property name="Temperature" type="double" unit="_ºC" />
```

And SimulIDE looks for 2 functions with that name in the script:

```cpp
double getTemperature()                      // To show it
void   setTemperature( double t )            // When you change it
```

The value is saved with the circuit. You can have as many properties as you want.

## Challenges

1. Make a sensor with 0.05 V for each degree. What is the highest temperature with 5 V?
2. If the temperature is very close to the limit, a real fan would turn on and off all the time. Make it stop only when it is 3 degrees colder than the limit.
3. Add a property to choose those degrees.
4. Without solution: make the temperature go down slowly when the fan is on.

## Solutions

### 1

Use `temperature/20`. With 5 V, it is 100 degrees. The limit has to change too: `limitPin.getVoltage()*20`.

### 2

This is called *hysteresis*, and all thermostats have it. The fan needs to remember if it is on:

```cpp
bool   fan    = false;
double margin = 3;

void updateStep()
{
    outPin.setVoltage( temperature/10 );

    double limit = limitPin.getVoltage()*10;
    if( temperature > limit        ) fan = true;
    if( temperature < limit-margin ) fan = false;
    fanPin.setOutState( fan );

    component.showValue( ""+int( temperature+0.5 )+" ºC, limit "+int( limit+0.5 ) );
}
```

### 3

In `Thermo.mcu`, below the other property:

```xml
<property name="Margin" type="double" unit="_ºC" />
```

And in the script of solution 2, add:

```cpp
double getMargin()
{
    return margin;
}

void setMargin( double m )
{
    margin = m;
}
```

The properties are created with the component, so this time Upload is not enough: open the circuit again.

---

Next: [Lesson 4, Water tank](../4_Water_Tank/README.md)
