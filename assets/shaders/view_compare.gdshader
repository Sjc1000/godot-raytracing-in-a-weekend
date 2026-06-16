shader_type canvas_item;

uniform sampler2D left;
uniform sampler2D right;

uniform float position = 0.5;


void fragment() {
	float x = UV.x;
	if (x < position) {
		COLOR = texture(left, UV);
	} else {
		COLOR = texture(right, UV);
	}
}
