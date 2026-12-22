# Make your own lessons

Everything in this course is made with normal files, so you can copy a lesson and turn it into yours.

## What is in a lesson

```
1_Hello/
    hello.sim2              The circuit
    README.md               The page for the students
    data/
        Hello/
            Hello.mcu           The component: its pins and properties
            Hello.as            The script
            Hello_LS.package    Its shape, and the position of the pins
```

The name (`Hello`) must be the same in the folder and in the files. SimulIDE looks for them in the folder `data`, next to the circuit. So a lesson works in any computer: just give the folder to your students.

## Make a new one, step by step

For example, a component called `Dice` with an input and an output:

1. Copy the folder `1_Hello` and call it `Dice`. Then rename `data/Hello` and its 3 files to `Dice`.
2. In `Dice.mcu`, change the name, the script and the pins:

```xml
<iou name="Dice" core="scripted" script="Dice.as" >

    <ioport name="PORTA" pins="Roll,Out" />

</iou>
```

3. In `Dice_LS.package`, write a line for each pin. The sizes `width` and `height` are in cells of 8 pixels, and the positions are in pixels:

```xml
<packageB name="" width="8" height="4" background="" type="None" >

    <pin type="" xpos="-8" ypos="8" angle="180" length="8" space="0" id="Roll" label="Roll" />
    <pin type="" xpos="72" ypos="8" angle="0"   length="8" space="0" id="Out"  label="Out" />

</packageB>
```

4. Open the circuit with a text editor and replace all the `Hello-1` with `Dice-1`. Now open it in SimulIDE and connect the new pin.
5. Write the script. Start with something very small that works, and add things one by one.

To have your component in the list of SimulIDE, and use it in any circuit, copy its folder (`Dice`, the one with the 3 files) to a folder called `test` inside your user folder of SimulIDE, and restart it.

## Ideas that work well

- **One new thing in each lesson.** The rest should be known.
- **It works from the first second.** Students play first, and ask how it works later.
- **Things that move or make sound** are remembered better than numbers.
- **Finish with challenges**: an easy one (change a number), a normal one (change a function) and an open one without solution.
- **Let the script be the world.** Your students can program a real Arduino in the same circuit, and the script can be the tank, the elevator or the weather. For the Arduino there is no difference. The [Sea Radar](../Sea_Radar) does this.

## Some ideas for lessons

| Lesson | The script is | The student makes |
|---|---|---|
| Elevator | The cabin, moving between floors | The control, with an Arduino |
| Greenhouse | The temperature, going up in the sun | A thermostat |
| Line follower | The robot and the line | The program of the robot |
| Traffic | Cars arriving to a crossing | Smart traffic lights |
| Roulette | The wheel and the ball | The game |

## Details that save time

- Links are saved in the circuit in the order in which you linked the components: the first one is number 0.
- `getPropStr()` gives a text: use `parseFloat()` to get the number. The names of the properties are the ones you see in the `.sim2` file.
- Use `setPropStr()` from `updateStep()`.
- To know the real time that has passed, use `component.circTime()`: if the computer is slow, the simulation is slower too.
- Only one component can receive the script from the editor: the main one, with a yellow dot. To change it, right click on it and choose *Main Mcu*.

## Share it

If you make a lesson, share it with the community of SimulIDE: other teachers will thank you!
