//===- AudioOps.td - Audio dialect ops -----------*- tablegen -*-===//
//
// This file is licensed under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef AUDIO_OPS
#define AUDIO_OPS

include "Audio/AudioTypes.td"
include "mlir/Interfaces/InferTypeOpInterface.td"
include "mlir/Interfaces/SideEffectInterfaces.td"

def Audio_GainOp : Audio_Op<"gain", [Pure,
                                             SameOperandsAndResultType]> {
    let summary = "Applies a gain to an audio block.";
    let description = [{

        This operation takes an input value and multiplies by a gain factor.

        Example:        

        ```mlir
        %0 = audio.gain %0 : i32
        ```
    }];

    let arguments = (ins VectorOfNonZeroRankOf<[F32]>:$input, F32Attr:$gain);
    let results = (outs VectorOfNonZeroRankOf<[F32]>:$output);

    let assemblyFormat = [{
        $input attr-dict `:` type($input)
    }];
}

def Audio_QuaternionMagnitudeDbOp : Audio_Op<"quaternion_magnitude_db" , [Pure, SameOperandsAndResultType]>{

    let summary = "Compute Quaternion magnitude in Db";
    let description = [{
        computes 20.0 * log10(norms[b] / ref + eps) elementwise.
        The initial operation uses ref = 1.0 and eps = 1e-12,
        matching the C++ reference defaults.
    }];

    let arguments = (ins
        VectorOfNonZeroRankOf<[F64]>:$w,
        VectorOfNonZeroRankOf<[F64]>:$x,
        VectorOfNonZeroRankOf<[F64]>:$y,
        VectorOfNonZeroRankOf<[F64]>:$z
    );

    let results = (outs VectorOfNonZeroRankOf<[F64]>:$output);

    let assemblyFormat = [{
        $w `,` $x `,` $y `,` $z attr-dict `:` type($w)
    }];

}

#endif // AUDIO_OPS