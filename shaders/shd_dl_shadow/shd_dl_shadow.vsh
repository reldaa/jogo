attribute vec3 in_Position;
attribute vec4 in_Colour;
uniform vec2 u_pos;
uniform vec4 u_view_rect;
varying vec3 v_receiver;
const float len = 100000.0;
varying float tdis;
varying float ldis;

// Espessura iluminada em unidades da room na direção da luz.
const float BORDA_LUZ = 1.0;

void main() {
    vec2 pos = in_Position.xy;
    vec2 dis = pos - u_pos;
    float sdis = length(dis);

    if (in_Position.z > 3.5) {
        vec2 ray = (sdis > 0.0001) ? (dis / sdis) : vec2(1.0, 0.0);
        pos += ray * ((in_Position.z > 5.0) ? len : BORDA_LUZ);
        // Evita que cada segmento curto produza uma faixa de penumbra.
        tdis = 0.5;
        ldis = 1.0;
    } else if (in_Position.z > 1.0) {
        vec2 direction = (sdis > 0.0001) ? (dis / sdis) : vec2(1.0, 0.0);
        pos += direction * len;
        tdis = in_Position.z - 2.0;
        ldis = 1.0;
    } else {
        ldis = max(sdis / len, 0.0001);
        tdis = mix(0.5, in_Position.z, ldis);
    }

    v_receiver = vec3((pos - u_view_rect.xy) / u_view_rect.zw, in_Colour.r);
    vec4 object_space_pos = vec4(pos.x, pos.y, 0.0, 1.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * object_space_pos;
}
