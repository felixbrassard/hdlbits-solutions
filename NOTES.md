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
* **Vector Reversal (`vector_reversal_1`):** List the bits in the opposite order inside `{ }` (`{in[0], in[1], ..., in[7]}`). Writing `in[0:7]` does not work, because a slice must follow the declared `[7:0]` direction. Reversal is pure rewiring and costs zero gates.
* **Loops Describe Hardware, Not Time:** A `for` loop inside `always @(*)` or a `generate` block can also reverse bits, but the synthesizer unrolls it at compile time into the same 8 wires. Nothing "iterates" in the real circuit.
* **Replication (`{N{x}}`):** Copies `x` N times, so `{3{2'b10}}` = `6'b101010`. N must be a constant, and the replication needs its own outer braces, so mixing it with other signals looks like `{ {24{in[7]}}, in }` (inner braces = replicate, outer braces = concatenate).
* **Sign Extension (`replication_operator`):** To widen a signed number without changing its value, copy its sign bit (MSB) into all the new upper bits. `8'b1111_1011` (-5) becomes `32'hFFFF_FFFB` (still -5), and `8'b0000_0101` (+5) becomes `32'h0000_0005`.
* **More Replication (`more_replication`), explained plainly:**
  * The goal is to compare every input against every input (including itself): 5 × 5 = 25 comparisons, which is why `out` is 25 bits wide.
  * Vector 1 repeats each input 5 times in a row: `{{5{a}}, {5{b}}, ...}` = `aaaaa bbbbb ccccc ddddd eeeee`.
  * Vector 2 repeats the whole group 5 times: `{5{a,b,c,d,e}}` = `abcde abcde abcde abcde abcde`.
  * Stacking them lines up every pair exactly once: the first group of 5 compares `a` with `a,b,c,d,e`, the next group compares `b` with `a,b,c,d,e`, and so on.
  * XNOR outputs `1` when two bits are equal, so each `out` bit answers "do these two inputs match?" (e.g. `out[24]` is `a` vs `a`, always `1`; `out[23]` is `a` vs `b`).
  * `~x ^ y` gives the same result as `~(x ^ y)`, so writing `~{...} ^ {...}` is a valid XNOR of the two vectors.
* **Module Instantiation (`modules`):** `mod_a instance1 ( ... );` drops a copy of another module inside yours, like placing a chip on a board. Format: `module_name instance_name ( ports );`.
* **Connecting Ports by Name:** `.in1(a)` means "the submodule's port `in1` connects to my wire `a`." Named connections are safer than positional ones (`mod_a inst (a, b, out);`) because the order of ports can't silently get mixed up.
* **Module Hierarchy:** Modules are never defined inside other modules; each is written separately and then instantiated, building a tree of modules from simple blocks.
