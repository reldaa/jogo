varying vec2 pos;
varying vec4 col;
varying vec2 v_vTexcoord;

uniform vec2 u_pos;
uniform float zz;
uniform float u_str;
uniform float u_dir;
uniform float u_fov;
uniform sampler2D u_nmap;

#define PI 3.1415926538

void main() {
    vec2 dis = pos - u_pos;

    // Distance attenuation. The epsilon prevents division by zero at the light centre.
    float denom = sqrt(dis.x * dis.x + dis.y * dis.y + zz * zz) - zz + 1.0 - u_str;
    float str = 1.0 / max(denom, 0.001);

    float dir = radians(u_dir);
    float hfov = radians(clamp(u_fov, 0.0, 360.0)) * 0.5;

    if (hfov <= 0.0001) {
        str = 0.0;
    } else if (hfov < PI) {
        float rad = atan(-dis.y, dis.x);
        float adis = abs(mod(rad + 2.0 * PI, 2.0 * PI) - dir);
        adis = min(adis, 2.0 * PI - adis);
        str *= clamp((1.0 - adis / hfov) * 5.0, 0.0, 1.0);
    }

    // Transparent normal-map pixels use a forward-facing normal (0, 0, 1).
    vec4 normal_sample = texture2D(u_nmap, v_vTexcoord);
    vec3 norm = (normal_sample.a > 0.001)
        ? normalize(normal_sample.rgb - 0.5)
        : vec3(0.0, 0.0, 1.0);

    vec3 lnorm = normalize(vec3(-dis.x, dis.y, 32.0));
    float norm_str = max(dot(norm, lnorm), 0.0);
    float ref = pow(max(reflect(-lnorm, norm).z, 0.0), 16.0) * 0.2;

    vec4 frag = texture2D(gm_BaseTexture, v_vTexcoord);
    gl_FragColor = col * vec4(vec3(str * norm_str), 1.0) * frag
                 + ref * col * str;
}
