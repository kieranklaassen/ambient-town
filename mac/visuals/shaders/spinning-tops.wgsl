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
var<private> ldDim: bool;
@group(0) @binding(0)
var<storage> given: U;
var<private> ldMany: bool;
var<private> ldSized: bool;
var<private> ldOther: bool;
var<private> ldMn: f32;
var<private> ldOne: f32;
var<private> LD_N: i32;
var<private> ldSc: vec2<f32>;
var<private> ldMs: f32;
var<private> LD_F: array<vec4<f32>, 60>;
var<private> LD_O: vec3<f32>;
var<private> LD_INK: vec3<f32>;
var<private> LD_P: array<vec3<f32>, 50>;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> ldK: array<i32, 10>;
var<private> ldA: array<vec3<f32>, 10>;
var<private> ldC: array<vec3<f32>, 10>;
var<private> ldF: array<vec4<f32>, 6>;
var<private> ldS: f32;
var<private> ldV: array<f32, 5>;
var<private> ldQ: array<vec2<f32>, 10>;
var<private> ldBx: vec3<f32>;
var<private> ldBy: vec3<f32>;
var<private> ldE: vec2<f32>;
var<private> ldG: array<vec3<f32>, 10>;
var<private> ldH: array<vec2<f32>, 5>;
var<private> ldW: array<vec4<f32>, 10>;
var<private> ldRo: vec3<f32>;
var<private> ldRd: vec3<f32>;
var<private> ldN0_: vec3<f32>;
var<private> ldN1_: vec3<f32>;
var<private> ldPx: f32;
var<private> ldP: vec3<f32>;
var<private> ldL: vec3<f32>;
var<private> ldSoft: f32;
var<private> ldSh: f32;
var<private> ldAo: f32;
var<private> ldBl: vec3<f32>;
var<private> ldNo: vec3<f32>;
var<private> ldGp: vec3<f32>;
var<private> ldGa: vec3<f32>;
var<private> ldGw: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e595 = (*p);
(*p) = fract((_e595 * vec2<f32>(105.354f, 406.228f)));
let _e598 = (*p);
let _e599 = (*p);
let _e602 = (*p);
(*p) = (_e602 + vec2(dot(_e598, (_e599 + vec2<f32>(47.04f, 47.04f)))));
let _e606 = (*p)[0u];
let _e608 = (*p)[1u];
return fract((_e606 * _e608));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e595 = (*c);
let _e603 = (*c)[2u];
let _e607 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e595.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e607)) * _e603);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e597 = (*c_1);
let _e602 = (*c_1);
let _e608 = (*c_1)[2u];
let _e610 = (*c_1)[1u];
let _e613 = mix(vec4<f32>(_e597.z, _e597.y, -1f, 0.6666667f), vec4<f32>(_e602.y, _e602.z, 0f, -0.33333334f), vec4(step(_e608, _e610)));
q = _e613;
let _e616 = (*c_1)[0u];
let _e621 = (*c_1)[0u];
let _e626 = q[0u];
let _e627 = (*c_1)[0u];
r = mix(vec4<f32>(_e613.x, _e613.y, _e613.w, _e616), vec4<f32>(_e621, _e613.y, _e613.z, _e613.x), vec4(step(_e626, _e627)));
let _e632 = r[0u];
let _e634 = r[3u];
let _e636 = r[1u];
let _e638 = (_e632 - min(_e634, _e636));
let _e640 = r[2u];
let _e641 = r[3u];
let _e642 = r[1u];
let _e649 = r[0u];
let _e652 = r[0u];
return vec3<f32>(abs((_e640 + ((_e641 - _e642) / ((6f * _e638) + 0.000001f)))), (_e638 / (_e649 + 0.000001f)), _e652);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_9290_: bool;
let _e599 = given.uCalm;
let _e600 = (_e599 <= 0f);
phi_9290_ = _e600;
if _e600 {
let _e602 = given.uPull;
phi_9290_ = (_e602 <= 0f);
}
let _e605 = phi_9290_;
if _e605 {
let _e606 = (*c_2);
return _e606;
}
let _e607 = (*c_2);
param = _e607;
let _e608 = gradeToHsv_f((&param));
h = _e608;
let _e610 = given.uArcMid;
let _e612 = given.uArcWide;
let _e614 = h[0u];
let _e622 = h[1u];
let _e625 = h[2u];
param_1 = vec3<f32>(fract((_e610 + (_e612 * sin((6.2831855f * (_e614 - 0.32f)))))), (_e622 * 0.9f), _e625);
let _e627 = gradeToRgb_f((&param_1));
let _e628 = (*c_2);
let _e630 = given.uPull;
(*c_2) = mix(_e628, _e627, vec3(_e630));
let _e633 = (*c_2);
let _e635 = (*c_2);
(*c_2) = mix(_e635, vec3(dot(_e633, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e599));
let _e639 = min(_e599, 0.5f);
let _e640 = (*c_2);
return ((_e640 * (1f - (0.2f * _e639))) + vec3((0.024f * _e639)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e596 = (*turn);
let _e597 = (_e596 * 6.2831855f);
let _e598 = cos(_e597);
let _e599 = (*c_3);
let _e601 = (*c_3);
let _e606 = (*c_3);
return (((_e599 * _e598) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e601) * sin(_e597))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e606)) * (1f - _e598)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e595 = (*c_4);
return dot(_e595, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_10271_: f32;
var phi_10272_: vec3<f32>;
var phi_10273_: f32;
let _e599 = (*c_5);
let _e603 = given.uTouch[0u];
(*c_5) = (min(_e599, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e603)));
let _e607 = (*c_5);
let _e610 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e607, vec3((1f + (select(1.1f, 0.7f, (_e610 < 0f)) * _e610)))), vec3<f32>(0f, 0f, 0f));
let _e618 = (*c_5);
param_2 = _e618;
let _e619 = worldLight_f((&param_2));
let _e622 = given.uTouch[3u];
phi_10271_ = _e619;
if (_e622 > 0f) {
let _e624 = (*c_5);
(*c_5) = max((_e624 + vec3((_e622 * (1f - (2f * min(_e619, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e632 = (*c_5);
param_3 = _e632;
let _e633 = worldLight_f((&param_3));
phi_10271_ = _e633;
}
let _e635 = phi_10271_;
let _e637 = given.uToned;
if (_e637 > 0f) {
let _e639 = clamp(_e635, 0f, 1f);
if (_e639 < 0.5f) {
let _e643 = given.uTones[0i];
let _e646 = given.uTones[1i];
phi_10272_ = mix(_e643, _e646, vec3(smoothstep(0f, 0.5f, _e639)));
} else {
let _e652 = given.uTones[1i];
let _e655 = given.uTones[2i];
phi_10272_ = mix(_e652, _e655, vec3(smoothstep(0.5f, 1f, _e639)));
}
let _e660 = phi_10272_;
let _e661 = (*c_5);
(*c_5) = mix(_e661, _e660, vec3(_e637));
}
let _e664 = (*c_5);
param_4 = _e664;
let _e665 = worldLight_f((&param_4));
let _e667 = (*c_5);
let _e670 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e665), _e667, vec3((1f + (select(1.2f, 1f, (_e670 < 0f)) * _e670)))), vec3<f32>(0f, 0f, 0f));
let _e680 = given.uMist[3u];
if (_e680 > 0f) {
let _e683 = (*p_1)[1u];
let _e685 = clamp((0.5f + _e683), 0f, 1f);
let _e687 = given.uMistFrom;
if (_e687 < 0f) {
phi_10273_ = mix(1f, (1f - _e685), -(_e687));
} else {
phi_10273_ = mix(1f, _e685, _e687);
}
let _e694 = phi_10273_;
let _e695 = (*c_5);
let _e697 = given.uMist;
(*c_5) = mix(_e695, _e697.xyz, vec3(clamp((_e680 * mix(1f, (1.4f * _e694), abs(_e687))), 0f, 1f)));
}
let _e706 = (*c_5);
let _e708 = given.uEdge;
let _e709 = (*p_1);
return (_e706 * (1f - (_e708 * smoothstep(0.3f, 1.05f, length((_e709 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e595 = (*light);
(*light) = max(_e595, vec3<f32>(0f, 0f, 0f));
let _e597 = (*light);
let _e598 = (*light);
let _e602 = (*light);
(*light) = ((_e597 * (vec3<f32>(1f, 1f, 1f) + (_e598 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e602));
let _e605 = (*light);
return pow(_e605, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn ldOff_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e597 = (*a);
let _e598 = (*b);
let _e599 = (*x);
return (1f - smoothstep(_e597, _e598, _e599));
}
fn ldPool_f(pos: ptr<function, vec3<f32>>, b_1: ptr<function, bool>) -> f32 {
var q_1: vec2<f32>;
var d: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var phi_9733_: vec2<f32>;
var phi_9734_: f32;
var phi_9735_: f32;
var phi_9736_: f32;
let _e607 = (*b_1);
if _e607 {
let _e608 = (*pos);
let _e610 = ldL;
let _e613 = ldL[2u];
let _e617 = (*pos)[2u];
phi_9733_ = (_e608.xy - ((_e610.xy / vec2(_e613)) * (_e617 - 1.7f)));
} else {
let _e621 = (*pos);
let _e623 = ldL;
let _e626 = ldL[1u];
let _e630 = (*pos)[1u];
phi_9733_ = (_e621.xz - ((_e623.xz / vec2(_e626)) * _e630));
}
let _e634 = phi_9733_;
q_1 = _e634;
let _e635 = ldL;
d = normalize(_e635.xz);
let _e639 = given.uSpace;
let _e640 = mix(0.2f, 0.5f, _e639);
let _e641 = (*b_1);
if _e641 {
let _e643 = q_1[0u];
let _e645 = q_1[1u];
phi_9734_ = ((_e643 + (0.5f * _e645)) - 0.5f);
} else {
let _e650 = d[1u];
let _e653 = d[0u];
phi_9734_ = dot(_e634, vec2<f32>(-(_e650), _e653));
}
let _e657 = phi_9734_;
param_5 = (1.9f - _e640);
param_6 = (2.2f + _e640);
param_7 = _e657;
let _e663 = ldOff_f((&param_5), (&param_6), (&param_7));
let _e667 = (*b_1);
param_8 = 0f;
param_9 = (0.2f + (_e640 * 0.5f));
param_10 = (abs((_e657 - select(1.02f, 0.75f, _e667))) - 0.02f);
let _e672 = ldOff_f((&param_8), (&param_9), (&param_10));
let _e675 = ((smoothstep((-2.4f - _e640), (-2.1f + _e640), _e657) * _e663) * (1f - (0.72f * _e672)));
let _e676 = (*b_1);
if _e676 {
param_11 = (0.4f - _e640);
param_12 = (0.7f + _e640);
let _e681 = q_1[1u];
param_13 = _e681;
let _e682 = ldOff_f((&param_11), (&param_12), (&param_13));
phi_9735_ = (0.16f + ((0.84f * _e675) * _e682));
} else {
phi_9735_ = (0.1f + (0.9f * _e675));
}
let _e688 = phi_9735_;
let _e691 = given.uOwn[3i];
if (_e691 > 0f) {
phi_9736_ = mix(_e688, 1f, _e691);
} else {
phi_9736_ = _e688;
}
let _e695 = phi_9736_;
return _e695;
}
fn ldLobe_f(wide: ptr<function, f32>, c_6: ptr<function, f32>) -> f32 {
let _e596 = (*c_6);
let _e597 = (*c_6);
let _e598 = (_e596 * _e597);
let _e599 = (*wide);
let _e600 = (*c_6);
return (_e599 + ((0.035f * _e600) * ((((16f * _e598) * _e598) - (20f * _e598)) + 5f)));
}
fn ldCast_f(i: ptr<function, i32>, b_2: ptr<function, bool>, me: ptr<function, bool>, L: ptr<function, vec3<f32>>, C: ptr<function, vec3<f32>>, A: ptr<function, vec3<f32>>, W: ptr<function, vec4<f32>>) {
var t: vec3<f32>;
var pen: vec3<f32>;
var rr: vec3<f32>;
var dk: vec3<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var d_1: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var phi_9597_: f32;
var phi_9598_: f32;
var phi_9600_: f32;
var phi_9599_: f32;
var phi_9601_: f32;
var phi_9602_: f32;
var phi_9603_: f32;
var phi_4319_: bool;
var phi_4320_: bool;
var phi_4326_: bool;
var phi_4376_: bool;
var phi_9604_: f32;
var phi_9605_: f32;
var phi_4500_: bool;
var phi_4501_: bool;
let _e617 = ldP;
let _e618 = (*C);
let _e619 = (_e617 - _e618);
let _e620 = (*A);
let _e621 = (*b_2);
if _e621 {
phi_9597_ = 0f;
} else {
let _e623 = (*W)[0u];
phi_9597_ = _e623;
}
let _e625 = phi_9597_;
let _e627 = (_e619 - (_e620 * _e625));
let _e628 = (*A);
let _e629 = dot(_e619, _e628);
let _e630 = ldL;
let _e631 = (*A);
let _e632 = dot(_e630, _e631);
let _e633 = dot(_e627, _e627);
let _e634 = (*me);
let _e636 = select(0f, 1f, !(_e634));
let _e637 = (*A);
let _e639 = (_e619 - (_e637 * _e629));
let _e640 = ldL;
let _e641 = (*A);
let _e643 = (_e640 - (_e641 * _e632));
let _e645 = (*W)[0u];
let _e646 = (*b_2);
if _e646 {
let _e647 = (*W)[0u];
phi_9598_ = -(_e647);
} else {
let _e649 = (*W)[0u];
phi_9598_ = _e649;
}
let _e651 = phi_9598_;
let _e657 = ((vec2<f32>(_e645, _e651) - vec2(_e629)) / vec2(max(_e632, 0.05f)));
let _e666 = vec3<f32>(_e657.x, _e657.y, max((-(dot(_e639, _e643)) / (dot(_e643, _e643) + 0.0001f)), 0f));
t = _e666;
let _e668 = ldSoft;
let _e670 = (vec3<f32>(0.015f, 0.015f, 0.015f) + (max(_e666, vec3<f32>(0f, 0f, 0f)) * _e668));
pen = _e670;
let _e672 = t[2u];
let _e674 = (_e629 + (_e632 * _e672));
let _e675 = (*W);
let _e677 = (*b_2);
if _e677 {
let _e679 = (*W)[0u];
if (abs(_e674) < _e679) {
let _e682 = (*W)[2u];
phi_9600_ = _e682;
} else {
phi_9600_ = 0.06f;
}
let _e684 = phi_9600_;
phi_9601_ = _e684;
} else {
let _e685 = (*W)[0u];
if (_e674 < _e685) {
let _e688 = (*W)[1u];
let _e693 = (*W)[0u];
phi_9599_ = ((min((0.6f * _e688), 0.23f) * max(_e674, 0f)) / _e693);
} else {
let _e696 = (*W)[2u];
phi_9599_ = _e696;
}
let _e698 = phi_9599_;
phi_9601_ = _e698;
}
let _e700 = phi_9601_;
let _e702 = vec3<f32>(_e675.y, _e675.y, _e700);
rr = _e702;
let _e704 = t[0u];
let _e706 = (_e639 + (_e643 * _e704));
let _e708 = t[1u];
let _e710 = (_e639 + (_e643 * _e708));
let _e711 = t[2u];
let _e713 = (_e639 + (_e643 * _e711));
let _e714 = (_e702 + _e670);
dk = (clamp((((_e714 * _e714) - vec3<f32>(dot(_e706, _e706), dot(_e710, _e710), dot(_e713, _e713))) / (((_e702 * 4f) * _e670) + vec3<f32>(0.0001f, 0.0001f, 0.0001f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * clamp(((_e666 * 25f) - vec3<f32>(0.5f, 0.5f, 0.5f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
let _e730 = (*b_2);
if _e730 {
phi_9602_ = 0f;
} else {
let _e732 = (*W)[3u];
phi_9602_ = (0.5f * _e732);
}
let _e735 = phi_9602_;
let _e738 = (*b_2);
if _e738 {
let _e740 = (*W)[3u];
phi_9603_ = _e740;
} else {
let _e742 = (*W)[3u];
phi_9603_ = (0.5f * _e742);
}
let _e745 = phi_9603_;
let _e748 = pen[2u];
let _e754 = rr[2u];
let _e755 = pen[2u];
let _e761 = dk[2u];
dk[2u] = (_e761 * (clamp((0.5f - ((abs((_e674 - _e735)) - _e745) / (2f * _e748))), 0f, 1f) * clamp((0.3f + (_e754 / _e755)), 0f, 1f)));
let _e763 = (*b_2);
let _e764 = !(_e763);
phi_4320_ = _e764;
if _e764 {
let _e765 = (*i);
let _e766 = (_e765 == 1i);
phi_4319_ = _e766;
if !(_e766) {
let _e768 = ldMany;
let _e769 = (*i);
phi_4319_ = (_e768 && (_e769 == 6i));
}
let _e773 = phi_4319_;
phi_4320_ = _e773;
}
let _e775 = phi_4320_;
phi_4326_ = _e775;
if _e775 {
let _e778 = given.uOwn[0i];
phi_4326_ = (_e778 == 0f);
}
let _e781 = phi_4326_;
if _e781 {
let _e782 = ldL;
let _e783 = dot(_e627, _e782);
let _e786 = ldSoft;
let _e788 = (0.02f + (max(-(_e783), 0f) * _e786));
let _e792 = (*W)[1u];
let _e794 = (*W)[1u];
let _e796 = ldL;
param_14 = (_e792 - _e788);
param_15 = (_e794 + _e788);
param_16 = length((_e627 - (_e796 * _e783)));
let _e800 = ldOff_f((&param_14), (&param_15), (&param_16));
let _e801 = ((_e636 * step(_e783, 0f)) * _e800);
dk[1u] = _e801;
dk[0u] = _e801;
}
let _e804 = ldSized;
phi_4376_ = _e804;
if _e804 {
let _e805 = (*i);
let _e806 = LD_N;
let _e811 = ldQ[min(_e805, (_e806 - 1i))][0u];
phi_4376_ = (_e811 < 0.02f);
}
let _e814 = phi_4376_;
if _e814 {
phi_9605_ = 0f;
} else {
let _e815 = (*b_2);
if _e815 {
let _e817 = ldE[0u];
let _e818 = ldE[0u];
let _e821 = (*C)[0u];
let _e824 = ldE[1u];
param_17 = (_e824 - 0.7f);
let _e826 = ldE[1u];
param_18 = _e826;
let _e827 = (*C)[0u];
param_19 = _e827;
let _e828 = ldOff_f((&param_17), (&param_18), (&param_19));
phi_9604_ = (smoothstep(_e817, (_e818 + 0.7f), _e821) * _e828);
} else {
phi_9604_ = 1f;
}
let _e831 = phi_9604_;
phi_9605_ = _e831;
}
let _e833 = phi_9605_;
let _e835 = dk[0u];
let _e837 = dk[1u];
let _e839 = dk[2u];
let _e841 = (_e833 * max(max(_e835, _e837), _e839));
let _e843 = (*W)[1u];
let _e844 = (*W)[1u];
let _e847 = (1f + (_e633 / (_e843 * _e844)));
let _e853 = ldSh;
ldSh = (_e853 * (1f - ((_e841 * _e841) * (3f - (2f * _e841)))));
let _e859 = ldAo;
ldAo = (_e859 * (1f - ((0.75f * _e833) / (_e847 * _e847))));
let _e862 = (*L);
let _e864 = ldNo;
let _e873 = (*W)[1u];
let _e881 = ldBl;
ldBl = (_e881 + ((((_e862 * (_e833 * _e636)) * clamp((0.35f - ((0.65f * dot(_e864, _e627)) * inverseSqrt((_e633 + 0.0001f)))), 0f, 1f)) * (_e873 + 0.3f)) / vec3((((_e633 * _e633) * 2.5f) + 0.6f))));
let _e883 = (*b_2);
let _e885 = (*i);
let _e887 = (!(_e883) && (_e885 < 5i));
phi_4501_ = _e887;
if _e887 {
let _e888 = ldSized;
let _e889 = !(_e888);
phi_4500_ = _e889;
if !(_e889) {
let _e891 = (*i);
let _e892 = LD_N;
let _e897 = ldQ[min(_e891, (_e892 - 1i))][0u];
phi_4500_ = (_e897 > 0.05f);
}
let _e900 = phi_4500_;
phi_4501_ = _e900;
}
let _e902 = phi_4501_;
if _e902 {
let _e903 = (*i);
let _e904 = min(_e903, 4i);
let _e905 = ldGp;
let _e908 = ldH[_e904];
let _e909 = (_e905.xz - _e908);
d_1 = _e909;
let _e911 = (length(_e909) + 0.0001f);
let _e912 = ldGa;
let _e915 = given.uKind[_e904];
let _e918 = ldGw;
let _e920 = (*i);
let _e924 = d_1[0u];
param_20 = select(0.24f, 0.16f, (_e920 == 4i));
param_21 = (_e924 / _e911);
let _e926 = ldLobe_f((&param_20), (&param_21));
param_22 = 0.004f;
param_23 = (0.014f + _e918);
param_24 = abs((_e911 - _e926));
let _e929 = ldOff_f((&param_22), (&param_23), (&param_24));
let _e931 = ldV[_e904];
let _e937 = given.uOwn[4i];
let _e943 = given.uOwn[3i];
ldGa = mix(_e912, ((_e915 * _e915) * 0.45f), vec3((((_e929 * (0.3f + (0.65f * _e931))) * (1f - max(_e937, 0f))) * (1f + min(_e943, 0f)))));
}
return;
}
fn hash31_f(p_2: ptr<function, vec3<f32>>) -> f32 {
let _e595 = (*p_2);
(*p_2) = fract((_e595 * 0.1031f));
let _e598 = (*p_2);
let _e599 = (*p_2);
let _e603 = (*p_2);
(*p_2) = (_e603 + vec3(dot(_e598, (_e599.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e607 = (*p_2)[0u];
let _e609 = (*p_2)[1u];
let _e612 = (*p_2)[2u];
return fract(((_e607 + _e609) * _e612));
}
fn noise_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: vec3<f32>;
let _e604 = (*p_3);
let _e605 = floor(_e604);
let _e606 = (*p_3);
let _e607 = fract(_e606);
f = ((_e607 * _e607) * (vec3<f32>(3f, 3f, 3f) - (_e607 * 2f)));
param_25 = _e605;
let _e612 = hash31_f((&param_25));
param_26 = (_e605 + vec3<f32>(1f, 0f, 0f));
let _e614 = hash31_f((&param_26));
let _e616 = f[0u];
param_27 = (_e605 + vec3<f32>(0f, 1f, 0f));
let _e619 = hash31_f((&param_27));
param_28 = (_e605 + vec3<f32>(1f, 1f, 0f));
let _e621 = hash31_f((&param_28));
let _e622 = f[0u];
let _e625 = f[1u];
param_29 = (_e605 + vec3<f32>(0f, 0f, 1f));
let _e628 = hash31_f((&param_29));
param_30 = (_e605 + vec3<f32>(1f, 0f, 1f));
let _e630 = hash31_f((&param_30));
let _e631 = f[0u];
param_31 = (_e605 + vec3<f32>(0f, 1f, 1f));
let _e634 = hash31_f((&param_31));
param_32 = (_e605 + vec3<f32>(1f, 1f, 1f));
let _e636 = hash31_f((&param_32));
let _e637 = f[0u];
let _e639 = f[1u];
let _e642 = f[2u];
return mix(mix(mix(_e612, _e614, _e616), mix(_e619, _e621, _e622), _e625), mix(mix(_e628, _e630, _e631), mix(_e634, _e636, _e637), _e639), _e642);
}
fn ldSpin_f(i_1: ptr<function, i32>) -> f32 {
var phi_9463_: f32;
let _e596 = given.uVar;
if (_e596 > 0.5f) {
let _e599 = given.uTravel;
let _e601 = (*i_1);
let _e604 = ldC[_e601][1u];
let _e605 = ((_e599 * 0.12f) / _e604);
phi_9463_ = -((_e605 - (floor((_e605 / 6.2831855f)) * 6.2831855f)));
} else {
let _e612 = given.uTime;
let _e613 = (*i_1);
let _e615 = ldK[_e613];
let _e619 = (_e612 * (0.35f + (0.11f * f32(_e615))));
phi_9463_ = (_e619 - (floor((_e619 / 6.2831855f)) * 6.2831855f));
}
let _e625 = phi_9463_;
return _e625;
}
fn ldSide_f(i_2: ptr<function, i32>) -> vec3<f32> {
let _e596 = given.uVar;
let _e599 = select(vec3<f32>(0f, 0f, 1f), vec3<f32>(1f, 0f, 0f), vec3((_e596 > 0.5f)));
let _e600 = (*i_2);
let _e602 = ldA[_e600];
let _e603 = (*i_2);
let _e605 = ldA[_e603];
return normalize((_e599 - (_e602 * dot(_e599, _e605))));
}
fn smin_f(a_1: ptr<function, f32>, b_3: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e597 = (*b_3);
let _e598 = (*a_1);
let _e601 = (*k);
let _e604 = clamp((0.5f + ((0.5f * (_e597 - _e598)) / _e601)), 0f, 1f);
let _e605 = (*b_3);
let _e606 = (*a_1);
let _e608 = (*k);
return (mix(_e605, _e606, _e604) - ((_e608 * _e604) * (1f - _e604)));
}
fn ldDisc_f(q_2: ptr<function, vec2<f32>>, f_1: ptr<function, vec4<f32>>) -> f32 {
var d_2: vec2<f32>;
let _e598 = (*q_2)[0u];
let _e600 = (*q_2)[1u];
let _e602 = (*f_1)[0u];
let _e606 = (*f_1);
let _e610 = (*f_1)[3u];
let _e612 = ((abs(vec2<f32>(_e598, (_e600 - _e602))) - _e606.yz) + vec2(_e610));
d_2 = _e612;
let _e616 = d_2[0u];
let _e618 = d_2[1u];
let _e622 = (*f_1)[3u];
return ((length(max(_e612, vec2<f32>(0f, 0f))) + min(max(_e616, _e618), 0f)) - _e622);
}
fn ldCone_f(q_3: ptr<function, vec2<f32>>, f_2: ptr<function, vec4<f32>>) -> f32 {
let _e597 = (*q_3)[1u];
let _e599 = (*f_2)[0u];
let _e602 = (*f_2)[1u];
let _e603 = (*f_2)[0u];
let _e606 = clamp(((_e597 - _e599) / (_e602 - _e603)), 0f, 1f);
let _e608 = (*q_3)[0u];
let _e609 = (*q_3)[1u];
let _e610 = (*f_2)[0u];
let _e611 = (*f_2)[1u];
let _e617 = (*f_2)[2u];
let _e619 = (*f_2)[3u];
return (length(vec2<f32>(_e608, (_e609 - mix(_e610, _e611, _e606)))) - mix(_e617, _e619, _e606));
}
fn ldProf_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var param_33: vec2<f32>;
var param_34: vec4<f32>;
var param_35: vec2<f32>;
var param_36: vec4<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: vec4<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec2<f32>;
var param_46: vec4<f32>;
var param_47: vec2<f32>;
var param_48: vec4<f32>;
let _e612 = given.uVar;
if (_e612 > 0.5f) {
let _e615 = (*q_4)[1u];
let _e617 = ldS;
(*q_4)[1u] = (abs(_e615) - _e617);
}
let _e621 = ldF[5i][2u];
let _e622 = (*q_4);
param_33 = _e622;
let _e624 = ldF[3i];
param_34 = _e624;
let _e625 = ldCone_f((&param_33), (&param_34));
let _e626 = (*q_4);
param_35 = _e626;
let _e628 = ldF[0i];
param_36 = _e628;
let _e629 = ldDisc_f((&param_35), (&param_36));
param_37 = _e625;
param_38 = _e629;
param_39 = _e621;
let _e630 = smin_f((&param_37), (&param_38), (&param_39));
let _e631 = (*q_4);
param_40 = _e631;
let _e633 = ldF[4i];
param_41 = _e633;
let _e634 = ldCone_f((&param_40), (&param_41));
param_42 = _e630;
param_43 = _e634;
param_44 = _e621;
let _e635 = smin_f((&param_42), (&param_43), (&param_44));
let _e636 = (*q_4);
param_45 = _e636;
let _e638 = ldF[1i];
param_46 = _e638;
let _e639 = ldDisc_f((&param_45), (&param_46));
let _e641 = (*q_4);
param_47 = _e641;
let _e643 = ldF[2i];
param_48 = _e643;
let _e644 = ldDisc_f((&param_47), (&param_48));
let _e646 = (*q_4)[0u];
let _e648 = (*q_4)[1u];
let _e651 = ldF[5i][0u];
let _e657 = ldF[5i][1u];
return min(min(_e635, _e639), min(_e644, (length(vec2<f32>(_e646, (_e648 - _e651))) - _e657)));
}
fn ldAll_f(q_5: ptr<function, vec2<f32>>) -> f32 {
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var phi_9464_: f32;
let _e597 = ldSized;
if _e597 {
let _e598 = (*q_5);
let _e599 = ldSc;
param_49 = (_e598 / _e599);
let _e601 = ldProf_f((&param_49));
let _e602 = ldMs;
phi_9464_ = (_e601 * _e602);
} else {
let _e604 = (*q_5);
param_50 = _e604;
let _e605 = ldProf_f((&param_50));
phi_9464_ = _e605;
}
let _e607 = phi_9464_;
return _e607;
}
fn ldRim_f(c_7: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> f32 {
var s: vec2<f32>;
var phi_9465_: f32;
let _e597 = (*c_7);
s = abs(_e597);
let _e600 = s[0u];
let _e602 = s[1u];
let _e604 = s[0u];
let _e605 = s[1u];
let _e611 = (*c_7)[0u];
let _e612 = (*c_7)[0u];
let _e615 = (*c_7)[1u];
let _e616 = (*c_7)[1u];
let _e618 = ((_e611 * _e612) - (_e615 * _e616));
let _e621 = (((2f * _e618) * _e618) - 1f);
let _e625 = (*r_1);
let _e629 = given.uOwn[1i];
(*r_1) = (smoothstep(0.03f, 0.2f, _e625) * abs(_e629));
if (_e629 < 0f) {
let _e633 = (*r_1);
phi_9465_ = mix(1f, (max(max(_e600, _e602), (0.64f * (_e604 + _e605))) * 1.1876484f), _e633);
} else {
let _e635 = (*r_1);
phi_9465_ = (1f + ((_e635 * 0.34f) * (1f - sqrt((max((0.5f + (0.5f * (((2f * _e621) * _e621) - 1f))), 0f) + 0.012f)))));
}
let _e646 = phi_9465_;
return _e646;
}
fn ldSp_f(i_3: ptr<function, i32>) -> i32 {
let _e595 = (*i_3);
let _e597 = ldK[_e595];
let _e599 = given.uVar;
return (_e597 + select(0i, 5i, (_e599 > 0.5f)));
}
fn ldTake_f(i_4: ptr<function, i32>) {
var param_51: i32;
var param_52: i32;
var param_53: i32;
let _e598 = (*i_4);
param_51 = _e598;
let _e599 = ldSp_f((&param_51));
let _e600 = (6i * _e599);
let _e602 = LD_F[_e600];
let _e605 = LD_F[(_e600 + 1i)];
let _e608 = LD_F[(_e600 + 2i)];
let _e611 = LD_F[(_e600 + 3i)];
let _e614 = LD_F[(_e600 + 4i)];
let _e617 = LD_F[(_e600 + 5i)];
ldF = array<vec4<f32>, 6>(_e602, _e605, _e608, _e611, _e614, _e617);
let _e619 = (*i_4);
let _e621 = ldK[_e619];
let _e623 = ldV[_e621];
ldS = (0.1f * _e623);
let _e625 = ldSized;
if _e625 {
let _e626 = (*i_4);
let _e628 = ldQ[_e626];
ldSc = _e628;
let _e630 = ldSc[0u];
let _e632 = ldSc[1u];
ldMs = min(_e630, _e632);
}
let _e636 = given.uOwn[1i];
if (_e636 != 0f) {
let _e638 = (*i_4);
param_52 = _e638;
let _e639 = ldSide_f((&param_52));
let _e640 = (*i_4);
let _e642 = ldA[_e640];
let _e643 = cross(_e642, _e639);
let _e644 = (*i_4);
param_53 = _e644;
let _e645 = ldSpin_f((&param_53));
let _e646 = cos(_e645);
let _e647 = sin(_e645);
ldBx = ((_e639 * _e646) - (_e643 * _e647));
ldBy = ((_e639 * _e647) + (_e643 * _e646));
}
return;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e595 = (*a_2);
let _e596 = cos(_e595);
let _e597 = (*a_2);
let _e598 = sin(_e597);
return mat2x2<f32>(vec2<f32>(_e596, -(_e598)), vec2<f32>(_e598, _e596));
}
fn noise_ff(p_4: ptr<function, vec2<f32>>) -> f32 {
var f_3: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
let _e600 = (*p_4);
let _e601 = floor(_e600);
let _e602 = (*p_4);
let _e603 = fract(_e602);
f_3 = ((_e603 * _e603) * (vec2<f32>(3f, 3f) - (_e603 * 2f)));
param_54 = _e601;
let _e608 = hash21_f((&param_54));
param_55 = (_e601 + vec2<f32>(1f, 0f));
let _e610 = hash21_f((&param_55));
let _e612 = f_3[0u];
param_56 = (_e601 + vec2<f32>(0f, 1f));
let _e615 = hash21_f((&param_56));
param_57 = (_e601 + vec2<f32>(1f, 1f));
let _e617 = hash21_f((&param_57));
let _e618 = f_3[0u];
let _e621 = f_3[1u];
return mix(mix(_e608, _e610, _e612), mix(_e615, _e617, _e618), _e621);
}
fn ldLay_f(ga: ptr<function, vec3<f32>>, gp: ptr<function, vec3<f32>>, b_4: ptr<function, bool>, wall: ptr<function, bool>, gw: ptr<function, f32>, tilt: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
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
var id: vec2<f32>;
var f_4: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var phi_9606_: vec2<f32>;
var phi_4711_: bool;
var phi_9680_: vec2<f32>;
var phi_9614_: f32;
var phi_9611_: f32;
var phi_9678_: vec2<f32>;
var phi_9613_: f32;
var phi_9610_: f32;
var phi_4756_: bool;
var phi_9681_: vec2<f32>;
var phi_9620_: f32;
var phi_9617_: f32;
var phi_9676_: vec2<f32>;
var phi_9619_: f32;
var phi_9616_: f32;
var phi_4801_: bool;
var phi_9682_: vec2<f32>;
var phi_9626_: f32;
var phi_9623_: f32;
var phi_9674_: vec2<f32>;
var phi_9625_: f32;
var phi_9622_: f32;
var phi_4846_: bool;
var phi_9683_: vec2<f32>;
var phi_9632_: f32;
var phi_9629_: f32;
var phi_9672_: vec2<f32>;
var phi_9631_: f32;
var phi_9628_: f32;
var phi_4891_: bool;
var phi_9684_: vec2<f32>;
var phi_9638_: f32;
var phi_9635_: f32;
var phi_9670_: vec2<f32>;
var phi_9637_: f32;
var phi_9634_: f32;
var phi_4939_: bool;
var phi_9695_: vec2<f32>;
var phi_9644_: f32;
var phi_9641_: f32;
var phi_9693_: vec2<f32>;
var phi_9643_: f32;
var phi_9640_: f32;
var phi_4984_: bool;
var phi_9696_: vec2<f32>;
var phi_9650_: f32;
var phi_9647_: f32;
var phi_9691_: vec2<f32>;
var phi_9649_: f32;
var phi_9646_: f32;
var phi_5029_: bool;
var phi_9697_: vec2<f32>;
var phi_9656_: f32;
var phi_9653_: f32;
var phi_9689_: vec2<f32>;
var phi_9655_: f32;
var phi_9652_: f32;
var phi_5074_: bool;
var phi_9698_: vec2<f32>;
var phi_9662_: f32;
var phi_9659_: f32;
var phi_9687_: vec2<f32>;
var phi_9661_: f32;
var phi_9658_: f32;
var phi_5119_: bool;
var phi_9699_: vec2<f32>;
var phi_9668_: f32;
var phi_9665_: f32;
var phi_9685_: vec2<f32>;
var phi_9667_: f32;
var phi_9664_: f32;
var phi_9669_: vec2<f32>;
var phi_9666_: f32;
var phi_9663_: f32;
var phi_9731_: vec3<f32>;
var phi_9732_: vec2<f32>;
let _e622 = given.uKind[0i];
let _e623 = (_e622 * _e622);
let _e624 = (*wall);
if _e624 {
let _e625 = (*gp);
phi_9606_ = _e625.xy;
} else {
let _e627 = (*gp);
phi_9606_ = _e627.xz;
}
let _e630 = phi_9606_;
let _e631 = (*b_4);
let _e632 = (*wall);
let _e634 = (_e631 && !(_e632));
let _e637 = given.uOwn[3i];
if (_e637 > 0f) {
let _e639 = (*ga);
param_58 = (_e630 * 2.3f);
let _e643 = noise_ff((&param_58));
(*ga) = mix(_e639, (select(vec3<f32>(0.8f, 0.785f, 0.76f), vec3<f32>(0.6f, 0.55f, 0.48f), vec3(_e634)) * (0.95f + (0.07f * _e643))), vec3(_e637));
}
let _e649 = ldDim;
if _e649 {
let _e650 = (*ga);
(*ga) = mix(_e650, ((vec3<f32>(0.011f, 0.011f, 0.011f) + (_e623 * 0.02f)) * select(1f, 3f, _e634)), vec3(min((-1.2f * _e637), 1f)));
}
let _e661 = given.uOwn[4i];
let _e663 = !(_e634);
if ((_e661 > 0f) && _e663) {
param_59 = (_e630 * 1.1f);
let _e666 = noise_ff((&param_59));
param_60 = (_e630 * 46f);
let _e670 = noise_ff((&param_60));
param_61 = 0.01f;
param_62 = 0.03f;
let _e673 = (*gw);
param_63 = _e673;
let _e674 = ldOff_f((&param_61), (&param_62), (&param_63));
let _e677 = (_e623 * ((0.86f + (0.2f * _e666)) + ((0.12f * (_e670 - 0.5f)) * _e674)));
let _e678 = (*wall);
if _e678 {
let _e680 = (*gp)[0u];
let _e682 = (*gp)[0u];
let _e689 = (*gp)[1u];
let _e691 = (((_e680 * 5f) + (1.3f * sin(((_e682 * 1.7f) + 1f)))) + (0.25f * _e689));
(*tilt) = (vec2<f32>((0.55f * cos(_e691)), 0f) * _e661);
phi_9731_ = (_e677 * (0.62f + (0.38f * sin(_e691))));
} else {
let _e700 = ldSized;
let _e701 = !(_e700);
phi_4711_ = _e701;
if !(_e701) {
let _e703 = LD_N;
let _e708 = ldQ[min(0i, (_e703 - 1i))][0u];
phi_4711_ = (_e708 > 0.05f);
}
let _e711 = phi_4711_;
phi_9678_ = vec2<f32>(0f, 0f);
phi_9613_ = 1000f;
phi_9610_ = 1000f;
if _e711 {
let _e712 = LD_N;
let _e716 = ldC[min(0i, (_e712 - 1i))];
let _e718 = (_e630 - _e716.xz);
let _e720 = LD_N;
let _e725 = ldW[min(0i, (_e720 - 1i))][1u];
let _e727 = (length(_e718) - (0.25f * _e725));
if (_e727 < 1000f) {
phi_9680_ = _e718;
phi_9614_ = 1000f;
phi_9611_ = _e727;
} else {
phi_9680_ = vec2<f32>(0f, 0f);
phi_9614_ = min(1000f, _e727);
phi_9611_ = 1000f;
}
let _e731 = phi_9680_;
let _e733 = phi_9614_;
let _e735 = phi_9611_;
phi_9678_ = _e731;
phi_9613_ = _e733;
phi_9610_ = _e735;
}
let _e737 = phi_9678_;
let _e739 = phi_9613_;
let _e741 = phi_9610_;
let _e742 = ldSized;
let _e743 = !(_e742);
phi_4756_ = _e743;
if !(_e743) {
let _e745 = LD_N;
let _e750 = ldQ[min(1i, (_e745 - 1i))][0u];
phi_4756_ = (_e750 > 0.05f);
}
let _e753 = phi_4756_;
phi_9676_ = _e737;
phi_9619_ = _e739;
phi_9616_ = _e741;
if _e753 {
let _e754 = LD_N;
let _e758 = ldC[min(1i, (_e754 - 1i))];
let _e760 = (_e630 - _e758.xz);
let _e762 = LD_N;
let _e767 = ldW[min(1i, (_e762 - 1i))][1u];
let _e769 = (length(_e760) - (0.25f * _e767));
if (_e769 < _e741) {
phi_9681_ = _e760;
phi_9620_ = _e741;
phi_9617_ = _e769;
} else {
phi_9681_ = _e737;
phi_9620_ = min(_e739, _e769);
phi_9617_ = _e741;
}
let _e773 = phi_9681_;
let _e775 = phi_9620_;
let _e777 = phi_9617_;
phi_9676_ = _e773;
phi_9619_ = _e775;
phi_9616_ = _e777;
}
let _e779 = phi_9676_;
let _e781 = phi_9619_;
let _e783 = phi_9616_;
let _e784 = ldSized;
let _e785 = !(_e784);
phi_4801_ = _e785;
if !(_e785) {
let _e787 = LD_N;
let _e792 = ldQ[min(2i, (_e787 - 1i))][0u];
phi_4801_ = (_e792 > 0.05f);
}
let _e795 = phi_4801_;
phi_9674_ = _e779;
phi_9625_ = _e781;
phi_9622_ = _e783;
if _e795 {
let _e796 = LD_N;
let _e800 = ldC[min(2i, (_e796 - 1i))];
let _e802 = (_e630 - _e800.xz);
let _e804 = LD_N;
let _e809 = ldW[min(2i, (_e804 - 1i))][1u];
let _e811 = (length(_e802) - (0.25f * _e809));
if (_e811 < _e783) {
phi_9682_ = _e802;
phi_9626_ = _e783;
phi_9623_ = _e811;
} else {
phi_9682_ = _e779;
phi_9626_ = min(_e781, _e811);
phi_9623_ = _e783;
}
let _e815 = phi_9682_;
let _e817 = phi_9626_;
let _e819 = phi_9623_;
phi_9674_ = _e815;
phi_9625_ = _e817;
phi_9622_ = _e819;
}
let _e821 = phi_9674_;
let _e823 = phi_9625_;
let _e825 = phi_9622_;
let _e826 = ldSized;
let _e827 = !(_e826);
phi_4846_ = _e827;
if !(_e827) {
let _e829 = LD_N;
let _e834 = ldQ[min(3i, (_e829 - 1i))][0u];
phi_4846_ = (_e834 > 0.05f);
}
let _e837 = phi_4846_;
phi_9672_ = _e821;
phi_9631_ = _e823;
phi_9628_ = _e825;
if _e837 {
let _e838 = LD_N;
let _e842 = ldC[min(3i, (_e838 - 1i))];
let _e844 = (_e630 - _e842.xz);
let _e846 = LD_N;
let _e851 = ldW[min(3i, (_e846 - 1i))][1u];
let _e853 = (length(_e844) - (0.25f * _e851));
if (_e853 < _e825) {
phi_9683_ = _e844;
phi_9632_ = _e825;
phi_9629_ = _e853;
} else {
phi_9683_ = _e821;
phi_9632_ = min(_e823, _e853);
phi_9629_ = _e825;
}
let _e857 = phi_9683_;
let _e859 = phi_9632_;
let _e861 = phi_9629_;
phi_9672_ = _e857;
phi_9631_ = _e859;
phi_9628_ = _e861;
}
let _e863 = phi_9672_;
let _e865 = phi_9631_;
let _e867 = phi_9628_;
let _e868 = ldSized;
let _e869 = !(_e868);
phi_4891_ = _e869;
if !(_e869) {
let _e871 = LD_N;
let _e876 = ldQ[min(4i, (_e871 - 1i))][0u];
phi_4891_ = (_e876 > 0.05f);
}
let _e879 = phi_4891_;
phi_9670_ = _e863;
phi_9637_ = _e865;
phi_9634_ = _e867;
if _e879 {
let _e880 = LD_N;
let _e884 = ldC[min(4i, (_e880 - 1i))];
let _e886 = (_e630 - _e884.xz);
let _e888 = LD_N;
let _e893 = ldW[min(4i, (_e888 - 1i))][1u];
let _e895 = (length(_e886) - (0.25f * _e893));
if (_e895 < _e867) {
phi_9684_ = _e886;
phi_9638_ = _e867;
phi_9635_ = _e895;
} else {
phi_9684_ = _e863;
phi_9638_ = min(_e865, _e895);
phi_9635_ = _e867;
}
let _e899 = phi_9684_;
let _e901 = phi_9638_;
let _e903 = phi_9635_;
phi_9670_ = _e899;
phi_9637_ = _e901;
phi_9634_ = _e903;
}
let _e905 = phi_9670_;
let _e907 = phi_9637_;
let _e909 = phi_9634_;
let _e910 = ldMany;
phi_9669_ = _e905;
phi_9666_ = _e909;
phi_9663_ = _e907;
if _e910 {
let _e911 = ldSized;
let _e912 = !(_e911);
phi_4939_ = _e912;
if !(_e912) {
let _e914 = LD_N;
let _e919 = ldQ[min(5i, (_e914 - 1i))][0u];
phi_4939_ = (_e919 > 0.05f);
}
let _e922 = phi_4939_;
phi_9693_ = _e905;
phi_9643_ = _e907;
phi_9640_ = _e909;
if _e922 {
let _e923 = LD_N;
let _e927 = ldC[min(5i, (_e923 - 1i))];
let _e929 = (_e630 - _e927.xz);
let _e931 = LD_N;
let _e936 = ldW[min(5i, (_e931 - 1i))][1u];
let _e938 = (length(_e929) - (0.25f * _e936));
if (_e938 < _e909) {
phi_9695_ = _e929;
phi_9644_ = _e909;
phi_9641_ = _e938;
} else {
phi_9695_ = _e905;
phi_9644_ = min(_e907, _e938);
phi_9641_ = _e909;
}
let _e942 = phi_9695_;
let _e944 = phi_9644_;
let _e946 = phi_9641_;
phi_9693_ = _e942;
phi_9643_ = _e944;
phi_9640_ = _e946;
}
let _e948 = phi_9693_;
let _e950 = phi_9643_;
let _e952 = phi_9640_;
let _e953 = ldSized;
let _e954 = !(_e953);
phi_4984_ = _e954;
if !(_e954) {
let _e956 = LD_N;
let _e961 = ldQ[min(6i, (_e956 - 1i))][0u];
phi_4984_ = (_e961 > 0.05f);
}
let _e964 = phi_4984_;
phi_9691_ = _e948;
phi_9649_ = _e950;
phi_9646_ = _e952;
if _e964 {
let _e965 = LD_N;
let _e969 = ldC[min(6i, (_e965 - 1i))];
let _e971 = (_e630 - _e969.xz);
let _e973 = LD_N;
let _e978 = ldW[min(6i, (_e973 - 1i))][1u];
let _e980 = (length(_e971) - (0.25f * _e978));
if (_e980 < _e952) {
phi_9696_ = _e971;
phi_9650_ = _e952;
phi_9647_ = _e980;
} else {
phi_9696_ = _e948;
phi_9650_ = min(_e950, _e980);
phi_9647_ = _e952;
}
let _e984 = phi_9696_;
let _e986 = phi_9650_;
let _e988 = phi_9647_;
phi_9691_ = _e984;
phi_9649_ = _e986;
phi_9646_ = _e988;
}
let _e990 = phi_9691_;
let _e992 = phi_9649_;
let _e994 = phi_9646_;
let _e995 = ldSized;
let _e996 = !(_e995);
phi_5029_ = _e996;
if !(_e996) {
let _e998 = LD_N;
let _e1003 = ldQ[min(7i, (_e998 - 1i))][0u];
phi_5029_ = (_e1003 > 0.05f);
}
let _e1006 = phi_5029_;
phi_9689_ = _e990;
phi_9655_ = _e992;
phi_9652_ = _e994;
if _e1006 {
let _e1007 = LD_N;
let _e1011 = ldC[min(7i, (_e1007 - 1i))];
let _e1013 = (_e630 - _e1011.xz);
let _e1015 = LD_N;
let _e1020 = ldW[min(7i, (_e1015 - 1i))][1u];
let _e1022 = (length(_e1013) - (0.25f * _e1020));
if (_e1022 < _e994) {
phi_9697_ = _e1013;
phi_9656_ = _e994;
phi_9653_ = _e1022;
} else {
phi_9697_ = _e990;
phi_9656_ = min(_e992, _e1022);
phi_9653_ = _e994;
}
let _e1026 = phi_9697_;
let _e1028 = phi_9656_;
let _e1030 = phi_9653_;
phi_9689_ = _e1026;
phi_9655_ = _e1028;
phi_9652_ = _e1030;
}
let _e1032 = phi_9689_;
let _e1034 = phi_9655_;
let _e1036 = phi_9652_;
let _e1037 = ldSized;
let _e1038 = !(_e1037);
phi_5074_ = _e1038;
if !(_e1038) {
let _e1040 = LD_N;
let _e1045 = ldQ[min(8i, (_e1040 - 1i))][0u];
phi_5074_ = (_e1045 > 0.05f);
}
let _e1048 = phi_5074_;
phi_9687_ = _e1032;
phi_9661_ = _e1034;
phi_9658_ = _e1036;
if _e1048 {
let _e1049 = LD_N;
let _e1053 = ldC[min(8i, (_e1049 - 1i))];
let _e1055 = (_e630 - _e1053.xz);
let _e1057 = LD_N;
let _e1062 = ldW[min(8i, (_e1057 - 1i))][1u];
let _e1064 = (length(_e1055) - (0.25f * _e1062));
if (_e1064 < _e1036) {
phi_9698_ = _e1055;
phi_9662_ = _e1036;
phi_9659_ = _e1064;
} else {
phi_9698_ = _e1032;
phi_9662_ = min(_e1034, _e1064);
phi_9659_ = _e1036;
}
let _e1068 = phi_9698_;
let _e1070 = phi_9662_;
let _e1072 = phi_9659_;
phi_9687_ = _e1068;
phi_9661_ = _e1070;
phi_9658_ = _e1072;
}
let _e1074 = phi_9687_;
let _e1076 = phi_9661_;
let _e1078 = phi_9658_;
let _e1079 = ldSized;
let _e1080 = !(_e1079);
phi_5119_ = _e1080;
if !(_e1080) {
let _e1082 = LD_N;
let _e1087 = ldQ[min(9i, (_e1082 - 1i))][0u];
phi_5119_ = (_e1087 > 0.05f);
}
let _e1090 = phi_5119_;
phi_9685_ = _e1074;
phi_9667_ = _e1078;
phi_9664_ = _e1076;
if _e1090 {
let _e1091 = LD_N;
let _e1095 = ldC[min(9i, (_e1091 - 1i))];
let _e1097 = (_e630 - _e1095.xz);
let _e1099 = LD_N;
let _e1104 = ldW[min(9i, (_e1099 - 1i))][1u];
let _e1106 = (length(_e1097) - (0.25f * _e1104));
if (_e1106 < _e1078) {
phi_9699_ = _e1097;
phi_9668_ = _e1106;
phi_9665_ = _e1078;
} else {
phi_9699_ = _e1074;
phi_9668_ = _e1078;
phi_9665_ = min(_e1076, _e1106);
}
let _e1110 = phi_9699_;
let _e1112 = phi_9668_;
let _e1114 = phi_9665_;
phi_9685_ = _e1110;
phi_9667_ = _e1112;
phi_9664_ = _e1114;
}
let _e1116 = phi_9685_;
let _e1118 = phi_9667_;
let _e1120 = phi_9664_;
phi_9669_ = _e1116;
phi_9666_ = _e1118;
phi_9663_ = _e1120;
}
let _e1122 = phi_9669_;
let _e1124 = phi_9666_;
let _e1126 = phi_9663_;
param_64 = 0.02f;
param_65 = 0.07f;
let _e1127 = (*gw);
param_66 = _e1127;
let _e1128 = ldOff_f((&param_64), (&param_65), (&param_66));
let _e1131 = (_e1128 * smoothstep(0f, 0.3f, (_e1126 - _e1124)));
let _e1137 = (_e1124 * 34f);
param_67 = 0.4f;
param_68 = 3f;
param_69 = _e1124;
let _e1144 = ldOff_f((&param_67), (&param_68), (&param_69));
(*tilt) = (((((((_e1122 / vec2((length(_e1122) + 0.001f))) * 0.42f) * cos(_e1137)) * _e1131) * _e661) * smoothstep(0f, 0.12f, _e1124)) * (0.35f + (0.65f * _e1144)));
phi_9731_ = (_e677 * (1f - ((0.1f * _e1131) * sin((_e1137 + 1.5f)))));
}
let _e1155 = phi_9731_;
let _e1156 = (*ga);
(*ga) = mix(_e1156, _e1155, vec3(min(1f, (1.3f * _e661))));
}
if ((_e661 < 0f) && _e663) {
let _e1163 = (*wall);
if _e1163 {
phi_9732_ = _e630;
} else {
param_70 = 0.62f;
let _e1164 = rot_f((&param_70));
phi_9732_ = (_e1164 * _e630);
}
let _e1167 = phi_9732_;
let _e1168 = (*wall);
let _e1171 = (_e1167 / vec2(select(0.74f, 0.42f, _e1168)));
let _e1172 = floor(_e1171);
id = _e1172;
f_4 = abs(((_e1171 - _e1172) - vec2<f32>(0.5f, 0.5f)));
let _e1176 = (*gw);
let _e1177 = (_e1176 * 1.6f);
let _e1180 = id[0u];
let _e1182 = id[1u];
let _e1183 = (_e1180 + _e1182);
let _e1189 = f_4[0u];
let _e1191 = f_4[1u];
param_71 = _e1172;
let _e1193 = hash21_f((&param_71));
param_72 = ((_e1171 * 5f) + vec2((_e1193 * 9f)));
let _e1208 = noise_ff((&param_72));
param_73 = 0.02f;
param_74 = 0.1f;
let _e1214 = (*gw);
param_75 = _e1214;
let _e1215 = ldOff_f((&param_73), (&param_74), (&param_75));
let _e1220 = (*ga);
(*ga) = mix(_e1220, mix(((mix((_e623 * 0.75f), (vec3<f32>(0.7f, 0.67f, 0.6f) * (1f + (0.75f * min(_e637, 0f)))), vec3((_e1183 - (floor((_e1183 / 2f)) * 2f)))) * (0.84f + (0.28f * _e1193))) * (0.92f + (0.16f * _e1208))), vec3<f32>(0.2f, 0.18f, 0.16f), vec3(((smoothstep((0.484f - _e1177), 0.49f, max(_e1189, _e1191)) * _e1215) * 0.8f))), vec3(min(1f, (-1.2f * _e661))));
}
let _e1225 = (*ga);
return _e1225;
}
fn ldRich_f(c_8: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e596 = (*c_8);
let _e599 = (*c_8);
let _e600 = (*k_1);
return max(mix(vec3(dot(_e596, vec3<f32>(0.3f, 0.59f, 0.11f))), _e599, vec3(_e600)), vec3<f32>(0f, 0f, 0f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_741_: bool;
var phi_748_: bool;
var phi_755_: bool;
let _e596 = (*uv)[0u];
let _e597 = (_e596 < 0f);
phi_741_ = _e597;
if !(_e597) {
let _e599 = (*uv)[0u];
phi_741_ = (_e599 > 1f);
}
let _e602 = phi_741_;
phi_748_ = _e602;
if !(_e602) {
let _e605 = (*uv)[1u];
phi_748_ = (_e605 < 0f);
}
let _e608 = phi_748_;
phi_755_ = _e608;
if !(_e608) {
let _e611 = (*uv)[1u];
phi_755_ = (_e611 > 1f);
}
let _e614 = phi_755_;
if _e614 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e615 = (*uv);
let _e616 = textureSample(uMapT, uMapS, _e615);
return _e616;
}
fn ldIn_f(x_1: ptr<function, f32>, a_3: ptr<function, f32>, b_5: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e598 = (*x_1);
let _e599 = (*a_3);
let _e601 = (*w);
let _e606 = (*b_5);
let _e607 = (*x_1);
let _e609 = (*w);
return (clamp((((_e598 - _e599) / (2f * _e601)) + 0.5f), 0f, 1f) * clamp((((_e606 - _e607) / (2f * _e609)) + 0.5f), 0f, 1f));
}
fn ldMarch_f(i_5: ptr<function, i32>, t_1: ptr<function, f32>, t1_: ptr<function, f32>, near: ptr<function, vec4<f32>>) -> vec2<f32> {
var param_76: i32;
var hit: vec2<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var phi_9571_: vec2<f32>;
var phi_9568_: vec2<f32>;
var phi_9562_: f32;
var phi_9559_: f32;
var phi_9557_: i32;
var phi_3941_: bool;
var phi_9572_: f32;
var phi_9573_: f32;
var phi_9586_: f32;
var phi_9584_: f32;
var local: f32;
var local_1: f32;
var phi_4046_: bool;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e603 = (*t_1);
let _e604 = (*t1_);
if (_e603 < _e604) {
let _e606 = (*i_5);
param_76 = _e606;
ldTake_f((&param_76));
}
let _e607 = ldRo;
let _e608 = (*i_5);
let _e610 = ldC[_e608];
let _e611 = (_e607 - _e610);
let _e612 = (*i_5);
let _e614 = ldA[_e612];
let _e616 = ldRd;
let _e617 = (*i_5);
let _e619 = ldA[_e617];
let _e622 = ldRd;
let _e624 = (*t_1);
hit = vec2<f32>(1000f, 0f);
let _e627 = given.uOwn[1i];
let _e628 = (_e627 != 0f);
phi_9571_ = vec2<f32>(0f, 0f);
phi_9568_ = vec2<f32>(0f, 0f);
if _e628 {
let _e629 = ldBx;
let _e631 = ldBy;
let _e634 = ldRd;
let _e635 = ldBx;
let _e637 = ldRd;
let _e638 = ldBy;
phi_9571_ = vec2<f32>(dot(_e634, _e635), dot(_e637, _e638));
phi_9568_ = vec2<f32>(dot(_e611, _e629), dot(_e611, _e631));
}
let _e642 = phi_9571_;
let _e644 = phi_9568_;
phi_9562_ = _e624;
phi_9559_ = 1000f;
phi_9557_ = 0i;
loop {
let _e646 = phi_9562_;
let _e648 = phi_9559_;
let _e650 = phi_9557_;
local = _e648;
local_1 = _e646;
local_2 = _e648;
local_3 = _e646;
local_4 = _e648;
local_5 = _e646;
let _e653 = given.uOwn[0i];
let _e654 = (_e653 != 0f);
phi_3941_ = _e654;
if !(_e654) {
phi_3941_ = _e628;
}
let _e657 = phi_3941_;
let _e660 = (*t_1);
let _e661 = (*t1_);
if ((_e650 < select(36i, 46i, _e657)) && (_e660 < _e661)) {
let _e664 = (*t_1);
let _e666 = (dot(_e611, _e614) + (dot(_e616, _e619) * _e664));
let _e667 = (*t_1);
let _e669 = (*t_1);
let _e676 = sqrt(max(((dot(_e611, _e611) + (_e667 * ((2f * dot(_e611, _e622)) + _e669))) - (_e666 * _e666)), 0f));
phi_9572_ = _e676;
if _e628 {
let _e677 = (*t_1);
param_77 = ((_e644 + (_e642 * _e677)) / vec2(max(_e676, 0.0001f)));
param_78 = _e676;
let _e683 = ldRim_f((&param_77), (&param_78));
phi_9572_ = (_e676 * _e683);
}
let _e686 = phi_9572_;
param_79 = vec2<f32>(_e686, _e666);
let _e688 = ldAll_f((&param_79));
phi_9573_ = _e688;
if _e628 {
phi_9573_ = (_e688 * 0.78f);
}
let _e691 = phi_9573_;
let _e692 = ldPx;
let _e693 = (*t_1);
let _e695 = (_e691 / (_e692 * _e693));
phi_9586_ = _e646;
phi_9584_ = _e648;
if (_e695 < _e648) {
let _e697 = (*t_1);
phi_9586_ = _e697;
phi_9584_ = _e695;
}
let _e699 = phi_9586_;
let _e701 = phi_9584_;
local_6 = _e699;
local_7 = _e701;
if (_e695 < 0.4f) {
let _e703 = (*t_1);
hit = vec2<f32>(_e703, _e691);
(*t1_) = 0f;
}
let _e706 = (*t_1);
(*t_1) = (_e706 + (_e691 * 0.93f));
continue;
} else {
break;
}
continuing {
let _e742 = local_6;
phi_9562_ = _e742;
let _e745 = local_7;
phi_9559_ = _e745;
phi_9557_ = (_e650 + 1i);
}
}
let _e710 = hit[0u];
let _e713 = local;
let _e715 = ((_e710 > 900f) && (_e713 < 1f));
phi_4046_ = _e715;
if _e715 {
let _e717 = (*near)[1u];
let _e719 = local_1;
phi_4046_ = (_e719 < _e717);
}
let _e722 = phi_4046_;
if _e722 {
let _e723 = (*i_5);
let _e725 = ldPx;
let _e727 = local_2;
let _e730 = local_3;
let _e733 = local_4;
let _e735 = local_5;
(*near) = vec4<f32>(_e733, _e735, f32(_e723), ((_e727 * _e725) * _e730));
}
let _e737 = hit;
return _e737;
}
fn ldCross_f(i_6: ptr<function, f32>, C_1: ptr<function, vec3<f32>>, A_1: ptr<function, vec3<f32>>, W_1: ptr<function, vec4<f32>>, far: ptr<function, f32>) {
var e: vec3<f32>;
var phi_9556_: f32;
var phi_3839_: bool;
let _e600 = ldRo;
let _e601 = (*C_1);
let _e602 = (_e600 - _e601);
let _e603 = (*A_1);
let _e604 = dot(_e602, _e603);
let _e605 = ldRd;
let _e606 = (*A_1);
let _e607 = dot(_e605, _e606);
let _e608 = ldRd;
let _e611 = (dot(_e602, _e608) - (_e604 * _e607));
let _e612 = (_e607 * _e607);
let _e614 = (1.0001f - _e612);
let _e616 = (*W_1)[1u];
let _e617 = (_e616 + 0.02f);
let _e625 = ((_e611 * _e611) - (_e614 * ((dot(_e602, _e602) - (_e604 * _e604)) - (_e617 * _e617))));
let _e629 = (1f / select(_e607, 0.001f, (abs(_e607) < 0.001f)));
let _e631 = (*W_1)[3u];
let _e634 = sqrt(max(_e625, 0f));
let _e636 = given.uVar;
if (_e636 > 0.5f) {
phi_9556_ = (-0.12f - _e631);
} else {
phi_9556_ = -0.02f;
}
let _e640 = phi_9556_;
let _e642 = ((_e640 - _e604) * _e629);
let _e644 = (((_e631 + 0.12f) - _e604) * _e629);
let _e654 = (*i_6);
let _e655 = vec3<f32>(max(((-(_e634) - _e611) / _e614), min(_e642, _e644)), min(((_e634 - _e611) / _e614), max(_e642, _e644)), _e654);
e = _e655;
let _e656 = (_e625 > 0f);
phi_3839_ = _e656;
if _e656 {
let _e658 = e[0u];
let _e660 = e[1u];
let _e661 = (*far);
phi_3839_ = (_e658 < min(_e660, _e661));
}
let _e665 = phi_3839_;
if _e665 {
let _e667 = e[0u];
let _e669 = ldN0_[0u];
if (_e667 < _e669) {
let _e671 = ldN0_;
ldN1_ = _e671;
ldN0_ = _e655;
} else {
let _e672 = e[0u];
let _e674 = ldN1_[0u];
if (_e672 < _e674) {
ldN1_ = _e655;
}
}
}
return;
}
fn ldRoll_f(x_2: ptr<function, f32>, y: ptr<function, f32>) -> vec3<f32> {
let _e597 = ldE[1u];
let _e599 = ldE[0u];
let _e600 = (_e597 - _e599);
let _e601 = ldE[0u];
let _e602 = (*x_2);
let _e606 = given.uTravel;
let _e608 = (((_e602 * _e600) * 0.13477089f) + (_e606 * 0.12f));
let _e614 = (*y);
return vec3<f32>((_e601 + (_e608 - (floor((_e608 / _e600)) * _e600))), _e614, 0f);
}
fn ldTop_f(home: ptr<function, vec2<f32>>, w_1: ptr<function, vec2<f32>>, wide_1: ptr<function, f32>, lean: ptr<function, f32>, gust: ptr<function, vec3<f32>>, C_2: ptr<function, vec3<f32>>, A_2: ptr<function, vec3<f32>>) {
var param_80: f32;
var param_81: f32;
let _e604 = (*w_1)[0u];
let _e606 = (*w_1)[1u];
let _e607 = (*wide_1);
param_80 = _e607;
param_81 = _e604;
let _e608 = ldLobe_f((&param_80), (&param_81));
let _e610 = (*home)[0u];
let _e614 = (*home)[1u];
(*C_2) = vec3<f32>((_e610 + (_e608 * _e604)), 0f, (_e614 + (_e608 * _e606)));
let _e618 = (*lean);
let _e624 = (*lean);
let _e631 = (*gust);
(*A_2) = normalize((vec3<f32>(((_e618 * _e604) * (((4f * _e604) * _e604) - 3f)), 1f, ((_e624 * _e606) * (3f - ((4f * _e606) * _e606)))) + _e631));
return;
}
fn ldLaid_f(c_9: ptr<function, vec3<f32>>, l: ptr<function, f32>) -> vec3<f32> {
var param_82: vec3<f32>;
var param_83: f32;
let _e598 = (*c_9);
param_82 = _e598;
param_83 = 1.5f;
let _e599 = ldRich_f((&param_82), (&param_83));
(*c_9) = _e599;
let _e600 = (*c_9);
let _e601 = (*c_9);
let _e603 = (*l);
return ((_e600 * _e601) * _e603);
}
fn ldPlace_f(b_6: ptr<function, bool>) {
var param_84: vec3<f32>;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: f32;
var param_92: vec3<f32>;
var param_93: f32;
var w_2: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: vec3<f32>;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: f32;
var param_125: f32;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: f32;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: vec3<f32>;
var param_156: vec3<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: f32;
var param_160: f32;
var param_161: vec3<f32>;
var param_162: vec3<f32>;
var param_163: vec3<f32>;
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
var param_183: f32;
var param_184: vec3<f32>;
var param_185: f32;
var param_186: vec3<f32>;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: f32;
var param_190: vec3<f32>;
var param_191: f32;
var param_192: vec3<f32>;
var param_193: f32;
var phi_9470_: f32;
var phi_9471_: f32;
var phi_9472_: f32;
var phi_9473_: f32;
var phi_9466_: f32;
var phi_9467_: f32;
var phi_9468_: f32;
var phi_9469_: f32;
var phi_9474_: vec2<f32>;
var phi_9479_: f32;
var phi_9480_: f32;
var phi_9481_: f32;
var phi_9482_: f32;
var phi_9475_: f32;
var phi_9476_: f32;
var phi_9477_: f32;
var phi_9478_: f32;
var phi_9483_: vec2<f32>;
var phi_9488_: f32;
var phi_9489_: f32;
var phi_9490_: f32;
var phi_9491_: f32;
var phi_9484_: f32;
var phi_9485_: f32;
var phi_9486_: f32;
var phi_9487_: f32;
var phi_9492_: vec2<f32>;
var phi_9497_: f32;
var phi_9498_: f32;
var phi_9499_: f32;
var phi_9500_: f32;
var phi_9493_: f32;
var phi_9494_: f32;
var phi_9495_: f32;
var phi_9496_: f32;
var phi_9501_: vec2<f32>;
var phi_9506_: f32;
var phi_9507_: f32;
var phi_9508_: f32;
var phi_9509_: f32;
var phi_9502_: f32;
var phi_9503_: f32;
var phi_9504_: f32;
var phi_9505_: f32;
var phi_9510_: vec2<f32>;
var phi_9515_: f32;
var phi_9516_: f32;
var phi_9517_: f32;
var phi_9518_: f32;
var phi_9511_: f32;
var phi_9512_: f32;
var phi_9513_: f32;
var phi_9514_: f32;
var phi_9519_: vec2<f32>;
var phi_9524_: f32;
var phi_9525_: f32;
var phi_9526_: f32;
var phi_9527_: f32;
var phi_9520_: f32;
var phi_9521_: f32;
var phi_9522_: f32;
var phi_9523_: f32;
var phi_9528_: vec2<f32>;
var phi_9533_: f32;
var phi_9534_: f32;
var phi_9535_: f32;
var phi_9536_: f32;
var phi_9529_: f32;
var phi_9530_: f32;
var phi_9531_: f32;
var phi_9532_: f32;
var phi_9537_: vec2<f32>;
var phi_9542_: f32;
var phi_9543_: f32;
var phi_9544_: f32;
var phi_9545_: f32;
var phi_9538_: f32;
var phi_9539_: f32;
var phi_9540_: f32;
var phi_9541_: f32;
var phi_9546_: vec2<f32>;
var phi_9551_: f32;
var phi_9552_: f32;
var phi_9553_: f32;
var phi_9554_: f32;
var phi_9547_: f32;
var phi_9548_: f32;
var phi_9549_: f32;
var phi_9550_: f32;
var phi_9555_: vec2<f32>;
var phi_3555_: bool;
let _e707 = given.uDrone;
let _e709 = given.uPad;
let _e711 = given.uTexture;
let _e713 = given.uPhrase;
ldV = array<f32, 5>(_e707, _e709, _e711, _e713, 0f);
let _e717 = given.uKind[1i];
param_84 = _e717;
param_85 = _e709;
let _e718 = ldLaid_f((&param_84), (&param_85));
let _e721 = given.uKind[3i];
param_86 = _e721;
param_87 = _e713;
let _e722 = ldLaid_f((&param_86), (&param_87));
let _e724 = given.uHits;
let _e728 = given.uKind[4i];
param_88 = _e728;
param_89 = (_e724 * 1.5f);
let _e729 = ldLaid_f((&param_88), (&param_89));
let _e732 = given.uKind[0i];
param_90 = _e732;
param_91 = _e707;
let _e733 = ldLaid_f((&param_90), (&param_91));
ldG[0i] = _e733;
let _e735 = (*b_6);
ldG[1i] = select(_e718, _e722, vec3(_e735));
let _e741 = given.uKind[2i];
param_92 = _e741;
param_93 = _e711;
let _e742 = ldLaid_f((&param_92), (&param_93));
ldG[2i] = _e742;
let _e744 = (*b_6);
ldG[3i] = select(_e722, _e729, vec3(_e744));
let _e748 = (*b_6);
ldG[4i] = select(_e729, _e718, vec3(_e748));
ldG[5i] = _e722;
let _e753 = ldMany;
if _e753 {
let _e754 = LD_N;
ldG[min(6i, (_e754 - 1i))] = _e718;
let _e758 = LD_N;
ldG[min(7i, (_e758 - 1i))] = _e722;
let _e762 = LD_N;
ldG[min(8i, (_e762 - 1i))] = _e718;
let _e766 = LD_N;
ldG[min(9i, (_e766 - 1i))] = _e722;
}
let _e771 = given.uCue;
let _e774 = ((4f * _e771) * (1f - _e771));
let _e775 = (*b_6);
if !(_e775) {
let _e779 = given.uRes[0u];
let _e782 = given.uRes[1u];
let _e785 = clamp(((_e779 / _e782) * 0.8064516f), 0.55f, 1f);
let _e786 = (1f - _e785);
let _e788 = given.uTime;
let _e789 = (_e788 * 0.06f);
let _e793 = (_e789 - (floor((_e789 / 6.2831855f)) * 6.2831855f));
let _e796 = vec2<f32>(cos(_e793), sin(_e793));
w_2 = _e796;
let _e798 = w_2[0u];
let _e800 = w_2[1u];
let _e802 = vec2<f32>(_e798, -(_e800));
ldH = array<vec2<f32>, 5>(vec2<f32>((-1.2f * _e785), -0.4f), vec2<f32>(((0.95f * _e785) + (0.1f * _e786)), (_e785 + -0.050000012f)), vec2<f32>((1.62f * _e785), (-0.5f - (2.6f * _e786))), vec2<f32>((-0.3f * _e785), (2.25f - _e785)), vec2<f32>((0.38f - (1.7f * _e786)), (-0.22f - (3.2f * _e786))));
ldK[0i] = 0i;
ldK[1i] = 1i;
ldK[2i] = 2i;
ldK[3i] = 3i;
ldK[4i] = 4i;
ldK[5i] = 3i;
let _e829 = ldMany;
if _e829 {
let _e830 = LD_N;
ldK[min(6i, (_e830 - 1i))] = 1i;
let _e834 = LD_N;
ldK[min(7i, (_e834 - 1i))] = 2i;
let _e838 = LD_N;
ldK[min(8i, (_e838 - 1i))] = 0i;
let _e842 = LD_N;
ldK[min(9i, (_e842 - 1i))] = 3i;
}
ldW[0i] = vec4<f32>(0.5f, 0.75f, 0.055f, 1.21f);
ldW[1i] = vec4<f32>(0.56f, 0.43f, 0.055f, 1.28f);
ldW[2i] = vec4<f32>(0.34f, 0.52f, 0.055f, 1.04f);
ldW[3i] = vec4<f32>(0.7f, 0.275f, 0.055f, 1.46f);
ldW[4i] = vec4<f32>(0.27f, 0.25f, 0.055f, 0.64f);
ldW[5i] = vec4<f32>(0.7f, 0.275f, 0.055f, 1.46f);
let _e852 = ldMany;
if _e852 {
let _e853 = LD_N;
ldW[min(6i, (_e853 - 1i))] = vec4<f32>(0.56f, 0.43f, 0.055f, 1.28f);
let _e857 = LD_N;
ldW[min(7i, (_e857 - 1i))] = vec4<f32>(0.34f, 0.52f, 0.055f, 1.04f);
let _e861 = LD_N;
ldW[min(8i, (_e861 - 1i))] = vec4<f32>(0.5f, 0.75f, 0.055f, 1.21f);
let _e865 = LD_N;
ldW[min(9i, (_e865 - 1i))] = vec4<f32>(0.7f, 0.275f, 0.055f, 1.46f);
}
let _e869 = (vec3<f32>(0.12f, 0f, -0.08f) * _e774);
let _e872 = given.uOwn[2i];
if (_e872 < 0f) {
let _e875 = ldH[2i];
let _e876 = -(_e872);
ldH[2i] = mix(_e875, vec2<f32>(0.05f, 0.2f), vec2(smoothstep(0.4f, 1f, _e876)));
let _e881 = ldH[1i];
ldH[1i] = mix(_e881, vec2<f32>(-1f, 0.5f), vec2(smoothstep(0f, 0.6f, _e876)));
let _e886 = ldH[4i];
ldH[4i] = mix(_e886, vec2<f32>(1.35f, -0.9f), vec2(_e876));
}
let _e889 = ldMany;
if _e889 {
param_94 = vec2<f32>(-2.35f, 1.1f);
param_95 = _e796;
param_96 = 0.15f;
param_97 = 0.2f;
param_98 = _e869;
ldTop_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100));
let _e890 = param_99;
ldC[5i] = _e890;
let _e892 = param_100;
ldA[5i] = _e892;
let _e894 = LD_N;
let _e897 = LD_N;
param_101 = vec2<f32>(-1.5f, 2.5f);
param_102 = _e802;
param_103 = 0.15f;
param_104 = 0.2f;
param_105 = _e869;
ldTop_f((&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
let _e900 = param_106;
ldC[min(6i, (_e894 - 1i))] = _e900;
let _e902 = param_107;
ldA[min(6i, (_e897 - 1i))] = _e902;
let _e905 = LD_N;
let _e908 = LD_N;
param_108 = vec2<f32>(0.35f, -1.45f);
param_109 = (mat2x2<f32>(vec2<f32>(-0.5048f, 0.8632f), vec2<f32>(-0.8632f, -0.5048f)) * _e796);
param_110 = 0.15f;
param_111 = 0.2f;
param_112 = _e869;
ldTop_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
let _e911 = param_113;
ldC[min(7i, (_e905 - 1i))] = _e911;
let _e913 = param_114;
ldA[min(7i, (_e908 - 1i))] = _e913;
let _e915 = LD_N;
let _e918 = LD_N;
param_115 = vec2<f32>(2.35f, 2.3f);
param_116 = _e796;
param_117 = 0.15f;
param_118 = 0.2f;
param_119 = _e869;
ldTop_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120), (&param_121));
let _e921 = param_120;
ldC[min(8i, (_e915 - 1i))] = _e921;
let _e923 = param_121;
ldA[min(8i, (_e918 - 1i))] = _e923;
let _e925 = LD_N;
let _e928 = LD_N;
param_122 = vec2<f32>(2.6f, 0.55f);
param_123 = _e802;
param_124 = 0.15f;
param_125 = 0.2f;
param_126 = _e869;
ldTop_f((&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
let _e931 = param_127;
ldC[min(9i, (_e925 - 1i))] = _e931;
let _e933 = param_128;
ldA[min(9i, (_e928 - 1i))] = _e933;
}
let _e938 = ldH[0i];
param_129 = _e938;
param_130 = _e796;
param_131 = 0.24f;
param_132 = (0.2f - (0.14f * _e707));
param_133 = _e869;
ldTop_f((&param_129), (&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135));
let _e939 = param_134;
ldC[0i] = _e939;
let _e941 = param_135;
ldA[0i] = _e941;
let _e947 = ldH[1i];
param_136 = _e947;
param_137 = (mat2x2<f32>(vec2<f32>(-0.5048f, 0.8632f), vec2<f32>(-0.8632f, -0.5048f)) * _e802);
param_138 = 0.24f;
param_139 = (0.27f - (0.16f * _e709));
param_140 = _e869;
ldTop_f((&param_136), (&param_137), (&param_138), (&param_139), (&param_140), (&param_141), (&param_142));
let _e948 = param_141;
ldC[1i] = _e948;
let _e950 = param_142;
ldA[1i] = _e950;
let _e952 = (mat2x2<f32>(vec2<f32>(-0.5048f, 0.8632f), vec2<f32>(-0.8632f, -0.5048f)) * _e796);
let _e957 = ldH[2i];
param_143 = _e957;
param_144 = (mat2x2<f32>(vec2<f32>(-0.5048f, 0.8632f), vec2<f32>(-0.8632f, -0.5048f)) * _e952);
param_145 = 0.24f;
param_146 = (0.27f - (0.16f * _e711));
param_147 = _e869;
ldTop_f((&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148), (&param_149));
let _e958 = param_148;
ldC[2i] = _e958;
let _e960 = param_149;
ldA[2i] = _e960;
let _e965 = ldH[3i];
param_150 = _e965;
param_151 = _e802;
param_152 = 0.24f;
param_153 = (0.27f - (0.16f * _e713));
param_154 = _e869;
ldTop_f((&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155), (&param_156));
let _e966 = param_155;
ldC[3i] = _e966;
let _e968 = param_156;
ldA[3i] = _e968;
let _e971 = ldH[4i];
param_157 = _e971;
param_158 = _e952;
param_159 = 0.16f;
param_160 = 0.24f;
param_161 = _e869;
ldTop_f((&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163));
let _e972 = param_162;
ldC[4i] = _e972;
let _e974 = param_163;
ldA[4i] = _e974;
}
let _e976 = (*b_6);
if _e976 {
let _e979 = given.uRes[0u];
let _e982 = given.uRes[1u];
let _e984 = min((_e979 / _e982), 4f);
let _e990 = atan((max((0.5f * _e984), min(0.62f, (0.825f * _e984))) * 0.32258067f));
ldE = vec2<f32>(((6.5f * tan((0.38f - _e990))) - 3.65f), ((7.9f * tan((0.42f + _e990))) - 2.3f));
let _e1002 = given.uOwn[7i];
if (_e1002 > 0f) {
let _e1005 = ldE;
ldE = (_e1005 + (vec2<f32>(-0.9f, 4f) * _e1002));
}
if (_e1002 < 0f) {
let _e1008 = ldE;
ldE = mix(_e1008, (vec2<f32>(-1f, 1f) * ((7.6f * tan(_e990)) + 0.7f)), vec2(-(_e1002)));
}
let _e1017 = ldE[0u];
let _e1019 = ldE[1u];
ldE[0u] = min(_e1017, (_e1019 - 6.4f));
ldK[0i] = 0i;
ldK[1i] = 3i;
ldK[2i] = 2i;
ldK[3i] = 4i;
ldK[4i] = 1i;
ldK[5i] = 3i;
let _e1028 = ldMany;
if _e1028 {
let _e1029 = LD_N;
ldK[min(6i, (_e1029 - 1i))] = 1i;
let _e1033 = LD_N;
ldK[min(7i, (_e1033 - 1i))] = 2i;
let _e1037 = LD_N;
ldK[min(8i, (_e1037 - 1i))] = 3i;
let _e1041 = LD_N;
ldK[min(9i, (_e1041 - 1i))] = 1i;
}
ldW[0i] = vec4<f32>(0.29f, 0.56f, 0.2f, 0.67f);
ldW[1i] = vec4<f32>(0.25f, 0.3f, 0.11f, 0.855f);
ldW[2i] = vec4<f32>(0.28f, 0.42f, 0.14f, 0.67f);
ldW[3i] = vec4<f32>(0.23f, 0.21f, 0.1f, 0.495f);
ldW[4i] = vec4<f32>(0.26f, 0.36f, 0.16f, 0.83f);
ldW[5i] = vec4<f32>(0.25f, 0.3f, 0.11f, 0.855f);
let _e1051 = ldMany;
if _e1051 {
let _e1052 = LD_N;
ldW[min(6i, (_e1052 - 1i))] = vec4<f32>(0.26f, 0.36f, 0.16f, 0.83f);
let _e1056 = LD_N;
ldW[min(7i, (_e1056 - 1i))] = vec4<f32>(0.28f, 0.42f, 0.14f, 0.67f);
let _e1060 = LD_N;
ldW[min(8i, (_e1060 - 1i))] = vec4<f32>(0.25f, 0.3f, 0.11f, 0.855f);
let _e1064 = LD_N;
ldW[min(9i, (_e1064 - 1i))] = vec4<f32>(0.26f, 0.36f, 0.16f, 0.83f);
}
let _e1072 = normalize(vec3<f32>((0.03f + (0.12f * _e774)), (0.06f * _e774), -1f));
ldA[0i] = _e1072;
ldA[1i] = _e1072;
ldA[2i] = _e1072;
ldA[3i] = _e1072;
ldA[4i] = _e1072;
ldA[5i] = _e1072;
let _e1079 = ldMany;
if _e1079 {
let _e1080 = LD_N;
ldA[min(6i, (_e1080 - 1i))] = _e1072;
let _e1084 = LD_N;
ldA[min(7i, (_e1084 - 1i))] = _e1072;
let _e1088 = LD_N;
ldA[min(8i, (_e1088 - 1i))] = _e1072;
let _e1092 = LD_N;
ldA[min(9i, (_e1092 - 1i))] = _e1072;
}
param_164 = 2f;
param_165 = 0.2f;
let _e1096 = ldRoll_f((&param_164), (&param_165));
ldC[0i] = _e1096;
param_166 = 3.25f;
param_167 = 0.11f;
let _e1098 = ldRoll_f((&param_166), (&param_167));
ldC[1i] = _e1098;
param_168 = 4.45f;
param_169 = 0.14f;
let _e1100 = ldRoll_f((&param_168), (&param_169));
ldC[2i] = _e1100;
param_170 = 5.55f;
param_171 = 0.1f;
let _e1102 = ldRoll_f((&param_170), (&param_171));
ldC[3i] = _e1102;
param_172 = 6.65f;
param_173 = 0.16f;
let _e1104 = ldRoll_f((&param_172), (&param_173));
ldC[4i] = _e1104;
param_174 = 7.9f;
param_175 = 0.11f;
let _e1106 = ldRoll_f((&param_174), (&param_175));
ldC[5i] = _e1106;
let _e1108 = ldMany;
if _e1108 {
let _e1109 = LD_N;
param_176 = 2.7f;
param_177 = 0.16f;
let _e1112 = ldRoll_f((&param_176), (&param_177));
ldC[min(6i, (_e1109 - 1i))] = _e1112;
let _e1114 = LD_N;
param_178 = 3.85f;
param_179 = 0.14f;
let _e1117 = ldRoll_f((&param_178), (&param_179));
ldC[min(7i, (_e1114 - 1i))] = _e1117;
let _e1119 = LD_N;
param_180 = 5.02f;
param_181 = 0.11f;
let _e1122 = ldRoll_f((&param_180), (&param_181));
ldC[min(8i, (_e1119 - 1i))] = _e1122;
let _e1124 = LD_N;
param_182 = 6.1f;
param_183 = 0.16f;
let _e1127 = ldRoll_f((&param_182), (&param_183));
ldC[min(9i, (_e1124 - 1i))] = _e1127;
}
}
let _e1129 = ldSized;
if _e1129 {
let _e1130 = LD_N;
let _e1133 = (*b_6);
if _e1133 {
let _e1136 = given.uOwn[0i];
if false {
let _e1143 = ldMn;
phi_9470_ = (max(_e1143, 0.001f) * 0.62f);
} else {
let _e1146 = ldMn;
phi_9470_ = mix(1f, 0.76f, _e1146);
}
let _e1149 = phi_9470_;
if true {
let _e1151 = ldOne;
phi_9473_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1151)));
} else {
if false {
phi_9471_ = 1f;
} else {
let _e1155 = ldOne;
phi_9471_ = max((1f - smoothstep(0f, 1f, ((_e1155 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1162 = phi_9471_;
if false {
let _e1163 = ldOne;
phi_9472_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1163)));
} else {
phi_9472_ = 1f;
}
let _e1168 = phi_9472_;
phi_9473_ = (_e1162 * _e1168);
}
let _e1171 = phi_9473_;
phi_9474_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1136 > 0f))), vec2(abs(_e1136))) * _e1149) * _e1171);
} else {
let _e1175 = given.uOwn[0i];
if false {
let _e1182 = ldMn;
phi_9466_ = (max(_e1182, 0.001f) * 0.8f);
} else {
let _e1185 = ldMn;
phi_9466_ = mix(1f, 0.76f, _e1185);
}
let _e1188 = phi_9466_;
if false {
let _e1190 = ldOne;
phi_9469_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1190)));
} else {
if false {
phi_9467_ = 1f;
} else {
let _e1194 = ldOne;
phi_9467_ = max((1f - smoothstep(0f, 1f, ((_e1194 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1201 = phi_9467_;
if false {
let _e1202 = ldOne;
phi_9468_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1202)));
} else {
phi_9468_ = 1f;
}
let _e1207 = phi_9468_;
phi_9469_ = (_e1201 * _e1207);
}
let _e1210 = phi_9469_;
phi_9474_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1175 > 0f))), vec2(abs(_e1175))) * _e1188) * _e1210);
}
let _e1213 = phi_9474_;
ldQ[min(0i, (_e1130 - 1i))] = _e1213;
let _e1215 = LD_N;
let _e1218 = LD_N;
let _e1222 = ldQ[min(0i, (_e1218 - 1i))];
let _e1225 = ldW[min(0i, (_e1215 - 1i))];
ldW[min(0i, (_e1215 - 1i))] = (_e1225 * _e1222.yxxy);
let _e1227 = (*b_6);
if _e1227 {
let _e1228 = LD_N;
let _e1231 = LD_N;
let _e1236 = ldQ[min(0i, (_e1231 - 1i))][0u];
let _e1239 = ldC[min(0i, (_e1228 - 1i))][1u];
ldC[min(0i, (_e1228 - 1i))][1u] = (_e1239 * _e1236);
}
let _e1241 = LD_N;
let _e1244 = (*b_6);
if _e1244 {
let _e1247 = given.uOwn[0i];
if false {
let _e1254 = ldMn;
phi_9479_ = (max(_e1254, 0.001f) * 0.62f);
} else {
let _e1257 = ldMn;
phi_9479_ = mix(1f, 0.76f, _e1257);
}
let _e1260 = phi_9479_;
if false {
let _e1262 = ldOne;
phi_9482_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1262)));
} else {
if false {
phi_9480_ = 1f;
} else {
let _e1266 = ldOne;
phi_9480_ = max((1f - smoothstep(0f, 1f, (_e1266 * 2.2222223f))), 0.001f);
}
let _e1272 = phi_9480_;
if false {
let _e1273 = ldOne;
phi_9481_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1273)));
} else {
phi_9481_ = 1f;
}
let _e1278 = phi_9481_;
phi_9482_ = (_e1272 * _e1278);
}
let _e1281 = phi_9482_;
phi_9483_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1247 > 0f))), vec2(abs(_e1247))) * _e1260) * _e1281);
} else {
let _e1285 = given.uOwn[0i];
if false {
let _e1292 = ldMn;
phi_9475_ = (max(_e1292, 0.001f) * 0.8f);
} else {
let _e1295 = ldMn;
phi_9475_ = mix(1f, 0.76f, _e1295);
}
let _e1298 = phi_9475_;
if false {
let _e1300 = ldOne;
phi_9478_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1300)));
} else {
if false {
phi_9476_ = 1f;
} else {
let _e1304 = ldOne;
phi_9476_ = max((1f - smoothstep(0f, 1f, ((_e1304 - 0.5f) * 2.2222223f))), 0.001f);
}
let _e1311 = phi_9476_;
if true {
let _e1312 = ldOne;
phi_9477_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1312)));
} else {
phi_9477_ = 1f;
}
let _e1317 = phi_9477_;
phi_9478_ = (_e1311 * _e1317);
}
let _e1320 = phi_9478_;
phi_9483_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1285 > 0f))), vec2(abs(_e1285))) * _e1298) * _e1320);
}
let _e1323 = phi_9483_;
ldQ[min(1i, (_e1241 - 1i))] = _e1323;
let _e1325 = LD_N;
let _e1328 = LD_N;
let _e1332 = ldQ[min(1i, (_e1328 - 1i))];
let _e1335 = ldW[min(1i, (_e1325 - 1i))];
ldW[min(1i, (_e1325 - 1i))] = (_e1335 * _e1332.yxxy);
let _e1337 = (*b_6);
if _e1337 {
let _e1338 = LD_N;
let _e1341 = LD_N;
let _e1346 = ldQ[min(1i, (_e1341 - 1i))][0u];
let _e1349 = ldC[min(1i, (_e1338 - 1i))][1u];
ldC[min(1i, (_e1338 - 1i))][1u] = (_e1349 * _e1346);
}
let _e1351 = LD_N;
let _e1354 = (*b_6);
if _e1354 {
let _e1357 = given.uOwn[0i];
if false {
let _e1364 = ldMn;
phi_9488_ = (max(_e1364, 0.001f) * 0.62f);
} else {
let _e1367 = ldMn;
phi_9488_ = mix(1f, 0.76f, _e1367);
}
let _e1370 = phi_9488_;
if false {
let _e1372 = ldOne;
phi_9491_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1372)));
} else {
if false {
phi_9489_ = 1f;
} else {
let _e1376 = ldOne;
phi_9489_ = max((1f - smoothstep(0f, 1f, ((_e1376 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1383 = phi_9489_;
if false {
let _e1384 = ldOne;
phi_9490_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1384)));
} else {
phi_9490_ = 1f;
}
let _e1389 = phi_9490_;
phi_9491_ = (_e1383 * _e1389);
}
let _e1392 = phi_9491_;
phi_9492_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1357 > 0f))), vec2(abs(_e1357))) * _e1370) * _e1392);
} else {
let _e1396 = given.uOwn[0i];
if false {
let _e1403 = ldMn;
phi_9484_ = (max(_e1403, 0.001f) * 0.8f);
} else {
let _e1406 = ldMn;
phi_9484_ = mix(1f, 0.76f, _e1406);
}
let _e1409 = phi_9484_;
if true {
let _e1411 = ldOne;
phi_9487_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1411)));
} else {
if false {
phi_9485_ = 1f;
} else {
let _e1415 = ldOne;
phi_9485_ = max((1f - smoothstep(0f, 1f, ((_e1415 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1422 = phi_9485_;
if false {
let _e1423 = ldOne;
phi_9486_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1423)));
} else {
phi_9486_ = 1f;
}
let _e1428 = phi_9486_;
phi_9487_ = (_e1422 * _e1428);
}
let _e1431 = phi_9487_;
phi_9492_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1396 > 0f))), vec2(abs(_e1396))) * _e1409) * _e1431);
}
let _e1434 = phi_9492_;
ldQ[min(2i, (_e1351 - 1i))] = _e1434;
let _e1436 = LD_N;
let _e1439 = LD_N;
let _e1443 = ldQ[min(2i, (_e1439 - 1i))];
let _e1446 = ldW[min(2i, (_e1436 - 1i))];
ldW[min(2i, (_e1436 - 1i))] = (_e1446 * _e1443.yxxy);
let _e1448 = (*b_6);
if _e1448 {
let _e1449 = LD_N;
let _e1452 = LD_N;
let _e1457 = ldQ[min(2i, (_e1452 - 1i))][0u];
let _e1460 = ldC[min(2i, (_e1449 - 1i))][1u];
ldC[min(2i, (_e1449 - 1i))][1u] = (_e1460 * _e1457);
}
let _e1462 = LD_N;
let _e1465 = (*b_6);
if _e1465 {
let _e1468 = given.uOwn[0i];
if false {
let _e1476 = ldMn;
phi_9497_ = (max(_e1476, 0.001f) * 0.62f);
} else {
let _e1479 = ldMn;
phi_9497_ = mix(1f, 0.76f, _e1479);
}
let _e1482 = phi_9497_;
if false {
let _e1484 = ldOne;
phi_9500_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1484)));
} else {
if true {
phi_9498_ = 1f;
} else {
let _e1488 = ldOne;
phi_9498_ = max((1f - smoothstep(0f, 1f, ((_e1488 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1495 = phi_9498_;
if false {
let _e1496 = ldOne;
phi_9499_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1496)));
} else {
phi_9499_ = 1f;
}
let _e1501 = phi_9499_;
phi_9500_ = (_e1495 * _e1501);
}
let _e1504 = phi_9500_;
phi_9501_ = ((mix(mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1468 > 0f))), vec2(abs(_e1468))), vec2<f32>(1f, 1f), vec2<f32>(0.4f, 0.4f)) * _e1482) * _e1504);
} else {
let _e1508 = given.uOwn[0i];
if false {
let _e1515 = ldMn;
phi_9493_ = (max(_e1515, 0.001f) * 0.8f);
} else {
let _e1518 = ldMn;
phi_9493_ = mix(1f, 0.76f, _e1518);
}
let _e1521 = phi_9493_;
if false {
let _e1523 = ldOne;
phi_9496_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1523)));
} else {
if false {
phi_9494_ = 1f;
} else {
let _e1527 = ldOne;
phi_9494_ = max((1f - smoothstep(0f, 1f, (_e1527 * 2.2222223f))), 0.001f);
}
let _e1533 = phi_9494_;
if false {
let _e1534 = ldOne;
phi_9495_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1534)));
} else {
phi_9495_ = 1f;
}
let _e1539 = phi_9495_;
phi_9496_ = (_e1533 * _e1539);
}
let _e1542 = phi_9496_;
phi_9501_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1508 > 0f))), vec2(abs(_e1508))) * _e1521) * _e1542);
}
let _e1545 = phi_9501_;
ldQ[min(3i, (_e1462 - 1i))] = _e1545;
let _e1547 = LD_N;
let _e1550 = LD_N;
let _e1554 = ldQ[min(3i, (_e1550 - 1i))];
let _e1557 = ldW[min(3i, (_e1547 - 1i))];
ldW[min(3i, (_e1547 - 1i))] = (_e1557 * _e1554.yxxy);
let _e1559 = (*b_6);
if _e1559 {
let _e1560 = LD_N;
let _e1563 = LD_N;
let _e1568 = ldQ[min(3i, (_e1563 - 1i))][0u];
let _e1571 = ldC[min(3i, (_e1560 - 1i))][1u];
ldC[min(3i, (_e1560 - 1i))][1u] = (_e1571 * _e1568);
}
let _e1573 = LD_N;
let _e1576 = (*b_6);
if _e1576 {
let _e1579 = given.uOwn[0i];
if false {
let _e1586 = ldMn;
phi_9506_ = (max(_e1586, 0.001f) * 0.62f);
} else {
let _e1589 = ldMn;
phi_9506_ = mix(1f, 0.76f, _e1589);
}
let _e1592 = phi_9506_;
if false {
let _e1594 = ldOne;
phi_9509_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1594)));
} else {
if false {
phi_9507_ = 1f;
} else {
let _e1598 = ldOne;
phi_9507_ = max((1f - smoothstep(0f, 1f, ((_e1598 - 0.5f) * 2.2222223f))), 0.001f);
}
let _e1605 = phi_9507_;
if true {
let _e1606 = ldOne;
phi_9508_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1606)));
} else {
phi_9508_ = 1f;
}
let _e1611 = phi_9508_;
phi_9509_ = (_e1605 * _e1611);
}
let _e1614 = phi_9509_;
phi_9510_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1579 > 0f))), vec2(abs(_e1579))) * _e1592) * _e1614);
} else {
let _e1618 = given.uOwn[0i];
if false {
let _e1626 = ldMn;
phi_9502_ = (max(_e1626, 0.001f) * 0.8f);
} else {
let _e1629 = ldMn;
phi_9502_ = mix(1f, 0.76f, _e1629);
}
let _e1632 = phi_9502_;
if false {
let _e1634 = ldOne;
phi_9505_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1634)));
} else {
if true {
phi_9503_ = 1f;
} else {
let _e1638 = ldOne;
phi_9503_ = max((1f - smoothstep(0f, 1f, ((_e1638 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1645 = phi_9503_;
if false {
let _e1646 = ldOne;
phi_9504_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1646)));
} else {
phi_9504_ = 1f;
}
let _e1651 = phi_9504_;
phi_9505_ = (_e1645 * _e1651);
}
let _e1654 = phi_9505_;
phi_9510_ = ((mix(mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1618 > 0f))), vec2(abs(_e1618))), vec2<f32>(1f, 1f), vec2<f32>(0.4f, 0.4f)) * _e1632) * _e1654);
}
let _e1657 = phi_9510_;
ldQ[min(4i, (_e1573 - 1i))] = _e1657;
let _e1659 = LD_N;
let _e1662 = LD_N;
let _e1666 = ldQ[min(4i, (_e1662 - 1i))];
let _e1669 = ldW[min(4i, (_e1659 - 1i))];
ldW[min(4i, (_e1659 - 1i))] = (_e1669 * _e1666.yxxy);
let _e1671 = (*b_6);
if _e1671 {
let _e1672 = LD_N;
let _e1675 = LD_N;
let _e1680 = ldQ[min(4i, (_e1675 - 1i))][0u];
let _e1683 = ldC[min(4i, (_e1672 - 1i))][1u];
ldC[min(4i, (_e1672 - 1i))][1u] = (_e1683 * _e1680);
}
let _e1685 = LD_N;
let _e1688 = (*b_6);
if _e1688 {
let _e1691 = given.uOwn[0i];
if false {
let _e1698 = ldMn;
phi_9515_ = (max(_e1698, 0.001f) * 0.62f);
} else {
let _e1701 = ldMn;
phi_9515_ = mix(1f, 0.76f, _e1701);
}
let _e1704 = phi_9515_;
if false {
let _e1706 = ldOne;
phi_9518_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1706)));
} else {
if false {
phi_9516_ = 1f;
} else {
let _e1710 = ldOne;
phi_9516_ = max((1f - smoothstep(0f, 1f, (_e1710 * 2.2222223f))), 0.001f);
}
let _e1716 = phi_9516_;
if false {
let _e1717 = ldOne;
phi_9517_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1717)));
} else {
phi_9517_ = 1f;
}
let _e1722 = phi_9517_;
phi_9518_ = (_e1716 * _e1722);
}
let _e1725 = phi_9518_;
phi_9519_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1691 > 0f))), vec2(abs(_e1691))) * _e1704) * _e1725);
} else {
let _e1729 = given.uOwn[0i];
if true {
let _e1736 = ldMn;
phi_9511_ = (max(_e1736, 0.001f) * 0.8f);
} else {
let _e1739 = ldMn;
phi_9511_ = mix(1f, 0.76f, _e1739);
}
let _e1742 = phi_9511_;
if false {
let _e1744 = ldOne;
phi_9514_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1744)));
} else {
if true {
phi_9512_ = 1f;
} else {
let _e1748 = ldOne;
phi_9512_ = max((1f - smoothstep(0f, 1f, (_e1748 * 2.2222223f))), 0.001f);
}
let _e1754 = phi_9512_;
if false {
let _e1755 = ldOne;
phi_9513_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1755)));
} else {
phi_9513_ = 1f;
}
let _e1760 = phi_9513_;
phi_9514_ = (_e1754 * _e1760);
}
let _e1763 = phi_9514_;
phi_9519_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1729 > 0f))), vec2(abs(_e1729))) * _e1742) * _e1763);
}
let _e1766 = phi_9519_;
ldQ[min(5i, (_e1685 - 1i))] = _e1766;
let _e1768 = LD_N;
let _e1771 = LD_N;
let _e1775 = ldQ[min(5i, (_e1771 - 1i))];
let _e1778 = ldW[min(5i, (_e1768 - 1i))];
ldW[min(5i, (_e1768 - 1i))] = (_e1778 * _e1775.yxxy);
let _e1780 = (*b_6);
if _e1780 {
let _e1781 = LD_N;
let _e1784 = LD_N;
let _e1789 = ldQ[min(5i, (_e1784 - 1i))][0u];
let _e1792 = ldC[min(5i, (_e1781 - 1i))][1u];
ldC[min(5i, (_e1781 - 1i))][1u] = (_e1792 * _e1789);
}
let _e1794 = ldMany;
if _e1794 {
let _e1795 = LD_N;
let _e1798 = (*b_6);
if _e1798 {
let _e1801 = given.uOwn[0i];
if true {
let _e1808 = ldMn;
phi_9524_ = (max(_e1808, 0.001f) * 0.62f);
} else {
let _e1811 = ldMn;
phi_9524_ = mix(1f, 0.76f, _e1811);
}
let _e1814 = phi_9524_;
if false {
let _e1816 = ldOne;
phi_9527_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1816)));
} else {
if true {
phi_9525_ = 1f;
} else {
let _e1820 = ldOne;
phi_9525_ = max((1f - smoothstep(0f, 1f, ((_e1820 - 0.5f) * 2.2222223f))), 0.001f);
}
let _e1827 = phi_9525_;
if true {
let _e1828 = ldOne;
phi_9526_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1828)));
} else {
phi_9526_ = 1f;
}
let _e1833 = phi_9526_;
phi_9527_ = (_e1827 * _e1833);
}
let _e1836 = phi_9527_;
phi_9528_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1801 > 0f))), vec2(abs(_e1801))) * _e1814) * _e1836);
} else {
let _e1840 = given.uOwn[0i];
if true {
let _e1847 = ldMn;
phi_9520_ = (max(_e1847, 0.001f) * 0.8f);
} else {
let _e1850 = ldMn;
phi_9520_ = mix(1f, 0.76f, _e1850);
}
let _e1853 = phi_9520_;
if false {
let _e1855 = ldOne;
phi_9523_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1855)));
} else {
if true {
phi_9521_ = 1f;
} else {
let _e1859 = ldOne;
phi_9521_ = max((1f - smoothstep(0f, 1f, ((_e1859 - 0.5f) * 2.2222223f))), 0.001f);
}
let _e1866 = phi_9521_;
if true {
let _e1867 = ldOne;
phi_9522_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1867)));
} else {
phi_9522_ = 1f;
}
let _e1872 = phi_9522_;
phi_9523_ = (_e1866 * _e1872);
}
let _e1875 = phi_9523_;
phi_9528_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1840 > 0f))), vec2(abs(_e1840))) * _e1853) * _e1875);
}
let _e1878 = phi_9528_;
ldQ[min(6i, (_e1795 - 1i))] = _e1878;
let _e1880 = LD_N;
let _e1883 = LD_N;
let _e1887 = ldQ[min(6i, (_e1883 - 1i))];
let _e1890 = ldW[min(6i, (_e1880 - 1i))];
ldW[min(6i, (_e1880 - 1i))] = (_e1890 * _e1887.yxxy);
let _e1892 = (*b_6);
if _e1892 {
let _e1893 = LD_N;
let _e1896 = LD_N;
let _e1901 = ldQ[min(6i, (_e1896 - 1i))][0u];
let _e1904 = ldC[min(6i, (_e1893 - 1i))][1u];
ldC[min(6i, (_e1893 - 1i))][1u] = (_e1904 * _e1901);
}
let _e1906 = LD_N;
let _e1909 = (*b_6);
if _e1909 {
let _e1912 = given.uOwn[0i];
if true {
let _e1919 = ldMn;
phi_9533_ = (max(_e1919, 0.001f) * 0.62f);
} else {
let _e1922 = ldMn;
phi_9533_ = mix(1f, 0.76f, _e1922);
}
let _e1925 = phi_9533_;
if false {
let _e1927 = ldOne;
phi_9536_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e1927)));
} else {
if true {
phi_9534_ = 1f;
} else {
let _e1931 = ldOne;
phi_9534_ = max((1f - smoothstep(0f, 1f, ((_e1931 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1938 = phi_9534_;
if false {
let _e1939 = ldOne;
phi_9535_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1939)));
} else {
phi_9535_ = 1f;
}
let _e1944 = phi_9535_;
phi_9536_ = (_e1938 * _e1944);
}
let _e1947 = phi_9536_;
phi_9537_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e1912 > 0f))), vec2(abs(_e1912))) * _e1925) * _e1947);
} else {
let _e1951 = given.uOwn[0i];
if true {
let _e1958 = ldMn;
phi_9529_ = (max(_e1958, 0.001f) * 0.8f);
} else {
let _e1961 = ldMn;
phi_9529_ = mix(1f, 0.76f, _e1961);
}
let _e1964 = phi_9529_;
if true {
let _e1966 = ldOne;
phi_9532_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e1966)));
} else {
if true {
phi_9530_ = 1f;
} else {
let _e1970 = ldOne;
phi_9530_ = max((1f - smoothstep(0f, 1f, ((_e1970 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e1977 = phi_9530_;
if false {
let _e1978 = ldOne;
phi_9531_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e1978)));
} else {
phi_9531_ = 1f;
}
let _e1983 = phi_9531_;
phi_9532_ = (_e1977 * _e1983);
}
let _e1986 = phi_9532_;
phi_9537_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e1951 > 0f))), vec2(abs(_e1951))) * _e1964) * _e1986);
}
let _e1989 = phi_9537_;
ldQ[min(7i, (_e1906 - 1i))] = _e1989;
let _e1991 = LD_N;
let _e1994 = LD_N;
let _e1998 = ldQ[min(7i, (_e1994 - 1i))];
let _e2001 = ldW[min(7i, (_e1991 - 1i))];
ldW[min(7i, (_e1991 - 1i))] = (_e2001 * _e1998.yxxy);
let _e2003 = (*b_6);
if _e2003 {
let _e2004 = LD_N;
let _e2007 = LD_N;
let _e2012 = ldQ[min(7i, (_e2007 - 1i))][0u];
let _e2015 = ldC[min(7i, (_e2004 - 1i))][1u];
ldC[min(7i, (_e2004 - 1i))][1u] = (_e2015 * _e2012);
}
let _e2017 = LD_N;
let _e2020 = (*b_6);
if _e2020 {
let _e2023 = given.uOwn[0i];
if true {
let _e2030 = ldMn;
phi_9542_ = (max(_e2030, 0.001f) * 0.62f);
} else {
let _e2033 = ldMn;
phi_9542_ = mix(1f, 0.76f, _e2033);
}
let _e2036 = phi_9542_;
if false {
let _e2038 = ldOne;
phi_9545_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e2038)));
} else {
if true {
phi_9543_ = 1f;
} else {
let _e2042 = ldOne;
phi_9543_ = max((1f - smoothstep(0f, 1f, (_e2042 * 2.2222223f))), 0.001f);
}
let _e2048 = phi_9543_;
if false {
let _e2049 = ldOne;
phi_9544_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e2049)));
} else {
phi_9544_ = 1f;
}
let _e2054 = phi_9544_;
phi_9545_ = (_e2048 * _e2054);
}
let _e2057 = phi_9545_;
phi_9546_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e2023 > 0f))), vec2(abs(_e2023))) * _e2036) * _e2057);
} else {
let _e2061 = given.uOwn[0i];
if true {
let _e2068 = ldMn;
phi_9538_ = (max(_e2068, 0.001f) * 0.8f);
} else {
let _e2071 = ldMn;
phi_9538_ = mix(1f, 0.76f, _e2071);
}
let _e2074 = phi_9538_;
if false {
let _e2076 = ldOne;
phi_9541_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e2076)));
} else {
if true {
phi_9539_ = 1f;
} else {
let _e2080 = ldOne;
phi_9539_ = max((1f - smoothstep(0f, 1f, ((_e2080 - 0.2f) * 2.2222223f))), 0.001f);
}
let _e2087 = phi_9539_;
if false {
let _e2088 = ldOne;
phi_9540_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e2088)));
} else {
phi_9540_ = 1f;
}
let _e2093 = phi_9540_;
phi_9541_ = (_e2087 * _e2093);
}
let _e2096 = phi_9541_;
phi_9546_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e2061 > 0f))), vec2(abs(_e2061))) * _e2074) * _e2096);
}
let _e2099 = phi_9546_;
ldQ[min(8i, (_e2017 - 1i))] = _e2099;
let _e2101 = LD_N;
let _e2104 = LD_N;
let _e2108 = ldQ[min(8i, (_e2104 - 1i))];
let _e2111 = ldW[min(8i, (_e2101 - 1i))];
ldW[min(8i, (_e2101 - 1i))] = (_e2111 * _e2108.yxxy);
let _e2113 = (*b_6);
if _e2113 {
let _e2114 = LD_N;
let _e2117 = LD_N;
let _e2122 = ldQ[min(8i, (_e2117 - 1i))][0u];
let _e2125 = ldC[min(8i, (_e2114 - 1i))][1u];
ldC[min(8i, (_e2114 - 1i))][1u] = (_e2125 * _e2122);
}
let _e2127 = LD_N;
let _e2130 = (*b_6);
if _e2130 {
let _e2133 = given.uOwn[0i];
if true {
let _e2140 = ldMn;
phi_9551_ = (max(_e2140, 0.001f) * 0.62f);
} else {
let _e2143 = ldMn;
phi_9551_ = mix(1f, 0.76f, _e2143);
}
let _e2146 = phi_9551_;
if false {
let _e2148 = ldOne;
phi_9554_ = (1f + (0.35f * smoothstep(0.3f, 1f, _e2148)));
} else {
if true {
phi_9552_ = 1f;
} else {
let _e2152 = ldOne;
phi_9552_ = max((1f - smoothstep(0f, 1f, ((_e2152 - 0.5f) * 2.2222223f))), 0.001f);
}
let _e2159 = phi_9552_;
if true {
let _e2160 = ldOne;
phi_9553_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e2160)));
} else {
phi_9553_ = 1f;
}
let _e2165 = phi_9553_;
phi_9554_ = (_e2159 * _e2165);
}
let _e2168 = phi_9554_;
phi_9555_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.45f), vec2<f32>(0.8f, 1.6f), vec2((_e2133 > 0f))), vec2(abs(_e2133))) * _e2146) * _e2168);
} else {
let _e2172 = given.uOwn[0i];
if true {
let _e2179 = ldMn;
phi_9547_ = (max(_e2179, 0.001f) * 0.8f);
} else {
let _e2182 = ldMn;
phi_9547_ = mix(1f, 0.76f, _e2182);
}
let _e2185 = phi_9547_;
if false {
let _e2187 = ldOne;
phi_9550_ = (1f + (0.95f * smoothstep(0.3f, 1f, _e2187)));
} else {
if true {
phi_9548_ = 1f;
} else {
let _e2191 = ldOne;
phi_9548_ = max((1f - smoothstep(0f, 1f, (_e2191 * 2.2222223f))), 0.001f);
}
let _e2197 = phi_9548_;
if false {
let _e2198 = ldOne;
phi_9549_ = (1f + (0.4f * smoothstep(0f, 0.5f, _e2198)));
} else {
phi_9549_ = 1f;
}
let _e2203 = phi_9549_;
phi_9550_ = (_e2197 * _e2203);
}
let _e2206 = phi_9550_;
phi_9555_ = ((mix(vec2<f32>(1f, 1f), select(vec2<f32>(1.2f, 0.32f), vec2<f32>(0.62f, 1.55f), vec2((_e2172 > 0f))), vec2(abs(_e2172))) * _e2185) * _e2206);
}
let _e2209 = phi_9555_;
ldQ[min(9i, (_e2127 - 1i))] = _e2209;
let _e2211 = LD_N;
let _e2214 = LD_N;
let _e2218 = ldQ[min(9i, (_e2214 - 1i))];
let _e2221 = ldW[min(9i, (_e2211 - 1i))];
ldW[min(9i, (_e2211 - 1i))] = (_e2221 * _e2218.yxxy);
let _e2223 = (*b_6);
if _e2223 {
let _e2224 = LD_N;
let _e2227 = LD_N;
let _e2232 = ldQ[min(9i, (_e2227 - 1i))][0u];
let _e2235 = ldC[min(9i, (_e2224 - 1i))][1u];
ldC[min(9i, (_e2224 - 1i))][1u] = (_e2235 * _e2232);
}
}
let _e2237 = (*b_6);
phi_3555_ = _e2237;
if _e2237 {
let _e2240 = given.uOwn[2i];
phi_3555_ = (_e2240 < 0f);
}
let _e2243 = phi_3555_;
if _e2243 {
let _e2246 = ldC[0i][0u];
let _e2248 = given.uTravel;
let _e2251 = ldOne;
ldC[0i][0u] = mix(_e2246, sin((_e2248 * 0.05f)), _e2251);
}
}
let _e2255 = given.uOwn[5i];
if (_e2255 > 0f) {
param_184 = _e732;
param_185 = (0.8f + (1.2f * _e707));
let _e2259 = ldLaid_f((&param_184), (&param_185));
let _e2260 = (_e2259 * _e2255);
param_186 = _e717;
param_187 = (0.8f + (1.2f * _e709));
let _e2263 = ldLaid_f((&param_186), (&param_187));
let _e2264 = (_e2263 * _e2255);
param_188 = _e741;
param_189 = (0.8f + (1.2f * _e711));
let _e2267 = ldLaid_f((&param_188), (&param_189));
let _e2268 = (_e2267 * _e2255);
param_190 = _e721;
param_191 = (0.8f + (1.2f * _e713));
let _e2271 = ldLaid_f((&param_190), (&param_191));
let _e2272 = (_e2271 * _e2255);
param_192 = _e728;
param_193 = 0.8f;
let _e2273 = ldLaid_f((&param_192), (&param_193));
let _e2274 = (_e2273 * _e2255);
let _e2275 = ldG[0i];
ldG[0i] = (_e2275 + _e2260);
let _e2277 = (*b_6);
let _e2280 = ldG[1i];
ldG[1i] = (_e2280 + select(_e2264, _e2272, vec3(_e2277)));
let _e2282 = ldG[2i];
ldG[2i] = (_e2282 + _e2268);
let _e2284 = (*b_6);
let _e2287 = ldG[3i];
ldG[3i] = (_e2287 + select(_e2272, _e2274, vec3(_e2284)));
let _e2289 = (*b_6);
let _e2292 = ldG[4i];
ldG[4i] = (_e2292 + select(_e2274, _e2264, vec3(_e2289)));
let _e2294 = ldG[5i];
ldG[5i] = (_e2294 + _e2272);
let _e2296 = ldMany;
if _e2296 {
let _e2297 = LD_N;
let _e2301 = ldG[min(6i, (_e2297 - 1i))];
ldG[min(6i, (_e2297 - 1i))] = (_e2301 + _e2264);
let _e2303 = LD_N;
let _e2307 = ldG[min(7i, (_e2303 - 1i))];
ldG[min(7i, (_e2303 - 1i))] = (_e2307 + _e2268);
let _e2309 = LD_N;
let _e2312 = (*b_6);
let _e2316 = ldG[min(8i, (_e2309 - 1i))];
ldG[min(8i, (_e2309 - 1i))] = (_e2316 + select(_e2260, _e2272, vec3(_e2312)));
let _e2318 = LD_N;
let _e2321 = (*b_6);
let _e2325 = ldG[min(9i, (_e2318 - 1i))];
ldG[min(9i, (_e2318 - 1i))] = (_e2325 + select(_e2272, _e2264, vec3(_e2321)));
}
}
return;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_194: bool;
var ta: vec3<f32>;
var ro: vec3<f32>;
var rd: vec3<f32>;
var gn: vec3<f32>;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var near_1: vec4<f32>;
var param_198: f32;
var param_199: vec3<f32>;
var param_200: vec3<f32>;
var param_201: vec4<f32>;
var param_202: f32;
var param_203: f32;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: vec4<f32>;
var param_207: f32;
var param_208: f32;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec4<f32>;
var param_212: f32;
var param_213: f32;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var param_216: vec4<f32>;
var param_217: f32;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: vec4<f32>;
var param_222: f32;
var param_223: f32;
var param_224: vec3<f32>;
var param_225: vec3<f32>;
var param_226: vec4<f32>;
var param_227: f32;
var param_228: f32;
var param_229: vec3<f32>;
var param_230: vec3<f32>;
var param_231: vec4<f32>;
var param_232: f32;
var param_233: f32;
var param_234: vec3<f32>;
var param_235: vec3<f32>;
var param_236: vec4<f32>;
var param_237: f32;
var param_238: f32;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec4<f32>;
var param_242: f32;
var param_243: f32;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: vec4<f32>;
var param_247: f32;
var gp_1: vec3<f32>;
var e_1: vec3<f32>;
var param_248: f32;
var param_249: vec3<f32>;
var param_250: vec3<f32>;
var param_251: vec4<f32>;
var param_252: f32;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec4<f32>;
var param_257: f32;
var param_258: f32;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var param_261: vec4<f32>;
var param_262: f32;
var param_263: f32;
var param_264: vec3<f32>;
var param_265: vec3<f32>;
var param_266: vec4<f32>;
var param_267: f32;
var param_268: f32;
var param_269: vec3<f32>;
var param_270: vec3<f32>;
var param_271: vec4<f32>;
var param_272: f32;
var param_273: f32;
var param_274: vec3<f32>;
var param_275: vec3<f32>;
var param_276: vec4<f32>;
var param_277: f32;
var param_278: f32;
var param_279: vec3<f32>;
var param_280: vec3<f32>;
var param_281: vec4<f32>;
var param_282: f32;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var param_286: vec4<f32>;
var param_287: f32;
var param_288: f32;
var param_289: vec3<f32>;
var param_290: vec3<f32>;
var param_291: vec4<f32>;
var param_292: f32;
var param_293: f32;
var param_294: vec3<f32>;
var param_295: vec3<f32>;
var param_296: vec4<f32>;
var param_297: f32;
var h0_: vec2<f32>;
var hh: vec2<f32>;
var h_1: vec2<f32>;
var param_298: i32;
var param_299: f32;
var param_300: f32;
var param_301: vec4<f32>;
var x_3: vec2<f32>;
var param_302: f32;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var tilt_1: vec2<f32>;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: vec2<f32>;
var param_319: vec3<f32>;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: vec3<f32>;
var param_329: vec3<f32>;
var param_330: bool;
var param_331: bool;
var param_332: f32;
var param_333: vec2<f32>;
var param_334: i32;
var param_335: i32;
var q_6: vec2<f32>;
var c0_: vec2<f32>;
var param_336: vec2<f32>;
var param_337: f32;
var param_338: vec2<f32>;
var param_339: f32;
var param_340: vec2<f32>;
var g: vec2<f32>;
var param_341: vec2<f32>;
var param_342: vec2<f32>;
var n: vec3<f32>;
var param_343: vec2<f32>;
var param_344: i32;
var param_345: i32;
var l_1: vec3<f32>;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: vec3<f32>;
var param_350: f32;
var how: vec3<f32>;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var bd: vec3<f32>;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: vec3<f32>;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: i32;
var param_368: bool;
var param_369: bool;
var param_370: vec3<f32>;
var param_371: vec3<f32>;
var param_372: vec3<f32>;
var param_373: vec4<f32>;
var param_374: i32;
var param_375: bool;
var param_376: bool;
var param_377: vec3<f32>;
var param_378: vec3<f32>;
var param_379: vec3<f32>;
var param_380: vec4<f32>;
var param_381: i32;
var param_382: bool;
var param_383: bool;
var param_384: vec3<f32>;
var param_385: vec3<f32>;
var param_386: vec3<f32>;
var param_387: vec4<f32>;
var param_388: i32;
var param_389: bool;
var param_390: bool;
var param_391: vec3<f32>;
var param_392: vec3<f32>;
var param_393: vec3<f32>;
var param_394: vec4<f32>;
var param_395: i32;
var param_396: bool;
var param_397: bool;
var param_398: vec3<f32>;
var param_399: vec3<f32>;
var param_400: vec3<f32>;
var param_401: vec4<f32>;
var param_402: i32;
var param_403: bool;
var param_404: bool;
var param_405: vec3<f32>;
var param_406: vec3<f32>;
var param_407: vec3<f32>;
var param_408: vec4<f32>;
var param_409: i32;
var param_410: bool;
var param_411: bool;
var param_412: vec3<f32>;
var param_413: vec3<f32>;
var param_414: vec3<f32>;
var param_415: vec4<f32>;
var param_416: i32;
var param_417: bool;
var param_418: bool;
var param_419: vec3<f32>;
var param_420: vec3<f32>;
var param_421: vec3<f32>;
var param_422: vec4<f32>;
var param_423: i32;
var param_424: bool;
var param_425: bool;
var param_426: vec3<f32>;
var param_427: vec3<f32>;
var param_428: vec3<f32>;
var param_429: vec4<f32>;
var param_430: i32;
var param_431: bool;
var param_432: bool;
var param_433: vec3<f32>;
var param_434: vec3<f32>;
var param_435: vec3<f32>;
var param_436: vec4<f32>;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: vec3<f32>;
var param_441: bool;
var rr_1: vec3<f32>;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: vec3<f32>;
var phi_9737_: vec3<f32>;
var phi_9738_: f32;
var phi_9739_: vec3<f32>;
var phi_9746_: f32;
var phi_9740_: f32;
var phi_9756_: f32;
var phi_9752_: f32;
var phi_9747_: vec3<f32>;
var phi_9749_: f32;
var phi_9758_: vec3<f32>;
var phi_9754_: f32;
var phi_9750_: f32;
var phi_9760_: f32;
var phi_9763_: f32;
var phi_9762_: f32;
var phi_9830_: f32;
var phi_9761_: f32;
var phi_9770_: bool;
var phi_9768_: i32;
var phi_9801_: i32;
var phi_9789_: vec4<f32>;
var phi_9788_: vec4<f32>;
var phi_9776_: f32;
var phi_9804_: i32;
var phi_6417_: bool;
var phi_6429_: bool;
var phi_6435_: bool;
var phi_10236_: bool;
var phi_9800_: i32;
var phi_9809_: f32;
var phi_6480_: bool;
var phi_9886_: f32;
var phi_9869_: i32;
var phi_9813_: f32;
var phi_9842_: vec2<f32>;
var phi_9843_: vec2<f32>;
var phi_9844_: f32;
var phi_9845_: f32;
var phi_9846_: f32;
var phi_9853_: vec3<f32>;
var phi_9852_: i32;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var phi_10109_: vec3<f32>;
var phi_9860_: vec3<f32>;
var phi_6816_: bool;
var phi_9857_: f32;
var phi_9991_: vec3<f32>;
var phi_9872_: f32;
var phi_9873_: f32;
var phi_9896_: f32;
var phi_9893_: f32;
var phi_6978_: bool;
var phi_9891_: f32;
var phi_9926_: f32;
var phi_9923_: f32;
var phi_9924_: f32;
var phi_9932_: f32;
var phi_9933_: f32;
var phi_9941_: vec3<f32>;
var phi_9938_: vec3<f32>;
var phi_9936_: i32;
var phi_10216_: vec3<f32>;
var phi_10217_: vec3<f32>;
var phi_10218_: vec3<f32>;
var phi_10219_: vec3<f32>;
var phi_10228_: f32;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var phi_9945_: vec3<f32>;
var phi_9944_: vec3<f32>;
var phi_9953_: vec3<f32>;
var phi_9946_: vec3<f32>;
var phi_9947_: vec3<f32>;
var phi_9948_: vec3<f32>;
var phi_9949_: vec3<f32>;
var phi_9950_: vec3<f32>;
var phi_9973_: vec3<f32>;
var phi_9974_: vec3<f32>;
var phi_10009_: f32;
var phi_10026_: f32;
var phi_10034_: vec3<f32>;
var phi_10012_: vec3<f32>;
var phi_10011_: vec3<f32>;
var phi_10014_: vec3<f32>;
var phi_10013_: vec3<f32>;
var phi_10037_: vec3<f32>;
var phi_10029_: vec3<f32>;
var phi_10020_: vec3<f32>;
var phi_10018_: vec3<f32>;
var phi_10039_: f32;
var phi_10079_: vec3<f32>;
var phi_10117_: vec3<f32>;
var phi_10116_: vec3<f32>;
var phi_8331_: bool;
var phi_10118_: f32;
var phi_10129_: vec3<f32>;
var phi_10204_: vec3<f32>;
var phi_10180_: vec3<f32>;
var phi_10198_: vec3<f32>;
var phi_10208_: vec3<f32>;
var phi_8778_: bool;
var phi_10205_: vec3<f32>;
var phi_10215_: f32;
var local_12: bool;
var local_13: i32;
var local_14: vec4<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
let _e868 = given.uVar;
let _e869 = (_e868 > 0.5f);
param_194 = _e869;
ldPlace_f((&param_194));
let _e872 = given.uRes[1u];
let _e876 = given.uRes[0u];
let _e878 = clamp(((1.24f * _e872) / _e876), 1f, 1.65f);
let _e879 = select(2.1f, 3.1f, _e869);
let _e880 = (*p_5);
(*p_5) = (_e880 * _e878);
ldPx = (_e878 / (_e872 * _e879));
let _e885 = given.uSpace;
ldSoft = mix(0.047f, 0.107f, _e885);
if _e869 {
phi_9737_ = vec3<f32>(-0.5f, 0.5f, -0.8f);
} else {
let _e888 = given.uLoop;
phi_9737_ = vec3<f32>(-0.82f, 0.44f, (0.5f + (0.06f * sin((6.2831855f * _e888)))));
}
let _e895 = phi_9737_;
ldL = normalize(_e895);
if _e869 {
let _e898 = given.uTime;
phi_9738_ = ((0.02f * sin((_e898 * 0.05f))) - 0.4f);
} else {
let _e904 = given.uTime;
phi_9738_ = (0.1f + (0.03f * sin((_e904 * 0.04f))));
}
let _e910 = phi_9738_;
let _e911 = vec3(_e869);
ta = select(vec3<f32>(0.1f, 0.46f, 0.2f), vec3<f32>(0.1f, -0.15f, 0f), _e911);
let _e913 = cos(_e910);
let _e914 = sin(_e910);
if _e869 {
phi_9739_ = vec3<f32>((_e914 * -0.975f), -0.22f, (_e913 * 0.975f));
} else {
phi_9739_ = vec3<f32>((_e914 * -0.87f), -0.493f, (_e913 * 0.87f));
}
let _e924 = phi_9739_;
let _e925 = ta;
ro = (_e925 - (_e924 * select(6.6f, 8f, _e869)));
let _e931 = given.uOwn[7i];
phi_9758_ = _e924;
phi_9754_ = _e914;
phi_9750_ = _e913;
if (_e931 != 0f) {
if _e869 {
if (_e931 > 0f) {
phi_9746_ = (_e910 - (0.28f * _e931));
} else {
phi_9746_ = (_e910 * (1f + _e931));
}
let _e939 = phi_9746_;
let _e940 = cos(_e939);
let _e941 = sin(_e939);
if (_e931 < 0f) {
let _e948 = ta[0u];
ta[0u] = mix(_e948, 0f, -(_e931));
}
phi_9756_ = _e941;
phi_9752_ = _e940;
phi_9747_ = vec3<f32>((_e941 * -0.975f), -0.22f, (_e940 * 0.975f));
} else {
let _e951 = (_e931 > 0f);
if _e951 {
phi_9740_ = mix(0.493f, 0.97f, _e931);
} else {
phi_9740_ = mix(0.493f, 0.1f, -(_e931));
}
let _e956 = phi_9740_;
let _e959 = sqrt((1f - (_e956 * _e956)));
let _e968 = ta[1u];
ta[1u] = (_e968 - (_e931 * select(0.35f, 0.25f, _e951)));
phi_9756_ = _e914;
phi_9752_ = _e913;
phi_9747_ = vec3<f32>((-(_e914) * _e959), -(_e956), (_e913 * _e959));
}
let _e971 = phi_9756_;
let _e973 = phi_9752_;
let _e975 = phi_9747_;
let _e976 = ta;
if _e869 {
phi_9749_ = 8f;
} else {
phi_9749_ = (6.6f + (1.2f * max(_e931, 0f)));
}
let _e981 = phi_9749_;
ro = (_e976 - (_e975 * _e981));
phi_9758_ = _e975;
phi_9754_ = _e971;
phi_9750_ = _e973;
}
let _e985 = phi_9758_;
let _e987 = phi_9754_;
let _e989 = phi_9750_;
let _e990 = vec3<f32>(_e989, 0f, _e987);
let _e994 = (*p_5)[0u];
let _e998 = (*p_5)[1u];
let _e1001 = normalize((((_e985 * _e879) + (_e990 * _e994)) + (cross(_e985, _e990) * _e998)));
rd = _e1001;
if _e869 {
let _e1003 = ro[2u];
let _e1006 = rd[2u];
phi_9760_ = ((1.7f - _e1003) / max(_e1006, 0.1f));
} else {
let _e1010 = ro[1u];
let _e1012 = rd[1u];
phi_9760_ = (_e1010 / max(-(_e1012), 0.02f));
}
let _e1017 = phi_9760_;
gn = select(vec3<f32>(0f, 1f, 0f), vec3<f32>(0f, 0f, -1f), _e911);
phi_9830_ = 0f;
phi_9761_ = _e1017;
if _e869 {
let _e1020 = ro[1u];
let _e1022 = rd[1u];
let _e1025 = (_e1020 / max(-(_e1022), 0.01f));
let _e1027 = ro[2u];
let _e1030 = rd[2u];
let _e1032 = ((-0.13f - _e1027) / max(_e1030, 0.1f));
let _e1033 = ro[2u];
let _e1034 = rd[2u];
let _e1036 = (_e1033 + (_e1034 * _e1025));
let _e1037 = ro[1u];
let _e1038 = rd[1u];
let _e1040 = (_e1037 + (_e1038 * _e1032));
let _e1041 = ldPx;
let _e1042 = (_e1041 * _e1032);
let _e1043 = rd[1u];
let _e1048 = rd[1u];
param_195 = 0f;
param_196 = _e1042;
param_197 = ((_e1036 - 0.13f) * -(_e1048));
let _e1051 = ldOff_f((&param_195), (&param_196), (&param_197));
let _e1052 = ((step(_e1043, -0.01f) * step(-0.13f, _e1036)) * _e1051);
let _e1056 = (step(_e1040, 0f) * smoothstep((-0.15f - _e1042), -0.15f, _e1040));
if (_e1052 > 0.5f) {
gn = vec3<f32>(0f, 1f, 0f);
phi_9762_ = _e1025;
} else {
phi_9763_ = _e1017;
if (_e1056 > 0f) {
phi_9763_ = _e1032;
}
let _e1061 = phi_9763_;
phi_9762_ = _e1061;
}
let _e1063 = phi_9762_;
phi_9830_ = max(_e1052, _e1056);
phi_9761_ = _e1063;
}
let _e1065 = phi_9830_;
let _e1067 = phi_9761_;
near_1 = vec4<f32>(1f, 1000f, 0f, 0f);
let _e1068 = ro;
ldRo = _e1068;
ldRd = _e1001;
ldN1_ = vec3<f32>(1000f, 0f, 0f);
ldN0_ = vec3<f32>(1000f, 0f, 0f);
let _e1069 = LD_N;
let _e1072 = LD_N;
let _e1075 = LD_N;
param_198 = 0f;
let _e1079 = ldC[min(0i, (_e1069 - 1i))];
param_199 = _e1079;
let _e1081 = ldA[min(0i, (_e1072 - 1i))];
param_200 = _e1081;
let _e1083 = ldW[min(0i, (_e1075 - 1i))];
param_201 = _e1083;
param_202 = _e1067;
ldCross_f((&param_198), (&param_199), (&param_200), (&param_201), (&param_202));
let _e1084 = LD_N;
let _e1087 = LD_N;
let _e1090 = LD_N;
param_203 = 1f;
let _e1094 = ldC[min(1i, (_e1084 - 1i))];
param_204 = _e1094;
let _e1096 = ldA[min(1i, (_e1087 - 1i))];
param_205 = _e1096;
let _e1098 = ldW[min(1i, (_e1090 - 1i))];
param_206 = _e1098;
param_207 = _e1067;
ldCross_f((&param_203), (&param_204), (&param_205), (&param_206), (&param_207));
let _e1099 = LD_N;
let _e1102 = LD_N;
let _e1105 = LD_N;
param_208 = 2f;
let _e1109 = ldC[min(2i, (_e1099 - 1i))];
param_209 = _e1109;
let _e1111 = ldA[min(2i, (_e1102 - 1i))];
param_210 = _e1111;
let _e1113 = ldW[min(2i, (_e1105 - 1i))];
param_211 = _e1113;
param_212 = _e1067;
ldCross_f((&param_208), (&param_209), (&param_210), (&param_211), (&param_212));
let _e1114 = LD_N;
let _e1117 = LD_N;
let _e1120 = LD_N;
param_213 = 3f;
let _e1124 = ldC[min(3i, (_e1114 - 1i))];
param_214 = _e1124;
let _e1126 = ldA[min(3i, (_e1117 - 1i))];
param_215 = _e1126;
let _e1128 = ldW[min(3i, (_e1120 - 1i))];
param_216 = _e1128;
param_217 = _e1067;
ldCross_f((&param_213), (&param_214), (&param_215), (&param_216), (&param_217));
let _e1129 = LD_N;
let _e1132 = LD_N;
let _e1135 = LD_N;
param_218 = 4f;
let _e1139 = ldC[min(4i, (_e1129 - 1i))];
param_219 = _e1139;
let _e1141 = ldA[min(4i, (_e1132 - 1i))];
param_220 = _e1141;
let _e1143 = ldW[min(4i, (_e1135 - 1i))];
param_221 = _e1143;
param_222 = _e1067;
ldCross_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222));
let _e1144 = ldMany;
if (_e869 || _e1144) {
let _e1146 = LD_N;
let _e1149 = LD_N;
let _e1152 = LD_N;
param_223 = 5f;
let _e1156 = ldC[min(5i, (_e1146 - 1i))];
param_224 = _e1156;
let _e1158 = ldA[min(5i, (_e1149 - 1i))];
param_225 = _e1158;
let _e1160 = ldW[min(5i, (_e1152 - 1i))];
param_226 = _e1160;
param_227 = _e1067;
ldCross_f((&param_223), (&param_224), (&param_225), (&param_226), (&param_227));
}
let _e1161 = ldMany;
if _e1161 {
let _e1162 = LD_N;
let _e1165 = LD_N;
let _e1168 = LD_N;
param_228 = 6f;
let _e1172 = ldC[min(6i, (_e1162 - 1i))];
param_229 = _e1172;
let _e1174 = ldA[min(6i, (_e1165 - 1i))];
param_230 = _e1174;
let _e1176 = ldW[min(6i, (_e1168 - 1i))];
param_231 = _e1176;
param_232 = _e1067;
ldCross_f((&param_228), (&param_229), (&param_230), (&param_231), (&param_232));
let _e1177 = LD_N;
let _e1180 = LD_N;
let _e1183 = LD_N;
param_233 = 7f;
let _e1187 = ldC[min(7i, (_e1177 - 1i))];
param_234 = _e1187;
let _e1189 = ldA[min(7i, (_e1180 - 1i))];
param_235 = _e1189;
let _e1191 = ldW[min(7i, (_e1183 - 1i))];
param_236 = _e1191;
param_237 = _e1067;
ldCross_f((&param_233), (&param_234), (&param_235), (&param_236), (&param_237));
let _e1192 = LD_N;
let _e1195 = LD_N;
let _e1198 = LD_N;
param_238 = 8f;
let _e1202 = ldC[min(8i, (_e1192 - 1i))];
param_239 = _e1202;
let _e1204 = ldA[min(8i, (_e1195 - 1i))];
param_240 = _e1204;
let _e1206 = ldW[min(8i, (_e1198 - 1i))];
param_241 = _e1206;
param_242 = _e1067;
ldCross_f((&param_238), (&param_239), (&param_240), (&param_241), (&param_242));
let _e1207 = LD_N;
let _e1210 = LD_N;
let _e1213 = LD_N;
param_243 = 9f;
let _e1217 = ldC[min(9i, (_e1207 - 1i))];
param_244 = _e1217;
let _e1219 = ldA[min(9i, (_e1210 - 1i))];
param_245 = _e1219;
let _e1221 = ldW[min(9i, (_e1213 - 1i))];
param_246 = _e1221;
param_247 = _e1067;
ldCross_f((&param_243), (&param_244), (&param_245), (&param_246), (&param_247));
}
let _e1222 = ro;
let _e1224 = (_e1222 + (_e1001 * _e1067));
gp_1 = _e1224;
let _e1225 = ldN0_;
let _e1226 = ldN1_;
e_1 = _e1225;
let _e1227 = reflect(_e1001, vec3<f32>(0f, 1f, 0f));
let _e1228 = (_e1224 + vec3<f32>(0f, 0.004f, 0f));
let _e1229 = ldDim;
if _e1229 {
ldN1_ = vec3<f32>(1000f, 0f, 0f);
ldN0_ = vec3<f32>(1000f, 0f, 0f);
ldRo = _e1228;
ldRd = _e1227;
let _e1230 = LD_N;
let _e1233 = LD_N;
let _e1236 = LD_N;
param_248 = 0f;
let _e1240 = ldC[min(0i, (_e1230 - 1i))];
param_249 = _e1240;
let _e1242 = ldA[min(0i, (_e1233 - 1i))];
param_250 = _e1242;
let _e1244 = ldW[min(0i, (_e1236 - 1i))];
param_251 = _e1244;
param_252 = 40f;
ldCross_f((&param_248), (&param_249), (&param_250), (&param_251), (&param_252));
let _e1245 = LD_N;
let _e1248 = LD_N;
let _e1251 = LD_N;
param_253 = 1f;
let _e1255 = ldC[min(1i, (_e1245 - 1i))];
param_254 = _e1255;
let _e1257 = ldA[min(1i, (_e1248 - 1i))];
param_255 = _e1257;
let _e1259 = ldW[min(1i, (_e1251 - 1i))];
param_256 = _e1259;
param_257 = 40f;
ldCross_f((&param_253), (&param_254), (&param_255), (&param_256), (&param_257));
let _e1260 = LD_N;
let _e1263 = LD_N;
let _e1266 = LD_N;
param_258 = 2f;
let _e1270 = ldC[min(2i, (_e1260 - 1i))];
param_259 = _e1270;
let _e1272 = ldA[min(2i, (_e1263 - 1i))];
param_260 = _e1272;
let _e1274 = ldW[min(2i, (_e1266 - 1i))];
param_261 = _e1274;
param_262 = 40f;
ldCross_f((&param_258), (&param_259), (&param_260), (&param_261), (&param_262));
let _e1275 = LD_N;
let _e1278 = LD_N;
let _e1281 = LD_N;
param_263 = 3f;
let _e1285 = ldC[min(3i, (_e1275 - 1i))];
param_264 = _e1285;
let _e1287 = ldA[min(3i, (_e1278 - 1i))];
param_265 = _e1287;
let _e1289 = ldW[min(3i, (_e1281 - 1i))];
param_266 = _e1289;
param_267 = 40f;
ldCross_f((&param_263), (&param_264), (&param_265), (&param_266), (&param_267));
let _e1290 = LD_N;
let _e1293 = LD_N;
let _e1296 = LD_N;
param_268 = 4f;
let _e1300 = ldC[min(4i, (_e1290 - 1i))];
param_269 = _e1300;
let _e1302 = ldA[min(4i, (_e1293 - 1i))];
param_270 = _e1302;
let _e1304 = ldW[min(4i, (_e1296 - 1i))];
param_271 = _e1304;
param_272 = 40f;
ldCross_f((&param_268), (&param_269), (&param_270), (&param_271), (&param_272));
let _e1305 = ldMany;
if (_e869 || _e1305) {
let _e1307 = LD_N;
let _e1310 = LD_N;
let _e1313 = LD_N;
param_273 = 5f;
let _e1317 = ldC[min(5i, (_e1307 - 1i))];
param_274 = _e1317;
let _e1319 = ldA[min(5i, (_e1310 - 1i))];
param_275 = _e1319;
let _e1321 = ldW[min(5i, (_e1313 - 1i))];
param_276 = _e1321;
param_277 = 40f;
ldCross_f((&param_273), (&param_274), (&param_275), (&param_276), (&param_277));
}
let _e1322 = ldMany;
if _e1322 {
let _e1323 = LD_N;
let _e1326 = LD_N;
let _e1329 = LD_N;
param_278 = 6f;
let _e1333 = ldC[min(6i, (_e1323 - 1i))];
param_279 = _e1333;
let _e1335 = ldA[min(6i, (_e1326 - 1i))];
param_280 = _e1335;
let _e1337 = ldW[min(6i, (_e1329 - 1i))];
param_281 = _e1337;
param_282 = 40f;
ldCross_f((&param_278), (&param_279), (&param_280), (&param_281), (&param_282));
let _e1338 = LD_N;
let _e1341 = LD_N;
let _e1344 = LD_N;
param_283 = 7f;
let _e1348 = ldC[min(7i, (_e1338 - 1i))];
param_284 = _e1348;
let _e1350 = ldA[min(7i, (_e1341 - 1i))];
param_285 = _e1350;
let _e1352 = ldW[min(7i, (_e1344 - 1i))];
param_286 = _e1352;
param_287 = 40f;
ldCross_f((&param_283), (&param_284), (&param_285), (&param_286), (&param_287));
let _e1353 = LD_N;
let _e1356 = LD_N;
let _e1359 = LD_N;
param_288 = 8f;
let _e1363 = ldC[min(8i, (_e1353 - 1i))];
param_289 = _e1363;
let _e1365 = ldA[min(8i, (_e1356 - 1i))];
param_290 = _e1365;
let _e1367 = ldW[min(8i, (_e1359 - 1i))];
param_291 = _e1367;
param_292 = 40f;
ldCross_f((&param_288), (&param_289), (&param_290), (&param_291), (&param_292));
let _e1368 = LD_N;
let _e1371 = LD_N;
let _e1374 = LD_N;
param_293 = 9f;
let _e1378 = ldC[min(9i, (_e1368 - 1i))];
param_294 = _e1378;
let _e1380 = ldA[min(9i, (_e1371 - 1i))];
param_295 = _e1380;
let _e1382 = ldW[min(9i, (_e1374 - 1i))];
param_296 = _e1382;
param_297 = 40f;
ldCross_f((&param_293), (&param_294), (&param_295), (&param_296), (&param_297));
}
let _e1383 = ro;
ldRo = _e1383;
ldRd = _e1001;
}
h0_ = vec2<f32>(1000f, 0f);
hh = vec2<f32>(1000f, 0f);
let _e1385 = ldN0_[2u];
let _e1386 = i32(_e1385);
phi_9770_ = false;
phi_9768_ = 0i;
phi_9801_ = -1i;
phi_9789_ = vec4<f32>(1f, 1000f, 0f, 0f);
loop {
let _e1388 = phi_9770_;
let _e1390 = phi_9768_;
let _e1392 = phi_9801_;
let _e1394 = phi_9789_;
phi_9800_ = _e1392;
if (_e1390 < 3i) {
let _e1396 = ldDim;
phi_9788_ = _e1394;
if _e1396 {
let _e1397 = near_1;
phi_9788_ = _e1397;
}
let _e1399 = phi_9788_;
let _e1401 = e_1[2u];
let _e1403 = ldDim;
local_14 = _e1399;
if (_e1403 && _e1388) {
let _e1406 = e_1[1u];
phi_9776_ = _e1406;
} else {
let _e1408 = e_1[1u];
let _e1410 = h0_[0u];
phi_9776_ = min(_e1408, min(_e1410, _e1067));
}
let _e1414 = phi_9776_;
param_298 = i32(_e1401);
let _e1416 = e_1[0u];
param_299 = _e1416;
param_300 = _e1414;
let _e1417 = near_1;
param_301 = _e1417;
let _e1418 = ldMarch_f((&param_298), (&param_299), (&param_300), (&param_301));
let _e1419 = param_301;
near_1 = _e1419;
h_1 = _e1418;
let _e1420 = ldDim;
if (_e1420 && _e1388) {
hh = _e1418;
near_1 = _e1399;
phi_9800_ = _e1392;
break;
}
let _e1423 = h_1[0u];
let _e1425 = h0_[0u];
phi_9804_ = _e1392;
if (_e1423 < _e1425) {
h0_ = _e1418;
let _e1427 = e_1[2u];
phi_9804_ = i32(_e1427);
}
let _e1430 = phi_9804_;
e_1 = _e1226;
let _e1431 = (_e1390 > 0i);
local_13 = _e1430;
phi_6417_ = _e1431;
if !(_e1431) {
let _e1433 = e_1[0u];
let _e1435 = e_1[1u];
let _e1436 = h0_[0u];
phi_6417_ = (_e1433 >= min(_e1435, min(_e1436, _e1067)));
}
let _e1441 = phi_6417_;
phi_10236_ = _e1388;
if _e1441 {
let _e1442 = ldDim;
let _e1444 = (_e1442 && !(_e869));
phi_6429_ = _e1444;
if _e1444 {
let _e1445 = h0_[0u];
phi_6429_ = (_e1445 > 900f);
}
let _e1448 = phi_6429_;
phi_6435_ = _e1448;
if _e1448 {
let _e1450 = ldN0_[0u];
phi_6435_ = (_e1450 < 40f);
}
let _e1453 = phi_6435_;
if _e1453 {
let _e1455 = ldN0_[0u];
let _e1457 = ldN0_;
e_1 = vec3<f32>(max(_e1455, 0.01f), _e1457.y, _e1457.z);
ldRo = _e1228;
ldRd = _e1227;
} else {
phi_9800_ = _e1430;
break;
}
phi_10236_ = true;
}
let _e1463 = phi_10236_;
local_12 = _e1463;
continue;
} else {
break;
}
continuing {
let _e2922 = local_12;
phi_9770_ = _e2922;
phi_9768_ = (_e1390 + 1i);
let _e2926 = local_13;
phi_9801_ = _e2926;
let _e2929 = local_14;
phi_9789_ = _e2929;
}
}
let _e1466 = phi_9800_;
let _e1468 = h0_[0u];
let _e1470 = h0_[1u];
if (_e1466 >= 0i) {
phi_9809_ = 1f;
} else {
let _e1473 = near_1[0u];
phi_9809_ = clamp(((1f - _e1473) * 1.4285715f), 0f, 1f);
}
let _e1478 = phi_9809_;
let _e1480 = near_1[1u];
let _e1481 = (_e1480 < _e1468);
phi_6480_ = _e1481;
if _e1481 {
let _e1483 = near_1[0u];
phi_6480_ = (_e1483 < 0.65f);
}
let _e1486 = phi_6480_;
phi_9886_ = _e1470;
phi_9869_ = _e1466;
phi_9813_ = _e1468;
if (_e1486 || (_e1466 < 0i)) {
let _e1490 = near_1[2u];
let _e1492 = near_1[1u];
let _e1494 = near_1[3u];
phi_9886_ = _e1494;
phi_9869_ = i32(_e1490);
phi_9813_ = _e1492;
}
let _e1496 = phi_9886_;
let _e1498 = phi_9869_;
let _e1500 = phi_9813_;
let _e1501 = (_e1478 > 0.5f);
let _e1502 = ro;
let _e1505 = (_e1502 + (_e1001 * min(_e1500, 60f)));
let _e1506 = ldPx;
let _e1507 = (_e1067 * _e1506);
let _e1509 = (_e869 && (_e1065 < 0.5f));
if _e869 {
if _e1509 {
phi_9842_ = (_e1224.xy * vec2<f32>(1f, 0.25f));
} else {
let _e1513 = gp_1[0u];
let _e1515 = gp_1[1u];
let _e1518 = gp_1[2u];
phi_9842_ = vec2<f32>(_e1513, ((_e1515 * 1.4f) + _e1518));
}
let _e1522 = phi_9842_;
phi_9843_ = _e1522;
} else {
param_302 = 0.42f;
let _e1523 = rot_f((&param_302));
phi_9843_ = ((_e1523 * _e1224.xz) + vec2<f32>(3f, 7.3f));
}
let _e1528 = phi_9843_;
x_3 = _e1528;
if _e869 {
phi_9844_ = 3f;
} else {
let _e1530 = x_3[1u];
phi_9844_ = floor((_e1530 * 0.7407407f));
}
let _e1534 = phi_9844_;
let _e1536 = fract((_e1534 * 0.618f));
let _e1538 = x_3[1u];
if _e869 {
phi_9845_ = 0f;
} else {
phi_9845_ = (_e1536 * 9f);
}
let _e1547 = phi_9845_;
let _e1549 = x_3[0u];
x_3[0u] = (_e1549 + _e1547);
let _e1551 = x_3[0u];
let _e1555 = x_3[1u];
param_303 = vec2<f32>(((_e1551 * 0.42f) + (_e1534 * 5.3f)), ((_e1555 * 1.1f) + _e1534));
let _e1559 = noise_ff((&param_303));
if _e869 {
phi_9846_ = _e1559;
} else {
let _e1560 = x_3[1u];
phi_9846_ = (0.5f + (0.5f * sin((((_e1560 * 19f) + (_e1559 * 17f)) + (_e1534 * 4f)))));
}
let _e1570 = phi_9846_;
let _e1571 = x_3[0u];
let _e1573 = x_3[1u];
param_304 = vec2<f32>((_e1571 * 2.5f), ((_e1573 * 70f) + (_e1534 * 11f)));
let _e1578 = noise_ff((&param_304));
param_305 = 0.006f;
param_306 = 0.02f;
param_307 = _e1507;
let _e1579 = ldOff_f((&param_305), (&param_306), (&param_307));
let _e1581 = x_3[1u];
let _e1585 = fract(((_e1581 * 9f) + (5f * _e1559)));
param_308 = 0.9f;
param_309 = 1f;
param_310 = _e1585;
let _e1588 = ldOff_f((&param_308), (&param_309), (&param_310));
let _e1593 = ((((0.27f * smoothstep(0f, 0.75f, _e1585)) * _e1588) + (0.36f * (_e1578 * _e1579))) + (0.32f * _e1570));
tilt_1 = vec2<f32>(0f, 0f);
param_311 = 0f;
param_312 = (0.016f + _e1507);
param_313 = ((0.5f - abs((fract((_e1538 * 0.7407407f)) - 0.5f))) * 1.35f);
let _e1600 = ldOff_f((&param_311), (&param_312), (&param_313));
phi_10109_ = vec3<f32>(0f, 0f, 0f);
phi_9860_ = ((mix(vec3<f32>(0.72f, 0.55f, 0.37f), vec3<f32>(0.5f, 0.345f, 0.2f), vec3(_e1593)) * (0.9f + (0.16f * _e1536))) * (1f - (0.5f * _e1600)));
if _e869 {
let _e1605 = gp_1[0u];
let _e1607 = ((_e1605 + 2.6f) * 0.1923077f);
let _e1609 = gp_1[1u];
param_314 = _e1609;
param_315 = -0.11f;
param_316 = -0.04f;
param_317 = _e1507;
let _e1610 = ldIn_f((&param_314), (&param_315), (&param_316), (&param_317));
let _e1611 = (_e1610 * _e1065);
let _e1613 = given.uLoop;
let _e1614 = (_e1607 - _e1613);
phi_9853_ = vec3<f32>(0f, 0f, 0f);
phi_9852_ = select(0i, 1i, (_e1611 > 0f));
loop {
let _e1619 = phi_9853_;
let _e1621 = phi_9852_;
local_8 = _e1619;
local_9 = _e1619;
if (_e1621 > 0i) {
let _e1623 = gp_1[1u];
param_318 = vec2<f32>(_e1607, (0.5f + ((_e1623 + 0.075f) * 5f)));
let _e1628 = piece_f((&param_318));
let _e1629 = _e1628.xyz;
param_319 = (_e1629 * _e1629);
param_320 = 1.4f;
let _e1631 = ldRich_f((&param_319), (&param_320));
local_15 = _e1631;
continue;
} else {
break;
}
continuing {
let _e2950 = local_15;
phi_9853_ = _e2950;
phi_9852_ = (_e1621 - 1i);
}
}
let _e1642 = local_8;
let _e1650 = local_9;
let _e1653 = given.uEnergy;
param_321 = 0.95f;
param_322 = 1f;
param_323 = _e1613;
let _e1663 = ldOff_f((&param_321), (&param_322), (&param_323));
phi_10109_ = ((((_e1650 * 0.5f) * _e1653) + ((((vec3<f32>(1f, 0.8f, 0.5f) * exp((((_e1614 * -5.2f) * (_e1614 * 5.2f)) * 60f))) * 0.4f) * smoothstep(0f, 0.05f, _e1613)) * _e1663)) * _e1611);
phi_9860_ = mix(mix(vec3<f32>(0.075f, 0.165f, 0.185f), vec3<f32>(0.115f, 0.205f, 0.21f), vec3(((_e1559 * 0.6f) + (_e1570 * 0.4f)))), mix((vec3<f32>(0.3f, 0.18f, 0.09f) * (0.7f + (0.5f * _e1593))), (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e1642 * 0.9f)), vec3(_e1611)), vec3(_e1065));
}
let _e1668 = phi_10109_;
let _e1670 = phi_9860_;
let _e1673 = given.uOwn[3i];
let _e1674 = (_e1673 != 0f);
phi_6816_ = _e1674;
if !(_e1674) {
let _e1678 = given.uOwn[4i];
phi_6816_ = (_e1678 != 0f);
}
let _e1681 = phi_6816_;
phi_9991_ = _e1670;
if _e1681 {
if _e869 {
let _e1683 = gp_1[1u];
param_324 = _e1683;
param_325 = -0.11f;
param_326 = -0.04f;
param_327 = _e1507;
let _e1684 = ldIn_f((&param_324), (&param_325), (&param_326), (&param_327));
phi_9857_ = (_e1684 * _e1065);
} else {
phi_9857_ = 0f;
}
let _e1687 = phi_9857_;
param_328 = _e1670;
param_329 = _e1224;
param_330 = _e869;
param_331 = _e1509;
param_332 = _e1507;
let _e1688 = tilt_1;
param_333 = _e1688;
let _e1689 = ldLay_f((&param_328), (&param_329), (&param_330), (&param_331), (&param_332), (&param_333));
let _e1690 = param_333;
tilt_1 = _e1690;
phi_9991_ = mix(_e1689, _e1670, vec3(_e1687));
}
let _e1694 = phi_9991_;
param_334 = _e1498;
ldTake_f((&param_334));
let _e1696 = ldK[_e1498];
param_335 = _e1498;
let _e1697 = ldSp_f((&param_335));
let _e1698 = (5i * _e1697);
let _e1699 = (_e1696 == 4i);
if _e1699 {
let _e1701 = given.uHits;
phi_9872_ = _e1701;
} else {
let _e1703 = ldV[_e1696];
phi_9872_ = _e1703;
}
let _e1705 = phi_9872_;
if _e1699 {
let _e1707 = given.uHits;
phi_9873_ = _e1707;
} else {
phi_9873_ = 0f;
}
let _e1709 = phi_9873_;
let _e1711 = ldA[_e1498];
let _e1713 = ldC[_e1498];
let _e1714 = (_e1505 - _e1713);
let _e1715 = dot(_e1714, _e1711);
let _e1717 = (_e1714 - (_e1711 * _e1715));
let _e1719 = (length(_e1717) + 0.0001f);
let _e1721 = (_e1717 / vec3(_e1719));
let _e1722 = cross(_e1711, _e1721);
q_6 = vec2<f32>(_e1719, _e1715);
let _e1726 = given.uOwn[1i];
let _e1727 = (_e1726 != 0f);
phi_9896_ = 0f;
phi_9893_ = _e1496;
if _e1727 {
let _e1728 = ldBx;
let _e1730 = ldBy;
let _e1732 = vec2<f32>(dot(_e1721, _e1728), dot(_e1721, _e1730));
c0_ = _e1732;
let _e1734 = c0_[1u];
let _e1737 = c0_[0u];
param_336 = _e1732;
param_337 = _e1719;
let _e1742 = ldRim_f((&param_336), (&param_337));
param_338 = normalize((_e1732 + (vec2<f32>(-(_e1734), _e1737) * 0.02f)));
param_339 = _e1719;
let _e1743 = ldRim_f((&param_338), (&param_339));
let _e1747 = q_6[0u];
q_6[0u] = (_e1747 * _e1742);
phi_9896_ = ((_e1743 - _e1742) * 50f);
phi_9893_ = (_e1496 * 1.2820513f);
}
let _e1751 = phi_9896_;
let _e1753 = phi_9893_;
let _e1754 = ldOther;
phi_6978_ = _e1754;
if _e1754 {
let _e1757 = given.uOwn[5i];
phi_6978_ = (_e1757 < 0f);
}
let _e1760 = phi_6978_;
phi_9891_ = _e1753;
if _e1760 {
let _e1761 = q_6;
param_340 = _e1761;
let _e1762 = ldAll_f((&param_340));
phi_9891_ = _e1762;
}
let _e1764 = phi_9891_;
let _e1765 = q_6;
param_341 = (_e1765 + vec2<f32>(0.003f, 0f));
let _e1767 = ldAll_f((&param_341));
let _e1768 = q_6;
param_342 = (_e1768 + vec2<f32>(0f, 0.003f));
let _e1770 = ldAll_f((&param_342));
let _e1775 = normalize(((vec2<f32>(_e1767, _e1770) - vec2(_e1764)) + vec2<f32>(0.000001f, 0.000001f)));
g = _e1775;
let _e1777 = g[0u];
let _e1780 = g[1u];
n = ((_e1721 * _e1777) + (_e1711 * _e1780));
if _e1727 {
let _e1783 = n;
let _e1785 = g[0u];
n = normalize((_e1783 + ((_e1722 * _e1751) * _e1785)));
}
let _e1789 = q_6;
param_343 = (_e1789 + (_e1775 * 0.11f));
let _e1792 = ldAll_f((&param_343));
let _e1796 = (0.4f + (0.6f * clamp((_e1792 * 9.090909f), 0f, 1f)));
let _e1797 = ldOther;
phi_9926_ = _e1719;
phi_9923_ = _e1715;
if _e1797 {
let _e1799 = q_6[0u];
let _e1801 = ldSc[0u];
let _e1804 = ldSc[1u];
phi_9926_ = (_e1799 / _e1801);
phi_9923_ = (_e1715 / _e1804);
}
let _e1807 = phi_9926_;
let _e1809 = phi_9923_;
param_344 = _e1498;
let _e1810 = ldSide_f((&param_344));
let _e1811 = dot(_e1721, _e1810);
let _e1813 = dot(_e1721, cross(_e1711, _e1810));
param_345 = _e1498;
let _e1821 = ldSpin_f((&param_345));
let _e1822 = (atan2(_e1813, (_e1811 + select(0f, 1f, ((abs(_e1811) + abs(_e1813)) < 0.0001f)))) + _e1821);
let _e1823 = ldPx;
let _e1825 = n;
let _e1830 = ((_e1500 * _e1823) / max(clamp(-(dot(_e1825, _e1001)), 0f, 1f), 0.2f));
if _e869 {
let _e1832 = ldS;
phi_9924_ = (abs(_e1809) - _e1832);
} else {
phi_9924_ = _e1809;
}
let _e1835 = phi_9924_;
let _e1840 = vec3<f32>((_e1807 * cos(_e1822)), _e1809, (_e1807 * sin(_e1822)));
l_1 = _e1840;
let _e1844 = l_1[1u];
let _e1849 = fract((length(((_e1840.xz - vec2<f32>(0.31f, 0.17f)) - (vec2<f32>(0.06f, -0.04f) * _e1844))) * 12f));
param_346 = 0.88f;
param_347 = 1f;
param_348 = _e1849;
let _e1852 = ldOff_f((&param_346), (&param_347), (&param_348));
let _e1855 = (vec3<f32>(0.52f, 0.32f, 0.165f) * (0.84f + ((0.2f * smoothstep(0f, 0.8f, _e1849)) * _e1852)));
let _e1860 = given.uKind[_e1696];
param_349 = _e1860;
param_350 = (0.95f + (0.45f * _e1705));
let _e1861 = ldRich_f((&param_349), (&param_350));
let _e1866 = (((_e1861 * _e1861) * (0.68f + (0.38f * _e1705))) + vec3<f32>(0.03f, 0.026f, 0.02f));
let _e1869 = LD_P[(_e1698 + 4i)];
how = _e1869;
let _e1871 = how[2u];
let _e1873 = select(_e1835, _e1807, (_e1871 > 0.5f));
if _e869 {
phi_9933_ = smoothstep((0.21f - _e1830), (0.21f + _e1830), _e1835);
} else {
let _e1877 = how[2u];
if (_e1877 > 0.5f) {
param_351 = _e1835;
param_352 = 0.42f;
param_353 = 0.62f;
param_354 = 0.01f;
let _e1879 = ldIn_f((&param_351), (&param_352), (&param_353), (&param_354));
phi_9932_ = _e1879;
} else {
phi_9932_ = 1f;
}
let _e1881 = phi_9932_;
phi_9933_ = _e1881;
}
let _e1883 = phi_9933_;
let _e1885 = how[0u];
let _e1888 = how[1u];
let _e1897 = how[0u];
let _e1899 = how[1u];
phi_9941_ = vec3<f32>(0f, 0f, 0f);
phi_9938_ = _e1855;
phi_9936_ = select(4i, 0i, (_e1478 > 0f));
loop {
let _e1908 = phi_9941_;
let _e1910 = phi_9938_;
let _e1912 = phi_9936_;
local_10 = _e1910;
local_11 = _e1908;
local_18 = _e1908;
local_19 = _e1910;
if (_e1912 < 4i) {
let _e1916 = LD_P[(_e1698 + _e1912)];
bd = _e1916;
let _e1918 = bd[2u];
if (_e1918 < 0.5f) {
phi_10219_ = _e1866;
} else {
let _e1920 = bd[2u];
if (_e1920 < 1.5f) {
phi_10218_ = vec3<f32>(0.66f, 0.6f, 0.48f);
} else {
let _e1922 = bd[2u];
if (_e1922 < 2.5f) {
let _e1924 = LD_INK;
phi_10217_ = _e1924;
} else {
let _e1925 = bd[2u];
if (_e1925 < 3.5f) {
phi_10216_ = vec3<f32>(0.66f, 0.6f, 0.48f);
} else {
phi_10216_ = (_e1866 * 0.6f);
}
let _e1929 = phi_10216_;
phi_10217_ = mix(_e1866, _e1929, vec3(clamp(((((0.25f - abs((fract((((_e1822 * _e1885) + (_e1873 * _e1888)) * 0.15915494f)) - 0.5f))) * 6f) / (_e1830 * ((_e1897 / _e1807) + _e1899))) + 0.5f), 0f, 1f)));
}
let _e1933 = phi_10217_;
phi_10218_ = _e1933;
}
let _e1935 = phi_10218_;
phi_10219_ = _e1935;
}
let _e1937 = phi_10219_;
param_355 = _e1873;
let _e1939 = bd[0u];
param_356 = _e1939;
let _e1941 = bd[1u];
param_357 = _e1941;
param_358 = _e1830;
let _e1942 = ldIn_f((&param_355), (&param_356), (&param_357), (&param_358));
if (_e1912 < 3i) {
let _e1947 = bd[1u];
let _e1949 = bd[1u];
param_359 = _e1873;
param_360 = (_e1947 - 0.002f);
param_361 = (_e1949 + 0.02f);
param_362 = max(_e1830, 0.002f);
let _e1952 = ldIn_f((&param_359), (&param_360), (&param_361), (&param_362));
phi_10228_ = (_e1952 * _e1883);
} else {
phi_10228_ = 0f;
}
let _e1955 = phi_10228_;
let _e1963 = given.uBands[((_e1696 * 3i) + _e1912)];
let _e1965 = given.uEnergy;
local_16 = (_e1908 + ((vec3<f32>(1f, 0.72f, 0.36f) * _e1955) * ((_e1963 * (0.4f + (1.6f * _e1965))) + (2f * _e1709))));
local_17 = mix(mix(_e1910, _e1937, vec3((_e1942 * _e1883))), vec3<f32>(0.62f, 0.45f, 0.2f), vec3(_e1955));
continue;
} else {
break;
}
continuing {
let _e2972 = local_16;
phi_9941_ = _e2972;
let _e2975 = local_17;
phi_9938_ = _e2975;
phi_9936_ = (_e1912 + 1i);
}
}
let _e1976 = given.uOwn[6i];
let _e2986 = local_18;
phi_9945_ = _e2986;
let _e2989 = local_19;
phi_9944_ = _e2989;
if (_e1976 < 0f) {
let _e1979 = ((_e1807 + _e1835) * 13f);
let _e1980 = fwidth(_e1979);
let _e1998 = local_10;
let _e2002 = local_11;
phi_9945_ = (_e2002 * (1f + _e1976));
phi_9944_ = mix(_e1998, mix(_e1866, vec3<f32>(0.66f, 0.6f, 0.48f), vec3(smoothstep((-0.01f - _e1980), (_e1980 + 0.01f), ((abs((fract(_e1979) - 0.5f)) - 0.27f) + (0.12f * sin((floor(_e1979) * 2.4f))))))), vec3(-(_e1976)));
}
let _e2005 = phi_9945_;
let _e2007 = phi_9944_;
let _e2008 = (_e1976 > 0f);
phi_9953_ = _e2005;
phi_9946_ = _e2007;
if _e2008 {
param_363 = (_e1840 * 6f);
let _e2010 = noise_f((&param_363));
phi_9953_ = (_e2005 * (1f - (0.85f * _e1976)));
phi_9946_ = mix(_e2007, ((_e1866 * (0.82f + (0.3f * _e2010))) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e1976));
}
let _e2021 = phi_9953_;
let _e2023 = phi_9946_;
phi_9948_ = _e2023;
if (_e1696 == 2i) {
if (_e1976 != 0f) {
phi_9947_ = mix(_e1855, _e2023, vec3(abs(_e1976)));
} else {
phi_9947_ = _e1855;
}
let _e2030 = phi_9947_;
let _e2031 = g[0u];
phi_9948_ = mix(_e2023, _e2030, vec3((smoothstep(0.75f, 0.95f, _e2031) * _e1883)));
}
let _e2037 = phi_9948_;
let _e2040 = ldF[5i][0u];
let _e2044 = ldF[5i][1u];
let _e2047 = smoothstep(0f, 0.02f, ((_e1835 - _e2040) + (_e2044 * 0.6f)));
if _e869 {
phi_9950_ = _e1866;
} else {
if _e2008 {
let _e2048 = LD_INK;
phi_9949_ = mix(_e2048, _e1866, vec3(_e1976));
} else {
let _e2051 = LD_INK;
phi_9949_ = _e2051;
}
let _e2053 = phi_9949_;
phi_9950_ = _e2053;
}
let _e2055 = phi_9950_;
let _e2057 = mix(_e2037, _e2055, vec3(_e2047));
let _e2061 = given.uKeys;
let _e2065 = (_e2021 + (((_e1866 * _e1709) * 0.7f) + ((vec3<f32>(0.35f, 0.245f, 0.14f) * _e2061) * _e2047)));
phi_9973_ = _e2057;
if (_e869 && (_e1696 == 0i)) {
phi_9973_ = (_e2057 * (1f - (0.4f * smoothstep(0.4f, 0.44f, _e1835))));
}
let _e2073 = phi_9973_;
param_364 = 0.006f;
param_365 = 0.02f;
param_366 = _e1830;
let _e2081 = ldOff_f((&param_364), (&param_365), (&param_366));
let _e2085 = l_1[0u];
let _e2087 = l_1[1u];
let _e2093 = l_1[2u];
let _e2095 = l_1[1u];
let _e2102 = (_e2073 * ((0.91f + ((0.12f * abs(((fract(((_e1807 - _e1809) * 24f)) * 2f) - 1f))) * _e2081)) * (1f + ((0.07f * sin(((_e2085 * 19f) + (_e2087 * 13f)))) * sin(((_e2093 * 17f) - (_e2095 * 9f)))))));
let _e2103 = !(_e1501);
let _e2104 = (_e1509 && _e2103);
if _e1501 {
let _e2105 = n;
phi_9974_ = (_e1505 + (_e2105 * 0.006f));
} else {
phi_9974_ = _e1224;
}
let _e2109 = phi_9974_;
ldP = _e2109;
let _e2110 = n;
let _e2111 = gn;
ldNo = select(_e2111, _e2110, vec3(_e1501));
ldGp = _e1224;
ldGa = _e1694;
ldGw = _e1507;
ldSh = 1f;
ldAo = 1f;
ldBl = vec3<f32>(0f, 0f, 0f);
if _e2104 {
ldSoft = 0.2f;
}
let _e2116 = LD_N;
let _e2119 = LD_N;
let _e2122 = LD_N;
let _e2125 = LD_N;
param_367 = 0i;
param_368 = _e869;
param_369 = (_e1501 && (_e1498 == 0i));
let _e2129 = ldG[min(0i, (_e2116 - 1i))];
param_370 = _e2129;
let _e2131 = ldC[min(0i, (_e2119 - 1i))];
param_371 = _e2131;
let _e2133 = ldA[min(0i, (_e2122 - 1i))];
param_372 = _e2133;
let _e2135 = ldW[min(0i, (_e2125 - 1i))];
param_373 = _e2135;
ldCast_f((&param_367), (&param_368), (&param_369), (&param_370), (&param_371), (&param_372), (&param_373));
let _e2138 = LD_N;
let _e2141 = LD_N;
let _e2144 = LD_N;
let _e2147 = LD_N;
param_374 = 1i;
param_375 = _e869;
param_376 = (_e1501 && (_e1498 == 1i));
let _e2151 = ldG[min(1i, (_e2138 - 1i))];
param_377 = _e2151;
let _e2153 = ldC[min(1i, (_e2141 - 1i))];
param_378 = _e2153;
let _e2155 = ldA[min(1i, (_e2144 - 1i))];
param_379 = _e2155;
let _e2157 = ldW[min(1i, (_e2147 - 1i))];
param_380 = _e2157;
ldCast_f((&param_374), (&param_375), (&param_376), (&param_377), (&param_378), (&param_379), (&param_380));
let _e2160 = LD_N;
let _e2163 = LD_N;
let _e2166 = LD_N;
let _e2169 = LD_N;
param_381 = 2i;
param_382 = _e869;
param_383 = (_e1501 && (_e1498 == 2i));
let _e2173 = ldG[min(2i, (_e2160 - 1i))];
param_384 = _e2173;
let _e2175 = ldC[min(2i, (_e2163 - 1i))];
param_385 = _e2175;
let _e2177 = ldA[min(2i, (_e2166 - 1i))];
param_386 = _e2177;
let _e2179 = ldW[min(2i, (_e2169 - 1i))];
param_387 = _e2179;
ldCast_f((&param_381), (&param_382), (&param_383), (&param_384), (&param_385), (&param_386), (&param_387));
let _e2182 = LD_N;
let _e2185 = LD_N;
let _e2188 = LD_N;
let _e2191 = LD_N;
param_388 = 3i;
param_389 = _e869;
param_390 = (_e1501 && (_e1498 == 3i));
let _e2195 = ldG[min(3i, (_e2182 - 1i))];
param_391 = _e2195;
let _e2197 = ldC[min(3i, (_e2185 - 1i))];
param_392 = _e2197;
let _e2199 = ldA[min(3i, (_e2188 - 1i))];
param_393 = _e2199;
let _e2201 = ldW[min(3i, (_e2191 - 1i))];
param_394 = _e2201;
ldCast_f((&param_388), (&param_389), (&param_390), (&param_391), (&param_392), (&param_393), (&param_394));
let _e2204 = LD_N;
let _e2207 = LD_N;
let _e2210 = LD_N;
let _e2213 = LD_N;
param_395 = 4i;
param_396 = _e869;
param_397 = (_e1501 && (_e1498 == 4i));
let _e2217 = ldG[min(4i, (_e2204 - 1i))];
param_398 = _e2217;
let _e2219 = ldC[min(4i, (_e2207 - 1i))];
param_399 = _e2219;
let _e2221 = ldA[min(4i, (_e2210 - 1i))];
param_400 = _e2221;
let _e2223 = ldW[min(4i, (_e2213 - 1i))];
param_401 = _e2223;
ldCast_f((&param_395), (&param_396), (&param_397), (&param_398), (&param_399), (&param_400), (&param_401));
let _e2224 = ldMany;
if (_e869 || _e2224) {
let _e2228 = LD_N;
let _e2231 = LD_N;
let _e2234 = LD_N;
let _e2237 = LD_N;
param_402 = 5i;
param_403 = _e869;
param_404 = (_e1501 && (_e1498 == 5i));
let _e2241 = ldG[min(5i, (_e2228 - 1i))];
param_405 = _e2241;
let _e2243 = ldC[min(5i, (_e2231 - 1i))];
param_406 = _e2243;
let _e2245 = ldA[min(5i, (_e2234 - 1i))];
param_407 = _e2245;
let _e2247 = ldW[min(5i, (_e2237 - 1i))];
param_408 = _e2247;
ldCast_f((&param_402), (&param_403), (&param_404), (&param_405), (&param_406), (&param_407), (&param_408));
}
let _e2248 = ldMany;
if _e2248 {
let _e2251 = LD_N;
let _e2254 = LD_N;
let _e2257 = LD_N;
let _e2260 = LD_N;
param_409 = 6i;
param_410 = _e869;
param_411 = (_e1501 && (_e1498 == 6i));
let _e2264 = ldG[min(6i, (_e2251 - 1i))];
param_412 = _e2264;
let _e2266 = ldC[min(6i, (_e2254 - 1i))];
param_413 = _e2266;
let _e2268 = ldA[min(6i, (_e2257 - 1i))];
param_414 = _e2268;
let _e2270 = ldW[min(6i, (_e2260 - 1i))];
param_415 = _e2270;
ldCast_f((&param_409), (&param_410), (&param_411), (&param_412), (&param_413), (&param_414), (&param_415));
let _e2273 = LD_N;
let _e2276 = LD_N;
let _e2279 = LD_N;
let _e2282 = LD_N;
param_416 = 7i;
param_417 = _e869;
param_418 = (_e1501 && (_e1498 == 7i));
let _e2286 = ldG[min(7i, (_e2273 - 1i))];
param_419 = _e2286;
let _e2288 = ldC[min(7i, (_e2276 - 1i))];
param_420 = _e2288;
let _e2290 = ldA[min(7i, (_e2279 - 1i))];
param_421 = _e2290;
let _e2292 = ldW[min(7i, (_e2282 - 1i))];
param_422 = _e2292;
ldCast_f((&param_416), (&param_417), (&param_418), (&param_419), (&param_420), (&param_421), (&param_422));
let _e2295 = LD_N;
let _e2298 = LD_N;
let _e2301 = LD_N;
let _e2304 = LD_N;
param_423 = 8i;
param_424 = _e869;
param_425 = (_e1501 && (_e1498 == 8i));
let _e2308 = ldG[min(8i, (_e2295 - 1i))];
param_426 = _e2308;
let _e2310 = ldC[min(8i, (_e2298 - 1i))];
param_427 = _e2310;
let _e2312 = ldA[min(8i, (_e2301 - 1i))];
param_428 = _e2312;
let _e2314 = ldW[min(8i, (_e2304 - 1i))];
param_429 = _e2314;
ldCast_f((&param_423), (&param_424), (&param_425), (&param_426), (&param_427), (&param_428), (&param_429));
let _e2317 = LD_N;
let _e2320 = LD_N;
let _e2323 = LD_N;
let _e2326 = LD_N;
param_430 = 9i;
param_431 = _e869;
param_432 = (_e1501 && (_e1498 == 9i));
let _e2330 = ldG[min(9i, (_e2317 - 1i))];
param_433 = _e2330;
let _e2332 = ldC[min(9i, (_e2320 - 1i))];
param_434 = _e2332;
let _e2334 = ldA[min(9i, (_e2323 - 1i))];
param_435 = _e2334;
let _e2336 = ldW[min(9i, (_e2326 - 1i))];
param_436 = _e2336;
ldCast_f((&param_430), (&param_431), (&param_432), (&param_433), (&param_434), (&param_435), (&param_436));
}
let _e2337 = ldSh;
if _e869 {
let _e2338 = ldAo;
phi_10009_ = (0.7f + (0.3f * _e2338));
} else {
let _e2341 = ldAo;
phi_10009_ = _e2341;
}
let _e2343 = phi_10009_;
let _e2344 = ldGa;
let _e2345 = ldBl;
let _e2347 = given.uEnergy;
let _e2350 = (_e2345 * (0.3f + (0.7f * _e2347)));
phi_10026_ = _e2337;
if _e2104 {
let _e2353 = gp_1[1u];
let _e2355 = ldL[1u];
let _e2357 = ldL[2u];
param_437 = 0f;
param_438 = 0.5f;
param_439 = abs(((_e2353 - ((_e2355 / _e2357) * 1.7f)) + 0.07f));
let _e2363 = ldOff_f((&param_437), (&param_438), (&param_439));
phi_10026_ = (0.25f + ((0.75f * _e2337) * (1f - (0.6f * _e2363))));
}
let _e2369 = phi_10026_;
let _e2371 = given.uTone;
let _e2373 = mix(vec3<f32>(1f, 0.72f, 0.46f), vec3<f32>(1f, 0.9f, 0.78f), vec3(_e2371));
let _e2377 = given.uLow;
let _e2381 = given.uLevel;
let _e2385 = ldP;
param_440 = _e2385;
param_441 = _e869;
let _e2386 = ldPool_f((&param_440), (&param_441));
let _e2387 = (((_e2373 * select(4f, 3.4f, _e869)) * ((0.8f + (0.35f * _e2377)) + (0.15f * _e2381))) * _e2386);
let _e2389 = given.uMid;
let _e2393 = given.uMic;
let _e2396 = (vec3<f32>(0.3f, 0.38f, 0.5f) * ((0.32f + (0.12f * _e2389)) + (0.1f * _e2393)));
let _e2397 = select(vec3<f32>(0.4f, 0.27f, 0.16f), vec3<f32>(0.1f, 0.1f, 0.1f), _e911);
let _e2398 = ldDim;
phi_10034_ = _e2397;
phi_10012_ = _e2387;
phi_10011_ = _e2396;
if _e2398 {
phi_10034_ = (_e2397 * (1f + _e1673));
phi_10012_ = (_e2387 * (1f + (0.25f * _e1673)));
phi_10011_ = (_e2396 * (1f + (0.6f * _e1673)));
}
let _e2408 = phi_10034_;
let _e2410 = phi_10012_;
let _e2412 = phi_10011_;
let _e2413 = (_e1673 > 0f);
phi_10014_ = _e2412;
phi_10013_ = _e2410;
if _e2413 {
phi_10014_ = (_e2412 * (1f + (0.9f * _e1673)));
phi_10013_ = (_e2410 * (1f - (0.22f * _e1673)));
}
let _e2421 = phi_10014_;
let _e2423 = phi_10013_;
let _e2426 = given.uOwn[5i];
let _e2427 = (_e2426 > 0f);
phi_10037_ = _e2350;
phi_10029_ = _e2421;
phi_10020_ = _e2423;
if _e2427 {
phi_10037_ = (_e2350 * (1f + (2.2f * _e2426)));
phi_10029_ = (_e2421 * (1f - (0.62f * _e2426)));
phi_10020_ = (_e2423 * (1f - (0.9f * _e2426)));
}
let _e2438 = phi_10037_;
let _e2440 = phi_10029_;
let _e2442 = phi_10020_;
let _e2445 = given.uOwn[4i];
if (_e2445 != 0f) {
let _e2447 = gn;
if _e1509 {
let _e2448 = tilt_1;
phi_10018_ = vec3<f32>(_e2448.x, _e2448.y, 0f);
} else {
let _e2453 = tilt_1[0u];
let _e2455 = tilt_1[1u];
phi_10018_ = vec3<f32>(_e2453, 0f, _e2455);
}
let _e2458 = phi_10018_;
gn = normalize((_e2447 + _e2458));
}
let _e2461 = n;
let _e2462 = ldL;
let _e2463 = dot(_e2461, _e2462);
let _e2467 = (1f - clamp(-(dot(_e2461, _e1001)), 0f, 1f));
let _e2468 = gn;
let _e2472 = (1f - clamp(-(dot(_e2468, _e1001)), 0f, 1f));
let _e2473 = ldL;
let _e2479 = gn[1u];
let _e2485 = gn[1u];
let _e2495 = n[1u];
let _e2499 = n[1u];
if _e869 {
let _e2508 = gp_1[0u];
let _e2511 = given.uLoop;
phi_10039_ = abs(((_e2508 + 2.6f) - (5.2f * _e2511)));
} else {
let _e2517 = ldC[4i];
phi_10039_ = length((_e1224.xz - _e2517.xz));
}
let _e2522 = phi_10039_;
let _e2526 = given.uHits;
let _e2529 = ((_e2522 - 0.12f) - (select(1.3f, 2.6f, _e869) * (1f - _e2526)));
if _e869 {
let _e2532 = given.uKind[4i];
let _e2534 = gp_1[1u];
let _e2537 = gp_1[1u];
phi_10079_ = (_e2532 * mix((0.5f * exp(((-6f * (_e2534 + 0.4f)) * (_e2537 + 0.4f)))), 1f, _e1065));
} else {
phi_10079_ = (_e2344 * _e2373);
}
let _e2546 = phi_10079_;
let _e2550 = (-(_e2529) * _e2529);
let _e2556 = (_e1668 + ((((_e2546 * _e2526) * _e2526) * exp((_e2550 * select(160f, 9f, _e869)))) * 1.8f));
phi_10117_ = _e2556;
phi_10116_ = _e2344;
if _e2413 {
let _e2562 = given.uKind[4i];
phi_10117_ = (_e2556 * (1f - (0.8f * _e1673)));
phi_10116_ = (_e2344 * mix(vec3<f32>(1f, 1f, 1f), ((_e2562 * _e2562) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(((_e1673 * _e2526) * exp((_e2550 * select(60f, 9f, _e869)))))));
}
let _e2574 = phi_10117_;
let _e2576 = phi_10116_;
let _e2582 = (0.04f + (((0.5f * _e2472) * _e2472) * _e2472));
let _e2587 = (((_e2576 * (((((_e2442 * clamp(dot(_e2468, _e2473), 0f, 1f)) * _e2369) + ((_e2440 * (0.6f + (0.4f * _e2479))) * _e2343)) + (_e2408 * (0.5f - (0.5f * _e2485)))) + _e2438)) + (vec3<f32>(0.5f, 0.56f, 0.64f) * ((select(0.25f, 0.05f, _e1509) * _e2582) * _e2343))) + _e2574);
let _e2588 = ldDim;
phi_10204_ = _e2587;
if (_e2588 && !(_e1509)) {
phi_8331_ = _e2103;
if _e2103 {
let _e2592 = hh[0u];
phi_8331_ = (_e2592 < 900f);
}
let _e2595 = phi_8331_;
phi_10129_ = vec3<f32>(0.02f, 0.022f, 0.026f);
if _e2595 {
let _e2597 = ldA[_e1386];
let _e2598 = ldRo;
let _e2600 = hh[0u];
let _e2604 = ldC[_e1386];
let _e2605 = ((_e2598 + (_e1227 * _e2600)) - _e2604);
let _e2606 = dot(_e2605, _e2597);
let _e2608 = (_e2605 - (_e2597 * _e2606));
let _e2610 = (length(_e2608) + 0.0001f);
let _e2616 = ldW[_e1386][0u];
let _e2620 = normalize((((_e2608 / vec3(_e2610)) * 0.8f) + (_e2597 * (_e2606 - _e2616))));
let _e2622 = ldK[_e1386];
if (_e2622 == 4i) {
phi_10118_ = _e2526;
} else {
let _e2625 = ldV[_e2622];
phi_10118_ = _e2625;
}
let _e2627 = phi_10118_;
let _e2630 = ldQ[_e1386][0u];
let _e2634 = ldQ[_e1386][1u];
let _e2641 = (0.55f + (0.45f * smoothstep(-0.3f, 0.3f, sin((((_e2610 / _e2630) + (_e2606 / _e2634)) * 26f)))));
let _e2644 = given.uKind[_e2622];
let _e2648 = ((_e2644 * _e2644) * (0.68f + (0.38f * _e2627)));
let _e2652 = ldL;
let _e2671 = ldRo;
let _e2672 = hh[0u];
phi_10129_ = ((((_e2648 * mix(_e2641, 1f, max(_e1976, 0f))) * ((_e2442 * clamp(dot(_e2620, _e2652), 0f, 1f)) + (_e2440 * 1.6f))) + ((((_e2648 * _e2641) * max(_e2426, 0f)) * (0.5f + (1.2f * _e2627))) * (0.15f + (0.85f * abs(dot(_e2620, _e1227)))))) * exp((-0.7f * (_e2671 + (_e1227 * _e2672)).y)));
}
let _e2680 = phi_10129_;
phi_10204_ = (_e2587 + (((vec3<f32>(0.5f, 0.56f, 0.64f) * ((0.2f * _e2582) * _e2343)) - (_e2680 * (0.2f + (((0.8f * _e2472) * _e2472) * _e2472)))) * _e1673));
}
let _e2693 = phi_10204_;
let _e2694 = ldL;
let _e2696 = normalize((_e2694 - _e1001));
let _e2697 = dot(_e1722, _e2696);
let _e2700 = max((1f - (_e2697 * _e2697)), 0f);
let _e2701 = n;
let _e2703 = clamp(dot(_e2701, _e2696), 0f, 1f);
let _e2704 = (_e2703 * _e2703);
let _e2705 = (_e2704 * _e2704);
let _e2706 = (_e2705 * _e2705);
let _e2707 = (_e2700 * _e2700);
let _e2708 = (_e2707 * _e2707);
let _e2709 = (_e2708 * _e2708);
let _e2710 = (_e2709 * _e2709);
let _e2711 = (_e2710 * _e2710);
let _e2713 = (_e2706 * _e2706);
let _e2714 = (_e2713 * _e2713);
let _e2715 = (_e2714 * _e2714);
let _e2716 = (_e2715 * _e2715);
let _e2717 = (_e2102 * ((((_e2442 * clamp(_e2463, 0f, 1f)) * _e2369) + (((_e2440 * (0.6f + (0.4f * _e2495))) + (_e2408 * (0.5f - (0.5f * _e2499)))) * _e1796)) + _e2438));
let _e2725 = given.uHigh;
let _e2748 = ((_e2717 + (((_e2442 * clamp((_e2463 * 4f), 0f, 1f)) * _e2369) * (((0.025f * (_e2711 * _e2711)) * _e2706) + ((0.3f + (0.45f * _e2725)) * _e2716)))) + ((mix(vec3<f32>(0.3f, 0.2f, 0.12f), vec3<f32>(0.62f, 0.72f, 0.85f), vec3(smoothstep(-0.1f, 0.5f, reflect(_e1001, _e2701).y))) * ((0.5f * (0.04f + (((0.5f * _e2467) * _e2467) * _e2467))) * _e1796)) + (_e2065 * (0.35f + (0.65f * _e2369)))));
phi_10180_ = _e2748;
if _e2008 {
phi_10180_ = mix(_e2748, (_e2717 + (_e2065 * 0.5f)), vec3((0.75f * _e1976)));
}
let _e2755 = phi_10180_;
phi_10198_ = _e2755;
if _e2427 {
let _e2756 = n;
let _e2759 = clamp(-(dot(_e2756, _e1001)), 0f, 1f);
phi_10198_ = mix(_e2755, (((_e2755 * 0.5f) + ((((_e2102 * 0.75f) + (_e1866 * 0.55f)) * ((0.2f + (0.7f * _e1705)) + (1.4f * _e1709))) * (0.3f + ((0.8f * _e2759) * _e2759)))) + _e2065), vec3(_e2426));
}
let _e2778 = phi_10198_;
phi_10208_ = _e2778;
if (_e2426 < 0f) {
let _e2780 = n;
let _e2781 = reflect(_e1001, _e2780);
rr_1 = _e2781;
let _e2783 = rr_1[1u];
let _e2785 = ldL;
let _e2796 = rr_1[1u];
let _e2814 = mix(_e2102, _e1866, vec3<f32>(0.6f, 0.6f, 0.6f));
phi_10208_ = mix(_e2778, (((((((_e2814 * 1.7f) + vec3((0.1f * dot(_e2814, vec3<f32>(0.6f, 0.6f, 0.6f))))) * ((mix((_e2576 * ((_e2442 * 0.2f) + (_e2440 * 0.6f))), ((_e2440 * 0.5f) + ((_e2373 * 0.9f) * exp((-14f * abs((_e2796 - 0.16f)))))), vec3(smoothstep(-0.12f, 0.1f, _e2783))) + (((_e2373 * smoothstep(0.25f, 0.7f, dot(_e2781, normalize((_e2785 + vec3<f32>(0f, 0.25f, 0f)))))) * (0.8f + (1.8f * _e2369))) * (1f + (0.4f * min(_e1673, 0f))))) + vec3<f32>(0.06f, 0.06f, 0.06f))) * (0.3f + (0.7f * _e1796))) + (_e2065 * 0.5f)) + (((_e2442 * _e2369) * 0.6f) * _e2716)) + ((_e1866 * _e1705) * 0.1f)), vec3(-(_e2426)));
}
let _e2838 = phi_10208_;
let _e2839 = !(_e869);
phi_8778_ = _e2839;
if _e2839 {
phi_8778_ = (_e931 < 0f);
}
let _e2842 = phi_8778_;
phi_10205_ = _e2693;
if _e2842 {
let _e2845 = given.uKind[1i];
let _e2859 = rd[1u];
let _e2863 = rd[1u];
param_442 = 0f;
param_443 = 0.13f;
param_444 = -(_e2863);
let _e2865 = ldOff_f((&param_442), (&param_443), (&param_444));
phi_10205_ = mix(_e2693, ((((((_e2845 * _e2845) * 0.85f) + (_e2373 * 0.16f)) * (1f - (0.75f * max(_e2426, 0f)))) * (1f + (0.5f * min(_e1673, 0f)))) * mix(1f, 0.3f, smoothstep(0f, 0.4f, _e2859))), vec3((_e2865 * smoothstep(0f, 0.35f, -(_e931)))));
}
let _e2872 = phi_10205_;
let _e2874 = ldP[0u];
let _e2877 = ldP[1u];
let _e2882 = given.uCue;
let _e2885 = ((((_e2874 * 0.8f) + (_e2877 * 0.3f)) + 2.6f) - (5.2f * (1f - _e2882)));
let _e2886 = vec3(_e1478);
if _e2413 {
phi_10215_ = (0.9f - (0.55f * _e1673));
} else {
phi_10215_ = 0.9f;
}
let _e2899 = phi_10215_;
param_445 = (mix(_e2872, _e2838, _e2886) + ((((mix(_e2576, _e2102, _e2886) * _e2373) * _e2882) * exp(((-(_e2885) * _e2885) * 1.6f))) * _e2899));
let _e2902 = screenOf_f((&param_445));
return _e2902;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_446: f32;
var phi_10270_: f32;
let _e598 = given.uStand[0u];
param_446 = _e598;
let _e599 = rot_f((&param_446));
let _e600 = (*p_6);
(*p_6) = (_e599 * _e600);
let _e604 = given.uBend[0u];
if (_e604 > 1.5f) {
let _e606 = (6.2831855f / _e604);
let _e607 = (*p_6);
let _e608 = length(_e607);
if (_e608 > 0.00001f) {
let _e611 = (*p_6)[1u];
let _e613 = (*p_6)[0u];
phi_10270_ = atan2(_e611, _e613);
} else {
phi_10270_ = 0f;
}
let _e616 = phi_10270_;
let _e623 = abs(((_e616 - (floor((_e616 / _e606)) * _e606)) - (3.1415927f / _e604)));
(*p_6) = (vec2<f32>(cos(_e623), sin(_e623)) * _e608);
}
let _e630 = given.uBend[1u];
let _e632 = (*p_6);
let _e633 = (*p_6);
let _e638 = (*p_6);
(*p_6) = (_e638 * max(0.2f, (1f + ((0.55f * _e630) * dot(_e632, _e633)))));
let _e642 = given.uBend[2u];
let _e645 = (*p_6)[1u];
let _e648 = given.uTime;
let _e652 = (*p_6)[1u];
let _e660 = (*p_6)[0u];
let _e665 = (*p_6)[0u];
let _e674 = (*p_6);
(*p_6) = (_e674 + (vec2<f32>((sin(((_e645 * 9f) + (_e648 * 0.53f))) + (0.6f * sin(((_e652 * 21f) - (_e648 * 0.71f))))), (sin(((_e660 * 8f) - (_e648 * 0.47f))) + (0.6f * sin(((_e665 * 19f) + (_e648 * 0.67f)))))) * (0.02f * _e642)));
let _e676 = (*p_6);
let _e679 = given.uStand[3u];
let _e683 = given.uStand;
return ((_e676 / vec2(_e679)) + _e683.yz);
}
fn main_1() {
var param_447: vec2<f32>;
var param_448: vec2<f32>;
var param_449: vec3<f32>;
var param_450: vec2<f32>;
var param_451: vec3<f32>;
var param_452: f32;
var param_453: vec3<f32>;
var param_454: vec2<f32>;
var phi_237_: bool;
var phi_247_: bool;
var phi_9461_: vec2<f32>;
var phi_9462_: vec3<f32>;
let _e604 = given.uOwn[3i];
ldDim = (_e604 < 0f);
let _e608 = given.uOwn[2i];
ldMany = (_e608 > 0f);
let _e612 = given.uOwn[0i];
let _e613 = (_e612 != 0f);
phi_237_ = _e613;
if !(_e613) {
phi_237_ = (_e608 != 0f);
}
let _e617 = phi_237_;
ldSized = _e617;
let _e618 = ldSized;
phi_247_ = _e618;
if !(_e618) {
let _e622 = given.uOwn[1i];
phi_247_ = (_e622 != 0f);
}
let _e625 = phi_247_;
ldOther = _e625;
ldMn = max(_e608, 0f);
ldOne = max(-(_e608), 0f);
let _e629 = ldMany;
LD_N = select(6i, 10i, _e629);
ldSc = vec2<f32>(1f, 1f);
ldMs = 1f;
LD_F = array<vec4<f32>, 60>(vec4<f32>(0.5f, 0.75f, 0.06f, 0.055f), vec4<f32>(0.72f, 0.12f, 0.022f, 0.02f), vec4<f32>(1.1f, 0.08f, 0.03f, 0.03f), vec4<f32>(0.02f, 0.4f, 0.02f, 0.17f), vec4<f32>(0.55f, 1.08f, 0.085f, 0.04f), vec4<f32>(1.15f, 0.075f, 0.1f, 0f), vec4<f32>(0.56f, 0.43f, 0.45f, 0.43f), vec4<f32>(0.9f, 0.12f, 0.028f, 0.028f), vec4<f32>(0.9f, 0.12f, 0.028f, 0.028f), vec4<f32>(0.02f, 0.5f, 0.02f, 0.36f), vec4<f32>(0.8f, 1.16f, 0.1f, 0.045f), vec4<f32>(1.22f, 0.085f, 0.13f, 0f), vec4<f32>(0.34f, 0.52f, 0.055f, 0.05f), vec4<f32>(0.51f, 0.37f, 0.05f, 0.045f), vec4<f32>(0.665f, 0.24f, 0.045f, 0.04f), vec4<f32>(0.02f, 0.3f, 0.025f, 0.14f), vec4<f32>(0.3f, 0.95f, 0.12f, 0.035f), vec4<f32>(0.98f, 0.06f, 0.06f, 0f), vec4<f32>(0.7f, 0.275f, 0.03f, 0.028f), vec4<f32>(1f, 0.095f, 0.03f, 0.03f), vec4<f32>(0.89f, 0.12f, 0.035f, 0.035f), vec4<f32>(0.02f, 0.68f, 0.015f, 0.23f), vec4<f32>(0.86f, 1.34f, 0.05f, 0.035f), vec4<f32>(1.4f, 0.07f, 0.12f, 0f), vec4<f32>(0.27f, 0.25f, 0.06f, 0.055f), vec4<f32>(0.32f, 0.1f, 0.03f, 0.03f), vec4<f32>(0.32f, 0.1f, 0.03f, 0.03f), vec4<f32>(0.02f, 0.2f, 0.015f, 0.15f), vec4<f32>(0.3f, 0.56f, 0.06f, 0.03f), vec4<f32>(0.58f, 0.05f, 0.06f, 0f), vec4<f32>(0f, 0.2f, 0.32f, 0.01f), vec4<f32>(0.29f, 0.56f, 0.06f, 0.05f), vec4<f32>(0.41f, 0.3f, 0.06f, 0.03f), vec4<f32>(0f, 0.1f, 0.05f, 0.05f), vec4<f32>(0.42f, 0.56f, 0.1f, 0.07f), vec4<f32>(0.6f, 0.07f, 0.01f, 0f), vec4<f32>(0f, 0.16f, 0.32f, 0.01f), vec4<f32>(0.26f, 0.36f, 0.035f, 0.03f), vec4<f32>(0.43f, 0.29f, 0.3f, 0.29f), vec4<f32>(0f, 0.1f, 0.05f, 0.05f), vec4<f32>(0.6f, 0.72f, 0.08f, 0.06f), vec4<f32>(0.76f, 0.07f, 0.01f, 0f), vec4<f32>(0f, 0.14f, 0.4f, 0.01f), vec4<f32>(0.28f, 0.42f, 0.07f, 0.05f), vec4<f32>(0.42f, 0.25f, 0.11f, 0.04f), vec4<f32>(0f, 0.1f, 0.05f, 0.05f), vec4<f32>(0.48f, 0.58f, 0.1f, 0.06f), vec4<f32>(0.6f, 0.07f, 0.01f, 0f), vec4<f32>(0f, 0.11f, 0.32f, 0.01f), vec4<f32>(0.25f, 0.3f, 0.03f, 0.025f), vec4<f32>(0.29f, 0.26f, 0.03f, 0.03f), vec4<f32>(0.3f, 0.72f, 0.24f, 0.05f), vec4<f32>(0.6f, 0.72f, 0.05f, 0.05f), vec4<f32>(0.79f, 0.065f, 0.01f, 0f), vec4<f32>(0f, 0.1f, 0.3f, 0.01f), vec4<f32>(0.23f, 0.21f, 0.045f, 0.04f), vec4<f32>(0.32f, 0.11f, 0.11f, 0.11f), vec4<f32>(0f, 0.1f, 0.05f, 0.05f), vec4<f32>(0.38f, 0.42f, 0.06f, 0.05f), vec4<f32>(0.45f, 0.045f, 0.01f, 0f));
LD_O = vec3<f32>(8f, 9f, 0f);
LD_INK = vec3<f32>(0.04f, 0.035f, 0.036f);
let _e631 = LD_O;
let _e632 = LD_O;
let _e633 = LD_O;
let _e634 = LD_O;
let _e635 = LD_O;
let _e636 = LD_O;
LD_P = array<vec3<f32>, 50>(vec3<f32>(0.12f, 0.34f, 0f), vec3<f32>(0.375f, 0.51f, 3f), vec3<f32>(0.54f, 0.675f, 0f), _e631, vec3<f32>(7f, 21f, 1f), vec3<f32>(0.2f, 0.3f, 2f), vec3<f32>(0.36f, 0.6f, 0f), vec3<f32>(0.63f, 0.71f, 3f), vec3<f32>(0.74f, 0.86f, 0f), vec3<f32>(8f, 0f, 0f), vec3<f32>(0.27f, 0.41f, 4f), vec3<f32>(0.43f, 0.58f, 1f), vec3<f32>(0.6f, 0.77f, 2f), _e632, vec3<f32>(9f, 0f, 0f), vec3<f32>(0.2f, 0.56f, 3f), vec3<f32>(0.6f, 0.82f, 0f), vec3<f32>(0.96f, 1.05f, 0f), vec3<f32>(0.665f, 0.735f, 2f), vec3<f32>(2f, 16f, 0f), vec3<f32>(0.06f, 0.2f, 0f), vec3<f32>(0.225f, 0.365f, 3f), _e633, _e633, vec3<f32>(7f, 0f, 0f), vec3<f32>(-1f, 0.285f, 0f), vec3<f32>(0.31f, 0.39f, 3f), vec3<f32>(0.415f, 0.51f, 0f), _e634, vec3<f32>(9f, 28f, 1f), vec3<f32>(0.31f, 0.4f, 0f), vec3<f32>(0.43f, 0.5f, 3f), vec3<f32>(0.53f, 0.66f, 0f), vec3<f32>(0.69f, 9f, 0f), vec3<f32>(6f, 0f, 0f), vec3<f32>(0.2f, 0.37f, 4f), vec3<f32>(0.39f, 0.44f, 1f), vec3<f32>(0.46f, 0.55f, 2f), vec3<f32>(0.6f, 9f, 0f), vec3<f32>(9f, 0f, 0f), vec3<f32>(0.2f, 0.315f, 2f), vec3<f32>(0.345f, 0.66f, 3f), vec3<f32>(0.73f, 9f, 0f), _e635, vec3<f32>(2f, 16f, 0f), vec3<f32>(0.18f, 0.3f, 0f), vec3<f32>(0.325f, 0.37f, 3f), vec3<f32>(0.4f, 9f, 0f), _e636, vec3<f32>(6f, 0f, 0f));
let _e639 = gl_FragCoord_1[0u];
let _e642 = given.uRes[1u];
let _e644 = gl_FragCoord_1[1u];
let _e646 = gl_FragCoord_1;
let _e651 = vec4<f32>(_e639, (_e642 - _e644), _e646.z, _e646.w).xy;
let _e653 = given.uRes;
let _e657 = ((_e651 - (_e653 * 0.5f)) / vec2(_e642));
let _e659 = given.uSize;
let _e662 = (_e657 / vec2((0.5f + _e659)));
let _e664 = given.uWorld;
let _e665 = (_e664 > 0.5f);
phi_9461_ = _e662;
if _e665 {
param_447 = _e662;
let _e666 = worldStand_f((&param_447));
phi_9461_ = _e666;
}
let _e668 = phi_9461_;
param_448 = _e668;
let _e669 = render_f((&param_448));
let _e670 = max(_e669, vec3<f32>(0f, 0f, 0f));
phi_9462_ = _e670;
if _e665 {
param_449 = _e670;
param_450 = _e657;
let _e671 = worldColour_f((&param_449), (&param_450));
phi_9462_ = _e671;
}
let _e673 = phi_9462_;
param_451 = _e673;
let _e675 = given.uHue;
param_452 = _e675;
let _e676 = hueShift_f((&param_451), (&param_452));
param_453 = _e676;
let _e677 = grade_f((&param_453));
let _e679 = given.uTime;
param_454 = (_e651 + vec2((fract(_e679) * 91.7f)));
let _e684 = hash21_f((&param_454));
let _e689 = clamp((_e677 + vec3(((_e684 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e689.x, _e689.y, _e689.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
