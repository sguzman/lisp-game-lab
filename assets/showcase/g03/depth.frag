#version 330
out vec4 finalColor;
void main() {
    // Store 24-bit depth in an RGBA8 color target rather than quantizing to
    // a single 8-bit red channel. gl_FragCoord.z is in [0,1].
    float d = min(gl_FragCoord.z, 1.0 - 1.0 / 16777216.0);
    vec3 encoded = fract(d * vec3(1.0, 256.0, 65536.0));
    encoded.xy -= encoded.yz / 256.0;
    finalColor = vec4(encoded, 1.0);
}
