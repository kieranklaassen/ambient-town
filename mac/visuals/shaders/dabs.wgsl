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
var<private> dqL1_: vec3<f32>;
var<private> dqL2_: vec3<f32>;
var<private> dqS1_: vec3<f32>;
var<private> dqS2_: vec3<f32>;
var<private> dqK: vec3<f32>;
var<private> dqOdd: f32;
var<private> dqLit: f32;
var<private> dqDye: vec3<f32>;
var<private> dqAmt: f32;
var<private> dqGlow: f32;
var<private> dqHaze: f32;
var<private> dqEd: f32;
var<private> dqSh: f32;
var<private> dqWarm: f32;
var<private> dqHit: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e641 = (*p);
(*p) = fract((_e641 * vec2<f32>(105.354f, 406.228f)));
let _e644 = (*p);
let _e645 = (*p);
let _e648 = (*p);
(*p) = (_e648 + vec2(dot(_e644, (_e645 + vec2<f32>(47.04f, 47.04f)))));
let _e652 = (*p)[0u];
let _e654 = (*p)[1u];
return fract((_e652 * _e654));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e641 = (*c);
let _e649 = (*c)[2u];
let _e653 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e641.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e653)) * _e649);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e643 = (*c_1);
let _e648 = (*c_1);
let _e654 = (*c_1)[2u];
let _e656 = (*c_1)[1u];
let _e659 = mix(vec4<f32>(_e643.z, _e643.y, -1f, 0.6666667f), vec4<f32>(_e648.y, _e648.z, 0f, -0.33333334f), vec4(step(_e654, _e656)));
q = _e659;
let _e662 = (*c_1)[0u];
let _e667 = (*c_1)[0u];
let _e672 = q[0u];
let _e673 = (*c_1)[0u];
r = mix(vec4<f32>(_e659.x, _e659.y, _e659.w, _e662), vec4<f32>(_e667, _e659.y, _e659.z, _e659.x), vec4(step(_e672, _e673)));
let _e678 = r[0u];
let _e680 = r[3u];
let _e682 = r[1u];
let _e684 = (_e678 - min(_e680, _e682));
let _e686 = r[2u];
let _e687 = r[3u];
let _e688 = r[1u];
let _e695 = r[0u];
let _e698 = r[0u];
return vec3<f32>(abs((_e686 + ((_e687 - _e688) / ((6f * _e684) + 0.000001f)))), (_e684 / (_e695 + 0.000001f)), _e698);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5258_: bool;
let _e645 = given.uCalm;
let _e646 = (_e645 <= 0f);
phi_5258_ = _e646;
if _e646 {
let _e648 = given.uPull;
phi_5258_ = (_e648 <= 0f);
}
let _e651 = phi_5258_;
if _e651 {
let _e652 = (*c_2);
return _e652;
}
let _e653 = (*c_2);
param = _e653;
let _e654 = gradeToHsv_f((&param));
h = _e654;
let _e656 = given.uArcMid;
let _e658 = given.uArcWide;
let _e660 = h[0u];
let _e668 = h[1u];
let _e671 = h[2u];
param_1 = vec3<f32>(fract((_e656 + (_e658 * sin((6.2831855f * (_e660 - 0.32f)))))), (_e668 * 0.9f), _e671);
let _e673 = gradeToRgb_f((&param_1));
let _e674 = (*c_2);
let _e676 = given.uPull;
(*c_2) = mix(_e674, _e673, vec3(_e676));
let _e679 = (*c_2);
let _e681 = (*c_2);
(*c_2) = mix(_e681, vec3(dot(_e679, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e645));
let _e685 = min(_e645, 0.5f);
let _e686 = (*c_2);
return ((_e686 * (1f - (0.2f * _e685))) + vec3((0.024f * _e685)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e642 = (*turn);
let _e643 = (_e642 * 6.2831855f);
let _e644 = cos(_e643);
let _e645 = (*c_3);
let _e647 = (*c_3);
let _e652 = (*c_3);
return (((_e645 * _e644) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e647) * sin(_e643))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e652)) * (1f - _e644)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e641 = (*c_4);
return dot(_e641, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5670_: f32;
var phi_5671_: vec3<f32>;
var phi_5672_: f32;
let _e645 = (*c_5);
let _e649 = given.uTouch[0u];
(*c_5) = (min(_e645, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e649)));
let _e653 = (*c_5);
let _e656 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e653, vec3((1f + (select(1.1f, 0.7f, (_e656 < 0f)) * _e656)))), vec3<f32>(0f, 0f, 0f));
let _e664 = (*c_5);
param_2 = _e664;
let _e665 = worldLight_f((&param_2));
let _e668 = given.uTouch[3u];
phi_5670_ = _e665;
if (_e668 > 0f) {
let _e670 = (*c_5);
(*c_5) = max((_e670 + vec3((_e668 * (1f - (2f * min(_e665, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e678 = (*c_5);
param_3 = _e678;
let _e679 = worldLight_f((&param_3));
phi_5670_ = _e679;
}
let _e681 = phi_5670_;
let _e683 = given.uToned;
if (_e683 > 0f) {
let _e685 = clamp(_e681, 0f, 1f);
if (_e685 < 0.5f) {
let _e689 = given.uTones[0i];
let _e692 = given.uTones[1i];
phi_5671_ = mix(_e689, _e692, vec3(smoothstep(0f, 0.5f, _e685)));
} else {
let _e698 = given.uTones[1i];
let _e701 = given.uTones[2i];
phi_5671_ = mix(_e698, _e701, vec3(smoothstep(0.5f, 1f, _e685)));
}
let _e706 = phi_5671_;
let _e707 = (*c_5);
(*c_5) = mix(_e707, _e706, vec3(_e683));
}
let _e710 = (*c_5);
param_4 = _e710;
let _e711 = worldLight_f((&param_4));
let _e713 = (*c_5);
let _e716 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e711), _e713, vec3((1f + (select(1.2f, 1f, (_e716 < 0f)) * _e716)))), vec3<f32>(0f, 0f, 0f));
let _e726 = given.uMist[3u];
if (_e726 > 0f) {
let _e729 = (*p_1)[1u];
let _e731 = clamp((0.5f + _e729), 0f, 1f);
let _e733 = given.uMistFrom;
if (_e733 < 0f) {
phi_5672_ = mix(1f, (1f - _e731), -(_e733));
} else {
phi_5672_ = mix(1f, _e731, _e733);
}
let _e740 = phi_5672_;
let _e741 = (*c_5);
let _e743 = given.uMist;
(*c_5) = mix(_e741, _e743.xyz, vec3(clamp((_e726 * mix(1f, (1.4f * _e740), abs(_e733))), 0f, 1f)));
}
let _e752 = (*c_5);
let _e754 = given.uEdge;
let _e755 = (*p_1);
return (_e752 * (1f - (_e754 * smoothstep(0.3f, 1.05f, length((_e755 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e641 = (*n);
return fract((sin((_e641 * 127.1f)) * 43758.547f));
}
fn dqRow_f(p_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, sag: ptr<function, f32>, gap: ptr<function, f32>, half: ptr<function, vec2<f32>>) -> vec2<f32> {
var dir: vec2<f32>;
var param_5: f32;
let _e648 = (*b);
let _e649 = (*a);
let _e650 = (_e648 - _e649);
let _e651 = length(_e650);
let _e653 = (_e650 / vec2(_e651));
dir = _e653;
let _e654 = (*gap);
let _e656 = floor((_e651 / _e654));
let _e657 = (*p_2);
let _e658 = (*a);
let _e661 = (*gap);
let _e664 = clamp(floor((dot((_e657 - _e658), _e653) / _e661)), 0f, _e656);
let _e665 = (_e664 / _e656);
let _e666 = (*p_2);
let _e667 = (*a);
let _e671 = (*gap);
let _e673 = ((_e666 - _e667) - ((_e653 * (_e664 + 0.5f)) * _e671));
let _e675 = (*a)[0u];
param_5 = (_e664 + (_e675 * 31f));
let _e678 = hash11_f((&param_5));
let _e681 = dir[1u];
let _e684 = dir[0u];
let _e687 = (*sag);
let _e694 = (*half);
let _e698 = (vec2<f32>(dot(_e673, _e653), (dot(_e673, vec2<f32>(-(_e681), _e684)) + (((_e687 * 4f) * _e665) * (1f - _e665)))) / (_e694 * (0.75f + (0.4f * _e678))));
let _e703 = (*half)[0u];
let _e705 = (*half)[1u];
let _e710 = given.uRes[1u];
return vec2<f32>(clamp((0.5f + ((((1f - dot(_e698, _e698)) * 0.5f) * min(_e703, _e705)) * _e710)), 0f, 1f), _e678);
}
fn dqFall_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e643 = (*b_1);
let _e644 = (*a_1);
let _e645 = (*x);
return (1f - smoothstep(_e643, _e644, _e645));
}
fn dqLum_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e641 = (*c_6);
return dot(_e641, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn dqPaint_f(c_7: ptr<function, vec2<f32>>, h1_: ptr<function, f32>, h2_: ptr<function, f32>) -> vec3<f32> {
var param_6: vec3<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var d: vec2<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var phi_5460_: vec3<f32>;
var phi_5461_: vec3<f32>;
var phi_5463_: vec3<f32>;
var phi_5464_: vec3<f32>;
var phi_5465_: vec2<f32>;
var phi_3586_: bool;
var phi_5471_: f32;
var phi_5472_: vec3<f32>;
var phi_5475_: vec3<f32>;
var phi_5476_: vec3<f32>;
var phi_5478_: vec3<f32>;
var phi_5477_: vec3<f32>;
let _e652 = (*h1_);
let _e654 = fract((_e652 * 131.7f));
let _e655 = (*h1_);
let _e657 = fract((_e655 * 717.3f));
let _e658 = (*h1_);
let _e660 = fract((_e658 * 311.9f));
let _e662 = (*c_7)[0u];
let _e664 = (*c_7)[1u];
let _e668 = given.uCue;
let _e671 = ((_e662 + (0.3f * _e664)) - mix(-0.6f, 0.8f, (1f - _e668)));
let _e675 = clamp((1f - ((_e671 * _e671) * 5f)), 0f, 1f);
let _e677 = (_e675 * (_e675 * _e668));
let _e678 = dqLit;
let _e679 = dqWarm;
let _e682 = given.uTime;
let _e694 = dqS1_;
let _e695 = dqS2_;
let _e699 = dqL1_;
let _e700 = dqL2_;
let _e708 = (*h2_);
let _e711 = dqOdd;
phi_5460_ = mix(select(_e695, _e694, vec3((_e657 < 0.5f))), select(_e700, _e699, vec3((_e654 < 0.6f))), vec3(smoothstep((_e660 - 0.07f), (_e660 + 0.07f), (((_e678 + _e679) + (0.05f * sin(((_e682 * (0.2f + (0.25f * _e654))) + (_e657 * 6.2831855f))))) + (0.7f * _e677)))));
if (fract((_e708 * 91.7f)) < _e711) {
let _e713 = dqK;
let _e715 = given.uKeys;
phi_5460_ = mix(_e713, vec3<f32>(1f, 0.93f, 0.74f), vec3((0.75f * _e715)));
}
let _e720 = phi_5460_;
let _e721 = (*h2_);
let _e725 = (_e720 * (0.97f + (0.07f * (_e721 - 0.5f))));
let _e728 = given.uOwn[2i];
phi_5464_ = _e725;
if (_e728 > 0f) {
param_6 = _e725;
let _e730 = dqLum_f((&param_6));
let _e733 = clamp(((_e730 * 1.15f) - 0.08f), 0f, 1f);
let _e734 = (*h2_);
let _e737 = dqOdd;
if (fract((_e734 * 91.7f)) < _e737) {
let _e739 = dqDye;
let _e742 = given.uKind[4i];
phi_5461_ = mix(_e739, _e742, vec3<f32>(0.6f, 0.6f, 0.6f));
} else {
let _e744 = dqDye;
phi_5461_ = ((_e744 * (0.9f + (0.2f * _e657))) + ((vec3<f32>(_e654, _e657, _e660) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.05f));
}
let _e753 = phi_5461_;
if (_e733 < 0.5f) {
phi_5463_ = mix(((_e753 * _e753) * 0.3f), _e753, vec3((_e733 * 2f)));
} else {
phi_5463_ = mix(_e753, vec3<f32>(0.97f, 0.94f, 0.88f), vec3((((_e733 * 2f) - 1f) * 0.8f)));
}
let _e766 = phi_5463_;
phi_5464_ = mix(_e725, clamp(_e766, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e728));
}
let _e771 = phi_5464_;
param_7 = _e771;
let _e772 = dqLum_f((&param_7));
let _e773 = dqAmt;
let _e775 = given.uEnergy;
let _e779 = (*h1_);
let _e784 = smoothstep(0f, 0.25f, ((_e773 * (0.2f + (0.42f * _e775))) - (fract((_e779 * 991.3f)) * 0.95f)));
let _e785 = dqDye;
let _e787 = dqDye;
param_8 = _e787;
let _e788 = dqLum_f((&param_8));
let _e801 = mix(_e771, clamp(mix(((_e785 * _e772) / vec3(max(_e788, 0.05f))), vec3(_e772), vec3((max(0f, (_e772 - 0.6f)) * 0.9f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3((0.75f * _e784)));
let _e804 = given.uOwn[3i];
phi_5475_ = _e801;
if (_e804 > 0f) {
let _e807 = given.uVar;
let _e808 = (_e807 < 0.5f);
if _e808 {
let _e809 = (*c_7);
phi_5465_ = (_e809 - vec2<f32>(-0.19f, 0.243f));
} else {
let _e811 = (*c_7);
phi_5465_ = (_e811 - vec2<f32>(0.24f, -0.03f));
}
let _e814 = phi_5465_;
d = _e814;
let _e815 = length(_e814);
let _e816 = -(_e815);
let _e824 = (exp((_e816 * select(7f, 9f, _e808))) * (0.75f + (0.25f * cos((_e815 * 90f)))));
phi_3586_ = _e808;
if _e808 {
let _e825 = (*c_7)[1u];
phi_3586_ = (_e825 < 0.09f);
}
let _e828 = phi_3586_;
phi_5471_ = _e824;
if _e828 {
let _e830 = d[0u];
let _e831 = abs(_e830);
let _e834 = (*c_7)[1u];
let _e841 = (*c_7)[1u];
phi_5471_ = max(_e824, ((0.75f * exp(((_e831 * -26f) / (1f + (4f * (0.09f - _e834)))))) * exp(((_e841 - 0.09f) * 3f))));
}
let _e848 = phi_5471_;
param_9 = _e801;
let _e849 = dqLum_f((&param_9));
let _e857 = dqHaze;
phi_5472_ = (((mix(_e801, vec3(_e849), vec3<f32>(0.35f, 0.35f, 0.35f)) * vec3<f32>(0.24f, 0.3f, 0.46f)) + vec3<f32>(0.012f, 0.02f, 0.05f)) + (vec3<f32>(0.5f, 0.7f, 1f) * (0.06f * _e654)));
if ((_e857 > 0.78f) && (_e657 > 0.988f)) {
phi_5472_ = (vec3<f32>(0.7f, 0.74f, 0.8f) * (0.5f + _e654));
}
let _e864 = phi_5472_;
let _e865 = (_e660 * 0.55f);
let _e868 = given.uPhrase;
let _e875 = given.uKind[3i];
let _e888 = dqGlow;
phi_5475_ = mix(_e801, mix(mix(_e864, (mix(vec3<f32>(1f, 0.8f, 0.46f), _e875, vec3<f32>(0.35f, 0.35f, 0.35f)) * ((0.35f + (0.75f * _e849)) + (0.7f * exp(((_e816 * _e815) * 160f))))), vec3((smoothstep(_e865, (_e865 + 0.12f), (_e848 * (0.8f + (0.4f * _e868)))) * 0.85f))), _e801, vec3(clamp(_e888, 0f, 1f))), vec3(_e804));
}
let _e895 = phi_5475_;
phi_5476_ = _e895;
if (_e804 < 0f) {
let _e903 = given.uKind[1i];
let _e908 = dqHaze;
phi_5476_ = mix(_e895, ((vec3<f32>(0.88f, 0.87f, 0.85f) + vec3((0.07f * (_e657 - 0.5f)))) * mix(vec3<f32>(1f, 1f, 1f), (_e903 + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3<f32>(0.35f, 0.35f, 0.35f))), vec3((-(_e804) * min(((_e908 * 1.1f) + 0.18f), 0.95f))));
}
let _e916 = phi_5476_;
phi_5478_ = _e916;
if (_e728 < 0f) {
param_10 = _e916;
let _e918 = dqLum_f((&param_10));
let _e919 = dqDye;
let _e925 = (_e660 * 0.8f);
let _e929 = dqAmt;
phi_5478_ = mix(_e916, mix(vec3<f32>(0.93f, 0.885f, 0.79f), mix(vec3<f32>(0.1f, 0.09f, 0.11f), (_e919 * 0.45f), vec3((0.4f + (0.5f * _e784)))), vec3(smoothstep((_e925 + 0.1f), (_e925 + 0.2f), ((1f - _e918) + (0.22f * _e929))))), vec3(-(_e728)));
}
let _e939 = phi_5478_;
let _e940 = (*h2_);
phi_5477_ = _e939;
if (_e940 > 1.5f) {
let _e944 = given.uKind[4i];
phi_5477_ = ((mix(vec3<f32>(0.99f, 0.98f, 0.96f), _e944, vec3<f32>(0.5f, 0.5f, 0.5f)) * mix(1f, 0.75f, max(_e804, 0f))) * (0.9f + (0.1f * _e654)));
}
let _e953 = phi_5477_;
let _e954 = (*c_7);
let _e955 = dqHit;
let _e956 = (_e954 - _e955);
let _e958 = given.uHits;
param_11 = 0.036f;
param_12 = 0.004f;
param_13 = dot(_e956, _e956);
let _e960 = dqFall_f((&param_11), (&param_12), (&param_13));
let _e968 = given.uKind[4i];
return mix(_e953, mix(vec3<f32>(1f, 0.97f, 0.9f), _e968, vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(clamp((((_e958 * _e960) * smoothstep(0.2f, 0.5f, _e657)) + (0.12f * _e677)), 0f, 1f)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
let _e646 = (*p_3);
let _e647 = floor(_e646);
let _e648 = (*p_3);
let _e649 = fract(_e648);
f = ((_e649 * _e649) * (vec2<f32>(3f, 3f) - (_e649 * 2f)));
param_14 = _e647;
let _e654 = hash21_f((&param_14));
param_15 = (_e647 + vec2<f32>(1f, 0f));
let _e656 = hash21_f((&param_15));
let _e658 = f[0u];
param_16 = (_e647 + vec2<f32>(0f, 1f));
let _e661 = hash21_f((&param_16));
param_17 = (_e647 + vec2<f32>(1f, 1f));
let _e663 = hash21_f((&param_17));
let _e664 = f[0u];
let _e667 = f[1u];
return mix(mix(_e654, _e656, _e658), mix(_e661, _e663, _e664), _e667);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_376_: bool;
var phi_383_: bool;
var phi_390_: bool;
let _e642 = (*uv)[0u];
let _e643 = (_e642 < 0f);
phi_376_ = _e643;
if !(_e643) {
let _e645 = (*uv)[0u];
phi_376_ = (_e645 > 1f);
}
let _e648 = phi_376_;
phi_383_ = _e648;
if !(_e648) {
let _e651 = (*uv)[1u];
phi_383_ = (_e651 < 0f);
}
let _e654 = phi_383_;
phi_390_ = _e654;
if !(_e654) {
let _e657 = (*uv)[1u];
phi_390_ = (_e657 > 1f);
}
let _e660 = phi_390_;
if _e660 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e661 = (*uv);
let _e662 = textureSample(uMapT, uMapS, _e661);
return _e662;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e641 = (*a_2);
let _e642 = cos(_e641);
let _e643 = (*a_2);
let _e644 = sin(_e643);
return mat2x2<f32>(vec2<f32>(_e642, -(_e644)), vec2<f32>(_e644, _e642));
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_18: vec2<f32>;
var param_19: f32;
var phi_5431_: f32;
var phi_5430_: f32;
var phi_5429_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5431_ = 0.5f;
phi_5430_ = 0f;
phi_5429_ = 0i;
loop {
let _e644 = phi_5431_;
let _e646 = phi_5430_;
let _e648 = phi_5429_;
local = _e646;
if (_e648 < 5i) {
let _e650 = (*p_4);
param_18 = _e650;
let _e651 = noise_f((&param_18));
param_19 = 0.5f;
let _e654 = rot_f((&param_19));
let _e655 = (*p_4);
(*p_4) = (((_e654 * _e655) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e644 * 0.5f);
local_2 = (_e646 + (_e644 * _e651));
continue;
} else {
break;
}
continuing {
let _e665 = local_1;
phi_5431_ = _e665;
let _e668 = local_2;
phi_5430_ = _e668;
phi_5429_ = (_e648 + 1i);
}
}
let _e662 = local;
return _e662;
}
fn dqBy_f(dye: ptr<function, vec3<f32>>, amt: ptr<function, f32>) {
let _e642 = (*dye);
dqDye = _e642;
let _e643 = (*amt);
dqAmt = _e643;
dqGlow = 0f;
return;
}
fn dqSet_f(l1_: ptr<function, vec3<f32>>, l2_: ptr<function, vec3<f32>>, s1_: ptr<function, vec3<f32>>, s2_: ptr<function, vec3<f32>>, k: ptr<function, vec3<f32>>, odd: ptr<function, f32>, lit: ptr<function, f32>) {
let _e647 = (*l1_);
dqL1_ = _e647;
let _e648 = (*l2_);
dqL2_ = _e648;
let _e649 = (*s1_);
dqS1_ = _e649;
let _e650 = (*s2_);
dqS2_ = _e650;
let _e651 = (*k);
dqK = _e651;
let _e652 = (*odd);
dqOdd = _e652;
let _e653 = (*lit);
dqLit = _e653;
return;
}
fn dqSky_f(d_1: ptr<function, vec2<f32>>, up: ptr<function, f32>) {
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: f32;
var param_26: f32;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
dqHaze = 0.8f;
let _e655 = given.uOwn[7i];
if (_e655 > 0f) {
let _e657 = (*d_1);
let _e658 = length(_e657);
let _e661 = given.uTime;
let _e666 = (0.5f + (0.5f * cos(((_e658 * 48f) - (_e661 * 0.12f)))));
let _e674 = dqLit;
dqLit = (_e674 + ((_e655 * exp((_e658 * -2.6f))) * ((2.2f * _e666) - 0.8f)));
dqGlow = (((0.8f * _e655) * exp((_e658 * -3.4f))) * _e666);
if (_e658 < (0.17f * _e655)) {
param_20 = vec3<f32>(1f, 0.92f, 0.7f);
param_21 = vec3<f32>(1f, 0.82f, 0.52f);
param_22 = vec3<f32>(0.98f, 0.7f, 0.46f);
param_23 = vec3<f32>(0.96f, 0.86f, 0.66f);
param_24 = vec3<f32>(1f, 0.97f, 0.88f);
param_25 = 0.1f;
param_26 = 1.2f;
dqSet_f((&param_20), (&param_21), (&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
let _e685 = given.uKind[3i];
param_27 = mix(_e685, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f));
param_28 = 1f;
dqBy_f((&param_27), (&param_28));
dqGlow = _e655;
}
}
if (_e655 < 0f) {
let _e689 = (*d_1)[0u];
let _e692 = given.uTime;
let _e693 = (0.006f * _e692);
let _e696 = (*d_1)[1u];
param_29 = vec2<f32>(((_e689 * 2.3f) + _e693), ((_e696 * 3.6f) + 4f));
let _e700 = fbm_f((&param_29));
let _e701 = (*d_1)[0u];
let _e705 = (*d_1)[1u];
param_30 = vec2<f32>((((_e701 * 2.3f) + _e693) - 0.12f), ((_e705 * 3.6f) + 4.35f));
let _e709 = fbm_f((&param_30));
let _e710 = (*up);
let _e714 = smoothstep(0.47f, 0.54f, (_e700 + (0.05f * (1f - _e710))));
let _e715 = dqLit;
let _e720 = -(_e655);
dqLit = mix(_e715, mix(-0.1f, (0.5f + (9f * (_e700 - _e709))), _e714), _e720);
let _e722 = dqS1_;
let _e725 = vec3(_e720);
dqS1_ = mix(_e722, mix(vec3<f32>(0.3f, 0.42f, 0.6f), vec3<f32>(0.42f, 0.42f, 0.56f), vec3(_e714)), _e725);
let _e727 = dqS2_;
dqS2_ = mix(_e727, vec3<f32>(0.36f, 0.4f, 0.62f), _e725);
}
return;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e641 = (*x_1);
let _e643 = (clamp(_e641, 0f, 1f) * 15f);
let _e645 = i32(floor(_e643));
let _e648 = given.uBands[_e645];
let _e653 = given.uBands[min((_e645 + 1i), 15i)];
return mix(_e648, _e653, fract(_e643));
}
fn dqTree_f(t: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_2249_: bool;
let _e643 = given.uOwn[4i];
let _e644 = (_e643 < 0f);
phi_2249_ = _e644;
if _e644 {
let _e646 = (*t)[0u];
phi_2249_ = (_e646 != 0.44f);
}
let _e649 = phi_2249_;
if _e649 {
let _e651 = (*t)[2u];
(*t)[2u] = max((_e651 * (1f + _e643)), 0.002f);
}
let _e655 = (*t);
return _e655;
}
fn dqShade_f(p_5: ptr<function, vec2<f32>>, t_1: ptr<function, vec3<f32>>) -> f32 {
var param_31: vec3<f32>;
var d_2: vec2<f32>;
let _e646 = given.uOwn[4i];
if (_e646 != 0f) {
let _e648 = (*t_1);
param_31 = _e648;
let _e649 = dqTree_f((&param_31));
(*t_1) = _e649;
}
let _e650 = (*p_5);
let _e651 = (*t_1);
let _e655 = (*t_1)[2u];
d_2 = (((_e650 - _e651.xy) / vec2(_e655)) + vec2<f32>(1.35f, 1.75f));
let _e660 = d_2[0u];
let _e663 = d_2[1u];
d_2[1u] = (_e663 - (0.16f * _e660));
let _e665 = d_2;
let _e666 = (_e665 * vec2<f32>(0.62f, 2.3f));
d_2 = _e666;
return (1.25f - dot(_e666, _e666));
}
fn dqFar_f(x_2: ptr<function, f32>) -> vec3<f32> {
var phi_5442_: vec3<f32>;
let _e641 = (*x_2);
if (_e641 < 0f) {
let _e643 = (*x_2);
phi_5442_ = select(vec3<f32>(-0.31f, 0.055f, 0.085f), vec3<f32>(-0.44f, 0.05f, 0.055f), vec3((_e643 < -0.39f)));
} else {
let _e647 = (*x_2);
phi_5442_ = select(vec3<f32>(0.79f, 0.24f, 0.11f), vec3<f32>(0.17f, 0.165f, 0.075f), vec3((_e647 < 0.5f)));
}
let _e652 = phi_5442_;
return _e652;
}
fn dqNear_f(x_3: ptr<function, f32>) -> vec3<f32> {
var phi_5440_: vec3<f32>;
var phi_5441_: vec3<f32>;
let _e641 = (*x_3);
if (_e641 < -0.4f) {
let _e643 = (*x_3);
phi_5441_ = select(vec3<f32>(-0.7f, -0.02f, 0.215f), vec3<f32>(-1.18f, 0f, 0.2f), vec3((_e643 < -0.945f)));
} else {
let _e647 = (*x_3);
if (_e647 < 0.12f) {
phi_5440_ = vec3<f32>(-0.07f, 0.055f, 0.135f);
} else {
let _e649 = (*x_3);
phi_5440_ = select(vec3<f32>(1.1f, 0.12f, 0.2f), vec3<f32>(0.44f, 0.09f, 0.25f), vec3((_e649 < 0.8f)));
}
let _e654 = phi_5440_;
phi_5441_ = _e654;
}
let _e656 = phi_5441_;
return _e656;
}
fn dqLand_f(p_6: ptr<function, vec2<f32>>) {
var t_2: vec3<f32>;
var param_32: f32;
var param_33: f32;
var param_34: vec3<f32>;
var d_3: vec2<f32>;
var u: vec2<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec3<f32>;
var param_59: vec2<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: f32;
var m: vec4<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var phi_5443_: i32;
var phi_5446_: vec3<f32>;
var phi_5447_: f32;
var phi_2413_: bool;
var phi_2421_: bool;
var phi_2551_: bool;
var phi_2566_: bool;
var phi_5444_: vec3<f32>;
var phi_5445_: vec3<f32>;
let _e715 = given.uOwn[4i];
phi_5443_ = 0i;
loop {
let _e720 = phi_5443_;
if (_e720 < 2i) {
if (_e720 == 0i) {
let _e724 = (*p_6)[0u];
param_32 = _e724;
let _e725 = dqNear_f((&param_32));
phi_5446_ = _e725;
} else {
let _e727 = (*p_6)[0u];
param_33 = _e727;
let _e728 = dqFar_f((&param_33));
phi_5446_ = _e728;
}
let _e730 = phi_5446_;
t_2 = _e730;
if (_e715 != 0f) {
let _e732 = t_2;
param_34 = _e732;
let _e733 = dqTree_f((&param_34));
t_2 = _e733;
}
let _e734 = (*p_6);
let _e735 = t_2;
let _e739 = t_2[2u];
d_3 = ((_e734 - _e735.xy) / vec2(_e739));
if (_e715 > 0f) {
let _e745 = t_2[0u];
let _e750 = d_3[0u];
d_3[0u] = (_e750 + ((_e715 * 0.55f) * sin((_e745 * 40f))));
let _e752 = d_3;
d_3 = ((_e752 * exp2((vec2<f32>(1.15f, -0.95f) * max(_e715, 0f)))) + vec2<f32>(0f, (-0.42f * _e715)));
if (_e715 > 0.4f) {
let _e759 = d_3[1u];
if (_e759 > 0f) {
let _e761 = d_3[1u];
phi_5447_ = _e761;
} else {
let _e762 = d_3[1u];
phi_5447_ = (_e762 * 1.6f);
}
let _e765 = phi_5447_;
d_3[1u] = _e765;
}
}
let _e766 = t_2[2u];
dqHaze = max((0.75f - (2.7f * _e766)), 0f);
let _e771 = d_3[0u];
let _e773 = (abs(_e771) > 1.3f);
phi_2413_ = _e773;
if !(_e773) {
let _e776 = d_3[1u];
phi_2413_ = (_e776 > 1.2f);
}
let _e779 = phi_2413_;
phi_2421_ = _e779;
if !(_e779) {
let _e782 = d_3[1u];
phi_2421_ = (_e782 < -1.7f);
}
let _e785 = phi_2421_;
if _e785 {
continue;
}
let _e787 = t_2[0u];
let _e789 = ((_e787 * 9f) + 2f);
let _e790 = d_3;
let _e791 = _e790.yx;
u = ((_e790 + (sin(((_e791 * vec2<f32>(4.3f, 5.1f)) + (vec2<f32>(2.1f, 1.3f) * _e789))) * 0.1f)) + (sin(((_e791 * 11f) + vec2(_e789))) * 0.05f));
let _e805 = u[0u];
let _e807 = u[0u];
let _e810 = d_3[1u];
let _e816 = u[1u];
u[1u] = (_e816 - (((0.07f * _e805) * _e807) + (0.22f * max(-(_e810), 0f))));
let _e818 = u;
if (dot(_e818, _e818) < 1f) {
let _e821 = d_3[0u];
let _e825 = d_3[1u];
let _e831 = d_3;
let _e836 = ((0.45f + (0.55f * dot(_e831, vec2<f32>(0.62f, 0.72f)))) + (0.28f * (sin(((_e821 * 5f) + _e789)) * sin(((_e825 * 5.5f) + (1.7f * _e789))))));
param_35 = vec3<f32>(0.95f, 0.84f, 0.26f);
param_36 = vec3<f32>(0.62f, 0.78f, 0.22f);
param_37 = vec3<f32>(0.1f, 0.42f, 0.36f);
param_38 = vec3<f32>(0.18f, 0.26f, 0.6f);
param_39 = select(vec3<f32>(0.5f, 0.16f, 0.44f), vec3<f32>(0.99f, 0.5f, 0.2f), vec3((_e836 > 0.4f)));
param_40 = 0.12f;
param_41 = _e836;
dqSet_f((&param_35), (&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41));
let _e842 = given.uKind[3i];
param_42 = _e842;
let _e844 = given.uPhrase;
param_43 = _e844;
dqBy_f((&param_42), (&param_43));
return;
}
let _e845 = d_3[0u];
let _e846 = d_3[1u];
let _e851 = (_e845 - (0.08f * sin(((_e846 * 2f) + _e789))));
let _e852 = d_3[1u];
let _e853 = (_e852 < -0.5f);
phi_2551_ = _e853;
if _e853 {
let _e854 = d_3[1u];
phi_2551_ = (_e854 > -1.6f);
}
let _e857 = phi_2551_;
phi_2566_ = _e857;
if _e857 {
param_44 = -1.2f;
param_45 = -1.6f;
let _e859 = d_3[1u];
param_46 = _e859;
let _e860 = dqFall_f((&param_44), (&param_45), (&param_46));
phi_2566_ = (abs(_e851) < (0.075f + (0.06f * _e860)));
}
let _e865 = phi_2566_;
if _e865 {
param_47 = vec3<f32>(0.99f, 0.66f, 0.38f);
param_48 = vec3<f32>(0.86f, 0.48f, 0.46f);
param_49 = vec3<f32>(0.26f, 0.24f, 0.54f);
param_50 = vec3<f32>(0.44f, 0.22f, 0.44f);
param_51 = vec3<f32>(0.2f, 0.5f, 0.5f);
param_52 = 0.1f;
param_53 = (0.4f + (6f * _e851));
dqSet_f((&param_47), (&param_48), (&param_49), (&param_50), (&param_51), (&param_52), (&param_53));
let _e870 = given.uKind[0i];
param_54 = _e870;
let _e872 = given.uDrone;
param_55 = _e872;
dqBy_f((&param_54), (&param_55));
return;
}
continue;
} else {
break;
}
continuing {
phi_5443_ = (_e720 + 1i);
}
}
let _e875 = (*p_6)[0u];
let _e878 = (*p_6)[0u];
let _e885 = (*p_6)[1u];
let _e886 = (((0.115f + (0.115f * _e875)) + (0.02f * sin(((_e878 * 2.6f) + 0.6f)))) - _e885);
let _e887 = max(_e886, 0f);
dqHaze = (0.7f * exp((_e887 * -6f)));
if (_e886 > 0f) {
let _e896 = (*p_6)[0u];
let _e898 = (*p_6)[1u];
let _e901 = (*p_6)[1u];
let _e902 = (*p_6)[0u];
param_56 = vec2<f32>(((_e896 * 2f) + (_e898 * 5f)), ((_e901 - (0.115f * _e902)) * 22f));
let _e907 = noise_f((&param_56));
let _e908 = (*p_6)[0u];
if (_e908 < -0.5f) {
let _e910 = (*p_6)[0u];
phi_5444_ = select(vec3<f32>(-0.7f, -0.02f, 0.215f), vec3<f32>(-1.18f, 0f, 0.2f), vec3((_e910 < -1.28f)));
} else {
let _e914 = (*p_6)[0u];
phi_5444_ = select(vec3<f32>(1.1f, 0.12f, 0.2f), vec3<f32>(0.44f, 0.09f, 0.25f), vec3((_e914 < (0.5f - (0.3f * min(_e715, 0f))))));
}
let _e922 = phi_5444_;
let _e923 = (*p_6);
param_57 = _e923;
param_58 = _e922;
let _e924 = dqShade_f((&param_57), (&param_58));
let _e925 = (*p_6)[0u];
if (_e925 > 0.4f) {
phi_5445_ = vec3<f32>(0.79f, 0.24f, 0.11f);
} else {
let _e927 = (*p_6)[1u];
phi_5445_ = select(vec3<f32>(-0.07f, 0.055f, 0.135f), vec3<f32>(-0.31f, 0.055f, 0.085f), vec3((_e927 > -0.135f)));
}
let _e932 = phi_5445_;
let _e933 = (*p_6);
param_59 = _e933;
param_60 = _e932;
let _e934 = dqShade_f((&param_59), (&param_60));
let _e936 = (*p_6)[0u];
let _e938 = (*p_6)[1u];
let _e944 = (_e907 - 0.5f);
if (max(_e924, _e934) > ((0.28f + (0.16f * sin(((_e936 * 17f) + (_e938 * 31f))))) + (0.3f * _e944))) {
param_61 = vec3<f32>(0.62f, 0.7f, 0.4f);
param_62 = vec3<f32>(0.8f, 0.56f, 0.6f);
param_63 = vec3<f32>(0.24f, 0.38f, 0.78f);
param_64 = vec3<f32>(0.44f, 0.36f, 0.74f);
param_65 = vec3<f32>(0.16f, 0.54f, 0.6f);
param_66 = 0.12f;
param_67 = (0.12f + (0.5f * smoothstep(0.75f, 0.9f, _e907)));
dqSet_f((&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
let _e953 = given.uKind[0i];
param_68 = _e953;
let _e955 = given.uDrone;
param_69 = _e955;
dqBy_f((&param_68), (&param_69));
} else {
let _e956 = (*p_6)[0u];
param_70 = vec2<f32>(((_e956 * 0.56f) + 0.5f), clamp((_e886 * 1.6f), 0f, 1f));
let _e962 = piece_f((&param_70));
m = _e962;
let _e963 = vec3(exp((_e886 * -5f)));
let _e969 = given.uEnergy;
let _e972 = (*p_6)[0u];
param_71 = (0.5f + (_e972 * 0.55f));
let _e975 = band_f((&param_71));
param_72 = mix(vec3<f32>(0.94f, 0.84f, 0.3f), vec3<f32>(0.98f, 0.88f, 0.54f), _e963);
param_73 = mix(vec3<f32>(0.68f, 0.78f, 0.28f), vec3<f32>(0.8f, 0.84f, 0.52f), _e963);
param_74 = vec3<f32>(0.38f, 0.66f, 0.36f);
param_75 = vec3<f32>(0.3f, 0.6f, 0.52f);
param_76 = vec3<f32>(0.98f, 0.6f, 0.36f);
param_77 = 0.1f;
param_78 = ((0.66f + (0.6f * _e944)) + (((0.2f + (0.4f * _e969)) * _e975) * (_e907 - 0.2f)));
dqSet_f((&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78));
let _e982 = given.uKind[2i];
let _e985 = m[3u];
let _e989 = m[3u];
let _e995 = given.uTexture;
let _e997 = m[3u];
param_79 = mix(_e982, (_e962.xyz / vec3(max(_e985, 0.02f))), vec3(clamp((3f * _e989), 0f, 1f)));
param_80 = max((0.7f * _e995), (0.6f * _e997));
dqBy_f((&param_79), (&param_80));
let _e1002 = given.uOwn[5i];
if (_e1002 > 0f) {
let _e1004 = (*p_6)[0u];
let _e1010 = sin(((((_e1004 + 0.12f) / (_e886 + 0.1f)) * 4.6f) + 0.6f));
let _e1012 = (_e1002 * smoothstep(0f, 0.05f, _e886));
let _e1013 = dqLit;
dqLit = mix(_e1013, ((0.5f + (0.7f * _e1010)) + (0.4f * _e944)), _e1012);
let _e1020 = (_e1012 * smoothstep(-0.15f, 0.25f, _e1010));
let _e1021 = dqL1_;
let _e1022 = vec3(_e1020);
dqL1_ = mix(_e1021, vec3<f32>(0.74f, 0.56f, 0.84f), _e1022);
let _e1024 = dqL2_;
dqL2_ = mix(_e1024, vec3<f32>(0.6f, 0.5f, 0.86f), _e1022);
let _e1026 = dqK;
dqK = mix(_e1026, vec3<f32>(0.92f, 0.62f, 0.74f), _e1022);
let _e1028 = dqDye;
let _e1031 = given.uKind[4i];
let _e1032 = m[3u];
dqDye = mix(_e1028, _e1031, vec3((_e1020 * (1f - clamp((2f * _e1032), 0f, 1f)))));
}
}
return;
}
let _e1041 = given.uKind[1i];
param_81 = _e1041;
let _e1043 = given.uPad;
param_82 = _e1043;
dqBy_f((&param_81), (&param_82));
dqHaze = 0.75f;
let _e1044 = (*p_6)[1u];
let _e1045 = (*p_6)[0u];
let _e1051 = (*p_6)[0u];
if (_e1044 < ((0.16f + (0.05f * sin(((_e1045 * 2.2f) + 2.4f)))) + (0.02f * sin((_e1051 * 5.1f))))) {
let _e1057 = (*p_6)[1u];
param_83 = vec3<f32>(0.92f, 0.78f, 0.7f);
param_84 = vec3<f32>(0.7f, 0.82f, 0.7f);
param_85 = vec3<f32>(0.54f, 0.64f, 0.88f);
param_86 = vec3<f32>(0.66f, 0.6f, 0.84f);
param_87 = vec3<f32>(0.98f, 0.88f, 0.6f);
param_88 = 0.1f;
param_89 = (0.35f + (6f * (0.14f - _e1057)));
dqSet_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
return;
}
let _e1061 = (*p_6)[1u];
let _e1064 = clamp(((_e1061 - 0.1f) * 2.5f), 0f, 1f);
let _e1065 = vec3(_e1064);
let _e1072 = (*p_6)[0u];
let _e1074 = (*p_6)[1u];
param_90 = vec2<f32>((_e1072 * 2f), (_e1074 * 5f));
let _e1077 = noise_f((&param_90));
param_91 = mix(vec3<f32>(1f, 0.9f, 0.66f), vec3<f32>(0.98f, 0.92f, 0.8f), _e1065);
param_92 = mix(vec3<f32>(0.99f, 0.8f, 0.7f), vec3<f32>(0.94f, 0.84f, 0.88f), _e1065);
param_93 = mix(vec3<f32>(0.72f, 0.84f, 0.88f), vec3<f32>(0.52f, 0.74f, 0.9f), _e1065);
param_94 = mix(vec3<f32>(0.82f, 0.78f, 0.9f), vec3<f32>(0.68f, 0.76f, 0.92f), _e1065);
param_95 = vec3<f32>(0.97f, 0.9f, 0.84f);
param_96 = 0.05f;
param_97 = ((0.75f - (0.7f * _e1064)) + (0.8f * (_e1077 - 0.5f)));
dqSet_f((&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96), (&param_97));
let _e1081 = (*p_6);
param_98 = (_e1081 - vec2<f32>(-0.16f, 0.27f));
param_99 = _e1064;
dqSky_f((&param_98), (&param_99));
return;
}
fn dqOrchard_f(p_7: ptr<function, vec2<f32>>) {
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var m_1: vec4<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var phi_5458_: f32;
let _e648 = given.uOwn[5i];
if (_e648 < 0f) {
let _e653 = (*p_7)[0u];
let _e659 = (*p_7)[1u];
phi_5458_ = ((mix(-0.62f, -0.1f, -(_e648)) + (0.012f * sin((_e653 * 3f)))) - _e659);
} else {
phi_5458_ = -1f;
}
let _e662 = phi_5458_;
if (_e662 < 0f) {
let _e664 = (*p_7);
param_100 = _e664;
dqLand_f((&param_100));
return;
}
let _e666 = (*p_7)[1u];
let _e669 = (*p_7)[0u];
let _e673 = given.uTime;
let _e677 = (*p_7)[1u];
let _e679 = (*p_7)[0u];
let _e687 = (*p_7)[0u];
let _e692 = (*p_7)[1u];
param_101 = vec2<f32>((_e687 + ((sin((((_e666 * 95f) + (_e669 * 3f)) + (_e673 * 0.45f))) + (0.6f * sin((((_e677 * 43f) - (_e679 * 7f)) - (_e673 * 0.31f))))) * (0.003f + (0.03f * _e662)))), (_e692 + (2f * _e662)));
dqLand_f((&param_101));
let _e696 = (*p_7)[0u];
param_102 = vec2<f32>(((_e696 * 0.56f) + 0.5f), clamp((_e662 * 2.2f), 0f, 1f));
let _e702 = piece_f((&param_102));
m_1 = _e702;
let _e703 = dqS1_;
dqS1_ = mix(_e703, vec3<f32>(0.3f, 0.5f, 0.7f), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e705 = dqLit;
let _e708 = (*p_7)[0u];
let _e712 = (*p_7)[1u];
param_103 = vec2<f32>(((_e708 * 3.2f) + (0.03f * _e673)), (_e712 * 34f));
let _e715 = noise_f((&param_103));
let _e720 = m_1[3u];
dqLit = ((((_e705 * 0.8f) - 0.1f) + (0.6f * (_e715 - 0.5f))) + (0.35f * _e720));
dqHaze = (0.5f * exp((_e662 * -6f)));
let _e727 = dqDye;
let _e730 = given.uKind[2i];
let _e733 = m_1[3u];
let _e737 = m_1[3u];
dqDye = mix(mix(_e727, _e730, vec3<f32>(0.35f, 0.35f, 0.35f)), (_e702.xyz / vec3(max(_e733, 0.02f))), vec3(clamp((1.5f * _e737), 0f, 1f)));
let _e742 = dqAmt;
let _e743 = m_1[3u];
dqAmt = max(_e742, (0.6f * _e743));
return;
}
fn dqRail_f(x_4: ptr<function, f32>) -> f32 {
let _e641 = (*x_4);
let _e643 = max((_e641 - 0.08f), 0f);
return ((0.06f - (0.17f * _e643)) + ((0.12f * _e643) * _e643));
}
fn dqBow_f(q_1: ptr<function, vec2<f32>>) -> f32 {
let _e642 = (*q_1)[1u];
let _e647 = (*q_1)[0u];
return ((_e647 - 0.215f) + (0.15f * sqrt(clamp(((_e642 - -0.17f) * 4.347826f), 0f, 1f))));
}
fn dqOver_f(q_2: ptr<function, vec2<f32>>, f_1: ptr<function, vec2<f32>>) {
var param_104: vec3<f32>;
var param_105: f32;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: f32;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: f32;
var param_146: f32;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var param_162: f32;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: f32;
var param_177: f32;
var param_178: vec3<f32>;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: f32;
var param_185: vec3<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: f32;
var param_192: vec3<f32>;
var param_193: f32;
var param_194: vec3<f32>;
var param_195: vec3<f32>;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: f32;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: f32;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: f32;
var param_222: f32;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: vec3<f32>;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: f32;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec3<f32>;
var param_233: vec3<f32>;
var param_234: vec3<f32>;
var param_235: f32;
var param_236: f32;
var param_237: vec3<f32>;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var param_242: f32;
var param_243: f32;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: vec3<f32>;
var param_249: f32;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: vec3<f32>;
var param_253: vec3<f32>;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: f32;
var phi_689_: bool;
var phi_868_: bool;
var phi_5432_: f32;
var phi_5433_: f32;
var phi_985_: bool;
var phi_1023_: bool;
var phi_1030_: bool;
var phi_1059_: bool;
var phi_1115_: bool;
var phi_1210_: bool;
var phi_1352_: bool;
var phi_1364_: bool;
var phi_1365_: bool;
var phi_1406_: bool;
dqHaze = 0.12f;
let _e800 = (*q_2)[0u];
let _e801 = (_e800 > 0f);
phi_689_ = _e801;
if _e801 {
let _e803 = (*q_2)[1u];
phi_689_ = (_e803 > -0.17f);
}
let _e806 = phi_689_;
if _e806 {
let _e809 = given.uKind[0i];
param_104 = _e809;
let _e811 = given.uDrone;
param_105 = _e811;
dqBy_f((&param_104), (&param_105));
let _e812 = (*q_2);
param_106 = _e812;
let _e813 = dqBow_f((&param_106));
let _e814 = (*q_2)[0u];
param_107 = _e814;
let _e815 = dqRail_f((&param_107));
let _e817 = (*q_2)[1u];
let _e818 = (_e815 - _e817);
if ((_e813 > 0f) && (_e818 > 0f)) {
if (_e818 < 0.02f) {
param_108 = vec3<f32>(1f, 0.86f, 0.58f);
param_109 = vec3<f32>(0.99f, 0.7f, 0.42f);
param_110 = vec3<f32>(0.56f, 0.48f, 0.74f);
param_111 = vec3<f32>(0.5f, 0.3f, 0.5f);
param_112 = vec3<f32>(1f, 0.97f, 0.9f);
param_113 = 0.1f;
param_114 = 0.85f;
dqSet_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
} else {
if ((_e818 > 0.05f) && (_e818 < 0.066f)) {
param_115 = vec3<f32>(1f, 0.94f, 0.8f);
param_116 = vec3<f32>(0.9f, 0.84f, 0.9f);
param_117 = vec3<f32>(0.66f, 0.7f, 0.9f);
param_118 = vec3<f32>(0.8f, 0.7f, 0.8f);
param_119 = vec3<f32>(1f, 0.97f, 0.9f);
param_120 = 0.1f;
param_121 = 0.65f;
dqSet_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120), (&param_121));
} else {
let _e826 = (*q_2)[1u];
if (_e826 < -0.13f) {
param_122 = vec3<f32>(0.96f, 0.46f, 0.22f);
param_123 = vec3<f32>(0.9f, 0.26f, 0.18f);
param_124 = vec3<f32>(0.6f, 0.12f, 0.26f);
param_125 = vec3<f32>(0.34f, 0.14f, 0.42f);
param_126 = vec3<f32>(0.1f, 0.5f, 0.5f);
param_127 = 0.1f;
param_128 = 0.5f;
dqSet_f((&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
} else {
param_129 = 0.14f;
param_130 = 0f;
param_131 = _e813;
let _e828 = dqFall_f((&param_129), (&param_130), (&param_131));
param_132 = vec3<f32>(0.94f, 0.48f, 0.28f);
param_133 = vec3<f32>(0.4f, 0.44f, 0.8f);
param_134 = vec3<f32>(0.16f, 0.18f, 0.5f);
param_135 = vec3<f32>(0.36f, 0.14f, 0.42f);
param_136 = vec3<f32>(0.06f, 0.42f, 0.52f);
param_137 = 0.14f;
param_138 = (0.1f + (0.3f * _e828));
dqSet_f((&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138));
}
}
}
return;
}
let _e831 = (*q_2)[0u];
let _e832 = (_e831 - 0.45f);
let _e833 = (*q_2)[0u];
let _e834 = (_e833 - 0.72f);
let _e835 = (*q_2)[0u];
let _e836 = (_e835 - 1.04f);
let _e839 = given.uOwn[4i];
if (_e839 > 0f) {
let _e841 = (*q_2)[0u];
let _e844 = (*q_2)[0u];
let _e847 = (fract((_e844 * 8f)) - 0.5f);
let _e850 = (abs(_e847) < (0.065f * _e839));
phi_868_ = _e850;
if _e850 {
let _e851 = (*q_2)[1u];
param_139 = (floor((_e841 * 8f)) + 3f);
let _e853 = hash11_f((&param_139));
phi_868_ = (_e851 < (0.16f + (0.34f * _e853)));
}
let _e858 = phi_868_;
if _e858 {
param_140 = vec3<f32>(1f, 0.72f, 0.42f);
param_141 = vec3<f32>(0.9f, 0.48f, 0.3f);
param_142 = vec3<f32>(0.22f, 0.22f, 0.5f);
param_143 = vec3<f32>(0.4f, 0.22f, 0.42f);
param_144 = vec3<f32>(0.2f, 0.5f, 0.6f);
param_145 = 0.06f;
param_146 = (0.5f - (8f * _e847));
dqSet_f((&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
return;
}
}
let _e862 = (*q_2)[1u];
if (abs(_e832) < (0.0175f - (0.008f * _e862))) {
phi_5433_ = _e832;
} else {
let _e867 = (*q_2)[1u];
if (abs(_e834) < (0.014f - (0.006f * _e867))) {
phi_5432_ = _e834;
} else {
phi_5432_ = select(9f, _e836, (abs(_e836) < 0.015f));
}
let _e875 = phi_5432_;
phi_5433_ = _e875;
}
let _e877 = phi_5433_;
if (_e877 < 1f) {
param_147 = vec3<f32>(1f, 0.68f, 0.34f);
param_148 = vec3<f32>(0.94f, 0.5f, 0.28f);
param_149 = vec3<f32>(0.22f, 0.22f, 0.54f);
param_150 = vec3<f32>(0.42f, 0.2f, 0.42f);
param_151 = vec3<f32>(0.2f, 0.5f, 0.6f);
param_152 = 0.06f;
param_153 = (0.5f - (70f * _e877));
dqSet_f((&param_147), (&param_148), (&param_149), (&param_150), (&param_151), (&param_152), (&param_153));
return;
}
let _e881 = (*q_2)[1u];
let _e883 = (*q_2)[0u];
let _e886 = ((_e881 - 0.118f) - (0.13f * (_e883 - 0.47f)));
param_154 = 1.02f;
param_155 = 0.94f;
let _e887 = (*q_2)[0u];
param_156 = _e887;
let _e888 = dqFall_f((&param_154), (&param_155), (&param_156));
let _e890 = (*q_2)[0u];
let _e895 = (*q_2)[0u];
let _e896 = (_e895 > 0.47f);
phi_985_ = _e896;
if _e896 {
phi_985_ = (abs(_e886) < ((0.03f * _e888) + (0.006f * sin((_e890 * 34f)))));
}
let _e900 = phi_985_;
if _e900 {
let _e903 = (*q_2)[0u];
param_157 = vec3<f32>(0.97f, 0.66f, 0.36f);
param_158 = vec3<f32>(0.95f, 0.8f, 0.52f);
param_159 = vec3<f32>(0.62f, 0.3f, 0.34f);
param_160 = vec3<f32>(0.42f, 0.28f, 0.54f);
param_161 = vec3<f32>(0.2f, 0.56f, 0.6f);
param_162 = 0.06f;
param_163 = ((0.5f + (18f * _e886)) + (0.25f * sin((_e903 * 68f))));
dqSet_f((&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163));
return;
}
let _e908 = (*q_2)[0u];
let _e909 = (_e908 > 0.56f);
phi_1023_ = _e909;
if _e909 {
let _e910 = (*q_2)[0u];
phi_1023_ = (_e910 < 0.9f);
}
let _e913 = phi_1023_;
phi_1030_ = _e913;
if _e913 {
let _e914 = (*q_2)[1u];
phi_1030_ = (_e914 < 0.062f);
}
let _e917 = phi_1030_;
if _e917 {
let _e918 = (*q_2)[0u];
let _e925 = (*q_2)[1u];
let _e929 = (step(abs((fract(((_e918 - 0.56f) * 11.764706f)) - 0.5f)), 0.28f) * step(abs((_e925 - 0.022f)), 0.017f));
let _e930 = (_e929 > 0.5f);
phi_1059_ = _e930;
if !(_e930) {
let _e932 = (*q_2)[1u];
phi_1059_ = (_e932 > 0.05f);
}
let _e935 = phi_1059_;
if _e935 {
param_164 = vec3<f32>(0.56f, 0.72f, 0.8f);
param_165 = vec3<f32>(0.98f, 0.8f, 0.5f);
param_166 = vec3<f32>(0.16f, 0.34f, 0.56f);
param_167 = vec3<f32>(0.34f, 0.24f, 0.54f);
param_168 = vec3<f32>(0.1f, 0.5f, 0.5f);
param_169 = 0.06f;
param_170 = 0.14f;
dqSet_f((&param_164), (&param_165), (&param_166), (&param_167), (&param_168), (&param_169), (&param_170));
} else {
param_171 = vec3<f32>(1f, 0.82f, 0.52f);
param_172 = vec3<f32>(0.98f, 0.66f, 0.4f);
param_173 = vec3<f32>(0.7f, 0.56f, 0.78f);
param_174 = vec3<f32>(0.6f, 0.6f, 0.84f);
param_175 = vec3<f32>(1f, 0.94f, 0.8f);
param_176 = 0.1f;
param_177 = 0.82f;
dqSet_f((&param_171), (&param_172), (&param_173), (&param_174), (&param_175), (&param_176), (&param_177));
}
dqGlow = _e929;
return;
}
let _e936 = (*q_2)[0u];
let _e939 = (0.1f * max((_e936 - 0.28f), 0f));
let _e941 = (*q_2)[0u];
let _e942 = (*q_2)[1u];
let _e949 = (_e941 > (0.36f - (0.12f * sqrt(clamp(((_e942 - -0.17f) * 3.3333333f), 0f, 1f)))));
phi_1115_ = _e949;
if _e949 {
let _e950 = (*q_2)[1u];
phi_1115_ = (_e950 < (0.115f - _e939));
}
let _e953 = phi_1115_;
if _e953 {
let _e954 = (*q_2)[1u];
if (_e954 > (0.095f - _e939)) {
param_178 = vec3<f32>(1f, 0.93f, 0.78f);
param_179 = vec3<f32>(1f, 0.8f, 0.54f);
param_180 = vec3<f32>(0.62f, 0.6f, 0.84f);
param_181 = vec3<f32>(0.72f, 0.62f, 0.8f);
param_182 = vec3<f32>(0.95f, 0.6f, 0.4f);
param_183 = 0.1f;
param_184 = 0.8f;
dqSet_f((&param_178), (&param_179), (&param_180), (&param_181), (&param_182), (&param_183), (&param_184));
} else {
param_185 = vec3<f32>(0.34f, 0.68f, 0.6f);
param_186 = vec3<f32>(0.66f, 0.76f, 0.48f);
param_187 = vec3<f32>(0.08f, 0.4f, 0.52f);
param_188 = vec3<f32>(0.18f, 0.3f, 0.58f);
param_189 = vec3<f32>(0.95f, 0.6f, 0.3f);
param_190 = 0.08f;
param_191 = 0.45f;
dqSet_f((&param_185), (&param_186), (&param_187), (&param_188), (&param_189), (&param_190), (&param_191));
}
return;
}
}
let _e959 = given.uKind[1i];
param_192 = _e959;
let _e961 = given.uPad;
param_193 = _e961;
dqBy_f((&param_192), (&param_193));
dqHaze = 0.7f;
let _e963 = (*f_1)[1u];
let _e964 = (_e963 - 0.09f);
if (_e964 < 0f) {
param_194 = vec3<f32>(0.96f, 0.84f, 0.66f);
param_195 = vec3<f32>(0.72f, 0.82f, 0.82f);
param_196 = vec3<f32>(0.4f, 0.62f, 0.82f);
param_197 = vec3<f32>(0.56f, 0.54f, 0.82f);
param_198 = vec3<f32>(0.36f, 0.7f, 0.66f);
param_199 = 0.13f;
param_200 = 0.3f;
dqSet_f((&param_194), (&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200));
return;
}
if (_e964 < 0.2f) {
let _e968 = (*f_1)[0u];
let _e969 = (_e968 + 0.19f);
let _e972 = (_e964 < 0.165f);
phi_1210_ = _e972;
if _e972 {
phi_1210_ = (abs(_e969) < (0.023f - (0.055f * _e964)));
}
let _e976 = phi_1210_;
if _e976 {
if (_e964 > 0.138f) {
param_201 = vec3<f32>(0.96f, 0.46f, 0.24f);
param_202 = vec3<f32>(0.98f, 0.62f, 0.3f);
param_203 = vec3<f32>(0.56f, 0.2f, 0.36f);
param_204 = vec3<f32>(0.4f, 0.26f, 0.56f);
param_205 = vec3<f32>(1f, 0.9f, 0.6f);
param_206 = 0.1f;
param_207 = (0.6f - (20f * _e969));
dqSet_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206), (&param_207));
}
dqGlow = step(0.145f, _e964);
if (_e964 <= 0.138f) {
param_208 = vec3<f32>(1f, 0.94f, 0.76f);
param_209 = vec3<f32>(1f, 0.8f, 0.5f);
param_210 = vec3<f32>(0.42f, 0.46f, 0.78f);
param_211 = vec3<f32>(0.56f, 0.42f, 0.68f);
param_212 = vec3<f32>(0.98f, 0.9f, 0.8f);
param_213 = 0.05f;
param_214 = (0.42f - (28f * _e969));
dqSet_f((&param_208), (&param_209), (&param_210), (&param_211), (&param_212), (&param_213), (&param_214));
}
return;
}
let _e984 = (*f_1)[0u];
let _e985 = (_e984 * 11f);
param_215 = (floor(_e985) + 9f);
let _e988 = hash11_f((&param_215));
let _e989 = fract(_e985);
let _e991 = (0.02f + (0.03f * _e988));
let _e999 = (*f_1)[0u];
let _e1006 = (_e964 > 0.006f);
if ((((step(_e999, -0.272f) * step(_e988, 0.86f)) > 0.5f) && (_e964 < (_e991 + (0.022f * (1f - (abs(((2f * _e989) - 1f)) * 0.7f)))))) && _e1006) {
if (_e964 > _e991) {
param_216 = vec3<f32>(0.96f, 0.5f, 0.3f);
param_217 = vec3<f32>(0.98f, 0.64f, 0.42f);
param_218 = vec3<f32>(0.62f, 0.34f, 0.5f);
param_219 = vec3<f32>(0.5f, 0.4f, 0.7f);
param_220 = vec3<f32>(0.98f, 0.8f, 0.6f);
param_221 = 0.08f;
param_222 = 0.7f;
dqSet_f((&param_216), (&param_217), (&param_218), (&param_219), (&param_220), (&param_221), (&param_222));
} else {
param_223 = vec3<f32>(1f, 0.89f, 0.66f);
param_224 = vec3<f32>(1f, 0.78f, 0.54f);
param_225 = vec3<f32>(0.48f, 0.5f, 0.8f);
param_226 = vec3<f32>(0.62f, 0.5f, 0.74f);
param_227 = vec3<f32>(0.98f, 0.94f, 0.8f);
param_228 = 0.08f;
param_229 = select(0.95f, 0.1f, (_e989 > 0.62f));
dqSet_f((&param_223), (&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
}
return;
}
let _e1011 = (_e964 < 0.02f);
phi_1352_ = _e1011;
if _e1011 {
let _e1012 = (*f_1)[0u];
phi_1352_ = (_e1012 < -0.1f);
}
let _e1015 = phi_1352_;
phi_1365_ = _e1015;
if _e1015 {
let _e1016 = (_e964 < 0.007f);
phi_1364_ = _e1016;
if !(_e1016) {
let _e1018 = (*f_1)[0u];
phi_1364_ = (_e1018 > -0.272f);
}
let _e1021 = phi_1364_;
phi_1365_ = _e1021;
}
let _e1023 = phi_1365_;
if _e1023 {
param_230 = vec3<f32>(0.9f, 0.68f, 0.6f);
param_231 = vec3<f32>(0.96f, 0.78f, 0.6f);
param_232 = vec3<f32>(0.46f, 0.46f, 0.76f);
param_233 = vec3<f32>(0.58f, 0.46f, 0.72f);
param_234 = vec3<f32>(0.4f, 0.62f, 0.7f);
param_235 = 0.1f;
param_236 = 0.3f;
dqSet_f((&param_230), (&param_231), (&param_232), (&param_233), (&param_234), (&param_235), (&param_236));
return;
}
let _e1024 = (*f_1)[0u];
let _e1025 = (_e1024 + 0.02f);
let _e1027 = (_e1006 && (_e964 < 0.105f));
phi_1406_ = _e1027;
if _e1027 {
phi_1406_ = (abs((_e1025 + (0.1f * _e964))) < (0.036f * (1f - (_e964 * 9.090909f))));
}
let _e1036 = phi_1406_;
if _e1036 {
param_237 = vec3<f32>(0.98f, 0.58f, 0.28f);
param_238 = vec3<f32>(0.96f, 0.72f, 0.42f);
param_239 = vec3<f32>(0.66f, 0.3f, 0.4f);
param_240 = vec3<f32>(0.48f, 0.34f, 0.6f);
param_241 = vec3<f32>(1f, 0.88f, 0.6f);
param_242 = 0.06f;
param_243 = (0.65f - (18f * _e1025));
dqSet_f((&param_237), (&param_238), (&param_239), (&param_240), (&param_241), (&param_242), (&param_243));
return;
}
let _e1039 = (*f_1)[0u];
let _e1045 = (*f_1)[0u];
if (_e964 < ((0.028f + (0.016f * sin(((_e1039 * 3.1f) + 0.6f)))) + (0.006f * sin((_e1045 * 9f))))) {
param_244 = vec3<f32>(0.88f, 0.74f, 0.78f);
param_245 = vec3<f32>(0.8f, 0.8f, 0.84f);
param_246 = vec3<f32>(0.64f, 0.68f, 0.88f);
param_247 = vec3<f32>(0.72f, 0.66f, 0.86f);
param_248 = vec3<f32>(0.98f, 0.84f, 0.66f);
param_249 = 0.1f;
param_250 = 0.35f;
dqSet_f((&param_244), (&param_245), (&param_246), (&param_247), (&param_248), (&param_249), (&param_250));
return;
}
}
let _e1052 = clamp((_e964 * 2.3809524f), 0f, 1f);
let _e1054 = (*f_1)[0u];
let _e1056 = (*f_1)[1u];
let _e1059 = (*f_1)[1u];
param_251 = vec2<f32>(((_e1054 * 1.3f) + (_e1056 * 2f)), ((_e1059 * 6f) + 3f));
let _e1063 = noise_f((&param_251));
let _e1065 = vec3(_e1052);
param_252 = mix(vec3<f32>(1f, 0.86f, 0.56f), vec3<f32>(0.98f, 0.9f, 0.76f), _e1065);
param_253 = mix(vec3<f32>(0.99f, 0.74f, 0.58f), vec3<f32>(0.96f, 0.8f, 0.8f), _e1065);
param_254 = mix(vec3<f32>(0.82f, 0.76f, 0.88f), vec3<f32>(0.56f, 0.77f, 0.89f), _e1065);
param_255 = mix(vec3<f32>(0.74f, 0.84f, 0.84f), vec3<f32>(0.72f, 0.73f, 0.91f), _e1065);
param_256 = vec3<f32>(0.99f, 0.95f, 0.84f);
param_257 = 0.1f;
param_258 = ((0.95f - _e1052) + (0.6f * (_e1063 - 0.5f)));
dqSet_f((&param_252), (&param_253), (&param_254), (&param_255), (&param_256), (&param_257), (&param_258));
let _e1073 = (*f_1);
param_259 = (_e1073 - vec2<f32>(-0.48f, 0.25f));
param_260 = _e1052;
dqSky_f((&param_259), (&param_260));
return;
}
fn dqBar_f(p_8: ptr<function, vec2<f32>>, a_3: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>) -> f32 {
let _e643 = (*b_2);
let _e644 = (*a_3);
let _e645 = (_e643 - _e644);
let _e646 = (*p_8);
let _e647 = (*a_3);
let _e649 = (*p_8);
let _e650 = (*a_3);
return length(((_e646 - _e647) - (_e645 * clamp((dot((_e649 - _e650), _e645) / dot(_e645, _e645)), 0f, 1f))));
}
fn dqQuay_f(p_9: ptr<function, vec2<f32>>) {
var param_261: vec3<f32>;
var param_262: f32;
var d_4: vec2<f32>;
var param_263: vec3<f32>;
var param_264: vec3<f32>;
var param_265: vec3<f32>;
var param_266: vec3<f32>;
var param_267: vec3<f32>;
var param_268: f32;
var param_269: f32;
var param_270: vec3<f32>;
var param_271: vec3<f32>;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var param_274: vec3<f32>;
var param_275: f32;
var param_276: f32;
var param_277: vec2<f32>;
var param_278: vec2<f32>;
var param_279: vec2<f32>;
var param_280: vec3<f32>;
var param_281: vec3<f32>;
var param_282: vec3<f32>;
var param_283: vec3<f32>;
var param_284: vec3<f32>;
var param_285: f32;
var param_286: f32;
var b_3: vec2<f32>;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec2<f32>;
var m_2: vec4<f32>;
var param_293: vec2<f32>;
var param_294: f32;
var param_295: vec3<f32>;
var param_296: f32;
var param_297: vec2<f32>;
var phi_5434_: vec2<f32>;
var phi_1617_: bool;
var phi_1623_: bool;
var phi_1624_: bool;
var phi_1741_: bool;
var phi_1747_: bool;
var phi_1748_: bool;
var phi_5439_: f32;
var phi_5435_: f32;
var phi_5436_: f32;
let _e682 = (*p_9)[0u];
let _e686 = (*p_9)[1u];
let _e688 = dqEd;
let _e689 = (((-0.405f - (0.165f * _e682)) - _e686) - _e688);
if (_e689 > -0.15f) {
let _e692 = given.uPhrase;
let _e696 = given.uKind[3i];
param_261 = _e696;
param_262 = (0.5f * _e692);
dqBy_f((&param_261), (&param_262));
let _e697 = (*p_9)[0u];
let _e699 = dqEd;
let _e700 = (*p_9)[1u];
(*p_9)[1u] = (_e700 + _e699);
if (_e697 > -0.38f) {
let _e702 = (*p_9);
phi_5434_ = ((_e702 - vec2<f32>(-0.15f, -0.435f)) * vec2<f32>(0.7407407f, 0.7407407f));
} else {
let _e705 = (*p_9);
phi_5434_ = ((_e705 - vec2<f32>(-0.72f, -0.325f)) * vec2<f32>(1.1111112f, 1.1111112f));
}
let _e709 = phi_5434_;
d_4 = _e709;
let _e711 = ((_e709 - vec2<f32>(0f, 0.078f)) * vec2<f32>(23.255814f, 41.666668f));
let _e713 = (dot(_e711, _e711) < 1f);
phi_1624_ = _e713;
if !(_e713) {
let _e716 = d_4[0u];
let _e719 = d_4[1u];
let _e722 = (abs(_e716) < (0.031f - (0.08f * _e719)));
phi_1617_ = _e722;
if _e722 {
let _e723 = d_4[1u];
phi_1617_ = (_e723 > -0.012f);
}
let _e726 = phi_1617_;
phi_1623_ = _e726;
if _e726 {
let _e727 = d_4[1u];
phi_1623_ = (_e727 < 0.078f);
}
let _e730 = phi_1623_;
phi_1624_ = _e730;
}
let _e732 = phi_1624_;
if _e732 {
let _e734 = d_4[0u];
param_263 = vec3<f32>(1f, 0.64f, 0.32f);
param_264 = vec3<f32>(0.94f, 0.42f, 0.26f);
param_265 = vec3<f32>(0.16f, 0.18f, 0.48f);
param_266 = vec3<f32>(0.36f, 0.14f, 0.4f);
param_267 = vec3<f32>(0.1f, 0.46f, 0.5f);
param_268 = 0.1f;
param_269 = (0.3f - (30f * _e734));
dqSet_f((&param_263), (&param_264), (&param_265), (&param_266), (&param_267), (&param_268), (&param_269));
return;
}
if (_e689 > 0f) {
let _e738 = (*p_9)[0u];
param_270 = vec3<f32>(1f, 0.89f, 0.66f);
param_271 = vec3<f32>(0.99f, 0.75f, 0.55f);
param_272 = vec3<f32>(0.76f, 0.7f, 0.9f);
param_273 = vec3<f32>(0.92f, 0.68f, 0.74f);
param_274 = vec3<f32>(0.66f, 0.82f, 0.8f);
param_275 = 0.08f;
param_276 = (0.8f - (0.45f * step(0.46f, abs((fract(((_e738 - (_e689 * 1.6f)) * 2.7f)) - 0.5f)))));
dqSet_f((&param_270), (&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276));
param_277 = _e709;
param_278 = vec2<f32>(0f, 0f);
param_279 = vec2<f32>(0.34f, -0.09f);
let _e748 = dqBar_f((&param_277), (&param_278), (&param_279));
if (_e748 < 0.026f) {
param_280 = vec3<f32>(0.92f, 0.62f, 0.62f);
param_281 = vec3<f32>(0.7f, 0.66f, 0.9f);
param_282 = vec3<f32>(0.32f, 0.4f, 0.8f);
param_283 = vec3<f32>(0.48f, 0.36f, 0.72f);
param_284 = vec3<f32>(0.4f, 0.66f, 0.7f);
param_285 = 0.1f;
param_286 = 0.12f;
dqSet_f((&param_280), (&param_281), (&param_282), (&param_283), (&param_284), (&param_285), (&param_286));
} else {
if (_e689 < 0.02f) {
dqS1_ = vec3<f32>(0.98f, 0.82f, 0.66f);
dqL1_ = vec3<f32>(1f, 0.97f, 0.86f);
dqLit = 0.9f;
}
}
return;
}
let _e751 = dqEd;
let _e752 = (*p_9)[1u];
(*p_9)[1u] = (_e752 - _e751);
}
let _e754 = (*p_9)[0u];
let _e755 = dqSh;
let _e757 = (*p_9)[1u];
let _e758 = vec2<f32>((_e754 - _e755), _e757);
b_3 = _e758;
let _e759 = (*p_9)[1u];
let _e760 = (_e759 > 0.09f);
phi_1748_ = _e760;
if !(_e760) {
let _e762 = (*p_9)[1u];
let _e763 = (_e762 > -0.17f);
phi_1741_ = _e763;
if _e763 {
param_287 = _e758;
let _e764 = dqBow_f((&param_287));
phi_1741_ = (_e764 > 0f);
}
let _e767 = phi_1741_;
phi_1747_ = _e767;
if _e767 {
let _e769 = b_3[0u];
phi_1747_ = (_e769 > 0f);
}
let _e772 = phi_1747_;
phi_1748_ = _e772;
}
let _e774 = phi_1748_;
if _e774 {
param_288 = _e758;
let _e775 = (*p_9);
param_289 = _e775;
dqOver_f((&param_288), (&param_289));
return;
}
let _e776 = (*p_9)[1u];
let _e777 = (0.09f - _e776);
let _e778 = (*p_9)[1u];
let _e780 = max((-0.17f - _e778), 0f);
let _e781 = (*p_9)[1u];
let _e783 = (*p_9)[0u];
let _e787 = given.uTime;
let _e791 = (*p_9)[1u];
let _e793 = (*p_9)[0u];
let _e801 = (*p_9)[0u];
let _e807 = (_e801 + ((sin((((_e781 * 95f) + (_e783 * 3f)) + (_e787 * 0.45f))) + (0.6f * sin((((_e791 * 43f) - (_e793 * 7f)) - (_e787 * 0.31f))))) * ((0.003f + (0.022f * _e780)) + (0.015f * _e777))));
let _e810 = given.uOwn[5i];
let _e811 = (_e810 > 0f);
phi_5439_ = 0f;
phi_5435_ = _e807;
if _e811 {
let _e814 = (*p_9)[0u];
let _e821 = (*p_9)[0u];
let _e834 = ((sin(((((3.6f / (0.165f - _e776)) + (0.9f * sin(((_e814 * 2.1f) + (_e787 * 0.05f))))) + (0.5f * sin(((_e821 * 5.3f) - (1f / (0.29000002f - _e776)))))) + (_e787 * 0.35f))) * _e810) * smoothstep(0f, 0.06f, _e777));
phi_5439_ = _e834;
phi_5435_ = (_e807 + ((_e834 * 0.08f) * _e777));
}
let _e839 = phi_5439_;
let _e841 = phi_5435_;
let _e842 = dqSh;
if (_e780 > 0f) {
let _e845 = (*p_9)[1u];
phi_5436_ = (-0.34f - _e845);
} else {
phi_5436_ = -9f;
}
let _e848 = phi_5436_;
param_290 = vec2<f32>((_e841 - _e842), _e848);
param_291 = vec2<f32>(_e841, (0.09f + (_e777 * 0.95f)));
dqOver_f((&param_290), (&param_291));
let _e853 = (*p_9)[0u];
let _e857 = (*p_9)[1u];
param_292 = vec2<f32>(((_e853 * 3.2f) + (0.03f * _e787)), (_e857 * 34f));
let _e860 = noise_f((&param_292));
let _e861 = (*p_9)[0u];
let _e863 = (0.1f * _e777);
let _e867 = (((_e861 + 0.4f) + _e863) / (0.1f + (0.35f * _e777)));
let _e870 = exp((-(_e867) * _e867));
let _e871 = (*p_9)[0u];
param_293 = vec2<f32>(((_e871 * 0.56f) + 0.5f), clamp((_e777 * 1.6666666f), 0f, 1f));
let _e877 = piece_f((&param_293));
m_2 = _e877;
let _e878 = dqS1_;
dqS1_ = mix(_e878, vec3<f32>(0.28f, 0.56f, 0.8f), vec3<f32>(0.55f, 0.55f, 0.55f));
let _e880 = dqS2_;
dqS2_ = mix(_e880, vec3<f32>(0.46f, 0.44f, 0.78f), vec3<f32>(0.45f, 0.45f, 0.45f));
let _e882 = dqL2_;
dqL2_ = mix(_e882, vec3<f32>(0.6f, 0.8f, 0.8f), vec3<f32>(0.3f, 0.3f, 0.3f));
dqK = vec3<f32>(0.36f, 0.7f, 0.66f);
dqOdd = 0.13f;
dqHaze = (0.7f * exp(((_e776 - 0.09f) * 6f)));
let _e888 = dqLit;
let _e894 = (_e860 - 0.5f);
let _e901 = m_2[3u];
let _e905 = given.uEnergy;
let _e908 = (*p_9)[0u];
param_294 = (0.5f + (_e908 * 0.55f));
let _e911 = band_f((&param_294));
dqLit = (((((((_e888 * 0.62f) - 0.1f) - (0.25f * smoothstep(0f, 0.5f, _e777))) + (0.55f * _e894)) + ((0.5f * _e870) * _e860)) + (0.35f * _e901)) + (((0.3f + (0.5f * _e905)) * _e911) * smoothstep(0.35f, 0.75f, _e860)));
let _e918 = clamp(((1.6f * _e870) - 0.3f), 0f, 1f);
let _e921 = given.uKind[2i];
let _e923 = m_2[3u];
let _e927 = m_2[3u];
let _e934 = given.uKind[3i];
let _e938 = given.uTexture;
let _e941 = given.uPhrase;
let _e943 = m_2[3u];
param_295 = mix(mix(_e921, (_e877.xyz / vec3(max(_e923, 0.02f))), vec3(clamp((3f * _e927), 0f, 1f))), _e934, vec3(_e918));
param_296 = max(mix((0.7f * _e938), _e941, _e918), (0.6f * _e943));
dqBy_f((&param_295), (&param_296));
if _e811 {
let _e946 = dqLit;
dqLit = mix(_e946, ((0.5f + (0.9f * _e839)) + (0.5f * _e894)), (0.8f * _e810));
let _e953 = dqS1_;
let _e955 = vec3((0.75f * _e810));
dqS1_ = mix(_e953, vec3<f32>(0.14f, 0.32f, 0.5f), _e955);
let _e957 = dqS2_;
dqS2_ = mix(_e957, vec3<f32>(0.18f, 0.44f, 0.52f), _e955);
let _e959 = dqL1_;
let _e960 = vec3(_e810);
dqL1_ = mix(_e959, vec3<f32>(0.97f, 0.96f, 0.9f), _e960);
let _e962 = dqL2_;
dqL2_ = mix(_e962, vec3<f32>(0.62f, 0.8f, 0.8f), _e960);
}
let _e966 = given.uOwn[7i];
if (_e966 > 0f) {
let _e968 = (*p_9)[0u];
let _e971 = ((_e968 + 0.48f) / (0.07f + _e863));
let _e972 = dqGlow;
dqGlow = max(_e972, ((_e966 * exp((-(_e971) * _e971))) * smoothstep(0.3f, 0.6f, _e860)));
let _e980 = dqGlow;
let _e982 = dqLit;
dqLit = (_e982 + (_e980 * 0.6f));
}
if (_e810 < 0f) {
let _e986 = (*p_9)[0u];
param_297 = vec2<f32>(((_e986 * 1.6f) + (3f * _e777)), (1.1f / (0.19f - _e776)));
let _e993 = fbm_f((&param_297));
let _e995 = (*p_9)[0u];
let _e1002 = (-(_e810) * smoothstep(0.36f, 0.45f, (_e993 + (0.06f * sin(((_e777 * 30f) + (_e995 * 4f)))))));
let _e1003 = dqL1_;
let _e1004 = vec3(_e1002);
dqL1_ = mix(_e1003, vec3<f32>(0.98f, 0.85f, 0.62f), _e1004);
let _e1006 = dqL2_;
dqL2_ = mix(_e1006, vec3<f32>(0.93f, 0.72f, 0.54f), _e1004);
let _e1008 = dqS1_;
dqS1_ = mix(_e1008, vec3<f32>(0.7f, 0.56f, 0.52f), _e1004);
let _e1010 = dqS2_;
dqS2_ = mix(_e1010, vec3<f32>(0.58f, 0.5f, 0.6f), _e1004);
let _e1012 = dqK;
dqK = mix(_e1012, vec3<f32>(0.76f, 0.64f, 0.46f), _e1004);
let _e1014 = dqLit;
dqLit = mix((_e1014 + (_e810 * -0.35f)), (0.4f + (0.5f * _e894)), _e1002);
let _e1020 = dqDye;
let _e1023 = given.uKind[1i];
dqDye = mix(mix(_e1020, _e1023, vec3((-0.6f * _e810))), _e921, _e1004);
}
return;
}
fn dqWay_f(ang: ptr<function, f32>, lng: ptr<function, f32>, fat: ptr<function, f32>) -> vec4<f32> {
let _e643 = (*ang);
let _e645 = (*ang);
let _e647 = (*lng);
let _e648 = (*fat);
return vec4<f32>(cos(_e643), sin(_e645), _e647, _e648);
}
fn dqLie_f(p_10: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_298: vec2<f32>;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var t_3: vec3<f32>;
var param_305: f32;
var d_5: vec2<f32>;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var phi_5459_: vec2<f32>;
let _e655 = given.uVar;
if (_e655 < 0.5f) {
let _e658 = (*p_10)[1u];
let _e660 = (*p_10);
let _e661 = dqSh;
param_298 = (_e660 - vec2<f32>(_e661, 0f));
let _e664 = dqBow_f((&param_298));
let _e667 = (*p_10)[1u];
let _e671 = (*p_10)[0u];
let _e674 = (*p_10)[1u];
let _e676 = dqEd;
let _e680 = given.uTexture;
let _e682 = (*p_10)[0u];
let _e684 = (*p_10)[1u];
param_299 = (0.35f + (0.5f * sin(((_e682 * 2f) + (_e684 * 4f)))));
param_300 = 1.2f;
let _e691 = given.uPad;
param_301 = _e691;
let _e692 = dqWay_f((&param_299), (&param_300), (&param_301));
let _e696 = given.uDrone;
let _e698 = (*p_10)[1u];
let _e706 = given.uPhrase;
return mix(mix(mix(vec4<f32>(1f, 0f, 1.5f, _e680), _e692, vec4(smoothstep(0.08f, 0.11f, _e658))), vec4<f32>(0.99f, -0.15f, 1.38f, _e696), vec4(((clamp((_e664 * 30f), 0f, 1f) * smoothstep(-0.18f, -0.16f, _e667)) * (1f - smoothstep(0f, 0.03f, (_e698 - 0.13f)))))), vec4<f32>(0.99f, -0.16f, 1.2f, (0.5f * _e706)), vec4(smoothstep(-0.02f, 0.01f, (((-0.405f - (0.165f * _e671)) - _e674) - _e676))));
}
let _e712 = (*p_10)[1u];
let _e715 = (*p_10)[0u];
let _e720 = given.uTexture;
let _e722 = (*p_10)[0u];
let _e724 = (*p_10)[1u];
param_302 = (-0.3f + (0.5f * sin(((_e722 * 2f) - (_e724 * 3f)))));
param_303 = 1.2f;
let _e731 = given.uPad;
param_304 = _e731;
let _e732 = dqWay_f((&param_302), (&param_303), (&param_304));
let _e735 = (*p_10)[0u];
param_305 = _e735;
let _e736 = dqNear_f((&param_305));
t_3 = _e736;
let _e737 = (*p_10);
let _e741 = t_3[2u];
let _e743 = ((_e737 - _e736.xy) / vec2(_e741));
d_5 = _e743;
let _e744 = dot(_e743, _e743);
let _e746 = d_5[1u];
if (_e746 < 0f) {
let _e748 = d_5[1u];
let _e751 = d_5[0u];
phi_5459_ = vec2<f32>(-(_e748), _e751);
} else {
let _e753 = d_5[1u];
let _e755 = d_5[0u];
phi_5459_ = vec2<f32>(_e753, -(_e755));
}
let _e759 = phi_5459_;
let _e761 = given.uPhrase;
param_306 = 1.3f;
param_307 = 0.9f;
param_308 = _e744;
let _e765 = dqFall_f((&param_306), (&param_307), (&param_308));
return mix(mix(vec4<f32>(0.99f, 0.14f, 1.4f, _e720), _e732, vec4(smoothstep(-0.01f, 0.03f, ((_e712 - 0.115f) - (0.115f * _e715))))), vec4<f32>(_e759.x, _e759.y, 1.35f, _e761), vec4((_e765 * smoothstep(0f, 0.1f, _e744))));
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var lie: vec4<f32>;
var param_309: vec2<f32>;
var one: vec4<f32>;
var two: vec4<f32>;
var param_310: f32;
var param_311: vec2<f32>;
var e: vec2<f32>;
var dab: vec4<f32>;
var param_312: vec2<f32>;
var param_313: vec2<f32>;
var param_314: vec2<f32>;
var param_315: f32;
var param_316: f32;
var param_317: vec2<f32>;
var param_318: f32;
var param_319: f32;
var row: vec2<f32>;
var param_320: vec2<f32>;
var param_321: vec2<f32>;
var param_322: vec2<f32>;
var param_323: f32;
var param_324: f32;
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: f32;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: vec2<f32>;
var param_334: vec2<f32>;
var param_335: f32;
var param_336: f32;
var param_337: vec2<f32>;
var r0_: vec2<f32>;
var param_338: vec2<f32>;
var param_339: vec2<f32>;
var param_340: vec2<f32>;
var param_341: f32;
var param_342: f32;
var param_343: vec2<f32>;
var r1_: vec2<f32>;
var param_344: vec2<f32>;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var param_347: f32;
var param_348: f32;
var param_349: vec2<f32>;
var r2_: vec2<f32>;
var param_350: vec2<f32>;
var param_351: vec2<f32>;
var param_352: vec2<f32>;
var param_353: f32;
var param_354: f32;
var param_355: vec2<f32>;
var phi_5520_: mat2x2<f32>;
var phi_5567_: f32;
var phi_5547_: f32;
var phi_5479_: i32;
var phi_5480_: mat2x2<f32>;
var phi_5481_: mat2x2<f32>;
var phi_5484_: f32;
var phi_5485_: mat2x2<f32>;
var phi_5488_: f32;
var phi_5490_: f32;
var phi_5493_: vec2<f32>;
var phi_5563_: f32;
var phi_5543_: f32;
var phi_5494_: i32;
var phi_5495_: vec2<f32>;
var phi_5510_: f32;
var phi_5508_: f32;
var phi_5511_: f32;
var phi_5529_: f32;
var phi_4514_: bool;
var phi_5576_: f32;
var phi_5575_: f32;
var phi_5573_: f32;
var phi_5668_: f32;
var phi_5666_: f32;
var phi_5667_: f32;
var phi_5665_: f32;
var phi_5578_: f32;
var phi_5577_: f32;
var phi_5594_: f32;
var phi_5592_: f32;
var phi_5595_: vec3<f32>;
var phi_4628_: bool;
var phi_5597_: vec2<f32>;
var phi_5598_: vec2<f32>;
var phi_4692_: bool;
var phi_5599_: vec3<f32>;
var phi_4791_: bool;
var phi_4798_: bool;
var phi_4805_: bool;
var local_3: f32;
var local_4: f32;
let _e698 = given.uTime;
dqHit = vec2<f32>((0.22f * sin((_e698 * 0.11f))), (-0.08f + (0.14f * sin(((_e698 * 0.083f) + 1f)))));
let _e709 = given.uTone;
let _e710 = (_e709 - 0.5f);
let _e713 = given.uMic;
let _e718 = given.uLoop;
dqWarm = ((0.12f * (_e710 + _e713)) - (0.09f * cos((6.2831855f * _e718))));
let _e725 = given.uOwn[4i];
let _e728 = min(_e725, 0f);
dqSh = ((-0.4f * max(_e725, 0f)) - (1.4f * _e728));
dqEd = (-0.5f * _e728);
let _e732 = (*p_11);
param_309 = _e732;
let _e733 = dqLie_f((&param_309));
lie = _e733;
let _e735 = lie[3u];
let _e739 = given.uSpace;
let _e744 = lie[2u];
let _e745 = sqrt(_e744);
let _e746 = _e733.xy;
let _e750 = (_e746 / vec2(max(length(_e746), 0.01f)));
lie[0u] = _e750.x;
lie[1u] = _e750.y;
let _e755 = lie[0u];
let _e756 = lie[1u];
let _e758 = lie[1u];
let _e759 = lie[0u];
let _e762 = mat2x2<f32>(vec2<f32>(_e755, -(_e756)), vec2<f32>(_e758, _e759));
let _e765 = given.uOwn[0i];
let _e772 = given.uOwn[1i];
let _e774 = max(-(_e772), 0f);
let _e776 = (2.4f * max(_e772, 0f));
let _e779 = given.uOwn[6i];
let _e780 = max(_e779, 0f);
phi_5520_ = _e762;
if (_e772 > 0f) {
let _e782 = (0.8f * _e772);
let _e784 = (_e762 * (1f - _e782));
let _e785 = vec2<f32>(_e782, 0f);
let _e786 = vec2<f32>(0f, _e782);
phi_5520_ = mat2x2<f32>((_e784[0] + _e785), (_e784[1] + _e786));
}
let _e794 = phi_5520_;
let _e795 = (*p_11);
let _e796 = (*p_11);
let _e804 = (*p_11);
let _e807 = vec4<f32>(_e804.x, _e804.y, 0.5f, 0.5f);
one = _e807;
two = _e807;
phi_5567_ = 0f;
phi_5547_ = 0f;
phi_5479_ = 0i;
loop {
let _e809 = phi_5567_;
let _e811 = phi_5547_;
let _e813 = phi_5479_;
phi_5594_ = _e809;
phi_5592_ = _e811;
if (_e813 < 3i) {
let _e815 = f32(_e813);
let _e818 = ((84f - (12f * _e815)) * exp2((_e765 * select(-0.75f, -1.25f, (_e765 > 0f)))));
let _e819 = (_e815 + 1f);
let _e820 = (_e813 == 0i);
if _e820 {
phi_5481_ = mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f));
} else {
if (_e813 == 1i) {
phi_5480_ = mat2x2<f32>(vec2<f32>(0.7648f, 0.6442f), vec2<f32>(-0.6442f, 0.7648f));
} else {
phi_5480_ = mat2x2<f32>(vec2<f32>(0.4085f, -0.9128f), vec2<f32>(0.9128f, 0.4085f));
}
let _e823 = phi_5480_;
phi_5481_ = _e823;
}
let _e825 = phi_5481_;
let _e826 = (_e774 > 0f);
phi_5485_ = _e825;
if _e826 {
if _e820 {
phi_5484_ = 0.4f;
} else {
phi_5484_ = select(1.15f, -0.7f, (_e813 == 1i));
}
let _e830 = phi_5484_;
param_310 = ((_e830 * (1f - _e774)) + (0.1f * _e774));
let _e835 = rot_f((&param_310));
phi_5485_ = _e835;
}
let _e837 = phi_5485_;
let _e842 = (((_e837 * (_e795 - (((vec2<f32>(0.62f, 0.785f) * dot(vec2<f32>(0.62f, 0.785f), _e796)) * _e776) / vec2((1f + _e776))))) * _e818) + vec2((_e819 * 3.17f)));
let _e843 = (_e779 != 0f);
phi_5493_ = _e842;
if _e843 {
if _e820 {
phi_5488_ = (-0.012f * _e780);
} else {
phi_5488_ = 0f;
}
let _e849 = phi_5488_;
if _e820 {
phi_5490_ = (0.04f * _e780);
} else {
phi_5490_ = 0f;
}
let _e853 = phi_5490_;
let _e856 = ((_e837 * vec2<f32>(((0.014f * min(_e779, 0f)) + _e849), _e853)) * (_e698 * _e818));
phi_5493_ = (_e842 + (_e856 - (floor((_e856 / vec2<f32>(289f, 289f))) * vec2<f32>(289f, 289f))));
}
let _e863 = phi_5493_;
let _e865 = floor((_e863 - vec2<f32>(0.5f, 0.5f)));
phi_5563_ = _e809;
phi_5543_ = _e811;
phi_5494_ = 0i;
loop {
let _e867 = phi_5563_;
let _e869 = phi_5543_;
let _e871 = phi_5494_;
phi_5578_ = _e867;
phi_5577_ = _e869;
if (_e871 < 4i) {
let _e873 = (_e871 & 1i);
let _e880 = (vec2<f32>(f32(_e873), f32(((_e871 >> u32(1i)) ^ _e873))) - _e865);
let _e885 = (_e865 + (_e880 - (floor((_e880 / vec2<f32>(2f, 2f))) * vec2<f32>(2f, 2f))));
if _e843 {
phi_5495_ = (_e885 - (floor((_e885 / vec2<f32>(289f, 289f))) * vec2<f32>(289f, 289f)));
} else {
phi_5495_ = _e885;
}
let _e891 = phi_5495_;
param_311 = (_e891 + vec2((_e819 * 7f)));
let _e895 = hash21_f((&param_311));
let _e897 = fract((_e895 * 57.31f));
let _e902 = ((0.36f + (0.17f * fract((_e895 * 131.7f)))) * ((1f + (0.2f * _e735)) + (0.16f * (0.5f - _e739))));
let _e911 = ((((_e863 - _e885) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e895, _e897) - vec2<f32>(0.5f, 0.5f)) * (0.54f - (0.4f * _e774)))) * _e837);
phi_5510_ = _e902;
if _e826 {
phi_5510_ = mix(_e902, select(0.001f, 0.455f, _e820), _e774);
}
let _e915 = phi_5510_;
let _e917 = ((_e780 > 0f) && _e820);
phi_5511_ = _e915;
if _e917 {
if (fract((_e895 * 391.7f)) < 0.2f) {
phi_5508_ = (0.6f + (_e897 * 0.7f));
} else {
phi_5508_ = (1f - _e780);
}
let _e925 = phi_5508_;
phi_5511_ = (_e915 * _e925);
}
let _e928 = phi_5511_;
if (dot(_e911, _e911) > ((1.9f * _e928) * _e928)) {
phi_5667_ = _e867;
phi_5665_ = _e869;
continue;
}
let _e938 = ((fract((_e895 * 717.3f)) - 0.5f) * (0.8f - (0.55f * _e774)));
let _e940 = vec2(_e928);
e = ((_e794 * _e911) / _e940);
if _e826 {
let _e942 = e;
e = mix(_e942, ((_e837 * _e911) / _e940), vec2(_e774));
}
let _e947 = e;
let _e949 = e[1u];
let _e952 = e[0u];
let _e956 = (1f / _e745);
e = ((_e947 + (vec2<f32>(-(_e949), _e952) * _e938)) * vec2<f32>(_e956, _e745));
if _e826 {
let _e962 = e;
e = (_e962 * mix(vec2<f32>(1f, 1f), vec2<f32>(_e745, _e956), vec2(_e774)));
}
let _e964 = e;
let _e973 = e[0u];
let _e976 = ((dot(_e964, _e964) / (1f + (_e938 * _e938))) * (1f + ((0.2f * (fract((_e895 * 43f)) - 0.5f)) * _e973)));
phi_5529_ = _e976;
if _e826 {
let _e977 = e[0u];
let _e978 = e[0u];
let _e980 = e[0u];
let _e982 = e[0u];
let _e984 = e[1u];
let _e985 = e[1u];
let _e987 = e[1u];
let _e989 = e[1u];
phi_5529_ = mix(_e976, sqrt(((((_e977 * _e978) * _e980) * _e982) + (((_e984 * _e985) * _e987) * _e989))), _e774);
}
let _e995 = phi_5529_;
let _e1000 = given.uRes[1u];
let _e1005 = clamp((0.5f + (((((1f - _e995) * 0.23f) * _e1000) * _e928) / _e818)), 0f, 1f);
phi_5668_ = _e867;
phi_5666_ = _e869;
if (_e1005 > 0.02f) {
let _e1007 = (*p_11);
let _e1008 = vec2(_e818);
let _e1010 = (_e1007 - (_e911 / _e1008));
dab = vec4<f32>(_e1010.x, _e1010.y, _e895, _e897);
if (_e776 > 0f) {
let _e1015 = (*p_11);
let _e1021 = (_e1015 - ((_e911 + ((vec2<f32>(0.62f, 0.785f) * dot(vec2<f32>(0.62f, 0.785f), _e911)) * _e776)) / _e1008));
dab[0u] = _e1021.x;
dab[1u] = _e1021.y;
}
if (_e779 < 0f) {
let _e1031 = dab;
let _e1033 = (_e1031.xy + ((((vec2<f32>(0.26f, 0.05f) * _e779) * _e897) * _e897) * _e897));
dab[0u] = _e1033.x;
dab[1u] = _e1033.y;
}
phi_4514_ = _e917;
if _e917 {
phi_4514_ = (fract((_e895 * 391.7f)) < 0.2f);
}
let _e1042 = phi_4514_;
if _e1042 {
let _e1044 = dab[3u];
dab[3u] = (_e1044 + 2f);
}
if (_e869 < 0.02f) {
let _e1047 = dab;
one = _e1047;
phi_5575_ = _e867;
phi_5573_ = _e1005;
} else {
phi_5576_ = _e867;
if (_e867 < _e1005) {
let _e1049 = dab;
two = _e1049;
phi_5576_ = _e1005;
}
let _e1051 = phi_5576_;
phi_5575_ = _e1051;
phi_5573_ = _e869;
}
let _e1053 = phi_5575_;
let _e1055 = phi_5573_;
if (max(_e1055, _e1053) > 0.95f) {
phi_5578_ = _e1053;
phi_5577_ = _e1055;
break;
}
phi_5668_ = _e1053;
phi_5666_ = _e1055;
}
let _e1059 = phi_5668_;
let _e1061 = phi_5666_;
phi_5667_ = _e1059;
phi_5665_ = _e1061;
continue;
} else {
break;
}
continuing {
let _e1063 = phi_5667_;
let _e1065 = phi_5665_;
phi_5563_ = _e1063;
phi_5543_ = _e1065;
phi_5494_ = (_e871 + 1i);
}
}
let _e1068 = phi_5578_;
let _e1070 = phi_5577_;
local_3 = _e1068;
local_4 = _e1070;
if (max(_e1070, _e1068) > 0.95f) {
phi_5594_ = _e1068;
phi_5592_ = _e1070;
break;
}
continue;
} else {
break;
}
continuing {
let _e1220 = local_3;
phi_5567_ = _e1220;
let _e1223 = local_4;
phi_5547_ = _e1223;
phi_5479_ = (_e813 + 1i);
}
}
let _e1075 = phi_5594_;
let _e1077 = phi_5592_;
let _e1079 = given.uVar;
let _e1080 = (_e1079 < 0.5f);
if _e1080 {
let _e1081 = one;
param_312 = _e1081.xy;
dqQuay_f((&param_312));
} else {
let _e1083 = one;
param_313 = _e1083.xy;
dqOrchard_f((&param_313));
}
let _e1087 = given.uOwn[3i];
let _e1088 = max(_e1087, 0f);
let _e1092 = ((vec3<f32>(0.93f, 0.885f, 0.79f) * mix(1f, 0.1f, _e1088)) * mix(1f, 0.8f, _e774));
phi_5595_ = _e1092;
if (_e1077 < 0.95f) {
let _e1094 = two;
param_314 = _e1094.xy;
let _e1097 = two[2u];
param_315 = _e1097;
let _e1099 = two[3u];
param_316 = _e1099;
let _e1100 = dqPaint_f((&param_314), (&param_315), (&param_316));
phi_5595_ = mix(_e1092, _e1100, vec3(_e1075));
}
let _e1104 = phi_5595_;
let _e1105 = one;
param_317 = _e1105.xy;
let _e1108 = one[2u];
param_318 = _e1108;
let _e1110 = one[3u];
param_319 = _e1110;
let _e1111 = dqPaint_f((&param_317), (&param_318), (&param_319));
row = vec2<f32>(0f, 0f);
if _e1080 {
let _e1117 = (*p_11)[0u];
let _e1118 = (_e1117 < 0.1f);
phi_4628_ = _e1118;
if _e1118 {
let _e1120 = (*p_11)[1u];
phi_4628_ = (_e1120 < 0.03f);
}
let _e1123 = phi_4628_;
if _e1123 {
let _e1124 = (*p_11);
param_320 = _e1124;
param_321 = vec2<f32>(-0.14f, -0.345f);
param_322 = vec2<f32>(0.105f, -0.005f);
param_323 = 0.03f;
param_324 = 0.0125f;
param_325 = vec2<f32>(0.006f, 0.0031f);
let _e1125 = dqRow_f((&param_320), (&param_321), (&param_322), (&param_323), (&param_324), (&param_325));
phi_5598_ = _e1125;
} else {
let _e1126 = (*p_11)[0u];
if (_e1126 < 0.45f) {
let _e1128 = (*p_11);
param_326 = _e1128;
param_327 = vec2<f32>(0.075f, 0.066f);
param_328 = vec2<f32>(0.44f, 0.64f);
param_329 = 0f;
param_330 = 0.0125f;
param_331 = vec2<f32>(0.006f, 0.0031f);
let _e1129 = dqRow_f((&param_326), (&param_327), (&param_328), (&param_329), (&param_330), (&param_331));
phi_5597_ = _e1129;
} else {
let _e1130 = (*p_11);
param_332 = _e1130;
param_333 = vec2<f32>(0.46f, 0.64f);
param_334 = vec2<f32>(0.96f, 0.02f);
param_335 = 0f;
param_336 = 0.0125f;
param_337 = vec2<f32>(0.006f, 0.0031f);
let _e1131 = dqRow_f((&param_332), (&param_333), (&param_334), (&param_335), (&param_336), (&param_337));
phi_5597_ = _e1131;
}
let _e1133 = phi_5597_;
phi_5598_ = _e1133;
}
let _e1135 = phi_5598_;
row = _e1135;
} else {
let _e1137 = (*p_11)[0u];
let _e1140 = (abs((_e1137 - 0.32f)) < 0.09f);
phi_4692_ = _e1140;
if _e1140 {
let _e1142 = (*p_11)[1u];
phi_4692_ = (abs((_e1142 + 0.1f)) < 0.19f);
}
let _e1147 = phi_4692_;
if _e1147 {
let _e1148 = (*p_11);
param_338 = _e1148;
param_339 = vec2<f32>(0.262f, -0.265f);
param_340 = vec2<f32>(0.352f, 0.065f);
param_341 = 0f;
param_342 = 0.0125f;
param_343 = vec2<f32>(0.0072f, 0.0046f);
let _e1149 = dqRow_f((&param_338), (&param_339), (&param_340), (&param_341), (&param_342), (&param_343));
r0_ = _e1149;
let _e1150 = (*p_11);
param_344 = _e1150;
param_345 = vec2<f32>(0.306f, -0.272f);
param_346 = vec2<f32>(0.38f, 0.06f);
param_347 = 0f;
param_348 = 0.0125f;
param_349 = vec2<f32>(0.0072f, 0.0046f);
let _e1151 = dqRow_f((&param_344), (&param_345), (&param_346), (&param_347), (&param_348), (&param_349));
r1_ = _e1151;
let _e1152 = (*p_11);
param_350 = _e1152;
param_351 = vec2<f32>(0.284f, -0.26f);
param_352 = vec2<f32>(0.366f, 0.05f);
param_353 = 0f;
param_354 = 0.037f;
param_355 = vec2<f32>(0.0042f, 0.016f);
let _e1153 = dqRow_f((&param_350), (&param_351), (&param_352), (&param_353), (&param_354), (&param_355));
r2_ = _e1153;
let _e1155 = r0_[0u];
let _e1157 = r1_[0u];
let _e1160 = select(_e1151, _e1149, vec2((_e1155 > _e1157)));
row = _e1160;
let _e1162 = row[0u];
let _e1164 = r2_[0u];
row = select(_e1153, _e1160, vec2((_e1162 > _e1164)));
}
}
if _e1080 {
let _e1169 = row[1u];
phi_5599_ = select(vec3<f32>(0.96f, 0.58f, 0.32f), vec3<f32>(0.34f, 0.26f, 0.56f), vec3((_e1169 < 0.6f)));
} else {
let _e1174 = row[1u];
phi_5599_ = select(vec3<f32>(0.95f, 0.52f, 0.34f), vec3<f32>(1f, 0.8f, 0.5f), vec3((_e1174 < 0.65f)));
}
let _e1179 = phi_5599_;
let _e1180 = (_e725 != 0f);
phi_4791_ = _e1180;
if !(_e1180) {
phi_4791_ = (_e772 != 0f);
}
let _e1184 = phi_4791_;
phi_4798_ = _e1184;
if !(_e1184) {
phi_4798_ = (_e765 != 0f);
}
let _e1188 = phi_4798_;
phi_4805_ = _e1188;
if !(_e1188) {
let _e1192 = given.uOwn[2i];
phi_4805_ = (_e1192 != 0f);
}
let _e1195 = phi_4805_;
if _e1195 {
let _e1199 = given.uOwn[2i];
let _e1209 = row[0u];
row[0u] = (_e1209 * (1f - smoothstep(0.1f, 0.4f, max(max(abs(_e725), abs(_e1199)), max(abs(_e772), abs(_e765))))));
}
let _e1214 = row[0u];
return mix(mix(_e1104, _e1111, vec3(select(_e1077, 1f, (_e1077 > 0.95f)))), (_e1179 * mix(1f, 0.45f, _e1088)), vec3(_e1214));
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_356: f32;
var phi_5669_: f32;
let _e644 = given.uStand[0u];
param_356 = _e644;
let _e645 = rot_f((&param_356));
let _e646 = (*p_12);
(*p_12) = (_e645 * _e646);
let _e650 = given.uBend[0u];
if (_e650 > 1.5f) {
let _e652 = (6.2831855f / _e650);
let _e653 = (*p_12);
let _e654 = length(_e653);
if (_e654 > 0.00001f) {
let _e657 = (*p_12)[1u];
let _e659 = (*p_12)[0u];
phi_5669_ = atan2(_e657, _e659);
} else {
phi_5669_ = 0f;
}
let _e662 = phi_5669_;
let _e669 = abs(((_e662 - (floor((_e662 / _e652)) * _e652)) - (3.1415927f / _e650)));
(*p_12) = (vec2<f32>(cos(_e669), sin(_e669)) * _e654);
}
let _e676 = given.uBend[1u];
let _e678 = (*p_12);
let _e679 = (*p_12);
let _e684 = (*p_12);
(*p_12) = (_e684 * max(0.2f, (1f + ((0.55f * _e676) * dot(_e678, _e679)))));
let _e688 = given.uBend[2u];
let _e691 = (*p_12)[1u];
let _e694 = given.uTime;
let _e698 = (*p_12)[1u];
let _e706 = (*p_12)[0u];
let _e711 = (*p_12)[0u];
let _e720 = (*p_12);
(*p_12) = (_e720 + (vec2<f32>((sin(((_e691 * 9f) + (_e694 * 0.53f))) + (0.6f * sin(((_e698 * 21f) - (_e694 * 0.71f))))), (sin(((_e706 * 8f) - (_e694 * 0.47f))) + (0.6f * sin(((_e711 * 19f) + (_e694 * 0.67f)))))) * (0.02f * _e688)));
let _e722 = (*p_12);
let _e725 = given.uStand[3u];
let _e729 = given.uStand;
return ((_e722 / vec2(_e725)) + _e729.yz);
}
fn main_1() {
var param_357: vec2<f32>;
var param_358: vec2<f32>;
var param_359: vec3<f32>;
var param_360: vec2<f32>;
var param_361: vec3<f32>;
var param_362: f32;
var param_363: vec3<f32>;
var param_364: vec2<f32>;
var phi_5427_: vec2<f32>;
var phi_5428_: vec3<f32>;
let _e649 = gl_FragCoord_1[0u];
let _e652 = given.uRes[1u];
let _e654 = gl_FragCoord_1[1u];
let _e656 = gl_FragCoord_1;
let _e661 = vec4<f32>(_e649, (_e652 - _e654), _e656.z, _e656.w).xy;
let _e663 = given.uRes;
let _e667 = ((_e661 - (_e663 * 0.5f)) / vec2(_e652));
let _e669 = given.uSize;
let _e672 = (_e667 / vec2((0.5f + _e669)));
let _e674 = given.uWorld;
let _e675 = (_e674 > 0.5f);
phi_5427_ = _e672;
if _e675 {
param_357 = _e672;
let _e676 = worldStand_f((&param_357));
phi_5427_ = _e676;
}
let _e678 = phi_5427_;
param_358 = _e678;
let _e679 = render_f((&param_358));
let _e680 = max(_e679, vec3<f32>(0f, 0f, 0f));
phi_5428_ = _e680;
if _e675 {
param_359 = _e680;
param_360 = _e667;
let _e681 = worldColour_f((&param_359), (&param_360));
phi_5428_ = _e681;
}
let _e683 = phi_5428_;
param_361 = _e683;
let _e685 = given.uHue;
param_362 = _e685;
let _e686 = hueShift_f((&param_361), (&param_362));
param_363 = _e686;
let _e687 = grade_f((&param_363));
let _e689 = given.uTime;
param_364 = (_e661 + vec2((fract(_e689) * 91.7f)));
let _e694 = hash21_f((&param_364));
let _e699 = clamp((_e687 + vec3(((_e694 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e699.x, _e699.y, _e699.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
