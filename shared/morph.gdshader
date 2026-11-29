shader_type canvas_item;
// Makes one still picture look like it is moving, by shifting which part of the
// picture is drawn where. All positions are fractions of the picture (0 to 1).
// The script moves `phase` forward to play the movement.

uniform float phase = 0.0;

// Legs: everything below leg_line swings sideways, more the lower it is.
// Left of leg_split swings one way, right of it the other.
uniform float leg_swing = 0.0;
uniform float leg_line = 0.65;
uniform float leg_split = 0.5;

// Ripple: a wave travelling along the picture. It is flat at ripple_from and
// full strength at ripple_to (ripple_from may be the larger of the two).
uniform float ripple = 0.0;
uniform float ripple_length = 0.6;
uniform float ripple_from = 0.0;
uniform float ripple_to = 1.0;

// Flap: stretches and squashes what is above flap_line, between flap_left and flap_right.
uniform float flap = 0.0;
uniform float flap_line = 0.4;
uniform float flap_left = 0.0;
uniform float flap_right = 1.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 uv = UV;

	float below = clamp((uv.y - leg_line) / (1.0 - leg_line), 0.0, 1.0);
	float side = mix(1.0, -1.0, smoothstep(leg_split - 0.06, leg_split + 0.06, uv.x));
	uv.x -= sin(phase) * leg_swing * below * side;

	float strength = clamp((uv.x - ripple_from) / (ripple_to - ripple_from), 0.0, 1.0);
	uv.y += sin(phase + uv.x / ripple_length * TAU) * ripple * strength;

	if (uv.y < flap_line) {
		float inside = smoothstep(flap_left - 0.03, flap_left + 0.03, uv.x)
				* (1.0 - smoothstep(flap_right - 0.03, flap_right + 0.03, uv.x));
		float stretch = 1.0 + flap * sin(phase) * inside;
		uv.y = flap_line - (flap_line - uv.y) / stretch;
	}

	vec4 pixel = texture(TEXTURE, uv);
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		pixel.a = 0.0;
	}
	COLOR = pixel * tint;
}
