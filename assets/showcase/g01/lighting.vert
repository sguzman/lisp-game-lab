#version 330
in vec3 vertexPosition;
in vec4 vertexColor;
uniform mat4 mvp;
out vec3 worldPosition;
out vec4 color;
void main() {
    worldPosition = vertexPosition;
    color = vertexColor;
    gl_Position = mvp * vec4(vertexPosition, 1.0);
}
