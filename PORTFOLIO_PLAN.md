# MLIR Audio: November 4–21, 2026 portfolio sprint

## Decision and assumptions

Build a small, measured compiler case study, not an audio framework. The central question is: **When does fusing a DSP producer into a neural-network tensor consumer reduce intermediate storage and improve CPU execution, and when does recomputation make it worse?**

There are 18 calendar days, including November 4 and November 21. This schedule assumes 6–8 focused hours per day (108–144 hours total), existing basic C++ and linear algebra knowledge, and November 21 as your own application deadline—not a verified PolyMage hiring deadline. If you cannot sustain that budget, reduce optimization breadth; do not drop correctness, reproducibility, or the report. This sprint can produce depth on a narrow vertical slice, not mastery of all compiler or hardware details. No plan guarantees an internship.

Daily budget: 4–5 hours implementation/experiments, 1 hour just-in-time study, 30 minutes evidence and notes, and 30 minutes interview/application work. Stop passive study after the allotted hour and use the concept immediately.

## What was actually inspected

Repository: `/home/kartheekbudime/mlir-audio`; remote: `https://github.com/kartheek0107/auvio.git`. HEAD inspected: `31bf043` (audio-lower-gain pass). The working tree was clean before this plan was added.

- `include/Audio/AudioOps.td` defines `audio.gain` over nonzero-rank f32 **vectors**, with a gain attribute. This is not yet a tensor pipeline.
- `lib/Audio/AudioPasses.cpp` broadcasts the gain into a dense constant and rewrites the operation to `arith.mulf`.
- `test/audio/lower-gain.mlir` checks textual IR using FileCheck. Its function discards the result; it does not establish numerical correctness.
- README still describes a standalone example. Both `test/Audio` and `test/audio` exist, and the gain example in the operation documentation does not match its actual constraints.
- Existing build directory contains `standalone-opt` and `standalone-translate`; no `audio-opt` binary was found there. A fresh project build and test run were NOT performed during planning. Do not interpret this inspection as a successful build.
- Existing LLVM build contains `mlir-opt`, `mlir-translate`, `llvm-lit`, and MLIR CMake configuration. `mlir-opt --version` actually returned `24.0.0git`, optimized with assertions. LLVM checkout HEAD inspected: `d9bcffd284812c3e29805af27d32fdedd82c5acc`. Confirm the binary/check-out relationship before pinning your reproducibility instructions.
- Execution host reports Intel Core Ultra 7 255H, AVX2/FMA capabilities, and about 30 GiB RAM. Use this accessible CPU as the initial target. Do not infer that every core has identical performance or cache characteristics.

## Why this is relevant to PolyMage

Their public careers page invites both employees and interns to email `careers@polymagelabs.com`, emphasizes strong systems/programming skills, and lists LLVM/MLIR, HPC, and ML/AI frameworks as desirable areas. It describes prior compiler experience as desirable; it does not establish a separate hard two-year internship cutoff. Verify current intake and your own eligibility directly.[16]

Their technology and compiler overview specifically discuss MLIR, polyhedral techniques, tiling, fusion, recomputation, locality, and shrinking intermediate tensors to bounded buffers. A project investigating these exact tradeoffs is a defensible fit. This is a fit inference, not knowledge of their private interview rubric.[17][18]

Do not claim your manually scheduled prototype reproduces PolyBlocks. Their documentation describes an automatic, analytical-model-driven compiler; your deliberately limited schedules are a learning experiment.[18]

## Freeze the project scope

Suggested title: **MLIR Audio: Cross-boundary DSP–Tensor Fusion on CPUs**.

Input is already-framed audio, not a microphone stream:

- X: static contiguous row-major `tensor<FxKxf32>` — F frames, K samples per frame.
- w: `tensor<Kxf32>` — supplied window coefficients.
- g: finite f32 gain.
- W: `tensor<KxNxf32>` — neural projection weights.
- b: `tensor<Nxf32>` — bias.
- Output Y: `tensor<FxNxf32>`.

Semantics, with explicit staged rounding in the reference:

    A[f,k] = X[f,k] * g
    D[f,k] = A[f,k] * w[k]
    S[f,n] = sum_k D[f,k] * W[k,n]
    Y[f,n] = relu(S[f,n] + b[n])

