# Electronics from zero: lesson plan (draft)

For somebody who never touched a circuit. At the end, the student can read a simple schematic, measure it and repair it.

## Ideas

- **One lesson = one circuit + one short page**, 20 to 30 minutes.
- **One new idea per lesson.** Each lesson only uses parts explained before.
- **First see it, then the formula.** The formula explains something that the student has just seen.
- **Every lesson can be broken.** Nothing smells, nothing burns, and one click repairs it.
- **Each part ends with an exam:** a "Find the Fault" circuit.

## Every lesson has the same 5 steps

1. **Look:** turn it on and play with it. What happens?
2. **Guess:** a question with a number. The student writes the answer before measuring.
3. **Measure:** with the meters in the circuit. Was the guess good?
4. **Why:** the explanation and the formula.
5. **Challenge:** change the circuit to get a result. A "Teacher" component (a script) checks it and says what is wrong.

## Part 1: Electricity

| # | Lesson | New idea | Circuit | Challenge |
|---|---|---|---|---|
| 1 | First light | A circuit is a closed loop. Voltage pushes, current flows | Battery, switch, lamp, with Current Animation on | Add a second switch: the lamp lights only with both closed |
| 2 | Ohm's law | Resistance. V = R x I | Variable supply, resistor, voltmeter, ammeter | Get exactly 20 mA |
| 3 | The LED and its resistor | An LED takes about 2 V. The resistor sets the current | Battery, resistor, LED | The same LED, 10 mA, now with 9 V |
| 4 | Series and parallel | In series the same current, in parallel the same voltage | Lamps in both ways, side by side | Make 50 ohm with four 100 ohm resistors, or fewer |
| 5 | The voltage divider | Two resistors make a new voltage. A load changes it | Two resistors, potentiometer, load with a switch | Get 3 V, and keep it above 2.8 V with the load |
| 6 | Power | P = V x I. Why parts get hot | Lamp and resistors, with the power shown | Choose the smallest resistor (1/4, 1/2, 1 W) that survives |

**Exam 1: "The Flashlight"** (done). Battery, switch, spring, and two LEDs in parallel with their resistors. 10 faults.

## Part 2: Time and waves

| # | Lesson | New idea | Circuit | Challenge |
|---|---|---|---|---|
| 7 | The capacitor | It stores charge. Time = R x C | Capacitor charged and discharged with two buttons | The LED stays on for 5 seconds after releasing the button |
| 8 | The oscilloscope | A voltage drawn in time. Period and frequency | Wave generator, oscilloscope, speaker | Find the frequency of a mystery signal |
| 9 | Filters | A capacitor stops DC, and lets high frequencies pass | RC filters, sound | Remove a whistle from a sound |
| 10 | The coil | It stores energy in current. It doesn't like sudden changes | Coil, relay, diode | Protect a transistor from the spark of a relay |

**Exam 2: "The Silent Door Bell"** (new). Wave generator, filter, speaker. About 7 faults.

## Part 3: Semiconductors

| # | Lesson | New idea | Circuit | Challenge |
|---|---|---|---|---|
| 11 | The diode | Current in one direction only | Diode with AC, then 4 diodes | Make DC with less than 1 V of ripple |
| 12 | The Zener and the regulator | A fixed voltage | Zener, then regulator, with a variable load | Find the lowest input voltage that still gives 5 V |
| 13 | The transistor as a switch | A small current controls a big one | Transistor, lamp, button | Choose the base resistor so the transistor is fully on |
| 14 | Sensors | A resistance that changes with light or temperature | LDR, thermistor, dividers, transistor | A fan that starts at 30 C |
| 15 | The transistor as an amplifier | Bias: put it in the middle and move it a little | One transistor, oscilloscope, sound | Gain of 10 without distortion |
| 16 | The op-amp | Two resistors decide the gain | Inverting and non-inverting amplifier | Mix two sounds |

**Exam 3: "Night Light", "Power Supply" and "Audio Amplifier"** (done).

## Part 4: Zeros and ones

| # | Lesson | New idea | Circuit | Challenge |
|---|---|---|---|---|
| 17 | The 555 | Comparing a capacitor voltage makes a clock | 555, LED, oscilloscope | One blink per second, on about half of the time |
| 18 | Logic gates | AND, OR, NOT | Gates, switches, LEDs | A car alarm: door open AND key out |
| 19 | Memory | The flip-flop remembers 1 bit | Flip-flops, buttons | One button: press for on, press for off |
| 20 | Counting | Flip-flops in a chain count in binary | Counter, decoder, 7 segments | Count to 6 and start again: a dice |

**Exam 4: "555 Alarm"** (done) and **"The Mad Counter"** (new, digital faults: stuck lines, no clock).

## Final project

The student designs a small alarm with a sensor, a delay and a sound, using lessons 7, 14 and 17. No faults here: the faults will come without help.

## The order of the exams

A student can do each exam after these lessons:

| Exam | Needs lessons |
|---|---|
| The Flashlight | 1 to 5 |
| The Silent Door Bell | 7 to 9 |
| Night Light | 5, 13, 14 |
| Power Supply | 7, 8, 11, 12 |
| Audio Amplifier | 7, 8, 9, 15 |
| 555 Alarm | 7, 8, 9, 17 |
| The Mad Counter | 17 to 20 |

## Folders

    Electronics_Course/
        README.md               The list of lessons
        FOR_TEACHERS.md         How to change a lesson or make a new one
        1_First_Light/
            first_light.sim2    The circuit
            README.md           The page for the student
            data/Teacher/       The script that checks the challenge
        ...

The exams stay in `Find_the_Fault`, and the course links to them.

## To check before making the lessons

- Lesson 6: SimulIDE has no resistor that burns. The Teacher script would have to measure the power and do it.
- Lesson 10: check that the coil model gives a realistic voltage peak when it is disconnected.
- Challenges where the student adds parts: the Teacher script measures the results with its pins, it doesn't look at the parts.
