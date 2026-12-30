const table_0: array<f32, 16> = array<f32, 16>(0.25f, 0.46f, -0.22f, -0.02f, 0.075f, -0.41f, 0.33f, -0.16f, 0.12f, -0.38f, 0.21f, -0.3f, -0.52f, 0.38f, -0.2f, 0.49f);
const table_1: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(0.09f, 0.6f, 0.1f, 0f), vec4<f32>(0f, 3f, 0.2f, 0.03f), vec4<f32>(0f, 0.47f, 0f, 0.05f), vec4<f32>(0f, 0.8f, 0f, 0f), vec4<f32>(0f, 2f, 0.5f, 0.05f), vec4<f32>(0.22f, 0.62f, 0.2f, 0f), vec4<f32>(0f, 2f, 0f, 0f), vec4<f32>(0.1f, 0.54f, 0.24f, 0f));
const table_2: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.2f, 0.9f, 5f, 0.07f), vec4<f32>(0f, 3f, 6f, 0.14f), vec4<f32>(0.06f, 0.92f, 11f, 0.1f), vec4<f32>(0f, 0.8f, 9f, 0.008f), vec4<f32>(0f, 3f, 9f, 0.02f), vec4<f32>(0.2f, 0.68f, 6f, 0.07f), vec4<f32>(0f, 3f, 2f, 0.12f), vec4<f32>(-0.1f, 0.62f, 2f, 0.1f));
const table_3: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(0f, 0.3f, 0.3f, 1.5f), vec4<f32>(0f, 1.12f, 1f, 0.86f), vec4<f32>(0f, 0.3f, 0.3f, 1.5f), vec4<f32>(0f, 1f, 1f, 1.6f), vec4<f32>(0.88f, 1f, 1f, 1.33f), vec4<f32>(0f, 0.3f, 0.3f, 1.5f), vec4<f32>(0f, 0.92f, 1.15f, 0.84f), vec4<f32>(0f, 1f, 1f, 0.72f));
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
var<private> baTm: f32;
var<private> baPx: f32;
var<private> baK: vec2<f32>;
var<private> baTs: f32;
var<private> baP: vec2<f32>;
var<private> baTd: f32;
var<private> baW: f32;
var<private> baLe: vec3<f32>;
var<private> baRe: vec3<f32>;
var<private> baRs: f32;
var<private> baRd: f32;
var<private> baRa: vec2<f32>;
var<private> baRb: vec2<f32>;
var<private> ba3_: i32;
var<private> ba2_: i32;
var<private> ba1_: i32;
var<private> ba0_: i32;
var<private> baFew: f32;
var<private> baC: array<vec4<f32>, 8>;
var<private> baF: array<vec4<f32>, 8>;
var<private> baGain: f32;
var<private> baSoft: f32;
var<private> baQ: vec2<f32>;
var<private> baIn: f32;
var<private> baG: vec2<f32>;
var<private> baBulge: vec2<f32>;
var<private> baShine: vec2<f32>;
var<private> baLoop: f32;
var<private> stSun: vec2<f32>;
var<private> baN: vec2<f32>;
var<private> baB: vec2<f32>;
var<private> baAny: f32;
var<private> baO: vec2<f32>;
var<private> baMore: f32;
var<private> stT: array<vec4<f32>, 8>;
var<private> stD: array<vec4<f32>, 8>;
var<private> stA: array<vec2<f32>, 8>;
var<private> stTh: f32;
var<private> stGlow: vec3<f32>;
var<private> stC2_: i32;
var<private> stC1_: i32;
var<private> stC0_: i32;
var<private> stR: f32;
var<private> stM: vec3<f32>;
var<private> stE: vec4<f32>;
var<private> stG: vec3<f32>;
var<private> stP: vec3<f32>;
var<private> stBead: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e562 = (*p);
(*p) = fract((_e562 * vec2<f32>(105.354f, 406.228f)));
let _e565 = (*p);
let _e566 = (*p);
let _e569 = (*p);
(*p) = (_e569 + vec2(dot(_e565, (_e566 + vec2<f32>(47.04f, 47.04f)))));
let _e573 = (*p)[0u];
let _e575 = (*p)[1u];
return fract((_e573 * _e575));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e562 = (*c);
let _e570 = (*c)[2u];
let _e574 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e562.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e574)) * _e570);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e564 = (*c_1);
let _e569 = (*c_1);
let _e575 = (*c_1)[2u];
let _e577 = (*c_1)[1u];
let _e580 = mix(vec4<f32>(_e564.z, _e564.y, -1f, 0.6666667f), vec4<f32>(_e569.y, _e569.z, 0f, -0.33333334f), vec4(step(_e575, _e577)));
q = _e580;
let _e583 = (*c_1)[0u];
let _e588 = (*c_1)[0u];
let _e593 = q[0u];
let _e594 = (*c_1)[0u];
r = mix(vec4<f32>(_e580.x, _e580.y, _e580.w, _e583), vec4<f32>(_e588, _e580.y, _e580.z, _e580.x), vec4(step(_e593, _e594)));
let _e599 = r[0u];
let _e601 = r[3u];
let _e603 = r[1u];
let _e605 = (_e599 - min(_e601, _e603));
let _e607 = r[2u];
let _e608 = r[3u];
let _e609 = r[1u];
let _e616 = r[0u];
let _e619 = r[0u];
return vec3<f32>(abs((_e607 + ((_e608 - _e609) / ((6f * _e605) + 0.000001f)))), (_e605 / (_e616 + 0.000001f)), _e619);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6583_: bool;
let _e566 = given.uCalm;
let _e567 = (_e566 <= 0f);
phi_6583_ = _e567;
if _e567 {
let _e569 = given.uPull;
phi_6583_ = (_e569 <= 0f);
}
let _e572 = phi_6583_;
if _e572 {
let _e573 = (*c_2);
return _e573;
}
let _e574 = (*c_2);
param = _e574;
let _e575 = gradeToHsv_f((&param));
h = _e575;
let _e577 = given.uArcMid;
let _e579 = given.uArcWide;
let _e581 = h[0u];
let _e589 = h[1u];
let _e592 = h[2u];
param_1 = vec3<f32>(fract((_e577 + (_e579 * sin((6.2831855f * (_e581 - 0.32f)))))), (_e589 * 0.9f), _e592);
let _e594 = gradeToRgb_f((&param_1));
let _e595 = (*c_2);
let _e597 = given.uPull;
(*c_2) = mix(_e595, _e594, vec3(_e597));
let _e600 = (*c_2);
let _e602 = (*c_2);
(*c_2) = mix(_e602, vec3(dot(_e600, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e566));
let _e606 = min(_e566, 0.5f);
let _e607 = (*c_2);
return ((_e607 * (1f - (0.2f * _e606))) + vec3((0.024f * _e606)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e563 = (*turn);
let _e564 = (_e563 * 6.2831855f);
let _e565 = cos(_e564);
let _e566 = (*c_3);
let _e568 = (*c_3);
let _e573 = (*c_3);
return (((_e566 * _e565) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e568) * sin(_e564))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e573)) * (1f - _e565)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e562 = (*c_4);
return dot(_e562, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7106_: f32;
var phi_7107_: vec3<f32>;
var phi_7108_: f32;
let _e566 = (*c_5);
let _e570 = given.uTouch[0u];
(*c_5) = (min(_e566, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e570)));
let _e574 = (*c_5);
let _e577 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e574, vec3((1f + (select(1.1f, 0.7f, (_e577 < 0f)) * _e577)))), vec3<f32>(0f, 0f, 0f));
let _e585 = (*c_5);
param_2 = _e585;
let _e586 = worldLight_f((&param_2));
let _e589 = given.uTouch[3u];
phi_7106_ = _e586;
if (_e589 > 0f) {
let _e591 = (*c_5);
(*c_5) = max((_e591 + vec3((_e589 * (1f - (2f * min(_e586, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e599 = (*c_5);
param_3 = _e599;
let _e600 = worldLight_f((&param_3));
phi_7106_ = _e600;
}
let _e602 = phi_7106_;
let _e604 = given.uToned;
if (_e604 > 0f) {
let _e606 = clamp(_e602, 0f, 1f);
if (_e606 < 0.5f) {
let _e610 = given.uTones[0i];
let _e613 = given.uTones[1i];
phi_7107_ = mix(_e610, _e613, vec3(smoothstep(0f, 0.5f, _e606)));
} else {
let _e619 = given.uTones[1i];
let _e622 = given.uTones[2i];
phi_7107_ = mix(_e619, _e622, vec3(smoothstep(0.5f, 1f, _e606)));
}
let _e627 = phi_7107_;
let _e628 = (*c_5);
(*c_5) = mix(_e628, _e627, vec3(_e604));
}
let _e631 = (*c_5);
param_4 = _e631;
let _e632 = worldLight_f((&param_4));
let _e634 = (*c_5);
let _e637 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e632), _e634, vec3((1f + (select(1.2f, 1f, (_e637 < 0f)) * _e637)))), vec3<f32>(0f, 0f, 0f));
let _e647 = given.uMist[3u];
if (_e647 > 0f) {
let _e650 = (*p_1)[1u];
let _e652 = clamp((0.5f + _e650), 0f, 1f);
let _e654 = given.uMistFrom;
if (_e654 < 0f) {
phi_7108_ = mix(1f, (1f - _e652), -(_e654));
} else {
phi_7108_ = mix(1f, _e652, _e654);
}
let _e661 = phi_7108_;
let _e662 = (*c_5);
let _e664 = given.uMist;
(*c_5) = mix(_e662, _e664.xyz, vec3(clamp((_e647 * mix(1f, (1.4f * _e661), abs(_e654))), 0f, 1f)));
}
let _e673 = (*c_5);
let _e675 = given.uEdge;
let _e676 = (*p_1);
return (_e673 * (1f - (_e675 * smoothstep(0.3f, 1.05f, length((_e676 * vec2<f32>(0.8f, 1.1f)))))));
}
fn baOwn_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e562 = (*c_6);
let _e563 = (*c_6);
(*c_6) = (_e563 * _e562);
let _e565 = (*c_6);
let _e567 = (*c_6);
return ((_e565 * 0.5f) / vec3(max(dot(_e567, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.05f)));
}
fn stOwn_f(i: ptr<function, i32>) -> vec3<f32> {
var param_5: vec3<f32>;
var phi_7061_: i32;
var phi_7062_: i32;
var phi_7063_: i32;
let _e563 = (*i);
if (_e563 == 4i) {
phi_7063_ = 4i;
} else {
let _e565 = (*i);
if (_e565 == 5i) {
phi_7062_ = 2i;
} else {
let _e567 = (*i);
if (_e567 == 6i) {
phi_7061_ = 3i;
} else {
let _e569 = (*i);
phi_7061_ = (_e569 & 1i);
}
let _e572 = phi_7061_;
phi_7062_ = _e572;
}
let _e574 = phi_7062_;
phi_7063_ = _e574;
}
let _e576 = phi_7063_;
let _e579 = given.uKind[_e576];
param_5 = _e579;
let _e580 = baOwn_f((&param_5));
return _e580;
}
fn baCov_f(d: ptr<function, f32>) -> f32 {
let _e562 = (*d);
let _e564 = baPx;
return clamp((0.5f - ((_e562 * 0.7f) / _e564)), 0f, 1f);
}
fn baS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e564 = (*x);
let _e565 = (*a);
let _e567 = (*b);
let _e568 = (*a);
(*x) = clamp(((_e564 - _e565) / (_e567 - _e568)), 0f, 1f);
let _e572 = (*x);
let _e573 = (*x);
let _e575 = (*x);
return ((_e572 * _e573) * (3f - (2f * _e575)));
}
fn baLen_f(v: ptr<function, vec2<f32>>) -> f32 {
let _e562 = (*v);
return max(length(_e562), 0.00001f);
}
fn baUp_f(x_1: ptr<function, f32>) -> f32 {
let _e562 = (*x_1);
return max(_e562, 0f);
}
fn stShade_f(p_2: ptr<function, vec2<f32>>, under: ptr<function, vec3<f32>>) -> vec3<f32> {
var D: vec4<f32>;
var param_6: f32;
var param_7: vec2<f32>;
var v_1: vec2<f32>;
var c_7: vec3<f32>;
var param_8: f32;
var param_9: f32;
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
var param_20: i32;
var param_21: f32;
var param_22: f32;
var phi_7071_: vec3<f32>;
let _e584 = stM[2u];
let _e585 = i32(_e584);
let _e587 = stD[_e585];
D = _e587;
let _e589 = D[0u];
let _e594 = given.uOwn[4i];
param_6 = -(_e594);
let _e596 = baUp_f((&param_6));
let _e599 = ((0.0026f + (0.011f * _e589)) * (1f - (0.72f * _e596)));
let _e600 = stE;
param_7 = _e600.zw;
let _e602 = baLen_f((&param_7));
let _e603 = stE;
let _e606 = (_e603.zw / vec2(_e602));
v_1 = _e606;
let _e607 = (*p_2);
let _e608 = stE;
let _e610 = (_e607 - _e608.xy);
let _e611 = dot(_e610, _e606);
let _e613 = v_1[1u];
let _e616 = v_1[0u];
let _e618 = dot(_e610, vec2<f32>(-(_e613), _e616));
let _e620 = clamp((_e618 / _e599), -1f, 1f);
let _e626 = (min(_e611, (_e602 - _e611)) - min((_e602 * 0.08f), (_e599 * 1.2f)));
let _e627 = stSun;
let _e628 = (*p_2);
let _e629 = (_e627 - _e628);
let _e630 = dot(_e629, _e629);
let _e632 = (1f + (2.6f * _e630));
let _e634 = v_1[1u];
let _e636 = v_1[0u];
let _e642 = ((dot(vec2<f32>(-(_e634), _e636), _e629) / sqrt((_e630 + 0.0001f))) * _e620);
let _e646 = stM[2u];
c_7 = (mix(vec3<f32>(0.17f, 0.07f, 0.016f), vec3<f32>(0.6f, 0.3f, 0.07f), vec3((0.25f + (0.6f * (0.5f + (0.5f * sin(((5f * _e620) + (2f * sin((((_e611 / _e602) * 5f) + (_e646 * 50f)))))))))))) * (0.42f + (0.95f / _e632)));
param_8 = 0.1f;
param_9 = 0.95f;
param_10 = _e642;
let _e662 = baS_f((&param_8), (&param_9), (&param_10));
param_11 = 0.6f;
param_12 = 1f;
param_13 = -(_e642);
let _e664 = baS_f((&param_11), (&param_12), (&param_13));
let _e670 = c_7;
c_7 = (_e670 + ((vec3<f32>(1.3f, 0.8f, 0.33f) * (_e662 + (0.35f * _e664))) * (0.42f + (1f / _e632))));
let _e672 = stM[2u];
param_14 = 0.004f;
param_15 = 0.001f;
param_16 = abs((_e611 - (_e602 * (0.3f + (0.35f * fract((_e672 * 7.7f)))))));
let _e680 = baS_f((&param_14), (&param_15), (&param_16));
param_17 = (_e599 * 1.5f);
param_18 = 0f;
param_19 = _e626;
let _e684 = baS_f((&param_17), (&param_18), (&param_19));
let _e687 = c_7;
c_7 = (_e687 * ((1f - (0.5f * _e680)) - (0.4f * _e684)));
param_20 = _e585;
let _e689 = stOwn_f((&param_20));
let _e692 = given.uOwn[3i];
if (_e692 != 0f) {
let _e695 = c_7[1u];
let _e701 = c_7;
if (_e692 > 0f) {
let _e707 = c_7[0u];
phi_7071_ = ((vec3<f32>(0.005f, 0.005f, 0.005f) + ((_e689 * 0.09f) * _e689)) * (0.5f + (0.4f * _e707)));
} else {
phi_7071_ = ((_e689 * (_e695 + 0.12f)) * (1f + (0.6f * _e692)));
}
let _e712 = phi_7071_;
c_7 = mix(_e701, _e712, vec3((abs(_e692) * 0.85f)));
}
let _e719 = given.uOwn[5i];
if (_e719 < 0f) {
let _e722 = D[3u];
let _e728 = c_7;
c_7 = (_e728 + (((_e689 * (0.2f + _e722)) * -(_e719)) * 0.6f));
}
let _e731 = D[3u];
let _e733 = given.uEnergy;
let _e741 = c_7;
c_7 = (_e741 * (vec3<f32>(1f, 1f, 1f) + ((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e689 * 0.65f)) * (_e731 * (0.6f + (2f * _e733))))));
let _e744 = (*p_2)[1u];
let _e747 = given.uHits;
let _e750 = ((_e744 - 0.42f) + (0.66f * (1f - _e747)));
if (_e585 == 0i) {
let _e757 = c_7;
c_7 = (_e757 + ((vec3<f32>(1.3f, 0.85f, 0.42f) * _e747) * exp(((-60f * _e750) * _e750))));
}
let _e759 = (*under);
let _e760 = c_7;
let _e762 = given.uSpace;
let _e768 = stM[1u];
c_7 = mix(mix(_e759, _e760, vec3((0.75f - (0.3f * _e762)))), _e760, vec3(clamp((0.55f + (2f * _e768)), 0f, 1f)));
param_21 = _e626;
let _e774 = baCov_f((&param_21));
let _e775 = (*under);
let _e776 = c_7;
let _e780 = stM[0u];
param_22 = (abs(_e618) - 0.0012f);
let _e783 = baCov_f((&param_22));
return mix(_e775, mix(_e776, vec3<f32>(0.1f, 0.06f, 0.04f), vec3(_e774)), vec3((_e780 * mix(1f, _e783, _e774))));
}
fn stPane_f(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, i_1: ptr<function, i32>) {
var param_23: i32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
let _e569 = (*a_1);
let _e570 = (*b_1);
(*b_1) = (_e570 - _e569);
let _e572 = (*a_1);
let _e573 = (*c_8);
(*c_8) = (_e573 - _e572);
let _e575 = baP;
let _e576 = (*a_1);
(*a_1) = (_e575 - _e576);
let _e579 = (*b_1)[0u];
let _e581 = (*c_8)[1u];
let _e584 = (*b_1)[1u];
let _e586 = (*c_8)[0u];
let _e588 = ((_e579 * _e581) - (_e584 * _e586));
let _e591 = select(_e588, 0.000001f, (abs(_e588) < 0.000001f));
let _e593 = (*a_1)[0u];
let _e594 = (*c_8)[1u];
let _e597 = (*a_1)[1u];
let _e598 = (*c_8)[0u];
let _e601 = (((_e593 * _e594) - (_e597 * _e598)) / _e591);
let _e602 = (*b_1)[0u];
let _e603 = (*a_1)[1u];
let _e605 = (*b_1)[1u];
let _e606 = (*a_1)[0u];
let _e609 = (((_e602 * _e603) - (_e605 * _e606)) / _e591);
let _e617 = baPx;
let _e622 = given.uOwn[4i];
let _e623 = (clamp(((min(min(_e601, _e609), ((1f - _e601) - _e609)) * sqrt(abs(_e591))) / _e617), 0f, 1f) * _e622);
let _e624 = (*i_1);
param_23 = _e624;
let _e625 = stOwn_f((&param_23));
let _e627 = (*b_1);
let _e628 = (*b_1);
let _e637 = stG;
stG = (_e637 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.18f, 0.18f, 0.18f) + (_e625 * 1.05f)), vec3((_e623 * 0.75f))));
param_24 = -1f;
param_25 = 2f;
param_26 = ((_e591 * 4f) / max(dot(_e627, _e628), 0.0001f));
let _e640 = baS_f((&param_24), (&param_25), (&param_26));
let _e643 = (1f - _e609);
let _e646 = (*i_1);
let _e649 = stD[_e646][3u];
let _e653 = stP;
stP = (_e653 + ((_e625 * _e623) * ((0.06f + (0.12f * _e640)) + (((0.3f * _e643) * _e643) * _e649))));
return;
}
fn stStraw_f(a_2: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, id: ptr<function, f32>) {
var v_2: vec2<f32>;
var w: vec2<f32>;
var param_27: f32;
var phi_5047_: bool;
let _e567 = (*b_2);
let _e569 = (*a_2);
let _e571 = (_e567.xy - _e569.xy);
v_2 = _e571;
let _e572 = baP;
let _e573 = (*a_2);
let _e575 = (_e572 - _e573.xy);
w = _e575;
let _e578 = inverseSqrt(max(dot(_e571, _e571), 0.00000001f));
let _e581 = ((dot(_e575, _e571) * _e578) * _e578);
let _e583 = (*a_2)[2u];
let _e585 = (*b_2)[2u];
let _e586 = mix(_e583, _e585, _e581);
let _e588 = w[0u];
let _e590 = v_2[1u];
let _e593 = w[1u];
let _e595 = v_2[0u];
let _e600 = stR;
param_27 = ((abs(((_e588 * _e590) - (_e593 * _e595))) * _e578) - _e600);
let _e602 = baCov_f((&param_27));
let _e607 = (((_e602 > 0f) && (_e581 > 0f)) && (_e581 < 1f));
phi_5047_ = _e607;
if _e607 {
let _e609 = stM[1u];
let _e611 = stM[0u];
phi_5047_ = (_e586 > (_e609 - (9f * max((_e602 - _e611), 0f))));
}
let _e618 = phi_5047_;
if _e618 {
let _e619 = (*id);
stM = vec3<f32>(_e602, _e586, _e619);
let _e621 = (*a_2);
stE = vec4<f32>(_e621.x, _e621.y, _e571.x, _e571.y);
}
return;
}
fn stSee_f(a_3: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e562 = (*a_3);
let _e565 = (*a_3)[2u];
let _e568 = (*a_3)[2u];
let _e571 = ((_e562.xy + (vec2<f32>(0f, 0.13f) * _e565)) * (1f + (0.3f * _e568)));
let _e572 = (*a_3)[2u];
return vec3<f32>(_e571.x, _e571.y, _e572);
}
fn baDown_f(e: ptr<function, vec3<f32>>, len: ptr<function, f32>) -> vec3<f32> {
let _e563 = (*e);
let _e564 = (*len);
return (_e563 - vec3<f32>(0f, _e564, 0f));
}
fn baDrop_f(p_3: ptr<function, vec2<f32>>, len_1: ptr<function, f32>) -> f32 {
let _e564 = (*p_3)[0u];
let _e567 = (*p_3)[1u];
let _e568 = (*len_1);
let _e572 = (*len_1);
return max(abs(_e564), (abs((_e567 + (0.5f * _e568))) - (0.5f * _e572)));
}
fn baTurn_f(a_4: ptr<function, f32>) -> vec2<f32> {
let _e562 = (*a_4);
(*a_4) = (_e562 * 0.5f);
let _e564 = (*a_4);
let _e565 = (*a_4);
let _e568 = (*a_4);
let _e571 = (*a_4);
let _e572 = (*a_4);
return (vec2<f32>((1f - (_e564 * _e565)), (2f * _e568)) / vec2((1f + (_e571 * _e572))));
}
fn baLay_f(k: ptr<function, i32>, e_1: ptr<function, vec3<f32>>, len_2: ptr<function, f32>) {
var phi_6765_: vec3<f32>;
let _e567 = given.uOwn[2i];
let _e568 = abs(_e567);
let _e569 = (*k);
let _e572 = f32(((_e569 * 3i) & 7i));
let _e573 = (*len_2);
let _e575 = (*e_1)[1u];
(*e_1)[1u] = (_e575 - _e573);
let _e577 = (*e_1);
if (_e567 > 0f) {
let _e582 = (*k);
phi_6765_ = vec3<f32>((((_e572 - 3.5f) * 0.215f) - 0.04f), (0.24f + (0.19f * sin((f32(_e582) * 2.4f)))), (0.1f * sin((_e572 * 5f))));
} else {
let _e592 = (*k);
let _e595 = (*k);
let _e597 = table_0[_e595];
phi_6765_ = vec3<f32>(select(0f, 0.02f, (_e592 > 7i)), _e597, 0f);
}
let _e600 = phi_6765_;
(*e_1) = mix(_e577, _e600, vec3(_e568));
let _e603 = (*len_2);
(*len_2) = mix(_e603, 1.4f, _e568);
let _e605 = (*len_2);
let _e606 = (*e_1)[1u];
(*e_1)[1u] = (_e606 + _e605);
return;
}
fn stHang_f(i_2: ptr<function, i32>, tie: ptr<function, vec3<f32>>, len_3: ptr<function, f32>, w_1: ptr<function, f32>, h_1: ptr<function, f32>, turn_1: ptr<function, f32>, loud: ptr<function, f32>) {
var param_28: f32;
var param_29: f32;
var param_30: i32;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: vec3<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var m: vec2<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: vec3<f32>;
var param_42: i32;
var param_43: i32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: vec3<f32>;
var phi_7066_: f32;
var phi_7064_: i32;
var phi_7065_: f32;
var phi_7068_: f32;
var phi_4583_: bool;
var phi_4711_: bool;
let _e592 = (*h_1);
let _e593 = (_e592 * 1.1f);
let _e594 = (*i_2);
let _e596 = (*i_2);
phi_7066_ = _e593;
if ((_e594 != 0i) && (_e596 != 5i)) {
let _e599 = baFew;
let _e600 = (*w_1);
(*w_1) = (_e600 * _e599);
let _e602 = baFew;
let _e603 = (*h_1);
(*h_1) = (_e603 * _e602);
let _e605 = baFew;
phi_7066_ = (_e593 * _e605);
}
let _e608 = phi_7066_;
let _e611 = given.uOwn[2i];
phi_7065_ = _e608;
if (_e611 != 0f) {
param_28 = _e611;
let _e613 = baUp_f((&param_28));
param_29 = -(_e611);
let _e615 = baUp_f((&param_29));
let _e617 = (1f - (0.5f * _e615));
let _e618 = (*w_1);
(*w_1) = (mix(_e618, 0.085f, _e613) * _e617);
let _e621 = (*h_1);
let _e622 = (*i_2);
(*h_1) = (mix(_e621, (0.11f + (0.05f * sin((f32(_e622) * 5f)))), _e613) * _e617);
let _e630 = (*h_1);
if (_e611 > 0f) {
let _e633 = (*i_2);
phi_7064_ = _e633;
} else {
let _e634 = (*i_2);
phi_7064_ = (_e634 + 8i);
}
let _e637 = phi_7064_;
param_30 = _e637;
let _e638 = (*tie);
param_31 = _e638;
let _e639 = (*len_3);
param_32 = _e639;
baLay_f((&param_30), (&param_31), (&param_32));
let _e640 = param_31;
(*tie) = _e640;
let _e641 = param_32;
(*len_3) = _e641;
phi_7065_ = (_e630 * 1.1f);
}
let _e643 = phi_7065_;
let _e646 = given.uOwn[1i];
phi_7068_ = _e643;
if (_e646 != 0f) {
param_33 = -(_e646);
let _e649 = baUp_f((&param_33));
param_34 = _e646;
let _e650 = baUp_f((&param_34));
let _e655 = (*w_1);
(*w_1) = (_e655 * ((1f - (0.62f * _e649)) + (0.08f * _e650)));
let _e666 = (*h_1);
(*h_1) = (_e666 * ((1f - (0.62f * _e650)) + (0.25f * _e649)));
phi_7068_ = (_e643 * ((1f + (0.55f * _e650)) + (0.15f * _e649)));
}
let _e669 = phi_7068_;
let _e670 = (*i_2);
let _e671 = (*tie);
let _e672 = (*len_3);
stT[_e670] = vec4<f32>(_e671.x, _e671.y, _e671.z, _e672);
let _e678 = (*i_2);
let _e679 = (*w_1);
let _e680 = (*h_1);
let _e681 = (*loud);
stD[_e678] = vec4<f32>(_e679, _e680, _e669, _e681);
let _e684 = (*w_1);
if (_e684 < 0.004f) {
return;
}
let _e686 = (*i_2);
let _e687 = (*turn_1);
param_35 = _e687;
let _e688 = baTurn_f((&param_35));
stA[_e686] = _e688;
let _e690 = stTh;
let _e691 = baP;
let _e692 = (*tie);
param_36 = _e692;
let _e693 = stSee_f((&param_36));
param_37 = (_e691 - _e693.xy);
let _e696 = (*len_3);
param_38 = _e696;
let _e697 = baDrop_f((&param_37), (&param_38));
stTh = min(_e690, _e697);
let _e699 = baP;
let _e700 = (*len_3);
let _e701 = (*h_1);
let _e703 = (*tie);
param_39 = _e703;
param_40 = (_e700 + _e701);
let _e704 = baDown_f((&param_39), (&param_40));
param_41 = _e704;
let _e705 = stSee_f((&param_41));
m = abs((_e699 - _e705.xy));
let _e710 = (*tie)[2u];
let _e712 = (1.12f + (0.3f * _e710));
let _e715 = given.uOwn[5i];
let _e716 = (_e715 < 0f);
phi_4583_ = _e716;
if !(_e716) {
let _e720 = given.uOwn[3i];
phi_4583_ = (_e720 > 0f);
}
let _e723 = phi_4583_;
if _e723 {
let _e724 = (*i_2);
param_42 = _e724;
let _e725 = stOwn_f((&param_42));
let _e726 = (*loud);
let _e730 = (*i_2);
param_43 = _e730;
let _e731 = stOwn_f((&param_43));
let _e733 = (*loud);
let _e738 = given.uOwn[3i];
param_44 = _e738;
let _e739 = baUp_f((&param_44));
let _e742 = m;
let _e745 = (*w_1);
let _e746 = (*w_1);
let _e750 = given.uOwn[0i];
param_45 = _e750;
let _e751 = baUp_f((&param_45));
param_46 = _e750;
let _e757 = baUp_f((&param_46));
let _e760 = m;
let _e763 = (*w_1);
let _e764 = (*w_1);
let _e772 = stGlow;
stGlow = (_e772 + (mix((_e725 * (0.35f + (1.3f * _e726))), ((vec3<f32>(1f, 1f, 1f) - _e731) * (0.1f + _e733)), vec3(_e739)) * (exp((-(dot(_e742, _e742)) / ((_e745 * _e746) * (0.9f - (0.5f * _e751))))) + ((0.22f * (1f - _e757)) * exp((-(dot(_e760, _e760)) / ((_e763 * _e764) * 7f)))))));
}
if (_e646 > 0f) {
let _e776 = m[0u];
let _e777 = (*w_1);
param_47 = (_e776 - (_e777 * 1.15f));
let _e780 = baUp_f((&param_47));
let _e783 = baP[1u];
let _e784 = (*len_3);
let _e785 = (*h_1);
let _e789 = (*tie);
param_48 = _e789;
param_49 = (_e784 + (0.5f * (_e785 + _e669)));
let _e790 = baDown_f((&param_48), (&param_49));
param_50 = _e790;
let _e791 = stSee_f((&param_50));
let _e795 = (*h_1);
let _e798 = (*h_1);
m = vec2<f32>((_e780 * 99f), (((abs((_e783 - _e791.y)) * _e795) * 2.2f) / (_e798 + _e669)));
}
let _e803 = m[0u];
let _e804 = (*w_1);
let _e807 = (_e803 < ((_e804 * _e712) + 0.008f));
phi_4711_ = _e807;
if _e807 {
let _e808 = m[0u];
let _e809 = (*h_1);
let _e813 = m[1u];
let _e814 = (*w_1);
let _e817 = (*w_1);
let _e818 = (*h_1);
phi_4711_ = ((((_e808 * _e809) * 0.8f) + (_e813 * _e814)) < (_e817 * (((_e818 * _e712) * 1.15f) + 0.012f)));
}
let _e825 = phi_4711_;
if _e825 {
let _e826 = stC1_;
stC2_ = _e826;
let _e827 = stC0_;
stC1_ = _e827;
let _e828 = (*i_2);
stC0_ = _e828;
}
return;
}
fn baSin_f(t: ptr<function, f32>) -> f32 {
let _e562 = (*t);
(*t) = ((fract(_e562) * 2f) - 1f);
let _e566 = (*t);
let _e568 = (*t);
return ((4f * _e566) * (abs(_e568) - 1f));
}
fn bW_f(per: ptr<function, f32>, ph: ptr<function, f32>) -> f32 {
var param_51: f32;
let _e565 = given.uTime;
let _e566 = (*per);
let _e568 = (*ph);
let _e570 = baTm;
param_51 = (((_e565 / _e566) + _e568) + _e570);
let _e572 = baSin_f((&param_51));
return _e572;
}
fn baMany_f(x_2: ptr<function, f32>) {
let _e564 = given.uOwn[2i];
if (_e564 >= 0f) {
let _e566 = baTd;
let _e568 = baP[0u];
let _e569 = (*x_2);
let _e572 = baW;
baTd = min(_e566, abs((abs((_e568 - _e569)) - (0.5f * _e572))));
}
return;
}
fn stTree_f(p_4: ptr<function, vec2<f32>>) {
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var c_9: vec2<f32>;
var param_57: f32;
var param_58: i32;
var param_59: vec3<f32>;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: i32;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: i32;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: i32;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: i32;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: i32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: i32;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: i32;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
let _e639 = (*p_4);
baP = _e639;
baTd = 9f;
stTh = 9f;
stGlow = vec3<f32>(0f, 0f, 0f);
stC2_ = -1i;
stC1_ = -1i;
stC0_ = -1i;
let _e641 = given.uCue;
let _e644 = ((2.4f * _e641) * (1f - _e641));
let _e646 = given.uEnergy;
let _e648 = (0.2f + (0.4f * _e646));
let _e651 = given.uOwn[0i];
if (_e651 > 0f) {
param_52 = -0.15f;
baMany_f((&param_52));
param_53 = 0.485f;
baMany_f((&param_53));
param_54 = -0.6f;
baMany_f((&param_54));
let _e653 = baTd;
stTh = _e653;
}
param_55 = 101f;
param_56 = 0.08f;
let _e654 = bW_f((&param_55), (&param_56));
let _e659 = given.uDrone;
let _e662 = (((0.24f + (0.2f * _e654)) + ((0.5f * _e648) * _e659)) + _e644);
param_57 = _e662;
let _e663 = baTurn_f((&param_57));
c_9 = (_e663 * 0.29f);
param_58 = 0i;
param_59 = vec3<f32>(-0.15f, 1.1f, 0f);
param_60 = 0.68f;
param_61 = 0.29f;
param_62 = 0.3f;
param_63 = _e662;
param_64 = _e659;
stHang_f((&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
param_65 = 57f;
param_66 = 0.3f;
let _e667 = bW_f((&param_65), (&param_66));
let _e671 = given.uPad;
param_67 = 1i;
param_68 = vec3<f32>(-0.15f, 0.42f, 0f);
param_69 = 0.17f;
param_70 = 0.11f;
param_71 = 0.12f;
param_72 = (((0.5f - (_e662 * 0.7f)) + (0.5f * _e667)) - (_e648 * _e671));
param_73 = _e671;
stHang_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73));
let _e675 = c_9[0u];
let _e677 = c_9[1u];
param_74 = 41f;
param_75 = 0f;
let _e680 = bW_f((&param_74), (&param_75));
let _e684 = given.uLow;
param_76 = 2i;
param_77 = (vec3<f32>(-0.15f, 0.119999975f, 0f) + vec3<f32>(_e675, 0f, _e677));
param_78 = 0.05f;
param_79 = 0.065f;
param_80 = 0.075f;
param_81 = ((_e662 + (0.8f * _e680)) + (_e648 * _e684));
param_82 = _e684;
stHang_f((&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82));
let _e687 = c_9[0u];
let _e688 = c_9[1u];
param_83 = 51f;
param_84 = 0.6f;
let _e691 = bW_f((&param_83), (&param_84));
let _e695 = given.uMid;
param_85 = 3i;
param_86 = (vec3<f32>(-0.15f, 0.119999975f, 0f) - vec3<f32>(_e687, 0f, _e688));
param_87 = 0.05f;
param_88 = 0.065f;
param_89 = 0.075f;
param_90 = ((_e662 + (0.8f * _e691)) + (_e648 * _e695));
param_91 = _e695;
stHang_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91));
param_92 = 37f;
param_93 = 0.64f;
let _e699 = bW_f((&param_92), (&param_93));
param_94 = 4i;
param_95 = vec3<f32>(-0.15f, -0.21000001f, 0f);
param_96 = 0.035f;
param_97 = 0.05f;
param_98 = 0.06f;
param_99 = (0.6f * (_e662 + _e699));
let _e704 = given.uHits;
param_100 = _e704;
stHang_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100));
param_101 = 79f;
param_102 = 0.48f;
let _e705 = bW_f((&param_101), (&param_102));
let _e709 = given.uTexture;
let _e712 = (((0.25f + (0.4f * _e705)) + (_e648 * _e709)) - _e644);
param_103 = 5i;
param_104 = vec3<f32>(0.5f, 1.1f, -0.1f);
param_105 = 0.78f;
param_106 = 0.155f;
param_107 = 0.16f;
param_108 = _e712;
param_109 = _e709;
stHang_f((&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109));
param_110 = 45f;
param_111 = 0.16f;
let _e714 = bW_f((&param_110), (&param_111));
let _e718 = given.uPhrase;
let _e722 = given.uKeys;
param_112 = 6i;
param_113 = vec3<f32>(0.5f, -0.016f, -0.1f);
param_114 = 0.04f;
param_115 = 0.08f;
param_116 = 0.09f;
param_117 = ((-(_e712) + (0.6f * _e714)) + (_e648 * _e718));
param_118 = max(_e718, _e722);
stHang_f((&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117), (&param_118));
param_119 = 63f;
param_120 = 0.4f;
let _e724 = bW_f((&param_119), (&param_120));
let _e729 = given.uMic;
let _e733 = given.uHigh;
param_121 = 7i;
param_122 = vec3<f32>(-0.66f, 1.1f, -0.3f);
param_123 = 0.86f;
param_124 = 0.085f;
param_125 = 0.09f;
param_126 = (((0.4f + (0.5f * _e724)) + _e644) + (_e648 * _e729));
param_127 = max(_e733, _e729);
stHang_f((&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127));
return;
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_128: vec2<f32>;
var param_129: vec2<f32>;
let _e564 = (*p_5);
param_128 = _e564;
let _e565 = hash21_f((&param_128));
let _e566 = (*p_5);
param_129 = ((_e566 + vec2(_e565)) + vec2<f32>(17.3f, 17.3f));
let _e570 = hash21_f((&param_129));
return vec2<f32>(_e565, _e570);
}
fn noise_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
let _e567 = (*p_6);
let _e568 = floor(_e567);
let _e569 = (*p_6);
let _e570 = fract(_e569);
f = ((_e570 * _e570) * (vec2<f32>(3f, 3f) - (_e570 * 2f)));
param_130 = _e568;
let _e575 = hash21_f((&param_130));
param_131 = (_e568 + vec2<f32>(1f, 0f));
let _e577 = hash21_f((&param_131));
let _e579 = f[0u];
param_132 = (_e568 + vec2<f32>(0f, 1f));
let _e582 = hash21_f((&param_132));
param_133 = (_e568 + vec2<f32>(1f, 1f));
let _e584 = hash21_f((&param_133));
let _e585 = f[0u];
let _e588 = f[1u];
return mix(mix(_e575, _e577, _e579), mix(_e582, _e584, _e585), _e588);
}
fn baSky_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var h_2: vec2<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: vec3<f32>;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var phi_2607_: bool;
var phi_6811_: f32;
var phi_6803_: vec3<f32>;
var phi_6804_: vec3<f32>;
var phi_6807_: vec3<f32>;
var phi_6805_: i32;
var phi_6806_: vec3<f32>;
var phi_6814_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e619 = (*p_7);
let _e622 = given.uOwn[3i];
param_134 = _e622;
let _e623 = baUp_f((&param_134));
param_135 = -(_e622);
let _e625 = baUp_f((&param_135));
let _e628 = given.uOwn[7i];
param_136 = -(_e628);
let _e630 = baUp_f((&param_136));
let _e631 = (-1.2f + _e630);
let _e632 = (_e628 < 0f);
phi_2607_ = _e632;
if _e632 {
let _e634 = (*p_7)[1u];
phi_2607_ = (_e634 < _e631);
}
let _e637 = phi_2607_;
phi_6811_ = 0f;
if _e637 {
let _e639 = (*p_7)[1u];
let _e640 = (_e631 - _e639);
let _e642 = (*p_7)[0u];
let _e643 = (*p_7)[0u];
let _e649 = given.uTime;
param_137 = vec2<f32>((_e643 * 9f), (((_e640 * 70f) / (0.15f + _e640)) + (_e649 * 0.25f)));
let _e653 = noise_f((&param_137));
let _e661 = (*p_7)[0u];
param_138 = vec2<f32>((_e661 * 14f), (((_e640 * 90f) / (0.1f + _e640)) - (_e649 * 0.2f)));
let _e669 = noise_f((&param_138));
(*p_7) = vec2<f32>((_e642 + ((_e653 - 0.5f) * (0.02f + (0.3f * _e640)))), ((_e631 + (_e640 * 1.2f)) + (0.05f * (_e669 - 0.5f))));
phi_6811_ = _e640;
}
let _e675 = phi_6811_;
let _e677 = (*p_7)[1u];
let _e678 = (_e677 + 0.5f);
param_139 = 0.05f;
param_140 = 0.3f;
param_141 = _e678;
let _e679 = baS_f((&param_139), (&param_140), (&param_141));
param_142 = 0.2f;
param_143 = 0.58f;
param_144 = _e678;
let _e682 = baS_f((&param_142), (&param_143), (&param_144));
param_145 = 0.45f;
param_146 = 1.02f;
param_147 = _e678;
let _e685 = baS_f((&param_145), (&param_146), (&param_147));
let _e691 = vec3(_e623);
let _e692 = mix(mix(mix(mix(vec3<f32>(0.62f, 0.22f, 0.085f), vec3<f32>(0.3f, 0.135f, 0.13f), vec3(_e679)), vec3<f32>(0.085f, 0.08f, 0.15f), vec3(_e682)), vec3<f32>(0.014f, 0.024f, 0.062f), vec3(_e685)), mix(vec3<f32>(1.02f, 0.93f, 0.8f), vec3<f32>(0.78f, 0.84f, 0.86f), vec3(clamp(_e678, 0f, 1f))), _e691);
phi_6803_ = _e692;
if (_e625 > 0f) {
let _e694 = (*p_7);
let _e695 = (_e694 * 17f);
let _e696 = floor(_e695);
param_148 = (_e696 + vec2<f32>(4f, 4f));
let _e698 = hash22_f((&param_148));
h_2 = _e698;
param_149 = 0.7f;
param_150 = 0f;
param_151 = _e678;
let _e699 = baS_f((&param_149), (&param_150), (&param_151));
let _e703 = h_2[0u];
let _e706 = h_2[1u];
let _e708 = h_2[1u];
param_152 = (_e696 + vec2<f32>(9f, 9f));
let _e714 = hash22_f((&param_152));
param_153 = 0.1f;
param_154 = 0.02f;
param_155 = length((((_e695 - _e696) - vec2<f32>(0.2f, 0.2f)) - (_e714 * 0.6f)));
let _e718 = baS_f((&param_153), (&param_154), (&param_155));
phi_6803_ = mix(_e692, ((vec3<f32>(0.012f, 0.02f, 0.042f) + (vec3<f32>(0.03f, 0.05f, 0.075f) * _e699)) + vec3(((((step(0.55f, _e703) * _e706) * _e708) * 0.8f) * _e718))), vec3(_e625));
}
let _e725 = phi_6803_;
let _e726 = (*p_7);
let _e727 = stSun;
let _e729 = ((_e726 - _e727) * vec2<f32>(0.7f, 1.2f));
let _e730 = dot(_e729, _e729);
let _e740 = given.uTone;
let _e744 = given.uLevel;
let _e748 = given.uCue;
let _e752 = (_e725 + (((vec3<f32>(0.8f, 0.34f, 0.1f) * (1f - (0.85f * max(_e623, _e625)))) * exp((_e730 * -8f))) * (((0.5f + (0.25f * _e740)) + (0.4f * _e744)) + (0.4f * _e748))));
let _e755 = given.uOwn[5i];
phi_6804_ = _e752;
if (_e755 > 0f) {
let _e757 = (*p_7);
let _e758 = baLoop;
let _e762 = (_e757 - vec2<f32>((-0.15f + (0.02f * _e758)), 0.03f));
let _e763 = length(_e762);
let _e769 = given.uKind[3i];
param_156 = (_e763 - 0.3f);
let _e773 = baUp_f((&param_156));
param_157 = (_e762 * 7f);
let _e794 = noise_f((&param_157));
param_158 = 0.35f;
param_159 = 0.7f;
param_160 = _e794;
let _e795 = baS_f((&param_158), (&param_159), (&param_160));
param_161 = 0.002f;
param_162 = -0.002f;
param_163 = (_e763 - 0.31f);
let _e800 = baS_f((&param_161), (&param_162), (&param_163));
phi_6804_ = mix((_e752 + (((_e769 * ((_e755 * (1f - _e623)) * 0.25f)) * _e769) * exp(((-3f * _e773) * (1f + _e763))))), (((_e769 * _e769) * (((1.25f + (0.3f * _e744)) - (((1.1f * (1f - _e625)) * -(_e677)) * 0.6f)) - (0.1f * _e623))) * (1f - ((_e625 * 0.35f) * _e795))), vec3((_e800 * _e755)));
}
let _e805 = phi_6804_;
let _e806 = baN;
param_164 = 0.42f;
param_165 = 0.72f;
param_166 = dot(_e806, vec2<f32>(0.6f, 0.35f));
let _e808 = baS_f((&param_164), (&param_165), (&param_166));
param_167 = 0.08f;
param_168 = 0.25f;
param_169 = _e678;
let _e809 = baS_f((&param_167), (&param_168), (&param_169));
param_170 = 0.85f;
param_171 = 0.35f;
param_172 = _e678;
let _e811 = baS_f((&param_170), (&param_171), (&param_172));
let _e820 = given.uKind[1i];
param_173 = _e820;
let _e821 = baOwn_f((&param_173));
let _e824 = given.uPad;
let _e827 = given.uEnergy;
let _e834 = given.uHits;
let _e839 = (_e619 - vec2<f32>(-0.15f, (0.4f - (0.62f * (1f - _e834)))));
let _e842 = given.uKind[4i];
let _e847 = dot(_e839, _e839);
let _e852 = (mix(_e805, (((_e805 * 0.72f) + (vec3<f32>(0.34f, 0.11f, 0.08f) * exp((_e730 * -2f)))) + (((_e821 * 0.18f) * _e824) * _e827)), vec3((((_e808 * _e809) * _e811) * 0.8f))) + ((mix(vec3<f32>(0.2f, 0.115f, 0.055f), ((_e842 * 0.4f) - vec3<f32>(0.5f, 0.5f, 0.5f)), _e691) * _e834) * exp((_e847 * -110f))));
phi_6806_ = _e852;
if (_e628 > 0f) {
phi_6807_ = _e852;
phi_6805_ = 0i;
loop {
let _e855 = phi_6807_;
let _e857 = phi_6805_;
local_1 = _e855;
if (_e857 < 3i) {
let _e859 = f32(_e857);
let _e861 = (*p_7)[0u];
let _e866 = ((_e861 * (1.5f + (0.5f * _e859))) + (_e859 * 7.3f));
param_174 = vec2<f32>(_e866, _e859);
let _e870 = noise_f((&param_174));
param_175 = vec2<f32>((_e866 * 2.7f), (_e859 + 4f));
let _e880 = noise_f((&param_175));
param_176 = vec2<f32>((_e866 * 13f), 2f);
let _e889 = noise_f((&param_176));
let _e898 = given.uKind[0i];
param_177 = 0.004f;
param_178 = -0.004f;
param_179 = (_e678 - (((0.74f - (0.21f * _e859)) * (((0.25f + (0.5f * (1f - abs(((2f * _e870) - 1f))))) + (0.22f * (1f - abs(((2f * _e880) - 1f))))) + (0.06f * _e889))) * _e628));
let _e909 = baS_f((&param_177), (&param_178), (&param_179));
local = mix(_e855, ((_e855 * (0.75f - (0.16f * _e859))) + ((((_e898 * _e898) * 0.12f) * (1f - (0.4f * _e859))) * (1f + _e623))), vec3(_e909));
continue;
} else {
break;
}
continuing {
let _e980 = local;
phi_6807_ = _e980;
phi_6805_ = (_e857 + 1i);
}
}
let _e984 = local_1;
phi_6806_ = _e984;
}
let _e914 = phi_6806_;
let _e916 = (*p_7)[0u];
let _e922 = (*p_7)[0u];
let _e927 = (*p_7)[0u];
let _e933 = (*p_7)[0u];
let _e938 = (*p_7)[0u];
param_180 = vec2<f32>((_e938 * 90f), 4f);
let _e941 = noise_f((&param_180));
param_181 = 0.003f;
param_182 = -0.003f;
param_183 = (_e678 - ((0.085f + (0.013f * sin(((_e916 * 3.1f) + 1f)))) + (0.006f * sin((_e922 * 7.3f)))));
let _e951 = baS_f((&param_181), (&param_182), (&param_183));
let _e954 = mix(_e914, ((_e914 * mix(0.5f, 0.72f, _e623)) + (vec3<f32>(0.06f, 0.03f, 0.035f) * (1f - (0.7f * _e625)))), vec3((_e951 * 0.75f)));
param_184 = 0.002f;
param_185 = -0.002f;
param_186 = (_e678 - (((0.05f + (0.011f * sin(((_e927 * 4.3f) + 2f)))) + (0.005f * sin((_e933 * 11f)))) + (0.009f * _e941)));
let _e960 = baS_f((&param_184), (&param_185), (&param_186));
let _e962 = mix(_e954, mix((vec3<f32>(0.014f, 0.011f, 0.018f) + (_e954 * 0.06f)), (_e954 * 0.5f), _e691), vec3(_e960));
phi_6814_ = _e962;
if (_e675 > 0f) {
param_187 = 0.004f;
param_188 = 0f;
param_189 = _e675;
let _e969 = baS_f((&param_187), (&param_188), (&param_189));
phi_6814_ = mix((_e962 * (0.82f - (0.25f * clamp((_e675 * 2f), 0f, 1f)))), _e962, vec3(_e969));
}
let _e973 = phi_6814_;
return _e973;
}
fn baStraw_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var d_1: vec4<f32>;
var param_194: vec3<f32>;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: f32;
var e_2: vec3<f32>;
var param_198: vec3<f32>;
var param_199: f32;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: vec3<f32>;
var param_207: f32;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: f32;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: i32;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: i32;
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: vec2<f32>;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: vec3<f32>;
var param_228: f32;
var param_229: i32;
var param_230: f32;
var phi_7072_: vec3<f32>;
var phi_7090_: vec3<f32>;
var phi_7073_: i32;
var phi_7074_: i32;
var phi_7078_: f32;
var phi_7077_: vec3<f32>;
var phi_7075_: i32;
var phi_7096_: vec3<f32>;
var phi_7097_: vec3<f32>;
var local_2: f32;
var local_3: vec3<f32>;
let _e605 = baB;
param_190 = _e605;
let _e606 = baSky_f((&param_190));
let _e607 = (*p_8);
param_191 = _e607;
stTree_f((&param_191));
let _e608 = stTh;
param_192 = (_e608 - 0.0008f);
let _e610 = baCov_f((&param_192));
let _e611 = baPx;
let _e617 = mix(_e606, vec3<f32>(0.05f, 0.035f, 0.04f), vec3(((_e610 * min(1f, (0.0016f / _e611))) * 0.8f)));
let _e620 = given.uOwn[5i];
phi_7072_ = _e617;
if (_e620 < 0f) {
let _e622 = stGlow;
let _e628 = given.uOwn[3i];
param_193 = _e628;
let _e629 = baUp_f((&param_193));
phi_7072_ = (_e617 + (((_e622 * -(_e620)) * 0.5f) * (1f - _e629)));
}
let _e634 = phi_7072_;
let _e637 = given.uOwn[3i];
phi_7090_ = _e634;
if (_e637 > 0f) {
let _e640 = stGlow;
phi_7090_ = (_e634 * exp((_e640 * (-0.55f * _e637))));
}
let _e645 = phi_7090_;
stG = vec3<f32>(1f, 1f, 1f);
stP = vec3<f32>(0f, 0f, 0f);
stBead = 9f;
stM = vec3<f32>(0f, -9f, 0f);
stE = vec4<f32>(0f, 0f, 1f, 0f);
phi_7073_ = 0i;
loop {
let _e647 = phi_7073_;
if (_e647 < 3i) {
let _e649 = (_e647 == 0i);
if _e649 {
let _e650 = stC0_;
phi_7074_ = _e650;
} else {
let _e652 = stC1_;
let _e653 = stC2_;
phi_7074_ = select(_e653, _e652, (_e647 == 1i));
}
let _e656 = phi_7074_;
let _e657 = max(_e656, 0i);
let _e659 = stD[_e657];
d_1 = _e659;
let _e661 = stT[_e657];
param_194 = _e661.xyz;
let _e665 = stT[_e657][3u];
param_195 = _e665;
let _e666 = baDown_f((&param_194), (&param_195));
param_196 = _e666;
let _e668 = d_1[1u];
param_197 = _e668;
let _e669 = baDown_f((&param_196), (&param_197));
let _e671 = d_1[0u];
let _e674 = stA[_e657][0u];
let _e677 = stA[_e657][1u];
e_2 = (vec3<f32>(_e674, 0f, _e677) * _e671);
param_198 = _e669;
let _e681 = d_1[2u];
param_199 = _e681;
let _e682 = baDown_f((&param_198), (&param_199));
param_200 = _e682;
let _e683 = stSee_f((&param_200));
let _e684 = e_2;
param_201 = (_e669 + _e684);
let _e686 = stSee_f((&param_201));
let _e688 = d_1[0u];
let _e693 = given.uOwn[4i];
param_202 = -(_e693);
let _e695 = baUp_f((&param_202));
stR = ((0.0026f + (0.011f * _e688)) * (1f - (0.72f * _e695)));
param_203 = _e666;
let _e699 = stSee_f((&param_203));
phi_7078_ = f32(_e657);
phi_7077_ = _e686;
phi_7075_ = 0i;
loop {
let _e701 = phi_7078_;
let _e703 = phi_7077_;
let _e705 = phi_7075_;
if (_e705 < 4i) {
let _e708 = e_2[2u];
let _e711 = e_2[0u];
let _e712 = vec3<f32>(-(_e708), 0f, _e711);
e_2 = _e712;
param_204 = (_e669 + _e712);
let _e714 = stSee_f((&param_204));
param_205 = _e699;
param_206 = _e703;
param_207 = _e701;
stStraw_f((&param_205), (&param_206), (&param_207));
param_208 = _e703;
param_209 = _e714;
param_210 = (_e701 + 0.1f);
stStraw_f((&param_208), (&param_209), (&param_210));
param_211 = _e703;
param_212 = _e683;
param_213 = (_e701 + 0.2f);
stStraw_f((&param_211), (&param_212), (&param_213));
local_2 = (_e701 + 0.23f);
local_3 = _e714;
if (_e693 > 0f) {
param_214 = _e699.xy;
let _e720 = _e703.xy;
param_215 = _e720;
let _e721 = _e714.xy;
param_216 = _e721;
param_217 = _e657;
stPane_f((&param_214), (&param_215), (&param_216), (&param_217));
param_218 = _e683.xy;
param_219 = _e720;
param_220 = _e721;
param_221 = _e657;
stPane_f((&param_218), (&param_219), (&param_220), (&param_221));
}
if (_e693 < 0f) {
let _e724 = stBead;
let _e725 = (*p_8);
param_222 = (_e725 - _e703.xy);
let _e728 = baLen_f((&param_222));
let _e729 = (*p_8);
param_223 = (_e729 - _e699.xy);
let _e732 = baLen_f((&param_223));
let _e733 = (*p_8);
param_224 = (_e733 - _e683.xy);
let _e736 = baLen_f((&param_224));
let _e740 = d_1[0u];
let _e743 = d_1[3u];
stBead = min(_e724, ((min(_e728, min(_e732, _e736)) - 0.005f) - ((0.02f * _e740) * (1f + _e743))));
}
if ((_e656 < 0i) || (_e705 > 2i)) {
break;
}
continue;
} else {
break;
}
continuing {
let _e813 = local_2;
phi_7078_ = _e813;
let _e816 = local_3;
phi_7077_ = _e816;
phi_7075_ = (_e705 + 1i);
}
}
let _e752 = stC1_;
let _e753 = stC2_;
if (select(_e753, _e752, _e649) < 0i) {
break;
}
continue;
} else {
break;
}
continuing {
phi_7073_ = (_e647 + 1i);
}
}
let _e759 = given.uOwn[4i];
phi_7096_ = _e645;
if (_e759 > 0f) {
let _e761 = stG;
let _e763 = stP;
param_225 = _e637;
let _e764 = baUp_f((&param_225));
phi_7096_ = ((_e645 * _e761) + (_e763 * (1f - (0.6f * _e764))));
}
let _e770 = phi_7096_;
let _e771 = (*p_8);
param_226 = _e771;
param_227 = _e770;
let _e772 = stShade_f((&param_226), (&param_227));
phi_7097_ = _e772;
if (_e759 < 0f) {
let _e774 = stBead;
param_228 = _e774;
let _e775 = baCov_f((&param_228));
let _e776 = stC0_;
let _e778 = stC0_;
param_229 = select(_e778, 0i, (_e776 < 0i));
let _e780 = stOwn_f((&param_229));
let _e781 = stC0_;
let _e785 = stD[max(_e781, 0i)][3u];
param_230 = _e637;
let _e791 = baUp_f((&param_230));
phi_7097_ = mix(_e772, mix((vec3<f32>(0.3f, 0.3f, 0.3f) + (_e780 * (0.8f + (2f * _e785)))), (_e780 * 0.12f), vec3(_e791)), vec3((_e775 * -(_e759))));
}
let _e799 = phi_7097_;
let _e800 = max(_e799, vec3<f32>(0f, 0f, 0f));
return ((_e800 * (vec3<f32>(1.4f, 1.4f, 1.4f) + (_e800 * 0.35f))) / (vec3<f32>(1f, 1f, 1f) + (_e800 * 1.4f)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e562 = (*n);
return fract((sin((_e562 * 127.1f)) * 43758.547f));
}
fn baStuff_f(k_1: ptr<function, i32>, q_1: ptr<function, vec2<f32>>, d_2: ptr<function, f32>) -> vec3<f32> {
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: f32;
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
var m_1: vec2<f32>;
var param_246: f32;
var h_3: vec2<f32>;
var param_247: vec2<f32>;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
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
var phi_6787_: vec2<f32>;
var phi_6788_: vec2<f32>;
var phi_6789_: vec2<f32>;
var phi_6790_: vec2<f32>;
var phi_6791_: vec2<f32>;
var phi_6798_: vec3<f32>;
var phi_6797_: vec3<f32>;
var phi_6796_: vec3<f32>;
var phi_6795_: vec3<f32>;
var phi_6794_: vec3<f32>;
var phi_6793_: vec3<f32>;
var phi_6792_: vec3<f32>;
baBulge = vec2<f32>(0f, 0f);
baShine = vec2<f32>(0.05f, 12f);
let _e605 = (*q_1);
let _e607 = (*k_1);
param_231 = ((_e605 * 9f) + vec2((f32(_e607) * 7f)));
let _e612 = noise_f((&param_231));
let _e613 = (*q_1);
let _e617 = (length((_e613 - vec2<f32>(0f, 0.88f))) + (0.05f * _e612));
let _e618 = (*k_1);
if (_e618 == 0i) {
let _e621 = (*q_1)[0u];
let _e625 = (*q_1)[1u];
let _e626 = (*q_1)[0u];
phi_6790_ = vec2<f32>(((_e621 * 2f) + _e612), ((_e625 + (0.45f * _e626)) * 6f));
} else {
let _e631 = (*k_1);
if (_e631 == 2i) {
let _e634 = (*q_1)[0u];
let _e637 = (*q_1)[1u];
phi_6789_ = vec2<f32>((_e634 * 2f), (_e637 * 13f));
} else {
let _e640 = (*k_1);
if (_e640 == 3i) {
let _e643 = (*q_1)[0u];
let _e646 = (*q_1)[1u];
phi_6788_ = vec2<f32>((_e643 * 2f), (_e646 * 60f));
} else {
let _e649 = (*k_1);
if (_e649 == 5i) {
let _e652 = (*q_1)[0u];
let _e654 = (*q_1)[1u];
phi_6787_ = vec2<f32>(_e652, (_e654 * 20f));
} else {
let _e657 = (*k_1);
phi_6787_ = vec2<f32>((_e617 * select(20f, 13f, (_e657 == 1i))), 0.5f);
}
let _e663 = phi_6787_;
phi_6788_ = _e663;
}
let _e665 = phi_6788_;
phi_6789_ = _e665;
}
let _e667 = phi_6789_;
phi_6790_ = _e667;
}
let _e669 = phi_6790_;
param_232 = _e669;
let _e670 = noise_f((&param_232));
let _e671 = (*k_1);
if (_e671 < 2i) {
phi_6791_ = ((_e669 * vec2<f32>(3.6f, 3.1f)) + vec2<f32>(5f, 5f));
} else {
let _e675 = (*q_1);
phi_6791_ = (_e675 * 31f);
}
let _e678 = phi_6791_;
param_233 = _e678;
let _e679 = noise_f((&param_233));
let _e680 = (*k_1);
if (_e680 == 0i) {
let _e683 = (0.5f * _e679);
let _e684 = ((_e670 * 3.5f) + _e683);
let _e685 = floor(_e684);
param_234 = 0.8f;
param_235 = 1f;
param_236 = (_e684 - _e685);
let _e687 = baS_f((&param_234), (&param_235), (&param_236));
baBulge = vec2<f32>(((0.14f * _e685) - 0.25f), ((0.35f * (_e679 - 0.5f)) + (0.2f * _e687)));
baShine = vec2<f32>(0.1f, 8f);
let _e707 = (*d_2);
param_237 = -0.06f;
param_238 = -0.01f;
param_239 = (_e707 + (0.06f * _e612));
let _e710 = baS_f((&param_237), (&param_238), (&param_239));
phi_6792_ = mix((mix(vec3<f32>(0.05f, 0.06f, 0.073f), vec3<f32>(0.125f, 0.138f, 0.152f), vec3(((0.15f * _e685) + _e683))) * ((0.7f + (0.4f * _e612)) + (0.08f * _e687))), (vec3<f32>(0.17f, 0.185f, 0.195f) * (0.5f + (0.8f * _e679))), vec3((_e710 * 0.6f)));
} else {
let _e714 = (*k_1);
if (_e714 == 1i) {
let _e718 = (*q_1);
baBulge = ((vec2<f32>(0.1f, 0.5f) * (_e670 - 0.5f)) - (_e718 * 0.55f));
baShine = vec2<f32>(0.22f, 20f);
let _e728 = (*q_1)[0u];
let _e736 = (*q_1);
param_240 = 0.24f;
param_241 = 0.17f;
param_242 = length(((_e736 - vec2<f32>(-0.2f, -0.2f)) * vec2<f32>(1f, 0.8f)));
let _e740 = baS_f((&param_240), (&param_241), (&param_242));
let _e746 = (*d_2);
param_243 = -0.2f;
param_244 = -0.08f;
param_245 = (_e746 + (0.16f * (_e612 - 0.5f)));
let _e750 = baS_f((&param_243), (&param_244), (&param_245));
phi_6793_ = mix(mix(((vec3<f32>(0.5f, 0.485f, 0.455f) * (0.8f + (0.25f * _e670))) + (cos((((vec3<f32>(0f, 0.33f, 0.67f) + vec3((_e617 * 1.2f))) + vec3((0.4f * _e728))) * 6.2831855f)) * 0.022f)), vec3<f32>(0.27f, 0.23f, 0.24f), vec3((_e740 * 0.6f))), mix(vec3<f32>(0.16f, 0.14f, 0.135f), vec3<f32>(0.4f, 0.37f, 0.33f), vec3(_e679)), vec3(_e750));
} else {
let _e753 = (*k_1);
if (_e753 == 2i) {
let _e756 = (*q_1)[0u];
baBulge = vec2<f32>((_e756 * 1.4f), 0f);
let _e759 = (*q_1)[0u];
let _e762 = (*q_1)[1u];
m_1 = vec2<f32>((_e759 * 2.1f), (_e762 * 10f));
let _e766 = m_1[1u];
param_246 = floor(_e766);
let _e768 = hash11_f((&param_246));
let _e771 = m_1[0u];
m_1[0u] = (_e771 + (5f * _e768));
let _e773 = m_1;
let _e774 = floor(_e773);
param_247 = (_e774 + vec2<f32>(1.7f, 1.7f));
let _e776 = hash22_f((&param_247));
h_3 = _e776;
let _e777 = m_1;
let _e784 = h_3[0u];
let _e788 = h_3[1u];
param_248 = 1.15f;
param_249 = 0.75f;
param_250 = (length((((fract(_e777) - vec2<f32>(0.5f, 0.5f)) - (vec2<f32>(0.2f, 0.15f) * (_e776 - vec2<f32>(0.5f, 0.5f)))) / vec2<f32>((0.12f + (0.34f * _e784)), (0.07f + (0.13f * _e788))))) + (0.3f * _e679));
let _e798 = baS_f((&param_248), (&param_249), (&param_250));
param_251 = (_e774 + vec2<f32>(9f, 9f));
let _e800 = hash21_f((&param_251));
let _e806 = (*d_2);
param_252 = -0.09f;
param_253 = -0.01f;
param_254 = (_e806 + (0.05f * _e679));
let _e809 = baS_f((&param_252), (&param_253), (&param_254));
phi_6794_ = mix(mix(mix(vec3<f32>(0.58f, 0.545f, 0.485f), vec3<f32>(0.68f, 0.66f, 0.61f), vec3(_e670)), vec3<f32>(0.085f, 0.07f, 0.06f), vec3(((_e798 * step(0.36f, _e800)) * 0.9f))), vec3<f32>(0.5f, 0.33f, 0.2f), vec3((_e809 * 0.9f)));
} else {
let _e813 = (*k_1);
if (_e813 == 3i) {
let _e818 = (*q_1)[0u];
baBulge = vec2<f32>(((_e670 - 0.5f) * 0.14f), (0.3f * sin(((_e818 * 1.4f) + 0.4f))));
baShine = vec2<f32>(0.5f, 10f);
param_255 = 0.5f;
param_256 = 0.8f;
param_257 = _e612;
let _e827 = baS_f((&param_255), (&param_256), (&param_257));
param_258 = -0.05f;
param_259 = 0f;
let _e830 = (*d_2);
param_260 = _e830;
let _e831 = baS_f((&param_258), (&param_259), (&param_260));
phi_6795_ = mix((vec3<f32>(0.4f, 0.235f, 0.07f) * (0.75f + (0.4f * _e670))), vec3<f32>(0.15f, 0.125f, 0.075f), vec3((((0.6f * _e827) * _e679) + (0.5f * _e831))));
} else {
let _e836 = (*k_1);
if (_e836 == 4i) {
baShine = vec2<f32>(0.4f, 26f);
let _e839 = (*q_1)[0u];
let _e842 = (*q_1)[1u];
baBulge = (vec2<f32>((_e839 * 1.8f), (_e842 * 0.4f)) + vec2(((_e670 - 0.5f) * 0.2f)));
param_261 = 0.7f;
param_262 = 0.1f;
param_263 = _e617;
let _e850 = baS_f((&param_261), (&param_262), (&param_263));
phi_6796_ = mix(vec3<f32>(0.018f, 0.026f, 0.055f), vec3<f32>(0.15f, 0.14f, 0.22f), vec3(((_e670 * 0.4f) + (0.6f * _e850))));
} else {
let _e855 = (*k_1);
if (_e855 == 5i) {
let _e858 = (*q_1)[0u];
baBulge = vec2<f32>((_e858 * 0.7f), ((_e670 - 0.5f) * 0.5f));
let _e874 = (*d_2);
let _e878 = (*q_1)[1u];
param_264 = -0.1f;
param_265 = -0.02f;
param_266 = (((_e874 + (0.12f * _e612)) - (0.06f * _e878)) - 0.02f);
let _e882 = baS_f((&param_264), (&param_265), (&param_266));
phi_6797_ = mix((mix(vec3<f32>(0.36f, 0.145f, 0.072f), vec3<f32>(0.44f, 0.2f, 0.11f), vec3(((0.6f * _e612) + (0.4f * _e679)))) * (0.85f + (0.2f * _e670))), (vec3<f32>(0.5f, 0.31f, 0.21f) * (0.7f + (0.5f * _e679))), vec3(_e882));
} else {
let _e885 = (*k_1);
if (_e885 == 6i) {
let _e887 = (*q_1);
baBulge = (_e887 * 1.1f);
let _e893 = (*q_1)[1u];
let _e895 = (*q_1)[0u];
let _e898 = (*q_1)[0u];
param_267 = 0.09f;
param_268 = 0.04f;
param_269 = abs(((_e893 - (0.5f * _e895)) + (0.12f * sin((_e898 * 4f)))));
let _e904 = baS_f((&param_267), (&param_268), (&param_269));
phi_6798_ = mix((vec3<f32>(0.25f, 0.26f, 0.25f) * (0.75f + (0.45f * _e679))), vec3<f32>(0.7f, 0.68f, 0.63f), vec3((_e904 * 0.9f)));
} else {
let _e908 = (*q_1);
baBulge = (_e908 * 0.9f);
baShine = vec2<f32>(0.4f, 18f);
phi_6798_ = (vec3<f32>(0.22f, 0.43f, 0.36f) * (0.9f + (0.15f * _e612)));
}
let _e914 = phi_6798_;
phi_6797_ = _e914;
}
let _e916 = phi_6797_;
phi_6796_ = _e916;
}
let _e918 = phi_6796_;
phi_6795_ = _e918;
}
let _e920 = phi_6795_;
phi_6794_ = _e920;
}
let _e922 = phi_6794_;
phi_6793_ = _e922;
}
let _e924 = phi_6793_;
phi_6792_ = _e924;
}
let _e926 = phi_6792_;
return _e926;
}
fn rot_f(a_5: ptr<function, f32>) -> mat2x2<f32> {
let _e562 = (*a_5);
let _e563 = cos(_e562);
let _e564 = (*a_5);
let _e565 = sin(_e564);
return mat2x2<f32>(vec2<f32>(_e563, -(_e565)), vec2<f32>(_e565, _e563));
}
fn fbm_f(p_9: ptr<function, vec2<f32>>) -> f32 {
var param_270: vec2<f32>;
var param_271: f32;
var phi_6764_: f32;
var phi_6763_: f32;
var phi_6762_: i32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
phi_6764_ = 0.5f;
phi_6763_ = 0f;
phi_6762_ = 0i;
loop {
let _e565 = phi_6764_;
let _e567 = phi_6763_;
let _e569 = phi_6762_;
local_4 = _e567;
if (_e569 < 5i) {
let _e571 = (*p_9);
param_270 = _e571;
let _e572 = noise_f((&param_270));
param_271 = 0.5f;
let _e575 = rot_f((&param_271));
let _e576 = (*p_9);
(*p_9) = (((_e575 * _e576) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_5 = (_e565 * 0.5f);
local_6 = (_e567 + (_e565 * _e572));
continue;
} else {
break;
}
continuing {
let _e586 = local_5;
phi_6764_ = _e586;
let _e589 = local_6;
phi_6763_ = _e589;
phi_6762_ = (_e569 + 1i);
}
}
let _e583 = local_4;
return _e583;
}
fn baSound_f(k_2: ptr<function, i32>) -> vec3<f32> {
var phi_6799_: vec3<f32>;
var phi_6800_: vec3<f32>;
let _e562 = (*k_2);
if (_e562 < 4i) {
let _e564 = (*k_2);
let _e567 = given.uKind[_e564];
phi_6800_ = _e567;
} else {
let _e568 = (*k_2);
if (_e568 == 5i) {
let _e572 = given.uKind[4i];
phi_6799_ = _e572;
} else {
let _e573 = (*k_2);
let _e577 = given.uKind[(_e573 & 3i)];
phi_6799_ = mix(_e577, vec3<f32>(0.8f, 0.72f, 0.6f), vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e580 = phi_6799_;
phi_6800_ = _e580;
}
let _e582 = phi_6800_;
return _e582;
}
fn baEdge_f(i_3: ptr<function, i32>, p_10: ptr<function, vec2<f32>>, f_1: ptr<function, vec4<f32>>, k_3: ptr<function, vec2<f32>>) -> f32 {
var cut: vec4<f32>;
var end: vec4<f32>;
var arc: vec4<f32>;
var q_2: vec2<f32>;
var g: vec2<f32>;
var m_2: vec2<f32>;
var param_272: vec2<f32>;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var phi_6766_: f32;
var phi_6767_: f32;
var phi_6768_: f32;
var phi_6769_: f32;
var phi_6770_: vec2<f32>;
var phi_6772_: f32;
var phi_6775_: f32;
var phi_6776_: f32;
var phi_6778_: f32;
let _e580 = (*i_3);
let _e582 = table_1[_e580];
cut = _e582;
let _e583 = (*i_3);
let _e585 = table_2[_e583];
end = _e585;
let _e586 = (*i_3);
let _e588 = table_3[_e586];
arc = _e588;
let _e590 = (*f_1)[0u];
let _e592 = (*k_3)[0u];
let _e594 = (*f_1)[1u];
let _e596 = (_e590 + (_e592 * _e594));
let _e598 = (*k_3)[1u];
let _e599 = (*f_1)[1u];
let _e600 = (_e598 * _e599);
if (_e596 < 0f) {
phi_6766_ = min(_e596, -0.06f);
} else {
phi_6766_ = max(_e596, 0.06f);
}
let _e605 = phi_6766_;
let _e607 = (*p_10)[0u];
let _e608 = (_e607 / _e605);
let _e610 = (*p_10)[1u];
let _e615 = (*f_1)[2u];
let _e617 = (vec2<f32>(_e608, (_e610 - (_e608 * _e600))) / vec2(_e615));
q_2 = _e617;
baQ = _e617;
let _e619 = cut[2u];
let _e621 = q_2[1u];
let _e623 = (1f + (_e619 * _e621));
let _e625 = q_2[0u];
let _e627 = cut[3u];
let _e629 = q_2[1u];
let _e631 = q_2[1u];
let _e632 = q_2[1u];
let _e637 = ((_e625 + (((2f * _e627) * _e629) * (1f - (_e631 * _e632)))) * _e623);
let _e638 = q_2[1u];
let _e640 = end[0u];
let _e642 = (_e638 + (_e640 * _e637));
let _e644 = cut[0u];
let _e645 = q_2[1u];
let _e647 = (_e637 + (_e644 * _e645));
g = vec2<f32>(sign(_e647), 0f);
let _e652 = cut[1u];
let _e653 = (abs(_e647) - _e652);
let _e656 = end[1u];
let _e657 = (abs(_e642) - _e656);
phi_6767_ = _e653;
if (_e657 > _e653) {
g = vec2<f32>(0f, sign(_e642));
phi_6767_ = _e657;
}
let _e662 = phi_6767_;
let _e663 = q_2[1u];
let _e665 = (*i_3);
m_2 = (vec2<f32>(_e637, _e663) + select(vec2<f32>(0f, 0f), vec2<f32>(0.8f, -0.8f), vec2((_e665 == 3i))));
let _e671 = m_2[0u];
let _e674 = arc[0u];
let _e677 = m_2[1u];
let _e679 = _e588.yz;
let _e680 = (vec2<f32>((abs(_e671) + _e674), _e677) * _e679);
param_272 = _e680;
let _e681 = baLen_f((&param_272));
let _e683 = arc[3u];
phi_6768_ = _e662;
if ((_e681 - _e683) > _e662) {
let _e686 = arc[3u];
g = ((_e680 / vec2(_e681)) * _e679);
let _e691 = m_2[0u];
let _e694 = g[0u];
g[0u] = (_e694 * sign(_e691));
phi_6768_ = (_e681 - _e686);
}
let _e697 = phi_6768_;
param_273 = (_e617 + vec2<f32>(-0.78f, 0.78f));
let _e699 = baLen_f((&param_273));
let _e700 = (*i_3);
let _e703 = (select(-9f, 0.78f, (_e700 == 3i)) - _e699);
phi_6769_ = _e697;
if (_e703 > _e697) {
g = ((vec2<f32>(0.78f, -0.78f) - _e617) / vec2(_e699));
phi_6769_ = _e703;
}
let _e709 = phi_6769_;
let _e711 = end[3u];
let _e713 = end[2u];
let _e715 = end[2u];
param_274 = ((_e617 * _e713) + vec2(_e715));
let _e718 = noise_f((&param_274));
let _e721 = (_e709 + (_e711 * (_e718 - 0.5f)));
let _e724 = given.uOwn[1i];
phi_6776_ = _e721;
if (_e724 != 0f) {
let _e726 = abs(_e724);
let _e727 = (_e724 > 0f);
if _e727 {
phi_6770_ = _e617;
} else {
let _e728 = q_2[0u];
let _e731 = (*i_3);
let _e737 = q_2[1u];
let _e738 = q_2[0u];
phi_6770_ = vec2<f32>(((abs(_e728) + 0.82f) + (0.12f * sin((f32(_e731) * 2f)))), (_e737 - (0.05f * _e738)));
}
let _e743 = phi_6770_;
param_275 = _e743;
let _e744 = baLen_f((&param_275));
if _e727 {
phi_6772_ = (_e744 - 0.86f);
} else {
let _e747 = q_2[1u];
let _e748 = (*i_3);
param_276 = vec2<f32>((_e747 * (14f + f32(_e748))), 2f);
let _e753 = noise_f((&param_276));
phi_6772_ = ((_e744 - 1.22f) + (0.035f * _e753));
}
let _e757 = phi_6772_;
let _e759 = g;
if _e727 {
phi_6775_ = 1f;
} else {
let _e762 = q_2[0u];
phi_6775_ = sign(_e762);
}
let _e765 = phi_6775_;
g = mix(_e759, ((_e743 / vec2(_e744)) * vec2<f32>(_e765, 1f)), vec2(_e726));
phi_6776_ = mix(_e721, _e757, _e726);
}
let _e771 = phi_6776_;
let _e774 = given.uOwn[4i];
phi_6778_ = _e771;
if (_e774 < 0f) {
let _e777 = (*i_3);
let _e780 = baC[_e777][3u];
let _e785 = (*i_3);
let _e788 = baC[_e785][3u];
phi_6778_ = mix(_e771, ((abs(((_e771 + 0.07f) + (0.1f * _e780))) - 0.07f) - (0.1f * _e788)), -(_e774));
}
let _e794 = phi_6778_;
baIn = _e794;
let _e796 = g[0u];
let _e799 = g[1u];
g[0u] = (((_e796 * _e623) - (_e799 * _e600)) / _e605);
let _e803 = g;
param_277 = _e803;
let _e804 = baLen_f((&param_277));
let _e805 = g;
baG = (_e805 / vec2(_e804));
let _e808 = (*f_1)[2u];
return ((_e794 * _e808) / _e804);
}
fn baSee_f(a_6: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e562 = (*a_6);
let _e565 = (*a_6)[2u];
let _e568 = (*a_6)[2u];
return ((_e562.xy + (vec2<f32>(0f, 0.1f) * _e565)) * (1f + (0.14f * _e568)));
}
fn baFall_f(a_7: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e562 = (*a_7);
let _e564 = baK;
let _e566 = (*a_7)[2u];
return (_e562.xy + (_e564 * (_e566 - -0.4f)));
}
fn baPut_f(k_4: ptr<function, i32>) {
let _e562 = ba2_;
ba3_ = _e562;
let _e563 = ba1_;
ba2_ = _e563;
let _e564 = ba0_;
ba1_ = _e564;
let _e565 = (*k_4);
ba0_ = _e565;
return;
}
fn baTie_f(e_3: ptr<function, vec3<f32>>, len_4: ptr<function, f32>) -> vec3<f32> {
var param_278: vec3<f32>;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: f32;
let _e571 = baTs;
let _e572 = baP;
let _e573 = (*e_3);
param_278 = _e573;
let _e574 = baFall_f((&param_278));
param_279 = (_e572 - _e574);
let _e576 = (*len_4);
param_280 = _e576;
let _e577 = baDrop_f((&param_279), (&param_280));
baTs = min(_e571, _e577);
let _e579 = baTd;
let _e580 = baP;
let _e581 = (*e_3);
param_281 = _e581;
let _e582 = baSee_f((&param_281));
param_282 = (_e580 - _e582);
let _e584 = (*len_4);
param_283 = _e584;
let _e585 = baDrop_f((&param_282), (&param_283));
baTd = min(_e579, _e585);
let _e587 = (*e_3);
param_284 = _e587;
let _e588 = (*len_4);
param_285 = _e588;
let _e589 = baDown_f((&param_284), (&param_285));
return _e589;
}
fn bH_f(k_5: ptr<function, i32>, e_4: ptr<function, vec3<f32>>, len_5: ptr<function, f32>, turn_2: ptr<function, f32>, sway: ptr<function, f32>, wave: ptr<function, f32>, loud_1: ptr<function, f32>, size: ptr<function, f32>, top: ptr<function, f32>, wide: ptr<function, f32>) {
var param_286: i32;
var param_287: vec3<f32>;
var param_288: f32;
var param_289: f32;
var param_290: vec3<f32>;
var param_291: f32;
var f_2: vec4<f32>;
var param_292: f32;
var d_3: vec2<f32>;
var param_293: vec3<f32>;
var g_1: vec2<f32>;
var param_294: vec3<f32>;
var param_295: i32;
var param_296: i32;
var phi_994_: bool;
var phi_1028_: bool;
let _e585 = (*k_5);
let _e587 = (*k_5);
let _e590 = (*k_5);
if (((_e585 != 0i) && (_e587 != 1i)) && (_e590 != 3i)) {
let _e593 = baFew;
let _e594 = (*size);
(*size) = (_e594 * _e593);
let _e596 = baFew;
let _e597 = (*len_5);
(*len_5) = (_e597 * _e596);
let _e599 = (*size);
if (_e599 < 0.003f) {
let _e601 = (*k_5);
let _e602 = (*e_4);
let _e603 = (*loud_1);
baC[_e601] = vec4<f32>(_e602.x, _e602.y, _e602.z, _e603);
let _e609 = (*k_5);
baF[_e609] = vec4<f32>(1f, 0f, 0.003f, 1f);
return;
}
} else {
let _e611 = baFew;
let _e614 = (*size);
(*size) = (_e614 * (1.5f - (0.5f * _e611)));
}
let _e618 = given.uOwn[1i];
if (_e618 != 0f) {
let _e620 = (*top);
let _e621 = abs(_e618);
(*top) = mix(_e620, 0.86f, _e621);
let _e623 = (*wide);
(*wide) = mix(_e623, 0.9f, _e621);
}
let _e627 = given.uOwn[2i];
if (_e627 != 0f) {
let _e629 = (*k_5);
param_286 = _e629;
let _e630 = (*e_4);
param_287 = _e630;
let _e631 = (*len_5);
param_288 = _e631;
baLay_f((&param_286), (&param_287), (&param_288));
let _e632 = param_287;
(*e_4) = _e632;
let _e633 = param_288;
(*len_5) = _e633;
param_289 = -(_e627);
let _e635 = baUp_f((&param_289));
let _e638 = (*size);
(*size) = (_e638 * (1f - (0.38f * _e635)));
}
let _e640 = (*e_4);
param_290 = _e640;
let _e641 = (*len_5);
param_291 = _e641;
let _e642 = baTie_f((&param_290), (&param_291));
let _e643 = (*size);
let _e644 = (*top);
(*e_4) = (_e642 - vec3<f32>(0f, (_e643 * _e644), 0f));
let _e648 = (*turn_2);
let _e649 = (*sway);
let _e650 = (*wave);
let _e653 = baGain;
let _e654 = (*loud_1);
param_292 = ((_e648 + (_e649 * _e650)) + (_e653 * _e654));
let _e657 = baTurn_f((&param_292));
let _e658 = (*size);
let _e659 = (*wide);
let _e662 = vec4<f32>(_e657.x, _e657.y, _e658, _e659);
f_2 = _e662;
let _e663 = (*k_5);
let _e664 = (*e_4);
let _e665 = (*loud_1);
baC[_e663] = vec4<f32>(_e664.x, _e664.y, _e664.z, _e665);
let _e671 = (*k_5);
baF[_e671] = _e662;
let _e673 = baP;
let _e674 = (*e_4);
param_293 = _e674;
let _e675 = baSee_f((&param_293));
d_3 = abs((_e673 - _e675));
let _e678 = baP;
let _e679 = (*e_4);
param_294 = _e679;
let _e680 = baFall_f((&param_294));
g_1 = abs((_e678 - _e680));
let _e683 = (*size);
let _e684 = (_e683 * 1.1f);
let _e686 = d_3[0u];
let _e687 = (*size);
let _e688 = (*wide);
let _e690 = f_2[0u];
let _e695 = (_e686 < (_e687 * ((_e688 * abs(_e690)) + 0.12f)));
phi_994_ = _e695;
if _e695 {
let _e697 = d_3[1u];
phi_994_ = (_e697 < _e684);
}
let _e700 = phi_994_;
if _e700 {
let _e701 = (*k_5);
param_295 = _e701;
baPut_f((&param_295));
}
let _e703 = g_1[0u];
let _e704 = (*size);
let _e705 = (*wide);
let _e706 = f_2[0u];
let _e708 = baK[0u];
let _e710 = f_2[1u];
let _e717 = baSoft;
let _e719 = (_e703 < ((_e704 * ((_e705 * abs((_e706 + (_e708 * _e710)))) + 0.1f)) + _e717));
phi_1028_ = _e719;
if _e719 {
let _e721 = g_1[1u];
let _e722 = baSoft;
phi_1028_ = (_e721 < (_e684 + _e722));
}
let _e726 = phi_1028_;
if _e726 {
let _e727 = (*k_5);
param_296 = (_e727 + 8i);
baPut_f((&param_296));
}
return;
}
fn baSeg_f(p_11: ptr<function, vec2<f32>>, a_8: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> f32 {
let _e564 = (*b_3);
let _e565 = (*a_8);
let _e566 = (_e564 - _e565);
let _e567 = (*p_11);
let _e568 = (*a_8);
let _e569 = (_e567 - _e568);
return length((_e569 - (_e566 * clamp((dot(_e569, _e566) / max(dot(_e566, _e566), 0.000001f)), 0f, 1f))));
}
fn bA_f(e_5: ptr<function, vec3<f32>>, len_6: ptr<function, f32>, turn_3: ptr<function, f32>, tip: ptr<function, f32>, l: ptr<function, f32>, r_1: ptr<function, f32>) {
var t_1: vec2<f32>;
var param_297: f32;
var param_298: vec3<f32>;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: vec3<f32>;
var param_302: vec3<f32>;
var param_303: vec3<f32>;
var param_304: vec2<f32>;
var param_305: vec2<f32>;
var param_306: vec2<f32>;
var param_307: vec2<f32>;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
let _e583 = given.uOwn[2i];
if (_e583 != 0f) {
let _e586 = (1f - abs(_e583));
let _e587 = (*len_6);
(*len_6) = (_e587 * _e586);
let _e589 = (*l);
(*l) = (_e589 * _e586);
let _e591 = (*r_1);
(*r_1) = (_e591 * _e586);
}
let _e593 = (*turn_3);
param_297 = _e593;
let _e594 = baTurn_f((&param_297));
t_1 = _e594;
let _e596 = t_1[0u];
let _e597 = (*tip);
let _e599 = t_1[1u];
let _e600 = vec3<f32>(_e596, _e597, _e599);
let _e601 = (*e_5);
param_298 = _e601;
let _e602 = (*len_6);
param_299 = _e602;
let _e603 = baTie_f((&param_298), (&param_299));
(*e_5) = _e603;
let _e604 = (*e_5);
let _e605 = (*l);
baLe = (_e604 - (_e600 * _e605));
let _e608 = (*e_5);
let _e609 = (*r_1);
baRe = (_e608 + (_e600 * _e609));
let _e612 = baLe;
param_300 = _e612;
let _e613 = baSee_f((&param_300));
let _e614 = baRe;
param_301 = _e614;
let _e615 = baSee_f((&param_301));
let _e616 = baRs;
let _e617 = baLe;
param_302 = _e617;
let _e618 = baFall_f((&param_302));
let _e619 = baRe;
param_303 = _e619;
let _e620 = baFall_f((&param_303));
let _e621 = baP;
param_304 = _e621;
param_305 = _e618;
param_306 = _e620;
let _e622 = baSeg_f((&param_304), (&param_305), (&param_306));
baRs = min(_e616, _e622);
let _e624 = baP;
param_307 = _e624;
param_308 = _e613;
param_309 = _e615;
let _e625 = baSeg_f((&param_307), (&param_308), (&param_309));
let _e626 = baRd;
if (_e625 < _e626) {
baRd = _e625;
baRa = _e613;
baRb = _e615;
}
return;
}
fn baTree_f(p_12: ptr<function, vec2<f32>>) {
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: vec3<f32>;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: vec3<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: i32;
var param_330: vec3<f32>;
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
var param_341: i32;
var param_342: vec3<f32>;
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
var param_353: vec3<f32>;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: i32;
var param_362: vec3<f32>;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: vec3<f32>;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: i32;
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
var param_393: i32;
var param_394: vec3<f32>;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: vec3<f32>;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: vec3<f32>;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: i32;
var param_417: vec3<f32>;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: i32;
var param_429: vec3<f32>;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: vec3<f32>;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: i32;
var param_443: vec3<f32>;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
let _e704 = (*p_12);
baP = _e704;
baTd = 9f;
baTs = 9f;
baRd = 9f;
baRs = 9f;
baRa = vec2<f32>(0f, 0f);
baRb = vec2<f32>(1f, 1f);
ba3_ = -1i;
ba2_ = -1i;
ba1_ = -1i;
ba0_ = -1i;
let _e706 = given.uCue;
let _e709 = ((2f * _e706) * (1f - _e706));
let _e711 = given.uEnergy;
let _e713 = (0.15f + (0.3f * _e711));
let _e715 = (0.03f + (0.06f * _e711));
baGain = (0.25f + (0.5f * _e711));
let _e720 = given.uOwn[0i];
if (_e720 > 0f) {
param_310 = -0.1f;
baMany_f((&param_310));
}
param_311 = 97f;
param_312 = 0.06f;
let _e722 = bW_f((&param_311), (&param_312));
let _e728 = given.uPad;
let _e730 = given.uDrone;
param_313 = vec3<f32>(-0.1f, 1.4f, 0f);
param_314 = 1.005f;
param_315 = ((0.1f + (0.26f * _e722)) + _e709);
param_316 = (0.02f + ((_e715 * 0.5f) * (_e728 - _e730)));
param_317 = 0.46f;
param_318 = 0.22f;
bA_f((&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318));
let _e734 = baLe;
let _e735 = baRe;
let _e736 = baFew;
param_319 = 71f;
param_320 = 0.33f;
let _e738 = bW_f((&param_319), (&param_320));
let _e746 = given.uMid;
let _e750 = baFew;
let _e752 = baFew;
param_321 = _e734;
param_322 = (0.05f * _e736);
param_323 = (((-0.25f + (0.4f * _e738)) + (_e713 * _e728)) + (_e709 * 1.2f));
param_324 = (-0.03f + (_e715 * (_e728 - _e746)));
param_325 = (0.16f * _e750);
param_326 = (0.2f * _e752);
bA_f((&param_321), (&param_322), (&param_323), (&param_324), (&param_325), (&param_326));
let _e754 = baRe;
param_327 = 43f;
param_328 = 0.16f;
let _e755 = bW_f((&param_327), (&param_328));
param_329 = 1i;
let _e756 = baLe;
param_330 = _e756;
param_331 = 0.05f;
param_332 = 0.5f;
param_333 = 0.55f;
param_334 = _e755;
param_335 = _e728;
param_336 = 0.135f;
param_337 = 0.8f;
param_338 = 0.92f;
bH_f((&param_329), (&param_330), (&param_331), (&param_332), (&param_333), (&param_334), (&param_335), (&param_336), (&param_337), (&param_338));
param_339 = 37f;
param_340 = 0.03f;
let _e757 = bW_f((&param_339), (&param_340));
let _e759 = given.uMic;
param_341 = 4i;
param_342 = _e754;
param_343 = 0.2f;
param_344 = -0.5f;
param_345 = 0.7f;
param_346 = _e757;
param_347 = max(_e746, _e759);
param_348 = 0.09f;
param_349 = 0.92f;
param_350 = 0.62f;
bH_f((&param_341), (&param_342), (&param_343), (&param_344), (&param_345), (&param_346), (&param_347), (&param_348), (&param_349), (&param_350));
param_351 = 83f;
param_352 = 0.8f;
let _e761 = bW_f((&param_351), (&param_352));
let _e768 = given.uTexture;
param_353 = _e735;
param_354 = 0.06f;
param_355 = ((-0.1f + (0.28f * _e761)) + (_e709 * 1.1f));
param_356 = (-0.05f + ((_e715 * 0.6f) * (_e730 - _e768)));
param_357 = 0.17f;
param_358 = 0.4f;
bA_f((&param_353), (&param_354), (&param_355), (&param_356), (&param_357), (&param_358));
let _e772 = baRe;
param_359 = 61f;
param_360 = 0.41f;
let _e773 = bW_f((&param_359), (&param_360));
param_361 = 0i;
let _e774 = baLe;
param_362 = _e774;
param_363 = 0.05f;
param_364 = -0.4f;
param_365 = 0.42f;
param_366 = _e773;
param_367 = _e730;
param_368 = 0.172f;
param_369 = 0.86f;
param_370 = 0.74f;
bH_f((&param_361), (&param_362), (&param_363), (&param_364), (&param_365), (&param_366), (&param_367), (&param_368), (&param_369), (&param_370));
let _e775 = baFew;
param_371 = 59f;
param_372 = 0.27f;
let _e777 = bW_f((&param_371), (&param_372));
let _e785 = given.uPhrase;
let _e789 = baFew;
let _e791 = baFew;
param_373 = _e772;
param_374 = (0.05f * _e775);
param_375 = (((0.3f + (0.38f * _e777)) + (_e713 * _e768)) + (_e709 * 1.3f));
param_376 = (0.03f + (_e715 * (_e785 - _e768)));
param_377 = (0.19f * _e789);
param_378 = (0.17f * _e791);
bA_f((&param_373), (&param_374), (&param_375), (&param_376), (&param_377), (&param_378));
let _e793 = baLe;
param_379 = 45f;
param_380 = 0.86f;
let _e794 = bW_f((&param_379), (&param_380));
param_381 = 2i;
let _e795 = baRe;
param_382 = _e795;
param_383 = 0.04f;
param_384 = 0.35f;
param_385 = 0.6f;
param_386 = _e794;
param_387 = _e768;
param_388 = 0.16f;
param_389 = 0.86f;
param_390 = 0.6f;
bH_f((&param_381), (&param_382), (&param_383), (&param_384), (&param_385), (&param_386), (&param_387), (&param_388), (&param_389), (&param_390));
param_391 = 41f;
param_392 = 0.22f;
let _e796 = bW_f((&param_391), (&param_392));
param_393 = 3i;
param_394 = _e793;
param_395 = 0.13f;
param_396 = -0.4f;
param_397 = 0.5f;
param_398 = _e796;
param_399 = _e785;
param_400 = 0.14f;
param_401 = 0.76f;
param_402 = 0.85f;
bH_f((&param_393), (&param_394), (&param_395), (&param_396), (&param_397), (&param_398), (&param_399), (&param_400), (&param_401), (&param_402));
let _e798 = baC[0i];
param_403 = _e798.xyz;
param_404 = 0.15f;
let _e800 = baDown_f((&param_403), (&param_404));
let _e801 = baFew;
param_405 = 67f;
param_406 = 0.52f;
let _e803 = bW_f((&param_405), (&param_406));
let _e807 = given.uLow;
let _e815 = given.uHits;
param_407 = (1f - _e815);
let _e818 = baSin_f((&param_407));
let _e821 = baFew;
let _e823 = baFew;
param_408 = _e800;
param_409 = (0.075f * _e801);
param_410 = (((0.15f + (0.35f * _e803)) + (_e713 * _e807)) + (_e709 * 1.4f));
param_411 = ((0.02f - (_e715 * _e807)) + ((0.25f * _e815) * _e818));
param_412 = (0.14f * _e821);
param_413 = (0.2f * _e823);
bA_f((&param_408), (&param_409), (&param_410), (&param_411), (&param_412), (&param_413));
let _e825 = baRe;
param_414 = 39f;
param_415 = 0.35f;
let _e826 = bW_f((&param_414), (&param_415));
param_416 = 5i;
let _e827 = baLe;
param_417 = _e827;
param_418 = 0.07f;
param_419 = 0.3f;
param_420 = 0.5f;
param_421 = _e826;
param_422 = 0f;
param_423 = 0.085f;
param_424 = 0.64f;
param_425 = 0.86f;
bH_f((&param_416), (&param_417), (&param_418), (&param_419), (&param_420), (&param_421), (&param_422), (&param_423), (&param_424), (&param_425));
param_426 = 35f;
param_427 = 0.94f;
let _e828 = bW_f((&param_426), (&param_427));
param_428 = 6i;
param_429 = _e825;
param_430 = 0.07f;
param_431 = 0.2f;
param_432 = 0.6f;
param_433 = _e828;
param_434 = _e807;
param_435 = 0.062f;
param_436 = 0.74f;
param_437 = 1f;
bH_f((&param_428), (&param_429), (&param_430), (&param_431), (&param_432), (&param_433), (&param_434), (&param_435), (&param_436), (&param_437));
let _e830 = baC[4i];
param_438 = _e830.xyz;
param_439 = 0.08f;
let _e832 = baDown_f((&param_438), (&param_439));
param_440 = 31f;
param_441 = 0.6f;
let _e833 = bW_f((&param_440), (&param_441));
let _e835 = given.uHigh;
let _e837 = given.uKeys;
param_442 = 7i;
param_443 = _e832;
param_444 = 0.06f;
param_445 = -0.3f;
param_446 = 0.6f;
param_447 = _e833;
param_448 = max(_e835, _e837);
param_449 = 0.064f;
param_450 = 0.62f;
param_451 = 0.8f;
bH_f((&param_442), (&param_443), (&param_444), (&param_445), (&param_446), (&param_447), (&param_448), (&param_449), (&param_450), (&param_451));
return;
}
fn baWindow_f(p_13: ptr<function, vec2<f32>>, so: ptr<function, f32>) -> f32 {
var q_3: vec2<f32>;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: vec2<f32>;
var param_464: f32;
var param_465: vec2<f32>;
var param_466: vec2<f32>;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var phi_6801_: f32;
var phi_6802_: f32;
let _e582 = (*p_13);
let _e584 = baLoop;
q_3 = ((_e582 * mat2x2<f32>(vec2<f32>(0.914f, 0.407f), vec2<f32>(-0.407f, 0.914f))) - vec2<f32>((0.02f + (0.06f * _e584)), 0f));
let _e589 = (*so);
let _e592 = q_3[1u];
param_452 = -(_e589);
let _e595 = (*so);
param_453 = _e595;
param_454 = (0.41f - abs(_e592));
let _e596 = baS_f((&param_452), (&param_453), (&param_454));
let _e597 = (*so);
let _e600 = q_3[0u];
param_455 = -(_e597);
let _e603 = (*so);
param_456 = _e603;
param_457 = (0.86f - abs(_e600));
let _e604 = baS_f((&param_455), (&param_456), (&param_457));
let _e606 = (*so);
let _e608 = q_3[0u];
param_458 = 0.004f;
param_459 = (0.004f + _e606);
param_460 = (abs((_e608 - 0.33f)) - 0.012f);
let _e612 = baS_f((&param_458), (&param_459), (&param_460));
let _e615 = ((_e596 * _e604) * (0.2f + (0.8f * _e612)));
let _e618 = given.uOwn[5i];
phi_6801_ = _e615;
if (_e618 > 0f) {
let _e621 = given.uTime;
param_461 = (_e621 * 0.07692308f);
let _e623 = baSin_f((&param_461));
param_462 = (_e621 * 0.05882353f);
let _e625 = baSin_f((&param_462));
let _e628 = q_3;
let _e629 = (_e628 + (vec2<f32>(_e623, _e625) * 0.03f));
q_3 = _e629;
let _e630 = (*so);
let _e632 = (*so);
param_463 = (_e629 * 6.5f);
let _e635 = noise_f((&param_463));
let _e637 = q_3;
param_464 = (_e621 * 0.021276595f);
let _e640 = baSin_f((&param_464));
param_465 = ((_e637 * 13f) + vec2((7f * _e640)));
let _e644 = noise_f((&param_465));
let _e647 = q_3;
param_466 = (_e647 * 2f);
let _e649 = noise_f((&param_466));
param_467 = (0.4f - _e630);
param_468 = (0.52f + _e632);
param_469 = (((0.6f * _e635) + (0.4f * _e644)) + (0.12f * _e649));
let _e652 = baS_f((&param_467), (&param_468), (&param_469));
phi_6801_ = mix(_e615, _e652, _e618);
}
let _e655 = phi_6801_;
phi_6802_ = _e655;
if (_e618 < 0f) {
let _e657 = (*p_13);
let _e658 = (_e657 - vec2<f32>(-0.42f, -0.2f));
q_3 = _e658;
phi_6802_ = mix(_e655, (1.5f * exp((-2.3f * dot(_e658, _e658)))), -(_e618));
}
let _e666 = phi_6802_;
return _e666;
}
fn baPlates_f(p_14: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_470: f32;
var param_471: f32;
var param_472: vec2<f32>;
var param_473: f32;
var param_474: vec2<f32>;
var param_475: f32;
var param_476: f32;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var q_4: vec2<f32>;
var C: vec4<f32>;
var F: vec4<f32>;
var param_481: vec3<f32>;
var param_482: vec3<f32>;
var off: vec2<f32>;
var param_483: i32;
var param_484: vec2<f32>;
var param_485: vec4<f32>;
var param_486: vec2<f32>;
var param_487: f32;
var param_488: f32;
var param_489: f32;
var param_490: f32;
var param_491: i32;
var param_492: vec3<f32>;
var param_493: f32;
var param_494: vec3<f32>;
var param_495: vec3<f32>;
var param_496: vec3<f32>;
var param_497: f32;
var param_498: vec2<f32>;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: vec2<f32>;
var param_503: vec2<f32>;
var param_504: f32;
var param_505: f32;
var param_506: f32;
var param_507: f32;
var param_508: f32;
var param_509: f32;
var param_510: f32;
var param_511: f32;
var param_512: f32;
var param_513: f32;
var param_514: f32;
var param_515: f32;
var param_516: vec2<f32>;
var param_517: f32;
var rv: vec2<f32>;
var param_518: vec2<f32>;
var param_519: f32;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: f32;
var param_524: f32;
var param_525: f32;
var C_1: vec4<f32>;
var F_1: vec4<f32>;
var param_526: i32;
var param_527: vec2<f32>;
var param_528: f32;
var param_529: i32;
var param_530: vec3<f32>;
var n_1: vec3<f32>;
var param_531: vec3<f32>;
var param_532: vec2<f32>;
var param_533: f32;
var param_534: i32;
var param_535: f32;
var param_536: f32;
var param_537: f32;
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
var phi_6851_: f32;
var phi_6839_: vec3<f32>;
var phi_6829_: f32;
var phi_6815_: i32;
var phi_7039_: f32;
var phi_7011_: f32;
var phi_6959_: vec2<f32>;
var phi_6937_: f32;
var phi_6915_: i32;
var phi_6876_: f32;
var phi_6816_: i32;
var phi_6817_: i32;
var phi_6818_: vec2<f32>;
var phi_6819_: f32;
var phi_6820_: f32;
var phi_6821_: f32;
var phi_6822_: vec2<f32>;
var phi_6880_: f32;
var phi_6842_: f32;
var phi_6895_: vec3<f32>;
var phi_6854_: f32;
var phi_3531_: bool;
var phi_7059_: f32;
var phi_7052_: f32;
var phi_7024_: f32;
var phi_6972_: vec2<f32>;
var phi_6950_: f32;
var phi_6928_: i32;
var phi_7056_: f32;
var phi_7041_: f32;
var phi_7013_: f32;
var phi_6961_: vec2<f32>;
var phi_6939_: f32;
var phi_6917_: i32;
var phi_6894_: vec3<f32>;
var phi_6878_: f32;
var phi_6872_: f32;
var phi_6868_: i32;
var phi_7038_: f32;
var phi_7010_: f32;
var phi_6958_: vec2<f32>;
var phi_6936_: f32;
var phi_6914_: i32;
var phi_6892_: vec3<f32>;
var phi_6875_: f32;
var phi_6870_: f32;
var phi_6898_: vec3<f32>;
var phi_6899_: vec3<f32>;
var phi_6900_: vec3<f32>;
var phi_6905_: vec3<f32>;
var phi_6906_: vec3<f32>;
var phi_6907_: vec3<f32>;
var phi_6975_: vec3<f32>;
var phi_6979_: vec3<f32>;
var phi_6980_: vec3<f32>;
var phi_6985_: vec3<f32>;
var phi_6991_: vec3<f32>;
var phi_6997_: vec3<f32>;
var phi_7054_: vec3<f32>;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: vec2<f32>;
var local_13: f32;
var local_14: i32;
var local_15: f32;
let _e650 = baLoop;
let _e653 = baLoop;
let _e658 = given.uSpace;
baK = (vec2<f32>((0.34f + (0.06f * _e650)), (-0.27f + (0.04f * _e653))) * (0.75f + (0.5f * _e658)));
let _e662 = baK;
let _e663 = -(_e662);
let _e667 = normalize(vec3<f32>(_e663.x, _e663.y, 0.8f));
let _e670 = given.uOwn[5i];
if (_e670 < 0f) {
let _e672 = baK;
let _e673 = baB;
let _e674 = baLoop;
baK = mix(_e672, ((_e673 - vec2<f32>((-0.42f + (0.03f * _e674)), -0.5f)) * 0.75f), vec2(-(_e670)));
}
let _e685 = given.uOwn[4i];
param_470 = _e685;
let _e686 = baUp_f((&param_470));
let _e689 = given.uOwn[7i];
param_471 = _e689;
let _e690 = baUp_f((&param_471));
let _e693 = given.uOwn[1i];
let _e698 = given.uTone;
let _e699 = mix(0.016f, 0.006f, _e698);
let _e701 = baB;
param_472 = _e701;
param_473 = (_e699 * 3f);
let _e702 = baWindow_f((&param_472), (&param_473));
let _e704 = given.uLevel;
let _e707 = (vec3<f32>(1f, 0.9f, 0.75f) * (0.68f + (0.14f * _e704)));
let _e709 = baN[0u];
let _e711 = baN[0u];
let _e713 = baN[1u];
let _e714 = (_e711 - _e713);
baSoft = (_e699 * 1.5f);
let _e717 = (*p_14);
param_474 = _e717;
baTree_f((&param_474));
let _e718 = (_e699 * 0.5f);
param_475 = (0.003f + _e718);
param_476 = (0.003f - _e718);
let _e721 = baRs;
param_477 = _e721;
let _e722 = baS_f((&param_475), (&param_476), (&param_477));
param_478 = (0.001f + _e718);
param_479 = 0f;
let _e725 = baTs;
param_480 = _e725;
let _e726 = baS_f((&param_478), (&param_479), (&param_480));
q_4 = vec2<f32>(0f, 0f);
phi_6851_ = max((_e722 * 0.55f), (_e726 * 0.2f));
phi_6839_ = vec3<f32>(1f, 1f, 1f);
phi_6829_ = -9f;
phi_6815_ = 0i;
phi_7039_ = 0f;
phi_7011_ = 0f;
phi_6959_ = vec2<f32>(0f, 0f);
phi_6937_ = 0f;
phi_6915_ = -1i;
phi_6876_ = 0f;
loop {
let _e730 = phi_6851_;
let _e732 = phi_6839_;
let _e734 = phi_6829_;
let _e736 = phi_6815_;
let _e738 = phi_7039_;
let _e740 = phi_7011_;
let _e742 = phi_6959_;
let _e744 = phi_6937_;
let _e746 = phi_6915_;
let _e748 = phi_6876_;
phi_7038_ = _e738;
phi_7010_ = _e740;
phi_6958_ = _e742;
phi_6936_ = _e744;
phi_6914_ = _e746;
phi_6892_ = _e732;
phi_6875_ = _e748;
phi_6870_ = _e730;
if (_e736 < 4i) {
let _e750 = (_e736 == 0i);
if _e750 {
let _e751 = ba0_;
phi_6817_ = _e751;
} else {
if (_e736 == 1i) {
let _e753 = ba1_;
phi_6816_ = _e753;
} else {
let _e755 = ba2_;
let _e756 = ba3_;
phi_6816_ = select(_e756, _e755, (_e736 == 2i));
}
let _e759 = phi_6816_;
phi_6817_ = _e759;
}
let _e761 = phi_6817_;
let _e763 = (max(_e761, 0i) & 7i);
let _e764 = (_e761 > 7i);
let _e766 = baC[_e763];
C = _e766;
let _e768 = baF[_e763];
F = _e768;
if !(_e764) {
let _e771 = C[2u];
let _e775 = F[2u];
F[2u] = (_e775 * (1f + (0.14f * _e771)));
}
let _e777 = (*p_14);
if _e764 {
param_481 = _e766.xyz;
let _e779 = baFall_f((&param_481));
phi_6818_ = _e779;
} else {
param_482 = _e766.xyz;
let _e781 = baSee_f((&param_482));
phi_6818_ = _e781;
}
let _e783 = phi_6818_;
let _e784 = (_e777 - _e783);
if (_e763 == 0i) {
phi_6820_ = 0.05f;
} else {
if (_e763 > 5i) {
phi_6819_ = 0.2f;
} else {
phi_6819_ = select(0.03f, 0.1f, (_e763 == 5i));
}
let _e790 = phi_6819_;
phi_6820_ = _e790;
}
let _e792 = phi_6820_;
let _e794 = F[2u];
let _e797 = F[1u];
let _e800 = F[0u];
let _e804 = F[0u];
let _e807 = ((vec2<f32>(-(_e797), (0.1f * _e800)) * (_e792 * _e794)) * select(1f, -1f, (_e804 < 0f)));
off = _e807;
if _e764 {
phi_6821_ = 1f;
} else {
phi_6821_ = clamp((dot(_e784, _e807) / max(dot(_e807, _e807), 0.000000001f)), -1f, 1f);
}
let _e814 = phi_6821_;
if _e764 {
phi_6822_ = _e784;
} else {
phi_6822_ = (_e784 - (_e807 * _e814));
}
let _e818 = phi_6822_;
let _e819 = baK;
param_483 = _e763;
param_484 = _e818;
let _e822 = F;
param_485 = _e822;
param_486 = select(vec2<f32>(0f, 0.1f), _e819, vec2(_e764));
let _e823 = baEdge_f((&param_483), (&param_484), (&param_485), (&param_486));
param_487 = _e823;
let _e824 = baCov_f((&param_487));
if _e764 {
let _e826 = C[2u];
let _e831 = (_e699 * (0.4f + (1.2f * max((_e826 - -0.4f), 0f))));
param_488 = _e831;
param_489 = -(_e831);
param_490 = _e823;
let _e833 = baS_f((&param_488), (&param_489), (&param_490));
phi_6880_ = _e748;
phi_6842_ = _e833;
if (_e763 == 7i) {
phi_6880_ = _e833;
phi_6842_ = (_e833 * 0.85f);
}
let _e837 = phi_6880_;
let _e839 = phi_6842_;
phi_6895_ = _e732;
phi_6854_ = _e839;
if (_e686 > 0f) {
param_491 = _e763;
let _e841 = baSound_f((&param_491));
param_492 = _e841;
let _e842 = baOwn_f((&param_492));
phi_6895_ = mix(_e732, _e842, vec3(((_e839 * _e686) * 0.9f)));
phi_6854_ = (_e839 * (1f - (0.85f * _e686)));
}
let _e851 = phi_6895_;
let _e853 = phi_6854_;
phi_7056_ = _e734;
phi_7041_ = _e738;
phi_7013_ = _e740;
phi_6961_ = _e742;
phi_6939_ = _e744;
phi_6917_ = _e746;
phi_6894_ = _e851;
phi_6878_ = _e837;
phi_6872_ = max(_e730, _e853);
} else {
let _e857 = ((_e761 >= 0i) && (_e824 > 0f));
phi_3531_ = _e857;
if _e857 {
let _e859 = C[2u];
phi_3531_ = (_e859 > _e734);
}
let _e862 = phi_3531_;
phi_7059_ = _e734;
phi_7052_ = _e738;
phi_7024_ = _e740;
phi_6972_ = _e742;
phi_6950_ = _e744;
phi_6928_ = _e746;
if _e862 {
let _e864 = C[2u];
let _e865 = (1f - _e814);
let _e866 = baG;
param_493 = (_e823 - (_e865 * dot(_e866, _e807)));
let _e870 = baCov_f((&param_493));
let _e872 = baIn;
let _e873 = baQ;
let _e875 = off[0u];
let _e877 = F[0u];
let _e880 = F[0u];
let _e884 = F[2u];
q_4 = (_e873 - vec2<f32>(((_e865 * _e875) / ((max(abs(_e877), 0.06f) * sign((_e880 + 0.000001f))) * _e884)), 0f));
phi_7059_ = _e864;
phi_7052_ = _e824;
phi_7024_ = min(_e824, _e870);
phi_6972_ = _e784;
phi_6950_ = _e872;
phi_6928_ = _e763;
}
let _e890 = phi_7059_;
let _e892 = phi_7052_;
let _e894 = phi_7024_;
let _e896 = phi_6972_;
let _e898 = phi_6950_;
let _e900 = phi_6928_;
phi_7056_ = _e890;
phi_7041_ = _e892;
phi_7013_ = _e894;
phi_6961_ = _e896;
phi_6939_ = _e898;
phi_6917_ = _e900;
phi_6894_ = _e732;
phi_6878_ = _e748;
phi_6872_ = _e730;
}
let _e902 = phi_7056_;
let _e904 = phi_7041_;
let _e906 = phi_7013_;
let _e908 = phi_6961_;
let _e910 = phi_6939_;
let _e912 = phi_6917_;
let _e914 = phi_6894_;
let _e916 = phi_6878_;
let _e918 = phi_6872_;
local_7 = _e918;
local_8 = _e914;
local_9 = _e902;
local_10 = _e904;
local_11 = _e906;
local_12 = _e908;
local_13 = _e910;
local_14 = _e912;
local_15 = _e916;
if _e750 {
let _e919 = ba1_;
phi_6868_ = _e919;
} else {
let _e921 = ba2_;
let _e922 = ba3_;
phi_6868_ = select(_e922, _e921, (_e736 == 1i));
}
let _e925 = phi_6868_;
if (_e925 < 0i) {
phi_7038_ = _e904;
phi_7010_ = _e906;
phi_6958_ = _e908;
phi_6936_ = _e910;
phi_6914_ = _e912;
phi_6892_ = _e914;
phi_6875_ = _e916;
phi_6870_ = _e918;
break;
}
continue;
} else {
break;
}
continuing {
let _e1398 = local_7;
phi_6851_ = _e1398;
let _e1401 = local_8;
phi_6839_ = _e1401;
let _e1404 = local_9;
phi_6829_ = _e1404;
phi_6815_ = (_e736 + 1i);
let _e1408 = local_10;
phi_7039_ = _e1408;
let _e1411 = local_11;
phi_7011_ = _e1411;
let _e1414 = local_12;
phi_6959_ = _e1414;
let _e1417 = local_13;
phi_6937_ = _e1417;
let _e1420 = local_14;
phi_6915_ = _e1420;
let _e1423 = local_15;
phi_6876_ = _e1423;
}
}
let _e929 = phi_7038_;
let _e931 = phi_7010_;
let _e933 = phi_6958_;
let _e935 = phi_6936_;
let _e937 = phi_6914_;
let _e939 = phi_6892_;
let _e941 = phi_6875_;
let _e943 = phi_6870_;
let _e944 = (*p_14);
let _e946 = baC[5i];
param_494 = _e946.xyz;
let _e948 = baSee_f((&param_494));
let _e950 = ((_e944 - _e948) + vec2<f32>(0.03f, -0.01f));
let _e951 = (1f - _e943);
let _e954 = given.uCue;
let _e956 = baB;
let _e957 = baB;
let _e969 = baB[0u];
let _e974 = baB[1u];
let _e990 = given.uKeys;
let _e996 = given.uKind[4i];
param_495 = _e996;
let _e997 = baOwn_f((&param_495));
let _e1000 = given.uHits;
let _e1003 = dot(_e950, _e950);
let _e1008 = (((((_e707 * ((_e702 * _e951) * (1f + ((0.28f * _e954) / (1f + (4f * dot(_e956, _e957))))))) * (1f + (_e714 * 0.24f))) + ((((vec3<f32>(0.27f, 0.305f, 0.36f) * (1f - (0.2f * _e969))) + (vec3<f32>(0.03f, 0.022f, 0.01f) * (1f - (2f * _e974)))) * (1f - (0.28f * _e943))) * (1f + (_e714 * 0.089999996f)))) + ((((_e707 * vec3<f32>(0.1f, 0.4f, 0.29f)) * _e941) * _e702) * (1.2f + _e990))) + ((((_e997 + vec3<f32>(0.3f, 0.3f, 0.3f)) * _e1000) * 0.26f) * exp((_e1003 * -45f))));
let _e1009 = baAny;
phi_6898_ = _e1008;
if (_e1009 > 0f) {
param_496 = _e996;
let _e1011 = baOwn_f((&param_496));
let _e1013 = baAny;
let _e1018 = given.uOwn[0i];
param_497 = _e1018;
let _e1019 = baUp_f((&param_497));
phi_6898_ = (_e1008 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.3f, 0.3f, 0.3f) + _e1011), vec3((((_e1013 * _e1000) * 0.75f) * exp((-(_e1003) * (9f + (20f * _e1019))))))));
}
let _e1029 = phi_6898_;
let _e1030 = (_e686 > 0f);
phi_6899_ = _e1029;
if _e1030 {
phi_6899_ = (_e1029 * _e939);
}
let _e1033 = phi_6899_;
let _e1038 = ((vec3<f32>(0.72f, 0.685f, 0.63f) * (1f + (0.025f * ((1.5f * _e709) - 0.9f)))) * _e1033);
phi_6900_ = _e1038;
if (_e689 < 0f) {
let _e1040 = baB;
param_498 = ((_e1040 * 2.6f) + vec2<f32>(3f, 3f));
let _e1043 = fbm_f((&param_498));
let _e1045 = baB[0u];
let _e1050 = ((_e1043 - 0.5f) - (0.13f * sin(((_e1045 * 2f) + 1f))));
param_499 = 0f;
param_500 = 0.012f;
param_501 = _e1050;
let _e1051 = baS_f((&param_499), (&param_500), (&param_501));
let _e1052 = baB;
param_502 = ((_e1052 * 3.4f) + vec2((0.6f * _e1043)));
let _e1057 = noise_f((&param_502));
let _e1062 = given.uKind[2i];
let _e1065 = baB;
param_503 = (_e1065 * vec2<f32>(26f, 60f));
let _e1067 = noise_f((&param_503));
param_504 = 0f;
param_505 = 0.05f;
param_506 = _e1050;
let _e1071 = baS_f((&param_504), (&param_505), (&param_506));
param_507 = 0f;
param_508 = -0.25f;
param_509 = _e1050;
let _e1075 = baS_f((&param_507), (&param_508), (&param_509));
param_510 = 0.02f;
param_511 = 0f;
param_512 = abs((_e1057 - 0.5f));
let _e1083 = baS_f((&param_510), (&param_511), (&param_512));
param_513 = 0.012f;
param_514 = 0f;
param_515 = abs((_e1050 + 0.006f));
let _e1092 = baS_f((&param_513), (&param_514), (&param_515));
phi_6900_ = mix(_e1038, (((_e1038 * mix(vec3((0.8f + (0.4f * _e1075))), (((mix(vec3<f32>(0.3f, 0.17f, 0.11f), (_e1062 * _e1062), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.6f + (0.7f * _e1067))) * (0.75f + (0.25f * _e1071))) * 1.5f), vec3(_e1051))) * (1f - ((0.45f * _e1083) * (1f - _e1051)))) + ((_e1033 * 0.12f) * _e1092)), vec3(-(_e689)));
}
let _e1099 = phi_6900_;
let _e1102 = given.uOwn[3i];
phi_6905_ = _e1099;
if (_e1102 > 0f) {
let _e1106 = given.uKind[1i];
phi_6905_ = mix(_e1099, (((_e1099 * _e1106) * _e1106) * 1.6f), vec3(_e1102));
}
let _e1113 = phi_6905_;
let _e1114 = (_e1102 < 0f);
phi_6906_ = _e1113;
if _e1114 {
phi_6906_ = (_e1113 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.05f, 0.062f, 0.1f) + vec3(((0.3f * clamp(_e702, 0f, 1f)) * _e951))), vec3(-(_e1102))));
}
let _e1125 = phi_6906_;
let _e1126 = (_e690 > 0f);
phi_6907_ = _e1125;
if _e1126 {
let _e1127 = baB;
param_516 = _e1127;
let _e1128 = baSky_f((&param_516));
phi_6907_ = mix(_e1125, _e1128, vec3(_e690));
}
let _e1132 = phi_6907_;
let _e1133 = baTd;
param_517 = (_e1133 - 0.0009f);
let _e1135 = baCov_f((&param_517));
let _e1136 = baPx;
let _e1142 = baRb;
let _e1143 = baRa;
let _e1144 = (_e1142 - _e1143);
rv = _e1144;
let _e1145 = (*p_14);
let _e1146 = baRa;
let _e1149 = rv[1u];
let _e1152 = rv[0u];
param_518 = _e1144;
let _e1155 = baLen_f((&param_518));
let _e1157 = ((dot((_e1145 - _e1146), vec2<f32>(-(_e1149), _e1152)) / _e1155) * 333.33334f);
let _e1158 = baRd;
param_519 = (_e1158 - 0.003f);
let _e1160 = baCov_f((&param_519));
param_520 = -0.8f;
param_521 = 0.9f;
param_522 = _e1157;
let _e1161 = baS_f((&param_520), (&param_521), (&param_522));
param_523 = 0.45f;
param_524 = 0f;
param_525 = abs((_e1157 - 0.45f));
let _e1167 = baS_f((&param_523), (&param_524), (&param_525));
let _e1173 = mix(mix(_e1132, vec3<f32>(0.16f, 0.13f, 0.1f), vec3((_e1135 * min(1f, (0.0018f / _e1136))))), ((vec3<f32>(0.1f, 0.085f, 0.07f) * (0.5f + (1.1f * _e1161))) + vec3(((0.2f * _e1167) * _e702))), vec3(_e1160));
phi_7054_ = _e1173;
if (_e937 >= 0i) {
let _e1176 = baC[_e937];
C_1 = _e1176;
let _e1178 = baF[_e937];
F_1 = _e1178;
let _e1180 = F_1[0u];
let _e1182 = select(1f, -1f, (_e1180 < 0f));
param_526 = _e937;
let _e1183 = q_4;
param_527 = _e1183;
param_528 = _e935;
let _e1184 = baStuff_f((&param_526), (&param_527), (&param_528));
param_529 = _e937;
let _e1185 = baSound_f((&param_529));
param_530 = _e1185;
let _e1186 = baOwn_f((&param_530));
let _e1187 = F_1[0u];
let _e1189 = F_1[1u];
let _e1192 = baBulge[0u];
let _e1195 = baBulge[1u];
let _e1198 = F_1[1u];
let _e1200 = F_1[0u];
let _e1204 = normalize((((vec3<f32>(_e1187, 0f, _e1189) * _e1192) + vec3<f32>(0f, _e1195, 0f)) + (vec3<f32>(-(_e1198), 0f, _e1200) * _e1182)));
n_1 = _e1204;
param_531 = _e1176.xyz;
let _e1206 = baFall_f((&param_531));
let _e1208 = baO;
let _e1210 = baMore;
param_532 = (((_e1206 + _e933) + _e1208) / vec2(_e1210));
param_533 = 0.08f;
let _e1213 = baWindow_f((&param_532), (&param_533));
param_534 = _e937;
let _e1216 = baSound_f((&param_534));
let _e1226 = C_1[3u];
let _e1228 = given.uEnergy;
let _e1235 = (mix(_e1184, ((_e1216 * _e1216) * (0.35f + dot(_e1184, vec3<f32>(0.8f, 0.8f, 0.8f)))), vec3((max(abs(_e693), _e686) * 0.9f))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.7f, 0.7f, 0.7f) + (_e1186 * 0.7f)), vec3(clamp((_e1226 * (0.16f + (0.36f * _e1228))), 0f, 1f))));
let _e1242 = n_1[1u];
let _e1247 = n_1[1u];
let _e1258 = baShine[1u];
let _e1264 = baShine[0u];
let _e1265 = (pow(max(dot(_e1204, normalize((vec3<f32>(0f, -0.1f, 1f) + _e667))), 0f), (_e1258 * (0.6f + (0.8f * _e698)))) * _e1264);
let _e1267 = (_e937 == 3i);
let _e1278 = ((_e1235 * (((((_e707 * 1.5f) * max(dot(_e1204, _e667), 0f)) * (0.15f + (0.85f * _e1213))) + (vec3<f32>(0.27f, 0.305f, 0.36f) * (0.9f + (0.5f * _e1242)))) + (vec3<f32>(0.12f, 0.105f, 0.085f) * max(-(_e1247), 0f)))) + (((mix(vec3<f32>(1f, 1f, 1f), (_e1235 * 2.2f), vec3(select(0.1f, 0.9f, _e1267))) * _e1265) * _e707) * ((0.25f + (0.75f * _e1213)) + (1.2f * _e954))));
phi_6975_ = _e1278;
if _e1267 {
let _e1280 = q_4[1u];
let _e1283 = q_4[0u];
let _e1286 = F_1[1u];
let _e1288 = (((_e1280 * 0.5f) + (_e1283 * 0.45f)) - (1.6f * _e1286));
param_535 = 0.42f;
param_536 = 0f;
param_537 = abs((_e1288 - 0.5f));
let _e1292 = baS_f((&param_535), (&param_536), (&param_537));
param_538 = 0.16f;
param_539 = 0.06f;
param_540 = abs((_e1288 + 0.19999999f));
let _e1296 = baS_f((&param_538), (&param_539), (&param_540));
let _e1301 = given.uPhrase;
phi_6975_ = ((_e1278 * 0.8f) + ((vec3<f32>(0.62f, 0.39f, 0.13f) * ((0.75f * _e1292) + (0.3f * _e1296))) * (0.75f + (0.3f * _e1301))));
}
let _e1307 = phi_6975_;
phi_6979_ = _e1307;
if (_e937 == 7i) {
param_541 = -0.3f;
param_542 = 0f;
param_543 = _e935;
let _e1312 = baS_f((&param_541), (&param_542), (&param_543));
phi_6979_ = ((mix(_e1307, ((_e1173 * vec3<f32>(0.55f, 0.95f, 0.8f)) + vec3<f32>(0f, 0.05f, 0.03f)), vec3<f32>(0.45f, 0.45f, 0.45f)) + (vec3<f32>(0.07f, 0.12f, 0.1f) * _e1312)) + ((_e1186 * _e990) * 0.2f));
}
let _e1319 = phi_6979_;
phi_6980_ = _e1319;
if (_e937 == 5i) {
phi_6980_ = (_e1319 + (((_e1186 * 0.5f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e1000));
}
let _e1326 = phi_6980_;
phi_6985_ = _e1326;
if _e1030 {
let _e1330 = C_1[3u];
param_544 = -0.14f;
param_545 = 0f;
param_546 = _e935;
let _e1342 = baS_f((&param_544), (&param_545), (&param_546));
phi_6985_ = mix(_e1326, ((((_e1173 * ((_e1186 * 0.85f) + vec3<f32>(0.12f, 0.12f, 0.12f))) + (_e1186 * ((0.05f + (0.25f * _e1330)) + (0.3f * _e1265)))) + ((_e707 * _e1265) * 0.8f)) + ((((_e1186 + vec3<f32>(0.2f, 0.2f, 0.2f)) * 0.3f) * _e1342) * (0.4f + _e1213))), vec3((_e686 * 0.85f)));
}
let _e1351 = phi_6985_;
let _e1352 = baAny;
let _e1356 = C_1[3u];
let _e1361 = (_e1351 * (1f + (_e1352 * ((_e1000 * exp((_e1003 * -9f))) + (0.8f * _e1356)))));
phi_6991_ = _e1361;
if _e1126 {
param_547 = -0.25f;
param_548 = 0f;
param_549 = _e935;
let _e1364 = baS_f((&param_547), (&param_548), (&param_549));
phi_6991_ = mix(_e1361, ((_e1361 * 0.45f) + ((_e1235 * vec3<f32>(0.5f, 0.26f, 0.13f)) * _e1364)), vec3(_e690));
}
let _e1370 = phi_6991_;
phi_6997_ = _e1370;
if _e1114 {
phi_6997_ = (_e1370 * (1f + (_e1102 * (0.72f - (0.5f * clamp(_e1213, 0f, 1f))))));
}
let _e1378 = phi_6997_;
let _e1379 = F_1[1u];
phi_7054_ = mix(_e1173, mix((_e1235 * (vec3<f32>(0.18900001f, 0.21350001f, 0.252f) + ((_e707 * select(0.15f, 0.9f, ((_e1379 * _e1182) < 0f))) * _e1213))), _e1378, vec3((_e931 / max(_e929, 0.0001f)))), vec3(_e929));
}
let _e1394 = phi_7054_;
return clamp(_e1394, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn render_f(p_15: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_550: f32;
var param_551: f32;
var param_552: f32;
var param_553: f32;
var param_554: f32;
var param_555: vec2<f32>;
var param_556: vec2<f32>;
var param_557: vec2<f32>;
var param_558: vec2<f32>;
var phi_7102_: vec2<f32>;
var phi_7103_: vec2<f32>;
var phi_7104_: vec3<f32>;
let _e572 = given.uVar;
let _e573 = (_e572 < 0.5f);
let _e575 = given.uLoop;
baLoop = sin((6.2831855f * _e575));
let _e580 = given.uRes[1u];
let _e584 = given.uRes[0u];
let _e587 = clamp(((1.4f * _e580) / _e584), 1f, select(1.45f, 2.6f, _e573));
let _e588 = (*p_15);
(*p_15) = (_e588 * _e587);
if !(_e573) {
let _e593 = (*p_15);
(*p_15) = (_e593 + (vec2<f32>(-0.29f, 0.5f) * (_e587 - 1f)));
}
baPx = (_e587 / _e580);
let _e596 = baLoop;
stSun = vec2<f32>((-0.42f + (0.1f * _e596)), -0.36f);
let _e602 = given.uOwn[0i];
let _e605 = given.uOwn[1i];
let _e608 = given.uOwn[2i];
let _e611 = given.uOwn[3i];
let _e612 = vec4<f32>(_e602, _e605, _e608, _e611);
let _e616 = given.uOwn[4i];
let _e621 = given.uOwn[5i];
baAny = min(((dot(_e612, _e612) + abs(_e616)) + abs(_e621)), 1f);
let _e625 = (*p_15);
baB = _e625;
baMore = 1f;
param_550 = -(_e602);
let _e627 = baUp_f((&param_550));
baFew = (1f - _e627);
baTm = 0f;
baO = vec2<f32>(0f, 0f);
baW = 9f;
let _e631 = given.uOwn[6i];
if (_e631 > 0f) {
let _e634 = (*p_15)[1u];
param_551 = 19f;
param_552 = 0.2f;
let _e637 = bW_f((&param_551), (&param_552));
let _e640 = (*p_15)[1u];
let _e643 = given.uTime;
let _e651 = (*p_15)[0u];
(*p_15)[0u] = (_e651 - ((_e631 * (0.5f - _e634)) * ((0.5f + (0.12f * _e637)) + (0.05f * sin(((_e640 * 5f) + (_e643 * 0.4f)))))));
}
if (_e631 < 0f) {
let _e655 = (*p_15)[1u];
let _e658 = given.uTime;
let _e663 = (*p_15)[1u];
let _e666 = (*p_15)[0u];
let _e675 = (*p_15)[0u];
(*p_15)[0u] = (_e675 - (_e631 * ((0.055f * sin(((_e655 * 6f) + (_e658 * 0.35f)))) + (0.025f * sin((((_e663 * 13f) + (_e666 * 2f)) - (_e658 * 0.5f)))))));
}
if (_e602 > 0f) {
baMore = (1f + (1.5f * _e602));
let _e680 = baMore;
let _e681 = (*p_15);
(*p_15) = (_e681 * _e680);
let _e683 = baMore;
let _e684 = baPx;
baPx = (_e684 * _e683);
let _e686 = (1f - _e602);
let _e688 = (_e686 * (_e686 * _e686));
param_553 = -(_e608);
let _e690 = baUp_f((&param_553));
baW = mix((select(1.6f, 1.75f, _e573) * (1f - (0.62f * _e690))), 9f, _e688);
let _e697 = mix(select(1.12f, 1.06f, _e573), 6f, _e688);
let _e699 = (*p_15)[1u];
let _e702 = floor(((_e699 / _e697) + 0.5f));
baO[1u] = (_e702 * _e697);
let _e705 = baW;
baO[0u] = (((_e705 * 0.5f) * (_e702 - (floor((_e702 / 2f)) * 2f))) * (1f - _e690));
let _e716 = (*p_15)[0u];
let _e717 = baO[0u];
let _e720 = baW;
let _e723 = floor(((((_e716 - _e717) - 0.05f) / _e720) + 0.5f));
let _e724 = baW;
let _e726 = baO[0u];
baO[0u] = (_e726 + (_e724 * _e723));
param_554 = ((_e723 * 3.7f) + _e702);
let _e730 = hash11_f((&param_554));
baTm = _e730;
let _e731 = baO;
let _e732 = (*p_15);
(*p_15) = (_e732 - _e731);
}
if _e573 {
let _e734 = baB;
phi_7102_ = (_e734 * mat2x2<f32>(vec2<f32>(4.21f, 4.6f), vec2<f32>(-2.3f, 8.42f)));
} else {
let _e737 = baB[0u];
let _e740 = given.uTravel;
let _e744 = baB[1u];
phi_7102_ = vec2<f32>(((_e737 * 1.3f) + (_e740 * 0.004f)), (_e744 * 7f));
}
let _e748 = phi_7102_;
param_555 = _e748;
let _e749 = noise_f((&param_555));
if _e573 {
phi_7103_ = (_e748 + vec2<f32>(-0.12f, 0.1f));
} else {
phi_7103_ = ((_e748 * vec2<f32>(2.9f, 3.1f)) + vec2<f32>(7f, 7f));
}
let _e754 = phi_7103_;
param_556 = _e754;
let _e755 = noise_f((&param_556));
baN = vec2<f32>(_e749, _e755);
if _e573 {
let _e757 = (*p_15);
param_557 = _e757;
let _e758 = baPlates_f((&param_557));
phi_7104_ = _e758;
} else {
let _e759 = (*p_15);
param_558 = _e759;
let _e760 = baStraw_f((&param_558));
phi_7104_ = _e760;
}
let _e762 = phi_7104_;
let _e763 = sqrt(_e762);
return (_e763 * (vec3<f32>(1.11f, 1.11f, 1.11f) - (_e763 * 0.11f)));
}
fn worldStand_f(p_16: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_559: f32;
var phi_7105_: f32;
let _e565 = given.uStand[0u];
param_559 = _e565;
let _e566 = rot_f((&param_559));
let _e567 = (*p_16);
(*p_16) = (_e566 * _e567);
let _e571 = given.uBend[0u];
if (_e571 > 1.5f) {
let _e573 = (6.2831855f / _e571);
let _e574 = (*p_16);
let _e575 = length(_e574);
if (_e575 > 0.00001f) {
let _e578 = (*p_16)[1u];
let _e580 = (*p_16)[0u];
phi_7105_ = atan2(_e578, _e580);
} else {
phi_7105_ = 0f;
}
let _e583 = phi_7105_;
let _e590 = abs(((_e583 - (floor((_e583 / _e573)) * _e573)) - (3.1415927f / _e571)));
(*p_16) = (vec2<f32>(cos(_e590), sin(_e590)) * _e575);
}
let _e597 = given.uBend[1u];
let _e599 = (*p_16);
let _e600 = (*p_16);
let _e605 = (*p_16);
(*p_16) = (_e605 * max(0.2f, (1f + ((0.55f * _e597) * dot(_e599, _e600)))));
let _e609 = given.uBend[2u];
let _e612 = (*p_16)[1u];
let _e615 = given.uTime;
let _e619 = (*p_16)[1u];
let _e627 = (*p_16)[0u];
let _e632 = (*p_16)[0u];
let _e641 = (*p_16);
(*p_16) = (_e641 + (vec2<f32>((sin(((_e612 * 9f) + (_e615 * 0.53f))) + (0.6f * sin(((_e619 * 21f) - (_e615 * 0.71f))))), (sin(((_e627 * 8f) - (_e615 * 0.47f))) + (0.6f * sin(((_e632 * 19f) + (_e615 * 0.67f)))))) * (0.02f * _e609)));
let _e643 = (*p_16);
let _e646 = given.uStand[3u];
let _e650 = given.uStand;
return ((_e643 / vec2(_e646)) + _e650.yz);
}
fn main_1() {
var param_560: vec2<f32>;
var param_561: vec2<f32>;
var param_562: vec3<f32>;
var param_563: vec2<f32>;
var param_564: vec3<f32>;
var param_565: f32;
var param_566: vec3<f32>;
var param_567: vec2<f32>;
var phi_6760_: vec2<f32>;
var phi_6761_: vec3<f32>;
let _e570 = gl_FragCoord_1[0u];
let _e573 = given.uRes[1u];
let _e575 = gl_FragCoord_1[1u];
let _e577 = gl_FragCoord_1;
let _e582 = vec4<f32>(_e570, (_e573 - _e575), _e577.z, _e577.w).xy;
let _e584 = given.uRes;
let _e588 = ((_e582 - (_e584 * 0.5f)) / vec2(_e573));
let _e590 = given.uSize;
let _e593 = (_e588 / vec2((0.5f + _e590)));
let _e595 = given.uWorld;
let _e596 = (_e595 > 0.5f);
phi_6760_ = _e593;
if _e596 {
param_560 = _e593;
let _e597 = worldStand_f((&param_560));
phi_6760_ = _e597;
}
let _e599 = phi_6760_;
param_561 = _e599;
let _e600 = render_f((&param_561));
let _e601 = max(_e600, vec3<f32>(0f, 0f, 0f));
phi_6761_ = _e601;
if _e596 {
param_562 = _e601;
param_563 = _e588;
let _e602 = worldColour_f((&param_562), (&param_563));
phi_6761_ = _e602;
}
let _e604 = phi_6761_;
param_564 = _e604;
let _e606 = given.uHue;
param_565 = _e606;
let _e607 = hueShift_f((&param_564), (&param_565));
param_566 = _e607;
let _e608 = grade_f((&param_566));
let _e610 = given.uTime;
param_567 = (_e582 + vec2((fract(_e610) * 91.7f)));
let _e615 = hash21_f((&param_567));
let _e620 = clamp((_e608 + vec3(((_e615 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e620.x, _e620.y, _e620.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
