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
var<private> tcEve: f32;
var<private> tcNight: f32;
var<private> tcPx: f32;
var<private> tcShade: vec2<f32>;
var<private> tcSh: vec3<f32>;
var<private> tcGlow: f32;
var<private> tcUmb: vec3<f32>;
var<private> tcSize: f32;
var<private> tcTo: vec2<f32>;
var<private> tcHitAt: vec2<f32>;
var<private> tcPull: f32;
var<private> tcHop: f32;
var<private> tcClear: f32;
var<private> tcFog: f32;
var<private> tcMist: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e617 = (*p);
(*p) = fract((_e617 * vec2<f32>(105.354f, 406.228f)));
let _e620 = (*p);
let _e621 = (*p);
let _e624 = (*p);
(*p) = (_e624 + vec2(dot(_e620, (_e621 + vec2<f32>(47.04f, 47.04f)))));
let _e628 = (*p)[0u];
let _e630 = (*p)[1u];
return fract((_e628 * _e630));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e617 = (*c);
let _e625 = (*c)[2u];
let _e629 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e617.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e629)) * _e625);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e619 = (*c_1);
let _e624 = (*c_1);
let _e630 = (*c_1)[2u];
let _e632 = (*c_1)[1u];
let _e635 = mix(vec4<f32>(_e619.z, _e619.y, -1f, 0.6666667f), vec4<f32>(_e624.y, _e624.z, 0f, -0.33333334f), vec4(step(_e630, _e632)));
q = _e635;
let _e638 = (*c_1)[0u];
let _e643 = (*c_1)[0u];
let _e648 = q[0u];
let _e649 = (*c_1)[0u];
r = mix(vec4<f32>(_e635.x, _e635.y, _e635.w, _e638), vec4<f32>(_e643, _e635.y, _e635.z, _e635.x), vec4(step(_e648, _e649)));
let _e654 = r[0u];
let _e656 = r[3u];
let _e658 = r[1u];
let _e660 = (_e654 - min(_e656, _e658));
let _e662 = r[2u];
let _e663 = r[3u];
let _e664 = r[1u];
let _e671 = r[0u];
let _e674 = r[0u];
return vec3<f32>(abs((_e662 + ((_e663 - _e664) / ((6f * _e660) + 0.000001f)))), (_e660 / (_e671 + 0.000001f)), _e674);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7192_: bool;
let _e621 = given.uCalm;
let _e622 = (_e621 <= 0f);
phi_7192_ = _e622;
if _e622 {
let _e624 = given.uPull;
phi_7192_ = (_e624 <= 0f);
}
let _e627 = phi_7192_;
if _e627 {
let _e628 = (*c_2);
return _e628;
}
let _e629 = (*c_2);
param = _e629;
let _e630 = gradeToHsv_f((&param));
h = _e630;
let _e632 = given.uArcMid;
let _e634 = given.uArcWide;
let _e636 = h[0u];
let _e644 = h[1u];
let _e647 = h[2u];
param_1 = vec3<f32>(fract((_e632 + (_e634 * sin((6.2831855f * (_e636 - 0.32f)))))), (_e644 * 0.9f), _e647);
let _e649 = gradeToRgb_f((&param_1));
let _e650 = (*c_2);
let _e652 = given.uPull;
(*c_2) = mix(_e650, _e649, vec3(_e652));
let _e655 = (*c_2);
let _e657 = (*c_2);
(*c_2) = mix(_e657, vec3(dot(_e655, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e621));
let _e661 = min(_e621, 0.5f);
let _e662 = (*c_2);
return ((_e662 * (1f - (0.2f * _e661))) + vec3((0.024f * _e661)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e618 = (*turn);
let _e619 = (_e618 * 6.2831855f);
let _e620 = cos(_e619);
let _e621 = (*c_3);
let _e623 = (*c_3);
let _e628 = (*c_3);
return (((_e621 * _e620) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e623) * sin(_e619))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e628)) * (1f - _e620)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e617 = (*c_4);
return dot(_e617, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7516_: f32;
var phi_7517_: vec3<f32>;
var phi_7518_: f32;
let _e621 = (*c_5);
let _e625 = given.uTouch[0u];
(*c_5) = (min(_e621, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e625)));
let _e629 = (*c_5);
let _e632 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e629, vec3((1f + (select(1.1f, 0.7f, (_e632 < 0f)) * _e632)))), vec3<f32>(0f, 0f, 0f));
let _e640 = (*c_5);
param_2 = _e640;
let _e641 = worldLight_f((&param_2));
let _e644 = given.uTouch[3u];
phi_7516_ = _e641;
if (_e644 > 0f) {
let _e646 = (*c_5);
(*c_5) = max((_e646 + vec3((_e644 * (1f - (2f * min(_e641, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e654 = (*c_5);
param_3 = _e654;
let _e655 = worldLight_f((&param_3));
phi_7516_ = _e655;
}
let _e657 = phi_7516_;
let _e659 = given.uToned;
if (_e659 > 0f) {
let _e661 = clamp(_e657, 0f, 1f);
if (_e661 < 0.5f) {
let _e665 = given.uTones[0i];
let _e668 = given.uTones[1i];
phi_7517_ = mix(_e665, _e668, vec3(smoothstep(0f, 0.5f, _e661)));
} else {
let _e674 = given.uTones[1i];
let _e677 = given.uTones[2i];
phi_7517_ = mix(_e674, _e677, vec3(smoothstep(0.5f, 1f, _e661)));
}
let _e682 = phi_7517_;
let _e683 = (*c_5);
(*c_5) = mix(_e683, _e682, vec3(_e659));
}
let _e686 = (*c_5);
param_4 = _e686;
let _e687 = worldLight_f((&param_4));
let _e689 = (*c_5);
let _e692 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e687), _e689, vec3((1f + (select(1.2f, 1f, (_e692 < 0f)) * _e692)))), vec3<f32>(0f, 0f, 0f));
let _e702 = given.uMist[3u];
if (_e702 > 0f) {
let _e705 = (*p_1)[1u];
let _e707 = clamp((0.5f + _e705), 0f, 1f);
let _e709 = given.uMistFrom;
if (_e709 < 0f) {
phi_7518_ = mix(1f, (1f - _e707), -(_e709));
} else {
phi_7518_ = mix(1f, _e707, _e709);
}
let _e716 = phi_7518_;
let _e717 = (*c_5);
let _e719 = given.uMist;
(*c_5) = mix(_e717, _e719.xyz, vec3(clamp((_e702 * mix(1f, (1.4f * _e716), abs(_e709))), 0f, 1f)));
}
let _e728 = (*c_5);
let _e730 = given.uEdge;
let _e731 = (*p_1);
return (_e728 * (1f - (_e730 * smoothstep(0.3f, 1.05f, length((_e731 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e617 = (*n);
return fract((sin((_e617 * 127.1f)) * 43758.547f));
}
fn tcTree_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
var param_5: f32;
var dir: vec2<f32>;
var param_6: vec2<f32>;
var phi_7484_: f32;
var phi_7483_: i32;
var phi_7488_: f32;
var phi_7487_: f32;
var local: f32;
let _e623 = given.uRes[0u];
let _e624 = tcPx;
let _e627 = clamp(((_e623 * _e624) * 0.62f), 0.45f, 1f);
let _e628 = (*p_2);
let _e630 = tcPx;
q_1 = ((_e628 - vec2<f32>(((0.5f * _e623) * _e630), -0.5f)) / vec2(_e627));
let _e637 = q_1[0u];
if (_e637 < -0.5f) {
return 1f;
}
let _e640 = q_1[1u];
let _e645 = q_1[0u];
q_1[0u] = (_e645 + ((0.008f * sin((_e640 * 11f))) - 0.022f));
let _e647 = q_1[0u];
let _e649 = q_1[1u];
let _e654 = q_1[0u];
phi_7484_ = max((-(_e647) - mix(0.095f, 0.05f, clamp((_e649 * 1.4f), 0f, 1f))), (_e654 - 0.1f));
phi_7483_ = 0i;
loop {
let _e658 = phi_7484_;
let _e660 = phi_7483_;
local = _e658;
if (_e660 < 8i) {
let _e662 = f32(_e660);
param_5 = (_e662 + 4f);
let _e664 = hash11_f((&param_5));
let _e672 = normalize(vec2<f32>(-1f, (0.15f + (0.8f * _e664))));
dir = _e672;
let _e673 = q_1;
let _e677 = (_e673 - vec2<f32>(-0.035f, (0.33f + (0.085f * _e662))));
let _e678 = dot(_e677, _e672);
let _e679 = (_e678 / ((0.42f - (0.022f * _e662)) - (0.12f * _e664)));
let _e681 = dir[1u];
let _e684 = dir[0u];
let _e694 = (_e662 * 2f);
let _e698 = ((dot(_e677, vec2<f32>(-(_e681), _e684)) + (((0.35f * _e678) * (_e679 - 1f)) * (_e664 - 0.2f))) + (0.01f * sin(((_e678 * 23f) + _e694))));
if ((_e679 < 0f) || (_e679 > 1f)) {
phi_7487_ = _e658;
continue;
}
let _e702 = abs(_e698);
let _e705 = min(_e658, (_e702 - mix(0.012f, 0.002f, _e679)));
let _e706 = step(0f, _e698);
let _e711 = ((_e678 - (_e702 * 0.8f)) - ((3f * _e702) * _e702));
let _e714 = ((_e711 * 24f) + (0.5f * _e706));
param_6 = vec2<f32>(floor(_e714), (_e694 + _e706));
let _e718 = hash21_f((&param_6));
let _e722 = ((0.03f + (0.1f * _e718)) * (1.15f - _e679));
phi_7488_ = _e705;
if (_e711 > 0.03f) {
let _e726 = (_e718 - 0.5f);
phi_7488_ = min(_e705, max(((abs((((fract(_e714) - 0.5f) - (0.3f * _e726)) - ((8f * _e702) * _e726))) * 0.03f) - (0.0017f * (1f - (_e702 / max(_e722, 0.001f))))), (_e702 - _e722)));
}
let _e743 = phi_7488_;
phi_7487_ = _e743;
continue;
} else {
break;
}
continuing {
let _e745 = phi_7487_;
phi_7484_ = _e745;
phi_7483_ = (_e660 + 1i);
}
}
let _e748 = local;
return (_e748 * _e627);
}
fn tcSeg_f(p_3: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e619 = (*a);
let _e620 = (*b);
(*b) = (_e620 - _e619);
let _e622 = (*a);
let _e623 = (*p_3);
(*p_3) = (_e623 - _e622);
let _e625 = (*p_3);
let _e626 = (*b);
let _e627 = (*p_3);
let _e628 = (*b);
let _e630 = (*b);
let _e631 = (*b);
return length((_e625 - (_e626 * clamp((dot(_e627, _e628) / max(dot(_e630, _e631), 0.00000001f)), 0f, 1f))));
}
fn tcDim_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e617 = (*c_6);
let _e618 = tcNight;
return (_e617 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.26f, 0.4f), vec3(_e618)));
}
fn tcIn_f(d: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e618 = (*e);
let _e620 = (*e);
let _e621 = (*d);
return (1f - smoothstep(-(_e618), _e620, _e621));
}
fn tcShadow_f(col: ptr<function, vec3<f32>>, q_2: ptr<function, vec2<f32>>, len: ptr<function, f32>, wide: ptr<function, f32>, e_1: ptr<function, f32>, show: ptr<function, f32>) {
var param_7: f32;
var param_8: f32;
let _e624 = (*q_2);
let _e625 = tcShade;
let _e627 = (*len);
let _e628 = tcShade;
let _e629 = tcShade;
let _e633 = clamp((dot(_e624, _e625) / (_e627 * dot(_e628, _e629))), 0f, 1f);
let _e634 = tcSh;
let _e635 = (*show);
let _e636 = (*q_2);
let _e637 = (*len);
let _e639 = tcShade;
let _e643 = (*wide);
let _e648 = (*e_1);
param_7 = (length((_e636 - (_e639 * (_e637 * _e633)))) - (_e643 * (1f - (0.4f * _e633))));
param_8 = (_e648 + (0.12f * _e633));
let _e651 = tcIn_f((&param_7), (&param_8));
let _e658 = (*col);
(*col) = (_e658 * mix(vec3<f32>(1f, 1f, 1f), _e634, vec3(((_e635 * _e651) * (1f - (0.35f * _e633))))));
return;
}
fn tcOne_f(col_1: ptr<function, vec3<f32>>, q_3: ptr<function, vec2<f32>>, H: ptr<function, f32>, hop: ptr<function, f32>, bend: ptr<function, f32>, gait: ptr<function, f32>, sit: ptr<function, f32>, coat: ptr<function, vec3<f32>>, cap: ptr<function, vec3<f32>>, show_1: ptr<function, f32>) {
var param_9: vec3<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: vec3<f32>;
var param_26: f32;
var param_27: f32;
var u: vec2<f32>;
var param_28: vec3<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: f32;
var phi_705_: bool;
let _e652 = tcPx;
let _e654 = (*H);
let _e655 = ((0.75f * _e652) / _e654);
let _e656 = (*H);
let _e657 = (*q_3);
(*q_3) = (_e657 / vec2(_e656));
let _e660 = (*col_1);
param_9 = _e660;
let _e661 = (*q_3);
param_10 = _e661;
param_11 = 0.95f;
param_12 = 0.16f;
param_13 = _e655;
let _e662 = (*show_1);
param_14 = _e662;
tcShadow_f((&param_9), (&param_10), (&param_11), (&param_12), (&param_13), (&param_14));
let _e663 = param_9;
(*col_1) = _e663;
let _e666 = given.uOwn[6i];
let _e667 = (_e666 > 0f);
if _e667 {
let _e668 = (*q_3);
let _e669 = tcShade;
let _e673 = tcSh;
let _e674 = (*show_1);
let _e677 = (*sit);
param_15 = (length(((_e668 - ((_e669 * 0.95f) * vec2<f32>(1f, 0.9f))) * vec2<f32>(0.8f, 1.4f))) - (0.6f * _e666));
param_16 = (_e655 + 0.1f);
let _e685 = tcIn_f((&param_15), (&param_16));
let _e689 = (*col_1);
(*col_1) = (_e689 * mix(vec3<f32>(1f, 1f, 1f), _e673, vec3(((((0.85f * _e674) * _e666) * (1f - _e677)) * _e685))));
}
let _e691 = (*q_3);
let _e692 = (_e691 - vec2<f32>(0.2f, 0.35f));
let _e693 = tcNight;
if (_e693 > 0f) {
let _e695 = (*show_1);
let _e696 = dot(_e692, _e692);
let _e702 = length((_e692 * vec2<f32>(0.8f, 1.5f)));
let _e709 = tcGlow;
tcGlow = (_e709 + (_e695 * ((0.9f * exp((_e696 * -24f))) + (0.3f * exp((_e702 * -1.7f))))));
}
let _e711 = (*hop);
let _e713 = (*q_3)[1u];
(*q_3)[1u] = (_e713 - _e711);
let _e716 = (*q_3)[0u];
let _e718 = max(_e666, 0f);
let _e722 = (abs(_e716) > ((0.7f + (0.25f * _e718)) + _e655));
phi_705_ = _e722;
if !(_e722) {
let _e724 = (*q_3)[1u];
phi_705_ = (abs((_e724 - 0.5f)) > ((0.7f + (0.35f * _e718)) + _e655));
}
let _e732 = phi_705_;
if _e732 {
return;
}
let _e733 = (*coat);
param_17 = _e733;
let _e734 = tcDim_f((&param_17));
(*coat) = _e734;
let _e735 = (*bend);
let _e737 = (*bend);
let _e739 = (*bend);
let _e742 = (*sit);
let _e744 = vec2<f32>((0.3f * _e735), mix((0.72f - ((0.18f * _e737) * _e739)), 0.5f, _e742));
let _e745 = (*q_3)[0u];
let _e747 = (*gait);
let _e750 = (*q_3)[1u];
let _e757 = (*q_3)[1u];
let _e759 = (*q_3)[1u];
let _e763 = (*q_3)[1u];
let _e766 = (*q_3)[0u];
let _e768 = tcShade[0u];
let _e772 = smoothstep(-0.16f, 0.16f, ((0.3f * (_e763 - 0.5f)) - (_e766 * sign(_e768))));
let _e773 = (*col_1);
let _e774 = (*coat);
let _e776 = (*show_1);
let _e777 = (*q_3)[1u];
let _e781 = (*q_3)[0u];
let _e785 = (*sit);
param_18 = mix(max((abs((abs(_e745) - ((0.07f + (0.22f * _e747)) * (1f - (_e750 * 1.8f))))) - 0.05f), max((_e757 - 0.45f), -(_e759))), max((abs((_e777 - 0.09f)) - 0.06f), (abs(_e781) - 0.42f)), _e785);
param_19 = _e655;
let _e787 = tcIn_f((&param_18), (&param_19));
(*col_1) = mix(_e773, (_e774 * 0.3f), vec3((_e776 * _e787)));
let _e791 = (*col_1);
let _e792 = (*coat);
let _e796 = (*show_1);
let _e797 = (*q_3);
param_20 = _e797;
param_21 = vec2<f32>(0f, 0.3f);
param_22 = _e744;
let _e798 = tcSeg_f((&param_20), (&param_21), (&param_22));
let _e800 = (*q_3)[1u];
param_23 = ((_e798 - 0.15f) + (0.06f * clamp(_e800, 0f, 1f)));
param_24 = _e655;
let _e804 = tcIn_f((&param_23), (&param_24));
(*col_1) = mix(_e791, (_e792 * (0.62f + (0.62f * _e772))), vec3((_e796 * _e804)));
let _e808 = (*col_1);
let _e809 = (*cap);
param_25 = _e809;
let _e810 = tcDim_f((&param_25));
let _e814 = (*show_1);
let _e815 = (*q_3);
let _e817 = (*bend);
let _e819 = (*bend);
param_26 = (length(((_e815 - _e744) - vec2<f32>((0.17f * _e817), (0.18f - (0.07f * abs(_e819)))))) - 0.115f);
param_27 = _e655;
let _e827 = tcIn_f((&param_26), (&param_27));
(*col_1) = mix(_e808, (_e810 * (0.7f + (0.45f * _e772))), vec3((_e814 * _e827)));
if _e667 {
let _e831 = (*q_3);
let _e832 = (*bend);
let _e836 = (_e831 - vec2<f32>(((0.12f * _e832) + 0.05f), 0.8f));
u = _e836;
let _e838 = (*sit);
let _e840 = ((0.85f * _e666) * (1f - _e838));
let _e842 = u[1u];
let _e844 = u[0u];
let _e851 = (*col_1);
param_28 = vec3<f32>(0.2f, 0.2f, 0.2f);
let _e852 = tcDim_f((&param_28));
let _e853 = (*show_1);
let _e854 = (*sit);
let _e857 = u[0u];
let _e860 = u[1u];
param_29 = max((abs(_e857) - 0.02f), (abs((_e860 + 0.1f)) - 0.4f));
param_30 = _e655;
let _e865 = tcIn_f((&param_29), (&param_30));
(*col_1) = mix(_e851, _e852, vec3(((_e853 * (1f - _e854)) * _e865)));
let _e869 = (*col_1);
let _e870 = tcUmb;
param_31 = _e870;
let _e871 = tcDim_f((&param_31));
let _e874 = u[1u];
let _e879 = (*show_1);
param_32 = max((length((_e836 * vec2<f32>(1f, 1.22f))) - _e840), -((_e842 - ((0.05f * abs(sin((_e844 * 14f)))) * _e840))));
param_33 = _e655;
let _e887 = tcIn_f((&param_32), (&param_33));
(*col_1) = mix(_e869, (_e871 * ((0.62f + (0.5f * _e772)) + (0.25f * smoothstep(0f, 0.5f, _e874)))), vec3(((_e879 * step(0.05f, _e840)) * _e887)));
}
return;
}
fn tcBell_f(x: ptr<function, f32>) -> f32 {
let _e617 = (*x);
let _e619 = (*x);
return exp((-(_e617) * _e619));
}
fn tcLay_f(col_2: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, d_1: ptr<function, f32>, show_2: ptr<function, f32>) {
var param_34: vec3<f32>;
var param_35: f32;
var param_36: f32;
let _e623 = (*col_2);
let _e624 = (*c_7);
param_34 = _e624;
let _e625 = tcDim_f((&param_34));
let _e626 = (*show_2);
let _e627 = tcPx;
let _e629 = (*d_1);
param_35 = _e629;
param_36 = (0.8f * _e627);
let _e630 = tcIn_f((&param_35), (&param_36));
(*col_2) = mix(_e623, _e625, vec3((_e626 * _e630)));
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_382_: bool;
var phi_389_: bool;
var phi_396_: bool;
let _e618 = (*uv)[0u];
let _e619 = (_e618 < 0f);
phi_382_ = _e619;
if !(_e619) {
let _e621 = (*uv)[0u];
phi_382_ = (_e621 > 1f);
}
let _e624 = phi_382_;
phi_389_ = _e624;
if !(_e624) {
let _e627 = (*uv)[1u];
phi_389_ = (_e627 < 0f);
}
let _e630 = phi_389_;
phi_396_ = _e630;
if !(_e630) {
let _e633 = (*uv)[1u];
phi_396_ = (_e633 > 1f);
}
let _e636 = phi_396_;
if _e636 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e637 = (*uv);
let _e638 = textureSample(uMapT, uMapS, _e637);
return _e638;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e617 = (*k);
(*k) = clamp(_e617, 0f, 4f);
let _e619 = (*k);
let _e621 = i32(floor(_e619));
let _e624 = given.uKind[_e621];
let _e629 = given.uKind[min((_e621 + 1i), 4i)];
let _e630 = (*k);
return mix(_e624, _e629, vec3(fract(_e630)));
}
fn tcWarp_f(v: ptr<function, f32>) -> f32 {
let _e618 = given.uVar;
let _e619 = (*v);
let _e624 = (*v);
return (_e618 * ((0.35f * sin(((_e619 * 0.31f) + 0.6f))) + (0.12f * sin((_e624 * 0.83f)))));
}
fn tcCrowd_f(col_3: ptr<function, vec3<f32>>, x_1: ptr<function, f32>, dd: ptr<function, f32>, ax: ptr<function, f32>, wet: ptr<function, f32>, haze: ptr<function, f32>) {
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var f: vec2<f32>;
var param_40: f32;
var way: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var m: vec4<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: f32;
var phi_7372_: i32;
var phi_7373_: f32;
var phi_7374_: f32;
var phi_7375_: f32;
var phi_7376_: f32;
var phi_7377_: f32;
var phi_7378_: f32;
var phi_7379_: i32;
var phi_7380_: f32;
var phi_7381_: f32;
var phi_7382_: f32;
var phi_7383_: f32;
var phi_7384_: f32;
var phi_1735_: bool;
var phi_7385_: f32;
var phi_7387_: f32;
var phi_7388_: vec3<f32>;
var phi_7389_: f32;
var phi_7390_: f32;
var phi_7391_: f32;
var phi_7392_: f32;
var phi_7393_: f32;
var phi_7394_: f32;
var phi_7399_: vec3<f32>;
let _e644 = (*dd);
let _e650 = given.uOwn[6i];
let _e652 = (0.5f * max(_e650, 0f));
let _e653 = (1f + _e652);
let _e654 = ((log((0.8f / _e644)) * 6.25f) / _e653);
let _e655 = (*x_1);
let _e656 = (*ax);
let _e658 = (*dd);
param_37 = (_e654 * _e653);
let _e661 = tcWarp_f((&param_37));
let _e666 = given.uOwn[1i];
phi_7372_ = 0i;
loop {
let _e672 = phi_7372_;
if (_e672 < 2i) {
let _e676 = given.uVar;
let _e682 = (floor(((((_e655 - _e656) / _e658) + _e661) * 5.882353f)) + ((1f - (2f * _e676)) * f32((1i - _e672))));
param_38 = (_e682 + 91.3f);
let _e684 = hash11_f((&param_38));
let _e685 = (_e676 < 0.5f);
if (_e685 || (_e684 > 0.66f)) {
phi_7373_ = 0f;
} else {
phi_7373_ = select(2f, 1f, (_e684 < 0.45f));
}
let _e691 = phi_7373_;
let _e695 = given.uTravel;
if (_e691 < 0.5f) {
phi_7375_ = 0f;
} else {
if (_e691 < 1.5f) {
phi_7374_ = 0.07f;
} else {
phi_7374_ = (-0.42f - (0.5f * _e684));
}
let _e701 = phi_7374_;
phi_7375_ = _e701;
}
let _e703 = phi_7375_;
let _e704 = (_e695 * _e703);
let _e709 = (fract((_e684 * 37f)) + (_e704 - (floor((_e704 / 509f)) * 509f)));
let _e711 = floor((_e654 - _e709));
let _e715 = (_e711 - (floor((_e711 / 509f)) * 509f));
param_39 = vec2<f32>((_e682 + 3.7f), _e715);
let _e718 = hash21_f((&param_39));
let _e720 = fract((_e718 * 91.7f));
let _e732 = (0.5f + ((0.5f * sin(((_e682 * 0.83f) + (_e715 * 0.31f)))) * sin((((_e715 * 0.71f) - (_e682 * 0.29f)) + 1.3f))));
let _e734 = (_e691 > 1.5f);
if _e734 {
phi_7378_ = 0.9f;
} else {
if (_e691 > 0.5f) {
phi_7377_ = (0.3f + ((2.4f * _e732) * _e732));
} else {
if _e685 {
let _e741 = (*dd);
phi_7376_ = (0.4f + (0.8f * smoothstep(0.1f, 0.45f, _e741)));
} else {
phi_7376_ = 0.8f;
}
let _e746 = phi_7376_;
phi_7377_ = ((0.2f + (1.7f * _e732)) * _e746);
}
let _e749 = phi_7377_;
phi_7378_ = _e749;
}
let _e751 = phi_7378_;
let _e753 = smoothstep(_e718, (_e718 + 0.02f), ((0.34f + (select(0.42f, 0.28f, (_e666 < 0f)) * _e666)) * _e751));
if (_e753 <= 0f) {
continue;
}
phi_7379_ = 0i;
loop {
let _e756 = phi_7379_;
if (_e756 < 2i) {
let _e758 = f32(_e756);
let _e764 = fract((((_e718 * 917f) + (_e720 * 13f)) + (_e758 * 0.37f)));
let _e766 = fract((_e764 * 57.31f));
if (_e758 < 0.5f) {
phi_7381_ = 1f;
} else {
if _e734 {
phi_7380_ = 0f;
} else {
phi_7380_ = smoothstep(_e766, (_e766 + 0.1f), (((0.5f + (0.3f * _e732)) + (0.4f * _e691)) + (0.4f * _e666)));
}
let _e777 = phi_7380_;
phi_7381_ = _e777;
}
let _e779 = phi_7381_;
if (_e779 <= 0f) {
continue;
}
let _e785 = ((_e695 * (0.11f + (0.16f * _e764))) + (_e766 * 40f));
let _e786 = sin(_e785);
let _e787 = (_e691 > 0.5f);
if _e787 {
phi_7382_ = 0.2f;
} else {
let _e789 = given.uDrone;
phi_7382_ = (0.35f + (0.65f * _e789));
}
let _e793 = phi_7382_;
if (_e691 == 1f) {
phi_7383_ = (0.28f + (0.46f * _e758));
} else {
phi_7383_ = ((0.47f + (0.18f * (_e720 - 0.5f))) + (0.14f * (_e764 - 0.5f)));
}
let _e805 = phi_7383_;
let _e812 = (((_e711 + _e709) + _e805) + ((0.04f * _e793) * sin(((_e785 * 0.7f) + 2f))));
if _e787 {
phi_7384_ = (0.3f * (_e720 - 0.5f));
} else {
phi_7384_ = ((0.36f * (fract((_e720 * 31.7f)) - 0.5f)) + (((0.36f * _e758) - 0.18f) * select(-1f, 1f, (_e720 > 0.5f))));
}
let _e827 = phi_7384_;
let _e828 = (1f - _e652);
let _e840 = exp(((_e812 * -0.16f) * _e653));
let _e841 = (0.8f * _e840);
let _e842 = tcSize;
let _e844 = (_e758 > 0f);
phi_1735_ = _e844;
if _e844 {
phi_1735_ = (fract((_e718 * 33f)) > 0.6f);
}
let _e849 = phi_1735_;
let _e854 = (((_e842 * _e841) * select(1f, 0.62f, _e849)) * (0.9f + (0.2f * _e764)));
let _e855 = (*ax);
param_40 = (_e812 * _e653);
let _e858 = tcWarp_f((&param_40));
let _e862 = vec2<f32>((_e855 + ((((((_e682 + 0.5f) + (_e827 * _e828)) + (((((0.1f * _e793) * _e786) * _e786) * _e786) * _e828)) * 0.17f) - _e858) * _e841)), _e841);
f = _e862;
let _e863 = tcTo;
let _e864 = (_e863 - _e862);
way = _e864;
let _e865 = tcHitAt;
let _e867 = ((_e862 - _e865) * vec2<f32>(1f, 1.4f));
let _e869 = tcPull;
let _e872 = way[0u];
let _e878 = f[0u];
f[0u] = (_e878 + ((((_e840 * 0.024f) * _e869) * _e872) / (length(_e864) + 0.05f)));
let _e880 = (*x_1);
let _e881 = f[0u];
let _e884 = f[1u];
let _e885 = (*dd);
let _e887 = vec2<f32>((_e880 - _e881), (_e884 - _e885));
if (length(_e887) > (3.6f * _e854)) {
continue;
}
let _e891 = (*haze);
let _e896 = tcPx;
let _e899 = ((((_e891 * _e753) * _e779) * smoothstep(0.035f, 0.075f, _e841)) * clamp((_e854 / _e896), 0f, 1f));
let _e900 = tcHop;
let _e902 = dot(_e867, _e867);
phi_7387_ = _e899;
if (_e676 > 0.5f) {
if _e787 {
phi_7385_ = (1f - smoothstep(0.92f, 1f, _e841));
} else {
phi_7385_ = 1f;
}
let _e912 = phi_7385_;
phi_7387_ = (_e899 * (smoothstep(0.098f, 0.125f, _e841) * _e912));
}
let _e916 = phi_7387_;
let _e917 = (*wet);
if (_e917 > 0f) {
let _e919 = (*wet);
param_41 = (length((((_e887 / vec2(_e854)) + vec2<f32>(0f, 0.55f)) * vec2<f32>(1f, 0.24f))) - 0.13f);
param_42 = 0.1f;
let _e928 = tcIn_f((&param_41), (&param_42));
let _e931 = (*col_3);
(*col_3) = (_e931 * (1f - (((0.3f * _e919) * _e916) * _e928)));
}
let _e935 = fract(((_e764 * 23.7f) + _e720));
if (_e935 < 0.6f) {
phi_7388_ = mix(vec3<f32>(0.12f, 0.14f, 0.2f), vec3<f32>(0.28f, 0.19f, 0.14f), vec3((_e935 * 1.6f)));
} else {
phi_7388_ = select(vec3<f32>(0.66f, 0.48f, 0.2f), vec3<f32>(0.58f, 0.17f, 0.12f), vec3((_e935 < 0.78f)));
}
let _e944 = phi_7388_;
param_43 = floor((_e935 * 4f));
let _e947 = kindColour_f((&param_43));
if (_e935 < 0.25f) {
let _e951 = given.uDrone;
phi_7391_ = _e951;
} else {
if (_e935 < 0.5f) {
let _e954 = given.uPad;
phi_7390_ = _e954;
} else {
if (_e935 < 0.75f) {
let _e957 = given.uTexture;
phi_7389_ = _e957;
} else {
let _e959 = given.uPhrase;
phi_7389_ = _e959;
}
let _e961 = phi_7389_;
phi_7390_ = _e961;
}
let _e963 = phi_7390_;
phi_7391_ = _e963;
}
let _e965 = phi_7391_;
let _e969 = f[0u];
param_44 = vec2<f32>(clamp(((_e969 * 0.58823526f) + 0.5f), 0f, 1f), clamp(_e840, 0f, 1f));
let _e975 = piece_f((&param_44));
m = _e975;
let _e978 = m[3u];
let _e983 = m[3u];
let _e985 = given.uEnergy;
param_45 = floor((_e935 * 4.99f));
let _e995 = kindColour_f((&param_45));
tcUmb = ((_e995 * 0.95f) + vec3<f32>(0.03f, 0.03f, 0.03f));
if _e734 {
phi_7393_ = -0.3f;
} else {
if (_e685 && (_e766 > 0.6f)) {
let _e1003 = given.uTime;
phi_7392_ = (sign((_e764 - 0.5f)) * (0.75f + (0.25f * sin(((_e1003 * 0.5f) + (_e764 * 30f))))));
} else {
phi_7392_ = (0.22f * (_e764 - 0.5f));
}
let _e1014 = phi_7392_;
phi_7393_ = _e1014;
}
let _e1016 = phi_7393_;
if _e787 {
phi_7394_ = 0.6f;
} else {
phi_7394_ = (((_e793 * abs(cos(_e785))) * _e786) * _e786);
}
let _e1026 = phi_7394_;
if (_e766 < 0.5f) {
phi_7399_ = vec3<f32>(0.16f, 0.13f, 0.13f);
} else {
phi_7399_ = select(vec3<f32>(0.62f, 0.15f, 0.1f), vec3<f32>(0.8f, 0.7f, 0.62f), vec3((_e766 < 0.85f)));
}
let _e1034 = phi_7399_;
let _e1035 = (*col_3);
param_46 = _e1035;
param_47 = _e887;
param_48 = _e854;
param_49 = ((_e900 * 0.6f) * exp((_e902 * -70f)));
param_50 = _e1016;
param_51 = (abs(sin((_e785 * 9f))) * _e1026);
param_52 = step(1.5f, _e691);
param_53 = mix(mix(_e944, (_e947 * 0.8f), vec3((0.4f * _e965))), ((_e975.xyz / vec3(max(_e978, 0.2f))) * 0.85f), vec3((0.75f * clamp((_e983 * (0.7f + (0.9f * _e985))), 0f, 1f))));
param_54 = _e1034;
param_55 = _e916;
tcOne_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54), (&param_55));
let _e1036 = param_46;
(*col_3) = _e1036;
continue;
} else {
break;
}
continuing {
phi_7379_ = (_e756 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_7372_ = (_e672 + 1i);
}
}
return;
}
fn tcPath_f(x_2: ptr<function, f32>) -> f32 {
let _e617 = (*x_2);
let _e620 = (*x_2);
let _e625 = (*x_2);
let _e628 = (*x_2);
let _e634 = given.uVar;
return mix(((0.3f - (0.07f * _e617)) + (0.02f * sin((_e620 * 5f)))), ((0.36f + (0.2f * _e625)) + (0.03f * sin((_e628 * 4f)))), _e634);
}
fn tcTents_f(col_4: ptr<function, vec3<f32>>, x_3: ptr<function, f32>, dd_1: ptr<function, f32>, ax_1: ptr<function, f32>, haze_1: ptr<function, f32>, wet_1: ptr<function, f32>) {
var param_56: vec2<f32>;
var q_4: vec2<f32>;
var param_57: vec3<f32>;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: f32;
var param_68: f32;
var f_1: vec2<f32>;
var param_69: vec3<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var phi_7364_: i32;
var phi_7365_: i32;
var phi_7367_: f32;
let _e642 = (*dd_1);
let _e646 = (*x_3);
let _e647 = (*ax_1);
let _e649 = (*dd_1);
phi_7364_ = 0i;
loop {
let _e653 = phi_7364_;
if (_e653 < 2i) {
phi_7365_ = 0i;
loop {
let _e656 = phi_7365_;
if (_e656 < 2i) {
let _e660 = (floor((log((0.8f / _e642)) * 2.7777777f)) - f32(_e653));
let _e664 = (floor(((((_e646 - _e647) / _e649) * 2f) - 0.5f)) + f32(_e656));
param_56 = vec2<f32>((_e664 + 5.3f), (_e660 + 40f));
let _e668 = hash21_f((&param_56));
let _e670 = fract((_e668 * 71.3f));
let _e674 = ((_e660 + 0.5f) + (0.3f * (_e670 - 0.5f)));
let _e678 = (0.8f * exp((_e674 * -0.36f)));
if ((_e678 > 0.78f) || (_e678 < 0.045f)) {
continue;
}
let _e687 = given.uOwn[4i];
let _e693 = given.uOwn[6i];
let _e696 = ((((0.1f + (0.07f * _e670)) * _e678) * (1f - (0.3f * _e687))) * (0.3f - (0.7f * _e693)));
let _e701 = (*x_3);
let _e702 = (*ax_1);
let _e713 = (*dd_1);
let _e717 = (vec2<f32>(((_e701 - _e702) - ((((_e664 + 0.5f) + (0.3f * (fract((_e668 * 37f)) - 0.5f))) * 0.5f) * _e678)), (_e678 - _e713)) / vec2(_e696));
q_4 = _e717;
let _e719 = q_4[0u];
let _e722 = q_4[1u];
if (max(abs(_e719), abs(_e722)) > 3.2f) {
continue;
}
let _e726 = (*haze_1);
let _e730 = (*wet_1);
let _e733 = ((((clamp((-4f * _e693), 0f, 1f) * step(0.32f, _e668)) * _e726) * smoothstep(0.05f, 0.08f, _e678)) * (1f - (0.6f * _e730)));
let _e734 = tcPx;
let _e736 = ((0.8f * _e734) / _e696);
let _e738 = (*col_4);
param_57 = _e738;
param_58 = _e717;
param_59 = 0.85f;
param_60 = 0.42f;
param_61 = (0.06f + _e736);
param_62 = _e733;
tcShadow_f((&param_57), (&param_58), (&param_59), (&param_60), (&param_61), (&param_62));
let _e739 = param_57;
(*col_4) = _e739;
let _e740 = q_4[1u];
if (_e740 < 0.36f) {
let _e742 = q_4[1u];
phi_7367_ = (0.5f - (0.04f * _e742));
} else {
let _e745 = q_4[1u];
let _e746 = (1.02f - _e745);
phi_7367_ = (_e746 * 0.8787878f);
}
let _e750 = phi_7367_;
let _e751 = q_4[0u];
let _e754 = q_4[1u];
let _e757 = q_4[1u];
let _e760 = q_4[0u];
let _e762 = (_e760 / max(_e750, 0.05f));
let _e770 = ((_e664 + (2f * _e660)) + 50f);
param_63 = (_e770 - (floor((_e770 / 5f)) * 5f));
let _e775 = kindColour_f((&param_63));
let _e781 = tcShade[0u];
let _e787 = q_4[1u];
let _e791 = q_4[0u];
let _e795 = q_4[1u];
param_64 = max((abs((_e791 - 0.05f)) - 0.1f), (_e795 - 0.28f));
param_65 = _e736;
let _e798 = tcIn_f((&param_64), (&param_65));
let _e801 = (*col_4);
param_66 = mix(((mix(vec3<f32>(0.96f, 0.93f, 0.86f), ((_e775 * 0.85f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(smoothstep(-0.06f, 0.06f, sin((asin(clamp(_e762, -1f, 1f)) * 9f))))) * select(1.05f, 0.74f, ((_e762 * sign(_e781)) > 0f))) * select(1f, 0.86f, (_e787 < 0.36f))), vec3<f32>(0.16f, 0.13f, 0.12f), vec3(_e798));
let _e802 = tcDim_f((&param_66));
param_67 = max(max((abs(_e751) - _e750), -(_e754)), (_e757 - 1f));
param_68 = _e736;
let _e803 = tcIn_f((&param_67), (&param_68));
(*col_4) = mix(_e801, _e802, vec3((_e733 * _e803)));
let _e808 = (_e717 - vec2<f32>(0f, 0.15f));
let _e809 = dot(_e808, _e808);
let _e814 = tcGlow;
tcGlow = (_e814 + ((0.35f * _e733) * exp((_e809 * -7f))));
f_1 = (_e717 - vec2<f32>(0f, 1f));
let _e817 = (*col_4);
param_69 = _e775;
let _e818 = tcDim_f((&param_69));
let _e820 = f_1[1u];
let _e823 = f_1[0u];
let _e828 = f_1[0u];
let _e831 = f_1[0u];
let _e833 = f_1[0u];
param_70 = max(((abs(((_e820 - 0.18f) + (0.25f * _e823))) - 0.09f) + (0.25f * _e828)), max(-(_e831), (_e833 - 0.34f)));
param_71 = _e736;
let _e837 = tcIn_f((&param_70), (&param_71));
(*col_4) = mix(_e817, _e818, vec3((_e733 * _e837)));
let _e841 = (*col_4);
let _e842 = f_1[0u];
let _e845 = f_1[1u];
param_72 = max((abs(_e842) - 0.012f), (abs((_e845 - 0.12f)) - 0.13f));
param_73 = _e736;
let _e850 = tcIn_f((&param_72), (&param_73));
(*col_4) = mix(_e841, vec3<f32>(0.2f, 0.2f, 0.2f), vec3((_e733 * _e850)));
continue;
} else {
break;
}
continuing {
phi_7365_ = (_e656 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_7364_ = (_e653 + 1i);
}
}
return;
}
fn tcLives_f(col_5: ptr<function, vec3<f32>>, x_4: ptr<function, f32>, dd_2: ptr<function, f32>, ax_2: ptr<function, f32>, wet_2: ptr<function, f32>, haze_2: ptr<function, f32>) {
var param_74: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: f32;
var param_93: vec3<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var q_5: vec2<f32>;
var param_99: vec3<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: f32;
var phi_7453_: i32;
var phi_7454_: i32;
var phi_2373_: bool;
var phi_2477_: bool;
let _e673 = given.uOwn[6i];
if (_e673 < 0f) {
let _e675 = (*col_5);
param_74 = _e675;
let _e676 = (*x_4);
param_75 = _e676;
let _e677 = (*dd_2);
param_76 = _e677;
let _e678 = (*ax_2);
param_77 = _e678;
let _e679 = (*haze_2);
param_78 = _e679;
let _e680 = (*wet_2);
param_79 = _e680;
tcTents_f((&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
let _e681 = param_74;
(*col_5) = _e681;
}
let _e684 = given.uKind[3i];
tcUmb = _e684;
let _e686 = given.uTravel;
let _e687 = (_e686 * 0.016f);
let _e691 = (_e687 - (floor((_e687 / 6.33f)) * 6.33f));
let _e692 = (*x_4);
let _e696 = (*dd_2);
let _e697 = (*x_4);
param_80 = _e697;
let _e698 = tcPath_f((&param_80));
if (abs((_e696 - _e698)) < 0.07f) {
phi_7453_ = 0i;
loop {
let _e703 = phi_7453_;
if (_e703 < 2i) {
let _e708 = given.uVar;
let _e712 = (floor(((_e692 - _e691) * 33.333336f)) + (f32((1i - _e703)) * (1f - (2f * _e708))));
param_81 = ((_e712 - (floor((_e712 / 211f)) * 211f)) + 5.1f);
let _e718 = hash11_f((&param_81));
let _e724 = ((((_e712 + 0.5f) + (0.6f * (_e718 - 0.5f))) * 0.03f) + _e691);
param_82 = _e724;
let _e725 = tcPath_f((&param_82));
let _e730 = (_e725 + (0.02f * (fract((_e718 * 9.7f)) - 0.5f)));
let _e731 = (*x_4);
let _e733 = (*dd_2);
let _e736 = tcSize;
let _e748 = given.uPhrase;
let _e753 = (_e718 * 0.8f);
let _e762 = (*col_5);
param_83 = _e762;
param_84 = vec2<f32>((_e731 - _e724), (_e730 - _e733));
param_85 = ((_e736 * max(_e730, 0.1f)) * 0.95f);
param_86 = 0f;
param_87 = 0.1f;
param_88 = (0.6f * abs(sin(((_e686 * 1.7f) + (_e718 * 20f)))));
param_89 = 0f;
param_90 = mix(vec3<f32>(0.16f, 0.14f, 0.17f), (_e684 * 0.85f), vec3(((0.5f * _e748) * _e718)));
param_91 = vec3<f32>(0.6f, 0.46f, 0.38f);
param_92 = (smoothstep(_e753, (_e753 + 0.2f), (0.06f + (1.1f * _e748))) * (1f - smoothstep(0.7f, 0.9f, abs(_e724))));
tcOne_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
let _e763 = param_83;
(*col_5) = _e763;
continue;
} else {
break;
}
continuing {
phi_7453_ = (_e703 + 1i);
}
}
}
let _e765 = (*col_5);
param_93 = _e765;
let _e766 = (*x_4);
param_94 = _e766;
let _e767 = (*dd_2);
param_95 = _e767;
let _e768 = (*ax_2);
param_96 = _e768;
let _e769 = (*wet_2);
param_97 = _e769;
let _e770 = (*haze_2);
param_98 = _e770;
tcCrowd_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97), (&param_98));
let _e771 = param_93;
(*col_5) = _e771;
phi_7454_ = 0i;
loop {
let _e773 = phi_7454_;
if (_e773 < 2i) {
let _e775 = f32(_e773);
let _e780 = ((_e686 * (0.25f - (0.06f * _e775))) + (2f * _e775));
let _e783 = sin(_e780);
let _e785 = ((0.5f + (0.11f * _e775)) + (0.03f * _e783));
let _e786 = tcSize;
let _e788 = ((_e786 * _e785) * 0.8f);
let _e794 = given.uKeys;
let _e796 = clamp((_e794 * 2f), 0f, 1f);
let _e797 = (*x_4);
let _e804 = (*dd_2);
q_5 = (vec2<f32>((((_e797 + 0.12f) - (0.34f * _e775)) - (0.1f * cos(_e780))), (_e785 - _e804)) / vec2(_e788));
let _e809 = (_e796 <= 0f);
phi_2373_ = _e809;
if !(_e809) {
let _e812 = q_5[0u];
let _e815 = q_5[1u];
phi_2373_ = (max(abs(_e812), abs(_e815)) > 3f);
}
let _e820 = phi_2373_;
if _e820 {
continue;
}
let _e821 = (*col_5);
param_99 = _e821;
let _e822 = q_5;
param_100 = _e822;
param_101 = 0.6f;
param_102 = 0.3f;
param_103 = 0.1f;
param_104 = _e796;
tcShadow_f((&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
let _e823 = param_99;
(*col_5) = _e823;
if (_e783 > 0f) {
let _e826 = q_5[0u];
q_5[0u] = -(_e826);
}
let _e828 = q_5;
param_105 = _e828;
param_106 = vec2<f32>(-0.4f, 0.62f);
param_107 = vec2<f32>(0.36f, 0.64f);
let _e829 = tcSeg_f((&param_105), (&param_106), (&param_107));
let _e831 = q_5;
param_108 = _e831;
param_109 = vec2<f32>(0.36f, 0.7f);
param_110 = vec2<f32>(0.74f, 0.98f);
let _e832 = tcSeg_f((&param_108), (&param_109), (&param_110));
let _e836 = q_5[0u];
let _e843 = q_5[1u];
let _e845 = q_5[1u];
let _e851 = (*col_5);
param_111 = _e851;
param_112 = vec3<f32>(0.2f, 0.13f, 0.1f);
param_113 = (_e788 * min(min((_e829 - 0.17f), (_e832 - 0.11f)), max((abs(((abs(_e836) - 0.33f) - (0.06f * sin(((_e686 * 2.6f) + _e775))))) - 0.06f), max(-(_e843), (_e845 - 0.5f)))));
param_114 = _e796;
tcLay_f((&param_111), (&param_112), (&param_113), (&param_114));
let _e852 = param_111;
(*col_5) = _e852;
continue;
} else {
break;
}
continuing {
phi_7454_ = (_e773 + 1i);
}
}
let _e854 = (*x_4);
let _e856 = tcHitAt[0u];
let _e859 = tcHitAt[1u];
let _e860 = (*dd_2);
let _e863 = vec2<f32>((_e854 - _e856), (1.5f * (_e859 - _e860)));
q_5 = _e863;
let _e864 = length(_e863);
let _e866 = given.uHits;
let _e867 = (1f - _e866);
let _e868 = (_e864 > 0.5f);
phi_2477_ = _e868;
if !(_e868) {
phi_2477_ = (_e866 < 0.01f);
}
let _e872 = phi_2477_;
if _e872 {
return;
}
let _e874 = q_5[1u];
let _e876 = q_5[0u];
let _e878 = atan2(_e874, (_e876 + 0.00001f));
let _e880 = (_e878 * 2.7056339f);
let _e881 = floor(_e880);
param_115 = ((_e881 - (floor((_e881 / 17f)) * 17f)) + 2f);
let _e887 = hash11_f((&param_115));
let _e891 = (0.012f + ((0.04f + (0.12f * _e887)) * _e867));
param_116 = (length(vec2<f32>((((fract(_e880) - 0.5f) * 0.37f) * _e891), (_e864 - _e891))) - 0.0042f);
let _e900 = tcPx;
param_117 = _e900;
let _e901 = tcIn_f((&param_116), (&param_117));
let _e902 = (*col_5);
let _e905 = given.uKind[4i];
let _e907 = given.uVar;
param_118 = mix(vec3<f32>(1f, 1f, 1f), _e905, vec3((0.6f * _e907)));
let _e911 = tcDim_f((&param_118));
param_119 = (_e864 * 5f);
let _e914 = tcBell_f((&param_119));
(*col_5) = mix(_e902, _e911, vec3(((_e866 * 0.3f) * _e914)));
let _e918 = (*col_5);
param_120 = vec3<f32>(1f, 1f, 1f);
let _e919 = tcDim_f((&param_120));
param_121 = (((_e864 - 0.02f) - (0.14f * _e867)) * 71.428566f);
let _e924 = tcBell_f((&param_121));
(*col_5) = mix(_e918, _e919, vec3((_e866 * clamp((_e901 + (0.45f * _e924)), 0f, 1f))));
return;
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f_2: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
let _e622 = (*p_4);
let _e623 = floor(_e622);
let _e624 = (*p_4);
let _e625 = fract(_e624);
f_2 = ((_e625 * _e625) * (vec2<f32>(3f, 3f) - (_e625 * 2f)));
param_122 = _e623;
let _e630 = hash21_f((&param_122));
param_123 = (_e623 + vec2<f32>(1f, 0f));
let _e632 = hash21_f((&param_123));
let _e634 = f_2[0u];
param_124 = (_e623 + vec2<f32>(0f, 1f));
let _e637 = hash21_f((&param_124));
param_125 = (_e623 + vec2<f32>(1f, 1f));
let _e639 = hash21_f((&param_125));
let _e640 = f_2[0u];
let _e643 = f_2[1u];
return mix(mix(_e630, _e632, _e634), mix(_e637, _e639, _e640), _e643);
}
fn tcLand_f(c_8: ptr<function, vec3<f32>>, x_5: ptr<function, f32>, dd_3: ptr<function, f32>, dry: ptr<function, f32>, w: ptr<function, vec2<f32>>) -> vec3<f32> {
var m_1: vec4<f32>;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var phi_7459_: vec3<f32>;
let _e624 = (*x_5);
let _e628 = (*dd_3);
param_126 = vec2<f32>(clamp(((_e624 * 0.58823526f) + 0.5f), 0f, 1f), clamp((_e628 * 1.25f), 0f, 1f));
let _e632 = piece_f((&param_126));
m_1 = _e632;
let _e633 = (*c_8);
let _e634 = (*c_8);
let _e638 = m_1[3u];
let _e644 = m_1[3u];
let _e647 = given.uEnergy;
let _e652 = given.uVar;
(*c_8) = mix(_e633, (_e634 * (vec3<f32>(0.5f, 0.5f, 0.5f) + ((_e632.xyz * 0.75f) / vec3(max(_e638, 0.2f))))), vec3(((clamp(_e644, 0f, 1f) * (0.2f + (0.3f * _e647))) * (1f - (0.5f * _e652)))));
let _e660 = given.uOwn[1i];
if (_e660 > 0f) {
let _e662 = (*c_8);
let _e663 = (*dry);
let _e665 = (*w);
param_127 = _e665;
let _e666 = noise_f((&param_127));
let _e669 = (*dd_3);
phi_7459_ = (_e662 * (1f - ((_e660 * _e663) * (0.07f + ((0.16f * smoothstep(0.45f, 0.75f, _e666)) * smoothstep(0.15f, 0.5f, _e669))))));
} else {
let _e676 = (*c_8);
phi_7459_ = _e676;
}
let _e678 = phi_7459_;
return _e678;
}
fn band_f(x_6: ptr<function, f32>) -> f32 {
let _e617 = (*x_6);
let _e619 = (clamp(_e617, 0f, 1f) * 15f);
let _e621 = i32(floor(_e619));
let _e624 = given.uBands[_e621];
let _e629 = given.uBands[min((_e621 + 1i), 15i)];
return mix(_e624, _e629, fract(_e619));
}
fn tcBirds_f(col_6: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, c_9: ptr<function, vec3<f32>>) {
var q_6: vec2<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: f32;
var phi_2574_: bool;
var phi_7458_: i32;
let _e625 = (*p_5)[0u];
let _e627 = (abs(_e625) > 0.35f);
phi_2574_ = _e627;
if !(_e627) {
let _e630 = (*p_5)[1u];
phi_2574_ = (abs(_e630) > 0.12f);
}
let _e634 = phi_2574_;
if _e634 {
return;
}
phi_7458_ = 0i;
loop {
let _e636 = phi_7458_;
if (_e636 < 6i) {
let _e638 = f32(_e636);
let _e640 = given.uTime;
let _e641 = (0.012f * _e638);
let _e645 = ((_e640 * (0.07f + _e641)) + (_e638 * 1.9f));
let _e651 = (0.5f + (0.3f * sin(((_e640 * 1.7f) + (_e638 * 2f)))));
let _e652 = (*p_5);
q_6 = (_e652 - vec2<f32>((((0.07f * _e638) - 0.17f) + (0.13f * sin(_e645))), ((0.035f * cos((_e645 * 1.3f))) - _e641)));
let _e665 = q_6[0u];
q_6[0u] = abs(_e665);
let _e668 = q_6[1u];
let _e669 = q_6[0u];
let _e674 = q_6[0u];
let _e676 = q_6[0u];
let _e680 = q_6[0u];
let _e685 = (*col_6);
param_128 = _e685;
let _e686 = (*c_9);
param_129 = _e686;
param_130 = ((abs(((_e668 - (_e651 * _e669)) + (((2f + (24f * _e651)) * _e674) * _e676))) + max((_e680 - 0.012f), 0f)) - 0.0011f);
param_131 = 1f;
tcLay_f((&param_128), (&param_129), (&param_130), (&param_131));
let _e687 = param_128;
(*col_6) = _e687;
continue;
} else {
break;
}
continuing {
phi_7458_ = (_e636 + 1i);
}
}
return;
}
fn tcHour_f(day: ptr<function, vec3<f32>>, eve: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e619 = (*day);
let _e620 = (*eve);
let _e621 = tcEve;
let _e624 = (*night);
let _e625 = tcNight;
return mix(mix(_e619, _e620, vec3(_e621)), _e624, vec3(_e625));
}
fn tcSky_f(u_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: f32;
var param_147: f32;
let _e634 = given.uVar;
let _e636 = (*u_1)[0u];
let _e639 = vec3((_e634 * smoothstep(-0.7f, 0.75f, _e636)));
param_132 = mix(vec3<f32>(0.96f, 0.89f, 0.77f), vec3<f32>(0.8f, 0.85f, 0.9f), _e639);
param_133 = mix(vec3<f32>(1f, 0.64f, 0.39f), vec3<f32>(0.7f, 0.56f, 0.66f), _e639);
param_134 = vec3<f32>(0.18f, 0.25f, 0.37f);
let _e642 = tcHour_f((&param_132), (&param_133), (&param_134));
let _e645 = tcClear;
param_135 = mix(mix(vec3<f32>(0.5f, 0.63f, 0.74f), vec3<f32>(0.7f, 0.78f, 0.87f), vec3(_e634)), vec3<f32>(0.3f, 0.55f, 0.8f), vec3(_e645));
param_136 = vec3<f32>(0.44f, 0.39f, 0.55f);
param_137 = vec3<f32>(0.035f, 0.06f, 0.14f);
let _e648 = tcHour_f((&param_135), (&param_136), (&param_137));
let _e650 = (*u_1)[1u];
let _e653 = mix(_e642, _e648, vec3(smoothstep(-0.02f, 0.35f, _e650)));
let _e656 = given.uKind[1i];
let _e661 = given.uPad;
let _e665 = (*u_1)[0u];
let _e668 = given.uTime;
let _e671 = (*u_1)[1u];
let _e674 = vec2<f32>(((_e665 * 1.7f) - (_e668 * 0.004f)), ((_e671 * 9f) + 2f));
param_138 = _e674;
let _e675 = noise_f((&param_138));
param_139 = ((_e674 * 2.7f) + vec2<f32>(7f, 7f));
let _e679 = noise_f((&param_139));
let _e682 = (*u_1);
let _e684 = given.uLoop;
let _e693 = length((_e682 - mix(vec2<f32>(0.72f, 0.3f), vec2<f32>(-0.6f, (0.075f + (0.012f * cos((6.2831855f * _e684))))), vec2(_e634))));
param_140 = vec3<f32>(0.98f, 0.96f, 0.92f);
param_141 = vec3<f32>(1f, 0.72f, 0.56f);
param_142 = vec3<f32>(0.26f, 0.31f, 0.42f);
let _e694 = tcHour_f((&param_140), (&param_141), (&param_142));
let _e695 = tcClear;
param_143 = vec3<f32>(1f, 0.95f, 0.82f);
param_144 = vec3<f32>(1f, 0.75f, 0.45f);
param_145 = vec3<f32>(0.85f, 0.9f, 1f);
let _e702 = tcHour_f((&param_143), (&param_144), (&param_145));
let _e704 = given.uLevel;
let _e708 = given.uCue;
let _e712 = given.uMic;
let _e720 = tcPx;
param_146 = (_e693 - 0.026f);
param_147 = (_e720 * 1.5f);
let _e722 = tcIn_f((&param_146), (&param_147));
let _e724 = tcFog;
return mix(mix(mix(_e653, (_e653 * (vec3<f32>(0.62f, 0.62f, 0.62f) + (_e656 * 0.6f))), vec3((0.4f * _e661))), _e694, vec3((0.7f * smoothstep((0.47f + (0.12f * _e695)), 0.73f, ((0.66f * _e675) + (0.34f * _e679)))))), _e702, vec3(clamp((((((0.25f + (0.2f * _e704)) + (0.2f * _e708)) + (0.2f * _e712)) * exp((_e693 * -5f))) + ((_e634 * _e722) * (1f - (0.8f * _e724)))), 0f, 1f)));
}
fn tcCrest_f(x_7: ptr<function, f32>) -> f32 {
let _e619 = given.uOwn[5i];
let _e620 = (*x_7);
let _e621 = (_e620 - 0.04f);
let _e624 = given.uOwn[4i];
let _e627 = max(_e619, 0f);
let _e635 = (*x_7);
let _e640 = (*x_7);
return (((((0.185f + (0.11f * _e624)) + ((((0.34f * _e627) - 0.2f) * _e621) * _e621)) + ((0.17f * min(_e619, 0f)) * _e635)) - (0.07f * _e627)) + (0.006f * sin((_e640 * 9f))));
}
fn tcHill_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_148: f32;
var param_149: f32;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var q_7: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec3<f32>;
var param_155: vec2<f32>;
var param_156: vec3<f32>;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: vec3<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: vec3<f32>;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var param_174: f32;
var param_175: f32;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: f32;
var param_182: f32;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: f32;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: f32;
var param_190: vec3<f32>;
var param_191: vec3<f32>;
var param_192: f32;
var param_193: f32;
var param_194: vec3<f32>;
var param_195: vec3<f32>;
var param_196: f32;
var param_197: f32;
var gf: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec3<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: vec3<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: f32;
var wi: vec2<f32>;
var param_220: vec3<f32>;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: f32;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: f32;
var param_233: f32;
var param_234: vec3<f32>;
var param_235: vec3<f32>;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: vec3<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec3<f32>;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: vec3<f32>;
var param_257: vec3<f32>;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: vec3<f32>;
var param_266: vec3<f32>;
var param_267: f32;
var param_268: f32;
var param_269: vec2<f32>;
var param_270: vec3<f32>;
var param_271: vec3<f32>;
var param_272: f32;
var param_273: f32;
var phi_7489_: vec3<f32>;
var phi_7494_: vec3<f32>;
var phi_7495_: vec3<f32>;
var phi_7490_: i32;
var phi_7493_: vec3<f32>;
var phi_7496_: vec3<f32>;
var phi_7491_: i32;
var phi_7492_: vec3<f32>;
var phi_7508_: vec3<f32>;
var phi_7502_: vec3<f32>;
var phi_7501_: vec3<f32>;
var phi_7497_: i32;
var phi_6207_: bool;
var phi_7503_: vec3<f32>;
var phi_7498_: i32;
var phi_7499_: vec3<f32>;
var phi_7511_: vec3<f32>;
var phi_6358_: bool;
var phi_7512_: vec3<f32>;
var phi_7513_: vec3<f32>;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
let _e746 = tcPx;
let _e748 = (*p_6)[0u];
param_148 = _e748;
let _e749 = tcCrest_f((&param_148));
let _e751 = (*p_6)[1u];
let _e752 = (_e749 - _e751);
let _e754 = max((_e752 + 0.1f), 0.07f);
param_149 = -0.31f;
let _e755 = tcCrest_f((&param_149));
let _e759 = given.uOwn[3i];
let _e761 = (1f - abs(_e759));
let _e762 = tcClear;
param_150 = mix(vec3<f32>(0.54f, 0.66f, 0.9f), vec3<f32>(0.46f, 0.6f, 0.92f), vec3(_e762));
param_151 = vec3<f32>(0.6f, 0.52f, 0.8f);
param_152 = vec3<f32>(0.6f, 0.66f, 0.8f);
let _e765 = tcHour_f((&param_150), (&param_151), (&param_152));
let _e766 = tcFog;
tcSh = mix(_e765, vec3<f32>(0.85f, 0.85f, 0.85f), vec3((0.7f * _e766)));
let _e770 = tcSh;
let _e771 = tcSh;
let _e774 = given.uKind[1i];
let _e775 = (_e774 * 0.55f);
let _e779 = given.uPad;
let _e781 = vec3((0.52f * _e779));
tcSh = mix(_e770, (_e771 * (vec3<f32>(0.5f, 0.5f, 0.5f) + _e775)), _e781);
tcTo = vec2<f32>(0.14f, 0.5f);
let _e783 = (*p_6);
q_7 = (_e783 - vec2<f32>(-0.31f, (_e755 - 0.004f)));
phi_7508_ = vec3<f32>(0f, 0f, 0f);
if (_e752 < 0.02f) {
let _e787 = (*p_6)[0u];
param_153 = vec2<f32>(_e787, -(_e752));
let _e790 = tcSky_f((&param_153));
let _e791 = (*p_6);
param_154 = _e790;
param_155 = (_e791 - vec2<f32>(0.25f, 0.33f));
param_156 = vec3<f32>(0.2f, 0.2f, 0.24f);
tcBirds_f((&param_154), (&param_155), (&param_156));
let _e793 = param_154;
let _e795 = q_7[1u];
let _e796 = (_e795 - 0.05f);
let _e797 = (_e796 * 2.9411764f);
phi_7489_ = _e793;
if (_e797 > 0f) {
let _e800 = q_7[0u];
let _e802 = tcPull;
let _e813 = given.uTime;
let _e821 = ((((_e800 - 0.017f) - (((0.2f * (1f - (0.9f * _e802))) * _e797) * sqrt(_e797))) - ((_e796 * 0.052941173f) * sin(((_e796 * 26.470589f) - (_e813 * 0.25f))))) / (0.004f + (_e796 * 0.10294118f)));
param_157 = _e821;
let _e822 = tcBell_f((&param_157));
let _e826 = (*p_6)[0u];
let _e828 = (*p_6)[1u];
param_158 = vec2<f32>((_e826 * 40f), ((_e828 * 26f) - (_e813 * 0.5f)));
let _e833 = noise_f((&param_158));
let _e844 = given.uKind[0i];
let _e846 = given.uDrone;
let _e847 = (0.35f * _e846);
param_159 = mix(mix(vec3<f32>(0.97f, 0.92f, 0.86f), vec3<f32>(0.6f, 0.6f, 0.67f), vec3(clamp((0.5f + (0.5f * _e821)), 0f, 1f))), _e844, vec3(_e847));
let _e850 = tcDim_f((&param_159));
phi_7489_ = mix(_e793, _e850, vec3((clamp(((_e822 * (1f - smoothstep(0.1f, 1f, _e797))) * (0.6f + (0.8f * _e833))), 0f, 1f) * (0.6f + _e847))));
}
let _e857 = phi_7489_;
let _e860 = given.uOwn[7i];
phi_7494_ = _e857;
if (_e860 > 0f) {
let _e862 = (*p_6)[0u];
let _e867 = (1f - abs(sin(((_e862 * 4.1f) + 0.75f))));
param_160 = vec2<f32>((_e862 * 23f), 1f);
let _e888 = noise_f((&param_160));
param_161 = vec2<f32>((_e862 * 61f), 1f);
let _e893 = noise_f((&param_161));
let _e897 = (*p_6)[1u];
let _e898 = (_e897 - _e749);
let _e899 = (*p_6)[0u];
let _e904 = (*p_6)[0u];
let _e907 = vec2<f32>(((_e899 * 7f) - (0.9f * _e898)), ((_e898 * 10f) + (_e904 * 2f)));
param_162 = _e907;
let _e908 = noise_f((&param_162));
let _e909 = (_e907 * 2.3f);
param_163 = _e909;
let _e910 = noise_f((&param_163));
let _e913 = (_e907 * 5.1f);
param_164 = _e913;
let _e914 = noise_f((&param_164));
let _e916 = ((_e908 + (0.5f * _e910)) + (0.3f * _e914));
param_165 = (_e907 + vec2<f32>(0.3f, -0.12f));
let _e918 = noise_f((&param_165));
param_166 = (_e909 + vec2<f32>(0.5f, -0.2f));
let _e920 = noise_f((&param_166));
param_167 = (_e913 + vec2<f32>(0.6f, -0.3f));
let _e924 = noise_f((&param_167));
let _e930 = clamp((0.5f + (1.5f * (_e916 - ((_e918 + (0.5f * _e920)) + (0.3f * _e924))))), 0f, 1f);
let _e940 = vec3(_e930);
param_168 = mix(vec3<f32>(0.3f, 0.36f, 0.46f), vec3<f32>(0.56f, 0.58f, 0.62f), _e940);
param_169 = mix(vec3<f32>(0.46f, 0.36f, 0.48f), vec3<f32>(0.85f, 0.55f, 0.5f), _e940);
param_170 = mix(vec3<f32>(0.05f, 0.07f, 0.13f), vec3<f32>(0.11f, 0.15f, 0.23f), _e940);
let _e944 = tcHour_f((&param_168), (&param_169), (&param_170));
param_171 = mix(vec3<f32>(0.66f, 0.76f, 0.9f), vec3<f32>(1f, 0.98f, 0.95f), _e940);
param_172 = mix(vec3<f32>(0.68f, 0.56f, 0.74f), vec3<f32>(1f, 0.8f, 0.68f), _e940);
param_173 = mix(vec3<f32>(0.16f, 0.22f, 0.34f), vec3<f32>(0.34f, 0.42f, 0.55f), _e940);
let _e948 = tcHour_f((&param_171), (&param_172), (&param_173));
let _e951 = tcMist;
param_174 = (_e898 - (((((0.055f + ((0.16f * _e867) * (0.62f + (0.38f * sin(((_e862 * 3.3f) + 1.2f)))))) + ((0.06f * (1f - abs(sin(((_e862 * 9.3f) + 2.1f))))) * (0.4f + (0.6f * _e867)))) + (0.02f * _e888)) + (0.007f * _e893)) * _e860));
param_175 = (_e746 * 1.5f);
let _e960 = tcIn_f((&param_174), (&param_175));
phi_7494_ = mix(_e857, mix(mix(_e944, _e948, vec3((smoothstep(0f, 0.06f, ((_e898 - (0.07f * _e860)) + (0.07f * (_e916 - 0.9f)))) * smoothstep(-0.2f, 0.05f, (_e930 - 0.2f))))), _e951, vec3(((0.3f * (1f - smoothstep(0f, 0.12f, _e898))) + 0.05f))), vec3(_e960));
}
let _e964 = phi_7494_;
let _e966 = q_7[0u];
let _e970 = (*p_6)[0u];
phi_7493_ = _e964;
if (_e752 > -0.16f) {
phi_7495_ = _e964;
phi_7490_ = 0i;
loop {
let _e979 = phi_7495_;
let _e981 = phi_7490_;
local_2 = _e979;
if (_e981 < 3i) {
let _e983 = f32(_e981);
let _e985 = (46f + (17f * _e983));
let _e986 = (*p_6)[0u];
let _e989 = ((_e986 * _e985) + (_e983 * 0.3f));
let _e990 = floor(_e989);
param_176 = vec2<f32>(_e990, (_e983 + 9f));
let _e993 = hash21_f((&param_176));
let _e998 = (((_e989 - _e990) - 0.5f) + (0.25f * (_e993 - 0.5f)));
let _e1000 = ((_e990 + 0.5f) / _e985);
param_177 = clamp(((_e1000 * 0.6f) + 0.5f), 0f, 1f);
let _e1008 = band_f((&param_177));
param_178 = vec2<f32>((_e1000 * 5f), (_e983 * 3f));
let _e1014 = noise_f((&param_178));
let _e1026 = (((((((0.052f - (0.011f * _e983)) + (0.035f * _e993)) + (0.045f * _e1008)) * (0.45f + (0.55f * _e1014))) * (smoothstep(0.03f, 0.12f, abs((_e966 - 0.02f))) * (0.35f + (0.65f * smoothstep(0f, 0.2f, abs((_e970 + 0.02f))))))) * (1f - clamp(-(_e860), 0f, 1f))) * (1f - (0.45f * clamp(_e860, 0f, 1f))));
let _e1027 = (*p_6)[1u];
let _e1031 = (((_e1027 - _e749) + 0.004f) / max(_e1026, 0.0001f));
let _e1034 = fract((_e993 - (_e1031 * 6f)));
let _e1039 = ((0.62f * (1f - _e1031)) * (0.72f + (0.28f * _e1034)));
param_179 = _e979;
param_180 = mix(mix(vec3<f32>(0.36f, 0.4f, 0.47f), vec3<f32>(0.12f, 0.15f, 0.17f), vec3((0.5f * _e983))), vec3<f32>(0.85f, 0.82f, 0.82f), vec3((((_e761 * 0.55f) * (1f - smoothstep(-0.7f, 0.2f, (_e998 / max(_e1039, 0.05f))))) * smoothstep(0.35f, 0.8f, _e1034))));
param_181 = ((abs(_e998) - _e1039) / _e985);
param_182 = step(0.004f, _e1026);
tcLay_f((&param_179), (&param_180), (&param_181), (&param_182));
let _e1057 = param_179;
local_1 = _e1057;
continue;
} else {
break;
}
continuing {
let _e1670 = local_1;
phi_7495_ = _e1670;
phi_7490_ = (_e981 + 1i);
}
}
let _e1674 = local_2;
phi_7493_ = _e1674;
}
let _e1060 = phi_7493_;
phi_7492_ = _e1060;
if ((_e860 < 0f) && (_e752 > -0.2f)) {
phi_7496_ = _e1060;
phi_7491_ = 0i;
loop {
let _e1065 = phi_7496_;
let _e1067 = phi_7491_;
local_4 = _e1065;
if (_e1067 < 3i) {
let _e1069 = f32(_e1067);
let _e1071 = (15f + (5f * _e1069));
let _e1072 = (*p_6)[0u];
let _e1075 = ((_e1072 * _e1071) + (0.37f * _e1069));
let _e1076 = floor(_e1075);
param_183 = vec2<f32>(_e1076, (_e1069 + 4f));
let _e1079 = hash21_f((&param_183));
let _e1081 = fract((_e1079 * 53f));
let _e1084 = (((_e1075 - _e1076) - 0.5f) / _e1071);
let _e1086 = ((_e1076 + 0.5f) / _e1071);
let _e1089 = ((0.36f + (0.13f * _e1081)) / _e1071);
param_184 = clamp(((_e1086 * 0.6f) + 0.5f), 0f, 1f);
let _e1097 = band_f((&param_184));
let _e1104 = sin(((_e1086 * 2f) + 2f));
let _e1108 = (((((0.072f - (0.02f * _e1069)) + (0.035f * _e1079)) + (0.05f * _e1097)) * -(_e860)) * (0.55f + ((0.45f * _e1104) * _e1104)));
let _e1109 = (*p_6)[1u];
let _e1111 = ((_e1109 - _e749) + 0.004f);
let _e1116 = (_e1089 * (0.8f + (0.7f * fract((_e1079 * 19f)))));
param_185 = floor((_e1079 * 4.99f));
let _e1125 = kindColour_f((&param_185));
let _e1127 = tcEve;
let _e1131 = tcMist;
let _e1136 = (_e1084 > 0f);
let _e1139 = abs(_e1084);
let _e1140 = (_e1139 - _e1089);
let _e1141 = (_e1111 - _e1108);
param_186 = _e1065;
param_187 = (mix((mix(mix(vec3<f32>(0.82f, 0.72f, 0.56f), vec3<f32>(0.66f, 0.4f, 0.32f), vec3(step(0.5f, _e1081))), _e1125, vec3<f32>(0.4f, 0.4f, 0.4f)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.05f, 0.78f, 0.74f), vec3(_e1127))), _e1131, vec3((0.3f - (0.13f * _e1069)))) * select(1f, 0.9f, _e1136));
param_188 = max(_e1140, _e1141);
param_189 = 1f;
tcLay_f((&param_186), (&param_187), (&param_188), (&param_189));
let _e1143 = param_186;
let _e1155 = (_e1108 - _e1111);
param_190 = _e1143;
param_191 = (mix(vec3<f32>(0.42f, 0.22f, 0.18f), vec3<f32>(0.96f, 0.95f, 0.95f), vec3((_e761 * 0.9f))) * select(1f, 0.82f, _e1136));
param_192 = max((0.7f * (((((_e1139 * _e1116) / _e1089) + _e1111) - _e1108) - _e1116)), _e1155);
param_193 = 1f;
tcLay_f((&param_190), (&param_191), (&param_192), (&param_193));
let _e1157 = param_190;
param_194 = _e1157;
param_195 = vec3<f32>(0.36f, 0.3f, 0.3f);
param_196 = max((_e1139 - ((_e1089 * 0.3f) * (1f - clamp((_e1141 * 14.285714f), 0f, 1f)))), max(_e1155, (_e1141 - 0.07f)));
param_197 = step(0.86f, fract((_e1079 * 31f)));
tcLay_f((&param_194), (&param_195), (&param_196), (&param_197));
let _e1167 = param_194;
let _e1169 = (vec2<f32>(_e1084, _e1111) * 95f);
let _e1170 = floor(_e1169);
gf = abs((fract(_e1169) - vec2<f32>(0.5f, 0.5f)));
param_198 = (_e1170 + vec2((_e1069 * 7f)));
let _e1183 = hash21_f((&param_198));
param_199 = (_e1170 + vec2<f32>(31f, 31f));
let _e1187 = hash21_f((&param_199));
let _e1189 = tcNight;
let _e1191 = given.uKeys;
let _e1193 = tcEve;
param_200 = vec3<f32>(0.25f, 0.27f, 0.33f);
let _e1198 = tcDim_f((&param_200));
let _e1202 = gf[0u];
let _e1205 = gf[1u];
param_201 = (max((_e1202 - 0.2f), (_e1205 - 0.3f)) * 0.010526316f);
param_202 = _e746;
let _e1209 = tcIn_f((&param_201), (&param_202));
local_3 = mix(_e1167, mix(_e1198, vec3<f32>(1f, 0.76f, 0.38f), vec3((step(0.45f, _e1187) * max(_e1189, ((0.5f * _e1191) + (0.6f * _e1193)))))), vec3((((step(max((_e1140 + 0.004f), (_e1141 + 0.006f)), 0f) * step(0.005f, _e1111)) * step(0.35f, _e1183)) * _e1209)));
continue;
} else {
break;
}
continuing {
let _e1677 = local_3;
phi_7496_ = _e1677;
phi_7491_ = (_e1067 + 1i);
}
}
let _e1681 = local_4;
phi_7492_ = _e1681;
}
let _e1215 = phi_7492_;
let _e1216 = tcMist;
let _e1217 = tcFog;
phi_7508_ = mix(_e1215, _e1216, vec3((_e1217 * 0.75f)));
}
let _e1222 = phi_7508_;
let _e1223 = (0.8f / _e754);
let _e1224 = log(_e1223);
let _e1225 = (_e1224 * 6.25f);
let _e1226 = (*p_6)[0u];
param_203 = _e1225;
let _e1229 = tcWarp_f((&param_203));
let _e1230 = (((_e1226 - -0.06f) / _e754) + _e1229);
phi_7511_ = _e1222;
if (_e752 > (-2f * _e746)) {
let _e1235 = vec2<f32>((_e1230 * 1.5f), (_e1224 * 3.125f));
param_204 = _e1235;
let _e1236 = noise_f((&param_204));
let _e1237 = (_e1235 * 2.3f);
param_205 = (_e1237 + vec2<f32>(5f, 5f));
let _e1239 = noise_f((&param_205));
let _e1241 = (_e1236 + (0.45f * _e1239));
param_206 = (_e1235 + vec2<f32>(0.22f, 0.05f));
let _e1243 = noise_f((&param_206));
param_207 = (_e1237 + vec2<f32>(5.5f, 5.1f));
let _e1245 = noise_f((&param_207));
let _e1249 = given.uTexture;
let _e1255 = (*p_6)[0u];
let _e1266 = clamp((((0.72f + ((0.75f + (0.2f * _e1249)) * ((_e1243 + (0.45f * _e1245)) - _e1241))) - (0.28f * smoothstep(-0.2f, 0.9f, (_e1255 - (0.25f * _e752))))) + (0.15f * exp((_e752 * -14f)))), 0f, 1f);
let _e1267 = tcEve;
let _e1270 = tcClear;
let _e1273 = tcEve;
let _e1275 = mix(mix(vec3<f32>(0.7f, 0.78f, 0.9f), vec3<f32>(0.6f, 0.72f, 0.92f), vec3(_e1270)), vec3<f32>(0.6f, 0.54f, 0.76f), vec3(_e1273));
let _e1281 = mix(mix(_e1275, (_e1275 * (vec3<f32>(0.55f, 0.55f, 0.55f) + _e775)), _e781), mix(vec3<f32>(0.985f, 0.955f, 0.9f), vec3<f32>(1f, 0.8f, 0.66f), vec3(_e1267)), vec3(smoothstep(0.2f, 0.95f, _e1266)));
phi_7502_ = _e1281;
if (_e761 < 1f) {
param_208 = vec2<f32>((_e1230 * 60f), (_e1224 * 68.75f));
let _e1286 = noise_f((&param_208));
let _e1287 = vec3(_e1266);
phi_7502_ = mix(mix(_e1281, (mix(vec3<f32>(0.26f, 0.34f, 0.16f), vec3<f32>(0.62f, 0.66f, 0.32f), _e1287) * (0.8f + (0.4f * _e1286))), vec3((smoothstep(0f, 0.16f, ((((_e1241 * 0.7f) - 1f) + (0.8f * clamp(-(_e759), 0f, 1f))) + (0.1f * _e1286))) * clamp((-9f * _e759), 0f, 1f)))), (mix(vec3<f32>(0.5f, 0.36f, 0.2f), vec3<f32>(0.92f, 0.76f, 0.44f), _e1287) * (0.9f + (0.2f * _e1286))), vec3(clamp(_e759, 0f, 1f)));
}
let _e1314 = phi_7502_;
let _e1315 = (*p_6)[0u];
phi_7501_ = _e1314;
phi_7497_ = 0i;
loop {
let _e1321 = phi_7501_;
let _e1323 = phi_7497_;
local_6 = _e1321;
local_8 = _e1321;
if (_e1323 < 3i) {
let _e1327 = (1f + (0.97f * f32(_e1323)));
let _e1329 = ((_e1230 * 3.2f) * _e1327);
let _e1330 = floor(_e1329);
param_209 = vec2<f32>(_e1330, _e1327);
let _e1332 = hash21_f((&param_209));
let _e1336 = ((((3.2f * _e1327) * _e746) * length(vec2<f32>(1f, ((_e1315 - -0.06f) / _e754)))) / _e754);
let _e1369 = given.uOwn[1i];
let _e1373 = tcSh;
param_210 = (abs((abs(((((_e1329 - _e1330) - 0.5f) - (0.4f * (_e1332 - 0.5f))) - (0.1f * sin(((_e1225 * (0.5f + _e1332)) + (_e1332 * 30f)))))) - (0.028f * _e1327))) - (0.0085f * _e1327));
param_211 = _e1336;
let _e1381 = tcIn_f((&param_210), (&param_211));
local_5 = (_e1321 * mix(vec3<f32>(1f, 1f, 1f), mix(_e1373, vec3<f32>(1f, 1f, 1f), vec3((0.25f - (0.25f * _e1249)))), vec3(((_e1381 * ((((smoothstep(-0.2f, 0.4f, sin(((_e1224 * 1.4375f) + (_e1332 * 40f)))) * step(0.2f, _e1332)) * (1f - smoothstep(1.3f, 2.6f, abs(_e1230)))) * clamp(((0.096f * _e1327) / _e1336), 0f, 1f)) * clamp((0.75f + _e1369), 0f, 1f))) * 0.85f))));
continue;
} else {
break;
}
continuing {
let _e1686 = local_5;
phi_7501_ = _e1686;
phi_7497_ = (_e1323 + 1i);
}
}
let _e1388 = (*p_6)[0u];
let _e1389 = (_e1388 + 0.9f);
let _e1390 = (_e1389 < 1f);
phi_6207_ = _e1390;
if _e1390 {
let _e1391 = (*p_6)[1u];
phi_6207_ = (_e1391 < 0f);
}
let _e1394 = phi_6207_;
let _e1697 = local_8;
phi_7499_ = _e1697;
if _e1394 {
let _e1691 = local_6;
phi_7503_ = _e1691;
phi_7498_ = 0i;
loop {
let _e1396 = phi_7503_;
let _e1398 = phi_7498_;
local_9 = _e1396;
if (_e1398 < 4i) {
let _e1400 = f32(_e1398);
let _e1401 = (*p_6)[1u];
let _e1410 = (*p_6)[0u];
let _e1416 = tcSh;
param_212 = (abs(((((_e1401 + 0.3f) + ((0.031f * _e1400) * (1f + (0.4f * _e1400)))) + (0.21f * _e1389)) + (0.006f * sin(((_e1410 * 17f) + _e1400))))) - ((0.011f + (0.002f * _e1400)) * (1f - smoothstep(-0.2f, (0.95f - (0.12f * _e1400)), _e1389))));
param_213 = (_e746 + (0.006f * max(_e1389, 0f)));
let _e1429 = tcIn_f((&param_212), (&param_213));
let _e1434 = tcFog;
local_7 = (_e1396 * mix(vec3<f32>(1f, 1f, 1f), _e1416, vec3((((0.75f * _e1429) * (1f - smoothstep(0.7f, 1f, _e1389))) * (1f - _e1434)))));
continue;
} else {
break;
}
continuing {
let _e1693 = local_7;
phi_7503_ = _e1693;
phi_7498_ = (_e1398 + 1i);
}
}
let _e1699 = local_9;
phi_7499_ = _e1699;
}
let _e1442 = phi_7499_;
param_214 = _e1442;
let _e1446 = (*p_6)[0u];
param_215 = _e1446;
param_216 = _e754;
param_217 = 1f;
param_218 = vec2<f32>((_e1230 * 65f), (_e1224 * 125f));
let _e1447 = tcLand_f((&param_214), (&param_215), (&param_216), (&param_217), (&param_218));
let _e1449 = given.uCue;
param_219 = (((_e752 - 0.75f) + (0.75f * _e1449)) * 9f);
let _e1455 = tcBell_f((&param_219));
let _e1457 = (_e1447 + ((vec3<f32>(0.16f, 0.12f, 0.06f) * _e1449) * _e1455));
let _e1459 = tcNight;
let _e1462 = tcMist;
let _e1467 = given.uSpace;
let _e1470 = tcFog;
let _e1476 = tcFog;
phi_7511_ = mix(_e1222, mix(mix(_e1457, (_e1457 * vec3<f32>(0.24f, 0.31f, 0.48f)), vec3(_e1459)), _e1462, vec3(((1f - exp((-(max((_e1223 - 1f), 0f)) * ((0.01f + (0.03f * _e1467)) + (0.3f * _e1470))))) * (0.8f + (0.2f * _e1476))))), vec3(smoothstep(-(_e746), _e746, _e752)));
}
let _e1487 = phi_7511_;
let _e1489 = q_7[0u];
let _e1491 = (abs(_e1489) < 0.2f);
phi_6358_ = _e1491;
if _e1491 {
let _e1493 = q_7[1u];
phi_6358_ = (abs(_e1493) < 0.11f);
}
let _e1497 = phi_6358_;
phi_7512_ = _e1487;
if _e1497 {
let _e1498 = q_7;
let _e1499 = (_e1498 - vec2<f32>(0.012f, 0.012f));
wi = _e1499;
param_220 = _e1487;
param_221 = ((_e1498 - vec2<f32>(0.02f, 0f)) * vec2<f32>(20f, 20f));
param_222 = 1f;
param_223 = 0.26f;
param_224 = 0.05f;
param_225 = 1f;
tcShadow_f((&param_220), (&param_221), (&param_222), (&param_223), (&param_224), (&param_225));
let _e1502 = param_220;
let _e1503 = q_7[0u];
let _e1508 = q_7[1u];
param_226 = _e1502;
param_227 = vec3<f32>(0.34f, 0.24f, 0.2f);
param_228 = max((abs((_e1503 - 0.017f)) - 0.0045f), (abs((_e1508 - 0.043f)) - 0.011f));
param_229 = 1f;
tcLay_f((&param_226), (&param_227), (&param_228), (&param_229));
let _e1513 = param_226;
let _e1514 = q_7[0u];
let _e1518 = q_7[0u];
let _e1521 = q_7[1u];
param_230 = _e1513;
param_231 = mix(vec3<f32>(0.42f, 0.27f, 0.2f), vec3<f32>(0.2f, 0.15f, 0.16f), vec3(smoothstep(-0.02f, 0f, _e1514)));
param_232 = max((abs(_e1518) - 0.03f), (abs((_e1521 - 0.009f)) - 0.015f));
param_233 = 1f;
tcLay_f((&param_230), (&param_231), (&param_232), (&param_233));
let _e1526 = param_230;
let _e1527 = q_7[0u];
let _e1533 = q_7[0u];
let _e1536 = q_7[1u];
let _e1539 = q_7[1u];
param_234 = _e1526;
param_235 = mix(vec3<f32>(0.45f, 0.2f, 0.15f), mix(vec3<f32>(0.98f, 0.94f, 0.88f), vec3<f32>(0.72f, 0.78f, 0.9f), vec3(step(0f, _e1527))), vec3(_e761));
param_236 = max((((abs(_e1533) * 0.62f) + _e1536) - 0.048f), (0.02f - _e1539));
param_237 = 1f;
tcLay_f((&param_234), (&param_235), (&param_236), (&param_237));
let _e1542 = param_234;
let _e1544 = wi[0u];
let _e1547 = wi[1u];
param_238 = (max(abs(_e1544), abs(_e1547)) - 0.005f);
param_239 = _e746;
let _e1551 = tcIn_f((&param_238), (&param_239));
let _e1553 = given.uMic;
let _e1554 = tcNight;
let _e1561 = dot(_e1499, _e1499);
let _e1566 = tcGlow;
tcGlow = (_e1566 + (0.5f * exp((_e1561 * -1400f))));
phi_7512_ = mix(_e1542, vec3<f32>(1f, 0.74f, 0.34f), vec3((_e1551 * (0.55f + (0.45f * max(_e1553, _e1554))))));
}
let _e1569 = phi_7512_;
phi_7513_ = _e1569;
if (_e752 > -0.03f) {
let _e1573 = tcFog;
param_240 = _e1569;
let _e1576 = (*p_6)[0u];
param_241 = _e1576;
param_242 = _e754;
param_243 = -0.06f;
param_244 = 0f;
param_245 = exp(((-0.16000001f / _e754) * _e1573));
tcLives_f((&param_240), (&param_241), (&param_242), (&param_243), (&param_244), (&param_245));
let _e1577 = param_240;
let _e1579 = given.uTravel;
let _e1582 = fract(((_e1579 * 0.021f) + 0.12f));
let _e1586 = mix(0.14f, 0.95f, (_e1582 * (0.6f + (0.4f * _e1582))));
let _e1588 = log((0.8f / _e1586));
let _e1589 = (_e1588 * 6.25f);
let _e1593 = (smoothstep(0f, 0.05f, _e1582) * (1f - smoothstep(0.9f, 0.98f, _e1582)));
let _e1594 = tcSize;
let _e1596 = ((_e1594 * 1.5f) * _e1586);
let _e1597 = (_e1225 - _e1589);
let _e1598 = tcSh;
let _e1600 = max(_e1597, 0f);
param_246 = (abs((abs(((_e1230 - 0.42f) - (0.2f * sin(((_e1224 * 3.4375f) + 0.4f))))) - 0.012f)) - 0.0045f);
param_247 = (_e746 / _e754);
let _e1617 = tcIn_f((&param_246), (&param_247));
let _e1622 = (*p_6)[0u];
param_248 = _e1589;
let _e1629 = tcWarp_f((&param_248));
let _e1634 = vec2<f32>(((_e1622 - -0.06f) - (((0.42f + (0.2f * sin(((_e1588 * 3.4375f) + 0.4f)))) - _e1629) * _e1586)), (_e1586 - _e754));
q_7 = _e1634;
param_249 = (_e1577 * mix(vec3<f32>(1f, 1f, 1f), _e1598, vec3((((smoothstep(0f, 0.3f, _e1597) * exp((_e1600 * -0.3f))) * _e1593) * _e1617))));
param_250 = _e1634;
param_251 = _e1596;
param_252 = 0.12f;
param_253 = -0.3f;
param_254 = 0f;
param_255 = 1f;
param_256 = vec3<f32>(0.15f, 0.14f, 0.2f);
param_257 = vec3<f32>(0.88f, 0.85f, 0.8f);
param_258 = _e1593;
tcOne_f((&param_249), (&param_250), (&param_251), (&param_252), (&param_253), (&param_254), (&param_255), (&param_256), (&param_257), (&param_258));
let _e1635 = param_249;
let _e1636 = q_7;
let _e1638 = (_e1636 / vec2(_e1596));
q_7 = _e1638;
let _e1639 = tcNight;
param_259 = _e1638;
param_260 = vec2<f32>(-0.62f, 0.16f);
param_261 = vec2<f32>(0.5f, 0.12f);
let _e1642 = tcSeg_f((&param_259), (&param_260), (&param_261));
let _e1644 = q_7;
param_262 = _e1644;
param_263 = vec2<f32>(-0.62f, 0.16f);
param_264 = vec2<f32>(-0.78f, 0.36f);
let _e1645 = tcSeg_f((&param_262), (&param_263), (&param_264));
param_265 = _e1635;
param_266 = (vec3<f32>(0.86f, 0.1f, 0.07f) * (1f + _e1639));
param_267 = (_e1596 * min((_e1642 - 0.1f), (_e1645 - 0.06f)));
param_268 = _e1593;
tcLay_f((&param_265), (&param_266), (&param_267), (&param_268));
let _e1649 = param_265;
phi_7513_ = _e1649;
}
let _e1651 = phi_7513_;
let _e1652 = tcMist;
let _e1653 = tcFog;
let _e1657 = (*p_6);
param_269 = _e1657;
let _e1658 = tcTree_f((&param_269));
let _e1661 = given.uOwn[7i];
param_270 = _e1651;
param_271 = mix(vec3<f32>(0.17f, 0.14f, 0.15f), _e1652, vec3((0.2f * _e1653)));
param_272 = (_e1658 + (0.45f * abs(_e1661)));
param_273 = 1f;
tcLay_f((&param_270), (&param_271), (&param_272), (&param_273));
let _e1665 = param_270;
return _e1665;
}
fn tcDuneY_f(x_8: ptr<function, f32>) -> f32 {
let _e617 = (*x_8);
let _e624 = (*x_8);
let _e628 = (*x_8);
return ((-0.53f + (0.47f * pow(clamp(((-0.2f - _e617) * 1.3513514f), 0f, 1f), 0.85f))) + ((0.012f * sin((_e624 * 23f))) * clamp((-0.3f - _e628), 0f, 1f)));
}
fn tcDuneX_f(x_9: ptr<function, f32>) -> f32 {
let _e617 = (*x_9);
let _e620 = given.uRes[0u];
let _e622 = tcPx;
return (_e617 - (0.7f * max(0f, (0.89f - ((0.5f * _e620) * _e622)))));
}
fn tcDune_f(col_7: ptr<function, vec3<f32>>, p_7: ptr<function, vec2<f32>>, sand: ptr<function, vec3<f32>>) {
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec3<f32>;
var param_278: vec3<f32>;
var param_279: f32;
var param_280: f32;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var param_286: f32;
var param_287: f32;
var phi_7460_: i32;
var phi_7465_: f32;
var phi_7464_: f32;
var phi_7463_: f32;
var phi_7462_: f32;
var phi_7461_: i32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
let _e634 = (*p_7)[0u];
param_274 = _e634;
let _e635 = tcDuneX_f((&param_274));
param_275 = _e635;
let _e636 = tcDuneY_f((&param_275));
let _e638 = (*p_7)[1u];
let _e639 = (_e636 - _e638);
if ((_e639 < -0.16f) || (_e635 > 0f)) {
return;
}
let _e643 = (*sand);
param_276 = vec2<f32>(((_e635 * 7f) + (_e639 * 4f)), (_e639 * 16f));
let _e653 = noise_f((&param_276));
let _e659 = (*col_7);
param_277 = _e659;
param_278 = ((_e643 * 1.1f) * ((1f - (0.3f * smoothstep(0f, 0.3f, _e639))) - (0.16f * smoothstep(0.4f, 0.75f, _e653))));
param_279 = -(_e639);
param_280 = 1f;
tcLay_f((&param_277), (&param_278), (&param_279), (&param_280));
let _e660 = param_277;
(*col_7) = _e660;
phi_7460_ = 0i;
loop {
let _e662 = phi_7460_;
if (_e662 < 6i) {
let _e664 = f32(_e662);
let _e666 = (92f - (7f * _e664));
let _e670 = given.uLow;
let _e674 = given.uTime;
phi_7465_ = 0f;
phi_7464_ = _e635;
phi_7463_ = 0f;
phi_7462_ = 0f;
phi_7461_ = 0i;
loop {
let _e684 = phi_7465_;
let _e686 = phi_7464_;
let _e688 = phi_7463_;
let _e690 = phi_7462_;
let _e692 = phi_7461_;
local_10 = _e690;
local_11 = _e690;
local_12 = _e688;
local_13 = _e690;
local_14 = _e686;
local_15 = _e684;
local_16 = _e690;
local_17 = _e684;
if (_e692 < 2i) {
let _e695 = floor((_e686 * _e666));
param_281 = vec2<f32>(_e695, (_e664 + 3f));
let _e698 = hash21_f((&param_281));
let _e703 = (((_e695 + 0.5f) + (0.5f * (_e698 - 0.5f))) / _e666);
let _e704 = (*p_7)[1u];
param_282 = _e703;
let _e705 = tcDuneY_f((&param_282));
let _e717 = ((((_e704 - _e705) + 0.015f) + (0.06f * _e664)) / ((0.08f + (0.016f * _e664)) * (0.35f + (0.8f * fract((_e698 * 7.7f))))));
local_18 = _e703;
local_19 = (_e635 - (((((-0.05f - (0.01f * _e664)) + ((0.025f * (0.4f + _e670)) * sin((((_e674 * 0.5f) + (_e664 * 1.3f)) + (_e635 * 5f))))) * _e717) * abs(_e717)) * (0.4f + _e698)));
local_20 = _e698;
local_21 = _e717;
continue;
} else {
break;
}
continuing {
let _e776 = local_18;
phi_7465_ = _e776;
let _e779 = local_19;
phi_7464_ = _e779;
let _e782 = local_20;
phi_7463_ = _e782;
let _e785 = local_21;
phi_7462_ = _e785;
phi_7461_ = (_e692 + 1i);
}
}
let _e726 = local_10;
let _e729 = local_11;
if ((_e726 < 0f) || (_e729 > 1f)) {
continue;
}
let _e734 = given.uKind[2i];
let _e736 = given.uTexture;
let _e741 = local_12;
let _e747 = local_13;
let _e752 = local_14;
let _e754 = local_15;
let _e758 = local_16;
let _e763 = local_17;
param_283 = vec2<f32>((_e763 * 11f), (_e664 * 2.3f));
let _e767 = noise_f((&param_283));
let _e770 = (*col_7);
param_284 = _e770;
param_285 = mix(vec3<f32>(0.24f, 0.25f, 0.15f), mix(vec3<f32>(0.74f, 0.67f, 0.42f), _e734, vec3((0.3f * _e736))), vec3((_e747 * (0.4f + (0.7f * fract((_e741 * 3.3f)))))));
param_286 = (abs((_e752 - _e754)) - (0.0026f * (1f - _e758)));
param_287 = (0.92f * smoothstep(0.36f, 0.5f, _e767));
tcLay_f((&param_284), (&param_285), (&param_286), (&param_287));
let _e771 = param_284;
(*col_7) = _e771;
continue;
} else {
break;
}
continuing {
phi_7460_ = (_e662 + 1i);
}
}
return;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e617 = (*a_1);
let _e618 = cos(_e617);
let _e619 = (*a_1);
let _e620 = sin(_e619);
return mat2x2<f32>(vec2<f32>(_e618, -(_e620)), vec2<f32>(_e620, _e618));
}
fn tcDiamond_f(col_8: ptr<function, vec3<f32>>, q_8: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, c_10: ptr<function, vec3<f32>>) {
var param_288: vec3<f32>;
var param_289: vec3<f32>;
var param_290: f32;
var param_291: f32;
let _e624 = (*c_10);
let _e626 = (*q_8)[0u];
let _e630 = (*q_8)[0u];
let _e634 = (*q_8)[1u];
let _e635 = (*r_1);
let _e640 = (*r_1);
let _e642 = (*q_8)[1u];
let _e646 = (*col_8);
param_288 = _e646;
param_289 = (_e624 * select(0.86f, 1f, (_e626 > 0f)));
param_290 = (0.6f * ((((abs(_e630) * 1.35f) + abs((_e634 + (0.18f * _e635)))) - _e640) - (0.22f * _e642)));
param_291 = 1f;
tcLay_f((&param_288), (&param_289), (&param_290), (&param_291));
let _e647 = param_288;
(*col_8) = _e647;
return;
}
fn tcKites_f(col_9: ptr<function, vec3<f32>>, p_8: ptr<function, vec2<f32>>, hy: ptr<function, f32>) {
var param_292: f32;
var param_293: f32;
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: vec3<f32>;
var param_298: vec3<f32>;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: vec3<f32>;
var param_303: vec2<f32>;
var param_304: f32;
var param_305: vec3<f32>;
var param_306: vec2<f32>;
var param_307: vec2<f32>;
var param_308: vec2<f32>;
var param_309: vec3<f32>;
var param_310: vec3<f32>;
var param_311: f32;
var param_312: f32;
var d_2: vec2<f32>;
var e_2: vec2<f32>;
var param_313: vec3<f32>;
var param_314: vec3<f32>;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: vec3<f32>;
var param_319: vec2<f32>;
var param_320: f32;
var param_321: vec3<f32>;
var phi_7468_: i32;
var phi_3351_: bool;
var phi_7469_: i32;
let _e652 = (*p_8)[1u];
let _e653 = (*hy);
if (_e652 > (_e653 - 0.3f)) {
phi_7468_ = 0i;
loop {
let _e657 = phi_7468_;
if (_e657 < 2i) {
let _e660 = (*p_8)[0u];
let _e665 = (ceil(((_e660 + 0.665f) * 10f)) + f32(_e657));
if ((_e665 < 0f) || (_e665 > 15f)) {
continue;
}
param_292 = (_e665 + 1.7f);
let _e670 = hash11_f((&param_292));
param_293 = ((_e665 * 3.1f) + 8f);
let _e673 = hash11_f((&param_293));
let _e676 = (0.085f + ((0.2f * _e673) * _e673));
let _e680 = given.uBands[i32(_e665)];
let _e686 = (*hy);
let _e688 = vec2<f32>(((-0.72f + (0.1f * _e665)) + (0.09f * (_e670 - 0.5f))), (_e686 - _e676));
let _e696 = given.uTime;
let _e704 = (_e688 + vec2<f32>((-0.02f - (0.05f * _e670)), (((0.03f + (0.06f * _e670)) + (0.15f * _e680)) + (0.003f * sin(((_e696 * 0.9f) + (_e665 * 2f)))))));
let _e705 = (*p_8);
param_294 = _e705;
param_295 = _e688;
param_296 = _e704;
let _e706 = tcSeg_f((&param_294), (&param_295), (&param_296));
let _e708 = (*col_9);
param_297 = _e708;
param_298 = vec3<f32>(0.3f, 0.3f, 0.3f);
param_299 = (_e706 - 0.0002f);
param_300 = 0.4f;
tcLay_f((&param_297), (&param_298), (&param_299), (&param_300));
let _e709 = param_297;
(*col_9) = _e709;
let _e710 = (*p_8);
param_301 = floor((_e665 * 0.25f));
let _e719 = kindColour_f((&param_301));
let _e725 = (*col_9);
param_302 = _e725;
param_303 = (_e710 - _e704);
param_304 = (0.006f + (0.026f * _e676));
param_305 = mix(mix(vec3<f32>(0.62f, 0.2f, 0.14f), vec3<f32>(0.16f, 0.24f, 0.36f), vec3(step(0.5f, _e673))), (_e719 * 0.9f), vec3((0.3f + (0.5f * _e680))));
tcDiamond_f((&param_302), (&param_303), (&param_304), (&param_305));
let _e726 = param_302;
(*col_9) = _e726;
continue;
} else {
break;
}
continuing {
phi_7468_ = (_e657 + 1i);
}
}
}
let _e729 = (*p_8)[0u];
let _e732 = (abs((_e729 - 0.2f)) > 0.3f);
phi_3351_ = _e732;
if !(_e732) {
let _e734 = (*p_8)[1u];
let _e735 = (*hy);
phi_3351_ = (_e734 < (_e735 - 0.45f));
}
let _e739 = phi_3351_;
if _e739 {
return;
}
let _e741 = tcTo[0u];
let _e742 = (*hy);
let _e744 = tcTo[1u];
let _e749 = given.uTime;
let _e754 = (*hy);
let _e761 = tcPull;
let _e764 = vec2<f32>((0.27f + (0.012f * sin((_e749 * 0.37f)))), (((_e754 - 0.16f) + (0.01f * sin(((_e749 * 0.53f) + 1f)))) + (0.02f * _e761)));
let _e765 = (*p_8);
let _e766 = (_e765 - _e764);
let _e767 = (*p_8);
param_306 = _e767;
param_307 = vec2<f32>(_e741, ((_e742 - _e744) + 0.01f));
param_308 = _e764;
let _e768 = tcSeg_f((&param_306), (&param_307), (&param_308));
let _e770 = (*col_9);
param_309 = _e770;
param_310 = vec3<f32>(0.2f, 0.2f, 0.2f);
param_311 = (_e768 - 0.0003f);
param_312 = 0.55f;
tcLay_f((&param_309), (&param_310), (&param_311), (&param_312));
let _e771 = param_309;
(*col_9) = _e771;
let _e772 = dot(_e766, _e766);
if (_e772 > 0.03f) {
return;
}
let _e774 = tcPull;
let _e776 = mix(-2.35f, 1.5707964f, smoothstep(0f, 1f, _e774));
let _e779 = vec2<f32>(cos(_e776), sin(_e776));
d_2 = _e779;
phi_7469_ = 1i;
loop {
let _e781 = phi_7469_;
if (_e781 < 9i) {
let _e783 = f32(_e781);
let _e789 = d_2[1u];
let _e792 = d_2[0u];
let _e795 = tcPull;
e_2 = abs(((_e766 - (_e779 * (0.03f + (0.0125f * _e783)))) - ((((vec2<f32>(-(_e789), _e792) * 0.0021f) * (1f - _e795)) * sin(((_e783 * 0.9f) - (_e749 * 1.1f)))) * _e783)));
let _e807 = e_2[0u];
let _e810 = e_2[1u];
let _e814 = (*col_9);
param_313 = _e814;
param_314 = vec3<f32>(0.76f, 0.14f, 0.1f);
param_315 = (((_e807 * 0.9f) + (_e810 * 1.4f)) - 0.0048f);
param_316 = 1f;
tcLay_f((&param_313), (&param_314), (&param_315), (&param_316));
let _e815 = param_313;
(*col_9) = _e815;
continue;
} else {
break;
}
continuing {
phi_7469_ = (_e781 + 1i);
}
}
param_317 = (-0.42f + (0.06f * sin((_e749 * 0.41f))));
let _e821 = rot_f((&param_317));
let _e823 = tcNight;
let _e826 = (*col_9);
param_318 = _e826;
param_319 = (_e821 * _e766);
param_320 = 0.036f;
param_321 = mix(vec3<f32>(1f, 0.995f, 0.97f), vec3<f32>(3.6f, 3f, 2.2f), vec3(_e823));
tcDiamond_f((&param_318), (&param_319), (&param_320), (&param_321));
let _e827 = param_318;
(*col_9) = _e827;
let _e833 = given.uCue;
let _e835 = (*col_9);
(*col_9) = (_e835 + ((vec3<f32>(0.2f, 0.19f, 0.16f) * exp((_e772 * -300f))) * _e833));
return;
}
fn tcBeach_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_322: vec3<f32>;
var param_323: vec3<f32>;
var param_324: vec3<f32>;
var w_1: vec2<f32>;
var param_325: f32;
var param_326: f32;
var param_327: vec2<f32>;
var param_328: vec3<f32>;
var param_329: vec3<f32>;
var param_330: vec3<f32>;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: vec3<f32>;
var param_335: vec3<f32>;
var param_336: vec3<f32>;
var param_337: vec2<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: vec3<f32>;
var param_342: f32;
var param_343: f32;
var param_344: vec3<f32>;
var param_345: f32;
var param_346: f32;
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var param_349: vec2<f32>;
var param_350: vec2<f32>;
var param_351: vec2<f32>;
var param_352: f32;
var param_353: vec2<f32>;
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: vec2<f32>;
var param_357: vec2<f32>;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: vec2<f32>;
var param_362: f32;
var param_363: vec2<f32>;
var param_364: vec2<f32>;
var param_365: vec3<f32>;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: vec2<f32>;
var param_370: vec3<f32>;
var param_371: vec3<f32>;
var param_372: vec3<f32>;
var param_373: vec2<f32>;
var param_374: vec2<f32>;
var param_375: vec3<f32>;
var param_376: vec3<f32>;
var param_377: f32;
var param_378: f32;
var param_379: vec3<f32>;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: vec3<f32>;
var param_386: vec2<f32>;
var param_387: vec3<f32>;
var param_388: vec3<f32>;
var param_389: vec2<f32>;
var param_390: f32;
var param_391: vec3<f32>;
var param_392: vec2<f32>;
var param_393: vec3<f32>;
var phi_3654_: bool;
var phi_7478_: f32;
var phi_7480_: vec3<f32>;
var phi_7471_: f32;
var phi_7472_: vec3<f32>;
var phi_7473_: vec3<f32>;
var phi_7474_: vec3<f32>;
var phi_7477_: vec3<f32>;
var phi_7475_: i32;
var phi_7476_: vec3<f32>;
var phi_7482_: vec3<f32>;
var phi_7481_: vec3<f32>;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
let _e692 = given.uOwn[4i];
let _e693 = (0.16f * _e692);
let _e694 = (0.3f + _e693);
let _e696 = (*p_9)[1u];
let _e697 = (_e694 - _e696);
let _e698 = tcPx;
let _e700 = given.uLoop;
let _e704 = (0.5f - (0.5f * cos((6.2831855f * _e700))));
let _e705 = max(_e697, 0.004f);
let _e706 = (0.8f / _e705);
let _e709 = given.uOwn[3i];
let _e717 = tcEve;
let _e723 = given.uOwn[7i];
let _e725 = clamp(-(_e723), 0f, 1f);
let _e726 = clamp(_e723, 0f, 1f);
let _e727 = abs(_e723);
let _e728 = tcEve;
let _e732 = vec3(_e725);
let _e734 = tcEve;
let _e740 = mix(mix((mix(mix(vec3<f32>(0.75f, 0.68f, 0.58f), vec3<f32>(0.2f, 0.2f, 0.215f), vec3(clamp(-(_e709), 0f, 1f))), vec3<f32>(0.9f, 0.74f, 0.66f), vec3(clamp(_e709, 0f, 1f))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.02f, 0.82f, 0.74f), vec3(_e717))), (vec3<f32>(0.86f, 0.89f, 0.92f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.02f, 0.82f, 0.78f), vec3(_e728))), _e732), (vec3<f32>(0.46f, 0.5f, 0.26f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.1f, 0.8f, 0.66f), vec3(_e734))), vec3((0.8f * _e726)));
let _e741 = tcClear;
param_322 = mix(vec3<f32>(0.5f, 0.51f, 0.58f), vec3<f32>(0.42f, 0.4f, 0.5f), vec3(_e741));
param_323 = vec3<f32>(0.5f, 0.44f, 0.52f);
param_324 = vec3<f32>(0.62f, 0.65f, 0.75f);
let _e744 = tcHour_f((&param_322), (&param_323), (&param_324));
let _e745 = tcFog;
tcSh = mix(_e744, vec3<f32>(0.82f, 0.82f, 0.82f), vec3((0.85f * _e745)));
tcTo = vec2<f32>(0.02f, 0.42f);
let _e750 = (*p_9)[0u];
let _e752 = vec2<f32>((_e750 * _e706), _e706);
w_1 = _e752;
let _e753 = (*p_9)[0u];
param_325 = _e753;
let _e754 = tcDuneX_f((&param_325));
let _e755 = (_e754 < 0f);
phi_3654_ = _e755;
if _e755 {
param_326 = _e754;
let _e756 = tcDuneY_f((&param_326));
let _e757 = (*p_9)[1u];
phi_3654_ = ((_e756 - _e757) > (2f * _e698));
}
let _e762 = phi_3654_;
if _e762 {
phi_7481_ = _e740;
} else {
if (_e697 < 0f) {
let _e764 = (*p_9)[0u];
let _e765 = -(_e697);
param_327 = vec2<f32>(_e764, _e765);
let _e767 = tcSky_f((&param_327));
let _e768 = (*p_9)[0u];
let _e773 = (*p_9)[0u];
param_328 = vec3<f32>(0.5f, 0.56f, 0.6f);
param_329 = vec3<f32>(0.5f, 0.36f, 0.42f);
param_330 = vec3<f32>(0.06f, 0.085f, 0.13f);
let _e777 = tcHour_f((&param_328), (&param_329), (&param_330));
param_331 = (_e765 - ((0.034f + (0.003f * sin((_e768 * 31f)))) * smoothstep(0.18f, 0.75f, -(_e773))));
param_332 = _e698;
let _e779 = tcIn_f((&param_331), (&param_332));
let _e782 = mix(_e767, _e777, vec3((0.8f * _e779)));
phi_7480_ = _e782;
if (_e727 > 0f) {
let _e784 = (*p_9)[0u];
let _e786 = (_e784 * mix(70f, 46f, _e726));
let _e787 = floor(_e786);
param_333 = (_e787 + 3f);
let _e789 = hash11_f((&param_333));
let _e804 = abs((fract(_e786) - 0.5f));
if (_e725 > 0f) {
phi_7478_ = (1f - ((_e804 * _e804) * 2.6f));
} else {
phi_7478_ = sqrt(max((1f - ((_e804 * _e804) * 4f)), 0f));
}
let _e815 = phi_7478_;
let _e818 = vec3(_e726);
param_334 = mix(vec3<f32>(0.5f, 0.52f, 0.56f), vec3<f32>(0.3f, 0.4f, 0.34f), _e818);
param_335 = vec3<f32>(0.46f, 0.3f, 0.34f);
param_336 = vec3<f32>(0.04f, 0.06f, 0.09f);
let _e820 = tcHour_f((&param_334), (&param_335), (&param_336));
let _e824 = (*p_9)[0u];
param_337 = vec2<f32>((_e824 * 9f), 1f);
let _e827 = noise_f((&param_337));
param_338 = min((_e765 - ((((0.01f + (((0.03f * _e789) * _e789) * (0.5f + (0.5f * sin((_e787 * 0.21f)))))) + ((0.012f * _e726) * _e789)) * _e727) * _e815)), ((_e765 - (0.006f * _e727)) - (0.004f * _e827)));
param_339 = _e698;
let _e831 = tcIn_f((&param_338), (&param_339));
let _e835 = (*p_9)[0u];
let _e837 = ((_e835 * 17f) + 0.3f);
param_340 = (floor(_e837) + 11f);
let _e840 = hash11_f((&param_340));
let _e841 = fract(_e837);
let _e843 = abs((_e841 - 0.5f));
let _e848 = vec2<f32>(((_e841 * 0.05882353f) - 0.03f), (-0.006f - _e697));
param_341 = vec3<f32>(0.62f, 0.4f, 0.32f);
let _e849 = tcDim_f((&param_341));
let _e850 = step(0.62f, _e840);
let _e851 = (_e727 * _e850);
param_342 = max(((_e843 * 0.05882353f) - 0.011f), (-0.011f - _e697));
param_343 = _e698;
let _e855 = tcIn_f((&param_342), (&param_343));
param_344 = mix(vec3<f32>(0.93f, 0.93f, 0.94f), vec3<f32>(0.45f, 0.22f, 0.16f), _e818);
let _e860 = tcDim_f((&param_344));
param_345 = max((((_e843 * 0.047058824f) - _e697) - 0.02f), (_e697 + 0.0105f));
param_346 = _e698;
let _e866 = tcIn_f((&param_345), (&param_346));
let _e872 = dot(_e848, _e848);
let _e877 = tcGlow;
tcGlow = (_e877 + (((_e850 * 0.6f) * _e727) * exp((_e872 * -30000f))));
phi_7480_ = mix(mix(mix(_e782, _e820, vec3(((0.85f * _e727) * _e831))), _e849, vec3((_e851 * _e855))), _e860, vec3((_e851 * _e866)));
}
let _e880 = phi_7480_;
let _e881 = tcMist;
let _e882 = tcFog;
phi_7482_ = mix(_e880, _e881, vec3(((_e882 * exp((_e697 * 5f))) * 0.95f)));
} else {
let _e890 = (1f - smoothstep(2.5f, 9f, _e706));
param_347 = ((_e752 * vec2<f32>(0.9f, 1.3f)) + vec2<f32>(3.1f, 3.1f));
let _e893 = noise_f((&param_347));
param_348 = ((_e752 * vec2<f32>(3.1f, 5f)) + vec2<f32>(8f, 8f));
let _e896 = noise_f((&param_348));
if (_e890 > 0f) {
param_349 = (_e752 * vec2<f32>(17f, 30f));
let _e899 = noise_f((&param_349));
phi_7471_ = _e899;
} else {
phi_7471_ = 0.5f;
}
let _e901 = phi_7471_;
let _e904 = ((_e893 * 0.68f) + (_e896 * 0.32f));
let _e908 = (_e901 - 0.5f);
let _e914 = given.uTexture;
let _e918 = w_1[1u];
let _e925 = w_1[0u];
let _e951 = w_1[0u];
let _e967 = given.uOwn[5i];
let _e969 = ((0.035f * _e704) + (0.17f * _e967));
param_350 = ((_e752 * vec2<f32>(1.6f, 4.4f)) + vec2<f32>(0f, 31f));
let _e975 = noise_f((&param_350));
let _e984 = (min((((((abs(((_e951 - ((0.62f + (0.95f * sin(((0.49600002f / _e705) + 0.15f)))) + (0.28f * sin(((1.24f / _e705) + 1f))))) + (0.5f * (_e896 - 0.5f)))) - 0.22f) - (0.07f * sin((2.48f / _e705)))) - (0.012f / _e705)) * 0.6f) - (0.5f * _e969)), ((((0.7f * _e975) + (0.3f * _e896)) - 0.31f) - _e969)) + ((0.035f * _e908) * _e890));
param_351 = ((_e752 * vec2<f32>(2.3f, 1.1f)) + vec2<f32>(((0.5f * _e896) + (0.1f * _e901)), 50f));
let _e991 = noise_f((&param_351));
let _e999 = (((abs((_e991 - 0.5f)) - 0.007f) - (0.05f * _e967)) + (0.08f * smoothstep(0.42f, 0.6f, _e904)));
let _e1000 = (0.0032000002f / _e705);
let _e1009 = (((1f - smoothstep((-0.005f - _e1000), (0.005f + _e1000), min(_e984, _e999))) * (1f - _e725)) * (1f - _e726));
param_352 = ((_e984 - 0.012f) * 100f);
let _e1020 = tcBell_f((&param_352));
let _e1025 = (((_e740 * ((0.86f + (0.26f * smoothstep(0.35f, 0.75f, _e904))) + ((0.1f * _e908) * _e890))) * (1f + ((((0.08f + (0.2f * _e914)) * (0.6f - abs(sin((((((_e918 * 34f) + (5f * _e896)) + (4f * _e893)) + (_e925 * 5f)) + (1.2f * _e901)))))) * (1f - smoothstep(1.3f, 3.4f, _e706))) * smoothstep(0.3f, 0.6f, _e904)))) * (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.76f, 0.77f, 0.8f), vec3(max((1f - smoothstep(0f, 0.16f, _e984)), (0.5f - (0.5f * smoothstep(0f, 0.03f, _e999)))))) * (1f - ((0.1f * _e1020) * _e890))));
phi_7472_ = _e1025;
if (_e725 > 0f) {
param_353 = ((_e752 * vec2<f32>(1.4f, 2.2f)) + vec2<f32>(20f, 20f));
let _e1032 = noise_f((&param_353));
param_354 = ((_e752 * vec2<f32>(3.7f, 5.3f)) + vec2<f32>(60f, 60f));
let _e1037 = noise_f((&param_354));
let _e1044 = ((_e752 * vec2<f32>(6f, 9f)) + vec2<f32>((2f * _e896), (2f * _e893)));
param_355 = _e1044;
let _e1045 = noise_f((&param_355));
param_356 = ((_e1044.yx * 1.3f) + vec2<f32>(30f, 30f));
let _e1053 = noise_f((&param_356));
let _e1060 = (*p_9)[0u];
param_357 = vec2<f32>(_e1060, (_e697 * 0.6f));
let _e1063 = tcSky_f((&param_357));
let _e1079 = tcEve;
let _e1094 = tcEve;
phi_7472_ = mix(_e1025, mix(mix(((mix(mix(vec3<f32>(0.42f, 0.57f, 0.64f), vec3<f32>(0.55f, 0.68f, 0.73f), vec3(_e896)), _e1063, vec3<f32>(0.42f, 0.42f, 0.42f)) * (0.86f + (0.22f * _e904))) + vec3((((0.1f + (0.16f * _e914)) * _e890) * (1f - smoothstep(0f, (0.07f + (0.016f / _e705)), min(abs((fract((_e1045 * 7f)) - 0.5f)), abs((fract((_e1053 * 6f)) - 0.5f)))))))), (vec3<f32>(0.9f, 0.95f, 0.97f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.02f, 0.8f, 0.74f), vec3(_e1079))), vec3(((0.75f * (1f - smoothstep(0.002f, (0.006f + _e1000), min(abs((_e1032 - 0.5f)), (abs((_e1037 - 0.5f)) + 0.004f))))) * (1f - smoothstep(3f, 8f, _e706))))), ((vec3<f32>(0.93f, 0.95f, 0.97f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.04f, 0.8f, 0.72f), vec3(_e1094))) * (0.9f + (0.14f * _e896))), vec3((smoothstep(0.46f, 0.62f, (_e904 + (0.06f * _e908))) * 0.9f))), _e732);
}
let _e1106 = phi_7472_;
phi_7473_ = _e1106;
if (_e726 > 0f) {
let _e1108 = w_1[0u];
let _e1110 = w_1[1u];
let _e1114 = ((((_e1108 * 0.92f) - (_e1110 * 0.16f)) + 0.4f) * 1.15f);
let _e1115 = floor(_e1114);
let _e1116 = fract(_e1114);
param_358 = (_e1115 + 7f);
let _e1118 = hash11_f((&param_358));
let _e1119 = w_1[1u];
let _e1128 = (*p_9)[0u];
let _e1135 = (((0.92f / _e705) * _e698) * ((1.2f + ((0.5f * abs(_e1128)) * _e706)) + (0.16000001f / _e705)));
let _e1156 = (0.5f + (0.5f * sin((_e1116 * 56.548668f))));
let _e1158 = (1f - smoothstep(0.03f, 0.12f, _e1135));
let _e1160 = ((_e1115 * 2f) + 20f);
param_359 = (_e1160 - (floor((_e1160 / 5f)) * 5f));
let _e1165 = kindColour_f((&param_359));
let _e1167 = w_1[1u];
param_360 = ((_e1115 * 1.7f) + floor(((_e1167 * 0.21f) + 0.63f)));
let _e1172 = hash11_f((&param_360));
let _e1175 = (_e1165 * (0.85f + (0.3f * _e1172)));
let _e1176 = (_e752 * vec2<f32>(62f, 40f));
param_361 = floor(_e1176);
let _e1184 = hash21_f((&param_361));
let _e1211 = tcEve;
phi_7473_ = mix(_e1106, ((mix(mix(mix(mix(vec3<f32>(0.24f, 0.32f, 0.14f), _e1175, vec3<f32>(0.62f, 0.62f, 0.62f)), mix(vec3<f32>(0.2f, 0.28f, 0.12f), ((_e1175 * 1.12f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(((_e1158 * (1f - smoothstep(0.3f, 0.46f, length((fract(_e1176) - vec2<f32>(0.5f, 0.5f)))))) * step(0.2f, _e1184)))), vec3((_e1158 * (0.35f + (0.5f * _e1156))))), vec3<f32>(0.27f, 0.34f, 0.15f), vec3(((_e1158 * 0.65f) * (1f - smoothstep(0.1f, 0.4f, _e1156))))), mix(vec3<f32>(0.72f, 0.66f, 0.5f), vec3<f32>(0.55f, 0.6f, 0.36f), vec3(step(0.5f, _e1118))), vec3(max((1f - smoothstep((0.06f + _e1135), (0.075f + (2f * _e1135)), min(_e1116, (1f - _e1116)))), (1f - smoothstep((0.035f + (0.0016000001f / _e705)), (0.05f + (0.0024f / _e705)), (abs((fract(((_e1119 * 0.21f) + 0.13f)) - 0.5f)) * 4.7619047f)))))) * (0.88f + (0.2f * _e893))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.05f, 0.78f, 0.68f), vec3(_e1211))), vec3(_e726));
}
let _e1218 = phi_7473_;
let _e1220 = tcNight;
let _e1222 = mix(_e1218, (_e1218 * vec3<f32>(0.22f, 0.28f, 0.4f)), vec3(_e1220));
let _e1223 = (*p_9)[0u];
param_362 = (((_e1223 - 0.62f) - (0.1f * _e697)) * 2.6f);
let _e1228 = tcBell_f((&param_362));
phi_7474_ = _e1222;
if (_e1009 > 0f) {
let _e1230 = w_1[0u];
let _e1232 = w_1[1u];
let _e1235 = given.uTime;
param_363 = vec2<f32>((_e1230 * 5f), ((_e1232 * 42f) - (_e1235 * 0.25f)));
let _e1239 = noise_f((&param_363));
let _e1241 = ((_e1239 - 0.5f) * _e890);
let _e1242 = (*p_9)[0u];
param_364 = (vec2<f32>(_e1242, (_e697 * 0.52f)) + vec2((0.015f * _e1241)));
let _e1248 = tcSky_f((&param_364));
let _e1255 = tcNight;
let _e1260 = given.uMic;
let _e1263 = given.uCue;
phi_7474_ = mix(_e1222, (((_e1248 * 0.95f) + vec3(((0.03f + (0.12f * _e914)) * _e1241))) + ((mix(vec3<f32>(0.14f, 0.11f, 0.06f), vec3<f32>(0.06f, 0.06f, 0.06f), vec3(_e1255)) * _e1228) * ((0.6f + _e1260) + (1.6f * _e1263)))), vec3((_e1009 * 0.94f)));
}
let _e1272 = phi_7474_;
param_365 = _e1272;
let _e1275 = (*p_9)[0u];
param_366 = _e1275;
param_367 = _e705;
param_368 = (1f - _e1009);
param_369 = (_e752 * vec2<f32>(65f, 110f));
let _e1276 = tcLand_f((&param_365), (&param_366), (&param_367), (&param_368), (&param_369));
let _e1277 = (*p_9)[0u];
let _e1285 = (*p_9)[0u];
let _e1295 = ((((((0.05f + (0.012f * sin(((_e1277 * 3.1f) + 0.6f)))) + (0.006f * _e704)) + (0.003f * sin((_e1285 * 23f)))) + (0.02f * clamp(_e967, 0f, 1f))) - _e697) - (0.2f * _e727));
phi_7476_ = _e1276;
if (_e1295 > -0.01f) {
let _e1297 = tcClear;
param_370 = mix(vec3<f32>(0.46f, 0.55f, 0.57f), vec3<f32>(0.22f, 0.47f, 0.58f), vec3(_e1297));
param_371 = vec3<f32>(0.4f, 0.37f, 0.46f);
param_372 = vec3<f32>(0.05f, 0.085f, 0.14f);
let _e1300 = tcHour_f((&param_370), (&param_371), (&param_372));
let _e1301 = (*p_9)[0u];
let _e1305 = given.uTime;
param_373 = vec2<f32>((_e1301 * 26f), ((_e697 * 420f) - (_e1305 * 0.2f)));
let _e1309 = noise_f((&param_373));
phi_7477_ = mix(_e1276, (_e1300 * (0.92f + (0.2f * _e1309))), vec3(smoothstep(-(_e698), _e698, _e1295)));
phi_7475_ = 0i;
loop {
let _e1318 = phi_7477_;
let _e1320 = phi_7475_;
local_23 = _e1318;
if (_e1320 < 3i) {
let _e1322 = f32(_e1320);
let _e1323 = (*p_9)[0u];
param_374 = vec2<f32>(((_e1323 * 7f) + (_e1322 * 5f)), (_e1305 * 0.04f));
let _e1329 = noise_f((&param_374));
param_375 = _e1318;
param_376 = vec3<f32>(0.96f, 0.95f, 0.91f);
param_377 = ((abs((((_e1295 - 0.002f) - (0.013f * _e1322)) - (0.0035f * _e1329))) - 0.0026f) + (0.0006f * _e1322));
param_378 = ((0.9f - (0.2f * _e1322)) * smoothstep(0.2f, 0.6f, (_e1329 + select(0f, 0.5f, (_e1320 == 0i)))));
tcLay_f((&param_375), (&param_376), (&param_377), (&param_378));
let _e1346 = param_375;
local_22 = _e1346;
continue;
} else {
break;
}
continuing {
let _e1396 = local_22;
phi_7477_ = _e1396;
phi_7475_ = (_e1320 + 1i);
}
}
let _e1400 = local_23;
phi_7476_ = _e1400;
}
let _e1349 = phi_7476_;
let _e1350 = tcMist;
let _e1353 = given.uSpace;
let _e1356 = tcFog;
let _e1362 = tcFog;
let _e1369 = tcFog;
param_379 = mix(_e1349, _e1350, vec3(((1f - exp(((-0.8f / _e705) * ((0.025f + (0.04f * _e1353)) + (0.35f * _e1356))))) * (0.8f + (0.2f * _e1362)))));
let _e1372 = (*p_9)[0u];
param_380 = _e1372;
param_381 = _e705;
param_382 = 0f;
param_383 = _e1009;
param_384 = exp(((-0.24000001f / _e705) * _e1369));
tcLives_f((&param_379), (&param_380), (&param_381), (&param_382), (&param_383), (&param_384));
let _e1373 = param_379;
phi_7482_ = _e1373;
}
let _e1375 = phi_7482_;
phi_7481_ = _e1375;
}
let _e1377 = phi_7481_;
let _e1378 = (*p_9);
param_385 = _e1377;
param_386 = (_e1378 - vec2<f32>(-0.2f, (_e693 + 0.22000001f)));
param_387 = vec3<f32>(0.97f, 0.97f, 0.95f);
tcBirds_f((&param_385), (&param_386), (&param_387));
let _e1382 = param_385;
param_388 = _e1382;
let _e1383 = (*p_9);
param_389 = _e1383;
param_390 = _e694;
tcKites_f((&param_388), (&param_389), (&param_390));
let _e1384 = param_388;
param_391 = _e1384;
let _e1385 = (*p_9);
param_392 = _e1385;
param_393 = _e740;
tcDune_f((&param_391), (&param_392), (&param_393));
let _e1386 = param_391;
return _e1386;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_394: vec3<f32>;
var param_395: vec3<f32>;
var param_396: vec3<f32>;
var param_397: vec2<f32>;
var param_398: vec2<f32>;
var phi_7514_: vec3<f32>;
let _e624 = given.uOwn[0i];
tcNight = clamp(-(_e624), 0f, 1f);
tcEve = clamp(_e624, 0f, 1f);
let _e630 = given.uOwn[2i];
tcFog = clamp(-(_e630), 0f, 1f);
tcClear = clamp(_e630, 0f, 1f);
let _e636 = given.uRes[1u];
tcPx = (1f / _e636);
tcGlow = 0f;
let _e639 = given.uHits;
tcHop = ((4f * _e639) * (1f - _e639));
let _e644 = given.uCue;
tcPull = ((4f * _e644) * (1f - _e644));
let _e650 = given.uOwn[4i];
tcSize = (0.04f * (1f - (0.32f * _e650)));
let _e655 = given.uVar;
let _e658 = tcEve;
tcShade = (mix(vec2<f32>(-1.35f, -0.8f), vec2<f32>(2.3f, -0.5f), vec2(_e655)) * (1f + (0.4f * _e658)));
let _e663 = given.uTime;
tcHitAt = vec2<f32>((0.22f + (0.12f * sin((_e663 * 0.05f)))), 0.42f);
param_394 = vec3<f32>(0.85f, 0.855f, 0.855f);
param_395 = vec3<f32>(0.93f, 0.71f, 0.57f);
param_396 = vec3<f32>(0.12f, 0.155f, 0.23f);
let _e669 = tcHour_f((&param_394), (&param_395), (&param_396));
tcMist = _e669;
if (_e655 < 0.5f) {
let _e671 = (*p_10);
param_397 = _e671;
let _e672 = tcBeach_f((&param_397));
phi_7514_ = _e672;
} else {
let _e673 = (*p_10);
param_398 = _e673;
let _e674 = tcHill_f((&param_398));
phi_7514_ = _e674;
}
let _e676 = phi_7514_;
let _e677 = tcGlow;
let _e679 = tcNight;
let _e683 = given.uTone;
return clamp(mix(vec3<f32>(0.5f, 0.5f, 0.5f), (_e676 + ((vec3<f32>(1f, 0.62f, 0.25f) * _e677) * _e679)), vec3((0.94f + (0.12f * _e683)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_399: f32;
var phi_7515_: f32;
let _e620 = given.uStand[0u];
param_399 = _e620;
let _e621 = rot_f((&param_399));
let _e622 = (*p_11);
(*p_11) = (_e621 * _e622);
let _e626 = given.uBend[0u];
if (_e626 > 1.5f) {
let _e628 = (6.2831855f / _e626);
let _e629 = (*p_11);
let _e630 = length(_e629);
if (_e630 > 0.00001f) {
let _e633 = (*p_11)[1u];
let _e635 = (*p_11)[0u];
phi_7515_ = atan2(_e633, _e635);
} else {
phi_7515_ = 0f;
}
let _e638 = phi_7515_;
let _e645 = abs(((_e638 - (floor((_e638 / _e628)) * _e628)) - (3.1415927f / _e626)));
(*p_11) = (vec2<f32>(cos(_e645), sin(_e645)) * _e630);
}
let _e652 = given.uBend[1u];
let _e654 = (*p_11);
let _e655 = (*p_11);
let _e660 = (*p_11);
(*p_11) = (_e660 * max(0.2f, (1f + ((0.55f * _e652) * dot(_e654, _e655)))));
let _e664 = given.uBend[2u];
let _e667 = (*p_11)[1u];
let _e670 = given.uTime;
let _e674 = (*p_11)[1u];
let _e682 = (*p_11)[0u];
let _e687 = (*p_11)[0u];
let _e696 = (*p_11);
(*p_11) = (_e696 + (vec2<f32>((sin(((_e667 * 9f) + (_e670 * 0.53f))) + (0.6f * sin(((_e674 * 21f) - (_e670 * 0.71f))))), (sin(((_e682 * 8f) - (_e670 * 0.47f))) + (0.6f * sin(((_e687 * 19f) + (_e670 * 0.67f)))))) * (0.02f * _e664)));
let _e698 = (*p_11);
let _e701 = given.uStand[3u];
let _e705 = given.uStand;
return ((_e698 / vec2(_e701)) + _e705.yz);
}
fn main_1() {
var param_400: vec2<f32>;
var param_401: vec2<f32>;
var param_402: vec3<f32>;
var param_403: vec2<f32>;
var param_404: vec3<f32>;
var param_405: f32;
var param_406: vec3<f32>;
var param_407: vec2<f32>;
var phi_7362_: vec2<f32>;
var phi_7363_: vec3<f32>;
let _e625 = gl_FragCoord_1[0u];
let _e628 = given.uRes[1u];
let _e630 = gl_FragCoord_1[1u];
let _e632 = gl_FragCoord_1;
let _e637 = vec4<f32>(_e625, (_e628 - _e630), _e632.z, _e632.w).xy;
let _e639 = given.uRes;
let _e643 = ((_e637 - (_e639 * 0.5f)) / vec2(_e628));
let _e645 = given.uSize;
let _e648 = (_e643 / vec2((0.5f + _e645)));
let _e650 = given.uWorld;
let _e651 = (_e650 > 0.5f);
phi_7362_ = _e648;
if _e651 {
param_400 = _e648;
let _e652 = worldStand_f((&param_400));
phi_7362_ = _e652;
}
let _e654 = phi_7362_;
param_401 = _e654;
let _e655 = render_f((&param_401));
let _e656 = max(_e655, vec3<f32>(0f, 0f, 0f));
phi_7363_ = _e656;
if _e651 {
param_402 = _e656;
param_403 = _e643;
let _e657 = worldColour_f((&param_402), (&param_403));
phi_7363_ = _e657;
}
let _e659 = phi_7363_;
param_404 = _e659;
let _e661 = given.uHue;
param_405 = _e661;
let _e662 = hueShift_f((&param_404), (&param_405));
param_406 = _e662;
let _e663 = grade_f((&param_406));
let _e665 = given.uTime;
param_407 = (_e637 + vec2((fract(_e665) * 91.7f)));
let _e670 = hash21_f((&param_407));
let _e675 = clamp((_e663 + vec3(((_e670 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e675.x, _e675.y, _e675.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
