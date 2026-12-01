// =====================================================================================
// cursor_blaze.glsl - cursor trail for Ghostty (customised)
// =====================================================================================
// Upstream: https://github.com/hackr-sh/ghostty-shaders (cursor_blaze.glsl), based on
//   https://gist.github.com/chardskarth/95874c54e29da6b5a36ab7b50ae2d088
// Live copy: ~/.config/ghostty/cursor_blaze.glsl (edit this one, not the clone).
// Enable with:  custom-shader = ~/.config/ghostty/cursor_blaze.glsl
//   It can be stacked with bloom.glsl by adding both custom-shader lines; they run in order.
// Apply edits:  fully quit Ghostty (Cmd+Q) and reopen.
//
// HOW IT WORKS
//   When the cursor jumps more than DRAW_THRESHOLD cursor-widths, a tapered parallelogram
//   is drawn from the new cursor back towards the old position. It has two layers:
//     TRAIL_COLOR         - the solid trail body (sharp edge).
//     TRAIL_COLOR_ACCENT  - a soft glow/halo just around the body.
//   Over DURATION seconds the visible part shrinks back towards the new cursor (driven by
//   `radius` in mainImage) and fades with distance from the cursor (alphaModifier).
//
// CHANGES FROM UPSTREAM (search for "MODIFIED" to find each one in the code)
//   1. Colours: upstream yellow #FFB929 body + red-orange #FF0000 glow, now sage green
//      #9CAF88 body + deeper sage #6B8662 glow.
//   2. TRAIL_LENGTH (new): the trail only covers this fraction of the jump. Upstream
//      always reached all the way back to the previous cursor (equivalent to 1.0).
//   3. GLOW_STRENGTH (new): scales the accent glow. 0.25 = 75% less than upstream.
//
// TUNING CHEAT SHEET
//   Trail too long / short ......... TRAIL_LENGTH  (0.15-0.2 very short, 1.0 upstream)
//   Trail lingers too long ......... DURATION      (seconds; e.g. 0.25 for snappier)
//   Glow around trail .............. GLOW_STRENGTH (0.0 none, 1.0 upstream)
//   Trail colour ................... TRAIL_COLOR / TRAIL_COLOR_ACCENT, as 0-1 RGB
//                                    (hex byte / 255, e.g. 0x9C = 156 -> 0.612)
//   Trail shows up while typing .... raise DRAW_THRESHOLD
//   Thinner / fatter tail .......... TAPER_FACTOR  (0.0 point, 1.0 constant width)
//   Don't touch GLOW_REACH unless you change the smoothstep constants in the glow line;
//   it's a performance cull margin, and lowering GLOW_STRENGTH keeps it valid.
//
// INTERACTIONS
//   bloom.glsl only blooms red/orange/yellow. The sage trail is outside that range, so it
//   gets no extra bloom. A warm trail colour would be bloomed by bloom.glsl too.
// =====================================================================================

// Based on https://gist.github.com/chardskarth/95874c54e29da6b5a36ab7b50ae2d088
float ease(float x) {
    return pow(1.0 - x, 10.0);
}

// Based on Inigo Quilez's 2D distance functions article: https://iquilezles.org/articles/distfunctions2d/
// Potencially optimized by eliminating conditionals and loops to enhance performance and reduce branching
float seg(in vec2 p, in vec2 a, in vec2 b, inout float s, float d) {
    vec2 e = b - a;
    vec2 w = p - a;
    // pq = p - proj with proj = a + e*t; writing w - e*t saves one vector add (IQ's original form).
    vec2 pq = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
    d = min(d, dot(pq, pq));

    float c0 = step(0.0, p.y - a.y);
    float c1 = 1.0 - step(0.0, p.y - b.y);
    float c2 = 1.0 - step(0.0, e.x * w.y - e.y * w.x);
    float allCond = c0 * c1 * c2;
    float noneCond = (1.0 - c0) * (1.0 - c1) * (1.0 - c2);
    float flip = mix(1.0, -1.0, step(0.5, allCond + noneCond));
    s *= flip;
    return d;
}

float getSdfParallelogram(in vec2 p, in vec2 v0, in vec2 v1, in vec2 v2, in vec2 v3) {
    float s = 1.0;
    float d = dot(p - v0, p - v0);

    d = seg(p, v0, v3, s, d);
    d = seg(p, v1, v0, s, d);
    d = seg(p, v2, v1, s, d);
    d = seg(p, v3, v2, s, d);

    return s * sqrt(d);
}

