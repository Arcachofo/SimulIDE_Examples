# Lesson 8: the oscilloscope

Open `oscilloscope.sim2` and start the simulation. There is a generator that makes waves, a voltmeter, a frequency meter, a speaker, and the big screen: the oscilloscope. The big text on the right is your Teacher: it tells you what to do in each of the 5 steps.

| Key | What it does |
|---|---|
| F | Next wave |
| 1 | What you hear: your generator, or the mystery signal |
| 2 | Turn the sound on and off |
| A, B, C | Your answer in step 2 |
| N | Next step |
| K | Check the challenge |

**Make your guess before measuring!** And turn down the volume of your computer before you use key 2.

## What you have learned

- **An oscilloscope draws a voltage.** Up and down are volts, from left to right is time.
- **A voltmeter is too slow for fast signals.** With 500 waves per second its number means nothing, even if it says 0 V.
- **A division** is the space between two lines of the screen. Always look at how much time it is: here, the red text says it.
- **The period, T,** is the time of one complete wave. **The frequency, f,** is how many waves there are in one second, in hertz (Hz):

      f = 1 / T          (hertz, seconds)
      f = 1000 / T       (hertz, milliseconds)

- **More frequency is a higher sound.**

| Period | Frequency |
|---|---|
| 1 s | 1 Hz |
| 20 ms | 50 Hz |
| 1 ms | 1000 Hz = 1 kHz |
| 1 µs | 1000000 Hz = 1 MHz |

## Things with a frequency

| What | Frequency |
|---|---|
| Electricity at home | 50 or 60 Hz |
| The note A, to tune a guitar | 440 Hz |
| The highest sound that we can hear | about 20 kHz |
| FM radio | about 100 MHz |
| WiFi | 2400 MHz and more |

## With a real oscilloscope

- The clip of the probe goes to ground (0 V). **Never connect it to the electricity of your home: it's dangerous.**
- If the drawing runs from side to side, adjust the *trigger*: it tells the oscilloscope when to start drawing. Here the Teacher does it for you.

To start again, close the circuit without saving.

## More challenges

The Teacher can't check these ones. Try before you look at the solutions!

1. One wave takes 5 divisions, and each division is 2 ms. What is the frequency?
2. You want to see 2 complete waves of 100 Hz on the screen, which has 10 divisions. How much time must one division be?
3. Double click on your generator, and change its Wave Type to Square, Triangle and Saw. The frequency is the same. Is the sound the same too?

## Solutions

### 1

T = 5 x 2 ms = 10 ms. f = 1000 / 10 = **100 Hz**.

### 2

One wave of 100 Hz takes 10 ms, so two waves take 20 ms. 20 ms / 10 divisions = **2 ms**.

### 3

**No.** The note is the same, but the shape changes the sound. That's why a guitar and a piano sound different when they play the same note.
