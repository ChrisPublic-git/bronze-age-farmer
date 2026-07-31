shader_type canvas_item;

// Vertex "shake" for struck world objects (trees, rocks). The owner tweens
// `intensity` back to 0 after each hit; 0 leaves vertices untouched.

uniform float intensity = 0.0;
uniform float speed = 45.0;

void vertex() {
	VERTEX.x += sin(TIME * speed + VERTEX.y * 0.2) * intensity;
}