Use a finite synthetic-input numerical contract initially. Document f32 accumulation order, contraction policy, and tolerance; do not silently enable reassociation or fast-math. Do not fold the DSP into W as a substitute for demonstrating scheduling: keep runtime window/weight arguments and explain algebraic weight-folding as a distinct possible optimization with numerical and deployment tradeoffs.

The neural component is one inference layer, not a trained end-to-end audio model. No accuracy claims. An audio fixture is optional; numerical/compiler evidence is mandatory.

Architecture:

    audio.gain + audio.window, tensor semantics
          + linalg.matmul + bias + ReLU
        -> tensor-level scheduling / fusion
        -> bufferization and ownership handling
        -> memref / scf / arith / vector as appropriate
        -> LLVM dialect -> LLVM IR -> native CPU code

Port the current early vector-only gain contract to the chosen static tensor contract explicitly and update its tests; do not spend the sprint supporting a general union of arbitrary vectors and tensors. Define only two custom DSP operations. Use upstream Linalg for the neural layer rather than inventing an entire NN dialect.

Prefer established Transform dialect scheduling for the first implementation. Upstream's tutorial demonstrates matmul/bias/ReLU tiling and fusion; extend that with your DSP producer and your own negative cases, memory audits, and evaluation rather than presenting the tutorial as original research.[9][10]

Perform tensor tiling/fusion before bufferization where applicable. One-Shot Bufferize converts tensor semantics to memref semantics; it does not itself deallocate allocations. Use and test the appropriate ownership/deallocation path or an explicitly caller-owned workspace ABI.[7]

### Required variants

1. B0: simple staged C++ reference, numerical oracle and contextual timing.
2. B1: unfused MLIR baseline, standard cleanup/lowering, real intermediates confirmed in emitted IR.
3. B2: same MLIR pipeline with DSP-to-NN tiled fusion; keep comparable compiler options and cleanup.
4. B3: tiled/vectorized version of B2 if it is correct and stable.

An optional NumPy check is a second oracle, not the performance headline. A comparison with Python overhead does not establish compiler superiority. A vendor BLAS/framework comparison is optional context, not required and not a fair operator-by-operator attribution unless boundaries are matched.

### Out of scope until the core passes

FFT/STFT, mel filters, arbitrary FIR/convolution frontends, ONNX import, training, PyTorch integration, GPU kernels, ARM, quantization, dynamic shapes, multithreaded scheduling, a GUI, hard-real-time guarantees, and a general autotuner. Understand where these would fit; do not implement them all.

## Day-by-day plan

Each day's exit condition is mandatory. End each day with a passing checkpoint commit and a short experiment log, or an honest blocked checkpoint—never label failing work as passing.

### Day 1 — Wednesday, November 4: recover the baseline

Work: inventory template residue; establish the exact LLVM build/revision and compiler configuration; configure a fresh out-of-source project build, keeping the old directory intact. Build `audio-opt` and run the existing gain test and the project's intended test target. Fix only actual build/test blockers. Classify duplicate/stale template tests before removing anything. Pin the toolchain; do not rebuild all LLVM unless required.

Study: dialect/operation/pass, SSA use-def chain, TableGen-generated versus authored code. Explain the current gain lowering line by line.

Exit: a documented command builds the project, the intended baseline tests pass, and a saved gain before/after IR example is real tool output. If toolchain recovery consumes the day, stop expanding scope.

Fit task: draft a skills-gap checklist and one-page CV skeleton; record application availability, duration, location constraints, education, and contacts accurately.

### Day 2 — Thursday, November 5: specify and reference the workload

Work: write `docs/semantics.md`; implement the scalar staged C++ oracle with deterministic inputs. Specify ranks, shapes, layout, alias rules, output ownership, rounding/contraction, valid inputs, and unsupported cases. Make a tiny hand-checkable fixture and random cases. Decide on the runtime ABI early; caller-owned input/output is a good default.

Study: windowing, a dense inference layer, reduction initialization, f32 versus mathematical real arithmetic.

Exit: reference tests pass, a shape diagram exists, and you can explain why DSP and NN stages currently materialize intermediates. Freeze this workload for the sprint.

Fit task: practice a 90-second project pitch without inflated novelty/performance claims.

### Day 3 — Friday, November 6: tensor operations and verification

