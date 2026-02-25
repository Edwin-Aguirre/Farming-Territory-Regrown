shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float block_size : hint_range(0.1, 128.0) = 4.0;
uniform float time_scale : hint_range(0.0, 2.0) = 0.0;

uniform vec3 color_a : source_color = vec3(0.6, 0.8, 1.0);
uniform vec3 color_b : source_color = vec3(0.4, 0.6, 0.9);

void fragment() {
    // Move UVs over time
    vec2 uv = UV * 10.0 + vec2(TIME * time_scale, 0.0);

    // Compute checker pattern
    vec2 grid = uv / block_size;
    float checker = mod(floor(grid.x) + floor(grid.y), 2.0);

    // Compute an anti-aliasing factor using derivatives
    float dx = fwidth(grid.x);
    float dy = fwidth(grid.y);
    float aaf = max(dx, dy);

    // Find edges between checkers and smooth them
    float fx = abs(fract(grid.x) - 0.5);
    float fy = abs(fract(grid.y) - 0.5);
    float edge = max(fx, fy);
    float smooth_edge = smoothstep(0.5 - aaf, 0.5 + aaf, edge);

    // Blend colors based on checker and smoothed edge
    vec3 col = mix(color_a, color_b, checker);
    ALBEDO = mix(col, (color_a + color_b) * 0.5, smooth_edge);
    ALPHA = 1.0;
}
