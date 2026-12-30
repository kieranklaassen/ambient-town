const table_0: array<i32, 5> = array<i32, 5>(0i, 2i, 3i, 1i, 4i);
const table_1: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(-0.06f, 0.075f, 0.36f, 0.34f), vec4<f32>(0.14f, 0.125f, 0.3f, 0.42f), vec4<f32>(-0.4f, 0.2f, 0.38f, 0.4f), vec4<f32>(0.74f, 0.72f, 0.5f, 0.5f), vec4<f32>(-0.62f, 0.98f, 0.56f, 0.5f));
const table_2: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.075f, 0.062f, 0.36f, 0.34f), vec4<f32>(-0.46f, 0.115f, 0.3f, 0.42f), vec4<f32>(0.69f, 0.155f, 0.33f, 0.4f), vec4<f32>(0.34f, 0.33f, 0.42f, 0.42f), vec4<f32>(-0.52f, 0.86f, 0.46f, 0.5f));
const table_3: array<f32, 5> = array<f32, 5>(0.68f, 0f, -0.34f, 0.34f, -0.68f);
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
var<private> wvPx: f32;
var<private> wvHz: f32;
var<private> wvLow: vec3<f32>;
var<private> wvMid: vec3<f32>;
var<private> wvTop: vec3<f32>;
var<private> wvSun: vec2<f32>;
var<private> wvMs: vec3<f32>;
var<private> wvGlow: vec3<f32>;
var<private> wvE: f32;
var<private> wvRip: vec2<f32>;
var<private> wvFl: f32;
var<private> wvF: f32;
var<private> wvDk: vec3<f32>;
var<private> wvLit: vec3<f32>;
var<private> wvLamp: vec3<f32>;
var<private> wvWet: f32;
var<private> wvD: f32;
var<private> wvK: i32;
var<private> wvKd: i32;
var<private> wvS: f32;
var<private> wvX: f32;
var<private> wvW: f32;
var<private> wvH: f32;
var<private> wvDe: f32;
var<private> wvRise: f32;
var<private> wvLv: f32;
var<private> wvTn: f32;
var<private> wvHaz: f32;
var<private> wvKc: vec3<f32>;
var<private> wvOn: f32;
var<private> wvDim: f32;
var<private> wvNod: f32;
var<private> wvHip: f32;
var<private> wvU: bool;
var<private> wvQ: vec2<f32>;
var<private> wvMir: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e479 = (*p);
(*p) = fract((_e479 * vec2<f32>(105.354f, 406.228f)));
let _e482 = (*p);
let _e483 = (*p);
let _e486 = (*p);
(*p) = (_e486 + vec2(dot(_e482, (_e483 + vec2<f32>(47.04f, 47.04f)))));
let _e490 = (*p)[0u];
let _e492 = (*p)[1u];
return fract((_e490 * _e492));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e479 = (*c);
let _e487 = (*c)[2u];
let _e491 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e479.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e491)) * _e487);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e481 = (*c_1);
let _e486 = (*c_1);
let _e492 = (*c_1)[2u];
let _e494 = (*c_1)[1u];
let _e497 = mix(vec4<f32>(_e481.z, _e481.y, -1f, 0.6666667f), vec4<f32>(_e486.y, _e486.z, 0f, -0.33333334f), vec4(step(_e492, _e494)));
q = _e497;
let _e500 = (*c_1)[0u];
let _e505 = (*c_1)[0u];
let _e510 = q[0u];
let _e511 = (*c_1)[0u];
r = mix(vec4<f32>(_e497.x, _e497.y, _e497.w, _e500), vec4<f32>(_e505, _e497.y, _e497.z, _e497.x), vec4(step(_e510, _e511)));
let _e516 = r[0u];
let _e518 = r[3u];
let _e520 = r[1u];
let _e522 = (_e516 - min(_e518, _e520));
let _e524 = r[2u];
let _e525 = r[3u];
let _e526 = r[1u];
let _e533 = r[0u];
let _e536 = r[0u];
return vec3<f32>(abs((_e524 + ((_e525 - _e526) / ((6f * _e522) + 0.000001f)))), (_e522 / (_e533 + 0.000001f)), _e536);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5831_: bool;
let _e483 = given.uCalm;
let _e484 = (_e483 <= 0f);
phi_5831_ = _e484;
if _e484 {
let _e486 = given.uPull;
phi_5831_ = (_e486 <= 0f);
}
let _e489 = phi_5831_;
if _e489 {
let _e490 = (*c_2);
return _e490;
}
let _e491 = (*c_2);
param = _e491;
let _e492 = gradeToHsv_f((&param));
h = _e492;
let _e494 = given.uArcMid;
let _e496 = given.uArcWide;
let _e498 = h[0u];
let _e506 = h[1u];
let _e509 = h[2u];
param_1 = vec3<f32>(fract((_e494 + (_e496 * sin((6.2831855f * (_e498 - 0.32f)))))), (_e506 * 0.9f), _e509);
let _e511 = gradeToRgb_f((&param_1));
let _e512 = (*c_2);
let _e514 = given.uPull;
(*c_2) = mix(_e512, _e511, vec3(_e514));
let _e517 = (*c_2);
let _e519 = (*c_2);
(*c_2) = mix(_e519, vec3(dot(_e517, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e483));
let _e523 = min(_e483, 0.5f);
let _e524 = (*c_2);
return ((_e524 * (1f - (0.2f * _e523))) + vec3((0.024f * _e523)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e480 = (*turn);
let _e481 = (_e480 * 6.2831855f);
let _e482 = cos(_e481);
let _e483 = (*c_3);
let _e485 = (*c_3);
let _e490 = (*c_3);
return (((_e483 * _e482) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e485) * sin(_e481))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e490)) * (1f - _e482)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e479 = (*c_4);
return dot(_e479, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6134_: f32;
var phi_6135_: vec3<f32>;
var phi_6136_: f32;
let _e483 = (*c_5);
let _e487 = given.uTouch[0u];
(*c_5) = (min(_e483, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e487)));
let _e491 = (*c_5);
let _e494 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e491, vec3((1f + (select(1.1f, 0.7f, (_e494 < 0f)) * _e494)))), vec3<f32>(0f, 0f, 0f));
let _e502 = (*c_5);
param_2 = _e502;
let _e503 = worldLight_f((&param_2));
let _e506 = given.uTouch[3u];
phi_6134_ = _e503;
if (_e506 > 0f) {
let _e508 = (*c_5);
(*c_5) = max((_e508 + vec3((_e506 * (1f - (2f * min(_e503, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e516 = (*c_5);
param_3 = _e516;
let _e517 = worldLight_f((&param_3));
phi_6134_ = _e517;
}
let _e519 = phi_6134_;
let _e521 = given.uToned;
if (_e521 > 0f) {
let _e523 = clamp(_e519, 0f, 1f);
if (_e523 < 0.5f) {
let _e527 = given.uTones[0i];
let _e530 = given.uTones[1i];
phi_6135_ = mix(_e527, _e530, vec3(smoothstep(0f, 0.5f, _e523)));
} else {
let _e536 = given.uTones[1i];
let _e539 = given.uTones[2i];
phi_6135_ = mix(_e536, _e539, vec3(smoothstep(0.5f, 1f, _e523)));
}
let _e544 = phi_6135_;
let _e545 = (*c_5);
(*c_5) = mix(_e545, _e544, vec3(_e521));
}
let _e548 = (*c_5);
param_4 = _e548;
let _e549 = worldLight_f((&param_4));
let _e551 = (*c_5);
let _e554 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e549), _e551, vec3((1f + (select(1.2f, 1f, (_e554 < 0f)) * _e554)))), vec3<f32>(0f, 0f, 0f));
let _e564 = given.uMist[3u];
if (_e564 > 0f) {
let _e567 = (*p_1)[1u];
let _e569 = clamp((0.5f + _e567), 0f, 1f);
let _e571 = given.uMistFrom;
if (_e571 < 0f) {
phi_6136_ = mix(1f, (1f - _e569), -(_e571));
} else {
phi_6136_ = mix(1f, _e569, _e571);
}
let _e578 = phi_6136_;
let _e579 = (*c_5);
let _e581 = given.uMist;
(*c_5) = mix(_e579, _e581.xyz, vec3(clamp((_e564 * mix(1f, (1.4f * _e578), abs(_e571))), 0f, 1f)));
}
let _e590 = (*c_5);
let _e592 = given.uEdge;
let _e593 = (*p_1);
return (_e590 * (1f - (_e592 * smoothstep(0.3f, 1.05f, length((_e593 * vec2<f32>(0.8f, 1.1f)))))));
}
fn wvBox_f(q_1: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, h_1: ptr<function, vec2<f32>>) -> f32 {
let _e481 = (*q_1);
let _e482 = (*c_6);
let _e485 = (*h_1);
(*q_1) = (abs((_e481 - _e482)) - _e485);
let _e488 = (*q_1)[0u];
let _e490 = (*q_1)[1u];
return max(_e488, _e490);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e479 = (*a);
let _e480 = cos(_e479);
let _e481 = (*a);
let _e482 = sin(_e481);
return mat2x2<f32>(vec2<f32>(_e480, -(_e482)), vec2<f32>(_e482, _e480));
}
fn wvIn_f(d: ptr<function, f32>) -> f32 {
let _e479 = (*d);
let _e480 = wvPx;
return clamp((0.5f - (_e479 / _e480)), 0f, 1f);
}
fn wvPt_f(col: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, d_1: ptr<function, f32>, tone: ptr<function, f32>) {
var param_5: f32;
let _e483 = (*col);
let _e484 = (*c_7);
let _e485 = wvMs;
let _e486 = (*tone);
let _e489 = (*d_1);
let _e490 = wvS;
param_5 = (_e489 * _e490);
let _e492 = wvIn_f((&param_5));
let _e493 = wvMir;
(*col) = mix(_e483, mix(_e484, _e485, vec3(_e486)), vec3((_e492 * _e493)));
return;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e484 = (*p_2);
let _e485 = floor(_e484);
let _e486 = (*p_2);
let _e487 = fract(_e486);
f = ((_e487 * _e487) * (vec2<f32>(3f, 3f) - (_e487 * 2f)));
param_6 = _e485;
let _e492 = hash21_f((&param_6));
param_7 = (_e485 + vec2<f32>(1f, 0f));
let _e494 = hash21_f((&param_7));
let _e496 = f[0u];
param_8 = (_e485 + vec2<f32>(0f, 1f));
let _e499 = hash21_f((&param_8));
param_9 = (_e485 + vec2<f32>(1f, 1f));
let _e501 = hash21_f((&param_9));
let _e502 = f[0u];
let _e505 = f[1u];
return mix(mix(_e492, _e494, _e496), mix(_e499, _e501, _e502), _e505);
}
fn wvSs_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e481 = (*x);
let _e482 = (*a_1);
let _e484 = (*b);
let _e485 = (*a_1);
(*x) = clamp(((_e481 - _e482) / (_e484 - _e485)), 0f, 1f);
let _e489 = (*x);
let _e490 = (*x);
let _e492 = (*x);
return ((_e489 * _e490) * (3f - (2f * _e492)));
}
fn wvPlank_f(g: ptr<function, vec2<f32>>, X: ptr<function, f32>, w: ptr<function, f32>, Z: ptr<function, f32>, foot: ptr<function, f32>, soft: ptr<function, f32>) -> vec2<f32> {
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
let _e493 = (*soft);
let _e496 = (*g)[0u];
let _e497 = (*X);
let _e500 = (*w);
let _e502 = (*soft);
param_10 = _e502;
param_11 = -(_e493);
param_12 = (abs((_e496 - _e497)) - _e500);
let _e503 = wvSs_f((&param_10), (&param_11), (&param_12));
let _e504 = (*soft);
let _e507 = (*g)[1u];
let _e508 = (*Z);
let _e510 = wvD;
let _e514 = wvD;
let _e517 = (*soft);
param_13 = _e517;
param_14 = -(_e504);
param_15 = (abs(((_e507 - _e508) - (0.5f * _e510))) - (0.5f * _e514));
let _e518 = wvSs_f((&param_13), (&param_14), (&param_15));
let _e520 = (*g)[0u];
let _e521 = (*X);
let _e523 = ((_e520 - _e521) * 9.5f);
let _e532 = (*foot);
param_16 = (0.06f + (_e532 * 9.5f));
param_17 = 0f;
param_18 = ((0.5f - abs((fract(_e523) - 0.5f))) - (0.02f * fract((sin((floor(_e523) * 7.3f)) * 91.7f))));
let _e538 = wvSs_f((&param_16), (&param_17), (&param_18));
let _e539 = (*foot);
let _e548 = (*X);
let _e552 = fract((sin(((floor((_e523 + 0.5f)) * 3.7f) + _e548)) * 47.3f));
return vec2<f32>((_e503 * _e518), ((_e538 * clamp((0.16f / (0.06f + (_e539 * 9.5f))), 0f, 1f)) * (0.25f + (_e552 * _e552))));
}
fn wvSeg_f(q_2: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, wa: ptr<function, f32>, wb: ptr<function, f32>) -> vec3<f32> {
var v: vec2<f32>;
var u: vec2<f32>;
let _e485 = (*b_1);
let _e486 = (*a_2);
let _e487 = (_e485 - _e486);
v = _e487;
let _e488 = (*q_2);
let _e489 = (*a_2);
let _e490 = (_e488 - _e489);
let _e494 = clamp((dot(_e490, _e487) / dot(_e487, _e487)), 0f, 1f);
let _e495 = (*wa);
let _e496 = (*wb);
let _e497 = mix(_e495, _e496, _e494);
let _e499 = (_e490 - (_e487 * _e494));
u = _e499;
let _e503 = u[0u];
let _e505 = v[1u];
let _e508 = u[1u];
let _e510 = v[0u];
return vec3<f32>((length(_e499) - _e497), (((_e503 * _e505) - (_e508 * _e510)) / (length(_e487) * _e497)), _e494);
}
fn wvLeg_f(col_1: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, s: ptr<function, f32>, x_1: ptr<function, f32>, hip: ptr<function, f32>, ft: ptr<function, vec3<f32>>, tone_1: ptr<function, f32>, tk: ptr<function, f32>) {
var q_3: vec2<f32>;
var D: vec2<f32>;
var up: vec3<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var lo: vec3<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var m: vec3<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: f32;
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
var phi_6007_: f32;
var phi_6008_: f32;
let _e530 = wvHz;
let _e531 = wvE;
let _e532 = (*s);
let _e534 = (_e530 - (_e531 * _e532));
let _e536 = (*p_3)[1u];
let _e537 = (_e536 < _e534);
let _e539 = (*p_3)[0u];
let _e540 = (*x_1);
let _e542 = (*p_3)[1u];
let _e546 = (*s);
q_3 = (vec2<f32>((_e539 - _e540), abs((_e542 - _e534))) / vec2(_e546));
if _e537 {
let _e549 = wvRip;
let _e551 = q_3[1u];
let _e554 = q_3;
q_3 = (_e554 + (_e549 * (0.3f + _e551)));
}
let _e556 = (*hip);
let _e557 = vec2<f32>(0f, _e556);
let _e559 = (*ft)[0u];
let _e561 = (*ft)[1u];
let _e562 = wvFl;
let _e564 = vec2<f32>(_e559, (_e561 - _e562));
let _e565 = (_e564 - _e557);
let _e566 = wvF;
let _e568 = wvF;
let _e569 = wvF;
let _e573 = max((1.06f * _e566), sqrt(((_e568 * _e569) + 0.07f)));
let _e574 = (0.51f * _e573);
let _e575 = (_e573 * 0.48959997f);
let _e576 = length(_e565);
let _e579 = min(_e576, ((_e575 + _e574) - 0.004f));
let _e580 = (_e575 * _e575);
let _e586 = (((_e580 - (_e574 * _e574)) + (_e579 * _e579)) / (2f * _e579));
let _e588 = (_e565 / vec2(_e576));
D = _e588;
let _e592 = D[1u];
let _e595 = D[0u];
let _e602 = ((_e557 + (_e588 * _e586)) + (vec2<f32>(-(_e592), _e595) * sqrt(max((_e580 - (_e586 * _e586)), 0f))));
let _e603 = wvPx;
let _e604 = (*s);
let _e605 = (_e603 / _e604);
if _e537 {
let _e607 = q_3[1u];
let _e609 = (*s);
let _e612 = given.uTexture;
phi_6007_ = (1f + (((14f * _e607) * _e609) * (0.4f + _e612)));
} else {
phi_6007_ = 1f;
}
let _e617 = phi_6007_;
let _e618 = (*tk);
let _e620 = (*tk);
let _e622 = q_3;
param_19 = _e622;
param_20 = _e557;
param_21 = _e602;
param_22 = (_e618 * 1.1f);
param_23 = (_e620 * 0.85f);
let _e623 = wvSeg_f((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
up = _e623;
let _e625 = (*tk);
let _e627 = (*tk);
let _e629 = q_3;
param_24 = _e629;
param_25 = _e602;
param_26 = (_e564 + vec2<f32>(0f, 0.03f));
param_27 = (_e625 * 0.95f);
param_28 = (_e627 * 0.6f);
let _e630 = wvSeg_f((&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
lo = _e630;
let _e632 = up[0u];
let _e634 = lo[0u];
m = select(_e630, _e623, vec3((_e632 < _e634)));
let _e639 = m[0u];
let _e640 = q_3;
let _e643 = (*tk);
let _e648 = (*tk);
param_29 = _e640;
param_30 = (_e564 + vec2<f32>(-0.012f, 0.014f));
param_31 = vec2<f32>(((_e648 * 1.3f) + 0.012f), 0.014f);
let _e652 = wvBox_f((&param_29), (&param_30), (&param_31));
let _e657 = clamp((0.5f - (min(min(_e639, (length((_e640 - _e602)) - (_e643 * 1.12f))), _e652) / (_e605 * _e617))), 0f, 1f);
if (_e657 <= 0f) {
return;
}
let _e660 = m[1u];
let _e663 = wvSun[0u];
let _e664 = (*x_1);
let _e669 = (-(_e660) * clamp((((_e663 - _e664) * 8f) + 0.5f), -1f, 1f));
let _e670 = q_3;
let _e672 = length((_e670 - _e602));
let _e673 = m[1u];
let _e677 = m[2u];
let _e679 = (*x_1);
param_32 = vec2<f32>(((_e673 * 3.5f) + 9f), ((_e677 * 7f) + (_e679 * 40f)));
let _e683 = noise_f((&param_32));
let _e685 = m[1u];
let _e688 = m[2u];
let _e690 = (*x_1);
param_33 = vec2<f32>(((_e685 * 7f) + 9f), ((_e688 * 31f) + (_e690 * 90f)));
let _e694 = noise_f((&param_33));
let _e696 = ((0.6f * _e683) + (0.4f * _e694));
let _e697 = wvDk;
let _e698 = wvLit;
param_34 = -0.1f;
param_35 = 1f;
param_36 = _e669;
let _e699 = wvSs_f((&param_34), (&param_35), (&param_36));
let _e709 = (*tk);
let _e711 = (*tk);
param_37 = (_e709 * 3.4f);
param_38 = (_e711 * 3.2f);
param_39 = _e672;
let _e713 = wvSs_f((&param_37), (&param_38), (&param_39));
let _e714 = (*tk);
let _e716 = (*tk);
param_40 = (_e714 * 1.15f);
param_41 = (_e716 * 1.3f);
param_42 = _e672;
let _e718 = wvSs_f((&param_40), (&param_41), (&param_42));
let _e720 = (*tk);
let _e723 = m[1u];
let _e730 = wvDk;
let _e732 = wvLit;
param_43 = -0.6f;
param_44 = 0.9f;
param_45 = _e669;
let _e733 = wvSs_f((&param_43), (&param_44), (&param_45));
param_46 = 0f;
param_47 = 0.6f;
param_48 = (abs((fract((((_e672 / _e720) * 2.3f) + (_e723 * 0.12f))) - 0.5f)) * 2f);
let _e736 = wvSs_f((&param_46), (&param_47), (&param_48));
let _e744 = wvDk;
let _e747 = (*tk);
param_49 = (_e605 * 1.5f);
param_50 = 0f;
param_51 = abs((_e672 - (_e747 * 1.1f)));
let _e751 = wvSs_f((&param_49), (&param_50), (&param_51));
let _e755 = wvLit;
let _e756 = (*tk);
let _e759 = (*tk);
param_52 = ((_e756 * 0.35f) + _e605);
param_53 = ((_e759 * 0.35f) - _e605);
param_54 = _e672;
let _e762 = wvSs_f((&param_52), (&param_53), (&param_54));
param_55 = 0f;
param_56 = 0.25f;
let _e767 = q_3[1u];
param_57 = _e767;
let _e768 = wvSs_f((&param_55), (&param_56), (&param_57));
let _e771 = wvLamp;
let _e772 = q_3[1u];
let _e773 = (*hip);
let _e780 = wvMs;
let _e781 = (*tone_1);
let _e784 = (*col_1);
if _e537 {
let _e785 = wvWet;
let _e787 = q_3[1u];
phi_6008_ = ((_e785 * 0.8f) * exp((_e787 * -0.5f)));
} else {
phi_6008_ = 1f;
}
let _e793 = phi_6008_;
(*col_1) = mix(_e784, mix(((mix(mix(mix((mix(_e697, _e698, vec3(((_e699 * 0.85f) * (0.5f + (0.8f * _e696))))) * (0.6f + (0.75f * _e696))), mix((_e730 * 0.7f), _e732, vec3((((0.15f + (0.4f * _e733)) * _e736) + 0.06f))), vec3(((_e713 * _e718) * 0.9f))), (_e744 * 0.55f), vec3((_e751 * 0.6f))), _e755, vec3((_e762 * 0.35f))) * mix(0.62f, 1f, _e768)) + ((_e771 * pow(clamp((_e772 / _e773), 0f, 1f), 3f)) * 0.5f)), _e780, vec3(_e781)), vec3((_e657 * _e793)));
return;
}
fn wvFoot_f(k: ptr<function, i32>, leg: ptr<function, i32>) -> vec3<f32> {
let _e481 = given.uTravel;
let _e483 = (*k);
let _e487 = (*leg);
let _e491 = fract((((_e481 * 0.1417f) + (f32(_e483) * 0.37f)) + (f32(_e487) * 0.25f)));
if (_e491 < 0.8f) {
return vec3<f32>((-0.24f + (0.6f * _e491)), 0f, _e491);
}
let _e496 = (_e491 - 0.8f);
let _e497 = (_e496 * 5f);
let _e507 = sin((_e496 * 15.707964f));
return vec3<f32>(((-0.24f + (0.6f * _e491)) - (0.6f * ((_e497 * _e497) * (3f - (_e496 * 10f))))), ((0.2f * _e507) * _e507), 0f);
}
fn wvBelow_f(col_2: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>) {
var q_4: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: i32;
var param_62: i32;
var param_63: vec3<f32>;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: f32;
var g_1: vec2<f32>;
var pl: vec2<f32>;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: vec2<f32>;
var m_1: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: f32;
var param_93: f32;
var l: vec2<f32>;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: f32;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var param_104: f32;
var param_105: f32;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var ft_1: vec3<f32>;
var param_119: i32;
var param_120: i32;
var param_121: vec3<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: f32;
var phi_6031_: f32;
var phi_6033_: f32;
var phi_6035_: f32;
var phi_6036_: f32;
var phi_6038_: f32;
var phi_6040_: f32;
let _e557 = wvQ;
q_4 = _e557;
let _e558 = wvK;
let _e559 = f32(_e558);
let _e560 = wvS;
let _e561 = wvW;
let _e562 = wvTn;
let _e563 = wvPx;
let _e564 = (_e563 / _e560);
let _e566 = given.uVar;
let _e567 = (_e566 > 0.5f);
param_58 = 0.25f;
param_59 = 0.1f;
param_60 = _e560;
let _e569 = wvSs_f((&param_58), (&param_59), (&param_60));
let _e575 = given.uOwn[2i];
let _e578 = ((select(0.023f, 0.036f, _e567) * (1f + (0.15f * _e569))) * (1f - (0.25f * _e575)));
let _e579 = (1f / _e560);
let _e580 = wvD;
let _e582 = (1f / (_e579 + _e580));
let _e583 = wvDe;
let _e584 = (_e583 - 0.07f);
let _e586 = (*p_4)[0u];
let _e588 = wvX;
let _e590 = (((_e586 / _e582) - _e588) > 0.05f);
let _e591 = wvX;
if _e590 {
phi_6031_ = _e584;
} else {
phi_6031_ = (0.07f - _e583);
}
let _e594 = phi_6031_;
let _e597 = wvHip;
let _e598 = wvNod;
if _e590 {
phi_6033_ = _e584;
} else {
phi_6033_ = (0.07f - _e583);
}
let _e601 = phi_6033_;
let _e605 = wvK;
param_61 = _e605;
param_62 = select(2i, 3i, _e590);
let _e606 = wvFoot_f((&param_61), (&param_62));
let _e609 = (*col_2);
param_63 = _e609;
let _e610 = (*p_4);
param_64 = _e610;
param_65 = _e582;
param_66 = ((_e591 + _e594) * _e582);
param_67 = (_e597 + (_e598 * _e601));
param_68 = _e606;
param_69 = mix(_e562, 1f, select(0.16f, 0.12f, _e567));
param_70 = _e578;
wvLeg_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70));
let _e611 = param_63;
(*col_2) = _e611;
let _e612 = wvHip;
let _e613 = wvNod;
let _e615 = q_4[0u];
let _e618 = wvU;
if _e618 {
let _e619 = wvE;
phi_6035_ = _e619;
} else {
let _e620 = wvE;
phi_6035_ = -(_e620);
}
let _e623 = phi_6035_;
let _e627 = wvU;
if _e627 {
let _e628 = wvHz;
let _e630 = (*p_4)[1u];
phi_6036_ = (_e628 - _e630);
} else {
let _e633 = (*p_4)[1u];
let _e634 = wvHz;
phi_6036_ = (_e633 - _e634);
}
let _e637 = phi_6036_;
let _e639 = max((_e637 / max((((_e612 + (_e613 * _e615)) + _e623) - 0.05f), 0.02f)), 0.01f);
let _e640 = (*p_4)[0u];
g_1 = vec2<f32>((_e640 / _e639), (1f / _e639));
let _e644 = wvU;
if _e644 {
let _e646 = wvRip[0u];
let _e649 = g_1[0u];
g_1[0u] = (_e649 + (_e646 * 2f));
}
let _e651 = wvPx;
let _e652 = (_e651 / _e639);
let _e653 = wvDe;
let _e656 = g_1;
param_71 = _e656;
let _e657 = wvX;
param_72 = _e657;
param_73 = (_e653 - 0.03f);
param_74 = _e579;
param_75 = _e652;
param_76 = (_e652 * 1.2f);
let _e658 = wvPlank_f((&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76));
pl = _e658;
let _e660 = g_1[1u];
let _e662 = wvD;
param_77 = 0.45f;
param_78 = 0.36f;
param_79 = abs((fract((((_e660 - _e579) / _e662) * 3.5f)) - 0.5f));
let _e668 = wvSs_f((&param_77), (&param_78), (&param_79));
let _e669 = wvDk;
let _e671 = g_1[0u];
let _e674 = g_1[1u];
param_80 = vec2<f32>(((_e671 * 26f) + 60f), (_e674 * 3f));
let _e677 = noise_f((&param_80));
let _e680 = g_1[1u];
let _e682 = wvD;
let _e691 = wvKc;
let _e693 = pl[1u];
let _e695 = wvOn;
let _e699 = wvDim;
let _e704 = wvLamp;
let _e708 = (*col_2);
let _e709 = wvMs;
let _e710 = vec3(_e562);
let _e713 = pl[0u];
let _e714 = wvMir;
(*col_2) = mix(_e708, mix((((_e669 * ((0.45f + (0.45f * _e677)) + (0.2f * clamp(((_e680 - _e579) / _e682), 0f, 1f)))) * (0.6f + (0.4f * _e668))) + ((_e691 * (((_e693 * _e668) * ((_e695 * 0.9f) + 0.1f)) * (0.35f + (0.65f * _e699)))) + (_e704 * 0.12f))), _e709, _e710), vec3((_e713 * _e714)));
let _e718 = wvDk;
let _e719 = wvLit;
let _e720 = mix(_e718, _e719, vec3<f32>(0.28f, 0.28f, 0.28f));
let _e722 = q_4[1u];
let _e723 = -(_e722);
let _e725 = given.uTime;
let _e732 = ((0.05f * sin((((_e725 * 0.43f) + (_e559 * 2f)) - _e723))) * _e723);
let _e734 = wvK;
if (_e734 != 2i) {
let _e736 = q_4[0u];
let _e742 = (((_e736 + (_e732 * 1.5f)) + (_e561 * 0.28f)) / (_e561 * 0.62f));
let _e752 = (0.05f + (_e564 * 17f));
let _e756 = q_4[0u];
let _e758 = (_e722 * -0.6f);
let _e760 = q_4[0u];
let _e766 = q_4[0u];
m_1 = abs((fract(((vec2<f32>(((_e756 + _e732) + _e758), ((_e760 + _e732) - _e758)) * 17f) + vec2((0.4f * sin(((_e722 * -9f) + (_e766 * 7f))))))) - vec2<f32>(0.5f, 0.5f)));
let _e777 = m_1[0u];
let _e779 = m_1[1u];
param_81 = _e752;
param_82 = 0f;
param_83 = min(_e777, _e779);
let _e781 = wvSs_f((&param_81), (&param_82), (&param_83));
let _e786 = (*col_2);
let _e787 = wvKc;
let _e790 = given.uTexture;
let _e794 = wvMs;
let _e797 = (_e723 - (((0.3f * abs(sin((3.1415927f * _e742)))) * (1f - (0.25f * _e742))) + 0.02f));
param_84 = _e564;
param_85 = -(_e564);
param_86 = _e797;
let _e798 = wvSs_f((&param_84), (&param_85), (&param_86));
param_87 = (0.016f + _e564);
param_88 = 0.004f;
param_89 = abs(_e797);
let _e803 = wvSs_f((&param_87), (&param_88), (&param_89));
let _e806 = wvMir;
(*col_2) = mix(_e786, mix(mix(_e720, (_e787 * 0.7f), vec3((0.3f * _e790))), _e794, _e710), vec3((((max((_e798 * max((_e781 * clamp(((0.08f / _e752) + 0.1f), 0f, 1f)), 0.12f)), _e803) * (step(abs(_e742), 1f) * step(0f, _e723))) * _e806) * 0.8f)));
}
let _e811 = wvK;
if (_e811 > 1i) {
let _e813 = q_4[0u];
let _e815 = wvK;
let _e820 = abs(((_e813 - _e732) - (select(0.2f, -0.12f, (_e815 == 3i)) * _e561)));
let _e836 = (*col_2);
param_90 = _e836;
param_91 = _e720;
param_92 = max(min((abs((_e820 - 0.05f)) - 0.006f), max(((abs((fract((_e722 * -10f)) - 0.5f)) * 0.1f) - 0.009f), (_e820 - 0.06f))), max((-0.6f - _e722), _e722));
param_93 = _e562;
wvPt_f((&param_90), (&param_91), (&param_92), (&param_93));
let _e837 = param_90;
(*col_2) = _e837;
}
let _e838 = wvK;
if (_e838 == 4i) {
let _e841 = given.uLoop;
let _e850 = given.uLevel;
let _e854 = given.uCue;
let _e856 = ((0.7f + (0.4f * _e850)) + (0.5f * _e854));
param_94 = ((0.14f * sin((6.2831855f * _e841))) + (0.05f * sin((_e725 * 0.7f))));
let _e857 = rot_f((&param_94));
let _e858 = q_4[0u];
let _e861 = q_4[1u];
let _e866 = (((_e857 * vec2<f32>((_e858 - (_e561 * 0.62f)), _e861)) + vec2<f32>(0f, 0.39f)) * select(1f, 1.4f, _e567));
l = _e866;
let _e868 = l[0u];
let _e872 = l[1u];
param_95 = _e866;
param_96 = vec2<f32>(0f, 0f);
param_97 = vec2<f32>(0.034f, 0.05f);
let _e877 = wvBox_f((&param_95), (&param_96), (&param_97));
let _e884 = (*col_2);
param_98 = _e884;
let _e885 = wvDk;
param_99 = _e885;
param_100 = min(max((abs(_e868) - 0.004f), (abs((_e872 - 0.25f)) - 0.2f)), min((_e877 - 0.009f), (length((_e866 - vec2<f32>(0f, 0.055f))) - 0.02f)));
param_101 = 0f;
wvPt_f((&param_98), (&param_99), (&param_100), (&param_101));
let _e886 = param_98;
(*col_2) = _e886;
let _e887 = wvKc;
let _e889 = given.uHits;
let _e894 = dot(_e866, _e866);
let _e901 = l[0u];
let _e905 = (*col_2);
param_102 = _e905;
param_103 = ((mix(vec3<f32>(1f, 0.72f, 0.34f), _e887, vec3((0.4f * _e889))) * _e856) * (0.72f + (0.5f * exp((_e894 * -900f)))));
param_104 = max(_e877, (0.004f - abs(_e901)));
param_105 = 0f;
wvPt_f((&param_102), (&param_103), (&param_104), (&param_105));
let _e906 = param_102;
(*col_2) = _e906;
let _e908 = wvMir;
let _e910 = wvDim;
let _e917 = (*col_2);
(*col_2) = (_e917 + ((((vec3<f32>(1f, 0.62f, 0.28f) * _e856) * _e908) * (0.08f + (0.2f * _e910))) * exp((_e894 * -18f))));
}
let _e919 = wvDe;
param_106 = _e557;
param_107 = vec2<f32>(0f, -0.025f);
param_108 = vec2<f32>(_e919, 0.032f);
let _e921 = wvBox_f((&param_106), (&param_107), (&param_108));
let _e922 = wvDe;
param_109 = _e557;
param_110 = vec2<f32>((0.02f - _e922), 0.07f);
param_111 = vec2<f32>(0.012f, 0.09f);
let _e925 = wvBox_f((&param_109), (&param_110), (&param_111));
let _e927 = wvDk;
let _e928 = wvLit;
let _e929 = q_4[1u];
param_112 = -0.012f;
param_113 = 0.004f;
let _e938 = q_4[1u];
param_114 = _e938;
let _e939 = wvSs_f((&param_112), (&param_113), (&param_114));
let _e944 = (*col_2);
param_115 = _e944;
param_116 = mix(_e927, _e928, vec3(((0.14f + (0.12f * fract((sin((floor((_e929 * 60f)) + _e559)) * 9.7f)))) + (0.25f * _e939))));
param_117 = min(_e921, _e925);
param_118 = _e562;
wvPt_f((&param_115), (&param_116), (&param_117), (&param_118));
let _e945 = param_115;
(*col_2) = _e945;
let _e946 = q_4[0u];
let _e947 = (_e946 > 0.05f);
let _e949 = wvK;
param_119 = _e949;
param_120 = select(0i, 1i, _e947);
let _e950 = wvFoot_f((&param_119), (&param_120));
ft_1 = _e950;
let _e951 = wvK;
if ((_e951 == 4i) && _e947) {
let _e955 = given.uHits;
let _e960 = ft_1[1u];
ft_1[1u] = (_e960 + ((0.5f * _e955) * (1f - _e955)));
}
let _e962 = wvX;
if _e947 {
phi_6038_ = _e584;
} else {
phi_6038_ = (0.07f - _e583);
}
let _e965 = phi_6038_;
let _e968 = wvHip;
let _e969 = wvNod;
if _e947 {
phi_6040_ = _e584;
} else {
phi_6040_ = (0.07f - _e583);
}
let _e972 = phi_6040_;
let _e975 = (*col_2);
param_121 = _e975;
let _e976 = (*p_4);
param_122 = _e976;
param_123 = _e560;
param_124 = ((_e962 + _e965) * _e560);
param_125 = (_e968 + (_e969 * _e972));
let _e977 = ft_1;
param_126 = _e977;
param_127 = _e562;
param_128 = _e578;
wvLeg_f((&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
let _e978 = param_121;
(*col_2) = _e978;
return;
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e479 = (*x_2);
let _e481 = (clamp(_e479, 0f, 1f) * 15f);
let _e483 = i32(floor(_e481));
let _e486 = given.uBands[_e483];
let _e491 = given.uBands[min((_e483 + 1i), 15i)];
return mix(_e486, _e491, fract(_e481));
}
fn wvHouse_f(col_3: ptr<function, vec3<f32>>) {
var q_5: vec2<f32>;
var pipe: vec2<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var gp: vec2<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var param_174: f32;
var param_175: f32;
var param_176: vec3<f32>;
var param_177: vec3<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: vec3<f32>;
var param_191: vec3<f32>;
var param_192: f32;
var param_193: f32;
var param_194: vec3<f32>;
var param_195: vec3<f32>;
var param_196: f32;
var param_197: f32;
var e: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: f32;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec3<f32>;
var param_218: vec3<f32>;
var param_219: f32;
var param_220: f32;
var wq: vec2<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: vec2<f32>;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: vec3<f32>;
var param_232: vec3<f32>;
var param_233: f32;
var param_234: f32;
var param_235: vec3<f32>;
var param_236: vec3<f32>;
var param_237: f32;
var param_238: f32;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: f32;
var param_245: f32;
var phi_6024_: vec3<f32>;
var phi_6021_: vec3<f32>;
var phi_6017_: vec3<f32>;
var phi_6014_: f32;
var phi_6018_: f32;
var phi_6025_: vec3<f32>;
var phi_6027_: f32;
let _e601 = wvQ;
q_5 = _e601;
let _e602 = wvK;
let _e603 = f32(_e602);
let _e604 = wvS;
let _e605 = wvW;
let _e606 = wvH;
let _e607 = wvRise;
let _e608 = wvPx;
let _e609 = (_e608 / _e604);
let _e610 = (_e606 + _e607);
let _e611 = (_e610 + 0.17f);
let _e612 = wvTn;
let _e613 = (_e605 * 0.72f);
let _e614 = -(_e605);
let _e615 = (_e614 + _e613);
let _e617 = q_5[1u];
let _e619 = max((_e617 - _e611), 0f);
let _e621 = wvSun[0u];
let _e622 = wvX;
let _e624 = (_e621 - (_e622 * _e604));
pipe = vec2<f32>((_e605 * 0.45f), (_e606 + (_e607 * 0.5f)));
let _e630 = q_5[0u];
let _e632 = pipe[0u];
let _e640 = given.uTime;
let _e655 = ((((_e630 - _e632) - ((0.06f * _e619) * _e619)) - ((0.05f * _e619) * sin((((_e619 * 2.6f) - (_e640 * 0.33f)) + (_e603 * 2f))))) - ((0.03f * _e619) * sin((((_e619 * 6f) - (_e640 * 0.5f)) + _e603))));
let _e657 = (0.022f + (0.085f * _e619));
let _e673 = (_e603 * 9f);
param_129 = vec2<f32>((((_e655 / _e657) * 1.2f) + 7f), (((_e619 * 5f) - (_e640 * 0.22f)) + _e673));
let _e676 = noise_f((&param_129));
param_130 = 0f;
param_131 = 0.05f;
param_132 = _e619;
let _e680 = wvSs_f((&param_130), (&param_131), (&param_132));
let _e682 = (*col_3);
let _e683 = wvMs;
let _e684 = wvTop;
let _e687 = wvKc;
let _e688 = wvDim;
let _e692 = wvLv;
param_133 = (0.1f + (0.2f * _e603));
let _e699 = band_f((&param_133));
let _e705 = wvMir;
(*col_3) = mix(_e682, mix((mix(_e683, _e684, vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.92f), (_e687 * (0.35f + (0.5f * _e688))), vec3((0.25f + (0.45f * _e692)))), vec3(((min(((((exp(((-(_e655) * _e655) / (_e657 * _e657))) * exp((_e619 * -1.15f))) * (0.45f + (0.75f * _e676))) * _e680) * (0.4f + (0.75f * _e699))), 1f) * 0.8f) * _e705)));
param_134 = -0.6f;
param_135 = 0.35f;
param_136 = -(_e624);
let _e710 = wvSs_f((&param_134), (&param_135), (&param_136));
let _e711 = q_5[0u];
let _e715 = q_5[1u];
param_137 = vec2<f32>((((_e711 * 34f) + _e673) + 40f), (_e715 * 3f));
let _e718 = noise_f((&param_137));
let _e721 = given.uOwn[6i];
let _e723 = max(-(_e721), 0f);
let _e724 = max(_e721, 0f);
let _e725 = wvDk;
let _e726 = wvLit;
let _e731 = wvDk;
let _e732 = wvLit;
let _e740 = (0.1f + (_e609 * 23f));
let _e741 = q_5[0u];
param_138 = _e740;
param_139 = 0f;
param_140 = abs((fract((_e741 * 16.129032f)) - 0.5f));
let _e746 = wvSs_f((&param_138), (&param_139), (&param_140));
let _e749 = (_e746 * clamp((0.1f / _e740), 0f, 1f));
let _e752 = q_5[1u];
param_141 = (_e606 - 0.1f);
param_142 = _e606;
let _e759 = q_5[1u];
param_143 = _e759;
let _e760 = wvSs_f((&param_141), (&param_142), (&param_143));
let _e764 = (mix(_e725, _e726, vec3((0.06f + (0.12f * _e718)))) * (((1f - (0.45f * _e749)) * (0.8f + (0.35f * clamp((_e752 / _e606), 0f, 1f)))) * (1f - (0.45f * _e760))));
let _e767 = (mix(_e731, _e732, vec3(((0.1f + (0.42f * _e710)) + (0.14f * _e718)))) * (1f - (0.35f * _e749)));
let _e768 = (_e721 > 0f);
phi_6024_ = vec3<f32>(0f, 0f, 0f);
phi_6021_ = _e767;
phi_6017_ = _e764;
if _e768 {
let _e769 = (_e601 * vec2<f32>(11.5f, 9.5f));
gp = _e769;
let _e771 = (0.09f + (_e609 * 8f));
let _e772 = (_e771 * 0.4f);
let _e774 = gp[0u];
param_144 = _e771;
param_145 = _e772;
param_146 = abs((fract((_e774 + 0.5f)) - 0.5f));
let _e779 = wvSs_f((&param_144), (&param_145), (&param_146));
let _e781 = gp[1u];
param_147 = _e771;
param_148 = _e772;
param_149 = abs((fract((_e781 + 0.5f)) - 0.5f));
let _e786 = wvSs_f((&param_147), (&param_148), (&param_149));
param_150 = ((_e601 * vec2<f32>(9f, 7f)) + vec2((_e603 * 5f)));
let _e796 = noise_f((&param_150));
let _e803 = q_5[1u];
param_151 = (((_e601 * vec2<f32>(21f, 17f)) + vec2((_e603 * 3f))) + vec2<f32>((0.15f * sin(((_e640 * 0.4f) + (_e803 * 3f)))), 0f));
let _e810 = noise_f((&param_151));
let _e813 = wvOn;
let _e816 = clamp((0.5f + (0.6f * _e813)), 0f, 1f);
let _e818 = q_5[1u];
param_152 = -0.04f;
param_153 = 0.1f;
param_154 = ((((_e796 * 0.6f) + (_e810 * 0.4f)) - 0.28f) - ((0.55f * _e818) / _e610));
let _e822 = wvSs_f((&param_152), (&param_153), (&param_154));
let _e823 = wvMid;
let _e824 = wvTop;
let _e827 = wvKc;
param_155 = (floor((_e769 + vec2<f32>(0.5f, 0.5f))) + vec2(_e603));
let _e832 = hash21_f((&param_155));
let _e837 = wvDim;
let _e843 = wvKc;
let _e851 = wvDk;
let _e853 = wvLit;
let _e857 = mix(mix(mix((mix(_e823, _e824, vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.9f), (_e827 * (0.8f + (0.3f * _e832))), vec3((0.25f + ((0.65f * _e816) * mix(0.6f, 1f, _e837))))), mix(vec3<f32>(0.07f, 0.12f, 0.06f), (_e843 * vec3<f32>(0.22f, 0.34f, 0.14f)), vec3((0.6f * _e816))), vec3((_e822 * 0.85f))), ((_e851 * 1.2f) + (_e853 * 0.12f)), vec3((max(_e779, _e786) * clamp(((0.12f / _e771) + 0.25f), 0f, 1f))));
let _e858 = vec3(_e724);
phi_6024_ = _e857;
phi_6021_ = mix(_e767, (_e857 * (0.82f + (0.25f * _e710))), _e858);
phi_6017_ = mix(_e764, _e857, _e858);
}
let _e865 = phi_6024_;
let _e867 = phi_6021_;
let _e869 = phi_6017_;
let _e870 = (_e721 < 0f);
phi_6014_ = _e606;
if _e870 {
phi_6014_ = (_e606 * (1f - (0.8f * min((_e723 * 1.5f), 1f))));
}
let _e877 = phi_6014_;
let _e878 = pipe[0u];
let _e880 = pipe[1u];
let _e884 = pipe[1u];
param_156 = _e601;
param_157 = vec2<f32>(_e878, ((_e880 + _e611) * 0.5f));
param_158 = vec2<f32>(0.017f, ((_e611 - _e884) * 0.5f));
let _e888 = wvBox_f((&param_156), (&param_157), (&param_158));
let _e889 = pipe[0u];
param_159 = _e601;
param_160 = vec2<f32>(_e889, (_e610 + 0.16f));
param_161 = vec2<f32>(0.028f, 0.012f);
let _e892 = wvBox_f((&param_159), (&param_160), (&param_161));
let _e894 = wvDk;
let _e895 = wvLit;
let _e896 = q_5[0u];
let _e897 = pipe[0u];
param_162 = -0.02f;
param_163 = 0.02f;
param_164 = (((_e896 - _e897) * _e624) * 9f);
let _e901 = wvSs_f((&param_162), (&param_163), (&param_164));
let _e906 = (*col_3);
param_165 = _e906;
param_166 = mix(_e894, _e895, vec3((0.2f + (0.3f * _e901))));
param_167 = min(_e888, _e892);
param_168 = _e612;
wvPt_f((&param_165), (&param_166), (&param_167), (&param_168));
let _e907 = param_165;
(*col_3) = _e907;
phi_6018_ = _e607;
if _e870 {
phi_6018_ = (_e607 * (1f - (0.7f * min((_e723 * 1.5f), 1f))));
}
let _e914 = phi_6018_;
let _e917 = (_e877 * 0.5f);
let _e919 = (_e605 - _e615);
param_169 = _e601;
param_170 = vec2<f32>(((_e615 + _e605) * 0.5f), _e917);
param_171 = vec2<f32>((_e919 * 0.5f), (_e917 + 0.01f));
let _e923 = wvBox_f((&param_169), (&param_170), (&param_171));
let _e924 = (*col_3);
param_172 = _e924;
param_173 = _e869;
param_174 = _e923;
param_175 = _e612;
wvPt_f((&param_172), (&param_173), (&param_174), (&param_175));
let _e925 = param_172;
(*col_3) = _e925;
let _e926 = q_5[0u];
let _e928 = (_e605 * 0.36f);
let _e930 = abs(((_e926 + _e605) - _e928));
let _e935 = (_e877 + (_e914 * (1f - ((_e930 * 2f) / _e613))));
let _e936 = (_e930 - _e928);
let _e937 = q_5[1u];
let _e941 = q_5[1u];
let _e944 = (*col_3);
param_176 = _e944;
param_177 = _e867;
param_178 = max(max(_e936, ((_e937 - _e935) * 0.7f)), -(_e941));
param_179 = _e612;
wvPt_f((&param_176), (&param_177), (&param_178), (&param_179));
let _e945 = param_176;
(*col_3) = _e945;
let _e946 = q_5[1u];
let _e948 = ((_e946 - _e877) / _e914);
let _e949 = (_e948 * _e613);
let _e952 = q_5[0u];
let _e954 = q_5[0u];
let _e967 = (_e948 * 5f);
param_180 = 0f;
param_181 = 0.35f;
param_182 = fract(_e967);
let _e969 = wvSs_f((&param_180), (&param_181), (&param_182));
param_183 = 0.12f;
param_184 = 0.25f;
param_185 = _e604;
let _e972 = wvSs_f((&param_183), (&param_184), (&param_185));
let _e974 = wvDk;
let _e975 = wvLit;
let _e981 = q_5[0u];
param_186 = vec2<f32>(((_e981 * 20f) + 50f), (floor(_e967) * 7f));
let _e987 = noise_f((&param_186));
let _e990 = ((mix(_e974, _e975, vec3((0.24f + (0.1f * _e718)))) * mix(0.88f, (0.75f + (0.25f * _e969)), _e972)) * (0.9f + (0.25f * _e987)));
phi_6025_ = _e990;
if _e768 {
phi_6025_ = mix(_e990, (_e865 * 1.06f), vec3(_e724));
}
let _e995 = phi_6025_;
let _e996 = wvLit;
param_187 = 0.1f;
param_188 = 0f;
param_189 = (1f - _e948);
let _e998 = wvSs_f((&param_187), (&param_188), (&param_189));
let _e1002 = (*col_3);
param_190 = _e1002;
param_191 = mix(_e995, _e996, vec3((_e998 * 0.6f)));
param_192 = max((max(((_e615 - (_e949 * 0.5f)) - _e952), (((_e954 - _e605) - 0.05f) + (_e949 * 0.27f))) * 0.8f), (max((-0.12f - _e948), (_e948 - 1f)) * _e914));
param_193 = _e612;
wvPt_f((&param_190), (&param_191), (&param_192), (&param_193));
let _e1003 = param_190;
(*col_3) = _e1003;
let _e1004 = wvDk;
let _e1005 = wvLit;
let _e1010 = q_5[1u];
let _e1018 = (*col_3);
param_194 = _e1018;
param_195 = mix(_e1004, _e1005, vec3((0.3f + (0.3f * _e710))));
param_196 = max(((abs(((_e1010 - _e935) - 0.012f)) * 0.7f) - 0.02f), (_e936 - 0.04f));
param_197 = _e612;
wvPt_f((&param_194), (&param_195), (&param_196), (&param_197));
let _e1019 = param_194;
(*col_3) = _e1019;
phi_6027_ = _e877;
if _e870 {
let _e1020 = wvRise;
let _e1024 = min((_e723 * 1.4f), 1f);
let _e1025 = ((_e606 + (_e1020 * 1.05f)) * _e1024);
let _e1029 = ((_e605 + 0.09f) * (0.8f + (0.2f * _e1024)));
let _e1030 = q_5[0u];
let _e1032 = q_5[1u];
e = vec2<f32>((_e1030 / _e1029), ((_e1032 + 0.03f) / _e1025));
let _e1037 = e[1u];
let _e1044 = e[0u];
let _e1046 = e[1u];
let _e1048 = e[0u];
let _e1055 = e[1u];
let _e1056 = clamp(_e1055, 0f, 1f);
let _e1057 = e[0u];
let _e1064 = clamp((_e1057 / max(sqrt(max((1f - (_e1056 * _e1056)), 0f)), 0.12f)), -1f, 1f);
let _e1069 = asin((_e1064 * 0.98f));
param_198 = vec2<f32>((((_e1069 * 30f) + (_e603 * 7f)) + 60f), (_e1056 * 3.5f));
let _e1076 = noise_f((&param_198));
param_199 = vec2<f32>(((_e1069 * 75f) + 90f), ((_e1056 * 7f) + _e603));
let _e1083 = noise_f((&param_199));
let _e1085 = ((_e1076 * 0.65f) + (_e1083 * 0.35f));
param_200 = (0.028f + (_e609 * 2f));
param_201 = 0f;
param_202 = abs((fract(((_e1056 * 4.2f) + ((0.04f * _e1064) * _e1064))) - 0.1f));
let _e1095 = wvSs_f((&param_200), (&param_201), (&param_202));
let _e1096 = q_5[0u];
param_203 = vec2<f32>((((_e1096 * 40f) + _e673) + 30f), 1f);
let _e1101 = noise_f((&param_203));
let _e1104 = wvDk;
let _e1105 = wvLit;
let _e1106 = (_e1064 * clamp(((_e624 * 8f) + 0.5f), -1f, 1f));
param_204 = -0.9f;
param_205 = 1f;
param_206 = _e1106;
let _e1107 = wvSs_f((&param_204), (&param_205), (&param_206));
let _e1121 = wvLit;
param_207 = 0.72f;
param_208 = 1f;
param_209 = _e1106;
let _e1123 = wvSs_f((&param_207), (&param_208), (&param_209));
let _e1132 = q_5[1u];
let _e1137 = (*col_3);
param_210 = _e1137;
param_211 = mix(((mix(_e1104, _e1105, vec3((0.16f + ((0.5f * _e1107) * (0.5f + (0.8f * _e1085)))))) * (0.62f + (0.7f * _e1085))) * (1f - (0.4f * _e1095))), (_e1121 * 1.05f), vec3(((0.55f * _e1123) * _e1085)));
param_212 = max((((length(vec2<f32>((_e1044 / (0.9f + (0.1f * sin((3.1415927f * clamp(_e1037, 0f, 1f)))))), (max(_e1046, 0f) * (0.92f + (0.08f * abs(_e1048)))))) - 1f) * min(_e1029, _e1025)) * 0.9f), ((-0.03f - _e1132) + (0.035f * (_e1101 - 0.5f))));
param_213 = _e612;
wvPt_f((&param_210), (&param_211), (&param_212), (&param_213));
let _e1138 = param_210;
(*col_3) = _e1138;
let _e1139 = wvDk;
let _e1140 = wvLit;
param_214 = _e601;
param_215 = vec2<f32>(0f, _e1025);
param_216 = vec2<f32>(0.028f, 0.04f);
let _e1143 = wvBox_f((&param_214), (&param_215), (&param_216));
let _e1144 = (*col_3);
param_217 = _e1144;
param_218 = mix(_e1139, _e1140, vec3<f32>(0.3f, 0.3f, 0.3f));
param_219 = _e1143;
param_220 = _e612;
wvPt_f((&param_217), (&param_218), (&param_219), (&param_220));
let _e1145 = param_217;
(*col_3) = _e1145;
phi_6027_ = _e606;
}
let _e1147 = phi_6027_;
let _e1151 = (_e601 - vec2<f32>(mix(_e615, _e605, 0.47f), (_e1147 * 0.52f)));
wq = _e1151;
let _e1159 = (vec2<f32>(min((_e919 * 0.26f), 0.13f), min(0.11f, (_e1147 * 0.25f))) * (1f - (0.99f * _e724)));
let _e1162 = floor(((_e1151 / _e1159) + vec2<f32>(1f, 1f)));
let _e1163 = (0.012f + _e609);
let _e1164 = (0.012f - _e609);
let _e1166 = wq[0u];
param_221 = _e1163;
param_222 = _e1164;
param_223 = abs(_e1166);
let _e1168 = wvSs_f((&param_221), (&param_222), (&param_223));
let _e1170 = wq[1u];
param_224 = _e1163;
param_225 = _e1164;
param_226 = abs(_e1170);
let _e1172 = wvSs_f((&param_224), (&param_225), (&param_226));
param_227 = (_e1162 + vec2((_e603 * 3f)));
let _e1177 = hash21_f((&param_227));
let _e1181 = given.uKeys;
let _e1188 = ((0.75f + (0.4f * _e1177)) + (_e1181 * step(0.5f, fract((dot(_e1162, vec2<f32>(0.5f, 0.25f)) + (0.3f * _e603))))));
param_228 = _e1151;
param_229 = vec2<f32>(0f, 0f);
param_230 = _e1159;
let _e1189 = wvBox_f((&param_228), (&param_229), (&param_230));
let _e1191 = (1f - _e724);
let _e1196 = (*col_3);
param_231 = _e1196;
param_232 = (_e867 * 0.55f);
param_233 = ((_e1189 - (0.025f * _e1191)) + (0.02f * _e724));
param_234 = _e612;
wvPt_f((&param_231), (&param_232), (&param_233), (&param_234));
let _e1197 = param_231;
(*col_3) = _e1197;
let _e1198 = wvDk;
let _e1200 = wvTop;
let _e1203 = wvKc;
let _e1207 = wvOn;
let _e1212 = wvDk;
let _e1219 = (*col_3);
param_235 = _e1219;
param_236 = mix(mix(((_e1198 * 0.8f) + (_e1200 * 0.12f)), (_e1203 * (0.75f + (0.25f * _e1188))), vec3(clamp((_e1207 * _e1188), 0f, 1f))), _e1212, vec3((max(_e1168, _e1172) * 0.8f)));
param_237 = (_e1189 + (0.03f * _e724));
param_238 = (_e612 * 0.45f);
wvPt_f((&param_235), (&param_236), (&param_237), (&param_238));
let _e1220 = param_235;
(*col_3) = _e1220;
let _e1222 = wvKc;
let _e1223 = wvOn;
param_239 = _e601;
param_240 = vec2<f32>((_e614 + _e928), (_e1147 * 0.42f));
param_241 = vec2<f32>(((_e605 * 0.12240001f) * _e1191), (_e1147 * 0.4f));
let _e1236 = wvBox_f((&param_239), (&param_240), (&param_241));
let _e1239 = (*col_3);
param_242 = _e1239;
param_243 = mix((_e867 * 0.5f), _e1222, vec3((clamp((_e1223 - 0.45f), 0f, 1f) * 0.3f)));
param_244 = (_e1236 + (0.01f * _e724));
param_245 = _e612;
wvPt_f((&param_242), (&param_243), (&param_244), (&param_245));
let _e1240 = param_242;
(*col_3) = _e1240;
let _e1241 = wvKc;
let _e1242 = wvOn;
let _e1245 = wvMir;
let _e1247 = wvDim;
let _e1251 = dot(_e1151, _e1151);
let _e1256 = (*col_3);
(*col_3) = (_e1256 + ((((_e1241 * min(_e1242, 1.2f)) * _e1245) * (0.04f + (0.1f * _e1247))) * exp((_e1251 * -26f))));
if _e768 {
let _e1261 = ((_e601 - vec2<f32>(0f, (_e611 * 0.45f))) * vec2<f32>(1f, 0.8f));
let _e1262 = wvKc;
let _e1264 = wvOn;
let _e1268 = wvMir;
let _e1270 = wvDim;
let _e1274 = dot(_e1261, _e1261);
let _e1279 = (*col_3);
(*col_3) = (_e1279 + (((((_e1262 * _e724) * clamp((0.2f + _e1264), 0f, 1f)) * _e1268) * (0.03f + (0.2f * _e1270))) * exp((_e1274 * -9f))));
}
return;
}
fn wvKind_f(k_1: ptr<function, i32>) -> vec3<f32> {
var c_8: vec3<f32>;
let _e480 = (*k_1);
let _e483 = given.uKind[_e480];
c_8 = _e483;
let _e485 = c_8[0u];
let _e487 = c_8[1u];
let _e489 = c_8[2u];
return mix((_e483 / vec3(max(max(_e485, max(_e487, _e489)), 0.15f))), vec3<f32>(1f, 0.72f, 0.36f), vec3<f32>(0.55f, 0.55f, 0.55f));
}
fn wvLevel_f(k_2: ptr<function, i32>) -> f32 {
var phi_6003_: f32;
var phi_6004_: f32;
var phi_6005_: f32;
var phi_6006_: f32;
let _e479 = (*k_2);
if (_e479 == 0i) {
let _e482 = given.uDrone;
phi_6006_ = _e482;
} else {
let _e483 = (*k_2);
if (_e483 == 1i) {
let _e486 = given.uPad;
phi_6005_ = _e486;
} else {
let _e487 = (*k_2);
if (_e487 == 2i) {
let _e490 = given.uTexture;
phi_6004_ = _e490;
} else {
let _e491 = (*k_2);
if (_e491 == 3i) {
let _e494 = given.uPhrase;
phi_6003_ = _e494;
} else {
let _e496 = given.uHits;
phi_6003_ = _e496;
}
let _e498 = phi_6003_;
phi_6004_ = _e498;
}
let _e500 = phi_6004_;
phi_6005_ = _e500;
}
let _e502 = phi_6005_;
phi_6006_ = _e502;
}
let _e504 = phi_6006_;
return _e504;
}
fn wvTo_f(x_3: ptr<function, f32>, a_3: ptr<function, f32>, b_2: ptr<function, f32>) -> f32 {
let _e481 = (*x_3);
let _e483 = (*a_3);
let _e484 = (*b_2);
let _e486 = (*x_3);
return mix(1f, select(_e484, _e483, (_e481 < 0f)), abs(_e486));
}
fn wvHalf_f(w_1: ptr<function, f32>) -> f32 {
var param_246: f32;
var param_247: f32;
var param_248: f32;
let _e482 = (*w_1);
let _e485 = given.uOwn[5i];
param_246 = _e485;
param_247 = 1.35f;
param_248 = 0.58f;
let _e486 = wvTo_f((&param_246), (&param_247), (&param_248));
return (_e482 * _e486);
}
fn wvTake_f(p_5: ptr<function, vec2<f32>>, k_3: ptr<function, i32>, at: ptr<function, vec4<f32>>) {
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: i32;
var param_254: i32;
var param_255: f32;
var phi_6009_: f32;
let _e489 = (*k_3);
let _e490 = f32(_e489);
let _e493 = given.uOwn[5i];
let _e494 = (*k_3);
wvK = _e494;
let _e495 = (*k_3);
let _e497 = table_0[_e495];
wvKd = _e497;
let _e499 = (*at)[1u];
wvS = _e499;
let _e501 = (*at)[0u];
let _e502 = wvS;
wvX = (_e501 / _e502);
let _e505 = (*at)[2u];
param_249 = _e505;
let _e506 = wvHalf_f((&param_249));
wvW = _e506;
let _e508 = (*at)[3u];
param_250 = _e493;
param_251 = 0.7f;
param_252 = 2.1f;
let _e509 = wvTo_f((&param_250), (&param_251), (&param_252));
wvH = (_e508 * _e509);
let _e511 = wvW;
wvDe = max((_e511 + 0.08f), 0.41f);
let _e517 = (_e490 * 0.37f);
wvRise = ((0.3f * (1f + (0.7f * _e493))) * (0.8f + (0.4f * fract(_e517))));
let _e522 = wvKd;
param_253 = _e522;
let _e523 = wvLevel_f((&param_253));
wvLv = _e523;
let _e524 = wvHaz;
let _e525 = wvS;
wvTn = (_e524 * exp((_e525 * -4.2f)));
let _e530 = wvKd;
param_254 = _e530;
let _e531 = wvKind_f((&param_254));
wvKc = _e531;
let _e532 = wvKd;
if (_e532 == 3i) {
let _e534 = wvKc;
let _e535 = wvLv;
wvKc = mix(vec3<f32>(1f, 0.74f, 0.27f), _e534, vec3((0.6f * _e535)));
}
let _e539 = wvKd;
let _e543 = given.uEnergy;
let _e546 = wvLv;
let _e550 = given.uCue;
let _e554 = given.uHits;
let _e558 = given.uOwn[3i];
wvOn = (((select(0.22f, 0.75f, (_e539 == 3i)) + ((0.6f + (0.5f * _e543)) * _e546)) + (0.6f * _e550)) + ((0.7f * _e554) * abs(_e558)));
let _e562 = wvKc;
let _e563 = wvLv;
let _e567 = wvDim;
wvLamp = ((_e562 * (0.1f + (0.4f * _e563))) * _e567);
let _e570 = given.uPhrase;
let _e573 = given.uTime;
wvNod = ((_e570 * 0.04f) * sin(((_e573 * 0.8f) + (_e490 * 1.1f))));
let _e579 = wvF;
let _e581 = given.uTravel;
let _e593 = given.uLevel;
let _e596 = wvFl;
wvHip = ((((_e579 - (0.02f * cos((6.2831855f * ((_e581 * 0.5668f) + _e517))))) - ((0.48f * _e550) * (1f - _e550))) - (0.035f * _e593)) - _e596);
let _e598 = wvHz;
let _e599 = wvE;
let _e600 = wvS;
let _e602 = (_e598 - (_e599 * _e600));
let _e604 = (*p_5)[1u];
wvU = (_e604 < _e602);
let _e607 = (*p_5)[0u];
let _e608 = (*at)[0u];
let _e610 = (*p_5)[1u];
let _e614 = wvS;
wvQ = (vec2<f32>((_e607 - _e608), abs((_e610 - _e602))) / vec2(_e614));
let _e617 = wvU;
if _e617 {
let _e618 = wvRip;
let _e620 = wvQ[1u];
let _e623 = wvQ;
wvQ = (_e623 + (_e618 * (0.3f + _e620)));
}
let _e625 = wvU;
if _e625 {
let _e626 = wvWet;
let _e629 = wvQ[1u];
phi_6009_ = ((_e626 * 0.8f) * exp((_e629 * -0.22f)));
} else {
phi_6009_ = 1f;
}
let _e635 = phi_6009_;
wvMir = _e635;
let _e636 = wvHip;
let _e638 = wvQ[1u];
wvQ[1u] = (_e638 - _e636);
let _e640 = wvNod;
param_255 = _e640;
let _e641 = rot_f((&param_255));
let _e642 = wvQ;
wvQ = (_e641 * _e642);
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_354_: bool;
var phi_361_: bool;
var phi_368_: bool;
let _e480 = (*uv)[0u];
let _e481 = (_e480 < 0f);
phi_354_ = _e481;
if !(_e481) {
let _e483 = (*uv)[0u];
phi_354_ = (_e483 > 1f);
}
let _e486 = phi_354_;
phi_361_ = _e486;
if !(_e486) {
let _e489 = (*uv)[1u];
phi_361_ = (_e489 < 0f);
}
let _e492 = phi_361_;
phi_368_ = _e492;
if !(_e492) {
let _e495 = (*uv)[1u];
phi_368_ = (_e495 > 1f);
}
let _e498 = phi_368_;
if _e498 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e499 = (*uv);
let _e500 = textureSample(uMapT, uMapS, _e499);
return _e500;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e479 = (*n);
return fract((sin((_e479 * 127.1f)) * 43758.547f));
}
fn wvTri_f(x_4: ptr<function, f32>) -> f32 {
var param_256: f32;
var param_257: f32;
let _e481 = (*x_4);
let _e482 = floor(_e481);
param_256 = (_e482 + 31f);
let _e484 = hash11_f((&param_256));
param_257 = (_e482 + 32f);
let _e486 = hash11_f((&param_257));
let _e487 = (*x_4);
return mix(_e484, _e486, (_e487 - _e482));
}
fn wvRange_f(x_5: ptr<function, f32>) -> f32 {
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
let _e484 = (*x_5);
param_258 = _e484;
let _e485 = wvTri_f((&param_258));
let _e489 = (*x_5);
param_259 = ((_e489 * 2.9f) + 3f);
let _e492 = wvTri_f((&param_259));
let _e497 = (*x_5);
param_260 = ((_e497 * 7.3f) + 7f);
let _e500 = wvTri_f((&param_260));
let _e503 = (*x_5);
param_261 = ((_e503 * 17f) + 2f);
let _e506 = wvTri_f((&param_261));
let _e509 = (*x_5);
param_262 = (_e509 * 41f);
let _e511 = wvTri_f((&param_262));
return (((((0.06f + ((0.5f * _e485) * _e485)) + ((0.4f * _e492) * (0.3f + _e485))) + (0.16f * _e500)) + (0.07f * _e506)) + (0.03f * _e511));
}
fn wvSky_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
let _e498 = (*p_6)[1u];
let _e499 = wvHz;
let _e500 = (_e498 - _e499);
let _e501 = wvLow;
let _e502 = wvMid;
param_263 = 0f;
param_264 = 0.22f;
param_265 = _e500;
let _e503 = wvSs_f((&param_263), (&param_264), (&param_265));
let _e506 = wvTop;
param_266 = 0.12f;
param_267 = 0.62f;
param_268 = _e500;
let _e507 = wvSs_f((&param_266), (&param_267), (&param_268));
let _e510 = (*p_6);
let _e511 = wvSun;
let _e512 = (_e510 - _e511);
let _e514 = (*p_6)[0u];
let _e517 = given.uTime;
let _e522 = (*p_6)[0u];
let _e525 = vec2<f32>((((_e514 * 1.1f) + (_e517 * 0.003f)) + 20f), ((_e500 * 9f) + (0.6f * _e522)));
param_269 = _e525;
let _e526 = noise_f((&param_269));
param_270 = ((_e525 * vec2<f32>(2.3f, 2.7f)) + vec2<f32>(4f, 4f));
let _e530 = noise_f((&param_270));
param_271 = ((_e525 * vec2<f32>(6f, 5f)) + vec2<f32>(9f, 9f));
let _e535 = noise_f((&param_271));
param_272 = 0.46f;
param_273 = 0.72f;
param_274 = (((_e526 * 0.55f) + (_e530 * 0.3f)) + (_e535 * 0.15f));
let _e538 = wvSs_f((&param_272), (&param_273), (&param_274));
param_275 = 0.02f;
param_276 = 0.14f;
param_277 = _e500;
let _e539 = wvSs_f((&param_275), (&param_276), (&param_277));
param_278 = 0.75f;
param_279 = 0.3f;
param_280 = _e500;
let _e541 = wvSs_f((&param_278), (&param_279), (&param_280));
let _e542 = ((_e538 * _e539) * _e541);
let _e543 = wvMs;
let _e544 = wvTop;
let _e549 = wvGlow;
let _e551 = length((_e512 * vec2<f32>(0.8f, 1.5f)));
let _e559 = dot(_e512, _e512);
return (mix(mix(mix(_e501, _e502, vec3(_e503)), _e506, vec3(_e507)), mix(_e543, _e544, vec3<f32>(0.45f, 0.45f, 0.45f)), vec3((_e542 * 0.55f))) + (_e549 * (((0.3f * exp((_e551 * -4.2f))) * (1f - (0.4f * _e542))) + (0.1f * exp((_e559 * -90f))))));
}
fn wvRing_f(g_2: ptr<function, vec2<f32>>, c_9: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, a_4: ptr<function, f32>) -> f32 {
let _e482 = (*g_2);
let _e483 = (*c_9);
let _e486 = (*r_1);
let _e487 = (length((_e482 - _e483)) - _e486);
let _e488 = (*a_4);
return ((_e488 * exp(((-(_e487) * _e487) * 160f))) * sin((_e487 * 62f)));
}
fn wvPick_f(a_5: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>, c_10: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, e_1: ptr<function, vec3<f32>>, f_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e485 = given.uVar;
if (_e485 > 0.5f) {
let _e487 = (*d_2);
(*a_5) = _e487;
let _e488 = (*e_1);
(*b_3) = _e488;
let _e489 = (*f_1);
(*c_10) = _e489;
}
let _e490 = (*b_3);
let _e493 = given.uOwn[0i];
let _e495 = (*a_5);
let _e496 = (*c_10);
return mix(_e490, select(_e496, _e495, vec3((_e493 < 0f))), vec3(abs(_e493)));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: vec3<f32>;
var param_288: vec3<f32>;
var param_289: vec3<f32>;
var param_290: vec3<f32>;
var param_291: vec3<f32>;
var param_292: vec3<f32>;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var param_295: vec3<f32>;
var param_296: vec3<f32>;
var param_297: vec3<f32>;
var param_298: vec3<f32>;
var param_299: vec3<f32>;
var param_300: vec3<f32>;
var param_301: vec3<f32>;
var param_302: vec3<f32>;
var param_303: vec3<f32>;
var param_304: vec3<f32>;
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
var param_320: vec3<f32>;
var param_321: vec3<f32>;
var param_322: vec3<f32>;
var v_1: vec4<f32>;
var at_1: array<vec4<f32>, 5>;
var g_3: vec2<f32>;
var gw: vec2<f32>;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var ft_2: vec3<f32>;
var param_333: i32;
var param_334: i32;
var param_335: f32;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: f32;
var param_339: f32;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: f32;
var param_343: f32;
var param_344: vec2<f32>;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var sp: vec2<f32>;
var param_348: vec2<f32>;
var m_2: vec2<f32>;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: vec2<f32>;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: vec2<f32>;
var param_364: vec2<f32>;
var param_365: vec2<f32>;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: vec2<f32>;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: vec2<f32>;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: vec2<f32>;
var param_385: vec2<f32>;
var param_386: f32;
var param_387: vec2<f32>;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var pc: vec4<f32>;
var param_391: vec2<f32>;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var pl_1: vec2<f32>;
var param_398: f32;
var param_399: vec2<f32>;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: i32;
var param_406: i32;
var up_1: array<i32, 5>;
var lo_1: array<i32, 5>;
var param_407: vec2<f32>;
var param_408: i32;
var param_409: vec4<f32>;
var param_410: vec3<f32>;
var param_411: vec2<f32>;
var param_412: i32;
var param_413: vec4<f32>;
var param_414: vec3<f32>;
var param_415: vec2<f32>;
var phi_6041_: vec2<f32>;
var phi_6042_: f32;
var phi_6043_: f32;
var phi_6044_: i32;
var phi_6110_: vec4<f32>;
var phi_6112_: vec2<f32>;
var phi_6047_: f32;
var phi_6045_: i32;
var phi_6119_: f32;
var local: f32;
var phi_6070_: f32;
var phi_6063_: f32;
var phi_6050_: f32;
var phi_6051_: vec2<f32>;
var phi_6052_: vec3<f32>;
var phi_6053_: f32;
var phi_6056_: vec3<f32>;
var phi_6057_: vec3<f32>;
var phi_6054_: i32;
var phi_6055_: vec3<f32>;
var phi_5151_: bool;
var phi_6093_: vec3<f32>;
var phi_6078_: i32;
var phi_6091_: vec3<f32>;
var phi_6090_: vec3<f32>;
var phi_6086_: i32;
var phi_6082_: i32;
var phi_6079_: i32;
var phi_5286_: bool;
var phi_5297_: bool;
var phi_6125_: i32;
var phi_5329_: bool;
var phi_5337_: bool;
var phi_6126_: i32;
var phi_6088_: vec3<f32>;
var phi_6080_: i32;
var local_1: i32;
var phi_6087_: vec3<f32>;
var phi_6083_: i32;
var local_2: i32;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: i32;
var local_10: i32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
let _e631 = given.uVar;
let _e632 = (_e631 > 0.5f);
let _e635 = given.uRes[0u];
let _e638 = given.uRes[1u];
let _e641 = clamp(((_e635 / _e638) * 0.5624297f), 0.42f, 1.2f);
let _e644 = given.uOwn[3i];
let _e647 = given.uOwn[4i];
wvPx = (1.3f / _e638);
wvHz = (select(-0.13f, -0.17f, _e632) + (select(0.1f, 0.2f, (_e647 > 0f)) * _e647));
param_281 = _e647;
param_282 = 0.5f;
param_283 = 1.75f;
let _e655 = wvTo_f((&param_281), (&param_282), (&param_283));
wvE = (select(0.36f, 0.26f, _e632) * _e655);
let _e659 = given.uOwn[1i];
let _e660 = max(_e659, 0f);
wvFl = (0.15f * _e660);
let _e662 = wvFl;
let _e663 = wvE;
wvE = (_e663 - _e662);
let _e667 = given.uOwn[2i];
param_284 = _e667;
param_285 = 0.62f;
param_286 = 1.5f;
let _e668 = wvTo_f((&param_284), (&param_285), (&param_286));
wvF = _e668;
wvD = select(0.5f, 0.75f, _e632);
param_287 = vec3<f32>(0.74f, 0.76f, 0.77f);
param_288 = vec3<f32>(0.5f, 0.56f, 0.64f);
param_289 = vec3<f32>(0.03f, 0.05f, 0.12f);
param_290 = vec3<f32>(0.2f, 0.12f, 0.2f);
param_291 = vec3<f32>(0.03f, 0.055f, 0.11f);
param_292 = vec3<f32>(0.1f, 0.12f, 0.15f);
let _e670 = wvPick_f((&param_287), (&param_288), (&param_289), (&param_290), (&param_291), (&param_292));
wvTop = _e670;
param_293 = vec3<f32>(0.8f, 0.81f, 0.8f);
param_294 = vec3<f32>(0.79f, 0.71f, 0.66f);
param_295 = vec3<f32>(0.07f, 0.12f, 0.23f);
param_296 = vec3<f32>(0.5f, 0.2f, 0.2f);
param_297 = vec3<f32>(0.1f, 0.16f, 0.24f);
param_298 = vec3<f32>(0.27f, 0.3f, 0.34f);
let _e671 = wvPick_f((&param_293), (&param_294), (&param_295), (&param_296), (&param_297), (&param_298));
wvMid = _e671;
param_299 = vec3<f32>(0.86f, 0.86f, 0.83f);
param_300 = vec3<f32>(0.96f, 0.72f, 0.5f);
param_301 = vec3<f32>(0.18f, 0.26f, 0.37f);
param_302 = vec3<f32>(0.92f, 0.42f, 0.2f);
param_303 = vec3<f32>(0.5f, 0.37f, 0.3f);
param_304 = vec3<f32>(0.6f, 0.63f, 0.66f);
let _e672 = wvPick_f((&param_299), (&param_300), (&param_301), (&param_302), (&param_303), (&param_304));
wvLow = _e672;
param_305 = vec3<f32>(0.27f, 0.29f, 0.31f);
param_306 = vec3<f32>(0.15f, 0.11f, 0.13f);
param_307 = vec3<f32>(0.012f, 0.018f, 0.04f);
param_308 = vec3<f32>(0.07f, 0.03f, 0.045f);
param_309 = vec3<f32>(0.018f, 0.022f, 0.034f);
param_310 = vec3<f32>(0.012f, 0.014f, 0.018f);
let _e673 = wvPick_f((&param_305), (&param_306), (&param_307), (&param_308), (&param_309), (&param_310));
wvDk = _e673;
param_311 = vec3<f32>(0.62f, 0.63f, 0.62f);
param_312 = vec3<f32>(0.82f, 0.54f, 0.36f);
param_313 = vec3<f32>(0.3f, 0.4f, 0.52f);
param_314 = vec3<f32>(0.75f, 0.32f, 0.18f);
param_315 = vec3<f32>(0.34f, 0.33f, 0.34f);
param_316 = vec3<f32>(0.6f, 0.64f, 0.68f);
let _e674 = wvPick_f((&param_311), (&param_312), (&param_313), (&param_314), (&param_315), (&param_316));
wvLit = _e674;
param_317 = vec3<f32>(0.79f, 0.8f, 0.79f);
param_318 = vec3<f32>(0.86f, 0.68f, 0.56f);
param_319 = vec3<f32>(0.12f, 0.18f, 0.28f);
param_320 = vec3<f32>(0.5f, 0.2f, 0.17f);
param_321 = vec3<f32>(0.16f, 0.18f, 0.23f);
param_322 = vec3<f32>(0.36f, 0.39f, 0.42f);
let _e675 = wvPick_f((&param_317), (&param_318), (&param_319), (&param_320), (&param_321), (&param_322));
wvMs = _e675;
let _e676 = wvMid;
let _e677 = dot(_e676, vec3<f32>(0.33f, 0.33f, 0.33f));
wvDim = clamp((1.15f - (1.5f * _e677)), 0f, 1f);
if _e632 {
phi_6041_ = vec2<f32>((0.16f * _e641), 0.31f);
} else {
let _e684 = wvHz;
let _e688 = given.uOwn[0i];
phi_6041_ = vec2<f32>((0.135f * _e641), ((_e684 + 0.07f) + (0.25f * max(_e688, 0f))));
}
let _e694 = phi_6041_;
wvSun = _e694;
let _e697 = given.uOwn[7i];
let _e698 = (_e697 > 0f);
if _e698 {
let _e699 = wvSun;
let _e702 = wvHz;
wvSun = mix(_e699, vec2<f32>((select(0.06f, -0.06f, _e632) * _e641), (_e702 + select(0.16f, 0.25f, _e632))), vec2(_e697));
}
let _e708 = wvLow;
if _e632 {
phi_6042_ = 0.2f;
} else {
let _e711 = given.uOwn[0i];
phi_6042_ = (0.5f * (1f - abs(_e711)));
}
let _e716 = phi_6042_;
if _e632 {
phi_6043_ = 0.35f;
} else {
let _e721 = given.uOwn[0i];
phi_6043_ = (0.8f - (0.5f * max(-(_e721), 0f)));
}
let _e727 = phi_6043_;
let _e730 = given.uLevel;
let _e734 = given.uCue;
let _e738 = given.uHits;
let _e740 = abs(_e644);
let _e745 = given.uTone;
wvGlow = (((mix(_e708, vec3<f32>(1f, 0.86f, 0.6f), vec3(_e716)) * _e727) * (((0.85f + (0.25f * _e730)) + (0.3f * _e734)) + ((0.6f * _e738) * _e740))) * (1f + (0.1f * _e745)));
let _e751 = given.uSpace;
let _e757 = given.uOwn[0i];
wvHaz = ((select(0.78f, 0.62f, _e632) * (0.9f + (0.25f * _e751))) * (1f - (0.15f * max(_e757, 0f))));
let _e762 = wvHaz;
let _e764 = max(-(_e757), 0f);
wvHaz = min((_e762 + (0.25f * _e764)), 1.1f);
let _e769 = given.uTravel;
phi_6044_ = 0i;
loop {
let _e772 = phi_6044_;
if (_e772 < 5i) {
if _e632 {
let _e775 = table_1[_e772];
phi_6110_ = _e775;
} else {
let _e777 = table_2[_e772];
phi_6110_ = _e777;
}
let _e779 = phi_6110_;
v_1 = _e779;
if (_e644 > 0f) {
let _e781 = v_1;
let _e784 = table_3[_e772];
let _e790 = mix(_e781.xy, vec2<f32>(_e784, (0.205f + (0.01f * f32(_e772)))), vec2(_e644));
v_1[0u] = _e790.x;
v_1[1u] = _e790.y;
} else {
if (_e772 == select(3i, 4i, _e632)) {
let _e797 = v_1;
if _e632 {
phi_6112_ = mix(vec2<f32>(-0.2f, 0.62f), vec2<f32>(-0.08f, 0.3f), vec2(max(_e697, 0f)));
} else {
phi_6112_ = vec2<f32>(-0.08f, 0.4f);
}
let _e803 = phi_6112_;
let _e806 = mix(_e797.xy, _e803, vec2(-(_e644)));
v_1[0u] = _e806.x;
v_1[1u] = _e806.y;
} else {
let _e812 = v_1[0u];
let _e817 = v_1[0u];
v_1[0u] = (_e817 - ((_e644 * select(2.4f, -2.4f, (_e812 < 0f))) / _e641));
}
}
let _e820 = !(_e632);
if ((_e772 == 4i) && _e820) {
let _e826 = v_1[0u];
v_1[0u] = (_e826 - (0.3f * (1f - min(_e641, 1f))));
}
if ((_e772 == 3i) && _e820) {
let _e830 = v_1;
v_1 = mix(_e830, vec4<f32>(0.44f, 0.25f, _e830.z, _e830.w), vec4((((1f - min(_e641, 1f)) * 1.4f) * (1f - _e740))));
}
let _e843 = v_1[0u];
v_1[0u] = (_e843 * _e641);
let _e848 = v_1[1u];
v_1[1u] = (_e848 * mix(0.72f, 1f, min(_e641, 1f)));
let _e850 = v_1;
at_1[_e772] = _e850;
continue;
} else {
break;
}
continuing {
phi_6044_ = (_e772 + 1i);
}
}
let _e853 = wvHz;
let _e855 = (*p_7)[1u];
let _e856 = (_e853 - _e855);
let _e858 = wvE;
let _e859 = (max(_e856, 0.0005f) / _e858);
let _e861 = (*p_7)[0u];
let _e864 = vec2<f32>((_e861 / _e859), (1f / _e859));
g_3 = _e864;
let _e866 = g_3[0u];
let _e869 = g_3[1u];
let _e870 = vec2<f32>((_e866 - (_e769 * 0.085f)), _e869);
gw = _e870;
wvWet = 1f;
wvRip = vec2<f32>(0f, 0f);
let _e871 = (_e856 > 0f);
phi_6070_ = 1f;
phi_6063_ = 0f;
phi_6050_ = 0f;
if _e871 {
let _e872 = wvPx;
let _e873 = wvE;
let _e876 = (_e872 / ((_e873 * _e859) * _e859));
param_323 = 0.02f;
param_324 = 0.5f;
param_325 = _e876;
let _e877 = wvSs_f((&param_323), (&param_324), (&param_325));
param_326 = ((_e870 * vec2<f32>(0.75f, 1.9f)) + vec2<f32>(30f, 30f));
let _e880 = noise_f((&param_326));
param_327 = ((_e870 * vec2<f32>(2.1f, 4.7f)) + vec2<f32>(70f, 70f));
let _e884 = noise_f((&param_327));
let _e888 = given.uDrone;
let _e892 = ((0.5f - (0.2f * _e888)) - (0.9f * _e659));
param_328 = (_e892 - 0.1f);
param_329 = (_e892 + 0.1f);
param_330 = ((_e880 * 0.62f) + (_e884 * 0.38f));
let _e895 = wvSs_f((&param_328), (&param_329), (&param_330));
let _e899 = mix(_e895, clamp((1f - (_e892 * 0.8f)), 0f, 1f), _e877);
let _e901 = gw[1u];
param_331 = (_e870 * vec2<f32>(1.3f, 2.4f));
let _e904 = noise_f((&param_331));
param_332 = ((_e870 * vec2<f32>(5f, 6f)) + vec2<f32>(11f, 11f));
let _e909 = noise_f((&param_332));
let _e915 = exp(((-(_e876) * _e876) * 900f));
let _e917 = (sin((((_e901 * 34f) + (4f * _e904)) + (1.6f * _e909))) * _e915);
phi_6047_ = 0f;
phi_6045_ = 0i;
loop {
let _e919 = phi_6047_;
let _e921 = phi_6045_;
local = _e919;
if (_e921 < 2i) {
let _e926 = select(4i, 3i, ((_e644 < -0.5f) && !(_e632)));
param_333 = _e926;
param_334 = _e921;
let _e927 = wvFoot_f((&param_333), (&param_334));
ft_2 = _e927;
let _e930 = at_1[_e926][0u];
let _e933 = at_1[_e926][1u];
let _e940 = at_1[_e926][2u];
param_335 = _e940;
let _e941 = wvHalf_f((&param_335));
let _e948 = ft_2[0u];
let _e950 = at_1[_e926][1u];
let _e952 = vec2<f32>((((_e930 / _e933) + (f32(((_e921 * 2i) - 1i)) * (max((_e941 + 0.08f), 0.41f) - 0.07f))) + _e948), (1f / _e950));
let _e954 = ft_2[2u];
let _e957 = ft_2[2u];
let _e962 = ft_2[2u];
param_336 = _e864;
param_337 = _e952;
param_338 = (0.05f + (1.3f * _e954));
param_339 = ((0.8f * exp((_e957 * -6f))) * clamp((_e962 * 30f), 0f, 1f));
let _e966 = wvRing_f((&param_336), (&param_337), (&param_338), (&param_339));
let _e967 = (_e919 + _e966);
phi_6119_ = _e967;
if (_e921 == 1i) {
param_340 = _e864;
param_341 = _e952;
param_342 = (0.08f + (0.75f * (1f - _e738)));
param_343 = (1.6f * _e738);
let _e973 = wvRing_f((&param_340), (&param_341), (&param_342), (&param_343));
phi_6119_ = (_e967 + _e973);
}
let _e976 = phi_6119_;
local_4 = _e976;
continue;
} else {
break;
}
continuing {
let _e1645 = local_4;
phi_6047_ = _e1645;
phi_6045_ = (_e921 + 1i);
}
}
let _e979 = local;
let _e980 = (_e979 * _e915);
wvWet = mix(mix(0.34f, 0.1f, max(-(_e659), 0f)), 0.97f, _e899);
let _e986 = given.uTexture;
let _e994 = gw[0u];
let _e997 = gw[1u];
let _e1000 = given.uTime;
param_344 = vec2<f32>(((_e994 * 1.5f) + 9f), (((_e997 * 15f) + (sin((_e1000 * 0.11f)) * 3f)) + 40f));
let _e1007 = noise_f((&param_344));
param_345 = 0f;
param_346 = 0.05f;
param_347 = _e856;
let _e1012 = wvSs_f((&param_345), (&param_346), (&param_347));
wvRip[0u] = ((((0.05f * ((0.35f + (0.9f * _e986)) * (1f - (0.5f * _e660)))) * (_e1007 - 0.5f)) + (0.05f * _e980)) * _e1012);
let _e1018 = wvRip;
wvRip = (_e1018 + ((vec2<f32>(0.03f, 0.02f) * _e917) * (1f - _e899)));
phi_6070_ = _e899;
phi_6063_ = _e917;
phi_6050_ = _e980;
}
let _e1021 = phi_6070_;
let _e1023 = phi_6063_;
let _e1025 = phi_6050_;
if _e871 {
let _e1026 = (*p_7)[0u];
let _e1028 = wvRip[0u];
let _e1031 = wvHz;
let _e1035 = wvRip[1u];
phi_6051_ = vec2<f32>((_e1026 + (_e1028 * 0.4f)), (((_e1031 + (_e856 * 1.05f)) + (_e1035 * 0.5f)) + (0.02f * _e1025)));
} else {
let _e1041 = (*p_7);
phi_6051_ = _e1041;
}
let _e1043 = phi_6051_;
sp = _e1043;
param_348 = _e1043;
let _e1044 = wvSky_f((&param_348));
if _e632 {
let _e1045 = wvSun;
let _e1046 = (_e1043 - _e1045);
m_2 = _e1046;
let _e1047 = length(_e1046);
let _e1048 = (*p_7);
let _e1050 = ((_e1048 * 38f) + vec2<f32>(300f, 300f));
let _e1055 = fract((sin(dot(floor(_e1050), vec2<f32>(12.99f, 78.23f))) * 4375.85f));
if (_e856 < 0f) {
let _e1066 = wvPx;
param_349 = ((0.04f + (_e1066 * 38f)) + (0.05f * fract((_e1055 * 91f))));
param_350 = 0f;
param_351 = length(((fract(_e1050) - vec2<f32>(0.15f, 0.15f)) - (fract((vec2<f32>(713.1f, 1931.7f) * _e1055)) * 0.7f)));
let _e1073 = wvSs_f((&param_349), (&param_350), (&param_351));
let _e1075 = (*p_7)[1u];
let _e1076 = wvHz;
param_352 = 0.06f;
param_353 = 0.3f;
param_354 = (_e1075 - _e1076);
let _e1078 = wvSs_f((&param_352), (&param_353), (&param_354));
phi_6052_ = (_e1044 + (((((vec3<f32>(0.75f, 0.8f, 0.9f) * step(0.88f, _e1055)) * _e1073) * _e1078) * (0.3f + (0.5f * fract((_e1055 * 37f))))) * (1f - _e764)));
} else {
let _e1088 = wvLow;
let _e1092 = m_2[0u];
let _e1094 = m_2[0u];
let _e1099 = wvWet;
param_355 = 0f;
param_356 = 0.05f;
param_357 = _e856;
let _e1101 = wvSs_f((&param_355), (&param_356), (&param_357));
let _e1104 = gw[0u];
let _e1107 = gw[1u];
let _e1110 = given.uTime;
param_358 = vec2<f32>((_e1104 * 9f), ((_e1107 * 17f) + (sin((_e1110 * 0.07f)) * 4f)));
let _e1116 = noise_f((&param_358));
param_359 = 0.4f;
param_360 = 0.8f;
param_361 = _e1116;
let _e1117 = wvSs_f((&param_359), (&param_360), (&param_361));
phi_6052_ = (_e1044 + (((((mix(_e1088, vec3<f32>(0.8f, 0.8f, 0.8f), vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.5f) * exp(((-(_e1092) * _e1094) * 160f))) * _e1099) * _e1101) * _e1117));
}
let _e1121 = phi_6052_;
let _e1123 = max(_e697, 0f);
param_362 = (((_e1047 - 0.036f) - (0.24f * _e1123)) * select(1f, 0.12f, _e871));
let _e1128 = wvIn_f((&param_362));
let _e1129 = wvLow;
param_363 = ((_e1046 * 40f) + vec2<f32>(9f, 9f));
let _e1134 = noise_f((&param_363));
if _e698 {
param_364 = ((_e1046 * 9f) + vec2<f32>(4f, 4f));
let _e1141 = noise_f((&param_364));
param_365 = (_e1046 * 23f);
let _e1144 = noise_f((&param_365));
param_366 = 0.42f;
param_367 = 0.62f;
param_368 = ((_e1141 * 0.65f) + (0.35f * _e1144));
let _e1147 = wvSs_f((&param_366), (&param_367), (&param_368));
phi_6053_ = (1f - ((0.22f * _e697) * _e1147));
} else {
phi_6053_ = 1f;
}
let _e1151 = phi_6053_;
phi_6056_ = (mix(_e1121, ((mix(vec3<f32>(0.93f, 0.9f, 0.8f), (_e1129 * 1.5f), vec3<f32>(0.2f, 0.2f, 0.2f)) * (0.9f + (0.1f * _e1134))) * _e1151), vec3((_e1128 * select(0.95f, 0.6f, _e871)))) + ((vec3<f32>(0.2f, 0.21f, 0.21f) * exp((_e1047 * -11f))) * (1f - ((0.75f * _e1123) * _e1128))));
} else {
let _e1166 = wvSun;
param_369 = (((length((_e1043 - _e1166)) - 0.03f) - (0.19f * max(_e697, 0f))) * select(1f, 0.2f, _e871));
let _e1175 = wvIn_f((&param_369));
let _e1176 = wvLow;
phi_6056_ = mix(_e1044, mix(_e1176, vec3<f32>(1f, 0.97f, 0.88f), vec3<f32>(0.93f, 0.93f, 0.93f)), vec3(((_e1175 * select(1f, 0.6f, _e871)) * (1f - (0.5f * _e764)))));
}
let _e1186 = phi_6056_;
phi_6055_ = _e1186;
if (_e697 < 0f) {
let _e1188 = -(_e697);
let _e1190 = sp[1u];
let _e1191 = wvHz;
let _e1193 = abs((_e1190 - _e1191));
let _e1195 = sp[0u];
phi_6057_ = _e1186;
phi_6054_ = 0i;
loop {
let _e1200 = phi_6057_;
let _e1202 = phi_6054_;
local_6 = _e1200;
if (_e1202 < 2i) {
let _e1204 = f32(_e1202);
let _e1209 = ((((_e1195 + (_e769 * 0.00102f)) + 20f) * (1.9f + (1.4f * _e1204))) + (_e1204 * 5.3f));
param_370 = _e1209;
let _e1213 = wvRange_f((&param_370));
let _e1216 = (_e1193 - (((_e1188 * (0.5f - (0.22f * _e1204))) * _e1213) - 0.01f));
let _e1229 = (_e1209 * 9f);
param_371 = vec2<f32>(_e1229, (_e1193 * 22f));
let _e1232 = noise_f((&param_371));
let _e1235 = ((_e1209 + (_e1216 * ((1.6f * ((2f * abs((fract(((_e1209 * 0.7f) + (_e1204 * 0.3f))) - 0.5f))) - 0.5f)) + 0.9f))) + (0.05f * (_e1232 - 0.5f)));
param_372 = ((_e1229 + (_e1193 * 14f)) + _e1204);
let _e1239 = wvTri_f((&param_372));
param_373 = (_e1235 + 0.02f);
let _e1241 = wvRange_f((&param_373));
param_374 = (_e1235 - 0.02f);
let _e1243 = wvRange_f((&param_374));
param_375 = vec2<f32>((_e1209 * 13f), (_e1193 * 25f));
let _e1250 = noise_f((&param_375));
param_376 = -0.006f;
param_377 = 0.006f;
param_378 = (((_e1241 - _e1243) * select(-1f, 1f, _e632)) + (0.004f * (_e1250 - 0.5f)));
let _e1254 = wvSs_f((&param_376), (&param_377), (&param_378));
let _e1255 = wvDk;
let _e1256 = wvLit;
let _e1261 = wvTop;
let _e1262 = wvMid;
let _e1265 = wvLit;
let _e1267 = wvLow;
param_379 = ((_e1209 * 3.3f) + 9f);
let _e1281 = wvTri_f((&param_379));
param_380 = 0f;
param_381 = 0.006f;
param_382 = (((_e1193 - (_e1188 * (0.15f - (0.05f * _e1204)))) + (0.045f * (_e1239 - 0.5f))) + (0.1f * (_e1281 - 0.5f)));
let _e1285 = wvSs_f((&param_380), (&param_381), (&param_382));
let _e1291 = wvMs;
param_383 = (_e1216 * select(1f, 0.25f, _e871));
let _e1304 = wvIn_f((&param_383));
local_5 = mix(_e1200, mix(mix(mix(_e1255, _e1256, vec3((0.1f + (0.36f * _e1254)))), mix((mix(_e1261, _e1262, vec3<f32>(0.5f, 0.5f, 0.5f)) * 1.02f), ((_e1265 * 0.35f) + (_e1267 * 0.75f)), vec3(_e1254)), vec3((_e1285 * (1f - (0.3f * _e1204))))), _e1291, vec3(((0.5f - (0.2f * _e1204)) * (0.55f + (0.45f * exp((_e1193 * -9f))))))), vec3((_e1304 * select(1f, 0.92f, _e871))));
continue;
} else {
break;
}
continuing {
let _e1658 = local_5;
phi_6057_ = _e1658;
phi_6054_ = (_e1202 + 1i);
}
}
let _e1662 = local_6;
phi_6055_ = _e1662;
}
let _e1311 = phi_6055_;
let _e1312 = (*p_7)[0u];
let _e1314 = (_e769 * 0.00425f);
param_384 = vec2<f32>((((_e1312 * 3f) + _e1314) + 9f), 1f);
let _e1318 = noise_f((&param_384));
let _e1320 = (*p_7)[0u];
param_385 = vec2<f32>(((_e1320 * 19f) + _e1314), 3f);
let _e1324 = noise_f((&param_385));
let _e1328 = wvMs;
let _e1329 = wvDk;
let _e1331 = (*p_7)[1u];
let _e1332 = wvHz;
param_386 = (abs((_e1331 - _e1332)) - (((0.012f * _e1318) + (0.006f * _e1324)) - 0.004f));
let _e1336 = wvIn_f((&param_386));
let _e1339 = mix(_e1311, mix(_e1328, _e1329, vec3<f32>(0.22f, 0.22f, 0.22f)), vec3((_e1336 * 0.75f)));
phi_6090_ = _e1339;
if _e871 {
let _e1340 = wvDk;
let _e1341 = wvMs;
param_387 = ((_e870 * vec2<f32>(3f, 8f)) + vec2<f32>(5f, 5f));
let _e1345 = noise_f((&param_387));
let _e1349 = wvLow;
let _e1350 = wvMid;
let _e1360 = wvWet;
let _e1372 = wvLow;
let _e1380 = wvMid;
let _e1385 = given.uKind[4i];
param_388 = 0.1f;
param_389 = 0.45f;
param_390 = _e856;
let _e1391 = wvSs_f((&param_388), (&param_389), (&param_390));
let _e1394 = (((mix(mix((mix(_e1340, _e1341, vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.86f + (0.2f * _e1345))), mix(_e1349, _e1350, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(((0.22f + (0.2f * _e1023)) + (0.4f * max(-(_e659), 0f))))), (_e1339 * 0.96f), vec3(mix(_e1360, 1f, ((0.35f * exp((_e856 * -9f))) * (1f + min(_e659, 0f)))))) + (((((_e1372 * 0.16f) + vec3<f32>(0.04f, 0.04f, 0.04f)) * _e1023) * (1f - _e1021)) * 0.6f)) + (((((_e1380 * 0.5f) + vec3<f32>(0.1f, 0.1f, 0.1f)) + (_e1385 * 0.15f)) * _e1025) * 0.5f)) * (1f - (0.22f * _e1391)));
let _e1395 = (*p_7)[0u];
let _e1397 = wvRip[0u];
let _e1402 = wvHz;
param_391 = vec2<f32>((0.5f + ((_e1395 + _e1397) / (1.72f * _e641))), ((clamp((_e856 / (_e1402 + 0.5f)), 0f, 1f) * 0.96f) + 0.02f));
let _e1409 = piece_f((&param_391));
pc = _e1409;
let _e1417 = pc[3u];
let _e1422 = (*p_7)[0u];
param_392 = (0.9f * _e641);
param_393 = (0.6f * _e641);
param_394 = abs(_e1422);
let _e1424 = wvSs_f((&param_392), (&param_393), (&param_394));
param_395 = 0f;
param_396 = 0.06f;
param_397 = _e856;
let _e1426 = wvSs_f((&param_395), (&param_396), (&param_397));
let _e1438 = at_1[4i][0u];
let _e1441 = at_1[4i][1u];
let _e1443 = at_1[4i][1u];
let _e1447 = ((_e864 - vec2<f32>((_e1438 / _e1441), (1f / _e1443))) - vec2<f32>(0.3f, 0.15f));
let _e1448 = dot(_e1447, _e1447);
let _e1453 = wvDim;
let _e1464 = (mix(_e1394, ((_e1394 * 0.7f) + (_e1409.xyz * (0.25f + (0.5f * _e677)))), vec3(((((clamp((_e1417 * 0.9f), 0f, 1f) * _e1424) * _e1426) * (0.35f + (0.4f * _e1021))) * (0.75f + (0.25f * _e1023))))) + (((((vec3<f32>(0.9f, 0.5f, 0.2f) * exp((_e1448 * -2.2f))) * _e1453) * 0.17f) * ((1f + (0.5f * _e730)) + (0.4f * _e1023))) * (0.5f + (0.5f * _e1021))));
phi_5151_ = _e632;
if !(_e632) {
phi_5151_ = (_e757 > 0f);
}
let _e1468 = phi_5151_;
phi_6091_ = _e1464;
if _e1468 {
phi_6093_ = _e1464;
phi_6078_ = 3i;
loop {
let _e1470 = phi_6093_;
let _e1472 = phi_6078_;
local_8 = _e1470;
if (_e1472 < 5i) {
let _e1476 = at_1[_e1472][0u];
let _e1479 = at_1[_e1472][1u];
let _e1483 = at_1[_e1472][2u];
param_398 = _e1483;
let _e1484 = wvHalf_f((&param_398));
let _e1485 = at_1[_e1472][1u];
let _e1487 = wvPx;
param_399 = _e864;
param_400 = (_e1476 / _e1479);
param_401 = _e1484;
param_402 = (1f / _e1485);
param_403 = (0.03f + (_e1487 / _e859));
param_404 = 0.12f;
let _e1490 = wvPlank_f((&param_399), (&param_400), (&param_401), (&param_402), (&param_403), (&param_404));
pl_1 = _e1490;
let _e1492 = table_0[_e1472];
param_405 = _e1492;
let _e1493 = wvKind_f((&param_405));
let _e1495 = pl_1[0u];
let _e1498 = pl_1[1u];
let _e1503 = table_0[_e1472];
param_406 = _e1503;
let _e1504 = wvLevel_f((&param_406));
let _e1510 = wvDim;
local_7 = (_e1470 + ((((((_e1493 * _e1495) * (0.1f + (0.9f * _e1498))) * ((0.3f + (0.6f * _e1504)) + (0.3f * _e730))) * _e1510) * 0.6f) * (1f + (0.3f * _e1023))));
continue;
} else {
break;
}
continuing {
let _e1666 = local_7;
phi_6093_ = _e1666;
phi_6078_ = (_e1472 + 1i);
}
}
let _e1670 = local_8;
phi_6091_ = _e1670;
}
let _e1519 = phi_6091_;
phi_6090_ = _e1519;
}
let _e1521 = phi_6090_;
phi_6086_ = 0i;
phi_6082_ = 0i;
phi_6079_ = 0i;
loop {
let _e1523 = phi_6086_;
let _e1525 = phi_6082_;
let _e1527 = phi_6079_;
local_1 = _e1525;
local_2 = _e1523;
if (_e1527 < 5i) {
let _e1531 = at_1[_e1527][1u];
let _e1532 = (*p_7)[1u];
let _e1533 = wvHz;
let _e1535 = wvE;
let _e1539 = (abs(((_e1532 - _e1533) + (_e1535 * _e1531))) / _e1531);
let _e1540 = (*p_7)[0u];
let _e1544 = at_1[_e1527][0u];
let _e1546 = ((_e1540 / _e1531) - (_e1544 / _e1531));
let _e1547 = wvF;
let _e1549 = wvFl;
lo_1[_e1527] = 0i;
up_1[_e1527] = 0i;
let _e1553 = (_e1539 > ((_e1547 - 0.24f) - _e1549));
phi_5286_ = _e1553;
if _e1553 {
let _e1554 = wvF;
phi_5286_ = (_e1539 < (_e1554 + 3.4f));
}
let _e1558 = phi_5286_;
phi_5297_ = _e1558;
if _e1558 {
let _e1560 = wvF;
phi_5297_ = (abs(_e1546) < select(0.72f, 0.95f, (_e1539 > (_e1560 + 1.9f))));
}
let _e1566 = phi_5297_;
phi_6125_ = _e1525;
if _e1566 {
up_1[_e1525] = _e1527;
phi_6125_ = (_e1525 + 1i);
}
let _e1570 = phi_6125_;
let _e1571 = at_1[_e1527][0u];
let _e1572 = wvD;
let _e1578 = ((_e1571 * ((1f / (1f + (_e1531 * _e1572))) - 1f)) / _e1531);
let _e1579 = wvF;
let _e1581 = (_e1539 < (_e1579 + 0.22f));
local_10 = _e1570;
phi_5329_ = _e1581;
if _e1581 {
phi_5329_ = (_e1546 > (min(_e1578, 0f) - 0.95f));
}
let _e1586 = phi_5329_;
phi_5337_ = _e1586;
if _e1586 {
phi_5337_ = (_e1546 < (max(_e1578, 0f) + 0.95f));
}
let _e1591 = phi_5337_;
phi_6126_ = _e1523;
if _e1591 {
lo_1[_e1523] = _e1527;
phi_6126_ = (_e1523 + 1i);
}
let _e1595 = phi_6126_;
local_9 = _e1595;
continue;
} else {
break;
}
continuing {
let _e1674 = local_9;
phi_6086_ = _e1674;
let _e1677 = local_10;
phi_6082_ = _e1677;
phi_6079_ = (_e1527 + 1i);
}
}
phi_6088_ = _e1521;
phi_6080_ = 0i;
loop {
let _e1598 = phi_6088_;
let _e1600 = phi_6080_;
local_12 = _e1598;
let _e1602 = local_1;
if (_e1600 < _e1602) {
let _e1605 = up_1[_e1600];
let _e1606 = (*p_7);
param_407 = _e1606;
let _e1607 = up_1[_e1600];
param_408 = _e1607;
let _e1609 = at_1[_e1605];
param_409 = _e1609;
wvTake_f((&param_407), (&param_408), (&param_409));
param_410 = _e1598;
wvHouse_f((&param_410));
let _e1610 = param_410;
local_11 = _e1610;
continue;
} else {
break;
}
continuing {
let _e1687 = local_11;
phi_6088_ = _e1687;
phi_6080_ = (_e1600 + 1i);
}
}
let _e1692 = local_12;
phi_6087_ = _e1692;
phi_6083_ = 0i;
loop {
let _e1613 = phi_6087_;
let _e1615 = phi_6083_;
local_3 = _e1613;
let _e1617 = local_2;
if (_e1615 < _e1617) {
let _e1620 = lo_1[_e1615];
let _e1621 = (*p_7);
param_411 = _e1621;
let _e1622 = lo_1[_e1615];
param_412 = _e1622;
let _e1624 = at_1[_e1620];
param_413 = _e1624;
wvTake_f((&param_411), (&param_412), (&param_413));
param_414 = _e1613;
let _e1625 = (*p_7);
param_415 = _e1625;
wvBelow_f((&param_414), (&param_415));
let _e1626 = param_414;
local_13 = _e1626;
continue;
} else {
break;
}
continuing {
let _e1694 = local_13;
phi_6087_ = _e1694;
phi_6083_ = (_e1615 + 1i);
}
}
let _e1628 = (*p_7);
let _e1629 = (*p_7);
let _e1634 = local_3;
return clamp((_e1634 * (1f - (0.12f * dot(_e1628, _e1629)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_416: f32;
var phi_6133_: f32;
let _e482 = given.uStand[0u];
param_416 = _e482;
let _e483 = rot_f((&param_416));
let _e484 = (*p_8);
(*p_8) = (_e483 * _e484);
let _e488 = given.uBend[0u];
if (_e488 > 1.5f) {
let _e490 = (6.2831855f / _e488);
let _e491 = (*p_8);
let _e492 = length(_e491);
if (_e492 > 0.00001f) {
let _e495 = (*p_8)[1u];
let _e497 = (*p_8)[0u];
phi_6133_ = atan2(_e495, _e497);
} else {
phi_6133_ = 0f;
}
let _e500 = phi_6133_;
let _e507 = abs(((_e500 - (floor((_e500 / _e490)) * _e490)) - (3.1415927f / _e488)));
(*p_8) = (vec2<f32>(cos(_e507), sin(_e507)) * _e492);
}
let _e514 = given.uBend[1u];
let _e516 = (*p_8);
let _e517 = (*p_8);
let _e522 = (*p_8);
(*p_8) = (_e522 * max(0.2f, (1f + ((0.55f * _e514) * dot(_e516, _e517)))));
let _e526 = given.uBend[2u];
let _e529 = (*p_8)[1u];
let _e532 = given.uTime;
let _e536 = (*p_8)[1u];
let _e544 = (*p_8)[0u];
let _e549 = (*p_8)[0u];
let _e558 = (*p_8);
(*p_8) = (_e558 + (vec2<f32>((sin(((_e529 * 9f) + (_e532 * 0.53f))) + (0.6f * sin(((_e536 * 21f) - (_e532 * 0.71f))))), (sin(((_e544 * 8f) - (_e532 * 0.47f))) + (0.6f * sin(((_e549 * 19f) + (_e532 * 0.67f)))))) * (0.02f * _e526)));
let _e560 = (*p_8);
let _e563 = given.uStand[3u];
let _e567 = given.uStand;
return ((_e560 / vec2(_e563)) + _e567.yz);
}
fn main_1() {
var param_417: vec2<f32>;
var param_418: vec2<f32>;
var param_419: vec3<f32>;
var param_420: vec2<f32>;
var param_421: vec3<f32>;
var param_422: f32;
var param_423: vec3<f32>;
var param_424: vec2<f32>;
var phi_6001_: vec2<f32>;
var phi_6002_: vec3<f32>;
let _e487 = gl_FragCoord_1[0u];
let _e490 = given.uRes[1u];
let _e492 = gl_FragCoord_1[1u];
let _e494 = gl_FragCoord_1;
let _e499 = vec4<f32>(_e487, (_e490 - _e492), _e494.z, _e494.w).xy;
let _e501 = given.uRes;
let _e505 = ((_e499 - (_e501 * 0.5f)) / vec2(_e490));
let _e507 = given.uSize;
let _e510 = (_e505 / vec2((0.5f + _e507)));
let _e512 = given.uWorld;
let _e513 = (_e512 > 0.5f);
phi_6001_ = _e510;
if _e513 {
param_417 = _e510;
let _e514 = worldStand_f((&param_417));
phi_6001_ = _e514;
}
let _e516 = phi_6001_;
param_418 = _e516;
let _e517 = render_f((&param_418));
let _e518 = max(_e517, vec3<f32>(0f, 0f, 0f));
phi_6002_ = _e518;
if _e513 {
param_419 = _e518;
param_420 = _e505;
let _e519 = worldColour_f((&param_419), (&param_420));
phi_6002_ = _e519;
}
let _e521 = phi_6002_;
param_421 = _e521;
let _e523 = given.uHue;
param_422 = _e523;
let _e524 = hueShift_f((&param_421), (&param_422));
param_423 = _e524;
let _e525 = grade_f((&param_423));
let _e527 = given.uTime;
param_424 = (_e499 + vec2((fract(_e527) * 91.7f)));
let _e532 = hash21_f((&param_424));
let _e537 = clamp((_e525 + vec3(((_e532 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e537.x, _e537.y, _e537.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
