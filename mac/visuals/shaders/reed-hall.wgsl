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
var<private> rhW: f32;
var<private> rhPeak: f32;
var<private> rhTall: f32;
var<private> rhH: f32;
var<private> rhGain: f32;
var<private> rhStep: f32;
var<private> rhR: f32;
var<private> rhFar: f32;
var<private> rhLamp: vec3<f32>;
var<private> rhPad: f32;
var<private> rhDay: vec3<f32>;
var<private> rhDrone: f32;
var<private> rhBeam: vec3<f32>;
var<private> rhSun: vec3<f32>;
var<private> rhSky: vec3<f32>;
var<private> rhNight: f32;
var<private> rhReed: vec3<f32>;
var<private> rhTex: f32;
var<private> rhN: f32;
var<private> rhPhr: f32;
var<private> rhPx: f32;
var<private> rhThin: f32;
var<private> rhEnd: vec3<f32>;
var<private> rhAxis: vec3<f32>;
var<private> rhDisc: vec2<f32>;
var<private> rhGlow: vec3<f32>;
var<private> rhEve: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e493 = (*p);
(*p) = fract((_e493 * vec2<f32>(105.354f, 406.228f)));
let _e496 = (*p);
let _e497 = (*p);
let _e500 = (*p);
(*p) = (_e500 + vec2(dot(_e496, (_e497 + vec2<f32>(47.04f, 47.04f)))));
let _e504 = (*p)[0u];
let _e506 = (*p)[1u];
return fract((_e504 * _e506));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e493 = (*c);
let _e501 = (*c)[2u];
let _e505 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e493.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e505)) * _e501);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e495 = (*c_1);
let _e500 = (*c_1);
let _e506 = (*c_1)[2u];
let _e508 = (*c_1)[1u];
let _e511 = mix(vec4<f32>(_e495.z, _e495.y, -1f, 0.6666667f), vec4<f32>(_e500.y, _e500.z, 0f, -0.33333334f), vec4(step(_e506, _e508)));
q = _e511;
let _e514 = (*c_1)[0u];
let _e519 = (*c_1)[0u];
let _e524 = q[0u];
let _e525 = (*c_1)[0u];
r = mix(vec4<f32>(_e511.x, _e511.y, _e511.w, _e514), vec4<f32>(_e519, _e511.y, _e511.z, _e511.x), vec4(step(_e524, _e525)));
let _e530 = r[0u];
let _e532 = r[3u];
let _e534 = r[1u];
let _e536 = (_e530 - min(_e532, _e534));
let _e538 = r[2u];
let _e539 = r[3u];
let _e540 = r[1u];
let _e547 = r[0u];
let _e550 = r[0u];
return vec3<f32>(abs((_e538 + ((_e539 - _e540) / ((6f * _e536) + 0.000001f)))), (_e536 / (_e547 + 0.000001f)), _e550);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6530_: bool;
let _e497 = given.uCalm;
let _e498 = (_e497 <= 0f);
phi_6530_ = _e498;
if _e498 {
let _e500 = given.uPull;
phi_6530_ = (_e500 <= 0f);
}
let _e503 = phi_6530_;
if _e503 {
let _e504 = (*c_2);
return _e504;
}
let _e505 = (*c_2);
param = _e505;
let _e506 = gradeToHsv_f((&param));
h = _e506;
let _e508 = given.uArcMid;
let _e510 = given.uArcWide;
let _e512 = h[0u];
let _e520 = h[1u];
let _e523 = h[2u];
param_1 = vec3<f32>(fract((_e508 + (_e510 * sin((6.2831855f * (_e512 - 0.32f)))))), (_e520 * 0.9f), _e523);
let _e525 = gradeToRgb_f((&param_1));
let _e526 = (*c_2);
let _e528 = given.uPull;
(*c_2) = mix(_e526, _e525, vec3(_e528));
let _e531 = (*c_2);
let _e533 = (*c_2);
(*c_2) = mix(_e533, vec3(dot(_e531, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e497));
let _e537 = min(_e497, 0.5f);
let _e538 = (*c_2);
return ((_e538 * (1f - (0.2f * _e537))) + vec3((0.024f * _e537)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e494 = (*turn);
let _e495 = (_e494 * 6.2831855f);
let _e496 = cos(_e495);
let _e497 = (*c_3);
let _e499 = (*c_3);
let _e504 = (*c_3);
return (((_e497 * _e496) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e499) * sin(_e495))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e504)) * (1f - _e496)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e493 = (*c_4);
return dot(_e493, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7111_: f32;
var phi_7112_: vec3<f32>;
var phi_7113_: f32;
let _e497 = (*c_5);
let _e501 = given.uTouch[0u];
(*c_5) = (min(_e497, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e501)));
let _e505 = (*c_5);
let _e508 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e505, vec3((1f + (select(1.1f, 0.7f, (_e508 < 0f)) * _e508)))), vec3<f32>(0f, 0f, 0f));
let _e516 = (*c_5);
param_2 = _e516;
let _e517 = worldLight_f((&param_2));
let _e520 = given.uTouch[3u];
phi_7111_ = _e517;
if (_e520 > 0f) {
let _e522 = (*c_5);
(*c_5) = max((_e522 + vec3((_e520 * (1f - (2f * min(_e517, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e530 = (*c_5);
param_3 = _e530;
let _e531 = worldLight_f((&param_3));
phi_7111_ = _e531;
}
let _e533 = phi_7111_;
let _e535 = given.uToned;
if (_e535 > 0f) {
let _e537 = clamp(_e533, 0f, 1f);
if (_e537 < 0.5f) {
let _e541 = given.uTones[0i];
let _e544 = given.uTones[1i];
phi_7112_ = mix(_e541, _e544, vec3(smoothstep(0f, 0.5f, _e537)));
} else {
let _e550 = given.uTones[1i];
let _e553 = given.uTones[2i];
phi_7112_ = mix(_e550, _e553, vec3(smoothstep(0.5f, 1f, _e537)));
}
let _e558 = phi_7112_;
let _e559 = (*c_5);
(*c_5) = mix(_e559, _e558, vec3(_e535));
}
let _e562 = (*c_5);
param_4 = _e562;
let _e563 = worldLight_f((&param_4));
let _e565 = (*c_5);
let _e568 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e563), _e565, vec3((1f + (select(1.2f, 1f, (_e568 < 0f)) * _e568)))), vec3<f32>(0f, 0f, 0f));
let _e578 = given.uMist[3u];
if (_e578 > 0f) {
let _e581 = (*p_1)[1u];
let _e583 = clamp((0.5f + _e581), 0f, 1f);
let _e585 = given.uMistFrom;
if (_e585 < 0f) {
phi_7113_ = mix(1f, (1f - _e583), -(_e585));
} else {
phi_7113_ = mix(1f, _e583, _e585);
}
let _e592 = phi_7113_;
let _e593 = (*c_5);
let _e595 = given.uMist;
(*c_5) = mix(_e593, _e595.xyz, vec3(clamp((_e578 * mix(1f, (1.4f * _e592), abs(_e585))), 0f, 1f)));
}
let _e604 = (*c_5);
let _e606 = given.uEdge;
let _e607 = (*p_1);
return (_e604 * (1f - (_e606 * smoothstep(0.3f, 1.05f, length((_e607 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e493 = (*light);
(*light) = max(_e493, vec3<f32>(0f, 0f, 0f));
let _e495 = (*light);
let _e496 = (*light);
let _e500 = (*light);
(*light) = ((_e495 * (vec3<f32>(1f, 1f, 1f) + (_e496 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e500));
let _e503 = (*light);
return pow(_e503, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e495 = (*p_2);
param_5 = _e495;
let _e496 = hash21_f((&param_5));
let _e497 = (*p_2);
param_6 = ((_e497 + vec2(_e496)) + vec2<f32>(17.3f, 17.3f));
let _e501 = hash21_f((&param_6));
return vec2<f32>(_e496, _e501);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e493 = (*a);
let _e494 = cos(_e493);
let _e495 = (*a);
let _e496 = sin(_e495);
return mat2x2<f32>(vec2<f32>(_e494, -(_e496)), vec2<f32>(_e496, _e494));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e498 = (*p_3);
let _e499 = floor(_e498);
let _e500 = (*p_3);
let _e501 = fract(_e500);
f = ((_e501 * _e501) * (vec2<f32>(3f, 3f) - (_e501 * 2f)));
param_7 = _e499;
let _e506 = hash21_f((&param_7));
param_8 = (_e499 + vec2<f32>(1f, 0f));
let _e508 = hash21_f((&param_8));
let _e510 = f[0u];
param_9 = (_e499 + vec2<f32>(0f, 1f));
let _e513 = hash21_f((&param_9));
param_10 = (_e499 + vec2<f32>(1f, 1f));
let _e515 = hash21_f((&param_10));
let _e516 = f[0u];
let _e519 = f[1u];
return mix(mix(_e506, _e508, _e510), mix(_e513, _e515, _e516), _e519);
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_11: vec2<f32>;
var param_12: f32;
var phi_6705_: f32;
var phi_6704_: f32;
var phi_6703_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_6705_ = 0.5f;
phi_6704_ = 0f;
phi_6703_ = 0i;
loop {
let _e496 = phi_6705_;
let _e498 = phi_6704_;
let _e500 = phi_6703_;
local = _e498;
if (_e500 < 5i) {
let _e502 = (*p_4);
param_11 = _e502;
let _e503 = noise_f((&param_11));
param_12 = 0.5f;
let _e506 = rot_f((&param_12));
let _e507 = (*p_4);
(*p_4) = (((_e506 * _e507) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e496 * 0.5f);
local_2 = (_e498 + (_e496 * _e503));
continue;
} else {
break;
}
continuing {
let _e517 = local_1;
phi_6705_ = _e517;
let _e520 = local_2;
phi_6704_ = _e520;
phi_6703_ = (_e500 + 1i);
}
}
let _e514 = local;
return _e514;
}
fn rhInk_f(k: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e493 = (*k);
let _e495 = (*k)[0u];
let _e497 = (*k)[1u];
let _e499 = (*k)[2u];
return (_e493 / vec3(max(max(_e495, max(_e497, _e499)), 0.05f)));
}
fn rhLine_f(q_1: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e495 = (*a_1);
let _e496 = (*b);
(*b) = (_e496 - _e495);
let _e498 = (*a_1);
let _e499 = (*q_1);
(*q_1) = (_e499 - _e498);
let _e501 = (*q_1);
let _e502 = (*b);
let _e503 = (*q_1);
let _e504 = (*b);
let _e506 = (*b);
let _e507 = (*b);
return length((_e501 - (_e502 * clamp((dot(_e503, _e504) / dot(_e506, _e507)), 0f, 1f))));
}
fn rhBoat_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
let _e500 = (*q_2)[0u];
let _e502 = clamp((_e500 * 0.37037036f), -1f, 1f);
let _e504 = max(-(_e502), 0f);
let _e505 = max(_e502, 0f);
let _e507 = given.uTime;
let _e509 = sin((_e507 * 0.45f));
let _e512 = (*q_2)[1u];
let _e529 = (*q_2)[1u];
let _e533 = (*q_2)[0u];
let _e537 = (*q_2);
(*q_2) = (_e537 - vec2<f32>(1.5f, 0.12f));
let _e539 = (*q_2)[1u];
let _e541 = (*q_2)[0u];
(*q_2)[0u] = (_e541 - ((0.06f * _e509) * _e539));
let _e543 = (*q_2)[1u];
let _e544 = clamp(_e543, 0f, 1.32f);
let _e545 = (*q_2);
let _e553 = (*q_2);
let _e559 = (*q_2);
param_13 = _e559;
param_14 = vec2<f32>(-0.05f, 1.25f);
param_15 = vec2<f32>(-0.45f, 1.05f);
let _e560 = rhLine_f((&param_13), (&param_14), (&param_15));
let _e566 = (*q_2);
param_16 = _e566;
param_17 = vec2<f32>(-0.85f, 2.15f);
param_18 = vec2<f32>((0.6f + (_e509 * 0.12f)), -0.3f);
let _e567 = rhLine_f((&param_16), (&param_17), (&param_18));
return min(min(min(max((max(((((_e512 - 0.2f) - ((0.1f * _e502) * _e502)) - (0.8f * pow(_e504, 7f))) - (0.25f * pow(_e505, 6f))), ((((0.66f * pow(_e504, 5f)) + (0.3f * pow(_e505, 5f))) - 0.05f) - _e529)) * 0.75f), (abs(_e533) - 2.7f)), min(((length((_e545 - vec2<f32>((-0.05f * _e544), _e544))) - 0.23f) + (0.083f * _e544)), (length((_e553 - vec2<f32>(-0.09f, 1.57f))) - 0.1f))), (_e560 - 0.055f)), (_e567 - 0.022f));
}
fn rhOff_f(hi: ptr<function, f32>, lo: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e495 = (*lo);
let _e496 = (*hi);
let _e497 = (*x);
return (1f - smoothstep(_e495, _e496, _e497));
}
fn rhIn_f(w: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
var param_19: f32;
var param_20: f32;
var param_21: f32;
let _e497 = (*w);
let _e499 = (*w);
param_19 = _e499;
param_20 = -(_e497);
let _e500 = (*d);
param_21 = _e500;
let _e501 = rhOff_f((&param_19), (&param_20), (&param_21));
return _e501;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e493 = (*n);
return fract((sin((_e493 * 127.1f)) * 43758.547f));
}
fn rhClump_f(q_3: ptr<function, vec2<f32>>, c_6: ptr<function, vec3<f32>>, seed: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var phi_3713_: bool;
var phi_6898_: f32;
var phi_6897_: i32;
var local_3: f32;
var local_4: f32;
let _e506 = (*q_3)[0u];
let _e508 = (*c_6)[0u];
let _e511 = (*c_6)[1u];
let _e512 = ((_e506 - _e508) / _e511);
let _e514 = (abs(_e512) > 1.2f);
phi_3713_ = _e514;
if !(_e514) {
let _e517 = (*q_3)[1u];
let _e519 = (*c_6)[2u];
phi_3713_ = (_e517 > (_e519 * 1.2f));
}
let _e523 = phi_3713_;
if _e523 {
return 0f;
}
let _e524 = (_e512 * _e512);
let _e530 = (*q_3)[1u];
let _e532 = (*q_3)[1u];
let _e535 = given.uTime;
let _e537 = (*q_3)[0u];
let _e543 = (*c_6)[2u];
phi_6898_ = 0f;
phi_6897_ = 0i;
loop {
let _e546 = phi_6898_;
let _e548 = phi_6897_;
local_3 = _e546;
if (_e548 < 3i) {
let _e550 = f32(_e548);
let _e552 = (6f + (4f * _e550));
let _e553 = (*q_3)[1u];
let _e554 = (*c_6)[2u];
let _e555 = (_e553 / _e554);
let _e556 = (*q_3)[0u];
let _e566 = (*seed);
let _e569 = ((((_e556 - ((((_e512 + (0.5f * (_e550 - 0.8f))) * 0.35f) * _e555) * _e555)) - ((((0.03f * _e530) * _e532) * sin(((_e535 * 0.35f) + (_e537 * 1.3f)))) / _e543)) * _e552) + (_e566 * (1f + _e550)));
let _e570 = floor(_e569);
let _e571 = (*seed);
param_22 = (_e570 + _e571);
let _e573 = hash11_f((&param_22));
let _e577 = (((0.45f + (0.6f * _e573)) * sqrt(max((1f - (_e524 * 0.7f)), 0f))) - _e555);
param_23 = 0.26f;
param_24 = 0.06f;
param_25 = _e577;
let _e579 = rhOff_f((&param_23), (&param_24), (&param_25));
let _e582 = ((smoothstep(0f, 0.05f, _e577) * _e579) * step(0.3f, _e573));
let _e586 = rhTex;
let _e590 = ((0.07f + (0.06f * smoothstep(0f, 0.9f, _e577))) + ((0.16f + (0.16f * _e586)) * _e582));
let _e591 = (*px);
let _e595 = (((_e591 * _e552) + 0.02f) + (0.12f * _e582));
param_26 = _e595;
param_27 = (abs(((((_e569 - _e570) - 0.35f) - (0.3f * _e573)) + (0.2f * _e582))) - _e590);
let _e604 = rhIn_f((&param_26), (&param_27));
local_4 = max(_e546, ((_e604 * smoothstep(0f, 0.03f, _e577)) * min(1f, ((_e590 + 0.1f) / _e595))));
continue;
} else {
break;
}
continuing {
let _e635 = local_4;
phi_6898_ = _e635;
phi_6897_ = (_e548 + 1i);
}
}
let _e613 = (*q_3)[1u];
let _e614 = (*c_6)[2u];
let _e618 = (*q_3)[0u];
let _e620 = (*seed);
param_28 = vec2<f32>((_e618 * 12f), _e620);
let _e622 = noise_f((&param_28));
let _e627 = (*px);
param_29 = _e627;
param_30 = (_e613 - (((0.13f * _e614) * (1f - _e524)) * (0.7f + (0.5f * _e622))));
let _e628 = rhIn_f((&param_29), (&param_30));
let _e630 = local_3;
return max(_e630, _e628);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e493 = (*x_1);
let _e495 = (clamp(_e493, 0f, 1f) * 15f);
let _e497 = i32(floor(_e495));
let _e500 = given.uBands[_e497];
let _e505 = given.uBands[min((_e497 + 1i), 15i)];
return mix(_e500, _e505, fract(_e495));
}
fn rhCurve_f(q_4: ptr<function, vec2<f32>>, n_1: ptr<function, vec2<f32>>, s: ptr<function, f32>) -> f32 {
let _e495 = rhW;
let _e496 = rhPeak;
let _e498 = rhTall;
let _e500 = (vec2<f32>(1f, 1f) / vec2<f32>((_e495 + _e496), _e498));
let _e502 = (*q_4)[0u];
let _e504 = rhPeak;
let _e507 = (*q_4)[1u];
let _e509 = (vec2<f32>((abs(_e502) + _e504), _e507) * _e500);
let _e510 = (_e509 * _e500);
let _e511 = length(_e509);
let _e513 = max(length(_e510), 0.001f);
let _e514 = (*q_4)[1u];
let _e515 = rhH;
let _e517 = max((_e514 / _e515), 0f);
(*n_1) = (_e510 / vec2(_e513));
let _e520 = (*q_4)[0u];
if (_e520 < 0f) {
let _e523 = (*n_1)[0u];
(*n_1)[0u] = -(_e523);
}
let _e525 = (*q_4)[0u];
let _e527 = rhW;
(*s) = (_e517 / (((abs(_e525) / _e527) + _e517) + 0.001f));
let _e532 = (*s);
let _e534 = (*s);
let _e537 = (*s);
let _e541 = (*s);
(*s) = (_e541 - (((0.36f * _e532) * (1f - _e534)) * (1f - (2f * _e537))));
return ((_e511 * (_e511 - 1f)) / _e513);
}
fn rhLattice_f(w_1: ptr<function, vec2<f32>>, soft: ptr<function, f32>, keyed: ptr<function, f32>) -> f32 {
var id: vec2<f32>;
var f_1: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var phi_848_: bool;
var phi_6710_: f32;
let _e512 = (*w_1)[0u];
let _e513 = rhW;
let _e517 = (*w_1)[1u];
let _e520 = (mat2x2<f32>(vec2<f32>(1f, 1f), vec2<f32>(1f, -1f)) * vec2<f32>(((_e512 / _e513) * 5.18f), (_e517 * 1.5f)));
let _e521 = floor(_e520);
id = _e521;
f_1 = abs(((_e520 - _e521) - vec2<f32>(0.5f, 0.5f)));
let _e525 = (*w_1);
param_31 = _e525;
let _e526 = rhCurve_f((&param_31), (&param_32), (&param_33));
let _e527 = (*soft);
let _e528 = (_e527 * 2.2f);
let _e530 = id[0u];
let _e532 = id[1u];
param_34 = ((((_e530 + _e532) + 1f) * 0.048309177f) + 0.5f);
let _e537 = band_f((&param_34));
let _e538 = rhGain;
let _e542 = (0.17f + (0.14f * clamp((_e537 * _e538), 0f, 1f)));
param_35 = (_e521 + vec2<f32>(3f, 3f));
let _e544 = hash21_f((&param_35));
(*keyed) = smoothstep(0.72f, 0.9f, _e544);
let _e549 = f_1[0u];
let _e551 = f_1[1u];
param_36 = (_e542 + _e528);
param_37 = (_e542 - _e528);
param_38 = max(_e549, _e551);
let _e553 = rhOff_f((&param_36), (&param_37), (&param_38));
let _e558 = (*w_1)[0u];
let _e560 = rhW;
let _e564 = (*w_1)[0u];
param_39 = 0.02f;
param_40 = -0.03f;
param_41 = (_e526 + 0.3f);
let _e568 = rhOff_f((&param_39), (&param_40), (&param_41));
let _e570 = (*w_1)[1u];
let _e574 = (((mix(_e553, ((4f * _e542) * _e542), smoothstep(0.2f, 0.7f, _e528)) * _e568) * smoothstep(0.26f, 0.31f, _e570)) * smoothstep(0.06f, 0.11f, min(abs((abs(_e558) - (0.36f * _e560))), abs(_e564))));
let _e577 = given.uOwn[7i];
let _e578 = (_e577 > 0f);
phi_848_ = _e578;
if _e578 {
let _e580 = given.uVar;
phi_848_ = (_e580 < 0.5f);
}
let _e583 = phi_848_;
phi_6710_ = _e574;
if _e583 {
let _e584 = (*soft);
let _e586 = (*soft);
param_42 = (0.02f + _e584);
param_43 = (-0.03f - _e586);
param_44 = (_e526 + 0.24f);
let _e589 = rhOff_f((&param_42), (&param_43), (&param_44));
let _e590 = (*w_1)[1u];
phi_6710_ = mix(_e574, (_e589 * smoothstep(0f, 0.05f, _e590)), _e577);
}
let _e595 = phi_6710_;
return _e595;
}
fn rhVault_f(o: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec2<f32> {
var r_1: vec2<f32>;
var phi_6706_: i32;
var phi_6707_: f32;
let _e496 = rhW;
let _e497 = rhPeak;
let _e499 = rhTall;
let _e501 = (vec2<f32>(1f, 1f) / vec2<f32>((_e496 + _e497), _e499));
r_1 = vec2<f32>(-1000f, 1000f);
let _e502 = (*d_1);
let _e504 = (_e502.xy * _e501);
let _e506 = max(dot(_e504, _e504), 0.00001f);
phi_6706_ = 0i;
loop {
let _e508 = phi_6706_;
if (_e508 < 2i) {
let _e510 = (*o);
if (_e508 == 0i) {
let _e513 = rhPeak;
phi_6707_ = _e513;
} else {
let _e514 = rhPeak;
phi_6707_ = -(_e514);
}
let _e517 = phi_6707_;
let _e520 = ((_e510.xy + vec2<f32>(_e517, 0f)) * _e501);
let _e521 = dot(_e520, _e504);
let _e524 = (*k_1);
let _e525 = (*k_1);
let _e529 = ((_e521 * _e521) - (_e506 * (dot(_e520, _e520) - (_e524 * _e525))));
if (_e529 < 0f) {
return vec2<f32>(1000f, -1000f);
}
let _e531 = sqrt(_e529);
let _e533 = r_1[0u];
let _e539 = r_1[1u];
r_1 = vec2<f32>(max(_e533, ((-(_e521) - _e531) / _e506)), min(_e539, ((_e531 - _e521) / _e506)));
continue;
} else {
break;
}
continuing {
phi_6706_ = (_e508 + 1i);
}
}
let _e545 = r_1;
return _e545;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_435_: bool;
var phi_442_: bool;
var phi_449_: bool;
let _e494 = (*uv)[0u];
let _e495 = (_e494 < 0f);
phi_435_ = _e495;
if !(_e495) {
let _e497 = (*uv)[0u];
phi_435_ = (_e497 > 1f);
}
let _e500 = phi_435_;
phi_442_ = _e500;
if !(_e500) {
let _e503 = (*uv)[1u];
phi_442_ = (_e503 < 0f);
}
let _e506 = phi_442_;
phi_449_ = _e506;
if !(_e506) {
let _e509 = (*uv)[1u];
phi_449_ = (_e509 > 1f);
}
let _e512 = phi_449_;
if _e512 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e513 = (*uv);
let _e514 = textureSample(uMapT, uMapS, _e513);
return _e514;
}
fn rhSounds_f(place: ptr<function, f32>, room: ptr<function, f32>, on: ptr<function, f32>) -> vec3<f32> {
var m: vec4<f32>;
var param_45: vec2<f32>;
var param_46: vec3<f32>;
let _e498 = (*place);
let _e500 = (*room);
param_45 = vec2<f32>(clamp(_e498, 0f, 1f), (0.06f + (0.88f * _e500)));
let _e504 = piece_f((&param_45));
m = _e504;
let _e505 = (*place);
let _e507 = given.uLoop;
let _e508 = (_e505 - _e507);
let _e510 = m[3u];
let _e512 = rhGain;
let _e524 = given.uLevel;
(*on) = (clamp(((_e510 * 1.5f) * _e512), 0f, 1f) + (((0.6f * exp(((-(_e508) * _e508) * 100f))) * sin((3.1415927f * _e507))) * clamp((_e524 * 2f), 0f, 1f)));
param_46 = _e504.xyz;
let _e530 = rhInk_f((&param_46));
let _e531 = m[3u];
return mix(vec3<f32>(1f, 0.8f, 0.5f), _e530, vec3((0.5f * clamp((_e531 * 8f), 0f, 1f))));
}
fn rhSq_f(x_2: ptr<function, f32>) -> f32 {
let _e493 = (*x_2);
let _e494 = (*x_2);
return (_e493 * _e494);
}
fn rhVeil_f(c_7: ptr<function, vec3<f32>>, z: ptr<function, f32>) -> vec3<f32> {
let _e494 = rhSky;
let _e495 = (*c_7);
let _e496 = (*z);
let _e498 = rhThin;
return mix(_e494, _e495, vec3(exp((-(_e496) * _e498))));
}
fn rhOutside_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var k_2: vec2<f32>;
var sl: vec2<f32>;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var m_1: vec2<f32>;
var d_2: vec2<f32>;
var s2_: vec2<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var sh: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var h_1: vec2<f32>;
var q_5: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var g: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var o_1: vec3<f32>;
var dir: vec3<f32>;
var ld: vec3<f32>;
var vt: vec2<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var q_6: vec3<f32>;
var n_2: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: vec2<f32>;
var N: vec3<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: f32;
var e: vec2<f32>;
var pd: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var h_2: vec2<f32>;
var q_7: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: f32;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: vec3<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var hh: vec2<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var phi_7000_: f32;
var phi_6986_: f32;
var phi_6900_: f32;
var phi_6947_: vec3<f32>;
var phi_6901_: i32;
var phi_7058_: f32;
var phi_7059_: f32;
var phi_7065_: vec3<f32>;
var phi_6946_: vec3<f32>;
var phi_6902_: i32;
var phi_6923_: f32;
var phi_6912_: f32;
var phi_6904_: f32;
var phi_6922_: f32;
var phi_6911_: f32;
var phi_6903_: f32;
var phi_6929_: f32;
var phi_4971_: bool;
var phi_6939_: f32;
var phi_6938_: vec3<f32>;
var phi_6959_: f32;
var phi_6956_: f32;
var phi_6950_: vec3<f32>;
var phi_6976_: vec3<f32>;
var phi_6966_: vec2<f32>;
var phi_6978_: vec3<f32>;
var phi_6977_: i32;
var phi_7014_: f32;
var phi_7015_: f32;
var phi_7016_: f32;
var phi_7020_: f32;
var phi_7038_: vec3<f32>;
var phi_7043_: vec3<f32>;
var phi_5538_: bool;
var phi_7030_: f32;
var phi_7051_: f32;
var phi_7050_: f32;
var phi_7047_: vec3<f32>;
var phi_7044_: vec3<f32>;
var phi_7079_: vec3<f32>;
var local_5: vec3<f32>;
var phi_7007_: vec3<f32>;
var phi_7013_: vec3<f32>;
var phi_7012_: vec3<f32>;
var phi_7010_: i32;
var phi_7011_: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e612 = given.uRes[0u];
let _e615 = given.uRes[1u];
let _e620 = given.uOwn[5i];
let _e623 = given.uOwn[2i];
let _e625 = (15f - (4f * _e623));
let _e627 = given.uTime;
let _e628 = (_e627 * 0.3f);
let _e635 = ((0.8f + (0.03f * sin(_e628))) + (select(0.45f, 2.6f, (_e620 > 0f)) * _e620));
rhPx = (1.0526316f / _e615);
let _e638 = rhStep;
rhN = (_e625 / _e638);
let _e640 = (0.5f * _e623);
let _e641 = rhH;
rhH = (_e641 + _e640);
let _e643 = rhTall;
rhTall = (_e643 + _e640);
let _e645 = (1f - smoothstep(0.5f, 1.5f, (_e612 / _e615)));
rhEnd = vec3<f32>((-5.7f + (3.4f * _e645)), 0f, (10.6f + (2.6f * _e620)));
rhAxis = normalize(vec3<f32>((0.58f - (0.2f * _e623)), 0f, 0.82f));
rhDisc = vec2<f32>(0.36f, 0.19f);
let _e657 = given.uOwn[7i];
let _e658 = (_e657 < 0f);
if _e658 {
let _e659 = -(_e657);
let _e660 = rhEnd;
let _e661 = vec3(_e659);
rhEnd = mix(_e660, vec3<f32>(-1.2f, 0f, 6.6f), _e661);
let _e663 = rhAxis;
rhAxis = normalize(mix(_e663, vec3<f32>(0.02f, 0f, 1f), _e661));
let _e666 = rhDisc;
rhDisc = mix(_e666, vec2<f32>(0.48f, 0.3f), vec2(_e659));
}
let _e669 = (_e657 > 0f);
if _e669 {
let _e671 = rhEnd;
rhEnd = (_e671 + (vec3<f32>(-1.2f, 0f, 3.4f) * _e657));
}
let _e674 = given.uSpace;
let _e678 = given.uOwn[4i];
rhThin = (0.03f * exp(((-0.6f * _e674) + (1.1f * _e678))));
let _e684 = (*p_5)[0u];
let _e686 = (*p_5)[1u];
let _e691 = (vec2<f32>(_e684, ((_e686 - 0.06f) - (0.1f * _e620))) * vec2<f32>(1.0526316f, 1.0526316f));
k_2 = _e691;
sl = vec2<f32>(0f, 0f);
let _e692 = rhPx;
let _e694 = k_2[1u];
let _e696 = max(-(_e694), 0f);
let _e697 = k_2[1u];
phi_7000_ = 0f;
phi_6986_ = 0f;
phi_6900_ = _e692;
if (_e697 < 0f) {
let _e700 = (_e635 / max(_e696, 0.002f));
param_47 = (1f - (log2((1f + _e700)) * 0.22f));
let _e705 = band_f((&param_47));
let _e706 = rhGain;
let _e710 = k_2[0u];
let _e712 = vec2<f32>((_e710 * _e700), _e700);
let _e713 = (_e712 * vec2<f32>(0.8f, 1.3f));
param_48 = ((_e713 * 0.9f) + vec2<f32>(0f, (_e627 * 0.13f)));
let _e718 = noise_f((&param_48));
param_49 = ((_e712 * vec2<f32>(0.56f, 2.08f)) + vec2<f32>(3f, (_e627 * 0.17f)));
let _e723 = noise_f((&param_49));
sl = ((vec2<f32>(0.5f, 1f) * (vec2<f32>(_e718, _e723) - vec2<f32>(0.5f, 0.5f))) * 0.03f);
param_50 = ((_e713 * 5f) + vec2<f32>(_e628, 2f));
let _e731 = noise_f((&param_50));
param_51 = ((_e712 * vec2<f32>(2.4f, 11.7f)) - vec2<f32>(5f, (_e627 * 0.4f)));
let _e736 = noise_f((&param_51));
let _e742 = given.uEnergy;
let _e745 = rhTex;
let _e749 = sl;
let _e751 = (_e712 - vec2<f32>(0.45f, 2.7f));
let _e752 = length(_e751);
let _e756 = given.uHits;
let _e759 = ((_e752 + -0.29900002f) - (1.4f * (1f - _e756)));
let _e760 = (_e759 * 8f);
let _e765 = (exp((((_e759 * -8f) * _e760) * 0.25f)) * _e756);
sl = (((_e749 + ((vec2<f32>(0.6f, 1f) * (vec2<f32>(_e731, _e736) - vec2<f32>(0.5f, 0.5f))) * ((0.012f + ((0.05f * clamp((_e705 * _e706), 0f, 1f)) * _e742)) + (0.03f * _e745)))) + ((((_e751 / vec2((_e752 + 0.001f))) * cos(_e760)) * _e765) * 0.1f)) / vec2((1f + ((0.02f * _e700) * _e700))));
phi_7000_ = _e760;
phi_6986_ = _e765;
phi_6900_ = (_e692 + 0.0015f);
}
let _e780 = phi_7000_;
let _e782 = phi_6986_;
let _e784 = phi_6900_;
let _e785 = sl;
let _e786 = (_e691 + _e785);
m_1 = _e786;
let _e788 = m_1[0u];
let _e790 = m_1[1u];
let _e792 = vec2<f32>(_e788, abs(_e790));
d_2 = _e792;
let _e793 = rhDisc;
let _e794 = (_e792 - _e793);
s2_ = _e794;
let _e795 = length(_e794);
let _e797 = d_2[0u];
let _e802 = d_2[1u];
param_52 = vec2<f32>(((_e797 * 1.6f) + (0.004f * _e627)), (_e802 * 11f));
let _e805 = noise_f((&param_52));
let _e806 = rhSky;
let _e807 = rhSky;
let _e809 = d_2[1u];
let _e816 = rhGlow;
let _e821 = d_2[1u];
let _e823 = abs((_e821 - 0.04f));
let _e827 = s2_[0u];
let _e828 = s2_[0u];
let _e836 = rhDrone;
let _e840 = given.uCue;
let _e844 = rhGlow;
param_53 = 0.036f;
param_54 = 0.03f;
param_55 = _e795;
let _e845 = rhOff_f((&param_53), (&param_54), (&param_55));
let _e850 = k_2[1u];
sh = select(_e691, _e786, vec2(((_e635 + (_e850 * 60f)) < 0f)));
let _e857 = sh[0u];
param_56 = vec2<f32>((_e857 * 36f), 5f);
let _e861 = noise_f((&param_56));
param_57 = vec2<f32>(((_e857 * 4.7999997f) + 3.3f), 8f);
let _e866 = noise_f((&param_57));
let _e870 = rhReed;
param_58 = (_e870 * 0.25f);
param_59 = 40f;
let _e872 = rhVeil_f((&param_58), (&param_59));
let _e875 = sh[1u];
param_60 = (_e784 * 60f);
param_61 = (abs((_e635 + (_e875 * 60f))) - ((1.6f + _e861) + (3f * smoothstep(0.5f, 0.8f, _e866))));
let _e880 = rhIn_f((&param_60), (&param_61));
let _e882 = mix((mix(_e806, (_e807 * vec3<f32>(0.34f, 0.5f, 0.7f)), vec3(smoothstep(0f, 0.6f, (_e809 + (0.2f * (_e805 - 0.5f)))))) + (((_e816 * ((0.7f * exp((_e795 * -4.5f))) + (0.3f * exp(((_e823 * -9f) - ((_e827 * _e828) * 2f)))))) * ((0.55f + (0.9f * _e836)) + (0.5f * _e840))) + ((_e844 * _e845) * 0.5f))), _e872, vec3(_e880));
phi_6946_ = _e882;
if _e669 {
phi_6947_ = _e882;
phi_6901_ = 0i;
loop {
let _e884 = phi_6947_;
let _e886 = phi_6901_;
local_7 = _e884;
if (_e886 < 4i) {
let _e889 = f32((3i - _e886));
let _e891 = (19f + (8f * _e889));
let _e892 = k_2[1u];
h_1 = select(_e691, _e786, vec2(((_e635 + (_e892 * _e891)) < 0f)));
let _e899 = h_1[0u];
if (_e889 < 0.5f) {
phi_7059_ = 5f;
} else {
if (_e889 < 1.5f) {
phi_7058_ = 14.5f;
} else {
phi_7058_ = select(23f, 6f, (_e889 < 2.5f));
}
let _e906 = phi_7058_;
phi_7059_ = _e906;
}
let _e908 = phi_7059_;
let _e913 = h_1[1u];
q_5 = vec2<f32>((((_e899 * _e891) - _e908) + (9f * _e645)), abs((_e635 + (_e913 * _e891))));
let _e918 = rhH;
param_62 = (_e889 + 4f);
let _e920 = hash11_f((&param_62));
let _e923 = (_e918 * (0.9f + (0.25f * _e920)));
let _e925 = q_5[0u];
let _e927 = (_e925 + 3.25f);
let _e928 = q_5[0u];
let _e931 = clamp(((_e928 + 4.6f) * 0.108695656f), 0f, 1f);
let _e933 = q_5[1u];
let _e934 = (_e933 / _e923);
let _e937 = length(vec2<f32>((_e927 * 0.7407407f), _e934));
let _e938 = (_e937 - 1f);
param_63 = max(((_e931 * 6f) - 5f), 0f);
let _e945 = rhSq_f((&param_63));
let _e950 = q_5[0u];
param_64 = ((_e889 + 0.5f) * 0.25f);
param_65 = 0.5f;
let _e961 = rhSounds_f((&param_64), (&param_65), (&param_66));
let _e962 = param_66;
let _e963 = q_5[1u];
g = abs((fract((mat2x2<f32>(vec2<f32>(1.4f, 1.4f), vec2<f32>(1.6f, -1.6f)) * vec2<f32>(_e927, _e963))) - vec2<f32>(0.5f, 0.5f)));
let _e969 = rhReed;
let _e970 = q_5[0u];
let _e976 = rhSky;
let _e977 = rhGlow;
let _e982 = rhReed;
let _e983 = rhSky;
let _e985 = rhGlow;
let _e989 = rhNight;
let _e993 = given.uHits;
let _e998 = (_e784 * _e891);
let _e1001 = g[0u];
let _e1003 = g[1u];
param_67 = (_e998 * 1.4f);
param_68 = (max(_e1001, _e1003) - 0.3f);
let _e1006 = rhIn_f((&param_67), (&param_68));
param_69 = 0.05f;
param_70 = (_e937 + -0.82f);
let _e1008 = rhIn_f((&param_69), (&param_70));
param_71 = _e998;
param_72 = _e938;
let _e1012 = rhIn_f((&param_71), (&param_72));
let _e1014 = mix(((_e969 * (0.24f + (0.12f * sin((_e970 * 5.2f))))) * (_e976 + ((_e977 * 0.5f) * _e934))), mix((_e982 * ((_e983 * 0.8f) + (_e985 * 0.2f))), ((vec3<f32>(1f, 0.6f, 0.25f) * ((0.12f + (0.9f * _e989)) + _e993)) + (_e961 * _e962)), vec3((_e1006 * _e1008))), vec3(_e1012));
let _e1017 = given.uOwn[6i];
phi_7065_ = _e1014;
if (_e1017 > 0f) {
let _e1019 = rhSky;
let _e1021 = rhGlow;
phi_7065_ = mix(_e1014, ((_e1019 * 0.8f) + (_e1021 * 0.1f)), vec3((max(_e1017, 0f) * smoothstep(0.5f, 0.8f, _e934))));
}
let _e1030 = phi_7065_;
param_73 = _e1030;
param_74 = _e891;
let _e1031 = rhVeil_f((&param_73), (&param_74));
param_75 = _e998;
param_76 = min(min((_e938 * 1.35f), (max(max((((_e934 - 1f) + (0.3f * _e931)) + (0.7f * _e945)), (-3.25f - _e925)), (_e950 - 4.6f)) * _e923)), max((abs((abs(_e927) - 1.35f)) - 0.11f), (_e934 - 1.3f)));
let _e1036 = rhIn_f((&param_75), (&param_76));
local_6 = mix(_e884, _e1031, vec3((_e657 * _e1036)));
continue;
} else {
break;
}
continuing {
let _e1790 = local_6;
phi_6947_ = _e1790;
phi_6901_ = (_e886 + 1i);
}
}
let _e1797 = local_7;
phi_6946_ = _e1797;
}
let _e1042 = phi_6946_;
let _e1044 = rhAxis[2u];
let _e1046 = rhAxis[0u];
let _e1048 = vec3<f32>(_e1044, 0f, -(_e1046));
let _e1050 = rhEnd;
let _e1051 = (vec3<f32>(0f, _e635, 0f) - _e1050);
dir = vec3<f32>(_e691.x, _e691.y, 1f);
let _e1056 = rhAxis;
let _e1058 = vec3<f32>(dot(_e1051, _e1048), _e635, dot(_e1051, _e1056));
o_1 = _e1058;
phi_6902_ = 0i;
phi_6923_ = f32();
phi_6912_ = f32();
phi_6904_ = f32();
loop {
let _e1060 = phi_6902_;
let _e1062 = phi_6923_;
let _e1064 = phi_6912_;
let _e1066 = phi_6904_;
phi_6922_ = _e1062;
phi_6911_ = _e1064;
phi_6903_ = _e1066;
if (_e1060 < 2i) {
let _e1068 = dir;
let _e1071 = dir[1u];
let _e1072 = rhAxis;
let _e1075 = vec3<f32>(dot(_e1068, _e1048), _e1071, max(dot(_e1068, _e1072), 0.05f));
ld = _e1075;
let _e1077 = o_1[2u];
let _e1080 = ld[2u];
let _e1081 = (-(_e1077) / _e1080);
param_77 = _e1058;
param_78 = _e1075;
param_79 = 1f;
let _e1082 = rhVault_f((&param_77), (&param_78), (&param_79));
vt = _e1082;
let _e1084 = vt[0u];
let _e1085 = max(_e1084, _e1081);
let _e1087 = vt[1u];
let _e1088 = o_1[2u];
let _e1090 = ld[2u];
let _e1093 = (min(_e1087, ((_e625 - _e1088) / _e1090)) - _e1085);
let _e1094 = dir[1u];
local_8 = _e1085;
local_9 = _e1093;
local_10 = _e1081;
if ((_e635 + (_e1094 * select(_e1081, _e1085, (_e1093 > 0f)))) > 0f) {
phi_6922_ = _e1085;
phi_6911_ = _e1093;
phi_6903_ = _e1081;
break;
}
dir[0u] = _e786.x;
dir[1u] = _e786.y;
continue;
} else {
break;
}
continuing {
phi_6902_ = (_e1060 + 1i);
let _e1801 = local_8;
phi_6923_ = _e1801;
let _e1804 = local_9;
phi_6912_ = _e1804;
let _e1807 = local_10;
phi_6904_ = _e1807;
}
}
let _e1105 = phi_6922_;
let _e1107 = phi_6911_;
let _e1109 = phi_6903_;
let _e1111 = vt[0u];
if (_e1109 > _e1111) {
phi_6929_ = 1f;
} else {
let _e1114 = rhW;
phi_6929_ = clamp(((_e1107 * _e1107) / (((11f * _e1114) * _e784) * max(_e1105, 0.1f))), 0f, 1f);
}
let _e1122 = phi_6929_;
phi_6976_ = _e1042;
if ((_e1107 > 0f) && (_e1105 > 0f)) {
let _e1126 = ld;
q_6 = (_e1058 + (_e1126 * _e1105));
let _e1130 = q_6[1u];
q_6[1u] = abs(_e1130);
let _e1132 = q_6;
param_80 = _e1132.xy;
let _e1134 = rhCurve_f((&param_80), (&param_81), (&param_82));
let _e1135 = param_81;
n_2 = _e1135;
let _e1136 = param_82;
let _e1137 = vt[0u];
if (_e1109 > _e1137) {
let _e1141 = q_6;
param_83 = _e1141.xy;
param_84 = ((_e784 * _e1105) * 1.2f);
let _e1143 = rhLattice_f((&param_83), (&param_84), (&param_85));
let _e1144 = param_85;
let _e1145 = rhReed;
let _e1147 = rhSky;
let _e1149 = rhGlow;
let _e1154 = q_6[0u];
let _e1155 = rhW;
param_86 = (((_e1154 / _e1155) * 0.5f) + 0.5f);
let _e1159 = band_f((&param_86));
let _e1160 = rhGain;
let _e1165 = given.uEnergy;
let _e1168 = rhNight;
let _e1175 = given.uKeys;
let _e1180 = given.uOwn[6i];
let _e1181 = (_e1180 != 0f);
phi_4971_ = _e1181;
if !(_e1181) {
phi_4971_ = (_e657 != 0f);
}
let _e1185 = phi_4971_;
if _e1185 {
let _e1187 = given.uHits;
phi_6939_ = (1.3f * _e1187);
} else {
phi_6939_ = 0f;
}
let _e1190 = phi_6939_;
let _e1194 = q_6[0u];
let _e1197 = q_6[1u];
param_87 = 0.02f;
param_88 = max((abs(_e1194) - 0.42f), (_e1197 - 1.7f));
let _e1200 = rhIn_f((&param_87), (&param_88));
phi_6956_ = _e1122;
phi_6950_ = mix(((_e1145 * 1.15f) * ((_e1147 * 0.8f) + (_e1149 * 0.2f))), (vec3<f32>(0.02f, 0.016f, 0.015f) + (vec3<f32>(1f, 0.6f, 0.25f) * (((((0.1f + ((1.4f * clamp((_e1159 * _e1160), 0f, 1f)) * _e1165)) + (1.2f * _e1168)) + (1.8f * _e840)) + ((1.8f * _e1144) * _e1175)) + _e1190))), vec3(max(_e1143, _e1200)));
} else {
let _e1205 = q_6[2u];
let _e1207 = rhStep;
let _e1208 = ((_e1205 - 0.6f) / _e1207);
let _e1210 = floor((_e1208 + 0.5f));
let _e1212 = rhStep;
let _e1213 = ((_e784 * _e1105) / _e1212);
let _e1216 = (1f / (1f + (60f * _e1213)));
let _e1218 = q_6[2u];
param_89 = vec2<f32>((_e1136 * 60f), (_e1218 * 1.5f));
let _e1221 = noise_f((&param_89));
let _e1222 = (_e1208 - _e1210);
let _e1224 = n_2[0u];
let _e1227 = n_2[1u];
let _e1230 = rhAxis;
let _e1233 = abs(_e1222);
param_90 = 0.5f;
param_91 = 0.2f;
param_92 = _e1233;
let _e1234 = rhOff_f((&param_90), (&param_91), (&param_92));
let _e1237 = normalize((((_e1048 * _e1224) + vec3<f32>(0f, _e1227, 0f)) + (((_e1230 * _e1222) * 1.6f) * _e1234)));
N = _e1237;
let _e1238 = rhReed;
param_93 = 0.5f;
param_94 = 0f;
param_95 = _e1233;
let _e1240 = rhOff_f((&param_93), (&param_94), (&param_95));
let _e1243 = (_e1221 - 0.5f);
param_96 = (0.04f + _e1213);
param_97 = 0f;
param_98 = abs((_e1233 - 0.32f));
let _e1251 = rhOff_f((&param_96), (&param_97), (&param_98));
let _e1256 = rhSky;
let _e1258 = N[1u];
let _e1263 = rhGlow;
let _e1264 = rhPad;
let _e1268 = rhDisc;
param_99 = clamp((0.45f + dot(_e1237, normalize(vec3<f32>(_e1268.x, _e1268.y, 1f)))), 0f, 1f);
let _e1276 = rhSq_f((&param_99));
let _e1280 = ((((_e1238 * vec3<f32>(0.5f, 0.45f, 0.42f)) * ((0.4f + (0.8f * _e1240)) + ((0.6f * _e1243) * _e1216))) * (1f - ((0.6f * _e1251) * _e1216))) * ((_e1256 * (0.18f + (0.4f * clamp(_e1258, 0f, 1f)))) + ((_e1263 * (0.3f + (1.1f * _e1264))) * (_e1276 + 0.2f))));
let _e1282 = rhN;
let _e1284 = n_2[0u];
param_100 = ((_e1210 + 0.5f) / _e1282);
param_101 = (0.5f - (0.5f * _e1284));
let _e1287 = rhSounds_f((&param_100), (&param_101), (&param_102));
let _e1288 = param_102;
let _e1291 = given.uOwn[6i];
phi_6938_ = _e1280;
if (_e1291 > 0f) {
let _e1293 = rhSky;
let _e1295 = rhGlow;
let _e1296 = rhPad;
let _e1302 = N[1u];
phi_6938_ = mix(_e1280, ((_e1293 * 0.75f) + (_e1295 * (0.1f + (0.25f * _e1296)))), vec3((max(_e1291, 0f) * smoothstep(0.62f, 0.92f, (_e1302 + (0.3f * _e1243))))));
}
let _e1310 = phi_6938_;
phi_6959_ = _e1122;
if (_e1291 < 0f) {
let _e1316 = min(_e1291, 0f);
param_103 = (0.04f + (3f * _e1213));
param_104 = (abs((fract((_e1136 * 7f)) - 0.5f)) - 0.07f);
let _e1325 = rhIn_f((&param_103), (&param_104));
phi_6959_ = (_e1122 * (1f - (((_e1316 * -0.93f) * smoothstep(0.24f, (0.3f + _e1213), _e1233)) * (1f - (0.9f * _e1325)))));
}
let _e1332 = phi_6959_;
param_105 = 0.75f;
param_106 = 0.2f;
param_107 = _e1136;
let _e1339 = rhOff_f((&param_105), (&param_106), (&param_107));
phi_6956_ = _e1332;
phi_6950_ = (_e1310 + (((((_e1287 * _e1288) * 0.9f) * smoothstep(0.15f, 0.5f, _e1233)) * (0.35f + _e1221)) * _e1339));
}
let _e1343 = phi_6956_;
let _e1345 = phi_6950_;
param_108 = _e1345;
param_109 = _e1105;
let _e1346 = rhVeil_f((&param_108), (&param_109));
phi_6976_ = mix(_e1042, _e1346, vec3(_e1343));
}
let _e1350 = phi_6976_;
let _e1351 = ld;
let _e1355 = abs((_e1058 + (_e1351 * _e1109)).xy);
e = _e1355;
let _e1356 = rhH;
let _e1357 = (vec2<f32>(1.06f, 1.3f) * _e1356);
let _e1359 = e[0u];
let _e1360 = rhW;
if _e658 {
phi_6966_ = mix(vec2<f32>(0.98f, 0.4f), vec2<f32>(1.14f, 1.42f), vec2(-(_e657)));
} else {
phi_6966_ = vec2<f32>(0.98f, 0.4f);
}
let _e1365 = phi_6966_;
let _e1371 = e[1u];
let _e1377 = e[1u];
pd = max((abs((vec2(_e1359) - (_e1365 * _e1360))) - mix(vec2<f32>(0.28f, 0.28f), vec2<f32>(0.13f, 0.13f), clamp((vec2(_e1371) / _e1357), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f)))), (vec2(_e1377) - _e1357));
let _e1384 = pd[0u];
let _e1386 = pd[1u];
param_110 = ((_e784 * _e1109) * 1.3f);
param_111 = min(_e1384, _e1386);
let _e1388 = rhIn_f((&param_110), (&param_111));
let _e1389 = rhReed;
param_112 = (_e1355 * vec2<f32>(40f, 2f));
let _e1392 = noise_f((&param_112));
let _e1396 = rhSky;
let _e1398 = rhGlow;
param_113 = (((_e1389 * 0.8f) * (0.6f + (0.6f * _e1392))) * ((_e1396 * 0.7f) + (_e1398 * 0.2f)));
param_114 = _e1109;
let _e1402 = rhVeil_f((&param_113), (&param_114));
let _e1407 = given.uOwn[3i];
let _e1408 = max(_e1407, 0f);
let _e1409 = (0.7f * _e1408);
phi_6978_ = mix(_e1350, _e1402, vec3(_e1388));
phi_6977_ = 0i;
loop {
let _e1411 = phi_6978_;
let _e1413 = phi_6977_;
local_5 = _e1411;
local_12 = _e1411;
if (_e1413 < 6i) {
let _e1415 = f32(_e1413);
let _e1416 = (_e1413 == 0i);
if _e1416 {
phi_7016_ = 24f;
} else {
if (_e1413 == 1i) {
phi_7015_ = 11.3f;
} else {
if (_e1413 == 5i) {
phi_7014_ = 5.4f;
} else {
phi_7014_ = (30f - (5.3f * _e1415));
}
let _e1422 = phi_7014_;
phi_7015_ = _e1422;
}
let _e1424 = phi_7015_;
phi_7016_ = _e1424;
}
let _e1426 = phi_7016_;
let _e1427 = (_e1413 == 1i);
if _e1427 {
phi_7020_ = 1f;
} else {
phi_7020_ = clamp((1f + (1.3f * _e1407)), 0f, 1f);
}
let _e1432 = phi_7020_;
let _e1433 = k_2[1u];
h_2 = select(_e691, _e786, vec2(((_e635 + (_e1433 * _e1426)) < 0f)));
let _e1440 = h_2[0u];
let _e1443 = h_2[1u];
q_7 = vec2<f32>((_e1440 * _e1426), abs((_e635 + (_e1443 * _e1426))));
let _e1448 = rhReed;
let _e1450 = q_7[1u];
let _e1456 = rhSky;
let _e1457 = rhPad;
let _e1459 = q_7[1u];
let _e1464 = rhGlow;
if ((_e1413 < 2i) || (_e1413 == 5i)) {
if _e1416 {
let _e1471 = (_e1408 * 4.2f);
phi_7043_ = vec3<f32>((9.5f - _e1471), (2.8f + _e1471), (2.4f + _e1409));
} else {
if _e1427 {
phi_7038_ = vec3<f32>(-3.6f, 5f, 0.5f);
} else {
phi_7038_ = vec3<f32>((3.7f - (2.3f * _e645)), (1.2f + _e1409), (((2.5f + _e1409) * _e1432) + 0.01f));
}
let _e1484 = phi_7038_;
phi_7043_ = _e1484;
}
let _e1486 = phi_7043_;
let _e1491 = q_7;
param_115 = _e1491;
param_116 = _e1486;
param_117 = (7f + (_e1415 * 13f));
param_118 = ((_e784 * _e1426) * 1.2f);
let _e1492 = rhClump_f((&param_115), (&param_116), (&param_117), (&param_118));
phi_7051_ = (_e1432 * _e1492);
phi_7050_ = _e1426;
phi_7047_ = ((_e1448 * (0.06f + (0.16f * clamp((_e1450 * 0.6f), 0f, 1f)))) * (_e1456 + (_e1464 * (0.3f + ((1.3f * _e1457) * clamp((_e1459 - 0.5f), 0f, 1f))))));
phi_7044_ = _e1411;
} else {
let _e1498 = given.uTravel;
let _e1505 = fract(((0.62f + (0.44f * (4f - _e1415))) - ((_e1498 - (floor((_e1498 / 400f)) * 400f)) * 0.0025f)));
let _e1510 = q_7[0u];
q_7[0u] = (_e1510 - (((_e1505 - 0.5f) * 2.4f) * _e1426));
param_119 = 1f;
param_120 = 0.9f;
param_121 = _e1505;
let _e1519 = rhOff_f((&param_119), (&param_120), (&param_121));
let _e1520 = ((clamp((select(1f, 0f, (_e1413 == 2i)) + (1.4f * _e1407)), 0f, 1f) * smoothstep(0f, 0.1f, _e1505)) * _e1519);
let _e1521 = q_7[0u];
let _e1523 = (abs(_e1521) < 3.2f);
phi_5538_ = _e1523;
if _e1523 {
let _e1524 = q_7[1u];
phi_5538_ = (_e1524 < 2.8f);
}
let _e1527 = phi_5538_;
if _e1527 {
let _e1529 = q_7;
param_122 = _e1529;
let _e1530 = rhBoat_f((&param_122));
param_123 = (_e784 * _e1426);
param_124 = _e1530;
let _e1531 = rhIn_f((&param_123), (&param_124));
phi_7030_ = (_e1520 * _e1531);
} else {
phi_7030_ = 0f;
}
let _e1534 = phi_7030_;
let _e1535 = rhSky;
let _e1538 = q_7;
q_7 = (_e1538 - vec2<f32>(-2.3f, 0.75f));
let _e1542 = given.uKind[3i];
param_125 = _e1542;
let _e1543 = rhInk_f((&param_125));
let _e1545 = rhPhr;
let _e1548 = q_7;
let _e1549 = dot(_e1548, _e1548);
let _e1558 = rhPhr;
phi_7051_ = _e1534;
phi_7050_ = (_e1426 * (1f - (0.6f * _e1558)));
phi_7047_ = (vec3<f32>(0.016f, 0.014f, 0.016f) + (_e1535 * 0.05f));
phi_7044_ = (_e1411 + (((mix(vec3<f32>(1f, 0.6f, 0.25f), _e1543, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e1545) * _e1520) * ((0.15f * exp(-(_e1549))) + exp((_e1549 * -60f)))));
}
let _e1563 = phi_7051_;
let _e1565 = phi_7050_;
let _e1567 = phi_7047_;
let _e1569 = phi_7044_;
param_126 = _e1567;
param_127 = _e1565;
let _e1570 = rhVeil_f((&param_126), (&param_127));
let _e1572 = mix(_e1569, _e1570, vec3(_e1563));
phi_7079_ = _e1572;
if _e1427 {
let _e1573 = rhSky;
let _e1574 = rhGlow;
let _e1577 = k_2[0u];
let _e1579 = rhDisc[0u];
param_128 = ((_e1577 - _e1579) * 2.2f);
let _e1582 = rhSq_f((&param_128));
let _e1587 = k_2[1u];
let _e1590 = abs((_e1587 + (0.04f * _e635)));
let _e1594 = (*p_5)[0u];
let _e1598 = k_2[1u];
param_129 = vec2<f32>(((_e1594 * 2f) + (0.02f * _e627)), (_e1598 * 8f));
let _e1601 = noise_f((&param_129));
phi_7079_ = mix(_e1572, (_e1573 + ((_e1574 * 0.25f) * exp(-(_e1582)))), vec3(clamp(((exp((_e1590 * -22f)) * (0.25f + (0.45f * _e1601))) * (0.8f + (0.6f * _e678))), 0f, 1f)));
}
let _e1612 = phi_7079_;
local_11 = _e1612;
continue;
} else {
break;
}
continuing {
let _e1822 = local_11;
phi_6978_ = _e1822;
phi_6977_ = (_e1413 + 1i);
}
}
let _e1614 = k_2[1u];
let _e1840 = local_12;
phi_7007_ = _e1840;
if (_e1614 < 0f) {
let _e1616 = rhSky;
let _e1622 = local_5;
let _e1624 = rhGlow;
let _e1631 = k_2[0u];
let _e1633 = rhDisc[0u];
param_130 = ((_e1631 - _e1633) * 5f);
let _e1636 = rhSq_f((&param_130));
let _e1640 = sl[1u];
let _e1644 = rhDrone;
phi_7007_ = (mix(_e1622, (_e1616 * vec3<f32>(0.12f, 0.15f, 0.16f)), vec3((0.62f * smoothstep(0.02f, 0.55f, _e696)))) + (_e1624 * ((_e782 * ((0.5f * clamp(sin(_e780), 0f, 1f)) + 0.25f)) + (((exp(-(_e1636)) * smoothstep(0.004f, 0.009f, _e1640)) * 0.4f) * ((0.5f + (0.8f * _e1644)) + _e840)))));
}
let _e1653 = phi_7007_;
let _e1656 = given.uOwn[6i];
phi_7011_ = _e1653;
if (_e1656 > 0f) {
let _e1658 = k_2[1u];
phi_7013_ = _e1653;
if (_e1658 < 0f) {
let _e1661 = (_e635 / max(_e696, 0.004f));
let _e1663 = k_2[0u];
let _e1665 = vec2<f32>((_e1663 * _e1661), _e1661);
param_131 = (_e1665 * vec2<f32>(0.22f, 0.6f));
let _e1667 = fbm_f((&param_131));
param_132 = (_e1665 * vec2<f32>(0.9f, 1.6f));
let _e1669 = noise_f((&param_132));
param_133 = ((_e1665 * 0.7f) + vec2<f32>(9f, 9f));
let _e1672 = noise_f((&param_133));
let _e1675 = rhSky;
let _e1677 = rhGlow;
let _e1678 = k_2[0u];
let _e1680 = rhDisc[0u];
param_134 = ((_e1678 - _e1680) * 2f);
let _e1683 = rhSq_f((&param_134));
param_135 = ((_e1675 * 1.15f) + ((_e1677 * (0.16f + (0.3f * exp(-(_e1683))))) * (0.7f + (0.6f * smoothstep(0.4f, 0.65f, _e1667)))));
param_136 = (_e1661 * 0.6f);
let _e1695 = rhVeil_f((&param_135), (&param_136));
let _e1699 = max(_e1656, 0f);
let _e1700 = smoothstep(0.3f, 0.55f, _e1667);
param_137 = 0.012f;
param_138 = (abs((_e1672 - 0.5f)) - 0.004f);
let _e1719 = rhIn_f((&param_137), (&param_138));
phi_7013_ = ((mix(_e1653, (_e1695 * (0.86f + (0.24f * _e1669))), vec3(((_e1699 * (0.35f + (0.65f * _e1700))) * smoothstep(0.004f, 0.03f, _e696)))) + ((((vec3<f32>(1f, 0.6f, 0.25f) * _e1699) * _e782) * 0.5f) * clamp((1f - (abs(_e780) * 0.3f)), 0f, 1f))) * (1f - ((((0.3f * _e1699) * _e1719) * smoothstep(0.03f, 0.1f, _e696)) * (1f - _e1700))));
}
let _e1728 = phi_7013_;
phi_7012_ = _e1728;
phi_7010_ = 0i;
loop {
let _e1730 = phi_7012_;
let _e1732 = phi_7010_;
local_14 = _e1730;
if (_e1732 < 3i) {
let _e1734 = f32(_e1732);
let _e1737 = (*p_5);
let _e1753 = (((_e1737 * (22f - (5f * _e1734))) + vec2<f32>(((_e627 * (0.12f + (0.05f * _e1734))) + sin(((_e627 * 0.2f) + _e1734))), (_e627 * (0.5f + (0.12f * _e1734))))) + vec2((_e1734 * 7.3f)));
param_139 = floor(_e1753);
let _e1755 = hash22_f((&param_139));
hh = _e1755;
let _e1761 = rhSky;
param_140 = (0.09f + (0.02f * _e1734));
param_141 = 0.02f;
param_142 = length(((fract(_e1753) - vec2<f32>(0.2f, 0.2f)) - (_e1755 * 0.6f)));
let _e1768 = rhOff_f((&param_140), (&param_141), (&param_142));
let _e1771 = hh[0u];
let _e1774 = rhTex;
local_13 = (_e1730 + ((((((_e1761 * 0.3f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * max(_e1656, 0f)) * _e1768) * step(0.4f, _e1771)) * (0.5f + (0.5f * _e1774))));
continue;
} else {
break;
}
continuing {
let _e1844 = local_13;
phi_7012_ = _e1844;
phi_7010_ = (_e1732 + 1i);
}
}
let _e1848 = local_14;
phi_7011_ = _e1848;
}
let _e1781 = phi_7011_;
return (_e1781 * (vec3<f32>(0.72f, 0.72f, 0.72f) + (_e1781 * 0.5f)));
}
fn smin_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e495 = (*b_1);
let _e496 = (*a_2);
let _e499 = (*k_3);
let _e502 = clamp((0.5f + ((0.5f * (_e495 - _e496)) / _e499)), 0f, 1f);
let _e503 = (*b_1);
let _e504 = (*a_2);
let _e506 = (*k_3);
return (mix(_e503, _e504, _e502) - ((_e506 * _e502) * (1f - _e502)));
}
fn rhPot_f(q_8: ptr<function, vec2<f32>>) -> f32 {
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
let _e499 = (*q_8);
let _e506 = (*q_8)[0u];
let _e508 = (*q_8)[1u];
let _e509 = (*q_8)[1u];
param_143 = ((length(((_e499 - vec2<f32>(0f, 0.11f)) * vec2<f32>(10f, 8.695652f))) - 1f) * 0.1f);
param_144 = (length(vec2<f32>(_e506, (_e508 - clamp(_e509, 0.2f, 0.27f)))) - 0.045f);
param_145 = 0.05f;
let _e515 = smin_f((&param_143), (&param_144), (&param_145));
let _e516 = (*q_8);
param_146 = _e515;
param_147 = (length(((_e516 - vec2<f32>(0f, 0.3f)) * vec2<f32>(0.6f, 1.2f))) - 0.035f);
param_148 = 0.02f;
let _e521 = smin_f((&param_146), (&param_147), (&param_148));
let _e522 = (*q_8);
let _e526 = (*q_8);
let _e532 = (*q_8);
return min(min(_e521, max((length((_e522 - vec2<f32>(-0.09f, 0.27f))) - 0.065f), (0.045f - length((_e526 - vec2<f32>(-0.115f, 0.305f)))))), (abs((length(((_e532 - vec2<f32>(0.09f, 0.18f)) * vec2<f32>(1f, 0.7f))) - 0.06f)) - 0.011f));
}
fn rhOutOf_f(d_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var g_1: vec2<f32>;
var param_149: vec2<f32>;
var s_1: vec2<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var phi_6714_: vec3<f32>;
let _e508 = (*d_3);
let _e511 = (*d_3)[2u];
g_1 = (_e508.xy / vec2(max(_e511, 0.15f)));
let _e516 = (*d_3)[0u];
let _e519 = (*d_3)[1u];
let _e522 = (*d_3)[1u];
let _e528 = given.uTime;
param_149 = ((vec2<f32>((_e516 * 2f), (_e519 * 4f)) / vec2((0.45f + abs(_e522)))) + vec2<f32>((0.01f * _e528), 3f));
let _e532 = fbm_f((&param_149));
let _e533 = rhDay;
let _e534 = (*d_3)[1u];
let _e543 = rhDrone;
let _e548 = g_1[0u];
let _e550 = g_1[1u];
let _e553 = (vec2<f32>(_e548, abs(_e550)) - vec2<f32>(-0.1f, 0.19f));
s_1 = _e553;
let _e556 = given.uOwn[7i];
let _e557 = max(_e556, 0f);
let _e558 = rhBeam;
let _e560 = dot(_e553, _e553);
param_150 = 0.055f;
param_151 = 0.048f;
param_152 = length(_e553);
let _e566 = rhOff_f((&param_150), (&param_151), (&param_152));
let _e568 = g_1[1u];
let _e573 = ((((_e533 * mix(vec3<f32>(1f, 0.94f, 0.86f), vec3<f32>(0.2f, 0.33f, 0.5f), vec3(smoothstep(0f, 0.9f, abs(_e534))))) * (0.42f + (0.5f * _e532))) * (0.9f + (0.3f * _e543))) + ((_e558 * _e557) * ((0.12f * exp((_e560 * -14f))) + ((1.2f * _e566) * step(0f, _e568)))));
let _e574 = g_1[1u];
phi_6714_ = _e573;
if (_e574 < 0f) {
let _e576 = g_1[1u];
let _e578 = max(-(_e576), 0.01f);
let _e579 = (1f / _e578);
let _e580 = g_1[0u];
param_153 = vec2<f32>(((_e580 * _e579) * 5f), ((5f / _e578) + (_e528 * 0.3f)));
let _e587 = noise_f((&param_153));
let _e588 = g_1[0u];
param_154 = vec2<f32>(((_e588 * _e579) * 13f), ((11f / _e578) - (_e528 * 0.4f)));
let _e595 = noise_f((&param_154));
let _e597 = (_e587 + (0.5f * _e595));
let _e598 = rhSky;
let _e604 = rhBeam;
let _e606 = s_1[0u];
let _e608 = s_1[0u];
phi_6714_ = ((mix(_e573, (_e598 * 0.7f), vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.7f + (0.4f * _e597))) + (((_e604 * exp(((-(_e606) * _e608) * 90f))) * smoothstep(0.75f, 1.15f, _e597)) * 0.5f));
}
let _e618 = phi_6714_;
let _e619 = g_1[0u];
param_155 = vec2<f32>((_e619 * 7f), 2f);
let _e622 = noise_f((&param_155));
let _e625 = (*d_3);
let _e627 = (*d_3)[2u];
let _e628 = (*d_3)[1u];
let _e634 = ((_e625.xy / vec2(max((_e627 + (_e628 * 0.5f)), 0.2f))) * 34f);
param_156 = floor(_e634);
let _e636 = hash21_f((&param_156));
let _e637 = rhNight;
param_157 = 0.13f;
param_158 = 0.03f;
param_159 = length((fract(_e634) - vec2<f32>(0.5f, 0.5f)));
let _e643 = rhOff_f((&param_157), (&param_158), (&param_159));
let _e645 = (*d_3)[1u];
let _e657 = rhDay;
let _e658 = rhReed;
let _e661 = g_1[1u];
param_160 = 0.004f;
param_161 = (abs(_e661) - (0.018f + (0.03f * _e622)));
let _e664 = rhIn_f((&param_160), (&param_161));
return mix((_e618 + ((vec3<f32>(0.5f, 0.55f, 0.6f) * (((_e637 * step(0.9f, _e636)) * _e643) * smoothstep(0f, 0.3f, _e645))) * (0.6f + (0.4f * sin(((_e528 * 0.6f) + (_e636 * 700f))))))), ((_e657 * _e658) * 0.35f), vec3((_e557 * _e664)));
}
fn rhPasser_f(w_2: ptr<function, vec2<f32>>, soft_1: ptr<function, f32>) -> f32 {
var q_9: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
let _e498 = (*w_2);
let _e500 = given.uHits;
let _e503 = rhW;
q_9 = (_e498 - vec2<f32>(((((1.3f * _e500) - 0.5f) * _e503) * 0.6f), 0f));
let _e509 = q_9[0u];
let _e511 = q_9[1u];
let _e512 = q_9[1u];
let _e518 = q_9[1u];
let _e521 = (*soft_1);
param_162 = (0.06f + _e521);
param_163 = -0.04f;
param_164 = ((length(vec2<f32>(_e509, (_e511 - clamp(_e512, 0.2f, 1.4f)))) - 0.45f) + (0.15f * _e518));
let _e523 = rhOff_f((&param_162), (&param_163), (&param_164));
return (1f - (_e500 * _e523));
}
fn rhLight_f(q_10: ptr<function, vec3<f32>>, N_1: ptr<function, vec3<f32>>, ao: ptr<function, f32>) -> vec3<f32> {
var e_1: vec3<f32>;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: f32;
var phi_6712_: vec3<f32>;
let _e507 = (*q_10);
let _e508 = (vec3<f32>(-0.6f, 1.5f, -2.2f) - _e507);
let _e509 = rhFar;
let _e511 = (*q_10);
let _e512 = (vec3<f32>(0f, 1.3f, _e509) - _e511);
e_1 = _e512;
let _e513 = dot(_e508, _e508);
let _e514 = dot(_e512, _e512);
let _e516 = e_1[2u];
let _e517 = (_e516 - 2.6f);
let _e518 = rhLamp;
let _e519 = (*N_1);
let _e534 = rhPad;
let _e538 = rhDay;
let _e539 = (*N_1);
let _e551 = rhDrone;
let _e556 = rhBeam;
let _e559 = (*N_1)[1u];
let _e569 = rhDay;
let _e573 = (*ao);
let _e574 = (((((((_e518 * clamp((((dot(_e519, _e508) / sqrt(_e513)) * 0.75f) + 0.25f), 0f, 1f)) * 12f) / vec3(((2.5f + _e513) + ((0.16f * _e513) * _e513)))) * (0.7f + (0.8f * _e534))) + ((((_e538 * clamp((((dot(_e539, _e512) / sqrt(_e514)) * 0.8f) + 0.2f), 0f, 1f)) * 6f) / vec3((1.5f + _e514))) * (0.5f + (0.8f * _e551)))) + (((((_e556 * vec3<f32>(0.8f, 0.5f, 0.22f)) * (0.6f - (0.4f * _e559))) * 0.3f) / vec3((1f + ((0.3f * _e517) * _e517)))) + (_e569 * vec3<f32>(0.013f, 0.011f, 0.01f)))) * _e573);
let _e575 = (*q_10);
let _e577 = rhSun;
let _e580 = rhSun[2u];
let _e583 = e_1[2u];
let _e585 = (_e575.xy + ((_e577.xy / vec2(_e580)) * _e583));
let _e586 = e_1[2u];
param_165 = _e585;
param_166 = (0.01f + (0.005f * _e586));
let _e589 = rhLattice_f((&param_165), (&param_166), (&param_167));
let _e590 = param_167;
param_168 = _e585;
param_169 = 0.1f;
let _e591 = rhPasser_f((&param_168), (&param_169));
let _e593 = e_1[2u];
let _e594 = rhFar;
let _e597 = given.uCue;
let _e600 = ((_e593 / _e594) - (1.05f * (1f - _e597)));
let _e601 = rhFar;
param_170 = _e601;
param_171 = 1.5f;
let _e602 = e_1[2u];
param_172 = _e602;
let _e603 = rhOff_f((&param_170), (&param_171), (&param_172));
let _e616 = given.uOwn[6i];
phi_6712_ = _e574;
if (_e616 < 0f) {
let _e618 = (*q_10);
param_173 = (_e618 + vec3<f32>(-0.025f, 0.0375f, 0.0215f));
param_174 = vec3<f32>(-0.5f, 0.75f, 0.43f);
param_175 = 1f;
let _e620 = rhVault_f((&param_173), (&param_174), (&param_175));
let _e624 = (*q_10)[2u];
let _e628 = rhStep;
let _e629 = (((_e624 + (0.43f * max(_e620.y, 0f))) - 0.95f) / _e628);
let _e632 = rhDay;
let _e634 = (*ao);
let _e636 = rhBeam;
let _e638 = rhR;
let _e640 = rhR;
let _e646 = rhStep;
let _e650 = (*N_1);
phi_6712_ = (_e574 + ((((_e632 * 0.16f) * _e634) + (((_e636 * 0.55f) * smoothstep((_e638 * 0.8f), (_e640 * 1.3f), (abs((_e629 - floor((_e629 + 0.5f)))) * _e646))) * clamp((dot(_e650, vec3<f32>(-0.5f, 0.75f, 0.43f)) * 1.4f), 0f, 1f))) * -(min(_e616, 0f))));
}
let _e659 = phi_6712_;
let _e660 = rhBeam;
let _e664 = given.uKeys;
let _e666 = rhGain;
let _e670 = (*N_1);
let _e671 = rhSun;
return (_e659 + (((_e660 * ((_e589 * _e591) * ((0.2f + (0.8f * _e603)) + ((2.2f * _e597) * exp(((-(_e600) * _e600) * 7f)))))) * (1f + (((1.5f * _e590) * _e664) * _e666))) * clamp((dot(_e670, _e671) * 2.2f), 0f, 1f)));
}
fn rhMirror_f(q_11: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var sl_1: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var r_2: vec3<f32>;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: f32;
var y: vec3<f32>;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: f32;
var phi_6715_: f32;
var phi_6716_: vec3<f32>;
let _e521 = (*q_11);
let _e523 = (_e521.xz * vec2<f32>(2.4f, 1.1f));
let _e525 = given.uTime;
param_176 = (_e523 + vec2<f32>(0f, (_e525 * 0.17f)));
let _e529 = noise_f((&param_176));
param_177 = ((_e523 * 1.7f) - vec2<f32>((_e525 * 0.13f), 4f));
let _e534 = noise_f((&param_177));
sl_1 = (vec2<f32>(_e529, _e534) - vec2<f32>(0.5f, 0.5f));
param_178 = ((_e523 * 5.1f) + vec2<f32>((_e525 * 0.3f), 0f));
let _e541 = noise_f((&param_178));
param_179 = ((_e523 * 4.3f) - vec2<f32>(2f, (_e525 * 0.35f)));
let _e546 = noise_f((&param_179));
let _e550 = rhTex;
let _e553 = sl_1;
let _e555 = (*q_11);
let _e557 = (_e555.xz - vec2<f32>(0.3f, 3.72f));
let _e558 = length(_e557);
let _e562 = given.uHits;
let _e565 = ((_e558 + -0.199f) - (1.8f * (1f - _e562)));
let _e566 = (_e565 * 9f);
let _e571 = (exp((((_e565 * -9f) * _e566) * 0.25f)) * _e562);
let _e573 = (*q_11);
sl_1 = ((((_e553 + (((vec2<f32>(_e541, _e546) - vec2<f32>(0.5f, 0.5f)) * 0.2f) * (0.4f + _e550))) * 0.16f) / vec2((1f + (0.25f * length((_e573 - vec3<f32>(0f, 1f, 0f))))))) + ((((_e557 / vec2((_e558 + 0.001f))) * cos(_e566)) * _e571) * 0.3f));
let _e588 = (*rd)[0u];
let _e590 = sl_1[0u];
let _e593 = (*rd)[1u];
let _e596 = sl_1[1u];
let _e601 = (*rd)[2u];
let _e603 = normalize(vec3<f32>((_e588 + _e590), max((-(_e593) + (_e596 * 0.6f)), 0.02f), _e601));
r_2 = _e603;
let _e604 = rhR;
let _e606 = rhW;
let _e609 = (*q_11);
param_180 = _e609;
param_181 = _e603;
param_182 = (1f - ((0.8f * _e604) / _e606));
let _e610 = rhVault_f((&param_180), (&param_181), (&param_182));
let _e612 = rhFar;
let _e614 = (*q_11)[2u];
let _e617 = r_2[2u];
let _e621 = (*q_11);
let _e623 = (_e621 + (_e603 * max(min(_e610.y, ((_e612 - _e614) / _e617)), 0f)));
y = _e623;
let _e624 = _e623.xy;
param_183 = _e624;
let _e625 = rhCurve_f((&param_183), (&param_184), (&param_185));
let _e626 = param_184;
let _e627 = param_185;
let _e629 = y[2u];
let _e630 = rhFar;
if (_e629 > (_e630 - 0.02f)) {
let _e633 = sl_1;
param_186 = _e624;
param_187 = (0.03f + (0.02f * length(_e633)));
let _e637 = rhLattice_f((&param_186), (&param_187), (&param_188));
let _e638 = param_188;
let _e639 = rhReed;
let _e641 = rhDay;
let _e643 = rhDrone;
param_189 = _e603;
let _e647 = rhOutOf_f((&param_189));
let _e650 = given.uOwn[7i];
param_190 = _e624;
param_191 = 0.05f;
let _e654 = rhPasser_f((&param_190), (&param_191));
let _e659 = given.uKeys;
let _e661 = rhGain;
phi_6716_ = (mix((_e639 * 0.04f), mix(((_e641 * 1.6f) * (0.75f + (0.6f * _e643))), _e647, vec3(max(_e650, 0f))), vec3((_e637 * _e654))) * (1f + ((_e638 * _e659) * _e661)));
} else {
let _e665 = y[2u];
let _e667 = rhStep;
let _e668 = ((_e665 - 0.95f) / _e667);
let _e670 = floor((_e668 + 0.5f));
let _e673 = rhStep;
let _e675 = rhR;
let _e676 = (0.5f * _e627);
param_192 = 0.05f;
param_193 = ((abs((_e668 - _e670)) * _e673) - (_e675 * (1.18f - _e676)));
let _e680 = rhIn_f((&param_192), (&param_193));
let _e682 = rhN;
let _e685 = y[0u];
if (_e685 < 0f) {
phi_6715_ = _e676;
} else {
phi_6715_ = (1f - _e676);
}
let _e689 = phi_6715_;
param_194 = ((_e670 + 0.5f) / _e682);
param_195 = _e689;
let _e690 = rhSounds_f((&param_194), (&param_195), (&param_196));
let _e691 = param_196;
let _e692 = rhReed;
let _e695 = -(_e626);
param_197 = _e623;
param_198 = vec3<f32>(_e695.x, _e695.y, 0f);
param_199 = 0.9f;
let _e699 = rhLight_f((&param_197), (&param_198), (&param_199));
let _e703 = rhGain;
phi_6716_ = ((_e692 * mix(0.3f, 0.95f, _e680)) * (_e699 + ((((_e690 * _e691) * _e691) * 0.45f) * _e703)));
}
let _e708 = phi_6716_;
let _e709 = (*rd)[1u];
let _e710 = (1f + _e709);
let _e716 = rhDay;
return ((_e708 * mix(0.35f, 1f, clamp(((_e710 * _e710) * _e710), 0f, 1f))) + (((_e716 * _e571) * clamp(sin(_e566), 0f, 1f)) * 0.2f));
}
fn rhSeat_f(q_12: ptr<function, vec3<f32>>) -> vec3<f32> {
var d_4: vec3<f32>;
var phi_6711_: f32;
let _e495 = (*q_12)[0u];
if (_e495 < 0f) {
let _e497 = (*q_12)[0u];
let _e498 = rhW;
phi_6711_ = (_e497 + (0.74f * _e498));
} else {
let _e501 = (*q_12)[0u];
let _e502 = rhW;
phi_6711_ = (_e501 - (0.74f * _e502));
}
let _e506 = phi_6711_;
let _e508 = (*q_12)[1u];
let _e512 = (*q_12)[2u];
let _e513 = (_e512 - 0.95f);
let _e514 = rhStep;
let _e519 = rhStep;
d_4 = vec3<f32>(_e506, ((_e508 - 0.14f) * 1.2f), ((_e513 - (floor((_e513 / _e514)) * _e514)) - (0.5f * _e519)));
let _e524 = d_4[2u];
let _e525 = rhStep;
let _e527 = rhStep;
let _e530 = d_4[2u];
d_4[2u] = (_e530 - clamp(_e524, (-0.2f * _e525), (0.2f * _e527)));
let _e532 = d_4;
return _e532;
}
fn rhSeatD_f(q_13: ptr<function, vec3<f32>>) -> f32 {
var param_200: vec3<f32>;
let _e494 = (*q_13);
param_200 = _e494;
let _e495 = rhSeat_f((&param_200));
return (0.83f * (length(_e495) - 0.2f));
}
fn rhRib_f(q_14: ptr<function, vec3<f32>>) -> f32 {
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
let _e499 = (*q_14);
param_201 = _e499.xy;
let _e501 = rhCurve_f((&param_201), (&param_202), (&param_203));
let _e502 = param_203;
let _e504 = (*q_14)[2u];
let _e506 = rhStep;
let _e508 = ((_e504 - 0.95f) + (0.5f * _e506));
let _e509 = rhStep;
let _e514 = rhStep;
let _e522 = rhR;
let _e527 = rhR;
param_204 = 0.1f;
param_205 = 0f;
param_206 = abs((fract(((_e502 * 6f) + 0.5f)) - 0.5f));
let _e531 = rhOff_f((&param_204), (&param_205), (&param_206));
return (length(vec2<f32>((_e501 + (0.8f * _e522)), ((_e508 - (floor((_e508 / _e509)) * _e509)) - (0.5f * _e514)))) - ((_e527 * (1.18f - (0.5f * _e502))) * (1f - (0.07f * _e531))));
}
fn rhInside_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd_1: vec3<f32>;
var param_207: f32;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: f32;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: f32;
var q_15: vec3<f32>;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var q_16: vec3<f32>;
var n_3: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec3<f32>;
var param_232: f32;
var param_233: vec2<f32>;
var g_2: vec2<f32>;
var param_234: f32;
var f_2: vec2<f32>;
var param_235: vec2<f32>;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: vec3<f32>;
var param_263: vec3<f32>;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec3<f32>;
var param_270: vec3<f32>;
var param_271: f32;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: f32;
var param_278: vec3<f32>;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: vec3<f32>;
var w_3: vec2<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var hq: vec2<f32>;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: f32;
var param_302: f32;
var r_3: vec2<f32>;
var param_303: vec2<f32>;
var phi_6717_: f32;
var phi_6718_: f32;
var phi_6722_: f32;
var phi_6733_: f32;
var phi_6729_: f32;
var phi_6721_: f32;
var phi_6720_: i32;
var phi_2268_: bool;
var phi_6724_: f32;
var phi_6896_: f32;
var phi_6740_: bool;
var phi_6745_: f32;
var phi_2361_: bool;
var phi_2367_: bool;
var phi_6748_: f32;
var phi_6749_: f32;
var phi_6766_: f32;
var phi_6809_: vec3<f32>;
var phi_6776_: vec3<f32>;
var phi_6843_: f32;
var phi_6801_: f32;
var phi_6792_: f32;
var phi_6783_: vec3<f32>;
var phi_6777_: vec3<f32>;
var phi_6840_: f32;
var phi_6825_: f32;
var phi_6808_: vec3<f32>;
var phi_6799_: f32;
var phi_6790_: f32;
var phi_6780_: vec3<f32>;
var phi_6775_: vec3<f32>;
var phi_6839_: f32;
var phi_6824_: f32;
var phi_6807_: vec3<f32>;
var phi_6798_: f32;
var phi_6789_: f32;
var phi_6779_: vec3<f32>;
var phi_6774_: vec3<f32>;
var phi_6834_: f32;
var phi_6823_: f32;
var phi_6802_: vec3<f32>;
var phi_6797_: f32;
var phi_6788_: f32;
var phi_6778_: vec3<f32>;
var phi_6773_: vec3<f32>;
var phi_3038_: bool;
var phi_6828_: vec3<f32>;
var phi_6848_: vec3<f32>;
var phi_6847_: vec3<f32>;
var phi_6850_: vec3<f32>;
var local_15: f32;
var phi_6884_: vec3<f32>;
var phi_6886_: f32;
var phi_6885_: i32;
var local_16: f32;
var phi_3420_: bool;
var phi_3426_: bool;
var phi_3433_: bool;
var phi_3463_: bool;
var phi_6892_: f32;
var phi_6895_: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
let _e602 = given.uRes[0u];
let _e605 = given.uRes[1u];
let _e607 = smoothstep(0.5f, 1.5f, (_e602 / _e605));
let _e610 = given.uOwn[5i];
let _e612 = (0.86f * mix(0.8f, 1f, _e607));
let _e613 = rhPhr;
let _e616 = rhNight;
let _e620 = given.uHits;
let _e622 = (((0.35f + (0.4f * _e613)) + (0.9f * _e616)) + (1.2f * _e620));
let _e629 = given.uTravel;
let _e634 = vec3<f32>((-0.42f * _e607), (1.32f + (select(0.85f, 1f, (_e610 > 0f)) * _e610)), ((0.5f * sin((_e629 * 0.03f))) - 0.1f));
ro = _e634;
let _e636 = (*p_6)[0u];
let _e640 = (*p_6)[1u];
rd_1 = normalize(vec3<f32>((_e636 + (0.17f * _e607)), ((_e640 + 0.06f) - (0.2f * _e610)), _e612));
let _e648 = given.uOwn[7i];
if (_e648 < 0f) {
param_207 = (0.82f * _e648);
let _e651 = rot_f((&param_207));
let _e652 = rd_1;
let _e654 = (_e652.yz * _e651);
rd_1[1u] = _e654.x;
rd_1[2u] = _e654.y;
let _e659 = rd_1[2u];
rd_1[2u] = max(_e659, 0.02f);
let _e661 = rd_1;
rd_1 = normalize(_e661);
}
rhPx = (1f / (_e612 * _e605));
rhFar = 10.2f;
let _e665 = rhFar;
let _e667 = rhStep;
rhN = (((_e665 - 0.95f) / _e667) + 0.2f);
rhSun = vec3<f32>(-0.18863727f, 0.27352405f, 0.9431864f);
let _e670 = rhFar;
let _e672 = ro[2u];
let _e675 = rd_1[2u];
let _e676 = ((_e670 - _e672) / _e675);
let _e678 = rd_1[1u];
if (_e678 < -0.001f) {
let _e681 = ro[1u];
let _e683 = rd_1[1u];
phi_6717_ = (-(_e681) / _e683);
} else {
phi_6717_ = 1000f;
}
let _e686 = phi_6717_;
param_208 = _e634;
let _e688 = rd_1;
param_209 = _e688;
param_210 = 1f;
let _e689 = rhVault_f((&param_208), (&param_209), (&param_210));
let _e691 = min(min(_e686, _e676), _e689.y);
let _e692 = rd_1;
let _e693 = _e692.xy;
let _e695 = max(dot(_e693, _e693), 0.00001f);
let _e696 = rhR;
let _e698 = rhW;
param_211 = _e634;
param_212 = _e692;
param_213 = (1f - ((1.85f * _e696) / _e698));
let _e701 = rhVault_f((&param_211), (&param_212), (&param_213));
let _e703 = max(_e701.y, 0.05f);
let _e704 = _e634.xy;
let _e706 = rd_1[0u];
let _e709 = ro[0u];
if (((_e706 * 10f) + _e709) > 0f) {
let _e712 = rhW;
phi_6718_ = (0.74f * _e712);
} else {
let _e714 = rhW;
phi_6718_ = (-0.74f * _e714);
}
let _e717 = phi_6718_;
let _e719 = (_e704 - vec2<f32>(_e717, 0.13f));
let _e720 = rd_1;
let _e722 = dot(_e719, _e720.xy);
let _e727 = ((_e722 * _e722) - (_e695 * (dot(_e719, _e719) - 0.06f)));
phi_6722_ = _e703;
if ((_e727 > 0f) && (_e722 < 0f)) {
phi_6722_ = min(_e703, max(((-(_e722) - sqrt(_e727)) / _e695), 0.05f));
}
let _e738 = phi_6722_;
phi_6733_ = 1000f;
phi_6729_ = 1000f;
phi_6721_ = _e738;
phi_6720_ = 0i;
loop {
let _e740 = phi_6733_;
let _e742 = phi_6729_;
let _e744 = phi_6721_;
let _e746 = phi_6720_;
local_20 = _e744;
local_15 = _e740;
phi_6740_ = false;
if (_e746 < 28i) {
if (_e744 > _e691) {
phi_6740_ = false;
break;
}
let _e749 = rd_1;
let _e751 = (_e634 + (_e749 * _e744));
q_15 = _e751;
param_214 = _e751;
let _e752 = rhRib_f((&param_214));
let _e754 = q_15[1u];
let _e755 = (_e754 < 0.4f);
phi_2268_ = _e755;
if _e755 {
let _e758 = given.uOwn[6i];
phi_2268_ = (_e758 <= 0f);
}
let _e761 = phi_2268_;
phi_6724_ = _e752;
if _e761 {
param_215 = _e751;
let _e762 = rhSeatD_f((&param_215));
phi_6724_ = min(_e752, _e762);
}
let _e765 = phi_6724_;
let _e766 = rhPx;
let _e768 = (_e765 / (_e744 * _e766));
local_18 = _e768;
if (_e768 < 0.6f) {
phi_6740_ = true;
break;
}
phi_6896_ = _e740;
if (_e768 > _e742) {
phi_6896_ = min(_e740, _e742);
}
let _e773 = phi_6896_;
local_17 = _e773;
local_19 = (_e744 + (_e765 * 0.92f));
continue;
} else {
break;
}
continuing {
let _e1656 = local_17;
phi_6733_ = _e1656;
let _e1659 = local_18;
phi_6729_ = _e1659;
let _e1662 = local_19;
phi_6721_ = _e1662;
phi_6720_ = (_e746 + 1i);
}
}
let _e778 = phi_6740_;
let _e779 = !(_e778);
let _e1670 = local_20;
phi_6745_ = _e1670;
if _e779 {
phi_6745_ = _e691;
}
let _e781 = phi_6745_;
let _e782 = rd_1;
let _e784 = (_e634 + (_e782 * _e781));
q_16 = _e784;
let _e785 = rhReed;
let _e786 = _e784.xy;
param_216 = _e786;
let _e787 = rhCurve_f((&param_216), (&param_217), (&param_218));
let _e788 = param_217;
n_3 = _e788;
let _e789 = param_218;
let _e791 = q_16[2u];
let _e793 = rhStep;
let _e794 = ((_e791 - 0.95f) / _e793);
let _e796 = floor((_e794 + 0.5f));
let _e798 = q_16[0u];
let _e800 = select(3f, 17f, (_e798 < 0f));
let _e801 = rhPx;
let _e802 = (_e781 * _e801);
phi_2361_ = _e778;
if _e778 {
let _e804 = q_16[1u];
phi_2361_ = (_e804 < 0.4f);
}
let _e807 = phi_2361_;
phi_2367_ = _e807;
if _e807 {
let _e810 = given.uOwn[6i];
phi_2367_ = (_e810 <= 0f);
}
let _e813 = phi_2367_;
if _e813 {
param_219 = _e784;
let _e814 = rhSeatD_f((&param_219));
param_220 = _e784;
let _e815 = rhRib_f((&param_220));
phi_6748_ = (_e814 - _e815);
} else {
phi_6748_ = 1f;
}
let _e818 = phi_6748_;
let _e820 = rhN;
let _e822 = q_16[0u];
if (_e822 < 0f) {
phi_6749_ = (0.5f * _e789);
} else {
phi_6749_ = (1f - (0.5f * _e789));
}
let _e828 = phi_6749_;
param_221 = ((_e796 + 0.5f) / _e820);
param_222 = _e828;
let _e829 = rhSounds_f((&param_221), (&param_222), (&param_223));
let _e830 = param_223;
let _e832 = rhStep;
let _e833 = ((_e794 - _e796) * _e832);
if (_e778 && (_e818 > 0f)) {
let _e836 = rhR;
let _e838 = (_e787 + (0.8f * _e836));
let _e840 = atan2(_e833, (_e838 + 0.0001f));
let _e845 = abs((fract(((_e789 * 6f) + 0.5f)) - 0.5f));
let _e846 = rhR;
param_224 = (_e802 / _e846);
let _e848 = rhSq_f((&param_224));
let _e851 = (1f / (1f + (_e848 * 300f)));
let _e854 = (1f / (1f + (_e848 * 3000f)));
let _e858 = (_e789 * 9f);
param_225 = vec2<f32>(((_e840 * 4f) + (_e796 * 9f)), (_e858 + _e800));
let _e861 = noise_f((&param_225));
param_226 = vec2<f32>((((_e840 * 18f) + (0.6f * _e861)) + _e800), (_e858 + (_e796 * 5f)));
let _e869 = noise_f((&param_226));
param_227 = vec2<f32>(((_e840 * 55f) + _e861), (((_e789 * 13f) + (_e796 * 3f)) + _e800));
let _e877 = noise_f((&param_227));
let _e880 = (_e869 - 0.5f);
let _e884 = (_e877 - 0.5f);
let _e887 = ((((_e861 - 0.5f) * 0.35f) + ((_e880 * 0.8f) * _e851)) + ((_e884 * 1.3f) * _e854));
let _e888 = (_e788 * _e838);
let _e893 = normalize((vec3<f32>(_e888.x, _e888.y, _e833) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e895 = n_3[1u];
let _e898 = n_3[0u];
let _e911 = rhReed;
param_228 = 0.075f;
param_229 = 0.05f;
param_230 = _e845;
let _e921 = rhOff_f((&param_228), (&param_229), (&param_230));
let _e925 = rhR;
let _e930 = q_16[1u];
phi_6834_ = 0f;
phi_6823_ = _e802;
phi_6802_ = vec3<f32>(0f, 0f, 0f);
phi_6797_ = (_e830 * (0.9f + (0.8f * _e887)));
phi_6788_ = (0.35f + ((0.65f * smoothstep(-1.1f, 0.4f, (-(_e838) / _e925))) * smoothstep(-0.1f, 0.5f, _e930)));
phi_6778_ = normalize((_e893 + ((cross(vec3<f32>(-(_e895), _e898, 0f), _e893) * ((_e880 * _e851) + (_e884 * _e854))) * 0.9f)));
phi_6773_ = mix((_e785 * (0.75f + (1.1f * _e887))), ((_e911 * vec3<f32>(0.45f, 0.38f, 0.31f)) * (0.8f + ((0.3f * sin(((_e845 * 260f) + (_e840 * 2f)))) * _e851))), vec3(_e921));
} else {
if _e778 {
param_231 = _e784;
let _e937 = rhSeat_f((&param_231));
let _e940 = q_16[2u];
let _e942 = rhStep;
param_232 = ((floor(((_e940 - 0.95f) / _e942)) * 3f) + _e800);
let _e947 = hash11_f((&param_232));
param_233 = (_e784.zx * 9f);
let _e953 = noise_f((&param_233));
let _e958 = q_16[1u];
phi_6839_ = 0f;
phi_6824_ = _e802;
phi_6807_ = vec3<f32>(0f, 0f, 0f);
phi_6798_ = 0f;
phi_6789_ = smoothstep(-0.06f, 0.2f, _e958);
phi_6779_ = normalize((_e937 + vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
phi_6774_ = (mix(vec3<f32>(0.36f, 0.06f, 0.035f), vec3<f32>(0.4f, 0.29f, 0.16f), vec3(step(0.5f, _e947))) * (0.85f + (0.3f * _e953)));
} else {
if (_e691 == _e686) {
let _e961 = rd_1[1u];
let _e964 = (_e802 / max(-(_e961), 0.04f));
param_234 = 0.785f;
let _e965 = rot_f((&param_234));
let _e966 = _e784.xz;
let _e968 = ((_e965 * _e966) * 15f);
g_2 = _e968;
f_2 = abs((fract(_e968) - vec2<f32>(0.5f, 0.5f)));
let _e975 = (1f / (1f + ((_e964 * _e964) * 600f)));
param_235 = (_e966 * vec2<f32>(1.4f, 0.9f));
let _e977 = noise_f((&param_235));
let _e981 = g_2[0u];
let _e984 = g_2[1u];
let _e986 = (floor(_e981) + floor(_e984));
if ((_e986 - (floor((_e986 / 2f)) * 2f)) > 0.5f) {
let _e993 = f_2[1u];
phi_6766_ = _e993;
} else {
let _e995 = f_2[0u];
phi_6766_ = _e995;
}
let _e997 = phi_6766_;
param_236 = 0.6f;
param_237 = 0.3f;
param_238 = _e997;
let _e998 = rhOff_f((&param_236), (&param_237), (&param_238));
let _e1002 = q_16[0u];
let _e1004 = rhW;
let _e1007 = rhW;
let _e1010 = q_16[2u];
let _e1012 = q_16[0u];
let _e1015 = ((_e1010 * 0.5263158f) + select(0f, 0.3f, (_e1012 > 0f)));
let _e1016 = floor(_e1015);
let _e1017 = (_e1015 - _e1016);
param_239 = (_e1016 + _e800);
let _e1023 = hash11_f((&param_239));
let _e1027 = abs(((abs(_e1002) - (0.52f * _e1004)) / (0.2f * _e1007)));
param_240 = 0.34f;
param_241 = 0.28f;
param_242 = (abs((_e1027 - 0.45f)) + (abs((fract((_e1017 * 7f)) - 0.5f)) * 0.9f));
let _e1032 = rhOff_f((&param_240), (&param_241), (&param_242));
param_243 = 1f;
param_244 = 0.98f;
param_245 = _e1017;
let _e1037 = rhOff_f((&param_243), (&param_244), (&param_245));
let _e1040 = (_e964 * 2f);
param_246 = (1f + _e1040);
param_247 = (1f - _e1040);
param_248 = _e1027;
let _e1043 = rhOff_f((&param_246), (&param_247), (&param_248));
let _e1047 = length((_e966 - vec2<f32>(1f, 3.1f)));
param_249 = 0.36f;
param_250 = 0.33f;
param_251 = _e1047;
let _e1048 = rhOff_f((&param_249), (&param_250), (&param_251));
param_252 = (0.47f + _e964);
param_253 = (0.46f - _e964);
param_254 = _e1047;
let _e1053 = rhOff_f((&param_252), (&param_253), (&param_254));
let _e1055 = mix(mix((_e785 * ((0.85f + (0.35f * _e977)) * mix(1f, _e998, _e975))), (mix(select(vec3<f32>(0.04f, 0.06f, 0.12f), vec3<f32>(0.3f, 0.045f, 0.03f), vec3((_e1023 > 0.5f))), vec3<f32>(0.5f, 0.3f, 0.1f), vec3(mix(0.35f, _e1032, _e975))) * (smoothstep(0f, 0.02f, _e1017) * _e1037)), vec3(_e1043)), mix(vec3<f32>(0.3f, 0.2f, 0.12f), vec3<f32>(0.1f, 0.1f, 0.1f), vec3(_e1048)), vec3(_e1053));
param_255 = 0.3f;
param_256 = 0.05f;
param_257 = _e1047;
let _e1057 = rhOff_f((&param_255), (&param_256), (&param_257));
param_258 = (_e966 * 26f);
let _e1060 = noise_f((&param_258));
let _e1062 = given.uTime;
let _e1070 = (((vec3<f32>(1f, 0.25f, 0.04f) * _e622) * _e1057) * smoothstep(0.35f, 0.8f, (_e1060 + (0.2f * sin(((_e1062 * 0.6f) + (9f * _e1047)))))));
let _e1071 = rhW;
let _e1073 = rhW;
let _e1075 = q_16[0u];
param_259 = (0.85f * _e1071);
param_260 = (0.6f * _e1073);
param_261 = abs(_e1075);
let _e1077 = rhOff_f((&param_259), (&param_260), (&param_261));
let _e1082 = given.uOwn[6i];
phi_6809_ = _e1070;
phi_6776_ = _e1055;
if (_e1082 > 0f) {
let _e1084 = max(_e1082, 0f);
param_262 = _e784;
let _e1088 = rd_1;
param_263 = _e1088;
let _e1089 = rhMirror_f((&param_262), (&param_263));
phi_6809_ = mix(_e1070, _e1089, vec3(_e1084));
phi_6776_ = (_e1055 * (1f - (0.92f * _e1084)));
}
let _e1093 = phi_6809_;
let _e1095 = phi_6776_;
phi_6840_ = 0f;
phi_6825_ = _e964;
phi_6808_ = _e1093;
phi_6799_ = 0f;
phi_6790_ = (0.2f + (0.6f * _e1077));
phi_6780_ = vec3<f32>(0f, 1f, 0f);
phi_6775_ = _e1095;
} else {
if (_e691 == _e676) {
phi_6843_ = 0f;
phi_6801_ = 0f;
phi_6792_ = 1f;
phi_6783_ = vec3<f32>(0f, 0f, -1f);
phi_6777_ = (_e785 * 0.7f);
} else {
let _e1100 = (fract((_e789 * 14f)) - 0.5f);
let _e1101 = (_e802 * 3.5f);
let _e1104 = (1f + ((_e1101 * _e1101) * 9f));
let _e1105 = (1f / _e1104);
let _e1108 = q_16[2u];
param_264 = vec2<f32>(((_e789 * 84f) + _e800), (_e1108 * 0.8f));
let _e1111 = noise_f((&param_264));
let _e1114 = q_16[2u];
param_265 = vec2<f32>(((_e789 * 294f) + _e800), (_e1114 * 1.5f));
let _e1117 = noise_f((&param_265));
let _e1123 = ((((_e1111 - 0.5f) * 0.6f) + ((_e1117 - 0.5f) * _e1105)) * _e1105);
let _e1124 = -(_e788);
let _e1129 = n_3[1u];
let _e1132 = n_3[0u];
let _e1134 = q_16[0u];
let _e1146 = abs(_e1100);
param_266 = 0.5f;
param_267 = 0.3f;
param_268 = _e1146;
let _e1147 = rhOff_f((&param_266), (&param_267), (&param_268));
let _e1152 = rhR;
let _e1154 = rhR;
let _e1162 = q_16[1u];
phi_6843_ = _e1146;
phi_6801_ = (_e830 * (0.7f + (0.4f * _e1123)));
phi_6792_ = ((0.75f * (0.2f + (0.8f * smoothstep((_e1152 * 0.5f), (_e1154 * 2.6f), abs(_e833))))) * smoothstep(-0.2f, 0.9f, _e1162));
phi_6783_ = normalize((vec3<f32>(_e1124.x, _e1124.y, 0f) + ((((vec3<f32>(-(_e1129), _e1132, 0f) * select(1f, -1f, (_e1134 < 0f))) * _e1100) * 2.4f) * _e1105)));
phi_6777_ = (_e785 * ((vec3<f32>(0.78f, 0.7f, 0.62f) * (0.8f + (0.8f * _e1123))) * mix(1f, _e1147, (0.9f / _e1104))));
}
let _e1169 = phi_6843_;
let _e1171 = phi_6801_;
let _e1173 = phi_6792_;
let _e1175 = phi_6783_;
let _e1177 = phi_6777_;
phi_6840_ = _e1169;
phi_6825_ = _e802;
phi_6808_ = vec3<f32>(0f, 0f, 0f);
phi_6799_ = _e1171;
phi_6790_ = _e1173;
phi_6780_ = _e1175;
phi_6775_ = _e1177;
}
let _e1179 = phi_6840_;
let _e1181 = phi_6825_;
let _e1183 = phi_6808_;
let _e1185 = phi_6799_;
let _e1187 = phi_6790_;
let _e1189 = phi_6780_;
let _e1191 = phi_6775_;
phi_6839_ = _e1179;
phi_6824_ = _e1181;
phi_6807_ = _e1183;
phi_6798_ = _e1185;
phi_6789_ = _e1187;
phi_6779_ = _e1189;
phi_6774_ = _e1191;
}
let _e1193 = phi_6839_;
let _e1195 = phi_6824_;
let _e1197 = phi_6807_;
let _e1199 = phi_6798_;
let _e1201 = phi_6789_;
let _e1203 = phi_6779_;
let _e1205 = phi_6774_;
phi_6834_ = _e1193;
phi_6823_ = _e1195;
phi_6802_ = _e1197;
phi_6797_ = _e1199;
phi_6788_ = _e1201;
phi_6778_ = _e1203;
phi_6773_ = _e1205;
}
let _e1207 = phi_6834_;
let _e1209 = phi_6823_;
let _e1211 = phi_6802_;
let _e1213 = phi_6797_;
let _e1215 = phi_6788_;
let _e1217 = phi_6778_;
let _e1219 = phi_6773_;
param_269 = _e784;
param_270 = _e1217;
param_271 = _e1215;
let _e1220 = rhLight_f((&param_269), (&param_270), (&param_271));
let _e1224 = rhGain;
let _e1228 = ((_e1219 * (_e1220 + ((((_e829 * _e1213) * _e1213) * 0.45f) * _e1224))) + _e1211);
let _e1231 = given.uOwn[6i];
let _e1232 = (_e1231 != 0f);
phi_3038_ = _e1232;
if !(_e1232) {
phi_3038_ = (_e648 != 0f);
}
let _e1236 = phi_3038_;
phi_6828_ = _e1228;
if _e1236 {
let _e1237 = rhLamp;
let _e1241 = q_16[2u];
param_272 = (((_e1241 - 1f) - (8f * (1f - _e620))) * 1.2f);
let _e1247 = rhSq_f((&param_272));
phi_6828_ = (_e1228 + ((((_e1219 * _e1237) * _e620) * 0.9f) * exp(-(_e1247))));
}
let _e1253 = phi_6828_;
phi_6847_ = _e1253;
if (_e779 && (_e691 == _e676)) {
param_273 = _e786;
param_274 = (1.2f * _e1209);
let _e1257 = rhLattice_f((&param_273), (&param_274), (&param_275));
let _e1258 = param_275;
let _e1259 = rhDay;
let _e1261 = q_16[1u];
let _e1266 = rhDrone;
let _e1272 = given.uKeys;
let _e1274 = rhGain;
param_276 = _e786;
param_277 = 0.02f;
let _e1278 = rhPasser_f((&param_276), (&param_277));
let _e1283 = mix(_e1253, ((((_e1259 * (1.6f + (0.6f * smoothstep(0.5f, 2.5f, _e1261)))) * (0.75f + (0.6f * _e1266))) * (1f + (((1.6f * _e1258) * _e1272) * _e1274))) * (0.12f + (0.88f * _e1278))), vec3(_e1257));
phi_6848_ = _e1283;
if (_e648 > 0f) {
let _e1285 = rd_1;
param_278 = _e1285;
let _e1286 = rhOutOf_f((&param_278));
param_279 = _e786;
param_280 = 0.02f;
let _e1287 = rhPasser_f((&param_279), (&param_280));
phi_6848_ = mix(_e1283, (_e1286 * (0.12f + (0.88f * _e1287))), vec3((_e1257 * max(_e648, 0f))));
}
let _e1296 = phi_6848_;
phi_6847_ = _e1296;
}
let _e1298 = phi_6847_;
phi_6850_ = _e1298;
if (((_e1231 < 0f) && _e779) && (_e1207 > 0f)) {
let _e1304 = min((_e1209 * 3.5f), 0.3f);
let _e1305 = rd_1;
param_281 = _e1305;
let _e1306 = rhOutOf_f((&param_281));
phi_6850_ = mix(_e1298, _e1306, vec3((-(min(_e1231, 0f)) * smoothstep((0.13f - _e1304), (0.15f + _e1304), _e1207))));
}
let _e1316 = phi_6850_;
phi_6884_ = _e1316;
if _e779 {
let _e1317 = rhReed;
let _e1318 = rhLamp;
let _e1323 = local_15;
phi_6884_ = mix(_e1316, (_e1317 * (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e1318 * 0.1f))), vec3((0.6f * clamp((1.6f - _e1323), 0f, 1f))));
}
let _e1330 = phi_6884_;
let _e1331 = rd_1;
let _e1332 = _e1331.xy;
let _e1333 = rd_1[2u];
let _e1337 = rhFar;
let _e1338 = ro[2u];
let _e1342 = ((_e1332 / vec2(_e1333)) - ((vec2<f32>(0f, 1.4f) - _e704) / vec2((_e1337 - _e1338))));
let _e1343 = rhSun;
let _e1346 = rhSun[2u];
let _e1349 = rhFar;
let _e1350 = ro[2u];
let _e1356 = dot(_e1342, _e1342);
let _e1359 = exp((_e1356 * -14f));
let _e1362 = given.uOwn[4i];
let _e1363 = max(_e1362, 0f);
let _e1366 = (1f + (0.8f * min(_e1362, 0f)));
let _e1368 = clamp((_e781 / _e676), 0f, 1f);
let _e1369 = rhDay;
let _e1377 = given.uSpace;
phi_6886_ = 0f;
phi_6885_ = 0i;
loop {
let _e1390 = phi_6886_;
let _e1392 = phi_6885_;
local_16 = _e1390;
if (_e1392 < 5i) {
let _e1397 = (((f32(_e1392) + 0.5f) * 0.2f) * _e1368);
w_3 = mix((_e704 + ((_e1343.xy / vec2(_e1346)) * (_e1349 - _e1350))), (_e704 + (_e1332 * _e676)), vec2(_e1397));
let _e1401 = w_3[0u];
let _e1403 = rhW;
let _e1406 = w_3[1u];
let _e1412 = w_3[0u];
let _e1413 = rhW;
param_282 = (((_e1412 / _e1413) * 0.5f) + 0.5f);
let _e1417 = band_f((&param_282));
let _e1418 = rhGain;
let _e1423 = w_3[1u];
let _e1426 = rhH;
let _e1428 = rhH;
let _e1430 = w_3[1u];
let _e1431 = w_3[0u];
let _e1433 = w_3[0u];
param_283 = (_e1426 * 0.9f);
param_284 = (_e1428 * 0.55f);
param_285 = (_e1430 + ((0.12f * _e1431) * _e1433));
let _e1436 = rhOff_f((&param_283), (&param_284), (&param_285));
let _e1438 = rhW;
let _e1440 = rhW;
let _e1442 = w_3[0u];
param_286 = (_e1438 * 0.95f);
param_287 = (_e1440 * 0.75f);
param_288 = abs(_e1442);
let _e1444 = rhOff_f((&param_286), (&param_287), (&param_288));
local_21 = (_e1390 + ((((((0.5f + (0.4f * cos((((_e1401 * 14f) / _e1403) + (2f * _e1406))))) * (0.6f + clamp((_e1417 * _e1418), 0f, 1f))) * smoothstep(0.1f, 0.5f, _e1423)) * _e1436) * _e1444) * (0.3f + (0.7f * _e1397))));
continue;
} else {
break;
}
continuing {
let _e1713 = local_21;
phi_6886_ = _e1713;
phi_6885_ = (_e1392 + 1i);
}
}
let _e1451 = rhBeam;
let _e1453 = local_16;
let _e1462 = given.uCue;
let _e1467 = (mix(_e1330, (_e1369 * ((0.04f + (0.55f * _e1359)) + (0.08f * _e1363))), vec3((((1f - exp((-(_e781) * ((0.02f + (0.03f * _e1377)) + (0.09f * _e1363))))) * 0.8f) * _e1366))) + (((((_e1451 * _e1453) * vec3<f32>(0.2f, 0.2f, 0.2f)) * _e1368) * (((0.02f + (0.02f * _e1377)) + (0.07f * _e1363)) + (0.04f * _e1462))) * _e1366));
let _e1468 = ro[2u];
let _e1470 = rd_1[2u];
let _e1471 = ((3.1f - _e1468) / _e1470);
let _e1472 = rhPx;
let _e1474 = rd_1;
let _e1477 = (_e634 + (_e1474 * _e1471)).xy;
let _e1478 = (_e1477 - vec2<f32>(1f, 0f));
hq = _e1478;
let _e1480 = (_e1471 < (_e781 + 0.4f));
phi_3420_ = _e1480;
if _e1480 {
let _e1482 = hq[0u];
phi_3420_ = (abs(_e1482) < 1.2f);
}
let _e1486 = phi_3420_;
phi_3426_ = _e1486;
if _e1486 {
phi_3426_ = (_e1231 < 0.5f);
}
let _e1489 = phi_3426_;
phi_3433_ = _e1489;
if _e1489 {
phi_3433_ = (_e648 > -0.4f);
}
let _e1492 = phi_3433_;
phi_6895_ = _e1467;
if _e1492 {
let _e1495 = (_e1478 * vec2<f32>(1f, 1.4f));
let _e1496 = dot(_e1495, _e1495);
let _e1503 = hq[1u];
let _e1504 = (_e1503 > -0.05f);
phi_3463_ = _e1504;
if _e1504 {
let _e1505 = hq[1u];
phi_3463_ = (_e1505 < 0.6f);
}
let _e1508 = phi_3463_;
if _e1508 {
param_289 = (_e1477 - vec2<f32>(0.84000003f, 0.02f));
let _e1510 = rhPot_f((&param_289));
param_290 = ((_e1477 - vec2<f32>(1.07f, 0f)) * 1.3f);
let _e1513 = rhPot_f((&param_290));
param_291 = ((_e1477 - vec2<f32>(1.27f, 0.02f)) * 1.6f);
let _e1517 = rhPot_f((&param_291));
phi_6892_ = min(min(_e1510, _e1513), _e1517);
} else {
phi_6892_ = 1f;
}
let _e1520 = phi_6892_;
let _e1521 = rhDay;
param_292 = 0.014f;
param_293 = 0f;
param_294 = -(_e1520);
let _e1524 = rhOff_f((&param_292), (&param_293), (&param_294));
let _e1527 = hq[0u];
let _e1530 = hq[1u];
param_295 = 0.2f;
param_296 = 0f;
let _e1537 = hq[1u];
param_297 = _e1537;
let _e1538 = rhOff_f((&param_295), (&param_296), (&param_297));
param_298 = (_e1471 * _e1472);
param_299 = _e1520;
let _e1541 = rhIn_f((&param_298), (&param_299));
let _e1544 = hq[1u];
let _e1546 = max((_e1544 - 0.2f), 0f);
let _e1549 = given.uTime;
let _e1561 = (_e1546 * ((0.07f * sin(((_e1546 * 4f) - (_e1549 * 0.5f)))) + (0.12f * sin((((_e1546 * 1.7f) - (_e1549 * 0.21f)) + 1f)))));
let _e1563 = (0.012f + (0.035f * _e1546));
let _e1564 = rhDay;
let _e1568 = given.uKind[3i];
param_300 = _e1568;
let _e1569 = rhInk_f((&param_300));
let _e1572 = hq[0u];
param_301 = (((_e1572 + 0.02f) - _e1561) / _e1563);
let _e1576 = rhSq_f((&param_301));
let _e1579 = hq[0u];
param_302 = (((_e1579 - 0.02f) - (0.5f * _e1561)) / (1.7f * _e1563));
let _e1585 = rhSq_f((&param_302));
let _e1591 = hq[1u];
let _e1598 = rhPhr;
phi_6895_ = (mix((_e1467 + (((vec3<f32>(1f, 0.32f, 0.07f) * _e622) * 0.35f) * exp((_e1496 * -7f)))), ((vec3<f32>(0.012f, 0.01f, 0.008f) + (((_e1521 * 0.3f) * _e1524) * clamp(((0.4f - (4f * _e1527)) + _e1530), 0f, 1f))) + (((vec3<f32>(1f, 0.35f, 0.08f) * _e622) * 0.12f) * _e1538)), vec3(_e1541)) + ((((((_e1564 * 0.5f) + (_e1569 * 0.3f)) * (exp(-(_e1576)) + (0.5f * exp(-(_e1585))))) * smoothstep(0.18f, 0.3f, _e1591)) / vec3((1f + (2.2f * _e1546)))) * (0.14f + (0.5f * _e1598))));
}
let _e1604 = phi_6895_;
let _e1605 = (*p_6);
let _e1608 = given.uTime;
let _e1616 = ((_e1605 * 19f) + vec2<f32>((0.6f * sin((_e1608 * 0.09f))), (0.5f * cos((_e1608 * 0.07f)))));
param_303 = floor(_e1616);
let _e1618 = hash22_f((&param_303));
r_3 = _e1618;
let _e1624 = r_3[0u];
let _e1628 = (((fract(_e1616) - vec2<f32>(0.2f, 0.2f)) - (_e1618 * 0.6f)) / vec2((0.04f + (0.04f * _e1624))));
let _e1629 = rhDay;
let _e1634 = rhTex;
let _e1637 = r_3[0u];
let _e1640 = r_3[1u];
return (_e1604 + ((((_e1629 * exp(-(dot(_e1628, _e1628)))) * smoothstep(0f, 0.25f, ((0.1f + (0.8f * _e1634)) - fract(((_e1637 * 7.7f) + (_e1640 * 3.1f)))))) * 0.35f) * (0.15f + _e1359)));
}
fn rhHour_f(day: ptr<function, vec3<f32>>, eve: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e495 = (*day);
let _e496 = (*eve);
let _e497 = rhEve;
let _e500 = (*night);
let _e501 = rhNight;
return mix(mix(_e495, _e496, vec3(_e497)), _e500, vec3(_e501));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_304: f32;
var param_305: vec3<f32>;
var param_306: vec3<f32>;
var param_307: vec3<f32>;
var param_308: vec3<f32>;
var param_309: vec3<f32>;
var param_310: vec3<f32>;
var param_311: vec3<f32>;
var param_312: vec3<f32>;
var param_313: vec3<f32>;
var param_314: vec3<f32>;
var param_315: vec3<f32>;
var param_316: vec3<f32>;
var param_317: vec3<f32>;
var param_318: vec3<f32>;
var param_319: vec3<f32>;
var param_320: vec2<f32>;
var param_321: vec2<f32>;
var param_322: vec3<f32>;
var phi_7109_: vec3<f32>;
let _e513 = given.uEnergy;
rhGain = (0.35f + (1.4f * _e513));
let _e517 = given.uDrone;
let _e518 = rhGain;
rhDrone = clamp((_e517 * _e518), 0f, 1f);
let _e522 = given.uPad;
let _e523 = rhGain;
rhPad = clamp((_e522 * _e523), 0f, 1f);
let _e527 = given.uTexture;
let _e528 = rhGain;
rhTex = clamp((_e527 * _e528), 0f, 1f);
let _e532 = given.uPhrase;
let _e533 = rhGain;
rhPhr = clamp((_e532 * _e533), 0f, 1f);
let _e538 = given.uOwn[0i];
rhEve = max(_e538, 0f);
rhNight = max(-(_e538), 0f);
let _e544 = given.uOwn[2i];
rhW = (2.3f - (0.35f * _e544));
rhH = (3.35f + (0.8f * _e544));
rhPeak = ((0.04f + (0.04f * _e544)) + (0.5f * max(_e544, 0f)));
let _e554 = rhH;
let _e555 = rhPeak;
let _e556 = rhW;
let _e557 = rhPeak;
param_304 = (_e555 / (_e556 + _e557));
let _e560 = rhSq_f((&param_304));
rhTall = (_e554 / sqrt((1f - _e560)));
let _e566 = given.uOwn[3i];
rhStep = (1.4f - (0.4f * _e566));
rhR = (0.23f - (0.07f * _e566));
let _e573 = given.uOwn[1i];
let _e575 = vec3((_e573 < 0f));
let _e578 = vec3(abs(_e573));
rhReed = mix(vec3<f32>(0.66f, 0.42f, 0.17f), select(vec3<f32>(0.45f, 0.44f, 0.42f), vec3<f32>(0.34f, 0.42f, 0.13f), _e575), _e578);
let _e581 = given.uTone;
let _e585 = given.uMic;
let _e587 = ((0.9f + (0.25f * _e581)) + (0.2f * _e585));
param_305 = vec3<f32>(1f, 0.72f, 0.4f);
param_306 = vec3<f32>(1f, 0.45f, 0.22f);
param_307 = vec3<f32>(0.1f, 0.12f, 0.2f);
let _e588 = rhHour_f((&param_305), (&param_306), (&param_307));
rhLamp = _e588;
param_308 = vec3<f32>(0.92f, 0.98f, 1f);
param_309 = vec3<f32>(1f, 0.5f, 0.22f);
param_310 = vec3<f32>(0.14f, 0.2f, 0.36f);
let _e589 = rhHour_f((&param_308), (&param_309), (&param_310));
rhDay = (_e589 * _e587);
param_311 = vec3<f32>(1.5f, 1.4f, 1.2f);
param_312 = vec3<f32>(1.5f, 0.68f, 0.22f);
param_313 = vec3<f32>(0.3f, 0.42f, 0.72f);
let _e591 = rhHour_f((&param_311), (&param_312), (&param_313));
let _e592 = rhDrone;
rhBeam = (_e591 * (2.2f + (1.2f * _e592)));
param_314 = vec3<f32>(0.43f, 0.51f, 0.57f);
param_315 = vec3<f32>(0.62f, 0.34f, 0.3f);
param_316 = vec3<f32>(0.035f, 0.05f, 0.085f);
let _e596 = rhHour_f((&param_314), (&param_315), (&param_316));
rhSky = (_e596 * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(1.4f, 1.04f, 0.66f), vec3<f32>(0.62f, 1f, 0.72f), _e575), _e578));
param_317 = vec3<f32>(1f, 0.66f, 0.36f);
param_318 = vec3<f32>(1.2f, 0.36f, 0.12f);
param_319 = vec3<f32>(0.35f, 0.42f, 0.52f);
let _e600 = rhHour_f((&param_317), (&param_318), (&param_319));
rhGlow = (_e600 * _e587);
let _e603 = given.uVar;
if (_e603 < 0.5f) {
let _e605 = (*p_7);
param_320 = _e605;
let _e606 = rhInside_f((&param_320));
phi_7109_ = _e606;
} else {
let _e607 = (*p_7);
param_321 = _e607;
let _e608 = rhOutside_f((&param_321));
phi_7109_ = _e608;
}
let _e610 = phi_7109_;
param_322 = _e610;
let _e611 = screenOf_f((&param_322));
return _e611;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_323: f32;
var phi_7110_: f32;
let _e496 = given.uStand[0u];
param_323 = _e496;
let _e497 = rot_f((&param_323));
let _e498 = (*p_8);
(*p_8) = (_e497 * _e498);
let _e502 = given.uBend[0u];
if (_e502 > 1.5f) {
let _e504 = (6.2831855f / _e502);
let _e505 = (*p_8);
let _e506 = length(_e505);
if (_e506 > 0.00001f) {
let _e509 = (*p_8)[1u];
let _e511 = (*p_8)[0u];
phi_7110_ = atan2(_e509, _e511);
} else {
phi_7110_ = 0f;
}
let _e514 = phi_7110_;
let _e521 = abs(((_e514 - (floor((_e514 / _e504)) * _e504)) - (3.1415927f / _e502)));
(*p_8) = (vec2<f32>(cos(_e521), sin(_e521)) * _e506);
}
let _e528 = given.uBend[1u];
let _e530 = (*p_8);
let _e531 = (*p_8);
let _e536 = (*p_8);
(*p_8) = (_e536 * max(0.2f, (1f + ((0.55f * _e528) * dot(_e530, _e531)))));
let _e540 = given.uBend[2u];
let _e543 = (*p_8)[1u];
let _e546 = given.uTime;
let _e550 = (*p_8)[1u];
let _e558 = (*p_8)[0u];
let _e563 = (*p_8)[0u];
let _e572 = (*p_8);
(*p_8) = (_e572 + (vec2<f32>((sin(((_e543 * 9f) + (_e546 * 0.53f))) + (0.6f * sin(((_e550 * 21f) - (_e546 * 0.71f))))), (sin(((_e558 * 8f) - (_e546 * 0.47f))) + (0.6f * sin(((_e563 * 19f) + (_e546 * 0.67f)))))) * (0.02f * _e540)));
let _e574 = (*p_8);
let _e577 = given.uStand[3u];
let _e581 = given.uStand;
return ((_e574 / vec2(_e577)) + _e581.yz);
}
fn main_1() {
var param_324: vec2<f32>;
var param_325: vec2<f32>;
var param_326: vec3<f32>;
var param_327: vec2<f32>;
var param_328: vec3<f32>;
var param_329: f32;
var param_330: vec3<f32>;
var param_331: vec2<f32>;
var phi_6701_: vec2<f32>;
var phi_6702_: vec3<f32>;
let _e501 = gl_FragCoord_1[0u];
let _e504 = given.uRes[1u];
let _e506 = gl_FragCoord_1[1u];
let _e508 = gl_FragCoord_1;
let _e513 = vec4<f32>(_e501, (_e504 - _e506), _e508.z, _e508.w).xy;
let _e515 = given.uRes;
let _e519 = ((_e513 - (_e515 * 0.5f)) / vec2(_e504));
let _e521 = given.uSize;
let _e524 = (_e519 / vec2((0.5f + _e521)));
let _e526 = given.uWorld;
let _e527 = (_e526 > 0.5f);
phi_6701_ = _e524;
if _e527 {
param_324 = _e524;
let _e528 = worldStand_f((&param_324));
phi_6701_ = _e528;
}
let _e530 = phi_6701_;
param_325 = _e530;
let _e531 = render_f((&param_325));
let _e532 = max(_e531, vec3<f32>(0f, 0f, 0f));
phi_6702_ = _e532;
if _e527 {
param_326 = _e532;
param_327 = _e519;
let _e533 = worldColour_f((&param_326), (&param_327));
phi_6702_ = _e533;
}
let _e535 = phi_6702_;
param_328 = _e535;
let _e537 = given.uHue;
param_329 = _e537;
let _e538 = hueShift_f((&param_328), (&param_329));
param_330 = _e538;
let _e539 = grade_f((&param_330));
let _e541 = given.uTime;
param_331 = (_e513 + vec2((fract(_e541) * 91.7f)));
let _e546 = hash21_f((&param_331));
let _e551 = clamp((_e539 + vec3(((_e546 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e551.x, _e551.y, _e551.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
