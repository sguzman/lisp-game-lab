#include <raylib.h>
#include <raymath.h>
#include <rlgl.h>
#include <stddef.h>
#include <stdlib.h>

/* Separate ABI: primitive graphics operations only, no scene policy. */
static RenderTexture2D target;
static RenderTexture2D shadow_target;
static int shadow_target_ready = 0;
static Model material_sphere;
static Model shadow_cube_model;
static Shader shadow_cube_default_shader;
static int shadow_cube_ready = 0;
static Shader material_default_shader;
static int material_sphere_ready = 0;

int showcase_abi(void) { return 4; }

int showcase_open(int width, int height, const char *title, int fps) {
    InitWindow(width, height, title);
    if (!IsWindowReady()) return 0;
    target = LoadRenderTexture(width, height);
    if (!IsRenderTextureValid(target)) {
        CloseWindow();
        return 0;
    }
    material_sphere = LoadModelFromMesh(GenMeshSphere(1.0f, 40, 64));
    if (material_sphere.meshCount < 1 || material_sphere.materialCount < 1) {
        UnloadRenderTexture(target);
        CloseWindow();
        return 0;
    }
    material_default_shader = material_sphere.materials[0].shader;
    material_sphere_ready = 1;
    shadow_cube_model = LoadModelFromMesh(GenMeshCube(1.0f, 1.0f, 1.0f));
    if (shadow_cube_model.meshCount < 1 || shadow_cube_model.materialCount < 1) {
        UnloadModel(material_sphere);
        material_sphere_ready = 0;
        UnloadRenderTexture(target);
        CloseWindow();
        return 0;
    }
    shadow_cube_default_shader = shadow_cube_model.materials[0].shader;
    shadow_cube_ready = 1;
    SetTargetFPS(fps);
    return 1;
}

/* Shadow map is an independently owned render target. A failed allocation leaves
 * the existing showcase render target untouched. */
int showcase_shadow_create(int size) {
    if (size < 64 || size > 4096 || shadow_target_ready) return 0;
    shadow_target = LoadRenderTexture(size, size);
    if (!IsRenderTextureValid(shadow_target)) return 0;
    shadow_target_ready = 1;
    return 1;
}

void showcase_shadow_destroy(void) {
    if (shadow_target_ready) {
        UnloadRenderTexture(shadow_target);
        shadow_target_ready = 0;
    }
}

int showcase_shadow_begin(void) {
    if (!shadow_target_ready) return 0;
    BeginTextureMode(shadow_target);
    ClearBackground(WHITE);
    return 1;
}

void showcase_shadow_end(void) {
    if (shadow_target_ready) EndTextureMode();
}

