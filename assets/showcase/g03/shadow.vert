#version 330
in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
uniform mat4 mvp;
uniform mat4 matModel;
uniform mat4 matNormal;
uniform mat4 lightViewProjection;
out vec3 worldPosition;
out vec3 worldNormal;
out vec4 lightClip;
out vec4 fragVertexColor;
void main() {
    vec4 world = matModel * vec4(vertexPosition, 1.0);
    worldPosition = world.xyz;
    worldNormal = normalize((matNormal * vec4(vertexNormal, 0.0)).xyz);
    lightClip = lightViewProjection * world;
    fragVertexColor = vertexColor;
    gl_Position = mvp * vec4(vertexPosition, 1.0);
}
