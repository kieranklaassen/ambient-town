const table_0: array<vec4<f32>, 4> = array<vec4<f32>, 4>(vec4<f32>(1.35f, 5.1f, 0.46f, 0.55f), vec4<f32>(-1.75f, 5.5f, 0.42f, -0.4f), vec4<f32>(0.62f, 3.1f, 0.3f, 0.9f), vec4<f32>(1.85f, 3.5f, 0.32f, 0.3f));
const table_1: array<vec4<f32>, 6> = array<vec4<f32>, 6>(vec4<f32>(-0.3f, 1.4f, 0.8f, -1.6f), vec4<f32>(0.1f, 1.3f, 0.6f, -0.8f), vec4<f32>(-0.14f, 1.2f, 0.45f, -0.3f), vec4<f32>(0.07f, 1f, 0.3f, 0.4f), vec4<f32>(0.72f, 1f, 0.2f, 0.4f), vec4<f32>(-0.35f, 1f, 0.15f, 0.4f));
const table_2: array<vec4<f32>, 6> = array<vec4<f32>, 6>(vec4<f32>(-0.84f, -0.2f, 0.36f, 0.22f), vec4<f32>(0.64f, -0.03f, 0.38f, 0.19f), vec4<f32>(-0.47f, 0.06f, 0.34f, 0.2f), vec4<f32>(0.18f, 0.1f, 0.29f, 0.15f), vec4<f32>(-0.2f, 0.14f, 0.2f, 0.2f), vec4<f32>(0.5f, 0.16f, 0.26f, 0.17f));
const table_3: array<vec3<f32>, 3> = array<vec3<f32>, 3>(vec3<f32>(0.07f, 0.112f, 0.1f), vec3<f32>(0.2f, 0.116f, 0.075f), vec3<f32>(0.32f, 0.127f, 0.115f));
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
var<private> bcN: vec3<f32>;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> bcFill: vec3<f32>;
var<private> bcNight: f32;
var<private> bcDay: f32;
var<private> bcLight: vec3<f32>;
var<private> bcPull: f32;
var<private> bcWide: f32;
var<private> bcRel: f32;
var<private> bcFoot: f32;
var<private> bcFootAt: vec2<f32>;
var<private> bcPat: f32;
var<private> bcPatAt: vec2<f32>;
var<private> bcEye: vec3<f32>;
var<private> bcLamp: vec3<f32>;
var<private> bcMoon: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e500 = (*p);
(*p) = fract((_e500 * vec2<f32>(105.354f, 406.228f)));
let _e503 = (*p);
let _e504 = (*p);
let _e507 = (*p);
(*p) = (_e507 + vec2(dot(_e503, (_e504 + vec2<f32>(47.04f, 47.04f)))));
let _e511 = (*p)[0u];
let _e513 = (*p)[1u];
return fract((_e511 * _e513));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e500 = (*c);
let _e508 = (*c)[2u];
let _e512 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e500.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e512)) * _e508);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e502 = (*c_1);
let _e507 = (*c_1);
let _e513 = (*c_1)[2u];
let _e515 = (*c_1)[1u];
let _e518 = mix(vec4<f32>(_e502.z, _e502.y, -1f, 0.6666667f), vec4<f32>(_e507.y, _e507.z, 0f, -0.33333334f), vec4(step(_e513, _e515)));
q = _e518;
let _e521 = (*c_1)[0u];
let _e526 = (*c_1)[0u];
let _e531 = q[0u];
let _e532 = (*c_1)[0u];
r = mix(vec4<f32>(_e518.x, _e518.y, _e518.w, _e521), vec4<f32>(_e526, _e518.y, _e518.z, _e518.x), vec4(step(_e531, _e532)));
let _e537 = r[0u];
let _e539 = r[3u];
let _e541 = r[1u];
let _e543 = (_e537 - min(_e539, _e541));
let _e545 = r[2u];
let _e546 = r[3u];
let _e547 = r[1u];
let _e554 = r[0u];
let _e557 = r[0u];
return vec3<f32>(abs((_e545 + ((_e546 - _e547) / ((6f * _e543) + 0.000001f)))), (_e543 / (_e554 + 0.000001f)), _e557);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6394_: bool;
let _e504 = given.uCalm;
let _e505 = (_e504 <= 0f);
phi_6394_ = _e505;
if _e505 {
let _e507 = given.uPull;
phi_6394_ = (_e507 <= 0f);
}
let _e510 = phi_6394_;
if _e510 {
let _e511 = (*c_2);
return _e511;
}
let _e512 = (*c_2);
param = _e512;
let _e513 = gradeToHsv_f((&param));
h = _e513;
let _e515 = given.uArcMid;
let _e517 = given.uArcWide;
let _e519 = h[0u];
let _e527 = h[1u];
let _e530 = h[2u];
param_1 = vec3<f32>(fract((_e515 + (_e517 * sin((6.2831855f * (_e519 - 0.32f)))))), (_e527 * 0.9f), _e530);
let _e532 = gradeToRgb_f((&param_1));
let _e533 = (*c_2);
let _e535 = given.uPull;
(*c_2) = mix(_e533, _e532, vec3(_e535));
let _e538 = (*c_2);
let _e540 = (*c_2);
(*c_2) = mix(_e540, vec3(dot(_e538, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e504));
let _e544 = min(_e504, 0.5f);
let _e545 = (*c_2);
return ((_e545 * (1f - (0.2f * _e544))) + vec3((0.024f * _e544)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e501 = (*turn);
let _e502 = (_e501 * 6.2831855f);
let _e503 = cos(_e502);
let _e504 = (*c_3);
let _e506 = (*c_3);
let _e511 = (*c_3);
return (((_e504 * _e503) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e506) * sin(_e502))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e511)) * (1f - _e503)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e500 = (*c_4);
return dot(_e500, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7007_: f32;
var phi_7008_: vec3<f32>;
var phi_7009_: f32;
let _e504 = (*c_5);
let _e508 = given.uTouch[0u];
(*c_5) = (min(_e504, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e508)));
let _e512 = (*c_5);
let _e515 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e512, vec3((1f + (select(1.1f, 0.7f, (_e515 < 0f)) * _e515)))), vec3<f32>(0f, 0f, 0f));
let _e523 = (*c_5);
param_2 = _e523;
let _e524 = worldLight_f((&param_2));
let _e527 = given.uTouch[3u];
phi_7007_ = _e524;
if (_e527 > 0f) {
let _e529 = (*c_5);
(*c_5) = max((_e529 + vec3((_e527 * (1f - (2f * min(_e524, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e537 = (*c_5);
param_3 = _e537;
let _e538 = worldLight_f((&param_3));
phi_7007_ = _e538;
}
let _e540 = phi_7007_;
let _e542 = given.uToned;
if (_e542 > 0f) {
let _e544 = clamp(_e540, 0f, 1f);
if (_e544 < 0.5f) {
let _e548 = given.uTones[0i];
let _e551 = given.uTones[1i];
phi_7008_ = mix(_e548, _e551, vec3(smoothstep(0f, 0.5f, _e544)));
} else {
let _e557 = given.uTones[1i];
let _e560 = given.uTones[2i];
phi_7008_ = mix(_e557, _e560, vec3(smoothstep(0.5f, 1f, _e544)));
}
let _e565 = phi_7008_;
let _e566 = (*c_5);
(*c_5) = mix(_e566, _e565, vec3(_e542));
}
let _e569 = (*c_5);
param_4 = _e569;
let _e570 = worldLight_f((&param_4));
let _e572 = (*c_5);
let _e575 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e570), _e572, vec3((1f + (select(1.2f, 1f, (_e575 < 0f)) * _e575)))), vec3<f32>(0f, 0f, 0f));
let _e585 = given.uMist[3u];
if (_e585 > 0f) {
let _e588 = (*p_1)[1u];
let _e590 = clamp((0.5f + _e588), 0f, 1f);
let _e592 = given.uMistFrom;
if (_e592 < 0f) {
phi_7009_ = mix(1f, (1f - _e590), -(_e592));
} else {
phi_7009_ = mix(1f, _e590, _e592);
}
let _e599 = phi_7009_;
let _e600 = (*c_5);
let _e602 = given.uMist;
(*c_5) = mix(_e600, _e602.xyz, vec3(clamp((_e585 * mix(1f, (1.4f * _e599), abs(_e592))), 0f, 1f)));
}
let _e611 = (*c_5);
let _e613 = given.uEdge;
let _e614 = (*p_1);
return (_e611 * (1f - (_e613 * smoothstep(0.3f, 1.05f, length((_e614 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e500 = (*light);
(*light) = max(_e500, vec3<f32>(0f, 0f, 0f));
let _e502 = (*light);
let _e503 = (*light);
let _e507 = (*light);
(*light) = ((_e502 * (vec3<f32>(1f, 1f, 1f) + (_e503 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e507));
let _e510 = (*light);
return pow(_e510, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bcKind_f(k: ptr<function, i32>) -> vec3<f32> {
let _e500 = (*k);
let _e503 = given.uKind[_e500];
return (((_e503 * _e503) * 0.8f) + vec3<f32>(0.006f, 0.006f, 0.006f));
}
fn bcUp_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e502 = (*x);
let _e503 = (*a);
let _e505 = (*b);
let _e506 = (*a);
(*x) = clamp(((_e502 - _e503) / (_e505 - _e506)), 0f, 1f);
let _e510 = (*x);
let _e511 = (*x);
let _e513 = (*x);
return ((_e510 * _e511) * (3f - (2f * _e513)));
}
fn bcOn_f(d: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e504 = (*px);
let _e506 = (*px);
param_5 = _e506;
param_6 = -(_e504);
let _e507 = (*d);
param_7 = _e507;
let _e508 = bcUp_f((&param_5), (&param_6), (&param_7));
return _e508;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e505 = (*p_2);
let _e506 = floor(_e505);
let _e507 = (*p_2);
let _e508 = fract(_e507);
f = ((_e508 * _e508) * (vec2<f32>(3f, 3f) - (_e508 * 2f)));
param_8 = _e506;
let _e513 = hash21_f((&param_8));
param_9 = (_e506 + vec2<f32>(1f, 0f));
let _e515 = hash21_f((&param_9));
let _e517 = f[0u];
param_10 = (_e506 + vec2<f32>(0f, 1f));
let _e520 = hash21_f((&param_10));
param_11 = (_e506 + vec2<f32>(1f, 1f));
let _e522 = hash21_f((&param_11));
let _e523 = f[0u];
let _e526 = f[1u];
return mix(mix(_e513, _e515, _e517), mix(_e520, _e522, _e523), _e526);
}
fn bcFir_f(g: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, id: ptr<function, f32>, side: ptr<function, f32>, up: ptr<function, vec3<f32>>) -> vec4<f32> {
var param_12: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: i32;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
let _e512 = (*g)[1u];
let _e515 = fract(((_e512 * 3.3f) + 0.1f));
let _e522 = (*g);
let _e524 = (*id);
param_12 = ((_e522 * 26f) + vec2((_e524 * 7f)));
let _e528 = noise_f((&param_12));
let _e531 = (((0.31f * (1.02f - _e512)) * (0.72f + (0.42f * (1f - _e515)))) + (0.03f * (_e528 - 0.5f)));
let _e533 = (*g)[0u];
let _e540 = (*g)[0u];
param_13 = max((abs(_e533) - _e531), max((0.1f - _e512), (_e512 - 1f)));
let _e547 = (*px_1);
param_14 = _e547;
let _e548 = bcOn_f((&param_13), (&param_14));
param_15 = 2i;
let _e549 = bcKind_f((&param_15));
let _e551 = (*g);
let _e553 = (*id);
param_16 = ((_e551 * 60f) + vec2(_e553));
let _e556 = noise_f((&param_16));
let _e565 = (*up);
let _e566 = (*side);
let _e568 = (*g)[0u];
let _e575 = bcFill;
let _e578 = (mix(vec3<f32>(0.12f, 0.06f, 0.03f), ((mix(vec3<f32>(0.05f, 0.11f, 0.06f), _e549, vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.75f + (0.5f * _e556))) * (0.6f + (0.5f * _e515))), vec3(_e548)) * ((_e565 * clamp((0.5f + (((0.6f * _e566) * _e568) / max(_e531, 0.04f))), 0f, 1f)) + (_e575 * 1.2f)));
param_17 = max((abs(_e540) - 0.035f), max((-0.06f - _e512), (_e512 - 0.2f)));
let _e579 = (*px_1);
param_18 = _e579;
let _e580 = bcOn_f((&param_17), (&param_18));
return vec4<f32>(_e578.x, _e578.y, _e578.z, max(_e548, _e580));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e500 = (*n);
return fract((sin((_e500 * 127.1f)) * 43758.547f));
}
fn bcUp_ff(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e502 = (*x_1);
let _e503 = (*a_1);
let _e506 = (*b_1);
let _e507 = (*a_1);
(*x_1) = clamp(((_e502 - vec2(_e503)) / vec2((_e506 - _e507))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e512 = (*x_1);
let _e513 = (*x_1);
let _e515 = (*x_1);
return ((_e512 * _e513) * (vec2<f32>(3f, 3f) - (_e515 * 2f)));
}
fn bcCut_f(o: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, at: ptr<function, f32>, t0_: ptr<function, f32>, t1_: ptr<function, f32>) {
let _e505 = (*d_1);
let _e506 = (*n_1);
let _e507 = dot(_e505, _e506);
let _e508 = (*at);
let _e509 = (*o);
let _e510 = (*n_1);
let _e516 = ((_e508 - dot(_e509, _e510)) / select(_e507, 0.00001f, (abs(_e507) < 0.00001f)));
if (_e507 < 0f) {
let _e518 = (*t0_);
if (_e516 > _e518) {
(*t0_) = _e516;
let _e520 = (*n_1);
bcN = _e520;
}
} else {
let _e521 = (*t1_);
(*t1_) = min(_e521, _e516);
}
return;
}
fn bcPair_f(o_1: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, at_1: ptr<function, f32>, t0_1: ptr<function, f32>, t1_1: ptr<function, f32>) {
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
let _e517 = (*o_1);
param_19 = _e517;
let _e518 = (*d_2);
param_20 = _e518;
let _e519 = (*n_2);
param_21 = _e519;
let _e520 = (*at_1);
param_22 = _e520;
let _e521 = (*t0_1);
param_23 = _e521;
let _e522 = (*t1_1);
param_24 = _e522;
bcCut_f((&param_19), (&param_20), (&param_21), (&param_22), (&param_23), (&param_24));
let _e523 = param_23;
(*t0_1) = _e523;
let _e524 = param_24;
(*t1_1) = _e524;
let _e525 = (*n_2);
let _e527 = (*o_1);
param_25 = _e527;
let _e528 = (*d_2);
param_26 = _e528;
param_27 = -(_e525);
let _e529 = (*at_1);
param_28 = _e529;
let _e530 = (*t0_1);
param_29 = _e530;
let _e531 = (*t1_1);
param_30 = _e531;
bcCut_f((&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
let _e532 = param_29;
(*t0_1) = _e532;
let _e533 = param_30;
(*t1_1) = _e533;
return;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e500 = (*a_2);
let _e501 = cos(_e500);
let _e502 = (*a_2);
let _e503 = sin(_e502);
return mat2x2<f32>(vec2<f32>(_e501, -(_e503)), vec2<f32>(_e503, _e501));
}
fn bcBlob_f(d_3: ptr<function, vec2<f32>>) -> f32 {
let _e500 = (*d_3);
let _e501 = (*d_3);
let _e505 = max((1f - (0.25f * dot(_e500, _e501))), 0f);
return (_e505 * _e505);
}
fn bcUp_fff(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, x_2: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e502 = (*x_2);
let _e503 = (*a_3);
let _e505 = (*b_2);
let _e506 = (*a_3);
(*x_2) = clamp(((_e502 - _e503) / (_e505 - _e506)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
let _e510 = (*x_2);
let _e511 = (*x_2);
let _e513 = (*x_2);
return ((_e510 * _e511) * (vec3<f32>(3f, 3f, 3f) - (_e513 * 2f)));
}
fn bcS_f(x_3: ptr<function, f32>) -> f32 {
let _e500 = (*x_3);
(*x_3) = (abs((fract((_e500 * 0.159155f)) - 0.5f)) * 2f);
let _e506 = (*x_3);
let _e508 = (*x_3);
let _e510 = (*x_3);
return ((((2f * _e506) * _e508) * (3f - (2f * _e510))) - 1f);
}
fn bcFoldEdge_f(z: ptr<function, f32>) -> f32 {
var param_31: f32;
let _e501 = (*z);
let _e505 = (*z);
param_31 = ((_e505 * 2.6f) - 1.6f);
let _e508 = bcS_f((&param_31));
return ((-0.42f - (0.2f * (_e501 - 1.6f))) + (0.1f * _e508));
}
fn bcPath_f(z_1: ptr<function, f32>) -> f32 {
var param_32: f32;
let _e501 = (*z_1);
let _e504 = (*z_1);
param_32 = ((_e504 * 1.22f) - 2.42f);
let _e507 = bcS_f((&param_32));
return (0.12f + ((0.62f + (0.05f * _e501)) * _e507));
}
fn bcH_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_33: f32;
var param_34: f32;
var param_35: f32;
var side_1: vec3<f32>;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
var param_39: vec2<f32>;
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
var param_50: vec2<f32>;
let _e520 = (*q_1)[0u];
param_33 = ((_e520 * 0.9f) - 1.5f);
let _e523 = bcS_f((&param_33));
let _e524 = (*q_1)[0u];
let _e526 = (*q_1)[1u];
param_34 = _e526;
let _e527 = bcPath_f((&param_34));
let _e530 = (*q_1)[1u];
param_35 = _e530;
let _e531 = bcFoldEdge_f((&param_35));
let _e532 = (*q_1)[0u];
let _e534 = (*q_1)[1u];
let _e538 = (*q_1)[1u];
let _e540 = (*q_1)[0u];
let _e543 = (*q_1)[1u];
let _e545 = (0.3f * _e523);
let _e548 = (vec3<f32>(((_e534 - 3.35f) - (0.35f * _e523)), ((_e538 - 4.95f) + (0.3f * _e540)), ((_e543 - 6.9f) - _e545)) * vec3<f32>(1.5f, 1.3f, 1.3f));
let _e552 = max((vec3<f32>(1f, 1f, 1f) - ((_e548 * 0.25f) * _e548)), vec3<f32>(0f, 0f, 0f));
param_36 = vec3<f32>(-0.4f, -0.6f, -0.5f);
param_37 = vec3<f32>(1.9f, -2.2f, -3f);
let _e553 = (*q_1);
param_38 = _e553.xxx;
let _e555 = bcUp_fff((&param_36), (&param_37), (&param_38));
side_1 = _e555;
let _e558 = side_1[0u];
let _e562 = side_1[1u];
let _e566 = side_1[2u];
let _e571 = (*q_1);
param_39 = ((_e571 - vec2<f32>(1.35f, 5.15f)) * vec2<f32>(1.2f, 1.5f));
let _e574 = bcBlob_f((&param_39));
let _e576 = (*q_1)[0u];
let _e578 = (*q_1)[1u];
param_40 = (((_e576 * 2.3f) + (_e578 * 1.3f)) + (2f * _e523));
let _e583 = bcS_f((&param_40));
let _e587 = bcWide;
param_41 = 0.1f;
param_42 = (0.85f + (0.5f * _e587));
param_43 = abs((_e524 - _e527));
let _e590 = bcUp_f((&param_41), (&param_42), (&param_43));
let _e593 = bcRel;
param_44 = 0f;
param_45 = 0.95f;
param_46 = (_e531 - _e532);
let _e594 = bcUp_f((&param_44), (&param_45), (&param_46));
param_47 = 3.5f;
param_48 = 1.7f;
let _e596 = (*q_1)[1u];
param_49 = _e596;
let _e597 = bcUp_f((&param_47), (&param_48), (&param_49));
let _e601 = (*q_1)[1u];
let _e603 = ((_e601 - 8.95f) * 1.5f);
let _e604 = (_e603 * _e603);
let _e611 = bcFoot;
let _e612 = (*q_1);
let _e613 = bcFootAt;
param_50 = ((_e612 - _e613) * 1.7f);
let _e616 = bcBlob_f((&param_50));
return (((_e593 * (((dot((_e552 * _e552), vec3<f32>(((0.14f + (0.46f * _e558)) + (0.3f * _e562)), (0.85f * _e566), (0.55f - _e545))) + ((0.95f * _e574) + (0.05f * _e583))) * mix(0.1f, 1f, _e590)) + ((0.95f * _e594) * _e597))) + (0.62f * max((1f - ((_e604 * _e604) * 0.25f)), 0f))) + (_e611 * _e616));
}
fn bcHouse_f(at2_: ptr<function, vec2<f32>>, size: ptr<function, f32>, turn_1: ptr<function, f32>, rd: ptr<function, vec3<f32>>, far: ptr<function, f32>, window: ptr<function, f32>, col: ptr<function, vec3<f32>>) -> f32 {
var o_2: vec3<f32>;
var param_51: vec2<f32>;
var d_4: vec3<f32>;
var l: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var r_1: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var at_2: vec3<f32>;
var n_3: vec3<f32>;
var w: vec2<f32>;
var param_109: f32;
var param_110: f32;
var bar: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: vec2<f32>;
var phi_6576_: f32;
var phi_6575_: i32;
var phi_6582_: f32;
var phi_6580_: f32;
var phi_6578_: f32;
var phi_6585_: f32;
var phi_6584_: f32;
var phi_6590_: vec3<f32>;
var phi_6591_: vec3<f32>;
var phi_6594_: vec2<f32>;
var phi_6601_: f32;
var local: f32;
var local_1: f32;
let _e577 = bcEye;
let _e579 = (*at2_)[0u];
let _e580 = (*at2_);
param_51 = _e580;
let _e581 = bcH_f((&param_51));
let _e582 = (*size);
let _e586 = (*at2_)[1u];
let _e588 = (_e577 - vec3<f32>(_e579, (_e581 - (0.1f * _e582)), _e586));
o_2 = _e588;
let _e589 = (*rd);
let _e593 = o_2[2u];
let _e596 = (*size);
let _e601 = (*size);
let _e603 = (length(((_e588.xy - (_e589.xy * _e593)) - vec2<f32>(0f, (0.5f * _e596)))) < (0.9f * _e601));
let _e604 = bcLamp;
let _e605 = (*at2_)[0u];
let _e606 = (*at2_)[1u];
l = normalize((_e604 - vec3<f32>(_e605, 1.2f, _e606)));
let _e610 = (*size);
o_2 = (_e588 / vec3(_e610));
let _e613 = (*size);
d_4 = (_e589 / vec3(_e613));
let _e616 = (*turn_1);
param_52 = _e616;
let _e617 = rot_f((&param_52));
let _e618 = o_2;
let _e620 = (_e617 * _e618.xz);
o_2[0u] = _e620.x;
o_2[2u] = _e620.y;
let _e624 = (*turn_1);
param_53 = _e624;
let _e625 = rot_f((&param_53));
let _e626 = d_4;
let _e628 = (_e625 * _e626.xz);
d_4[0u] = _e628.x;
d_4[2u] = _e628.y;
let _e633 = (*turn_1);
param_54 = _e633;
let _e634 = rot_f((&param_54));
let _e635 = l;
let _e637 = (_e634 * _e635.xz);
l[0u] = _e637.x;
l[2u] = _e637.y;
let _e642 = (*far);
phi_6576_ = _e642;
phi_6575_ = 0i;
loop {
let _e644 = phi_6576_;
let _e646 = phi_6575_;
local = _e644;
if ((_e646 < 4i) && _e603) {
let _e649 = (_e646 == 1i);
let _e652 = vec3<f32>((0.7071f * select(-1f, 1f, _e649)), 0.7071f, 0f);
r_1 = _e652;
let _e654 = r_1[0u];
let _e657 = r_1[1u];
let _e658 = vec3<f32>(-(_e654), _e657, 0f);
let _e660 = (_e649 || (_e646 == 2i));
let _e661 = o_2;
let _e662 = (_e646 == 3i);
let _e665 = (_e661 - select(vec3<f32>(0f, 0.3f, 0f), vec3<f32>(0.17f, 0.72f, 0.18f), vec3(_e662)));
if _e660 {
param_55 = _e665;
let _e666 = d_4;
param_56 = _e666;
param_57 = _e652;
param_58 = 0.4f;
param_59 = 0f;
param_60 = 1000f;
bcCut_f((&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60));
let _e667 = param_59;
let _e668 = param_60;
param_61 = _e665;
let _e670 = d_4;
param_62 = _e670;
param_63 = -(_e652);
param_64 = -0.33f;
param_65 = _e667;
param_66 = _e668;
bcCut_f((&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
let _e671 = param_65;
let _e672 = param_66;
param_67 = _e665;
let _e673 = d_4;
param_68 = _e673;
param_69 = _e658;
param_70 = 0.4f;
param_71 = _e671;
param_72 = _e672;
bcCut_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
let _e674 = param_71;
let _e675 = param_72;
let _e676 = r_1[0u];
let _e677 = r_1[1u];
param_73 = _e665;
let _e680 = d_4;
param_74 = _e680;
param_75 = vec3<f32>(_e676, -(_e677), 0f);
param_76 = 0.25f;
param_77 = _e674;
param_78 = _e675;
bcCut_f((&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78));
let _e681 = param_77;
let _e682 = param_78;
phi_6582_ = _e682;
phi_6580_ = _e681;
} else {
param_79 = _e665;
let _e684 = d_4;
param_80 = _e684;
param_81 = vec3<f32>(1f, 0f, 0f);
param_82 = select(0.34f, 0.06f, _e662);
param_83 = 0f;
param_84 = 1000f;
bcPair_f((&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
let _e685 = param_83;
let _e686 = param_84;
param_85 = _e665;
let _e688 = d_4;
param_86 = _e688;
param_87 = vec3<f32>(0f, 1f, 0f);
param_88 = select(0.5f, 0.3f, _e662);
param_89 = _e685;
param_90 = _e686;
bcPair_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
let _e689 = param_89;
let _e690 = param_90;
phi_6582_ = _e690;
phi_6580_ = _e689;
}
let _e692 = phi_6582_;
let _e694 = phi_6580_;
if _e662 {
phi_6578_ = 0.06f;
} else {
phi_6578_ = select(0.4f, 0.47f, _e660);
}
let _e697 = phi_6578_;
param_91 = _e665;
let _e698 = d_4;
param_92 = _e698;
param_93 = vec3<f32>(0f, 0f, 1f);
param_94 = _e697;
param_95 = _e694;
param_96 = _e692;
bcPair_f((&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
let _e699 = param_95;
let _e700 = param_96;
let _e701 = (_e646 == 0i);
phi_6585_ = _e700;
phi_6584_ = _e699;
if _e701 {
param_97 = _e665;
let _e702 = d_4;
param_98 = _e702;
param_99 = _e652;
param_100 = 0.34f;
param_101 = _e699;
param_102 = _e700;
bcCut_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
let _e703 = param_101;
let _e704 = param_102;
param_103 = _e665;
let _e705 = d_4;
param_104 = _e705;
param_105 = _e658;
param_106 = 0.34f;
param_107 = _e703;
param_108 = _e704;
bcCut_f((&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108));
let _e706 = param_107;
let _e707 = param_108;
phi_6585_ = _e707;
phi_6584_ = _e706;
}
let _e709 = phi_6585_;
let _e711 = phi_6584_;
phi_6601_ = _e644;
if (((_e603 && (_e711 < _e709)) && (_e711 > 0f)) && (_e711 < _e644)) {
let _e718 = d_4;
at_2 = (_e665 + (_e718 * _e711));
let _e721 = bcN;
n_3 = _e721;
if _e701 {
phi_6591_ = vec3<f32>(0.66f, 0.46f, 0.27f);
} else {
if _e660 {
let _e723 = at_2[1u];
phi_6590_ = (vec3<f32>(0.36f, 0.09f, 0.05f) * (0.8f + (0.3f * step(0.5f, fract((_e723 * 11f))))));
} else {
phi_6590_ = vec3<f32>(0.3f, 0.14f, 0.08f);
}
let _e731 = phi_6590_;
phi_6591_ = _e731;
}
let _e733 = phi_6591_;
let _e734 = bcLight;
let _e736 = l;
let _e742 = bcFill;
let _e744 = n_3[1u];
(*col) = (_e733 * (((_e734 * 0.8f) * clamp((0.14f + (0.86f * dot(_e721, _e736))), 0f, 1f)) + (_e742 * (2f + _e744))));
if _e701 {
let _e750 = n_3[2u];
if (abs(_e750) > 0.5f) {
let _e754 = at_2[0u];
let _e756 = at_2[1u];
phi_6594_ = vec2<f32>(_e754, (_e756 + 0.02f));
} else {
let _e760 = at_2[2u];
let _e762 = at_2[1u];
phi_6594_ = vec2<f32>(_e760, (_e762 + 0.06f));
}
let _e766 = phi_6594_;
w = _e766;
let _e767 = (*size);
let _e770 = given.uRes[1u];
let _e772 = (_e711 / (_e767 * _e770));
let _e774 = w[0u];
let _e778 = w[1u];
param_109 = max((abs(_e774) - 0.13f), (abs(_e778) - 0.14f));
param_110 = _e772;
let _e782 = bcOn_f((&param_109), (&param_110));
param_111 = -(_e772);
param_112 = _e772;
param_113 = (abs(_e766) - vec2<f32>(0.012f, 0.012f));
let _e786 = bcUp_ff((&param_111), (&param_112), (&param_113));
bar = _e786;
let _e787 = (*col);
let _e788 = (*window);
let _e791 = bar[0u];
let _e793 = bar[1u];
(*col) = mix(_e787, (vec3<f32>(1f, 0.5f, 0.12f) * _e788), vec3((_e782 * mix(0.3f, 1f, (_e791 * _e793)))));
}
phi_6601_ = _e711;
}
let _e800 = phi_6601_;
local_1 = _e800;
continue;
} else {
break;
}
continuing {
let _e806 = local_1;
phi_6576_ = _e806;
phi_6575_ = (_e646 + 1i);
}
}
let _e803 = local;
return _e803;
}
fn bcGleam_f(z_2: ptr<function, f32>) -> f32 {
let _e500 = (*z_2);
let _e503 = given.uLoop;
(*z_2) = (((_e500 - 1f) - (7f * _e503)) * 1.6f);
let _e507 = (*z_2);
let _e509 = (*z_2);
return (exp((-(_e507) * _e509)) * sin((3.1415927f * _e503)));
}
fn bcBone_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_114: f32;
let _e502 = (*q_2)[1u];
let _e505 = (*q_2)[0u];
param_114 = (((_e502 * 14f) + (abs((fract((_e505 * 3.3f)) - 0.5f)) * 4.2f)) * 7.5f);
let _e513 = bcS_f((&param_114));
return _e513;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_432_: bool;
var phi_439_: bool;
var phi_446_: bool;
let _e501 = (*uv)[0u];
let _e502 = (_e501 < 0f);
phi_432_ = _e502;
if !(_e502) {
let _e504 = (*uv)[0u];
phi_432_ = (_e504 > 1f);
}
let _e507 = phi_432_;
phi_439_ = _e507;
if !(_e507) {
let _e510 = (*uv)[1u];
phi_439_ = (_e510 < 0f);
}
let _e513 = phi_439_;
phi_446_ = _e513;
if !(_e513) {
let _e516 = (*uv)[1u];
phi_446_ = (_e516 > 1f);
}
let _e519 = phi_446_;
if _e519 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e520 = (*uv);
let _e521 = textureSample(uMapT, uMapS, _e520);
return _e521;
}
fn bcDye_f(uv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var pc: vec4<f32>;
var param_115: vec2<f32>;
let _e502 = (*uv_1);
param_115 = _e502;
let _e503 = piece_f((&param_115));
pc = _e503;
let _e506 = pc[3u];
let _e509 = (_e503.xyz / vec3(max(_e506, 0.02f)));
let _e513 = given.uVar;
let _e516 = (((_e509 * _e509) + vec3<f32>(0.03f, 0.03f, 0.03f)) + vec3((0.17f * _e513)));
let _e521 = given.uEnergy;
let _e524 = pc[3u];
return mix(vec3<f32>(1f, 1f, 1f), (_e516 / vec3(dot(_e516, vec3<f32>(0.3f, 0.55f, 0.15f)))), vec3(((0.33f + (0.6f * _e521)) * clamp((_e524 * 1.3f), 0f, 1f))));
}
fn bcDyeAt_f(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_116: vec2<f32>;
let _e502 = (*q_3)[0u];
let _e505 = (*q_3)[1u];
let _e510 = (*q_3)[1u];
param_116 = vec2<f32>((0.5f + ((0.42f * _e502) / (0.6f + (0.45f * _e505)))), (1.125f - (_e510 * 0.125f)));
let _e514 = bcDye_f((&param_116));
return _e514;
}
fn bcStitch_f(s: ptr<function, f32>, along: ptr<function, f32>) -> f32 {
let _e501 = (*along);
let _e507 = (*s);
let _e510 = (*s);
return min(max(((abs((fract(_e501) - 0.5f)) * 0.17857143f) - 0.016f), (_e507 - 0.19f)), (abs((_e510 - 0.03f)) - 0.018f));
}
fn bcKnit_f(q_4: ptr<function, vec2<f32>>, pw: ptr<function, f32>) -> f32 {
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
let _e514 = (*q_4)[0u];
let _e517 = abs((fract(_e514) - 0.5f));
let _e518 = (*q_4)[0u];
let _e519 = floor(_e518);
let _e527 = (*q_4)[1u];
param_117 = 0.5f;
param_118 = 0.05f;
param_119 = abs((fract(((_e527 * 0.8f) - (_e517 * 1.5f))) - 0.5f));
let _e534 = bcUp_f((&param_117), (&param_118), (&param_119));
param_120 = 0.02f;
param_121 = 0.16f;
param_122 = _e517;
let _e535 = bcUp_f((&param_120), (&param_121), (&param_122));
param_123 = 0.5f;
param_124 = 0.36f;
param_125 = _e517;
let _e537 = bcUp_f((&param_123), (&param_124), (&param_125));
param_126 = 0.15f;
param_127 = 0.55f;
let _e541 = (*pw);
param_128 = _e541;
let _e542 = bcUp_f((&param_126), (&param_127), (&param_128));
return (mix((0.35f + (0.85f * ((_e534 * _e535) * _e537))), 0.75f, _e542) * select(1f, 0.6f, ((_e519 - (floor((_e519 / 7f)) * 7f)) < 1f)));
}
fn bcPatch_f(q_5: ptr<function, vec2<f32>>, pw_1: ptr<function, f32>) -> vec3<f32> {
var f_1: vec2<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var d_5: vec2<f32>;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: i32;
var param_146: i32;
var g_1: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var phi_6567_: vec2<f32>;
var phi_6571_: f32;
var phi_6570_: f32;
var phi_6569_: f32;
var phi_6568_: f32;
let _e531 = (*q_5);
let _e532 = floor(_e531);
let _e533 = (*q_5);
f_1 = (_e533 - _e532);
param_129 = ((_e532 - (floor((_e532 / vec2<f32>(97f, 97f))) * vec2<f32>(97f, 97f))) + vec2<f32>(4.3f, 4.3f));
let _e540 = hash21_f((&param_129));
let _e544 = fract((_e540 * 7.77f));
if (fract((_e540 * 31f)) < 0.5f) {
let _e548 = f_1;
phi_6567_ = _e548;
} else {
let _e550 = f_1[1u];
let _e552 = f_1[0u];
phi_6567_ = vec2<f32>(_e550, (1f - _e552));
}
let _e556 = phi_6567_;
f_1 = _e556;
if (_e544 < 0.2f) {
let _e558 = (*pw_1);
let _e561 = f_1[0u];
let _e563 = f_1[1u];
param_130 = -(_e558);
let _e565 = (*pw_1);
param_131 = _e565;
param_132 = (_e561 - _e563);
let _e566 = bcUp_f((&param_130), (&param_131), (&param_132));
phi_6568_ = _e566;
} else {
if (_e544 < 0.4f) {
let _e568 = (*pw_1);
let _e570 = (*pw_1);
let _e573 = f_1[0u];
param_133 = (0.2f - _e568);
param_134 = (0.3f + _e570);
param_135 = abs((fract((_e573 * 5f)) - 0.5f));
let _e578 = bcUp_f((&param_133), (&param_134), (&param_135));
phi_6569_ = _e578;
} else {
if (_e544 < 0.55f) {
let _e580 = f_1;
let _e584 = (*pw_1);
let _e586 = (*pw_1);
param_136 = (0.24f + _e584);
param_137 = (0.2f - _e586);
param_138 = length((fract((_e580 * 5f)) - vec2<f32>(0.5f, 0.5f)));
let _e589 = bcUp_f((&param_136), (&param_137), (&param_138));
phi_6570_ = _e589;
} else {
phi_6571_ = 0f;
if (_e544 < 0.75f) {
let _e591 = f_1;
param_139 = 0.2f;
param_140 = 0.3f;
param_141 = abs((fract((_e591 * 3f)) - vec2<f32>(0.5f, 0.5f)));
let _e596 = bcUp_ff((&param_139), (&param_140), (&param_141));
d_5 = _e596;
let _e598 = d_5[0u];
let _e600 = d_5[1u];
phi_6571_ = (0.5f * (_e598 + _e600));
}
let _e604 = phi_6571_;
phi_6570_ = _e604;
}
let _e606 = phi_6570_;
phi_6569_ = _e606;
}
let _e608 = phi_6569_;
phi_6568_ = _e608;
}
let _e610 = phi_6568_;
param_142 = 0.08f;
param_143 = 0.3f;
let _e611 = (*pw_1);
param_144 = _e611;
let _e612 = bcUp_f((&param_142), (&param_143), (&param_144));
param_145 = i32((_e540 * 4.99f));
let _e616 = bcKind_f((&param_145));
param_146 = i32((fract((_e540 * 17.31f)) * 4.99f));
let _e619 = bcKind_f((&param_146));
let _e622 = f_1;
g_1 = min(_e622, (vec2<f32>(1f, 1f) - _e622));
let _e626 = g_1[0u];
let _e628 = g_1[1u];
let _e629 = min(_e626, _e628);
param_147 = 0f;
param_148 = 0.07f;
param_149 = _e629;
let _e630 = bcUp_f((&param_147), (&param_148), (&param_149));
param_150 = 0.022f;
param_151 = 0.008f;
param_152 = abs((_e629 - 0.1f));
let _e636 = bcUp_f((&param_150), (&param_151), (&param_152));
let _e639 = f_1[0u];
let _e641 = f_1[1u];
param_153 = 0.1f;
param_154 = 0.03f;
let _e647 = (*pw_1);
param_155 = _e647;
let _e648 = bcUp_f((&param_153), (&param_154), (&param_155));
return mix((mix(_e616, _e619, vec3(mix(_e610, 0.4f, _e612))) * (0.45f + (0.55f * _e630))), vec3<f32>(0.78f, 0.72f, 0.6f), vec3((((0.7f * _e636) * step(0.45f, fract(((_e639 + _e641) * 8f)))) * _e648)));
}
fn bcHems_f(x_4: ptr<function, f32>) -> vec4<f32> {
var param_156: f32;
var param_157: f32;
let _e502 = (*x_4);
param_156 = ((_e502 * 0.83f) - 1f);
let _e505 = bcS_f((&param_156));
let _e506 = (*x_4);
param_157 = ((_e506 * 1.9f) - 2f);
let _e509 = bcS_f((&param_157));
let _e514 = bcPull;
return vec4<f32>((((2.55f + (0.34f * _e505)) + (0.1f * _e509)) - _e514), ((4.05f - (0.42f * _e505)) + (0.16f * _e509)), ((5.95f + (0.4f * _e509)) - (0.2f * _e505)), (8.25f + (0.1f * _e505)));
}
fn band_f(x_5: ptr<function, f32>) -> f32 {
let _e500 = (*x_5);
let _e502 = (clamp(_e500, 0f, 1f) * 15f);
let _e504 = i32(floor(_e502));
let _e507 = given.uBands[_e504];
let _e512 = given.uBands[min((_e504 + 1i), 15i)];
return mix(_e507, _e512, fract(_e502));
}
fn bcFan_f(q_6: ptr<function, vec2<f32>>, n_4: ptr<function, f32>) -> f32 {
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
let _e509 = (*q_6)[0u];
let _e511 = (*q_6)[1u];
let _e516 = (((_e509 / (0.8f + (0.38f * _e511))) + 1f) * 8f);
param_158 = ((_e516 - 0.5f) * 0.06666667f);
let _e519 = band_f((&param_158));
let _e522 = (*n_4);
param_159 = 0.5f;
param_160 = 0f;
param_161 = abs((fract((_e516 + (1.5f * _e522))) - 0.5f));
let _e528 = bcUp_f((&param_159), (&param_160), (&param_161));
param_162 = 0.2f;
param_163 = 0.7f;
let _e530 = (*n_4);
param_164 = _e530;
let _e531 = bcUp_f((&param_162), (&param_163), (&param_164));
return (((0.01f + (0.06f * _e519)) * _e528) * _e531);
}
fn bcUp_ffff(a_4: ptr<function, f32>, b_3: ptr<function, f32>, x_6: ptr<function, vec4<f32>>) -> vec4<f32> {
let _e502 = (*x_6);
let _e503 = (*a_4);
let _e506 = (*b_3);
let _e507 = (*a_4);
(*x_6) = clamp(((_e502 - vec4(_e503)) / vec4((_e506 - _e507))), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e512 = (*x_6);
let _e513 = (*x_6);
let _e515 = (*x_6);
return ((_e512 * _e513) * (vec4<f32>(3f, 3f, 3f, 3f) - (_e515 * 2f)));
}
fn bcThick_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: vec4<f32>;
var param_169: vec2<f32>;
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
var param_180: f32;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
let _e523 = (*q_7)[1u];
let _e525 = (*q_7)[0u];
param_165 = _e525;
let _e526 = bcHems_f((&param_165));
param_166 = 0f;
param_167 = 0.06f;
param_168 = (vec4(_e523) - _e526);
let _e529 = bcUp_ffff((&param_166), (&param_167), (&param_168));
let _e530 = (*q_7);
param_169 = ((_e530 * vec2<f32>(1.9f, 2.6f)) + vec2<f32>(11f, 11f));
let _e533 = noise_f((&param_169));
let _e534 = bcWide;
let _e536 = (*q_7)[0u];
let _e537 = (*q_7)[1u];
param_170 = _e537;
let _e538 = bcPath_f((&param_170));
let _e541 = ((_e534 * 0.17f) - abs((_e536 - _e538)));
param_171 = 0.03f;
param_172 = 0f;
param_173 = _e541;
let _e544 = bcUp_f((&param_171), (&param_172), (&param_173));
let _e546 = (*q_7)[1u];
param_174 = _e546;
let _e547 = bcFoldEdge_f((&param_174));
let _e548 = (*q_7)[0u];
param_175 = -0.02f;
param_176 = 0.03f;
param_177 = (_e547 - _e548);
let _e550 = bcUp_f((&param_175), (&param_176), (&param_177));
param_178 = 3.6f;
param_179 = 2.9f;
let _e552 = (*q_7)[1u];
param_180 = _e552;
let _e553 = bcUp_f((&param_178), (&param_179), (&param_180));
let _e558 = (*q_7);
param_181 = _e558;
param_182 = _e533;
let _e559 = bcFan_f((&param_181), (&param_182));
param_183 = 0f;
param_184 = 0.05f;
param_185 = _e541;
let _e562 = bcUp_f((&param_183), (&param_184), (&param_185));
let _e565 = bcPat;
let _e566 = (*q_7);
let _e567 = bcPatAt;
param_186 = ((_e566 - _e567) * 3.4f);
let _e570 = bcBlob_f((&param_186));
return (((((((0.06f * dot(_e529, vec4<f32>(1f, 1f, 1f, 1f))) * _e544) + ((0.06f * _e550) * _e553)) + (0.08f * _e533)) + (1.55f * _e559)) + (0.035f * _e562)) - (_e565 * _e570));
}
fn bcSky_f(w_1: ptr<function, vec2<f32>>, moonX: ptr<function, f32>) -> vec3<f32> {
var param_187: i32;
var param_188: i32;
var param_189: i32;
var param_190: i32;
var param_191: i32;
var param_192: i32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: i32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var phi_6574_: vec3<f32>;
var phi_6573_: i32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
param_187 = 1i;
let _e533 = bcKind_f((&param_187));
param_188 = 1i;
let _e536 = bcKind_f((&param_188));
let _e539 = bcNight;
param_189 = 1i;
let _e542 = bcKind_f((&param_189));
let _e545 = bcDay;
let _e547 = mix(mix(((_e533 * 0.9f) + vec3<f32>(0.12f, 0.06f, 0.02f)), ((_e536 * 0.16f) + vec3<f32>(0.01f, 0.015f, 0.03f)), vec3(_e539)), ((_e542 * 0.5f) + vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(_e545));
param_190 = 0i;
let _e548 = bcKind_f((&param_190));
param_191 = 0i;
let _e550 = bcKind_f((&param_191));
let _e553 = bcNight;
param_192 = 0i;
let _e556 = bcKind_f((&param_192));
let _e559 = bcDay;
let _e563 = (*w_1)[1u];
let _e564 = (_e563 - 0.8f);
param_193 = 0f;
param_194 = 5f;
param_195 = _e564;
let _e565 = bcUp_f((&param_193), (&param_194), (&param_195));
let _e568 = (*w_1);
let _e569 = (*moonX);
let _e571 = (_e568 - vec2<f32>(_e569, 3.75f));
let _e572 = length(_e571);
let _e573 = bcDay;
let _e582 = given.uPad;
param_196 = (_e571 * 2.2f);
let _e592 = noise_f((&param_196));
param_197 = (_e572 - 0.62f);
param_198 = 0.03f;
let _e597 = bcOn_f((&param_197), (&param_198));
let _e598 = bcDay;
let _e604 = (*w_1);
let _e605 = (_e604 * 2.6f);
param_199 = floor(_e605);
let _e609 = hash21_f((&param_199));
let _e610 = bcNight;
let _e613 = bcDay;
param_200 = (_e609 * 91f);
let _e620 = bcS_f((&param_200));
param_201 = (_e609 * 57f);
let _e622 = bcS_f((&param_201));
param_202 = 0.13f;
param_203 = 0.02f;
param_204 = length(((fract(_e605) - vec2<f32>(0.5f, 0.5f)) + (vec2<f32>(_e620, _e622) * 0.28f)));
let _e627 = bcUp_f((&param_202), (&param_203), (&param_204));
let _e630 = given.uTime;
param_205 = 0.6f;
param_206 = 2.6f;
param_207 = _e564;
let _e638 = bcUp_f((&param_205), (&param_206), (&param_207));
param_208 = 0.5f;
param_209 = 0.9f;
param_210 = _e572;
let _e640 = bcUp_f((&param_208), (&param_209), (&param_210));
phi_6574_ = (mix((mix(_e547, mix(mix((_e548 * 0.5f), ((_e550 * 0.07f) + vec3<f32>(0.002f, 0.004f, 0.012f)), vec3(_e553)), ((_e556 * 0.6f) + vec3<f32>(0.14f, 0.2f, 0.26f)), vec3(_e559)), vec3(_e565)) + (((_e547 + vec3<f32>(0.25f, 0.25f, 0.25f)) * ((0.3f * exp((_e572 * -0.7f))) + ((0.1f * _e582) * exp((_e572 * -0.4f))))) * (1f - (0.75f * _e573)))), (vec3<f32>(1f, 0.95f, 0.82f) * (1.05f - (0.15f * _e592))), vec3((_e597 * (0.95f - (0.3f * _e598))))) + ((((((vec3<f32>(0.8f, 0.85f, 1f) * ((0.35f + (0.65f * _e610)) * (1f - _e613))) * step(0.8f, _e609)) * _e627) * (0.5f + (0.35f * sin(((_e630 * 0.5f) + (_e609 * 60f)))))) * _e638) * _e640));
phi_6573_ = 0i;
loop {
let _e644 = phi_6574_;
let _e646 = phi_6573_;
local_2 = _e644;
if (_e646 < 2i) {
let _e648 = f32(_e646);
let _e652 = (*w_1)[0u];
param_211 = ((_e652 * 0.55f) + (_e648 * 2f));
let _e656 = bcS_f((&param_211));
let _e659 = (*w_1)[0u];
param_212 = (((_e659 * 1.3f) + 1f) + _e648);
let _e663 = bcS_f((&param_212));
let _e665 = (((2.2f - (0.75f * _e648)) + (0.5f * _e656)) + (0.22f * _e663));
param_213 = (2i + _e646);
let _e668 = bcKind_f((&param_213));
let _e669 = bcFill;
let _e671 = bcLight;
let _e679 = (*w_1)[1u];
param_214 = 0.6f;
param_215 = 0f;
param_216 = (_e665 - _e679);
let _e681 = bcUp_f((&param_214), (&param_215), (&param_216));
let _e685 = (*w_1)[1u];
param_217 = (_e685 - _e665);
param_218 = 0.03f;
let _e687 = bcOn_f((&param_217), (&param_218));
local_3 = mix(_e644, (mix((_e547 * 0.75f), (_e668 * ((_e669 * 1.6f) + (_e671 * 0.07f))), vec3((0.45f + (0.25f * _e648)))) * (0.85f + (0.15f * _e681))), vec3(_e687));
continue;
} else {
break;
}
continuing {
let _e695 = local_3;
phi_6574_ = _e695;
phi_6573_ = (_e646 + 1i);
}
}
let _e692 = local_2;
return _e692;
}
fn bcRoom_f(w_2: ptr<function, vec2<f32>>, lit: ptr<function, f32>, wall: ptr<function, vec3<f32>>, pw_2: ptr<function, f32>) -> vec3<f32> {
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var phi_6606_: vec3<f32>;
var phi_6607_: vec3<f32>;
let _e519 = given.uOwn[6i];
let _e520 = (_e519 < 0f);
phi_6606_ = vec3<f32>(0f, 0f, 0f);
if _e520 {
let _e522 = given.uVar;
let _e525 = (*w_2);
param_219 = _e525;
param_220 = select(-1.1f, 2.4f, (_e522 > 0.5f));
let _e526 = bcSky_f((&param_219), (&param_220));
phi_6606_ = _e526;
}
let _e528 = phi_6606_;
if (_e519 < -0.999f) {
return _e528;
}
let _e530 = (*wall);
let _e531 = bcDay;
let _e535 = (*w_2)[0u];
param_221 = (_e535 * 7f);
let _e537 = bcS_f((&param_221));
param_222 = -0.2f;
param_223 = 0.2f;
param_224 = _e537;
let _e538 = bcUp_f((&param_222), (&param_223), (&param_224));
(*wall) = (mix(_e530, vec3<f32>(0.56f, 0.52f, 0.45f), vec3(_e531)) * (0.94f + (0.06f * _e538)));
let _e542 = (*wall);
let _e543 = bcLight;
let _e544 = (*lit);
let _e547 = bcFill;
let _e550 = (*w_2)[0u];
let _e552 = (*w_2)[0u];
let _e557 = (1.75f + (0.45f * exp(((-(_e550) * _e552) * 0.12f))));
let _e558 = (*w_2)[0u];
let _e560 = (abs(_e558) - 4.15f);
let _e562 = (*w_2)[1u];
let _e564 = (*w_2)[0u];
param_225 = max((_e562 - _e557), (abs(_e564) - 4f));
let _e568 = (*pw_2);
param_226 = _e568;
let _e569 = bcOn_f((&param_225), (&param_226));
let _e572 = (*w_2)[1u];
let _e575 = (*w_2)[1u];
param_227 = min(max((abs(_e560) - 0.17f), (_e572 - 2.3f)), (length(vec2<f32>(_e560, (_e575 - 2.5f))) - 0.27f));
let _e581 = (*pw_2);
param_228 = _e581;
let _e582 = bcOn_f((&param_227), (&param_228));
let _e583 = (*w_2)[0u];
let _e585 = (*w_2)[1u];
param_229 = vec2<f32>((_e583 * 1.2f), (_e585 * 14f));
let _e588 = noise_f((&param_229));
let _e591 = (vec3<f32>(0.13f, 0.07f, 0.035f) * (0.75f + (0.5f * _e588)));
let _e592 = bcLight;
let _e593 = (*lit);
let _e596 = bcFill;
let _e599 = bcLight;
let _e601 = (*lit);
let _e604 = (*w_2)[1u];
param_230 = 0.07f;
param_231 = 0f;
param_232 = abs(((_e604 - _e557) + 0.06f));
let _e608 = bcUp_f((&param_230), (&param_231), (&param_232));
let _e613 = bcLight;
let _e614 = (*lit);
let _e617 = given.uVar;
let _e626 = bcFill;
let _e630 = mix(mix((_e542 * (((_e543 * _e544) * 0.5f) + _e547)), ((_e591 * (((_e592 * _e593) * 0.6f) + _e596)) + ((((_e591 * _e599) * _e601) * 2f) * _e608)), vec3(_e569)), (_e591 * ((_e613 * ((_e614 * 0.4f) + (0.5f * clamp((0.3f + (_e560 * (2.5f - (6.5f * _e617)))), 0f, 1f)))) + _e626)), vec3(_e582));
if _e520 {
phi_6607_ = mix(_e630, _e528, vec3(clamp(-(_e519), 0f, 1f)));
} else {
phi_6607_ = _e630;
}
let _e636 = phi_6607_;
return _e636;
}
fn bcFall_f(d2_: ptr<function, f32>) -> f32 {
let _e500 = (*d2_);
return (1f / (0.3f + (0.055f * _e500)));
}
fn bcCountry_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_1: vec3<f32>;
var param_233: vec2<f32>;
var seen: vec3<f32>;
var l_1: vec3<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: vec3<f32>;
var param_241: f32;
var q_8: vec2<f32>;
var pr: array<f32, 3>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var n_5: vec3<f32>;
var param_244: f32;
var ds: vec4<f32>;
var param_245: f32;
var param_246: i32;
var param_247: i32;
var param_248: f32;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: f32;
var lines: vec2<f32>;
var param_253: f32;
var param_254: f32;
var param_255: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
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
var param_272: i32;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var at_3: vec3<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: vec3<f32>;
var param_289: f32;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var g_2: vec2<f32>;
var param_297: vec2<f32>;
var f_2: vec4<f32>;
var param_298: f32;
var param_299: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: vec3<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var phi_2677_: bool;
var phi_6611_: f32;
var phi_6673_: f32;
var phi_6665_: f32;
var phi_6657_: f32;
var phi_6646_: f32;
var phi_6629_: f32;
var phi_6624_: f32;
var phi_6619_: f32;
var phi_6614_: f32;
var phi_6612_: i32;
var phi_6610_: f32;
var phi_6609_: i32;
var phi_6861_: f32;
var phi_2726_: bool;
var phi_2727_: bool;
var phi_6635_: f32;
var phi_6905_: i32;
var phi_6920_: f32;
var phi_6915_: f32;
var phi_6910_: f32;
var phi_6640_: f32;
var phi_6927_: f32;
var phi_6870_: f32;
var phi_6928_: f32;
var phi_6926_: f32;
var phi_6925_: f32;
var phi_6924_: f32;
var phi_6902_: f32;
var phi_6864_: f32;
var local_4: f32;
var local_5: f32;
var phi_6687_: i32;
var phi_6776_: f32;
var phi_6735_: f32;
var phi_6715_: vec3<f32>;
var phi_6705_: vec3<f32>;
var phi_6689_: f32;
var phi_6775_: f32;
var phi_6714_: vec3<f32>;
var phi_6704_: vec3<f32>;
var phi_6690_: f32;
var phi_6774_: f32;
var phi_6723_: f32;
var phi_6713_: vec3<f32>;
var phi_6703_: vec3<f32>;
var phi_6694_: f32;
var phi_6786_: f32;
var phi_6773_: f32;
var phi_6722_: f32;
var phi_6712_: vec3<f32>;
var phi_6702_: vec3<f32>;
var phi_6691_: f32;
var phi_6771_: f32;
var phi_6758_: f32;
var phi_6750_: f32;
var phi_6730_: f32;
var phi_6720_: f32;
var phi_6710_: vec3<f32>;
var phi_6700_: vec3<f32>;
var phi_6695_: i32;
var phi_6696_: i32;
var phi_6697_: i32;
var phi_6698_: i32;
var phi_6741_: f32;
var phi_6740_: f32;
var phi_6739_: vec3<f32>;
var phi_6797_: f32;
var phi_6748_: f32;
var phi_6743_: vec3<f32>;
var phi_6796_: f32;
var phi_6747_: f32;
var phi_6744_: vec3<f32>;
var phi_6742_: vec3<f32>;
var phi_6800_: f32;
var phi_6798_: i32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var phi_6804_: vec3<f32>;
var phi_6828_: vec3<f32>;
var phi_6827_: vec3<f32>;
var phi_6825_: f32;
var phi_6822_: i32;
var phi_3717_: bool;
var phi_6891_: f32;
var phi_6832_: vec3<f32>;
var phi_6829_: i32;
var phi_3866_: bool;
var phi_3914_: bool;
var phi_6936_: f32;
var phi_6929_: vec3<f32>;
var phi_6889_: f32;
var phi_6830_: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var phi_6892_: vec3<f32>;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: i32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: f32;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
let _e589 = given.uRes[1u];
let _e591 = (0.89285713f / _e589);
let _e594 = given.uOwn[3i];
let _e597 = given.uOwn[4i];
let _e598 = clamp(_e597, 0f, 1f);
let _e600 = (1f + min(_e597, 0f));
let _e602 = given.uTravel;
let _e607 = given.uTime;
let _e617 = given.uSpace;
bcEye = vec3<f32>(((0.3f * sin((_e602 * 0.021f))) + (0.1f * sin((_e607 * 0.03f)))), ((0.95f + (select(0.3f, 1.7f, (_e594 > 0f)) * _e594)) + (0.05f * _e617)), 0f);
let _e622 = (*p_3)[0u];
let _e625 = (*p_3)[1u];
let _e627 = (0.16f * _e594);
let _e630 = vec3<f32>((_e622 * 0.89285713f), (((_e625 - 0.16f) - _e627) * 0.89285713f), 1f);
rd_1 = _e630;
let _e632 = given.uTone;
let _e637 = given.uPad;
let _e641 = bcNight;
let _e648 = bcDay;
bcLight = mix((((vec3<f32>(1f, 0.64f, (0.24f + (0.2f * _e632))) * (2.9f + (1.2f * _e637))) * (1f - (0.9f * _e641))) * (1f - (0.4f * _e598))), vec3<f32>(2.47f, 2.392f, 2.34f), vec3(_e648));
let _e651 = bcNight;
let _e654 = bcDay;
bcFill = mix(mix(vec3<f32>(0.026f, 0.03f, 0.05f), vec3<f32>(0.028f, 0.04f, 0.085f), vec3(_e651)), vec3<f32>(0.14f, 0.16f, 0.2f), vec3(_e654));
let _e657 = bcDay;
bcLamp = (vec3<f32>(5f, 2.5f, 6f) + (vec3<f32>(0.5f, 2f, -1.5f) * _e657));
let _e660 = bcRel;
let _e662 = ((1.4f * _e660) + 0.06f);
let _e664 = bcEye[1u];
let _e665 = (_e664 > _e662);
phi_2677_ = _e665;
if _e665 {
let _e667 = rd_1[1u];
phi_2677_ = (_e667 < 0f);
}
let _e670 = phi_2677_;
phi_6611_ = 0.8f;
if _e670 {
let _e671 = bcEye[1u];
let _e674 = rd_1[1u];
phi_6611_ = max(0.8f, ((_e662 - _e671) / _e674));
}
let _e678 = phi_6611_;
phi_6673_ = 0f;
phi_6665_ = 0f;
phi_6657_ = 0f;
phi_6646_ = 1f;
phi_6629_ = 0f;
phi_6624_ = 1f;
phi_6619_ = 0.8f;
phi_6614_ = -1f;
phi_6612_ = 0i;
phi_6610_ = _e678;
phi_6609_ = 0i;
phi_6861_ = 0f;
loop {
let _e680 = phi_6673_;
let _e682 = phi_6665_;
let _e684 = phi_6657_;
let _e686 = phi_6646_;
let _e688 = phi_6629_;
let _e690 = phi_6624_;
let _e692 = phi_6619_;
let _e694 = phi_6614_;
let _e696 = phi_6612_;
let _e698 = phi_6610_;
let _e700 = phi_6609_;
let _e702 = phi_6861_;
local_4 = _e694;
local_5 = _e694;
local_9 = _e682;
local_10 = _e702;
local_11 = _e702;
local_12 = _e682;
if (_e700 < 30i) {
let _e705 = given.uVar;
let _e710 = (((_e705 > 0.5f) || (_e698 > 10.6f)) || (_e696 > 3i));
phi_2727_ = _e710;
if !(_e710) {
let _e712 = bcEye[1u];
let _e714 = rd_1[1u];
let _e717 = ((_e712 + (_e714 * _e698)) > _e662);
phi_2726_ = _e717;
if _e717 {
let _e718 = rd_1[1u];
phi_2726_ = (_e718 > 0f);
}
let _e721 = phi_2726_;
phi_2727_ = _e721;
}
let _e723 = phi_2727_;
if _e723 {
break;
}
if (_e694 < 0f) {
phi_6635_ = _e698;
} else {
phi_6635_ = mix(_e692, _e694, clamp((_e690 / max((_e690 - _e688), 0.00001f)), 0.1f, 0.9f));
}
let _e731 = phi_6635_;
let _e732 = bcEye[1u];
let _e734 = rd_1[1u];
let _e737 = bcEye;
param_233 = (_e737.xz + (_e630.xz * _e731));
let _e742 = bcH_f((&param_233));
let _e743 = ((_e732 + (_e734 * _e731)) - _e742);
let _e744 = (_e743 < 0f);
phi_6905_ = _e696;
if (_e744 || (_e694 > 0f)) {
phi_6905_ = (_e696 + 1i);
}
let _e749 = phi_6905_;
local_21 = _e749;
if _e744 {
phi_6920_ = _e743;
phi_6915_ = _e690;
phi_6910_ = _e692;
phi_6640_ = _e731;
} else {
phi_6920_ = _e688;
phi_6915_ = _e743;
phi_6910_ = _e731;
phi_6640_ = _e694;
}
let _e751 = phi_6920_;
let _e753 = phi_6915_;
let _e755 = phi_6910_;
let _e757 = phi_6640_;
local_17 = _e751;
local_18 = _e753;
local_19 = _e755;
local_20 = _e757;
phi_6928_ = _e680;
phi_6926_ = _e682;
phi_6925_ = _e684;
phi_6924_ = _e686;
phi_6902_ = _e698;
phi_6864_ = _e702;
if (_e757 < 0f) {
let _e762 = (1f - (_e686 / (0.012f + (0.006f * _e698))));
phi_6927_ = _e682;
phi_6870_ = _e702;
if (((_e743 > _e686) && (_e684 > 0.5f)) && (_e762 > _e682)) {
phi_6927_ = _e762;
phi_6870_ = (_e698 - _e680);
}
let _e770 = phi_6927_;
let _e772 = phi_6870_;
let _e780 = max((_e743 * 0.85f), ((0.012f + (0.0024f * f32(_e700))) * _e698));
phi_6928_ = _e780;
phi_6926_ = _e770;
phi_6925_ = select(0f, 1f, (_e743 < _e686));
phi_6924_ = _e743;
phi_6902_ = (_e698 + _e780);
phi_6864_ = _e772;
}
let _e783 = phi_6928_;
let _e785 = phi_6926_;
let _e787 = phi_6925_;
let _e789 = phi_6924_;
let _e791 = phi_6902_;
let _e793 = phi_6864_;
local_13 = _e783;
local_14 = _e785;
local_15 = _e787;
local_16 = _e789;
local_22 = _e791;
local_23 = _e793;
continue;
} else {
break;
}
continuing {
let _e1533 = local_13;
phi_6673_ = _e1533;
let _e1536 = local_14;
phi_6665_ = _e1536;
let _e1539 = local_15;
phi_6657_ = _e1539;
let _e1542 = local_16;
phi_6646_ = _e1542;
let _e1545 = local_17;
phi_6629_ = _e1545;
let _e1548 = local_18;
phi_6624_ = _e1548;
let _e1551 = local_19;
phi_6619_ = _e1551;
let _e1554 = local_20;
phi_6614_ = _e1554;
let _e1557 = local_21;
phi_6612_ = _e1557;
let _e1560 = local_22;
phi_6610_ = _e1560;
phi_6609_ = (_e700 + 1i);
let _e1564 = local_23;
phi_6861_ = _e1564;
}
}
let _e796 = local_4;
let _e799 = local_5;
let _e800 = select(10.6f, _e799, (_e796 > 0f));
let _e801 = bcEye;
let _e803 = (_e801 + (_e630 * _e800));
seen = _e803;
if (_e800 >= 10.6f) {
let _e805 = bcLamp;
let _e806 = (_e805 - _e803);
l_1 = _e806;
param_234 = dot(_e806, _e806);
let _e808 = bcFall_f((&param_234));
let _e811 = l_1[1u];
param_235 = -0.3f;
param_236 = 0.4f;
param_237 = (_e811 - (0.06f * length(_e806.xz)));
let _e816 = bcUp_f((&param_235), (&param_236), (&param_237));
param_238 = _e803.xy;
param_239 = ((0.9f * _e808) * (0.6f + (0.9f * _e816)));
param_240 = vec3<f32>(0.2f, 0.17f, 0.12f);
param_241 = (9.464286f / _e589);
let _e822 = bcRoom_f((&param_238), (&param_239), (&param_240), (&param_241));
phi_6828_ = _e822;
} else {
let _e823 = _e803.xz;
q_8 = _e823;
let _e824 = (0.004f * _e800);
phi_6687_ = 0i;
loop {
let _e826 = phi_6687_;
if (_e826 < 3i) {
let _e834 = (_e823 + (vec2<f32>(select(0f, 1f, (_e826 == 1i)), select(0f, 1f, (_e826 == 2i))) * _e824));
param_242 = _e834;
let _e835 = bcH_f((&param_242));
param_243 = _e834;
let _e836 = bcThick_f((&param_243));
pr[_e826] = (_e835 + _e836);
continue;
} else {
break;
}
continuing {
phi_6687_ = (_e826 + 1i);
}
}
let _e841 = pr[0i];
let _e843 = pr[1i];
let _e845 = pr[0i];
let _e847 = pr[2i];
n_5 = normalize(vec3<f32>((_e841 - _e843), _e824, (_e845 - _e847)));
let _e854 = (1f / (1f + ((0.05f * _e800) * _e800)));
let _e855 = (_e800 * _e591);
let _e857 = q_8[0u];
param_244 = _e857;
let _e858 = bcHems_f((&param_244));
let _e860 = q_8[1u];
ds = ((vec4(_e860) - _e858) + vec4<f32>(0.02f, 0.02f, 0.02f, 0.02f));
let _e864 = q_8[0u];
let _e867 = ds[0u];
if (_e867 > 0f) {
let _e869 = ds[0u];
phi_6776_ = _e869;
phi_6735_ = 0f;
phi_6715_ = vec3<f32>(0.72f, 0.6f, 0.4f);
phi_6705_ = vec3<f32>(0.13f, 0.15f, 0.05f);
phi_6689_ = 9f;
} else {
let _e870 = ds[0u];
phi_6776_ = 1000f;
phi_6735_ = 1f;
phi_6715_ = vec3<f32>(0.3f, 0.06f, 0.03f);
phi_6705_ = vec3<f32>(0.5f, 0.4f, 0.27f);
phi_6689_ = -(_e870);
}
let _e873 = phi_6776_;
let _e875 = phi_6735_;
let _e877 = phi_6715_;
let _e879 = phi_6705_;
let _e881 = phi_6689_;
let _e883 = ds[1u];
if (_e883 > 0f) {
let _e885 = ds[1u];
phi_6775_ = _e885;
phi_6714_ = vec3<f32>(0.75f, 0.62f, 0.42f);
phi_6704_ = vec3<f32>(0.38f, 0.115f, 0.05f);
phi_6690_ = _e881;
} else {
let _e886 = ds[1u];
phi_6775_ = _e873;
phi_6714_ = _e877;
phi_6704_ = _e879;
phi_6690_ = min(_e881, -(_e886));
}
let _e890 = phi_6775_;
let _e892 = phi_6714_;
let _e894 = phi_6704_;
let _e896 = phi_6690_;
let _e898 = ds[2u];
if (_e898 > 0f) {
let _e900 = ds[2u];
phi_6774_ = _e900;
phi_6723_ = 0.7f;
phi_6713_ = vec3<f32>(0.13f, 0.15f, 0.06f);
phi_6703_ = vec3<f32>(0.46f, 0.38f, 0.27f);
phi_6694_ = _e896;
} else {
let _e901 = ds[2u];
phi_6774_ = _e890;
phi_6723_ = 0f;
phi_6713_ = _e892;
phi_6703_ = _e894;
phi_6694_ = min(_e896, -(_e901));
}
let _e905 = phi_6774_;
let _e907 = phi_6723_;
let _e909 = phi_6713_;
let _e911 = phi_6703_;
let _e913 = phi_6694_;
let _e915 = ds[3u];
phi_6786_ = 1f;
phi_6773_ = _e905;
phi_6722_ = _e907;
phi_6712_ = _e909;
phi_6702_ = _e911;
if (_e915 > 0f) {
let _e917 = ds[3u];
phi_6786_ = 0.25f;
phi_6773_ = _e917;
phi_6722_ = 0f;
phi_6712_ = vec3<f32>(0.6f, 0.6f, 0.6f);
phi_6702_ = vec3<f32>(0.78f, 0.75f, 0.68f);
}
let _e919 = phi_6786_;
let _e921 = phi_6773_;
let _e923 = phi_6722_;
let _e925 = phi_6712_;
let _e927 = phi_6702_;
let _e928 = q_8[1u];
if (_e928 < 3.5f) {
let _e930 = q_8[1u];
param_245 = _e930;
let _e931 = bcFoldEdge_f((&param_245));
let _e932 = q_8[0u];
phi_6691_ = (_e931 - _e932);
} else {
phi_6691_ = -9f;
}
let _e935 = phi_6691_;
let _e936 = (_e935 > 0f);
if _e936 {
let _e938 = q_8[1u];
phi_6771_ = (_e935 + 0.02f);
phi_6758_ = (_e938 * 5.6f);
phi_6750_ = 9f;
phi_6730_ = 0.6f;
phi_6720_ = 1f;
phi_6710_ = vec3<f32>(0.78f, 0.6f, 0.36f);
phi_6700_ = vec3<f32>(0.045f, 0.085f, 0.07f);
} else {
phi_6771_ = _e921;
phi_6758_ = (_e864 * 5.6f);
phi_6750_ = min(_e913, -(_e935));
phi_6730_ = _e875;
phi_6720_ = _e923;
phi_6710_ = _e925;
phi_6700_ = _e927;
}
let _e943 = phi_6771_;
let _e945 = phi_6758_;
let _e947 = phi_6750_;
let _e949 = phi_6730_;
let _e951 = phi_6720_;
let _e953 = phi_6710_;
let _e955 = phi_6700_;
let _e956 = q_8[0u];
let _e958 = seen[1u];
let _e961 = q_8[1u];
let _e965 = given.uOwn[6i];
let _e969 = given.uOwn[7i];
let _e973 = clamp((4f * max(abs(_e965), abs(_e969))), 0f, 1f);
phi_6796_ = _e949;
phi_6747_ = _e951;
phi_6744_ = _e953;
phi_6742_ = _e955;
if (_e973 > 0f) {
if _e936 {
phi_6698_ = 0i;
} else {
let _e975 = ds[3u];
if (_e975 > 0f) {
phi_6697_ = 4i;
} else {
let _e977 = ds[2u];
if (_e977 > 0f) {
phi_6696_ = 1i;
} else {
let _e979 = ds[1u];
if (_e979 > 0f) {
phi_6695_ = 3i;
} else {
let _e981 = ds[0u];
phi_6695_ = select(1i, 2i, (_e981 > 0f));
}
let _e985 = phi_6695_;
phi_6696_ = _e985;
}
let _e987 = phi_6696_;
phi_6697_ = _e987;
}
let _e989 = phi_6697_;
phi_6698_ = _e989;
}
let _e991 = phi_6698_;
let _e992 = f32(_e991);
param_246 = _e991;
let _e993 = bcKind_f((&param_246));
let _e995 = mix(_e955, _e993, vec3(_e973));
param_247 = select(1i, 3i, (_e991 == 1i));
let _e998 = bcKind_f((&param_247));
param_248 = (0.45f * _e992);
let _e1003 = rot_f((&param_248));
let _e1007 = ((_e1003 * vec2<f32>((_e956 - (0.8f * _e958)), _e961)) + vec2((_e992 * 3.1f)));
phi_6741_ = _e949;
phi_6740_ = _e951;
phi_6739_ = _e995;
if (_e965 > 0f) {
param_249 = (_e1007 * 2.3f);
param_250 = (_e855 * 9.2f);
let _e1012 = bcPatch_f((&param_249), (&param_250));
let _e1013 = clamp(_e965, 0f, 1f);
let _e1016 = (1f - _e1013);
phi_6741_ = (_e949 * _e1016);
phi_6740_ = (_e951 * _e1016);
phi_6739_ = mix(_e995, _e1012, vec3(_e1013));
}
let _e1020 = phi_6741_;
let _e1022 = phi_6740_;
let _e1024 = phi_6739_;
phi_6797_ = _e1020;
phi_6748_ = _e1022;
phi_6743_ = _e1024;
if (_e969 > 0f) {
param_251 = (_e1007 * 4.6f);
param_252 = (_e855 * 6f);
let _e1028 = bcKnit_f((&param_251), (&param_252));
let _e1030 = clamp(_e969, 0f, 1f);
let _e1033 = (1f - _e1030);
phi_6797_ = (_e1020 * _e1033);
phi_6748_ = (_e1022 * _e1033);
phi_6743_ = (_e1024 * mix(1f, (_e1028 * 1.15f), _e1030));
}
let _e1037 = phi_6797_;
let _e1039 = phi_6748_;
let _e1041 = phi_6743_;
phi_6796_ = _e1037;
phi_6747_ = _e1039;
phi_6744_ = mix(_e953, _e998, vec3((0.7f * _e973)));
phi_6742_ = _e1041;
}
let _e1043 = phi_6796_;
let _e1045 = phi_6747_;
let _e1047 = phi_6744_;
let _e1049 = phi_6742_;
let _e1050 = q_8[0u];
let _e1051 = seen[1u];
let _e1054 = q_8[1u];
let _e1061 = (abs((fract(((vec2<f32>((_e1050 - (0.8f * _e1051)), _e1054) * 1.7f) + vec2<f32>(0.2f, 0.2f))) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>(0.58823526f, 0.58823526f));
lines = _e1061;
param_253 = (0.022f + _e855);
param_254 = (0.022f - _e855);
param_255 = abs((_e1061 - vec2<f32>(0.06f, 0.06f)));
let _e1066 = bcUp_ff((&param_253), (&param_254), (&param_255));
lines = _e1066;
let _e1068 = lines[1u];
let _e1071 = lines[1u];
let _e1078 = lines[0u];
let _e1079 = lines[1u];
let _e1083 = mix(_e1049, (_e1047 * vec3<f32>(0.6f, (0.6f - (0.4f * _e1068)), (0.6f - (0.45f * _e1071)))), vec3(((_e1045 * 0.35f) * (_e1078 + _e1079))));
let _e1084 = dot(_e1083, vec3<f32>(0.3f, 0.6f, 0.1f));
let _e1090 = given.uOwn[2i];
let _e1094 = mix(_e1083, (vec3<f32>(0.62f, 0.55f, 0.44f) * (0.5f + (0.8f * _e1084))), vec3(clamp(-(_e1090), 0f, 1f)));
param_256 = 0.09f;
param_257 = 0f;
param_258 = _e947;
let _e1104 = bcUp_f((&param_256), (&param_257), (&param_258));
let _e1108 = q_8[0u];
let _e1109 = q_8[1u];
param_259 = _e1109;
let _e1110 = bcPath_f((&param_259));
let _e1113 = bcWide;
param_260 = (abs((_e1108 - _e1110)) - (_e1113 * 0.17f));
param_261 = _e855;
let _e1116 = bcOn_f((&param_260), (&param_261));
let _e1117 = bcWide;
let _e1120 = (_e1116 * clamp((_e1117 * 9f), 0f, 1f));
param_262 = (_e823 * vec2<f32>(90f, 60f));
let _e1122 = noise_f((&param_262));
param_263 = (_e823 * 9f);
let _e1124 = noise_f((&param_263));
param_264 = _e943;
param_265 = (_e945 + (0.2f * _e1124));
let _e1127 = bcStitch_f((&param_264), (&param_265));
param_266 = _e855;
param_267 = (-0.01f - _e855);
param_268 = _e1127;
let _e1130 = bcUp_f((&param_266), (&param_267), (&param_268));
let _e1131 = (1f - _e1120);
let _e1132 = (_e1130 * _e1131);
let _e1137 = (_e919 * (_e1131 * (1f - (0.85f * clamp(_e969, 0f, 1f)))));
let _e1138 = (1f - _e1132);
param_269 = 0.03f;
param_270 = 0f;
param_271 = _e1127;
let _e1143 = bcUp_f((&param_269), (&param_270), (&param_271));
param_272 = 4i;
let _e1148 = bcKind_f((&param_272));
param_273 = _e823;
let _e1154 = bcDyeAt_f((&param_273));
param_274 = _e823;
let _e1161 = bcBone_f((&param_274));
param_275 = 0.02f;
param_276 = 0.006f;
param_277 = _e855;
let _e1163 = bcUp_f((&param_275), (&param_276), (&param_277));
let _e1167 = n_5;
let _e1169 = (_e1122 - 0.5f);
let _e1170 = (_e1124 - 0.5f);
let _e1174 = given.uTexture;
n_5 = normalize((_e1167 + ((vec3<f32>(_e1169, 0f, _e1170) * (_e1137 * _e854)) * (0.5f + (0.5f * _e1174)))));
let _e1186 = (((mix((mix((mix(_e1094, (mix(mix(_e1094.zyx, _e1094.yzx, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e1084), vec3<f32>(0.3f, 0.3f, 0.3f)) + vec3<f32>(0.03f, 0.012f, 0.042f)), vec3(clamp(_e1090, 0f, 1f))) * (1f - (0.55f * _e1104))), _e1047, vec3(_e1132)) * (1f - ((0.4f * _e1143) * _e1138))), mix(vec3<f32>(0.06f, 0.12f, 0.3f), (_e1148 * 0.7f), vec3(_e973)), vec3(_e1120)) * mix(vec3<f32>(1f, 1f, 1f), _e1154, vec3((1f - (0.6f * _e1132))))) * (1f + ((((_e1043 * (_e1131 * _e1138)) * 0.3f) * _e1161) * _e1163))) * (1f + (_e1137 * (((_e1169 * 0.6f) * _e854) + (0.15f * _e1170)))));
let _e1187 = bcLamp;
let _e1188 = (_e1187 - _e803);
let _e1189 = length(_e1188);
let _e1191 = (_e1188 / vec3(_e1189));
phi_6800_ = 1f;
phi_6798_ = 1i;
loop {
let _e1193 = phi_6800_;
let _e1195 = phi_6798_;
local_6 = _e1193;
local_7 = _e1193;
local_8 = _e1193;
if (_e1195 < 4i) {
let _e1198 = f32((_e1195 * _e1195));
let _e1200 = n_5;
let _e1204 = ((_e803 + (_e1200 * 0.04f)) + (_e1191 * (0.16f * _e1198)));
at_3 = _e1204;
let _e1210 = at_3[1u];
param_278 = _e1204.xz;
let _e1212 = bcH_f((&param_278));
param_279 = ((_e1198 * -0.019199999f) - 0.01f);
param_280 = ((_e1198 * 0.016f) + 0.02f);
param_281 = (_e1210 - _e1212);
let _e1214 = bcUp_f((&param_279), (&param_280), (&param_281));
local_24 = min(_e1193, _e1214);
continue;
} else {
break;
}
continuing {
let _e1627 = local_24;
phi_6800_ = _e1627;
phi_6798_ = (_e1195 + 1i);
}
}
let _e1218 = -(normalize(_e630));
let _e1219 = bcLight;
param_282 = (_e1189 * _e1189);
let _e1221 = bcFall_f((&param_282));
let _e1222 = (_e1219 * _e1221);
let _e1223 = n_5;
let _e1230 = local_6;
let _e1232 = bcFill;
let _e1234 = n_5[1u];
let _e1242 = (1f - clamp(dot(_e1223, _e1218), 0f, 1f));
let _e1249 = local_7;
let _e1258 = ((_e1186 * (((_e1222 * clamp(((dot(_e1223, _e1191) + 0.2f) * 0.8333333f), 0f, 1f)) * _e1230) + (_e1232 * (0.65f + (0.5f * _e1234))))) + ((((((_e1186 * _e1222) * (_e1242 * (_e1242 * _e1242))) * _e1137) * (0.3f + (0.7f * _e1249))) * (0.4f + (0.8f * _e1174))) * (0.5f + _e1122)));
phi_6804_ = _e1258;
if (_e1120 > 0f) {
let _e1260 = n_5;
let _e1264 = clamp(dot(_e1260, normalize((_e1191 + _e1218))), 0f, 1f);
let _e1268 = local_8;
let _e1277 = q_8[1u];
param_283 = _e1277;
let _e1278 = bcGleam_f((&param_283));
phi_6804_ = (_e1258 + ((((vec3<f32>(0.5f, 0.65f, 1f) * _e1120) * _e1222) * (0.2f + (0.8f * _e1268))) * (((0.25f * pow(_e1264, 12f)) + (0.9f * pow(_e1264, 60f))) + (0.5f * _e1278))));
}
let _e1284 = phi_6804_;
let _e1288 = given.uKeys;
let _e1291 = given.uCue;
let _e1297 = bcNight;
param_284 = ((_e823 - vec2<f32>(1.2f, 4.6f)) * 2.5f);
let _e1302 = bcBlob_f((&param_284));
phi_6828_ = ((_e1284 + (((_e1047 * _e1132) * vec3<f32>(1f, 0.6f, 0.25f)) * ((0.8f * _e1288) + (0.7f * _e1291)))) + (((_e1186 * vec3<f32>(1f, 0.5f, 0.15f)) * (0.5f + _e1297)) * _e1302));
}
let _e1306 = phi_6828_;
let _e1308 = given.uMic;
let _e1311 = bcNight;
phi_6827_ = _e1306;
phi_6825_ = _e800;
phi_6822_ = 0i;
loop {
let _e1315 = phi_6827_;
let _e1317 = phi_6825_;
let _e1319 = phi_6822_;
local_27 = _e1317;
local_28 = _e1315;
local_29 = _e1317;
local_31 = _e1315;
if (_e1319 < 4i) {
let _e1322 = given.uVar;
let _e1323 = (_e1322 > 0.5f);
phi_3717_ = _e1323;
if !(_e1323) {
phi_3717_ = ((_e1319 > 0i) && (_e598 <= 0f));
}
let _e1329 = phi_3717_;
if _e1329 {
break;
}
let _e1332 = table_0[_e1319][2u];
let _e1338 = table_0[_e1319];
param_285 = _e1338.xy;
param_286 = (_e1332 * max(select(_e598, _e600, (_e1319 == 0i)), 0.01f));
let _e1342 = table_0[_e1319][3u];
param_287 = _e1342;
param_288 = _e630;
param_289 = _e1317;
param_290 = (((1.5f + (0.6f * _e1308)) + _e1311) + _e598);
param_291 = _e1315;
let _e1343 = bcHouse_f((&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290), (&param_291));
let _e1344 = param_291;
local_25 = _e1344;
local_26 = _e1343;
continue;
} else {
break;
}
continuing {
let _e1636 = local_25;
phi_6827_ = _e1636;
let _e1639 = local_26;
phi_6825_ = _e1639;
phi_6822_ = (_e1319 + 1i);
}
}
let _e1348 = given.uOwn[7i];
let _e1655 = local_29;
phi_6889_ = _e1655;
let _e1660 = local_31;
phi_6830_ = _e1660;
if (_e1348 < 0f) {
let _e1644 = local_27;
phi_6891_ = _e1644;
let _e1647 = local_28;
phi_6832_ = _e1647;
phi_6829_ = 0i;
loop {
let _e1351 = phi_6891_;
let _e1353 = phi_6832_;
let _e1355 = phi_6829_;
local_30 = _e1351;
local_32 = _e1353;
if (_e1355 < 16i) {
let _e1357 = f32(_e1355);
let _e1359 = (7f - (0.3f * _e1357));
param_292 = (_e1357 + 2.3f);
let _e1361 = hash11_f((&param_292));
let _e1368 = ((fract(((_e1357 * 0.618f) + 0.13f)) - 0.5f) * (1.6f + (0.95f * _e1359)));
let _e1374 = ((0.3f + (0.36f * _e1361)) * max(clamp(-(_e1348), 0f, 1f), 0.01f));
param_293 = _e1359;
let _e1375 = bcPath_f((&param_293));
let _e1376 = (_e1368 - _e1375);
param_294 = 0.5f;
param_295 = 0.2f;
param_296 = abs(_e1376);
let _e1378 = bcUp_f((&param_294), (&param_295), (&param_296));
let _e1382 = bcWide;
let _e1384 = (_e1368 + ((_e1378 * select(0.4f, -0.4f, (_e1376 < 0f))) * _e1382));
let _e1386 = bcEye[0u];
let _e1388 = rd_1[0u];
let _e1392 = bcEye[1u];
let _e1394 = rd_1[1u];
g_2 = vec2<f32>(((_e1386 + (_e1388 * _e1359)) - _e1384), (_e1392 + (_e1394 * _e1359)));
let _e1399 = (_e1359 > (_e1351 + 0.02f));
phi_3866_ = _e1399;
if !(_e1399) {
let _e1402 = g_2[0u];
phi_3866_ = (abs(_e1402) > (0.4f * _e1374));
}
let _e1407 = phi_3866_;
if _e1407 {
phi_6936_ = _e1351;
phi_6929_ = _e1353;
continue;
}
param_297 = vec2<f32>(_e1384, _e1359);
let _e1409 = bcH_f((&param_297));
let _e1411 = g_2[1u];
g_2[1u] = (_e1411 - _e1409);
let _e1413 = g_2;
g_2 = (_e1413 / vec2(_e1374));
let _e1416 = g_2[1u];
let _e1418 = g_2[1u];
let _e1425 = given.uTexture;
let _e1429 = g_2[0u];
g_2[0u] = (_e1429 + ((((0.04f * _e1416) * _e1418) * sin(((_e607 * 0.35f) + _e1357))) * (0.4f + _e1425)));
let _e1431 = g_2[1u];
let _e1432 = (_e1431 < -0.1f);
phi_3914_ = _e1432;
if !(_e1432) {
let _e1434 = g_2[1u];
phi_3914_ = (_e1434 > 1.05f);
}
let _e1437 = phi_3914_;
if _e1437 {
phi_6936_ = _e1351;
phi_6929_ = _e1353;
continue;
}
let _e1438 = bcLamp;
let _e1440 = (_e1438 - vec3<f32>(_e1384, 1f, _e1359));
let _e1443 = bcLight;
param_298 = dot(_e1440, _e1440);
let _e1445 = bcFall_f((&param_298));
let _e1447 = g_2;
param_299 = _e1447;
param_300 = ((_e1359 * _e591) / _e1374);
param_301 = _e1357;
param_302 = 1f;
param_303 = (_e1443 * _e1445);
let _e1448 = bcFir_f((&param_299), (&param_300), (&param_301), (&param_302), (&param_303));
f_2 = _e1448;
let _e1451 = f_2[3u];
let _e1454 = f_2[3u];
phi_6936_ = select(_e1351, _e1359, (_e1454 > 0.5f));
phi_6929_ = mix(_e1353, _e1448.xyz, vec3(_e1451));
continue;
} else {
break;
}
continuing {
let _e1458 = phi_6936_;
let _e1460 = phi_6929_;
phi_6891_ = _e1458;
phi_6832_ = _e1460;
phi_6829_ = (_e1355 + 1i);
}
}
let _e1657 = local_30;
phi_6889_ = _e1657;
let _e1662 = local_32;
phi_6830_ = _e1662;
}
let _e1463 = phi_6889_;
let _e1465 = phi_6830_;
let _e1466 = (*p_3);
let _e1468 = bcEye[0u];
let _e1472 = bcRel;
let _e1474 = bcEye[1u];
let _e1479 = (_e1466 - vec2<f32>((0.29f - (0.22f * _e1468)), ((0.2f + _e627) + (((0.95f * _e1472) - _e1474) * 0.22f))));
let _e1480 = bcNight;
let _e1489 = dot(_e1479, _e1479);
let _e1494 = (_e1465 + (((vec3<f32>(1f, 0.5f, 0.15f) * (((0.05f + (0.1f * _e1480)) + (0.1f * _e1308)) + (0.1f * _e598))) * _e600) * exp((_e1489 * -120f))));
let _e1496 = local_9;
let _e1499 = local_10;
phi_6892_ = _e1494;
if ((_e1496 > 0f) && (_e1499 < _e1463)) {
let _e1502 = bcEye;
let _e1504 = local_11;
let _e1506 = (_e1502 + (_e630 * _e1504));
let _e1507 = bcLamp;
let _e1508 = (_e1507 - _e1506);
param_304 = (_e1506.xz * 60f);
let _e1511 = noise_f((&param_304));
let _e1513 = bcLight;
param_305 = dot(_e1508, _e1508);
let _e1515 = bcFall_f((&param_305));
let _e1517 = bcFill;
let _e1521 = local_12;
phi_6892_ = mix(_e1494, (vec3<f32>(0.4f, 0.25f, 0.14f) * ((_e1513 * _e1515) + _e1517)), vec3(clamp(((_e1521 * (0.3f + _e1511)) * 0.7f), 0f, 1f)));
}
let _e1528 = phi_6892_;
return _e1528;
}
fn bcBoat_f(b_4: ptr<function, vec2<f32>>, px_2: ptr<function, f32>) -> vec4<f32> {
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
let _e516 = (*b_4)[0u];
let _e518 = (*b_4)[1u];
let _e519 = (_e518 - 0.36f);
let _e520 = (_e519 * 1.1764705f);
let _e522 = (_e519 * -1.1764705f);
let _e540 = (*b_4)[1u];
let _e542 = (*b_4)[1u];
param_306 = max((abs((_e516 - 0.025f)) - 0.016f), max((0.2f - _e540), (_e542 - 1.28f)));
let _e546 = (*px_2);
param_307 = _e546;
let _e547 = bcOn_f((&param_306), (&param_307));
param_308 = min(max(max((_e516 + 0.02f), _e522), (-(_e516) - (0.38f * (1f - _e520)))), max(max((0.07f - _e516), _e522), ((_e516 - 0.07f) - (0.3f * (0.85f - _e520)))));
let _e548 = (*px_2);
param_309 = _e548;
let _e549 = bcOn_f((&param_308), (&param_309));
let _e550 = (*b_4)[1u];
let _e555 = (*b_4)[1u];
let _e559 = (*b_4)[1u];
let _e563 = (*b_4)[1u];
param_310 = max(max(((_e550 - 0.24f) - ((0.3f * _e516) * _e516)), -(_e555)), max(((-0.34f - _e516) - (0.25f * _e559)), ((_e516 - 0.28f) - (0.75f * _e563))));
let _e568 = (*px_2);
param_311 = _e568;
let _e569 = bcOn_f((&param_310), (&param_311));
let _e572 = (*b_4)[1u];
param_312 = (0.17f - _e572);
let _e574 = (*px_2);
param_313 = _e574;
let _e575 = bcOn_f((&param_312), (&param_313));
param_314 = -0.4f;
param_315 = 0.5f;
param_316 = _e516;
let _e578 = bcUp_f((&param_314), (&param_315), (&param_316));
let _e583 = bcLight;
param_317 = 0f;
param_318 = 0.06f;
param_319 = _e516;
let _e584 = bcUp_f((&param_317), (&param_318), (&param_319));
let _e588 = bcFill;
let _e590 = (mix(mix(vec3<f32>(0.85f, 0.8f, 0.7f), vec3<f32>(0.3f, 0.19f, 0.11f), vec3(_e547)), (mix(vec3<f32>(0.6f, 0.07f, 0.04f), vec3<f32>(0.75f, 0.7f, 0.6f), vec3(_e575)) * (1f - _e578)), vec3(_e569)) * ((_e583 * (0.75f - (0.5f * _e584))) + _e588));
let _e593 = (*b_4);
return vec4<f32>(_e590.x, _e590.y, _e590.z, (max(_e569, max(_e547, _e549)) * step(length(_e593), 1.5f)));
}
fn bcPanes_f(w_3: ptr<function, vec2<f32>>) -> f32 {
var f_3: vec2<f32>;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
let _e507 = (*w_3);
f_3 = abs((fract(_e507) - vec2<f32>(0.5f, 0.5f)));
param_320 = 0.475f;
param_321 = 0.445f;
let _e512 = f_3[0u];
param_322 = _e512;
let _e513 = bcUp_f((&param_320), (&param_321), (&param_322));
param_323 = 0.475f;
param_324 = 0.445f;
let _e516 = f_3[1u];
param_325 = _e516;
let _e517 = bcUp_f((&param_323), (&param_324), (&param_325));
let _e520 = bcNight;
let _e521 = bcDay;
return mix((0.16f + ((0.84f * _e513) * _e517)), 1f, max(_e520, (0.7f * _e521)));
}
fn bcWeft_f(q_9: ptr<function, vec2<f32>>) -> f32 {
var param_326: vec2<f32>;
var param_327: vec2<f32>;
let _e502 = (*q_9);
param_326 = (_e502 * vec2<f32>(340f, 70f));
let _e504 = noise_f((&param_326));
let _e507 = (*q_9);
param_327 = ((_e507 * vec2<f32>(70f, 340f)) + vec2<f32>(9f, 9f));
let _e510 = noise_f((&param_327));
return ((0.86f + (0.14f * _e504)) + (0.14f * _e510));
}
fn bcCotton_f(alb: ptr<function, vec3<f32>>, at_4: ptr<function, vec2<f32>>, id_1: ptr<function, i32>, pw_3: ptr<function, f32>) -> vec3<f32> {
var param_328: i32;
var param_329: vec2<f32>;
var param_330: f32;
var param_331: vec2<f32>;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
let _e513 = given.uOwn[6i];
let _e517 = given.uOwn[7i];
let _e521 = clamp((4f * max(abs(_e513), abs(_e517))), 0f, 1f);
if (_e521 > 0f) {
let _e523 = (*alb);
let _e524 = (*alb);
let _e525 = (*id_1);
param_328 = _e525;
let _e526 = bcKind_f((&param_328));
(*alb) = mix(_e523, (_e524 * ((_e526 * 1.15f) + vec3<f32>(0.02f, 0.02f, 0.02f))), vec3(_e521));
}
if (_e513 > 0f) {
let _e533 = (*alb);
let _e534 = (*at_4);
let _e536 = (*id_1);
let _e541 = (*pw_3);
param_329 = ((_e534 * 1.7f) + vec2((f32(_e536) * 3f)));
param_330 = (_e541 * 1.7f);
let _e543 = bcPatch_f((&param_329), (&param_330));
(*alb) = mix(_e533, _e543, vec3(clamp(_e513, 0f, 1f)));
}
if (_e517 > 0f) {
let _e548 = (*at_4);
let _e550 = (*pw_3);
param_331 = (_e548 * 5f);
param_332 = (_e550 * 5f);
let _e552 = bcKnit_f((&param_331), (&param_332));
let _e556 = (*alb);
(*alb) = (_e556 * mix(1f, (_e552 * 1.15f), clamp(_e517, 0f, 1f)));
}
let _e559 = (*at_4)[0u];
param_333 = 0.2f;
param_334 = 0.34f;
param_335 = abs((fract((_e559 * 5f)) - 0.5f));
let _e564 = bcUp_f((&param_333), (&param_334), (&param_335));
let _e565 = (*alb);
let _e566 = (*alb);
let _e570 = given.uOwn[2i];
(*alb) = mix(_e565, (_e566 * vec3<f32>(0.16f, 0.18f, 0.26f)), vec3(clamp(-(_e570), 0f, 1f)));
let _e575 = (*alb);
return (_e575 * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.95f, 0.9f, 0.8f), vec3<f32>(0.2f, 0.3f, 0.5f), vec3(_e564)), vec3(clamp(_e570, 0f, 1f))));
}
fn bcRidge_f(q_10: ptr<function, vec2<f32>>) -> f32 {
var param_336: vec2<f32>;
let _e501 = (*q_10);
param_336 = _e501;
let _e502 = noise_f((&param_336));
let _e506 = (1f - abs(((2f * _e502) - 1f)));
return (_e506 * _e506);
}
fn bcSheet_f(q_11: ptr<function, vec2<f32>>, off: ptr<function, f32>) -> f32 {
var param_337: vec2<f32>;
var param_338: f32;
var param_339: f32;
var param_340: vec2<f32>;
var param_341: f32;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: vec2<f32>;
let _e512 = (*q_11);
param_337 = ((_e512 * vec2<f32>(1.6f, 1.1f)) + vec2<f32>(11f, 11f));
let _e515 = noise_f((&param_337));
let _e517 = (*q_11)[0u];
let _e520 = (*q_11)[1u];
param_338 = ((_e520 * 1.3f) - 2.6f);
let _e523 = bcS_f((&param_338));
let _e526 = (*q_11)[1u];
param_339 = (_e526 * 3.1f);
let _e528 = bcS_f((&param_339));
(*off) = abs((((_e517 - 0.12f) - (0.4f * _e523)) - (0.12f * _e528)));
let _e533 = (*q_11);
param_340 = ((_e533 * vec2<f32>(2.2f, 1.6f)) + vec2((2f * _e515)));
let _e538 = bcRidge_f((&param_340));
let _e541 = (*q_11)[0u];
let _e543 = (*q_11)[1u];
param_341 = (((_e541 * 1.6f) - (_e543 * 2.6f)) + (5f * _e515));
let _e548 = bcS_f((&param_341));
let _e551 = (*q_11);
param_342 = _e551;
param_343 = _e515;
let _e552 = bcFan_f((&param_342), (&param_343));
let _e555 = bcWide;
let _e559 = bcWide;
let _e561 = bcWide;
param_344 = (0.1f + ((0.13f * _e559) * _e561));
param_345 = 0.02f;
let _e564 = (*off);
param_346 = _e564;
let _e565 = bcUp_f((&param_344), (&param_345), (&param_346));
let _e568 = bcFoot;
let _e569 = (*q_11);
let _e570 = bcFootAt;
param_347 = ((_e569 - _e570) * 2f);
let _e573 = bcBlob_f((&param_347));
return ((((((0.16f * _e515) + (0.04f * _e538)) + (0.03f * _e548)) + (0.6f * _e552)) - ((0.1f * clamp((4f * _e555), 0f, 1f)) * _e565)) + (_e568 * _e573));
}
fn bcCreased_f(u: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
var c_6: vec2<f32>;
var param_348: vec2<f32>;
var param_349: f32;
var param_350: f32;
var param_351: f32;
let _e506 = (*u);
let _e509 = (vec2<f32>(1.04f, 1.04f) - min(abs(_e506), vec2<f32>(1f, 1f)));
c_6 = _e509;
let _e510 = length(_e509);
let _e512 = c_6[0u];
let _e514 = c_6[0u];
let _e516 = c_6[1u];
let _e519 = (*seed);
let _e522 = (*u)[0u];
let _e527 = (*u)[1u];
param_348 = vec2<f32>((((((7f * _e512) / (_e514 + _e516)) + _e519) + (5f * step(0f, _e522))) + (9f * step(0f, _e527))), (_e510 * 1.6f));
let _e533 = bcRidge_f((&param_348));
let _e538 = (*u)[0u];
let _e540 = (*u)[1u];
param_349 = 0f;
param_350 = 0.2f;
param_351 = min(abs(_e538), abs(_e540));
let _e543 = bcUp_f((&param_349), (&param_350), (&param_351));
return ((_e533 * max((1f - (0.9f * _e510)), 0f)) * _e543);
}
fn bcPuff_f(u_1: ptr<function, vec2<f32>>, in: ptr<function, f32>) -> f32 {
var a_5: vec2<f32>;
let _e502 = (*u_1);
let _e504 = (*u_1);
let _e505 = (*u_1);
let _e511 = (abs(_e502) * (vec2<f32>(1.17f, 1.17f) - (min((_e504 * _e505), vec2<f32>(1f, 1f)).yx * 0.17f)));
a_5 = _e511;
let _e513 = a_5[0u];
let _e515 = a_5[1u];
(*in) = (1f - max(_e513, _e515));
let _e519 = min((_e511 * 1.12f), vec2<f32>(1f, 1f));
a_5 = (vec2<f32>(1f, 1f) - ((_e519 * _e519) * _e519));
let _e523 = a_5[0u];
let _e524 = a_5[1u];
let _e526 = a_5[0u];
let _e528 = a_5[1u];
return ((_e523 * _e524) * (1.9f - ((0.9f * _e526) * _e528)));
}
fn bcPillow_f(p_4: ptr<function, vec2<f32>>, at_5: ptr<function, vec4<f32>>, how: ptr<function, vec4<f32>>, seed_1: ptr<function, f32>, col_1: ptr<function, vec3<f32>>, left: ptr<function, f32>, shade: ptr<function, f32>) {
var param_352: f32;
var u_2: vec2<f32>;
var param_353: vec2<f32>;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var pr_1: array<f32, 3>;
var param_358: vec2<f32>;
var param_359: f32;
var param_360: vec2<f32>;
var param_361: f32;
var n_6: vec3<f32>;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: vec3<f32>;
var param_369: vec2<f32>;
var param_370: i32;
var param_371: f32;
var param_372: vec2<f32>;
var param_373: vec2<f32>;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: vec2<f32>;
var param_378: vec2<f32>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var phi_6937_: i32;
var phi_6938_: f32;
let _e540 = bcRel;
let _e542 = (*at_5)[3u];
(*at_5)[3u] = (_e542 * _e540);
let _e545 = (*how)[0u];
param_352 = _e545;
let _e546 = rot_f((&param_352));
let _e547 = (*p_4);
let _e548 = (*at_5);
let _e550 = (_e547 - _e548.xy);
let _e552 = (*at_5);
let _e554 = ((_e546 * _e550) / _e552.zw);
u_2 = _e554;
param_353 = _e554;
let _e555 = bcPuff_f((&param_353), (&param_354));
let _e556 = param_354;
let _e558 = given.uTexture;
let _e562 = (*how)[1u];
let _e563 = bcRel;
let _e566 = (_e562 * (0.08f + (0.02f * _e563)));
let _e568 = (*at_5)[2u];
let _e569 = (*at_5)[3u];
let _e574 = given.uRes[1u];
param_355 = -0.6f;
param_356 = 0.9f;
param_357 = ((_e556 * min(_e568, _e569)) * _e574);
let _e576 = bcUp_f((&param_355), (&param_356), (&param_357));
phi_6937_ = 0i;
loop {
let _e578 = phi_6937_;
if (_e578 < 3i) {
let _e587 = (*at_5);
let _e590 = (_e554 + (((_e546 * vec2<f32>(select(0f, 1f, (_e578 == 1i)), select(0f, 1f, (_e578 == 2i)))) * 0.005f) / _e587.zw));
param_358 = _e590;
let _e591 = bcPuff_f((&param_358), (&param_359));
param_360 = _e590;
let _e592 = (*seed_1);
param_361 = _e592;
let _e593 = bcCreased_f((&param_360), (&param_361));
pr_1[_e578] = (_e591 + ((0.22f + (0.12f * _e558)) * _e593));
continue;
} else {
break;
}
continuing {
phi_6937_ = (_e578 + 1i);
}
}
let _e599 = pr_1[0i];
let _e601 = pr_1[1i];
let _e605 = pr_1[0i];
let _e607 = pr_1[2i];
let _e612 = normalize(vec3<f32>((((_e599 - _e601) * _e566) * 200f), (((_e605 - _e607) * _e566) * 200f), 1f));
n_6 = _e612;
let _e614 = u_2[0u];
let _e617 = u_2[1u];
if (abs(_e614) > abs(_e617)) {
let _e620 = u_2[1u];
let _e621 = (*at_5)[3u];
phi_6938_ = (_e620 * _e621);
} else {
let _e623 = u_2[0u];
let _e624 = (*at_5)[2u];
phi_6938_ = (_e623 * _e624);
}
let _e627 = phi_6938_;
param_362 = 0.014f;
param_363 = 0.004f;
param_364 = abs((_e556 - 0.075f));
let _e630 = bcUp_f((&param_362), (&param_363), (&param_364));
param_365 = 0.1f;
param_366 = 0.2f;
param_367 = abs((fract((_e627 * 60f)) - 0.5f));
let _e635 = bcUp_f((&param_365), (&param_366), (&param_367));
let _e637 = (*seed_1);
let _e642 = (*at_5)[2u];
let _e643 = (*at_5)[3u];
let _e647 = (*seed_1);
let _e653 = (*at_5)[3u];
param_368 = (vec3<f32>(0.8f, 0.8f, 0.8f) - (vec3<f32>(0.12f, 0.09f, 0.02f) * fract((_e637 * 0.618f))));
param_369 = (_e554 * vec2<f32>((_e642 / _e643), 1f));
param_370 = i32((_e647 - (floor((_e647 / 5f)) * 5f)));
param_371 = (4f / (_e653 * _e574));
let _e656 = bcCotton_f((&param_368), (&param_369), (&param_370), (&param_371));
let _e658 = (*p_4)[0u];
let _e662 = (*how)[2u];
param_372 = vec2<f32>((0.5f + (0.52f * _e658)), _e662);
let _e664 = bcDye_f((&param_372));
let _e666 = (*at_5);
param_373 = (_e554 * _e666.zw);
let _e669 = bcWeft_f((&param_373));
param_374 = 0.03f;
param_375 = 0f;
param_376 = abs((_e556 - 0.11f));
let _e672 = bcUp_f((&param_374), (&param_375), (&param_376));
let _e677 = (*shade);
let _e678 = (*p_4)[0u];
let _e684 = (*p_4)[1u];
let _e688 = (*p_4)[1u];
let _e690 = (*p_4)[0u];
param_377 = vec2<f32>(((((_e678 * 2.6f) + ((0.9f * _e555) * _e566)) + (_e684 * 0.8f)) + 0.15f), ((((_e688 * 3f) - (_e690 * 0.5f)) + (_e555 * 0.3f)) + 0.1f));
let _e697 = bcPanes_f((&param_377));
let _e698 = (_e677 * _e697);
let _e699 = bcLight;
let _e700 = bcMoon;
let _e707 = bcFill;
let _e709 = n_6[1u];
let _e713 = bcLight;
let _e715 = n_6[1u];
let _e729 = bcLight;
let _e733 = given.uKeys;
let _e738 = (*left);
let _e741 = (*col_1);
(*col_1) = (_e741 + (((((_e656 * _e664) * (_e669 * (1f - (0.35f * _e672)))) * (((_e699 * clamp(((dot(_e612, _e700) * 0.8f) + 0.2f), 0f, 1f)) * _e698) + (((_e707 * (0.8f + (0.5f * _e709))) + ((_e713 * 0.09f) * clamp(-(_e715), 0f, 1f))) * (0.5f + (0.5f * clamp(((_e556 * 6f) + 0.4f), 0f, 1f)))))) + ((vec3<f32>(0.5f, 0.45f, 0.4f) * (_e630 * _e635)) * (((_e729 * 0.25f) * _e698) + (vec3<f32>(1f, 0.75f, 0.45f) * _e733)))) * (_e738 * _e576)));
let _e744 = (*left);
(*left) = (_e744 * (1f - _e576));
let _e748 = (*at_5);
param_378 = ((_e546 * (_e550 - vec2<f32>(0.06f, -0.05f))) / _e748.zw);
let _e751 = bcPuff_f((&param_378), (&param_379));
let _e752 = param_379;
param_380 = -0.25f;
param_381 = 0.15f;
param_382 = _e752;
let _e753 = bcUp_f((&param_380), (&param_381), (&param_382));
let _e756 = (*shade);
(*shade) = (_e756 * (1f - (0.85f * _e753)));
return;
}
fn bcPeaks_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var s_1: vec2<f32>;
var q_12: vec2<f32>;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: i32;
var param_393: vec2<f32>;
var param_394: vec2<f32>;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: vec2<f32>;
var param_402: vec4<f32>;
var param_403: vec4<f32>;
var param_404: f32;
var param_405: vec3<f32>;
var param_406: f32;
var param_407: f32;
var pr_2: array<f32, 3>;
var param_408: vec2<f32>;
var param_409: f32;
var n_7: vec3<f32>;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: vec3<f32>;
var param_417: vec2<f32>;
var param_418: i32;
var param_419: f32;
var param_420: vec2<f32>;
var param_421: vec2<f32>;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: vec2<f32>;
var param_426: f32;
var w_4: vec2<f32>;
var f_4: vec2<f32>;
var g_3: vec2<f32>;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: vec2<f32>;
var param_434: f32;
var param_435: vec3<f32>;
var param_436: f32;
var param_437: f32;
var g_4: vec2<f32>;
var f_5: vec4<f32>;
var param_438: vec2<f32>;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: vec3<f32>;
var b_5: vec4<f32>;
var param_443: f32;
var param_444: vec2<f32>;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var phi_6942_: f32;
var phi_6941_: vec3<f32>;
var phi_6940_: f32;
var phi_6939_: i32;
var phi_6981_: f32;
var phi_6972_: vec3<f32>;
var phi_6982_: f32;
var phi_6973_: vec3<f32>;
var phi_6945_: f32;
var phi_6944_: i32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: vec3<f32>;
var local_39: f32;
var phi_6965_: vec3<f32>;
var phi_6956_: i32;
var phi_5588_: bool;
var phi_5595_: bool;
var phi_5602_: bool;
var local_40: f32;
var local_41: vec3<f32>;
var phi_7001_: vec3<f32>;
var phi_6964_: vec3<f32>;
var phi_6963_: vec3<f32>;
var phi_6957_: i32;
var phi_5652_: bool;
var phi_6959_: f32;
var local_42: f32;
var local_43: vec3<f32>;
var local_44: vec3<f32>;
var local_45: f32;
var local_46: vec3<f32>;
var local_47: f32;
var local_48: i32;
var local_49: f32;
var local_50: vec3<f32>;
var local_51: f32;
var local_52: vec3<f32>;
var local_53: vec3<f32>;
let _e585 = given.uOwn[3i];
let _e587 = given.uTravel;
let _e592 = given.uTime;
let _e596 = ((0.05f * sin((_e587 * 0.021f))) + (0.02f * sin((_e592 * 0.03f))));
let _e599 = given.uRes[1u];
let _e600 = (1f / _e599);
let _e602 = given.uTone;
let _e607 = given.uPad;
let _e611 = bcNight;
let _e614 = bcDay;
bcLight = mix(mix((vec3<f32>(0.68f, 0.79f, (0.9f + (0.2f * _e602))) * (2f + (0.7f * _e607))), vec3<f32>(1.4f, 0.728f, 0.308f), vec3(_e611)), vec3<f32>(1.2f, 0.96f, 0.864f), vec3(_e614));
let _e617 = bcNight;
let _e620 = bcDay;
bcFill = mix(mix(vec3<f32>(0.02f, 0.034f, 0.08f), vec3<f32>(0.03f, 0.022f, 0.035f), vec3(_e617)), vec3<f32>(0.2f, 0.2f, 0.28f), vec3(_e620));
let _e623 = bcNight;
bcMoon = normalize(vec3<f32>(-0.8f, (0.45f - (0.4f * _e623)), 0.4f));
let _e628 = (*p_5);
let _e636 = ((_e628 * (1f + (select(0.22f, 0.35f, (_e585 > 0f)) * _e585))) - vec2<f32>(0f, (0.04f * _e585)));
s_1 = _e636;
let _e638 = s_1[1u];
let _e640 = max((0.16f - _e638), 0.01f);
let _e642 = (1.064f / _e640);
let _e644 = s_1[0u];
let _e649 = vec2<f32>((((_e644 * _e642) * 0.89285713f) - (2f * _e596)), _e642);
q_12 = _e649;
let _e651 = q_12[0u];
let _e654 = q_12[0u];
param_383 = (_e654 * 3f);
let _e656 = bcS_f((&param_383));
let _e659 = bcPull;
let _e663 = q_12[1u];
let _e664 = ((((1.86f + (0.22f * _e651)) + (0.06f * _e656)) + (1.1f * _e659)) - _e663);
let _e665 = (_e642 * _e600);
let _e667 = q_12[0u];
param_384 = (_e664 + 0.02f);
param_385 = (_e667 * 5.6f);
let _e669 = bcStitch_f((&param_384), (&param_385));
param_386 = _e665;
param_387 = (-0.01f - _e665);
param_388 = _e669;
let _e672 = bcUp_f((&param_386), (&param_387), (&param_388));
param_389 = -0.02f;
param_390 = (-0.02f + _e665);
param_391 = _e664;
let _e674 = bcUp_f((&param_389), (&param_390), (&param_391));
let _e675 = s_1[1u];
let _e677 = (_e674 * step(_e675, 0f));
param_392 = 4i;
let _e678 = bcKind_f((&param_392));
let _e682 = given.uOwn[6i];
let _e686 = given.uOwn[7i];
param_393 = _e649;
let _e693 = bcBone_f((&param_393));
let _e700 = (*p_5)[0u];
param_394 = vec2<f32>((0.5f + (0.5f * _e700)), 0.95f);
let _e704 = bcDye_f((&param_394));
param_395 = 0.03f;
param_396 = 0f;
param_397 = _e669;
let _e705 = bcUp_f((&param_395), (&param_396), (&param_397));
let _e712 = bcLight;
param_398 = -0.02f;
param_399 = 0.06f;
param_400 = (_e664 + 0.04f);
let _e715 = bcUp_f((&param_398), (&param_399), (&param_400));
let _e717 = bcFill;
let _e723 = given.uKeys;
let _e726 = given.uCue;
let _e731 = ((((mix((mix(vec3<f32>(0.13f, 0.045f, 0.055f), (_e678 * 0.5f), vec3(clamp((4f * max(abs(_e682), abs(_e686))), 0f, 1f))) * (1f + (0.2f * _e693))), vec3<f32>(0.6f, 0.58f, 0.52f), vec3(_e672)) * (_e704 * (1f - ((0.5f * _e705) * (1f - _e672))))) * (((_e712 * 0.7f) * _e715) + (_e717 * 2f))) + ((vec3<f32>(0.5f, 0.4f, 0.3f) * _e672) * ((0.5f * _e723) + (1.2f * _e726)))) * _e677);
let _e732 = (1f - _e677);
let _e735 = given.uOwn[4i];
let _e736 = clamp(_e735, 0f, 1f);
phi_6942_ = 1f;
phi_6941_ = _e731;
phi_6940_ = _e732;
phi_6939_ = 0i;
phi_6981_ = _e732;
phi_6972_ = _e731;
loop {
let _e738 = phi_6942_;
let _e740 = phi_6941_;
let _e742 = phi_6940_;
let _e744 = phi_6939_;
let _e746 = phi_6981_;
let _e748 = phi_6972_;
local_34 = _e742;
local_35 = _e738;
local_36 = _e738;
local_37 = _e738;
local_38 = _e740;
local_39 = _e742;
local_40 = _e746;
local_41 = _e748;
local_42 = _e746;
local_43 = _e748;
if (_e744 < 6i) {
let _e751 = given.uVar;
if ((_e751 < 0.5f) || (_e742 < 0.003f)) {
break;
}
let _e757 = table_1[_e744][3u];
let _e761 = (_e744 + 1i);
param_401 = (_e636 - vec2<f32>((_e757 * _e596), 0f));
let _e764 = table_2[_e744];
param_402 = _e764;
let _e766 = table_1[_e744];
param_403 = _e766;
param_404 = f32(_e761);
param_405 = _e740;
param_406 = _e742;
param_407 = _e738;
bcPillow_f((&param_401), (&param_402), (&param_403), (&param_404), (&param_405), (&param_406), (&param_407));
let _e767 = param_405;
let _e768 = param_406;
let _e769 = param_407;
local_45 = _e769;
local_46 = _e767;
local_47 = _e768;
local_48 = _e761;
phi_6982_ = _e746;
phi_6973_ = _e748;
if (_e744 < 3i) {
phi_6982_ = _e768;
phi_6973_ = _e767;
}
let _e772 = phi_6982_;
let _e774 = phi_6973_;
local_49 = _e772;
local_50 = _e774;
continue;
} else {
break;
}
continuing {
let _e1149 = local_45;
phi_6942_ = _e1149;
let _e1152 = local_46;
phi_6941_ = _e1152;
let _e1155 = local_47;
phi_6940_ = _e1155;
let _e1158 = local_48;
phi_6939_ = _e1158;
let _e1161 = local_49;
phi_6981_ = _e1161;
let _e1164 = local_50;
phi_6972_ = _e1164;
}
}
let _e775 = (0.0042560003f / _e640);
phi_6945_ = f32();
phi_6944_ = 0i;
loop {
let _e777 = phi_6945_;
let _e779 = phi_6944_;
local_33 = _e777;
if (_e779 < 3i) {
param_408 = (_e649 + (vec2<f32>(select(0f, 1f, (_e779 == 1i)), select(0f, 1f, (_e779 == 0i))) * _e775));
let _e789 = bcSheet_f((&param_408), (&param_409));
let _e790 = param_409;
pr_2[(2i - _e779)] = _e789;
local_51 = _e790;
continue;
} else {
break;
}
continuing {
let _e1169 = local_51;
phi_6945_ = _e1169;
phi_6944_ = (_e779 + 1i);
}
}
let _e794 = pr_2[0i];
let _e796 = pr_2[1i];
let _e802 = pr_2[0i];
let _e804 = pr_2[2i];
let _e807 = normalize(vec3<f32>((_e794 - _e796), (_e775 * (1f + ((0.053200003f / _e640) * _e642))), (_e802 - _e804)));
n_7 = _e807;
let _e809 = bcWide;
let _e811 = bcWide;
let _e814 = local_33;
param_410 = (0.05f + _e665);
param_411 = -(_e665);
param_412 = (_e814 - ((0.12f * _e809) * _e811));
let _e816 = bcUp_f((&param_410), (&param_411), (&param_412));
let _e817 = bcWide;
let _e820 = (_e816 * clamp((4f * _e817), 0f, 1f));
param_413 = 0.041f;
param_414 = 0.039f;
let _e821 = s_1[1u];
param_415 = _e821;
let _e822 = bcUp_f((&param_413), (&param_414), (&param_415));
let _e824 = local_34;
let _e825 = (_e824 * _e822);
param_416 = vec3<f32>(0.76f, 0.78f, 0.8f);
param_417 = _e649;
param_418 = 1i;
param_419 = (_e665 * 4f);
let _e827 = bcCotton_f((&param_416), (&param_417), (&param_418), (&param_419));
param_420 = _e649;
let _e828 = bcDyeAt_f((&param_420));
param_421 = (_e649 * 0.4f);
let _e831 = bcWeft_f((&param_421));
param_422 = 0.14f;
param_423 = 0f;
param_424 = -(_e664);
let _e836 = bcUp_f((&param_422), (&param_423), (&param_424));
let _e840 = q_12[0u];
let _e842 = q_12[1u];
let _e846 = pr_2[0i];
let _e848 = q_12[1u];
let _e850 = q_12[0u];
let _e853 = pr_2[0i];
param_425 = vec2<f32>(((((_e840 * 0.5f) + (0.2f * _e842)) + 0.1f) + _e846), (((_e848 * 0.45f) - (0.2f * _e850)) + _e853));
let _e856 = bcPanes_f((&param_425));
let _e858 = local_35;
let _e860 = bcLight;
let _e867 = bcFill;
let _e869 = n_7[1u];
let _e874 = local_36;
let _e880 = (*p_5)[0u];
let _e882 = (*p_5)[1u];
let _e890 = bcLight;
param_426 = _e642;
let _e894 = bcGleam_f((&param_426));
let _e899 = local_37;
let _e911 = local_38;
let _e914 = local_39;
let _e916 = s_1[0u];
let _e919 = s_1[1u];
let _e924 = (((vec2<f32>((_e916 - (0.5f * _e596)), (_e919 - 0.16f)) * 10.6f) * vec2<f32>(0.89285713f, 0.89285713f)) + vec2<f32>(0f, 0.95f));
w_4 = _e924;
let _e926 = w_4[0u];
let _e929 = w_4[1u];
let _e931 = w_4[0u];
let _e935 = (vec2<f32>((_e926 - 5f), ((_e929 - 4f) + (0.22f * _e931))) * 0.42f);
f_4 = _e935;
g_3 = abs((fract(_e935) - vec2<f32>(0.5f, 0.5f)));
param_427 = 0.47f;
param_428 = 0.42f;
let _e940 = g_3[0u];
param_429 = _e940;
let _e941 = bcUp_f((&param_427), (&param_428), (&param_429));
param_430 = 0.47f;
param_431 = 0.42f;
let _e944 = g_3[1u];
param_432 = _e944;
let _e945 = bcUp_f((&param_430), (&param_431), (&param_432));
let _e948 = f_4[0u];
let _e951 = f_4[1u];
let _e956 = bcNight;
param_433 = _e924;
param_434 = (0.03f + ((((0.4f * _e941) * _e945) * step(max(abs(_e948), abs(_e951)), 1f)) * (1f - _e956)));
param_435 = vec3<f32>(0.2f, 0.24f, 0.3f);
param_436 = (10.6f / _e599);
let _e961 = bcRoom_f((&param_433), (&param_434), (&param_435), (&param_436));
let _e963 = ((_e911 + (((((mix(((_e827 * _e828) * _e831), vec3<f32>(0.1f, 0.14f, 0.22f), vec3(_e820)) * (1f - (0.5f * _e836))) * (((_e860 * clamp(((dot(_e807, vec3<f32>(-0.8f, 0.5f, 0.15f)) * 0.95f) + 0.17f), 0f, 1f)) * (_e858 * _e856)) + ((_e867 * (0.5f + (0.5f * _e869))) * (0.4f + (0.6f * _e874))))) + ((((vec3<f32>(0.6f, 0.75f, 1f) * _e820) * _e890) * ((0.6f * pow(clamp(dot(_e807, normalize((vec3<f32>(-0.8f, 0.5f, 0.15f) - vec3<f32>(_e880, (_e882 - 0.16f), 1f)))), 0f, 1f), 8f)) + (0.4f * _e894))) * (0.3f + (0.7f * _e899)))) * _e825) / vec3((1f + ((0.02128f / _e640) * _e642))))) + (_e961 * (_e914 - _e825)));
phi_6964_ = _e963;
if (_e686 < 0f) {
phi_6965_ = _e963;
phi_6956_ = 0i;
loop {
let _e966 = phi_6965_;
let _e968 = phi_6956_;
local_52 = _e966;
if (_e968 < 9i) {
let _e970 = f32(_e968);
param_437 = (_e970 + 5.1f);
let _e972 = hash11_f((&param_437));
let _e978 = ((0.11f + (0.1f * _e972)) * max(clamp(-(_e686), 0f, 1f), 0.01f));
let _e989 = bcRel;
g_4 = ((_e636 - vec2<f32>((((-0.62f + (0.155f * _e970)) + (0.06f * _e972)) + (0.35f * _e596)), ((0.1f + (0.075f * fract((_e972 * 9.7f)))) + (0.03f * _e989)))) / vec2(_e978));
let _e997 = g_4[1u];
let _e999 = g_4[1u];
let _e1006 = given.uTexture;
let _e1010 = g_4[0u];
g_4[0u] = (_e1010 + ((((0.04f * _e997) * _e999) * sin(((_e592 * 0.35f) + _e970))) * (0.4f + _e1006)));
let _e1013 = given.uVar;
let _e1014 = (_e1013 < 0.5f);
phi_5588_ = _e1014;
if !(_e1014) {
let _e1016 = g_4[0u];
phi_5588_ = (abs(_e1016) > 0.4f);
}
let _e1020 = phi_5588_;
phi_5595_ = _e1020;
if !(_e1020) {
let _e1022 = g_4[1u];
phi_5595_ = (_e1022 < -0.1f);
}
let _e1025 = phi_5595_;
phi_5602_ = _e1025;
if !(_e1025) {
let _e1027 = g_4[1u];
phi_5602_ = (_e1027 > 1.05f);
}
let _e1030 = phi_5602_;
if _e1030 {
phi_7001_ = _e966;
continue;
}
let _e1032 = bcLight;
let _e1034 = g_4;
param_438 = _e1034;
param_439 = (_e600 / _e978);
param_440 = _e970;
param_441 = -1f;
param_442 = (_e1032 * 0.5f);
let _e1035 = bcFir_f((&param_438), (&param_439), (&param_440), (&param_441), (&param_442));
f_5 = _e1035;
let _e1038 = local_40;
let _e1041 = local_41;
let _e1044 = f_5[3u];
phi_7001_ = mix(_e966, (_e1041 + (_e1035.xyz * _e1038)), vec3(_e1044));
continue;
} else {
break;
}
continuing {
let _e1048 = phi_7001_;
phi_6965_ = _e1048;
phi_6956_ = (_e968 + 1i);
}
}
let _e1188 = local_52;
phi_6964_ = _e1188;
}
let _e1051 = phi_6964_;
phi_6963_ = _e1051;
phi_6957_ = 0i;
loop {
let _e1053 = phi_6963_;
let _e1055 = phi_6957_;
local_44 = _e1053;
if (_e1055 < 3i) {
let _e1058 = given.uVar;
let _e1059 = (_e1058 < 0.5f);
phi_5652_ = _e1059;
if !(_e1059) {
phi_5652_ = ((_e1055 > 0i) && (_e736 <= 0f));
}
let _e1065 = phi_5652_;
if _e1065 {
break;
}
if (_e1055 == 0i) {
phi_6959_ = (1f + min(_e735, 0f));
} else {
phi_6959_ = _e736;
}
let _e1070 = phi_6959_;
let _e1073 = table_3[_e1055][2u];
let _e1075 = (_e1073 * max(_e1070, 0.01f));
let _e1078 = table_3[_e1055][0u];
let _e1083 = table_3[_e1055][1u];
let _e1084 = bcRel;
let _e1088 = (_e636 - vec2<f32>((_e1078 + (0.4f * _e596)), (0.11f + (_e1083 * _e1084))));
let _e1091 = table_3[_e1055][2u];
let _e1093 = (_e1088 - (vec2<f32>(0.08f, 0.3f) * _e1091));
let _e1094 = f32(_e1055);
param_443 = ((0.15f - (0.1f * _e1094)) + (0.03f * sin(((_e592 * 0.4f) + _e1094))));
let _e1102 = rot_f((&param_443));
param_444 = ((_e1102 * _e1088) / vec2(_e1075));
param_445 = (_e600 / _e1075);
let _e1107 = bcBoat_f((&param_444), (&param_445));
b_5 = _e1107;
let _e1110 = local_42;
let _e1113 = local_43;
let _e1116 = b_5[3u];
let _e1119 = dot(_e1093, _e1093);
let _e1122 = given.uMic;
param_446 = 0.006f;
param_447 = 0.003f;
param_448 = sqrt(_e1119);
let _e1126 = bcUp_f((&param_446), (&param_447), (&param_448));
local_53 = (mix(_e1053, (_e1113 + (_e1107.xyz * _e1110)), vec3(_e1116)) + (((vec3<f32>(1f, 0.55f, 0.2f) * _e1070) * (0.5f + _e1122)) * (((1.6f * _e1126) + (0.16f * exp((_e1119 * -300f)))) + (_e736 * ((0.07f * exp((_e1119 * -16f))) + (0.3f * exp((_e1119 * -170f))))))));
continue;
} else {
break;
}
continuing {
let _e1191 = local_53;
phi_6963_ = _e1191;
phi_6957_ = (_e1055 + 1i);
}
}
let _e1146 = local_44;
return _e1146;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: vec2<f32>;
var param_459: vec2<f32>;
var param_460: vec3<f32>;
var phi_7004_: vec2<f32>;
var phi_7005_: vec3<f32>;
let _e513 = given.uVar;
let _e514 = (_e513 > 0.5f);
if !(_e514) {
let _e518 = given.uRes[0u];
let _e521 = given.uRes[1u];
param_449 = 0.6f;
param_450 = 1.2f;
param_451 = (_e518 / _e521);
let _e523 = bcUp_f((&param_449), (&param_450), (&param_451));
let _e527 = (*p_6)[0u];
(*p_6)[0u] = (_e527 + (0.1f * (1f - _e523)));
}
let _e531 = given.uOwn[0i];
bcDay = clamp(_e531, 0f, 1f);
bcNight = clamp(-(_e531), 0f, 1f);
let _e538 = given.uOwn[1i];
let _e543 = given.uTime;
let _e551 = given.uDrone;
bcRel = ((1f + (select(0.4f, 0.22f, _e514) * _e538)) * ((1f + (select(0.035f, 0.02f, _e514) * sin((_e543 * 0.31415927f)))) + (select(0.16f, 0.1f, _e514) * _e551)));
let _e557 = given.uOwn[5i];
bcWide = (1f + (select(1.5f, 1f, (_e557 < 0f)) * _e557));
let _e563 = given.uCue;
bcPull = ((1.4f * _e563) * (1f - _e563));
let _e568 = given.uHits;
bcPat = ((0.6f * _e568) * (1f - _e568));
let _e576 = vec2<f32>(sin((_e543 * 0.11f)), cos((_e543 * 0.09f)));
bcPatAt = (vec2<f32>(0.75f, 2.45f) + (_e576 * 0.3f));
let _e579 = (*p_6);
if _e514 {
phi_7004_ = (vec2<f32>(0.5f, 0f) + (_e576 * 0.08f));
} else {
let _e583 = bcPatAt[0u];
let _e587 = bcPatAt[1u];
phi_7004_ = (vec2<f32>(0f, 0.16f) + ((vec2<f32>(_e583, -0.95f) * 1.12f) / vec2(_e587)));
}
let _e592 = phi_7004_;
let _e593 = (_e579 - _e592);
let _e595 = fract((_e543 * 0.029411765f));
bcFootAt = vec2<f32>((-2.4f + (4.8f * _e595)), (select(4.4f, 2.6f, _e514) + (0.7f * sin((_e595 * 9f)))));
let _e605 = given.uPhrase;
param_452 = 0f;
param_453 = 0.15f;
param_454 = _e595;
let _e608 = bcUp_f((&param_452), (&param_453), (&param_454));
param_455 = 1f;
param_456 = 0.85f;
param_457 = _e595;
let _e610 = bcUp_f((&param_455), (&param_456), (&param_457));
bcFoot = (((0.04f + (0.32f * _e605)) * _e608) * _e610);
let _e613 = dot(_e593, _e593);
if _e514 {
let _e619 = (*p_6);
param_458 = _e619;
let _e620 = bcPeaks_f((&param_458));
phi_7005_ = _e620;
} else {
let _e621 = (*p_6);
param_459 = _e621;
let _e622 = bcCountry_f((&param_459));
phi_7005_ = _e622;
}
let _e624 = phi_7005_;
param_460 = (_e624 * (1.6f + ((1.6f * _e568) * exp((_e613 * -60f)))));
let _e626 = screenOf_f((&param_460));
return _e626;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_461: f32;
var phi_7006_: f32;
let _e503 = given.uStand[0u];
param_461 = _e503;
let _e504 = rot_f((&param_461));
let _e505 = (*p_7);
(*p_7) = (_e504 * _e505);
let _e509 = given.uBend[0u];
if (_e509 > 1.5f) {
let _e511 = (6.2831855f / _e509);
let _e512 = (*p_7);
let _e513 = length(_e512);
if (_e513 > 0.00001f) {
let _e516 = (*p_7)[1u];
let _e518 = (*p_7)[0u];
phi_7006_ = atan2(_e516, _e518);
} else {
phi_7006_ = 0f;
}
let _e521 = phi_7006_;
let _e528 = abs(((_e521 - (floor((_e521 / _e511)) * _e511)) - (3.1415927f / _e509)));
(*p_7) = (vec2<f32>(cos(_e528), sin(_e528)) * _e513);
}
let _e535 = given.uBend[1u];
let _e537 = (*p_7);
let _e538 = (*p_7);
let _e543 = (*p_7);
(*p_7) = (_e543 * max(0.2f, (1f + ((0.55f * _e535) * dot(_e537, _e538)))));
let _e547 = given.uBend[2u];
let _e550 = (*p_7)[1u];
let _e553 = given.uTime;
let _e557 = (*p_7)[1u];
let _e565 = (*p_7)[0u];
let _e570 = (*p_7)[0u];
let _e579 = (*p_7);
(*p_7) = (_e579 + (vec2<f32>((sin(((_e550 * 9f) + (_e553 * 0.53f))) + (0.6f * sin(((_e557 * 21f) - (_e553 * 0.71f))))), (sin(((_e565 * 8f) - (_e553 * 0.47f))) + (0.6f * sin(((_e570 * 19f) + (_e553 * 0.67f)))))) * (0.02f * _e547)));
let _e581 = (*p_7);
let _e584 = given.uStand[3u];
let _e588 = given.uStand;
return ((_e581 / vec2(_e584)) + _e588.yz);
}
fn main_1() {
var param_462: vec2<f32>;
var param_463: vec2<f32>;
var param_464: vec3<f32>;
var param_465: vec2<f32>;
var param_466: vec3<f32>;
var param_467: f32;
var param_468: vec3<f32>;
var param_469: vec2<f32>;
var phi_6565_: vec2<f32>;
var phi_6566_: vec3<f32>;
bcN = vec3<f32>(0f, 1f, 0f);
let _e508 = gl_FragCoord_1[0u];
let _e511 = given.uRes[1u];
let _e513 = gl_FragCoord_1[1u];
let _e515 = gl_FragCoord_1;
let _e520 = vec4<f32>(_e508, (_e511 - _e513), _e515.z, _e515.w).xy;
let _e522 = given.uRes;
let _e526 = ((_e520 - (_e522 * 0.5f)) / vec2(_e511));
let _e528 = given.uSize;
let _e531 = (_e526 / vec2((0.5f + _e528)));
let _e533 = given.uWorld;
let _e534 = (_e533 > 0.5f);
phi_6565_ = _e531;
if _e534 {
param_462 = _e531;
let _e535 = worldStand_f((&param_462));
phi_6565_ = _e535;
}
let _e537 = phi_6565_;
param_463 = _e537;
let _e538 = render_f((&param_463));
let _e539 = max(_e538, vec3<f32>(0f, 0f, 0f));
phi_6566_ = _e539;
if _e534 {
param_464 = _e539;
param_465 = _e526;
let _e540 = worldColour_f((&param_464), (&param_465));
phi_6566_ = _e540;
}
let _e542 = phi_6566_;
param_466 = _e542;
let _e544 = given.uHue;
param_467 = _e544;
let _e545 = hueShift_f((&param_466), (&param_467));
param_468 = _e545;
let _e546 = grade_f((&param_468));
let _e548 = given.uTime;
param_469 = (_e520 + vec2((fract(_e548) * 91.7f)));
let _e553 = hash21_f((&param_469));
let _e558 = clamp((_e546 + vec3(((_e553 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e558.x, _e558.y, _e558.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
