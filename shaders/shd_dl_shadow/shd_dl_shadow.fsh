varying vec3 v_receiver;
varying float tdis;
varying float ldis;

void main() {
    // Ignora apenas a sombra do dono da normal neste pixel.
    // As outras paredes e o contorno projetado no cenário continuam ativos.
    if (v_receiver.z > 0.0) {
        float owner = texture2D(gm_BaseTexture, v_receiver.xy).a;
        if (abs(owner - v_receiver.z) < 0.5 / 255.0) discard;
    }
    float safe_ldis = max(ldis, 0.0001);
    float strength = (1.0 - abs(tdis - 0.5) * 2.0 / safe_ldis) * 5.0;
    gl_FragColor = vec4(strength);
}
