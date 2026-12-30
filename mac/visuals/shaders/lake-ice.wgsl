const table_0: array<vec4<f32>, 14> = array<vec4<f32>, 14>(vec4<f32>(0.05f, 0.02f, 0.877f, 0.479f), vec4<f32>(-0.2f, 0.3f, 0.939f, -0.342f), vec4<f32>(0.3f, 0.35f, -0.801f, 0.598f), vec4<f32>(-0.1f, -0.22f, 0.988f, 0.149f), vec4<f32>(0.45f, 0.1f, -0.323f, 0.946f), vec4<f32>(-0.45f, 0.15f, 0.54f, 0.841f), vec4<f32>(0f, 0.55f, 0.995f, 0.099f), vec4<f32>(0.15f, -0.1f, -0.924f, 0.381f), vec4<f32>(-0.35f, 0.6f, 0.696f, -0.717f), vec4<f32>(0.7f, 0.5f, -0.588f, 0.808f), vec4<f32>(0.1f, 0.18f, 0.315f, 0.949f), vec4<f32>(0.35f, -0.25f, 0.581f, 0.813f), vec4<f32>(0.5f, 0.85f, 0.98f, -0.198f), vec4<f32>(-0.15f, 0.08f, 0.988f, -0.149f));
const table_1: array<vec3<f32>, 14> = array<vec3<f32>, 14>(vec3<f32>(1.5f, 0.95f, 0.806f), vec3<f32>(1.1f, 0.8f, 0.747f), vec3<f32>(-0.9f, 0.8f, 0.63f), vec3<f32>(-0.8f, 0.5f, 0.811f), vec3<f32>(0.75f, 0.6f, 0.696f), vec3<f32>(-1.3f, 0.8f, 0.816f), vec3<f32>(2.2f, 0.9f, 0.917f), vec3<f32>(1.7f, 0.8f, 0.891f), vec3<f32>(0.8f, 0.5f, 0.811f), vec3<f32>(1.4f, 0.7f, 0.877f), vec3<f32>(-0.55f, 0.6f, 0.461f), vec3<f32>(1f, 0.4f, 0.921f), vec3<f32>(1.2f, 0.6f, 0.877f), vec3<f32>(0.6f, 0.55f, 0.608f));
const table_2: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.2f, 0.33f, 0.075f, 5f), vec4<f32>(1.02f, 0.3f, 0.1f, 9f), vec4<f32>(0.53f, 0.24f, 0.11f, 12f), vec4<f32>(0.2f, 0.18f, 0.05f, 14f), vec4<f32>(-0.02f, 0.02f, 0.135f, 18f), vec4<f32>(0.78f, -0.02f, 0.085f, 21f), vec4<f32>(-0.36f, -0.16f, 0.08f, 24f), vec4<f32>(0.36f, -0.14f, 0.07f, 27f));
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
var<private> liFar: vec3<f32>;
var<private> liAb: vec3<f32>;
var<private> liL: f32;
var<private> liD: f32;
var<private> liW: f32;
var<private> liT: f32;
var<private> liDeep: f32;
var<private> liVP: vec2<f32>;
var<private> liCam: vec2<f32>;
var<private> liPx: f32;
var<private> liHit: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e630 = (*p);
(*p) = fract((_e630 * vec2<f32>(105.354f, 406.228f)));
let _e633 = (*p);
let _e634 = (*p);
let _e637 = (*p);
(*p) = (_e637 + vec2(dot(_e633, (_e634 + vec2<f32>(47.04f, 47.04f)))));
let _e641 = (*p)[0u];
let _e643 = (*p)[1u];
return fract((_e641 * _e643));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e630 = (*c);
let _e638 = (*c)[2u];
let _e642 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e630.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e642)) * _e638);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e632 = (*c_1);
let _e637 = (*c_1);
let _e643 = (*c_1)[2u];
let _e645 = (*c_1)[1u];
let _e648 = mix(vec4<f32>(_e632.z, _e632.y, -1f, 0.6666667f), vec4<f32>(_e637.y, _e637.z, 0f, -0.33333334f), vec4(step(_e643, _e645)));
q = _e648;
let _e651 = (*c_1)[0u];
let _e656 = (*c_1)[0u];
let _e661 = q[0u];
let _e662 = (*c_1)[0u];
r = mix(vec4<f32>(_e648.x, _e648.y, _e648.w, _e651), vec4<f32>(_e656, _e648.y, _e648.z, _e648.x), vec4(step(_e661, _e662)));
let _e667 = r[0u];
let _e669 = r[3u];
let _e671 = r[1u];
let _e673 = (_e667 - min(_e669, _e671));
let _e675 = r[2u];
let _e676 = r[3u];
let _e677 = r[1u];
let _e684 = r[0u];
let _e687 = r[0u];
return vec3<f32>(abs((_e675 + ((_e676 - _e677) / ((6f * _e673) + 0.000001f)))), (_e673 / (_e684 + 0.000001f)), _e687);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_8325_: bool;
let _e634 = given.uCalm;
let _e635 = (_e634 <= 0f);
phi_8325_ = _e635;
if _e635 {
let _e637 = given.uPull;
phi_8325_ = (_e637 <= 0f);
}
let _e640 = phi_8325_;
if _e640 {
let _e641 = (*c_2);
return _e641;
}
let _e642 = (*c_2);
param = _e642;
let _e643 = gradeToHsv_f((&param));
h = _e643;
let _e645 = given.uArcMid;
let _e647 = given.uArcWide;
let _e649 = h[0u];
let _e657 = h[1u];
let _e660 = h[2u];
param_1 = vec3<f32>(fract((_e645 + (_e647 * sin((6.2831855f * (_e649 - 0.32f)))))), (_e657 * 0.9f), _e660);
let _e662 = gradeToRgb_f((&param_1));
let _e663 = (*c_2);
let _e665 = given.uPull;
(*c_2) = mix(_e663, _e662, vec3(_e665));
let _e668 = (*c_2);
let _e670 = (*c_2);
(*c_2) = mix(_e670, vec3(dot(_e668, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e634));
let _e674 = min(_e634, 0.5f);
let _e675 = (*c_2);
return ((_e675 * (1f - (0.2f * _e674))) + vec3((0.024f * _e674)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e631 = (*turn);
let _e632 = (_e631 * 6.2831855f);
let _e633 = cos(_e632);
let _e634 = (*c_3);
let _e636 = (*c_3);
let _e641 = (*c_3);
return (((_e634 * _e633) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e636) * sin(_e632))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e641)) * (1f - _e633)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e630 = (*c_4);
return dot(_e630, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_9082_: f32;
var phi_9083_: vec3<f32>;
var phi_9084_: f32;
let _e634 = (*c_5);
let _e638 = given.uTouch[0u];
(*c_5) = (min(_e634, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e638)));
let _e642 = (*c_5);
let _e645 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e642, vec3((1f + (select(1.1f, 0.7f, (_e645 < 0f)) * _e645)))), vec3<f32>(0f, 0f, 0f));
let _e653 = (*c_5);
param_2 = _e653;
let _e654 = worldLight_f((&param_2));
let _e657 = given.uTouch[3u];
phi_9082_ = _e654;
if (_e657 > 0f) {
let _e659 = (*c_5);
(*c_5) = max((_e659 + vec3((_e657 * (1f - (2f * min(_e654, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e667 = (*c_5);
param_3 = _e667;
let _e668 = worldLight_f((&param_3));
phi_9082_ = _e668;
}
let _e670 = phi_9082_;
let _e672 = given.uToned;
if (_e672 > 0f) {
let _e674 = clamp(_e670, 0f, 1f);
if (_e674 < 0.5f) {
let _e678 = given.uTones[0i];
let _e681 = given.uTones[1i];
phi_9083_ = mix(_e678, _e681, vec3(smoothstep(0f, 0.5f, _e674)));
} else {
let _e687 = given.uTones[1i];
let _e690 = given.uTones[2i];
phi_9083_ = mix(_e687, _e690, vec3(smoothstep(0.5f, 1f, _e674)));
}
let _e695 = phi_9083_;
let _e696 = (*c_5);
(*c_5) = mix(_e696, _e695, vec3(_e672));
}
let _e699 = (*c_5);
param_4 = _e699;
let _e700 = worldLight_f((&param_4));
let _e702 = (*c_5);
let _e705 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e700), _e702, vec3((1f + (select(1.2f, 1f, (_e705 < 0f)) * _e705)))), vec3<f32>(0f, 0f, 0f));
let _e715 = given.uMist[3u];
if (_e715 > 0f) {
let _e718 = (*p_1)[1u];
let _e720 = clamp((0.5f + _e718), 0f, 1f);
let _e722 = given.uMistFrom;
if (_e722 < 0f) {
phi_9084_ = mix(1f, (1f - _e720), -(_e722));
} else {
phi_9084_ = mix(1f, _e720, _e722);
}
let _e729 = phi_9084_;
let _e730 = (*c_5);
let _e732 = given.uMist;
(*c_5) = mix(_e730, _e732.xyz, vec3(clamp((_e715 * mix(1f, (1.4f * _e729), abs(_e722))), 0f, 1f)));
}
let _e741 = (*c_5);
let _e743 = given.uEdge;
let _e744 = (*p_1);
return (_e741 * (1f - (_e743 * smoothstep(0.3f, 1.05f, length((_e744 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e630 = (*light);
(*light) = max(_e630, vec3<f32>(0f, 0f, 0f));
let _e632 = (*light);
let _e633 = (*light);
let _e637 = (*light);
(*light) = ((_e632 * (vec3<f32>(1f, 1f, 1f) + (_e633 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e637));
let _e640 = (*light);
return pow(_e640, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn liH_f(n: ptr<function, f32>) -> f32 {
let _e630 = (*n);
(*n) = fract(((_e630 * 0.1031f) + 0.37f));
let _e634 = (*n);
let _e636 = (*n);
(*n) = (_e636 * (_e634 + 33.33f));
let _e638 = (*n);
let _e639 = (*n);
let _e641 = (*n);
(*n) = (_e641 * (_e638 + _e639));
let _e643 = (*n);
return fract(_e643);
}
fn liSeg_f(p_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e632 = (*b);
let _e633 = (*a);
let _e634 = (_e632 - _e633);
let _e635 = (*p_2);
let _e636 = (*a);
let _e638 = (*p_2);
let _e639 = (*a);
return length(((_e635 - _e636) - (_e634 * clamp((dot((_e638 - _e639), _e634) / dot(_e634, _e634)), 0f, 1f))));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e635 = (*p_3);
let _e636 = floor(_e635);
let _e637 = (*p_3);
let _e638 = fract(_e637);
f = ((_e638 * _e638) * (vec2<f32>(3f, 3f) - (_e638 * 2f)));
param_5 = _e636;
let _e643 = hash21_f((&param_5));
param_6 = (_e636 + vec2<f32>(1f, 0f));
let _e645 = hash21_f((&param_6));
let _e647 = f[0u];
param_7 = (_e636 + vec2<f32>(0f, 1f));
let _e650 = hash21_f((&param_7));
param_8 = (_e636 + vec2<f32>(1f, 1f));
let _e652 = hash21_f((&param_8));
let _e653 = f[0u];
let _e656 = f[1u];
return mix(mix(_e643, _e645, _e647), mix(_e650, _e652, _e653), _e656);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e630 = (*a_1);
let _e631 = cos(_e630);
let _e632 = (*a_1);
let _e633 = sin(_e632);
return mat2x2<f32>(vec2<f32>(_e631, -(_e633)), vec2<f32>(_e633, _e631));
}
fn liDrift_f(w: ptr<function, vec2<f32>>) -> f32 {
var param_9: f32;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
param_9 = 0.55f;
let _e634 = rot_f((&param_9));
let _e635 = (*w);
let _e636 = (_e634 * _e635);
param_10 = ((_e636 * vec2<f32>(2.4f, 4.2f)) + vec2<f32>(4f, 4f));
let _e639 = noise_f((&param_10));
param_11 = ((_e636 * vec2<f32>(4f, 15f)) + (vec2<f32>(2f, 3f) * _e639));
let _e643 = noise_f((&param_11));
param_12 = ((_e636 * vec2<f32>(16f, 29f)) + vec2((3f * _e643)));
let _e651 = noise_f((&param_12));
return (((0.55f * _e639) + (0.16f * _e643)) + (0.03f * _e651));
}
fn liHue_f(k: ptr<function, i32>) -> vec3<f32> {
let _e630 = (*k);
let _e633 = given.uKind[_e630];
return ((((_e633 * _e633) * 0.9f) + (_e633 * 0.25f)) + vec3<f32>(0.05f, 0.05f, 0.05f));
}
fn liLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_8498_: f32;
var phi_8499_: f32;
var phi_8500_: f32;
let _e630 = (*k_1);
if (_e630 == 0i) {
let _e633 = given.uDrone;
phi_8500_ = _e633;
} else {
let _e634 = (*k_1);
if (_e634 == 1i) {
let _e637 = given.uPad;
phi_8499_ = _e637;
} else {
let _e638 = (*k_1);
if (_e638 == 2i) {
let _e641 = given.uTexture;
phi_8498_ = _e641;
} else {
let _e643 = given.uPhrase;
phi_8498_ = _e643;
}
let _e645 = phi_8498_;
phi_8499_ = _e645;
}
let _e647 = phi_8499_;
phi_8500_ = _e647;
}
let _e649 = phi_8500_;
return _e649;
}
fn liS_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e632 = (*x);
let _e633 = (*a_2);
let _e635 = (*b_1);
let _e636 = (*a_2);
(*x) = clamp(((_e632 - _e633) / (_e635 - _e636)), 0f, 1f);
let _e640 = (*x);
let _e641 = (*x);
let _e643 = (*x);
return ((_e640 * _e641) * (3f - (2f * _e643)));
}
fn liMark_f(w_1: ptr<function, vec2<f32>>, a_3: ptr<function, vec4<f32>>, b_2: ptr<function, vec3<f32>>, px: ptr<function, f32>, seed: ptr<function, f32>, toLamp: ptr<function, vec2<f32>>, g: ptr<function, f32>) -> vec3<f32> {
var u: vec2<f32>;
var u0_: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var phi_8686_: f32;
let _e651 = (*a_3);
let _e654 = (*b_2)[0u];
let _e656 = (*a_3)[3u];
let _e659 = (*a_3)[2u];
let _e663 = (*w_1);
let _e664 = (_e663 - (_e651.xy + (vec2<f32>(-(_e656), _e659) * _e654)));
let _e665 = (*b_2)[0u];
let _e666 = abs(_e665);
let _e667 = length(_e664);
let _e668 = (_e667 - _e666);
let _e671 = (_e664 / vec2(max(_e667, 0.001f)));
u = _e671;
let _e672 = (*b_2)[0u];
let _e674 = (*a_3)[3u];
let _e675 = (*a_3)[2u];
let _e678 = (vec2<f32>(_e674, -(_e675)) * sign(_e672));
u0_ = _e678;
let _e679 = (*b_2)[0u];
let _e683 = u0_[0u];
let _e685 = u[1u];
let _e688 = u0_[1u];
let _e690 = u[0u];
let _e695 = ((sign(_e679) * _e666) * atan2(((_e683 * _e685) - (_e688 * _e690)), dot(_e678, _e671)));
let _e697 = (*b_2)[1u];
let _e700 = (((_e695 / _e697) * 0.5f) + 0.5f);
param_13 = 0f;
param_14 = 0.2f;
param_15 = _e700;
let _e701 = liS_f((&param_13), (&param_14), (&param_15));
param_16 = 1f;
param_17 = 0.9f;
param_18 = _e700;
let _e702 = liS_f((&param_16), (&param_17), (&param_18));
let _e705 = (*seed);
param_19 = vec2<f32>((_e695 * 13f), _e705);
let _e707 = noise_f((&param_19));
if (_e668 > 0f) {
phi_8686_ = exp((-(_e668) / (0.0035f + (((0.02f * _e700) * _e700) * _e707))));
} else {
let _e716 = (*px);
phi_8686_ = exp((_e668 / (0.0012f + (0.4f * _e716))));
}
let _e722 = phi_8686_;
let _e726 = (*g);
let _e732 = (*px);
param_20 = ((1.3f * _e732) + 0.0006f);
param_21 = 0f;
param_22 = abs(((_e668 + 0.012f) - (0.004f * _e700)));
let _e736 = liS_f((&param_20), (&param_21), (&param_22));
let _e738 = (*g);
param_23 = 0.014f;
param_24 = 0f;
param_25 = abs((_e668 + 0.005f));
let _e744 = liS_f((&param_23), (&param_24), (&param_25));
let _e747 = (*g);
let _e751 = (*toLamp);
return vec3<f32>((((((_e722 * (0.2f + _e726)) * (0.5f + (0.7f * _e707))) + ((0.5f * _e736) * (0.4f + _e738))) + (((0.35f * _e744) * _e707) * _e747)) * (_e701 * _e702)), _e700, dot(_e671, _e751));
}
fn liNear_f(w_2: ptr<function, vec2<f32>>, a_4: ptr<function, vec4<f32>>, b_3: ptr<function, vec3<f32>>) -> f32 {
var phi_8685_: f32;
let _e633 = (*a_4)[3u];
let _e636 = (*a_4)[2u];
let _e637 = vec2<f32>(-(_e633), _e636);
let _e638 = (*w_2);
let _e639 = (*a_4);
let _e643 = (*b_3)[0u];
let _e645 = ((_e638 - _e639.xy) - (_e637 * _e643));
let _e646 = length(_e645);
let _e647 = (*b_3)[0u];
let _e649 = (_e646 - abs(_e647));
if (_e649 > 0f) {
phi_8685_ = _e649;
} else {
phi_8685_ = (-2.5f * _e649);
}
let _e653 = phi_8685_;
let _e654 = (*b_3)[0u];
let _e660 = (*b_3)[2u];
return (_e653 + (step((-(sign(_e654)) * dot(_e645, _e637)), (_e660 * _e646)) * 9f));
}
fn liBent_f(i: ptr<function, i32>, a_5: ptr<function, vec4<f32>>, b_4: ptr<function, vec3<f32>>) {
var e: vec2<f32>;
var param_26: f32;
var to: vec2<f32>;
var param_27: f32;
var param_28: f32;
var phi_8674_: vec2<f32>;
var phi_8677_: f32;
var phi_8673_: f32;
var phi_8670_: f32;
var phi_8684_: vec2<f32>;
let _e637 = (*i);
let _e638 = f32(_e637);
let _e641 = given.uOwn[1i];
let _e642 = max(_e641, 0f);
let _e644 = max(-(_e641), 0f);
let _e646 = (*b_4)[0u];
let _e647 = (1f / _e646);
let _e648 = (*b_4)[0u];
let _e649 = sign(_e648);
let _e650 = (*a_5);
e = _e650.zw;
let _e653 = (*b_4)[1u];
let _e654 = (*a_5);
let _e655 = _e654.xy;
if (_e642 > 0f) {
let _e660 = (_e638 - (floor((_e638 / 3f)) * 3f));
if (_e660 < 0.5f) {
phi_8674_ = vec2<f32>(-0.3f, 0.02f);
} else {
phi_8674_ = select(vec2<f32>(0.48f, -0.2f), vec2<f32>(0.33f, 0.3f), vec2((_e660 < 1.5f)));
}
let _e668 = phi_8674_;
param_26 = (_e638 + 3f);
let _e672 = liH_f((&param_26));
let _e674 = ((0.09f + (0.075f * floor((_e638 * 0.33333334f)))) + (0.02f * _e672));
phi_8677_ = _e674;
if (_e660 > 1.5f) {
phi_8677_ = (_e674 * 0.8f);
}
let _e678 = phi_8677_;
let _e681 = mix(abs(_e647), (1f / _e678), _e642);
let _e682 = (1f / _e681);
let _e685 = mix(_e653, (3.2672563f / _e681), _e642);
let _e688 = e[1u];
let _e691 = e[0u];
(*b_4) = vec3<f32>((_e649 * _e682), _e685, (cos(min(3.1415927f, (_e685 / _e682))) - 0.02f));
phi_8684_ = mix(_e655, (_e668 - (vec2<f32>(-(_e688), _e691) * (_e649 * _e678))), vec2((_e642 * _e642)));
} else {
to = vec2<f32>(0.58f, 0.8146f);
let _e704 = e;
phi_8673_ = _e649;
phi_8670_ = _e647;
if (dot(vec2<f32>(0.58f, 0.8146f), _e704) < 0f) {
let _e707 = e;
e = -(_e707);
phi_8673_ = -(_e649);
phi_8670_ = (-1f / _e646);
}
let _e712 = phi_8673_;
let _e714 = phi_8670_;
let _e715 = e;
let _e716 = vec2(_e644);
e = normalize(mix(_e715, vec2<f32>(0.58f, 0.8146f), _e716));
let _e723 = (1f / (abs(_e714) * (1f - (0.93f * _e644))));
let _e725 = to[1u];
let _e728 = to[0u];
param_27 = (_e638 + 5f);
let _e733 = liH_f((&param_27));
param_28 = (_e638 * 2.1f);
let _e739 = liH_f((&param_28));
let _e746 = mix(_e653, 1.5f, _e644);
(*b_4) = vec3<f32>((_e712 * _e723), _e746, (cos(min(3.1415927f, (_e746 / _e723))) - 0.0005f));
phi_8684_ = mix(_e655, (((vec2<f32>(-(_e725), _e728) * (((_e638 - 6f) * 0.088f) + (0.05f * (_e733 - 0.5f)))) + ((vec2<f32>(0.58f, 0.8146f) * (_e739 - 0.5f)) * 0.7f)) + vec2<f32>(0.05f, 0.12f)), _e716);
}
let _e754 = phi_8684_;
let _e755 = e;
(*a_5) = vec4<f32>(_e754.x, _e754.y, _e755.x, _e755.y);
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_346_: bool;
var phi_353_: bool;
var phi_360_: bool;
let _e631 = (*uv)[0u];
let _e632 = (_e631 < 0f);
phi_346_ = _e632;
if !(_e632) {
let _e634 = (*uv)[0u];
phi_346_ = (_e634 > 1f);
}
let _e637 = phi_346_;
phi_353_ = _e637;
if !(_e637) {
let _e640 = (*uv)[1u];
phi_353_ = (_e640 < 0f);
}
let _e643 = phi_353_;
phi_360_ = _e643;
if !(_e643) {
let _e646 = (*uv)[1u];
phi_360_ = (_e646 > 1f);
}
let _e649 = phi_360_;
if _e649 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e650 = (*uv);
let _e651 = textureSample(uMapT, uMapS, _e650);
return _e651;
}
fn liUV_f(w_3: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e631 = (*w_3)[0u];
let _e635 = (*w_3)[1u];
return vec2<f32>(((_e631 * 0.56179774f) + 0.5f), (0.5f - _e635));
}
fn liOld_f(w_4: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, to_1: ptr<function, vec2<f32>>, gap: ptr<function, f32>, px_1: ptr<function, f32>) -> f32 {
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
let _e642 = (*w_4);
let _e643 = (*c_6);
let _e644 = (_e642 - _e643);
let _e645 = length(_e644);
let _e646 = (*gap);
let _e648 = floor((_e645 / _e646));
let _e650 = (*c_6)[0u];
param_29 = (_e648 + (_e650 * 31f));
let _e653 = liH_f((&param_29));
let _e654 = (*gap);
let _e661 = (*gap);
param_30 = ((_e648 * 1.7f) + 3f);
let _e665 = liH_f((&param_30));
let _e667 = (*to_1)[1u];
let _e670 = (*to_1)[0u];
let _e678 = (*px_1);
param_31 = (1.3f * _e678);
param_32 = 0f;
param_33 = (abs(((fract((_e645 / _e654)) - 0.15f) - (0.7f * _e653))) * _e661);
let _e680 = liS_f((&param_31), (&param_32), (&param_33));
param_34 = ((0.3f * _e653) + 0.05f);
param_35 = 0f;
param_36 = abs(((dot(_e644, vec2<f32>(-(_e667), _e670)) / max(_e645, 0.001f)) - (1.3f * (_e665 - 0.5f))));
let _e684 = liS_f((&param_34), (&param_35), (&param_36));
let _e686 = (*to_1);
return ((((_e680 * _e684) * step(0f, dot(_e644, _e686))) * _e653) * _e665);
}
fn liDepth_f(c_7: ptr<function, vec3<f32>>, z: ptr<function, f32>) -> vec3<f32> {
let _e631 = liFar;
let _e632 = (*c_7);
let _e633 = (*z);
let _e639 = (*z);
let _e641 = liAb;
return (mix(_e631, _e632, vec3(exp((_e633 * -1.1f)))) * exp((_e641 * -(_e639))));
}
fn liStuff_f(c_8: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>, light_1: ptr<function, f32>) -> vec3<f32> {
let _e632 = liL;
let _e634 = given.uCue;
let _e636 = (*light_1);
(*light_1) = (_e636 + (0.3f * _e634));
let _e638 = (*c_8);
let _e639 = (*hue);
let _e640 = (*hue);
let _e642 = (*light_1);
let _e646 = (*hue);
(*c_8) = mix(_e638, (((_e639 * _e640) * (0.12f + (1.5f * _e642))) + (_e646 * 0.08f)), vec3((_e632 * 0.93f)));
let _e652 = (*c_8);
let _e653 = (*hue);
let _e654 = (*light_1);
let _e658 = (*light_1);
let _e662 = liD;
(*c_8) = mix(_e652, ((_e653 * (0.2f + (0.85f * _e654))) + vec3((0.1f * _e658))), vec3(((_e662 * 0.75f) * (1f - _e632))));
let _e668 = (*c_8);
let _e669 = (*hue);
let _e670 = (*light_1);
let _e676 = liW;
return mix(_e668, ((_e669 * (0.05f + (0.35f * _e670))) * mix(0.6f, 2.4f, _e632)), vec3((_e676 * 0.92f)));
}
fn liForm_f(q_1: ptr<function, vec2<f32>>, a_6: ptr<function, f32>, seed_1: ptr<function, f32>) -> vec2<f32> {
var o: vec2<f32>;
var r_1: vec2<f32>;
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
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
let _e650 = liL;
let _e651 = liT;
let _e652 = (*q_1);
let _e653 = length(_e652);
o = vec2<f32>(_e653, 0f);
let _e655 = (*a_6);
param_37 = _e655;
let _e656 = rot_f((&param_37));
let _e657 = (*q_1);
r_1 = (_e656 * _e657);
if (_e650 > 0f) {
let _e661 = r_1[1u];
let _e663 = r_1[0u];
let _e664 = r_1[0u];
let _e668 = (*seed_1);
let _e675 = r_1[0u];
let _e678 = clamp((0.5f + (_e675 * 0.4f)), 0f, 1f);
let _e688 = r_1[0u];
let _e690 = abs((_e661 + (((0.22f * ((_e663 * _e664) - 0.3f)) * (fract((_e668 * 7.1f)) - 0.5f)) * 2f)));
let _e699 = r_1[0u];
let _e704 = r_1[0u];
let _e710 = o[0u];
o[0u] = mix(_e710, min(max((_e690 / ((0.03f + ((0.62f * pow(((4f * _e678) * (1f - _e678)), 0.8f)) * (1.15f - (0.5f * _e678)))) + (0.06f * abs((fract(((_e688 * 5f) - (_e690 * 2f))) - 0.5f))))), (abs(_e699) * 0.8f)), max((_e690 * 28.571428f), (abs((_e704 + 1.3f)) * 2.5f))), _e650);
param_38 = 0.06f;
param_39 = 0f;
param_40 = _e690;
let _e713 = liS_f((&param_38), (&param_39), (&param_40));
let _e714 = r_1[0u];
param_41 = 0.35f;
param_42 = 0f;
param_43 = (abs((fract(((_e714 * 4f) - (_e690 * 3f))) - 0.5f)) * 2f);
let _e722 = liS_f((&param_41), (&param_42), (&param_43));
o[1u] = (_e650 * max(_e713, (0.6f * _e722)));
}
if (_e651 > 0f) {
let _e729 = r_1[1u];
let _e731 = r_1[0u];
let _e733 = atan2(_e729, (_e731 + 0.00001f));
let _e740 = (1f - (abs((fract((_e733 * 0.9549296f)) - 0.5f)) * 2f));
let _e743 = ((_e740 * 0.5235988f) * _e653);
param_44 = 1.1f;
param_45 = 0f;
param_46 = _e653;
let _e745 = liS_f((&param_44), (&param_45), (&param_46));
let _e753 = abs((fract(((_e653 * 4.9500003f) - (_e743 * 3f))) - 0.5f));
param_47 = 1.2f;
param_48 = 0.25f;
param_49 = _e653;
let _e755 = liS_f((&param_47), (&param_48), (&param_49));
let _e757 = (_e743 / (0.055f + (0.05f * _e745)));
let _e766 = o[0u];
o[0u] = mix(_e766, max((min(_e757, max((_e743 / max((0.36f * _e755), 0.02f)), (0.45f + (_e753 * 2.6f)))) * 0.85f), (_e653 * 0.7692308f)), _e651);
param_50 = 0.6f;
param_51 = 0f;
param_52 = _e757;
let _e770 = liS_f((&param_50), (&param_51), (&param_52));
o[1u] = (_e651 * _e770);
}
let _e773 = o;
return _e773;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_53: vec2<f32>;
var param_54: vec2<f32>;
let _e632 = (*p_4);
param_53 = _e632;
let _e633 = hash21_f((&param_53));
let _e634 = (*p_4);
param_54 = ((_e634 + vec2(_e633)) + vec2<f32>(17.3f, 17.3f));
let _e638 = hash21_f((&param_54));
return vec2<f32>(_e633, _e638);
}
fn liMany_f(col: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, much: ptr<function, f32>) -> vec3<f32> {
var param_55: f32;
var h_1: vec2<f32>;
var param_56: vec2<f32>;
var pc: vec4<f32>;
var param_57: f32;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: i32;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var fo: vec2<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: i32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: f32;
var phi_8535_: i32;
var phi_8536_: vec2<f32>;
var phi_8538_: f32;
let _e664 = liL;
let _e667 = (0.115f * (1f + (0.75f * _e664)));
phi_8535_ = 0i;
loop {
let _e669 = phi_8535_;
if (_e669 < 4i) {
let _e671 = f32(_e669);
let _e672 = liDeep;
let _e676 = ((_e672 * 0.62f) * (1f - (_e671 * 0.32258067f)));
param_55 = 0.3f;
let _e678 = rot_f((&param_55));
let _e679 = liVP;
let _e680 = liCam;
let _e682 = (*p_5);
let _e683 = liVP;
let _e685 = (_e676 + 1.01f);
let _e690 = ((_e678 * ((_e679 + _e680) + ((_e682 - _e683) * _e685))) / vec2(_e667));
let _e691 = floor(_e690);
param_56 = (_e691 + vec2<f32>(3f, 3f));
let _e693 = hash22_f((&param_56));
h_1 = _e693;
param_57 = 0.3f;
let _e694 = rot_f((&param_57));
param_58 = ((transpose(_e694) * (_e691 + vec2<f32>(0.5f, 0.5f))) * _e667);
let _e699 = liUV_f((&param_58));
param_59 = clamp(_e699, vec2<f32>(0.03f, 0.03f), vec2<f32>(0.97f, 0.97f));
let _e701 = piece_f((&param_59));
pc = _e701;
let _e703 = pc[3u];
let _e706 = clamp((0.25f + (0.9f * _e703)), 0f, 1f);
param_60 = _e669;
let _e707 = liLv_f((&param_60));
let _e709 = h_1[0u];
param_61 = ((_e709 * 91f) + _e671);
let _e712 = liH_f((&param_61));
let _e714 = h_1[1u];
let _e716 = h_1[1u];
let _e722 = (0.35f * _e706);
let _e728 = (*much);
let _e730 = liL;
let _e731 = liT;
let _e737 = (*much);
let _e740 = h_1[0u];
let _e742 = (min((((((0.14f + ((0.24f * _e714) * _e716)) * (0.75f + (0.25f * _e712))) * ((0.75f + _e722) + ((0.15f * _e707) * _e706))) * _e728) * (1f + (0.35f * (_e730 + _e731)))), 0.44f) * step((0.32f - (0.25f * _e737)), _e740));
if (_e742 > 0.02f) {
param_62 = (_e691 + vec2((_e671 * 0.31f)));
let _e750 = hash22_f((&param_62));
let _e756 = (((fract(_e690) - vec2<f32>(0.5f, 0.5f)) - (((_e750 - vec2<f32>(0.5f, 0.5f)) * (0.46f - _e742)) * 1.6f)) / vec2(_e742));
let _e757 = liL;
let _e758 = liT;
phi_8536_ = _e756;
if ((_e757 + _e758) == 0f) {
let _e761 = (_e756 * 1.7f);
param_63 = (_e761 + (_e693 * 60f));
let _e764 = noise_f((&param_63));
param_64 = (_e761 - (_e693 * 40f));
let _e767 = noise_f((&param_64));
phi_8536_ = (_e756 + ((vec2<f32>(_e764, _e767) - vec2<f32>(0.5f, 0.5f)) * 0.16f));
}
let _e773 = phi_8536_;
let _e774 = liL;
let _e775 = liT;
let _e780 = h_1[1u];
param_65 = (_e773 * (1f + (0.35f * (_e774 + _e775))));
param_66 = ((_e780 * 6.2831855f) + (_e671 * 1.3f));
param_67 = _e712;
let _e784 = liForm_f((&param_65), (&param_66), (&param_67));
fo = _e784;
let _e785 = liPx;
let _e789 = (((1.6f * _e785) * _e685) / (_e667 * _e742));
param_68 = (1f + _e789);
param_69 = (1f - _e789);
let _e793 = fo[0u];
param_70 = _e793;
let _e794 = liS_f((&param_68), (&param_69), (&param_70));
let _e798 = given.uCue;
let _e805 = given.uEnergy;
let _e814 = given.uBands[((_e669 * 2i) + 1i)];
let _e817 = ((((0.25f + _e722) + (0.4f * _e798)) + ((_e707 * (0.2f + (0.7f * _e706))) * (0.45f + (0.55f * _e805)))) + ((0.3f * _e814) * _e706));
let _e819 = fo[0u];
param_71 = (0.16f + _e789);
param_72 = 0f;
param_73 = abs((_e819 - 0.9f));
let _e822 = liS_f((&param_71), (&param_72), (&param_73));
param_74 = ((_e773 * 3.2f) + (_e693 * 50f));
let _e826 = noise_f((&param_74));
let _e835 = (_e822 * 0.4f);
let _e838 = fo[1u];
let _e840 = (((((0.3f + (0.75f * _e817)) * (0.7f + (0.4f * dot(_e773, vec2<f32>(0.62f, 0.78f))))) * (0.7f + (0.5f * _e826))) + _e835) + (_e838 * 0.35f));
param_75 = _e669;
let _e841 = liHue_f((&param_75));
let _e843 = pc[3u];
let _e847 = pc[3u];
let _e852 = mix(_e841, (_e701.xyz / vec3(max(_e843, 0.05f))), vec3((0.5f * clamp((_e847 * 2f), 0f, 1f))));
param_76 = 1.25f;
param_77 = 0.7f;
param_78 = length((_e773 + vec2<f32>(0.2f, 0.28f)));
let _e855 = liS_f((&param_76), (&param_77), (&param_78));
let _e858 = (*col);
(*col) = (_e858 * (1f - (0.4f * _e855)));
let _e866 = (*col);
param_79 = ((mix(vec3<f32>(0.86f, 0.97f, 1f), (_e852 * 1.6f), vec3((0.35f * _e707))) * _e840) * 1.5f);
param_80 = _e852;
param_81 = _e840;
let _e867 = liStuff_f((&param_79), (&param_80), (&param_81));
let _e870 = given.uOwn[6i];
if (_e870 < 0f) {
phi_8538_ = (1f + (_e870 * (0.85f - (0.7f * _e822))));
} else {
phi_8538_ = 1f;
}
let _e877 = phi_8538_;
param_82 = (_e867 * _e877);
param_83 = (_e676 + 0.01f);
let _e879 = liDepth_f((&param_82), (&param_83));
(*col) = mix(_e866, _e879, vec3((_e794 * clamp(((0.35f + (0.5f * _e817)) + _e835), 0f, 1f))));
}
continue;
} else {
break;
}
continuing {
phi_8535_ = (_e669 + 1i);
}
}
let _e888 = (*col);
return _e888;
}
fn liBlocks_f(x_1: ptr<function, vec2<f32>>, v: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_84: vec2<f32>;
var o_1: vec3<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var phi_8510_: vec2<f32>;
var phi_8504_: vec2<f32>;
var phi_8501_: i32;
var phi_8518_: f32;
var phi_8517_: f32;
var phi_8515_: i32;
var phi_8528_: vec2<f32>;
var phi_8520_: vec2<f32>;
var phi_8534_: f32;
var phi_8529_: vec2<f32>;
var phi_8521_: vec2<f32>;
var phi_8502_: i32;
var phi_8505_: i32;
var local: vec2<f32>;
var local_1: vec2<f32>;
var local_2: vec2<f32>;
var phi_699_: bool;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
var local_5: vec2<f32>;
var local_6: f32;
var local_7: f32;
var local_8: vec2<f32>;
var local_9: vec2<f32>;
let _e635 = (*x_1);
let _e636 = floor(_e635);
let _e637 = (*x_1);
let _e638 = (_e637 - _e636);
phi_8510_ = vec2<f32>(0f, 0f);
phi_8504_ = vec2<f32>(0f, 0f);
phi_8501_ = -1i;
phi_8518_ = 9f;
loop {
let _e640 = phi_8510_;
let _e642 = phi_8504_;
let _e644 = phi_8501_;
let _e646 = phi_8518_;
local = _e642;
local_1 = _e640;
local_2 = _e640;
local_3 = _e642;
if (_e644 <= 1i) {
phi_8517_ = _e646;
phi_8515_ = -1i;
phi_8528_ = _e640;
phi_8520_ = _e642;
loop {
let _e649 = phi_8517_;
let _e651 = phi_8515_;
let _e653 = phi_8528_;
let _e655 = phi_8520_;
local_4 = _e653;
local_5 = _e655;
local_6 = _e649;
if (_e651 <= 1i) {
let _e659 = vec2<f32>(f32(_e651), f32(_e644));
param_84 = (_e636 + _e659);
let _e662 = hash22_f((&param_84));
let _e666 = (((_e659 + vec2<f32>(0.5f, 0.5f)) + ((_e662 - vec2<f32>(0.5f, 0.5f)) * 0.75f)) - _e638);
let _e667 = dot(_e666, _e666);
phi_8534_ = _e649;
phi_8529_ = _e653;
phi_8521_ = _e655;
if (_e667 < _e649) {
phi_8534_ = _e667;
phi_8529_ = _e666;
phi_8521_ = _e659;
}
let _e670 = phi_8534_;
let _e672 = phi_8529_;
let _e674 = phi_8521_;
local_7 = _e670;
local_8 = _e672;
local_9 = _e674;
continue;
} else {
break;
}
continuing {
let _e751 = local_7;
phi_8517_ = _e751;
phi_8515_ = (_e651 + 1i);
let _e755 = local_8;
phi_8528_ = _e755;
let _e758 = local_9;
phi_8520_ = _e758;
}
}
continue;
} else {
break;
}
continuing {
let _e741 = local_4;
phi_8510_ = _e741;
let _e744 = local_5;
phi_8504_ = _e744;
phi_8501_ = (_e644 + 1i);
let _e748 = local_6;
phi_8518_ = _e748;
}
}
o_1 = vec3<f32>(9f, 9f, 0f);
phi_8502_ = -2i;
loop {
let _e678 = phi_8502_;
if (_e678 <= 2i) {
phi_8505_ = -2i;
loop {
let _e681 = phi_8505_;
if (_e681 <= 2i) {
let _e687 = local;
let _e688 = (_e687 + vec2<f32>(f32(_e681), f32(_e678)));
param_85 = (_e636 + _e688);
let _e691 = hash22_f((&param_85));
let _e695 = (((_e688 + vec2<f32>(0.5f, 0.5f)) + ((_e691 - vec2<f32>(0.5f, 0.5f)) * 0.75f)) - _e638);
let _e697 = local_1;
let _e698 = (_e695 - _e697);
let _e699 = length(_e698);
if (_e699 > 0.001f) {
let _e702 = (_e698 / vec2(_e699));
let _e704 = local_2;
let _e707 = dot(((_e704 + _e695) * 0.5f), _e702);
let _e708 = (*v);
let _e709 = dot(_e708, _e702);
let _e711 = o_1[0u];
o_1[0u] = min(_e711, _e707);
let _e713 = (_e709 > 0.001f);
phi_699_ = _e713;
if _e713 {
let _e716 = o_1[1u];
phi_699_ = ((_e707 / _e709) < _e716);
}
let _e719 = phi_699_;
if _e719 {
let _e720 = (_e707 / _e709);
let _e723 = (0.5f + (0.5f * dot(_e702, vec2<f32>(0.7f, 0.714f))));
o_1[1u] = _e720;
o_1[2u] = _e723;
}
}
continue;
} else {
break;
}
continuing {
phi_8505_ = (_e681 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_8502_ = (_e678 + 1i);
}
}
let _e729 = o_1;
let _e731 = local_3;
param_86 = ((_e636 + _e731) + vec2<f32>(7.7f, 7.7f));
let _e734 = hash21_f((&param_86));
return vec4<f32>(_e729.x, _e729.y, _e729.z, _e734);
}
fn liSkate_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var p0_: vec2<f32>;
var w_5: vec2<f32>;
var shift: vec2<f32>;
var pl: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var lampP: vec2<f32>;
var tl: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var bl: vec4<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: f32;
var pc_1: vec4<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var best: vec2<f32>;
var who: vec2<i32>;
var param_144: i32;
var param_145: vec4<f32>;
var param_146: vec3<f32>;
var param_147: vec2<f32>;
var param_148: vec4<f32>;
var param_149: vec3<f32>;
var param_150: i32;
var param_151: vec4<f32>;
var param_152: vec3<f32>;
var st: vec3<f32>;
var param_153: vec2<f32>;
var param_154: vec4<f32>;
var param_155: vec3<f32>;
var param_156: f32;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: f32;
var param_160: i32;
var param_161: i32;
var v_1: vec2<f32>;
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
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: i32;
var param_184: i32;
var param_185: i32;
var param_186: vec2<f32>;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: i32;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: i32;
var param_198: i32;
var param_199: i32;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var dp: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: i32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: i32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var q_2: vec2<f32>;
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
var param_254: vec2<f32>;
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
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var phi_8993_: f32;
var phi_8687_: f32;
var phi_8688_: f32;
var phi_8690_: vec3<f32>;
var phi_8689_: vec3<f32>;
var phi_8902_: i32;
var phi_8691_: vec3<f32>;
var phi_8848_: vec3<f32>;
var phi_8789_: f32;
var phi_8696_: f32;
var phi_8697_: f32;
var phi_8699_: f32;
var phi_8700_: f32;
var phi_8701_: i32;
var phi_8761_: vec3<f32>;
var phi_8748_: f32;
var phi_5872_: bool;
var phi_8703_: f32;
var phi_8705_: vec2<f32>;
var phi_8707_: vec2<f32>;
var phi_8708_: i32;
var phi_8771_: vec3<f32>;
var phi_8770_: vec4<f32>;
var phi_8773_: f32;
var phi_8755_: vec3<f32>;
var phi_8742_: f32;
var phi_8709_: i32;
var phi_8713_: i32;
var phi_8715_: f32;
var phi_8717_: vec3<f32>;
var phi_8716_: vec4<f32>;
var phi_8731_: f32;
var phi_9075_: vec3<f32>;
var phi_8777_: f32;
var local_10: f32;
var phi_8809_: f32;
var phi_8867_: f32;
var phi_8811_: f32;
var local_11: vec3<f32>;
var phi_8933_: vec3<f32>;
var phi_8927_: vec3<f32>;
var phi_8874_: vec3<f32>;
var phi_8878_: vec3<f32>;
var phi_8923_: vec3<f32>;
var phi_8890_: f32;
var phi_8930_: f32;
var phi_8924_: vec3<f32>;
var phi_6890_: bool;
var phi_8936_: f32;
var phi_9017_: vec3<f32>;
var phi_9015_: vec3<f32>;
var phi_9019_: vec3<f32>;
var phi_7463_: bool;
var phi_7473_: bool;
var phi_9020_: bool;
var phi_9038_: f32;
var phi_9039_: i32;
var phi_9047_: vec3<f32>;
var phi_9046_: vec3<f32>;
var phi_9040_: i32;
var phi_9042_: f32;
var phi_9043_: f32;
var phi_9079_: vec3<f32>;
var phi_9051_: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
let _e851 = (*p_6);
p0_ = _e851;
let _e853 = given.uTravel;
let _e861 = (*p_6);
(*p_6) = (_e861 + vec2<f32>((0.018f * sin((_e853 * 0.019f))), (0.012f * sin((_e853 * 0.013f)))));
let _e864 = (*p_6)[1u];
let _e868 = (1f / (1.1f - (0.85f * min(_e864, 1.1f))));
let _e870 = (*p_6)[0u];
let _e871 = (*p_6)[1u];
w_5 = (vec2<f32>(_e870, (1.5f * _e871)) * _e868);
let _e877 = given.uOwn[5i];
let _e878 = max(_e877, 0f);
let _e880 = max(-(_e877), 0f);
let _e881 = mix(1.1f, 0.3f, _e878);
let _e882 = mix(0.85f, 1.6f, _e878);
let _e883 = mix(1f, 0.42f, _e878);
let _e884 = mix(1.5f, 3.4f, _e878);
shift = vec2<f32>(0f, 0f);
let _e885 = (*p_6);
pl = _e885;
let _e886 = (_e878 > 0f);
phi_8993_ = 1f;
phi_8687_ = _e868;
if _e886 {
let _e887 = (*p_6)[1u];
let _e889 = (_e881 - (_e882 * _e887));
param_87 = 0.035f;
param_88 = 0.05f;
param_89 = _e889;
let _e890 = liS_f((&param_87), (&param_88), (&param_89));
let _e892 = (_e883 / max(_e889, 0.04f));
let _e893 = (*p_6)[0u];
let _e894 = (*p_6)[1u];
w_5 = (vec2<f32>(_e893, (_e884 * _e894)) * _e892);
let _e902 = ((0.156f * _e881) / ((_e884 * _e883) + (0.156f * _e882)));
shift = vec2<f32>((((0.255f / _e883) * (_e881 - (_e882 * _e902))) - 0.25771776f), (_e902 - 0.10510842f));
phi_8993_ = _e890;
phi_8687_ = _e892;
}
let _e911 = phi_8993_;
let _e913 = phi_8687_;
phi_8688_ = _e913;
if (_e880 > 0f) {
let _e915 = w_5;
let _e916 = (*p_6);
w_5 = mix(_e915, (_e916 * 1.12f), vec2(_e880));
phi_8688_ = mix(_e913, 1.12f, _e880);
}
let _e922 = phi_8688_;
let _e923 = liPx;
let _e924 = (_e923 * _e922);
let _e925 = (_e924 * 1.25f);
let _e926 = shift;
let _e927 = (vec2<f32>(0.2f, 0.275f) + _e926);
lampP = _e927;
let _e928 = w_5;
tl = (vec2<f32>(0.2f, 0.17f) - _e928);
let _e932 = given.uOwn[6i];
let _e935 = (4f + (3.5f * min(_e932, 0f)));
let _e937 = shift[1u];
let _e942 = ((_e935 * (_e881 - (_e882 * (_e937 + 0.105f)))) / _e883);
let _e943 = (_e932 < 0f);
if _e943 {
let _e945 = tl[0u];
let _e946 = (0.5f * _e935);
let _e947 = (_e945 + _e946);
tl[0u] = ((_e947 - (floor((_e947 / _e935)) * _e935)) - _e946);
let _e954 = lampP[0u];
let _e955 = (*p_6)[0u];
let _e956 = lampP[0u];
let _e958 = (0.5f * _e942);
let _e959 = ((_e955 - _e956) + _e958);
pl[0u] = ((_e954 + (_e959 - (floor((_e959 / _e942)) * _e942))) - _e958);
}
let _e967 = tl;
let _e968 = dot(_e967, _e967);
let _e972 = given.uLevel;
let _e973 = (0.4f * _e972);
let _e976 = given.uCue;
let _e980 = given.uSpace;
let _e983 = (1f + (_e968 * mix(9f, 4.5f, _e980)));
let _e984 = (1f / _e983);
let _e985 = max(_e932, 0f);
let _e986 = (1f - _e985);
let _e987 = liW;
let _e991 = (((0.6f + _e973) + (0.9f * _e976)) * (_e986 * (1f - (0.8f * _e987))));
let _e995 = (_e991 * ((_e984 * _e984) + (0.06f / _e983)));
let _e997 = given.uTone;
let _e999 = mix(vec3<f32>(1.9f, 0.8f, 0.24f), vec3<f32>(1.7f, 1.05f, 0.55f), vec3(_e997));
let _e1001 = (vec3<f32>(0.2f, 0.27f, 0.4f) * (0.75f + _e973));
let _e1002 = w_5;
param_90 = ((_e1002 * 1.6f) + vec2<f32>(3f, 3f));
let _e1005 = noise_f((&param_90));
param_91 = 0.5f;
let _e1006 = rot_f((&param_91));
let _e1007 = w_5;
param_92 = (((_e1006 * _e1007) * vec2<f32>(3f, 8f)) + vec2<f32>(1f, 1f));
let _e1011 = noise_f((&param_92));
param_93 = 0.3f;
param_94 = 0.75f;
param_95 = ((0.6f * _e1005) + (0.4f * _e1011));
let _e1015 = liS_f((&param_93), (&param_94), (&param_95));
let _e1016 = vec3(_e1015);
param_96 = -0.15f;
param_97 = 0.6f;
let _e1018 = (*p_6)[1u];
param_98 = _e1018;
let _e1019 = liS_f((&param_96), (&param_97), (&param_98));
param_99 = 0.9f;
param_100 = -0.6f;
let _e1021 = (*p_6)[0u];
param_101 = _e1021;
let _e1022 = liS_f((&param_99), (&param_100), (&param_101));
let _e1031 = (_e999 * _e995);
let _e1035 = ((mix(vec3<f32>(0.006f, 0.012f, 0.018f), vec3<f32>(0.04f, 0.056f, 0.075f), _e1016) + (((((vec3<f32>(0.05f, 0.07f, 0.11f) + ((vec3<f32>(0.14f, 0.07f, 0.07f) * _e1019) * _e1022)) * _e1019) * _e1019) * 1.6f) * (0.7f + _e973))) + (_e1031 * (0.012f + (0.075f * _e1015))));
let _e1038 = given.uOwn[3i];
phi_8690_ = _e1001;
phi_8689_ = _e1035;
if (_e1038 != 0f) {
let _e1042 = given.uKind[0i];
let _e1049 = given.uKind[1i];
let _e1058 = given.uKind[2i];
let _e1061 = w_5;
param_102 = ((_e1061 * 1.1f) + vec2<f32>(9f, 9f));
let _e1064 = noise_f((&param_102));
param_103 = 0.55f;
param_104 = 0.85f;
param_105 = _e1064;
let _e1065 = liS_f((&param_103), (&param_104), (&param_105));
let _e1068 = given.uTexture;
let _e1078 = liD;
let _e1081 = liW;
let _e1086 = given.uKind[3i];
let _e1092 = liD;
phi_8690_ = mix(_e1001, (((_e1086 * 0.55f) + vec3<f32>(0.06f, 0.06f, 0.06f)) * (0.6f + (0.6f * _e972))), vec3(_e1092));
phi_8689_ = mix(mix(_e1035, (((((_e1042 * _e1042) * (0.05f + (0.22f * _e1015))) + (((_e1049 * _e1049) * _e1019) * (0.25f + (0.5f * _e972)))) + ((((_e1058 * _e1058) * 0.22f) * _e1065) * (0.4f + _e1068))) + (_e1031 * 0.06f)), vec3(_e1078)), (mix(vec3<f32>(0.62f, 0.74f, 0.82f), vec3<f32>(1.05f, 1.1f, 1.1f), _e1016) * (0.8f + (0.25f * _e972))), vec3(_e1081));
}
let _e1096 = phi_8690_;
let _e1098 = phi_8689_;
bl = vec4<f32>(9f, 9f, 9f, 9f);
let _e1101 = given.uOwn[2i];
let _e1102 = (_e1101 > 0f);
phi_8902_ = 0i;
phi_8691_ = _e1098;
if _e1102 {
param_106 = 0.4f;
let _e1103 = rot_f((&param_106));
let _e1104 = w_5;
param_107 = (_e1104 * 4f);
let _e1106 = noise_f((&param_107));
let _e1107 = w_5;
param_108 = ((_e1107 * 4f) + vec2<f32>(9f, 9f));
let _e1110 = noise_f((&param_108));
param_109 = (((_e1103 * (_e1104 + ((vec2<f32>(_e1106, _e1110) - vec2<f32>(0.5f, 0.5f)) * 0.05f))) * 2.1f) + vec2<f32>(3f, 3f));
param_110 = vec2<f32>(1f, 0.4f);
let _e1118 = liBlocks_f((&param_109), (&param_110));
bl = _e1118;
let _e1120 = bl[3u];
let _e1124 = bl[3u];
let _e1131 = bl[3u];
let _e1133 = bl[3u];
phi_8902_ = i32((_e1120 * 3.99f));
phi_8691_ = ((_e1098 * (1f + ((_e1101 * 1.3f) * (_e1124 - 0.5f)))) + ((((_e1096 * _e1101) * 0.22f) * _e1131) * _e1133));
}
let _e1137 = phi_8902_;
let _e1139 = phi_8691_;
let _e1140 = (_e1101 < 0f);
phi_8848_ = _e1139;
if _e1140 {
liVP = vec2<f32>(0.1f, -2.4f);
liFar = mix(_e1139, vec3<f32>(0.03f, 0.05f, 0.06f), vec3<f32>(0.5f, 0.5f, 0.5f));
liAb = vec3<f32>(1.4f, 0.8f, 0.7f);
liDeep = 0.25f;
liCam = vec2<f32>(0f, 0f);
let _e1142 = liPx;
let _e1143 = liPx;
liPx = (_e1143 * _e922);
let _e1145 = w_5;
param_111 = _e1139;
param_112 = (_e1145 * 0.8f);
param_113 = -(_e1101);
let _e1148 = liMany_f((&param_111), (&param_112), (&param_113));
liPx = _e1142;
phi_8848_ = _e1148;
}
let _e1150 = phi_8848_;
param_114 = 0.35f;
let _e1151 = rot_f((&param_114));
let _e1152 = w_5;
let _e1153 = (_e1151 * _e1152);
param_115 = (_e1152 * 270f);
let _e1155 = noise_f((&param_115));
let _e1156 = w_5;
param_116 = (_e1156 * 70f);
let _e1158 = noise_f((&param_116));
phi_8789_ = _e1158;
phi_8696_ = _e1155;
if _e886 {
param_117 = 0.6f;
param_118 = 2.2f;
param_119 = _e922;
let _e1159 = liS_f((&param_117), (&param_118), (&param_119));
let _e1160 = (_e878 * _e1159);
phi_8789_ = mix(_e1158, 0.5f, _e1160);
phi_8696_ = mix(_e1155, 0.4f, _e1160);
}
let _e1164 = phi_8789_;
let _e1166 = phi_8696_;
param_120 = ((_e1153 * vec2<f32>(1.8f, 6f)) + vec2<f32>(8f, 8f));
let _e1169 = noise_f((&param_120));
param_121 = (_e1153 * vec2<f32>(9f, 40f));
let _e1172 = noise_f((&param_121));
param_122 = 0.52f;
param_123 = 0.8f;
param_124 = (((0.55f * _e1169) + (0.3f * _e1172)) + (0.15f * _e1166));
let _e1177 = liS_f((&param_122), (&param_123), (&param_124));
let _e1180 = given.uTexture;
let _e1184 = w_5;
param_125 = _e1184;
param_126 = vec2<f32>(-1.6f, -0.7f);
param_127 = vec2<f32>(0.9f, 0.44f);
param_128 = 0.021f;
param_129 = _e925;
let _e1185 = liOld_f((&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
let _e1186 = w_5;
param_130 = _e1186;
param_131 = vec2<f32>(0.5f, 2.4f);
param_132 = vec2<f32>(-0.1f, -0.99f);
param_133 = 0.034f;
param_134 = _e925;
let _e1187 = liOld_f((&param_130), (&param_131), (&param_132), (&param_133), (&param_134));
let _e1189 = w_5;
param_135 = _e1189;
param_136 = vec2<f32>(0.15f, -1.7f);
param_137 = vec2<f32>(0f, 1f);
param_138 = 0.027f;
param_139 = _e925;
let _e1190 = liOld_f((&param_135), (&param_136), (&param_137), (&param_138), (&param_139));
if _e1140 {
phi_8697_ = _e1101;
} else {
phi_8697_ = 0f;
}
let _e1195 = phi_8697_;
let _e1197 = ((((0.3f * _e1177) * (0.7f + (0.5f * _e1180))) + (0.5f * ((_e1185 + _e1187) + _e1190))) * (1f + _e1195));
let _e1200 = given.uOwn[4i];
phi_8699_ = _e1197;
if (_e1200 < 0f) {
phi_8699_ = (_e1197 * (1f + (0.9f * _e1200)));
}
let _e1206 = phi_8699_;
let _e1209 = given.uOwn[0i];
let _e1210 = (_e1209 < 0f);
phi_8700_ = _e1206;
if _e1210 {
phi_8700_ = (_e1206 * (1f + (0.6f * _e1209)));
}
let _e1215 = phi_8700_;
let _e1216 = tl;
let _e1218 = (_e1216 / vec2((sqrt(_e968) + 0.001f)));
param_140 = _e851;
let _e1219 = liUV_f((&param_140));
param_141 = clamp(_e1219, vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e1221 = piece_f((&param_141));
pc_1 = _e1221;
phi_8701_ = 0i;
phi_8761_ = vec3<f32>(0f, 0f, 0f);
phi_8748_ = _e1215;
loop {
let _e1223 = phi_8701_;
let _e1225 = phi_8761_;
let _e1227 = phi_8748_;
local_10 = _e1227;
local_16 = _e1227;
local_11 = _e1225;
local_17 = _e1225;
if (_e1223 < 2i) {
let _e1229 = (_e1223 == 1i);
phi_5872_ = _e1229;
if _e1229 {
phi_5872_ = (_e1209 <= 0f);
}
let _e1232 = phi_5872_;
if _e1232 {
break;
}
if _e1229 {
phi_8703_ = _e1209;
} else {
phi_8703_ = 1f;
}
let _e1234 = phi_8703_;
if _e1229 {
param_142 = 2.2f;
let _e1235 = rot_f((&param_142));
let _e1236 = w_5;
phi_8705_ = (((_e1235 * _e1236) * 1.35f) + vec2<f32>(0.25f, -0.2f));
} else {
let _e1240 = w_5;
phi_8705_ = _e1240;
}
let _e1242 = phi_8705_;
if _e1229 {
param_143 = 2.2f;
let _e1243 = rot_f((&param_143));
phi_8707_ = (_e1243 * _e1218);
} else {
phi_8707_ = _e1218;
}
let _e1246 = phi_8707_;
best = vec2<f32>(9f, 9f);
who = vec2<i32>(0i, 0i);
phi_8708_ = 0i;
loop {
let _e1248 = phi_8708_;
if (_e1248 < 14i) {
let _e1251 = table_0[_e1248];
let _e1253 = table_1[_e1248];
let _e1256 = given.uOwn[1i];
phi_8771_ = _e1253;
phi_8770_ = _e1251;
if (_e1256 != 0f) {
param_144 = _e1248;
param_145 = _e1251;
param_146 = _e1253;
liBent_f((&param_144), (&param_145), (&param_146));
let _e1258 = param_145;
let _e1259 = param_146;
phi_8771_ = _e1259;
phi_8770_ = _e1258;
}
let _e1261 = phi_8771_;
let _e1263 = phi_8770_;
param_147 = _e1242;
param_148 = _e1263;
param_149 = _e1261;
let _e1264 = liNear_f((&param_147), (&param_148), (&param_149));
phi_8773_ = _e1264;
if (((_e1210 && (_e1248 != 0i)) && (_e1248 != 6i)) && (_e1248 != 9i)) {
phi_8773_ = (_e1264 + select(0f, 9f, (_e1209 < -0.98f)));
}
let _e1275 = phi_8773_;
let _e1277 = best[0u];
if (_e1275 < _e1277) {
let _e1279 = best[0u];
best[1u] = _e1279;
let _e1282 = who[0u];
who[1u] = _e1282;
best[0u] = _e1275;
who[0u] = _e1248;
} else {
let _e1285 = best[1u];
if (_e1275 < _e1285) {
best[1u] = _e1275;
who[1u] = _e1248;
}
}
continue;
} else {
break;
}
continuing {
phi_8708_ = (_e1248 + 1i);
}
}
phi_8755_ = _e1225;
phi_8742_ = _e1227;
phi_8709_ = 0i;
loop {
let _e1290 = phi_8755_;
let _e1292 = phi_8742_;
let _e1294 = phi_8709_;
local_12 = _e1290;
local_13 = _e1292;
if (_e1294 < 2i) {
let _e1296 = (_e1294 == 0i);
if _e1296 {
let _e1298 = who[0u];
phi_8713_ = _e1298;
} else {
let _e1300 = who[1u];
phi_8713_ = _e1300;
}
let _e1302 = phi_8713_;
if _e1296 {
let _e1304 = best[0u];
phi_8715_ = _e1304;
} else {
let _e1306 = best[1u];
phi_8715_ = _e1306;
}
let _e1308 = phi_8715_;
let _e1310 = table_0[_e1302];
let _e1312 = table_1[_e1302];
let _e1315 = given.uOwn[1i];
phi_8717_ = _e1312;
phi_8716_ = _e1310;
if (_e1315 != 0f) {
param_150 = _e1302;
param_151 = _e1310;
param_152 = _e1312;
liBent_f((&param_150), (&param_151), (&param_152));
let _e1317 = param_151;
let _e1318 = param_152;
phi_8717_ = _e1318;
phi_8716_ = _e1317;
}
let _e1320 = phi_8717_;
let _e1322 = phi_8716_;
param_153 = _e1242;
param_154 = _e1322;
param_155 = _e1320;
param_156 = _e925;
param_157 = (f32(_e1302) * 3.1f);
param_158 = _e1246;
param_159 = _e1166;
let _e1325 = liMark_f((&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158), (&param_159));
st = (_e1325 * step(_e1308, 1f));
if _e1210 {
if (((_e1302 == 0i) || (_e1302 == 6i)) || (_e1302 == 9i)) {
phi_8731_ = (1f - (0.4f * _e1209));
} else {
phi_8731_ = (1f + _e1209);
}
let _e1337 = phi_8731_;
let _e1339 = st[0u];
st[0u] = (_e1339 * _e1337);
}
if _e1229 {
let _e1343 = st[0u];
st[0u] = (_e1343 * (_e1234 * 0.8f));
}
let _e1351 = (_e1302 - (i32(floor((f32(_e1302) / f32(4i)))) * 4i));
param_160 = _e1351;
let _e1352 = liLv_f((&param_160));
let _e1354 = st[0u];
let _e1359 = given.uBands[_e1302];
let _e1363 = pc_1[3u];
let _e1368 = st[2u];
param_161 = _e1351;
let _e1373 = liHue_f((&param_161));
let _e1375 = pc_1[3u];
let _e1380 = st[0u];
let _e1383 = pc_1[3u];
let _e1388 = given.uEnergy;
let _e1392 = (_e1290 + (((mix(_e1373, _e1221.xyz, vec3((0.4f * clamp(_e1375, 0f, 1f)))) * _e1380) * ((0.5f * _e1352) + (0.4f * _e1383))) * (0.3f + (0.9f * _e1388))));
local_15 = (_e1292 + ((_e1354 * (((0.5f + (0.55f * _e1352)) + (0.5f * _e1359)) + (0.4f * _e1363))) * (0.85f + (0.5f * _e1368))));
phi_9075_ = _e1392;
if ((_e1302 == 0i) && (_e1223 == 0i)) {
let _e1397 = st[1u];
let _e1400 = ((_e1397 - 1.1f) + (_e976 * 1.2f));
let _e1401 = st[0u];
phi_9075_ = (_e1392 + ((((_e999 * _e1401) * 2.5f) * _e976) * exp(((-(_e1400) * _e1400) * 30f))));
}
let _e1412 = phi_9075_;
local_14 = _e1412;
continue;
} else {
break;
}
continuing {
let _e2351 = local_14;
phi_8755_ = _e2351;
let _e2354 = local_15;
phi_8742_ = _e2354;
phi_8709_ = (_e1294 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_8701_ = (_e1223 + 1i);
let _e2337 = local_12;
phi_8761_ = _e2337;
let _e2340 = local_13;
phi_8748_ = _e2340;
}
}
let _e1415 = w_5;
let _e1416 = (_e1415 - vec2<f32>(-0.2f, -0.04f));
v_1 = _e1416;
let _e1417 = length(_e1416);
let _e1418 = (_e1417 - 0.2f);
let _e2366 = local_16;
phi_8809_ = _e2366;
if ((_e1418 > -0.012f) && (_e1418 < 0.04f)) {
let _e1423 = given.uLoop;
let _e1425 = v_1[1u];
let _e1427 = v_1[0u];
let _e1431 = fract((_e1423 - (atan2(_e1425, _e1427) * 0.15915494f)));
if (_e1418 > 0f) {
phi_8777_ = exp(((0.2f - _e1417) * 166.66667f));
} else {
phi_8777_ = exp((_e1418 / (0.0015f + (_e924 * 0.5f))));
}
let _e1441 = phi_8777_;
param_162 = 0f;
param_163 = 0.03f;
param_164 = _e1431;
let _e1447 = liS_f((&param_162), (&param_163), (&param_164));
param_165 = 1f;
param_166 = 0.9f;
param_167 = _e1431;
let _e1449 = liS_f((&param_165), (&param_166), (&param_167));
let _e1453 = given.uPhrase;
let _e1459 = v_1;
let _e1467 = local_10;
phi_8809_ = (_e1467 + (((_e1441 * (0.2f + _e1166)) * (0.45f + ((1.2f * ((exp((_e1431 * -4f)) * _e1447) * _e1449)) * (0.4f + (0.6f * _e1453))))) * (0.85f + (0.5f * dot((_e1459 / vec2(_e1417)), _e1218)))));
}
let _e1470 = phi_8809_;
let _e1471 = w_5;
let _e1472 = (_e1471 - vec2<f32>(0.1f, -0.19f));
v_1 = _e1472;
let _e1473 = length(_e1472);
let _e1474 = liHit;
let _e1483 = (((_e1474 + (0.7f * _e976)) * exp(((-8f * _e1473) * _e1473))) * (0.15f + (0.5f * _e1164)));
phi_8867_ = _e1483;
phi_8811_ = _e1470;
if (_e1473 < 0.36f) {
let _e1485 = v_1;
param_168 = 0.2f;
param_169 = 0.95f;
param_170 = dot((_e1485 / vec2(max(_e1473, 0.001f))), vec2<f32>(-0.75f, 0.66f));
let _e1490 = liS_f((&param_168), (&param_169), (&param_170));
let _e1491 = liHit;
let _e1494 = (0.2f + (0.15f * (1f - _e1491)));
let _e1495 = liHit;
let _e1497 = (_e1494 * 0.3f);
param_171 = _e1494;
param_172 = _e1497;
param_173 = _e1473;
let _e1498 = liS_f((&param_171), (&param_172), (&param_173));
let _e1503 = liHit;
param_174 = _e1494;
param_175 = _e1497;
param_176 = _e1473;
let _e1505 = liS_f((&param_174), (&param_175), (&param_176));
param_177 = 0f;
param_178 = 0.04f;
param_179 = _e1473;
let _e1507 = liS_f((&param_177), (&param_178), (&param_179));
let _e1518 = abs(((_e1473 - 0.05f) - (0.02f * _e1164)));
phi_8867_ = (_e1483 + (((_e1495 * _e1490) * _e1498) * (0.5f + _e1164)));
phi_8811_ = ((_e1470 + ((((_e1503 * _e1490) * _e1505) * _e1507) * (0.7f + ((3f * _e1164) * _e1166)))) + (((0.7f * _e1490) * exp((_e1518 * -200f))) * (0.2f + _e1166)));
}
let _e1527 = phi_8867_;
let _e1529 = phi_8811_;
let _e1531 = given.uKeys;
let _e1533 = given.uHigh;
param_180 = 0.8f;
param_181 = 0.95f;
param_182 = _e1166;
let _e1537 = liS_f((&param_180), (&param_181), (&param_182));
let _e1540 = (_e1529 * (1f + ((4f * (_e1531 + (0.3f * _e1533))) * _e1537)));
let _e1543 = ((_e1096 * 1.5f) + (_e1031 * 1.3f));
let _e1544 = (_e1540 - _e1215);
let _e1545 = liW;
let _e1547 = (_e1540 + (_e1545 * _e1544));
param_183 = 4i;
let _e1548 = liHue_f((&param_183));
let _e1549 = liW;
let _e1557 = liW;
let _e1564 = mix(_e1150, (_e1548 * (1.6f - (1.2f * _e1549))), vec3(clamp(((0.75f * _e1527) * max(max(abs(_e1101), abs(_e877)), max(_e1557, max(_e985, _e1200)))), 0f, 1f)));
let _e2372 = local_17;
phi_8933_ = _e2372;
phi_8927_ = _e1543;
if (_e1038 > 0f) {
param_184 = 3i;
let _e1566 = liHue_f((&param_184));
param_185 = 3i;
let _e1568 = liHue_f((&param_185));
let _e1574 = liW;
let _e1577 = liW;
let _e1581 = local_11;
phi_8933_ = (_e1581 * (1f - (0.9f * _e1577)));
phi_8927_ = mix(_e1543, ((vec3<f32>(0f, 0.02f, 0.04f) + ((_e1566 * 0.3f) * _e1568)) * (0.6f + (0.4f * _e1166))), vec3(_e1574));
}
let _e1584 = phi_8933_;
let _e1586 = phi_8927_;
phi_8923_ = _e1564;
phi_8890_ = _e1547;
if (_e1200 > 0f) {
let _e1588 = w_5;
param_186 = _e1588;
let _e1589 = liDrift_f((&param_186));
let _e1590 = w_5;
param_187 = (_e1590 + vec2<f32>(0.012f, 0f));
let _e1592 = liDrift_f((&param_187));
let _e1593 = w_5;
param_188 = (_e1593 + vec2<f32>(0f, 0.012f));
let _e1595 = liDrift_f((&param_188));
let _e1602 = clamp((0.45f - (25f * dot((vec2<f32>(_e1592, _e1595) - vec2(_e1589)), vec2<f32>(0.8f, 0.6f)))), 0f, 1f);
param_189 = (1.02f - (_e1200 * 0.8f));
param_190 = (1.22f - (_e1200 * 0.95f));
param_191 = ((_e1589 + (0.36f * _e1200)) + (0.05f * (_e1166 - 0.5f)));
let _e1612 = liS_f((&param_189), (&param_190), (&param_191));
let _e1613 = (_e1612 * _e1200);
let _e1619 = liW;
let _e1626 = (((((_e1096 * 0.95f) + vec3<f32>(0.03f, 0.05f, 0.09f)) * (0.35f + (1.1f * _e1602))) * (1f + (1.6f * _e1619))) + (_e1031 * (0.25f + (1.2f * _e1602))));
let _e1627 = liD;
phi_8874_ = _e1626;
if (_e1627 > 0f) {
let _e1631 = given.uKind[1i];
let _e1634 = liD;
phi_8874_ = mix(_e1626, (_e1626 * (vec3<f32>(0.5f, 0.5f, 0.5f) + _e1631)), vec3(_e1634));
}
let _e1638 = phi_8874_;
phi_8878_ = _e1638;
if (_e985 > 0f) {
param_192 = 3i;
let _e1640 = liHue_f((&param_192));
phi_8878_ = (_e1638 + ((((_e1640 * _e985) * 0.35f) * _e1602) * (0.4f + (0.5f * _e972))));
}
let _e1649 = phi_8878_;
phi_8923_ = mix(_e1564, (_e1649 * (0.9f + (0.2f * _e1166))), vec3((_e1613 * (1f - (0.9f * clamp((_e1544 * 1.4f), 0f, 1f))))));
phi_8890_ = mix(_e1547, ((_e1215 * 0.3f) + (0.12f * _e1544)), (_e1200 * _e1613));
}
let _e1666 = phi_8923_;
let _e1668 = phi_8890_;
phi_8930_ = _e1668;
phi_8924_ = _e1666;
if _e1102 {
let _e1670 = bl[0u];
let _e1671 = (_e1670 - 0.012f);
let _e1672 = (_e924 * 2.625f);
let _e1678 = w_5;
param_193 = (_e1678 * 6f);
let _e1680 = noise_f((&param_193));
param_194 = (0.012f + _e1672);
param_195 = (0.004f - _e1672);
param_196 = ((_e1671 + (0.01f * (_e1164 - 0.5f))) - (0.03f * (_e1680 - 0.4f)));
let _e1684 = liS_f((&param_194), (&param_195), (&param_196));
let _e1686 = given.uLow;
let _e1690 = max(_e1671, 0f);
let _e1701 = (1f - _e1684);
param_197 = _e1137;
let _e1704 = liHue_f((&param_197));
let _e1707 = pc_1[3u];
param_198 = _e1137;
let _e1712 = liLv_f((&param_198));
let _e1714 = pc_1[3u];
let _e1722 = liW;
param_199 = 0i;
let _e1731 = liHue_f((&param_199));
let _e1734 = given.uDrone;
let _e1738 = liW;
phi_8930_ = ((_e1668 + ((((_e1101 * (0.9f + (0.6f * _e1686))) * exp((_e1690 * -34f))) * ((0.25f + ((0.9f * _e1164) * _e1166)) + (0.3f * _e1164))) * _e1701)) * (1f - ((0.95f * _e1101) * _e1684)));
phi_8924_ = mix((_e1666 + (((((mix(_e1704, _e1221.xyz, vec3(clamp(_e1707, 0f, 1f))) * _e1101) * ((0.1f * _e1712) + (0.35f * _e1714))) * (0.4f + (0.6f * _e1164))) * _e1701) * (1f - (0.5f * _e1722)))), mix((vec3<f32>(0.003f, 0.006f, 0.01f) + ((_e1731 * 0.05f) * (0.3f + _e1734))), vec3<f32>(0.02f, 0.07f, 0.1f), vec3(_e1738)), vec3(((_e1101 * _e1684) * 0.95f)));
}
let _e1746 = phi_8930_;
let _e1748 = phi_8924_;
let _e1761 = (*p_6)[0u];
let _e1763 = lampP[0u];
let _e1765 = (*p_6)[1u];
let _e1772 = w_5[0u];
let _e1775 = w_5[1u];
param_200 = vec2<f32>((_e1772 * 30f), (_e1775 * 13f));
let _e1778 = noise_f((&param_200));
phi_6890_ = _e943;
if !(_e943) {
let _e1782 = shift[1u];
phi_6890_ = (_e1782 != 0f);
}
let _e1785 = phi_6890_;
phi_8936_ = ((_e1761 - _e1763) / (0.014f + (0.05f * clamp((0.3f - _e1765), 0f, 1f))));
if _e1785 {
let _e1787 = pl[0u];
let _e1788 = lampP[0u];
let _e1791 = lampP[1u];
let _e1793 = (*p_6)[1u];
phi_8936_ = ((_e1787 - _e1788) / (0.014f + (0.05f * clamp(((_e1791 + 0.025f) - _e1793), 0f, 1f))));
}
let _e1800 = phi_8936_;
let _e1801 = (_e999 * _e991);
param_201 = 0.07f;
param_202 = -0.02f;
let _e1807 = (*p_6)[1u];
param_203 = _e1807;
let _e1808 = liS_f((&param_201), (&param_202), (&param_203));
param_204 = -0.36f;
param_205 = 0.02f;
let _e1810 = (*p_6)[1u];
param_206 = _e1810;
let _e1811 = liS_f((&param_204), (&param_205), (&param_206));
let _e1814 = clamp(_e1746, 0f, 1f);
let _e1818 = (((mix(_e1748, _e1586, vec3(clamp((_e1746 * 0.8f), 0f, 1f))) + ((_e1586 * max((_e1746 - 1.1f), 0f)) * 0.25f)) + (_e1584 * (0.45f + _e995))) + ((((((_e1801 * 0.6f) * exp((-(_e1800) * _e1800))) * _e1808) * _e1811) * (0.35f + (1.1f * _e1778))) * (1f - (0.7f * _e1814))));
let _e1819 = (_e985 > 0f);
phi_9017_ = _e1818;
if _e1819 {
let _e1823 = vec2<f32>(0.16f, mix(0.62f, ((_e881 / _e882) + 0.045f), _e878));
dp = _e1823;
let _e1825 = dp[1u];
let _e1827 = (*p_6)[1u];
let _e1828 = ((_e1825 - 0.05f) - _e1827);
let _e1829 = (*p_6)[0u];
let _e1831 = dp[0u];
let _e1836 = ((_e1829 - _e1831) / (0.05f + (0.13f * clamp(_e1828, 0f, 1f))));
let _e1837 = w_5[0u];
let _e1839 = w_5[1u];
let _e1841 = (0.6f + _e922);
param_207 = vec2<f32>((_e1837 * 9f), ((_e1839 * 26f) / _e1841));
let _e1844 = noise_f((&param_207));
let _e1846 = w_5[0u];
let _e1848 = w_5[1u];
param_208 = vec2<f32>((_e1846 * 30f), ((_e1848 * 60f) / _e1841));
let _e1852 = noise_f((&param_208));
let _e1854 = ((_e1844 * 0.65f) + (_e1852 * 0.35f));
param_209 = 3i;
let _e1855 = liHue_f((&param_209));
let _e1858 = (((_e1855 * 1.5f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e985);
param_210 = -0.02f;
param_211 = 0.05f;
param_212 = _e1828;
let _e1863 = liS_f((&param_210), (&param_211), (&param_212));
let _e1870 = given.uDrone;
let _e1874 = given.uPad;
let _e1880 = liW;
let _e1896 = (*p_6);
let _e1898 = length((_e1896 - _e1823));
phi_9017_ = (((_e1818 + (((((((_e1858 * exp((-(_e1836) * _e1836))) * _e1863) * (0.15f + ((1.6f * _e1854) * _e1854))) * (((0.3f + (0.4f * _e1870)) + (0.4f * _e1874)) + (0.5f * _e976))) * (1f - (0.5f * _e1880))) * (1f - (0.8f * _e1814))) * _e911)) + ((((_e1221.xyz * _e985) * _e1854) * 0.5f) * _e911)) + (((_e1858 * 0.12f) * exp((_e1898 * -2.2f))) * (0.4f + (0.6f * _e972))));
}
let _e1908 = phi_9017_;
phi_9019_ = _e1908;
if (_e886 && (_e911 < 1f)) {
let _e1911 = (*p_6)[1u];
let _e1912 = (_e881 / _e882);
let _e1913 = (_e1911 - _e1912);
let _e1914 = (*p_6)[0u];
param_213 = vec2<f32>(((_e1914 * 5f) + 3f), 1f);
let _e1918 = noise_f((&param_213));
let _e1920 = (*p_6)[0u];
param_214 = vec2<f32>((_e1920 * 16f), 5f);
let _e1923 = noise_f((&param_214));
param_215 = 0f;
param_216 = 0.35f;
param_217 = _e1913;
let _e1926 = liS_f((&param_215), (&param_216), (&param_217));
let _e1930 = (0.7f + (0.5f * _e972));
let _e1934 = given.uKind[1i];
let _e1940 = given.uKind[0i];
param_218 = 0f;
param_219 = 0.32f;
param_220 = _e1913;
let _e1943 = liS_f((&param_218), (&param_219), (&param_220));
let _e1947 = liD;
let _e1952 = liW;
let _e1954 = mix(mix((mix(vec3<f32>(0.26f, 0.2f, 0.22f), vec3<f32>(0.05f, 0.075f, 0.12f), vec3(_e1926)) * _e1930), (mix((((_e1934 * _e1934) * 0.8f) + vec3<f32>(0.02f, 0.02f, 0.02f)), ((_e1940 * _e1940) * 0.3f), vec3(_e1943)) * _e1930), vec3(max(_e1947, (0.65f * _e985)))), vec3<f32>(0.72f, 0.78f, 0.82f), vec3(_e1952));
phi_9015_ = _e1954;
if _e1819 {
let _e1955 = (*p_6);
let _e1959 = length((_e1955 - vec2<f32>(0.16f, (_e1912 + 0.06f))));
param_221 = 3i;
let _e1960 = liHue_f((&param_221));
let _e1966 = liPx;
let _e1968 = liPx;
param_222 = (0.048f + _e1966);
param_223 = (0.048f - _e1968);
param_224 = _e1959;
let _e1970 = liS_f((&param_222), (&param_223), (&param_224));
phi_9015_ = (_e1954 + ((((_e1960 * 1.4f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e985) * (((2.2f + (0.6f * _e972)) * _e1970) + (0.4f * exp((_e1959 * -6f))))));
}
let _e1980 = phi_9015_;
let _e1982 = liW;
let _e1985 = liPx;
let _e1988 = liPx;
param_225 = _e1988;
param_226 = -(_e1985);
param_227 = (_e1913 - ((0.035f * _e1918) + (0.02f * _e1923)));
let _e1989 = liS_f((&param_225), (&param_226), (&param_227));
phi_9019_ = mix(mix(_e1980, mix((_e1980 * 0.25f), vec3<f32>(0.35f, 0.42f, 0.47f), vec3(_e1982)), vec3((_e1989 * 0.85f))), _e1908, vec3(_e911));
}
let _e1996 = phi_9019_;
let _e1997 = pl;
let _e1998 = shift;
(*p_6) = (_e1997 - _e1998);
let _e2001 = (_e986 * (1f - _e880));
let _e2002 = (*p_6);
param_228 = _e2002;
param_229 = vec2<f32>(0.258f, 0.105f);
param_230 = vec2<f32>(0.25f, 0.345f);
let _e2003 = liSeg_f((&param_228), (&param_229), (&param_230));
let _e2004 = (*p_6);
param_231 = _e2004;
param_232 = vec2<f32>(0.25f, 0.345f);
param_233 = vec2<f32>(0.2f, 0.325f);
let _e2005 = liSeg_f((&param_231), (&param_232), (&param_233));
let _e2007 = (*p_6);
param_234 = _e2007;
param_235 = vec2<f32>(0.2f, 0.325f);
param_236 = vec2<f32>(0.2f, 0.3f);
let _e2008 = liSeg_f((&param_234), (&param_235), (&param_236));
param_237 = 0.15f;
param_238 = 0.33f;
let _e2012 = (*p_6)[1u];
param_239 = _e2012;
let _e2013 = liS_f((&param_237), (&param_238), (&param_239));
let _e2016 = liPx;
let _e2018 = liPx;
param_240 = (0.0032f + _e2016);
param_241 = (0.0032f - _e2018);
param_242 = min(min(_e2003, _e2005), (_e2008 + 0.0018f));
let _e2020 = liS_f((&param_240), (&param_241), (&param_242));
let _e2024 = shift;
let _e2025 = (*p_6);
(*p_6) = (_e2025 + _e2024);
let _e2027 = (*p_6);
let _e2028 = (_e2027 - _e927);
q_2 = _e2028;
let _e2029 = length(_e2028);
let _e2031 = q_2[1u];
let _e2045 = q_2[0u];
let _e2048 = q_2[1u];
let _e2052 = q_2[0u];
let _e2054 = q_2[1u];
let _e2058 = q_2[1u];
let _e2069 = liPx;
let _e2071 = liPx;
param_243 = _e2071;
param_244 = -(_e2069);
param_245 = max((abs(_e2045) - (0.0105f - (0.1f * _e2031))), (abs(_e2048) - 0.016f));
let _e2072 = liS_f((&param_243), (&param_244), (&param_245));
let _e2076 = liPx;
let _e2078 = q_2[0u];
let _e2081 = q_2[1u];
let _e2087 = q_2[0u];
let _e2090 = q_2[1u];
let _e2095 = liPx;
param_246 = _e2095;
param_247 = -(_e2076);
param_248 = min(min(max((abs(_e2052) - (0.4f * (0.034f - _e2054))), (abs((_e2058 - 0.02f)) - 0.006f)), max((abs(_e2078) - 0.011f), (abs((_e2081 + 0.018f)) - 0.0025f))), max((abs(_e2087) - 0.0008f), (abs(_e2090) - 0.016f)));
let _e2096 = liS_f((&param_246), (&param_247), (&param_248));
let _e2099 = mix(mix((mix(_e1996, (vec3<f32>(0.006f, 0.006f, 0.008f) + ((_e999 * 0.03f) * _e2013)), vec3((_e2020 * _e2001))) + (_e1801 * ((0.15f * exp((_e2029 * -9f))) + (0.6f * exp((_e2029 * -36f)))))), ((vec3<f32>(3.6f, 2.3f, 1f) * _e991) * (0.6f + (0.5f * exp((_e2029 * -90f))))), vec3((_e2072 * _e2001))), vec3<f32>(0.02f, 0.014f, 0.01f), vec3((_e2001 * _e2096)));
let _e2102 = given.uOwn[7i];
let _e2103 = max(_e2102, 0f);
let _e2106 = (0.5f * (1f - (0.8f * _e2103)));
let _e2112 = ((-0.46f + (0.04f * _e2103)) - (1.2f * max(-(_e2102), 0f)));
let _e2113 = (_e2103 > 0f);
if _e2113 {
let _e2115 = p0_[1u];
phi_9020_ = (_e2115 < 0.42f);
} else {
let _e2117 = (_e2102 > -0.99f);
phi_7463_ = _e2117;
if _e2117 {
let _e2119 = p0_[0u];
phi_7463_ = (_e2119 < 0.15f);
}
let _e2122 = phi_7463_;
phi_7473_ = _e2122;
if _e2122 {
let _e2124 = p0_[1u];
let _e2126 = p0_[0u];
phi_7473_ = ((_e2124 + (0.5f * _e2126)) < -0.1f);
}
let _e2131 = phi_7473_;
phi_9020_ = _e2131;
}
let _e2133 = phi_9020_;
phi_9051_ = _e2099;
if _e2133 {
param_249 = (_e851 * 9f);
let _e2135 = noise_f((&param_249));
let _e2137 = p0_[0u];
let _e2144 = p0_[1u];
let _e2145 = (((_e2112 - (_e2106 * (_e2137 + 0.5f))) + (0.1f * _e2135)) - _e2144);
phi_9038_ = _e2145;
if _e2113 {
param_250 = -0.3f;
param_251 = 0.5f;
let _e2147 = p0_[0u];
param_252 = _e2147;
let _e2148 = liS_f((&param_250), (&param_251), (&param_252));
phi_9038_ = min(_e2145, (_e2145 - ((_e2103 * 0.12f) * _e2148)));
}
let _e2153 = phi_9038_;
param_253 = 0.5f;
let _e2154 = rot_f((&param_253));
param_254 = ((_e2154 * _e851) * vec2<f32>(30f, 90f));
let _e2157 = noise_f((&param_254));
param_255 = 0.2f;
param_256 = 0f;
param_257 = _e2153;
let _e2159 = liS_f((&param_255), (&param_256), (&param_257));
param_258 = 0.1f;
param_259 = 0f;
param_260 = _e2153;
let _e2165 = liS_f((&param_258), (&param_259), (&param_260));
param_261 = -0.01f;
param_262 = 0.02f;
param_263 = (_e2153 + (0.02f * (_e2157 - 0.5f)));
let _e2171 = liS_f((&param_261), (&param_262), (&param_263));
phi_9039_ = 0i;
phi_9047_ = mix(_e2099, ((_e1096 * ((0.25f + ((0.9f * _e2135) * _e2159)) + (0.25f * _e2157))) + (_e1031 * _e2165)), vec3(_e2171));
loop {
let _e2175 = phi_9039_;
let _e2177 = phi_9047_;
local_20 = _e2177;
if (_e2175 < 5i) {
if ((_e2175 > 1i) && (_e2103 <= 0f)) {
break;
}
let _e2182 = f32(_e2175);
let _e2187 = ((0.03f + (0.012f * _e2182)) * (1f + (0.2f * _e2103)));
let _e2188 = p0_[0u];
let _e2190 = (0.37f * _e2182);
phi_9046_ = _e2177;
phi_9040_ = -1i;
loop {
let _e2194 = phi_9046_;
let _e2196 = phi_9040_;
local_18 = _e2194;
if (_e2196 <= 1i) {
let _e2199 = (floor(((_e2188 / _e2187) + _e2190)) + f32(_e2196));
param_264 = ((_e2199 + 60f) + (_e2182 * 37f));
let _e2203 = liH_f((&param_264));
param_265 = (((_e2199 * 1.7f) + 80f) + (_e2182 * 11f));
let _e2208 = liH_f((&param_265));
let _e2214 = ((((_e2199 + 0.5f) - _e2190) + ((_e2203 - 0.5f) * 0.5f)) * _e2187);
let _e2220 = (((_e2112 - 0.02f) - (_e2106 * (_e2214 + 0.5f))) + (0.07f * _e2208));
if _e2113 {
param_266 = 0.1f;
param_267 = -0.6f;
param_268 = _e2214;
let _e2223 = liS_f((&param_266), (&param_267), (&param_268));
param_269 = 0.75f;
param_270 = -0.1f;
param_271 = _e2214;
let _e2229 = liS_f((&param_269), (&param_270), (&param_271));
phi_9042_ = mix(_e2223, ((1.3f + (0.35f * sin(((_e2214 * 4f) + _e2182)))) * (0.45f + (0.55f * _e2229))), _e2103);
} else {
param_272 = 0.1f;
param_273 = -0.6f;
param_274 = _e2214;
let _e2234 = liS_f((&param_272), (&param_273), (&param_274));
phi_9042_ = _e2234;
}
let _e2236 = phi_9042_;
let _e2239 = p0_[1u];
let _e2243 = ((_e2239 - _e2220) / max(((_e2220 + ((0.2f + (0.36f * _e2203)) * _e2236)) - _e2220), 0.01f));
phi_9079_ = _e2194;
if ((_e2243 > 0f) && (_e2243 < 1f)) {
let _e2248 = given.uTime;
let _e2255 = given.uLow;
let _e2258 = p0_[0u];
let _e2265 = ((_e2258 - _e2214) - (((((_e2208 - 0.25f) * 0.05f) + ((0.003f * sin(((_e2248 * 0.5f) + (_e2199 * 0.7f)))) * (0.5f + _e2255))) * _e2243) * _e2243));
let _e2269 = (mix(0.0028f, 0.0007f, _e2243) * (1f + (0.7f * _e2103)));
phi_9043_ = _e2269;
if (_e2208 > 0.62f) {
param_275 = 0.7f;
param_276 = 0.73f;
param_277 = _e2243;
let _e2271 = liS_f((&param_275), (&param_276), (&param_277));
param_278 = 0.93f;
param_279 = 0.89f;
param_280 = _e2243;
let _e2273 = liS_f((&param_278), (&param_279), (&param_280));
phi_9043_ = max(_e2269, ((0.0062f * _e2271) * _e2273));
}
let _e2277 = phi_9043_;
let _e2285 = given.uKind[2i];
let _e2292 = liD;
let _e2296 = given.uKind[4i];
param_281 = 0.1f;
param_282 = 1f;
param_283 = (_e2265 / _e2277);
let _e2302 = liS_f((&param_281), (&param_282), (&param_283));
let _e2305 = liPx;
let _e2307 = liPx;
param_284 = (_e2277 + _e2305);
param_285 = (_e2277 - _e2307);
param_286 = abs(_e2265);
let _e2310 = liS_f((&param_284), (&param_285), (&param_286));
param_287 = 0f;
param_288 = 0.1f;
param_289 = _e2243;
let _e2311 = liS_f((&param_287), (&param_288), (&param_289));
phi_9079_ = mix(_e2194, (((mix(vec3<f32>(0.004f, 0.005f, 0.007f), vec3<f32>(0.022f, 0.016f, 0.012f), vec3(_e2203)) + ((vec3((0.05f * _e2203)) + ((_e2285 * 0.25f) * _e2285)) * (_e1038 * step(0f, _e1038)))) + (_e2296 * (_e2292 * 0.06f))) + ((_e999 * (0.015f + _e995)) * _e2302)), vec3((_e2310 * _e2311)));
}
let _e2316 = phi_9079_;
local_19 = _e2316;
continue;
} else {
break;
}
continuing {
let _e2395 = local_19;
phi_9046_ = _e2395;
phi_9040_ = (_e2196 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_9039_ = (_e2175 + 1i);
let _e2392 = local_18;
phi_9047_ = _e2392;
}
}
let _e2402 = local_20;
phi_9051_ = _e2402;
}
let _e2320 = phi_9051_;
return _e2320;
}
fn liJag_f(s: ptr<function, f32>, seed_2: ptr<function, f32>) -> vec2<f32> {
var param_290: f32;
var param_291: f32;
let _e633 = (*s);
let _e634 = floor(_e633);
let _e635 = (*s);
let _e637 = (*seed_2);
param_290 = (_e634 + _e637);
let _e639 = liH_f((&param_290));
let _e641 = (*seed_2);
param_291 = ((_e634 + 1f) + _e641);
let _e643 = liH_f((&param_291));
return vec2<f32>(mix(_e639, _e643, (_e635 - _e634)), (_e643 - _e639));
}
fn liHair_f(p_7: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, e_1: ptr<function, vec2<f32>>, seed_3: ptr<function, f32>, len: ptr<function, f32>, wide: ptr<function, f32>) -> vec2<f32> {
var param_292: f32;
var param_293: f32;
var param_294: f32;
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
var phi_2910_: bool;
var phi_8565_: vec2<f32>;
let _e651 = (*p_7);
let _e652 = liCam;
let _e654 = (*at);
let _e655 = ((_e651 + _e652) - _e654);
let _e656 = (*e_1);
let _e657 = dot(_e655, _e656);
let _e659 = (*e_1)[1u];
let _e662 = (*e_1)[0u];
let _e664 = dot(_e655, vec2<f32>(-(_e659), _e662));
let _e666 = (*len);
let _e668 = ((_e657 > 0f) && (_e657 < _e666));
phi_2910_ = _e668;
if _e668 {
phi_2910_ = (abs(_e664) < 0.05f);
}
let _e672 = phi_2910_;
phi_8565_ = vec2<f32>(0f, 0f);
if _e672 {
param_292 = ((_e657 * 5f) + 0.5f);
let _e675 = (*seed_3);
param_293 = _e675;
let _e676 = liJag_f((&param_292), (&param_293));
let _e681 = (*seed_3);
param_294 = (_e657 * 17f);
param_295 = (_e681 + 9f);
let _e683 = liJag_f((&param_294), (&param_295));
param_296 = 0f;
param_297 = 0.1f;
param_298 = _e657;
let _e688 = liS_f((&param_296), (&param_297), (&param_298));
let _e692 = liPx;
let _e693 = (*wide);
param_299 = 1.4f;
param_300 = 0.2f;
param_301 = (abs((_e664 - (((0.05f * (_e676.x - 0.5f)) + (0.02f * (_e683.x - 0.5f))) * _e688))) / (_e692 * _e693));
let _e696 = liS_f((&param_299), (&param_300), (&param_301));
param_302 = 0f;
param_303 = 0.01f;
param_304 = _e657;
let _e697 = liS_f((&param_302), (&param_303), (&param_304));
let _e699 = (*len);
let _e701 = (*len);
param_305 = _e701;
param_306 = (_e699 * 0.6f);
param_307 = _e657;
let _e702 = liS_f((&param_305), (&param_306), (&param_307));
let _e704 = (*len);
phi_8565_ = vec2<f32>(((_e696 * _e697) * _e702), (_e657 / _e704));
}
let _e708 = phi_8565_;
return _e708;
}
fn liStack_f(col_1: ptr<function, vec3<f32>>, p_8: ptr<function, vec2<f32>>, st_1: ptr<function, vec4<f32>>, fine: ptr<function, f32>, st2_: ptr<function, f32>) -> vec3<f32> {
var pc_2: vec4<f32>;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
var kk: vec2<f32>;
var param_310: f32;
var param_311: f32;
var param_312: i32;
var q_3: vec2<f32>;
var fo_1: vec2<f32>;
var param_313: vec2<f32>;
var param_314: f32;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: vec2<f32>;
var param_324: f32;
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
var param_338: f32;
var param_339: i32;
var param_340: i32;
var param_341: vec3<f32>;
var param_342: vec3<f32>;
var param_343: f32;
var param_344: vec3<f32>;
var param_345: f32;
var phi_8543_: i32;
var phi_8544_: f32;
var phi_8546_: f32;
var phi_2378_: bool;
var phi_8554_: f32;
var phi_8551_: vec3<f32>;
var phi_8552_: vec3<f32>;
let _e677 = (*st_1)[2u];
let _e678 = (*st2_);
let _e679 = (_e677 * _e678);
let _e681 = (*st_1)[3u];
let _e682 = liDeep;
let _e685 = (0.98039216f - (1f / (1f + _e682)));
let _e686 = (*st_1);
let _e688 = liCam;
let _e690 = liVP;
let _e691 = ((_e686.xy - _e688) - _e690);
let _e692 = liVP;
let _e694 = (_e692 + (_e691 * vec2<f32>(0.98039216f, 0.98039216f)));
let _e696 = (-(_e691) * _e685);
let _e698 = (length(_e696) + 0.00001f);
let _e699 = (*p_8);
let _e703 = (dot((_e699 - _e694), _e696) / (_e698 * _e698));
let _e705 = ((_e679 * 1.2f) / _e698);
let _e706 = (*p_8);
if (length(((_e706 - _e694) - (_e696 * clamp(_e703, 0f, 1f)))) < (_e679 * 1.4f)) {
let _e714 = (*st_1);
param_308 = _e714.xy;
let _e716 = liUV_f((&param_308));
param_309 = clamp(_e716, vec2<f32>(0.03f, 0.03f), vec2<f32>(0.97f, 0.97f));
let _e718 = piece_f((&param_309));
pc_2 = _e718;
let _e722 = pc_2[3u];
let _e725 = clamp((select(0.12f, 0.65f, (_e679 > 0.1f)) + (0.9f * _e722)), 0f, 1f);
let _e727 = pc_2[3u];
let _e730 = (_e718.xyz / vec3(max(_e727, 0.05f)));
let _e738 = (vec2<f32>(1f, 1f) / (vec2<f32>(0.98039216f, 0.98039216f) - (clamp((vec2(_e703) + vec2<f32>(_e705, -(_e705))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f)) * _e685)));
let _e741 = liDeep;
kk = clamp((((vec2<f32>(1f, 1f) - ((_e738 - vec2<f32>(1.015f, 1.015f)) / vec2((0.96f * _e741)))) * 8f) + vec2<f32>(-0.7f, 0.7f)), vec2<f32>(0f, 0f), vec2<f32>(7f, 7f));
let _e750 = kk[1u];
let _e753 = kk[0u];
phi_8543_ = i32(_e753);
loop {
let _e756 = phi_8543_;
if (_e756 <= i32(_e750)) {
let _e758 = f32(_e756);
param_310 = (_e681 + (_e758 * 1.7f));
let _e761 = liH_f((&param_310));
param_311 = (((_e681 * 1.3f) + (_e758 * 2.9f)) + 5f);
let _e766 = liH_f((&param_311));
let _e767 = (_e756 / 2i);
param_312 = _e767;
let _e768 = liLv_f((&param_312));
let _e769 = liDeep;
let _e775 = ((_e769 * (1f - ((_e758 + (0.35f * _e761)) * 0.125f))) * 0.96f);
let _e777 = liVP;
let _e783 = (_e775 + 1.015f);
let _e801 = (((_e679 * ((0.45f + (0.35f * _e766)) + (0.3f * sin(((0.36f * _e758) + 0.55f))))) * ((0.62f + (0.2f * _e725)) + ((0.26f * _e768) * _e725))) / _e783);
let _e802 = (*p_8);
q_3 = ((_e802 - (_e777 + ((_e691 + (((vec2<f32>(_e761, _e766) - vec2<f32>(0.5f, 0.5f)) * _e679) * 0.55f)) / vec2(_e783)))) / vec2(_e801));
let _e807 = q_3[1u];
q_3[1u] = (_e807 * 1.3f);
let _e809 = q_3;
let _e810 = length(_e809);
fo_1 = vec2<f32>(0f, 0f);
let _e813 = given.uOwn[1i];
let _e814 = (_e813 != 0f);
phi_8544_ = _e810;
if (_e814 && (_e810 < 1.5f)) {
let _e817 = q_3;
param_313 = (_e817 * (1f - (0.12f * abs(_e813))));
param_314 = (_e761 * 6.2831855f);
param_315 = _e766;
let _e823 = liForm_f((&param_313), (&param_314), (&param_315));
fo_1 = _e823;
let _e825 = fo_1[0u];
phi_8544_ = _e825;
}
let _e827 = phi_8544_;
if (_e827 < 1.4f) {
let _e835 = given.uEnergy;
let _e843 = given.uBands[(_e756 * 2i)];
let _e846 = (((0.2f + (0.35f * _e725)) + ((_e768 * (0.25f + (0.75f * _e725))) * (0.45f + (0.55f * _e835)))) + ((0.35f * _e843) * _e725));
let _e847 = q_3;
param_316 = (((_e847 * 1.6f) + vec2((_e681 * 7f))) + vec2((_e758 * 3f)));
let _e855 = noise_f((&param_316));
let _e862 = (_e827 + ((0.3f * (_e855 - 0.5f)) * (1f - (0.8f * abs(_e813)))));
let _e863 = liPx;
let _e865 = ((1.6f * _e863) / _e801);
let _e866 = q_3;
param_317 = 1.2f;
param_318 = 0.75f;
param_319 = length((_e866 + vec2<f32>(0.16f, 0.22f)));
let _e869 = liS_f((&param_317), (&param_318), (&param_319));
let _e875 = (*col_1);
(*col_1) = (_e875 * (1f - ((0.5f * _e869) * (0.5f + (0.5f * _e725)))));
param_320 = (1f + _e865);
param_321 = (1f - _e865);
param_322 = _e862;
let _e879 = liS_f((&param_320), (&param_321), (&param_322));
let _e880 = q_3;
let _e881 = dot(_e880, vec2<f32>(0.62f, 0.78f));
param_323 = (((_e880 * 3.2f) + vec2(_e681)) + vec2((_e758 * 11f)));
let _e888 = noise_f((&param_323));
param_324 = 0.62f;
param_325 = 0.3f;
param_326 = _e888;
let _e889 = liS_f((&param_324), (&param_325), (&param_326));
param_327 = 0.95f;
param_328 = 0.3f;
param_329 = _e862;
let _e890 = liS_f((&param_327), (&param_328), (&param_329));
let _e898 = (*fine);
param_330 = (0.1f + _e865);
param_331 = 0f;
param_332 = abs((_e862 - 0.93f));
let _e909 = liS_f((&param_330), (&param_331), (&param_332));
param_333 = 0.1f;
param_334 = 0f;
param_335 = abs((_e862 - 0.7f));
let _e912 = liS_f((&param_333), (&param_334), (&param_335));
param_336 = 0.3f;
param_337 = 0.7f;
param_338 = _e881;
let _e913 = liS_f((&param_336), (&param_337), (&param_338));
let _e914 = (_e912 * _e913);
let _e923 = (_e879 * clamp(((((((0.77f + (0.15f * sin(((_e862 * 13f) + (_e888 * 6f))))) + (0.2f * _e898)) * (1f - ((0.8f - (0.2f * _e846)) * (_e889 * _e890)))) * (0.5f + (0.6f * _e846))) + (_e909 * 0.35f)) + (_e914 * 0.4f)), 0f, 1f));
param_339 = _e767;
let _e924 = liHue_f((&param_339));
let _e929 = pc_2[3u];
let _e939 = (*fine);
let _e950 = given.uTone;
let _e954 = (((((0.3f + (0.75f * _e846)) * (0.7f + (0.45f * _e881))) * (0.75f + (0.35f * _e939))) + (_e909 * (0.15f + (0.45f * clamp((0.3f + _e881), 0f, 1f))))) + (_e914 * (0.5f + (0.7f * _e950))));
phi_8546_ = _e954;
if _e814 {
let _e956 = fo_1[1u];
phi_8546_ = (_e954 + (0.5f * _e956));
}
let _e960 = phi_8546_;
let _e962 = ((mix(mix(vec3<f32>(0.86f, 0.97f, 1f), (_e924 * 1.8f), vec3((0.28f * _e768))), _e730, vec3((0.2f * clamp(_e929, 0f, 1f)))) * _e960) * 1.5f);
phi_2378_ = _e814;
if !(_e814) {
let _e966 = given.uOwn[3i];
phi_2378_ = (_e966 != 0f);
}
let _e969 = phi_2378_;
phi_8554_ = _e923;
phi_8551_ = _e962;
if _e969 {
param_340 = _e767;
let _e970 = liHue_f((&param_340));
let _e971 = pc_2[3u];
param_341 = _e962;
param_342 = mix(_e970, _e730, vec3((0.5f * clamp(_e971, 0f, 1f))));
param_343 = _e960;
let _e976 = liStuff_f((&param_341), (&param_342), (&param_343));
phi_8554_ = mix(_e923, _e879, (0.8f * max(_e813, 0f)));
phi_8551_ = _e976;
}
let _e981 = phi_8554_;
let _e983 = phi_8551_;
let _e986 = given.uOwn[6i];
phi_8552_ = _e983;
if (_e986 < 0f) {
phi_8552_ = (_e983 * (1f + (_e986 * (0.85f - (0.7f * _e909)))));
}
let _e994 = phi_8552_;
let _e995 = (*col_1);
param_344 = _e994;
param_345 = (_e775 + 0.015f);
let _e996 = liDepth_f((&param_344), (&param_345));
(*col_1) = mix(_e995, _e996, vec3(_e981));
}
continue;
} else {
break;
}
continuing {
phi_8543_ = (_e756 + 1i);
}
}
}
let _e1000 = (*col_1);
return _e1000;
}
fn liCrack_f(col_2: ptr<function, vec3<f32>>, p_9: ptr<function, vec2<f32>>, at_1: ptr<function, vec2<f32>>, e_2: ptr<function, vec2<f32>>, seed_4: ptr<function, f32>, depth: ptr<function, f32>, slant: ptr<function, f32>, from_: ptr<function, f32>, to_2: ptr<function, f32>, lit: ptr<function, f32>) -> vec3<f32> {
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
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: vec2<f32>;
var param_370: vec2<f32>;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: vec3<f32>;
var param_381: f32;
var param_382: i32;
var param_383: vec3<f32>;
var param_384: f32;
var param_385: i32;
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
var phi_8560_: f32;
var phi_2513_: bool;
var phi_8563_: vec3<f32>;
let _e691 = (*e_2)[1u];
let _e694 = (*e_2)[0u];
let _e695 = vec2<f32>(-(_e691), _e694);
let _e696 = (*p_9);
let _e697 = liCam;
let _e699 = (*at_1);
let _e700 = ((_e696 + _e697) - _e699);
let _e701 = (*p_9);
let _e702 = liVP;
let _e703 = (_e701 - _e702);
let _e704 = (*e_2);
let _e705 = dot(_e700, _e704);
let _e706 = dot(_e700, _e695);
let _e708 = (*slant);
let _e709 = (dot(_e703, _e695) + _e708);
if (_e709 < 0f) {
phi_8560_ = min(_e709, -0.06f);
} else {
phi_8560_ = max(_e709, 0.06f);
}
let _e714 = phi_8560_;
param_346 = (_e705 * 2.3f);
let _e716 = (*seed_4);
param_347 = _e716;
let _e717 = liJag_f((&param_346), (&param_347));
let _e722 = (*seed_4);
param_348 = (_e705 * 8f);
param_349 = (_e722 + 40f);
let _e724 = liJag_f((&param_348), (&param_349));
let _e728 = ((0.11f * (_e717.x - 0.5f)) + (0.035f * (_e724.x - 0.5f)));
let _e730 = ((_e728 - _e706) / _e714);
let _e731 = (_e730 > -0.02f);
phi_2513_ = _e731;
if _e731 {
let _e732 = (*depth);
phi_2513_ = (_e730 < (_e732 + 0.25f));
}
let _e736 = phi_2513_;
if _e736 {
let _e737 = (*e_2);
let _e740 = (_e705 + (_e730 * dot(_e703, _e737)));
param_350 = (_e740 * 2.3f);
let _e742 = (*seed_4);
param_351 = _e742;
let _e743 = liJag_f((&param_350), (&param_351));
let _e748 = (*seed_4);
param_352 = (_e740 * 8f);
param_353 = (_e748 + 40f);
let _e750 = liJag_f((&param_352), (&param_353));
let _e756 = ((((0.11f * (_e743.x - 0.5f)) + (0.035f * (_e750.x - 0.5f))) - _e706) / _e714);
let _e757 = (*e_2);
let _e760 = (_e705 + (_e756 * dot(_e703, _e757)));
let _e761 = (*from_);
let _e763 = (*from_);
param_354 = _e763;
param_355 = (_e761 + 0.25f);
param_356 = _e760;
let _e764 = liS_f((&param_354), (&param_355), (&param_356));
let _e765 = (*to_2);
let _e767 = (*to_2);
param_357 = _e767;
param_358 = (_e765 - 0.25f);
param_359 = _e760;
let _e768 = liS_f((&param_357), (&param_358), (&param_359));
let _e771 = (*seed_4);
param_360 = (_e760 * 8f);
param_361 = (_e771 + 40f);
let _e773 = liJag_f((&param_360), (&param_361));
param_362 = (_e760 * 2.3f);
let _e777 = (*seed_4);
param_363 = _e777;
let _e778 = liJag_f((&param_362), (&param_363));
let _e784 = ((_e760 * 11f) + (1.5f * _e756));
let _e785 = floor(_e784);
param_364 = 0f;
param_365 = 0.05f;
param_366 = (_e784 - _e785);
let _e787 = liS_f((&param_364), (&param_365), (&param_366));
let _e789 = (*seed_4);
param_367 = ((_e785 - 1f) + _e789);
let _e791 = liH_f((&param_367));
let _e792 = (*seed_4);
param_368 = (_e785 + _e792);
let _e794 = liH_f((&param_368));
let _e795 = mix(_e791, _e794, _e787);
let _e796 = (*depth);
let _e800 = ((_e796 * (0.35f + (0.65f * _e795))) * (_e764 * _e768));
if ((_e756 > 0f) && (_e756 < _e800)) {
let _e805 = (_e756 / max(_e800, 0.001f));
let _e810 = (*seed_4);
param_369 = vec2<f32>(((_e760 * 75f) + (_e756 * 30f)), ((_e756 * 3f) + _e810));
let _e813 = noise_f((&param_369));
let _e817 = (*seed_4);
param_370 = vec2<f32>((_e760 * 5f), ((34f * _e756) + (7f * sin(((_e760 * 7f) + _e817)))));
let _e823 = noise_f((&param_370));
let _e825 = exp((-2.6f * _e805));
param_371 = 0.5f;
param_372 = 0.95f;
param_373 = _e813;
let _e832 = liS_f((&param_371), (&param_372), (&param_373));
param_374 = 0.6f;
param_375 = 0.85f;
param_376 = _e823;
let _e837 = liS_f((&param_374), (&param_375), (&param_376));
param_377 = 1f;
param_378 = 0.6f;
param_379 = _e805;
let _e851 = liS_f((&param_377), (&param_378), (&param_379));
let _e852 = (*lit);
let _e857 = (*col_2);
let _e858 = (*lit);
param_380 = (vec3<f32>(0.7f, 1f, 1.03f) * (1.3f + (1.1f * _e858)));
param_381 = _e756;
let _e862 = liDepth_f((&param_380), (&param_381));
let _e863 = max(_e857, _e862);
let _e866 = given.uOwn[3i];
phi_8563_ = _e863;
if (_e866 != 0f) {
let _e868 = (*col_2);
param_382 = 3i;
let _e869 = liHue_f((&param_382));
let _e870 = (*lit);
param_383 = ((_e869 * (1.3f + _e870)) + vec3<f32>(0.2f, 0.2f, 0.2f));
param_384 = _e756;
let _e874 = liDepth_f((&param_383), (&param_384));
let _e876 = liD;
param_385 = 0i;
let _e879 = liHue_f((&param_385));
let _e882 = (*lit);
let _e886 = liW;
phi_8563_ = mix(mix(_e863, max(_e868, _e874), vec3(_e876)), (mix(vec3<f32>(0.02f, 0.07f, 0.1f), (_e879 * 0.2f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (1.4f - (_e882 * 0.4f))), vec3((_e886 * 0.9f)));
}
let _e891 = phi_8563_;
let _e892 = (*col_2);
let _e896 = given.uOwn[2i];
(*col_2) = mix(_e892, _e891, vec3((min(((max(((((0.12f + ((0.5f * _e795) * _e795)) + (0.5f * ((_e773.y * 0.5f) + (_e778.y * 0.4f)))) * _e825) + ((((0.35f * _e832) * _e825) * (0.3f + _e795)) + (((0.22f * _e837) * (1f - _e805)) * (0.3f + _e813)))), 0f) + (0.3f * exp((_e756 * -170f)))) * (_e851 * (0.8f + (0.9f * _e852)))), 0.92f) * (1f - max(-(_e896), 0f)))));
}
}
let _e904 = abs((_e706 - _e728));
let _e905 = liPx;
if (_e904 < (5f * _e905)) {
let _e909 = (*seed_4);
param_386 = (_e705 * 24f);
param_387 = (_e909 + 5f);
let _e911 = liJag_f((&param_386), (&param_387));
let _e913 = liPx;
param_388 = 1.5f;
param_389 = 0.2f;
param_390 = ((_e904 / _e913) / (0.7f + ((2.2f * _e911.x) * _e911.x)));
let _e919 = liS_f((&param_388), (&param_389), (&param_390));
let _e923 = (*from_);
let _e925 = (*from_);
param_391 = _e925;
param_392 = (_e923 + 0.1f);
param_393 = _e705;
let _e926 = liS_f((&param_391), (&param_392), (&param_393));
let _e927 = (*to_2);
let _e929 = (*to_2);
param_394 = _e929;
param_395 = (_e927 - 0.1f);
param_396 = _e705;
let _e930 = liS_f((&param_394), (&param_395), (&param_396));
let _e932 = (*col_2);
let _e933 = (*lit);
let _e939 = given.uOwn[2i];
(*col_2) = mix(_e932, (vec3<f32>(1.5f, 1.7f, 1.75f) * (0.8f + _e933)), vec3((((_e919 * (0.55f + (0.45f * _e911.x))) * (_e926 * _e930)) * (1f - max(-(_e939), 0f)))));
}
let _e946 = (*col_2);
return _e946;
}
fn liFish_f(col_3: ptr<function, vec3<f32>>, p_10: ptr<function, vec2<f32>>, much_1: ptr<function, f32>) -> vec3<f32> {
var param_397: f32;
var A: vec2<f32>;
var param_398: f32;
var dir: vec2<f32>;
var param_399: f32;
var param_400: i32;
var q_4: vec2<f32>;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: i32;
var param_420: vec2<f32>;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: i32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: vec3<f32>;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var phi_8541_: i32;
phi_8541_ = 0i;
loop {
let _e675 = phi_8541_;
if (_e675 < 7i) {
let _e677 = f32(_e675);
param_397 = ((_e677 * 3.7f) + 2f);
let _e680 = liH_f((&param_397));
let _e681 = (0.5f * _e680);
let _e684 = given.uTime;
let _e689 = select(-1f, 1f, (_e680 > 0.5f));
let _e692 = (((_e684 * (0.05f + (0.03f * _e680))) * _e689) + (_e677 * 2.1f));
let _e693 = liVP;
let _e694 = liCam;
let _e696 = (*p_10);
let _e697 = liVP;
param_398 = (_e677 + 9f);
let _e703 = liH_f((&param_398));
let _e708 = vec2<f32>((0.5f + (0.45f * _e703)), (0.3f + (0.3f * _e680)));
A = _e708;
let _e719 = (_e692 + (0.6f * _e680));
let _e728 = A[0u];
let _e732 = A[1u];
let _e735 = (vec2<f32>((-(sin(_e692)) * _e728), (cos(_e719) * _e732)) * _e689);
let _e739 = (_e735 / vec2(max(length(_e735), 0.001f)));
dir = _e739;
param_399 = ((_e677 * 1.9f) + 4f);
let _e742 = liH_f((&param_399));
let _e751 = (_e675 - (i32(floor((f32(_e675) / f32(4i)))) * 4i));
param_400 = _e751;
let _e752 = liLv_f((&param_400));
let _e758 = ((((_e693 + _e694) + ((_e696 - _e697) * (_e681 + 1.25f))) - ((vec2<f32>(0.12f, -0.12f) + (vec2<f32>(((_e677 * 0.4f) - 1.3f), (0.9f * cos((_e677 * 1.7f)))) * 0.5f)) + ((_e708 * vec2<f32>(cos(_e692), sin(_e719))) * 0.75f))) / vec2(((0.18f + (0.13f * _e742)) * (1f + (0.12f * _e752)))));
let _e759 = (_e758 + vec2<f32>(0.25f, 0.4f));
if (dot(_e758, _e758) < 4f) {
let _e764 = dir[1u];
let _e767 = dir[0u];
q_4 = vec2<f32>(dot(_e758, _e739), dot(_e758, vec2<f32>(-(_e764), _e767)));
let _e772 = q_4[0u];
param_401 = 0.5f;
param_402 = -1.2f;
let _e780 = q_4[0u];
param_403 = _e780;
let _e781 = liS_f((&param_401), (&param_402), (&param_403));
let _e784 = q_4[1u];
q_4[1u] = (_e784 + ((0.13f * sin((((_e772 * 2.6f) + (_e684 * 1.1f)) + (_e677 * 2f)))) * _e781));
let _e786 = q_4[0u];
let _e789 = clamp((0.5f + (_e786 * 0.5f)), 0f, 1f);
let _e794 = ((0.62f * _e789) * sqrt(max((1f - _e789), 0f)));
let _e798 = q_4[1u];
param_404 = (_e794 + 0.055f);
param_405 = (_e794 + -0.004999999f);
param_406 = abs(_e798);
let _e800 = liS_f((&param_404), (&param_405), (&param_406));
param_407 = -1.02f;
param_408 = -0.95f;
let _e801 = q_4[0u];
param_409 = _e801;
let _e802 = liS_f((&param_407), (&param_408), (&param_409));
param_410 = 1.02f;
param_411 = 0.98f;
let _e804 = q_4[0u];
param_412 = _e804;
let _e805 = liS_f((&param_410), (&param_411), (&param_412));
let _e807 = q_4[0u];
let _e809 = (-0.85f - _e807);
let _e810 = q_4[1u];
param_413 = 0.03f;
param_414 = -0.03f;
param_415 = (abs((abs(_e810) - (0.32f * _e809))) - (0.13f * clamp((_e809 * 2f), 0f, 1f)));
let _e819 = liS_f((&param_413), (&param_414), (&param_415));
param_416 = 0.65f;
param_417 = 0.4f;
param_418 = _e809;
let _e822 = liS_f((&param_416), (&param_417), (&param_418));
param_419 = _e751;
let _e824 = liHue_f((&param_419));
let _e825 = q_4[0u];
let _e829 = q_4[1u];
param_420 = vec2<f32>(((_e825 * 2.2f) + (_e677 * 9f)), ((_e829 * 2.5f) + 3f));
let _e833 = noise_f((&param_420));
param_421 = 0.45f;
param_422 = 0.6f;
param_423 = _e833;
let _e834 = liS_f((&param_421), (&param_422), (&param_423));
param_424 = _e751;
let _e838 = liLv_f((&param_424));
let _e842 = given.uCue;
let _e845 = q_4[1u];
let _e851 = (*much_1);
let _e854 = dir[1u];
let _e856 = dir[0u];
param_425 = 0.9f;
param_426 = 0.2f;
param_427 = length(vec2<f32>(dot(_e759, _e739), (dot(_e759, vec2<f32>(-(_e854), _e856)) * 2.6f)));
let _e862 = liS_f((&param_425), (&param_426), (&param_427));
let _e865 = (*col_3);
(*col_3) = (_e865 * (1f - ((0.35f * _e851) * _e862)));
let _e867 = (*col_3);
let _e873 = liW;
param_428 = ((((mix(_e824, vec3<f32>(0.9f, 0.88f, 0.82f), vec3((_e834 * 0.85f))) * (0.35f + (0.9f * (1f - (0.75f * clamp((abs(_e845) / (_e794 + 0.025f)), 0f, 1f)))))) * ((0.5f + (0.5f * _e838)) + (0.3f * _e842))) * 1.9f) * (1f - (0.4f * _e873)));
param_429 = ((0.25f + _e681) * 0.3f);
let _e878 = liDepth_f((&param_428), (&param_429));
let _e881 = q_4[0u];
let _e883 = q_4[1u];
param_430 = 0.06f;
param_431 = -0.03f;
param_432 = (abs(((_e881 - 0.42f) + (abs(_e883) * 0.9f))) - 0.09f);
let _e889 = liS_f((&param_430), (&param_431), (&param_432));
let _e891 = q_4[1u];
param_433 = 0.5f;
param_434 = 0.2f;
param_435 = abs(_e891);
let _e893 = liS_f((&param_433), (&param_434), (&param_435));
let _e897 = (*much_1);
(*col_3) = mix(_e867, _e878, vec3((clamp(((((_e800 * _e802) * _e805) + (0.55f * ((_e819 * step(0f, _e809)) * _e822))) + ((0.6f * _e889) * _e893)), 0f, 1f) * _e897)));
}
continue;
} else {
break;
}
continuing {
phi_8541_ = (_e675 + 1i);
}
}
let _e902 = (*col_3);
return _e902;
}
fn liDown_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var w1_: vec2<f32>;
var param_436: vec2<f32>;
var param_437: vec2<f32>;
var param_438: vec2<f32>;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: i32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var bl_1: vec4<f32>;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: vec2<f32>;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: i32;
var param_457: vec3<f32>;
var param_458: vec2<f32>;
var param_459: f32;
var param_460: f32;
var param_461: vec2<f32>;
var param_462: vec2<f32>;
var param_463: f32;
var param_464: vec2<f32>;
var param_465: vec2<f32>;
var param_466: vec2<f32>;
var param_467: vec2<f32>;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: i32;
var param_472: i32;
var param_473: f32;
var param_474: f32;
var param_475: f32;
var param_476: vec3<f32>;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var h_2: vec2<f32>;
var param_482: vec2<f32>;
var param_483: vec2<f32>;
var param_484: f32;
var param_485: f32;
var param_486: f32;
var param_487: f32;
var param_488: f32;
var param_489: f32;
var param_490: vec3<f32>;
var param_491: f32;
var param_492: vec3<f32>;
var param_493: vec2<f32>;
var param_494: vec2<f32>;
var param_495: vec2<f32>;
var param_496: f32;
var param_497: f32;
var param_498: f32;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: vec2<f32>;
var param_503: vec3<f32>;
var param_504: vec2<f32>;
var param_505: f32;
var param_506: vec3<f32>;
var param_507: vec2<f32>;
var param_508: vec4<f32>;
var param_509: f32;
var param_510: f32;
var param_511: f32;
var param_512: f32;
var param_513: f32;
var param_514: vec2<f32>;
var param_515: i32;
var param_516: vec3<f32>;
var param_517: vec2<f32>;
var param_518: vec2<f32>;
var param_519: vec2<f32>;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: f32;
var param_524: f32;
var param_525: f32;
var param_526: vec3<f32>;
var param_527: vec2<f32>;
var param_528: vec2<f32>;
var param_529: vec2<f32>;
var param_530: f32;
var param_531: f32;
var param_532: f32;
var param_533: f32;
var param_534: f32;
var param_535: f32;
var param_536: vec2<f32>;
var param_537: vec2<f32>;
var param_538: vec2<f32>;
var param_539: f32;
var param_540: f32;
var param_541: f32;
var param_542: vec2<f32>;
var param_543: vec2<f32>;
var param_544: vec2<f32>;
var param_545: f32;
var param_546: f32;
var param_547: f32;
var hb: vec2<f32>;
var param_548: vec2<f32>;
var param_549: vec2<f32>;
var param_550: vec2<f32>;
var param_551: f32;
var param_552: f32;
var param_553: f32;
var param_554: f32;
var param_555: f32;
var param_556: f32;
var sv: vec2<f32>;
var param_557: vec2<f32>;
var param_558: vec2<f32>;
var param_559: i32;
var param_560: vec2<f32>;
var param_561: vec2<f32>;
var param_562: f32;
var param_563: f32;
var param_564: f32;
var param_565: vec2<f32>;
var param_566: f32;
var param_567: vec2<f32>;
var param_568: f32;
var param_569: f32;
var param_570: f32;
var param_571: f32;
var param_572: f32;
var param_573: f32;
var param_574: f32;
var param_575: f32;
var param_576: f32;
var sl: vec2<f32>;
var param_577: vec2<f32>;
var param_578: vec2<f32>;
var param_579: f32;
var param_580: f32;
var param_581: f32;
var param_582: f32;
var param_583: f32;
var param_584: f32;
var phi_8606_: f32;
var phi_8567_: vec3<f32>;
var phi_8568_: vec3<f32>;
var phi_8569_: vec3<f32>;
var phi_8589_: vec3<f32>;
var phi_8588_: vec3<f32>;
var phi_8570_: i32;
var phi_3615_: bool;
var phi_8572_: f32;
var phi_8576_: f32;
var phi_8574_: f32;
var phi_8573_: f32;
var phi_8578_: f32;
var phi_8577_: f32;
var local_21: vec3<f32>;
var phi_8614_: vec3<f32>;
var phi_8613_: vec3<f32>;
var phi_8596_: i32;
var phi_8650_: f32;
var phi_8652_: f32;
var phi_8655_: f32;
var phi_8654_: f32;
var phi_8669_: vec3<f32>;
var local_22: vec3<f32>;
var phi_8615_: vec3<f32>;
var phi_8618_: f32;
var phi_8616_: i32;
var local_23: f32;
var phi_8619_: vec3<f32>;
var phi_8632_: vec3<f32>;
var phi_8621_: f32;
var phi_8622_: f32;
var phi_8626_: f32;
var phi_8623_: vec3<f32>;
var phi_8627_: vec3<f32>;
var phi_8635_: vec3<f32>;
var phi_8637_: vec3<f32>;
var phi_8649_: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: f32;
liVP = vec2<f32>(0.1f, -0.8f);
liFar = vec3<f32>(0.002f, 0.026f, 0.026f);
liAb = vec3<f32>(3.4f, 0.62f, 0.8f);
let _e786 = (*p_11);
let _e789 = given.uOwn[5i];
let _e790 = max(_e789, 0f);
if (_e789 < 0f) {
let _e793 = liVP;
liVP = (_e793 - (vec2<f32>(-0.02f, 0.74f) * _e789));
}
let _e795 = (_e790 > 0f);
phi_8606_ = 1f;
if _e795 {
let _e797 = (*p_11)[1u];
let _e801 = (1f / max((1f - (1.55f * _e797)), 0.1f));
let _e802 = mix(1f, _e801, _e790);
let _e803 = (*p_11);
let _e805 = (*p_11)[0u];
let _e806 = (*p_11)[1u];
(*p_11) = mix(_e803, (vec2<f32>(_e805, ((1.3f * _e806) - 0.03f)) * _e801), vec2(_e790));
let _e813 = liPx;
liPx = (_e813 * _e802);
phi_8606_ = _e802;
}
let _e816 = phi_8606_;
let _e819 = given.uOwn[3i];
let _e820 = (_e819 != 0f);
if _e820 {
let _e821 = liFar;
let _e824 = given.uKind[0i];
let _e827 = liD;
let _e830 = liW;
liFar = mix(mix(_e821, ((_e824 * _e824) * 0.14f), vec3(_e827)), vec3<f32>(0.6f, 0.72f, 0.78f), vec3(_e830));
let _e833 = liAb;
let _e836 = given.uKind[1i];
let _e840 = liD;
let _e843 = liW;
liAb = mix(mix(_e833, ((vec3<f32>(1f, 1f, 1f) - (_e836 * 0.85f)) * 2.6f), vec3(_e840)), vec3<f32>(0.5f, 0.22f, 0.15f), vec3(_e843));
}
let _e847 = given.uTravel;
let _e857 = given.uTime;
liCam = (vec2<f32>((0.07f * sin((_e847 * 0.023f))), (0.05f * sin(((_e847 * 0.017f) + 1f)))) + vec2<f32>((0.006f * sin((_e857 * 0.11f))), (0.005f * cos((_e857 * 0.087f)))));
let _e867 = given.uSpace;
liDeep = (0.62f + (0.3f * _e867));
let _e870 = (*p_11);
let _e871 = liCam;
let _e872 = (_e870 + _e871);
w1_ = _e872;
let _e873 = liVP;
let _e874 = liCam;
let _e876 = (*p_11);
let _e877 = liVP;
let _e880 = ((_e873 + _e874) + ((_e876 - _e877) * 1.35f));
let _e881 = liVP;
let _e882 = liCam;
let _e884 = (*p_11);
let _e885 = liVP;
let _e888 = ((_e881 + _e882) + ((_e884 - _e885) * 1.8f));
param_436 = ((_e880 * 2.1f) + vec2<f32>(7f, 7f));
let _e891 = noise_f((&param_436));
param_437 = (_e880 * 5.3f);
let _e894 = noise_f((&param_437));
let _e896 = ((_e891 * 0.65f) + (_e894 * 0.35f));
param_438 = ((_e888 * 1.5f) + vec2<f32>(3f, 3f));
let _e899 = noise_f((&param_438));
let _e900 = (*p_11);
let _e901 = (_e900 - vec2<f32>(0.62f, 0.5f));
let _e902 = dot(_e901, _e901);
let _e905 = exp((_e902 * -2.4f));
param_439 = 0.35f;
param_440 = 0.8f;
param_441 = _e899;
let _e906 = liS_f((&param_439), (&param_440), (&param_441));
let _e909 = given.uLow;
param_442 = 0i;
let _e914 = liHue_f((&param_442));
let _e916 = given.uDrone;
param_443 = 0.2f;
param_444 = 0.8f;
param_445 = _e899;
let _e919 = liS_f((&param_443), (&param_444), (&param_445));
param_446 = 0.45f;
param_447 = 0.85f;
param_448 = _e896;
let _e923 = liS_f((&param_446), (&param_447), (&param_448));
let _e928 = given.uLevel;
let _e932 = (((vec3<f32>(0.0004f, 0.006f, 0.0058f) + ((vec3<f32>(0.0006f, 0.018f, 0.014f) * _e906) * (0.5f + (0.6f * _e909)))) + (((_e914 * _e916) * 0.05f) * _e919)) + ((vec3<f32>(0.002f, 0.105f, 0.105f) * ((_e905 * 1.5f) + (0.1f * _e923))) * (0.5f + (0.7f * _e928))));
bl_1 = vec4<f32>(0f, 0f, 0f, 0f);
phi_8567_ = _e932;
if _e820 {
let _e935 = given.uKind[0i];
let _e942 = given.uKind[1i];
param_449 = 0.35f;
param_450 = 0.85f;
param_451 = _e896;
let _e944 = liS_f((&param_449), (&param_450), (&param_451));
let _e951 = given.uPad;
let _e960 = given.uKind[2i];
param_452 = ((_e888 * 2.6f) + vec2<f32>(11f, 11f));
let _e965 = noise_f((&param_452));
param_453 = 0.5f;
param_454 = 0.9f;
param_455 = _e965;
let _e966 = liS_f((&param_453), (&param_454), (&param_455));
let _e969 = given.uTexture;
let _e983 = liD;
let _e986 = liW;
phi_8567_ = mix(mix(_e932, ((((_e935 * _e935) * (0.06f + (0.2f * _e899))) + ((_e942 * _e942) * (((0.5f * _e944) * (0.5f + (0.5f * _e928))) + ((1.1f * _e905) * (0.4f + (0.6f * _e951)))))) + ((((_e960 * _e960) * 0.3f) * _e966) * (0.3f + _e969))), vec3(_e983)), ((vec3<f32>(0.85f, 0.97f, 1.02f) * (((0.62f + (0.25f * _e896)) + (0.16f * _e899)) + (0.25f * _e905))) * (0.85f + (0.2f * _e928))), vec3(_e986));
}
let _e990 = phi_8567_;
let _e993 = given.uOwn[6i];
let _e994 = (_e993 < 0f);
phi_8568_ = _e990;
if _e994 {
let _e996 = ((_e786 - vec2<f32>(0.22f, -0.16f)) * vec2<f32>(0.8f, 1f));
let _e997 = dot(_e996, _e996);
param_456 = 1i;
let _e1002 = liHue_f((&param_456));
let _e1005 = liD;
let _e1015 = given.uCue;
phi_8568_ = (_e990 + ((((mix(vec3<f32>(0.25f, 0.85f, 0.7f), ((_e1002 * 1.5f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((0.4f + (0.5f * _e1005)))) * -(_e993)) * exp((_e997 * -2.6f))) * ((0.25f + (0.55f * _e928)) + (0.35f * _e1015))) * (0.6f + (0.7f * _e896))));
}
let _e1024 = phi_8568_;
let _e1027 = given.uOwn[7i];
let _e1028 = (_e1027 < 0f);
phi_8569_ = _e1024;
if _e1028 {
param_457 = _e1024;
let _e1030 = (*p_11);
param_458 = _e1030;
param_459 = -(_e1027);
let _e1031 = liFish_f((&param_457), (&param_458), (&param_459));
phi_8569_ = _e1031;
}
let _e1033 = phi_8569_;
let _e1036 = given.uOwn[2i];
let _e1037 = (_e1036 > 0f);
phi_8589_ = _e1033;
if _e1037 {
param_460 = 0.35f;
let _e1038 = rot_f((&param_460));
let _e1039 = (_e872 * 5f);
param_461 = _e1039;
let _e1040 = noise_f((&param_461));
param_462 = (_e1039 + vec2<f32>(9f, 9f));
let _e1042 = noise_f((&param_462));
let _e1048 = ((_e1038 * (_e872 + ((vec2<f32>(_e1040, _e1042) - vec2<f32>(0.5f, 0.5f)) * 0.03f))) * 2.7f);
param_463 = 0.35f;
let _e1049 = rot_f((&param_463));
let _e1050 = (*p_11);
let _e1051 = liVP;
param_464 = _e1048;
param_465 = ((_e1049 * (_e1050 - _e1051)) * 2.7f);
let _e1055 = liBlocks_f((&param_464), (&param_465));
bl_1 = _e1055;
let _e1057 = bl_1[3u];
let _e1059 = i32((_e1057 * 3.99f));
let _e1060 = bl_1[3u];
let _e1064 = bl_1[1u];
let _e1066 = clamp((_e1064 / (0.55f + (0.35f * _e1060))), 0f, 1f);
let _e1069 = bl_1[1u];
let _e1072 = bl_1[1u];
param_466 = vec2<f32>(((dot(_e1048, vec2<f32>(13f, 9f)) * 2.2f) + (_e1069 * 26f)), (_e1072 * 5f));
let _e1075 = noise_f((&param_466));
let _e1076 = bl_1[1u];
let _e1078 = bl_1[3u];
param_467 = vec2<f32>(((_e1076 * 30f) + (4f * _e1078)), dot(_e1048, vec2<f32>(2f, -1.5f)));
let _e1083 = noise_f((&param_467));
let _e1085 = bl_1[2u];
let _e1086 = bl_1[2u];
param_468 = 0.55f;
param_469 = 0.85f;
param_470 = _e1083;
let _e1093 = liS_f((&param_468), (&param_469), (&param_470));
param_471 = _e1059;
let _e1098 = liHue_f((&param_471));
let _e1101 = liD;
let _e1106 = liW;
param_472 = _e1059;
let _e1111 = liLv_f((&param_472));
let _e1117 = given.uCue;
param_473 = 0.3f;
param_474 = 0.9f;
let _e1119 = bl_1[3u];
param_475 = _e1119;
let _e1120 = liS_f((&param_473), (&param_474), (&param_475));
let _e1127 = liFar;
param_476 = (((mix(mix(vec3<f32>(0.3f, 0.95f, 1f), ((_e1098 * 1.6f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.25f + (0.55f * _e1101)))), vec3<f32>(0.25f, 0.4f, 0.5f), vec3(_e1106)) * ((((0.1f + (0.8f * (_e1085 * _e1086))) * (0.55f + (0.5f * _e1075))) + ((0.25f * _e1093) * (1f - _e1066))) * (((0.55f + (0.5f * _e928)) + (0.6f * _e1111)) * ((0.5f + (1.1f * _e905)) + ((0.4f * _e1117) * _e1120))))) * 1.6f) + (_e1127 * 0.6f));
let _e1130 = bl_1[1u];
param_477 = _e1130;
let _e1131 = liDepth_f((&param_476), (&param_477));
param_478 = 1f;
param_479 = 0.55f;
param_480 = _e1066;
let _e1132 = liS_f((&param_478), (&param_479), (&param_480));
let _e1138 = bl_1[3u];
phi_8589_ = (mix(_e1033, _e1131, vec3(((_e1036 * _e1132) * 0.92f))) * (1f + ((_e1036 * 0.5f) * (_e1138 - 0.5f))));
}
let _e1144 = phi_8589_;
phi_8588_ = _e1144;
phi_8570_ = 0i;
loop {
let _e1146 = phi_8588_;
let _e1148 = phi_8570_;
local_21 = _e1146;
if (_e1148 < 5i) {
let _e1150 = (_e1148 > 1i);
phi_3615_ = _e1150;
if _e1150 {
phi_3615_ = (_e1027 <= 0f);
}
let _e1153 = phi_3615_;
if _e1153 {
break;
}
let _e1154 = f32(_e1148);
let _e1158 = (0.016f + (0.008f * _e1154));
let _e1159 = (_e1027 > 0f);
phi_8576_ = 0f;
phi_8574_ = _e1158;
phi_8573_ = (0.55f - (0.22f * _e1154));
if _e1159 {
phi_8572_ = _e1158;
if _e1150 {
phi_8572_ = 0.02f;
}
let _e1161 = phi_8572_;
let _e1165 = fract(((_e857 * 0.012f) + (_e1154 * 0.2f)));
phi_8576_ = (_e1027 * sin((3.1415927f * _e1165)));
phi_8574_ = (_e1161 * (1f + (1.1f * _e1027)));
phi_8573_ = (0.95f * (1f - _e1165));
}
let _e1175 = phi_8576_;
let _e1177 = phi_8574_;
let _e1179 = phi_8573_;
let _e1180 = liVP;
let _e1181 = liCam;
let _e1183 = (*p_11);
let _e1184 = liVP;
let _e1186 = (1f + _e1179);
param_481 = (0.4f + _e1154);
let _e1190 = rot_f((&param_481));
let _e1193 = ((_e1190 * ((_e1180 + _e1181) + ((_e1183 - _e1184) * _e1186))) / vec2(_e1177));
let _e1194 = floor(_e1193);
param_482 = (_e1194 + vec2((_e1154 * 17f)));
let _e1198 = hash22_f((&param_482));
h_2 = _e1198;
param_483 = (((_e1194 * _e1177) * 5f) + vec2((_e1154 * 9f)));
let _e1204 = noise_f((&param_483));
param_484 = 0.55f;
param_485 = 0.85f;
param_486 = _e1204;
let _e1205 = liS_f((&param_484), (&param_485), (&param_486));
let _e1209 = h_2[0u];
let _e1210 = step((1.02f - (0.75f * _e1205)), _e1209);
phi_8578_ = _e1210;
if _e1028 {
let _e1213 = h_2[1u];
phi_8578_ = (_e1210 * step(-(_e1027), (_e1213 + 0.001f)));
}
let _e1218 = phi_8578_;
phi_8577_ = _e1218;
if _e1159 {
let _e1219 = h_2[0u];
phi_8577_ = (step(0.6f, _e1219) * _e1175);
}
let _e1223 = phi_8577_;
let _e1225 = h_2[1u];
let _e1227 = h_2[1u];
let _e1229 = h_2[1u];
let _e1235 = (((0.05f + (((0.17f * _e1225) * _e1227) * _e1229)) * _e1223) * (1f + (1.4f * _e1175)));
let _e1245 = liPx;
let _e1249 = (((_e1245 * _e1186) / _e1177) / max(_e1235, 0.01f));
param_487 = (1f + _e1249);
param_488 = (1f - _e1249);
param_489 = (length(((fract(_e1193) - vec2<f32>(0.5f, 0.5f)) - ((_e1198.yx - vec2<f32>(0.5f, 0.5f)) * 0.4f))) / max(_e1235, 0.001f));
let _e1252 = liS_f((&param_487), (&param_488), (&param_489));
let _e1256 = given.uKeys;
let _e1260 = given.uHigh;
param_490 = (vec3<f32>(0.8f, 0.95f, 1f) * ((0.6f + (1.2f * _e1256)) + (0.5f * _e1260)));
param_491 = _e1179;
let _e1264 = liDepth_f((&param_490), (&param_491));
let _e1265 = h_2[1u];
local_24 = mix(_e1146, _e1264, vec3(((_e1252 * step(0.001f, _e1235)) * (0.35f + (0.4f * _e1265)))));
continue;
} else {
break;
}
continuing {
let _e1683 = local_24;
phi_8588_ = _e1683;
phi_8570_ = (_e1148 + 1i);
}
}
let _e1275 = local_21;
param_492 = _e1275;
let _e1276 = (*p_11);
param_493 = _e1276;
param_494 = vec2<f32>(0.62f, -0.3f);
param_495 = vec2<f32>(0.97f, 0.2431f);
param_496 = 30f;
param_497 = 0.2f;
param_498 = 0.2f;
param_499 = -1.4f;
param_500 = 0.9f;
param_501 = (0.1f + (0.4f * _e909));
let _e1277 = liCrack_f((&param_492), (&param_493), (&param_494), (&param_495), (&param_496), (&param_497), (&param_498), (&param_499), (&param_500), (&param_501));
param_502 = (_e880 * 110f);
let _e1279 = noise_f((&param_502));
let _e1282 = given.uOwn[0i];
let _e1283 = (_e1282 > 0f);
phi_8614_ = _e1277;
if _e1283 {
param_503 = _e1277;
let _e1284 = (*p_11);
param_504 = _e1284;
param_505 = _e1282;
let _e1285 = liMany_f((&param_503), (&param_504), (&param_505));
phi_8614_ = _e1285;
}
let _e1287 = phi_8614_;
phi_8613_ = _e1287;
phi_8596_ = 0i;
loop {
let _e1289 = phi_8613_;
let _e1291 = phi_8596_;
local_22 = _e1289;
local_26 = _e1289;
if (_e1291 < 8i) {
phi_8650_ = 1f;
if _e1028 {
phi_8650_ = (1f + _e1027);
}
let _e1295 = phi_8650_;
if (_e1282 < 0f) {
if (_e1291 == 4i) {
phi_8652_ = 0.9f;
} else {
phi_8652_ = select(-1f, 0.25f, ((_e1291 == 1i) || (_e1291 == 7i)));
}
let _e1303 = phi_8652_;
phi_8654_ = (_e1295 * (1f - (_e1282 * _e1303)));
} else {
phi_8655_ = _e1295;
if _e1283 {
phi_8655_ = (_e1295 * (1f - _e1282));
}
let _e1310 = phi_8655_;
phi_8654_ = _e1310;
}
let _e1312 = phi_8654_;
phi_8669_ = _e1289;
if (_e1312 > 0.05f) {
param_506 = _e1289;
let _e1314 = (*p_11);
param_507 = _e1314;
let _e1316 = table_2[_e1291];
param_508 = _e1316;
param_509 = _e1279;
param_510 = _e1312;
let _e1317 = liStack_f((&param_506), (&param_507), (&param_508), (&param_509), (&param_510));
phi_8669_ = _e1317;
}
let _e1319 = phi_8669_;
local_25 = _e1319;
continue;
} else {
break;
}
continuing {
let _e1696 = local_25;
phi_8613_ = _e1696;
phi_8596_ = (_e1291 + 1i);
}
}
let _e1706 = local_26;
phi_8615_ = _e1706;
if _e1037 {
let _e1323 = bl_1[0u];
let _e1324 = liPx;
param_511 = (0.022f * _e816);
param_512 = 0f;
param_513 = (_e1323 - (0.5f * _e1324));
let _e1327 = liS_f((&param_511), (&param_512), (&param_513));
let _e1331 = liW;
param_514 = (_e872 * 40f);
let _e1337 = noise_f((&param_514));
let _e1343 = local_22;
param_515 = 4i;
let _e1345 = liHue_f((&param_515));
let _e1347 = liHit;
let _e1350 = bl_1[3u];
let _e1354 = (*p_11);
let _e1355 = (*p_11);
let _e1356 = dot(_e1354, _e1355);
phi_8615_ = (mix(_e1343, mix((vec3<f32>(1.1f, 1.3f, 1.35f) * (0.6f + (0.5f * _e928))), vec3<f32>(0.1f, 0.2f, 0.25f), vec3(_e1331)), vec3((((_e1036 * _e1327) * 0.85f) * (0.4f + (0.6f * _e1337))))) + ((((_e1345 * _e1036) * _e1347) * ((0.25f * _e1350) + _e1327)) * exp((_e1356 * -5f))));
}
let _e1363 = phi_8615_;
let _e1364 = (0.25f * _e928);
let _e1367 = given.uCue;
param_516 = _e1363;
let _e1370 = (*p_11);
param_517 = _e1370;
param_518 = vec2<f32>(0f, 0.14f);
param_519 = vec2<f32>(0.8575f, 0.5145f);
param_520 = 3f;
param_521 = 0.4f;
param_522 = 0.2f;
param_523 = -1.1f;
param_524 = 1.3f;
param_525 = ((0.15f + _e1364) + (1.3f * _e1367));
let _e1371 = liCrack_f((&param_516), (&param_517), (&param_518), (&param_519), (&param_520), (&param_521), (&param_522), (&param_523), (&param_524), (&param_525));
let _e1373 = given.uMid;
param_526 = _e1371;
let _e1376 = (*p_11);
param_527 = _e1376;
param_528 = vec2<f32>(0.33f, 0.34f);
param_529 = vec2<f32>(0.47f, -0.8827f);
param_530 = 63f;
param_531 = 0.5f;
param_532 = 0.05f;
param_533 = 0.02f;
param_534 = 1.2f;
param_535 = (0.1f + (0.2f * _e1373));
let _e1377 = liCrack_f((&param_526), (&param_527), (&param_528), (&param_529), (&param_530), (&param_531), (&param_532), (&param_533), (&param_534), (&param_535));
let _e1378 = (*p_11);
param_536 = _e1378;
param_537 = vec2<f32>(0.33f, 0.3f);
param_538 = vec2<f32>(0.9701f, -0.2425f);
param_539 = 4f;
param_540 = 0.75f;
param_541 = 0.8f;
let _e1379 = liHair_f((&param_536), (&param_537), (&param_538), (&param_539), (&param_540), (&param_541));
let _e1382 = (*p_11);
param_542 = _e1382;
param_543 = vec2<f32>(0.47f, 0.04f);
param_544 = vec2<f32>(-0.6402f, -0.7682f);
param_545 = 19f;
param_546 = 0.6f;
param_547 = 0.7f;
let _e1383 = liHair_f((&param_542), (&param_543), (&param_544), (&param_545), (&param_546), (&param_547));
let _e1389 = mix(_e1377, vec3<f32>(0.5f, 0.75f, 0.78f), vec3((((0.5f * _e1379.x) + (0.4f * _e1383.x)) * 0.6f)));
let _e1390 = liHit;
phi_8619_ = _e1389;
if (_e1390 > 0.002f) {
let _e1392 = liHit;
let _e1394 = (0.9f * (1f - _e1392));
phi_8618_ = 0f;
phi_8616_ = 0i;
loop {
let _e1397 = phi_8618_;
let _e1399 = phi_8616_;
local_23 = _e1397;
if (_e1399 < 3i) {
let _e1401 = f32(_e1399);
let _e1412 = (((_e1401 - 1.4f) + (0.3f * sin(((_e857 * 0.017f) + (_e1401 * 2.3f))))) + (0.3f * sin((_e857 * 0.011f))));
let _e1420 = liHit;
let _e1423 = (*p_11);
param_548 = _e1423;
param_549 = vec2<f32>(0.075f, 0f);
param_550 = vec2<f32>(cos(_e1412), sin(_e1412));
param_551 = (23f + (_e1401 * 7f));
param_552 = (0.34f + (0.07f * _e1401));
param_553 = (1f + (0.7f * _e1420));
let _e1424 = liHair_f((&param_548), (&param_549), (&param_550), (&param_551), (&param_552), (&param_553));
hb = _e1424;
let _e1426 = hb[0u];
let _e1429 = hb[1u];
param_554 = (0.3f + _e1394);
param_555 = (_e1394 + 0.18f);
param_556 = (_e1429 * (1f + (0.2f * _e1401)));
let _e1433 = liS_f((&param_554), (&param_555), (&param_556));
local_27 = (_e1397 + (_e1426 * _e1433));
continue;
} else {
break;
}
continuing {
let _e1709 = local_27;
phi_8618_ = _e1709;
phi_8616_ = (_e1399 + 1i);
}
}
let _e1437 = (*p_11);
let _e1438 = liCam;
let _e1440 = ((_e1437 + _e1438) - vec2<f32>(0.075f, 0f));
let _e1441 = liHit;
let _e1443 = dot(_e1440, _e1440);
let _e1450 = liHit;
let _e1455 = local_23;
let _e1457 = liHit;
phi_8619_ = mix((_e1389 + (((vec3<f32>(0.5f, 0.75f, 0.8f) * _e1441) * exp((_e1443 * -160f))) * 0.8f)), (vec3<f32>(1.6f, 1.75f, 1.8f) * (0.7f + (0.5f * _e1450))), vec3((clamp(_e1455, 0f, 1f) * clamp((_e1457 * 1.6f), 0f, 1f))));
}
let _e1464 = phi_8619_;
let _e1469 = (_e1464 + (((vec3<f32>(0.16f, 0.24f, 0.26f) * _e905) * _e905) * (0.12f + _e1364)));
let _e1470 = (_e993 > 0f);
phi_8632_ = _e1469;
if _e1470 {
let _e1471 = (_e786 - vec2<f32>(0.75f, 0.56f));
sv = _e1471;
let _e1472 = length(_e1471);
let _e1474 = sv[1u];
let _e1476 = sv[0u];
let _e1478 = atan2(_e1474, (_e1476 + 0.0001f));
param_557 = vec2<f32>((_e1478 * 14f), 3f);
let _e1481 = noise_f((&param_557));
param_558 = vec2<f32>((_e1478 * 37f), 9f);
let _e1485 = noise_f((&param_558));
let _e1487 = ((_e1481 * 0.6f) + (_e1485 * 0.4f));
param_559 = 3i;
let _e1488 = liHue_f((&param_559));
let _e1510 = liW;
phi_8632_ = (_e1469 + ((((mix(vec3<f32>(1.7f, 0.72f, 0.24f), (_e1488 * 1.8f), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e993) * ((exp((_e1472 * -1.9f)) * (0.25f + ((0.9f * _e1487) * _e1487))) + (0.9f * exp(((-(_e1472) * _e1472) * 9f))))) * ((0.35f + (0.5f * _e928)) + (0.3f * _e1367))) * (1f - (0.45f * _e1510))));
}
let _e1516 = phi_8632_;
let _e1518 = (*p_11)[1u];
let _e1522 = w1_[0u];
let _e1523 = ((-0.3f + (0.5f * _e1518)) - _e1522);
let _e1526 = given.uOwn[4i];
phi_8626_ = _e1523;
if (_e1526 != 0f) {
let _e1528 = (_e1526 > 0f);
phi_8621_ = 0f;
if _e1528 {
param_560 = (_e872 * 3f);
let _e1540 = noise_f((&param_560));
phi_8621_ = ((min((length(((_e872 - vec2<f32>(0.28f, -0.04f)) * vec2<f32>(0.95f, 1.25f))) - 0.34f), (length(((_e872 - vec2<f32>(-0.55f, 0.3f)) * vec2<f32>(1.1f, 1.5f))) - 0.15f)) * 1.3f) + (0.12f * (_e1540 - 0.5f)));
}
let _e1545 = phi_8621_;
if _e1528 {
phi_8622_ = mix(_e1523, _e1545, _e1526);
} else {
phi_8622_ = (_e1523 + (_e1526 * 2.2f));
}
let _e1550 = phi_8622_;
phi_8626_ = _e1550;
}
let _e1552 = phi_8626_;
let _e1559 = given.uTone;
let _e1562 = (mix(vec3<f32>(0.5f, 0.62f, 0.8f), vec3<f32>(1.5f, 1.3f, 1.08f), vec3(clamp((0.2f + (0.8f * _e928)), 0f, 1f))) * (0.85f + (0.3f * _e1559)));
phi_8623_ = _e1562;
if _e1470 {
phi_8623_ = mix(_e1562, vec3<f32>(1.8f, 0.85f, 0.5f), vec3((0.6f * _e993)));
}
let _e1567 = phi_8623_;
phi_8627_ = _e1567;
if (_e819 < 0f) {
let _e1571 = given.uKind[1i];
let _e1574 = liD;
phi_8627_ = mix(_e1567, (_e1567 * (_e1571 + vec3<f32>(0.25f, 0.25f, 0.25f))), vec3((0.75f * _e1574)));
}
let _e1579 = phi_8627_;
phi_8637_ = _e1516;
if (_e1552 > -0.3f) {
param_561 = _e872;
let _e1581 = liDrift_f((&param_561));
param_562 = -0.3f;
param_563 = -0.18f;
param_564 = _e1552;
let _e1582 = liS_f((&param_562), (&param_563), (&param_564));
let _e1586 = ((_e1552 * 2.2f) + ((_e1581 - 0.42f) * 1.3f));
param_565 = floor(((_e872 + vec2<f32>(3f, 3f)) * 420f));
let _e1590 = hash21_f((&param_565));
param_566 = 0.75f;
let _e1591 = rot_f((&param_566));
param_567 = (((_e1591 * _e872) * vec2<f32>(5f, 44f)) + vec2((2f * _e1581)));
let _e1597 = noise_f((&param_567));
param_568 = -0.02f;
param_569 = 0.16f;
param_570 = ((_e1586 + (0.12f * (_e1597 - 0.5f))) + (0.03f * (_e1590 - 0.5f)));
let _e1604 = liS_f((&param_568), (&param_569), (&param_570));
param_571 = -0.5f;
param_572 = 0f;
param_573 = _e1586;
let _e1605 = liS_f((&param_571), (&param_572), (&param_573));
param_574 = 0.5f;
param_575 = 0.95f;
param_576 = _e1597;
let _e1607 = liS_f((&param_574), (&param_575), (&param_576));
param_577 = (_e872 + vec2<f32>(0.01f, 0f));
let _e1615 = liDrift_f((&param_577));
param_578 = (_e872 + vec2<f32>(0f, 0.01f));
let _e1618 = liDrift_f((&param_578));
sl = ((vec2<f32>((_e1615 - _e1581), (_e1618 - _e1581)) * vec2<f32>(100f, 100f)) * 0.48f);
param_579 = 0.3f;
param_580 = 0f;
param_581 = _e1586;
let _e1623 = liS_f((&param_579), (&param_580), (&param_581));
let _e1626 = sl[0u];
sl[0u] = (_e1626 - (0.45f * _e1623));
let _e1628 = sl;
let _e1632 = clamp((0.36f - (dot(_e1628, vec2<f32>(0.85f, 0.5f)) * 0.6f)), 0f, 1f);
let _e1640 = ((vec3<f32>(0.1f, 0.17f, 0.27f) * (0.7f + (0.5f * _e1581))) + (((_e1579 * _e1632) * (0.5f + _e1632)) * 1.2f));
phi_8635_ = _e1640;
if _e994 {
phi_8635_ = (_e1640 * (1f + (0.72f * _e993)));
}
let _e1645 = phi_8635_;
phi_8637_ = mix(_e1516, (_e1645 * (0.9f + (0.2f * _e1590))), vec3((max(_e1604, (((0.42f * _e1605) * _e1607) * (0.7f + (0.5f * _e1590)))) * _e1582)));
}
let _e1652 = phi_8637_;
phi_8649_ = _e1652;
if _e795 {
let _e1655 = given.uKind[1i];
let _e1659 = liD;
let _e1663 = liW;
param_582 = 1.5f;
param_583 = 5.5f;
param_584 = _e816;
let _e1669 = liS_f((&param_582), (&param_583), (&param_584));
phi_8649_ = mix(_e1652, (mix(mix(vec3<f32>(0.12f, 0.2f, 0.24f), (((_e1655 * _e1655) * 0.5f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3((0.6f * _e1659))), vec3<f32>(0.75f, 0.8f, 0.84f), vec3(_e1663)) * (0.6f + (0.5f * _e928))), vec3(((_e790 * _e1669) * 0.85f)));
}
let _e1675 = phi_8649_;
return _e1675;
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_585: vec2<f32>;
var param_586: vec2<f32>;
var param_587: vec3<f32>;
var phi_9080_: vec3<f32>;
let _e635 = given.uRes[1u];
liPx = (1f / _e635);
let _e639 = given.uOwn[3i];
liW = max(_e639, 0f);
liD = max(-(_e639), 0f);
let _e644 = given.uVar;
let _e645 = (_e644 < 0.5f);
if _e645 {
let _e648 = given.uOwn[1i];
liL = max(_e648, 0f);
liT = max(-(_e648), 0f);
} else {
liT = 0f;
liL = 0f;
}
let _e653 = given.uHits;
let _e655 = given.uCue;
liHit = (_e653 * (1f - clamp((2f * _e655), 0f, 1f)));
if _e645 {
let _e660 = (*p_12);
param_585 = _e660;
let _e661 = liDown_f((&param_585));
phi_9080_ = _e661;
} else {
let _e662 = (*p_12);
param_586 = _e662;
let _e663 = liSkate_f((&param_586));
phi_9080_ = _e663;
}
let _e665 = phi_9080_;
let _e666 = (*p_12);
let _e668 = ((_e666 - vec2<f32>(0.1f, -0.52f)) * vec2<f32>(1.7f, 2.6f));
let _e670 = given.uMic;
let _e672 = dot(_e668, _e668);
param_587 = mix(_e665, vec3<f32>(0.42f, 0.5f, 0.56f), vec3(((0.55f * _e670) * exp((_e672 * -2f)))));
let _e679 = screenOf_f((&param_587));
return _e679;
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_588: f32;
var phi_9081_: f32;
let _e633 = given.uStand[0u];
param_588 = _e633;
let _e634 = rot_f((&param_588));
let _e635 = (*p_13);
(*p_13) = (_e634 * _e635);
let _e639 = given.uBend[0u];
if (_e639 > 1.5f) {
let _e641 = (6.2831855f / _e639);
let _e642 = (*p_13);
let _e643 = length(_e642);
if (_e643 > 0.00001f) {
let _e646 = (*p_13)[1u];
let _e648 = (*p_13)[0u];
phi_9081_ = atan2(_e646, _e648);
} else {
phi_9081_ = 0f;
}
let _e651 = phi_9081_;
let _e658 = abs(((_e651 - (floor((_e651 / _e641)) * _e641)) - (3.1415927f / _e639)));
(*p_13) = (vec2<f32>(cos(_e658), sin(_e658)) * _e643);
}
let _e665 = given.uBend[1u];
let _e667 = (*p_13);
let _e668 = (*p_13);
let _e673 = (*p_13);
(*p_13) = (_e673 * max(0.2f, (1f + ((0.55f * _e665) * dot(_e667, _e668)))));
let _e677 = given.uBend[2u];
let _e680 = (*p_13)[1u];
let _e683 = given.uTime;
let _e687 = (*p_13)[1u];
let _e695 = (*p_13)[0u];
let _e700 = (*p_13)[0u];
let _e709 = (*p_13);
(*p_13) = (_e709 + (vec2<f32>((sin(((_e680 * 9f) + (_e683 * 0.53f))) + (0.6f * sin(((_e687 * 21f) - (_e683 * 0.71f))))), (sin(((_e695 * 8f) - (_e683 * 0.47f))) + (0.6f * sin(((_e700 * 19f) + (_e683 * 0.67f)))))) * (0.02f * _e677)));
let _e711 = (*p_13);
let _e714 = given.uStand[3u];
let _e718 = given.uStand;
return ((_e711 / vec2(_e714)) + _e718.yz);
}
fn main_1() {
var param_589: vec2<f32>;
var param_590: vec2<f32>;
var param_591: vec3<f32>;
var param_592: vec2<f32>;
var param_593: vec3<f32>;
var param_594: f32;
var param_595: vec3<f32>;
var param_596: vec2<f32>;
var phi_8496_: vec2<f32>;
var phi_8497_: vec3<f32>;
let _e638 = gl_FragCoord_1[0u];
let _e641 = given.uRes[1u];
let _e643 = gl_FragCoord_1[1u];
let _e645 = gl_FragCoord_1;
let _e650 = vec4<f32>(_e638, (_e641 - _e643), _e645.z, _e645.w).xy;
let _e652 = given.uRes;
let _e656 = ((_e650 - (_e652 * 0.5f)) / vec2(_e641));
let _e658 = given.uSize;
let _e661 = (_e656 / vec2((0.5f + _e658)));
let _e663 = given.uWorld;
let _e664 = (_e663 > 0.5f);
phi_8496_ = _e661;
if _e664 {
param_589 = _e661;
let _e665 = worldStand_f((&param_589));
phi_8496_ = _e665;
}
let _e667 = phi_8496_;
param_590 = _e667;
let _e668 = render_f((&param_590));
let _e669 = max(_e668, vec3<f32>(0f, 0f, 0f));
phi_8497_ = _e669;
if _e664 {
param_591 = _e669;
param_592 = _e656;
let _e670 = worldColour_f((&param_591), (&param_592));
phi_8497_ = _e670;
}
let _e672 = phi_8497_;
param_593 = _e672;
let _e674 = given.uHue;
param_594 = _e674;
let _e675 = hueShift_f((&param_593), (&param_594));
param_595 = _e675;
let _e676 = grade_f((&param_595));
let _e678 = given.uTime;
param_596 = (_e650 + vec2((fract(_e678) * 91.7f)));
let _e683 = hash21_f((&param_596));
let _e688 = clamp((_e676 + vec3(((_e683 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e688.x, _e688.y, _e688.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
