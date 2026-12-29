varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform sampler2D u_map;
uniform vec4 u_uv;       // escala e deslocamento do atlas original para o mapa
uniform vec4 u_bounds;   // limites do frame do mapa na página de textura
uniform vec4 u_axes;     // sinais X e Y, cosseno e seno do ângulo
uniform float u_owner;

void main() {
    float coverage = texture2D(gm_BaseTexture, v_vTexcoord).a * v_vColour.a;
    if (coverage <= 0.001) discard;

    // Um sprite sem mapa na frente de outro apaga somente a sua silhueta.
    gl_FragColor = vec4(0.5, 0.5, 1.0, 0.0);
    vec2 uv = v_vTexcoord * u_uv.xy + u_uv.zw;
    if (u_owner > 0.0 && uv.x >= u_bounds.x && uv.y >= u_bounds.y
        && uv.x < u_bounds.z && uv.y < u_bounds.w) {
        vec4 texel = texture2D(u_map, uv);
        if (texel.a > 0.001) {
            vec3 n = texel.rgb * 2.0 - 1.0;
            n.xy *= u_axes.xy;
            n.xy = vec2(n.x * u_axes.z - n.y * u_axes.w,
                        n.x * u_axes.w + n.y * u_axes.z);
            n = mix(vec3(0.0, 0.0, 1.0), n, coverage * texel.a);
            gl_FragColor = vec4(n * 0.5 + 0.5, u_owner);
        }
    }
}
