varying float tdis;
varying float ldis;

void main() {
    float safe_ldis = max(ldis, 0.0001);
    float strength = (1.0 - abs(tdis - 0.5) * 2.0 / safe_ldis) * 5.0;
    gl_FragColor = vec4(strength);
}
