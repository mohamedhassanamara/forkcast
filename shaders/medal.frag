#version 460 core
#include <flutter/runtime_effect.glsl>

// A struck metal medal: an orthographic ray hits a tilted disc with real
// thickness. The relief comes from a height map (red channel) drawn in Dart.
precision highp float;

uniform vec2 uSize;
uniform vec2 uTurn;     // yaw, pitch in radians
uniform vec2 uLight;    // light direction on the page
uniform vec3 uDark;
uniform vec3 uBase;
uniform vec3 uShine;
uniform float uGlow;    // 0..1, strike flash
uniform sampler2D uFront;
uniform sampler2D uBack;

out vec4 fragColor;

const float THICK = 0.075;

float height(vec2 uv, float side) {
  vec2 t = uv * 0.5 + 0.5;
  return side > 0.0 ? texture(uFront, t).r : texture(uBack, vec2(1.0 - t.x, t.y)).r;
}

vec3 metal(vec3 n, float cavity) {
  vec3 l = normalize(vec3(uLight, 0.75));
  vec3 h = normalize(l + vec3(0.0, 0.0, 1.0));
  float d = max(dot(n, l), 0.0);
  float s = pow(max(dot(n, h), 0.0), 42.0);
  // A soft window reflection that slides as the medal turns.
  float band = smoothstep(0.10, 0.0, abs(n.x * 0.8 + n.y * 0.55 - uLight.x * 0.35));
  vec3 c = mix(uDark, uBase, 0.12 + 0.95 * d);
  c = mix(c, uShine, clamp(0.28 * band + 0.18 * d * d, 0.0, 1.0));
  c += uShine * s * 0.75;
  c *= mix(0.46, 1.06, cavity);
  return c;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 p = (frag / uSize * 2.0 - 1.0) * 1.12;
  float cy = cos(uTurn.x), sy = sin(uTurn.x);
  float cx = cos(uTurn.y), sx = sin(uTurn.y);
  // Medal axes in view space (y grows downward, z toward the eye).
  vec3 U = vec3(cy, 0.0, -sy);
  vec3 V = vec3(sy * sx, cx, cy * sx);
  vec3 N = vec3(sy * cx, -sx, cy * cx);

  float side = N.z >= 0.0 ? 1.0 : -1.0;
  vec3 F = N * side;
  float aa = 2.4 / uSize.x;
  vec4 col = vec4(0.0);

  // Rim: ray (p, z) against the cylinder around N.
  float a = 1.0 - N.z * N.z;
  if (a > 0.0004) {
    float pn = dot(vec3(p, 0.0), N);
    float b = -pn * N.z;
    float c = dot(p, p) - pn * pn - 1.0;
    float disc = b * b - a * c;
    if (disc > 0.0) {
      float z = (-b + sqrt(disc)) / a;
      vec3 q = vec3(p, z);
      float along = dot(q, N);
      if (abs(along) <= THICK) {
        vec3 rn = normalize(q - N * along);
        float ang = atan(dot(q, V), dot(q, U));
        // Broad reeds that fade where the edge turns away, so they never shimmer.
        float facing = clamp(rn.z * 2.2, 0.0, 1.0);
        float reed = 0.5 + 0.5 * sin(ang * 60.0) * facing;
        vec3 rc = metal(normalize(rn + 0.12 * vec3(reed - 0.5)), 0.62 + 0.26 * reed);
        col = vec4(rc, clamp(disc / (2.0 * a * aa), 0.0, 1.0));
      }
    }
  }

  // Face.
  if (abs(N.z) > 0.03) {
    float z = (THICK - dot(p, F.xy)) / F.z;
    vec3 q = vec3(p, z);
    vec2 uv = vec2(dot(q, U), dot(q, V));
    float r = length(uv);
    float inside = 1.0 - smoothstep(1.0 - aa / abs(N.z), 1.0, r);
    if (inside > 0.0) {
      float e = 1.0 / 160.0;
      float h0 = height(uv, side);
      float hx = height(uv + vec2(e, 0.0), side) - height(uv - vec2(e, 0.0), side);
      float hy = height(uv + vec2(0.0, e), side) - height(uv - vec2(0.0, e), side);
      vec3 bump = -(U * hx + V * hy) * 3.2;
      vec3 n = normalize(F + bump);
      vec3 c = metal(n, h0);
      c = mix(c, uShine, uGlow * (0.55 + 0.45 * h0));
      col = vec4(mix(col.rgb, c, inside), max(col.a, inside));
    }
  }
  fragColor = vec4(clamp(col.rgb, 0.0, 1.0) * col.a, col.a);
}
