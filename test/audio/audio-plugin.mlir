// UNSUPPORTED: system-windows
// RUN: mlir-opt %s --load-dialect-plugin=%audio_libs/AudioPlugin%shlibext --pass-pipeline="builtin.module(audio-lower-gain)" | FileCheck %s

module {
  // CHECK-LABEL: func.func @gain()
  func.func @gain() {
    return
  }

  // CHECK-LABEL: func @audio_types(%arg0: !audio.custom<"10">)
  func.func @audio_types(%arg0: !audio.custom<"10">) {
    return
  }
}
