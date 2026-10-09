//RUN: audio-opt --verify-diagnostics %s

func.func @invalid_type(
    %w: vector<2xf32>,
    %x: vector<2xf32>,
    %y: vector<2xf32>,
    %z: vector<2xf32>) -> vector<2xf32>{
        // expected-error @+1 {{operand #0 must be vector of 64-bit float values}}
        %result = audio.quaternion_magnitude_db %w, %x, %y, %z : vector<2xf32>
        return %result : vector<2xf32>
    }