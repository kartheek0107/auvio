//===- audio-cap-demo.c - Simple demo of C-API -----------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM
// Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

// RUN: audio-capi-test 2>&1 | FileCheck %s

#include <stdio.h>

#include "Audio-c/Dialects.h"
#include "mlir-c/Dialect/Arith.h"
#include "mlir-c/IR.h"

int main(int argc, char **argv) {
  MlirContext ctx = mlirContextCreate();
  mlirDialectHandleRegisterDialect(mlirGetDialectHandle__arith__(), ctx);
  mlirDialectHandleRegisterDialect(mlirGetDialectHandle__audio__(), ctx);

  MlirModule module = mlirModuleCreateParse(
      ctx, mlirStringRefCreateFromCString("%0 = arith.constant dense<2.0> : vector<128x2xf32>\n"
                                          "%1 = audio.gain %0 {gain = 0.5 : f32} : vector<128x2xf32>\n"));
  if (mlirModuleIsNull(module)) {
    printf("ERROR: Could not parse.\n");
    mlirContextDestroy(ctx);
    return 1;
  }
  MlirOperation op = mlirModuleGetOperation(module);

  // CHECK: %[[C:.*]] = arith.constant dense<2.000000e+00> : vector<128x2xf32>
  // CHECK: audio.gain %[[C]] {gain = 5.000000e-01 : f32} : vector<128x2xf32>
  mlirOperationDump(op);

  mlirModuleDestroy(module);
  mlirContextDestroy(ctx);
  return 0;
}
