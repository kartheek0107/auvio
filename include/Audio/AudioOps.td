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

#endif // AUDIO_OPS
