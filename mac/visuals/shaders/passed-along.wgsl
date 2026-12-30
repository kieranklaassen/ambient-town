const table_0: array<vec4<f32>, 10> = array<vec4<f32>, 10>(vec4<f32>(0.66f, 1f, 1f, 0f), vec4<f32>(-0.84f, 0.7f, -1f, -1.5f), vec4<f32>(-0.58f, 0.46f, -1f, 1f), vec4<f32>(0.17f, 0.37f, -1f, -2f), vec4<f32>(0.1f, 0.28f, 1f, 2f), vec4<f32>(-0.27f, 0.165f, 1f, 3f), vec4<f32>(-0.4f, 0.115f, 1f, -4f), vec4<f32>(0.44f, 0.1f, -1f, 4f), vec4<f32>(0.29f, 0.07f, -1f, -5f), vec4<f32>(-0.06f, 0.06f, -1f, 5f));
const table_1: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(0.53f, 0f, 0.0125f, 4f), vec4<f32>(0.02f, 0f, 0.016f, 5f), vec4<f32>(0.37f, 1f, 0.023f, 3f), vec4<f32>(-0.14f, 2f, 0.038f, 4f), vec4<f32>(0.68f, 3f, 0.043f, 2f), vec4<f32>(0.19f, 4f, 0.085f, 1f), vec4<f32>(0.88f, 5f, 0.125f, 2f), vec4<f32>(-0.66f, 7f, 0.37f, 0f));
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
var<private> paBright: f32;
var<private> paDark: f32;
var<private> paW: f32;
var<private> paSharp: f32;
var<private> paFlat: f32;
var<private> paHaze: vec3<f32>;
var<private> paSun: vec2<f32>;
var<private> paPx: f32;
var<private> paGold: f32;
var<private> paSnow: f32;
var<private> paDim: vec3<f32>;
var<private> paCloth: f32;
var<private> paWave: f32;
var<private> paChop: f32;
var<private> paGlint: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e585 = (*p);
(*p) = fract((_e585 * vec2<f32>(105.354f, 406.228f)));
let _e588 = (*p);
let _e589 = (*p);
let _e592 = (*p);
(*p) = (_e592 + vec2(dot(_e588, (_e589 + vec2<f32>(47.04f, 47.04f)))));
let _e596 = (*p)[0u];
let _e598 = (*p)[1u];
return fract((_e596 * _e598));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e585 = (*c);
let _e593 = (*c)[2u];
let _e597 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e585.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e597)) * _e593);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e587 = (*c_1);
let _e592 = (*c_1);
let _e598 = (*c_1)[2u];
let _e600 = (*c_1)[1u];
let _e603 = mix(vec4<f32>(_e587.z, _e587.y, -1f, 0.6666667f), vec4<f32>(_e592.y, _e592.z, 0f, -0.33333334f), vec4(step(_e598, _e600)));
q = _e603;
let _e606 = (*c_1)[0u];
let _e611 = (*c_1)[0u];
let _e616 = q[0u];
let _e617 = (*c_1)[0u];
r = mix(vec4<f32>(_e603.x, _e603.y, _e603.w, _e606), vec4<f32>(_e611, _e603.y, _e603.z, _e603.x), vec4(step(_e616, _e617)));
let _e622 = r[0u];
let _e624 = r[3u];
let _e626 = r[1u];
let _e628 = (_e622 - min(_e624, _e626));
let _e630 = r[2u];
let _e631 = r[3u];
let _e632 = r[1u];
let _e639 = r[0u];
let _e642 = r[0u];
return vec3<f32>(abs((_e630 + ((_e631 - _e632) / ((6f * _e628) + 0.000001f)))), (_e628 / (_e639 + 0.000001f)), _e642);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7190_: bool;
let _e589 = given.uCalm;
let _e590 = (_e589 <= 0f);
phi_7190_ = _e590;
if _e590 {
let _e592 = given.uPull;
phi_7190_ = (_e592 <= 0f);
}
let _e595 = phi_7190_;
if _e595 {
let _e596 = (*c_2);
return _e596;
}
let _e597 = (*c_2);
param = _e597;
let _e598 = gradeToHsv_f((&param));
h = _e598;
let _e600 = given.uArcMid;
let _e602 = given.uArcWide;
let _e604 = h[0u];
let _e612 = h[1u];
let _e615 = h[2u];
param_1 = vec3<f32>(fract((_e600 + (_e602 * sin((6.2831855f * (_e604 - 0.32f)))))), (_e612 * 0.9f), _e615);
let _e617 = gradeToRgb_f((&param_1));
let _e618 = (*c_2);
let _e620 = given.uPull;
(*c_2) = mix(_e618, _e617, vec3(_e620));
let _e623 = (*c_2);
let _e625 = (*c_2);
(*c_2) = mix(_e625, vec3(dot(_e623, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e589));
let _e629 = min(_e589, 0.5f);
let _e630 = (*c_2);
return ((_e630 * (1f - (0.2f * _e629))) + vec3((0.024f * _e629)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e586 = (*turn);
let _e587 = (_e586 * 6.2831855f);
let _e588 = cos(_e587);
let _e589 = (*c_3);
let _e591 = (*c_3);
let _e596 = (*c_3);
return (((_e589 * _e588) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e591) * sin(_e587))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e596)) * (1f - _e588)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e585 = (*c_4);
return dot(_e585, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7681_: f32;
var phi_7682_: vec3<f32>;
var phi_7683_: f32;
let _e589 = (*c_5);
let _e593 = given.uTouch[0u];
(*c_5) = (min(_e589, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e593)));
let _e597 = (*c_5);
let _e600 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e597, vec3((1f + (select(1.1f, 0.7f, (_e600 < 0f)) * _e600)))), vec3<f32>(0f, 0f, 0f));
let _e608 = (*c_5);
param_2 = _e608;
let _e609 = worldLight_f((&param_2));
let _e612 = given.uTouch[3u];
phi_7681_ = _e609;
if (_e612 > 0f) {
let _e614 = (*c_5);
(*c_5) = max((_e614 + vec3((_e612 * (1f - (2f * min(_e609, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e622 = (*c_5);
param_3 = _e622;
let _e623 = worldLight_f((&param_3));
phi_7681_ = _e623;
}
let _e625 = phi_7681_;
let _e627 = given.uToned;
if (_e627 > 0f) {
let _e629 = clamp(_e625, 0f, 1f);
if (_e629 < 0.5f) {
let _e633 = given.uTones[0i];
let _e636 = given.uTones[1i];
phi_7682_ = mix(_e633, _e636, vec3(smoothstep(0f, 0.5f, _e629)));
} else {
let _e642 = given.uTones[1i];
let _e645 = given.uTones[2i];
phi_7682_ = mix(_e642, _e645, vec3(smoothstep(0.5f, 1f, _e629)));
}
let _e650 = phi_7682_;
let _e651 = (*c_5);
(*c_5) = mix(_e651, _e650, vec3(_e627));
}
let _e654 = (*c_5);
param_4 = _e654;
let _e655 = worldLight_f((&param_4));
let _e657 = (*c_5);
let _e660 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e655), _e657, vec3((1f + (select(1.2f, 1f, (_e660 < 0f)) * _e660)))), vec3<f32>(0f, 0f, 0f));
let _e670 = given.uMist[3u];
if (_e670 > 0f) {
let _e673 = (*p_1)[1u];
let _e675 = clamp((0.5f + _e673), 0f, 1f);
let _e677 = given.uMistFrom;
if (_e677 < 0f) {
phi_7683_ = mix(1f, (1f - _e675), -(_e677));
} else {
phi_7683_ = mix(1f, _e675, _e677);
}
let _e684 = phi_7683_;
let _e685 = (*c_5);
let _e687 = given.uMist;
(*c_5) = mix(_e685, _e687.xyz, vec3(clamp((_e670 * mix(1f, (1.4f * _e684), abs(_e677))), 0f, 1f)));
}
let _e696 = (*c_5);
let _e698 = given.uEdge;
let _e699 = (*p_1);
return (_e696 * (1f - (_e698 * smoothstep(0.3f, 1.05f, length((_e699 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e585 = (*light);
(*light) = max(_e585, vec3<f32>(0f, 0f, 0f));
let _e587 = (*light);
let _e588 = (*light);
let _e592 = (*light);
(*light) = ((_e587 * (vec3<f32>(1f, 1f, 1f) + (_e588 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e592));
let _e595 = (*light);
return pow(_e595, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn paCov_f(d: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e586 = (*d);
let _e588 = (*px);
return clamp((0.5f - ((0.5f * _e586) / _e588)), 0f, 1f);
}
fn paSeg_f(p_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e587 = (*b);
let _e588 = (*a);
let _e589 = (_e587 - _e588);
let _e590 = (*p_2);
let _e591 = (*a);
let _e593 = (*p_2);
let _e594 = (*a);
return length(((_e590 - _e591) - (_e589 * clamp((dot((_e593 - _e594), _e589) / max(dot(_e589, _e589), 0.000001f)), 0f, 1f))));
}
fn paShip_f(q_1: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, fine: ptr<function, bool>) -> vec3<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var hq: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var v: vec2<f32>;
var param_23: f32;
var param_24: f32;
var m: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var ed: vec2<f32>;
var jq: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var phi_7532_: f32;
var phi_7535_: f32;
var phi_7534_: f32;
var phi_7533_: i32;
var phi_7541_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
let _e629 = (*px_1);
let _e630 = (0.6f * _e629);
let _e632 = (*q_1)[0u];
let _e635 = (*q_1)[0u];
let _e637 = (*q_1)[0u];
let _e639 = (0.125f + ((select(0.32f, 0.48f, (_e632 < 0f)) * _e635) * _e637));
let _e641 = (*q_1)[1u];
let _e643 = (*q_1)[1u];
let _e646 = (*q_1)[1u];
let _e650 = (*q_1)[0u];
let _e653 = (*q_1)[0u];
let _e655 = (*q_1)[1u];
let _e658 = (*q_1)[1u];
let _e661 = max(max((_e641 - _e639), (((-0.44f - (0.28f * _e643)) - (0.1f * smoothstep(0.1f, 0.26f, _e646))) - _e650)), max(((_e653 - 0.5f) - (0.2f * _e655)), (-0.02f - _e658)));
paCloth = 0f;
let _e664 = given.uOwn[6i];
let _e666 = max(-(_e664), 0f);
phi_7532_ = _e661;
if (_e666 > 0f) {
let _e668 = (*q_1)[0u];
let _e670 = (*q_1)[0u];
let _e672 = (0.045f + ((0.55f * _e668) * _e670));
let _e673 = (*q_1)[1u];
let _e675 = (*q_1)[0u];
let _e678 = (*q_1)[1u];
let _e682 = (*q_1)[1u];
let _e685 = (*q_1)[0u];
let _e687 = (*q_1)[1u];
let _e692 = (*q_1)[1u];
let _e695 = (*q_1)[1u];
let _e701 = (*q_1);
let _e706 = (*q_1);
param_5 = _e706;
param_6 = vec2<f32>(0.12f, 0.22f);
param_7 = vec2<f32>(0.2f, 0.14f);
let _e707 = paSeg_f((&param_5), (&param_6), (&param_7));
let _e710 = (*q_1);
param_8 = _e710;
param_9 = vec2<f32>(0.17f, 0.26f);
param_10 = vec2<f32>(0.44f, -0.02f);
let _e711 = paSeg_f((&param_8), (&param_9), (&param_10));
let _e715 = (*q_1);
param_11 = _e715;
param_12 = vec2<f32>(-0.3f, 0.06f);
param_13 = vec2<f32>(-0.28f, 0.33f);
let _e716 = paSeg_f((&param_11), (&param_12), (&param_13));
let _e720 = (*q_1);
let _e725 = min(min(min(min(min(min(max(max((_e673 - _e672), ((abs(_e675) - 0.34f) - (0.35f * _e678))), (-0.02f - _e682)), max(((abs(((_e685 - 0.14f) + (0.06f * _e687))) - 0.034f) + (0.06f * _e692)), (abs((_e695 - 0.15f)) - 0.11f))), (length((_e701 - vec2<f32>(0.13f, 0.285f))) - 0.022f)), (_e707 - 0.012f)), ((_e711 - 0.005f) - _e630)), ((_e716 - 0.006f) - _e630)), (length(((_e720 - vec2<f32>(-0.04f, 0.07f)) * vec2<f32>(1f, 1.3f))) - 0.06f));
let _e726 = (*q_1)[1u];
param_14 = (abs(((_e726 - _e672) + 0.018f)) - 0.004f);
let _e731 = (*px_1);
param_15 = _e731;
let _e732 = paCov_f((&param_14), (&param_15));
if (_e666 > 0.99f) {
param_16 = _e725;
let _e734 = (*px_1);
param_17 = _e734;
let _e735 = paCov_f((&param_16), (&param_17));
return vec3<f32>(_e735, 0f, _e732);
}
phi_7532_ = mix(_e661, _e725, _e666);
}
let _e739 = phi_7532_;
let _e740 = (*q_1)[1u];
param_18 = (abs(((_e740 - _e639) + 0.028f)) - 0.004f);
let _e745 = (*px_1);
param_19 = _e745;
let _e746 = paCov_f((&param_18), (&param_19));
let _e747 = (*q_1);
hq = (_e747 - vec2<f32>(0.3f, 0.135f));
let _e750 = hq[0u];
let _e754 = hq[1u];
let _e759 = (*q_1);
param_20 = _e759;
param_21 = vec2<f32>(-0.45f, 0.225f);
param_22 = vec2<f32>(-0.71f, 0.318f);
let _e760 = paSeg_f((&param_20), (&param_21), (&param_22));
let _e764 = (*q_1)[0u];
let _e768 = (1f - clamp(((-0.5f - _e764) * 6.25f), 0f, 1f));
let _e769 = (*q_1)[1u];
let _e775 = (*q_1)[0u];
let _e780 = (*fine);
let _e783 = hq[0u];
let _e787 = hq[1u];
v = vec2<f32>((fract((_e783 * 15f)) - 0.5f), ((_e787 - 0.031f) * 15f));
let _e792 = v[0u];
let _e796 = v[1u];
let _e800 = (*px_1);
param_23 = max((abs(_e792) - 0.2f), (abs(_e796) - 0.19f));
param_24 = (15f * _e800);
let _e802 = paCov_f((&param_23), (&param_24));
let _e803 = hq[0u];
let _e807 = (*px_1);
phi_7535_ = (max((abs((_e769 - ((0.17f * _e768) * _e768))) * 0.7f), (abs((_e775 + 0.58f)) - 0.08f)) - select(0f, 0.0025f, _e780));
phi_7534_ = min(min(_e739, max((abs(_e750) - 0.115f), (abs(_e754) - 0.05f))), ((_e760 - 0.009f) - _e630));
phi_7533_ = 0i;
loop {
let _e811 = phi_7535_;
let _e813 = phi_7534_;
let _e815 = phi_7533_;
local = _e813;
local_1 = _e811;
if (_e815 < 2i) {
let _e817 = (_e815 == 0i);
let _e818 = select(0.27f, -0.12f, _e817);
let _e819 = select(0.58f, 0.8f, _e817);
let _e820 = (_e819 * 0.94f);
let _e821 = (*q_1)[0u];
let _e823 = (*q_1)[1u];
let _e827 = (*q_1)[1u];
let _e828 = vec2<f32>(abs(((_e821 - _e818) - (0.02f * _e823))), _e827);
m = _e828;
let _e830 = m[0u];
let _e831 = (*q_1)[1u];
let _e837 = (*q_1)[1u];
let _e839 = (*q_1)[1u];
let _e844 = vec2<f32>(0f, _e820);
param_25 = _e828;
param_26 = _e844;
param_27 = vec2<f32>(0.08f, 0.14f);
let _e845 = paSeg_f((&param_25), (&param_26), (&param_27));
let _e848 = (_e818 + (0.02f * _e819));
let _e850 = vec2(_e817);
let _e852 = (*q_1);
param_28 = _e852;
param_29 = vec2<f32>(_e848, _e820);
param_30 = select(vec2<f32>(-0.11f, 0.62f), vec2<f32>(-0.7f, 0.315f), _e850);
let _e853 = paSeg_f((&param_28), (&param_29), (&param_30));
let _e854 = min(min(_e811, _e845), _e853);
let _e855 = (*fine);
phi_7541_ = _e854;
if _e855 {
let _e856 = (*q_1)[1u];
let _e862 = m[0u];
let _e863 = (*q_1)[1u];
param_31 = _e828;
param_32 = _e844;
param_33 = vec2<f32>(0.055f, 0.14f);
let _e870 = paSeg_f((&param_31), (&param_32), (&param_33));
let _e871 = (*q_1)[1u];
let _e874 = (*q_1)[1u];
phi_7541_ = min(_e854, min(_e870, max(max((abs((fract((_e856 * 26f)) - 0.5f)) * 0.03846154f), (_e862 - ((0.08f * (_e820 - _e863)) / (_e820 - 0.14f)))), max((_e871 - (_e819 * 0.8f)), (0.15f - _e874)))));
}
let _e881 = phi_7541_;
let _e882 = max(_e664, 0f);
local_2 = _e881;
if (_e882 > 0f) {
let _e884 = (*q_1)[1u];
let _e888 = ((_e884 - 0.25f) / ((_e819 * 0.9118f) - 0.25f));
let _e899 = (*q_1)[0u];
let _e901 = (*q_1)[1u];
let _e903 = ((_e899 - _e818) - (0.02f * _e901));
let _e904 = (_e903 - 0.012f);
let _e916 = select(vec2<f32>(-0.1f, 0.36f), vec2<f32>(-0.66f, 0.31f), _e850);
ed = (vec2<f32>(_e848, (_e819 * 0.90239996f)) - _e916);
let _e918 = (*q_1);
jq = (_e918 - _e916);
let _e921 = jq[1u];
let _e923 = ed[1u];
let _e925 = clamp((_e921 / _e923), 0f, 1f);
let _e927 = jq[0u];
let _e929 = ed[0u];
let _e931 = (_e927 - (_e929 * _e925));
let _e940 = jq[1u];
let _e941 = ed[1u];
let _e947 = (*q_1)[1u];
let _e955 = paCloth;
param_34 = max(max((0.012f - _e903), (_e904 - (((0.36f * (1f - (0.72f * _e888))) * select(0.75f, 1f, _e817)) + (0.06f * sin((3.1415927f * clamp(_e888, 0f, 1f))))))), ((abs((_e888 - 0.5f)) - 0.5f) + (0.06f * _e904)));
let _e956 = (*px_1);
param_35 = _e956;
let _e957 = paCov_f((&param_34), (&param_35));
param_36 = max(max(-(_e931), ((_e931 - (((0.27f * (1f - _e925)) * _e925) * 2.2f)) - 0.02f)), (abs(((_e940 / _e941) - 0.5f)) - 0.48f));
let _e963 = (*px_1);
param_37 = _e963;
let _e964 = paCov_f((&param_36), (&param_37));
paCloth = max(_e955, ((_e882 * max((_e957 * (0.75f + (0.25f * clamp((_e904 * 3.3333333f), 0f, 1f)))), (_e964 * (0.7f + (0.4f * clamp((_e931 * 5f), 0f, 1f)))))) * (0.88f + (0.12f * smoothstep(0f, 0.2f, abs((fract((_e947 * 15f)) - 0.5f)))))));
}
let _e974 = (*q_1)[0u];
let _e978 = clamp((((_e974 - _e818) - 0.02f) * 3.3333333f), 0f, 1f);
let _e979 = (*q_1);
local_3 = min(min(_e813, max(((_e830 - (0.011f * (1.2f - (_e831 / _e819)))) - _e630), max((_e837 - _e819), (0.1f - _e839)))), (length((_e979 - vec2<f32>(((_e818 + 0.02f) + (0.3f * _e978)), (0.24f + (0.035f * _e978))))) - ((0.022f + (0.004f * sin((_e978 * 40f)))) * (1.1f - (0.6f * _e978)))));
continue;
} else {
break;
}
continuing {
let _e1014 = local_2;
phi_7535_ = _e1014;
let _e1017 = local_3;
phi_7534_ = _e1017;
phi_7533_ = (_e815 + 1i);
}
}
let _e999 = local;
param_38 = _e999;
let _e1000 = (*px_1);
param_39 = _e1000;
let _e1001 = paCov_f((&param_38), (&param_39));
let _e1003 = local_1;
param_40 = ((_e1003 - 0.0018f) - _e630);
let _e1006 = (*px_1);
param_41 = _e1006;
let _e1007 = paCov_f((&param_40), (&param_41));
return vec3<f32>(max(_e1001, (0.75f * _e1007)), ((_e802 * step(abs(_e803), 0.1f)) * step(_e807, 0.012f)), _e746);
}
fn paEcho_f(n: ptr<function, f32>) -> f32 {
var phi_7363_: f32;
let _e585 = (*n);
if (_e585 < 0.5f) {
let _e588 = given.uHits;
phi_7363_ = (_e588 * _e588);
} else {
let _e591 = given.uHits;
let _e593 = (*n);
phi_7363_ = (clamp((1f - (abs(((_e591 - 1f) + (0.19f * _e593))) * 5f)), 0f, 1f) * clamp((_e591 * 5f), 0f, 1f));
}
let _e604 = phi_7363_;
let _e606 = given.uCue;
return max(_e604, _e606);
}
fn paH1_f(n_1: ptr<function, f32>) -> f32 {
let _e585 = (*n_1);
(*n_1) = fract((_e585 * 0.1031f));
let _e588 = (*n_1);
let _e590 = (*n_1);
(*n_1) = (_e590 * (_e588 + 33.33f));
let _e592 = (*n_1);
let _e593 = (*n_1);
let _e595 = (*n_1);
(*n_1) = (_e595 * (_e592 + _e593));
let _e597 = (*n_1);
return fract(_e597);
}
fn paSign_f(t: ptr<function, f32>) -> f32 {
var m_1: vec2<f32>;
var on: vec2<f32>;
var param_42: f32;
var param_43: f32;
let _e589 = (*t);
let _e590 = floor(_e589);
let _e591 = (*t);
let _e594 = vec2<f32>(_e590, (_e590 + 1f));
let _e598 = (_e594 - (floor((_e594 / vec2<f32>(91f, 91f))) * vec2<f32>(91f, 91f)));
m_1 = _e598;
let _e600 = m_1[0u];
param_42 = (_e600 + 5f);
let _e602 = paH1_f((&param_42));
let _e604 = m_1[1u];
param_43 = (_e604 + 5f);
let _e606 = paH1_f((&param_43));
on = (step(vec2<f32>(0.42f, 0.42f), vec2<f32>(_e602, _e606)) * step((_e598 - (floor((_e598 / vec2<f32>(13f, 13f))) * vec2<f32>(13f, 13f))), vec2<f32>(7.5f, 7.5f)));
let _e616 = on[0u];
let _e618 = on[1u];
return mix(_e616, _e618, smoothstep(0.35f, 0.9f, (_e591 - _e590)));
}
fn paLamp_f(p_3: ptr<function, vec2<f32>>, l: ptr<function, vec2<f32>>, wl: ptr<function, f32>, s: ptr<function, f32>, thick: ptr<function, f32>) -> f32 {
var d_1: vec2<f32>;
var param_44: f32;
var param_45: f32;
var phi_7542_: f32;
let _e592 = (*p_3);
let _e593 = (*l);
let _e594 = (_e592 - _e593);
d_1 = _e594;
let _e595 = length(_e594);
let _e596 = (*s);
let _e598 = (0.45f + (0.55f * _e596));
let _e599 = -(_e595);
let _e604 = (*thick);
let _e608 = (*thick);
let _e615 = (*s);
let _e617 = paPx;
let _e621 = paPx;
let _e622 = (*thick);
let _e624 = (*s);
param_44 = (_e595 - max((0.0065f * _e615), (1.3f * _e617)));
param_45 = max(_e621, (0.001f + ((0.002f * _e622) * _e624)));
let _e628 = paCov_f((&param_44), (&param_45));
let _e630 = (((0.34f * exp((_e599 / (0.016f * _e598)))) + ((0.04f + (0.05f * _e604)) * exp((_e599 / ((0.075f * _e598) * (0.6f + _e608)))))) + (1.8f * _e628));
let _e631 = (*wl);
let _e633 = (*p_3)[1u];
let _e634 = (_e631 - _e633);
phi_7542_ = _e630;
if (_e634 > 0f) {
let _e637 = (*l)[1u];
let _e638 = (*wl);
let _e640 = max((_e637 - _e638), 0.01f);
let _e642 = d_1[0u];
let _e643 = paWave;
let _e648 = paChop;
let _e650 = (_e642 + (((_e643 - 0.5f) * (0.012f + (0.16f * _e634))) * _e648));
let _e651 = (*s);
let _e655 = paChop;
let _e657 = ((0.004f + (0.006f * _e651)) + ((0.055f * _e634) * _e655));
let _e665 = given.uOwn[3i];
let _e679 = paGlint;
phi_7542_ = ((0.4f * _e630) + ((((0.8f * exp(((-(_e650) * _e650) / (_e657 * _e657)))) * (smoothstep(0f, (0.4f * _e640), _e634) * exp((-(max((_e634 - _e640), 0f)) * (3.2f + (1.4f * _e665)))))) * mix(1f, _e679, 0.93f)) * clamp(((0.02f / _e657) + 0.12f), 0f, 1f)));
}
let _e688 = phi_7542_;
return _e688;
}
fn paFit_f() -> f32 {
let _e584 = paW;
return mix(0.62f, 1f, clamp(((_e584 - 0.28f) * 2f), 0f, 1f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_334_: bool;
var phi_341_: bool;
var phi_348_: bool;
let _e586 = (*uv)[0u];
let _e587 = (_e586 < 0f);
phi_334_ = _e587;
if !(_e587) {
let _e589 = (*uv)[0u];
phi_334_ = (_e589 > 1f);
}
let _e592 = phi_334_;
phi_341_ = _e592;
if !(_e592) {
let _e595 = (*uv)[1u];
phi_341_ = (_e595 < 0f);
}
let _e598 = phi_341_;
phi_348_ = _e598;
if !(_e598) {
let _e601 = (*uv)[1u];
phi_348_ = (_e601 > 1f);
}
let _e604 = phi_348_;
if _e604 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e605 = (*uv);
let _e606 = textureSample(uMapT, uMapS, _e605);
return _e606;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_46: vec2<f32>;
var param_47: vec2<f32>;
let _e587 = (*p_4);
param_46 = _e587;
let _e588 = hash21_f((&param_46));
let _e589 = (*p_4);
param_47 = ((_e589 + vec2(_e588)) + vec2<f32>(17.3f, 17.3f));
let _e593 = hash21_f((&param_47));
return vec2<f32>(_e588, _e593);
}
fn paDn_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e587 = (*b_1);
let _e588 = (*a_1);
let _e589 = (*x);
return (1f - smoothstep(_e587, _e588, _e589));
}
fn paN_f(x_1: ptr<function, f32>) -> f32 {
var param_48: f32;
var param_49: f32;
let _e587 = (*x_1);
let _e588 = floor(_e587);
let _e589 = (*x_1);
let _e590 = (_e589 - _e588);
param_48 = _e588;
let _e595 = paH1_f((&param_48));
param_49 = (_e588 + 1f);
let _e597 = paH1_f((&param_49));
return mix(_e595, _e597, ((_e590 * _e590) * (3f - (2f * _e590))));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
let _e590 = (*p_5);
let _e591 = floor(_e590);
let _e592 = (*p_5);
let _e593 = fract(_e592);
f = ((_e593 * _e593) * (vec2<f32>(3f, 3f) - (_e593 * 2f)));
param_50 = _e591;
let _e598 = hash21_f((&param_50));
param_51 = (_e591 + vec2<f32>(1f, 0f));
let _e600 = hash21_f((&param_51));
let _e602 = f[0u];
param_52 = (_e591 + vec2<f32>(0f, 1f));
let _e605 = hash21_f((&param_52));
param_53 = (_e591 + vec2<f32>(1f, 1f));
let _e607 = hash21_f((&param_53));
let _e608 = f[0u];
let _e611 = f[1u];
return mix(mix(_e598, _e600, _e602), mix(_e605, _e607, _e608), _e611);
}
fn paNight_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var low: vec3<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var mo: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var g: vec2<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: vec2<f32>;
var at: vec4<f32>;
var at_1: vec4<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var q_2: vec2<f32>;
var sh: vec3<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: bool;
var param_101: f32;
var phi_7543_: vec3<f32>;
var phi_7547_: vec3<f32>;
var phi_7546_: vec3<f32>;
var phi_7548_: vec3<f32>;
var phi_7544_: i32;
var phi_7673_: f32;
var phi_7675_: f32;
var phi_7545_: vec3<f32>;
var phi_7549_: vec3<f32>;
var phi_7628_: vec3<f32>;
var phi_7588_: vec3<f32>;
var phi_7553_: i32;
var phi_7551_: f32;
var phi_7550_: i32;
var phi_7552_: i32;
var phi_6113_: bool;
var phi_6125_: bool;
var phi_6126_: bool;
var local_4: i32;
var local_5: i32;
var local_6: i32;
var phi_7558_: f32;
var local_7: i32;
var local_8: i32;
var phi_7560_: i32;
var local_9: i32;
var phi_7562_: f32;
var phi_7563_: f32;
var phi_7566_: f32;
var phi_7577_: f32;
var phi_7578_: f32;
var phi_7579_: f32;
var phi_7580_: f32;
var phi_7601_: f32;
var phi_7614_: f32;
var phi_7612_: f32;
var local_10: i32;
var phi_6503_: bool;
var phi_7642_: f32;
var phi_7615_: vec3<f32>;
var phi_7643_: vec3<f32>;
var phi_7640_: f32;
var local_11: i32;
var local_12: f32;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: i32;
var local_18: f32;
var local_19: i32;
let _e643 = given.uDrone;
let _e648 = given.uOwn[2i];
let _e651 = paDark;
let _e654 = clamp((((0.48f + (0.18f * _e643)) + (0.48f * _e648)) - (0.15f * _e651)), 0f, 1f);
let _e655 = paGold;
let _e657 = paSnow;
let _e660 = (vec3<f32>(0.012f, 0.019f, 0.026f) + ((vec3<f32>(0.033f, 0.003f, 0.004f) * _e655) + (vec3<f32>(-0.004f, 0.007f, 0.024f) * _e657)));
let _e661 = paGold;
let _e663 = paSnow;
let _e666 = (vec3<f32>(0.115f, 0.142f, 0.148f) + ((vec3<f32>(0.145f, -0.027f, -0.09f) * _e661) + (vec3<f32>(-0.055f, -0.015f, 0.02f) * _e663)));
let _e669 = paBright;
let _e672 = paDark;
let _e675 = (mix(_e660, ((_e660 * 8f) + vec3<f32>(0.1f, 0.12f, 0.19f)), vec3(_e669)) * (1f - (0.65f * _e672)));
let _e678 = paBright;
let _e681 = paDark;
let _e686 = given.uPad;
let _e693 = given.uOwn[5i];
let _e697 = ((mix(_e666, ((_e666 * 2.5f) + vec3<f32>(0.5f, 0.42f, 0.39f)), vec3(_e678)) * (1f - (0.65f * _e681))) * (((1f + (0.45f * _e686)) + (0.3f * _e643)) * (1f + (0.4f * _e693))));
low = _e697;
let _e699 = low[1u];
let _e702 = given.uKind[1i];
low = mix(_e697, ((((_e702 * _e702) * 1.8f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e699), vec3((0.35f * _e686)));
let _e711 = (*p_6)[1u];
let _e712 = (_e711 - 0.075f);
let _e713 = (0.075f - _e711);
let _e714 = max(_e713, 0f);
let _e715 = (_e714 + 0.03f);
let _e716 = (1f / _e715);
let _e718 = (*p_6)[0u];
let _e722 = given.uTime;
param_54 = vec2<f32>((((_e718 * _e716) * 0.55f) + (_e722 * 0.05f)), ((3.6f / _e715) - (_e722 * 0.13f)));
let _e729 = noise_f((&param_54));
let _e730 = (*p_6)[0u];
param_55 = vec2<f32>((((_e730 * _e716) * 1.5f) - (_e722 * 0.07f)), (((9f / _e715) + (_e722 * 0.16f)) + (4f * _e729)));
let _e741 = noise_f((&param_55));
paWave = ((0.62f * _e729) + (0.38f * _e741));
let _e747 = given.uOwn[3i];
paChop = (1f + (0.85f * _e747));
paGlint = (smoothstep(0.42f, 0.72f, ((0.45f * _e729) + (0.55f * _e741))) * 1.9f);
let _e755 = (*p_6)[0u];
let _e758 = given.uTravel;
let _e763 = (*p_6)[1u];
let _e767 = vec2<f32>((((_e755 * 1.3f) + (_e758 * 0.015f)) + (_e722 * 0.004f)), ((_e763 * 4.5f) - (_e722 * 0.003f)));
param_56 = _e767;
let _e768 = noise_f((&param_56));
param_57 = ((_e767 * 2.3f) + vec2<f32>(3f, 3f));
let _e772 = noise_f((&param_57));
param_58 = ((_e767 * vec2<f32>(4.6f, 6.1f)) + vec2<f32>(8f, 8f));
let _e777 = noise_f((&param_58));
let _e779 = (((0.55f * _e768) + (0.3f * _e772)) + (0.15f * _e777));
let _e780 = low;
let _e781 = abs(_e712);
let _e785 = (_e712 < 0f);
let _e797 = (mix(_e675, _e780, vec3(clamp((exp(((-(_e781) * mix(5.5f, 2.2f, _e654)) * select(1f, 1.7f, _e785))) * (0.45f + (0.6f * _e779))), 0f, 1f))) * (0.75f + (0.5f * _e779)));
let _e800 = given.uOwn[7i];
let _e801 = max(_e800, 0f);
phi_7546_ = _e797;
if (_e801 > 0f) {
let _e803 = (*p_6);
let _e804 = paW;
let _e807 = (_e803 - vec2<f32>((-0.2f * _e804), 0.225f));
mo = _e807;
let _e808 = length(_e807);
param_59 = ((_e807 * 9f) + vec2<f32>(3f, 3f));
let _e811 = noise_f((&param_59));
param_60 = (_e807 * 23f);
let _e814 = noise_f((&param_60));
let _e820 = paSnow;
let _e823 = paGold;
let _e830 = paBright;
let _e832 = mix(mix(vec3<f32>(1f, 0.72f, 0.42f), vec3<f32>(0.75f, 0.85f, 1f), vec3(((0.5f + (0.5f * _e820)) - (0.5f * _e823)))), (mix(vec3<f32>(1f, 0.4f, 0.16f), _e702, vec3<f32>(0.3f, 0.3f, 0.3f)) * 1.9f), vec3(_e830));
let _e833 = (_e832 * _e801);
let _e841 = (_e712 > 0f);
let _e844 = (_e797 + (((_e833 * (0.16f + (0.12f * _e686))) * exp((_e808 * -4f))) * select(0.4f, 1f, _e841)));
phi_7543_ = _e844;
if _e841 {
let _e845 = paBright;
let _e848 = paBright;
let _e857 = paPx;
param_61 = (_e808 - 0.17f);
param_62 = ((1.5f * _e857) + (0.004f * _e654));
let _e861 = paCov_f((&param_61), (&param_62));
phi_7543_ = mix(_e844, (((_e832 * mix((0.8f + (0.2f * smoothstep(0.3f, 0.6f, ((_e811 * 0.7f) + (0.3f * _e814))))), 1f, _e845)) * mix(0.9f, mix(0.5f, 0.85f, _e848), _e654)) * mix(0.75f, 1f, clamp((_e712 * 7f), 0f, 1f))), vec3(((_e801 * _e861) * clamp((0.35f + (_e712 * 5f)), 0f, 1f))));
}
let _e870 = phi_7543_;
let _e872 = mo[0u];
let _e875 = (_e872 / (0.1f + (0.5f * _e714)));
phi_7547_ = _e870;
if _e785 {
let _e880 = paGlint;
let _e883 = given.uLevel;
let _e887 = given.uHits;
phi_7547_ = (_e870 + (((((_e833 * exp((-(_e875) * _e875))) * _e880) * ((0.32f + (0.2f * _e883)) + (0.5f * _e887))) * exp((_e714 * -1.3f))) * smoothstep(0f, 0.02f, _e714)));
}
let _e899 = phi_7547_;
phi_7546_ = _e899;
}
let _e901 = phi_7546_;
let _e903 = max(-(_e800), 0f);
let _e904 = (_e903 > 0f);
phi_7545_ = _e901;
if _e904 {
phi_7548_ = _e901;
phi_7544_ = 0i;
loop {
let _e906 = phi_7548_;
let _e908 = phi_7544_;
local_15 = _e906;
if (_e908 < 3i) {
let _e910 = f32(_e908);
let _e911 = (_e712 > 0f);
if _e911 {
phi_7673_ = _e712;
} else {
let _e913 = paWave;
phi_7673_ = ((_e713 * 1.1f) + ((0.05f * (_e913 - 0.5f)) * clamp((_e714 * 8f), 0f, 1f)));
}
let _e921 = phi_7673_;
let _e922 = (*p_6)[0u];
let _e923 = paW;
let _e935 = (*p_6)[0u];
let _e938 = (_e910 * 9f);
param_63 = ((_e935 * (4f - _e910)) + _e938);
let _e940 = paN_f((&param_63));
let _e943 = (*p_6)[0u];
param_64 = ((_e943 * 17f) + (_e910 * 5f));
let _e947 = paN_f((&param_64));
let _e950 = (*p_6)[0u];
param_65 = (_e950 * 61f);
let _e952 = paN_f((&param_65));
let _e959 = ((((0.03f + (0.42f * smoothstep(-0.1f, 0.75f, ((abs(((_e922 / _e923) + (0.16f * (_e910 - 1f)))) + (0.25f * _e910)) - 0.35f)))) * (((0.55f + (0.75f * _e940)) + (0.22f * _e947)) + (0.06f * _e952))) * (0.75f + (0.12f * _e910))) * _e903);
let _e962 = (*p_6)[0u];
param_66 = vec2<f32>(((_e962 * 26f) + (9f * _e921)), ((_e921 * 9f) + (_e910 * 4f)));
let _e970 = noise_f((&param_66));
let _e972 = (*p_6)[0u];
param_67 = vec2<f32>(((_e972 * 41f) - (30f * _e921)), ((_e921 * 36f) + _e938));
let _e979 = noise_f((&param_67));
let _e982 = (*p_6)[0u];
param_68 = vec2<f32>(((_e982 * 120f) + (40f * _e921)), ((_e921 * 95f) + (_e910 * 7f)));
let _e990 = noise_f((&param_68));
let _e992 = (((0.5f * _e970) + (0.3f * _e979)) + (0.2f * _e990));
let _e1002 = low;
let _e1010 = paSnow;
let _e1012 = paBright;
let _e1021 = (*p_6)[0u];
let _e1024 = vec2<f32>((_e1021 * 60f), (_e921 * 60f));
let _e1025 = floor(_e1024);
param_69 = (_e1025 + vec2((_e910 * 31f)));
let _e1029 = hash21_f((&param_69));
param_70 = 0.09f;
param_71 = 0.02f;
param_72 = _e921;
let _e1032 = paDn_f((&param_70), (&param_71), (&param_72));
param_73 = 0.35f;
param_74 = 0.1f;
param_75 = length((fract(_e1024) - vec2<f32>(0.5f, 0.5f)));
let _e1039 = paDn_f((&param_73), (&param_74), (&param_75));
let _e1042 = given.uKeys;
param_76 = _e1025;
let _e1045 = hash21_f((&param_76));
let _e1050 = given.uBands[i32((_e1045 * 15f))];
let _e1054 = paBright;
let _e1057 = given.uHits;
if _e911 {
phi_7675_ = 1f;
} else {
phi_7675_ = (0.75f * exp((_e714 * -1.5f)));
}
let _e1077 = phi_7675_;
local_14 = mix(_e906, (mix(((mix(mix((_e675 * 0.5f), (_e1002 * 0.35f), vec3<f32>(0.4f, 0.4f, 0.4f)), ((_e1002 * 1.25f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((((smoothstep(0.45f, 0.68f, ((_e921 / max(_e959, 0.02f)) + (0.5f * (_e992 - 0.5f)))) * smoothstep(0.1f, 0.3f, _e959)) * (0.35f + (0.4f * _e992))) * ((0.5f + _e1010) + (0.5f * _e1012))))) * (0.75f + (0.5f * _e992))) + ((((((vec3<f32>(1f, 0.5f, 0.18f) * step(0.93f, _e1029)) * _e1032) * step(0.012f, _e921)) * _e1039) * ((0.35f + (0.8f * _e1042)) + (0.5f * _e1050))) * ((1f - _e1054) + (3f * _e1057)))), _e906, vec3(clamp(((0.62f - (0.22f * _e910)) * (0.6f + (_e654 * 0.8f))), 0f, 1f))) * select(0.6f, 1f, _e911)), vec3((smoothstep(-0.003f, 0.003f, (_e959 - _e921)) * _e1077)));
continue;
} else {
break;
}
continuing {
let _e1663 = local_14;
phi_7548_ = _e1663;
phi_7544_ = (_e908 + 1i);
}
}
let _e1669 = local_15;
phi_7545_ = _e1669;
}
let _e1083 = phi_7545_;
phi_7549_ = _e1083;
if _e904 {
let _e1084 = (*p_6)[0u];
let _e1086 = paW;
let _e1089 = given.uHits;
let _e1092 = ((abs(_e1084) / _e1086) - (1.1f * (1f - _e1089)));
let _e1102 = paGlint;
phi_7549_ = (_e1083 + ((((vec3<f32>(1.6f, 0.8f, 0.288f) * _e903) * _e1089) * exp((((_e1092 * -4f) * (_e1092 * 4f)) - (_e781 * 26f)))) * (0.5f + (0.5f * _e1102))));
}
let _e1108 = phi_7549_;
let _e1109 = (*p_6);
let _e1110 = (_e1109 * 34f);
g = _e1110;
let _e1111 = floor(_e1110);
param_77 = _e1111;
let _e1113 = hash22_f((&param_77));
let _e1116 = g;
let _e1117 = (_e1116 - ((_e1111 + vec2<f32>(0.15f, 0.15f)) + (_e1113 * 0.7f)));
g = _e1117;
let _e1118 = paDark;
param_78 = 0.07f;
param_79 = 0f;
param_80 = length(_e1117);
let _e1121 = paDn_f((&param_78), (&param_79), (&param_80));
param_81 = (_e1111 + vec2<f32>(7f, 7f));
let _e1126 = hash21_f((&param_81));
let _e1133 = (_e1108 + (((((vec3<f32>(0.5f, 0.6f, 0.75f) * _e1118) * _e1121) * (1f - _e801)) * step(0.72f, _e1126)) * clamp(((_e712 * 4f) - _e654), 0f, 1f)));
phi_7628_ = _e1133;
if _e785 {
let _e1135 = low;
let _e1137 = paBright;
param_82 = 0.75f;
param_83 = 0.3f;
let _e1142 = paWave;
param_84 = _e1142;
let _e1143 = paDn_f((&param_82), (&param_83), (&param_84));
let _e1147 = paFlat;
let _e1153 = paSharp;
let _e1154 = paWave;
let _e1164 = (*p_6)[0u];
let _e1167 = given.uRes[1u];
let _e1171 = given.uRes[0u];
param_85 = vec2<f32>((((_e1164 * _e1167) / _e1171) + 0.5f), clamp((_e714 * 2f), 0f, 1f));
let _e1177 = piece_f((&param_85));
let _e1178 = _e1177.xyz;
let _e1180 = paGlint;
let _e1186 = paBright;
let _e1190 = low;
let _e1192 = given.uTexture;
let _e1194 = paSharp;
phi_7628_ = (((mix(_e1133, mix((_e675 * 0.42f), (_e1135 * 0.28f), vec3(_e1137)), vec3(((clamp((_e714 * 2.4f), 0f, 1f) * (0.6f + (0.4f * _e1143))) * (1f - (0.7f * _e1147))))) * (1f + ((_e1153 * ((2.6f * smoothstep(0.35f, 0.8f, _e1154)) - 0.6f)) * clamp((_e714 * 6f), 0f, 1f)))) + ((((_e1178 * _e1178) * (0.025f + (0.05f * _e1180))) * smoothstep(0f, 0.12f, _e714)) * (1f + _e1186))) + (((_e1190 * ((0.35f * _e1192) + (0.2f * _e1194))) * smoothstep(0.6f, 0.9f, ((0.3f * _e729) + (0.7f * _e741)))) * smoothstep(0f, 0.1f, _e714)));
}
let _e1207 = phi_7628_;
let _e1210 = given.uKind[3i];
let _e1214 = mix(vec3<f32>(0.72f, 0.95f, 1f), (((_e1210 * _e1210) * 1.4f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3<f32>(0.35f, 0.35f, 0.35f));
phi_7588_ = vec3<f32>(0f, 0f, 0f);
phi_7553_ = 0i;
phi_7551_ = 1f;
phi_7550_ = 0i;
loop {
let _e1216 = phi_7588_;
let _e1218 = phi_7553_;
let _e1220 = phi_7551_;
let _e1222 = phi_7550_;
local_12 = _e1220;
local_13 = _e1216;
if ((_e1222 < 10i) && (_e1220 > 0.01f)) {
phi_7552_ = _e1218;
loop {
let _e1227 = phi_7552_;
local_4 = _e1227;
local_5 = _e1227;
local_6 = _e1227;
local_7 = _e1227;
local_8 = _e1227;
local_19 = _e1227;
local_9 = _e1227;
local_10 = _e1227;
local_11 = _e1227;
if (_e1227 < 10i) {
let _e1230 = table_0[_e1227];
at = _e1230;
let _e1232 = at[1u];
let _e1235 = (*p_6)[1u];
let _e1236 = ((0.075f - (0.43f * _e1232)) - _e1235);
let _e1237 = (*p_6)[0u];
let _e1239 = at[0u];
let _e1240 = paW;
let _e1244 = (_e1227 == 0i);
let _e1246 = at[1u];
let _e1252 = (abs((_e1237 - (_e1239 * _e1240))) < ((0.05f + (select(0.75f, 1.35f, _e1244) * _e1246)) + (0.15f * max(_e1236, 0f))));
phi_6113_ = _e1252;
if _e1252 {
let _e1255 = at[1u];
phi_6113_ = (-(_e1236) < (0.07f + (select(0.85f, 1.4f, _e1244) * _e1255)));
}
let _e1260 = phi_6113_;
phi_6126_ = _e1260;
if _e1260 {
let _e1262 = at[3u];
let _e1263 = (_e1262 >= 0f);
phi_6125_ = _e1263;
if !(_e1263) {
phi_6125_ = (_e693 > 0.01f);
}
let _e1267 = phi_6125_;
phi_6126_ = _e1267;
}
let _e1269 = phi_6126_;
if _e1269 {
break;
}
continue;
} else {
break;
}
continuing {
phi_7552_ = (_e1227 + 1i);
}
}
let _e1272 = local_4;
if (_e1272 > 9i) {
break;
}
let _e1275 = local_5;
let _e1277 = table_0[_e1275];
at_1 = _e1277;
let _e1279 = at_1[1u];
let _e1283 = local_6;
let _e1284 = (_e1283 == 0i);
if _e1284 {
let _e1287 = given.uOwn[4i];
phi_7558_ = (0.05f * _e1287);
} else {
phi_7558_ = 0f;
}
let _e1290 = phi_7558_;
let _e1291 = ((0.075f - (0.43f * _e1279)) - _e1290);
let _e1293 = local_7;
if (_e1293 < 5i) {
let _e1694 = local_19;
phi_7560_ = _e1694;
} else {
let _e1296 = local_8;
phi_7560_ = (_e1296 - 5i);
}
let _e1299 = phi_7560_;
let _e1301 = at_1[3u];
if (_e1301 < 0f) {
phi_7563_ = smoothstep(0f, 0.8f, _e693);
} else {
let _e1305 = local_9;
if (_e1284 || (_e1305 == 4i)) {
phi_7562_ = 1f;
} else {
phi_7562_ = smoothstep(-1f, -0.3f, _e693);
}
let _e1310 = phi_7562_;
phi_7563_ = _e1310;
}
let _e1312 = phi_7563_;
let _e1313 = at_1[1u];
if _e1284 {
let _e1316 = given.uOwn[4i];
let _e1319 = paFit_f();
phi_7566_ = (exp2((0.6f * _e1316)) * _e1319);
} else {
phi_7566_ = 1f;
}
let _e1322 = phi_7566_;
let _e1323 = (_e1313 * _e1322);
let _e1325 = at_1[0u];
let _e1326 = paW;
let _e1328 = vec2<f32>((_e1325 * _e1326), _e1291);
let _e1329 = at_1[1u];
let _e1330 = sqrt(_e1329);
let _e1332 = at_1[3u];
let _e1333 = abs(_e1332);
let _e1334 = (_e1330 - 1f);
let _e1339 = (_e1312 * exp((_e1334 * (0.7f + (1.2f * _e654)))));
let _e1342 = given.uOwn[6i];
let _e1345 = vec2(max(-(_e1342), 0f));
let _e1348 = at_1[2u];
let _e1354 = at_1[2u];
let _e1361 = given.uKind[_e1299];
let _e1362 = (_e1361 * _e1361);
let _e1366 = (*p_6);
param_86 = _e1366;
param_87 = (((mix(vec2<f32>(-0.42f, 0.505f), vec2<f32>(-0.28f, 0.345f), _e1345) * vec2<f32>(_e1348, 1f)) * _e1323) + _e1328);
param_88 = _e1291;
param_89 = _e1323;
param_90 = _e654;
let _e1367 = paLamp_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
if (_e1299 == 0i) {
phi_7580_ = _e643;
} else {
if (_e1299 == 1i) {
phi_7579_ = _e686;
} else {
if (_e1299 == 2i) {
let _e1373 = given.uTexture;
phi_7578_ = _e1373;
} else {
if (_e1299 == 3i) {
let _e1376 = given.uPhrase;
phi_7577_ = _e1376;
} else {
let _e1378 = given.uLow;
phi_7577_ = _e1378;
}
let _e1380 = phi_7577_;
phi_7578_ = _e1380;
}
let _e1382 = phi_7578_;
phi_7579_ = _e1382;
}
let _e1384 = phi_7579_;
phi_7580_ = _e1384;
}
let _e1386 = phi_7580_;
param_91 = ((_e722 + 300f) - (1.4f * _e1333));
let _e1396 = paSign_f((&param_91));
if _e1284 {
let _e1398 = given.uLevel;
let _e1401 = given.uPhrase;
phi_7601_ = clamp(((0.15f * _e1398) + (1.3f * _e1401)), 0f, 1f);
} else {
let _e1406 = given.uLevel;
phi_7601_ = (1.1f * clamp((_e1406 * 2.4f), 0f, 1f));
}
let _e1411 = phi_7601_;
param_92 = _e1333;
let _e1413 = paEcho_f((&param_92));
let _e1423 = given.uKind[4i];
let _e1425 = given.uHits;
let _e1431 = (*p_6);
param_93 = _e1431;
param_94 = (((mix(vec2<f32>(-0.105f, 0.5f), vec2<f32>(0.22f, 0.15f), _e1345) * vec2<f32>(_e1354, 1f)) * _e1323) + _e1328);
param_95 = _e1291;
param_96 = (_e1323 * 1.25f);
param_97 = _e654;
let _e1432 = paLamp_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97));
let _e1436 = (*p_6);
q_2 = (_e1436 - _e1328);
let _e1439 = q_2[1u];
let _e1440 = (_e1439 < 0f);
let _e1441 = paPx;
let _e1442 = (_e1441 / _e1323);
phi_7614_ = _e1312;
phi_7612_ = _e1442;
if _e1440 {
let _e1443 = paWave;
let _e1446 = q_2[1u];
let _e1450 = paChop;
let _e1453 = q_2[0u];
q_2[0u] = (_e1453 + ((((_e1443 - 0.5f) * 0.35f) * min(-(_e1446), 0.2f)) * _e1450));
let _e1455 = q_2[1u];
q_2[1u] = -(_e1455);
let _e1457 = q_2[1u];
let _e1461 = q_2[1u];
phi_7614_ = (_e1312 * (0.8f * exp(((-(_e1461) / _e1323) * 1.4f))));
phi_7612_ = (_e1442 + (0.03f + (0.25f * _e1457)));
}
let _e1469 = phi_7614_;
let _e1471 = phi_7612_;
let _e1472 = q_2;
q_2 = (_e1472 / vec2(_e1323));
let _e1476 = q_2[0u];
let _e1477 = at_1[2u];
let _e1481 = local_10;
let _e1487 = paChop;
let _e1489 = q_2[1u];
q_2[0u] = ((_e1476 * _e1477) + (((0.006f * sin(((_e722 * 0.31f) + (f32(_e1481) * 2f)))) * _e1487) * _e1489));
let _e1492 = q_2[0u];
let _e1494 = (abs(_e1492) < 0.8f);
phi_6503_ = _e1494;
if _e1494 {
let _e1495 = q_2[1u];
phi_6503_ = (_e1495 < 0.82f);
}
let _e1498 = phi_6503_;
phi_7643_ = vec3<f32>(0f, 0f, 0f);
phi_7640_ = 0f;
if _e1498 {
let _e1501 = q_2;
param_98 = _e1501;
param_99 = _e1471;
param_100 = (_e1284 && !(_e1440));
let _e1502 = paShip_f((&param_98), (&param_99), (&param_100));
sh = _e1502;
let _e1504 = sh[0u];
let _e1505 = (_e1504 * _e1469);
let _e1507 = low;
let _e1510 = q_2[1u];
let _e1517 = sh[2u];
let _e1520 = (mix((_e675 * 0.18f), (_e1507 * 0.06f), vec3<f32>(0.3f, 0.3f, 0.3f)) * ((1f + (0.5f * clamp((_e1510 * 3f), 0f, 1f))) + (select(1.3f, 0f, _e1440) * _e1517)));
let _e1527 = q_2[1u];
phi_7642_ = _e1505;
phi_7615_ = _e1520;
if (max(_e1342, 0f) > 0f) {
let _e1541 = paCloth;
let _e1542 = (_e1541 * _e1469);
let _e1543 = low;
let _e1548 = given.uPhrase;
let _e1553 = paCloth;
let _e1557 = paBright;
param_101 = _e1333;
let _e1561 = paEcho_f((&param_101));
let _e1565 = sh[0u];
phi_7642_ = max(_e1505, (clamp((_e1542 * 1.3f), 0f, 1f) * _e1469));
phi_7615_ = mix(_e1520, (((mix(((_e1543 * 0.8f) + vec3<f32>(0.02f, 0.02f, 0.02f)), (_e1362 + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((0.45f + (0.3f * _e1548)))) * (0.5f + (0.9f * _e1553))) * (0.9f + (1.1f * _e1557))) * (1f + _e1561)), vec3((clamp(_e1542, 0f, 1f) * (1f - (0.85f * _e1565)))));
}
let _e1576 = phi_7642_;
let _e1578 = phi_7615_;
let _e1582 = sh[1u];
let _e1585 = given.uKeys;
let _e1589 = given.uMic;
phi_7643_ = (mix(_e1578, _e1207, vec3(clamp(((1f - exp((_e1334 * (1.2f + (1.9f * _e654))))) + ((((0.5f * _e654) * exp(((-(_e1527) * _e1323) * 22f))) * (_e779 + 0.15f)) * select(1f, 0.5f, _e1440))), 0f, 1f))) + (((vec3<f32>(1f, 0.5f, 0.18f) * _e1582) * ((0.05f + (1.1f * _e1585)) + (0.3f * _e1589))) * _e1339));
phi_7640_ = _e1576;
}
let _e1596 = phi_7643_;
let _e1598 = phi_7640_;
let _e1605 = local_11;
local_16 = (((_e1216 + (((((mix(vec3<f32>(1f, 0.5f, 0.18f), (_e1362 * 1.4f), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1220) * _e1367) * (0.62f + (0.5f * _e1386))) * _e1339) * 1.6f)) + (((mix(_e1214, _e1423, vec3((0.3f * _e1425))) * _e1220) * _e1432) * (((max((_e1396 * _e1411), (1.5f * _e1413)) * _e1312) * exp((_e1334 * 1.2f))) * 1.8f))) + (_e1596 * (_e1220 * _e1598)));
local_17 = (_e1605 + 1i);
local_18 = (_e1220 * (1f - _e1598));
continue;
} else {
break;
}
continuing {
let _e1674 = local_16;
phi_7588_ = _e1674;
let _e1677 = local_17;
phi_7553_ = _e1677;
let _e1680 = local_18;
phi_7551_ = _e1680;
phi_7550_ = (_e1222 + 1i);
}
}
let _e1608 = (*p_6);
let _e1609 = paW;
let _e1612 = (_e1608 - vec2<f32>((-0.8f * _e1609), -0.06f));
g = _e1612;
let _e1613 = length(_e1612);
let _e1615 = g[1u];
let _e1617 = g[0u];
let _e1622 = given.uLoop;
let _e1626 = (((_e1615 / max(_e1617, 0.01f)) - 0.05f) - (0.16f * sin((6.2831855f * _e1622))));
let _e1633 = g[0u];
let _e1641 = local_12;
let _e1644 = local_13;
let _e1647 = given.uLevel;
return ((_e1644 + (_e1207 * _e1641)) + (_e1214 * (((((exp((((-(_e1626) * _e1626) * 454.54547f) - (_e1613 * 1.5f))) * smoothstep(0f, 0.05f, _e1633)) * (0.5f + _e779)) * (0.4f + _e654)) * (0.05f + (0.1f * _e1647))) + (0.3f * exp((_e1613 * -142.85713f))))));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e585 = (*k);
(*k) = clamp(_e585, 0f, 4f);
let _e587 = (*k);
let _e589 = i32(floor(_e587));
let _e592 = given.uKind[_e589];
let _e597 = given.uKind[min((_e589 + 1i), 4i)];
let _e598 = (*k);
return mix(_e592, _e597, vec3(fract(_e598)));
}
fn paArm_f(q_3: ptr<function, vec2<f32>>, a_2: ptr<function, f32>, b_2: ptr<function, f32>, w: ptr<function, f32>, px_2: ptr<function, f32>) -> f32 {
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
let _e596 = (*q_3)[0u];
let _e597 = (*a_2);
let _e598 = (*b_2);
let _e603 = (*b_2);
let _e604 = (*a_2);
let _e609 = (*q_3)[1u];
let _e611 = (*w);
param_102 = max((abs((_e596 - (0.5f * (_e597 + _e598)))) - (0.5f * (_e603 - _e604))), (abs(_e609) - _e611));
let _e614 = (*px_2);
param_103 = _e614;
let _e615 = paCov_f((&param_102), (&param_103));
let _e616 = (*q_3)[0u];
let _e617 = (*q_3)[1u];
let _e622 = (*px_2);
let _e628 = (*q_3)[1u];
let _e630 = (*w);
param_104 = (abs(((abs(_e628) - _e630) + 0.012f)) - 0.012f);
let _e635 = (*px_2);
param_105 = _e635;
let _e636 = paCov_f((&param_104), (&param_105));
let _e637 = (*q_3)[0u];
let _e638 = (*a_2);
let _e642 = (*q_3)[0u];
let _e643 = (*b_2);
param_106 = (min(abs(((_e637 - _e638) - 0.015f)), abs(((_e642 - _e643) + 0.015f))) - 0.018f);
let _e649 = (*px_2);
param_107 = _e649;
let _e650 = paCov_f((&param_106), (&param_107));
let _e652 = (*px_2);
return (_e615 * max(max(smoothstep(0f, (19f * _e622), (0.33f - abs((fract(((_e616 + (_e617 * 0.45f)) * 19f)) - 0.5f)))), _e636), max(_e650, smoothstep(0.008f, 0.013f, _e652))));
}
fn paTurn_f(q_4: ptr<function, vec2<f32>>, a_3: ptr<function, f32>) -> vec2<f32> {
let _e586 = (*a_3);
let _e587 = cos(_e586);
let _e588 = (*a_3);
let _e589 = sin(_e588);
let _e591 = (*q_4)[0u];
let _e594 = (*q_4)[1u];
let _e597 = (*q_4)[1u];
let _e599 = (*q_4)[0u];
return vec2<f32>(((_e587 * _e591) + (_e589 * _e594)), ((_e587 * _e597) - (_e589 * _e599)));
}
fn paStation_f(q_5: ptr<function, vec2<f32>>, pose: ptr<function, vec3<f32>>, px_3: ptr<function, f32>, fine_1: ptr<function, bool>) -> vec4<f32> {
var b_3: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var m_2: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var v_1: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var phi_7369_: f32;
var phi_7368_: i32;
var phi_7391_: f32;
var phi_7393_: f32;
var phi_7398_: f32;
var local_20: f32;
var phi_7388_: f32;
var phi_1162_: bool;
var phi_7375_: f32;
var phi_7385_: f32;
var phi_7381_: f32;
var phi_7376_: f32;
var phi_7370_: f32;
var local_21: f32;
let _e636 = (*px_3);
let _e637 = (0.75f * _e636);
let _e638 = (*q_5);
let _e639 = (*q_5);
phi_7388_ = 0f;
if (dot(_e638, _e639) < 2f) {
let _e644 = given.uOwn[6i];
let _e650 = max(((1f - max(-(_e644), 0f)) - max(_e644, 0f)), 0.02f);
let _e651 = (*q_5);
(*q_5) = (_e651 / vec2(_e650));
let _e654 = (*px_3);
(*px_3) = (_e654 / _e650);
let _e656 = (*q_5);
param_108 = _e656;
let _e658 = (*pose)[0u];
param_109 = _e658;
let _e659 = paTurn_f((&param_108), (&param_109));
b_3 = _e659;
param_110 = _e659;
param_111 = -0.8f;
param_112 = 0.8f;
param_113 = (0.052f + _e637);
let _e661 = (*px_3);
param_114 = _e661;
let _e662 = paArm_f((&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
phi_7369_ = _e662;
phi_7368_ = 0i;
loop {
let _e664 = phi_7369_;
let _e666 = phi_7368_;
local_20 = _e664;
if (_e666 < 2i) {
let _e668 = (_e666 == 0i);
if _e668 {
let _e670 = b_3[0u];
phi_7391_ = -(_e670);
} else {
let _e673 = b_3[0u];
phi_7391_ = _e673;
}
let _e675 = phi_7391_;
let _e678 = b_3[1u];
if _e668 {
let _e681 = (*pose)[1u];
phi_7393_ = _e681;
} else {
let _e683 = (*pose)[2u];
phi_7393_ = _e683;
}
let _e685 = phi_7393_;
param_115 = vec2<f32>((_e675 - 0.8f), _e678);
param_116 = _e685;
let _e686 = paTurn_f((&param_115), (&param_116));
param_117 = _e686;
param_118 = -0.02f;
param_119 = 0.6f;
param_120 = (0.046f + _e637);
let _e688 = (*px_3);
param_121 = _e688;
let _e689 = paArm_f((&param_117), (&param_118), (&param_119), (&param_120), (&param_121));
let _e690 = max(_e664, _e689);
let _e691 = (*fine_1);
phi_7398_ = _e690;
if _e691 {
param_122 = _e686;
param_123 = vec2<f32>(0f, 0f);
param_124 = vec2<f32>(-0.24f, 0f);
let _e692 = paSeg_f((&param_122), (&param_123), (&param_124));
param_125 = (_e692 - 0.007f);
let _e694 = (*px_3);
param_126 = _e694;
let _e695 = paCov_f((&param_125), (&param_126));
param_127 = (length((_e686 + vec2<f32>(0.24f, 0f))) - 0.028f);
let _e699 = (*px_3);
param_128 = _e699;
let _e700 = paCov_f((&param_127), (&param_128));
phi_7398_ = max(_e690, max(_e695, _e700));
}
let _e704 = phi_7398_;
local_21 = _e704;
continue;
} else {
break;
}
continuing {
let _e914 = local_21;
phi_7369_ = _e914;
phi_7368_ = (_e666 + 1i);
}
}
let _e706 = (*q_5);
param_129 = ((length(_e706) - 0.05f) - _e637);
let _e710 = (*px_3);
param_130 = _e710;
let _e711 = paCov_f((&param_129), (&param_130));
let _e713 = local_20;
let _e717 = (*q_5);
(*q_5) = (_e717 * _e650);
let _e719 = (*px_3);
(*px_3) = (_e719 * _e650);
phi_7388_ = (max(_e713, _e711) * step(0.03f, _e650));
}
let _e722 = phi_7388_;
let _e724 = (*q_5)[1u];
let _e725 = (_e724 < 0.1f);
phi_1162_ = _e725;
if _e725 {
let _e727 = (*q_5)[0u];
phi_1162_ = (abs(_e727) < 0.5f);
}
let _e731 = phi_1162_;
phi_7381_ = 0f;
phi_7376_ = 0f;
phi_7370_ = 0f;
if _e731 {
let _e732 = (*q_5)[1u];
let _e734 = (0.052f - (0.028f * _e732));
let _e735 = (*q_5)[1u];
let _e736 = (*q_5)[1u];
let _e738 = max(_e735, (-1.02f - _e736));
let _e739 = (*fine_1);
if _e739 {
let _e741 = (*q_5)[0u];
let _e746 = (*q_5)[1u];
let _e753 = (*q_5)[0u];
let _e758 = (*q_5)[0u];
let _e760 = (*q_5)[1u];
let _e761 = vec2<f32>(abs(_e758), _e760);
m_2 = _e761;
param_131 = _e761;
param_132 = vec2<f32>(0.03f, -0.02f);
param_133 = vec2<f32>(0.16f, -1f);
let _e763 = paSeg_f((&param_131), (&param_132), (&param_133));
let _e764 = m_2;
param_134 = _e764;
param_135 = vec2<f32>(0.04f, -0.42f);
param_136 = vec2<f32>(0.4f, -1f);
let _e765 = paSeg_f((&param_134), (&param_135), (&param_136));
let _e770 = m_2[0u];
let _e772 = (*q_5)[1u];
let _e776 = (*q_5)[0u];
let _e783 = (*q_5)[1u];
let _e791 = (*q_5);
let _e792 = (_e791 - vec2<f32>(0.27f, -1.02f));
m_2 = _e792;
let _e793 = m_2[0u];
let _e795 = m_2[1u];
let _e800 = m_2[1u];
let _e803 = m_2[1u];
let _e806 = m_2[1u];
param_137 = _e792;
param_138 = vec2<f32>(0f, 0.18f);
param_139 = vec2<f32>(0.07f, 0.228f);
let _e814 = paSeg_f((&param_137), (&param_138), (&param_139));
let _e817 = m_2;
param_140 = _e817;
param_141 = vec2<f32>(0.026f, 0.243f);
param_142 = vec2<f32>(0.15f, 0.262f);
let _e818 = paSeg_f((&param_140), (&param_141), (&param_142));
param_143 = min(min(min(min(min(min(max(min((abs((abs(_e741) - _e734)) - 0.015f), max(((abs((fract((_e746 * 12f)) - 0.5f)) * 0.083333336f) - 0.009f), (abs(_e753) - _e734))), _e738), (min(_e763, _e765) - 0.0035f)), max((_e770 - 0.42f), min((abs((_e772 + 0.86f)) - 0.006f), max(((abs((fract((_e776 * 9f)) - 0.5f)) * 0.11111111f) - 0.006f), (abs((_e783 + 0.94f)) - 0.08f))))), max(max(((abs((_e793 + (0.02f * _e795))) - 0.042f) + (0.1f * _e800)), (_e803 - 0.215f)), -(_e806))), (length((_e791 - vec2<f32>(0.278f, -0.77199996f))) - 0.026f)), (_e814 - 0.01f)), (_e818 - 0.0065f));
let _e821 = (*px_3);
param_144 = _e821;
let _e822 = paCov_f((&param_143), (&param_144));
phi_7375_ = _e822;
} else {
let _e824 = (*q_5)[0u];
param_145 = max(((abs(_e824) - (_e734 * 0.8f)) - _e637), _e738);
let _e830 = (*px_3);
param_146 = _e830;
let _e831 = paCov_f((&param_145), (&param_146));
phi_7375_ = _e831;
}
let _e833 = phi_7375_;
let _e834 = (*fine_1);
let _e836 = (*q_5)[1u];
let _e839 = (select(0.29f, 0.36f, _e834) - (0.03f * (_e836 + 1f)));
let _e841 = (*q_5)[0u];
let _e844 = (*q_5)[0u];
let _e848 = (*q_5)[1u];
let _e854 = (*q_5)[1u];
let _e856 = (*q_5)[1u];
param_147 = max(min((abs(_e841) - _e839), max(((abs(_e844) - _e839) - 0.07f), (abs((_e848 + 1.06f)) - 0.045f))), max((_e854 + 1.015f), (-3.2f - _e856)));
let _e860 = (*px_3);
param_148 = _e860;
let _e861 = paCov_f((&param_147), (&param_148));
let _e862 = (*q_5)[0u];
let _e864 = (*q_5)[1u];
v_1 = vec2<f32>((_e862 + 0.06f), (_e864 + 1.5f));
let _e868 = v_1[0u];
let _e873 = v_1[1u];
param_149 = max(((abs(_e868) - 0.055f) - _e637), ((abs(_e873) - 0.1f) - _e637));
let _e878 = (*px_3);
param_150 = _e878;
let _e879 = paCov_f((&param_149), (&param_150));
let _e880 = (*fine_1);
phi_7385_ = _e879;
if _e880 {
let _e881 = v_1[1u];
param_151 = ((abs((fract((_e881 * 15f)) - 0.5f)) * 0.06666667f) - 0.006f);
let _e888 = (*px_3);
param_152 = _e888;
let _e889 = paCov_f((&param_151), (&param_152));
phi_7385_ = (_e879 * (1f - (0.8f * _e889)));
}
let _e894 = phi_7385_;
phi_7381_ = _e894;
phi_7376_ = _e861;
phi_7370_ = _e833;
}
let _e896 = phi_7381_;
let _e898 = phi_7376_;
let _e900 = phi_7370_;
let _e903 = given.uOwn[6i];
let _e906 = (*q_5)[1u];
return vec4<f32>((_e900 * (1f - (max(-(_e903), 0f) * step(-0.72f, _e906)))), _e898, _e896, _e722);
}
fn paShape_f(k_1: ptr<function, f32>) -> vec3<f32> {
var h_1: vec3<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
let _e589 = (*k_1);
(*k_1) = (_e589 - (floor((_e589 / 61f)) * 61f));
let _e594 = (*k_1);
param_153 = (_e594 + 3f);
let _e596 = paH1_f((&param_153));
let _e597 = (*k_1);
param_154 = (_e597 + 91f);
let _e599 = paH1_f((&param_154));
let _e600 = (*k_1);
param_155 = (_e600 + 157f);
let _e602 = paH1_f((&param_155));
let _e606 = (floor((vec3<f32>(_e596, _e599, _e602) * 8f)) - vec3<f32>(3.5f, 3.5f, 3.5f));
h_1 = _e606;
let _e608 = h_1[0u];
let _e610 = h_1[0u];
let _e615 = _e606.yz;
let _e620 = (sign(_e615) * (vec2<f32>(0.48f, 0.48f) + (abs(_e615) * 0.55f)));
return vec3<f32>((sign(_e608) * select(0.3f, 0.9f, (abs(_e610) > 2f))), _e620.x, _e620.y);
}
fn paPose_f(t_1: ptr<function, f32>) -> vec3<f32> {
var param_156: f32;
var param_157: f32;
let _e587 = (*t_1);
let _e589 = floor((_e587 * 0.11111111f));
let _e590 = (*t_1);
param_156 = (_e589 - 1f);
let _e594 = paShape_f((&param_156));
param_157 = _e589;
let _e595 = paShape_f((&param_157));
return mix(_e594, _e595, vec3(smoothstep(0f, 0.24f, ((_e590 * 0.11111111f) - _e589))));
}
fn paBase_f(near: ptr<function, f32>) -> f32 {
let _e585 = (*near);
let _e587 = (*near);
return (0.068f - ((0.468f * _e585) * (0.72f + (0.28f * _e587))));
}
fn paAbs_f(x_2: ptr<function, f32>) -> f32 {
let _e585 = (*x_2);
let _e586 = (*x_2);
return sqrt(((_e585 * _e586) + 0.012f));
}
fn paRidge_f(x_3: ptr<function, f32>, fi: ptr<function, f32>) -> f32 {
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var phi_7364_: f32;
var phi_7365_: f32;
var phi_7366_: i32;
let _e592 = (*fi);
let _e593 = (_e592 * 0.16666667f);
let _e594 = (*x_3);
let _e597 = (*fi);
let _e599 = ((_e594 * mix(2.7f, 0.95f, _e593)) + (_e597 * 13.7f));
param_158 = _e599;
let _e600 = paN_f((&param_158));
param_159 = ((_e599 * 2.3f) + 3f);
let _e603 = paN_f((&param_159));
let _e606 = ((_e600 + (0.36f * _e603)) - 0.68f);
let _e609 = given.uOwn[7i];
let _e610 = max(_e609, 0f);
phi_7364_ = _e606;
if (_e610 > 0f) {
phi_7364_ = mix(_e606, ((((0.95f * smoothstep(0.02f, 0.1f, _e606)) + (0.5f * smoothstep(-0.34f, -0.3f, _e606))) - 0.75f) + (0.12f * _e606)), _e610);
}
let _e622 = phi_7364_;
let _e624 = max(-(_e609), 0f);
let _e626 = (_e622 - (0.4f * _e624));
let _e627 = paSharp;
phi_7365_ = _e626;
if (_e627 > 0f) {
param_160 = ((2.2f * _e600) - 1.1f);
let _e631 = paAbs_f((&param_160));
param_161 = ((2f * _e603) - 1f);
let _e635 = paAbs_f((&param_161));
let _e640 = paSharp;
phi_7365_ = mix(_e626, (((1.1f - _e631) + (0.45f * (1f - _e635))) - 0.7f), _e640);
}
let _e643 = phi_7365_;
let _e645 = paFlat;
let _e649 = paSharp;
let _e657 = (*x_3);
let _e658 = (*fi);
if (_e658 < 0.5f) {
phi_7366_ = 0i;
} else {
let _e660 = (*fi);
phi_7366_ = (i32(_e660) + 1i);
}
let _e664 = phi_7366_;
let _e667 = table_1[_e664][0u];
let _e668 = paW;
let _e672 = ((_e657 - (_e667 * _e668)) / mix(0.1f, 0.34f, _e593));
param_162 = _e593;
let _e673 = paBase_f((&param_162));
let _e683 = paFlat;
return ((_e673 + (_e643 * ((mix(0.052f, 0.14f, _e593) * (1f - (0.85f * _e645))) * (1f + ((0.8f * _e649) * (1f - (_e592 * 0.10000001f))))))) + (((mix(0.018f, 0.1f, _e593) * (1f + (0.5f * _e624))) * exp((-(_e672) * _e672))) * (1f - (0.4f * _e683))));
}
fn paPost_f(n_2: ptr<function, i32>, p_7: ptr<function, vec2<f32>>, seen: ptr<function, f32>, c_6: ptr<function, vec3<f32>>) {
var at_2: vec4<f32>;
var q_6: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var pose_1: vec3<f32>;
var param_166: f32;
var st: vec4<f32>;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: bool;
var j: vec2<f32>;
var param_171: vec2<f32>;
var v_2: vec2<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var f_1: vec2<f32>;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var phi_7421_: f32;
var phi_7422_: f32;
var phi_7423_: f32;
var phi_2705_: bool;
var phi_2706_: bool;
var phi_2707_: bool;
var phi_7425_: f32;
var phi_7431_: vec3<f32>;
var phi_7432_: f32;
var phi_7439_: f32;
var phi_7438_: i32;
var phi_7440_: f32;
var phi_3467_: bool;
var phi_7441_: f32;
var phi_7442_: f32;
var phi_7443_: f32;
var local_22: f32;
var local_23: f32;
let _e627 = (*n_2);
let _e629 = table_1[_e627];
at_2 = _e629;
let _e630 = (*n_2);
let _e631 = (_e630 == 7i);
let _e633 = (*p_7)[0u];
let _e635 = at_2[0u];
let _e636 = paW;
let _e640 = (*p_7)[1u];
let _e644 = given.uOwn[4i];
q_6 = vec2<f32>((_e633 - (_e635 * _e636)), ((_e640 - 0.175f) - (0.02f * _e644)));
let _e649 = at_2[1u];
let _e652 = at_2[3u];
param_163 = _e652;
let _e653 = paEcho_f((&param_163));
let _e655 = at_2[2u];
if _e631 {
let _e658 = paFit_f();
phi_7423_ = (_e655 * (exp2((0.75f * _e644)) * _e658));
} else {
let _e661 = (*n_2);
let _e663 = (*n_2);
let _e666 = (*n_2);
if (((_e661 == 1i) || (_e663 == 3i)) || (_e666 == 6i)) {
let _e671 = given.uOwn[5i];
phi_7422_ = smoothstep(0f, 0.9f, _e671);
} else {
let _e673 = (*n_2);
if (_e673 == 5i) {
phi_7421_ = 1f;
} else {
let _e677 = given.uOwn[5i];
phi_7421_ = smoothstep(-1f, -0.2f, _e677);
}
let _e680 = phi_7421_;
phi_7422_ = _e680;
}
let _e682 = phi_7422_;
phi_7423_ = max(0.0005f, (_e655 * _e682));
}
let _e686 = phi_7423_;
if !(_e631) {
let _e688 = (*p_7)[1u];
let _e689 = at_2[0u];
let _e690 = paW;
param_164 = (_e689 * _e690);
param_165 = _e649;
let _e692 = paRidge_f((&param_164), (&param_165));
q_6[1u] = ((_e688 - _e692) - (1.75f * _e686));
}
let _e697 = q_6;
let _e699 = (_e697 / vec2(_e686));
q_6 = _e699;
let _e700 = (*c_6);
let _e703 = given.uKind[4i];
let _e714 = given.uEnergy;
(*c_6) = mix(_e700, mix(vec3<f32>(1f, 0.8f, 0.5f), _e703, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((((_e653 * select(0.75f, 0.5f, _e631)) * exp((-(dot(_e699, _e699)) * select(0.6f, 2.2f, _e631)))) * mix(0.6f, 1f, _e714))));
let _e719 = (*seen);
let _e721 = (_e719 < (_e649 - 0.5f));
phi_2707_ = _e721;
if _e721 {
let _e722 = q_6;
let _e724 = (dot(_e722, _e722) < 2f);
phi_2706_ = _e724;
if !(_e724) {
let _e727 = q_6[1u];
let _e728 = (_e727 < 0f);
phi_2705_ = _e728;
if _e728 {
let _e730 = q_6[0u];
phi_2705_ = (abs(_e730) < 0.5f);
}
let _e734 = phi_2705_;
phi_2706_ = _e734;
}
let _e736 = phi_2706_;
phi_2707_ = _e736;
}
let _e738 = phi_2707_;
if _e738 {
if _e631 {
let _e740 = given.uPhrase;
let _e744 = given.uLevel;
phi_7425_ = clamp(((0.12f + (1.1f * _e740)) + (0.5f * _e744)), 0f, 1f);
} else {
let _e749 = given.uLevel;
phi_7425_ = clamp((0.25f + (1.7f * _e749)), 0f, 1f);
}
let _e754 = phi_7425_;
let _e756 = given.uTime;
let _e757 = (_e756 + 400f);
let _e758 = at_2[3u];
param_166 = (_e757 - (2.6f * _e758));
let _e761 = paPose_f((&param_166));
let _e763 = mix(vec3<f32>(0.5f, 2.15f, -2.3f), _e761, vec3(_e754));
pose_1 = _e763;
let _e765 = given.uCue;
let _e770 = (_e763.yz + ((vec2<f32>(-1f, 1f) * _e765) * (1f - _e765)));
pose_1[1u] = _e770.x;
pose_1[2u] = _e770.y;
if _e631 {
let _e777 = given.uBands[2i];
let _e780 = given.uBands[6i];
let _e785 = given.uBands[4i];
let _e788 = given.uHits;
let _e794 = given.uBands[9i];
let _e798 = pose_1;
pose_1 = (_e798 + vec3<f32>((0.16f * (_e777 - _e780)), (0.3f * _e785), (((0.9f * _e788) * (1f - _e788)) - (0.3f * _e794))));
}
let _e800 = paPx;
let _e803 = q_6;
param_167 = _e803;
let _e804 = pose_1;
param_168 = _e804;
param_169 = ((0.8f * _e800) / _e686);
param_170 = _e631;
let _e805 = paStation_f((&param_167), (&param_168), (&param_169), (&param_170));
st = _e805;
let _e810 = given.uOwn[2i];
let _e813 = (clamp((1f - (_e649 * 0.16666667f)), 0f, 1f) * (0.82f + (0.12f * _e810)));
phi_7431_ = vec3<f32>(0.36f, 0.34f, 0.39f);
if _e631 {
let _e815 = q_6[0u];
let _e818 = q_6[1u];
let _e820 = floor((_e818 * 9f));
let _e827 = q_6[1u];
let _e829 = vec2<f32>(((_e815 * 5f) + (0.5f * (_e820 - (floor((_e820 / 2f)) * 2f)))), (_e827 * 9f));
j = abs((fract(_e829) - vec2<f32>(0.5f, 0.5f)));
param_171 = (floor(_e829) + vec2<f32>(0.5f, 0.5f));
let _e835 = hash21_f((&param_171));
let _e839 = j[0u];
let _e842 = j[1u];
phi_7431_ = (vec3<f32>(0.36f, 0.34f, 0.39f) * ((0.84f + (0.26f * _e835)) * (1f - (0.22f * smoothstep(0.44f, 0.5f, max((_e839 - 0.01f), _e842))))));
}
let _e850 = phi_7431_;
let _e852 = q_6[0u];
let _e855 = paDark;
let _e859 = paDark;
let _e865 = given.uKind[3i];
let _e868 = given.uPhrase;
if _e631 {
let _e876 = q_6[0u];
phi_7432_ = smoothstep(-0.2f, 0.5f, _e876);
} else {
phi_7432_ = 1f;
}
let _e879 = phi_7432_;
let _e883 = paDark;
let _e889 = st[2u];
let _e891 = st[1u];
let _e894 = given.uKeys;
let _e898 = given.uMic;
let _e906 = st[0u];
let _e910 = st[3u];
let _e913 = paHaze;
let _e920 = (*c_6);
let _e921 = st[0u];
let _e922 = st[1u];
let _e924 = st[3u];
(*c_6) = mix(_e920, mix(mix(mix(mix(((_e850 + ((vec3<f32>(0.36f, 0.3096f, 0.2376f) * smoothstep(0.2f, 0.37f, _e852)) * (1f - _e855))) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.58f, 0.54f, 0.38f) * _e859))), vec3<f32>(1f, 0.82f, 0.46f), vec3(((_e889 * _e891) * clamp(((0.6f + (0.4f * _e894)) + (0.3f * _e898)), 0f, 1f)))), vec3<f32>(0.085f, 0.08f, 0.1f), vec3(_e906)), mix(mix(mix(vec3<f32>(0.085f, 0.08f, 0.1f), (_e865 * 0.6f), vec3(((0.35f * _e868) * select(0.4f, 1f, _e631)))), mix(vec3<f32>(0.95f, 0.45f, 0.2f), _e703, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(((_e653 * 0.9f) * _e879))), vec3<f32>(1f, 0.76f, 0.42f), vec3((_e883 * select(0.6f, 0f, _e631)))), vec3(_e910)), (_e913 * 0.92f), vec3((_e813 * (1f - (0.8f * _e653))))), vec3(max(max(_e921, _e922), _e924)));
let _e930 = given.uOwn[6i];
let _e932 = max(-(_e930), 0f);
if (_e932 > 0f) {
let _e934 = q_6;
v_2 = (_e934 + vec2<f32>(0f, 0.62f));
let _e937 = v_2[1u];
let _e939 = (0.13f + (0.25f * _e937));
let _e941 = v_2[0u];
let _e944 = v_2[1u];
let _e949 = v_2[0u];
let _e954 = v_2[0u];
let _e961 = v_2[1u];
let _e965 = v_2[1u];
let _e972 = v_2[0u];
let _e975 = v_2[1u];
let _e986 = at_2[3u];
let _e992 = (clamp(((0.45f + (0.5f * _e754)) + _e653), 0f, 1f) * (0.8f + (0.2f * sin(((_e756 * 0.8f) + (_e986 * 2f))))));
let _e993 = v_2[1u];
let _e994 = (_e993 - 0.12f);
let _e995 = v_2[0u];
let _e997 = at_2[3u];
let _e999 = v_2[1u];
param_172 = vec2<f32>(((_e995 * 7f) + _e997), ((_e999 * 4f) - (_e756 * 2.2f)));
let _e1004 = noise_f((&param_172));
let _e1006 = v_2[0u];
let _e1026 = (abs(((_e1006 + ((0.25f * (_e1004 - 0.5f)) * clamp((_e994 * 2f), 0f, 1f))) - (0.12f * _e994))) - ((0.27f * sqrt(clamp(((_e994 * 3.3333333f) + 0.2f), 0f, 1f))) * clamp((1f - (_e994 / (0.35f + (0.75f * _e992)))), 0f, 1f)));
let _e1027 = (_e993 + 0.18f);
let _e1028 = paPx;
if (_e1027 > 0f) {
let _e1032 = v_2[0u];
let _e1040 = at_2[3u];
param_173 = vec2<f32>(((_e1027 * 1.6f) - (_e756 * 0.5f)), (_e1040 + 4f));
let _e1043 = noise_f((&param_173));
param_174 = 1f;
param_175 = 0.2f;
param_176 = (abs(((_e1032 - ((0.1f * _e1027) * _e1027)) - ((0.3f * _e1027) * (_e1043 - 0.5f)))) / (0.1f + (0.26f * _e1027)));
let _e1051 = paDn_f((&param_174), (&param_175), (&param_176));
param_177 = select(2.4f, 3.2f, _e631);
param_178 = 0.3f;
param_179 = _e1027;
let _e1053 = paDn_f((&param_177), (&param_178), (&param_179));
let _e1057 = (*c_6);
let _e1058 = paDim;
let _e1066 = paHaze;
let _e1072 = v_2[0u];
param_180 = vec2<f32>((_e1072 * 6f), ((_e1027 * 5f) - (_e756 * 0.9f)));
let _e1078 = noise_f((&param_180));
let _e1082 = at_2[1u];
(*c_6) = mix(_e1057, mix(((vec3<f32>(0.36f, 0.34f, 0.38f) * mix(vec3<f32>(1f, 1f, 1f), _e1058, vec3<f32>(0.7f, 0.7f, 0.7f))) + (vec3<f32>(0.3f, 0.13f, 0.03f) * exp(((-0.18f - _e993) * 1.2f)))), _e1066, vec3((0.25f + (0.6f * _e813)))), vec3((((_e932 * ((_e1051 * _e1053) * smoothstep(0.3f, 0.7f, _e1027))) * (0.35f + (0.4f * _e1078))) * step(_e1082, select(5.5f, 9f, _e631)))));
}
let _e1088 = (*c_6);
let _e1089 = paHaze;
param_181 = min(max(max((abs(_e941) - _e939), (abs((_e944 - 0.17f)) - 0.17f)), min(min((abs((abs(_e949) - _e939)) - 0.025f), (abs((abs(_e954) - (0.4f * _e939))) - 0.012f)), min((abs((_e961 - 0.02f)) - 0.02f), (abs((_e965 - 0.31f)) - 0.025f)))), max((abs(_e972) - 0.03f), (abs((_e975 + 0.2f)) - 0.22f)));
param_182 = ((0.8f * _e1028) / _e686);
let _e1092 = paCov_f((&param_181), (&param_182));
(*c_6) = mix(_e1088, mix(vec3<f32>(0.085f, 0.08f, 0.1f), _e1089, vec3(_e813)), vec3((_e1092 * _e932)));
let _e1098 = (_e934 + vec2<f32>(0f, 0.32f));
let _e1099 = dot(_e1098, _e1098);
let _e1104 = paDark;
let _e1108 = (*c_6);
(*c_6) = (_e1108 + (((vec3<f32>(0.9f, 0.42f, 0.12f) * (_e932 * _e992)) * exp((_e1099 * -2.2f))) * (0.35f + (0.5f * _e1104))));
let _e1110 = (*c_6);
param_183 = 0.03f;
param_184 = -0.05f;
param_185 = _e1026;
let _e1115 = paDn_f((&param_183), (&param_184), (&param_185));
(*c_6) = mix(_e1110, mix(vec3<f32>(0.95f, 0.36f, 0.1f), vec3<f32>(1f, 0.88f, 0.55f), vec3((1f - smoothstep(-0.16f, 0f, _e1026)))), vec3((((_e932 * _e1115) * step(-0.02f, _e994)) * clamp((_e992 * 1.4f), 0f, 1f))));
}
let _e1124 = max(_e930, 0f);
if (_e1124 > 0f) {
let _e1126 = paPx;
let _e1128 = ((0.8f * _e1126) / _e686);
let _e1130 = q_6[1u];
let _e1133 = floor(((-0.02f - _e1130) * 5.263158f));
let _e1134 = at_2[3u];
let _e1138 = floor(((_e757 - (2.6f * _e1134)) * 0.11111111f));
let _e1139 = q_6[0u];
let _e1141 = (_e756 * 1.6f);
let _e1143 = at_2[3u];
let _e1147 = q_6[1u];
let _e1151 = q_6[1u];
let _e1157 = q_6[0u];
phi_7439_ = max(min(min((abs((_e1147 + 0.02f)) - 0.012f), (abs((_e1151 + 0.03f)) - 0.02f)), 9f), (abs(_e1157) - 0.66f));
phi_7438_ = 0i;
loop {
let _e1162 = phi_7439_;
let _e1164 = phi_7438_;
local_22 = _e1162;
if (_e1164 < 2i) {
let _e1167 = select(1f, -1f, (_e1164 == 0i));
let _e1168 = q_6[1u];
let _e1174 = q_6[0u];
let _e1175 = (_e1174 - (_e1167 * mix(0.62f, 0.4f, clamp((_e1168 * -1.1627907f), 0f, 1f))));
let _e1178 = q_6[1u];
let _e1184 = q_6[1u];
let _e1193 = vec2<f32>(_e1175, (((_e1184 + ((sin((((_e1139 * 9f) - _e1141) + _e1143)) * 0.02f) * clamp((_e1175 * 5f), 0f, 1f))) + 0.02f) + (0.19f * (_e1133 + 0.5f))));
f_1 = _e1193;
let _e1203 = at_2[3u];
param_186 = (((((_e1138 - (floor((_e1138 / 61f)) * 61f)) * 3f) + (_e1133 * 7f)) + (_e1167 * 2f)) + _e1203);
let _e1205 = paH1_f((&param_186));
let _e1207 = f_1[0u];
let _e1212 = f_1[1u];
local_23 = min(_e1162, max((abs(_e1175) - 0.004f), (abs((_e1178 + 0.44f)) - 0.42f)));
if (_e1205 > 0.7f) {
let _e1216 = f_1[0u];
phi_7440_ = (0.28f * _e1216);
} else {
phi_7440_ = 0f;
}
let _e1219 = phi_7440_;
let _e1224 = ((_e1133 < 0f) || (_e1133 > 3f));
phi_3467_ = _e1224;
if !(_e1224) {
phi_3467_ = (fract((_e1205 * 91f)) > (0.35f + (0.65f * _e754)));
}
let _e1232 = phi_3467_;
if _e1232 {
continue;
}
let _e1234 = fract((_e1205 * 37f));
if (_e1234 < 0.3f) {
let _e1236 = f_1[0u];
phi_7443_ = step(0.17f, _e1236);
} else {
if (_e1234 < 0.6f) {
let _e1239 = f_1[1u];
phi_7442_ = step(0.028f, abs(_e1239));
} else {
if (_e1234 < 0.8f) {
phi_7441_ = step(0.045f, length((_e1193 - vec2<f32>(0.16f, 0f))));
} else {
phi_7441_ = 1f;
}
let _e1247 = phi_7441_;
phi_7442_ = _e1247;
}
let _e1249 = phi_7442_;
phi_7443_ = _e1249;
}
let _e1251 = phi_7443_;
param_187 = (_e1205 * 4f);
let _e1253 = kindColour_f((&param_187));
let _e1260 = paDim;
let _e1263 = q_6[0u];
let _e1270 = (*c_6);
let _e1271 = paHaze;
param_188 = max((abs((_e1207 - 0.17f)) - 0.17f), ((abs(_e1212) - 0.085f) + _e1219));
param_189 = _e1128;
let _e1276 = paCov_f((&param_188), (&param_189));
(*c_6) = mix(_e1270, mix(((mix(vec3<f32>(0.95f, 0.92f, 0.85f), mix(_e1253, _e703, vec3(_e653)), vec3((0.3f + (0.7f * _e1251)))) * mix(vec3<f32>(1f, 1f, 1f), _e1260, vec3<f32>(0.75f, 0.75f, 0.75f))) * (1f + (0.14f * sin(((_e1263 * 22f) - _e1141))))), _e1271, vec3((_e813 * (1f - _e653)))), vec3((_e1276 * _e1124)));
continue;
} else {
break;
}
continuing {
let _e1365 = local_23;
phi_7439_ = _e1365;
phi_7438_ = (_e1164 + 1i);
}
}
let _e1281 = q_6[0u];
let _e1283 = q_6[1u];
let _e1285 = q_6[0u];
let _e1289 = at_2[3u];
let _e1293 = q_6[0u];
let _e1302 = q_6[0u];
let _e1307 = q_6[0u];
let _e1310 = q_6[1u];
let _e1316 = local_22;
let _e1318 = (*c_6);
let _e1319 = paHaze;
param_190 = (min(_e1316, max((abs(_e1307) - 0.014f), (abs((_e1310 - 0.05f)) - 0.16f))) - 0.002f);
param_191 = _e1128;
let _e1323 = paCov_f((&param_190), (&param_191));
(*c_6) = mix(_e1318, mix(vec3<f32>(0.085f, 0.08f, 0.1f), _e1319, vec3(_e813)), vec3((_e1323 * _e1124)));
let _e1327 = (*c_6);
let _e1330 = paDim;
let _e1333 = paHaze;
param_192 = max((abs(((_e1283 - 0.12f) - ((0.05f * sin((((_e1285 * 6f) - (_e756 * 1.9f)) + _e1289))) * clamp((_e1293 * 2f), 0f, 1f)))) - (0.065f * (1f - (_e1281 * 0.9f)))), (abs((_e1302 - 0.5f)) - 0.5f));
param_193 = _e1128;
let _e1338 = paCov_f((&param_192), (&param_193));
(*c_6) = mix(_e1327, mix((mix(_e865, _e703, vec3(_e653)) * mix(vec3<f32>(1f, 1f, 1f), _e1330, vec3<f32>(0.75f, 0.75f, 0.75f))), _e1333, vec3((_e813 * (1f - _e653)))), vec3((_e1338 * _e1124)));
}
let _e1342 = q_6;
let _e1343 = (_e1342 + vec2<f32>(0.06f, 1.5f));
q_6 = _e1343;
let _e1345 = dot(_e1343, _e1343);
let _e1352 = (*c_6);
(*c_6) = (_e1352 + (((vec3<f32>(0.5f, 0.33f, 0.14f) * _e894) * exp((_e1345 * -9f))) * (1f - _e813)));
}
return;
}
fn paTide_f(near_1: ptr<function, f32>) -> f32 {
var param_194: f32;
let _e586 = (*near_1);
param_194 = _e586;
let _e587 = paBase_f((&param_194));
let _e591 = given.uOwn[7i];
return ((_e587 + 0.004f) - (0.6f * (1f - max(-(_e591), 0f))));
}
fn paLand_f(p_8: ptr<function, vec2<f32>>, h_2: ptr<function, f32>, fi_1: ptr<function, f32>) -> vec3<f32> {
var param_195: f32;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: vec2<f32>;
var e: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var pc: vec4<f32>;
var param_223: vec2<f32>;
var phi_7416_: vec3<f32>;
var phi_7410_: vec3<f32>;
var phi_7411_: vec3<f32>;
var phi_7412_: f32;
var phi_7418_: vec3<f32>;
var phi_7419_: vec3<f32>;
var phi_7420_: vec3<f32>;
let _e618 = (*fi_1);
let _e619 = (_e618 * 0.16666667f);
param_195 = _e619;
let _e620 = paBase_f((&param_195));
let _e621 = (*h_2);
let _e622 = paSharp;
let _e626 = (*p_8)[1u];
let _e627 = (mix(_e621, _e620, (0.7f * _e622)) - _e626);
let _e629 = mix(0.16f, 1f, (_e619 * _e619));
let _e630 = mix(0.35f, 1f, _e619);
let _e632 = (*p_8)[0u];
let _e635 = (*fi_1);
param_196 = vec2<f32>((((_e632 * 3f) / _e629) + (_e635 * 7f)), ((_e627 * 5f) / _e629));
let _e641 = noise_f((&param_196));
let _e642 = (*p_8)[0u];
let _e643 = paSharp;
let _e648 = (_e642 + ((_e643 * _e627) * ((2.2f * _e641) - 1f)));
param_197 = (_e648 + 0.02f);
let _e650 = (*fi_1);
param_198 = _e650;
let _e651 = paRidge_f((&param_197), (&param_198));
param_199 = _e648;
let _e652 = (*fi_1);
param_200 = _e652;
let _e653 = paRidge_f((&param_199), (&param_200));
let _e654 = (_e651 - _e653);
let _e657 = (*p_8)[0u];
let _e662 = ((((_e627 * 9f) - (0.15f * _e657)) / _e629) + (_e641 * 0.9f));
let _e663 = floor(_e662);
let _e664 = (*p_8)[0u];
let _e671 = (*fi_1);
param_201 = (_e663 + (_e671 * 17f));
let _e674 = paH1_f((&param_201));
let _e676 = (((((_e664 * 1.7f) + (_e627 * 0.5f)) / _e629) + (0.35f * _e641)) + (_e674 * 5f));
let _e679 = (*fi_1);
param_202 = vec2<f32>((floor(_e676) + 0.5f), (_e663 + (_e679 * 19f)));
let _e683 = hash21_f((&param_202));
let _e685 = fract((_e683 * 17.3f));
let _e688 = given.uOwn[7i];
let _e689 = max(_e688, 0f);
let _e690 = (_e689 > 0f);
phi_7416_ = vec3<f32>(0f, 0f, 0f);
if _e690 {
let _e691 = (*p_8)[1u];
let _e696 = (*fi_1);
let _e698 = ((((_e691 * 46f) / _e630) + (1.3f * _e641)) + (_e696 * 3f));
let _e700 = (*fi_1);
param_203 = (floor(_e698) + (_e700 * 7f));
let _e703 = paH1_f((&param_203));
param_204 = (_e703 * 3f);
let _e707 = kindColour_f((&param_204));
let _e709 = (*p_8)[0u];
param_205 = vec2<f32>(((_e709 * 90f) / _e630), (_e698 * 0.6f));
let _e714 = noise_f((&param_205));
param_206 = 0.12f;
param_207 = 0.03f;
param_208 = fract(_e698);
let _e719 = paDn_f((&param_206), (&param_207), (&param_208));
let _e726 = (*fi_1);
param_209 = vec2<f32>((((_e648 * 34f) / _e630) + (3f * _e641)), (3f + _e726));
let _e729 = noise_f((&param_209));
phi_7416_ = mix(((mix(mix(vec3<f32>(0.52f, 0.24f, 0.17f), vec3<f32>(0.85f, 0.6f, 0.42f), vec3(_e703)), _e707, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.85f + (0.3f * _e714))) * ((1f - (0.3f * _e719)) - (0.22f * smoothstep(0.5f, 0.85f, _e729)))), vec3<f32>(0.87f, 0.72f, 0.52f), vec3((smoothstep(0f, 0.35f, (((_e627 / _e629) - 0.25f) + (0.2f * _e641))) * 0.75f)));
}
let _e743 = phi_7416_;
if (_e683 < 0.5f) {
phi_7411_ = mix(vec3<f32>(0.17f, 0.35f, 0.23f), vec3<f32>(0.37f, 0.53f, 0.29f), vec3(_e685));
} else {
if (_e683 < 0.68f) {
phi_7410_ = vec3<f32>(0.53f, 0.46f, 0.55f);
} else {
phi_7410_ = select(vec3<f32>(0.83f, 0.83f, 0.78f), vec3<f32>(0.6f, 0.62f, 0.42f), vec3((_e683 < 0.8f)));
}
let _e752 = phi_7410_;
phi_7411_ = _e752;
}
let _e754 = phi_7411_;
let _e760 = given.uOwn[5i];
let _e768 = paGold;
if (_e685 < 0.5f) {
phi_7412_ = (_e676 * 46f);
} else {
phi_7412_ = ((_e662 * 34f) + (_e676 * 5f));
}
let _e778 = phi_7412_;
let _e792 = paSnow;
let _e795 = mix((mix(mix(_e754, (vec3<f32>(0.34f, 0.49f, 0.29f) + vec3((0.05f * _e641))), vec3((0.9f * clamp(-(_e760), 0f, 1f)))), mix(vec3<f32>(0.58f, 0.4f, 0.2f), vec3<f32>(0.8f, 0.63f, 0.3f), vec3(_e685)), vec3((0.85f * _e768))) * (1f + (((0.07f * sin((_e778 + (_e641 * 3f)))) * _e619) * step(0.4f, fract((_e683 * 31f)))))), mix(vec3<f32>(0.84f, 0.87f, 0.92f), vec3<f32>(0.94f, 0.95f, 0.96f), vec3(_e641)), vec3((0.94f * _e792)));
phi_7418_ = _e795;
if _e690 {
let _e796 = paSnow;
phi_7418_ = mix(_e795, mix(_e743, _e795, vec3(((0.8f * _e796) * step(abs((_e654 * 50f)), 0.4f)))), vec3(_e689));
}
let _e806 = phi_7418_;
e = (((vec2<f32>(0.5f, 0.5f) - abs((fract(vec2<f32>(_e676, _e662)) - vec2<f32>(0.5f, 0.5f)))) * vec2<f32>(0.47f, 0.11f)) * _e629);
let _e814 = (*p_8);
param_210 = ((_e814 * 130f) / vec2(_e630));
let _e818 = noise_f((&param_210));
let _e820 = e[0u];
let _e822 = e[1u];
param_211 = 0.0042f;
param_212 = 0.0012f;
param_213 = ((min(_e820, _e822) / _e630) - (0.0022f * _e818));
let _e827 = paDn_f((&param_211), (&param_212), (&param_213));
let _e828 = (0.18f * _e760);
let _e831 = (*p_8)[0u];
let _e837 = (*fi_1);
param_214 = vec2<f32>((((_e831 * 5f) / _e629) + 3f), (((_e627 * 13f) / _e629) + _e837));
let _e840 = noise_f((&param_214));
let _e844 = paGold;
let _e847 = paSnow;
let _e850 = (*p_8)[1u];
let _e851 = (*h_2);
let _e854 = max(smoothstep((0.68f - _e828), (0.73f - _e828), (_e840 + (0.16f * _e818))), smoothstep(0f, 0.002f, (_e850 - _e851)));
let _e869 = mix(_e806, (((vec3<f32>(0.1f, 0.18f, 0.15f) + (vec3<f32>(0.14f, 0f, -0.05f) * _e844)) + (vec3<f32>(0.14f, 0.07f, 0.15f) * _e847)) * (0.75f + (0.6f * _e818))), vec3(((max(((0.75f * _e827) * clamp((1f + _e760), 0f, 1f)), _e854) * (0.5f + (0.5f * _e630))) * (1f - _e689))));
let _e871 = max(-(_e688), 0f);
phi_7419_ = _e869;
if (_e871 > 0f) {
let _e875 = (*p_8)[1u];
param_215 = _e619;
let _e876 = paTide_f((&param_215));
param_216 = 0.012f;
param_217 = 0.004f;
param_218 = ((_e875 - _e876) - (0.006f * _e641));
let _e880 = paDn_f((&param_216), (&param_217), (&param_218));
phi_7419_ = mix(_e869, mix(vec3<f32>(0.3f, 0.27f, 0.28f), vec3<f32>(0.72f, 0.66f, 0.56f), vec3(_e818)), vec3(((_e871 * _e880) * (0.4f + (0.6f * _e630)))));
}
let _e888 = phi_7419_;
let _e894 = clamp(((0.45f - (_e654 * 65f)) + (0.25f * (_e641 - 0.5f))), 0f, 1f);
let _e897 = given.uTone;
let _e902 = (*h_2);
let _e903 = (*p_8)[1u];
let _e905 = max((_e902 - _e903), 0f);
let _e914 = ((_e888 * mix(vec3<f32>(0.58f, 0.59f, 0.8f), vec3<f32>(1.2f, 1.1f, 0.92f), vec3(mix(_e894, smoothstep(0.2f, 0.75f, _e894), _e897)))) + (((vec3<f32>(0.09f, 0.0774f, 0.0594f) * exp(((_e905 * -60f) / _e629))) * _e894) * (1f - _e854)));
phi_7420_ = _e914;
if _e690 {
let _e915 = (*p_8)[0u];
let _e918 = given.uHits;
let _e922 = (*fi_1);
let _e924 = (((_e915 + 0.8f) - (1.5f * (1f - _e918))) - (0.1f * _e922));
let _e928 = given.uKind[4i];
let _e934 = (*h_2);
let _e935 = (*p_8)[1u];
phi_7420_ = mix(_e914, (mix(_e928, vec3<f32>(1f, 0.95f, 0.85f), vec3<f32>(0.4f, 0.4f, 0.4f)) * 1.1f), vec3(((_e689 * _e918) * exp((((_e924 * -4f) * (_e924 * 4f)) - ((max((_e934 - _e935), 0f) * 26f) / _e629))))));
}
let _e946 = phi_7420_;
let _e947 = paDim;
let _e949 = given.uPad;
let _e954 = (1f - _e619);
let _e957 = given.uSpace;
let _e963 = given.uOwn[2i];
let _e964 = (0.3f * _e963);
let _e967 = paHaze;
let _e970 = paHaze;
let _e974 = paDark;
let _e983 = (*p_8)[0u];
let _e986 = given.uTime;
let _e991 = (*fi_1);
let _e994 = (*p_8)[1u];
param_219 = vec2<f32>((((_e983 * 2.2f) + ((_e986 * 0.01f) * (1f + _e619))) + (_e991 * 5f)), ((_e994 * 11f) - (_e986 * 0.006f)));
let _e999 = noise_f((&param_219));
let _e1001 = ((0.3f * _e641) + (0.7f * _e999));
let _e1002 = mix(0.055f, 0.17f, _e619);
let _e1004 = given.uDrone;
let _e1008 = (*fi_1);
let _e1016 = (*p_8)[1u];
let _e1017 = (*h_2);
let _e1025 = (_e1001 - 0.5f);
param_220 = (_e1002 * 1.5f);
param_221 = 0f;
param_222 = (((_e1016 - ((_e1017 * 0.25f) + (0.75f * _e620))) + (_e1002 * (1.45f - (((0.5f + (0.35f * _e1004)) + (0.06f * sin(((_e986 * 0.2f) + _e1008)))) + (0.4f * _e963))))) - ((_e1025 * _e1002) * 1.3f));
let _e1029 = paDn_f((&param_220), (&param_221), (&param_222));
let _e1030 = (*p_8)[0u];
let _e1033 = given.uRes[1u];
let _e1037 = given.uRes[0u];
param_223 = vec2<f32>(((((_e1030 * _e1033) / _e1037) + 0.5f) + (0.25f * _e1025)), _e619);
let _e1043 = piece_f((&param_223));
pc = _e1043;
let _e1044 = paHaze;
let _e1045 = paDark;
let _e1052 = pc[3u];
let _e1057 = paDark;
let _e1061 = pc[3u];
return mix(mix((_e946 * (_e947 * (0.9f + (0.12f * _e949)))), (mix((vec3<f32>(0.72f, 0.72f, 0.86f) * mix(vec3<f32>(1f, 1f, 1f), _e967, vec3<f32>(0.5f, 0.5f, 0.5f))), _e970, vec3(pow(_e954, 3f))) * (1f - (0.25f * _e974))), vec3((clamp(((pow(_e954, 0.8f) * (0.86f + (0.12f * _e957))) * (1f + _e964)), 0f, 1f) * 0.92f))), mix(mix(_e1044, (vec3<f32>(0.97f, 0.98f, 1f) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.7f, 0.64f, 0.48f) * _e1045))), vec3<f32>(0.6f, 0.6f, 0.6f)), (mix((_e1043.xyz / vec3(max(_e1052, 0.03f))), vec3<f32>(0.92f, 0.92f, 0.92f), vec3<f32>(0.45f, 0.45f, 0.45f)) * (1f - (0.6f * _e1057))), vec3(((0.45f * clamp((_e1061 * 1.2f), 0f, 1f)) * clamp((_e1001 * 1.6f), 0f, 1f)))), vec3(clamp(((_e1029 * ((0.55f + (0.4f * _e1004)) + _e964)) * mix(1f, 0.7f, _e619)), 0f, 1f)));
}
fn paBirds_f(p_9: ptr<function, vec2<f32>>) -> f32 {
var q_7: vec2<f32>;
var param_224: f32;
var param_225: f32;
var phi_7409_: f32;
var phi_7408_: i32;
var local_24: f32;
var local_25: f32;
phi_7409_ = 0f;
phi_7408_ = 0i;
loop {
let _e589 = phi_7409_;
let _e591 = phi_7408_;
local_24 = _e589;
if (_e591 < 5i) {
let _e593 = f32(_e591);
let _e595 = given.uTime;
let _e599 = sin(((_e595 * 2.4f) + (_e593 * 1.9f)));
let _e601 = (*p_9);
q_7 = (_e601 - vec2<f32>(((1.25f - (2.5f * fract(((_e595 * 0.008f) + 0.36f)))) + (0.05f * abs((_e593 - 1.6f)))), ((0.29f + (0.022f * _e593)) + (0.008f * sin(((_e595 * 0.3f) + (_e593 * _e593)))))));
let _e622 = q_7[0u];
q_7[0u] = abs(_e622);
let _e625 = q_7[1u];
let _e626 = q_7[0u];
let _e631 = q_7[0u];
let _e633 = q_7[0u];
let _e638 = q_7[0u];
let _e641 = q_7[0u];
param_224 = max(((abs(((_e625 - ((0.55f * _e599) * _e626)) + (((6f + (_e599 * 4.9500003f)) * _e631) * _e633))) - 0.0019f) + (0.06f * _e638)), (_e641 - 0.026f));
let _e644 = paPx;
param_225 = _e644;
let _e645 = paCov_f((&param_224), (&param_225));
local_25 = max(_e589, _e645);
continue;
} else {
break;
}
continuing {
let _e652 = local_25;
phi_7409_ = _e652;
phi_7408_ = (_e591 + 1i);
}
}
let _e649 = local_24;
return _e649;
}
fn paHour_f(dawn: ptr<function, vec3<f32>>, day: ptr<function, vec3<f32>>, dark: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e587 = (*dawn);
let _e588 = (*day);
let _e589 = paBright;
let _e592 = (*dark);
let _e593 = paDark;
return mix(mix(_e587, _e588, vec3(_e589)), _e592, vec3(_e593));
}
fn paSky_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec3<f32>;
var param_229: vec3<f32>;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
let _e597 = (*p_10)[1u];
let _e598 = (_e597 - 0.06f);
param_226 = vec3<f32>(0.66f, 0.69f, 0.8f);
param_227 = vec3<f32>(0.36f, 0.6f, 0.8f);
param_228 = vec3<f32>(0.06f, 0.09f, 0.19f);
let _e599 = paHour_f((&param_226), (&param_227), (&param_228));
param_229 = vec3<f32>(0.86f, 0.82f, 0.85f);
param_230 = vec3<f32>(0.7f, 0.83f, 0.9f);
param_231 = vec3<f32>(0.15f, 0.19f, 0.32f);
let _e600 = paHour_f((&param_229), (&param_230), (&param_231));
let _e601 = paHaze;
let _e609 = (*p_10)[0u];
let _e612 = given.uTravel;
let _e616 = given.uTime;
let _e620 = (*p_10)[0u];
let _e627 = vec2<f32>((((_e609 * 1.5f) + (_e612 * 0.012f)) + (_e616 * 0.002f)), ((_e598 * 11f) + (0.4f * sin(((_e620 * 2.3f) + (_e616 * 0.01f))))));
param_232 = _e627;
let _e628 = noise_f((&param_232));
param_233 = ((_e627 * vec2<f32>(2.6f, 2.2f)) + vec2<f32>(5f, 5f));
let _e632 = noise_f((&param_233));
param_234 = ((_e627 * vec2<f32>(7f, 4.6f)) + vec2<f32>(9f, 9f));
let _e637 = noise_f((&param_234));
let _e640 = (*p_10);
let _e641 = paSun;
let _e644 = length(((_e640 - _e641) * vec2<f32>(0.6f, 1f)));
let _e650 = paDark;
let _e658 = given.uPad;
let _e671 = given.uLevel;
let _e675 = given.uCue;
let _e681 = given.uKind[1i];
let _e683 = paDark;
let _e689 = (*p_10);
let _e690 = paSun;
let _e694 = paPx;
param_235 = (length((_e689 - _e690)) - 0.034f);
param_236 = ((1.5f * _e694) + 0.002f);
let _e697 = paCov_f((&param_235), (&param_236));
return mix(mix(mix(mix(mix(_e601, _e600, vec3(smoothstep(-0.02f, 0.2f, _e598))), _e599, vec3(smoothstep(0.14f, 0.48f, _e598))), (mix(vec3<f32>(0.95f, 0.92f, 0.92f), vec3<f32>(1f, 0.87f, 0.74f), vec3(exp((_e644 * -3f)))) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.5f, 0.48f, 0.34f) * _e650))), vec3(((smoothstep(0.42f, 0.75f, (((0.6f * _e628) + (0.27f * _e632)) + (0.13f * _e637))) * smoothstep(0.02f, 0.12f, _e598)) * (0.55f + (0.3f * _e658))))), mix(mix(vec3<f32>(1f, 0.9f, 0.74f), _e681, vec3<f32>(0.14f, 0.14f, 0.14f)), vec3<f32>(0.72f, 0.78f, 0.92f), vec3(_e683)), vec3(clamp((exp((-(_e644) * (6f - (1.5f * _e658)))) * (((0.35f + (0.45f * _e658)) + (0.2f * _e671)) + (0.3f * _e675))), 0f, 1f))), vec3<f32>(0.98f, 0.96f, 0.93f), vec3((0.92f * _e697)));
}
fn paDay_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_237: vec3<f32>;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var param_242: vec3<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: f32;
var pc_1: vec4<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: f32;
var at_3: vec4<f32>;
var param_267: i32;
var param_268: vec2<f32>;
var param_269: f32;
var param_270: vec3<f32>;
var phi_7489_: f32;
var phi_7480_: f32;
var phi_7457_: f32;
var phi_7456_: i32;
var phi_3758_: bool;
var phi_7526_: f32;
var phi_7529_: f32;
var local_26: bool;
var phi_7487_: f32;
var local_27: f32;
var phi_7468_: vec3<f32>;
var phi_3904_: bool;
var phi_7462_: i32;
var phi_7464_: f32;
var phi_7463_: f32;
var local_28: bool;
var phi_7490_: f32;
var phi_7484_: f32;
var phi_7473_: vec3<f32>;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var phi_7513_: vec3<f32>;
var phi_7512_: vec3<f32>;
var phi_7495_: i32;
var phi_7493_: i32;
var phi_7494_: i32;
var phi_7496_: f32;
var phi_4266_: bool;
var phi_4267_: bool;
var phi_4278_: bool;
var local_34: i32;
var local_35: i32;
var local_36: i32;
var local_37: vec3<f32>;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: vec3<f32>;
var local_44: i32;
param_237 = vec3<f32>(0.95f, 0.88f, 0.84f);
param_238 = vec3<f32>(0.88f, 0.92f, 0.93f);
param_239 = vec3<f32>(0.27f, 0.27f, 0.38f);
let _e622 = paHour_f((&param_237), (&param_238), (&param_239));
paHaze = _e622;
let _e623 = paHaze;
let _e626 = given.uOwn[0i];
let _e630 = paDark;
paHaze = mix(_e623, (select(vec3<f32>(0.98f, 0.84f, 0.62f), vec3<f32>(0.84f, 0.87f, 0.92f), vec3((_e626 < 0f))) * (1f - (0.62f * _e630))), vec3((0.6f * abs(_e626))));
param_240 = vec3<f32>(1.04f, 1.02f, 1f);
param_241 = vec3<f32>(1.15f, 1.15f, 1.05f);
param_242 = vec3<f32>(0.26f, 0.32f, 0.5f);
let _e638 = paHour_f((&param_240), (&param_241), (&param_242));
paDim = _e638;
let _e639 = paW;
let _e642 = given.uLoop;
let _e643 = (6.2831855f * _e642);
let _e647 = paBright;
paSun = vec2<f32>(((0.49f * _e639) + (0.05f * sin(_e643))), ((0.205f + (0.13f * _e647)) - (0.025f * cos(_e643))));
phi_7489_ = -1f;
phi_7480_ = 0f;
phi_7457_ = 0f;
phi_7456_ = 6i;
loop {
let _e655 = phi_7489_;
let _e657 = phi_7480_;
let _e659 = phi_7457_;
let _e661 = phi_7456_;
local_41 = _e655;
local_27 = _e659;
local_29 = _e659;
local_30 = _e657;
local_31 = _e659;
local_32 = _e659;
local_33 = _e659;
let _e663 = (_e659 <= 0f);
let _e664 = ((_e661 >= 0i) && _e663);
phi_3758_ = _e664;
local_26 = _e663;
local_28 = _e663;
if _e664 {
let _e666 = (*p_11)[1u];
let _e667 = paSharp;
phi_3758_ = (_e666 < (0.19f + (0.12f * _e667)));
}
let _e672 = phi_3758_;
if _e672 {
let _e673 = f32(_e661);
let _e674 = (_e673 * 0.16666667f);
let _e676 = (*p_11)[0u];
param_243 = _e676;
param_244 = _e673;
let _e677 = paRidge_f((&param_243), (&param_244));
let _e679 = (*p_11)[1u];
local_38 = _e673;
local_39 = _e677;
phi_7526_ = _e677;
if (abs((_e679 - _e677)) < 0.03f) {
let _e683 = mix(260f, 70f, _e674);
let _e684 = (*p_11)[0u];
param_245 = ((_e684 * mix(16f, 6f, _e674)) + (_e673 * 5f));
let _e689 = paN_f((&param_245));
let _e691 = (*p_11)[0u];
param_246 = (_e691 * _e683);
let _e693 = paN_f((&param_246));
let _e701 = given.uOwn[7i];
phi_7526_ = (_e677 + (((((1.2f * _e693) / _e683) * smoothstep(0.5f, 0.7f, _e689)) * (0.4f + _e674)) * (1f - max(_e701, 0f))));
}
let _e707 = phi_7526_;
let _e708 = paPx;
let _e710 = paPx;
let _e711 = (*p_11)[1u];
let _e713 = smoothstep(-(_e708), _e710, (_e707 - _e711));
let _e716 = given.uOwn[7i];
phi_7529_ = _e713;
if (max(-(_e716), 0f) > 0f) {
let _e720 = paPx;
let _e722 = paPx;
let _e723 = (*p_11)[1u];
param_247 = _e674;
let _e724 = paTide_f((&param_247));
phi_7529_ = (_e713 * smoothstep(-(_e720), _e722, (_e723 - _e724)));
}
let _e729 = phi_7529_;
local_40 = _e729;
continue;
} else {
break;
}
continuing {
let _e1052 = local_38;
phi_7489_ = _e1052;
let _e1055 = local_39;
phi_7480_ = _e1055;
let _e1058 = local_40;
phi_7457_ = _e1058;
phi_7456_ = (_e661 - 1i);
}
}
let _e732 = local_26;
let _e1066 = local_41;
phi_7487_ = _e1066;
if _e732 {
phi_7487_ = -1f;
}
let _e734 = phi_7487_;
let _e735 = paHaze;
let _e737 = paDark;
let _e742 = (*p_11)[1u];
let _e745 = local_27;
let _e746 = (_e745 < 1f);
phi_7468_ = ((vec3<f32>(0.9f, 0.9f, 0.93f) * _e735) * (1f - (0.2f * _e737)));
if ((_e742 > -0.02f) && _e746) {
let _e748 = (*p_11);
param_248 = _e748;
let _e749 = paSky_f((&param_248));
let _e750 = paDark;
let _e755 = (*p_11);
param_249 = _e755;
let _e756 = paBirds_f((&param_249));
let _e758 = given.uTexture;
phi_7468_ = mix(_e749, mix(vec3<f32>(0.16f, 0.15f, 0.2f), _e749, vec3((0.3f + (0.4f * _e750)))), vec3((_e756 * clamp((2f * _e758), 0f, 1f))));
}
let _e765 = phi_7468_;
let _e768 = given.uOwn[7i];
let _e771 = (max(-(_e768), 0f) > 0f);
phi_3904_ = _e771;
if _e771 {
let _e772 = (*p_11)[1u];
param_250 = 0f;
let _e773 = paTide_f((&param_250));
phi_3904_ = (_e772 < _e773);
}
let _e776 = phi_3904_;
phi_7484_ = _e734;
phi_7473_ = _e765;
if (_e776 && _e746) {
phi_7462_ = 6i;
phi_7464_ = 6f;
loop {
let _e779 = phi_7462_;
let _e781 = phi_7464_;
phi_7463_ = _e781;
if (_e779 >= 0i) {
let _e783 = f32(_e779);
param_251 = (_e783 * 0.16666667f);
let _e785 = paTide_f((&param_251));
let _e786 = (*p_11)[1u];
local_42 = _e783;
if (_e785 > _e786) {
phi_7463_ = _e783;
break;
}
continue;
} else {
break;
}
continuing {
phi_7462_ = (_e779 - 1i);
let _e1073 = local_42;
phi_7464_ = _e1073;
}
}
let _e790 = phi_7463_;
let _e791 = (_e790 * 0.16666667f);
param_252 = _e791;
let _e792 = paTide_f((&param_252));
param_253 = 0f;
let _e793 = paTide_f((&param_253));
let _e794 = (*p_11)[1u];
let _e795 = (_e793 - _e794);
let _e796 = (_e795 + 0.04f);
let _e797 = (1f / _e796);
let _e799 = (*p_11)[0u];
let _e803 = given.uTime;
param_254 = vec2<f32>((((_e799 * _e797) * 1.1f) + (_e803 * 0.04f)), ((7f / _e796) - (_e803 * 0.12f)));
let _e810 = noise_f((&param_254));
let _e812 = (*p_11)[0u];
param_255 = vec2<f32>((((_e812 * _e797) * 2.6f) - (_e803 * 0.05f)), ((17f / _e796) + (_e803 * 0.1f)));
let _e821 = noise_f((&param_255));
let _e823 = ((0.6f * _e810) + (0.4f * _e821));
let _e824 = (*p_11)[0u];
let _e827 = (_e823 - 0.5f);
param_256 = vec2<f32>(_e824, ((0.085f + (0.75f * _e795)) + (0.06f * _e827)));
let _e831 = paSky_f((&param_256));
let _e838 = (*p_11)[0u];
param_257 = (_e838 + (0.03f * _e827));
param_258 = _e790;
let _e841 = paRidge_f((&param_257), (&param_258));
let _e842 = paDim;
let _e844 = paHaze;
let _e851 = (*p_11)[1u];
let _e861 = (*p_11)[0u];
let _e863 = paSun[0u];
let _e867 = ((_e861 - _e863) / (0.05f + (0.3f * _e795)));
let _e868 = paDark;
let _e878 = given.uPad;
let _e882 = given.uTexture;
let _e887 = (*p_11)[0u];
let _e890 = given.uRes[1u];
let _e894 = given.uRes[0u];
param_259 = vec2<f32>(clamp((((_e887 * _e890) / _e894) + 0.5f), 0f, 1f), clamp((_e795 * 1.8181818f), 0f, 1f));
let _e901 = piece_f((&param_259));
pc_1 = _e901;
let _e904 = pc_1[3u];
let _e911 = paDim;
let _e914 = pc_1[3u];
let _e919 = paHaze;
let _e921 = (*p_11)[1u];
param_260 = 0.006f;
param_261 = 0.001f;
param_262 = abs((_e921 - _e792));
let _e924 = paDn_f((&param_260), (&param_261), (&param_262));
let _e931 = paHaze;
let _e937 = given.uDrone;
let _e945 = given.uOwn[2i];
let _e951 = paPx;
let _e953 = paPx;
param_263 = 0f;
let _e954 = paTide_f((&param_263));
let _e955 = (*p_11)[1u];
let _e961 = local_28;
phi_7490_ = _e734;
if _e961 {
phi_7490_ = _e790;
}
let _e963 = phi_7490_;
phi_7484_ = _e963;
phi_7473_ = mix(_e765, mix(mix(mix((mix((_e831 * mix(vec3<f32>(0.95f, 0.95f, 0.95f), vec3<f32>(0.42f, 0.58f, 0.66f), vec3(clamp((0.15f + (_e795 * 1.3f)), 0f, 1f)))), mix((vec3<f32>(0.2f, 0.26f, 0.28f) * _e842), _e844, vec3((0.25f + (0.6f * (1f - _e791))))), vec3((0.65f * smoothstep(-0.006f, 0.01f, (((_e841 - _e792) - (0.9f * (_e792 - _e851))) + (0.02f * _e827)))))) + (((mix(vec3<f32>(1f, 0.84f, 0.6f), vec3<f32>(0.6f, 0.7f, 0.9f), vec3(_e868)) * exp((-(_e867) * _e867))) * smoothstep(0.5f, 0.75f, _e823)) * ((0.45f + (0.4f * _e878)) + (0.4f * _e882)))), (((_e901.xyz / vec3(max(_e904, 0.03f))) * (0.4f + (0.6f * _e823))) * mix(vec3<f32>(1f, 1f, 1f), _e911, vec3<f32>(0.7f, 0.7f, 0.7f))), vec3((0.4f * clamp(_e914, 0f, 1f)))), (vec3<f32>(0.95f, 0.95f, 0.95f) * _e919), vec3((((0.7f * _e924) * step(_e792, _e841)) * _e823))), _e931, vec3(clamp((((0.35f * exp((_e795 * -9f))) + ((0.25f * _e937) * exp((_e795 * -4f)))) * (1f + _e945)), 0f, 1f))), vec3(smoothstep(-(_e951), _e953, (_e954 - _e955))));
}
let _e965 = phi_7484_;
let _e967 = phi_7473_;
let _e969 = local_29;
phi_7513_ = _e967;
if (_e969 > 0f) {
let _e971 = (*p_11);
param_264 = _e971;
let _e973 = local_30;
param_265 = _e973;
param_266 = _e965;
let _e974 = paLand_f((&param_264), (&param_265), (&param_266));
let _e976 = local_31;
let _e978 = local_32;
let _e980 = local_33;
phi_7513_ = mix(_e967, _e974, vec3<f32>(_e976, _e978, _e980));
}
let _e984 = phi_7513_;
let _e986 = given.uHits;
let _e988 = given.uCue;
let _e989 = max(_e986, _e988);
phi_7512_ = _e984;
phi_7495_ = 0i;
phi_7493_ = 0i;
loop {
let _e991 = phi_7512_;
let _e993 = phi_7495_;
let _e995 = phi_7493_;
local_37 = _e991;
if (_e995 < 8i) {
phi_7494_ = _e993;
loop {
let _e998 = phi_7494_;
local_34 = _e998;
local_35 = _e998;
local_36 = _e998;
if (_e998 < 8i) {
let _e1001 = table_1[_e998];
at_3 = _e1001;
let _e1003 = (*p_11)[0u];
let _e1005 = at_3[0u];
let _e1006 = paW;
let _e1011 = at_3[2u];
let _e1012 = (_e998 == 7i);
if _e1012 {
phi_7496_ = 2.4f;
} else {
phi_7496_ = select(1.9f, 4.5f, (_e989 > 0.01f));
}
let _e1016 = phi_7496_;
let _e1018 = (abs((_e1003 - (_e1005 * _e1006))) < (_e1011 * _e1016));
phi_4267_ = _e1018;
if _e1018 {
phi_4266_ = _e1012;
if !(_e1012) {
let _e1020 = (*p_11)[1u];
phi_4266_ = (abs((_e1020 - 0.05f)) < 0.28f);
}
let _e1025 = phi_4266_;
phi_4267_ = _e1025;
}
let _e1027 = phi_4267_;
phi_4278_ = _e1027;
if _e1027 {
let _e1029 = at_3[1u];
phi_4278_ = ((_e965 < (_e1029 - 0.5f)) || (_e989 > 0.01f));
}
let _e1035 = phi_4278_;
if _e1035 {
break;
}
continue;
} else {
break;
}
continuing {
phi_7494_ = (_e998 + 1i);
}
}
let _e1038 = local_34;
if (_e1038 > 7i) {
break;
}
let _e1041 = local_35;
param_267 = _e1041;
let _e1042 = (*p_11);
param_268 = _e1042;
param_269 = _e965;
param_270 = _e991;
paPost_f((&param_267), (&param_268), (&param_269), (&param_270));
let _e1043 = param_270;
let _e1045 = local_36;
local_43 = _e1043;
local_44 = (_e1045 + 1i);
continue;
} else {
break;
}
continuing {
let _e1087 = local_43;
phi_7512_ = _e1087;
let _e1090 = local_44;
phi_7495_ = _e1090;
phi_7493_ = (_e995 + 1i);
}
}
let _e1049 = local_37;
return _e1049;
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_271: vec2<f32>;
var param_272: vec2<f32>;
var param_273: vec3<f32>;
var phi_7679_: vec3<f32>;
let _e590 = given.uRes[0u];
let _e594 = given.uRes[1u];
paW = clamp(((0.5f * _e590) / _e594), 0.28f, 0.95f);
paPx = (1f / _e594);
let _e600 = given.uOwn[0i];
paSnow = max(-(_e600), 0f);
paGold = max(_e600, 0f);
let _e606 = given.uOwn[1i];
paDark = max(-(_e606), 0f);
paBright = max(_e606, 0f);
let _e612 = given.uOwn[3i];
paFlat = max(-(_e612), 0f);
paSharp = max(_e612, 0f);
let _e617 = given.uVar;
if (_e617 < 0.5f) {
let _e619 = (*p_12);
param_271 = _e619;
let _e620 = paDay_f((&param_271));
phi_7679_ = _e620;
} else {
let _e621 = (*p_12);
param_272 = _e621;
let _e622 = paNight_f((&param_272));
param_273 = _e622;
let _e623 = screenOf_f((&param_273));
phi_7679_ = _e623;
}
let _e625 = phi_7679_;
return _e625;
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e585 = (*a_4);
let _e586 = cos(_e585);
let _e587 = (*a_4);
let _e588 = sin(_e587);
return mat2x2<f32>(vec2<f32>(_e586, -(_e588)), vec2<f32>(_e588, _e586));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_274: f32;
var phi_7680_: f32;
let _e588 = given.uStand[0u];
param_274 = _e588;
let _e589 = rot_f((&param_274));
let _e590 = (*p_13);
(*p_13) = (_e589 * _e590);
let _e594 = given.uBend[0u];
if (_e594 > 1.5f) {
let _e596 = (6.2831855f / _e594);
let _e597 = (*p_13);
let _e598 = length(_e597);
if (_e598 > 0.00001f) {
let _e601 = (*p_13)[1u];
let _e603 = (*p_13)[0u];
phi_7680_ = atan2(_e601, _e603);
} else {
phi_7680_ = 0f;
}
let _e606 = phi_7680_;
let _e613 = abs(((_e606 - (floor((_e606 / _e596)) * _e596)) - (3.1415927f / _e594)));
(*p_13) = (vec2<f32>(cos(_e613), sin(_e613)) * _e598);
}
let _e620 = given.uBend[1u];
let _e622 = (*p_13);
let _e623 = (*p_13);
let _e628 = (*p_13);
(*p_13) = (_e628 * max(0.2f, (1f + ((0.55f * _e620) * dot(_e622, _e623)))));
let _e632 = given.uBend[2u];
let _e635 = (*p_13)[1u];
let _e638 = given.uTime;
let _e642 = (*p_13)[1u];
let _e650 = (*p_13)[0u];
let _e655 = (*p_13)[0u];
let _e664 = (*p_13);
(*p_13) = (_e664 + (vec2<f32>((sin(((_e635 * 9f) + (_e638 * 0.53f))) + (0.6f * sin(((_e642 * 21f) - (_e638 * 0.71f))))), (sin(((_e650 * 8f) - (_e638 * 0.47f))) + (0.6f * sin(((_e655 * 19f) + (_e638 * 0.67f)))))) * (0.02f * _e632)));
let _e666 = (*p_13);
let _e669 = given.uStand[3u];
let _e673 = given.uStand;
return ((_e666 / vec2(_e669)) + _e673.yz);
}
fn main_1() {
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: vec3<f32>;
var param_278: vec2<f32>;
var param_279: vec3<f32>;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: vec2<f32>;
var phi_7361_: vec2<f32>;
var phi_7362_: vec3<f32>;
let _e593 = gl_FragCoord_1[0u];
let _e596 = given.uRes[1u];
let _e598 = gl_FragCoord_1[1u];
let _e600 = gl_FragCoord_1;
let _e605 = vec4<f32>(_e593, (_e596 - _e598), _e600.z, _e600.w).xy;
let _e607 = given.uRes;
let _e611 = ((_e605 - (_e607 * 0.5f)) / vec2(_e596));
let _e613 = given.uSize;
let _e616 = (_e611 / vec2((0.5f + _e613)));
let _e618 = given.uWorld;
let _e619 = (_e618 > 0.5f);
phi_7361_ = _e616;
if _e619 {
param_275 = _e616;
let _e620 = worldStand_f((&param_275));
phi_7361_ = _e620;
}
let _e622 = phi_7361_;
param_276 = _e622;
let _e623 = render_f((&param_276));
let _e624 = max(_e623, vec3<f32>(0f, 0f, 0f));
phi_7362_ = _e624;
if _e619 {
param_277 = _e624;
param_278 = _e611;
let _e625 = worldColour_f((&param_277), (&param_278));
phi_7362_ = _e625;
}
let _e627 = phi_7362_;
param_279 = _e627;
let _e629 = given.uHue;
param_280 = _e629;
let _e630 = hueShift_f((&param_279), (&param_280));
param_281 = _e630;
let _e631 = grade_f((&param_281));
let _e633 = given.uTime;
param_282 = (_e605 + vec2((fract(_e633) * 91.7f)));
let _e638 = hash21_f((&param_282));
let _e643 = clamp((_e631 + vec3(((_e638 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e643.x, _e643.y, _e643.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
