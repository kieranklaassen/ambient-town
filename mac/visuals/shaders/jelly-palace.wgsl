const table_0: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(-0.5f, 1.15f, 1.6f, 0.42f), vec4<f32>(0.5f, 0.95f, 1.2f, 0.38f), vec4<f32>(0.1f, -0.6f, 1.2f, 0.42f), vec4<f32>(0.25f, 0.25f, 0.9f, 0.3f), vec4<f32>(-0.1f, 0.5f, 0.8f, 0.15f), vec4<f32>(1.05f, -0.22f, -0.25f, 0.7f), vec4<f32>(-0.06f, -0.24f, 0f, 0.2f), vec4<f32>(0.88f, 0.75f, -1.2f, 0.42f), vec4<f32>(-0.45f, -0.5f, -0.9f, 0.26f));
const table_1: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(0.5f, -0.5f, -0.8f, 9f), vec4<f32>(-0.6f, -0.3f, -0.8f, 10f), vec4<f32>(-0.3f, 0.75f, -0.8f, 9f), vec4<f32>(0.3f, 0.2f, -1f, 0f), vec4<f32>(0f, 0f, -1f, 1f), vec4<f32>(-0.4f, 0.25f, -1f, 10f), vec4<f32>(0f, 0f, -1f, 1f), vec4<f32>(0.4f, -0.5f, -0.8f, 0f), vec4<f32>(-0.4f, 0.6f, -0.8f, 8f));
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
var<private> jpFl: f32;
var<private> jpH: f32;
var<private> jpW: vec3<f32>;
var<private> jpLean: array<vec2<f32>, 3>;
var<private> jpTw: f32;
var<private> jpCut: f32;
var<private> jpSky: vec3<f32>;
var<private> jpSun: vec3<f32>;
var<private> jpDir: vec2<f32>;
var<private> jpTan: f32;
var<private> jpS0_: vec3<f32>;
var<private> jpS1_: vec3<f32>;
var<private> jpS2_: vec3<f32>;
var<private> jpMilk: f32;
var<private> jpT0_: vec3<f32>;
var<private> jpL: vec3<f32>;
var<private> jpT1_: vec3<f32>;
var<private> jpT2_: vec3<f32>;
var<private> jpPx: f32;
var<private> jpHs: vec3<f32>;
var<private> jpHoney: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e511 = (*p);
(*p) = fract((_e511 * vec2<f32>(105.354f, 406.228f)));
let _e514 = (*p);
let _e515 = (*p);
let _e518 = (*p);
(*p) = (_e518 + vec2(dot(_e514, (_e515 + vec2<f32>(47.04f, 47.04f)))));
let _e522 = (*p)[0u];
let _e524 = (*p)[1u];
return fract((_e522 * _e524));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e511 = (*c);
let _e519 = (*c)[2u];
let _e523 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e511.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e523)) * _e519);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e513 = (*c_1);
let _e518 = (*c_1);
let _e524 = (*c_1)[2u];
let _e526 = (*c_1)[1u];
let _e529 = mix(vec4<f32>(_e513.z, _e513.y, -1f, 0.6666667f), vec4<f32>(_e518.y, _e518.z, 0f, -0.33333334f), vec4(step(_e524, _e526)));
q = _e529;
let _e532 = (*c_1)[0u];
let _e537 = (*c_1)[0u];
let _e542 = q[0u];
let _e543 = (*c_1)[0u];
r = mix(vec4<f32>(_e529.x, _e529.y, _e529.w, _e532), vec4<f32>(_e537, _e529.y, _e529.z, _e529.x), vec4(step(_e542, _e543)));
let _e548 = r[0u];
let _e550 = r[3u];
let _e552 = r[1u];
let _e554 = (_e548 - min(_e550, _e552));
let _e556 = r[2u];
let _e557 = r[3u];
let _e558 = r[1u];
let _e565 = r[0u];
let _e568 = r[0u];
return vec3<f32>(abs((_e556 + ((_e557 - _e558) / ((6f * _e554) + 0.000001f)))), (_e554 / (_e565 + 0.000001f)), _e568);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7192_: bool;
let _e515 = given.uCalm;
let _e516 = (_e515 <= 0f);
phi_7192_ = _e516;
if _e516 {
let _e518 = given.uPull;
phi_7192_ = (_e518 <= 0f);
}
let _e521 = phi_7192_;
if _e521 {
let _e522 = (*c_2);
return _e522;
}
let _e523 = (*c_2);
param = _e523;
let _e524 = gradeToHsv_f((&param));
h = _e524;
let _e526 = given.uArcMid;
let _e528 = given.uArcWide;
let _e530 = h[0u];
let _e538 = h[1u];
let _e541 = h[2u];
param_1 = vec3<f32>(fract((_e526 + (_e528 * sin((6.2831855f * (_e530 - 0.32f)))))), (_e538 * 0.9f), _e541);
let _e543 = gradeToRgb_f((&param_1));
let _e544 = (*c_2);
let _e546 = given.uPull;
(*c_2) = mix(_e544, _e543, vec3(_e546));
let _e549 = (*c_2);
let _e551 = (*c_2);
(*c_2) = mix(_e551, vec3(dot(_e549, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e515));
let _e555 = min(_e515, 0.5f);
let _e556 = (*c_2);
return ((_e556 * (1f - (0.2f * _e555))) + vec3((0.024f * _e555)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e512 = (*turn);
let _e513 = (_e512 * 6.2831855f);
let _e514 = cos(_e513);
let _e515 = (*c_3);
let _e517 = (*c_3);
let _e522 = (*c_3);
return (((_e515 * _e514) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e517) * sin(_e513))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e522)) * (1f - _e514)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e511 = (*c_4);
return dot(_e511, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7753_: f32;
var phi_7754_: vec3<f32>;
var phi_7755_: f32;
let _e515 = (*c_5);
let _e519 = given.uTouch[0u];
(*c_5) = (min(_e515, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e519)));
let _e523 = (*c_5);
let _e526 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e523, vec3((1f + (select(1.1f, 0.7f, (_e526 < 0f)) * _e526)))), vec3<f32>(0f, 0f, 0f));
let _e534 = (*c_5);
param_2 = _e534;
let _e535 = worldLight_f((&param_2));
let _e538 = given.uTouch[3u];
phi_7753_ = _e535;
if (_e538 > 0f) {
let _e540 = (*c_5);
(*c_5) = max((_e540 + vec3((_e538 * (1f - (2f * min(_e535, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e548 = (*c_5);
param_3 = _e548;
let _e549 = worldLight_f((&param_3));
phi_7753_ = _e549;
}
let _e551 = phi_7753_;
let _e553 = given.uToned;
if (_e553 > 0f) {
let _e555 = clamp(_e551, 0f, 1f);
if (_e555 < 0.5f) {
let _e559 = given.uTones[0i];
let _e562 = given.uTones[1i];
phi_7754_ = mix(_e559, _e562, vec3(smoothstep(0f, 0.5f, _e555)));
} else {
let _e568 = given.uTones[1i];
let _e571 = given.uTones[2i];
phi_7754_ = mix(_e568, _e571, vec3(smoothstep(0.5f, 1f, _e555)));
}
let _e576 = phi_7754_;
let _e577 = (*c_5);
(*c_5) = mix(_e577, _e576, vec3(_e553));
}
let _e580 = (*c_5);
param_4 = _e580;
let _e581 = worldLight_f((&param_4));
let _e583 = (*c_5);
let _e586 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e581), _e583, vec3((1f + (select(1.2f, 1f, (_e586 < 0f)) * _e586)))), vec3<f32>(0f, 0f, 0f));
let _e596 = given.uMist[3u];
if (_e596 > 0f) {
let _e599 = (*p_1)[1u];
let _e601 = clamp((0.5f + _e599), 0f, 1f);
let _e603 = given.uMistFrom;
if (_e603 < 0f) {
phi_7755_ = mix(1f, (1f - _e601), -(_e603));
} else {
phi_7755_ = mix(1f, _e601, _e603);
}
let _e610 = phi_7755_;
let _e611 = (*c_5);
let _e613 = given.uMist;
(*c_5) = mix(_e611, _e613.xyz, vec3(clamp((_e596 * mix(1f, (1.4f * _e610), abs(_e603))), 0f, 1f)));
}
let _e622 = (*c_5);
let _e624 = given.uEdge;
let _e625 = (*p_1);
return (_e622 * (1f - (_e624 * smoothstep(0.3f, 1.05f, length((_e625 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e511 = (*light);
(*light) = max(_e511, vec3<f32>(0f, 0f, 0f));
let _e513 = (*light);
let _e514 = (*light);
let _e518 = (*light);
(*light) = ((_e513 * (vec3<f32>(1f, 1f, 1f) + (_e514 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e518));
let _e521 = (*light);
return pow(_e521, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e513 = (*p_2);
param_5 = _e513;
let _e514 = hash21_f((&param_5));
let _e515 = (*p_2);
param_6 = ((_e515 + vec2(_e514)) + vec2<f32>(17.3f, 17.3f));
let _e519 = hash21_f((&param_6));
return vec2<f32>(_e514, _e519);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e511 = (*k);
(*k) = clamp(_e511, 0f, 4f);
let _e513 = (*k);
let _e515 = i32(floor(_e513));
let _e518 = given.uKind[_e515];
let _e523 = given.uKind[min((_e515 + 1i), 4i)];
let _e524 = (*k);
return mix(_e518, _e523, vec3(fract(_e524)));
}
fn jpE_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e513 = (*x);
let _e514 = (*a);
let _e516 = (*b);
let _e517 = (*a);
(*x) = clamp(((_e513 - _e514) / (_e516 - _e517)), 0f, 1f);
let _e521 = (*x);
let _e522 = (*x);
let _e524 = (*x);
return ((_e521 * _e522) * (3f - (2f * _e524)));
}
fn jpFruit_f(i: ptr<function, i32>, R: ptr<function, f32>) -> vec3<f32> {
var param_7: f32;
var param_8: f32;
var param_9: f32;
var m: vec3<f32>;
var phi_7578_: f32;
var phi_7579_: f32;
var phi_7580_: f32;
let _e520 = given.uOwn[4i];
let _e522 = given.uTime;
let _e524 = (*i);
let _e525 = f32(_e524);
let _e526 = (*i);
let _e529 = table_0[_e526][3u];
let _e530 = (*i);
if (_e530 > 7i) {
param_7 = 0f;
param_8 = 0.6f;
param_9 = _e520;
let _e532 = jpE_f((&param_7), (&param_8), (&param_9));
phi_7580_ = _e532;
} else {
let _e533 = (*i);
if (_e533 == 5i) {
phi_7579_ = (1f + (0.3f * min(_e520, 0f)));
} else {
let _e538 = (*i);
if (_e538 == 7i) {
phi_7578_ = (1f + min(_e520, 0f));
} else {
phi_7578_ = (1f + (_e520 * select(0.45f, 1f, (_e520 < 0f))));
}
let _e547 = phi_7578_;
phi_7579_ = _e547;
}
let _e549 = phi_7579_;
phi_7580_ = _e549;
}
let _e551 = phi_7580_;
(*R) = ((_e529 * _e551) + 0.001f);
let _e554 = (*i);
let _e556 = table_0[_e554];
m = _e556.xyz;
let _e569 = given.uPhrase;
let _e572 = ((_e522 * 0.3f) - (_e525 * 1.1f));
let _e580 = (_e556.xy + ((vec2<f32>(sin(((_e522 * 0.18f) + (_e525 * 2.1f))), cos(((_e522 * 0.15f) + (_e525 * 1.7f)))) * 0.02f) + (vec2<f32>(sin(_e572), (0.6f * cos(_e572))) * (_e569 * 0.05f))));
m[0u] = _e580.x;
m[1u] = _e580.y;
let _e587 = given.uOwn[6i];
let _e589 = (*i);
let _e592 = (*i);
if (((_e587 < 0f) && (_e589 != 4i)) && (_e592 != 6i)) {
let _e598 = (*R);
(*R) = (_e598 * abs((1f + (2f * _e587))));
}
let _e600 = m;
let _e602 = jpW[0u];
let _e604 = m[1u];
let _e608 = given.uDrone;
return (_e600 + vec3<f32>(((_e602 * 0.6f) * (_e604 + 0.8f)), (-0.06f * _e608), 0f));
}
fn jpSq_f(x_1: ptr<function, f32>) -> f32 {
let _e511 = (*x_1);
let _e512 = (*x_1);
return (_e511 * _e512);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e516 = (*p_3);
let _e517 = floor(_e516);
let _e518 = (*p_3);
let _e519 = fract(_e518);
f = ((_e519 * _e519) * (vec2<f32>(3f, 3f) - (_e519 * 2f)));
param_10 = _e517;
let _e524 = hash21_f((&param_10));
param_11 = (_e517 + vec2<f32>(1f, 0f));
let _e526 = hash21_f((&param_11));
let _e528 = f[0u];
param_12 = (_e517 + vec2<f32>(0f, 1f));
let _e531 = hash21_f((&param_12));
param_13 = (_e517 + vec2<f32>(1f, 1f));
let _e533 = hash21_f((&param_13));
let _e534 = f[0u];
let _e537 = f[1u];
return mix(mix(_e524, _e526, _e528), mix(_e531, _e533, _e534), _e537);
}
fn jpFog_f(c_6: ptr<function, vec3<f32>>, back: ptr<function, f32>, t: ptr<function, f32>) -> vec3<f32> {
let _e513 = (*back);
let _e514 = (*back);
(*back) = (_e514 * _e513);
let _e516 = (*c_6);
let _e517 = jpHs;
let _e519 = (*t);
let _e523 = jpHoney;
let _e524 = jpSun;
let _e525 = (*back);
let _e527 = (*back);
let _e531 = jpSky;
let _e535 = jpMilk;
let _e538 = (*t);
return ((_e516 * exp((-(_e517) * _e519))) + ((_e523 * ((_e524 * (0.05f + ((0.4f * _e525) * _e527))) + (_e531 * 0.06f))) * (1f - exp(((-0.09f - _e535) * _e538)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_402_: bool;
var phi_409_: bool;
var phi_416_: bool;
let _e512 = (*uv)[0u];
let _e513 = (_e512 < 0f);
phi_402_ = _e513;
if !(_e513) {
let _e515 = (*uv)[0u];
phi_402_ = (_e515 > 1f);
}
let _e518 = phi_402_;
phi_409_ = _e518;
if !(_e518) {
let _e521 = (*uv)[1u];
phi_409_ = (_e521 < 0f);
}
let _e524 = phi_409_;
phi_416_ = _e524;
if !(_e524) {
let _e527 = (*uv)[1u];
phi_416_ = (_e527 > 1f);
}
let _e530 = phi_416_;
if _e530 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e531 = (*uv);
let _e532 = textureSample(uMapT, uMapS, _e531);
return _e532;
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e511 = (*x_2);
let _e513 = (clamp(_e511, 0f, 1f) * 15f);
let _e515 = i32(floor(_e513));
let _e518 = given.uBands[_e515];
let _e523 = given.uBands[min((_e515 + 1i), 15i)];
return mix(_e518, _e523, fract(_e513));
}
fn jpBell_f(x_3: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e512 = (*w);
let _e513 = (*x_3);
(*x_3) = (_e513 / _e512);
let _e515 = (*x_3);
let _e517 = (*x_3);
return exp((-(_e515) * _e517));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e511 = (*a_1);
let _e512 = cos(_e511);
let _e513 = (*a_1);
let _e514 = sin(_e513);
return mat2x2<f32>(vec2<f32>(_e512, -(_e514)), vec2<f32>(_e514, _e512));
}
fn jpInside_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var param_14: f32;
var w_1: vec3<f32>;
var o: vec2<f32>;
var s: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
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
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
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
var param_47: vec3<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var bq: vec2<f32>;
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
var s_1: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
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
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var kd: array<f32, 9>;
var ids: array<i32, 4>;
var param_90: i32;
var param_91: f32;
var param_92: i32;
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
var q_1: vec2<f32>;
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
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: f32;
var param_143: vec3<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var h_1: vec2<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: f32;
var h_2: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var q_2: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var phi_7581_: f32;
var phi_7582_: f32;
var phi_7585_: vec3<f32>;
var phi_7586_: vec3<f32>;
var phi_7587_: vec3<f32>;
var phi_7588_: vec3<f32>;
var phi_7589_: vec3<f32>;
var phi_7590_: vec3<f32>;
var phi_7597_: vec3<f32>;
var phi_7606_: vec3<f32>;
var phi_7612_: i32;
var phi_7609_: i32;
var phi_5318_: bool;
var phi_7734_: i32;
var phi_7617_: vec3<f32>;
var phi_7610_: i32;
var local: i32;
var phi_7620_: vec3<f32>;
var phi_7621_: vec3<f32>;
var phi_7622_: f32;
var phi_7623_: f32;
var phi_7624_: f32;
var phi_5495_: bool;
var phi_7686_: vec3<f32>;
var phi_7644_: f32;
var phi_7676_: f32;
var phi_7654_: f32;
var phi_7647_: f32;
var phi_7678_: vec3<f32>;
var phi_7677_: vec3<f32>;
var phi_7674_: f32;
var phi_7672_: f32;
var phi_7718_: vec3<f32>;
var phi_7710_: vec3<f32>;
var phi_7691_: f32;
var phi_7689_: f32;
var phi_7619_: vec3<f32>;
var phi_7613_: i32;
var phi_7616_: vec3<f32>;
var phi_7615_: vec3<f32>;
var phi_7614_: i32;
var local_1: vec3<f32>;
var local_2: i32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
let _e694 = given.uOwn[4i];
let _e697 = given.uOwn[5i];
let _e698 = jpFl;
let _e699 = min(_e698, 1.6f);
let _e702 = given.uLoop;
let _e703 = (6.2831855f * _e702);
let _e706 = (0.34f + (0.12f * sin(_e703)));
let _e709 = (0.26f + (0.05f * cos(_e703)));
let _e712 = jpW[0u];
let _e715 = (*p_4)[1u];
let _e718 = (*p_4)[1u];
let _e721 = given.uTime;
let _e728 = (*p_4)[0u];
(*p_4)[0u] = (_e728 + (((0.35f * _e712) * (_e715 + 0.5f)) + (0.004f * sin(((_e718 * 7f) + (_e721 * 0.23f))))));
let _e734 = max(-(_e697), 0f);
let _e737 = vec3<f32>((0.12f * sin((_e721 * 0.037f))), 0.1f, (-2.5f + (0.5f * _e734)));
ro = _e737;
let _e739 = normalize(vec3<f32>(_e706, _e709, 1f));
let _e740 = (*p_4);
rd = vec3<f32>(_e740.x, _e740.y, ((0.95f - (0.28f * max(_e697, 0f))) + (0.35f * _e734)));
param_14 = (0.1f - (0.25f * _e697));
let _e751 = rot_f((&param_14));
let _e752 = rd;
let _e754 = (_e751 * _e752.yz);
rd[1u] = _e754.x;
rd[2u] = _e754.y;
let _e759 = rd;
let _e760 = normalize(_e759);
rd = _e760;
let _e763 = (0.5f + (0.5f * dot(_e760, _e739)));
let _e764 = _e760.xz;
let _e766 = (dot(_e764, _e764) + 0.0001f);
let _e767 = _e737.xz;
let _e768 = dot(_e767, _e764);
let _e778 = ((-(_e768) + sqrt(max(((_e768 * _e768) + (_e766 * (9f - dot(_e767, _e767)))), 0f))) / _e766);
let _e780 = ro[1u];
let _e781 = rd[1u];
phi_7581_ = _e778;
if ((_e780 + (_e781 * _e778)) > 0.75f) {
let _e786 = ((_e737 - vec3<f32>(0f, 0.75f, 0f)) * vec3<f32>(1f, 1.3f, 1f));
let _e787 = rd;
let _e788 = (_e787 * vec3<f32>(1f, 1.3f, 1f));
let _e789 = dot(_e788, _e788);
let _e790 = dot(_e786, _e788);
phi_7581_ = ((-(_e790) + sqrt(max(((_e790 * _e790) - (_e789 * (dot(_e786, _e786) - 9f))), 0f))) / _e789);
}
let _e802 = phi_7581_;
let _e803 = rd;
w_1 = (_e737 + (_e803 * _e802));
let _e807 = w_1[0u];
let _e809 = w_1[2u];
let _e811 = atan2(_e807, (_e809 + 0.00001f));
let _e812 = jpTw;
let _e815 = w_1[1u];
let _e817 = (_e811 + ((_e812 * 0.16f) * _e815));
let _e822 = (fract(((_e817 * 3.1830988f) + 0.5f)) - 0.5f);
let _e824 = rd[0u];
let _e825 = rd[2u];
let _e833 = rd[1u];
let _e834 = vec2<f32>((atan2(_e824, (_e825 + 0.00001f)) + ((_e699 * 0.144f) * sin((6.2831855f * _e822)))), _e833);
o = _e834;
let _e835 = (_e834 - vec2<f32>(_e706, _e709));
s = _e835;
let _e836 = jpSky;
param_15 = 0f;
param_16 = 0.5f;
let _e838 = o[1u];
param_17 = _e838;
let _e839 = jpE_f((&param_15), (&param_16), (&param_17));
param_18 = -0.12f;
param_19 = -0.3f;
let _e841 = o[1u];
param_20 = _e841;
let _e842 = jpE_f((&param_18), (&param_19), (&param_20));
let _e846 = dot(_e835, _e835);
let _e847 = jpSun;
let _e850 = given.uOwn[1i];
let _e861 = s[0u];
let _e864 = s[1u];
param_21 = 0.3f;
param_22 = 0.2f;
param_23 = max(abs(_e861), (abs(_e864) * 0.6f));
let _e868 = jpE_f((&param_21), (&param_22), (&param_23));
param_24 = (0.5f - abs(_e822));
param_25 = 0.1f;
let _e880 = jpBell_f((&param_24), (&param_25));
param_26 = _e822;
param_27 = 0.13f;
let _e884 = jpBell_f((&param_26), (&param_27));
let _e888 = given.uEnergy;
param_28 = (abs(_e811) * 1.2f);
let _e892 = band_f((&param_28));
let _e897 = w_1[1u];
let _e901 = jpCut;
let _e903 = (abs(((_e811 + 0.27f) - (0.05f * _e897))) - (0.13f * _e901));
let _e904 = jpSky;
let _e906 = jpSun;
param_29 = 0.01f;
param_30 = -0.01f;
param_31 = _e903;
let _e909 = jpE_f((&param_29), (&param_30), (&param_31));
let _e910 = jpCut;
let _e916 = jpSun;
let _e919 = given.uCue;
param_32 = _e903;
param_33 = 0.05f;
let _e921 = jpBell_f((&param_32), (&param_33));
let _e924 = rd[1u];
if (_e924 < -0.01f) {
let _e926 = ro[1u];
let _e928 = rd[1u];
phi_7582_ = min(((-1.05f - _e926) / _e928), 99f);
} else {
phi_7582_ = 99f;
}
let _e932 = phi_7582_;
let _e933 = rd;
w_1 = (_e737 + (_e933 * min(_e802, _e932)));
let _e937 = w_1[0u];
let _e938 = w_1[2u];
let _e942 = w_1[2u];
param_34 = sin(((5f * (_e937 - (0.55f * _e938))) + (0.5f * sin(((_e942 * 2f) + (_e721 * 0.13f))))));
param_35 = 0.45f;
let _e950 = jpBell_f((&param_34), (&param_35));
let _e951 = jpT0_;
let _e953 = jpSun;
let _e959 = jpSky;
let _e962 = w_1[0u];
let _e965 = w_1[2u];
param_36 = vec2<f32>((0.5f + (_e962 * 0.2f)), (0.5f - (_e965 * 0.18f)));
let _e969 = piece_f((&param_36));
param_37 = 0f;
param_38 = 0.5f;
param_39 = (_e802 - _e932);
let _e976 = jpE_f((&param_37), (&param_38), (&param_39));
let _e978 = mix((mix((((_e836 * (mix(0.45f, 0.12f, _e839) + (0.8f * _e842))) + ((_e847 * (1f - (0.45f * max(-(_e850), 0f)))) * (((2.6f * exp((_e846 * -18f))) + (1.2f * _e868)) + (0.6f * exp((_e846 * -2.5f)))))) * (((1f - ((_e699 * 0.54f) * _e880)) + ((_e699 * 0.35999998f) * _e884)) + ((1.8f * _e888) * _e892))), ((_e904 * 2f) + (_e906 * 0.6f)), vec3((_e909 * clamp((_e910 * 9f), 0f, 1f)))) + (((_e916 * 5f) * _e919) * _e921)), ((_e951 + vec3<f32>(0.03f, 0.03f, 0.03f)) * (((_e953 * (0.12f + (((0.7f * _e763) * _e763) * _e950))) + (_e959 * 0.2f)) + ((_e969.xyz * _e888) * 2f))), vec3(_e976));
let _e980 = min(_e802, (_e932 + 0.1f));
let _e983 = given.uOwn[7i];
phi_7597_ = _e978;
if (_e983 < 0f) {
let _e985 = ro[1u];
let _e986 = rd[1u];
let _e990 = (*p_4)[0u];
let _e997 = jpW[0u];
let _e999 = (*p_4)[0u];
let _e1002 = ((((_e985 + (_e986 * min(_e980, 2.8f))) + (0.02f * sin(((_e990 * 3f) + (_e721 * 0.2f))))) + ((0.05f * _e997) * _e999)) * 1.75f);
let _e1006 = clamp(floor((_e1002 + 2.25f)), 1f, 4f);
let _e1007 = ((_e1002 + 1.75f) - _e1006);
let _e1008 = (_e1006 < 1.5f);
if _e1008 {
let _e1011 = given.uKind[0i];
phi_7587_ = _e1011;
} else {
if (_e1006 < 2.5f) {
let _e1015 = given.uKind[1i];
phi_7586_ = _e1015;
} else {
if (_e1006 < 3.5f) {
let _e1019 = given.uKind[2i];
phi_7585_ = _e1019;
} else {
let _e1022 = given.uKind[3i];
phi_7585_ = _e1022;
}
let _e1024 = phi_7585_;
phi_7586_ = _e1024;
}
let _e1026 = phi_7586_;
phi_7587_ = _e1026;
}
let _e1028 = phi_7587_;
if _e1008 {
let _e1031 = given.uKind[1i];
phi_7590_ = _e1031;
} else {
if (_e1006 < 2.5f) {
let _e1035 = given.uKind[2i];
phi_7589_ = _e1035;
} else {
if (_e1006 < 3.5f) {
let _e1039 = given.uKind[3i];
phi_7588_ = _e1039;
} else {
let _e1042 = given.uKind[1i];
phi_7588_ = _e1042;
}
let _e1044 = phi_7588_;
phi_7589_ = _e1044;
}
let _e1046 = phi_7589_;
phi_7590_ = _e1046;
}
let _e1048 = phi_7590_;
param_40 = -0.06f;
param_41 = 0.06f;
param_42 = _e1007;
let _e1049 = jpE_f((&param_40), (&param_41), (&param_42));
let _e1051 = mix(_e1028, _e1048, vec3(_e1049));
let _e1056 = jpHoney;
let _e1058 = vec3(-(_e983));
jpHoney = mix(_e1056, (((_e1051 * _e1051) * 1.1f) + (_e1051 * 0.1f)), _e1058);
let _e1060 = jpHoney;
let _e1064 = given.uDrone;
let _e1072 = jpHs;
jpHs = mix(_e1072, ((((vec3<f32>(1.06f, 1.06f, 1.06f) - _e1060) * 0.62f) * (0.75f + (0.5f * _e1064))) * (1f + (0.75f * min(_e850, 0f)))), _e1058);
let _e1075 = jpSun;
param_43 = (_e1007 - 0.07f);
param_44 = 0.03f;
let _e1078 = jpBell_f((&param_43), (&param_44));
param_45 = (_e1007 + 0.02f);
param_46 = 0.05f;
let _e1081 = jpBell_f((&param_45), (&param_46));
phi_7597_ = max((_e978 + ((_e1075 * (_e983 * -1f)) * ((0.35f * _e1078) - ((0.25f * _e1081) * dot(_e978, vec3<f32>(0.33f, 0.33f, 0.33f)))))), vec3<f32>(0f, 0f, 0f));
}
let _e1090 = phi_7597_;
param_47 = _e1090;
param_48 = _e763;
param_49 = _e980;
let _e1091 = jpFog_f((&param_47), (&param_48), (&param_49));
let _e1093 = given.uHits;
let _e1095 = (*p_4)[1u];
param_50 = ((_e1095 + 0.42f) - (1.1f * (1f - _e1093)));
param_51 = 0.06f;
let _e1100 = jpBell_f((&param_50), (&param_51));
let _e1104 = max(_e983, 0f);
let _e1107 = (mix(vec3<f32>(-2.08f, -0.02f, 0.2f), vec3<f32>(-0.12f, 0f, 1.1f), vec3(_e1104)) - _e737);
let _e1108 = rd;
let _e1109 = dot(_e1107, _e1108);
let _e1112 = length((_e1107 - (_e1108 * _e1109)));
let _e1116 = ((_e1108.xy * _e1109) - _e1107.xy);
bq = _e1116;
let _e1118 = bq[1u];
let _e1120 = bq[0u];
let _e1126 = abs(sin(((2.5f * atan2(_e1118, (_e1120 + 0.00001f))) + 0.5f)));
let _e1135 = mix(((0.9f + (0.24f * sqrt(_e1126))) * (1f + (0.55f * _e1104))), -0.1f, max(-(_e983), 0f));
let _e1136 = jpPx;
let _e1139 = jpPx;
param_52 = (_e1135 + (2f * _e1136));
param_53 = (_e1135 - (2f * _e1139));
param_54 = _e1112;
let _e1142 = jpE_f((&param_52), (&param_53), (&param_54));
let _e1143 = jpSky;
param_55 = 0.5f;
param_56 = -0.8f;
let _e1144 = bq[1u];
param_57 = _e1144;
let _e1145 = jpE_f((&param_55), (&param_56), (&param_57));
param_58 = _e1126;
param_59 = 0.2f;
let _e1148 = jpBell_f((&param_58), (&param_59));
param_60 = 0.5f;
param_61 = 1f;
param_62 = (_e1112 / _e1135);
let _e1151 = jpE_f((&param_60), (&param_61), (&param_62));
let _e1154 = (_e1143 * ((0.07f + (0.3f * _e1145)) + ((0.25f * _e1148) * _e1151)));
phi_7606_ = _e1154;
if (_e983 > 0f) {
let _e1157 = (_e1116 - vec2<f32>(0.42f, 0.24f));
s_1 = _e1157;
let _e1158 = bq[1u];
let _e1159 = (-0.16f - _e1158);
let _e1161 = (abs(_e1159) + 0.04f);
let _e1163 = bq[0u];
param_63 = vec2<f32>(((_e1163 * (1f / _e1161)) * 1.4f), ((2f / _e1161) + (_e721 * 0.1f)));
let _e1170 = noise_f((&param_63));
let _e1171 = jpSun;
let _e1173 = jpSky;
let _e1176 = jpSky;
let _e1179 = given.uKind[2i];
param_64 = -0.2f;
param_65 = 0.9f;
let _e1183 = bq[1u];
param_66 = _e1183;
let _e1184 = jpE_f((&param_64), (&param_65), (&param_66));
let _e1187 = jpSun;
let _e1188 = dot(_e1157, _e1157);
param_67 = 0.125f;
param_68 = 0.115f;
param_69 = length(_e1157);
let _e1194 = jpE_f((&param_67), (&param_68), (&param_69));
let _e1199 = jpSky;
let _e1202 = given.uKind[0i];
let _e1208 = jpSun;
param_70 = 0.5f;
param_71 = 0.8f;
param_72 = _e1170;
let _e1210 = jpE_f((&param_70), (&param_71), (&param_72));
let _e1213 = s_1[0u];
let _e1223 = jpSky;
let _e1225 = jpSun;
let _e1228 = bq[1u];
let _e1230 = bq[0u];
param_73 = vec2<f32>(((_e1230 * 2.4f) + 1f), 2f);
let _e1234 = noise_f((&param_73));
param_74 = -0.4f;
param_75 = -1.2f;
let _e1239 = bq[0u];
param_76 = _e1239;
let _e1240 = jpE_f((&param_74), (&param_75), (&param_76));
param_77 = 0.01f;
param_78 = -0.01f;
param_79 = (((_e1228 + 0.16f) - (0.16f * max((_e1234 - 0.3f), 0f))) - (0.12f * _e1240));
let _e1243 = jpE_f((&param_77), (&param_78), (&param_79));
param_80 = -0.006f;
param_81 = 0.006f;
param_82 = _e1159;
let _e1247 = jpE_f((&param_80), (&param_81), (&param_82));
phi_7606_ = mix(_e1154, mix(mix((mix(((_e1171 * 0.75f) + (_e1173 * 0.35f)), ((_e1176 * mix(vec3<f32>(0.75f, 0.9f, 1f), _e1179, vec3<f32>(0.5f, 0.5f, 0.5f))) * 0.9f), vec3(_e1184)) + (_e1187 * ((0.8f * exp((_e1188 * -9f))) + (2f * _e1194)))), ((_e1223 * 0.35f) + (_e1225 * 0.15f)), vec3((0.7f * _e1243))), (((_e1199 * mix(vec3<f32>(0.15f, 0.4f, 0.45f), _e1202, vec3<f32>(0.6f, 0.6f, 0.6f))) * (0.35f + (0.5f * _e1170))) + (((_e1208 * 1.4f) * _e1210) * exp((-(abs(_e1213)) / (0.06f + (0.5f * max(_e1159, 0f))))))), vec3(_e1247)), vec3(_e983));
}
let _e1253 = phi_7606_;
let _e1254 = jpHoney;
let _e1255 = jpSun;
let _e1256 = bq[0u];
let _e1258 = bq[1u];
param_83 = clamp(((0.5f + _e1256) + _e1258), 0f, 1f);
let _e1261 = jpSq_f((&param_83));
let _e1265 = jpSky;
let _e1269 = (_e1112 / max(_e1135, 0.02f));
param_84 = 0.82f;
param_85 = 0.9f;
param_86 = _e1269;
let _e1270 = jpE_f((&param_84), (&param_85), (&param_86));
param_87 = 0.9f;
param_88 = 0.99f;
param_89 = _e1269;
let _e1271 = jpE_f((&param_87), (&param_88), (&param_89));
kd = array<f32, 9>(4f, 3f, 2f, 2f, 2f, 1f, 0f, 2f, 3f);
ids = array<i32, 4>(0i, 0i, 0i, 0i);
phi_7612_ = 0i;
phi_7609_ = 0i;
loop {
let _e1282 = phi_7612_;
let _e1284 = phi_7609_;
local = _e1282;
if (_e1284 < select(8i, 9i, (_e694 > 0f))) {
param_90 = _e1284;
let _e1286 = jpFruit_f((&param_90), (&param_91));
let _e1287 = param_91;
let _e1288 = (_e1286 - _e737);
let _e1289 = rd;
let _e1290 = dot(_e1288, _e1289);
let _e1291 = (_e1282 < 4i);
phi_5318_ = _e1291;
if _e1291 {
phi_5318_ = ((dot(_e1288, _e1288) - (_e1290 * _e1290)) < ((1.4f * _e1287) * _e1287));
}
let _e1299 = phi_5318_;
phi_7734_ = _e1282;
if _e1299 {
ids[_e1282] = _e1284;
phi_7734_ = (_e1282 + 1i);
}
let _e1303 = phi_7734_;
local_2 = _e1303;
continue;
} else {
break;
}
continuing {
let _e1958 = local_2;
phi_7612_ = _e1958;
phi_7609_ = (_e1284 + 1i);
}
}
phi_7617_ = mix((_e1091 * (1f + ((0.7f * _e1093) * _e1100))), mix(_e1253, (_e1254 * ((_e1255 * (0.1f + (0.7f * _e1261))) + (_e1265 * 0.1f))), vec3((_e1270 * (0.35f + (0.65f * _e1271))))), vec3(_e1142));
phi_7610_ = 0i;
loop {
let _e1306 = phi_7617_;
let _e1308 = phi_7610_;
local_4 = _e1306;
local_6 = _e1306;
let _e1310 = local;
if (_e1308 < _e1310) {
let _e1313 = ids[_e1308];
let _e1314 = f32(_e1313);
let _e1317 = table_1[_e1313][3u];
param_92 = _e1313;
let _e1318 = jpFruit_f((&param_92), (&param_93));
let _e1319 = param_93;
let _e1320 = (_e1318 - _e737);
let _e1322 = table_1[_e1313];
let _e1324 = normalize(_e1322.xyz);
if (_e1313 == 6i) {
phi_7621_ = vec3<f32>(0.75f, 0f, 0.03f);
} else {
if ((_e1313 == 1i) || (_e1313 == 8i)) {
phi_7620_ = vec3<f32>(1f, 0.75f, 0.06f);
} else {
phi_7620_ = select(vec3<f32>(0.2f, 0.5f, 0.06f), vec3<f32>(1f, 0.27f, 0f), vec3(((_e1313 == 0i) || (_e1313 == 5i))));
}
let _e1335 = phi_7620_;
phi_7621_ = _e1335;
}
let _e1337 = phi_7621_;
let _e1339 = kd[_e1313];
param_94 = _e1339;
let _e1340 = kindColour_f((&param_94));
let _e1343 = given.uOwn[6i];
let _e1350 = (_e1313 == 5i);
if _e1350 {
let _e1352 = given.uPad;
phi_7624_ = _e1352;
} else {
if (_e1313 == 1i) {
let _e1355 = given.uPhrase;
phi_7623_ = _e1355;
} else {
if (_e1313 == 2i) {
let _e1358 = given.uTexture;
phi_7622_ = _e1358;
} else {
phi_7622_ = 0f;
}
let _e1360 = phi_7622_;
phi_7623_ = _e1360;
}
let _e1362 = phi_7623_;
phi_7624_ = _e1362;
}
let _e1364 = phi_7624_;
let _e1367 = (mix(_e1337, _e1340, vec3((0.12f + (0.65f * abs(_e1343))))) * (1f + ((0.5f * _e888) * _e1364)));
let _e1368 = rd;
let _e1369 = dot(_e1320, _e1368);
let _e1372 = length((_e1320 - (_e1368 * _e1369)));
let _e1373 = jpPx;
let _e1380 = given.uTone;
let _e1384 = (((_e1373 * _e1369) * 1.2f) + ((0.016f * abs((_e1369 - 2.4f))) * (1.3f - (0.6f * _e1380))));
let _e1385 = jpSun;
param_95 = (_e763 * _e763);
let _e1387 = jpSq_f((&param_95));
let _e1391 = jpSky;
let _e1393 = ((_e1385 * (0.12f + (1.1f * _e1387))) + (_e1391 * 0.2f));
let _e1394 = (_e1317 == 1f);
phi_5495_ = _e1394;
if !(_e1394) {
phi_5495_ = (_e1343 < -0.5f);
}
let _e1398 = phi_5495_;
if _e1398 {
param_96 = (_e1319 + _e1384);
param_97 = (_e1319 - _e1384);
param_98 = _e1372;
let _e1401 = jpE_f((&param_96), (&param_97), (&param_98));
let _e1402 = rd;
let _e1412 = normalize((((_e1402 * (_e1369 - sqrt(max(((_e1319 * _e1319) - (_e1372 * _e1372)), 0f)))) - _e1320) + vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
let _e1413 = jpSun;
param_99 = clamp((0.5f + (0.5f * dot(_e1412, _e739))), 0f, 1f);
let _e1418 = jpSq_f((&param_99));
param_100 = clamp(-(dot(_e1412, (_e739 + vec3<f32>(0f, 0.3f, 0f)))), 0f, 1f);
let _e1425 = jpSq_f((&param_100));
let _e1428 = jpSky;
let _e1431 = (_e1367 * ((_e1413 * ((0.06f + (0.8f * _e1418)) + _e1425)) + (_e1428 * 0.15f)));
phi_7686_ = _e1431;
if ((_e1343 < 0f) && (_e1317 != 1f)) {
let _e1438 = rd;
param_101 = (1f - clamp(dot(_e1412, -(_e1438)), 0f, 1f));
let _e1443 = jpSq_f((&param_101));
phi_7686_ = (_e1431 + ((((_e1367 * (_e1343 * -1f)) * _e1393) * (0.25f + (0.9f * _e1443))) * 0.6f));
}
let _e1450 = phi_7686_;
let _e1451 = jpSun;
let _e1452 = jpSky;
param_102 = 0.93f;
param_103 = 0.97f;
param_104 = dot(_e1412, vec3<f32>(-0.44f, 0.68f, -0.58f));
let _e1456 = jpE_f((&param_102), (&param_103), (&param_104));
phi_7718_ = (_e1450 + (((_e1451 + _e1452) * 0.7f) * _e1456));
phi_7710_ = _e1393;
phi_7691_ = 0f;
phi_7689_ = _e1401;
} else {
let _e1459 = rd;
let _e1461 = min(dot(_e1459, _e1324), -0.1f);
let _e1463 = normalize(cross(_e1324, vec3<f32>(0f, 1f, 0.02f)));
let _e1464 = cross(_e1463, _e1324);
let _e1469 = (((_e1459 * dot(_e1320, _e1324)) / vec3(_e1461)) - _e1320);
let _e1472 = given.uTravel;
let _e1478 = jpW[1u];
param_105 = (((_e1314 * 0.7f) + ((_e1472 * 0.005f) * (_e1314 - 4.5f))) + _e1478);
let _e1480 = rot_f((&param_105));
let _e1482 = (_e1480 * (1f / _e1319));
let _e1486 = (_e1482 * vec2<f32>(dot(_e1469, _e1463), dot(_e1469, _e1464)));
q_1 = _e1486;
let _e1487 = rd;
let _e1491 = (_e1469 - (_e1487 * ((0.1f * _e1319) / _e1461)));
let _e1492 = (_e1384 / _e1319);
let _e1494 = length(_e1486);
let _e1499 = length((_e1482 * vec2<f32>(dot(_e1491, _e1463), dot(_e1491, _e1464))));
let _e1501 = q_1[1u];
let _e1503 = q_1[0u];
let _e1506 = max(_e1317, 1f);
let _e1508 = ((atan2(_e1501, (_e1503 + 0.00001f)) * _e1506) * 0.15915494f);
let _e1512 = (_e1508 - (floor((_e1508 / _e1506)) * _e1506));
phi_7676_ = _e1499;
phi_7654_ = 0f;
phi_7647_ = _e1494;
if ((_e1343 > 0f) && (_e1317 >= 0.5f)) {
let _e1516 = q_1[1u];
let _e1517 = q_1[0u];
if ((_e1313 == 0i) || _e1350) {
phi_7644_ = 3f;
} else {
phi_7644_ = select(2.5f, 4f, (_e1313 == 1i));
}
let _e1525 = phi_7644_;
let _e1532 = mix(1f, (0.45f + (0.55f * sqrt(abs(cos((atan2(_e1516, (_e1517 + 0.00001f)) * _e1525)))))), _e1343);
phi_7676_ = (_e1499 / _e1532);
phi_7654_ = _e1343;
phi_7647_ = (_e1494 / _e1532);
}
let _e1536 = phi_7676_;
let _e1538 = phi_7654_;
let _e1540 = phi_7647_;
if (_e1317 < 0.5f) {
let _e1542 = q_1[0u];
let _e1544 = q_1[0u];
let _e1547 = q_1[1u];
q_1[1u] = (_e1547 + (((0.2f * _e1542) * _e1544) - 0.06f));
let _e1549 = q_1[1u];
let _e1551 = q_1[0u];
let _e1552 = q_1[0u];
let _e1558 = q_1[0u];
let _e1563 = q_1[0u];
let _e1570 = q_1[0u];
let _e1573 = max((1f + (((abs(_e1549) - ((0.48f * sqrt(clamp((1f - (_e1551 * _e1552)), 0f, 1f))) * (1f - (0.45f * _e1558)))) - (0.014f * sin((_e1563 * 36f)))) * 1.6f)), (abs(_e1570) * 0.98f));
let _e1574 = q_1[0u];
let _e1576 = q_1[1u];
param_106 = 0.1f;
param_107 = 0.4f;
param_108 = abs((fract(((_e1574 * 5f) - (abs(_e1576) * 4f))) - 0.5f));
let _e1583 = jpE_f((&param_106), (&param_107), (&param_108));
let _e1587 = q_1[1u];
param_109 = (_e1492 + 0.031999998f);
param_110 = 0f;
param_111 = abs(_e1587);
let _e1589 = jpE_f((&param_109), (&param_110), (&param_111));
phi_7677_ = (_e1367 * ((0.8f + (0.2f * _e1583)) * (0.8f + (0.6f * _e1589))));
phi_7674_ = _e1573;
phi_7672_ = _e1573;
} else {
let _e1596 = abs((fract(_e1512) - 0.5f));
param_112 = (0.007999999f - _e1492);
param_113 = (_e1492 + 0.031999998f);
param_114 = ((((0.5f - _e1596) * _e1540) * 6.2831855f) / _e1317);
let _e1603 = jpE_f((&param_112), (&param_113), (&param_114));
param_115 = (_e1492 + 0.852f);
param_116 = (0.82799995f - _e1492);
param_117 = _e1540;
let _e1606 = jpE_f((&param_115), (&param_116), (&param_117));
param_118 = (0.088f - _e1492);
param_119 = (_e1492 + 0.112f);
param_120 = _e1540;
let _e1610 = jpE_f((&param_118), (&param_119), (&param_120));
param_121 = 0f;
param_122 = 0.95f;
param_123 = _e1540;
let _e1635 = jpE_f((&param_121), (&param_122), (&param_123));
param_124 = 0.75f;
param_125 = 1f;
param_126 = abs(sin(((_e1512 * 9f) + sin((_e1540 * 5f)))));
let _e1644 = jpE_f((&param_124), (&param_125), (&param_126));
let _e1649 = q_1;
param_127 = (_e1649 * 26f);
let _e1651 = noise_f((&param_127));
let _e1657 = q_1;
param_128 = (_e1492 + 0.252f);
param_129 = (0.16800001f - _e1492);
param_130 = length(_e1657);
let _e1659 = jpE_f((&param_128), (&param_129), (&param_130));
param_131 = (0.88799995f - _e1492);
param_132 = (_e1492 + 0.912f);
param_133 = _e1540;
let _e1667 = jpE_f((&param_131), (&param_132), (&param_133));
let _e1671 = mix(mix((vec3<f32>(0.7f, 0.55f, 0.3f) + (_e1367 * 0.1f)), (_e1367 * 0.75f), vec3(_e1667)), (_e1367 * ((1f + ((0.22f * sin(((_e1512 * 37f) + (4f * sin(((_e1540 * 9f) + (_e1512 * 5f))))))) * sin(((_e1540 * 23f) - (_e1596 * 19f))))) * (0.6f + (0.6f * _e1540)))), vec3(((_e1603 * _e1606) * _e1610)));
phi_7678_ = _e1671;
if (_e1538 > 0f) {
phi_7678_ = mix(_e1671, mix((mix(((_e1367 * _e1367) * 0.7f), ((_e1367 * 1.1f) + vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(_e1635)) * (1f - ((0.16f * _e1644) * _e1540))), (vec3<f32>(0.95f, 0.62f, 0.12f) * (0.6f + (0.5f * _e1651))), vec3(_e1659)), vec3(_e1538));
}
let _e1676 = phi_7678_;
phi_7677_ = _e1676;
phi_7674_ = _e1536;
phi_7672_ = _e1540;
}
let _e1678 = phi_7677_;
let _e1680 = phi_7674_;
let _e1682 = phi_7672_;
let _e1688 = (_e1393 * (0.9f + ((0.45f * dot(_e1491.xy, vec2<f32>(0.6f, 0.8f))) / _e1319)));
let _e1689 = (1f + _e1492);
let _e1690 = (1f - _e1492);
param_134 = _e1689;
param_135 = _e1690;
param_136 = _e1682;
let _e1691 = jpE_f((&param_134), (&param_135), (&param_136));
param_137 = _e1689;
param_138 = _e1690;
param_139 = _e1680;
let _e1692 = jpE_f((&param_137), (&param_138), (&param_139));
let _e1694 = jpSun;
let _e1696 = rd;
let _e1698 = jpL;
phi_7718_ = ((_e1678 * _e1688) + ((_e1694 * 0.3f) * pow(clamp((0.5f + (0.5f * dot(reflect(_e1696, _e1324), _e1698))), 0f, 1f), 12f)));
phi_7710_ = _e1688;
phi_7691_ = _e1692;
phi_7689_ = _e1691;
}
let _e1707 = phi_7718_;
let _e1709 = phi_7710_;
let _e1711 = phi_7691_;
let _e1713 = phi_7689_;
let _e1716 = clamp(((_e1319 * 12f) - 0.1f), 0f, 1f);
let _e1721 = (_e1369 * 0.5f);
param_140 = ((_e1367 * 0.35f) * _e1709);
param_141 = _e763;
param_142 = _e1721;
let _e1722 = jpFog_f((&param_140), (&param_141), (&param_142));
param_143 = _e1707;
param_144 = _e763;
param_145 = _e1721;
let _e1725 = jpFog_f((&param_143), (&param_144), (&param_145));
local_3 = mix(mix(_e1306, _e1722, vec3((_e1711 * _e1716))), _e1725, vec3((_e1713 * _e1716)));
continue;
} else {
break;
}
continuing {
let _e1964 = local_3;
phi_7617_ = _e1964;
phi_7610_ = (_e1308 + 1i);
}
}
let _e1731 = given.uOwn[6i];
let _e1994 = local_6;
phi_7616_ = _e1994;
if (_e1731 < 0f) {
let _e1988 = local_4;
phi_7619_ = _e1988;
phi_7613_ = 0i;
loop {
let _e1734 = phi_7619_;
let _e1736 = phi_7613_;
local_7 = _e1734;
if (_e1736 < 3i) {
let _e1738 = f32(_e1736);
param_146 = 0f;
param_147 = 0.5f;
param_148 = -(_e1731);
let _e1742 = jpE_f((&param_146), (&param_147), (&param_148));
let _e1743 = (mix(0.22f, 0.36f, (_e1738 * 0.5f)) * _e1742);
let _e1744 = (*p_4);
let _e1753 = (*p_4);
let _e1760 = (((_e1744 * (5.6f - (1.6f * _e1738))) + vec2<f32>((5.3f * _e1738), ((-0.02f * _e1738) * _e721))) + (sin(((_e1753.yx * 3f) + vec2(_e1738))) * 0.25f));
let _e1761 = floor(_e1760);
param_149 = ((_e1761 - (floor((_e1761 / vec2<f32>(61f, 61f))) * vec2<f32>(61f, 61f))) + vec2((_e1738 * 7f)));
let _e1769 = hash22_f((&param_149));
h_1 = _e1769;
let _e1771 = h_1[0u];
let _e1776 = h_1[1u];
let _e1779 = (((_e1743 * (0.45f + (0.55f * _e1771))) * step(0.42f, _e1776)) + 0.001f);
let _e1788 = (((fract(_e1760) - vec2<f32>(0.5f, 0.5f)) - ((_e1769 - vec2<f32>(0.5f, 0.5f)) * (1f - (2f * _e1743)))) / vec2(_e1779));
let _e1789 = dot(_e1788, _e1788);
let _e1790 = jpPx;
let _e1797 = given.uTone;
let _e1801 = ((((_e1790 * 6f) / _e1779) + 0.02f) + ((0.1f * (2f - _e1738)) * (1f - (0.5f * _e1797))));
param_150 = (1f + _e1801);
param_151 = (1f - _e1801);
param_152 = sqrt(_e1789);
let _e1805 = jpE_f((&param_150), (&param_151), (&param_152));
let _e1816 = vec3<f32>(_e1788.x, _e1788.y, -(sqrt(max((1f - _e1789), 0f))));
let _e1817 = h_1[0u];
param_153 = (4f * fract(((_e1817 * 7f) + 0.2f)));
let _e1822 = kindColour_f((&param_153));
let _e1827 = jpSun;
param_154 = clamp((0.5f + (0.5f * dot(_e1816, _e739))), 0f, 1f);
let _e1832 = jpSq_f((&param_154));
let _e1840 = jpSky;
let _e1844 = jpSun;
let _e1845 = jpSky;
param_155 = 0.92f;
param_156 = 0.97f;
param_157 = dot(_e1816, vec3<f32>(-0.44f, 0.68f, -0.58f));
let _e1849 = jpE_f((&param_155), (&param_156), (&param_157));
param_158 = (((((_e1822 * _e1822) * 0.8f) + (_e1822 * 0.1f)) * ((_e1827 * ((0.08f + (0.9f * _e1832)) + (((0.5f * _e763) * _e763) * _e1789))) + (_e1840 * 0.18f))) + (((_e1844 + _e1845) * 0.8f) * _e1849));
param_159 = _e763;
param_160 = (1.9f - (0.7f * _e1738));
let _e1854 = jpFog_f((&param_158), (&param_159), (&param_160));
local_5 = mix(_e1734, _e1854, vec3(((_e1805 * step(0.02f, _e1779)) * (1f - _e1142))));
continue;
} else {
break;
}
continuing {
let _e1990 = local_5;
phi_7619_ = _e1990;
phi_7613_ = (_e1736 + 1i);
}
}
let _e1996 = local_7;
phi_7616_ = _e1996;
}
let _e1859 = phi_7616_;
phi_7615_ = _e1859;
phi_7614_ = 0i;
loop {
let _e1861 = phi_7615_;
let _e1863 = phi_7614_;
local_1 = _e1861;
if (_e1863 < 2i) {
let _e1865 = (*p_4);
let _e1866 = f32(_e1863);
let _e1872 = ((_e1865 * (5f + (4f * _e1866))) + vec2((3.7f * _e1866)));
param_161 = floor(_e1872);
let _e1874 = hash22_f((&param_161));
h_2 = _e1874;
let _e1876 = h_2[0u];
let _e1878 = h_2[0u];
let _e1882 = h_2[1u];
let _e1885 = given.uTexture;
param_162 = 0f;
param_163 = 0.25f;
param_164 = ((_e1882 - 0.78f) + (0.5f * _e1885));
let _e1888 = jpE_f((&param_162), (&param_163), (&param_164));
let _e1889 = ((0.05f + ((0.17f * _e1876) * _e1878)) * _e1888);
let _e1890 = (_e1889 + 0.001f);
let _e1897 = (((fract(_e1872) - vec2<f32>(0.5f, 0.5f)) - ((_e1874 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) / vec2(_e1890));
q_2 = _e1897;
let _e1898 = length(_e1897);
let _e1899 = jpPx;
let _e1902 = ((_e1899 * 8f) / (_e1889 + 0.021f));
param_165 = (1f + _e1902);
param_166 = (1f - _e1902);
param_167 = _e1898;
let _e1905 = jpE_f((&param_165), (&param_166), (&param_167));
param_168 = 0.01f;
param_169 = 0.04f;
param_170 = _e1890;
let _e1906 = jpE_f((&param_168), (&param_169), (&param_170));
let _e1909 = ((_e1905 * _e1906) * (1f - _e1142));
param_171 = 0.5f;
param_172 = 1f;
param_173 = _e1898;
let _e1911 = jpE_f((&param_171), (&param_172), (&param_173));
let _e1915 = jpSun;
let _e1916 = jpSky;
param_174 = 0.95f;
param_175 = 0.6f;
param_176 = _e1898;
let _e1919 = jpE_f((&param_174), (&param_175), (&param_176));
let _e1922 = q_2[0u];
let _e1926 = q_2[1u];
let _e1932 = given.uKeys;
param_177 = (0.25f + _e1902);
param_178 = 0.2f;
param_179 = length((_e1897 - vec2<f32>(0.35f, 0.45f)));
let _e1938 = jpE_f((&param_177), (&param_178), (&param_179));
local_8 = ((_e1861 * (1f - ((0.45f * _e1909) * _e1911))) + (((_e1915 + _e1916) * _e1909) * (((0.3f * _e1919) * clamp(((_e1922 * -0.6f) - (_e1926 * 0.8f)), 0f, 1f)) + ((0.5f + (2f * _e1932)) * _e1938))));
continue;
} else {
break;
}
continuing {
let _e1999 = local_8;
phi_7615_ = _e1999;
phi_7614_ = (_e1863 + 1i);
}
}
let _e1945 = local_1;
return _e1945;
}
fn jpRoom_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var a_2: vec2<f32>;
var b_1: vec2<f32>;
var param_180: f32;
var param_181: f32;
var param_182: f32;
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
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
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
var phi_7374_: vec3<f32>;
var phi_7377_: vec3<f32>;
var phi_7376_: vec3<f32>;
let _e546 = (*rd_1);
let _e549 = (*rd_1)[2u];
let _e553 = (_e546.xy / vec2((abs(_e549) + 0.12f)));
a_2 = _e553;
b_1 = (_e553 - vec2<f32>(0.41f, 0.42f));
param_180 = -0.15f;
param_181 = 0.15f;
let _e555 = (*rd_1)[2u];
param_182 = _e555;
let _e556 = jpE_f((&param_180), (&param_181), (&param_182));
let _e557 = jpSky;
let _e559 = a_2[0u];
let _e561 = a_2[1u];
param_183 = -0.7f;
param_184 = 0.75f;
param_185 = (_e559 + (0.25f * _e561));
let _e564 = jpE_f((&param_183), (&param_184), (&param_185));
let _e569 = b_1[0u];
let _e572 = b_1[1u];
param_186 = 0.01f;
param_187 = 0.04f;
param_188 = min(abs(_e569), abs((_e572 + 0.425f)));
let _e576 = jpE_f((&param_186), (&param_187), (&param_188));
let _e577 = jpSun;
let _e579 = jpSky;
let _e582 = b_1[0u];
let _e585 = b_1[1u];
param_189 = 0.04f;
param_190 = -0.03f;
param_191 = max((abs(_e582) - 0.14f), (abs(_e585) - 0.46f));
let _e589 = jpE_f((&param_189), (&param_190), (&param_191));
let _e595 = ((_e557 * mix(vec3<f32>(0.07f, 0.14f, 0.17f), vec3<f32>(0.5f, 0.47f, 0.42f), vec3(_e564))) + (((((_e577 * 1.5f) + (_e579 * 0.3f)) * _e589) * (0.3f + (0.7f * _e576))) * _e556));
b_1 = abs((_e553 - vec2<f32>(-0.75f, 0.75f)));
let _e598 = jpSky;
let _e600 = b_1[0u];
let _e602 = b_1[1u];
param_192 = 0.06f;
param_193 = -0.06f;
param_194 = max((_e600 - 0.3f), (_e602 - 0.42f));
let _e605 = jpE_f((&param_192), (&param_193), (&param_194));
let _e607 = b_1[0u];
let _e608 = b_1[1u];
param_195 = 0.02f;
param_196 = 0.07f;
param_197 = min(_e607, _e608);
let _e610 = jpE_f((&param_195), (&param_196), (&param_197));
let _e613 = ((((_e598 * 4.5f) * _e605) * _e610) * (1f - _e556));
let _e616 = given.uOwn[7i];
phi_7374_ = _e595;
if (_e616 < 0f) {
let _e618 = jpSky;
let _e619 = a_2[1u];
param_198 = (_e619 - 0.02f);
param_199 = 0.35f;
let _e621 = jpBell_f((&param_198), (&param_199));
let _e626 = jpSun;
param_200 = length(((_e553 * vec2<f32>(0.7f, 1f)) - vec2<f32>(-0.05f, 0.25f)));
param_201 = 0.55f;
let _e631 = jpBell_f((&param_200), (&param_201));
phi_7374_ = mix(_e595, ((_e618 * (0.03f + ((0.16f * _e621) * _e556))) + (((_e626 * 0.1f) * _e631) * _e556)), vec3(-(_e616)));
}
let _e639 = phi_7374_;
phi_7377_ = _e613;
phi_7376_ = _e639;
if (_e616 > 0f) {
let _e642 = (*rd_1)[1u];
let _e643 = (*rd_1);
let _e645 = clamp(dot(_e643, vec3<f32>(0.41750246f, 0.15904856f, 0.89464813f)), 0f, 1f);
let _e647 = (*rd_1)[0u];
let _e648 = (*rd_1)[2u];
param_202 = vec2<f32>(((atan2(_e647, (_e648 + 0.00001f)) * 2.6f) + 3f), 1f);
let _e654 = noise_f((&param_202));
let _e657 = (*rd_1)[0u];
let _e658 = (*rd_1)[2u];
param_203 = vec2<f32>((atan2(_e657, (_e658 + 0.00001f)) * 14f), 5f);
let _e663 = noise_f((&param_203));
let _e666 = jpSun;
let _e668 = jpSky;
let _e671 = jpSky;
let _e674 = given.uKind[3i];
param_204 = -0.02f;
param_205 = 0.55f;
param_206 = _e642;
let _e678 = jpE_f((&param_204), (&param_205), (&param_206));
let _e681 = jpSun;
param_207 = 0.9986f;
param_208 = 0.9994f;
param_209 = _e645;
let _e684 = jpE_f((&param_207), (&param_208), (&param_209));
let _e688 = (mix(((_e666 * 0.55f) + (_e668 * 0.35f)), ((_e671 * mix(vec3<f32>(0.8f, 0.8f, 0.8f), _e674, vec3<f32>(0.45f, 0.45f, 0.45f))) * 0.85f), vec3(_e678)) + (_e681 * ((0.5f * pow(_e645, 12f)) + (2.2f * _e684))));
let _e689 = jpSky;
let _e693 = given.uKind[2i];
let _e696 = jpSun;
param_210 = 0.004f;
param_211 = -0.004f;
param_212 = (_e642 - ((0.035f + (0.07f * _e654)) + (0.02f * _e663)));
let _e701 = jpE_f((&param_210), (&param_211), (&param_212));
phi_7377_ = (_e613 * (1f - (0.8f * _e616)));
phi_7376_ = mix(_e639, mix(_e688, mix(_e688, (((_e689 * 0.35f) * (_e693 + vec3<f32>(0.3f, 0.3f, 0.3f))) + (_e696 * 0.12f)), vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(_e701)), vec3(_e616));
}
let _e710 = phi_7377_;
let _e712 = phi_7376_;
return (_e712 + _e710);
}
fn smin_f(a_3: ptr<function, f32>, b_2: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e513 = (*b_2);
let _e514 = (*a_3);
let _e517 = (*k_1);
let _e520 = clamp((0.5f + ((0.5f * (_e513 - _e514)) / _e517)), 0f, 1f);
let _e521 = (*b_2);
let _e522 = (*a_3);
let _e524 = (*k_1);
return (mix(_e521, _e522, _e520) - ((_e524 * _e520) * (1f - _e520)));
}
fn jpDrum_f(r_1: ptr<function, f32>, y: ptr<function, f32>, R_1: ptr<function, f32>, lo: ptr<function, f32>, hi: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
var d: vec2<f32>;
let _e517 = (*r_1);
let _e518 = (*R_1);
let _e520 = (*y);
let _e521 = (*lo);
let _e522 = (*hi);
let _e527 = (*hi);
let _e528 = (*lo);
let _e533 = (*k_2);
let _e535 = (vec2<f32>((_e517 - _e518), (abs((_e520 - (0.5f * (_e521 + _e522)))) - (0.5f * (_e527 - _e528)))) + vec2(_e533));
d = _e535;
let _e539 = d[0u];
let _e541 = d[1u];
let _e545 = (*k_2);
return ((length(max(_e535, vec2<f32>(0f, 0f))) + min(max(_e539, _e541), 0f)) - _e545);
}
fn jpLobe_f(c_7: ptr<function, vec2<f32>>, n: ptr<function, i32>) -> f32 {
var phi_7366_: i32;
phi_7366_ = 0i;
loop {
let _e513 = phi_7366_;
let _e514 = (*n);
if (_e513 < _e514) {
let _e517 = (*c_7)[0u];
let _e518 = (*c_7)[0u];
let _e521 = (*c_7)[1u];
let _e522 = (*c_7)[1u];
let _e525 = (*c_7)[0u];
let _e527 = (*c_7)[1u];
(*c_7) = vec2<f32>(((_e517 * _e518) - (_e521 * _e522)), ((2f * _e525) * _e527));
continue;
} else {
break;
}
continuing {
phi_7366_ = (_e513 + 1i);
}
}
let _e532 = (*c_7)[0u];
return sqrt((0.54f + (0.46f * _e532)));
}
fn jpR_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var phi_7365_: f32;
let _e511 = (*q_3);
let _e512 = length(_e511);
let _e515 = given.uOwn[6i];
phi_7365_ = _e512;
if (_e515 > 0f) {
let _e517 = (*q_3);
let _e518 = (*q_3);
let _e519 = (_e517 * _e518);
let _e524 = sqrt(sqrt((dot((_e519 * _e519), vec2<f32>(1f, 1f)) + 0.00000001f)));
let _e528 = (*q_3)[0u];
let _e531 = (*q_3)[1u];
let _e533 = max(abs(_e528), abs(_e531));
phi_7365_ = mix(_e512, (0.49f * (_e524 + _e533)), _e515);
}
let _e539 = phi_7365_;
return (_e539 + 0.0001f);
}
fn jpTower_f(q_4: ptr<function, vec3<f32>>, R_2: ptr<function, f32>, H: ptr<function, f32>) -> f32 {
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: i32;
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
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var phi_7367_: vec2<f32>;
let _e537 = (*q_4);
param_213 = _e537.xz;
let _e539 = jpR_f((&param_213));
let _e541 = (*q_4)[1u];
let _e542 = jpFl;
let _e546 = given.uOwn[6i];
if (_e546 > 0f) {
let _e548 = (*q_4);
let _e550 = (*q_4);
phi_7367_ = (_e548.xz / vec2((length(_e550.xz) + 0.0001f)));
} else {
let _e556 = (*q_4);
phi_7367_ = (_e556.xz / vec2(_e539));
}
let _e561 = phi_7367_;
param_214 = _e561;
param_215 = 3i;
let _e562 = jpLobe_f((&param_214), (&param_215));
let _e564 = ((_e542 * 0.075f) * (_e562 - 0.8f));
let _e566 = (*R_2);
param_216 = (_e539 - _e564);
param_217 = _e541;
param_218 = (_e566 - (0.07f * _e541));
param_219 = -0.2f;
let _e569 = (*H);
param_220 = _e569;
param_221 = 0.1f;
let _e570 = jpDrum_f((&param_216), (&param_217), (&param_218), (&param_219), (&param_220), (&param_221));
let _e573 = (*R_2);
let _e575 = (*H);
let _e577 = (*H);
param_222 = (_e539 - (_e564 * 0.7f));
param_223 = _e541;
param_224 = (_e573 * 0.72f);
param_225 = (_e575 - 0.1f);
param_226 = (_e577 + 0.2f);
param_227 = 0.07f;
let _e579 = jpDrum_f((&param_222), (&param_223), (&param_224), (&param_225), (&param_226), (&param_227));
param_228 = _e570;
param_229 = _e579;
param_230 = 0.05f;
let _e580 = smin_f((&param_228), (&param_229), (&param_230));
let _e583 = (*H);
let _e589 = (*R_2);
param_231 = _e580;
param_232 = (length(vec2<f32>((_e539 - (0.4f * _e564)), (((_e541 - _e583) - 0.2f) * 0.8f))) - (_e589 * 0.56f));
param_233 = 0.05f;
let _e592 = smin_f((&param_231), (&param_232), (&param_233));
let _e593 = (*H);
let _e595 = (*H);
let _e602 = (*H);
param_234 = _e592;
param_235 = ((length(vec2<f32>(_e539, (_e541 - clamp(_e541, (_e593 + 0.2f), (_e595 + 0.6f))))) - 0.1f) + (0.16f * max(((_e541 - _e602) - 0.35f), 0f)));
param_236 = 0.12f;
let _e608 = smin_f((&param_234), (&param_235), (&param_236));
return _e608;
}
fn jpMap_f(p_5: ptr<function, vec3<f32>>) -> f32 {
var q_5: vec3<f32>;
var param_237: vec2<f32>;
var param_238: i32;
var param_239: vec2<f32>;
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
var param_258: f32;
var param_259: f32;
var param_260: f32;
var e: vec2<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var w_2: vec2<f32>;
var param_264: vec3<f32>;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var phi_7368_: f32;
var phi_7369_: vec2<f32>;
var phi_7371_: f32;
let _e548 = (*p_5)[1u];
let _e549 = jpH;
let _e550 = (_e548 / _e549);
let _e553 = (_e550 * (0.4f + (0.3f * _e550)));
let _e555 = jpW[0u];
let _e558 = (*p_5);
let _e560 = (_e558.xz - (vec2<f32>(1f, 0.35f) * (_e555 * _e553)));
(*p_5)[0u] = _e560.x;
(*p_5)[2u] = _e560.y;
let _e565 = (*p_5);
q_5 = (_e565 - vec3<f32>(0.5f, 0f, 0f));
q_5[1u] = _e550;
let _e569 = jpW[2u];
let _e572 = (1f + (_e569 * (0.55f - _e550)));
let _e574 = jpLean[0i];
let _e576 = q_5;
let _e578 = (_e576.xz - (_e574 * _e553));
q_5[0u] = _e578.x;
q_5[2u] = _e578.y;
let _e583 = q_5;
let _e585 = (_e583.xz * _e572);
q_5[0u] = _e585.x;
q_5[2u] = _e585.y;
let _e588 = q_5;
let _e589 = _e588.xz;
let _e591 = (length(_e589) + 0.0001f);
let _e593 = given.uTravel;
let _e595 = jpTw;
let _e597 = jpW[1u];
let _e600 = ((_e593 * 0.02f) + ((_e595 + _e597) * _e550));
let _e601 = cos(_e600);
let _e602 = sin(_e600);
let _e609 = ((mat2x2<f32>(vec2<f32>(_e601, -(_e602)), vec2<f32>(_e602, _e601)) * _e589) / vec2(_e591));
let _e610 = jpFl;
param_237 = _e609;
param_238 = 4i;
let _e612 = jpLobe_f((&param_237), (&param_238));
let _e614 = ((_e610 * 0.085f) * (_e612 - 0.8f));
let _e617 = given.uOwn[6i];
phi_7368_ = _e591;
if (_e617 > 0f) {
param_239 = (_e609 * _e591);
let _e620 = jpR_f((&param_239));
phi_7368_ = mix(_e591, _e620, _e617);
}
let _e623 = phi_7368_;
param_240 = (_e623 - _e614);
param_241 = _e550;
param_242 = (0.98f - (0.1f * _e550));
param_243 = -0.2f;
param_244 = 0.56f;
param_245 = 0.1f;
let _e627 = jpDrum_f((&param_240), (&param_241), (&param_242), (&param_243), (&param_244), (&param_245));
param_246 = (_e623 - (_e614 * 0.9f));
param_247 = _e550;
param_248 = (0.64f - (0.06f * _e550));
param_249 = 0.4f;
param_250 = 1.08f;
param_251 = 0.09f;
let _e632 = jpDrum_f((&param_246), (&param_247), (&param_248), (&param_249), (&param_250), (&param_251));
param_252 = _e627;
param_253 = _e632;
param_254 = 0.06f;
let _e633 = smin_f((&param_252), (&param_253), (&param_254));
param_255 = _e633;
param_256 = (length(vec2<f32>((_e623 - (_e614 * 0.8f)), ((_e550 - 1.1f) * 0.86f))) - 0.5f);
param_257 = 0.05f;
let _e641 = smin_f((&param_255), (&param_256), (&param_257));
param_258 = _e641;
param_259 = ((length(vec2<f32>(_e623, (_e550 - clamp(_e550, 1.5f, 1.8f)))) - 0.115f) + (0.22f * max((_e550 - 1.6f), 0f)));
param_260 = 0.14f;
let _e651 = smin_f((&param_258), (&param_259), (&param_260));
e = abs((_e609 * _e623));
let _e655 = e[0u];
let _e657 = e[1u];
if (_e655 < _e657) {
let _e659 = e;
phi_7369_ = _e659.yx;
} else {
let _e661 = e;
phi_7369_ = _e661;
}
let _e663 = phi_7369_;
let _e664 = (_e663 - vec2<f32>(0.7160225f, 0.2965925f));
e = _e664;
let _e668 = clamp(((_e550 - 0.45f) * 2.173913f), 0f, 1f);
let _e679 = max(-(_e617), 0f);
param_261 = _e651;
param_262 = ((((length(vec2<f32>(length(_e664), (_e550 - clamp(_e550, 0.4f, 0.88f)))) - 0.185f) + ((0.11f * _e668) * _e668)) * 0.9f) + (0.35f * _e679));
param_263 = 0.05f;
let _e682 = smin_f((&param_261), (&param_262), (&param_263));
let _e683 = jpCut;
phi_7371_ = _e682;
if (_e683 > 0.001f) {
let _e685 = (*p_5);
let _e686 = _e685.xz;
w_2 = (_e686 - vec2<f32>(0.45f, -0.12f));
let _e690 = w_2[0u];
let _e692 = w_2[1u];
let _e697 = w_2[1u];
let _e698 = jpCut;
phi_7371_ = max(_e682, -(((abs((_e690 + (0.45f * _e692))) * 0.91f) + ((_e697 * _e698) * 0.6f))));
}
let _e705 = phi_7371_;
let _e706 = (*p_5)[0u];
let _e707 = (_e706 < 0.62f);
let _e708 = (*p_5);
q_5 = (_e708 - select(vec3<f32>(1.95f, 0f, -0.42f), vec3<f32>(-0.72f, 0f, 0.62f), vec3(_e707)));
q_5[1u] = _e550;
let _e714 = jpLean[select(2i, 1i, _e707)];
let _e716 = q_5;
let _e718 = (_e716.xz - (_e714 * _e553));
q_5[0u] = _e718.x;
q_5[2u] = _e718.y;
let _e721 = q_5;
let _e723 = (_e721.xz * _e572);
q_5[0u] = _e723.x;
q_5[2u] = _e723.y;
let _e728 = q_5;
param_264 = _e728;
param_265 = select(0.5f, 0.44f, _e707);
param_266 = select(1.12f, 1.02f, _e707);
let _e729 = jpTower_f((&param_264), (&param_265), (&param_266));
param_267 = _e705;
param_268 = (_e729 + _e679);
param_269 = 0.12f;
let _e731 = smin_f((&param_267), (&param_268), (&param_269));
let _e732 = jpH;
let _e735 = jpTw;
return ((_e731 * min(_e732, 1f)) * (1.05f - (0.4f * min(_e735, 0.9f))));
}
fn jp3_f(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>, c_8: ptr<function, vec3<f32>>, m_1: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e514 = (*a_4);
let _e515 = (*b_3);
let _e516 = (*a_4);
let _e519 = (*m_1)[0u];
let _e522 = (*c_8);
let _e523 = (*b_3);
let _e526 = (*m_1)[1u];
return ((_e514 + ((_e515 - _e516) * _e519)) + ((_e522 - _e523) * _e526));
}
fn jpLay_f(y0_: ptr<function, f32>, y1_: ptr<function, f32>) -> vec2<f32> {
let _e512 = (*y1_);
let _e513 = (*y0_);
let _e515 = jpH;
let _e516 = ((_e512 - _e513) / _e515);
let _e520 = (*y0_);
let _e521 = jpH;
let _e524 = (vec2((_e520 / _e521)) - vec2<f32>(0.76f, 1.2f));
let _e525 = vec2(select(_e516, 0.02f, (abs(_e516) < 0.02f)));
return clamp(((max((_e524 + _e525), vec2<f32>(0f, 0f)) - max(_e524, vec2<f32>(0f, 0f))) / _e525), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
}
fn jpNormal_f(p_6: ptr<function, vec3<f32>>, e_1: ptr<function, f32>, d_1: ptr<function, f32>) -> vec3<f32> {
var param_270: vec3<f32>;
var phi_7373_: vec3<f32>;
var phi_7372_: i32;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
phi_7373_ = vec3<f32>(0f, 0.00001f, 0f);
phi_7372_ = 0i;
loop {
let _e515 = phi_7373_;
let _e517 = phi_7372_;
local_9 = _e515;
if (_e517 < 3i) {
let _e525 = vec3<f32>(select(0f, 1f, (_e517 == 0i)), select(0f, 1f, (_e517 == 1i)), select(0f, 1f, (_e517 == 2i)));
let _e526 = (*p_6);
let _e527 = (*e_1);
param_270 = (_e526 + (_e525 * _e527));
let _e530 = jpMap_f((&param_270));
let _e531 = (*d_1);
local_10 = (_e515 + (_e525 * (_e530 - _e531)));
continue;
} else {
break;
}
continuing {
let _e541 = local_10;
phi_7373_ = _e541;
phi_7372_ = (_e517 + 1i);
}
}
let _e537 = local_9;
return normalize(_e537);
}
fn jpGel_f(pos: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, d_2: ptr<function, f32>) -> vec3<f32> {
var ri: vec3<f32>;
var q_6: vec3<f32>;
var qa: vec3<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: f32;
var param_283: f32;
var m_2: vec3<f32>;
var param_284: f32;
var param_285: f32;
var param_286: vec3<f32>;
var param_287: vec3<f32>;
var param_288: vec3<f32>;
var param_289: vec2<f32>;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var param_295: vec3<f32>;
var param_296: vec2<f32>;
var cc: vec2<f32>;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var e_2: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: vec3<f32>;
var rEx: vec3<f32>;
var rf: vec3<f32>;
var param_303: vec3<f32>;
var fall: vec2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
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
var w_3: vec2<f32>;
var param_324: f32;
var param_325: f32;
var phi_7460_: vec3<f32>;
var phi_7450_: vec3<f32>;
var phi_7439_: f32;
var phi_7431_: i32;
var phi_7502_: bool;
var phi_7487_: vec3<f32>;
var phi_7432_: f32;
var phi_7434_: f32;
var phi_7457_: vec3<f32>;
var phi_7447_: vec3<f32>;
var phi_7440_: f32;
var phi_7436_: f32;
var phi_7435_: i32;
var phi_7442_: vec2<f32>;
var phi_7443_: f32;
var phi_7535_: vec3<f32>;
var phi_7534_: vec3<f32>;
var phi_7533_: f32;
var phi_7503_: bool;
var phi_7476_: vec3<f32>;
var phi_7484_: vec3<f32>;
var local_11: vec3<f32>;
var phi_7531_: vec3<f32>;
var phi_7496_: vec3<f32>;
var phi_7495_: i32;
var phi_7541_: vec3<f32>;
var phi_7536_: vec3<f32>;
var local_12: vec3<f32>;
var phi_7497_: vec3<f32>;
var local_13: bool;
var phi_3429_: bool;
var phi_7514_: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: f32;
var local_22: bool;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
let _e578 = (*rd_2);
ri = _e578;
let _e579 = (*pos);
q_6 = _e579;
let _e580 = (*pos);
let _e581 = (_e580 - vec3<f32>(0.5f, 0f, 0f));
qa = _e581;
let _e583 = length(_e581.xz);
let _e584 = jpH;
param_271 = 0.66f;
param_272 = 0.8f;
param_273 = _e583;
let _e586 = jpE_f((&param_271), (&param_272), (&param_273));
param_274 = 1.15f;
param_275 = 1.02f;
param_276 = _e583;
let _e588 = jpE_f((&param_274), (&param_275), (&param_276));
let _e590 = (*pos);
let _e596 = given.uOwn[6i];
let _e598 = max(-(_e596), 0f);
param_277 = 0.5f;
param_278 = 0.62f;
param_279 = (length((_e590.xz - vec2<f32>(-0.72f, 0.62f))) + _e598);
let _e600 = jpE_f((&param_277), (&param_278), (&param_279));
let _e603 = (((((0.3f * _e584) * _e586) * _e588) * _e600) * (1f - _e598));
let _e605 = qa[2u];
let _e607 = qa[0u];
let _e611 = given.uTravel;
let _e614 = jpTw;
let _e616 = (*pos)[1u];
param_280 = abs(((fract((((atan2(_e605, (_e607 + 0.00001f)) + (_e611 * 0.02f)) + (_e614 * _e616)) * 0.15915494f)) * 2f) - 1f));
let _e624 = band_f((&param_280));
phi_7460_ = vec3<f32>(0f, 0f, 0f);
phi_7450_ = vec3<f32>(1f, 1f, 1f);
phi_7439_ = 0f;
phi_7431_ = 0i;
phi_7502_ = false;
phi_7487_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e626 = phi_7460_;
let _e628 = phi_7450_;
let _e630 = phi_7439_;
let _e632 = phi_7431_;
let _e634 = phi_7502_;
let _e636 = phi_7487_;
local_11 = _e636;
local_13 = _e634;
local_14 = _e636;
local_15 = _e628;
local_16 = _e626;
local_18 = _e636;
phi_7476_ = _e636;
if (_e632 < 2i) {
if (_e632 == 0i) {
phi_7432_ = 0.006f;
} else {
phi_7432_ = (0.05f - (0.09f * _e603));
}
let _e642 = phi_7432_;
let _e643 = q_6;
param_281 = _e643;
param_282 = _e642;
let _e644 = (*d_2);
param_283 = _e644;
let _e645 = jpNormal_f((&param_281), (&param_282), (&param_283));
local_23 = _e645;
if (_e632 == 1i) {
phi_7476_ = _e645;
break;
}
let _e647 = (*rd_2);
ri = refract(_e647, _e645, 0.735f);
let _e650 = ri[1u];
if (_e650 < -0.001f) {
let _e652 = (*pos)[1u];
let _e654 = ri[1u];
phi_7434_ = (-(_e652) / _e654);
} else {
phi_7434_ = 1000f;
}
let _e657 = phi_7434_;
phi_7457_ = _e626;
phi_7447_ = _e628;
phi_7440_ = 0.04f;
phi_7436_ = _e630;
phi_7435_ = 0i;
loop {
let _e659 = phi_7457_;
let _e661 = phi_7447_;
let _e663 = phi_7440_;
let _e665 = phi_7436_;
let _e667 = phi_7435_;
phi_7535_ = _e659;
phi_7534_ = _e661;
phi_7533_ = _e665;
phi_7503_ = _e634;
if (_e667 < 8i) {
let _e669 = (*pos)[1u];
let _e670 = ri[1u];
let _e674 = min(_e663, (_e657 - _e665));
let _e675 = (*pos);
let _e676 = ri;
let _e680 = (_e675 + (_e676 * (_e665 + (0.5f * _e674))));
m_2 = _e680;
let _e681 = (_e665 + _e674);
let _e682 = (*pos);
q_6 = (_e682 + (_e676 * _e681));
let _e687 = q_6[1u];
param_284 = ((_e669 + (_e670 * _e665)) - _e603);
param_285 = (_e687 - _e603);
let _e689 = jpLay_f((&param_284), (&param_285));
let _e690 = jpS0_;
param_286 = _e690;
let _e691 = jpS1_;
param_287 = _e691;
let _e692 = jpS2_;
param_288 = _e692;
param_289 = _e689;
let _e693 = jp3_f((&param_286), (&param_287), (&param_288), (&param_289));
let _e695 = (*pos)[1u];
let _e696 = jpH;
param_290 = 0.6f;
param_291 = 0.74f;
param_292 = (_e695 / _e696);
let _e698 = jpE_f((&param_290), (&param_291), (&param_292));
let _e701 = (_e693 * (1f + ((3.5f * _e603) * _e698)));
let _e702 = jpT0_;
param_293 = _e702;
let _e703 = jpT1_;
param_294 = _e703;
let _e704 = jpT2_;
param_295 = _e704;
param_296 = _e689;
let _e705 = jp3_f((&param_293), (&param_294), (&param_295), (&param_296));
let _e707 = m_2[0u];
local_27 = _e681;
if (_e707 < -0.35f) {
phi_7442_ = vec2<f32>(-0.72f, 0.62f);
} else {
let _e709 = m_2[0u];
phi_7442_ = select(vec2<f32>(0.5f, 0f), vec2<f32>(1.95f, -0.42f), vec2((_e709 > 1.42f)));
}
let _e714 = phi_7442_;
cc = _e714;
if (_e596 <= -0.5f) {
cc = vec2<f32>(0.5f, 0f);
}
let _e717 = cc[0u];
if (_e717 == 0.5f) {
let _e720 = m_2[1u];
let _e721 = jpH;
param_297 = 0.5f;
param_298 = 0.65f;
param_299 = (_e720 / _e721);
let _e723 = jpE_f((&param_297), (&param_298), (&param_299));
phi_7443_ = mix(0.9f, 0.55f, _e723);
} else {
phi_7443_ = 0.44f;
}
let _e726 = phi_7443_;
let _e728 = cc;
let _e729 = (_e680.xz - _e728);
e_2 = _e729;
let _e730 = jpDir;
let _e736 = e_2[0u];
let _e738 = jpDir[1u];
let _e741 = e_2[1u];
let _e743 = jpDir[0u];
let _e746 = (((_e736 * _e738) - (_e741 * _e743)) / _e726);
let _e747 = jpFl;
let _e751 = ((3f * _e746) * _e746);
param_300 = (0.5f + (0.5f * cos((_e746 * (15f + _e751)))));
let _e758 = jpSq_f((&param_300));
param_301 = _e758;
let _e759 = jpSq_f((&param_301));
let _e762 = jpSun;
let _e772 = given.uEnergy;
let _e776 = jpSky;
let _e780 = jpMilk;
let _e789 = (_e659 + (((_e661 * (1f - exp((-(_e674) * (0.42f + (4f * _e780)))))) * ((((_e762 * exp((((vec3<f32>(-0.3f, -0.3f, -0.3f) - _e701) * (max((_e726 + dot(_e729, _e730)), 0f) + 0.02f)) * 0.8f))) * (0.45f + ((1.1f * _e747) * _e759))) * (1f + ((1.8f * _e624) * _e772))) + (_e776 * 0.12f))) * _e705));
let _e790 = jpMilk;
let _e797 = (_e661 * exp((-((_e701 + vec3((3f * _e790)))) * _e674)));
local_24 = _e789;
local_25 = _e797;
if (_e681 > (_e657 - 0.001f)) {
phi_7535_ = _e789;
phi_7534_ = _e797;
phi_7533_ = _e681;
phi_7503_ = _e634;
break;
}
let _e800 = q_6;
param_302 = _e800;
let _e801 = jpMap_f((&param_302));
(*d_2) = _e801;
let _e802 = (*d_2);
if ((_e802 > -0.004f) && (_e667 > 0i)) {
let _e806 = ri;
let _e807 = (*d_2);
let _e810 = q_6;
q_6 = (_e810 - (_e806 * max(_e807, 0f)));
(*d_2) = 0f;
phi_7535_ = _e789;
phi_7534_ = _e797;
phi_7533_ = _e681;
phi_7503_ = true;
break;
}
let _e812 = (*d_2);
local_26 = max((_e812 * -1.3f), 0.04f);
continue;
} else {
break;
}
continuing {
let _e1080 = local_24;
phi_7457_ = _e1080;
let _e1083 = local_25;
phi_7447_ = _e1083;
let _e1086 = local_26;
phi_7440_ = _e1086;
let _e1089 = local_27;
phi_7436_ = _e1089;
phi_7435_ = (_e667 + 1i);
}
}
let _e818 = phi_7535_;
let _e820 = phi_7534_;
let _e822 = phi_7533_;
let _e824 = phi_7503_;
local_19 = _e818;
local_20 = _e820;
local_21 = _e822;
local_22 = _e824;
continue;
} else {
break;
}
continuing {
let _e1062 = local_19;
phi_7460_ = _e1062;
let _e1065 = local_20;
phi_7450_ = _e1065;
let _e1068 = local_21;
phi_7439_ = _e1068;
phi_7431_ = (_e632 + 1i);
let _e1072 = local_22;
phi_7502_ = _e1072;
let _e1075 = local_23;
phi_7487_ = _e1075;
}
}
let _e827 = phi_7476_;
let _e828 = ri;
let _e830 = refract(_e828, -(_e827), 1.36f);
let _e832 = (dot(_e830, _e830) < 0.1f);
if _e832 {
let _e833 = ri;
phi_7484_ = reflect(_e833, _e827);
} else {
phi_7484_ = _e830;
}
let _e836 = phi_7484_;
rEx = _e836;
let _e837 = (*rd_2);
let _e839 = local_11;
let _e840 = reflect(_e837, _e839);
rf = _e840;
phi_7531_ = vec3<f32>(0f, 0f, 0f);
phi_7496_ = vec3<f32>(0f, 0f, 0f);
phi_7495_ = 0i;
loop {
let _e842 = phi_7531_;
let _e844 = phi_7496_;
let _e846 = phi_7495_;
local_12 = _e844;
local_17 = _e842;
if (_e846 < 2i) {
let _e848 = (_e846 == 0i);
param_303 = select(_e840, _e836, vec3(_e848));
let _e851 = jpRoom_f((&param_303));
if _e848 {
phi_7541_ = _e842;
phi_7536_ = _e851;
} else {
phi_7541_ = _e851;
phi_7536_ = _e844;
}
let _e853 = phi_7541_;
let _e855 = phi_7536_;
local_28 = _e853;
local_29 = _e855;
continue;
} else {
break;
}
continuing {
let _e1102 = local_28;
phi_7531_ = _e1102;
let _e1105 = local_29;
phi_7496_ = _e1105;
phi_7495_ = (_e846 + 1i);
}
}
let _e857 = q_6;
let _e861 = q_6[1u];
let _e863 = rEx[1u];
let _e867 = (_e857.xz - (_e836.xz * (_e861 / min(_e863, -0.02f))));
fall = _e867;
let _e868 = jpSun;
let _e870 = jpSky;
let _e873 = jpSun;
let _e875 = jpT0_;
let _e878 = jpSky;
let _e881 = (_e867 - vec2<f32>(0.5f, 0f));
let _e882 = jpDir;
param_304 = -0.2f;
param_305 = 0.4f;
param_306 = dot(_e881, _e882);
let _e884 = jpE_f((&param_304), (&param_305), (&param_306));
param_307 = 2.8f;
param_308 = 0.9f;
param_309 = length(_e881);
let _e886 = jpE_f((&param_307), (&param_308), (&param_309));
param_310 = 0f;
param_311 = -0.05f;
let _e890 = rEx[1u];
param_312 = _e890;
let _e891 = jpE_f((&param_310), (&param_311), (&param_312));
param_313 = 5.5f;
param_314 = 3.4f;
let _e893 = fall[1u];
param_315 = _e893;
let _e894 = jpE_f((&param_313), (&param_314), (&param_315));
let _e898 = local_12;
let _e899 = mix(_e898, mix(((_e868 * 0.8f) + (_e870 * 0.3f)), (((_e873 * 0.55f) * (_e875 + vec3<f32>(0.25f, 0.25f, 0.25f))) + (_e878 * 0.2f)), vec3((_e884 * _e886))), vec3((_e891 * _e894)));
phi_7497_ = _e899;
if _e832 {
let _e900 = jpSun;
let _e902 = jpT0_;
phi_7497_ = mix(_e899, ((_e900 * 0.35f) * _e902), vec3((0.6f * clamp((_e603 * 5f), 0f, 1f))));
}
let _e910 = phi_7497_;
let _e911 = jpSun;
let _e913 = jpL;
let _e920 = local_13;
let _e921 = !(_e920);
phi_3429_ = _e921;
if _e921 {
let _e923 = ri[1u];
phi_3429_ = (_e923 < -0.02f);
}
let _e926 = phi_3429_;
phi_7514_ = (_e910 + ((_e911 * 1.5f) * pow(clamp(dot(_e836, _e913), 0f, 1f), 8f)));
if _e926 {
let _e927 = jpSun;
let _e928 = jpFl;
let _e931 = q_6[0u];
let _e934 = jpDir[1u];
let _e937 = q_6[2u];
let _e939 = jpDir[0u];
let _e943 = q_6;
let _e945 = jpDir;
let _e949 = given.uTime;
param_316 = (0.5f + (0.5f * cos(((13f * (((_e931 - 0.5f) * _e934) - (_e937 * _e939))) + (1.5f * sin(((4f * dot(_e943.xz, _e945)) + (_e949 * 0.2f))))))));
let _e958 = jpSq_f((&param_316));
param_317 = _e958;
let _e959 = jpSq_f((&param_317));
let _e963 = jpSky;
let _e966 = jpT0_;
let _e969 = q_6;
let _e972 = jpDir;
phi_7514_ = ((((_e927 * (0.4f + ((1.2f * _e928) * _e959))) + (_e963 * 0.1f)) * (_e966 + vec3<f32>(0.05f, 0.05f, 0.05f))) * (0.6f + (0.6f * clamp((0.5f - dot((_e969.xz - vec2<f32>(0.5f, 0f)), _e972)), 0f, 1f))));
}
let _e980 = phi_7514_;
let _e981 = (*rd_2);
let _e984 = local_14;
let _e986 = clamp(dot(_e984, -(_e981)), 0f, 1f);
let _e988 = local_15;
param_318 = 0.05f;
param_319 = 0.6f;
param_320 = _e986;
let _e990 = jpE_f((&param_318), (&param_319), (&param_320));
let _e994 = local_16;
let _e996 = jpSky;
let _e998 = jpSun;
param_321 = -0.1f;
param_322 = 0.05f;
let _e1002 = rf[1u];
param_323 = _e1002;
let _e1003 = jpE_f((&param_321), (&param_322), (&param_323));
let _e1006 = local_17;
let _e1014 = jpL;
let _e1015 = (*rd_2);
let _e1019 = local_18;
let _e1023 = given.uTone;
let _e1026 = (*pos);
let _e1027 = _e1026.xz;
w_3 = (_e1027 - vec2<f32>(0.45f, -0.12f));
let _e1031 = given.uHits;
let _e1035 = given.uKeys;
let _e1040 = given.uCue;
let _e1042 = jpCut;
let _e1046 = w_3[0u];
let _e1048 = w_3[1u];
param_324 = (_e1046 + (0.45f * _e1048));
param_325 = 0.04f;
let _e1051 = jpBell_f((&param_324), (&param_325));
let _e1053 = w_3[1u];
let _e1057 = jpSun;
return (mix((((_e980 * _e988) * mix(0.6f, 1f, _e990)) + _e994), mix(((_e996 * 0.5f) + (_e998 * 0.2f)), _e1006, vec3(_e1003)), vec3((0.03f + (0.8f * pow((1f - _e986), 5f))))) + (_e1057 * ((pow(clamp(dot(_e1019, normalize((_e1014 - _e1015))), 0f, 1f), mix(60f, 260f, _e1023)) * ((2f + (4f * _e1031)) + (5f * _e1035))) + ((((6f * _e1040) * (1f - _e1042)) * _e1051) * step(_e1053, 0f)))));
}
fn jpSmall_f(p_7: ptr<function, vec2<f32>>, ro_1: ptr<function, vec3<f32>>, fw: ptr<function, vec3<f32>>, rt: ptr<function, vec3<f32>>, uu: ptr<function, vec3<f32>>, c_9: ptr<function, vec3<f32>>) {
var q_7: vec2<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var f_1: vec2<f32>;
var param_329: f32;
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
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var phi_7424_: i32;
var phi_7425_: vec3<f32>;
var phi_7429_: f32;
var phi_7428_: f32;
var phi_7427_: f32;
phi_7424_ = 0i;
loop {
let _e551 = phi_7424_;
if (_e551 < 2i) {
let _e553 = (_e551 == 0i);
let _e556 = (*ro_1);
let _e557 = (select(vec3<f32>(-2.05f, 0f, 1.8f), vec3<f32>(-3.2f, 0f, 2.9f), vec3(_e553)) - _e556);
let _e558 = (*fw);
let _e561 = (*p_7);
let _e564 = (*rt);
let _e566 = (*uu);
q_7 = (((_e561 * max(dot(_e557, _e558), 0.5f)) * vec2<f32>(0.58823526f, 0.58823526f)) - vec2<f32>(dot(_e557, _e564), dot(_e557, _e566)));
let _e571 = jpW[0u];
let _e573 = q_7[1u];
let _e576 = q_7[0u];
q_7[0u] = (_e576 + (_e571 * _e573));
if _e553 {
let _e580 = given.uKind[4i];
phi_7425_ = mix(vec3<f32>(1f, 0.42f, 0.05f), _e580, vec3<f32>(0.2f, 0.2f, 0.2f));
} else {
let _e584 = given.uKind[2i];
phi_7425_ = mix(vec3<f32>(0.08f, 0.5f, 0.16f), _e584, vec3<f32>(0.22f, 0.22f, 0.22f));
}
let _e587 = phi_7425_;
let _e588 = (*c_9);
let _e589 = (*c_9);
let _e593 = q_7;
param_326 = 1f;
param_327 = 0.1f;
param_328 = length(((_e593 - vec2<f32>(-0.3f, -0.12f)) * vec2<f32>(1.05f, 4.2f)));
let _e597 = jpE_f((&param_326), (&param_327), (&param_328));
(*c_9) = mix(_e588, (_e589 * ((_e587 * 1.2f) + vec3<f32>(0.05f, 0.05f, 0.05f))), vec3((0.9f * _e597)));
let _e601 = q_7;
f_1 = (_e601 - vec2<f32>(-0.05f, 0.28f));
param_329 = 0.3f;
param_330 = -0.25f;
let _e604 = f_1[1u];
param_331 = _e604;
let _e605 = jpE_f((&param_329), (&param_330), (&param_331));
let _e606 = (_e605 * 0.7f);
if _e553 {
let _e607 = f_1;
let _e611 = ((length((_e607 * vec2<f32>(1.6f, 3.3f))) - 1f) * 0.3f);
param_332 = 1.2f;
param_333 = 0.7f;
param_334 = length(((_e607 * vec2<f32>(3.8f, 10f)) - vec2<f32>(0f, 0.9f)));
let _e615 = jpE_f((&param_332), (&param_333), (&param_334));
param_335 = (_e611 + 0.06f);
param_336 = 0.03f;
let _e618 = jpBell_f((&param_335), (&param_336));
param_337 = 0f;
param_338 = 0.18f;
let _e619 = f_1[1u];
param_339 = _e619;
let _e620 = jpE_f((&param_337), (&param_338), (&param_339));
phi_7429_ = _e611;
phi_7428_ = (_e618 * _e620);
phi_7427_ = mix(_e606, 0.9f, _e615);
} else {
let _e623 = f_1[0u];
let _e625 = f_1[0u];
let _e627 = f_1[1u];
f_1[1u] = (_e627 + ((0.45f * _e623) * _e625));
let _e629 = f_1[0u];
let _e631 = max((_e629 - 0.34f), 0f);
let _e632 = f_1;
let _e638 = f_1[0u];
let _e642 = f_1[1u];
param_340 = ((length(((_e632 * vec2<f32>(2f, 4f)) + vec2<f32>(0.16f, 0f))) - 1f) * 0.25f);
param_341 = max((abs((_e638 - 0.48f)) - 0.14f), ((abs((abs((_e642 - 0.1f)) - (0.4f * _e631))) - 0.06f) - (0.25f * _e631)));
param_342 = 0.1f;
let _e652 = smin_f((&param_340), (&param_341), (&param_342));
let _e654 = given.uTexture;
let _e657 = f_1[0u];
param_343 = -0.36f;
param_344 = -0.2f;
let _e661 = f_1[0u];
param_345 = _e661;
let _e662 = jpE_f((&param_343), (&param_344), (&param_345));
let _e666 = f_1;
param_346 = 0.06f;
param_347 = 0f;
param_348 = length((_e666 - vec2<f32>(-0.42f, 0.05f)));
let _e669 = jpE_f((&param_346), (&param_347), (&param_348));
let _e670 = f_1[1u];
param_349 = 0.07f;
param_350 = 0f;
param_351 = abs((_e670 - 0.14f));
let _e673 = jpE_f((&param_349), (&param_350), (&param_351));
let _e675 = f_1[0u];
param_352 = 0.4f;
param_353 = 0.1f;
param_354 = abs(_e675);
let _e677 = jpE_f((&param_352), (&param_353), (&param_354));
phi_7429_ = _e652;
phi_7428_ = (_e669 + ((0.7f * _e673) * _e677));
phi_7427_ = (_e606 * (1f + (((0.3f + (0.7f * _e654)) * sin((_e657 * 30f))) * _e662)));
}
let _e681 = phi_7429_;
let _e683 = phi_7428_;
let _e685 = phi_7427_;
let _e686 = (*c_9);
let _e687 = jpSun;
let _e691 = jpSky;
let _e695 = jpSky;
param_355 = 0.045f;
param_356 = -0.045f;
param_357 = _e681;
let _e699 = jpE_f((&param_355), (&param_356), (&param_357));
(*c_9) = mix(_e686, ((_e587 * ((_e687 * (0.2f + (0.95f * _e685))) + (_e691 * 0.2f))) + ((_e695 * 1.3f) * _e683)), vec3(_e699));
continue;
} else {
break;
}
continuing {
phi_7424_ = (_e551 + 1i);
}
}
return;
}
fn jpSpoon_f(x_4: ptr<function, vec2<f32>>, rd_3: ptr<function, vec3<f32>>, px: ptr<function, f32>, c_10: ptr<function, vec3<f32>>) {
var q_8: vec2<f32>;
var param_358: f32;
var z: vec2<f32>;
var param_359: f32;
var b_4: vec2<f32>;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var n_1: vec3<f32>;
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
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
let _e546 = (*x_4);
(*x_4) = (_e546 - vec2<f32>(-0.72f, -1.02f));
param_358 = -0.5f;
let _e548 = rot_f((&param_358));
let _e549 = (*x_4);
q_8 = (_e548 * _e549);
param_359 = -0.5f;
let _e551 = rot_f((&param_359));
let _e552 = (*x_4);
let _e553 = jpDir;
let _e556 = (_e551 * (_e552 - (_e553 * 0.07f)));
z = _e556;
let _e558 = q_8[0u];
let _e562 = q_8[1u];
let _e564 = vec2<f32>((_e558 * -3.3333333f), (_e562 * 5f));
b_4 = _e564;
let _e565 = q_8[0u];
param_360 = 0.9f;
param_361 = 1.75f;
param_362 = -(_e565);
let _e567 = jpE_f((&param_360), (&param_361), (&param_362));
let _e571 = max((-0.26f - _e565), 0f);
let _e576 = ((0.026f + (0.04f * _e567)) + (0.06f * exp((_e571 * -14f))));
let _e577 = length(_e564);
let _e579 = ((_e577 - 1f) * 0.2f);
let _e580 = q_8[1u];
let _e585 = q_8[1u];
let _e587 = q_8[1u];
let _e598 = z[1u];
let _e602 = z[0u];
param_363 = 0.05f;
param_364 = -0.04f;
param_365 = min(((length((_e556 * vec2<f32>(3.3333333f, 5f))) - 1f) * 0.2f), max((abs(_e598) - 0.03f), (abs((_e602 + 1.05f)) - 0.85f)));
let _e608 = jpE_f((&param_363), (&param_364), (&param_365));
let _e611 = (*c_10);
(*c_10) = (_e611 * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.4f, 0.37f, 0.32f) * _e608)));
let _e616 = q_8[1u];
let _e621 = b_4[0u];
let _e624 = b_4[1u];
param_366 = 0f;
param_367 = -0.02f;
param_368 = _e579;
let _e627 = jpE_f((&param_366), (&param_367), (&param_368));
n_1 = mix(vec3<f32>((0.08f * sin((_e565 * -5f))), 1f, ((_e616 / _e576) * 0.9f)), vec3<f32>((0.62f * _e621), 1f, (-0.62f * _e624)), vec3(_e627));
param_369 = 0.5f;
let _e630 = rot_f((&param_369));
let _e631 = n_1;
let _e633 = (_e630 * _e631.xz);
n_1[0u] = _e633.x;
n_1[2u] = _e633.y;
let _e638 = (*rd_3);
let _e639 = n_1;
n_1 = reflect(_e638, normalize(_e639));
let _e642 = jpSky;
let _e643 = n_1[0u];
let _e645 = n_1[1u];
param_370 = 0.25f;
param_371 = 1.05f;
param_372 = (_e643 + (0.4f * _e645));
let _e648 = jpE_f((&param_370), (&param_371), (&param_372));
let _e651 = n_1[0u];
param_373 = (_e651 + 0.5f);
param_374 = 0.3f;
let _e653 = jpBell_f((&param_373), (&param_374));
let _e657 = jpSun;
let _e659 = jpT0_;
let _e661 = n_1;
param_375 = 0f;
param_376 = 0.5f;
param_377 = dot(_e661.xz, vec2<f32>(0.77f, 0.64f));
let _e664 = jpE_f((&param_375), (&param_376), (&param_377));
param_378 = 0.95f;
param_379 = 0.5f;
let _e666 = n_1[1u];
param_380 = _e666;
let _e667 = jpE_f((&param_378), (&param_379), (&param_380));
let _e671 = jpSun;
let _e672 = n_1;
let _e673 = jpL;
let _e679 = given.uHits;
param_381 = (_e577 - 0.95f);
param_382 = 0.06f;
let _e684 = jpBell_f((&param_381), (&param_382));
let _e689 = (*c_10);
let _e690 = (*px);
let _e692 = (*px);
param_383 = _e692;
param_384 = -(_e690);
param_385 = min(_e579, max((abs(_e580) - _e576), max((_e565 + 0.2f), ((-1.9f - _e565) + ((4f * _e585) * _e587)))));
let _e693 = jpE_f((&param_383), (&param_384), (&param_385));
(*c_10) = mix(_e689, (mix((_e642 * ((0.1f + (1.4f * _e648)) + (0.5f * _e653))), ((_e657 * 0.5f) * _e659), vec3(((0.75f * _e664) * _e667))) + (_e671 * (((6f * pow(clamp(dot(_e672, _e673), 0f, 1f), 40f)) * (1f + (1.5f * _e679))) + (0.4f * _e684)))), vec3(_e693));
return;
}
fn jpSand_f(x_5: ptr<function, vec2<f32>>, c_11: ptr<function, vec3<f32>>, px_1: ptr<function, f32>) -> vec3<f32> {
var q_9: vec2<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: vec2<f32>;
var param_391: vec2<f32>;
var param_392: vec2<f32>;
var param_393: vec2<f32>;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var h_3: vec2<f32>;
var param_397: vec2<f32>;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
let _e538 = given.uKind[2i];
let _e539 = mix(vec3<f32>(0.8f, 0.66f, 0.48f), _e538, vec3<f32>(0.75f, 0.75f, 0.75f));
param_386 = -0.35f;
let _e540 = rot_f((&param_386));
let _e541 = (*x_5);
let _e542 = (_e540 * _e541);
q_9 = _e542;
param_387 = 0.14f;
param_388 = 0f;
let _e543 = (*px_1);
param_389 = _e543;
let _e544 = jpE_f((&param_387), (&param_388), (&param_389));
let _e546 = q_9[1u];
let _e549 = q_9[0u];
param_390 = (_e542 * vec2<f32>(0.5f, 0.9f));
let _e556 = noise_f((&param_390));
let _e558 = (((_e546 * 5f) + (1.1f * sin(((_e549 * 0.8f) + 0.6f)))) + (1.6f * _e556));
param_391 = ((_e542 * vec2<f32>(0.22f, 0.55f)) + vec2<f32>(3f, 3f));
let _e565 = noise_f((&param_391));
let _e567 = (*x_5);
param_392 = (_e567 * 34f);
let _e569 = noise_f((&param_392));
param_393 = (_e542 * 1.3f);
let _e573 = noise_f((&param_393));
param_394 = 2f;
param_395 = 8f;
let _e582 = (*x_5)[1u];
param_396 = _e582;
let _e583 = jpE_f((&param_394), (&param_395), (&param_396));
let _e589 = (*c_11);
(*c_11) = (_e589 * (_e539 * ((1f + ((((0.2f * sin((_e558 + (0.45f * sin(_e558))))) * (0.4f + _e573)) + (0.1f * (_e569 - 0.5f))) * _e544)) + ((0.8f * (_e565 - 0.5f)) * (0.4f + (0.6f * _e583))))));
let _e591 = (*x_5);
let _e592 = (_e591 * 1.6f);
param_397 = floor(_e592);
let _e594 = hash22_f((&param_397));
h_3 = _e594;
let _e599 = ((fract(_e592) - vec2<f32>(0.5f, 0.5f)) - ((_e594 - vec2<f32>(0.5f, 0.5f)) * 0.6f));
param_398 = 0.8f;
param_399 = 1f;
let _e601 = h_3[0u];
param_400 = _e601;
let _e602 = jpE_f((&param_398), (&param_399), (&param_400));
let _e605 = h_3[1u];
let _e607 = ((0.16f * _e602) * (0.4f + _e605));
let _e608 = jpDir;
let _e613 = (*px_1);
let _e616 = (*px_1);
param_401 = (_e607 + (_e613 * 2f));
param_402 = (_e607 - (_e616 * 2f));
param_403 = length((_e599 * vec2<f32>(1f, 1.5f)));
let _e621 = jpE_f((&param_401), (&param_402), (&param_403));
let _e622 = step(0.02f, _e607);
let _e626 = jpDir;
param_404 = ((_e607 * 1.5f) + 0.01f);
param_405 = 0f;
param_406 = length(((_e599 - ((_e626 * _e607) * 1.1f)) * vec2<f32>(1f, 1.4f)));
let _e632 = jpE_f((&param_404), (&param_405), (&param_406));
let _e636 = (*c_11);
(*c_11) = (_e636 * (1f - ((0.45f * _e632) * _e622)));
let _e638 = (*c_11);
let _e639 = jpSun;
let _e643 = jpSky;
return mix(_e638, (_e539 * ((_e639 * (0.35f + (0.45f * (dot(_e599, -(_e608)) / (_e607 + 0.001f))))) + (_e643 * 0.45f))), vec3(((_e621 * _e622) * 0.9f)));
}
fn jpCloth_f(x_6: ptr<function, vec2<f32>>, px_2: ptr<function, f32>) -> vec3<f32> {
var R_3: vec3<f32>;
var d_3: vec2<f32>;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: vec3<f32>;
var param_417: vec3<f32>;
var param_418: vec3<f32>;
var param_419: vec2<f32>;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var d_4: vec2<f32>;
var param_442: vec2<f32>;
var param_443: vec2<f32>;
var param_444: vec3<f32>;
var param_445: f32;
var g: vec2<f32>;
var param_446: f32;
var f_2: vec2<f32>;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: vec2<f32>;
var param_454: vec3<f32>;
var param_455: f32;
var phi_7386_: f32;
var phi_7384_: f32;
var phi_7382_: f32;
var phi_7379_: vec3<f32>;
var phi_7378_: i32;
var phi_7390_: vec3<f32>;
var phi_1824_: bool;
var phi_7395_: f32;
var phi_7414_: f32;
var phi_7423_: f32;
var phi_7421_: f32;
var phi_7419_: f32;
var phi_7417_: vec3<f32>;
var local_30: vec3<f32>;
var phi_7380_: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var phi_7387_: vec3<f32>;
var phi_7388_: vec3<f32>;
var phi_7389_: vec3<f32>;
phi_7386_ = 1f;
phi_7384_ = 0f;
phi_7382_ = 0f;
phi_7379_ = vec3<f32>(0f, 0f, 0f);
phi_7378_ = 0i;
loop {
let _e567 = phi_7386_;
let _e569 = phi_7384_;
let _e571 = phi_7382_;
let _e573 = phi_7379_;
let _e575 = phi_7378_;
local_30 = _e573;
local_31 = _e571;
local_32 = _e569;
local_33 = _e569;
local_34 = _e567;
local_35 = _e569;
local_36 = _e569;
if (_e575 < 3i) {
let _e577 = (_e575 == 0i);
if _e577 {
phi_7390_ = vec3<f32>(0.5f, 0f, 0.98f);
} else {
phi_7390_ = select(vec3<f32>(1.95f, -0.42f, 0.52f), vec3<f32>(-0.72f, 0.62f, 0.46f), vec3((_e575 == 1i)));
}
let _e582 = phi_7390_;
R_3 = _e582;
let _e583 = (_e575 > 0i);
if _e583 {
let _e586 = given.uOwn[6i];
let _e591 = R_3[2u];
R_3[2u] = (_e591 * (1f - max(-(_e586), 0f)));
}
let _e593 = (*x_6);
let _e594 = R_3;
let _e596 = (_e593 - _e594.xy);
d_3 = _e596;
let _e597 = jpDir;
let _e598 = dot(_e596, _e597);
let _e600 = d_3[0u];
let _e602 = jpDir[1u];
let _e605 = d_3[1u];
let _e607 = jpDir[0u];
let _e611 = R_3[2u];
let _e615 = jpTan;
let _e617 = jpH;
let _e618 = ((max((_e598 - (0.72f * _e611)), 0f) * _e615) / _e617);
let _e620 = (_e618 / select(1.65f, 1.95f, _e577));
phi_1824_ = _e583;
if _e583 {
let _e623 = given.uOwn[6i];
phi_1824_ = (_e623 <= -1f);
}
let _e626 = phi_1824_;
if _e626 {
phi_7423_ = _e567;
phi_7421_ = _e569;
phi_7419_ = _e571;
phi_7417_ = _e573;
continue;
}
let _e629 = given.uTime;
let _e635 = jpW[0u];
let _e640 = R_3[2u];
let _e641 = (0.1f * _e618);
param_407 = 0.26f;
param_408 = 0.32f;
param_409 = _e620;
let _e644 = jpE_f((&param_407), (&param_408), (&param_409));
param_410 = (max((_e620 - 0.55f), 0f) * 2f);
let _e650 = jpSq_f((&param_410));
phi_7395_ = (((_e640 * (1f - _e641)) * mix(1f, 0.66f, _e644)) * sqrt(clamp((1f - _e650), 0f, 1f)));
if (_e598 < 0f) {
let _e656 = R_3[2u];
let _e657 = R_3[2u];
phi_7395_ = sqrt(max(((_e656 * _e657) - (_e598 * _e598)), 0f));
}
let _e664 = phi_7395_;
let _e666 = ((((_e600 * _e602) - (_e605 * _e607)) + (((0.02f * sin(((_e598 * 6f) + (_e629 * 0.5f)))) + (_e635 * 0.6f)) * _e618)) / (_e664 + 0.02f));
let _e668 = abs(_e666);
param_411 = 1f;
param_412 = (0.8f - _e641);
param_413 = _e668;
let _e669 = jpE_f((&param_411), (&param_412), (&param_413));
let _e671 = (_e669 * step(0.02f, _e664));
let _e672 = jpH;
let _e674 = jpH;
param_414 = (_e618 * _e672);
param_415 = ((_e618 * _e674) + 0.05f);
let _e677 = jpLay_f((&param_414), (&param_415));
let _e678 = jpS0_;
param_416 = _e678;
let _e679 = jpS1_;
param_417 = _e679;
let _e680 = jpS2_;
param_418 = _e680;
param_419 = _e677;
let _e681 = jp3_f((&param_416), (&param_417), (&param_418), (&param_419));
param_420 = (0.5f + (0.5f * cos((((9f * asin(clamp(_e666, -1f, 1f))) + (2f * sin(((_e598 * 2.2f) + (_e629 * 0.21f))))) + (1.3f * _e666)))));
let _e709 = jpSq_f((&param_420));
param_421 = _e709;
let _e710 = jpSq_f((&param_421));
let _e712 = jpFl;
param_422 = 0.75f;
param_423 = 0.95f;
param_424 = _e668;
let _e720 = jpE_f((&param_422), (&param_423), (&param_424));
param_425 = 1.14f;
param_426 = 1f;
param_427 = _e668;
let _e722 = jpE_f((&param_425), (&param_426), (&param_427));
param_428 = 0f;
param_429 = 0.3f;
param_430 = _e618;
let _e724 = jpE_f((&param_428), (&param_429), (&param_430));
let _e731 = R_3[2u];
param_431 = 0f;
param_432 = 0.5f;
param_433 = (length(_e596) - (0.92f * _e731));
let _e734 = jpE_f((&param_431), (&param_432), (&param_433));
if _e583 {
let _e737 = given.uOwn[6i];
phi_7414_ = max(-(_e737), 0f);
} else {
phi_7414_ = 0f;
}
let _e741 = phi_7414_;
phi_7423_ = min(_e567, mix(_e734, 1f, _e741));
phi_7421_ = max(_e569, _e671);
phi_7419_ = ((_e571 + (_e671 * (((1.5f * exp(((-(_e666) * _e666) * 5f))) + (((2.6f * _e710) * _e712) * (0.4f + _e618))) - 0.5f))) + ((((1.1f * _e720) * _e722) * _e724) * step(0.03f, _e664)));
phi_7417_ = (_e573 + (((_e681 * 2.2f) * _e664) * sqrt(clamp((1f - (_e666 * _e666)), 0f, 1f))));
continue;
} else {
break;
}
continuing {
let _e745 = phi_7423_;
let _e747 = phi_7421_;
let _e749 = phi_7419_;
let _e751 = phi_7417_;
phi_7386_ = _e745;
phi_7384_ = _e747;
phi_7382_ = _e749;
phi_7379_ = _e751;
phi_7378_ = (_e575 + 1i);
}
}
let _e754 = local_30;
let _e756 = exp(-(_e754));
let _e762 = jpMilk;
let _e764 = mix(_e756, ((_e756 * 0.5f) + vec3((0.1f * dot(_e756, vec3<f32>(0.333f, 0.333f, 0.333f))))), vec3(_e762));
let _e766 = (*x_6)[0u];
let _e768 = jpDir[1u];
let _e771 = (*x_6)[1u];
let _e773 = jpDir[0u];
let _e775 = ((_e766 * _e768) - (_e771 * _e773));
param_434 = -2.6f;
param_435 = -1.5f;
param_436 = _e775;
let _e776 = jpE_f((&param_434), (&param_435), (&param_436));
param_437 = 5.2f;
param_438 = 2.2f;
let _e777 = (*x_6)[1u];
param_439 = _e777;
let _e778 = jpE_f((&param_437), (&param_438), (&param_439));
param_440 = (_e775 + 1.15f);
param_441 = 0.07f;
let _e781 = jpBell_f((&param_440), (&param_441));
let _e784 = ((_e776 * _e778) * (1f - (0.6f * _e781)));
let _e787 = given.uOwn[7i];
phi_7380_ = _e784;
if (_e787 != 0f) {
phi_7380_ = mix(_e784, 1f, abs(_e787));
}
let _e792 = phi_7380_;
let _e793 = jpSun;
let _e798 = given.uEnergy;
let _e802 = local_31;
let _e804 = jpMilk;
let _e811 = (*x_6);
let _e812 = (_e811 - vec2<f32>(0.5f, 0f));
d_4 = _e812;
let _e814 = d_4[0u];
let _e815 = jpDir[1u];
let _e818 = d_4[1u];
let _e819 = jpDir[0u];
let _e825 = jpDir;
param_442 = vec2<f32>(clamp((0.5f + (0.28f * ((_e814 * _e815) - (_e818 * _e819)))), 0f, 1f), clamp((0.95f - (0.38f * dot(_e812, _e825))), 0f, 1f));
let _e831 = piece_f((&param_442));
let _e834 = local_32;
let _e841 = jpSun;
let _e845 = given.uHits;
let _e848 = local_33;
let _e851 = (((((_e793 * _e764) * mix(0.2f, 1f, _e792)) * max((1f + ((_e802 * (0.5f + (0.4f * _e798))) * (1f - (0.7f * _e804)))), 0.15f)) + ((((_e831.xyz * _e834) * (0.2f + (0.8f * _e798))) * (_e764 + vec3<f32>(0.1f, 0.1f, 0.1f))) * _e841)) * (1f + ((0.6f * _e845) * _e848)));
let _e853 = jpSky;
let _e855 = local_34;
let _e862 = local_35;
let _e868 = (vec3<f32>(0.92f, 0.93f, 0.95f) * ((_e851 * 0.86f) + ((_e853 * (0.2f + (0.28f * _e855))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.15f, 0.15f, 0.15f) + (_e764 * 0.75f)), vec3((0.8f * _e862))))));
let _e869 = (_e787 < 0f);
phi_7387_ = _e868;
if _e869 {
let _e871 = local_36;
let _e877 = jpSky;
phi_7387_ = mix(_e868, ((((vec3<f32>(0.05f, 0.05f, 0.05f) + (_e764 * (0.9f * _e871))) * _e851) * 0.6f) + (_e877 * 0.012f)), vec3(-(_e787)));
}
let _e884 = phi_7387_;
if (_e787 >= 1f) {
let _e886 = (*x_6);
param_443 = _e886;
param_444 = _e884;
let _e887 = (*px_2);
param_445 = _e887;
let _e888 = jpSand_f((&param_443), (&param_444), (&param_445));
return _e888;
}
param_446 = 0.5f;
let _e889 = rot_f((&param_446));
let _e890 = (*x_6);
g = ((_e889 * _e890) * vec2<f32>(1.9f, 1.4f));
let _e894 = g[0u];
let _e895 = floor(_e894);
let _e896 = (*px_2);
let _e897 = (_e896 * 2f);
let _e899 = g[0u];
let _e903 = g[1u];
let _e912 = vec2<f32>(((_e899 - _e895) - 0.5f), (fract((_e903 + (0.5f * (_e895 - (floor((_e895 / 2f)) * 2f))))) - 0.5f));
f_2 = _e912;
let _e914 = f_2[0u];
let _e918 = f_2[1u];
let _e925 = f_2[1u];
let _e932 = f_2[1u];
let _e933 = f_2[0u];
param_447 = (0.02f + _e897);
param_448 = (-0.02f - _e897);
param_449 = min(((abs(((abs(_e914) - 0.25f) - (0.2f * cos((6.2831855f * _e918))))) - 0.05f) - (0.03f * cos((31.415926f * _e925)))), (abs(((length(_e912) - 0.14f) - (0.03f * cos((6f * atan2(_e932, (_e933 + 0.00001f))))))) - 0.06f));
let _e944 = jpE_f((&param_447), (&param_448), (&param_449));
param_450 = 0.1f;
param_451 = 0f;
let _e947 = (*px_2);
param_452 = _e947;
let _e948 = jpE_f((&param_450), (&param_451), (&param_452));
let _e952 = (*x_6)[0u];
let _e954 = (*x_6)[1u];
let _e958 = (*x_6)[0u];
let _e960 = (*x_6)[1u];
let _e964 = vec2<f32>((((_e952 * 0.94f) - (_e954 * 0.34f)) + 1.55f), (((_e958 * 0.34f) + (_e960 * 0.94f)) + 0.95f));
let _e965 = (_e964 * vec2<f32>(9.090909f, 9.090909f));
let _e972 = ((_e884 * (1f - ((0.11f * (_e944 - 0.4f)) * _e948))) * (1f + (0.14f * dot(_e965, exp(((_e964 * vec2<f32>(-9.090909f, -9.090909f)) * _e965))))));
phi_7388_ = _e972;
if _e869 {
phi_7388_ = mix(_e972, _e884, vec3(-(_e787)));
}
let _e977 = phi_7388_;
phi_7389_ = _e977;
if (_e787 > 0f) {
let _e979 = (*x_6);
param_453 = _e979;
param_454 = _e884;
let _e980 = (*px_2);
param_455 = _e980;
let _e981 = jpSand_f((&param_453), (&param_454), (&param_455));
phi_7389_ = mix(_e977, _e981, vec3(_e787));
}
let _e985 = phi_7389_;
return _e985;
}
fn jpOutside_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_2: vec3<f32>;
var rd_4: vec3<f32>;
var param_456: vec3<f32>;
var hit: vec3<f32>;
var param_457: vec2<f32>;
var param_458: f32;
var param_459: vec2<f32>;
var param_460: vec3<f32>;
var param_461: f32;
var param_462: vec3<f32>;
var param_463: vec2<f32>;
var param_464: vec3<f32>;
var param_465: f32;
var param_466: vec3<f32>;
var q_10: vec3<f32>;
var param_467: vec3<f32>;
var param_468: vec3<f32>;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: vec3<f32>;
var param_475: vec3<f32>;
var param_476: vec3<f32>;
var param_477: vec2<f32>;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: vec2<f32>;
var param_484: vec3<f32>;
var param_485: vec3<f32>;
var param_486: vec3<f32>;
var param_487: vec3<f32>;
var param_488: vec3<f32>;
var param_489: vec2<f32>;
var param_490: vec3<f32>;
var param_491: vec3<f32>;
var param_492: vec3<f32>;
var param_493: vec3<f32>;
var param_494: vec3<f32>;
var mn: vec3<f32>;
var mx: vec3<f32>;
var param_495: vec3<f32>;
var param_496: f32;
var param_497: f32;
var param_498: f32;
var param_499: vec3<f32>;
var param_500: vec3<f32>;
var param_501: f32;
var phi_7542_: f32;
var phi_7553_: vec3<f32>;
var phi_7552_: vec3<f32>;
var phi_7544_: f32;
var phi_7543_: i32;
var phi_7546_: f32;
var phi_7545_: f32;
var local_37: f32;
var phi_7554_: vec3<f32>;
var phi_7567_: vec3<f32>;
var phi_7566_: vec3<f32>;
var phi_7563_: f32;
var phi_7562_: f32;
var phi_7561_: i32;
var phi_7577_: f32;
var phi_7576_: f32;
var phi_7569_: bool;
var phi_7568_: f32;
var phi_7572_: vec3<f32>;
var phi_7571_: i32;
var local_38: f32;
var local_39: vec3<f32>;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: vec3<f32>;
let _e565 = given.uOwn[5i];
let _e566 = max(_e565, 0f);
let _e568 = max(-(_e565), 0f);
let _e572 = given.uOwn[6i];
let _e574 = max(-(_e572), 0f);
let _e581 = given.uOwn[4i];
let _e582 = max(_e581, 0f);
let _e589 = given.uTime;
let _e604 = given.uSpace;
let _e608 = vec3<f32>(((-0.15f + (0.45f * _e574)) + (0.05f * sin((_e589 * 0.041f)))), ((1.9f + (1.3f * _e566)) - (0.97f * _e568)), ((((-4.5f - _e566) + (0.9f * _e568)) - (0.5f * _e582)) - (0.3f * (_e604 - 0.5f))));
ro_2 = _e608;
let _e610 = normalize((vec3<f32>(((0.25f * _e568) + (0.42f * _e574)), ((0.68f + (0.12f * _e568)) + (0.42f * _e582)), 0f) - _e608));
let _e612 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e610));
let _e613 = cross(_e610, _e612);
let _e616 = (*p_8)[0u];
let _e620 = (*p_8)[1u];
let _e623 = normalize((((_e610 * 1.7f) + (_e612 * _e616)) + (_e613 * _e620)));
rd_4 = _e623;
param_456 = _e623;
let _e624 = jpRoom_f((&param_456));
let _e625 = jpPx;
let _e626 = (_e625 * 0.58823526f);
let _e628 = rd_4[1u];
if (_e628 < -0.001f) {
let _e631 = ro_2[1u];
let _e633 = rd_4[1u];
phi_7542_ = min((-(_e631) / _e633), 99f);
} else {
phi_7542_ = 99f;
}
let _e637 = phi_7542_;
let _e639 = (_e608 + (_e623 * _e637));
hit = _e639;
let _e640 = (_e626 * _e637);
let _e642 = _e639.xz;
param_457 = _e642;
param_458 = (_e640 * 2f);
let _e643 = jpCloth_f((&param_457), (&param_458));
let _e646 = given.uOwn[7i];
let _e647 = (_e646 == 0f);
if _e647 {
param_459 = _e642;
param_460 = _e623;
param_461 = (_e640 * 1.2f);
param_462 = _e643;
jpSpoon_f((&param_459), (&param_460), (&param_461), (&param_462));
let _e649 = param_462;
phi_7552_ = _e649;
} else {
let _e650 = abs(_e646);
phi_7553_ = _e643;
if (_e650 < 1f) {
param_463 = _e642;
param_464 = _e623;
param_465 = (_e640 * 1.2f);
param_466 = _e643;
jpSpoon_f((&param_463), (&param_464), (&param_465), (&param_466));
let _e653 = param_466;
phi_7553_ = mix(_e653, _e643, vec3(_e650));
}
let _e657 = phi_7553_;
phi_7552_ = _e657;
}
let _e659 = phi_7552_;
phi_7554_ = _e659;
if ((_e646 < 0f) && (_e637 < 40f)) {
let _e664 = rd_4[0u];
let _e665 = rd_4[1u];
let _e668 = rd_4[2u];
let _e669 = vec3<f32>(_e664, -(_e665), _e668);
q_10 = _e639;
param_467 = _e669;
let _e670 = jpRoom_f((&param_467));
phi_7544_ = 0.05f;
phi_7543_ = 0i;
phi_7546_ = 0f;
loop {
let _e673 = phi_7544_;
let _e675 = phi_7543_;
let _e677 = phi_7546_;
local_37 = _e673;
phi_7545_ = _e677;
if (_e675 < 16i) {
let _e680 = (_e639 + (_e669 * _e673));
q_10 = _e680;
param_468 = _e680;
let _e681 = jpMap_f((&param_468));
local_41 = _e681;
if ((_e681 < 0.012f) || (_e673 > 6f)) {
phi_7545_ = _e681;
break;
}
local_40 = (_e673 + _e681);
continue;
} else {
break;
}
continuing {
let _e850 = local_40;
phi_7544_ = _e850;
phi_7543_ = (_e675 + 1i);
let _e854 = local_41;
phi_7546_ = _e854;
}
}
let _e688 = phi_7545_;
param_469 = 0.1f;
param_470 = 0f;
param_471 = _e688;
let _e689 = jpE_f((&param_469), (&param_470), (&param_471));
let _e691 = local_37;
let _e695 = q_10[1u];
let _e697 = q_10[1u];
param_472 = _e697;
param_473 = (_e695 + 0.1f);
let _e698 = jpLay_f((&param_472), (&param_473));
let _e699 = jpT0_;
param_474 = _e699;
let _e700 = jpT1_;
param_475 = _e700;
let _e701 = jpT2_;
param_476 = _e701;
param_477 = _e698;
let _e702 = jp3_f((&param_474), (&param_475), (&param_476), (&param_477));
let _e703 = jpSun;
let _e704 = q_10;
let _e707 = jpDir;
let _e716 = jpSky;
let _e722 = rd_4[1u];
phi_7554_ = mix(_e659, (_e659 + (mix((_e670 * 0.5f), (_e702 * ((_e703 * (0.25f + (0.5f * clamp((0.5f + (dot((_e704.xz - vec2<f32>(0.5f, 0f)), -(_e707)) * 0.6f)), 0f, 1f)))) + (_e716 * 0.15f))), vec3((_e689 * step(_e691, 6f)))) * (0.12f + (0.55f * pow((1f - clamp(-(_e722), 0f, 1f)), 3f))))), vec3(-(_e646)));
}
let _e735 = phi_7554_;
let _e737 = given.uHits;
param_478 = ((length((_e642 - vec2<f32>(0.5f, 0f))) - 0.9f) - (1.7f * (1f - _e737)));
param_479 = 0.13f;
let _e745 = jpBell_f((&param_478), (&param_479));
let _e749 = max(_e646, 0f);
param_480 = (4.2f + (12f * _e749));
param_481 = (5.6f + (40f * _e749));
let _e755 = hit[2u];
param_482 = _e755;
let _e756 = jpE_f((&param_480), (&param_481), (&param_482));
let _e758 = mix((_e735 * (1f + ((0.45f * _e737) * _e745))), _e624, vec3(_e756));
if _e647 {
let _e759 = (*p_8);
param_483 = _e759;
param_484 = _e608;
param_485 = _e610;
param_486 = _e612;
param_487 = _e613;
param_488 = _e758;
jpSmall_f((&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488));
let _e760 = param_488;
phi_7566_ = _e760;
} else {
let _e761 = abs(_e646);
phi_7567_ = _e758;
if (_e761 < 1f) {
let _e763 = (*p_8);
param_489 = _e763;
param_490 = _e608;
param_491 = _e610;
param_492 = _e612;
param_493 = _e613;
param_494 = _e758;
jpSmall_f((&param_489), (&param_490), (&param_491), (&param_492), (&param_493), (&param_494));
let _e764 = param_494;
phi_7567_ = mix(_e764, _e758, vec3(_e761));
}
let _e768 = phi_7567_;
phi_7566_ = _e768;
}
let _e770 = phi_7566_;
let _e772 = ((vec3<f32>(-1.35f, 0f, -1.15f) - _e608) / _e623);
let _e773 = jpH;
let _e777 = ((vec3<f32>(2.6f, (2.1f * _e773), 1.25f) - _e608) / _e623);
mn = min(_e772, _e777);
mx = max(_e772, _e777);
let _e781 = mn[0u];
let _e783 = mn[1u];
let _e786 = mn[2u];
let _e790 = mx[0u];
let _e792 = mx[1u];
let _e795 = mx[2u];
phi_7563_ = 9f;
phi_7562_ = max(max(_e781, _e783), max(_e786, 0f));
phi_7561_ = 0i;
phi_7577_ = 0f;
loop {
let _e799 = phi_7563_;
let _e801 = phi_7562_;
let _e803 = phi_7561_;
let _e805 = phi_7577_;
local_38 = _e801;
phi_7576_ = _e805;
phi_7569_ = false;
phi_7568_ = _e799;
if (_e803 < 34i) {
if (_e801 > min(min(_e790, _e792), min(_e795, _e637))) {
phi_7576_ = _e805;
phi_7569_ = false;
phi_7568_ = _e799;
break;
}
param_495 = (_e608 + (_e623 * _e801));
let _e810 = jpMap_f((&param_495));
let _e812 = min(_e799, (_e810 / _e801));
local_42 = _e812;
local_44 = _e810;
if (_e810 < ((_e625 * 0.41176468f) * _e801)) {
phi_7576_ = _e810;
phi_7569_ = true;
phi_7568_ = _e812;
break;
}
local_43 = (_e801 + _e810);
continue;
} else {
break;
}
continuing {
let _e862 = local_42;
phi_7563_ = _e862;
let _e865 = local_43;
phi_7562_ = _e865;
phi_7561_ = (_e803 + 1i);
let _e869 = local_44;
phi_7577_ = _e869;
}
}
let _e819 = phi_7576_;
let _e821 = phi_7569_;
let _e823 = phi_7568_;
let _e824 = jpSky;
param_496 = 2f;
param_497 = 0.6f;
param_498 = (_e823 / _e626);
let _e827 = jpE_f((&param_496), (&param_497), (&param_498));
phi_7572_ = mix(_e770, (_e824 * 0.6f), vec3((0.5f * _e827)));
phi_7571_ = select(1i, 0i, _e821);
loop {
let _e833 = phi_7572_;
let _e835 = phi_7571_;
local_39 = _e833;
if (_e835 < 1i) {
let _e838 = local_38;
param_499 = (_e608 + (_e623 * _e838));
param_500 = _e623;
param_501 = _e819;
let _e841 = jpGel_f((&param_499), (&param_500), (&param_501));
local_45 = _e841;
continue;
} else {
break;
}
continuing {
let _e875 = local_45;
phi_7572_ = _e875;
phi_7571_ = (_e835 + 1i);
}
}
let _e844 = local_39;
return _e844;
}
fn jpMixed_f(c_12: ptr<function, vec3<f32>>, a_5: ptr<function, vec3<f32>>, b_5: ptr<function, vec3<f32>>, o_1: ptr<function, f32>) -> vec3<f32> {
let _e514 = (*c_12);
let _e515 = (*a_5);
let _e516 = (*o_1);
let _e521 = (*b_5);
let _e522 = (*o_1);
return mix(mix(_e514, _e515, vec3(max(-(_e516), 0f))), _e521, vec3(max(_e522, 0f)));
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_502: vec3<f32>;
var param_503: vec3<f32>;
var param_504: vec3<f32>;
var param_505: f32;
var param_506: vec3<f32>;
var param_507: vec3<f32>;
var param_508: vec3<f32>;
var param_509: f32;
var param_510: vec3<f32>;
var param_511: vec3<f32>;
var param_512: vec3<f32>;
var param_513: f32;
var param_514: vec3<f32>;
var param_515: vec3<f32>;
var param_516: vec3<f32>;
var param_517: f32;
var param_518: vec3<f32>;
var param_519: vec3<f32>;
var param_520: vec3<f32>;
var param_521: f32;
var param_522: vec2<f32>;
var param_523: vec2<f32>;
var param_524: vec3<f32>;
var phi_7749_: i32;
var phi_7750_: f32;
var phi_7751_: vec3<f32>;
let _e536 = given.uOwn[0i];
let _e539 = given.uOwn[1i];
let _e542 = given.uOwn[2i];
let _e545 = given.uOwn[3i];
let _e548 = given.uOwn[4i];
let _e550 = given.uHits;
let _e551 = (1f - _e550);
let _e564 = given.uTime;
let _e578 = given.uDrone;
jpW = ((vec3<f32>((0.16f * sin((19f * _e551))), (0.16f * sin((13f * _e551))), (0.12f * sin((26f * _e551)))) * _e550) + vec3<f32>(((0.012f * sin((_e564 * 0.9f))) * sin((_e564 * 0.11f))), (0.02f * sin((_e564 * 0.37f))), ((0.008f * sin((_e564 * 0.53f))) + (0.06f * _e578))));
phi_7749_ = 0i;
loop {
let _e584 = phi_7749_;
if (_e584 < 3i) {
let _e589 = ((_e564 * 0.45f) - (f32(_e584) * 1.9f));
let _e591 = given.uPhrase;
jpLean[_e584] = (vec2<f32>(sin(_e589), (0.5f * cos((_e589 * 0.7f)))) * (_e591 * 0.07f));
continue;
} else {
break;
}
continuing {
phi_7749_ = (_e584 + 1i);
}
}
if (_e545 < 0f) {
phi_7750_ = (1f + _e545);
} else {
phi_7750_ = (1f + (0.6f * _e545));
}
let _e606 = phi_7750_;
jpFl = _e606;
jpTw = (0.35f + (0.5f * max(_e545, 0f)));
jpH = (1f + (select(0.38f, 0.36f, (_e548 > 0f)) * _e548));
let _e615 = given.uCue;
jpCut = ((4f * _e615) * (1f - _e615));
jpMilk = max(_e539, 0f);
let _e622 = given.uRes[1u];
jpPx = (1f / _e622);
let _e625 = given.uLoop;
let _e626 = (6.2831855f * _e625);
let _e629 = (0.8f + (0.2f * sin(_e626)));
let _e635 = ((0.75f + (0.5f * _e578)) * (1f + (0.75f * min(_e539, 0f))));
jpDir = -(vec2<f32>(sin(_e629), cos(_e629)));
jpTan = tan((0.66f + (0.1f * cos(_e626))));
let _e645 = jpDir[0u];
let _e647 = jpTan;
let _e649 = jpDir[1u];
jpL = normalize(vec3<f32>(-(_e645), _e647, -(_e649)));
param_502 = vec3<f32>(1.75f, 1.56f, 1.26f);
param_503 = vec3<f32>(0.9f, 0.46f, 0.16f);
param_504 = vec3<f32>(1.2f, 1.3f, 1.45f);
param_505 = _e542;
let _e653 = jpMixed_f((&param_502), (&param_503), (&param_504), (&param_505));
let _e655 = given.uPad;
jpSun = (_e653 * (0.8f + (0.3f * _e655)));
param_506 = vec3<f32>(0.62f, 0.68f, 0.78f);
param_507 = vec3<f32>(0.05f, 0.055f, 0.08f);
param_508 = vec3<f32>(1.1f, 1.2f, 1.35f);
param_509 = _e542;
let _e659 = jpMixed_f((&param_506), (&param_507), (&param_508), (&param_509));
jpSky = _e659;
param_510 = vec3<f32>(0.86f, 0.05f, 0.13f);
param_511 = vec3<f32>(0.02f, 0.4f, 0.25f);
param_512 = vec3<f32>(0.3f, 0.03f, 0.3f);
param_513 = _e536;
let _e660 = jpMixed_f((&param_510), (&param_511), (&param_512), (&param_513));
jpT0_ = _e660;
param_514 = vec3<f32>(1f, 0.86f, 0.08f);
param_515 = vec3<f32>(0.5f, 0.85f, 0.3f);
param_516 = vec3<f32>(0.95f, 0.2f, 0.3f);
param_517 = _e536;
let _e661 = jpMixed_f((&param_514), (&param_515), (&param_516), (&param_517));
jpT1_ = _e661;
param_518 = vec3<f32>(1f, 0.62f, 0.17f);
param_519 = vec3<f32>(0.35f, 0.75f, 0.4f);
param_520 = vec3<f32>(0.8f, 0.14f, 0.2f);
param_521 = _e536;
let _e662 = jpMixed_f((&param_518), (&param_519), (&param_520), (&param_521));
jpHoney = _e662;
let _e665 = given.uOwn[6i];
let _e669 = given.uOwn[7i];
let _e671 = max(abs(_e665), abs(_e669));
let _e672 = jpT0_;
let _e675 = given.uKind[0i];
jpT0_ = mix(_e672, _e675, vec3<f32>(0.12f, 0.12f, 0.12f));
let _e677 = jpT1_;
let _e680 = given.uKind[1i];
jpT1_ = mix(_e677, _e680, vec3<f32>(0.12f, 0.12f, 0.12f));
if (_e671 > 0f) {
let _e683 = jpT0_;
let _e687 = vec3((0.75f * _e671));
jpT0_ = mix(_e683, ((_e675 * _e675) + vec3<f32>(0.02f, 0.02f, 0.02f)), _e687);
let _e689 = jpT1_;
let _e690 = (_e680 * _e680);
jpT1_ = mix(_e689, (_e690 + vec3<f32>(0.04f, 0.04f, 0.04f)), _e687);
let _e693 = jpHoney;
jpHoney = mix(_e693, (_e690 + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3((0.8f * _e671)));
}
let _e698 = jpT0_;
jpS0_ = (((vec3<f32>(1.05f, 1.05f, 1.05f) - _e698) * 3.8f) * _e635);
let _e702 = jpT1_;
jpS1_ = (((vec3<f32>(1.06f, 1.06f, 1.06f) - _e702) * 5f) * _e635);
jpS2_ = (vec3<f32>(0.2f, 0.14f, 0.11f) * _e635);
let _e707 = jpHoney;
jpHs = (((vec3<f32>(1.06f, 1.06f, 1.06f) - _e707) * 0.52f) * _e635);
let _e711 = jpMilk;
let _e716 = given.uKind[3i];
jpT2_ = (mix(vec3<f32>(0.13f, 0.15f, 0.16f), vec3<f32>(0.9f, 0.9f, 0.9f), vec3(_e711)) * mix(vec3<f32>(1f, 1f, 1f), (_e716 * 1.5f), vec3<f32>(0.15f, 0.15f, 0.15f)));
let _e721 = given.uVar;
if (_e721 < 0.5f) {
let _e723 = (*p_9);
param_522 = _e723;
let _e724 = jpOutside_f((&param_522));
phi_7751_ = _e724;
} else {
let _e725 = (*p_9);
param_523 = _e725;
let _e726 = jpInside_f((&param_523));
phi_7751_ = _e726;
}
let _e728 = phi_7751_;
param_524 = _e728;
let _e729 = screenOf_f((&param_524));
let _e730 = min(_e729, vec3<f32>(1f, 1f, 1f));
return mix(_e730, ((_e730 * _e730) * (vec3<f32>(3f, 3f, 3f) - (_e730 * 2f))), vec3<f32>(0.5f, 0.5f, 0.5f));
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_525: f32;
var phi_7752_: f32;
let _e514 = given.uStand[0u];
param_525 = _e514;
let _e515 = rot_f((&param_525));
let _e516 = (*p_10);
(*p_10) = (_e515 * _e516);
let _e520 = given.uBend[0u];
if (_e520 > 1.5f) {
let _e522 = (6.2831855f / _e520);
let _e523 = (*p_10);
let _e524 = length(_e523);
if (_e524 > 0.00001f) {
let _e527 = (*p_10)[1u];
let _e529 = (*p_10)[0u];
phi_7752_ = atan2(_e527, _e529);
} else {
phi_7752_ = 0f;
}
let _e532 = phi_7752_;
let _e539 = abs(((_e532 - (floor((_e532 / _e522)) * _e522)) - (3.1415927f / _e520)));
(*p_10) = (vec2<f32>(cos(_e539), sin(_e539)) * _e524);
}
let _e546 = given.uBend[1u];
let _e548 = (*p_10);
let _e549 = (*p_10);
let _e554 = (*p_10);
(*p_10) = (_e554 * max(0.2f, (1f + ((0.55f * _e546) * dot(_e548, _e549)))));
let _e558 = given.uBend[2u];
let _e561 = (*p_10)[1u];
let _e564 = given.uTime;
let _e568 = (*p_10)[1u];
let _e576 = (*p_10)[0u];
let _e581 = (*p_10)[0u];
let _e590 = (*p_10);
(*p_10) = (_e590 + (vec2<f32>((sin(((_e561 * 9f) + (_e564 * 0.53f))) + (0.6f * sin(((_e568 * 21f) - (_e564 * 0.71f))))), (sin(((_e576 * 8f) - (_e564 * 0.47f))) + (0.6f * sin(((_e581 * 19f) + (_e564 * 0.67f)))))) * (0.02f * _e558)));
let _e592 = (*p_10);
let _e595 = given.uStand[3u];
let _e599 = given.uStand;
return ((_e592 / vec2(_e595)) + _e599.yz);
}
fn main_1() {
var param_526: vec2<f32>;
var param_527: vec2<f32>;
var param_528: vec3<f32>;
var param_529: vec2<f32>;
var param_530: vec3<f32>;
var param_531: f32;
var param_532: vec3<f32>;
var param_533: vec2<f32>;
var phi_7363_: vec2<f32>;
var phi_7364_: vec3<f32>;
let _e519 = gl_FragCoord_1[0u];
let _e522 = given.uRes[1u];
let _e524 = gl_FragCoord_1[1u];
let _e526 = gl_FragCoord_1;
let _e531 = vec4<f32>(_e519, (_e522 - _e524), _e526.z, _e526.w).xy;
let _e533 = given.uRes;
let _e537 = ((_e531 - (_e533 * 0.5f)) / vec2(_e522));
let _e539 = given.uSize;
let _e542 = (_e537 / vec2((0.5f + _e539)));
let _e544 = given.uWorld;
let _e545 = (_e544 > 0.5f);
phi_7363_ = _e542;
if _e545 {
param_526 = _e542;
let _e546 = worldStand_f((&param_526));
phi_7363_ = _e546;
}
let _e548 = phi_7363_;
param_527 = _e548;
let _e549 = render_f((&param_527));
let _e550 = max(_e549, vec3<f32>(0f, 0f, 0f));
phi_7364_ = _e550;
if _e545 {
param_528 = _e550;
param_529 = _e537;
let _e551 = worldColour_f((&param_528), (&param_529));
phi_7364_ = _e551;
}
let _e553 = phi_7364_;
param_530 = _e553;
let _e555 = given.uHue;
param_531 = _e555;
let _e556 = hueShift_f((&param_530), (&param_531));
param_532 = _e556;
let _e557 = grade_f((&param_532));
let _e559 = given.uTime;
param_533 = (_e531 + vec2((fract(_e559) * 91.7f)));
let _e564 = hash21_f((&param_533));
let _e569 = clamp((_e557 + vec3(((_e564 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e569.x, _e569.y, _e569.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
