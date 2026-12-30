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
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> wfMid: vec2<f32>;
var<private> wfK: f32;
var<private> wfOut: vec2<f32>;
var<private> wfEdge: f32;
var<private> wfUV: vec2<f32>;
var<private> wfGu: vec2<f32>;
var<private> wfGv: vec2<f32>;
var<private> wfDish: vec2<f32>;
var<private> wfH: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e494 = (*p);
(*p) = fract((_e494 * vec2<f32>(105.354f, 406.228f)));
let _e497 = (*p);
let _e498 = (*p);
let _e501 = (*p);
(*p) = (_e501 + vec2(dot(_e497, (_e498 + vec2<f32>(47.04f, 47.04f)))));
let _e505 = (*p)[0u];
let _e507 = (*p)[1u];
return fract((_e505 * _e507));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e494 = (*c);
let _e502 = (*c)[2u];
let _e506 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e494.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e506)) * _e502);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e496 = (*c_1);
let _e501 = (*c_1);
let _e507 = (*c_1)[2u];
let _e509 = (*c_1)[1u];
let _e512 = mix(vec4<f32>(_e496.z, _e496.y, -1f, 0.6666667f), vec4<f32>(_e501.y, _e501.z, 0f, -0.33333334f), vec4(step(_e507, _e509)));
q = _e512;
let _e515 = (*c_1)[0u];
let _e520 = (*c_1)[0u];
let _e525 = q[0u];
let _e526 = (*c_1)[0u];
r = mix(vec4<f32>(_e512.x, _e512.y, _e512.w, _e515), vec4<f32>(_e520, _e512.y, _e512.z, _e512.x), vec4(step(_e525, _e526)));
let _e531 = r[0u];
let _e533 = r[3u];
let _e535 = r[1u];
let _e537 = (_e531 - min(_e533, _e535));
let _e539 = r[2u];
let _e540 = r[3u];
let _e541 = r[1u];
let _e548 = r[0u];
let _e551 = r[0u];
return vec3<f32>(abs((_e539 + ((_e540 - _e541) / ((6f * _e537) + 0.000001f)))), (_e537 / (_e548 + 0.000001f)), _e551);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5885_: bool;
let _e498 = given.uCalm;
let _e499 = (_e498 <= 0f);
phi_5885_ = _e499;
if _e499 {
let _e501 = given.uPull;
phi_5885_ = (_e501 <= 0f);
}
let _e504 = phi_5885_;
if _e504 {
let _e505 = (*c_2);
return _e505;
}
let _e506 = (*c_2);
param = _e506;
let _e507 = gradeToHsv_f((&param));
h = _e507;
let _e509 = given.uArcMid;
let _e511 = given.uArcWide;
let _e513 = h[0u];
let _e521 = h[1u];
let _e524 = h[2u];
param_1 = vec3<f32>(fract((_e509 + (_e511 * sin((6.2831855f * (_e513 - 0.32f)))))), (_e521 * 0.9f), _e524);
let _e526 = gradeToRgb_f((&param_1));
let _e527 = (*c_2);
let _e529 = given.uPull;
(*c_2) = mix(_e527, _e526, vec3(_e529));
let _e532 = (*c_2);
let _e534 = (*c_2);
(*c_2) = mix(_e534, vec3(dot(_e532, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e498));
let _e538 = min(_e498, 0.5f);
let _e539 = (*c_2);
return ((_e539 * (1f - (0.2f * _e538))) + vec3((0.024f * _e538)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e495 = (*turn);
let _e496 = (_e495 * 6.2831855f);
let _e497 = cos(_e496);
let _e498 = (*c_3);
let _e500 = (*c_3);
let _e505 = (*c_3);
return (((_e498 * _e497) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e500) * sin(_e496))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e505)) * (1f - _e497)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e494 = (*c_4);
return dot(_e494, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6313_: f32;
var phi_6314_: vec3<f32>;
var phi_6315_: f32;
let _e498 = (*c_5);
let _e502 = given.uTouch[0u];
(*c_5) = (min(_e498, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e502)));
let _e506 = (*c_5);
let _e509 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e506, vec3((1f + (select(1.1f, 0.7f, (_e509 < 0f)) * _e509)))), vec3<f32>(0f, 0f, 0f));
let _e517 = (*c_5);
param_2 = _e517;
let _e518 = worldLight_f((&param_2));
let _e521 = given.uTouch[3u];
phi_6313_ = _e518;
if (_e521 > 0f) {
let _e523 = (*c_5);
(*c_5) = max((_e523 + vec3((_e521 * (1f - (2f * min(_e518, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e531 = (*c_5);
param_3 = _e531;
let _e532 = worldLight_f((&param_3));
phi_6313_ = _e532;
}
let _e534 = phi_6313_;
let _e536 = given.uToned;
if (_e536 > 0f) {
let _e538 = clamp(_e534, 0f, 1f);
if (_e538 < 0.5f) {
let _e542 = given.uTones[0i];
let _e545 = given.uTones[1i];
phi_6314_ = mix(_e542, _e545, vec3(smoothstep(0f, 0.5f, _e538)));
} else {
let _e551 = given.uTones[1i];
let _e554 = given.uTones[2i];
phi_6314_ = mix(_e551, _e554, vec3(smoothstep(0.5f, 1f, _e538)));
}
let _e559 = phi_6314_;
let _e560 = (*c_5);
(*c_5) = mix(_e560, _e559, vec3(_e536));
}
let _e563 = (*c_5);
param_4 = _e563;
let _e564 = worldLight_f((&param_4));
let _e566 = (*c_5);
let _e569 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e564), _e566, vec3((1f + (select(1.2f, 1f, (_e569 < 0f)) * _e569)))), vec3<f32>(0f, 0f, 0f));
let _e579 = given.uMist[3u];
if (_e579 > 0f) {
let _e582 = (*p_1)[1u];
let _e584 = clamp((0.5f + _e582), 0f, 1f);
let _e586 = given.uMistFrom;
if (_e586 < 0f) {
phi_6315_ = mix(1f, (1f - _e584), -(_e586));
} else {
phi_6315_ = mix(1f, _e584, _e586);
}
let _e593 = phi_6315_;
let _e594 = (*c_5);
let _e596 = given.uMist;
(*c_5) = mix(_e594, _e596.xyz, vec3(clamp((_e579 * mix(1f, (1.4f * _e593), abs(_e586))), 0f, 1f)));
}
let _e605 = (*c_5);
let _e607 = given.uEdge;
let _e608 = (*p_1);
return (_e605 * (1f - (_e607 * smoothstep(0.3f, 1.05f, length((_e608 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e494 = (*light);
(*light) = max(_e494, vec3<f32>(0f, 0f, 0f));
let _e496 = (*light);
let _e497 = (*light);
let _e501 = (*light);
(*light) = ((_e496 * (vec3<f32>(1f, 1f, 1f) + (_e497 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e501));
let _e504 = (*light);
return pow(_e504, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn wfStep_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e496 = (*x);
let _e497 = (*a);
let _e499 = (*b);
let _e500 = (*a);
(*x) = clamp(((_e496 - _e497) / (_e499 - _e500)), 0f, 1f);
let _e504 = (*x);
let _e505 = (*x);
let _e507 = (*x);
return ((_e504 * _e505) * (3f - (2f * _e507)));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e494 = (*a_1);
let _e495 = cos(_e494);
let _e496 = (*a_1);
let _e497 = sin(_e496);
return mat2x2<f32>(vec2<f32>(_e495, -(_e497)), vec2<f32>(_e497, _e495));
}
fn wfLeaf_f(q_1: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>, size: ptr<function, f32>) -> vec3<f32> {
var s: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var o: vec2<f32>;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
let _e512 = (*q_1);
let _e513 = (*q_1);
let _e515 = (*size);
let _e516 = (*size);
if (dot(_e512, _e513) > ((_e515 * _e516) * 4f)) {
return vec3<f32>(0f, 0f, 0f);
}
let _e520 = (*turn_1);
param_5 = _e520;
let _e521 = rot_f((&param_5));
let _e522 = (*q_1);
let _e524 = (*size);
s = ((_e521 * _e522) / vec2(_e524));
let _e528 = s[0u];
let _e530 = s[0u];
let _e533 = s[1u];
s[1u] = (_e533 - ((0.22f * _e528) * _e530));
let _e537 = given.uRes[1u];
let _e538 = (*size);
let _e539 = (_e537 * _e538);
let _e540 = (1.3f / _e539);
let _e541 = s[0u];
let _e542 = s[0u];
let _e546 = s[0u];
let _e550 = s[1u];
let _e552 = s[0u];
let _e559 = s[1u];
let _e562 = s[0u];
param_6 = _e540;
param_7 = (-1.3f / _e539);
param_8 = min((abs(_e550) - (((0.4f * (1f - (_e541 * _e542))) * (1f - (0.35f * _e546))) * (0.96f + (0.04f * sin((_e552 * 46f)))))), max((abs(_e559) - 0.025f), (abs((_e562 + 1.2f)) - 0.3f)));
let _e569 = wfStep_f((&param_6), (&param_7), (&param_8));
let _e570 = (*turn_1);
param_9 = _e570;
let _e571 = rot_f((&param_9));
let _e572 = (*q_1);
let _e575 = (*size);
o = ((_e571 * (_e572 + vec2<f32>(-0.01f, 0.013f))) / vec2(_e575));
let _e579 = o[0u];
let _e581 = o[0u];
let _e584 = o[1u];
o[1u] = (_e584 - ((0.22f * _e579) * _e581));
let _e586 = o[1u];
let _e588 = o[0u];
let _e589 = o[0u];
let _e593 = o[0u];
param_10 = 0.22f;
param_11 = -0.16f;
param_12 = (abs(_e586) - ((0.4f * (1f - (_e588 * _e589))) * (1f - (0.35f * _e593))));
let _e598 = wfStep_f((&param_10), (&param_11), (&param_12));
let _e600 = s[1u];
param_13 = (0.035f + _e540);
param_14 = 0f;
param_15 = abs(_e600);
let _e602 = wfStep_f((&param_13), (&param_14), (&param_15));
let _e603 = s[0u];
let _e604 = s[1u];
param_16 = 0.5f;
param_17 = 0.95f;
param_18 = sin(((_e603 - (abs(_e604) * 1.1f)) * 26f));
let _e610 = wfStep_f((&param_16), (&param_17), (&param_18));
let _e613 = s[1u];
return vec3<f32>(_e569, ((0.72f + (1.375f * _e613)) + (0.28f * (_e602 + (0.5f * _e610)))), _e598);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_415_: bool;
var phi_422_: bool;
var phi_429_: bool;
let _e495 = (*uv)[0u];
let _e496 = (_e495 < 0f);
phi_415_ = _e496;
if !(_e496) {
let _e498 = (*uv)[0u];
phi_415_ = (_e498 > 1f);
}
let _e501 = phi_415_;
phi_422_ = _e501;
if !(_e501) {
let _e504 = (*uv)[1u];
phi_422_ = (_e504 < 0f);
}
let _e507 = phi_422_;
phi_429_ = _e507;
if !(_e507) {
let _e510 = (*uv)[1u];
phi_429_ = (_e510 > 1f);
}
let _e513 = phi_429_;
if _e513 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e514 = (*uv);
let _e515 = textureSample(uMapT, uMapS, _e514);
return _e515;
}
fn wfSaid_f(p_2: ptr<function, vec2<f32>>) -> vec4<f32> {
var e: vec2<f32>;
var param_19: vec2<f32>;
let _e496 = (*p_2);
e = smoothstep(vec2<f32>(0f, 0f), vec2<f32>(0.12f, 0.05f), (vec2<f32>(0.5f, 0.5f) - abs((_e496 * vec2<f32>(0.562f, 0.98f)))));
let _e502 = (*p_2)[0u];
let _e506 = (*p_2)[1u];
param_19 = vec2<f32>(((_e502 * 0.562f) + 0.5f), (0.5f - (_e506 * 0.98f)));
let _e510 = piece_f((&param_19));
let _e512 = e[0u];
let _e515 = e[1u];
return ((_e510 * _e512) * _e515);
}
fn wfBox_f(w: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e494 = (*w);
let _e495 = (*w);
let _e500 = (_e494 - (vec2<f32>(1.7320508f, 3f) * floor(((_e495 * vec2<f32>(0.57735026f, 0.33333334f)) + vec2<f32>(0.5f, 0.5f)))));
let _e501 = (*w);
let _e502 = (_e501 - vec2<f32>(0.8660254f, 1.5f));
let _e507 = (_e502 - (vec2<f32>(1.7320508f, 3f) * floor(((_e502 * vec2<f32>(0.57735026f, 0.33333334f)) + vec2<f32>(0.5f, 0.5f)))));
let _e508 = (*w);
return (_e508 - select(_e507, _e500, vec2((dot(_e500, _e500) < dot(_e507, _e507)))));
}
fn wfIs_f(at: ptr<function, vec2<f32>>) -> f32 {
var param_20: vec2<f32>;
var phi_1379_: bool;
var phi_6150_: f32;
let _e497 = given.uOwn[0i];
let _e498 = (_e497 != 0f);
phi_1379_ = _e498;
if !(_e498) {
let _e502 = given.uOwn[1i];
phi_1379_ = (_e502 != 0f);
}
let _e505 = phi_1379_;
if _e505 {
let _e506 = (*at);
let _e507 = wfMid;
let _e511 = (*at);
let _e512 = wfMid;
phi_6150_ = max(step(length((_e506 - _e507)), 0.93f), (0.4f * step(length((_e511 - _e512)), 1.9f)));
} else {
let _e518 = (*at);
param_20 = _e518;
let _e519 = wfBox_f((&param_20));
let _e520 = wfMid;
phi_6150_ = step(length((_e519 - _e520)), 0.1f);
}
let _e525 = phi_6150_;
return _e525;
}
fn wfSlot_f(o_1: ptr<function, f32>) -> f32 {
let _e495 = given.uTime;
let _e497 = (*o_1);
return floor(((_e495 * 0.33333334f) + _e497));
}
fn wfRing_f(p_3: ptr<function, vec2<f32>>, at_1: ptr<function, vec2<f32>>, age: ptr<function, f32>, size_1: ptr<function, f32>, amount: ptr<function, f32>) -> vec3<f32> {
let _e498 = (*p_3);
let _e499 = (*at_1);
let _e500 = (_e498 - _e499);
let _e502 = (length(_e500) + 0.0001f);
let _e503 = (*age);
let _e504 = (*size_1);
let _e507 = (*age);
let _e510 = ((_e502 - (_e503 * _e504)) / (0.02f + (0.03f * _e507)));
let _e515 = (*amount);
let _e516 = (exp(((-(_e510) * _e510) * 0.35f)) * _e515);
let _e519 = (_e510 * 2.4f);
let _e522 = (((_e500 / vec2(_e502)) * cos(_e519)) * _e516);
return vec3<f32>(_e522.x, _e522.y, (sin(_e519) * _e516));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e494 = (*n);
return fract((sin((_e494 * 127.1f)) * 43758.547f));
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e494 = (*p_4);
(*p_4) = fract((_e494 * 0.1031f));
let _e497 = (*p_4);
let _e498 = (*p_4);
let _e502 = (*p_4);
(*p_4) = (_e502 + vec3(dot(_e497, (_e498.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e506 = (*p_4)[0u];
let _e508 = (*p_4)[1u];
let _e511 = (*p_4)[2u];
return fract(((_e506 + _e508) * _e511));
}
fn noise_f(p_5: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
let _e503 = (*p_5);
let _e504 = floor(_e503);
let _e505 = (*p_5);
let _e506 = fract(_e505);
f = ((_e506 * _e506) * (vec3<f32>(3f, 3f, 3f) - (_e506 * 2f)));
param_21 = _e504;
let _e511 = hash31_f((&param_21));
param_22 = (_e504 + vec3<f32>(1f, 0f, 0f));
let _e513 = hash31_f((&param_22));
let _e515 = f[0u];
param_23 = (_e504 + vec3<f32>(0f, 1f, 0f));
let _e518 = hash31_f((&param_23));
param_24 = (_e504 + vec3<f32>(1f, 1f, 0f));
let _e520 = hash31_f((&param_24));
let _e521 = f[0u];
let _e524 = f[1u];
param_25 = (_e504 + vec3<f32>(0f, 0f, 1f));
let _e527 = hash31_f((&param_25));
param_26 = (_e504 + vec3<f32>(1f, 0f, 1f));
let _e529 = hash31_f((&param_26));
let _e530 = f[0u];
param_27 = (_e504 + vec3<f32>(0f, 1f, 1f));
let _e533 = hash31_f((&param_27));
param_28 = (_e504 + vec3<f32>(1f, 1f, 1f));
let _e535 = hash31_f((&param_28));
let _e536 = f[0u];
let _e538 = f[1u];
let _e541 = f[2u];
return mix(mix(mix(_e511, _e513, _e515), mix(_e518, _e520, _e521), _e524), mix(mix(_e527, _e529, _e530), mix(_e533, _e535, _e536), _e538), _e541);
}
fn wfBranch_f(q_2: ptr<function, vec2<f32>>, len: ptr<function, f32>, wide: ptr<function, f32>, seed: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var phi_3344_: bool;
var phi_3354_: bool;
var phi_6216_: f32;
var phi_6215_: f32;
var phi_6214_: f32;
var phi_6213_: i32;
var phi_6217_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
let _e504 = (*q_2)[0u];
let _e505 = (_e504 < 0f);
phi_3344_ = _e505;
if !(_e505) {
let _e507 = (*q_2)[0u];
let _e508 = (*len);
phi_3344_ = (_e507 > _e508);
}
let _e511 = phi_3344_;
phi_3354_ = _e511;
if !(_e511) {
let _e514 = (*q_2)[1u];
let _e516 = (*len);
phi_3354_ = (abs(_e514) > (0.6f * _e516));
}
let _e520 = phi_3354_;
if _e520 {
return 0f;
}
let _e521 = (*len);
let _e523 = (*q_2)[0u];
let _e525 = (*len);
let _e527 = (*seed);
let _e531 = (*len);
let _e533 = (*q_2)[0u];
let _e535 = (*len);
let _e537 = (*seed);
let _e544 = (*q_2)[1u];
(*q_2)[1u] = (_e544 + (((0.07f * _e521) * sin((((_e523 * 2.9f) / _e525) + _e527))) + ((0.01f * _e531) * sin((((_e533 * 15f) / _e535) + (_e537 * 3f))))));
let _e546 = (*len);
phi_6216_ = 0f;
phi_6215_ = 1f;
phi_6214_ = (0.6f * _e546);
phi_6213_ = 0i;
loop {
let _e549 = phi_6216_;
let _e551 = phi_6215_;
let _e553 = phi_6214_;
let _e555 = phi_6213_;
phi_6217_ = _e549;
if (_e555 < 4i) {
let _e557 = (*q_2)[1u];
let _e558 = abs(_e557);
let _e559 = (*q_2)[0u];
let _e560 = (*len);
let _e561 = (_e559 / _e560);
if (_e561 > 1f) {
phi_6217_ = _e549;
break;
}
let _e567 = (_e551 * clamp(((_e553 - _e558) / (0.25f * _e553)), 0f, 1f));
let _e568 = (*wide);
let _e571 = (*aa);
let _e573 = ((_e568 * (1f - _e561)) + (0.12f * _e571));
let _e574 = (*aa);
let _e576 = (*aa);
param_29 = (0.7f * _e574);
param_30 = (-0.7f * _e576);
param_31 = (_e558 - _e573);
let _e579 = wfStep_f((&param_29), (&param_30), (&param_31));
let _e580 = (*aa);
let _e586 = max(_e549, ((_e579 * clamp(((_e573 / _e580) * 1.8f), 0f, 1f)) * _e567));
let _e587 = (*q_2)[1u];
let _e589 = select(0f, 5f, (_e587 < 0f));
let _e590 = (*len);
let _e593 = (_e590 * select(0.27f, 0.19f, (_e555 == 0i)));
let _e594 = (*seed);
param_32 = (_e594 + _e589);
let _e596 = hash11_f((&param_32));
let _e598 = (0.75f + (0.35f * _e596));
let _e599 = (*q_2)[0u];
let _e603 = ((_e589 * 0.09f) * _e593);
let _e607 = (*len);
let _e609 = (((_e599 - (_e558 * _e598)) + _e603) + (((0.22f * _e558) * _e558) / _e607));
let _e611 = floor((_e609 / _e593));
local = _e586;
local_1 = _e567;
if (_e611 < 0f) {
phi_6217_ = _e586;
break;
}
let _e613 = (*seed);
let _e615 = (*seed);
param_33 = vec2<f32>((_e611 + _e613), (_e589 + (_e615 * 1.7f)));
let _e619 = hash21_f((&param_33));
let _e621 = fract((_e619 * 37.7f));
let _e625 = (1f / sqrt((1f + (_e598 * _e598))));
let _e626 = (0.4f * _e621);
let _e629 = ((_e611 + (0.3f + _e626)) * _e593);
let _e630 = (_e629 - _e603);
let _e631 = (*len);
let _e633 = (1f - (_e630 / _e631));
(*q_2) = vec2<f32>((_e558 / _e625), ((_e609 - _e629) * _e625));
let _e643 = (*len);
(*len) = (_e643 * (clamp((_e633 * 1.2f), 0f, 1f) * (0.3f + (0.42f * _e619))));
let _e645 = (*len);
if ((_e645 < 0.015f) || (_e630 < 0f)) {
phi_6217_ = _e586;
break;
}
let _e651 = (*q_2)[0u];
let _e653 = (*q_2)[0u];
let _e655 = (*len);
let _e657 = (*len);
let _e659 = (*q_2)[0u];
let _e661 = (*len);
let _e668 = (*q_2)[1u];
(*q_2)[1u] = (_e668 + ((((((_e621 - 0.5f) * 0.15f) * _e651) * _e653) / _e655) + ((0.025f * _e657) * sin((((_e659 * 9f) / _e661) + (_e619 * 30f))))));
let _e678 = (*wide);
(*wide) = (_e678 * ((0.25f + (0.75f * _e633)) * 0.6f));
let _e682 = (*seed);
(*seed) = (_e682 + ((_e619 * 17f) + _e611));
local_2 = ((_e593 * _e625) * (0.5f - abs((_e626 + -0.19999999f))));
continue;
} else {
break;
}
continuing {
let _e691 = local;
phi_6216_ = _e691;
let _e694 = local_1;
phi_6215_ = _e694;
let _e697 = local_2;
phi_6214_ = _e697;
phi_6213_ = (_e555 + 1i);
}
}
let _e686 = phi_6217_;
return _e686;
}
fn wfSing_f(col: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>, s_1: ptr<function, f32>, vein: ptr<function, f32>) -> vec3<f32> {
let _e497 = (*hue);
let _e498 = (*hue);
let _e505 = (*s_1);
let _e508 = (*col);
(*col) = (_e508 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(1.5f, 1.38f, 1.22f) * mix(vec3<f32>(1f, 1f, 1f), (_e497 / vec3(max(dot(_e498, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.25f))), vec3<f32>(0.14f, 0.14f, 0.14f))), vec3(_e505)));
let _e510 = (*col);
let _e511 = (*hue);
let _e512 = (*hue);
let _e516 = (*vein);
let _e517 = (*s_1);
return mix(_e510, (((_e511 * _e512) * 0.75f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(((_e516 * _e517) * 0.8f)));
}
fn wfWarm_f(k: ptr<function, f32>, s_2: ptr<function, f32>) -> vec3<f32> {
let _e495 = (*k);
if (_e495 < 0.5f) {
let _e498 = given.uPad;
(*s_2) = _e498;
let _e501 = given.uKind[1i];
return _e501;
}
let _e502 = (*k);
if (_e502 < 1.5f) {
let _e505 = given.uDrone;
(*s_2) = _e505;
let _e508 = given.uKind[0i];
return _e508;
}
let _e510 = given.uTexture;
(*s_2) = _e510;
let _e513 = given.uKind[2i];
return _e513;
}
fn noise_ff(p_6: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
let _e499 = (*p_6);
let _e500 = floor(_e499);
let _e501 = (*p_6);
let _e502 = fract(_e501);
f_1 = ((_e502 * _e502) * (vec2<f32>(3f, 3f) - (_e502 * 2f)));
param_34 = _e500;
let _e507 = hash21_f((&param_34));
param_35 = (_e500 + vec2<f32>(1f, 0f));
let _e509 = hash21_f((&param_35));
let _e511 = f_1[0u];
param_36 = (_e500 + vec2<f32>(0f, 1f));
let _e514 = hash21_f((&param_36));
param_37 = (_e500 + vec2<f32>(1f, 1f));
let _e516 = hash21_f((&param_37));
let _e517 = f_1[0u];
let _e520 = f_1[1u];
return mix(mix(_e507, _e509, _e511), mix(_e514, _e516, _e517), _e520);
}
fn wfMarble_f(w_1: ptr<function, vec2<f32>>, k_1: ptr<function, f32>, aa_1: ptr<function, f32>, vein_1: ptr<function, f32>, cloud: ptr<function, f32>) -> vec3<f32> {
var param_38: f32;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var phi_6156_: vec3<f32>;
var phi_6155_: vec3<f32>;
var phi_6152_: vec3<f32>;
var phi_6153_: vec3<f32>;
var phi_6158_: vec3<f32>;
var phi_6159_: vec3<f32>;
let _e520 = wfH[0u];
param_38 = (_e520 * 6.2831855f);
let _e522 = rot_f((&param_38));
let _e523 = (*w_1);
let _e525 = wfH;
let _e528 = ((_e522 * _e523) + (_e525.yz * 60f));
param_39 = (_e528 * 1.7f);
let _e530 = noise_ff((&param_39));
(*cloud) = _e530;
let _e532 = (*cloud);
param_40 = ((_e528 * 4.3f) + vec2((8f * _e532)));
let _e536 = noise_ff((&param_40));
let _e538 = (*cloud);
let _e542 = (((_e528 * vec2<f32>(0.55f, 2.5f)) + (vec2<f32>(0.3f, 1.25f) * _e538)) + (vec2<f32>(0.06f, 0.34f) * _e536));
param_41 = _e542;
let _e543 = noise_ff((&param_41));
let _e545 = abs((_e543 - 0.5f));
param_42 = 0.6f;
let _e546 = rot_f((&param_42));
param_43 = (((_e546 * _e542) * vec2<f32>(2.1f, 2.6f)) + vec2<f32>(11f, 11f));
let _e550 = noise_ff((&param_43));
param_44 = 0.2f;
param_45 = 0f;
param_46 = _e545;
let _e553 = wfStep_f((&param_44), (&param_45), (&param_46));
let _e555 = wfH[1u];
let _e559 = (*aa_1);
param_47 = ((0.006f + ((0.05f * _e555) * _e536)) + _e559);
param_48 = 0f;
param_49 = _e545;
let _e561 = wfStep_f((&param_47), (&param_48), (&param_49));
let _e562 = (*aa_1);
param_50 = (0.03f + (2f * _e562));
param_51 = 0f;
param_52 = abs((_e550 - 0.5f));
let _e565 = wfStep_f((&param_50), (&param_51), (&param_52));
let _e567 = (*cloud);
param_53 = 0.4f;
param_54 = 0.75f;
param_55 = ((_e536 * 0.6f) + (_e567 * 0.4f));
let _e570 = wfStep_f((&param_53), (&param_54), (&param_55));
let _e572 = (*aa_1);
(*vein_1) = (clamp(((_e561 * 0.8f) + ((_e565 * _e570) * 0.5f)), 0f, 1f) * (1f / (1f + (14f * _e572))));
let _e581 = wfH[1u];
let _e583 = (0.82f + (0.36f * _e581));
let _e584 = (*k_1);
if (_e584 < 0.5f) {
let _e586 = (*cloud);
let _e595 = wfH[2u];
let _e597 = (*vein_1);
phi_6155_ = mix((mix(vec3<f32>(0.74f, 0.69f, 0.59f), vec3<f32>(0.6f, 0.585f, 0.55f), vec3(((_e586 * 0.8f) + (0.3f * _e536)))) * _e583), vec3<f32>(0.3f, 0.31f, 0.33f), vec3((((_e553 * 0.35f) * _e595) + (_e597 * 0.6f))));
} else {
let _e602 = (*k_1);
if (_e602 < 1.5f) {
let _e604 = (*cloud);
param_56 = 0.25f;
param_57 = 0.75f;
param_58 = ((0.6f * _e604) + (0.4f * _e536));
let _e608 = wfStep_f((&param_56), (&param_57), (&param_58));
let _e614 = wfH[2u];
let _e616 = (*vein_1);
phi_6156_ = mix((mix(vec3<f32>(0.34f, 0.155f, 0.105f), vec3<f32>(0.46f, 0.27f, 0.175f), vec3(_e608)) * _e583), vec3<f32>(0.66f, 0.53f, 0.42f), vec3((((_e553 * 0.22f) * _e614) + (_e616 * 0.55f))));
} else {
let _e621 = (*cloud);
let _e631 = wfH[2u];
let _e633 = (*vein_1);
phi_6156_ = mix((mix(vec3<f32>(0.022f, 0.035f, 0.032f), vec3<f32>(0.06f, 0.085f, 0.07f), vec3(((_e621 * 0.6f) + ((0.4f * _e536) * _e536)))) * _e583), vec3<f32>(0.36f, 0.4f, 0.35f), vec3((((_e553 * 0.1f) * _e631) + (_e633 * 0.6f))));
}
let _e639 = phi_6156_;
phi_6155_ = _e639;
}
let _e641 = phi_6155_;
let _e644 = given.uOwn[7i];
phi_6158_ = _e641;
if (_e644 > 0f) {
let _e646 = (*k_1);
if (_e646 < 0.5f) {
let _e650 = given.uKind[1i];
phi_6153_ = _e650;
} else {
let _e651 = (*k_1);
if (_e651 < 1.5f) {
let _e655 = given.uKind[0i];
phi_6152_ = _e655;
} else {
let _e658 = given.uKind[2i];
phi_6152_ = _e658;
}
let _e660 = phi_6152_;
phi_6153_ = _e660;
}
let _e662 = phi_6153_;
let _e664 = wfH[1u];
let _e668 = (*cloud);
let _e672 = (*vein_1);
phi_6158_ = mix(_e641, ((((_e662 * _e662) * (0.75f + (0.4f * _e664))) * (0.8f + (0.4f * _e668))) + (_e662 * (0.25f * _e672))), vec3(_e644));
}
let _e679 = phi_6158_;
phi_6159_ = _e679;
if (_e644 < 0f) {
let _e681 = (*k_1);
let _e685 = wfH[1u];
let _e689 = (*cloud);
let _e693 = (*vein_1);
phi_6159_ = mix(_e679, ((((vec3<f32>(0.6f, 0.55f, 0.465f) - vec3((0.07f * _e681))) * (0.72f + (0.4f * _e685))) * (0.8f + (0.35f * _e689))) * (1f - (0.35f * _e693))), vec3(-(_e644)));
}
let _e701 = phi_6159_;
return (_e701 * (0.92f + (0.16f * _e536)));
}
fn wfSq_f(x_1: ptr<function, f32>) -> f32 {
let _e494 = (*x_1);
let _e495 = (*x_1);
return (_e494 * _e495);
}
fn wfOver_f(w_2: ptr<function, vec2<f32>>, gap: ptr<function, f32>, aa_2: ptr<function, f32>) -> vec2<f32> {
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var phi_6151_: f32;
let _e514 = given.uOwn[3i];
let _e515 = abs(_e514);
let _e516 = (*w_2);
param_59 = ((_e516 * 0.42f) + vec2<f32>(50f, 50f));
let _e519 = noise_ff((&param_59));
let _e521 = (*w_2);
param_60 = ((_e521 * 1.3f) + vec2<f32>(8f, 8f));
let _e524 = noise_ff((&param_60));
let _e526 = ((_e519 * 0.65f) + (_e524 * 0.35f));
let _e527 = (*w_2);
param_61 = (_e527 * 23f);
let _e529 = noise_ff((&param_61));
let _e530 = (*w_2);
param_62 = (_e530 * 9f);
let _e532 = noise_ff((&param_62));
if (_e514 > 0f) {
param_63 = 0.14f;
param_64 = 0f;
let _e534 = (*gap);
param_65 = _e534;
let _e535 = wfStep_f((&param_63), (&param_64), (&param_65));
let _e543 = (*aa_2);
param_66 = 0f;
param_67 = (0.07f + _e543);
param_68 = ((((_e526 + (0.18f * _e535)) - (0.05f * _e532)) - 0.82f) + (0.5f * _e515));
let _e545 = wfStep_f((&param_66), (&param_67), (&param_68));
let _e547 = given.uVar;
if (_e547 < 0.5f) {
let _e549 = (*w_2);
let _e551 = (*w_2);
param_69 = (_e551 * 0.8f);
let _e553 = noise_ff((&param_69));
let _e557 = (*aa_2);
phi_6151_ = (sin((dot(_e549, vec2<f32>(7f, 10f)) + (5f * _e553))) / (1f + (9f * _e557)));
} else {
phi_6151_ = 0f;
}
let _e562 = phi_6151_;
let _e571 = (*w_2);
param_70 = ((_e571 * 1.3f) + vec2<f32>(8.1f, 7.92f));
let _e574 = noise_ff((&param_70));
let _e575 = (*w_2);
param_71 = ((_e575 * 1.3f) + vec2<f32>(8f, 8f));
let _e578 = noise_ff((&param_71));
return vec2<f32>((_e545 * clamp((_e515 * 4f), 0f, 1f)), ((((0.85f + (0.13f * _e562)) + (0.1f * (_e529 - 0.5f))) + (0.7f * (_e574 - _e578))) + (0.25f * (_e526 - 0.5f))));
}
let _e586 = (*aa_2);
let _e593 = (*gap);
param_72 = 0f;
param_73 = (0.05f + _e586);
param_74 = ((((((0.03f + ((0.34f * _e526) * _e526)) * _e515) * 1.3f) - max(_e593, -0.02f)) + (0.06f * (_e532 - 0.5f))) + ((0.09f * _e515) * (_e529 - 0.6f)));
let _e603 = wfStep_f((&param_72), (&param_73), (&param_74));
return vec2<f32>((_e603 * clamp((_e515 * 4f), 0f, 1f)), ((0.35f + ((0.9f * _e529) * _e532)) + (0.5f * _e532)));
}
fn wfKind_f() -> f32 {
var phi_6160_: f32;
let _e494 = wfH[2u];
if (_e494 > 0.955f) {
let _e496 = wfK;
let _e497 = (_e496 + 1f);
phi_6160_ = (_e497 - (floor((_e497 / 3f)) * 3f));
} else {
let _e502 = wfK;
phi_6160_ = _e502;
}
let _e504 = phi_6160_;
return _e504;
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_75: vec2<f32>;
var param_76: vec2<f32>;
let _e496 = (*p_7);
param_75 = _e496;
let _e497 = hash21_f((&param_75));
let _e498 = (*p_7);
param_76 = ((_e498 + vec2(_e497)) + vec2<f32>(17.3f, 17.3f));
let _e502 = hash21_f((&param_76));
return vec2<f32>(_e497, _e502);
}
fn wfLaid_f(w_3: ptr<function, vec2<f32>>) {
var param_77: vec2<f32>;
var id: vec2<f32>;
var gu: vec2<f32>;
var q_3: vec2<f32>;
var u: vec2<f32>;
var param_78: f32;
var c_6: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var f_2: vec2<f32>;
var e_1: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var phi_6057_: f32;
var phi_6060_: f32;
var phi_612_: bool;
var phi_6110_: f32;
var phi_6097_: vec2<f32>;
var phi_6092_: vec2<f32>;
var phi_6082_: vec2<f32>;
var phi_6083_: vec2<f32>;
var phi_832_: bool;
var phi_6064_: vec2<f32>;
var phi_6061_: i32;
var phi_6080_: f32;
var phi_6079_: f32;
var phi_6077_: i32;
var phi_6133_: vec2<f32>;
var phi_6144_: f32;
var phi_6134_: vec2<f32>;
var phi_6062_: i32;
var phi_6069_: f32;
var phi_6068_: f32;
var phi_6065_: i32;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
var phi_6142_: f32;
var phi_6141_: f32;
var local_5: vec2<f32>;
var local_6: vec2<f32>;
var phi_6115_: f32;
var phi_6095_: vec2<f32>;
var phi_6111_: f32;
var phi_6098_: vec2<f32>;
var phi_6093_: vec2<f32>;
var phi_6109_: f32;
var phi_6096_: vec2<f32>;
var phi_6091_: vec2<f32>;
var phi_6116_: vec2<f32>;
var local_7: vec2<f32>;
var local_8: f32;
var local_9: f32;
var local_10: vec2<f32>;
var local_11: f32;
var local_12: f32;
let _e513 = (*w_3);
param_77 = ((_e513 * 0.3f) + vec2<f32>(30f, 30f));
let _e516 = noise_ff((&param_77));
let _e518 = (0.02f + (0.96f * _e516));
let _e521 = given.uOwn[0i];
let _e522 = abs(_e521);
let _e525 = given.uOwn[1i];
let _e526 = abs(_e525);
id = vec2<f32>(0f, 0f);
gu = vec2<f32>(1f, 0f);
phi_6057_ = 9f;
if ((_e526 < 1f) && (_e526 > 0f)) {
phi_6057_ = (abs((_e526 - _e518)) * 2.2f);
}
let _e534 = phi_6057_;
phi_6060_ = _e534;
if ((_e522 < 1f) && (_e522 > 0f)) {
phi_6060_ = min(_e534, (abs((_e522 - _e518)) * 2.2f));
}
let _e543 = phi_6060_;
let _e544 = (_e526 > _e518);
phi_612_ = _e544;
if _e544 {
phi_612_ = (_e525 > 0f);
}
let _e547 = phi_612_;
if _e547 {
let _e548 = (*w_3);
let _e549 = (_e548 - vec2<f32>(0.4f, 0.5f));
q_3 = _e549;
let _e550 = length(_e549);
let _e552 = ((_e550 * 1.0526316f) + 0.5f);
let _e553 = floor(_e552);
let _e555 = max((6f * _e553), 1f);
let _e557 = q_3[1u];
let _e559 = q_3[0u];
let _e564 = (_e553 * 0.137f);
let _e567 = (fract((((atan2(_e557, (_e559 + 0.00001f)) * 0.15915494f) + 0.5f) + _e564)) * _e555);
let _e568 = floor(_e567);
gu = (_e549 / vec2(max(_e550, 0.001f)));
let _e576 = gu[1u];
let _e579 = gu[0u];
u = vec2<f32>((_e552 - _e553), (_e567 - _e568));
let _e589 = (((((_e568 + 0.5f) / _e555) - 0.5f) - _e564) * 6.2831855f);
wfMid = (vec2<f32>(0.4f, 0.5f) + (vec2<f32>(cos(_e589), sin(_e589)) * (0.95f * _e553)));
let _e596 = (_e553 + _e568);
wfK = (_e596 - (floor((_e596 / 3f)) * 3f));
id = vec2<f32>(_e553, _e568);
phi_6110_ = 9f;
phi_6097_ = vec2<f32>(-(_e576), _e579);
phi_6092_ = vec2<f32>(0.95f, max(((6.2831855f * _e550) / _e555), 0.1f));
if (_e553 < 0.5f) {
u = (vec2<f32>(0.5f, 0.5f) + (_e549 * vec2<f32>(1.0526316f, 1.0526316f)));
gu = vec2<f32>(1f, 0f);
phi_6110_ = (0.475f - _e550);
phi_6097_ = vec2<f32>(0f, 1f);
phi_6092_ = vec2<f32>(0.95f, 0.95f);
}
let _e607 = phi_6110_;
let _e609 = phi_6097_;
let _e611 = phi_6092_;
phi_6109_ = _e607;
phi_6096_ = _e609;
phi_6091_ = _e611;
} else {
if _e544 {
param_78 = 0.785f;
let _e612 = rot_f((&param_78));
let _e613 = (*w_3);
let _e615 = ((_e612 * _e613) * 1.45f);
let _e616 = floor(_e615);
c_6 = _e616;
let _e618 = c_6[0u];
let _e620 = c_6[1u];
let _e621 = (_e618 - _e620);
let _e625 = (_e621 - (floor((_e621 / 4f)) * 4f));
let _e626 = (_e625 < 1.5f);
let _e628 = select(vec2<f32>(1f, 2f), vec2<f32>(2f, 1f), vec2(_e626));
if ((_e625 < 0.5f) || (_e625 > 2.5f)) {
phi_6083_ = _e616;
} else {
if _e626 {
phi_6082_ = (_e616 - vec2<f32>(1f, 0f));
} else {
phi_6082_ = (_e616 - vec2<f32>(0f, 1f));
}
let _e635 = phi_6082_;
phi_6083_ = _e635;
}
let _e637 = phi_6083_;
id = _e637;
u = ((_e615 - _e637) / _e628);
param_79 = 0.785f;
let _e642 = rot_f((&param_79));
wfMid = (((_e637 + (_e628 * 0.5f)) * _e642) * vec2<f32>(0.6896551f, 0.6896551f));
param_80 = 0.785f;
let _e645 = rot_f((&param_80));
let _e646 = gu;
gu = (_e646 * _e645);
param_81 = 0.785f;
let _e648 = rot_f((&param_81));
let _e651 = id;
param_82 = (_e651 + vec2<f32>(3f, 3f));
let _e653 = hash21_f((&param_82));
wfK = floor((_e653 * 2.99f));
if (_e625 > 1.5f) {
let _e657 = id;
id = (_e657 + vec2<f32>(50f, 50f));
}
phi_6111_ = 9f;
phi_6098_ = (vec2<f32>(0f, 1f) * _e648);
phi_6093_ = (_e628 * vec2<f32>(0.6896551f, 0.6896551f));
} else {
let _e659 = (_e522 > _e518);
phi_832_ = _e659;
if _e659 {
phi_832_ = (_e521 > 0f);
}
let _e662 = phi_832_;
if _e662 {
let _e663 = (*w_3);
let _e665 = floor((_e663 * vec2<f32>(0.7692308f, 0.7692308f)));
id = _e665;
let _e666 = (*w_3);
u = ((_e666 * vec2<f32>(0.7692308f, 0.7692308f)) - _e665);
wfMid = ((_e665 + vec2<f32>(0.5f, 0.5f)) * 1.3f);
let _e672 = id[0u];
let _e674 = id[1u];
let _e675 = (_e672 + _e674);
wfK = (2f * (_e675 - (floor((_e675 / 2f)) * 2f)));
phi_6115_ = 9f;
phi_6095_ = vec2<f32>(1.3f, 1.3f);
} else {
if _e659 {
let _e681 = (*w_3);
let _e682 = (_e681 * vec2<f32>(0.8f, 0.8f));
phi_6064_ = vec2<f32>(0f, 0f);
phi_6061_ = -1i;
phi_6080_ = 9f;
loop {
let _e685 = phi_6064_;
let _e687 = phi_6061_;
let _e689 = phi_6080_;
local_3 = _e685;
local_4 = _e685;
local_5 = _e685;
local_6 = _e685;
if (_e687 <= 1i) {
phi_6079_ = _e689;
phi_6077_ = -1i;
phi_6133_ = _e685;
loop {
let _e692 = phi_6079_;
let _e694 = phi_6077_;
let _e696 = phi_6133_;
local_7 = _e696;
local_8 = _e692;
if (_e694 <= 1i) {
let _e701 = (floor(_e682) + vec2<f32>(f32(_e694), f32(_e687)));
param_83 = (_e701 + vec2<f32>(17f, 17f));
let _e704 = hash22_f((&param_83));
let _e708 = (((_e701 + vec2<f32>(0.5f, 0.5f)) + ((_e704 - vec2<f32>(0.5f, 0.5f)) * 0.75f)) - _e682);
let _e709 = dot(_e708, _e708);
phi_6144_ = _e692;
phi_6134_ = _e696;
if (_e709 < _e692) {
id = _e701;
phi_6144_ = _e709;
phi_6134_ = _e708;
}
let _e712 = phi_6144_;
let _e714 = phi_6134_;
local_9 = _e712;
local_10 = _e714;
continue;
} else {
break;
}
continuing {
let _e880 = local_9;
phi_6079_ = _e880;
phi_6077_ = (_e694 + 1i);
let _e884 = local_10;
phi_6133_ = _e884;
}
}
continue;
} else {
break;
}
continuing {
let _e873 = local_7;
phi_6064_ = _e873;
phi_6061_ = (_e687 + 1i);
let _e877 = local_8;
phi_6080_ = _e877;
}
}
phi_6062_ = -2i;
phi_6069_ = 9f;
loop {
let _e718 = phi_6062_;
let _e720 = phi_6069_;
local_12 = _e720;
if (_e718 <= 2i) {
phi_6068_ = _e720;
phi_6065_ = -2i;
loop {
let _e723 = phi_6068_;
let _e725 = phi_6065_;
local_11 = _e723;
if (_e725 <= 2i) {
let _e727 = id;
let _e731 = (_e727 + vec2<f32>(f32(_e725), f32(_e718)));
param_84 = (_e731 + vec2<f32>(17f, 17f));
let _e734 = hash22_f((&param_84));
let _e738 = (((_e731 + vec2<f32>(0.5f, 0.5f)) + ((_e734 - vec2<f32>(0.5f, 0.5f)) * 0.75f)) - _e682);
let _e740 = local_3;
let _e741 = (_e738 - _e740);
if (dot(_e741, _e741) < 0.0001f) {
phi_6141_ = _e723;
continue;
}
let _e745 = local_4;
let _e748 = normalize(_e741);
let _e750 = (dot(((_e738 + _e745) * 0.5f), _e748) * 1.25f);
phi_6142_ = _e723;
if (_e750 < _e723) {
wfOut = (-(_e748) * 1.1547f);
phi_6142_ = _e750;
}
let _e755 = phi_6142_;
phi_6141_ = _e755;
continue;
} else {
break;
}
continuing {
let _e757 = phi_6141_;
phi_6068_ = _e757;
phi_6065_ = (_e725 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_6062_ = (_e718 + 1i);
let _e890 = local_11;
phi_6069_ = _e890;
}
}
let _e761 = local_5;
u = clamp((vec2<f32>(0.5f, 0.5f) - (_e761 * 0.62f)), vec2<f32>(0.02f, 0.02f), vec2<f32>(0.98f, 0.98f));
let _e765 = (*w_3);
let _e767 = local_6;
wfMid = (_e765 + (_e767 * 1.25f));
let _e770 = id;
param_85 = (_e770 + vec2<f32>(5f, 5f));
let _e772 = hash21_f((&param_85));
wfK = floor((_e772 * 2.99f));
} else {
let _e775 = wfEdge;
wfEdge = min(_e775, _e543);
return;
}
let _e901 = local_12;
phi_6115_ = _e901;
phi_6095_ = vec2<f32>(2f, 2f);
}
let _e778 = phi_6115_;
let _e780 = phi_6095_;
phi_6111_ = _e778;
phi_6098_ = vec2<f32>(0f, 1f);
phi_6093_ = _e780;
}
let _e782 = phi_6111_;
let _e784 = phi_6098_;
let _e786 = phi_6093_;
phi_6109_ = _e782;
phi_6096_ = _e784;
phi_6091_ = _e786;
}
let _e788 = phi_6109_;
let _e790 = phi_6096_;
let _e792 = phi_6091_;
let _e793 = u;
wfUV = _e793;
let _e794 = gu;
wfGu = (_e794 / _e792);
wfGv = (_e790 / _e792);
let _e798 = (vec2<f32>(1f, 1f) - _e793);
f_2 = ((_e793 * 4f) * _e798);
e_1 = (min(_e793, _e798) * _e792);
let _e802 = wfGu;
let _e804 = u[0u];
let _e809 = f_2[1u];
let _e811 = wfGv;
let _e813 = u[1u];
let _e818 = f_2[0u];
wfDish = ((((_e802 * (1f - (2f * _e804))) * _e809) + ((_e811 * (1f - (2f * _e813))) * _e818)) * -4f);
let _e823 = e_1[0u];
let _e825 = e_1[1u];
wfEdge = min(_e823, _e825);
if (_e788 < 8f) {
wfEdge = _e788;
} else {
let _e828 = e_1[0u];
let _e829 = e_1[1u];
if (_e828 < _e829) {
let _e831 = gu;
let _e832 = u[0u];
phi_6116_ = (_e831 * sign((0.5f - _e832)));
} else {
let _e836 = u[1u];
phi_6116_ = (_e790 * sign((0.5f - _e836)));
}
let _e841 = phi_6116_;
wfOut = (_e841 * 1.1547f);
}
let _e843 = wfEdge;
wfEdge = min(_e843, _e543);
let _e845 = id;
param_86 = ((_e845 * 0.731f) + vec2<f32>(43.1f, 43.1f));
let _e848 = hash21_f((&param_86));
let _e849 = id;
param_87 = (_e849 + vec2((_e848 * 9.7f)));
let _e853 = hash21_f((&param_87));
let _e854 = id;
param_88 = (((_e854 * 1.37f) + vec2((_e848 * 31.1f))) + vec2<f32>(5f, 5f));
let _e860 = hash21_f((&param_88));
wfH = vec3<f32>(_e848, _e853, _e860);
return;
}
fn wfStone_f(w_4: ptr<function, vec2<f32>>) {
var param_89: vec2<f32>;
var u_1: vec2<f32>;
var f_3: vec2<f32>;
var e_2: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var phi_6148_: vec2<f32>;
var phi_6146_: vec2<f32>;
var phi_6147_: vec2<f32>;
var phi_6145_: vec2<f32>;
var phi_6149_: vec2<f32>;
var phi_1325_: bool;
let _e502 = (*w_4);
param_89 = _e502;
let _e503 = wfBox_f((&param_89));
wfMid = _e503;
let _e504 = (*w_4);
let _e505 = wfMid;
let _e506 = (_e504 - _e505);
let _e507 = dot(_e506, vec2<f32>(0.8660254f, 0.5f));
let _e508 = dot(_e506, vec2<f32>(-0.8660254f, 0.5f));
let _e509 = dot(_e506, vec2<f32>(0f, -1f));
wfK = 0f;
if ((_e507 < _e508) && (_e507 < _e509)) {
wfK = 1f;
phi_6147_ = vec2<f32>(0f, -1f);
phi_6145_ = vec2<f32>(-0.8660254f, 0.5f);
} else {
phi_6148_ = vec2<f32>(-0.8660254f, 0.5f);
phi_6146_ = vec2<f32>(0.8660254f, 0.5f);
if (_e508 < _e509) {
wfK = 2f;
phi_6148_ = vec2<f32>(0.8660254f, 0.5f);
phi_6146_ = vec2<f32>(0f, -1f);
}
let _e515 = phi_6148_;
let _e517 = phi_6146_;
phi_6147_ = _e515;
phi_6145_ = _e517;
}
let _e519 = phi_6147_;
let _e521 = phi_6145_;
wfGu = ((_e521 + (_e519 * 0.5f)) * 1.333333f);
wfGv = ((_e519 + (_e521 * 0.5f)) * 1.333333f);
let _e528 = wfGu;
let _e530 = wfGv;
wfUV = vec2<f32>(dot(_e506, _e528), dot(_e506, _e530));
let _e533 = wfUV;
u_1 = _e533;
let _e535 = (vec2<f32>(1f, 1f) - _e533);
f_3 = ((_e533 * 4f) * _e535);
e_2 = (min(_e533, _e535) * 0.8660254f);
let _e539 = wfGu;
let _e541 = u_1[0u];
let _e546 = f_3[1u];
let _e548 = wfGv;
let _e550 = u_1[1u];
let _e555 = f_3[0u];
wfDish = ((((_e539 * (1f - (2f * _e541))) * _e546) + ((_e548 * (1f - (2f * _e550))) * _e555)) * -4f);
let _e560 = e_2[0u];
let _e562 = e_2[1u];
wfEdge = min(_e560, _e562);
let _e564 = e_2[0u];
let _e565 = e_2[1u];
if (_e564 < _e565) {
let _e567 = wfGu;
let _e568 = u_1[0u];
phi_6149_ = (_e567 * sign((0.5f - _e568)));
} else {
let _e572 = wfGv;
let _e573 = u_1[1u];
phi_6149_ = (_e572 * sign((0.5f - _e573)));
}
let _e578 = phi_6149_;
wfOut = _e578;
let _e579 = wfMid;
let _e584 = wfK;
let _e587 = ((floor(((_e579 * vec2<f32>(1.1547005f, 0.6666667f)) + vec2<f32>(0.5f, 0.5f))) + vec2<f32>(40f, 40f)) + vec2((100f * _e584)));
param_90 = ((_e587 * 0.731f) + vec2<f32>(3.1f, 3.1f));
let _e590 = hash21_f((&param_90));
param_91 = (_e587 + vec2((_e590 * 9.7f)));
let _e594 = hash21_f((&param_91));
param_92 = (((_e587 * 1.37f) + vec2((_e590 * 31.1f))) + vec2<f32>(5f, 5f));
let _e600 = hash21_f((&param_92));
wfH = vec3<f32>(_e590, _e594, _e600);
let _e604 = given.uOwn[0i];
let _e605 = (_e604 != 0f);
phi_1325_ = _e605;
if !(_e605) {
let _e609 = given.uOwn[1i];
phi_1325_ = (_e609 != 0f);
}
let _e612 = phi_1325_;
if _e612 {
let _e613 = (*w_4);
param_93 = _e613;
wfLaid_f((&param_93));
}
let _e616 = given.uOwn[2i];
if (_e616 > 0f) {
let _e618 = wfUV;
let _e621 = abs(((_e618 * 2f) - vec2<f32>(1f, 1f)));
let _e622 = (_e621 * _e621);
let _e626 = wfGu;
let _e628 = wfGv;
let _e632 = wfEdge;
let _e633 = wfEdge;
wfEdge = mix(_e632, min(_e633, (((1f - sqrt((dot(_e622, _e622) + 0.00001f))) * (0.5f / (length(_e626) + length(_e628)))) * 1.1f)), _e616);
}
return;
}
fn wfRain_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var g: vec2<f32>;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var u_2: vec2<f32>;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var over: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: vec3<f32>;
var param_177: vec3<f32>;
var param_178: f32;
var ring: vec3<f32>;
var param_179: f32;
var param_180: f32;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var pc: vec4<f32>;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: vec2<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var lf: vec3<f32>;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec3<f32>;
var phi_6218_: vec2<f32>;
var phi_6219_: f32;
var phi_6223_: f32;
var phi_6224_: f32;
var phi_6226_: f32;
var phi_6229_: vec3<f32>;
var phi_6236_: vec3<f32>;
var phi_6232_: f32;
var phi_6234_: vec2<f32>;
var phi_6238_: vec3<f32>;
var phi_6239_: vec3<f32>;
var phi_6252_: vec3<f32>;
var phi_6240_: i32;
var phi_6290_: f32;
var phi_6284_: f32;
var phi_6241_: i32;
var phi_6303_: f32;
var phi_6289_: f32;
var phi_6283_: f32;
var phi_6248_: vec3<f32>;
var phi_6266_: f32;
var phi_6285_: f32;
var phi_6293_: vec3<f32>;
var phi_6292_: i32;
var phi_6294_: vec2<f32>;
var phi_6295_: vec2<f32>;
var phi_6296_: vec2<f32>;
var local_13: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: vec3<f32>;
let _e667 = given.uRes[1u];
let _e670 = given.uSpace;
let _e676 = given.uOwn[6i];
let _e679 = ((4.3f + (0.8f * (_e670 - 0.5f))) * exp2((_e676 * 0.9f)));
let _e682 = given.uOwn[5i];
let _e683 = max(_e682, 0f);
let _e686 = given.uOwn[4i];
let _e688 = max(-(_e686), 0f);
let _e689 = (*p_8);
let _e691 = given.uTime;
let _e698 = (_e689 + (vec2<f32>(sin((_e691 * 0.021f)), cos((_e691 * 0.017f))) * 0.02f));
g = _e698;
param_94 = 0.21f;
let _e699 = rot_f((&param_94));
let _e702 = (((_e699 * _e698) * _e679) + vec2<f32>(0.3f, 0.55f));
let _e703 = ((1f / _e667) * _e679);
let _e704 = (_e683 > 0f);
phi_6218_ = _e702;
if _e704 {
let _e706 = (_e698 * 7f);
param_95 = (_e706 + vec2((_e691 * 0.17f)));
let _e710 = noise_ff((&param_95));
param_96 = ((_e706 - vec2((_e691 * 0.15f))) + vec2<f32>(30f, 30f));
let _e716 = noise_ff((&param_96));
phi_6218_ = (_e702 + (vec2<f32>((_e710 - 0.5f), (_e716 - 0.5f)) * (_e683 * 0.09f)));
}
let _e722 = phi_6218_;
param_97 = _e722;
wfStone_f((&param_97));
let _e723 = wfUV;
u_2 = _e723;
let _e724 = wfKind_f();
param_98 = ((_e722 * 0.5f) + vec2<f32>(9f, 9f));
let _e727 = noise_ff((&param_98));
param_99 = ((_e722 * 1.6f) + vec2<f32>(2f, 2f));
let _e730 = noise_ff((&param_99));
let _e732 = wfH;
param_100 = ((_e722 * 5f) + (_e732.xy * 30f));
let _e736 = noise_ff((&param_100));
let _e737 = (_e722 * 21f);
param_101 = _e737;
let _e738 = noise_ff((&param_101));
let _e740 = g[1u];
let _e742 = g[0u];
let _e746 = g[0u];
let _e751 = (((_e740 - (0.55f * _e742)) + 0.1f) - (0.13f * sin(((_e746 * 3.3f) + 0.8f))));
let _e760 = wfH[2u];
let _e761 = wfH[2u];
let _e762 = (_e760 * _e761);
let _e764 = u_2[0u];
let _e766 = u_2[1u];
let _e768 = u_2[0u];
let _e770 = u_2[1u];
param_102 = 0.62f;
param_103 = 0.9f;
param_104 = _e736;
let _e774 = wfStep_f((&param_102), (&param_103), (&param_104));
let _e781 = wfH[0u];
param_105 = 0.8f;
param_106 = 0.98f;
param_107 = ((_e781 * max((_e764 * _e766), ((1f - _e768) * (1f - _e770)))) + (0.12f * _e736));
let _e785 = wfStep_f((&param_105), (&param_106), (&param_107));
let _e790 = given.uOwn[2i];
let _e794 = wfEdge;
let _e798 = (((_e794 - (((_e774 * (0.015f + (((0.07f * _e762) * _e762) * _e762))) + (0.08f * _e785)) + (0.03f * max(_e790, 0f)))) - 0.014f) - (0.012f * _e736));
let _e799 = (_e703 * 0.9f);
let _e800 = (_e703 * -0.9f);
param_108 = _e800;
param_109 = _e799;
param_110 = _e798;
let _e801 = wfStep_f((&param_108), (&param_109), (&param_110));
let _e803 = wfH[1u];
let _e805 = wfH[0u];
param_111 = -0.02f;
param_112 = 0.26f;
param_113 = _e798;
let _e808 = wfStep_f((&param_111), (&param_112), (&param_113));
let _e810 = (fract(((_e803 * 7.13f) + _e805)) - 0.5f);
let _e811 = (0.8f * _e810);
let _e813 = (0.26f * _e808);
let _e818 = (_e730 - 0.5f);
let _e821 = (_e736 - 0.5f);
let _e825 = given.uLow;
if (_e682 < 0f) {
phi_6219_ = (0.9f * _e682);
} else {
phi_6219_ = (1.3f * _e683);
}
let _e833 = phi_6219_;
let _e835 = (((((((0.66f * (exp(((-(_e751) * _e751) * 9f)) * (0.55f + (0.8f * _e727)))) + _e811) + _e813) + (0.35f * (_e727 - 0.5f))) + (0.32f * _e818)) + (0.05f * _e821)) + (((0.08f * (_e825 - 0.2f)) - 0.58f) + _e833));
let _e836 = (_e790 > 0f);
if _e836 {
phi_6223_ = (_e835 - (_e790 * ((0.5f * _e808) - 0.22f)));
} else {
let _e842 = u_2[0u];
let _e844 = u_2[0u];
let _e847 = u_2[1u];
let _e849 = u_2[1u];
phi_6223_ = (_e835 - ((_e790 * 0.3f) * (((((16f * _e842) * (1f - _e844)) * _e847) * (1f - _e849)) - 0.4f)));
}
let _e856 = phi_6223_;
over = vec2<f32>(0f, 0f);
let _e859 = given.uOwn[3i];
let _e860 = (_e859 != 0f);
phi_6224_ = _e856;
if _e860 {
param_114 = _e722;
param_115 = _e798;
param_116 = _e703;
let _e861 = wfOver_f((&param_114), (&param_115), (&param_116));
over = _e861;
let _e863 = over[0u];
phi_6224_ = (_e856 - (_e863 * 0.8f));
}
let _e867 = phi_6224_;
param_117 = (-0.006f - _e703);
param_118 = (0.012f + _e703);
param_119 = _e867;
let _e876 = wfStep_f((&param_117), (&param_118), (&param_119));
param_120 = _e800;
param_121 = _e799;
param_122 = (_e798 - 0.004f);
let _e878 = wfStep_f((&param_120), (&param_121), (&param_122));
param_123 = 0.02f;
param_124 = 0.22f;
param_125 = ((((_e867 - _e813) + 0.26f) - _e811) + (0.8f * min(_e810, 0f)));
let _e879 = wfStep_f((&param_123), (&param_124), (&param_125));
let _e882 = (_e876 * max(_e878, (0.62f * _e879)));
phi_6226_ = _e882;
if _e704 {
param_126 = 0.1f;
param_127 = 0.9f;
param_128 = _e683;
let _e883 = wfStep_f((&param_126), (&param_127), (&param_128));
phi_6226_ = mix(_e882, 1f, _e883);
}
let _e886 = phi_6226_;
param_129 = ((_e867 - 0.03f) * 30f);
let _e889 = wfSq_f((&param_129));
let _e892 = (exp(-(_e889)) * _e886);
param_130 = _e722;
param_131 = _e724;
param_132 = _e703;
let _e893 = wfMarble_f((&param_130), (&param_131), (&param_132), (&param_133), (&param_134));
let _e894 = param_133;
let _e895 = param_134;
param_135 = _e724;
let _e896 = wfWarm_f((&param_135), (&param_136));
let _e897 = param_136;
param_137 = _e893;
param_138 = _e896;
param_139 = _e897;
param_140 = _e894;
let _e898 = wfSing_f((&param_137), (&param_138), (&param_139), (&param_140));
let _e901 = given.uKind[3i];
let _e904 = given.uPhrase;
param_141 = 0.25f;
param_142 = -0.35f;
param_143 = ((_e867 + (0.5f * _e818)) + (0.12f * _e821));
let _e919 = wfStep_f((&param_141), (&param_142), (&param_143));
param_144 = 0.45f;
param_145 = 0.7f;
param_146 = _e730;
let _e925 = wfStep_f((&param_144), (&param_145), (&param_146));
param_147 = 0f;
param_148 = 0.1f;
param_149 = _e798;
let _e931 = wfStep_f((&param_147), (&param_148), (&param_149));
let _e936 = mix((mix(vec3<f32>(0.05f, 0.042f, 0.033f), vec3<f32>(0.055f, 0.075f, 0.025f), vec3(_e925)) * (0.6f + (0.8f * _e738))), ((mix(((_e898 + (((_e901 * _e894) * _e904) * 0.3f)) * (0.85f + ((0.3f * _e736) * _e738))), vec3<f32>(0.26f, 0.25f, 0.22f), vec3((0.22f * _e895))) * (mix(0.4f, 1f, _e919) * (1f - (0.35f * _e886)))) * (0.72f + (0.28f * _e931))), vec3(_e801));
phi_6236_ = _e936;
if _e860 {
if (_e859 > 0f) {
let _e939 = over[1u];
phi_6229_ = (vec3<f32>(0.78f, 0.8f, 0.84f) * _e939);
} else {
let _e942 = over[1u];
phi_6229_ = (vec3<f32>(0.06f, 0.1f, 0.025f) * _e942);
}
let _e945 = phi_6229_;
let _e947 = over[0u];
phi_6236_ = mix(_e936, _e945, vec3(_e947));
}
let _e951 = phi_6236_;
let _e952 = wfH;
let _e956 = wfDish;
let _e959 = wfOut;
param_150 = 0.06f;
param_151 = 0f;
param_152 = _e798;
let _e961 = wfStep_f((&param_150), (&param_151), (&param_152));
param_153 = (_e737 + vec2<f32>(7.3f, 7.3f));
let _e966 = noise_ff((&param_153));
let _e970 = (((((_e952.xy - vec2<f32>(0.5f, 0.5f)) * 0.14f) + (_e956 * 0.03f)) + (((_e959 * 0.866f) * _e961) * 0.35f)) + ((vec2<f32>(_e738, _e966) - vec2<f32>(0.5f, 0.5f)) * 0.12f));
phi_6234_ = _e970;
if (_e790 != 0f) {
let _e972 = wfDish;
if _e836 {
phi_6232_ = (-0.22f * _e790);
} else {
phi_6232_ = (-0.12f * _e790);
}
let _e976 = phi_6232_;
phi_6234_ = (_e970 + (_e972 * _e976));
}
let _e980 = phi_6234_;
let _e982 = over[0u];
let _e990 = max((1f + (dot(-((_e980 * (1f - (0.8f * _e982)))), vec2<f32>(-0.75f, 0.66f)) * 1.5f)), 0.15f);
let _e994 = g[0u];
let _e997 = g[1u];
let _e1002 = given.uCue;
let _e1007 = given.uLoop;
param_154 = 0.17f;
param_155 = 0.07f;
param_156 = (abs(((dot(_e698, vec2<f32>(-0.5f, 0.866f)) - 0.16f) + ((((1.4f * _e1002) * (1f - _e1002)) + (0.1f * (0.5f - (0.5f * cos((6.2831855f * _e1007)))))) + (0.05f * sin((_e691 * 0.03f)))))) + (0.05f * _e818));
let _e1024 = wfStep_f((&param_154), (&param_155), (&param_156));
let _e1028 = given.uLevel;
let _e1031 = (_e1024 * ((0.6f + (0.7f * _e1002)) + (0.25f * _e1028)));
let _e1035 = (((((_e951 * vec3<f32>(0.8f, 0.88f, 1f)) * 0.78f) * _e990) * ((0.85f - (0.35f * _e994)) + (0.5f * _e997))) * (vec3<f32>(1f, 1f, 1f) + ((vec3<f32>(1.5f, 1f, 0.52f) * _e1031) * _e990)));
phi_6239_ = _e1035;
if (_e686 != 0f) {
phi_6238_ = _e1035;
if (_e686 > 0f) {
param_157 = (_e698 * 3f);
let _e1039 = noise_ff((&param_157));
let _e1043 = (_e698 + vec2((0.03f * (_e1039 - 0.5f))));
param_158 = -0.5f;
let _e1044 = rot_f((&param_158));
param_159 = (_e1044 * (_e1043 - vec2<f32>(-1.05f, -0.62f)));
param_160 = 2f;
param_161 = 0.085f;
param_162 = 1f;
param_163 = 0.012f;
let _e1047 = wfBranch_f((&param_159), (&param_160), (&param_161), (&param_162), (&param_163));
param_164 = -0.95f;
let _e1048 = rot_f((&param_164));
param_165 = (_e1048 * (_e1043 - vec2<f32>(-0.6f, -0.8f)));
param_166 = 1.6f;
param_167 = 0.06f;
param_168 = 23f;
param_169 = 0.012f;
let _e1051 = wfBranch_f((&param_165), (&param_166), (&param_167), (&param_168), (&param_169));
param_170 = -0.08f;
let _e1053 = rot_f((&param_170));
param_171 = (_e1053 * (_e1043 - vec2<f32>(-1.2f, -0.3f)));
param_172 = 1.9f;
param_173 = 0.045f;
param_174 = 9f;
param_175 = 0.012f;
let _e1056 = wfBranch_f((&param_171), (&param_172), (&param_173), (&param_174), (&param_175));
phi_6238_ = (_e1035 * mix(vec3<f32>(1f, 1f, 1f), ((vec3<f32>(1.9f, 1.62f, 1.22f) * mix(1f, 0.2f, max(max(_e1047, _e1051), _e1056))) * _e990), vec3(_e686)));
}
let _e1065 = phi_6238_;
phi_6239_ = (_e1065 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.13f, 0.17f, 0.25f) * (0.6f + (0.8f * _e990))), vec3(_e688)));
}
let _e1073 = phi_6239_;
phi_6252_ = _e1073;
if _e704 {
let _e1074 = (_e698 * 5.5f);
param_176 = vec3<f32>(_e1074.x, _e1074.y, (_e691 * 0.12f));
let _e1079 = noise_f((&param_176));
let _e1081 = ((_e1074 * 1.7f) + vec2<f32>(9f, 9f));
param_177 = vec3<f32>(_e1081.x, _e1081.y, (_e691 * 0.15f));
let _e1086 = noise_f((&param_177));
param_178 = max((1f - (abs(((_e1079 + (0.5f * _e1086)) - 0.75f)) * 3f)), 0f);
let _e1094 = wfSq_f((&param_178));
let _e1097 = given.uMid;
phi_6252_ = (_e1073 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.78f, 1f, 0.98f) * (1.3f + ((5.5f * _e1094) * (0.6f + (0.5f * _e1097))))), vec3(_e683)));
}
let _e1107 = phi_6252_;
ring = vec3<f32>(0f, 0f, 0f);
phi_6240_ = 0i;
loop {
let _e1109 = phi_6240_;
if (_e1109 < 3i) {
let _e1112 = f32(_e1109);
let _e1114 = ((_e691 * 0.1369863f) + (_e1112 * 0.37f));
let _e1116 = fract(_e1114);
param_179 = (floor(_e1114) + (_e1112 * 31f));
let _e1119 = hash11_f((&param_179));
let _e1123 = given.uRes[0u];
let _e1126 = ((_e1119 - 0.5f) * min((_e1123 / _e667), 1.7f));
param_180 = (1f - _e1116);
let _e1138 = wfSq_f((&param_180));
param_181 = _e698;
param_182 = vec2<f32>(_e1126, (((0.55f * _e1126) - 0.1f) + (0.13f * sin(((_e1126 * 3.3f) + 0.8f)))));
param_183 = _e1116;
param_184 = 0.5f;
param_185 = ((clamp((_e1116 * 20f), 0f, 1f) * _e1138) * 0.45f);
let _e1141 = wfRing_f((&param_181), (&param_182), (&param_183), (&param_184), (&param_185));
let _e1142 = ring;
ring = (_e1142 + _e1141);
continue;
} else {
break;
}
continuing {
phi_6240_ = (_e1109 + 1i);
}
}
param_186 = 0.85f;
param_187 = 1f;
param_188 = fract((_e691 * 0.33333334f));
let _e1147 = wfStep_f((&param_186), (&param_187), (&param_188));
let _e1149 = given.uHits;
phi_6289_ = 0f;
phi_6283_ = 0f;
if (_e1149 > 0.004f) {
phi_6290_ = 0f;
phi_6284_ = 0f;
phi_6241_ = 0i;
loop {
let _e1152 = phi_6290_;
let _e1154 = phi_6284_;
let _e1156 = phi_6241_;
local_16 = _e1152;
local_17 = _e1154;
if (_e1156 < 2i) {
param_189 = f32(_e1156);
let _e1159 = wfSlot_f((&param_189));
param_190 = (_e1159 + 3f);
let _e1161 = hash11_f((&param_190));
let _e1165 = given.uRes[0u];
let _e1168 = ((_e1161 - 0.5f) * min((_e1165 / _e667), 1.3f));
if (_e1156 == 0i) {
phi_6303_ = (1f - _e1147);
} else {
phi_6303_ = _e1147;
}
let _e1172 = phi_6303_;
let _e1173 = (_e1172 * _e1149);
let _e1181 = vec2<f32>(_e1168, (((0.55f * _e1168) - 0.1f) + (0.13f * sin(((_e1168 * 3.3f) + 0.8f)))));
let _e1182 = (1f - _e1149);
param_191 = _e698;
param_192 = _e1181;
param_193 = _e1182;
param_194 = 0.22f;
param_195 = ((_e1173 * _e1182) * 5f);
let _e1185 = wfRing_f((&param_191), (&param_192), (&param_193), (&param_194), (&param_195));
let _e1186 = ring;
ring = (_e1186 + _e1185);
let _e1188 = (_e698 - _e1181);
let _e1189 = dot(_e1188, _e1188);
param_196 = 0.21f;
let _e1195 = rot_f((&param_196));
param_197 = (((_e1195 * _e1181) * _e679) + vec2<f32>(0.3f, 0.55f));
let _e1199 = wfIs_f((&param_197));
local_14 = (_e1152 + (_e1173 * _e1199));
local_15 = (_e1154 + (_e1173 * exp((_e1189 * -700f))));
continue;
} else {
break;
}
continuing {
let _e1529 = local_14;
phi_6290_ = _e1529;
let _e1532 = local_15;
phi_6284_ = _e1532;
phi_6241_ = (_e1156 + 1i);
}
}
let _e1537 = local_16;
phi_6289_ = _e1537;
let _e1540 = local_17;
phi_6283_ = _e1540;
}
let _e1204 = phi_6289_;
let _e1206 = phi_6283_;
let _e1207 = (_e691 * 0.037f);
let _e1212 = ((vec2<f32>(cos(_e1207), sin(_e1207)) * 8f) + vec2<f32>(20f, 20f));
let _e1213 = ring;
let _e1217 = wfOut;
let _e1221 = (_e698 * 14f);
param_198 = (_e1221 + _e1212);
let _e1223 = noise_ff((&param_198));
param_199 = ((_e1221 - _e1212.yx) + vec2<f32>(25f, 25f));
let _e1227 = noise_ff((&param_199));
let _e1231 = given.uHigh;
let _e1235 = (((_e698 + (_e1213.xy * 0.022f)) + ((_e1217 * _e892) * 0.02f)) + ((vec2<f32>(_e1223, _e1227) * 0.0022f) * (1f + (3f * _e1231))));
param_200 = ((_e1235 * 2.1f) + vec2<f32>((_e691 * 0.02f), 3f));
let _e1240 = noise_ff((&param_200));
param_201 = ((_e1235 * 5f) - vec2<f32>(0f, (_e691 * 0.013f)));
let _e1246 = noise_ff((&param_201));
let _e1248 = ((_e1240 * 0.65f) + (0.35f * _e1246));
let _e1250 = given.uTone;
param_202 = 0.3f;
param_203 = 0.7f;
param_204 = (_e1248 + (0.25f * (_e1250 - 0.5f)));
let _e1254 = wfStep_f((&param_202), (&param_203), (&param_204));
let _e1257 = g[0u];
let _e1259 = g[1u];
param_205 = -0.5f;
param_206 = 0.6f;
param_207 = ((_e1257 * 0.7f) + _e1259);
let _e1261 = wfStep_f((&param_205), (&param_206), (&param_207));
let _e1268 = given.uMic;
let _e1272 = (mix(vec3<f32>(0.27f, 0.38f, 0.54f), vec3<f32>(1.15f, 1.1f, 1f), vec3(_e1254)) * ((vec3((0.72f + (0.55f * _e1261))) + (vec3<f32>(0.3f, 0.24f, 0.15f) * _e1031)) + (vec3<f32>(1f, 0.7f, 0.4f) * (0.35f * _e1268))));
phi_6248_ = _e1272;
if (_e688 > 0f) {
let _e1274 = (_e698 * 26f);
param_208 = (floor(_e1274) + vec2<f32>(70f, 70f));
let _e1279 = hash21_f((&param_208));
let _e1281 = length((_e1235 - vec2<f32>(0.02f, -0.1f)));
param_209 = 0.1f;
param_210 = 0f;
param_211 = length(((fract(_e1274) - vec2<f32>(0.5f, 0.5f)) - (vec2<f32>((fract((_e1279 * 17f)) - 0.5f), (fract((_e1279 * 53f)) - 0.5f)) * 0.5f)));
let _e1295 = wfStep_f((&param_209), (&param_210), (&param_211));
param_212 = 0.75f;
param_213 = 0.4f;
param_214 = _e1248;
let _e1299 = wfStep_f((&param_212), (&param_213), (&param_214));
param_215 = 0.085f;
param_216 = 0.078f;
param_217 = _e1281;
let _e1303 = wfStep_f((&param_215), (&param_216), (&param_217));
phi_6248_ = mix(_e1272, (((vec3<f32>(0.012f, 0.022f, 0.05f) * (0.6f + (1.2f * _e1248))) + vec3((((_e1295 * step(0.72f, _e1279)) * 0.5f) * _e1299))) + (((vec3<f32>(1.5f, 1.4f, 1.15f) * _e1303) * (0.75f + (0.3f * _e1248))) + ((vec3<f32>(0.16f, 0.2f, 0.3f) * exp((_e1281 * -5f))) * (0.4f + _e1248)))), vec3(_e688));
}
let _e1319 = phi_6248_;
let _e1320 = (*p_8);
param_218 = _e1320;
let _e1321 = wfSaid_f((&param_218));
pc = _e1321;
let _e1323 = pc[3u];
let _e1325 = given.uEnergy;
let _e1329 = clamp((_e1323 * (0.9f + (1.6f * _e1325))), 0f, 1f);
let _e1331 = pc[3u];
let _e1334 = (_e1321.xyz / vec3(max(_e1331, 0.05f)));
let _e1354 = ((0.012f * sin((_e691 * 0.23f))) + (0.008f * sin(((_e691 * 0.37f) + 1f))));
let _e1355 = (1.3f / _e667);
phi_6266_ = 0f;
if (_e886 > 0f) {
param_219 = (-0.5f + _e1354);
let _e1358 = rot_f((&param_219));
param_220 = (_e1358 * (_e1235 - vec2<f32>(-1.05f, -0.6f)));
param_221 = 2f;
param_222 = 0.036f;
param_223 = 1f;
param_224 = _e1355;
let _e1361 = wfBranch_f((&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
param_225 = (-0.95f + _e1354);
let _e1363 = rot_f((&param_225));
param_226 = (_e1363 * (_e1235 - vec2<f32>(-0.62f, -0.75f)));
param_227 = 1.5f;
param_228 = 0.024f;
param_229 = 23f;
param_230 = _e1355;
let _e1366 = wfBranch_f((&param_226), (&param_227), (&param_228), (&param_229), (&param_230));
param_231 = (-0.08f - _e1354);
let _e1369 = rot_f((&param_231));
param_232 = (_e1369 * (_e1235 - vec2<f32>(-1.2f, -0.28f)));
param_233 = 1.9f;
param_234 = 0.016f;
param_235 = 9f;
param_236 = _e1355;
let _e1372 = wfBranch_f((&param_232), (&param_233), (&param_234), (&param_235), (&param_236));
param_237 = (-0.66f - _e1354);
let _e1375 = rot_f((&param_237));
param_238 = (_e1375 * (_e1235 - vec2<f32>(-0.25f, -0.72f)));
param_239 = 1.6f;
param_240 = 0.013f;
param_241 = 41f;
param_242 = _e1355;
let _e1378 = wfBranch_f((&param_238), (&param_239), (&param_240), (&param_241), (&param_242));
param_243 = (2.75f - _e1354);
let _e1381 = rot_f((&param_243));
param_244 = (_e1381 * (_e1235 - vec2<f32>(1.15f, 0.62f)));
param_245 = 1.3f;
param_246 = 0.014f;
param_247 = 5f;
param_248 = _e1355;
let _e1384 = wfBranch_f((&param_244), (&param_245), (&param_246), (&param_247), (&param_248));
phi_6266_ = max(max(max(max(_e1361, _e1366), _e1372), _e1378), _e1384);
}
let _e1387 = phi_6266_;
let _e1389 = ring[2u];
param_249 = 0f;
param_250 = 0.5f;
param_251 = _e867;
let _e1399 = wfStep_f((&param_249), (&param_250), (&param_251));
let _e1410 = given.uKeys;
let _e1417 = (mix((_e1107 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.7f, 0.7f, 0.7f) + (_e1334 * 0.9f)), vec3((0.5f * _e1329)))), (mix((mix(_e1319, (_e1319 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1334 * 1.45f))), vec3((0.75f * _e1329))) * clamp((1f + (0.5f * _e1389)), 0.5f, 1.6f)), vec3<f32>(0.02f, 0.02f, 0.024f), vec3((0.96f * _e1387))) * 0.95f), vec3(((_e886 * ((0.52f + (0.14f * _e1387)) + (0.3f * _e1399))) * (1f - (0.9f * _e683))))) + (vec3<f32>(0.8f, 0.88f, 1f) * ((_e892 * (0.1f + (0.5f * _e1410))) + (_e1206 * 0.9f))));
let _e1418 = wfK;
if (_e1418 < 0.5f) {
phi_6285_ = 1f;
} else {
let _e1420 = wfK;
phi_6285_ = select(0.35f, 0.62f, (_e1420 < 1.5f));
}
let _e1424 = phi_6285_;
let _e1432 = given.uKind[4i];
phi_6293_ = (_e1417 + (((((_e1417 * 0.9f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * ((_e1204 * _e801) * _e1424)) * mix(vec3<f32>(1f, 0.9f, 0.75f), _e1432, vec3<f32>(0.5f, 0.5f, 0.5f))) * (0.6f + _e1325)));
phi_6292_ = 0i;
loop {
let _e1439 = phi_6293_;
let _e1441 = phi_6292_;
local_13 = _e1439;
if (_e1441 < 5i) {
let _e1443 = f32(_e1441);
param_252 = (_e1443 + 2.3f);
let _e1445 = hash11_f((&param_252));
if (_e1441 == 0i) {
phi_6296_ = vec2<f32>(-0.205f, 0.035f);
} else {
if (_e1441 == 1i) {
phi_6295_ = vec2<f32>(0.13f, -0.315f);
} else {
if (_e1441 == 2i) {
phi_6294_ = vec2<f32>(0.205f, 0.335f);
} else {
phi_6294_ = select(vec2<f32>(0.66f, -0.2f), vec2<f32>(-0.62f, 0.21f), vec2((_e1441 == 3i)));
}
let _e1453 = phi_6294_;
phi_6295_ = _e1453;
}
let _e1455 = phi_6295_;
phi_6296_ = _e1455;
}
let _e1457 = phi_6296_;
let _e1459 = select(0f, 1f, (_e1441 < 3i));
let _e1461 = ring;
param_253 = (_e1443 + 8f);
let _e1475 = hash11_f((&param_253));
param_254 = ((_e698 - _e1457) - ((_e1461.xy * 0.004f) * _e1459));
param_255 = ((_e1445 * 6.2831855f) + ((0.06f * _e1459) * sin(((_e691 * 0.2f) + (_e1443 * 2f)))));
param_256 = (0.034f + (0.016f * _e1475));
let _e1478 = wfLeaf_f((&param_254), (&param_255), (&param_256));
lf = _e1478;
param_257 = (_e1443 + 5f);
let _e1480 = hash11_f((&param_257));
let _e1493 = lf[2u];
let _e1496 = lf[0u];
let _e1502 = lf[1u];
let _e1506 = lf[0u];
local_18 = mix((_e1439 * (1f - ((0.55f * _e1493) * (1f - _e1496)))), (((mix(mix(vec3<f32>(0.42f, 0.2f, 0.045f), vec3<f32>(0.2f, 0.07f, 0.03f), vec3(_e1480)), (((_e901 * _e901) * 0.8f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((0.45f * _e904))) * (1f + (0.8f * _e904))) * max(_e1502, 0.1f)) * 1.3f), vec3(_e1506));
continue;
} else {
break;
}
continuing {
let _e1546 = local_18;
phi_6293_ = _e1546;
phi_6292_ = (_e1441 + 1i);
}
}
let _e1511 = local_13;
param_258 = (_e1511 * 1.15f);
let _e1513 = screenOf_f((&param_258));
return _e1513;
}
fn wfDry_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd: vec3<f32>;
var g_1: vec2<f32>;
var param_259: f32;
var param_260: vec2<f32>;
var u_3: vec2<f32>;
var param_261: vec2<f32>;
var slope: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var over_1: vec2<f32>;
var param_297: vec2<f32>;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: vec2<f32>;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var lo: vec2<f32>;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: vec2<f32>;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var pc_1: vec4<f32>;
var param_329: vec2<f32>;
var n_1: vec3<f32>;
var r_1: vec3<f32>;
var rr: vec2<f32>;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: vec2<f32>;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: vec3<f32>;
var phi_6161_: f32;
var phi_6162_: f32;
var phi_6163_: f32;
var phi_6164_: f32;
var phi_6165_: f32;
var phi_6166_: f32;
var phi_6173_: vec2<f32>;
var phi_6175_: vec3<f32>;
var phi_6176_: vec3<f32>;
var phi_6188_: f32;
var phi_6183_: vec3<f32>;
var phi_6180_: f32;
var phi_6185_: f32;
var phi_6184_: vec3<f32>;
var phi_6196_: f32;
var phi_6189_: i32;
var phi_6208_: f32;
var phi_6195_: f32;
var phi_6190_: f32;
var phi_3277_: bool;
var phi_6197_: f32;
var local_19: f32;
var local_20: f32;
let _e592 = given.uOwn[6i];
if (_e592 == 0f) {
phi_6161_ = 1f;
} else {
phi_6161_ = exp2((_e592 * 0.9f));
}
let _e597 = phi_6161_;
let _e600 = given.uOwn[5i];
let _e601 = max(_e600, 0f);
let _e607 = ((0.76f - (0.33f * _e601)) + (0.7f * max(-(_e600), 0f)));
let _e608 = (_e600 == 0f);
if _e608 {
phi_6162_ = 0.68892145f;
} else {
phi_6162_ = sin(_e607);
}
let _e611 = phi_6162_;
if _e608 {
phi_6163_ = 0.724836f;
} else {
phi_6163_ = cos(_e607);
}
let _e614 = phi_6163_;
let _e616 = given.uSpace;
let _e619 = (5f + (1.2f * (_e616 - 0.5f)));
let _e621 = (*p_9)[0u];
let _e623 = (*p_9)[1u];
let _e627 = (*p_9)[1u];
rd = normalize(vec3<f32>(_e621, ((_e623 * _e614) - (1.25f * _e611)), ((_e627 * _e611) + (1.25f * _e614))));
let _e634 = rd[1u];
rd[1u] = min(_e634, -0.05f);
let _e636 = rd[1u];
let _e639 = rd;
g_1 = (_e639.xz * (_e619 / -(_e636)));
if _e608 {
phi_6164_ = 0.95045143f;
} else {
phi_6164_ = tan(_e607);
}
let _e644 = phi_6164_;
let _e647 = g_1[1u];
g_1[1u] = (_e647 - (_e619 / _e644));
let _e649 = g_1;
let _e650 = dpdx(_e649);
let _e651 = dpdy(_e649);
param_259 = -0.36f;
let _e653 = rot_f((&param_259));
let _e655 = given.uTime;
let _e662 = g_1;
let _e663 = (_e662 + (vec2<f32>(sin((_e655 * 0.021f)), cos((_e655 * 0.017f))) * 0.12f));
g_1 = _e663;
let _e667 = (((_e653 * (_e663 * vec2<f32>(1f, 0.8f))) * _e597) + vec2<f32>(0.35f, 0.2f));
let _e670 = ((_e653 * (_e650 * vec2<f32>(1f, 0.8f))) * _e597);
let _e673 = ((_e653 * (_e651 * vec2<f32>(-1f, -0.8f))) * _e597);
let _e676 = (length(_e670) + length(_e673));
let _e677 = (0.7f * _e676);
param_260 = _e667;
wfStone_f((&param_260));
let _e678 = wfUV;
u_3 = _e678;
let _e679 = wfKind_f();
param_261 = ((_e667 * 0.55f) + vec2<f32>(4f, 4f));
let _e682 = noise_ff((&param_261));
let _e684 = g_1[0u];
let _e686 = g_1[1u];
let _e689 = g_1[1u];
let _e694 = (((_e684 + 0.9f) - (0.55f * _e686)) + (1.1f * sin(((_e689 * 0.33f) + 0.6f))));
let _e701 = (exp(((-(_e694) * _e694) * 0.42f)) * (0.65f + (0.6f * _e682)));
let _e702 = wfH;
slope = ((_e702.xy - vec2<f32>(0.5f, 0.5f)) * 0.085f);
if (_e679 < 0.5f) {
phi_6165_ = 1f;
} else {
phi_6165_ = select(0.4f, 0.75f, (_e679 < 1.5f));
}
let _e710 = phi_6165_;
let _e712 = u_3[0u];
let _e714 = u_3[0u];
let _e718 = u_3[1u];
let _e720 = u_3[1u];
let _e727 = given.uLow;
let _e728 = (0.6f * _e727);
let _e730 = ((0.016f + ((_e701 * _e710) * 0.06f)) * (0.75f + _e728));
let _e731 = wfDish;
let _e733 = slope;
slope = (_e733 + (_e731 * _e730));
let _e737 = given.uOwn[2i];
if (_e737 != 0f) {
let _e739 = wfDish;
if (_e737 > 0f) {
phi_6166_ = (-0.2f * _e737);
} else {
phi_6166_ = (-0.13f * _e737);
}
let _e744 = phi_6166_;
let _e746 = slope;
slope = (_e746 + (_e739 * _e744));
}
let _e748 = g_1[1u];
let _e762 = slope;
slope = (_e762 + (((((_e653 * vec2<f32>(1f, (-0.55f + (0.36f * cos(((_e748 * 0.33f) + 0.6f)))))) * _e694) * _e701) * 0.14f) * (0.6f + (0.7f * _e727))));
let _e765 = wfH;
param_262 = ((_e667 * 5f) + (_e765.xy * 30f));
let _e769 = noise_ff((&param_262));
let _e770 = (_e667 * 19f);
param_263 = _e770;
let _e771 = noise_ff((&param_263));
let _e772 = u_3[0u];
let _e773 = u_3[1u];
let _e775 = u_3[0u];
let _e777 = u_3[1u];
let _e782 = wfH[2u];
let _e783 = wfH[2u];
let _e784 = (_e782 * _e783);
param_264 = 0.62f;
param_265 = 0.9f;
param_266 = _e769;
let _e785 = wfStep_f((&param_264), (&param_265), (&param_266));
let _e792 = wfH[0u];
param_267 = 0.75f;
param_268 = 0.95f;
param_269 = ((_e792 * max((_e772 * _e773), ((1f - _e775) * (1f - _e777)))) + (0.15f * _e769));
let _e796 = wfStep_f((&param_267), (&param_268), (&param_269));
let _e802 = wfEdge;
let _e806 = (((_e802 - (((_e785 * (0.012f + (((0.1f * _e784) * _e784) * _e784))) + (0.1f * _e796)) + (0.03f * max(_e737, 0f)))) - 0.008f) - (0.01f * _e769));
let _e807 = wfOut;
let _e810 = wfOut;
let _e814 = (0.5f * (abs(dot(_e670, _e807)) + abs(dot(_e673, _e810))));
let _e815 = (_e814 + 0.002f);
param_270 = (-0.002f - _e814);
param_271 = _e815;
param_272 = _e806;
let _e817 = wfStep_f((&param_270), (&param_271), (&param_272));
let _e821 = mix(_e817, 0.96f, clamp(((_e815 * 9f) - 0.25f), 0f, 1f));
let _e822 = wfOut;
param_273 = (0.035f + (0.07f * _e701));
param_274 = 0f;
param_275 = _e806;
let _e826 = wfStep_f((&param_273), (&param_274), (&param_275));
let _e835 = slope;
slope = (_e835 + ((((_e822 * 0.866f) * _e826) * (0.35f - (0.1f * _e701))) / vec2((1f + (_e815 * 30f)))));
param_276 = (_e770 + vec2<f32>(7.3f, 7.3f));
let _e838 = noise_ff((&param_276));
let _e849 = slope;
slope = (_e849 + ((((vec2<f32>(_e771, _e838) - vec2<f32>(0.5f, 0.5f)) * 0.05f) * (1f - (0.7f * _e701))) / vec2((1f + (_e676 * 14f)))));
if (_e600 > 0f) {
let _e855 = slope;
slope = (_e855 / vec2((1f + ((6f * _e600) * _e677))));
}
let _e864 = wfH[2u];
param_277 = _e667;
param_278 = _e679;
param_279 = _e677;
let _e868 = wfMarble_f((&param_277), (&param_278), (&param_279), (&param_280), (&param_281));
let _e869 = param_280;
let _e870 = param_281;
param_282 = _e679;
let _e871 = wfWarm_f((&param_282), (&param_283));
let _e872 = param_283;
param_284 = _e868;
param_285 = _e871;
param_286 = _e872;
param_287 = _e869;
let _e873 = wfSing_f((&param_284), (&param_285), (&param_286), (&param_287));
let _e876 = given.uKind[3i];
let _e879 = given.uPhrase;
let _e882 = (_e873 + (((_e876 * _e869) * _e879) * 0.5f));
let _e883 = wfH[0u];
phi_6175_ = _e882;
if (_e883 > 0.84f) {
let _e886 = wfH[1u];
let _e889 = wfH[1u];
let _e893 = wfMid;
let _e894 = wfK;
if (_e894 < 0.5f) {
phi_6173_ = vec2<f32>(0f, 0.5f);
} else {
let _e896 = wfK;
phi_6173_ = vec2<f32>(select(0.433f, -0.433f, (_e896 < 1.5f)), -0.25f);
}
let _e901 = phi_6173_;
param_288 = (0.012f + _e677);
param_289 = 0f;
param_290 = abs(((dot((_e667 - (_e893 + _e901)), vec2<f32>(cos((_e886 * 6.3f)), sin((_e889 * 6.3f)))) + ((_e870 - 0.5f) * 0.35f)) + ((_e769 - 0.5f) * 0.12f)));
let _e913 = wfStep_f((&param_288), (&param_289), (&param_290));
phi_6175_ = (_e882 * (1f - ((0.75f * _e913) / (1f + (_e676 * 12.599999f)))));
}
let _e921 = phi_6175_;
let _e927 = ((1f - clamp((_e701 * 1.3f), 0f, 1f)) * (0.35f + (0.65f * _e870)));
param_291 = 0.16f;
param_292 = 0f;
let _e930 = wfEdge;
param_293 = _e930;
let _e931 = wfStep_f((&param_291), (&param_292), (&param_293));
param_294 = 0f;
param_295 = 0.1f;
param_296 = _e806;
let _e936 = wfStep_f((&param_294), (&param_295), (&param_296));
let _e944 = mix((vec3<f32>(0.075f, 0.063f, 0.05f) * (0.6f + (0.8f * _e771))), (mix(_e921, vec3<f32>(0.3f, 0.265f, 0.22f), vec3(((0.2f * _e927) + ((0.35f * _e927) * _e931)))) * (0.72f + (0.28f * _e936))), vec3(_e821));
over_1 = vec2<f32>(0f, 0f);
let _e947 = given.uOwn[3i];
phi_6188_ = _e869;
phi_6183_ = _e944;
if (_e947 != 0f) {
param_297 = _e667;
param_298 = _e806;
param_299 = _e677;
let _e949 = wfOver_f((&param_297), (&param_298), (&param_299));
over_1 = _e949;
if (_e947 > 0f) {
let _e952 = over_1[1u];
phi_6176_ = (vec3<f32>(0.62f, 0.49f, 0.34f) * _e952);
} else {
let _e955 = over_1[1u];
phi_6176_ = (vec3<f32>(0.05f, 0.085f, 0.022f) * _e955);
}
let _e958 = phi_6176_;
let _e960 = over_1[0u];
let _e963 = over_1[0u];
let _e966 = slope;
slope = (_e966 * (1f - (0.8f * _e963)));
let _e968 = over_1[0u];
phi_6188_ = (_e869 * (1f - _e968));
phi_6183_ = mix(_e944, _e958, vec3(_e960));
}
let _e972 = phi_6188_;
let _e974 = phi_6183_;
let _e975 = (_e653 * vec2<f32>(-0.9325681f, 0.3609941f));
let _e976 = slope;
let _e982 = given.uCue;
let _e987 = given.uLoop;
let _e998 = g_1;
let _e1002 = (_e998 + ((vec2<f32>(-0.93f, 0.36f) * -((((-(((((16f * _e712) * (1f - _e714)) * _e718) * (1f - _e720))) * _e730) - ((_e701 * 0.25f) * (0.65f + _e728))) + ((_e864 - 0.5f) * 0.05f)))) * 2.6f));
let _e1005 = ((dot(_e1002, vec2<f32>(-0.38723248f, 0.9219821f)) - 0.15f) - ((((5.2f * _e982) * (1f - _e982)) + (0.35f * (0.5f - (0.5f * cos((6.2831855f * _e987)))))) + (0.45f * sin((_e655 * 0.03f)))));
let _e1006 = dot(_e1002, vec2<f32>(0.9219821f, 0.38723248f));
let _e1008 = given.uTone;
let _e1015 = ((mix(0.13f, 0.035f, _e1008) * (1f + (0.09f * max((_e1006 + 4f), 0f)))) + _e677);
let _e1017 = (0.8f + (0.03f * _e1006));
let _e1018 = -(_e1015);
param_300 = _e1018;
param_301 = _e1015;
param_302 = (_e1005 + _e1017);
let _e1020 = wfStep_f((&param_300), (&param_301), (&param_302));
param_303 = _e1015;
param_304 = _e1018;
param_305 = (_e1005 - _e1017);
let _e1022 = wfStep_f((&param_303), (&param_304), (&param_305));
param_306 = (0.13f + (_e1015 * 0.5f));
param_307 = 0.02f;
param_308 = abs((_e1005 + 0.12f));
let _e1028 = wfStep_f((&param_306), (&param_307), (&param_308));
let _e1031 = ((_e1020 * _e1022) * (1f - (0.8f * _e1028)));
param_309 = ((_e1002 * 1.3f) + vec2<f32>((_e655 * 0.05f), (0.4f * sin((_e655 * 0.11f)))));
let _e1039 = noise_ff((&param_309));
param_310 = 0.22f;
param_311 = 0.5f;
param_312 = (_e1039 + (0.12f * (_e682 - 0.5f)));
let _e1043 = wfStep_f((&param_310), (&param_311), (&param_312));
let _e1046 = given.uOwn[4i];
phi_6180_ = _e1031;
if (_e1046 > 0f) {
let _e1051 = (vec2<f32>((_e1006 + _e1005), (_e1006 - _e1005)) * vec2<f32>(0.952381f, 0.952381f));
lo = abs((fract(_e1051) - vec2<f32>(0.5f, 0.5f)));
let _e1058 = lo[0u];
let _e1060 = lo[1u];
param_313 = (0.42f + _e1015);
param_314 = (0.42f - _e1015);
param_315 = max(_e1058, _e1060);
let _e1062 = wfStep_f((&param_313), (&param_314), (&param_315));
param_316 = 3.4f;
param_317 = 3.2f;
param_318 = abs(_e1005);
let _e1064 = wfStep_f((&param_316), (&param_317), (&param_318));
param_319 = (floor(_e1051) + vec2<f32>(60f, 60f));
let _e1068 = hash21_f((&param_319));
phi_6180_ = mix(_e1031, ((_e1062 * _e1064) * (0.75f + (0.25f * _e1068))), _e1046);
}
let _e1074 = phi_6180_;
param_320 = 9f;
param_321 = 2f;
param_322 = (_e1006 - 1.5f);
let _e1078 = wfStep_f((&param_320), (&param_321), (&param_322));
param_323 = _e1018;
param_324 = _e1015;
param_325 = (_e1005 + -4.6f);
let _e1082 = wfStep_f((&param_323), (&param_324), (&param_325));
param_326 = _e1015;
param_327 = _e1018;
param_328 = (_e1005 - 5.7999997f);
let _e1085 = wfStep_f((&param_326), (&param_327), (&param_328));
let _e1087 = (((_e1074 * mix(0.62f, 1f, _e1043)) * _e1078) + ((0.5f * _e1082) * _e1085));
let _e1089 = given.uLevel;
let _e1095 = g_1[0u];
let _e1100 = slope;
let _e1105 = ((vec3<f32>(0.34f, 0.41f, 0.52f) * (0.27f - (0.03f * clamp(_e1095, -5f, 5f)))) * max((1f - (dot(_e1100, _e975) * 2.2f)), 0.2f));
let _e1106 = (*p_9);
param_329 = _e1106;
let _e1107 = wfSaid_f((&param_329));
pc_1 = _e1107;
phi_6185_ = _e1087;
phi_6184_ = _e1105;
if (_e1046 < 0f) {
let _e1118 = (_e1105 * (1f - ((3.6f * _e1046) * ((0.8f + (0.2f * _e1089)) + (0.6f * _e982)))));
phi_6185_ = (_e1087 * (1f + _e1046));
phi_6184_ = mix(_e1118, vec3(dot(_e1118, vec3<f32>(0.36f, 0.36f, 0.36f))), vec3((-0.6f * _e1046)));
}
let _e1125 = phi_6185_;
let _e1127 = phi_6184_;
let _e1134 = given.uMic;
let _e1145 = slope[0u];
let _e1148 = slope[1u];
let _e1151 = normalize(vec3<f32>(-(_e1145), 1f, -(_e1148)));
n_1 = _e1151;
let _e1153 = (_e1151.xz * _e653);
n_1[0u] = _e1153.x;
n_1[2u] = _e1153.y;
let _e1158 = rd;
let _e1159 = n_1;
let _e1160 = reflect(_e1158, _e1159);
r_1 = _e1160;
let _e1167 = (0.05f + (0.6f * pow((1f - clamp(dot(-(_e1158), _e1159), 0f, 1f)), 4f)));
let _e1171 = pc_1[3u];
let _e1179 = over_1[0u];
let _e1181 = (((clamp(((0.25f + (0.75f * _e701)) + _e1171), 0f, 1f) * _e821) * (1f - (0.5f * _e972))) * (1f - _e1179));
let _e1184 = r_1[1u];
rr = (_e1160.xz / vec2(max(_e1184, 0.05f)));
let _e1189 = rr[0u];
param_330 = ((_e1189 + 0.25f) * 2.2f);
let _e1192 = wfSq_f((&param_330));
param_331 = 0.7f;
param_332 = 1.7f;
let _e1196 = rr[1u];
param_333 = _e1196;
let _e1197 = wfStep_f((&param_331), (&param_332), (&param_333));
let _e1203 = given.uMid;
let _e1206 = given.uKeys;
let _e1220 = given.uEnergy;
let _e1228 = given.uHits;
phi_6195_ = 0f;
if (_e1228 > 0.004f) {
phi_6196_ = 0f;
phi_6189_ = 0i;
loop {
let _e1231 = phi_6196_;
let _e1233 = phi_6189_;
local_20 = _e1231;
if (_e1233 < 2i) {
param_334 = f32(_e1233);
let _e1236 = wfSlot_f((&param_334));
param_335 = _e1236;
let _e1237 = hash11_f((&param_335));
param_336 = (_e1236 + 7.7f);
let _e1239 = hash11_f((&param_336));
let _e1244 = given.uRes[0u];
let _e1247 = given.uRes[1u];
param_337 = 0.85f;
param_338 = 1f;
param_339 = fract((_e655 * 0.33333334f));
let _e1260 = wfStep_f((&param_337), (&param_338), (&param_339));
if (_e1233 == 0i) {
phi_6208_ = (1f - _e1260);
} else {
phi_6208_ = _e1260;
}
let _e1264 = phi_6208_;
param_340 = (((_e653 * ((((vec2<f32>(_e1237, _e1239) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>((min((_e1244 / _e1247), 1.8f) * 2.6f), 3.2f)) * (1f - (0.6f * _e601))) * vec2<f32>(1f, 0.8f))) * _e597) + vec2<f32>(0.35f, 0.2f));
let _e1265 = wfIs_f((&param_340));
local_19 = (_e1231 + (_e1264 * _e1265));
continue;
} else {
break;
}
continuing {
let _e1333 = local_19;
phi_6196_ = _e1333;
phi_6189_ = (_e1233 + 1i);
}
}
let _e1338 = local_20;
phi_6195_ = _e1338;
}
let _e1270 = phi_6195_;
let _e1271 = wfK;
if (_e1271 < 0.5f) {
phi_6190_ = 1f;
} else {
let _e1273 = wfK;
phi_6190_ = select(0.4f, 0.62f, (_e1273 < 1.5f));
}
let _e1277 = phi_6190_;
let _e1280 = given.uOwn[0i];
let _e1281 = (_e1280 != 0f);
phi_3277_ = _e1281;
if !(_e1281) {
let _e1285 = given.uOwn[1i];
phi_3277_ = (_e1285 != 0f);
}
let _e1288 = phi_3277_;
phi_6197_ = _e1277;
if _e1288 {
phi_6197_ = max(_e1277, 0.9f);
}
let _e1291 = phi_6197_;
let _e1300 = given.uKind[4i];
param_341 = 1f;
param_342 = (6.5f + (9f * _e601));
let _e1310 = g_1[1u];
param_343 = _e1310;
let _e1311 = wfStep_f((&param_341), (&param_342), (&param_343));
param_344 = (((((((_e974 * (_e1127 + (((vec3<f32>(1f, 0.75f, 0.46f) * ((2.7f + (0.7f * _e1089)) + (1.1f * _e982))) * _e1125) * clamp((1f - (dot(_e976, _e975) * 4.2f)), 0f, 2.1f)))) + (((_e974 * vec3<f32>(0.5f, 0.36f, 0.22f)) * (0.18f + (0.35f * _e1134))) * exp(((-(_e1005) * _e1005) * 0.25f)))) + ((vec3<f32>(0.75f, 0.85f, 1f) * ((_e1167 * _e1181) * (exp(-(_e1192)) * _e1197))) * ((1.5f + _e1203) + (1.4f * _e1206)))) + ((_e1107.xyz * ((_e974 * 0.55f) + vec3((_e1181 * (0.004f + (0.45f * _e1167)))))) * (0.5f + (1.1f * _e1220)))) + (((((_e974 * 3.4f) + vec3<f32>(0.14f, 0.14f, 0.14f)) * (((_e1270 * _e1228) * _e821) * _e1291)) * mix(vec3<f32>(1f, 0.85f, 0.65f), _e1300, vec3<f32>(0.5f, 0.5f, 0.5f))) * (0.6f + _e1220))) * (1f - ((0.45f + (0.3f * _e601)) * _e1311))) * 1.25f);
let _e1316 = screenOf_f((&param_344));
return _e1316;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var phi_6311_: vec3<f32>;
let _e497 = given.uVar;
if (_e497 < 0.5f) {
let _e499 = (*p_10);
param_345 = _e499;
let _e500 = wfDry_f((&param_345));
phi_6311_ = _e500;
} else {
let _e501 = (*p_10);
param_346 = _e501;
let _e502 = wfRain_f((&param_346));
phi_6311_ = _e502;
}
let _e504 = phi_6311_;
return _e504;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_347: f32;
var phi_6312_: f32;
let _e497 = given.uStand[0u];
param_347 = _e497;
let _e498 = rot_f((&param_347));
let _e499 = (*p_11);
(*p_11) = (_e498 * _e499);
let _e503 = given.uBend[0u];
if (_e503 > 1.5f) {
let _e505 = (6.2831855f / _e503);
let _e506 = (*p_11);
let _e507 = length(_e506);
if (_e507 > 0.00001f) {
let _e510 = (*p_11)[1u];
let _e512 = (*p_11)[0u];
phi_6312_ = atan2(_e510, _e512);
} else {
phi_6312_ = 0f;
}
let _e515 = phi_6312_;
let _e522 = abs(((_e515 - (floor((_e515 / _e505)) * _e505)) - (3.1415927f / _e503)));
(*p_11) = (vec2<f32>(cos(_e522), sin(_e522)) * _e507);
}
let _e529 = given.uBend[1u];
let _e531 = (*p_11);
let _e532 = (*p_11);
let _e537 = (*p_11);
(*p_11) = (_e537 * max(0.2f, (1f + ((0.55f * _e529) * dot(_e531, _e532)))));
let _e541 = given.uBend[2u];
let _e544 = (*p_11)[1u];
let _e547 = given.uTime;
let _e551 = (*p_11)[1u];
let _e559 = (*p_11)[0u];
let _e564 = (*p_11)[0u];
let _e573 = (*p_11);
(*p_11) = (_e573 + (vec2<f32>((sin(((_e544 * 9f) + (_e547 * 0.53f))) + (0.6f * sin(((_e551 * 21f) - (_e547 * 0.71f))))), (sin(((_e559 * 8f) - (_e547 * 0.47f))) + (0.6f * sin(((_e564 * 19f) + (_e547 * 0.67f)))))) * (0.02f * _e541)));
let _e575 = (*p_11);
let _e578 = given.uStand[3u];
let _e582 = given.uStand;
return ((_e575 / vec2(_e578)) + _e582.yz);
}
fn main_1() {
var param_348: vec2<f32>;
var param_349: vec2<f32>;
var param_350: vec3<f32>;
var param_351: vec2<f32>;
var param_352: vec3<f32>;
var param_353: f32;
var param_354: vec3<f32>;
var param_355: vec2<f32>;
var phi_6055_: vec2<f32>;
var phi_6056_: vec3<f32>;
let _e502 = gl_FragCoord_1[0u];
let _e505 = given.uRes[1u];
let _e507 = gl_FragCoord_1[1u];
let _e509 = gl_FragCoord_1;
let _e514 = vec4<f32>(_e502, (_e505 - _e507), _e509.z, _e509.w).xy;
let _e516 = given.uRes;
let _e520 = ((_e514 - (_e516 * 0.5f)) / vec2(_e505));
let _e522 = given.uSize;
let _e525 = (_e520 / vec2((0.5f + _e522)));
let _e527 = given.uWorld;
let _e528 = (_e527 > 0.5f);
phi_6055_ = _e525;
if _e528 {
param_348 = _e525;
let _e529 = worldStand_f((&param_348));
phi_6055_ = _e529;
}
let _e531 = phi_6055_;
param_349 = _e531;
let _e532 = render_f((&param_349));
let _e533 = max(_e532, vec3<f32>(0f, 0f, 0f));
phi_6056_ = _e533;
if _e528 {
param_350 = _e533;
param_351 = _e520;
let _e534 = worldColour_f((&param_350), (&param_351));
phi_6056_ = _e534;
}
let _e536 = phi_6056_;
param_352 = _e536;
let _e538 = given.uHue;
param_353 = _e538;
let _e539 = hueShift_f((&param_352), (&param_353));
param_354 = _e539;
let _e540 = grade_f((&param_354));
let _e542 = given.uTime;
param_355 = (_e514 + vec2((fract(_e542) * 91.7f)));
let _e547 = hash21_f((&param_355));
let _e552 = clamp((_e540 + vec3(((_e547 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e552.x, _e552.y, _e552.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
