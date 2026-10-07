// UNSUPPORTED: system-windows
// RUN: mlir-opt %s --load-pass-plugin=%audio_libs/AudioPlugin%shlibext --pass-pipeline="builtin.module(audio-lower-gain)" | FileCheck %s

module {
  // CHECK-LABEL: func.func @gaiin()
  func.func @gaiin() {
    return
  }
}
