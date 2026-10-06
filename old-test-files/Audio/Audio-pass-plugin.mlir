// UNSUPPORTED: system-windows
// RUN: mlir-opt %s --load-pass-plugin=%audio_libs/StandalonePlugin%shlibext --pass-pipeline="builtin.module(audio-switch-bar-foo)" | FileCheck %s

module {
  // CHECK-LABEL: func @foo()
  func.func @bar() {
    return
  }

  // CHECK-LABEL: func @abar()
  func.func @abar() {
    return
  }
}
