# Heisenberg’s Packet

_A quantum‑inspired adventure in digital hardware_

---

## 1. What this project is about
![Heisenberg Packet Simulation](images/Complete.png)
Heisenberg’s Packet is a playful but serious hardware project that lives at the intersection of:

- **Stochastic / uncertain computation** – data that willingly becomes noisy or scrambled.
- **SerDes‑style parallel/serial architectures** – data stretching and squeezing itself across lanes.
- **Quantum‑mechanical thinking** – taking Heisenberg’s uncertainty principle and re‑imagining it as a digital protocol.

In practice, this is an FPGA‑friendly design that:

- Lets a “packet” decide **how many lanes** it travels on (a sort of spatial uncertainty, like ΔxΔx).
- Lets the same packet decide **how scrambled its bit positions are** (a momentum / data‑uncertainty, like ΔpΔp).
- Couples those two so that dx×dp=constantdx×dp=constant: when you know more about _where_ it is on the bus, you lose information about _what_ exactly the bits are, and vice versa.
    

Along the way, you get to learn:

- How **stochastic‑style encodings** relate precision to time/length of a representation.
- How a **SerDes / gearbox** architecture chops and re‑assembles words across variable lane counts.
- How to think about **“observer effect”** in hardware: simply _looking_ at signals has architectural consequences.

This is not a simulator of real quantum physics. It’s a **didactic mashup**: a digital design that behaves as if Heisenberg secretly wrote the bus protocol spec.

---

## 2. The story: quantum, digital, and mild academic chaos

This project started in that strange place where timetables go to die: **second semester**, with **Quantum Mechanics** and **Digital Electronics** scheduled as parallel classes.

- On one side: brackets, wave functions, operators, and ΔxΔp≥…ΔxΔp≥….
- On the other side: K‑maps, flip‑flops, and “this is a clean, deterministic FSM, life is good.”

The problem:

- Quantum was fascinating, but the way it was taught felt like someone just dumped a bag of Greek letters on the board and left.
- Math felt like a foreign language: equations didn’t “click” until there was a picture, a circuit, or at least a waveform.
- Quantum, meanwhile, was _too_ visual in the imagination sense: it feels like trying to understand a sci‑fi movie purely from the script, with no CGI.

So during those lectures, instead of fully surrendering to the chalkboard, the brain did what bored brains do: **started wiring things together in the background.**

> “If uncertainty is all about not knowing position and momentum at the same time…  
> what would that look like on a bus?  
> What if a packet could choose how ‘spread out’ it is across lanes, and how jumbled its data is, as a trade‑off?”

At first, the idea was analog‑ish and heroic:

- Do it like a “quantum SerDes” at the _signal_ level.
- Let analog noise and jitter embody the uncertainty.

Reality check:

- Analog is already beautifully chaotic all by itself.
- Implementing clever uncertainty on top of that, as a neat student project, is… ambitious.
- Also, debugging analog “uncertainty” is called “pain.”

So the plan pivoted: **make it a digital FPGA design.**

- FPGAs are deterministic, fabric is laid out, timing is known.
- True quantum behavior lives in that “infinite fabric of space,” not in LUTs and FFs.
- But nothing stops you from **encoding** uncertainty explicitly, as a protocol rule instead of a law of nature.

In the end, the “pure idea” lost a bit of philosophical purity, but gained:

- A really solid understanding of **how SerDes and lane gearboxes actually work**.
- A better “gut feel” for **Heisenberg** by forcing it into a digital architecture.
- A project that is fun to simulate, visualize, and explain without needing a particle accelerator.

This repo is that project: **Heisenberg’s Packet** — a quantum‑inspired, FPGA‑friendly homework rebellion that got out of hand.

---

## 3. Heisenberg’s Uncertainty Principle (for non‑physicists)
![Heisenberg Packet Simulation](images/Heisenberg.jpg)

Very loosely, Heisenberg’s uncertainty principle says:

> There are pairs of quantities (like position and momentum) that you cannot know with arbitrary precision at the same time.  
> The more precisely you know one, the less precisely you can know the other.

Classic example:

- **Position x** vs **momentum p** of a particle.
- Tight localization in space → wavefunction spreads in momentum.
- Tight localization in momentum → wavefunction spreads in space.

Mathematically, it shows up as something like:

Δx⋅Δp≥(small constant)Δx⋅Δp≥(small constant)

You don’t get to make both ΔxΔx and ΔpΔp tiny at the same time. Nature won’t sign off on that spec.
![Heisenberg Packet Simulation](images/qolo-slit3.jpg)

Important bit: this is not about “bad instruments”; it is about the **structure of reality**. The act of measurement itself is entangled with what can be true.

---

## 4. How the architecture mimics Heisenberg

