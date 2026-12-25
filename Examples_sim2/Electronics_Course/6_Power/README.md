# Lesson 6: power

Open `power.sim2` and start the simulation. There is a voltage source with a dial, a resistor, and three meters: volts, amperes, and a new one, watts. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| A, B, C | Your answer in step 2, and in the challenge |
| N | Next step |

**Make your guess before measuring!** And have a calculator ready for the challenge.

## What you have learned

- **Power is voltage by current.** It is measured in watts (W).

      P = V x I

- **In a resistor, all the power becomes heat.** With too much power, it burns.
- **Twice the voltage is four times the power**, because the current is twice too.
- **The resistance doesn't tell you how much power a resistor can take: its size does.** A resistor of 100 Ω can be as small as a grain of rice, or as big as a finger.
- **Choose one that can take twice the power that you calculate.** It will be less hot, and it will live longer.

## Two shortcuts

With Ohm's law you can calculate the power without the current, or without the voltage:

| You know | Formula |
|---|---|
| V and I | P = V x I |
| V and R | P = V x V / R |
| I and R | P = I x I x R |

## Is it like this in real life?

Almost. Here the resistor burns in one or two seconds when it has a little too much power. A real one can live for some time like that, but it gets so hot that it burns your finger, and little by little it changes its value. With much more power, there is smoke, and a smell that you will never forget.

## More challenges

The Teacher can't check these ones. Try before you look at the solutions!

1. In lesson 3, an LED with 9 V needed 700 Ω for 10 mA. Is a resistor of 1/4 W enough?
2. In lesson 4 you made 100 Ω with four resistors of 100 Ω. If each one can take 1/4 W, how much power can the four take together?
3. You have a resistor of 1 kΩ and 1/4 W. How many volts can it take?

## Solutions

### 1

The resistor has 7 V: the LED takes the other 2 V.

P = 7 V x 0.01 A = **0.07 W**. Yes, 1/4 W (0.25 W) is more than enough.

### 2

Each one has half of the voltage and half of the current, so each one takes a quarter of the power. Together they can take 4 x 1/4 W = **1 W**.

That's why somebody would do it: four small resistors do the work of a big one.

### 3

P = V x V / R, so V x V = P x R = 0.25 x 1000 = 250.

Which number multiplied by itself gives 250? **15.8 V**.

## What next?

You have finished part 1! Now you are ready for the first exam: `flashlight.sim2`, in the folder `Find_the_Fault/Flashlight`. One part is broken, and you have to find it.
