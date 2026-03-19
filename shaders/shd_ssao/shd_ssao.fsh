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
	
	gl_FragColor = vec4(view_normal, 1);
}