Work: port `audio.gain` to the selected static rank-2 f32 tensor contract; add `audio.window`. Reject incorrect ranks, element types, incompatible window length, and unsupported dynamic dimensions with useful diagnostics. Update the old vector test and inaccurate example. Keep the op surface minimal.

Study: traits versus custom verifiers, attributes versus operands, static shape invariants, purity.

Exit: positive parsing/printing tests and negative diagnostic tests pass. You can justify each verifier invariant.

Fit task: C++ RAII, references/ownership, move semantics, and why an MLIR Value is not its runtime tensor buffer.

### Day 4 — Saturday, November 7: lower DSP into structured tensor IR

Work: lower both audio ops to destination-style Linalg tensor operations using explicit indexing maps and valid output initialization. Build the complete projection/bias/ReLU module in standard IR. Ensure the pass declares generated dialect dependencies and the driver registers what the pipeline needs. Ensure unsupported audio operations cannot silently survive a pipeline advertised as fully lowering audio.

Study: iteration domains; parallel versus reduction iterators; broadcast maps; pattern rewriting versus legality-driven conversion.

Exit: FileCheck tests verify shapes/indexing/semantics, no audio operations remain after full DSP lowering, and unsupported inputs fail rather than quietly succeeding.

Fit task: draw the reduction dependence and state why applying ReLU before reduction completion is illegal.

### Day 5 — Sunday, November 8: native end-to-end execution

Work: bufferize and lower the unfused module through the existing LLVM toolchain; link to a minimal C++ runner. Pass runtime data through the real ABI and return an observable output. Use explicit buffers/descriptors as required; do not guess the memref ABI. Validate every stage and final output against B0.

Study: ranked memref descriptor, allocated/aligned pointers, offset, sizes, strides, calling conventions.

Exit: one command compiles and executes B1 and compares all output elements to B0 across several shapes. Compilation time is separate from execution time.

Gate: if this is not working, spend November 9 recovering it. Defer vectorization; do not start a second backend.

### Day 6 — Monday, November 9: ownership, copies, and lifetime

Work: save tensor and post-bufferization IR. Account for every alloc, dealloc, subview, and copy in the kernel. Trace whether output is caller-owned or transferred to the caller. Add repeated-call tests, sentinel checks around buffers, and a supported memory-safety tool run; explicitly record if generated code lacks sanitizer instrumentation. Compare buffers, not just process RSS.

Study: alias versus copy; read-after-write conflicts; in-place legality; escaping versus scratch storage; stack versus heap. One-Shot Bufferize alone does not handle deallocation.[7]

Exit: `docs/memory.md` has a buffer/lifetime table with evidence and no known leaks or output clobber. Unknown alias patterns must be rejected/documented, not assumed safe.

Fit task: explain one actual unexpected copy and how you diagnosed it.

### Day 7 — Tuesday, November 10: trustworthy baseline measurement

Work: build the native timing harness before optimizing. Fix shapes/seeds, repetitions, warmups, and allocation policy. Use checksums/output validation to prevent dead work. Time kernel-only and end-to-end separately where allocation/copy policies differ. Record toolchain, flags, CPU affinity/core choice, power mode if known, and process contention.

Study: latency versus throughput; warm cache versus cold cache; timer overhead; measurement distributions; hybrid-core noise.

Exit: B0/B1 raw CSV or JSON, a benchmark README, and repeat runs with understandable variation. Do not force a speedup target.

Fit task: read the public PolyBlocks compiler overview; summarize three relevant ideas and one difference from your prototype.[18]

### Day 8 — Wednesday, November 11: fuse the DSP producer into the NN schedule

Work: prototype a tensor-level tiled schedule that fuses the window/gain producer into the projection's containing loop. Start with row tiling that keeps the output-feature dimension whole to avoid gratuitous producer recomputation. Use established Transform/Linalg APIs rather than writing a scheduler from scratch. Preserve B1 and dump actual pre-/post-bufferization IR.

Study: producer-consumer fusion, slice computation, dominance, use counts, and transform handle invalidation.[9]

Exit: B2 runs correctly and shows the DSP intermediate removed or bounded to a tile rather than a full F-by-K allocation. Merely fusing gain and window with each other is NOT the cross-boundary milestone.

