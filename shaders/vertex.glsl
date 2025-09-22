uniform vec2 uMouse; 
uniform vec2 aspect;
uniform float uEnter;
uniform float time;

varying vec2 vUv;
varying float vCircle;

void main() {
    vUv = uv;
    vec3 pos = position;

    // Calculate circle mask based on mouse position

    vec2 aspectCorreactMouse = vec2(uMouse.x * aspect.x/aspect.y,uMouse.y);
    vec2 aspectCorreactUv = vec2(uv.x * aspect.x/aspect.y,uv.y);

    float radius = 0.5;
    float amplitude = 20.;
    float frequency = 30.;
    
    float circle = smoothstep(radius, 0.0, distance(aspectCorreactMouse, aspectCorreactUv));
    float wave = sin(distance(aspectCorreactMouse, aspectCorreactUv) * frequency - time * 3.) * amplitude;
    

    pos.z += wave * circle * uEnter;
    pos.x += -uMouse.x * 0.12;
    float scale = 0.14;
    pos.xy *= 1. + scale * uEnter;

    vCircle = wave * circle * uEnter;

    gl_Position = projectionMatrix * modelViewMatrix * vec4(pos, 1.0);
}