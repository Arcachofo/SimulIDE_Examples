# Lesson 3: the LED and its resistor

Open `led.sim2` and start the simulation. There is a voltage source with a dial, a resistor, an LED, and three meters. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| A, B, C | Your answer in step 2 |
| N | Next step |
| K | Check the challenge |

**Make your guess before measuring!** And have a calculator ready for the challenge.

## What you have learned

- **An LED makes light when current flows through it.** More current, more light.
- **The current can go only in one direction**, the one of the arrow. Upside down, the LED doesn't light.
- **An LED takes a voltage that almost doesn't change**, about 2 V for this one. With less voltage, it's off.
- **The resistor gets the rest of the voltage, and it sets the current.** Without a resistor, almost nothing stops the current, and the LED burns.

| You want | Formula |
|---|---|
| Voltage of the resistor | V of the source - V of the LED |
| Resistance | R = (V of the source - V of the LED) / I |

- **The voltages of the parts add up to the voltage of the source.** This works in every closed loop, not only with LEDs.

## Each color takes a different voltage

These are the values in SimulIDE. Real LEDs are similar, but not always the same: look for *Forward Voltage* in the datasheet.

| Color | Voltage |
|---|---|
| Red | 1.8 V |
| Orange | 2 V |
| Yellow | 2.4 V |
| Green, purple | 3.5 V |
| Blue | 3.6 V |
| White | 4 V |

## How much current?

10 mA is good for most small LEDs, and 20 mA is the maximum for many of them. The LED of this circuit can take 30 mA (*Max Current*). When it has much more than that, SimulIDE shows an orange square around it.

## Things to try

- **Put the LED upside down:** remove its two wires, rotate it, and connect it again. Press K in step 5: what does the Teacher say?
- **Change the color:** double click on the LED. What happens to the two voltmeters?

To start again, close the circuit without saving.

## More challenges

The teacher can't check these ones. Try before you look at the solutions!

1. A green LED takes 3.5 V. You have 5 V and want 10 mA. Which resistor do you need?
2. Two orange LEDs, one after the other, with 9 V and 10 mA. Which resistor do you need?
3. Can you light a white LED with a battery of 3 V?

## Solutions

### 1

R = (5 V - 3.5 V) / 0.01 A = 1.5 V / 0.01 A = **150 Ω**

### 2

Each LED takes 2 V, so there are 9 V - 2 V - 2 V = 5 V for the resistor.

R = 5 V / 0.01 A = **500 Ω**

The same current lights two LEDs!

### 3

Not in SimulIDE: this LED needs 4 V, and with 3 V **it stays off**.

Many real white LEDs need only about 3 V, so with a new battery they give some light. When the battery gets old, they turn off.