In this project, the particle is a **data packet**, and the lab is a **bus / link** implemented on an FPGA.

Two core knobs:

- **dx** – “spatial” uncertainty: how many lanes are active.
    - `dx = 1` → packet is tightly localized on a single wire (you know exactly _where_ it is).
    - `dx = 12` → packet is smeared over 12 parallel lanes (it’s “everywhere”).

- **dp** – “momentum / data” uncertainty: how scrambled the bit positions are.
    - Small `dp` → bits are barely permuted, data is clear.
    - Large `dp` → bits are heavily permuted or XORed with a pseudo‑random pattern, data becomes “noisy.”

Design rule:

- **dx * dp = 12** (for the chosen set of modes).
- Allowed dx: `{1, 2, 3, 4, 6, 12}`
- Corresponding dp: `{12, 6, 4, 3, 2, 1}`

So:
- If the packet spreads across 12 lanes (`dx = 12`), dp must drop to 1 → almost no scrambling, data is readable.
- If the packet collapses into 1 lane (`dx = 1`), dp must jump to 12 → maximum scrambling, data is chaotic.

There is also an **observer** in the story:

- An `observer_probe_mask` input says which lanes are being “watched” (snooped / debugged).
- The more you probe, the more the system **reacts** by:
    - Reducing available dx (fewer “safe” lanes).
    - Increasing dp to maintain `dx * dp = 12`.

So, just like in quantum mechanics:

- **Trying to know “where” the packet is (watching lanes) forces the system to increase uncertainty in “what” the bits actually are.**

Is it true quantum mechanics? No.  
Does it behave like a very nerdy allegory of quantum mechanics? Yes.

---

## 5. RTL architecture overview

The design is broken into a few clean modules:
![Heisenberg Packet Simulation](images/Complete.png)

## 5.1 `heisenberg_compensator`

- Inputs:
    - `requested_delta_x` – how many lanes we _want_.
    - `observer_probe_mask[11:0]` – which lanes are being “measured.”

- Outputs:
    
    - `actual_delta_x` – how many lanes we _get_, after accounting for probes.
    - `actual_delta_p` – chosen so that `dx * dp = 12`.
    - `quantum_state[11:0]` – a small state hash for debugging / LEDs.

Logic:

1. Count how many lanes are observed (`observed_lanes`), compute `safe_lanes = 12 - observed_lanes`. 
2. Clamp `actual_delta_x` based on `requested_delta_x` and `safe_lanes`.
3. Assign `actual_delta_p` from a lookup so that `dx * dp = 12` (for allowed dx).
4. Update `quantum_state` with a small mix of mask and current parameters.

This is the digital stand‑in for “wavefunction collapse + uncertainty budget.”

---

## 5.2 `heisenberg_scrambler`

- Input: `data_in[11:0]`, `delta_p`.
- Output: `data_out[11:0]`.

Implements several permute/scramble modes:

- `dp = 1` → passthrough.
- `dp = 2,3,4,6` → different rotation patterns (e.g., rotate right by N bits).
- `dp = 12` → heavy scrambling: rotation plus XOR with a 12‑bit LFSR.

Internals:

- A 12‑bit Galois LFSR (seeded with something like `12'hACE`) to generate pseudo‑randomness.
- Combinational `case(dp)` logic that picks how to rotate / mix the data.

This is the “momentum” knob: higher dp means “hotter,” more jitter in bit positions.

---

## 5.3 `heisenberg_gearbox`

- Inputs: `data_in[11:0]`, `delta_x`, `valid_in`.
- Outputs: `lane_out[11:0]`, `lane_valid[11:0]`, `ready`.

Implements the **spatial** distribution:

- `dx = 1`:
    
    - All 12 bits notionally mapped to “lane 0.”
    - In simple demos, just pack them into the 12‑bit bus with `lane_valid = 0000_0000_0001`.
- `dx = 2`:
    - 6 bits per lane.
- `dx = 3`:
    - 4 bits per lane.
- `dx = 4`:
    - 3 bits per lane.
- `dx = 6`:
    - 2 bits per lane.
- `dx = 12`:
    - 1 bit per lane, full parallelization.

It’s essentially a configurable splitter: one 12‑bit word in, N “lanes” out, with a validity mask.

---

## 5.4 `heisenberg_packet_engine` (Tx top)

Wires everything together:

1. `heisenberg_compensator` decides `actual_delta_x`, `actual_delta_p`.
2. `heisenberg_scrambler` scrambles the payload based on `actual_delta_p`.
3. `heisenberg_gearbox` distributes the scrambled word across the chosen lanes.

Outputs:

- `lanes_out[11:0]` – the bus signals.
- `lane_valid[11:0]` – which lanes are active.
- `ready_out` – Tx ready.
- `actual_delta_x_out`, `actual_delta_p_out`, `quantum_state_out` – status.

