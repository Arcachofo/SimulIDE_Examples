# Lesson 9: filters

Open `filters.sim2` and start the simulation. Above there is a filter, with an oscilloscope and five bars that show how much of each wave passes. Below there is a melody with a horrible whistle, for the challenge. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| F | Next wave, faster |
| 1 | What you hear: before the filter, or after it |
| 2 | Turn the sound on and off |
| A, B, C | Your answer in step 2 |
| N | Next step |
| K | Check the challenge |

**Make your guess before measuring!** And turn down the volume of your computer before you use key 2.

## What you have learned

- **A filter lets some waves pass, and stops others.** This one lets the slow ones pass: it's a *low-pass filter*.
- **For slow waves, a capacitor is like an open switch. For fast waves, it's like a wire.** Here it takes the fast waves to ground.
- **The cutoff frequency** is the limit between them. A bigger R or a bigger C makes it lower:

      f = 1 / (6.28 x R x C)          (hertz, ohms, farads)

| Frequency of the wave | How much passes |
|---|---|
| 10 times slower than the cutoff | almost all |
| The cutoff frequency | about 70 % |
| 10 times faster | 10 % |
| 100 times faster | 1 % |

- **It's not a wall.** The change is slow, so this filter always touches the other waves a little.

A shortcut: **159 / (kΩ x µF) gives hertz**. For example, 159 / (1 kΩ x 1 µF) = 159 Hz.

## The opposite filter

Exchange R and C: the wave enters through the capacitor, and the resistor goes to ground. Now the fast waves pass, and the slow ones don't. It's a *high-pass filter*, with the same formula.

It also stops DC, the slowest of all. That's why you find a capacitor at the input of almost every audio amplifier: the sound passes, and the DC doesn't.

## To start again

Close the circuit without saving.

## More challenges

The Teacher can't check these ones. Try before you look at the solutions!

1. A filter has 10 kΩ and 0.1 µF. What is its cutoff frequency?
2. You have a resistor of 1 kΩ, and you want a cutoff frequency of 1590 Hz. Which capacitor do you need?
3. In the circuit below, exchange R2 and C2, with C2 = 100 nF. What do you hear now after the filter?

## Solutions

### 1

159 / (10 x 0.1) = **159 Hz**. The same as 1 kΩ and 1 µF!

### 2

C = 159 / (1 kΩ x 1590 Hz) = 0.1 µF = **100 nF**.

### 3

Mostly **the whistle**, and the melody is very weak. It's a high-pass filter, with the cutoff at about 1500 Hz.
