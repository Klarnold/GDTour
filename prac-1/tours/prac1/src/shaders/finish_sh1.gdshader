shader_type canvas_item;

uniform sampler2D alpha_map;
uniform vec4 target_color: source_color;
uniform float blend_weight: hint_range(0.0, 1.0, 0.01) = 0.4;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	//ALBEDO = target_color.xyz;
	//ALPHA = UV.y;
	COLOR.xyz = mix(COLOR, target_color, blend_weight).xyz * texture(alpha_map, UV).a * (COLOR.xyz * target_color.xyz);
	COLOR.a = mix(UV.y, COLOR.a, blend_weight) * smoothstep(0.1, 1.0, COLOR.a);
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
