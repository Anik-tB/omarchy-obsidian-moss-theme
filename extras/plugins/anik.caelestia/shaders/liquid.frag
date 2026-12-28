#version 440
// Liquid glass. The middle is left clear for Hyprland's live blur; the curved
// edge refracts a still of the screen taken as the drawer opened.
layout(location = 0) in vec2 uv;
layout(location = 1) in float bright;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float radius;
  float lens;
  float bevel;
  float bend;
  float dim;
  vec2 size;
  vec2 origin;
  vec2 screenSize;
  vec4 tint;
  vec4 smoke;
  vec4 rim;
  vec4 cut;        // x, y, w, h of a card lying on top, not drawn under
  float cutRadius;
  float cutAmount;
};
layout(binding = 1) uniform sampler2D backdrop;

float sdf(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}
vec4 over(vec4 a, vec4 b) { return a + b * (1.0 - a.a); }
float hash(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
vec3 look(vec2 px) { return texture(backdrop, clamp((origin + px) / screenSize, 0.001, 0.999)).rgb; }

void main() {
  vec2 px = uv * size;
  vec2 b = size * 0.5;
  vec2 p = px - b;
  float r = min(radius, min(b.x, b.y));
  float d = sdf(p, b, r);
  float mask = clamp(0.5 - d, 0.0, 1.0);
  if (cutAmount > 0.0) {
    vec2 cb = cut.zw * 0.5;
    float over = clamp(0.5 - sdf(px - cut.xy - cb, cb, min(cutRadius, min(cb.x, cb.y))), 0.0, 1.0);
    mask *= 1.0 - over * cutAmount;
  }
  if (mask <= 0.0) { fragColor = vec4(0.0); return; }

  // A wider corner for the normal keeps the bend smooth around the corners.
  float nr = min(r + bevel, min(b.x, b.y));
  vec2 n = normalize(vec2(sdf(p + vec2(1.0, 0.0), b, nr) - sdf(p - vec2(1.0, 0.0), b, nr),
                          sdf(p + vec2(0.0, 1.0), b, nr) - sdf(p - vec2(0.0, 1.0), b, nr)) + 1e-5);
  float depth = max(-d, 0.0);
  float t = clamp(depth / bevel, 0.0, 1.0);

  vec4 c = vec4(0.0);
  if (lens > 0.0 && t < 1.0) {
    // A convex edge bends light towards the middle, hardest at the rim.
    float k = 1.0 - sqrt(max(1.0 - (1.0 - t) * (1.0 - t), 0.0));
    vec2 at = px - n * bend * k;
    vec2 split = n * bend * k * 0.05;
    float soft = mix(1.2, 5.0, t);
    vec3 s = vec3(0.0);
    for (int i = 0; i < 8; i++) {
      float a = float(i) * 2.39996 + 0.4;
      vec2 o = vec2(cos(a), sin(a)) * soft * sqrt((float(i) + 0.5) / 8.0) * 1.6;
      s += vec3(look(at + o - split).r, look(at + o).g, look(at + o + split).b);
    }
    s *= dim / 8.0;
    float band = (1.0 - smoothstep(0.45, 1.0, t)) * lens;
    c = vec4(s * band, band);
  }

  // Clear tint, plus smoke only where the backdrop is bright.
  c = over(smoke * smoothstep(0.22, 0.85, bright), c);
  c = over(tint, c);

  // Light: a soft inner glow and a crisp line, strongest upper left with an
  // answering glint lower right.
  float key = pow(max(dot(n, normalize(vec2(-0.6, -0.8))), 0.0), 3.0);
  float back = pow(max(dot(n, normalize(vec2(0.6, 0.8))), 0.0), 4.0);
  float inner = exp(-depth / 4.0) * (0.10 + 0.26 * key + 0.18 * back);
  float wash = 0.05 * exp(-px.y / 60.0);
  c = over(rim * (inner + wash), c);
  float line = clamp(1.0 - abs(d + 0.75) / 1.1, 0.0, 1.0);
  c = over(rim * line * (0.34 + 0.56 * key + 0.42 * back), c);

  c.rgb += (hash(gl_FragCoord.xy) - 0.5) / 255.0 * c.a;
  fragColor = c * mask * qt_Opacity;
}
