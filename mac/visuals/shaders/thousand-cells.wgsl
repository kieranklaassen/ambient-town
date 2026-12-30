struct U {
uRes: vec2<f32>,
uTime: f32,
uLoop: f32,
uTravel: f32,
uLevel: f32,
uLow: f32,
uMid: f32,
uHigh: f32,
uDrone: f32,
uPad: f32,
uTexture: f32,
uPhrase: f32,
uHits: f32,
uCue: f32,
uKeys: f32,
uMic: f32,
uEnergy: f32,
uSpace: f32,
uTone: f32,
uSize: f32,
uHue: f32,
uCalm: f32,
uPull: f32,
uArcMid: f32,
uArcWide: f32,
uVar: f32,
uBands: array<f32, 16>,
uKind: array<vec3<f32>, 5>,
uOwn: array<f32, 8>,
uWorld: f32,
uStand: vec4<f32>,
uBend: vec3<f32>,
uTones: array<vec3<f32>, 3>,
uToned: f32,
uMistFrom: f32,
uEdge: f32,
uTouch: vec4<f32>,
uMist: vec4<f32>,
}
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> tcPx: f32;
var<private> tcTall: f32;
var<private> tcDeep: f32;
var<private> tcGust: f32;
var<private> tcK0_: vec2<f32>;
var<private> tcK1_: vec2<f32>;
var<private> tcK2_: vec2<f32>;
var<private> tcK3_: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e416 = (*p);
(*p) = fract((_e416 * vec2<f32>(105.354f, 406.228f)));
let _e419 = (*p);
let _e420 = (*p);
let _e423 = (*p);
(*p) = (_e423 + vec2(dot(_e419, (_e420 + vec2<f32>(47.04f, 47.04f)))));
let _e427 = (*p)[0u];
let _e429 = (*p)[1u];
return fract((_e427 * _e429));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e416 = (*c);
let _e424 = (*c)[2u];
let _e428 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e416.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e428)) * _e424);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e418 = (*c_1);
let _e423 = (*c_1);
let _e429 = (*c_1)[2u];
let _e431 = (*c_1)[1u];
let _e434 = mix(vec4<f32>(_e418.z, _e418.y, -1f, 0.6666667f), vec4<f32>(_e423.y, _e423.z, 0f, -0.33333334f), vec4(step(_e429, _e431)));
q = _e434;
let _e437 = (*c_1)[0u];
let _e442 = (*c_1)[0u];
let _e447 = q[0u];
let _e448 = (*c_1)[0u];
r = mix(vec4<f32>(_e434.x, _e434.y, _e434.w, _e437), vec4<f32>(_e442, _e434.y, _e434.z, _e434.x), vec4(step(_e447, _e448)));
let _e453 = r[0u];
let _e455 = r[3u];
let _e457 = r[1u];
let _e459 = (_e453 - min(_e455, _e457));
let _e461 = r[2u];
let _e462 = r[3u];
let _e463 = r[1u];
let _e470 = r[0u];
let _e473 = r[0u];
return vec3<f32>(abs((_e461 + ((_e462 - _e463) / ((6f * _e459) + 0.000001f)))), (_e459 / (_e470 + 0.000001f)), _e473);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5436_: bool;
let _e420 = given.uCalm;
let _e421 = (_e420 <= 0f);
phi_5436_ = _e421;
if _e421 {
let _e423 = given.uPull;
phi_5436_ = (_e423 <= 0f);
}
let _e426 = phi_5436_;
if _e426 {
let _e427 = (*c_2);
return _e427;
}
let _e428 = (*c_2);
param = _e428;
let _e429 = gradeToHsv_f((&param));
h = _e429;
let _e431 = given.uArcMid;
let _e433 = given.uArcWide;
let _e435 = h[0u];
let _e443 = h[1u];
let _e446 = h[2u];
param_1 = vec3<f32>(fract((_e431 + (_e433 * sin((6.2831855f * (_e435 - 0.32f)))))), (_e443 * 0.9f), _e446);
let _e448 = gradeToRgb_f((&param_1));
let _e449 = (*c_2);
let _e451 = given.uPull;
(*c_2) = mix(_e449, _e448, vec3(_e451));
let _e454 = (*c_2);
let _e456 = (*c_2);
(*c_2) = mix(_e456, vec3(dot(_e454, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e420));
let _e460 = min(_e420, 0.5f);
let _e461 = (*c_2);
return ((_e461 * (1f - (0.2f * _e460))) + vec3((0.024f * _e460)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e417 = (*turn);
let _e418 = (_e417 * 6.2831855f);
let _e419 = cos(_e418);
let _e420 = (*c_3);
let _e422 = (*c_3);
let _e427 = (*c_3);
return (((_e420 * _e419) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e422) * sin(_e418))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e427)) * (1f - _e419)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e416 = (*c_4);
return dot(_e416, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6051_: f32;
var phi_6052_: vec3<f32>;
var phi_6053_: f32;
let _e420 = (*c_5);
let _e424 = given.uTouch[0u];
(*c_5) = (min(_e420, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e424)));
let _e428 = (*c_5);
let _e431 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e428, vec3((1f + (select(1.1f, 0.7f, (_e431 < 0f)) * _e431)))), vec3<f32>(0f, 0f, 0f));
let _e439 = (*c_5);
param_2 = _e439;
let _e440 = worldLight_f((&param_2));
let _e443 = given.uTouch[3u];
phi_6051_ = _e440;
if (_e443 > 0f) {
let _e445 = (*c_5);
(*c_5) = max((_e445 + vec3((_e443 * (1f - (2f * min(_e440, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e453 = (*c_5);
param_3 = _e453;
let _e454 = worldLight_f((&param_3));
phi_6051_ = _e454;
}
let _e456 = phi_6051_;
let _e458 = given.uToned;
if (_e458 > 0f) {
let _e460 = clamp(_e456, 0f, 1f);
if (_e460 < 0.5f) {
let _e464 = given.uTones[0i];
let _e467 = given.uTones[1i];
phi_6052_ = mix(_e464, _e467, vec3(smoothstep(0f, 0.5f, _e460)));
} else {
let _e473 = given.uTones[1i];
let _e476 = given.uTones[2i];
phi_6052_ = mix(_e473, _e476, vec3(smoothstep(0.5f, 1f, _e460)));
}
let _e481 = phi_6052_;
let _e482 = (*c_5);
(*c_5) = mix(_e482, _e481, vec3(_e458));
}
let _e485 = (*c_5);
param_4 = _e485;
let _e486 = worldLight_f((&param_4));
let _e488 = (*c_5);
let _e491 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e486), _e488, vec3((1f + (select(1.2f, 1f, (_e491 < 0f)) * _e491)))), vec3<f32>(0f, 0f, 0f));
let _e501 = given.uMist[3u];
if (_e501 > 0f) {
let _e504 = (*p_1)[1u];
let _e506 = clamp((0.5f + _e504), 0f, 1f);
let _e508 = given.uMistFrom;
if (_e508 < 0f) {
phi_6053_ = mix(1f, (1f - _e506), -(_e508));
} else {
phi_6053_ = mix(1f, _e506, _e508);
}
let _e515 = phi_6053_;
let _e516 = (*c_5);
let _e518 = given.uMist;
(*c_5) = mix(_e516, _e518.xyz, vec3(clamp((_e501 * mix(1f, (1.4f * _e515), abs(_e508))), 0f, 1f)));
}
let _e527 = (*c_5);
let _e529 = given.uEdge;
let _e530 = (*p_1);
return (_e527 * (1f - (_e529 * smoothstep(0.3f, 1.05f, length((_e530 * vec2<f32>(0.8f, 1.1f)))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_340_: bool;
var phi_347_: bool;
var phi_354_: bool;
let _e417 = (*uv)[0u];
let _e418 = (_e417 < 0f);
phi_340_ = _e418;
if !(_e418) {
let _e420 = (*uv)[0u];
phi_340_ = (_e420 > 1f);
}
let _e423 = phi_340_;
phi_347_ = _e423;
if !(_e423) {
let _e426 = (*uv)[1u];
phi_347_ = (_e426 < 0f);
}
let _e429 = phi_347_;
phi_354_ = _e429;
if !(_e429) {
let _e432 = (*uv)[1u];
phi_354_ = (_e432 > 1f);
}
let _e435 = phi_354_;
if _e435 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e436 = (*uv);
let _e437 = textureSample(uMapT, uMapS, _e436);
return _e437;
}
fn tcInk_f(x: ptr<function, f32>, y: ptr<function, f32>) -> vec4<f32> {
var m: vec4<f32>;
var param_5: vec2<f32>;
var c_6: vec3<f32>;
let _e420 = (*x);
let _e421 = (*y);
param_5 = vec2<f32>(_e420, _e421);
let _e423 = piece_f((&param_5));
m = _e423;
let _e426 = m[0u];
let _e428 = m[1u];
let _e430 = m[2u];
let _e436 = max((_e423.xyz - vec3((0.55f * min(_e426, min(_e428, _e430))))), vec3<f32>(0f, 0f, 0f));
c_6 = _e436;
let _e438 = c_6[0u];
let _e440 = c_6[1u];
let _e443 = c_6[2u];
let _e447 = (_e436 / vec3(max(max(_e438, _e440), max(_e443, 0.02f))));
let _e450 = (((_e447 * _e447) * _e447) + vec3<f32>(0.02f, 0.02f, 0.02f));
c_6 = _e450;
let _e454 = ((_e450 * 0.14f) / vec3(dot(_e450, vec3<f32>(0.28f, 0.48f, 0.24f))));
let _e456 = m[3u];
return vec4<f32>(_e454.x, _e454.y, _e454.z, clamp((_e456 * 1.3f), 0f, 1f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e421 = (*p_2);
let _e422 = floor(_e421);
let _e423 = (*p_2);
let _e424 = fract(_e423);
f = ((_e424 * _e424) * (vec2<f32>(3f, 3f) - (_e424 * 2f)));
param_6 = _e422;
let _e429 = hash21_f((&param_6));
param_7 = (_e422 + vec2<f32>(1f, 0f));
let _e431 = hash21_f((&param_7));
let _e433 = f[0u];
param_8 = (_e422 + vec2<f32>(0f, 1f));
let _e436 = hash21_f((&param_8));
param_9 = (_e422 + vec2<f32>(1f, 1f));
let _e438 = hash21_f((&param_9));
let _e439 = f[0u];
let _e442 = f[1u];
return mix(mix(_e429, _e431, _e433), mix(_e436, _e438, _e439), _e442);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e416 = (*n);
return fract((sin((_e416 * 127.1f)) * 43758.547f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e416 = (*a);
let _e417 = cos(_e416);
let _e418 = (*a);
let _e419 = sin(_e418);
return mat2x2<f32>(vec2<f32>(_e417, -(_e419)), vec2<f32>(_e419, _e417));
}
fn tcS_f(i: ptr<function, f32>) -> f32 {
let _e416 = (*i);
let _e418 = (*i);
let _e419 = tcDeep;
return ((1.2f * _e416) / (_e418 + _e419));
}
fn tcAt_f(s: ptr<function, f32>) -> vec2<f32> {
let _e416 = tcK0_;
let _e417 = (*s);
let _e418 = tcK1_;
let _e419 = (*s);
let _e420 = tcK2_;
let _e421 = (*s);
let _e422 = tcK3_;
return (_e416 + ((_e418 + ((_e420 + (_e422 * _e421)) * _e419)) * _e417));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e418 = (*p_3);
param_10 = _e418;
let _e419 = hash21_f((&param_10));
let _e420 = (*p_3);
param_11 = ((_e420 + vec2(_e419)) + vec2<f32>(17.3f, 17.3f));
let _e424 = hash21_f((&param_11));
return vec2<f32>(_e419, _e424);
}
fn tcBehind_f(c_7: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: vec2<f32>;
var d: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var phi_5609_: i32;
let _e428 = given.uOwn[5i];
if (_e428 > 0f) {
let _e430 = (*c_7);
let _e432 = (*c_7);
let _e435 = given.uKind[1i];
let _e437 = (*p_4)[1u];
(*c_7) = mix(_e432, (mix(_e435, vec3<f32>(1f, 1f, 1f), vec3((0.35f + (0.45f * (1f - smoothstep(-0.5f, 0.1f, _e437)))))) * (0.35f + (0.72f * dot(_e430, vec3<f32>(0.3f, 0.55f, 0.15f))))), vec3((0.75f * _e428)));
}
let _e452 = given.uOwn[2i];
if (_e452 > 0f) {
let _e455 = (*p_4)[1u];
let _e457 = clamp((0.5f - _e455), 0f, 1f);
let _e463 = given.uKind[0i];
let _e470 = (*p_4);
let _e471 = (_e470 * 46f);
let _e474 = floor(_e471);
param_12 = _e474;
let _e475 = hash21_f((&param_12));
param_13 = (_e474 + vec2<f32>(3f, 3f));
let _e477 = hash22_f((&param_13));
let _e491 = (*p_4)[1u];
let _e495 = (*c_7);
(*c_7) = mix(_e495, ((mix(vec3<f32>(0.02f, 0.03f, 0.06f), vec3<f32>(0.05f, 0.075f, 0.12f), vec3((_e457 * _e457))) + (_e463 * (0.03f + (((0.1f * _e457) * _e457) * _e457)))) + ((((vec3<f32>(0.75f, 0.78f, 0.8f) * (1f - smoothstep(0.02f, 0.08f, length(((fract(_e471) - vec2<f32>(0.5f, 0.5f)) - ((_e477 - vec2<f32>(0.5f, 0.5f)) * 0.6f)))))) * step(0.9f, _e475)) * (0.25f + (4f * (_e475 - 0.9f)))) * smoothstep(-0.3f, 0.2f, _e491))), vec3(_e452));
}
if (_e452 < 0f) {
let _e499 = (*p_4);
param_14 = (_e499 * vec2<f32>(70f, 240f));
let _e501 = noise_f((&param_14));
param_15 = 1f;
let _e502 = rot_f((&param_15));
let _e503 = (*p_4);
param_16 = ((_e502 * _e503) * vec2<f32>(60f, 300f));
let _e506 = noise_f((&param_16));
let _e508 = (*c_7);
let _e512 = (*p_4);
let _e513 = (*p_4);
(*c_7) = mix(_e508, ((vec3<f32>(0.93f, 0.905f, 0.85f) * (0.97f + (0.025f * (_e501 + _e506)))) - vec3((0.06f * dot(_e512, _e513)))), vec3(-(_e452)));
}
let _e523 = given.uOwn[3i];
if (_e523 > 0f) {
let _e525 = (*p_4);
let _e527 = given.uVar;
let _e531 = (_e525 - select(vec2<f32>(0.2f, 0.06f), vec2<f32>(0.1f, -0.04f), vec2((_e527 < 0.5f))));
d = _e531;
let _e532 = length(_e531);
let _e535 = given.uKind[4i];
let _e538 = given.uKind[3i];
let _e541 = vec3(max(_e428, 0f));
let _e545 = (*c_7);
let _e547 = given.uLevel;
(*c_7) = mix(_e545, (mix(vec3<f32>(1f, 0.72f, 0.42f), mix(_e535, _e538, vec3<f32>(0.35f, 0.35f, 0.35f)), _e541) * (0.85f + (0.2f * _e547))), vec3((((_e523 * 0.75f) * exp(((-(_e532) * _e532) * 3.2f))) * (1f - (0.6f * max(_e452, 0f))))));
let _e563 = (*c_7);
let _e568 = d[1u];
(*c_7) = mix(_e563, mix(vec3<f32>(1f, 0.93f, 0.74f), mix(_e535, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)), _e541), vec3(((_e523 * (1f - smoothstep(0.268f, 0.272f, _e532))) * (0.86f + (0.14f * smoothstep(-0.25f, 0.2f, _e568))))));
}
if (_e523 < 0f) {
let _e576 = (*c_7);
let _e577 = mix(_e576, vec3<f32>(0.75f, 0.75f, 0.75f), vec3<f32>(0.15f, 0.15f, 0.15f));
let _e580 = given.uKind[0i];
phi_5609_ = 0i;
loop {
let _e588 = phi_5609_;
if (_e588 < 4i) {
let _e590 = f32(_e588);
let _e592 = (*p_4)[0u];
let _e599 = given.uTime;
let _e604 = (((_e592 * (0.9f + (0.35f * _e590))) + (_e590 * 7.3f)) + (((0.004f * _e599) * (_e590 + 1f)) * 0.3f));
param_17 = vec2<f32>((_e604 * 2.1f), _e590);
let _e611 = noise_f((&param_17));
param_18 = vec2<f32>((_e604 * 6f), (_e590 + 9f));
let _e618 = noise_f((&param_18));
param_19 = vec2<f32>((_e604 * 24f), _e590);
let _e623 = noise_f((&param_19));
let _e625 = ((((-0.13f - (0.105f * _e590)) + ((0.17f - (0.025f * _e590)) * (_e611 - 0.5f))) + (0.05f * _e618)) + (0.012f * _e623));
let _e626 = tcPx;
let _e628 = tcPx;
let _e630 = (*p_4)[1u];
let _e638 = (*p_4)[1u];
let _e645 = (*c_7);
(*c_7) = mix(_e645, mix(mix(_e577, (mix(vec3<f32>(0.16f, 0.21f, 0.22f), (_e580 * 0.35f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (1f - (0.7f * max(_e452, 0f)))), vec3((0.22f + (0.24f * _e590)))), _e577, vec3((0.75f * clamp(((_e625 - _e638) * 5f), 0f, 1f)))), vec3(((1f - smoothstep(-(_e626), _e628, (_e630 - _e625))) * min(1f, (_e523 * -2f)))));
continue;
} else {
break;
}
continuing {
phi_5609_ = (_e588 + 1i);
}
}
}
let _e653 = (*c_7);
return _e653;
}
fn tcDusk_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var phi_5830_: vec3<f32>;
let _e420 = (*p_5)[1u];
let _e421 = (_e420 + 0.5f);
let _e423 = (*p_5)[0u];
let _e429 = (*p_5)[0u];
let _e434 = mix(mix(vec3<f32>(0.93f, 0.89f, 0.8f), vec3<f32>(0.74f, 0.82f, 0.82f), vec3(smoothstep(0f, 0.75f, (_e421 - (0.15f * _e423))))), vec3<f32>(0.5f, 0.64f, 0.7f), vec3(smoothstep(0.35f, 1.25f, (_e421 - (0.2f * _e429)))));
phi_5830_ = _e434;
if (_e421 < 0.15f) {
let _e436 = (*p_5)[0u];
param_20 = vec2<f32>((_e436 * 2.3f), 1f);
let _e439 = noise_f((&param_20));
let _e442 = (*p_5)[0u];
param_21 = vec2<f32>((_e442 * 11f), 4f);
let _e445 = noise_f((&param_21));
let _e448 = (*p_5)[0u];
let _e452 = tcPx;
let _e454 = tcPx;
let _e459 = (-0.412f - _e420);
let _e463 = (*p_5)[0u];
param_22 = vec2<f32>((_e463 * 3f), (30f * log((0.02f + max(_e459, 0f)))));
let _e470 = noise_f((&param_22));
let _e474 = tcPx;
let _e476 = tcPx;
phi_5830_ = mix(mix(_e434, mix(vec3<f32>(0.7f, 0.77f, 0.78f), _e434, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(smoothstep(-(_e452), _e454, ((((0.092f + (0.018f * _e439)) + (0.01f * _e445)) - (0.02f * _e448)) - _e421)))), (mix(vec3<f32>(0.87f, 0.83f, 0.74f), vec3<f32>(0.7f, 0.7f, 0.64f), vec3(smoothstep(0f, 0.09f, _e459))) * (0.96f + (0.08f * _e470))), vec3(smoothstep(-(_e474), _e476, _e459)));
}
let _e481 = phi_5830_;
return _e481;
}
fn tcLine_f() {
var w: vec3<f32>;
var st: vec2<f32>;
var phi_5825_: vec2<f32>;
var phi_5824_: vec2<f32>;
var phi_5823_: vec2<f32>;
var phi_5822_: vec2<f32>;
var phi_5829_: vec2<f32>;
var phi_5828_: vec2<f32>;
var phi_5827_: vec2<f32>;
var phi_5826_: vec2<f32>;
let _e418 = given.uLow;
let _e419 = (0.05f * _e418);
tcDeep = 11.8f;
let _e422 = given.uOwn[0i];
if (_e422 != 0f) {
let _e425 = tcDeep;
tcDeep = (_e425 * exp2(_e422));
}
let _e429 = (vec2<f32>(-0.12f, (-0.6f + _e419)) * 3f);
let _e432 = (vec2<f32>(1.1f, (-0.12f + _e419)) * 3f);
let _e435 = vec2<f32>(0.06f, (0.39f + (_e418 * 0.020000001f)));
let _e438 = given.uOwn[4i];
phi_5825_ = _e435;
phi_5824_ = _e432;
phi_5823_ = _e429;
phi_5822_ = vec2<f32>(-0.66f, -0.17f);
if (_e438 > 0f) {
let _e440 = vec2(_e438);
phi_5825_ = mix(_e435, vec2<f32>(0.34f, 0.45f), _e440);
phi_5824_ = mix(_e432, (vec2<f32>(-0.12f, (0.12f + _e419)) * 3f), _e440);
phi_5823_ = mix(_e429, (vec2<f32>(0.22f, (-0.2f + _e419)) * 3f), _e440);
phi_5822_ = mix(vec2<f32>(-0.66f, -0.17f), vec2<f32>(-0.34f, -0.31f), _e440);
}
let _e452 = phi_5825_;
let _e454 = phi_5824_;
let _e456 = phi_5823_;
let _e458 = phi_5822_;
phi_5829_ = _e452;
phi_5828_ = _e454;
phi_5827_ = _e456;
phi_5826_ = _e458;
if (_e438 < 0f) {
let _e461 = vec2(-(_e438));
phi_5829_ = mix(_e452, vec2<f32>(0.8f, -0.34f), _e461);
phi_5828_ = mix(_e454, (vec2<f32>(0.5f, (0.52f + _e419)) * 3f), _e461);
phi_5827_ = mix(_e456, (vec2<f32>(-0.42f, (0.62f + _e419)) * 3f), _e461);
phi_5826_ = mix(_e458, vec2<f32>(-0.62f, -0.3f), _e461);
}
let _e473 = phi_5829_;
let _e475 = phi_5828_;
let _e477 = phi_5827_;
let _e479 = phi_5826_;
let _e481 = given.uTime;
w = (vec3<f32>(0.006f, 0.05f, 0.02f) * sin(((vec3<f32>(0.31f, 0.23f, 0.17f) * _e481) + vec3<f32>(0f, 2f, 4.2f))));
let _e486 = tcGust;
let _e487 = (vec2<f32>(0.1f, 0.12f) * _e486);
let _e489 = w[0u];
tcK0_ = (_e479 + (vec2<f32>(0.5f, 1f) * _e489));
let _e492 = (_e479 * 3f);
let _e495 = w[1u];
let _e496 = w[0u];
tcK1_ = (((_e477 - _e492) + (vec2<f32>(0.5f, 1f) * (_e495 - (2f * _e496)))) + (_e487 * 1.6f));
let _e506 = w[0u];
let _e507 = w[1u];
let _e510 = w[2u];
tcK2_ = ((((_e492 - (_e477 * 2f)) + _e475) + (vec2<f32>(0.5f, 1f) * ((_e506 - _e507) + _e510))) - (_e487 * 4.1f));
tcK3_ = ((((_e477 - _e479) - _e475) + _e473) + (_e487 * 2.5f));
let _e521 = tcTall;
let _e524 = tcTall;
let _e527 = vec2<f32>((1f - (0.28f * _e521)), (1f + (0.9f * _e524)));
st = _e527;
let _e528 = tcK0_;
let _e531 = st[1u];
tcK0_ = ((_e528 * _e527) + vec2<f32>(0f, (0.3f * (_e531 - 1f))));
let _e536 = tcK1_;
tcK1_ = (_e536 * _e527);
let _e538 = tcK2_;
tcK2_ = (_e538 * _e527);
let _e540 = tcK3_;
tcK3_ = (_e540 * _e527);
return;
}
fn tcTrain_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 5>;
var param_23: vec2<f32>;
var param_24: vec3<f32>;
var param_25: vec2<f32>;
var tr: vec3<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var T: vec2<f32>;
var uw: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var far: vec4<f32>;
var param_39: f32;
var param_40: f32;
var near: vec4<f32>;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var phi_3596_: bool;
var phi_3603_: bool;
var phi_5834_: vec3<f32>;
var phi_5842_: f32;
var phi_5970_: vec2<f32>;
var phi_5839_: i32;
var phi_5836_: i32;
var phi_5835_: i32;
var phi_5973_: i32;
var phi_5972_: i32;
var local: i32;
var phi_5929_: vec3<f32>;
var phi_5843_: vec2<f32>;
var phi_5837_: i32;
var local_1: i32;
var phi_5845_: f32;
var phi_5844_: f32;
var phi_5849_: f32;
var phi_5854_: f32;
var phi_5910_: f32;
var phi_5906_: f32;
var phi_5861_: vec3<f32>;
var phi_5862_: vec3<f32>;
var phi_5863_: vec3<f32>;
var phi_5865_: vec3<f32>;
var phi_5864_: vec3<f32>;
var phi_5894_: vec3<f32>;
var phi_5876_: vec3<f32>;
var phi_5897_: vec3<f32>;
var phi_5882_: f32;
var phi_5889_: f32;
var phi_5913_: f32;
var phi_5916_: f32;
var phi_5958_: vec3<f32>;
var phi_5955_: f32;
var phi_5961_: vec3<f32>;
var phi_5959_: f32;
var phi_5962_: vec3<f32>;
var phi_5964_: vec3<f32>;
var phi_6042_: vec3<f32>;
var phi_5963_: vec3<f32>;
var local_2: vec2<f32>;
var local_3: i32;
var local_4: i32;
var local_5: vec2<f32>;
var local_6: i32;
let _e445 = given.uDrone;
let _e447 = given.uPad;
let _e449 = given.uTexture;
let _e451 = given.uPhrase;
let _e453 = given.uMic;
let _e456 = given.uKeys;
lv = array<f32, 5>(_e445, _e447, _e449, max(_e451, _e453), _e456);
let _e459 = given.uCue;
let _e461 = (1f - _e459);
tcGust = ((4f * _e459) * _e461);
tcLine_f();
let _e463 = (*p_6);
param_23 = _e463;
let _e464 = tcDusk_f((&param_23));
let _e467 = given.uOwn[5i];
let _e468 = (_e467 > 0f);
phi_3596_ = _e468;
if !(_e468) {
let _e472 = given.uOwn[2i];
phi_3596_ = (_e472 != 0f);
}
let _e475 = phi_3596_;
phi_3603_ = _e475;
if !(_e475) {
let _e479 = given.uOwn[3i];
phi_3603_ = (_e479 != 0f);
}
let _e482 = phi_3603_;
phi_5834_ = _e464;
if _e482 {
param_24 = _e464;
let _e483 = (*p_6);
param_25 = _e483;
let _e484 = tcBehind_f((&param_24), (&param_25));
phi_5834_ = _e484;
}
let _e486 = phi_5834_;
let _e489 = given.uOwn[2i];
let _e490 = max(_e489, 0f);
let _e493 = given.uOwn[0i];
phi_5842_ = 1f;
if (_e493 != 0f) {
phi_5842_ = exp2((-0.35f * _e493));
}
let _e498 = phi_5842_;
let _e499 = pow(_e486, vec3<f32>(2.2f, 2.2f, 2.2f));
tr = vec3<f32>(1f, 1f, 1f);
let _e501 = given.uLoop;
let _e507 = given.uTime;
param_26 = 0f;
let _e510 = tcAt_f((&param_26));
phi_5970_ = _e510;
phi_5839_ = 0i;
phi_5836_ = 60i;
phi_5835_ = 0i;
loop {
let _e512 = phi_5970_;
let _e514 = phi_5839_;
let _e516 = phi_5836_;
let _e518 = phi_5835_;
local = _e516;
local_6 = _e516;
local_1 = _e514;
if (_e518 < 15i) {
let _e521 = (4f * f32(_e518));
let _e522 = tcDeep;
let _e524 = (1f + (_e521 / _e522));
param_27 = (_e521 + 4f);
let _e527 = tcS_f((&param_27));
param_28 = _e527;
let _e528 = tcAt_f((&param_28));
let _e531 = (*p_6);
let _e532 = (_e531 - ((_e512 + _e528) * 0.5f));
let _e540 = tcPx;
let _e542 = (((0.52f * length((_e528 - _e512))) + (((0.44f / _e524) * (1f / _e524)) * _e498)) + (3f * _e540));
local_2 = _e528;
phi_5973_ = _e514;
phi_5972_ = _e516;
if (dot(_e532, _e532) < (_e542 * _e542)) {
let _e546 = (4i * _e518);
phi_5973_ = (_e546 + 4i);
phi_5972_ = min(_e516, _e546);
}
let _e550 = phi_5973_;
let _e552 = phi_5972_;
local_3 = _e550;
local_4 = _e552;
continue;
} else {
break;
}
continuing {
let _e1263 = local_2;
phi_5970_ = _e1263;
let _e1266 = local_3;
phi_5839_ = _e1266;
let _e1269 = local_4;
phi_5836_ = _e1269;
phi_5835_ = (_e518 + 1i);
}
}
let _e555 = local;
param_29 = f32(_e555);
let _e557 = tcS_f((&param_29));
param_30 = _e557;
let _e558 = tcAt_f((&param_30));
phi_5929_ = vec3<f32>(0f, 0f, 0f);
phi_5843_ = _e558;
let _e1280 = local_6;
phi_5837_ = _e1280;
loop {
let _e560 = phi_5929_;
let _e562 = phi_5843_;
let _e564 = phi_5837_;
let _e566 = local_1;
phi_5963_ = _e560;
if (_e564 < _e566) {
let _e568 = f32(_e564);
param_31 = _e568;
let _e569 = tcS_f((&param_31));
let _e570 = tcDeep;
let _e572 = (1f + (_e568 / _e570));
let _e576 = (((1f / _e572) * (0.205f / _e572)) * _e498);
let _e577 = (*p_6);
let _e578 = (_e577 - _e562);
param_32 = (_e568 + 1f);
let _e580 = tcS_f((&param_32));
param_33 = _e580;
let _e581 = tcAt_f((&param_33));
let _e585 = tcPx;
let _e587 = tcPx;
local_5 = _e581;
if (dot(_e578, _e578) > (((4.6f * _e576) * _e576) + ((9f * _e585) * _e587))) {
phi_6042_ = _e560;
continue;
}
let _e593 = normalize(((_e581 - _e562) + vec2<f32>(0.000001f, 0.000001f)));
T = _e593;
let _e595 = T[1u];
let _e598 = T[0u];
let _e602 = given.uSpace;
let _e605 = ((_e569 * _e569) * (0.1f + (0.5f * _e602)));
let _e606 = tcPx;
let _e607 = (_e606 / _e576);
let _e608 = (_e569 - _e501);
let _e613 = ((smoothstep(0f, 0.07f, _e501) * (1f - smoothstep(0.93f, 1f, _e501))) * exp(((_e608 * -14.285714f) * (_e608 * 14.285714f))));
let _e615 = given.uHits;
let _e618 = (_e569 - ((1f - _e615) * 1.1f));
let _e622 = ((_e569 - (_e461 * 1.1f)) - 0.08f);
let _e639 = tcGust;
let _e642 = mix(((0.6f + ((0.08f * sin((_e507 * 0.37f))) * (1f - (_e568 * 0.03f)))) + (0.12f * _e639)), 1f, _e613);
let _e644 = (dot(_e578, vec2<f32>(-(_e595), _e598)) / _e576);
let _e645 = dot(_e578, _e593);
let _e647 = (_e645 / (_e576 * _e642));
let _e648 = vec2<f32>(_e644, _e647);
let _e649 = length(_e648);
let _e652 = given.uOwn[7i];
phi_5845_ = _e647;
phi_5844_ = _e644;
if (_e652 < 0f) {
param_34 = (-(_e652) * ((_e507 * 0.32f) + (_e568 * 0.21f)));
let _e659 = rot_f((&param_34));
uw = (_e659 * _e648);
let _e662 = uw[0u];
let _e664 = uw[1u];
phi_5845_ = _e664;
phi_5844_ = _e662;
}
let _e666 = phi_5845_;
let _e668 = phi_5844_;
let _e671 = given.uOwn[1i];
phi_5849_ = _e649;
if (_e671 > 0f) {
let _e673 = (_e668 * _e668);
let _e675 = (_e666 * _e666);
phi_5849_ = mix(_e649, max((sqrt((((0.5f * (_e673 + _e675)) + abs((_e668 * _e666))) + 0.00001f)) * 1.3f), 0f), _e671);
}
let _e688 = phi_5849_;
phi_5854_ = _e688;
if (_e671 < 0f) {
phi_5854_ = (_e688 * (1f + (((_e671 * -0.26f) * (1f - abs(cos((atan2(_e666, (_e668 + 0.0001f)) * select(2.5f, 3f, ((_e564 - (i32(floor((f32(_e564) / f32(2i)))) * 2i)) == 0i))))))) * smoothstep(0.15f, 0.6f, _e688))));
}
let _e713 = phi_5854_;
let _e716 = given.uOwn[6i];
let _e717 = (_e716 < 0f);
phi_5906_ = 1f;
if _e717 {
param_35 = ((_e568 * 3.7f) + 1f);
let _e720 = hash11_f((&param_35));
let _e725 = clamp((((_e720 + 0.1f) + (0.4f * _e716)) * 10f), 0f, 1f);
let _e726 = vec2<f32>(_e668, _e666);
param_36 = ((_e726 * 2.6f) + vec2((_e568 * 5f)));
let _e731 = noise_f((&param_36));
param_37 = ((_e726 * 9f) + vec2(_e568));
let _e735 = noise_f((&param_37));
phi_5910_ = _e725;
if (_e713 < 1f) {
phi_5910_ = (_e725 * (1f - smoothstep(0f, 0.05f, (((((_e731 + (0.25f * _e735)) - (0.2f * _e713)) - 1.05f) - (0.45f * _e716)) - (0.15f * _e720)))));
}
let _e750 = phi_5910_;
phi_5906_ = _e750;
}
let _e752 = phi_5906_;
let _e753 = (2f * _e607);
phi_5958_ = _e560;
if (_e713 < (1f + (_e753 / _e642))) {
let _e764 = ((((1f - _e713) * _e713) / max(length(vec2<f32>(_e668, (_e666 / _e642))), 0.001f)) / _e607);
let _e765 = i32(_e568);
let _e770 = ((_e765 * 3i) + ((_e765 * _e765) >> u32(2i)));
let _e777 = (_e770 - (i32(floor((f32(_e770) / f32(5i)))) * 5i));
let _e784 = (_e765 - (i32(floor((f32(_e765) / f32(3i)))) * 3i));
if (_e777 == 0i) {
phi_5863_ = vec3<f32>(0.03f, 0.06f, 0.19f);
} else {
if (_e777 == 1i) {
phi_5862_ = vec3<f32>(0.46f, 0.035f, 0.02f);
} else {
if (_e777 == 2i) {
phi_5861_ = vec3<f32>(0.58f, 0.24f, 0.02f);
} else {
phi_5861_ = select(vec3<f32>(0.03f, 0.15f, 0.11f), vec3<f32>(0.025f, 0.022f, 0.025f), vec3((_e777 == 3i)));
}
let _e792 = phi_5861_;
phi_5862_ = _e792;
}
let _e794 = phi_5862_;
phi_5863_ = _e794;
}
let _e796 = phi_5863_;
phi_5865_ = _e796;
phi_5864_ = vec3<f32>(1.02f, 0.9f, 0.67f);
if _e468 {
let _e799 = ((_e765 * 2i) + (_e765 / 5i));
let _e809 = given.uKind[(_e799 - (i32(floor((f32(_e799) / f32(5i)))) * 5i))];
let _e818 = ((_e799 + 2i) + (_e765 - (i32(floor((f32(_e765) / f32(2i)))) * 2i)));
let _e828 = given.uKind[(_e818 - (i32(floor((f32(_e818) / f32(5i)))) * 5i))];
let _e832 = vec3(_e467);
phi_5865_ = mix(_e796, ((_e828 * _e828) * 0.45f), _e832);
phi_5864_ = mix(vec3<f32>(1.02f, 0.9f, 0.67f), (((_e809 * _e809) * 1.05f) + vec3<f32>(0.05f, 0.05f, 0.05f)), _e832);
}
let _e838 = phi_5865_;
let _e840 = phi_5864_;
phi_5894_ = _e838;
phi_5876_ = _e840;
if (_e467 < 0f) {
phi_5894_ = mix(_e838, vec3<f32>(0.5f, 0.48f, 0.45f), vec3((-0.85f * _e467)));
phi_5876_ = mix(_e840, vec3<f32>(1f, 0.985f, 0.95f), vec3(-(_e467)));
}
let _e849 = phi_5894_;
let _e851 = phi_5876_;
param_38 = vec2<f32>(((_e668 * 9f) + (_e568 * 7f)), (_e666 * 23f));
let _e857 = noise_f((&param_38));
let _e859 = (0.93f + (0.14f * _e857));
let _e862 = given.uTone;
let _e871 = ((_e851 * _e859) * ((((0.79f + (0.1f * _e862)) + (0.14f * _e666)) + (0.12f * _e668)) + (0.25f * _e613)));
let _e873 = lv[_e777];
let _e877 = given.uEnergy;
let _e883 = (_e871 + (((((_e871 * _e873) * 0.5f) * _e877) + vec3((0.22f * ((_e615 * exp(((_e618 * -11.111111f) * (_e618 * 11.111111f)))) + ((0.7f * _e459) * exp(((_e622 * -4.5454545f) * (_e622 * 4.5454545f)))))))) * vec3<f32>(1f, 0.9f, 0.7f)));
phi_5897_ = _e883;
if (_e490 > 0f) {
let _e892 = lv[_e777];
phi_5897_ = (_e883 * mix(vec3<f32>(1f, 1f, 1f), ((vec3<f32>(1.1f, 0.92f, 0.72f) * (0.22f + (2.3f * exp(((-(_e713) * _e713) * 2.6f))))) * ((0.5f + ((1.5f * _e892) * _e877)) + (0.8f * _e613))), vec3(_e490)));
}
let _e903 = phi_5897_;
let _e905 = (_e765 + (_e765 / 3i));
let _e912 = (_e905 - (i32(floor((f32(_e905) / f32(3i)))) * 3i));
let _e914 = (0.02f + (0.96f * _e569));
if (_e912 == 0i) {
phi_5882_ = 0.84f;
} else {
phi_5882_ = select(0.67f, 0.53f, (_e912 == 1i));
}
let _e919 = phi_5882_;
param_39 = _e914;
param_40 = _e919;
let _e920 = tcInk_f((&param_39), (&param_40));
far = _e920;
param_41 = _e914;
param_42 = select(0.36f, 0.21f, ((_e765 & 1i) == 0i));
let _e924 = tcInk_f((&param_41), (&param_42));
near = _e924;
param_43 = (vec2<f32>((_e668 * 4f), (_e666 * 4f)) + vec2((_e568 * 3f)));
let _e931 = noise_f((&param_43));
let _e932 = (_e931 - 0.5f);
let _e933 = (0.04f * _e932);
if (_e784 == 1i) {
let _e939 = far[3u];
phi_5889_ = min((((_e666 + (_e932 * 0.064f)) - 0.06f) + (0.35f * _e939)), ((0.88f - _e713) - _e933));
} else {
let _e949 = far[3u];
phi_5889_ = (((0.1f + select(-0.04f, 0f, (_e784 == 0i))) + (0.13f * _e949)) - abs(((_e713 - 0.68f) + _e933)));
}
let _e957 = phi_5889_;
let _e962 = near[3u];
let _e966 = ((((select(0f, 0.2f, (_e784 == 2i)) - 0.04f) + (0.34f * _e962)) - _e713) + _e933);
let _e968 = ((_e607 / _e642) * 0.7f);
let _e969 = (_e968 + 0.01f);
let _e972 = far[3u];
let _e977 = near[3u];
let _e985 = ((0.65f + (0.55f * _e859)) * (0.9f + (0.5f * _e613)));
let _e991 = (-0.01f - _e968);
let _e994 = max(-(_e467), 0f);
let _e1030 = (clamp((_e764 + 0.5f), 0f, 1f) * 0.94f);
let _e1033 = given.uOwn[3i];
phi_5913_ = _e1030;
if (_e1033 > 0f) {
phi_5913_ = (_e1030 * (1f - (0.22f * _e1033)));
}
let _e1039 = phi_5913_;
phi_5916_ = _e1039;
if _e717 {
phi_5916_ = (_e1039 * _e752);
}
let _e1042 = phi_5916_;
let _e1043 = tr;
tr = (_e1043 * (1f - _e1042));
phi_5958_ = (_e560 + ((_e1043 * mix(((mix(mix(_e903, ((mix(_e849, _e920.xyz, vec3(smoothstep(0.02f, 0.14f, _e972))) * _e985) * (1f + (0.35f * smoothstep(0f, 0.07f, _e957)))), vec3((smoothstep(_e991, _e969, _e957) * (0.96f - (0.72f * _e994))))), ((mix(_e849, _e924.xyz, vec3(smoothstep(0.02f, 0.14f, _e977))) * _e985) * (1f + (0.35f * smoothstep(0f, 0.07f, _e966)))), vec3((smoothstep(_e991, _e969, _e966) * (0.96f - (0.5f * _e994))))) * (1f - (0.5f * clamp((1.4f - (abs((_e764 - 1.2f)) / max(1f, (0.012f / _e607)))), 0f, 1f)))) * (1f - (0.25f * (1f - smoothstep(0.03f, (0.03f + _e607), abs(_e666)))))), _e499, vec3(_e605))) * _e1042));
}
let _e1052 = phi_5958_;
let _e1053 = abs(_e668);
let _e1057 = ((_e666 * _e642) - ((0.05f * _e668) * _e668));
phi_5961_ = _e1052;
if (_e716 > 0f) {
let _e1060 = length(vec2<f32>(_e668, _e666));
let _e1074 = ((atan2(_e666, (_e668 + 0.0001f)) * 0.15915494f) * (26f + (4f * f32((_e564 - (i32(floor((f32(_e564) / f32(3i)))) * 3i))))));
let _e1076 = (fract(_e1074) - 0.5f);
param_44 = (floor(_e1074) + (_e568 * 9f));
let _e1081 = hash11_f((&param_44));
let _e1085 = clamp(((_e1060 - 0.97f) / (0.62f + (0.22f * _e1081))), 0f, 1f);
if ((_e1085 > 0f) && (_e1085 < 1f)) {
let _e1103 = ((((0.16f + (0.26f * _e1085)) * (1f - ((_e1085 * _e1085) * _e1085))) - abs((_e1076 + ((0.12f * sin(((_e507 * 0.6f) + _e568))) * _e1085)))) * _e1060);
phi_5955_ = ((clamp((0.5f + (((_e1103 * 0.24166098f) * _e642) / _e607)), 0f, 1f) * 0.9f) * _e716);
} else {
phi_5955_ = 0f;
}
let _e1113 = phi_5955_;
let _e1114 = (_e564 + 1i);
let _e1124 = given.uKind[(_e1114 - (i32(floor((f32(_e1114) / f32(5i)))) * 5i))];
let _e1137 = tr;
tr = (_e1137 * (1f - _e1113));
phi_5961_ = (_e1052 + ((_e1137 * mix((mix(mix(vec3<f32>(0.42f, 0.13f, 0.06f), (_e1124 * _e1124), vec3(max(_e467, 0f))), vec3<f32>(0.96f, 0.9f, 0.78f), vec3(smoothstep(0.1f, 0.5f, (_e1085 + abs(_e1076))))) * (1f - (0.6f * _e490))), _e499, vec3(_e605))) * _e1113));
}
let _e1146 = phi_5961_;
let _e1147 = abs(_e1057);
phi_5962_ = _e1146;
if (_e1147 < (0.14f + _e753)) {
let _e1152 = clamp(((_e1053 - 1.42f) * 1.6666666f), 0f, 1f);
let _e1170 = ((clamp(((0.85f + ((0.017f - (0.006f * _e1053)) / _e607)) - (_e1147 / _e607)), 0f, 1f) * step(_e1053, 1.5f)) * 0.85f);
if ((_e1152 > 0f) && (_e1152 < 1f)) {
phi_5959_ = (clamp((0.5f + ((((0.02f + (0.085f * _e1152)) * (1f - ((((_e1152 * _e1152) * _e1152) * _e1152) * _e1152))) - abs((_e1057 - ((0.12f * _e1152) * _e1152)))) / _e607)), 0f, 1f) * 0.9f);
} else {
phi_5959_ = 0f;
}
let _e1184 = phi_5959_;
let _e1185 = tr;
let _e1186 = vec3(_e605);
let _e1192 = (_e1185 * (1f - _e1170));
tr = (_e1192 * (1f - _e1184));
phi_5962_ = ((_e1146 + ((_e1185 * mix(vec3<f32>(0.13f, 0.09f, 0.07f), _e499, _e1186)) * _e1170)) + ((_e1192 * mix((mix(vec3<f32>(0.42f, 0.13f, 0.06f), vec3<f32>(0.96f, 0.9f, 0.78f), vec3(smoothstep(0.1f, 0.45f, (_e1152 + (4f * abs((_e1057 - ((0.12f * _e1152) * _e1152)))))))) * (0.92f + ((0.1f * (1f - smoothstep(0.007f, 0.02f, _e607))) * sin(((60f * _e1152) + (180f * _e1147)))))), _e499, _e1186)) * _e1184));
}
let _e1219 = phi_5962_;
let _e1220 = (_e645 / _e576);
phi_5964_ = _e1219;
if ((_e1220 > 0f) && (_e1220 < 0.96f)) {
let _e1224 = abs(_e644);
let _e1234 = (clamp((1f - (min(_e1224, abs(((_e1224 - 0.92f) + (0.13f * _e1220)))) / _e607)), 0f, 1f) * mix(0.6f, 0.25f, _e569));
let _e1235 = tr;
tr = (_e1235 * (1f - _e1234));
phi_5964_ = (_e1219 + ((_e1235 * mix(vec3<f32>(0.13f, 0.09f, 0.07f), _e499, vec3(_e605))) * _e1234));
}
let _e1244 = phi_5964_;
let _e1246 = tr[0u];
if (_e1246 < 0.01f) {
phi_5963_ = _e1244;
break;
}
phi_6042_ = _e1244;
continue;
} else {
break;
}
continuing {
let _e1249 = phi_6042_;
phi_5929_ = _e1249;
let _e1277 = local_5;
phi_5843_ = _e1277;
phi_5837_ = (_e564 + 1i);
}
}
let _e1252 = phi_5963_;
let _e1253 = tr;
return pow(((_e499 * _e1253) + _e1252), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn tcSeg_f(p_7: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e418 = (*b);
let _e419 = (*a_1);
let _e420 = (_e418 - _e419);
let _e421 = (*p_7);
let _e422 = (*a_1);
let _e423 = (_e421 - _e422);
return length((_e423 - (_e420 * clamp((dot(_e423, _e420) / max(dot(_e420, _e420), 0.000001f)), 0f, 1f))));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e416 = (*x_1);
let _e418 = (clamp(_e416, 0f, 1f) * 15f);
let _e420 = i32(floor(_e418));
let _e423 = given.uBands[_e420];
let _e428 = given.uBands[min((_e420 + 1i), 15i)];
return mix(_e423, _e428, fract(_e418));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e416 = (*k);
(*k) = clamp(_e416, 0f, 4f);
let _e418 = (*k);
let _e420 = i32(floor(_e418));
let _e423 = given.uKind[_e420];
let _e428 = given.uKind[min((_e420 + 1i), 4i)];
let _e429 = (*k);
return mix(_e423, _e428, vec3(fract(_e429)));
}
fn hash31_f(p_8: ptr<function, vec3<f32>>) -> f32 {
let _e416 = (*p_8);
(*p_8) = fract((_e416 * 0.1031f));
let _e419 = (*p_8);
let _e420 = (*p_8);
let _e424 = (*p_8);
(*p_8) = (_e424 + vec3(dot(_e419, (_e420.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e428 = (*p_8)[0u];
let _e430 = (*p_8)[1u];
let _e433 = (*p_8)[2u];
return fract(((_e428 + _e430) * _e433));
}
fn tcCell_f(c_8: ptr<function, vec4<i32>>) -> bool {
var phi_427_: bool;
var phi_446_: bool;
var phi_447_: bool;
var phi_448_: bool;
let _e417 = (*c_8)[2u];
let _e419 = (*c_8)[3u];
let _e420 = (_e417 + _e419);
let _e422 = (*c_8)[0u];
let _e424 = (*c_8)[1u];
let _e426 = (*c_8)[2u];
let _e427 = (*c_8)[3u];
let _e430 = (min(min(_e422, _e424), min(_e426, _e427)) >= 0i);
phi_427_ = _e430;
if _e430 {
let _e431 = (*c_8)[0u];
let _e432 = (*c_8)[1u];
phi_427_ = (((_e431 + _e432) + _e420) == 17i);
}
let _e437 = phi_427_;
phi_448_ = _e437;
if _e437 {
let _e438 = (_e420 == 5i);
phi_447_ = _e438;
if !(_e438) {
let _e440 = (_e420 < 5i);
phi_446_ = _e440;
if _e440 {
let _e441 = (*c_8)[2u];
let _e442 = (*c_8)[3u];
phi_446_ = (min(_e441, _e442) < 1i);
}
let _e446 = phi_446_;
phi_447_ = _e446;
}
let _e448 = phi_447_;
phi_448_ = _e448;
}
let _e450 = phi_448_;
return _e450;
}
fn tcSkyWas_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var w_1: vec2<f32>;
var param_45: f32;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
let _e420 = (*p_9);
let _e421 = dot(_e420, vec2<f32>(0.5269397f, -0.8499027f));
param_45 = 0.42f;
let _e428 = rot_f((&param_45));
let _e429 = (*p_9);
w_1 = (_e428 * _e429);
let _e432 = w_1[0u];
let _e438 = w_1[1u];
w_1[1u] = (_e438 + (0.05f * sin(((_e432 * 3.1f) + 1f))));
let _e440 = w_1[0u];
let _e443 = given.uTime;
let _e446 = w_1[1u];
param_46 = vec2<f32>(((_e440 * 1.2f) + (_e443 * 0.006f)), (_e446 * 9f));
let _e449 = noise_f((&param_46));
let _e450 = w_1[0u];
let _e456 = w_1[1u];
let _e458 = w_1[0u];
param_47 = vec2<f32>((((_e450 * 2.2f) + (_e443 * 0.009f)) + (_e449 * 1.5f)), ((_e456 * 46f) + (_e458 * 3f)));
let _e462 = noise_f((&param_47));
let _e472 = w_1[1u];
return mix(mix(mix(vec3<f32>(0.56f, 0.67f, 0.74f), vec3<f32>(0.88f, 0.9f, 0.885f), vec3(smoothstep(-0.75f, 0.25f, _e421))), vec3<f32>(0.97f, 0.94f, 0.87f), vec3(smoothstep(0.1f, 0.85f, _e421))), vec3<f32>(0.975f, 0.97f, 0.95f), vec3(((0.6f * ((smoothstep(0.25f, 0.85f, _e449) * (0.35f + (0.65f * _e462))) + ((0.25f * _e462) * smoothstep(0.35f, 0.6f, _e449)))) * (1f - smoothstep(0f, 0.6f, abs((_e472 - 0.12f)))))));
}
fn tcSky_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_48: vec2<f32>;
var param_49: vec3<f32>;
var param_50: vec2<f32>;
var phi_1025_: bool;
var phi_1032_: bool;
var phi_5612_: vec3<f32>;
let _e419 = (*p_10);
param_48 = _e419;
let _e420 = tcSkyWas_f((&param_48));
let _e423 = given.uOwn[5i];
let _e424 = (_e423 > 0f);
phi_1025_ = _e424;
if !(_e424) {
let _e428 = given.uOwn[2i];
phi_1025_ = (_e428 != 0f);
}
let _e431 = phi_1025_;
phi_1032_ = _e431;
if !(_e431) {
let _e435 = given.uOwn[3i];
phi_1032_ = (_e435 != 0f);
}
let _e438 = phi_1032_;
phi_5612_ = _e420;
if _e438 {
param_49 = _e420;
let _e439 = (*p_10);
param_50 = _e439;
let _e440 = tcBehind_f((&param_49), (&param_50));
phi_5612_ = _e440;
}
let _e442 = phi_5612_;
return _e442;
}
fn tcKite_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv_1: array<f32, 6>;
var param_51: vec2<f32>;
var O: vec3<f32>;
var W: mat3x3<f32>;
var q3_: vec3<f32>;
var d3_: vec3<f32>;
var x3_: vec3<f32>;
var y3_: vec3<f32>;
var q0_: vec4<f32>;
var dq: vec4<f32>;
var gx: vec4<f32>;
var gy: vec4<f32>;
var at: vec4<f32>;
var tr_1: vec3<f32>;
var sg: vec2<f32>;
var ix: vec2<f32>;
var t2_: vec2<f32>;
var q_1: vec4<f32>;
var f_1: vec4<f32>;
var c_9: vec4<i32>;
var param_52: vec4<i32>;
var param_53: vec3<f32>;
var b_1: vec3<f32>;
var e: vec3<f32>;
var thin: vec3<f32>;
var param_54: vec3<f32>;
var kc: vec3<f32>;
var param_55: f32;
var param_56: f32;
var b0_: vec3<f32>;
var b1_: vec3<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var E: array<vec3<f32>, 6>;
var V: array<vec2<f32>, 6>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var k0_: vec3<f32>;
var k1_: vec3<f32>;
var k2_: vec3<f32>;
var h0_: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var phi_5618_: f32;
var phi_5616_: f32;
var phi_5613_: f32;
var phi_5614_: f32;
var phi_1293_: bool;
var phi_5624_: f32;
var phi_5622_: f32;
var phi_5619_: i32;
var phi_5778_: f32;
var phi_5777_: f32;
var phi_5620_: f32;
var local_7: f32;
var local_8: f32;
var phi_5626_: f32;
var phi_5625_: f32;
var phi_5690_: vec3<f32>;
var phi_5627_: i32;
var phi_5628_: f32;
var phi_1648_: bool;
var phi_1709_: bool;
var phi_1749_: bool;
var phi_5633_: f32;
var phi_5631_: f32;
var phi_5632_: f32;
var phi_5634_: f32;
var phi_5635_: f32;
var phi_5636_: f32;
var phi_5645_: f32;
var phi_5637_: vec3<f32>;
var phi_5638_: vec3<f32>;
var phi_5639_: vec3<f32>;
var phi_5640_: vec3<f32>;
var phi_1966_: bool;
var phi_5650_: f32;
var phi_5648_: f32;
var phi_5655_: f32;
var phi_5652_: f32;
var phi_5653_: f32;
var phi_5656_: vec3<f32>;
var phi_5657_: vec3<f32>;
var phi_5660_: f32;
var phi_5661_: f32;
var phi_5662_: f32;
var phi_5698_: vec3<f32>;
var phi_5670_: f32;
var phi_5807_: vec3<f32>;
var phi_5707_: f32;
var phi_5806_: vec3<f32>;
var phi_5755_: vec3<f32>;
var phi_5746_: f32;
var phi_5736_: i32;
var phi_5773_: f32;
var phi_5767_: i32;
var phi_2566_: bool;
var phi_5821_: f32;
var phi_5738_: f32;
var phi_5739_: i32;
var phi_5740_: i32;
var phi_5742_: f32;
var phi_5741_: i32;
var phi_5763_: i32;
var phi_5765_: i32;
var local_9: f32;
var phi_5748_: f32;
var phi_5760_: vec3<f32>;
var phi_5761_: vec3<f32>;
var phi_5758_: i32;
var phi_5818_: vec3<f32>;
var phi_5759_: vec3<f32>;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: vec3<f32>;
let _e469 = given.uKeys;
let _e471 = given.uHits;
let _e475 = given.uPhrase;
let _e477 = given.uTexture;
let _e479 = given.uPad;
let _e481 = given.uDrone;
lv_1 = array<f32, 6>(max(_e469, (0.6f * _e471)), _e471, _e475, _e477, _e479, _e481);
let _e483 = (*p_11);
param_51 = _e483;
let _e484 = tcSky_f((&param_51));
let _e487 = given.uCue;
let _e489 = (1f - _e487);
let _e490 = ((4f * _e487) * _e489);
let _e492 = given.uLevel;
let _e494 = (0.97f + (0.09f * _e492));
let _e496 = given.uTime;
let _e498 = sin((_e496 * 0.061f));
let _e502 = ((0.74f + (0.07f * _e498)) - (0.16f * _e490));
let _e509 = given.uLow;
let _e513 = (((-0.52f + (0.04f * sin(((_e496 * 0.083f) + 1f)))) - (0.06f * _e509)) - (0.1f * _e490));
let _e514 = (_e496 * 0.047f);
let _e521 = tcTall;
let _e523 = (((0.21f + (0.03f * sin((_e514 + 2f)))) + (0.08f * _e490)) - (0.42f * _e521));
let _e526 = given.uOwn[0i];
let _e527 = max(_e526, 0f);
let _e529 = max(-(_e526), 0f);
let _e532 = given.uOwn[4i];
let _e533 = max(_e532, 0f);
let _e535 = max(-(_e532), 0f);
phi_5618_ = _e523;
phi_5616_ = _e513;
phi_5613_ = _e502;
if (_e532 != 0f) {
phi_5618_ = (mix(_e523, (0.03f * sin(_e514)), _e533) - (0.16f * _e535));
phi_5616_ = (_e513 + ((-0.78f * _e533) + (0.34f * _e535)));
phi_5613_ = (mix(_e502, (0.04f * _e498), _e533) + (0.62f * _e535));
}
let _e551 = phi_5618_;
let _e553 = phi_5616_;
let _e555 = phi_5613_;
let _e558 = given.uOwn[7i];
phi_5614_ = _e555;
if (_e558 < 0f) {
phi_5614_ = (_e555 + ((-(_e558) * _e496) * 0.16f));
}
let _e565 = phi_5614_;
let _e566 = cos(_e565);
let _e567 = sin(_e565);
let _e572 = cos(_e553);
let _e573 = sin(_e553);
let _e578 = cos(_e551);
let _e579 = sin(_e551);
let _e585 = ((mat3x3<f32>(vec3<f32>(_e578, _e579, 0f), vec3<f32>(-(_e579), _e578, 0f), vec3<f32>(0f, 0f, 1f)) * mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, _e572, _e573), vec3<f32>(0f, -(_e573), _e572))) * mat3x3<f32>(vec3<f32>(_e566, 0f, -(_e567)), vec3<f32>(0f, 1f, 0f), vec3<f32>(_e567, 0f, _e566)));
let _e591 = ((vec3<f32>(_e494, (1f / _e494), 1f) * 2.2f) * (1f + (0.75f * _e529)));
O = vec3<f32>(-0.13f, (0.07f + (0.012f * sin((_e496 * 0.11f)))), 2.45f);
let _e599 = vec3<f32>(0f, (0.22f - (0.22f * _e527)), 0f);
let _e600 = (_e526 > 0f);
phi_1293_ = _e600;
if !(_e600) {
phi_1293_ = (_e532 > 0f);
}
let _e604 = phi_1293_;
if _e604 {
let _e607 = O[2u];
O[2u] = (_e607 + (1.05f * _e527));
let _e611 = O[1u];
O[1u] = (_e611 + (0.05f * _e527));
let _e615 = O;
let _e617 = (_e615.xy + (vec2<f32>(0.13f, -0.02f) * max(_e527, _e533)));
O[0u] = _e617.x;
O[1u] = _e617.y;
}
let _e624 = O;
let _e625 = ((_e585 * (_e591 * (vec3<f32>(-0.5f, 0.3535f, 0f) - _e599))) + _e624);
let _e629 = ((_e585 * (_e591 * (vec3<f32>(0.5f, 0.3535f, 0f) - _e599))) + _e624);
let _e633 = ((_e585 * (_e591 * (vec3<f32>(0f, -0.3535f, -0.5f) - _e599))) + _e624);
let _e637 = ((_e585 * (_e591 * (vec3<f32>(0f, -0.3535f, 0.5f) - _e599))) + _e624);
let _e638 = (_e629 - _e625);
let _e639 = (_e633 - _e625);
let _e640 = (_e637 - _e625);
let _e652 = (_naga_inverse_3x3_f32(mat3x3<f32>(_e638, _e639, _e640)) * 18f);
W = _e652;
let _e653 = (*p_11);
let _e664 = (mat3x3<f32>(-(_e652[0]), -(_e652[1]), -(_e652[2])) * _e625);
q3_ = _e664;
let _e665 = (_e652 * vec3<f32>(_e653.x, _e653.y, 1.62f));
d3_ = _e665;
let _e667 = W[0];
x3_ = _e667;
let _e669 = W[1];
y3_ = _e669;
let _e671 = q3_[0u];
let _e674 = q3_[1u];
let _e677 = q3_[2u];
let _e682 = vec4<f32>((((18f - _e671) - _e674) - _e677), _e664.x, _e664.y, _e664.z);
q0_ = _e682;
let _e684 = d3_[0u];
let _e687 = d3_[1u];
let _e690 = d3_[2u];
let _e695 = vec4<f32>(((-(_e684) - _e687) - _e690), _e665.x, _e665.y, _e665.z);
let _e697 = x3_[0u];
let _e700 = x3_[1u];
let _e703 = x3_[2u];
let _e709 = tcPx;
let _e710 = (vec4<f32>(((-(_e697) - _e700) - _e703), _e667.x, _e667.y, _e667.z) * _e709);
gx = _e710;
let _e712 = y3_[0u];
let _e715 = y3_[1u];
let _e718 = y3_[2u];
let _e724 = tcPx;
let _e725 = (vec4<f32>(((-(_e712) - _e715) - _e718), _e669.x, _e669.y, _e669.z) * _e724);
gy = _e725;
let _e730 = (_e695 + (((step(vec4<f32>(0f, 0f, 0f, 0f), _e695) * 2f) - vec4<f32>(1f, 1f, 1f, 1f)) * 0.00001f));
dq = _e730;
at = (-(_e682) / _e730);
phi_5624_ = 0f;
phi_5622_ = 1000f;
phi_5619_ = 0i;
loop {
let _e734 = phi_5624_;
let _e736 = phi_5622_;
let _e738 = phi_5619_;
local_7 = _e734;
local_8 = _e736;
local_12 = _e736;
local_13 = _e734;
if (_e738 < 4i) {
let _e741 = dq[_e738];
if (_e741 > 0f) {
let _e744 = at[_e738];
phi_5778_ = max(_e734, _e744);
phi_5777_ = _e736;
} else {
let _e747 = at[_e738];
phi_5778_ = _e734;
phi_5777_ = min(_e736, _e747);
}
let _e750 = phi_5778_;
let _e752 = phi_5777_;
local_10 = _e750;
local_11 = _e752;
continue;
} else {
break;
}
continuing {
let _e1730 = local_10;
phi_5624_ = _e1730;
let _e1733 = local_11;
phi_5622_ = _e1733;
phi_5619_ = (_e738 + 1i);
}
}
let _e755 = dq[2u];
let _e757 = dq[3u];
let _e758 = (_e755 + _e757);
let _e761 = (_e758 + select(0.00001f, -0.00001f, (_e758 < 0f)));
phi_5620_ = 6f;
if _e600 {
phi_5620_ = (6f + ceil((12f * _e526)));
}
let _e766 = phi_5620_;
let _e768 = q0_[2u];
let _e771 = q0_[3u];
let _e773 = (((_e766 - _e768) - _e771) / _e761);
if (_e761 < 0f) {
let _e776 = local_7;
let _e1742 = local_12;
phi_5626_ = _e1742;
phi_5625_ = max(_e776, _e773);
} else {
let _e779 = local_8;
phi_5626_ = min(_e779, _e773);
let _e1745 = local_13;
phi_5625_ = _e1745;
}
let _e782 = phi_5626_;
let _e784 = phi_5625_;
tr_1 = vec3<f32>(1f, 1f, 1f);
let _e785 = (_e784 - 0.003f);
let _e786 = (_e782 + 0.003f);
phi_5755_ = vec3<f32>(0f, 0f, 0f);
if (_e785 < _e786) {
let _e788 = _e730.xy;
let _e789 = sign(_e788);
sg = _e789;
let _e790 = _e682.xy;
ix = (_e789 * ceil((_e789 * (_e790 + (_e788 * _e785)))));
phi_5690_ = vec3<f32>(0f, 0f, 0f);
phi_5627_ = 0i;
loop {
let _e797 = phi_5690_;
let _e799 = phi_5627_;
local_14 = _e797;
if (_e799 < 36i) {
let _e801 = ix;
t2_ = ((_e801 - _e790) / _e788);
let _e805 = t2_[0u];
let _e807 = t2_[1u];
let _e808 = (_e805 < _e807);
if _e808 {
let _e809 = t2_[0u];
phi_5628_ = _e809;
} else {
let _e810 = t2_[1u];
phi_5628_ = _e810;
}
let _e812 = phi_5628_;
let _e813 = (_e812 > _e786);
phi_1648_ = _e813;
if !(_e813) {
let _e816 = tr_1[0u];
phi_1648_ = (_e816 < 0.02f);
}
let _e819 = phi_1648_;
if _e819 {
break;
}
let _e821 = (_e682 + (_e730 * _e812));
q_1 = _e821;
if _e808 {
let _e823 = ix[0u];
f_1 = floor(vec4<f32>((_e823 + 0.5f), _e821.y, _e821.z, _e821.w));
let _e832 = sg[0u];
let _e833 = ix[0u];
ix[0u] = (_e833 + _e832);
} else {
let _e836 = q_1[0u];
let _e838 = ix[1u];
f_1 = floor(vec4<f32>(_e836, (_e838 + 0.5f), _e821.z, _e821.w));
let _e846 = sg[1u];
let _e847 = ix[1u];
ix[1u] = (_e847 + _e846);
}
let _e849 = f_1;
let _e850 = vec4<i32>(_e849);
c_9 = _e850;
let _e851 = (_e526 == 0f);
phi_1709_ = _e851;
if _e851 {
let _e854 = given.uOwn[6i];
phi_1709_ = (_e854 >= 0f);
}
let _e857 = phi_1709_;
if _e857 {
param_52 = _e850;
let _e858 = tcCell_f((&param_52));
if !(_e858) {
phi_5806_ = _e797;
continue;
}
phi_5645_ = 1f;
} else {
let _e861 = c_9[2u];
let _e863 = c_9[3u];
let _e864 = (_e861 + _e863);
let _e866 = c_9[0u];
let _e868 = c_9[1u];
let _e870 = c_9[2u];
let _e871 = c_9[3u];
let _e874 = (min(min(_e866, _e868), min(_e870, _e871)) < 0i);
phi_1749_ = _e874;
if !(_e874) {
let _e876 = c_9[0u];
let _e877 = c_9[1u];
phi_1749_ = (((_e876 + _e877) + _e864) != 17i);
}
let _e882 = phi_1749_;
if _e882 {
phi_5806_ = _e797;
continue;
}
let _e883 = c_9[2u];
let _e884 = c_9[3u];
let _e886 = (min(_e883, _e884) < 1i);
if (_e864 > 5i) {
if _e886 {
phi_5633_ = clamp(((13f * _e527) - f32((_e864 - 6i))), 0f, 1f);
} else {
phi_5633_ = 0f;
}
let _e896 = phi_5633_;
phi_5634_ = _e896;
} else {
if _e886 {
phi_5632_ = 1f;
} else {
if (_e864 == 5i) {
phi_5631_ = (1f - clamp((3f * _e527), 0f, 1f));
} else {
phi_5631_ = 0f;
}
let _e901 = phi_5631_;
phi_5632_ = _e901;
}
let _e903 = phi_5632_;
phi_5634_ = _e903;
}
let _e905 = phi_5634_;
phi_5635_ = _e905;
if (_e526 < 0f) {
let _e909 = f_1[0u];
phi_5635_ = (_e905 * clamp(((mix(1.3f, 0.3f, _e529) - abs((((2f * (_e909 + 0.5f)) / f32((18i - _e864))) - 1f))) * 9f), 0f, 1f));
}
let _e922 = phi_5635_;
let _e925 = given.uOwn[6i];
phi_5636_ = _e922;
if (_e925 < 0f) {
let _e927 = f_1;
param_53 = ((_e927.xyz * 2.3f) + vec3<f32>(5f, 5f, 5f));
let _e931 = hash31_f((&param_53));
phi_5636_ = (_e922 * clamp((((_e931 + 0.08f) + (0.73f * _e925)) * 12.5f), 0f, 1f));
}
let _e939 = phi_5636_;
if (_e939 <= 0.01f) {
phi_5806_ = _e797;
continue;
}
phi_5645_ = _e939;
}
let _e942 = phi_5645_;
if _e808 {
let _e944 = f_1;
phi_5637_ = (_e821.yzw - _e944.yzw);
} else {
let _e948 = f_1;
phi_5637_ = (_e821.xzw - _e948.xzw);
}
let _e952 = phi_5637_;
b_1 = _e952;
if _e808 {
let _e955 = dq[0u];
phi_5638_ = (_e730.yzw / vec3(_e955));
} else {
let _e960 = dq[1u];
phi_5638_ = (_e730.xzw / vec3(_e960));
}
let _e964 = phi_5638_;
if _e808 {
let _e967 = gx[0u];
phi_5639_ = (_e710.yzw - (_e964 * _e967));
} else {
let _e972 = gx[1u];
phi_5639_ = (_e710.xzw - (_e964 * _e972));
}
let _e976 = phi_5639_;
if _e808 {
let _e979 = gy[0u];
phi_5640_ = (_e725.yzw - (_e964 * _e979));
} else {
let _e984 = gy[1u];
phi_5640_ = (_e725.xzw - (_e964 * _e984));
}
let _e988 = phi_5640_;
let _e995 = (_e952 / ((sqrt(((_e976 * _e976) + (_e988 * _e988))) * _e812) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
e = _e995;
let _e997 = e[0u];
let _e999 = e[1u];
let _e1001 = e[2u];
let _e1004 = (_e942 < 1f);
phi_1966_ = _e1004;
if !(_e1004) {
let _e1008 = given.uOwn[1i];
phi_1966_ = (_e1008 > 0f);
}
let _e1011 = phi_1966_;
phi_5650_ = 1f;
phi_5648_ = min(_e997, min(_e999, _e1001));
if _e1011 {
let _e1014 = b_1[0u];
let _e1016 = b_1[1u];
let _e1018 = b_1[2u];
let _e1027 = given.uOwn[1i];
let _e1028 = max(_e1027, 0f);
thin = (_e995 / max(_e952, vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
let _e1038 = thin[0u];
let _e1040 = thin[1u];
let _e1042 = thin[2u];
phi_5650_ = (smoothstep(0.02f, 0.25f, _e942) * mix(1f, clamp((0.5f * min(_e1038, min(_e1040, _e1042))), 0f, 1f), _e1028));
phi_5648_ = ((mix(min(_e1014, min(_e1016, _e1018)), ((0.36f - length((_e952 - vec3<f32>(0.33333334f, 0.33333334f, 0.33333334f)))) * 0.82f), _e1028) - ((1f - _e942) * 0.33333334f)) * dot(_e995, vec3<f32>(1f, 1f, 1f)));
}
let _e1050 = phi_5650_;
let _e1052 = phi_5648_;
let _e1055 = (clamp((_e1052 + 0.5f), 0f, 1f) * _e1050);
let _e1056 = f_1;
param_54 = ((_e1056.xyz * 1.7f) + vec3(select(11f, 3f, _e808)));
let _e1062 = hash31_f((&param_54));
let _e1070 = b_1[0u];
let _e1073 = b_1[1u];
let _e1076 = b_1[2u];
let _e1077 = (((27f * _e1070) * _e1073) * _e1076);
let _e1079 = f_1[0u];
let _e1082 = c_9[2u];
let _e1084 = c_9[3u];
let _e1086 = f32((_e1082 + _e1084));
phi_5655_ = (_e1086 * 0.2f);
phi_5652_ = _e1086;
if _e600 {
let _e1090 = min((_e1086 * mix(1f, 0.29411766f, _e527)), 5f);
phi_5655_ = (_e1090 * 0.2f);
phi_5652_ = _e1090;
}
let _e1093 = phi_5655_;
let _e1095 = phi_5652_;
let _e1097 = i32((_e1095 + 0.5f));
let _e1099 = lv_1[_e1097];
let _e1102 = smoothstep(-0.25f, 0.25f, ((_e1099 - 0.15f) - _e1062));
if (_e1097 == 0i) {
phi_5653_ = 4f;
} else {
phi_5653_ = (5f - f32(_e1097));
}
let _e1107 = phi_5653_;
param_55 = _e1107;
let _e1108 = kindColour_f((&param_55));
kc = _e1108;
let _e1110 = kc[0u];
let _e1112 = kc[1u];
let _e1114 = kc[2u];
let _e1119 = (_e1108 - vec3((0.4f * min(_e1110, min(_e1112, _e1114)))));
let _e1120 = (_e1119 * _e1119);
kc = _e1120;
let _e1121 = kc[0u];
let _e1122 = kc[1u];
let _e1124 = kc[2u];
let _e1128 = (_e1120 / vec3(max(max(_e1121, _e1122), max(_e1124, 0.02f))));
kc = _e1128;
let _e1132 = ((_e1079 * 0.041666668f) + (0.25f * (1f - _e1093)));
let _e1135 = (_e1132 - (1.2f * (1f - _e471)));
let _e1138 = (_e1132 - (1.2f * _e489));
let _e1151 = ((_e471 * exp((((0.08f - _e1135) * (_e1135 - 0.08f)) * 70f))) + ((0.45f * _e487) * exp((((0.12f - _e1138) * (_e1138 - 0.12f)) * 12f))));
let _e1162 = mix(mix(vec3<f32>(0.92f, 0.2f, 0.06f), vec3<f32>(0.8f, 0.08f, 0.05f), vec3(fract((_e1062 * 7.7f)))), mix(vec3<f32>(0.5f, 0.12f, 0.04f), ((_e1128 * _e1128) * 0.72f), vec3<f32>(0.8f, 0.8f, 0.8f)), vec3((_e1102 * select(0.8f, 0.25f, _e808))));
let _e1165 = given.uOwn[5i];
phi_5656_ = _e1162;
if (_e1165 > 0f) {
let _e1170 = ((_e1097 + i32((_e1062 * 1.35f))) + 4i);
let _e1180 = given.uKind[(_e1170 - (i32(floor((f32(_e1170) / f32(5i)))) * 5i))];
phi_5656_ = mix(_e1162, min(((_e1180 * _e1180) * mix(0.8f, 1.25f, _e1102)), vec3<f32>(0.97f, 0.97f, 0.97f)), vec3(_e1165));
}
let _e1188 = phi_5656_;
let _e1189 = (_e1165 < 0f);
phi_5657_ = _e1188;
if _e1189 {
let _e1190 = kc;
phi_5657_ = mix(_e1188, mix(vec3<f32>(0.93f, 0.91f, 0.87f), ((_e1190 * 0.5f) + vec3<f32>(0.45f, 0.45f, 0.45f)), vec3((0.35f * _e1102))), vec3(-(_e1165)));
}
let _e1200 = phi_5657_;
let _e1203 = given.uSpace;
let _e1208 = (1f - clamp(((_e812 - 0.9f) * (0.25f + (0.3f * _e1203))), 0f, 1f));
let _e1210 = ((vec3<f32>(1f, 1f, 1f) - _e1200) * 2.3f);
let _e1217 = exp((((vec3<f32>(-0.12f, -0.12f, -0.12f) - _e1210) * (0.8f + (0.4f * _e1062))) * _e1208));
let _e1226 = b_1[0u];
let _e1227 = b_1[2u];
let _e1231 = given.uMic;
let _e1242 = given.uTone;
let _e1248 = given.uEnergy;
param_56 = abs(((_e1079 * 0.11111111f) - 1f));
let _e1254 = band_f((&param_56));
let _e1260 = (((max(((((select(0.04f, 0.17f, _e808) * (0.75f + (0.5f * _e1062))) * (1f - (0.35f * _e1093))) + ((select(0.04f, 0.1f, _e808) * (_e1226 - _e1227)) * (1f + ((0.5f + (1.5f * _e1231)) * sin(((_e496 * (0.35f + (0.3f * _e1062))) + (_e1062 * 40f))))))) + (0.04f * _e1077)), 0.01f) * (0.6f + (0.8f * _e1242))) * ((1f + ((2.2f * _e1102) * _e1248)) + ((0.5f * _e1254) * _e1248))) + (0.4f * _e1151));
let _e1263 = given.uOwn[2i];
phi_5660_ = _e1260;
if (_e1263 > 0f) {
phi_5660_ = (_e1260 + (((_e1263 * ((0.18f + (0.2f * _e1062)) + ((0.5f * _e1102) * (0.5f + _e1248)))) * (0.5f + (0.9f * _e1077))) * _e1208));
}
let _e1278 = phi_5660_;
phi_5661_ = _e1278;
if _e600 {
phi_5661_ = (_e1278 + ((((0.5f * _e527) * _e1102) * (0.4f + _e1248)) * select(0.6f, 1f, _e808)));
}
let _e1287 = phi_5661_;
phi_5662_ = _e1287;
if _e1189 {
phi_5662_ = (_e1287 + ((((_e1165 * -0.2f) * (0.4f + _e1062)) * select(0.35f, 1f, _e808)) * (1f - (0.6f * max(_e1263, 0f)))));
}
let _e1300 = phi_5662_;
let _e1303 = given.uOwn[1i];
let _e1305 = max(-(_e1303), 0f);
let _e1306 = (_e1305 > 0f);
phi_5698_ = _e1217;
phi_5670_ = _e1300;
if _e1306 {
phi_5698_ = mix(_e1217, vec3<f32>(1f, 1f, 1f), vec3((_e1305 * (1f - (0.16f * _e1102)))));
phi_5670_ = (_e1300 * (1f - (_e1305 * (1f - (0.15f * _e1102)))));
}
let _e1318 = phi_5698_;
let _e1320 = phi_5670_;
let _e1321 = tr_1;
let _e1322 = (_e1321 * _e1055);
let _e1328 = (_e797 + (((_e1322 * _e1200) * _e1320) + ((_e1322 * 0.1f) * _e1151)));
tr_1 = (_e1321 * mix(vec3<f32>(1f, 1f, 1f), _e1318, vec3(_e1055)));
let _e1336 = step(-0.5f, _e1052);
let _e1337 = (clamp((1.15f - abs((_e1052 - 0.5f))), 0f, 1f) * _e1336);
phi_5807_ = _e1328;
phi_5707_ = _e1337;
if _e1306 {
let _e1343 = mix(_e1337, (clamp((1.9f - abs((_e1052 - 0.9f))), 0f, 1f) * _e1336), _e1305);
let _e1344 = tr_1;
tr_1 = (_e1344 * (1f - ((0.3f * _e1343) * _e1305)));
phi_5807_ = (_e1328 + (((((_e1344 * _e1343) * _e1305) * _e1200) * ((0.08f + ((0.5f * _e1102) * _e1248)) + _e1151)) * (0.4f + (0.9f * max(_e1263, 0f)))));
phi_5707_ = _e1343;
}
let _e1363 = phi_5807_;
let _e1365 = phi_5707_;
let _e1368 = tr_1;
tr_1 = (_e1368 * (1f - (0.5f * _e1365)));
phi_5806_ = _e1363;
continue;
} else {
break;
}
continuing {
let _e1371 = phi_5806_;
phi_5690_ = _e1371;
phi_5627_ = (_e799 + 1i);
}
}
let _e1781 = local_14;
phi_5755_ = _e1781;
}
let _e1374 = phi_5755_;
phi_5746_ = 1f;
phi_5736_ = 0i;
loop {
let _e1376 = phi_5746_;
let _e1378 = phi_5736_;
local_16 = _e1376;
if (_e1378 <= 5i) {
phi_5773_ = _e1376;
phi_5767_ = 0i;
loop {
let _e1381 = phi_5773_;
let _e1383 = phi_5767_;
local_15 = _e1381;
if (_e1383 <= (5i - _e1378)) {
let _e1387 = ((_e1378 + _e1383) < 5i);
phi_2566_ = _e1387;
if _e1387 {
phi_2566_ = (min(_e1378, _e1383) > 0i);
}
let _e1391 = phi_2566_;
if _e1391 {
phi_5821_ = _e1381;
continue;
}
let _e1401 = (_e625 + (((_e639 * f32(_e1378)) + (_e640 * f32(_e1383))) * vec3<f32>(0.055555556f, 0.055555556f, 0.055555556f)));
b0_ = _e1401;
b1_ = (_e1401 + ((_e638 * f32(((18i - _e1378) - _e1383))) * vec3<f32>(0.055555556f, 0.055555556f, 0.055555556f)));
if (_e526 < 0f) {
let _e1406 = b0_;
let _e1407 = b1_;
let _e1409 = ((_e1406 + _e1407) * 0.5f);
let _e1411 = vec3((0.66f * _e529));
b0_ = mix(_e1406, _e1409, _e1411);
b1_ = mix(_e1407, _e1409, _e1411);
}
let _e1414 = b0_;
let _e1418 = b0_[2u];
let _e1421 = b1_;
let _e1425 = b1_[2u];
let _e1428 = (*p_11);
param_57 = _e1428;
param_58 = ((_e1414.xy * 1.62f) / vec2(_e1418));
param_59 = ((_e1421.xy * 1.62f) / vec2(_e1425));
let _e1429 = tcSeg_f((&param_57), (&param_58), (&param_59));
phi_5821_ = min(_e1381, _e1429);
continue;
} else {
break;
}
continuing {
let _e1432 = phi_5821_;
phi_5773_ = _e1432;
phi_5767_ = (_e1383 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1784 = local_15;
phi_5746_ = _e1784;
phi_5736_ = (_e1378 + 1i);
}
}
phi_5738_ = 0.33333334f;
if _e600 {
phi_5738_ = mix(0.33333334f, 1f, _e526);
}
let _e1437 = phi_5738_;
E = array<vec3<f32>, 6>(_e625, (_e625 + (_e639 * _e1437)), (_e625 + (_e640 * _e1437)), _e629, (_e629 + ((_e633 - _e629) * _e1437)), (_e629 + ((_e637 - _e629) * _e1437)));
if (_e526 < 0f) {
phi_5739_ = 0i;
loop {
let _e1451 = phi_5739_;
if (_e1451 < 3i) {
let _e1454 = E[_e1451];
let _e1457 = E[(_e1451 + 3i)];
let _e1459 = ((_e1454 + _e1457) * 0.5f);
let _e1460 = E[_e1451];
let _e1462 = vec3((0.66f * _e529));
E[_e1451] = mix(_e1460, _e1459, _e1462);
let _e1464 = E[(_e1451 + 3i)];
E[(_e1451 + 3i)] = mix(_e1464, _e1459, _e1462);
continue;
} else {
break;
}
continuing {
phi_5739_ = (_e1451 + 1i);
}
}
}
phi_5740_ = 0i;
loop {
let _e1468 = phi_5740_;
if (_e1468 < 6i) {
let _e1471 = E[_e1468];
let _e1476 = E[_e1468][2u];
V[_e1468] = ((_e1471.xy * 1.62f) / vec2(_e1476));
continue;
} else {
break;
}
continuing {
phi_5740_ = (_e1468 + 1i);
}
}
let _e1795 = local_16;
phi_5742_ = _e1795;
phi_5741_ = 0i;
loop {
let _e1482 = phi_5742_;
let _e1484 = phi_5741_;
local_9 = _e1482;
if (_e1484 < 3i) {
let _e1486 = (_e1484 == 2i);
if _e1486 {
phi_5763_ = 0i;
} else {
phi_5763_ = (_e1484 + 1i);
}
let _e1489 = phi_5763_;
let _e1490 = (*p_11);
param_60 = _e1490;
let _e1492 = V[_e1484];
param_61 = _e1492;
let _e1494 = V[_e1489];
param_62 = _e1494;
let _e1495 = tcSeg_f((&param_60), (&param_61), (&param_62));
if _e1486 {
phi_5765_ = 3i;
} else {
phi_5765_ = (_e1484 + 4i);
}
let _e1499 = phi_5765_;
let _e1500 = (*p_11);
param_63 = _e1500;
let _e1502 = V[(_e1484 + 3i)];
param_64 = _e1502;
let _e1504 = V[_e1499];
param_65 = _e1504;
let _e1505 = tcSeg_f((&param_63), (&param_64), (&param_65));
local_17 = min(_e1482, min(_e1495, _e1505));
continue;
} else {
break;
}
continuing {
let _e1797 = local_17;
phi_5742_ = _e1797;
phi_5741_ = (_e1484 + 1i);
}
}
let _e1509 = O;
let _e1512 = (_e1509 + (_e585 * (_e591 * vec3<f32>(0.02f, -0.285f, -0.2f))));
k0_ = _e1512;
let _e1514 = E[1i];
let _e1516 = E[4i];
let _e1517 = mix(_e1514, _e1516, vec3<f32>(0.25f, 0.25f, 0.25f));
k1_ = _e1517;
let _e1518 = E[1i];
let _e1519 = E[4i];
let _e1520 = mix(_e1518, _e1519, vec3<f32>(0.75f, 0.75f, 0.75f));
k2_ = _e1520;
let _e1524 = k0_[2u];
let _e1526 = ((_e1512.xy * 1.62f) / vec2(_e1524));
h0_ = _e1526;
let _e1527 = tcPx;
let _e1532 = k1_[2u];
let _e1535 = (*p_11);
param_66 = _e1535;
param_67 = ((_e1517.xy * 1.62f) / vec2(_e1532));
param_68 = _e1526;
let _e1536 = tcSeg_f((&param_66), (&param_67), (&param_68));
let _e1540 = k2_[2u];
let _e1543 = (*p_11);
param_69 = _e1543;
param_70 = ((_e1520.xy * 1.62f) / vec2(_e1540));
param_71 = _e1526;
let _e1544 = tcSeg_f((&param_69), (&param_70), (&param_71));
let _e1548 = local_9;
let _e1549 = min(_e1548, ((0.35f * _e1527) + min(_e1536, _e1544)));
let _e1551 = h0_[1u];
let _e1553 = (*p_11)[1u];
let _e1554 = (_e1551 - _e1553);
let _e1556 = h0_[0u];
phi_5748_ = _e1549;
if (_e1554 > 0f) {
let _e1563 = tcPx;
let _e1566 = (*p_11)[0u];
phi_5748_ = min(_e1549, ((0.2f * _e1563) + (abs((_e1566 - ((_e1556 - (0.35f * _e1554)) - ((0.5f * _e1554) * _e1554)))) / sqrt((1f + pow((0.35f + _e1554), 2f))))));
}
let _e1577 = phi_5748_;
let _e1578 = tcPx;
let _e1581 = clamp((1.15f - (_e1577 / _e1578)), 0f, 1f);
let _e1584 = tr_1;
tr_1 = (_e1584 * (1f - (0.6f * _e1581)));
let _e1588 = (_e1374 * (1f - (0.5f * _e1581)));
let _e1591 = given.uOwn[2i];
phi_5760_ = _e1588;
if (_e1591 > 0f) {
phi_5760_ = (_e1588 + vec3(((0.05f * _e1581) * _e1591)));
}
let _e1598 = phi_5760_;
let _e1601 = given.uOwn[6i];
phi_5759_ = _e1598;
if (_e1601 > 0f) {
phi_5761_ = _e1598;
phi_5758_ = 0i;
loop {
let _e1604 = phi_5761_;
let _e1606 = phi_5758_;
local_18 = _e1604;
if (_e1606 < 6i) {
let _e1608 = f32(_e1606);
let _e1616 = (((0.34f + (0.3f * fract((_e1608 * 0.618f)))) * _e1601) * (1f + (0.3f * _e529)));
let _e1619 = V[_e1606][1u];
let _e1620 = (*p_11)[1u];
let _e1622 = ((_e1619 - _e1620) + 0.004f);
if ((_e1622 < 0f) || (_e1622 > _e1616)) {
phi_5818_ = _e1604;
continue;
}
let _e1626 = (_e1622 / _e1616);
let _e1629 = V[_e1606][0u];
let _e1650 = cos((((_e1622 * 21f) - (_e496 * 0.7f)) + (_e1608 * 1.7f)));
let _e1660 = (*p_11)[0u];
let _e1665 = tcPx;
let _e1671 = (clamp((0.5f + (((0.0015f + (((0.014f * abs(_e1650)) * (1f - (0.75f * _e1626))) * smoothstep(0f, 0.05f, _e1626))) - (abs((_e1660 - ((_e1629 - ((0.55f * _e1622) * (0.6f + _e1626))) + (((0.016f + (0.05f * _e1626)) * _e1626) * sin((((_e1622 * 17f) - (_e496 * 0.9f)) + (_e1608 * 2f))))))) * 0.86f)) / _e1665)), 0f, 1f) * (1f - smoothstep(0.75f, 1f, _e1626)));
let _e1681 = given.uKind[(_e1606 - (i32(floor((f32(_e1606) / f32(5i)))) * 5i))];
let _e1685 = given.uOwn[5i];
let _e1692 = mix(mix(vec3<f32>(0.72f, 0.12f, 0.06f), (_e1681 * _e1681), vec3(max(_e1685, 0f))), vec3<f32>(0.9f, 0.88f, 0.84f), vec3(max(-(_e1685), 0f)));
let _e1697 = tr_1;
tr_1 = (_e1697 * mix(vec3<f32>(1f, 1f, 1f), ((_e1692 * 0.75f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(_e1671)));
let _e1703 = lv_1[_e1606];
let _e1706 = given.uEnergy;
phi_5818_ = (_e1604 + ((_e1692 * _e1671) * (((0.05f + (0.06f * _e1650)) + ((0.35f * _e1703) * _e1706)) + (0.25f * max(_e1591, 0f)))));
continue;
} else {
break;
}
continuing {
let _e1715 = phi_5818_;
phi_5761_ = _e1715;
phi_5758_ = (_e1606 + 1i);
}
}
let _e1809 = local_18;
phi_5759_ = _e1809;
}
let _e1718 = phi_5759_;
let _e1719 = tr_1;
return pow(((pow(_e484, vec3<f32>(2.2f, 2.2f, 2.2f)) * _e1719) + _e1718), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var phi_6044_: vec2<f32>;
var phi_6046_: f32;
var phi_6048_: vec3<f32>;
var phi_6049_: vec3<f32>;
let _e421 = given.uRes[0u];
let _e424 = given.uRes[1u];
tcTall = (1f - smoothstep(0.6f, 1.3f, (_e421 / _e424)));
let _e428 = tcTall;
let _e430 = (1f + (1.1f * _e428));
tcPx = (_e430 / _e424);
let _e432 = (*p_12);
let _e435 = given.uVar;
let _e436 = (_e435 < 0.5f);
if _e436 {
let _e437 = tcTall;
phi_6044_ = (vec2<f32>(0.045f, 0f) * _e437);
} else {
let _e439 = tcTall;
phi_6044_ = (vec2<f32>(-0.13f, 0.1f) * _e439);
}
let _e442 = phi_6044_;
(*p_12) = ((_e432 * _e430) + _e442);
let _e446 = given.uOwn[7i];
let _e447 = max(_e446, 0f);
phi_6046_ = -1f;
if (_e446 > 0f) {
let _e450 = mix(-1.4f, -0.17f, sqrt(_e447));
let _e452 = (*p_12)[1u];
let _e453 = (_e450 - _e452);
if (_e453 > 0f) {
let _e455 = (0.05f + _e453);
let _e458 = (*p_12)[0u];
let _e464 = given.uTime;
param_72 = vec2<f32>((_e458 * (3f + (2f / _e455))), ((9f / _e455) + (_e464 * 0.35f)));
let _e468 = noise_f((&param_72));
let _e469 = (_e468 - 0.5f);
(*p_12)[1u] = ((_e450 + (_e453 * 1.05f)) + (((_e469 * 0.07f) * _e453) / (0.2f + _e453)));
let _e481 = (*p_12)[0u];
(*p_12)[0u] = (_e481 + ((_e469 * 0.035f) * clamp((_e453 * 6f), 0f, 1f)));
}
let _e483 = (*p_12);
let _e485 = (1f + (0.32f * _e447));
(*p_12) = ((_e483 * _e485) - vec2<f32>(0f, (select(0.17f, 0.13f, _e436) * _e447)));
let _e491 = tcPx;
tcPx = (_e491 * _e485);
phi_6046_ = _e453;
}
let _e494 = phi_6046_;
if _e436 {
let _e495 = (*p_12);
param_73 = _e495;
let _e496 = tcKite_f((&param_73));
phi_6048_ = _e496;
} else {
let _e497 = (*p_12);
param_74 = _e497;
let _e498 = tcTrain_f((&param_74));
phi_6048_ = _e498;
}
let _e500 = phi_6048_;
phi_6049_ = _e500;
if (_e494 > 0f) {
phi_6049_ = ((_e500 * mix(vec3<f32>(0.62f, 0.68f, 0.72f), vec3<f32>(0.42f, 0.5f, 0.54f), vec3(clamp((_e494 * 2.2f), 0f, 1f)))) + vec3((0.03f * exp((_e494 * -30f)))));
}
let _e514 = phi_6049_;
return clamp(_e514, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_75: f32;
var phi_6050_: f32;
let _e419 = given.uStand[0u];
param_75 = _e419;
let _e420 = rot_f((&param_75));
let _e421 = (*p_13);
(*p_13) = (_e420 * _e421);
let _e425 = given.uBend[0u];
if (_e425 > 1.5f) {
let _e427 = (6.2831855f / _e425);
let _e428 = (*p_13);
let _e429 = length(_e428);
if (_e429 > 0.00001f) {
let _e432 = (*p_13)[1u];
let _e434 = (*p_13)[0u];
phi_6050_ = atan2(_e432, _e434);
} else {
phi_6050_ = 0f;
}
let _e437 = phi_6050_;
let _e444 = abs(((_e437 - (floor((_e437 / _e427)) * _e427)) - (3.1415927f / _e425)));
(*p_13) = (vec2<f32>(cos(_e444), sin(_e444)) * _e429);
}
let _e451 = given.uBend[1u];
let _e453 = (*p_13);
let _e454 = (*p_13);
let _e459 = (*p_13);
(*p_13) = (_e459 * max(0.2f, (1f + ((0.55f * _e451) * dot(_e453, _e454)))));
let _e463 = given.uBend[2u];
let _e466 = (*p_13)[1u];
let _e469 = given.uTime;
let _e473 = (*p_13)[1u];
let _e481 = (*p_13)[0u];
let _e486 = (*p_13)[0u];
let _e495 = (*p_13);
(*p_13) = (_e495 + (vec2<f32>((sin(((_e466 * 9f) + (_e469 * 0.53f))) + (0.6f * sin(((_e473 * 21f) - (_e469 * 0.71f))))), (sin(((_e481 * 8f) - (_e469 * 0.47f))) + (0.6f * sin(((_e486 * 19f) + (_e469 * 0.67f)))))) * (0.02f * _e463)));
let _e497 = (*p_13);
let _e500 = given.uStand[3u];
let _e504 = given.uStand;
return ((_e497 / vec2(_e500)) + _e504.yz);
}
fn main_1() {
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec3<f32>;
var param_79: vec2<f32>;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: vec2<f32>;
var phi_5607_: vec2<f32>;
var phi_5608_: vec3<f32>;
let _e424 = gl_FragCoord_1[0u];
let _e427 = given.uRes[1u];
let _e429 = gl_FragCoord_1[1u];
let _e431 = gl_FragCoord_1;
let _e436 = vec4<f32>(_e424, (_e427 - _e429), _e431.z, _e431.w).xy;
let _e438 = given.uRes;
let _e442 = ((_e436 - (_e438 * 0.5f)) / vec2(_e427));
let _e444 = given.uSize;
let _e447 = (_e442 / vec2((0.5f + _e444)));
let _e449 = given.uWorld;
let _e450 = (_e449 > 0.5f);
phi_5607_ = _e447;
if _e450 {
param_76 = _e447;
let _e451 = worldStand_f((&param_76));
phi_5607_ = _e451;
}
let _e453 = phi_5607_;
param_77 = _e453;
let _e454 = render_f((&param_77));
let _e455 = max(_e454, vec3<f32>(0f, 0f, 0f));
phi_5608_ = _e455;
if _e450 {
param_78 = _e455;
param_79 = _e442;
let _e456 = worldColour_f((&param_78), (&param_79));
phi_5608_ = _e456;
}
let _e458 = phi_5608_;
param_80 = _e458;
let _e460 = given.uHue;
param_81 = _e460;
let _e461 = hueShift_f((&param_80), (&param_81));
param_82 = _e461;
let _e462 = grade_f((&param_82));
let _e464 = given.uTime;
param_83 = (_e436 + vec2((fract(_e464) * 91.7f)));
let _e469 = hash21_f((&param_83));
let _e474 = clamp((_e462 + vec3(((_e469 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e474.x, _e474.y, _e474.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
fn _naga_inverse_3x3_f32(m: mat3x3<f32>) -> mat3x3<f32> {
var adj: mat3x3<f32>;
adj[0][0] =   (m[1][1] * m[2][2] - m[2][1] * m[1][2]);
adj[1][0] = - (m[1][0] * m[2][2] - m[2][0] * m[1][2]);
adj[2][0] =   (m[1][0] * m[2][1] - m[2][0] * m[1][1]);
adj[0][1] = - (m[0][1] * m[2][2] - m[2][1] * m[0][2]);
adj[1][1] =   (m[0][0] * m[2][2] - m[2][0] * m[0][2]);
adj[2][1] = - (m[0][0] * m[2][1] - m[2][0] * m[0][1]);
adj[0][2] =   (m[0][1] * m[1][2] - m[1][1] * m[0][2]);
adj[1][2] = - (m[0][0] * m[1][2] - m[1][0] * m[0][2]);
adj[2][2] =   (m[0][0] * m[1][1] - m[1][0] * m[0][1]);
let det: f32 = (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1])
		- m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
		+ m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]));
return adj * (1 / det);
}
