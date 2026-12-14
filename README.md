# F1 Starting Lights & Reaction Timer

Formula 1-style starting lights with a reaction timer, written in SystemVerilog for an Intel MAX 10 FPGA (Terasic DE10-Lite).

![Demo: the LEDs fill, go out, and the display shows the reaction time](docs/img/f1-demo.gif)

*Press KEY[1] and the ten LEDs fill from left to right every 0.5 s. They go out after a random 0.25–16 s, and the display shows how long it took to press KEY[0]: 242 ms in this run. ([MP4 version](docs/img/f1-demo.mp4))*

> The optional Challenge 4 (Level 4, the hardest level) and its stretch goal, from the second-year Circuits & Systems module (ELEC50001) at Imperial College London. Instead of the course's clock divider (`clktick`) and binary-to-BCD converter (`bin2bcd_16`), it uses my own `tick_gen` and `bin2bcd` from my [SAR ADC project](https://github.com/varga01tibor/fpga-sar-adc), and `counter.sv` replaces the lab sheet's counter.

## Results

| | |
|---|---|
| LED sequence | 10 LEDs, exactly 0.5 s apart |
| Random delay | 250–16,000 ms from a 14-bit maximal-length LFSR (16,383 states) |
| Reaction timer | 1 ms resolution; reads 0–1 ms high |
| My reaction times | 199, 209, 285, 305 and 317 ms (mean 263 ms) in testing; 242 ms in the demo |
| FPGA resources | 318 logic elements (under 1 % of the device), 84 registers, no memory |
| Timing | Fmax 247.77 MHz on the 1 kHz tick_ms clock (slow 85 °C model) |

> All the results above, the demo and the board photos were taken with the course's `clktick` and `bin2bcd_16` and the lab sheet's counter. The code now uses `tick_gen`, `bin2bcd` and a new `counter.sv` instead. They were checked in simulation to give the same ticks, counts and display digits, but the design hasn't been re-measured on the board.

## Architecture

![Block diagram: clock dividers, the FSM, the LFSR, the delay counter, the reaction counter and the displays](docs/img/architecture.svg)

| Module | File | Job |
|---|---|---|
| Clock dividers | `tick_gen.sv` (×2) | `tick_ms` every 1 ms; `tick_half`, counted in 1 ms ticks, every 0.5 s |
| FSM | `f1_fsm.sv` | states, LED register, control signals |
| LFSR | `lfsr14.sv` | 14-bit pseudo-random number, clipped to 250–16,000 |
| Delay | `delay.sv` | loads N and counts down once per millisecond; `timeout` at 1 |
| Reaction counter | `counter.sv` (16-bit) | counts milliseconds from lights out to KEY[0] |
| Display | `bin2bcd.sv` + `hexto7seg.sv` | five decimal digits on HEX4–HEX0 |

Every time in the specification is a whole number of milliseconds, so everything after the dividers is clocked by the 1 ms tick. The delay and reaction counters then count directly in milliseconds.

## The state machine

<img src="docs/img/state-diagram.png" width="70%" alt="State diagram: IDLE, LIGHTS, START, WAIT, REACT"/>

| State | What happens | Leaves when |
|---|---|---|
| IDLE | waiting; display shows the last reaction time; LFSR running | KEY[1] pressed → LIGHTS |
| LIGHTS | one more LED every 0.5 s | all 10 on → START |
| START | one tick: load N into the delay, clear the reaction counter | always → WAIT |
| WAIT | all LEDs on, delay counting down | timeout → REACT (LEDs off) |
| REACT | LEDs off, reaction counter running | KEY[0] pressed → IDLE |

- **Moore machine:** every output is decoded from the state alone, and the LEDs come straight from their own shift register, so no input reaches an output without passing through a flip-flop.
- **The START state** lasts exactly one tick. That gives a clean one-tick pulse to load the delay and clear the counter, so WAIT only has to wait for `timeout`.
- **No debouncing needed:** the FSM samples the keys once per millisecond, and only the first sample of a press matters in each state.

## The random delay

A 14-bit Fibonacci LFSR with the primitive polynomial 1 + x + x⁶ + x¹⁰ + x¹⁴ visits all 2¹⁴ − 1 = 16,383 non-zero states before repeating. The value is clipped to 250–16,000 ms, which affects 632 of the 16,383 values (3.9 %).

![Delay for each of the 16,383 LFSR values: flat from 0.25 to 16 s, with the clipped values piled up at the ends](docs/img/lfsr-distribution.png)

**How random is it?** The LFSR steps every millisecond until the lights are all on, but the LEDs advance on the free-running 0.5 s divider. So within a round, the press time only matters to the half-second: there are only two possible delays per second of waiting, although a player cannot predict them. Running the LFSR only in IDLE would make every millisecond of the press count.

## Verification

I worked out a complete round edge by edge from the code (when each LED lights, when the delay loads, and what the display should show) and checked the board against it.

![Predicted timing of a complete round: keys, FSM state, LEDs, delay counter and display](docs/img/round-timing-predicted.png)

<p>
<img src="docs/img/board-filling.jpg" width="32%" alt="LIGHTS: six LEDs on, display 00000"/>
<img src="docs/img/board-all-on.jpg" width="32%" alt="WAIT: all ten LEDs on"/>
<img src="docs/img/board-reaction.jpg" width="32%" alt="IDLE: LEDs off, display 00209 ms"/>
</p>

The board matched the predicted states: LEDs filling with the display at 00000, all ten on while waiting, then a 209 ms reaction time after KEY[0].

## Known limits and next steps

- **False starts are ignored:** pressing KEY[0] early does nothing. A FALSE state could flash the LEDs instead.
- **The first LED comes 0–0.5 s after KEY[1]** because the 0.5 s divider runs freely. Holding it in reset during IDLE would give a fixed 0.5 s.
- **The reaction counter is cleared asynchronously** by a signal decoded from the state bits. It is harmless here, but a synchronous clear is cleaner.
- **There is no `.sdc` file,** so the timing analyser assumes a 1 GHz clock and flags failures. A 50 MHz clock constraint, plus a generated clock for `tick_ms`, would remove them.

## Repository layout

```
rtl/form1_top.sv   top level: dividers, FSM, LFSR, delay, counter, display
rtl/f1_fsm.sv      5-state Moore FSM and the LED shift register
rtl/lfsr14.sv      14-bit maximal-length LFSR, clipped to 250–16,000
rtl/delay.sv       loadable down-counter, timeout at 1
rtl/counter.sv     16-bit reaction-time counter
rtl/tick_gen.sv    one-cycle pulse every PERIOD clocks (the 1 ms and 0.5 s ticks)
rtl/bin2bcd.sv     binary to BCD (double dabble)
rtl/hexto7seg.sv   7-segment decoder
docs/img/          demo video and GIF, photos, state diagram, plots
```

**Building:** Quartus Prime Lite for the 10M50DAF484C7G. Add `rtl/` and the DE10-Lite pin assignments.
