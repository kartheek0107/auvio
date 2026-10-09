# DQLCT pipeline baseline

## Purpose

Measure the memory and time used by the existing C++ DQLCT speech pipeline.
This is an initial baseline, not yet the planned PyTorch-boundary benchmark.

## Workload

- Reference project: Quaternion_icassp
- Input: generated signal, 1,000 seconds
- Sample rate: 16,000 Hz
- Samples: 16,000,000
- Frame length: 512
- Hop length: 256
- Frames: 62,500
- Matrix: Fractional_45deg
- Precision: double / f64
- Threads: 4

## Command

    OMP_NUM_THREADS=4 /usr/bin/time -v \
      build/dqlct_hpc --quick \
      --frame-length 512 --hop-length 256 --threads 4

## Observed result

- Whole-command elapsed time: 7.45 s
- Peak resident memory: 5,455,040 KiB, approximately 5.2 GiB
- Exit status: 0
- Maximum reported reconstruction error: 2.83595e-14
- Number of measured runs: 1

## What this run includes

The speech pipeline includes quaternion feature extraction, framing,
forward and inverse DQLCT, reconstruction, and validation. It does not
include PyTorch.

## Observation and hypothesis

Memory use was substantial for the 1,000-second input. The implementation
retains frame data and per-frame results, which may contribute to the peak.

If memory scales roughly linearly with duration, a 10,000-second input will cause OOM.

## Next measurements

- Repeat the same run to assess timing variability.
- Measure peak memory at several shorter durations.
- Attribute memory to framing, spectra, reconstruction, and other data.
- Build a forward-DQLCT → feature → PyTorch baseline separately.


## Memory Growth 

| Input duration | Peak resident memory | Wall time |
|---:|---:|---:|
| 100 seconds | 550,064 KiB ≈ **0.52 GiB** | 0.76 s |
| 1,000 seconds | 5,455,040 KiB ≈ **5.20 GiB** | 7.45 s |
| 10,000 seconds | **Observed OOM** | Not completed |