const table_0: array<vec4<f32>, 15> = array<vec4<f32>, 15>(vec4<f32>(0f, -0.06f, 0.03f, 0.12f), vec4<f32>(0.03f, 0.12f, -0.06f, 0.24f), vec4<f32>(-0.06f, 0.24f, 0.06f, 0.36f), vec4<f32>(0.06f, 0.36f, 0.21f, 0.41f), vec4<f32>(0.21f, 0.41f, 0.35f, 0.52f), vec4<f32>(-0.06f, 0.24f, -0.17f, 0.35f), vec4<f32>(-0.17f, 0.35f, -0.19f, 0.5f), vec4<f32>(0.06f, 0.36f, 0f, 0.53f), vec4<f32>(0f, 0.53f, 0.09f, 0.67f), vec4<f32>(0.21f, 0.41f, 0.37f, 0.38f), vec4<f32>(0.37f, 0.38f, 0.5f, 0.42f), vec4<f32>(0.03f, 0.12f, 0.17f, 0.2f), vec4<f32>(0.13f, 0.39f, 0.15f, 0.55f), vec4<f32>(-0.1f, 0.28f, -0.27f, 0.31f), vec4<f32>(0f, 0.5f, -0.09f, 0.62f));
const table_1: array<vec4<f32>, 11> = array<vec4<f32>, 11>(vec4<f32>(-1f, -0.4f, 0.45f, 0.075f), vec4<f32>(-1f, 0.02f, 0.37f, 0.036f), vec4<f32>(-1f, -0.55f, 0.3f, 0.04f), vec4<f32>(1f, 0.4f, 0.47f, 0.05f), vec4<f32>(1f, 0.68f, 0.4f, 0.032f), vec4<f32>(1f, 0.6f, -0.3f, 0.032f), vec4<f32>(1f, 0.4f, -0.365f, 0.034f), vec4<f32>(1f, 0.54f, -0.44f, 0.05f), vec4<f32>(-1f, -0.83f, 0.1f, 0.036f), vec4<f32>(-1f, -0.6f, 0.035f, 0.036f), vec4<f32>(-1f, -0.3f, -0.45f, 0.04f));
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
var<private> lfPp: f32;
var<private> lfC: vec3<f32>;
var<private> lfK: f32;
var<private> lfT: f32;
var<private> lfPx: f32;
var<private> lfDry: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> lfSn: f32;
var<private> lfNt: f32;
var<private> lfB: vec2<f32>;
var<private> lfA: vec2<f32>;
var<private> lfHp: f32;
var<private> lfH: f32;
var<private> lfDet: f32;
var<private> lfCa: f32;
var<private> lfCb: f32;
var<private> lfSp: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e565 = (*p);
(*p) = fract((_e565 * vec2<f32>(105.354f, 406.228f)));
let _e568 = (*p);
let _e569 = (*p);
let _e572 = (*p);
(*p) = (_e572 + vec2(dot(_e568, (_e569 + vec2<f32>(47.04f, 47.04f)))));
let _e576 = (*p)[0u];
let _e578 = (*p)[1u];
return fract((_e576 * _e578));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e565 = (*c);
let _e573 = (*c)[2u];
let _e577 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e565.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e577)) * _e573);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e567 = (*c_1);
let _e572 = (*c_1);
let _e578 = (*c_1)[2u];
let _e580 = (*c_1)[1u];
let _e583 = mix(vec4<f32>(_e567.z, _e567.y, -1f, 0.6666667f), vec4<f32>(_e572.y, _e572.z, 0f, -0.33333334f), vec4(step(_e578, _e580)));
q = _e583;
let _e586 = (*c_1)[0u];
let _e591 = (*c_1)[0u];
let _e596 = q[0u];
let _e597 = (*c_1)[0u];
r = mix(vec4<f32>(_e583.x, _e583.y, _e583.w, _e586), vec4<f32>(_e591, _e583.y, _e583.z, _e583.x), vec4(step(_e596, _e597)));
let _e602 = r[0u];
let _e604 = r[3u];
let _e606 = r[1u];
let _e608 = (_e602 - min(_e604, _e606));
let _e610 = r[2u];
let _e611 = r[3u];
let _e612 = r[1u];
let _e619 = r[0u];
let _e622 = r[0u];
return vec3<f32>(abs((_e610 + ((_e611 - _e612) / ((6f * _e608) + 0.000001f)))), (_e608 / (_e619 + 0.000001f)), _e622);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6590_: bool;
let _e569 = given.uCalm;
let _e570 = (_e569 <= 0f);
phi_6590_ = _e570;
if _e570 {
let _e572 = given.uPull;
phi_6590_ = (_e572 <= 0f);
}
let _e575 = phi_6590_;
if _e575 {
let _e576 = (*c_2);
return _e576;
}
let _e577 = (*c_2);
param = _e577;
let _e578 = gradeToHsv_f((&param));
h = _e578;
let _e580 = given.uArcMid;
let _e582 = given.uArcWide;
let _e584 = h[0u];
let _e592 = h[1u];
let _e595 = h[2u];
param_1 = vec3<f32>(fract((_e580 + (_e582 * sin((6.2831855f * (_e584 - 0.32f)))))), (_e592 * 0.9f), _e595);
let _e597 = gradeToRgb_f((&param_1));
let _e598 = (*c_2);
let _e600 = given.uPull;
(*c_2) = mix(_e598, _e597, vec3(_e600));
let _e603 = (*c_2);
let _e605 = (*c_2);
(*c_2) = mix(_e605, vec3(dot(_e603, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e569));
let _e609 = min(_e569, 0.5f);
let _e610 = (*c_2);
return ((_e610 * (1f - (0.2f * _e609))) + vec3((0.024f * _e609)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e566 = (*turn);
let _e567 = (_e566 * 6.2831855f);
let _e568 = cos(_e567);
let _e569 = (*c_3);
let _e571 = (*c_3);
let _e576 = (*c_3);
return (((_e569 * _e568) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e571) * sin(_e567))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e576)) * (1f - _e568)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e565 = (*c_4);
return dot(_e565, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6806_: f32;
var phi_6807_: vec3<f32>;
var phi_6808_: f32;
let _e569 = (*c_5);
let _e573 = given.uTouch[0u];
(*c_5) = (min(_e569, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e573)));
let _e577 = (*c_5);
let _e580 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e577, vec3((1f + (select(1.1f, 0.7f, (_e580 < 0f)) * _e580)))), vec3<f32>(0f, 0f, 0f));
let _e588 = (*c_5);
param_2 = _e588;
let _e589 = worldLight_f((&param_2));
let _e592 = given.uTouch[3u];
phi_6806_ = _e589;
if (_e592 > 0f) {
let _e594 = (*c_5);
(*c_5) = max((_e594 + vec3((_e592 * (1f - (2f * min(_e589, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e602 = (*c_5);
param_3 = _e602;
let _e603 = worldLight_f((&param_3));
phi_6806_ = _e603;
}
let _e605 = phi_6806_;
let _e607 = given.uToned;
if (_e607 > 0f) {
let _e609 = clamp(_e605, 0f, 1f);
if (_e609 < 0.5f) {
let _e613 = given.uTones[0i];
let _e616 = given.uTones[1i];
phi_6807_ = mix(_e613, _e616, vec3(smoothstep(0f, 0.5f, _e609)));
} else {
let _e622 = given.uTones[1i];
let _e625 = given.uTones[2i];
phi_6807_ = mix(_e622, _e625, vec3(smoothstep(0.5f, 1f, _e609)));
}
let _e630 = phi_6807_;
let _e631 = (*c_5);
(*c_5) = mix(_e631, _e630, vec3(_e607));
}
let _e634 = (*c_5);
param_4 = _e634;
let _e635 = worldLight_f((&param_4));
let _e637 = (*c_5);
let _e640 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e635), _e637, vec3((1f + (select(1.2f, 1f, (_e640 < 0f)) * _e640)))), vec3<f32>(0f, 0f, 0f));
let _e650 = given.uMist[3u];
if (_e650 > 0f) {
let _e653 = (*p_1)[1u];
let _e655 = clamp((0.5f + _e653), 0f, 1f);
let _e657 = given.uMistFrom;
if (_e657 < 0f) {
phi_6808_ = mix(1f, (1f - _e655), -(_e657));
} else {
phi_6808_ = mix(1f, _e655, _e657);
}
let _e664 = phi_6808_;
let _e665 = (*c_5);
let _e667 = given.uMist;
(*c_5) = mix(_e665, _e667.xyz, vec3(clamp((_e650 * mix(1f, (1.4f * _e664), abs(_e657))), 0f, 1f)));
}
let _e676 = (*c_5);
let _e678 = given.uEdge;
let _e679 = (*p_1);
return (_e676 * (1f - (_e678 * smoothstep(0.3f, 1.05f, length((_e679 * vec2<f32>(0.8f, 1.1f)))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_420_: bool;
var phi_427_: bool;
var phi_434_: bool;
let _e566 = (*uv)[0u];
let _e567 = (_e566 < 0f);
phi_420_ = _e567;
if !(_e567) {
let _e569 = (*uv)[0u];
phi_420_ = (_e569 > 1f);
}
let _e572 = phi_420_;
phi_427_ = _e572;
if !(_e572) {
let _e575 = (*uv)[1u];
phi_427_ = (_e575 < 0f);
}
let _e578 = phi_427_;
phi_434_ = _e578;
if !(_e578) {
let _e581 = (*uv)[1u];
phi_434_ = (_e581 > 1f);
}
let _e584 = phi_434_;
if _e584 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e585 = (*uv);
let _e586 = textureSample(uMapT, uMapS, _e585);
return _e586;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e567 = (*p_2);
param_5 = _e567;
let _e568 = hash21_f((&param_5));
let _e569 = (*p_2);
param_6 = ((_e569 + vec2(_e568)) + vec2<f32>(17.3f, 17.3f));
let _e573 = hash21_f((&param_6));
return vec2<f32>(_e568, _e573);
}
fn lfInk_f(a: ptr<function, f32>) {
let _e565 = lfDry;
let _e566 = (*a);
(*a) = (_e566 * _e565);
let _e568 = lfC;
let _e569 = (*a);
lfC = mix(_e568, vec3<f32>(0.13f, 0.1f, 0.085f), vec3((0.85f * _e569)));
let _e573 = lfK;
let _e574 = (*a);
lfK = max(_e573, _e574);
return;
}
fn lfIn_f(d: ptr<function, f32>) -> f32 {
let _e565 = (*d);
let _e566 = lfPp;
return clamp((0.5f - (_e565 * _e566)), 0f, 1f);
}
fn lfLine_f(d_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_7: f32;
let _e567 = (*d_1);
let _e569 = (*w);
let _e570 = lfPx;
param_7 = (abs(_e567) - max(_e569, (0.5f * _e570)));
let _e574 = lfIn_f((&param_7));
let _e575 = (*w);
let _e577 = lfPp;
return (_e574 * min(1f, ((2f * _e575) * _e577)));
}
fn lfPut_f(c_6: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) {
let _e566 = lfC;
let _e567 = (*c_6);
let _e568 = (*a_1);
lfC = mix(_e566, _e567, vec3(_e568));
let _e571 = (*a_1);
let _e573 = lfK;
lfK = (_e573 * (1f - _e571));
let _e575 = (*a_1);
let _e577 = lfT;
lfT = (_e577 * (1f - _e575));
return;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e565 = (*n);
return fract((sin((_e565 * 127.1f)) * 43758.547f));
}
fn lfPig_f(k: ptr<function, i32>) -> vec3<f32> {
let _e565 = (*k);
let _e568 = given.uKind[_e565];
let _e571 = mix(vec3(dot(_e568, vec3<f32>(0.33f, 0.33f, 0.33f))), _e568, vec3<f32>(0.8f, 0.8f, 0.8f));
return ((((_e571 * _e571) * 0.5f) + (_e571 * 0.4f)) + vec3<f32>(0.05f, 0.05f, 0.05f));
}
fn lfLeaves_f(p_3: ptr<function, vec2<f32>>, g: ptr<function, f32>, here: ptr<function, f32>) {
var q_1: vec2<f32>;
var h_1: vec2<f32>;
var param_8: vec2<f32>;
var param_9: i32;
var param_10: f32;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var phi_6775_: i32;
phi_6775_ = 0i;
loop {
let _e577 = phi_6775_;
if (_e577 < 2i) {
let _e579 = (*p_3);
let _e580 = (*g);
let _e583 = f32(_e577);
let _e585 = ((_e579 / vec2(_e580)) + (vec2<f32>(0.5f, 0.37f) * _e583));
q_1 = _e585;
let _e586 = floor(_e585);
param_8 = ((_e586 + vec2<f32>(41f, 41f)) + vec2((9f * _e583)));
let _e591 = hash22_f((&param_8));
h_1 = _e591;
let _e593 = h_1[0u];
let _e594 = (*here);
if (_e593 > _e594) {
continue;
}
let _e600 = q_1;
let _e601 = (_e600 - ((_e586 + vec2<f32>(0.5f, 0.5f)) + ((_e591 - vec2<f32>(0.5f, 0.5f)) * 0.4f)));
q_1 = _e601;
let _e604 = q_1[1u];
let _e606 = q_1[0u];
let _e610 = h_1[1u];
let _e613 = h_1[1u];
let _e624 = (length(_e601) - ((0.2f + (0.16f * fract((_e613 * 9f)))) * (0.62f + (0.38f * abs(cos((2.5f * (atan2(_e604, (_e606 + 0.00001f)) + (6.3f * _e610)))))))));
let _e625 = h_1[1u];
let _e628 = h_1[1u];
let _e634 = h_1[1u];
param_9 = i32((fract((_e634 * 31f)) * 4.9f));
let _e639 = lfPig_f((&param_9));
let _e641 = (*g);
param_10 = (_e624 * _e641);
let _e643 = lfIn_f((&param_10));
let _e644 = h_1[0u];
param_11 = (mix(mix(vec3<f32>(0.84f, 0.2f, 0.11f), vec3<f32>(0.96f, 0.64f, 0.2f), vec3((fract((_e625 * 17f)) * fract((_e628 * 17f))))), _e639, vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.8f + (0.4f * fract((_e644 * 23f)))));
param_12 = _e643;
lfPut_f((&param_11), (&param_12));
let _e650 = lfK;
let _e651 = (*g);
param_13 = (_e624 * _e651);
param_14 = 0.0008f;
let _e653 = lfLine_f((&param_13), (&param_14));
lfK = max(_e650, (0.3f * _e653));
let _e656 = lfT;
lfT = max(_e656, _e643);
continue;
} else {
break;
}
continuing {
phi_6775_ = (_e577 + 1i);
}
}
return;
}
fn lfS_f(a_2: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e567 = (*x);
let _e568 = (*a_2);
let _e570 = (*b);
let _e571 = (*a_2);
(*x) = clamp(((_e567 - _e568) / (_e570 - _e571)), 0f, 1f);
let _e575 = (*x);
let _e576 = (*x);
let _e578 = (*x);
return ((_e575 * _e576) * (3f - (2f * _e578)));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
let _e570 = (*p_4);
let _e571 = floor(_e570);
let _e572 = (*p_4);
let _e573 = fract(_e572);
f = ((_e573 * _e573) * (vec2<f32>(3f, 3f) - (_e573 * 2f)));
param_15 = _e571;
let _e578 = hash21_f((&param_15));
param_16 = (_e571 + vec2<f32>(1f, 0f));
let _e580 = hash21_f((&param_16));
let _e582 = f[0u];
param_17 = (_e571 + vec2<f32>(0f, 1f));
let _e585 = hash21_f((&param_17));
param_18 = (_e571 + vec2<f32>(1f, 1f));
let _e587 = hash21_f((&param_18));
let _e588 = f[0u];
let _e591 = f[1u];
return mix(mix(_e578, _e580, _e582), mix(_e585, _e587, _e588), _e591);
}
fn lfPlum_f(q_2: ptr<function, vec2<f32>>) {
var g_1: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: vec3<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var g_2: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: f32;
var phi_6784_: f32;
var phi_6781_: f32;
var phi_6780_: i32;
var phi_6793_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var phi_6786_: i32;
var local_7: f32;
var local_8: f32;
let _e603 = lfC;
let _e604 = lfK;
let _e606 = (*q_2)[1u];
let _e609 = (*q_2)[0u];
let _e613 = ((_e606 + 0.042f) - (0.02f * cos((_e609 * 16f))));
let _e614 = (*q_2)[1u];
let _e618 = (*q_2)[0u];
let _e623 = (*q_2);
(*q_2) = (_e623 + (vec2<f32>(sin(((_e614 * 31f) + 1f)), sin((_e618 * 27f))) * 0.014f));
phi_6784_ = 1f;
phi_6781_ = 1f;
phi_6780_ = 0i;
loop {
let _e626 = phi_6784_;
let _e628 = phi_6781_;
let _e630 = phi_6780_;
local = _e628;
local_1 = _e628;
local_2 = _e628;
local_3 = _e626;
local_4 = _e628;
local_5 = _e628;
local_6 = _e628;
if (_e630 < 15i) {
let _e633 = table_0[_e630];
let _e635 = _e633.xy;
let _e636 = (_e633.zw - _e635);
let _e637 = (*q_2);
let _e638 = (_e637 - _e635);
g_1 = _e638;
let _e643 = clamp((dot(_e638, _e636) / dot(_e636, _e636)), 0f, 1f);
if (_e630 < 5i) {
phi_6793_ = (0.04f - (0.0078f * (f32(_e630) + _e643)));
} else {
phi_6793_ = (select(0.0095f, 0.006f, (((_e630 == 6i) || (_e630 == 8i)) || (_e630 == 10i))) * (1f - (0.55f * _e643)));
}
let _e658 = phi_6793_;
let _e660 = g_1;
let _e661 = (_e660 - (_e636 * _e643));
g_1 = _e661;
let _e662 = length(_e661);
let _e663 = (_e662 - _e658);
let _e666 = g_1[1u];
let _e674 = g_1[1u];
local_7 = min(_e626, ((_e663 - (0.0042f * clamp((((1.3f * _e666) / max(_e658, _e662)) - 0.2f), 0f, 1f))) + (0.004f * clamp((0.5f - (_e674 / _e658)), 0f, 1f))));
local_8 = min(_e628, _e663);
continue;
} else {
break;
}
continuing {
let _e824 = local_7;
phi_6784_ = _e824;
let _e827 = local_8;
phi_6781_ = _e827;
phi_6780_ = (_e630 + 1i);
}
}
let _e683 = local;
if (_e683 < 0.003f) {
let _e685 = (*q_2);
param_19 = (_e685 * vec2<f32>(70f, 38f));
let _e687 = noise_f((&param_19));
param_20 = 0.4f;
param_21 = 0.9f;
param_22 = _e687;
let _e688 = lfS_f((&param_20), (&param_21), (&param_22));
let _e692 = local_1;
param_23 = _e692;
let _e693 = lfIn_f((&param_23));
param_24 = mix(vec3<f32>(0.17f, 0.13f, 0.12f), vec3<f32>(0.4f, 0.33f, 0.27f), vec3(_e688));
param_25 = _e693;
lfPut_f((&param_24), (&param_25));
}
let _e695 = local_2;
param_26 = _e695;
param_27 = 0.0011f;
let _e696 = lfLine_f((&param_26), (&param_27));
param_28 = _e696;
lfInk_f((&param_28));
let _e697 = lfSn;
let _e699 = local_3;
param_29 = _e699;
let _e700 = lfIn_f((&param_29));
let _e703 = local_4;
param_30 = (_e703 + 0.0035f);
let _e705 = lfIn_f((&param_30));
param_31 = vec3<f32>(0.9f, 0.91f, 0.92f);
param_32 = ((_e697 * _e700) * (1f - _e705));
lfPut_f((&param_31), (&param_32));
let _e710 = given.uOwn[6i];
if (_e710 < 0f) {
let _e715 = (*q_2);
param_33 = (_e715 * 9f);
let _e717 = noise_f((&param_33));
let _e720 = local_5;
param_34 = 0.16f;
param_35 = 0.02f;
param_36 = (_e720 + (0.08f * _e717));
let _e722 = lfS_f((&param_34), (&param_35), (&param_36));
let _e724 = (*q_2)[1u];
let _e727 = (*q_2);
param_37 = _e727;
param_38 = 0.026f;
param_39 = (((max(-(_e710), 0f) * 0.95f) * _e722) * step(0.2f, _e724));
lfLeaves_f((&param_37), (&param_38), (&param_39));
}
let _e730 = local_6;
if ((_e710 > -1f) && (_e730 < 0.035f)) {
phi_6786_ = 0i;
loop {
let _e734 = phi_6786_;
if (_e734 < 16i) {
let _e736 = f32(_e734);
param_40 = (_e736 + 0.7f);
let _e738 = hash11_f((&param_40));
let _e742 = given.uKeys;
let _e745 = lfSp;
let _e749 = given.uPhrase;
let _e752 = ((0.009f + (0.006f * _e738)) * (((0.75f + (0.35f * _e742)) + (0.5f * _e745)) + (0.2f * _e749)));
let _e753 = (_e736 + 0.5f);
let _e761 = table_0[(4i + i32((_e753 - (floor((_e753 / 11f)) * 11f))))];
let _e762 = (*q_2);
let _e779 = ((_e762 - mix(_e761.xy, _e761.zw, vec2((0.25f + (0.75f * fract((_e738 * 7.3f))))))) - ((vec2<f32>(fract((_e738 * 13f)), fract((_e738 * 29f))) - vec2<f32>(0.5f, 0.5f)) * 0.026f));
g_2 = _e779;
let _e780 = length(_e779);
if (_e780 > 0.024f) {
continue;
}
let _e783 = g_2[1u];
let _e785 = g_2[0u];
let _e795 = (_e780 - (_e752 * (0.84f + (0.18f * cos(((5f * atan2(_e783, (_e785 + 0.00001f))) + (6f * _e738)))))));
param_41 = 0f;
param_42 = _e752;
param_43 = _e780;
let _e798 = lfS_f((&param_41), (&param_42), (&param_43));
param_44 = _e795;
let _e802 = lfIn_f((&param_44));
param_45 = mix(vec3<f32>(0.78f, 0.25f, 0.3f), vec3<f32>(0.95f, 0.8f, 0.79f), vec3(((0.3f + (0.5f * _e738)) * _e798)));
param_46 = _e802;
lfPut_f((&param_45), (&param_46));
param_47 = (_e780 - 0.0022f);
let _e804 = lfIn_f((&param_47));
param_48 = vec3<f32>(0.88f, 0.7f, 0.34f);
param_49 = _e804;
lfPut_f((&param_48), (&param_49));
let _e805 = lfT;
param_50 = _e795;
let _e806 = lfIn_f((&param_50));
lfT = max(_e805, _e806);
continue;
} else {
break;
}
continuing {
phi_6786_ = (_e734 + 1i);
}
}
}
if (_e613 < 0.01f) {
let _e810 = (*q_2);
param_51 = (_e810 * 40f);
let _e812 = noise_f((&param_51));
param_52 = (_e613 + (0.012f * (_e812 - 0.5f)));
let _e816 = lfIn_f((&param_52));
let _e817 = lfC;
lfC = mix(_e817, _e603, vec3(_e816));
let _e820 = lfK;
lfK = mix(_e820, _e604, _e816);
}
return;
}
fn lfLamp_f(c_7: ptr<function, vec3<f32>>, l: ptr<function, f32>) -> vec3<f32> {
let _e566 = (*c_7);
let _e567 = lfNt;
let _e570 = (*l);
return (_e566 * mix(mix(vec3<f32>(0.67f, 0.64f, 0.66f), vec3<f32>(0.3f, 0.34f, 0.5f), vec3(_e567)), vec3<f32>(1.17f, 1.04f, 0.83f), vec3(_e570)));
}
fn lfSlope_f(p_5: ptr<function, vec2<f32>>, o: ptr<function, vec2<f32>>, v: ptr<function, vec2<f32>>, lo: ptr<function, f32>, hi: ptr<function, f32>, dim: ptr<function, f32>) {
var q_3: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
let _e601 = lfA[0u];
let _e603 = (*v)[1u];
let _e606 = lfA[1u];
let _e608 = (*v)[0u];
let _e610 = ((_e601 * _e603) - (_e606 * _e608));
let _e611 = abs(_e610);
if (_e611 < 0.0001f) {
return;
}
let _e613 = (*p_5);
let _e614 = (*o);
q_3 = (_e613 - _e614);
let _e617 = q_3[0u];
let _e618 = (*v)[1u];
let _e621 = q_3[1u];
let _e622 = (*v)[0u];
let _e625 = (((_e617 * _e618) - (_e621 * _e622)) / _e610);
let _e626 = lfA[0u];
let _e627 = q_3[1u];
let _e629 = lfA[1u];
let _e630 = q_3[0u];
let _e633 = (((_e626 * _e627) - (_e629 * _e630)) / _e610);
let _e634 = (*v);
let _e636 = (_e611 / length(_e634));
let _e637 = (*lo);
let _e639 = (*hi);
let _e643 = -(_e633);
let _e647 = max((max((_e637 - _e625), (_e625 - _e639)) * _e636), (max(_e643, (_e633 - 1f)) * _e611));
param_53 = _e647;
let _e648 = lfIn_f((&param_53));
let _e649 = (*lo);
let _e651 = (*hi);
param_54 = 0.05f;
param_55 = 0f;
param_56 = max((max((_e649 - _e625), (_e625 - _e651)) * _e636), (max(_e643, (_e633 - 1.12f)) * _e611));
let _e659 = lfS_f((&param_54), (&param_55), (&param_56));
let _e664 = lfC;
lfC = (_e664 * (1f - ((0.4f * _e659) * (1f - _e648))));
if (_e648 <= 0f) {
return;
}
let _e668 = fract((_e633 * 9f));
param_57 = vec2<f32>((_e625 * 150f), (_e633 * 30f));
let _e672 = noise_f((&param_57));
let _e676 = (*o);
param_58 = (vec2<f32>((_e625 * 3f), (_e633 * 4f)) + _e676);
let _e678 = noise_f((&param_58));
let _e687 = (*dim);
param_59 = 0.5f;
param_60 = 0.8f;
param_61 = _e678;
let _e689 = lfS_f((&param_59), (&param_60), (&param_61));
let _e695 = given.uOwn[6i];
param_62 = 0.4f;
param_63 = 0.8f;
param_64 = _e678;
let _e699 = lfS_f((&param_62), (&param_63), (&param_64));
let _e703 = (*dim);
let _e711 = lfSn;
param_65 = 0.05f;
param_66 = 0f;
param_67 = ((abs((_e633 - 0.5f)) - 0.46f) + (0.06f * _e672));
let _e717 = lfS_f((&param_65), (&param_66), (&param_67));
let _e720 = mix(mix(mix(((mix(vec3<f32>(0.36f, 0.27f, 0.2f), vec3<f32>(0.5f, 0.42f, 0.32f), vec3(((0.6f * _e672) + (0.4f * _e678)))) * (0.8f + (0.25f * _e668))) * _e687), vec3<f32>(0.35f, 0.4f, 0.25f), vec3((0.5f * _e689))), vec3<f32>(0.66f, 0.32f, 0.17f), vec3(((0.5f * max(-(_e695), 0f)) * _e699))), mix(vec3<f32>(0.7f, 0.74f, 0.82f), vec3<f32>(0.88f, 0.9f, 0.95f), vec3((((_e703 * 0.7f) + (0.22f * _e678)) + (0.08f * _e672)))), vec3((_e711 * _e717)));
let _e722 = given.uPad;
param_68 = _e720;
param_69 = (0.62f + (0.2f * _e722));
let _e725 = lfLamp_f((&param_68), (&param_69));
let _e726 = lfNt;
let _e730 = lfSn;
param_70 = mix(_e725, (_e720 * (1f - (0.12f * _e726))), vec3(_e730));
param_71 = _e648;
lfPut_f((&param_70), (&param_71));
param_72 = (((_e668 - 0.5f) * _e611) * 0.11111111f);
param_73 = 0.0008f;
let _e737 = lfLine_f((&param_72), (&param_73));
let _e739 = lfSn;
param_74 = (((0.55f * _e648) * _e737) * (1f - (0.8f * _e739)));
lfInk_f((&param_74));
param_75 = (((1f - _e633) * _e611) - 0.006f);
let _e746 = lfIn_f((&param_75));
param_76 = ((_e633 * _e611) - 0.007f);
let _e749 = lfIn_f((&param_76));
param_77 = vec3<f32>(0.224f, 0.144f, 0.128f);
param_78 = (_e648 * max(_e746, _e749));
lfPut_f((&param_77), (&param_78));
param_79 = _e647;
param_80 = 0.0013f;
let _e752 = lfLine_f((&param_79), (&param_80));
param_81 = _e752;
lfInk_f((&param_81));
return;
}
fn lfRoof_f(p_6: ptr<function, vec2<f32>>, b0_: ptr<function, f32>, b1_: ptr<function, f32>, lo_1: ptr<function, f32>, hi_1: ptr<function, f32>) {
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
let _e581 = lfH;
let _e582 = vec2<f32>(0f, _e581);
let _e583 = (*b0_);
let _e584 = (*b1_);
let _e586 = lfB;
let _e589 = lfDet;
let _e592 = (((_e586 * mix(_e583, _e584, 0.45f)) + _e582) + vec2<f32>(0f, (0.13f * _e589)));
let _e593 = (*b0_);
let _e594 = lfB;
let _e598 = (*p_6);
param_82 = _e598;
param_83 = _e592;
param_84 = (((_e594 * _e593) + _e582) - _e592);
let _e599 = (*lo_1);
param_85 = _e599;
let _e600 = (*hi_1);
param_86 = _e600;
param_87 = 0.8f;
lfSlope_f((&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
let _e601 = (*b1_);
let _e602 = lfB;
let _e606 = (*p_6);
param_88 = _e606;
param_89 = _e592;
param_90 = (((_e602 * _e601) + _e582) - _e592);
let _e607 = (*lo_1);
param_91 = _e607;
let _e608 = (*hi_1);
param_92 = _e608;
param_93 = 1.08f;
lfSlope_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
return;
}
fn lfDraw_f(c_8: ptr<function, vec3<f32>>, d_2: ptr<function, f32>, al: ptr<function, f32>) {
var param_94: f32;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
let _e573 = (*al);
let _e574 = (*d_2);
param_94 = _e574;
let _e575 = lfIn_f((&param_94));
let _e577 = (*c_8);
param_95 = _e577;
param_96 = (_e573 * _e575);
lfPut_f((&param_95), (&param_96));
let _e578 = (*al);
let _e579 = (*d_2);
param_97 = _e579;
param_98 = 0.0011f;
let _e580 = lfLine_f((&param_97), (&param_98));
param_99 = (_e578 * _e580);
lfInk_f((&param_99));
return;
}
fn lfBox_f(q_4: ptr<function, vec2<f32>>, lo_2: ptr<function, vec2<f32>>, hi_2: ptr<function, vec2<f32>>) -> f32 {
var d_3: vec2<f32>;
let _e568 = (*lo_2);
let _e569 = (*q_4);
let _e571 = (*q_4);
let _e572 = (*hi_2);
d_3 = max((_e568 - _e569), (_e571 - _e572));
let _e576 = d_3[0u];
let _e578 = d_3[1u];
return max(_e576, _e578);
}
fn smin_f(a_3: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e567 = (*b_1);
let _e568 = (*a_3);
let _e571 = (*k_1);
let _e574 = clamp((0.5f + ((0.5f * (_e567 - _e568)) / _e571)), 0f, 1f);
let _e575 = (*b_1);
let _e576 = (*a_3);
let _e578 = (*k_1);
return (mix(_e575, _e576, _e574) - ((_e578 * _e574) * (1f - _e574)));
}
fn lfHem_f(ab: ptr<function, vec2<f32>>) {
var q_5: vec2<f32>;
var sig: array<f32, 5>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: i32;
var param_105: i32;
var m: vec4<f32>;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: f32;
var param_115: vec3<f32>;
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
var phi_6762_: i32;
var phi_6763_: vec3<f32>;
var phi_6765_: f32;
let _e595 = (*ab)[0u];
let _e598 = (*ab)[1u];
let _e600 = vec2<f32>((_e595 - 0.09f), (_e598 + 0.15f));
q_5 = _e600;
let _e601 = length(_e600);
let _e603 = q_5[0u];
let _e605 = q_5[1u];
let _e606 = atan2(_e603, _e605);
let _e608 = given.uDrone;
let _e610 = given.uPad;
let _e612 = given.uTexture;
let _e614 = given.uPhrase;
let _e616 = given.uHits;
sig = array<f32, 5>(_e608, _e610, _e612, _e614, (0.7f * _e616));
phi_6762_ = 0i;
loop {
let _e620 = phi_6762_;
if (_e620 < 5i) {
let _e622 = f32(_e620);
let _e624 = sig[_e620];
let _e625 = clamp(_e624, 0f, 1f);
let _e629 = ((0.7f - (0.055f * _e622)) + (0.07f * _e625));
let _e636 = sin((((_e606 * (9f + (0.5f * _e622))) + (0.8f * _e622)) + 0.4f));
let _e637 = abs(_e636);
let _e643 = given.uTime;
let _e658 = (((((0.3f - (0.021f * _e622)) + (0.024f * _e625)) + (0.003f * sin(((_e643 * 0.23f) + (_e622 * 1.3f))))) * (((0.965f + (0.05f * _e637)) - ((0.14f * _e606) * _e606)) + (0.07f * _e606))) - _e601);
param_100 = _e658;
param_101 = (((_e629 + (0.012f * sin(((_e601 * 44f) + _e622)))) - abs(_e606)) * _e601);
param_102 = 0.018f;
let _e667 = smin_f((&param_100), (&param_101), (&param_102));
let _e669 = lfDet;
let _e670 = (-(_e667) * _e669);
param_103 = _e670;
let _e671 = lfIn_f((&param_103));
if (_e671 <= 0f) {
continue;
}
if ((_e620 & 1i) == 0i) {
param_104 = _e620;
let _e675 = lfPig_f((&param_104));
phi_6763_ = (_e675 * select(0.72f, 1f, (_e620 == 4i)));
} else {
param_105 = _e620;
let _e679 = lfPig_f((&param_105));
phi_6763_ = mix(_e679, vec3<f32>(0.9f, 0.85f, 0.74f), vec3<f32>(0.42f, 0.42f, 0.42f));
}
let _e682 = phi_6763_;
param_106 = vec2<f32>((0.5f + ((0.48f * _e606) / _e629)), ((0.12f + (0.17f * _e622)) + (0.5f * _e658)));
let _e691 = piece_f((&param_106));
m = _e691;
let _e692 = (_e606 * 17f);
let _e694 = floor(_e692);
let _e703 = m[3u];
let _e705 = clamp((1.6f * _e703), 0f, 1f);
let _e706 = (0.22f * _e705);
param_107 = (0.18f + _e706);
param_108 = (0.1f + _e706);
param_109 = length(((fract(vec2<f32>(_e692, ((_e601 * 52f) + (0.5f * (_e694 - (floor((_e694 / 2f)) * 2f)))))) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 0.8f)));
let _e713 = lfS_f((&param_107), (&param_108), (&param_109));
let _e716 = m[3u];
if (_e620 == 4i) {
phi_6765_ = 0.6f;
} else {
phi_6765_ = (0.75f * _e705);
}
let _e726 = phi_6765_;
param_110 = (mix(_e682, mix(vec3<f32>(0.93f, 0.85f, 0.68f), (vec3<f32>(0.3f, 0.3f, 0.3f) + ((_e691.xyz * 0.65f) / vec3(max(_e716, 0.02f)))), vec3(_e705)), vec3((_e713 * _e726))) * (0.74f + (0.3f * _e637)));
param_111 = 0.85f;
let _e733 = lfLamp_f((&param_110), (&param_111));
param_112 = _e733;
param_113 = _e671;
lfPut_f((&param_112), (&param_113));
param_114 = (-0.0038f - _e670);
let _e737 = lfIn_f((&param_114));
param_115 = vec3<f32>(0.95f, 0.88f, 0.75f);
param_116 = ((0.85f * _e671) * _e737);
lfPut_f((&param_115), (&param_116));
let _e739 = lfT;
lfT = max(_e739, _e671);
param_117 = _e670;
param_118 = 0.0012f;
let _e741 = lfLine_f((&param_117), (&param_118));
param_119 = _e741;
lfInk_f((&param_119));
param_120 = ((_e636 * _e601) * 0.11111111f);
param_121 = 0.0007f;
let _e745 = lfLine_f((&param_120), (&param_121));
param_122 = 0.14f;
param_123 = 0.26f;
param_124 = _e601;
let _e747 = lfS_f((&param_122), (&param_123), (&param_124));
param_125 = (((0.5f * _e671) * _e745) * _e747);
lfInk_f((&param_125));
continue;
} else {
break;
}
continuing {
phi_6762_ = (_e620 + 1i);
}
}
return;
}
fn lfBeam_f(y: ptr<function, f32>, u: ptr<function, f32>, al_1: ptr<function, f32>) {
var param_126: vec3<f32>;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: f32;
let _e575 = (*y);
let _e576 = lfH;
if (abs((_e575 - _e576)) > 0.03f) {
return;
}
let _e580 = (*y);
let _e581 = lfH;
let _e584 = (*u);
let _e585 = (((_e580 - _e581) + 0.007f) * _e584);
param_126 = vec3<f32>(0.6f, 0.42f, 0.25f);
param_127 = 0.5f;
let _e586 = lfLamp_f((&param_126), (&param_127));
param_128 = _e586;
param_129 = (abs(_e585) - 0.006f);
let _e589 = (*al_1);
param_130 = _e589;
lfDraw_f((&param_128), (&param_129), (&param_130));
let _e590 = lfSn;
param_131 = (abs((_e585 - 0.0075f)) - 0.0035f);
let _e594 = lfIn_f((&param_131));
param_132 = vec3<f32>(0.9f, 0.91f, 0.92f);
param_133 = (_e590 * _e594);
lfPut_f((&param_132), (&param_133));
return;
}
fn lfPost_f(d_4: ptr<function, f32>, al_2: ptr<function, f32>) {
var param_134: vec3<f32>;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: f32;
let _e571 = (*d_4);
if (abs(_e571) < 0.009f) {
param_134 = vec3<f32>(0.56f, 0.38f, 0.22f);
param_135 = 0.5f;
let _e574 = lfLamp_f((&param_134), (&param_135));
let _e575 = (*d_4);
param_136 = _e574;
param_137 = (abs(_e575) - 0.0048f);
let _e578 = (*al_2);
param_138 = _e578;
lfDraw_f((&param_136), (&param_137), (&param_138));
}
return;
}
fn lfNo_f(k_2: ptr<function, f32>, r_1: ptr<function, f32>, c_9: ptr<function, f32>) -> f32 {
let _e567 = (*k_2);
let _e569 = (*r_1);
let _e572 = (*c_9);
return fract((((_e567 * 0.7549f) + (_e569 * 0.5698f)) + _e572));
}
fn lfLit_f(k_3: ptr<function, f32>, r_2: ptr<function, f32>) -> f32 {
var param_139: f32;
var param_140: f32;
var param_141: f32;
let _e569 = (*k_3);
param_139 = _e569;
let _e570 = (*r_2);
param_140 = _e570;
param_141 = 0.1f;
let _e571 = lfNo_f((&param_139), (&param_140), (&param_141));
let _e572 = (*k_3);
let _e574 = (*r_2);
let _e577 = select(0f, 1f, ((_e572 == 0f) && (_e574 < 0.5f)));
let _e582 = lfSn;
let _e588 = given.uPad;
let _e593 = given.uEnergy;
let _e598 = given.uMic;
let _e604 = given.uHits;
return (clamp(((((0.05f + (0.65f * _e577)) + ((1f - _e577) * ((0.25f * _e571) + (0.2f * _e582)))) + ((_e588 * (0.25f + (0.5f * _e571))) * (0.6f + _e593))) + (0.2f * _e598)), 0f, 1f) + ((0.45f * _e577) * _e604));
}
fn lfAt_f(k_4: ptr<function, f32>, r_3: ptr<function, f32>) -> f32 {
var param_142: f32;
var param_143: f32;
var param_144: f32;
var phi_710_: bool;
var phi_6758_: f32;
let _e569 = (*k_4);
let _e571 = (*r_3);
let _e572 = (_e571 < 0.5f);
phi_710_ = _e572;
if _e572 {
let _e573 = (*k_4);
let _e575 = (*k_4);
phi_710_ = ((_e573 == 0f) || (_e575 == 1f));
}
let _e579 = phi_710_;
if _e579 {
phi_6758_ = 0f;
} else {
let _e580 = (*k_4);
param_142 = _e580;
let _e581 = (*r_3);
param_143 = _e581;
param_144 = 0.6f;
let _e582 = lfNo_f((&param_142), (&param_143), (&param_144));
phi_6758_ = (0.13f * (_e582 - 0.5f));
}
let _e586 = phi_6758_;
return ((_e569 * 0.36f) + _e586);
}
fn lfRoom_f(a_4: ptr<function, f32>, r_4: ptr<function, f32>) -> f32 {
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
let _e570 = (*a_4);
let _e572 = floor((_e570 * 2.7777777f));
param_145 = _e572;
let _e574 = (*r_4);
param_146 = _e574;
let _e575 = lfAt_f((&param_145), (&param_146));
let _e576 = (*a_4);
param_147 = (_e572 + 1f);
let _e580 = (*r_4);
param_148 = _e580;
let _e581 = lfAt_f((&param_147), (&param_148));
let _e582 = (*a_4);
return (((_e572 - 1f) + step(_e575, _e576)) + step(_e581, _e582));
}
fn lfFront_f(w_1: ptr<function, vec2<f32>>) {
var param_149: f32;
var param_150: f32;
var param_151: f32;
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
var param_174: f32;
var param_175: vec3<f32>;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: vec3<f32>;
var param_181: f32;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var phi_6761_: f32;
let _e609 = (*w_1)[0u];
param_149 = _e609;
param_150 = 0f;
let _e610 = lfRoom_f((&param_149), (&param_150));
param_151 = _e610;
param_152 = 0f;
let _e611 = lfAt_f((&param_151), (&param_152));
param_153 = (_e610 + 1f);
param_154 = 0f;
let _e613 = lfAt_f((&param_153), (&param_154));
let _e614 = (_e613 - _e611);
let _e615 = (0.5f * _e614);
let _e616 = (*w_1)[0u];
let _e618 = step(_e615, (_e616 - _e611));
let _e620 = ((2f * _e610) + _e618);
let _e621 = (*w_1)[0u];
let _e624 = ((_e621 - _e611) - (_e615 * _e618));
let _e626 = min(_e624, (_e615 - _e624));
param_155 = _e620;
param_156 = (_e620 * _e620);
param_157 = 0.3f;
let _e628 = lfNo_f((&param_155), (&param_156), (&param_157));
let _e631 = (_e620 + 0.5f);
let _e639 = given.uBands[i32((_e631 - (floor((_e631 / 16f)) * 16f)))];
phi_6761_ = ((0.08f + (0.5f * _e628)) + (0.3f * _e639));
if (_e620 == 0f) {
let _e645 = given.uBands[0i];
phi_6761_ = (0.1f + (0.1f * _e645));
}
let _e649 = phi_6761_;
let _e652 = given.uOwn[5i];
let _e656 = lfH;
let _e657 = (clamp((_e649 - (0.75f * _e652)), 0.02f, 0.87f) * _e656);
let _e659 = (*w_1)[1u];
let _e660 = lfH;
let _e662 = lfCa;
param_158 = ((_e659 - _e660) * _e662);
let _e664 = lfIn_f((&param_158));
let _e665 = (*w_1)[1u];
let _e667 = lfCa;
param_159 = ((_e657 - _e665) * _e667);
let _e669 = lfIn_f((&param_159));
let _e672 = lfCa;
param_160 = ((0.006f - _e626) * _e672);
let _e674 = lfIn_f((&param_160));
let _e675 = ((_e664 * _e669) * _e674);
let _e676 = (*w_1)[1u];
let _e678 = (*w_1)[1u];
let _e679 = lfH;
if (_e675 > 0f) {
param_161 = _e620;
param_162 = _e620;
param_163 = 0.7f;
let _e683 = lfNo_f((&param_161), (&param_162), (&param_163));
let _e686 = fract(((_e678 / _e679) * 22f));
param_164 = 0f;
param_165 = 0.4f;
param_166 = _e686;
let _e687 = lfS_f((&param_164), (&param_165), (&param_166));
param_167 = 1f;
param_168 = 0.7f;
param_169 = _e686;
let _e689 = lfS_f((&param_167), (&param_168), (&param_169));
let _e703 = lfH;
let _e705 = (*w_1)[1u];
param_170 = min(min((min(abs((_e624 - (_e614 * 0.17f))), abs((_e624 - (_e614 * 0.335f)))) - 0.004f), (_e626 - 0.013f)), ((_e703 - 0.026f) - _e705));
let _e708 = lfIn_f((&param_170));
param_171 = _e610;
param_172 = 0f;
let _e711 = lfLit_f((&param_171), (&param_172));
param_173 = mix((mix(vec3<f32>(0.69f, 0.62f, 0.33f), vec3<f32>(0.53f, 0.55f, 0.31f), vec3(_e683)) * (0.84f + ((0.26f * _e687) * _e689))), vec3<f32>(0.4f, 0.17f, 0.12f), vec3(_e708));
param_174 = (0.25f + (0.55f * _e711));
let _e714 = lfLamp_f((&param_173), (&param_174));
param_175 = _e714;
param_176 = _e675;
lfPut_f((&param_175), (&param_176));
let _e717 = lfH;
param_177 = (((_e686 - 0.5f) * _e717) * 0.045454547f);
param_178 = 0.0006f;
let _e720 = lfLine_f((&param_177), (&param_178));
param_179 = ((0.3f * _e675) * _e720);
lfInk_f((&param_179));
let _e723 = lfH;
let _e725 = (0.003f + ((0.006f * _e657) / _e723));
param_180 = vec3<f32>(0.5f, 0.42f, 0.22f);
param_181 = 0.4f;
let _e726 = lfLamp_f((&param_180), (&param_181));
param_182 = _e726;
param_183 = (abs(((_e676 - _e657) - _e725)) - _e725);
param_184 = _e675;
lfDraw_f((&param_182), (&param_183), (&param_184));
}
let _e730 = (*w_1)[1u];
let _e731 = lfH;
let _e733 = lfCa;
param_185 = ((_e730 - _e731) * _e733);
let _e735 = lfIn_f((&param_185));
let _e736 = (*w_1)[1u];
let _e738 = lfCa;
param_186 = (-(_e736) * _e738);
let _e740 = lfIn_f((&param_186));
let _e741 = (_e735 * _e740);
let _e742 = lfCa;
param_187 = (_e626 * _e742);
param_188 = _e741;
lfPost_f((&param_187), (&param_188));
let _e744 = (*w_1)[1u];
param_189 = _e744;
let _e745 = lfCa;
param_190 = _e745;
param_191 = _e741;
lfBeam_f((&param_189), (&param_190), (&param_191));
return;
}
fn lfWall_f(p_7: ptr<function, vec2<f32>>, b_2: ptr<function, f32>) -> vec2<f32> {
let _e567 = (*p_7)[0u];
let _e568 = (*b_2);
let _e570 = lfB[0u];
let _e574 = lfA[0u];
let _e575 = ((_e567 - (_e568 * _e570)) / _e574);
let _e577 = (*p_7)[1u];
let _e579 = lfA[1u];
let _e582 = (*b_2);
let _e584 = lfB[1u];
return vec2<f32>(_e575, ((_e577 - (_e575 * _e579)) - (_e582 * _e584)));
}
fn lfThing_f(x_1: ptr<function, f32>, y_1: ptr<function, f32>, k_5: ptr<function, f32>, r_5: ptr<function, f32>, which: ptr<function, f32>) {
var param_192: f32;
var param_193: f32;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: i32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: vec3<f32>;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: vec3<f32>;
var param_219: f32;
var o_1: vec2<f32>;
var param_220: vec3<f32>;
var param_221: f32;
var param_222: vec3<f32>;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec3<f32>;
var param_227: f32;
var param_228: vec3<f32>;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: vec3<f32>;
var param_240: f32;
var param_241: vec3<f32>;
var param_242: f32;
var param_243: f32;
let _e622 = (*k_5);
param_192 = _e622;
let _e623 = (*r_5);
param_193 = _e623;
let _e624 = lfLit_f((&param_192), (&param_193));
let _e626 = (0.15f + (0.85f * _e624));
let _e627 = (*which);
if (_e627 < 0.55f) {
let _e629 = lfH;
let _e630 = (0.62f * _e629);
let _e631 = (*x_1);
let _e633 = fract((_e631 * 31.249998f));
let _e634 = (*x_1);
let _e635 = (*y_1);
param_194 = vec2<f32>(_e634, _e635);
param_195 = vec2<f32>(-0.1f, 0.004f);
param_196 = vec2<f32>(0.09f, _e630);
let _e638 = lfBox_f((&param_194), (&param_195), (&param_196));
let _e639 = lfCa;
let _e640 = (_e638 * _e639);
param_197 = _e640;
let _e641 = lfIn_f((&param_197));
let _e642 = (*k_5);
let _e643 = (*r_5);
let _e646 = ((_e642 + (2f * _e643)) + 10.5f);
param_198 = i32((_e646 - (floor((_e646 / 5f)) * 5f)));
let _e652 = lfPig_f((&param_198));
let _e653 = (*y_1);
param_199 = 0.2f;
param_200 = 0.9f;
param_201 = (_e653 / _e630);
let _e655 = lfS_f((&param_199), (&param_200), (&param_201));
param_202 = 0f;
param_203 = 0.6f;
param_204 = _e633;
let _e660 = lfS_f((&param_202), (&param_203), (&param_204));
param_205 = (mix(_e652, vec3<f32>(0.88f, 0.82f, 0.7f), vec3(((0.5f * _e655) + 0.15f))) * (0.84f + (0.2f * _e660)));
param_206 = _e626;
let _e664 = lfLamp_f((&param_205), (&param_206));
param_207 = _e664;
param_208 = _e640;
param_209 = 1f;
lfDraw_f((&param_207), (&param_208), (&param_209));
let _e668 = lfCa;
param_210 = (((_e633 - 0.5f) * 0.032f) * _e668);
param_211 = 0.001f;
let _e670 = lfLine_f((&param_210), (&param_211));
param_212 = ((0.5f * _e641) * _e670);
lfInk_f((&param_212));
param_213 = ((abs((_e633 - 0.25f)) - 0.09f) * 0.032f);
let _e676 = lfIn_f((&param_213));
let _e678 = (*x_1);
let _e683 = (*x_1);
let _e684 = (*y_1);
param_214 = vec2<f32>(_e683, _e684);
param_215 = vec2<f32>(-0.115f, _e630);
param_216 = vec2<f32>(0.105f, (_e630 + 0.006f));
let _e689 = lfBox_f((&param_214), (&param_215), (&param_216));
param_217 = _e689;
let _e690 = lfIn_f((&param_217));
param_218 = vec3<f32>(0.14f, 0.09f, 0.08f);
param_219 = max(((_e641 * _e676) * step(0.5f, fract((_e678 * 15.624999f)))), _e690);
lfPut_f((&param_218), (&param_219));
let _e692 = (*x_1);
(*x_1) = (_e692 - 0.112f);
let _e694 = (*x_1);
let _e696 = lfA[0u];
let _e698 = (*y_1);
let _e699 = (*x_1);
let _e701 = lfA[1u];
let _e705 = vec2<f32>((_e694 * _e696), ((_e698 + (_e699 * _e701)) - 0.012f));
o_1 = _e705;
let _e708 = length(((_e705 - vec2<f32>(0f, 0.012f)) * vec2<f32>(1f, 2.2f)));
param_220 = vec3<f32>(0.27f, 0.15f, 0.11f);
param_221 = _e626;
let _e709 = lfLamp_f((&param_220), (&param_221));
let _e714 = o_1[1u];
param_222 = _e709;
param_223 = max((length((_e705 * vec2<f32>(1f, 1.5f))) - 0.026f), (_e714 - 0.012f));
param_224 = 1f;
lfDraw_f((&param_222), (&param_223), (&param_224));
param_225 = (_e708 - 0.011f);
let _e718 = lfIn_f((&param_225));
param_226 = mix(vec3<f32>(0.7f, 0.66f, 0.58f), vec3<f32>(0.9f, 0.38f, 0.16f), vec3(_e718));
param_227 = _e624;
let _e721 = lfLamp_f((&param_226), (&param_227));
param_228 = _e721;
param_229 = (_e708 - 0.026f);
param_230 = 1f;
lfDraw_f((&param_228), (&param_229), (&param_230));
} else {
let _e723 = (*x_1);
let _e724 = (_e723 + 0.13f);
let _e725 = (_e724 * 15.384616f);
let _e726 = (*y_1);
let _e734 = ((_e726 - (0.026f * abs(((fract((_e724 * 7.692308f)) * 2f) - 1f)))) + 0.01f);
let _e735 = lfH;
let _e736 = (0.68f * _e735);
let _e737 = (*x_1);
param_231 = vec2<f32>(_e737, _e734);
param_232 = vec2<f32>(-0.13f, 0f);
param_233 = vec2<f32>(0.13f, _e736);
let _e740 = lfBox_f((&param_231), (&param_232), (&param_233));
let _e741 = lfCa;
let _e743 = (_e734 / _e736);
let _e744 = (*x_1);
let _e746 = (*k_5);
let _e751 = (0.45f + (0.2f * sin(((_e744 * 21f) + (_e746 * 2f)))));
param_234 = ((_e743 - _e751) * _e736);
let _e754 = lfIn_f((&param_234));
param_235 = -0.3f;
param_236 = _e751;
param_237 = _e743;
let _e756 = lfS_f((&param_235), (&param_236), (&param_237));
let _e760 = floor(_e725);
let _e768 = fract(_e725);
param_238 = (min((min(_e768, (1f - _e768)) * 0.065f), min(_e734, (_e736 - _e734))) - 0.0026f);
let _e776 = lfIn_f((&param_238));
param_239 = mix((mix(vec3<f32>(0.8f, 0.66f, 0.38f), vec3<f32>(0.2f, 0.36f, 0.42f), vec3(((0.85f * _e754) * _e756))) * (1f - (0.22f * (_e760 - (floor((_e760 / 2f)) * 2f))))), vec3<f32>(0.14f, 0.09f, 0.08f), vec3(_e776));
param_240 = _e626;
let _e779 = lfLamp_f((&param_239), (&param_240));
param_241 = _e779;
param_242 = (_e740 * _e741);
param_243 = 1f;
lfDraw_f((&param_241), (&param_242), (&param_243));
}
return;
}
fn lfPan_f(w_2: ptr<function, vec2<f32>>, c_10: ptr<function, f32>, u_1: ptr<function, f32>, al_3: ptr<function, f32>, seed: ptr<function, f32>, lit: ptr<function, f32>) {
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: vec3<f32>;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: f32;
var param_256: f32;
var param_257: vec3<f32>;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: vec3<f32>;
var param_264: f32;
var phi_6759_: vec3<f32>;
let _e592 = (*w_2)[1u];
let _e593 = lfHp;
param_244 = (_e592 - _e593);
let _e595 = lfIn_f((&param_244));
let _e596 = (*al_3);
(*al_3) = (_e596 * _e595);
let _e598 = (*al_3);
if (_e598 <= 0f) {
return;
}
let _e601 = (*w_2)[0u];
let _e602 = (*c_10);
let _e606 = (_e601 - (floor((_e601 / _e602)) * _e602));
let _e607 = (*w_2)[1u];
let _e608 = lfH;
let _e609 = (_e607 / _e608);
let _e610 = (*seed);
let _e612 = fract((_e610 * 0.7549f));
let _e613 = (*w_2)[0u];
let _e614 = (*seed);
let _e615 = (_e613 + _e614);
param_245 = 0.5f;
param_246 = 1f;
param_247 = _e609;
let _e618 = lfS_f((&param_245), (&param_246), (&param_247));
let _e622 = mix(vec3<f32>(0.86f, 0.81f, 0.69f), vec3<f32>(0.77f, 0.66f, 0.43f), vec3(((step(0.62f, _e612) * 0.8f) + (0.3f * _e618))));
phi_6759_ = _e622;
if (_e612 < 0.5f) {
let _e631 = ((0.3f + (0.2f * sin((_e615 * 11f)))) + (0.08f * sin((_e615 * 29f))));
let _e632 = (*seed);
let _e638 = lfH;
param_248 = ((_e609 - _e631) * _e638);
let _e640 = lfIn_f((&param_248));
param_249 = (_e631 - 0.3f);
param_250 = _e631;
param_251 = _e609;
let _e643 = lfS_f((&param_249), (&param_250), (&param_251));
phi_6759_ = mix(_e622, mix(vec3<f32>(0.22f, 0.34f, 0.48f), vec3<f32>(0.45f, 0.55f, 0.46f), vec3(fract((_e632 * 3.3f)))), vec3(((0.75f * _e640) * _e643)));
}
let _e648 = phi_6759_;
let _e649 = (*lit);
param_252 = _e648;
param_253 = (_e649 * (1.08f - (0.35f * _e609)));
let _e653 = lfLamp_f((&param_252), (&param_253));
param_254 = _e653;
let _e654 = (*al_3);
param_255 = _e654;
lfPut_f((&param_254), (&param_255));
let _e655 = (*al_3);
let _e656 = (*c_10);
let _e660 = (*u_1);
param_256 = ((min(_e606, (_e656 - _e606)) - 0.002f) * _e660);
let _e662 = lfIn_f((&param_256));
param_257 = vec3<f32>(0.14f, 0.09f, 0.08f);
param_258 = (_e655 * _e662);
lfPut_f((&param_257), (&param_258));
let _e664 = (*al_3);
let _e665 = (*c_10);
let _e669 = (*u_1);
param_259 = ((min(_e606, (_e665 - _e606)) - 0.0032f) * _e669);
param_260 = 0.0007f;
let _e671 = lfLine_f((&param_259), (&param_260));
param_261 = (_e664 * _e671);
lfInk_f((&param_261));
let _e673 = (*al_3);
let _e675 = lfH;
param_262 = ((_e609 - 0.05f) * _e675);
let _e677 = lfIn_f((&param_262));
param_263 = vec3<f32>(0.14f, 0.09f, 0.08f);
param_264 = (_e673 * _e677);
lfPut_f((&param_263), (&param_264));
return;
}
fn lfFloor_f(q_6: ptr<function, vec2<f32>>, mid: ptr<function, f32>, k_6: ptr<function, f32>, r_6: ptr<function, f32>, al_4: ptr<function, f32>) {
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: vec3<f32>;
var param_273: f32;
var param_274: vec3<f32>;
var param_275: f32;
var param_276: vec3<f32>;
var param_277: f32;
var param_278: f32;
var param_279: vec3<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: vec3<f32>;
var param_289: f32;
var param_290: vec3<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var phi_1058_: bool;
let _e599 = (*k_6);
param_265 = _e599;
let _e600 = (*r_6);
param_266 = _e600;
let _e601 = lfLit_f((&param_265), (&param_266));
let _e602 = (*k_6);
param_267 = _e602;
let _e603 = (*r_6);
param_268 = _e603;
param_269 = 0.8f;
let _e604 = lfNo_f((&param_267), (&param_268), (&param_269));
let _e605 = (*q_6);
let _e606 = (*mid);
let _e608 = (_e605 - vec2<f32>(_e606, 0.2f));
let _e614 = (_e601 * (0.5f + (0.6f / (1f + (18f * dot(_e608, _e608))))));
let _e615 = (_e604 < 0.7f);
phi_1058_ = _e615;
if !(_e615) {
let _e617 = (*k_6);
let _e619 = (*r_6);
phi_1058_ = ((_e617 == 0f) && (_e619 < 0.5f));
}
let _e623 = phi_1058_;
if _e623 {
let _e625 = (*q_6)[1u];
let _e627 = floor((_e625 * 11.111111f));
let _e629 = (*q_6)[0u];
let _e635 = (_e629 + (0.09f * (_e627 - (floor((_e627 / 2f)) * 2f))));
let _e639 = (_e635 - (floor((_e635 / 0.18f)) * 0.18f));
let _e640 = (*q_6)[1u];
let _e642 = (_e640 - (_e627 * 0.09f));
let _e644 = (*q_6)[1u];
param_270 = vec2<f32>((_e635 * 260f), (_e644 * 24f));
let _e647 = noise_f((&param_270));
let _e650 = (*k_6);
let _e653 = (*r_6);
param_271 = vec2<f32>((floor((_e635 * 5.5555553f)) + (_e650 * 3f)), (_e627 + (_e653 * 5f)));
let _e657 = hash21_f((&param_271));
let _e662 = given.uTexture;
let _e669 = (*q_6)[0u];
let _e671 = (*q_6)[1u];
let _e675 = given.uTime;
param_272 = (mix(vec3<f32>(0.47f, 0.54f, 0.32f), vec3<f32>(0.66f, 0.62f, 0.36f), vec3((0.75f * _e657))) * ((0.94f + ((0.09f + (0.22f * _e662)) * (_e647 - 0.45f))) + ((0.1f * _e662) * sin((((_e669 * 30f) + (_e671 * 17f)) + (_e675 * 0.6f))))));
param_273 = _e614;
let _e682 = lfLamp_f((&param_272), (&param_273));
param_274 = _e682;
let _e683 = (*al_4);
param_275 = _e683;
lfPut_f((&param_274), (&param_275));
let _e686 = lfDet;
let _e687 = (min(_e642, (0.09f - _e642)) * _e686);
param_276 = vec3<f32>(0.14f, 0.09f, 0.08f);
param_277 = _e614;
let _e688 = lfLamp_f((&param_276), (&param_277));
let _e689 = (*al_4);
param_278 = (_e687 - 0.0042f);
let _e691 = lfIn_f((&param_278));
param_279 = _e688;
param_280 = (_e689 * _e691);
lfPut_f((&param_279), (&param_280));
let _e693 = lfK;
let _e694 = (*al_4);
param_281 = _e687;
param_282 = 0.0042f;
let _e696 = lfLine_f((&param_281), (&param_282));
lfK = max(_e693, ((0.4f * _e694) * _e696));
let _e699 = (*al_4);
let _e703 = lfDet;
param_283 = (min(_e639, (0.18f - _e639)) * _e703);
param_284 = 0.0011f;
let _e705 = lfLine_f((&param_283), (&param_284));
param_285 = ((0.6f * _e699) * _e705);
lfInk_f((&param_285));
} else {
let _e708 = (*q_6)[1u];
let _e712 = (_e708 - (floor((_e708 / 0.06f)) * 0.06f));
let _e713 = (*q_6)[1u];
let _e716 = (*k_6);
param_286 = vec2<f32>(floor((_e713 * 16.666668f)), _e716);
let _e718 = hash21_f((&param_286));
let _e722 = (*q_6)[0u];
let _e724 = (*q_6)[1u];
param_287 = vec2<f32>((_e722 * 12f), (_e724 * 200f));
let _e727 = noise_f((&param_287));
param_288 = (vec3<f32>(0.62f, 0.44f, 0.26f) * ((0.85f + (0.25f * _e718)) + (0.14f * (_e727 - 0.5f))));
param_289 = _e614;
let _e732 = lfLamp_f((&param_288), (&param_289));
param_290 = _e732;
let _e733 = (*al_4);
param_291 = _e733;
lfPut_f((&param_290), (&param_291));
let _e734 = (*al_4);
let _e738 = lfDet;
param_292 = (min(_e712, (0.06f - _e712)) * _e738);
param_293 = 0.0011f;
let _e740 = lfLine_f((&param_292), (&param_293));
param_294 = ((0.75f * _e734) * _e740);
lfInk_f((&param_294));
}
return;
}
fn lfRow_f(p_8: ptr<function, vec2<f32>>, ab_1: ptr<function, vec2<f32>>, b0_1: ptr<function, f32>, b1_1: ptr<function, f32>, r_7: ptr<function, f32>) {
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var w_3: vec2<f32>;
var param_313: vec2<f32>;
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
var param_324: vec2<f32>;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: vec2<f32>;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var o_2: vec2<f32>;
var param_344: vec2<f32>;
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
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var phi_1718_: bool;
var phi_1792_: bool;
var phi_1920_: bool;
var phi_1959_: bool;
let _e642 = (*ab_1)[0u];
param_295 = _e642;
let _e643 = (*r_7);
param_296 = _e643;
let _e644 = lfRoom_f((&param_295), (&param_296));
let _e645 = (_e644 + 1f);
param_297 = _e645;
let _e646 = (*r_7);
param_298 = _e646;
let _e647 = lfAt_f((&param_297), (&param_298));
let _e648 = (*ab_1)[0u];
let _e650 = lfDet;
let _e652 = lfCb;
let _e653 = (((_e647 - _e648) * _e650) / _e652);
let _e655 = (*ab_1)[1u];
let _e656 = lfCa;
let _e658 = lfDet;
let _e660 = (_e655 + ((_e653 * _e656) / _e658));
let _e661 = lfH;
let _e663 = lfCb;
param_299 = ((_e653 - _e661) * _e663);
let _e665 = lfIn_f((&param_299));
let _e666 = (*b0_1);
let _e668 = (*b1_1);
let _e671 = lfCb;
param_300 = (max((_e666 - _e660), (_e660 - _e668)) * _e671);
let _e673 = lfIn_f((&param_300));
let _e674 = (_e665 * _e673);
param_301 = _e645;
let _e675 = (*r_7);
param_302 = _e675;
param_303 = 0.35f;
let _e676 = lfNo_f((&param_301), (&param_302), (&param_303));
let _e678 = (step(0.28f, _e676) * _e674);
let _e679 = lfHp;
param_304 = (_e653 - _e679);
let _e681 = lfIn_f((&param_304));
let _e683 = (1f - (_e678 * _e681));
if (_e683 > 0f) {
let _e685 = (*b0_1);
let _e686 = (*ab_1)[1u];
let _e688 = (*ab_1)[1u];
let _e689 = (*b1_1);
let _e692 = lfDet;
param_305 = (max((_e685 - _e686), (_e688 - _e689)) * _e692);
let _e694 = lfIn_f((&param_305));
param_306 = _e644;
let _e695 = (*r_7);
param_307 = _e695;
let _e696 = lfAt_f((&param_306), (&param_307));
if (_e694 > 0f) {
let _e698 = (*ab_1)[0u];
let _e700 = (*ab_1)[1u];
let _e701 = (*b0_1);
param_308 = vec2<f32>((_e698 - _e696), (_e700 - _e701));
param_309 = (0.5f * (_e647 - _e696));
param_310 = _e644;
let _e706 = (*r_7);
param_311 = _e706;
param_312 = _e694;
lfFloor_f((&param_308), (&param_309), (&param_310), (&param_311), (&param_312));
}
let _e707 = (*p_8);
param_313 = _e707;
let _e708 = (*b0_1);
param_314 = _e708;
let _e709 = lfWall_f((&param_313), (&param_314));
w_3 = _e709;
let _e711 = w_3[1u];
let _e712 = (_e711 > 0f);
phi_1718_ = _e712;
if _e712 {
let _e713 = w_3[1u];
let _e714 = lfH;
phi_1718_ = (_e713 < (_e714 + 0.015f));
}
let _e718 = phi_1718_;
if _e718 {
let _e720 = w_3[0u];
param_315 = _e720;
let _e721 = (*r_7);
param_316 = _e721;
let _e722 = lfRoom_f((&param_315), (&param_316));
let _e723 = w_3[1u];
let _e724 = lfH;
let _e726 = lfCa;
param_317 = ((_e723 - _e724) * _e726);
let _e728 = lfIn_f((&param_317));
param_318 = _e722;
let _e729 = (*r_7);
param_319 = _e729;
let _e730 = lfAt_f((&param_318), (&param_319));
param_320 = (_e722 + 1f);
let _e732 = (*r_7);
param_321 = _e732;
let _e733 = lfAt_f((&param_320), (&param_321));
let _e734 = (_e733 - _e730);
let _e736 = w_3[0u];
let _e737 = (_e736 - _e730);
let _e738 = w_3[1u];
let _e740 = (*r_7);
param_322 = _e722;
let _e744 = (*r_7);
param_323 = _e744;
let _e745 = lfLit_f((&param_322), (&param_323));
param_324 = vec2<f32>(_e737, _e738);
param_325 = (0.25f * _e734);
let _e746 = lfCa;
param_326 = _e746;
param_327 = _e728;
param_328 = (((_e740 * 3f) + _e722) + 9f);
param_329 = _e745;
lfPan_f((&param_324), (&param_325), (&param_326), (&param_327), (&param_328), (&param_329));
let _e747 = (*r_7);
let _e750 = ((_e747 < 0.5f) && (_e722 == 0f));
phi_1792_ = _e750;
if _e750 {
let _e752 = given.uHits;
phi_1792_ = (_e752 > 0.001f);
}
let _e755 = phi_1792_;
if _e755 {
let _e757 = (_e737 - (_e734 * 0.375f));
let _e761 = given.uHits;
param_330 = (abs(_e757) - (((_e734 * 0.5f) * _e761) * (1f - _e761)));
let _e766 = lfIn_f((&param_330));
let _e767 = w_3[1u];
let _e768 = lfH;
let _e770 = lfC;
lfC = mix(_e770, vec3<f32>(1f, 0.8f, 0.45f), vec3((_e728 * max((_e766 * step(0.06f, (_e767 / _e768))), ((0.6f * _e761) * exp(((-900f * _e757) * _e757)))))));
}
let _e784 = lfCa;
param_331 = (min(_e737, (_e734 - _e737)) * _e784);
param_332 = _e728;
lfPost_f((&param_331), (&param_332));
let _e786 = w_3[1u];
param_333 = _e786;
let _e787 = lfCa;
param_334 = _e787;
param_335 = _e728;
lfBeam_f((&param_333), (&param_334), (&param_335));
}
}
if (_e678 > 0f) {
let _e789 = (*b0_1);
let _e792 = (*b1_1);
let _e793 = (*b0_1);
let _e797 = (*r_7);
param_336 = _e645;
let _e800 = (*r_7);
param_337 = _e800;
let _e801 = lfLit_f((&param_336), (&param_337));
param_338 = vec2<f32>((_e660 - _e789), _e653);
param_339 = (0.25f * (_e792 - _e793));
let _e804 = lfCb;
param_340 = _e804;
param_341 = _e678;
param_342 = ((_e645 * 1.7f) + (_e797 * 4f));
param_343 = (0.15f + (0.85f * _e801));
lfPan_f((&param_338), (&param_339), (&param_340), (&param_341), (&param_342), (&param_343));
}
let _e805 = (*b0_1);
let _e806 = (*b1_1);
let _e808 = (*p_8);
param_344 = _e808;
param_345 = mix(_e805, _e806, 0.4f);
let _e809 = lfWall_f((&param_344), (&param_345));
o_2 = _e809;
let _e811 = o_2[1u];
let _e812 = (_e811 > -0.07f);
phi_1920_ = _e812;
if _e812 {
let _e813 = o_2[1u];
let _e814 = lfH;
phi_1920_ = (_e813 < (0.75f * _e814));
}
let _e818 = phi_1920_;
if _e818 {
let _e820 = o_2[0u];
param_346 = _e820;
let _e821 = (*r_7);
param_347 = _e821;
let _e822 = lfRoom_f((&param_346), (&param_347));
param_348 = _e822;
let _e823 = (*r_7);
param_349 = _e823;
let _e824 = lfAt_f((&param_348), (&param_349));
param_350 = (_e822 + 1f);
let _e826 = (*r_7);
param_351 = _e826;
let _e827 = lfAt_f((&param_350), (&param_351));
let _e830 = o_2[0u];
o_2[0u] = (_e830 - (0.5f * (_e824 + _e827)));
let _e832 = o_2[0u];
let _e834 = (abs(_e832) < 0.15f);
phi_1959_ = _e834;
if _e834 {
phi_1959_ = ((_e822 > _e644) || (_e683 > 0.5f));
}
let _e839 = phi_1959_;
if _e839 {
let _e841 = (*r_7);
param_352 = (_e822 * 1.7f);
param_353 = (_e841 * 1.3f);
param_354 = 0.01f;
let _e843 = lfNo_f((&param_352), (&param_353), (&param_354));
let _e844 = o_2[0u];
param_355 = _e844;
let _e845 = o_2[1u];
param_356 = _e845;
param_357 = _e822;
let _e846 = (*r_7);
param_358 = _e846;
param_359 = _e843;
lfThing_f((&param_355), (&param_356), (&param_357), (&param_358), (&param_359));
}
}
if (_e674 > 0f) {
param_360 = _e653;
let _e848 = lfCb;
param_361 = _e848;
param_362 = _e674;
lfBeam_f((&param_360), (&param_361), (&param_362));
let _e849 = (*b0_1);
let _e851 = (*b1_1);
let _e854 = lfCb;
param_363 = (min((_e660 - _e849), (_e851 - _e660)) * _e854);
param_364 = _e674;
lfPost_f((&param_363), (&param_364));
}
return;
}
fn lfHouse_f(p_9: ptr<function, vec2<f32>>, ab_2: ptr<function, vec2<f32>>) {
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: vec2<f32>;
var param_372: vec2<f32>;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: vec2<f32>;
var param_377: vec2<f32>;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: vec2<f32>;
var param_383: vec3<f32>;
var param_384: f32;
var param_385: vec3<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: vec2<f32>;
var param_391: f32;
var param_392: vec3<f32>;
var param_393: f32;
var e: vec2<f32>;
var param_394: vec2<f32>;
var param_395: f32;
var param_396: f32;
var param_397: vec3<f32>;
var param_398: f32;
var param_399: vec3<f32>;
var param_400: f32;
var param_401: f32;
var param_402: vec3<f32>;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: vec3<f32>;
var param_413: f32;
var w_4: vec2<f32>;
var param_414: vec2<f32>;
var param_415: f32;
var param_416: vec2<f32>;
var param_417: vec2<f32>;
var o_3: vec2<f32>;
var param_418: vec2<f32>;
var param_419: vec2<f32>;
var param_420: vec2<f32>;
var param_421: vec3<f32>;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: vec3<f32>;
var param_426: f32;
var n_1: vec2<f32>;
var param_427: vec2<f32>;
var param_428: vec2<f32>;
var param_429: vec2<f32>;
var param_430: vec3<f32>;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var phi_2643_: bool;
var phi_6768_: f32;
var phi_2791_: bool;
var phi_2894_: bool;
var phi_2909_: bool;
var phi_2917_: bool;
var phi_2942_: bool;
var phi_3051_: bool;
var phi_3057_: bool;
let _e643 = given.uLoop;
let _e644 = mix(-0.95f, 0.8f, _e643);
param_365 = 0f;
param_366 = 0.12f;
param_367 = _e643;
let _e645 = lfS_f((&param_365), (&param_366), (&param_367));
param_368 = 1f;
param_369 = 0.88f;
param_370 = _e643;
let _e646 = lfS_f((&param_368), (&param_369), (&param_370));
let _e649 = given.uPhrase;
let _e650 = ((_e645 * _e646) * _e649);
let _e652 = (*ab_2)[1u];
if (_e652 < -0.35f) {
let _e654 = (*p_9);
param_371 = _e654;
let _e655 = (*ab_2);
param_372 = _e655;
param_373 = -0.7f;
param_374 = -0.36f;
param_375 = 1f;
lfRow_f((&param_371), (&param_372), (&param_373), (&param_374), (&param_375));
}
let _e656 = (*ab_2)[1u];
let _e657 = (_e656 < 0.01f);
phi_2643_ = _e657;
if _e657 {
let _e658 = (*ab_2)[1u];
let _e659 = lfH;
let _e660 = lfCa;
let _e662 = lfDet;
let _e663 = ((_e659 * _e660) / _e662);
phi_2643_ = (_e658 > (-0.4f - _e663));
}
let _e668 = phi_2643_;
if _e668 {
let _e669 = (*p_9);
param_376 = _e669;
let _e670 = (*ab_2);
param_377 = _e670;
param_378 = -0.36f;
param_379 = 0f;
param_380 = 0f;
lfRow_f((&param_376), (&param_377), (&param_378), (&param_379), (&param_380));
}
let _e671 = (*ab_2)[1u];
let _e673 = (*ab_2)[1u];
let _e676 = lfDet;
param_381 = (max(-(_e671), (_e673 - 0.2f)) * _e676);
let _e678 = lfIn_f((&param_381));
let _e679 = (*ab_2)[1u];
let _e683 = (_e679 - (floor((_e679 / 0.05f)) * 0.05f));
let _e684 = (*ab_2)[1u];
phi_6768_ = 0f;
if (_e684 > -0.02f) {
let _e686 = (*ab_2);
let _e688 = (_e686 - vec2<f32>(_e644, 0.13f));
let _e689 = (*ab_2);
let _e690 = (_e689 - vec2<f32>(-0.06f, 0.07f));
phi_6768_ = max((0.9f / (1f + (30f * dot(_e690, _e690)))), (_e650 / (1f + (40f * dot(_e688, _e688)))));
}
let _e701 = phi_6768_;
if (_e678 > 0f) {
let _e703 = (*ab_2)[1u];
let _e711 = (*ab_2)[0u];
let _e713 = (*ab_2)[1u];
param_382 = vec2<f32>((_e711 * 9f), (_e713 * 190f));
let _e716 = noise_f((&param_382));
param_383 = (vec3<f32>(0.64f, 0.48f, 0.31f) * ((0.95f + (0.05f * sin((floor((_e703 * 20f)) * 9f)))) + (0.14f * (_e716 - 0.5f))));
param_384 = (0.12f + (0.88f * _e701));
let _e723 = lfLamp_f((&param_383), (&param_384));
param_385 = _e723;
param_386 = _e678;
lfPut_f((&param_385), (&param_386));
let _e727 = lfDet;
param_387 = (min(_e683, (0.05f - _e683)) * _e727);
param_388 = 0.001f;
let _e729 = lfLine_f((&param_387), (&param_388));
param_389 = ((0.7f * _e678) * _e729);
lfInk_f((&param_389));
let _e731 = lfSn;
let _e733 = (*ab_2)[0u];
param_390 = vec2<f32>((_e733 * 9f), 2f);
let _e736 = noise_f((&param_390));
let _e739 = (*ab_2)[1u];
let _e741 = lfDet;
param_391 = (((0.165f - (0.03f * _e736)) - _e739) * _e741);
let _e743 = lfIn_f((&param_391));
param_392 = vec3<f32>(0.9f, 0.91f, 0.92f);
param_393 = ((_e731 * _e678) * _e743);
lfPut_f((&param_392), (&param_393));
}
let _e745 = (*p_9);
param_394 = _e745;
param_395 = 0.2f;
let _e746 = lfWall_f((&param_394), (&param_395));
e = _e746;
let _e748 = e[1u];
let _e749 = (_e748 < 0.006f);
phi_2791_ = _e749;
if _e749 {
let _e750 = e[1u];
phi_2791_ = (_e750 > -0.07f);
}
let _e753 = phi_2791_;
if _e753 {
let _e754 = e[1u];
let _e756 = e[1u];
let _e758 = lfCa;
param_396 = (max((-0.05f - _e754), _e756) * _e758);
let _e760 = lfIn_f((&param_396));
param_397 = vec3<f32>(0.14f, 0.09f, 0.08f);
param_398 = _e760;
lfPut_f((&param_397), (&param_398));
param_399 = vec3<f32>(0.6f, 0.45f, 0.29f);
param_400 = (0.2f + (0.5f * _e701));
let _e763 = lfLamp_f((&param_399), (&param_400));
let _e764 = e[1u];
let _e766 = lfCa;
param_401 = ((-0.014f - _e764) * _e766);
let _e768 = lfIn_f((&param_401));
param_402 = _e763;
param_403 = (_e760 * _e768);
lfPut_f((&param_402), (&param_403));
let _e771 = e[0u];
let _e776 = lfCa;
param_404 = (((fract((_e771 * 5.5555553f)) - 0.5f) * 0.18f) * _e776);
param_405 = _e760;
lfPost_f((&param_404), (&param_405));
let _e778 = e[1u];
let _e779 = lfCa;
param_406 = (_e778 * _e779);
param_407 = 0.0013f;
let _e781 = lfLine_f((&param_406), (&param_407));
let _e782 = e[1u];
let _e784 = lfCa;
param_408 = ((_e782 + 0.014f) * _e784);
param_409 = 0.001f;
let _e786 = lfLine_f((&param_408), (&param_409));
param_410 = max(_e781, _e786);
lfInk_f((&param_410));
let _e788 = lfSn;
let _e789 = e[1u];
let _e790 = lfCa;
param_411 = (abs(((_e789 * _e790) - 0.001f)) - 0.005f);
let _e795 = lfIn_f((&param_411));
param_412 = vec3<f32>(0.9f, 0.91f, 0.92f);
param_413 = (_e788 * _e795);
lfPut_f((&param_412), (&param_413));
}
let _e797 = (*p_9);
param_414 = _e797;
param_415 = 0f;
let _e798 = lfWall_f((&param_414), (&param_415));
w_4 = _e798;
let _e800 = w_4[1u];
let _e801 = (_e800 > -0.01f);
phi_2894_ = _e801;
if _e801 {
let _e802 = w_4[1u];
let _e803 = lfH;
phi_2894_ = (_e802 < (_e803 + 0.02f));
}
let _e807 = phi_2894_;
if _e807 {
param_416 = _e798;
lfFront_f((&param_416));
}
let _e808 = (*ab_2)[1u];
let _e809 = (_e808 > 0f);
phi_2909_ = _e809;
if _e809 {
let _e810 = (*ab_2)[1u];
phi_2909_ = (_e810 < 0.24f);
}
let _e813 = phi_2909_;
phi_2917_ = _e813;
if _e813 {
let _e815 = (*ab_2)[0u];
phi_2917_ = (abs((_e815 - 0.09f)) < 0.34f);
}
let _e820 = phi_2917_;
if _e820 {
let _e821 = (*ab_2);
param_417 = _e821;
lfHem_f((&param_417));
}
let _e822 = (*p_9);
let _e823 = lfA;
let _e825 = lfB;
o_3 = (_e822 - ((_e823 * -0.06f) + (_e825 * 0.07f)));
let _e830 = o_3[0u];
let _e832 = (abs(_e830) < 0.25f);
phi_2942_ = _e832;
if _e832 {
let _e834 = o_3[1u];
phi_2942_ = (abs((_e834 - 0.12f)) < 0.25f);
}
let _e839 = phi_2942_;
if _e839 {
let _e840 = o_3;
param_418 = _e840;
param_419 = vec2<f32>(-0.0024f, 0f);
param_420 = vec2<f32>(0.0024f, 0.105f);
let _e846 = lfBox_f((&param_418), (&param_419), (&param_420));
let _e848 = o_3;
let _e854 = o_3[1u];
param_421 = vec3<f32>(0.14f, 0.09f, 0.08f);
param_422 = min(min((length((_e840 * vec2<f32>(1f, 2.6f))) - 0.02f), _e846), max((length(((_e848 - vec2<f32>(0f, 0.112f)) * vec2<f32>(1f, 1.9f))) - 0.018f), (_e854 - 0.112f)));
param_423 = 1f;
lfDraw_f((&param_421), (&param_422), (&param_423));
let _e859 = given.uMic;
let _e863 = given.uTime;
let _e872 = lfC;
let _e875 = lfC;
lfC = (_e875 + (((vec3<f32>(0.5f, 0.33f, 0.13f) * ((0.85f + (0.25f * _e859)) + (0.07f * sin((_e863 * 1.7f))))) * exp((-20f * length((_e840 - vec2<f32>(0.003f, 0.123f)))))) * (vec3<f32>(1f, 1f, 1f) - _e872)));
let _e877 = o_3;
o_3 = (_e877 - vec2<f32>(0.003f, 0.123f));
let _e879 = o_3[0u];
let _e880 = o_3[1u];
let _e886 = o_3[1u];
param_424 = (length(vec2<f32>((_e879 * (1f + (40f * clamp((_e880 + 0.008f), 0f, 1f)))), (_e886 * 0.55f))) - 0.0075f);
let _e891 = lfIn_f((&param_424));
param_425 = vec3<f32>(1f, 0.91f, 0.68f);
param_426 = _e891;
lfPut_f((&param_425), (&param_426));
}
let _e892 = (*p_9);
let _e893 = lfA;
let _e895 = lfB;
let _e898 = (_e892 - ((_e893 * _e644) + (_e895 * 0.13f)));
n_1 = _e898;
let _e900 = n_1[0u];
let _e902 = (abs(_e900) < 0.06f);
phi_3051_ = _e902;
if _e902 {
let _e904 = n_1[1u];
phi_3051_ = (_e904 > -0.02f);
}
let _e907 = phi_3051_;
phi_3057_ = _e907;
if _e907 {
let _e909 = n_1[1u];
phi_3057_ = (_e909 < 0.09f);
}
let _e912 = phi_3057_;
if (_e912 && (_e650 > 0f)) {
param_427 = _e898;
param_428 = vec2<f32>(-0.017f, 0.004f);
param_429 = vec2<f32>(0.017f, 0.052f);
let _e915 = lfBox_f((&param_427), (&param_428), (&param_429));
param_430 = vec3<f32>(1f, 0.86f, 0.58f);
param_431 = _e915;
param_432 = _e650;
lfDraw_f((&param_430), (&param_431), (&param_432));
param_433 = _e915;
let _e916 = lfIn_f((&param_433));
let _e919 = n_1[1u];
param_434 = (_e919 - 0.028f);
param_435 = 0.0009f;
let _e921 = lfLine_f((&param_434), (&param_435));
param_436 = ((_e650 * _e916) * _e921);
lfInk_f((&param_436));
}
return;
}
fn lfGrass_f(p_10: ptr<function, vec2<f32>>) {
var q_7: vec2<f32>;
var h_2: vec2<f32>;
var param_437: vec2<f32>;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var phi_6773_: i32;
let _e571 = (*p_10);
let _e573 = floor((_e571 * vec2<f32>(4.347826f, 6.6666665f)));
let _e574 = (*p_10);
q_7 = (_e574 - ((_e573 + vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.23f, 0.15f)));
param_437 = (_e573 + vec2<f32>(3f, 3f));
let _e579 = hash22_f((&param_437));
h_2 = _e579;
let _e581 = h_2[0u];
let _e584 = given.uOwn[6i];
if (_e581 > (0.7f - max(_e584, 0f))) {
return;
}
let _e591 = q_7;
q_7 = (_e591 - (((_e579 - vec2<f32>(0.35f, 0.35f)) * vec2<f32>(0.1f, 0.05f)) + vec2<f32>(0f, -0.05f)));
phi_6773_ = 0i;
loop {
let _e594 = phi_6773_;
if (_e594 < 6i) {
let _e597 = (f32(_e594) - 2.5f);
let _e599 = q_7[1u];
let _e603 = (_e599 / (0.09f - ((0.008f * _e597) * _e597)));
if ((_e603 < 0f) || (_e603 > 1f)) {
continue;
}
let _e608 = q_7[0u];
let _e618 = given.uTime;
let _e621 = h_2[1u];
param_438 = ((((_e608 - (_e597 * 0.004f)) - (((_e597 * 0.012f) * _e603) * _e603)) - (((0.006f * _e603) * _e603) * sin((((_e618 * 0.4f) + (_e621 * 9f)) + _e597)))) - ((0.012f * _e603) * _e603));
param_439 = (0.0022f * (1f - _e603));
let _e633 = lfLine_f((&param_438), (&param_439));
param_440 = (0.8f * _e633);
lfInk_f((&param_440));
continue;
} else {
break;
}
continuing {
phi_6773_ = (_e594 + 1i);
}
}
return;
}
fn lfPads_f(q_8: ptr<function, vec2<f32>>) {
var v_1: vec2<f32>;
var h_3: vec2<f32>;
var param_441: vec2<f32>;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: vec2<f32>;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: vec3<f32>;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: vec3<f32>;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var param_464: vec3<f32>;
var param_465: f32;
var param_466: f32;
var phi_6777_: i32;
let _e595 = given.uOwn[6i];
let _e596 = max(_e595, 0f);
if (_e596 < 0.01f) {
return;
}
phi_6777_ = 0i;
loop {
let _e599 = phi_6777_;
if (_e599 < 2i) {
let _e601 = f32(_e599);
let _e603 = (0.13f - (0.045f * _e601));
let _e604 = (*q_8);
let _e609 = ((_e604 / vec2(_e603)) + vec2((0.5f * _e601)));
v_1 = _e609;
let _e610 = floor(_e609);
param_441 = ((_e610 + vec2<f32>(5f, 5f)) + vec2((20f * _e601)));
let _e615 = hash22_f((&param_441));
h_3 = _e615;
let _e616 = v_1;
let _e624 = given.uTime;
let _e627 = h_3[0u];
let _e634 = (((((_e616 - _e610) - vec2<f32>(0.5f, 0.5f)) - ((_e615.yx - vec2<f32>(0.5f, 0.5f)) * 0.35f)) - vec2((0.02f * sin(((_e624 * 0.2f) + (6f * _e627)))))) * vec2<f32>(1f, 1.45f));
v_1 = _e634;
let _e635 = length(_e634);
let _e637 = h_3[1u];
param_442 = 0.2f;
param_443 = 0.9f;
param_444 = _e596;
let _e640 = lfS_f((&param_442), (&param_443), (&param_444));
let _e642 = h_3[0u];
let _e643 = (*q_8);
param_445 = ((_e643 * 2.3f) + vec2<f32>(4f, 4f));
let _e646 = noise_f((&param_445));
param_446 = 0.35f;
param_447 = 0.7f;
param_448 = _e646;
let _e647 = lfS_f((&param_446), (&param_447), (&param_448));
let _e651 = (((0.2f + (0.16f * _e637)) * _e640) * step(_e642, (0.5f + (0.35f * _e647))));
let _e653 = v_1[1u];
let _e655 = v_1[0u];
let _e657 = atan2(_e653, (_e655 + 0.00001f));
let _e659 = h_3[0u];
if ((_e651 <= 0f) || (_e635 > 0.4f)) {
continue;
}
let _e670 = v_1;
param_449 = ((length((_e670 - vec2<f32>(0.03f, -0.06f))) - _e651) * _e603);
let _e675 = lfIn_f((&param_449));
let _e678 = lfC;
lfC = (_e678 * (1f - (0.3f * _e675)));
let _e680 = h_3[1u];
let _e688 = (max((_e635 - _e651), (0.03f - (abs(((_e657 - (4f * _e659)) + 2f)) * _e635))) * _e603);
param_450 = (mix(vec3<f32>(0.2f, 0.38f, 0.27f), vec3<f32>(0.52f, 0.6f, 0.34f), vec3(_e680)) * (0.85f + ((0.3f * _e635) / max(_e651, 0.01f))));
param_451 = _e688;
param_452 = 1f;
lfDraw_f((&param_450), (&param_451), (&param_452));
param_453 = _e688;
let _e689 = lfIn_f((&param_453));
param_454 = (((sin((_e657 * 4.5f)) * _e635) * 0.22f) * _e603);
param_455 = 0.0006f;
let _e696 = lfLine_f((&param_454), (&param_455));
param_456 = ((0.45f * _e689) * _e696);
lfInk_f((&param_456));
let _e698 = h_3[1u];
let _e702 = given.uKeys;
let _e706 = given.uPhrase;
if (fract((_e698 * 13f)) < ((0.22f + (0.3f * _e702)) + (0.15f * _e706))) {
let _e710 = (0.5f * _e651);
param_457 = 0f;
param_458 = _e710;
param_459 = _e635;
let _e717 = lfS_f((&param_457), (&param_458), (&param_459));
let _e720 = ((_e635 - (_e710 * (0.8f + (0.22f * cos((8f * _e657)))))) * _e603);
param_460 = mix(vec3<f32>(0.93f, 0.6f, 0.62f), vec3<f32>(0.97f, 0.92f, 0.86f), vec3(_e717));
param_461 = _e720;
param_462 = 1f;
lfDraw_f((&param_460), (&param_461), (&param_462));
param_463 = ((_e635 - (0.12f * _e651)) * _e603);
let _e724 = lfIn_f((&param_463));
param_464 = vec3<f32>(0.88f, 0.7f, 0.34f);
param_465 = _e724;
lfPut_f((&param_464), (&param_465));
let _e725 = lfT;
param_466 = _e720;
let _e726 = lfIn_f((&param_466));
lfT = max(_e725, _e726);
}
continue;
} else {
break;
}
continuing {
phi_6777_ = (_e599 + 1i);
}
}
return;
}
fn lfWater_f(d_5: ptr<function, f32>, q_9: ptr<function, vec2<f32>>) {
var param_467: vec2<f32>;
var param_468: f32;
var param_469: vec3<f32>;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: vec2<f32>;
var param_475: f32;
var param_476: f32;
var param_477: f32;
var param_478: vec3<f32>;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: f32;
let _e582 = (*d_5);
if (_e582 < 0.004f) {
let _e585 = (*q_9)[1u];
let _e586 = (_e585 * 26f);
let _e587 = floor(_e586);
let _e588 = (*q_9);
param_467 = (_e588 * vec2<f32>(5f, 16f));
let _e590 = noise_f((&param_467));
let _e593 = (*d_5);
param_468 = _e593;
let _e594 = lfIn_f((&param_468));
param_469 = mix(vec3<f32>(0.17f, 0.31f, 0.46f), vec3<f32>(0.3f, 0.46f, 0.54f), vec3(_e590));
param_470 = _e594;
lfPut_f((&param_469), (&param_470));
let _e596 = (*q_9)[0u];
let _e599 = given.uTravel;
let _e605 = (*q_9)[0u];
let _e614 = given.uOwn[6i];
let _e619 = given.uLow;
let _e623 = (*d_5);
param_471 = (_e623 + 0.006f);
let _e625 = lfIn_f((&param_471));
param_472 = ((fract(((_e586 + (0.5f * sin(((_e596 * 13f) - (_e599 * 0.3f))))) + (0.25f * sin(((_e605 * 31f) + _e587))))) - 0.5f) * 0.03846154f);
param_473 = 0.0012f;
let _e629 = lfLine_f((&param_472), (&param_473));
let _e631 = (*q_9)[0u];
param_474 = vec2<f32>(((_e631 * 7f) - (_e599 * 0.15f)), (_e587 * 3.1f));
let _e637 = noise_f((&param_474));
param_475 = 0.35f;
param_476 = 0.6f;
param_477 = _e637;
let _e638 = lfS_f((&param_475), (&param_476), (&param_477));
param_478 = vec3<f32>(0.72f, 0.79f, 0.8f);
param_479 = (((((1f - (0.5f * max(_e614, 0f))) * (0.6f + (0.4f * _e619))) * _e625) * _e629) * _e638);
lfPut_f((&param_478), (&param_479));
let _e640 = (*d_5);
param_480 = _e640;
param_481 = 0.0013f;
let _e641 = lfLine_f((&param_480), (&param_481));
param_482 = (0.9f * _e641);
lfInk_f((&param_482));
}
return;
}
fn lfGarden_f(p_11: ptr<function, vec2<f32>>, ab_3: ptr<function, vec2<f32>>, n_2: ptr<function, f32>) {
var param_483: f32;
var param_484: f32;
var param_485: f32;
var param_486: f32;
var param_487: f32;
var param_488: f32;
var param_489: f32;
var param_490: f32;
var param_491: f32;
var param_492: f32;
var param_493: f32;
var param_494: vec2<f32>;
var param_495: f32;
var param_496: f32;
var param_497: f32;
var param_498: f32;
var param_499: vec2<f32>;
var param_500: vec2<f32>;
var param_501: f32;
var param_502: f32;
var param_503: f32;
var param_504: vec2<f32>;
var param_505: f32;
var param_506: f32;
var param_507: f32;
var param_508: f32;
var param_509: f32;
var param_510: f32;
var param_511: vec3<f32>;
var param_512: f32;
var q_10: vec2<f32>;
var param_513: vec2<f32>;
var param_514: vec2<f32>;
var param_515: vec2<f32>;
var param_516: vec2<f32>;
var param_517: vec2<f32>;
var param_518: vec2<f32>;
var param_519: f32;
var param_520: vec2<f32>;
var param_521: vec2<f32>;
var param_522: vec2<f32>;
var param_523: f32;
var param_524: vec3<f32>;
var param_525: f32;
var param_526: f32;
var param_527: f32;
var param_528: f32;
var param_529: vec2<f32>;
var param_530: f32;
var param_531: f32;
var param_532: f32;
var param_533: f32;
var param_534: vec3<f32>;
var param_535: f32;
var param_536: f32;
var param_537: f32;
var param_538: f32;
var param_539: f32;
var param_540: f32;
var param_541: f32;
var phi_6799_: i32;
var phi_4912_: bool;
var phi_6800_: i32;
let _e627 = (*n_2);
let _e630 = (*n_2);
let _e635 = given.uOwn[6i];
let _e637 = max(-(_e635), 0f);
let _e640 = (*n_2);
let _e643 = lfSn;
lfC = mix(mix(mix(vec3<f32>(0.6f, 0.6f, 0.4f), vec3<f32>(0.45f, 0.53f, 0.33f), vec3(_e627)), mix(vec3<f32>(0.66f, 0.56f, 0.36f), vec3<f32>(0.56f, 0.47f, 0.29f), vec3(_e630)), vec3(_e637)), mix(vec3<f32>(0.65f, 0.675f, 0.71f), vec3<f32>(0.79f, 0.79f, 0.78f), vec3(_e640)), vec3(_e643));
phi_6799_ = 0i;
loop {
let _e647 = phi_6799_;
if (_e647 < 3i) {
let _e649 = f32(_e647);
let _e656 = (*p_11)[0u];
let _e666 = (*p_11)[0u];
let _e670 = (*p_11)[1u];
let _e671 = (((((0.31f - (0.19f * _e649)) - (0.08f * step(1.5f, _e649))) + (0.035f * sin(((_e656 * (3f + _e649)) + (_e649 * 2f))))) - (select(0.12f, 0.25f, (_e649 < 1.5f)) * _e666)) - _e670);
param_483 = 0.3f;
param_484 = 0.5f;
let _e672 = (*n_2);
param_485 = _e672;
let _e673 = lfS_f((&param_483), (&param_484), (&param_485));
param_486 = 0.16f;
param_487 = -0.02f;
param_488 = _e671;
let _e674 = lfS_f((&param_486), (&param_487), (&param_488));
param_489 = -(_e671);
let _e677 = lfIn_f((&param_489));
let _e681 = lfC;
lfC = (_e681 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.84f, 0.87f, 0.93f), vec3(((_e673 * _e674) * _e677))));
param_490 = _e671;
param_491 = 0.0011f;
let _e684 = lfLine_f((&param_490), (&param_491));
param_492 = ((0.6f * _e673) * _e684);
lfInk_f((&param_492));
continue;
} else {
break;
}
continuing {
phi_6799_ = (_e647 + 1i);
}
}
let _e687 = (*ab_3);
let _e688 = (_e687 - vec2<f32>(0.22f, 0.25f));
let _e690 = given.uPad;
let _e694 = given.uHits;
let _e703 = lfC;
lfC = (_e703 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.12f, 0.96f, 0.72f), vec3((((0.55f + (0.5f * _e690)) + (0.6f * _e694)) / (1f + (14f * dot(_e688, _e688)))))));
let _e706 = (*p_11)[0u];
let _e709 = (*p_11)[0u];
let _e714 = ((-0.05f - (0.45f * _e706)) + (0.05f * sin(((_e709 * 5f) + 0.6f))));
let _e715 = (*p_11)[0u];
let _e723 = given.uOwn[5i];
let _e727 = given.uDrone;
let _e729 = (((0.055f + (0.022f * sin(((_e715 * 3.3f) + 1f)))) + (0.09f * _e723)) + (0.012f * _e727));
let _e731 = (*p_11)[1u];
let _e736 = max(_e635, 0f);
let _e738 = (((abs((_e731 - _e714)) - _e729) * 0.9f) - (1.6f * _e736));
let _e740 = (*p_11)[0u];
let _e741 = (*p_11)[1u];
param_493 = _e738;
param_494 = vec2<f32>(_e740, (_e741 - _e714));
lfWater_f((&param_493), (&param_494));
param_495 = _e738;
let _e745 = lfIn_f((&param_495));
let _e748 = (*p_11)[1u];
param_496 = 0.03f;
param_497 = 0f;
param_498 = ((_e714 + _e729) - _e748);
let _e750 = lfS_f((&param_496), (&param_497), (&param_498));
let _e753 = lfC;
lfC = (_e753 * (1f - (((0.4f * (1f - _e736)) * _e745) * _e750)));
if ((_e635 > 0f) && (_e738 < 0f)) {
let _e758 = (*p_11)[0u];
let _e759 = (*p_11)[1u];
let _e760 = (*p_11)[0u];
param_499 = vec2<f32>(_e758, (_e759 - (0.4f * _e760)));
lfPads_f((&param_499));
}
if (_e635 < 0f) {
let _e765 = (*p_11);
param_500 = ((_e765 * 3.1f) + vec2<f32>(2f, 2f));
let _e768 = noise_f((&param_500));
let _e769 = (*n_2);
param_501 = 0.35f;
param_502 = 0.75f;
param_503 = (_e768 + (0.25f * _e769));
let _e772 = lfS_f((&param_501), (&param_502), (&param_503));
let _e776 = (*p_11);
param_504 = _e776;
param_505 = 0.03f;
param_506 = (_e637 * (0.08f + (0.5f * _e772)));
lfLeaves_f((&param_504), (&param_505), (&param_506));
}
let _e777 = lfSn;
param_507 = -0.02f;
param_508 = 0.01f;
param_509 = _e729;
let _e778 = lfS_f((&param_507), (&param_508), (&param_509));
param_510 = (abs((_e738 - 0.004f)) - 0.005f);
let _e783 = lfIn_f((&param_510));
param_511 = vec3<f32>(0.9f, 0.91f, 0.92f);
param_512 = ((_e777 * _e778) * _e783);
lfPut_f((&param_511), (&param_512));
let _e786 = lfB[0u];
let _e788 = lfA[0u];
let _e791 = lfDet;
let _e794 = ((vec2<f32>(_e786, -(_e788)) / vec2(_e791)) * 0.024f);
let _e795 = (*ab_3);
let _e796 = (_e795 + _e794);
q_10 = _e796;
let _e798 = q_10[0u];
let _e801 = (abs((_e798 - 0.23f)) < 0.12f);
phi_4912_ = _e801;
if _e801 {
let _e803 = q_10[1u];
phi_4912_ = (abs((_e803 - 0.6f)) < 0.4f);
}
let _e808 = phi_4912_;
if _e808 {
phi_6800_ = 0i;
loop {
let _e810 = phi_6800_;
if (_e810 < 4i) {
let _e812 = f32(_e810);
let _e818 = (0.16f + (0.06f * (_e812 - (floor((_e812 / 2f)) * 2f))));
let _e821 = vec2<f32>(_e818, (0.29f + (0.155f * _e812)));
let _e822 = (_e821 + vec2<f32>(0.068f, 0.175f));
param_513 = _e796;
param_514 = _e821;
param_515 = _e822;
let _e823 = lfBox_f((&param_513), (&param_514), (&param_515));
let _e824 = lfDet;
let _e825 = (_e823 * _e824);
let _e826 = (*ab_3);
param_516 = _e826;
param_517 = _e821;
param_518 = _e822;
let _e827 = lfBox_f((&param_516), (&param_517), (&param_518));
let _e828 = lfDet;
param_519 = ((_e827 * _e828) - 0.004f);
let _e831 = lfIn_f((&param_519));
let _e834 = lfC;
lfC = (_e834 * (1f - (0.45f * _e831)));
param_520 = (_e796 - (_e794 * 0.4f));
param_521 = _e821;
param_522 = _e822;
let _e838 = lfBox_f((&param_520), (&param_521), (&param_522));
let _e839 = lfDet;
param_523 = (_e838 * _e839);
let _e841 = lfIn_f((&param_523));
param_524 = vec3<f32>(0.14f, 0.09f, 0.08f);
param_525 = _e841;
lfPut_f((&param_524), (&param_525));
let _e842 = lfSn;
param_526 = 0f;
param_527 = -0.012f;
param_528 = _e825;
let _e843 = lfS_f((&param_526), (&param_527), (&param_528));
param_529 = (_e796 * 30f);
let _e846 = noise_f((&param_529));
param_530 = 0.25f;
param_531 = 0.4f;
param_532 = _e846;
let _e847 = lfS_f((&param_530), (&param_531), (&param_532));
param_533 = _e825;
let _e851 = lfIn_f((&param_533));
param_534 = mix(vec3<f32>(0.55f, 0.42f, 0.29f), vec3<f32>(0.9f, 0.91f, 0.92f), vec3(((_e842 * _e843) * _e847)));
param_535 = _e851;
lfPut_f((&param_534), (&param_535));
param_536 = _e825;
param_537 = 0.0013f;
let _e852 = lfLine_f((&param_536), (&param_537));
param_538 = _e825;
let _e853 = lfIn_f((&param_538));
let _e855 = q_10[0u];
let _e860 = lfDet;
param_539 = ((abs(((_e855 - _e818) - 0.034f)) - 0.0115f) * _e860);
param_540 = 0.0008f;
let _e862 = lfLine_f((&param_539), (&param_540));
param_541 = max(_e852, ((0.6f * _e853) * _e862));
lfInk_f((&param_541));
continue;
} else {
break;
}
continuing {
phi_6800_ = (_e810 + 1i);
}
}
}
return;
}
fn lfCloud_f(p_12: ptr<function, vec2<f32>>, open: ptr<function, f32>, few: ptr<function, bool>) -> f32 {
var b_3: vec4<f32>;
var param_542: f32;
var param_543: f32;
var param_544: f32;
var phi_6772_: f32;
var phi_6771_: i32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
let _e573 = given.uTime;
let _e579 = given.uRes[0u];
let _e583 = given.uRes[1u];
let _e588 = given.uSpace;
let _e593 = given.uOwn[1i];
let _e597 = given.uCue;
let _e602 = (*open);
(*open) = (_e602 + (((0.25f * (_e588 - 0.5f)) - (1.2f * _e593)) + ((4f * _e597) * (1f - _e597))));
let _e604 = (*open);
let _e608 = (*open);
let _e611 = (*open);
let _e615 = (*p_12)[1u];
(*p_12)[1u] = (_e615 / (1f + (0.1f * _e611)));
phi_6772_ = 1f;
phi_6771_ = 0i;
loop {
let _e618 = phi_6772_;
let _e620 = phi_6771_;
local_9 = _e618;
local_10 = _e618;
let _e621 = (*few);
if (_e620 < select(11i, 8i, _e621)) {
let _e625 = table_1[_e620];
b_3 = _e625;
let _e627 = b_3[0u];
let _e629 = b_3[1u];
let _e643 = (*p_12)[0u];
let _e648 = (*p_12)[1u];
let _e650 = b_3[2u];
let _e655 = b_3[3u];
let _e657 = (length(vec2<f32>(max(((_e627 * (((_e629 * min(1f, (0.55f + ((0.2f * _e579) / _e583)))) + ((0.05f * sin((_e573 * 0.031f))) * f32(((_e620 - (i32(floor((f32(_e620) / f32(3i)))) * 3i)) - 1i)))) - _e643)) + ((0.62f * _e608) - 0.28f)), 0f), (_e648 - _e650))) - (_e655 * clamp((1.45f - (0.38f * _e604)), 0.4f, 2.2f)));
let _e661 = max((0.05f - abs((_e618 - _e657))), 0f);
local_11 = (min(_e618, _e657) - ((_e661 * _e661) * 5f));
continue;
} else {
break;
}
continuing {
let _e686 = local_11;
phi_6772_ = _e686;
phi_6771_ = (_e620 + 1i);
}
}
let _e668 = (*p_12)[0u];
let _e670 = (*p_12)[1u];
param_542 = -0.04f;
param_543 = -0.01f;
let _e678 = local_9;
param_544 = _e678;
let _e679 = lfS_f((&param_542), (&param_543), (&param_544));
let _e682 = local_10;
return (_e682 - (((0.011f * abs(sin(((_e668 * 24f) + (9f * _e670))))) - 0.004f) * _e679));
}
fn rot_f(a_5: ptr<function, f32>) -> mat2x2<f32> {
let _e565 = (*a_5);
let _e566 = cos(_e565);
let _e567 = (*a_5);
let _e568 = sin(_e567);
return mat2x2<f32>(vec2<f32>(_e566, -(_e568)), vec2<f32>(_e568, _e566));
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var at: vec2<f32>;
var param_545: f32;
var param_546: vec2<f32>;
var param_547: vec2<f32>;
var param_548: f32;
var param_549: f32;
var param_550: f32;
var hp: vec2<f32>;
var param_551: f32;
var param_552: f32;
var param_553: f32;
var param_554: vec2<f32>;
var param_555: f32;
var param_556: bool;
var ab_4: vec2<f32>;
var param_557: vec2<f32>;
var param_558: vec2<f32>;
var param_559: f32;
var param_560: f32;
var param_561: f32;
var param_562: f32;
var param_563: f32;
var param_564: vec2<f32>;
var param_565: vec2<f32>;
var param_566: vec2<f32>;
var param_567: vec2<f32>;
var param_568: f32;
var param_569: f32;
var param_570: f32;
var param_571: vec2<f32>;
var param_572: f32;
var param_573: f32;
var param_574: vec2<f32>;
var param_575: vec2<f32>;
var param_576: vec2<f32>;
var param_577: f32;
var param_578: f32;
var param_579: f32;
var param_580: f32;
var param_581: vec2<f32>;
var param_582: f32;
var param_583: f32;
var param_584: f32;
var param_585: f32;
var param_586: vec2<f32>;
var param_587: f32;
var param_588: f32;
var param_589: f32;
var param_590: f32;
var q_11: vec2<f32>;
var param_591: vec2<f32>;
var param_592: f32;
var param_593: f32;
var param_594: f32;
var param_595: f32;
var param_596: f32;
var param_597: f32;
var param_598: f32;
var param_599: f32;
var param_600: f32;
var param_601: f32;
var param_602: vec2<f32>;
var param_603: f32;
var param_604: f32;
var param_605: f32;
var param_606: f32;
var param_607: vec3<f32>;
var param_608: f32;
var param_609: f32;
var param_610: f32;
var param_611: f32;
var fq: vec2<f32>;
var fh: vec2<f32>;
var param_612: vec2<f32>;
var param_613: f32;
var param_614: f32;
var param_615: f32;
var param_616: f32;
var param_617: f32;
var param_618: vec3<f32>;
var param_619: f32;
var h_4: vec2<f32>;
var param_620: vec2<f32>;
var param_621: f32;
var param_622: f32;
var param_623: f32;
var param_624: f32;
var param_625: vec3<f32>;
var param_626: f32;
var param_627: f32;
var param_628: f32;
var param_629: f32;
var param_630: f32;
var param_631: f32;
var param_632: f32;
var param_633: f32;
var param_634: f32;
var param_635: f32;
var sc: vec2<f32>;
var m_1: vec4<f32>;
var param_636: vec2<f32>;
var phi_6801_: f32;
var phi_6802_: vec2<f32>;
var phi_6803_: f32;
var phi_5342_: bool;
var phi_5343_: bool;
var phi_5477_: bool;
var phi_5544_: bool;
var phi_5550_: bool;
var phi_5565_: bool;
var phi_5568_: bool;
var phi_5582_: bool;
var phi_5583_: bool;
var phi_6804_: i32;
let _e667 = given.uVar;
let _e668 = (_e667 > 0.5f);
let _e669 = (*p_13);
at = _e669;
param_545 = 0.6f;
let _e670 = rot_f((&param_545));
let _e671 = (*p_13);
let _e672 = (_e670 * _e671);
param_546 = ((_e672 * 5f) + vec2<f32>(3f, 3f));
let _e675 = noise_f((&param_546));
param_547 = (_e672 * 92f);
let _e677 = noise_f((&param_547));
param_548 = 0.2f;
param_549 = 0.45f;
param_550 = _e677;
let _e678 = lfS_f((&param_548), (&param_549), (&param_550));
lfDry = (0.6f + (0.4f * _e678));
let _e683 = given.uOwn[0i];
lfNt = max(_e683, 0f);
let _e685 = -(_e683);
lfSp = max(_e685, 0f);
if _e668 {
let _e687 = lfSp;
let _e691 = given.uOwn[6i];
phi_6801_ = ((1f - _e687) * (1f - max(-(_e691), 0f)));
} else {
phi_6801_ = 0f;
}
let _e697 = phi_6801_;
lfSn = _e697;
let _e701 = given.uOwn[2i];
let _e702 = (0.25f * _e701);
let _e706 = ((select(1.18f, 1f, _e668) * (1f + _e702)) / (1f - _e702));
let _e709 = given.uOwn[3i];
lfA = normalize(vec2<f32>(-1f, (-0.51f - (0.26f * _e709))));
lfB = normalize(vec2<f32>(1f, (-0.288f - (0.09f * _e709))));
let _e719 = lfA[0u];
lfCa = -(_e719);
let _e722 = lfB[0u];
lfCb = _e722;
let _e723 = lfCa;
let _e725 = lfB[1u];
let _e729 = lfA[1u];
let _e730 = lfCb;
lfDet = ((_e723 * -(_e725)) - (_e729 * _e730));
let _e733 = lfDet;
lfH = (0.175f * _e733);
let _e735 = lfH;
let _e739 = given.uOwn[5i];
lfHp = mix((_e735 + 0.002f), -0.01f, max(-(_e739), 0f));
let _e743 = (_e675 - 0.5f);
let _e745 = (*p_13);
(*p_13) = (_e745 + vec2((0.004f * _e743)));
let _e748 = (*p_13);
let _e749 = vec2(_e706);
let _e750 = (_e748 / _e749);
if _e668 {
phi_6802_ = ((_e750 - vec2<f32>(0.42f, 0.18f)) * vec2<f32>(-1f, 1f));
} else {
let _e753 = (*p_13);
let _e756 = lfA;
let _e759 = given.uTravel;
phi_6802_ = (((_e753 - vec2<f32>(0.2f, -0.03f)) / _e749) - ((_e756 * 0.05f) * sin((_e759 * 0.04f))));
}
let _e765 = phi_6802_;
hp = _e765;
lfC = (vec3<f32>(0.71f, 0.61f, 0.44f) * (0.92f + (0.12f * _e675)));
lfK = 0f;
lfT = 0f;
param_551 = 0.7f;
param_552 = 0.74f;
param_553 = (0.5f * (_e677 + _e675));
let _e773 = lfS_f((&param_551), (&param_552), (&param_553));
let _e775 = given.uLevel;
let _e778 = given.uDrone;
param_554 = _e669;
param_555 = ((0.45f * (_e775 + _e778)) + select(0f, 0.3f, _e668));
param_556 = _e668;
let _e784 = lfCloud_f((&param_554), (&param_555), (&param_556));
let _e787 = clamp((1f - (25f * _e784)), 0f, 1f);
if (_e784 > -0.005f) {
let _e791 = given.uRes[1u];
lfPp = ((_e791 * _e706) * 0.9090909f);
let _e794 = lfPp;
lfPx = (1f / _e794);
let _e797 = hp[0u];
let _e798 = lfB[1u];
let _e801 = hp[1u];
let _e802 = lfB[0u];
let _e805 = lfA[0u];
let _e806 = hp[1u];
let _e808 = lfA[1u];
let _e809 = hp[0u];
let _e813 = lfDet;
ab_4 = (vec2<f32>(((_e797 * _e798) - (_e801 * _e802)), ((_e805 * _e806) - (_e808 * _e809))) / vec2(_e813));
if _e668 {
param_557 = _e750;
let _e816 = ab_4;
param_558 = _e816;
param_559 = _e675;
lfGarden_f((&param_557), (&param_558), (&param_559));
}
let _e819 = given.uOwn[7i];
if (_e819 > 0f) {
let _e822 = (1f - max(_e819, 0f));
let _e824 = (1.5f + (4f * _e822));
let _e826 = ab_4[1u];
let _e831 = floor((((_e826 + 0.95f) + (_e822 * 1.6f)) / _e824));
phi_6803_ = _e831;
if _e668 {
phi_6803_ = min(_e831, 0f);
}
let _e834 = phi_6803_;
let _e835 = (_e834 * _e824);
let _e836 = ab_4[1u];
ab_4[1u] = (_e836 - _e835);
let _e838 = lfB;
let _e840 = hp;
let _e842 = (_e834 * 0.47f);
let _e844 = ab_4[0u];
ab_4[0u] = (_e844 + _e842);
let _e846 = lfA;
hp = ((_e840 - (_e838 * _e835)) + (_e846 * _e842));
}
let _e849 = !(_e668);
phi_5343_ = _e849;
if _e849 {
let _e851 = ab_4[1u];
let _e852 = (_e851 > 0.2f);
phi_5342_ = _e852;
if !(_e852) {
let _e854 = ab_4[1u];
phi_5342_ = (_e854 < -0.7f);
}
let _e857 = phi_5342_;
phi_5343_ = _e857;
}
let _e859 = phi_5343_;
if _e859 {
param_560 = 0.3f;
param_561 = 0.85f;
param_562 = (_e675 + (0.35f * (_e677 - 0.5f)));
let _e863 = lfS_f((&param_560), (&param_561), (&param_562));
let _e866 = lfC;
lfC = (_e866 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.82f, 0.9f, 0.7f), vec3(_e863)));
let _e869 = ab_4[1u];
let _e871 = ab_4[0u];
let _e875 = (_e869 - (0.05f * sin((_e871 * 5f))));
let _e884 = ab_4[0u];
let _e889 = lfDet;
let _e893 = given.uOwn[6i];
let _e897 = ab_4[0u];
param_563 = (((((abs(((_e875 - 0.5f) + (0.12f * max(_e819, 0f)))) - 0.05f) - (0.07f * _e739)) - (0.015f * sin((_e884 * 9f)))) * _e889) - (2f * max(_e893, 0f)));
param_564 = vec2<f32>(_e897, _e875);
lfWater_f((&param_563), (&param_564));
if (_e893 > 0f) {
let _e900 = ab_4;
param_565 = (_e900 * vec2<f32>(0.9f, 0.8f));
lfPads_f((&param_565));
}
param_566 = _e750;
lfGrass_f((&param_566));
if (_e893 < 0f) {
param_567 = ((_e750 * 3.1f) + vec2<f32>(2f, 2f));
let _e907 = noise_f((&param_567));
param_568 = 0.35f;
param_569 = 0.75f;
param_570 = (_e907 + (0.25f * _e675));
let _e910 = lfS_f((&param_568), (&param_569), (&param_570));
param_571 = _e750;
param_572 = 0.034f;
param_573 = (max(-(_e893), 0f) * (0.1f + (0.55f * _e910)));
lfLeaves_f((&param_571), (&param_572), (&param_573));
}
}
let _e915 = ab_4[1u];
if (_e915 < 0.32f) {
let _e917 = hp;
param_574 = _e917;
let _e918 = ab_4;
param_575 = _e918;
lfHouse_f((&param_574), (&param_575));
}
if (_e819 < 0f) {
let _e922 = (max(-(_e819), 0f) - 1f);
let _e923 = (1.4f * _e922);
let _e924 = ab_4[1u];
let _e925 = (_e924 < 0.3f);
phi_5477_ = _e925;
if _e925 {
let _e926 = ab_4[1u];
phi_5477_ = (_e926 > -1.8f);
}
let _e929 = phi_5477_;
if _e929 {
let _e932 = hp;
param_576 = _e932;
param_577 = (-0.79f + _e923);
param_578 = (-0.29f + _e923);
param_579 = -4f;
param_580 = 4f;
lfRoof_f((&param_576), (&param_577), (&param_578), (&param_579), (&param_580));
let _e933 = (_e922 * 2.1f);
let _e934 = (-0.41f + _e933);
let _e935 = (0.1f + _e933);
let _e937 = hp;
param_581 = _e937;
param_582 = _e934;
param_583 = _e935;
param_584 = select(0.5f, 0.4f, _e668);
param_585 = 4f;
lfRoof_f((&param_581), (&param_582), (&param_583), (&param_584), (&param_585));
let _e939 = hp;
param_586 = _e939;
param_587 = _e934;
param_588 = _e935;
param_589 = -4f;
param_590 = select(-0.5f, -0.3f, _e668);
lfRoof_f((&param_586), (&param_587), (&param_588), (&param_589), (&param_590));
}
}
let _e942 = given.uRes[0u];
let _e947 = (_e750 + vec2<f32>(min(0.66f, ((0.34f * _e942) / _e791)), 0.48f));
q_11 = _e947;
phi_5544_ = _e668;
if _e668 {
let _e949 = q_11[0u];
phi_5544_ = (_e949 > -0.32f);
}
let _e952 = phi_5544_;
phi_5550_ = _e952;
if _e952 {
let _e954 = q_11[0u];
phi_5550_ = (_e954 < 0.56f);
}
let _e957 = phi_5550_;
phi_5568_ = _e957;
if _e957 {
let _e959 = q_11[1u];
let _e961 = q_11[0u];
let _e962 = (_e961 < -0.12f);
phi_5565_ = _e962;
if !(_e962) {
let _e964 = q_11[0u];
phi_5565_ = (_e964 > 0.2f);
}
let _e967 = phi_5565_;
phi_5568_ = (_e959 < select(0.72f, 0.6f, _e967));
}
let _e971 = phi_5568_;
phi_5583_ = _e971;
if _e971 {
let _e973 = q_11[1u];
let _e974 = (_e973 > 0.12f);
phi_5582_ = _e974;
if !(_e974) {
let _e977 = q_11[0u];
phi_5582_ = (abs((_e977 - 0.04f)) < 0.16f);
}
let _e982 = phi_5582_;
phi_5583_ = _e982;
}
let _e984 = phi_5583_;
if _e984 {
param_591 = _e947;
lfPlum_f((&param_591));
}
let _e985 = lfC;
let _e988 = (0.5f * _e773);
let _e989 = lfT;
let _e995 = given.uOwn[6i];
let _e1000 = lfSp;
lfC = mix(_e985, select(vec3<f32>(0.639f, 0.549f, 0.396f), vec3<f32>(0.7f, 0.69f, 0.66f), vec3(_e668)), vec3(((_e988 * (1f - (0.6f * _e989))) * (1f - (0.8f * max(max(max(_e995, 0f), max(-(_e995), 0f)), _e1000))))));
let _e1008 = lfK;
lfK = (_e1008 * (1f - _e988));
let _e1016 = lfC;
lfC = (_e1016 * ((0.96f + (0.08f * _e677)) * (1f - ((0.35f * _e787) * _e787))));
let _e1018 = lfNt;
let _e1020 = lfC[0u];
let _e1022 = lfC[2u];
param_592 = 0.95f;
param_593 = 0.5f;
param_594 = ((_e1020 - (0.3f * _e1022)) + 0.1f);
let _e1026 = lfS_f((&param_592), (&param_593), (&param_594));
let _e1030 = lfC;
lfC = (_e1030 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.46f, 0.62f), vec3((_e1018 * _e1026))));
}
let _e1034 = given.uRes[1u];
lfPp = (_e1034 * 0.9090909f);
let _e1036 = lfPp;
lfPx = (1f / _e1036);
param_595 = _e784;
let _e1038 = lfIn_f((&param_595));
param_596 = 0.16f;
param_597 = 0f;
param_598 = abs(_e784);
let _e1040 = lfS_f((&param_596), (&param_597), (&param_598));
let _e1043 = at[1u];
param_599 = 0.2f;
param_600 = 0.5f;
param_601 = abs(_e1043);
let _e1045 = lfS_f((&param_599), (&param_600), (&param_601));
let _e1047 = ((0.8f * _e1040) + (0.25f * _e1045));
if (_e784 < 0.004f) {
param_602 = floor((_e669 * vec2<f32>(9.090909f, 9.090909f)));
let _e1051 = hash21_f((&param_602));
param_603 = 0.61f;
param_604 = 0.65f;
param_605 = (0.5f * (_e675 + _e677));
let _e1062 = lfS_f((&param_603), (&param_604), (&param_605));
param_606 = (abs((_e784 + 0.0075f)) - 0.002f);
let _e1069 = lfIn_f((&param_606));
let _e1072 = mix(mix((vec3<f32>(0.77f, 0.63f, 0.36f) * (((0.95f + (0.07f * _e1051)) + (0.14f * _e743)) + (0.08f * (_e677 - 0.5f)))), vec3<f32>(0.57f, 0.37f, 0.22f), vec3((0.7f * _e1062))), vec3<f32>(0.94f, 0.84f, 0.59f), vec3((0.65f * _e1069)));
let _e1075 = lfNt;
let _e1082 = given.uCue;
param_607 = (mix(_e1072, (vec3<f32>(0.82f, 0.88f, 1f) * dot(_e1072, vec3<f32>(0.36f, 0.36f, 0.36f))), vec3((0.75f * _e1075))) * ((1f + (0.08f * _e778)) + (0.12f * _e1082)));
param_608 = _e1038;
lfPut_f((&param_607), (&param_608));
param_609 = _e784;
param_610 = 0.0011f;
let _e1086 = lfLine_f((&param_609), (&param_610));
param_611 = (0.8f * _e1086);
lfInk_f((&param_611));
}
if (_e1047 > 0.05f) {
let _e1089 = (_e669 * vec2<f32>(45.454544f, 45.454544f));
fq = _e1089;
param_612 = (floor(_e1089) + vec2<f32>(11f, 11f));
let _e1092 = hash22_f((&param_612));
fh = _e1092;
let _e1094 = given.uKeys;
let _e1099 = fh[0u];
let _e1101 = fh[0u];
param_613 = 0f;
param_614 = 0.15f;
param_615 = ((((0.12f + (0.5f * _e1094)) * _e1047) - ((0.35f * _e1099) * _e1101)) - 0.02f);
let _e1105 = lfS_f((&param_613), (&param_614), (&param_615));
let _e1106 = (0.16f * _e1105);
let _e1108 = fh[1u];
param_616 = (_e1108 * 6f);
let _e1110 = rot_f((&param_616));
let _e1111 = fq;
fq = abs((_e1110 * ((fract(_e1111) - (_e1092 * 0.5f)) - vec2<f32>(0.25f, 0.25f))));
if (_e1106 > 0.003f) {
let _e1120 = fq[0u];
let _e1122 = fq[1u];
param_617 = ((max(_e1120, _e1122) - _e1106) * 0.022f);
let _e1126 = lfIn_f((&param_617));
param_618 = vec3<f32>(0.97f, 0.87f, 0.6f);
param_619 = _e1126;
lfPut_f((&param_618), (&param_619));
}
}
if _e668 {
let _e1129 = given.uTime;
let _e1131 = at[1u];
let _e1138 = (vec2<f32>(0.11f, 0.42f) * _e1129);
let _e1143 = (((_e669 * vec2<f32>(18.181818f, 18.181818f)) + vec2<f32>((0.3f * sin(((_e1129 * 0.3f) + (_e1131 * 5f)))), 0f)) + (_e1138 - (floor((_e1138 / vec2<f32>(1000f, 1000f))) * vec2<f32>(1000f, 1000f))));
let _e1144 = floor(_e1143);
param_620 = (_e1144 - (floor((_e1144 / vec2<f32>(1000f, 1000f))) * vec2<f32>(1000f, 1000f)));
let _e1149 = hash22_f((&param_620));
h_4 = _e1149;
let _e1150 = lfSn;
let _e1159 = h_4[0u];
let _e1161 = h_4[0u];
param_621 = (((length((((_e1143 - _e1144) - vec2<f32>(0.25f, 0.25f)) - (_e1149 * 0.5f))) * 0.055f) - 0.0014f) - ((0.0026f * _e1159) * _e1161));
let _e1164 = lfIn_f((&param_621));
let _e1167 = given.uTexture;
let _e1171 = h_4[1u];
param_622 = 0f;
param_623 = 0.3f;
param_624 = ((0.45f + (0.6f * _e1167)) - _e1171);
let _e1173 = lfS_f((&param_622), (&param_623), (&param_624));
param_625 = vec3<f32>(0.96f, 0.96f, 0.96f);
param_626 = ((_e1150 * _e1164) * _e1173);
lfPut_f((&param_625), (&param_626));
}
let _e1175 = lfC;
let _e1176 = lfC;
let _e1179 = lfSp;
lfC = mix(_e1175, (mix(_e1176, vec3<f32>(0.93f, 0.87f, 0.82f), vec3<f32>(0.25f, 0.25f, 0.25f)) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e1179));
let _e1184 = given.uOwn[4i];
if (_e1184 != 0f) {
let _e1186 = lfC;
let _e1187 = dot(_e1186, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e1188 = lfK;
let _e1190 = clamp((1.5f * _e1188), 0f, 1f);
param_627 = 0.3f;
param_628 = 0.12f;
param_629 = _e1187;
let _e1195 = lfS_f((&param_627), (&param_628), (&param_629));
let _e1211 = lfC;
let _e1212 = lfC;
let _e1213 = lfT;
param_630 = 0f;
param_631 = 0.9f;
param_632 = -(_e1184);
let _e1218 = lfS_f((&param_630), (&param_631), (&param_632));
lfC = mix(_e1211, mix(mix((vec3<f32>(0.9f, 0.87f, 0.8f) * (0.88f + (0.16f * _e1187))), vec3<f32>(0.14f, 0.12f, 0.11f), vec3(max((0.95f * _e1190), (0.75f * _e1195)))), _e1212, vec3((0.9f * _e1213))), vec3(_e1218));
let _e1221 = lfC;
let _e1222 = lfC;
let _e1223 = lfT;
param_633 = 0f;
param_634 = 0.9f;
param_635 = _e1184;
let _e1227 = lfS_f((&param_633), (&param_634), (&param_635));
lfC = mix(_e1221, mix(mix((vec3<f32>(0.045f, 0.06f, 0.13f) + (((vec3<f32>(0.13f, 0.15f, 0.2f) * _e1187) * _e1187) * 1.5f)), vec3<f32>(0.93f, 0.76f, 0.42f), vec3(max(_e1190, (((0.4f * _e1038) * _e677) * (0.5f + _e675))))), _e1222, vec3((0.6f * _e1223))), vec3(_e1227));
}
let _e1234 = given.uOwn[6i];
let _e1235 = max(max(_e685, abs(_e1184)), _e1234);
if (_e1235 > 0f) {
let _e1238 = gl_FragCoord_1[0u];
let _e1240 = gl_FragCoord_1[1u];
let _e1242 = gl_FragCoord_1;
let _e1249 = given.uRes;
let _e1253 = ((vec4<f32>(_e1238, (_e1034 - _e1240), _e1242.z, _e1242.w).xy - (_e1249 * 0.5f)) / vec2(_e1034));
sc = _e1253;
let _e1256 = sc[0u];
let _e1260 = sc[1u];
m_1 = vec4<f32>(0f, 0f, 0f, 0f);
phi_6804_ = -2i;
loop {
let _e1268 = phi_6804_;
if (_e1268 < 3i) {
param_636 = ((vec2<f32>((0.5f + (0.5f * _e1256)), (0.5f - (0.95f * _e1260))) + vec2((0.1f * _e743))) + (vec2<f32>(0.022f, 0.012f) * f32(_e1268)));
let _e1273 = piece_f((&param_636));
let _e1275 = m_1;
m_1 = (_e1275 + (_e1273 * 0.2f));
continue;
} else {
break;
}
continuing {
phi_6804_ = (_e1268 + 1i);
}
}
let _e1278 = lfC;
let _e1279 = dot(_e1278, vec3<f32>(0.33f, 0.33f, 0.33f));
let _e1281 = m_1[3u];
let _e1285 = lfT;
let _e1296 = given.uHits;
let _e1299 = (((length((_e1253 - vec2<f32>(0.12f, -0.06f))) + (0.07f * _e743)) - 0.06f) - (0.34f * (1f - _e1296)));
let _e1300 = m_1;
let _e1302 = m_1[3u];
let _e1305 = (_e1300.xyz / vec3(max(_e1302, 0.02f)));
let _e1308 = given.uKind[4i];
let _e1309 = lfC;
let _e1310 = lfC;
lfC = mix(_e1309, ((_e1310 * ((_e1305 * 0.9f) + vec3<f32>(0.25f, 0.25f, 0.25f))) + ((_e1305 * 0.12f) * (1f - _e1279))), vec3((0.62f * (((_e1235 * clamp((1.6f * _e1281), 0f, 1f)) * (1f - (0.7f * _e1285))) * (0.7f + (0.5f * _e675))))));
let _e1321 = lfC;
let _e1327 = max(_e1299, 0f);
let _e1335 = lfT;
lfC = mix(_e1321, (_e1308 * (0.3f + (0.75f * _e1279))), vec3(((((0.6f * _e1235) * _e1296) * exp((((-90f * _e1327) * _e1327) - ((14f * _e1299) * _e1299)))) * (1f - (0.5f * _e1335)))));
}
let _e1341 = lfC;
let _e1343 = given.uTone;
return (_e1341 * (0.94f + (0.12f * _e1343)));
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_637: f32;
var phi_6805_: f32;
let _e568 = given.uStand[0u];
param_637 = _e568;
let _e569 = rot_f((&param_637));
let _e570 = (*p_14);
(*p_14) = (_e569 * _e570);
let _e574 = given.uBend[0u];
if (_e574 > 1.5f) {
let _e576 = (6.2831855f / _e574);
let _e577 = (*p_14);
let _e578 = length(_e577);
if (_e578 > 0.00001f) {
let _e581 = (*p_14)[1u];
let _e583 = (*p_14)[0u];
phi_6805_ = atan2(_e581, _e583);
} else {
phi_6805_ = 0f;
}
let _e586 = phi_6805_;
let _e593 = abs(((_e586 - (floor((_e586 / _e576)) * _e576)) - (3.1415927f / _e574)));
(*p_14) = (vec2<f32>(cos(_e593), sin(_e593)) * _e578);
}
let _e600 = given.uBend[1u];
let _e602 = (*p_14);
let _e603 = (*p_14);
let _e608 = (*p_14);
(*p_14) = (_e608 * max(0.2f, (1f + ((0.55f * _e600) * dot(_e602, _e603)))));
let _e612 = given.uBend[2u];
let _e615 = (*p_14)[1u];
let _e618 = given.uTime;
let _e622 = (*p_14)[1u];
let _e630 = (*p_14)[0u];
let _e635 = (*p_14)[0u];
let _e644 = (*p_14);
(*p_14) = (_e644 + (vec2<f32>((sin(((_e615 * 9f) + (_e618 * 0.53f))) + (0.6f * sin(((_e622 * 21f) - (_e618 * 0.71f))))), (sin(((_e630 * 8f) - (_e618 * 0.47f))) + (0.6f * sin(((_e635 * 19f) + (_e618 * 0.67f)))))) * (0.02f * _e612)));
let _e646 = (*p_14);
let _e649 = given.uStand[3u];
let _e653 = given.uStand;
return ((_e646 / vec2(_e649)) + _e653.yz);
}
fn main_1() {
var param_638: vec2<f32>;
var param_639: vec2<f32>;
var param_640: vec3<f32>;
var param_641: vec2<f32>;
var param_642: vec3<f32>;
var param_643: f32;
var param_644: vec3<f32>;
var param_645: vec2<f32>;
var phi_6756_: vec2<f32>;
var phi_6757_: vec3<f32>;
let _e573 = gl_FragCoord_1[0u];
let _e576 = given.uRes[1u];
let _e578 = gl_FragCoord_1[1u];
let _e580 = gl_FragCoord_1;
let _e585 = vec4<f32>(_e573, (_e576 - _e578), _e580.z, _e580.w).xy;
let _e587 = given.uRes;
let _e591 = ((_e585 - (_e587 * 0.5f)) / vec2(_e576));
let _e593 = given.uSize;
let _e596 = (_e591 / vec2((0.5f + _e593)));
let _e598 = given.uWorld;
let _e599 = (_e598 > 0.5f);
phi_6756_ = _e596;
if _e599 {
param_638 = _e596;
let _e600 = worldStand_f((&param_638));
phi_6756_ = _e600;
}
let _e602 = phi_6756_;
param_639 = _e602;
let _e603 = render_f((&param_639));
let _e604 = max(_e603, vec3<f32>(0f, 0f, 0f));
phi_6757_ = _e604;
if _e599 {
param_640 = _e604;
param_641 = _e591;
let _e605 = worldColour_f((&param_640), (&param_641));
phi_6757_ = _e605;
}
let _e607 = phi_6757_;
param_642 = _e607;
let _e609 = given.uHue;
param_643 = _e609;
let _e610 = hueShift_f((&param_642), (&param_643));
param_644 = _e610;
let _e611 = grade_f((&param_644));
let _e613 = given.uTime;
param_645 = (_e585 + vec2((fract(_e613) * 91.7f)));
let _e618 = hash21_f((&param_645));
let _e623 = clamp((_e611 + vec3(((_e618 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e623.x, _e623.y, _e623.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
