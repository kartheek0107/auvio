// RUN: audio-opt %s | audio-opt | FileCheck %s

module {
    // CHECK-LABEL: func.func @gain(
    func.func @gain(%input: vector<128x2xf32>) {
        %output = audio.gain %input {gain = 0.5 : f32} : vector<128x2xf32>
        return
    }

    // CHECK-LABEL: func.func @audio_types(%arg0: !audio.custom<"10">)
    func.func @audio_types(%arg0: !audio.custom<"10">) {
        return
    }
}
