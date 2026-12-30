const table_0: array<vec3<f32>, 6> = array<vec3<f32>, 6>(vec3<f32>(-0.66f, 0.74f, 0.17f), vec3<f32>(-0.93f, 0.5f, 0.12f), vec3<f32>(-0.92f, 0.84f, 0.2f), vec3<f32>(-1.18f, 0.63f, 0.13f), vec3<f32>(-0.5f, 1.04f, 0.14f), vec3<f32>(-1.3f, 0.98f, 0.17f));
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
var<private> fsSun: vec2<f32>;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> fsBlur: f32;
var<private> fsDusk: f32;
var<private> fsNight: f32;
var<private> fsClear: f32;
var<private> fsPeat: f32;
var<private> fsPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e495 = (*p);
(*p) = fract((_e495 * vec2<f32>(105.354f, 406.228f)));
let _e498 = (*p);
let _e499 = (*p);
let _e502 = (*p);
(*p) = (_e502 + vec2(dot(_e498, (_e499 + vec2<f32>(47.04f, 47.04f)))));
let _e506 = (*p)[0u];
let _e508 = (*p)[1u];
return fract((_e506 * _e508));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e495 = (*c);
let _e503 = (*c)[2u];
let _e507 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e495.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e507)) * _e503);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e497 = (*c_1);
let _e502 = (*c_1);
let _e508 = (*c_1)[2u];
let _e510 = (*c_1)[1u];
let _e513 = mix(vec4<f32>(_e497.z, _e497.y, -1f, 0.6666667f), vec4<f32>(_e502.y, _e502.z, 0f, -0.33333334f), vec4(step(_e508, _e510)));
q = _e513;
let _e516 = (*c_1)[0u];
let _e521 = (*c_1)[0u];
let _e526 = q[0u];
let _e527 = (*c_1)[0u];
r = mix(vec4<f32>(_e513.x, _e513.y, _e513.w, _e516), vec4<f32>(_e521, _e513.y, _e513.z, _e513.x), vec4(step(_e526, _e527)));
let _e532 = r[0u];
let _e534 = r[3u];
let _e536 = r[1u];
let _e538 = (_e532 - min(_e534, _e536));
let _e540 = r[2u];
let _e541 = r[3u];
let _e542 = r[1u];
let _e549 = r[0u];
let _e552 = r[0u];
return vec3<f32>(abs((_e540 + ((_e541 - _e542) / ((6f * _e538) + 0.000001f)))), (_e538 / (_e549 + 0.000001f)), _e552);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6435_: bool;
let _e499 = given.uCalm;
let _e500 = (_e499 <= 0f);
phi_6435_ = _e500;
if _e500 {
let _e502 = given.uPull;
phi_6435_ = (_e502 <= 0f);
}
let _e505 = phi_6435_;
if _e505 {
let _e506 = (*c_2);
return _e506;
}
let _e507 = (*c_2);
param = _e507;
let _e508 = gradeToHsv_f((&param));
h = _e508;
let _e510 = given.uArcMid;
let _e512 = given.uArcWide;
let _e514 = h[0u];
let _e522 = h[1u];
let _e525 = h[2u];
param_1 = vec3<f32>(fract((_e510 + (_e512 * sin((6.2831855f * (_e514 - 0.32f)))))), (_e522 * 0.9f), _e525);
let _e527 = gradeToRgb_f((&param_1));
let _e528 = (*c_2);
let _e530 = given.uPull;
(*c_2) = mix(_e528, _e527, vec3(_e530));
let _e533 = (*c_2);
let _e535 = (*c_2);
(*c_2) = mix(_e535, vec3(dot(_e533, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e499));
let _e539 = min(_e499, 0.5f);
let _e540 = (*c_2);
return ((_e540 * (1f - (0.2f * _e539))) + vec3((0.024f * _e539)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e496 = (*turn);
let _e497 = (_e496 * 6.2831855f);
let _e498 = cos(_e497);
let _e499 = (*c_3);
let _e501 = (*c_3);
let _e506 = (*c_3);
return (((_e499 * _e498) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e501) * sin(_e497))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e506)) * (1f - _e498)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e495 = (*c_4);
return dot(_e495, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6716_: f32;
var phi_6717_: vec3<f32>;
var phi_6718_: f32;
let _e499 = (*c_5);
let _e503 = given.uTouch[0u];
(*c_5) = (min(_e499, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e503)));
let _e507 = (*c_5);
let _e510 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e507, vec3((1f + (select(1.1f, 0.7f, (_e510 < 0f)) * _e510)))), vec3<f32>(0f, 0f, 0f));
let _e518 = (*c_5);
param_2 = _e518;
let _e519 = worldLight_f((&param_2));
let _e522 = given.uTouch[3u];
phi_6716_ = _e519;
if (_e522 > 0f) {
let _e524 = (*c_5);
(*c_5) = max((_e524 + vec3((_e522 * (1f - (2f * min(_e519, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e532 = (*c_5);
param_3 = _e532;
let _e533 = worldLight_f((&param_3));
phi_6716_ = _e533;
}
let _e535 = phi_6716_;
let _e537 = given.uToned;
if (_e537 > 0f) {
let _e539 = clamp(_e535, 0f, 1f);
if (_e539 < 0.5f) {
let _e543 = given.uTones[0i];
let _e546 = given.uTones[1i];
phi_6717_ = mix(_e543, _e546, vec3(smoothstep(0f, 0.5f, _e539)));
} else {
let _e552 = given.uTones[1i];
let _e555 = given.uTones[2i];
phi_6717_ = mix(_e552, _e555, vec3(smoothstep(0.5f, 1f, _e539)));
}
let _e560 = phi_6717_;
let _e561 = (*c_5);
(*c_5) = mix(_e561, _e560, vec3(_e537));
}
let _e564 = (*c_5);
param_4 = _e564;
let _e565 = worldLight_f((&param_4));
let _e567 = (*c_5);
let _e570 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e565), _e567, vec3((1f + (select(1.2f, 1f, (_e570 < 0f)) * _e570)))), vec3<f32>(0f, 0f, 0f));
let _e580 = given.uMist[3u];
if (_e580 > 0f) {
let _e583 = (*p_1)[1u];
let _e585 = clamp((0.5f + _e583), 0f, 1f);
let _e587 = given.uMistFrom;
if (_e587 < 0f) {
phi_6718_ = mix(1f, (1f - _e585), -(_e587));
} else {
phi_6718_ = mix(1f, _e585, _e587);
}
let _e594 = phi_6718_;
let _e595 = (*c_5);
let _e597 = given.uMist;
(*c_5) = mix(_e595, _e597.xyz, vec3(clamp((_e580 * mix(1f, (1.4f * _e594), abs(_e587))), 0f, 1f)));
}
let _e606 = (*c_5);
let _e608 = given.uEdge;
let _e609 = (*p_1);
return (_e606 * (1f - (_e608 * smoothstep(0.3f, 1.05f, length((_e609 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e495 = (*light);
(*light) = max(_e495, vec3<f32>(0f, 0f, 0f));
let _e497 = (*light);
let _e498 = (*light);
let _e502 = (*light);
(*light) = ((_e497 * (vec3<f32>(1f, 1f, 1f) + (_e498 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e502));
let _e505 = (*light);
return pow(_e505, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e495 = (*a);
let _e496 = cos(_e495);
let _e497 = (*a);
let _e498 = sin(_e497);
return mat2x2<f32>(vec2<f32>(_e496, -(_e498)), vec2<f32>(_e498, _e496));
}
fn fsS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e497 = (*x);
let _e498 = (*a_1);
let _e500 = (*b);
let _e501 = (*a_1);
(*x) = clamp(((_e497 - _e498) / (_e500 - _e501)), 0f, 1f);
let _e505 = (*x);
let _e506 = (*x);
let _e508 = (*x);
return ((_e505 * _e506) * (3f - (2f * _e508)));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e497 = (*p_2);
param_5 = _e497;
let _e498 = hash21_f((&param_5));
let _e499 = (*p_2);
param_6 = ((_e499 + vec2(_e498)) + vec2<f32>(17.3f, 17.3f));
let _e503 = hash21_f((&param_6));
return vec2<f32>(_e498, _e503);
}
fn fsSilt_f(p_3: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e502 = (*p_3);
let _e504 = given.uTime;
let _e507 = (*cell);
let _e509 = ((_e502 + (vec2<f32>(0.004f, 0.0025f) * _e504)) / vec2(_e507));
let _e510 = floor(_e509);
let _e515 = (*seed);
param_7 = ((_e510 - (floor((_e510 / vec2<f32>(97f, 97f))) * vec2<f32>(97f, 97f))) + vec2(_e515));
let _e518 = hash22_f((&param_7));
h_1 = _e518;
let _e524 = (*cell);
let _e528 = h_1[1u];
let _e530 = h_1[1u];
let _e533 = h_1[0u];
let _e538 = given.uRes[1u];
param_8 = ((0.0003f + (((0.0022f * _e528) * _e530) * _e533)) + (1f / _e538));
param_9 = 0f;
param_10 = length((((fract(_e509) - vec2<f32>(0.5f, 0.5f)) - ((_e518 - vec2<f32>(0.5f, 0.5f)) * 0.7f)) * _e524));
let _e541 = fsS_f((&param_8), (&param_9), (&param_10));
let _e542 = h_1[0u];
let _e544 = h_1[0u];
return (((_e541 * _e542) * _e544) * 0.8f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e495 = (*n);
return fract((sin((_e495 * 127.1f)) * 43758.547f));
}
fn fsJelly_f(col: ptr<function, vec3<f32>>, s: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var x_1: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var phi_6646_: i32;
var phi_3951_: bool;
var phi_3959_: bool;
var phi_6648_: f32;
var phi_6647_: i32;
var local: f32;
var local_1: f32;
phi_6646_ = 0i;
loop {
let _e519 = phi_6646_;
let _e522 = given.uOwn[5i];
if (_e519 < select(0i, 6i, (_e522 < 0f))) {
let _e526 = f32(_e519);
param_11 = (_e526 + 5f);
let _e528 = hash11_f((&param_11));
let _e530 = given.uTime;
let _e538 = fract(((((_e530 * 0.006f) * (1f + (0.5f * _e528))) + (0.43f * _e526)) + 0.2f));
let _e542 = sin(((_e530 * 0.9f) + (_e526 * 2.1f)));
param_12 = (_e526 + 14f);
let _e544 = hash11_f((&param_12));
param_13 = 0f;
param_14 = 0.12f;
param_15 = _e538;
let _e554 = fsS_f((&param_13), (&param_14), (&param_15));
param_16 = 1f;
param_17 = 0.85f;
param_18 = _e538;
let _e555 = fsS_f((&param_16), (&param_17), (&param_18));
let _e556 = (_e554 * _e555);
param_19 = ((0.5f * (_e528 - 0.5f)) + (0.1f * sin(((_e530 * 0.2f) + _e526))));
let _e564 = rot_f((&param_19));
let _e565 = (*s);
x_1 = ((_e564 * (_e565 - vec2<f32>((-0.8f + (1.6f * fract(((_e526 * 0.382f) + 0.13f)))), (-0.75f + (1.5f * _e538))))) / vec2((((0.055f + (0.1f * _e544)) * sqrt(max(-(_e522), 0.0001f))) * (0.75f + (0.5f * _e538)))));
let _e579 = x_1[0u];
let _e581 = (abs(_e579) > 2f);
phi_3951_ = _e581;
if !(_e581) {
let _e584 = x_1[1u];
phi_3951_ = (_e584 > 1.6f);
}
let _e587 = phi_3951_;
phi_3959_ = _e587;
if !(_e587) {
let _e590 = x_1[1u];
phi_3959_ = (_e590 < -4f);
}
let _e593 = phi_3959_;
if _e593 {
continue;
}
let _e595 = (1f + (0.1f * _e542));
let _e597 = x_1[1u];
let _e600 = (_e597 / (0.85f - (0.08f * _e542)));
let _e601 = x_1[0u];
let _e604 = length(vec2<f32>((_e601 / _e595), _e600));
let _e605 = x_1[0u];
let _e611 = x_1[0u];
let _e612 = x_1[0u];
let _e617 = ((-0.12f + (0.06f * cos(((_e605 * 14f) / _e595)))) - (0.15f * (1f - clamp((_e611 * _e612), 0f, 1f))));
param_20 = 1.02f;
param_21 = 0.97f;
param_22 = _e604;
let _e618 = fsS_f((&param_20), (&param_21), (&param_22));
param_23 = (_e617 - 0.04f);
param_24 = (_e617 + 0.04f);
param_25 = _e600;
let _e621 = fsS_f((&param_23), (&param_24), (&param_25));
let _e622 = (_e618 * _e621);
param_26 = 0.12f;
param_27 = 0f;
param_28 = abs((_e600 - _e617));
let _e627 = fsS_f((&param_26), (&param_27), (&param_28));
let _e630 = x_1[0u];
let _e641 = (0.6f + (0.4f * cos(((_e630 / max((_e595 * sqrt(max((1f - (_e600 * _e600)), 0.05f))), 0.1f)) * 13f))));
phi_6648_ = 0f;
phi_6647_ = 0i;
loop {
let _e643 = phi_6648_;
let _e645 = phi_6647_;
local = _e643;
if (_e645 < 5i) {
let _e647 = f32(_e645);
let _e648 = (_e647 - 2f);
let _e649 = x_1[1u];
let _e652 = clamp((_e649 * -0.29411763f), 0f, 1f);
let _e660 = x_1[1u];
let _e671 = x_1[0u];
param_29 = 0.1f;
param_30 = -0.1f;
let _e685 = x_1[1u];
param_31 = _e685;
let _e686 = fsS_f((&param_29), (&param_30), (&param_31));
local_1 = (_e643 + ((exp(-(pow((abs((_e671 - ((((_e648 * 0.34f) * _e595) * (1f - (0.5f * _e652))) + ((((0.1f + (0.3f * _e652)) * sin(((((_e660 * 1.9f) + (_e530 * 0.6f)) + _e648) + _e526))) * _e652) * 1.6f)))) / (0.05f + ((0.05f * _e652) * abs((_e647 - 2.4f))))), 2f))) * (1f - _e652)) * _e686));
continue;
} else {
break;
}
continuing {
let _e742 = local_1;
phi_6648_ = _e742;
phi_6647_ = (_e645 + 1i);
}
}
let _e692 = given.uKind[3i];
let _e694 = given.uPhrase;
let _e700 = given.uKind[1i];
let _e702 = given.uPad;
let _e708 = (mix((_e692 * (0.5f + (0.9f * _e694))), (_e700 * (0.5f + (0.9f * _e702))), vec3(_e528)) + vec3<f32>(0.08f, 0.08f, 0.08f));
let _e709 = (*col);
let _e710 = (*col);
let _e728 = local;
(*col) = (mix(_e709, ((_e710 * 0.75f) + (_e708 * ((0.08f + ((0.75f * (pow(clamp(_e604, 0f, 1f), 5f) + (0.5f * _e627))) * (0.6f + (0.4f * _e641)))) + ((0.16f * _e641) * (1f - _e604))))), vec3(((_e622 * _e556) * 0.9f))) + ((((_e708 * _e728) * 0.28f) * _e556) * (1f - _e622)));
continue;
} else {
break;
}
continuing {
phi_6646_ = (_e519 + 1i);
}
}
let _e736 = (*col);
return _e736;
}
fn fsSq_f(k: ptr<function, i32>) -> vec3<f32> {
let _e495 = (*k);
let _e498 = given.uKind[_e495];
let _e499 = (*k);
let _e502 = given.uKind[_e499];
return (_e498 * _e502);
}
fn fsShoal_f(col_1: ptr<function, vec3<f32>>, s_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_32: f32;
var param_33: f32;
var fw: vec2<f32>;
var x_2: vec2<f32>;
var param_34: i32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var phi_6644_: i32;
phi_6644_ = 0i;
loop {
let _e514 = phi_6644_;
let _e517 = given.uOwn[5i];
if (_e514 < select(0i, 13i, (_e517 > 0f))) {
let _e521 = f32(_e514);
param_32 = (_e521 + 2f);
let _e523 = hash11_f((&param_32));
param_33 = (_e521 + 21f);
let _e525 = hash11_f((&param_33));
let _e527 = given.uTime;
let _e535 = (((-(_e527) * (0.045f + (0.012f * _e525))) + (_e521 * 1.94f)) + (0.5f * _e523));
let _e537 = (0.12f + (0.36f * _e525));
let _e539 = cos(_e535);
let _e541 = sin(_e535);
let _e552 = normalize(vec2<f32>((1.35f * _e541), -(_e539)));
fw = _e552;
let _e553 = (*s_1);
let _e554 = (_e553 - vec2<f32>(((_e537 * 1.35f) * _e539), ((_e537 * _e541) + (0.03f * sin(((_e535 * 2f) + _e521))))));
let _e560 = ((0.06f + ((0.085f * _e523) * _e523)) * sqrt(max(_e517, 0.0001f)));
if (dot(_e554, _e554) > ((_e560 * _e560) * 2f)) {
continue;
}
let _e567 = fw[1u];
let _e570 = fw[0u];
x_2 = (vec2<f32>(dot(_e554, _e552), dot(_e554, vec2<f32>(-(_e567), _e570))) / vec2(_e560));
let _e577 = x_2[0u];
let _e585 = x_2[0u];
let _e590 = x_2[1u];
x_2[1u] = (_e590 + ((0.13f * sin((((_e577 * 2.6f) + (_e527 * 1.3f)) + (_e521 * 2f)))) * (0.6f - (0.5f * _e585))));
let _e592 = x_2[0u];
let _e593 = x_2[0u];
let _e597 = x_2[1u];
let _e601 = x_2[0u];
let _e606 = x_2[0u];
let _e607 = (-0.78f - _e606);
let _e608 = (_e607 * 2f);
let _e609 = x_2[0u];
let _e613 = x_2[1u];
let _e628 = x_2[1u];
let _e631 = x_2[0u];
let _e636 = x_2[0u];
let _e641 = min(min(max((abs(_e597) - ((0.27f * pow(clamp((1f - (_e592 * _e593)), 0f, 1f), 0.75f)) * (1f + (0.35f * _e601)))), (abs(_e609) - 1f)), max(((abs((abs(_e613) - (_e607 * 0.4f))) - (0.1f * (1f - _e608))) - 0.02f), (max((_e607 * -2f), (_e608 - 1f)) * 0.4f))), max(((abs(_e628) - 0.45f) + (0.9f * abs((_e631 - 0.15f)))), (abs((_e636 - 0.15f)) - 0.25f)));
param_34 = 3i;
let _e642 = fsSq_f((&param_34));
let _e645 = given.uPhrase;
let _e650 = x_2[1u];
param_35 = 0f;
param_36 = -0.1f;
param_37 = _e641;
let _e655 = fsS_f((&param_35), (&param_36), (&param_37));
let _e661 = given.uKind[3i];
let _e664 = (*s_1);
param_38 = 0.5f;
param_39 = 1.1f;
param_40 = (length(_e664) * 2.7777777f);
let _e667 = fsS_f((&param_38), (&param_39), (&param_40));
let _e669 = fsNight;
let _e673 = (*s_1);
let _e674 = length(_e673);
let _e679 = x_2[1u];
param_41 = 0.1f;
param_42 = -0.15f;
param_43 = (abs((_e679 - 0.1f)) - 0.12f);
let _e683 = fsS_f((&param_41), (&param_42), (&param_43));
let _e686 = (*col_1);
let _e689 = given.uRes[1u];
let _e690 = (_e689 * _e560);
param_44 = (1.5f / _e690);
param_45 = (-1.5f / _e690);
param_46 = _e641;
let _e693 = fsS_f((&param_44), (&param_45), (&param_46));
(*col_1) = mix(_e686, ((mix(vec3<f32>(0.012f, 0.02f, 0.02f), (_e642 * 0.5f), vec3((0.25f + (0.5f * _e645)))) * (0.5f + ((1.3f * clamp(((_e650 * 2f) + 0.3f), 0f, 1f)) * _e655))) + ((((((_e661 * 0.3f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e667) * (1f - (0.7f * _e669))) * exp((_e674 * -1.2f))) * _e683)), vec3((_e693 * 0.93f)));
continue;
} else {
break;
}
continuing {
phi_6644_ = (_e514 + 1i);
}
}
let _e698 = (*col_1);
return _e698;
}
fn fsWeed_f(col_2: ptr<function, vec3<f32>>, u: ptr<function, vec2<f32>>, ru: ptr<function, f32>) -> vec3<f32> {
var h_2: vec2<f32>;
var param_47: vec2<f32>;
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
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var phi_6638_: i32;
let _e514 = (*ru);
if (_e514 < 0.97f) {
let _e516 = (*col_2);
return _e516;
}
let _e518 = (*u)[1u];
let _e520 = (*u)[0u];
let _e526 = (fract(((atan2(_e518, (_e520 + 0.00001f)) * 0.15915494f) + 1f)) * 56f);
phi_6638_ = -2i;
loop {
let _e529 = phi_6638_;
if (_e529 <= 2i) {
let _e532 = (floor(_e526) + f32(_e529));
param_47 = vec2<f32>((_e532 - (floor((_e532 / 56f)) * 56f)), 5f);
let _e538 = hash22_f((&param_47));
h_2 = _e538;
let _e541 = h_2[0u];
let _e543 = ((_e532 + 0.1f) + (_e541 * 0.8f));
let _e545 = (_e543 * 0.112199746f);
param_48 = 0.72f;
param_49 = 0.97f;
param_50 = cos((_e545 + 0.62f));
let _e548 = fsS_f((&param_48), (&param_49), (&param_50));
param_51 = 0.86f;
param_52 = 0.99f;
param_53 = cos((_e545 - 3.75f));
let _e551 = fsS_f((&param_51), (&param_52), (&param_53));
let _e552 = (_e548 + _e551);
if (_e552 < 0.1f) {
continue;
}
let _e555 = h_2[1u];
let _e556 = (0.9f * _e555);
let _e561 = (*ru);
let _e562 = (_e561 - ((_e556 + 1.98f) - min(_e552, 1f)));
let _e563 = (*ru);
let _e566 = given.uTravel;
let _e570 = given.uTime;
let _e573 = h_2[0u];
let _e582 = (_e526 - _e543);
let _e585 = (*ru);
let _e587 = (((_e582 * 0.112199746f) * _e585) + ((0.07f * sin(((((_e563 * 3.4f) - (_e566 * 0.35f)) - (_e570 * 0.12f)) + (_e573 * 20f)))) * clamp((1.2f - (0.3f * _e562)), 0f, 1f)));
let _e588 = h_2[0u];
param_54 = 0f;
param_55 = 0.5f;
param_56 = _e562;
let _e591 = fsS_f((&param_54), (&param_55), (&param_56));
let _e597 = h_2[1u];
let _e603 = ((((0.03f + (0.03f * _e588)) * _e591) * (0.7f + (0.35f * _e562))) * (1f + (0.18f * sin(((_e562 * 24f) + (_e597 * 9f))))));
let _e604 = h_2[1u];
let _e607 = (*ru);
let _e609 = max((_e607 - 1f), 0f);
let _e617 = (_e587 / max(_e603, 0.001f));
let _e619 = h_2[0u];
param_57 = 0f;
param_58 = 0.3f;
param_59 = abs(_e617);
let _e625 = fsS_f((&param_57), (&param_58), (&param_59));
let _e630 = (*col_2);
let _e631 = fsPx;
let _e635 = fsPx;
param_60 = _e635;
param_61 = -(_e631);
param_62 = (abs(_e587) - _e603);
let _e636 = fsS_f((&param_60), (&param_61), (&param_62));
(*col_2) = mix(_e630, ((mix(vec3<f32>(0.035f, 0.085f, 0.03f), vec3<f32>(0.075f, 0.085f, 0.02f), vec3(_e604)) * (0.25f + (1.5f * exp((_e609 * -1.1f))))) * ((0.62f + ((0.5f * _e617) * sign((_e619 - 0.5f)))) * (0.65f + (0.35f * _e625)))), vec3(((_e636 * step(0f, _e562)) * 0.94f)));
continue;
} else {
break;
}
continuing {
phi_6638_ = (_e529 + 1i);
}
}
let _e643 = (*col_2);
return _e643;
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
let _e500 = (*p_4);
let _e501 = floor(_e500);
let _e502 = (*p_4);
let _e503 = fract(_e502);
f = ((_e503 * _e503) * (vec2<f32>(3f, 3f) - (_e503 * 2f)));
param_63 = _e501;
let _e508 = hash21_f((&param_63));
param_64 = (_e501 + vec2<f32>(1f, 0f));
let _e510 = hash21_f((&param_64));
let _e512 = f[0u];
param_65 = (_e501 + vec2<f32>(0f, 1f));
let _e515 = hash21_f((&param_65));
param_66 = (_e501 + vec2<f32>(1f, 1f));
let _e517 = hash21_f((&param_66));
let _e518 = f[0u];
let _e521 = f[1u];
return mix(mix(_e508, _e510, _e512), mix(_e515, _e517, _e518), _e521);
}
fn fsGlass_f(m: ptr<function, vec4<f32>>) -> vec3<f32> {
let _e495 = (*m);
let _e498 = (*m)[3u];
let _e501 = (_e495.xyz / vec3(max(_e498, 0.02f)));
return (((_e501 * _e501) * 1.1f) + (_e501 * 0.12f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_431_: bool;
var phi_438_: bool;
var phi_445_: bool;
let _e496 = (*uv)[0u];
let _e497 = (_e496 < 0f);
phi_431_ = _e497;
if !(_e497) {
let _e499 = (*uv)[0u];
phi_431_ = (_e499 > 1f);
}
let _e502 = phi_431_;
phi_438_ = _e502;
if !(_e502) {
let _e505 = (*uv)[1u];
phi_438_ = (_e505 < 0f);
}
let _e508 = phi_438_;
phi_445_ = _e508;
if !(_e508) {
let _e511 = (*uv)[1u];
phi_445_ = (_e511 > 1f);
}
let _e514 = phi_445_;
if _e514 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e515 = (*uv);
let _e516 = textureSample(uMapT, uMapS, _e515);
return _e516;
}
fn fsPads_f(col_3: ptr<function, vec3<f32>>, u_1: ptr<function, vec2<f32>>, slope: ptr<function, vec2<f32>>, inWin: ptr<function, f32>) -> vec3<f32> {
var h_3: vec2<f32>;
var param_67: vec2<f32>;
var h2_: vec2<f32>;
var param_68: vec2<f32>;
var c_6: vec2<f32>;
var l: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var m_1: vec4<f32>;
var param_72: vec2<f32>;
var param_73: i32;
var param_74: i32;
var param_75: vec4<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var P: vec3<f32>;
var l_1: vec2<f32>;
var o: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var phi_6633_: i32;
var phi_6634_: i32;
let _e536 = (*u_1);
phi_6633_ = 0i;
loop {
let _e541 = phi_6633_;
let _e544 = given.uOwn[4i];
if (_e541 < select(0i, 4i, (_e544 < 0f))) {
let _e559 = (floor(((_e536 * vec2<f32>(3.2258065f, 3.2258065f)) - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e541 - (i32(floor((f32(_e541) / f32(2i)))) * 2i))), f32((_e541 / 2i))));
param_67 = (_e559 + vec2<f32>(31f, 31f));
let _e561 = hash22_f((&param_67));
h_3 = _e561;
param_68 = (_e559 + vec2<f32>(57f, 57f));
let _e563 = hash22_f((&param_68));
h2_ = _e563;
let _e570 = given.uTime;
let _e573 = h_3[0u];
let _e579 = h_3[1u];
let _e585 = ((((_e559 + vec2<f32>(0.5f, 0.5f)) + ((_e561 - vec2<f32>(0.5f, 0.5f)) * 0.45f)) * 0.31f) + (vec2<f32>(sin(((_e570 * 0.2f) + (_e573 * 9f))), cos(((_e570 * 0.17f) + (_e579 * 9f)))) * 0.01f));
c_6 = _e585;
let _e587 = h2_[1u];
if (_e587 < 0.16f) {
continue;
}
let _e589 = (*u_1);
let _e591 = (*slope);
let _e593 = ((_e589 - _e585) - (_e591 * 0.4f));
l = _e593;
let _e595 = h2_[0u];
let _e601 = ((0.11f + (0.085f * _e595)) * sqrt(max(-(_e544), 0.0001f)));
let _e602 = length(_e593);
let _e604 = l[1u];
let _e606 = l[0u];
let _e609 = h_3[0u];
let _e612 = ((atan2(_e604, (_e606 + 0.00001f)) + (_e609 * 20f)) + 3.1415927f);
let _e617 = ((_e612 - (floor((_e612 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
let _e619 = h_3[1u];
let _e630 = min(((_e601 * (1f + (0.03f * sin(((_e617 * 6f) + (_e619 * 9f)))))) - _e602), ((abs(_e617) - 0.1f) * _e602));
let _e631 = (_e602 / _e601);
param_69 = 1f;
param_70 = 0.1f;
param_71 = _e631;
let _e636 = fsS_f((&param_69), (&param_70), (&param_71));
let _e639 = c_6[1u];
let _e641 = c_6[0u];
param_72 = vec2<f32>(fract((0.25f - (atan2(_e639, (_e641 + 0.00001f)) * 0.15915494f))), clamp((0.1f + (0.5f * length(_e585))), 0f, 1f));
let _e652 = piece_f((&param_72));
m_1 = _e652;
param_73 = 2i;
let _e653 = fsSq_f((&param_73));
param_74 = 0i;
let _e654 = fsSq_f((&param_74));
let _e655 = h2_[1u];
param_75 = _e652;
let _e660 = fsGlass_f((&param_75));
let _e663 = m_1[3u];
let _e668 = (*u_1);
let _e669 = fsSun;
let _e671 = (*u_1);
let _e672 = fsSun;
let _e674 = dot((_e668 - _e669), (_e671 - _e672));
let _e680 = (*inWin);
let _e684 = fsNight;
param_76 = (_e593 * 45f);
let _e696 = noise_f((&param_76));
param_77 = -0.03f;
param_78 = 0f;
param_79 = _e630;
let _e700 = fsS_f((&param_77), (&param_78), (&param_79));
let _e703 = (*col_3);
(*col_3) = (_e703 * (1f - (0.5f * _e700)));
let _e705 = (*col_3);
let _e706 = fsPx;
param_80 = -(_e706);
let _e708 = fsPx;
param_81 = _e708;
param_82 = _e630;
let _e709 = fsS_f((&param_80), (&param_81), (&param_82));
(*col_3) = mix(_e705, (((mix(((mix(_e653, _e654, vec3(_e655)) * 0.9f) + vec3<f32>(0.02f, 0.02f, 0.02f)), (_e660 * 1.1f), vec3((clamp(_e663, 0f, 1f) * 0.65f))) * (0.3f + (((0.2f + (0.8f * exp((_e674 * -1.2f)))) * (0.35f + (0.65f * _e680))) * (1f - (0.6f * _e684))))) * (1f - (0.5f * (pow(abs(cos((_e617 * 8f))), 14f) * _e636)))) * ((0.75f + (0.3f * _e631)) + (0.25f * _e696))), vec3(_e709));
continue;
} else {
break;
}
continuing {
phi_6633_ = (_e541 + 1i);
}
}
phi_6634_ = 0i;
loop {
let _e714 = phi_6634_;
if (_e714 < 6i) {
let _e717 = table_0[_e714];
P = _e717;
let _e718 = f32(_e714);
let _e721 = given.uTime;
let _e732 = (_e717.xy + (vec2<f32>(sin(((_e721 * 0.23f) + (_e718 * 2f))), cos(((_e721 * 0.19f) + (_e718 * 3f)))) * 0.012f));
let _e733 = (*u_1);
l_1 = (_e733 - _e732);
let _e735 = length(_e732);
let _e737 = (_e732 / vec2(_e735));
o = _e737;
let _e738 = (*u_1);
let _e740 = (dot(_e738, _e737) - _e735);
let _e741 = (*u_1);
let _e743 = o[1u];
let _e746 = o[0u];
let _e754 = (dot(_e741, vec2<f32>(-(_e743), _e746)) + (((0.1f * _e740) * _e740) * ((_e718 * 0.4f) - 1f)));
let _e757 = (0.009f * (1f + (_e740 * 0.9f)));
if (_e740 > 0f) {
let _e759 = (*col_3);
let _e768 = fsPx;
let _e772 = fsPx;
param_83 = _e772;
param_84 = -(_e768);
param_85 = (abs(_e754) - _e757);
let _e773 = fsS_f((&param_83), (&param_84), (&param_85));
(*col_3) = mix(_e759, (vec3<f32>(0.012f, 0.03f, 0.016f) + ((vec3<f32>(0.05f, 0.08f, 0.03f) * clamp((_e754 / _e757), 0f, 1f)) / vec3((1f + (2f * _e740))))), vec3((_e773 * clamp((_e740 * 25f), 0f, 1f))));
}
let _e779 = (*slope);
let _e781 = l_1;
let _e782 = (_e781 - (_e779 * 0.4f));
l_1 = _e782;
let _e783 = length(_e782);
let _e785 = l_1[1u];
let _e787 = l_1[0u];
let _e792 = ((atan2(_e785, (_e787 + 0.00001f)) + (_e718 * 2.1f)) + 3.1415927f);
let _e797 = ((_e792 - (floor((_e792 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
let _e799 = P[2u];
let _e810 = min(((_e799 * (1f + (0.03f * sin(((_e797 * 5f) + _e718))))) - _e783), ((abs(_e797) - 0.12f) * _e783));
if (_e810 < -0.02f) {
continue;
}
let _e812 = P[2u];
let _e813 = (_e783 / _e812);
param_86 = 1f;
param_87 = 0.1f;
param_88 = _e813;
let _e818 = fsS_f((&param_86), (&param_87), (&param_88));
param_89 = 0.35f;
param_90 = 1f;
param_91 = (_e813 + (0.25f * sin((_e718 * 4f))));
let _e824 = fsS_f((&param_89), (&param_90), (&param_91));
let _e827 = (*u_1);
let _e828 = fsSun;
let _e830 = (*u_1);
let _e831 = fsSun;
let _e833 = dot((_e827 - _e828), (_e830 - _e831));
let _e839 = (*inWin);
let _e846 = l_1;
param_92 = (_e846 * 40f);
let _e848 = noise_f((&param_92));
let _e852 = (*col_3);
let _e853 = fsPx;
param_93 = -(_e853);
let _e855 = fsPx;
param_94 = _e855;
param_95 = _e810;
let _e856 = fsS_f((&param_93), (&param_94), (&param_95));
(*col_3) = mix(_e852, (((mix(vec3<f32>(0.3f, 0.34f, 0.07f), vec3<f32>(0.26f, 0.1f, 0.05f), vec3(_e824)) * (0.1f + ((0.16f + (0.5f * exp((_e833 * -1.4f)))) * _e839))) * (1f - (0.55f * (pow(abs(cos((_e797 * 7f))), 18f) * _e818)))) * (0.8f + (0.4f * _e848))), vec3(_e856));
continue;
} else {
break;
}
continuing {
phi_6634_ = (_e714 + 1i);
}
}
let _e860 = (*col_3);
return _e860;
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e495 = (*x_3);
let _e497 = (clamp(_e495, 0f, 1f) * 15f);
let _e499 = i32(floor(_e497));
let _e502 = given.uBands[_e499];
let _e507 = given.uBands[min((_e499 + 1i), 15i)];
return mix(_e502, _e507, fract(_e497));
}
fn fsZig_f(x_4: ptr<function, f32>, s_2: ptr<function, f32>) -> f32 {
var param_96: f32;
var param_97: f32;
let _e498 = (*x_4);
let _e499 = floor(_e498);
let _e500 = (*s_2);
param_96 = (_e499 + _e500);
let _e502 = hash11_f((&param_96));
let _e504 = (*s_2);
param_97 = ((_e499 + 1f) + _e504);
let _e506 = hash11_f((&param_97));
let _e507 = (*x_4);
return (mix(_e502, _e506, (_e507 - _e499)) - 0.5f);
}
fn fsIce_f(col_4: ptr<function, vec3<f32>>, u_2: ptr<function, vec2<f32>>, glow: ptr<function, vec3<f32>>, ring: ptr<function, f32>) -> vec3<f32> {
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var n_1: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: vec2<f32>;
var param_130: i32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var h_4: vec2<f32>;
var param_134: vec2<f32>;
var h3_: vec2<f32>;
var param_135: vec2<f32>;
var k_1: vec2<f32>;
var m_2: vec4<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: f32;
var off: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: vec4<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var phi_6653_: i32;
var phi_6657_: vec2<f32>;
var phi_6656_: f32;
var phi_6655_: f32;
var phi_6654_: i32;
var phi_6664_: f32;
var phi_6663_: f32;
var phi_6661_: i32;
var phi_6667_: vec2<f32>;
var phi_6671_: f32;
var phi_6670_: f32;
var phi_6668_: vec2<f32>;
var local_2: f32;
var local_3: f32;
var local_4: vec2<f32>;
var phi_6658_: i32;
var phi_6659_: f32;
var local_5: vec2<f32>;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: vec2<f32>;
let _e559 = (*u_2);
param_98 = ((_e559 * 1.7f) + vec2<f32>(3f, 3f));
let _e562 = noise_f((&param_98));
let _e563 = (*u_2);
param_99 = ((_e563 * vec2<f32>(5f, 4f)) + vec2<f32>(9f, 9f));
let _e566 = noise_f((&param_99));
let _e567 = (*u_2);
param_100 = (_e567 * 19f);
let _e569 = noise_f((&param_100));
let _e570 = fsClear;
let _e573 = fsPeat;
let _e585 = (*col_4);
let _e586 = (*glow);
(*col_4) = mix(_e585, ((vec3<f32>(0.8f, 0.93f, 0.87f) * _e586) * (0.8f + (0.3f * _e566))), vec3((clamp((((((0.22f + (0.9f * _e570)) - (0.75f * _e573)) + (0.66f * _e562)) + (0.22f * (_e566 - 0.5f))) + (0.1f * (_e569 - 0.5f))), 0f, 1f) * 0.5f)));
let _e594 = fsClear;
if (_e594 > 0f) {
let _e598 = given.uKind[0i];
let _e599 = (*glow);
let _e602 = fsClear;
let _e604 = (*col_4);
(*col_4) = (_e604 + (((_e598 * _e599) * 0.12f) * _e602));
}
param_101 = 0.5f;
let _e606 = rot_f((&param_101));
let _e607 = (*u_2);
param_102 = (((_e606 * _e607) * vec2<f32>(1.1f, 2.6f)) + vec2<f32>(20f, 20f));
let _e611 = noise_f((&param_102));
param_103 = 0.5f;
param_104 = 0.72f;
param_105 = ((_e611 * 0.8f) + (0.2f * _e566));
let _e615 = fsS_f((&param_103), (&param_104), (&param_105));
let _e618 = (*col_4);
(*col_4) = (_e618 * (1f - (0.42f * _e615)));
phi_6653_ = 0i;
loop {
let _e621 = phi_6653_;
if (_e621 < 7i) {
let _e623 = f32(_e621);
param_106 = (_e623 + 1.3f);
let _e625 = hash11_f((&param_106));
param_107 = (_e623 + 31.7f);
let _e627 = hash11_f((&param_107));
let _e630 = ((_e623 * 1.94f) + (_e625 * 0.6f));
let _e633 = vec2<f32>(cos(_e630), sin(_e630));
n_1 = _e633;
let _e634 = (*u_2);
let _e636 = n_1[1u];
let _e639 = n_1[0u];
let _e641 = dot(_e634, vec2<f32>(-(_e636), _e639));
let _e644 = (*u_2);
let _e648 = (_e623 * 37f);
param_108 = (_e641 * 1.9f);
param_109 = _e648;
let _e649 = fsZig_f((&param_108), (&param_109));
param_110 = (_e641 * 8f);
param_111 = (_e648 + 200f);
let _e654 = fsZig_f((&param_110), (&param_111));
let _e656 = (((dot(_e644, _e633) - ((_e627 - 0.5f) * 1.9f)) - (0.13f * _e649)) - (0.028f * _e654));
if ((_e656 < -0.02f) || (_e656 > 0.4f)) {
continue;
}
let _e661 = (_e623 * 3f);
param_112 = vec2<f32>(((_e641 * 0.9f) + _e661), (40f + _e623));
let _e665 = noise_f((&param_112));
param_113 = 0f;
param_114 = 0.5f;
param_115 = ((_e665 * 1.5f) - 0.35f);
let _e668 = fsS_f((&param_113), (&param_114), (&param_115));
param_116 = vec2<f32>(((_e641 * 34f) + (_e656 * 20f)), ((_e656 * 5f) + _e623));
let _e675 = noise_f((&param_116));
let _e676 = fsPx;
param_117 = -(_e676);
let _e678 = fsPx;
param_118 = _e678;
param_119 = _e656;
let _e679 = fsS_f((&param_117), (&param_118), (&param_119));
let _e697 = (0.0012f + ((0.0024f * (0.5f + (0.5f * sin(((_e641 * 5f) + _e661))))) * _e668));
let _e698 = fsPx;
let _e700 = fsPx;
param_120 = (_e697 + _e698);
param_121 = (_e697 - _e700);
param_122 = abs(_e656);
let _e703 = fsS_f((&param_120), (&param_121), (&param_122));
param_123 = (_e623 * 0.16666667f);
let _e706 = band_f((&param_123));
let _e709 = (*ring);
let _e711 = ((0.8f + (0.7f * _e706)) + (3f * _e709));
let _e714 = given.uKind[3i];
let _e719 = given.uPhrase;
let _e728 = mix(vec3<f32>(0.75f, 0.88f, 0.83f), (vec3<f32>(0.1f, 0.1f, 0.1f) + ((_e714 * 1.6f) * _e714)), vec3((clamp((1.4f * _e719), 0f, 1f) * step(0.5f, fract(((_e623 * 0.5f) + 0.25f))))));
let _e729 = (*col_4);
let _e730 = (*glow);
(*col_4) = mix(_e729, ((_e728 * _e730) * _e711), vec3(((((_e679 * exp((-(_e656) * (6f + (12f * _e625))))) * _e668) * (0.25f + (0.75f * _e675))) * 0.6f)));
let _e736 = (*col_4);
let _e737 = (*glow);
(*col_4) = mix(_e736, (((_e728 * _e737) * _e711) * 1.2f), vec3(((_e703 * _e668) * 0.85f)));
continue;
} else {
break;
}
continuing {
phi_6653_ = (_e621 + 1i);
}
}
let _e747 = given.uOwn[4i];
if (_e747 > 0f) {
let _e749 = (*u_2);
let _e750 = (*u_2);
param_124 = (_e750 * 6f);
let _e752 = noise_f((&param_124));
let _e753 = (*u_2);
param_125 = ((_e753 * 6f) + vec2<f32>(30f, 30f));
let _e756 = noise_f((&param_125));
let _e760 = ((_e749 + (vec2<f32>(_e752, _e756) * 0.06f)) * 2.3f);
phi_6657_ = vec2<f32>(0f, 0f);
phi_6656_ = 9f;
phi_6655_ = 9f;
phi_6654_ = -1i;
loop {
let _e763 = phi_6657_;
let _e765 = phi_6656_;
let _e767 = phi_6655_;
let _e769 = phi_6654_;
local_2 = _e767;
local_3 = _e765;
local_4 = _e763;
if (_e769 <= 1i) {
phi_6664_ = _e767;
phi_6663_ = _e765;
phi_6661_ = -1i;
phi_6667_ = _e763;
loop {
let _e772 = phi_6664_;
let _e774 = phi_6663_;
let _e776 = phi_6661_;
let _e778 = phi_6667_;
local_5 = _e778;
local_6 = _e774;
local_7 = _e772;
if (_e776 <= 1i) {
let _e783 = (floor(_e760) + vec2<f32>(f32(_e776), f32(_e769)));
param_126 = (_e783 + vec2<f32>(5f, 5f));
let _e786 = hash22_f((&param_126));
let _e789 = (((_e783 + vec2<f32>(0.15f, 0.15f)) + (_e786 * 0.7f)) - _e760);
let _e790 = dot(_e789, _e789);
if (_e790 < _e774) {
phi_6671_ = _e774;
phi_6670_ = _e790;
phi_6668_ = _e783;
} else {
phi_6671_ = min(_e772, _e790);
phi_6670_ = _e774;
phi_6668_ = _e778;
}
let _e794 = phi_6671_;
let _e796 = phi_6670_;
let _e798 = phi_6668_;
local_8 = _e794;
local_9 = _e796;
local_10 = _e798;
continue;
} else {
break;
}
continuing {
let _e1014 = local_8;
phi_6664_ = _e1014;
let _e1017 = local_9;
phi_6663_ = _e1017;
phi_6661_ = (_e776 + 1i);
let _e1021 = local_10;
phi_6667_ = _e1021;
}
}
continue;
} else {
break;
}
continuing {
let _e1004 = local_5;
phi_6657_ = _e1004;
let _e1007 = local_6;
phi_6656_ = _e1007;
let _e1010 = local_7;
phi_6655_ = _e1010;
phi_6654_ = (_e769 + 1i);
}
}
let _e802 = local_2;
let _e805 = local_3;
let _e807 = (sqrt(_e802) - sqrt(_e805));
let _e809 = local_4;
param_127 = (_e809 + vec2<f32>(3f, 3f));
let _e811 = hash21_f((&param_127));
let _e815 = (*col_4);
(*col_4) = (_e815 * mix(1f, (0.45f + (0.95f * _e811)), _e747));
let _e817 = (*col_4);
let _e818 = (*glow);
param_128 = _e811;
let _e820 = band_f((&param_128));
let _e823 = (*ring);
let _e831 = (*u_2);
param_129 = (_e831 * 30f);
let _e833 = noise_f((&param_129));
(*col_4) = mix(_e817, ((vec3<f32>(0.8f, 0.93f, 0.88f) * _e818) * ((0.9f + (0.6f * _e820)) + (2f * _e823))), vec3((_e747 * (((0.75f * exp((_e807 * -16f))) * (0.4f + (0.6f * _e833))) + (0.2f * exp((_e807 * -5f)))))));
let _e844 = (*col_4);
param_130 = 0i;
let _e845 = fsSq_f((&param_130));
param_131 = 0.035f;
param_132 = 0.01f;
param_133 = _e807;
let _e848 = fsS_f((&param_131), (&param_132), (&param_133));
(*col_4) = mix(_e844, (vec3<f32>(0.004f, 0.012f, 0.014f) + (_e845 * 0.08f)), vec3((_e747 * _e848)));
}
let _e852 = (*u_2);
let _e854 = floor((_e852 * vec2<f32>(4.347826f, 4.347826f)));
param_134 = (_e854 + vec2<f32>(2f, 2f));
let _e856 = hash22_f((&param_134));
h_4 = _e856;
param_135 = (_e854 + vec2<f32>(12f, 12f));
let _e858 = hash22_f((&param_135));
h3_ = _e858;
let _e859 = (_e854 + vec2<f32>(0.5f, 0.5f));
let _e863 = ((_e859 + ((_e856 - vec2<f32>(0.5f, 0.5f)) * 0.42f)) * 0.23f);
k_1 = _e863;
let _e864 = length(_e863);
let _e866 = k_1[1u];
let _e868 = k_1[0u];
param_136 = vec2<f32>(fract((0.25f - (atan2(_e866, (_e868 + 0.00001f)) * 0.15915494f))), clamp((0.12f + (0.62f * _e864)), 0f, 1f));
let _e878 = piece_f((&param_136));
m_2 = _e878;
let _e880 = max(-(_e747), 0f);
let _e881 = (0.5f * _e880);
let _e885 = h3_[0u];
let _e888 = m_2[3u];
param_137 = ((_e854 * 0.45f) + vec2<f32>(5f, 5f));
let _e893 = noise_f((&param_137));
param_138 = (0.56f - _e881);
param_139 = (0.66f - _e881);
param_140 = (((_e885 * 0.75f) + (0.25f * _e888)) + (0.5f * (_e893 - 0.5f)));
let _e897 = fsS_f((&param_138), (&param_139), (&param_140));
if (_e897 > 0f) {
let _e903 = h3_[1u];
let _e905 = h3_[1u];
let _e908 = m_2[3u];
phi_6658_ = 0i;
loop {
let _e915 = phi_6658_;
if (_e915 < 6i) {
let _e917 = f32(_e915);
let _e918 = (*u_2);
param_141 = (_e854 + vec2((_e917 * 3.1f)));
let _e927 = hash22_f((&param_141));
let _e930 = (((_e918 - _e863) - (((_e863 / vec2(max(_e864, 0.05f))) * (_e917 - 2.5f)) * 0.014f)) - ((_e927 - vec2<f32>(0.5f, 0.5f)) * 0.016f));
let _e932 = h_4[0u];
param_142 = ((_e932 * 9f) + _e917);
let _e935 = hash11_f((&param_142));
let _e938 = ((((0.03f + ((0.04f * _e903) * _e905)) * (0.8f + (0.4f * _e908))) * (1f + _e881)) * (0.35f + (0.75f * _e935)));
phi_6659_ = _e938;
if (_e880 > 0f) {
let _e940 = (*u_2);
off = abs(((_e940 - _e930) - (_e859 * 0.23f)));
let _e946 = off[0u];
let _e948 = off[1u];
phi_6659_ = mix(_e938, min(_e938, (0.108f - max(_e946, _e948))), clamp((_e880 * 4f), 0f, 1f));
}
let _e956 = phi_6659_;
let _e958 = (length(_e930) - _e956);
let _e959 = fsPx;
let _e961 = fsPx;
param_143 = _e961;
param_144 = -(_e959);
param_145 = _e958;
let _e962 = fsS_f((&param_143), (&param_144), (&param_145));
let _e963 = (_e962 * _e897);
param_146 = _e878;
let _e964 = fsGlass_f((&param_146));
let _e966 = m_2[3u];
let _e971 = (*glow);
let _e972 = (mix(vec3<f32>(0.82f, 0.95f, 0.9f), (_e964 * 1.3f), vec3((clamp(_e966, 0f, 1f) * 0.4f))) * _e971);
param_147 = 0.014f;
param_148 = 0f;
param_149 = _e958;
let _e973 = fsS_f((&param_147), (&param_148), (&param_149));
let _e979 = (*col_4);
(*col_4) = (_e979 * (1f - (((0.45f * _e973) * (1f - _e963)) * _e897)));
let _e981 = (*col_4);
let _e984 = (*ring);
(*col_4) = mix(_e981, (_e972 * ((0.5f + (0.1f * _e917)) + (0.8f * _e984))), vec3((_e963 * 0.42f)));
let _e991 = (*col_4);
param_150 = 0.006f;
param_151 = 0f;
param_152 = -(_e958);
let _e994 = fsS_f((&param_150), (&param_151), (&param_152));
(*col_4) = mix(_e991, (_e972 * 1.3f), vec3(((_e994 * _e963) * 0.75f)));
continue;
} else {
break;
}
continuing {
phi_6658_ = (_e915 + 1i);
}
}
}
let _e1000 = (*col_4);
return _e1000;
}
fn fsSeg_f(p_5: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, r0_: ptr<function, f32>, r1_: ptr<function, f32>) -> f32 {
let _e499 = (*b_1);
let _e500 = (*a_2);
let _e501 = (_e499 - _e500);
let _e502 = (*p_5);
let _e503 = (*a_2);
let _e508 = clamp((dot((_e502 - _e503), _e501) / dot(_e501, _e501)), 0f, 1f);
let _e509 = (*p_5);
let _e510 = (*a_2);
let _e515 = (*r0_);
let _e516 = (*r1_);
return (length(((_e509 - _e510) - (_e501 * _e508))) - mix(_e515, _e516, _e508));
}
fn fsWader_f(x_5: ptr<function, vec2<f32>>) -> f32 {
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: f32;
var param_172: f32;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: f32;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: f32;
var param_187: f32;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: f32;
let _e536 = given.uTime;
let _e539 = (0.03f * sin((_e536 * 0.31f)));
let _e540 = (*x_5);
param_153 = _e540;
param_154 = vec2<f32>(-0.02f, 0f);
param_155 = vec2<f32>(-0.03f, 0.46f);
param_156 = 0.01f;
param_157 = 0.012f;
let _e541 = fsSeg_f((&param_153), (&param_154), (&param_155), (&param_156), (&param_157));
let _e542 = (*x_5);
param_158 = _e542;
param_159 = vec2<f32>(0.08f, 0f);
param_160 = vec2<f32>(0.06f, 0.22f);
param_161 = 0.01f;
param_162 = 0.01f;
let _e543 = fsSeg_f((&param_158), (&param_159), (&param_160), (&param_161), (&param_162));
let _e545 = (*x_5);
param_163 = _e545;
param_164 = vec2<f32>(0.06f, 0.22f);
param_165 = vec2<f32>(0f, 0.46f);
param_166 = 0.01f;
param_167 = 0.012f;
let _e546 = fsSeg_f((&param_163), (&param_164), (&param_165), (&param_166), (&param_167));
let _e548 = (*x_5);
param_168 = _e548;
param_169 = vec2<f32>(-0.26f, 0.42f);
param_170 = vec2<f32>(0.06f, 0.56f);
param_171 = 0.014f;
param_172 = 0.085f;
let _e549 = fsSeg_f((&param_168), (&param_169), (&param_170), (&param_171), (&param_172));
let _e552 = vec2<f32>((0.09f + _e539), 0.84f);
let _e554 = vec2<f32>((0.17f + _e539), 0.97f);
let _e555 = (*x_5);
param_173 = _e555;
param_174 = vec2<f32>(0.08f, 0.57f);
param_175 = vec2<f32>(0.16f, 0.68f);
param_176 = 0.06f;
param_177 = 0.03f;
let _e556 = fsSeg_f((&param_173), (&param_174), (&param_175), (&param_176), (&param_177));
let _e558 = (*x_5);
param_178 = _e558;
param_179 = vec2<f32>(0.16f, 0.68f);
param_180 = _e552;
param_181 = 0.03f;
param_182 = 0.023f;
let _e559 = fsSeg_f((&param_178), (&param_179), (&param_180), (&param_181), (&param_182));
let _e561 = (*x_5);
param_183 = _e561;
param_184 = _e552;
param_185 = _e554;
param_186 = 0.023f;
param_187 = 0.034f;
let _e562 = fsSeg_f((&param_183), (&param_184), (&param_185), (&param_186), (&param_187));
let _e567 = (*x_5);
param_188 = _e567;
param_189 = _e554;
param_190 = (_e554 + vec2<f32>(0.24f, (-0.05f - _e539)));
param_191 = 0.026f;
param_192 = 0.002f;
let _e568 = fsSeg_f((&param_188), (&param_189), (&param_190), (&param_191), (&param_192));
return min(min(min(min(min(min(min(_e541, _e543), _e546), _e549), _e556), _e559), _e562), _e568);
}
fn fsInk_f(d: ptr<function, f32>) -> f32 {
var param_193: f32;
var param_194: f32;
var param_195: f32;
let _e498 = fsBlur;
let _e500 = fsBlur;
param_193 = _e500;
param_194 = -(_e498);
let _e501 = (*d);
param_195 = _e501;
let _e502 = fsS_f((&param_193), (&param_194), (&param_195));
return _e502;
}
fn fsTree_f(x_6: ptr<function, vec2<f32>>, H: ptr<function, f32>, h_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var q_1: vec2<f32>;
var param_196: f32;
var phi_6616_: f32;
var phi_6615_: f32;
var phi_6614_: f32;
var phi_6613_: i32;
var phi_6619_: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e499 = (*x_6);
let _e500 = (*H);
q_1 = (_e499 / vec2(_e500));
let _e504 = (*h_5)[0u];
let _e508 = q_1[1u];
let _e510 = q_1[1u];
let _e512 = q_1[1u];
let _e515 = (*h_5)[1u];
let _e522 = q_1[0u];
q_1[0u] = (_e522 + (((((_e504 - 0.5f) * 0.6f) * _e508) * _e510) + (0.02f * sin(((_e512 * 9f) + (_e515 * 20f))))));
let _e524 = (*h_5)[1u];
param_196 = (-0.36f - (0.22f * _e524));
let _e527 = rot_f((&param_196));
let _e528 = (*h_5)[0u];
let _e530 = (0.34f + (0.16f * _e528));
phi_6616_ = 1f;
phi_6615_ = 9f;
phi_6614_ = 9f;
phi_6613_ = 0i;
loop {
let _e532 = phi_6616_;
let _e534 = phi_6615_;
let _e536 = phi_6614_;
let _e538 = phi_6613_;
local_11 = _e536;
local_12 = _e534;
if (_e538 < 6i) {
let _e540 = q_1[1u];
let _e542 = clamp((_e540 / _e530), 0f, 1f);
let _e543 = q_1[0u];
let _e544 = q_1[1u];
let _e555 = q_1[0u];
let _e556 = (*h_5)[0u];
let _e565 = q_1[1u];
q_1 = ((_e527 * 1.36f) * vec2<f32>(abs((_e555 + (0.05f * sin(((_e556 * 40f) + (f32(_e538) * 2f)))))), (_e565 - _e530)));
let _e569 = (_e532 * 1.36f);
local_13 = _e569;
local_15 = min(_e536, (((length(vec2<f32>(_e543, (_e544 - (_e542 * _e530)))) - 0.026f) + (0.007f * _e542)) / _e532));
phi_6619_ = _e534;
if (_e538 > 2i) {
let _e571 = q_1;
phi_6619_ = min(_e534, ((length((_e571 - vec2<f32>(0f, 0.1f))) - 0.18f) / _e569));
}
let _e578 = phi_6619_;
local_14 = _e578;
continue;
} else {
break;
}
continuing {
let _e589 = local_13;
phi_6616_ = _e589;
let _e592 = local_14;
phi_6615_ = _e592;
let _e595 = local_15;
phi_6614_ = _e595;
phi_6613_ = (_e538 + 1i);
}
}
let _e581 = local_11;
let _e583 = local_12;
let _e585 = (*H);
return (vec2<f32>(_e581, _e583) * _e585);
}
fn fsBank_f(sky: ptr<function, vec3<f32>>, q_2: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, az: ptr<function, f32>, lit: ptr<function, f32>) -> vec3<f32> {
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: i32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var h_6: vec2<f32>;
var param_212: vec2<f32>;
var a_3: vec4<f32>;
var param_213: vec2<f32>;
var b_2: vec4<f32>;
var param_214: vec2<f32>;
var c_7: vec4<f32>;
var param_215: vec2<f32>;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var x_7: vec2<f32>;
var t: vec2<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec4<f32>;
var param_226: f32;
var bx: vec2<f32>;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var h_7: vec2<f32>;
var param_233: vec2<f32>;
var h2_1: vec2<f32>;
var param_234: vec2<f32>;
var m_3: vec4<f32>;
var param_235: vec2<f32>;
var param_236: vec4<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: vec2<f32>;
var param_243: f32;
var phi_6623_: vec3<f32>;
var phi_6621_: i32;
var phi_1671_: bool;
var phi_6631_: vec3<f32>;
var phi_1791_: bool;
var local_16: vec3<f32>;
var phi_6626_: vec3<f32>;
var phi_6625_: vec3<f32>;
var phi_6624_: i32;
var phi_6632_: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
let _e556 = (*sky);
let _e559 = given.uOwn[2i];
let _e561 = max(-(_e559), 0f);
let _e562 = max(_e559, 0f);
let _e563 = (*r_1);
let _e564 = (1f - _e563);
let _e565 = (*az);
let _e568 = fract((0.25f - (_e565 * 0.15915494f)));
if (_e564 > 0.86f) {
return _e556;
}
let _e570 = (*q_2);
let _e571 = (*r_1);
let _e574 = (_e570 / vec2(max(_e571, 0.001f)));
param_197 = 0.03f;
param_198 = 0.075f;
param_199 = abs((_e568 - 0.541f));
let _e577 = fsS_f((&param_197), (&param_198), (&param_199));
param_200 = ((_e574 * 44f) + vec2((_e564 * 24f)));
let _e582 = noise_f((&param_200));
param_201 = ((_e574 * 3.4f) + vec2<f32>(4f, 4f));
let _e585 = noise_f((&param_201));
param_202 = (_e574 * 15f);
let _e589 = noise_f((&param_202));
let _e603 = (*lit);
let _e604 = (0.5f * _e603);
let _e610 = (*lit);
let _e614 = fsNight;
param_203 = 2i;
let _e618 = fsSq_f((&param_203));
let _e620 = fsDusk;
param_204 = 0.15f;
param_205 = 0f;
param_206 = _e564;
let _e624 = fsS_f((&param_204), (&param_205), (&param_206));
let _e626 = given.uSpace;
let _e632 = fsBlur;
let _e634 = fsBlur;
param_207 = (0.008f + _e632);
param_208 = -(_e634);
param_209 = (_e564 - ((((((0.09f + (0.14f * _e585)) + (0.045f * _e589)) + (0.03f * _e582)) * (0.4f + (0.6f * _e577))) * (1f + (0.8f * _e562))) - (0.3f * _e561)));
let _e637 = fsS_f((&param_207), (&param_208), (&param_209));
let _e641 = (_e568 * 14f);
let _e643 = (*q_2);
param_210 = (_e643 * 46f);
let _e645 = noise_f((&param_210));
let _e647 = (*q_2);
param_211 = ((_e647 * 88f) + vec2<f32>(3f, 3f));
let _e650 = noise_f((&param_211));
let _e652 = ((_e645 * 0.6f) + (_e650 * 0.4f));
phi_6623_ = mix(_e556, mix(mix(vec3<f32>(0.008f, 0.04f, 0.016f), vec3<f32>(0.04f, 0.12f, 0.05f), vec3((_e582 * (_e582 + _e604)))), (((vec3<f32>(0.3f, 0.4f, 0.28f) * (0.45f + (0.7f * _e610))) * (1f - (0.85f * _e614))) * mix(vec3<f32>(1f, 1f, 1f), (_e618 * 1.1f), vec3(_e620))), vec3((_e624 * (0.35f + (0.5f * _e626))))), vec3((_e637 * 0.97f)));
phi_6621_ = -1i;
loop {
let _e654 = phi_6623_;
let _e656 = phi_6621_;
local_16 = _e654;
local_18 = _e654;
if (_e656 <= 1i) {
let _e659 = (floor(_e641) + f32(_e656));
let _e663 = (_e659 - (floor((_e659 / 14f)) * 14f));
param_212 = vec2<f32>(_e663, 3f);
let _e665 = hash22_f((&param_212));
h_6 = _e665;
let _e668 = h_6[0u];
let _e670 = ((_e659 + 0.25f) + (_e668 * 0.5f));
let _e672 = fract((_e670 * 0.071428575f));
param_213 = vec2<f32>(_e672, 0.18f);
let _e674 = piece_f((&param_213));
a_3 = _e674;
param_214 = vec2<f32>(_e672, 0.31f);
let _e676 = piece_f((&param_214));
b_2 = _e676;
param_215 = vec2<f32>(_e672, 0.47f);
let _e678 = piece_f((&param_215));
c_7 = _e678;
let _e680 = a_3[3u];
let _e682 = b_2[3u];
let _e684 = c_7[3u];
let _e686 = max(_e680, max(_e682, _e684));
let _e690 = (_e663 - (floor((_e663 / 3f)) * 3f));
let _e705 = h_6[1u];
let _e707 = h_6[1u];
let _e711 = given.uEnergy;
param_216 = 0.05f;
param_217 = 0.14f;
param_218 = abs((_e672 - 0.541f));
let _e718 = fsS_f((&param_216), (&param_217), (&param_218));
let _e724 = (1f - _e561);
let _e726 = max((((((0.17f + ((0.2f * _e705) * _e707)) + ((0.13f + (0.16f * _e711)) * _e686)) * (0.2f + (0.8f * _e718))) * (1f + _e562)) * _e724), 0.002f);
let _e727 = (_e670 - _e641);
let _e730 = (*r_1);
let _e734 = vec2<f32>(((_e727 * 0.44879898f) * mix(_e730, 1f, 0.4f)), (0.99f - _e563));
x_7 = _e734;
let _e736 = x_7[0u];
let _e739 = (abs(_e736) > (_e726 * 1.25f));
phi_1671_ = _e739;
if !(_e739) {
phi_1671_ = (_e564 > (_e726 * 1.9f));
}
let _e744 = phi_1671_;
if _e744 {
phi_6631_ = _e654;
continue;
}
param_219 = _e734;
param_220 = _e726;
param_221 = _e665;
let _e745 = fsTree_f((&param_219), (&param_220), (&param_221));
let _e746 = x_7[0u];
t = (_e745 + (vec2<f32>(0.3f, 0.8f) * max((abs(_e746) - 0.28f), 0f)));
let _e752 = fsBlur;
let _e754 = fsBlur;
let _e757 = t[1u];
param_222 = (0.012f + _e752);
param_223 = (-0.012f - _e754);
param_224 = (_e757 + ((_e652 - 0.6f) * 0.16f));
let _e761 = fsS_f((&param_222), (&param_223), (&param_224));
let _e763 = (*lit);
let _e764 = (*lit);
param_225 = (((_e674 * select(1f, 6f, (_e690 < 0.5f))) + (_e676 * select(1f, 6f, ((_e690 > 0.5f) && (_e690 < 1.5f))))) + (_e678 * select(1f, 6f, (_e690 > 1.5f))));
let _e769 = fsGlass_f((&param_225));
let _e776 = (*sky)[1u];
let _e787 = (*lit);
let _e792 = t[0u];
param_226 = (_e792 - 0.0012f);
let _e794 = fsInk_f((&param_226));
phi_6631_ = mix(mix(_e654, mix(mix(vec3<f32>(0.012f, 0.045f, 0.016f), vec3<f32>(0.2f, 0.25f, 0.03f), vec3(((_e763 * _e764) * _e652))), (((_e769 * (0.08f + ((0.92f * _e652) * _e652))) * 1.25f) * (0.35f + (0.65f * _e776))), vec3(clamp((_e686 * 3f), 0f, 1f))), vec3(((_e761 * _e724) * 0.94f))), (vec3<f32>(0.012f, 0.02f, 0.016f) + (vec3<f32>(1f, 0.7f, 0.4f) * (0.05f * _e787))), vec3((_e794 * _e724)));
continue;
} else {
break;
}
continuing {
let _e799 = phi_6631_;
phi_6623_ = _e799;
phi_6621_ = (_e656 + 1i);
}
}
let _e801 = (*az);
let _e803 = (*r_1);
let _e808 = (vec2<f32>(((_e801 + 1.83f) * mix(_e803, 1f, 0.5f)), (0.988f - _e563)) * vec2<f32>(2.7777777f, 2.7777777f));
bx = _e808;
let _e810 = bx[0u];
let _e812 = (abs(_e810) < 0.6f);
phi_1791_ = _e812;
if _e812 {
let _e814 = bx[1u];
phi_1791_ = (_e814 < 1.1f);
}
let _e817 = phi_1791_;
let _e960 = local_18;
phi_6626_ = _e960;
if _e817 {
param_227 = _e808;
let _e818 = fsWader_f((&param_227));
param_228 = (_e818 * 0.36f);
let _e820 = fsInk_f((&param_228));
let _e825 = local_16;
phi_6626_ = mix(_e825, vec3<f32>(0.02f, 0.03f, 0.03f), vec3((_e820 * (1f - _e561))));
}
let _e828 = phi_6626_;
let _e829 = (_e568 * 132f);
param_229 = ((_e574 * 2.1f) + vec2<f32>(9f, 9f));
let _e833 = noise_f((&param_229));
param_230 = 0.35f;
param_231 = 0.75f;
param_232 = _e833;
let _e834 = fsS_f((&param_230), (&param_231), (&param_232));
phi_6625_ = _e828;
phi_6624_ = -2i;
loop {
let _e836 = phi_6625_;
let _e838 = phi_6624_;
local_17 = _e836;
if (_e838 <= 2i) {
let _e841 = (floor(_e829) + f32(_e838));
let _e845 = (_e841 - (floor((_e841 / 132f)) * 132f));
param_233 = vec2<f32>(_e845, 11f);
let _e847 = hash22_f((&param_233));
h_7 = _e847;
param_234 = vec2<f32>(_e845, 23f);
let _e849 = hash22_f((&param_234));
h2_1 = _e849;
let _e851 = h_7[0u];
let _e852 = (_e841 + _e851);
let _e856 = h2_1[0u];
param_235 = vec2<f32>(fract((_e852 * 0.007575758f)), select(0.86f, 0.69f, (_e856 > 0.5f)));
let _e860 = piece_f((&param_235));
m_3 = _e860;
let _e862 = h_7[1u];
let _e869 = given.uEnergy;
let _e872 = m_3[3u];
let _e875 = h2_1[1u];
let _e880 = (1f - _e561);
let _e882 = max(((((0.06f + (0.18f * _e862)) * (0.45f + (0.75f * _e834))) + (((0.3f * _e869) * _e872) * (0.4f + (0.6f * _e875)))) * _e880), 0.002f);
let _e883 = (_e564 / _e882);
let _e884 = h2_1[1u];
let _e891 = given.uTime;
let _e898 = (_e852 - _e829);
let _e901 = (*r_1);
let _e903 = (((_e898 * 0.047599893f) * _e901) + ((((((_e884 - 0.5f) * 0.6f) * _e883) * _e883) * _e882) + ((0.006f * sin(((_e891 * 0.5f) + _e845))) * _e883)));
param_236 = _e860;
let _e911 = fsGlass_f((&param_236));
let _e912 = m_3[3u];
param_237 = 0.35f;
param_238 = 1f;
param_239 = _e883;
let _e915 = fsS_f((&param_237), (&param_238), (&param_239));
let _e918 = mix(vec3<f32>(0.015f, 0.035f, 0.02f), _e911, vec3((clamp((_e912 * 1.1f), 0f, 1f) * _e915)));
param_240 = max((abs(_e903) - (0.0055f * (1f - (_e883 * 0.92f)))), (_e564 - _e882));
let _e919 = fsInk_f((&param_240));
let _e923 = mix(_e836, _e918, vec3(((_e919 * 0.95f) * _e880)));
let _e924 = h2_1[0u];
phi_6632_ = _e923;
if (_e924 > 0.72f) {
param_241 = ((length((vec2<f32>(_e903, (_e564 - (_e882 * 0.88f))) * vec2<f32>(133.33334f, 38.461536f))) - 1f) * 0.0075f);
let _e934 = fsInk_f((&param_241));
phi_6632_ = mix(_e923, (vec3<f32>(0.05f, 0.03f, 0.02f) + _e918), vec3((_e934 * _e880)));
}
let _e939 = phi_6632_;
local_19 = _e939;
continue;
} else {
break;
}
continuing {
let _e963 = local_19;
phi_6625_ = _e963;
phi_6624_ = (_e838 + 1i);
}
}
param_242 = (_e574 * 30f);
let _e943 = noise_f((&param_242));
param_243 = ((0.982f - _e563) - (0.02f * _e943));
let _e946 = fsInk_f((&param_243));
let _e950 = local_17;
return mix(_e950, vec3<f32>(0.02f, 0.04f, 0.025f), vec3((_e946 * 0.9f)));
}
fn fsPassing_f(col_5: ptr<function, vec3<f32>>, q_3: ptr<function, vec2<f32>>, u_3: ptr<function, vec2<f32>>, slope_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var x_8: vec2<f32>;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var x_9: vec2<f32>;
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
var param_258: f32;
var param_259: f32;
var param_260: f32;
var phi_6640_: i32;
var phi_6641_: i32;
let _e518 = given.uTime;
let _e520 = fract((_e518 * 0.03846154f));
phi_6640_ = 0i;
loop {
let _e522 = phi_6640_;
if (_e522 < 3i) {
let _e524 = f32(_e522);
param_244 = -0.2f;
let _e534 = rot_f((&param_244));
let _e535 = (*q_3);
let _e541 = ((_e534 * (_e535 - vec2<f32>(mix(-1.3f, 1.3f, fract((_e520 + (_e524 * 0.035f)))), ((0.16f - (0.15f * _e524)) + (0.2f * _e520))))) / vec2((0.15f - (0.025f * _e524))));
x_8 = _e541;
let _e543 = x_8[0u];
let _e544 = abs(_e543);
let _e558 = x_8[1u];
let _e571 = (*col_5);
let _e572 = fsPx;
let _e575 = fsPx;
param_245 = _e575;
param_246 = -(_e572);
param_247 = (min(max((abs((_e558 + ((((0.1f + (0.22f * sin(((_e518 * 1.7f) + (_e524 * 2f))))) * _e544) * (1.3f - _e544)) + ((0.22f * _e544) * _e544)))) - (0.12f * (1f - _e544))), (_e544 - 1f)), (length(((_e541 * vec2<f32>(2.4f, 1f)) - vec2<f32>(0f, 0.05f))) - 0.24f)) * 0.09f);
let _e576 = fsS_f((&param_245), (&param_246), (&param_247));
let _e578 = given.uPhrase;
(*col_5) = mix(_e571, vec3<f32>(0.07f, 0.09f, 0.1f), vec3((_e576 * clamp((_e578 * 2.2f), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_6640_ = (_e522 + 1i);
}
}
phi_6641_ = 0i;
loop {
let _e586 = phi_6641_;
if (_e586 < 3i) {
let _e588 = f32(_e586);
let _e602 = (*slope_1);
param_248 = ((_e588 * 2f) + (_e518 * 0.02f));
let _e608 = rot_f((&param_248));
let _e609 = (*u_3);
let _e615 = ((_e608 * (_e609 - (vec2<f32>((0.02f + (0.5f * sin(((_e518 * 0.017f) + (_e588 * 2.4f))))), (-0.06f + (0.42f * cos(((_e518 * 0.013f) + (_e588 * 1.7f)))))) - (_e602 * 0.5f)))) / vec2((0.074f - (0.012f * _e588))));
x_9 = _e615;
if (dot(_e615, _e615) > 4f) {
continue;
}
let _e619 = x_9[0u];
let _e621 = x_9[0u];
let _e625 = x_9[1u];
x_9[1u] = (_e625 + (((0.14f * _e619) * _e621) - 0.07f));
let _e627 = x_9[0u];
let _e628 = x_9[0u];
let _e631 = clamp((1f - (_e627 * _e628)), 0f, 1f);
let _e633 = x_9[0u];
let _e637 = x_9[1u];
let _e640 = ((abs(_e637) - ((0.44f * _e631) * (1f + (0.4f * _e633)))) * 0.06f);
param_249 = 0.02f;
param_250 = 0f;
param_251 = _e640;
let _e641 = fsS_f((&param_249), (&param_250), (&param_251));
let _e645 = (*col_5);
(*col_5) = (_e645 * (1f - ((0.35f * _e641) * _e631)));
param_252 = 0.006f;
param_253 = 0f;
param_254 = abs((_e640 - 0.012f));
let _e649 = fsS_f((&param_252), (&param_253), (&param_254));
let _e652 = (*col_5);
(*col_5) = (_e652 + vec3(((0.18f * _e649) * _e631)));
let _e657 = given.uKind[3i];
let _e661 = given.uPhrase;
let _e666 = x_9[1u];
let _e672 = x_9[0u];
if (abs(_e672) < 1f) {
let _e675 = (*col_5);
let _e676 = x_9[1u];
param_255 = 0.06f;
param_256 = 0.02f;
param_257 = abs(_e676);
let _e678 = fsS_f((&param_255), (&param_256), (&param_257));
let _e682 = fsPx;
let _e684 = fsPx;
param_258 = _e684;
param_259 = -(_e682);
param_260 = _e640;
let _e685 = fsS_f((&param_258), (&param_259), (&param_260));
(*col_5) = mix(_e675, ((mix(vec3<f32>(0.42f, 0.2f, 0.03f), ((_e657 * _e657) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((0.25f + (0.7f * _e661)))) * ((0.55f + (0.5f * _e666)) + (0.5f * _e661))) * (1f - (0.5f * _e678))), vec3(_e685));
}
continue;
} else {
break;
}
continuing {
phi_6641_ = (_e586 + 1i);
}
}
let _e689 = (*col_5);
return _e689;
}
fn fbm_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_261: vec2<f32>;
var param_262: f32;
var phi_6610_: f32;
var phi_6609_: f32;
var phi_6608_: i32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
phi_6610_ = 0.5f;
phi_6609_ = 0f;
phi_6608_ = 0i;
loop {
let _e498 = phi_6610_;
let _e500 = phi_6609_;
let _e502 = phi_6608_;
local_20 = _e500;
if (_e502 < 5i) {
let _e504 = (*p_6);
param_261 = _e504;
let _e505 = noise_f((&param_261));
param_262 = 0.5f;
let _e508 = rot_f((&param_262));
let _e509 = (*p_6);
(*p_6) = (((_e508 * _e509) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_21 = (_e498 * 0.5f);
local_22 = (_e500 + (_e498 * _e505));
continue;
} else {
break;
}
continuing {
let _e519 = local_21;
phi_6610_ = _e519;
let _e522 = local_22;
phi_6609_ = _e522;
phi_6608_ = (_e502 + 1i);
}
}
let _e516 = local_20;
return _e516;
}
fn fsSky_f(q_4: ptr<function, vec2<f32>>, r_2: ptr<function, f32>) -> vec3<f32> {
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: i32;
var param_275: i32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: i32;
var param_280: f32;
var h_8: vec2<f32>;
var param_281: vec2<f32>;
var param_282: i32;
var param_283: i32;
var param_284: i32;
var param_285: vec2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: i32;
var phi_6611_: vec3<f32>;
var phi_6612_: vec3<f32>;
let _e524 = (*q_4);
let _e525 = (*r_2);
let _e527 = (*r_2);
let _e531 = ((_e524 * (1f + ((1.3f * _e525) * _e527))) * 1.5f);
let _e533 = given.uTravel;
let _e536 = given.uTime;
let _e539 = ((vec2<f32>(0.016f, 0.007f) * _e533) + vec2<f32>((0.003f * _e536), 0f));
param_263 = (_e531 + _e539);
let _e541 = fbm_f((&param_263));
param_264 = (((_e531 * 1.1f) - (_e539 * 0.6f)) + vec2<f32>(8f, 8f));
let _e546 = noise_f((&param_264));
let _e547 = (_e546 - 0.5f);
param_265 = 0.38f;
param_266 = 0.6f;
param_267 = (_e541 + (0.2f * _e547));
let _e550 = fsS_f((&param_265), (&param_266), (&param_267));
param_268 = 0.44f;
param_269 = 0.72f;
param_270 = (_e541 + (0.15f * _e547));
let _e553 = fsS_f((&param_268), (&param_269), (&param_270));
let _e554 = (*q_4);
let _e555 = fsSun;
let _e557 = (*q_4);
let _e558 = fsSun;
let _e560 = dot((_e554 - _e555), (_e557 - _e558));
let _e563 = exp((_e560 * -5f));
param_271 = 0.1f;
param_272 = 1f;
let _e564 = (*r_2);
param_273 = _e564;
let _e565 = fsS_f((&param_271), (&param_272), (&param_273));
let _e575 = mix(mix(vec3<f32>(0.2f, 0.4f, 0.47f), vec3<f32>(0.5f, 0.6f, 0.54f), vec3(_e565)), mix(vec3<f32>(0.9f, 0.92f, 0.86f), vec3<f32>(0.36f, 0.46f, 0.5f), vec3((_e553 * (1f - (0.7f * _e563))))), vec3((_e550 * 0.85f)));
let _e576 = fsDusk;
phi_6611_ = _e575;
if (_e576 > 0f) {
param_274 = 1i;
let _e578 = fsSq_f((&param_274));
param_275 = 2i;
let _e581 = fsSq_f((&param_275));
let _e584 = (*r_2);
let _e586 = (*q_4);
let _e587 = fsSun;
param_276 = 0f;
param_277 = 1f;
param_278 = ((_e584 * 0.75f) + (0.35f * dot(_e586, normalize(_e587))));
let _e592 = fsS_f((&param_276), (&param_277), (&param_278));
let _e594 = mix(((_e578 * 0.7f) + vec3<f32>(0.03f, 0.03f, 0.03f)), ((_e581 * 1.5f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(_e592));
param_279 = 3i;
let _e596 = fsSq_f((&param_279));
let _e609 = fsDusk;
phi_6611_ = mix(_e575, mix(_e594, mix((_e594 * 0.45f), ((_e596 * 1.5f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(clamp(((_e563 * 1.6f) + (0.35f * (_e546 - 0.3f))), 0f, 1f))), vec3((_e550 * 0.75f))), vec3(_e609));
}
let _e613 = phi_6611_;
let _e614 = fsNight;
phi_6612_ = _e613;
if (_e614 > 0f) {
param_280 = 0.7f;
let _e616 = rot_f((&param_280));
let _e617 = (*q_4);
let _e619 = ((_e616 * _e617) * 15f);
let _e620 = floor(_e619);
param_281 = (_e620 + vec2<f32>(60f, 60f));
let _e622 = hash22_f((&param_281));
h_8 = _e622;
let _e623 = (*q_4);
let _e624 = fsSun;
let _e627 = length((_e623 - (_e624 * 0.75f)));
let _e631 = (((_e619 - _e620) - vec2<f32>(0.1f, 0.1f)) - (_e622 * 0.8f));
let _e635 = h_8[0u];
let _e641 = h_8[1u];
param_282 = 1i;
let _e645 = fsSq_f((&param_282));
param_283 = 2i;
let _e648 = fsSq_f((&param_283));
let _e651 = (*r_2);
let _e652 = (*r_2);
param_284 = 3i;
let _e657 = fsSq_f((&param_284));
let _e672 = given.uHigh;
let _e679 = given.uKind[3i];
let _e682 = (*q_4);
param_285 = (_e682 * 22f);
let _e684 = noise_f((&param_285));
let _e689 = fsBlur;
let _e691 = fsBlur;
param_286 = (0.105f + _e689);
param_287 = (0.1f - _e691);
param_288 = _e627;
let _e693 = fsS_f((&param_286), (&param_287), (&param_288));
param_289 = 3i;
let _e699 = fsSq_f((&param_289));
let _e705 = given.uHits;
let _e713 = fsNight;
phi_6612_ = mix(_e613, (mix(((mix(((_e645 * 0.1f) + vec3<f32>(0.006f, 0.009f, 0.014f)), ((_e648 * 0.22f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((_e651 * _e652))) + (((vec3<f32>(0.3f, 0.3f, 0.3f) + _e657) * (_e550 * 0.05f)) * (0.4f + (2f * exp(((-(_e627) * _e627) * 8f)))))) + (((vec3<f32>(0.9f, 0.95f, 1f) * ((exp((-(dot(_e631, _e631)) * (160f - (100f * _e635)))) * pow(_e641, 6f)) * 2f)) * (1f - _e550)) * (0.7f + (0.8f * _e672)))), ((((_e679 * 0.5f) + vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.75f + (0.35f * _e684))) * 1.3f), vec3((_e693 * (1f - (0.6f * _e553))))) + ((vec3<f32>(0.2f, 0.2f, 0.2f) + _e699) * ((0.35f * exp((_e627 * -6f))) + ((0.5f * _e705) * exp((_e627 * -3f)))))), vec3(_e713));
}
let _e717 = phi_6612_;
let _e720 = given.uPad;
let _e724 = fsNight;
let _e731 = given.uTone;
return ((_e717 + (((vec3<f32>(1f, 0.78f, 0.44f) * _e563) * (0.45f + (0.5f * _e720))) * (1f - _e724))) * ((0.86f + (0.4f * _e720)) + (0.16f * (_e731 - 0.5f))));
}
fn fsStones_f(col_6: ptr<function, vec3<f32>>, b_3: ptr<function, vec2<f32>>, cell_1: ptr<function, f32>, seed_1: ptr<function, f32>, soft: ptr<function, f32>) -> vec3<f32> {
var h_9: vec2<f32>;
var param_290: vec2<f32>;
var h2_2: vec2<f32>;
var param_291: vec2<f32>;
var q_5: vec2<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: vec2<f32>;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
let _e515 = (*b_3);
let _e516 = (*cell_1);
let _e518 = (_e515 / vec2(_e516));
let _e519 = floor(_e518);
let _e520 = (*seed_1);
param_290 = (_e519 + vec2(_e520));
let _e523 = hash22_f((&param_290));
h_9 = _e523;
let _e524 = (*seed_1);
param_291 = ((_e519 + vec2(_e524)) + vec2<f32>(7.7f, 7.7f));
let _e528 = hash22_f((&param_291));
h2_2 = _e528;
let _e530 = h2_2[0u];
param_292 = (_e530 * 6f);
let _e532 = rot_f((&param_292));
let _e540 = h_9[0u];
let _e544 = h2_2[1u];
let _e549 = ((_e532 * ((fract(_e518) - vec2<f32>(0.5f, 0.5f)) - ((_e523 - vec2<f32>(0.5f, 0.5f)) * 0.24f))) / (vec2<f32>(1f, (0.62f + (0.38f * _e544))) * (0.15f + (0.23f * _e540))));
q_5 = _e549;
let _e552 = q_5[1u];
let _e554 = q_5[0u];
let _e559 = h_9[1u];
let _e565 = (length(_e549) * (1f + (0.1f * sin(((atan2(_e552, (_e554 + 0.00001f)) * 3f) + (_e559 * 9f))))));
let _e570 = h2_2[1u];
let _e571 = h2_2[1u];
let _e575 = h_9[1u];
let _e577 = h_9[1u];
param_293 = 1.6f;
param_294 = 0.9f;
param_295 = _e565;
let _e581 = fsS_f((&param_293), (&param_294), (&param_295));
let _e584 = (*col_6);
(*col_6) = (_e584 * (1f - (0.55f * _e581)));
param_296 = (_e518 * 11f);
let _e589 = noise_f((&param_296));
let _e594 = (*col_6);
let _e595 = (*soft);
let _e597 = (*soft);
param_297 = (1f + _e595);
param_298 = (0.9f - _e597);
param_299 = _e565;
let _e599 = fsS_f((&param_297), (&param_298), (&param_299));
param_300 = 0.1f;
param_301 = 0.4f;
let _e600 = h2_2[0u];
param_302 = _e600;
let _e601 = fsS_f((&param_300), (&param_301), (&param_302));
return mix(_e594, ((mix(vec3<f32>(0.06f, 0.105f, 0.07f), vec3<f32>(0.24f, 0.215f, 0.12f), vec3((_e570 * _e571))) * (0.55f + ((0.8f * _e575) * _e577))) * ((0.2f + (0.8f * sqrt(max((1f - (_e565 * _e565)), 0f)))) * (0.7f + (0.6f * _e589)))), vec3((_e599 * (0.45f + (0.55f * _e601)))));
}
fn fsMirror_f(u_4: ptr<function, vec2<f32>>, slope_2: ptr<function, vec2<f32>>, ru_1: ptr<function, f32>) -> vec3<f32> {
var b_4: vec2<f32>;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: vec3<f32>;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: vec3<f32>;
var param_314: vec2<f32>;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: vec2<f32>;
var param_319: vec2<f32>;
var param_320: i32;
var param_321: vec2<f32>;
var param_322: vec3<f32>;
var param_323: vec2<f32>;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: i32;
var param_328: i32;
var param_329: i32;
param_303 = 0.6f;
let _e525 = rot_f((&param_303));
let _e526 = (*u_4);
let _e527 = (*slope_2);
let _e531 = ((_e525 * (_e526 - (_e527 * 1.3f))) * 1.9f);
let _e532 = (_e531 + vec2<f32>(3f, 3f));
b_4 = _e532;
param_304 = (_e532 * 1.3f);
let _e534 = noise_f((&param_304));
let _e535 = (*ru_1);
let _e537 = (0.06f + (0.07f * _e535));
let _e540 = (vec3<f32>(0.045f, 0.065f, 0.04f) * (0.4f + (0.8f * _e534)));
param_305 = _e540;
param_306 = (_e531 + vec2<f32>(8f, 8f));
param_307 = 0.19f;
param_308 = 4f;
param_309 = _e537;
let _e542 = fsStones_f((&param_305), (&param_306), (&param_307), (&param_308), (&param_309));
param_310 = 0.2f;
param_311 = 0.6f;
param_312 = _e534;
let _e543 = fsS_f((&param_310), (&param_311), (&param_312));
let _e546 = (_e537 * 0.5f);
param_313 = mix(_e540, _e542, vec3(_e543));
param_314 = _e532;
param_315 = 0.43f;
param_316 = 1f;
param_317 = _e546;
let _e547 = fsStones_f((&param_313), (&param_314), (&param_315), (&param_316), (&param_317));
let _e548 = (*ru_1);
let _e553 = given.uSpace;
let _e556 = exp((-(max((_e548 - 1f), 0f)) * mix(2f, 1.1f, _e553)));
let _e557 = fsClear;
if (_e557 > 0f) {
let _e561 = b_4[1u];
let _e564 = given.uTime;
let _e569 = b_4[0u];
let _e576 = ((_e532 * 1.7f) + (vec2<f32>(sin(((_e561 * 2f) + (_e564 * 0.25f))), sin(((_e569 * 2.3f) - (_e564 * 0.21f)))) * 0.25f));
param_318 = ((_e576 * 1.6f) + vec2((_e564 * 0.05f)));
let _e581 = noise_f((&param_318));
param_319 = (((_e576 * 2.7f) - vec2((_e564 * 0.07f))) + vec2<f32>(9f, 9f));
let _e592 = noise_f((&param_319));
let _e602 = given.uKind[0i];
param_320 = 2i;
let _e604 = fsSq_f((&param_320));
param_321 = (_e532 * vec2<f32>(3f, 7f));
let _e609 = noise_f((&param_321));
let _e614 = given.uDrone;
let _e618 = fsNight;
let _e623 = (((((_e602 * 0.35f) + (_e604 * 0.3f)) + vec3<f32>(0.12f, 0.12f, 0.12f)) * (0.55f + (0.3f * _e609))) * (0.7f + (((0.9f + (0.5f * _e614)) * (pow((1f - abs(((2f * _e581) - 1f))), 5f) + (0.7f * pow((1f - abs(((2f * _e592) - 1f))), 5f)))) * (1f - (0.8f * _e618)))));
param_322 = _e623;
param_323 = _e532;
param_324 = 0.43f;
param_325 = 1f;
param_326 = _e546;
let _e624 = fsStones_f((&param_322), (&param_323), (&param_324), (&param_325), (&param_326));
let _e626 = fsClear;
let _e628 = mix(_e547, mix(_e623, _e624, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e626));
param_327 = 0i;
let _e633 = fsSq_f((&param_327));
let _e642 = fsNight;
let _e646 = fsClear;
return mix(mix(vec3<f32>(0.004f, 0.02f, 0.013f), (_e628 * vec3<f32>(0.75f, 1.15f, 0.8f)), vec3((_e556 * 0.95f))), (mix(((_e633 * 0.75f) + vec3<f32>(0.02f, 0.02f, 0.02f)), (_e628 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e602 * 0.7f))), vec3((_e556 * 0.9f))) * (1f - (0.7f * _e642))), vec3(_e646));
}
let _e649 = fsPeat;
if (_e649 > 0f) {
param_328 = 0i;
let _e655 = fsSq_f((&param_328));
param_329 = 2i;
let _e658 = fsSq_f((&param_329));
let _e666 = given.uKind[2i];
let _e670 = fsPeat;
return mix(mix(vec3<f32>(0.004f, 0.02f, 0.013f), (_e547 * vec3<f32>(0.75f, 1.15f, 0.8f)), vec3((_e556 * 0.95f))), ((_e655 * 0.1f) + (((((_e547 * 0.8f) + ((_e658 * 0.12f) * _e534)) * _e556) * _e556) * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e666))), vec3(_e670));
}
return mix(vec3<f32>(0.004f, 0.02f, 0.013f), (_e547 * vec3<f32>(0.75f, 1.15f, 0.8f)), vec3((_e556 * 0.95f)));
}
fn fsRing_f(u_5: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, R: ptr<function, f32>, k_2: ptr<function, f32>) -> vec2<f32> {
let _e498 = (*u_5);
let _e499 = (*c_8);
let _e500 = (_e498 - _e499);
let _e502 = (length(_e500) + 0.001f);
let _e503 = (*R);
let _e505 = (*k_2);
let _e506 = ((_e502 - _e503) * _e505);
return (((_e500 / vec2(_e502)) * sin((_e506 * 2.2f))) * exp(((-(_e506) * _e506) * 0.45f)));
}
fn fsRain_f(u_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var l_2: vec2<f32>;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: vec2<f32>;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
let _e505 = (*u_6);
let _e506 = (_e505 * vec2<f32>(2.7777777f, 2.7777777f));
let _e507 = floor(_e506);
let _e509 = (fract(_e506) - vec2<f32>(0.5f, 0.5f));
l_2 = _e509;
param_330 = (_e507 + vec2<f32>(3f, 3f));
let _e511 = hash21_f((&param_330));
let _e513 = given.uTime;
let _e515 = ((_e513 * 0.55f) + _e511);
let _e516 = fract(_e515);
let _e517 = floor(_e515);
param_331 = (_e507 + vec2(((_e517 - (floor((_e517 / 61f)) * 61f)) * 1.7f)));
let _e525 = hash22_f((&param_331));
param_332 = _e509;
param_333 = ((_e525 - vec2<f32>(0.5f, 0.5f)) * 0.3f);
param_334 = (_e516 * 0.32f);
param_335 = 26f;
let _e529 = fsRing_f((&param_332), (&param_333), (&param_334), (&param_335));
let _e534 = l_2[0u];
let _e537 = l_2[1u];
param_336 = 0.5f;
param_337 = 0.35f;
param_338 = max(abs(_e534), abs(_e537));
let _e540 = fsS_f((&param_336), (&param_337), (&param_338));
let _e543 = given.uKeys;
let _e547 = given.uOwn[4i];
let _e550 = given.uTexture;
return ((((_e529 * (1f - _e516)) * _e516) * _e540) * ((_e543 * 0.28f) + (max(_e547, 0f) * (0.5f + (0.3f * _e550)))));
}
fn fsSlope_f(u_7: ptr<function, vec2<f32>>, t_1: ptr<function, f32>) -> vec2<f32> {
let _e497 = given.uDrone;
let _e499 = (0.011f + (0.021f * _e497));
let _e501 = given.uTexture;
let _e505 = given.uHigh;
let _e507 = ((0.004f + (0.009f * _e501)) + (0.003f * _e505));
let _e508 = (*u_7);
let _e510 = (*t_1);
let _e516 = (*u_7);
let _e518 = (*t_1);
let _e526 = (*u_7);
let _e528 = (*u_7)[1u];
let _e530 = (*t_1);
let _e535 = (*u_7)[0u];
let _e537 = (*t_1);
let _e543 = (_e526 + (vec2<f32>(sin(((_e528 * 7f) + (_e530 * 0.3f))), sin(((_e535 * 6f) - (_e537 * 0.26f)))) * 0.05f));
let _e545 = (*t_1);
let _e553 = (*t_1);
return (((((vec2<f32>(0.86f, 0.5f) * cos((dot(_e508, vec2<f32>(3.1f, 1.8f)) + (_e510 * 0.43f)))) * _e499) + ((vec2<f32>(-0.42f, 0.9f) * cos(((dot(_e516, vec2<f32>(-2.4f, 5.2f)) - (_e518 * 0.37f)) + 1f))) * _e499)) + ((vec2<f32>(0.7f, -0.7f) * cos((dot(_e543, vec2<f32>(13f, -12f)) + (_e545 * 0.9f)))) * _e507)) + ((vec2<f32>(0.2f, 1f) * cos(((dot(_e543, vec2<f32>(5f, 23f)) - (_e553 * 1.1f)) + 2f))) * _e507));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var s_3: vec2<f32>;
var rd: vec3<f32>;
var param_339: vec2<f32>;
var param_340: f32;
var l_3: vec2<f32>;
var param_341: vec2<f32>;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var param_347: f32;
var param_348: f32;
var param_349: vec2<f32>;
var param_350: vec2<f32>;
var param_351: vec2<f32>;
var param_352: vec2<f32>;
var param_353: vec2<f32>;
var param_354: vec2<f32>;
var param_355: f32;
var param_356: f32;
var param_357: vec2<f32>;
var param_358: vec2<f32>;
var q_6: vec2<f32>;
var param_359: vec2<f32>;
var param_360: vec2<f32>;
var param_361: vec2<f32>;
var param_362: vec2<f32>;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: vec2<f32>;
var param_370: vec2<f32>;
var param_371: f32;
var param_372: i32;
var param_373: i32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: vec2<f32>;
var param_378: f32;
var param_379: vec3<f32>;
var param_380: vec2<f32>;
var param_381: vec2<f32>;
var param_382: vec2<f32>;
var param_383: vec3<f32>;
var param_384: vec2<f32>;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: i32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: i32;
var param_399: i32;
var param_400: i32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: vec3<f32>;
var param_405: vec2<f32>;
var param_406: vec3<f32>;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: vec3<f32>;
var param_412: vec2<f32>;
var param_413: vec2<f32>;
var param_414: f32;
var param_415: vec3<f32>;
var param_416: vec2<f32>;
var param_417: f32;
var param_418: vec2<f32>;
var param_419: vec2<f32>;
var param_420: i32;
var param_421: i32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: i32;
var param_426: vec2<f32>;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: vec3<f32>;
var param_431: vec2<f32>;
var param_432: vec3<f32>;
var param_433: vec2<f32>;
var param_434: vec2<f32>;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: vec2<f32>;
var param_439: f32;
var param_440: f32;
var param_441: vec3<f32>;
var phi_6701_: f32;
var phi_6675_: f32;
var phi_6712_: vec2<f32>;
var phi_6673_: vec2<f32>;
var phi_6676_: vec2<f32>;
var phi_6688_: vec3<f32>;
var phi_6686_: vec3<f32>;
var phi_6689_: vec3<f32>;
var phi_6704_: vec3<f32>;
var phi_6714_: vec3<f32>;
let _e604 = given.uRes[0u];
let _e607 = given.uRes[1u];
let _e608 = (_e604 / _e607);
let _e612 = given.uTime;
let _e613 = (*p_7);
let _e614 = min(_e608, 1.6f);
let _e618 = (_e613 - vec2<f32>((_e614 * 0.056250002f), 0.085f));
s_3 = _e618;
let _e621 = given.uOwn[1i];
let _e626 = (min(0.365f, (0.47f * _e608)) * exp2((_e621 * select(1.15f, 0.75f, (_e621 > 0f)))));
let _e629 = given.uOwn[0i];
fsNight = max(_e629, 0f);
fsDusk = max(-(_e629), 0f);
let _e635 = given.uOwn[3i];
fsClear = max(_e635, 0f);
fsPeat = max(-(_e635), 0f);
let _e642 = given.uOwn[6i];
let _e644 = max(-(_e642), 0f);
let _e646 = s_3[0u];
let _e648 = s_3[1u];
let _e653 = s_3[1u];
let _e656 = vec3<f32>(_e646, ((_e648 * 0.985f) + (_e626 * 0.15343916f)), ((_e626 * 0.86860675f) - (_e653 * 0.174f)));
rd = _e656;
let _e659 = rd[2u];
let _e663 = ((_e656.xy / vec2(max(_e659, 0.02f))) * vec2<f32>(0.88183427f, 0.88183427f));
let _e664 = fwidth(_e663);
let _e667 = ((length(_e664) * 0.6f) + 0.0001f);
fsPx = _e667;
fsBlur = _e667;
let _e669 = fsBlur;
fsBlur = (_e669 + (0.035f * _e644));
let _e671 = length(_e663);
param_339 = _e663;
param_340 = _e612;
let _e672 = fsSlope_f((&param_339), (&param_340));
let _e674 = given.uVar;
let _e675 = (_e674 > 0.5f);
phi_6701_ = 0f;
phi_6675_ = 1f;
if _e675 {
let _e676 = (_e663 - vec2<f32>(0.36f, -0.22f));
l_3 = _e676;
let _e680 = l_3[1u];
let _e682 = l_3[0u];
param_341 = (_e663 * 14f);
let _e691 = noise_f((&param_341));
let _e693 = (((length(_e676) - 0.235f) - (0.012f * sin(((atan2(_e680, (_e682 + 0.00001f)) * 3f) + 1f)))) - (0.012f * _e691));
param_342 = 0.004f;
param_343 = -0.004f;
param_344 = _e693;
let _e694 = fsS_f((&param_342), (&param_343), (&param_344));
phi_6701_ = _e693;
phi_6675_ = _e694;
}
let _e696 = phi_6701_;
let _e698 = phi_6675_;
let _e707 = ((vec2<f32>(sin((_e612 * 0.13f)), cos((_e612 * 0.17f))) * 0.12f) + select(vec2<f32>(0.02f, 0.06f), vec2<f32>(0.36f, -0.22f), vec2(_e675)));
let _e709 = given.uHits;
let _e712 = (0.17f + ((1f - _e709) * 1.1f));
let _e715 = (length((_e663 - _e707)) - _e712);
let _e717 = cos((34f * _e715));
let _e722 = (_e709 * exp(((-(_e715) * _e715) * 60f)));
param_345 = _e663;
param_346 = _e707;
param_347 = _e712;
param_348 = 9f;
let _e723 = fsRing_f((&param_345), (&param_346), (&param_347), (&param_348));
param_349 = _e663;
let _e726 = fsRain_f((&param_349));
let _e728 = (_e672 + (((_e723 * _e709) * 0.1f) + _e726));
let _e731 = given.uOwn[4i];
let _e733 = !(_e675);
phi_6712_ = vec2<f32>(0f, 0f);
phi_6673_ = _e728;
if ((_e731 > 0f) && _e733) {
param_350 = _e663;
let _e735 = fsRain_f((&param_350));
param_351 = ((_e663 * 1.63f) + vec2<f32>(7.3f, 7.3f));
let _e739 = fsRain_f((&param_351));
param_352 = ((_e663 * 0.7f) - vec2<f32>(3.1f, 3.1f));
let _e744 = fsRain_f((&param_352));
let _e746 = (((_e735 * 0.8f) + (_e739 * 0.8f)) + (_e744 * 1.2f));
phi_6712_ = _e746;
phi_6673_ = (_e728 + _e746);
}
let _e749 = phi_6712_;
let _e751 = phi_6673_;
let _e753 = given.uCue;
let _e754 = (1f - _e753);
param_353 = _e663;
param_354 = vec2<f32>(-0.5f, 0.2f);
param_355 = (_e754 * 1.7f);
param_356 = 4f;
let _e756 = fsRing_f((&param_353), (&param_354), (&param_355), (&param_356));
let _e761 = (_e751 + ((((_e756 * 4f) * _e753) * _e754) * 0.07f));
phi_6676_ = _e761;
if _e675 {
let _e762 = (_e663 * 3f);
param_357 = _e762;
let _e763 = noise_f((&param_357));
param_358 = (_e762 + vec2<f32>(40f, 40f));
let _e766 = noise_f((&param_358));
let _e773 = fsPx;
fsBlur = mix(0.026f, _e773, _e698);
phi_6676_ = mix((vec2<f32>((_e763 - 0.5f), (_e766 - 0.5f)) * 0.05f), (_e761 * 0.6f), vec2(_e698));
}
let _e776 = phi_6676_;
q_6 = (_e663 - (_e776 * mix(0.45f, 1.25f, clamp(_e671, 0f, 1f))));
let _e783 = given.uOwn[7i];
if (_e783 > 0f) {
let _e785 = (_e663 * 2.1f);
param_359 = (_e785 + vec2<f32>((_e612 * 0.07f), 3f));
let _e789 = noise_f((&param_359));
param_360 = (_e785 + vec2<f32>(40f, (_e612 * -0.06f)));
let _e794 = noise_f((&param_360));
let _e798 = (_e663 * 5.2f);
param_361 = (_e798 + vec2<f32>(9f, (_e612 * 0.12f)));
let _e802 = noise_f((&param_361));
param_362 = (_e798 + vec2<f32>((_e612 * -0.11f), 70f));
let _e806 = noise_f((&param_362));
let _e812 = q_6;
q_6 = (_e812 + ((((vec2<f32>(_e789, _e794) - vec2<f32>(0.5f, 0.5f)) * 0.6f) + ((vec2<f32>(_e802, _e806) - vec2<f32>(0.5f, 0.5f)) * 0.3f)) * _e783));
}
if (_e783 < 0f) {
param_363 = 0.02f;
param_364 = 0.2f;
param_365 = _e671;
let _e825 = fsS_f((&param_363), (&param_364), (&param_365));
let _e827 = q_6;
q_6 = (_e827 - (((((_e663 * _e783) / vec2((_e671 + 0.02f))) * 0.085f) * sin(((_e671 * 34f) - (_e612 * 0.35f)))) * _e825));
}
let _e830 = q_6[1u];
let _e832 = q_6[0u];
let _e834 = atan2(_e830, (_e832 + 0.00001f));
let _e838 = (fract((0.25f - (_e834 * 0.15915494f))) * 16f);
let _e843 = sin((3.1415927f * fract(_e838)));
let _e846 = given.uBands[i32(min(_e838, 15f))];
if _e733 {
param_366 = 0.6f;
param_367 = 1f;
param_368 = _e671;
let _e862 = fsS_f((&param_366), (&param_367), (&param_368));
let _e865 = q_6;
q_6 = (_e865 * (1f + ((((((_e846 * _e843) * _e843) * (0.5f + (0.5f * sin(((_e834 * 14f) - (_e612 * 0.5f)))))) * 0.014f) * sin(((_e834 * 64f) + (_e612 * 1.6f)))) * _e862)));
}
let _e867 = q_6;
let _e868 = length(_e867);
let _e869 = fsSun;
let _e871 = fsSun;
let _e873 = dot((_e867 - _e869), (_e867 - _e871));
let _e877 = fsNight;
let _e880 = (exp((_e873 * -1.6f)) * (1f - (0.9f * _e877)));
let _e881 = fsBlur;
let _e882 = (_e881 * 1.5f);
param_369 = _e663;
param_370 = _e776;
param_371 = _e671;
let _e883 = fsMirror_f((&param_369), (&param_370), (&param_371));
let _e884 = (_e868 - 1f);
let _e885 = max(_e884, 0f);
let _e888 = exp((_e885 * -4.5f));
let _e891 = given.uPad;
let _e892 = (0.3f * _e891);
let _e895 = fsNight;
let _e899 = fsPeat;
let _e903 = (_e883 + ((((vec3<f32>(0.035f, 0.1f, 0.06f) * _e888) * (0.4f + _e892)) * (1f - (0.75f * _e895))) * (1f - (0.8f * _e899))));
phi_6688_ = _e903;
if (_e635 != 0f) {
let _e905 = fsClear;
param_372 = 0i;
let _e906 = fsSq_f((&param_372));
let _e908 = fsPeat;
param_373 = 2i;
let _e909 = fsSq_f((&param_373));
let _e917 = fsNight;
phi_6688_ = (_e903 + (((((_e906 * _e905) + ((_e909 * _e908) * 0.25f)) * _e888) * (0.5f + (0.4f * _e891))) * (1f - (0.8f * _e917))));
}
let _e923 = phi_6688_;
let _e924 = (_e881 * -1.5f);
param_374 = _e882;
param_375 = _e924;
param_376 = _e884;
let _e925 = fsS_f((&param_374), (&param_375), (&param_376));
phi_6689_ = _e923;
if (_e868 < 1.06f) {
let _e927 = q_6;
param_377 = _e927;
param_378 = _e868;
let _e928 = fsSky_f((&param_377), (&param_378));
phi_6686_ = _e928;
if (_e733 || (_e698 > 0f)) {
param_379 = _e928;
let _e931 = q_6;
param_380 = _e931;
param_381 = _e663;
param_382 = _e776;
let _e932 = fsPassing_f((&param_379), (&param_380), (&param_381), (&param_382));
phi_6686_ = _e932;
}
let _e934 = phi_6686_;
param_383 = _e934;
let _e935 = q_6;
param_384 = _e935;
param_385 = _e868;
param_386 = _e834;
param_387 = _e880;
let _e936 = fsBank_f((&param_383), (&param_384), (&param_385), (&param_386), (&param_387));
let _e937 = q_6;
let _e940 = (dot(_e937, vec2<f32>(0.95f, 0.3f)) - mix(1.4f, -0.8f, _e753));
param_388 = 0.016f;
param_389 = 0f;
param_390 = (1f - _e868);
let _e950 = fsS_f((&param_388), (&param_389), (&param_390));
let _e954 = given.uLoop;
let _e961 = fsNight;
param_391 = 2i;
let _e965 = fsSq_f((&param_391));
let _e967 = fsDusk;
let _e976 = given.uMic;
param_392 = _e882;
param_393 = _e924;
param_394 = (_e868 - 1.0045f);
let _e986 = fsS_f((&param_392), (&param_393), (&param_394));
param_395 = _e882;
param_396 = _e924;
param_397 = (_e868 - 0.9955f);
let _e988 = fsS_f((&param_395), (&param_396), (&param_397));
phi_6689_ = mix(_e923, mix((_e936 * (1f - ((0.62f * _e753) * exp(((-(_e940) * _e940) * 3f))))), (((vec3<f32>(0.85f, 0.95f, 0.8f) * (1f - (0.8f * _e961))) * mix(vec3<f32>(1f, 1f, 1f), (_e965 + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(_e967))) * ((((0.28f + (0.6f * _e880)) + (0.2f * _e891)) + (0.5f * _e976)) + (0.6f * pow((0.5f + (0.5f * cos((_e834 - (6.2831855f * (0.25f - _e954)))))), 14f)))), vec3((_e950 * select(1f, 0.4f, _e675)))), vec3<f32>(_e986, _e925, _e988));
}
let _e992 = phi_6689_;
if _e675 {
param_398 = 0i;
let _e993 = fsSq_f((&param_398));
let _e996 = fsClear;
let _e997 = fsPeat;
param_399 = 2i;
let _e1001 = fsSq_f((&param_399));
let _e1003 = fsDusk;
let _e1006 = fsNight;
let _e1011 = given.uDrone;
param_400 = 2i;
let _e1015 = fsSq_f((&param_400));
let _e1018 = fsDusk;
let _e1021 = fsNight;
let _e1025 = fsNight;
param_401 = 1.3f;
param_402 = (0.8f - (0.6f * _e1025));
param_403 = _e671;
let _e1028 = fsS_f((&param_401), (&param_402), (&param_403));
let _e1034 = (mix(((mix(mix(vec3<f32>(0.05f, 0.13f, 0.095f), ((_e993 * 0.5f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(max(_e996, _e997))), (_e1001 * 0.25f), vec3(_e1003)) * (1f - (0.6f * _e1006))) * (0.85f + (0.5f * _e1011))), (mix(vec3<f32>(1f, 1f, 1f), ((_e1015 * 1.2f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3(_e1018)) * (1f - (0.82f * _e1021))), vec3(_e1028)) * ((0.8f + _e892) + (0.45f * _e880)));
param_404 = _e992;
param_405 = _e663;
param_406 = _e1034;
param_407 = _e722;
let _e1035 = fsIce_f((&param_404), (&param_405), (&param_406), (&param_407));
let _e1039 = fsPx;
let _e1041 = fsPx;
param_408 = (0.01f + _e1039);
param_409 = (0.01f - _e1041);
param_410 = abs((_e696 - 0.006f));
let _e1045 = fsS_f((&param_408), (&param_409), (&param_410));
let _e1049 = abs(_e696);
phi_6704_ = (mix(mix(_e1035, _e992, vec3(_e698)), (vec3<f32>(0.92f, 1f, 0.95f) * _e1034), vec3((_e1045 * 0.55f))) * (1f - ((0.5f * exp((_e1049 * -60f))) * _e698)));
} else {
param_411 = _e992;
param_412 = _e663;
param_413 = _e776;
param_414 = _e925;
let _e1057 = fsPads_f((&param_411), (&param_412), (&param_413), (&param_414));
param_415 = _e1057;
param_416 = _e663;
param_417 = _e671;
let _e1058 = fsWeed_f((&param_415), (&param_416), (&param_417));
phi_6704_ = _e1058;
}
let _e1060 = phi_6704_;
let _e1066 = fsNight;
let _e1067 = fsPeat;
let _e1076 = given.uKind[4i];
let _e1085 = (((_e1060 * (1f + ((mix(0.45f, 0.75f, _e698) * _e722) * _e717))) + (((_e1076 * 0.16f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * (((_e1066 + (_e1067 * 0.9f)) * _e722) * (0.5f + (0.5f * _e717))))) * (1f + (9f * clamp(dot(_e749, vec2<f32>(0.5f, 0.86f)), -0.09f, 0.14f))));
phi_6714_ = _e1085;
if (_e642 != 0f) {
let _e1087 = length(_e618);
let _e1090 = (_e618 / vec2((_e1087 + 0.001f)));
param_418 = ((_e1090 * 4f) + vec2<f32>((_e612 * 0.03f), 2f));
let _e1095 = noise_f((&param_418));
param_419 = ((_e1090 * 11f) - vec2<f32>((_e612 * 0.05f), 7f));
let _e1100 = noise_f((&param_419));
let _e1102 = ((_e1095 * _e1100) * 2.4f);
let _e1105 = given.uKind[0i];
param_420 = 2i;
let _e1108 = fsSq_f((&param_420));
let _e1111 = fsDusk;
param_421 = 3i;
let _e1114 = fsSq_f((&param_421));
let _e1117 = fsNight;
let _e1119 = mix(mix(((_e1105 * 0.4f) + vec3<f32>(0.35f, 0.4f, 0.36f)), ((_e1108 * 1.2f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(_e1111)), ((_e1114 * 0.25f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(_e1117));
let _e1125 = given.uLevel;
param_422 = (0.45f * _e626);
param_423 = (1.5f * _e626);
param_424 = _e1087;
let _e1135 = fsS_f((&param_422), (&param_423), (&param_424));
let _e1141 = max((_e671 - 0.7f), 0f);
param_425 = 0i;
let _e1146 = fsSq_f((&param_425));
param_426 = ((_e618 * 5f) + vec2((_e612 * 0.04f)));
let _e1153 = noise_f((&param_426));
let _e1157 = given.uTexture;
param_427 = 0.2f;
param_428 = 1.5f;
param_429 = _e671;
let _e1161 = fsS_f((&param_427), (&param_428), (&param_429));
phi_6714_ = mix((_e1085 + (((((((_e1119 * max(_e642, 0f)) * _e1102) * _e1102) * (0.35f + (0.4f * _e1125))) * exp((_e1087 * -1.9f))) * _e1135) * 1.4f)), ((((_e1119 * 0.75f) * exp((_e1141 * -1.5f))) + (_e1146 * 0.12f)) * ((0.75f + (0.5f * _e1153)) + (0.25f * _e1157))), vec3((_e644 * (0.3f + (0.55f * _e1161)))));
}
let _e1168 = phi_6714_;
param_430 = _e1168;
param_431 = _e618;
let _e1169 = fsShoal_f((&param_430), (&param_431));
param_432 = _e1169;
param_433 = _e618;
let _e1170 = fsJelly_f((&param_432), (&param_433));
let _e1171 = (*p_7);
param_434 = _e1171;
param_435 = 0.045f;
param_436 = 3f;
let _e1172 = fsSilt_f((&param_434), (&param_435), (&param_436));
param_437 = 0.6f;
let _e1173 = rot_f((&param_437));
let _e1174 = (*p_7);
param_438 = (_e1173 * _e1174);
param_439 = 0.085f;
param_440 = 9f;
let _e1176 = fsSilt_f((&param_438), (&param_439), (&param_440));
let _e1180 = given.uTexture;
let _e1187 = max((_e671 - 1f), 0f);
param_441 = ((_e1170 + ((((vec3<f32>(0.45f, 0.6f, 0.42f) * (_e1172 + _e1176)) * ((0.1f + (0.6f * _e1180)) + (0.5f * _e644))) * (0.15f + exp((_e1187 * -1.3f)))) * (1f - (0.8f * _e925)))) * 1.25f);
let _e1198 = screenOf_f((&param_441));
return _e1198;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_442: f32;
var phi_6715_: f32;
let _e498 = given.uStand[0u];
param_442 = _e498;
let _e499 = rot_f((&param_442));
let _e500 = (*p_8);
(*p_8) = (_e499 * _e500);
let _e504 = given.uBend[0u];
if (_e504 > 1.5f) {
let _e506 = (6.2831855f / _e504);
let _e507 = (*p_8);
let _e508 = length(_e507);
if (_e508 > 0.00001f) {
let _e511 = (*p_8)[1u];
let _e513 = (*p_8)[0u];
phi_6715_ = atan2(_e511, _e513);
} else {
phi_6715_ = 0f;
}
let _e516 = phi_6715_;
let _e523 = abs(((_e516 - (floor((_e516 / _e506)) * _e506)) - (3.1415927f / _e504)));
(*p_8) = (vec2<f32>(cos(_e523), sin(_e523)) * _e508);
}
let _e530 = given.uBend[1u];
let _e532 = (*p_8);
let _e533 = (*p_8);
let _e538 = (*p_8);
(*p_8) = (_e538 * max(0.2f, (1f + ((0.55f * _e530) * dot(_e532, _e533)))));
let _e542 = given.uBend[2u];
let _e545 = (*p_8)[1u];
let _e548 = given.uTime;
let _e552 = (*p_8)[1u];
let _e560 = (*p_8)[0u];
let _e565 = (*p_8)[0u];
let _e574 = (*p_8);
(*p_8) = (_e574 + (vec2<f32>((sin(((_e545 * 9f) + (_e548 * 0.53f))) + (0.6f * sin(((_e552 * 21f) - (_e548 * 0.71f))))), (sin(((_e560 * 8f) - (_e548 * 0.47f))) + (0.6f * sin(((_e565 * 19f) + (_e548 * 0.67f)))))) * (0.02f * _e542)));
let _e576 = (*p_8);
let _e579 = given.uStand[3u];
let _e583 = given.uStand;
return ((_e576 / vec2(_e579)) + _e583.yz);
}
fn main_1() {
var param_443: vec2<f32>;
var param_444: vec2<f32>;
var param_445: vec3<f32>;
var param_446: vec2<f32>;
var param_447: vec3<f32>;
var param_448: f32;
var param_449: vec3<f32>;
var param_450: vec2<f32>;
var phi_6606_: vec2<f32>;
var phi_6607_: vec3<f32>;
fsSun = vec2<f32>(-0.3f, 0.46f);
let _e503 = gl_FragCoord_1[0u];
let _e506 = given.uRes[1u];
let _e508 = gl_FragCoord_1[1u];
let _e510 = gl_FragCoord_1;
let _e515 = vec4<f32>(_e503, (_e506 - _e508), _e510.z, _e510.w).xy;
let _e517 = given.uRes;
let _e521 = ((_e515 - (_e517 * 0.5f)) / vec2(_e506));
let _e523 = given.uSize;
let _e526 = (_e521 / vec2((0.5f + _e523)));
let _e528 = given.uWorld;
let _e529 = (_e528 > 0.5f);
phi_6606_ = _e526;
if _e529 {
param_443 = _e526;
let _e530 = worldStand_f((&param_443));
phi_6606_ = _e530;
}
let _e532 = phi_6606_;
param_444 = _e532;
let _e533 = render_f((&param_444));
let _e534 = max(_e533, vec3<f32>(0f, 0f, 0f));
phi_6607_ = _e534;
if _e529 {
param_445 = _e534;
param_446 = _e521;
let _e535 = worldColour_f((&param_445), (&param_446));
phi_6607_ = _e535;
}
let _e537 = phi_6607_;
param_447 = _e537;
let _e539 = given.uHue;
param_448 = _e539;
let _e540 = hueShift_f((&param_447), (&param_448));
param_449 = _e540;
let _e541 = grade_f((&param_449));
let _e543 = given.uTime;
param_450 = (_e515 + vec2((fract(_e543) * 91.7f)));
let _e548 = hash21_f((&param_450));
let _e553 = clamp((_e541 + vec3(((_e548 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e553.x, _e553.y, _e553.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
