#version 330
in vec3 worldPosition;
in vec4 color;
uniform float sceneTime;
out vec4 finalColor;

void main() {
    // Flat geometric normals from the world-space position interpolant.
    vec3 normal = normalize(cross(dFdx(worldPosition), dFdy(worldPosition)));
    if (!gl_FrontFacing) normal = -normal;
    vec3 key = normalize(vec3(0.6, 0.85, 0.5));
    vec3 moving = normalize(vec3(cos(sceneTime * 0.8), 0.55, sin(sceneTime * 0.8)));
    float diffuse = max(dot(normal, key), 0.0);
    float rim = max(dot(normal, moving), 0.0);
    vec3 base = color.rgb;
    float peak = max(base.r, max(base.g, base.b));
    float emissive = smoothstep(0.62, 0.93, peak);
    vec3 shade = base * (0.32 + 0.58 * diffuse)
               + vec3(0.14, 0.08, 0.24) * rim
               + vec3(0.03, 0.14, 0.19) * max(normal.z, 0.0);
    shade = mix(shade, base * (0.88 + 0.12 * sin(sceneTime * 1.5)), emissive);
    float fog = smoothstep(14.0, 39.0, length(worldPosition.xz));
    finalColor = vec4(mix(shade, vec3(0.045, 0.055, 0.105), fog), color.a);
}
