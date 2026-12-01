// =====================================================================================
// bloom.glsl - warm-colour bloom for Ghostty (customised)
// =====================================================================================
// Upstream: https://github.com/hackr-sh/ghostty-shaders (bloom.glsl), originally from
//   https://gist.github.com/qwerasd205/c3da6c610c8ffe17d6d2d3cc7068f17f by qwerasd205.
// Live copy: ~/.config/ghostty/bloom.glsl (this is the file Ghostty loads; the clone in
//   ~/clone/ghostty-shaders is NOT used, so edit here).
// Enable with:  custom-shader = ~/.config/ghostty/bloom.glsl
// Apply edits:  fully quit Ghostty (Cmd+Q) and reopen. If a shader fails to compile,
//   Ghostty skips it silently; run /Applications/Ghostty.app/Contents/MacOS/ghostty
//   from another terminal to see the error.
//
// HOW IT WORKS
//   For every pixel, the shader takes 24 samples of the screen around it, laid out on a
//   golden spiral (the `samples` table below). Each sample that is a warm colour
//   (red/orange/yellow) adds some of its colour onto the current pixel. Nearby samples
//   count for more than far ones, so bright warm text gets a halo.
//
//   samples[i] = vec3(x, y, weight)
//     x, y   : offset from the pixel, in "sample units" (furthest is ~4.9 units out).
//              Real distance in pixels = units * BLOOM_RADIUS.
//     weight : 1/sqrt(n), i.e. how much that sample contributes. The table is generated;
//              don't hand-edit it - change BLOOM_RADIUS / BLOOM_TIGHTNESS instead.
//
// CHANGES FROM UPSTREAM (search for "MODIFIED" to find each one in the code)
//   1. All tunables pulled out into named constants (upstream hard-coded 0.2 / 1.414).
//   2. Colour selection: upstream bloomed anything brighter than luminance 0.2.
//      Now only hues in a warm range (red -> orange -> yellow) bloom, via colorMatch(),
//      which converts to HSV and checks hue, saturation and brightness.
//      (lum() was removed; it's no longer used.)
//   3. Tightness: sample weights are raised to BLOOM_TIGHTNESS and re-normalised so the
//      total glow is unchanged but more of it sits close to the text. This reduces the
//      "out of focus" haze. BLOOM_TIGHTNESS = 1.0 is exactly the upstream behaviour.
//   NOTE: an attempt to keep the glow off the text itself and use screen blending made
//   the bloom almost invisible and was reverted; the glow is added additively as upstream.
//
// TUNING CHEAT SHEET
//   Glow too strong / weak ............ BLOOM_INTENSITY (upstream 0.2)
//   Glow spreads too far / not enough . BLOOM_RADIUS    (upstream 1.414; ~1.414 = 7px reach)
//   Text looks blurry / out of focus .. raise BLOOM_TIGHTNESS (2.0 -> 3.0)
//   Some yellows don't glow ........... raise BLOOM_HUE_MAX towards 75
//   Pinks/magentas glow by mistake .... raise BLOOM_HUE_MIN towards 355, or lower SOFTNESS
//   Pale/pastel oranges don't glow .... lower BLOOM_MIN_SATURATION
//   Dark reds/browns glow ............. raise BLOOM_MIN_VALUE
//   Turn bloom off without removing ... BLOOM_INTENSITY = 0.0
//   Hue reference: red 0, orange ~30, yellow ~60, green ~120, cyan 180, blue 240, magenta 300.
//   Other colour ranges: set HUE_MIN/HUE_MAX to the range you want (MIN > MAX wraps through 0).
//
// INTERACTIONS
//   cursor_blaze.glsl draws its trail in sage green, which is outside the warm range, so
//   this shader does not bloom the cursor trail. If you change the trail back to a warm
//   colour, this shader will add glow to it as well.
// =====================================================================================

// source: https://gist.github.com/qwerasd205/c3da6c610c8ffe17d6d2d3cc7068f17f
// credits: https://github.com/qwerasd205
// Golden spiral samples, [x, y, weight]. Weight is 1/sqrt(n), so it falls off with distance.
const vec3[24] samples = {
  vec3(0.1693761725038636, 0.9855514761735895, 1),
  vec3(-1.333070830962943, 0.4721463328627773, 0.7071067811865475),
  vec3(-0.8464394909806497, -1.51113870578065, 0.5773502691896258),
  vec3(1.554155680728463, -1.2588090085709776, 0.5),
  vec3(1.681364377589461, 1.4741145918052656, 0.4472135954999579),
  vec3(-1.2795157692199817, 2.088741103228784, 0.4082482904638631),
  vec3(-2.4575847530631187, -0.9799373355024756, 0.3779644730092272),
  vec3(0.5874641440200847, -2.7667464429345077, 0.35355339059327373),
  vec3(2.997715703369726, 0.11704939884745152, 0.3333333333333333),
  vec3(0.41360842451688395, 3.1351121305574803, 0.31622776601683794),
  vec3(-3.167149933769243, 0.9844599011770256, 0.30151134457776363),
  vec3(-1.5736713846521535, -3.0860263079123245, 0.2886751345948129),
  vec3(2.888202648340422, -2.1583061557896213, 0.2773500981126146),
  vec3(2.7150778983300325, 2.5745586041105715, 0.2672612419124244),
  vec3(-2.1504069972377464, 3.2211410627650165, 0.2581988897471611),
  vec3(-3.6548858794907493, -1.6253643308191343, 0.25),
  vec3(1.0130775986052671, -3.9967078676335834, 0.24253562503633297),
  vec3(4.229723673607257, 0.33081361055181563, 0.23570226039551587),
  vec3(0.40107790291173834, 4.340407413572593, 0.22941573387056174),
  vec3(-4.319124570236028, 1.159811599693438, 0.22360679774997896),
  vec3(-1.9209044802827355, -4.160543952132907, 0.2182178902359924),
  vec3(3.8639122286635708, -2.6589814382925123, 0.21320071635561041),
  vec3(3.3486228404946234, 3.4331800232609, 0.20851441405707477),
  vec3(-2.8769733643574344, 3.9652268864187157, 0.20412414523193154)
  };

