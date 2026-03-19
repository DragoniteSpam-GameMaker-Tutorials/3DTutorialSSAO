varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform sampler2D samp_depth;
uniform sampler2D samp_normal;

uniform float u_znear;
uniform float u_zfar;
uniform vec2 u_fov_scale;

float LinearizeDepth(float depth, float znear, float zfar) {
    depth = depth * 2.0 - 1.0;
	return (2.0 * znear) / (zfar + znear - depth * (zfar - znear));
}

vec3 GetVSPosition(float fragment_depth, vec2 screen_position, vec2 fov_scale) {
#if !(defined(_YY_HLSL11_) || defined(_YY_PSSL_))
    fov_scale.y *= -1.0;
#endif
    return vec3(fov_scale * (screen_position - 0.5) * 2.0 * fragment_depth, fragment_depth);
}

vec3 GetVSPositionFromSource(vec2 uvs) {
    float color_depth = texture2D(samp_depth, uvs).r;
    float linear_depth = LinearizeDepth(color_depth, u_znear, u_zfar);
    float fragment_depth = linear_depth * (u_zfar - u_znear) + u_znear;
    return GetVSPosition(fragment_depth, uvs, u_fov_scale);
}

vec3 GetVSNormalFromSource(vec2 uvs) {
    vec3 color_normal = texture2D(samp_normal, uvs).rgb;
	return color_normal * 2.0 - 1.0;
}

uniform mat4 u_ssao_proj_mat;
uniform int u_ssao_sample_count;
uniform float u_ssao_radius;
uniform float u_ssao_bias;

#define MAX_SSAO_SAMPLE_COUNT 128
#define MAX_SSAO_NOISE_COUNT 16
uniform vec3 u_ssao_samples[MAX_SSAO_SAMPLE_COUNT];
uniform vec3 u_ssao_noise[MAX_SSAO_NOISE_COUNT];

void main()
{
	vec3 view_normal = GetVSNormalFromSource(v_vTexcoord);
    vec3 view_position = GetVSPositionFromSource(v_vTexcoord);
	
	int noise_x = int(mod(gl_FragCoord.x - 0.5, 4.0));
	int noise_y = int(mod(gl_FragCoord.y - 0.5, 4.0));
	
	vec3 random_tangent = u_ssao_noise[noise_x + (noise_y * 4)];
	
	vec3 tangent = normalize(random_tangent - view_normal * dot(random_tangent, view_normal));
	vec3 bitangent = cross(view_normal, tangent);
	mat3 tbn = mat3(tangent, bitangent, view_normal);
	
	float occlusion_total = 0.0;
	
	for (int i = 0; i < u_ssao_sample_count; i++) {
		vec3 sample = u_ssao_samples[i];
		vec3 sample_position = tbn * sample;
		
		sample_position = view_position + sample_position * u_ssao_radius;
		
		
		vec4 sample_screen_space = vec4(sample_position, 1);
		sample_screen_space = u_ssao_proj_mat * sample_screen_space;
		
		sample_screen_space.xyz /= sample_screen_space.w;
		sample_screen_space.xy = (sample_screen_space.xy * 0.5) + 0.5;
		
		vec3 sample_in_view_space = GetVSPositionFromSource(sample_screen_space.xy);
		
		
		if (sample_position.z + u_ssao_bias <= sample_in_view_space.z) {
			occlusion_total += 1.0;
		} else {
			occlusion_total += 0.0;
		}
	}
	
	occlusion_total /= float(u_ssao_sample_count);
	
	
	gl_FragColor = vec4(vec3(occlusion_total), 1);
}
