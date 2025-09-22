// === Uniforms ===
// These values are passed in from your application and remain unchanged
uniform sampler2D uTexture1; // First texture (e.g., current frame)
uniform sampler2D uTexture2; // Second texture (e.g., next frame)
uniform float uEnter;        // Transition progress (0.0 → 1.0)
uniform float time;          // Elapsed time for wave animation
uniform vec2 pixels;         // Render resolution (width, height)
uniform vec2 accel;          // Acceleration vector controlling slide direction

// Interpolated UV coordinates from the vertex shader
varying vec2 vUv;
varying float vCircle;
// === Helper functions ===

// Mirrors UV coordinates for seamless wrapping
vec2 mirrored(vec2 v) {
    vec2 m = mod(v, 2.0);
    return mix(m, 2.0 - m, step(1.0, m));
}

// Generates a triangle wave (oscillates between 0–1)
float tri(float p) {
    return mix(p, 1.0 - p, step(0.5, p)) * 1.0;
}

void main() {

     // Convert screen coordinates to normalized UV space
    vec2 screenUV = gl_FragCoord.xy / pixels.xy;

    // Clamp progress so it stays within [0,1]
    float progress = clamp(uEnter, 0.0, 1.0);

    // Add a delay effect based on position for staggered transitions
    float delay = progress * 5.5 - screenUV.y * 3.5 + screenUV.x - 1.;
    delay = clamp(delay, 0.0, 1.0);

    // Compute translation values for sliding textures
    vec2 slide = progress + delay * accel;
    vec2 slideTex1 = vec2(-0.5, 1.0) * slide;
    vec2 slideTex2 = vec2(-0.5, 1.0) * (slide - 1.0 - accel);

    // Create a sine-based wave distortion for a wavy animation
    vec2 waveOffset = sin(sin(time) * vec2(0.0, 0.3) + vUv.yx * vec2(0.0, 4.0)) * vec2(0.0, 0.5);

    // Blend wave intensity based on progress and delay
    vec2 distortion = waveOffset * (tri(progress) * 0.5 + tri(delay) * .5);

    // Calculate texture coordinates for sampling
    vec2 uvTex1 = vUv + slideTex1 + distortion;
    vec2 uvTex2 = vUv + slideTex2 + distortion;

    // Sample both textures with mirrored wrapping
    vec4 color1 = texture2D(uTexture1, mirrored(uvTex1));
    vec4 color2 = texture2D(uTexture2, mirrored(uvTex2));

    // Blend the two textures based on delay
    vec4 finalColor = mix(color1, color2, delay);

    gl_FragColor.rgb += vCircle / 220.;
    gl_FragColor = finalColor;

    // gl_FragColor = texture2D(uTexture1, vUv);
}