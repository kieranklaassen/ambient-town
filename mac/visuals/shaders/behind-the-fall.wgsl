const table_0: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.06f, 0.4f, 0.24f, 0.48f), vec4<f32>(-0.42f, 0.22f, 0.36f, 0.28f), vec4<f32>(0.8f, 0.46f, 0.27f, 0.18f), vec4<f32>(0.29f, 0.15f, -0.01f, 0.06f), vec4<f32>(-0.98f, 0.42f, 0.52f, 0f));
const table_1: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.01f, 0.022f, -0.1f, 0.235f), vec4<f32>(-0.32f, 0.036f, -0.2f, 0.35f), vec4<f32>(0.44f, 0.034f, -0.2f, 0.235f), vec4<f32>(0.245f, 0.024f, -0.27f, -0.04f), vec4<f32>(-0.65f, 0.066f, -0.33f, 0.6f));
const table_2: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.05f, 0.5f, 0.275f, 0.34f), vec4<f32>(-0.45f, 0.34f, 0.3f, 0.24f), vec4<f32>(0.86f, 0.46f, 0.3f, 0.16f), vec4<f32>(0.42f, 0.26f, 0.262f, 0.22f), vec4<f32>(-1.02f, 0.4f, 0.335f, 0.06f));
const table_3: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.06f, 0.04f, -0.2f, 0.272f), vec4<f32>(-0.36f, 0.026f, -0.23f, 0.296f), vec4<f32>(0.71f, 0.05f, -0.24f, 0.296f), vec4<f32>(0.36f, 0.018f, -0.22f, 0.258f), vec4<f32>(-0.72f, 0.034f, -0.26f, 0.33f));
const table_4: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.16f, 0.2f, 0.3f, 0.46f), vec4<f32>(-0.22f, 0.15f, 0.12f, 0.32f), vec4<f32>(0.64f, 0.26f, 0.2f, 0.14f), vec4<f32>(0.2f, 0.12f, -0.06f, 0.2f), vec4<f32>(-0.66f, 0.28f, 0.24f, 0.04f));
const table_5: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.14f, 0.016f, -0.4f, 0.295f), vec4<f32>(-0.2f, 0.02f, -0.44f, 0.115f), vec4<f32>(0.54f, 0.026f, -0.52f, 0.19f), vec4<f32>(0.17f, 0.014f, -0.52f, -0.07f), vec4<f32>(-0.56f, 0.034f, -0.6f, 0.23f));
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
var<private> bfSun: vec3<f32>;
var<private> bfSky: vec3<f32>;
var<private> bfGreen: vec3<f32>;
var<private> bfNight: f32;
var<private> bfWin: f32;
var<private> bfStone: vec3<f32>;
var<private> bfPx: f32;
var<private> bfCc: f32;
var<private> bfPh: f32;
var<private> bfFlow: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e503 = (*p);
(*p) = fract((_e503 * vec2<f32>(105.354f, 406.228f)));
let _e506 = (*p);
let _e507 = (*p);
let _e510 = (*p);
(*p) = (_e510 + vec2(dot(_e506, (_e507 + vec2<f32>(47.04f, 47.04f)))));
let _e514 = (*p)[0u];
let _e516 = (*p)[1u];
return fract((_e514 * _e516));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e503 = (*c);
let _e511 = (*c)[2u];
let _e515 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e503.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e515)) * _e511);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e505 = (*c_1);
let _e510 = (*c_1);
let _e516 = (*c_1)[2u];
let _e518 = (*c_1)[1u];
let _e521 = mix(vec4<f32>(_e505.z, _e505.y, -1f, 0.6666667f), vec4<f32>(_e510.y, _e510.z, 0f, -0.33333334f), vec4(step(_e516, _e518)));
q = _e521;
let _e524 = (*c_1)[0u];
let _e529 = (*c_1)[0u];
let _e534 = q[0u];
let _e535 = (*c_1)[0u];
r = mix(vec4<f32>(_e521.x, _e521.y, _e521.w, _e524), vec4<f32>(_e529, _e521.y, _e521.z, _e521.x), vec4(step(_e534, _e535)));
let _e540 = r[0u];
let _e542 = r[3u];
let _e544 = r[1u];
let _e546 = (_e540 - min(_e542, _e544));
let _e548 = r[2u];
let _e549 = r[3u];
let _e550 = r[1u];
let _e557 = r[0u];
let _e560 = r[0u];
return vec3<f32>(abs((_e548 + ((_e549 - _e550) / ((6f * _e546) + 0.000001f)))), (_e546 / (_e557 + 0.000001f)), _e560);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6295_: bool;
let _e507 = given.uCalm;
let _e508 = (_e507 <= 0f);
phi_6295_ = _e508;
if _e508 {
let _e510 = given.uPull;
phi_6295_ = (_e510 <= 0f);
}
let _e513 = phi_6295_;
if _e513 {
let _e514 = (*c_2);
return _e514;
}
let _e515 = (*c_2);
param = _e515;
let _e516 = gradeToHsv_f((&param));
h = _e516;
let _e518 = given.uArcMid;
let _e520 = given.uArcWide;
let _e522 = h[0u];
let _e530 = h[1u];
let _e533 = h[2u];
param_1 = vec3<f32>(fract((_e518 + (_e520 * sin((6.2831855f * (_e522 - 0.32f)))))), (_e530 * 0.9f), _e533);
let _e535 = gradeToRgb_f((&param_1));
let _e536 = (*c_2);
let _e538 = given.uPull;
(*c_2) = mix(_e536, _e535, vec3(_e538));
let _e541 = (*c_2);
let _e543 = (*c_2);
(*c_2) = mix(_e543, vec3(dot(_e541, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e507));
let _e547 = min(_e507, 0.5f);
let _e548 = (*c_2);
return ((_e548 * (1f - (0.2f * _e547))) + vec3((0.024f * _e547)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e504 = (*turn);
let _e505 = (_e504 * 6.2831855f);
let _e506 = cos(_e505);
let _e507 = (*c_3);
let _e509 = (*c_3);
let _e514 = (*c_3);
return (((_e507 * _e506) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e509) * sin(_e505))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e514)) * (1f - _e506)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e503 = (*c_4);
return dot(_e503, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6733_: f32;
var phi_6734_: vec3<f32>;
var phi_6735_: f32;
let _e507 = (*c_5);
let _e511 = given.uTouch[0u];
(*c_5) = (min(_e507, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e511)));
let _e515 = (*c_5);
let _e518 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e515, vec3((1f + (select(1.1f, 0.7f, (_e518 < 0f)) * _e518)))), vec3<f32>(0f, 0f, 0f));
let _e526 = (*c_5);
param_2 = _e526;
let _e527 = worldLight_f((&param_2));
let _e530 = given.uTouch[3u];
phi_6733_ = _e527;
if (_e530 > 0f) {
let _e532 = (*c_5);
(*c_5) = max((_e532 + vec3((_e530 * (1f - (2f * min(_e527, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e540 = (*c_5);
param_3 = _e540;
let _e541 = worldLight_f((&param_3));
phi_6733_ = _e541;
}
let _e543 = phi_6733_;
let _e545 = given.uToned;
if (_e545 > 0f) {
let _e547 = clamp(_e543, 0f, 1f);
if (_e547 < 0.5f) {
let _e551 = given.uTones[0i];
let _e554 = given.uTones[1i];
phi_6734_ = mix(_e551, _e554, vec3(smoothstep(0f, 0.5f, _e547)));
} else {
let _e560 = given.uTones[1i];
let _e563 = given.uTones[2i];
phi_6734_ = mix(_e560, _e563, vec3(smoothstep(0.5f, 1f, _e547)));
}
let _e568 = phi_6734_;
let _e569 = (*c_5);
(*c_5) = mix(_e569, _e568, vec3(_e545));
}
let _e572 = (*c_5);
param_4 = _e572;
let _e573 = worldLight_f((&param_4));
let _e575 = (*c_5);
let _e578 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e573), _e575, vec3((1f + (select(1.2f, 1f, (_e578 < 0f)) * _e578)))), vec3<f32>(0f, 0f, 0f));
let _e588 = given.uMist[3u];
if (_e588 > 0f) {
let _e591 = (*p_1)[1u];
let _e593 = clamp((0.5f + _e591), 0f, 1f);
let _e595 = given.uMistFrom;
if (_e595 < 0f) {
phi_6735_ = mix(1f, (1f - _e593), -(_e595));
} else {
phi_6735_ = mix(1f, _e593, _e595);
}
let _e602 = phi_6735_;
let _e603 = (*c_5);
let _e605 = given.uMist;
(*c_5) = mix(_e603, _e605.xyz, vec3(clamp((_e588 * mix(1f, (1.4f * _e602), abs(_e595))), 0f, 1f)));
}
let _e614 = (*c_5);
let _e616 = given.uEdge;
let _e617 = (*p_1);
return (_e614 * (1f - (_e616 * smoothstep(0.3f, 1.05f, length((_e617 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e503 = (*light);
(*light) = max(_e503, vec3<f32>(0f, 0f, 0f));
let _e505 = (*light);
let _e506 = (*light);
let _e510 = (*light);
(*light) = ((_e505 * (vec3<f32>(1f, 1f, 1f) + (_e506 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e510));
let _e513 = (*light);
return pow(_e513, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bfN_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e509 = (*p_2);
let _e510 = floor(_e509);
i = _e510;
let _e511 = (*p_2);
let _e512 = (_e511 - _e510);
f = ((_e512 * _e512) * (vec2<f32>(3f, 3f) - (_e512 * 2f)));
let _e518 = i[1u];
let _e522 = (_e518 - (floor((_e518 / 89f)) * 89f));
let _e523 = i[1u];
let _e524 = (_e523 + 1f);
let _e528 = (_e524 - (floor((_e524 / 89f)) * 89f));
let _e530 = i[0u];
param_5 = vec2<f32>(_e530, _e522);
let _e532 = hash21_f((&param_5));
let _e533 = i[0u];
param_6 = vec2<f32>((_e533 + 1f), _e522);
let _e536 = hash21_f((&param_6));
let _e538 = f[0u];
let _e540 = i[0u];
param_7 = vec2<f32>(_e540, _e528);
let _e542 = hash21_f((&param_7));
let _e543 = i[0u];
param_8 = vec2<f32>((_e543 + 1f), _e528);
let _e546 = hash21_f((&param_8));
let _e547 = f[0u];
let _e550 = f[1u];
return mix(mix(_e532, _e536, _e538), mix(_e542, _e546, _e547), _e550);
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e503 = (*x);
let _e505 = (clamp(_e503, 0f, 1f) * 15f);
let _e507 = i32(floor(_e505));
let _e510 = given.uBands[_e507];
let _e515 = given.uBands[min((_e507 + 1i), 15i)];
return mix(_e510, _e515, fract(_e505));
}
fn bfKc_f(k: ptr<function, i32>) -> vec3<f32> {
let _e503 = (*k);
let _e506 = given.uKind[_e503];
return (((_e506 * _e506) * 1.3f) + (_e506 * 0.1f));
}
fn bfLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_6467_: f32;
var phi_6468_: f32;
var phi_6469_: f32;
var phi_6470_: f32;
let _e503 = (*k_1);
if (_e503 == 0i) {
let _e506 = given.uDrone;
phi_6470_ = _e506;
} else {
let _e507 = (*k_1);
if (_e507 == 1i) {
let _e510 = given.uPad;
phi_6469_ = _e510;
} else {
let _e511 = (*k_1);
if (_e511 == 2i) {
let _e514 = given.uTexture;
phi_6468_ = _e514;
} else {
let _e515 = (*k_1);
if (_e515 == 3i) {
let _e518 = given.uPhrase;
phi_6467_ = _e518;
} else {
let _e520 = given.uHits;
phi_6467_ = _e520;
}
let _e522 = phi_6467_;
phi_6468_ = _e522;
}
let _e524 = phi_6468_;
phi_6469_ = _e524;
}
let _e526 = phi_6469_;
phi_6470_ = _e526;
}
let _e528 = phi_6470_;
return _e528;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e503 = (*n);
return fract((sin((_e503 * 127.1f)) * 43758.547f));
}
fn bfS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e505 = (*x_1);
let _e506 = (*a);
let _e508 = (*b);
let _e509 = (*a);
(*x_1) = clamp(((_e505 - _e506) / (_e508 - _e509)), 0f, 1f);
let _e513 = (*x_1);
let _e514 = (*x_1);
let _e516 = (*x_1);
return ((_e513 * _e514) * (3f - (2f * _e516)));
}
fn bfIn_f(d: ptr<function, f32>, a_1: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
let _e507 = (*a_1);
let _e509 = (*a_1);
param_9 = _e509;
param_10 = -(_e507);
let _e510 = (*d);
param_11 = _e510;
let _e511 = bfS_f((&param_9), (&param_10), (&param_11));
return _e511;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e508 = (*p_3);
let _e509 = floor(_e508);
let _e510 = (*p_3);
let _e511 = fract(_e510);
f_1 = ((_e511 * _e511) * (vec2<f32>(3f, 3f) - (_e511 * 2f)));
param_12 = _e509;
let _e516 = hash21_f((&param_12));
param_13 = (_e509 + vec2<f32>(1f, 0f));
let _e518 = hash21_f((&param_13));
let _e520 = f_1[0u];
param_14 = (_e509 + vec2<f32>(0f, 1f));
let _e523 = hash21_f((&param_14));
param_15 = (_e509 + vec2<f32>(1f, 1f));
let _e525 = hash21_f((&param_15));
let _e526 = f_1[0u];
let _e529 = f_1[1u];
return mix(mix(_e516, _e518, _e520), mix(_e523, _e525, _e526), _e529);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_354_: bool;
var phi_361_: bool;
var phi_368_: bool;
let _e504 = (*uv)[0u];
let _e505 = (_e504 < 0f);
phi_354_ = _e505;
if !(_e505) {
let _e507 = (*uv)[0u];
phi_354_ = (_e507 > 1f);
}
let _e510 = phi_354_;
phi_361_ = _e510;
if !(_e510) {
let _e513 = (*uv)[1u];
phi_361_ = (_e513 < 0f);
}
let _e516 = phi_361_;
phi_368_ = _e516;
if !(_e516) {
let _e519 = (*uv)[1u];
phi_368_ = (_e519 > 1f);
}
let _e522 = phi_368_;
if _e522 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e523 = (*uv);
let _e524 = textureSample(uMapT, uMapS, _e523);
return _e524;
}
fn bfG_f(x_2: ptr<function, f32>) -> f32 {
let _e503 = (*x_2);
let _e505 = (*x_2);
return exp((-(_e503) * _e505));
}
fn bfMix_f(o: ptr<function, f32>, lo: ptr<function, vec3<f32>>, mid: ptr<function, vec3<f32>>, hi: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_6471_: vec3<f32>;
let _e506 = (*o);
if (_e506 < 0f) {
let _e508 = (*mid);
let _e509 = (*lo);
let _e510 = (*o);
phi_6471_ = mix(_e508, _e509, vec3(-(_e510)));
} else {
let _e514 = (*mid);
let _e515 = (*hi);
let _e516 = (*o);
phi_6471_ = mix(_e514, _e515, vec3(_e516));
}
let _e520 = phi_6471_;
return _e520;
}
fn bfMix1_f(o_1: ptr<function, f32>, lo_1: ptr<function, f32>, mid_1: ptr<function, f32>, hi_1: ptr<function, f32>) -> f32 {
var phi_6472_: f32;
let _e506 = (*o_1);
if (_e506 < 0f) {
let _e508 = (*mid_1);
let _e509 = (*lo_1);
let _e510 = (*o_1);
phi_6472_ = mix(_e508, _e509, -(_e510));
} else {
let _e513 = (*mid_1);
let _e514 = (*hi_1);
let _e515 = (*o_1);
phi_6472_ = mix(_e513, _e514, _e515);
}
let _e518 = phi_6472_;
return _e518;
}
fn bfFive_f(p0_: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var p_4: vec2<f32>;
var param_20: f32;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var c_6: vec4<f32>;
var f_2: vec4<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: i32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: i32;
var param_81: f32;
var q_1: vec2<f32>;
var a1_: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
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
var param_108: f32;
var b2_: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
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
var param_125: i32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: vec2<f32>;
var aq: vec2<f32>;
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
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var h_1: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var t: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: vec2<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var phi_6604_: f32;
var phi_6603_: f32;
var phi_6597_: f32;
var phi_6598_: vec3<f32>;
var phi_6596_: f32;
var phi_6595_: i32;
var phi_6620_: f32;
var phi_6617_: f32;
var phi_6618_: f32;
var phi_6643_: f32;
var phi_6622_: f32;
var phi_6657_: f32;
var phi_6634_: i32;
var phi_6635_: i32;
var phi_6636_: i32;
var phi_6648_: f32;
var phi_6647_: f32;
var phi_6646_: f32;
var phi_6654_: vec3<f32>;
var phi_6689_: vec3<f32>;
var phi_6667_: f32;
var phi_6688_: vec3<f32>;
var phi_6666_: f32;
var phi_6677_: f32;
var phi_6711_: vec3<f32>;
var phi_6710_: f32;
var local: f32;
var local_1: vec3<f32>;
var phi_6599_: vec3<f32>;
var phi_6605_: vec3<f32>;
var phi_6608_: vec3<f32>;
var phi_6606_: f32;
var phi_6612_: f32;
var phi_6611_: f32;
var phi_6609_: i32;
var phi_6730_: f32;
var phi_6729_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var phi_6613_: vec3<f32>;
let _e682 = given.uOwn[3i];
param_16 = _e682;
param_17 = 1.3f;
param_18 = 1f;
param_19 = 0.62f;
let _e683 = bfMix1_f((&param_16), (&param_17), (&param_18), (&param_19));
let _e684 = bfPx;
let _e685 = (_e684 * _e683);
bfPx = _e685;
let _e689 = vec2<f32>(0.1f, (-0.12f - (0.2f * max(_e682, 0f))));
let _e690 = (*p0_);
p_4 = (((_e690 - _e689) * _e683) + _e689);
let _e694 = bfSun;
let _e695 = (_e694 * vec3<f32>(0.95f, 0.98f, 1.1f));
let _e698 = given.uOwn[1i];
param_20 = _e698;
param_21 = vec3<f32>(0.03f, 0.05f, 0.12f);
param_22 = vec3<f32>(0.5f, 0.6f, 0.66f);
param_23 = vec3<f32>(0.5f, 0.36f, 0.4f);
let _e699 = bfMix_f((&param_20), (&param_21), (&param_22), (&param_23));
let _e702 = given.uLevel;
let _e706 = given.uPad;
let _e710 = given.uTone;
let _e713 = (mix(_e699, _e695, vec3<f32>(0.5f, 0.5f, 0.5f)) * (((1.2f + (0.25f * _e702)) + (0.2f * _e706)) + (0.1f * _e710)));
let _e715 = given.uLoop;
let _e717 = sin((6.2831855f * _e715));
let _e721 = p_4[0u];
let _e724 = given.uCue;
param_24 = (((_e721 + 1f) - (2.2f * (1f - _e724))) * 3f);
let _e729 = bfG_f((&param_24));
let _e730 = (_e729 * _e724);
let _e734 = p_4[1u];
let _e735 = p_4[0u];
param_25 = -0.1f;
param_26 = 0.7f;
param_27 = (_e734 + (0.15f * _e735));
let _e738 = bfS_f((&param_25), (&param_26), (&param_27));
let _e742 = (*p0_)[0u];
let _e746 = (*p0_)[1u];
param_28 = vec2<f32>(((_e742 * 0.56179774f) + 0.5f), (0.5f - _e746));
let _e749 = piece_f((&param_28));
let _e750 = _e749.xyz;
let _e755 = p_4[0u];
let _e758 = given.uTime;
let _e761 = p_4[1u];
param_29 = vec2<f32>(((_e755 * 2.2f) - (_e758 * 0.01f)), ((_e761 * 5f) + (_e758 * 0.006f)));
let _e766 = noise_f((&param_29));
let _e768 = p_4[0u];
let _e772 = p_4[1u];
param_30 = vec2<f32>(((_e768 * 6f) + (_e758 * 0.012f)), (_e772 * 13f));
let _e775 = noise_f((&param_30));
let _e777 = ((_e766 * 0.6f) + (_e775 * 0.4f));
let _e780 = given.uOwn[4i];
param_31 = _e780;
param_32 = -0.14f;
param_33 = 0f;
param_34 = 0.22f;
let _e781 = bfMix1_f((&param_31), (&param_32), (&param_33), (&param_34));
let _e783 = given.uDrone;
let _e787 = given.uTexture;
let _e790 = bfCc;
let _e795 = given.uOwn[2i];
let _e800 = given.uOwn[7i];
let _e801 = -(_e800);
let _e805 = max(_e800, 0f);
let _e807 = ((((((_e781 + (0.05f * _e783)) + (0.04f * _e787)) - (0.07f * _e790)) + (0.08f * _e795)) - (0.13f * max(_e801, 0f))) - (0.06f * _e805));
let _e808 = p_4[1u];
let _e809 = (_e800 < 0f);
phi_6603_ = 0f;
if _e809 {
let _e810 = mix(-0.95f, -0.235f, _e801);
let _e811 = p_4[1u];
let _e812 = (_e810 - _e811);
phi_6604_ = 0f;
if (_e812 > 0f) {
param_35 = 0f;
param_36 = 0.004f;
param_37 = _e812;
let _e814 = bfS_f((&param_35), (&param_36), (&param_37));
let _e815 = p_4[0u];
param_38 = vec2<f32>(((_e815 * 7f) / (_e812 + 0.12f)), ((5f / (_e812 + 0.05f)) + (_e758 * 0.1f)));
let _e824 = noise_f((&param_38));
let _e825 = (_e824 - 0.5f);
let _e827 = p_4[1u];
p_4[1u] = (((2f * _e810) - _e827) + (_e825 * (0.012f + (0.1f * _e812))));
let _e835 = p_4[0u];
p_4[0u] = (_e835 + ((_e825 * 0.02f) * _e812));
phi_6604_ = _e814;
}
let _e838 = phi_6604_;
phi_6603_ = _e838;
}
let _e840 = phi_6603_;
let _e841 = (0.6f * _e805);
param_39 = -0.05f;
param_40 = 0.12f;
let _e843 = p_4[0u];
param_41 = _e843;
let _e844 = bfS_f((&param_39), (&param_40), (&param_41));
param_42 = 0.35f;
param_43 = 1f;
let _e847 = p_4[0u];
param_44 = _e847;
let _e848 = bfS_f((&param_42), (&param_43), (&param_44));
let _e851 = p_4[0u];
let _e856 = p_4[0u];
param_45 = vec2<f32>((_e856 * 11f), 2f);
let _e859 = noise_f((&param_45));
let _e863 = p_4[0u];
param_46 = vec2<f32>((_e863 * 80f), 6f);
let _e866 = noise_f((&param_46));
let _e868 = ((((((-0.4f - _e841) + (0.05f * _e844)) + (0.22f * _e848)) - (0.5f * max((-0.02f - _e851), 0f))) + (0.025f * (_e859 - 0.5f))) + (0.014f * _e866));
let _e870 = (2f * _e685);
param_47 = (_e808 - _e868);
param_48 = _e870;
let _e871 = bfIn_f((&param_47), (&param_48));
let _e874 = (_e777 - 0.5f);
let _e876 = ((-0.24f + _e807) + (0.3f * _e874));
param_49 = (_e876 + 0.1f);
param_50 = (_e876 - 0.16f);
let _e879 = p_4[1u];
param_51 = _e879;
let _e880 = bfS_f((&param_49), (&param_50), (&param_51));
phi_6597_ = (1f - _e871);
if (_e880 > 0.99f) {
phi_6597_ = 0f;
}
let _e883 = phi_6597_;
phi_6598_ = vec3<f32>(0f, 0f, 0f);
phi_6596_ = _e883;
phi_6595_ = 4i;
loop {
let _e885 = phi_6598_;
let _e887 = phi_6596_;
let _e889 = phi_6595_;
local = _e887;
local_1 = _e885;
if ((_e889 >= 0i) && (_e887 > 0.004f)) {
let _e894 = table_0[_e889];
c_6 = _e894;
let _e896 = table_1[_e889];
f_2 = _e896;
let _e899 = given.uOwn[6i];
if (_e899 < 0f) {
let _e901 = c_6;
let _e903 = table_2[_e889];
let _e905 = vec4(-(_e899));
c_6 = mix(_e901, _e903, _e905);
let _e907 = f_2;
let _e909 = table_3[_e889];
f_2 = mix(_e907, _e909, _e905);
}
let _e911 = (_e800 > 0f);
if _e911 {
let _e912 = c_6;
let _e914 = table_4[_e889];
let _e915 = vec4(_e800);
c_6 = mix(_e912, _e914, _e915);
let _e917 = f_2;
let _e919 = table_5[_e889];
f_2 = mix(_e917, _e919, _e915);
}
let _e922 = c_6[2u];
let _e924 = p_4[0u];
let _e926 = c_6[0u];
let _e930 = c_6[1u];
let _e936 = p_4[1u];
if (((_e922 + 0.14f) - (6f * max(((abs((_e924 - _e926)) - _e930) - 0.04f), 0f))) < _e936) {
phi_6711_ = _e885;
phi_6710_ = _e887;
continue;
}
let _e938 = f32(_e889);
let _e939 = p_4[0u];
let _e940 = p_4[1u];
let _e942 = (_e938 * 5f);
param_52 = vec2<f32>(((_e940 * 7f) + _e942), _e938);
let _e945 = noise_f((&param_52));
let _e949 = p_4[1u];
param_53 = vec2<f32>((_e949 * 34f), _e938);
let _e952 = noise_f((&param_53));
let _e955 = ((_e939 + (0.06f * (_e945 - 0.5f))) + (0.018f * (_e952 - 0.5f)));
let _e956 = c_6[0u];
let _e959 = c_6[1u];
param_54 = vec2<f32>(((_e955 * 6f) + (_e938 * 13f)), _e938);
let _e966 = noise_f((&param_54));
let _e968 = c_6[3u];
let _e969 = mix(34f, 80f, _e968);
let _e970 = p_4[0u];
let _e973 = ((_e970 * _e969) + (_e966 * 5f));
let _e980 = p_4[0u];
let _e982 = f_2[0u];
let _e986 = f_2[1u];
param_55 = 0.4f;
param_56 = 2f;
param_57 = (abs((_e980 - _e982)) / _e986);
let _e988 = bfS_f((&param_55), (&param_56), (&param_57));
let _e989 = c_6[2u];
let _e996 = p_4[1u];
let _e997 = (((_e989 - (6f * max((abs((_e955 - _e956)) - _e959), 0f))) + ((_e988 * 0.16f) * (_e966 - 0.5f))) - _e996);
phi_6620_ = _e997;
if (_e997 < 0.2f) {
param_58 = 0.2f;
param_59 = 0.1f;
param_60 = _e997;
let _e1000 = bfS_f((&param_58), (&param_59), (&param_60));
param_61 = vec2<f32>((_e955 * 23f), (_e938 + 4f));
let _e1005 = noise_f((&param_61));
phi_6620_ = (_e997 + (((_e988 * 0.04f) * _e1000) * (_e1005 - 0.5f)));
}
let _e1010 = phi_6620_;
let _e1011 = (_e899 > 0f);
phi_6643_ = 0f;
phi_6622_ = _e1010;
if _e1011 {
let _e1012 = p_4[0u];
let _e1013 = c_6[3u];
let _e1018 = p_4[1u];
let _e1022 = (((_e1012 * mix(46f, 78f, _e1013)) + (_e938 * 3.7f)) + (0.12f * sin((_e1018 * 15f))));
let _e1023 = fract(_e1022);
param_62 = (floor(_e1022) + (_e938 * 17f));
let _e1027 = hash11_f((&param_62));
if (_e1023 < 0.42f) {
phi_6618_ = (0.62f + (0.3f * _e1027));
} else {
if (_e1023 < 0.75f) {
phi_6617_ = (0.34f + (0.2f * _e1027));
} else {
phi_6617_ = (0.05f + (0.1f * _e1027));
}
let _e1037 = phi_6617_;
phi_6618_ = _e1037;
}
let _e1039 = phi_6618_;
let _e1040 = p_4[1u];
param_63 = 0f;
param_64 = 0.12f;
param_65 = abs((fract(((_e1040 * 13f) + (_e1027 * 7f))) - 0.5f));
let _e1047 = bfS_f((&param_63), (&param_64), (&param_65));
param_66 = 0f;
param_67 = 0.12f;
param_68 = min(_e1023, (1f - _e1023));
let _e1053 = bfS_f((&param_66), (&param_67), (&param_68));
phi_6643_ = ((_e1039 * (0.6f + (0.4f * _e1047))) * (0.45f + (0.55f * _e1053)));
phi_6622_ = (_e1010 - ((_e899 * _e988) * (((0.1f * _e1027) * _e1027) - 0.02f)));
}
let _e1064 = phi_6643_;
let _e1066 = phi_6622_;
param_69 = (floor(_e973) + (_e938 * 31f));
let _e1072 = hash11_f((&param_69));
param_70 = (-(_e1066) - (((((_e988 * max(0f, (1f - (2.4f * abs((fract(_e973) - 0.5f)))))) * _e1072) * 1.6f) / _e969) * (1f - (0.6f * max(_e899, 0f)))));
param_71 = _e870;
let _e1081 = bfIn_f((&param_70), (&param_71));
let _e1082 = (_e1081 * _e887);
if (_e1082 <= 0f) {
phi_6711_ = _e885;
phi_6710_ = _e887;
continue;
}
phi_6657_ = 1f;
if _e911 {
let _e1084 = c_6[0u];
let _e1086 = c_6[1u];
let _e1088 = ((_e955 - _e1084) / (_e1086 + 0.02f));
let _e1089 = c_6[2u];
let _e1090 = c_6[1u];
param_72 = vec2<f32>(((_e955 * 9f) + _e942), _e938);
let _e1101 = noise_f((&param_72));
param_73 = vec2<f32>((_e955 * 34f), (_e938 + 2f));
let _e1109 = noise_f((&param_73));
let _e1112 = p_4[1u];
param_74 = (((_e1089 - ((0.05f + ((1.05f * _e1090) * sqrt(max((1f - (_e1088 * _e1088)), 0f)))) * (0.75f + (0.5f * _e1101)))) - (0.09f * _e1109)) - _e1112);
param_75 = _e870;
let _e1114 = bfIn_f((&param_74), (&param_75));
phi_6657_ = mix(1f, _e1114, _e800);
}
let _e1117 = phi_6657_;
let _e1118 = (_e889 == 0i);
if _e1118 {
phi_6636_ = 3i;
} else {
if (_e889 == 1i) {
phi_6635_ = 1i;
} else {
if (_e889 == 2i) {
phi_6634_ = 4i;
} else {
phi_6634_ = select(0i, 2i, (_e889 == 3i));
}
let _e1124 = phi_6634_;
phi_6635_ = _e1124;
}
let _e1126 = phi_6635_;
phi_6636_ = _e1126;
}
let _e1128 = phi_6636_;
param_76 = _e1128;
let _e1129 = bfLv_f((&param_76));
let _e1131 = f_2[2u];
let _e1134 = ((_e1131 + (0.16f * _e874)) + _e807);
param_77 = (_e1134 + 0.2f);
param_78 = (_e1134 - 0.02f);
let _e1137 = p_4[1u];
param_79 = _e1137;
let _e1138 = bfS_f((&param_77), (&param_78), (&param_79));
let _e1139 = c_6[3u];
let _e1141 = given.uSpace;
let _e1148 = clamp(max((_e1139 * ((0.85f + (0.3f * _e1141)) + (1.5f * _e807))), _e1138), 0f, 1f);
param_80 = _e1128;
let _e1152 = bfKc_f((&param_80));
let _e1155 = p_4[0u];
let _e1156 = f_2[0u];
param_81 = ((_e1155 - _e1156) * 6f);
let _e1159 = bfG_f((&param_81));
phi_6688_ = vec3<f32>(0f, 0f, 0f);
phi_6666_ = 0f;
if (_e1148 < 0.995f) {
let _e1164 = p_4;
let _e1165 = c_6[3u];
let _e1170 = ((_e1164 * mix(1.25f, 2f, _e1165)) + vec2((_e938 * 7.3f)));
q_1 = _e1170;
a1_ = (_e1170 * vec2<f32>(9f, 2.4f));
let _e1174 = q_1[1u];
let _e1177 = q_1[0u];
let _e1185 = a1_[0u];
a1_[0u] = (_e1185 + (0.3f * sin(((_e1174 * 9f) + (3f * sin((_e1177 * 5f)))))));
let _e1187 = a1_;
param_82 = _e1187;
let _e1188 = noise_f((&param_82));
let _e1190 = ((_e1170 * vec2<f32>(27f, 7f)) + vec2(_e1188));
param_83 = _e1190;
let _e1191 = noise_f((&param_83));
let _e1192 = a1_;
param_84 = (_e1192 + vec2<f32>(0.35f, 0.1f));
let _e1194 = noise_f((&param_84));
param_85 = (_e1190 + vec2<f32>(0.35f, 0.1f));
let _e1199 = noise_f((&param_85));
param_86 = (_e1170 * vec2<f32>(80f, 34f));
let _e1204 = noise_f((&param_86));
let _e1207 = (((0.4f + (1.9f * (_e1194 - _e1188))) + (1.1f * (_e1199 - _e1191))) + (0.4f * (_e1204 - 0.5f)));
param_87 = 0f;
param_88 = 0.18f;
param_89 = abs((_e1188 - 0.5f));
let _e1210 = bfS_f((&param_87), (&param_88), (&param_89));
param_90 = 0f;
param_91 = 0.14f;
param_92 = abs((_e1191 - 0.5f));
let _e1213 = bfS_f((&param_90), (&param_91), (&param_92));
let _e1216 = (_e1210 * (0.5f + (0.5f * _e1213)));
param_93 = (_e1170 * vec2<f32>(7f, 22f));
let _e1218 = noise_f((&param_93));
param_94 = 0.52f;
param_95 = 0.68f;
param_96 = ((_e1218 * 0.6f) + (0.4f * _e1191));
let _e1222 = bfS_f((&param_94), (&param_95), (&param_96));
param_97 = 0.07f;
param_98 = 0.01f;
param_99 = (_e1066 - (0.05f * _e1191));
let _e1225 = bfS_f((&param_97), (&param_98), (&param_99));
let _e1226 = (_e1222 + _e1225);
phi_6648_ = _e1226;
phi_6647_ = _e1216;
phi_6646_ = _e1207;
if _e1011 {
phi_6648_ = (_e1226 * (1f - (0.75f * _e899)));
phi_6647_ = mix(_e1216, (0.35f + (0.65f * _e1064)), _e899);
phi_6646_ = mix(_e1207, ((_e1064 * 1.5f) + (0.15f * _e1191)), _e899);
}
let _e1238 = phi_6648_;
let _e1240 = phi_6647_;
let _e1242 = phi_6646_;
let _e1243 = clamp(_e1242, 0f, 1f);
let _e1244 = p_4[0u];
param_100 = ((_e1244 - (-0.25f + (0.2f * _e717))) * 1.2f);
let _e1247 = bfG_f((&param_100));
let _e1258 = (((_e1243 * (0.5f + (0.8f * _e1247))) * (1f + (0.5f * _e706))) + ((1.6f * _e730) * clamp((_e1242 + 0.2f), 0f, 1f)));
let _e1259 = bfStone;
let _e1269 = bfGreen;
let _e1271 = bfWin;
let _e1280 = clamp(_e1238, 0f, 1f);
let _e1290 = given.uEnergy;
let _e1293 = (mix((((_e1259 * 2.8f) * ((_e699 * 0.18f) + ((_e695 * 1.25f) * _e1258))) * (0.15f + (0.85f * _e1240))), (mix((_e1269 * 0.8f), vec3<f32>(0.8f, 0.85f, 0.95f), vec3((_e1271 * 0.9f))) * ((_e699 * 0.22f) + ((_e695 * 0.9f) * _e1258))), vec3((_e1280 * 0.8f))) + (((((_e750 * _e750) * 0.9f) + (_e750 * 0.2f)) * ((0.5f * _e1280) + ((0.25f * _e1240) * _e1243))) * (0.5f + _e1290)));
let _e1295 = f_2[3u];
let _e1296 = p_4[1u];
let _e1297 = (_e1295 - _e1296);
let _e1300 = sqrt((max(_e1297, 0f) + 0.015f));
let _e1307 = bfFlow;
let _e1310 = clamp(((select(0.6f, 0.05f, ((_e889 == 2i) || (_e889 == 3i))) + (0.6f * _e1129)) + (_e1307 * 1.2f)), 0f, 1f);
let _e1311 = f_2[1u];
param_101 = 0.13f;
param_102 = 0.2f;
param_103 = (_e1297 + (0.02f * _e938));
let _e1318 = bfS_f((&param_101), (&param_102), (&param_103));
param_104 = ((0.5f + _e938) * 0.2f);
let _e1324 = band_f((&param_104));
param_105 = _e795;
param_106 = 0.5f;
param_107 = 1f;
param_108 = 1.7f;
let _e1328 = bfMix1_f((&param_105), (&param_106), (&param_107), (&param_108));
let _e1330 = p_4[0u];
let _e1331 = f_2[0u];
let _e1338 = (((_e1330 - _e1331) - (0.006f * sin(((_e1300 * 9f) + _e938)))) / (((_e1311 * (((0.55f + (0.3f * _e1310)) + (0.55f * _e1300)) + (0.35f * _e1318))) * (0.75f + (0.6f * _e1324))) * _e1328));
let _e1339 = abs(_e1338);
phi_6689_ = _e1293;
phi_6667_ = 0f;
if ((_e1339 < 1.6f) && (_e1297 > 0f)) {
let _e1347 = bfPh;
let _e1350 = vec2<f32>(((_e1338 * 3f) + (_e938 * 9f)), ((_e1300 * 3f) - (_e1347 * 2f)));
let _e1354 = bfPh;
b2_ = vec2<f32>(((_e1338 * 8.5f) + _e942), ((_e1300 * 4f) - (_e1354 * 2.7f)));
param_109 = _e1350;
let _e1358 = bfN_f((&param_109));
let _e1361 = b2_[0u];
b2_[0u] = (_e1361 + (_e1358 * 1.5f));
let _e1363 = b2_;
param_110 = _e1363;
let _e1364 = bfN_f((&param_110));
let _e1365 = b2_;
param_111 = (_e1365 + vec2<f32>(0.35f, 0f));
let _e1367 = bfN_f((&param_111));
param_112 = (_e1350 + vec2<f32>(0.3f, 0f));
let _e1371 = bfN_f((&param_112));
let _e1375 = (_e1364 - 0.5f);
param_113 = 1.15f;
param_114 = 0.6f;
param_115 = ((_e1339 + (0.5f * _e1375)) + (0.4f * (_e1358 - 0.5f)));
let _e1381 = bfS_f((&param_113), (&param_114), (&param_115));
param_116 = (0.95f - _e1310);
param_117 = (1.3f - _e1310);
param_118 = ((0.45f + (0.5f * _e1358)) + (0.4f * _e1364));
let _e1388 = bfS_f((&param_116), (&param_117), (&param_118));
param_119 = 0f;
param_120 = 0.006f;
param_121 = _e1297;
let _e1390 = bfS_f((&param_119), (&param_120), (&param_121));
let _e1391 = ((_e1381 * _e1388) * _e1390);
param_122 = 1.5f;
param_123 = 0.7f;
param_124 = _e1339;
let _e1392 = bfS_f((&param_122), (&param_123), (&param_124));
let _e1405 = mix((_e699 * 0.5f), ((_e695 * 1.5f) + (_e699 * 0.3f)), vec3(clamp(((0.5f + (0.4f * _e1375)) + ((1.1f * (_e1367 - _e1364)) + (0.8f * (_e1371 - _e1358)))), 0f, 1f)));
param_125 = _e1128;
let _e1407 = bfKc_f((&param_125));
let _e1416 = (mix(_e1405, ((_e1405 * 0.5f) + _e1407), vec3(((0.7f * _e1129) * (0.4f + (0.6f * _e1358))))) * (1f + _e730));
phi_6654_ = _e1416;
if _e1118 {
let _e1419 = given.uPhrase;
let _e1422 = bfPh;
param_126 = ((fract(((_e1300 * 0.8f) - (_e1422 * 0.6f))) - 0.5f) * 5f);
let _e1428 = bfG_f((&param_126));
phi_6654_ = (_e1416 + (((_e695 * 0.6f) * _e1419) * _e1428));
}
let _e1432 = phi_6654_;
let _e1434 = given.uKeys;
let _e1436 = given.uHigh;
param_127 = 0.7f;
param_128 = 0.9f;
param_129 = _e1364;
let _e1440 = bfS_f((&param_127), (&param_128), (&param_129));
phi_6689_ = mix((_e1293 * (1f - (0.6f * _e1392))), (_e1432 + ((_e695 * (_e1434 + (0.3f * _e1436))) * _e1440)), vec3(_e1391));
phi_6667_ = _e1391;
}
let _e1446 = phi_6689_;
let _e1448 = phi_6667_;
phi_6688_ = _e1446;
phi_6666_ = _e1448;
}
let _e1450 = phi_6688_;
let _e1452 = phi_6666_;
phi_6677_ = _e1082;
if _e911 {
phi_6677_ = (_e1082 * max(_e1117, _e1452));
}
let _e1456 = phi_6677_;
phi_6711_ = (_e885 + (mix(_e1450, mix((_e713 * (0.85f + (0.3f * _e777))), _e1152, vec3((((0.2f * _e1129) * _e1138) * _e1159))), vec3(_e1148)) * _e1456));
phi_6710_ = (_e887 - _e1456);
continue;
} else {
break;
}
continuing {
let _e1463 = phi_6711_;
let _e1465 = phi_6710_;
phi_6598_ = _e1463;
phi_6596_ = _e1465;
phi_6595_ = (_e889 - 1i);
}
}
let _e1468 = local;
let _e1471 = local_1;
let _e1472 = (_e1471 + (mix((_e713 * 1.25f), (_e699 * vec3<f32>(0.55f, 0.75f, 0.95f)), vec3(_e738)) * _e1468));
let _e1473 = p_4;
let _e1479 = ((_e1473 - vec2<f32>(0.44f, (-0.1f + (0.4f * max(_e780, 0f))))) * vec2<f32>(1f, 1.3f));
let _e1481 = given.uHits;
phi_6599_ = _e1472;
if (_e1481 > 0.01f) {
let _e1485 = given.uKind[4i];
let _e1489 = dot(_e1479, _e1479);
let _e1498 = p_4;
param_130 = ((_e1498 * 24f) + vec2<f32>(0f, (4f * _e1481)));
let _e1503 = noise_f((&param_130));
phi_6599_ = (_e1472 + ((((mix(vec3<f32>(1f, 1f, 1f), _e1485, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e1481) * 0.7f) * exp(((_e1489 * -90f) * (1f + (0.6f * min(_e682, 0f)))))) * (0.3f + _e1503)));
}
let _e1508 = phi_6599_;
let _e1512 = p_4[1u];
let _e1522 = p_4;
let _e1526 = (_e1522 - vec2<f32>((-0.11f + (0.02f * _e717)), -0.42f));
aq = _e1526;
let _e1530 = ((length((_e1526 * vec2<f32>(1f, 0.8f))) - 0.26f) * 38.461536f);
param_131 = 0.02f;
param_132 = 0.16f;
let _e1552 = aq[1u];
param_133 = _e1552;
let _e1553 = bfS_f((&param_131), (&param_132), (&param_133));
param_134 = 0.17f;
param_135 = -0.12f;
let _e1556 = aq[0u];
param_136 = _e1556;
let _e1557 = bfS_f((&param_134), (&param_135), (&param_136));
let _e1561 = bfNight;
let _e1566 = bfNight;
let _e1568 = bfWin;
let _e1572 = (mix(_e1508, ((_e713 * (0.75f + (0.5f * _e777))) * (0.8f + (0.5f * clamp((_e1512 + 0.6f), 0f, 1f)))), vec3(min((_e880 * 1.01f), 1f))) + ((((((clamp(vec3<f32>((1.3f - (abs((_e1530 - 0.75f)) * 1.5f)), (1.2f - (abs(_e1530) * 1.5f)), (1.3f - (abs((_e1530 + 0.75f)) * 1.5f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * (((0.14f + (0.12f * _e787)) + (0.12f * _e702)) + (0.4f * _e724))) * _e1553) * _e1557) * (0.3f + _e777)) * (0.4f + (0.6f * (1f - _e1561)))) * (1f - ((0.95f * _e1566) * _e1568))));
phi_6605_ = _e1572;
if _e809 {
let _e1578 = p_4[0u];
param_137 = vec2<f32>((_e1578 * 9f), (((4f / (_e808 + 1.2f)) + (_e808 * 60f)) + (_e758 * 0.07f)));
let _e1587 = noise_f((&param_137));
param_138 = 0.62f;
param_139 = 0.85f;
param_140 = _e1587;
let _e1588 = bfS_f((&param_138), (&param_139), (&param_140));
p_4[1u] = _e808;
phi_6605_ = ((_e1572 * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.42f, 0.34f, 0.28f) * _e840))) + ((((_e695 * _e840) * 0.1f) * _e1588) * (0.3f + _e702)));
}
let _e1594 = phi_6605_;
let _e1595 = bfStone;
let _e1597 = bfGreen;
let _e1599 = ((_e1595 * 0.25f) + (_e1597 * 0.22f));
phi_6608_ = _e1594;
if (_e871 > 0f) {
let _e1601 = p_4;
param_141 = (_e1601 * vec2<f32>(26f, 60f));
let _e1603 = noise_f((&param_141));
let _e1605 = p_4;
param_142 = (_e1605 * 90f);
let _e1607 = noise_f((&param_142));
let _e1612 = bfWin;
param_143 = 0.35f;
param_144 = 0.75f;
param_145 = _e777;
let _e1623 = bfS_f((&param_143), (&param_144), (&param_145));
let _e1625 = p_4[1u];
param_146 = 0.03f;
param_147 = 0.12f;
param_148 = (_e868 - _e1625);
let _e1627 = bfS_f((&param_146), (&param_147), (&param_148));
phi_6608_ = mix(_e1594, mix((mix((_e1599 * (0.5f + (((0.8f * _e1603) * _e1607) * 1.6f))), vec3<f32>(0.8f, 0.8f, 0.8f), vec3((_e1612 * 0.7f))) * ((_e699 * 0.3f) + (_e695 * 0.6f))), (_e713 * (0.5f + (0.7f * _e777))), vec3(((0.75f * _e1623) * _e1627))), vec3(_e871));
}
let _e1634 = phi_6608_;
let _e1635 = p_4;
let _e1638 = ((_e1635 - vec2<f32>(0.15f, -0.341f)) - (vec2<f32>(0.085f, 0.262f) * _e805));
h_1 = _e1638;
if (_e800 > 0f) {
phi_6606_ = abs((1f - (2f * _e800)));
} else {
phi_6606_ = 1f;
}
let _e1644 = phi_6606_;
let _e1646 = h_1[1u];
let _e1649 = h_1[0u];
let _e1651 = h_1[0u];
let _e1652 = ((0.06f * _e1649) * _e1651);
let _e1655 = ((_e1646 - 0.016f) + (_e1652 * 4f));
let _e1657 = given.uMic;
let _e1660 = bfNight;
let _e1662 = ((1f + (0.5f * _e1657)) + (0.3f * _e1660));
let _e1665 = ((_e699 * 0.5f) + _e695);
let _e1667 = h_1[0u];
let _e1670 = h_1[1u];
param_149 = max((abs(_e1667) - 0.034f), (abs(_e1670) - 0.024f));
param_150 = _e685;
let _e1674 = bfIn_f((&param_149), (&param_150));
let _e1679 = h_1[0u];
let _e1683 = h_1[1u];
param_151 = max((abs((_e1679 - 0.008f)) - 0.01f), (abs((_e1683 - 0.001f)) - 0.009f));
param_152 = _e685;
let _e1688 = bfIn_f((&param_151), (&param_152));
let _e1693 = bfWin;
let _e1699 = h_1[0u];
param_153 = max(-(_e1655), ((abs(_e1699) - 0.052f) + (_e1655 * 0.95f)));
param_154 = _e685;
let _e1705 = bfIn_f((&param_153), (&param_154));
param_155 = (_e1655 - 0.034f);
param_156 = _e685;
let _e1708 = bfIn_f((&param_155), (&param_156));
let _e1714 = bfNight;
let _e1718 = dot(_e1638, _e1638);
let _e1723 = (mix(mix(mix(_e1634, ((_e1599 * 0.7f) * _e1665), vec3((_e1644 * _e1674))), (vec3<f32>(2.4f, 1.05f, 0.25f) * _e1662), vec3((_e1644 * _e1688))), (mix((_e1599 * 0.4f), vec3<f32>(0.9f, 0.9f, 0.9f), vec3((_e1693 * 0.8f))) * _e1665), vec3(((_e1644 * _e1705) * _e1708))) + ((((vec3<f32>(0.8f, 0.36f, 0.1f) * _e1644) * _e1662) * (0.25f + (0.3f * _e1714))) * exp((_e1718 * -260f))));
let _e1724 = (*p0_);
let _e1728 = given.uOwn[6i];
let _e1735 = (_e1724 + vec2<f32>((((0.06f * _e682) - (0.6f * max(-(_e1728), 0f))) - _e841), 0f));
t = _e1735;
let _e1737 = t[0u];
phi_6613_ = _e1723;
if (_e1737 > 0.36f) {
let _e1740 = t[1u];
let _e1742 = (0.95f + (0.04f * _e1740));
let _e1743 = t[0u];
let _e1745 = abs((_e1743 - _e1742));
let _e1747 = t[1u];
param_157 = ((_e1745 - 0.03f) + (0.02f * _e1747));
param_158 = 0.003f;
let _e1750 = bfIn_f((&param_157), (&param_158));
let _e1751 = t[0u];
param_159 = 0.01f;
param_160 = -0.03f;
param_161 = (_e1751 - _e1742);
let _e1753 = bfS_f((&param_159), (&param_160), (&param_161));
param_162 = (_e1735 * vec2<f32>(90f, 14f));
let _e1756 = noise_f((&param_162));
phi_6612_ = _e1750;
phi_6611_ = (0.1f + ((0.5f * _e1753) * _e1756));
phi_6609_ = 0i;
loop {
let _e1760 = phi_6612_;
let _e1762 = phi_6611_;
let _e1764 = phi_6609_;
local_2 = _e1762;
local_3 = _e1762;
local_4 = _e1760;
local_5 = _e1760;
local_6 = _e1760;
if (_e1764 < 6i) {
let _e1766 = f32(_e1764);
param_163 = (_e1766 + 12f);
let _e1768 = hash11_f((&param_163));
let _e1773 = (0.5f - (0.28f * fract(((_e1766 * 0.55f) + 0.1f))));
let _e1774 = (_e1745 / _e1773);
if (_e1774 > 1f) {
phi_6730_ = _e1760;
phi_6729_ = _e1762;
continue;
}
let _e1776 = t[1u];
let _e1798 = given.uLow;
let _e1801 = ((((((_e1776 - 0.5f) + (0.12f * _e1766)) + (0.05f * step(2.5f, _e1766))) - (0.05f * _e1768)) + (_e1773 * ((0.5f * _e1774) - ((0.3f * _e1774) * _e1774)))) + (((0.004f * _e1774) * sin(((_e758 * 0.5f) + (_e1766 * 2f)))) * (0.5f + _e1798)));
let _e1802 = abs(_e1801);
if (_e1802 > 0.1f) {
phi_6730_ = _e1760;
phi_6729_ = _e1762;
continue;
}
let _e1804 = (_e1801 < 0f);
let _e1810 = (_e1766 * 7f);
param_164 = vec2<f32>((_e1745 * 30f), _e1766);
let _e1814 = noise_f((&param_164));
let _e1816 = ((((_e1745 - (_e1802 * select(0.9f, 0.35f, _e1804))) * 44f) + _e1810) + (0.6f * _e1814));
let _e1821 = (abs((fract(_e1816) - 0.5f)) * 2f);
let _e1822 = (1f - _e1774);
param_165 = -0.05f;
param_166 = 0.3f;
param_167 = _e1774;
let _e1825 = bfS_f((&param_165), (&param_166), (&param_167));
param_168 = vec2<f32>(((_e1745 * 13f) + _e1810), _e1766);
let _e1830 = noise_f((&param_168));
param_169 = ((floor(_e1816) + (_e1766 * 31f)) + select(57f, 0f, _e1804));
let _e1838 = hash11_f((&param_169));
param_170 = vec2<f32>((_e1745 * 260f), ((_e1801 * 260f) + _e1766));
let _e1845 = noise_f((&param_170));
param_171 = 1f;
param_172 = 0.15f;
param_173 = ((_e1821 + (0.5f * _e1845)) - 0.2f);
let _e1849 = bfS_f((&param_171), (&param_172), (&param_173));
param_174 = ((_e1802 * select(1.7f, 1f, _e1804)) - ((((0.1f * sqrt(_e1822)) * _e1825) * (0.35f + (0.75f * _e1830))) * (0.4f + ((0.25f + (0.5f * _e1838)) * _e1849))));
param_175 = 0.007f;
let _e1855 = bfIn_f((&param_174), (&param_175));
param_176 = (_e1802 - (0.005f * _e1822));
param_177 = 0.0025f;
let _e1858 = bfIn_f((&param_176), (&param_177));
let _e1859 = max(_e1855, _e1858);
phi_6730_ = max(_e1760, _e1859);
phi_6729_ = mix(_e1762, clamp(((0.25f + (_e1801 * 20f)) + (0.35f * (1f - _e1821))), 0f, 1f), _e1859);
continue;
} else {
break;
}
continuing {
let _e1869 = phi_6730_;
let _e1871 = phi_6729_;
phi_6612_ = _e1869;
phi_6611_ = _e1871;
phi_6609_ = (_e1764 + 1i);
}
}
let _e1873 = bfGreen;
let _e1874 = bfNight;
let _e1880 = bfWin;
let _e1882 = local_2;
let _e1888 = local_3;
let _e1896 = local_4;
let _e1898 = local_5;
let _e1900 = local_6;
phi_6613_ = mix(_e1723, (mix((mix(_e1873, (vec3<f32>(0.06f, 0.12f, 0.05f) * (1f - (0.8f * _e1874))), vec3<f32>(0.7f, 0.7f, 0.7f)) * 0.28f), vec3<f32>(0.8f, 0.8f, 0.8f), vec3((_e1880 * _e1882))) * ((_e699 * 0.2f) + ((_e695 * (0.1f + (0.7f * _e1888))) * 0.7f))), vec3<f32>(_e1896, _e1898, _e1900));
}
let _e1904 = phi_6613_;
return _e1904;
}
fn bfDrop_f(d_1: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> f32 {
var param_178: f32;
var param_179: f32;
var param_180: f32;
let _e507 = (*d_1);
let _e510 = (*r_1);
param_178 = 1f;
param_179 = 0.2f;
param_180 = (length((_e507 * vec2<f32>(1f, 0.5f))) / _e510);
let _e512 = bfS_f((&param_178), (&param_179), (&param_180));
return _e512;
}
fn bfFerns_f(p_5: ptr<function, vec2<f32>>, open: ptr<function, f32>) -> vec2<f32> {
var param_181: f32;
var param_182: f32;
var b_1: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var phi_1856_: bool;
var phi_1867_: bool;
var phi_6492_: f32;
var phi_6489_: f32;
var phi_6488_: i32;
var phi_6495_: f32;
var phi_6501_: f32;
var phi_6500_: f32;
var local_7: f32;
var local_8: f32;
let _e519 = (*p_5)[0u];
let _e520 = (*open);
let _e523 = ((_e519 + (0.75f * _e520)) > -0.02f);
phi_1856_ = _e523;
if !(_e523) {
let _e525 = (*p_5)[0u];
let _e526 = (*open);
phi_1856_ = ((_e525 + (0.75f * _e526)) < -0.5f);
}
let _e531 = phi_1856_;
phi_1867_ = _e531;
if !(_e531) {
let _e534 = (*p_5)[1u];
let _e535 = (*open);
phi_1867_ = (abs((_e534 - (0.2f * _e535))) > 0.42f);
}
let _e541 = phi_1867_;
if _e541 {
return vec2<f32>(0f, 0f);
}
phi_6492_ = 0f;
phi_6489_ = 0f;
phi_6488_ = 0i;
loop {
let _e543 = phi_6492_;
let _e545 = phi_6489_;
let _e547 = phi_6488_;
local_7 = _e545;
local_8 = _e543;
if (_e547 < 12i) {
let _e549 = (_e547 / 6i);
let _e550 = f32(_e547);
let _e553 = f32((_e547 - (6i * _e549)));
param_181 = (_e550 + 3f);
let _e555 = hash11_f((&param_181));
param_182 = (_e550 + 41f);
let _e557 = hash11_f((&param_182));
let _e561 = (*open);
let _e563 = (*open);
let _e570 = given.uOwn[6i];
let _e578 = (_e557 - 0.5f);
b_1 = (((select(vec2<f32>(-0.335f, -0.19f), vec2<f32>(-0.225f, 0.17f), vec2((_e549 == 0i))) + vec2<f32>((-0.75f * _e561), (0.2f * _e563))) + (vec2<f32>((0.1f * max(-(_e570), 0f)), 0f) * f32(_e549))) + (vec2<f32>((_e555 - 0.5f), _e578) * 0.025f));
let _e584 = (_e553 > 3.5f);
let _e586 = ((0.13f + (0.1f * _e555)) * select(1f, -0.7f, _e584));
if _e584 {
phi_6495_ = (0.9f - (0.5f * _e557));
} else {
phi_6495_ = (mix(1.2f, -0.5f, (_e553 * 0.33333334f)) + (0.3f * _e578));
}
let _e594 = phi_6495_;
let _e598 = given.uTime;
let _e607 = given.uTexture;
let _e610 = given.uLow;
let _e614 = ((0.7f + (0.4f * _e557)) + ((0.05f * sin(((_e598 * (0.35f + (0.2f * _e555))) + (_e550 * 2.1f)))) * ((0.5f + _e607) + (0.5f * _e610))));
let _e615 = (*p_5)[0u];
let _e617 = b_1[0u];
let _e619 = ((_e615 - _e617) / _e586);
if ((_e619 < 0f) || (_e619 > 1f)) {
phi_6501_ = _e543;
phi_6500_ = _e545;
continue;
}
let _e627 = ((_e594 - ((2f * _e614) * _e619)) * sign(_e586));
let _e629 = (*p_5)[1u];
let _e631 = b_1[1u];
let _e633 = abs(_e586);
let _e639 = ((_e629 - _e631) - (_e633 * ((_e594 * _e619) - ((_e614 * _e619) * _e619))));
let _e641 = (1f + (_e627 * _e627));
let _e643 = (_e639 / sqrt(_e641));
let _e648 = clamp((_e619 + (((_e639 * _e627) / _e641) / _e586)), 0f, 1f);
param_183 = 0.03f;
param_184 = 0.3f;
param_185 = _e648;
let _e662 = bfS_f((&param_183), (&param_184), (&param_185));
param_186 = 0f;
param_187 = 0.8f;
param_188 = (abs((fract(((_e648 - (abs((_e643 / _e586)) * 0.5f)) * 17f)) - 0.5f)) * 2f);
let _e664 = bfS_f((&param_186), (&param_187), (&param_188));
param_189 = (abs(_e643) - (((((_e633 * 0.2f) * sqrt((1f - _e648))) * _e662) * _e664) + 0.001f));
let _e669 = bfPx;
param_190 = _e669;
let _e670 = bfIn_f((&param_189), (&param_190));
param_191 = 1f;
param_192 = 0.95f;
param_193 = _e648;
let _e671 = bfS_f((&param_191), (&param_192), (&param_193));
let _e672 = (_e670 * _e671);
phi_6501_ = mix(_e543, _e648, _e672);
phi_6500_ = max(_e545, _e672);
continue;
} else {
break;
}
continuing {
let _e676 = phi_6501_;
let _e678 = phi_6500_;
phi_6492_ = _e676;
phi_6489_ = _e678;
phi_6488_ = (_e547 + 1i);
}
}
let _e681 = local_7;
let _e683 = local_8;
return vec2<f32>(_e681, _e683);
}
fn bfSunAt_f() -> vec2<f32> {
let _e503 = given.uLoop;
let _e504 = (6.2831855f * _e503);
let _e514 = given.uOwn[7i];
return (vec2<f32>((0.44f + (0.05f * sin(_e504))), (0.25f + (0.02f * cos(_e504)))) - (vec2<f32>(0.16f, 0.24f) * max(-(_e514), 0f)));
}
fn bfValley_f(q_2: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var h_2: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var phi_6474_: vec3<f32>;
var phi_6473_: i32;
var phi_6476_: f32;
var phi_6475_: f32;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
let _e539 = (*q_2);
let _e540 = bfSunAt_f();
let _e543 = length(((_e539 - _e540) * vec2<f32>(0.75f, 1f)));
let _e546 = exp((_e543 * -4f));
let _e547 = bfSun;
let _e549 = bfSky;
let _e551 = (*q_2)[1u];
let _e553 = (*q_2)[0u];
param_194 = -0.02f;
param_195 = 0.5f;
param_196 = (_e551 + (0.3f * max((0.3f - _e553), 0f)));
let _e558 = bfS_f((&param_194), (&param_195), (&param_196));
let _e561 = bfSun;
let _e569 = given.uCue;
let _e574 = bfSky;
let _e575 = bfSun;
let _e578 = bfSun;
let _e584 = given.uOwn[4i];
param_197 = _e584;
param_198 = 0.5f;
param_199 = 1f;
param_200 = 1.35f;
let _e585 = bfMix1_f((&param_197), (&param_198), (&param_199), (&param_200));
let _e587 = given.uSpace;
phi_6474_ = (mix((_e547 * 1.1f), _e549, vec3(_e558)) + ((_e561 * ((1.5f * _e546) + (2f * exp((_e543 * -15f))))) * (1f + (0.8f * _e569))));
phi_6473_ = 0i;
loop {
let _e592 = phi_6474_;
let _e594 = phi_6473_;
local_9 = _e592;
if (_e594 < 4i) {
let _e596 = f32(_e594);
let _e597 = (_e596 * 0.33333334f);
let _e599 = (*q_2)[0u];
param_201 = vec2<f32>((((_e599 * mix(5f, 2.4f, _e597)) + (_e596 * 6.3333335f)) + 2f), (_e596 * 2.3333335f));
let _e607 = noise_f((&param_201));
let _e613 = (*q_2)[0u];
let _e617 = ((mix(0.12f, -0.1f, _e597) + ((_e607 - 0.5f) * mix(0.17f, 0.09f, _e597))) + ((_e596 * 0.046666667f) * max((_e613 - 0.36f), 0f)));
phi_6476_ = _e617;
phi_6475_ = 0.5f;
if (_e594 > 0i) {
let _e620 = (*q_2)[0u];
param_202 = vec2<f32>((_e620 * 60f), _e597);
let _e623 = noise_f((&param_202));
let _e626 = (*q_2)[0u];
let _e628 = (*q_2)[1u];
let _e631 = (*q_2)[1u];
param_203 = vec2<f32>(((_e626 * 5f) + (_e628 * 12f)), ((_e631 * 30f) + (_e596 * 3f)));
let _e636 = noise_f((&param_203));
param_204 = 0.35f;
param_205 = 0.7f;
param_206 = _e636;
let _e637 = bfS_f((&param_204), (&param_205), (&param_206));
phi_6476_ = (_e617 + ((_e596 * 0.004666667f) * _e623));
phi_6475_ = _e637;
}
let _e639 = phi_6476_;
let _e641 = phi_6475_;
let _e642 = bfGreen;
let _e647 = (*q_2)[0u];
param_207 = ((_e647 - 0.24f) * 6f);
let _e650 = bfG_f((&param_207));
let _e652 = (*q_2)[1u];
param_208 = ((_e652 + 0.12f) * 12f);
let _e655 = bfG_f((&param_208));
let _e659 = bfSun;
let _e663 = bfNight;
let _e668 = bfWin;
let _e672 = bfSun;
let _e675 = (*q_2)[1u];
param_209 = 0.03f;
param_210 = 0f;
param_211 = (_e639 - _e675);
let _e677 = bfS_f((&param_209), (&param_210), (&param_211));
let _e686 = (*q_2)[1u];
param_212 = (_e686 - _e639);
let _e688 = (*soft);
param_213 = _e688;
let _e689 = bfIn_f((&param_212), (&param_213));
local_10 = mix(_e592, mix((mix(((_e642 * mix(0.35f, 1.5f, _e641)) * ((0.5f + (1.6f * _e546)) + ((0.9f * _e650) * _e655))), ((_e659 * 0.25f) + ((vec3<f32>(0.3f, 0.34f, 0.4f) * (0.5f + _e641)) * (1f - (0.8f * _e663)))), vec3((_e668 * 0.85f))) + (((_e672 * 0.12f) * _e597) * _e677)), ((mix(_e574, _e575, vec3<f32>(0.35f, 0.35f, 0.35f)) * 0.75f) + ((_e578 * 0.5f) * _e546)), vec3(clamp((((1f - _e597) * 0.85f) * (_e585 * (0.85f + (0.3f * _e587)))), 0f, 1f))), vec3(_e689));
continue;
} else {
break;
}
continuing {
let _e778 = local_10;
phi_6474_ = _e778;
phi_6473_ = (_e594 + 1i);
}
}
let _e693 = (*q_2);
h_2 = (_e693 - vec2<f32>(0.195f, -0.078f));
let _e696 = h_2[1u];
let _e698 = bfGreen;
param_214 = 0.034f;
param_215 = 0.018f;
param_216 = length(((_e693 - vec2<f32>(0.259f, -0.084f)) * vec2<f32>(1f, 0.8f)));
let _e703 = bfS_f((&param_214), (&param_215), (&param_216));
let _e707 = local_9;
let _e709 = bfNight;
param_217 = -0.018f;
param_218 = -0.01f;
let _e713 = h_2[0u];
param_219 = _e713;
let _e714 = bfS_f((&param_217), (&param_218), (&param_219));
let _e717 = h_2[0u];
let _e720 = h_2[1u];
param_220 = max((abs(_e717) - 0.034f), (abs(_e720) - 0.021f));
let _e724 = (*soft);
param_221 = _e724;
let _e725 = bfIn_f((&param_220), (&param_221));
let _e728 = bfNight;
let _e732 = bfNight;
let _e736 = bfWin;
let _e741 = h_2[0u];
param_222 = max((0.018f - _e696), ((abs(_e741) - 0.041f) + ((_e696 - 0.018f) * 0.85f)));
let _e747 = (*soft);
param_223 = _e747;
let _e748 = bfIn_f((&param_222), (&param_223));
param_224 = (_e696 - 0.052f);
let _e750 = (*soft);
param_225 = _e750;
let _e751 = bfIn_f((&param_224), (&param_225));
let _e755 = bfNight;
let _e757 = given.uMic;
let _e762 = h_2[0u];
let _e768 = h_2[1u];
param_226 = max((abs((abs((_e762 - 0.006f)) - 0.012f)) - 0.0035f), (abs(_e768) - 0.006f));
let _e772 = (*soft);
param_227 = _e772;
let _e773 = bfIn_f((&param_226), (&param_227));
return mix(mix(mix(mix(_e707, (_e698 * 0.25f), vec3((0.85f * _e703))), (mix(vec3<f32>(2f, 1.85f, 1.55f), vec3<f32>(0.16f, 0.19f, 0.28f), vec3(_e709)) * mix(0.6f, 1f, _e714)), vec3(_e725)), mix((vec3<f32>(0.26f, 0.1f, 0.06f) * (1f - (0.7f * _e728))), (vec3<f32>(0.8f, 0.8f, 0.8f) * (1f - (0.8f * _e732))), vec3((_e736 * 0.9f))), vec3((_e748 * _e751))), (vec3<f32>(0.12f, 0.1f, 0.09f) + (vec3<f32>(1.9f, 0.9f, 0.25f) * clamp((_e755 + _e757), 0f, 1f))), vec3(_e773));
}
fn bfWood_f(q_3: ptr<function, vec2<f32>>, soft_1: ptr<function, f32>) -> vec3<f32> {
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var phi_6483_: vec3<f32>;
var phi_6482_: i32;
var phi_6484_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
let _e519 = (*q_3);
let _e520 = bfSunAt_f();
let _e522 = ((_e519 - _e520) * vec2<f32>(0.7f, 0.8f));
let _e523 = dot(_e522, _e522);
let _e526 = exp((_e523 * -5f));
let _e527 = bfSky;
let _e529 = bfGreen;
let _e532 = bfSun;
let _e539 = given.uCue;
let _e542 = (mix(((_e527 * 0.6f) + (_e529 * 1.1f)), (_e532 * 1.25f), vec3((0.25f + (0.65f * _e526)))) * (1f + (0.5f * _e539)));
phi_6483_ = _e542;
phi_6482_ = 0i;
loop {
let _e544 = phi_6483_;
let _e546 = phi_6482_;
local_11 = _e544;
if (_e546 < 4i) {
let _e548 = f32(_e546);
let _e549 = (_e548 * 0.33333334f);
let _e550 = mix(17f, 3.6f, _e549);
let _e552 = (*q_3)[0u];
let _e557 = (*q_3)[1u];
let _e563 = (((_e552 * _e550) + (_e548 * 1.7666668f)) + (0.25f * sin(((_e557 * 2f) + (_e548 * 3f)))));
let _e564 = floor(_e563);
param_228 = vec2<f32>(_e564, (_e548 + 2f));
let _e567 = hash21_f((&param_228));
let _e569 = (*q_3)[0u];
param_229 = vec2<f32>((_e569 * 9f), (_e548 * 2.3333335f));
let _e573 = noise_f((&param_229));
let _e576 = (mix(-0.07f, -0.26f, _e549) + (0.04f * (_e573 - 0.5f)));
let _e579 = (*q_3)[1u];
let _e581 = max((_e579 - _e576), 0f);
let _e588 = ((_e563 - _e564) - 0.5f);
let _e594 = ((abs((_e588 - (0.3f * (_e567 - 0.5f)))) - ((0.16f + (0.13f * _e567)) + (0.14f * exp((_e581 * -11f))))) / _e550);
let _e596 = (*q_3)[1u];
param_230 = vec2<f32>((_e563 * 9f), ((_e596 * 7f) + (_e567 * 20f)));
let _e601 = noise_f((&param_230));
let _e606 = bfStone;
let _e608 = bfGreen;
let _e616 = bfSun;
param_231 = -0.02f;
param_232 = 0f;
param_233 = _e594;
let _e618 = bfS_f((&param_231), (&param_232), (&param_233));
phi_6484_ = _e544;
if (_e567 > 0.2f) {
let _e627 = (*q_3)[1u];
param_234 = max(_e594, (_e576 - _e627));
let _e630 = (*soft_1);
param_235 = _e630;
let _e631 = bfIn_f((&param_234), (&param_235));
phi_6484_ = mix(_e544, mix((((mix(((_e606 * 2.2f) + (_e608 * 0.3f)), vec3<f32>(0.1f, 0.055f, 0.03f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.5f + (0.5f * _e601)) - (0.5f * _e588))) * (0.25f + (0.7f * _e526))) + (((_e616 * 0.25f) * _e618) * _e526)), _e542, vec3((0.62f - (_e548 * 0.20000002f)))), vec3(_e631));
}
let _e635 = phi_6484_;
let _e636 = (*q_3)[0u];
let _e639 = (*q_3)[1u];
param_236 = vec2<f32>(((_e636 * _e550) * 2.4f), ((_e639 * 22f) + (_e548 * 2.6666667f)));
let _e644 = noise_f((&param_236));
let _e646 = (*q_3)[0u];
let _e649 = (*q_3)[1u];
param_237 = vec2<f32>(((_e646 * _e550) * 6f), (_e649 * 60f));
let _e652 = noise_f((&param_237));
let _e654 = ((_e644 * 0.6f) + (_e652 * 0.4f));
let _e655 = bfGreen;
let _e664 = bfWin;
let _e672 = (*q_3)[1u];
param_238 = ((_e672 - _e576) - (0.07f * (_e654 - 0.4f)));
let _e677 = (*soft_1);
param_239 = _e677;
let _e678 = bfIn_f((&param_238), (&param_239));
let _e679 = (*q_3)[1u];
param_240 = 0.5f;
param_241 = 0.62f;
param_242 = (_e654 + (1.6f * ((_e679 - 0.42f) + (_e548 * 0.02f))));
let _e685 = bfS_f((&param_240), (&param_241), (&param_242));
local_12 = mix(mix(_e635, mix(mix(((_e655 * (0.25f + ((2.2f * _e654) * _e654))) * (0.6f + (1.5f * _e526))), mix(vec3<f32>(0.5f, 0.5f, 0.5f), _e542, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((_e664 * 0.8f))), _e542, vec3((0.7f - (_e548 * 0.21666667f)))), vec3(max(_e678, (0.85f * _e685)))), _e542, vec3((0.1f * (1f - _e549))));
continue;
} else {
break;
}
continuing {
let _e699 = local_12;
phi_6483_ = _e699;
phi_6482_ = (_e546 + 1i);
}
}
let _e696 = local_11;
return _e696;
}
fn bfSea_f(q_4: ptr<function, vec2<f32>>, soft_2: ptr<function, f32>) -> vec3<f32> {
var s: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var k_2: vec2<f32>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var param_268: f32;
var param_269: f32;
var h_3: vec2<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var phi_6480_: vec3<f32>;
var phi_6479_: i32;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e538 = bfSunAt_f();
s = _e538;
let _e539 = (*q_4);
let _e542 = length(((_e539 - _e538) * vec2<f32>(0.75f, 1f)));
let _e544 = (*q_4)[1u];
let _e545 = (-0.075f - _e544);
let _e547 = (abs(_e545) + 0.025f);
let _e548 = (1f / _e547);
let _e549 = bfSun;
let _e551 = bfSky;
param_243 = -0.1f;
param_244 = 0.42f;
let _e552 = (*q_4)[1u];
param_245 = _e552;
let _e553 = bfS_f((&param_243), (&param_244), (&param_245));
let _e556 = bfSun;
let _e561 = (*soft_2);
let _e563 = (*soft_2);
param_246 = (0.052f + _e561);
param_247 = (0.052f - _e563);
param_248 = _e542;
let _e565 = bfS_f((&param_246), (&param_247), (&param_248));
let _e570 = given.uCue;
let _e575 = bfSky;
let _e577 = bfSun;
let _e581 = (*q_4)[0u];
let _e584 = given.uTime;
let _e587 = (*q_4)[1u];
param_249 = vec2<f32>(((_e581 * 3f) + (_e584 * 0.006f)), (_e587 * 16f));
let _e590 = noise_f((&param_249));
param_250 = 0.45f;
param_251 = 0.75f;
param_252 = _e590;
let _e591 = bfS_f((&param_250), (&param_251), (&param_252));
param_253 = -0.05f;
param_254 = 0.12f;
let _e593 = (*q_4)[1u];
param_255 = _e593;
let _e594 = bfS_f((&param_253), (&param_254), (&param_255));
let _e597 = mix((mix((_e549 * 1.05f), _e551, vec3(_e553)) + ((_e556 * ((1.1f * exp((_e542 * -4f))) + (2.6f * _e565))) * (1f + (0.8f * _e570)))), ((_e575 * 0.6f) + (_e577 * 0.45f)), vec3(((0.6f * _e591) * _e594)));
let _e598 = (*q_4)[0u];
param_256 = vec2<f32>(((_e598 * _e548) * 1.2f), ((1.6f / _e547) + (_e584 * 0.12f)));
let _e605 = noise_f((&param_256));
let _e607 = (*q_4)[0u];
param_257 = vec2<f32>(((_e607 * _e548) * 3f), ((4f / _e547) - (_e584 * 0.17f)));
let _e614 = noise_f((&param_257));
param_258 = 9f;
param_259 = 26f;
param_260 = _e548;
let _e617 = bfS_f((&param_258), (&param_259), (&param_260));
let _e618 = mix(((_e605 * 0.6f) + (_e614 * 0.4f)), 0.5f, _e617);
let _e619 = bfSky;
let _e622 = bfSun;
let _e624 = bfSky;
let _e629 = (_e544 - -0.075f);
let _e637 = bfSun;
let _e639 = (*q_4)[0u];
let _e641 = s[0u];
param_261 = 0.45f;
param_262 = 0.75f;
param_263 = _e618;
let _e651 = bfS_f((&param_261), (&param_262), (&param_263));
param_264 = _e629;
let _e654 = (*soft_2);
param_265 = _e654;
let _e655 = bfIn_f((&param_264), (&param_265));
phi_6480_ = mix(_e597, (mix(((_e619 * 0.55f) + vec3<f32>(0f, 0.015f, 0.02f)), ((_e622 * 0.5f) + (_e624 * 0.4f)), vec3(clamp((((1.3f * _e618) - 0.15f) + (0.5f * exp((_e629 * 14f)))), 0f, 1f))) + (((_e637 * 2.2f) * exp((-(abs((_e639 - _e641))) / (0.035f + (0.35f * max(_e545, 0f)))))) * _e651)), vec3(_e655));
phi_6479_ = 0i;
loop {
let _e659 = phi_6480_;
let _e661 = phi_6479_;
local_13 = _e659;
if (_e661 < 2i) {
let _e663 = (*q_4);
let _e664 = (_e661 == 0i);
k_2 = (_e663 - select(vec2<f32>(0.66f, -0.1f), vec2<f32>(0.1f, -0.09f), vec2(_e664)));
let _e668 = select(0.27f, 0.17f, _e664);
let _e670 = k_2[1u];
let _e672 = f32(_e661);
param_266 = vec2<f32>((_e670 * 26f), _e672);
let _e674 = noise_f((&param_266));
let _e676 = k_2[1u];
param_267 = vec2<f32>((_e676 * 80f), 3f);
let _e679 = noise_f((&param_267));
let _e683 = k_2[0u];
let _e684 = k_2[1u];
let _e691 = k_2[1u];
let _e698 = k_2[1u];
let _e700 = k_2[1u];
let _e702 = k_2[0u];
param_268 = max(((abs((_e683 + (0.012f * sin((_e684 * 18f))))) - (select(0.075f, 0.042f, _e664) * (1.15f - ((0.55f * _e691) / _e668)))) - ((_e674 * 0.03f) + (_e679 * 0.01f))), max(-(_e698), ((_e700 - _e668) + (0.5f * abs(_e702)))));
let _e708 = (*soft_2);
param_269 = _e708;
let _e709 = bfIn_f((&param_268), (&param_269));
let _e710 = bfStone;
let _e712 = bfSky;
local_14 = mix(_e659, mix(((_e710 * 1.5f) + (_e712 * 0.25f)), _e597, vec3((0.35f - (0.12f * _e672)))), vec3(_e709));
continue;
} else {
break;
}
continuing {
let _e759 = local_14;
phi_6480_ = _e759;
phi_6479_ = (_e661 + 1i);
}
}
let _e722 = (*q_4);
h_3 = (_e722 - vec2<f32>(0.235f, -0.084f));
let _e724 = bfSun;
let _e729 = h_3[1u];
param_270 = (_e729 - 0.006f);
let _e731 = (*soft_2);
param_271 = _e731;
let _e732 = bfIn_f((&param_270), (&param_271));
let _e735 = h_3[1u];
let _e738 = h_3[0u];
let _e739 = h_3[1u];
let _e744 = h_3[1u];
let _e748 = h_3[1u];
param_272 = max(max(-(_e735), ((abs((_e738 + (0.1f * _e739))) - 0.016f) + (0.23f * _e744))), (_e748 - 0.07f));
let _e751 = (*soft_2);
param_273 = _e751;
let _e752 = bfIn_f((&param_272), (&param_273));
let _e755 = local_13;
return mix(_e755, mix((vec3<f32>(1.5f, 1.4f, 1.2f) * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e724 * 0.6f))), vec3<f32>(0.1f, 0.1f, 0.1f), vec3(_e732)), vec3(_e752));
}
fn bfBeyond_f(q_5: ptr<function, vec2<f32>>, soft_3: ptr<function, f32>) -> vec3<f32> {
var param_274: vec2<f32>;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: vec2<f32>;
var param_281: f32;
var param_282: vec2<f32>;
var param_283: f32;
var phi_6486_: vec3<f32>;
var phi_6487_: vec3<f32>;
let _e516 = given.uOwn[7i];
if (_e516 <= -1f) {
let _e518 = (*q_5);
param_274 = _e518;
let _e519 = (*soft_3);
param_275 = _e519;
let _e520 = bfSea_f((&param_274), (&param_275));
return _e520;
}
if (_e516 >= 1f) {
let _e522 = (*q_5);
param_276 = _e522;
let _e523 = (*soft_3);
param_277 = _e523;
let _e524 = bfWood_f((&param_276), (&param_277));
return _e524;
}
let _e525 = (*q_5);
param_278 = _e525;
let _e526 = (*soft_3);
param_279 = _e526;
let _e527 = bfValley_f((&param_278), (&param_279));
phi_6486_ = _e527;
if (_e516 < 0f) {
let _e529 = (*q_5);
param_280 = _e529;
let _e530 = (*soft_3);
param_281 = _e530;
let _e531 = bfSea_f((&param_280), (&param_281));
phi_6486_ = mix(_e527, _e531, vec3(-(_e516)));
}
let _e536 = phi_6486_;
phi_6487_ = _e536;
if (_e516 > 0f) {
let _e538 = (*q_5);
param_282 = _e538;
let _e539 = (*soft_3);
param_283 = _e539;
let _e540 = bfWood_f((&param_282), (&param_283));
phi_6487_ = mix(_e536, _e540, vec3(_e516));
}
let _e544 = phi_6487_;
return _e544;
}
fn smin_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e505 = (*b_2);
let _e506 = (*a_2);
let _e509 = (*k_3);
let _e512 = clamp((0.5f + ((0.5f * (_e505 - _e506)) / _e509)), 0f, 1f);
let _e513 = (*b_2);
let _e514 = (*a_2);
let _e516 = (*k_3);
return (mix(_e513, _e514, _e512) - ((_e516 * _e512) * (1f - _e512)));
}
fn bfV_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_284: vec2<f32>;
let _e504 = (*p_6);
param_284 = _e504;
let _e505 = noise_f((&param_284));
return abs(((2f * _e505) - 1f));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e503 = (*a_3);
let _e504 = cos(_e503);
let _e505 = (*a_3);
let _e506 = sin(_e505);
return mat2x2<f32>(vec2<f32>(_e504, -(_e506)), vec2<f32>(_e506, _e504));
}
fn bfRock_f(p_7: ptr<function, vec2<f32>>) -> f32 {
var param_285: f32;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: f32;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
param_285 = 0.42f;
let _e510 = rot_f((&param_285));
let _e511 = (*p_7);
let _e512 = (_e510 * _e511);
param_286 = (_e512 * 7f);
let _e514 = noise_f((&param_286));
let _e517 = (_e512 + vec2((0.03f * _e514)));
param_287 = (_e517 * vec2<f32>(3f, 8f));
let _e519 = bfV_f((&param_287));
param_288 = 1.2f;
let _e521 = rot_f((&param_288));
param_289 = (((_e521 * _e517) * vec2<f32>(8f, 17f)) + vec2<f32>(5f, 5f));
let _e525 = bfV_f((&param_289));
param_290 = (_e517 * vec2<f32>(30f, 55f));
let _e529 = noise_f((&param_290));
param_291 = (_e517 * 120f);
let _e533 = noise_f((&param_291));
return ((((0.55f * _e519) + (0.32f * _e525)) + (0.16f * _e529)) + (0.08f * _e533));
}
fn bfLedge_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: vec2<f32>;
var param_306: vec2<f32>;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: vec2<f32>;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: i32;
var param_332: i32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: vec2<f32>;
var param_343: vec2<f32>;
var param_344: vec2<f32>;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: vec2<f32>;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: vec2<f32>;
var param_365: vec2<f32>;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var ap: vec2<f32>;
var param_376: vec2<f32>;
var param_377: vec2<f32>;
var param_378: f32;
var param_379: vec2<f32>;
var param_380: vec2<f32>;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: vec2<f32>;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: vec2<f32>;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var fe: vec2<f32>;
var param_392: vec2<f32>;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: vec2<f32>;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: vec2<f32>;
var param_408: f32;
var phi_6512_: f32;
var phi_6507_: f32;
var phi_6523_: f32;
var phi_6508_: f32;
var phi_6505_: f32;
var phi_6502_: i32;
var phi_6554_: f32;
var phi_6555_: f32;
var phi_6577_: f32;
var phi_6568_: f32;
var phi_6562_: f32;
var local_15: f32;
var local_16: f32;
var phi_6526_: f32;
var phi_6521_: f32;
var phi_6510_: f32;
var phi_6516_: vec3<f32>;
var phi_6515_: f32;
var phi_6514_: i32;
var phi_6542_: f32;
var phi_6543_: f32;
var phi_6544_: f32;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: f32;
var phi_6530_: vec3<f32>;
var local_20: vec3<f32>;
var phi_6533_: vec3<f32>;
var phi_6532_: vec3<f32>;
var phi_6539_: f32;
var phi_6538_: f32;
var phi_6536_: i32;
var phi_6591_: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: vec3<f32>;
var local_28: f32;
var local_29: f32;
var local_30: f32;
let _e624 = given.uOwn[3i];
param_292 = _e624;
param_293 = 1.22f;
param_294 = 1f;
param_295 = 0.86f;
let _e625 = bfMix1_f((&param_292), (&param_293), (&param_294), (&param_295));
param_296 = _e624;
param_297 = -0.06f;
param_298 = 0f;
param_299 = 0.34f;
let _e626 = bfMix1_f((&param_296), (&param_297), (&param_298), (&param_299));
let _e627 = bfPx;
let _e628 = (_e627 * _e625);
bfPx = _e628;
let _e629 = (*p_8);
(*p_8) = (((_e629 - vec2<f32>(0.2f, -0.05f)) * _e625) + vec2<f32>(0.2f, -0.05f));
let _e633 = (*p_8);
param_300 = _e633;
let _e634 = bfRock_f((&param_300));
let _e636 = (*p_8)[1u];
let _e641 = (*p_8)[0u];
let _e643 = (*p_8)[1u];
let _e645 = (*p_8)[0u];
param_301 = ((_e645 - 0.6f) * 5f);
let _e648 = bfG_f((&param_301));
let _e651 = (*p_8)[0u];
let _e656 = (*p_8)[0u];
param_302 = -(((-0.3f + (0.18f * (_e636 + 0.2f))) - _e641));
param_303 = -(((((_e643 - 0.385f) + (0.05f * _e648)) - (0.03f * sin((_e651 * 5f)))) + (0.06f * max((_e656 - 0.7f), 0f))));
param_304 = 0.24f;
let _e663 = smin_f((&param_302), (&param_303), (&param_304));
let _e665 = (*p_8);
param_305 = (_e665 * vec2<f32>(4f, 6f));
let _e667 = noise_f((&param_305));
let _e671 = (_e634 - 0.5f);
let _e674 = (((-(_e663) + (0.14f * (_e667 - 0.5f))) + (0.085f * _e671)) - _e626);
let _e676 = (0.25f * max(_e624, 0f));
let _e678 = (*p_8)[1u];
let _e680 = (*p_8)[0u];
param_306 = vec2<f32>((_e680 * 6f), 3f);
let _e683 = noise_f((&param_306));
let _e688 = (*p_8)[0u];
param_307 = vec2<f32>((_e688 * 15f), 5f);
let _e691 = noise_f((&param_307));
param_308 = 0.1f;
param_309 = -0.4f;
let _e697 = (*p_8)[0u];
param_310 = _e697;
let _e698 = bfS_f((&param_308), (&param_309), (&param_310));
let _e700 = (((((-0.385f - _e676) - _e678) + (0.06f * abs((_e683 - 0.4f)))) + (0.04f * abs((_e691 - 0.5f)))) + ((0.05f * _e671) * _e698));
let _e703 = given.uOwn[6i];
phi_6512_ = _e700;
phi_6507_ = _e674;
if (_e703 < 0f) {
let _e705 = (*p_8);
let _e713 = (*p_8);
param_311 = (_e713 * vec2<f32>(4f, 6f));
let _e715 = noise_f((&param_311));
phi_6512_ = (_e700 + (0.12f * _e703));
phi_6507_ = mix(_e674, ((((length(((_e705 - vec2<f32>(0.22f, 0f)) / (vec2<f32>(0.5f, 0.37f) + vec2(_e626)))) - 1f) * 0.4f) + (0.1f * (_e715 - 0.5f))) + (0.07f * _e671)), -(_e703));
}
let _e726 = phi_6512_;
let _e728 = phi_6507_;
phi_6526_ = _e728;
phi_6521_ = 0f;
phi_6510_ = _e728;
if (_e703 > 0f) {
let _e730 = (*p_8)[0u];
let _e731 = (*p_8)[1u];
let _e737 = ((_e730 + (0.004f * sin((_e731 * 9f)))) + (0.9f * _e626));
phi_6523_ = 0f;
phi_6508_ = 0f;
phi_6505_ = -1f;
phi_6502_ = -1i;
loop {
let _e739 = phi_6523_;
let _e741 = phi_6508_;
let _e743 = phi_6505_;
let _e745 = phi_6502_;
local_15 = _e743;
local_16 = _e741;
local_26 = _e739;
if (_e745 < 2i) {
let _e750 = (floor((_e737 * 15.624999f)) + f32(_e745));
let _e751 = (_e750 + 0.5f);
let _e753 = (_e751 * 0.064f);
param_312 = (_e750 + 60f);
let _e755 = hash11_f((&param_312));
param_313 = 0.1f;
param_314 = -0.4f;
param_315 = _e753;
let _e756 = bfS_f((&param_313), (&param_314), (&param_315));
param_316 = 0.55f;
param_317 = 1.05f;
param_318 = _e753;
let _e759 = bfS_f((&param_316), (&param_317), (&param_318));
let _e762 = (_e755 - 0.5f);
let _e766 = ((((0.36f - (0.95f * _e756)) - (0.42f * _e759)) - (0.17f * _e762)) + (0.12f * _e626));
let _e767 = (_e737 - _e753);
let _e768 = (_e767 * 31.249998f);
let _e769 = (*p_8)[1u];
let _e776 = min(((_e769 - _e766) - ((_e767 * 0.37499997f) * _e768)), (0.03296f - abs(_e767)));
phi_6577_ = _e739;
phi_6568_ = _e741;
phi_6562_ = _e743;
if (_e776 > _e743) {
let _e778 = (*p_8)[1u];
let _e780 = (0.5f * _e762);
if (_e768 < (_e780 - 0.25f)) {
phi_6555_ = (0.55f + (0.3f * _e755));
} else {
if (_e768 < (_e780 + 0.4f)) {
phi_6554_ = (0.28f + (0.2f * _e755));
} else {
phi_6554_ = (0.06f + (0.12f * _e755));
}
let _e792 = phi_6554_;
phi_6555_ = _e792;
}
let _e794 = phi_6555_;
param_319 = 0.012f;
param_320 = 0.004f;
param_321 = _e776;
let _e795 = bfS_f((&param_319), (&param_320), (&param_321));
let _e798 = (*p_8)[1u];
param_322 = 0f;
param_323 = 0.05f;
param_324 = abs((fract((((_e798 * 3f) + (_e755 * 9f)) + ((_e767 * 0.93749994f) * _e768))) - 0.5f));
let _e808 = bfS_f((&param_322), (&param_323), (&param_324));
param_325 = 0.82f;
param_326 = 1f;
param_327 = abs(_e768);
let _e813 = bfS_f((&param_325), (&param_326), (&param_327));
phi_6577_ = ((mix(_e794, 0.9f, (_e795 * 0.4f)) * (0.82f + (0.18f * _e808))) * (1f - (0.6f * _e813)));
phi_6568_ = (_e778 - _e766);
phi_6562_ = _e776;
}
let _e818 = phi_6577_;
let _e820 = phi_6568_;
let _e822 = phi_6562_;
local_23 = _e818;
local_24 = _e820;
local_25 = _e822;
continue;
} else {
break;
}
continuing {
let _e1506 = local_23;
phi_6523_ = _e1506;
let _e1509 = local_24;
phi_6508_ = _e1509;
let _e1512 = local_25;
phi_6505_ = _e1512;
phi_6502_ = (_e745 + 1i);
}
}
let _e825 = local_15;
let _e828 = local_16;
phi_6526_ = mix(_e728, (max(_e828, 0f) * 0.7f), _e703);
let _e1524 = local_26;
phi_6521_ = _e1524;
phi_6510_ = mix(_e728, _e825, _e703);
}
let _e833 = phi_6526_;
let _e835 = phi_6521_;
let _e837 = phi_6510_;
param_328 = -(max(_e837, _e726));
param_329 = _e628;
let _e840 = bfIn_f((&param_328), (&param_329));
let _e841 = bfSun;
let _e842 = bfSky;
let _e845 = given.uLevel;
let _e846 = (0.4f * _e845);
let _e848 = (mix(_e841, _e842, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.9f + _e846));
phi_6516_ = vec3<f32>(0f, 0f, 0f);
phi_6515_ = 0f;
phi_6514_ = 0i;
loop {
let _e850 = phi_6516_;
let _e852 = phi_6515_;
let _e854 = phi_6514_;
local_17 = _e852;
local_18 = _e850;
local_19 = _e852;
local_20 = _e850;
if (_e854 < 5i) {
if (_e854 == 0i) {
phi_6544_ = 0.37f;
} else {
if (_e854 == 1i) {
phi_6543_ = 0.02f;
} else {
if (_e854 == 2i) {
phi_6542_ = 0.74f;
} else {
phi_6542_ = select(-0.16f, 0.56f, (_e854 == 3i));
}
let _e862 = phi_6542_;
phi_6543_ = _e862;
}
let _e864 = phi_6543_;
phi_6544_ = _e864;
}
let _e866 = phi_6544_;
let _e867 = (*p_8)[0u];
let _e869 = (*p_8)[1u];
let _e875 = given.uTime;
param_330 = (((_e867 - _e866) + (0.025f * sin((((_e869 * 5f) + (f32(_e854) * 2f)) + (_e875 * 0.05f))))) * 11.764706f);
let _e882 = bfG_f((&param_330));
param_331 = _e854;
let _e883 = bfLv_f((&param_331));
let _e884 = (_e882 * _e883);
param_332 = _e854;
let _e885 = bfKc_f((&param_332));
local_27 = (_e850 + (_e885 * _e884));
local_28 = (_e852 + _e884);
continue;
} else {
break;
}
continuing {
let _e1528 = local_27;
phi_6516_ = _e1528;
let _e1531 = local_28;
phi_6515_ = _e1531;
phi_6514_ = (_e854 + 1i);
}
}
phi_6530_ = vec3<f32>(0f, 0f, 0f);
if (_e840 < 1f) {
let _e891 = (*p_8)[1u];
let _e894 = sqrt(max((0.66f - _e891), 0.02f));
let _e895 = (*p_8)[0u];
let _e896 = (_e895 - 0.2f);
let _e897 = (_e896 * 6.25f);
let _e898 = (*p_8)[0u];
let _e899 = bfCc;
param_333 = _e897;
let _e902 = bfG_f((&param_333));
let _e906 = bfPh;
let _e909 = (*p_8)[0u];
let _e914 = ((_e898 - (((0.13f * _e899) * _e897) * _e902)) + (0.01f * sin((((_e894 * 8f) - (_e906 * 2f)) + (_e909 * 11f)))));
let _e915 = (*p_8)[0u];
param_334 = (((_e915 - 0.2f) + (0.02f * sin((_e894 * 9f)))) * 11f);
let _e922 = bfG_f((&param_334));
let _e923 = (*p_8)[1u];
param_335 = ((_e923 + 0.05f) * 5f);
let _e926 = bfG_f((&param_335));
let _e927 = (_e922 * _e926);
let _e928 = (*p_8)[0u];
param_336 = (abs((_e928 - 0.28f)) * 1.6129032f);
let _e932 = band_f((&param_336));
let _e935 = given.uEnergy;
let _e940 = given.uDrone;
let _e944 = local_17;
let _e947 = bfFlow;
let _e952 = bfCc;
param_337 = (_e896 * 5f);
let _e955 = bfG_f((&param_337));
let _e957 = ((((((0.36f + ((0.5f * _e932) * (0.5f + _e935))) + (0.1f * _e940)) + (0.16f * _e944)) + (_e947 * 1.7f)) - (0.25f * _e927)) - ((0.5f * _e952) * _e955));
let _e960 = given.uOwn[2i];
param_338 = _e960;
param_339 = 2f;
param_340 = 1f;
param_341 = 0.5f;
let _e961 = bfMix1_f((&param_338), (&param_339), (&param_340), (&param_341));
let _e966 = bfPh;
param_342 = vec2<f32>((((_e914 * 4.2f) * _e961) + 3f), ((_e894 * 1.5f) - _e966));
let _e969 = bfN_f((&param_342));
let _e971 = (3f * _e969);
let _e975 = (_e894 + (0.03f * sin(((_e914 * 70f) + _e971))));
let _e981 = bfPh;
let _e984 = vec2<f32>((((_e914 * 16f) * _e961) + (1.5f * _e969)), ((_e975 * 2.2f) - (_e981 * 1.47f)));
let _e989 = bfPh;
let _e993 = vec2<f32>((((_e914 * 43f) * _e961) + _e971), (((_e975 * 3.4f) - (_e989 * 2.27f)) + 9f));
let _e998 = bfPh;
let _e1002 = vec2<f32>(((_e914 * 105f) + (4f * _e969)), (((_e975 * 4.4f) - (_e998 * 2.93f)) + 5f));
param_343 = _e984;
let _e1003 = bfN_f((&param_343));
param_344 = _e993;
let _e1004 = bfN_f((&param_344));
param_345 = _e1002;
let _e1005 = bfN_f((&param_345));
param_346 = (_e984 + vec2<f32>(0.06f, 0f));
let _e1007 = bfN_f((&param_346));
param_347 = (_e993 + vec2<f32>(0.14f, 0f));
let _e1011 = bfN_f((&param_347));
param_348 = (_e1002 + vec2<f32>(0.3f, 0f));
let _e1016 = bfN_f((&param_348));
let _e1019 = ((((_e1007 - _e1003) * 5f) + ((_e1011 - _e1004) * 2.6f)) + ((_e1016 - _e1005) * 0.9f));
let _e1026 = ((((0.44f * _e969) + (0.36f * _e1003)) + (0.26f * _e1004)) + (0.14f * _e1005));
param_349 = (0.8f - _e957);
param_350 = (1.1f - _e957);
param_351 = _e1026;
let _e1029 = bfS_f((&param_349), (&param_350), (&param_351));
let _e1032 = (_e1029 * (1f - (0.75f * _e927)));
param_352 = (0.86f - _e957);
param_353 = (1.5f - _e957);
param_354 = _e1026;
let _e1035 = bfS_f((&param_352), (&param_353), (&param_354));
let _e1036 = (*p_8);
let _e1046 = given.uSpace;
param_355 = (_e1036 + (vec2<f32>((_e1019 * 0.03f), (0.05f * (_e1003 - 0.5f))) * _e1032));
param_356 = ((0.004f + (0.012f * _e1032)) + (0.004f * _e1046));
let _e1049 = bfBeyond_f((&param_355), (&param_356));
let _e1051 = given.uPad;
let _e1055 = given.uTone;
let _e1059 = (*p_8);
let _e1060 = bfSunAt_f();
let _e1062 = ((_e1059 - _e1060) * vec2<f32>(0.8f, 1f));
let _e1063 = dot(_e1062, _e1062);
let _e1066 = exp((_e1063 * -7f));
let _e1067 = bfGreen;
let _e1069 = bfSun;
let _e1072 = bfSun;
let _e1073 = bfSky;
param_357 = -0.4f;
param_358 = 0.3f;
let _e1075 = (*p_8)[1u];
param_359 = _e1075;
let _e1076 = bfS_f((&param_357), (&param_358), (&param_359));
let _e1081 = (mix(((_e1067 * 2.6f) + (_e1069 * 0.25f)), mix(_e1072, _e1073, vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(_e1076)) * (0.6f + (1.1f * _e1066)));
let _e1084 = local_18;
let _e1088 = local_19;
let _e1095 = mix(_e1081, ((_e1081 * 0.35f) + (_e1084 * 1.3f)), vec3((clamp((_e1088 * 0.8f), 0f, 1f) * (0.55f + (0.45f * _e935)))));
let _e1102 = bfWin;
let _e1110 = clamp((0.42f + (0.7f * _e1019)), 0f, 1f);
param_360 = 0.1f;
param_361 = 0f;
param_362 = abs((_e1004 - 0.5f));
let _e1121 = bfS_f((&param_360), (&param_361), (&param_362));
let _e1134 = given.uPhrase;
let _e1137 = bfPh;
param_363 = ((fract(((_e894 * 0.8f) - (_e1137 * 0.53f))) - 0.5f) * 5f);
let _e1143 = bfG_f((&param_363));
let _e1148 = (*p_8)[0u];
let _e1151 = given.uTime;
let _e1154 = (*p_8)[1u];
param_364 = vec2<f32>(((_e1148 * 2.6f) - (_e1151 * 0.012f)), ((_e1154 * 4f) - (_e1151 * 0.02f)));
let _e1159 = noise_f((&param_364));
let _e1161 = (*p_8)[0u];
let _e1165 = (*p_8)[1u];
param_365 = vec2<f32>(((_e1161 * 7f) + (_e1151 * 0.015f)), ((_e1165 * 9f) - (_e1151 * 0.04f)));
let _e1170 = noise_f((&param_365));
let _e1172 = ((_e1159 * 0.65f) + (_e1170 * 0.35f));
param_366 = -0.05f;
param_367 = -0.45f;
let _e1173 = (*p_8)[1u];
param_368 = _e1173;
let _e1174 = bfS_f((&param_366), (&param_367), (&param_368));
let _e1176 = given.uTexture;
let _e1187 = given.uOwn[4i];
param_369 = _e1187;
param_370 = 0.1f;
param_371 = 1f;
param_372 = 1.6f;
let _e1188 = bfMix1_f((&param_369), (&param_370), (&param_371), (&param_372));
param_373 = -0.07f;
param_374 = 0f;
param_375 = _e837;
let _e1201 = bfS_f((&param_373), (&param_374), (&param_375));
phi_6530_ = (mix((((_e1049 * ((0.85f + (0.4f * _e1051)) + (0.2f * _e1055))) * exp((mix(mix(vec3<f32>(1.35f, 0.62f, 1.1f), vec3<f32>(0.5f, 0.62f, 1.1f), vec3(_e1066)), vec3<f32>(0.8f, 0.5f, 0.3f), vec3(_e1102)) * (-(_e1032) * (0.35f + (1.7f * _e1035)))))) + (((_e1095 * ((((_e1032 * _e1110) * _e1110) * ((0.3f + ((1.5f * _e1004) * _e1003)) + (0.5f * _e1035))) + ((((_e1121 * 0.22f) * _e1003) * (0.3f + _e1032)) * (0.7f + (0.6f * _e1055))))) * (1.1f + _e846)) * (1f + ((1.4f * _e1134) * _e1143)))), ((_e1095 * 0.65f) + (_e848 * 0.15f)), vec3(clamp(((((_e1174 * ((0.4f + (0.5f * _e1176)) + (0.25f * _e940))) * (0.2f + (1.2f * _e1172))) * _e1188) + (max(_e1187, 0f) * (0.25f + (0.7f * _e1172)))), 0f, 1f))) * (1f - (0.6f * _e1201)));
}
let _e1206 = phi_6530_;
let _e1207 = (*p_8);
let _e1208 = (vec2<f32>(0.28f, 0f) - _e1207);
let _e1213 = (*p_8);
ap = (_e1213 - vec2<f32>(0.3f, -0.05f));
let _e1216 = ap[1u];
let _e1218 = ap[0u];
param_376 = vec2<f32>((0.5f + (atan2(_e1216, (-0.001f - _e1218)) * 0.22727272f)), clamp((1f - (max(_e837, 0f) * 2f)), 0f, 1f));
let _e1229 = piece_f((&param_376));
let _e1230 = _e1229.xyz;
let _e1234 = (((_e1230 * _e1230) * 0.9f) + (_e1230 * 0.2f));
phi_6532_ = _e1206;
if (_e840 > 0f) {
let _e1236 = (*p_8);
param_377 = (_e1236 + ((_e1208 / vec2((length(_e1208) + 0.001f))) * 0.012f));
let _e1239 = bfRock_f((&param_377));
let _e1240 = (_e634 - _e1239);
let _e1246 = max(_e703, 0f);
let _e1248 = clamp(mix((0.3f + (_e1240 * 6f)), ((_e835 * 1.5f) + (_e1240 * 1.2f)), _e1246), 0f, 1f);
let _e1254 = exp((-(max(_e833, 0f)) * (7f - (2f * _e1246))));
let _e1255 = (*p_8)[0u];
param_378 = ((_e1255 - 0.28f) * 1.5f);
let _e1258 = bfG_f((&param_378));
if (_e726 < _e837) {
let _e1260 = (*p_8);
param_379 = ((_e1260 * 9f) + vec2<f32>(4f, 4f));
let _e1263 = noise_f((&param_379));
let _e1265 = (*p_8);
param_380 = (_e1265 * 40f);
let _e1267 = noise_f((&param_380));
param_381 = 0.45f;
param_382 = 0.65f;
param_383 = ((_e1263 * 0.7f) + (0.3f * _e1267));
let _e1270 = bfS_f((&param_381), (&param_382), (&param_383));
let _e1271 = bfStone;
let _e1277 = bfStone;
let _e1285 = bfGreen;
let _e1287 = bfWin;
let _e1306 = given.uEnergy;
phi_6533_ = mix(_e1206, (mix((((_e1271 * _e848) * (0.05f + ((2.6f * _e1254) * _e1248))) + (((_e848 * (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e1277 * 1.5f))) * pow(_e1248, 4f)) * _e1254)), (((mix((_e1285 * 0.6f), vec3<f32>(0.5f, 0.5f, 0.5f), vec3((_e1287 * 0.7f))) * _e848) * (0.04f + (1.3f * _e1254))) * (0.12f + _e1248)), vec3((_e1270 * 0.6f))) + ((((_e1234 * (0.08f + (0.9f * _e1270))) * (0.05f + _e1248)) * (0.5f + _e1306)) * 0.7f)), vec3(_e840));
} else {
let _e1313 = (*p_8)[1u];
let _e1321 = clamp((-3f - (8f * ((_e1313 + (2f * max(-(_e726), 0f))) + _e676))), 0f, 1f);
let _e1322 = (*p_8)[0u];
param_384 = vec2<f32>((((_e1322 - 0.2f) / (0.35f + _e1321)) * 4f), (3f / (0.3f + _e1321)));
let _e1330 = noise_f((&param_384));
param_385 = 0.35f;
param_386 = 0.65f;
param_387 = ((_e1330 * 0.75f) + (0.25f * _e634));
let _e1334 = bfS_f((&param_385), (&param_386), (&param_387));
let _e1335 = bfStone;
let _e1351 = local_20;
let _e1357 = (*p_8)[0u];
let _e1361 = given.uTime;
param_388 = vec2<f32>(((_e1357 * 15f) + _e634), (_e1361 * 0.04f));
let _e1364 = noise_f((&param_388));
let _e1374 = bfWin;
param_389 = 0.1f;
param_390 = 0.8f;
param_391 = (_e634 + 0.2f);
let _e1377 = bfS_f((&param_389), (&param_390), (&param_391));
phi_6533_ = mix(_e1206, mix(((((_e1335 * _e848) * (0.1f + ((0.9f * _e1248) * _e1258))) + (((_e848 * exp((_e726 * -90f))) * (0.25f + (0.4f * _e1248))) * _e1258)) + ((((((((_e848 * 0.7f) + _e1351) * _e1334) * exp(-(_e1321))) * (0.12f + _e1364)) * _e1258) * 0.45f) + ((_e1234 * _e1334) * 0.4f))), (vec3<f32>(0.6f, 0.66f, 0.75f) * _e848), vec3((((_e1374 * 0.6f) * _e1377) * _e1258))), vec3(_e840));
}
let _e1385 = phi_6533_;
phi_6532_ = _e1385;
}
let _e1387 = phi_6532_;
let _e1388 = (*p_8);
param_392 = _e1388;
param_393 = _e626;
let _e1389 = bfFerns_f((&param_392), (&param_393));
fe = _e1389;
let _e1390 = bfGreen;
let _e1392 = bfWin;
param_394 = 0.04f;
param_395 = -0.06f;
param_396 = _e837;
let _e1396 = bfS_f((&param_394), (&param_395), (&param_396));
let _e1400 = fe[1u];
let _e1406 = fe[0u];
let _e1410 = given.uHits;
let _e1411 = (1f - _e1410);
phi_6539_ = 0f;
phi_6538_ = 0f;
phi_6536_ = 0i;
loop {
let _e1413 = phi_6539_;
let _e1415 = phi_6538_;
let _e1417 = phi_6536_;
local_21 = _e1415;
local_22 = _e1413;
if (_e1417 < 12i) {
let _e1419 = f32(_e1417);
param_397 = (_e1419 + 80f);
let _e1421 = hash11_f((&param_397));
param_398 = (_e1419 + 97f);
let _e1423 = hash11_f((&param_398));
let _e1427 = given.uTime;
let _e1428 = (0.05f * _e1421);
let _e1433 = fract(((_e1427 * (0.16f + _e1428)) + (_e1421 * 7f)));
phi_6591_ = _e1415;
if (_e1417 < 5i) {
let _e1435 = (*p_8);
param_399 = (_e1435 - vec2<f32>(((-0.12f + (0.17f * _e1419)) + _e1428), (0.36f - ((0.8f * _e1433) * _e1433))));
param_400 = 0.007f;
let _e1444 = bfDrop_f((&param_399), (&param_400));
param_401 = 0f;
param_402 = 0.1f;
param_403 = _e1433;
let _e1445 = bfS_f((&param_401), (&param_402), (&param_403));
param_404 = 1f;
param_405 = 0.85f;
param_406 = _e1433;
let _e1447 = bfS_f((&param_404), (&param_405), (&param_406));
phi_6591_ = (_e1415 + ((_e1444 * _e1445) * _e1447));
}
let _e1451 = phi_6591_;
let _e1466 = (*p_8);
param_407 = (_e1466 - ((vec2<f32>((-0.225f + _e1428), (0.165f + (0.04f * _e1423))) + (vec2<f32>((0.12f + (0.5f * _e1421)), (0.22f * _e1423)) * _e1411)) - vec2<f32>(0f, ((0.42f * _e1411) * _e1411))));
param_408 = (0.004f + (0.007f * fract((_e1421 * 37f))));
let _e1470 = bfDrop_f((&param_407), (&param_408));
local_29 = (_e1413 + _e1470);
local_30 = _e1451;
continue;
} else {
break;
}
continuing {
let _e1545 = local_29;
phi_6539_ = _e1545;
let _e1548 = local_30;
phi_6538_ = _e1548;
phi_6536_ = (_e1417 + 1i);
}
}
let _e1473 = (*p_8);
let _e1474 = (_e1473 - vec2<f32>(-0.2f, 0.19f));
let _e1477 = local_21;
let _e1481 = given.uKeys;
let _e1487 = given.uKind[4i];
let _e1491 = local_22;
let _e1494 = dot(_e1474, _e1474);
return ((mix(_e1387, ((mix((_e1390 * 2f), vec3<f32>(0.35f, 0.42f, 0.5f), vec3((_e1392 * 0.6f))) * (0.05f + ((0.06f + (0.9f * _e1396)) * _e1400))) * _e848), vec3(_e1406)) + (((_e848 + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1477) * ((0.1f * _e845) + _e1481))) + ((mix(vec3<f32>(1f, 1f, 1f), _e1487, vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1410) * ((1.8f * min(_e1491, 1.5f)) + (0.4f * exp((_e1494 * -130f))))));
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: vec3<f32>;
var param_415: vec3<f32>;
var param_416: vec3<f32>;
var param_417: f32;
var param_418: vec3<f32>;
var param_419: vec3<f32>;
var param_420: vec3<f32>;
var param_421: f32;
var param_422: vec3<f32>;
var param_423: vec3<f32>;
var param_424: vec3<f32>;
var param_425: f32;
var param_426: vec3<f32>;
var param_427: vec3<f32>;
var param_428: vec3<f32>;
var param_429: f32;
var param_430: vec3<f32>;
var param_431: vec3<f32>;
var param_432: vec3<f32>;
var param_433: vec2<f32>;
var param_434: vec2<f32>;
var param_435: vec3<f32>;
var phi_6731_: vec3<f32>;
let _e531 = given.uTime;
let _e534 = given.uTravel;
bfPh = ((_e531 * 0.085f) + (_e534 * 0.05f));
let _e539 = given.uRes[1u];
bfPx = (1.2f / _e539);
let _e542 = given.uCue;
bfCc = ((4f * _e542) * (1f - _e542));
let _e548 = given.uOwn[1i];
bfNight = max(-(_e548), 0f);
let _e553 = given.uOwn[0i];
bfWin = max(-(_e553), 0f);
let _e558 = given.uOwn[2i];
param_409 = _e558;
param_410 = -0.28f;
param_411 = 0f;
param_412 = 0.3f;
let _e559 = bfMix1_f((&param_409), (&param_410), (&param_411), (&param_412));
bfFlow = _e559;
param_413 = _e548;
param_414 = vec3<f32>(0.14f, 0.2f, 0.34f);
param_415 = vec3<f32>(1.25f, 1.02f, 0.62f);
param_416 = vec3<f32>(1.6f, 0.6f, 0.17f);
let _e560 = bfMix_f((&param_413), (&param_414), (&param_415), (&param_416));
param_417 = _e553;
param_418 = vec3<f32>(0.85f, 0.96f, 1.18f);
param_419 = vec3<f32>(1f, 1f, 1f);
param_420 = vec3<f32>(1.15f, 0.94f, 0.72f);
let _e561 = bfMix_f((&param_417), (&param_418), (&param_419), (&param_420));
bfSun = (_e560 * _e561);
param_421 = _e548;
param_422 = vec3<f32>(0.01f, 0.024f, 0.075f);
param_423 = vec3<f32>(0.42f, 0.66f, 0.74f);
param_424 = vec3<f32>(0.42f, 0.24f, 0.34f);
let _e563 = bfMix_f((&param_421), (&param_422), (&param_423), (&param_424));
bfSky = _e563;
param_425 = _e553;
param_426 = vec3<f32>(0.1f, 0.14f, 0.16f);
param_427 = vec3<f32>(0.1f, 0.2f, 0.035f);
param_428 = vec3<f32>(0.45f, 0.15f, 0.02f);
let _e564 = bfMix_f((&param_425), (&param_426), (&param_427), (&param_428));
let _e565 = bfNight;
bfGreen = (_e564 * mix(1f, 0.15f, _e565));
let _e570 = given.uOwn[5i];
param_429 = _e570;
param_430 = vec3<f32>(0.3f, 0.28f, 0.25f);
param_431 = vec3<f32>(0.046f, 0.05f, 0.052f);
param_432 = vec3<f32>(0.22f, 0.07f, 0.035f);
let _e571 = bfMix_f((&param_429), (&param_430), (&param_431), (&param_432));
bfStone = _e571;
let _e573 = given.uVar;
if (_e573 < 0.5f) {
let _e575 = (*p_9);
param_433 = _e575;
let _e576 = bfLedge_f((&param_433));
phi_6731_ = _e576;
} else {
let _e577 = (*p_9);
param_434 = _e577;
let _e578 = bfFive_f((&param_434));
phi_6731_ = _e578;
}
let _e580 = phi_6731_;
param_435 = _e580;
let _e581 = screenOf_f((&param_435));
return _e581;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_436: f32;
var phi_6732_: f32;
let _e506 = given.uStand[0u];
param_436 = _e506;
let _e507 = rot_f((&param_436));
let _e508 = (*p_10);
(*p_10) = (_e507 * _e508);
let _e512 = given.uBend[0u];
if (_e512 > 1.5f) {
let _e514 = (6.2831855f / _e512);
let _e515 = (*p_10);
let _e516 = length(_e515);
if (_e516 > 0.00001f) {
let _e519 = (*p_10)[1u];
let _e521 = (*p_10)[0u];
phi_6732_ = atan2(_e519, _e521);
} else {
phi_6732_ = 0f;
}
let _e524 = phi_6732_;
let _e531 = abs(((_e524 - (floor((_e524 / _e514)) * _e514)) - (3.1415927f / _e512)));
(*p_10) = (vec2<f32>(cos(_e531), sin(_e531)) * _e516);
}
let _e538 = given.uBend[1u];
let _e540 = (*p_10);
let _e541 = (*p_10);
let _e546 = (*p_10);
(*p_10) = (_e546 * max(0.2f, (1f + ((0.55f * _e538) * dot(_e540, _e541)))));
let _e550 = given.uBend[2u];
let _e553 = (*p_10)[1u];
let _e556 = given.uTime;
let _e560 = (*p_10)[1u];
let _e568 = (*p_10)[0u];
let _e573 = (*p_10)[0u];
let _e582 = (*p_10);
(*p_10) = (_e582 + (vec2<f32>((sin(((_e553 * 9f) + (_e556 * 0.53f))) + (0.6f * sin(((_e560 * 21f) - (_e556 * 0.71f))))), (sin(((_e568 * 8f) - (_e556 * 0.47f))) + (0.6f * sin(((_e573 * 19f) + (_e556 * 0.67f)))))) * (0.02f * _e550)));
let _e584 = (*p_10);
let _e587 = given.uStand[3u];
let _e591 = given.uStand;
return ((_e584 / vec2(_e587)) + _e591.yz);
}
fn main_1() {
var param_437: vec2<f32>;
var param_438: vec2<f32>;
var param_439: vec3<f32>;
var param_440: vec2<f32>;
var param_441: vec3<f32>;
var param_442: f32;
var param_443: vec3<f32>;
var param_444: vec2<f32>;
var phi_6465_: vec2<f32>;
var phi_6466_: vec3<f32>;
let _e511 = gl_FragCoord_1[0u];
let _e514 = given.uRes[1u];
let _e516 = gl_FragCoord_1[1u];
let _e518 = gl_FragCoord_1;
let _e523 = vec4<f32>(_e511, (_e514 - _e516), _e518.z, _e518.w).xy;
let _e525 = given.uRes;
let _e529 = ((_e523 - (_e525 * 0.5f)) / vec2(_e514));
let _e531 = given.uSize;
let _e534 = (_e529 / vec2((0.5f + _e531)));
let _e536 = given.uWorld;
let _e537 = (_e536 > 0.5f);
phi_6465_ = _e534;
if _e537 {
param_437 = _e534;
let _e538 = worldStand_f((&param_437));
phi_6465_ = _e538;
}
let _e540 = phi_6465_;
param_438 = _e540;
let _e541 = render_f((&param_438));
let _e542 = max(_e541, vec3<f32>(0f, 0f, 0f));
phi_6466_ = _e542;
if _e537 {
param_439 = _e542;
param_440 = _e529;
let _e543 = worldColour_f((&param_439), (&param_440));
phi_6466_ = _e543;
}
let _e545 = phi_6466_;
param_441 = _e545;
let _e547 = given.uHue;
param_442 = _e547;
let _e548 = hueShift_f((&param_441), (&param_442));
param_443 = _e548;
let _e549 = grade_f((&param_443));
let _e551 = given.uTime;
param_444 = (_e523 + vec2((fract(_e551) * 91.7f)));
let _e556 = hash21_f((&param_444));
let _e561 = clamp((_e549 + vec3(((_e556 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e561.x, _e561.y, _e561.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