### Day 9 — Thursday, November 12: prove fusion is legal

Work: add negative/regression tests for an extra consumer of the DSP result, incompatible shapes, unsupported layouts, and any unsupported alias pattern. Verify the original producer is retained when another consumer needs it. Test tail tiles and biased/negative values. Explain reduction boundaries and where bias/ReLU legally execute.

Study: affine dependence basics; flow/anti/output dependences; why eliminating a producer requires accounting for every use.

Exit: the fused pipeline is numerically correct, unsafe transformations are rejected or safely bypassed, and tests prove real DSP-to-NN fusion. An NN-epilogue-only optimization is a clearly labeled fallback, not the original claim.

Gate: if cross-boundary fusion is still blocked, reserve November 13 for it and drop advanced SIMD/reduction tiling. Do not pretend the central result exists.

### Day 10 — Friday, November 13: cache tiling and recomputation

Work: compare a small fixed set of row/output-feature tile sizes. Inspect whether output-feature tiling recomputes DSP tiles and whether reduction tiling changes accumulation behavior. Choose a small bounded scratch strategy, explicitly accounting for tails. Save one schedule that loses as well as one that wins or uses less memory.

Study: working-set estimates, spatial/temporal locality, cache capacity versus associativity, recomputation versus materialization. Treat cache-fit arithmetic as a model, not proof of residency.

Exit: a table connects tile choice to scratch bytes, recomputation, and observed timing. No brute-force autotuner.

Fit task: derive the iteration domain and access maps for your exact workload on paper.

### Day 11 — Saturday, November 14: SIMD, or strengthen the core

Work: vectorize an appropriate contiguous dimension using established transformations; inspect LLVM IR AND assembly. Test both aligned-friendly and remainder sizes. Do not assume an MLIR vector type equals one hardware instruction. The host reports AVX2; that makes 256-bit f32 vectors a candidate, not a guarantee that every generated instruction or best schedule uses that width.

Study: contiguous accesses, vector loads, masks/tails, register pressure, spills, FMA and floating-point policy.

Exit: either a correct B3 with assembly evidence and comparisons, or a documented failed experiment and a stronger B2. If earlier gates slipped, this day is explicitly reclaimable.

Fit task: explain a concrete vector load and one assembly instruction from your own output.

### Day 12 — Sunday, November 15: input robustness and ABI hardening

Work: test F/K/N tails, unity/negative/zero gain, all-zero input, negative preactivations, random seeds, and large finite inputs within your numerical contract. Test shape/stride rejection at the external boundary. Exercise repeated invocation, output reuse, and buffer sentinels. Document NaN/Inf/signed-zero behavior as unsupported or explicitly tested.

Study: reduction error, absolute/relative tolerance near zero, UB from uninitialized accumulators or invalid alignment assumptions.

Exit: B1/B2 and B3 if retained pass the same correctness matrix. Report maximum error; tolerances are fixed by contract, not loosened until tests pass.

Fit task: a short mock debugging explanation: symptom, minimized reproducer, cause, fix, regression.

### Day 13 — Monday, November 16: complete evaluation and ablations

Work: benchmark the 12 main configurations from F in {1,32,256}, K in {128,512}, N in {16,64}; use additional non-multiple shapes for correctness/tail timing. Run the same harness for B1/B2/B3. Compare fusion alone, tiling changes, and vectorization separately where supported. Recheck machine contention and keep raw output.

Study: FLOPs, logical bytes versus measured DRAM traffic, arithmetic intensity, roofline reasoning and its limits.

Exit: reproducible tables/plots of latency distributions, speedups/slowdowns, allocation behavior, and correctness. Mark traffic as estimated unless supported by actual counters; an IR copy count is not a DRAM-byte measurement.

Fit task: seek brief technical feedback from one relevant engineer or compiler community with a minimal concrete question. Do not mass-message or request a referral without evidence.

### Day 14 — Tuesday, November 17: explain the results; freeze features

Work: write `docs/performance.md` and `docs/design.md`: pipeline, schedules, legality restrictions, buffer-lifetime diagram, assembly excerpt, results, and failures. Audit whether baseline and optimized cases differ only in claimed transformations. Account for actual peak live scratch and loop execution counts, not just the number of alloc instructions.

