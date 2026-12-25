# Lesson 7: the capacitor

Open `capacitor.sim2` and start the simulation. Above there is a capacitor that you can fill and empty, with a blue tank that shows how full it is. Below there is another one with an LED, for the challenge. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| 1 | Fill and empty C1 |
| 2 | Open and close the switch of the LED |
| A, B, C | Your answer in step 2 |
| N | Next step |
| K | Check the challenge |

**Make your guess before measuring!**

## What you have learned

- **A capacitor stores electric charge.** Its size is the capacitance, in farads (F). One farad is a lot, so you will see µF, nF and pF.
- **It needs time to fill and to empty.** Its voltage can't jump.
- **It fills fast at the beginning, and then more and more slowly.** Never above the voltage of the battery.
- **R and C decide the time:**

      T = R x C          (ohms, farads, seconds)

| Time | How full | With 9 V |
|---|---|---|
| 1 T | 63 % | 5.7 V |
| 2 T | 86 % | 7.8 V |
| 3 T | 95 % | 8.6 V |
| 4 T | 98 % | 8.8 V |
| 5 T | 99 % | 8.9 V |

- **When it's full, no current flows.** That's why we say that a capacitor stops DC. You will use this in lesson 9.
- **In parallel, capacitors add up.** It's the opposite of resistors!

## Useful units

| Unit | In farads |
|---|---|
| 1 µF | 0.000001 F |
| 1 nF | 0.000000001 F, a thousand times smaller |
| 1 pF | 0.000000000001 F, a million times smaller than 1 µF |

A shortcut: **kΩ x µF gives milliseconds**. For example, 1 kΩ x 1000 µF = 1000 ms = 1 s.

## With real capacitors

- Big ones, like these, are *electrolytic*: they have + and -. **Upside down they get damaged, and they can even explode.**
- A capacitor can be full with everything turned off. The ones in a TV or a microwave oven are dangerous: don't open them!

To start again, close the circuit without saving.

## More challenges

The Teacher can't check these ones. Try before you look at the solutions!

1. With a resistor of 10 kΩ, which capacitor gives T = 1 second?
2. C1 has 9 V, and you empty it through 1 kΩ. How many volts are left after 1 second? And after 2? Think: in each T it loses 63 % of what it has.
3. You have only capacitors of 1000 µF. How do you make 3000 µF?

## Solutions

### 1

C = T / R = 1 s / 10000 Ω = 0.0001 F = **100 µF**

### 2

After 1 second, 37 % is left: 9 V x 0.37 = **3.3 V**.

After 2 seconds, 37 % of that: 3.3 V x 0.37 = **1.2 V**.

### 3

Three of them **in parallel**. In series, they would make only 333 µF.
