// RUN: audio-opt --audio-lower-magnitude-db %s | FileCheck %s

// CHECK-LABEL: func.func @features(
// CHECK-DAG: %[[TWENTY:.*]] = arith.constant dense<2.000000e+01> : vector<2xf64>
// CHECK-DAG: %[[EPS:.*]] = arith.constant dense<9.9999999999999998E-13> : vector<2xf64>
// CHECK: %[[WW:.*]] = arith.mulf %arg0, %arg0
// CHECK: %[[XX:.*]] = arith.mulf %arg1, %arg1
// CHECK: %[[YY:.*]] = arith.mulf %arg2, %arg2
// CHECK: %[[ZZ:.*]] = arith.mulf %arg3, %arg3
// CHECK: %[[WX:.*]] = arith.addf %[[WW]], %[[XX]]
// CHECK: %[[WXY:.*]] = arith.addf %[[WX]], %[[YY]]
// CHECK: %[[SUM:.*]] = arith.addf %[[WXY]], %[[ZZ]]
// CHECK: %[[NORM:.*]] = math.sqrt %[[SUM]]
// CHECK: %[[ADJUSTED:.*]] = arith.addf %[[NORM]], %[[EPS]]
// CHECK: %[[LOG:.*]] = math.log10 %[[ADJUSTED]]
// CHECK: %[[RESULT:.*]] = arith.mulf %[[LOG]], %[[TWENTY]]
// CHECK: return %[[RESULT]] : vector<2xf64>

func.func @features(
    %w: vector<2xf64>,
    %x: vector<2xf64>,
    %y: vector<2xf64>,
    %z: vector<2xf64>) -> vector<2xf64> {
  %result = audio.quaternion_magnitude_db %w, %x, %y, %z : vector<2xf64>
  return %result : vector<2xf64>
}

//CHECK-LABEL: func.func @two_mags(
//CHECK-NOT: audio.quaternion_magnitude_db
//CHECK-COUNT-2: math.log10
//CHECK-NOT: audio.quaternion_magnitude_db
//CHECK: return

func.func @two_mags(
    %a: vector<2xf64>, 
    %b: vector<2xf64>, 
    %c: vector<2xf64>, 
    %d: vector<2xf64>, 
    %e: vector<2xf64>, 
    %f: vector<2xf64>, 
    %g: vector<2xf64>, 
    %h: vector<2xf64> 
 ) -> (vector<2xf64>, vector<2xf64>){
    %first = audio.quaternion_magnitude_db %a, %b, %c, %d : vector<2xf64>
    %second = audio.quaternion_magnitude_db %e, %f, %g, %h : vector<2xf64>
    return %first, %second : vector<2xf64>, vector<2xf64>
}

// CHECK-LABEL: func.func @zero_input()
// CHECK-NOT: audio.quaternion_magnitude_db
// CHECK: return

func.func @zero_input() -> vector<2xf64>{
    %zero = arith.constant dense<0.0> : vector<2xf64>
    %result = audio.quaternion_magnitude_db %zero, %zero, %zero, %zero : vector<2xf64>
    return %result : vector<2xf64>
}