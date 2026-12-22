# Lesson 4: Water tank

Open `water_tank.sim2` and start the simulation. Close the switch of the pump, and the tank fills. The LED turns on when it is almost full. Then turn on the drain... and what happens if both are on?

The tank is just 2 rectangles, a grey one and a blue one. So who moves the water?

## How it works

### Links

A script can use other components of the circuit, if they are **linked**. When you select the script, SimulIDE shows which ones are linked to it.

To link a component: right click on the script, choose *Link to Component*, and click on the component. The first one is number 0, the next one is number 1...

### Changing properties

Everything that you can change in a component, a script can change it too:

```cpp
component.setPropStr( WATER, "V_size", ""+h );
```

- `WATER` is the number of the linked component: 0.
- `"V_size"` is the property: the height. To know the names of the properties, open the `.sim2` file with a text editor, and look for the component.
- The value is always a text. `""+h` converts the number `h` to text.

The position of a rectangle is its center. If we only changed the height, the water would grow up and down. So we move it too, to keep the bottom in its place.

### Time

How much water comes in? It depends on the time since the last time we looked:

```cpp
level += 20*seconds;
```

In this way the tank fills at the right speed, even if the computer is slow. All the simulations and games with physics do this: calculate a very small step, many times.

## Challenges

1. Make the pump 2 times faster.
2. Make the water red when the tank is almost full. The property is `Color`, and red is `"#e04040"`.
3. A real tank empties faster when it is full, because of the pressure. Make the drain work like that.
4. Without solution: make waves!

## Solutions

### 1

Change `20*seconds` to `40*seconds`.

### 2

```cpp
void drawWater()
{
    int h = int( HEIGHT*level/100 );
    int y = BOTTOM-h/2;                      // The position is the center of the rectangle

    component.setPropStr( WATER, "V_size", ""+h );
    component.setPropStr( WATER, "Pos"   , ""+CENTER+","+y );
    component.setPropStr( WATER, "Color" , level > 90 ? "#e04040" : "#3d9be0" );
}
```

### 3

The simplest way is to make it proportional to the level. In `updateStep()`, change the line of the drain:

```cpp
if( drainPin.getInpState() ) level -= 0.3*level*seconds;
```

Now turn on the pump and the drain together: the level goes to 67 % and stays there, because the water that comes in and the water that goes out are the same. A capacitor with a resistor works in exactly the same way!

---

Next: [Lesson 5, Theremin](../5_Theremin/README.md)