Study: distinguish memory-bound, compute-bound, call-overhead-bound, and measurement-noise-limited cases using evidence.

Exit: every performance claim traces to a command, input, artifact, and raw result. State honestly if lower scratch memory did not improve latency. Feature freeze starts tonight.

Fit task: first complete CV and application draft using placeholders for any unmeasured result.

### Day 15 — Wednesday, November 18: clean reproducibility and outside review

Work: build/test from a clean build directory using only documented inputs. Pin actual compatible LLVM revision and dependencies; include recorded commands and test target. Add lightweight CI for what it can honestly run, preferably against a reusable pinned toolchain rather than a full LLVM rebuild per commit. Remove template residue and clarify licenses/attribution. Ask someone to follow the README if possible.

Study: reproducible builds; generated versus tracked files; what CI does and does not validate.

Exit: a fresh-checkout-style run completes with no hidden local paths. If hosted CI cannot be validated, mark it unverified instead of advertising a green badge. Internal clean-room reproduction is mandatory; external review is helpful, not under your control.

Fit task: rehearse the project tour once without notes, identifying any explanation you cannot defend.

### Day 16 — Thursday, November 19: portfolio and interview evidence

Work: finish the problem-first README; record a 3–5 minute demo from high-level IR through transformed IR to executable results. Prepare a concise technical report and one diagram. Practice explaining a copy, a legality constraint, a disappointing result, and your original contribution versus reused infrastructure.

Exit: a reviewer can reproduce the main result and understand the contribution without watching a long tutorial. No benchmark claim depends on the video alone.

Fit task: rehearse C++ ownership; SSA/dominance; loops/affine maps; caches/SIMD; GEMM/reductions; basic arrays/hash maps/graphs and complexity. This is a preparation recommendation, not a verified company interview syllabus.

### Day 17 — Friday, November 20: adversarial review and release candidate

Work: pretend to review a stranger's repository. Run every documented command; check result consumption, allocation parity, counter availability, all pass flags, clean-tree tests, diagrams, licenses, and performance units. Fix only bugs/docs. Prepare a release candidate and source-archive/repository link. No major features.

Exit: all supported cases pass; limitations are visible; tables match raw data; application materials contain only verified achievements. If remote CI or releases are published, read back the exact remote target before declaring success.

Fit task: finalize the email and CV; replace placeholders with actual measurements or omit them.

### Day 18 — Saturday, November 21: submit

Work: final smoke test, final version/tag after verification, final README/report check, and verify all externally shared repository/demo/report links as a reader. Send the application yourself unless explicitly delegating sending. Keep the concise message below. Record what you sent.

Exit: the application is actually sent, not merely drafted. No feature work today. If the project misses its central fusion milestone, describe the narrower achieved result accurately and submit that rather than fabricated completion.

## Evidence and acceptance checklist

Required before calling the project portfolio-ready:

- [ ] One specified DSP-to-neural-layer workload executes as native code.
- [ ] Custom DSP operations lower into structured standard tensor IR.
- [ ] B1 and B2 are distinct executable artifacts with the same semantics and comparable options.
- [ ] The central DSP-to-NN fusion is demonstrated in emitted IR; otherwise title/scope honestly downgraded.
- [ ] Numerical tests compare all outputs across shape/tail/seed cases, with a fixed error contract.
- [ ] A negative transformation case is tested and explained.
- [ ] Allocation, ownership, copies, live scratch, and ABI constraints are documented.
- [ ] Native runtime benchmarking consumes results and excludes compilation from kernel timing.
- [ ] Raw measurements and reproduction commands are checked in; no invented speedup target.
- [ ] At least one optimization tradeoff or losing case is analyzed.
- [ ] A clean documented build/test/reproduce run succeeds.
- [ ] README, design note, performance report, short demo, and one-page CV are complete.

Minimum useful repository organization (create only when needed):

    docs/semantics.md, design.md, memory.md, performance.md
    examples/                 # actual IR workload and before/after snapshots
    runtime/                  # reference, ABI adapter, runner
    benchmarks/               # harness/configuration/raw data/plots
    scripts/                  # build/test/reproduce entry points
    test/                     # positive/negative IR and numerical tests

## How to become a stronger internship candidate alongside the project

