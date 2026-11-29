#include <raylib.h>
#include <stddef.h>
#include <stdlib.h>

/* Separate ABI: primitive graphics operations only, no scene policy. */
static RenderTexture2D target;

int showcase_abi(void) { return 3; }

int showcase_open(int width, int height, const char *title, int fps) {
    InitWindow(width, height, title);
    if (!IsWindowReady()) return 0;
    target = LoadRenderTexture(width, height);
    if (!IsRenderTextureValid(target)) {
        CloseWindow();
        return 0;
    }
    SetTargetFPS(fps);
    return 1;
}

void showcase_close(void) {
    UnloadRenderTexture(target);
    CloseWindow();
}

int showcase_should_close(void) { return WindowShouldClose() ? 1 : 0; }

void showcase_begin(int r, int g, int b) {
    BeginTextureMode(target);
    ClearBackground((Color){r, g, b, 255});
}

void showcase_camera(float x, float y, float z,
                     float tx, float ty, float tz, float fov) {
    Camera3D camera = {
        .position = {x, y, z}, .target = {tx, ty, tz},
        .up = {0.0f, 1.0f, 0.0f}, .fovy = fov,
        .projection = CAMERA_PERSPECTIVE
    };
    BeginMode3D(camera);
}

void showcase_cube(float x, float y, float z, float w, float h, float d,
                   int r, int g, int b) {
    DrawCube((Vector3){x, y, z}, w, h, d, (Color){r, g, b, 255});
}

void showcase_end_3d(void) { EndMode3D(); }

void showcase_text(const char *text, int x, int y, int size,
                   int r, int g, int b) {
    DrawText(text, x, y, size, (Color){r, g, b, 255});
}

void showcase_end(void) {
    EndTextureMode();
    BeginDrawing();
    ClearBackground(BLACK);
    DrawTextureRec(target.texture,
                   (Rectangle){0, 0, (float)target.texture.width,
                               -(float)target.texture.height},
                   (Vector2){0, 0}, WHITE);
    EndDrawing();
}

/* Read the offscreen texture, not the ambiguous post-swap window buffer.
 * Decode the written PNG again to test the actual artifact. */
int showcase_capture(const char *path) {
    Image image = LoadImageFromTexture(target.texture);
    if (!IsImageValid(image)) return 0;
    ImageFlipVertical(&image);
    int written = ExportImage(image, path);
    UnloadImage(image);
    if (!written) return 0;

    Image decoded = LoadImage(path);
    if (!IsImageValid(decoded)) return 0;
    if (decoded.width != target.texture.width ||
        decoded.height != target.texture.height) {
        UnloadImage(decoded);
        return 0;
    }
    Color *pixels = LoadImageColors(decoded);
    if (!pixels) {
        UnloadImage(decoded);
        return 0;
    }
    size_t count = (size_t)decoded.width * (size_t)decoded.height;
    size_t distinct_from_first = 0;
    for (size_t i = 1; i < count; ++i) {
        if (pixels[i].r != pixels[0].r || pixels[i].g != pixels[0].g ||
            pixels[i].b != pixels[0].b) ++distinct_from_first;
    }
    UnloadImageColors(pixels);
    UnloadImage(decoded);
    return distinct_from_first >= 64 ? 1 : 0;
}

typedef struct {
    Shader shader;
    int time_location;
    int metallic_location;
    int roughness_location;
    int color_location;
    int camera_location;
} ShowcaseShader;

void *showcase_load_shader(const char *vertex, const char *fragment) {
    Shader shader = LoadShader(vertex, fragment);
    if (!IsShaderValid(shader)) return NULL;
    int time_location = GetShaderLocation(shader, "sceneTime");
    if (time_location < 0) {
        UnloadShader(shader);
        return NULL;
    }
    ShowcaseShader *handle = malloc(sizeof(*handle));
    if (!handle) {
        UnloadShader(shader);
        return NULL;
    }
    handle->shader = shader;
    handle->time_location = time_location;
    handle->metallic_location = GetShaderLocation(shader, "materialMetallic");
    handle->roughness_location = GetShaderLocation(shader, "materialRoughness");
    handle->color_location = GetShaderLocation(shader, "materialColor");
    handle->camera_location = GetShaderLocation(shader, "cameraPosition");
    return handle;
}

void showcase_unload_shader(void *ptr) {
    ShowcaseShader *handle = ptr;
    UnloadShader(handle->shader);
    free(handle);
}

void showcase_shader_begin(void *ptr, float time) {
    ShowcaseShader *handle = ptr;
    SetShaderValue(handle->shader, handle->time_location, &time, SHADER_UNIFORM_FLOAT);
    BeginShaderMode(handle->shader);
}

void showcase_shader_end(void) { EndShaderMode(); }

void showcase_material(void *ptr, float metallic, float roughness,
                       float r, float g, float b, float cx, float cy, float cz) {
    ShowcaseShader *h = ptr;
    float color[3] = {r,g,b}, camera[3] = {cx,cy,cz};
    if (h->metallic_location >= 0) SetShaderValue(h->shader,h->metallic_location,&metallic,SHADER_UNIFORM_FLOAT);
    if (h->roughness_location >= 0) SetShaderValue(h->shader,h->roughness_location,&roughness,SHADER_UNIFORM_FLOAT);
    if (h->color_location >= 0) SetShaderValue(h->shader,h->color_location,color,SHADER_UNIFORM_VEC3);
    if (h->camera_location >= 0) SetShaderValue(h->shader,h->camera_location,camera,SHADER_UNIFORM_VEC3);
}
void showcase_sphere(float x,float y,float z,float radius,int rings,int slices) {
    DrawSphereEx((Vector3){x,y,z},radius,rings,slices,WHITE);
}