// Named norm, not normalize, so it doesn't shadow the GLSL built-in normalize (as in cursor_smear_rocket.glsl).
vec2 norm(vec2 value, float isPosition) {
    return (value * 2.0 - (iResolution.xy * isPosition)) / iResolution.y;
}

float blend(float t)
{
    float sqr = t * t;
    return sqr / (2.0 * (sqr - t) + 1.0);
}

float determineStartVertexFactor(vec2 a, vec2 b) {
    // Conditions using step
    float condition1 = step(b.x, a.x) * step(a.y, b.y); // a.x < b.x && a.y > b.y
    float condition2 = step(a.x, b.x) * step(b.y, a.y); // a.x > b.x && a.y < b.y

    // If neither condition is met, return 1 (else case)
    return 1.0 - max(condition1, condition2);
}
vec2 getRectangleCenter(vec4 rectangle) {
    return vec2(rectangle.x + (rectangle.z / 2.), rectangle.y - (rectangle.w / 2.));
}

// ---- Settings ---------------------------------------------------------------------

// MODIFIED: colours (upstream: TRAIL_COLOR vec4(1.0, 0.725, 0.161, 1.0) yellow,
//           TRAIL_COLOR_ACCENT vec4(1.0, 0.0, 0.0, 1.0) red-orange).
const vec4 TRAIL_COLOR = vec4(0.612, 0.686, 0.533, 1.0); // sage green #9CAF88
const vec4 TRAIL_COLOR_ACCENT = vec4(0.420, 0.525, 0.384, 1.0); // deeper sage #6B8662 (glow)
const float DURATION = .5;
// Don't draw trail within that distance * cursor size.
// This prevents trails from appearing when typing.
const float DRAW_THRESHOLD = 1.5;
// Don't draw trails within the same line: same line jumps are usually where
// people expect them.
const bool HIDE_TRAILS_ON_THE_SAME_LINE = false;
// Trail taper: width at the tail (previous cursor position) relative to the current cursor;
// 0.0 = tapers to a point, 1.0 = constant width. Mimics the rocket trail shape.
const float TAPER_FACTOR = 0.1;
// The accent-colour halo 1 - smoothstep(sdf, -0.01, 0.001) weighs < 0.5/255 once sdf exceeds this (normalized units);
// used as the corridor-cull margin. Recompute it if the smoothstep constants below change.
const float GLOW_REACH = 0.42;
// MODIFIED (new): trail length as a fraction of the cursor jump (1.0 = original, reaches all the way back
// to the previous cursor position). Lower = shorter trail.
const float TRAIL_LENGTH = 0.3;
// MODIFIED (new): strength of the TRAIL_COLOR_ACCENT glow around the trail (1.0 = original, 0.25 = 75% less).
const float GLOW_STRENGTH = 0.25;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    // Cache UV and sample the previous frame once to avoid repeated reads.
    vec2 uv = fragCoord.xy / iResolution.xy;
    fragColor = texture(iChannel0, uv);

    // Early exit 1: no trail when the window is unfocused or the cursor is hidden (as in cursor_balatro.glsl).
    // This also stops trails from cursor jumps while hidden (TUI redraws).
    if (iFocus == 0 || iCursorVisible == 0) {
        return;
    }

    // Early exit 2: nothing to draw once the animation is over. Compare raw time first: idle frames stop here, skipping blend/pow.
    // blend(t) < 1 for t < 1; if easedProgress underflows to 0 the trail is invisible, and this avoids divide-by-zero/NaN below.
    float t = (iTime - iTimeCursorChange) / DURATION;
    if (t >= 1.0) {
        return;
    }
    float easedProgress = ease(blend(max(t, 0.0)));
    if (easedProgress <= 0.0) {
        return;
    }

    //Normalization for cursor position and size;
    //cursor xy has the postion in a space of -1 to 1;
    //zw has the width and height
    vec4 currentCursor = vec4(norm(iCurrentCursor.xy, 1.), norm(iCurrentCursor.zw, 0.));
    vec4 previousCursor = vec4(norm(iPreviousCursor.xy, 1.), norm(iPreviousCursor.zw, 0.));

    // Early exit 3: no trail for tiny moves (typing). Compare squared distance first to avoid an expensive sqrt.
    vec2 centerCC = getRectangleCenter(currentCursor);
    vec2 centerCP = getRectangleCenter(previousCursor);
    vec2 delta = centerCC - centerCP;
    float lineLengthSq = dot(delta, delta);

    float cursorSize = max(currentCursor.z, currentCursor.w);
    float trailThreshold = DRAW_THRESHOLD * cursorSize;
    bool isOnSeparateLine = HIDE_TRAILS_ON_THE_SAME_LINE ? currentCursor.y != previousCursor.y : true;
    if (lineLengthSq <= trailThreshold * trailThreshold || !isOnSeparateLine) {
        return;
    }

    // Only compute sqrt when it is actually needed.
    float lineLength = sqrt(lineLengthSq);

    //Normalization for fragCoord to a space of -1 to 1;
    vec2 vu = norm(fragCoord, 1.);

    // Early exit 4: pixels beyond the current animation radius get no trail contribution, so skip the SDF.
    // Squared compare; sqrt and division are left for pixels that pass every cull.
    vec2 toEnd = vu - centerCC;
    float distSq = dot(toEnd, toEnd);
    // MODIFIED: * TRAIL_LENGTH caps how far back from the cursor the trail is drawn.
    // Upstream: float radius = lineLength * easedProgress;
    float radius = lineLength * easedProgress * TRAIL_LENGTH;
    if (distSq >= radius * radius) {
        return;
    }

    // Early exit 5: corridor cull (cursor_balatro.glsl Stage 2). All quad vertices lie within reach of the two
    // cursor centers; padded by GLOW_REACH, so pixels outside the capsule are unchanged.
    vec2 fromPrev = vu - centerCP;
    vec2 off = fromPrev - delta * clamp(dot(fromPrev, delta) / lineLengthSq, 0.0, 1.0);
    float reach = (0.5 + TAPER_FACTOR) * length(max(currentCursor.zw, previousCursor.zw)) + GLOW_REACH;
    if (dot(off, off) > reach * reach) {
        return;
    }

    // Early exit 6: keep the cursor cell as-is (equivalent to the old step(sdfCursor, 0.0)), checked before any SDF.
    if (all(lessThanEqual(abs(toEnd), currentCursor.zw * 0.5))) {
        return;
    }

    float alphaModifier = sqrt(distSq) / radius;

    // Anti-aliasing edge width: equals norm(vec2(2.,2.),0.).x = 2.*2./iResolution.y,
    // computed once instead of per pixel inside smoothstep.
    float aaWidth = 4.0 / iResolution.y;

    //When drawing a parellelogram between cursors for the trail i need to determine where to start at the top-left or top-right vertex of the cursor
    float vertexFactor = determineStartVertexFactor(currentCursor.xy, previousCursor.xy);
    float invertedVertexFactor = 1.0 - vertexFactor;

    //Tapered trail: full width at the current cursor, narrowed by TAPER_FACTOR at the previous one,
    //giving a wide-head, narrow-tail rocket trail (as in cursor_smear_rocket.glsl).
    vec2 currentWidth = currentCursor.zw;
    vec2 previousWidth = currentCursor.zw * TAPER_FACTOR;

    //Set every vertex of my parellogram
    //v0, v1 = current cursor (full width); v2, v3 = previous cursor (narrowed)
    vec2 v0 = vec2(currentCursor.x + currentWidth.x * vertexFactor, currentCursor.y - currentWidth.y);
    vec2 v1 = vec2(currentCursor.x + currentWidth.x * invertedVertexFactor, currentCursor.y);
    vec2 v2 = vec2(previousCursor.x + previousWidth.x * invertedVertexFactor, previousCursor.y);
    vec2 v3 = vec2(previousCursor.x + previousWidth.x * vertexFactor, previousCursor.y - previousWidth.y);

    float sdfTrail = getSdfParallelogram(vu, v0, v1, v2, v3);

    vec4 newColor = fragColor;
    // MODIFIED: glow layer scaled by GLOW_STRENGTH (upstream had no multiplier).
    newColor = mix(newColor, TRAIL_COLOR_ACCENT, GLOW_STRENGTH * (1.0 - smoothstep(sdfTrail, -0.01, 0.001)));
    // Solid trail body with an anti-aliased edge.
    newColor = mix(newColor, TRAIL_COLOR, 1.0 - smoothstep(0.0, aaWidth, sdfTrail));
    fragColor = mix(fragColor, newColor, 1.0 - alphaModifier);
}