---

## 5.5 `heisenberg_packet_deserializer` (Rx)

Reverse path:

1. Take `lanes_in[11:0]` and `lane_valid_in`.
2. Recombine into a 12‑bit word (`recombined_data` register).
3. Apply the **inverse** of the scrambler, based on `delta_p_in`.
4. Output `payload_out` and `valid_out`.
For `dp` that are pure rotations, the inverse is just a rotation in the opposite direction. For the XOR+LFSR style, the inverse uses the same XOR again (since XOR is its own inverse) as long as Tx and Rx share the same LFSR state evolution.
![Heisenberg Packet Simulation](images/Schematic.png)
---

## 6. Testbench and results

## 6.1 Testbench style

The testbench is **SystemVerilog**, but deliberately:

- **Non‑UVM**: just a single module, tasks, and some `typedef struct` helpers.
- Friendly to basic simulators (no covergroups, no SVA if your tool doesn’t like them).
- Focused on **human‑readable logging** and simple counters.

Key features:

- A `packet_t` struct capturing:
    - `id`, `payload`, `dx_req`, `obs_mask`.

- A `send_and_check()` task that:
    - Drives `payload_in`, `requested_delta_x`, `observer_probe_mask`.
    - Pulses `valid_in` for one cycle.
    - Waits a few cycles for the design to propagate.
    - Checks:
        - The **invariant** `dx * dp == 12` (for non‑zero dx, dp).
        - In the “CLEAR” mode (no observation, dp=1), that `payload_out == payload_in`.
    - Prints a line like:
    
		```text
		`CASE ID=17 | IN=0xA5A | dx_req=12 | OBS=0x000 |   dx_act=12 | dp_act=1|OUT=0xA5A | OUT_V=1 | MODE=0 | PASS`
		```

- A sweep over:
    
    - `dx_req` in `{1,2,3,4,6,12}`.
    - `obs_mask` in `{0x000, 0x001, 0x00F, 0x0FF, 0xFFF}`.
    - Several payloads (`0x000`, `0xFFF`, `0xA5A`, `0x369`).

Along the way, the TB maintains counters:
- `total_packets`
- `invariant_errors`
- `decode_mismatches`
- Simple “coverage” counts for each dx and each obs pattern.

At the end, it prints a small **summary**
- Total packets run.
- Number of invariant violations.
- Number of CLEAR‑mode mismatches.
- How many times each dx and each obs pattern occurred.
- PASS / FAIL verdict.

## 6.2 What you see in simulation

When you run it, you should see patterns like:

- For `obs_mask = 0x000` and `dx_req = 12`:
    - `dx_act = 12`, `dp_act = 1`, and `OUT == IN` (data clean).
- As you increase observation:
    - `obs_mask = 0xFFF` (all lanes probed)
    - `dx_act` tends toward 1, `dp_act` shoots up to 12.
    - Output still exists, but looks scrambled compared to input.
- For intermediate masks:
    - `dx_act` sits somewhere in `{2,3,4,6}`, `dp_act` adjusts to keep the product 12.
    - Output data may or may not match input, depending on mode.
