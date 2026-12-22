# Learn to write scripts in SimulIDE

With a script you can make your own components: a sensor, a game, a machine... and connect them to any circuit.

This course has 5 short lessons. Each one is a small working toy: play with it, look inside, change it, and break it!

| Lesson | You will make | You will learn |
|---|---|---|
| [1. Hello script](1_Hello/README.md) | A component that says hello and blinks | The files of a script, outputs and time |
| [2. Code lock](2_Code_Lock/README.md) | A lock with a secret code | Inputs, and remembering things |
| [3. Thermometer](3_Thermometer/README.md) | A temperature sensor | Voltages, and your own properties |
| [4. Water tank](4_Water_Tank/README.md) | A tank that you can fill and empty | Links: changing other components |
| [5. Theremin](5_Theremin/README.md) | A musical instrument played with the mouse | Links: reading other components |
| [The prize: Sea Radar](../Sea_Radar) | A radar that sees the ships you move | Everything together, with an Arduino |

You only need to know the basics of programming: variables, `if` and functions. If you have used Arduino, it will look familiar.

## How to work

1. Open the circuit of the lesson (the `.sim2` file) and play with it.
2. Open its script in the editor of SimulIDE: it is the `.as` file, in the folder `data`.
3. Change something and press **Upload**. If there is a mistake, the line is shown below the editor.
4. Start the simulation again.

Make a copy of the folder of the lesson before you change it, and you can always go back.

At the end of each lesson there are some challenges. The solutions are there too, but try first!

## The functions of a script

SimulIDE calls these functions, if you write them:

| Function | When |
|---|---|
| `void setup()` | The component is created |
| `void reset()` | The simulation starts |
| `void updateStep()` | 20 times per second |
| `void voltChanged()` | A pin changed, after `pin.changeCallBack( element, true )` |
| `void runEvent()` | The time of `component.addEvent( picoseconds )` is over |

The language is called AngelScript, and it is similar to C++.

## If something fails

- **"Instead found reserved keyword"**: that name belongs to the language. For example, a variable can't be called `out` or `in`.
- **`1/2` is 0**: it is a division of integers. Write `1.0/2`.
- **`sin()`, `sqrt()` and similar don't exist**: you can copy the ones in the scripts of the Theremin and the Sea Radar.
- **Nothing happens in `voltChanged()`**: call `changeCallBack()` for that pin in `reset()`.
- **`print()` doesn't show anything**: it writes in the terminal where SimulIDE was started. Use `component.showValue()` to see a text in the circuit.

---

Are you a teacher? Read [how to make your own lessons](FOR_TEACHERS.md).
