# Tryin to understand wh I actually did in DQLCT.

```
 FrameData frame_signal_quaternion(const QuaternionArray& qsignal) {
        FrameData result;
        std::size_t fl = static_cast<std::size_t>(frame_length_);
        std::size_t hl = static_cast<std::size_t>(hop_length_);
        std::size_t N  = qsignal.size();

        for (std::size_t start = 0; start < N; start += hl) {
            QuaternionArray frame(fl);
            std::size_t copy_len = std::min(fl, N - start);

            // Copy available samples
            std::memcpy(frame.w(), qsignal.w() + start, copy_len * sizeof(double));
            std::memcpy(frame.x(), qsignal.x() + start, copy_len * sizeof(double));
            std::memcpy(frame.y(), qsignal.y() + start, copy_len * sizeof(double));
            std::memcpy(frame.z(), qsignal.z() + start, copy_len * sizeof(double));
            // Remaining samples are zero-padded (from construction)

            result.frames.push_back(std::move(frame));
            result.positions.push_back(start);
        }

        return result;
    }
```

1. Input: its takin in quaternion signal with N samples. Each sample has four components: w, x, y, and z. vr storing those components in separate double arrays.
2. Frame length and hop: currently defaults are 512 and 256. Each frame starts 256 samples after the previous one, so consecutive frames r  overlaping by 256 samples.
3. Copying: For each frame, the code allocates a QuaternionArray and uses four memcpy calls—one for each component—to copy the available samples into it.
4. End of signal: If < 512 samples remain, the code copies what is available. The remaining positions are intended to be 0-filled. We should verify that initialization when we write the correctness tests.
5. Frame positions: The loop starts frames at 0, hop, 2 × hop, ... while the start is less than N. So, for nonempty input, the number of frames is ceil(N / hop). Empty input produces no frames.
6. Parallel work: After framing, the pipeline processes frames independently using OpenMP. For the benchmark, we need to record the thread count because it affects timing.

```
Reference project:  Quaternion_icassp — confirm this is the desired version
Input:              exact file or deterministic generated signal — choose
Frame length:       512 samples — current default
Hop length:         256 samples — current default
Matrix type:        Fractional_45deg — current default
Precision:          double / f64
Thread count:       choose and record
Build type/flags:   record from the actual build

```

# DQLCT features sent to the model 

```
Input:   one DQLCT spectrum per frame
Output:  one decibel magnitude per frame and bin
Layout:  flat array, indexed as frame * n_bins + bin
Type:    double / f64
Formula: 20 * log10(quaternion_magnitude / ref + eps)
Defaults: ref = 1.0, eps = 1e-12

```