void showcase_close(void) {
    showcase_shadow_destroy();
    if (shadow_cube_ready) {
        UnloadModel(shadow_cube_model);
        shadow_cube_ready = 0;
    }
    if (material_sphere_ready) {
        UnloadModel(material_sphere);
        material_sphere_ready = 0;
    }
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

/* G03 shaders do not require G02's sceneTime uniform. Keep the
 * existing G02 loader strict; this entry point has a separate contract. */
void *showcase_shadow_load_shader(const char *vertex, const char *fragment) {
    Shader shader = LoadShader(vertex, fragment);
    if (!IsShaderValid(shader)) return NULL;
    ShowcaseShader *handle = calloc(1, sizeof(*handle));
    if (!handle) {
        UnloadShader(shader);
        return NULL;
    }
    handle->shader = shader;
    handle->time_location = -1;
    handle->metallic_location = -1;
    handle->roughness_location = -1;
    handle->color_location = -1;
    handle->camera_location = -1;
    return handle;
}

/* Fail fast if the driver silently substitutes a fallback shader or
 * optimizes away a required receiver uniform. */
int showcase_shadow_validate(void *ptr, int receiver) {
    if (!ptr) return 0;
    ShowcaseShader *handle = ptr;
    if (!IsShaderValid(handle->shader)) return 0;
    if (receiver) {
        return GetShaderLocation(handle->shader, "shadowMap") >= 0 &&
               GetShaderLocation(handle->shader, "lightViewProjection") >= 0 &&
               GetShaderLocation(handle->shader, "lightDirection") >= 0 &&
               GetShaderLocation(handle->shader, "shadowBias") >= 0;
    }
    return GetShaderLocation(handle->shader, "mvp") >= 0;
}

/* Bind the color-encoded depth pass as a sampler for G03's receiver shader.
 * The shadow render target must exist and not be active while sampling. */
int showcase_shadow_bind(void *ptr) {
    if (!ptr || !shadow_target_ready) return 0;
    ShowcaseShader *handle = ptr;
    int location = GetShaderLocation(handle->shader, "shadowMap");
    if (location < 0) return 0;
    SetShaderValueTexture(handle->shader, location, shadow_target.texture);
    return 1;
}

/* G03 draws a mesh rather than raylib's immediate-mode DrawCube:
 * DrawModelEx supplies matModel, matNormal and vertex normals. */
void showcase_shadow_cube(void *ptr, float x, float y, float z,
                          float w, float h, float d, int r, int g, int b) {
    if (!ptr || !shadow_cube_ready) return;
    ShowcaseShader *handle = ptr;
    shadow_cube_model.materials[0].shader = handle->shader;
    int color_location = GetShaderLocation(handle->shader, "materialColor");
    if (color_location >= 0) {
        float color[3] = {r/255.0f, g/255.0f, b/255.0f};
        SetShaderValue(handle->shader, color_location, color, SHADER_UNIFORM_VEC3);
    }
    DrawModelEx(shadow_cube_model, (Vector3){x,y,z},
                (Vector3){0,1,0}, 0.0f, (Vector3){w,h,d}, WHITE);
}

/* G03: shader mode without G02-specific time uniforms. */
void showcase_shadow_shader_begin(void *ptr) {
    if (!ptr) return;
    ShowcaseShader *handle = ptr;
    BeginShaderMode(handle->shader);
}

/* Configure the receiver shader from the same light camera as the
 * depth pass. MatrixMultiply(view, projection) follows raylib's convention. */
int showcase_shadow_light(void *ptr, float x, float y, float z, float bias) {
    if (!ptr) return 0;
    ShowcaseShader *handle = ptr;
    int matrix_location = GetShaderLocation(handle->shader, "lightViewProjection");
    int direction_location = GetShaderLocation(handle->shader, "lightDirection");
    int bias_location = GetShaderLocation(handle->shader, "shadowBias");
    if (matrix_location < 0 || direction_location < 0 || bias_location < 0) return 0;
    Vector3 light = {x, y, z};
    Matrix view = MatrixLookAt(light, (Vector3){0, 1, 0}, (Vector3){0, 1, 0});
    Matrix projection = MatrixPerspective(75.0 * DEG2RAD, 1.0, RL_CULL_DISTANCE_NEAR, RL_CULL_DISTANCE_FAR);
    Matrix light_matrix = MatrixMultiply(view, projection);
    Vector3 direction = Vector3Normalize(light);
    float direction_data[3] = {direction.x, direction.y, direction.z};
    SetShaderValueMatrix(handle->shader, matrix_location, light_matrix);
    SetShaderValue(handle->shader, direction_location, direction_data, SHADER_UNIFORM_VEC3);
    SetShaderValue(handle->shader, bias_location, &bias, SHADER_UNIFORM_FLOAT);
    return 1;
}

void showcase_unload_shader(void *ptr) {
    ShowcaseShader *handle = ptr;
    if (shadow_cube_ready && shadow_cube_model.materials[0].shader.id == handle->shader.id)
        shadow_cube_model.materials[0].shader = shadow_cube_default_shader;
    if (material_sphere_ready && material_sphere.materials[0].shader.id == handle->shader.id)
        material_sphere.materials[0].shader = material_default_shader;
    UnloadShader(handle->shader);
    free(handle);
}

void showcase_shader_begin(void *ptr, float time) {
    ShowcaseShader *handle = ptr;
    SetShaderValue(handle->shader, handle->time_location, &time, SHADER_UNIFORM_FLOAT);
    BeginShaderMode(handle->shader);
}

void showcase_shader_end(void) { EndShaderMode(); }

void showcase_shader_time(void *ptr, float time) {
    ShowcaseShader *handle = ptr;
    SetShaderValue(handle->shader, handle->time_location, &time, SHADER_UNIFORM_FLOAT);
}

void showcase_material(void *ptr, float metallic, float roughness,
                       float r, float g, float b, float cx, float cy, float cz) {
    ShowcaseShader *h = ptr;
    float color[3] = {r,g,b}, camera[3] = {cx,cy,cz};
    if (h->metallic_location >= 0) SetShaderValue(h->shader,h->metallic_location,&metallic,SHADER_UNIFORM_FLOAT);
    if (h->roughness_location >= 0) SetShaderValue(h->shader,h->roughness_location,&roughness,SHADER_UNIFORM_FLOAT);
    if (h->color_location >= 0) SetShaderValue(h->shader,h->color_location,color,SHADER_UNIFORM_VEC3);
    if (h->camera_location >= 0) SetShaderValue(h->shader,h->camera_location,camera,SHADER_UNIFORM_VEC3);
}
void showcase_sphere(void *ptr, float x, float y, float z, float radius) {
    ShowcaseShader *handle = ptr;
    if (!material_sphere_ready) return;
    /* DrawModel uploads matModel and matNormal, unlike the immediate sphere helper. */
    material_sphere.materials[0].shader = handle->shader;
    DrawModel(material_sphere, (Vector3){x,y,z}, radius, WHITE);
}
