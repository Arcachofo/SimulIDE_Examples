# Lesson 2: Code lock

Open `code_lock.sim2` and start the simulation. The lock opens if you press the 3 buttons in the right order. Can you find the code? There are only 27.

## How it works

In lesson 1 the script did things by itself. Now it has to **react**. We could look at the buttons all the time, but there is a better way: ask SimulIDE to tell us when something changes. This is in `reset()`:

```cpp
key1Pin.changeCallBack( element, true );
```

Now SimulIDE calls `voltChanged()` each time that this pin changes. It doesn't say which one, so we check the 3.

### Pressed or still down?

`getInpState()` says if the button is down. But we need the exact moment when it is **pressed**, or a single touch could count many times. So we remember how it was before:

```cpp
bool down    = pin.getInpState();
bool pressed = down && !wasDown[key-1];
wasDown[key-1] = down;
```

This trick is used in almost all the programs with buttons, also with Arduino.

### The memory of the lock

- `code` is the list with the secret keys.
- `count` says how many keys were pressed.
- `mistake` remembers if some of them was wrong.

A detail: when the first key is wrong, the lock doesn't say it. It waits for the 3 keys. If it didn't, you could find the code much faster. Do you see why?

### Why are there 3 resistors?

When a button is open, its wire is connected to nothing, and nobody knows its voltage. The resistors keep it at 0 V. They are called *pull-down* resistors.

## Challenges

1. Change the secret code.
2. Make a code of 5 keys.
3. An alarm: after 3 wrong codes, the lock is blocked for 10 seconds.
4. Without solution: change the code with the buttons, without touching the script.

## Solutions

### 1

Change the numbers in `code`.

### 2

If we ask the list how long it is, the script works with any code. The number of stars can be any too:

```cpp
array<int> code = { 2, 1, 3, 3, 1 };

void keyPressed( int key )
{
    int total = code.length();
    if( count == total ) return;             // Showing the result: wait

    if( key != code[count] ) mistake = true;
    count++;

    if( count < total )
    {
        string stars = "";
        for( int i=0; i<count; i++ ) stars += "* ";
        component.showValue( stars );
        return;
    }
    openPin.setOutState( !mistake );
    wrongPin.setOutState( mistake );
    component.showValue( mistake ? "Wrong!" : "Open!" );
    component.addEvent( SECOND*2 );
}
```

### 3

While the result is shown, the lock doesn't listen to the keys. So we only need a longer time:

```cpp
int errors = 0;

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

    if( mistake ) errors++;
    else          errors = 0;

    if( errors == 3 )
    {
        errors = 0;
        component.showValue( "Blocked!" );
        component.addEvent( SECOND*10 );
        return;
    }
    component.showValue( mistake ? "Wrong!" : "Open!" );
    component.addEvent( SECOND*2 );
}
```

---

Next: [Lesson 3, Thermometer](../3_Thermometer/README.md)
