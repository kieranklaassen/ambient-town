const table_0: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(0.8f, 0.36f, 0.48f, 9f), vec4<f32>(0.55f, -0.68f, 0.48f, 11f), vec4<f32>(0.8f, 0.5f, -0.33f, 14f), vec4<f32>(-0.25f, 0.92f, 0.31f, 12f), vec4<f32>(-0.9f, -0.2f, 0.38f, 9f), vec4<f32>(-0.3f, -0.8f, -0.52f, 10f), vec4<f32>(-0.6f, 0.6f, -0.53f, 12f), vec4<f32>(0.35f, -0.1f, -0.93f, 13f));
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
var<private> hmPaper: vec3<f32>;
var<private> hmInk: vec3<f32>;
var<private> hmShade: f32;
var<private> hmNear: f32;
var<private> hmT: f32;
var<private> hmCov: f32;
var<private> hmPh: f32;
var<private> hmX: f32;
var<private> hmSide: f32;
var<private> hmLon: f32;
var<private> hmHang: f32;
var<private> hmNn: vec3<f32>;
var<private> hmP: vec3<f32>;
var<private> hmO: vec3<f32>;
var<private> hmD: vec3<f32>;
var<private> hmL: vec3<f32>;
var<private> hmKey: vec3<f32>;
var<private> hmFill: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e516 = (*p);
(*p) = fract((_e516 * vec2<f32>(105.354f, 406.228f)));
let _e519 = (*p);
let _e520 = (*p);
let _e523 = (*p);
(*p) = (_e523 + vec2(dot(_e519, (_e520 + vec2<f32>(47.04f, 47.04f)))));
let _e527 = (*p)[0u];
let _e529 = (*p)[1u];
return fract((_e527 * _e529));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e516 = (*c);
let _e524 = (*c)[2u];
let _e528 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e516.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e528)) * _e524);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e518 = (*c_1);
let _e523 = (*c_1);
let _e529 = (*c_1)[2u];
let _e531 = (*c_1)[1u];
let _e534 = mix(vec4<f32>(_e518.z, _e518.y, -1f, 0.6666667f), vec4<f32>(_e523.y, _e523.z, 0f, -0.33333334f), vec4(step(_e529, _e531)));
q = _e534;
let _e537 = (*c_1)[0u];
let _e542 = (*c_1)[0u];
let _e547 = q[0u];
let _e548 = (*c_1)[0u];
r = mix(vec4<f32>(_e534.x, _e534.y, _e534.w, _e537), vec4<f32>(_e542, _e534.y, _e534.z, _e534.x), vec4(step(_e547, _e548)));
let _e553 = r[0u];
let _e555 = r[3u];
let _e557 = r[1u];
let _e559 = (_e553 - min(_e555, _e557));
let _e561 = r[2u];
let _e562 = r[3u];
let _e563 = r[1u];
let _e570 = r[0u];
let _e573 = r[0u];
return vec3<f32>(abs((_e561 + ((_e562 - _e563) / ((6f * _e559) + 0.000001f)))), (_e559 / (_e570 + 0.000001f)), _e573);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6165_: bool;
let _e520 = given.uCalm;
let _e521 = (_e520 <= 0f);
phi_6165_ = _e521;
if _e521 {
let _e523 = given.uPull;
phi_6165_ = (_e523 <= 0f);
}
let _e526 = phi_6165_;
if _e526 {
let _e527 = (*c_2);
return _e527;
}
let _e528 = (*c_2);
param = _e528;
let _e529 = gradeToHsv_f((&param));
h = _e529;
let _e531 = given.uArcMid;
let _e533 = given.uArcWide;
let _e535 = h[0u];
let _e543 = h[1u];
let _e546 = h[2u];
param_1 = vec3<f32>(fract((_e531 + (_e533 * sin((6.2831855f * (_e535 - 0.32f)))))), (_e543 * 0.9f), _e546);
let _e548 = gradeToRgb_f((&param_1));
let _e549 = (*c_2);
let _e551 = given.uPull;
(*c_2) = mix(_e549, _e548, vec3(_e551));
let _e554 = (*c_2);
let _e556 = (*c_2);
(*c_2) = mix(_e556, vec3(dot(_e554, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e520));
let _e560 = min(_e520, 0.5f);
let _e561 = (*c_2);
return ((_e561 * (1f - (0.2f * _e560))) + vec3((0.024f * _e560)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e517 = (*turn);
let _e518 = (_e517 * 6.2831855f);
let _e519 = cos(_e518);
let _e520 = (*c_3);
let _e522 = (*c_3);
let _e527 = (*c_3);
return (((_e520 * _e519) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e522) * sin(_e518))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e527)) * (1f - _e519)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e516 = (*c_4);
return dot(_e516, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6607_: f32;
var phi_6608_: vec3<f32>;
var phi_6609_: f32;
let _e520 = (*c_5);
let _e524 = given.uTouch[0u];
(*c_5) = (min(_e520, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e524)));
let _e528 = (*c_5);
let _e531 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e528, vec3((1f + (select(1.1f, 0.7f, (_e531 < 0f)) * _e531)))), vec3<f32>(0f, 0f, 0f));
let _e539 = (*c_5);
param_2 = _e539;
let _e540 = worldLight_f((&param_2));
let _e543 = given.uTouch[3u];
phi_6607_ = _e540;
if (_e543 > 0f) {
let _e545 = (*c_5);
(*c_5) = max((_e545 + vec3((_e543 * (1f - (2f * min(_e540, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e553 = (*c_5);
param_3 = _e553;
let _e554 = worldLight_f((&param_3));
phi_6607_ = _e554;
}
let _e556 = phi_6607_;
let _e558 = given.uToned;
if (_e558 > 0f) {
let _e560 = clamp(_e556, 0f, 1f);
if (_e560 < 0.5f) {
let _e564 = given.uTones[0i];
let _e567 = given.uTones[1i];
phi_6608_ = mix(_e564, _e567, vec3(smoothstep(0f, 0.5f, _e560)));
} else {
let _e573 = given.uTones[1i];
let _e576 = given.uTones[2i];
phi_6608_ = mix(_e573, _e576, vec3(smoothstep(0.5f, 1f, _e560)));
}
let _e581 = phi_6608_;
let _e582 = (*c_5);
(*c_5) = mix(_e582, _e581, vec3(_e558));
}
let _e585 = (*c_5);
param_4 = _e585;
let _e586 = worldLight_f((&param_4));
let _e588 = (*c_5);
let _e591 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e586), _e588, vec3((1f + (select(1.2f, 1f, (_e591 < 0f)) * _e591)))), vec3<f32>(0f, 0f, 0f));
let _e601 = given.uMist[3u];
if (_e601 > 0f) {
let _e604 = (*p_1)[1u];
let _e606 = clamp((0.5f + _e604), 0f, 1f);
let _e608 = given.uMistFrom;
if (_e608 < 0f) {
phi_6609_ = mix(1f, (1f - _e606), -(_e608));
} else {
phi_6609_ = mix(1f, _e606, _e608);
}
let _e615 = phi_6609_;
let _e616 = (*c_5);
let _e618 = given.uMist;
(*c_5) = mix(_e616, _e618.xyz, vec3(clamp((_e601 * mix(1f, (1.4f * _e615), abs(_e608))), 0f, 1f)));
}
let _e627 = (*c_5);
let _e629 = given.uEdge;
let _e630 = (*p_1);
return (_e627 * (1f - (_e629 * smoothstep(0.3f, 1.05f, length((_e630 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hmRich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e517 = (*c_6);
let _e520 = (*c_6);
let _e521 = (*k);
return clamp(mix(vec3(dot(_e517, vec3<f32>(0.3f, 0.59f, 0.11f))), _e520, vec3(_e521)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn hmLn_f(d: ptr<function, f32>, w: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e518 = (*w);
let _e520 = (*e);
let _e523 = (*w);
let _e524 = (*e);
let _e527 = (*d);
let _e530 = (*e);
return (min(1f, ((2f * _e518) / _e520)) * clamp((((max(_e523, (0.5f * _e524)) - abs(_e527)) / _e530) + 0.5f), 0f, 1f));
}
fn hmNet_f(lat: ptr<function, f32>, lon: ptr<function, f32>, cl: ptr<function, f32>, w_1: ptr<function, f32>, e_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e526 = (*lat);
param_5 = ((fract(((_e526 * 5.729578f) + 0.5f)) - 0.5f) * 0.17453292f);
let _e532 = (*w_1);
param_6 = _e532;
let _e533 = (*e_1);
param_7 = _e533;
let _e534 = hmLn_f((&param_5), (&param_6), (&param_7));
let _e535 = (*lon);
let _e541 = (*cl);
param_8 = (((fract(((_e535 * 5.729578f) + 0.5f)) - 0.5f) * 0.17453292f) * _e541);
let _e543 = (*w_1);
param_9 = _e543;
let _e544 = (*e_1);
param_10 = _e544;
let _e545 = hmLn_f((&param_8), (&param_9), (&param_10));
let _e546 = (*cl);
return max(_e534, (_e545 * step(0.12f, _e546)));
}
fn hmIn_f(d_1: ptr<function, f32>, e_2: ptr<function, f32>) -> f32 {
let _e517 = (*d_1);
let _e518 = (*e_2);
return clamp(((_e517 / _e518) + 0.5f), 0f, 1f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e516 = (*n);
return fract((sin((_e516 * 127.1f)) * 43758.547f));
}
fn hmMarble_f(lon_1: ptr<function, f32>, lat_1: ptr<function, f32>, n1_: ptr<function, f32>, n2_: ptr<function, f32>, e_3: ptr<function, f32>, loud: ptr<function, f32>) -> vec3<f32> {
var param_11: f32;
var param_12: vec3<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var di: vec2<f32>;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var phi_6345_: f32;
var phi_6346_: f32;
var phi_6347_: f32;
var phi_6348_: f32;
var phi_6349_: vec3<f32>;
let _e532 = (*lon_1);
let _e535 = (_e532 * 4.7746477f);
let _e539 = (abs((fract(_e535) - 0.5f)) * 2f);
let _e540 = (*lat_1);
let _e542 = (*n1_);
let _e545 = (*n2_);
let _e549 = given.uTexture;
let _e554 = floor(_e535);
let _e564 = given.uTime;
let _e566 = (*lon_1);
let _e571 = (((((_e540 * 10f) + (3f * _e542)) + (1.1f * _e545)) + ((((1.3f + (0.5f * _e549)) * _e539) * _e539) * select(0.55f, 1f, ((_e554 - (floor((_e554 / 2f)) * 2f)) < 0.5f)))) + (0.06f * sin(((_e564 * 0.2f) + (_e566 * 3f)))));
let _e572 = floor(_e571);
param_11 = ((_e572 - (floor((_e572 / 61f)) * 61f)) + 2f);
let _e579 = hash11_f((&param_11));
let _e583 = (_e572 - (floor((_e572 / 6f)) * 6f));
if (_e583 < 0.5f) {
let _e586 = given.uDrone;
phi_6348_ = _e586;
} else {
if (_e583 < 1.5f) {
let _e589 = given.uPad;
phi_6347_ = _e589;
} else {
if (_e583 < 2.5f) {
phi_6346_ = _e549;
} else {
if (_e583 < 3.5f) {
let _e593 = given.uPhrase;
phi_6345_ = _e593;
} else {
let _e595 = given.uHits;
phi_6345_ = _e595;
}
let _e597 = phi_6345_;
phi_6346_ = _e597;
}
let _e599 = phi_6346_;
phi_6347_ = _e599;
}
let _e601 = phi_6347_;
phi_6348_ = _e601;
}
let _e603 = phi_6348_;
if (_e583 > 4.5f) {
let _e607 = hmPaper;
phi_6349_ = (_e607 * 1.04f);
} else {
let _e612 = given.uKind[i32(_e583)];
param_12 = _e612;
param_13 = 1.15f;
let _e613 = hmRich_f((&param_12), (&param_13));
let _e614 = hmPaper;
let _e620 = (*loud);
phi_6349_ = ((_e613 * mix((_e614 * 0.9f), vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f))) * ((0.8f + (0.35f * _e603)) + (0.25f * _e620)));
}
let _e625 = phi_6349_;
let _e626 = hmInk;
let _e628 = hmPaper;
let _e633 = (fract(_e571) - 0.5f);
let _e636 = (*e_3);
param_14 = ((((0.5f + (0.45f * _e579)) * 0.5f) + 0.04f) - abs(_e633));
param_15 = (0.05f + (10f * _e636));
let _e639 = hmIn_f((&param_14), (&param_15));
let _e643 = hmPaper;
let _e646 = (*n2_);
let _e651 = (*e_3);
param_16 = (0.1f - abs((_e633 - (0.12f * _e646))));
param_17 = (0.06f + (10f * _e651));
let _e654 = hmIn_f((&param_16), (&param_17));
let _e658 = (*lon_1);
let _e660 = (*lat_1);
let _e662 = vec2<f32>((_e658 * 9f), (_e660 * 9f));
di = floor(_e662);
let _e665 = di[0u];
let _e671 = di[1u];
param_18 = (vec2<f32>((_e665 - (floor((_e665 / 57f)) * 57f)), _e671) + vec2<f32>(5f, 5f));
let _e674 = hash21_f((&param_18));
let _e687 = hmPaper;
let _e694 = (*e_3);
param_19 = (((0.2f * step(0.72f, _e674)) * fract((_e674 * 91f))) - length((((fract(_e662) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(fract((_e674 * 31f)), fract((_e674 * 57f))) - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * vec2<f32>(0.8f, 1f))));
param_20 = (0.04f + (9f * _e694));
let _e697 = hmIn_f((&param_19), (&param_20));
return mix(mix(mix(((_e626 * 0.6f) + (_e628 * 0.06f)), _e625, vec3(_e639)), ((_e625 * 0.62f) + (_e643 * 0.3f)), vec3((0.8f * _e654))), _e687, vec3((0.85f * _e697)));
}
fn hmTie_f(p_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e518 = (*b);
let _e519 = (*a);
let _e520 = (_e518 - _e519);
let _e521 = (*p_2);
let _e522 = (*a);
let _e524 = (*p_2);
let _e525 = (*a);
return length(((_e521 - _e522) - (_e520 * clamp((dot((_e524 - _e525), _e520) / max(dot(_e520, _e520), 0.0001f)), 0.16f, 0.84f))));
}
fn hmDot_f(c_7: ptr<function, vec2<f32>>, n_1: ptr<function, f32>) -> vec3<f32> {
var param_21: vec2<f32>;
let _e519 = (*c_7)[0u];
let _e520 = (*n_1);
let _e526 = (*c_7)[1u];
param_21 = (vec2<f32>((_e519 - (floor((_e519 / _e520)) * _e520)), _e526) + vec2<f32>(17f, 17f));
let _e529 = hash21_f((&param_21));
let _e530 = (*c_7);
let _e539 = ((_e530 + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(fract((_e529 * 31f)), fract((_e529 * 73f))) - vec2<f32>(0.5f, 0.5f)) * 0.7f));
return vec3<f32>(_e539.x, _e539.y, fract((_e529 * 141f)));
}
fn hmSky_f(lon_2: ptr<function, f32>, lat_2: ptr<function, f32>, e_4: ptr<function, f32>) -> f32 {
var p_3: vec2<f32>;
var a_1: vec3<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var d_2: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: f32;
var g: vec3<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var phi_6340_: f32;
var phi_6339_: i32;
var phi_6341_: f32;
var phi_6344_: f32;
var local: f32;
var local_1: f32;
phi_6340_ = 0f;
phi_6339_ = 0i;
loop {
let _e546 = phi_6340_;
let _e548 = phi_6339_;
local = _e546;
if (_e548 < 2i) {
let _e550 = (_e548 == 0i);
let _e551 = select(11f, 3.6f, _e550);
let _e552 = (*lat_2);
let _e553 = (_e552 * _e551);
let _e554 = floor(_e553);
let _e561 = floor(((6.2831855f * _e551) * max(cos(((_e554 + 0.5f) / _e551)), 0.2f)));
let _e562 = (*e_4);
let _e563 = (_e562 * _e551);
let _e564 = (*lon_2);
let _e567 = vec2<f32>(((_e564 * 0.15915494f) * _e561), _e553);
p_3 = _e567;
let _e569 = p_3[0u];
let _e571 = vec2<f32>(floor(_e569), _e554);
param_22 = _e571;
param_23 = _e561;
let _e572 = hmDot_f((&param_22), (&param_23));
a_1 = _e572;
let _e573 = _e572.xy;
let _e574 = (_e567 - _e573);
d_2 = _e574;
let _e575 = length(_e574);
let _e578 = a_1[2u];
let _e579 = a_1[2u];
let _e584 = given.uTexture;
let _e587 = a_1[2u];
let _e592 = given.uBands[i32((_e587 * 15f))];
let _e595 = ((select(0.07f, 0.09f, _e550) * (0.4f + (_e578 * _e579))) * ((1f + (0.4f * _e584)) + (0.5f * _e592)));
let _e597 = d_2[1u];
let _e599 = d_2[0u];
if _e550 {
let _e605 = a_1[2u];
phi_6341_ = (1f + ((0.55f * cos((atan2(_e597, (_e599 + 0.000001f)) * 6f))) * step(0.35f, _e605)));
} else {
phi_6341_ = 1f;
}
let _e610 = phi_6341_;
param_24 = ((_e595 * _e610) - _e575);
param_25 = _e563;
let _e613 = hmIn_f((&param_24), (&param_25));
let _e614 = max(_e546, _e613);
phi_6344_ = _e614;
if _e550 {
param_26 = (_e571 + vec2<f32>(1f, 0f));
param_27 = _e561;
let _e616 = hmDot_f((&param_26), (&param_27));
param_28 = (_e571 - vec2<f32>(1f, 0f));
param_29 = _e561;
let _e618 = hmDot_f((&param_28), (&param_29));
g = _e618;
param_30 = _e567;
param_31 = _e573;
param_32 = _e616.xy;
let _e620 = hmTie_f((&param_30), (&param_31), (&param_32));
param_33 = _e620;
param_34 = 0.018f;
param_35 = _e563;
let _e621 = hmLn_f((&param_33), (&param_34), (&param_35));
let _e622 = a_1[2u];
param_36 = _e567;
param_37 = _e618.xy;
param_38 = _e573;
let _e626 = hmTie_f((&param_36), (&param_37), (&param_38));
param_39 = _e626;
param_40 = 0.018f;
param_41 = _e563;
let _e627 = hmLn_f((&param_39), (&param_40), (&param_41));
let _e629 = g[2u];
param_42 = (_e575 - (1.7f * _e595));
param_43 = 0.01f;
param_44 = _e563;
let _e637 = hmLn_f((&param_42), (&param_43), (&param_44));
let _e639 = a_1[2u];
phi_6344_ = max(max(_e614, (0.85f * max((_e621 * step(0.3f, _e622)), (_e627 * step(0.3f, _e629))))), ((0.5f * _e637) * step(0.8f, _e639)));
}
let _e644 = phi_6344_;
local_1 = _e644;
continue;
} else {
break;
}
continuing {
let _e650 = local_1;
phi_6340_ = _e650;
phi_6339_ = (_e548 + 1i);
}
}
let _e647 = local;
return _e647;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_437_: bool;
var phi_444_: bool;
var phi_451_: bool;
let _e517 = (*uv)[0u];
let _e518 = (_e517 < 0f);
phi_437_ = _e518;
if !(_e518) {
let _e520 = (*uv)[0u];
phi_437_ = (_e520 > 1f);
}
let _e523 = phi_437_;
phi_444_ = _e523;
if !(_e523) {
let _e526 = (*uv)[1u];
phi_444_ = (_e526 < 0f);
}
let _e529 = phi_444_;
phi_451_ = _e529;
if !(_e529) {
let _e532 = (*uv)[1u];
phi_451_ = (_e532 > 1f);
}
let _e535 = phi_451_;
if _e535 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e536 = (*uv);
let _e537 = textureSample(uMapT, uMapS, _e536);
return _e537;
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e516 = (*p_4);
(*p_4) = fract((_e516 * 0.1031f));
let _e519 = (*p_4);
let _e520 = (*p_4);
let _e524 = (*p_4);
(*p_4) = (_e524 + vec3(dot(_e519, (_e520.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e528 = (*p_4)[0u];
let _e530 = (*p_4)[1u];
let _e533 = (*p_4)[2u];
return fract(((_e528 + _e530) * _e533));
}
fn hmN_f(x: ptr<function, vec3<f32>>) -> vec4<f32> {
var u: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
let _e525 = (*x);
let _e526 = floor(_e525);
let _e527 = (*x);
let _e528 = (_e527 - _e526);
u = ((_e528 * _e528) * (vec3<f32>(3f, 3f, 3f) - (_e528 * 2f)));
param_45 = _e526;
let _e536 = hash31_f((&param_45));
param_46 = (_e526 + vec3<f32>(1f, 0f, 0f));
let _e538 = hash31_f((&param_46));
param_47 = (_e526 + vec3<f32>(0f, 1f, 0f));
let _e540 = hash31_f((&param_47));
param_48 = (_e526 + vec3<f32>(1f, 1f, 0f));
let _e542 = hash31_f((&param_48));
param_49 = (_e526 + vec3<f32>(0f, 0f, 1f));
let _e544 = hash31_f((&param_49));
param_50 = (_e526 + vec3<f32>(1f, 0f, 1f));
let _e546 = hash31_f((&param_50));
param_51 = (_e526 + vec3<f32>(0f, 1f, 1f));
let _e548 = hash31_f((&param_51));
param_52 = (_e526 + vec3<f32>(1f, 1f, 1f));
let _e550 = hash31_f((&param_52));
let _e551 = (_e538 - _e536);
let _e552 = (_e540 - _e536);
let _e553 = (_e544 - _e536);
let _e554 = (_e536 - _e538);
let _e556 = ((_e554 - _e540) + _e542);
let _e559 = (((_e536 - _e540) - _e544) + _e548);
let _e561 = ((_e554 - _e544) + _e546);
let _e567 = ((((((_e551 + _e540) - _e542) + _e544) - _e546) - _e548) + _e550);
let _e569 = u[1u];
let _e573 = u[2u];
let _e576 = u[1u];
let _e578 = u[2u];
let _e581 = u[2u];
let _e585 = u[0u];
let _e588 = u[2u];
let _e590 = u[0u];
let _e593 = u[0u];
let _e596 = u[1u];
let _e599 = u[0u];
let _e601 = u[1u];
let _e605 = (((_e528 * 6f) * (vec3<f32>(1f, 1f, 1f) - _e528)) * vec3<f32>((((_e551 + (_e556 * _e569)) + (_e561 * _e573)) + ((_e567 * _e576) * _e578)), (((_e552 + (_e559 * _e581)) + (_e556 * _e585)) + ((_e567 * _e588) * _e590)), (((_e553 + (_e561 * _e593)) + (_e559 * _e596)) + ((_e567 * _e599) * _e601))));
let _e606 = u[0u];
let _e609 = u[1u];
let _e612 = u[2u];
let _e615 = u[0u];
let _e617 = u[1u];
let _e620 = u[1u];
let _e622 = u[2u];
let _e625 = u[2u];
let _e627 = u[0u];
let _e630 = u[0u];
let _e632 = u[1u];
let _e634 = u[2u];
return vec4<f32>(_e605.x, _e605.y, _e605.z, ((((((((_e536 + (_e551 * _e606)) + (_e552 * _e609)) + (_e553 * _e612)) + ((_e556 * _e615) * _e617)) + ((_e559 * _e620) * _e622)) + ((_e561 * _e625) * _e627)) + (((_e567 * _e630) * _e632) * _e634)) - 0.5f));
}
fn hmPrint_f(lon_3: ptr<function, f32>, lat_3: ptr<function, f32>, e_5: ptr<function, f32>) -> vec3<f32> {
var n1_1: vec4<f32>;
var param_53: vec3<f32>;
var n2_1: vec4<f32>;
var param_54: vec3<f32>;
var fc: vec3<f32>;
var n3_: vec4<f32>;
var param_55: f32;
var param_56: f32;
var m: vec4<f32>;
var param_57: vec2<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var hp: vec2<f32>;
var hi: vec2<f32>;
var param_84: f32;
var hf: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: f32;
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
var param_114: f32;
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
var param_129: vec3<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var phi_6370_: i32;
var phi_6364_: f32;
var phi_6360_: f32;
var phi_6355_: i32;
var phi_6352_: f32;
var phi_6351_: vec3<f32>;
var phi_6350_: i32;
var phi_6391_: i32;
var phi_6389_: f32;
var phi_6390_: i32;
var phi_6388_: f32;
var phi_6386_: f32;
var phi_6384_: i32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: f32;
var phi_6353_: vec3<f32>;
var local_5: i32;
var phi_6356_: vec3<f32>;
var phi_6357_: vec3<f32>;
var local_6: f32;
var local_7: f32;
var local_8: i32;
var local_9: i32;
var phi_6375_: f32;
var phi_6374_: vec3<f32>;
var phi_6377_: vec3<f32>;
var phi_6376_: f32;
var local_10: i32;
var local_11: f32;
var local_12: f32;
var local_13: i32;
var local_14: f32;
var local_15: vec3<f32>;
let _e616 = (*lat_3);
let _e617 = cos(_e616);
let _e618 = (*lon_3);
let _e621 = (*lon_3);
let _e624 = (*lat_3);
let _e626 = vec3<f32>((_e617 * cos(_e618)), (_e617 * sin(_e621)), sin(_e624));
param_53 = ((_e626 * 3.1f) + vec3<f32>(11.3f, 11.3f, 11.3f));
let _e629 = hmN_f((&param_53));
n1_1 = _e629;
param_54 = ((_e626 * 7.7f) + vec3<f32>(4.1f, 4.1f, 4.1f));
let _e632 = hmN_f((&param_54));
n2_1 = _e632;
let _e638 = n2_1[3u];
let _e642 = n1_1[3u];
let _e645 = ((vec3<f32>(dot(_e626, vec3<f32>(15f, 10f, -13f)), dot(_e626, vec3<f32>(-8f, 19f, 9f)), dot(_e626, vec3<f32>(6f, -12f, 20f))) + (vec3<f32>(6f, 9f, 7f) * _e638)) + vec3((8f * _e642)));
fc = cos(_e645);
let _e648 = fc[0u];
let _e651 = fc[1u];
let _e655 = fc[2u];
let _e657 = (((vec3<f32>(15f, 10f, -13f) * _e648) + (vec3<f32>(-8f, 19f, 9f) * _e651)) + (vec3<f32>(6f, -12f, 20f) * _e655));
let _e664 = (vec4<f32>(_e657.x, _e657.y, _e657.z, dot(sin(_e645), vec3<f32>(1f, 1f, 1f))) * 0.2f);
n3_ = _e664;
let _e665 = n1_1[3u];
let _e668 = (0.35f + (0.65f * smoothstep(-0.25f, 0.3f, _e665)));
let _e669 = _e629.xyz;
let _e671 = _e632.xyz;
let _e680 = given.uOwn[2i];
let _e682 = max(-(_e680), 0f);
let _e684 = (1f + (0.7f * _e682));
let _e686 = n1_1[3u];
let _e688 = n2_1[3u];
let _e691 = n3_[3u];
let _e703 = n2_1[3u];
let _e704 = n3_[3u];
let _e706 = n1_1[3u];
phi_6370_ = 0i;
phi_6364_ = -9f;
phi_6360_ = -9f;
phi_6355_ = 0i;
phi_6352_ = ((((_e684 * ((0.8f * _e686) + (_e668 * ((0.5f * _e688) + (0.24f * _e691))))) - 0.46f) + (0.1f * _e682)) + (0.5f * max(_e680, 0f)));
phi_6351_ = (((_e669 * 2.48f) + (((_e671 * 3.85f) + (_e664.xyz * 0.24f)) * _e668)) * _e684);
phi_6350_ = 0i;
loop {
let _e711 = phi_6370_;
let _e713 = phi_6364_;
let _e715 = phi_6360_;
let _e717 = phi_6355_;
let _e719 = phi_6352_;
let _e721 = phi_6351_;
let _e723 = phi_6350_;
local_2 = _e721;
local_3 = _e721;
local_4 = _e719;
local_5 = _e717;
local_6 = _e715;
local_7 = _e713;
local_8 = _e717;
local_9 = _e711;
if (_e723 < 8i) {
let _e726 = table_0[_e723];
let _e733 = table_0[_e723][3u];
let _e737 = ((0.95f - (0.5f * _e682)) * exp((_e733 * (dot(_e626, _e726.xyz) - 1f))));
let _e741 = table_0[_e723][3u];
let _e744 = table_0[_e723];
let _e749 = table_0[_e723];
let _e751 = dot((_e626 + (vec3<f32>(_e703, (_e704 * 0.6f), _e706) * 0.16f)), _e749.xyz);
local_14 = (_e719 + _e737);
local_15 = (_e721 + (_e744.xyz * (_e737 * _e741)));
if (_e751 > _e715) {
phi_6390_ = _e717;
phi_6388_ = _e715;
phi_6386_ = _e751;
phi_6384_ = _e723;
} else {
phi_6391_ = _e711;
phi_6389_ = _e713;
if (_e751 > _e713) {
phi_6391_ = _e723;
phi_6389_ = _e751;
}
let _e755 = phi_6391_;
let _e757 = phi_6389_;
phi_6390_ = _e755;
phi_6388_ = _e757;
phi_6386_ = _e715;
phi_6384_ = _e717;
}
let _e759 = phi_6390_;
let _e761 = phi_6388_;
let _e763 = phi_6386_;
let _e765 = phi_6384_;
local_10 = _e759;
local_11 = _e761;
local_12 = _e763;
local_13 = _e765;
continue;
} else {
break;
}
continuing {
let _e1415 = local_10;
phi_6370_ = _e1415;
let _e1418 = local_11;
phi_6364_ = _e1418;
let _e1421 = local_12;
phi_6360_ = _e1421;
let _e1424 = local_13;
phi_6355_ = _e1424;
let _e1427 = local_14;
phi_6352_ = _e1427;
let _e1430 = local_15;
phi_6351_ = _e1430;
phi_6350_ = (_e723 + 1i);
}
}
let _e768 = local_2;
let _e772 = local_3;
let _e773 = (_e772 - (_e626 * dot(_e768, _e626)));
let _e774 = length(_e773);
let _e779 = local_4;
let _e780 = (_e779 / sqrt(((_e774 * _e774) + 0.16f)));
let _e781 = (*lon_3);
let _e784 = (*lon_3);
let _e787 = (*lat_3);
let _e790 = (*lon_3);
let _e793 = (*lat_3);
let _e796 = (*lon_3);
let _e806 = (((dot(_e773, vec3<f32>((-(sin(_e787)) * cos(_e790)), (-(sin(_e793)) * sin(_e796)), _e617)) * 0.6f) - (dot(_e773, vec3<f32>(-(sin(_e781)), cos(_e784), 0f)) * 0.8f)) / max(_e774, 0.01f));
param_55 = _e780;
let _e807 = (*e_5);
param_56 = _e807;
let _e808 = hmIn_f((&param_55), (&param_56));
let _e809 = (*lon_3);
let _e811 = fract((_e809 * 0.15915494f));
let _e812 = (*lat_3);
param_57 = vec2<f32>(_e811, (0.5f - (_e812 * 0.31830987f)));
let _e816 = piece_f((&param_57));
let _e821 = ((_e816 * smoothstep(0f, 0.02f, _e811)) * (1f - smoothstep(0.98f, 1f, _e811)));
m = _e821;
let _e823 = m[3u];
if (_e823 > 0.004f) {
let _e826 = m[3u];
phi_6353_ = (_e821.xyz / vec3(_e826));
} else {
phi_6353_ = vec3<f32>(0.5f, 0.5f, 0.5f);
}
let _e830 = phi_6353_;
param_58 = _e830;
param_59 = 1.35f;
let _e831 = hmRich_f((&param_58), (&param_59));
let _e832 = m[3u];
let _e834 = given.uEnergy;
let _e838 = clamp((_e832 * (0.75f + (0.6f * _e834))), 0f, 1f);
let _e839 = hmPaper;
let _e840 = n2_1[3u];
let _e843 = n3_[3u];
let _e849 = given.uKind[0i];
param_60 = _e849;
param_61 = 1.1f;
let _e850 = hmRich_f((&param_60), (&param_61));
let _e853 = mix(vec3<f32>(0.42f, 0.62f, 0.66f), ((_e850 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e854 = n1_1[3u];
let _e857 = n2_1[3u];
let _e861 = given.uDrone;
let _e864 = -(_e780);
let _e865 = max(_e864, 0f);
let _e875 = n2_1[3u];
param_62 = (_e780 + (0.006f * _e875));
param_63 = 0.012f;
let _e878 = hmIn_f((&param_62), (&param_63));
let _e885 = local_5;
let _e892 = (_e885 - (i32(floor((f32(_e885) / f32(4i)))) * 4i));
if (_e892 == 0i) {
phi_6357_ = vec3<f32>(0.95f, 0.66f, 0.6f);
} else {
if (_e892 == 1i) {
phi_6356_ = vec3<f32>(0.96f, 0.84f, 0.5f);
} else {
phi_6356_ = select(vec3<f32>(0.95f, 0.74f, 0.48f), vec3<f32>(0.68f, 0.8f, 0.58f), vec3((_e892 == 2i)));
}
let _e899 = phi_6356_;
phi_6357_ = _e899;
}
let _e901 = phi_6357_;
let _e904 = given.uKind[1i];
param_64 = _e904;
param_65 = 1.2f;
let _e905 = hmRich_f((&param_64), (&param_65));
let _e909 = given.uPad;
let _e910 = (0.3f * _e909);
let _e917 = mix(mix(_e901, ((_e905 * 0.65f) + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e910)), ((_e831 * 0.75f) + vec3<f32>(0.18f, 0.18f, 0.18f)), vec3((0.75f * _e838)));
let _e919 = local_6;
let _e921 = local_7;
let _e924 = local_8;
let _e926 = table_0[_e924];
let _e929 = local_9;
let _e931 = table_0[_e929];
let _e936 = ((_e919 - _e921) / max(length((_e926.xyz - _e931.xyz)), 0.1f));
let _e938 = min(max(_e780, 0f), _e936);
let _e947 = n2_1[3u];
let _e951 = clamp(((((0.2f + (0.5f * exp((_e938 * -22f)))) + _e910) + (0.7f * _e838)) * (0.85f + (0.5f * _e947))), 0f, 1f);
let _e952 = n3_[3u];
param_66 = (_e780 + (0.008f * _e952));
param_67 = 0.01f;
let _e955 = hmIn_f((&param_66), (&param_67));
let _e963 = given.uOwn[1i];
let _e970 = mix((((_e839 * ((1f + (0.05f * _e840)) + (0.06f * _e843))) * mix(vec3<f32>(1f, 1f, 1f), _e853, vec3((clamp(((((0.75f + (0.5f * _e854)) + (0.25f * _e857)) * ((0.16f + (0.5f * _e861)) + (0.22f * exp((_e865 * -14f))))) + (0.3f * _e838)), 0f, 1f) * (1f - _e878))))) * mix(vec3<f32>(1f, 1f, 1f), _e917, vec3((_e951 * _e955)))), (_e917 * 0.62f), vec3((((0.75f * max(-(_e963), 0f)) * _e951) * _e808)));
let _e973 = (*lat_3);
let _e974 = (_e973 * 51.28205f);
let _e975 = floor(_e974);
let _e977 = (*lon_3);
param_68 = _e975;
let _e980 = hash11_f((&param_68));
param_69 = vec2<f32>((_e975 + 90f), floor((((_e977 * _e617) * 34f) + (5f * _e980))));
let _e985 = hash21_f((&param_69));
let _e989 = given.uTexture;
let _e992 = (0.5f * _e838);
let _e998 = (_e864 / (((0.024f + (0.05f * _e985)) * ((0.7f + (1.5f * _e989)) + _e992)) * (1f + (0.45f * _e806))));
param_70 = (((_e974 - _e975) - 0.5f) * 0.0195f);
param_71 = (0.0031f * (1f - (0.75f * clamp(_e998, 0f, 1f))));
let _e1006 = (*e_5);
param_72 = _e1006;
let _e1007 = hmLn_f((&param_70), (&param_71), (&param_72));
param_73 = _e780;
param_74 = (0.0038f + (0.003f * max(_e806, 0f)));
let _e1018 = (*e_5);
param_75 = _e1018;
let _e1019 = hmLn_f((&param_73), (&param_74), (&param_75));
let _e1026 = length(((_e671 * 7.7f) + (_e669 * 1.24f)));
let _e1027 = n2_1[3u];
let _e1028 = n1_1[3u];
param_76 = ((_e1027 + (0.4f * _e1028)) / max(_e1026, 1.2f));
param_77 = ((0.0028f * (1f - smoothstep(0f, 0.3f, _e780))) + 0.001f);
let _e1037 = (*e_5);
param_78 = _e1037;
let _e1038 = hmLn_f((&param_76), (&param_77), (&param_78));
param_79 = _e936;
param_80 = 0.0035f;
let _e1047 = (*e_5);
param_81 = _e1047;
let _e1048 = hmLn_f((&param_79), (&param_80), (&param_81));
let _e1051 = (*lon_3);
let _e1053 = (*lat_3);
param_82 = ((0.3f - abs((fract((((_e1051 * _e617) + _e1053) * 36f)) - 0.5f))) * 0.027777778f);
let _e1061 = (*e_5);
param_83 = _e1061;
let _e1062 = hmIn_f((&param_82), (&param_83));
let _e1065 = (*lat_3);
let _e1067 = vec2<f32>(0f, (_e1065 * 19f));
hp = _e1067;
hi = floor(_e1067);
let _e1069 = (*lon_3);
let _e1071 = hi[1u];
let _e1079 = hi[1u];
param_84 = (_e1079 + 60f);
let _e1081 = hash11_f((&param_84));
hp[0u] = ((_e1069 * floor((14f * max(cos(((_e1071 + 0.5f) * 0.05263158f)), 0.25f)))) + (_e1081 * 9f));
let _e1085 = hp[0u];
hi[0u] = floor(_e1085);
let _e1088 = hp;
let _e1089 = hi;
hf = ((_e1088 - _e1089) - vec2<f32>(0.5f, 0.5f));
let _e1092 = hi[0u];
hi[0u] = (_e1092 - (floor((_e1092 / 997f)) * 997f));
let _e1097 = hi;
param_85 = (_e1097 + vec2<f32>(3.7f, 3.7f));
let _e1099 = hash21_f((&param_85));
let _e1100 = hi;
param_86 = (_e1100 + vec2<f32>(41.3f, 41.3f));
let _e1102 = hash21_f((&param_86));
let _e1106 = hf;
hf = (_e1106 - (vec2<f32>(0.4f, 0.34f) * (vec2<f32>(_e1099, _e1102) - vec2<f32>(0.5f, 0.5f))));
let _e1111 = ((_e808 * smoothstep(0.035f, 0.05f, _e780)) * smoothstep(0.01f, 0.03f, _e936));
let _e1112 = n1_1[3u];
let _e1113 = n2_1[3u];
let _e1118 = step(0.12f, ((_e1112 + (0.5f * _e1113)) + (0.25f * _e1099)));
let _e1121 = hf[0u];
let _e1124 = (_e1121 / (0.2f + (0.1f * _e1102)));
let _e1134 = hf[1u];
let _e1136 = ((_e1134 - (((0.26f * max((1f - (_e1124 * _e1124)), 0f)) * (0.8f + (0.4f * _e1099))) - 0.14f)) * 0.05263158f);
let _e1139 = ((_e1118 * _e1111) * step(abs(_e1124), 1f));
param_87 = _e1136;
param_88 = 0.0026f;
let _e1140 = (*e_5);
param_89 = _e1140;
let _e1141 = hmLn_f((&param_87), (&param_88), (&param_89));
let _e1146 = hf[1u];
let _e1152 = hf[0u];
let _e1154 = hf[1u];
param_90 = ((fract(((_e1152 * 9f) - (_e1154 * 2f))) - 0.5f) * 0.007936508f);
param_91 = 0.0018f;
let _e1160 = (*e_5);
param_92 = _e1160;
let _e1161 = hmLn_f((&param_90), (&param_91), (&param_92));
let _e1168 = hf;
param_93 = (length((_e1168 * vec2<f32>(0.071428575f, 0.05263158f))) - 0.0085f);
param_94 = 0.0018f;
let _e1173 = (*e_5);
param_95 = _e1173;
let _e1174 = hmLn_f((&param_93), (&param_94), (&param_95));
let _e1176 = max(max(max(max(max(max(max(0f, (((_e1007 * step(0f, _e998)) * (1f - smoothstep(0.8f, 1.05f, _e998))) * 0.85f)), (_e1019 * smoothstep(0.3f, 1.2f, _e774))), ((((0.8f * _e1038) * _e808) * (1f - smoothstep(0.1f, 0.22f, _e780))) * smoothstep(2.6f, 4.2f, _e1026))), (((0.7f * _e1048) * _e808) * _e1062)), (_e1139 * _e1141)), (((((_e1139 * step(_e1136, 0f)) * step(-0.16f, _e1146)) * step(0.1f, _e1124)) * 0.8f) * _e1161)), (((((1f - _e1118) * step(0.7f, _e1102)) * _e1111) * 0.8f) * _e1174));
let _e1179 = given.uOwn[6i];
phi_6375_ = _e1176;
phi_6374_ = _e970;
if (_e1179 < 0f) {
let _e1181 = (*lon_3);
param_96 = _e1181;
let _e1182 = (*lat_3);
param_97 = _e1182;
let _e1183 = (*e_5);
param_98 = _e1183;
let _e1184 = hmSky_f((&param_96), (&param_97), (&param_98));
let _e1186 = max(-(_e1179), 0f);
let _e1188 = (*lat_3);
let _e1189 = (*lon_3);
let _e1195 = n1_1[3u];
let _e1197 = (sin((_e1188 + (0.9f * sin((_e1189 + 0.6f))))) + (0.25f * _e1195));
let _e1202 = n2_1[3u];
let _e1206 = hmPaper;
let _e1207 = n3_[3u];
let _e1212 = n1_1[3u];
let _e1219 = hmInk;
param_99 = _e904;
param_100 = 1.2f;
let _e1220 = hmRich_f((&param_99), (&param_100));
phi_6375_ = mix(_e1176, _e1184, _e1186);
phi_6374_ = mix(_e970, mix(mix(((_e1206 * (1f + (0.06f * _e1207))) * mix(vec3<f32>(1f, 1f, 1f), _e853, vec3((((0.3f * _e861) + (0.2f * _e1212)) + 0.1f)))), (_e1219 * mix(vec3<f32>(1f, 1f, 1f), _e1220, vec3<f32>(0.5f, 0.5f, 0.5f))), vec3((clamp((exp(((-(_e1197) * _e1197) * 14f)) * (0.6f + (1.2f * _e1202))), 0f, 1f) * (0.12f + (0.25f * _e909))))), ((_e831 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(_e992)), vec3(_e1186));
}
let _e1236 = phi_6375_;
let _e1238 = phi_6374_;
phi_6377_ = _e1238;
phi_6376_ = _e1236;
if (_e1179 > 0f) {
let _e1240 = (*lon_3);
param_101 = _e1240;
let _e1241 = (*lat_3);
param_102 = _e1241;
let _e1242 = n1_1[3u];
param_103 = _e1242;
let _e1243 = n2_1[3u];
param_104 = _e1243;
let _e1244 = (*e_5);
param_105 = _e1244;
param_106 = _e838;
let _e1245 = hmMarble_f((&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106));
let _e1248 = clamp((max(_e1179, 0f) * 1.6f), 0f, 1f);
phi_6377_ = mix(_e1238, _e1245, vec3(_e1248));
phi_6376_ = (_e1236 * (1f - _e1248));
}
let _e1254 = phi_6377_;
let _e1256 = phi_6376_;
let _e1257 = (*lat_3);
param_107 = _e1257;
let _e1258 = (*lon_3);
param_108 = _e1258;
param_109 = _e617;
param_110 = 0.0012f;
let _e1259 = (*e_5);
param_111 = _e1259;
let _e1260 = hmNet_f((&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
let _e1261 = (*lat_3);
param_112 = (abs((abs(_e1261) - 0.41f)) - 0.006f);
param_113 = 0.0016f;
let _e1266 = (*e_5);
param_114 = _e1266;
let _e1267 = hmLn_f((&param_112), (&param_113), (&param_114));
let _e1271 = (*lon_3);
let _e1273 = (_e1271 * 30.557749f);
let _e1274 = floor(_e1273);
let _e1275 = (_e1274 + 0.5f);
let _e1283 = given.uBands[i32((_e1275 - (floor((_e1275 / 16f)) * 16f)))];
let _e1284 = (0.08f * _e1283);
let _e1290 = (*e_5);
param_115 = (0.34f - abs(((_e1273 - _e1274) - 0.5f)));
param_116 = (_e1290 * 30f);
let _e1292 = hmIn_f((&param_115), (&param_116));
let _e1294 = (*lat_3);
param_117 = (_e1294 - 0.012f);
let _e1296 = (*e_5);
param_118 = _e1296;
let _e1297 = hmIn_f((&param_117), (&param_118));
let _e1300 = (*lat_3);
param_119 = ((_e1284 + 0.024f) - _e1300);
let _e1302 = (*e_5);
param_120 = _e1302;
let _e1303 = hmIn_f((&param_119), (&param_120));
let _e1306 = (*lat_3);
param_121 = _e1306;
param_122 = 0.0022f;
let _e1307 = (*e_5);
param_123 = _e1307;
let _e1308 = hmLn_f((&param_121), (&param_122), (&param_123));
let _e1309 = (*lat_3);
param_124 = (_e1309 - 0.012f);
param_125 = 0.0014f;
let _e1311 = (*e_5);
param_126 = _e1311;
let _e1312 = hmLn_f((&param_124), (&param_125), (&param_126));
let _e1319 = hmInk;
let _e1323 = (*lat_3);
let _e1325 = (*lon_3);
let _e1331 = (*lon_3);
let _e1337 = (*lon_3);
let _e1342 = (*lon_3);
let _e1347 = ((-0.6f * cos(((_e1337 * 2f) + 1f))) - (0.48f * cos(((_e1342 * 3f) - 0.6f))));
let _e1352 = (*lon_3);
param_127 = ((0.36f - abs((fract((_e1352 * 24f)) - 0.5f))) * 0.041666668f);
let _e1359 = (*e_5);
param_128 = _e1359;
let _e1360 = hmIn_f((&param_127), (&param_128));
let _e1363 = given.uKind[3i];
param_129 = _e1363;
param_130 = 1.5f;
let _e1364 = hmRich_f((&param_129), (&param_130));
let _e1368 = given.uPhrase;
param_131 = ((((_e1323 + 0.1f) - (0.3f * sin(((_e1325 * 2f) + 1f)))) - (0.16f * sin(((_e1331 * 3f) - 0.6f)))) / sqrt((1f + (_e1347 * _e1347))));
param_132 = (0.004f + (0.006f * _e1368));
let _e1374 = (*e_5);
param_133 = _e1374;
let _e1375 = hmLn_f((&param_131), (&param_132), (&param_133));
let _e1379 = hf;
param_134 = (0.016f - length((_e1379 * vec2<f32>(0.071428575f, 0.05263158f))));
let _e1383 = (*e_5);
param_135 = _e1383;
let _e1384 = hmIn_f((&param_134), (&param_135));
let _e1391 = given.uKeys;
let _e1395 = (*lat_3);
let _e1398 = given.uCue;
let _e1401 = (abs(_e1395) - (1.5f * (1f - _e1398)));
let _e1403 = hmPaper;
return (mix(mix(mix(_e1254, _e1319, vec3(((max(max(max(_e1256, (0.42f * max(_e1260, _e1267))), (((0.65f * _e1292) * _e1297) * _e1303)), max(_e1308, _e1312)) * (1f - (0.75f * max(_e1179, 0f)))) * (0.62f + (0.38f * _e838))))), mix(vec3<f32>(0.75f, 0.13f, 0.1f), (_e1364 * 0.7f), vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((((0.15f + (0.8f * _e1368)) * _e1360) * _e1375))), vec3<f32>(0.96f, 0.75f, 0.25f), vec3(((0.95f * ((_e1384 * step(0.55f, _e1102)) * smoothstep(0.02f, 0.04f, _e780))) * _e1391))) + (((((_e1403 * vec3<f32>(1f, 0.8f, 0.5f)) * 0.25f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e1398) * exp(((_e1401 * -2.4f) * (_e1401 * 2.4f)))));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_136: vec2<f32>;
var param_137: vec2<f32>;
let _e518 = (*p_5);
param_136 = _e518;
let _e519 = hash21_f((&param_136));
let _e520 = (*p_5);
param_137 = ((_e520 + vec2(_e519)) + vec2<f32>(17.3f, 17.3f));
let _e524 = hash21_f((&param_137));
return vec2<f32>(_e519, _e524);
}
fn noise_f(p_6: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
let _e525 = (*p_6);
let _e526 = floor(_e525);
let _e527 = (*p_6);
let _e528 = fract(_e527);
f = ((_e528 * _e528) * (vec3<f32>(3f, 3f, 3f) - (_e528 * 2f)));
param_138 = _e526;
let _e533 = hash31_f((&param_138));
param_139 = (_e526 + vec3<f32>(1f, 0f, 0f));
let _e535 = hash31_f((&param_139));
let _e537 = f[0u];
param_140 = (_e526 + vec3<f32>(0f, 1f, 0f));
let _e540 = hash31_f((&param_140));
param_141 = (_e526 + vec3<f32>(1f, 1f, 0f));
let _e542 = hash31_f((&param_141));
let _e543 = f[0u];
let _e546 = f[1u];
param_142 = (_e526 + vec3<f32>(0f, 0f, 1f));
let _e549 = hash31_f((&param_142));
param_143 = (_e526 + vec3<f32>(1f, 0f, 1f));
let _e551 = hash31_f((&param_143));
let _e552 = f[0u];
param_144 = (_e526 + vec3<f32>(0f, 1f, 1f));
let _e555 = hash31_f((&param_144));
param_145 = (_e526 + vec3<f32>(1f, 1f, 1f));
let _e557 = hash31_f((&param_145));
let _e558 = f[0u];
let _e560 = f[1u];
let _e563 = f[2u];
return mix(mix(mix(_e533, _e535, _e537), mix(_e540, _e542, _e543), _e546), mix(mix(_e549, _e551, _e552), mix(_e555, _e557, _e558), _e560), _e563);
}
fn hmState_f(la: ptr<function, f32>, id: ptr<function, f32>) -> vec3<f32> {
let _e517 = (*la);
let _e521 = given.uOwn[3i];
let _e528 = (((_e517 + 0.3f) - (3f * max(_e521, 0f))) + (0.6f * max(-(_e521), 0f)));
let _e529 = smoothstep(-0.42f, -0.02f, _e528);
let _e530 = smoothstep(0.26f, 0.76f, _e528);
let _e532 = (_e529 * (1f - _e530));
let _e539 = given.uTime;
let _e541 = (*id);
let _e548 = given.uHits;
let _e553 = given.uCue;
let _e556 = ((4f * _e553) * (1f - _e553));
let _e561 = (*la);
let _e564 = (*la);
let _e567 = (((1f - _e529) * smoothstep(-1.2f, -0.75f, _e561)) * (1f - smoothstep(1.2f, 1.5f, _e564)));
let _e572 = (mix((mix(mix(1f, 0.1f, _e529), -9.5f, _e530) + ((_e532 * 0.07f) * sin(((_e539 * 0.37f) + (_e541 * 2f))))), 1f, ((0.75f * ((4f * _e548) * (1f - _e548))) * _e532)) - (_e556 * ((1.6f * _e567) + (0.7f * _e532))));
return vec3<f32>((mix(mix(1.57f, 0.56f, _e529), 0.03f, _e530) - ((0.5f * _e556) * _e567)), select(_e572, 0.004f, (abs(_e572) < 0.004f)), _e532);
}
fn noise_ff(p_7: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
let _e521 = (*p_7);
let _e522 = floor(_e521);
let _e523 = (*p_7);
let _e524 = fract(_e523);
f_1 = ((_e524 * _e524) * (vec2<f32>(3f, 3f) - (_e524 * 2f)));
param_146 = _e522;
let _e529 = hash21_f((&param_146));
param_147 = (_e522 + vec2<f32>(1f, 0f));
let _e531 = hash21_f((&param_147));
let _e533 = f_1[0u];
param_148 = (_e522 + vec2<f32>(0f, 1f));
let _e536 = hash21_f((&param_148));
param_149 = (_e522 + vec2<f32>(1f, 1f));
let _e538 = hash21_f((&param_149));
let _e539 = f_1[0u];
let _e542 = f_1[1u];
return mix(mix(_e529, _e531, _e533), mix(_e536, _e538, _e539), _e542);
}
fn hmGlow_f(p_8: ptr<function, vec2<f32>>, k_1: ptr<function, f32>) -> f32 {
let _e517 = (*k_1);
let _e519 = (*p_8);
let _e520 = (*p_8);
return exp((-(_e517) * dot(_e519, _e520)));
}
fn hmArc_f(z: ptr<function, vec2<f32>>, k_2: ptr<function, f32>) -> f32 {
var phi_6392_: f32;
let _e517 = (*k_2);
let _e519 = (*z)[0u];
let _e522 = (*k_2);
let _e524 = (*z)[1u];
let _e528 = (*k_2);
let _e529 = (atan2(((_e517 * _e519) + 0.0000001f), (1f - (_e522 * _e524))) / _e528);
if (_e529 < 0f) {
let _e531 = (*k_2);
phi_6392_ = (_e529 + (6.2831855f / abs(_e531)));
} else {
phi_6392_ = _e529;
}
let _e536 = phi_6392_;
return _e536;
}
fn hmCurl_f(o: ptr<function, vec2<f32>>, v: ptr<function, vec2<f32>>, k_3: ptr<function, f32>, gap: ptr<function, f32>) -> vec2<f32> {
let _e519 = (*v);
let _e520 = (*v);
let _e522 = max(dot(_e519, _e520), 0.000001f);
let _e523 = (*k_3);
let _e525 = ((-0.5f * _e523) * _e522);
let _e527 = (*v)[1u];
let _e528 = (*k_3);
let _e529 = (*o);
let _e530 = (*v);
let _e533 = (_e527 - (_e528 * dot(_e529, _e530)));
let _e535 = (*o)[1u];
let _e536 = (*k_3);
let _e538 = (*o);
let _e539 = (*o);
let _e542 = (_e535 - ((0.5f * _e536) * dot(_e538, _e539)));
let _e546 = ((_e533 * _e533) - ((4f * _e525) * _e542));
let _e547 = (*k_3);
(*gap) = (_e546 / ((2f * abs(_e547)) * _e522));
if (_e546 <= 0f) {
return vec2<f32>(-1000f, -1000f);
}
let _e558 = (-0.5f * (_e533 + (select(1f, -1f, (_e533 < 0f)) * sqrt(_e546))));
if (abs(_e558) < 0.0000001f) {
return vec2<f32>(-1000f, -1000f);
}
let _e561 = (_e558 / _e525);
let _e562 = (_e542 / _e558);
return vec2<f32>(min(_e561, _e562), max(_e561, _e562));
}
fn hmCurlOf_f(i: ptr<function, f32>) -> f32 {
var param_150: f32;
var phi_6393_: f32;
let _e517 = (*i);
let _e521 = (_e517 - (floor((_e517 / 12f)) * 12f));
param_150 = (_e521 + 2f);
let _e523 = hash11_f((&param_150));
let _e527 = given.uTime;
let _e535 = given.uLoop;
let _e540 = fract(((_e535 - ((_e521 + 0.5f) * 0.083333336f)) + 0.5f));
let _e548 = given.uLevel;
let _e552 = given.uCue;
let _e560 = given.uOwn[3i];
if (_e560 < 0f) {
phi_6393_ = exp2((-0.8f * _e560));
} else {
phi_6393_ = (1f - (0.95f * _e560));
}
let _e567 = phi_6393_;
let _e570 = given.uHits;
let _e574 = (*i);
return -(max((((((0.6f + (1.1f * _e523)) + (0.06f * sin(((_e527 * 0.31f) + (_e521 * 2.4f))))) + (((0.9f * exp((((0.5f - _e540) * (_e540 - 0.5f)) * 130f))) * smoothstep(0f, 0.3f, _e548)) + ((4f * _e552) * (1f - _e552)))) * _e567) * (1f - (((3.2f * _e570) * (1f - _e570)) * step(abs(_e574), 0.5f)))), 0.02f));
}
fn hmLeaves_f(flatly: ptr<function, bool>, spin: ptr<function, f32>, e_6: ptr<function, f32>) {
var h_1: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var T: vec3<f32>;
var D: vec3<f32>;
var param_153: f32;
var param_154: f32;
var q_1: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var st: vec3<f32>;
var param_158: f32;
var param_159: f32;
var R0_: vec3<f32>;
var ts: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var param_170: f32;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: f32;
var phi_6395_: f32;
var phi_6396_: f32;
var phi_3122_: bool;
var phi_6397_: i32;
var phi_6398_: i32;
var phi_6399_: i32;
var phi_6400_: f32;
var phi_6401_: f32;
var phi_6402_: vec3<f32>;
var phi_6403_: vec3<f32>;
var phi_6446_: f32;
var phi_6442_: f32;
var phi_6413_: f32;
var phi_6412_: vec3<f32>;
var phi_6411_: vec3<f32>;
var phi_6410_: f32;
var phi_6415_: i32;
var phi_6426_: f32;
var phi_3526_: bool;
var phi_6419_: f32;
hmShade = 1f;
let _e548 = hmT;
hmNear = _e548;
hmCov = 0f;
hmPh = 0f;
hmX = 0f;
hmSide = 1f;
hmLon = 0f;
hmHang = 0f;
hmNn = vec3<f32>(0f, 0f, 1f);
let _e551 = given.uOwn[7i];
let _e553 = max(-(_e551), 0f);
let _e556 = max(_e551, 0f);
let _e558 = ((0.565f + (0.35f * _e553)) + (0.33f * _e556));
let _e559 = max(_e553, 0.001f);
let _e560 = (1.749f / _e559);
let _e562 = hmP[0u];
let _e563 = (_e551 < 0f);
phi_6395_ = _e562;
if _e563 {
let _e564 = hmP[0u];
let _e566 = hmP[1u];
phi_6395_ = (atan2(_e564, (_e560 - _e566)) * _e560);
}
let _e571 = phi_6395_;
let _e572 = (*flatly);
if _e572 {
phi_6396_ = floor((_e571 / _e558));
} else {
let _e575 = (*spin);
phi_6396_ = floor((_e575 * 1.9098593f));
}
let _e579 = phi_6396_;
let _e580 = (_e551 > 0f);
let _e581 = select(0i, 1i, _e580);
let _e582 = (*flatly);
if _e582 {
phi_6397_ = (-1i - _e581);
} else {
let _e586 = given.uOwn[3i];
let _e587 = (_e586 < 0f);
phi_3122_ = _e587;
if !(_e587) {
let _e590 = given.uCue;
phi_3122_ = (_e590 > 0f);
}
let _e593 = phi_3122_;
phi_6397_ = select(-1i, -2i, _e593);
}
let _e596 = phi_6397_;
let _e597 = (*flatly);
if _e597 {
phi_6398_ = (1i + _e581);
} else {
phi_6398_ = 3i;
}
let _e600 = phi_6398_;
phi_6399_ = _e596;
loop {
let _e602 = phi_6399_;
if (_e602 <= _e600) {
let _e605 = (_e579 + f32(_e602));
let _e609 = (_e605 - (floor((_e605 / 12f)) * 12f));
let _e610 = (*flatly);
if _e610 {
param_151 = vec2<f32>(_e609, 7f);
let _e612 = hash22_f((&param_151));
h_1 = (_e612 - vec2<f32>(0.5f, 0.5f));
let _e615 = h_1[0u];
let _e616 = (0.05f * _e615);
phi_6400_ = _e616;
if _e563 {
phi_6400_ = (_e616 + (((_e605 + 0.5f) * _e558) / _e560));
}
let _e622 = phi_6400_;
phi_6401_ = _e622;
if _e580 {
param_152 = (_e609 + 130f);
let _e625 = hash11_f((&param_152));
phi_6401_ = (_e622 + ((_e556 * 0.95f) * (_e625 - 0.5f)));
}
let _e630 = phi_6401_;
T = vec3<f32>(cos(_e630), sin(_e630), 0f);
let _e635 = T[1u];
let _e638 = T[0u];
D = vec3<f32>(-(_e635), _e638, 0f);
let _e643 = h_1[1u];
phi_6402_ = vec3<f32>(((_e605 + 0.5f) * _e558), (0.1f * _e643), 0f);
if _e563 {
let _e647 = D[0u];
let _e651 = D[1u];
let _e655 = D;
let _e657 = h_1[1u];
phi_6402_ = (vec3<f32>((_e647 * (-1.749f / _e559)), (_e560 - (_e560 * _e651)), 0f) + ((_e655 * 0.1f) * _e657));
}
let _e661 = phi_6402_;
phi_6403_ = _e661;
if _e580 {
let _e662 = h_1[0u];
param_153 = (_e609 + 33f);
let _e665 = hash11_f((&param_153));
param_154 = (_e609 + 4f);
let _e669 = hash11_f((&param_154));
phi_6403_ = (_e661 + (vec3<f32>((_e662 * 0.5f), ((_e665 - 0.5f) * 1.1f), (0.012f * _e669)) * _e556));
}
let _e675 = phi_6403_;
let _e676 = hmP;
let _e678 = T;
let _e680 = hmP;
let _e682 = D;
q_1 = vec2<f32>(dot((_e676 - _e675), _e678), dot((_e680 - _e675), _e682));
param_155 = _e605;
let _e685 = hmCurlOf_f((&param_155));
let _e688 = (1f - step(0.5f, abs(_e605)));
let _e690 = q_1[1u];
let _e692 = select(1f, -1f, (_e690 < 0f));
let _e693 = q_1[1u];
let _e695 = min(abs(_e693), 0.82f);
let _e697 = (0.2617994f * cos(_e695));
let _e699 = q_1[0u];
let _e702 = q_1[1u];
param_156 = min((_e697 - abs(_e699)), (0.82f - abs(_e702)));
let _e706 = (*e_6);
param_157 = _e706;
let _e707 = hmIn_f((&param_156), (&param_157));
let _e709 = hmT;
let _e710 = hmNear;
if ((_e707 > 0f) && (_e709 <= _e710)) {
hmCov = _e707;
hmPh = _e695;
let _e713 = q_1[0u];
hmX = _e713;
hmSide = _e692;
hmLon = ((_e609 + 0.5f) * 0.5235988f);
hmHang = _e688;
hmNn = vec3<f32>(0f, 0f, 1f);
}
let _e716 = hmShade;
let _e717 = q_1[0u];
let _e725 = q_1[1u];
hmShade = min(_e716, (1f - ((0.75f * clamp((((_e697 - abs((_e717 - 0.014f))) * 40f) + 0.5f), 0f, 1f)) * clamp((((0.8f - abs(_e725)) * 8f) + 1f), 0f, 1f))));
let _e734 = D;
let _e735 = (_e734 * _e692);
D = _e735;
phi_6446_ = _e688;
phi_6442_ = _e692;
phi_6413_ = _e685;
phi_6412_ = vec3<f32>(0f, 0f, 1f);
phi_6411_ = ((_e675 + (_e735 * 0.8f)) + vec3<f32>(0f, 0f, 0.002f));
phi_6410_ = 0.8f;
} else {
let _e741 = (*spin);
let _e742 = (((_e605 + 0.5f) * 0.5235988f) - _e741);
param_158 = _e742;
param_159 = _e609;
let _e743 = hmState_f((&param_158), (&param_159));
st = _e743;
let _e746 = vec3<f32>(cos(_e742), sin(_e742), 0f);
R0_ = _e746;
let _e748 = st[0u];
let _e750 = st[1u];
let _e752 = st[2u];
let _e754 = R0_[1u];
let _e757 = R0_[0u];
T = vec3<f32>(-(_e754), _e757, 0f);
let _e759 = cos(_e748);
let _e761 = sin(_e748);
let _e763 = ((_e746 * _e759) - vec3<f32>(0f, 0f, _e761));
D = ((-(_e746) * _e761) - vec3<f32>(0f, 0f, _e759));
phi_6446_ = _e752;
phi_6442_ = -1f;
phi_6413_ = _e750;
phi_6412_ = _e763;
phi_6411_ = (_e763 * 1.004f);
phi_6410_ = _e748;
}
let _e770 = phi_6446_;
let _e772 = phi_6442_;
let _e774 = phi_6413_;
let _e776 = phi_6412_;
let _e778 = phi_6411_;
let _e780 = phi_6410_;
let _e781 = (1.5708f - _e780);
if (_e781 < 0.015f) {
continue;
}
let _e783 = hmO;
let _e784 = (_e783 - _e778);
let _e785 = D;
let _e789 = vec2<f32>(dot(_e784, _e785), -(dot(_e784, _e776)));
let _e790 = hmD;
let _e792 = hmD;
let _e795 = vec2<f32>(dot(_e790, _e785), -(dot(_e792, _e776)));
param_160 = _e789;
param_161 = _e795;
param_162 = _e774;
let _e796 = hmCurl_f((&param_160), (&param_161), (&param_162), (&param_163));
let _e797 = param_163;
ts = _e796;
phi_6415_ = 0i;
loop {
let _e799 = phi_6415_;
if (_e799 < 2i) {
if (_e799 == 0i) {
let _e803 = ts[0u];
phi_6426_ = _e803;
} else {
let _e805 = ts[1u];
phi_6426_ = _e805;
}
let _e807 = phi_6426_;
param_164 = (_e789 + (_e795 * _e807));
param_165 = _e774;
let _e810 = hmArc_f((&param_164), (&param_165));
let _e811 = hmD;
let _e814 = T;
let _e815 = dot((_e784 + (_e811 * _e807)), _e814);
let _e816 = (_e807 < 0f);
phi_3526_ = _e816;
if !(_e816) {
let _e818 = hmNear;
let _e819 = hmT;
phi_3526_ = (_e807 > (min(_e818, _e819) + 0.0001f));
}
let _e824 = phi_3526_;
if (_e824 || (_e810 > _e781)) {
continue;
}
let _e827 = (_e780 + _e810);
let _e832 = (*e_6);
param_166 = ((0.2617994f * cos(_e827)) - abs(_e815));
param_167 = (_e832 * 1.3f);
let _e834 = hmIn_f((&param_166), (&param_167));
let _e835 = (*e_6);
let _e838 = (_e834 * clamp((_e797 / _e835), 0f, 1f));
let _e839 = hmCov;
if (_e838 <= (0.5f * _e839)) {
continue;
}
hmNear = _e807;
let _e842 = hmCov;
hmCov = max(_e842, _e838);
hmPh = _e827;
hmX = _e815;
hmSide = _e772;
hmLon = ((_e609 + 0.5f) * 0.5235988f);
hmHang = _e770;
let _e846 = (_e774 * _e810);
let _e849 = D;
hmNn = ((_e776 * cos(_e846)) + (_e849 * sin(_e846)));
continue;
} else {
break;
}
continuing {
phi_6415_ = (_e799 + 1i);
}
}
let _e854 = hmP;
let _e855 = (_e854 - _e778);
let _e856 = D;
let _e860 = vec2<f32>(dot(_e855, _e856), -(dot(_e855, _e776)));
let _e861 = hmL;
let _e863 = hmL;
let _e866 = vec2<f32>(dot(_e861, _e856), -(dot(_e863, _e776)));
param_168 = _e860;
param_169 = _e866;
param_170 = _e774;
let _e867 = hmCurl_f((&param_168), (&param_169), (&param_170), (&param_171));
ts = _e867;
let _e869 = ts[0u];
if (_e869 > 0.003f) {
let _e871 = ts[0u];
phi_6419_ = _e871;
} else {
let _e873 = ts[1u];
phi_6419_ = _e873;
}
let _e875 = phi_6419_;
param_172 = (_e860 + (_e866 * _e875));
param_173 = _e774;
let _e878 = hmArc_f((&param_172), (&param_173));
if ((_e875 < 0.003f) || (_e878 > _e781)) {
continue;
}
let _e883 = given.uTone;
let _e888 = hmShade;
let _e892 = hmL;
let _e895 = T;
hmShade = min(_e888, (1f - (clamp(((((0.2617994f * cos((_e780 + _e878))) - abs(dot((_e855 + (_e892 * _e875)), _e895))) / (0.012f + ((0.3f - (0.18f * _e883)) * _e875))) + 0.5f), 0f, 1f) * clamp((_e875 * 28f), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_6399_ = (_e602 + 1i);
}
}
return;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e516 = (*a_2);
let _e517 = cos(_e516);
let _e518 = (*a_2);
let _e519 = sin(_e518);
return mat2x2<f32>(vec2<f32>(_e517, -(_e519)), vec2<f32>(_e519, _e517));
}
fn hmLeaf_f(z_1: ptr<function, vec2<f32>>) -> f32 {
let _e517 = (*z_1)[1u];
let _e523 = (*z_1)[0u];
let _e526 = (*z_1)[1u];
return (((0.1667f * cos((1.5708f * clamp(_e517, -1f, 1f)))) - abs(_e523)) - max((abs(_e526) - 0.97f), 0f));
}
fn hmTri_f(a_3: ptr<function, vec3<f32>>, lo: ptr<function, vec3<f32>>, hi_1: ptr<function, vec3<f32>>, q_2: ptr<function, f32>) -> vec3<f32> {
var phi_6338_: vec3<f32>;
let _e519 = (*q_2);
if (_e519 < 0f) {
let _e521 = (*a_3);
let _e522 = (*lo);
let _e523 = (*q_2);
phi_6338_ = mix(_e521, _e522, vec3(-(_e523)));
} else {
let _e527 = (*a_3);
let _e528 = (*hi_1);
let _e529 = (*q_2);
phi_6338_ = mix(_e527, _e528, vec3(_e529));
}
let _e533 = phi_6338_;
return _e533;
}
fn hmRoom_f(p_9: ptr<function, vec2<f32>>, foot: ptr<function, vec2<f32>>, pole: ptr<function, vec2<f32>>, R: ptr<function, f32>, fit: ptr<function, f32>, ask: ptr<function, vec4<f32>>, waits: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: vec3<f32>;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: f32;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var z_2: vec2<f32>;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var o_1: vec2<f32>;
var param_196: f32;
var param_197: f32;
var n_2: vec3<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec3<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var w_2: vec2<f32>;
var param_209: f32;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: f32;
var lz: vec2<f32>;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var g_1: vec2<f32>;
var bq: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var f_2: vec2<f32>;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var ax: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var phi_6484_: vec3<f32>;
var phi_6481_: i32;
var phi_6485_: vec3<f32>;
var phi_6482_: i32;
var phi_6488_: vec3<f32>;
var phi_6483_: vec3<f32>;
var phi_6486_: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
(*ask) = vec4<f32>(0f, 0f, 0f, 0f);
(*waits) = vec3<f32>(0f, 0f, 0f);
let _e596 = given.uRes[1u];
let _e597 = (1f / _e596);
let _e598 = (0.006f + _e597);
param_174 = vec3<f32>(0.9f, 0.9f, 0.87f);
param_175 = vec3<f32>(0.13f, 0.17f, 0.16f);
param_176 = vec3<f32>(0.46f, 0.58f, 0.65f);
let _e601 = given.uOwn[5i];
param_177 = _e601;
let _e602 = hmTri_f((&param_174), (&param_175), (&param_176), (&param_177));
param_178 = vec3<f32>(0.75f, 0.62f, 0.48f);
param_179 = vec3<f32>(0.3f, 0.19f, 0.13f);
param_180 = vec3<f32>(0.83f, 0.81f, 0.76f);
param_181 = _e601;
let _e603 = hmTri_f((&param_178), (&param_179), (&param_180), (&param_181));
let _e604 = (*p_9);
param_182 = (_e604 - vec2<f32>(-1f, 0.35f));
param_183 = 0.55f;
let _e606 = hmGlow_f((&param_182), (&param_183));
let _e607 = hmKey;
let _e611 = hmFill;
let _e613 = ((_e607 * (0.4f + (0.46f * _e606))) + (_e611 * 0.42f));
let _e615 = (*p_9);
let _e616 = (*foot);
let _e619 = length(((_e615 - _e616) - vec2<f32>(0.52f, 0.28f)));
let _e620 = (*R);
let _e628 = (*p_9)[0u];
let _e631 = (*p_9)[0u];
let _e634 = (0.36f + ((0.02f * (_e628 + 0.6f)) * (_e631 + 0.6f)));
let _e636 = (*p_9)[1u];
param_184 = (_e636 - _e634);
param_185 = 0.002f;
param_186 = _e598;
let _e638 = hmLn_f((&param_184), (&param_185), (&param_186));
phi_6484_ = (((_e602 * _e613) * (1f - (0.3f * (1f - smoothstep(0.6f, 1.25f, (_e619 / _e620)))))) * (1f - (0.5f * _e638)));
phi_6481_ = 0i;
loop {
let _e643 = phi_6484_;
let _e645 = phi_6481_;
local_17 = _e643;
local_19 = _e643;
if (_e645 < 3i) {
let _e647 = f32(_e645);
let _e652 = ((-0.82f + (0.17f * _e647)) + select(0f, 0.02f, (_e645 == 2i)));
let _e653 = (*p_9);
let _e655 = (*fit);
z_2 = (_e653 - vec2<f32>(mix((_e652 * 0.34f), _e652, _e655), _e634));
let _e660 = z_2[1u];
let _e665 = given.uTime;
let _e667 = (_e647 * 2f);
let _e674 = z_2[0u];
z_2[0u] = (_e674 - (_e660 * ((0.04f * f32((_e645 - 1i))) + (0.016f * sin(((_e665 * 0.21f) + _e667))))));
let _e676 = z_2[0u];
let _e677 = z_2[1u];
let _e680 = (vec2<f32>(_e676, (_e677 + 0.205f)) * vec2<f32>(4.7619047f, 4.7619047f));
z_2 = _e680;
param_187 = (_e680 - vec2<f32>(0.13f, -0.1f));
let _e682 = hmLeaf_f((&param_187));
let _e687 = given.uOwn[7i];
let _e689 = (1f - max(_e687, 0f));
let _e693 = hmPaper;
let _e694 = z_2[0u];
let _e697 = z_2[1u];
let _e703 = z_2[1u];
let _e715 = z_2;
param_188 = _e715;
let _e716 = hmLeaf_f((&param_188));
param_189 = _e716;
param_190 = (_e598 * 5f);
let _e718 = hmIn_f((&param_189), (&param_190));
local_16 = mix((_e643 * (1f - ((0.28f * smoothstep(-0.05f, 0.06f, _e682)) * _e689))), ((_e693 * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.6f, 0.72f, 0.72f), vec3<f32>(0.95f, 0.75f, 0.6f), vec3(smoothstep(0f, 0.25f, (sin((((_e694 * 7f) + _e667) + (2f * sin((_e697 * 4f))))) * sin(((_e703 * 5f) + (_e647 * 3f))))))), vec3<f32>(0.55f, 0.55f, 0.55f))) * _e613), vec3((_e718 * _e689)));
continue;
} else {
break;
}
continuing {
let _e1203 = local_16;
phi_6484_ = _e1203;
phi_6481_ = (_e645 + 1i);
}
}
let _e725 = given.uOwn[7i];
let _e1214 = local_19;
phi_6483_ = _e1214;
if (_e725 > 0f) {
let _e1207 = local_17;
phi_6485_ = _e1207;
phi_6482_ = 0i;
loop {
let _e728 = phi_6485_;
let _e730 = phi_6482_;
local_20 = _e728;
if (_e730 < 3i) {
let _e732 = (*p_9)[1u];
let _e734 = f32(_e730);
let _e740 = (((_e732 - 0.3f) + (0.235f * _e734)) - (0.6f * (1f - max(_e725, 0f))));
param_191 = (_e734 + 1f);
let _e742 = hash11_f((&param_191));
let _e743 = (*p_9)[0u];
let _e745 = ((_e743 * 4f) + _e742);
param_192 = vec2<f32>(floor(_e745), (_e734 + 3f));
let _e749 = hash21_f((&param_192));
let _e755 = ((0.055f + (0.032f * _e749)) * step(0.12f, fract((_e749 * 7f))));
let _e764 = (*p_9)[0u];
param_193 = vec2<f32>((_e764 * 6f), (_e740 * 90f));
let _e768 = noise_ff((&param_193));
param_194 = (0.011f - abs(_e740));
param_195 = _e598;
let _e774 = hmIn_f((&param_194), (&param_195));
let _e787 = vec2<f32>((((fract(_e745) - 0.5f) + (0.25f * (fract((_e749 * 23f)) - 0.5f))) * 0.25f), ((_e740 - 0.03f) - _e755));
o_1 = _e787;
let _e788 = max(_e755, 0.001f);
let _e790 = (_e787 / vec2(_e788));
let _e791 = (_e790 - vec2<f32>(0.45f, -0.2f));
let _e796 = step(0f, _e740);
let _e802 = o_1[0u];
param_196 = (0.012f - abs(_e802));
param_197 = _e598;
let _e805 = hmIn_f((&param_196), (&param_197));
let _e810 = mix((mix((_e728 * (1f - ((0.35f * smoothstep(-0.1f, 0f, _e740)) * step(_e740, 0f)))), (((_e603 * _e613) * 1.15f) * (0.9f + (0.2f * _e768))), vec3(_e774)) * (1f - ((0.4f * exp((-3f * dot(_e791, _e791)))) * _e796))), (vec3<f32>(0.4f, 0.26f, 0.16f) * _e613), vec3(((_e805 * _e796) * step(_e740, 0.04f))));
let _e811 = dot(_e790, _e790);
phi_6488_ = _e810;
if ((_e811 < 1.2f) && (_e755 > 0f)) {
let _e820 = vec3<f32>(_e790.x, _e790.y, sqrt(max((1f - _e811), 0f)));
n_2 = _e820;
let _e822 = given.uTravel;
let _e827 = n_2[0u];
let _e829 = n_2[2u];
let _e832 = (atan2(_e827, (_e829 + 0.0001f)) + ((_e822 * 0.02f) + (_e749 * 9f)));
let _e834 = n_2[1u];
param_198 = (vec2<f32>((_e832 * 1.7f), (_e834 * 3f)) + vec2((_e749 * 40f)));
let _e842 = noise_ff((&param_198));
param_199 = (vec2<f32>((_e832 * 5f), (_e834 * 7.5f)) + vec2((_e749 * 20f)));
let _e849 = noise_ff((&param_199));
let _e852 = ((_e842 + (0.5f * _e849)) - 0.75f);
let _e853 = hmPaper;
let _e858 = given.uKind[i32((_e749 * 4.9f))];
param_200 = _e858;
param_201 = 1.1f;
let _e859 = hmRich_f((&param_200), (&param_201));
param_202 = _e852;
param_203 = 0.04f;
let _e861 = hmIn_f((&param_202), (&param_203));
let _e865 = hmInk;
param_204 = _e852;
param_205 = 0.012f;
param_206 = 0.05f;
let _e866 = hmLn_f((&param_204), (&param_205), (&param_206));
param_207 = (1f - sqrt(_e811));
param_208 = (_e598 / _e788);
let _e884 = hmIn_f((&param_207), (&param_208));
phi_6488_ = mix(_e810, (mix(mix((_e853 * mix(vec3<f32>(0.6f, 0.74f, 0.76f), mix(vec3<f32>(0.95f, 0.76f, 0.58f), _e859, vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(_e861))), _e865, vec3((0.7f * _e866))), vec3<f32>(0.95f, 0.93f, 0.9f), vec3(step(fract((_e749 * 51f)), 0.25f))) * (_e613 * (0.25f + (0.85f * smoothstep(-0.6f, 1f, dot(_e820, vec3<f32>(-0.55f, 0.55f, 0.62f))))))), vec3(_e884));
}
let _e888 = phi_6488_;
local_18 = _e888;
continue;
} else {
break;
}
continuing {
let _e1209 = local_18;
phi_6485_ = _e1209;
phi_6482_ = (_e730 + 1i);
}
}
let _e1216 = local_20;
phi_6483_ = _e1216;
}
let _e891 = phi_6483_;
let _e892 = hmKey;
let _e896 = hmFill;
let _e900 = (*R);
let _e907 = (*p_9)[1u];
let _e911 = (0.2f / (-0.06499998f - min(_e907, (_e597 + -0.25899997f))));
let _e912 = (*p_9)[0u];
w_2 = vec2<f32>((_e912 * _e911), _e911);
let _e916 = w_2[1u];
let _e917 = (_e916 * 2.3f);
let _e918 = fract(_e917);
let _e919 = floor(_e917);
param_209 = (_e919 + 4f);
let _e921 = hash11_f((&param_209));
let _e926 = w_2[0u];
let _e930 = w_2[1u];
param_210 = vec2<f32>(((_e926 * 2.5f) + (_e919 * 7f)), (_e930 * 40f));
let _e933 = noise_ff((&param_210));
let _e944 = hmKey;
let _e945 = (*p_9);
param_211 = (_e945 - vec2<f32>(-0.75f, -0.35f));
param_212 = 0.9f;
let _e947 = hmGlow_f((&param_211), (&param_212));
let _e951 = hmFill;
let _e953 = ((_e944 * (0.4f + (0.56f * _e947))) + (_e951 * 0.5f));
let _e955 = (*p_9);
let _e956 = (*foot);
let _e959 = (*R);
let _e961 = (*R);
param_213 = -0.12f;
let _e970 = rot_f((&param_213));
let _e971 = (*p_9);
let _e972 = (*fit);
let _e979 = ((_e970 * ((_e971 - vec2<f32>(mix(-0.16f, -0.44f, _e972), -0.405f)) * vec2<f32>(1f, 2.5f))) * vec2<f32>(3.2258065f, 3.2258065f)).yx;
lz = _e979;
param_214 = (_e979 - vec2<f32>(-0.03f, 0.02f));
let _e981 = hmLeaf_f((&param_214));
let _e987 = lz[0u];
let _e990 = lz[1u];
let _e996 = lz[1u];
param_215 = _e979;
let _e999 = hmLeaf_f((&param_215));
param_216 = _e999;
param_217 = (7f / _e596);
let _e1001 = hmIn_f((&param_216), (&param_217));
(*ask) = vec4<f32>((4.4505897f + ((_e987 * 1.5708f) / max(cos((_e990 * 1.5708f)), 0.05f))), (_e996 * 1.5708f), (8f / _e596), _e1001);
(*waits) = (_e953 * 0.95f);
let _e1004 = (*p_9)[1u];
param_218 = (-0.265f - _e1004);
param_219 = _e598;
let _e1006 = hmIn_f((&param_218), (&param_219));
let _e1009 = (*p_9)[1u];
let _e1011 = abs((_e1009 - -0.265f));
let _e1018 = (*p_9);
let _e1019 = (*fit);
let _e1022 = (_e1018 - vec2<f32>(mix(-0.2f, -0.7f, _e1019), -0.29f));
g_1 = _e1022;
param_220 = -0.5f;
let _e1031 = rot_f((&param_220));
bq = (_e1031 * (_e1022 - vec2<f32>(0f, 0.05f)));
let _e1036 = bq[0u];
let _e1042 = bq[0u];
let _e1046 = bq[1u];
param_221 = min((0.008f - abs(_e1042)), (0.11f - abs((_e1046 - 0.1f))));
param_222 = _e598;
let _e1051 = hmIn_f((&param_221), (&param_222));
let _e1055 = g_1[1u];
let _e1061 = (0.066f + (0.012f * sin(clamp(((_e1055 + 0.06f) * 24f), 0f, 3.14f))));
let _e1063 = g_1[0u];
let _e1064 = (_e1063 / _e1061);
let _e1068 = length(((_e1022 - vec2<f32>(0f, 0.068f)) / vec2<f32>(_e1061, 0.016f)));
let _e1069 = g_1[0u];
let _e1072 = g_1[1u];
let _e1080 = g_1[1u];
let _e1089 = (_e1064 + 0.5f);
param_223 = (0.85f - _e1068);
param_224 = 0.2f;
let _e1097 = hmIn_f((&param_223), (&param_224));
param_225 = min((_e1061 - abs(_e1069)), min(((_e1072 + 0.066f) + (0.016f * sqrt(max((1f - (_e1064 * _e1064)), 0f)))), (0.07f - _e1080)));
param_226 = _e598;
let _e1101 = hmIn_f((&param_225), (&param_226));
param_227 = (1f - _e1068);
param_228 = 0.2f;
let _e1103 = hmIn_f((&param_227), (&param_228));
let _e1107 = (*p_9);
let _e1108 = (*foot);
f_2 = ((_e1107 - _e1108) * vec2<f32>(6.6666665f, 29.411762f));
let _e1111 = (vec3<f32>(0.4f, 0.26f, 0.16f) * _e613);
let _e1113 = f_2[0u];
let _e1119 = f_2[0u];
let _e1121 = f_2[1u];
let _e1122 = f_2[1u];
let _e1128 = (20f / _e596);
param_229 = (1f - length(vec2<f32>(_e1119, (_e1121 - clamp(_e1122, 0f, 0.75f)))));
param_230 = _e1128;
let _e1129 = hmIn_f((&param_229), (&param_230));
let _e1132 = f_2[1u];
f_2[1u] = (_e1132 - 0.75f);
let _e1134 = f_2;
param_231 = (1f - length(_e1134));
param_232 = _e1128;
let _e1144 = hmIn_f((&param_231), (&param_232));
let _e1147 = (*foot);
let _e1148 = (_e1147 + vec2<f32>(0f, 0.025f));
let _e1149 = (*pole);
let _e1151 = normalize((_e1149 - _e1148));
ax = _e1151;
let _e1152 = (*p_9);
let _e1153 = (_e1152 - _e1148);
let _e1154 = dot(_e1153, _e1151);
let _e1156 = ax[1u];
let _e1158 = ax[0u];
let _e1161 = dot(_e1153, vec2<f32>(_e1156, -(_e1158)));
let _e1167 = (0.013f + (0.008f * exp(((-(_e1154) * _e1154) * 400f))));
param_233 = (_e1167 - abs(_e1161));
param_234 = _e597;
let _e1177 = hmIn_f((&param_233), (&param_234));
param_235 = _e1154;
param_236 = _e597;
let _e1178 = hmIn_f((&param_235), (&param_236));
let _e1180 = (*pole);
let _e1187 = mix(mix(mix(mix(mix(((mix(_e891, ((((((_e603 * (0.9f + (0.16f * _e921))) * (0.9f + (0.2f * _e933))) * (1f - (0.45f * (1f - smoothstep(0f, 0.035f, min(_e918, (1f - _e918))))))) * _e953) * (0.45f + (0.55f * smoothstep(0.2f, 1.3f, length((((_e955 - _e956) - vec2<f32>(0.17f, 0f)) / vec2<f32>((_e959 * 0.95f), (_e961 * 0.24f)))))))) * (1f - (0.4f * smoothstep(-0.05f, 0.03f, _e981)))), vec3(_e1006)) * (1f - (0.25f * exp((_e1011 * -60f))))) * (1f - (0.45f * (1f - smoothstep(0.1f, 1.2f, length(((_e1022 - vec2<f32>(0.06f, -0.06f)) * vec2<f32>(7.692308f, 38.461536f)))))))), ((vec3<f32>(0.55f, 0.36f, 0.2f) * _e613) * (0.6f + (0.6f * (1f - smoothstep(-0.008f, 0.008f, _e1036))))), vec3(_e1051)), (mix(((vec3<f32>(0.36f, 0.43f, 0.42f) * (0.25f + (0.9f * (1f - smoothstep(-0.7f, 0.9f, _e1064))))) + vec3((0.3f * exp(((-49f * _e1089) * _e1089))))), vec3<f32>(0.16f, 0.12f, 0.09f), vec3(_e1097)) * _e613), vec3(max(_e1101, _e1103))), (_e1111 * (0.35f + (0.7f * (1f - smoothstep(-0.9f, 0.9f, _e1113))))), vec3(_e1129)), (_e1111 * (1.2f + (0.1f * sin((length((_e1134 - vec2<f32>(0.3f, 0.1f))) * 22f))))), vec3(_e1144)), ((_e1111 * 1.2f) * (0.3f + (0.9f * (1f - smoothstep(-0.8f, 0.9f, (_e1161 / _e1167)))))), vec3(((_e1177 * _e1178) * step(_e1154, (length((_e1180 - _e1148)) + 0.05f)))));
phi_6486_ = _e1187;
if (_e725 < 0f) {
let _e1190 = max(-(_e725), 0f);
let _e1197 = (*ask)[3u];
(*ask)[3u] = (_e1197 * (1f - _e1190));
phi_6486_ = mix(_e1187, ((_e602 * ((_e892 * (0.22f + (0.5f * _e606))) + (_e896 * 0.35f))) * (1f - (0.35f * smoothstep(0.2f, 1f, (_e619 / (_e900 * 2.4f)))))), vec3(clamp((_e1190 * 1.2f), 0f, 1f)));
}
let _e1200 = phi_6486_;
return _e1200;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_237: vec3<f32>;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: f32;
var ask_1: vec4<f32>;
var L: vec3<f32>;
var param_241: f32;
var A: vec3<f32>;
var pole_1: vec2<f32>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: f32;
var param_247: vec4<f32>;
var param_248: vec3<f32>;
var param_249: bool;
var param_250: f32;
var param_251: f32;
var n_3: vec3<f32>;
var g_2: vec2<f32>;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var q_3: vec3<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: vec2<f32>;
var param_269: f32;
var param_270: f32;
var param_271: vec3<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var slip: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var w_3: vec3<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: vec3<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var phi_6489_: f32;
var phi_6536_: mat3x3<f32>;
var phi_6518_: vec3<f32>;
var phi_6511_: vec3<f32>;
var phi_6495_: vec2<f32>;
var phi_6492_: f32;
var phi_6490_: f32;
var phi_6543_: f32;
var phi_6532_: f32;
var phi_6528_: f32;
var phi_6524_: vec3<f32>;
var phi_6557_: vec3<f32>;
var phi_6542_: f32;
var phi_6531_: f32;
var phi_6527_: f32;
var phi_6523_: vec3<f32>;
var phi_6509_: vec3<f32>;
var phi_6501_: vec3<f32>;
var phi_6551_: vec3<f32>;
var phi_6514_: vec3<f32>;
var phi_6502_: i32;
var phi_6579_: vec3<f32>;
var phi_6602_: vec3<f32>;
var phi_6586_: vec3<f32>;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var phi_6576_: vec3<f32>;
var phi_6575_: vec3<f32>;
var phi_6548_: f32;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
var phi_6560_: f32;
var phi_6564_: vec3<f32>;
var phi_6577_: vec3<f32>;
var phi_6578_: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
let _e578 = given.uVar;
let _e579 = (_e578 > 0.5f);
let _e582 = given.uOwn[0i];
let _e588 = given.uRes[0u];
let _e592 = given.uRes[1u];
let _e594 = smoothstep(0.2f, 0.75f, ((0.5f * _e588) / _e592));
param_237 = vec3<f32>(0.96f, 0.91f, 0.79f);
param_238 = vec3<f32>(0.13f, 0.2f, 0.34f);
param_239 = vec3<f32>(0.78f, 0.6f, 0.4f);
let _e597 = given.uOwn[1i];
param_240 = _e597;
let _e598 = hmTri_f((&param_237), (&param_238), (&param_239), (&param_240));
hmPaper = _e598;
hmInk = mix(vec3<f32>(0.17f, 0.12f, 0.1f), vec3<f32>(0.93f, 0.85f, 0.66f), vec3(smoothstep(0.3f, 0.7f, -(_e597))));
let _e603 = vec3(max(-(_e582), 0f));
let _e605 = vec3(max(_e582, 0f));
let _e608 = given.uLevel;
hmKey = (mix(mix(vec3<f32>(0.92f, 0.93f, 0.94f), vec3<f32>(0.9f, 0.612f, 0.342f), _e603), vec3<f32>(1.1f, 1.07f, 1f), _e605) * (0.96f + (0.07f * _e608)));
hmFill = mix(mix(vec3<f32>(0.38f, 0.4f, 0.43f), vec3<f32>(0.12f, 0.11f, 0.16f), _e603), vec3<f32>(0.45f, 0.45f, 0.45f), _e605);
let _e614 = hmKey;
ask_1 = vec4<f32>(0f, 0f, 0f, 0f);
let _e616 = given.uLoop;
let _e621 = ((6.2831855f * _e616) - (0.028f * sin((75.398224f * _e616))));
if _e579 {
let _e624 = given.uOwn[4i];
let _e631 = given.uSpace;
hmO = ((vec3<f32>(0.1f, -2.9f, 4.3f) * (((0.92f * exp2((0.5f * _e624))) * mix(1.25f, 1f, _e594)) * (0.98f + (0.04f * _e631)))) + vec3<f32>(0.12f, 0f, 0f));
let _e639 = given.uOwn[7i];
let _e641 = max(-(_e639), 0f);
let _e643 = hmO;
let _e645 = normalize((vec3<f32>(0f, -0.06f, 0f) - _e643));
let _e647 = normalize(cross(_e645, vec3<f32>(0f, 0f, 1f)));
let _e651 = (*p_10)[0u];
let _e655 = (*p_10)[1u];
hmD = normalize((((_e645 * 1.6f) + (_e647 * _e651)) + (cross(_e647, _e645) * _e655)));
L = vec3<f32>(-0.71346605f, 0.099092506f, 0.6936475f);
param_241 = ((0.3f + (0.1f * _e624)) * (1f - _e641));
let _e662 = rot_f((&param_241));
if (_e639 < 0f) {
let _e667 = hmO[1u];
hmO[1u] = (_e667 + ((1.749f * _e641) * _e641));
}
let _e669 = hmO;
let _e671 = (_e662 * _e669.xy);
hmO[0u] = _e671.x;
hmO[1u] = _e671.y;
let _e676 = hmD;
let _e678 = (_e662 * _e676.xy);
hmD[0u] = _e678.x;
hmD[1u] = _e678.y;
let _e683 = L;
let _e685 = (_e662 * _e683.xy);
L[0u] = _e685.x;
L[1u] = _e685.y;
let _e691 = hmO[2u];
let _e694 = hmD[2u];
hmT = (-(_e691) / min(_e694, -0.05f));
let _e697 = hmT;
let _e700 = L;
hmL = _e700;
phi_6536_ = mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, 1f, 0f), vec3<f32>(0f, 0f, 1f));
phi_6518_ = vec3<f32>(0f, 0f, 0f);
phi_6511_ = vec3<f32>();
phi_6495_ = vec2<f32>(0f, 0f);
phi_6492_ = 2f;
phi_6490_ = (_e697 / (1.6f * _e592));
} else {
A = vec3<f32>(-0.30076793f, 0.9323806f, -0.20051196f);
let _e702 = A[2u];
let _e705 = normalize((vec3<f32>(0f, 0f, 1f) - (vec3<f32>(-0.30076793f, 0.9323806f, -0.20051196f) * _e702)));
let _e708 = given.uOwn[4i];
let _e715 = given.uSpace;
let _e718 = (((0.45f * exp2((-0.5f * _e708))) * mix(0.54f, 1f, _e594)) * (1.02f - (0.04f * _e715)));
let _e723 = vec2<f32>((0.16f * _e594), (0.11f + (0.1f * max(_e708, 0f))));
let _e726 = (_e723 - ((vec2<f32>(-0.30076793f, 0.9323806f) * _e718) * 0.97f));
pole_1 = _e726;
let _e727 = (*p_10);
let _e730 = ((_e727 - _e723) / vec2(_e718));
let _e731 = length(_e730);
let _e734 = cross(vec3<f32>(-0.30076793f, 0.9323806f, -0.20051196f), _e705);
let _e742 = transpose(mat3x3<f32>(_e705, _e734, vec3<f32>(-0.30076793f, 0.9323806f, -0.20051196f)));
let _e744 = given.uTime;
let _e750 = normalize(vec3<f32>((-0.62f + (0.06f * sin((_e744 * 0.05f)))), 0.5f, 0.72f));
L = _e750;
hmL = (_e742 * _e750);
hmO = (_e742 * vec3<f32>(_e730.x, _e730.y, 2.5f));
hmD = (_e742 * vec3<f32>(0f, 0f, -1f));
if (_e731 < 1f) {
phi_6489_ = (2.5f - sqrt((1f - (_e731 * _e731))));
} else {
phi_6489_ = 9f;
}
let _e763 = phi_6489_;
hmT = _e763;
let _e765 = pole_1[0u];
let _e768 = (*p_10);
param_242 = _e768;
param_243 = vec2<f32>((_e765 + 0.02f), -0.435f);
param_244 = _e726;
param_245 = _e718;
param_246 = _e594;
let _e769 = hmRoom_f((&param_242), (&param_243), (&param_244), (&param_245), (&param_246), (&param_247), (&param_248));
let _e770 = param_247;
ask_1 = _e770;
let _e771 = param_248;
phi_6536_ = _e742;
phi_6518_ = _e771;
phi_6511_ = _e769;
phi_6495_ = _e730;
phi_6492_ = _e731;
phi_6490_ = (1f / (_e718 * _e592));
}
let _e773 = phi_6536_;
let _e775 = phi_6518_;
let _e777 = phi_6511_;
let _e779 = phi_6495_;
let _e781 = phi_6492_;
let _e783 = phi_6490_;
let _e784 = hmO;
let _e785 = hmD;
let _e786 = hmT;
hmP = (_e784 + (_e785 * _e786));
param_249 = _e579;
param_250 = _e621;
param_251 = _e783;
hmLeaves_f((&param_249), (&param_250), (&param_251));
n_3 = vec3<f32>(0f, 0f, 1f);
if _e579 {
let _e789 = hmP;
let _e790 = _e789.xy;
g_2 = _e790;
let _e791 = (*p_10);
param_252 = (_e791 - vec2<f32>(-0.45f, 0.2f));
param_253 = 1.1f;
let _e793 = hmGlow_f((&param_252), (&param_253));
let _e796 = (_e614 * (0.7f + (0.62f * _e793)));
param_254 = vec3<f32>(0.085f, 0.2f, 0.14f);
param_255 = vec3<f32>(0.3f, 0.05f, 0.08f);
param_256 = vec3<f32>(0.55f, 0.5f, 0.41f);
let _e799 = given.uOwn[5i];
param_257 = _e799;
let _e800 = hmTri_f((&param_254), (&param_255), (&param_256), (&param_257));
let _e802 = g_2[0u];
let _e806 = g_2[1u];
let _e813 = ((sin((_e802 * 220f)) * sin((_e806 * 220f))) * exp((_e783 * -120f)));
param_258 = 0.6f;
let _e814 = rot_f((&param_258));
param_259 = ((_e814 * _e790) * vec2<f32>(90f, 30f));
let _e817 = noise_ff((&param_259));
param_260 = (_e790 * 1.3f);
let _e824 = noise_ff((&param_260));
let _e831 = given.uOwn[7i];
let _e835 = g_2[1u];
param_261 = _e835;
param_262 = 0.006f;
param_263 = _e783;
let _e836 = hmLn_f((&param_261), (&param_262), (&param_263));
let _e843 = hmShade;
let _e846 = hmFill;
let _e847 = hmShade;
phi_6557_ = _e796;
phi_6542_ = 0f;
phi_6531_ = 0f;
phi_6527_ = 1f;
phi_6523_ = vec3<f32>(1f, 1f, 1f);
phi_6509_ = (mix((_e800 * (((1f + (0.22f * (_e817 - 0.5f))) + (0.2f * _e813)) + (0.36f * (_e824 - 0.5f)))), vec3<f32>(0.8f, 0.8f, 0.74f), vec3((((0.5f * (1f - abs(_e831))) * _e836) * (0.7f + (0.5f * _e813))))) * ((_e796 * mix(0.36f, 0.95f, _e843)) + (_e846 * mix(0.35f, 0.6f, _e847))));
} else {
phi_6543_ = 0f;
phi_6532_ = 0f;
phi_6528_ = 1f;
phi_6524_ = vec3<f32>(1f, 1f, 1f);
if (_e781 < 1f) {
n_3 = vec3<f32>(_e779.x, _e779.y, sqrt((1f - (_e781 * _e781))));
let _e859 = hmP;
q_3 = _e859;
let _e861 = q_3[2u];
let _e863 = asin(clamp(_e861, -1f, 1f));
let _e865 = q_3[1u];
let _e867 = q_3[0u];
let _e869 = atan2(_e865, (_e867 + 0.0000001f));
let _e870 = (_e869 + _e621);
let _e872 = floor((_e870 * 1.9098593f));
let _e875 = (((_e872 + 0.5f) * 0.5235988f) - _e621);
let _e879 = (_e872 - (floor((_e872 / 12f)) * 12f));
let _e880 = (_e869 - _e875);
let _e882 = max(cos(_e863), 0.02f);
let _e884 = n_3[2u];
let _e886 = (_e783 / max(_e884, 0.15f));
let _e889 = ((0.2617994f - abs(_e880)) * _e882);
param_264 = _e875;
param_265 = _e879;
let _e890 = hmState_f((&param_264), (&param_265));
param_266 = (_e890.x + _e863);
param_267 = _e886;
let _e893 = hmIn_f((&param_266), (&param_267));
param_268 = vec2<f32>(floor((_e863 * 9f)), _e879);
let _e898 = hash21_f((&param_268));
param_269 = ((_e889 - 0.0016f) - (0.002f * _e898));
param_270 = _e886;
let _e901 = hmIn_f((&param_269), (&param_270));
let _e902 = (_e893 * _e901);
param_271 = (_e859 * 14f);
let _e904 = noise_f((&param_271));
param_272 = _e863;
param_273 = _e870;
param_274 = _e882;
param_275 = 0.002f;
param_276 = _e886;
let _e912 = hmNet_f((&param_272), (&param_273), (&param_274), (&param_275), (&param_276));
param_277 = _e889;
param_278 = 0.0025f;
param_279 = _e886;
let _e913 = hmLn_f((&param_277), (&param_278), (&param_279));
param_280 = vec2<f32>(_e879, 5f);
let _e923 = hash22_f((&param_280));
slip = ((_e923 - vec2<f32>(0.5f, 0.5f)) * 0.02f);
param_281 = vec2<f32>((_e880 * 30f), ((_e863 * 12f) + (_e879 * 3f)));
let _e931 = noise_ff((&param_281));
let _e937 = slip[0u];
let _e940 = slip[1u];
let _e942 = hmCov;
ask_1 = vec4<f32>(((((_e879 + 0.5f) * 0.5235988f) + _e880) + _e937), (_e863 + _e940), _e886, (_e902 * step(_e942, 0.995f)));
phi_6543_ = (_e931 - 0.5f);
phi_6532_ = _e902;
phi_6528_ = _e889;
phi_6524_ = (((vec3<f32>(0.99f, 0.975f, 0.94f) * (1f - ((0.07f * _e904) * _e904))) * (1f - (0.3f * _e893))) * (1f - ((0.36f * max(_e912, (1.6f * _e913))) * (0.5f + (0.5f * _e904)))));
}
let _e947 = phi_6543_;
let _e949 = phi_6532_;
let _e951 = phi_6528_;
let _e953 = phi_6524_;
phi_6557_ = _e614;
phi_6542_ = _e947;
phi_6531_ = _e949;
phi_6527_ = _e951;
phi_6523_ = _e953;
phi_6509_ = _e777;
}
let _e955 = phi_6557_;
let _e957 = phi_6542_;
let _e959 = phi_6531_;
let _e961 = phi_6527_;
let _e963 = phi_6523_;
let _e965 = phi_6509_;
let _e966 = hmNn;
let _e967 = hmD;
let _e969 = (dot(_e966, _e967) < 0f);
if _e969 {
let _e970 = hmNn;
phi_6501_ = _e970;
} else {
let _e971 = hmNn;
phi_6501_ = -(_e971);
}
let _e974 = phi_6501_;
let _e975 = hmPaper;
let _e978 = ask_1[3u];
phi_6551_ = (_e975 * 0.95f);
phi_6514_ = vec3<f32>(1f, 1f, 1f);
phi_6502_ = select(1i, 0i, (_e978 > 0f));
loop {
let _e982 = phi_6551_;
let _e984 = phi_6514_;
let _e986 = phi_6502_;
local_21 = _e984;
local_22 = _e984;
local_23 = _e982;
local_24 = _e982;
let _e987 = hmCov;
if (_e986 < select(1i, 2i, ((_e987 > 0f) && _e969))) {
let _e992 = (_e986 == 0i);
if _e992 {
let _e993 = ask_1;
phi_6579_ = _e993.xyz;
} else {
let _e995 = hmLon;
let _e996 = hmX;
let _e997 = hmPh;
let _e1002 = hmPh;
let _e1003 = hmSide;
let _e1005 = hmD;
phi_6579_ = vec3<f32>((_e995 + (_e996 / max(cos(_e997), 0.04f))), (_e1002 * _e1003), (_e783 / max(abs(dot(_e974, _e1005)), 0.07f)));
}
let _e1012 = phi_6579_;
w_3 = _e1012;
let _e1014 = w_3[0u];
param_282 = _e1014;
let _e1016 = w_3[1u];
param_283 = _e1016;
let _e1018 = w_3[2u];
param_284 = _e1018;
let _e1019 = hmPrint_f((&param_282), (&param_283), (&param_284));
if _e992 {
phi_6602_ = _e982;
phi_6586_ = _e1019;
} else {
phi_6602_ = _e1019;
phi_6586_ = _e984;
}
let _e1021 = phi_6602_;
let _e1023 = phi_6586_;
local_25 = _e1021;
local_26 = _e1023;
continue;
} else {
break;
}
continuing {
let _e1245 = local_25;
phi_6551_ = _e1245;
let _e1248 = local_26;
phi_6514_ = _e1248;
phi_6502_ = (_e986 + 1i);
}
}
let _e1027 = given.uKind[4i];
param_285 = _e1027;
param_286 = 1.4f;
let _e1028 = hmRich_f((&param_285), (&param_286));
phi_6575_ = _e965;
if !(_e579) {
if (_e781 < 1f) {
let _e1041 = local_21;
let _e1044 = mix(_e963, (_e1041 * ((1f - (0.16f * exp((_e961 * -120f)))) - (0.08f * exp((_e961 * -26f))))), vec3(_e959));
let _e1045 = hmP;
let _e1050 = given.uHits;
let _e1056 = given.uOwn[4i];
let _e1060 = ((length((_e1045 - (_e773 * vec3<f32>(0.1f, -0.3f, 0.95f)))) - (1.1f * (1f - _e1050))) * (5f - (2.6f * max(_e1056, 0f))));
let _e1071 = hmKey;
let _e1072 = n_3;
let _e1073 = L;
let _e1078 = hmShade;
let _e1081 = hmFill;
let _e1083 = n_3[1u];
let _e1087 = hmShade;
let _e1102 = given.uMic;
let _e1110 = hmKey;
let _e1112 = hmShade;
param_287 = (1f - _e781);
param_288 = _e783;
let _e1116 = hmIn_f((&param_287), (&param_288));
phi_6576_ = mix(_e965, ((mix(_e1044, ((_e1044 * 0.5f) + (_e1028 * 0.5f)), vec3(((0.75f * _e1050) * exp((-(_e1060) * _e1060))))) * ((((_e1071 * smoothstep(-0.45f, 1f, dot(_e1072, _e1073))) * 0.92f) * mix(0.58f, 1f, _e1078)) + ((_e1081 * (0.8f + (0.25f * _e1083))) * mix(0.88f, 1f, _e1087)))) + ((_e1110 * (((_e959 * pow(clamp((dot(_e1072, normalize((_e1073 + vec3<f32>(0f, 0f, 1f)))) + (0.01f * _e957)), 0f, 1f), 26f)) * ((0.16f + (0.12f * _e608)) + (0.25f * _e1102))) * (0.8f + (0.8f * _e957)))) * _e1112)), vec3(_e1116));
} else {
let _e1120 = local_22;
let _e1122 = ask_1[3u];
phi_6576_ = mix(_e965, (_e1120 * _e775), vec3(_e1122));
}
let _e1126 = phi_6576_;
phi_6575_ = _e1126;
}
let _e1128 = phi_6575_;
let _e1129 = hmCov;
phi_6578_ = _e1128;
if (_e1129 > 0f) {
let _e1131 = hmPh;
let _e1134 = hmX;
let _e1136 = ((0.2617994f * cos(_e1131)) - abs(_e1134));
let _e1137 = hmL;
let _e1138 = dot(_e974, _e1137);
if _e579 {
let _e1140 = hmNn[2u];
phi_6548_ = smoothstep(0.02f, 0.3f, (1f - _e1140));
} else {
phi_6548_ = 1f;
}
let _e1144 = phi_6548_;
let _e1146 = local_23;
let _e1151 = given.uHits;
let _e1153 = hmHang;
let _e1157 = local_24;
if _e579 {
let _e1166 = hmShade;
phi_6560_ = mix(((_e1166 * 0.5f) + 0.5f), 1f, (0.55f * _e1144));
} else {
phi_6560_ = 1f;
}
let _e1172 = phi_6560_;
let _e1174 = hmFill;
let _e1177 = (((_e955 * ((0.9f * smoothstep(-0.45f, 1f, _e1138)) + (0.34f * clamp(-(_e1138), 0f, 1f)))) * _e1172) + (_e1174 * select(0.85f, 0.6f, _e579)));
phi_6564_ = _e1177;
if !(_e969) {
let _e1180 = hmFill;
phi_6564_ = max(_e1177, ((_e955 * 0.46f) + (_e1180 * 0.5f)));
}
let _e1185 = phi_6564_;
let _e1203 = (((mix(_e1157, ((_e1146 * 0.45f) + (_e1028 * 0.55f)), vec3(((0.8f * _e1151) * _e1153))) * _e1185) * (1f - (0.15f * exp((_e1136 * -60f))))) + ((_e955 * (0.05f + (0.2f * _e1144))) * exp((-(max(_e1136, 0f)) / ((1.2f * _e783) + 0.004f)))));
phi_6577_ = _e1203;
if _e969 {
let _e1205 = given.uMic;
let _e1209 = hmL;
let _e1210 = hmD;
phi_6577_ = (_e1203 + ((_e955 * (0.12f + (0.3f * _e1205))) * pow(clamp(dot(_e974, normalize((_e1209 - _e1210))), 0f, 1f), 20f)));
}
let _e1219 = phi_6577_;
let _e1220 = hmCov;
phi_6578_ = mix(_e1128, _e1219, vec3(_e1220));
}
let _e1224 = phi_6578_;
return _e1224;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_289: f32;
var phi_6606_: f32;
let _e519 = given.uStand[0u];
param_289 = _e519;
let _e520 = rot_f((&param_289));
let _e521 = (*p_11);
(*p_11) = (_e520 * _e521);
let _e525 = given.uBend[0u];
if (_e525 > 1.5f) {
let _e527 = (6.2831855f / _e525);
let _e528 = (*p_11);
let _e529 = length(_e528);
if (_e529 > 0.00001f) {
let _e532 = (*p_11)[1u];
let _e534 = (*p_11)[0u];
phi_6606_ = atan2(_e532, _e534);
} else {
phi_6606_ = 0f;
}
let _e537 = phi_6606_;
let _e544 = abs(((_e537 - (floor((_e537 / _e527)) * _e527)) - (3.1415927f / _e525)));
(*p_11) = (vec2<f32>(cos(_e544), sin(_e544)) * _e529);
}
let _e551 = given.uBend[1u];
let _e553 = (*p_11);
let _e554 = (*p_11);
let _e559 = (*p_11);
(*p_11) = (_e559 * max(0.2f, (1f + ((0.55f * _e551) * dot(_e553, _e554)))));
let _e563 = given.uBend[2u];
let _e566 = (*p_11)[1u];
let _e569 = given.uTime;
let _e573 = (*p_11)[1u];
let _e581 = (*p_11)[0u];
let _e586 = (*p_11)[0u];
let _e595 = (*p_11);
(*p_11) = (_e595 + (vec2<f32>((sin(((_e566 * 9f) + (_e569 * 0.53f))) + (0.6f * sin(((_e573 * 21f) - (_e569 * 0.71f))))), (sin(((_e581 * 8f) - (_e569 * 0.47f))) + (0.6f * sin(((_e586 * 19f) + (_e569 * 0.67f)))))) * (0.02f * _e563)));
let _e597 = (*p_11);
let _e600 = given.uStand[3u];
let _e604 = given.uStand;
return ((_e597 / vec2(_e600)) + _e604.yz);
}
fn main_1() {
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var param_293: vec2<f32>;
var param_294: vec3<f32>;
var param_295: f32;
var param_296: vec3<f32>;
var param_297: vec2<f32>;
var phi_6336_: vec2<f32>;
var phi_6337_: vec3<f32>;
let _e524 = gl_FragCoord_1[0u];
let _e527 = given.uRes[1u];
let _e529 = gl_FragCoord_1[1u];
let _e531 = gl_FragCoord_1;
let _e536 = vec4<f32>(_e524, (_e527 - _e529), _e531.z, _e531.w).xy;
let _e538 = given.uRes;
let _e542 = ((_e536 - (_e538 * 0.5f)) / vec2(_e527));
let _e544 = given.uSize;
let _e547 = (_e542 / vec2((0.5f + _e544)));
let _e549 = given.uWorld;
let _e550 = (_e549 > 0.5f);
phi_6336_ = _e547;
if _e550 {
param_290 = _e547;
let _e551 = worldStand_f((&param_290));
phi_6336_ = _e551;
}
let _e553 = phi_6336_;
param_291 = _e553;
let _e554 = render_f((&param_291));
let _e555 = max(_e554, vec3<f32>(0f, 0f, 0f));
phi_6337_ = _e555;
if _e550 {
param_292 = _e555;
param_293 = _e542;
let _e556 = worldColour_f((&param_292), (&param_293));
phi_6337_ = _e556;
}
let _e558 = phi_6337_;
param_294 = _e558;
let _e560 = given.uHue;
param_295 = _e560;
let _e561 = hueShift_f((&param_294), (&param_295));
param_296 = _e561;
let _e562 = grade_f((&param_296));
let _e564 = given.uTime;
param_297 = (_e536 + vec2((fract(_e564) * 91.7f)));
let _e569 = hash21_f((&param_297));
let _e574 = clamp((_e562 + vec3(((_e569 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e574.x, _e574.y, _e574.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
