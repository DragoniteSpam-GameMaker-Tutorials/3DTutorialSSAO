varying vec2 v_vTexcoord;
varying vec4 v_vColour;

varying vec3 v_vNormal;

uniform vec3 u_light_direction;

void main() {
    vec3 ambient = vec3(0.25);
    vec3 light_color = vec3(0.75);

    float NdotL = clamp(dot(normalize(v_vNormal), -normalize(u_light_direction)), 0.0, 1.0);
    vec4 base = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
    vec3 diffuse = clamp(ambient + NdotL * light_color, 0.0, 1.0);
    
    gl_FragData[0] = vec4(diffuse * base.rgb, base.a);
	gl_FragData[1] = vec4(normalize(v_vNormal) * 0.5 + 0.5, 1);
}
