#version 460 core
#include <flutter/runtime_effect.glsl>

// The first vec2 and sampler are supplied by ImageFilter.shader.
uniform vec2 u_size;
uniform vec2 u_extent;
uniform float u_radius;
uniform float u_strength;
uniform float u_dark;
uniform vec3 u_tint;
uniform float u_clarity;
uniform sampler2D u_background;
out vec4 fragColor;

vec4 sampleBackdrop(vec2 uv) {
  uv = clamp(uv, 0.5 / u_size, 1.0 - 0.5 / u_size);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(u_background, uv);
}

float roundedRectDistance(vec2 p, vec2 halfExtent, float radius) {
  vec2 q = abs(p) - halfExtent + radius;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / u_size;
  // The viewport may clip a scrolled lens. Sample only the texture the engine
  // supplied, keeping the rounded geometry on the same pixel scale.
  float pixelsPerUnit = u_size.x / max(u_extent.x, 1.0);
  vec2 halfExtent = min(u_size / pixelsPerUnit, u_extent) * 0.5;
  vec2 p = (uv - 0.5) * u_size / pixelsPerUnit;
  float radius = min(u_radius, min(halfExtent.x, halfExtent.y));
  float inset = -roundedRectDistance(p, halfExtent, radius);
  vec2 q = abs(p) - halfExtent + radius;
  vec2 corner = max(q, 0.0);
  float cornerLength = length(corner);
  vec2 normal = sign(p) * (cornerLength > 0.0
      ? corner / cornerLength
      : (q.x > q.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0)));
  // A clipped capture has no reliable vertical centre for the lens.
  float coverage = u_size.y / max(u_extent.y * pixelsPerUnit, 1.0);
  // Build displacement inside the bevel and ease it out across the face.
  // Leaving the silhouette undistorted avoids sampling along a hard clip.
  float depth = min(halfExtent.x, halfExtent.y);
  float bevel = min(3.0 + 5.0 * u_strength, depth * 0.48);
  float rim = smoothstep(0.0, bevel, inset)
      * (1.0 - smoothstep(bevel, max(bevel + 0.001, depth * 0.9), inset))
      * smoothstep(0.82, 0.99, coverage);
  vec2 pixel = pixelsPerUnit / u_size;
  vec2 refracted = uv + normal * rim * u_strength * 12.0 * pixel;

  // A small nine-tap blur keeps text beneath the translucent face from reading
  // twice while retaining enough detail for the material to feel clear.
  float blurRadius = (6.0 + 14.0 * (1.0 - u_clarity)) * pixel.x;
  vec2 blurX = vec2(blurRadius, 0.0);
  vec2 blurY = vec2(0.0, blurRadius * u_size.x / u_size.y);
  vec4 color = sampleBackdrop(refracted) * 0.36;
  color += sampleBackdrop(refracted + blurX) * 0.08;
  color += sampleBackdrop(refracted - blurX) * 0.08;
  color += sampleBackdrop(refracted + blurY) * 0.08;
  color += sampleBackdrop(refracted - blurY) * 0.08;
  color += sampleBackdrop(refracted + blurX + blurY) * 0.08;
  color += sampleBackdrop(refracted + blurX - blurY) * 0.08;
  color += sampleBackdrop(refracted - blurX + blurY) * 0.08;
  color += sampleBackdrop(refracted - blurX - blurY) * 0.08;
  vec3 rgb = mix(color.rgb / max(color.a, 0.0001), u_tint, 0.18 - 0.12 * u_clarity);
  float coverageMask = smoothstep(0.82, 0.99, coverage);
  float edgeShade = 1.0 - smoothstep(0.0, 1.25, inset);
  float bevelLight = smoothstep(0.0, 0.8, inset)
      * (1.0 - smoothstep(4.5, 6.0, inset));
  edgeShade *= coverageMask;
  bevelLight *= coverageMask;
  // Protect foreground contrast when bright/dark content passes underneath.
  vec3 linear = pow(max(rgb, 0.0), vec3(2.2));
  float luminance = dot(linear, vec3(0.2126, 0.7152, 0.0722));
  if (u_dark > 0.5 && luminance > 0.10) {
    float shoulder = 0.10 + 0.10 * (1.0 - exp(-(luminance - 0.10) * 2.0));
    linear *= shoulder / luminance;
  } else if (u_dark < 0.5) {
    float minimum = 0.86 - 0.23 * u_clarity;
    if (luminance < minimum) {
      linear = mix(linear, vec3(1.0), (minimum - luminance) / max(1.0 - luminance, 0.001));
    }
  }
  rgb = pow(linear, vec3(1.0 / 2.2));
  rgb *= 1.0 - edgeShade * (u_dark > 0.5 ? 0.075 : 0.055);
  rgb += vec3(1.0) * bevelLight * (u_dark > 0.5 ? 0.075 : 0.085)
      * (0.45 + 0.55 * u_strength);
  fragColor = vec4(rgb * color.a, color.a);
}