```text
launch_simulation
INFO: [Vivado 12-5682] Launching behavioral simulation in 'F:/Rishik/Github/Heisenbergs_Packet/Heisenbergs_Packet.sim/sim_1/behav/xsim'
INFO: [SIM-utils-51] Simulation object is 'sim_1'
INFO: [SIM-utils-54] Inspecting design source files for 'tb_heisenberg' in fileset 'sim_1'...
INFO: [USF-XSim-97] Finding global include files...
INFO: [USF-XSim-98] Fetching design files from 'sim_1'...
INFO: [USF-XSim-2] XSim::Compile design
INFO: [USF-XSim-61] Executing 'COMPILE and ANALYZE' step in 'F:/Rishik/Github/Heisenbergs_Packet/Heisenbergs_Packet.sim/sim_1/behav/xsim'
"xvlog --incr --relax -prj tb_heisenberg_vlog.prj"
INFO: [USF-XSim-69] 'compile' step finished in '1' seconds
INFO: [USF-XSim-3] XSim::Elaborate design
INFO: [USF-XSim-61] Executing 'ELABORATE' step in 'F:/Rishik/Github/Heisenbergs_Packet/Heisenbergs_Packet.sim/sim_1/behav/xsim'
Vivado Simulator 2018.2
Copyright 1986-1999, 2001-2018 Xilinx, Inc. All Rights Reserved.
Running: C:/Xilinx/Vivado/2018.2/bin/unwrapped/win64.o/xelab.exe -wto 7d72ea64a2604114b8805ed434d2d498 --incr --debug typical --relax --mt 2 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip --snapshot tb_heisenberg_behav xil_defaultlib.tb_heisenberg xil_defaultlib.glbl -log elaborate.log 
Using 2 slave threads.
Starting static elaboration
Completed static elaboration
WARNING: [XSIM 43-4127] File "F:/Rishik/Github/Heisenbergs_Packet/Heisenbergs_Packet.srcs/sim_1/new/tb_heisenberg.sv" Line 283 : The "System Verilog Property Declaration" is not supported yet for simulation. The statement will be ignored.
WARNING: [XSIM 43-4127] File "F:/Rishik/Github/Heisenbergs_Packet/Heisenbergs_Packet.srcs/sim_1/new/tb_heisenberg.sv" Line 289 : The "System Verilog Assertion" is not supported yet for simulation. The statement will be ignored.
INFO: [XSIM 43-4323] No Change in HDL. Linking previously generated obj files to create kernel
INFO: [USF-XSim-69] 'elaborate' step finished in '1' seconds
INFO: [USF-XSim-4] XSim::Simulate design
INFO: [USF-XSim-61] Executing 'SIMULATE' step in 'F:/Rishik/Github/Heisenbergs_Packet/Heisenbergs_Packet.sim/sim_1/behav/xsim'
INFO: [USF-XSim-98] *** Running xsim
   with args "tb_heisenberg_behav -key {Behavioral:sim_1:Functional:tb_heisenberg} -tclbatch {tb_heisenberg.tcl} -log {simulate.log}"
INFO: [USF-XSim-8] Loading simulator feature
Vivado Simulator 2018.2
Time resolution is 1 ps
source tb_heisenberg.tcl
# set curr_wave [current_wave_config]
# if { [string length $curr_wave] == 0 } {
#   if { [llength [get_objects]] > 0} {
#     add_wave /
#     set_property needs_save false [current_wave_config]
#   } else {
#      send_msg_id Add_Wave-1 WARNING "No top level signals found. Simulator will start without a wave window. If you want to open a wave window go to 'File->New Waveform Configuration' or type 'create_wave_config' in the TCL console."
#   }
# }
# run 1000ns
```

```text
============== tb_heisenberg START ==============

Running dx/obs/payload sweep...

CASE ID=1 | IN=0x000 | dx_req=1 | OBS=0x000 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=2 | IN=0xfff | dx_req=1 | OBS=0x000 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=3 | IN=0xa5a | dx_req=1 | OBS=0x000 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=4 | IN=0x369 | dx_req=1 | OBS=0x000 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=5 | IN=0x000 | dx_req=1 | OBS=0x001 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=6 | IN=0xfff | dx_req=1 | OBS=0x001 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=7 | IN=0xa5a | dx_req=1 | OBS=0x001 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=8 | IN=0x369 | dx_req=1 | OBS=0x001 | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=9 | IN=0x000 | dx_req=1 | OBS=0x00f | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=10 | IN=0xfff | dx_req=1 | OBS=0x00f | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=11 | IN=0xa5a | dx_req=1 | OBS=0x00f | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=12 | IN=0x369 | dx_req=1 | OBS=0x00f | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
CASE ID=13 | IN=0x000 | dx_req=1 | OBS=0x0ff | dx_act=1 | dp_act=12 | OUT=0x000 | OUT_V=0 | MODE=1 | PASS
INFO: [USF-XSim-96] XSim completed. Design snapshot 'tb_heisenberg_behav' loaded.
INFO: [USF-XSim-97] XSim simulation ran for 1000ns
```

In waveform viewers, you can literally **watch**:

- The packet spreading or collapsing across `lanes_out[11:0]`.
- The “observer” mask flipping bits and forcing the system to re‑allocate its uncertainty budget.
- The recovered payload stabilizing after a few cycles on the receive side.
![Heisenberg Packet Simulation](images/Heisenberg_waveform1.png)
![Heisenberg Packet Simulation Result](images/Heisenberg_waveform2.png)
---

## 7. Why this is fun (and useful)

This project started as a way to survive the cognitive dissonance of having **Quantum Mechanics** and **Digital Electronics** in the same semester.

It ended up being:

- A hands‑on way to learn **stochastic representations** (trade‑offs of precision vs structure).
- A concrete playground for **SerDes / gearbox design**: lane packing, validity masks, end‑to‑end timing.
- A mental model for **Heisenberg’s principle** that doesn’t live only in wavefunctions and integrals, but in something you can simulate and put on an FPGA.
    

Is it rigorous physics? No.

Is it a pretty good way to:
- Laugh a bit at how weird quantum mechanics is,
- While building something solid and synthesizable,
- And coming out with a deeper, more visual feel for both?

Absolutely.