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
var<private> mjF: vec3<f32>;
var<private> mjWho: vec4<f32>;
var<private> mjTw: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> mjC: f32;
var<private> mjB: bool;
var<private> mjTop: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> mjY: f32;
var<private> mjL: vec3<f32>;
var<private> mjGain: f32;
var<private> mjS: vec3<f32>;
var<private> mjJ: vec3<f32>;
var<private> mjPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e498 = (*p);
(*p) = fract((_e498 * vec2<f32>(105.354f, 406.228f)));
let _e501 = (*p);
let _e502 = (*p);
let _e505 = (*p);
(*p) = (_e505 + vec2(dot(_e501, (_e502 + vec2<f32>(47.04f, 47.04f)))));
let _e509 = (*p)[0u];
let _e511 = (*p)[1u];
return fract((_e509 * _e511));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e498 = (*c);
let _e506 = (*c)[2u];
let _e510 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e498.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e510)) * _e506);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e500 = (*c_1);
let _e505 = (*c_1);
let _e511 = (*c_1)[2u];
let _e513 = (*c_1)[1u];
let _e516 = mix(vec4<f32>(_e500.z, _e500.y, -1f, 0.6666667f), vec4<f32>(_e505.y, _e505.z, 0f, -0.33333334f), vec4(step(_e511, _e513)));
q = _e516;
let _e519 = (*c_1)[0u];
let _e524 = (*c_1)[0u];
let _e529 = q[0u];
let _e530 = (*c_1)[0u];
r = mix(vec4<f32>(_e516.x, _e516.y, _e516.w, _e519), vec4<f32>(_e524, _e516.y, _e516.z, _e516.x), vec4(step(_e529, _e530)));
let _e535 = r[0u];
let _e537 = r[3u];
let _e539 = r[1u];
let _e541 = (_e535 - min(_e537, _e539));
let _e543 = r[2u];
let _e544 = r[3u];
let _e545 = r[1u];
let _e552 = r[0u];
let _e555 = r[0u];
return vec3<f32>(abs((_e543 + ((_e544 - _e545) / ((6f * _e541) + 0.000001f)))), (_e541 / (_e552 + 0.000001f)), _e555);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6240_: bool;
let _e502 = given.uCalm;
let _e503 = (_e502 <= 0f);
phi_6240_ = _e503;
if _e503 {
let _e505 = given.uPull;
phi_6240_ = (_e505 <= 0f);
}
let _e508 = phi_6240_;
if _e508 {
let _e509 = (*c_2);
return _e509;
}
let _e510 = (*c_2);
param = _e510;
let _e511 = gradeToHsv_f((&param));
h = _e511;
let _e513 = given.uArcMid;
let _e515 = given.uArcWide;
let _e517 = h[0u];
let _e525 = h[1u];
let _e528 = h[2u];
param_1 = vec3<f32>(fract((_e513 + (_e515 * sin((6.2831855f * (_e517 - 0.32f)))))), (_e525 * 0.9f), _e528);
let _e530 = gradeToRgb_f((&param_1));
let _e531 = (*c_2);
let _e533 = given.uPull;
(*c_2) = mix(_e531, _e530, vec3(_e533));
let _e536 = (*c_2);
let _e538 = (*c_2);
(*c_2) = mix(_e538, vec3(dot(_e536, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e502));
let _e542 = min(_e502, 0.5f);
let _e543 = (*c_2);
return ((_e543 * (1f - (0.2f * _e542))) + vec3((0.024f * _e542)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e499 = (*turn);
let _e500 = (_e499 * 6.2831855f);
let _e501 = cos(_e500);
let _e502 = (*c_3);
let _e504 = (*c_3);
let _e509 = (*c_3);
return (((_e502 * _e501) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e504) * sin(_e500))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e509)) * (1f - _e501)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e498 = (*c_4);
return dot(_e498, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6613_: f32;
var phi_6614_: vec3<f32>;
var phi_6615_: f32;
let _e502 = (*c_5);
let _e506 = given.uTouch[0u];
(*c_5) = (min(_e502, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e506)));
let _e510 = (*c_5);
let _e513 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e510, vec3((1f + (select(1.1f, 0.7f, (_e513 < 0f)) * _e513)))), vec3<f32>(0f, 0f, 0f));
let _e521 = (*c_5);
param_2 = _e521;
let _e522 = worldLight_f((&param_2));
let _e525 = given.uTouch[3u];
phi_6613_ = _e522;
if (_e525 > 0f) {
let _e527 = (*c_5);
(*c_5) = max((_e527 + vec3((_e525 * (1f - (2f * min(_e522, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e535 = (*c_5);
param_3 = _e535;
let _e536 = worldLight_f((&param_3));
phi_6613_ = _e536;
}
let _e538 = phi_6613_;
let _e540 = given.uToned;
if (_e540 > 0f) {
let _e542 = clamp(_e538, 0f, 1f);
if (_e542 < 0.5f) {
let _e546 = given.uTones[0i];
let _e549 = given.uTones[1i];
phi_6614_ = mix(_e546, _e549, vec3(smoothstep(0f, 0.5f, _e542)));
} else {
let _e555 = given.uTones[1i];
let _e558 = given.uTones[2i];
phi_6614_ = mix(_e555, _e558, vec3(smoothstep(0.5f, 1f, _e542)));
}
let _e563 = phi_6614_;
let _e564 = (*c_5);
(*c_5) = mix(_e564, _e563, vec3(_e540));
}
let _e567 = (*c_5);
param_4 = _e567;
let _e568 = worldLight_f((&param_4));
let _e570 = (*c_5);
let _e573 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e568), _e570, vec3((1f + (select(1.2f, 1f, (_e573 < 0f)) * _e573)))), vec3<f32>(0f, 0f, 0f));
let _e583 = given.uMist[3u];
if (_e583 > 0f) {
let _e586 = (*p_1)[1u];
let _e588 = clamp((0.5f + _e586), 0f, 1f);
let _e590 = given.uMistFrom;
if (_e590 < 0f) {
phi_6615_ = mix(1f, (1f - _e588), -(_e590));
} else {
phi_6615_ = mix(1f, _e588, _e590);
}
let _e597 = phi_6615_;
let _e598 = (*c_5);
let _e600 = given.uMist;
(*c_5) = mix(_e598, _e600.xyz, vec3(clamp((_e583 * mix(1f, (1.4f * _e597), abs(_e590))), 0f, 1f)));
}
let _e609 = (*c_5);
let _e611 = given.uEdge;
let _e612 = (*p_1);
return (_e609 * (1f - (_e611 * smoothstep(0.3f, 1.05f, length((_e612 * vec2<f32>(0.8f, 1.1f)))))));
}
fn mjDark_f() -> f32 {
let _e499 = given.uOwn[6i];
return max(_e499, 0f);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_456_: bool;
var phi_463_: bool;
var phi_470_: bool;
let _e499 = (*uv)[0u];
let _e500 = (_e499 < 0f);
phi_456_ = _e500;
if !(_e500) {
let _e502 = (*uv)[0u];
phi_456_ = (_e502 > 1f);
}
let _e505 = phi_456_;
phi_463_ = _e505;
if !(_e505) {
let _e508 = (*uv)[1u];
phi_463_ = (_e508 < 0f);
}
let _e511 = phi_463_;
phi_470_ = _e511;
if !(_e511) {
let _e514 = (*uv)[1u];
phi_470_ = (_e514 > 1f);
}
let _e517 = phi_470_;
if _e517 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e518 = (*uv);
let _e519 = textureSample(uMapT, uMapS, _e518);
return _e519;
}
fn mjBell_f(x: ptr<function, f32>) -> f32 {
let _e498 = (*x);
let _e500 = (*x);
return exp((-(_e498) * _e500));
}
fn mjPatch_f(q_1: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>) -> f32 {
var w: vec2<f32>;
var a: vec2<f32>;
var e: vec2<f32>;
var param_5: f32;
var param_6: f32;
var in1_: vec2<f32>;
var m: vec4<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var phi_6460_: f32;
let _e510 = (*q_1)[0u];
let _e513 = mjL[0u];
let _e516 = given.uCue;
let _e520 = (*q_1);
let _e522 = mjL;
w = (_e520.yz + (_e522.yz * ((-7f - _e510) / _e513)));
let _e527 = given.uTone;
let _e528 = mix(0.42f, 0.14f, _e527);
let _e529 = mjB;
phi_6460_ = _e528;
if _e529 {
phi_6460_ = (_e528 * 3f);
}
let _e532 = phi_6460_;
let _e534 = w[0u];
let _e537 = w[1u];
let _e539 = vec2<f32>((_e534 - 2.5f), (_e537 + 4.75f));
a = _e539;
let _e540 = mjB;
let _e544 = (select(vec2<f32>(1.95f, 1.65f), vec2<f32>(2.4f, 1.9f), vec2(_e540)) + (vec2<f32>(0.5f, 0.9f) * ((4f * _e516) * (1f - _e516))));
let _e545 = vec2(_e532);
e = (vec2<f32>(1f, 1f) - smoothstep((_e544 - _e545), (_e544 + _e545), abs(_e539)));
let _e552 = a[1u];
let _e554 = (0.1f + (0.4f * _e532));
param_5 = (_e552 / _e554);
let _e556 = mjBell_f((&param_5));
let _e560 = a[0u];
param_6 = ((_e560 - 0.35f) / _e554);
let _e563 = mjBell_f((&param_6));
let _e566 = a[1u];
let _e568 = a[0u];
let _e571 = given.uTime;
let _e582 = a[1u];
let _e590 = mjB;
let _e593 = (_e539.yx / select(vec2<f32>(3.8f, 4.4f), vec2<f32>(5.4f, 6f), vec2(_e590)));
in1_ = (vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.36f, 0.36f), vec2<f32>(0.5f, 0.5f), abs(-(_e593))));
param_7 = (vec2<f32>(0.5f, 0.5f) - _e593);
let _e599 = piece_f((&param_7));
param_8 = (vec2<f32>(0.52f, 0.55f) - _e593);
let _e602 = piece_f((&param_8));
param_9 = (vec2<f32>(0.48f, 0.45f) - _e593);
let _e606 = piece_f((&param_9));
let _e608 = (((_e599 * 0.5f) + (_e602 * 0.25f)) + (_e606 * 0.25f));
m = _e608;
let _e611 = m[0u];
let _e613 = m[1u];
let _e615 = m[2u];
let _e623 = m[3u];
let _e625 = mjGain;
let _e629 = in1_[0u];
let _e632 = in1_[1u];
(*hue) = mix(vec3<f32>(1f, 1f, 1f), ((_e608.xyz / vec3(max(max(_e611, max(_e613, _e615)), 0.02f))) * 1.15f), vec3(((clamp(((_e623 * 0.6f) * _e625), 0f, 1f) * _e629) * _e632)));
let _e638 = given.uOwn[7i];
let _e639 = -(_e638);
let _e642 = given.uOwn[6i];
let _e646 = e[0u];
let _e648 = e[1u];
let _e650 = mjB;
return mix((((_e646 * _e648) * select(((1f - (0.45f * _e556)) - (0.3f * _e563)), 1f, _e650)) * (1f + (0.1f * (sin((((_e566 * 7f) + (0.8f * sin(((_e568 * 0.8f) + (_e571 * 0.11f))))) + (0.6f * sin((_e571 * 0.07f))))) * sin((((_e582 * 3.1f) - (_e571 * 0.05f)) + 1f)))))), mix(0.62f, 1f, max(_e639, 0f)), max(_e639, (-0.75f * _e642)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e503 = (*p_2);
let _e504 = floor(_e503);
let _e505 = (*p_2);
let _e506 = fract(_e505);
f = ((_e506 * _e506) * (vec2<f32>(3f, 3f) - (_e506 * 2f)));
param_10 = _e504;
let _e511 = hash21_f((&param_10));
param_11 = (_e504 + vec2<f32>(1f, 0f));
let _e513 = hash21_f((&param_11));
let _e515 = f[0u];
param_12 = (_e504 + vec2<f32>(0f, 1f));
let _e518 = hash21_f((&param_12));
param_13 = (_e504 + vec2<f32>(1f, 1f));
let _e520 = hash21_f((&param_13));
let _e521 = f[0u];
let _e524 = f[1u];
return mix(mix(_e511, _e513, _e515), mix(_e518, _e520, _e521), _e524);
}
fn hash31_f(p_3: ptr<function, vec3<f32>>) -> f32 {
let _e498 = (*p_3);
(*p_3) = fract((_e498 * 0.1031f));
let _e501 = (*p_3);
let _e502 = (*p_3);
let _e506 = (*p_3);
(*p_3) = (_e506 + vec3(dot(_e501, (_e502.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e510 = (*p_3)[0u];
let _e512 = (*p_3)[1u];
let _e515 = (*p_3)[2u];
return fract(((_e510 + _e512) * _e515));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e498 = (*a_1);
let _e499 = cos(_e498);
let _e500 = (*a_1);
let _e501 = sin(_e500);
return mat2x2<f32>(vec2<f32>(_e499, -(_e501)), vec2<f32>(_e501, _e499));
}
fn mjSpots_f(q_2: ptr<function, vec3<f32>>, f_1: ptr<function, f32>, seed: ptr<function, f32>, px: ptr<function, f32>, wob: ptr<function, f32>) -> f32 {
var param_14: f32;
var param_15: f32;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
let _e507 = (*seed);
param_14 = _e507;
let _e508 = rot_f((&param_14));
let _e509 = (*q_2);
let _e511 = (_e509.xy * _e508);
(*q_2)[0u] = _e511.x;
(*q_2)[1u] = _e511.y;
let _e516 = (*seed);
param_15 = (_e516 * 1.7f);
let _e518 = rot_f((&param_15));
let _e519 = (*q_2);
let _e521 = (_e519.yz * _e518);
(*q_2)[1u] = _e521.x;
(*q_2)[2u] = _e521.y;
let _e525 = (*q_2);
let _e526 = (*f_1);
let _e528 = (*seed);
(*q_2) = ((_e525 * _e526) + vec3(_e528));
let _e531 = (*q_2);
let _e532 = floor(_e531);
let _e533 = (*q_2);
let _e536 = (*seed);
param_16 = (_e532 + vec3(_e536));
let _e539 = hash31_f((&param_16));
let _e542 = (*seed);
param_17 = ((_e532.zxy + vec3<f32>(3.7f, 3.7f, 3.7f)) + vec3(_e542));
let _e545 = hash31_f((&param_17));
let _e548 = (*seed);
param_18 = ((_e532.yzx + vec3<f32>(9.1f, 9.1f, 9.1f)) + vec3(_e548));
let _e551 = hash31_f((&param_18));
let _e554 = (0.12f + ((0.3f * _e539) * _e539));
let _e563 = (*px);
let _e564 = (*f_1);
let _e567 = (((_e563 * _e564) * 0.65f) + 0.015f);
let _e571 = (*wob);
return (((1f - smoothstep((_e554 - _e567), (_e554 + _e567), (length((((_e533 - _e532) - vec3<f32>(0.5f, 0.5f, 0.5f)) - ((vec3<f32>(_e545, _e551, fract((_e539 * 7.3f))) - vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.96f - (2f * _e554))))) + _e571))) * step(0.25f, _e551)) * (0.6f + (0.4f * _e545)));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e500 = (*p_4);
param_19 = _e500;
let _e501 = hash21_f((&param_19));
let _e502 = (*p_4);
param_20 = ((_e502 + vec2(_e501)) + vec2<f32>(17.3f, 17.3f));
let _e506 = hash21_f((&param_20));
return vec2<f32>(_e501, _e506);
}
fn mjCraze_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_21: vec2<f32>;
var phi_6481_: vec2<f32>;
var phi_6480_: vec2<f32>;
var phi_6479_: f32;
var phi_6478_: f32;
var phi_6477_: i32;
var phi_6486_: vec2<f32>;
var phi_6485_: f32;
var phi_6484_: f32;
var phi_6482_: i32;
var phi_6489_: vec2<f32>;
var phi_6497_: f32;
var phi_6491_: vec2<f32>;
var phi_6498_: vec2<f32>;
var phi_6496_: f32;
var phi_6494_: f32;
var phi_6490_: vec2<f32>;
var local: f32;
var local_1: f32;
var local_2: vec2<f32>;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
var local_5: vec2<f32>;
var local_6: f32;
var local_7: f32;
var local_8: vec2<f32>;
var local_9: f32;
var local_10: f32;
var local_11: vec2<f32>;
let _e499 = (*p_5);
let _e500 = floor(_e499);
let _e501 = (*p_5);
phi_6481_ = vec2<f32>(9f, 9f);
phi_6480_ = vec2<f32>(9f, 9f);
phi_6479_ = 99f;
phi_6478_ = 99f;
phi_6477_ = -1i;
loop {
let _e504 = phi_6481_;
let _e506 = phi_6480_;
let _e508 = phi_6479_;
let _e510 = phi_6478_;
let _e512 = phi_6477_;
local = _e510;
local_1 = _e508;
local_2 = _e506;
local_3 = _e504;
if (_e512 <= 1i) {
phi_6486_ = _e504;
phi_6485_ = _e510;
phi_6484_ = _e508;
phi_6482_ = -1i;
phi_6489_ = _e506;
loop {
let _e515 = phi_6486_;
let _e517 = phi_6485_;
let _e519 = phi_6484_;
let _e521 = phi_6482_;
let _e523 = phi_6489_;
local_4 = _e515;
local_5 = _e523;
local_6 = _e519;
local_7 = _e517;
if (_e521 <= 1i) {
let _e527 = vec2<f32>(f32(_e521), f32(_e512));
param_21 = (_e500 + _e527);
let _e530 = hash22_f((&param_21));
let _e533 = (((_e527 + vec2<f32>(0.02f, 0.02f)) + (_e530 * 0.96f)) - (_e501 - _e500));
let _e534 = dot(_e533, _e533);
if (_e534 < _e519) {
phi_6498_ = _e533;
phi_6496_ = _e519;
phi_6494_ = _e534;
phi_6490_ = _e515;
} else {
phi_6497_ = _e517;
phi_6491_ = _e523;
if (_e534 < _e517) {
phi_6497_ = _e534;
phi_6491_ = _e533;
}
let _e538 = phi_6497_;
let _e540 = phi_6491_;
phi_6498_ = _e515;
phi_6496_ = _e538;
phi_6494_ = _e519;
phi_6490_ = _e540;
}
let _e542 = phi_6498_;
let _e544 = phi_6496_;
let _e546 = phi_6494_;
let _e548 = phi_6490_;
local_8 = _e542;
local_9 = _e544;
local_10 = _e546;
local_11 = _e548;
continue;
} else {
break;
}
continuing {
let _e580 = local_8;
phi_6486_ = _e580;
let _e583 = local_9;
phi_6485_ = _e583;
let _e586 = local_10;
phi_6484_ = _e586;
phi_6482_ = (_e521 + 1i);
let _e590 = local_11;
phi_6489_ = _e590;
}
}
continue;
} else {
break;
}
continuing {
let _e567 = local_4;
phi_6481_ = _e567;
let _e570 = local_5;
phi_6480_ = _e570;
let _e573 = local_6;
phi_6479_ = _e573;
let _e576 = local_7;
phi_6478_ = _e576;
phi_6477_ = (_e512 + 1i);
}
}
let _e552 = local;
let _e554 = local_1;
let _e557 = local_2;
let _e559 = local_3;
return ((_e552 - _e554) / (2f * max(length((_e557 - _e559)), 0.001f)));
}
fn smin_f(a_2: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e500 = (*b);
let _e501 = (*a_2);
let _e504 = (*k);
let _e507 = clamp((0.5f + ((0.5f * (_e500 - _e501)) / _e504)), 0f, 1f);
let _e508 = (*b);
let _e509 = (*a_2);
let _e511 = (*k);
return (mix(_e508, _e509, _e507) - ((_e511 * _e507) * (1f - _e507)));
}
fn mjSq_f(x_1: ptr<function, f32>) -> f32 {
let _e498 = (*x_1);
let _e499 = (*x_1);
return (_e498 * _e499);
}
fn mjCut_f(q_3: ptr<function, vec2<f32>>, hollow: ptr<function, f32>) -> f32 {
var param_22: f32;
var param_23: f32;
var param_24: f32;
var s: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var phi_6412_: vec2<f32>;
var phi_6413_: f32;
let _e508 = (*q_3)[1u];
let _e509 = mjC;
if (_e508 > _e509) {
let _e511 = mjB;
phi_6412_ = select(vec2<f32>(1.03f, 0.93f), vec2<f32>(1.04f, 0.8f), vec2(_e511));
} else {
let _e514 = mjB;
phi_6412_ = select(vec2<f32>(1.03f, 0.94f), vec2<f32>(1.04f, 1.13f), vec2(_e514));
}
let _e518 = phi_6412_;
let _e520 = (*q_3)[0u];
let _e521 = (*q_3)[1u];
let _e522 = mjC;
let _e524 = vec2<f32>(_e520, (_e521 - _e522));
let _e526 = length((_e524 / _e518));
let _e534 = (*q_3)[1u];
let _e537 = (*q_3)[1u];
let _e541 = (*q_3)[0u];
let _e544 = mjB;
let _e547 = (*q_3)[1u];
param_22 = max(((_e526 * (_e526 - 1f)) / max(length((_e524 / (_e518 * _e518))), 0.001f)), (0.04f - _e534));
param_23 = max((abs((_e537 + 0.03f)) - 0.17f), ((abs((_e541 - 0.22f)) - select(0.23f, 0.21f, _e544)) - (0.12f * max(_e547, 0f))));
param_24 = 0.05f;
let _e552 = smin_f((&param_22), (&param_23), (&param_24));
let _e553 = mjB;
let _e554 = select(0.45f, 0.34f, _e553);
let _e555 = mjTop;
let _e557 = (*q_3)[0u];
let _e559 = (*q_3)[1u];
param_25 = max((_e559 - (_e555 - 0.16f)), 0f);
let _e562 = mjSq_f((&param_25));
let _e565 = (*q_3)[1u];
let _e566 = mjTop;
let _e571 = vec2<f32>(((_e557 - _e554) - (1.25f * _e562)), (abs(((_e565 - _e566) + 0.3f)) - 0.278f));
s = _e571;
let _e575 = s[0u];
let _e577 = s[1u];
let _e582 = (*hollow);
param_26 = _e552;
param_27 = ((length(max(_e571, vec2<f32>(0f, 0f))) + min(max(_e575, _e577), 0f)) - 0.024f);
param_28 = select(0.16f, 0.04f, (_e582 > 0.5f));
let _e585 = smin_f((&param_26), (&param_27), (&param_28));
let _e586 = (*hollow);
if (_e586 > 0.5f) {
let _e588 = (*q_3)[0u];
let _e592 = (*q_3)[1u];
phi_6413_ = max(_e585, -(max(((_e588 - _e554) + 0.024f), ((_e555 - 0.28f) - _e592))));
} else {
phi_6413_ = _e585;
}
let _e598 = phi_6413_;
return _e598;
}
fn mjSag_f(q_4: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e499 = (*q_4)[1u];
let _e500 = mjC;
let _e501 = (_e499 - _e500);
let _e506 = (*q_4)[0u];
(*q_4)[0u] = (_e506 - ((0.06f * smoothstep(-0.5f, 0.9f, _e501)) - 0.03f));
let _e511 = (*q_4)[0u];
let _e516 = (*q_4)[0u];
(*q_4)[0u] = (_e516 * (1f + ((0.035f * (1f - smoothstep(-0.6f, 0.1f, _e501))) * (1f - smoothstep(-0.6f, 0.6f, _e511)))));
let _e518 = (*q_4)[0u];
let _e522 = (*q_4)[1u];
(*q_4)[1u] = (_e522 + ((0.03f * _e518) * smoothstep(-0.4f, 0.8f, _e501)));
let _e524 = (*q_4);
return _e524;
}
fn mjPre_f(q_5: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_6414_: bool;
let _e499 = mjF[1u];
let _e500 = (*q_5);
let _e503 = (_e500.xz / vec2(_e499));
(*q_5)[0u] = _e503.x;
(*q_5)[2u] = _e503.y;
let _e509 = mjF[0u];
let _e511 = (*q_5)[1u];
(*q_5)[1u] = (_e511 / _e509);
let _e515 = given.uOwn[1i];
if (_e515 > 0f) {
let _e518 = (*q_5)[1u];
let _e522 = (*q_5);
let _e525 = (_e522.xz / vec2((1f - ((0.62f * _e515) * smoothstep(0.75f, 1.75f, _e518)))));
(*q_5)[0u] = _e525.x;
(*q_5)[2u] = _e525.y;
}
if (_e515 < 0f) {
let _e529 = (*q_5)[1u];
let _e533 = (*q_5)[1u];
let _e539 = (*q_5);
let _e542 = (_e539.xz / vec2((1f + (_e515 * ((0.42f * (1f - smoothstep(0.1f, 1f, _e529))) - (0.62f * smoothstep(0.9f, 1.95f, _e533)))))));
(*q_5)[0u] = _e542.x;
(*q_5)[2u] = _e542.y;
}
let _e547 = given.uOwn[5i];
phi_6414_ = (_e547 < 0f);
loop {
let _e550 = phi_6414_;
if _e550 {
let _e551 = (*q_5)[0u];
let _e552 = (*q_5);
let _e556 = (_e551 / max(length(_e552.xz), 0.0001f));
let _e560 = (_e556 * (((4f * _e556) * _e556) - 3f));
let _e563 = (((2f * _e560) * _e560) - 1f);
let _e572 = (*q_5)[1u];
let _e575 = mjTop;
let _e577 = mjTop;
let _e579 = (*q_5)[1u];
let _e584 = (*q_5);
let _e586 = (_e584.xz * (1f - ((((_e547 * 0.13f) * (0.75f - sqrt((max((1f - (_e563 * _e563)), 0f) + 0.000001f)))) * smoothstep(0.1f, 0.4f, _e572)) * (1f - smoothstep((_e575 - 0.5f), (_e577 - 0.15f), _e579)))));
(*q_5)[0u] = _e586.x;
(*q_5)[2u] = _e586.y;
continue;
} else {
break;
}
continuing {
phi_6414_ = false;
}
}
let _e589 = (*q_5);
return _e589;
}
fn mjOne_f(q_6: ptr<function, vec3<f32>>, hollow_1: ptr<function, f32>) -> f32 {
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var phi_6415_: bool;
let _e504 = mjF[2u];
phi_6415_ = (_e504 < 1f);
loop {
let _e507 = phi_6415_;
if _e507 {
let _e508 = (*q_6);
param_29 = _e508;
let _e509 = mjPre_f((&param_29));
(*q_6) = _e509;
continue;
} else {
break;
}
continuing {
phi_6415_ = false;
}
}
let _e510 = (*q_6);
param_30 = _e510;
let _e511 = mjSag_f((&param_30));
(*q_6) = _e511;
let _e512 = (*q_6);
let _e516 = (*q_6)[1u];
param_31 = vec2<f32>(length(_e512.xz), _e516);
let _e518 = (*hollow_1);
param_32 = _e518;
let _e519 = mjCut_f((&param_31), (&param_32));
let _e520 = mjF[2u];
return (_e519 * _e520);
}
fn mjShadeOf_f(q_7: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>, wide: ptr<function, f32>, shake: ptr<function, f32>) -> f32 {
var param_33: vec3<f32>;
var param_34: f32;
var param_35: vec3<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
let _e508 = (*q_7);
let _e510 = mjF[0u];
let _e513 = (*l);
let _e515 = -(dot((_e508 - vec3<f32>(0f, _e510, 0f)), _e513));
let _e516 = (*q_7);
let _e518 = (*l);
let _e522 = (*l);
let _e524 = (*l);
let _e527 = (-(dot(_e516.xz, _e518.xz)) / dot(_e522.xz, _e524.xz));
let _e529 = (*q_7)[1u];
let _e531 = (*l)[1u];
let _e533 = (_e529 + (_e531 * _e527));
let _e534 = max(_e515, _e527);
mjY = _e533;
let _e536 = (*q_7);
let _e537 = (*l);
param_33 = (_e536 + (_e537 * _e515));
param_34 = 0f;
let _e540 = mjOne_f((&param_33), (&param_34));
let _e541 = (*q_7);
let _e542 = (*l);
param_35 = (_e541 + (_e542 * _e527));
param_36 = 0f;
let _e545 = mjOne_f((&param_35), (&param_36));
param_37 = _e540;
param_38 = _e545;
param_39 = 0.12f;
let _e546 = smin_f((&param_37), (&param_38), (&param_39));
let _e548 = (*shake);
let _e551 = given.uHits;
let _e557 = (*wide);
let _e558 = (_e557 * max(_e534, 0f));
return mix(1f, smoothstep((-0.015f - _e558), (_e558 + 0.015f), ((_e546 + 0.02f) + (_e548 * sin(((_e533 * 8f) + (_e551 * 20f)))))), smoothstep(-0.3f, 0.25f, _e534));
}
fn mjMate_f(k_1: ptr<function, f32>) -> vec4<f32> {
var phi_6417_: vec4<f32>;
let _e498 = (*k_1);
if (_e498 < 0.5f) {
let _e501 = mjF[1u];
let _e506 = given.uOwn[2i];
phi_6417_ = vec4<f32>(((-1.28f * _e501) - 0.5f), 0f, 0.3f, (0.02f + (0.68f * _e506)));
} else {
let _e511 = mjF[1u];
let _e516 = given.uOwn[2i];
phi_6417_ = vec4<f32>(((1.02f * _e511) + 0.4f), 0f, -0.62f, (0.02f + (0.45f * _e516)));
}
let _e521 = phi_6417_;
return _e521;
}
fn mjGap_f() -> f32 {
let _e498 = mjF[1u];
let _e503 = given.uOwn[2i];
return (max((2.35f * _e498), 1.6f) / max(-(_e503), 0.02f));
}
fn mjNth_f(id: ptr<function, f32>) -> vec4<f32> {
var phi_6416_: f32;
let _e498 = (*id);
let _e499 = mjGap_f();
let _e501 = (*id);
if (abs(_e501) < 0.5f) {
phi_6416_ = 1f;
} else {
let _e504 = (*id);
phi_6416_ = (0.6f + (0.45f * fract(((_e504 * 0.618f) + 0.2f))));
}
let _e511 = phi_6416_;
return vec4<f32>((_e498 * _e499), 0f, 0f, _e511);
}
fn mjShade_f(q_8: ptr<function, vec3<f32>>, l_1: ptr<function, vec3<f32>>, wide_1: ptr<function, f32>, shake_1: ptr<function, f32>) -> f32 {
var a_3: vec4<f32>;
var param_40: f32;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var phi_6450_: f32;
var phi_6449_: f32;
var phi_6451_: vec4<f32>;
var phi_6452_: vec4<f32>;
var phi_6455_: f32;
var local_12: f32;
var local_13: f32;
let _e509 = (*q_8)[0u];
let _e511 = (*l_1)[0u];
let _e513 = (*q_8)[2u];
let _e516 = (*l_1)[2u];
let _e519 = mjGap_f();
let _e520 = ((_e509 - ((_e511 * _e513) / _e516)) / _e519);
let _e522 = floor((_e520 - 0.5f));
let _e525 = given.uOwn[2i];
phi_6450_ = 1f;
phi_6449_ = select(0f, 2f, (_e525 == 0f));
loop {
let _e529 = phi_6450_;
let _e531 = phi_6449_;
local_12 = _e529;
if (_e531 < 2.5f) {
let _e533 = (_e525 < 0f);
if _e533 {
param_40 = (_e522 + _e531);
let _e535 = mjNth_f((&param_40));
phi_6452_ = _e535;
} else {
if (_e531 < 1.5f) {
param_41 = _e531;
let _e537 = mjMate_f((&param_41));
phi_6451_ = _e537;
} else {
phi_6451_ = vec4<f32>(0f, 0f, 0f, 1f);
}
let _e539 = phi_6451_;
phi_6452_ = _e539;
}
let _e541 = phi_6452_;
a_3 = _e541;
let _e542 = (*q_8);
let _e546 = a_3[3u];
param_42 = ((_e542 - _e541.xyz) / vec3(_e546));
let _e549 = (*l_1);
param_43 = _e549;
let _e550 = (*wide_1);
param_44 = _e550;
let _e551 = (*shake_1);
param_45 = _e551;
let _e552 = mjShadeOf_f((&param_42), (&param_43), (&param_44), (&param_45));
if _e533 {
phi_6455_ = mix(_e552, 1f, smoothstep(0.9f, 1.45f, abs(((_e520 - _e522) - _e531))));
} else {
phi_6455_ = _e552;
}
let _e559 = phi_6455_;
local_13 = (_e529 * _e559);
continue;
} else {
break;
}
continuing {
let _e566 = local_13;
phi_6450_ = _e566;
phi_6449_ = (_e531 + 1f);
}
}
let _e563 = local_12;
return _e563;
}
fn mjMirror_f(q_9: ptr<function, vec3<f32>>, r_1: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var s_1: vec3<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: f32;
var param_49: f32;
var w_1: vec2<f32>;
var in2_: vec2<f32>;
var phi_6474_: vec3<f32>;
var phi_6475_: vec3<f32>;
var phi_6476_: vec3<f32>;
let _e508 = (*r_1)[2u];
let _e511 = mix(vec3<f32>(0.06f, 0.064f, 0.072f), vec3<f32>(0.4f, 0.385f, 0.36f), vec3(smoothstep(0.05f, 0.5f, _e508)));
let _e513 = (*r_1)[1u];
phi_6474_ = _e511;
if (_e513 < 0f) {
let _e515 = (*q_9);
let _e516 = (*r_1);
let _e518 = (*q_9)[1u];
let _e519 = (*r_1)[1u];
s_1 = (_e515 - (_e516 * (_e518 / min(_e519, -0.001f))));
let _e525 = s_1[0u];
let _e527 = s_1[2u];
param_46 = vec3<f32>(_e525, 0f, _e527);
let _e529 = mjL;
param_47 = _e529;
param_48 = 0.2f;
param_49 = 0f;
let _e530 = mjShade_f((&param_46), (&param_47), (&param_48), (&param_49));
let _e534 = s_1[2u];
let _e536 = s_1[0u];
let _e546 = s_1[2u];
phi_6474_ = mix(mix(vec3<f32>(0.05f, 0.05f, 0.05f), (vec3<f32>(0.72f, 0.62f, 0.5f) * (0.26f + (0.5f * _e530))), vec3((smoothstep(-1.4f, -1f, _e534) * (1f - smoothstep(4f, 10f, abs(_e536)))))), (_e511 * (0.55f + (0.45f * _e530))), vec3(smoothstep(1.1f, 1.4f, _e546)));
}
let _e551 = phi_6474_;
let _e553 = (*q_9)[0u];
let _e556 = (*r_1)[0u];
let _e559 = (*q_9);
let _e560 = (*r_1);
let _e564 = ((_e559 + (_e560 * ((-6f - _e553) / min(_e556, -0.001f)))).yz - vec2<f32>(3.7f, -3.6f));
w_1 = _e564;
let _e566 = given.uCue;
let _e571 = vec2<f32>(2f, (2.1f + ((4.8f * _e566) * (1f - _e566))));
let _e572 = (*soft);
let _e575 = (*soft);
in2_ = (vec2<f32>(1f, 1f) - smoothstep((_e571 - vec2(_e572)), (_e571 + vec2(_e575)), abs(_e564)));
let _e581 = (*soft);
let _e585 = w_1[1u];
let _e590 = w_1[0u];
let _e600 = given.uOwn[7i];
phi_6475_ = _e551;
if (_e600 < 0f) {
let _e604 = given.uKind[3i];
let _e606 = (*r_1)[1u];
let _e610 = (*r_1)[1u];
phi_6475_ = mix(_e551, ((((_e604 * _e604) * step(0f, _e606)) * 0.8f) + (_e551 * step(_e610, 0f))), vec3((_e600 * -0.8f)));
}
let _e619 = phi_6475_;
let _e622 = given.uOwn[6i];
phi_6476_ = _e619;
if (_e622 > 0f) {
let _e629 = in2_;
in2_ = (_e629 * (1f - (0.45f * _e622)));
phi_6476_ = (_e619 * (1f - (0.8f * _e622)));
}
let _e632 = phi_6476_;
let _e633 = (*r_1)[0u];
let _e636 = in2_[0u];
let _e639 = in2_[1u];
let _e644 = given.uLevel;
return (_e632 + ((vec3<f32>(5f, 5.2f, 5.5f) * (((step(_e633, -0.01f) * _e636) * _e639) * (1f - ((1f - min(_e581, 1f)) * max((1f - smoothstep(0.1f, 0.2f, abs(_e585))), (1f - smoothstep(0.1f, 0.2f, abs((_e590 - 0.4f))))))))) * ((0.8f + (0.4f * _e644)) + (0.5f * _e566))));
}
fn mjRing_f() -> f32 {
let _e497 = mjTop;
let _e500 = given.uHits;
return mix(0f, (_e497 - 0.04f), _e500);
}
fn noise_ff(p_6: ptr<function, vec3<f32>>) -> f32 {
var f_2: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
let _e507 = (*p_6);
let _e508 = floor(_e507);
let _e509 = (*p_6);
let _e510 = fract(_e509);
f_2 = ((_e510 * _e510) * (vec3<f32>(3f, 3f, 3f) - (_e510 * 2f)));
param_50 = _e508;
let _e515 = hash31_f((&param_50));
param_51 = (_e508 + vec3<f32>(1f, 0f, 0f));
let _e517 = hash31_f((&param_51));
let _e519 = f_2[0u];
param_52 = (_e508 + vec3<f32>(0f, 1f, 0f));
let _e522 = hash31_f((&param_52));
param_53 = (_e508 + vec3<f32>(1f, 1f, 0f));
let _e524 = hash31_f((&param_53));
let _e525 = f_2[0u];
let _e528 = f_2[1u];
param_54 = (_e508 + vec3<f32>(0f, 0f, 1f));
let _e531 = hash31_f((&param_54));
param_55 = (_e508 + vec3<f32>(1f, 0f, 1f));
let _e533 = hash31_f((&param_55));
let _e534 = f_2[0u];
param_56 = (_e508 + vec3<f32>(0f, 1f, 1f));
let _e537 = hash31_f((&param_56));
param_57 = (_e508 + vec3<f32>(1f, 1f, 1f));
let _e539 = hash31_f((&param_57));
let _e540 = f_2[0u];
let _e542 = f_2[1u];
let _e545 = f_2[2u];
return mix(mix(mix(_e515, _e517, _e519), mix(_e522, _e524, _e525), _e528), mix(mix(_e531, _e533, _e534), mix(_e537, _e539, _e540), _e542), _e545);
}
fn mjJar_f(q_10: ptr<function, vec3<f32>>, hollow_2: ptr<function, f32>) -> f32 {
var param_58: f32;
var m_1: vec4<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: f32;
var phi_6418_: vec4<f32>;
var phi_6426_: f32;
var phi_6420_: f32;
var phi_6419_: f32;
var phi_6424_: vec4<f32>;
var phi_6432_: f32;
var phi_6422_: f32;
var phi_6423_: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
let _e504 = mjGap_f();
let _e506 = mjF[1u];
let _e509 = given.uOwn[1i];
let _e517 = given.uOwn[2i];
if (_e517 < 0f) {
let _e520 = (*q_10)[0u];
param_58 = floor(((_e520 / _e504) + 0.5f));
let _e524 = mjNth_f((&param_58));
phi_6418_ = _e524;
} else {
phi_6418_ = vec4<f32>(0f, 0f, 0f, 1f);
}
let _e526 = phi_6418_;
mjWho = _e526;
let _e527 = (_e517 > 0f);
phi_6426_ = 1000f;
phi_6420_ = 1000f;
phi_6419_ = select(9f, 0f, _e527);
loop {
let _e530 = phi_6426_;
let _e532 = phi_6420_;
let _e534 = phi_6419_;
local_16 = _e532;
if (_e534 < 2.5f) {
if (_e534 < 1.5f) {
param_59 = _e534;
let _e537 = mjMate_f((&param_59));
phi_6424_ = _e537;
} else {
phi_6424_ = vec4<f32>(0f, 0f, 0f, 1f);
}
let _e539 = phi_6424_;
m_1 = _e539;
let _e540 = (*q_10);
let _e544 = length((_e540.xz - _e539.xz));
let _e546 = m_1[3u];
let _e547 = ((_e506 * (1.04f + (0.16f * max(-(_e509), 0f)))) * _e546);
let _e550 = ((_e544 * _e544) - (_e547 * _e547));
phi_6432_ = _e530;
if (_e550 < _e530) {
mjWho = _e539;
phi_6432_ = _e550;
}
let _e553 = phi_6432_;
local_14 = _e553;
local_15 = min(_e532, (abs((_e544 - _e547)) + 0.06f));
continue;
} else {
break;
}
continuing {
let _e589 = local_14;
phi_6426_ = _e589;
let _e592 = local_15;
phi_6420_ = _e592;
phi_6419_ = (_e534 + 1f);
}
}
let _e559 = (*q_10);
let _e560 = mjWho;
let _e564 = mjWho[3u];
param_60 = ((_e559 - _e560.xyz) / vec3(_e564));
let _e567 = (*hollow_2);
param_61 = _e567;
let _e568 = mjOne_f((&param_60), (&param_61));
let _e569 = mjWho[3u];
let _e570 = (_e568 * _e569);
phi_6423_ = _e570;
if (_e517 != 0f) {
if _e527 {
let _e598 = local_16;
phi_6422_ = _e598;
} else {
let _e575 = (*q_10)[0u];
let _e577 = mjWho[0u];
phi_6422_ = ((0.3f + (0.5f * _e504)) - abs((_e575 - _e577)));
}
let _e582 = phi_6422_;
phi_6423_ = min(_e570, _e582);
}
let _e585 = phi_6423_;
return _e585;
}
fn mjJar_ff(q_11: ptr<function, vec3<f32>>) -> f32 {
var param_62: vec3<f32>;
var param_63: f32;
let _e500 = (*q_11);
param_62 = _e500;
param_63 = 1f;
let _e501 = mjJar_f((&param_62), (&param_63));
return _e501;
}
fn mjSkin_f(q_12: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var n: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var g: vec3<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var light: vec3<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec2<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: vec3<f32>;
var m_2: vec4<f32>;
var param_122: vec2<f32>;
var param_123: vec3<f32>;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var phi_6500_: bool;
var phi_6501_: bool;
var phi_6502_: f32;
var phi_6512_: vec3<f32>;
var phi_6510_: vec3<f32>;
var phi_6507_: f32;
var phi_6504_: vec3<f32>;
var phi_6508_: vec3<f32>;
var phi_6505_: f32;
var phi_6514_: vec3<f32>;
var phi_6515_: f32;
var phi_6525_: vec3<f32>;
var phi_4589_: bool;
var phi_6534_: f32;
var phi_6529_: f32;
var phi_6516_: bool;
var phi_6522_: vec3<f32>;
var phi_6517_: bool;
var local_17: f32;
var local_18: f32;
var phi_6521_: vec3<f32>;
var phi_6518_: bool;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var phi_6520_: vec3<f32>;
var phi_6519_: bool;
var local_24: f32;
var local_25: f32;
var local_26: vec3<f32>;
var local_27: f32;
var local_28: f32;
var local_29: vec3<f32>;
var local_30: vec3<f32>;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
let _e568 = (*q_12);
param_64 = (_e568 + vec3<f32>(0.003f, -0.003f, -0.003f));
let _e570 = mjJar_ff((&param_64));
let _e572 = (*q_12);
param_65 = (_e572 + vec3<f32>(-0.003f, -0.003f, 0.003f));
let _e574 = mjJar_ff((&param_65));
let _e577 = (*q_12);
param_66 = (_e577 + vec3<f32>(-0.003f, 0.003f, -0.003f));
let _e579 = mjJar_ff((&param_66));
let _e582 = (*q_12);
param_67 = (_e582 + vec3<f32>(0.003f, 0.003f, 0.003f));
let _e584 = mjJar_ff((&param_67));
n = normalize((((((vec3<f32>(0.003f, -0.003f, -0.003f) * _e570) + (vec3<f32>(-0.003f, -0.003f, 0.003f) * _e574)) + (vec3<f32>(-0.003f, 0.003f, -0.003f) * _e579)) + (vec3<f32>(0.003f, 0.003f, 0.003f) * _e584)) + vec3<f32>(0f, 0.0000001f, 0f)));
let _e589 = (*q_12);
let _e592 = given.uOwn[2i];
phi_6500_ = (_e592 != 0f);
loop {
let _e595 = phi_6500_;
if _e595 {
let _e596 = (*q_12);
param_68 = _e596;
let _e597 = mjJar_ff((&param_68));
let _e598 = (*q_12);
let _e599 = mjWho;
let _e603 = mjWho[3u];
(*q_12) = ((_e598 - _e599.xyz) / vec3(_e603));
continue;
} else {
break;
}
continuing {
phi_6500_ = false;
}
}
let _e607 = mjF[2u];
phi_6501_ = (_e607 < 1f);
loop {
let _e610 = phi_6501_;
if _e610 {
let _e611 = (*q_12);
param_69 = _e611;
let _e612 = mjPre_f((&param_69));
(*q_12) = _e612;
continue;
} else {
break;
}
continuing {
phi_6501_ = false;
}
}
let _e613 = (*q_12);
param_70 = _e613;
let _e614 = mjSag_f((&param_70));
g = _e614;
let _e616 = length(_e614.xz);
let _e618 = g[1u];
let _e620 = g[0u];
let _e622 = g[2u];
let _e625 = atan2(_e620, (-0.00001f - _e622));
let _e626 = mjB;
let _e627 = select(0.45f, 0.34f, _e626);
let _e631 = mjTop;
let _e634 = ((1f - smoothstep((_e627 - 0.02f), _e627, _e616)) * step((_e631 - 0.35f), _e618));
let _e635 = (1f - _e634);
let _e638 = mjTop;
let _e640 = mjTop;
let _e644 = ((_e635 * smoothstep(0.12f, 0.2f, _e618)) * (1f - smoothstep((_e638 - 0.22f), (_e640 - 0.1f), _e618)));
let _e646 = mjTop;
let _e650 = (clamp(((_e618 - 0.16f) / (_e646 - 0.34f)), 0f, 0.9999f) * 16f);
let _e651 = floor(_e650);
let _e652 = (_e650 - _e651);
let _e656 = given.uBands[i32(_e651)];
let _e657 = mjGain;
let _e658 = (_e656 * _e657);
param_71 = sin((3.1415927f * _e652));
let _e661 = mjSq_f((&param_71));
let _e662 = n;
let _e669 = (_e625 * 2f);
let _e677 = n[1u];
n[1u] = (_e677 + (((_e644 * (0.01f + (0.07f * _e658))) * sin((6.2831855f * _e652))) * (0.6f + (0.4f * sin((_e669 + (_e651 * 1.7f)))))));
let _e679 = mjC;
let _e681 = (_e625 * 3f);
let _e685 = ((_e618 - _e679) + (0.012f * sin((_e681 + 1f))));
let _e686 = (_e685 * 35.714283f);
let _e687 = mjB;
if !(_e687) {
param_72 = _e686;
let _e690 = mjBell_f((&param_72));
let _e698 = n[1u];
n[1u] = (_e698 + (((_e685 * 9.285713f) * _e690) * (0.65f + (0.35f * sin(((_e625 * 2.3f) + 0.5f))))));
}
let _e701 = (_e614 * 3.1f);
param_73 = _e701;
let _e702 = noise_ff((&param_73));
param_74 = (_e701 + vec3<f32>(7f, 7f, 7f));
let _e704 = noise_ff((&param_74));
param_75 = (_e701 + vec3<f32>(13f, 13f, 13f));
let _e706 = noise_ff((&param_75));
let _e710 = n;
let _e712 = normalize((_e710 + ((vec3<f32>(_e702, _e704, _e706) - vec3<f32>(0.5f, 0.5f, 0.5f)) * (_e644 * 0.05f))));
n = _e712;
let _e713 = mjJ;
let _e714 = dot(_e712, _e713);
let _e716 = (*rd);
let _e719 = clamp(-(dot(_e712, _e716)), 0f, 1f);
if (_e714 > 0.16f) {
phi_6502_ = _e714;
} else {
param_76 = max((_e714 + 0.16f), 0f);
let _e723 = mjSq_f((&param_76));
phi_6502_ = (_e723 * 1.5625f);
}
let _e726 = phi_6502_;
param_77 = clamp(((dot(_e712, vec3<f32>(-0.87038827f, 0.34815532f, -0.34815532f)) * 0.68f) + 0.32f), 0f, 1f);
let _e730 = mjSq_f((&param_77));
let _e735 = given.uKind[0i];
let _e740 = given.uDrone;
let _e742 = mjGain;
let _e748 = (vec3<f32>(0.066f, 0.078f, 0.102f) * mix(vec3<f32>(1f, 1f, 1f), (((_e735 * 0.55f) + vec3<f32>(0.25f, 0.25f, 0.25f)) * vec3<f32>(0.55f, 0.6f, 0.75f)), vec3((clamp(((0.9f * _e740) * _e742), 0f, 1f) * (1f - smoothstep(-0.5f, 0.35f, _e714))))));
let _e749 = n;
let _e751 = clamp(dot(_e749, vec3<f32>(0.8320503f, 0f, 0.5547002f)), 0f, 1f);
let _e752 = n[1u];
let _e759 = given.uMic;
let _e761 = mjGain;
let _e764 = (((vec3<f32>(0.08f, 0.074f, 0.068f) * _e751) * _e751) * (1f + ((1.5f * _e759) * _e761)));
let _e767 = n[0u];
let _e773 = ((vec3<f32>(0.34f, 0.28f, 0.2f) * clamp((0.35f - (0.65f * _e752)), 0f, 1f)) * (0.12f + (0.88f * clamp((0.45f - (0.6f * _e767)), 0f, 1f))));
let _e774 = mjTop;
param_78 = (((_e618 - _e774) + 0.16f) * 14.285714f);
let _e778 = mjBell_f((&param_78));
let _e780 = n[1u];
let _e784 = mjTop;
let _e786 = mjTop;
let _e796 = (mix((1f - ((0.45f * _e778) * smoothstep(-0.1f, 0.3f, _e780))), (0.12f + (0.5f * smoothstep((_e784 - 0.25f), _e786, _e618))), _e634) * ((0.4f + (0.6f * smoothstep(0f, 0.5f, _e618))) * smoothstep(-0.02f, 0.07f, _e618)));
let _e799 = given.uOwn[6i];
phi_6512_ = _e773;
phi_6510_ = _e764;
phi_6507_ = _e730;
phi_6504_ = _e748;
if (_e799 != 0f) {
let _e801 = mjDark_f();
let _e807 = ((1f - (0.86f * _e801)) + (0.7f * max(-(_e799), 0f)));
let _e813 = mjDark_f();
phi_6512_ = (_e773 * (1f - (0.7f * _e813)));
phi_6510_ = (_e764 * _e807);
phi_6507_ = (_e730 * ((_e807 * 0.8f) + 0.2f));
phi_6504_ = (_e748 * _e807);
}
let _e818 = phi_6512_;
let _e820 = phi_6510_;
let _e822 = phi_6507_;
let _e824 = phi_6504_;
phi_6508_ = _e824;
phi_6505_ = _e726;
if (_e799 < 0f) {
phi_6508_ = (_e824 + vec3((_e799 * -0.16f)));
phi_6505_ = mix(_e726, (0.5f + (0.25f * _e714)), (-0.6f * _e799));
}
let _e835 = phi_6508_;
let _e837 = phi_6505_;
let _e838 = mjS;
let _e841 = g[0u];
let _e853 = (((((_e838 * 1.05f) * _e837) * mix(1f, clamp((0.2f + (1.2f * _e841)), 0f, 1f), _e634)) + ((vec3<f32>(0.36f, 0.4f, 0.46f) * _e822) * _e796)) + (((_e835 + _e820) + _e818) * _e796));
light = _e853;
param_79 = ((_e714 - 0.3f) * 2.9411764f);
let _e856 = mjBell_f((&param_79));
let _e858 = given.uHits;
let _e859 = mjRing_f();
let _e861 = mjB;
param_80 = ((_e618 - _e859) / select(0.12f, 0.08f, _e861));
let _e864 = mjBell_f((&param_80));
let _e865 = (_e858 * _e864);
let _e867 = given.uTravel;
let _e870 = given.uTime;
let _e876 = mjB;
param_81 = (((_e618 - select(1.56f, 1.55f, _e876)) - (0.03f * sin(_e669))) * 16.666668f);
let _e883 = mjBell_f((&param_81));
param_82 = ((_e625 - (0.35f + (0.8f * sin(((_e867 * 0.21f) + (_e870 * 0.05f)))))) * 1.6666666f);
let _e886 = mjBell_f((&param_82));
let _e889 = given.uPhrase;
let _e891 = mjGain;
let _e892 = (((_e883 * _e886) * _e889) * _e891);
let _e896 = (0.045f + (0.75f * pow((1f - _e719), 5f)));
let _e897 = (*rd);
let _e898 = n;
let _e901 = reflect(_e897, normalize(mix(_e662, _e898, vec3<f32>(0.25f, 0.25f, 0.25f))));
let _e908 = sin((_e625 * 5f));
let _e910 = (((_e618 - 0.27f) - (0.035f * sin((_e669 + 0.6f)))) - (0.02f * _e908));
let _e911 = mjB;
phi_6514_ = _e901;
if _e911 {
param_83 = (_e910 * 33.333336f);
let _e913 = mjBell_f((&param_83));
phi_6514_ = normalize((_e901 + vec3<f32>(0f, (((0.6f * _e913) * _e910) * 33.333336f), 0f)));
}
let _e921 = phi_6514_;
let _e924 = given.uOwn[4i];
let _e925 = (_e924 > 0f);
if _e925 {
let _e926 = mjB;
phi_6515_ = mix(select(1.6f, 0.12f, _e926), 0.16f, _e924);
} else {
let _e929 = mjB;
phi_6515_ = select(1.6f, 0.12f, _e929);
}
let _e932 = phi_6515_;
param_84 = _e589;
param_85 = _e921;
param_86 = _e932;
let _e933 = mjMirror_f((&param_84), (&param_85), (&param_86));
let _e934 = mjB;
if !(_e934) {
param_87 = ((_e614 * vec3<f32>(1.5f, 1.8f, 1.5f)) + vec3<f32>(4.2f, 1f, 0.3f));
let _e938 = noise_ff((&param_87));
param_88 = ((_e614 * 4.3f) + vec3<f32>(8f, 8f, 8f));
let _e941 = noise_ff((&param_88));
let _e949 = given.uKind[1i];
let _e955 = given.uPad;
let _e957 = mjGain;
let _e970 = mjC;
let _e973 = clamp(((_e618 - _e970) * 1.0638298f), -0.97f, 0.97f);
let _e982 = (_e614 * 3f);
param_89 = _e982;
let _e983 = noise_ff((&param_89));
param_90 = (_e982 + vec3<f32>(5f, 5f, 5f));
let _e985 = noise_ff((&param_90));
param_91 = ((vec2<f32>(_e625, log(((1f + sin(_e973)) / cos((_e973 * 1.2f))))) * 7.5f) + (vec2<f32>(_e983, _e985) * 1.4f));
let _e989 = mjCraze_f((&param_91));
let _e990 = mjPx;
let _e994 = ((_e990 * 7.5f) / max((_e616 * _e719), 0.12f));
let _e1008 = given.uTexture;
let _e1010 = mjGain;
param_92 = ((_e614 * 2.1f) + vec3<f32>(4f, 4f, 4f));
let _e1020 = noise_ff((&param_92));
let _e1048 = given.uKind[3i];
let _e1055 = given.uKind[4i];
phi_6525_ = mix((((((((mix(vec3<f32>(0.9f, 0.895f, 0.865f), (vec3<f32>(0.9f, 0.895f, 0.865f) * mix(vec3<f32>(0.93f, 0.7f, 0.55f), ((_e949 * 0.6f) + vec3<f32>(0.4f, 0.4f, 0.4f)), vec3<f32>(0.25f, 0.25f, 0.25f))), vec3(clamp((((smoothstep(0.42f, 0.72f, (_e938 + (0.35f * (_e941 - 0.5f)))) * _e644) * (0.3f + ((1.1f * _e955) * _e957))) * (0.5f + (0.6f * _e856))), 0f, 1f))) * (0.97f + (0.05f * _e941))) * (vec3<f32>(1f, 1f, 1f) - ((((vec3<f32>(0.42f, 0.5f, 0.58f) * ((((1f - smoothstep(0.004f, (0.012f + _e994), _e989)) * min(1f, (1f / (0.6f + (8f * _e994))))) * _e644) * smoothstep(0.1f, 0.35f, _e719))) * clamp((0.2f + ((1.2f * _e1008) * _e1010)), 0f, 1f)) * (0.12f + (0.88f * _e856))) * (0.35f + (0.65f * smoothstep(0.3f, 0.6f, (_e1020 + (0.2f * _e1008)))))))) * (1f - (0.25f * (1f - smoothstep(0f, 0.1f, _e618))))) * _e853) * (1f + (((0.1f * _e658) * (_e661 - 0.5f)) * _e644))) + (((_e933 * min(_e896, 0.2f)) * 0.5f) * _e635)) + ((mix(vec3<f32>(1f, 0.97f, 0.92f), _e1048, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e892) * 0.8f)), (mix(vec3<f32>(1f, 0.97f, 0.92f), _e1055, vec3<f32>(0.4f, 0.4f, 0.4f)) * 1.15f), vec3((0.75f * _e865)));
} else {
let _e1061 = smoothstep(-0.012f, 0.012f, _e910);
let _e1063 = mjTop;
let _e1065 = mjTop;
let _e1067 = smoothstep((_e1063 - 0.075f), (_e1065 - 0.01f), _e618);
let _e1073 = given.uKind[1i];
let _e1078 = given.uPad;
let _e1080 = mjGain;
param_93 = (_e614 * vec3<f32>(13f, 1.6f, 13f));
let _e1084 = noise_ff((&param_93));
let _e1092 = mjPx;
let _e1094 = (_e1092 / max(_e719, 0.15f));
param_94 = ((_e614 * 1.7f) + vec3<f32>(2f, 2f, 2f));
let _e1097 = noise_ff((&param_94));
let _e1098 = smoothstep(0.3f, 0.75f, _e1097);
param_95 = (_e614 * 24f);
let _e1100 = noise_ff((&param_95));
let _e1102 = (0.16f * (_e1100 - 0.5f));
param_96 = _e614;
param_97 = 6.1f;
param_98 = 1.3f;
param_99 = _e1094;
param_100 = _e1102;
let _e1103 = mjSpots_f((&param_96), (&param_97), (&param_98), (&param_99), (&param_100));
param_101 = _e614;
param_102 = 9.7f;
param_103 = 5.1f;
param_104 = _e1094;
param_105 = _e1102;
let _e1105 = mjSpots_f((&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
param_106 = _e614;
param_107 = 14.5f;
param_108 = 8.7f;
param_109 = _e1094;
param_110 = _e1102;
let _e1108 = mjSpots_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110));
param_111 = _e614;
param_112 = 22f;
param_113 = 2.9f;
param_114 = _e1094;
param_115 = 0f;
let _e1111 = mjSpots_f((&param_111), (&param_112), (&param_113), (&param_114), (&param_115));
param_116 = _e614;
param_117 = 33f;
param_118 = 6.3f;
param_119 = _e1094;
param_120 = 0f;
let _e1114 = mjSpots_f((&param_116), (&param_117), (&param_118), (&param_119), (&param_120));
param_121 = (_e614 * 40f);
let _e1124 = noise_ff((&param_121));
let _e1128 = (max(max(max(max((_e1103 * _e1098), (0.95f * _e1105)), (0.9f * _e1108)), (0.8f * _e1111)), ((0.7f * _e1114) * (1f - (0.6f * _e1098)))) * (((_e644 * _e1061) * smoothstep(0.3f, 0.5f, _e618)) * (0.7f + (0.5f * _e1124))));
let _e1131 = mjTop;
param_122 = vec2<f32>((0.5f + (_e625 * 0.3f)), (1f - (_e618 / _e1131)));
let _e1135 = piece_f((&param_122));
m_2 = _e1135;
let _e1139 = m_2[3u];
let _e1141 = mjGain;
let _e1147 = light[1u];
let _e1156 = given.uTexture;
let _e1158 = mjGain;
let _e1166 = m_2[3u];
param_123 = (_e614 * 9f);
let _e1192 = noise_ff((&param_123));
let _e1200 = given.uKind[3i];
let _e1206 = given.uKind[4i];
phi_6525_ = (mix(((((mix(vec3<f32>(0.012f, 0.0105f, 0.011f), vec3<f32>(0.16f, 0.07f, 0.03f), vec3((_e1067 * 0.8f))) + (((((((_e1073 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * vec3<f32>(0.13f, 0.042f, 0.016f)) * _e1078) * _e1080) * (0.12f + (smoothstep(0.8f, 1.75f, _e618) * smoothstep(0.3f, 0.7f, _e1084)))) * (1f - _e1067))) * _e853) + (((mix(vec3<f32>(0.5f, 0.53f, 0.56f), (vec3<f32>(0.2f, 0.2f, 0.2f) + _e1135.xyz), vec3(clamp(((_e1139 * 0.8f) * _e1141), 0f, 1f))) * (((0.07f + (0.3f * _e1147)) + (0.75f * pow(clamp(dot(_e921, vec3<f32>(-0.87038827f, 0.34815532f, -0.34815532f)), 0f, 1f), 3f))) * (((0.6f + ((0.6f * _e1156) * _e1158)) + ((0.9f * _e658) * (0.3f + (0.7f * _e661)))) + (0.3f * _e1166)))) * _e1128) * 0.8f)) + (((_e933 * ((((_e896 * 1.35f) + 0.015f) * (1f - (0.45f * _e1128))) * mix(0.3f, 1f, _e644))) * (1f - (0.8f * _e634))) * (0.5f + (0.5f * _e796)))), ((vec3<f32>(0.3f, 0.2f, 0.135f) * _e853) * (0.85f + (0.3f * _e1192))), vec3((1f - _e1061))) + (((mix(vec3<f32>(1f, 0.97f, 0.92f), _e1200, vec3<f32>(0.45f, 0.45f, 0.45f)) * _e892) * 0.4f) + ((mix(vec3<f32>(1f, 0.97f, 0.92f), _e1206, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e865) * 0.3f)));
}
let _e1213 = phi_6525_;
let _e1214 = (_e924 != 0f);
phi_4589_ = _e1214;
if !(_e1214) {
let _e1218 = given.uOwn[5i];
phi_4589_ = (_e1218 > 0f);
}
let _e1221 = phi_4589_;
phi_6534_ = 0.5f;
phi_6529_ = 0.5f;
phi_6516_ = _e1221;
loop {
let _e1223 = phi_6534_;
let _e1225 = phi_6529_;
let _e1227 = phi_6516_;
local_17 = _e1223;
local_18 = _e1225;
local_19 = _e1223;
local_20 = _e1225;
local_21 = _e1225;
local_22 = _e1223;
local_23 = _e1223;
local_24 = _e1225;
local_25 = _e1223;
if _e1227 {
param_124 = (_e614 * 26f);
let _e1229 = noise_ff((&param_124));
param_125 = ((_e614 * vec3<f32>(2f, 3f, 2f)) + vec3<f32>(2f, 2f, 2f));
let _e1232 = noise_ff((&param_125));
local_27 = _e1229;
local_28 = _e1232;
continue;
} else {
break;
}
continuing {
let _e1569 = local_27;
phi_6534_ = _e1569;
let _e1572 = local_28;
phi_6529_ = _e1572;
phi_6516_ = false;
}
}
phi_6522_ = _e1213;
phi_6517_ = _e925;
loop {
let _e1234 = phi_6522_;
let _e1236 = phi_6517_;
local_30 = _e1234;
if _e1236 {
let _e1245 = (((_e618 - 0.24f) - (0.05f * sin((_e681 + 1.1f)))) - (0.03f * sin((_e625 * 7f))));
param_126 = vec2<f32>(((sin(_e625) * 5f) + 9f), ((cos(_e625) * 5f) + (_e618 * 0.8f)));
let _e1256 = noise_f((&param_126));
param_127 = (_e1245 * 16.666668f);
let _e1263 = mjBell_f((&param_127));
let _e1266 = clamp((((1.15f - (0.42f * _e618)) + (0.45f * (_e1256 - 0.5f))) + (0.5f * _e1263)), 0f, 1f);
let _e1269 = given.uKind[1i];
let _e1270 = (_e1269 * _e1269);
let _e1283 = mjTop;
let _e1285 = mjTop;
param_128 = _e686;
let _e1289 = mjBell_f((&param_128));
let _e1296 = local_17;
let _e1299 = given.uTexture;
let _e1300 = mjGain;
let _e1312 = given.uPad;
let _e1314 = mjGain;
let _e1334 = local_18;
let _e1342 = given.uKind[3i];
let _e1348 = given.uKind[4i];
local_29 = mix(_e1234, (mix((((mix(mix(mix(((_e1270 * 1.15f) + vec3<f32>(0.14f, 0.14f, 0.14f)), (_e1270 * 0.8f), vec3(clamp((_e1266 * 1.3f), 0f, 1f))), ((_e1270 * _e1270) * 0.9f), vec3(smoothstep(0.55f, 1.2f, _e1266))), vec3<f32>(0.5f, 0.42f, 0.32f), vec3(((0.55f * smoothstep((_e1283 - 0.07f), (_e1285 - 0.01f), _e618)) + ((0.12f * _e1289) * _e644)))) * (((0.86f + ((0.28f * _e1296) * (0.4f + (_e1299 * _e1300)))) * (1f + (((0.5f * _e658) * (_e661 - 0.3f)) * _e644))) * (1f + (((0.35f * _e1312) * _e1314) * (_e1256 - 0.3f))))) * _e853) + (((_e933 * ((_e896 * 1.2f) + 0.012f)) * (1f - (0.8f * _e634))) * (0.5f + (0.5f * _e796)))), ((vec3<f32>(0.34f, 0.24f, 0.16f) * _e853) * (0.85f + (0.3f * _e1334))), vec3((1f - smoothstep(-0.012f, 0.012f, _e1245)))) + (((mix(vec3<f32>(1f, 0.97f, 0.92f), _e1342, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e892) * 0.5f) + ((mix(vec3<f32>(1f, 0.97f, 0.92f), _e1348, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e865) * 0.45f))), vec3(_e924));
continue;
} else {
break;
}
continuing {
let _e1576 = local_29;
phi_6522_ = _e1576;
phi_6517_ = false;
}
}
let _e1582 = local_30;
phi_6521_ = _e1582;
phi_6518_ = (_e924 < 0f);
loop {
let _e1358 = phi_6521_;
let _e1360 = phi_6518_;
local_32 = _e1358;
if _e1360 {
let _e1365 = local_19;
let _e1369 = local_20;
let _e1375 = given.uKind[1i];
let _e1379 = n[1u];
let _e1381 = local_21;
let _e1386 = local_22;
let _e1392 = given.uPad;
let _e1410 = local_23;
let _e1414 = given.uTexture;
let _e1416 = mjGain;
let _e1426 = given.uKind[3i];
let _e1433 = given.uKind[4i];
local_31 = mix(_e1358, ((((((mix(((((_e735 * _e735) * 0.85f) + vec3<f32>(0.015f, 0.015f, 0.015f)) * ((0.66f + (0.4f * _e1365)) + (0.35f * _e1369))), (((_e1375 * _e1375) * 0.8f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((((0.6f * smoothstep(0.35f, 0.95f, ((_e1379 + (0.5f * (_e1381 - 0.5f))) + (0.25f * _e1386)))) * (0.5f + (0.5f * _e1392))) * _e635))) * (1f - (((0.22f * (0.5f - (0.5f * cos((_e652 * 12.566371f))))) * _e644) * (0.35f + _e658)))) * (1f - ((0.5f * smoothstep(0.72f, 0.85f, _e1410)) * (0.3f + ((0.7f * _e1414) * _e1416))))) * _e853) * 1.05f) + ((mix(vec3<f32>(1f, 0.97f, 0.92f), _e1426, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e892) * 0.35f)) + ((mix(vec3<f32>(1f, 0.97f, 0.92f), _e1433, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e865) * 0.9f)), vec3(-(_e924)));
continue;
} else {
break;
}
continuing {
let _e1584 = local_31;
phi_6521_ = _e1584;
phi_6518_ = false;
}
}
let _e1443 = given.uOwn[5i];
let _e1593 = local_32;
phi_6520_ = _e1593;
phi_6519_ = (_e1443 > 0f);
loop {
let _e1446 = phi_6520_;
let _e1448 = phi_6519_;
local_26 = _e1446;
if _e1448 {
let _e1449 = mjC;
let _e1452 = (((_e618 - _e1449) * 4.255319f) + 0.5f);
let _e1453 = floor(_e1452);
let _e1471 = mjPx;
let _e1472 = (_e1471 * 1.2f);
let _e1478 = local_24;
let _e1487 = mjC;
let _e1491 = mjC;
let _e1496 = mjC;
let _e1510 = local_25;
let _e1515 = given.uTexture;
let _e1522 = given.uKind[2i];
local_33 = mix(_e1446, ((((((_e1522 * _e1522) * 0.8f) + vec3<f32>(0.01f, 0.01f, 0.01f)) * _e853) * (0.9f + (0.8f * _e658))) + (_e1446 * 0.12f)), vec3((_e1443 * (max(((1f - smoothstep((0.062f - _e1472), (_e1472 + 0.07f), (length((vec2<f32>((fract(((_e625 * 2.069014f) + (0.5f * (_e1453 - (floor((_e1453 / 2f)) * 2f))))) - 0.5f), ((_e1452 - _e1453) - 0.5f)) * vec2<f32>((0.48332196f * max(_e616, 0.2f)), 0.235f))) + (0.02f * (_e1478 - 0.5f))))) * step(abs(_e1453), 2f)), (1f - smoothstep((0.018f - _e1472), (_e1472 + 0.026f), (min(abs(((_e618 - _e1487) - 0.66f)), min((abs(((_e618 - _e1491) - 0.73f)) + 0.012f), abs(((_e618 - _e1496) + 0.64f)))) + (0.008f * _e908))))) * (((0.62f + (0.38f * _e1510)) * _e635) * (0.75f + (0.25f * _e1515)))))));
continue;
} else {
break;
}
continuing {
let _e1595 = local_33;
phi_6520_ = _e1595;
phi_6519_ = false;
}
}
let _e1536 = given.uKeys;
let _e1538 = mjGain;
let _e1542 = given.uKind[3i];
let _e1546 = mjTop;
let _e1548 = mjTop;
let _e1552 = local_26;
return (_e1552 + (((mix(vec3<f32>(1f, 0.8f, 0.5f), _e1542, vec3<f32>(0.3f, 0.3f, 0.3f)) * ((_e634 * _e1536) * _e1538)) * 0.35f) * smoothstep((_e1546 - 0.35f), _e1548, _e618)));
}
fn mjAir_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: f32;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var phi_6468_: vec3<f32>;
var phi_6467_: f32;
var local_34: vec3<f32>;
var phi_6469_: vec3<f32>;
var local_35: vec3<f32>;
var local_36: vec3<f32>;
let _e506 = (*rd_1)[1u];
let _e507 = (*rd_1);
let _e511 = (_e506 / max(length(_e507.xz), 0.001f));
let _e513 = (*rd_1)[0u];
let _e515 = (*rd_1)[2u];
let _e517 = (_e513 / max(_e515, 0.1f));
let _e518 = mjDark_f();
let _e523 = given.uKind[3i];
let _e524 = (_e523 * _e523);
let _e527 = given.uKind[2i];
let _e538 = given.uTravel;
let _e542 = vec2<f32>(((_e517 * 2.2f) + (_e538 * 0.006f)), (_e511 * 11f));
param_129 = _e542;
let _e543 = noise_f((&param_129));
param_130 = ((_e542 * 2.7f) + vec2<f32>(5f, 5f));
let _e547 = noise_f((&param_130));
param_131 = ((_e517 + 0.42f) * 2.6f);
let _e556 = mjSq_f((&param_131));
param_132 = ((_e511 - 0.03f) * 7f);
let _e560 = mjSq_f((&param_132));
let _e562 = exp((-(_e556) - _e560));
let _e565 = given.uKind[4i];
let _e570 = given.uLevel;
let _e574 = mjS;
phi_6468_ = ((mix(((_e524 * 1.05f) + vec3<f32>(0.05f, 0.05f, 0.05f)), ((mix(_e523, _e527, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e523) * 0.75f), vec3(smoothstep(0f, 0.42f, _e511))) * (0.9f + (0.3f * smoothstep(0.4f, 0.75f, ((0.6f * _e543) + (0.35f * _e547)))))) + ((((((_e565 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e562) * (0.28f + (0.4f * _e570))) * _e574) * 0.5f));
phi_6467_ = 0f;
loop {
let _e579 = phi_6468_;
let _e581 = phi_6467_;
local_34 = _e579;
local_36 = _e579;
if (_e581 < 3f) {
let _e585 = (2f + _e581);
param_133 = vec2<f32>(((_e517 * _e585) + (_e581 * 7.3f)), _e585);
let _e590 = noise_f((&param_133));
param_134 = vec2<f32>((_e517 * 11f), _e581);
let _e595 = noise_f((&param_134));
local_35 = mix(_e579, (mix(_e524, (_e527 * _e527), vec3((0.4f + (0.2f * _e581)))) * (0.75f - (0.14f * _e581))), vec3(((1f - smoothstep(-0.0015f, 0.0015f, (_e511 - (((0.075f - (0.02f * _e581)) * ((0.25f + (1.3f * _e590)) + (0.2f * _e595))) * smoothstep(-0.1f, 0.35f, abs(((_e517 + 0.12f) + (0.25f * _e581)))))))) * step(0f, _e511))));
continue;
} else {
break;
}
continuing {
let _e673 = local_35;
phi_6468_ = _e673;
phi_6467_ = (_e581 + 1f);
}
}
let _e678 = local_36;
phi_6469_ = _e678;
if (_e511 < 0f) {
let _e622 = -(_e511);
let _e623 = max(_e622, 0.004f);
let _e629 = given.uTime;
param_135 = vec2<f32>(((_e517 * (1f / _e623)) * 5f), ((2.6f / _e623) + (_e629 * 0.12f)));
let _e633 = noise_f((&param_135));
let _e637 = (_e633 * exp((-0.012f / _e623)));
let _e648 = mjS;
let _e653 = given.uHits;
let _e663 = local_34;
phi_6469_ = mix(_e663, ((mix(((_e527 * _e527) * 0.6f), _e524, vec3((exp((_e511 * 7f)) * 0.75f))) * (0.82f + (0.3f * _e637))) + ((((_e648 * _e562) * 0.3f) * _e637) + ((((_e565 * _e653) * _e637) * _e637) * 0.15f))), vec3(smoothstep(0f, 0.003f, _e622)));
}
let _e666 = phi_6469_;
return ((_e666 * (1f - (0.93f * _e518))) * (0.85f + (0.3f * _e570)));
}
fn mjLit_f(q_13: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: f32;
var param_146: f32;
var phi_6461_: f32;
var phi_6463_: f32;
var phi_6462_: vec3<f32>;
let _e511 = given.uHits;
let _e514 = ((0.24f * _e511) * (1f - _e511));
let _e515 = mjB;
let _e518 = given.uTone;
let _e522 = given.uOwn[6i];
let _e524 = max(-(_e522), 0f);
let _e528 = (*q_13);
param_136 = _e528;
let _e529 = mjL;
param_137 = _e529;
param_138 = (mix(select(0.11f, 0.16f, _e515), 0.04f, _e518) * (1f + (2.5f * _e524)));
param_139 = _e514;
let _e530 = mjShade_f((&param_136), (&param_137), (&param_138), (&param_139));
let _e532 = (*q_13)[2u];
phi_6461_ = _e530;
if (_e532 > 1.19f) {
let _e534 = mjTw;
phi_6461_ = (_e530 * _e534);
}
let _e537 = phi_6461_;
let _e538 = mjY;
let _e539 = mjRing_f();
param_140 = ((_e538 - _e539) * 6.25f);
let _e542 = mjBell_f((&param_140));
let _e544 = (*q_13);
param_141 = _e544;
let _e545 = mjPatch_f((&param_141), (&param_142));
let _e546 = param_142;
let _e547 = (*n_1);
let _e548 = mjL;
let _e553 = (1f - _e537);
let _e558 = (*n_1);
let _e561 = (*q_13);
param_143 = _e561;
param_144 = vec3<f32>(-0.87038827f, 0.34815532f, -0.34815532f);
param_145 = 0.34f;
param_146 = _e514;
let _e562 = mjShade_f((&param_143), (&param_144), (&param_145), (&param_146));
let _e564 = (*q_13);
let _e565 = (vec3<f32>(0f, 1f, 0f) - _e564);
let _e566 = dot(_e565, _e565);
let _e567 = (*n_1);
let _e576 = (*q_13);
let _e580 = max((length(_e576.xz) - 0.4f), 0f);
let _e586 = (*q_13)[1u];
let _e594 = (*q_13)[0u];
let _e596 = max((_e594 + 3f), 0f);
let _e599 = exp((_e596 * -0.14f));
let _e604 = given.uCue;
let _e608 = given.uMic;
let _e610 = mjGain;
let _e615 = given.uDrone;
let _e616 = mjGain;
let _e619 = (clamp((_e615 * _e616), 0f, 1f) * _e553);
let _e622 = given.uKind[0i];
let _e628 = (((vec3<f32>(0.31f, 0.295f, 0.275f) * (0.72f + (0.35f * _e599))) * ((1f + (0.35f * _e604)) + ((0.3f * _e608) * _e610))) * mix(vec3<f32>(1f, 1f, 1f), ((_e622 * 0.55f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.6f * _e619))));
let _e631 = ((clamp(dot(_e558, vec3<f32>(-0.87038827f, 0.34815532f, -0.34815532f)), 0f, 1f) * _e562) * (1f - (0.45f * _e619)));
phi_6463_ = _e631;
phi_6462_ = _e628;
if (_e522 != 0f) {
let _e633 = mjDark_f();
let _e640 = mjDark_f();
phi_6463_ = (_e631 * ((1f - (0.85f * _e640)) * (1f + (0.4f * _e524))));
phi_6462_ = (_e628 * (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.13f, 0.16f, 0.22f), vec3(_e633)) * (1f + (0.75f * _e524))));
}
let _e648 = phi_6463_;
let _e650 = phi_6462_;
let _e651 = mjTop;
let _e654 = mjF[0u];
let _e657 = (*q_13);
let _e658 = (vec3<f32>(0f, (mix(1.2f, _e651, _e511) * _e654), 0f) - _e657);
let _e659 = mjTop;
let _e660 = mjF[0u];
let _e664 = (*q_13);
let _e665 = (vec3<f32>(0f, ((_e659 * _e660) + 0.15f), 0f) - _e664);
let _e668 = given.uKind[4i];
let _e674 = mjGain;
let _e676 = (*n_1);
let _e688 = given.uKind[3i];
let _e694 = given.uKeys;
let _e696 = mjGain;
let _e698 = (*n_1);
let _e710 = mjS;
return ((((_e710 * _e546) * ((_e545 * clamp((dot(_e547, _e548) * 1.15f), 0f, 1f)) * (_e537 + ((0.5f * _e553) * (_e511 * _e542))))) + ((vec3<f32>(0.38f, 0.385f, 0.39f) * _e648) * (0.7f + (0.5f * _e599)))) + ((_e650 + (((((((((_e668 * 0.6f) + vec3<f32>(0.4f, 0.4f, 0.4f)) * vec3<f32>(1f, 0.9f, 0.75f)) * 0.5f) * _e511) * _e674) * clamp((dot(_e676, _e658) / length(_e658)), 0f, 1f)) / vec3((0.5f + dot(_e658, _e658)))) + ((((((((_e688 * 0.4f) + vec3<f32>(0.6f, 0.6f, 0.6f)) * vec3<f32>(1f, 0.82f, 0.6f)) * 0.6f) * _e694) * _e696) * clamp((dot(_e698, _e665) / length(_e665)), 0f, 1f)) / vec3((0.4f + dot(_e665, _e665)))))) * ((1f - ((0.8f * clamp((dot(_e567, _e565) / sqrt(_e566)), 0f, 1f)) / max(_e566, 1f))) * (1f - ((0.6f * exp((_e580 * -5f))) * exp((_e586 * -8f)))))));
}
fn mjWall_f(q_14: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec3<f32>;
var param_154: vec3<f32>;
var phi_6464_: vec3<f32>;
let _e506 = (*q_14);
param_147 = ((_e506.xy * 0.9f) + vec2<f32>(3f, 3f));
let _e510 = noise_f((&param_147));
let _e511 = (*q_14);
param_148 = ((_e511.xy * vec2<f32>(2.3f, 3.1f)) + vec2((9f * _e510)));
let _e517 = noise_f((&param_148));
param_149 = 0.5f;
let _e518 = rot_f((&param_149));
let _e519 = (*q_14);
let _e522 = ((_e518 * _e519.xy) * vec2<f32>(2.6f, 7f));
param_150 = _e522;
let _e523 = noise_f((&param_150));
param_151 = (_e522 + vec2<f32>(0.16f, 0.3f));
let _e525 = noise_f((&param_151));
let _e527 = (*q_14);
param_152 = (_e527.xy * 24f);
let _e530 = noise_f((&param_152));
let _e534 = mjB;
let _e537 = mix(vec3<f32>(0.8f, 0.735f, 0.635f), vec3<f32>(0.87f, 0.86f, 0.83f), vec3(select(0f, 1f, _e534)));
let _e540 = given.uOwn[7i];
phi_6464_ = _e537;
if (_e540 > 0f) {
let _e544 = given.uKind[0i];
phi_6464_ = mix(_e537, (((_e544 * _e544) * 0.9f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e540));
}
let _e551 = phi_6464_;
let _e557 = mjB;
let _e562 = (*q_14);
param_153 = _e562;
param_154 = normalize(vec3<f32>((((_e523 - _e525) + (0.35f * (_e530 - 0.5f))) * select(0.08f, 0.05f, _e557)), 0f, -1f));
let _e563 = mjLit_f((&param_153), (&param_154));
let _e566 = (*q_14)[1u];
let _e573 = (*q_14)[1u];
return ((((_e551 * ((0.95f + (0.07f * _e510)) + (0.05f * _e517))) * _e563) * (1f - (0.45f * exp((_e566 * -9f))))) * (1f - (0.16f * smoothstep(2f, 4.5f, _e573))));
}
fn mjWood_f(q_15: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var phi_6465_: vec3<f32>;
var phi_6466_: vec3<f32>;
let _e503 = (*q_15);
param_155 = ((_e503 * vec2<f32>(0.5f, 1.6f)) + vec2<f32>(4f, 4f));
let _e506 = noise_f((&param_155));
let _e508 = (*q_15)[0u];
let _e512 = (*q_15)[1u];
param_156 = vec2<f32>(((_e508 * 0.35f) + 2f), ((_e512 * 8f) + (5f * _e506)));
let _e517 = noise_f((&param_156));
let _e518 = (*q_15)[0u];
let _e520 = (*q_15)[1u];
param_157 = vec2<f32>((_e518 * 2.2f), (_e520 * 26f));
let _e523 = noise_f((&param_157));
let _e533 = (mix(vec3<f32>(0.72f, 0.58f, 0.43f), vec3<f32>(0.95f, 0.83f, 0.68f), vec3(clamp(((0.25f + (0.55f * _e517)) + (0.35f * _e523)), 0f, 1f))) * (0.92f + (0.14f * _e506)));
let _e536 = given.uOwn[7i];
phi_6465_ = _e533;
if (_e536 > 0f) {
let _e540 = given.uKind[2i];
phi_6465_ = mix(_e533, ((_e540 * _e540) * ((0.55f + (0.4f * _e517)) + (0.2f * _e523))), vec3(_e536));
}
let _e550 = phi_6465_;
phi_6466_ = _e550;
if (_e536 < 0f) {
let _e554 = given.uKind[0i];
let _e558 = (*q_15);
param_158 = (_e558 * 7f);
let _e560 = noise_f((&param_158));
let _e563 = (*q_15);
param_159 = (_e563 * 31f);
let _e565 = noise_f((&param_159));
phi_6466_ = mix(_e550, ((((_e554 * _e554) * 0.8f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * ((0.7f + (0.35f * _e560)) + (0.3f * _e565))), vec3(-(_e536)));
}
let _e573 = phi_6466_;
return _e573;
}
fn mjRoom_f(ro: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var e_1: vec3<f32>;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var param_162: vec2<f32>;
var param_163: f32;
var q_16: vec3<f32>;
var param_164: vec2<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var phi_2894_: bool;
var phi_2900_: bool;
var phi_2997_: bool;
var phi_6473_: vec3<f32>;
var phi_6470_: bool;
var phi_6472_: vec3<f32>;
var phi_6471_: bool;
var local_37: vec3<f32>;
var local_38: vec3<f32>;
var local_39: vec3<f32>;
var local_40: vec3<f32>;
let _e511 = (*ro)[2u];
let _e514 = (*rd_2)[2u];
let _e516 = (*ro)[2u];
let _e518 = (*rd_2)[2u];
let _e519 = ((1.2f - _e516) / _e518);
let _e520 = (*ro);
let _e521 = (*rd_2);
e_1 = (_e520 + (_e521 * ((-1.2f - _e511) / _e514)));
let _e524 = (*rd_2)[2u];
let _e525 = (_e524 > 0f);
phi_2894_ = _e525;
if _e525 {
let _e526 = (*ro)[2u];
phi_2894_ = (_e526 < -1.2f);
}
let _e529 = phi_2894_;
phi_2900_ = _e529;
if _e529 {
let _e531 = e_1[1u];
phi_2900_ = (_e531 < 0f);
}
let _e534 = phi_2900_;
if _e534 {
let _e536 = e_1[1u];
let _e539 = given.uOwn[7i];
if (_e536 < (-0.34f + (3f * min(_e539, 0f)))) {
let _e544 = e_1[1u];
return (vec3<f32>(0.12f, 0.11f, 0.105f) * (0.5f + (0.5f * exp(((_e544 + 0.34f) * 1.2f)))));
}
let _e552 = e_1[0u];
param_160 = vec3<f32>(_e552, 0f, -1.2f);
let _e554 = mjPatch_f((&param_160), (&param_161));
let _e555 = param_161;
let _e556 = e_1[0u];
let _e557 = e_1[1u];
param_162 = vec2<f32>(_e556, ((_e557 * 0.8f) + 7f));
let _e561 = mjWood_f((&param_162));
let _e562 = mjS;
let _e566 = mjDark_f();
let _e572 = e_1[1u];
let _e578 = e_1[1u];
param_163 = (_e578 * 62.499996f);
let _e580 = mjBell_f((&param_163));
return (((_e561 * ((((_e562 * _e555) * _e554) * 0.36f) + (vec3<f32>(0.26f, 0.28f, 0.31f) * (1f - (0.8f * _e566))))) * (0.55f + (0.35f * exp((_e572 * 5f))))) * (1f + (0.5f * _e580)));
}
let _e585 = (*ro)[1u];
let _e588 = (*rd_2)[1u];
let _e590 = (-(_e585) / min(_e588, -0.0001f));
let _e591 = (*rd_2)[1u];
let _e592 = (_e591 < 0f);
phi_2997_ = _e592;
if _e592 {
let _e593 = (*rd_2)[2u];
phi_2997_ = ((_e593 <= 0f) || (_e590 < _e519));
}
let _e598 = phi_2997_;
if _e598 {
let _e599 = (*ro);
let _e600 = (*rd_2);
let _e602 = (_e599 + (_e600 * _e590));
q_16 = _e602;
param_164 = _e602.xz;
let _e604 = mjWood_f((&param_164));
param_165 = _e602;
param_166 = vec3<f32>(0f, 1f, 0f);
let _e605 = mjLit_f((&param_165), (&param_166));
let _e608 = q_16[2u];
let _e615 = given.uOwn[7i];
return ((_e604 * _e605) * (1f - ((0.4f * exp(((_e608 - 1.2f) * 7f))) * (1f - max(-(_e615), 0f)))));
}
let _e624 = given.uOwn[7i];
phi_6473_ = vec3<f32>(0f, 0f, 0f);
phi_6470_ = (_e624 > -1f);
loop {
let _e627 = phi_6473_;
let _e629 = phi_6470_;
local_39 = _e627;
if _e629 {
let _e630 = (*ro);
let _e631 = (*rd_2);
param_167 = (_e630 + (_e631 * _e519));
let _e634 = mjWall_f((&param_167));
local_38 = _e634;
continue;
} else {
break;
}
continuing {
let _e652 = local_38;
phi_6473_ = _e652;
phi_6470_ = false;
}
}
let _e656 = local_39;
phi_6472_ = _e656;
phi_6471_ = (_e624 < 0f);
loop {
let _e637 = phi_6472_;
let _e639 = phi_6471_;
local_37 = _e637;
if _e639 {
let _e640 = (*rd_2);
param_168 = _e640;
let _e641 = mjAir_f((&param_168));
local_40 = mix(_e637, _e641, vec3(-(_e624)));
continue;
} else {
break;
}
continuing {
let _e658 = local_40;
phi_6472_ = _e658;
phi_6471_ = false;
}
}
let _e646 = local_37;
return _e646;
}
fn mjSt_f(q_17: ptr<function, vec2<f32>>, soft_1: ptr<function, f32>) -> vec2<f32> {
var got: vec2<f32>;
var to: vec2<f32>;
var c_6: vec2<f32>;
var phi_1160_: bool;
var phi_1168_: bool;
var phi_6433_: bool;
var phi_6445_: f32;
var phi_6434_: f32;
var phi_6435_: vec2<f32>;
var phi_6437_: vec2<f32>;
var phi_6438_: vec2<f32>;
var phi_6441_: f32;
let _e502 = mjTop;
let _e504 = mjF[0u];
let _e505 = (_e502 * _e504);
let _e506 = (_e505 - 0.12f);
let _e509 = given.uOwn[3i];
let _e510 = abs(_e509);
got = vec2<f32>(0f, 0f);
let _e512 = (*q_17)[1u];
let _e514 = (_e512 > (_e505 - 0.22f));
phi_1160_ = _e514;
if _e514 {
let _e515 = (*q_17)[1u];
phi_1160_ = (_e515 < (_e505 + 3.2800002f));
}
let _e519 = phi_1160_;
phi_1168_ = _e519;
if _e519 {
let _e521 = (*q_17)[0u];
phi_1168_ = (abs(_e521) < 3.2f);
}
let _e525 = phi_1168_;
phi_6433_ = _e525;
loop {
let _e527 = phi_6433_;
if _e527 {
if (_e509 > 0f) {
phi_6445_ = 0f;
loop {
let _e530 = phi_6445_;
if (_e530 < 13f) {
let _e539 = ((1.15f + fract(((_e530 * 0.382f) + 0.57f))) * _e510);
let _e540 = (*q_17)[1u];
let _e542 = ((_e540 - _e506) / _e539);
if ((_e542 < 0f) || (_e542 > 1.08f)) {
continue;
}
let _e546 = (fract(((_e530 * 0.618f) + 0.13f)) - 0.5f);
let _e550 = (0.75f * _e542);
let _e561 = given.uTime;
let _e571 = ((_e546 * 1.4f) * (0.35f + (1.5f * _e542)));
let _e584 = ((0.011f + (((0.045f * smoothstep(0.62f, 0.8f, _e542)) * (1f - smoothstep(0.86f, 1.06f, _e542))) * (0.7f + (0.3f * sin((_e542 * 150f)))))) * step(_e542, 1.06f));
let _e586 = (*q_17)[0u];
let _e593 = (*soft_1);
let _e595 = (*soft_1);
let _e599 = (*soft_1);
let _e602 = ((1f - smoothstep((_e584 - _e593), (_e584 + _e595), (abs((_e586 - (((_e546 * 0.32f) + ((((_e546 * 2f) * (_e542 * (0.35f + _e550))) * _e539) * 0.7f)) + (((0.05f * _e542) * _e542) * sin(((_e561 * 0.31f) + (_e530 * 1.7f))))))) / sqrt((1f + (_e571 * _e571)))))) * min(1f, (_e584 / _e599)));
let _e604 = got[0u];
if (_e602 > _e604) {
got = vec2<f32>(_e602, smoothstep(0.6f, 0.72f, _e542));
}
continue;
} else {
break;
}
continuing {
phi_6445_ = (_e530 + 1f);
}
}
} else {
phi_6434_ = 0f;
loop {
let _e610 = phi_6434_;
if (_e610 < 4f) {
let _e612 = (_e610 < 0.5f);
if _e612 {
phi_6435_ = vec2<f32>(0f, _e506);
} else {
phi_6435_ = (vec2<f32>(0.18f, _e506) + (((vec2<f32>(0.3f, 0.52f) * _e510) * (0.3f + (0.75f * _e610))) * vec2<f32>((0.5f + (0.2f * _e610)), 0.75f)));
}
let _e625 = phi_6435_;
if _e612 {
phi_6438_ = vec2<f32>(1.5f, 1.75f);
} else {
if (_e610 < 1.5f) {
phi_6437_ = vec2<f32>(-0.85f, 0.95f);
} else {
phi_6437_ = select(vec2<f32>(-0.25f, 0.85f), vec2<f32>(1.05f, 0.12f), vec2((_e610 < 2.5f)));
}
let _e631 = phi_6437_;
phi_6438_ = _e631;
}
let _e633 = phi_6438_;
let _e634 = (_e633 * _e510);
to = _e634;
let _e635 = (*q_17);
let _e636 = (_e635 - _e625);
let _e641 = clamp((dot(_e636, _e634) / max(dot(_e634, _e634), 0.0001f)), 0f, 1f);
let _e643 = to[1u];
let _e646 = to[0u];
let _e654 = given.uTime;
let _e657 = sin(((_e654 * 0.3f) + _e610));
let _e668 = (select(0.02f, 0.034f, _e612) * (1.15f - (0.8f * _e641)));
let _e669 = (*soft_1);
let _e671 = (*soft_1);
let _e675 = (*soft_1);
let _e678 = ((1f - smoothstep((_e668 - _e669), (_e668 + _e671), length(((_e636 - (_e634 * _e641)) - ((vec2<f32>(-(_e643), _e646) * (0.16f * sin((_e641 * 3.1f)))) + vec2<f32>(0f, ((0.02f * _e641) * _e657))))))) * min(1f, (_e668 / _e675)));
let _e680 = got[0u];
if (_e678 > _e680) {
let _e683 = got[1u];
got = vec2<f32>(_e678, _e683);
}
phi_6441_ = 0f;
loop {
let _e686 = phi_6441_;
if (_e686 < 6f) {
let _e688 = (_e686 + 0.9f);
let _e693 = fract(((_e610 * 0.37f) + (_e686 * 0.618f)));
let _e696 = to[1u];
let _e698 = to[0u];
let _e711 = ((((_e636 - (_e634 * (_e688 * 0.15625f))) - (vec2<f32>(-(_e696), _e698) * (0.16f * sin((_e688 * 0.484375f))))) - (vec2<f32>(0.16f, -0.13f) * (_e693 - 0.5f))) - vec2<f32>(0f, ((_e688 * 0.0031249998f) * _e657)));
c_6 = _e711;
let _e718 = c_6[1u];
let _e720 = c_6[0u];
let _e728 = (((0.055f + (0.07f * fract((_e693 * 7.3f)))) * _e510) * (0.82f + (0.18f * cos(((5f * atan2(_e718, (_e720 + 0.00001f))) + _e686)))));
let _e729 = (*soft_1);
let _e731 = (*soft_1);
let _e736 = (1f - smoothstep((_e728 - _e729), (_e728 + _e731), length((_e711 * vec2<f32>(1f, 1.15f)))));
if (_e736 > 0.01f) {
let _e738 = got[0u];
let _e741 = got[1u];
got = vec2<f32>(max(_e736, _e738), mix(_e741, (0.45f + (0.55f * smoothstep(0.01f, 0.1f, length(_e711)))), _e736));
}
continue;
} else {
break;
}
continuing {
phi_6441_ = (_e686 + 1f);
}
}
continue;
} else {
break;
}
continuing {
phi_6434_ = (_e610 + 1f);
}
}
}
continue;
} else {
break;
}
continuing {
phi_6433_ = false;
}
}
let _e750 = got;
return _e750;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var rd_3: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var st: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var q_18: vec3<f32>;
var param_177: vec3<f32>;
var param_178: vec3<f32>;
var phi_5093_: bool;
var phi_5100_: bool;
var phi_6536_: vec2<f32>;
var phi_6537_: f32;
var phi_5235_: bool;
var phi_5362_: bool;
var phi_5450_: bool;
var phi_6540_: f32;
var phi_6538_: f32;
var phi_6548_: f32;
var phi_6547_: f32;
var phi_6542_: f32;
var phi_6550_: f32;
var phi_6553_: f32;
var phi_6545_: f32;
var phi_6544_: i32;
var phi_6567_: f32;
var phi_5535_: bool;
var phi_6575_: f32;
var phi_6565_: f32;
var phi_6566_: f32;
var phi_6564_: f32;
var phi_6577_: f32;
var phi_6590_: f32;
var phi_6581_: f32;
var phi_6579_: i32;
var phi_6598_: vec2<f32>;
var phi_6600_: f32;
var phi_6587_: vec3<f32>;
var phi_6596_: vec3<f32>;
var local_41: bool;
var phi_5713_: bool;
var phi_6594_: vec3<f32>;
var phi_6593_: bool;
var local_42: f32;
var phi_6597_: vec3<f32>;
var phi_6611_: vec3<f32>;
var local_43: vec3<f32>;
var local_44: f32;
var local_45: f32;
var local_46: f32;
var local_47: bool;
var local_48: vec3<f32>;
let _e513 = given.uVar;
mjB = (_e513 > 0.5f);
let _e516 = given.uEnergy;
mjGain = (0.4f + (1.3f * _e516));
mjTop = 1.93f;
let _e519 = mjB;
mjC = select(0.95f, 1.1f, _e519);
let _e523 = given.uOwn[0i];
let _e524 = (_e523 != 0f);
phi_5093_ = _e524;
if !(_e524) {
let _e528 = given.uOwn[1i];
phi_5093_ = (_e528 != 0f);
}
let _e531 = phi_5093_;
phi_5100_ = _e531;
if !(_e531) {
let _e535 = given.uOwn[5i];
phi_5100_ = (_e535 < 0f);
}
let _e538 = phi_5100_;
if _e538 {
if (_e523 > 0f) {
phi_6536_ = mix(vec2<f32>(1f, 1f), vec2<f32>(1.36f, 0.74f), vec2(_e523));
} else {
phi_6536_ = mix(vec2<f32>(1f, 1f), vec2<f32>(0.62f, 1.2f), vec2(-(_e523)));
}
let _e546 = phi_6536_;
mjF[0u] = _e546.x;
mjF[1u] = _e546.y;
let _e551 = mjF[0u];
let _e552 = mjF[1u];
let _e556 = given.uOwn[1i];
let _e567 = given.uOwn[5i];
mjF[2u] = (((min(_e551, _e552) * ((1f - (0.45f * max(-(_e556), 0f))) - (0.62f * max(_e556, 0f)))) * (1f + (0.3f * min(_e567, 0f)))) * 0.97f);
}
let _e575 = given.uLoop;
let _e576 = (6.2831855f * _e575);
let _e578 = (0.05f * sin(_e576));
let _e580 = (0.025f * cos(_e576));
let _e582 = mjB;
mjL = normalize(vec3<f32>(-0.82f, (0.18f + _e580), (select(-0.58f, -0.5f, _e582) - _e578)));
mjJ = normalize(vec3<f32>(-0.86f, (_e580 + 0.3f), (-0.25f - _e578)));
let _e591 = mjB;
if _e591 {
phi_6537_ = 0.8f;
} else {
let _e593 = given.uTone;
phi_6537_ = (_e593 * 0.8f);
}
let _e596 = phi_6537_;
let _e600 = given.uLevel;
let _e604 = given.uCue;
let _e609 = given.uTime;
mjS = ((mix(vec3<f32>(1.22f, 1.05f, 0.84f), vec3<f32>(1.12f, 1.08f, 1f), vec3(_e596)) * ((0.95f + (0.25f * _e600)) + (0.25f * _e604))) * (1f + (0.04f * sin((_e609 * 0.17f)))));
let _e617 = given.uOwn[6i];
if (_e617 > 0f) {
let _e621 = mjS;
mjS = (_e621 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1f, 0.58f, 0.27f), vec3(_e617)));
}
let _e625 = given.uOwn[7i];
let _e626 = (_e625 < 0f);
phi_5235_ = _e626;
if _e626 {
phi_5235_ = (_e617 <= 0f);
}
let _e629 = phi_5235_;
if _e629 {
let _e632 = given.uKind[4i];
let _e638 = mjS;
mjS = (_e638 * mix(vec3<f32>(1f, 1f, 1f), ((_e632 * 0.35f) + vec3<f32>(0.75f, 0.75f, 0.75f)), vec3(-(_e625))));
}
let _e642 = given.uRes[0u];
let _e645 = given.uRes[1u];
let _e646 = (_e642 / _e645);
let _e647 = mjB;
let _e650 = given.uSpace;
let _e655 = (2.15f * min((select(0.98f, 1.4f, _e647) * mix(1.06f, 0.94f, _e650)), (_e646 * 1.6f)));
let _e658 = (0.25f * sin((_e609 * 0.043f)));
let _e663 = vec3<f32>(_e658, (2.8f - (1.55f * max(-(_e625), 0f))), -9f);
ro_1 = _e663;
let _e664 = mjB;
let _e671 = mjB;
let _e674 = ro_1[1u];
let _e679 = (*p_7);
let _e680 = (_e679 - vec2<f32>(((select(0.19f, -0.14f, _e664) * smoothstep(0.6f, 1.6f, _e646)) + ((_e658 * _e655) * 0.11111111f)), (select(-0.335f, -0.385f, _e671) + ((_e674 * _e655) * 0.11111111f))));
let _e684 = normalize(vec3<f32>(_e680.x, _e680.y, _e655));
rd_3 = _e684;
mjPx = (9f / (_e655 * _e645));
let _e687 = (_e663 - vec3<f32>(0f, 1f, 0f));
let _e688 = dot(_e687, _e684);
let _e694 = mjF[2u];
let _e695 = (_e694 < 1f);
phi_5362_ = _e695;
if !(_e695) {
let _e699 = given.uOwn[2i];
phi_5362_ = (_e699 != 0f);
}
let _e702 = phi_5362_;
let _e704 = ro_1[2u];
let _e707 = rd_3[2u];
let _e708 = (-(_e704) / _e707);
let _e709 = mjTop;
let _e711 = mjF[0u];
let _e714 = (((_e709 * _e711) * 1.08f) + 0.1f);
let _e716 = mjF[1u];
let _e720 = given.uOwn[1i];
let _e729 = given.uOwn[2i];
let _e732 = ((((1.1f * _e716) * (1f + (0.16f * max(-(_e720), 0f)))) + 0.1f) + (0.15f * max(_e729, 0f)));
phi_6538_ = (((_e688 * _e688) - dot(_e687, _e687)) + 1.35f);
if _e702 {
let _e734 = ro_1[2u];
let _e736 = rd_3[2u];
let _e738 = ro_1[2u];
let _e740 = rd_3[2u];
let _e742 = ro_1[1u];
let _e744 = rd_3[1u];
let _e747 = ro_1[1u];
let _e748 = rd_3[1u];
let _e754 = (_e729 == 0f);
phi_5450_ = _e754;
if _e754 {
let _e756 = ro_1[0u];
let _e758 = rd_3[0u];
let _e762 = mjF[1u];
phi_5450_ = (abs((_e756 + (_e758 * _e708))) > ((1.3f * _e762) + 0.35f));
}
let _e767 = phi_5450_;
phi_6540_ = select(0f, 1f, (min((_e742 + (_e744 * ((-(_e732) - _e734) / _e736))), (_e747 + (_e748 * ((_e732 - _e738) / _e740)))) < _e714));
if _e767 {
phi_6540_ = 0f;
}
let _e769 = phi_6540_;
phi_6538_ = _e769;
}
let _e771 = phi_6538_;
phi_6590_ = 0f;
phi_6581_ = 0f;
if (_e771 > 0f) {
let _e773 = -(_e688);
let _e774 = sqrt(_e771);
phi_6547_ = (_e773 - _e774);
phi_6542_ = (_e773 + _e774);
if _e702 {
let _e778 = ro_1[2u];
let _e780 = rd_3[2u];
let _e781 = ((-(_e732) - _e778) / _e780);
let _e782 = ro_1[2u];
let _e784 = rd_3[2u];
let _e787 = rd_3[1u];
phi_6548_ = _e781;
if (_e787 < 0f) {
let _e789 = ro_1[1u];
let _e791 = rd_3[1u];
phi_6548_ = max(_e781, ((_e714 - _e789) / _e791));
}
let _e795 = phi_6548_;
phi_6547_ = _e795;
phi_6542_ = ((_e732 - _e782) / _e784);
}
let _e797 = phi_6547_;
let _e799 = phi_6542_;
let _e801 = rd_3[1u];
phi_6550_ = _e799;
if (_e801 < 0f) {
let _e803 = ro_1[1u];
let _e805 = rd_3[1u];
phi_6550_ = min(_e799, (-(_e803) / _e805));
}
let _e809 = phi_6550_;
phi_6553_ = 1f;
phi_6545_ = _e797;
phi_6544_ = 0i;
phi_6567_ = 0f;
loop {
let _e811 = phi_6553_;
let _e813 = phi_6545_;
let _e815 = phi_6544_;
let _e817 = phi_6567_;
phi_6566_ = _e817;
phi_6564_ = _e811;
if (_e815 < 56i) {
let _e819 = (_e813 > _e809);
phi_5535_ = _e819;
if !(_e819) {
phi_5535_ = ((_e815 > 35i) && !(_e702));
}
let _e825 = phi_5535_;
if _e825 {
phi_6566_ = _e817;
phi_6564_ = _e811;
break;
}
param_169 = (_e663 + (_e684 * _e813));
let _e828 = mjJar_ff((&param_169));
phi_6575_ = _e817;
phi_6565_ = _e811;
if (_e828 < _e811) {
phi_6575_ = _e813;
phi_6565_ = _e828;
}
let _e831 = phi_6575_;
let _e833 = phi_6565_;
local_44 = _e833;
local_46 = _e831;
if (_e828 < 0.0005f) {
phi_6566_ = _e831;
phi_6564_ = _e833;
break;
}
local_45 = (_e813 + max((_e828 * 0.92f), select(0.002f, 0.004f, _e702)));
continue;
} else {
break;
}
continuing {
let _e1015 = local_44;
phi_6553_ = _e1015;
let _e1018 = local_45;
phi_6545_ = _e1018;
phi_6544_ = (_e815 + 1i);
let _e1022 = local_46;
phi_6567_ = _e1022;
}
}
let _e841 = phi_6566_;
let _e843 = phi_6564_;
let _e844 = mjPx;
phi_6577_ = _e841;
if (_e843 < 0.002f) {
param_170 = (_e663 + (_e684 * _e841));
let _e851 = mjJar_ff((&param_170));
phi_6577_ = (_e841 + _e851);
}
let _e854 = phi_6577_;
let _e855 = mjPx;
let _e857 = ro_1[1u];
let _e858 = rd_3[1u];
phi_6590_ = _e854;
phi_6581_ = ((1f - smoothstep(0.1f, 1.1f, (_e843 / _e844))) * smoothstep(0f, (1.5f * _e855), (_e857 + (_e858 * _e854))));
}
let _e864 = phi_6590_;
let _e866 = phi_6581_;
st = vec2<f32>(0f, 0f);
phi_6579_ = 0i;
loop {
let _e868 = phi_6579_;
let _e871 = given.uOwn[3i];
let _e872 = (_e871 != 0f);
local_41 = _e872;
local_47 = _e872;
local_42 = _e871;
if (_e868 < select(0i, 2i, _e872)) {
let _e876 = mjL[2u];
let _e878 = (_e868 < 1i);
if _e878 {
let _e879 = ro_1[2u];
let _e881 = rd_3[2u];
let _e886 = mjL;
phi_6598_ = ((_e663 + (_e684 * ((1.2f - _e879) / _e881))).xy + (_e886.xy * (-1.2f / _e876)));
} else {
phi_6598_ = (_e663.xy + (_e684.xy * _e708));
}
let _e895 = phi_6598_;
if _e878 {
phi_6600_ = (0.03f + (-0.024f / _e876));
} else {
let _e898 = mjPx;
phi_6600_ = (_e898 * 1.2f);
}
let _e901 = phi_6600_;
param_171 = _e895;
param_172 = _e901;
let _e902 = mjSt_f((&param_171), (&param_172));
st = _e902;
if _e878 {
let _e904 = st[0u];
mjTw = (1f - (0.8f * _e904));
}
continue;
} else {
break;
}
continuing {
phi_6579_ = (_e868 + 1i);
}
}
phi_6587_ = vec3<f32>(0f, 0f, 0f);
if (_e866 < 1f) {
param_173 = _e663;
param_174 = _e684;
let _e909 = mjRoom_f((&param_173), (&param_174));
phi_6587_ = _e909;
}
let _e911 = phi_6587_;
phi_6596_ = _e911;
if (_e866 > 0f) {
param_175 = (_e663 + (_e684 * _e864));
param_176 = _e684;
let _e915 = mjSkin_f((&param_175), (&param_176));
phi_6596_ = mix(_e911, _e915, vec3(_e866));
}
let _e919 = phi_6596_;
let _e921 = local_41;
let _e1039 = local_47;
phi_5713_ = _e1039;
if _e921 {
phi_5713_ = ((_e866 < 0.5f) || (_e864 > _e708));
}
let _e926 = phi_5713_;
phi_6594_ = _e919;
phi_6593_ = _e926;
loop {
let _e928 = phi_6594_;
let _e930 = phi_6593_;
local_43 = _e928;
if _e930 {
let _e932 = (_e663 + (_e684 * _e708));
q_18 = _e932;
let _e934 = st[0u];
phi_6611_ = _e928;
if (_e934 > 0f) {
let _e938 = given.uKind[2i];
let _e941 = (((_e938 * _e938) * 0.4f) + vec3<f32>(0.015f, 0.015f, 0.015f));
let _e944 = given.uKind[3i];
let _e947 = (((_e944 * _e944) * 0.95f) + vec3<f32>(0.06f, 0.06f, 0.06f));
param_177 = _e932;
let _e948 = mjPatch_f((&param_177), (&param_178));
let _e949 = param_178;
let _e950 = mjS;
let _e954 = mjDark_f();
let _e965 = local_42;
if (_e965 > 0f) {
phi_6597_ = mix(_e941, _e947, vec3<f32>(0.75f, 0.75f, 0.75f));
} else {
let _e970 = given.uKind[4i];
let _e973 = st[1u];
phi_6597_ = mix((_e970 * 0.5f), _e947, vec3(smoothstep(0.45f, 0.8f, _e973)));
}
let _e978 = phi_6597_;
let _e980 = st[1u];
let _e984 = st[0u];
let _e986 = q_18[1u];
phi_6611_ = mix(_e928, (mix(_e941, _e978, vec3(_e980)) * ((((_e950 * _e949) * _e948) * 0.8f) + ((vec3<f32>(0.33f, 0.35f, 0.38f) * (1f - (0.85f * _e954))) * (1f + (0.5f * max(-(_e617), 0f)))))), vec3((_e984 * step(-0.02f, _e986))));
}
let _e992 = phi_6611_;
local_48 = _e992;
continue;
} else {
break;
}
continuing {
let _e1042 = local_48;
phi_6594_ = _e1042;
phi_6593_ = false;
}
}
let _e994 = local_43;
return pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e994, vec3<f32>(0f, 0f, 0f)) * -1.45f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_179: f32;
var phi_6612_: f32;
let _e501 = given.uStand[0u];
param_179 = _e501;
let _e502 = rot_f((&param_179));
let _e503 = (*p_8);
(*p_8) = (_e502 * _e503);
let _e507 = given.uBend[0u];
if (_e507 > 1.5f) {
let _e509 = (6.2831855f / _e507);
let _e510 = (*p_8);
let _e511 = length(_e510);
if (_e511 > 0.00001f) {
let _e514 = (*p_8)[1u];
let _e516 = (*p_8)[0u];
phi_6612_ = atan2(_e514, _e516);
} else {
phi_6612_ = 0f;
}
let _e519 = phi_6612_;
let _e526 = abs(((_e519 - (floor((_e519 / _e509)) * _e509)) - (3.1415927f / _e507)));
(*p_8) = (vec2<f32>(cos(_e526), sin(_e526)) * _e511);
}
let _e533 = given.uBend[1u];
let _e535 = (*p_8);
let _e536 = (*p_8);
let _e541 = (*p_8);
(*p_8) = (_e541 * max(0.2f, (1f + ((0.55f * _e533) * dot(_e535, _e536)))));
let _e545 = given.uBend[2u];
let _e548 = (*p_8)[1u];
let _e551 = given.uTime;
let _e555 = (*p_8)[1u];
let _e563 = (*p_8)[0u];
let _e568 = (*p_8)[0u];
let _e577 = (*p_8);
(*p_8) = (_e577 + (vec2<f32>((sin(((_e548 * 9f) + (_e551 * 0.53f))) + (0.6f * sin(((_e555 * 21f) - (_e551 * 0.71f))))), (sin(((_e563 * 8f) - (_e551 * 0.47f))) + (0.6f * sin(((_e568 * 19f) + (_e551 * 0.67f)))))) * (0.02f * _e545)));
let _e579 = (*p_8);
let _e582 = given.uStand[3u];
let _e586 = given.uStand;
return ((_e579 / vec2(_e582)) + _e586.yz);
}
fn main_1() {
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec3<f32>;
var param_183: vec2<f32>;
var param_184: vec3<f32>;
var param_185: f32;
var param_186: vec3<f32>;
var param_187: vec2<f32>;
var phi_6410_: vec2<f32>;
var phi_6411_: vec3<f32>;
mjF = vec3<f32>(1f, 1f, 1f);
mjWho = vec4<f32>(0f, 0f, 0f, 1f);
mjTw = 1f;
let _e506 = gl_FragCoord_1[0u];
let _e509 = given.uRes[1u];
let _e511 = gl_FragCoord_1[1u];
let _e513 = gl_FragCoord_1;
let _e518 = vec4<f32>(_e506, (_e509 - _e511), _e513.z, _e513.w).xy;
let _e520 = given.uRes;
let _e524 = ((_e518 - (_e520 * 0.5f)) / vec2(_e509));
let _e526 = given.uSize;
let _e529 = (_e524 / vec2((0.5f + _e526)));
let _e531 = given.uWorld;
let _e532 = (_e531 > 0.5f);
phi_6410_ = _e529;
if _e532 {
param_180 = _e529;
let _e533 = worldStand_f((&param_180));
phi_6410_ = _e533;
}
let _e535 = phi_6410_;
param_181 = _e535;
let _e536 = render_f((&param_181));
let _e537 = max(_e536, vec3<f32>(0f, 0f, 0f));
phi_6411_ = _e537;
if _e532 {
param_182 = _e537;
param_183 = _e524;
let _e538 = worldColour_f((&param_182), (&param_183));
phi_6411_ = _e538;
}
let _e540 = phi_6411_;
param_184 = _e540;
let _e542 = given.uHue;
param_185 = _e542;
let _e543 = hueShift_f((&param_184), (&param_185));
param_186 = _e543;
let _e544 = grade_f((&param_186));
let _e546 = given.uTime;
param_187 = (_e518 + vec2((fract(_e546) * 91.7f)));
let _e551 = hash21_f((&param_187));
let _e556 = clamp((_e544 + vec3(((_e551 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e556.x, _e556.y, _e556.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
