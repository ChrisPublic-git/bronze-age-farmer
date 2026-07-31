shader_type canvas_item;

// Fades overhanging foliage around the player so they stay visible under
// dense canopy. Every canopy Sprite2D shares this one shader resource and
// reads the same global uniform — no per-tree script wiring; the player
// updates player_world_position once per frame via RenderingServer.
// (Registered in Project Settings > Shader Globals.)

global uniform vec2 player_world_position;

uniform float reveal_radius = 40.0;  // fully-faded core, world px
uniform float feather = 28.0;        // smoothstep falloff band, world px
uniform float min_alpha = 0.3;       // canopy never vanishes completely

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float dist = distance(world_pos, player_world_position);
	float fade = smoothstep(reveal_radius, reveal_radius + feather, dist);
	tex.a *= mix(min_alpha, 1.0, fade);
	COLOR = tex;
}
