# Lesson 10: the coil

Open `coil.sim2` and start the simulation. Above there is a big coil, with an LED that looks backwards, and a wheel that turns with the current of the coil. Below there is a transistor that turns on a lamp with a relay, for the challenge. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| 1 | Open and close the switch of the coil |
| 2 | Open and close the switch of the relay |
| A, B, C | Your answer in step 2 |
| N | Next step |
| K | Check the challenge, with a new transistor |

**Make your guess before measuring!**

## What you have learned

- **A coil stores energy in its current**, like a heavy wheel stores energy when it turns. Its size is the inductance, in henries (H).
- **Its current can't jump.** It needs time to grow, and it doesn't stop at once.
- **If you cut its current, it makes a high voltage**, with the opposite sign, to keep it going.
- **A diode next to the coil** gives the current another way, and protects the other parts. It's called a *flyback diode*.
- **A relay** is a switch moved by a coil: a small current turns on a big one, and they don't touch each other.

## The coil and the capacitor are opposites

| | Capacitor | Coil |
|---|---|---|
| What it stores | Charge | Current |
| What can't jump | The voltage | The current |
| Time | T = R x C | T = L / R |
| After a long time, with DC | Like an open switch | Like a wire |
| For fast waves | Like a wire | Like an open switch |

## With real coils

- **Be careful: a small battery and a big coil can give you a painful shock**, when you disconnect them with your fingers.
- 50 H is a very big coil, like the ones in old transformers. The coil of a relay has around 1 H or less, and the ones in a phone charger around 0.0001 H.
- Here the spike of the relay is about 300 V. In a real circuit it depends on many things, but it's easily more than 100 V.
- Relays, motors, valves and door bells have coils inside. All of them need this diode, when they work with DC.

To start again, close the circuit without saving.

## More challenges

The Teacher can't check these ones. Try before you look at the solutions!

1. The coil has 50 H, and R1 is 220 Ω. What is T = L / R?
2. After a long time with the switch closed, what is the current? The battery has 4.5 V.
3. In the circuit above, what would happen to the switch if you remove the LED?

## Solutions

### 1

50 H / 220 Ω = **0.23 seconds**. After 5 T, about 1 second, the current is complete.

### 2

The coil is now like a wire, so only R1 counts: 4.5 V / 220 Ω = **20 mA**.

### 3

The current has no other way, so the voltage goes up to thousands of volts, and there is **a spark in the switch**. That's why old switches of motors have black contacts.
