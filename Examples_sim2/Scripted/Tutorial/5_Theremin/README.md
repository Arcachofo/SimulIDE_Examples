# Lesson 5: Theremin

Open `theremin.sim2`, start the simulation, and move the hand with the mouse. The closer it is to the antenna, the higher the sound.

The real [theremin](https://en.wikipedia.org/wiki/Theremin) was invented around 1920, and it is played without touching it. You have heard it in many old science fiction films.

## How it works

### Reading properties

In lesson 4 the script changed a component. Now it is the opposite: **you** move the component, and the script reads where it is:

```cpp
string pos = component.getPropStr( HAND, "Pos" );   // For example: "-120,40"
```

It is a text with 2 numbers, so we cut it at the comma and convert each part with `parseFloat()`. The functions `readX()` and `readY()` do it. Copy them to your own scripts!

### The distance

It is the theorem of Pythagoras: x and y are the short sides of a triangle, and the distance is the long one.

Scripts don't have a square root, so `squareRoot()` calculates it. It starts with any number and improves it many times: it is a method from more than 2000 years ago!

### The sound

A sound is something that vibrates. The output changes 2 times in each wave, and `runEvent()` does it with the alarm of lesson 1. Now it is much faster: the time between changes is calculated from the frequency.

So a single script works at 2 speeds: `updateStep()` looks at the hand 20 times per second, and `runEvent()` makes the sound, up to 2400 times per second.

## Challenges

1. Make it lower, like a double bass: from 40 to 300 Hz.
2. The real one is very difficult to play. Make it use only the notes of a piano.
3. In lesson 4, if you move the grey rectangle, the water doesn't follow it. Now you know how to fix it!
4. Without solution: add another hand for the volume.

## Solutions

### 1

Change `LOW` to 40 and `HIGH` to 300.

### 2

Each note of the piano is the previous one multiplied by 1.05946. We start from a low note, and go up until we reach the frequency:

```cpp
void updateStep()
{
    double x  = readX( HAND ) - readX( ANTENNA );
    double y  = readY( HAND ) - readY( ANTENNA );
    double distance = squareRoot( x*x + y*y );

    if( distance > RANGE )
    {
        frequency = 0;
        component.setPropStr( TEXT, "Text", "Silence" );
        return;
    }
    double wanted = HIGH - ( HIGH-LOW )*distance/RANGE;

    double note = 110;                       // The note A
    while( note*1.03 < wanted ) note *= 1.0594631;
    frequency = note;

    component.setPropStr( TEXT, "Text", ""+int( frequency+0.5 )+" Hz" );

    if( playing ) return;
    playing = true;
    runEvent();                              // Start the sound
}
```

### 3

Open the circuit of lesson 4 and link the grey rectangle to the script: it will be number 1. Then copy `readX()` and `readY()` to `Tank.as`, and change `drawWater()`:

```cpp
void drawWater()
{
    int h = int( HEIGHT*level/100 );
    int x = int( readX( 1 ) );
    int y = int( readY( 1 ) ) + 82 - h/2;    // The bottom is 82 pixels below the center

    component.setPropStr( WATER, "V_size", ""+h );
    component.setPropStr( WATER, "Pos"   , ""+x+","+y );
}
```

---

You have finished the course. Congratulations! Now open the [Sea Radar](../../Sea_Radar): there is nothing in it that you don't know. Then... what will you make?
