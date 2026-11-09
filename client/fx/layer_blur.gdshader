shader_type canvas_item;
// Claude made, inestable, do not use.

group_uniforms blur;
// Same meaning as Figma's "Layer blur" value (in texture pixels).
uniform float blur_amount : hint_range(0.0, 500.0, 0.1) = 16.0;
// Number of taps. More = smoother, but slower.
uniform int samples : hint_range(8, 128, 1) = 48;
// Randomly rotates the sample pattern per pixel: hides banding/patterns
// at the cost of a little fine grain.
uniform bool jitter = false;

group_uniforms bounds;
// Grow the drawn quad so the blur isn't clipped by the original image bounds.
uniform bool expand_bounds = true;
// Treat everything outside the texture as transparent (so edges fade out
// instead of smearing). Disable for atlas/sprite-sheet textures.
uniform bool mask_outside = true;

varying vec4 modulate;

const float GOLDEN_ANGLE = 2.39996323;
const float TAU_F = 6.28318531;

void vertex() {
	modulate = COLOR; // keep node modulate / self_modulate working

	if (expand_bounds && blur_amount > 0.0) {
		// Gaussian samples reach ~3.1 sigma, where sigma = blur_amount / 2.
		float pad = ceil(blur_amount * 1.6) + 1.0;
		vec2 dir = sign(UV - 0.5); // -1 / +1 per corner
		VERTEX += dir * pad;
		UV += dir * pad * TEXTURE_PIXEL_SIZE;
	}
}

void fragment() {
	if (blur_amount <= 0.0) {
		COLOR = texture(TEXTURE, UV) * modulate;
	} else {
		float sigma = blur_amount * 0.5;
		float n = float(samples);

		float rot = 0.0;
		if (jitter) {
			// Interleaved gradient noise
			rot = TAU_F * fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		}

		vec4 acc = vec4(0.0);

		for (int i = 0; i < samples; i++) {
			// Vogel spiral with a Rayleigh-distributed radius gives samples that
			// follow a 2D Gaussian, so every tap can have the same weight.
			float u = (float(i) + 0.5) / n;
			float r = sigma * sqrt(-2.0 * log(1.0 - u));
			float a = float(i) * GOLDEN_ANGLE + rot;
			vec2 uv = UV + vec2(cos(a), sin(a)) * r * TEXTURE_PIXEL_SIZE;

			vec4 s = texture(TEXTURE, uv);
			s.rgb *= s.a; // premultiply so transparent pixels don't tint the blur

			if (mask_outside) {
				bool outside = uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0;
				s = outside ? vec4(0.0) : s;
			}
			acc += s;
		}

		acc /= n;
		vec3 rgb = acc.a > 0.0001 ? acc.rgb / acc.a : vec3(0.0);
		COLOR = vec4(rgb, acc.a) * modulate;
	}
}