// ---- Settings ---------------------------------------------------------------------

// MODIFIED: bloom strength (upstream 0.2). The 24 weights add up to ~7.3, so a fully
// surrounded pixel gains roughly 7.3 * this of the glow colour.
const float BLOOM_INTENSITY = 0.080;
// MODIFIED: glow only on warm colours: red, orange and yellow, picked by hue (0-360 degrees),
// so any shade from your theme in that range glows.
// Red sits at 0, orange ~30, yellow ~60. Hues just below 360 are also red.
const float BLOOM_HUE_MIN = 350.0;  // start of the range (wraps round through 0)
const float BLOOM_HUE_MAX = 65.0;   // end of the range; raise towards 75 for greener yellows
// How many degrees the glow takes to fade out past each end of the range.
const float BLOOM_HUE_SOFTNESS = 8.0;
// Ignore greys/whites/dark pixels: minimum saturation and brightness (0-1) to glow.
const float BLOOM_MIN_SATURATION = 0.35;
const float BLOOM_MIN_VALUE = 0.3;
// MODIFIED: glow spread in pixels per sample unit (original 1.414). Furthest sample is ~4.9 units out,
// so 1.414 reaches ~7px; 0.7 keeps the glow within ~3.5px.
const float BLOOM_RADIUS = 0.7;
// MODIFIED: how concentrated the glow is near the text, with the same overall brightness.
// 1.0 = original soft spread; 2.0-3.0 = tighter, crisper halo.
const float BLOOM_TIGHTNESS = 2.0;

// ---- Helpers ----------------------------------------------------------------------

// Standard branchless RGB -> HSV conversion. Returns (hue 0-1, saturation 0-1, value 0-1).
vec3 rgb2hsv(vec3 c) {
  vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
  vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
  vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
  float d = q.x - min(q.w, q.y);
  float e = 1.0e-10;
  return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

// MODIFIED: replaces upstream's `lum(c) > 0.2` brightness test.
// Returns how strongly a colour should bloom: 1.0 inside the warm hue range, fading to 0.0
// within BLOOM_HUE_SOFTNESS degrees outside it, and 0.0 for greys/whites/very dark pixels.
float colorMatch(vec3 c) {
  vec3 hsv = rgb2hsv(c);
  float hue = hsv.x * 360.0;
  // Shift so the range starts at 0, handling the wrap round 360.
  float span = mod(BLOOM_HUE_MAX - BLOOM_HUE_MIN, 360.0);
  float h = mod(hue - BLOOM_HUE_MIN, 360.0);
  float outside = 0.0;
  if (h > span) {
    outside = min(h - span, 360.0 - h); // degrees past the nearest end
  }
  float hueW = 1.0 - smoothstep(0.0, BLOOM_HUE_SOFTNESS, outside);
  float satW = smoothstep(BLOOM_MIN_SATURATION - 0.1, BLOOM_MIN_SATURATION, hsv.y);
  float valW = smoothstep(BLOOM_MIN_VALUE - 0.1, BLOOM_MIN_VALUE, hsv.z);
  return hueW * satW * valW;
}

// ---- Main -------------------------------------------------------------------------

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = fragCoord.xy / iResolution.xy;

  vec4 color = texture(iChannel0, uv);

  // MODIFIED: one sample unit = BLOOM_RADIUS pixels (upstream hard-coded 1.414).
  // Note: this local `step` hides GLSL's step() inside mainImage only.
  vec2 step = vec2(BLOOM_RADIUS) / iResolution.xy;

  // MODIFIED: reshape the sample weights so more of the glow sits close to the text and less
  // spreads far out (the far haze is what reads as "out of focus"). The weights are
  // rescaled so the total amount of glow stays the same as the original.
  float origSum = 0.0;
  float newSum = 0.0;
  for (int i = 0; i < 24; i++) {
    origSum += samples[i].z;
    newSum += pow(samples[i].z, BLOOM_TIGHTNESS);
  }
  float norm = origSum / newSum;

  for (int i = 0; i < 24; i++) {
    vec3 s = samples[i];
    vec4 c = texture(iChannel0, uv + s.xy * step);
    float m = colorMatch(c.rgb);
    if (m > 0.0) {
      // Upstream: color += l * s.z * c * 0.2;  (l = brightness)
      color += m * pow(s.z, BLOOM_TIGHTNESS) * norm * c * BLOOM_INTENSITY;
    }
  }

  fragColor = color;
}
