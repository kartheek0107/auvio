//RUN: audio-opt %s | FileCheck %s

//CHECK-LABEL: func.func @features(
//CHECK: audio.quaternion_magnitude_db
//CHECK: return
func.func @features(
    %w: vector<2xf64>,
    %x: vector<2xf64>,
    %y: vector<2xf64>,
    %z: vector<2xf64>) -> vector<2xf64>{
        %result = audio.quaternion_magnitude_db %w, %x, %y, %z : vector<2xf64>
        return %result : vector<2xf64>
    }