1. **Make systems competence visible.** Prefer one deeply explained bug, one buffer-lifetime diagram, one legality test, and one honest ablation over adding more dialect operations. This is my recommendation based on the public focus, not an official ranking.[16][17]
2. **Build polyhedral literacy, not a polyhedral compiler.** Explain domains, affine accesses, dependences, interchange and tiling legality using your own loop nest. Relate your bounded intermediate to PolyBlocks' published priorities without claiming equivalence.[17][18]
3. **Read selectively.** Use the MLIR bufferization guide and Transform tutorial for implementation.[7][9]
   Read PolyBlocks' introduction/overview and the paper linked from its documentation.[13][18]
   Write a one-page comparison: what they optimize automatically, what you schedule manually, and what evidence supports each result.
4. **Open-source contribution is a bonus, not a new deadline.** If the sprint uncovers a real upstream bug or misleading example, submit a minimized reproducer or small test/docs patch. Do not spend days manufacturing a PR, claim an unmerged patch was accepted, or make project completion depend on review latency.
5. **Obtain one concrete review.** Around November 16, ask a focused question such as whether a particular retained copy is necessary; attach minimized IR and your reasoning. Technical dialogue is stronger than asking strangers to evaluate an unfinished whole project.
6. **Prepare to own the implementation.** You may use AI and upstream APIs, but you should be able to trace the lowering, explain each buffer, change a tile size, diagnose an invalid transform, and rerun a benchmark without relying on generated explanations. Attribute reused code/tutorials.
7. **Apply through the listed channel.** Email `careers@polymagelabs.com`; state internship dates/duration, education, relevant skills, and Bengaluru/remote constraints accurately. The careers page invites interns, but it does not guarantee an open slot for your dates, a reply, or a particular selection process.[16]
8. **Keep the outreach precise.** Optional brief inquiry once a working baseline exists; main evidence-backed application November 21. If no response, one polite follow-up after roughly a working week is a proposed etiquette choice, not a company policy. Avoid simultaneous repetitive messages to the entire team.

Suggested application email (replace every bracket; never send fictional numbers):

    Subject: Compiler/MLIR internship — DSP–tensor fusion portfolio — [Name]

    Hello PolyMage Labs team,

    I am [degree/year/institution], available for an internship from [date]
    for [duration], with [location constraints].

    I built an MLIR CPU compiler prototype for windowing/gain followed by a
    neural projection layer. I implemented [actual operations/lowering],
    [actual cross-boundary schedule], and a correctness/benchmark harness.
    On [exact CPU and workload], [one measured result, including a slowdown
    or scratch-memory reduction if that is the real finding].

    Your published work on fusion, tiling, recomputation, and bounded
    intermediate storage is closely related to the questions I explored.

    Repository: [link]
    Technical report / reproducible results: [link]
    Short demo: [link]
    CV: [attached]

    Are you considering compiler/MLIR interns for [availability]?

    Regards,
    [Name]

CV bullet pattern: “Implemented [actual lowering/schedule] for [precise supported workload]; validated across [actual tests]; measured [actual result] against [baseline] on [hardware], with [important caveat].”

## Anti-slip rules

- Use tomorrow's first block to resolve a missed core gate; cut stretch work, not evidence.
- If a build blocks progress for two focused hours, save exact commands/errors and make a minimal reproducer before seeking help. Do not hop toolchain versions repeatedly.
- Do not promise zero allocations, hard real-time, cache residency, universal speedup, trained-model accuracy, or portability you have not demonstrated.
- An allocation inside a loop can execute many times. Fewer static alloc ops do not prove lower peak memory or lower allocation overhead.
- Fusion can reduce memory while recomputation makes it slower. Preserve this result if observed.
- If only B1 plus NN epilogue fusion is completed, retitle the project to reflect that narrower result; the DSP-to-NN optimization is not complete.
- No major features after November 17; no experiments that jeopardize submission after November 19.

## Sources

[7] https://mlir.llvm.org/docs/Bufferization
[9] https://mlir.llvm.org/docs/Tutorials/transform/Ch1
[10] https://mlir.llvm.org/docs/Tutorials/transform/Ch2
[13] https://docs.polymagelabs.com
[16] https://polymagelabs.com/career
[17] https://polymagelabs.com/technology
[18] https://docs.polymagelabs.com/compiler-overview.html
