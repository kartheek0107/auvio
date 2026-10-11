// RUN: audio-opt --audio-lower-magnitude-db --convert-math-to-libm --convert-vector-to-llvm --convert-arith-to-llvm --convert-func-to-llvm --reconcile-unrealized-casts %s -o %t
// RUN: mlir-runner %t -e main -entry-point-result=f32 | FileCheck %s --check-prefix=NONTRIVIAL
// RUN: mlir-runner %t -e unit -entry-point-result=f32 | FileCheck %s --check-prefix=UNIT
// RUN: mlir-runner %t -e zero -entry-point-result=f32 | FileCheck %s --check-prefix=ZERO

// NONTRIVIAL: 1.397940e+01
// UNIT: {{8\.[0-9]+e-12}}
// ZERO: -2.400000e+02

func.func @unit() -> f32 {
  %w = arith.constant dense<1.0> : vector<1xf64>
  %x = arith.constant dense<0.0> : vector<1xf64>
  %zero = arith.constant dense<0.0> : vector<1xf64>

  %result = func.call @calculate(%w, %x, %zero, %zero)
      : (vector<1xf64>, vector<1xf64>,
         vector<1xf64>, vector<1xf64>) -> f32
  return %result : f32
}

func.func @zero() -> f32 {
  %zero = arith.constant dense<0.0> : vector<1xf64>

  %result = func.call @calculate(%zero, %zero, %zero, %zero)
      : (vector<1xf64>, vector<1xf64>,
         vector<1xf64>, vector<1xf64>) -> f32
  return %result : f32
}

func.func @calculate(
    %w: vector<1xf64>,
    %x: vector<1xf64>,
    %y: vector<1xf64>,
    %z: vector<1xf64>) -> f32 {
  %result = audio.quaternion_magnitude_db %w, %x, %y, %z
      : vector<1xf64>
  %scalar = vector.extract %result[0] : f64 from vector<1xf64>
  %output = arith.truncf %scalar : f64 to f32
  return %output : f32
}

func.func @main() -> f32 {
  %w = arith.constant dense<3.0> : vector<1xf64>
  %x = arith.constant dense<4.0> : vector<1xf64>
  %zero = arith.constant dense<0.0> : vector<1xf64>

  %result = func.call @calculate(%w, %x, %zero, %zero)
      : (vector<1xf64>, vector<1xf64>,
         vector<1xf64>, vector<1xf64>) -> f32
  return %result : f32
}