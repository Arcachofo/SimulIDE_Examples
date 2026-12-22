# Lesson 1: Hello script

Open `hello.sim2` and start the simulation. The component says hello, and the LED blinks. It is not in the list of components of SimulIDE: it is made by us!

## The files

They are in `data/Hello`:

- **`Hello.mcu`**: what the component has. Here, just a pin called `Out`.
- **`Hello_LS.package`**: how it looks.
- **`Hello.as`**: the script, what it does. This is the interesting one.

## How it works

First, we get the pin, to use it later:

```cpp
IoPin@ outPin = component.getPin("Out");
```

The `@` means that `outPin` is not a new pin: it is a way to use the one that the component already has.

When the simulation starts, SimulIDE calls `reset()`. There we show the text, and prepare the pin as an output:

```cpp
component.showValue("Hello!");
outPin.setPinMode( 3 );        // 1: input, 3: output
```

And how does it blink? In Arduino you would use `delay()`, but a script can't stop and wait, because all the circuit would wait with it. We set an alarm clock instead:

```cpp
component.addEvent( SECOND/2 );
```

After that time, SimulIDE calls `runEvent()`. There we change the LED, and set the alarm again.

The time is in **picoseconds**: there are 1,000,000,000,000 in a second! It looks strange, but electronics is very fast: in one picosecond, light moves less than half a millimeter.

## Challenges

1. Change the text, and make the LED blink 5 times faster.
2. Count the blinks, and show the number next to the component.
3. Make it blink like a heart: two short flashes and a pause.
4. Without solution: make it say something in Morse code.

## Solutions

### 1

In `reset()`, change the text. The time is in 2 places, `reset()` and `runEvent()`: change `SECOND/2` to `SECOND/10` in both.

### 2

```cpp
int blinks = 0;

void runEvent()
{
    on = !on;
    outPin.setOutState( on );

    if( on )
    {
        blinks++;
        component.showValue( "Blinks: "+blinks );
    }
    component.addEvent( SECOND/2 );
}
```

It continues counting if you start the simulation again. To avoid it, write `blinks = 0;` in `reset()`.

### 3

The times are different now, so we keep them in a list: on, off, on, and a long off.

```cpp
array<uint64> times = { SECOND/10, SECOND/10, SECOND/10, SECOND*7/10 };
int step = 0;

void runEvent()
{
    on = ( step == 0 || step == 2 );
    outPin.setOutState( on );

    component.addEvent( times[step] );
    step++;
    if( step == 4 ) step = 0;
}
```

---

Next: [Lesson 2, Code lock](../2_Code_Lock/README.md)
