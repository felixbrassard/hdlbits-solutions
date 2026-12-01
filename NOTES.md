# Verilog & Digital Design Notes

## Day 1 (Part 1) — Number Formatting & Continuous Assignment
* **Sized Literals (`<size>'<base><value>`):** `1'b1` means a 1-bit binary `1`, and `1'b0` means a 1-bit binary `0`.
* **Why specify bit-width:** Hardware describes physical wires, so specifying width prevents accidental 32-bit default mismatches.
* **`assign` statement:** Connects a signal or constant continuously like a physical wire (`assign out = in;`).

## Day 1 (Part 2) — Outputting Zero
* **Outputting Low (`1'b0`):** Just like `1'b1` drives a constant high voltage, `assign zero = 1'b0;` ties an output wire permanently to ground (logic `0`).

## Day 1 (Part 3) — Signal Direction
* **Signal Direction (`assign out = in;`):** The destination wire being driven always goes on the left side of `=`, and the source signal goes on the right side (`out <--- in`).
* **Why `in = out` is invalid:** Inputs are already driven by whatever sits outside the module, so trying to assign a value to an `input` drives the wire backward and leaves `out` disconnected.

## Day 2 — Parallel Wires & Basic Logic Gates
* **Parallel Execution:** Unlike C code that runs line by line, multiple `assign` statements in Verilog represent separate physical wires operating at the exact same time—the order you write them does not matter.
* **Bitwise Logic Gates:** Verilog uses the same bitwise operators as C (`~` for NOT, `&` for AND, `|` for OR), which synthesize directly into physical logic gates (`~(a | b)` creates a NOR gate).
* **Bitwise `~` vs. Logical `!`:**
  * `~` (Bitwise NOT) flips every individual bit and preserves the signal's bit-width (e.g., `~4'b1010` -> `4'b0101`). Always use `~` for hardware gates.
  * `!` (Logical NOT) checks if the entire value is zero or non-zero and always returns a single 1-bit `1` or `0` (e.g., `!4'b1010` -> `1'b0`).

## Day 2 (Part 2) — Internal Wires, XNOR & Vectors
* **XOR & XNOR:** `^` is bitwise XOR (`a ^ b`), and `~(a ^ b)` is XNOR (outputs `1` when both inputs match).
* **Internal Wires:** `wire w1, w2;` creates intermediate connections between gates (used in `declaring_wires` and `7458`).
* **Vectors:** `wire [2:0] vec;` bundles 3 wires (`vec[2]` = MSB, `vec[0]` = LSB); assign the whole bus (`outv = vec`) or single bits (`vec[0]`).
* **Max Unsigned Value:** An $N$-bit bus holds $0$ to $2^N - 1$ (3 bits = `0..7`; 10 bits `[9:0]` = `0..1023`).

## Day 3 — Bit-Slicing, Reduction Operators & Concatenation
* **Part-Select (Bit-Slicing):** Access chunks of a bus with `[MSB:LSB]` (e.g., `in[15:8]`). The slice direction must match the vector's declaration direction (`[7:0]` slices high-to-low).
* **Implicit Nets:** Undeclared wire names silently default to 1-bit wires; put `` `default_nettype none `` at the top of real design files to catch typos as compiler errors.
* **Bitwise vs. Logical OR:** `a | b` runs OR bit-by-bit (preserves width); `a || b` checks if either whole vector is non-zero (always 1-bit).
* **Reduction Operators:** Placing `&in`, `|in`, or `^in` before a single bus collapses all its bits into a 1-bit AND, OR, or parity XOR result.
* **Concatenation (`{ }`):** Joins signals from MSB to LSB (`{a, b, 2'b11}`) and can also sit on the left side (`assign {w, x, y, z} = ...;`) to split a wide bus. Every literal inside `{ }` must specify its bit-width.

## Day 4 — Bit Reversal, Replication & Modules
* **Vector Reversal:** Reverse a bus by listing its bits backwards inside `{ }` (`{in[0], in[1], ..., in[7]}`). `in[0:7]` is invalid because the slice must match the `[7:0]` declaration.
* **Loops Are Unrolled:** A `for` loop in `always @(*)` or a `generate` block gets unrolled at compile time into plain wires—nothing actually iterates in hardware.
* **Replication (`{N{x}}`):** Copies `x` N times (`{3{2'b10}}` -> `6'b101010`). The replication needs its own braces, so combining it looks like `{ {24{in[7]}}, in }`.
* **Sign Extension:** Widen a signed number by copying its MSB into the new upper bits (`8'b1111_1011` (-5) -> `32'hFFFF_FFFB`, still -5).
* **More Replication (Pairwise Compare):** XNOR two 25-bit vectors to compare every input against every input (5 × 5 = 25 bits):
  * `{{5{a}}, {5{b}}, ...}` -> `aaaaa bbbbb ccccc ddddd eeeee`
  * `{5{a,b,c,d,e}}` -> `abcde abcde abcde abcde abcde`
  * Each `out` bit is `1` when its two inputs match (`out[24]` = `a` vs `a`, `out[23]` = `a` vs `b`).
* **Module Instantiation:** `mod_a instance1 ( .in1(a), .in2(b), .out(out) );` places a copy of another module inside yours. `.in1(a)` connects the submodule's port `in1` to my wire `a`, and connecting by name is safer than by position.

## Day 4 (Part 2)- Special note
> **Special Note — Hardware `for` Loops (Preview from `vector_reversal_1`):**
> Instead of manually listing `{in, in, ...}` for wide buses, Verilog can use a `for` loop inside an `always @(*)` block (`out[i] = in[7 - i];`). Unlike C loops that execute sequentially over time, hardware `for` loops **unroll into parallel physical wires** during synthesis (covered later in *Procedures* & *More Verilog Features*).

## Day 5 — Connecting Ports
* **By Position:** `mod_a instance1 ( out1, out2, a, b, c, d );` Wires are plugged in the same order as the submodule's port list, so the order has to match exactly. A wrong order or a wrong count silently wires the wrong pins or errors out.
* **By Name:** `mod_a instance1 ( .out1(out1), .out2(out2), .in1(a), .in2(b), .in3(c), .in4(d) );` `.in1(a)` plugs my wire `a` into the submodule's pin `in1`. Order doesn't matter, and it is safer than by position.
* **Syntax error:** An instance has no `=`. It is `module_name instance_name ( ... );`, not an assignment.

## Day 6: Chaining Modules (Shift Registers)
* **Three modules (module_shift):** Chain three `my_dff` flip-flops in a row: `d -> w1 -> w2 -> q`. `wire w1, w2;` are the links between stages, and all three share the same `clk`. Each clock edge, the data moves forward one stage.
* **Modules and vectors (module_shift8):** Same chain, but 8 bits wide using `my_dff8` with `[7:0]` wires `q1, q2, q3`. Then a `case (sel)` in `always @(*)` picks the output: `0 -> d`, `1 -> q1`, `2 -> q2`, `3 -> q3`. So `sel` chooses how many clock cycles of delay you get.
* **Important:** Instantiate the same small module several times and connect them with wires. A mux (`case`) then selects between the taps.
* **Remember:** The output `q` is assigned inside `always`, so it must be `output reg`. The wires between modules stay `wire`.
