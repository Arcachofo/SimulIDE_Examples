# Lesson 2: Ohm's law

Open `ohms_law.sim2` and start the simulation. There is a voltage source with a dial, a resistor and two meters. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| A, B, C | Your answer in step 2 |
| N | Next step |
| K | Check the challenge |

**Make your guess before measuring!** And have a calculator ready for the challenge.

## What you have learned

- **Resistance** says how difficult the way is for the current. It is measured in ohms (Ω). 1000 Ω = 1 kΩ.
- **Ohm's law** joins the three: with more voltage there is more current, and with more resistance there is less.

| You know | You want | Formula |
|---|---|---|
| Voltage and resistance | Current | I = V / R |
| Current and resistance | Voltage | V = R x I |
| Voltage and current | Resistance | R = V / I |

- **Use always volts, amperes and ohms.** 20 mA is 0.02 A. This is the most common mistake, also for people with experience.

## The meters

- **The ammeter goes in the way of the current** (in series): the current has to go through it.
- **The voltmeter goes at the two sides of a part** (in parallel): it measures how hard the current is pushed there. No current goes through it, or almost none.

## What is ground?

In lesson 1 the current returned to the battery through a wire. Here you can't see that wire: the source has only one pin. The **ground** symbol is the way back. All the grounds of a circuit are connected, as if there were a wire between them. It makes the drawings much cleaner, and you will see it everywhere.

## How to change the resistor

Double click on it, and write a new value in *Resistance*. You can do it with the simulation running.

To start again, close the circuit without saving.

## More challenges

The teacher can't check these ones. Try before you look at the solutions!

1. A resistor of 220 Ω can't take more than 50 mA. What is the maximum voltage for it?
2. The lamp of lesson 1 worked with 4.5 V and 300 mA. What is its resistance? Open lesson 1, and double click on the lamp to see if you are right.
3. With 5 V in a resistor, you measure 2.5 mA. What is its resistance? Check it in this circuit.

## Solutions

### 1

V = R x I = 220 Ω x 0.05 A = **11 V**

### 2

R = V / I = 4.5 V / 0.3 A = **15 Ω**

A real lamp is a bit special: its resistance is much lower when it is cold.

### 3

R = V / I = 5 V / 0.0025 A = 2000 Ω = **2 kΩ**
