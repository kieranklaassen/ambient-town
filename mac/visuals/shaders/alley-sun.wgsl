const table_0: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.52f, 0.34f, -0.1f, 0.3f), vec4<f32>(-0.1f, 0.3f, -0.22f, 0.86f), vec4<f32>(-0.52f, 0.34f, -0.2f, 0.74f), vec4<f32>(-0.1f, 0.3f, 0.37f, 0.7f), vec4<f32>(-0.2f, 0.74f, 0.36f, 0.8f), vec4<f32>(0.34f, 0.97f, 0.52f, 0.34f), vec4<f32>(0.34f, 0.97f, 0.24f, 1.01f), vec4<f32>(-0.3f, 0.89f, -0.14f, 0.88f));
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
var<private> auNight: f32;
var<private> auEve: f32;
var<private> auSnow: f32;
var<private> auWet: f32;
var<private> auLime: f32;
var<private> auBrick: f32;
var<private> auMany: f32;
var<private> auSun: vec3<f32>;
var<private> auAir: vec3<f32>;
var<private> auAmb: vec3<f32>;
var<private> auMist: f32;
var<private> auVeil: vec4<f32>;
var<private> auB: array<vec4<f32>, 4>;
var<private> auLean: vec2<f32>;
var<private> auE: vec2<f32>;
var<private> auPx: f32;
var<private> auZs: f32;
var<private> auL: f32;
var<private> auR: f32;
var<private> auBase: f32;
var<private> auSide: f32;
var<private> auBack: vec3<f32>;
var<private> auWhat: i32;
var<private> auP: vec3<f32>;
var<private> auAt: vec2<f32>;
var<private> auW: vec2<f32>;
var<private> auOver: f32;
var<private> auLit: vec3<f32>;
var<private> auShine: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e506 = (*p);
(*p) = fract((_e506 * vec2<f32>(105.354f, 406.228f)));
let _e509 = (*p);
let _e510 = (*p);
let _e513 = (*p);
(*p) = (_e513 + vec2(dot(_e509, (_e510 + vec2<f32>(47.04f, 47.04f)))));
let _e517 = (*p)[0u];
let _e519 = (*p)[1u];
return fract((_e517 * _e519));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e506 = (*c);
let _e514 = (*c)[2u];
let _e518 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e506.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e518)) * _e514);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e508 = (*c_1);
let _e513 = (*c_1);
let _e519 = (*c_1)[2u];
let _e521 = (*c_1)[1u];
let _e524 = mix(vec4<f32>(_e508.z, _e508.y, -1f, 0.6666667f), vec4<f32>(_e513.y, _e513.z, 0f, -0.33333334f), vec4(step(_e519, _e521)));
q = _e524;
let _e527 = (*c_1)[0u];
let _e532 = (*c_1)[0u];
let _e537 = q[0u];
let _e538 = (*c_1)[0u];
r = mix(vec4<f32>(_e524.x, _e524.y, _e524.w, _e527), vec4<f32>(_e532, _e524.y, _e524.z, _e524.x), vec4(step(_e537, _e538)));
let _e543 = r[0u];
let _e545 = r[3u];
let _e547 = r[1u];
let _e549 = (_e543 - min(_e545, _e547));
let _e551 = r[2u];
let _e552 = r[3u];
let _e553 = r[1u];
let _e560 = r[0u];
let _e563 = r[0u];
return vec3<f32>(abs((_e551 + ((_e552 - _e553) / ((6f * _e549) + 0.000001f)))), (_e549 / (_e560 + 0.000001f)), _e563);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6571_: bool;
let _e510 = given.uCalm;
let _e511 = (_e510 <= 0f);
phi_6571_ = _e511;
if _e511 {
let _e513 = given.uPull;
phi_6571_ = (_e513 <= 0f);
}
let _e516 = phi_6571_;
if _e516 {
let _e517 = (*c_2);
return _e517;
}
let _e518 = (*c_2);
param = _e518;
let _e519 = gradeToHsv_f((&param));
h = _e519;
let _e521 = given.uArcMid;
let _e523 = given.uArcWide;
let _e525 = h[0u];
let _e533 = h[1u];
let _e536 = h[2u];
param_1 = vec3<f32>(fract((_e521 + (_e523 * sin((6.2831855f * (_e525 - 0.32f)))))), (_e533 * 0.9f), _e536);
let _e538 = gradeToRgb_f((&param_1));
let _e539 = (*c_2);
let _e541 = given.uPull;
(*c_2) = mix(_e539, _e538, vec3(_e541));
let _e544 = (*c_2);
let _e546 = (*c_2);
(*c_2) = mix(_e546, vec3(dot(_e544, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e510));
let _e550 = min(_e510, 0.5f);
let _e551 = (*c_2);
return ((_e551 * (1f - (0.2f * _e550))) + vec3((0.024f * _e550)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e507 = (*turn);
let _e508 = (_e507 * 6.2831855f);
let _e509 = cos(_e508);
let _e510 = (*c_3);
let _e512 = (*c_3);
let _e517 = (*c_3);
return (((_e510 * _e509) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e512) * sin(_e508))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e517)) * (1f - _e509)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e506 = (*c_4);
return dot(_e506, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6879_: f32;
var phi_6880_: vec3<f32>;
var phi_6881_: f32;
let _e510 = (*c_5);
let _e514 = given.uTouch[0u];
(*c_5) = (min(_e510, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e514)));
let _e518 = (*c_5);
let _e521 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e518, vec3((1f + (select(1.1f, 0.7f, (_e521 < 0f)) * _e521)))), vec3<f32>(0f, 0f, 0f));
let _e529 = (*c_5);
param_2 = _e529;
let _e530 = worldLight_f((&param_2));
let _e533 = given.uTouch[3u];
phi_6879_ = _e530;
if (_e533 > 0f) {
let _e535 = (*c_5);
(*c_5) = max((_e535 + vec3((_e533 * (1f - (2f * min(_e530, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e543 = (*c_5);
param_3 = _e543;
let _e544 = worldLight_f((&param_3));
phi_6879_ = _e544;
}
let _e546 = phi_6879_;
let _e548 = given.uToned;
if (_e548 > 0f) {
let _e550 = clamp(_e546, 0f, 1f);
if (_e550 < 0.5f) {
let _e554 = given.uTones[0i];
let _e557 = given.uTones[1i];
phi_6880_ = mix(_e554, _e557, vec3(smoothstep(0f, 0.5f, _e550)));
} else {
let _e563 = given.uTones[1i];
let _e566 = given.uTones[2i];
phi_6880_ = mix(_e563, _e566, vec3(smoothstep(0.5f, 1f, _e550)));
}
let _e571 = phi_6880_;
let _e572 = (*c_5);
(*c_5) = mix(_e572, _e571, vec3(_e548));
}
let _e575 = (*c_5);
param_4 = _e575;
let _e576 = worldLight_f((&param_4));
let _e578 = (*c_5);
let _e581 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e576), _e578, vec3((1f + (select(1.2f, 1f, (_e581 < 0f)) * _e581)))), vec3<f32>(0f, 0f, 0f));
let _e591 = given.uMist[3u];
if (_e591 > 0f) {
let _e594 = (*p_1)[1u];
let _e596 = clamp((0.5f + _e594), 0f, 1f);
let _e598 = given.uMistFrom;
if (_e598 < 0f) {
phi_6881_ = mix(1f, (1f - _e596), -(_e598));
} else {
phi_6881_ = mix(1f, _e596, _e598);
}
let _e605 = phi_6881_;
let _e606 = (*c_5);
let _e608 = given.uMist;
(*c_5) = mix(_e606, _e608.xyz, vec3(clamp((_e591 * mix(1f, (1.4f * _e605), abs(_e598))), 0f, 1f)));
}
let _e617 = (*c_5);
let _e619 = given.uEdge;
let _e620 = (*p_1);
return (_e617 * (1f - (_e619 * smoothstep(0.3f, 1.05f, length((_e620 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e506 = (*light);
(*light) = max(_e506, vec3<f32>(0f, 0f, 0f));
let _e508 = (*light);
let _e509 = (*light);
let _e513 = (*light);
(*light) = ((_e508 * (vec3<f32>(1f, 1f, 1f) + (_e509 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e513));
let _e516 = (*light);
return pow(_e516, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn auS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e508 = (*x);
let _e509 = (*a);
let _e511 = (*b);
let _e512 = (*a);
(*x) = clamp(((_e508 - _e509) / (_e511 - _e512)), 0f, 1f);
let _e516 = (*x);
let _e517 = (*x);
let _e519 = (*x);
return ((_e516 * _e517) * (3f - (2f * _e519)));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e508 = (*p_2);
param_5 = _e508;
let _e509 = hash21_f((&param_5));
let _e510 = (*p_2);
param_6 = ((_e510 + vec2(_e509)) + vec2<f32>(17.3f, 17.3f));
let _e514 = hash21_f((&param_6));
return vec2<f32>(_e509, _e514);
}
fn auFall_f(col: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>) {
var param_7: vec2<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: vec2<f32>;
var phi_6844_: f32;
phi_6844_ = 0f;
loop {
let _e513 = phi_6844_;
if (_e513 < 3f) {
let _e515 = (*p_3);
let _e520 = given.uTime;
let _e526 = (0.15f * _e513);
let _e533 = (((_e515 * (9f + (6f * _e513))) + vec2<f32>((0.25f * sin(((_e520 * 0.23f) + (_e513 * 2f)))), (_e520 * (0.9f - _e526)))) + vec2((_e513 * 13.7f)));
let _e534 = floor(_e533);
param_7 = _e534;
let _e535 = hash22_f((&param_7));
let _e541 = auAir;
let _e543 = auSun;
param_8 = 0.1f;
param_9 = 0.02f;
param_10 = length((((_e533 - _e534) - vec2<f32>(0.2f, 0.2f)) - (_e535 * 0.6f)));
let _e546 = auS_f((&param_8), (&param_9), (&param_10));
param_11 = (_e534 + vec2<f32>(7.3f, 7.3f));
let _e549 = hash21_f((&param_11));
let _e554 = auSnow;
let _e556 = (*col);
(*col) = (_e556 + ((((((_e541 * 0.8f) + (_e543 * 0.1f)) * _e546) * step(_e549, 0.45f)) * (0.75f - _e526)) * _e554));
continue;
} else {
break;
}
continuing {
phi_6844_ = (_e513 + 1f);
}
}
return;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e506 = (*k);
(*k) = clamp(_e506, 0f, 4f);
let _e508 = (*k);
let _e510 = i32(floor(_e508));
let _e513 = given.uKind[_e510];
let _e518 = given.uKind[min((_e510 + 1i), 4i)];
let _e519 = (*k);
return mix(_e513, _e518, vec3(fract(_e519)));
}
fn auDye_f(k_1: ptr<function, f32>, rich: ptr<function, f32>) -> vec3<f32> {
var param_12: f32;
let _e508 = (*k_1);
param_12 = _e508;
let _e509 = kindColour_f((&param_12));
let _e510 = (_e509 * _e509);
let _e516 = (*rich);
return (mix(vec3<f32>(1f, 0.93f, 0.82f), min((_e510 / vec3(max(dot(_e510, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.05f))), vec3<f32>(2.2f, 2.2f, 2.2f)), vec3(_e516)) * 0.42f);
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
let _e511 = (*p_4);
let _e512 = floor(_e511);
let _e513 = (*p_4);
let _e514 = fract(_e513);
f = ((_e514 * _e514) * (vec2<f32>(3f, 3f) - (_e514 * 2f)));
param_13 = _e512;
let _e519 = hash21_f((&param_13));
param_14 = (_e512 + vec2<f32>(1f, 0f));
let _e521 = hash21_f((&param_14));
let _e523 = f[0u];
param_15 = (_e512 + vec2<f32>(0f, 1f));
let _e526 = hash21_f((&param_15));
param_16 = (_e512 + vec2<f32>(1f, 1f));
let _e528 = hash21_f((&param_16));
let _e529 = f[0u];
let _e532 = f[1u];
return mix(mix(_e519, _e521, _e523), mix(_e526, _e528, _e529), _e532);
}
fn auSmoke_f(q_1: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
var d: vec2<f32>;
var param_17: vec2<f32>;
let _e510 = given.uTime;
let _e513 = given.uTravel;
let _e515 = ((vec2<f32>(0.11f, -0.16f) * _e510) + (vec2<f32>(0.05f, -0.12f) * _e513));
d = _e515;
let _e517 = (*q_1)[0u];
let _e520 = d[0u];
let _e523 = (*seed);
let _e527 = (*q_1)[1u];
let _e530 = d[1u];
let _e538 = (*q_1)[1u];
let _e540 = d[1u];
let _e543 = (*seed);
let _e547 = ((0.5f + (0.25f * sin(((((_e517 * 2.6f) + (_e520 * 2f)) + (_e523 * 3f)) + (1.3f * sin(((_e527 * 1.7f) + _e530))))))) + (0.25f * sin((((_e538 * 1.9f) + (_e540 * 2f)) + _e543))));
let _e549 = (*q_1);
let _e556 = (*seed);
param_17 = ((((_e549 * vec2<f32>(1.9f, 1.3f)) + (_e515 * 1.7f)) + vec2((_e547 * 1.1f))) + vec2((_e556 * 2f)));
let _e560 = noise_f((&param_17));
return ((_e547 * 0.45f) + (0.55f * _e560));
}
fn auBox_f(q_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e507 = (*q_2);
let _e509 = (*b_1);
(*q_2) = (abs(_e507) - _e509);
let _e511 = (*q_2);
let _e515 = (*q_2)[0u];
let _e517 = (*q_2)[1u];
return (length(max(_e511, vec2<f32>(0f, 0f))) + min(max(_e515, _e517), 0f));
}
fn auBasket_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e509 = (*q_3)[0u];
let _e511 = (*q_3)[1u];
let _e515 = (*q_3)[1u];
param_18 = vec2<f32>((_e509 / (0.8f + (0.5f * _e511))), (_e515 - 0.21f));
param_19 = vec2<f32>(0.27f, 0.19f);
let _e518 = auBox_f((&param_18), (&param_19));
return (_e518 - 0.02f);
}
fn auLay_f(col_1: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) {
let _e508 = (*col_1);
let _e509 = auVeil;
let _e511 = (*c_6);
let _e513 = auVeil[3u];
let _e516 = (*a_1);
(*col_1) = mix(_e508, mix(_e509.xyz, _e511, vec3(_e513)), vec3(_e516));
return;
}
fn auSeg_f(q_4: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>) -> f32 {
let _e508 = (*b_2);
let _e509 = (*a_2);
let _e510 = (_e508 - _e509);
let _e511 = (*a_2);
let _e512 = (*q_4);
(*q_4) = (_e512 - _e511);
let _e514 = (*q_4);
let _e515 = (*q_4);
return length((_e514 - (_e510 * clamp((dot(_e515, _e510) / dot(_e510, _e510)), 0f, 1f))));
}
fn auBike_f(q_5: ptr<function, vec2<f32>>) -> f32 {
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var phi_6754_: f32;
var phi_6753_: i32;
var local: f32;
var local_1: f32;
let _e512 = (*q_5)[0u];
let _e516 = (*q_5)[1u];
let _e519 = length(vec2<f32>((abs(_e512) - 0.52f), (_e516 - 0.34f)));
phi_6754_ = min((abs((_e519 - 0.32f)) - 0.02f), (_e519 - 0.045f));
phi_6753_ = 0i;
loop {
let _e526 = phi_6754_;
let _e528 = phi_6753_;
local = _e526;
if (_e528 < 8i) {
let _e530 = (*q_5);
param_20 = _e530;
let _e532 = table_0[_e528];
param_21 = _e532.xy;
let _e535 = table_0[_e528];
param_22 = _e535.zw;
let _e537 = auSeg_f((&param_20), (&param_21), (&param_22));
local_1 = min(_e526, (_e537 - 0.019f));
continue;
} else {
break;
}
continuing {
let _e545 = local_1;
phi_6754_ = _e545;
phi_6753_ = (_e528 + 1i);
}
}
let _e542 = local;
return _e542;
}
fn auIn_f(d_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_23: f32;
var param_24: f32;
var param_25: f32;
let _e510 = (*w);
let _e512 = (*w);
param_23 = _e512;
param_24 = -(_e510);
let _e513 = (*d_1);
param_25 = _e513;
let _e514 = auS_f((&param_23), (&param_24), (&param_25));
return _e514;
}
fn smin_f(a_3: ptr<function, f32>, b_3: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e508 = (*b_3);
let _e509 = (*a_3);
let _e512 = (*k_2);
let _e515 = clamp((0.5f + ((0.5f * (_e508 - _e509)) / _e512)), 0f, 1f);
let _e516 = (*b_3);
let _e517 = (*a_3);
let _e519 = (*k_2);
return (mix(_e516, _e517, _e515) - ((_e519 * _e515) * (1f - _e515)));
}
fn auCat_f(q_6: ptr<function, vec2<f32>>) -> f32 {
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var e: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
let _e519 = (*q_6);
let _e524 = (*q_6);
param_26 = (length(((_e519 - vec2<f32>(0f, 0.13f)) * vec2<f32>(1f, 0.82f))) - 0.125f);
param_27 = (length(((_e524 - vec2<f32>(0.01f, 0.27f)) * vec2<f32>(1f, 0.8f))) - 0.075f);
param_28 = 0.06f;
let _e529 = smin_f((&param_26), (&param_27), (&param_28));
let _e530 = (*q_6);
param_29 = _e529;
param_30 = (length(((_e530 - vec2<f32>(0.02f, 0.385f)) * vec2<f32>(0.95f, 1.1f))) - 0.068f);
param_31 = 0.02f;
let _e535 = smin_f((&param_29), (&param_30), (&param_31));
let _e537 = (*q_6)[0u];
let _e542 = (*q_6)[1u];
e = vec2<f32>((abs((_e537 - 0.02f)) - 0.043f), (_e542 - 0.455f));
let _e546 = e[0u];
let _e550 = e[1u];
let _e554 = e[1u];
let _e560 = given.uTime;
let _e566 = (*q_6);
param_32 = _e566;
param_33 = vec2<f32>(0.05f, 0.03f);
param_34 = vec2<f32>(0.3f, (0.06f + (0.04f * sin((_e560 * 0.7f)))));
let _e567 = auSeg_f((&param_32), (&param_33), (&param_34));
param_35 = min(_e535, max((((abs(_e546) * 0.9f) + (_e550 * 0.45f)) - 0.024f), (-0.05f - _e554)));
param_36 = (_e567 - 0.024f);
param_37 = 0.03f;
let _e569 = smin_f((&param_35), (&param_36), (&param_37));
return _e569;
}
fn auHaze_f(z: ptr<function, f32>, y: ptr<function, f32>) -> vec4<f32> {
let _e507 = auAir;
let _e508 = (*y);
let _e513 = (*z);
let _e518 = ((_e507 * (0.6f + (0.07f * clamp(_e508, 0f, 6f)))) * (0.3f + (0.8f * clamp((_e513 * 0.045f), 0f, 1f))));
let _e519 = (*z);
let _e523 = auMist;
return vec4<f32>(_e518.x, _e518.y, _e518.z, exp((-(max((_e519 - 1.5f), 0f)) * _e523)));
}
fn auBump_f(x_1: ptr<function, f32>) -> f32 {
let _e506 = (*x_1);
let _e508 = (*x_1);
return exp((-(_e506) * _e508));
}
fn auComb_f(u: ptr<function, f32>) -> f32 {
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
let _e512 = (*u);
let _e514 = (*u);
let _e519 = fract(((_e512 * 2.173913f) + (0.25f * sin((_e514 * 2.3f)))));
param_38 = 0.3f;
param_39 = 0.42f;
param_40 = _e519;
let _e520 = auS_f((&param_38), (&param_39), (&param_40));
param_41 = 0.74f;
param_42 = 0.62f;
param_43 = _e519;
let _e521 = auS_f((&param_41), (&param_42), (&param_43));
let _e523 = (*u);
return ((_e520 * _e521) * (0.55f + (0.45f * sin(((_e523 * 3.1f) + 1f)))));
}
fn auEdge_f(k_3: ptr<function, i32>, u_1: ptr<function, f32>, y_1: ptr<function, f32>) -> f32 {
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
let _e515 = (*k_3);
let _e518 = auB[_e515][1u];
let _e521 = (*y_1);
let _e525 = ((0.05f + (0.006f * _e518)) + (0.03f * max((3.5f - _e521), 0f)));
let _e528 = given.uOwn[7i];
if (_e528 < 0f) {
let _e530 = (*k_3);
let _e533 = auB[_e530][2u];
let _e535 = (*k_3);
let _e538 = auB[_e535][2u];
let _e540 = (*u_1);
param_44 = (_e533 + _e525);
param_45 = (_e538 - _e525);
param_46 = abs(_e540);
let _e542 = auS_f((&param_44), (&param_45), (&param_46));
let _e543 = (*u_1);
let _e544 = (*k_3);
let _e547 = auB[_e544][0u];
param_47 = (_e543 + _e547);
let _e549 = auComb_f((&param_47));
return mix(_e542, (0.45f * _e549), clamp(-(_e528), 0f, 1f));
}
let _e554 = (*k_3);
let _e557 = auB[_e554][2u];
let _e559 = (*k_3);
let _e562 = auB[_e559][2u];
let _e564 = (*u_1);
param_48 = (_e557 + _e525);
param_49 = (_e562 - _e525);
param_50 = abs(_e564);
let _e566 = auS_f((&param_48), (&param_49), (&param_50));
let _e567 = (*u_1);
let _e568 = (*u_1);
let _e572 = (*k_3);
return (_e566 * (0.8f + (0.2f * sin(((_e567 * (15f + (9f * _e568))) + (f32(_e572) * 2f))))));
}
fn auBlade_f(col_2: ptr<function, vec3<f32>>, k_4: ptr<function, i32>, r_1: ptr<function, vec2<f32>>) {
var q_7: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: i32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var phi_2887_: bool;
var phi_2905_: bool;
let _e527 = (*k_4);
let _e530 = auB[_e527][1u];
let _e531 = auE;
let _e532 = (*r_1);
q_7 = (_e531 + (_e532 * _e530));
let _e535 = auBase;
let _e537 = q_7[1u];
q_7[1u] = (_e537 - _e535);
let _e540 = q_7[0u];
let _e542 = auLean[0u];
let _e543 = q_7[1u];
let _e546 = (*k_4);
let _e549 = auB[_e546][0u];
let _e550 = ((_e540 - (_e542 * _e543)) - _e549);
let _e551 = auZs;
let _e552 = (_e530 > _e551);
phi_2887_ = _e552;
if !(_e552) {
let _e554 = q_7[1u];
phi_2887_ = (_e554 < -0.05f);
}
let _e557 = phi_2887_;
phi_2905_ = _e557;
if !(_e557) {
let _e560 = (*k_4);
let _e563 = auB[_e560][2u];
let _e567 = given.uOwn[7i];
phi_2905_ = (abs(_e550) > ((_e563 + 1.4f) + (9f * clamp(-(_e567), 0f, 1f))));
}
let _e574 = phi_2905_;
if _e574 {
return;
}
let _e575 = (*k_4);
let _e578 = q_7;
param_51 = _e578;
param_52 = (f32(_e575) * 5.3f);
let _e579 = auSmoke_f((&param_51), (&param_52));
let _e580 = (*k_4);
param_53 = _e580;
param_54 = _e550;
let _e581 = q_7[1u];
param_55 = _e581;
let _e582 = auEdge_f((&param_53), (&param_54), (&param_55));
let _e583 = q_7[0u];
let _e584 = auL;
param_56 = 0f;
param_57 = 0.4f;
param_58 = (_e583 - _e584);
let _e586 = auS_f((&param_56), (&param_57), (&param_58));
let _e588 = auR;
let _e589 = q_7[0u];
param_59 = 0f;
param_60 = 0.35f;
param_61 = (_e588 - _e589);
let _e591 = auS_f((&param_59), (&param_60), (&param_61));
param_62 = (1.5f * _e550);
let _e601 = auBump_f((&param_62));
let _e604 = (*k_4);
let _e607 = auB[_e604][3u];
let _e610 = given.uDrone;
let _e613 = given.uEnergy;
let _e618 = given.uLow;
param_63 = 7.5f;
param_64 = 3f;
let _e621 = q_7[1u];
param_65 = _e621;
let _e622 = auS_f((&param_63), (&param_64), (&param_65));
param_66 = -0.05f;
param_67 = 0.25f;
let _e624 = q_7[1u];
param_68 = _e624;
let _e625 = auS_f((&param_66), (&param_67), (&param_68));
let _e631 = auSun;
let _e633 = (*col_2);
(*col_2) = mix((_e631 * 0.78f), _e633, vec3(exp((-1.05f * ((((((_e582 * _e586) * _e591) * ((0.18f + (0.5f * _e579)) + ((0.85f * _e579) * _e579))) + ((0.13f * _e579) * _e601)) * _e607) * (((((0.35f + ((0.9f * _e610) * (0.5f + _e613))) + (0.2f * _e618)) * _e622) * _e625) * exp((-0.02f * _e530))))))));
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_441_: bool;
var phi_448_: bool;
var phi_455_: bool;
let _e507 = (*uv)[0u];
let _e508 = (_e507 < 0f);
phi_441_ = _e508;
if !(_e508) {
let _e510 = (*uv)[0u];
phi_441_ = (_e510 > 1f);
}
let _e513 = phi_441_;
phi_448_ = _e513;
if !(_e513) {
let _e516 = (*uv)[1u];
phi_448_ = (_e516 < 0f);
}
let _e519 = phi_448_;
phi_455_ = _e519;
if !(_e519) {
let _e522 = (*uv)[1u];
phi_455_ = (_e522 > 1f);
}
let _e525 = phi_455_;
if _e525 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e526 = (*uv);
let _e527 = textureSample(uMapT, uMapS, _e526);
return _e527;
}
fn auRoom_f(n: ptr<function, f32>, up: ptr<function, f32>, side: ptr<function, f32>) -> vec4<f32> {
var a_4: vec4<f32>;
var param_69: vec2<f32>;
let _e510 = (*n);
let _e514 = (*up);
let _e517 = (*side);
param_69 = vec2<f32>(fract(((_e510 * 0.137f) + 0.144f)), clamp(((0.155f + (0.35f * _e514)) + (0.12f * _e517)), 0f, 1f));
let _e522 = piece_f((&param_69));
a_4 = _e522;
let _e525 = a_4[3u];
let _e529 = mix(vec3<f32>(1f, 0.72f, 0.38f), (_e522.xyz / vec3(max(_e525, 0.01f))), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e530 = a_4[3u];
return vec4<f32>(_e529.x, _e529.y, _e529.z, _e530);
}
fn auPool_f(P: ptr<function, vec3<f32>>) -> f32 {
var param_70: i32;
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
var phi_6745_: f32;
var phi_6744_: i32;
var local_2: f32;
var phi_6746_: f32;
var local_3: f32;
var local_4: f32;
phi_6745_ = 0f;
phi_6744_ = 0i;
loop {
let _e518 = phi_6745_;
let _e520 = phi_6744_;
local_2 = _e518;
local_4 = _e518;
if (_e520 < 4i) {
let _e523 = (*P)[0u];
let _e525 = auLean[0u];
let _e527 = (*P)[1u];
let _e532 = auB[_e520][0u];
param_70 = _e520;
param_71 = ((_e523 - (_e525 * _e527)) - _e532);
let _e534 = (*P)[1u];
param_72 = _e534;
let _e535 = auEdge_f((&param_70), (&param_71), (&param_72));
let _e537 = (*P)[2u];
let _e540 = auB[_e520][1u];
let _e543 = auLean[1u];
let _e544 = (*P)[1u];
param_73 = 0.75f;
param_74 = 0.45f;
param_75 = abs(((_e537 - _e540) - (_e543 * _e544)));
let _e548 = auS_f((&param_73), (&param_74), (&param_75));
let _e552 = auB[_e520][3u];
local_3 = (_e518 + ((_e535 * _e548) * _e552));
continue;
} else {
break;
}
continuing {
let _e599 = local_3;
phi_6745_ = _e599;
phi_6744_ = (_e520 + 1i);
}
}
let _e558 = given.uOwn[7i];
let _e604 = local_4;
phi_6746_ = _e604;
if (_e558 < 0f) {
let _e561 = (*P)[0u];
let _e563 = auLean[0u];
let _e565 = (*P)[1u];
param_76 = (_e561 - (_e563 * _e565));
let _e568 = auComb_f((&param_76));
param_77 = 2f;
param_78 = 3.5f;
let _e571 = (*P)[2u];
param_79 = _e571;
let _e572 = auS_f((&param_77), (&param_78), (&param_79));
let _e575 = given.uPad;
let _e579 = given.uHits;
let _e581 = (*P)[2u];
param_80 = (0.3f * ((_e581 - 16f) + (14f * _e579)));
let _e586 = auBump_f((&param_80));
let _e593 = local_2;
phi_6746_ = mix(_e593, (((1.3f * _e568) * _e572) * ((0.4f + (0.6f * _e575)) + ((0.8f * _e579) * _e586))), clamp(-(_e558), 0f, 1f));
}
let _e596 = phi_6746_;
return _e596;
}
fn auSpan_f(col_3: ptr<function, vec3<f32>>, r_2: ptr<function, vec2<f32>>, z_1: ptr<function, f32>, seed_1: ptr<function, f32>) {
var q_8: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var v: vec2<f32>;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: f32;
var param_99: f32;
var m: vec4<f32>;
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
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var phi_4489_: bool;
var phi_6843_: f32;
let _e552 = given.uOwn[6i];
let _e553 = (_e552 <= 0f);
phi_4489_ = _e553;
if !(_e553) {
let _e555 = (*z_1);
let _e556 = auZs;
phi_4489_ = (_e555 > (_e556 + 0.4f));
}
let _e560 = phi_4489_;
if _e560 {
return;
}
let _e561 = auE;
let _e562 = (*r_2);
let _e563 = (*z_1);
q_8 = (_e561 + (_e562 * _e563));
let _e567 = given.uVar;
let _e568 = (_e567 > 0.5f);
if _e568 {
let _e569 = (*z_1);
let _e574 = (*z_1);
let _e580 = q_8[1u];
q_8[1u] = (_e580 - ((-1.53f + (0.53125f * max((_e569 - 7.6f), 0f))) + (0.53f * max((7.6f - _e574), 0f))));
}
let _e582 = auR;
let _e583 = auL;
let _e587 = clamp(_e552, 0f, 1f);
let _e590 = ((0.5f * (_e582 - _e583)) * (1f - (select(0.3f, 0.22f, _e568) * _e587)));
let _e591 = (0.4f * _e590);
param_81 = 0f;
param_82 = 0.8f;
param_83 = _e587;
let _e593 = auS_f((&param_81), (&param_82), (&param_83));
let _e594 = mix(5.5f, select(1.7f, 1.5f, _e568), _e593);
let _e595 = auPx;
let _e596 = (*z_1);
let _e597 = (_e595 * _e596);
let _e599 = q_8[0u];
let _e600 = auL;
let _e601 = auR;
let _e604 = (_e599 - (0.5f * (_e600 + _e601)));
let _e605 = abs(_e604);
let _e607 = q_8[1u];
if (_e607 < _e594) {
phi_6843_ = (_e605 - _e590);
} else {
let _e611 = q_8[1u];
phi_6843_ = ((length(vec2<f32>((_e605 + _e591), (_e611 - _e594))) - _e590) - _e591);
}
let _e618 = phi_6843_;
let _e625 = (_e594 + sqrt(max(((_e590 * _e590) + ((2f * _e590) * _e591)), 0.0001f)));
let _e626 = q_8[1u];
let _e629 = vec2<f32>(_e604, ((_e626 - _e625) - 0.62f));
v = _e629;
let _e630 = auLime;
let _e633 = auBrick;
let _e636 = q_8;
let _e638 = (*seed_1);
param_84 = ((_e636 * vec2<f32>(3f, 2f)) + vec2(_e638));
let _e641 = noise_f((&param_84));
param_85 = (_e618 - 0.26f);
param_86 = _e597;
let _e646 = auIn_f((&param_85), (&param_86));
let _e647 = q_8[1u];
param_87 = 0.06f;
param_88 = 0.02f;
param_89 = fract((atan2((_e647 - _e594), (_e605 + _e591)) * 9f));
let _e654 = auS_f((&param_87), (&param_88), (&param_89));
let _e660 = auAmb;
let _e661 = q_8[1u];
let _e665 = auSun;
let _e667 = q_8[0u];
let _e668 = q_8[1u];
let _e669 = (*z_1);
param_90 = vec3<f32>(_e667, _e668, _e669);
let _e671 = auPool_f((&param_90));
let _e674 = auSun;
let _e676 = given.uHits;
param_91 = (_e618 - 0.035f);
param_92 = _e597;
let _e681 = auIn_f((&param_91), (&param_92));
param_93 = 0.3f;
param_94 = -0.6f;
param_95 = (_e604 / _e590);
let _e684 = auS_f((&param_93), (&param_94), (&param_95));
param_96 = _e629;
param_97 = vec2<f32>(0.2f, 0.3f);
let _e689 = auBox_f((&param_96), (&param_97));
param_98 = _e689;
param_99 = _e597;
let _e690 = auIn_f((&param_98), (&param_99));
let _e691 = (*seed_1);
param_100 = (_e691 * 2.3f);
param_101 = 0.6f;
param_102 = 0f;
let _e693 = auRoom_f((&param_100), (&param_101), (&param_102));
m = _e693;
let _e696 = m[3u];
let _e698 = given.uEnergy;
let _e705 = v[1u];
param_103 = (0.02f - _e597);
param_104 = (0.02f + _e597);
param_105 = min(_e605, abs(_e705));
let _e708 = auS_f((&param_103), (&param_104), (&param_105));
let _e713 = auSnow;
let _e714 = auAmb;
let _e718 = q_8[1u];
param_106 = 0.14f;
param_107 = 0.02f;
param_108 = ((_e625 + 1.25f) - _e718);
let _e720 = auS_f((&param_106), (&param_107), (&param_108));
let _e723 = (*z_1);
param_109 = _e723;
let _e724 = q_8[1u];
param_110 = _e724;
let _e725 = auHaze_f((&param_109), (&param_110));
auVeil = _e725;
let _e727 = q_8[1u];
param_111 = max(-(_e618), ((_e727 - _e625) - 1.25f));
param_112 = _e597;
let _e731 = auIn_f((&param_111), (&param_112));
param_113 = 0f;
param_114 = 0.15f;
param_115 = _e587;
let _e732 = auS_f((&param_113), (&param_114), (&param_115));
let _e734 = (*col_3);
param_116 = _e734;
param_117 = (mix(((((mix(mix(vec3<f32>(0.36f, 0.33f, 0.29f), vec3<f32>(0.86f, 0.85f, 0.8f), vec3(_e630)), vec3<f32>(0.52f, 0.25f, 0.15f), vec3(_e633)) * (0.6f + (0.6f * _e641))) * ((1f - ((0.4f * _e646) * _e654)) + (0.25f * _e646))) * (((_e660 * (0.9f + (0.06f * _e661))) + ((_e665 * 0.22f) * _e671)) + (((_e674 * (0.28f + (0.3f * _e676))) * _e681) * _e684))) * 0.8f), (vec3<f32>(0.01f, 0.01f, 0.01f) + ((_e693.xyz * (0.2f + (_e696 * _e698))) * _e708)), vec3(_e690)) + (((_e714 * _e713) * 3f) * _e720));
param_118 = (_e731 * _e732);
auLay_f((&param_116), (&param_117), (&param_118));
let _e735 = param_116;
(*col_3) = _e735;
return;
}
fn rot_f(a_5: ptr<function, f32>) -> mat2x2<f32> {
let _e506 = (*a_5);
let _e507 = cos(_e506);
let _e508 = (*a_5);
let _e509 = sin(_e508);
return mat2x2<f32>(vec2<f32>(_e507, -(_e509)), vec2<f32>(_e509, _e507));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e506 = (*n_1);
return fract((sin((_e506 * 127.1f)) * 43758.547f));
}
fn auCard_f(col_4: ptr<function, vec3<f32>>, r_3: ptr<function, vec2<f32>>, z_2: ptr<function, f32>, h_1: ptr<function, f32>, size: ptr<function, f32>, seed_2: ptr<function, f32>, b_4: ptr<function, vec3<f32>>) {
var q_9: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var b_5: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec3<f32>;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var v_1: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var phi_2041_: bool;
var phi_6751_: f32;
var phi_6752_: f32;
let _e608 = auE;
let _e609 = (*r_3);
let _e610 = (*z_2);
let _e612 = (_e608 + (_e609 * _e610));
q_9 = _e612;
let _e613 = auPx;
let _e614 = (*z_2);
let _e615 = (_e613 * _e614);
let _e616 = auMany;
let _e617 = clamp(_e616, 0f, 1f);
let _e618 = (*z_2);
let _e619 = auZs;
let _e620 = (_e618 > _e619);
phi_2041_ = _e620;
if !(_e620) {
let _e623 = q_9[1u];
phi_2041_ = (abs((_e623 - 3.3f)) > 2.4f);
}
let _e628 = phi_2041_;
if _e628 {
return;
}
let _e629 = (*z_2);
param_119 = _e629;
let _e631 = q_9[1u];
param_120 = _e631;
let _e632 = auHaze_f((&param_119), (&param_120));
auVeil = _e632;
let _e635 = q_9[0u];
let _e638 = (*seed_2);
param_121 = _e638;
let _e639 = hash11_f((&param_121));
let _e643 = q_9[0u];
let _e649 = given.uTime;
let _e651 = (*seed_2);
let _e656 = (*h_1);
(*h_1) = (_e656 + ((((-0.9f * _e617) + ((0.1f * (_e635 - 0.2f)) * (_e639 - 0.3f))) - (0.04f * cos((_e643 * 1.2f)))) + (0.015f * sin(((_e649 * 0.31f) + _e651)))));
let _e658 = (*h_1);
let _e659 = q_9[1u];
let _e660 = (_e658 - _e659);
let _e661 = q_9[0u];
let _e663 = (*seed_2);
let _e665 = ((_e661 * 1.6129032f) + (_e663 * 0.37f));
let _e666 = floor(_e665);
let _e667 = (*seed_2);
param_122 = vec2<f32>(_e666, _e667);
let _e669 = hash21_f((&param_122));
let _e671 = (*seed_2);
param_123 = vec2<f32>((_e666 + 5f), (_e671 * 1.7f));
let _e674 = hash21_f((&param_123));
if ((_e660 > -0.1f) && (_e660 < 2f)) {
let _e678 = (_e669 * 0.8f);
let _e681 = auMany;
param_124 = (_e678 - 0.05f);
param_125 = (_e678 + 0.12f);
param_126 = (0.62f + (0.42f * _e681));
let _e684 = auS_f((&param_124), (&param_125), (&param_126));
let _e687 = given.uOwn[7i];
let _e693 = given.uOwn[6i];
let _e699 = (1f - (0.999f * clamp((4f * clamp(-(_e693), 0f, 1f)), 0f, 1f)));
let _e700 = ((_e684 * (1f - clamp(_e687, 0f, 1f))) * _e699);
let _e707 = (*seed_2);
let _e712 = given.uHits;
let _e718 = ((((_e665 - _e666) - 0.5f) * 0.62f) + (_e660 * ((0.05f * sin((((_e649 * 0.43f) + (_e666 * 1.3f)) + _e707))) + ((0.2f * _e712) * (1f - _e712)))));
let _e723 = (*size);
let _e729 = vec2<f32>((0.17f + (0.1f * _e674)), ((((0.35f + (0.75f * _e669)) * _e723) * _e700) * (0.5f + (0.35f * _e617))));
b_5 = _e729;
let _e731 = b_5[1u];
param_127 = vec2<f32>(_e718, (_e660 - _e731));
param_128 = (_e729 + vec2<f32>((-0.03f * _e660), (0.02f * sin(((_e718 * 22f) + _e666)))));
let _e741 = auBox_f((&param_127), (&param_128));
phi_6751_ = _e741;
if (_e674 > 0.55f) {
param_129 = 0.5f;
let _e743 = rot_f((&param_129));
let _e746 = b_5[0u];
param_130 = (_e743 * vec2<f32>(((abs(_e718) - _e746) - 0.02f), (_e660 - 0.12f)));
param_131 = vec2<f32>(0.07f, 0.11f);
let _e752 = auBox_f((&param_130), (&param_131));
phi_6751_ = min(_e741, _e752);
}
let _e755 = phi_6751_;
param_132 = floor((_e674 * 4.99f));
param_133 = 0.36f;
let _e758 = auDye_f((&param_132), (&param_133));
let _e759 = auAmb;
let _e761 = auSun;
param_134 = -0.05f;
param_135 = 0f;
param_136 = _e755;
let _e763 = auS_f((&param_134), (&param_135), (&param_136));
param_137 = _e755;
param_138 = _e615;
let _e769 = auIn_f((&param_137), (&param_138));
param_139 = 0f;
param_140 = 0.1f;
param_141 = _e700;
let _e770 = auS_f((&param_139), (&param_140), (&param_141));
let _e772 = (*col_4);
param_142 = _e772;
param_143 = (_e758 * ((_e759 * 1.2f) + (_e761 * (0.21f + ((0.35f * _e712) * _e763)))));
param_144 = (_e769 * _e770);
auLay_f((&param_142), (&param_143), (&param_144));
let _e773 = param_142;
(*col_4) = _e773;
param_145 = (abs(_e660) - 0.018f);
param_146 = _e615;
let _e776 = auIn_f((&param_145), (&param_146));
let _e777 = auMany;
let _e783 = (*col_4);
param_147 = _e783;
param_148 = vec3<f32>(0.02f, 0.02f, 0.02f);
param_149 = ((_e776 * clamp((1.3f + (1.3f * _e777)), 0f, 1f)) * _e699);
auLay_f((&param_147), (&param_148), (&param_149));
let _e784 = param_147;
(*col_4) = _e784;
}
let _e787 = given.uOwn[7i];
if (((_e787 > 0f) && (_e660 > -0.3f)) && (_e660 < 1.8f)) {
let _e793 = q_9[0u];
let _e795 = (*seed_2);
let _e797 = ((_e793 * 5.882353f) + (_e795 * 0.71f));
let _e798 = floor(_e797);
let _e799 = (*seed_2);
param_150 = vec2<f32>(_e798, (_e799 + 2f));
let _e802 = hash21_f((&param_150));
let _e806 = clamp(_e787, 0f, 1f);
let _e808 = auMany;
let _e814 = clamp((_e660 / max((((0.25f + ((1.2f * _e802) * _e802)) * _e806) * (1f + (0.4f * _e808))), 0.05f)), 0f, 1f);
let _e825 = (*seed_2);
param_151 = ((_e612 * 34f) + vec2(_e825));
let _e828 = noise_f((&param_151));
param_152 = select(1f, 3f, (_e802 > 0.4f));
param_153 = 0.85f;
let _e837 = auDye_f((&param_152), (&param_153));
let _e841 = auAmb;
let _e843 = auSun;
let _e845 = given.uHits;
let _e851 = ((_e837 * (0.75f + (0.8f * _e828))) * ((_e841 * 1.5f) + (_e843 * (0.3f + ((0.35f * _e845) * _e814)))));
param_154 = (abs(((((_e797 - _e798) - 0.5f) * 0.17f) + ((0.03f * _e660) * sin(((_e649 * 0.5f) + _e798))))) - ((0.085f * sqrt((1f - _e814))) * (0.65f + (0.6f * _e828))));
param_155 = _e615;
let _e860 = auIn_f((&param_154), (&param_155));
param_156 = 1f;
param_157 = 0.96f;
param_158 = _e814;
let _e863 = auS_f((&param_156), (&param_157), (&param_158));
param_159 = 0f;
param_160 = 0.1f;
param_161 = _e806;
let _e865 = auS_f((&param_159), (&param_160), (&param_161));
let _e869 = (*col_4);
param_162 = _e869;
param_163 = mix(_e851, ((_e851.yyy * 0.4f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((0.35f * _e814)));
param_164 = ((((_e860 * step(0f, _e660)) * _e863) * _e865) * step(0.25f, _e802));
auLay_f((&param_162), (&param_163), (&param_164));
let _e870 = param_162;
(*col_4) = _e870;
let _e872 = (*seed_2);
param_165 = ((_e612 * 13f) + vec2(_e872));
let _e875 = noise_f((&param_165));
param_166 = 0f;
param_167 = 0.12f;
param_168 = ((0.17f + (0.22f * _e875)) - abs((_e660 + 0.02f)));
let _e881 = auS_f((&param_166), (&param_167), (&param_168));
param_169 = 0f;
param_170 = 0.3f;
param_171 = _e806;
let _e882 = auS_f((&param_169), (&param_170), (&param_171));
let _e886 = auAmb;
let _e888 = auSun;
param_172 = 0.25f;
param_173 = 0.35f;
param_174 = _e875;
let _e892 = auS_f((&param_172), (&param_173), (&param_174));
let _e894 = (*col_4);
param_175 = _e894;
param_176 = (mix(vec3<f32>(0.02f, 0.05f, 0.015f), vec3<f32>(0.22f, 0.36f, 0.1f), vec3(_e875)) * ((_e886 * 1.3f) + (_e888 * 0.22f)));
param_177 = ((_e881 * _e882) * _e892);
auLay_f((&param_175), (&param_176), (&param_177));
let _e895 = param_175;
(*col_4) = _e895;
}
let _e896 = q_9[0u];
let _e898 = select(1f, -1f, (_e896 < 0f));
let _e901 = (*seed_2);
(*seed_2) = (_e901 + (3.5f + (2.2f * _e898)));
let _e905 = (*b_4)[2u];
(*b_4)[2u] = (_e905 - (0.2f * _e898));
let _e907 = (*seed_2);
param_178 = _e907;
let _e908 = hash11_f((&param_178));
let _e909 = (_e908 * 0.9f);
let _e912 = auMany;
param_179 = (_e909 - 0.1f);
param_180 = (_e909 + 0.1f);
param_181 = (0.55f + (0.6f * _e912));
let _e915 = auS_f((&param_179), (&param_180), (&param_181));
let _e917 = (*b_4)[0u];
let _e922 = given.uOwn[6i];
let _e930 = (_e898 < 0f);
if _e930 {
let _e932 = given.uVar;
phi_6752_ = (1f - _e932);
} else {
phi_6752_ = 1f;
}
let _e935 = phi_6752_;
let _e936 = (((_e915 * step(0.01f, _e917)) * (1f - (0.999f * clamp((4f * clamp(-(_e922), 0f, 1f)), 0f, 1f)))) * _e935);
let _e938 = (*b_4);
let _e940 = (_e938.xy * sqrt(_e936));
(*b_4)[0u] = _e940.x;
(*b_4)[1u] = _e940.y;
let _e944 = q_9[0u];
let _e945 = auL;
let _e946 = auR;
let _e949 = (*b_4)[0u];
let _e953 = q_9[1u];
let _e954 = (*b_4)[2u];
v_1 = vec2<f32>(((_e944 - select(_e946, _e945, _e930)) + (_e898 * (_e949 + 0.46f))), (_e953 - _e954));
let _e958 = v_1[1u];
let _e961 = (*seed_2);
let _e966 = v_1[0u];
v_1[0u] = (_e966 + ((0.012f * _e958) * sin(((_e649 * 0.37f) + _e961))));
let _e968 = v_1;
param_182 = _e968;
let _e969 = (*b_4);
param_183 = _e969.xy;
let _e971 = auBox_f((&param_182), (&param_183));
if (_e971 < 0.4f) {
let _e973 = (*seed_2);
param_184 = (_e973 + 3.1f);
let _e975 = hash11_f((&param_184));
param_185 = floor((_e975 * 3.99f));
param_186 = 0.5f;
let _e978 = auDye_f((&param_185), (&param_186));
let _e979 = v_1[0u];
let _e981 = (*seed_2);
let _e985 = v_1[1u];
param_187 = (abs((_e971 + 0.06f)) - 0.012f);
param_188 = _e615;
let _e994 = auIn_f((&param_187), (&param_188));
let _e997 = auAmb;
let _e999 = auSun;
param_189 = -0.1f;
param_190 = 0f;
param_191 = _e971;
let _e1003 = auS_f((&param_189), (&param_190), (&param_191));
let _e1008 = v_1;
let _e1010 = (*b_4)[1u];
let _e1014 = (*b_4)[0u];
param_192 = (_e1008 - vec2<f32>((_e898 * 0.2f), (_e1010 + 0.06f)));
param_193 = vec2<f32>((_e1014 + 0.25f), 0.018f);
let _e1017 = auBox_f((&param_192), (&param_193));
param_194 = _e1017;
param_195 = _e615;
let _e1018 = auIn_f((&param_194), (&param_195));
let _e1020 = (*col_4);
param_196 = _e1020;
param_197 = vec3<f32>(0.015f, 0.015f, 0.015f);
param_198 = (_e1018 * _e936);
auLay_f((&param_196), (&param_197), (&param_198));
let _e1021 = param_196;
(*col_4) = _e1021;
param_199 = _e971;
param_200 = _e615;
let _e1022 = auIn_f((&param_199), (&param_200));
param_201 = 0f;
param_202 = 0.15f;
param_203 = _e936;
let _e1023 = auS_f((&param_201), (&param_202), (&param_203));
let _e1025 = (*col_4);
param_204 = _e1025;
param_205 = ((_e978 * (0.6f + ((0.2f * sin(((_e979 * 40f) + _e981))) * sin((_e985 * 3f))))) * (((_e997 * 1.25f) + ((_e999 * (0.2f - (0.1f * _e898))) * _e1003)) * (1f + (0.7f * _e994))));
param_206 = (_e1022 * _e1023);
auLay_f((&param_204), (&param_205), (&param_206));
let _e1026 = param_204;
(*col_4) = _e1026;
let _e1027 = v_1;
let _e1028 = (*b_4)[1u];
let _e1032 = length((_e1027 + vec2<f32>(0f, (_e1028 + 0.14f))));
let _e1034 = auNight;
let _e1036 = given.uKeys;
param_207 = (_e1032 - 0.045f);
param_208 = _e615;
let _e1042 = auIn_f((&param_207), (&param_208));
param_209 = 0.38f;
param_210 = 0.15f;
param_211 = _e971;
let _e1048 = auS_f((&param_209), (&param_210), (&param_211));
let _e1052 = (*col_4);
(*col_4) = (_e1052 + (((vec3<f32>(1f, 0.62f, 0.28f) * _e936) * (0.06f + (0.94f * max(_e1034, _e1036)))) * ((_e1042 * 2.2f) + ((0.35f * exp((_e1032 * -5f))) * _e1048))));
}
return;
}
fn auFog_f(c_7: ptr<function, vec3<f32>>, z_3: ptr<function, f32>, y_2: ptr<function, f32>) -> vec3<f32> {
var h_2: vec4<f32>;
var param_212: f32;
var param_213: f32;
let _e511 = (*z_3);
param_212 = _e511;
let _e512 = (*y_2);
param_213 = _e512;
let _e513 = auHaze_f((&param_212), (&param_213));
h_2 = _e513;
let _e515 = (*c_7);
let _e517 = h_2[3u];
return mix(_e513.xyz, _e515, vec3(_e517));
}
fn auStone_f(q_10: ptr<function, vec2<f32>>, w_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var c_8: vec2<f32>;
var f_1: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: vec2<f32>;
var a_6: vec3<f32>;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
let _e524 = (*q_10);
c_8 = (_e524 * vec2<f32>(1.6129032f, 2.3809524f));
let _e526 = (*w_1);
(*w_1) = (_e526 * vec2<f32>(1.6129032f, 2.3809524f));
let _e529 = c_8[1u];
let _e533 = c_8[0u];
c_8[0u] = (_e533 + (0.5f * floor(_e529)));
let _e535 = c_8;
f_1 = abs((fract(_e535) - vec2<f32>(0.5f, 0.5f)));
param_214 = 0.35f;
param_215 = 0.1f;
let _e540 = (*w_1)[1u];
param_216 = _e540;
let _e541 = auS_f((&param_214), (&param_215), (&param_216));
let _e542 = (*q_10);
param_217 = (_e542 * 3.1f);
let _e544 = noise_f((&param_217));
let _e545 = c_8;
param_218 = floor(_e545);
let _e547 = hash21_f((&param_218));
let _e553 = mix(vec3<f32>(0.3f, 0.29f, 0.28f), vec3<f32>(0.5f, 0.47f, 0.42f), vec3(((mix(0.5f, _e547, _e541) * 0.7f) + (0.3f * _e544))));
a_6 = _e553;
let _e555 = a_6[0u];
let _e559 = auBrick;
let _e563 = auLime;
a_6 = (mix(_e553, (vec3<f32>(0.55f, 0.25f, 0.15f) * (0.7f + (0.6f * _e555))), vec3((0.8f * _e559))) * (1f + (0.6f * _e563)));
let _e569 = (*w_1)[0u];
param_219 = (0.47f - _e569);
param_220 = 0.5f;
let _e572 = f_1[0u];
param_221 = _e572;
let _e573 = auS_f((&param_219), (&param_220), (&param_221));
let _e574 = (*w_1)[1u];
param_222 = (0.45f - _e574);
param_223 = 0.5f;
let _e577 = f_1[1u];
param_224 = _e577;
let _e578 = auS_f((&param_222), (&param_223), (&param_224));
let _e582 = auWet;
let _e586 = a_6;
let _e587 = (_e586 * ((1f - ((0.55f * _e541) * max(_e573, _e578))) * (1f - (0.5f * _e582))));
a_6 = _e587;
let _e591 = auSnow;
param_225 = 0f;
param_226 = 0.5f;
param_227 = ((_e591 * 1.5f) - (0.7f * _e544));
let _e595 = auS_f((&param_225), (&param_226), (&param_227));
return mix(_e587, (vec3<f32>(0.85f, 0.87f, 0.9f) * (0.9f + (0.2f * _e544))), vec3(_e595));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e506 = (*x_2);
let _e508 = (clamp(_e506, 0f, 1f) * 15f);
let _e510 = i32(floor(_e508));
let _e513 = given.uBands[_e510];
let _e518 = given.uBands[min((_e510 + 1i), 15i)];
return mix(_e513, _e518, fract(_e508));
}
fn auCliff_f(s: ptr<function, f32>, y_3: ptr<function, f32>, side_1: ptr<function, f32>, w_2: ptr<function, vec2<f32>>, lit: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: vec2<f32>;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
let _e525 = (*s);
let _e527 = (*y_3);
let _e530 = (*y_3);
let _e532 = (*s);
let _e536 = (*side_1);
let _e539 = (vec2<f32>(((_e525 * 0.42f) + (0.3f * _e527)), ((_e530 * 0.42f) - (0.1f * _e532))) + vec2((_e536 * 7f)));
param_228 = _e539;
let _e540 = noise_f((&param_228));
let _e541 = (*y_3);
let _e543 = (*s);
param_229 = (_e539 * 3.1f);
let _e549 = noise_f((&param_229));
let _e551 = ((((_e541 * 0.8f) + (0.22f * _e543)) + (2.6f * _e540)) + (0.5f * _e549));
param_230 = 0.2f;
param_231 = 0.05f;
let _e553 = (*w_2)[1u];
param_232 = _e553;
let _e554 = auS_f((&param_230), (&param_231), (&param_232));
let _e565 = ((0.5f + (0.5f * sin((_e551 * 4.2f)))) + ((0.22f * _e554) * sin(((_e551 * 17f) + (3f * _e540)))));
let _e566 = vec3(_e565);
let _e569 = auLime;
let _e573 = auBrick;
param_233 = 1f;
param_234 = 0.8f;
let _e576 = auDye_f((&param_233), (&param_234));
let _e580 = (*s);
let _e582 = (*y_3);
let _e587 = (*y_3);
let _e589 = (*side_1);
param_235 = vec2<f32>((((_e580 * 0.55f) + (_e582 * 0.8f)) + (1.7f * _e540)), ((_e587 * 0.12f) + (_e589 * 3f)));
let _e593 = noise_f((&param_235));
let _e599 = (*lit);
(*lit) = (_e599 * ((0.35f + ((1.2f * _e593) * _e593)) + (0.35f * _e565)));
let _e601 = auSun;
param_236 = 1f;
param_237 = 8f;
let _e606 = (*y_3);
param_238 = _e606;
let _e607 = auS_f((&param_236), (&param_237), (&param_238));
let _e610 = given.uEnergy;
param_239 = fract((_e551 * 0.16f));
let _e614 = band_f((&param_239));
let _e618 = (*lit);
(*lit) = (_e618 + (((_e601 * (0.03f + ((0.16f * _e593) * _e593))) * _e607) * (0.6f + ((0.8f * _e610) * _e614))));
let _e620 = auSnow;
param_240 = 0.55f;
param_241 = 0.8f;
param_242 = ((_e565 * _e593) + (0.2f * _e540));
let _e624 = auS_f((&param_240), (&param_241), (&param_242));
let _e628 = (*lit);
return (mix((mix(mix(mix(vec3<f32>(0.3f, 0.27f, 0.24f), vec3<f32>(0.56f, 0.5f, 0.42f), _e566), mix(vec3<f32>(0.52f, 0.64f, 0.7f), vec3<f32>(0.9f, 0.93f, 0.92f), _e566), vec3(_e569)), mix(vec3<f32>(0.36f, 0.1f, 0.05f), vec3<f32>(0.78f, 0.4f, 0.2f), _e566), vec3(_e573)) * mix(vec3<f32>(1f, 1f, 1f), (_e576 * 2.3f), vec3<f32>(0.25f, 0.25f, 0.25f))), vec3<f32>(0.9f, 0.9f, 0.9f), vec3((_e620 * _e624))) * _e628);
}
fn auFront_f(s_1: ptr<function, f32>, y_4: ptr<function, f32>, side_2: ptr<function, f32>, w_3: ptr<function, vec2<f32>>, lit_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_243: vec2<f32>;
var param_244: f32;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: vec2<f32>;
var j: vec2<f32>;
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
var q_11: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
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
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var a_7: vec4<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var q_12: vec2<f32>;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: f32;
var param_292: f32;
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var a_8: vec4<f32>;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: vec2<f32>;
var param_311: vec2<f32>;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: vec2<f32>;
var param_318: f32;
var param_319: vec2<f32>;
var param_320: f32;
var param_321: vec2<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var phi_6748_: vec3<f32>;
var phi_6747_: vec3<f32>;
var phi_6750_: vec3<f32>;
var phi_6749_: vec3<f32>;
let _e603 = (*s_1);
let _e605 = floor((_e603 * 0.29411763f));
let _e606 = (*s_1);
let _e608 = (_e606 - (_e605 * 3.4f));
let _e609 = (*side_2);
param_243 = vec2<f32>(_e605, ((_e609 * 3f) + 11f));
let _e613 = hash21_f((&param_243));
let _e615 = (*w_3)[0u];
let _e617 = (*w_3)[1u];
let _e618 = max(_e615, _e617);
param_244 = floor((_e613 * 3.99f));
param_245 = 0.24f;
let _e621 = auDye_f((&param_244), (&param_245));
let _e623 = auLime;
let _e625 = mix((_e621 * 0.45f), vec3<f32>(0.14f, 0.26f, 0.42f), vec3(_e623));
let _e626 = vec3(_e613);
let _e628 = auLime;
let _e632 = auBrick;
let _e635 = (*s_1);
let _e637 = (*y_4);
param_246 = vec2<f32>((_e635 * 2.3f), (_e637 * 0.5f));
let _e640 = noise_f((&param_246));
let _e643 = (*s_1);
let _e645 = (*y_4);
param_247 = vec2<f32>((_e643 * 7f), (_e645 * 1.2f));
let _e648 = noise_f((&param_247));
let _e652 = (*s_1);
let _e654 = (*y_4);
let _e659 = (*y_4);
j = abs((fract(vec2<f32>(((_e652 * 3.3333333f) + (0.5f * floor((_e654 * 9.090909f)))), (_e659 * 9.090909f))) - vec2<f32>(0.5f, 0.5f)));
let _e665 = auBrick;
param_248 = 0.06f;
param_249 = 0.02f;
let _e667 = (*w_3)[1u];
param_250 = _e667;
let _e668 = auS_f((&param_248), (&param_249), (&param_250));
param_251 = 0.42f;
param_252 = 0.48f;
let _e671 = j[0u];
param_253 = _e671;
let _e672 = auS_f((&param_251), (&param_252), (&param_253));
param_254 = 0.35f;
param_255 = 0.46f;
let _e674 = j[1u];
param_256 = _e674;
let _e675 = auS_f((&param_254), (&param_255), (&param_256));
let _e682 = (*w_3)[0u];
param_257 = (abs(_e608) - 0.05f);
param_258 = (_e682 + 0.02f);
let _e684 = auIn_f((&param_257), (&param_258));
let _e687 = (((mix(mix(mix(vec3<f32>(0.34f, 0.31f, 0.28f), vec3<f32>(0.56f, 0.52f, 0.45f), _e626), vec3<f32>(0.86f, 0.85f, 0.8f), vec3(_e628)), mix(vec3<f32>(0.46f, 0.19f, 0.12f), vec3<f32>(0.58f, 0.33f, 0.16f), _e626), vec3(_e632)) * ((0.58f + (0.5f * _e640)) + (0.4f * _e648))) * (1f - (((0.4f * _e665) * _e668) * max(_e672, _e675)))) * (1f - (0.55f * _e684)));
let _e688 = (*y_4);
if (_e688 < 2.7f) {
let _e691 = (*y_4);
let _e693 = vec2<f32>((_e608 - 1.85f), (_e691 - 1.15f));
q_11 = _e693;
param_259 = _e693;
param_260 = vec2<f32>(1.2f, 1.12f);
let _e694 = auBox_f((&param_259), (&param_260));
param_261 = _e694;
param_262 = _e618;
let _e695 = auIn_f((&param_261), (&param_262));
let _e696 = (*y_4);
let _e697 = (_e696 * 10f);
let _e698 = fract(_e697);
let _e701 = clamp((floor(_e697) * 0.045454547f), 0f, 1f);
param_263 = _e701;
let _e702 = band_f((&param_263));
param_264 = 0f;
param_265 = 0.55f;
param_266 = _e698;
let _e703 = auS_f((&param_264), (&param_265), (&param_266));
param_267 = 1f;
param_268 = 0.9f;
param_269 = _e698;
let _e705 = auS_f((&param_267), (&param_268), (&param_269));
param_270 = 0.06f;
param_271 = 0.02f;
let _e708 = (*w_3)[1u];
param_272 = _e708;
let _e709 = auS_f((&param_270), (&param_271), (&param_272));
let _e710 = mix(0.62f, (0.35f + ((0.65f * _e703) * _e705)), _e709);
let _e715 = q_11[0u];
param_273 = (abs((abs(_e715) - 0.4f)) - 0.03f);
let _e720 = (*w_3)[0u];
param_274 = _e720;
let _e721 = auIn_f((&param_273), (&param_274));
param_275 = 0f;
param_276 = 0.7f;
let _e727 = (*y_4);
param_277 = _e727;
let _e728 = auS_f((&param_275), (&param_276), (&param_277));
param_278 = (3f * _e701);
param_279 = 0.35f;
let _e735 = auDye_f((&param_278), (&param_279));
let _e741 = given.uEnergy;
param_280 = _e605;
param_281 = 0.4f;
let _e743 = (*side_2);
param_282 = _e743;
let _e744 = auRoom_f((&param_280), (&param_281), (&param_282));
a_7 = _e744;
param_283 = 0.75f;
param_284 = 0.96f;
param_285 = _e698;
let _e745 = auS_f((&param_283), (&param_284), (&param_285));
let _e746 = (*w_3)[1u];
let _e747 = (*w_3)[0u];
param_286 = 0.024f;
param_287 = 0.008f;
param_288 = (_e746 + (0.25f * _e747));
let _e750 = auS_f((&param_286), (&param_287), (&param_288));
let _e756 = a_7[3u];
phi_6748_ = ((((((_e735 * (_e695 * (_e710 - 0.3f))) * _e702) * _e702) * 0.35f) * _e741) + (((_e744.xyz * (_e695 * mix(0.12f, _e745, _e750))) * _e756) * (0.1f + (0.8f * _e741))));
phi_6747_ = (mix(_e687, ((_e625 * (0.5f + (_e710 * 0.9f))) * (1f - (0.6f * _e721))), vec3(_e695)) * (0.6f + (0.4f * _e728)));
} else {
let _e762 = (*y_4);
let _e765 = floor(((_e762 - 2.7f) * 0.4f));
let _e766 = (*y_4);
let _e769 = ((_e766 - 2.7f) - (_e765 * 2.5f));
let _e771 = floor((_e608 * 0.58823526f));
let _e776 = vec2<f32>((_e608 - ((_e771 + 0.5f) * 1.7f)), (_e769 - 1.2f));
q_12 = _e776;
param_289 = _e776;
param_290 = vec2<f32>(0.36f, 0.62f);
let _e777 = auBox_f((&param_289), (&param_290));
param_291 = _e777;
param_292 = _e618;
let _e778 = auIn_f((&param_291), (&param_292));
let _e780 = q_12[0u];
let _e784 = q_12[1u];
param_293 = vec2<f32>((abs(_e780) - 0.58f), _e784);
param_294 = vec2<f32>(0.19f, 0.66f);
let _e786 = auBox_f((&param_293), (&param_294));
param_295 = _e786;
param_296 = _e618;
let _e787 = auIn_f((&param_295), (&param_296));
param_297 = 0.1f;
param_298 = 0.6f;
param_299 = fract((_e769 * 11.111111f));
let _e790 = auS_f((&param_297), (&param_298), (&param_299));
param_300 = 0.05f;
param_301 = 0.015f;
let _e791 = (*w_3)[1u];
param_302 = _e791;
let _e792 = auS_f((&param_300), (&param_301), (&param_302));
param_303 = (_e605 + (0.5f * _e771));
param_304 = (0.5f + _e765);
let _e804 = (*side_2);
param_305 = _e804;
let _e805 = auRoom_f((&param_303), (&param_304), (&param_305));
a_8 = _e805;
let _e807 = a_8[3u];
let _e809 = given.uEnergy;
let _e813 = auNight;
let _e815 = given.uKeys;
let _e821 = (*side_2);
param_306 = vec2<f32>(((_e605 * 3f) + _e771), (_e765 + _e821));
let _e824 = hash21_f((&param_306));
let _e830 = q_12[0u];
let _e832 = q_12[1u];
param_307 = (0.02f - _e618);
param_308 = (0.02f + _e618);
param_309 = min(abs(_e830), abs((abs((_e832 - 0.1f)) - 0.22f)));
let _e838 = auS_f((&param_307), (&param_308), (&param_309));
let _e843 = auNight;
let _e846 = auSnow;
param_310 = (_e776 + vec2<f32>(0f, 0.7f));
param_311 = vec2<f32>(0.46f, 0.05f);
let _e851 = auBox_f((&param_310), (&param_311));
param_312 = _e851;
param_313 = _e618;
let _e852 = auIn_f((&param_312), (&param_313));
param_314 = (abs(_e769) - 0.06f);
let _e857 = (*w_3)[1u];
param_315 = _e857;
let _e858 = auIn_f((&param_314), (&param_315));
phi_6748_ = (((_e805.xyz * (_e778 * _e838)) * ((_e807 * (0.35f + (0.9f * _e809))) + ((0.05f + (0.3f * max(_e813, _e815))) * step(0.6f, _e824)))) * (0.8f + _e843));
phi_6747_ = (mix(mix(mix(_e687, (_e625 * (0.7f + (0.8f * mix(0.5f, _e790, _e792)))), vec3(_e787)), vec3<f32>(0.05f, 0.055f, 0.06f), vec3(_e778)), vec3((0.6f + (0.5f * _e846))), vec3(_e852)) * (1f - (0.4f * _e858)));
}
let _e863 = phi_6748_;
let _e865 = phi_6747_;
let _e868 = given.uOwn[7i];
phi_6750_ = _e863;
phi_6749_ = _e865;
if (_e868 > 0f) {
let _e870 = (*s_1);
let _e872 = (*side_2);
let _e874 = (*y_4);
param_316 = vec2<f32>(((_e870 * 0.8f) + _e872), (_e874 * 0.55f));
let _e877 = noise_f((&param_316));
let _e879 = (*s_1);
let _e880 = (*y_4);
param_317 = (vec2<f32>(_e879, _e880) * 4.1f);
let _e883 = noise_f((&param_317));
param_318 = 0.6f;
let _e886 = rot_f((&param_318));
let _e887 = (*s_1);
let _e888 = (*y_4);
param_319 = ((_e886 * vec2<f32>(_e887, _e888)) * 14f);
let _e892 = noise_f((&param_319));
param_320 = 2f;
let _e894 = rot_f((&param_320));
let _e895 = (*s_1);
let _e896 = (*y_4);
param_321 = ((_e894 * vec2<f32>(_e895, _e896)) * 25f);
let _e900 = noise_f((&param_321));
let _e902 = ((0.6f * _e892) + (0.4f * _e900));
let _e906 = clamp(_e868, 0f, 1f);
let _e909 = (*y_4);
param_322 = 0f;
param_323 = 0.1f;
param_324 = ((((((0.65f * _e877) + (0.35f * _e883)) + (0.12f * _e902)) - 1f) + (0.62f * _e906)) - ((0.03f * _e909) * (1f - _e906)));
let _e914 = auS_f((&param_322), (&param_323), (&param_324));
param_325 = 0.1f;
param_326 = 0.02f;
param_327 = _e618;
let _e915 = auS_f((&param_325), (&param_326), (&param_327));
param_328 = 0.02f;
param_329 = 0.1f;
param_330 = _e618;
let _e917 = auS_f((&param_328), (&param_329), (&param_330));
let _e924 = given.uOwn[6i];
phi_6750_ = (_e863 * (1f - _e914));
phi_6749_ = mix(_e865, (mix(vec3<f32>(0.05f, 0.1f, 0.04f), vec3<f32>(0.3f, 0.42f, 0.16f), vec3(((_e902 * _e915) + (0.3f * _e917)))) * (0.7f + (0.6f * clamp(-(_e924), 0f, 1f)))), vec3(_e914));
}
let _e935 = phi_6750_;
let _e937 = phi_6749_;
let _e938 = (*lit_1);
return ((_e937 * _e938) + _e935);
}
fn auAlley_f(p_5: ptr<function, vec2<f32>>, r_4: ptr<function, vec2<f32>>) {
var param_331: f32;
var param_332: f32;
var param_333: vec2<f32>;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: vec3<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: vec3<f32>;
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
var param_356: vec3<f32>;
var phi_6755_: i32;
var phi_6756_: f32;
var phi_3428_: bool;
var phi_3429_: bool;
var phi_6763_: f32;
var phi_6762_: f32;
var phi_6761_: f32;
var phi_6772_: f32;
var phi_6770_: f32;
var phi_6769_: f32;
let _e535 = given.uOwn[3i];
let _e537 = exp2((0.75f * _e535));
let _e540 = given.uOwn[5i];
auL = (-1.75f * _e537);
let _e542 = auL;
auR = -(_e542);
auE = vec2<f32>((0.7f * _e537), (1.35f + (select(0.95f, 2.25f, (_e540 > 0f)) * _e540)));
let _e551 = given.uLoop;
let _e556 = auEve;
auLean = vec2<f32>(((0.62f + (0.06f * sin((6.2831855f * _e551)))) + (0.25f * _e556)), 0.08f);
auB[0i] = vec4<f32>(-2.6f, 3.1f, 0.3f, 0.6f);
auB[1i] = vec4<f32>(-1.9f, 4.6f, 0.3f, 0.66f);
auB[2i] = vec4<f32>(-0.75f, 7.2f, 0.52f, 1.35f);
auB[3i] = vec4<f32>(0.1f, 11.6f, 0.5f, 0.95f);
phi_6755_ = 0i;
loop {
let _e565 = phi_6755_;
if (_e565 < 4i) {
let _e567 = f32(_e565);
let _e572 = given.uPad;
let _e575 = auMany;
let _e580 = auB[_e565];
let _e582 = (_e580.xz * vec2<f32>(_e537, ((1f + (0.35f * _e572)) - (0.35f * _e575))));
auB[_e565][0u] = _e582.x;
auB[_e565][2u] = _e582.y;
let _e590 = given.uTime;
let _e596 = auB[_e565][0u];
auB[_e565][0u] = (_e596 + (0.12f * sin(((_e590 * 0.05f) + (_e567 * 1.7f)))));
let _e600 = given.uOwn[7i];
let _e608 = auB[_e565][3u];
auB[_e565][3u] = (_e608 * (1f - (clamp(-(_e600), 0f, 1f) * (1f - (step(0.5f, _e567) * step(_e567, 2.5f))))));
let _e613 = given.uHits;
param_331 = (1.2f * (_e567 - (3.6f * (1f - _e613))));
let _e619 = auBump_f((&param_331));
let _e622 = auB[_e565][3u];
auB[_e565][3u] = (_e622 * ((0.75f + (0.25f * _e572)) + ((1.3f * _e613) * _e619)));
continue;
} else {
break;
}
continuing {
phi_6755_ = (_e565 + 1i);
}
}
let _e626 = (*r_4)[0u];
auSide = sign(_e626);
let _e628 = auSide;
let _e630 = auL;
let _e631 = auR;
let _e632 = select(_e631, _e630, (_e628 < 0f));
let _e634 = auE[0u];
let _e636 = (*r_4)[0u];
let _e637 = ((_e632 - _e634) / _e636);
let _e639 = (*r_4)[1u];
if (_e639 < 0f) {
let _e642 = auE[1u];
let _e644 = (*r_4)[1u];
phi_6756_ = (-(_e642) / _e644);
} else {
phi_6756_ = 10000f;
}
let _e647 = phi_6756_;
let _e648 = auSide;
let _e652 = given.uOwn[6i];
let _e654 = clamp(-(_e652), 0f, 1f);
let _e660 = (_e632 - ((_e648 * 0.32f) * (1f - (0.999f * clamp((4f * _e654), 0f, 1f)))));
let _e661 = auE[0u];
let _e664 = auE[0u];
let _e666 = ((_e637 * (_e660 - _e661)) / (_e632 - _e664));
let _e668 = auE[1u];
let _e669 = (*r_4)[1u];
let _e671 = (_e668 + (_e669 * _e637));
let _e672 = auE[1u];
let _e673 = (*r_4)[1u];
let _e676 = auAir;
let _e678 = (*p_5)[1u];
let _e684 = auNight;
auBack = ((_e676 * (1f + (0.5f * clamp((_e678 + 0.3f), 0f, 1f)))) * mix(1.25f, 0.7f, _e684));
auZs = 34f;
let _e687 = auSide;
let _e688 = step(_e687, 0f);
let _e689 = ((_e672 + (_e673 * _e666)) > 2.7f);
let _e691 = (_e689 && (_e666 < 34f));
phi_3429_ = _e691;
if !(_e691) {
let _e693 = (_e671 <= 2.7f);
phi_3428_ = _e693;
if _e693 {
phi_3428_ = (_e637 < min(_e647, 34f));
}
let _e697 = phi_3428_;
phi_3429_ = _e697;
}
let _e699 = phi_3429_;
if _e699 {
auWhat = 1i;
phi_6763_ = _e632;
phi_6762_ = _e637;
if _e689 {
phi_6763_ = _e660;
phi_6762_ = _e666;
}
let _e701 = phi_6763_;
let _e703 = phi_6762_;
let _e705 = floor((_e703 * 0.29411763f));
let _e706 = auSide;
let _e710 = (select(4.6f, 8.6f, (_e706 < 0f)) + (5f * _e654));
let _e712 = ((_e705 + 1f) * 3.4f);
let _e713 = auE[1u];
let _e714 = (*r_4)[1u];
let _e716 = (_e713 + (_e714 * _e712));
let _e717 = auE[1u];
let _e718 = (*r_4)[1u];
auP = vec3<f32>(_e701, (_e717 + (_e718 * _e703)), _e703);
let _e722 = auP;
auAt = _e722.zy;
let _e724 = auPx;
let _e726 = auE[0u];
auW = (vec2<f32>((_e703 / max(abs((_e701 - _e726)), 0.2f)), 1f) * (_e724 * _e703));
let _e734 = auW[1u];
let _e737 = auP[1u];
let _e739 = (_e705 + _e710);
param_332 = _e739;
let _e740 = hash11_f((&param_332));
param_333 = vec2<f32>((_e703 * 1.3f), _e710);
let _e743 = noise_f((&param_333));
param_334 = -(_e734);
let _e747 = auW[1u];
param_335 = _e747;
param_336 = ((_e737 - _e710) - (1.6f * mix(_e740, _e743, _e654)));
let _e748 = auS_f((&param_334), (&param_335), (&param_336));
auOver = _e748;
let _e749 = auBack;
let _e750 = auAmb;
param_337 = (_e750 * 0.35f);
param_338 = _e712;
param_339 = _e716;
let _e752 = auFog_f((&param_337), (&param_338), (&param_339));
param_340 = (_e739 + 1f);
let _e755 = hash11_f((&param_340));
let _e758 = auPx;
param_341 = ((_e716 - _e710) - (1.6f * _e755));
param_342 = (_e758 * _e712);
let _e760 = auIn_f((&param_341), (&param_342));
auBack = mix(_e749, _e752, vec3(_e760));
let _e763 = auOver;
auZs = mix(_e703, 1000f, _e763);
let _e765 = auAmb;
let _e766 = auP[1u];
let _e770 = auSun;
let _e774 = given.uCue;
param_343 = (0.2f * ((_e703 - 11f) + (7f * _e774)));
let _e780 = auBump_f((&param_343));
auLit = ((_e765 * (0.75f + (0.06f * _e766))) + ((((_e770 * _e688) * 0.9f) * _e774) * _e780));
phi_6769_ = (_e688 * 0.42f);
} else {
if ((_e671 > 2.7f) && (_e637 < 34f)) {
let _e787 = auE[1u];
if (_e787 < 2.7f) {
let _e789 = auE[1u];
let _e791 = (*r_4)[1u];
phi_6761_ = ((2.7f - _e789) / _e791);
} else {
phi_6761_ = _e637;
}
let _e794 = phi_6761_;
auZs = _e794;
let _e795 = auAmb;
param_344 = (_e795 * 0.08f);
let _e797 = auZs;
param_345 = _e797;
param_346 = 2.7f;
let _e798 = auFog_f((&param_344), (&param_345), (&param_346));
auBack = _e798;
phi_6770_ = _e688;
} else {
if (_e647 < 34f) {
auWhat = 2i;
auZs = _e647;
let _e800 = auE[0u];
let _e801 = (*r_4)[0u];
auP = vec3<f32>((_e800 + (_e801 * _e647)), 0f, _e647);
let _e805 = auP;
auAt = _e805.xz;
let _e807 = auPx;
let _e809 = auE[1u];
auW = (vec2<f32>(1f, (_e647 / _e809)) * (_e807 * _e647));
let _e813 = auAmb;
let _e815 = auP[0u];
let _e816 = auL;
let _e818 = auR;
let _e819 = auP[0u];
param_347 = 0f;
param_348 = 0.9f;
param_349 = min((_e815 - _e816), (_e818 - _e819));
let _e822 = auS_f((&param_347), (&param_348), (&param_349));
let _e826 = auSun;
let _e828 = auP;
let _e830 = auB[2i];
param_350 = (0.32f * length((_e828.xz - _e830.xy)));
let _e835 = auBump_f((&param_350));
auLit = ((_e813 * (0.5f + (0.5f * _e822))) + ((_e826 * 0.07f) * _e835));
let _e838 = auSun;
let _e840 = given.uPhrase;
let _e843 = given.uEnergy;
let _e849 = given.uTravel;
let _e854 = auP[0u];
param_351 = (5.5f * (((_e647 - 5f) - (3f * sin((_e849 * 0.21f)))) - (0.25f * _e854)));
let _e858 = auBump_f((&param_351));
let _e860 = auLit;
auLit = (_e860 + (((_e838 * _e840) * (0.35f + (0.5f * _e843))) * _e858));
let _e862 = auP;
param_352 = length(((_e862.xz - vec2<f32>(-0.75f, 7.15f)) * vec2<f32>(1f, 5.5f)));
let _e867 = auBump_f((&param_352));
let _e871 = auAir;
let _e873 = auSun;
let _e875 = auE[0u];
let _e876 = (*r_4)[0u];
param_353 = (1.3f * ((_e875 + (_e876 * 7.2f)) + 0.2f));
let _e881 = auBump_f((&param_353));
auShine = ((_e871 * 0.5f) + ((_e873 * 0.6f) * _e881));
phi_6772_ = (0.75f * (1f - (0.6f * _e867)));
} else {
let _e884 = auBack;
let _e885 = auAir;
let _e887 = auE[1u];
let _e888 = (*r_4)[1u];
param_354 = ((_e887 + (_e888 * 34f)) - 4.6f);
param_355 = 0.06f;
let _e892 = auIn_f((&param_354), (&param_355));
auBack = mix(_e884, (_e885 * 0.42f), vec3(_e892));
phi_6772_ = _e688;
}
let _e896 = phi_6772_;
phi_6770_ = _e896;
}
let _e898 = phi_6770_;
phi_6769_ = _e898;
}
let _e900 = phi_6769_;
let _e901 = auWhat;
if (_e901 > 0i) {
let _e903 = auSun;
let _e905 = auP;
param_356 = _e905;
let _e906 = auPool_f((&param_356));
let _e908 = auLit;
auLit = (_e908 + ((_e903 * _e900) * _e906));
}
return;
}
fn auHigh_f(P_1: ptr<function, vec3<f32>>) -> f32 {
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var phi_6773_: f32;
let _e520 = (*P_1)[2u];
let _e523 = (*P_1)[2u];
let _e526 = auMany;
param_357 = 1f;
param_358 = 0.7f;
param_359 = (abs((_e523 - 8.75f)) / (1f + (2.2f * clamp(-(_e526), 0f, 1f))));
let _e532 = auS_f((&param_357), (&param_358), (&param_359));
param_360 = 11.5f;
param_361 = 16f;
let _e535 = (*P_1)[2u];
param_362 = _e535;
let _e536 = auS_f((&param_360), (&param_361), (&param_362));
let _e539 = auR;
let _e541 = (*P_1)[0u];
let _e544 = (*P_1)[1u];
let _e547 = auLean[0u];
param_363 = -0.06f;
param_364 = 0.2f;
param_365 = ((_e539 - _e541) - (((((9.6f - (0.2f * _e520)) - (4.95f * _e532)) - (3.6f * _e536)) - _e544) * _e547));
let _e550 = auS_f((&param_363), (&param_364), (&param_365));
let _e553 = given.uOwn[7i];
phi_6773_ = _e550;
if (_e553 < 0f) {
let _e555 = (*P_1)[0u];
let _e556 = auLean[0u];
let _e557 = (*P_1)[1u];
param_366 = (_e555 - (_e556 * _e557));
let _e560 = auComb_f((&param_366));
param_367 = 16f;
param_368 = 9f;
let _e561 = (*P_1)[2u];
param_369 = _e561;
let _e562 = auS_f((&param_367), (&param_368), (&param_369));
phi_6773_ = mix(_e550, (_e560 * _e562), clamp(-(_e553), 0f, 1f));
}
let _e568 = phi_6773_;
return _e568;
}
fn auStair_f(r_5: ptr<function, vec2<f32>>) {
var param_370: vec3<f32>;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: vec2<f32>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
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
var phi_6774_: f32;
var phi_6775_: f32;
var phi_3998_: bool;
var phi_4064_: bool;
var phi_6785_: f32;
var phi_6838_: f32;
var phi_6807_: bool;
var phi_6797_: f32;
var phi_6787_: f32;
var phi_6835_: f32;
var phi_6821_: f32;
var phi_6804_: bool;
var phi_6795_: f32;
var phi_6784_: f32;
var phi_6834_: f32;
var phi_6819_: f32;
var phi_6803_: bool;
var phi_6793_: f32;
var phi_6780_: f32;
var phi_6830_: f32;
var phi_6818_: f32;
var phi_6801_: bool;
var phi_6792_: f32;
var phi_6779_: f32;
var phi_6829_: f32;
var phi_6817_: f32;
var phi_6800_: bool;
var phi_6791_: f32;
var phi_6778_: f32;
var phi_6828_: f32;
var phi_6814_: f32;
var phi_6798_: bool;
var phi_6788_: f32;
var phi_6777_: f32;
var phi_6841_: f32;
var phi_6842_: f32;
var phi_6808_: f32;
var phi_6811_: vec2<f32>;
let _e535 = given.uOwn[3i];
let _e537 = exp2((0.7f * _e535));
let _e540 = given.uOwn[5i];
auL = (-3f * _e537);
auR = (2.2f * _e537);
let _e543 = (0.8f * _e537);
auE = vec2<f32>(_e543, (3.1f + (select(1f, 1.6f, (_e540 > 0f)) * _e540)));
let _e550 = given.uLoop;
let _e556 = given.uPad;
auLean = vec2<f32>(((_e543 + (0.05f * sin((6.2831855f * _e550)))) - (0.06f * _e556)), 0f);
let _e560 = auMist;
auMist = (_e560 * 1.2f);
auBase = -1.02f;
auB[3i] = vec4<f32>(0f, 99f, 0f, 0f);
auB[1i] = vec4<f32>(0f, 99f, 0f, 0f);
auB[0i] = vec4<f32>(0f, 99f, 0f, 0f);
let _e566 = given.uHits;
let _e571 = auNight;
auB[2i] = vec4<f32>(-0.95f, 9.05f, 0.6f, (((0.12f + (0.6f * _e566)) + (0.2f * _e556)) * (1f - (0.4f * _e571))));
let _e578 = (*r_5)[1u];
let _e579 = (_e578 < 0f);
if _e579 {
let _e581 = auE[1u];
phi_6774_ = (-(_e581) / _e578);
} else {
phi_6774_ = 10000f;
}
let _e585 = phi_6774_;
let _e586 = (_e578 + 0.53125f);
if (_e586 < -0.001f) {
let _e589 = auE[1u];
phi_6775_ = floor(((((1.8062501f - _e589) / _e586) - 3.4f) * 3.125f));
} else {
phi_6775_ = 99f;
}
let _e596 = phi_6775_;
if (_e585 < 3.4f) {
phi_6828_ = (3.4f - _e585);
phi_6814_ = -1f;
phi_6798_ = false;
phi_6788_ = 0f;
phi_6777_ = _e585;
} else {
if ((_e596 >= 0f) && (_e596 < 9f)) {
let _e604 = ((-1f - _e596) * 0.17f);
let _e606 = auE[1u];
let _e608 = ((_e604 - _e606) / _e578);
phi_6829_ = ((3.4f + ((_e596 + 1f) * 0.32f)) - _e608);
phi_6817_ = _e596;
phi_6800_ = false;
phi_6791_ = _e604;
phi_6778_ = _e608;
} else {
phi_3998_ = _e579;
if _e579 {
let _e613 = auE[1u];
phi_3998_ = (((-1.53f - _e613) / _e578) < 7.6f);
}
let _e618 = phi_3998_;
if _e618 {
let _e620 = auE[1u];
phi_6830_ = 9f;
phi_6818_ = 9f;
phi_6801_ = false;
phi_6792_ = -1.53f;
phi_6779_ = ((-1.53f - _e620) / _e578);
} else {
phi_6834_ = 9f;
phi_6819_ = -1f;
phi_6803_ = false;
phi_6793_ = 0f;
phi_6780_ = 60f;
if (_e578 < 0.53025f) {
let _e625 = auE[1u];
let _e634 = max(floor(((((_e625 + 5.3975f) / (0.53125f - _e578)) - 7.6f) * 3.125f)), -1f);
let _e635 = (_e634 + 1f);
let _e637 = (7.6f + (_e635 * 0.32f));
let _e638 = auE[1u];
let _e640 = (_e638 + (_e578 * _e637));
let _e641 = (_e635 * 0.17f);
let _e642 = (-1.53f + _e641);
if (_e634 >= 27f) {
phi_4064_ = _e579;
if _e579 {
let _e645 = auE[1u];
phi_4064_ = (_e645 > 3.23f);
}
let _e648 = phi_4064_;
phi_6785_ = 60f;
if _e648 {
let _e649 = auE[1u];
phi_6785_ = ((3.23f - _e649) / _e578);
}
let _e653 = phi_6785_;
phi_6835_ = 9f;
phi_6821_ = 38f;
phi_6804_ = false;
phi_6795_ = 3.23f;
phi_6784_ = _e653;
} else {
if ((_e640 < _e642) && _e579) {
let _e656 = auE[1u];
let _e658 = ((_e642 - _e656) / _e578);
phi_6838_ = (_e658 - (7.6f + (_e634 * 0.32f)));
phi_6807_ = false;
phi_6797_ = _e642;
phi_6787_ = _e658;
} else {
phi_6838_ = ((_e641 + -1.36f) - _e640);
phi_6807_ = true;
phi_6797_ = _e640;
phi_6787_ = _e637;
}
let _e665 = phi_6838_;
let _e667 = phi_6807_;
let _e669 = phi_6797_;
let _e671 = phi_6787_;
phi_6835_ = _e665;
phi_6821_ = (10f + _e634);
phi_6804_ = _e667;
phi_6795_ = _e669;
phi_6784_ = _e671;
}
let _e673 = phi_6835_;
let _e675 = phi_6821_;
let _e677 = phi_6804_;
let _e679 = phi_6795_;
let _e681 = phi_6784_;
phi_6834_ = _e673;
phi_6819_ = _e675;
phi_6803_ = _e677;
phi_6793_ = _e679;
phi_6780_ = _e681;
}
let _e683 = phi_6834_;
let _e685 = phi_6819_;
let _e687 = phi_6803_;
let _e689 = phi_6793_;
let _e691 = phi_6780_;
phi_6830_ = _e683;
phi_6818_ = _e685;
phi_6801_ = _e687;
phi_6792_ = _e689;
phi_6779_ = _e691;
}
let _e693 = phi_6830_;
let _e695 = phi_6818_;
let _e697 = phi_6801_;
let _e699 = phi_6792_;
let _e701 = phi_6779_;
phi_6829_ = _e693;
phi_6817_ = _e695;
phi_6800_ = _e697;
phi_6791_ = _e699;
phi_6778_ = _e701;
}
let _e703 = phi_6829_;
let _e705 = phi_6817_;
let _e707 = phi_6800_;
let _e709 = phi_6791_;
let _e711 = phi_6778_;
phi_6828_ = _e703;
phi_6814_ = _e705;
phi_6798_ = _e707;
phi_6788_ = _e709;
phi_6777_ = _e711;
}
let _e713 = phi_6828_;
let _e715 = phi_6814_;
let _e717 = phi_6798_;
let _e719 = phi_6788_;
let _e721 = phi_6777_;
let _e723 = (*r_5)[0u];
auSide = sign(_e723);
let _e725 = auSide;
let _e727 = auL;
let _e728 = auR;
let _e729 = select(_e728, _e727, (_e725 < 0f));
let _e731 = auE[0u];
let _e733 = (*r_5)[0u];
let _e734 = ((_e729 - _e731) / _e733);
auZs = min(_e721, _e734);
let _e736 = auE[0u];
let _e737 = (*r_5)[0u];
let _e738 = auZs;
let _e742 = auE[1u];
let _e743 = (*r_5)[1u];
let _e744 = auZs;
let _e747 = auZs;
auP = vec3<f32>((_e736 + (_e737 * _e738)), (_e742 + (_e743 * _e744)), _e747);
let _e749 = auAir;
let _e750 = auNight;
auBack = (_e749 * mix(2.2f, 0.7f, _e750));
let _e753 = auPx;
let _e754 = auZs;
let _e755 = (_e753 * _e754);
let _e756 = auP;
param_370 = _e756;
let _e757 = auHigh_f((&param_370));
if ((_e734 < _e721) && (_e734 < 40f)) {
auWhat = 1i;
let _e762 = floor((_e734 * 0.29411763f));
let _e764 = ((_e762 + 0.5f) * 3.4f);
let _e766 = auP[1u];
if (_e764 < 3.4f) {
phi_6842_ = 0f;
} else {
if (_e764 < 7.6f) {
phi_6841_ = -1.224f;
} else {
let _e770 = ((_e764 - 7.6f) * 0.53125f);
phi_6841_ = (_e770 + -1.23f);
}
let _e774 = phi_6841_;
phi_6842_ = _e774;
}
let _e776 = phi_6842_;
auAt = vec2<f32>(_e734, (_e766 - _e776));
let _e779 = auE[0u];
auW = (vec2<f32>((_e734 / max(abs((_e729 - _e779)), 0.2f)), 1f) * _e755);
let _e786 = auAmb;
param_371 = -1.5f;
param_372 = 4f;
let _e787 = auP[1u];
param_373 = _e787;
let _e788 = auS_f((&param_371), (&param_372), (&param_373));
let _e791 = auSun;
let _e794 = auSide;
auLit = ((_e786 * mix(0.22f, 1.5f, _e788)) + (((_e791 * _e757) * 0.34f) * step(_e794, 0f)));
let _e798 = auSun;
param_374 = 5f;
param_375 = 15f;
param_376 = _e734;
let _e799 = auS_f((&param_374), (&param_375), (&param_376));
let _e802 = given.uCue;
let _e805 = auP;
param_377 = (0.5f * length((_e805.yz - vec2<f32>(0.2f, 8.75f))));
let _e810 = auBump_f((&param_377));
let _e814 = auLit;
auLit = (_e814 + (_e798 * ((0.08f * _e799) + ((0.07f + (0.4f * _e802)) * _e810))));
let _e817 = auP[1u];
let _e818 = auSide;
let _e824 = auSide;
param_378 = vec2<f32>(_e762, _e824);
let _e826 = hash21_f((&param_378));
param_379 = -(_e755);
param_380 = _e755;
param_381 = (((_e817 - select(7.2f, 8.8f, (_e818 < 0f))) + (0.14f * _e734)) - (1.6f * _e826));
let _e829 = auS_f((&param_379), (&param_380), (&param_381));
auOver = _e829;
} else {
if (_e721 < 59f) {
auWhat = 2i;
auP[1u] = _e719;
if _e717 {
phi_6808_ = _e755;
} else {
let _e833 = auE[1u];
phi_6808_ = ((_e755 * _e721) / max(abs((_e833 - _e719)), 0.3f));
}
let _e839 = phi_6808_;
param_382 = -2f;
param_383 = 3.4f;
param_384 = _e719;
let _e840 = auS_f((&param_382), (&param_383), (&param_384));
if _e717 {
let _e841 = auP;
phi_6811_ = (_e841.xy * vec2<f32>(1f, 1.4f));
} else {
let _e844 = auP;
phi_6811_ = _e844.xz;
}
let _e847 = phi_6811_;
auAt = (_e847 + vec2<f32>((_e715 * 0.31f), 0f));
auW = vec2<f32>(_e755, _e839);
let _e852 = auAmb;
let _e858 = auP[0u];
let _e859 = auL;
let _e861 = auR;
let _e862 = auP[0u];
param_385 = 0f;
param_386 = 0.7f;
param_387 = min((_e858 - _e859), (_e861 - _e862));
let _e865 = auS_f((&param_385), (&param_386), (&param_387));
auLit = (((_e852 * mix(0.2f, 1.7f, _e840)) * select(1f, 0.4f, _e717)) * (0.45f + (0.55f * _e865)));
let _e869 = auSun;
let _e875 = auP;
param_388 = (0.6f * length((_e875.xz - vec2<f32>(-0.5f, 8.75f))));
let _e880 = auBump_f((&param_388));
let _e884 = auLit;
auLit = (_e884 + (_e869 * (((_e757 * select(1.15f, 0.4f, _e717)) * (1f + (0.4f * _e556))) + (0.05f * _e880))));
let _e886 = select(0.045f, 0.028f, _e717);
param_389 = clamp((_e715 * 0.02631579f), 0f, 1f);
let _e889 = band_f((&param_389));
param_390 = (_e886 + _e839);
param_391 = (_e886 - (_e839 * 0.3f));
param_392 = _e713;
let _e893 = auS_f((&param_390), (&param_391), (&param_392));
let _e894 = auAmb;
let _e896 = auSun;
let _e900 = given.uEnergy;
let _e906 = given.uPhrase;
let _e912 = given.uTravel;
param_393 = (0.25f * ((_e715 - 19f) - (19f * sin((_e912 * 0.19f)))));
let _e918 = auBump_f((&param_393));
param_394 = (0.28f * (_e715 - (34f * (1f - _e566))));
let _e926 = auBump_f((&param_394));
let _e932 = auLit;
auLit = (_e932 + (((_e894 * 2.6f) + (_e896 * ((((0.03f + (0.12f * _e840)) + (((0.25f * _e900) * _e889) * _e889)) + ((_e906 * (0.5f + (0.9f * _e900))) * _e918)) + ((1.3f * _e566) * _e926)))) * _e893));
let _e934 = auSun;
let _e936 = given.uCue;
param_395 = (0.3f * ((_e721 - 4f) - (9f * _e936)));
let _e943 = auBump_f((&param_395));
let _e945 = auLit;
auLit = (_e945 + (((_e934 * _e936) * 0.6f) * _e943));
let _e947 = auP;
param_396 = length(((_e947.xz - vec2<f32>(-1.15f, 8.75f)) * vec2<f32>(2.2f, 8f)));
let _e952 = auBump_f((&param_396));
let _e955 = auLit;
auLit = (_e955 * (1f - (0.65f * _e952)));
let _e957 = auAir;
auShine = (_e957 * select(0.6f, 0.1f, _e717));
}
}
return;
}
fn auSet_f() {
let _e507 = given.uOwn[0i];
auNight = clamp(-(_e507), 0f, 1f);
auEve = clamp(_e507, 0f, 1f);
let _e513 = given.uOwn[1i];
auSnow = clamp(-(_e513), 0f, 1f);
auWet = clamp(_e513, 0f, 1f);
let _e519 = given.uOwn[2i];
auLime = clamp(-(_e519), 0f, 1f);
auBrick = clamp(_e519, 0f, 1f);
let _e525 = given.uOwn[4i];
auMany = _e525;
let _e527 = given.uPad;
let _e529 = given.uEnergy;
let _e532 = (_e527 * (0.4f + (0.8f * _e529)));
let _e533 = auWet;
let _e534 = auSnow;
let _e535 = max(_e533, _e534);
let _e537 = given.uTone;
let _e543 = auEve;
auSun = mix(vec3<f32>(1f, (0.86f + (0.05f * _e537)), (0.62f + (0.12f * _e537))), vec3<f32>(1.25f, 0.52f, 0.2f), vec3(_e543));
let _e546 = auSun;
let _e547 = auNight;
let _e553 = auWet;
auSun = ((mix(_e546, vec3<f32>(0.36f, 0.52f, 0.9f), vec3(_e547)) * (2.3f + (1.2f * _e532))) * (1f - (0.5f * _e553)));
let _e557 = auEve;
auAir = mix(vec3<f32>(0.86f, 0.78f, 0.64f), vec3<f32>(0.95f, 0.47f, 0.36f), vec3(_e557));
let _e560 = auBrick;
let _e563 = auAir;
auAir = (_e563 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1f, 0.86f, 0.72f), vec3(_e560)));
let _e565 = auAir;
let _e566 = auWet;
auAir = mix(_e565, mix(vec3<f32>(0.68f, 0.7f, 0.73f), vec3<f32>(0.4f, 0.46f, 0.52f), vec3(_e566)), vec3((0.75f * _e535)));
let _e572 = auAir;
let _e573 = auNight;
let _e579 = given.uMic;
auAir = (mix(_e572, vec3<f32>(0.05f, 0.085f, 0.16f), vec3(_e573)) * ((0.8f + (0.25f * _e532)) + (0.15f * _e579)));
let _e583 = auEve;
auAmb = mix(vec3<f32>(0.078f, 0.086f, 0.1f), vec3<f32>(0.1f, 0.07f, 0.11f), vec3(_e583));
let _e586 = auAmb;
let _e587 = auNight;
let _e591 = given.uSpace;
let _e594 = auSnow;
let _e597 = auLime;
auAmb = (mix(_e586, vec3<f32>(0.02f, 0.032f, 0.06f), vec3(_e587)) * (((0.9f + (0.3f * _e591)) + (0.5f * _e594)) + (0.3f * _e597)));
let _e602 = given.uDrone;
let _e606 = given.uLow;
auMist = ((0.034f * ((0.8f + (0.7f * _e602)) + (0.3f * _e606))) * (1f + (0.5f * _e535)));
return;
}
fn auDraw_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var r_6: vec2<f32>;
var rw: vec2<f32>;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: vec2<f32>;
var param_401: vec2<f32>;
var param_402: vec2<f32>;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: vec2<f32>;
var param_407: vec3<f32>;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: vec2<f32>;
var param_412: vec3<f32>;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: vec2<f32>;
var param_417: vec2<f32>;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: vec2<f32>;
var param_422: vec3<f32>;
var param_423: vec2<f32>;
var param_424: vec3<f32>;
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
var param_437: vec3<f32>;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var w_4: vec4<f32>;
var h_3: vec4<f32>;
var param_441: vec3<f32>;
var param_442: vec2<f32>;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: vec3<f32>;
var param_448: vec3<f32>;
var param_449: vec2<f32>;
var param_450: f32;
var param_451: f32;
var param_452: vec3<f32>;
var param_453: i32;
var param_454: vec2<f32>;
var param_455: vec3<f32>;
var param_456: vec2<f32>;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: vec3<f32>;
var param_462: vec3<f32>;
var param_463: vec2<f32>;
var param_464: f32;
var param_465: f32;
var param_466: vec3<f32>;
var param_467: i32;
var param_468: vec2<f32>;
var q_13: vec2<f32>;
var param_469: f32;
var param_470: f32;
var param_471: vec2<f32>;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: f32;
var param_476: f32;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: f32;
var param_484: f32;
var param_485: f32;
var param_486: vec2<f32>;
var param_487: f32;
var param_488: f32;
var param_489: vec3<f32>;
var param_490: vec3<f32>;
var param_491: f32;
var param_492: vec2<f32>;
var param_493: vec2<f32>;
var param_494: f32;
var param_495: f32;
var param_496: f32;
var param_497: f32;
var param_498: f32;
var param_499: vec3<f32>;
var param_500: vec3<f32>;
var param_501: f32;
var param_502: vec3<f32>;
var param_503: vec2<f32>;
var param_504: f32;
var param_505: f32;
var param_506: f32;
var param_507: f32;
var param_508: vec3<f32>;
var param_509: vec3<f32>;
var param_510: vec2<f32>;
var param_511: f32;
var param_512: f32;
var param_513: vec3<f32>;
var param_514: i32;
var param_515: vec2<f32>;
var param_516: vec3<f32>;
var param_517: vec2<f32>;
var param_518: f32;
var param_519: f32;
var param_520: f32;
var param_521: f32;
var param_522: vec3<f32>;
var param_523: vec3<f32>;
var param_524: i32;
var param_525: vec2<f32>;
var param_526: f32;
var param_527: f32;
var param_528: f32;
var param_529: vec3<f32>;
var param_530: f32;
var param_531: f32;
var param_532: f32;
var param_533: f32;
var k_5: vec2<f32>;
var s_2: vec2<f32>;
var param_534: vec2<f32>;
var param_535: vec2<f32>;
var param_536: vec2<f32>;
var param_537: vec2<f32>;
var param_538: f32;
var param_539: f32;
var param_540: f32;
var param_541: f32;
var param_542: f32;
var param_543: f32;
var param_544: f32;
var param_545: f32;
var param_546: f32;
var param_547: f32;
var param_548: f32;
var param_549: f32;
var param_550: f32;
var param_551: f32;
var param_552: f32;
var param_553: f32;
var param_554: vec2<f32>;
var param_555: f32;
var param_556: f32;
var param_557: f32;
var param_558: f32;
var param_559: f32;
var param_560: f32;
var param_561: f32;
var param_562: f32;
var param_563: f32;
var hk: vec2<f32>;
var param_564: vec2<f32>;
var param_565: vec2<f32>;
var param_566: f32;
var param_567: f32;
var param_568: f32;
var param_569: f32;
var param_570: f32;
var param_571: f32;
var param_572: f32;
var param_573: f32;
var param_574: f32;
var param_575: f32;
var param_576: f32;
var param_577: f32;
var param_578: f32;
var param_579: f32;
var param_580: f32;
var phi_6845_: vec2<f32>;
var phi_6846_: vec3<f32>;
var phi_6849_: vec3<f32>;
var phi_6847_: vec3<f32>;
var phi_6848_: vec3<f32>;
var phi_6850_: vec3<f32>;
var phi_6851_: vec3<f32>;
var phi_6852_: vec3<f32>;
var phi_6854_: vec3<f32>;
var phi_6853_: vec3<f32>;
var phi_5396_: bool;
var phi_5403_: bool;
var phi_5410_: bool;
var phi_6866_: vec3<f32>;
var phi_5482_: bool;
var phi_5488_: bool;
var phi_6867_: f32;
var phi_6870_: vec3<f32>;
var phi_6872_: vec3<f32>;
var phi_5674_: bool;
var phi_6873_: f32;
var phi_6876_: vec3<f32>;
auSet_f();
let _e699 = given.uVar;
let _e700 = (_e699 > 0.5f);
let _e701 = select(1.15f, 0.98f, _e700);
let _e702 = (*p_6);
if _e700 {
let _e705 = given.uOwn[5i];
phi_6845_ = vec2<f32>(0.16f, (0.33f + (0.06f * _e705)));
} else {
let _e711 = given.uOwn[5i];
phi_6845_ = vec2<f32>(0.2f, (-0.12f + (select(0.14f, 0.26f, (_e711 > 0f)) * _e711)));
}
let _e718 = phi_6845_;
let _e721 = ((_e702 - _e718) / vec2(_e701));
let _e725 = (_e721 + (step(abs(_e721), vec2<f32>(0.0001f, 0.0001f)) * 0.0002f));
r_6 = _e725;
let _e728 = given.uRes[1u];
auPx = (0.75f / (_e728 * _e701));
auWhat = 0i;
auOver = 0f;
auBase = 0f;
auShine = vec3<f32>(0f, 0f, 0f);
auLit = vec3<f32>(0f, 0f, 0f);
auP = vec3<f32>(0f, 0f, 0f);
auW = vec2<f32>(0f, 0f);
auAt = vec2<f32>(0f, 0f);
rw = _e725;
let _e733 = given.uOwn[6i];
let _e734 = (_e733 < 0f);
if _e734 {
let _e738 = r_6[1u];
let _e743 = r_6[1u];
param_397 = -0.3f;
param_398 = 0.25f;
let _e748 = r_6[1u];
param_399 = _e748;
let _e749 = auS_f((&param_397), (&param_398), (&param_399));
let _e751 = r_6[1u];
let _e754 = r_6[0u];
let _e762 = rw[0u];
rw[0u] = (_e762 + (clamp(-(_e733), 0f, 1f) * ((((0.07f * sin(((_e738 * 5.5f) + 0.8f))) + (0.025f * sin((_e743 * 14f)))) * _e749) + (0.012f * sin(((_e751 * 31f) + (_e754 * 9f)))))));
}
if _e700 {
let _e764 = rw;
param_400 = _e764;
auStair_f((&param_400));
} else {
let _e765 = (*p_6);
param_401 = _e765;
let _e766 = rw;
param_402 = _e766;
auAlley_f((&param_401), (&param_402));
}
let _e767 = auBack;
let _e768 = auWhat;
phi_6846_ = _e767;
if (_e768 == 1i) {
let _e771 = auAt[0u];
param_403 = _e771;
let _e773 = auAt[1u];
param_404 = _e773;
let _e774 = auSide;
param_405 = _e774;
let _e775 = auW;
param_406 = _e775;
let _e776 = auLit;
param_407 = _e776;
let _e777 = auFront_f((&param_403), (&param_404), (&param_405), (&param_406), (&param_407));
phi_6846_ = _e777;
}
let _e779 = phi_6846_;
let _e780 = auWhat;
phi_6849_ = _e779;
if (_e734 && (_e780 == 1i)) {
let _e784 = auAt[0u];
param_408 = _e784;
let _e786 = auAt[1u];
param_409 = _e786;
let _e787 = auSide;
param_410 = _e787;
let _e788 = auW;
param_411 = _e788;
let _e789 = auLit;
param_412 = _e789;
let _e790 = auCliff_f((&param_408), (&param_409), (&param_410), (&param_411), (&param_412));
param_413 = 0f;
param_414 = 0.3f;
param_415 = clamp(-(_e733), 0f, 1f);
let _e793 = auS_f((&param_413), (&param_414), (&param_415));
phi_6849_ = mix(_e779, _e790, vec3(_e793));
}
let _e797 = phi_6849_;
let _e798 = auWhat;
phi_6848_ = _e797;
if (_e798 == 2i) {
let _e800 = auAt;
param_416 = _e800;
let _e801 = auW;
param_417 = _e801;
let _e802 = auStone_f((&param_416), (&param_417));
let _e803 = auLit;
let _e804 = (_e802 * _e803);
phi_6847_ = _e804;
if (_e734 && !(_e700)) {
let _e808 = auAt[0u];
let _e811 = auAt[1u];
param_418 = (_e808 * 0.4f);
param_419 = (40f + (_e811 * 0.15f));
param_420 = 0f;
param_421 = vec2<f32>(0.1f, 0.1f);
let _e814 = auLit;
param_422 = _e814;
let _e815 = auCliff_f((&param_418), (&param_419), (&param_420), (&param_421), (&param_422));
let _e816 = auAt;
param_423 = (_e816 * 9f);
let _e818 = noise_f((&param_423));
phi_6847_ = mix(_e804, (_e815 * (0.8f + (0.4f * _e818))), vec3(clamp(-(_e733), 0f, 1f)));
}
let _e827 = phi_6847_;
let _e828 = auShine;
let _e829 = auWet;
let _e831 = auE[1u];
let _e833 = auP[1u];
let _e835 = auE[1u];
let _e836 = auP[1u];
let _e839 = auP[2u];
phi_6848_ = mix(_e827, _e828, vec3((_e829 * (0.12f + (0.75f * pow((1f - clamp(((_e831 - _e833) / length(vec2<f32>((_e835 - _e836), _e839))), 0f, 1f)), 3f))))));
}
let _e852 = phi_6848_;
let _e853 = auWhat;
phi_6850_ = _e852;
if (_e853 > 0i) {
param_424 = _e852;
let _e856 = auP[2u];
param_425 = _e856;
let _e858 = auP[1u];
param_426 = _e858;
let _e859 = auFog_f((&param_424), (&param_425), (&param_426));
let _e860 = auBack;
let _e861 = auOver;
phi_6850_ = mix(_e859, _e860, vec3(_e861));
}
let _e865 = phi_6850_;
phi_6851_ = _e865;
if _e700 {
let _e866 = auAir;
let _e869 = given.uTexture;
let _e872 = auP[1u];
param_427 = (0.9f * (_e872 - -1.53f));
let _e875 = auBump_f((&param_427));
param_428 = 4f;
param_429 = 7f;
let _e877 = auZs;
param_430 = _e877;
let _e878 = auS_f((&param_428), (&param_429), (&param_430));
phi_6851_ = mix(_e865, (_e866 * 0.5f), vec3((((_e869 * 0.3f) * _e875) * _e878)));
}
let _e883 = phi_6851_;
phi_6852_ = _e883;
if _e700 {
param_431 = 3f;
param_432 = 9f;
let _e884 = auZs;
param_433 = _e884;
let _e885 = auS_f((&param_431), (&param_432), (&param_433));
let _e888 = auBack;
param_434 = 9f;
param_435 = 19f;
let _e889 = auZs;
param_436 = _e889;
let _e890 = auS_f((&param_434), (&param_435), (&param_436));
let _e892 = auNight;
phi_6852_ = mix((_e883 * mix(0.42f, 1f, _e885)), _e888, vec3(((_e890 * 0.75f) * (1f - (0.6f * _e892)))));
}
let _e899 = phi_6852_;
let _e902 = given.uOwn[7i];
phi_6853_ = _e899;
if (_e902 < 0f) {
let _e904 = select(5f, 6.6f, _e700);
let _e906 = auE[1u];
let _e909 = r_6[1u];
let _e911 = ((_e904 - _e906) / max(_e909, 0.001f));
let _e913 = auE[0u];
let _e915 = r_6[0u];
let _e918 = auZs;
phi_6854_ = _e899;
if (_e911 < min(_e918, 22f)) {
let _e921 = auAmb;
param_437 = (_e921 * 0.3f);
param_438 = _e911;
param_439 = _e904;
let _e923 = auFog_f((&param_437), (&param_438), (&param_439));
let _e924 = auBack;
let _e926 = auSun;
let _e930 = auLean[0u];
param_440 = ((_e913 + (_e915 * _e911)) - (_e930 * _e904));
let _e933 = auComb_f((&param_440));
phi_6854_ = mix(_e899, mix(_e923, ((_e924 * 1.2f) + (_e926 * 0.3f)), vec3((_e933 * (0.55f + (0.45f * sin((_e911 * 9f))))))), vec3(clamp(-(_e902), 0f, 1f)));
}
let _e946 = phi_6854_;
phi_6853_ = _e946;
}
let _e948 = phi_6853_;
let _e949 = vec4(_e700);
w_4 = select(vec4<f32>(15f, 9.4f, 5.9f, 3.9f), vec4<f32>(14f, 11f, 9.4f, 6.6f), _e949);
h_3 = select(vec4<f32>(4.9f, 4.6f, 4.3f, 3.9f), vec4<f32>(5.35f, 4.65f, 4.35f, 4.1f), _e949);
let _e952 = select(0.9f, 0.6f, _e700);
let _e954 = select(vec3<f32>(0.21f, 0.7f, 3.5f), vec3<f32>(0f, 0f, 0f), vec3(_e700));
param_441 = _e948;
param_442 = _e725;
let _e957 = w_4[0u];
param_443 = _e957;
let _e959 = h_3[0u];
param_444 = _e959;
param_445 = _e952;
param_446 = 11f;
param_447 = (_e954 * 1.1f);
auCard_f((&param_441), (&param_442), (&param_443), (&param_444), (&param_445), (&param_446), (&param_447));
let _e960 = param_441;
param_448 = _e960;
param_449 = _e725;
param_450 = select(12.6f, 13.2f, _e700);
param_451 = 1f;
auSpan_f((&param_448), (&param_449), (&param_450), (&param_451));
let _e962 = param_448;
param_452 = _e962;
param_453 = 3i;
param_454 = _e725;
auBlade_f((&param_452), (&param_453), (&param_454));
let _e963 = param_452;
param_455 = _e963;
param_456 = _e725;
let _e965 = w_4[1u];
param_457 = _e965;
let _e967 = h_3[1u];
param_458 = _e967;
param_459 = _e952;
param_460 = 2f;
param_461 = _e954;
auCard_f((&param_455), (&param_456), (&param_457), (&param_458), (&param_459), (&param_460), (&param_461));
let _e968 = param_455;
param_462 = _e968;
param_463 = _e725;
param_464 = select(8.6f, 9.9f, _e700);
param_465 = 2f;
auSpan_f((&param_462), (&param_463), (&param_464), (&param_465));
let _e970 = param_462;
param_466 = _e970;
param_467 = 2i;
param_468 = _e725;
auBlade_f((&param_466), (&param_467), (&param_468));
let _e971 = param_466;
let _e972 = select(7f, 8.75f, _e700);
let _e973 = auPx;
let _e974 = (_e973 * _e972);
let _e975 = auE;
q_13 = ((_e975 + (_e725 * _e972)) - select(vec2<f32>(-0.75f, 0f), vec2<f32>(-0.85f, -0.85f), vec2(_e700)));
param_469 = _e972;
let _e982 = q_13[1u];
param_470 = _e982;
let _e983 = auHaze_f((&param_469), (&param_470));
auVeil = _e983;
phi_5396_ = _e700;
if _e700 {
let _e984 = auZs;
phi_5396_ = (_e972 < (_e984 + 0.3f));
}
let _e988 = phi_5396_;
phi_5403_ = _e988;
if _e988 {
let _e990 = q_13[0u];
phi_5403_ = (abs(_e990) < 0.7f);
}
let _e994 = phi_5403_;
phi_5410_ = _e994;
if _e994 {
let _e995 = q_13[1u];
phi_5410_ = (abs(_e995) < 0.8f);
}
let _e999 = phi_5410_;
phi_6866_ = _e971;
if _e999 {
let _e1000 = q_13;
let _e1001 = (_e1000 * vec2<f32>(0.7692308f, 0.7692308f));
q_13 = _e1001;
param_471 = _e1001;
let _e1002 = auCat_f((&param_471));
let _e1003 = auSun;
param_472 = -0.02f;
param_473 = 0f;
param_474 = _e1002;
let _e1005 = auS_f((&param_472), (&param_473), (&param_474));
param_475 = 0.03f;
param_476 = 0.08f;
let _e1008 = q_13[0u];
param_477 = _e1008;
let _e1009 = auS_f((&param_475), (&param_476), (&param_477));
param_478 = 0.08f;
param_479 = 0.14f;
let _e1011 = q_13[1u];
param_480 = _e1011;
let _e1012 = auS_f((&param_478), (&param_479), (&param_480));
param_481 = 0.44f;
param_482 = 0.36f;
let _e1014 = q_13[1u];
param_483 = _e1014;
let _e1015 = auS_f((&param_481), (&param_482), (&param_483));
param_484 = _e1002;
param_485 = _e974;
let _e1018 = auIn_f((&param_484), (&param_485));
phi_6866_ = mix(_e971, (vec3<f32>(0.012f, 0.012f, 0.012f) + (((((_e1003 * 0.2f) * _e1005) * _e1009) * _e1012) * _e1015)), vec3((_e1018 * (1f - (0.999f * clamp((4f * clamp(-(_e733), 0f, 1f)), 0f, 1f))))));
}
let _e1029 = phi_6866_;
let _e1031 = auZs;
let _e1033 = (!(_e700) && (_e972 < _e1031));
phi_5482_ = _e1033;
if _e1033 {
let _e1035 = q_13[0u];
phi_5482_ = (abs((_e1035 - 0.4f)) < 1.3f);
}
let _e1040 = phi_5482_;
phi_5488_ = _e1040;
if _e1040 {
let _e1041 = q_13[1u];
phi_5488_ = (_e1041 < 1.1f);
}
let _e1044 = phi_5488_;
phi_6870_ = _e1029;
if _e1044 {
let _e1045 = q_13;
param_486 = _e1045;
let _e1046 = auBike_f((&param_486));
param_487 = _e1046;
param_488 = _e974;
let _e1047 = auIn_f((&param_487), (&param_488));
let _e1053 = (1f - (0.999f * clamp((4f * clamp(-(_e733), 0f, 1f)), 0f, 1f)));
param_489 = _e1029;
param_490 = vec3<f32>(0.02f, 0.02f, 0.02f);
param_491 = (_e1047 * _e1053);
auLay_f((&param_489), (&param_490), (&param_491));
let _e1055 = param_489;
let _e1057 = q_13[0u];
q_13[0u] = (_e1057 - 1.12f);
let _e1059 = q_13;
param_492 = _e1059;
let _e1060 = auBasket_f((&param_492));
let _e1061 = q_13;
param_493 = (_e1061 - vec2<f32>(-0.03f, 0.43f));
let _e1063 = auBasket_f((&param_493));
phi_6867_ = _e1060;
if (_e1063 < _e1060) {
let _e1065 = q_13;
q_13 = (_e1065 - vec2<f32>(-0.03f, 0.43f));
phi_6867_ = _e1063;
}
let _e1068 = phi_6867_;
let _e1069 = auSun;
param_494 = -0.2f;
param_495 = 0.3f;
let _e1070 = q_13[0u];
param_496 = _e1070;
let _e1071 = auS_f((&param_494), (&param_495), (&param_496));
let _e1075 = q_13[0u];
let _e1079 = q_13[1u];
param_497 = _e1068;
param_498 = _e974;
let _e1087 = auIn_f((&param_497), (&param_498));
param_499 = _e1055;
param_500 = (vec3<f32>(0.5f, 0.36f, 0.2f) * (vec3<f32>(0.06f, 0.06f, 0.06f) + ((_e1069 * (0.03f + (0.3f * _e1071))) * (0.85f + ((0.3f * sin((_e1075 * 70f))) * sin((_e1079 * 60f)))))));
param_501 = (_e1087 * _e1053);
auLay_f((&param_499), (&param_500), (&param_501));
let _e1089 = param_499;
phi_6870_ = _e1089;
}
let _e1091 = phi_6870_;
param_502 = _e1091;
param_503 = _e725;
let _e1093 = w_4[2u];
param_504 = _e1093;
let _e1095 = h_3[2u];
param_505 = _e1095;
param_506 = _e952;
param_507 = 5f;
param_508 = _e954;
auCard_f((&param_502), (&param_503), (&param_504), (&param_505), (&param_506), (&param_507), (&param_508));
let _e1096 = param_502;
param_509 = _e1096;
param_510 = _e725;
param_511 = 5.6f;
param_512 = 3f;
auSpan_f((&param_509), (&param_510), (&param_511), (&param_512));
let _e1097 = param_509;
param_513 = _e1097;
param_514 = 1i;
param_515 = _e725;
auBlade_f((&param_513), (&param_514), (&param_515));
let _e1098 = param_513;
if _e700 {
phi_6872_ = vec3<f32>(0.22f, 0.3f, 2.6f);
} else {
phi_6872_ = (_e954 * 0.9f);
}
let _e1101 = phi_6872_;
param_516 = _e1098;
param_517 = _e725;
let _e1103 = w_4[3u];
param_518 = _e1103;
let _e1105 = h_3[3u];
param_519 = _e1105;
param_520 = _e952;
param_521 = 9f;
param_522 = _e1101;
auCard_f((&param_516), (&param_517), (&param_518), (&param_519), (&param_520), (&param_521), (&param_522));
let _e1106 = param_516;
param_523 = _e1106;
param_524 = 0i;
param_525 = _e725;
auBlade_f((&param_523), (&param_524), (&param_525));
let _e1107 = param_523;
if _e700 {
let _e1108 = auL;
let _e1111 = auE[0u];
let _e1114 = r_6[0u];
let _e1116 = (((_e1108 + 0.5f) - _e1111) / min(_e1114, -0.001f));
let _e1117 = r_6[0u];
let _e1118 = (_e1117 < -0.001f);
phi_5674_ = _e1118;
if _e1118 {
let _e1119 = auZs;
phi_5674_ = (_e1116 < min(_e1119, 16.5f));
}
let _e1123 = phi_5674_;
phi_6876_ = _e1107;
if _e1123 {
let _e1125 = auE[1u];
let _e1127 = r_6[1u];
let _e1129 = (_e1125 + (_e1127 * _e1116));
let _e1130 = auPx;
if (_e1116 > 7.6f) {
phi_6873_ = (-1.53f + (0.53125f * (_e1116 - 7.6f)));
} else {
phi_6873_ = clamp((0.53125f * (3.4f - _e1116)), -1.53f, 0f);
}
let _e1140 = phi_6873_;
let _e1142 = auSun;
param_526 = 8f;
param_527 = 11f;
param_528 = _e1116;
let _e1144 = auS_f((&param_526), (&param_527), (&param_528));
param_529 = (vec3<f32>(0.015f, 0.015f, 0.015f) + ((_e1142 * 0.1f) * _e1144));
param_530 = _e1116;
param_531 = _e1129;
let _e1147 = auFog_f((&param_529), (&param_530), (&param_531));
param_532 = (abs(((_e1129 - _e1140) - 0.85f)) - 0.025f);
param_533 = (_e1130 * _e1116);
let _e1151 = auIn_f((&param_532), (&param_533));
phi_6876_ = mix(_e1107, _e1147, vec3((_e1151 * (1f - (0.999f * clamp((4f * clamp(-(_e733), 0f, 1f)), 0f, 1f))))));
}
let _e1162 = phi_6876_;
return _e1162;
}
let _e1163 = auPx;
let _e1164 = (_e1163 * 2.4f);
let _e1165 = auE;
let _e1168 = auL;
let _e1169 = auL;
q_13 = ((_e1165 + (_e725 * 2.4f)) - vec2<f32>((_e1168 + min(0f, ((-0.75f * _e1169) - 1.3125f))), 0f));
let _e1177 = q_13[0u];
if (_e1177 > 2.2f) {
return _e1107;
}
let _e1179 = q_13[0u];
let _e1181 = q_13[1u];
let _e1183 = vec2<f32>((_e1179 - 0.78f), (_e1181 - 0.84f));
k_5 = _e1183;
let _e1184 = (_e1183 - vec2<f32>(0f, 0.46f));
s_2 = _e1184;
let _e1185 = q_13;
param_534 = (_e1185 - vec2<f32>(0.1f, 0.41f));
param_535 = vec2<f32>(0.98f, 0.41f);
let _e1187 = auBox_f((&param_534), (&param_535));
param_536 = (_e1183 - vec2<f32>(0f, 0.16f));
param_537 = vec2<f32>(0.245f, 0.16f);
let _e1189 = auBox_f((&param_536), (&param_537));
let _e1196 = s_2[1u];
let _e1202 = min(min(_e1187, _e1189), min(max((length(((_e1183 + vec2<f32>(0f, -0.31f)) * vec2<f32>(1f, 1.9f))) - 0.24f), (-0.15f - _e1196)), (length(_e1184) - 0.03f)));
param_538 = -0.022f;
param_539 = 0f;
param_540 = _e1202;
let _e1203 = auS_f((&param_538), (&param_539), (&param_540));
let _e1204 = q_13[1u];
param_541 = 0.31f;
param_542 = 0.35f;
let _e1208 = k_5[1u];
param_543 = _e1208;
let _e1209 = auS_f((&param_541), (&param_542), (&param_543));
let _e1210 = k_5[1u];
param_544 = 0.12f;
param_545 = 0.26f;
let _e1214 = k_5[0u];
param_546 = _e1214;
let _e1215 = auS_f((&param_544), (&param_545), (&param_546));
let _e1219 = s_2[0u];
let _e1220 = s_2[1u];
let _e1223 = s_2[1u];
let _e1226 = given.uTime;
let _e1231 = s_2[1u];
let _e1235 = s_2[1u];
param_547 = -0.1f;
param_548 = 0.3f;
let _e1240 = s_2[1u];
param_549 = _e1240;
let _e1241 = auS_f((&param_547), (&param_548), (&param_549));
param_550 = 2.6f;
param_551 = 0.6f;
let _e1242 = s_2[1u];
param_552 = _e1242;
let _e1243 = auS_f((&param_550), (&param_551), (&param_552));
param_553 = (1.2f * (((_e1219 - (0.12f * _e1220)) - ((0.06f * sin(((_e1223 * 3f) - (_e1226 * 0.6f)))) * (1f + _e1231))) / (0.16f + (0.22f * max(_e1235, 0f)))));
let _e1246 = auBump_f((&param_553));
let _e1248 = q_13;
param_554 = ((_e1248 * 2f) - vec2<f32>(0f, (0.25f * _e1226)));
param_555 = 9f;
let _e1253 = auSmoke_f((&param_554), (&param_555));
let _e1255 = auAir;
let _e1257 = auSun;
let _e1261 = given.uTexture;
let _e1270 = (1f - (0.999f * clamp((4f * clamp(-(_e733), 0f, 1f)), 0f, 1f)));
let _e1271 = clamp(_e733, 0f, 1f);
param_556 = 0.4f;
param_557 = 0.1f;
param_558 = _e1271;
let _e1272 = auS_f((&param_556), (&param_557), (&param_558));
let _e1278 = auSun;
param_559 = _e1202;
param_560 = _e1164;
let _e1282 = auIn_f((&param_559), (&param_560));
param_561 = 0.4f;
param_562 = 0.1f;
param_563 = _e1271;
let _e1283 = auS_f((&param_561), (&param_562), (&param_563));
let _e1287 = mix(mix(_e1107, ((_e1255 * 0.7f) + (_e1257 * 0.12f)), vec3(clamp((((((_e1241 * _e1243) * _e1246) * _e1253) * (0.4f + (1.2f * _e1261))) * (_e1270 * _e1272)), 0f, 1f))), (vec3<f32>(0.01f, 0.01f, 0.01f) + ((_e1278 * 0.16f) * ((_e1203 * step(0.8f, _e1204)) * max((_e1209 * step(_e1210, 0.43f)), _e1215)))), vec3((_e1282 * (_e1270 * _e1283))));
let _e1288 = q_13[0u];
let _e1292 = q_13[0u];
let _e1297 = ((2.02f + (0.1f * _e1288)) + (0.012f * sin(((_e1226 * 0.4f) + (_e1292 * 2f)))));
let _e1298 = q_13[0u];
let _e1300 = ((_e1298 - 0.46f) * 3.846154f);
let _e1303 = clamp(floor((_e1300 + 0.5f)), 0f, 2f);
let _e1312 = q_13[1u];
let _e1319 = vec2<f32>((((_e1300 - _e1303) * 0.26f) + (0.015f * sin(((_e1226 * 0.5f) + (_e1303 * 2.3f))))), (((_e1312 - _e1297) + 0.15f) + ((0.03f * _e1303) * (2f - _e1303))));
hk = _e1319;
param_564 = (_e1319 - vec2<f32>(0f, 0.08f));
param_565 = vec2<f32>(0.006f, 0.1f);
let _e1321 = auBox_f((&param_564), (&param_565));
let _e1326 = hk[1u];
let _e1330 = q_13[0u];
let _e1336 = q_13[1u];
let _e1338 = q_13[0u];
let _e1340 = q_13[1u];
let _e1344 = max(((_e1297 - (0.07f * abs(sin((_e1330 * 14f))))) - _e1336), max((_e1338 - 1.28f), ((_e1340 - _e1297) - 0.75f)));
param_566 = 1f;
param_567 = 0.3f;
let _e1345 = auDye_f((&param_566), (&param_567));
let _e1346 = auAmb;
let _e1348 = q_13[0u];
let _e1355 = auSun;
param_568 = -0.3f;
param_569 = 0f;
param_570 = _e1344;
let _e1357 = auS_f((&param_568), (&param_569), (&param_570));
param_571 = min(_e1321, max((length((_e1319 * vec2<f32>(1f, 1.3f))) - 0.09f), (_e1326 - 0.03f)));
param_572 = _e1164;
let _e1360 = auIn_f((&param_571), (&param_572));
let _e1363 = auAmb;
let _e1365 = auSnow;
let _e1366 = q_13[1u];
param_573 = 0.2f;
param_574 = 0.5f;
param_575 = (_e1366 - _e1297);
let _e1368 = auS_f((&param_573), (&param_574), (&param_575));
param_576 = _e1344;
param_577 = _e1164;
let _e1372 = auIn_f((&param_576), (&param_577));
param_578 = 0.4f;
param_579 = 0.1f;
param_580 = _e1271;
let _e1375 = auS_f((&param_578), (&param_579), (&param_580));
return mix(_e1287, mix(mix(_e1287, vec3<f32>(0.012f, 0.012f, 0.012f), vec3(_e1360)), mix((((_e1345 * _e1346) * (0.5f + (0.9f * step(0.5f, fract((_e1348 * 3.2f)))))) + ((_e1355 * 0.02f) * _e1357)), (_e1363 * 4f), vec3((_e1365 * _e1368))), vec3(_e1372)), vec3((_e1270 * _e1375)));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_581: vec2<f32>;
var param_582: vec3<f32>;
var param_583: vec2<f32>;
var param_584: vec3<f32>;
var phi_6877_: vec3<f32>;
let _e510 = (*p_7);
param_581 = _e510;
let _e511 = auDraw_f((&param_581));
let _e514 = given.uOwn[1i];
phi_6877_ = _e511;
if (_e514 < 0f) {
param_582 = _e511;
let _e516 = (*p_7);
param_583 = _e516;
auFall_f((&param_582), (&param_583));
let _e517 = param_582;
phi_6877_ = _e517;
}
let _e519 = phi_6877_;
param_584 = _e519;
let _e520 = screenOf_f((&param_584));
return _e520;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_585: f32;
var phi_6878_: f32;
let _e509 = given.uStand[0u];
param_585 = _e509;
let _e510 = rot_f((&param_585));
let _e511 = (*p_8);
(*p_8) = (_e510 * _e511);
let _e515 = given.uBend[0u];
if (_e515 > 1.5f) {
let _e517 = (6.2831855f / _e515);
let _e518 = (*p_8);
let _e519 = length(_e518);
if (_e519 > 0.00001f) {
let _e522 = (*p_8)[1u];
let _e524 = (*p_8)[0u];
phi_6878_ = atan2(_e522, _e524);
} else {
phi_6878_ = 0f;
}
let _e527 = phi_6878_;
let _e534 = abs(((_e527 - (floor((_e527 / _e517)) * _e517)) - (3.1415927f / _e515)));
(*p_8) = (vec2<f32>(cos(_e534), sin(_e534)) * _e519);
}
let _e541 = given.uBend[1u];
let _e543 = (*p_8);
let _e544 = (*p_8);
let _e549 = (*p_8);
(*p_8) = (_e549 * max(0.2f, (1f + ((0.55f * _e541) * dot(_e543, _e544)))));
let _e553 = given.uBend[2u];
let _e556 = (*p_8)[1u];
let _e559 = given.uTime;
let _e563 = (*p_8)[1u];
let _e571 = (*p_8)[0u];
let _e576 = (*p_8)[0u];
let _e585 = (*p_8);
(*p_8) = (_e585 + (vec2<f32>((sin(((_e556 * 9f) + (_e559 * 0.53f))) + (0.6f * sin(((_e563 * 21f) - (_e559 * 0.71f))))), (sin(((_e571 * 8f) - (_e559 * 0.47f))) + (0.6f * sin(((_e576 * 19f) + (_e559 * 0.67f)))))) * (0.02f * _e553)));
let _e587 = (*p_8);
let _e590 = given.uStand[3u];
let _e594 = given.uStand;
return ((_e587 / vec2(_e590)) + _e594.yz);
}
fn main_1() {
var param_586: vec2<f32>;
var param_587: vec2<f32>;
var param_588: vec3<f32>;
var param_589: vec2<f32>;
var param_590: vec3<f32>;
var param_591: f32;
var param_592: vec3<f32>;
var param_593: vec2<f32>;
var phi_6742_: vec2<f32>;
var phi_6743_: vec3<f32>;
let _e514 = gl_FragCoord_1[0u];
let _e517 = given.uRes[1u];
let _e519 = gl_FragCoord_1[1u];
let _e521 = gl_FragCoord_1;
let _e526 = vec4<f32>(_e514, (_e517 - _e519), _e521.z, _e521.w).xy;
let _e528 = given.uRes;
let _e532 = ((_e526 - (_e528 * 0.5f)) / vec2(_e517));
let _e534 = given.uSize;
let _e537 = (_e532 / vec2((0.5f + _e534)));
let _e539 = given.uWorld;
let _e540 = (_e539 > 0.5f);
phi_6742_ = _e537;
if _e540 {
param_586 = _e537;
let _e541 = worldStand_f((&param_586));
phi_6742_ = _e541;
}
let _e543 = phi_6742_;
param_587 = _e543;
let _e544 = render_f((&param_587));
let _e545 = max(_e544, vec3<f32>(0f, 0f, 0f));
phi_6743_ = _e545;
if _e540 {
param_588 = _e545;
param_589 = _e532;
let _e546 = worldColour_f((&param_588), (&param_589));
phi_6743_ = _e546;
}
let _e548 = phi_6743_;
param_590 = _e548;
let _e550 = given.uHue;
param_591 = _e550;
let _e551 = hueShift_f((&param_590), (&param_591));
param_592 = _e551;
let _e552 = grade_f((&param_592));
let _e554 = given.uTime;
param_593 = (_e526 + vec2((fract(_e554) * 91.7f)));
let _e559 = hash21_f((&param_593));
let _e564 = clamp((_e552 + vec3(((_e559 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e564.x, _e564.y, _e564.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
