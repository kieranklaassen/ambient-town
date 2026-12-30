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
var<private> gN: bool;
var<private> gW: f32;
var<private> gNarrow: f32;
var<private> gC: vec3<f32>;
var<private> gPx: f32;
var<private> gT: f32;
var<private> gA: f32;
var<private> gB: f32;
var<private> gInk: vec3<f32>;
var<private> gOver: vec3<f32>;
var<private> gIn: f32;
var<private> gSlow: vec4<f32>;
var<private> gV: f32;
var<private> gQ: vec2<f32>;
var<private> gZ: f32;
var<private> gWide: f32;
var<private> gK: f32;
var<private> gF: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e518 = (*p);
(*p) = fract((_e518 * vec2<f32>(105.354f, 406.228f)));
let _e521 = (*p);
let _e522 = (*p);
let _e525 = (*p);
(*p) = (_e525 + vec2(dot(_e521, (_e522 + vec2<f32>(47.04f, 47.04f)))));
let _e529 = (*p)[0u];
let _e531 = (*p)[1u];
return fract((_e529 * _e531));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e518 = (*c);
let _e526 = (*c)[2u];
let _e530 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e518.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e530)) * _e526);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e520 = (*c_1);
let _e525 = (*c_1);
let _e531 = (*c_1)[2u];
let _e533 = (*c_1)[1u];
let _e536 = mix(vec4<f32>(_e520.z, _e520.y, -1f, 0.6666667f), vec4<f32>(_e525.y, _e525.z, 0f, -0.33333334f), vec4(step(_e531, _e533)));
q = _e536;
let _e539 = (*c_1)[0u];
let _e544 = (*c_1)[0u];
let _e549 = q[0u];
let _e550 = (*c_1)[0u];
r = mix(vec4<f32>(_e536.x, _e536.y, _e536.w, _e539), vec4<f32>(_e544, _e536.y, _e536.z, _e536.x), vec4(step(_e549, _e550)));
let _e555 = r[0u];
let _e557 = r[3u];
let _e559 = r[1u];
let _e561 = (_e555 - min(_e557, _e559));
let _e563 = r[2u];
let _e564 = r[3u];
let _e565 = r[1u];
let _e572 = r[0u];
let _e575 = r[0u];
return vec3<f32>(abs((_e563 + ((_e564 - _e565) / ((6f * _e561) + 0.000001f)))), (_e561 / (_e572 + 0.000001f)), _e575);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5400_: bool;
let _e522 = given.uCalm;
let _e523 = (_e522 <= 0f);
phi_5400_ = _e523;
if _e523 {
let _e525 = given.uPull;
phi_5400_ = (_e525 <= 0f);
}
let _e528 = phi_5400_;
if _e528 {
let _e529 = (*c_2);
return _e529;
}
let _e530 = (*c_2);
param = _e530;
let _e531 = gradeToHsv_f((&param));
h = _e531;
let _e533 = given.uArcMid;
let _e535 = given.uArcWide;
let _e537 = h[0u];
let _e545 = h[1u];
let _e548 = h[2u];
param_1 = vec3<f32>(fract((_e533 + (_e535 * sin((6.2831855f * (_e537 - 0.32f)))))), (_e545 * 0.9f), _e548);
let _e550 = gradeToRgb_f((&param_1));
let _e551 = (*c_2);
let _e553 = given.uPull;
(*c_2) = mix(_e551, _e550, vec3(_e553));
let _e556 = (*c_2);
let _e558 = (*c_2);
(*c_2) = mix(_e558, vec3(dot(_e556, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e522));
let _e562 = min(_e522, 0.5f);
let _e563 = (*c_2);
return ((_e563 * (1f - (0.2f * _e562))) + vec3((0.024f * _e562)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e519 = (*turn);
let _e520 = (_e519 * 6.2831855f);
let _e521 = cos(_e520);
let _e522 = (*c_3);
let _e524 = (*c_3);
let _e529 = (*c_3);
return (((_e522 * _e521) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e524) * sin(_e520))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e529)) * (1f - _e521)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e518 = (*c_4);
return dot(_e518, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5680_: f32;
var phi_5681_: vec3<f32>;
var phi_5682_: f32;
let _e522 = (*c_5);
let _e526 = given.uTouch[0u];
(*c_5) = (min(_e522, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e526)));
let _e530 = (*c_5);
let _e533 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e530, vec3((1f + (select(1.1f, 0.7f, (_e533 < 0f)) * _e533)))), vec3<f32>(0f, 0f, 0f));
let _e541 = (*c_5);
param_2 = _e541;
let _e542 = worldLight_f((&param_2));
let _e545 = given.uTouch[3u];
phi_5680_ = _e542;
if (_e545 > 0f) {
let _e547 = (*c_5);
(*c_5) = max((_e547 + vec3((_e545 * (1f - (2f * min(_e542, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e555 = (*c_5);
param_3 = _e555;
let _e556 = worldLight_f((&param_3));
phi_5680_ = _e556;
}
let _e558 = phi_5680_;
let _e560 = given.uToned;
if (_e560 > 0f) {
let _e562 = clamp(_e558, 0f, 1f);
if (_e562 < 0.5f) {
let _e566 = given.uTones[0i];
let _e569 = given.uTones[1i];
phi_5681_ = mix(_e566, _e569, vec3(smoothstep(0f, 0.5f, _e562)));
} else {
let _e575 = given.uTones[1i];
let _e578 = given.uTones[2i];
phi_5681_ = mix(_e575, _e578, vec3(smoothstep(0.5f, 1f, _e562)));
}
let _e583 = phi_5681_;
let _e584 = (*c_5);
(*c_5) = mix(_e584, _e583, vec3(_e560));
}
let _e587 = (*c_5);
param_4 = _e587;
let _e588 = worldLight_f((&param_4));
let _e590 = (*c_5);
let _e593 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e588), _e590, vec3((1f + (select(1.2f, 1f, (_e593 < 0f)) * _e593)))), vec3<f32>(0f, 0f, 0f));
let _e603 = given.uMist[3u];
if (_e603 > 0f) {
let _e606 = (*p_1)[1u];
let _e608 = clamp((0.5f + _e606), 0f, 1f);
let _e610 = given.uMistFrom;
if (_e610 < 0f) {
phi_5682_ = mix(1f, (1f - _e608), -(_e610));
} else {
phi_5682_ = mix(1f, _e608, _e610);
}
let _e617 = phi_5682_;
let _e618 = (*c_5);
let _e620 = given.uMist;
(*c_5) = mix(_e618, _e620.xyz, vec3(clamp((_e603 * mix(1f, (1.4f * _e617), abs(_e610))), 0f, 1f)));
}
let _e629 = (*c_5);
let _e631 = given.uEdge;
let _e632 = (*p_1);
return (_e629 * (1f - (_e631 * smoothstep(0.3f, 1.05f, length((_e632 * vec2<f32>(0.8f, 1.1f)))))));
}
fn fsLay_f(d: ptr<function, f32>, pig: ptr<function, vec3<f32>>, body: ptr<function, f32>) -> f32 {
var phi_5576_: f32;
let _e520 = (*d);
let _e521 = gT;
let _e525 = gA;
let _e529 = gPx;
let _e531 = gPx;
let _e534 = (*body);
let _e536 = gB;
let _e538 = gT;
let _e544 = ((1f - smoothstep(-(_e529), _e531, ((_e520 + ((_e521 - 0.5f) * 0.0024f)) + ((_e525 - 0.5f) * 0.0026f)))) * (1f - ((1f - _e534) * smoothstep(0.38f, 0.68f, ((_e536 * 0.82f) + (_e538 * 0.18f))))));
let _e545 = gB;
let _e549 = gN;
if _e549 {
let _e550 = (*d);
phi_5576_ = (1f - (0.28f * smoothstep(-0.02f, 0f, _e550)));
} else {
let _e554 = (*d);
phi_5576_ = (1f - (0.2f * smoothstep(-0.007f, 0f, _e554)));
}
let _e559 = phi_5576_;
let _e561 = (*pig);
(*pig) = (_e561 * ((1f + (0.2f * (_e545 - 0.5f))) * _e559));
let _e563 = gC;
let _e564 = (*pig);
gC = mix(_e563, _e564, vec3(_e544));
return _e544;
}
fn fsRich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e519 = (*c_6);
let _e522 = (*c_6);
let _e523 = (*k);
return max(mix(vec3(dot(_e519, vec3<f32>(0.3f, 0.59f, 0.11f))), _e522, vec3(_e523)), vec3<f32>(0f, 0f, 0f));
}
fn fsPig_f(k_1: ptr<function, i32>) -> vec3<f32> {
var param_5: vec3<f32>;
var param_6: f32;
var param_7: vec3<f32>;
var param_8: f32;
var phi_5573_: vec3<f32>;
let _e522 = (*k_1);
let _e525 = given.uKind[_e522];
let _e526 = gN;
if _e526 {
param_5 = _e525;
param_6 = 1.05f;
let _e527 = fsRich_f((&param_5), (&param_6));
phi_5573_ = ((_e527 * vec3<f32>(1.06f, 0.96f, 0.86f)) + vec3<f32>(0.06f, 0.04f, 0.01f));
} else {
param_7 = _e525;
param_8 = 1.02f;
let _e530 = fsRich_f((&param_7), (&param_8));
phi_5573_ = ((_e530 * vec3<f32>(0.95f, 0.84f, 0.78f)) + vec3<f32>(0.03f, 0.01f, 0f));
}
let _e534 = phi_5573_;
return _e534;
}
fn fsMark_f(d_1: ptr<function, f32>, pig_1: ptr<function, vec3<f32>>, lv: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: vec3<f32>;
var param_11: f32;
var param_12: f32;
var param_13: vec3<f32>;
var param_14: f32;
var param_15: f32;
var param_16: vec3<f32>;
var param_17: f32;
var phi_5578_: f32;
var phi_5577_: f32;
let _e531 = given.uOwn[3i];
if (_e531 < 0f) {
let _e533 = (*d_1);
if (_e533 > 0.02f) {
phi_5578_ = 0f;
} else {
let _e535 = (*d_1);
let _e536 = (*d_1);
let _e539 = gB;
param_9 = mix(_e535, ((abs(_e536) - 0.0022f) - (0.0015f * _e539)), clamp((-1.5f * _e531), 0f, 1f));
let _e545 = (*pig_1);
param_10 = _e545;
param_11 = 0.9f;
let _e546 = fsLay_f((&param_9), (&param_10), (&param_11));
phi_5578_ = _e546;
}
let _e548 = phi_5578_;
let _e549 = gC;
let _e550 = gC;
let _e551 = (*pig_1);
let _e552 = (*lv);
let _e558 = gPx;
let _e560 = gPx;
let _e561 = (*d_1);
gC = mix(_e549, mix(_e550, _e551, vec3((0.16f + (0.2f * _e552)))), vec3(((-(_e531) * (1f - smoothstep(-(_e558), _e560, _e561))) * 0.6f)));
return (_e548 * (1f + _e531));
}
if (_e531 > 0f) {
let _e571 = (*d_1);
let _e572 = dpdx(_e571);
let _e573 = (*d_1);
let _e574 = dpdy(_e573);
let _e576 = vec2<f32>(_e572, -(_e574));
let _e577 = length(_e576);
let _e578 = gPx;
let _e579 = (_e577 / _e578);
let _e588 = ((dot((_e576 / vec2(max(_e577, 0.00001f))), vec2<f32>(-0.64f, 0.77f)) * smoothstep(0.35f, 0.75f, _e579)) * (1f - smoothstep(1.35f, 1.7f, _e579)));
let _e590 = (*d_1);
let _e591 = max(_e590, 0f);
let _e596 = (*d_1);
let _e599 = (*d_1);
let _e604 = gC;
gC = (_e604 * (1f - ((((_e531 * 0.3f) * exp((_e591 * -34f))) * smoothstep(-0.004f, 0f, _e596)) * (1f - smoothstep(0.03f, 0.09f, _e599)))));
let _e606 = (*d_1);
if (_e606 > 0.01f) {
return 0f;
}
let _e608 = (*d_1);
let _e611 = clamp((_e608 * -33.333336f), 0f, 1f);
let _e612 = (1f - _e611);
let _e613 = (*d_1);
param_12 = _e613;
let _e614 = (*pig_1);
param_13 = _e614;
param_14 = 1f;
let _e615 = fsLay_f((&param_12), (&param_13), (&param_14));
let _e616 = (_e615 * _e531);
let _e623 = gC;
gC = (_e623 * (1f + (_e616 * ((((_e612 * _e612) * _e588) * 0.7f) + 0.1f))));
let _e633 = gC;
gC = (_e633 + vec3(((((_e616 * 0.3f) * smoothstep(0.75f, 1f, _e588)) * smoothstep(0.12f, 0.35f, _e611)) * (1f - smoothstep(0.35f, 0.75f, _e611)))));
return _e615;
}
let _e636 = (*d_1);
if (_e636 > 0.01f) {
phi_5577_ = 0f;
} else {
let _e638 = gN;
let _e640 = gN;
let _e642 = (*lv);
let _e645 = (*d_1);
param_15 = _e645;
let _e646 = (*pig_1);
param_16 = _e646;
param_17 = (select(0.66f, 0.5f, _e638) + (select(0.34f, 0.5f, _e640) * _e642));
let _e647 = fsLay_f((&param_15), (&param_16), (&param_17));
phi_5577_ = _e647;
}
let _e649 = phi_5577_;
return _e649;
}
fn fsCoil_f(q_1: ptr<function, vec2<f32>>, z: ptr<function, f32>, lv_1: ptr<function, f32>) {
var r_1: vec2<f32>;
var param_18: f32;
var param_19: vec3<f32>;
var param_20: f32;
var param_21: i32;
var param_22: f32;
var param_23: vec3<f32>;
var param_24: f32;
let _e528 = (*q_1);
let _e529 = (_e528 - vec2<f32>(0f, 0.53f));
r_1 = _e529;
let _e531 = r_1[1u];
let _e533 = r_1[0u];
let _e536 = (atan2(_e531, (_e533 + 0.00001f)) * 0.15915494f);
let _e537 = length(_e529);
let _e543 = (_e536 + clamp(floor((((_e537 * 3.3333333f) - _e536) + 0.5f)), 0f, 2f));
let _e550 = gSlow[2u];
let _e556 = (*lv_1);
let _e563 = (*z);
param_18 = ((max((abs((_e537 - (0.3f * _e543))) - ((0.05f + (0.02f * sin((((_e543 * 4f) + 1f) + (0.6f * _e550))))) * (0.75f + (0.6f * _e556)))), (0.25f - _e543)) * _e563) * 0.9f);
let _e566 = gOver;
param_19 = _e566;
let _e567 = (*lv_1);
param_20 = _e567;
let _e568 = fsMark_f((&param_18), (&param_19), (&param_20));
let _e570 = (*lv_1);
let _e573 = (*z);
param_21 = 1i;
let _e575 = fsPig_f((&param_21));
param_22 = (((_e537 - 0.08f) - (0.07f * _e570)) * _e573);
param_23 = _e575;
let _e576 = (*lv_1);
param_24 = _e576;
let _e577 = fsMark_f((&param_22), (&param_23), (&param_24));
return;
}
fn fsSeed_f(q_2: ptr<function, vec2<f32>>, z_1: ptr<function, f32>, lv_2: ptr<function, f32>) {
var r_2: vec2<f32>;
var param_25: f32;
var param_26: vec3<f32>;
var param_27: f32;
var param_28: f32;
var param_29: vec3<f32>;
var param_30: f32;
var param_31: i32;
var param_32: f32;
var param_33: vec3<f32>;
var param_34: f32;
var phi_5586_: f32;
let _e531 = (*q_2);
r_2 = (_e531 - vec2<f32>(0f, 0.95f));
let _e534 = r_2[1u];
let _e536 = r_2[1u];
let _e540 = r_2[0u];
r_2[0u] = (_e540 + (((0.1f * _e534) * _e536) - 0.06f));
let _e542 = r_2;
let _e547 = max(length((_e542 - vec2<f32>(0.62f, 0f))), length((_e542 + vec2<f32>(0.62f, 0f))));
let _e550 = (*q_2)[0u];
let _e552 = (*q_2)[1u];
let _e555 = (*q_2)[1u];
let _e562 = (*q_2)[1u];
let _e568 = (*q_2)[1u];
let _e574 = given.uOwn[3i];
if (_e574 > 0f) {
let _e576 = (*q_2)[0u];
phi_5586_ = (abs(_e576) - 0.36f);
} else {
phi_5586_ = -1f;
}
let _e580 = phi_5586_;
let _e583 = (*z_1);
param_25 = (max(((abs((_e550 + (((0.6f * (_e552 - 1.72f)) * (_e555 - 1.72f)) * 1.8f))) * 0.8f) - mix(0.06f, 0.015f, clamp(((_e562 - 1.7f) * 1.8f), 0f, 1f))), max((abs((_e568 - 1.98f)) - 0.3f), _e580)) * _e583);
let _e585 = gInk;
param_26 = _e585;
let _e586 = (*lv_2);
param_27 = _e586;
let _e587 = fsMark_f((&param_25), (&param_26), (&param_27));
let _e588 = (*z_1);
param_28 = ((_e547 - 1.1f) * _e588);
let _e590 = gInk;
param_29 = _e590;
let _e591 = (*lv_2);
param_30 = _e591;
let _e592 = fsMark_f((&param_28), (&param_29), (&param_30));
let _e594 = r_2[0u];
let _e596 = r_2[1u];
let _e598 = r_2[1u];
let _e601 = (*lv_2);
let _e605 = (*z_1);
param_31 = 3i;
let _e607 = fsPig_f((&param_31));
param_32 = (max((_e547 + -1.07f), (((0.02f - _e594) + ((0.12f * _e596) * _e598)) - (0.2f * _e601))) * _e605);
param_33 = _e607;
let _e608 = (*lv_2);
param_34 = _e608;
let _e609 = fsMark_f((&param_32), (&param_33), (&param_34));
return;
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e520 = (*b);
let _e521 = (*a);
let _e524 = (*k_2);
let _e527 = clamp((0.5f + ((0.5f * (_e520 - _e521)) / _e524)), 0f, 1f);
let _e528 = (*b);
let _e529 = (*a);
let _e531 = (*k_2);
return (mix(_e528, _e529, _e527) - ((_e531 * _e527) * (1f - _e527)));
}
fn fsHook_f(q_3: ptr<function, vec2<f32>>, z_2: ptr<function, f32>, lv_3: ptr<function, f32>) {
var m: vec2<f32>;
var param_35: i32;
var param_36: f32;
var param_37: vec3<f32>;
var param_38: f32;
var k_3: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec3<f32>;
var param_44: f32;
var phi_1226_: bool;
var phi_5584_: f32;
var phi_5585_: f32;
let _e532 = (*q_3);
let _e533 = (*lv_3);
m = ((_e532 - vec2<f32>(0.33f, (1.14f - (0.06f * _e533)))) * vec2<f32>(1.45f, 0.8f));
let _e540 = m[1u];
let _e542 = m[1u];
let _e544 = m[1u];
let _e548 = m[0u];
m[0u] = (_e548 + (((0.22f * _e540) * _e542) + (0.08f * _e544)));
let _e550 = m[1u];
let _e553 = m[0u];
m[0u] = (_e553 * (1f + (0.5f * _e550)));
let _e555 = m;
let _e558 = (*lv_3);
let _e561 = (*z_2);
param_35 = 1i;
let _e564 = fsPig_f((&param_35));
let _e565 = (*lv_3);
param_36 = ((((length(_e555) - 0.19f) - (0.13f * _e558)) * _e561) * 0.75f);
param_37 = _e564;
param_38 = (0.5f + (0.5f * _e565));
let _e568 = fsMark_f((&param_36), (&param_37), (&param_38));
let _e570 = (*q_3)[1u];
let _e572 = clamp((_e570 * 0.7407407f), 0f, 1f);
let _e578 = (*q_3);
let _e580 = ((_e578 - vec2<f32>(0.335f, 1.35f)) * vec2<f32>(1f, 0.86f));
k_3 = _e580;
let _e582 = k_3[0u];
let _e584 = length(_e580);
let _e589 = k_3[0u];
let _e594 = (*q_3)[0u];
let _e599 = (*q_3)[1u];
let _e601 = (*q_3)[1u];
let _e605 = max(((abs((_e594 + (0.11f * sin((3.1415927f * _e572))))) * 0.98f) - mix(0.02f, 0.083f, (_e572 * _e572))), max((_e599 - 1.36f), (-0.02f - _e601)));
let _e606 = (*q_3)[1u];
let _e607 = (_e606 > 1.32f);
phi_1226_ = _e607;
if !(_e607) {
let _e609 = (*q_3)[0u];
phi_1226_ = (_e609 > 0.3f);
}
let _e612 = phi_1226_;
phi_5584_ = _e605;
if _e612 {
let _e614 = (*q_3)[1u];
phi_5584_ = min(_e605, (abs(((_e584 - 0.335f) - (0.03f * _e589))) - (mix(0.115f, 0.085f, (0.5f - ((0.5f * _e582) / max(_e584, 0.0001f)))) * (1f - (0.45f * clamp((1.3f - _e614), 0f, 1f))))));
}
let _e623 = phi_5584_;
let _e624 = (*q_3)[0u];
phi_5585_ = _e623;
if (_e624 > 0.3f) {
let _e626 = (*q_3)[1u];
let _e628 = (*q_3)[0u];
phi_5585_ = max(_e623, ((1.08f - _e626) + (0.4f * (0.6f - _e628))));
}
let _e634 = phi_5585_;
let _e635 = (*q_3);
let _e639 = (*lv_3);
param_39 = _e634;
param_40 = ((length((_e635 - vec2<f32>(0.56f, 1.09f))) - 0.1f) - (0.05f * _e639));
param_41 = 0.08f;
let _e642 = smin_f((&param_39), (&param_40), (&param_41));
let _e643 = (*z_2);
param_42 = (_e642 * _e643);
let _e645 = gOver;
param_43 = _e645;
let _e646 = (*lv_3);
param_44 = _e646;
let _e647 = fsMark_f((&param_42), (&param_43), (&param_44));
return;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e518 = (*n);
return fract((sin((_e518 * 127.1f)) * 43758.547f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e518 = (*x);
let _e520 = (clamp(_e518, 0f, 1f) * 15f);
let _e522 = i32(floor(_e520));
let _e525 = given.uBands[_e522];
let _e530 = given.uBands[min((_e522 + 1i), 15i)];
return mix(_e525, _e530, fract(_e520));
}
fn fsComb_f(q_4: ptr<function, vec2<f32>>, z_3: ptr<function, f32>, lv_4: ptr<function, f32>) {
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: i32;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: f32;
var phi_5587_: i32;
let _e530 = (*q_4)[0u];
let _e534 = clamp(floor(((_e530 * 3.7037036f) + 0.5f)), -4f, 4f);
param_45 = ((_e534 + 4f) * 0.125f);
let _e537 = band_f((&param_45));
let _e539 = given.uEnergy;
let _e542 = min((_e537 * (0.5f + _e539)), 1f);
let _e544 = (*q_4)[1u];
let _e546 = (*q_4)[0u];
let _e548 = (*q_4)[0u];
let _e550 = ((_e544 - 0.16f) + ((0.16f * _e546) * _e548));
param_46 = (_e534 + 9f);
let _e552 = hash11_f((&param_46));
let _e556 = ((0.3f + (0.2f * _e552)) + (1.1f * _e542));
let _e557 = (*q_4)[0u];
let _e571 = length(vec2<f32>(((_e557 - (_e534 * 0.27f)) - (((0.012f * _e534) + (0.05f * sin((_e534 * 2f)))) * max(_e550, 0f))), (_e550 - clamp(_e550, 0f, _e556))));
let _e578 = (*q_4)[0u];
let _e582 = (*q_4)[0u];
let _e587 = (*z_3);
let _e589 = (*lv_4);
param_47 = (min((_e571 - mix(0.085f, 0.03f, clamp((_e550 / _e556), 0f, 1f))), max((((abs(_e550) - 0.075f) - (0.03f * _e578)) * 0.9f), (abs(_e582) - 1.2f))) * _e587);
let _e591 = gOver;
param_48 = _e591;
param_49 = max(_e589, _e542);
let _e592 = fsMark_f((&param_47), (&param_48), (&param_49));
if (((_e534 == -2f) || (_e534 == 1f)) || (_e534 == 2f)) {
let _e601 = (*z_3);
if (_e534 < 0f) {
phi_5587_ = 0i;
} else {
phi_5587_ = select(3i, 2i, (_e534 < 1.5f));
}
let _e607 = phi_5587_;
param_50 = _e607;
let _e608 = fsPig_f((&param_50));
let _e609 = (*lv_4);
param_51 = (max((_e571 - 0.06f), (0.2f - _e550)) * _e601);
param_52 = _e608;
param_53 = max(_e609, _e542);
let _e611 = fsMark_f((&param_51), (&param_52), (&param_53));
}
return;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e518 = (*a_1);
let _e519 = cos(_e518);
let _e520 = (*a_1);
let _e521 = sin(_e520);
return mat2x2<f32>(vec2<f32>(_e519, -(_e521)), vec2<f32>(_e521, _e519));
}
fn fsFork_f(q_5: ptr<function, vec2<f32>>, z_4: ptr<function, f32>, lv_5: ptr<function, f32>) {
var param_54: f32;
var param_55: i32;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: f32;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: f32;
let _e528 = (*q_5);
let _e529 = (*lv_5);
param_54 = -0.22f;
let _e534 = rot_f((&param_54));
let _e535 = (_e534 * (_e528 - vec2<f32>(-0.23f, (1.3f + (0.1f * _e529)))));
let _e544 = (*lv_5);
let _e547 = (*z_4);
param_55 = 2i;
let _e550 = fsPig_f((&param_55));
let _e551 = (*lv_5);
param_56 = ((((length(((_e535 + (sin((_e535.yx * 9f)) * 0.04f)) * vec2<f32>(1.5f, 1f))) - 0.24f) - (0.16f * _e544)) * _e547) * 0.8f);
param_57 = _e550;
param_58 = (0.5f + (0.5f * _e551));
let _e554 = fsMark_f((&param_56), (&param_57), (&param_58));
let _e556 = (*q_5)[0u];
let _e558 = select(1.5f, 2.7f, (_e556 < 0f));
let _e560 = (*q_5)[1u];
let _e562 = (*q_5)[0u];
let _e564 = (*q_5)[0u];
let _e570 = (*q_5)[0u];
let _e572 = (*q_5)[0u];
let _e577 = (*q_5)[0u];
let _e583 = (*q_5)[1u];
let _e585 = (*q_5)[0u];
let _e588 = (*q_5)[0u];
let _e593 = (*q_5)[0u];
let _e594 = (*q_5)[1u];
let _e600 = (*q_5)[1u];
let _e607 = (*q_5)[1u];
let _e609 = (*q_5)[1u];
let _e614 = (*z_4);
param_59 = (min(max(((abs(((_e560 - 0.83f) - ((_e558 * _e562) * _e564))) / sqrt((1f + ((((4f * _e558) * _e558) * _e570) * _e572)))) - mix(0.085f, 0.03f, clamp((abs(_e577) * 1.8f), 0f, 1f))), (((_e583 - 1.35f) + (0.35f * _e585)) - select(0.15f, 0.1f, (_e588 < 0f)))), max((abs((_e593 - (0.05f * sin((_e594 * 2.4f))))) - mix(0.028f, 0.072f, (1f - (abs((_e600 - 0.9f)) * 0.9090909f)))), max((_e607 - 1.98f), -(_e609)))) * _e614);
let _e616 = gOver;
param_60 = _e616;
let _e617 = (*lv_5);
param_61 = _e617;
let _e618 = fsMark_f((&param_59), (&param_60), (&param_61));
return;
}
fn fsRing_f(q_6: ptr<function, vec2<f32>>, z_5: ptr<function, f32>, lv_6: ptr<function, f32>) {
var param_62: i32;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: f32;
var param_66: i32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: f32;
let _e528 = (*q_6);
let _e530 = (_e528 + vec2<f32>(0.06f, -0.9f));
let _e531 = (_e528 - vec2<f32>(0.06f, 0.79999995f));
let _e545 = (*lv_6);
let _e551 = gC;
param_62 = 4i;
let _e552 = fsPig_f((&param_62));
let _e556 = gA;
let _e563 = given.uHits;
gC = mix(_e551, _e552, vec3((((1f - smoothstep(-0.16f, 0.12f, ((length((_e528 - vec2<f32>(0.03f, 0.87f))) - 0.5f) + ((_e556 - 0.5f) * 0.3f)))) * clamp((_e563 * 1.2f), 0f, 1f)) * 0.95f)));
let _e570 = (*z_5);
let _e572 = (*lv_6);
let _e574 = given.uMic;
param_63 = (max(max((length(_e530) - 0.88f), (0.64f - length((_e528 + vec2<f32>(-0.02f, -0.91999996f))))), (dot(_e530, vec2<f32>(0.953f, 0.301f)) - 0.02f)) * _e570);
let _e576 = gOver;
param_64 = _e576;
param_65 = max(_e572, _e574);
let _e577 = fsMark_f((&param_63), (&param_64), (&param_65));
let _e578 = (*z_5);
param_66 = 4i;
let _e580 = fsPig_f((&param_66));
let _e581 = (*lv_6);
param_67 = (max(((abs((length(_e531) - 0.79f)) - 0.07f) - (0.04f * _e545)), (0.1f - dot(_e531, vec2<f32>(0.953f, 0.301f)))) * _e578);
param_68 = _e580;
param_69 = max(_e581, _e574);
let _e583 = fsMark_f((&param_67), (&param_68), (&param_69));
return;
}
fn fsPebble_f(q_7: ptr<function, vec2<f32>>, z_6: ptr<function, f32>, lv_7: ptr<function, f32>) {
var r_3: vec2<f32>;
var param_70: i32;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: f32;
var phi_5580_: f32;
var phi_5582_: vec3<f32>;
let _e528 = (*q_7);
let _e529 = (_e528 - vec2<f32>(0f, 0.86f));
let _e530 = _e529.yx;
let _e540 = (_e529 + ((sin(((_e530 * 2.1f) + vec2<f32>(0.5f, 2f))) * 0.13f) - (sin(((_e530 * 4.3f) + vec2<f32>(1f, 1f))) * 0.05f)));
r_3 = _e540;
let _e544 = (*z_6);
let _e546 = (((length((_e540 * vec2<f32>(0.92f, 1.12f))) - 0.84f) * _e544) * 0.9f);
param_70 = 0i;
let _e547 = fsPig_f((&param_70));
let _e548 = gN;
if _e548 {
let _e549 = (*lv_7);
phi_5580_ = (0.6f + (0.4f * _e549));
} else {
let _e552 = (*lv_7);
phi_5580_ = (0.92f - (0.2f * _e552));
}
let _e556 = phi_5580_;
let _e558 = gA;
let _e563 = r_3[0u];
let _e567 = r_3[1u];
let _e574 = ((_e547 * _e556) * (((1f + (0.22f * (_e558 - 0.5f))) + (0.12f * clamp(((0.5f - (0.5f * _e563)) + (0.5f * _e567)), 0f, 1f))) - 0.06f));
let _e575 = (*lv_7);
param_71 = _e546;
param_72 = _e574;
param_73 = (0.5f + (0.5f * _e575));
let _e578 = fsMark_f((&param_71), (&param_72), (&param_73));
gIn = _e578;
let _e579 = r_3[1u];
let _e581 = (*lv_7);
let _e584 = r_3[0u];
let _e587 = r_3[0u];
let _e589 = r_3[0u];
let _e593 = (*z_6);
let _e596 = gN;
if _e596 {
phi_5582_ = (_e574 * 0.42f);
} else {
let _e599 = gInk;
phi_5582_ = mix((_e574 * 0.4f), _e599, vec3<f32>(0.45f, 0.45f, 0.45f));
}
let _e602 = phi_5582_;
param_74 = max((_e546 + 0.006f), (((((_e579 + 0.36f) - (0.14f * _e581)) + (0.32f * _e584)) - ((0.22f * _e587) * _e589)) * _e593));
param_75 = _e602;
param_76 = 0.8f;
let _e603 = fsMark_f((&param_74), (&param_75), (&param_76));
return;
}
fn fsLit_f(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e518 = (*c_7);
let _e521 = given.uOwn[6i];
let _e524 = gV;
return (_e518 * (1f + ((0.35f * max(_e521, 0f)) * _e524)));
}
fn fsKite_f(i: ptr<function, i32>, kind: ptr<function, i32>) {
var r_4: vec2<f32>;
var param_77: i32;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: i32;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: vec3<f32>;
var param_95: f32;
var phi_5591_: f32;
let _e541 = given.uOwn[2i];
let _e544 = clamp((_e541 * -1.4f), 0f, 1f);
let _e545 = (*i);
let _e546 = f32(_e545);
let _e550 = (0.62f + (0.14f * sin((_e546 * 2.1f))));
let _e551 = gQ;
r_4 = (_e551 - vec2<f32>(0f, 1f));
let _e554 = r_4[1u];
let _e555 = (_e554 - 0.28f);
let _e557 = r_4[0u];
let _e560 = select(1.22f, 0.62f, (_e555 > 0f));
let _e562 = abs(_e555);
let _e572 = ((((((abs(_e557) / _e550) + (_e562 / _e560)) - _e544) * _e550) * _e560) / sqrt(((_e550 * _e550) + (_e560 * _e560))));
let _e573 = (*kind);
param_77 = _e573;
let _e574 = fsPig_f((&param_77));
let _e575 = gV;
let _e578 = gA;
param_78 = (_e574 * ((0.8f + (0.3f * _e575)) + (0.2f * _e578)));
let _e582 = fsLit_f((&param_78));
let _e583 = gZ;
let _e585 = gV;
param_79 = (_e572 * _e583);
param_80 = _e582;
param_81 = (0.6f + (0.4f * _e585));
let _e588 = fsMark_f((&param_79), (&param_80), (&param_81));
let _e591 = given.uOwn[3i];
if (_e591 >= 0f) {
let _e594 = (*i);
if ((_e594 & 1i) == 0i) {
let _e597 = r_4[0u];
phi_5591_ = (-(_e597) * _e555);
} else {
let _e600 = r_4[0u];
phi_5591_ = -(_e600);
}
let _e603 = phi_5591_;
let _e605 = gZ;
let _e608 = gInk;
param_82 = (max((_e572 + 0.03f), _e603) * _e605);
param_83 = mix((_e582 * 0.5f), _e608, vec3<f32>(0.3f, 0.3f, 0.3f));
param_84 = 0.85f;
let _e610 = fsMark_f((&param_82), (&param_83), (&param_84));
}
let _e611 = r_4[0u];
let _e617 = gZ;
param_85 = (max((min(abs(_e611), _e562) - 0.014f), (_e572 + 0.01f)) * _e617);
let _e619 = gOver;
param_86 = _e619;
let _e620 = gV;
param_87 = _e620;
let _e621 = fsMark_f((&param_85), (&param_86), (&param_87));
let _e623 = r_4[1u];
let _e624 = ((-0.94f * _e544) - _e623);
if ((_e624 > -0.05f) && (_e624 < 1.5f)) {
let _e628 = r_4[0u];
let _e631 = given.uTime;
let _e641 = abs((_e628 - ((0.16f * sin((((_e624 * 4f) - (_e631 * 0.9f)) + _e546))) * clamp((_e624 * 1.6f), 0f, 1f))));
let _e645 = gZ;
param_88 = (max((_e641 - 0.016f), (_e624 - 1.35f)) * _e645);
let _e647 = gInk;
param_89 = _e647;
let _e648 = gV;
param_90 = _e648;
let _e649 = fsMark_f((&param_88), (&param_89), (&param_90));
if ((_e624 > 0.1f) && (_e624 < 1.3f)) {
let _e663 = gZ;
let _e665 = (*kind);
let _e666 = (_e665 + 1i);
param_91 = (_e666 - (i32(floor((f32(_e666) / f32(4i)))) * 4i));
let _e674 = fsPig_f((&param_91));
param_92 = _e674;
let _e675 = fsLit_f((&param_92));
param_93 = (max((_e641 - 0.14f), (((0.4f * abs((fract((_e624 * 2.5f)) - 0.5f))) - 0.02f) - (0.45f * _e641))) * _e663);
param_94 = _e675;
let _e676 = gV;
param_95 = _e676;
let _e677 = fsMark_f((&param_93), (&param_94), (&param_95));
}
}
return;
}
fn fsRound_f(i_1: ptr<function, i32>, kind_1: ptr<function, i32>) {
var param_96: i32;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: i32;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: vec3<f32>;
var param_108: f32;
var phi_5588_: f32;
var phi_5590_: vec3<f32>;
let _e534 = given.uOwn[2i];
let _e536 = clamp((_e534 * 1.4f), 0f, 1f);
let _e537 = (*i_1);
let _e538 = f32(_e537);
let _e539 = gQ;
let _e540 = (_e539 - vec2<f32>(0f, 0.95f));
let _e541 = length(_e540);
let _e546 = given.uTime;
let _e551 = ((_e538 * 1.9f) + (0.4f * sin(((_e546 * 0.05f) + _e538))));
let _e552 = (*kind_1);
param_96 = _e552;
let _e553 = fsPig_f((&param_96));
let _e554 = gV;
let _e557 = gA;
param_97 = (_e553 * ((0.8f + (0.3f * _e554)) + (0.2f * _e557)));
let _e561 = fsLit_f((&param_97));
let _e562 = (*i_1);
let _e564 = (*i_1);
phi_5588_ = (_e541 - (0.8f * _e536));
if ((_e562 == 2i) || (_e564 == 4i)) {
let _e570 = gV;
phi_5588_ = (abs((_e541 - (0.62f * _e536))) - ((0.12f + (0.07f * _e570)) * _e536));
}
let _e576 = phi_5588_;
let _e577 = gZ;
let _e579 = gV;
param_98 = (_e576 * _e577);
param_99 = _e561;
param_100 = (0.6f + (0.4f * _e579));
let _e582 = fsMark_f((&param_98), (&param_99), (&param_100));
let _e583 = (*i_1);
if (_e583 == 4i) {
let _e585 = gC;
param_101 = 4i;
let _e586 = fsPig_f((&param_101));
let _e590 = given.uHits;
gC = mix(_e585, _e586, vec3(((1f - smoothstep(0.3f, 0.48f, _e541)) * clamp((_e590 * 1.2f), 0f, 1f))));
}
let _e596 = (*i_1);
let _e598 = (*i_1);
if ((_e596 == 2i) || (_e598 == 4i)) {
let _e603 = gZ;
let _e605 = gInk;
param_102 = _e605;
let _e606 = fsLit_f((&param_102));
param_103 = ((_e541 - (0.2f * _e536)) * _e603);
param_104 = _e606;
let _e607 = gV;
param_105 = _e607;
let _e608 = fsMark_f((&param_103), (&param_104), (&param_105));
return;
}
let _e616 = gV;
let _e627 = gZ;
let _e629 = (*i_1);
let _e631 = (*i_1);
if ((_e629 == 1i) || (_e631 == 5i)) {
let _e634 = gInk;
phi_5590_ = _e634;
} else {
phi_5590_ = (_e561 * 0.42f);
}
let _e637 = phi_5590_;
param_106 = (max((_e576 + 0.02f), ((0.82f * _e536) - length((_e540 - ((vec2<f32>(cos(_e551), sin(_e551)) * ((0.5f + (0.25f * sin((_e538 * 2.3f)))) + (0.2f * _e616))) * _e536))))) * _e627);
param_107 = _e637;
param_108 = 0.8f;
let _e638 = fsMark_f((&param_106), (&param_107), (&param_108));
return;
}
fn fsInks_f(lv_8: ptr<function, f32>) {
var phi_5579_: vec3<f32>;
let _e518 = gN;
if _e518 {
let _e519 = (*lv_8);
phi_5579_ = mix(vec3<f32>(0.54f, 0.5f, 0.41f), vec3<f32>(0.93f, 0.86f, 0.71f), vec3((0.3f + (0.7f * _e519))));
} else {
let _e524 = (*lv_8);
phi_5579_ = mix(vec3<f32>(0.15f, 0.155f, 0.18f), vec3<f32>(0.04f, 0.035f, 0.045f), vec3(_e524));
}
let _e528 = phi_5579_;
gInk = _e528;
let _e531 = given.uOwn[0i];
let _e533 = gN;
if ((_e531 > 0f) && _e533) {
let _e535 = gInk;
let _e536 = (*lv_8);
gInk = mix(_e535, mix(vec3<f32>(0.3f, 0.27f, 0.25f), vec3<f32>(0.07f, 0.06f, 0.06f), vec3(_e536)), vec3(_e531));
}
let _e541 = gInk;
let _e542 = gN;
let _e545 = gIn;
gOver = mix(_e541, select(vec3<f32>(0.93f, 0.87f, 0.7f), vec3<f32>(0.1f, 0.08f, 0.08f), vec3(_e542)), vec3(_e545));
return;
}
fn fsSpot_f(d_2: ptr<function, f32>, pig_2: ptr<function, vec3<f32>>) {
let _e519 = gC;
let _e520 = (*pig_2);
let _e521 = gPx;
let _e523 = gPx;
let _e524 = (*d_2);
let _e525 = gT;
gC = mix(_e519, _e520, vec3((1f - smoothstep(-(_e521), _e523, (_e524 + ((_e525 - 0.5f) * 0.0024f))))));
return;
}
fn fsDip_f(x_1: ptr<function, f32>) -> f32 {
let _e519 = given.uCue;
if (_e519 < 0.004f) {
return 0f;
}
let _e521 = (*x_1);
let _e523 = (_e521 - mix(1f, -1f, _e519));
return (((-0.17f * _e519) * (1f - _e519)) * exp(((-(_e523) * _e523) * 6f)));
}
fn fsHold_f(x_2: ptr<function, f32>) -> f32 {
var phi_5574_: f32;
var phi_5575_: f32;
let _e518 = (*x_2);
let _e519 = gW;
let _e520 = (_e518 / _e519);
let _e521 = gN;
if _e521 {
phi_5574_ = (-0.29f - (0.05f * _e520));
} else {
phi_5574_ = (-0.318f + (0.035f * _e520));
}
let _e527 = phi_5574_;
let _e530 = gNarrow;
let _e537 = given.uTime;
let _e543 = given.uLow;
let _e546 = given.uEnergy;
let _e551 = given.uTravel;
let _e554 = sin(((_e520 * 8.3f) + (_e551 * 0.4f)));
let _e557 = ((_e527 + (((0.11f * _e520) * _e520) * (1f - (0.6f * _e530)))) + ((0.012f * sin(((_e520 * 4.1f) + (_e537 * 0.21f)))) + ((0.005f + ((0.012f * _e543) * _e546)) * _e554)));
let _e560 = given.uOwn[4i];
phi_5575_ = _e557;
if (_e560 < 0f) {
phi_5575_ = mix(_e557, (-0.3f + (0.004f * _e554)), -(_e560));
}
let _e567 = phi_5575_;
return _e567;
}
fn fsHang_f(i_2: ptr<function, i32>, w: ptr<function, vec2<f32>>, lv_9: ptr<function, f32>, day: ptr<function, vec3<f32>>, dark: ptr<function, vec3<f32>>, tall: ptr<function, vec3<f32>>, onD: ptr<function, vec2<f32>>, onN: ptr<function, vec2<f32>>, kind_2: ptr<function, i32>, m_1: ptr<function, vec4<f32>>, box: ptr<function, vec3<f32>>) -> bool {
var s: vec3<f32>;
var on: vec2<f32>;
var t: vec3<f32>;
var param_109: f32;
var param_110: f32;
var c_8: vec2<f32>;
var a_2: vec2<f32>;
var param_111: f32;
var param_112: i32;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var ax: vec2<f32>;
var param_121: f32;
var param_122: i32;
var param_123: i32;
var param_124: i32;
var param_125: i32;
var phi_5607_: vec3<f32>;
var phi_5608_: vec3<f32>;
var phi_5609_: vec3<f32>;
var phi_5610_: vec3<f32>;
var phi_5611_: vec3<f32>;
var phi_2743_: bool;
var phi_5612_: f32;
var phi_5613_: f32;
var phi_5614_: f32;
var phi_2915_: bool;
var phi_2922_: bool;
var phi_5617_: f32;
var phi_5618_: f32;
var phi_2961_: bool;
var phi_2969_: bool;
var phi_5620_: vec3<f32>;
var phi_5624_: vec3<f32>;
var phi_3111_: bool;
var phi_5625_: f32;
var phi_5626_: f32;
var phi_3290_: bool;
var phi_5630_: vec2<f32>;
var phi_3644_: bool;
var phi_3651_: bool;
var phi_3660_: bool;
var phi_3674_: bool;
var phi_3681_: bool;
var phi_3689_: bool;
let _e551 = gN;
let _e552 = (*dark);
let _e553 = (*day);
s = select(_e553, _e552, vec3(_e551));
let _e556 = gN;
let _e557 = (*onN);
let _e558 = (*onD);
on = select(_e558, _e557, vec2(_e556));
let _e561 = gWide;
let _e563 = s[0u];
s[0u] = (_e563 * _e561);
let _e565 = gWide;
let _e567 = on[0u];
on[0u] = (_e567 * _e565);
let _e569 = s;
let _e570 = (*tall);
let _e571 = gNarrow;
s = mix(_e569, _e570, vec3(_e571));
let _e574 = on[0u];
let _e576 = (*tall)[0u];
let _e578 = gNarrow;
on[0u] = mix(_e574, (_e576 * 0.9f), _e578);
let _e580 = (*lv_9);
let _e581 = gK;
(*lv_9) = clamp((_e580 * _e581), 0f, 1f);
let _e584 = (*i_2);
let _e587 = ((f32(_e584) * 3f) + 1f);
let _e591 = (_e587 - (floor((_e587 / 7f)) * 7f));
let _e594 = given.uOwn[4i];
if (_e594 < 0f) {
let _e596 = s;
let _e599 = gW;
let _e603 = -(_e594);
s = mix(_e596, vec3<f32>(((((_e591 - 3f) * 0.25f) * _e599) * 1.1235955f), -0.17f, 0.12f), vec3(_e603));
let _e606 = on[0u];
let _e607 = s[0u];
on[0u] = mix(_e606, _e607, _e603);
}
if (_e594 > 0f) {
let _e610 = (*i_2);
if (_e610 == 0i) {
phi_5611_ = vec3<f32>(0.42f, -0.2f, 0.3f);
} else {
let _e612 = (*i_2);
if (_e612 == 1i) {
phi_5610_ = vec3<f32>(-0.62f, -0.05f, 0.14f);
} else {
let _e614 = (*i_2);
if (_e614 == 2i) {
phi_5609_ = vec3<f32>(-0.22f, 0.2f, 0.1f);
} else {
let _e616 = (*i_2);
if (_e616 == 3i) {
phi_5608_ = vec3<f32>(-0.38f, -0.24f, 0.17f);
} else {
let _e618 = (*i_2);
if (_e618 == 4i) {
phi_5607_ = vec3<f32>(0.04f, -0.05f, 0.08f);
} else {
let _e620 = (*i_2);
let _e623 = (*i_2);
phi_5607_ = vec3<f32>(select(-0.06f, 0.22f, (_e620 == 5i)), select(-0.26f, 0.28f, (_e623 == 5i)), 0.06f);
}
let _e628 = phi_5607_;
phi_5608_ = _e628;
}
let _e630 = phi_5608_;
phi_5609_ = _e630;
}
let _e632 = phi_5609_;
phi_5610_ = _e632;
}
let _e634 = phi_5610_;
phi_5611_ = _e634;
}
let _e636 = phi_5611_;
t = _e636;
let _e637 = gW;
let _e640 = t[0u];
t[0u] = (_e640 * (_e637 * 1.1235955f));
let _e642 = s;
let _e643 = t;
s = mix(_e642, _e643, vec3(_e594));
let _e646 = on[0u];
let _e647 = t[0u];
on[0u] = mix(_e646, _e647, _e594);
}
let _e651 = given.uOwn[1i];
if (_e651 < 0f) {
let _e653 = (*i_2);
let _e655 = (*i_2);
let _e658 = (*i_2);
let _e660 = (((_e653 == 0i) || (_e655 == 4i)) || (_e658 == 3i));
let _e661 = !(_e660);
phi_2743_ = _e661;
if _e661 {
phi_2743_ = (_e651 < -0.97f);
}
let _e664 = phi_2743_;
if _e664 {
return false;
}
if _e660 {
let _e665 = (*i_2);
let _e671 = s[2u];
s[2u] = (_e671 * (1f - (select(0.5f, 1.1f, (_e665 == 3i)) * _e651)));
} else {
let _e676 = s[2u];
s[2u] = (_e676 * max((1f + _e651), 0.02f));
}
let _e678 = s[0u];
if _e661 {
let _e679 = s[0u];
phi_5613_ = _e679;
} else {
let _e680 = (*i_2);
if (_e680 == 0i) {
phi_5612_ = -0.12f;
} else {
let _e682 = (*i_2);
phi_5612_ = select(-0.5f, 0.42f, (_e682 == 4i));
}
let _e686 = phi_5612_;
phi_5613_ = _e686;
}
let _e688 = phi_5613_;
let _e690 = gNarrow;
s[0u] = mix(_e678, _e688, (-(_e651) * (1f - _e690)));
}
let _e696 = given.uOwn[7i];
let _e697 = (_e696 > 0f);
if _e697 {
let _e699 = s[1u];
let _e700 = on[0u];
param_109 = _e700;
let _e701 = fsHold_f((&param_109));
let _e705 = given.uTime;
let _e712 = s[0u];
s[0u] = (_e712 + (_e696 * (((_e699 - _e701) * 0.55f) + (0.02f * sin(((_e705 * 0.6f) + _e591))))));
let _e715 = s[1u];
let _e718 = s[1u];
s[1u] = (_e718 - ((_e696 * 0.12f) * (_e715 + 0.3f)));
}
let _e720 = (*m_1);
let _e722 = gSlow;
let _e725 = s[0u];
s[0u] = (_e725 + dot(_e720.yxwz, (_e722 * vec4<f32>(0.012f, 0.012f, 0.005f, 0.004f))));
let _e727 = on[0u];
param_110 = _e727;
let _e728 = fsDip_f((&param_110));
let _e729 = (*m_1);
let _e730 = gSlow;
let _e736 = s[1u];
s[1u] = (_e736 + (dot(_e729, (_e730 * vec4<f32>(0.01f, 0.012f, 0.006f, 0.004f))) + (1.4f * _e728)));
let _e738 = (*i_2);
if (_e738 == 4i) {
let _e740 = (*lv_9);
let _e742 = (*lv_9);
phi_5614_ = ((2.4f * _e740) * (1f - _e742));
} else {
let _e745 = (*lv_9);
phi_5614_ = _e745;
}
let _e747 = phi_5614_;
let _e751 = s[2u];
s[2u] = (_e751 * (0.92f + (0.16f * _e747)));
let _e753 = (*w);
let _e754 = s;
let _e756 = (_e753 - _e754.xy);
let _e757 = s[2u];
let _e759 = (_e756 - vec2<f32>(0f, _e757));
c_8 = _e759;
let _e760 = (*i_2);
let _e763 = s[2u];
let _e765 = max((select(1.6f, 2.2f, (_e760 == 4i)) * _e763), 0.18f);
let _e766 = (_e696 != 0f);
phi_2915_ = _e766;
if !(_e766) {
let _e770 = given.uOwn[3i];
phi_2915_ = (_e770 > 0f);
}
let _e773 = phi_2915_;
phi_2922_ = _e773;
if !(_e773) {
let _e777 = given.uOwn[2i];
phi_2922_ = (_e777 != 0f);
}
let _e780 = phi_2922_;
phi_5617_ = _e765;
if _e780 {
phi_5617_ = ((_e765 * 1.5f) + 0.1f);
}
let _e784 = phi_5617_;
let _e787 = given.uOwn[6i];
let _e788 = (_e787 > 0f);
phi_5618_ = _e784;
if _e788 {
let _e789 = s[2u];
phi_5618_ = max(_e784, (3f * _e789));
}
let _e793 = phi_5618_;
let _e795 = (*w)[0u];
let _e796 = on[0u];
let _e797 = s[0u];
let _e800 = (_e795 < (min(_e796, _e797) - _e793));
phi_2961_ = _e800;
if !(_e800) {
let _e802 = (*w)[0u];
let _e803 = on[0u];
let _e804 = s[0u];
phi_2961_ = (_e802 > (max(_e803, _e804) + _e793));
}
let _e809 = phi_2961_;
phi_2969_ = _e809;
if !(_e809) {
let _e812 = c_8[1u];
phi_2969_ = (_e812 > _e793);
}
let _e815 = phi_2969_;
if _e815 {
return false;
}
let _e816 = dot(_e759, _e759);
let _e817 = s[2u];
let _e818 = s[2u];
let _e821 = given.uSpace;
let _e826 = clamp((1f - (_e816 / ((_e817 * _e818) * mix(1.4f, 2.5f, _e821)))), 0f, 1f);
let _e830 = given.uOwn[0i];
let _e835 = ((_e826 * _e826) * (1f - max(abs(_e830), max(_e787, 0f))));
let _e836 = gN;
if _e836 {
let _e837 = gC;
phi_5620_ = (_e837 * (1f - (0.35f * _e835)));
} else {
let _e841 = gC;
let _e842 = gB;
phi_5620_ = mix(_e841, vec3<f32>(0.8f, 0.86f, 0.88f), vec3((_e835 * (0.16f + (0.2f * _e842)))));
}
let _e849 = phi_5620_;
gC = _e849;
let _e850 = on[0u];
let _e851 = on[0u];
param_111 = _e851;
let _e852 = fsHold_f((&param_111));
let _e854 = vec2<f32>(_e850, (_e852 + _e728));
a_2 = _e854;
let _e855 = s[1u];
let _e857 = a_2[1u];
let _e859 = max((_e855 - _e857), 0.02f);
let _e861 = (*w)[1u];
let _e862 = a_2[1u];
let _e864 = ((_e861 - _e862) / _e859);
let _e865 = gN;
let _e867 = select(vec3<f32>(0.08f, 0.08f, 0.1f), vec3<f32>(0.7f, 0.63f, 0.5f), vec3(_e865));
let _e868 = (*kind_2);
param_112 = _e868;
let _e869 = fsPig_f((&param_112));
let _e871 = (*m_1)[0u];
let _e873 = (*m_1);
let _e875 = gSlow;
let _e879 = ((0.035f * _e871) + (0.016f * dot(_e873.zw, _e875.zw)));
phi_5624_ = _e867;
if (_e830 > 0f) {
phi_5624_ = mix(_e867, vec3<f32>(0.15f, 0.13f, 0.12f), vec3(_e830));
}
let _e884 = phi_5624_;
let _e887 = given.uOwn[5i];
let _e889 = max(-(_e887), 0f);
let _e890 = (1f - _e889);
let _e893 = ((_e864 > -0.02f) && (_e864 < 1.02f));
phi_3111_ = _e893;
if _e893 {
let _e894 = (*w)[0u];
let _e896 = a_2[0u];
let _e897 = s[0u];
let _e902 = a_2[0u];
let _e903 = s[0u];
phi_3111_ = (abs((_e894 - (0.5f * (_e896 + _e897)))) < ((0.5f * abs((_e902 - _e903))) + 0.08f));
}
let _e910 = phi_3111_;
if _e910 {
let _e911 = clamp(_e864, 0f, 1f);
let _e913 = (1f - _e911);
let _e914 = ((4f * _e911) * _e913);
let _e916 = a_2[0u];
let _e917 = s[0u];
let _e919 = (2f * _e911);
let _e926 = s[0u];
let _e927 = a_2[0u];
let _e937 = ((((((_e926 - _e927) * 6f) * _e911) * _e913) + (((_e879 * 8f) * _e914) * (1f - _e919))) / _e859);
let _e938 = (*w)[0u];
let _e946 = gB;
let _e949 = (*lv_9);
let _e952 = gC;
let _e953 = gN;
if _e953 {
phi_5625_ = 0f;
} else {
let _e954 = gIn;
phi_5625_ = (0.7f * _e954);
}
let _e957 = phi_5625_;
let _e960 = gPx;
let _e962 = gPx;
let _e963 = gT;
gC = mix(_e952, mix(_e884, vec3<f32>(0.85f, 0.82f, 0.7f), vec3(_e957)), vec3((((1f - smoothstep(-(_e960), _e962, (((((abs((_e938 - (mix(_e916, _e917, ((_e911 * _e911) * (3f - _e919))) + ((_e879 * _e914) * _e914)))) / sqrt((1f + (_e937 * _e937)))) - 0.0005f) - (0.0007f * _e946)) - (0.0004f * _e949)) + (0.0012f * (_e963 - 0.5f))))) * 0.85f) * _e890)));
}
let _e973 = (*i_2);
let _e975 = (*i_2);
let _e978 = (*i_2);
if ((((_e973 == 0i) || (_e975 == 3i)) || (_e978 == 5i)) && (_e890 > 0.5f)) {
let _e983 = (*i_2);
if (_e983 == 3i) {
phi_5626_ = 0.62f;
} else {
let _e985 = (*i_2);
phi_5626_ = select(0.45f, 0.36f, (_e985 == 5i));
}
let _e989 = phi_5626_;
let _e992 = ((4f * _e989) * (1f - _e989));
let _e994 = a_2[0u];
let _e995 = s[0u];
let _e1004 = a_2[1u];
let _e1008 = (*w);
param_113 = (length(((_e1008 - vec2<f32>((mix(_e994, _e995, ((_e989 * _e989) * (3f - (2f * _e989)))) + ((_e879 * _e992) * _e992)), (_e1004 + (_e989 * _e859)))) * vec2<f32>(1f, 0.8f))) - 0.0075f);
param_114 = _e884;
fsSpot_f((&param_113), (&param_114));
}
let _e1013 = (*i_2);
let _e1014 = (_e1013 == 4i);
phi_3290_ = _e1014;
if _e1014 {
let _e1016 = given.uHits;
phi_3290_ = (_e1016 > 0.004f);
}
let _e1019 = phi_3290_;
if _e1019 {
let _e1020 = s[2u];
let _e1021 = s[2u];
let _e1023 = gN;
let _e1028 = gA;
let _e1033 = gC;
let _e1036 = given.uHits;
gC = mix(_e1033, _e869, vec3(((clamp(((1f - (_e816 / ((_e1020 * _e1021) * select(4f, 1.5f, _e1023)))) + (0.3f * (_e1028 - 0.5f))), 0f, 1f) * 0.75f) * _e1036)));
let _e1040 = (*w);
let _e1041 = s;
param_115 = (length((_e1040 - mix(_e1041.xy, _e854, vec2((1f - _e1036))))) - (0.015f * clamp((_e1036 * 4f), 0f, 1f)));
param_116 = _e869;
fsSpot_f((&param_115), (&param_116));
}
let _e1052 = (*w);
let _e1053 = (_e1052 - _e854);
let _e1056 = (0.04f * _e889);
let _e1057 = (dot(_e1053, _e1053) + _e1056);
if _e788 {
let _e1059 = s[2u];
let _e1060 = s[2u];
let _e1062 = (_e816 / (_e1059 * _e1060));
let _e1064 = (*lv_9);
let _e1077 = gC;
gC = (_e1077 + (((_e869 * _e787) * (0.15f + (0.5f * _e1064))) * ((0.5f * exp((_e1062 * -0.9f))) + (0.4f * exp((_e1062 * -3f))))));
}
let _e1079 = gN;
if _e1079 {
let _e1080 = min(_e1057, (dot(_e756, _e756) + _e1056));
if (_e1080 < 0.03f) {
let _e1085 = (*lv_9);
let _e1089 = given.uCue;
let _e1093 = gT;
let _e1102 = gNarrow;
let _e1115 = gC;
gC = (_e1115 + ((_e869 * (((1f - (0.9f * max(_e830, 0f))) * ((0.35f + (0.75f * _e1085)) + (0.5f * _e1089))) * (0.6f + (0.8f * _e1093)))) * ((0.55f / (1f + ((_e1080 * _e1080) * 9000000f))) + (((0.2f * (1f - (0.6f * _e1102))) * clamp((1f - (_e1080 * 34f)), 0f, 1f)) / (1f + (_e1080 * 300f))))));
let _e1119 = (*lv_9);
param_117 = ((sqrt(_e1080) - 0.0055f) - (0.003f * _e1119));
param_118 = mix(_e869, vec3<f32>(1f, 0.95f, 0.8f), vec3<f32>(0.6f, 0.6f, 0.6f));
fsSpot_f((&param_117), (&param_118));
}
} else {
if (_e1057 < 0.001f) {
let _e1126 = (*lv_9);
param_119 = ((sqrt(_e1057) - 0.005f) - (0.003f * _e1126));
param_120 = vec3<f32>(0.06f, 0.06f, 0.08f);
fsSpot_f((&param_119), (&param_120));
}
}
let _e1130 = on[1u];
let _e1131 = (*m_1);
let _e1133 = gSlow;
ax = normalize(vec2<f32>(1f, (_e1130 + (0.05f * dot(_e1131.wzyx, _e1133.wzyx)))));
let _e1142 = given.uTime;
let _e1146 = ((_e591 * 1.7f) + (_e1142 * (0.1f + (0.015f * _e591))));
if _e766 {
let _e1147 = ax;
if _e697 {
phi_5630_ = vec2<f32>(0.82f, -0.57f);
} else {
phi_5630_ = vec2<f32>(cos(_e1146), sin(_e1146));
}
let _e1152 = phi_5630_;
ax = normalize((mix(_e1147, _e1152, vec2(abs(_e696))) + vec2<f32>(0.0001f, 0f)));
}
let _e1158 = ax;
let _e1161 = ax[1u];
let _e1164 = ax[0u];
let _e1168 = s[2u];
gQ = (vec2<f32>(dot(_e756, _e1158), dot(_e756, vec2<f32>(-(_e1161), _e1164))) / vec2(_e1168));
if (_e696 < 0f) {
let _e1172 = ax;
let _e1174 = ax[1u];
let _e1176 = ax[0u];
let _e1180 = s[2u];
gQ = ((vec2<f32>(dot(_e759, _e1172), dot(_e759, vec2<f32>(-(_e1174), _e1176))) / vec2(_e1180)) + vec2<f32>(0f, 1f));
}
let _e1184 = s[2u];
gZ = _e1184;
let _e1185 = (*lv_9);
gV = _e1185;
let _e1186 = (*lv_9);
param_121 = _e1186;
fsInks_f((&param_121));
let _e1189 = given.uOwn[2i];
if (_e1189 != 0f) {
if (_e1189 > 0f) {
let _e1192 = (*i_2);
param_122 = _e1192;
let _e1193 = (*kind_2);
param_123 = _e1193;
fsRound_f((&param_122), (&param_123));
} else {
let _e1194 = (*i_2);
param_124 = _e1194;
let _e1195 = (*kind_2);
param_125 = _e1195;
fsKite_f((&param_124), (&param_125));
}
let _e1198 = (1f - (0.95f * abs(_e1189)));
if (_e1198 < 0.08f) {
return false;
}
let _e1200 = gZ;
gZ = (_e1200 * _e1198);
let _e1202 = gQ;
gQ = (((_e1202 - vec2<f32>(0f, 1f)) / vec2(_e1198)) + vec2<f32>(0f, 1f));
}
let _e1209 = given.uOwn[3i];
if (_e1209 > 0f) {
let _e1212 = gQ[0u];
let _e1214 = (*box)[0u];
let _e1216 = (_e1212 > (_e1214 - 1.2f));
phi_3644_ = _e1216;
if _e1216 {
let _e1217 = gQ[0u];
let _e1219 = (*box)[1u];
phi_3644_ = (_e1217 < (_e1219 + 1.2f));
}
let _e1223 = phi_3644_;
phi_3651_ = _e1223;
if _e1223 {
let _e1225 = gQ[1u];
phi_3651_ = (_e1225 > -1.2f);
}
let _e1228 = phi_3651_;
phi_3660_ = _e1228;
if _e1228 {
let _e1230 = gQ[1u];
let _e1232 = (*box)[2u];
phi_3660_ = (_e1230 < (_e1232 + 1.2f));
}
let _e1236 = phi_3660_;
return _e1236;
}
let _e1238 = gQ[0u];
let _e1240 = (*box)[0u];
let _e1241 = (_e1238 > _e1240);
phi_3674_ = _e1241;
if _e1241 {
let _e1242 = gQ[0u];
let _e1244 = (*box)[1u];
phi_3674_ = (_e1242 < _e1244);
}
let _e1247 = phi_3674_;
phi_3681_ = _e1247;
if _e1247 {
let _e1249 = gQ[1u];
phi_3681_ = (_e1249 > -0.15f);
}
let _e1252 = phi_3681_;
phi_3689_ = _e1252;
if _e1252 {
let _e1254 = gQ[1u];
let _e1256 = (*box)[2u];
phi_3689_ = (_e1254 < _e1256);
}
let _e1259 = phi_3689_;
return _e1259;
}
fn fsCrowd_f(w_1: ptr<function, vec2<f32>>) {
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var v: vec2<f32>;
var param_130: f32;
var param_131: i32;
var param_132: i32;
var param_133: vec3<f32>;
var param_134: f32;
var param_135: vec3<f32>;
var param_136: f32;
var phi_5592_: i32;
var phi_2328_: bool;
var phi_2420_: bool;
var phi_2430_: bool;
var phi_5593_: f32;
var phi_5594_: f32;
var phi_5595_: vec3<f32>;
let _e530 = gW;
let _e532 = (_e530 * 21.348314f);
let _e534 = (*w_1)[0u];
let _e535 = gW;
phi_5592_ = -1i;
loop {
let _e542 = phi_5592_;
if (_e542 <= 1i) {
let _e545 = (floor(((((_e534 / _e535) * 0.5f) + 0.5f) * _e532)) + f32(_e542));
param_126 = (_e545 + 2f);
let _e547 = hash11_f((&param_126));
param_127 = ((_e545 * 1.3f) + 8f);
let _e550 = hash11_f((&param_127));
let _e552 = fract((_e547 * 23.7f));
let _e553 = (_e545 < 0f);
phi_2328_ = _e553;
if !(_e553) {
phi_2328_ = (_e545 > (_e532 - 1f));
}
let _e558 = phi_2328_;
if _e558 {
continue;
}
let _e566 = gW;
let _e567 = ((((((_e545 + 0.5f) + (0.5f * (_e550 - 0.5f))) / _e532) - 0.5f) * 2f) * _e566);
param_128 = _e567;
let _e568 = fsHold_f((&param_128));
param_129 = _e547;
let _e569 = band_f((&param_129));
let _e571 = given.uEnergy;
let _e574 = min((_e569 * (0.5f + _e571)), 1f);
let _e578 = (0.5f * _e574);
let _e583 = given.uOwn[1i];
let _e585 = (((0.016f + ((0.03f * _e552) * _e552)) * (0.85f + _e578)) * max(_e583, 0f));
let _e590 = given.uTime;
let _e595 = ((_e568 + (0.08f + (0.62f * _e547))) + (0.006f * sin(((_e590 * 0.4f) + _e545))));
let _e596 = (*w_1)[0u];
let _e600 = given.uOwn[7i];
let _e604 = (*w_1)[1u];
let _e607 = ((_e596 - _e567) - ((max(_e600, 0f) * 0.55f) * (_e604 - _e568)));
let _e608 = (*w_1)[1u];
let _e610 = vec2<f32>(_e607, (_e608 - _e595));
v = _e610;
let _e611 = (*w_1)[1u];
let _e612 = (_e611 > _e568);
phi_2420_ = _e612;
if _e612 {
let _e613 = (*w_1)[1u];
phi_2420_ = (_e613 < _e595);
}
let _e616 = phi_2420_;
if _e616 {
let _e617 = gC;
let _e618 = gN;
phi_2430_ = _e618;
if _e618 {
let _e621 = given.uOwn[0i];
phi_2430_ = (_e621 <= 0f);
}
let _e624 = phi_2430_;
let _e627 = gPx;
let _e635 = given.uOwn[5i];
gC = mix(_e617, select(vec3<f32>(0.08f, 0.08f, 0.08f), vec3<f32>(0.7f, 0.63f, 0.5f), vec3(_e624)), vec3(((((1f - smoothstep(0f, (1.7f * _e627), abs(_e607))) * 0.55f) * (1f + min(_e635, 0f))) * _e583)));
}
let _e643 = i32((_e550 * 4.99f));
gV = _e574;
gIn = 0f;
param_130 = _e574;
fsInks_f((&param_130));
let _e645 = (length(_e610) - _e585);
let _e648 = given.uOwn[2i];
if (_e648 < -0.5f) {
let _e651 = v[0u];
let _e655 = v[1u];
phi_5594_ = ((((abs(_e651) * 1.25f) + (abs(_e655) * 0.85f)) - (1.2f * _e585)) * 0.7f);
} else {
if (_e552 < 0.5f) {
phi_5593_ = max(_e645, ((0.75f * _e585) - length((_e610 - vec2((0.4f * _e585))))));
} else {
phi_5593_ = _e645;
}
let _e671 = phi_5593_;
phi_5594_ = _e671;
}
let _e673 = phi_5594_;
let _e676 = given.uOwn[6i];
if (_e676 > 0f) {
param_131 = _e643;
let _e678 = fsPig_f((&param_131));
let _e691 = gC;
gC = (_e691 + (((_e678 * _e676) * (0.1f + (0.3f * _e574))) * exp((-(dot(_e610, _e610)) / (((_e585 * _e585) * 2.5f) + 0.000001f)))));
}
if (_e552 > 0.72f) {
let _e694 = gInk;
phi_5595_ = _e694;
} else {
param_132 = _e643;
let _e695 = fsPig_f((&param_132));
phi_5595_ = _e695;
}
let _e697 = phi_5595_;
param_133 = _e697;
let _e698 = fsLit_f((&param_133));
param_134 = _e673;
param_135 = _e698;
param_136 = (0.5f + _e578);
let _e700 = fsMark_f((&param_134), (&param_135), (&param_136));
continue;
} else {
break;
}
continuing {
phi_5592_ = (_e542 + 1i);
}
}
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_386_: bool;
var phi_393_: bool;
var phi_400_: bool;
let _e519 = (*uv)[0u];
let _e520 = (_e519 < 0f);
phi_386_ = _e520;
if !(_e520) {
let _e522 = (*uv)[0u];
phi_386_ = (_e522 > 1f);
}
let _e525 = phi_386_;
phi_393_ = _e525;
if !(_e525) {
let _e528 = (*uv)[1u];
phi_393_ = (_e528 < 0f);
}
let _e531 = phi_393_;
phi_400_ = _e531;
if !(_e531) {
let _e534 = (*uv)[1u];
phi_400_ = (_e534 > 1f);
}
let _e537 = phi_400_;
if _e537 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e538 = (*uv);
let _e539 = textureSample(uMapT, uMapS, _e538);
return _e539;
}
fn fsCord_f(x_3: ptr<function, f32>) -> f32 {
var param_137: f32;
var param_138: f32;
let _e520 = (*x_3);
param_137 = _e520;
let _e521 = fsHold_f((&param_137));
let _e522 = (*x_3);
param_138 = _e522;
let _e523 = fsDip_f((&param_138));
return (_e521 + _e523);
}
fn fsBed_f(c_9: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, big: ptr<function, f32>) -> vec3<f32> {
let _e522 = given.uOwn[0i];
if (_e522 > 0f) {
let _e524 = gT;
let _e527 = gF;
let _e531 = (*p_2);
let _e532 = (*p_2);
let _e537 = (*c_9);
let _e538 = (*big);
(*c_9) = mix(_e537, (((vec3<f32>(0.93f, 0.89f, 0.81f) * ((0.92f + (0.1f * _e524)) + (0.06f * _e527))) * (1.02f - (0.16f * dot(_e531, _e532)))) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.6f, 1f, 1.5f) * (0.1f * smoothstep(0.5f, 0.75f, _e538))))), vec3(_e522));
}
if (_e522 < 0f) {
let _e549 = given.uKind[0i];
let _e550 = (*p_2);
let _e558 = (*big);
let _e561 = gA;
let _e564 = gB;
let _e570 = gF;
let _e574 = (*c_9);
let _e575 = gT;
(*c_9) = mix(_e574, (((_e549 * (((((0.5f + (0.75f * (0.75f - (0.6f * length(((_e550 * vec2<f32>(0.62f, 1f)) + vec2<f32>(0.14f, -0.12f))))))) + (0.35f * _e558)) + (0.22f * _e561)) + (0.2f * _e564)) - 0.4f)) + ((_e549 * 0.09f) * smoothstep(0.5f, 0.75f, _e570))) * (0.9f + (0.2f * _e575))), vec3(-(_e522)));
}
let _e584 = given.uOwn[6i];
if (_e584 > 0f) {
let _e586 = (*big);
let _e590 = (*c_9);
(*c_9) = (_e590 * mix(1f, (0.12f + (0.35f * _e586)), _e584));
}
let _e592 = (*c_9);
return _e592;
}
fn fsGround_f(p_3: ptr<function, vec2<f32>>, big_1: ptr<function, f32>) -> vec3<f32> {
let _e519 = (*p_3);
let _e521 = gN;
let _e529 = given.uTone;
let _e532 = ((0.66f - (0.55f * length(((_e519 * vec2<f32>(0.62f, 1f)) - select(vec2<f32>(-0.14f, 0.1f), vec2<f32>(0.12f, 0.06f), vec2(_e521)))))) + ((_e529 - 0.5f) * 0.2f));
let _e533 = (*big_1);
let _e535 = gA;
let _e538 = ((_e533 - 0.58f) + (0.03f * (_e535 - 0.5f)));
let _e542 = exp(((-(_e538) * _e538) * 5000f));
let _e543 = gA;
let _e545 = (*big_1);
let _e548 = ((_e543 - 0.5f) * (0.35f + (0.9f * _e545)));
let _e549 = gB;
let _e551 = (*big_1);
let _e554 = ((_e549 - 0.5f) * (1.1f - (0.9f * _e551)));
let _e555 = gN;
if _e555 {
let _e556 = (*big_1);
let _e565 = (*big_1);
let _e575 = (*big_1);
let _e583 = gF;
let _e585 = gA;
let _e588 = gT;
let _e596 = (*big_1);
let _e597 = gB;
let _e605 = gF;
let _e610 = gT;
return (((mix(mix(mix(mix(vec3<f32>(0.085f, 0.075f, 0.082f), vec3<f32>(0.2f, 0.14f, 0.11f), vec3(smoothstep(0.1f, 0.75f, ((_e532 + (0.5f * (_e556 - 0.5f))) + (0.35f * _e554))))), vec3<f32>(0.4f, 0.215f, 0.115f), vec3((0.8f * smoothstep(0.45f, 0.95f, ((_e532 + (0.9f * (_e565 - 0.5f))) + (0.45f * _e548)))))), vec3<f32>(0.13f, 0.18f, 0.165f), vec3((0.8f * smoothstep(0.5f, 0.75f, ((1f - _e575) + (0.3f * _e554)))))), vec3<f32>(0.52f, 0.36f, 0.24f), vec3(((0.42f * smoothstep(0.55f, 0.75f, ((((0.6f * _e583) + (0.25f * _e585)) + (0.15f * _e588)) + (0.4f * (_e532 - 0.4f))))) * smoothstep(0.35f, 0.65f, (_e596 + (0.4f * (_e597 - 0.5f))))))) * (1f - (0.2f * smoothstep(0.55f, 0.85f, _e605)))) * (0.88f + (0.24f * _e610))) * (1f - (0.15f * _e542)));
}
let _e619 = (*big_1);
let _e628 = (*big_1);
let _e636 = gF;
let _e638 = gA;
let _e641 = gT;
let _e649 = (*big_1);
let _e650 = gB;
let _e658 = gF;
let _e666 = (*p_3);
let _e668 = ((_e666 - vec2<f32>(0.56f, 0.2f)) * vec2<f32>(1f, 1.5f));
let _e672 = (*big_1);
let _e683 = gT;
return ((mix((mix(mix(mix(vec3<f32>(0.25f, 0.36f, 0.45f), vec3<f32>(0.44f, 0.59f, 0.7f), vec3(smoothstep(0.05f, 0.6f, ((_e532 + (0.45f * _e554)) + (0.5f * (_e619 - 0.5f)))))), vec3<f32>(0.75f, 0.84f, 0.86f), vec3((0.92f * smoothstep(0.36f, 0.86f, ((_e532 + (0.4f * _e548)) + (0.5f * (_e628 - 0.5f))))))), vec3<f32>(0.83f, 0.89f, 0.89f), vec3(((0.4f * smoothstep(0.48f, 0.74f, ((((0.55f * _e636) + (0.3f * _e638)) + (0.15f * _e641)) + (0.55f * (_e532 - 0.42f))))) * smoothstep(0.3f, 0.6f, (_e649 + (0.5f * (_e650 - 0.5f))))))) * (1f - ((0.1f * smoothstep(0.55f, 0.85f, _e658)) * (1f - smoothstep(0.2f, 0.45f, _e532))))), vec3<f32>(0.84f, 0.72f, 0.6f), vec3((0.6f * smoothstep(0.25f, 1f, (((0.95f - (2.1f * dot(_e668, _e668))) - (1.6f * abs((_e672 - 0.45f)))) + (1.1f * _e554)))))) * (0.965f + (0.07f * _e683))) * (1f - (0.08f * _e542)));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
let _e523 = (*p_4);
let _e524 = floor(_e523);
let _e525 = (*p_4);
let _e526 = fract(_e525);
f = ((_e526 * _e526) * (vec2<f32>(3f, 3f) - (_e526 * 2f)));
param_139 = _e524;
let _e531 = hash21_f((&param_139));
param_140 = (_e524 + vec2<f32>(1f, 0f));
let _e533 = hash21_f((&param_140));
let _e535 = f[0u];
param_141 = (_e524 + vec2<f32>(0f, 1f));
let _e538 = hash21_f((&param_141));
param_142 = (_e524 + vec2<f32>(1f, 1f));
let _e540 = hash21_f((&param_142));
let _e541 = f[0u];
let _e544 = f[1u];
return mix(mix(_e531, _e533, _e535), mix(_e538, _e540, _e541), _e544);
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: vec3<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var w_2: vec2<f32>;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: f32;
var m_2: vec4<f32>;
var param_162: vec2<f32>;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: i32;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: vec3<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: i32;
var param_175: vec4<f32>;
var param_176: vec3<f32>;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: i32;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: vec3<f32>;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: vec2<f32>;
var param_187: vec2<f32>;
var param_188: i32;
var param_189: vec4<f32>;
var param_190: vec3<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: i32;
var param_195: vec2<f32>;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: vec3<f32>;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var param_202: i32;
var param_203: vec4<f32>;
var param_204: vec3<f32>;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var param_208: i32;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: i32;
var param_217: vec4<f32>;
var param_218: vec3<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: i32;
var param_223: vec2<f32>;
var param_224: f32;
var param_225: vec3<f32>;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: i32;
var param_231: vec4<f32>;
var param_232: vec3<f32>;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: f32;
var param_236: i32;
var param_237: vec2<f32>;
var param_238: f32;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: i32;
var param_245: vec4<f32>;
var param_246: vec3<f32>;
var param_247: vec2<f32>;
var param_248: f32;
var param_249: f32;
var param_250: i32;
var param_251: vec2<f32>;
var param_252: f32;
var param_253: vec3<f32>;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: i32;
var param_259: vec4<f32>;
var param_260: vec3<f32>;
var param_261: vec2<f32>;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: vec3<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: vec3<f32>;
var param_272: f32;
var phi_4194_: bool;
var phi_5647_: f32;
var phi_5631_: f32;
var phi_4341_: bool;
var phi_5634_: f32;
var phi_5635_: vec3<f32>;
var phi_5636_: vec3<f32>;
var phi_5666_: f32;
var phi_5678_: vec3<f32>;
let _e651 = given.uVar;
gN = (_e651 > 0.5f);
let _e655 = given.uRes[1u];
gPx = (1f / _e655);
gIn = 0f;
let _e658 = given.uEnergy;
gK = (0.6f + (0.9f * _e658));
let _e663 = given.uRes[0u];
gW = max(((0.5f * _e663) / _e655), 0.3f);
let _e667 = gW;
gNarrow = (1f - smoothstep(0.35f, 0.75f, _e667));
let _e670 = gW;
gWide = clamp((_e670 * 1.1235955f), 1f, 1.25f);
let _e674 = given.uTime;
let _e679 = given.uTravel;
gSlow = sin(vec4<f32>((_e674 * 0.05f), ((_e674 * 0.073f) + 1f), (_e679 * 0.5f), ((_e674 * 0.31f) + 2f)));
let _e685 = (*p_5);
param_143 = ((_e685 * 2.3f) + vec2<f32>(3f, 3f));
let _e688 = noise_f((&param_143));
let _e690 = (*p_5);
param_144 = ((_e690 * 5.6f) + vec2<f32>(11f, 11f));
let _e693 = noise_f((&param_144));
let _e695 = ((0.65f * _e688) + (0.35f * _e693));
let _e697 = (0.24f * (_e695 - 0.5f));
param_145 = (0.45f + _e697);
let _e699 = rot_f((&param_145));
let _e700 = (*p_5);
param_146 = ((_e699 * _e700) * vec2<f32>(4.5f, 46f));
let _e703 = noise_f((&param_146));
gA = _e703;
param_147 = (-0.95f + _e697);
let _e705 = rot_f((&param_147));
let _e706 = (*p_5);
param_148 = (((_e705 * _e706) * vec2<f32>(5f, 34f)) + vec2<f32>(9f, 9f));
let _e710 = noise_f((&param_148));
gB = _e710;
let _e711 = (*p_5);
param_149 = ((_e711 * 230f) + vec2<f32>(3f, 3f));
let _e714 = noise_f((&param_149));
gT = _e714;
let _e715 = (*p_5);
let _e716 = (*p_5);
let _e722 = (_e715 + (sin(((_e716.yx * 3.1f) + vec2<f32>(1f, 2.5f))) * 0.05f));
param_150 = 0.35f;
let _e723 = rot_f((&param_150));
param_151 = (((_e723 * _e722) * vec2<f32>(9f, 120f)) + vec2<f32>(4f, 4f));
let _e727 = noise_f((&param_151));
param_152 = -0.75f;
let _e728 = rot_f((&param_152));
param_153 = (((_e728 * _e722) * vec2<f32>(8f, 105f)) + vec2<f32>(8f, 8f));
let _e732 = noise_f((&param_153));
let _e733 = gT;
gF = mix(_e727, _e732, smoothstep(0.44f, 0.52f, (_e695 + (0.1f * (_e733 - 0.5f)))));
let _e739 = gA;
let _e740 = gT;
gA = mix(_e739, _e740, 0.12f);
let _e742 = gB;
let _e743 = gT;
gB = mix(_e742, _e743, 0.12f);
let _e745 = (*p_5);
param_154 = _e745;
param_155 = _e695;
let _e746 = fsGround_f((&param_154), (&param_155));
gC = _e746;
let _e749 = given.uOwn[0i];
let _e750 = (_e749 != 0f);
phi_4194_ = _e750;
if !(_e750) {
let _e754 = given.uOwn[6i];
phi_4194_ = (_e754 > 0f);
}
let _e757 = phi_4194_;
if _e757 {
let _e758 = gC;
param_156 = _e758;
let _e759 = (*p_5);
param_157 = _e759;
param_158 = _e695;
let _e760 = fsBed_f((&param_156), (&param_157), (&param_158));
gC = _e760;
}
let _e761 = (*p_5);
let _e762 = (*p_5);
let _e765 = (*p_5);
let _e773 = gA;
w_2 = ((_e761 + (sin(((_e762.yx * vec2<f32>(47f, 41f)) + (sin((_e765 * 19f)) * 2f))) * 0.0011f)) + vec2((0.0007f * (_e773 - 0.5f))));
let _e779 = w_2[0u];
param_159 = _e779;
let _e780 = fsCord_f((&param_159));
let _e782 = w_2[1u];
let _e783 = (_e780 - _e782);
let _e784 = w_2[0u];
let _e786 = gW;
let _e791 = given.uOwn[5i];
let _e793 = max(-(_e791), 0f);
let _e794 = (1f - _e793);
let _e795 = gC;
let _e798 = given.uOwn[6i];
phi_5647_ = 0f;
phi_5631_ = _e783;
if ((_e798 < 0f) && (_e783 > 0f)) {
let _e804 = w_2[0u];
param_160 = vec2<f32>((_e804 * 2f), ((_e783 * 30f) - (_e674 * 0.5f)));
let _e810 = noise_f((&param_160));
let _e819 = w_2[0u];
w_2[0u] = (_e819 + (((0.12f * _e783) * (_e810 - 0.5f)) + (0.004f * sin(((_e783 * 70f) - (_e674 * 0.8f))))));
w_2[1u] = (_e780 + (_e783 * 1.25f));
phi_5647_ = -(_e798);
phi_5631_ = -(_e783);
}
let _e825 = phi_5647_;
let _e827 = phi_5631_;
let _e828 = gN;
let _e830 = select(vec3<f32>(0.06f, 0.06f, 0.08f), vec3<f32>(0.86f, 0.77f, 0.6f), vec3(_e828));
let _e831 = gC;
let _e832 = gN;
let _e836 = given.uCue;
let _e838 = abs(_e827);
let _e843 = gB;
gC = mix(_e831, select(vec3<f32>(0.13f, 0.2f, 0.3f), vec3<f32>(0.8f, 0.45f, 0.2f), vec3(_e832)), vec3((((_e836 * 0.6f) * exp((_e838 * -22f))) * (0.5f + _e843))));
let _e848 = max(_e791, 0f);
let _e851 = (_e827 > 0f);
phi_4341_ = _e851;
if _e851 {
phi_4341_ = (_e827 < (0.22f * (1f + (2.4f * _e848))));
}
let _e855 = phi_4341_;
if (_e855 && (_e794 > 0f)) {
let _e858 = gW;
let _e861 = floor((_e858 * 55.555557f));
let _e862 = ((0.5f + ((0.5f * _e784) / _e786)) * _e861);
let _e863 = floor(_e862);
let _e866 = w_2[1u];
param_161 = (_e863 + 3f);
let _e874 = hash11_f((&param_161));
param_162 = vec2<f32>(((_e863 + 0.5f) / _e861), (0.12f + (0.76f * fract(((_e863 * 0.618f) + 0.1f)))));
let _e883 = piece_f((&param_162));
m_2 = _e883;
let _e888 = m_2[3u];
let _e892 = (((0.015f + ((0.17f * _e874) * _e874)) * clamp((_e888 * 1.5f), 0f, 1f)) + 0.004f);
let _e893 = (_e791 > 0f);
phi_5634_ = _e892;
if _e893 {
let _e896 = m_2[3u];
phi_5634_ = mix(_e892, ((0.06f + (0.6f * _e874)) * (0.25f + (0.75f * clamp((_e896 * 1.6f), 0f, 1f)))), _e791);
}
let _e904 = phi_5634_;
let _e921 = gB;
let _e927 = m_2[3u];
let _e942 = m_2[3u];
param_163 = (_e883.xyz / vec3(max(_e942, 0.05f)));
param_164 = 1.2f;
let _e946 = fsRich_f((&param_163), (&param_164));
phi_5635_ = _e946;
if _e893 {
let _e951 = given.uKind[i32((_e874 * 3.99f))];
let _e952 = m_2[3u];
let _e957 = gN;
phi_5635_ = (mix(_e951, _e946, vec3(clamp((_e952 * 5f), 0f, 1f))) * select(1.4f, 1.1f, _e957));
}
let _e961 = phi_5635_;
let _e962 = gC;
let _e963 = gN;
if _e963 {
phi_5636_ = (_e961 * 0.8f);
} else {
phi_5636_ = (_e961 * 0.62f);
}
let _e967 = phi_5636_;
gC = mix(_e962, _e967, vec3(((clamp(((((1f - smoothstep(-0.002f, 0.002f, ((length(vec2<f32>(((((_e862 - _e863) - 0.5f) + (0.22f * sin(((_e866 * 21f) + (_e863 * 4f))))) * 0.036f), max((_e827 - _e904), 0f))) - (((0.0105f * (1f + (1.3f * _e848))) * (0.5f + (0.5f * _e874))) * (0.55f + ((0.45f * _e827) / _e904)))) + (0.004f * (_e921 - 0.5f))))) * clamp(((_e927 * 4f) + (0.8f * _e848)), 0f, 1f)) * (0.6f + ((0.4f * _e827) / max(_e904, 0.01f)))) * (0.55f + (0.6f * _e658))), 0f, 1f) * 0.85f) * _e794)));
}
let _e975 = given.uOwn[1i];
if (_e975 > 0f) {
let _e977 = w_2;
param_165 = _e977;
fsCrowd_f((&param_165));
}
let _e979 = given.uKeys;
let _e981 = given.uMid;
param_166 = 0i;
let _e984 = w_2;
param_167 = _e984;
let _e986 = given.uDrone;
param_168 = _e986;
param_169 = vec3<f32>(-0.27f, -0.13f, 0.245f);
param_170 = vec3<f32>(0.02f, -0.21f, 0.125f);
param_171 = vec3<f32>(0.07f, -0.15f, 0.1f);
param_172 = vec2<f32>(-0.31f, -0.12f);
param_173 = vec2<f32>(-0.02f, 0.2f);
param_174 = 0i;
param_175 = vec4<f32>(0.8f, -0.5f, 0.6f, 0.4f);
param_176 = vec3<f32>(-1.2f, 1.2f, 1.95f);
let _e987 = fsHang_f((&param_166), (&param_167), (&param_168), (&param_169), (&param_170), (&param_171), (&param_172), (&param_173), (&param_174), (&param_175), (&param_176));
if _e987 {
let _e988 = gQ;
param_177 = _e988;
let _e989 = gZ;
param_178 = _e989;
let _e990 = gV;
param_179 = _e990;
fsPebble_f((&param_177), (&param_178), (&param_179));
}
param_180 = 4i;
let _e991 = w_2;
param_181 = _e991;
let _e993 = given.uHits;
param_182 = _e993;
param_183 = vec3<f32>(0.45f, -0.165f, 0.1f);
param_184 = vec3<f32>(-0.47f, -0.13f, 0.235f);
param_185 = vec3<f32>(-0.2f, -0.16f, 0.045f);
param_186 = vec2<f32>(0.5f, 0.1f);
param_187 = vec2<f32>(-0.4f, 0.15f);
param_188 = 4i;
param_189 = vec4<f32>(-0.6f, 0.7f, -0.5f, 0.8f);
param_190 = vec3<f32>(-1.15f, 1.15f, 1.95f);
let _e994 = fsHang_f((&param_180), (&param_181), (&param_182), (&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188), (&param_189), (&param_190));
if _e994 {
let _e995 = gQ;
param_191 = _e995;
let _e996 = gZ;
param_192 = _e996;
let _e997 = gV;
param_193 = _e997;
fsRing_f((&param_191), (&param_192), (&param_193));
}
param_194 = 2i;
let _e998 = w_2;
param_195 = _e998;
let _e1000 = given.uTexture;
param_196 = _e1000;
param_197 = vec3<f32>(0.63f, -0.02f, 0.15f);
param_198 = vec3<f32>(0.09f, 0.07f, 0.15f);
param_199 = vec3<f32>(0.18f, 0.1f, 0.075f);
param_200 = vec2<f32>(0.56f, -0.22f);
param_201 = vec2<f32>(0.17f, 0.14f);
param_202 = 2i;
param_203 = vec4<f32>(0.5f, 0.8f, -0.7f, -0.5f);
param_204 = vec3<f32>(-0.8f, 0.8f, 2.15f);
let _e1001 = fsHang_f((&param_194), (&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203), (&param_204));
if _e1001 {
let _e1002 = gQ;
param_205 = _e1002;
let _e1003 = gZ;
param_206 = _e1003;
let _e1004 = gV;
param_207 = _e1004;
fsFork_f((&param_205), (&param_206), (&param_207));
}
let _e1006 = given.uHigh;
let _e1009 = given.uLevel;
param_208 = 6i;
let _e1012 = w_2;
param_209 = _e1012;
param_210 = ((0.6f * _e1006) + (0.4f * _e1009));
param_211 = vec3<f32>(0.2f, -0.17f, 0.1f);
param_212 = vec3<f32>(0.55f, -0.17f, 0.1f);
param_213 = vec3<f32>(0.2f, -0.17f, 0.042f);
param_214 = vec2<f32>(0.14f, -0.08f);
param_215 = vec2<f32>(0.5f, -0.12f);
param_216 = 2i;
param_217 = vec4<f32>(-0.8f, -0.4f, 0.7f, 0.5f);
param_218 = vec3<f32>(-1.4f, 1.4f, 1.9f);
let _e1013 = fsHang_f((&param_208), (&param_209), (&param_210), (&param_211), (&param_212), (&param_213), (&param_214), (&param_215), (&param_216), (&param_217), (&param_218));
if _e1013 {
let _e1014 = gQ;
param_219 = _e1014;
let _e1015 = gZ;
param_220 = _e1015;
let _e1016 = gV;
param_221 = _e1016;
fsComb_f((&param_219), (&param_220), (&param_221));
}
param_222 = 1i;
let _e1017 = w_2;
param_223 = _e1017;
let _e1019 = given.uPad;
param_224 = _e1019;
param_225 = vec3<f32>(-0.03f, -0.21f, 0.32f);
param_226 = vec3<f32>(0.3f, -0.1f, 0.2f);
param_227 = vec3<f32>(-0.09f, -0.06f, 0.15f);
param_228 = vec2<f32>(0f, 0.1f);
param_229 = vec2<f32>(0.33f, -0.22f);
param_230 = 1i;
param_231 = vec4<f32>(0.6f, 0.6f, 0.8f, -0.6f);
param_232 = vec3<f32>(-0.35f, 0.95f, 2.2f);
let _e1020 = fsHang_f((&param_222), (&param_223), (&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230), (&param_231), (&param_232));
if _e1020 {
let _e1021 = gQ;
param_233 = _e1021;
let _e1022 = gZ;
param_234 = _e1022;
let _e1023 = gV;
param_235 = _e1023;
fsHook_f((&param_233), (&param_234), (&param_235));
}
param_236 = 3i;
let _e1024 = w_2;
param_237 = _e1024;
let _e1026 = given.uPhrase;
param_238 = _e1026;
param_239 = vec3<f32>(0.37f, 0.18f, 0.07f);
param_240 = vec3<f32>(-0.44f, 0.04f, 0.1f);
param_241 = vec3<f32>(0.03f, 0.29f, 0.055f);
param_242 = vec2<f32>(0.3f, 0.45f);
param_243 = vec2<f32>(-0.5f, -0.3f);
param_244 = 3i;
param_245 = vec4<f32>(-0.7f, 0.5f, 0.9f, 0.7f);
param_246 = vec3<f32>(-0.6f, 0.6f, 2.4f);
let _e1027 = fsHang_f((&param_236), (&param_237), (&param_238), (&param_239), (&param_240), (&param_241), (&param_242), (&param_243), (&param_244), (&param_245), (&param_246));
if _e1027 {
let _e1028 = gQ;
param_247 = _e1028;
let _e1029 = gZ;
param_248 = _e1029;
let _e1030 = gV;
param_249 = _e1030;
fsSeed_f((&param_247), (&param_248), (&param_249));
}
param_250 = 5i;
let _e1031 = w_2;
param_251 = _e1031;
param_252 = max(_e979, (_e981 * 0.7f));
param_253 = vec3<f32>(-0.71f, 0.09f, 0.11f);
param_254 = vec3<f32>(0.72f, 0.1f, 0.13f);
param_255 = vec3<f32>(-0.18f, 0.24f, 0.055f);
param_256 = vec2<f32>(-0.6f, 0.2f);
param_257 = vec2<f32>(0.66f, 0.1f);
param_258 = 1i;
param_259 = vec4<f32>(0.9f, -0.6f, -0.6f, 0.6f);
param_260 = vec3<f32>(-1f, 1f, 1.4f);
let _e1032 = fsHang_f((&param_250), (&param_251), (&param_252), (&param_253), (&param_254), (&param_255), (&param_256), (&param_257), (&param_258), (&param_259), (&param_260));
if _e1032 {
let _e1033 = gQ;
param_261 = _e1033;
let _e1034 = gZ;
param_262 = _e1034;
let _e1035 = gV;
param_263 = _e1035;
fsCoil_f((&param_261), (&param_262), (&param_263));
}
phi_5666_ = _e827;
if (_e825 > 0f) {
let _e1038 = (*p_5)[1u];
let _e1039 = (_e780 - _e1038);
let _e1042 = given.uKind[0i];
let _e1050 = gC;
gC = mix(_e795, mix((_e1050 * vec3<f32>(0.8f, 0.85f, 0.9f)), ((_e795 * mix(vec3<f32>(0.65f, 0.65f, 0.65f), _e1042, vec3<f32>(0.5f, 0.5f, 0.5f))) * (1f - (0.5f * clamp((_e1039 * 2.5f), 0f, 1f)))), vec3(clamp((0.15f + (_e1039 * 1.3f)), 0f, 1f))), vec3((_e825 * smoothstep(0f, 0.004f, _e1039))));
let _e1061 = (*p_5)[1u];
w_2[1u] = _e1061;
phi_5666_ = _e1039;
}
let _e1063 = phi_5666_;
phi_5678_ = _e830;
if (_e749 > 0f) {
phi_5678_ = mix(_e830, vec3<f32>(0.1f, 0.09f, 0.09f), vec3(_e749));
}
let _e1068 = phi_5678_;
let _e1069 = abs(_e1063);
if ((_e1069 < 0.03f) && (_e794 > 0.02f)) {
let _e1073 = w_2[0u];
param_264 = (_e1073 + 0.01f);
let _e1075 = fsCord_f((&param_264));
let _e1077 = ((_e1075 - _e780) * 100f);
let _e1085 = w_2[0u];
param_265 = vec2<f32>((_e1085 * 9f), 2f);
let _e1088 = noise_f((&param_265));
let _e1092 = given.uLow;
param_266 = ((((((_e1069 / sqrt((1f + (_e1077 * _e1077)))) + (0.004f * _e793)) - 0.0017f) - (0.0012f * _e1088)) - (0.001f * _e1092)) - (0.002f * _e836));
param_267 = _e1068;
param_268 = 0.8f;
let _e1097 = fsLay_f((&param_266), (&param_267), (&param_268));
}
let _e1098 = gW;
let _e1100 = gW;
let _e1102 = given.uLoop;
let _e1103 = mix(-(_e1098), _e1100, _e1102);
let _e1104 = w_2;
param_269 = _e1103;
let _e1105 = fsCord_f((&param_269));
let _e1108 = length((_e1104 - vec2<f32>(_e1103, _e1105)));
if ((_e1108 < 0.2f) && (_e794 > 0.5f)) {
let _e1112 = gC;
let _e1116 = gN;
param_270 = ((_e1108 - 0.0135f) - (0.004f * _e1009));
param_271 = select(vec3<f32>(0.8f, 0.28f, 0.14f), vec3<f32>(0.96f, 0.72f, 0.4f), vec3(_e1116));
param_272 = 0.95f;
let _e1119 = fsLay_f((&param_270), (&param_271), (&param_272));
let _e1120 = gN;
if _e1120 {
let _e1128 = gC;
gC = (_e1128 + ((vec3<f32>(0.4f, 0.22f, 0.08f) * exp((_e1108 * -28f))) * (1f - smoothstep(0.1f, 0.2f, _e1108))));
}
let _e1130 = gC;
gC = mix(_e1112, _e1130, vec3((smoothstep(0f, 0.03f, _e1102) * (1f - smoothstep(0.97f, 1f, _e1102)))));
}
let _e1137 = gC;
return clamp(_e1137, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_273: f32;
var phi_5679_: f32;
let _e521 = given.uStand[0u];
param_273 = _e521;
let _e522 = rot_f((&param_273));
let _e523 = (*p_6);
(*p_6) = (_e522 * _e523);
let _e527 = given.uBend[0u];
if (_e527 > 1.5f) {
let _e529 = (6.2831855f / _e527);
let _e530 = (*p_6);
let _e531 = length(_e530);
if (_e531 > 0.00001f) {
let _e534 = (*p_6)[1u];
let _e536 = (*p_6)[0u];
phi_5679_ = atan2(_e534, _e536);
} else {
phi_5679_ = 0f;
}
let _e539 = phi_5679_;
let _e546 = abs(((_e539 - (floor((_e539 / _e529)) * _e529)) - (3.1415927f / _e527)));
(*p_6) = (vec2<f32>(cos(_e546), sin(_e546)) * _e531);
}
let _e553 = given.uBend[1u];
let _e555 = (*p_6);
let _e556 = (*p_6);
let _e561 = (*p_6);
(*p_6) = (_e561 * max(0.2f, (1f + ((0.55f * _e553) * dot(_e555, _e556)))));
let _e565 = given.uBend[2u];
let _e568 = (*p_6)[1u];
let _e571 = given.uTime;
let _e575 = (*p_6)[1u];
let _e583 = (*p_6)[0u];
let _e588 = (*p_6)[0u];
let _e597 = (*p_6);
(*p_6) = (_e597 + (vec2<f32>((sin(((_e568 * 9f) + (_e571 * 0.53f))) + (0.6f * sin(((_e575 * 21f) - (_e571 * 0.71f))))), (sin(((_e583 * 8f) - (_e571 * 0.47f))) + (0.6f * sin(((_e588 * 19f) + (_e571 * 0.67f)))))) * (0.02f * _e565)));
let _e599 = (*p_6);
let _e602 = given.uStand[3u];
let _e606 = given.uStand;
return ((_e599 / vec2(_e602)) + _e606.yz);
}
fn main_1() {
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec3<f32>;
var param_277: vec2<f32>;
var param_278: vec3<f32>;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: vec2<f32>;
var phi_5571_: vec2<f32>;
var phi_5572_: vec3<f32>;
let _e526 = gl_FragCoord_1[0u];
let _e529 = given.uRes[1u];
let _e531 = gl_FragCoord_1[1u];
let _e533 = gl_FragCoord_1;
let _e538 = vec4<f32>(_e526, (_e529 - _e531), _e533.z, _e533.w).xy;
let _e540 = given.uRes;
let _e544 = ((_e538 - (_e540 * 0.5f)) / vec2(_e529));
let _e546 = given.uSize;
let _e549 = (_e544 / vec2((0.5f + _e546)));
let _e551 = given.uWorld;
let _e552 = (_e551 > 0.5f);
phi_5571_ = _e549;
if _e552 {
param_274 = _e549;
let _e553 = worldStand_f((&param_274));
phi_5571_ = _e553;
}
let _e555 = phi_5571_;
param_275 = _e555;
let _e556 = render_f((&param_275));
let _e557 = max(_e556, vec3<f32>(0f, 0f, 0f));
phi_5572_ = _e557;
if _e552 {
param_276 = _e557;
param_277 = _e544;
let _e558 = worldColour_f((&param_276), (&param_277));
phi_5572_ = _e558;
}
let _e560 = phi_5572_;
param_278 = _e560;
let _e562 = given.uHue;
param_279 = _e562;
let _e563 = hueShift_f((&param_278), (&param_279));
param_280 = _e563;
let _e564 = grade_f((&param_280));
let _e566 = given.uTime;
param_281 = (_e538 + vec2((fract(_e566) * 91.7f)));
let _e571 = hash21_f((&param_281));
let _e576 = clamp((_e564 + vec3(((_e571 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e576.x, _e576.y, _e576.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
