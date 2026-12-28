#version 440
// Measures how bright the backdrop is once per pane, so the glass can smoke
// itself just enough for white text over a white window and stay clear elsewhere.
layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 uv;
layout(location = 1) out float bright;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float radius;
  float lens;      // 0 = no backdrop picture, 1 = refract
  float bevel;     // width of the curved edge, px
  float bend;      // how far the edge reaches for its light, px
  float dim;       // Hyprland's blur brightness, so edge and middle match
  vec2 size;
  vec2 origin;     // pane position on the screen
  vec2 screenSize;
  vec4 tint;
  vec4 smoke;
  vec4 rim;
  vec4 cut;        // x, y, w, h of a card lying on top, not drawn under
  float cutRadius;
  float cutAmount;
};
layout(binding = 1) uniform sampler2D backdrop;

void main() {
  uv = qt_MultiTexCoord0;
  bright = 0.55;
  if (lens > 0.0) {
    float sum = 0.0;
    for (int y = 0; y < 5; y++)
      for (int x = 0; x < 8; x++) {
        vec2 q = (origin + size * (vec2(x, y) + 0.5) / vec2(8.0, 5.0)) / screenSize;
        sum += dot(textureLod(backdrop, q, 0.0).rgb, vec3(0.2126, 0.7152, 0.0722));
      }
    bright = mix(bright, sum / 40.0, lens);
  }
  gl_Position = qt_Matrix * qt_Vertex;
}
