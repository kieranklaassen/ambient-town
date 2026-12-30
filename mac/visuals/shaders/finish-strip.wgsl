const table_0: array<vec3<f32>, 7> = array<vec3<f32>, 7>(vec3<f32>(0.68f, -0.25f, 0.05f), vec3<f32>(-0.72f, -0.2f, 0.042f), vec3<f32>(0.77f, -0.1f, 0.026f), vec3<f32>(-0.08f, 0.31f, 0.02f), vec3<f32>(0.14f, 0.1f, 0.022f), vec3<f32>(-0.47f, 0.08f, 0.026f), vec3<f32>(0.66f, 0.27f, 0.018f));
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
var<private> fnQuiet: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> fnOdd: f32;
var<private> fnHit: f32;
var<private> fnGain: f32;
var<private> fnNow: f32;
var<private> fnDx: f32;
var<private> fnPx: f32;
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
var phi_6269_: bool;
let _e499 = given.uCalm;
let _e500 = (_e499 <= 0f);
phi_6269_ = _e500;
if _e500 {
let _e502 = given.uPull;
phi_6269_ = (_e502 <= 0f);
}
let _e505 = phi_6269_;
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
var phi_6606_: f32;
var phi_6607_: vec3<f32>;
var phi_6608_: f32;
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
phi_6606_ = _e519;
if (_e522 > 0f) {
let _e524 = (*c_5);
(*c_5) = max((_e524 + vec3((_e522 * (1f - (2f * min(_e519, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e532 = (*c_5);
param_3 = _e532;
let _e533 = worldLight_f((&param_3));
phi_6606_ = _e533;
}
let _e535 = phi_6606_;
let _e537 = given.uToned;
if (_e537 > 0f) {
let _e539 = clamp(_e535, 0f, 1f);
if (_e539 < 0.5f) {
let _e543 = given.uTones[0i];
let _e546 = given.uTones[1i];
phi_6607_ = mix(_e543, _e546, vec3(smoothstep(0f, 0.5f, _e539)));
} else {
let _e552 = given.uTones[1i];
let _e555 = given.uTones[2i];
phi_6607_ = mix(_e552, _e555, vec3(smoothstep(0.5f, 1f, _e539)));
}
let _e560 = phi_6607_;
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
phi_6608_ = mix(1f, (1f - _e585), -(_e587));
} else {
phi_6608_ = mix(1f, _e585, _e587);
}
let _e594 = phi_6608_;
let _e595 = (*c_5);
let _e597 = given.uMist;
(*c_5) = mix(_e595, _e597.xyz, vec3(clamp((_e580 * mix(1f, (1.4f * _e594), abs(_e587))), 0f, 1f)));
}
let _e606 = (*c_5);
let _e608 = given.uEdge;
let _e609 = (*p_1);
return (_e606 * (1f - (_e608 * smoothstep(0.3f, 1.05f, length((_e609 * vec2<f32>(0.8f, 1.1f)))))));
}
fn fnHide_f(x: ptr<function, f32>) -> f32 {
let _e495 = (*x);
return (1f - clamp(_e495, 0f, 1f));
}
fn fnBase_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e495 = (*c_6);
let _e498 = given.uKind[0i];
let _e501 = (*c_6);
let _e505 = given.uOwn[0i];
let _e509 = (*c_6);
return mix(mix(_e495, (((_e498 * _e498) * 0.3f) * _e501), vec3(max(_e505, 0f))), (_e509 * (vec3<f32>(0.16f, 0.16f, 0.16f) + (_e498 * 0.95f))), vec3(max(-(_e505), 0f)));
}
fn fnS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e497 = (*x_1);
let _e498 = (*a);
let _e500 = (*b);
let _e501 = (*a);
(*x_1) = clamp(((_e497 - _e498) / (_e500 - _e501)), 0f, 1f);
let _e505 = (*x_1);
let _e506 = (*x_1);
let _e508 = (*x_1);
return ((_e505 * _e506) * (3f - (2f * _e508)));
}
fn fnInk_f(k: ptr<function, i32>, own: ptr<function, vec3<f32>>, dark: ptr<function, f32>) -> vec3<f32> {
var c_7: vec3<f32>;
let _e498 = (*k);
let _e501 = given.uKind[_e498];
let _e504 = mix(vec3(dot(_e501, vec3<f32>(0.333f, 0.333f, 0.333f))), _e501, vec3<f32>(0.7f, 0.7f, 0.7f));
c_7 = _e504;
let _e506 = c_7[0u];
let _e508 = c_7[1u];
let _e510 = c_7[2u];
let _e515 = (_e504 * (1f / max(max(_e506, max(_e508, _e510)), 0.05f)));
c_7 = _e515;
let _e516 = (*own);
let _e517 = (*dark);
let _e520 = (*k);
let _e523 = given.uKind[_e520];
let _e528 = given.uOwn[0i];
return mix(mix(_e516, (_e515 * _e517), vec3<f32>(0.36f, 0.36f, 0.36f)), ((_e523 * 0.85f) + vec3<f32>(0.18f, 0.18f, 0.18f)), vec3(max(_e528, 0f)));
}
fn fnLt_f(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e495 = (*c_8);
let _e496 = (*c_8);
let _e501 = given.uOwn[0i];
return mix(_e495, ((_e496 * 0.6f) + vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(max(_e501, 0f)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e495 = (*n);
return fract((sin((_e495 * 127.1f)) * 43758.547f));
}
fn fnRain_f(col: ptr<function, vec3<f32>>, P: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_5: f32;
var param_6: vec2<f32>;
var param_7: vec3<f32>;
var param_8: i32;
var param_9: vec3<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var phi_6449_: i32;
phi_6449_ = 0i;
loop {
let _e513 = phi_6449_;
if (_e513 < 2i) {
let _e515 = f32(_e513);
let _e517 = (*P)[0u];
let _e519 = (*P)[1u];
let _e522 = (*P)[1u];
q_1 = (vec2<f32>((_e517 + (_e519 * 0.22f)), _e522) * vec2<f32>((48f - (18f * _e515)), (5f - (2f * _e515))));
let _e531 = q_1[0u];
let _e532 = floor(_e531);
let _e534 = given.uTime;
param_5 = (_e532 + (_e515 * 50f));
let _e540 = hash11_f((&param_5));
let _e544 = q_1[1u];
q_1[1u] = (_e544 + ((_e534 * (0.7f + (0.25f * _e515))) + (9f * _e540)));
let _e546 = q_1[1u];
let _e547 = floor(_e546);
param_6 = (vec2<f32>(_e532, (_e547 - (floor((_e547 / 64f)) * 64f))) + vec2(_e515));
let _e555 = hash21_f((&param_6));
let _e556 = q_1[1u];
let _e557 = fract(_e556);
let _e558 = (*col);
param_7 = vec3<f32>(0.3f, 0.34f, 0.38f);
let _e559 = fnLt_f((&param_7));
param_8 = 2i;
param_9 = _e559;
param_10 = 0.5f;
let _e560 = fnInk_f((&param_8), (&param_9), (&param_10));
let _e566 = given.uOwn[7i];
let _e570 = q_1[0u];
param_11 = 0.12f;
param_12 = 0.05f;
param_13 = (abs((fract(_e570) - 0.5f)) + (0.06f * abs((_e557 - 0.5f))));
let _e578 = fnS_f((&param_11), (&param_12), (&param_13));
param_14 = 0f;
param_15 = 0.2f;
param_16 = _e557;
let _e580 = fnS_f((&param_14), (&param_15), (&param_16));
param_17 = 0.9f;
param_18 = 0.5f;
param_19 = _e557;
let _e582 = fnS_f((&param_17), (&param_18), (&param_19));
let _e585 = given.uTexture;
let _e589 = given.uHits;
(*col) = mix(_e558, mix(_e560, vec3<f32>(0.97f, 0.97f, 0.97f), vec3((0.55f * _e515))), vec3((((((-(_e566) * step(0.45f, _e555)) * _e578) * _e580) * _e582) * clamp(((0.5f + (0.35f * _e585)) + (0.5f * _e589)), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_6449_ = (_e513 + 1i);
}
}
let _e597 = (*col);
return _e597;
}
fn fnBell_f(x_2: ptr<function, f32>) -> f32 {
let _e495 = (*x_2);
let _e497 = (*x_2);
return exp((-(_e495) * _e497));
}
fn fnLine_f(f: ptr<function, f32>) -> f32 {
var phi_6444_: f32;
let _e497 = given.uOwn[3i];
if (_e497 > 0f) {
let _e499 = (*f);
let _e500 = (*f);
phi_6444_ = max(_e499, (-(_e500) - mix(0.5f, 0.045f, _e497)));
} else {
let _e505 = (*f);
phi_6444_ = _e505;
}
let _e507 = phi_6444_;
return _e507;
}
fn fnCell_f(f_1: ptr<function, f32>) -> f32 {
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
let _e499 = (*f_1);
let _e500 = fwidth(_e499);
let _e503 = given.uRes[1u];
let _e507 = given.uTone;
let _e509 = (min(_e500, (5f / _e503)) * mix(1.5f, 0.7f, _e507));
let _e512 = (*f_1);
param_20 = _e512;
let _e513 = fnLine_f((&param_20));
param_21 = (_e509 + 0.00001f);
param_22 = (-0.00001f - _e509);
param_23 = _e513;
let _e514 = fnS_f((&param_21), (&param_22), (&param_23));
return _e514;
}
fn fnReed_f(q_2: ptr<function, vec2<f32>>, sway: ptr<function, f32>) -> vec2<f32> {
var param_24: f32;
var param_25: f32;
var phi_6499_: f32;
var phi_6498_: f32;
var phi_6497_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
phi_6499_ = 1f;
phi_6498_ = 1f;
phi_6497_ = 0i;
loop {
let _e499 = phi_6499_;
let _e501 = phi_6498_;
let _e503 = phi_6497_;
local = _e501;
local_1 = _e499;
if (_e503 < 3i) {
let _e506 = (f32(_e503) - 1f);
let _e508 = (*q_2)[1u];
let _e509 = (_e508 + 0.5f);
let _e517 = (*sway);
let _e521 = ((_e506 * 0.02f) + ((((_e506 * 0.16f) + _e517) * _e509) * _e509));
let _e522 = (0.5f * _e509);
let _e528 = (*sway);
let _e532 = (*q_2)[0u];
let _e536 = (*q_2)[0u];
let _e545 = (_e509 - ((0.86f - (0.16f * abs(_e506))) + (0.06f * _e506)));
let _e549 = (*q_2)[0u];
local_2 = min(_e499, (length(vec2<f32>((_e549 - _e521), (_e545 * 0.36f))) - 0.026f));
local_3 = min(_e501, max(min((abs((_e532 - _e521)) - 0.009f), (((0.9f * abs((_e536 - (((_e506 * (0.03f + (_e522 * (1f - _e522)))) + 0.03f) + (_e528 * _e509))))) - 0.02f) + (0.04f * _e509))), max((-0.5f - _e508), _e545)));
continue;
} else {
break;
}
continuing {
let _e566 = local_2;
phi_6499_ = _e566;
let _e569 = local_3;
phi_6498_ = _e569;
phi_6497_ = (_e503 + 1i);
}
}
let _e558 = local;
param_24 = _e558;
let _e559 = fnCell_f((&param_24));
let _e561 = local_1;
param_25 = _e561;
let _e562 = fnCell_f((&param_25));
return vec2<f32>(_e559, _e562);
}
fn fnFish_f(q_3: ptr<function, vec2<f32>>, ph: ptr<function, f32>) -> vec2<f32> {
var g: vec2<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
let _e508 = (*q_3)[0u];
let _e509 = (_e508 * 2.5f);
let _e511 = (*q_3)[1u];
let _e513 = (*ph);
let _e517 = (_e511 - (0.02f * sin(((_e508 * 6.5f) + _e513))));
let _e520 = clamp((1f - (_e509 * _e509)), 0f, 1f);
let _e521 = (_e509 - 0.72f);
let _e522 = (_e521 * 2f);
let _e523 = (_e509 + 0.35f);
let _e524 = (_e523 * 1.3333334f);
let _e525 = abs(_e517);
let _e532 = (*q_3)[0u];
let _e568 = (*q_3)[0u];
g = vec2<f32>((_e568 * 17f), (_e517 * 22f));
let _e573 = g[1u];
let _e574 = floor(_e573);
let _e581 = g[0u];
g[0u] = (_e581 + (0.5f * (_e574 - (floor((_e574 / 2f)) * 2f))));
let _e583 = g;
let _e585 = (fract(_e583) - vec2<f32>(0.8f, 0.5f));
g = _e585;
param_26 = (abs((length(_e585) - 0.62f)) - 0.1f);
let _e590 = fnCell_f((&param_26));
param_27 = -0.45f;
param_28 = -0.38f;
param_29 = _e509;
let _e591 = fnS_f((&param_27), (&param_28), (&param_29));
param_30 = 0.8f;
param_31 = 0.6f;
param_32 = _e509;
let _e593 = fnS_f((&param_30), (&param_31), (&param_32));
param_33 = min(min(max((_e525 - ((0.17f * pow(_e520, 0.8f)) * (1f - (_e508 * 1.125f)))), (abs(_e532) - 0.4f)), max(((abs((_e525 - ((_e521 * 0.3f) * _e522))) - ((_e521 * 0.15f) * (1.15f - _e522))) - 0.008f), (max((_e521 * -2f), (_e522 - 1f)) * 0.2f))), max(((_e525 - 0.15f) - ((0.09f * sin((3.1415927f * clamp(_e524, 0f, 1f)))) * (0.7f + (0.3f * sin((_e508 * 150f)))))), (max((_e523 * -1.3333334f), (_e524 - 1f)) * 0.3f)));
let _e598 = fnCell_f((&param_33));
let _e599 = (*q_3);
param_34 = (length((_e599 + vec2<f32>(0.3f, -0.03f))) - 0.02f);
let _e603 = fnCell_f((&param_34));
let _e604 = (*q_3);
param_35 = (abs((length((_e604 - vec2<f32>(-0.42f, 0f))) - 0.21f)) - 0.008f);
let _e610 = fnCell_f((&param_35));
return vec2<f32>(_e598, max((((_e590 * _e591) * _e593) * step(_e525, (0.15f * _e520))), max(_e603, _e610)));
}
fn smin_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e497 = (*b_1);
let _e498 = (*a_1);
let _e501 = (*k_1);
let _e504 = clamp((0.5f + ((0.5f * (_e497 - _e498)) / _e501)), 0f, 1f);
let _e505 = (*b_1);
let _e506 = (*a_1);
let _e508 = (*k_1);
return (mix(_e505, _e506, _e504) - ((_e508 * _e504) * (1f - _e504)));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e495 = (*a_2);
let _e496 = cos(_e495);
let _e497 = (*a_2);
let _e498 = sin(_e497);
return mat2x2<f32>(vec2<f32>(_e496, -(_e498)), vec2<f32>(_e498, _e496));
}
fn fnWader_f(q_4: ptr<function, vec2<f32>>, low: ptr<function, f32>) -> vec2<f32> {
var b_2: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var h_1: vec2<f32>;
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
var phi_6496_: vec2<f32>;
var phi_6495_: f32;
var phi_6493_: i32;
var local_4: f32;
var local_5: vec2<f32>;
var local_6: f32;
param_36 = 0.3f;
let _e520 = rot_f((&param_36));
let _e521 = (*q_4);
let _e523 = (_e520 * (_e521 - vec2<f32>(0.03f, 0.02f)));
b_2 = _e523;
let _e525 = b_2[0u];
let _e528 = b_2[0u];
let _e534 = length((_e523 / vec2<f32>((0.2f + (0.03f * _e525)), (0.105f - (0.16f * max(_e528, 0f))))));
let _e537 = b_2[0u];
let _e538 = (_e537 - 0.1f);
let _e539 = (_e538 * 3.5714285f);
let _e541 = b_2[1u];
param_37 = ((_e534 - 1f) * 0.1f);
param_38 = max((abs(((_e541 - 0.02f) + (_e538 * 0.2142857f))) - (0.055f * (1f - _e539))), (max((_e538 * -3.5714285f), (_e539 - 1f)) * 0.28f));
param_39 = 0.03f;
let _e554 = smin_f((&param_37), (&param_38), (&param_39));
let _e555 = (*low);
let _e558 = (*low);
let _e561 = (*low);
let _e563 = mix(vec2<f32>(-0.17f, 0.44f), vec2<f32>(-0.31f, -0.2f), vec2(_e561));
phi_6496_ = vec2<f32>(-0.13f, 0.08f);
phi_6495_ = 1f;
phi_6493_ = 1i;
loop {
let _e565 = phi_6496_;
let _e567 = phi_6495_;
let _e569 = phi_6493_;
local_4 = _e567;
if (_e569 <= 9i) {
let _e572 = (f32(_e569) * 0.11111111f);
let _e573 = (1f - _e572);
let _e577 = (3f * _e573);
let _e589 = ((((vec2<f32>(-0.13f, 0.08f) * ((_e573 * _e573) * _e573)) + (mix(vec2<f32>(-0.34f, 0.2f), vec2<f32>(-0.4f, 0.3f), vec2(_e555)) * ((_e577 * _e573) * _e572))) + (mix(vec2<f32>(-0.06f, 0.3f), vec2<f32>(-0.33f, 0.05f), vec2(_e558)) * ((_e577 * _e572) * _e572))) + (_e563 * ((_e572 * _e572) * _e572)));
let _e590 = (_e589 - _e565);
let _e591 = (*q_4);
let _e592 = (_e591 - _e565);
local_5 = _e589;
local_6 = min(_e567, (length((_e592 - (_e590 * clamp((dot(_e592, _e590) / dot(_e590, _e590)), 0f, 1f)))) - mix(0.034f, 0.017f, _e572)));
continue;
} else {
break;
}
continuing {
let _e704 = local_5;
phi_6496_ = _e704;
let _e707 = local_6;
phi_6495_ = _e707;
phi_6493_ = (_e569 + 1i);
}
}
let _e604 = (*q_4);
h_1 = (_e604 - _e563);
let _e606 = (*low);
param_40 = mix(0.1f, 1.15f, _e606);
let _e608 = rot_f((&param_40));
let _e609 = h_1;
let _e610 = (_e608 * _e609);
h_1 = _e610;
let _e616 = h_1[0u];
let _e618 = (_e616 * -5.263158f);
let _e620 = h_1[1u];
let _e634 = local_4;
param_41 = _e634;
param_42 = _e554;
param_43 = 0.04f;
let _e635 = smin_f((&param_41), (&param_42), (&param_43));
param_44 = min(_e554, _e635);
param_45 = min((length(((_e610 + vec2<f32>(0.015f, 0f)) * vec2<f32>(0.8f, 1f))) - 0.03f), max((abs((_e620 + (_e616 * -0.10526315f))) - (0.017f * (1f - _e618))), (max((_e616 * 5.263158f), (_e618 - 1f)) * 0.19f)));
param_46 = 0.02f;
let _e637 = smin_f((&param_44), (&param_45), (&param_46));
let _e639 = (*q_4)[1u];
param_47 = ((_e639 + 0.26f) * 10f);
let _e642 = fnBell_f((&param_47));
param_48 = ((_e639 + 0.24f) * 10f);
let _e646 = fnBell_f((&param_48));
let _e649 = (*q_4)[0u];
let _e652 = (_e639 + 0.1f);
let _e657 = (*q_4)[0u];
let _e672 = (*q_4)[0u];
let _e676 = b_2[1u];
let _e678 = b_2[0u];
let _e680 = b_2[0u];
param_49 = (abs(sin(((_e676 * 62f) + ((9f * _e678) * _e680)))) - 0.22f);
let _e686 = fnCell_f((&param_49));
param_50 = 0.75f;
param_51 = 0.6f;
param_52 = _e534;
let _e687 = fnS_f((&param_50), (&param_51), (&param_52));
param_53 = -0.1f;
param_54 = 0f;
let _e689 = b_2[0u];
param_55 = _e689;
let _e690 = fnS_f((&param_53), (&param_54), (&param_55));
let _e692 = h_1;
param_56 = (length((_e692 + vec2<f32>(0.012f, -0.004f))) - 0.008f);
let _e696 = fnCell_f((&param_56));
param_57 = min(_e637, min(max(min((abs((((_e649 - 0.02f) - (0.04f * _e642)) + (0.1f * _e652))) - 0.011f), (abs((((_e657 - 0.08f) - (0.05f * _e646)) - (0.2f * _e652))) - 0.011f)), max((-0.5f - _e639), (_e639 + 0.02f))), max((abs((_e639 + 0.494f)) - 0.006f), (abs(_e672) - 0.09f))));
let _e700 = fnCell_f((&param_57));
return vec2<f32>(_e700, max(((_e686 * _e687) * _e690), _e696));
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
fn fnOne_f(c_9: ptr<function, vec2<f32>>) -> f32 {
var param_58: vec2<f32>;
let _e497 = (*c_9)[0u];
let _e501 = (*c_9)[1u];
param_58 = vec2<f32>(((_e497 * 0.56179774f) + 0.5f), clamp((0.5f - (_e501 * 1.2820513f)), 0.06f, 0.94f));
let _e506 = piece_f((&param_58));
return _e506.w;
}
fn fnThere_f(c_10: ptr<function, vec2<f32>>, span: ptr<function, f32>) -> vec2<f32> {
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
let _e499 = (*c_10);
param_59 = _e499;
let _e500 = fnOne_f((&param_59));
let _e501 = (*c_10);
let _e502 = (*span);
param_60 = (_e501 - vec2<f32>(_e502, 0f));
let _e505 = fnOne_f((&param_60));
let _e506 = (*c_10);
let _e507 = (*span);
param_61 = (_e506 + vec2<f32>(_e507, 0f));
let _e510 = fnOne_f((&param_61));
return vec2<f32>(clamp((max(_e500, (0.7f * max(_e505, _e510))) * 1.3f), 0f, 1f), clamp((((_e505 + _e500) + _e510) * 0.45f), 0f, 1f));
}
fn fnEdge_f(f_2: ptr<function, f32>) -> f32 {
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var phi_6445_: f32;
let _e499 = (*f_2);
let _e500 = fwidth(_e499);
let _e502 = given.uTone;
let _e505 = ((_e500 * mix(1.5f, 0.7f, _e502)) + 0.00001f);
let _e506 = fnOdd;
phi_6445_ = _e505;
if (_e506 > 0f) {
phi_6445_ = min(_e505, 0.2f);
}
let _e510 = phi_6445_;
let _e512 = (*f_2);
param_62 = _e512;
let _e513 = fnLine_f((&param_62));
param_63 = _e510;
param_64 = -(_e510);
param_65 = _e513;
let _e514 = fnS_f((&param_63), (&param_64), (&param_65));
return _e514;
}
fn fnCurl_f(q_5: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>, fat: ptr<function, f32>) -> vec2<f32> {
var c_11: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var phi_6500_: f32;
let _e510 = (*q_5)[0u];
let _e514 = (*q_5)[1u];
let _e515 = vec2<f32>((fract(_e510) - 0.5f), _e514);
c_11 = _e515;
let _e516 = length(_e515);
if (_e516 > 0.0001f) {
let _e519 = c_11[1u];
let _e521 = c_11[0u];
phi_6500_ = atan2(_e519, _e521);
} else {
phi_6500_ = 0f;
}
let _e524 = phi_6500_;
let _e525 = (*turn_1);
let _e532 = fwidth(_e516);
let _e536 = ((_e532 * 24.32201f) + 0.0001f);
let _e537 = (*fat);
let _e539 = (*fat);
param_66 = (_e537 + _e536);
param_67 = (_e539 - _e536);
param_68 = abs(sin(((0.5f * (_e524 - _e525)) - (_e516 * 20.268341f))));
let _e542 = fnS_f((&param_66), (&param_67), (&param_68));
let _e543 = fwidth(_e516);
param_69 = (0.43f + _e543);
param_70 = 0.43f;
param_71 = _e516;
let _e545 = fnS_f((&param_69), (&param_70), (&param_71));
param_72 = (_e516 - 0.06f);
let _e548 = fnEdge_f((&param_72));
let _e550 = (*q_5)[0u];
let _e553 = (fract((_e550 + 0.5f)) - 0.5f);
let _e554 = (3.1415927f * _e553);
let _e556 = (1.5707964f * sin(_e554));
let _e562 = ((2.1f * cos(_e554)) * cos(_e556));
let _e563 = (*q_5)[1u];
let _e570 = (*fat);
param_73 = ((abs((_e563 - (0.43f * sin(_e556)))) / sqrt((1f + (_e562 * _e562)))) - ((0.02f + (0.05f * _e570)) * sqrt(clamp((1f - ((((16f * _e553) * _e553) * _e553) * _e553)), 0f, 1f))));
let _e582 = fnEdge_f((&param_73));
let _e586 = max(max((_e542 * _e545), _e548), (_e582 * step(abs(_e553), 0.49f)));
let _e587 = fwidth(_e516);
param_74 = (0.47f - _e587);
param_75 = 0.47f;
param_76 = _e516;
let _e589 = fnS_f((&param_74), (&param_75), (&param_76));
return vec2<f32>(_e586, (_e589 * (1f - _e586)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f_3: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
let _e500 = (*p_2);
let _e501 = floor(_e500);
let _e502 = (*p_2);
let _e503 = fract(_e502);
f_3 = ((_e503 * _e503) * (vec2<f32>(3f, 3f) - (_e503 * 2f)));
param_77 = _e501;
let _e508 = hash21_f((&param_77));
param_78 = (_e501 + vec2<f32>(1f, 0f));
let _e510 = hash21_f((&param_78));
let _e512 = f_3[0u];
param_79 = (_e501 + vec2<f32>(0f, 1f));
let _e515 = hash21_f((&param_79));
param_80 = (_e501 + vec2<f32>(1f, 1f));
let _e517 = hash21_f((&param_80));
let _e518 = f_3[0u];
let _e521 = f_3[1u];
return mix(mix(_e508, _e510, _e512), mix(_e515, _e517, _e518), _e521);
}
fn fnSun_f(col_1: ptr<function, vec3<f32>>, P_1: ptr<function, vec2<f32>>, c_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
let _e502 = (*P_1);
let _e503 = (*c_12);
let _e505 = ((_e502 - _e503) * vec2<f32>(3.846154f, 5f));
let _e506 = length(_e505);
let _e509 = given.uOwn[7i];
let _e510 = sqrt(_e509);
let _e512 = (*P_1)[1u];
let _e515 = (*P_1)[0u];
param_81 = vec2<f32>((_e512 * 60f), (_e515 * 2f));
let _e518 = noise_f((&param_81));
let _e520 = (0.5f + (0.5f * _e518));
let _e523 = given.uKind[4i];
let _e525 = given.uLevel;
let _e529 = mix(_e523, vec3<f32>(1f, 0.95f, 0.85f), vec3((0.05f + (0.2f * _e525))));
let _e530 = (*col_1);
let _e531 = fnHit;
let _e535 = given.uCue;
let _e539 = (_e506 - _e510);
let _e540 = max(_e539, 0f);
(*col_1) = mix(_e530, _e529, vec3((((((0.3f + (0.4f * _e531)) + (0.2f * _e535)) * _e509) * exp((_e540 * -3f))) * _e520)));
let _e548 = (*col_1);
param_82 = ((_e505 * 2.3f) + vec2<f32>(7f, 7f));
let _e553 = noise_f((&param_82));
param_83 = 0.015f;
param_84 = -0.015f;
param_85 = _e539;
let _e561 = fnS_f((&param_83), (&param_84), (&param_85));
return mix(_e548, (_e529 * (((0.86f + (0.14f * _e520)) + (0.16f * _e553)) - ((0.1f * _e506) / max(_e510, 0.1f)))), vec3((0.94f * _e561)));
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_86: vec2<f32>;
var param_87: f32;
var phi_6443_: f32;
var phi_6442_: f32;
var phi_6441_: i32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
phi_6443_ = 0.5f;
phi_6442_ = 0f;
phi_6441_ = 0i;
loop {
let _e498 = phi_6443_;
let _e500 = phi_6442_;
let _e502 = phi_6441_;
local_7 = _e500;
if (_e502 < 5i) {
let _e504 = (*p_3);
param_86 = _e504;
let _e505 = noise_f((&param_86));
param_87 = 0.5f;
let _e508 = rot_f((&param_87));
let _e509 = (*p_3);
(*p_3) = (((_e508 * _e509) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_8 = (_e498 * 0.5f);
local_9 = (_e500 + (_e498 * _e505));
continue;
} else {
break;
}
continuing {
let _e519 = local_8;
phi_6443_ = _e519;
let _e522 = local_9;
phi_6442_ = _e522;
phi_6441_ = (_e502 + 1i);
}
}
let _e516 = local_7;
return _e516;
}
fn fnPot_f(P_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var Q: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: i32;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: f32;
var q_6: vec2<f32>;
var param_130: vec2<f32>;
var c_13: vec2<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: i32;
var param_135: vec3<f32>;
var param_136: f32;
var param_137: i32;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var c_14: vec2<f32>;
var param_143: vec2<f32>;
var param_144: f32;
var w: vec2<f32>;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: i32;
var param_151: vec3<f32>;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: f32;
var r_1: vec2<f32>;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: i32;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: i32;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var phi_6501_: vec3<f32>;
var phi_6504_: vec3<f32>;
var phi_6507_: vec3<f32>;
var phi_6505_: i32;
var phi_6529_: f32;
var phi_6530_: f32;
var local_10: vec3<f32>;
var phi_6508_: f32;
var phi_6509_: f32;
var phi_6512_: f32;
var phi_6510_: f32;
var phi_6521_: i32;
var phi_6527_: vec3<f32>;
var phi_6526_: i32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
let _e599 = (*P_2);
let _e600 = (*P_2);
param_88 = (_e600 * 13f);
let _e602 = noise_f((&param_88));
let _e603 = (*P_2);
param_89 = ((_e603 * 13f) + vec2<f32>(40f, 40f));
let _e606 = noise_f((&param_89));
Q = (_e599 + ((vec2<f32>(_e602, _e606) - vec2<f32>(0.5f, 0.5f)) * 0.0035f));
let _e613 = given.uOwn[3i];
if (_e613 < 0f) {
let _e616 = (*P_2)[0u];
param_90 = vec2<f32>((_e616 * 17f), 2f);
let _e619 = noise_f((&param_90));
let _e622 = (*P_2)[0u];
param_91 = vec2<f32>((_e622 * 47f), 5f);
let _e625 = noise_f((&param_91));
let _e631 = (*P_2)[1u];
param_92 = 0.4f;
param_93 = 0.3f;
param_94 = abs(_e631);
let _e633 = fnS_f((&param_92), (&param_93), (&param_94));
let _e636 = Q[1u];
Q[1u] = (_e636 - ((_e613 * (((0.1f * pow(_e619, 3f)) + (0.03f * _e625)) - 0.02f)) * _e633));
}
let _e640 = given.uOwn[5i];
param_95 = _e640;
let _e641 = fnHide_f((&param_95));
let _e643 = max(-(_e640), 0f);
let _e645 = (*P_2)[0u];
let _e650 = (*P_2)[0u];
let _e653 = given.uTime;
let _e660 = Q[1u];
Q[1u] = (_e660 + ((0.0035f * sin(((3.53f * _e645) + 1f))) + (0.002f * sin(((10.6f * _e650) + (_e653 * 0.05f))))));
let _e662 = Q[1u];
let _e663 = (*P_2)[0u];
let _e666 = (*P_2)[1u];
param_96 = vec2<f32>((_e663 * 1.6f), (_e666 * 120f));
let _e669 = noise_f((&param_96));
let _e670 = (*P_2);
param_97 = ((_e670 * vec2<f32>(1.6f, 2.6f)) + vec2<f32>(4f, 4f));
let _e673 = fbm_f((&param_97));
let _e674 = (*P_2);
param_98 = (_e674 * 170f);
let _e676 = noise_f((&param_98));
let _e677 = fnQuiet;
let _e678 = mix(0.5f, _e676, _e677);
let _e679 = fnQuiet;
param_99 = 0.52f;
param_100 = 0.8f;
param_101 = _e673;
let _e688 = fnS_f((&param_99), (&param_100), (&param_101));
param_102 = 0.46f;
param_103 = 0.2f;
param_104 = _e673;
let _e692 = fnS_f((&param_102), (&param_103), (&param_104));
param_105 = mix(mix((vec3<f32>(0.885f, 0.805f, 0.685f) * ((1f + (0.07f * (mix(0.5f, _e669, _e679) - 0.5f))) + (0.05f * (_e678 - 0.5f)))), vec3<f32>(0.74f, 0.6f, 0.48f), vec3((0.6f * _e688))), vec3<f32>(0.94f, 0.9f, 0.82f), vec3((0.5f * _e692)));
let _e696 = fnBase_f((&param_105));
let _e699 = given.uOwn[7i];
phi_6501_ = _e696;
if (_e699 > 0f) {
param_106 = _e696;
let _e701 = (*P_2);
param_107 = _e701;
param_108 = vec2<f32>(0.17f, 0.04f);
let _e702 = fnSun_f((&param_106), (&param_107), (&param_108));
phi_6501_ = _e702;
}
let _e704 = phi_6501_;
let _e705 = (*P_2)[0u];
let _e707 = (*P_2)[1u];
param_109 = vec2<f32>((_e705 * 26f), (_e707 * 90f));
let _e710 = noise_f((&param_109));
let _e713 = (*P_2);
param_110 = ((_e713 * 19f) + vec2<f32>(7f, 7f));
let _e716 = noise_f((&param_110));
let _e718 = (*P_2);
param_111 = (_e718 * 70f);
let _e720 = noise_f((&param_111));
let _e726 = fnQuiet;
param_112 = 0.26f;
param_113 = 0.4f;
param_114 = (((((0.45f * _e716) + (0.3f * _e720)) + (0.25f * _e678)) + 1f) - _e726);
let _e728 = fnS_f((&param_112), (&param_113), (&param_114));
let _e729 = (*P_2)[0u];
param_115 = vec2<f32>(_e729, 0f);
let _e731 = fnOne_f((&param_115));
let _e736 = ((0.8f + (0.2f * _e710)) * mix((0.45f + (0.55f * _e728)), 1f, (0.5f * _e731)));
param_116 = vec3<f32>(0.19f, 0.145f, 0.125f);
let _e737 = fnLt_f((&param_116));
param_117 = vec3<f32>(0.6f, 0.25f, 0.16f);
let _e738 = fnLt_f((&param_117));
param_118 = vec3<f32>(0.3f, 0.38f, 0.42f);
let _e739 = fnLt_f((&param_118));
param_119 = (0.362f - _e662);
let _e741 = fnEdge_f((&param_119));
param_120 = (_e662 + 0.375f);
let _e743 = fnEdge_f((&param_120));
let _e749 = mix(_e704, _e737, vec3((((max(_e741, _e743) * _e736) * 0.92f) * _e641)));
phi_6504_ = _e749;
if (_e643 > 0f) {
let _e752 = ((_e662 * 21.73913f) + 0.5f);
let _e753 = floor(_e752);
param_121 = (_e753 + 4f);
let _e755 = hash11_f((&param_121));
let _e756 = (_e753 + 20f);
let _e764 = given.uKind[i32((_e756 - (floor((_e756 / 4f)) * 4f)))];
param_122 = ((abs((fract(_e752) - 0.5f)) - 0.22f) - (0.25f * _e755));
let _e774 = fnEdge_f((&param_122));
phi_6504_ = mix(_e749, mix(_e737, _e764, vec3<f32>(0.7f, 0.7f, 0.7f)), vec3(((((_e643 * 0.8f) * _e736) * _e774) * step(abs((_e662 - 0.02f)), 0.24f))));
}
let _e783 = phi_6504_;
let _e785 = Q[0u];
let _e792 = (_e662 - 0.292f);
let _e793 = (_e792 * 19.230768f);
let _e798 = max(((abs((fract((_e785 * 13.483146f)) - 0.5f)) * 2f) - _e793), max((_e792 * -19.230768f), (_e793 - 1f)));
let _e806 = given.uTexture;
param_123 = ((abs(sin((((_e785 * 26.966291f) + _e793) * 9f))) - 0.35f) - (0.6f * _e806));
let _e809 = fnEdge_f((&param_123));
param_124 = _e798;
let _e810 = fnEdge_f((&param_124));
param_125 = (abs(_e798) - 0.06f);
let _e813 = fnEdge_f((&param_125));
param_126 = 2i;
param_127 = _e738;
param_128 = 0.6f;
let _e818 = fnInk_f((&param_126), (&param_127), (&param_128));
let _e820 = fnGain;
phi_6507_ = mix(_e783, _e818, vec3(((max(((_e810 * _e809) * (0.55f + (0.4f * clamp((_e820 * _e806), 0f, 1f)))), (((_e813 * step(-0.1f, _e793)) * step(_e793, 1.1f)) * 0.8f)) * _e736) * _e641)));
phi_6505_ = 0i;
loop {
let _e833 = phi_6507_;
let _e835 = phi_6505_;
local_10 = _e833;
if (_e835 < 8i) {
let _e837 = f32(_e835);
if (_e835 < 3i) {
phi_6530_ = (-0.222f + (0.017f * _e837));
} else {
if (_e835 < 5i) {
phi_6529_ = (-0.345f + (0.012f * (_e837 - 3f)));
} else {
phi_6529_ = (0.262f + (0.013f * (_e837 - 5f)));
}
let _e849 = phi_6529_;
phi_6530_ = _e849;
}
let _e851 = phi_6530_;
let _e852 = (_e835 * 2i);
let _e855 = given.uBands[_e852];
let _e859 = given.uBands[(_e852 + 1i)];
let _e860 = max(_e855, _e859);
param_129 = ((abs((_e662 - _e851)) - 0.0016f) - (0.0034f * _e860));
let _e869 = fnEdge_f((&param_129));
local_12 = mix(_e833, select(_e737, _e738, vec3((_e835 == 1i))), vec3((((_e869 * _e736) * (0.75f + (0.25f * _e860))) * _e641)));
continue;
} else {
break;
}
continuing {
let _e1246 = local_12;
phi_6507_ = _e1246;
phi_6505_ = (_e835 + 1i);
}
}
let _e878 = Q[0u];
let _e883 = vec2<f32>((_e878 * 6.179775f), ((_e662 + 0.283f) * 10f));
q_6 = _e883;
let _e885 = q_6[1u];
let _e888 = fnGain;
let _e891 = given.uDrone;
let _e893 = fnGain;
let _e895 = (*P_2)[0u];
param_130 = vec2<f32>(_e895, -0.25f);
let _e897 = fnOne_f((&param_130));
let _e900 = clamp((((_e888 * 1.3f) * _e891) + ((0.4f * _e893) * _e897)), 0f, 1f);
let _e902 = (0.3f * _e900);
param_131 = _e883;
param_132 = (_e653 * 0.09f);
param_133 = (0.4f + _e902);
let _e904 = fnCurl_f((&param_131), (&param_132), (&param_133));
c_13 = (_e904 * step(abs(_e885), 0.52f));
param_134 = 0i;
param_135 = _e738;
param_136 = 0.5f;
let _e906 = fnInk_f((&param_134), (&param_135), (&param_136));
let _e908 = c_13[1u];
let _e915 = local_10;
param_137 = 0i;
param_138 = _e737;
param_139 = 0.42f;
let _e917 = fnInk_f((&param_137), (&param_138), (&param_139));
let _e919 = c_13[0u];
let _e928 = given.uOwn[1i];
phi_6512_ = 1f;
phi_6510_ = _e662;
if (_e928 != 0f) {
let _e930 = (_e928 > 0f);
let _e933 = exp2((_e928 * select(0.6f, 1.585f, _e930)));
let _e937 = (_e662 - 0.02f);
param_140 = 0f;
param_141 = 0.004f;
param_142 = ((0.5f * mix(0.47f, 0.72f, max(_e640, 0f))) - abs(_e937));
let _e940 = fnS_f((&param_140), (&param_141), (&param_142));
if (_e928 < 0f) {
phi_6508_ = (0.03f * _e928);
} else {
phi_6508_ = (0.235f * pow(sin((1.5707964f * (_e933 - 1f))), 2f));
}
let _e950 = phi_6508_;
let _e951 = ((_e937 * _e933) + _e950);
if _e930 {
phi_6509_ = floor(((_e951 * 2.1276596f) + 0.5f));
} else {
phi_6509_ = 0f;
}
let _e956 = phi_6509_;
let _e957 = Q[0u];
Q[0u] = ((_e957 * _e933) + (0.22f * _e956));
phi_6512_ = _e940;
phi_6510_ = ((_e951 - (_e956 * 0.47f)) + 0.02f);
}
let _e965 = phi_6512_;
let _e967 = phi_6510_;
let _e968 = Q[0u];
let _e969 = (_e968 * 2.247191f);
let _e971 = floor((_e969 + 0.5f));
let _e972 = floor(_e969);
let _e974 = vec2<f32>((_e971 * 0.445f), 0.03f);
c_14 = _e974;
let _e975 = Q[0u];
let _e978 = ((vec2<f32>(_e975, _e967) - _e974) * vec2<f32>(2.4390244f, 2.4390244f));
let _e980 = c_14[0u];
param_143 = vec2<f32>(_e980, 0.14f);
param_144 = 0.09f;
let _e982 = fnThere_f((&param_143), (&param_144));
let _e991 = select(0f, 1f, (abs(((_e971 - (floor((_e971 / 4f)) * 4f)) - 1f)) < 0.5f));
param_145 = _e978;
param_146 = _e991;
let _e992 = fnWader_f((&param_145), (&param_146));
w = _e992;
let _e995 = given.uOwn[2i];
if (_e995 < 0f) {
let _e997 = w;
param_147 = (((_e978 + vec2<f32>(0f, (0.02f - (0.2f * _e991)))) * vec2<f32>(select(-1f, 1f, (_e991 < 0.5f)), 1f)) * 0.85f);
param_148 = ((_e653 * 0.4f) + _e971);
let _e1009 = fnFish_f((&param_147), (&param_148));
w = mix(_e997, _e1009, vec2(-(_e995)));
}
param_149 = _e995;
let _e1013 = fnHide_f((&param_149));
let _e1016 = w[0u];
w[0u] = (_e1016 * (_e965 * _e1013));
param_150 = 3i;
param_151 = _e738;
param_152 = 0.55f;
let _e1018 = fnInk_f((&param_150), (&param_151), (&param_152));
let _e1024 = max(-(_e995), 0f);
let _e1029 = w[0u];
let _e1032 = w[1u];
let _e1033 = fnQuiet;
let _e1037 = fnGain;
let _e1040 = given.uPhrase;
c_14[0u] = ((_e972 + 0.5f) * 0.445f);
let _e1050 = Q[0u];
let _e1052 = c_14;
param_153 = _e1052;
param_154 = 0.09f;
let _e1055 = fnThere_f((&param_153), (&param_154));
param_155 = ((vec2<f32>(_e1050, _e967) - _e1052) * vec2<f32>(2.4390244f, 2.4390244f));
param_156 = (0.06f * sin(((_e653 * 0.21f) + (_e972 * 1.3f))));
let _e1062 = fnReed_f((&param_155), (&param_156));
r_1 = _e1062;
phi_6521_ = 0i;
loop {
let _e1064 = phi_6521_;
if (_e1064 < select(0i, 2i, (_e995 > 0f))) {
let _e1068 = f32(_e1064);
let _e1069 = Q[0u];
let _e1073 = (((_e1069 * 2.247191f) + 0.36f) + (0.31f * _e1068));
let _e1074 = floor(_e1073);
let _e1075 = r_1;
let _e1077 = ((_e1073 - _e1074) - 0.5f);
param_157 = ((vec2<f32>((_e1077 * 1.0853659f), ((_e967 - 0.03f) * 2.4390244f)) * (1.12f - (0.22f * _e1068))) + vec2<f32>(0f, (0.06f - (0.11f * _e1068))));
param_158 = (0.1f * sin((((_e653 * 0.17f) + (_e1074 * 1.7f)) + _e1068)));
let _e1096 = fnReed_f((&param_157), (&param_158));
param_159 = 0f;
param_160 = 0.5f;
param_161 = _e995;
let _e1097 = fnS_f((&param_159), (&param_160), (&param_161));
r_1 = max(_e1075, (_e1096 * _e1097));
continue;
} else {
break;
}
continuing {
phi_6521_ = (_e1064 + 1i);
}
}
let _e1104 = r_1;
r_1 = (_e1104 * (_e965 * (1f - (0.75f * _e1024))));
param_162 = 1i;
param_163 = _e739;
param_164 = 0.5f;
let _e1106 = fnInk_f((&param_162), (&param_163), (&param_164));
let _e1108 = r_1[0u];
let _e1110 = fnGain;
let _e1113 = given.uPad;
let _e1114 = (_e1055.x + _e1113);
param_165 = 1i;
param_166 = _e738;
param_167 = 0.7f;
let _e1121 = fnInk_f((&param_165), (&param_166), (&param_167));
let _e1123 = r_1[1u];
let _e1125 = fnGain;
param_168 = ((_e967 - 0.2f) * 28.571428f);
let _e1135 = fnBell_f((&param_168));
param_169 = ((_e967 - 0.232f) * 166.66667f);
let _e1139 = fnBell_f((&param_169));
param_170 = ((_e967 + 0.12f) * 16.666668f);
let _e1144 = fnBell_f((&param_170));
let _e1148 = given.uSpace;
let _e1152 = (*P_2)[0u];
let _e1156 = (*P_2)[1u];
param_171 = vec2<f32>(((_e1152 * 2.2f) - (_e653 * 0.02f)), (_e1156 * 60f));
let _e1159 = noise_f((&param_171));
param_172 = 0.3f;
param_173 = 0.42f;
param_174 = abs(_e967);
let _e1166 = fnS_f((&param_172), (&param_173), (&param_174));
param_175 = 0.1f;
param_176 = 0.4f;
param_177 = -(_e967);
let _e1170 = fnS_f((&param_175), (&param_176), (&param_177));
phi_6527_ = ((mix(mix(mix(mix(mix(_e915, _e906, vec3(((((_e908 * _e736) * 0.85f) * _e900) * _e641))), _e917, vec3((((_e919 * _e736) * (0.7f + _e902)) * _e641))), mix(_e737, _e1018, vec3(((0.15f + (0.45f * _e991)) + ((0.5f - (0.3f * _e991)) * _e1024)))), vec3((((_e1029 * _e736) * (1f - (_e1032 * _e1033))) * clamp((0.72f + ((0.3f * _e1037) * (_e982.x + _e1040))), 0f, 1f)))), _e1106, vec3(((_e1108 * _e736) * clamp((0.6f + ((0.4f * _e1110) * _e1114)), 0f, 1f)))), _e1121, vec3(((_e1123 * _e736) * clamp((0.5f + ((0.5f * _e1125) * _e1114)), 0f, 1f)))) + (vec3<f32>(1f, 0.98f, 0.94f) * (((((_e1135 * 0.16f) + (_e1139 * 0.12f)) + (_e1144 * 0.05f)) * (0.6f + (0.8f * _e1148))) * (0.6f + (0.5f * _e1159))))) * ((1f - (0.28f * _e1166)) - (0.1f * _e1170)));
phi_6526_ = 0i;
loop {
let _e1175 = phi_6527_;
let _e1177 = phi_6526_;
local_11 = _e1175;
if (_e1177 < 2i) {
let _e1179 = f32(_e1177);
let _e1182 = (*P_2)[1u];
param_178 = vec2<f32>((_e1182 * 7f), (_e1179 + 3f));
let _e1186 = noise_f((&param_178));
let _e1189 = (*P_2)[1u];
param_179 = vec2<f32>((_e1189 * 31f), _e1179);
let _e1192 = noise_f((&param_179));
let _e1195 = (*P_2)[1u];
let _e1201 = (*P_2)[0u];
param_180 = (abs((_e1201 - (((((0.85f * _e1179) - 0.38f) + (0.09f * _e1186)) + (0.03f * _e1192)) + ((0.12f * _e1195) * (1f - (2f * _e1179)))))) - 0.0012f);
let _e1205 = fnEdge_f((&param_180));
local_13 = (_e1175 * (1f - (0.5f * _e1205)));
continue;
} else {
break;
}
continuing {
let _e1258 = local_13;
phi_6527_ = _e1258;
phi_6526_ = (_e1177 + 1i);
}
}
let _e1210 = fnHit;
let _e1212 = fnDx;
param_181 = 0.011f;
param_182 = 0.002f;
param_183 = (abs(_e1212) / max(0.15f, (1f - ((_e967 * _e967) * 5f))));
let _e1219 = fnS_f((&param_181), (&param_182), (&param_183));
let _e1223 = local_11;
let _e1225 = fnHit;
let _e1227 = fnDx;
param_184 = (_e1227 * 16.666668f);
let _e1229 = fnBell_f((&param_184));
let _e1234 = given.uCue;
let _e1236 = (*P_2)[0u];
param_185 = (_e1236 * 2.857143f);
let _e1238 = fnBell_f((&param_185));
return ((mix(_e1223, vec3<f32>(1f, 0.97f, 0.92f), vec3(((0.85f * _e1210) * _e1219))) * (vec3<f32>(1f, 1f, 1f) + ((vec3<f32>(0.14f, 0.1f, 0.04f) * _e1225) * _e1229))) * (1f + ((0.14f * _e1234) * _e1238)));
}
fn fnWheel_f(q_7: ptr<function, vec2<f32>>, n_1: ptr<function, f32>, turn_2: ptr<function, f32>) -> f32 {
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var phi_6446_: f32;
let _e506 = (*q_7);
let _e507 = length(_e506);
if (_e507 > 0.0001f) {
let _e510 = (*q_7)[1u];
let _e512 = (*q_7)[0u];
phi_6446_ = atan2(_e510, _e512);
} else {
phi_6446_ = 0f;
}
let _e515 = phi_6446_;
param_186 = (abs((_e507 - 0.965f)) - 0.035f);
let _e519 = fnEdge_f((&param_186));
param_187 = (abs((_e507 - 0.895f)) - 0.008f);
let _e523 = fnEdge_f((&param_187));
param_188 = (_e507 - 0.085f);
let _e527 = fnEdge_f((&param_188));
let _e529 = (*n_1);
let _e532 = (*q_7)[0u];
let _e534 = (*turn_2);
let _e537 = sin(((0.5f * _e529) * ((_e515 + _e532) - _e534)));
let _e538 = fwidth(_e537);
let _e539 = (*n_1);
let _e543 = ((_e539 * 0.00375f) / max(_e507, 0.05f));
param_189 = (_e543 + _e538);
param_190 = (max((_e543 - _e538), 0f) - 0.0001f);
param_191 = abs(_e537);
let _e549 = fnS_f((&param_189), (&param_190), (&param_191));
param_192 = 0.7f;
param_193 = 1.8f;
param_194 = _e538;
let _e552 = fnS_f((&param_192), (&param_193), (&param_194));
return max(max(max(_e519, (0.7f * _e523)), _e527), (((0.85f * mix(_e549, clamp((_e543 * 0.8f), 0f, 1f), _e552)) * step(_e507, 0.95f)) * step(0.06f, _e507)));
}
fn fnCycle_f(q_8: ptr<function, vec2<f32>>, turn_3: ptr<function, f32>) -> f32 {
var param_195: vec2<f32>;
var param_196: f32;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var phi_6447_: f32;
let _e505 = (*q_8);
param_195 = _e505;
param_196 = 22f;
let _e506 = (*turn_3);
param_197 = _e506;
let _e507 = fnWheel_f((&param_195), (&param_196), (&param_197));
let _e508 = (*q_8);
let _e511 = (*turn_3);
param_198 = ((_e508 - vec2<f32>(1.2f, -0.65f)) * vec2<f32>(2.857143f, 2.857143f));
param_199 = 12f;
param_200 = (_e511 * 2.857f);
let _e513 = fnWheel_f((&param_198), (&param_199), (&param_200));
let _e515 = (*q_8);
let _e516 = length(_e515);
if (_e516 > 0.0001f) {
let _e519 = (*q_8)[1u];
let _e521 = (*q_8)[0u];
phi_6447_ = atan2(_e519, _e521);
} else {
phi_6447_ = 0f;
}
let _e524 = phi_6447_;
let _e527 = clamp(((1.72f - _e524) * 0.45045045f), 0f, 1f);
param_201 = max(((abs((_e516 - (1.12f + ((0.245f * _e527) * _e527)))) - 0.036f) + (0.018f * _e527)), max((_e524 - 1.575f), (-0.494f - _e524)));
let _e540 = fnEdge_f((&param_201));
let _e543 = (*q_8)[0u];
let _e548 = (*q_8)[1u];
let _e552 = (*q_8)[1u];
let _e554 = (*q_8)[1u];
param_202 = max(((abs((_e543 + 0.015f)) - 0.024f) - (0.012f * clamp(_e548, 0f, 1f))), max(-(_e552), (_e554 - 1.2f)));
let _e558 = fnEdge_f((&param_202));
let _e560 = (*q_8)[0u];
let _e561 = (_e560 + 0.06f);
let _e562 = (*q_8)[1u];
let _e575 = (*q_8);
let _e576 = (*q_8)[0u];
param_203 = min(max(((abs(((_e562 - 1.2f) + ((1.1f * _e561) * _e561))) - 0.017f) - ((0.06f * _e561) * _e561)), (abs(_e561) - 0.26f)), (length(((_e575 - vec2<f32>(0.27f, (1.2f - (0.12f * _e576)))) * vec2<f32>(1f, 3.6f))) - 0.15f));
let _e585 = fnEdge_f((&param_203));
return max(max(max(max(_e507, _e513), _e540), _e558), _e585);
}
fn fnLeaf_f(q_9: ptr<function, vec2<f32>>, ph_1: ptr<function, f32>) -> vec2<f32> {
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
let _e503 = (*q_9)[0u];
let _e505 = (*q_9)[1u];
let _e507 = (*ph_1);
let _e514 = (*ph_1);
let _e516 = cos(((_e503 * 2.3f) + _e514));
let _e524 = abs((_e505 - (0.35f * sin(((_e503 * 1.6f) + (_e507 * 0.7f))))));
param_204 = (_e524 - 0.014f);
let _e539 = fnEdge_f((&param_204));
param_205 = max((_e524 - (((0.42f * clamp((1f - (_e503 * _e503)), 0f, 1f)) * (1f - (0.25f * _e503))) * (0.1f + (0.9f * abs(_e516))))), (abs(_e503) - 1f));
let _e540 = fnEdge_f((&param_205));
param_206 = max((_e524 - 0.022f), max((0.9f - _e503), (_e503 - 1.5f)));
let _e541 = fnEdge_f((&param_206));
param_207 = -0.3f;
param_208 = 0.3f;
param_209 = _e516;
let _e543 = fnS_f((&param_207), (&param_208), (&param_209));
return vec2<f32>(max(_e540, _e541), ((0.5f + (0.35f * _e543)) - (0.3f * _e539)));
}
fn fnCloth_f(q_10: ptr<function, vec2<f32>>, len: ptr<function, f32>, tall: ptr<function, f32>, ph_2: ptr<function, f32>) -> vec3<f32> {
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
let _e509 = (*q_10)[0u];
let _e510 = (*len);
let _e511 = (_e509 / _e510);
param_210 = 0f;
param_211 = 0.62f;
param_212 = _e511;
let _e512 = fnS_f((&param_210), (&param_211), (&param_212));
let _e514 = (*ph_2);
let _e515 = ((_e511 * 10f) - _e514);
let _e516 = (*tall);
let _e521 = (*tall);
let _e528 = ((((0.36f * _e516) * _e512) * sin(_e515)) + (((0.14f * _e521) * _e512) * sin(((_e515 * 1.7f) + 1f))));
let _e530 = (_e528 - (0.05f * _e511));
let _e531 = (*tall);
let _e543 = ((_e528 - ((_e531 * (1f - (0.5f * _e511))) * (1f - ((0.3f * _e512) * sin((_e515 + 1.5f)))))) - (0.03f * _e511));
let _e545 = (*q_10)[1u];
let _e549 = ((_e545 - _e543) / max((_e530 - _e543), 0.01f));
let _e556 = (*q_10)[1u];
let _e558 = (*q_10)[1u];
let _e561 = (*q_10)[0u];
let _e564 = (*len);
param_213 = max(max((_e556 - _e530), (_e543 - _e558)), max(-(_e561), ((_e511 - (1f - (0.16f * (1f - abs(((2f * _e549) - 1f)))))) * _e564)));
let _e573 = fnEdge_f((&param_213));
param_214 = -0.2f;
param_215 = 0f;
param_216 = (1.02f - _e511);
let _e575 = fnS_f((&param_214), (&param_215), (&param_216));
param_217 = 0.1f;
param_218 = 0f;
param_219 = min(_e549, (1f - _e549));
let _e579 = fnS_f((&param_217), (&param_218), (&param_219));
return vec3<f32>((_e573 * _e575), (sin(((_e515 + 0.9f) + (1.2f * _e549))) * _e512), _e579);
}
fn fnBird_f(q_11: ptr<function, vec2<f32>>, beat: ptr<function, f32>) -> vec2<f32> {
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
let _e500 = (*beat);
let _e502 = (*q_11)[0u];
let _e508 = (*q_11)[1u];
let _e509 = (_e508 - (0.07f * sin((_e500 + (_e502 * 2.2f)))));
let _e510 = (*q_11)[0u];
let _e514 = abs(_e509);
param_220 = ((_e510 + 0.62f) * 8.333334f);
let _e522 = fnBell_f((&param_220));
let _e541 = (_e510 - 0.55f);
let _e542 = (_e541 * 1.1764705f);
let _e554 = (*beat);
let _e557 = (1.05f + (0.3f * sin(_e554)));
let _e558 = (*beat);
let _e562 = (0.75f - (0.3f * sin((_e558 + 0.8f))));
let _e563 = (_e509 - 0.02f);
let _e565 = clamp((_e563 / _e557), 0f, 1f);
let _e567 = (1f - _e565);
let _e573 = (*beat);
let _e589 = (0.05f - _e509);
let _e591 = clamp((_e589 / _e562), 0f, 1f);
param_221 = min(min(max((_e514 - (((0.17f * pow(clamp((1f - (_e510 * _e510)), 0f, 1f), 0.62f)) * (1f - (0.6f * _e510))) * (1f - (0.12f * _e522)))), (abs(_e510) - 1f)), max((abs((_e509 + 0.02f)) - (0.05f * clamp(((_e510 + 1.22f) * 3.3333333f), 0f, 1f))), max((-1.22f - _e510), (_e510 + 0.8f)))), max((abs((_e514 - ((_e541 * 0.12941176f) * _e542))) - (0.06f * (1f - _e542))), max((_e541 * -1.1764705f), (_e542 - 1f))));
let _e610 = fnEdge_f((&param_221));
param_222 = max((abs((_e510 - (((-0.22f - ((0.75f * _e565) * _e567)) + ((1.05f * _e565) * _e565)) + (0.12f * sin((_e573 + (_e565 * 3f))))))) - (0.36f * pow(_e567, 0.65f))), max(-(_e509), (_e563 - (0.97f * _e557))));
let _e611 = fnEdge_f((&param_222));
param_223 = max((abs((_e510 - ((-0.12f - (0.4f * _e591)) + ((1.15f * _e591) * _e591)))) - (0.3f * pow((1f - _e591), 0.7f))), max((_e509 - 0.05f), (_e589 - (0.97f * _e562))));
let _e613 = fnEdge_f((&param_223));
return vec2<f32>(max(_e610, _e611), _e613);
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e495 = (*x_3);
let _e497 = (clamp(_e495, 0f, 1f) * 15f);
let _e499 = i32(floor(_e497));
let _e502 = given.uBands[_e499];
let _e507 = given.uBands[min((_e499 + 1i), 15i)];
return mix(_e502, _e507, fract(_e497));
}
fn fnPassing_f(P_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var W: vec2<f32>;
var param_224: vec2<f32>;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: vec3<f32>;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var m: vec4<f32>;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: vec3<f32>;
var param_276: vec3<f32>;
var param_277: vec3<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var at3_: vec3<f32>;
var param_283: f32;
var param_284: f32;
var c_15: vec2<f32>;
var a_3: vec2<f32>;
var param_285: vec2<f32>;
var param_286: f32;
var q_12: vec2<f32>;
var b_3: vec2<f32>;
var param_287: vec2<f32>;
var param_288: f32;
var param_289: f32;
var param_290: i32;
var param_291: vec3<f32>;
var param_292: f32;
var c_16: vec2<f32>;
var param_293: f32;
var a_4: vec2<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: i32;
var param_300: vec3<f32>;
var param_301: f32;
var d: vec2<f32>;
var q_13: vec3<f32>;
var param_302: vec2<f32>;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var at3_1: vec3<f32>;
var c_17: vec2<f32>;
var param_309: vec2<f32>;
var q_14: vec2<f32>;
var l: vec2<f32>;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: i32;
var param_313: vec3<f32>;
var param_314: f32;
var c_18: vec2<f32>;
var a_5: vec2<f32>;
var param_315: vec2<f32>;
var param_316: f32;
var q_15: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: i32;
var param_321: vec3<f32>;
var param_322: f32;
var param_323: f32;
var param_324: vec2<f32>;
var param_325: f32;
var param_326: i32;
var param_327: vec3<f32>;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: vec2<f32>;
var param_332: f32;
var phi_6450_: vec3<f32>;
var phi_6451_: vec3<f32>;
var phi_6459_: vec3<f32>;
var phi_6452_: i32;
var phi_6458_: vec3<f32>;
var phi_6453_: i32;
var phi_6483_: vec3<f32>;
var phi_6487_: f32;
var phi_6457_: vec3<f32>;
var phi_6454_: i32;
var phi_6461_: f32;
var phi_6471_: f32;
var phi_6468_: f32;
var phi_6479_: f32;
var phi_6477_: vec3<f32>;
var phi_6480_: f32;
var phi_6456_: vec3<f32>;
var phi_6455_: i32;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
let _e623 = (*P_3);
W = _e623;
let _e626 = given.uOwn[1i];
if (_e626 < 0f) {
let _e628 = (*P_3);
(*P_3) = (((_e628 - vec2<f32>(0.12f, -0.33f)) * (1f + (0.5f * _e626))) + vec2<f32>(0.12f, -0.33f));
}
if (_e626 > 0f) {
let _e636 = exp2((1.585f * _e626));
let _e638 = (*P_3)[1u];
let _e644 = (*P_3)[0u];
let _e648 = (((_e644 * _e636) + (0.73f * floor((((0.395f - _e638) * _e636) * 1.3157895f)))) + 0.89f);
let _e654 = (*P_3)[1u];
let _e656 = ((0.395f - _e654) * _e636);
(*P_3) = vec2<f32>(((_e648 - (floor((_e648 / 1.78f)) * 1.78f)) - 0.89f), (0.395f - (_e656 - (floor((_e656 / 0.76f)) * 0.76f))));
}
let _e665 = given.uOwn[3i];
if (_e665 < 0f) {
let _e669 = W[0u];
let _e672 = given.uTime;
let _e676 = W[1u];
param_224 = vec2<f32>(((_e669 * 0.7f) + (_e672 * 0.02f)), (_e676 * 36f));
let _e679 = noise_f((&param_224));
param_225 = 0.3f;
param_226 = 0.8f;
param_227 = _e679;
let _e680 = fnS_f((&param_225), (&param_226), (&param_227));
let _e681 = W[1u];
param_228 = vec2<f32>(3f, (_e681 * 110f));
let _e684 = noise_f((&param_228));
let _e688 = (*P_3)[0u];
(*P_3)[0u] = (_e688 + ((_e665 * 0.2f) * (_e680 * _e684)));
}
let _e692 = given.uOwn[2i];
let _e693 = max(_e692, 0f);
let _e695 = max(-(_e692), 0f);
let _e698 = given.uOwn[5i];
let _e700 = max(-(_e698), 0f);
param_229 = _e698;
let _e701 = fnHide_f((&param_229));
let _e703 = W[0u];
let _e706 = (*P_3)[1u];
param_230 = vec2<f32>((_e703 * 0.35f), (_e706 * 34f));
let _e709 = noise_f((&param_230));
let _e710 = W[0u];
let _e712 = (*P_3)[1u];
param_231 = vec2<f32>((_e710 * 0.6f), ((_e712 * 110f) + 40f));
let _e716 = noise_f((&param_231));
let _e717 = W[0u];
let _e719 = (*P_3)[1u];
param_232 = vec2<f32>((_e717 * 1.4f), (_e719 * 380f));
let _e722 = noise_f((&param_232));
param_233 = -0.06f;
param_234 = -0.2f;
let _e723 = (*P_3)[1u];
param_235 = _e723;
let _e724 = fnS_f((&param_233), (&param_234), (&param_235));
param_236 = -0.02f;
param_237 = 0.42f;
let _e727 = (*P_3)[1u];
param_238 = _e727;
let _e728 = fnS_f((&param_236), (&param_237), (&param_238));
param_239 = (mix(vec3<f32>(0.905f, 0.91f, 0.905f), vec3<f32>(0.83f, 0.822f, 0.8f), vec3(_e724)) - vec3((0.06f * _e728)));
let _e740 = fnBase_f((&param_239));
let _e744 = fnQuiet;
let _e747 = (_e740 * (1f + (((((((_e709 - 0.5f) * 0.5f) + ((_e716 - 0.5f) * 0.35f)) + ((_e722 - 0.5f) * 0.25f)) * mix(0.06f, 0.26f, _e724)) * _e701) * _e744)));
let _e750 = given.uOwn[7i];
phi_6450_ = _e747;
if (_e750 > 0f) {
param_240 = _e747;
let _e752 = (*P_3);
param_241 = _e752;
param_242 = vec2<f32>(0.36f, 0.14f);
let _e753 = fnSun_f((&param_240), (&param_241), (&param_242));
phi_6450_ = _e753;
}
let _e755 = phi_6450_;
let _e757 = (*P_3)[1u];
param_243 = (((_e757 + 0.125f) + (0.004f * _e709)) * 83.333336f);
let _e762 = fnBell_f((&param_243));
let _e765 = (*P_3)[1u];
param_244 = ((_e765 + 0.155f) * 249.99998f);
let _e768 = fnBell_f((&param_244));
let _e772 = (*P_3)[1u];
let _e775 = clamp(((_e772 - -0.365f) * 1.3157895f), 0f, 1f);
let _e776 = W[0u];
let _e779 = given.uTime;
let _e782 = (*P_3)[1u];
param_245 = vec2<f32>(((_e776 * 0.5f) - (_e779 * 0.01f)), ((_e782 * 46f) + 9f));
let _e786 = noise_f((&param_245));
param_246 = 0.46f;
param_247 = 0.8f;
param_248 = _e786;
let _e787 = fnS_f((&param_246), (&param_247), (&param_248));
let _e788 = W[0u];
let _e791 = (*P_3)[1u];
param_249 = vec2<f32>(((_e788 * 0.9f) + 5f), (_e791 * 150f));
let _e794 = noise_f((&param_249));
param_250 = 0.55f;
param_251 = 0.85f;
param_252 = _e794;
let _e795 = fnS_f((&param_250), (&param_251), (&param_252));
let _e798 = W[0u];
let _e800 = (*P_3)[1u];
param_253 = vec2<f32>((_e798 * 0.15f), ((_e800 * 19f) + 31f));
let _e804 = noise_f((&param_253));
param_254 = 0.42f;
param_255 = 0.62f;
param_256 = _e804;
let _e805 = fnS_f((&param_254), (&param_255), (&param_256));
param_257 = mix(vec3<f32>(0.27f, 0.37f, 0.42f), vec3<f32>(0.6f, 0.33f, 0.25f), vec3(_e805));
let _e808 = fnLt_f((&param_257));
param_258 = _e775;
let _e809 = band_f((&param_258));
let _e817 = mix((_e755 * ((1f - ((0.16f * _e701) * _e762)) - (0.1f * _e768))), _e808, vec3((clamp((((_e787 + (0.7f * _e795)) * _e809) * (0.58f - (0.28f * _e775))), 0f, 1f) * _e701)));
phi_6451_ = _e817;
if (_e700 > 0f) {
let _e819 = (*P_3)[1u];
let _e821 = W[0u];
let _e823 = (*P_3)[1u];
param_259 = vec2<f32>((_e821 * 0.4f), (_e823 * 3f));
let _e826 = noise_f((&param_259));
let _e828 = ((_e819 * 9f) + (0.4f * _e826));
let _e829 = floor(_e828);
let _e830 = (_e828 - _e829);
param_260 = (_e829 + 2f);
let _e832 = hash11_f((&param_260));
let _e833 = (_e829 + 40f);
let _e841 = given.uKind[i32((_e833 - (floor((_e833 / 4f)) * 4f)))];
param_261 = 0f;
param_262 = 0.1f;
param_263 = _e830;
let _e850 = fnS_f((&param_261), (&param_262), (&param_263));
let _e852 = (0.75f * _e832);
param_264 = (0.25f + _e852);
param_265 = (0.15f + _e852);
param_266 = _e830;
let _e855 = fnS_f((&param_264), (&param_265), (&param_266));
param_267 = 0.25f;
param_268 = 0.6f;
param_269 = ((_e709 * 0.6f) + (0.4f * _e716));
let _e860 = fnS_f((&param_267), (&param_268), (&param_269));
phi_6451_ = mix(_e817, ((mix(_e841, vec3<f32>(0.5f, 0.5f, 0.5f), vec3<f32>(0.1f, 0.1f, 0.1f)) * (0.5f + (0.7f * _e832))) * (0.85f + (0.3f * _e716))), vec3(((((_e700 * 0.85f) * _e850) * _e855) * (0.45f + (0.55f * _e860)))));
}
let _e867 = phi_6451_;
let _e868 = W[0u];
let _e872 = W[1u];
param_270 = vec2<f32>(((_e868 * 0.56179774f) + 0.5f), clamp((0.5f - (_e872 * 1.2820513f)), 0.04f, 0.96f));
let _e877 = piece_f((&param_270));
m = _e877;
let _e880 = m[0u];
let _e882 = m[1u];
let _e884 = m[2u];
let _e893 = m[3u];
let _e895 = fnGain;
let _e898 = W[0u];
let _e901 = (*P_3)[1u];
param_271 = vec2<f32>(((_e898 * 0.8f) + 2f), ((_e901 * 75f) + 70f));
let _e905 = noise_f((&param_271));
param_272 = 0.42f;
param_273 = 0.72f;
param_274 = _e905;
let _e906 = fnS_f((&param_272), (&param_273), (&param_274));
param_275 = vec3<f32>(0.25f, 0.265f, 0.28f);
let _e911 = fnLt_f((&param_275));
param_276 = vec3<f32>(0.6f, 0.27f, 0.19f);
let _e912 = fnLt_f((&param_276));
param_277 = vec3<f32>(0.24f, 0.36f, 0.43f);
let _e913 = fnLt_f((&param_277));
let _e915 = given.uSpace;
let _e917 = mix(0.12f, -0.06f, (1f - _e915));
let _e919 = (*P_3)[0u];
param_278 = vec2<f32>((_e919 * 130f), 3f);
let _e922 = noise_f((&param_278));
let _e925 = (*P_3)[1u];
(*P_3)[1u] = (_e925 + (0.0011f * (_e922 - 0.5f)));
phi_6459_ = (_e867 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.48f, 0.48f, 0.48f) + ((_e877.xyz / vec3(max(max(_e880, max(_e882, _e884)), 0.05f))) * 0.2f)), vec3((clamp(((_e893 * 0.68f) * _e895), 0f, 1f) * _e906))));
phi_6452_ = 0i;
loop {
let _e928 = phi_6459_;
let _e930 = phi_6452_;
local_16 = _e928;
if (_e930 < 4i) {
let _e932 = f32(_e930);
param_279 = (_e932 + 5f);
let _e936 = hash11_f((&param_279));
let _e939 = (*P_3)[0u];
let _e941 = (*P_3)[1u];
param_280 = _e932;
let _e949 = hash11_f((&param_280));
let _e952 = (*P_3)[1u];
param_281 = (_e932 + 9f);
let _e955 = hash11_f((&param_281));
let _e958 = (*P_3)[1u];
param_282 = max(((abs(((_e939 - ((-0.74f + (0.46f * _e932)) + (0.12f * _e936))) - (0.012f * sin(((_e941 * 9f) + _e932))))) - 0.0022f) - (0.002f * _e949)), max(((_e952 - 0.1f) - (0.1f * _e955)), (-0.15f - _e958)));
let _e962 = fnEdge_f((&param_282));
local_15 = mix(_e928, _e911, vec3((((_e962 * (0.3f - _e917)) * _e701) * (1f - _e693))));
continue;
} else {
break;
}
continuing {
let _e1503 = local_15;
phi_6459_ = _e1503;
phi_6452_ = (_e930 + 1i);
}
}
let _e1507 = local_16;
phi_6458_ = _e1507;
phi_6453_ = 0i;
loop {
let _e972 = phi_6458_;
let _e974 = phi_6453_;
local_18 = _e972;
if (_e974 < select(3i, 6i, (_e692 > 0f))) {
let _e978 = f32(_e974);
let _e979 = (_e974 == 0i);
if _e979 {
phi_6483_ = vec3<f32>(-0.5f, 0.225f, 0.09f);
} else {
phi_6483_ = select(vec3<f32>(0.02f, 0.16f, 0.042f), vec3<f32>(0.34f, 0.255f, 0.064f), vec3((_e974 == 1i)));
}
let _e984 = phi_6483_;
at3_ = _e984;
if (_e974 > 2i) {
param_283 = (_e978 + 1f);
let _e990 = hash11_f((&param_283));
param_284 = (_e978 + 6f);
let _e998 = hash11_f((&param_284));
at3_ = vec3<f32>((-0.62f + (0.5f * (_e978 - 3f))), ((-0.1f - (0.13f * _e990)) + (0.1f * sin((_e978 * 2.4f)))), ((0.04f + (0.06f * _e998)) * sqrt(_e693)));
}
if (_e693 > 0f) {
let _e1009 = at3_[2u];
at3_[2u] = (_e1009 * (1f + (select(0.5f, 0.9f, _e979) * _e693)));
}
let _e1011 = at3_;
let _e1012 = _e1011.xy;
c_15 = _e1012;
param_285 = _e1012;
param_286 = 0.07f;
let _e1013 = fnThere_f((&param_285), (&param_286));
a_3 = _e1013;
if _e979 {
phi_6487_ = 1.5f;
} else {
phi_6487_ = select(1.1f, 0.8f, (_e974 == 1i));
}
let _e1017 = phi_6487_;
let _e1019 = a_3[1u];
let _e1023 = given.uPhrase;
let _e1033 = c_15[1u];
c_15[1u] = (_e1033 + (0.008f * sin(((_e779 * 0.23f) + (_e978 * 2f)))));
let _e1035 = (*P_3);
let _e1036 = c_15;
let _e1039 = at3_[2u];
q_12 = ((_e1035 - _e1036) / vec2(_e1039));
let _e1043 = q_12[0u];
q_12[0u] = (_e1043 / (_e1017 * ((1f + (0.6f * _e1019)) + (0.2f * _e1023))));
let _e1048 = q_12;
param_287 = _e1048;
param_288 = ((_e779 * 0.31f) + (_e978 * 2.1f));
let _e1049 = fnBird_f((&param_287), (&param_288));
b_3 = _e1049;
param_289 = (_e978 + 3f);
let _e1051 = hash11_f((&param_289));
let _e1054 = fnGain;
let _e1057 = a_3[0u];
let _e1062 = fnNow;
param_290 = 3i;
param_291 = _e913;
param_292 = 0.5f;
let _e1070 = fnInk_f((&param_290), (&param_291), (&param_292));
let _e1071 = a_3[0u];
let _e1077 = mix(_e911, _e1070, vec3((0.4f + (0.4f * clamp((_e1071 + _e1023), 0f, 1f)))));
let _e1079 = ((clamp(((((0.6f + (0.2f * _e1051)) + ((0.4f * _e1054) * ((0.6f * _e1057) + _e1023))) + (0.2f * _e1062)) * select(1f, 0.6f, (_e974 == 2i))), 0f, 1f) - _e917) * (1f - _e695));
let _e1082 = b_3[1u];
let _e1084 = b_3[0u];
let _e1092 = q_12[1u];
let _e1097 = b_3[0u];
local_17 = mix(mix(_e972, mix(_e1077, vec3<f32>(0.75f, 0.75f, 0.75f), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((((_e1082 * (1f - _e1084)) * _e1079) * 0.75f))), (_e1077 * (0.9f + (0.35f * clamp(_e1092, 0f, 1f)))), vec3((_e1097 * _e1079)));
continue;
} else {
break;
}
continuing {
let _e1509 = local_17;
phi_6458_ = _e1509;
phi_6453_ = (_e974 + 1i);
}
}
let _e1515 = local_18;
phi_6457_ = _e1515;
phi_6454_ = 0i;
loop {
let _e1103 = phi_6457_;
let _e1105 = phi_6454_;
local_20 = _e1103;
if (_e1105 < select(2i, 6i, (_e692 < 0f))) {
let _e1109 = (_e1105 == 0i);
c_16 = select(vec2<f32>(-0.81f, 0.05f), vec2<f32>(0.46f, 0.13f), vec2(_e1109));
let _e1112 = f32(_e1105);
param_293 = (_e1112 + 2f);
let _e1114 = hash11_f((&param_293));
let _e1115 = (_e1105 > 1i);
if _e1115 {
c_16 = vec2<f32>((-0.72f + (0.29f * (_e1112 - 2f))), (0.31f - (0.2f * _e1114)));
}
if _e1109 {
phi_6461_ = 1f;
} else {
phi_6461_ = select(0f, 0.5f, (_e1105 == 1i));
}
let _e1126 = phi_6461_;
let _e1129 = c_16[1u];
c_16[1u] = (_e1129 + ((_e695 * 0.14f) * _e1126));
let _e1131 = c_16;
param_294 = (_e1131 + vec2<f32>(0.12f, -0.05f));
param_295 = 0.12f;
let _e1133 = fnThere_f((&param_294), (&param_295));
a_4 = _e1133;
let _e1136 = a_4[1u];
phi_6471_ = select(0.08f, 0.13f, _e1109);
phi_6468_ = (select(0.16f, 0.36f, _e1109) * (1f + (0.7f * _e1136)));
if _e1115 {
let _e1143 = sqrt(_e695);
phi_6471_ = ((0.1f + (0.08f * _e1114)) * _e1143);
phi_6468_ = ((0.2f + (0.16f * _e1114)) * _e1143);
}
let _e1149 = phi_6471_;
let _e1151 = phi_6468_;
let _e1152 = fnGain;
let _e1155 = a_4[0u];
let _e1158 = given.uPad;
let _e1162 = fnNow;
let _e1170 = (((clamp(((0.62f + ((0.4f * _e1152) * ((0.6f * _e1155) + _e1158))) + (0.15f * _e1162)), 0f, 1f) * select(0.65f, 1f, _e1109)) - _e917) * (1f - _e693));
phi_6479_ = _e1170;
if _e1115 {
param_296 = 0f;
param_297 = 0.3f;
param_298 = _e695;
let _e1173 = fnS_f((&param_296), (&param_297), (&param_298));
phi_6479_ = (min((_e1170 + 0.3f), 0.95f) * _e1173);
}
let _e1176 = phi_6479_;
param_299 = 1i;
param_300 = _e912;
param_301 = 0.62f;
let _e1177 = fnInk_f((&param_299), (&param_300), (&param_301));
phi_6477_ = _e1177;
if _e1115 {
let _e1181 = given.uKind[(_e1105 - 2i)];
let _e1184 = given.uOwn[0i];
phi_6477_ = mix(_e1177, (_e1181 * (0.75f + (0.2f * _e1184))), vec3((0.8f * _e695)));
}
let _e1192 = phi_6477_;
let _e1193 = (*P_3);
let _e1194 = c_16;
d = (_e1193 - _e1194);
let _e1197 = d[1u];
let _e1202 = d[0u];
d[0u] = (_e1202 - (0.02f * sin((_e1197 * 5f))));
let _e1206 = d;
param_302 = _e1206;
param_303 = _e1151;
param_304 = _e1149;
param_305 = ((_e779 * 0.35f) + _e1112);
let _e1207 = fnCloth_f((&param_302), (&param_303), (&param_304), (&param_305));
q_13 = _e1207;
let _e1209 = q_13[1u];
let _e1212 = q_13[1u];
let _e1214 = q_13[1u];
let _e1216 = q_13[1u];
let _e1220 = q_13[2u];
let _e1225 = q_13[0u];
let _e1231 = d[0u];
let _e1235 = d[1u];
if _e1115 {
phi_6480_ = (0.05f * _e1114);
} else {
phi_6480_ = (0.12f * _e1112);
}
let _e1240 = phi_6480_;
let _e1242 = (*P_3)[1u];
param_306 = max((abs((_e1231 - 0.006f)) - 0.0035f), max((_e1235 - 0.03f), ((-0.345f + _e1240) - _e1242)));
let _e1246 = fnEdge_f((&param_306));
local_19 = mix(mix(_e1103, (_e1192 * (((1.02f + (0.26f * _e1209)) + (((0.16f * _e1212) * _e1214) * _e1216)) - (0.2f * _e1220))), vec3(((_e1225 * _e1176) * 0.9f))), (_e911 * 0.8f), vec3((_e1246 * _e1176)));
continue;
} else {
break;
}
continuing {
let _e1517 = local_19;
phi_6457_ = _e1517;
phi_6454_ = (_e1105 + 1i);
}
}
let _e1527 = local_20;
phi_6456_ = _e1527;
phi_6455_ = 0i;
loop {
let _e1252 = phi_6456_;
let _e1254 = phi_6455_;
local_14 = _e1252;
if (_e1254 < 7i) {
let _e1256 = f32(_e1254);
param_307 = (_e1256 + 31f);
let _e1258 = hash11_f((&param_307));
param_308 = (_e1256 + 47f);
let _e1260 = hash11_f((&param_308));
let _e1262 = table_0[_e1254];
at3_1 = _e1262;
c_17 = _e1262.xy;
let _e1265 = c_17[0u];
let _e1267 = c_17[1u];
param_309 = vec2<f32>(_e1265, (_e1267 - 0.1f));
let _e1270 = fnOne_f((&param_309));
let _e1272 = at3_1[2u];
let _e1274 = given.uTexture;
let _e1288 = c_17[1u];
c_17[1u] = (_e1288 + (0.01f * sin(((_e779 * 0.19f) + (_e1256 * 1.7f)))));
let _e1290 = (*P_3);
let _e1291 = c_17;
q_14 = ((_e1290 - _e1291) / vec2((_e1272 * (1f + (0.3f * _e1274)))));
let _e1296 = q_14[0u];
q_14[0u] = (_e1296 / ((0.9f + (0.9f * _e1260)) * (1f + (0.6f * _e1270))));
let _e1300 = q_14[0u];
let _e1303 = q_14[1u];
q_14[1u] = (_e1303 + (((_e1258 - 0.5f) * 0.7f) * _e1300));
let _e1308 = q_14;
param_310 = _e1308;
param_311 = ((_e779 * 0.27f) + (_e1256 * 2.4f));
let _e1309 = fnLeaf_f((&param_310), (&param_311));
l = _e1309;
let _e1312 = fnGain;
let _e1318 = fnNow;
param_312 = 2i;
param_313 = select(_e911, _e912, vec3(((_e1254 - (i32(floor((f32(_e1254) / f32(2i)))) * 2i)) == 0i)));
param_314 = 0.6f;
let _e1334 = fnInk_f((&param_312), (&param_313), (&param_314));
let _e1336 = l[1u];
let _e1340 = l[0u];
local_21 = mix(_e1252, (_e1334 * (0.5f + _e1336)), vec3((((_e1340 * clamp((clamp(((select(0.12f, 0.62f, (_e1254 < 3i)) + ((0.8f * _e1312) * ((0.3f * _e1270) + _e1274))) + (0.2f * _e1318)), 0f, 1f) - (0.5f * _e917)), 0f, 1f)) * 0.92f) * (1f - _e695))));
continue;
} else {
break;
}
continuing {
let _e1529 = local_21;
phi_6456_ = _e1529;
phi_6455_ = (_e1254 + 1i);
}
}
c_18 = vec2<f32>(-0.24f, -0.145f);
let _e1350 = c_18[0u];
param_315 = vec2<f32>(_e1350, -0.25f);
param_316 = 0.16f;
let _e1352 = fnThere_f((&param_315), (&param_316));
a_5 = _e1352;
let _e1354 = a_5[1u];
let _e1358 = given.uDrone;
let _e1362 = (*P_3);
q_15 = ((_e1362 - vec2<f32>(-0.24f, -0.145f)) * vec2<f32>(5.4054055f, 5.4054055f));
let _e1366 = q_15[0u];
q_15[0u] = (_e1366 / (1.55f * ((1f + (0.22f * _e1354)) + (0.08f * _e1358))));
let _e1368 = q_15[0u];
let _e1373 = q_15[0u];
q_15[0u] = (_e1373 + (0.1f * sin(((_e1368 * 2.1f) + 0.7f))));
let _e1375 = (*P_3)[1u];
let _e1377 = c_18[1u];
let _e1378 = (_e1375 - _e1377);
param_317 = ((_e1378 + 0.197f) * 71.428566f);
let _e1382 = fnBell_f((&param_317));
let _e1383 = q_15[0u];
param_318 = (_e1383 * 1.3333334f);
let _e1385 = fnBell_f((&param_318));
let _e1386 = q_15[0u];
param_319 = ((_e1386 - 1.2f) * 2.5f);
let _e1389 = fnBell_f((&param_319));
let _e1393 = fnGain;
let _e1396 = a_5[0u];
let _e1407 = ((clamp((0.74f + ((0.4f * _e1393) * ((0.5f * _e1396) + (0.8f * _e1358)))), 0f, 1f) - _e917) * ((1f - _e693) * (1f - _e695)));
let _e1412 = local_14;
param_320 = 0i;
param_321 = _e913;
param_322 = 0.4f;
let _e1415 = fnInk_f((&param_320), (&param_321), (&param_322));
let _e1417 = q_15;
let _e1418 = length(_e1417);
param_323 = ((_e1418 - 0.972f) * 83.333336f);
let _e1421 = fnBell_f((&param_323));
let _e1423 = q_15[1u];
let _e1428 = q_15[1u];
let _e1438 = q_15;
param_324 = _e1438;
param_325 = (_e779 * 0.12f);
let _e1439 = fnCycle_f((&param_324), (&param_325));
let _e1443 = fnDx;
let _e1445 = W[1u];
let _e1454 = given.uHits;
param_326 = 4i;
param_327 = _e912;
param_328 = 0.6f;
let _e1459 = fnInk_f((&param_326), (&param_327), (&param_328));
param_329 = (abs(_e1443) - ((0.011f * clamp((1f - pow((abs((_e1445 - 0.02f)) * 2.9411764f), 1.6f)), 0f, 1f)) * (0.5f + (0.5f * _e1454))));
let _e1460 = fnEdge_f((&param_329));
let _e1461 = W[1u];
let _e1466 = fnHit;
let _e1470 = fnHit;
let _e1472 = fnDx;
param_330 = (_e1472 * 20f);
let _e1474 = fnBell_f((&param_330));
let _e1482 = W[0u];
param_331 = vec2<f32>((_e1482 * 260f), 1f);
let _e1485 = noise_f((&param_331));
let _e1491 = given.uCue;
let _e1493 = W[0u];
param_332 = (_e1493 * 3.125f);
let _e1495 = fnBell_f((&param_332));
return ((mix(mix(mix((_e1412 * (1f - ((0.42f * (_e1382 * (_e1385 + (0.6f * _e1389)))) * _e1407))), ((mix((_e911 * 0.75f), _e1415, vec3<f32>(0.55f, 0.55f, 0.55f)) * (1f + (0.25f * _e1428))) + vec3(((0.2f * (_e1421 * clamp(((_e1423 * 0.8f) + 0.5f), 0f, 1f))) * step(_e1418, 1f)))), vec3((_e1439 * _e1407))), _e1459, vec3(((_e1460 * step(abs((_e1461 - 0.02f)), 0.34f)) * _e1466))), _e912, vec3(((0.16f * _e1470) * _e1474))) * ((1f + (0.04f * ((_e716 + _e722) - 1f))) + (0.04f * (_e1485 - 0.5f)))) * (1f - ((0.16f * _e1491) * _e1495)));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_333: vec2<f32>;
var param_334: vec2<f32>;
let _e497 = (*p_4);
param_333 = _e497;
let _e498 = hash21_f((&param_333));
let _e499 = (*p_4);
param_334 = ((_e499 + vec2(_e498)) + vec2<f32>(17.3f, 17.3f));
let _e503 = hash21_f((&param_334));
return vec2<f32>(_e498, _e503);
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var P_4: vec2<f32>;
var param_335: f32;
var was: vec2<f32>;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var T: vec2<f32>;
var grid: vec2<f32>;
var odd: vec2<f32>;
var param_339: vec2<f32>;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: vec2<f32>;
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: vec3<f32>;
var param_357: vec2<f32>;
var param_358: vec3<f32>;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: vec2<f32>;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: vec2<f32>;
var param_370: vec3<f32>;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: vec3<f32>;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var phi_6583_: f32;
var phi_6567_: f32;
var phi_6557_: f32;
var phi_6539_: f32;
var phi_6538_: f32;
var phi_6537_: i32;
var phi_6594_: f32;
var phi_6593_: f32;
var phi_6591_: i32;
var phi_6604_: f32;
var phi_6603_: f32;
var local_22: f32;
var local_23: f32;
var phi_6545_: f32;
var phi_6540_: vec3<f32>;
var phi_6541_: vec3<f32>;
var phi_6550_: vec3<f32>;
var phi_6546_: f32;
var phi_6547_: f32;
var phi_6571_: vec3<f32>;
var phi_6572_: vec3<f32>;
var phi_6587_: vec3<f32>;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
let _e565 = given.uRes[0u];
let _e568 = given.uRes[1u];
let _e572 = given.uCue;
fnPx = (1f / _e568);
let _e578 = (*p_5)[0u];
let _e582 = (*p_5)[1u];
P_4 = vec2<f32>(((_e578 / clamp((_e565 / _e568), 0.9f, 2.4f)) * 1.78f), _e582);
let _e585 = P_4[0u];
let _e588 = given.uTime;
let _e593 = P_4[0u];
let _e600 = P_4[0u];
P_4[0u] = (_e600 + ((0.022f * sin(((_e585 * 2.6f) + (_e588 * 0.13f)))) + (0.012f * sin(((_e593 * 6.1f) - (_e588 * 0.17f))))));
let _e603 = P_4[0u];
param_335 = (_e603 * 2f);
let _e605 = fnBell_f((&param_335));
let _e608 = P_4[0u];
P_4[0u] = (_e608 * (1f - ((0.16f * ((4f * _e572) * (1f - _e572))) * _e605)));
let _e612 = given.uOwn[1i];
let _e616 = given.uOwn[6i];
let _e617 = abs(_e616);
fnOdd = (abs(_e612) + _e617);
fnQuiet = (1f - (0.9f * _e617));
let _e623 = given.uOwn[4i];
if (_e623 < 0f) {
let _e625 = P_4[0u];
let _e631 = P_4[0u];
let _e639 = (*p_5)[1u];
(*p_5)[1u] = (_e639 + (_e623 * ((0.05f * sin(((_e625 * 4.2f) + (_e588 * 0.11f)))) + (0.02f * sin(((_e631 * 9.5f) - (_e588 * 0.16f)))))));
let _e642 = (*p_5)[1u];
let _e648 = P_4[0u];
P_4[0u] = (_e648 - ((_e623 * 0.07f) * sin(((_e642 * 9f) - (_e588 * 0.12f)))));
let _e650 = (*p_5)[1u];
P_4[1u] = _e650;
}
let _e652 = (*p_5);
was = _e652;
let _e653 = (_e623 > 0f);
phi_6583_ = 9f;
phi_6567_ = 0f;
phi_6557_ = 1f;
if _e653 {
let _e654 = (*p_5)[1u];
let _e656 = min((_e654 * 2.5641026f), 1f);
let _e657 = (_e656 - 0.1f);
param_336 = 0.5f;
param_337 = 0.95f;
param_338 = _e656;
let _e665 = fnS_f((&param_336), (&param_337), (&param_338));
let _e669 = given.uVar;
let _e673 = (mix(0.5f, ((0.3f + (0.3f * sqrt(clamp((1f - ((_e657 * _e657) * 0.8f)), 0f, 1f)))) - (0.05f * _e665)), _e669) + (2.6f * (1f - _e623)));
let _e674 = (*p_5)[0u];
let _e675 = (_e674 / _e673);
let _e679 = sqrt(max((1f - (_e675 * _e675)), 0f));
let _e683 = (*p_5)[1u];
(*p_5)[1u] = (_e683 + ((_e623 * 0.06f) * (_e679 - 0.85f)));
let _e685 = P_4[0u];
let _e699 = (*p_5)[1u];
P_4 = vec2<f32>(mix(_e685, (((asin(clamp(_e675, -1f, 1f)) * mix(_e673, 0.6f, _e623)) * 1.05f) + ((_e623 * 0.14f) * sin((_e588 * 0.05f)))), min((_e623 * 6f), 1f)), _e699);
phi_6583_ = _e673;
phi_6567_ = _e675;
phi_6557_ = _e679;
}
let _e702 = phi_6583_;
let _e704 = phi_6567_;
let _e706 = phi_6557_;
let _e707 = P_4;
T = _e707;
grid = vec2<f32>(0f, 0f);
odd = vec2<f32>(0f, 0f);
let _e708 = (_e616 > 0f);
phi_6545_ = 1f;
if _e708 {
let _e709 = P_4;
let _e710 = (_e709 * 62f);
phi_6539_ = 9f;
phi_6538_ = 9f;
phi_6537_ = -1i;
loop {
let _e713 = phi_6539_;
let _e715 = phi_6538_;
let _e717 = phi_6537_;
local_22 = _e715;
local_23 = _e713;
if (_e717 <= 1i) {
phi_6594_ = _e715;
phi_6593_ = _e713;
phi_6591_ = -1i;
loop {
let _e720 = phi_6594_;
let _e722 = phi_6593_;
let _e724 = phi_6591_;
local_24 = _e722;
local_25 = _e720;
if (_e724 <= 1i) {
let _e729 = (floor(_e710) + vec2<f32>(f32(_e724), f32(_e717)));
param_339 = _e729;
let _e730 = hash22_f((&param_339));
let _e734 = ((_e729 + vec2<f32>(0.5f, 0.5f)) + ((_e730 - vec2<f32>(0.5f, 0.5f)) * 0.5f));
let _e735 = (_e734 - _e710);
let _e736 = dot(_e735, _e735);
if (_e736 < _e722) {
grid = _e734;
odd = _e730;
phi_6604_ = _e722;
phi_6603_ = _e736;
} else {
phi_6604_ = min(_e720, _e736);
phi_6603_ = _e722;
}
let _e740 = phi_6604_;
let _e742 = phi_6603_;
local_26 = _e740;
local_27 = _e742;
continue;
} else {
break;
}
continuing {
let _e1075 = local_26;
phi_6594_ = _e1075;
let _e1078 = local_27;
phi_6593_ = _e1078;
phi_6591_ = (_e724 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1068 = local_24;
phi_6539_ = _e1068;
let _e1071 = local_25;
phi_6538_ = _e1071;
phi_6537_ = (_e717 + 1i);
}
}
let _e746 = local_22;
let _e749 = local_23;
let _e752 = P_4;
let _e753 = grid;
P_4 = mix(_e752, (_e753 * vec2<f32>(0.016129032f, 0.016129032f)), vec2(_e616));
phi_6545_ = (sqrt(_e746) - sqrt(_e749));
}
let _e758 = phi_6545_;
let _e759 = (_e616 < 0f);
if _e759 {
let _e760 = P_4;
let _e761 = (_e760 * vec2<f32>(95f, 130f));
let _e762 = floor(_e761);
grid = _e762;
odd = ((_e761 - _e762) - vec2<f32>(0.5f, 0.5f));
P_4 = mix(_e760, ((_e762 + vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.010526316f, 0.0076923077f)), vec2(-(_e616)));
}
let _e770 = P_4[0u];
let _e772 = given.uLoop;
fnDx = (_e770 - ((_e772 - 0.5f) * 1.78f));
param_340 = 0f;
param_341 = 0.04f;
param_342 = _e772;
let _e776 = fnS_f((&param_340), (&param_341), (&param_342));
param_343 = 1f;
param_344 = 0.96f;
param_345 = _e772;
let _e777 = fnS_f((&param_343), (&param_344), (&param_345));
let _e778 = (_e776 * _e777);
let _e779 = fnDx;
param_346 = (_e779 * 10f);
let _e781 = fnBell_f((&param_346));
fnNow = (_e781 * _e778);
let _e784 = given.uHits;
param_347 = 0f;
param_348 = 0.01f;
param_349 = _e772;
let _e787 = fnS_f((&param_347), (&param_348), (&param_349));
param_350 = 1f;
param_351 = 0.99f;
param_352 = _e772;
let _e789 = fnS_f((&param_350), (&param_351), (&param_352));
fnHit = (clamp((_e784 * 1.4f), 0f, 1f) * (0.3f + ((0.7f * _e787) * _e789)));
let _e794 = given.uEnergy;
fnGain = (0.7f + (0.6f * _e794));
let _e797 = (*p_5)[1u];
let _e799 = given.uVar;
let _e800 = P_4[0u];
let _e805 = P_4[0u];
param_353 = vec2<f32>((_e805 * 9f), 2f);
let _e808 = noise_f((&param_353));
let _e813 = (_e797 + (_e799 * ((0.004f * sin((_e800 * 3.5298793f))) + (0.003f * (_e808 - 0.5f)))));
let _e814 = mix(0.395f, 0.4f, _e799);
let _e815 = mix(-0.365f, -0.4f, _e799);
if (_e799 < 0.5f) {
let _e817 = P_4;
param_354 = _e817;
let _e818 = fnPassing_f((&param_354));
phi_6540_ = _e818;
} else {
let _e819 = P_4;
param_355 = _e819;
let _e820 = fnPot_f((&param_355));
phi_6540_ = _e820;
}
let _e822 = phi_6540_;
let _e825 = given.uOwn[7i];
phi_6541_ = _e822;
if (_e825 < 0f) {
param_356 = _e822;
let _e827 = P_4;
param_357 = _e827;
let _e828 = fnRain_f((&param_356), (&param_357));
phi_6541_ = _e828;
}
let _e830 = phi_6541_;
phi_6550_ = _e830;
if _e708 {
param_358 = vec3<f32>(0.8f, 0.77f, 0.72f);
let _e831 = fnBase_f((&param_358));
let _e834 = odd[0u];
param_359 = 0.04f;
param_360 = 0.2f;
param_361 = _e758;
let _e838 = fnS_f((&param_359), (&param_360), (&param_361));
phi_6550_ = mix(_e830, mix((_e831 * 0.75f), (_e830 * (0.92f + (0.16f * _e834))), vec3(_e838)), vec3(_e616));
}
let _e844 = phi_6550_;
phi_6571_ = _e844;
if _e759 {
let _e846 = grid[0u];
let _e848 = grid[1u];
let _e849 = (_e846 + _e848);
let _e853 = (_e849 - (floor((_e849 / 2f)) * 2f));
let _e854 = (_e853 > 0.5f);
if _e854 {
let _e856 = odd[1u];
phi_6546_ = _e856;
} else {
let _e858 = odd[0u];
phi_6546_ = _e858;
}
let _e860 = phi_6546_;
if _e854 {
let _e862 = odd[0u];
phi_6547_ = _e862;
} else {
let _e864 = odd[1u];
phi_6547_ = _e864;
}
let _e866 = phi_6547_;
let _e877 = grid;
param_362 = _e877;
let _e878 = hash21_f((&param_362));
phi_6571_ = (_e844 * (1f + (_e616 * (((0.32f - ((cos((_e860 * 3.1415927f)) * cos((_e866 * 2.5132742f))) * 0.42f)) - (0.1f * _e853)) + (0.12f * _e878)))));
}
let _e885 = phi_6571_;
let _e886 = max(_e623, 0f);
param_363 = 0f;
param_364 = 1f;
param_365 = ((0.5f + (0.45f * _e706)) - (0.42f * _e704));
let _e891 = fnS_f((&param_363), (&param_364), (&param_365));
let _e898 = fnDx;
param_366 = 1.5f;
param_367 = 0.3f;
param_368 = (abs(_e898) * _e568);
let _e901 = fnS_f((&param_366), (&param_367), (&param_368));
let _e905 = P_4[0u];
let _e907 = (*p_5)[1u];
param_369 = vec2<f32>((_e905 * 30f), (_e907 * 40f));
let _e910 = noise_f((&param_369));
param_370 = (vec3<f32>(0.952f, 0.946f, 0.928f) * (1f + (0.02f * (_e910 - 0.5f))));
let _e915 = fnBase_f((&param_370));
let _e917 = (_e886 * max(_e825, 0f));
let _e920 = (_e915 * (1f - (0.94f * _e917)));
let _e924 = given.uLevel;
let _e931 = (((_e885 * (1f - ((_e886 * (1f - _e891)) * 0.85f))) * (1f - ((0.13f * _e778) * _e901))) * (1f + (((0.35f * _e917) * _e706) * ((0.5f + (0.7f * _e924)) + (0.8f * _e784)))));
phi_6572_ = _e920;
if _e653 {
let _e933 = (*p_5)[0u];
let _e936 = (*p_5)[1u];
let _e942 = max((length(vec2<f32>(((_e933 - 0.12f) * 1.6666666f), ((_e936 - _e815) * 20f))) - 0.7f), 0f);
phi_6572_ = (_e920 * (1f - ((0.5f * _e623) * exp((_e942 * -2.5f)))));
}
let _e950 = phi_6572_;
param_371 = _e623;
let _e952 = fnHide_f((&param_371));
let _e954 = (*p_5)[1u];
let _e960 = (*p_5)[1u];
let _e966 = T[0u];
let _e969 = ((_e966 * 35.955055f) + 0.5f);
let _e972 = abs((fract(_e969) - 0.5f));
let _e977 = (*p_5)[1u];
let _e978 = ((_e815 - mix(0.014f, 0.03f, _e799)) - _e977);
let _e979 = floor(_e969);
let _e985 = select(0.012f, 0.024f, ((_e979 - (floor((_e979 / 8f)) * 8f)) < 0.5f));
let _e987 = given.uKeys;
let _e989 = given.uMic;
let _e992 = fnNow;
let _e995 = fnPx;
param_372 = (0.0012f + _e995);
param_373 = 0.0004f;
param_374 = (_e972 * 0.0278125f);
let _e997 = fnS_f((&param_372), (&param_373), (&param_374));
let _e999 = fnPx;
param_375 = (_e985 + _e999);
param_376 = _e985;
param_377 = _e978;
let _e1001 = fnS_f((&param_375), (&param_376), (&param_377));
let _e1003 = fnPx;
param_378 = -(_e1003);
param_379 = 0f;
param_380 = _e978;
let _e1005 = fnS_f((&param_378), (&param_379), (&param_380));
param_381 = (_e623 * 3f);
let _e1008 = fnHide_f((&param_381));
let _e1011 = ((_e950 * (1f - ((((0.2f * _e799) * _e952) * exp((min((_e954 - _e815), 0f) * 50f))) * step(_e960, 0f)))) * (1f - (((((0.35f + ((0.5f * max(_e987, _e989)) * _e992)) * _e997) * _e1001) * _e1005) * _e1008)));
phi_6587_ = _e1011;
if _e653 {
let _e1012 = (*p_5)[1u];
let _e1015 = was[1u];
param_382 = vec3<f32>(1f, 1f, 1f);
let _e1022 = fnBase_f((&param_382));
let _e1027 = fnPx;
param_383 = -(_e1027);
let _e1029 = fnPx;
param_384 = _e1029;
param_385 = (_e1012 - _e814);
let _e1030 = fnS_f((&param_383), (&param_384), (&param_385));
let _e1031 = fnPx;
let _e1033 = fnPx;
param_386 = _e1033;
param_387 = -(_e1031);
param_388 = ((_e1015 - _e814) - ((_e623 * 0.06f) * (0.85f + _e706)));
let _e1034 = fnS_f((&param_386), (&param_387), (&param_388));
let _e1036 = fnPx;
param_389 = (-2f * _e1036);
param_390 = 0f;
param_391 = (_e702 - abs((_e702 * _e704)));
let _e1041 = fnS_f((&param_389), (&param_390), (&param_391));
phi_6587_ = mix(_e1011, ((_e931 * 0.3f) + ((_e1022 * 0.05f) * (1f + _e704))), vec3(((_e1030 * _e1034) * _e1041)));
}
let _e1046 = phi_6587_;
let _e1047 = fnPx;
let _e1052 = fnPx;
param_392 = _e1052;
param_393 = -(_e1047);
param_394 = max((_e813 - _e814), (_e815 - _e813));
let _e1053 = fnS_f((&param_392), (&param_393), (&param_394));
let _e1054 = fnPx;
param_395 = (-2f * _e1054);
param_396 = 0f;
param_397 = (_e702 - abs((_e702 * _e704)));
let _e1059 = fnS_f((&param_395), (&param_396), (&param_397));
return mix(_e1046, _e931, vec3((_e1053 * _e1059)));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_398: f32;
var phi_6605_: f32;
let _e498 = given.uStand[0u];
param_398 = _e498;
let _e499 = rot_f((&param_398));
let _e500 = (*p_6);
(*p_6) = (_e499 * _e500);
let _e504 = given.uBend[0u];
if (_e504 > 1.5f) {
let _e506 = (6.2831855f / _e504);
let _e507 = (*p_6);
let _e508 = length(_e507);
if (_e508 > 0.00001f) {
let _e511 = (*p_6)[1u];
let _e513 = (*p_6)[0u];
phi_6605_ = atan2(_e511, _e513);
} else {
phi_6605_ = 0f;
}
let _e516 = phi_6605_;
let _e523 = abs(((_e516 - (floor((_e516 / _e506)) * _e506)) - (3.1415927f / _e504)));
(*p_6) = (vec2<f32>(cos(_e523), sin(_e523)) * _e508);
}
let _e530 = given.uBend[1u];
let _e532 = (*p_6);
let _e533 = (*p_6);
let _e538 = (*p_6);
(*p_6) = (_e538 * max(0.2f, (1f + ((0.55f * _e530) * dot(_e532, _e533)))));
let _e542 = given.uBend[2u];
let _e545 = (*p_6)[1u];
let _e548 = given.uTime;
let _e552 = (*p_6)[1u];
let _e560 = (*p_6)[0u];
let _e565 = (*p_6)[0u];
let _e574 = (*p_6);
(*p_6) = (_e574 + (vec2<f32>((sin(((_e545 * 9f) + (_e548 * 0.53f))) + (0.6f * sin(((_e552 * 21f) - (_e548 * 0.71f))))), (sin(((_e560 * 8f) - (_e548 * 0.47f))) + (0.6f * sin(((_e565 * 19f) + (_e548 * 0.67f)))))) * (0.02f * _e542)));
let _e576 = (*p_6);
let _e579 = given.uStand[3u];
let _e583 = given.uStand;
return ((_e576 / vec2(_e579)) + _e583.yz);
}
fn main_1() {
var param_399: vec2<f32>;
var param_400: vec2<f32>;
var param_401: vec3<f32>;
var param_402: vec2<f32>;
var param_403: vec3<f32>;
var param_404: f32;
var param_405: vec3<f32>;
var param_406: vec2<f32>;
var phi_6439_: vec2<f32>;
var phi_6440_: vec3<f32>;
fnQuiet = 1f;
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
phi_6439_ = _e526;
if _e529 {
param_399 = _e526;
let _e530 = worldStand_f((&param_399));
phi_6439_ = _e530;
}
let _e532 = phi_6439_;
param_400 = _e532;
let _e533 = render_f((&param_400));
let _e534 = max(_e533, vec3<f32>(0f, 0f, 0f));
phi_6440_ = _e534;
if _e529 {
param_401 = _e534;
param_402 = _e521;
let _e535 = worldColour_f((&param_401), (&param_402));
phi_6440_ = _e535;
}
let _e537 = phi_6440_;
param_403 = _e537;
let _e539 = given.uHue;
param_404 = _e539;
let _e540 = hueShift_f((&param_403), (&param_404));
param_405 = _e540;
let _e541 = grade_f((&param_405));
let _e543 = given.uTime;
param_406 = (_e515 + vec2((fract(_e543) * 91.7f)));
let _e548 = hash21_f((&param_406));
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
