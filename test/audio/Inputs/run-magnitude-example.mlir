func.func @main() -> f32{
    %w = arith.constant dense<3.0> : vector<1xf64>
    %x = arith.constant dense<4.0> : vector<1xf64>
    %y = arith.constant dense<0.0> : vector<1xf64>
    %z = arith.constant dense<0.0> : vector<1xf64>

    %result = audio.quaternion_magnitude_db %w, %x, %y, %z : vector<1xf64>
    %scalar = vector.extract %result[0] : f64 from vector<1xf64>
    %output = arith.truncf %scalar : f64 to f32
    return %output : f32
}