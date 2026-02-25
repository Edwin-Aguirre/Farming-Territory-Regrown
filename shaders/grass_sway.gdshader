shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform float sway_strength = 0.1;
uniform float sway_speed = 1.5;
uniform vec3 wind_direction = vec3(1.0, 0.0, 0.0);
uniform float grass_height = 1.0;
uniform float variation_scale = 5.0;
uniform bool emission = false;
uniform bool custom_color = false;
uniform vec3 color : source_color = vec3(0,0,0);

void vertex() {
    // Add variation per blade by using the vertex position (XZ) as offset
    float variation = sin((VERTEX.x + VERTEX.z) * variation_scale);

    // Sway based on time and vertex position
    float sway_amount = sin(TIME * sway_speed + variation) * sway_strength;

    // Scale sway by vertical position to keep base still
    float sway_factor = clamp(VERTEX.y / grass_height, 0.0, 1.0);

    VERTEX.xyz += wind_direction * sway_amount * sway_factor;
}

void fragment() {
	if (custom_color)
	{
		ALBEDO = color;
	}
	else
	{
	 	ALBEDO = pow(COLOR.rgb, vec3(2.2)); // Use vertex color as the grass color
	}

	 if (emission) {
        EMISSION = COLOR.rgb;
    } else {
        EMISSION = vec3(0.0);
    }
}
