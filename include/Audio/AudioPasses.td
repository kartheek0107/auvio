//===- AudioPasses.td - Audio dialect passes -------*- tablegen -*-===//
//
// This file is licensed under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef AUDIO_PASS
#define AUDIO_PASS

include "mlir/Pass/PassBase.td"

def AudioLowerGain : Pass<"audio-lower-gain", "::mlir::ModuleOp"> {
  let summary = "Lowers audio.gain to vector multiplication.";
  let dependentDialects = ["::mlir::arith::ArithDialect"];
}

#endif // ALONE_PASS
