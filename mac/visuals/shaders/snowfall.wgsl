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
var<private> snPx: f32;
var<private> snCol: vec3<f32>;
var<private> snT: f32;
var<private> snZ: f32;
var<private> snB: f32;
var<private> snDr: f32;
var<private> snBare: f32;
var<private> snLf: f32;
var<private> snHaze: vec3<f32>;
var<private> snDay: f32;
var<private> snNi: f32;
var<private> snFire: vec3<f32>;
var<private> snE: f32;
var<private> snTall: f32;
var<private> snAway: f32;
var<private> snTop: vec3<f32>;
var<private> snVp: vec2<f32>;
var<private> snWet: f32;
var<private> snGr: vec3<f32>;
var<private> wdSnow: vec3<f32>;
var<private> wdMist: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e593 = (*p);
(*p) = fract((_e593 * vec2<f32>(105.354f, 406.228f)));
let _e596 = (*p);
let _e597 = (*p);
let _e600 = (*p);
(*p) = (_e600 + vec2(dot(_e596, (_e597 + vec2<f32>(47.04f, 47.04f)))));
let _e604 = (*p)[0u];
let _e606 = (*p)[1u];
return fract((_e604 * _e606));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e593 = (*c);
let _e601 = (*c)[2u];
let _e605 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e593.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e605)) * _e601);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e595 = (*c_1);
let _e600 = (*c_1);
let _e606 = (*c_1)[2u];
let _e608 = (*c_1)[1u];
let _e611 = mix(vec4<f32>(_e595.z, _e595.y, -1f, 0.6666667f), vec4<f32>(_e600.y, _e600.z, 0f, -0.33333334f), vec4(step(_e606, _e608)));
q = _e611;
let _e614 = (*c_1)[0u];
let _e619 = (*c_1)[0u];
let _e624 = q[0u];
let _e625 = (*c_1)[0u];
r = mix(vec4<f32>(_e611.x, _e611.y, _e611.w, _e614), vec4<f32>(_e619, _e611.y, _e611.z, _e611.x), vec4(step(_e624, _e625)));
let _e630 = r[0u];
let _e632 = r[3u];
let _e634 = r[1u];
let _e636 = (_e630 - min(_e632, _e634));
let _e638 = r[2u];
let _e639 = r[3u];
let _e640 = r[1u];
let _e647 = r[0u];
let _e650 = r[0u];
return vec3<f32>(abs((_e638 + ((_e639 - _e640) / ((6f * _e636) + 0.000001f)))), (_e636 / (_e647 + 0.000001f)), _e650);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7608_: bool;
let _e597 = given.uCalm;
let _e598 = (_e597 <= 0f);
phi_7608_ = _e598;
if _e598 {
let _e600 = given.uPull;
phi_7608_ = (_e600 <= 0f);
}
let _e603 = phi_7608_;
if _e603 {
let _e604 = (*c_2);
return _e604;
}
let _e605 = (*c_2);
param = _e605;
let _e606 = gradeToHsv_f((&param));
h = _e606;
let _e608 = given.uArcMid;
let _e610 = given.uArcWide;
let _e612 = h[0u];
let _e620 = h[1u];
let _e623 = h[2u];
param_1 = vec3<f32>(fract((_e608 + (_e610 * sin((6.2831855f * (_e612 - 0.32f)))))), (_e620 * 0.9f), _e623);
let _e625 = gradeToRgb_f((&param_1));
let _e626 = (*c_2);
let _e628 = given.uPull;
(*c_2) = mix(_e626, _e625, vec3(_e628));
let _e631 = (*c_2);
let _e633 = (*c_2);
(*c_2) = mix(_e633, vec3(dot(_e631, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e597));
let _e637 = min(_e597, 0.5f);
let _e638 = (*c_2);
return ((_e638 * (1f - (0.2f * _e637))) + vec3((0.024f * _e637)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e594 = (*turn);
let _e595 = (_e594 * 6.2831855f);
let _e596 = cos(_e595);
let _e597 = (*c_3);
let _e599 = (*c_3);
let _e604 = (*c_3);
return (((_e597 * _e596) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e599) * sin(_e595))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e604)) * (1f - _e596)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e593 = (*c_4);
return dot(_e593, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_8204_: f32;
var phi_8205_: vec3<f32>;
var phi_8206_: f32;
let _e597 = (*c_5);
let _e601 = given.uTouch[0u];
(*c_5) = (min(_e597, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e601)));
let _e605 = (*c_5);
let _e608 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e605, vec3((1f + (select(1.1f, 0.7f, (_e608 < 0f)) * _e608)))), vec3<f32>(0f, 0f, 0f));
let _e616 = (*c_5);
param_2 = _e616;
let _e617 = worldLight_f((&param_2));
let _e620 = given.uTouch[3u];
phi_8204_ = _e617;
if (_e620 > 0f) {
let _e622 = (*c_5);
(*c_5) = max((_e622 + vec3((_e620 * (1f - (2f * min(_e617, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e630 = (*c_5);
param_3 = _e630;
let _e631 = worldLight_f((&param_3));
phi_8204_ = _e631;
}
let _e633 = phi_8204_;
let _e635 = given.uToned;
if (_e635 > 0f) {
let _e637 = clamp(_e633, 0f, 1f);
if (_e637 < 0.5f) {
let _e641 = given.uTones[0i];
let _e644 = given.uTones[1i];
phi_8205_ = mix(_e641, _e644, vec3(smoothstep(0f, 0.5f, _e637)));
} else {
let _e650 = given.uTones[1i];
let _e653 = given.uTones[2i];
phi_8205_ = mix(_e650, _e653, vec3(smoothstep(0.5f, 1f, _e637)));
}
let _e658 = phi_8205_;
let _e659 = (*c_5);
(*c_5) = mix(_e659, _e658, vec3(_e635));
}
let _e662 = (*c_5);
param_4 = _e662;
let _e663 = worldLight_f((&param_4));
let _e665 = (*c_5);
let _e668 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e663), _e665, vec3((1f + (select(1.2f, 1f, (_e668 < 0f)) * _e668)))), vec3<f32>(0f, 0f, 0f));
let _e678 = given.uMist[3u];
if (_e678 > 0f) {
let _e681 = (*p_1)[1u];
let _e683 = clamp((0.5f + _e681), 0f, 1f);
let _e685 = given.uMistFrom;
if (_e685 < 0f) {
phi_8206_ = mix(1f, (1f - _e683), -(_e685));
} else {
phi_8206_ = mix(1f, _e683, _e685);
}
let _e692 = phi_8206_;
let _e693 = (*c_5);
let _e695 = given.uMist;
(*c_5) = mix(_e693, _e695.xyz, vec3(clamp((_e678 * mix(1f, (1.4f * _e692), abs(_e685))), 0f, 1f)));
}
let _e704 = (*c_5);
let _e706 = given.uEdge;
let _e707 = (*p_1);
return (_e704 * (1f - (_e706 * smoothstep(0.3f, 1.05f, length((_e707 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e593 = (*light);
(*light) = max(_e593, vec3<f32>(0f, 0f, 0f));
let _e595 = (*light);
let _e596 = (*light);
let _e600 = (*light);
(*light) = ((_e595 * (vec3<f32>(1f, 1f, 1f) + (_e596 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e600));
let _e603 = (*light);
return pow(_e603, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn snKind_f(k: ptr<function, i32>) -> f32 {
var phi_7781_: f32;
var phi_7782_: f32;
var phi_7783_: f32;
var phi_7784_: f32;
let _e593 = (*k);
if (_e593 == 0i) {
let _e596 = given.uDrone;
phi_7784_ = _e596;
} else {
let _e597 = (*k);
if (_e597 == 1i) {
let _e600 = given.uPad;
phi_7783_ = _e600;
} else {
let _e601 = (*k);
if (_e601 == 2i) {
let _e604 = given.uTexture;
phi_7782_ = _e604;
} else {
let _e605 = (*k);
if (_e605 == 3i) {
let _e608 = given.uPhrase;
phi_7781_ = _e608;
} else {
let _e610 = given.uHits;
phi_7781_ = _e610;
}
let _e612 = phi_7781_;
phi_7782_ = _e612;
}
let _e614 = phi_7782_;
phi_7783_ = _e614;
}
let _e616 = phi_7783_;
phi_7784_ = _e616;
}
let _e618 = phi_7784_;
return _e618;
}
fn snS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e595 = (*x);
let _e596 = (*a);
let _e598 = (*b);
let _e599 = (*a);
(*x) = clamp(((_e595 - _e596) / (_e598 - _e599)), 0f, 1f);
let _e603 = (*x);
let _e604 = (*x);
let _e606 = (*x);
return ((_e603 * _e604) * (3f - (2f * _e606)));
}
fn snOne_f(l: ptr<function, vec3<f32>>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e596 = (*l);
let _e597 = (*l);
let _e598 = dot(_e596, _e597);
let _e600 = (*l)[1u];
param_5 = 0.58f;
param_6 = 0.8f;
param_7 = (_e600 * inverseSqrt((_e598 + 0.01f)));
let _e604 = snS_f((&param_5), (&param_6), (&param_7));
return ((0.06f + (0.94f * _e604)) / (0.6f + _e598));
}
fn snReach_f(w: ptr<function, vec3<f32>>) -> f32 {
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var phi_7846_: f32;
var phi_7844_: f32;
var phi_7845_: f32;
var local: f32;
var local_1: f32;
let _e595 = (*w);
param_8 = (vec3<f32>(-1.5f, 3.75f, 7.2f) - _e595);
let _e597 = snOne_f((&param_8));
let _e600 = given.uOwn[6i];
phi_7845_ = _e597;
if (_e600 > 0f) {
phi_7846_ = _e597;
phi_7844_ = 1f;
loop {
let _e603 = phi_7846_;
let _e605 = phi_7844_;
local_1 = _e603;
if (_e605 < 5.5f) {
let _e617 = (*w);
param_9 = (vec3<f32>(select(-1.5f, 2.1f, ((_e605 - (floor((_e605 / 2f)) * 2f)) > 0.5f)), 3.75f, (7.2f + (3f * _e605))) - _e617);
let _e619 = snOne_f((&param_9));
local = (_e603 + ((0.8f * _e600) * _e619));
continue;
} else {
break;
}
continuing {
let _e627 = local;
phi_7846_ = _e627;
phi_7844_ = (_e605 + 1f);
}
}
let _e631 = local_1;
phi_7845_ = _e631;
}
let _e624 = phi_7845_;
return _e624;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e593 = (*a_1);
let _e594 = cos(_e593);
let _e595 = (*a_1);
let _e596 = sin(_e595);
return mat2x2<f32>(vec2<f32>(_e594, -(_e596)), vec2<f32>(_e596, _e594));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_411_: bool;
var phi_418_: bool;
var phi_425_: bool;
let _e594 = (*uv)[0u];
let _e595 = (_e594 < 0f);
phi_411_ = _e595;
if !(_e595) {
let _e597 = (*uv)[0u];
phi_411_ = (_e597 > 1f);
}
let _e600 = phi_411_;
phi_418_ = _e600;
if !(_e600) {
let _e603 = (*uv)[1u];
phi_418_ = (_e603 < 0f);
}
let _e606 = phi_418_;
phi_425_ = _e606;
if !(_e606) {
let _e609 = (*uv)[1u];
phi_425_ = (_e609 > 1f);
}
let _e612 = phi_425_;
if _e612 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e613 = (*uv);
let _e614 = textureSample(uMapT, uMapS, _e613);
return _e614;
}
fn snFall_f(p_2: ptr<function, vec2<f32>>) {
var param_10: vec2<f32>;
var q_1: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var at: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: vec3<f32>;
var param_21: i32;
var phi_8087_: f32;
var phi_8082_: f32;
var phi_8146_: vec3<f32>;
var phi_8125_: f32;
var phi_8074_: i32;
var phi_8075_: f32;
var phi_8076_: f32;
var phi_8090_: f32;
var phi_6486_: bool;
var phi_8095_: f32;
var phi_8097_: vec3<f32>;
var phi_8098_: vec3<f32>;
var phi_8099_: vec3<f32>;
var phi_8110_: f32;
var phi_8103_: vec3<f32>;
var phi_8105_: vec3<f32>;
var phi_8106_: vec3<f32>;
var phi_8107_: vec3<f32>;
var phi_8132_: vec3<f32>;
var phi_8131_: f32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
let _e608 = given.uLow;
let _e612 = given.uTime;
let _e616 = ((0.06f + (0.3f * _e608)) + (0.05f * sin((_e612 * 0.11f))));
let _e618 = (*p_2)[1u];
let _e623 = (0.05f * sin(((_e618 * 5f) + (_e612 * 0.23f))));
let _e624 = snB;
let _e628 = given.uLevel;
let _e632 = (*p_2)[0u];
let _e635 = (*p_2)[1u];
param_10 = vec2<f32>(((_e632 * 0.55f) + 0.5f), (0.5f - _e635));
let _e638 = piece_f((&param_10));
let _e640 = (_e638.xyz * 0.7f);
let _e643 = given.uOwn[1i];
let _e644 = max(_e643, 0f);
let _e646 = max(-(_e643), 0f);
let _e649 = given.uOwn[7i];
let _e650 = max(_e649, 0f);
let _e652 = max(-(_e649), 0f);
let _e653 = (*p_2);
let _e657 = given.uHits;
let _e660 = (length((_e653 - vec2<f32>(0f, 0.1f))) - (1.1f * (1f - _e657)));
let _e663 = given.uOwn[4i];
let _e670 = ((_e657 * abs(_e663)) * exp(((-(_e660) * _e660) * 12f)));
if (_e663 < 0f) {
let _e674 = snCol;
snCol = (_e674 * (1f + (0.3f * _e670)));
}
let _e676 = (_e646 > 0f);
phi_8087_ = _e623;
phi_8082_ = _e616;
if _e676 {
phi_8087_ = (_e623 * (1f - _e646));
phi_8082_ = (_e616 + (0.16f * _e646));
}
let _e682 = phi_8087_;
let _e684 = phi_8082_;
phi_8146_ = vec3<f32>(0f, 0f, 0f);
phi_8125_ = 1f;
phi_8074_ = 7i;
loop {
let _e686 = phi_8146_;
let _e688 = phi_8125_;
let _e690 = phi_8074_;
local_2 = _e688;
local_3 = _e686;
if (_e690 >= 0i) {
let _e692 = f32(_e690);
if (_e690 < 3i) {
phi_8076_ = (25f - (7.2f * _e692));
} else {
if (_e690 < 6i) {
phi_8075_ = (13.1f - (1.5f * _e692));
} else {
phi_8075_ = select(2.1f, 3.4f, (_e690 < 7i));
}
let _e702 = phi_8075_;
phi_8076_ = _e702;
}
let _e704 = phi_8076_;
let _e708 = select(0.42f, 0.34f, ((_e690 > 2i) && (_e690 < 6i)));
phi_8090_ = _e708;
if (_e649 < 0f) {
phi_8090_ = (_e708 * (1f + (1.1f * _e652)));
}
let _e714 = phi_8090_;
let _e715 = snZ;
if (_e704 > _e715) {
break;
}
let _e717 = (*p_2);
q_1 = (_e717 * _e704);
let _e720 = q_1[1u];
let _e737 = q_1[0u];
q_1[0u] = (_e737 + (((_e684 * _e720) + (3.7f * _e692)) + ((_e682 * _e704) * select(-0.2f, 0.25f, ((_e690 - (i32(floor((f32(_e690) / f32(2i)))) * 2i)) == 0i)))));
let _e739 = q_1;
q_1 = (_e739 / vec2(_e714));
if _e676 {
let _e744 = q_1[1u];
q_1[1u] = (_e744 / (1f + (3f * _e646)));
}
let _e746 = q_1[0u];
let _e747 = floor(_e746);
param_11 = vec2<f32>(_e747, ((_e692 * 7f) + 1f));
let _e751 = hash21_f((&param_11));
let _e777 = q_1[1u];
q_1[1u] = (_e777 + ((((_e612 - (floor((_e612 / 1920f)) * 1920f)) * floor(((((((12.6f * (0.8f + (0.4f * _e751))) / _e714) * ((1f + (0.5f * _e646)) - (0.45f * _e644))) * (1f - (1.35f * _e650))) * (1f - (0.45f * _e652))) + 0.5f))) * 0.033333335f) + (_e751 * 64f)));
let _e779 = q_1[1u];
let _e780 = floor(_e779);
param_12 = vec2<f32>((_e747 + (31f * _e692)), (_e780 - (floor((_e780 / 64f)) * 64f)));
let _e788 = hash21_f((&param_12));
let _e789 = q_1;
at = (((((_e789 - vec2<f32>(_e747, _e780)) - vec2<f32>(0.5f, 0.5f)) - ((fract((vec2<f32>(37.7f, 91.3f) * _e788)) - vec2<f32>(0.5f, 0.5f)) * 0.56f)) * _e714) / vec2(_e704));
if _e676 {
let _e804 = at[1u];
at[1u] = (_e804 * (1f + (3f * _e646)));
}
let _e807 = at[1u];
let _e810 = at[0u];
at[0u] = (_e810 - (_e807 * _e684));
let _e814 = ((0.011f + (0.013f * _e788)) / _e704);
let _e815 = (_e643 != 0f);
phi_6486_ = _e815;
if !(_e815) {
phi_6486_ = (_e649 != 0f);
}
let _e819 = phi_6486_;
phi_8095_ = _e814;
if _e819 {
if (_e644 > 0f) {
param_13 = (_e644 * ((_e788 * 40f) + (_e612 * (0.3f + (0.5f * _e751)))));
let _e836 = rot_f((&param_13));
let _e837 = at;
at = (_e837 * _e836);
let _e849 = at[1u];
at[1u] = (_e849 * (1f + (_e644 * (0.7f + (1.1f * sin(((_e612 * (0.6f + (0.7f * _e788))) + (_e788 * 50f))))))));
let _e853 = at[0u];
let _e855 = at[0u];
let _e857 = at[1u];
at[1u] = (_e857 + ((((_e644 * 9f) * _e704) * _e853) * _e855));
}
let _e861 = at[1u];
at[1u] = (_e861 / (1f + (11f * _e646)));
phi_8095_ = (_e814 * (((1f + (1.9f * _e644)) * (1f - (0.45f * _e646))) * (1f + (1.6f * _e652))));
}
let _e864 = phi_8095_;
let _e870 = given.uTone;
let _e874 = snPx;
let _e876 = max((_e864 + (((0.0065f * max((8f - _e704), 0f)) / _e704) * mix(1.3f, 0.7f, _e870))), (_e874 * 0.9f));
let _e877 = (_e864 / _e876);
let _e880 = snB;
let _e886 = at;
param_14 = _e876;
param_15 = (_e876 * 0.45f);
param_16 = length(_e886);
let _e888 = snS_f((&param_14), (&param_15), (&param_16));
param_17 = 0f;
param_18 = 0.22f;
param_19 = ((((0.48f + (0.12f * _e624)) + (0.65f * _e628)) * (1f - (0.05f * _e692))) - fract(((_e788 * 5.7f) + (0.1f * _e692))));
let _e898 = snS_f((&param_17), (&param_18), (&param_19));
let _e900 = (((min(((_e877 * sqrt(_e877)) * (1.25f - (0.25f * _e880))), 1f) * _e888) * _e898) * 0.9f);
let _e901 = snB;
if (_e901 > 0.5f) {
phi_8097_ = vec3<f32>(0.85f, 0.88f, 0.9f);
} else {
let _e903 = snFire;
let _e905 = given.uKeys;
let _e909 = (*p_2);
let _e910 = snVp;
let _e912 = ((_e909 - _e910) * _e704);
let _e916 = snE;
param_20 = (vec3<f32>(_e912.x, _e912.y, _e704) + vec3<f32>(0f, _e916, 0f));
let _e919 = snReach_f((&param_20));
phi_8097_ = (vec3<f32>(0.16f, 0.23f, 0.38f) + ((_e903 * (4f + (3f * _e905))) * _e919));
}
let _e923 = phi_8097_;
let _e924 = snB;
let _e926 = snNi;
phi_8098_ = _e923;
if ((_e924 > 0.5f) && (_e926 > 0f)) {
let _e929 = wdSnow;
let _e931 = snNi;
phi_8098_ = mix(_e923, (_e923 * _e929), vec3(_e931));
}
let _e935 = phi_8098_;
let _e936 = snB;
let _e938 = snDay;
phi_8099_ = _e935;
if ((_e936 < 0.5f) && (_e938 > 0f)) {
let _e941 = snDay;
phi_8099_ = mix(_e935, vec3<f32>(1.15f, 1.15f, 1.15f), vec3(_e941));
}
let _e945 = phi_8099_;
let _e946 = snCol;
let _e949 = (max(_e945, (_e946 * 0.95f)) + _e640);
phi_8110_ = _e900;
phi_8103_ = _e949;
if _e676 {
let _e954 = snCol;
phi_8110_ = (_e900 * (1f - (0.45f * _e646)));
phi_8103_ = mix(_e949, (((_e945 * 0.7f) + (_e954 * 0.75f)) + _e640), vec3(_e646));
}
let _e961 = phi_8110_;
let _e963 = phi_8103_;
phi_8106_ = _e963;
if (_e644 > 0f) {
let _e967 = given.uKind[1i];
let _e970 = given.uKind[3i];
let _e974 = mix(_e967, _e970, vec3(fract((_e788 * 3.3f))));
let _e976 = snB;
if (_e976 > 0.5f) {
let _e978 = wdSnow;
phi_8105_ = _e978;
} else {
let _e980 = snDay;
phi_8105_ = mix((_e945 * 2.4f), vec3<f32>(1.3f, 1.3f, 1.3f), vec3(_e980));
}
let _e984 = phi_8105_;
phi_8106_ = mix(_e963, ((((_e974 * _e974) * _e984) * (0.7f + (0.5f * _e751))) + (_e640 * 0.5f)), vec3(_e644));
}
let _e994 = phi_8106_;
phi_8107_ = _e994;
if (_e650 > 0f) {
let _e997 = i32((_e788 * 4.99f));
let _e1000 = given.uKind[_e997];
param_21 = _e997;
let _e1002 = snKind_f((&param_21));
phi_8107_ = mix(_e994, ((((_e1000 * _e1000) * (0.7f + (3f * _e1002))) * (1.2f + (0.6f * sin(((_e612 * 0.7f) + (_e788 * 90f)))))) * (1f + (6f / (1f + _e704)))), vec3(_e650));
}
let _e1020 = phi_8107_;
phi_8132_ = _e1020;
phi_8131_ = _e961;
if (_e670 > 0f) {
let _e1024 = given.uKind[4i];
phi_8132_ = mix(_e1020, ((_e1024 * _e1024) * 1.4f), vec3(min((2f * _e670), 1f)));
phi_8131_ = min((_e961 * (1f + (3f * _e670))), 1f);
}
let _e1036 = phi_8132_;
let _e1038 = phi_8131_;
local_4 = (_e686 + (_e1036 * (_e688 * _e1038)));
local_5 = (_e688 * (1f - _e1038));
continue;
} else {
break;
}
continuing {
let _e1056 = local_4;
phi_8146_ = _e1056;
let _e1059 = local_5;
phi_8125_ = _e1059;
phi_8074_ = (_e690 - 1i);
}
}
let _e1045 = snCol;
let _e1047 = local_2;
let _e1050 = local_3;
snCol = (_e1050 + (_e1045 * _e1047));
return;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e598 = (*p_3);
let _e599 = floor(_e598);
let _e600 = (*p_3);
let _e601 = fract(_e600);
f = ((_e601 * _e601) * (vec2<f32>(3f, 3f) - (_e601 * 2f)));
param_22 = _e599;
let _e606 = hash21_f((&param_22));
param_23 = (_e599 + vec2<f32>(1f, 0f));
let _e608 = hash21_f((&param_23));
let _e610 = f[0u];
param_24 = (_e599 + vec2<f32>(0f, 1f));
let _e613 = hash21_f((&param_24));
param_25 = (_e599 + vec2<f32>(1f, 1f));
let _e615 = hash21_f((&param_25));
let _e616 = f[0u];
let _e619 = f[1u];
return mix(mix(_e606, _e608, _e610), mix(_e613, _e615, _e616), _e619);
}
fn snN_f(x_1: ptr<function, f32>) -> f32 {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
let _e595 = (*x_1);
let _e596 = floor(_e595);
let _e597 = (*x_1);
let _e598 = (_e597 - _e596);
param_26 = vec2<f32>(_e596, 3.7f);
let _e604 = hash21_f((&param_26));
param_27 = vec2<f32>((_e596 + 1f), 3.7f);
let _e607 = hash21_f((&param_27));
return mix(_e604, _e607, ((_e598 * _e598) * (3f - (2f * _e598))));
}
fn snShake_f(p_4: ptr<function, vec2<f32>>, b_1: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>) {
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
let _e608 = given.uHits;
if (_e608 < 0.01f) {
return;
}
let _e610 = (1f - _e608);
let _e612 = (*p_4)[0u];
let _e614 = (*b_1)[0u];
let _e615 = (_e612 - _e614);
let _e617 = (*b_1)[1u];
let _e619 = (*b_1)[2u];
let _e623 = (*p_4)[1u];
let _e624 = ((_e617 + (_e619 * _e615)) - _e623);
let _e625 = (*p_4)[0u];
param_28 = (_e625 * 13f);
let _e627 = snN_f((&param_28));
let _e629 = (*p_4)[0u];
param_29 = (_e629 * 41f);
let _e631 = snN_f((&param_29));
let _e633 = ((0.7f * _e627) + (0.3f * _e631));
param_30 = 0.6f;
let _e634 = rot_f((&param_30));
let _e635 = (*p_4);
param_31 = (((_e634 * _e635) * 38f) + vec2<f32>(0f, (_e610 * 6f)));
let _e641 = noise_f((&param_31));
param_32 = -0.5f;
let _e642 = rot_f((&param_32));
let _e643 = (*p_4);
param_33 = (((_e642 * _e643) * 210f) + vec2<f32>(0f, (_e610 * 20f)));
let _e649 = noise_f((&param_33));
let _e658 = ((0.07f + (0.08f * _e633)) + (((0.08f + (0.3f * _e633)) * _e610) * (0.6f + (0.4f * _e610))));
let _e659 = (*c_6);
param_34 = _e658;
param_35 = (_e658 * 0.3f);
param_36 = _e624;
let _e667 = snS_f((&param_34), (&param_35), (&param_36));
param_37 = -0.025f;
param_38 = 0.03f;
param_39 = (_e624 - ((0.16f * _e610) * _e610));
let _e672 = snS_f((&param_37), (&param_38), (&param_39));
let _e681 = snCol;
snCol = (_e681 + (((((_e659 * _e608) * exp(((-(_e615) * _e615) * 34f))) * _e667) * _e672) * (0.12f + (((1.7f * _e633) * _e641) * (0.45f + (0.55f * _e649))))));
return;
}
fn wdFir_f(q_2: ptr<function, vec2<f32>>, f_1: ptr<function, f32>, seed: ptr<function, f32>, n: ptr<function, f32>) -> vec3<f32> {
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var phi_4532_: bool;
var phi_4540_: bool;
var phi_7963_: vec3<f32>;
let _e605 = (*q_2)[0u];
let _e606 = abs(_e605);
let _e607 = (*q_2)[0u];
let _e609 = select(5.3f, 1.7f, (_e607 < 0f));
let _e611 = (*q_2)[1u];
let _e612 = (1.02f - _e611);
let _e613 = snT;
let _e614 = (_e613 > 0.01f);
phi_4532_ = _e614;
if _e614 {
let _e615 = (*q_2)[1u];
phi_4532_ = (_e615 > 0f);
}
let _e618 = phi_4532_;
phi_4540_ = _e618;
if _e618 {
phi_4540_ = (_e606 < ((_e612 * 0.34f) + 0.02f));
}
let _e623 = phi_4540_;
phi_7963_ = vec3<f32>(0f, 0f, 0f);
if _e623 {
let _e624 = (*q_2)[1u];
let _e627 = (*n);
let _e629 = (_e609 < 3f);
let _e631 = (((_e624 + (0.42f * _e606)) * _e627) + select(0f, 0.45f, _e629));
let _e632 = floor(_e631);
let _e633 = (_e631 - _e632);
let _e634 = (*seed);
param_40 = vec2<f32>((_e632 + (_e634 * 3f)), _e609);
let _e638 = hash21_f((&param_40));
let _e639 = (*n);
let _e642 = (*seed);
param_41 = (((((_e606 * _e639) * 4f) + _e642) + (_e632 * 5f)) + _e609);
let _e647 = snN_f((&param_41));
let _e655 = (*n);
let _e660 = (*f_1);
let _e665 = (0.4f * _e647);
param_42 = 0f;
param_43 = 0.14f;
param_44 = ((_e633 - 0.12f) - (_e665 * _e647));
let _e668 = snS_f((&param_42), (&param_43), (&param_44));
param_45 = 0.95f;
param_46 = 0.75f;
param_47 = (_e633 + (0.3f * _e638));
let _e671 = snS_f((&param_45), (&param_46), (&param_47));
phi_7963_ = vec3<f32>(clamp(((((((_e612 * (0.19f + (0.12f * _e638))) * (1.1f - ((0.75f * _e633) * _e633))) + ((0.14f / _e655) * _e647)) - _e606) / _e660) + 0.5f), 0f, 1f), (_e668 * _e671), (((1f - (0.6f * _e633)) * (0.75f + _e665)) * select(0.8f, 1f, _e629)));
}
let _e681 = phi_7963_;
return _e681;
}
fn snLay_f(c_7: ptr<function, vec3<f32>>, a_2: ptr<function, f32>, z: ptr<function, f32>) {
let _e595 = snT;
let _e596 = (*a_2);
let _e598 = (*c_7);
let _e600 = snCol;
snCol = (_e600 + (_e598 * (_e595 * _e596)));
let _e602 = (*a_2);
let _e604 = snT;
snT = (_e604 * (1f - _e602));
let _e606 = (*a_2);
if (_e606 > 0.5f) {
let _e608 = snZ;
let _e609 = (*z);
snZ = min(_e608, _e609);
}
return;
}
fn snIn_f(d: ptr<function, f32>) -> f32 {
let _e593 = (*d);
let _e594 = snPx;
return clamp(((_e593 / _e594) + 0.5f), 0f, 1f);
}
fn wdTrunk_f(p_5: ptr<function, vec2<f32>>, x_2: ptr<function, f32>, w_1: ptr<function, f32>, lean: ptr<function, f32>, dark: ptr<function, f32>, seed_1: ptr<function, f32>) {
var param_48: f32;
var param_49: f32;
var param_50: f32;
var b_2: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec2<f32>;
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
var param_69: f32;
var param_70: f32;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: f32;
var phi_7966_: vec3<f32>;
var phi_7967_: vec3<f32>;
let _e626 = (*p_5)[1u];
param_48 = -0.2f;
param_49 = -0.45f;
let _e629 = (*p_5)[1u];
param_50 = _e629;
let _e630 = snS_f((&param_48), (&param_49), (&param_50));
let _e633 = (*w_1);
(*w_1) = (_e633 * ((1f - (0.28f * _e626)) + (0.3f * _e630)));
let _e637 = given.uOwn[6i];
let _e639 = max(-(_e637), 0f);
let _e640 = max(_e637, 0f);
let _e641 = (_e639 > 0f);
if _e641 {
let _e642 = (*p_5)[1u];
let _e644 = (*w_1);
let _e646 = (*seed_1);
let _e649 = (*w_1);
let _e652 = (*p_5)[1u];
let _e654 = (*seed_1);
let _e658 = given.uTime;
let _e663 = (*x_2);
(*x_2) = (_e663 + (((_e639 * _e649) * 1.5f) * sin((((_e652 * 5.5f) + (_e654 * 5f)) - (_e658 * 0.4f)))));
let _e666 = (*p_5)[0u];
let _e667 = (*lean);
let _e668 = (*p_5)[1u];
let _e671 = (*x_2);
let _e681 = (*w_1);
(*w_1) = (_e681 * mix(1f, (0.45f + (1.5f * abs((fract(((((_e642 * 0.11f) / _e644) + (_e646 * 3f)) + select(0f, 0.5f, ((_e666 - (_e667 * _e668)) > _e671)))) - 0.5f)))), _e639));
}
let _e683 = (*p_5)[1u];
let _e685 = (*seed_1);
let _e687 = sin(((_e683 * 5f) + _e685));
let _e689 = (*p_5)[0u];
let _e690 = (*x_2);
let _e692 = (*lean);
let _e693 = (*p_5)[1u];
let _e696 = (*w_1);
let _e699 = ((((_e689 - _e690) - (_e692 * _e693)) / _e696) - (0.15f * _e687));
let _e700 = abs(_e699);
let _e702 = snT;
if ((_e700 < 1.2f) && (_e702 > 0.01f)) {
let _e706 = (*p_5)[1u];
let _e708 = (2f * _e687);
let _e713 = (*p_5)[1u];
let _e715 = (*w_1);
let _e717 = (*seed_1);
let _e720 = vec2<f32>(((_e699 * 3.2f) + (0.22f * sin(((_e706 * 11f) + _e708)))), (((_e713 * 0.16f) / _e715) + (_e717 * 7f)));
b_2 = _e720;
param_51 = (_e720 * vec2<f32>(2.6f, 2.4f));
let _e722 = noise_f((&param_51));
let _e725 = b_2[0u];
let _e728 = b_2[1u];
param_52 = ((_e725 * 5f) + (_e728 * 3f));
let _e731 = snN_f((&param_52));
let _e733 = ((_e722 * 0.8f) + (0.2f * _e731));
param_53 = 0.52f;
param_54 = 0.38f;
param_55 = _e733;
let _e734 = snS_f((&param_53), (&param_54), (&param_55));
let _e741 = sqrt(max((1f - ((_e699 * _e699) * 0.9f)), 0f));
let _e744 = (0.75f - (0.35f * _e699));
let _e749 = ((mix(vec3<f32>(0.03f, 0.027f, 0.026f), vec3<f32>(0.07f, 0.056f, 0.047f), vec3(_e733)) * (0.35f + ((0.65f * _e741) * _e744))) * mix(1f, 0.25f, _e734));
phi_7966_ = _e749;
if (_e640 > 0f) {
let _e751 = (*p_5)[1u];
let _e753 = (*w_1);
let _e755 = (*seed_1);
let _e757 = (((_e751 * 0.2f) / _e753) + (_e755 * 3f));
let _e759 = (*seed_1);
param_56 = vec2<f32>(((_e699 * 1.1f) + (_e759 * 9f)), (_e757 * 2.6f));
let _e764 = noise_f((&param_56));
param_57 = 0.64f;
param_58 = 0.74f;
param_59 = _e764;
let _e765 = snS_f((&param_57), (&param_58), (&param_59));
param_60 = 0.95f;
param_61 = 0.6f;
param_62 = _e700;
let _e766 = snS_f((&param_60), (&param_61), (&param_62));
let _e768 = snTall;
let _e771 = snTall;
let _e774 = snTall;
let _e777 = snTall;
param_63 = (0.03f - (0.014f * _e771));
param_64 = (0.012f - (0.01f * _e774));
param_65 = abs((fract((_e757 * mix(0.35f, 0.25f, _e777))) - 0.5f));
let _e783 = snS_f((&param_63), (&param_64), (&param_65));
let _e784 = snTall;
let _e791 = given.uKind[2i];
let _e796 = wdSnow;
phi_7966_ = mix(_e749, ((((mix(vec3<f32>(0.62f, 0.61f, 0.58f), (((_e791 * _e791) * 1.1f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e796) * (0.3f + ((0.8f * _e741) * _e744))) * (1f - (0.85f * max(((_e765 * _e766) * (1f - _e768)), (_e783 * (1f - (0.4f * _e784))))))) * (0.85f + (0.3f * _e733))), vec3(_e640));
}
let _e811 = phi_7966_;
phi_7967_ = _e811;
if _e641 {
let _e814 = given.uKind[1i];
let _e818 = given.uKind[3i];
let _e820 = (*seed_1);
param_66 = (_e820 * 3f);
let _e822 = snN_f((&param_66));
let _e825 = wdSnow;
phi_7967_ = mix(_e811, ((mix((_e814 * _e814), (_e818 * _e818), vec3(_e822)) * _e825) * ((0.12f + ((0.5f * _e699) * _e699)) + (0.15f * _e733))), vec3(_e639));
}
let _e836 = phi_7967_;
param_67 = -0.5f;
param_68 = -0.8f;
param_69 = ((_e699 + (0.6f * (_e733 - 0.5f))) + (0.15f * (1f - (_e708 * _e687))));
let _e844 = snS_f((&param_67), (&param_68), (&param_69));
let _e848 = snBare;
let _e854 = wdMist;
let _e855 = wdSnow;
let _e862 = (*dark);
let _e866 = (*w_1);
param_70 = ((1f - _e700) * _e866);
let _e868 = snIn_f((&param_70));
let _e869 = (*dark);
param_71 = mix(_e854, mix(_e836, ((vec3<f32>(0.56f, 0.6f, 0.64f) * _e855) * (0.8f + (0.3f * _e733))), vec3(((_e844 * (1f - (0.6f * _e734))) * (1f - max(max(_e848, _e639), (0.6f * _e640)))))), vec3(_e862));
param_72 = _e868;
param_73 = mix(22f, 2.5f, _e869);
snLay_f((&param_71), (&param_72), (&param_73));
}
return;
}
fn hash22_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_74: vec2<f32>;
var param_75: vec2<f32>;
let _e595 = (*p_6);
param_74 = _e595;
let _e596 = hash21_f((&param_74));
let _e597 = (*p_6);
param_75 = ((_e597 + vec2(_e596)) + vec2<f32>(17.3f, 17.3f));
let _e601 = hash21_f((&param_75));
return vec2<f32>(_e596, _e601);
}
fn snFell_f(g: ptr<function, vec2<f32>>, h_1: ptr<function, f32>) -> f32 {
var o: vec2<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var phi_7838_: f32;
var phi_7837_: i32;
var phi_7840_: f32;
var local_6: f32;
var local_7: f32;
(*h_1) = 0.5f;
let _e600 = (*g);
let _e601 = floor(_e600);
phi_7838_ = 0f;
phi_7837_ = 0i;
loop {
let _e603 = phi_7838_;
let _e605 = phi_7837_;
local_6 = _e603;
if (_e605 < 4i) {
let _e614 = (*g);
let _e618 = ((_e601 + vec2<f32>(f32((_e605 & 1i)), f32((_e605 >> u32(1i))))) - (step((_e614 - _e601), vec2<f32>(0.5f, 0.5f)) * 1f));
param_76 = _e618;
let _e619 = hash22_f((&param_76));
o = _e619;
let _e621 = o[0u];
param_77 = (_e621 * 6.2831855f);
let _e623 = rot_f((&param_77));
let _e624 = (*g);
param_78 = 0.5f;
param_79 = 0.34f;
param_80 = length(((_e623 * (((_e624 - _e618) - vec2<f32>(0.5f, 0.5f)) - ((_e619 - vec2<f32>(0.5f, 0.5f)) * 0.7f))) * vec2<f32>(1f, 1.8f)));
let _e633 = snS_f((&param_78), (&param_79), (&param_80));
let _e635 = o[1u];
let _e637 = (_e633 * step(0.25f, _e635));
phi_7840_ = _e603;
if (_e637 > _e603) {
let _e639 = o[1u];
(*h_1) = fract((_e639 * 7.3f));
phi_7840_ = _e637;
}
let _e643 = phi_7840_;
local_7 = _e643;
continue;
} else {
break;
}
continuing {
let _e649 = local_7;
phi_7838_ = _e649;
phi_7837_ = (_e605 + 1i);
}
}
let _e646 = local_6;
return _e646;
}
fn snLeaves_f(p_7: ptr<function, vec2<f32>>, lit: ptr<function, vec3<f32>>) {
var h_2: vec2<f32>;
var param_81: vec2<f32>;
var o_1: vec3<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: f32;
var phi_7841_: i32;
var phi_7842_: i32;
let _e603 = snLf;
if (_e603 < 0.02f) {
return;
}
phi_7841_ = 0i;
loop {
let _e606 = phi_7841_;
if (_e606 < 2i) {
let _e608 = (*p_7);
let _e609 = (_e606 == 0i);
let _e611 = (_e608 * select(84f, 52f, _e609));
phi_7842_ = 0i;
loop {
let _e614 = phi_7842_;
if (_e614 < 9i) {
let _e629 = (floor(_e611) + vec2<f32>((f32((_e614 - (i32(floor((f32(_e614) / f32(3i)))) * 3i))) - 1f), (f32((_e614 / 3i)) - 1f)));
param_81 = (_e629 + vec2((31f * f32(_e606))));
let _e634 = hash22_f((&param_81));
h_2 = _e634;
let _e637 = given.uKind[1i];
let _e640 = given.uKind[3i];
let _e642 = h_2[1u];
let _e647 = mix(_e637, _e640, vec3(clamp(((_e642 * 1.6f) - 0.3f), 0f, 1f)));
let _e652 = (((_e611 - _e629) - vec2<f32>(0.5f, 0.5f)) - ((_e634 - vec2<f32>(0.5f, 0.5f)) * 0.9f));
let _e655 = vec3<f32>(_e652.x, _e652.y, 0f);
o_1 = _e655;
let _e657 = h_2[0u];
let _e660 = snLf;
let _e665 = given.uOwn[4i];
let _e670 = h_2[1u];
let _e672 = snLf;
param_82 = (1f - (1.25f * _e665));
param_83 = (1.2f - (1.1f * _e665));
param_84 = ((_e670 * 0.4f) + _e672);
let _e674 = snS_f((&param_82), (&param_83), (&param_84));
let _e675 = (((0.25f + (0.42f * _e657)) * sqrt(_e660)) * _e674);
let _e677 = (*lit);
let _e680 = o_1[1u];
let _e692 = snPx;
param_85 = ((((_e647 * _e647) * _e677) * (0.62f + (0.5f * clamp((0.5f + (_e680 * 1.1111112f)), 0f, 1f)))) * select(0.72f, 1f, _e609));
param_86 = (clamp((((_e675 - length(_e655.xy)) / (_e692 * 60f)) + 0.2f), 0f, 1f) * step(0.02f, _e675));
param_87 = 4.6f;
snLay_f((&param_85), (&param_86), (&param_87));
continue;
} else {
break;
}
continuing {
phi_7842_ = (_e614 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_7841_ = (_e606 + 1i);
}
}
return;
}
fn smin_f(a_3: ptr<function, f32>, b_3: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e595 = (*b_3);
let _e596 = (*a_3);
let _e599 = (*k_1);
let _e602 = clamp((0.5f + ((0.5f * (_e595 - _e596)) / _e599)), 0f, 1f);
let _e603 = (*b_3);
let _e604 = (*a_3);
let _e606 = (*k_1);
return (mix(_e603, _e604, _e602) - ((_e606 * _e602) * (1f - _e602)));
}
fn wdSeg_f(q_3: ptr<function, vec2<f32>>, a_4: ptr<function, vec2<f32>>, b_4: ptr<function, vec2<f32>>) -> f32 {
let _e595 = (*a_4);
let _e596 = (*b_4);
(*b_4) = (_e596 - _e595);
let _e598 = (*a_4);
let _e599 = (*q_3);
(*q_3) = (_e599 - _e598);
let _e601 = (*q_3);
let _e602 = (*b_4);
let _e603 = (*q_3);
let _e604 = (*b_4);
let _e606 = (*b_4);
let _e607 = (*b_4);
return length((_e601 - (_e602 * clamp((dot(_e603, _e604) / dot(_e606, _e607)), 0f, 1f))));
}
fn wdBird_f(q_4: ptr<function, vec2<f32>>, own: ptr<function, f32>) {
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
let _e613 = (*q_4);
let _e614 = (*q_4);
if (dot(_e613, _e614) < 0.003f) {
let _e617 = (*q_4);
param_88 = _e617;
param_89 = vec2<f32>(-0.007f, -0.003f);
param_90 = vec2<f32>(0.003f, 0.004f);
let _e618 = wdSeg_f((&param_88), (&param_89), (&param_90));
let _e620 = (*q_4);
param_91 = (_e618 - 0.0125f);
param_92 = (length((_e620 - vec2<f32>(0.009f, 0.0165f))) - 0.0088f);
param_93 = 0.006f;
let _e624 = smin_f((&param_91), (&param_92), (&param_93));
let _e625 = (*q_4);
param_94 = _e625;
param_95 = vec2<f32>(-0.015f, -0.009f);
param_96 = vec2<f32>(-0.032f, -0.021f);
let _e626 = wdSeg_f((&param_94), (&param_95), (&param_96));
let _e631 = given.uKind[3i];
let _e636 = given.uPhrase;
let _e638 = (*own);
let _e642 = given.uKeys;
let _e646 = given.uMic;
let _e651 = (*q_4)[0u];
let _e653 = (*q_4)[1u];
param_97 = -0.002f;
param_98 = 0.003f;
param_99 = (_e651 - (0.35f * _e653));
let _e656 = snS_f((&param_97), (&param_98), (&param_99));
let _e659 = (*q_4)[1u];
let _e660 = (*q_4)[0u];
param_100 = 0.0165f;
param_101 = 0.018f;
param_102 = (_e659 + (0.1f * _e660));
let _e663 = snS_f((&param_100), (&param_101), (&param_102));
let _e666 = (*q_4)[1u];
param_103 = -(min(_e624, (_e626 - 0.0028f)));
let _e671 = snIn_f((&param_103));
param_104 = (mix(mix(vec3<f32>(0.07f, 0.074f, 0.085f), (mix(vec3<f32>(0.5f, 0.07f, 0.035f), ((_e631 * _e631) * 0.8f), vec3<f32>(0.2f, 0.2f, 0.2f)) * (((0.55f + ((0.9f * _e636) * _e638)) + (0.4f * _e642)) + (0.3f * _e646))), vec3(_e656)), vec3<f32>(0.008f, 0.008f, 0.008f), vec3(_e663)) * (0.9f + (18f * _e666)));
param_105 = _e671;
param_106 = 2.5f;
snLay_f((&param_104), (&param_105), (&param_106));
}
return;
}
fn snWood_f(p_8: ptr<function, vec2<f32>>, bp: ptr<function, vec2<f32>>, bough: ptr<function, vec3<f32>>) {
var param_107: vec2<f32>;
var o_2: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: f32;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: f32;
var param_124: i32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var tr: vec4<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var fir: vec3<f32>;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: f32;
var phi_7994_: f32;
var phi_7969_: i32;
var phi_5260_: bool;
var phi_7970_: vec2<f32>;
var phi_7971_: i32;
var phi_7972_: f32;
var phi_7974_: f32;
var phi_7975_: f32;
var phi_7977_: f32;
var phi_7981_: f32;
var phi_7984_: vec3<f32>;
var local_8: f32;
var phi_7997_: vec4<f32>;
var phi_8005_: f32;
var phi_8001_: f32;
var phi_8018_: f32;
var phi_5964_: bool;
var phi_8049_: f32;
var phi_5985_: bool;
var phi_8051_: vec3<f32>;
var phi_8054_: vec3<f32>;
var local_9: f32;
let _e670 = (*p_8);
let _e672 = ((_e670 - vec2<f32>(0.08f, 0f)) * vec2<f32>(1.25f, 2f));
let _e673 = dot(_e672, _e672);
wdMist = mix(vec3<f32>(0.1f, 0.118f, 0.135f), vec3<f32>(0.44f, 0.475f, 0.49f), vec3(exp(-(_e673))));
wdSnow = vec3<f32>(1f, 1f, 1f);
let _e678 = snDay;
if (_e678 > 0f) {
let _e680 = wdMist;
let _e685 = snDay;
wdMist = mix(_e680, mix(vec3<f32>(0.5f, 0.55f, 0.6f), vec3<f32>(1.5f, 1.45f, 1.35f), vec3(exp((_e673 * -0.8f)))), vec3(_e685));
let _e688 = snDay;
let _e690 = wdSnow;
wdSnow = (_e690 + vec3((0.9f * _e688)));
}
let _e693 = snNi;
if (_e693 > 0f) {
let _e697 = given.uKind[0i];
let _e698 = (_e697 * _e697);
let _e699 = wdMist;
let _e703 = given.uDrone;
let _e711 = snNi;
wdMist = mix(_e699, mix(((_e698 * 0.03f) + vec3<f32>(0.004f, 0.006f, 0.01f)), (_e698 * (0.32f + (0.25f * _e703))), vec3(exp((_e673 * -3f)))), vec3(_e711));
let _e714 = wdSnow;
let _e717 = snNi;
wdSnow = mix(_e714, ((_e698 * 0.3f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(_e717));
}
let _e720 = (*p_8);
param_107 = (_e720 * vec2<f32>(9f, 40f));
let _e722 = noise_f((&param_107));
phi_7994_ = 1f;
phi_7969_ = 0i;
loop {
let _e724 = phi_7994_;
let _e726 = phi_7969_;
local_8 = _e724;
let _e727 = (_e726 < 8i);
phi_5260_ = _e727;
if _e727 {
let _e729 = (*p_8)[1u];
phi_5260_ = (_e729 < -0.26f);
}
let _e732 = phi_5260_;
if _e732 {
let _e733 = f32(_e726);
let _e735 = (*p_8);
let _e764 = ((_e735 - vec2<f32>((((0.33f - (_e733 * 0.045714285f)) + ((_e733 * 0.021428574f) * (_e733 * 0.14285715f))) + (select(-0.012f, 0.012f, ((_e726 - (i32(floor((f32(_e726) / f32(2i)))) * 2i)) == 0i)) * (1f - (_e733 * 0.085714296f)))), (-0.49f + ((_e733 * 0.02857143f) * (1.25f - (_e733 * 0.05714286f)))))) / (vec2<f32>(0.02f, 0.0085f) * (1f - (_e733 * 0.08857144f))));
o_2 = _e764;
let _e765 = dot(_e764, _e764);
let _e771 = o_2[1u];
param_108 = -0.9f;
param_109 = 0.6f;
param_110 = (_e771 + 0.5f);
let _e773 = snS_f((&param_108), (&param_109), (&param_110));
local_9 = (_e724 * (1f - ((0.55f * exp((_e765 * -1.2f))) * _e773)));
continue;
} else {
break;
}
continuing {
let _e1253 = local_9;
phi_7994_ = _e1253;
phi_7969_ = (_e726 + 1i);
}
}
let _e778 = (*p_8);
let _e779 = (*bp);
(*p_8) = _e779;
let _e781 = (*p_8)[0u];
if (_e781 < 0.2f) {
let _e783 = (*p_8);
phi_7970_ = (_e783 - vec2<f32>(-0.14f, 0.365f));
} else {
let _e785 = (*p_8)[0u];
let _e788 = (*p_8)[1u];
phi_7970_ = vec2<f32>((0.48f - _e785), (_e788 - 0.475f));
}
let _e792 = phi_7970_;
let _e793 = (*p_8)[0u];
param_111 = _e792;
param_112 = select(0.6f, 1f, (_e793 < 0.2f));
wdBird_f((&param_111), (&param_112));
let _e796 = wdSnow;
let _e798 = (*p_8);
param_113 = _e798;
param_114 = (_e796 * 0.9f);
snLeaves_f((&param_113), (&param_114));
(*p_8) = _e778;
let _e800 = (*bough)[2u];
param_115 = 0f;
param_116 = 0.8f;
param_117 = (_e800 + (0.25f * (_e722 - 0.5f)));
let _e804 = snS_f((&param_115), (&param_116), (&param_117));
let _e807 = wdSnow;
param_118 = (mix(vec3<f32>(0.24f, 0.275f, 0.315f), vec3<f32>(0.78f, 0.8f, 0.81f), vec3(_e804)) * _e807);
let _e810 = (*bough)[1u];
param_119 = _e810;
param_120 = 2.5f;
snLay_f((&param_118), (&param_119), (&param_120));
param_121 = vec3<f32>(0.015f, 0.023f, 0.02f);
let _e812 = (*bough)[0u];
param_122 = _e812;
param_123 = 2.5f;
snLay_f((&param_121), (&param_122), (&param_123));
phi_7971_ = 4i;
loop {
let _e814 = phi_7971_;
if (_e814 >= 0i) {
let _e816 = snT;
if (_e816 < 0.01f) {
break;
}
let _e818 = f32(_e814);
let _e820 = min((_e818 * 0.33333334f), 1f);
let _e821 = (_e814 == 4i);
if _e821 {
phi_7972_ = 1f;
} else {
let _e824 = given.uSpace;
phi_7972_ = (mix(0.3f, 0.9f, _e820) - (0.12f * (_e824 - 0.5f)));
}
let _e829 = phi_7972_;
let _e833 = ((0.018f * _e818) * _e818);
let _e834 = ((0.05f + (0.022f * _e818)) + _e833);
if _e821 {
phi_7974_ = -0.375f;
} else {
phi_7974_ = ((-0.09f - (0.045f * _e818)) - _e833);
}
let _e839 = phi_7974_;
let _e840 = (*p_8)[0u];
let _e841 = (_e818 * 3.17f);
let _e842 = (_e840 + _e841);
let _e845 = given.uOwn[5i];
phi_7977_ = _e839;
if (_e845 != 0f) {
if (_e845 > 0f) {
phi_7975_ = (_e845 * (0.54f - (0.165f * _e818)));
} else {
phi_7975_ = (_e845 * (0.12f + (0.08f * _e818)));
}
let _e855 = phi_7975_;
phi_7977_ = (_e839 + _e855);
}
let _e858 = phi_7977_;
let _e859 = (*p_8)[0u];
let _e863 = sin(((_e859 * 3.1f) + (_e818 * 5.3f)));
let _e865 = (*p_8)[1u];
let _e867 = (0.03f * _e818);
let _e870 = (*p_8)[1u];
let _e874 = (1f + ((14f * ((_e865 + 0.03f) + _e867)) * ((_e870 + 0.03f) + _e867)));
if _e821 {
phi_7981_ = 0.08f;
} else {
phi_7981_ = (0.03f + (0.02f * _e818));
}
let _e878 = phi_7981_;
let _e880 = (*p_8)[0u];
let _e887 = snDr;
let _e892 = (*p_8)[1u];
let _e893 = ((_e858 + (_e878 * (((0.3f * _e863) + (0.15f * sin(((_e880 * 7.3f) + (_e818 * 2.1f))))) + (0.35f * _e887)))) - _e892);
let _e894 = (_e814 < 4i);
if _e894 {
let _e895 = snT;
let _e898 = given.uKind[_e814];
param_124 = _e814;
let _e900 = snKind_f((&param_124));
let _e906 = given.uEnergy;
let _e912 = snCol;
snCol = (_e912 + (((((_e898 * _e895) * _e900) * (0.13f + (0.12f * _e863))) * (0.5f + _e906)) / vec3((_e874 * _e874))));
}
param_125 = 0f;
param_126 = (0.07f + (0.025f * _e818));
param_127 = _e893;
let _e918 = snS_f((&param_125), (&param_126), (&param_127));
let _e921 = wdSnow;
let _e922 = (mix(select(vec3<f32>(0.6f, 0.63f, 0.65f), vec3<f32>(0.68f, 0.71f, 0.73f), vec3(_e821)), vec3<f32>(0.26f, 0.3f, 0.348f), vec3(_e918)) * _e921);
let _e923 = snBare;
phi_7984_ = _e922;
if (_e923 > 0f) {
let _e925 = (*p_8)[0u];
let _e926 = (*p_8)[1u];
param_128 = ((vec2<f32>(_e925, (_e926 * 2.6f)) * (95f - (16f * _e818))) + vec2((_e818 * 9f)));
let _e935 = snFell_f((&param_128), (&param_129));
let _e936 = param_129;
let _e939 = given.uKind[1i];
let _e942 = given.uKind[3i];
let _e944 = mix(_e939, _e942, vec3(_e936));
let _e945 = snGr;
let _e950 = (*p_8);
param_130 = ((_e950 * vec2<f32>(5f, 14f)) + vec2(_e818));
let _e954 = noise_f((&param_130));
let _e957 = given.uOwn[4i];
param_131 = 0.2f;
param_132 = 0.55f;
param_133 = (_e954 + (0.4f * max(_e957, 0f)));
let _e961 = snS_f((&param_131), (&param_132), (&param_133));
let _e965 = wdSnow;
param_134 = 0f;
param_135 = 0.16f;
param_136 = _e893;
let _e967 = snS_f((&param_134), (&param_135), (&param_136));
let _e970 = snBare;
phi_7984_ = mix(_e922, ((mix((_e945 * (0.8f + (0.4f * _e722))), (_e944 * _e944), vec3((_e935 * _e961))) * _e965) * mix(1.1f, 0.4f, _e967)), vec3(_e970));
}
let _e974 = phi_7984_;
let _e975 = wdMist;
let _e980 = local_8;
param_137 = _e893;
let _e987 = snIn_f((&param_137));
param_138 = mix(_e975, ((_e974 * (0.9f + (0.14f * _e722))) * mix(1f, _e980, _e820)), vec3((0.4f + (0.6f * _e820))));
param_139 = _e987;
param_140 = mix(24f, select(7f, 2.2f, _e821), _e820);
snLay_f((&param_138), (&param_139), (&param_140));
let _e991 = floor((_e842 / _e834));
param_141 = vec2<f32>(_e991, _e818);
let _e993 = hash21_f((&param_141));
tr = vec4<f32>(((((_e991 + 0.25f) + (0.5f * _e993)) * _e834) - _e841), ((0.1f * _e834) * (0.6f + fract((_e993 * 7.3f)))), (0.1f * (fract((_e993 * 23f)) - 0.5f)), (_e993 * 9f));
if (_e814 == 3i) {
let _e1011 = (*p_8)[0u];
if (abs((_e1011 - 0.1f)) > 0.65f) {
let _e1015 = (*p_8)[0u];
phi_7997_ = vec4<f32>(select(1.05f, -0.83f, (_e1015 < 0f)), 0.03f, 0.03f, 7f);
} else {
let _e1019 = (*p_8)[0u];
phi_7997_ = select(vec4<f32>(0.37f, 0.034f, -0.04f, 5f), vec4<f32>(-0.17f, 0.026f, 0.03f, 2f), vec4((_e1019 < 0.1f)));
}
let _e1024 = phi_7997_;
tr = _e1024;
}
if _e821 {
let _e1025 = (*p_8)[0u];
tr = select(vec4<f32>(0.7f, 0.056f, -0.03f, 6.1f), vec4<f32>(-0.53f, 0.074f, 0.05f, 1.3f), vec4((_e1025 < 0.1f)));
}
let _e1031 = given.uOwn[2i];
if (_e1031 != 0f) {
if (_e814 < 3i) {
let _e1034 = snAway;
if (_e1034 > 0f) {
param_142 = 0.45f;
param_143 = 0.6f;
param_144 = _e993;
let _e1036 = snS_f((&param_142), (&param_143), (&param_144));
let _e1038 = snAway;
phi_8005_ = mix(1f, (1.7f * _e1036), _e1038);
} else {
let _e1040 = snTall;
phi_8005_ = (1f - (0.3f * _e1040));
}
let _e1044 = phi_8005_;
let _e1046 = tr[1u];
tr[1u] = (_e1046 * _e1044);
} else {
let _e1048 = snAway;
if (_e1048 > 0f) {
let _e1051 = snAway;
phi_8001_ = (1f + (select(0.8f, 1.1f, _e821) * _e1051));
} else {
let _e1054 = snTall;
phi_8001_ = (1f - (0.75f * _e1054));
}
let _e1058 = phi_8001_;
let _e1060 = tr[1u];
tr[1u] = (_e1060 * _e1058);
let _e1062 = snTall;
if (_e1062 > 0f) {
let _e1064 = (_e834 * 0.3f);
let _e1066 = floor((_e842 / _e1064));
param_145 = vec2<f32>(_e1066, (_e818 + 4f));
let _e1069 = hash21_f((&param_145));
let _e1075 = snTall;
let _e1084 = (*p_8);
param_146 = _e1084;
param_147 = ((((_e1066 + 0.25f) + (0.5f * _e1069)) * _e1064) - _e841);
param_148 = (((_e1075 * _e1064) * 0.1f) * (0.5f + (0.8f * _e1069)));
param_149 = (0.06f * (_e1069 - 0.5f));
param_150 = _e829;
param_151 = (_e1069 * 9f);
wdTrunk_f((&param_146), (&param_147), (&param_148), (&param_149), (&param_150), (&param_151));
}
}
}
if ((_e814 > 2i) || (_e993 > 0.25f)) {
let _e1089 = tr[1u];
if (_e1089 > 0.0004f) {
let _e1091 = (*p_8);
param_152 = _e1091;
let _e1093 = tr[0u];
param_153 = _e1093;
let _e1094 = tr[1u];
param_154 = _e1094;
let _e1096 = tr[2u];
param_155 = _e1096;
param_156 = _e829;
let _e1098 = tr[3u];
param_157 = _e1098;
wdTrunk_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157));
}
}
let _e1101 = floor((_e842 / (_e834 * 2.6f)));
param_158 = vec2<f32>(_e1101, (_e818 + 9f));
let _e1104 = hash21_f((&param_158));
let _e1105 = (_e814 < 2i);
if _e1105 {
let _e1108 = (*p_8)[0u];
param_159 = 0.08f;
param_160 = 0.3f;
param_161 = abs((((_e1108 - _e842) + (((_e1101 + 0.5f) * _e834) * 2.6f)) - 0.1f));
let _e1116 = snS_f((&param_159), (&param_160), (&param_161));
phi_8018_ = ((0.3f + (0.34f * _e1104)) * (0.35f + (0.65f * _e1116)));
} else {
phi_8018_ = (0.16f + (0.2f * _e1104));
}
let _e1123 = phi_8018_;
let _e1124 = (_e1031 > 0f);
phi_5964_ = _e1124;
if !(_e1124) {
let _e1128 = given.uOwn[6i];
phi_5964_ = (_e1128 < 0f);
}
let _e1131 = phi_5964_;
phi_8049_ = _e1123;
if _e1131 {
let _e1134 = given.uOwn[6i];
phi_8049_ = max((_e1123 * (1f - max(_e1031, -(_e1134)))), 0.01f);
}
let _e1141 = phi_8049_;
phi_5985_ = _e894;
if _e894 {
phi_5985_ = (_e1104 > (0.3f * _e820));
}
let _e1145 = phi_5985_;
if _e1145 {
let _e1152 = (*p_8)[1u];
let _e1158 = snPx;
param_162 = (vec2<f32>((_e842 - ((((_e1101 + 0.4f) + (0.2f * _e1104)) * _e834) * 2.6f)), ((_e1152 - _e858) + 0.02f)) / vec2(_e1141));
param_163 = (_e1158 / _e1141);
param_164 = (_e1104 * 17f);
param_165 = select(8f, 15f, _e1105);
let _e1162 = wdFir_f((&param_162), (&param_163), (&param_164), (&param_165));
fir = _e1162;
let _e1163 = snBare;
phi_8051_ = vec3<f32>(0.68f, 0.71f, 0.73f);
if (_e1163 > 0f) {
let _e1167 = given.uKind[1i];
let _e1171 = given.uKind[2i];
let _e1176 = snBare;
phi_8051_ = mix(vec3<f32>(0.68f, 0.71f, 0.73f), (mix((_e1167 * _e1167), (_e1171 * _e1171), vec3(_e1104)) * 0.7f), vec3(_e1176));
}
let _e1180 = phi_8051_;
let _e1181 = wdMist;
let _e1182 = wdSnow;
let _e1185 = fir[2u];
let _e1188 = fir[1u];
param_166 = mix(_e1181, mix(vec3<f32>(0.015f, 0.021f, 0.021f), ((_e1180 * _e1182) * _e1185), vec3(_e1188)), vec3(_e829));
let _e1195 = fir[0u];
param_167 = _e1195;
param_168 = mix(22f, 6f, _e820);
snLay_f((&param_166), (&param_167), (&param_168));
}
continue;
} else {
break;
}
continuing {
phi_7971_ = (_e814 - 1i);
}
}
let _e1197 = (*p_8);
let _e1198 = (_e1197 - vec2<f32>(0.1f, 0.12f));
let _e1199 = dot(_e1198, _e1198);
let _e1204 = length(_e1198);
param_169 = 0.048f;
param_170 = 0.034f;
param_171 = _e1204;
let _e1205 = snS_f((&param_169), (&param_170), (&param_171));
let _e1210 = given.uLevel;
let _e1214 = given.uCue;
let _e1217 = ((vec3<f32>(1f, 0.94f, 0.82f) * ((0.25f * exp((_e1199 * -22f))) + (0.16f * _e1205))) * ((0.4f + (0.35f * _e1210)) + (1.8f * _e1214)));
let _e1218 = snNi;
phi_8054_ = _e1217;
if (_e1218 > 0f) {
let _e1222 = given.uKind[0i];
let _e1225 = given.uDrone;
param_172 = (_e1198 * 14f);
let _e1234 = noise_f((&param_172));
param_173 = 0.163f;
param_174 = 0.158f;
param_175 = _e1204;
let _e1237 = snS_f((&param_173), (&param_174), (&param_175));
let _e1241 = snNi;
phi_8054_ = mix(_e1217, (((_e1222 * _e1222) * ((1f + (0.6f * _e1225)) + _e1214)) * ((0.35f * exp((_e1199 * -14f))) + ((0.7f + (0.4f * _e1234)) * _e1237))), vec3(_e1241));
}
let _e1245 = phi_8054_;
let _e1246 = wdMist;
let _e1247 = snDay;
param_176 = (_e1246 + (_e1245 * (1f + _e1247)));
param_177 = 1f;
param_178 = 40f;
snLay_f((&param_176), (&param_177), (&param_178));
return;
}
fn snSky_f(d_1: ptr<function, vec3<f32>>, px: ptr<function, f32>) {
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: vec2<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: f32;
var param_198: f32;
var param_199: vec3<f32>;
var param_200: f32;
var param_201: f32;
var phi_7954_: vec3<f32>;
var phi_7953_: vec3<f32>;
var phi_7956_: vec3<f32>;
var phi_7955_: vec3<f32>;
let _e618 = (*d_1)[1u];
let _e619 = snT;
if (_e619 > 0.01f) {
let _e621 = (*px);
param_179 = (_e621 * 2.6f);
let _e623 = snN_f((&param_179));
param_180 = 0.1f;
param_181 = -0.8f;
let _e626 = (*px);
param_182 = _e626;
let _e627 = snS_f((&param_180), (&param_181), (&param_182));
let _e631 = snHaze;
param_183 = -0.02f;
param_184 = 0.5f;
param_185 = _e618;
let _e633 = snS_f((&param_183), (&param_184), (&param_185));
let _e635 = mix((_e631 * 1.15f), vec3<f32>(0.012f, 0.026f, 0.07f), vec3(_e633));
let _e636 = snDay;
phi_7954_ = _e635;
phi_7953_ = vec3<f32>(0.045f, 0.075f, 0.15f);
if (_e636 > 0f) {
let _e638 = snHaze;
let _e640 = snDay;
let _e643 = snHaze;
let _e645 = snHaze;
param_186 = 0f;
param_187 = 0.7f;
param_188 = _e618;
let _e647 = snS_f((&param_186), (&param_187), (&param_188));
let _e650 = snDay;
phi_7954_ = mix(_e635, mix((_e643 * 1.1f), (_e645 * vec3<f32>(0.42f, 0.55f, 0.72f)), vec3(_e647)), vec3(_e650));
phi_7953_ = mix(vec3<f32>(0.045f, 0.075f, 0.15f), (_e638 * 0.62f), vec3(_e640));
}
let _e654 = phi_7954_;
let _e656 = phi_7953_;
let _e657 = snNi;
phi_7956_ = _e654;
phi_7955_ = _e656;
if (_e657 > 0f) {
let _e659 = (*d_1);
let _e663 = given.uOwn[5i];
let _e671 = (_e659.xy - vec2<f32>(0.16f, ((0.2f - (0.14f * max(_e663, 0f))) - (0.12f * min(_e663, 0f)))));
let _e674 = given.uKind[0i];
let _e676 = snNi;
let _e681 = dot(_e671, _e671);
let _e687 = given.uDrone;
param_189 = (_e671 * 16f);
let _e691 = noise_f((&param_189));
param_190 = 0.152f;
param_191 = 0.147f;
param_192 = length(_e671);
let _e695 = snS_f((&param_190), (&param_191), (&param_192));
let _e703 = snNi;
phi_7956_ = mix(_e654, ((_e654 * 0.4f) + ((_e674 * _e674) * (((0.5f * exp((_e681 * -5f))) * (0.6f + _e687)) + (((0.75f + (0.4f * _e691)) * _e695) * (0.8f + (0.6f * _e687)))))), vec3(_e703));
phi_7955_ = (_e656 * (1f - (0.6f * _e676)));
}
let _e707 = phi_7956_;
let _e709 = phi_7955_;
let _e710 = (*px);
param_193 = (_e710 * 60f);
let _e712 = snN_f((&param_193));
let _e714 = (*px);
param_194 = (_e714 * 9f);
let _e716 = snN_f((&param_194));
param_195 = ((((0.05f + (0.05f * _e623)) + (0.06f * _e627)) - _e618) + ((0.03f * _e712) * _e716));
let _e719 = snIn_f((&param_195));
param_196 = _e709;
param_197 = (_e719 * 0.85f);
param_198 = 45f;
snLay_f((&param_196), (&param_197), (&param_198));
param_199 = _e707;
param_200 = 1f;
param_201 = 60f;
snLay_f((&param_199), (&param_200), (&param_201));
}
return;
}
fn snFar_f(c_8: ptr<function, vec3<f32>>, z_1: ptr<function, f32>) -> vec3<f32> {
let _e594 = (*z_1);
let _e598 = given.uSpace;
(*z_1) = (1f + (max((_e594 - 4f), 0f) * mix(0.013f, 0.03f, _e598)));
let _e602 = snHaze;
let _e603 = (*c_8);
let _e604 = (*z_1);
let _e605 = (*z_1);
return mix(_e602, _e603, vec3((1f / (_e604 * _e605))));
}
fn snPut_f(alb: ptr<function, vec3<f32>>, w_2: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, a_5: ptr<function, f32>) {
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: f32;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: f32;
var phi_7847_: vec3<f32>;
var phi_7848_: vec3<f32>;
let _e603 = (*n_1)[1u];
let _e607 = mix(vec3<f32>(0.018f, 0.034f, 0.075f), vec3<f32>(0.062f, 0.118f, 0.255f), vec3((0.5f + (0.5f * _e603))));
let _e608 = (*w_2);
let _e609 = (vec3<f32>(-1.5f, 3.75f, 7.2f) - _e608);
let _e610 = snDay;
phi_7847_ = _e607;
if (_e610 > 0f) {
let _e612 = (*n_1)[1u];
let _e617 = (*n_1);
let _e622 = snDay;
phi_7847_ = mix(_e607, (mix(vec3<f32>(0.12f, 0.13f, 0.15f), vec3<f32>(0.8f, 0.84f, 0.9f), vec3((0.5f + (0.5f * _e612)))) + (vec3<f32>(0.75f, 0.68f, 0.55f) * max(dot(_e617, vec3<f32>(0.62f, 0.62f, -0.48f)), 0f))), vec3(_e622));
}
let _e626 = phi_7847_;
let _e627 = snNi;
phi_7848_ = _e626;
if (_e627 > 0f) {
let _e632 = given.uKind[0i];
let _e634 = (*n_1)[1u];
let _e638 = (*n_1)[2u];
let _e644 = snNi;
phi_7848_ = mix(_e626, ((_e626 * 0.25f) + ((_e632 * _e632) * ((0.1f * max(_e634, 0f)) + (0.2f * max(_e638, 0f))))), vec3(_e644));
}
let _e648 = phi_7848_;
let _e649 = (*alb);
let _e650 = snFire;
let _e652 = (*n_1);
let _e662 = (*w_2);
param_202 = _e662;
let _e663 = snReach_f((&param_202));
param_203 = (_e649 * (_e648 + (((_e650 * 1.9f) * max((((dot(_e652, _e609) * inverseSqrt((dot(_e609, _e609) + 0.01f))) * 0.8f) + 0.2f), 0f)) * _e663)));
let _e668 = (*w_2)[2u];
param_204 = _e668;
let _e669 = snFar_f((&param_203), (&param_204));
param_205 = _e669;
let _e670 = (*a_5);
param_206 = _e670;
let _e671 = (*w_2)[2u];
param_207 = _e671;
snLay_f((&param_205), (&param_206), (&param_207));
return;
}
fn snBox_f(x_3: ptr<function, f32>, a_6: ptr<function, f32>, b_5: ptr<function, f32>, f_2: ptr<function, f32>) -> f32 {
let _e596 = (*x_3);
let _e597 = (*a_6);
let _e599 = (*f_2);
let _e603 = (*b_5);
let _e604 = (*x_3);
let _e606 = (*f_2);
return (clamp((((_e596 - _e597) / _e599) + 0.5f), 0f, 1f) * clamp((((_e603 - _e604) / _e606) + 0.5f), 0f, 1f));
}
fn snWarm_f(k_2: ptr<function, i32>) -> vec3<f32> {
let _e593 = (*k_2);
let _e596 = given.uKind[_e593];
return mix(vec3<f32>(1f, 0.48f, 0.12f), ((_e596 * _e596) * 1.8f), vec3<f32>(0.22f, 0.22f, 0.22f));
}
fn snHouses_f(d_2: ptr<function, vec3<f32>>) {
var box: vec4<f32>;
var hgt: vec2<f32>;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var w_3: vec3<f32>;
var q_5: vec2<f32>;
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
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var aq: vec2<f32>;
var param_246: i32;
var param_247: i32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: f32;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: f32;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var param_261: vec3<f32>;
var param_262: f32;
var param_263: vec2<f32>;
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
var param_278: vec3<f32>;
var param_279: vec3<f32>;
var param_280: vec3<f32>;
var param_281: f32;
var phi_1988_: bool;
var phi_1997_: bool;
var phi_2006_: bool;
var phi_7849_: i32;
var phi_7851_: vec2<f32>;
var phi_7850_: vec4<f32>;
var phi_7852_: vec4<f32>;
var phi_7853_: vec4<f32>;
var phi_7854_: vec4<f32>;
var phi_7855_: vec4<f32>;
var phi_7862_: f32;
var phi_7865_: i32;
var phi_7886_: f32;
var phi_7867_: f32;
var phi_7902_: f32;
var phi_7901_: f32;
var phi_7872_: f32;
var phi_7903_: f32;
var phi_7919_: vec3<f32>;
var phi_7912_: f32;
var phi_7905_: f32;
var phi_7900_: f32;
var phi_7896_: f32;
var phi_7893_: f32;
var phi_7890_: f32;
var phi_7881_: f32;
var phi_7898_: f32;
var phi_7915_: f32;
var phi_2812_: bool;
var phi_7926_: vec3<f32>;
var phi_7934_: vec3<f32>;
let _e673 = (*d_2)[1u];
let _e678 = given.uOwn[2i];
let _e680 = snE;
let _e682 = ((_e678 <= 0f) && (_e680 == 2.5f));
phi_1988_ = _e682;
if _e682 {
let _e683 = (*d_2)[1u];
phi_1988_ = (_e683 < -0.11f);
}
let _e686 = phi_1988_;
phi_1997_ = _e686;
if _e686 {
let _e688 = (*d_2)[0u];
phi_1997_ = (_e688 > (_e673 * 1.68f));
}
let _e692 = phi_1997_;
phi_2006_ = _e692;
if _e692 {
let _e694 = (*d_2)[0u];
phi_2006_ = (_e694 < (_e673 * -1.04f));
}
let _e698 = phi_2006_;
let _e700 = (*d_2)[0u];
phi_7849_ = select(0i, 1i, (_e700 < 0f));
loop {
let _e704 = phi_7849_;
let _e707 = given.uOwn[5i];
let _e711 = snT;
if (((_e704 < select(4i, 9i, (_e707 > 0f))) && (_e711 > 0.01f)) && !(_e698)) {
let _e716 = (_e704 == 0i);
if _e716 {
phi_7855_ = vec4<f32>(2.9f, 2.5f, 3.3f, 12.5f);
} else {
if (_e704 == 1i) {
phi_7854_ = vec4<f32>(4.6f, 3f, 10.5f, 17f);
} else {
if (_e704 == 2i) {
phi_7853_ = vec4<f32>(3.4f, 2.3f, 14.5f, 21f);
} else {
if (_e704 > 5i) {
if (_e704 == 7i) {
phi_7851_ = vec2<f32>(22f, 29f);
} else {
phi_7851_ = select(vec2<f32>(33f, 41f), vec2<f32>(27f, 33f), vec2((_e704 == 6i)));
}
let _e729 = phi_7851_;
phi_7852_ = vec4<f32>(((f32((_e704 - 6i)) * 3f) + 6f), 2.3f, _e729.x, _e729.y);
} else {
if (_e704 == 5i) {
phi_7850_ = vec4<f32>(9.5f, 2.5f, 21f, 28f);
} else {
phi_7850_ = vec4<f32>(select(-2.6f, -2.8f, (_e704 == 4i)), 2.7f, 25f, 31f);
}
let _e738 = phi_7850_;
phi_7852_ = _e738;
}
let _e740 = phi_7852_;
phi_7853_ = _e740;
}
let _e742 = phi_7853_;
phi_7854_ = _e742;
}
let _e744 = phi_7854_;
phi_7855_ = _e744;
}
let _e746 = phi_7855_;
box = _e746;
let _e747 = (_e704 == 1i);
hgt = select(vec2<f32>(2.8f, 2.3f), vec2<f32>(3.1f, 2.6f), vec2(_e747));
if (_e678 != 0f) {
let _e751 = snTall;
let _e754 = hgt[0u];
hgt[0u] = (_e754 + (_e751 * 2.7f));
let _e756 = snAway;
let _e758 = hgt;
hgt = (_e758 * (1f - _e756));
let _e760 = snTall;
if _e747 {
phi_7862_ = 1.5f;
} else {
phi_7862_ = select(0f, 0.6f, (_e704 < 3i));
}
let _e764 = phi_7862_;
let _e767 = box[0u];
box[0u] = (_e767 - (_e760 * _e764));
let _e769 = snAway;
let _e771 = snAway;
let _e774 = box[2u];
box[2u] = (_e774 + ((30f * _e769) * _e771));
let _e776 = snAway;
let _e778 = snAway;
let _e781 = box[3u];
box[3u] = (_e781 + ((30f * _e776) * _e778));
}
if ((_e704 > 2i) && (_e704 < 5i)) {
phi_7865_ = 3i;
} else {
phi_7865_ = select(2i, 1i, _e716);
}
let _e788 = phi_7865_;
let _e795 = select(1f, -1f, (((_e747 || (_e704 == 4i)) || (_e704 == 5i)) || (_e704 == 8i)));
let _e796 = (*d_2)[0u];
let _e797 = (_e796 * _e795);
let _e799 = box[0u];
let _e801 = box[1u];
let _e803 = hgt[1u];
let _e804 = (_e803 / _e801);
let _e805 = snDr;
let _e807 = (0.26f + (0.12f * _e805));
let _e808 = snDr;
let _e810 = (0.32f + (0.3f * _e808));
let _e811 = snAway;
let _e812 = snBare;
phi_7886_ = _e810;
phi_7867_ = _e807;
if ((_e811 + _e812) > 0f) {
let _e815 = snAway;
let _e819 = snAway;
let _e821 = snBare;
phi_7886_ = (_e810 * (1f - max((0.9f * _e819), (0.8f * _e821))));
phi_7867_ = (_e807 * (1f - (0.9f * _e815)));
}
let _e827 = phi_7886_;
let _e829 = phi_7867_;
let _e831 = hgt[0u];
let _e832 = (_e831 + _e829);
let _e833 = (_e799 - 0.45f);
let _e835 = (_e832 - (_e804 * 0.45f));
let _e837 = box[2u];
let _e838 = (_e797 * _e837);
let _e839 = snE;
let _e840 = (*d_2)[1u];
let _e842 = (_e839 + (_e840 * _e837));
let _e844 = ((_e838 - _e799) - _e801);
let _e845 = (_e844 / _e801);
let _e846 = snPx;
let _e847 = (_e846 * _e837);
let _e848 = hgt[0u];
let _e849 = hgt[1u];
let _e850 = abs(_e845);
let _e851 = (1f - _e850);
let _e853 = (_e848 + (_e849 * _e851));
param_208 = (_e853 - 0.5f);
param_209 = _e853;
param_210 = _e842;
let _e855 = snS_f((&param_208), (&param_209), (&param_210));
param_211 = _e842;
param_212 = (_e853 - 0.04f);
param_213 = (_e853 + (_e829 * 1.15f));
param_214 = _e847;
let _e864 = snBox_f((&param_211), (&param_212), (&param_213), (&param_214));
let _e865 = (clamp(((((1.12f - _e850) * _e801) / _e847) + 0.5f), 0f, 1f) * _e864);
param_215 = _e842;
param_216 = 0f;
param_217 = _e853;
param_218 = _e847;
let _e872 = snBox_f((&param_215), (&param_216), (&param_217), (&param_218));
let _e874 = max(_e865, (clamp((((_e851 * _e801) / _e847) + select(0.5f, 1f, (_e845 < 0f))), 0f, 1f) * _e872));
w_3 = vec3<f32>((_e838 * _e795), _e842, _e837);
let _e877 = hgt[0u];
q_5 = vec2<f32>(_e844, ((_e842 - _e877) - 0.15f));
let _e882 = q_5[1u];
phi_7901_ = 0.8f;
if (_e882 < -0.65f) {
let _e885 = q_5[0u];
q_5 = vec2<f32>((abs(_e885) - (_e801 * 0.48f)), (_e842 - 1.5f));
let _e891 = snTall;
phi_7902_ = 0.36f;
if ((_e891 > 0f) && (_e842 > 2.85f)) {
let _e895 = q_5[1u];
q_5[1u] = (_e895 - 2.7f);
phi_7902_ = 0.7f;
}
let _e898 = phi_7902_;
phi_7901_ = _e898;
}
let _e900 = phi_7901_;
phi_7919_ = vec3<f32>(0f, 0f, -0.9f);
phi_7912_ = _e855;
phi_7905_ = _e847;
phi_7900_ = _e900;
phi_7896_ = _e874;
phi_7893_ = _e837;
phi_7890_ = _e842;
phi_7881_ = _e865;
if ((_e874 < 0.5f) && (_e797 > 0.01f)) {
let _e904 = (_e833 / _e797);
let _e905 = snE;
let _e906 = (*d_2)[1u];
let _e909 = box[2u];
let _e911 = snPx;
param_219 = _e904;
param_220 = (_e909 - 0.25f);
let _e915 = box[3u];
param_221 = _e915;
param_222 = ((_e911 * _e904) / _e797);
let _e916 = snBox_f((&param_219), (&param_220), (&param_221), (&param_222));
let _e927 = snPx;
param_223 = (_e905 + (_e906 * _e904));
param_224 = (((_e835 - _e829) - (0.03f * sin((_e904 * 2.1f)))) - (0.03f * sin((_e904 * 5.3f))));
param_225 = (_e835 + 0.02f);
param_226 = (_e927 * _e904);
let _e929 = snBox_f((&param_223), (&param_224), (&param_225), (&param_226));
let _e930 = (_e916 * _e929);
let _e931 = (_e799 / _e797);
let _e932 = snE;
let _e933 = (*d_2)[1u];
let _e935 = (_e932 + (_e933 * _e931));
let _e936 = snPx;
let _e938 = ((_e936 * _e931) / _e797);
let _e939 = box[2u];
param_227 = _e931;
param_228 = (_e939 - 0.1f);
let _e941 = box[3u];
param_229 = _e941;
param_230 = _e938;
let _e942 = snBox_f((&param_227), (&param_228), (&param_229), (&param_230));
let _e946 = (2.5f + (((_e835 - 2.6f) * _e799) / _e833));
let _e947 = snE;
if (_e947 == 2.5f) {
phi_7872_ = 0f;
} else {
phi_7872_ = max(((_e832 - 0.1f) - _e946), 0f);
}
let _e953 = phi_7872_;
let _e955 = snPx;
param_231 = _e935;
param_232 = 0f;
param_233 = (_e946 + _e953);
param_234 = (_e955 * _e931);
let _e957 = snBox_f((&param_231), (&param_232), (&param_233), (&param_234));
w_3 = vec3<f32>((_e799 * _e795), _e935, _e931);
let _e965 = box[2u];
let _e967 = ((_e931 - _e965) * 0.32258067f);
q_5 = vec2<f32>(((fract(_e967) - 0.5f) * 3.1f), (_e935 - 1.7f));
let _e976 = fract(((floor(_e967) * 0.382f) + 0.45f));
let _e977 = snTall;
phi_7903_ = _e976;
if ((_e977 > 0f) && (_e935 > 3.05f)) {
let _e981 = q_5[1u];
q_5[1u] = (_e981 - 2.7f);
phi_7903_ = fract((_e976 + 0.55f));
}
let _e986 = phi_7903_;
let _e987 = hgt[0u];
param_235 = (_e987 - 0.7f);
let _e989 = hgt[0u];
param_236 = _e989;
param_237 = _e935;
let _e990 = snS_f((&param_235), (&param_236), (&param_237));
let _e992 = q_5[0u];
param_238 = _e992;
param_239 = -0.54f;
param_240 = 0.54f;
param_241 = _e938;
let _e993 = snBox_f((&param_238), (&param_239), (&param_240), (&param_241));
let _e994 = snPx;
let _e996 = q_5[1u];
param_242 = _e996;
param_243 = -0.67f;
param_244 = -0.53f;
param_245 = (_e994 * _e931);
let _e997 = snBox_f((&param_242), (&param_243), (&param_244), (&param_245));
phi_7919_ = vec3<f32>(-(_e795), 0f, 0f);
phi_7912_ = _e990;
phi_7905_ = _e938;
phi_7900_ = _e986;
phi_7896_ = max(_e874, max(_e930, (_e942 * _e957)));
phi_7893_ = _e931;
phi_7890_ = _e935;
phi_7881_ = max(_e930, (_e993 * _e997));
}
let _e1001 = phi_7919_;
let _e1003 = phi_7912_;
let _e1005 = phi_7905_;
let _e1007 = phi_7900_;
let _e1009 = phi_7896_;
let _e1011 = phi_7893_;
let _e1013 = phi_7890_;
let _e1015 = phi_7881_;
let _e1017 = w_3[0u];
let _e1020 = w_3[2u];
let _e1027 = snPx;
let _e1036 = min((max(_e1015, clamp(((((_e827 + (0.06f * sin(((_e1017 * 2f) + (_e1020 * 1.3f))))) - _e1013) / ((_e1027 * _e1011) + 0.06f)) + 0.5f), 0f, 1f)) / max(_e1009, 0.001f)), 1f);
let _e1037 = q_5;
aq = abs(_e1037);
param_246 = _e788;
let _e1039 = snWarm_f((&param_246));
param_247 = _e788;
let _e1040 = snKind_f((&param_247));
if (_e788 == 3i) {
let _e1045 = given.uMic;
phi_7898_ = _e1045;
} else {
phi_7898_ = 0f;
}
let _e1047 = phi_7898_;
param_248 = 0.3f;
param_249 = 0.55f;
param_250 = _e1007;
let _e1050 = snS_f((&param_248), (&param_249), (&param_250));
let _e1053 = q_5[1u];
param_251 = 0.08f;
param_252 = 0.3f;
let _e1058 = aq[0u];
param_253 = _e1058;
let _e1059 = snS_f((&param_251), (&param_252), (&param_253));
let _e1063 = aq[0u];
let _e1068 = q_5[1u];
param_254 = mix(vec3<f32>(0.02f, 0.02f, 0.03f), ((((_e1039 * ((0.3f + (1.9f * _e1040)) + _e1047)) * mix(0.06f, 1f, _e1050)) * (0.75f + (0.6f * _e1053))) * (0.75f + (0.25f * _e1059))), vec3(min(clamp((((_e1063 - 0.03f) / _e1005) + 0.5f), 0f, 1f), clamp((((abs((_e1068 - 0.12f)) - 0.03f) / _e1005) + 0.5f), 0f, 1f))));
param_255 = _e1011;
let _e1078 = snFar_f((&param_254), (&param_255));
let _e1081 = aq[0u];
let _e1088 = aq[1u];
param_256 = _e1078;
param_257 = (((_e1009 * (1f - _e1036)) * clamp((((0.42f - _e1081) / _e1005) + 0.5f), 0f, 1f)) * clamp((((0.55f - _e1088) / _e1005) + 0.5f), 0f, 1f));
param_258 = _e1011;
snLay_f((&param_256), (&param_257), (&param_258));
let _e1097 = snDay;
if (_e1097 > 0f) {
let _e1099 = snDay;
phi_7915_ = (1f + (1.4f * _e1099));
} else {
phi_7915_ = 1f;
}
let _e1103 = phi_7915_;
let _e1105 = snTop;
param_259 = mix(((vec3<f32>(0.19f, 0.165f, 0.15f) * (1f - (0.5f * _e1003))) * _e1103), _e1105, vec3(_e1036));
let _e1112 = w_3;
param_260 = _e1112;
param_261 = normalize((_e1001 + vec3<f32>(0f, (1.4f * _e1036), 0f)));
param_262 = _e1009;
snPut_f((&param_259), (&param_260), (&param_261), (&param_262));
let _e1113 = (*d_2)[1u];
let _e1115 = (_e1113 - (_e804 * _e797));
let _e1118 = snE;
let _e1120 = abs(_e1115);
let _e1123 = (((_e832 - (_e804 * _e799)) - _e1118) / select(_e1115, 0.001f, (_e1120 < 0.001f)));
let _e1124 = (_e797 * _e1123);
let _e1126 = snPx;
let _e1130 = ((((_e1123 * _e804) * _e1126) / max(_e1120, 0.001f)) + 0.02f);
let _e1133 = ((_e1115 < 0f) && (_e1123 > 0.5f));
phi_2812_ = _e1133;
if _e1133 {
let _e1135 = box[3u];
phi_2812_ = (_e1123 < (_e1135 + 2f));
}
let _e1139 = phi_2812_;
if _e1139 {
let _e1140 = snE;
if (_e1140 > 2.6f) {
let _e1142 = snTop;
let _e1143 = snE;
phi_7934_ = (_e1142 * (1f - (0.07f * (_e1143 - 2.5f))));
} else {
let _e1148 = snBare;
if (_e1148 > 0f) {
let _e1150 = snTop;
let _e1151 = snBare;
param_263 = vec2<f32>((_e1123 * 3f), (_e1124 * 2.2f));
let _e1161 = noise_f((&param_263));
param_264 = 0.4f;
param_265 = 0f;
param_266 = (abs((fract(((_e1124 - _e833) * 2.2f)) - 0.5f)) + (0.15f * _e1161));
let _e1164 = snS_f((&param_264), (&param_265), (&param_266));
param_267 = 30f;
param_268 = 8f;
param_269 = _e1123;
let _e1166 = snS_f((&param_267), (&param_268), (&param_269));
phi_7926_ = (_e1150 * (1f - (((0.45f * _e1151) * _e1164) * _e1166)));
} else {
let _e1170 = snTop;
phi_7926_ = _e1170;
}
let _e1172 = phi_7926_;
phi_7934_ = _e1172;
}
let _e1174 = phi_7934_;
let _e1176 = snE;
let _e1177 = (*d_2)[1u];
let _e1187 = snPx;
param_270 = _e1124;
param_271 = (_e799 - 0.65f);
param_272 = (_e799 + _e801);
param_273 = (((_e1187 * _e1123) * 1.5f) + (_e1130 * abs(_e797)));
let _e1193 = snBox_f((&param_270), (&param_271), (&param_272), (&param_273));
let _e1194 = box[2u];
param_274 = _e1123;
param_275 = (_e1194 - 0.25f);
let _e1197 = box[3u];
param_276 = _e1197;
param_277 = _e1130;
let _e1198 = snBox_f((&param_274), (&param_275), (&param_276), (&param_277));
param_278 = _e1174;
param_279 = vec3<f32>((_e1124 * _e795), (_e1176 + (_e1177 * _e1123)), _e1123);
param_280 = normalize(vec3<f32>((-(_e804) * _e795), 1f, 0f));
param_281 = (_e1193 * _e1198);
snPut_f((&param_278), (&param_279), (&param_280), (&param_281));
}
continue;
} else {
break;
}
continuing {
phi_7849_ = (_e704 + select(2i, 1i, (_e704 > 1i)));
}
}
return;
}
fn hash11_f(n_2: ptr<function, f32>) -> f32 {
let _e593 = (*n_2);
return fract((sin((_e593 * 127.1f)) * 43758.547f));
}
fn snWall_f(d_3: ptr<function, vec3<f32>>) {
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var e: vec2<f32>;
var param_287: vec2<f32>;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var param_295: vec3<f32>;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: vec3<f32>;
var param_302: vec3<f32>;
var param_303: vec3<f32>;
var param_304: f32;
var phi_3391_: bool;
var phi_7949_: f32;
var phi_7950_: f32;
let _e618 = (*d_3)[1u];
let _e620 = (*d_3)[0u];
let _e622 = snT;
let _e624 = ((_e620 < -0.01f) && (_e622 > 0.01f));
phi_3391_ = _e624;
if _e624 {
let _e625 = snE;
phi_3391_ = ((_e618 * _e625) < 0f);
}
let _e629 = phi_3391_;
if _e629 {
let _e630 = snDr;
let _e632 = (1.98f + (0.14f * _e630));
let _e633 = snAway;
phi_7949_ = _e632;
if (_e633 > 0f) {
let _e635 = snAway;
phi_7949_ = (_e632 * (1f - (0.97f * _e635)));
}
let _e640 = phi_7949_;
let _e641 = (*d_3)[0u];
let _e642 = (-2.95f / _e641);
let _e643 = snE;
let _e644 = (*d_3)[1u];
let _e646 = (_e643 + (_e644 * _e642));
let _e647 = snPx;
let _e648 = (_e647 * _e642);
param_282 = _e646;
param_283 = 0f;
param_284 = _e640;
param_285 = _e648;
let _e649 = snBox_f((&param_282), (&param_283), (&param_284), (&param_285));
let _e651 = (*d_3)[0u];
let _e657 = (_e649 * clamp((((15.5f - _e642) / (_e648 / -(_e651))) + 0.5f), 0f, 1f));
if (_e657 > 0f) {
let _e659 = (_e646 * 4.347826f);
let _e660 = floor(_e659);
param_286 = _e660;
let _e668 = hash11_f((&param_286));
let _e671 = vec2<f32>((((-5.673077f / _e641) + (0.5f * (_e660 - (floor((_e660 / 2f)) * 2f)))) + (0.3f * _e668)), _e659);
e = fract(_e671);
param_287 = floor(_e671);
let _e674 = hash21_f((&param_287));
param_288 = (-8.85f / _e641);
let _e676 = snN_f((&param_288));
let _e679 = snAway;
let _e684 = snDay;
let _e689 = e[0u];
let _e690 = e[0u];
let _e695 = e[1u];
let _e696 = e[1u];
param_289 = 0.02f;
param_290 = 0.2f;
param_291 = min((min(_e689, (1f - _e690)) * 2.2f), min(_e695, (1f - _e696)));
let _e700 = snS_f((&param_289), (&param_290), (&param_291));
let _e704 = (_e646 - ((1.71f - (0.04f * _e676)) - (1.7f * _e679)));
let _e708 = snDr;
param_292 = (-2.065f / _e641);
let _e712 = snN_f((&param_292));
let _e721 = snTop;
let _e722 = vec3(max(clamp(((_e704 / _e648) + 0.5f), 0f, 1f), clamp((((((0.2f + (0.4f * _e708)) + (0.3f * _e712)) - _e646) / (_e648 + 0.03f)) + 0.5f), 0f, 1f)));
if (_e646 > 1f) {
phi_7950_ = (_e704 * 5f);
} else {
phi_7950_ = 0.9f;
}
let _e731 = phi_7950_;
param_293 = mix(((mix(vec3<f32>(0.1f, 0.09f, 0.085f), vec3<f32>(0.22f, 0.19f, 0.17f), vec3(_e674)) * (1f + (1.5f * _e684))) * (0.45f + (0.55f * _e700))), _e721, _e722);
param_294 = vec3<f32>(-2.95f, _e646, _e642);
param_295 = normalize(mix(vec3<f32>(1f, (0.3f * (_e674 - 0.5f)), 0f), vec3<f32>(0.8f, _e731, 0f), _e722));
param_296 = _e657;
snPut_f((&param_293), (&param_294), (&param_295), (&param_296));
}
let _e735 = snE;
let _e738 = ((_e640 - _e735) / min(_e618, -0.002f));
if (_e618 < 0f) {
let _e740 = (*d_3)[0u];
let _e743 = (*d_3)[0u];
let _e745 = snPx;
param_297 = (_e743 * _e738);
param_298 = -3.5f;
param_299 = -2.85f;
param_300 = ((_e745 * _e738) * 2f);
let _e748 = snBox_f((&param_297), (&param_298), (&param_299), (&param_300));
let _e752 = snTop;
param_301 = _e752;
param_302 = vec3<f32>((_e740 * _e738), _e640, _e738);
param_303 = vec3<f32>(0f, 1f, 0f);
param_304 = (_e748 * clamp((15.5f - _e738), 0f, 1f));
snPut_f((&param_301), (&param_302), (&param_303), (&param_304));
}
}
return;
}
fn snAt_f(d_4: ptr<function, vec3<f32>>, l_1: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e594 = (*d_4);
let _e596 = (*l_1);
let _e598 = snE;
let _e602 = (*l_1)[2u];
return (_e594.xy - ((_e596.xy - vec2<f32>(0f, _e598)) / vec2(_e602)));
}
fn snStreetLamp_f(q_6: ptr<function, vec2<f32>>) {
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
var param_316: vec3<f32>;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: vec3<f32>;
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
var param_349: vec3<f32>;
var param_350: f32;
var param_351: f32;
let _e641 = (*q_6)[0u];
if (abs((_e641 + 0.05f)) < 0.12f) {
let _e645 = (*q_6)[0u];
let _e646 = (_e645 + 0.1f);
let _e647 = snDr;
let _e648 = (*q_6);
let _e651 = (length((_e648 + vec2<f32>(0.05f, 0f))) - 0.05f);
let _e652 = (*q_6)[0u];
let _e655 = min((abs(_e652) * 27.777779f), 1f);
let _e657 = (-0.026f * pow(_e655, 1.7f));
let _e666 = (*q_6)[1u];
param_305 = _e666;
param_306 = _e657;
param_307 = (_e657 + ((0.009f + (0.005f * _e647)) * (1f - ((_e655 * _e655) * _e655))));
let _e667 = snPx;
param_308 = _e667;
let _e668 = snBox_f((&param_305), (&param_306), (&param_307), (&param_308));
param_309 = _e651;
param_310 = 0.002f;
param_311 = (0.006f + (0.003f * _e647));
let _e673 = snPx;
param_312 = _e673;
let _e674 = snBox_f((&param_309), (&param_310), (&param_311), (&param_312));
param_313 = 0.012f;
param_314 = 0.03f;
let _e675 = (*q_6)[1u];
param_315 = _e675;
let _e676 = snS_f((&param_313), (&param_314), (&param_315));
param_316 = vec3<f32>(0.1f, 0.16f, 0.3f);
param_317 = max((_e668 * step(_e655, 0.999f)), (_e674 * _e676));
param_318 = 7.2f;
snLay_f((&param_316), (&param_317), (&param_318));
let _e679 = snFire;
let _e690 = (*q_6)[1u];
param_319 = ((((0.016f * exp((((-0.1f - _e645) * _e646) * 1100f))) + (0.006f * _e647)) - 0.579f) - _e690);
let _e692 = snIn_f((&param_319));
param_320 = -0.6f;
param_321 = -0.576f;
let _e693 = (*q_6)[1u];
param_322 = _e693;
let _e694 = snS_f((&param_320), (&param_321), (&param_322));
param_323 = 0.055f;
param_324 = 0.02f;
param_325 = abs(_e646);
let _e697 = snS_f((&param_323), (&param_324), (&param_325));
param_326 = (vec3<f32>(0.06f, 0.1f, 0.2f) + (_e679 * 0.056f));
param_327 = ((_e692 * _e694) * _e697);
param_328 = 7.2f;
snLay_f((&param_326), (&param_327), (&param_328));
let _e699 = (*q_6)[1u];
let _e706 = (*q_6)[0u];
param_329 = ((0.036f - (0.03f * sqrt(clamp(((_e699 * 38.461536f) + 1f), 0f, 1f)))) - abs(_e706));
let _e709 = snIn_f((&param_329));
let _e710 = (*q_6)[1u];
param_330 = _e710;
param_331 = -0.026f;
param_332 = 0.001f;
let _e711 = snPx;
param_333 = _e711;
let _e712 = snBox_f((&param_330), (&param_331), (&param_332), (&param_333));
param_334 = _e646;
param_335 = -0.0048f;
param_336 = 0.0048f;
let _e714 = snPx;
param_337 = _e714;
let _e715 = snBox_f((&param_334), (&param_335), (&param_336), (&param_337));
let _e716 = (*q_6)[1u];
param_338 = _e716;
param_339 = -0.574f;
param_340 = 0f;
let _e717 = snPx;
param_341 = _e717;
let _e718 = snBox_f((&param_338), (&param_339), (&param_340), (&param_341));
let _e721 = snFire;
param_342 = 0f;
param_343 = 0.005f;
param_344 = _e646;
let _e723 = snS_f((&param_342), (&param_343), (&param_344));
param_345 = -0.03f;
param_346 = -0.2f;
let _e725 = (*q_6)[1u];
param_347 = _e725;
let _e726 = snS_f((&param_345), (&param_346), (&param_347));
param_348 = (0.0032f - abs(_e651));
let _e731 = snIn_f((&param_348));
let _e732 = (*q_6)[1u];
param_349 = (vec3<f32>(0.006f, 0.008f, 0.013f) + (((_e721 * 0.008f) * _e723) * _e726));
param_350 = max(max((_e709 * _e712), (_e715 * _e718)), (_e731 * step(0f, _e732)));
param_351 = 7.2f;
snLay_f((&param_349), (&param_350), (&param_351));
}
return;
}
fn snLamps_f(d_5: ptr<function, vec3<f32>>) {
var param_352: vec3<f32>;
var param_353: vec3<f32>;
var param_354: vec2<f32>;
var l_2: vec3<f32>;
var q_7: vec2<f32>;
var param_355: vec3<f32>;
var param_356: vec3<f32>;
var param_357: vec2<f32>;
var phi_7947_: f32;
let _e601 = snCol;
let _e602 = snT;
let _e603 = snZ;
let _e604 = (*d_5);
param_352 = _e604;
param_353 = vec3<f32>(-1.5f, 3.75f, 7.2f);
let _e605 = snAt_f((&param_352), (&param_353));
param_354 = (_e605 - vec2<f32>(0f, 0.035f));
snStreetLamp_f((&param_354));
let _e609 = given.uOwn[6i];
if (_e609 < 0f) {
let _e611 = snCol;
let _e612 = -(_e609);
snCol = mix(_e611, _e601, vec3(_e612));
let _e615 = snT;
snT = mix(_e615, _e602, _e612);
if (_e609 < -0.6f) {
snZ = _e603;
}
}
if (_e609 > 0f) {
phi_7947_ = 1f;
loop {
let _e620 = phi_7947_;
if (_e620 < 5.5f) {
let _e630 = vec3<f32>(select(-1.5f, 2.1f, ((_e620 - (floor((_e620 / 2f)) * 2f)) > 0.5f)), 3.75f, (7.2f + (3f * _e620)));
l_2 = _e630;
let _e632 = l_2[2u];
let _e633 = (_e632 * 0.1388889f);
let _e634 = snPx;
let _e635 = (*d_5);
param_355 = _e635;
param_356 = _e630;
let _e636 = snAt_f((&param_355), (&param_356));
let _e637 = (_e636 * _e633);
q_7 = _e637;
let _e638 = snT;
let _e640 = snFire;
let _e642 = dot(_e637, _e637);
let _e647 = length(_e637);
let _e654 = snCol;
snCol = (_e654 + ((_e640 * (_e638 * _e609)) * ((0.55f * exp((_e642 * -3600f))) + (0.02f * exp((_e647 * -9f))))));
let _e657 = l_2[0u];
if (_e657 > 0f) {
let _e660 = q_7[0u];
q_7[0u] = -(_e660);
}
let _e662 = snCol;
let _e663 = snT;
let _e664 = snPx;
snPx = (_e664 * _e633);
let _e666 = q_7;
param_357 = (_e666 - vec2<f32>(0f, 0.035f));
snStreetLamp_f((&param_357));
snPx = _e634;
let _e668 = snCol;
snCol = mix(_e662, _e668, vec3(_e609));
let _e671 = snT;
snT = mix(_e663, _e671, _e609);
continue;
} else {
break;
}
continuing {
phi_7947_ = (_e620 + 1f);
}
}
}
return;
}
fn snMirror_f(d_6: ptr<function, vec3<f32>>, g_1: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> vec3<f32> {
var param_358: vec2<f32>;
var param_359: vec2<f32>;
var param_360: vec3<f32>;
var v: vec2<f32>;
var param_361: vec3<f32>;
var param_362: vec3<f32>;
var param_363: vec3<f32>;
var param_364: vec3<f32>;
var param_365: vec3<f32>;
var param_366: f32;
let _e605 = snCol;
let _e606 = snT;
let _e607 = snZ;
let _e608 = snE;
let _e610 = (*g_1)[0u];
let _e614 = (*g_1)[1u];
let _e617 = given.uTime;
param_358 = vec2<f32>(((_e610 * 1.3f) + 3f), ((_e614 * 1.1f) - (_e617 * 0.23f)));
let _e621 = noise_f((&param_358));
let _e622 = (*g_1)[0u];
let _e624 = (*g_1)[1u];
param_359 = vec2<f32>((_e622 * 4f), ((_e624 * 2.6f) + (_e617 * 0.5f)));
let _e629 = noise_f((&param_359));
let _e632 = ((_e621 + (0.5f * _e629)) - 0.75f);
let _e634 = (*d_6)[0u];
let _e638 = (*d_6)[1u];
let _e641 = (*g_1)[1u];
(*d_6) = vec3<f32>((_e634 + (0.012f * _e632)), (-(_e638) + ((0.05f * _e632) * min(1f, (5f / _e641)))), 1f);
snCol = vec3<f32>(0f, 0f, 0f);
snT = 1f;
snE = -(_e608);
let _e650 = given.uOwn[6i];
if (_e650 > -0.7f) {
let _e652 = (*d_6);
param_360 = _e652;
snLamps_f((&param_360));
}
let _e653 = (*d_6);
param_361 = _e653;
param_362 = vec3<f32>(-1.5f, 3.75f, 7.2f);
let _e654 = snAt_f((&param_361), (&param_362));
v = _e654;
let _e655 = snFire;
let _e657 = v[0u];
let _e659 = v[0u];
let _e663 = v[1u];
let _e664 = v[1u];
let _e670 = v[0u];
let _e672 = v[0u];
let _e675 = v[1u];
let _e676 = v[1u];
let _e684 = snCol;
snCol = (_e684 + (_e655 * ((0.5f * exp((((-(_e657) * _e659) * 1500f) - ((_e663 * _e664) * 60f)))) + (0.03f * exp((((-(_e670) * _e672) * 60f) - ((_e675 * _e676) * 9f)))))));
let _e686 = (*d_6);
param_363 = _e686;
snWall_f((&param_363));
let _e687 = (*d_6);
param_364 = _e687;
snHouses_f((&param_364));
let _e688 = (*d_6);
param_365 = _e688;
let _e689 = (*px_1);
param_366 = _e689;
snSky_f((&param_365), (&param_366));
let _e690 = snCol;
snCol = _e605;
snT = _e606;
snZ = _e607;
snE = _e608;
return _e690;
}
fn snTrack_f(x_4: ptr<function, f32>) -> f32 {
let _e593 = (*x_4);
let _e594 = (*x_4);
(*x_4) = (1f / (1f + ((_e593 * _e594) * 22f)));
let _e599 = (*x_4);
let _e600 = (*x_4);
let _e602 = (*x_4);
return ((_e599 * _e600) * (0.4f - (1.35f * _e602)));
}
fn snLie_f(g_2: ptr<function, vec2<f32>>, way: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> f32 {
var st: vec2<f32>;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
let _e605 = (*g_2)[0u];
let _e607 = (*way)[0u];
let _e608 = (_e605 - _e607);
let _e610 = (*g_2)[1u];
let _e611 = (_e610 * 1.6129032f);
let _e612 = floor(_e611);
let _e613 = (*g_2)[0u];
let _e615 = (*way)[1u];
st = vec2<f32>(((_e613 - _e615) - (0.13f * (((_e612 - (floor((_e612 / 2f)) * 2f)) * 2f) - 1f))), (((_e611 - _e612) - 0.5f) * 0.62f));
param_367 = (_e608 - 0.62f);
let _e630 = snTrack_f((&param_367));
param_368 = (_e608 + 0.62f);
let _e632 = snTrack_f((&param_368));
let _e635 = (*g_2)[0u];
param_369 = 0.8f;
param_370 = 2.6f;
param_371 = abs((_e635 + 0.1f));
let _e638 = snS_f((&param_369), (&param_370), (&param_371));
let _e639 = snDr;
let _e644 = (*soft);
let _e647 = st[0u];
let _e648 = st[0u];
let _e653 = st[1u];
let _e654 = st[1u];
param_372 = 0f;
param_373 = 1f;
param_374 = ((1f - ((_e647 * _e648) * 50f)) - ((_e653 * _e654) * 18f));
let _e658 = snS_f((&param_372), (&param_373), (&param_374));
return (((0.13f * (_e630 + _e632)) + (_e638 * (0.18f + (0.25f * _e639)))) - ((0.08f * _e644) * _e658));
}
fn snLane_f(p_9: ptr<function, vec2<f32>>, bp_1: ptr<function, vec2<f32>>, bough_1: ptr<function, vec3<f32>>) {
var d_7: vec3<f32>;
var v_1: vec2<f32>;
var param_375: vec2<f32>;
var param_376: vec3<f32>;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: vec2<f32>;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: vec3<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: vec3<f32>;
var param_390: f32;
var param_391: f32;
var param_392: vec3<f32>;
var param_393: vec3<f32>;
var param_394: vec3<f32>;
var g_3: vec2<f32>;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: vec2<f32>;
var param_399: vec2<f32>;
var param_400: f32;
var n_3: vec3<f32>;
var param_401: vec2<f32>;
var param_402: vec2<f32>;
var param_403: f32;
var param_404: vec2<f32>;
var param_405: vec2<f32>;
var param_406: f32;
var param_407: vec2<f32>;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: vec3<f32>;
var param_412: vec2<f32>;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: i32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: vec2<f32>;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: vec2<f32>;
var param_428: f32;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: vec2<f32>;
var param_435: vec3<f32>;
var param_436: vec3<f32>;
var param_437: vec3<f32>;
var param_438: f32;
var param_439: vec3<f32>;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var phi_7959_: f32;
var phi_7957_: vec3<f32>;
var phi_7961_: vec3<f32>;
var phi_7962_: vec3<f32>;
let _e668 = (*p_9);
let _e669 = snVp;
let _e670 = (_e668 - _e669);
let _e673 = vec3<f32>(_e670.x, _e670.y, 1f);
d_7 = _e673;
let _e675 = d_7[1u];
let _e676 = snVp;
let _e677 = snE;
let _e682 = (*p_9);
let _e683 = (_e682 - (_e676 + ((vec2<f32>(-1.5f, 3.75f) - vec2<f32>(0f, _e677)) * vec2<f32>(0.1388889f, 0.1388889f))));
v_1 = _e683;
let _e684 = dot(_e683, _e683);
let _e687 = exp((_e684 * -12f));
let _e688 = snNi;
let _e692 = snDay;
let _e695 = snFire;
let _e699 = (*bp_1);
param_375 = _e699;
param_376 = (mix((vec3<f32>(0.3f, 0.36f, 0.5f) * (1f - (0.6f * _e688))), vec3<f32>(1.5f, 1.5f, 1.5f), vec3(_e692)) + ((_e695 * 0.3f) * _e687));
snLeaves_f((&param_375), (&param_376));
let _e700 = (*bp_1);
(*p_9) = _e700;
param_377 = 0.1f;
param_378 = -0.2f;
let _e702 = (*p_9)[1u];
param_379 = _e702;
let _e703 = snS_f((&param_377), (&param_378), (&param_379));
let _e706 = (*p_9)[1u];
let _e709 = ((0.037f + (0.012f * _e703)) - (0.03f * (_e706 - 0.1f)));
let _e711 = (*p_9)[0u];
let _e713 = (*p_9)[1u];
let _e718 = (*p_9)[1u];
let _e721 = ((((_e711 + 0.72f) - (0.05f * sin((_e713 * 4f)))) - (0.06f * _e718)) / _e709);
let _e722 = abs(_e721);
phi_7959_ = 0f;
if (_e722 < 1.1f) {
param_380 = ((1f - _e722) * _e709);
let _e726 = snIn_f((&param_380));
let _e728 = (*bough_1)[0u];
(*bough_1)[0u] = max(_e728, _e726);
let _e730 = (*p_9);
param_381 = (_e730 * vec2<f32>(30f, 26f));
let _e732 = noise_f((&param_381));
param_382 = 0.55f;
param_383 = 0.8f;
param_384 = ((_e721 + (0.5f * _e732)) - 0.1f);
let _e736 = snS_f((&param_382), (&param_383), (&param_384));
phi_7959_ = (_e726 * _e736);
}
let _e739 = phi_7959_;
let _e740 = snBare;
if (_e740 > 0f) {
let _e742 = snBare;
let _e745 = snFire;
phi_7961_ = (mix(vec3<f32>(0.075f, 0.13f, 0.26f), vec3<f32>(0.02f, 0.02f, 0.018f), vec3(_e742)) + ((_e745 * 0.03f) * _e687));
} else {
let _e749 = snDay;
if (_e749 > 0f) {
let _e751 = snDay;
phi_7957_ = mix(vec3<f32>(0.075f, 0.13f, 0.26f), vec3<f32>(1.05f, 1.05f, 1.05f), vec3(_e751));
} else {
let _e754 = snFire;
phi_7957_ = (vec3<f32>(0.075f, 0.13f, 0.26f) + ((_e754 * 0.03f) * _e687));
}
let _e759 = phi_7957_;
phi_7961_ = _e759;
}
let _e761 = phi_7961_;
let _e763 = (*bough_1)[1u];
param_385 = _e761;
param_386 = max(_e763, _e739);
param_387 = 5f;
snLay_f((&param_385), (&param_386), (&param_387));
let _e765 = (*p_9)[0u];
let _e767 = (*p_9)[1u];
param_388 = ((_e765 * 90f) + (4f * sin((_e767 * 9f))));
let _e772 = snN_f((&param_388));
let _e778 = given.uDrone;
param_389 = ((vec3<f32>(0.007f, 0.01f, 0.018f) * (0.7f + (0.6f * _e772))) + ((vec3<f32>(0.05f, 0.022f, 0.008f) * _e687) * (1f + _e778)));
let _e783 = (*bough_1)[0u];
param_390 = _e783;
param_391 = 5f;
snLay_f((&param_389), (&param_390), (&param_391));
let _e785 = snVp;
(*p_9) = (_e673.xy + _e785);
param_392 = _e673;
snLamps_f((&param_392));
let _e787 = snT;
param_393 = _e673;
snWall_f((&param_393));
param_394 = _e673;
snHouses_f((&param_394));
let _e789 = snT;
if ((_e675 < -0.004f) && (_e789 > 0.01f)) {
let _e792 = snE;
let _e794 = d_7[1u];
let _e795 = (-(_e792) / _e794);
let _e797 = d_7[0u];
let _e799 = vec2<f32>((_e797 * _e795), _e795);
g_3 = _e799;
let _e811 = vec2<f32>(((0.55f + (0.5f * sin(((_e795 * 0.17f) + 0.6f)))) - (0.02f * _e795)), (-1.15f - (0.15f * sin((_e795 * 0.7f)))));
param_395 = 26f;
param_396 = 8f;
param_397 = _e795;
let _e812 = snS_f((&param_395), (&param_396), (&param_397));
param_398 = _e799;
param_399 = _e811;
param_400 = _e812;
let _e813 = snLie_f((&param_398), (&param_399), (&param_400));
let _e815 = g_3[0u];
let _e821 = cos(((_e815 * 2.1f) + (1.5f * sin((_e795 * 0.6f)))));
param_401 = (_e799 + vec2<f32>(0.06f, 0f));
param_402 = _e811;
param_403 = _e812;
let _e823 = snLie_f((&param_401), (&param_402), (&param_403));
param_404 = (_e799 + vec2<f32>(0f, 0.06f));
param_405 = _e811;
param_406 = _e812;
let _e829 = snLie_f((&param_404), (&param_405), (&param_406));
let _e835 = normalize(vec3<f32>((((_e813 - _e823) * 16.666668f) - (0.1f * _e821)), 1f, (((_e813 - _e829) * 16.666668f) - (0.04f * _e821))));
n_3 = _e835;
let _e836 = -(_e675);
let _e837 = snPx;
let _e839 = clamp((_e836 / _e837), 0f, 1f);
let _e840 = snWet;
if (_e840 > 0f) {
let _e842 = snWet;
param_407 = ((_e799 * vec2<f32>(0.5f, 0.3f)) + vec2<f32>(7f, 7f));
let _e846 = noise_f((&param_407));
param_408 = 0f;
param_409 = 0.16f;
param_410 = ((((_e842 * 1.2f) - (0.45f * _e846)) - (0.35f * abs(_e813))) - 0.1f);
let _e853 = snS_f((&param_408), (&param_409), (&param_410));
let _e854 = (_e839 * _e853);
let _e855 = snT;
param_411 = _e673;
param_412 = _e799;
let _e857 = (*p_9)[0u];
param_413 = _e857;
let _e858 = snMirror_f((&param_411), (&param_412), (&param_413));
param_414 = 0.35f;
param_415 = 0.05f;
param_416 = _e836;
let _e860 = snS_f((&param_414), (&param_415), (&param_416));
let _e863 = snCol;
snCol = (_e863 + ((_e858 * (_e855 * _e854)) * mix(0.55f, 0.9f, _e860)));
let _e866 = snT;
snT = (_e866 * (1f - _e854));
}
let _e868 = snT;
param_417 = 1i;
let _e870 = snWarm_f((&param_417));
let _e872 = snAway;
let _e876 = given.uPad;
let _e880 = (_e795 - 3.3f);
let _e887 = g_3[0u];
let _e890 = g_3[0u];
param_418 = _e795;
param_419 = 4f;
param_420 = 12f;
param_421 = 1f;
let _e896 = snBox_f((&param_418), (&param_419), (&param_420), (&param_421));
let _e899 = n_3[1u];
let _e902 = n_3[0u];
let _e907 = snCol;
snCol = (_e907 + (((((((_e870 * (_e868 * _e839)) * (1f - _e872)) * (0.05f + (0.4f * _e876))) * (0.4f - (0.4f * cos((_e880 * 2.0268342f))))) * exp((((2.1f - _e887) * (_e890 - 2.1f)) * 1.1f))) * _e896) * max((((_e899 * 1.4f) + _e902) - 0.4f), 0f)));
let _e909 = snBare;
phi_7962_ = vec3<f32>(0.92f, 0.93f, 0.95f);
if (_e909 > 0f) {
param_422 = (_e799 * vec2<f32>(7f, 6f));
let _e912 = snFell_f((&param_422), (&param_423));
let _e913 = param_423;
param_424 = 6f;
param_425 = 16f;
param_426 = _e795;
let _e914 = snS_f((&param_424), (&param_425), (&param_426));
param_427 = (_e799 * 0.9f);
let _e917 = noise_f((&param_427));
let _e918 = g_3[0u];
param_428 = 1f;
param_429 = 2.6f;
param_430 = abs(_e918);
let _e920 = snS_f((&param_428), (&param_429), (&param_430));
param_431 = 0.15f;
param_432 = 0.5f;
param_433 = (_e917 + (0.5f * _e920));
let _e923 = snS_f((&param_431), (&param_432), (&param_433));
let _e927 = given.uOwn[4i];
let _e929 = ((mix(_e912, 0.45f, _e914) * _e923) * max(_e927, 0f));
param_434 = (_e799 * vec2<f32>(5f, 4f));
let _e931 = noise_f((&param_434));
let _e933 = mix(_e913, _e931, step(_e929, 0.1f));
let _e934 = snGr;
let _e940 = given.uKind[1i];
let _e943 = given.uKind[3i];
let _e948 = snBare;
phi_7962_ = mix(vec3<f32>(0.92f, 0.93f, 0.95f), mix((_e934 * (0.6f + (0.7f * _e933))), mix(_e940, _e943, vec3(_e933)), vec3(_e929)), vec3(_e948));
}
let _e952 = phi_7962_;
let _e953 = g_3[0u];
param_435 = _e952;
param_436 = vec3<f32>(_e953, (_e813 * 0.3f), _e795);
param_437 = _e835;
param_438 = _e839;
snPut_f((&param_435), (&param_436), (&param_437), (&param_438));
}
param_439 = _e673;
let _e956 = (*p_9)[0u];
param_440 = _e956;
snSky_f((&param_439), (&param_440));
let _e958 = snE;
let _e960 = (vec3<f32>(-1.5f, 3.75f, 7.2f) - vec3<f32>(0f, _e958, 0f));
let _e961 = dot(_e960, normalize(_e673));
let _e967 = sqrt((max((dot(_e960, _e960) - (_e961 * _e961)), 0f) + 0.02f));
let _e969 = v_1[1u];
let _e971 = v_1;
param_441 = 0.32f;
param_442 = 0.78f;
param_443 = ((0.012f - _e969) / (length((_e971 - vec2<f32>(0f, 0.012f))) + 0.004f));
let _e976 = snS_f((&param_441), (&param_442), (&param_443));
let _e979 = v_1[1u];
v_1[1u] = ((_e979 * 1.5f) - 0.009f);
let _e982 = snFire;
let _e984 = snZ;
let _e999 = given.uEnergy;
let _e1003 = v_1;
let _e1004 = dot(_e1003, _e1003);
let _e1011 = snCol;
snCol = (_e1011 + ((_e982 * _e787) * (((((atan((((min(_e984, 40f) * length(_e673)) - _e961) / _e967)) + atan((_e961 / _e967))) / _e967) * (((0.1f + (0.9f * _e976)) * 0.022f) + 0.0025f)) * (0.75f + (0.4f * _e999))) + (0.9f * exp((_e1004 * -9000f))))));
return;
}
fn snLimb_f(p_10: ptr<function, vec2<f32>>, a_7: ptr<function, vec2<f32>>, b_6: ptr<function, vec2<f32>>, bow: ptr<function, f32>, w_4: ptr<function, f32>, load: ptr<function, f32>) -> vec3<f32> {
var ab: vec2<f32>;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var phi_688_: bool;
var phi_696_: bool;
var phi_7785_: vec3<f32>;
let _e609 = (*b_6);
let _e610 = (*a_7);
ab = (_e609 - _e610);
let _e613 = (*p_10)[0u];
let _e615 = (*a_7)[0u];
let _e618 = ab[0u];
let _e619 = ((_e613 - _e615) / _e618);
let _e620 = clamp(_e619, 0f, 1f);
let _e622 = (*p_10)[1u];
let _e624 = (*a_7)[1u];
let _e627 = ab[1u];
let _e630 = (*bow);
let _e635 = (((_e622 - _e624) - (_e627 * _e620)) - (((_e630 * 4f) * _e620) * (1f - _e620)));
let _e638 = (abs((_e619 - 0.5f)) < 0.5f);
phi_688_ = _e638;
if _e638 {
let _e639 = (*w_4);
phi_688_ = (_e635 > ((-2f * _e639) - 0.004f));
}
let _e644 = phi_688_;
phi_696_ = _e644;
if _e644 {
let _e645 = (*load);
phi_696_ = (_e635 < ((_e645 * 2f) + 0.004f));
}
let _e650 = phi_696_;
phi_7785_ = vec3<f32>(0f, 0f, 0f);
if _e650 {
let _e651 = ab[1u];
let _e652 = (*bow);
let _e658 = ab[0u];
let _e659 = ((_e651 + ((_e652 * 4f) * (1f - (2f * _e620)))) / _e658);
let _e662 = inverseSqrt((1f + (_e659 * _e659)));
let _e663 = (_e635 * _e662);
let _e664 = (*w_4);
let _e667 = (_e664 * (1f - (0.9f * _e620)));
let _e668 = (*load);
let _e671 = ab[0u];
let _e674 = (*a_7)[0u];
let _e677 = (*a_7)[1u];
param_444 = ((((_e620 * 23f) * abs(_e671)) + (_e674 * 31f)) + (_e677 * 57f));
let _e680 = snN_f((&param_444));
let _e684 = snB;
param_445 = 0f;
param_446 = 0.1f;
param_447 = _e620;
let _e685 = snS_f((&param_445), (&param_446), (&param_447));
param_448 = 1f;
param_449 = 0.8f;
param_450 = _e620;
let _e688 = snS_f((&param_448), (&param_449), (&param_450));
let _e691 = (_e663 - (_e667 * 0.2f));
param_451 = (_e667 - abs(_e663));
let _e694 = snIn_f((&param_451));
param_452 = (((((_e668 * _e662) * (0.55f + (0.75f * _e680))) * max(_e684, _e685)) * _e688) - _e691);
let _e696 = snIn_f((&param_452));
param_453 = _e691;
let _e697 = snIn_f((&param_453));
let _e699 = (*load);
phi_7785_ = vec3<f32>(_e694, (_e696 * _e697), clamp((_e691 / (_e699 * 0.9f)), 0f, 1f));
}
let _e705 = phi_7785_;
return _e705;
}
fn snBoughs_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var all_: vec3<f32>;
var a_8: vec2<f32>;
var b_7: vec2<f32>;
var bw: vec2<f32>;
var ab_1: vec2<f32>;
var m: vec3<f32>;
var param_454: vec2<f32>;
var param_455: vec2<f32>;
var param_456: vec2<f32>;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var param_464: f32;
var param_465: f32;
var param_466: f32;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: f32;
var param_476: f32;
var param_477: f32;
var param_478: f32;
var phi_7808_: f32;
var phi_7791_: f32;
var phi_898_: bool;
var phi_921_: bool;
var phi_940_: bool;
var phi_961_: bool;
var phi_976_: bool;
var phi_7788_: bool;
var phi_7789_: bool;
var phi_7790_: bool;
var phi_7792_: bool;
var phi_996_: bool;
var phi_7793_: i32;
var phi_7794_: i32;
var phi_7824_: f32;
var phi_7823_: f32;
var phi_1307_: bool;
var phi_1316_: bool;
all_ = vec3<f32>(0f, 0f, 0f);
let _e626 = given.uOwn[4i];
let _e627 = max(_e626, 0f);
let _e628 = (0.07f * _e627);
let _e630 = given.uTime;
let _e635 = given.uLow;
let _e638 = snB;
let _e640 = snB;
let _e642 = snDr;
let _e644 = (mix(0.012f, 0.028f, _e638) + (mix(0.006f, 0.015f, _e640) * _e642));
let _e645 = snBare;
phi_7808_ = _e644;
if ((_e627 + _e645) > 0f) {
let _e648 = snBare;
phi_7808_ = (_e644 * max((1f - max(_e627, _e648)), 0.02f));
}
let _e654 = phi_7808_;
let _e655 = snB;
if (_e655 < 0.5f) {
let _e658 = (*p_11)[0u];
let _e659 = (_e658 < 0.35f);
phi_898_ = _e659;
if _e659 {
let _e661 = (*p_11)[1u];
let _e663 = (*p_11)[0u];
if (_e663 > -0.67f) {
let _e665 = (*p_11)[0u];
phi_7791_ = min(0.24f, (0.42f * (_e665 + 0.69f)));
} else {
let _e669 = (*p_11)[0u];
phi_7791_ = (-0.28f * (_e669 + 0.7f));
}
let _e673 = phi_7791_;
phi_898_ = ((_e661 + _e628) > _e673);
}
let _e676 = phi_898_;
phi_7792_ = _e676;
} else {
let _e678 = (*p_11)[0u];
if (_e678 < -0.5f) {
let _e680 = (*p_11)[0u];
let _e681 = (_e680 < -0.58f);
phi_921_ = _e681;
if _e681 {
let _e683 = (*p_11)[1u];
phi_921_ = (abs((_e683 - 0.02f)) < (0.19f + _e628));
}
let _e689 = phi_921_;
phi_7790_ = _e689;
} else {
let _e690 = (*p_11)[0u];
if (_e690 > 0.22f) {
let _e693 = (*p_11)[1u];
let _e695 = (_e693 > (0.22f - _e628));
phi_940_ = _e695;
if _e695 {
let _e696 = (*p_11)[0u];
phi_940_ = (_e696 < 0.65f);
}
let _e699 = phi_940_;
phi_7789_ = _e699;
} else {
let _e701 = (*p_11)[1u];
if (_e701 < 0.09f) {
let _e703 = (*p_11)[0u];
let _e704 = (_e703 > -0.16f);
phi_961_ = _e704;
if _e704 {
let _e705 = (*p_11)[1u];
phi_961_ = (_e705 > (-0.19f - _e628));
}
let _e709 = phi_961_;
phi_7788_ = _e709;
} else {
let _e710 = (*p_11)[0u];
let _e711 = (_e710 > 0.08f);
phi_976_ = _e711;
if !(_e711) {
let _e713 = (*p_11)[1u];
phi_976_ = (_e713 < (0.37f + _e628));
}
let _e717 = phi_976_;
phi_7788_ = _e717;
}
let _e719 = phi_7788_;
phi_7789_ = _e719;
}
let _e721 = phi_7789_;
phi_7790_ = _e721;
}
let _e723 = phi_7790_;
phi_7792_ = _e723;
}
let _e725 = phi_7792_;
if !(_e725) {
phi_7793_ = 0i;
} else {
let _e727 = snB;
let _e728 = (_e727 > 0.5f);
phi_996_ = _e728;
if !(_e728) {
let _e731 = (*p_11)[1u];
phi_996_ = (_e731 < 0.24f);
}
let _e734 = phi_996_;
phi_7793_ = select(16i, 8i, _e734);
}
let _e737 = phi_7793_;
phi_7794_ = 0i;
loop {
let _e739 = phi_7794_;
if (_e739 < _e737) {
let _e741 = snB;
if (_e741 > 0.5f) {
a_8 = vec2<f32>(-0.45f, 0.3f);
b_7 = vec2<f32>(0.045f, 0.2f);
bw = vec2<f32>(0.06f, 0.0085f);
let _e744 = (*p_11)[0u];
if (_e744 < -0.5f) {
a_8 = vec2<f32>(-0.59f, 0.1f);
b_7 = vec2<f32>(-1.1f, -0.03f);
} else {
let _e747 = (*p_11)[1u];
if (_e747 < 0.09f) {
a_8 = vec2<f32>(-0.146f, 0.03f);
b_7 = vec2<f32>(0.1f, -0.06f);
bw = vec2<f32>(0.03f, 0.007f);
} else {
let _e749 = (*p_11)[0u];
if (_e749 > 0.14f) {
a_8 = vec2<f32>(0.642f, 0.41f);
b_7 = vec2<f32>(0.2f, 0.35f);
bw[0u] = 0.05f;
}
}
}
} else {
let _e753 = (*p_11)[0u];
if (_e753 > -0.67f) {
a_8 = vec2<f32>(-0.69f, 0.12f);
b_7 = vec2<f32>(0.17f, 0.385f);
bw = vec2<f32>(0.075f, 0.018f);
if (_e739 > 7i) {
a_8 = vec2<f32>(-0.66f, 0.3f);
b_7 = vec2<f32>(-0.2f, 0.52f);
bw = vec2<f32>(0.03f, 0.013f);
}
} else {
a_8 = vec2<f32>(-0.7f, 0.06f);
b_7 = vec2<f32>(-1.3f, 0.3f);
bw = vec2<f32>(0.04f, 0.014f);
if (_e739 > 7i) {
a_8 = vec2<f32>(-0.65f, 0.33f);
b_7 = vec2<f32>(-1.1f, 0.5f);
bw = vec2<f32>(0.02f, 0.01f);
}
}
}
let _e758 = b_7[1u];
b_7[1u] = (_e758 + ((0.003f * sin((_e630 * 0.31f))) * (0.4f + _e635)));
let _e760 = b_7;
let _e761 = a_8;
let _e762 = (_e760 - _e761);
ab_1 = _e762;
let _e763 = (_e739 & 7i);
let _e764 = f32(_e763);
let _e766 = bw[1u];
let _e768 = ab_1[0u];
let _e769 = sign(_e768);
phi_7824_ = _e654;
phi_7823_ = _e766;
if (_e763 > 0i) {
let _e773 = a_8[0u];
let _e775 = fract(((_e764 * 0.618f) + _e773));
let _e776 = (0.105f * _e764);
let _e777 = (0.22f + _e776);
let _e782 = ((_e764 - (floor((_e764 / 2f)) * 2f)) - 0.5f);
let _e784 = a_8;
a_8 = (_e784 + (_e762 * _e777));
let _e787 = bw[0u];
let _e793 = a_8[1u];
a_8[1u] = (_e793 + (((_e787 * 4f) * _e777) * (0.78f - _e776)));
let _e795 = a_8;
let _e803 = snB;
let _e813 = snB;
b_7 = (_e795 + (vec2<f32>((_e769 * mix(1f, (0.7f + (0.2f * _e775)), _e803)), mix((_e782 * (0.8f + (0.6f * _e775))), (((_e782 * 0.55f) - 0.3f) - (0.3f * _e775)), _e813)) * ((0.11f + (0.1f * _e775)) * (1.2f - (0.6f * _e777)))));
bw[0u] = 0.015f;
let _e821 = snB;
phi_7824_ = (_e654 * mix(0.45f, 0.62f, _e821));
phi_7823_ = (_e766 * (0.45f * (0.98f - _e776)));
}
let _e825 = phi_7824_;
let _e827 = phi_7823_;
let _e828 = (*p_11);
param_454 = _e828;
let _e829 = a_8;
param_455 = _e829;
let _e830 = b_7;
param_456 = _e830;
let _e832 = bw[0u];
param_457 = _e832;
param_458 = _e827;
param_459 = _e825;
let _e833 = snLimb_f((&param_454), (&param_455), (&param_456), (&param_457), (&param_458), (&param_459));
m = _e833;
let _e835 = (*p_11)[0u];
let _e837 = a_8[0u];
let _e840 = b_7[0u];
let _e841 = a_8[0u];
let _e843 = ((_e835 - _e837) / (_e840 - _e841));
let _e845 = (*p_11)[1u];
let _e847 = a_8[1u];
let _e848 = b_7[1u];
let _e851 = bw[0u];
let _e856 = ((_e845 - mix(_e847, _e848, _e843)) - (((_e851 * 4f) * _e843) * (1f - _e843)));
if (_e627 > 0f) {
let _e858 = snLf;
let _e859 = snB;
let _e863 = (*p_11)[0u];
param_460 = ((_e863 * 9f) + _e764);
let _e866 = snN_f((&param_460));
param_461 = 0.085f;
param_462 = 0f;
param_463 = (abs((_e856 + (0.012f * _e859))) / (0.6f + (0.6f * _e866)));
let _e870 = snS_f((&param_461), (&param_462), (&param_463));
param_464 = -0.06f;
param_465 = 0.12f;
param_466 = _e843;
let _e871 = snS_f((&param_464), (&param_465), (&param_466));
param_467 = 1.12f;
param_468 = 0.95f;
param_469 = _e843;
let _e873 = snS_f((&param_467), (&param_468), (&param_469));
snLf = max(_e858, ((_e870 * _e871) * _e873));
}
let _e876 = snB;
let _e877 = (_e876 > 0.5f);
phi_1307_ = _e877;
if _e877 {
phi_1307_ = (abs((_e843 - 0.5f)) < 0.55f);
}
let _e882 = phi_1307_;
phi_1316_ = _e882;
if _e882 {
phi_1316_ = (abs((_e856 + 0.025f)) < 0.035f);
}
let _e887 = phi_1316_;
if _e887 {
param_470 = 0f;
param_471 = 0.25f;
param_472 = _e843;
let _e888 = snS_f((&param_470), (&param_471), (&param_472));
param_473 = 1.06f;
param_474 = 0.8f;
param_475 = _e843;
let _e890 = snS_f((&param_473), (&param_474), (&param_475));
let _e892 = (*p_11)[0u];
param_476 = ((_e892 * 46f) + (_e764 * 7f));
let _e896 = snN_f((&param_476));
let _e900 = m[0u];
let _e901 = (*p_11)[0u];
param_477 = ((_e901 + ((_e856 * 0.5f) * _e769)) * 420f);
let _e906 = snN_f((&param_477));
let _e911 = snPx;
param_478 = (0.006f - _e856);
let _e917 = snIn_f((&param_478));
m[0u] = max(_e900, ((clamp((((_e856 + ((((0.036f * _e888) * _e890) * (0.45f + _e896)) * (0.5f + (0.7f * _e906)))) / (_e911 * 1.5f)) + 0.5f), 0f, 1f) * _e917) * step(0f, _e843)));
}
let _e923 = all_[0u];
let _e925 = m[0u];
all_[0u] = max(_e923, _e925);
let _e928 = m[1u];
let _e930 = all_[1u];
if (_e928 > _e930) {
let _e932 = m;
all_[1u] = _e932.y;
all_[2u] = _e932.z;
}
continue;
} else {
break;
}
continuing {
phi_7794_ = (_e739 + 1i);
}
}
let _e938 = all_;
return _e938;
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_479: i32;
var w_5: vec2<f32>;
var param_480: vec2<f32>;
var param_481: vec2<f32>;
var param_482: vec2<f32>;
var param_483: vec2<f32>;
var param_484: vec2<f32>;
var param_485: vec3<f32>;
var param_486: vec2<f32>;
var param_487: vec2<f32>;
var param_488: vec3<f32>;
var param_489: vec2<f32>;
var param_490: vec3<f32>;
var param_491: vec3<f32>;
var param_492: vec2<f32>;
var param_493: vec3<f32>;
var phi_8195_: f32;
var phi_8194_: f32;
var phi_8191_: vec2<f32>;
var phi_8197_: vec3<f32>;
var phi_8202_: vec3<f32>;
let _e611 = given.uRes[1u];
snPx = (1f / _e611);
snCol = vec3<f32>(0f, 0f, 0f);
snT = 1f;
snZ = 60f;
let _e614 = given.uLoop;
snDr = (0.5f - (0.5f * cos((6.2831855f * _e614))));
let _e620 = given.uVar;
snB = step(0.5f, _e620);
param_479 = 0i;
let _e622 = snWarm_f((&param_479));
let _e624 = given.uDrone;
let _e631 = given.uLevel;
let _e635 = given.uCue;
snFire = (mix(vec3<f32>(1f, 0.56f, 0.15f), _e622, vec3((0.3f * _e624))) * (((5.5f + (3f * _e624)) + (1.5f * _e631)) + (6f * _e635)));
let _e641 = given.uOwn[6i];
let _e643 = snB;
if ((_e641 < 0f) && (_e643 < 0.5f)) {
let _e647 = snFire;
snFire = (_e647 * (1f + _e641));
}
let _e651 = given.uOwn[0i];
snDay = max(_e651, 0f);
snNi = max(-(_e651), 0f);
let _e657 = given.uOwn[2i];
snTall = max(_e657, 0f);
snAway = max(-(_e657), 0f);
let _e663 = given.uOwn[3i];
snWet = max(_e663, 0f);
snBare = max(-(_e663), 0f);
let _e667 = snDay;
let _e670 = snFire;
snFire = (_e670 * (1f - (0.75f * _e667)));
let _e674 = given.uOwn[5i];
let _e675 = max(_e674, 0f);
let _e678 = min(_e674, 0f);
snE = ((2.5f + (4.5f * _e675)) + (1.75f * _e678));
snVp = vec2<f32>(0.1f, ((0.03f + (0.24f * _e675)) + (0.2f * _e678)));
snHaze = vec3<f32>(0.06f, 0.108f, 0.215f);
snTop = vec3<f32>(0.92f, 0.93f, 0.95f);
snGr = vec3<f32>(0f, 0f, 0f);
snLf = 0f;
let _e686 = snDay;
if (_e686 > 0f) {
let _e688 = snHaze;
let _e689 = snDay;
snHaze = mix(_e688, vec3<f32>(0.86f, 0.9f, 0.95f), vec3(_e689));
}
let _e692 = snNi;
if (_e692 > 0f) {
let _e694 = snHaze;
let _e695 = snHaze;
let _e699 = given.uKind[0i];
let _e703 = snNi;
snHaze = mix(_e694, ((_e695 * 0.12f) + ((_e699 * _e699) * 0.1f)), vec3(_e703));
}
let _e706 = snBare;
if (_e706 > 0f) {
let _e708 = snTop;
let _e711 = given.uKind[2i];
let _e715 = snBare;
snTop = mix(_e708, (((_e711 * _e711) * 0.6f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e715));
let _e720 = given.uKind[0i];
snGr = (((_e720 * _e720) * 0.6f) + vec3<f32>(0.03f, 0.03f, 0.03f));
}
let _e724 = (*p_12);
w_5 = _e724;
let _e725 = snB;
phi_8194_ = 0f;
if (_e725 > 0.5f) {
let _e727 = snWet;
let _e728 = mix(-0.62f, -0.2f, _e727);
let _e730 = (*p_12)[1u];
let _e731 = (_e728 - _e730);
if (_e674 < 0f) {
let _e734 = (*p_12)[1u];
let _e739 = w_5[0u];
w_5[0u] = (_e739 * (1f - ((0.75f * _e674) * (_e734 + 0.4f))));
}
let _e741 = snWet;
phi_8195_ = 0f;
if ((_e741 > 0f) && (_e731 > 0f)) {
let _e746 = (*p_12)[0u];
let _e748 = (_e731 + 0.03f);
let _e751 = given.uTime;
param_480 = vec2<f32>((_e746 * 7f), ((-1.1f / _e748) + (_e751 * 0.3f)));
let _e755 = noise_f((&param_480));
let _e756 = (*p_12)[0u];
param_481 = vec2<f32>((_e756 * 19f), ((-2.3f / _e748) - (_e751 * 0.5f)));
let _e762 = noise_f((&param_481));
let _e765 = ((_e755 + (0.5f * _e762)) - 0.75f);
let _e767 = w_5[0u];
w_5 = vec2<f32>((_e767 + ((0.02f * _e765) * (_e731 + 0.02f))), ((_e728 + _e731) + ((0.16f * _e765) * _e731)));
phi_8195_ = 1f;
}
let _e778 = phi_8195_;
phi_8194_ = _e778;
}
let _e780 = phi_8194_;
let _e781 = w_5;
let _e784 = given.uOwn[4i];
phi_8191_ = _e781;
if (_e784 < 0f) {
let _e786 = snB;
phi_8191_ = (_e781 + (select(vec2<f32>(-1.15f, 0f), vec2<f32>(0f, 0.8f), vec2((_e786 > 0.5f))) * _e784));
}
let _e793 = phi_8191_;
param_482 = _e793;
let _e794 = snBoughs_f((&param_482));
if (_e620 < 0.5f) {
let _e796 = w_5;
param_483 = _e796;
param_484 = _e793;
param_485 = _e794;
snLane_f((&param_483), (&param_484), (&param_485));
} else {
let _e797 = w_5;
param_486 = _e797;
param_487 = _e793;
param_488 = _e794;
snWood_f((&param_486), (&param_487), (&param_488));
}
if (_e780 > 0.5f) {
let _e799 = snCol;
let _e801 = wdMist;
snCol = ((_e799 * 0.72f) + (_e801 * 0.03f));
snZ = 40f;
}
if (_e784 >= 0f) {
let _e805 = snB;
if (_e784 > 0f) {
let _e812 = given.uKind[1i];
let _e815 = snCol;
phi_8202_ = mix(vec3<f32>(0.6f, 0.6f, 0.6f), (((_e812 * _e812) * 1.3f) - _e815), vec3(_e784));
} else {
let _e819 = snB;
if (_e819 > 0.5f) {
phi_8197_ = vec3<f32>(1f, 1f, 1f);
} else {
let _e821 = snFire;
phi_8197_ = (vec3<f32>(0.3f, 0.4f, 0.6f) + (_e821 * 0.05f));
}
let _e825 = phi_8197_;
phi_8202_ = _e825;
}
let _e827 = phi_8202_;
param_489 = _e793;
param_490 = select(vec3<f32>(-0.05f, 0.39f, 0.12f), vec3<f32>(-0.2f, 0.32f, -0.2f), vec3((_e805 > 0.5f)));
param_491 = _e827;
snShake_f((&param_489), (&param_490), (&param_491));
}
let _e828 = (*p_12);
param_492 = _e828;
snFall_f((&param_492));
let _e829 = snCol;
param_493 = _e829;
let _e830 = screenOf_f((&param_493));
let _e831 = clamp(_e830, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
return mix(_e831, ((_e831 * _e831) * (vec3<f32>(3f, 3f, 3f) - (_e831 * 2f))), vec3<f32>(0.35f, 0.35f, 0.35f));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_494: f32;
var phi_8203_: f32;
let _e596 = given.uStand[0u];
param_494 = _e596;
let _e597 = rot_f((&param_494));
let _e598 = (*p_13);
(*p_13) = (_e597 * _e598);
let _e602 = given.uBend[0u];
if (_e602 > 1.5f) {
let _e604 = (6.2831855f / _e602);
let _e605 = (*p_13);
let _e606 = length(_e605);
if (_e606 > 0.00001f) {
let _e609 = (*p_13)[1u];
let _e611 = (*p_13)[0u];
phi_8203_ = atan2(_e609, _e611);
} else {
phi_8203_ = 0f;
}
let _e614 = phi_8203_;
let _e621 = abs(((_e614 - (floor((_e614 / _e604)) * _e604)) - (3.1415927f / _e602)));
(*p_13) = (vec2<f32>(cos(_e621), sin(_e621)) * _e606);
}
let _e628 = given.uBend[1u];
let _e630 = (*p_13);
let _e631 = (*p_13);
let _e636 = (*p_13);
(*p_13) = (_e636 * max(0.2f, (1f + ((0.55f * _e628) * dot(_e630, _e631)))));
let _e640 = given.uBend[2u];
let _e643 = (*p_13)[1u];
let _e646 = given.uTime;
let _e650 = (*p_13)[1u];
let _e658 = (*p_13)[0u];
let _e663 = (*p_13)[0u];
let _e672 = (*p_13);
(*p_13) = (_e672 + (vec2<f32>((sin(((_e643 * 9f) + (_e646 * 0.53f))) + (0.6f * sin(((_e650 * 21f) - (_e646 * 0.71f))))), (sin(((_e658 * 8f) - (_e646 * 0.47f))) + (0.6f * sin(((_e663 * 19f) + (_e646 * 0.67f)))))) * (0.02f * _e640)));
let _e674 = (*p_13);
let _e677 = given.uStand[3u];
let _e681 = given.uStand;
return ((_e674 / vec2(_e677)) + _e681.yz);
}
fn main_1() {
var param_495: vec2<f32>;
var param_496: vec2<f32>;
var param_497: vec3<f32>;
var param_498: vec2<f32>;
var param_499: vec3<f32>;
var param_500: f32;
var param_501: vec3<f32>;
var param_502: vec2<f32>;
var phi_7779_: vec2<f32>;
var phi_7780_: vec3<f32>;
let _e601 = gl_FragCoord_1[0u];
let _e604 = given.uRes[1u];
let _e606 = gl_FragCoord_1[1u];
let _e608 = gl_FragCoord_1;
let _e613 = vec4<f32>(_e601, (_e604 - _e606), _e608.z, _e608.w).xy;
let _e615 = given.uRes;
let _e619 = ((_e613 - (_e615 * 0.5f)) / vec2(_e604));
let _e621 = given.uSize;
let _e624 = (_e619 / vec2((0.5f + _e621)));
let _e626 = given.uWorld;
let _e627 = (_e626 > 0.5f);
phi_7779_ = _e624;
if _e627 {
param_495 = _e624;
let _e628 = worldStand_f((&param_495));
phi_7779_ = _e628;
}
let _e630 = phi_7779_;
param_496 = _e630;
let _e631 = render_f((&param_496));
let _e632 = max(_e631, vec3<f32>(0f, 0f, 0f));
phi_7780_ = _e632;
if _e627 {
param_497 = _e632;
param_498 = _e619;
let _e633 = worldColour_f((&param_497), (&param_498));
phi_7780_ = _e633;
}
let _e635 = phi_7780_;
param_499 = _e635;
let _e637 = given.uHue;
param_500 = _e637;
let _e638 = hueShift_f((&param_499), (&param_500));
param_501 = _e638;
let _e639 = grade_f((&param_501));
let _e641 = given.uTime;
param_502 = (_e613 + vec2((fract(_e641) * 91.7f)));
let _e646 = hash21_f((&param_502));
let _e651 = clamp((_e639 + vec3(((_e646 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e651.x, _e651.y, _e651.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
