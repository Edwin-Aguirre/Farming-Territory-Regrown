shader_type canvas_item;

uniform float block_size : hint_range(0.1, 128.0) = 4.0;
uniform float time_scale : hint_range(0.0, 2.0) = 0.0;

uniform vec3 color_a : source_color = vec3(0.6, 0.8, 1.0);
uniform vec3 color_b : source_color = vec3(0.4, 0.6, 0.9);

uniform vec2 rect_size = vec2(1920.0, 1080.0); // your ColorRect size in pixels

void fragment() {
    // scale UV.x so that 1 unit in x == 1 unit in y on screen
    vec2 uv = UV;
    uv.x *= rect_size.x / rect_size.y; // <-- swapped direction

    uv *= 10.0;
    uv.x += TIME * time_scale;

    vec2 grid = floor(uv / block_size);
    float pattern = mod(grid.x + grid.y, 2.0);

    COLOR.rgb = mix(color_a, color_b, pattern);
    COLOR.a = 1.0;
}
