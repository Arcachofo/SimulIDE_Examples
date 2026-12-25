# Lesson 5: the voltage divider

Open `divider.sim2` and start the simulation. On the left there is a potentiometer, and on the right two resistors with a load. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| 1 | Connect and disconnect the load |
| A, B, C | Your answer in step 2 |
| N | Next step |
| K | Check the challenge |

**Make your guess before measuring!**

## What you have learned

- **Two resistors in series share the voltage.** The one with more resistance gets more volts.

      Output = V x R2 / (R1 + R2)

- **A potentiometer is a divider with a dial.** The volume control of a radio is one of them.
- **The load is what you connect to the output.** It goes in parallel with R2, so it always lowers the voltage.
- **To lower it only a little, R2 must be much smaller than the load.** Ten times smaller is a good start.
- **But small resistors waste current**, also when there is no load. So a divider is good for signals, and not to feed a circuit. For that there are regulators: you will see them in lesson 12.

## Think in parts

You don't always need the formula. If R1 is twice R2, there are 3 equal parts: two for R1, and one for R2. With 9 V, each part is 3 V.

## Your voltmeter is a load too

The voltmeter has 10 MΩ inside. With normal resistors you don't notice it. But with resistors of some MΩ, connecting the voltmeter changes the voltage that you want to measure! It happens with real ones too.

To start again, close the circuit without saving.

## More challenges

The Teacher can't check these ones: press key 1 and read the meters. Try before you look at the solutions!

1. A sensor gives from 0 to 5 V, but your microcontroller can take only 3.3 V. You have a resistor of 1 kΩ for R1. Which R2 do you need?
2. In the circuit, put R1 = 200 Ω and R2 = 100 Ω, and change the load to 100 Ω. How many volts will you have with the load? Guess first.
3. You need 3 V with the load of 1 kΩ always connected, and you don't care about the voltage without it. With R2 = 1 kΩ, which R1 do you need?

## Solutions

### 1

R2 gets 3.3 V, and R1 the rest: 5 - 3.3 = 1.7 V.

The current is the same in both: 1.7 V / 1000 Ω = 1.7 mA. So R2 = 3.3 V / 0.0017 A = **1.94 kΩ**.

In a shop you will find 1.8 kΩ. It gives 3.2 V, a bit less, so it's safe. With 2 kΩ you would have 3.33 V.

### 2

R2 and the load in parallel: 50 Ω. Output = 9 x 50 / 250 = **1.8 V**. This load is too much for this divider.

### 3

R2 and the load in parallel: 500 Ω. They get 3 V, and R1 gets 6 V, twice as much. So R1 = **1 kΩ**.

It's the circuit of step 2! But if you disconnect the load, the output goes up to 4.5 V.
