// RUN: audio-opt --audio-lower-gain %s | FileCheck %s

func.func @gain(%input: vector<128x2xf32>) -> vector<128x2xf32>{
  // CHECK-LABEL: func.func @gain
  // CHECK: %[[GAIN:.*]] = arith.constant dense<5.000000e-01> : vector<128x2xf32>
  // CHECK: %[[RESULT:.*]] = arith.mulf %arg0, %[[GAIN]] : vector<128x2xf32>
  // CHECK: return %[[RESULT]] : vector<128x2xf32>
  %output = audio.gain %input {gain = 0.5 : f32} :
    vector<128x2xf32>
  return %output : vector<128x2xf32>
}