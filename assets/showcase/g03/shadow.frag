#version 330
in vec3 worldPosition;
in vec3 worldNormal;
in vec4 lightClip;
in vec4 fragVertexColor;
uniform sampler2D shadowMap;
uniform vec3 lightDirection;
uniform float shadowBias;
uniform vec3 materialColor;
out vec4 finalColor;
float decodeDepth(vec3 packedDepth) {
    return dot(packedDepth, vec3(1.0, 1.0 / 256.0, 1.0 / 65536.0));
}
float visibility(vec3 normal) {
    vec3 p = lightClip.xyz / lightClip.w * 0.5 + 0.5;
    if (any(lessThan(p, vec3(0.0))) || any(greaterThan(p, vec3(1.0)))) return 1.0;
    float bias = max(shadowBias * (1.0 - dot(normal, normalize(lightDirection))), shadowBias * 0.2);
    vec2 texel = 1.0 / vec2(textureSize(shadowMap, 0));
    float lit = 0.0;
    for (int x = -1; x <= 1; ++x)
        for (int y = -1; y <= 1; ++y)
            lit += p.z - bias <= decodeDepth(texture(shadowMap, p.xy + vec2(x,y)*texel).rgb) ? 1.0 : 0.0;
    return lit / 9.0;
}
void main() {
    vec3 n = normalize(worldNormal);
    float diffuse = max(dot(n, normalize(lightDirection)), 0.0);
    vec3 ambient = vec3(0.19, 0.23, 0.32);
    vec3 sunlight = vec3(1.0, 0.84, 0.62);
    finalColor = vec4(materialColor * (ambient + sunlight * diffuse * visibility(n)), fragVertexColor.a);
}
