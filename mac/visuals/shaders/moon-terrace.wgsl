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
var<private> mtPx: f32;
var<private> mtAmb: vec3<f32>;
var<private> mtInk: vec3<f32>;
@group(0) @binding(0)
var<storage> given: U;
var<private> mtN: f32;
var<private> mtHw: f32;
var<private> mtF: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e698 = (*p);
(*p) = fract((_e698 * vec2<f32>(105.354f, 406.228f)));
let _e701 = (*p);
let _e702 = (*p);
let _e705 = (*p);
(*p) = (_e705 + vec2(dot(_e701, (_e702 + vec2<f32>(47.04f, 47.04f)))));
let _e709 = (*p)[0u];
let _e711 = (*p)[1u];
return fract((_e709 * _e711));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e698 = (*c);
let _e706 = (*c)[2u];
let _e710 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e698.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e710)) * _e706);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e700 = (*c_1);
let _e705 = (*c_1);
let _e711 = (*c_1)[2u];
let _e713 = (*c_1)[1u];
let _e716 = mix(vec4<f32>(_e700.z, _e700.y, -1f, 0.6666667f), vec4<f32>(_e705.y, _e705.z, 0f, -0.33333334f), vec4(step(_e711, _e713)));
q = _e716;
let _e719 = (*c_1)[0u];
let _e724 = (*c_1)[0u];
let _e729 = q[0u];
let _e730 = (*c_1)[0u];
r = mix(vec4<f32>(_e716.x, _e716.y, _e716.w, _e719), vec4<f32>(_e724, _e716.y, _e716.z, _e716.x), vec4(step(_e729, _e730)));
let _e735 = r[0u];
let _e737 = r[3u];
let _e739 = r[1u];
let _e741 = (_e735 - min(_e737, _e739));
let _e743 = r[2u];
let _e744 = r[3u];
let _e745 = r[1u];
let _e752 = r[0u];
let _e755 = r[0u];
return vec3<f32>(abs((_e743 + ((_e744 - _e745) / ((6f * _e741) + 0.000001f)))), (_e741 / (_e752 + 0.000001f)), _e755);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_8105_: bool;
let _e702 = given.uCalm;
let _e703 = (_e702 <= 0f);
phi_8105_ = _e703;
if _e703 {
let _e705 = given.uPull;
phi_8105_ = (_e705 <= 0f);
}
let _e708 = phi_8105_;
if _e708 {
let _e709 = (*c_2);
return _e709;
}
let _e710 = (*c_2);
param = _e710;
let _e711 = gradeToHsv_f((&param));
h = _e711;
let _e713 = given.uArcMid;
let _e715 = given.uArcWide;
let _e717 = h[0u];
let _e725 = h[1u];
let _e728 = h[2u];
param_1 = vec3<f32>(fract((_e713 + (_e715 * sin((6.2831855f * (_e717 - 0.32f)))))), (_e725 * 0.9f), _e728);
let _e730 = gradeToRgb_f((&param_1));
let _e731 = (*c_2);
let _e733 = given.uPull;
(*c_2) = mix(_e731, _e730, vec3(_e733));
let _e736 = (*c_2);
let _e738 = (*c_2);
(*c_2) = mix(_e738, vec3(dot(_e736, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e702));
let _e742 = min(_e702, 0.5f);
let _e743 = (*c_2);
return ((_e743 * (1f - (0.2f * _e742))) + vec3((0.024f * _e742)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e699 = (*turn);
let _e700 = (_e699 * 6.2831855f);
let _e701 = cos(_e700);
let _e702 = (*c_3);
let _e704 = (*c_3);
let _e709 = (*c_3);
return (((_e702 * _e701) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e704) * sin(_e700))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e709)) * (1f - _e701)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e698 = (*c_4);
return dot(_e698, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_8473_: f32;
var phi_8474_: vec3<f32>;
var phi_8475_: f32;
let _e702 = (*c_5);
let _e706 = given.uTouch[0u];
(*c_5) = (min(_e702, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e706)));
let _e710 = (*c_5);
let _e713 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e710, vec3((1f + (select(1.1f, 0.7f, (_e713 < 0f)) * _e713)))), vec3<f32>(0f, 0f, 0f));
let _e721 = (*c_5);
param_2 = _e721;
let _e722 = worldLight_f((&param_2));
let _e725 = given.uTouch[3u];
phi_8473_ = _e722;
if (_e725 > 0f) {
let _e727 = (*c_5);
(*c_5) = max((_e727 + vec3((_e725 * (1f - (2f * min(_e722, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e735 = (*c_5);
param_3 = _e735;
let _e736 = worldLight_f((&param_3));
phi_8473_ = _e736;
}
let _e738 = phi_8473_;
let _e740 = given.uToned;
if (_e740 > 0f) {
let _e742 = clamp(_e738, 0f, 1f);
if (_e742 < 0.5f) {
let _e746 = given.uTones[0i];
let _e749 = given.uTones[1i];
phi_8474_ = mix(_e746, _e749, vec3(smoothstep(0f, 0.5f, _e742)));
} else {
let _e755 = given.uTones[1i];
let _e758 = given.uTones[2i];
phi_8474_ = mix(_e755, _e758, vec3(smoothstep(0.5f, 1f, _e742)));
}
let _e763 = phi_8474_;
let _e764 = (*c_5);
(*c_5) = mix(_e764, _e763, vec3(_e740));
}
let _e767 = (*c_5);
param_4 = _e767;
let _e768 = worldLight_f((&param_4));
let _e770 = (*c_5);
let _e773 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e768), _e770, vec3((1f + (select(1.2f, 1f, (_e773 < 0f)) * _e773)))), vec3<f32>(0f, 0f, 0f));
let _e783 = given.uMist[3u];
if (_e783 > 0f) {
let _e786 = (*p_1)[1u];
let _e788 = clamp((0.5f + _e786), 0f, 1f);
let _e790 = given.uMistFrom;
if (_e790 < 0f) {
phi_8475_ = mix(1f, (1f - _e788), -(_e790));
} else {
phi_8475_ = mix(1f, _e788, _e790);
}
let _e797 = phi_8475_;
let _e798 = (*c_5);
let _e800 = given.uMist;
(*c_5) = mix(_e798, _e800.xyz, vec3(clamp((_e783 * mix(1f, (1.4f * _e797), abs(_e790))), 0f, 1f)));
}
let _e809 = (*c_5);
let _e811 = given.uEdge;
let _e812 = (*p_1);
return (_e809 * (1f - (_e811 * smoothstep(0.3f, 1.05f, length((_e812 * vec2<f32>(0.8f, 1.1f)))))));
}
fn mtL_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e699 = (*w);
let _e700 = (*d);
let _e703 = mtPx;
let _e707 = (*w);
let _e709 = mtPx;
return (clamp((0.5f + ((_e699 - abs(_e700)) / _e703)), 0f, 1f) * min(1f, (0.25f + ((2f * _e707) / _e709))));
}
fn mtM_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e700 = (*x);
let _e701 = (*a);
let _e703 = (*b);
let _e704 = (*a);
(*x) = clamp(((_e700 - _e701) / (_e703 - _e704)), 0f, 1f);
let _e708 = (*x);
let _e709 = (*x);
let _e711 = (*x);
return ((_e708 * _e709) * (3f - (2f * _e711)));
}
fn mtI_f(d_1: ptr<function, f32>) -> f32 {
let _e698 = (*d_1);
let _e699 = mtPx;
return clamp((0.5f - (_e698 / _e699)), 0f, 1f);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e703 = (*p_2);
let _e704 = floor(_e703);
let _e705 = (*p_2);
let _e706 = fract(_e705);
f = ((_e706 * _e706) * (vec2<f32>(3f, 3f) - (_e706 * 2f)));
param_5 = _e704;
let _e711 = hash21_f((&param_5));
param_6 = (_e704 + vec2<f32>(1f, 0f));
let _e713 = hash21_f((&param_6));
let _e715 = f[0u];
param_7 = (_e704 + vec2<f32>(0f, 1f));
let _e718 = hash21_f((&param_7));
param_8 = (_e704 + vec2<f32>(1f, 1f));
let _e720 = hash21_f((&param_8));
let _e721 = f[0u];
let _e724 = f[1u];
return mix(mix(_e711, _e713, _e715), mix(_e718, _e720, _e721), _e724);
}
fn mtFrame_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> vec3<f32> {
var e: vec2<f32>;
var param_9: vec2<f32>;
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
var param_20: f32;
var param_21: f32;
var param_22: f32;
var s: vec2<f32>;
var param_23: f32;
var param_24: f32;
var phi_8355_: f32;
var phi_8356_: vec3<f32>;
let _e720 = given.uRes[1u];
mtPx = (1f / _e720);
let _e722 = (*k);
let _e724 = mtHw;
let _e726 = (mix(1.5f, 0.66f, _e722) * max(_e724, 0.4f));
let _e727 = (_e726 * 1.1235955f);
let _e729 = (*p_3)[0u];
let _e731 = (*p_3)[1u];
let _e735 = atan2(_e729, (max((_e731 - 0.02f), 0f) + 0.00001f));
let _e736 = (*k);
let _e749 = (*p_3)[1u];
if (_e749 > 0.02f) {
let _e751 = (*p_3);
phi_8355_ = (((length((_e751 - vec2<f32>(0f, 0.02f))) - (_e727 * (1f - ((0.34f * _e736) * pow(abs(cos(_e735)), 1.5f))))) - ((_e726 * 0.050561797f) * abs(cos((_e735 * 4.5f))))) * 0.9f);
} else {
let _e757 = (*p_3)[0u];
phi_8355_ = ((abs(_e757) - _e727) - (_e726 * 0.035955057f));
}
let _e763 = phi_8355_;
let _e765 = given.uVar;
let _e766 = (_e765 < 0.5f);
let _e771 = given.uKind[1i];
let _e774 = mix(select(vec3<f32>(0.1f, 0.085f, 0.13f), vec3<f32>(0.63f, 0.3f, 0.22f), vec3(_e766)), (_e771 * select(0.22f, 0.7f, _e766)), vec3<f32>(0.3f, 0.3f, 0.3f));
if _e766 {
phi_8356_ = vec3<f32>(0.93f, 0.83f, 0.66f);
} else {
let _e775 = mtF;
phi_8356_ = mix(vec3<f32>(0.75f, 0.55f, 0.3f), _e775, vec3<f32>(0.2f, 0.2f, 0.2f));
}
let _e778 = phi_8356_;
let _e779 = (*p_3);
let _e780 = (*p_3);
let _e789 = abs((fract(((_e779 + (sin((_e780.yx * 40f)) * 0.004f)) * 15f)) - vec2<f32>(0.5f, 0.5f)));
e = _e789;
let _e793 = e[1u];
let _e795 = e[0u];
let _e802 = (*p_3);
param_9 = (_e802 * vec2<f32>(9f, 60f));
let _e804 = noise_f((&param_9));
param_10 = (((length(_e789) - 0.3f) - (0.1f * cos((4f * atan2(_e793, (_e795 + 0.0001f)))))) * 0.06666667f);
let _e810 = mtI_f((&param_10));
param_11 = 0.06f;
param_12 = 0.09f;
param_13 = _e763;
let _e811 = mtM_f((&param_11), (&param_12), (&param_13));
param_14 = (_e763 - 0.012f);
param_15 = 0.0022f;
let _e816 = mtL_f((&param_14), (&param_15));
param_16 = (_e763 - 0.05f);
param_17 = 0.0016f;
let _e818 = mtL_f((&param_16), (&param_17));
let _e821 = (*p_3)[1u];
let _e822 = (*p_3)[1u];
param_18 = (length(vec2<f32>(((fract(((_e735 * 18f) + (_e821 * select(18f, 0f, (_e822 > 0.02f))))) - 0.5f) * 0.03f), (_e763 - 0.031f))) - 0.007f);
let _e834 = mtI_f((&param_18));
param_19 = 0f;
param_20 = 0.02f;
param_21 = _e763;
let _e839 = mtM_f((&param_19), (&param_20), (&param_21));
let _e842 = (mix(mix((_e774 * (0.93f + (0.1f * _e804))), mix(_e774, _e778, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((_e810 * _e811))), _e778, vec3((0.9f * max(max(_e816, _e818), _e834)))) * (0.75f + (0.25f * _e839)));
let _e843 = (*c_6);
param_22 = -(_e763);
let _e845 = mtI_f((&param_22));
(*c_6) = mix(_e843, _e842, vec3(_e845));
let _e848 = (*p_3)[1u];
let _e849 = (_e848 + 0.5f);
let _e850 = (*p_3)[0u];
s = abs((fract((vec2<f32>(_e850, _e849) * 19f)) - vec2<f32>(0.5f, 0.5f)));
let _e857 = s[0u];
let _e859 = s[1u];
let _e864 = s[0u];
let _e865 = s[1u];
let _e872 = (*k);
let _e877 = (*c_6);
param_23 = max(max((_e849 - (0.13f * _e872)), (-0.5f - _e848)), (min((abs(((_e857 + _e859) - 0.5f)) - 0.07f), (abs((max(_e864, _e865) - 0.36f)) - 0.05f)) * 0.05263158f));
let _e881 = mtI_f((&param_23));
(*c_6) = mix(_e877, (_e842 * select(1.2f, 1.1f, _e766)), vec3(_e881));
let _e884 = (*c_6);
let _e886 = (*k);
param_24 = (abs((_e849 - (0.135f * _e886))) - 0.009f);
let _e891 = mtI_f((&param_24));
let _e892 = (*k);
return mix(_e884, mix(_e774, _e778, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((_e891 * step(0.01f, _e892))));
}
fn mtE_f(c_7: ptr<function, vec3<f32>>, m: ptr<function, f32>) {
let _e699 = (*c_7);
let _e700 = mtInk;
let _e701 = (*m);
(*c_7) = mix(_e699, _e700, vec3(clamp(_e701, 0f, 1f)));
return;
}
fn mtY_f(c_8: ptr<function, vec3<f32>>, k_1: ptr<function, vec3<f32>>, m_1: ptr<function, f32>) {
let _e700 = (*c_8);
let _e701 = (*k_1);
let _e702 = mtAmb;
let _e704 = (*m_1);
(*c_8) = mix(_e700, (_e701 * _e702), vec3(clamp(_e704, 0f, 1f)));
return;
}
fn mtLotus_f(c_9: ptr<function, vec3<f32>>, q_1: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, open: ptr<function, f32>) {
var param_25: f32;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: f32;
var phi_2451_: bool;
var phi_2460_: bool;
var phi_8297_: i32;
let _e710 = (*q_1)[0u];
let _e712 = (*r_1);
let _e714 = (abs(_e710) > (_e712 * 1.3f));
phi_2451_ = _e714;
if !(_e714) {
let _e717 = (*q_1)[1u];
let _e718 = (*r_1);
phi_2451_ = (_e717 < (-0.25f * _e718));
}
let _e722 = phi_2451_;
phi_2460_ = _e722;
if !(_e722) {
let _e725 = (*q_1)[1u];
let _e726 = (*r_1);
phi_2460_ = (_e725 > (_e726 * 1.3f));
}
let _e730 = phi_2460_;
if _e730 {
return;
}
let _e731 = (*q_1)[0u];
let _e733 = (*q_1)[1u];
let _e735 = atan2(_e731, (_e733 + 0.00001f));
let _e736 = (*q_1);
let _e737 = length(_e736);
phi_8297_ = 0i;
loop {
let _e739 = phi_8297_;
if (_e739 < 2i) {
let _e741 = (_e739 == 0i);
let _e742 = select(0f, 0.5f, _e741);
let _e744 = (*open);
let _e745 = (select(0.56f, 0.6f, _e741) * _e744);
let _e746 = (_e735 / _e745);
let _e753 = clamp((floor(((_e746 + _e742) + 0.5f)) - _e742), (-2f + _e742), (2f - _e742));
let _e754 = (*r_1);
let _e760 = ((_e754 * select(0.95f, 1.12f, _e741)) * (1f - (0.05f * abs(_e753))));
let _e765 = clamp((_e737 / _e760), 0f, 1f);
let _e767 = (*r_1);
let _e771 = (_e765 * _e765);
let _e776 = max((abs(((_e735 - (_e753 * _e745)) * _e737)) - (((_e767 * 0.5f) * sqrt(_e765)) * (1f - _e771))), (_e737 - _e760));
let _e780 = min((abs((_e746 - _e753)) * 2f), 1f);
param_25 = _e776;
let _e790 = mtI_f((&param_25));
let _e791 = (*c_9);
param_26 = _e791;
param_27 = mix(vec3<f32>(0.97f, 0.89f, 0.83f), vec3<f32>(0.86f, 0.38f, 0.46f), vec3((((_e771 * 0.8f) + 0.05f) + ((((0.35f * _e780) * _e780) * _e780) * _e780))));
param_28 = _e790;
mtY_f((&param_26), (&param_27), (&param_28));
let _e792 = param_26;
(*c_9) = _e792;
param_29 = _e776;
param_30 = 0.001f;
let _e793 = mtL_f((&param_29), (&param_30));
let _e797 = (*c_9);
param_31 = _e797;
param_32 = ((0.6f * _e793) * step(_e737, _e760));
mtE_f((&param_31), (&param_32));
let _e798 = param_31;
(*c_9) = _e798;
continue;
} else {
break;
}
continuing {
phi_8297_ = (_e739 + 1i);
}
}
return;
}
fn mtBox_f(q_2: ptr<function, vec2<f32>>, lo: ptr<function, vec2<f32>>, hi: ptr<function, vec2<f32>>) -> f32 {
var d_2: vec2<f32>;
let _e701 = (*lo);
let _e702 = (*q_2);
let _e704 = (*q_2);
let _e705 = (*hi);
d_2 = max((_e701 - _e702), (_e704 - _e705));
let _e709 = d_2[0u];
let _e711 = d_2[1u];
return max(_e709, _e711);
}
fn mtR_f(s_1: ptr<function, f32>, T: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
var param_33: f32;
var param_34: f32;
let _e702 = (*s_1);
let _e703 = (*T);
let _e707 = (*T);
param_33 = ((fract((_e702 / _e703)) - 0.5f) * _e707);
let _e709 = (*w_1);
param_34 = _e709;
let _e710 = mtL_f((&param_33), (&param_34));
return _e710;
}
fn mtBoat_f(c_10: ptr<function, vec3<f32>>, q_3: ptr<function, vec2<f32>>, lamp: ptr<function, f32>, on: ptr<function, f32>) {
var param_35: f32;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: f32;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: f32;
var l: vec2<f32>;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
let _e744 = (*q_3)[0u];
let _e745 = (*q_3)[0u];
let _e746 = (_e744 * _e745);
let _e747 = (*q_3)[0u];
let _e748 = abs(_e747);
let _e753 = ((0.004f + (3f * _e746)) + ((16f * _e746) * _e748));
let _e755 = (*q_3)[1u];
let _e759 = (*q_3)[1u];
let _e764 = max((max((_e755 - _e753), (((4.6f * _e746) - 0.016f) - _e759)) * 0.75f), (_e748 - 0.098f));
let _e765 = (*q_3)[1u];
let _e771 = (*q_3)[1u];
let _e776 = max((max(((_e765 - 0.055f) + (11f * _e746)), ((0.036f - (8f * _e746)) - _e771)) * 0.8f), (_e748 - 0.046f));
let _e777 = (*on);
let _e781 = (*q_3)[1u];
param_35 = max((abs((_e748 - 0.036f)) - 0.0011f), (abs((_e781 - 0.017f)) - 0.017f));
let _e786 = mtI_f((&param_35));
let _e788 = (*c_10);
param_36 = _e788;
param_37 = vec3<f32>(0.85f, 0.8f, 0.7f);
param_38 = (_e777 * _e786);
mtY_f((&param_36), (&param_37), (&param_38));
let _e789 = param_36;
(*c_10) = _e789;
let _e790 = (*on);
param_39 = _e776;
let _e791 = mtI_f((&param_39));
let _e793 = (*c_10);
param_40 = _e793;
param_41 = vec3<f32>(0.8f, 0.29f, 0.21f);
param_42 = (_e790 * _e791);
mtY_f((&param_40), (&param_41), (&param_42));
let _e794 = param_40;
(*c_10) = _e794;
let _e795 = (*on);
param_43 = _e776;
let _e796 = mtI_f((&param_43));
let _e798 = (*q_3)[0u];
param_44 = _e798;
param_45 = 0.0167f;
param_46 = 0.0012f;
let _e799 = mtR_f((&param_44), (&param_45), (&param_46));
let _e801 = (*c_10);
param_47 = _e801;
param_48 = vec3<f32>(0.93f, 0.83f, 0.58f);
param_49 = ((_e795 * _e796) * _e799);
mtY_f((&param_47), (&param_48), (&param_49));
let _e802 = param_47;
(*c_10) = _e802;
let _e803 = (*on);
param_50 = _e764;
let _e804 = mtI_f((&param_50));
let _e806 = (*c_10);
param_51 = _e806;
param_52 = vec3<f32>(0.62f, 0.45f, 0.28f);
param_53 = (_e803 * _e804);
mtY_f((&param_51), (&param_52), (&param_53));
let _e807 = param_51;
(*c_10) = _e807;
let _e808 = (*on);
param_54 = _e764;
let _e809 = mtI_f((&param_54));
let _e811 = (*q_3)[1u];
param_55 = ((_e811 - _e753) + 0.006f);
param_56 = 0.0012f;
let _e814 = mtL_f((&param_55), (&param_56));
let _e816 = (*c_10);
param_57 = _e816;
param_58 = vec3<f32>(0.92f, 0.82f, 0.6f);
param_59 = ((_e808 * _e809) * _e814);
mtY_f((&param_57), (&param_58), (&param_59));
let _e817 = param_57;
(*c_10) = _e817;
let _e818 = (*on);
param_60 = _e764;
param_61 = 0.0008f;
let _e820 = mtL_f((&param_60), (&param_61));
param_62 = _e776;
param_63 = 0.0008f;
let _e821 = mtL_f((&param_62), (&param_63));
let _e824 = (*c_10);
param_64 = _e824;
param_65 = ((_e818 * 0.75f) * max(_e820, _e821));
mtE_f((&param_64), (&param_65));
let _e825 = param_64;
(*c_10) = _e825;
let _e826 = (*q_3);
let _e827 = (_e826 - vec2<f32>(0.088f, 0.082f));
l = _e827;
let _e828 = (*on);
let _e830 = l[0u];
let _e834 = l[1u];
param_66 = max((abs(_e830) - 0.0008f), (abs((_e834 + 0.02f)) - 0.02f));
let _e839 = mtI_f((&param_66));
let _e841 = (*c_10);
param_67 = _e841;
param_68 = (_e828 * _e839);
mtE_f((&param_67), (&param_68));
let _e842 = param_67;
(*c_10) = _e842;
let _e845 = given.uKind[3i];
let _e847 = (*lamp);
let _e849 = (*on);
let _e850 = ((mix(vec3<f32>(1f, 0.8f, 0.42f), _e845, vec3<f32>(0.22f, 0.22f, 0.22f)) * _e847) * _e849);
let _e851 = (*c_10);
let _e852 = mtAmb;
let _e854 = (*lamp);
let _e857 = (*on);
param_69 = (length((_e827 * vec2<f32>(1.3f, 1f))) - 0.007f);
let _e861 = mtI_f((&param_69));
(*c_10) = mix(_e851, mix((vec3<f32>(0.55f, 0.42f, 0.25f) * _e852), vec3<f32>(1f, 0.9f, 0.62f), vec3(_e854)), vec3((_e857 * _e861)));
let _e865 = dot(_e827, _e827);
let _e868 = max((1f - (_e865 * 140f)), 0f);
let _e869 = (*q_3)[1u];
let _e870 = (-0.02f - _e869);
let _e879 = (*c_10);
(*c_10) = (_e879 + (_e850 * ((0.3f * exp((_e865 * -900f))) + ((0.14f * _e868) * _e868))));
let _e884 = max(_e870, 0f);
let _e891 = l[0u];
let _e892 = (*q_3)[1u];
let _e895 = given.uTime;
param_70 = (0.011f + (0.1f * _e870));
param_71 = 0f;
param_72 = abs((_e891 + (0.004f * sin(((_e892 * 260f) + (_e895 * 0.7f))))));
let _e902 = mtM_f((&param_70), (&param_71), (&param_72));
let _e904 = (*q_3)[1u];
param_73 = -0.1f;
param_74 = 0.5f;
param_75 = sin((_e904 * 620f));
let _e907 = mtM_f((&param_73), (&param_74), (&param_75));
let _e909 = (*c_10);
(*c_10) = (_e909 + (((((_e850 * 0.5f) * step(0f, _e870)) * exp((_e884 * -26f))) * _e902) * _e907));
return;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e698 = (*a_1);
let _e699 = cos(_e698);
let _e700 = (*a_1);
let _e701 = sin(_e700);
return mat2x2<f32>(vec2<f32>(_e699, -(_e701)), vec2<f32>(_e701, _e699));
}
fn mtS_f(c_11: ptr<function, vec3<f32>>, k_2: ptr<function, vec3<f32>>, d_3: ptr<function, f32>) {
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: f32;
let _e708 = (*d_3);
param_76 = _e708;
let _e709 = mtI_f((&param_76));
let _e710 = (*c_11);
param_77 = _e710;
let _e711 = (*k_2);
param_78 = _e711;
param_79 = _e709;
mtY_f((&param_77), (&param_78), (&param_79));
let _e712 = param_77;
(*c_11) = _e712;
let _e713 = (*d_3);
param_80 = _e713;
param_81 = 0.0007f;
let _e714 = mtL_f((&param_80), (&param_81));
let _e716 = (*c_11);
param_82 = _e716;
param_83 = (0.75f * _e714);
mtE_f((&param_82), (&param_83));
let _e717 = param_82;
(*c_11) = _e717;
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_347_: bool;
var phi_354_: bool;
var phi_361_: bool;
let _e699 = (*uv)[0u];
let _e700 = (_e699 < 0f);
phi_347_ = _e700;
if !(_e700) {
let _e702 = (*uv)[0u];
phi_347_ = (_e702 > 1f);
}
let _e705 = phi_347_;
phi_354_ = _e705;
if !(_e705) {
let _e708 = (*uv)[1u];
phi_354_ = (_e708 < 0f);
}
let _e711 = phi_354_;
phi_361_ = _e711;
if !(_e711) {
let _e714 = (*uv)[1u];
phi_361_ = (_e714 > 1f);
}
let _e717 = phi_361_;
if _e717 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e718 = (*uv);
let _e719 = textureSample(uMapT, uMapS, _e718);
return _e719;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e698 = (*n);
return fract((sin((_e698 * 127.1f)) * 43758.547f));
}
fn mtSeg_f(q_4: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e700 = (*b_1);
let _e701 = (*a_2);
let _e702 = (_e700 - _e701);
let _e703 = (*q_4);
let _e704 = (*a_2);
let _e706 = (*q_4);
let _e707 = (*a_2);
return length(((_e703 - _e704) - (_e702 * clamp((dot((_e706 - _e707), _e702) / dot(_e702, _e702)), 0f, 1f))));
}
fn mtGreat_f(c_12: ptr<function, vec3<f32>>, q_5: ptr<function, vec2<f32>>, h_1: ptr<function, f32>) {
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec3<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: f32;
var o: vec2<f32>;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var g: vec2<f32>;
var param_115: vec2<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: f32;
var pc: vec4<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: f32;
var phi_3505_: bool;
var phi_3515_: bool;
var phi_8330_: f32;
var phi_8329_: f32;
var phi_8328_: f32;
var phi_8327_: i32;
var phi_8338_: f32;
var phi_8336_: f32;
var phi_8337_: f32;
var phi_8335_: f32;
var phi_8334_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
let _e752 = (*h_1);
let _e753 = (_e752 < 0.02f);
phi_3505_ = _e753;
if !(_e753) {
let _e756 = (*q_5)[0u];
let _e758 = (*h_1);
phi_3505_ = (abs(_e756) > (_e758 * 0.95f));
}
let _e762 = phi_3505_;
phi_3515_ = _e762;
if !(_e762) {
let _e765 = (*q_5)[1u];
let _e766 = (*h_1);
phi_3515_ = (_e765 > (_e766 * 1.25f));
}
let _e770 = phi_3515_;
if _e770 {
return;
}
let _e771 = (*h_1);
let _e772 = (*q_5);
(*q_5) = (_e772 / vec2(_e771));
let _e775 = mtPx;
let _e776 = (*h_1);
let _e777 = mtPx;
mtPx = (_e777 / _e776);
let _e780 = given.uTime;
let _e785 = given.uLow;
let _e789 = (*q_5)[1u];
let _e792 = (*q_5)[0u];
(*q_5)[0u] = (_e792 + (((0.006f * sin((_e780 * 0.31f))) * (1f + _e785)) * _e789));
let _e794 = (*q_5);
param_84 = _e794;
param_85 = vec2<f32>(0f, -0.02f);
param_86 = vec2<f32>(0.02f, 0.34f);
let _e795 = mtSeg_f((&param_84), (&param_85), (&param_86));
let _e797 = (*q_5)[1u];
let _e800 = (*q_5)[1u];
let _e801 = max(_e800, 0f);
let _e807 = (*q_5)[0u];
let _e810 = (*q_5)[1u];
let _e811 = vec2<f32>(abs((_e807 - 0.02f)), _e810);
param_87 = _e811;
param_88 = vec2<f32>(0f, 0.3f);
param_89 = vec2<f32>(0.28f, 0.56f);
let _e812 = mtSeg_f((&param_87), (&param_88), (&param_89));
param_90 = _e811;
param_91 = vec2<f32>(0f, 0.34f);
param_92 = vec2<f32>(0.1f, 0.75f);
let _e814 = mtSeg_f((&param_90), (&param_91), (&param_92));
let _e817 = min((((_e795 - 0.055f) + (0.06f * _e797)) - (0.05f * exp((_e801 * -22f)))), min((_e812 - 0.026f), (_e814 - 0.024f)));
param_93 = -0.03f;
param_94 = 0.05f;
let _e818 = (*q_5)[0u];
param_95 = _e818;
let _e819 = mtM_f((&param_93), (&param_94), (&param_95));
let _e822 = (*c_12);
param_96 = _e822;
param_97 = mix(vec3<f32>(0.5f, 0.42f, 0.36f), vec3<f32>(0.3f, 0.23f, 0.2f), vec3(_e819));
param_98 = _e817;
mtS_f((&param_96), (&param_97), (&param_98));
let _e823 = param_96;
(*c_12) = _e823;
param_99 = _e817;
let _e824 = mtI_f((&param_99));
let _e826 = (*q_5)[0u];
let _e827 = (*q_5)[1u];
param_100 = (_e826 + (0.03f * sin((_e827 * 21f))));
param_101 = 0.021f;
param_102 = 0.001f;
let _e832 = mtR_f((&param_100), (&param_101), (&param_102));
let _e834 = (*c_12);
param_103 = _e834;
param_104 = ((0.35f * _e824) * _e832);
mtE_f((&param_103), (&param_104));
let _e835 = param_103;
(*c_12) = _e835;
let _e836 = (*q_5)[0u];
param_105 = (floor((_e836 * 27.027027f)) + 3f);
let _e840 = hash11_f((&param_105));
let _e843 = (*q_5)[0u];
let _e848 = (*q_5)[1u];
let _e855 = (*q_5)[1u];
let _e857 = (*q_5)[1u];
let _e860 = (*q_5)[0u];
param_106 = max((abs((((fract((_e843 * 27.027027f)) - 0.5f) * 0.037f) + (0.004f * sin((_e848 * 30f))))) - 0.0026f), max(max(((0.42f - (0.24f * _e840)) - _e855), (_e857 - 0.62f)), (abs(_e860) - 0.45f)));
let _e865 = mtI_f((&param_106));
let _e866 = (*c_12);
param_107 = _e866;
param_108 = vec3<f32>(0.4f, 0.32f, 0.26f);
param_109 = _e865;
mtY_f((&param_107), (&param_108), (&param_109));
let _e867 = param_107;
(*c_12) = _e867;
phi_8330_ = 0f;
phi_8329_ = 0f;
phi_8328_ = 1f;
phi_8327_ = 0i;
loop {
let _e869 = phi_8330_;
let _e871 = phi_8329_;
let _e873 = phi_8328_;
let _e875 = phi_8327_;
local = _e873;
local_1 = _e871;
local_2 = _e869;
local_3 = _e869;
local_4 = _e873;
local_5 = _e873;
local_6 = _e873;
if (_e875 < 11i) {
let _e877 = f32(_e875);
let _e878 = (_e877 * 2.4f);
param_110 = (_e877 + 2f);
let _e880 = hash11_f((&param_110));
let _e882 = (0.16f + (0.05f * _e880));
let _e883 = (*q_5);
let _e893 = ((_e883 - vec2<f32>(0.02f, 0.68f)) - ((vec2<f32>(cos(_e878), (0.62f * sin(_e878))) * 0.5f) * sqrt((_e877 * 0.1f))));
o = _e893;
let _e895 = o[1u];
let _e897 = o[0u];
let _e909 = given.uBands[_e875];
let _e911 = (((length(_e893) - _e882) - (0.012f * sin(((atan2(_e895, (_e897 + 0.00001f)) * 9f) + _e877)))) - (0.012f * _e909));
let _e912 = (_e911 < 0f);
phi_8337_ = _e869;
phi_8335_ = _e871;
phi_8334_ = _e873;
if (_e912 || (_e911 < _e873)) {
phi_8338_ = _e869;
phi_8336_ = _e871;
if (_e912 || (_e873 > 0f)) {
let _e917 = o[1u];
let _e919 = o[0u];
phi_8338_ = clamp((0.5f + ((((_e917 * 0.8f) + (_e919 * 0.35f)) / _e882) * 0.6f)), 0f, 1f);
phi_8336_ = _e877;
}
let _e927 = phi_8338_;
let _e929 = phi_8336_;
phi_8337_ = _e927;
phi_8335_ = _e929;
phi_8334_ = min(_e873, _e911);
}
let _e932 = phi_8337_;
let _e934 = phi_8335_;
let _e936 = phi_8334_;
local_7 = _e932;
local_8 = _e934;
local_9 = _e936;
continue;
} else {
break;
}
continuing {
let _e1075 = local_7;
phi_8330_ = _e1075;
let _e1078 = local_8;
phi_8329_ = _e1078;
let _e1081 = local_9;
phi_8328_ = _e1081;
phi_8327_ = (_e875 + 1i);
}
}
let _e939 = local;
param_111 = _e939;
let _e940 = mtI_f((&param_111));
let _e941 = (*c_12);
param_112 = _e941;
param_113 = vec3<f32>(0.11f, 0.19f, 0.13f);
param_114 = _e940;
mtY_f((&param_112), (&param_113), (&param_114));
let _e942 = param_112;
(*c_12) = _e942;
let _e943 = (*q_5);
let _e946 = local_1;
g = ((_e943 * 31f) + vec2((_e946 * 0.37f)));
let _e951 = g[1u];
let _e959 = g[0u];
g[0u] = (_e959 + (0.5f * floor((_e951 - (floor((_e951 / 2f)) * 2f)))));
let _e961 = g;
param_115 = (floor(_e961) + vec2<f32>(7f, 7f));
let _e964 = hash21_f((&param_115));
param_116 = (2.2f * (_e964 - 0.5f));
let _e967 = rot_f((&param_116));
let _e968 = g;
let _e973 = local_2;
let _e975 = local_3;
let _e983 = local_4;
param_117 = (_e983 + 0.004f);
let _e985 = mtI_f((&param_117));
param_118 = 0.1f;
param_119 = -0.14f;
param_120 = (length(((_e967 * (fract(_e968) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>(2.3f, 1f))) - 0.42f);
let _e989 = mtM_f((&param_118), (&param_119), (&param_120));
let _e991 = (*c_12);
param_121 = _e991;
param_122 = mix(vec3<f32>(0.17f, 0.3f, 0.17f), vec3<f32>(0.55f, 0.6f, 0.3f), vec3(((_e973 * _e975) * (0.4f + (0.6f * _e964)))));
param_123 = (_e985 * _e989);
mtY_f((&param_121), (&param_122), (&param_123));
let _e992 = param_121;
(*c_12) = _e992;
let _e993 = (*q_5)[0u];
let _e997 = (*q_5)[1u];
param_124 = vec2<f32>(clamp(((_e993 * 0.71428573f) + 0.5f), 0f, 1f), clamp((1.3f - _e997), 0f, 1f));
let _e1001 = piece_f((&param_124));
pc = _e1001;
let _e1004 = pc[3u];
let _e1008 = pc[3u];
let _e1015 = local_5;
param_125 = (_e1015 + 0.012f);
let _e1017 = mtI_f((&param_125));
let _e1018 = pc[3u];
let _e1022 = given.uHits;
let _e1024 = (*q_5)[1u];
let _e1026 = abs((_e1024 - 0.68f));
let _e1036 = g;
param_126 = 0.36f;
param_127 = 0.22f;
param_128 = length(((fract(_e1036) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e964, fract((_e964 * 57f))) - vec2<f32>(0.5f, 0.5f)) * 0.35f)));
let _e1046 = mtM_f((&param_126), (&param_127), (&param_128));
let _e1048 = (*c_12);
param_129 = _e1048;
param_130 = mix(vec3<f32>(0.93f, 0.62f, 0.36f), (_e1001.xyz / vec3(max(_e1004, 0.05f))), vec3((0.8f * clamp((_e1008 * 2f), 0f, 1f))));
param_131 = ((_e1017 * step(((0.86f - (0.2f * _e1018)) - ((0.3f * _e1022) * exp((_e1026 * -3f)))), fract((_e964 * 31f)))) * _e1046);
mtY_f((&param_129), (&param_130), (&param_131));
let _e1049 = param_129;
(*c_12) = _e1049;
let _e1052 = given.uKind[4i];
let _e1056 = local_6;
param_132 = _e1056;
let _e1057 = mtI_f((&param_132));
let _e1059 = (*q_5);
let _e1069 = (*c_12);
(*c_12) = (_e1069 + ((((_e1052 * 0.4f) * _e1022) * _e1057) * exp((-3f * abs((length((_e1059 - vec2<f32>(0f, 0.68f))) - (0.6f * (1f - _e1022))))))));
mtPx = _e775;
return;
}
fn mtArch_f(q_6: ptr<function, vec2<f32>>, w_2: ptr<function, f32>, h_2: ptr<function, f32>) -> f32 {
let _e701 = (*q_6)[1u];
let _e702 = (*h_2);
let _e704 = max((_e701 - _e702), 0f);
let _e706 = (*q_6)[0u];
let _e713 = (*w_2);
let _e715 = (*q_6)[1u];
return max((length(vec2<f32>((abs(_e706) + (0.22f * _e704)), (0.72f * _e704))) - _e713), -(_e715));
}
fn mtPav_f(c_13: ptr<function, vec3<f32>>, q_7: ptr<function, vec2<f32>>, dome: ptr<function, bool>, lit: ptr<function, f32>) {
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec3<f32>;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec3<f32>;
var param_160: vec3<f32>;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: vec3<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: vec3<f32>;
var param_178: vec3<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: vec3<f32>;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: f32;
var phi_8284_: f32;
var phi_8287_: f32;
var phi_8286_: f32;
let _e768 = (*q_7)[0u];
let _e769 = abs(_e768);
let _e771 = (*q_7)[1u];
let _e773 = (_e771 - 0.089f);
let _e774 = (*q_7)[0u];
let _e779 = ((fract(((_e774 * 22.715914f) + 0.5f)) - 0.5f) * 0.044022f);
let _e780 = (*q_7);
param_133 = _e780;
param_134 = vec2<f32>(-0.066f, 0f);
param_135 = vec2<f32>(0.066f, 0.078f);
let _e781 = mtBox_f((&param_133), (&param_134), (&param_135));
param_136 = _e781;
let _e782 = mtI_f((&param_136));
let _e783 = (*dome);
let _e786 = (*c_13);
param_137 = _e786;
param_138 = select(vec3<f32>(0.42f, 0.25f, 0.18f), vec3<f32>(0.29f, 0.36f, 0.3f), vec3(_e783));
param_139 = _e782;
mtY_f((&param_137), (&param_138), (&param_139));
let _e787 = param_137;
(*c_13) = _e787;
let _e788 = (*c_13);
let _e789 = (*lit);
(*c_13) = mix(_e788, vec3<f32>(1f, 0.74f, 0.36f), vec3(((_e782 * _e789) * (0.5f + (0.45f * exp((_e769 * -22f)))))));
let _e799 = (*dome);
let _e802 = (*q_7)[1u];
param_140 = (0.052f - _e802);
let _e804 = mtI_f((&param_140));
let _e806 = (*c_13);
param_141 = _e806;
param_142 = select(vec3<f32>(0.27f, 0.38f, 0.45f), vec3<f32>(0.72f, 0.24f, 0.17f), vec3(_e799));
param_143 = (_e782 * _e804);
mtY_f((&param_141), (&param_142), (&param_143));
let _e807 = param_141;
(*c_13) = _e807;
let _e808 = (*q_7)[1u];
param_144 = vec2<f32>(_e779, _e808);
param_145 = 0.018011f;
param_146 = 0.047f;
let _e810 = mtArch_f((&param_144), (&param_145), (&param_146));
let _e813 = (*c_13);
param_147 = _e813;
param_148 = vec3<f32>(0.935f, 0.915f, 0.86f);
param_149 = max(_e781, -(_e810));
mtS_f((&param_147), (&param_148), (&param_149));
let _e814 = param_147;
(*c_13) = _e814;
let _e819 = (*q_7);
param_150 = _e819;
param_151 = vec2<f32>(-0.071f, 0f);
param_152 = vec2<f32>(0.071f, 0.05f);
let _e820 = mtBox_f((&param_150), (&param_151), (&param_152));
let _e822 = (*c_13);
param_153 = _e822;
param_154 = vec3<f32>(0.935f, 0.915f, 0.86f);
param_155 = max((abs((abs(_e779) - 0.022011f)) - 0.0036f), _e820);
mtS_f((&param_153), (&param_154), (&param_155));
let _e823 = param_153;
(*c_13) = _e823;
let _e824 = (*q_7);
param_156 = _e824;
param_157 = vec2<f32>(-0.074f, -0.009f);
param_158 = vec2<f32>(0.074f, 0.019f);
let _e825 = mtBox_f((&param_156), (&param_157), (&param_158));
let _e826 = (*c_13);
param_159 = _e826;
param_160 = vec3<f32>(0.90695f, 0.88755f, 0.8342f);
param_161 = _e825;
mtS_f((&param_159), (&param_160), (&param_161));
let _e827 = param_159;
(*c_13) = _e827;
let _e828 = (*dome);
if _e828 {
let _e829 = (*q_7)[0u];
param_162 = vec2<f32>(_e829, _e773);
param_163 = vec2<f32>(-0.047f, 0f);
param_164 = vec2<f32>(0.047f, 0.011f);
let _e831 = mtBox_f((&param_162), (&param_163), (&param_164));
let _e832 = (*c_13);
param_165 = _e832;
param_166 = vec3<f32>(0.935f, 0.915f, 0.86f);
param_167 = _e831;
mtS_f((&param_165), (&param_166), (&param_167));
let _e833 = param_165;
(*c_13) = _e833;
let _e834 = (_e771 - 0.1f);
if (_e834 < 0.016f) {
phi_8284_ = max((((_e769 - 0.041f) - (0.28f * _e834)) + ((9f * _e834) * _e834)), (0.1f - _e771));
} else {
let _e844 = (_e771 - 0.116000004f);
phi_8284_ = (length(vec2<f32>((_e769 + (0.25f * _e844)), (_e844 * 0.74f))) - 0.0432f);
}
let _e852 = phi_8284_;
param_168 = 0.01f;
param_169 = -0.045f;
let _e853 = (*q_7)[0u];
param_170 = _e853;
let _e854 = mtM_f((&param_168), (&param_169), (&param_170));
let _e857 = (*c_13);
param_171 = _e857;
param_172 = mix(vec3<f32>(0.935f, 0.915f, 0.86f), vec3<f32>(0.68f, 0.7f, 0.7f), vec3(_e854));
param_173 = _e852;
mtS_f((&param_171), (&param_172), (&param_173));
let _e858 = param_171;
(*c_13) = _e858;
phi_8287_ = (_e771 - 0.161f);
phi_8286_ = _e852;
} else {
let _e862 = (0.056f - ((7.5f * _e769) * _e769));
let _e865 = (((-3.4f * _e769) * _e769) - 0.001f);
let _e872 = (max(max((_e773 - _e862), (_e865 - _e773)), (_e769 - 0.09f)) * 0.8f);
param_174 = _e862;
param_175 = _e865;
param_176 = _e773;
let _e873 = mtM_f((&param_174), (&param_175), (&param_176));
let _e876 = (*c_13);
param_177 = _e876;
param_178 = mix(vec3<f32>(0.83f, 0.63f, 0.27f), vec3<f32>(0.62f, 0.36f, 0.19f), vec3(_e873));
param_179 = _e872;
mtS_f((&param_177), (&param_178), (&param_179));
let _e877 = param_177;
(*c_13) = _e877;
phi_8287_ = (_e771 - 0.142f);
phi_8286_ = _e872;
}
let _e880 = phi_8287_;
let _e882 = phi_8286_;
param_180 = _e882;
let _e883 = mtI_f((&param_180));
let _e885 = (*q_7)[0u];
param_181 = (_e885 * (1f + ((60f * _e769) * _e769)));
param_182 = 0.0125f;
param_183 = 0.0006f;
let _e890 = mtR_f((&param_181), (&param_182), (&param_183));
let _e892 = (*c_13);
param_184 = _e892;
param_185 = ((0.2f * _e883) * _e890);
mtE_f((&param_184), (&param_185));
let _e893 = param_184;
(*c_13) = _e893;
let _e894 = (*q_7);
param_186 = _e894;
param_187 = vec2<f32>(-1f, 0.078f);
param_188 = vec2<f32>(1f, 0.089f);
let _e895 = mtBox_f((&param_186), (&param_187), (&param_188));
let _e898 = (*q_7)[1u];
let _e903 = (*c_13);
param_189 = _e903;
param_190 = vec3<f32>(0.935f, 0.915f, 0.86f);
param_191 = max(_e895, ((_e769 - 0.092f) + ((_e898 - 0.078f) * 1.4f)));
mtS_f((&param_189), (&param_190), (&param_191));
let _e904 = param_189;
(*c_13) = _e904;
let _e905 = (*q_7)[0u];
param_192 = vec2<f32>(_e905, _e880);
param_193 = vec2<f32>(-0.0012f, 0f);
param_194 = vec2<f32>(0.0012f, 0.03f);
let _e907 = mtBox_f((&param_192), (&param_193), (&param_194));
let _e908 = (*q_7)[0u];
param_195 = min(_e907, (length(vec2<f32>(_e908, (_e880 - 0.009f))) - 0.005f));
let _e914 = mtI_f((&param_195));
let _e915 = (*c_13);
param_196 = _e915;
param_197 = vec3<f32>(0.92f, 0.72f, 0.28f);
param_198 = _e914;
mtY_f((&param_196), (&param_197), (&param_198));
let _e916 = param_196;
(*c_13) = _e916;
return;
}
fn mtMer_f(s_2: ptr<function, f32>, T_1: ptr<function, f32>) -> f32 {
let _e699 = (*s_2);
let _e700 = (*T_1);
let _e709 = (*T_1);
let _e711 = mtPx;
return dot(clamp((vec3<f32>(0.5f, 0.5f, 0.5f) + ((((vec3<f32>(0.84f, 0.58f, 0.3f) - vec3((abs((fract((_e699 / _e700)) - 0.5f)) * 2f))) * 0.5f) * _e709) / vec3(_e711))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.33f, 0.33f, 0.33f));
}
fn mtWall_f(c_14: ptr<function, vec3<f32>>, q_8: ptr<function, vec2<f32>>, x_1: ptr<function, vec2<f32>>, lo_1: ptr<function, f32>, hi_1: ptr<function, f32>) {
var param_199: f32;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: vec3<f32>;
var param_210: f32;
let _e714 = (*lo_1);
let _e716 = (*q_8)[1u];
let _e718 = (*q_8)[1u];
let _e719 = (*hi_1);
let _e722 = (*q_8)[0u];
param_199 = _e722;
param_200 = 0.0286f;
let _e723 = mtMer_f((&param_199), (&param_200));
let _e728 = (*x_1)[0u];
let _e729 = (*q_8)[0u];
let _e731 = (*q_8)[0u];
let _e733 = (*x_1)[1u];
let _e736 = max(max((_e714 - _e716), ((_e718 - _e719) - (0.013f * _e723))), max((_e728 - _e729), (_e731 - _e733)));
let _e737 = (*c_14);
param_201 = _e737;
param_202 = vec3<f32>(0.90695f, 0.88755f, 0.8342f);
param_203 = _e736;
mtS_f((&param_201), (&param_202), (&param_203));
let _e738 = param_201;
(*c_14) = _e738;
param_204 = _e736;
let _e739 = mtI_f((&param_204));
let _e741 = (*q_8)[1u];
let _e742 = (*hi_1);
param_205 = ((_e741 - _e742) + 0.005f);
param_206 = 0.0006f;
let _e745 = mtL_f((&param_205), (&param_206));
let _e746 = (*q_8)[1u];
let _e747 = (*lo_1);
param_207 = ((_e746 - _e747) - 0.008f);
param_208 = 0.0006f;
let _e750 = mtL_f((&param_207), (&param_208));
let _e753 = (*c_14);
param_209 = _e753;
param_210 = ((0.45f * _e739) * max(_e745, _e750));
mtE_f((&param_209), (&param_210));
let _e754 = param_209;
(*c_14) = _e754;
return;
}
fn mtPalace_f(c_15: ptr<function, vec3<f32>>, q_9: ptr<function, vec2<f32>>, rest: ptr<function, f32>) {
var param_211: vec3<f32>;
var param_212: vec2<f32>;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: f32;
var param_222: f32;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: f32;
var k_3: vec2<f32>;
var pc_1: vec4<f32>;
var param_233: vec2<f32>;
var param_234: vec3<f32>;
var param_235: vec3<f32>;
var param_236: f32;
var param_237: vec3<f32>;
var param_238: vec2<f32>;
var param_239: bool;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: vec3<f32>;
var param_256: f32;
var dm: vec2<f32>;
var param_257: f32;
var param_258: vec3<f32>;
var param_259: vec3<f32>;
var param_260: f32;
var w_3: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: vec3<f32>;
var param_269: vec3<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: vec3<f32>;
var param_274: vec3<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: vec3<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: vec3<f32>;
var param_286: f32;
var param_287: vec2<f32>;
var param_288: f32;
var phi_8288_: vec3<f32>;
var phi_8289_: f32;
var phi_8290_: f32;
var phi_8291_: vec3<f32>;
let _e783 = (*q_9)[0u];
let _e784 = abs(_e783);
let _e786 = (*q_9)[1u];
let _e787 = (*rest);
let _e789 = given.uCue;
let _e792 = clamp((_e787 + (1.2f * _e789)), 0f, 1f);
if (((_e784 > 0.41f) || (_e786 < -0.02f)) || (_e786 > 0.62f)) {
return;
}
let _e798 = mtAmb;
let _e802 = given.uKind[1i];
let _e806 = (*c_15);
param_211 = _e806;
let _e807 = (*q_9);
param_212 = _e807;
param_213 = vec2<f32>(-0.33f, 0.33f);
param_214 = 0.2f;
param_215 = 0.25f;
mtWall_f((&param_211), (&param_212), (&param_213), (&param_214), (&param_215));
let _e808 = param_211;
(*c_15) = _e808;
let _e809 = (_e786 - 0.13f);
let _e821 = (*c_15);
param_216 = _e821;
param_217 = (vec3<f32>(0.8f, 0.765f, 0.69f) * (0.94f + (0.5f * _e809)));
param_218 = max(max((0.13f - _e786), (_e786 - 0.232f)), ((_e784 - (0.2f + (1.3f * _e809))) * 0.61f));
mtS_f((&param_216), (&param_217), (&param_218));
let _e822 = param_216;
(*c_15) = _e822;
let _e825 = (0.135f + (0.9f * (_e786 - 0.165f)));
let _e831 = max(max((0.163f - _e786), (_e786 - 0.212f)), ((_e784 - _e825) * 0.74f));
let _e832 = (*c_15);
param_219 = _e832;
param_220 = vec3<f32>(0.66f, 0.22f, 0.17f);
param_221 = _e831;
mtS_f((&param_219), (&param_220), (&param_221));
let _e833 = param_219;
(*c_15) = _e833;
param_222 = (_e831 + 0.006f);
let _e835 = mtI_f((&param_222));
let _e836 = (*c_15);
param_223 = _e836;
param_224 = vec3<f32>(0.22f, 0.34f, 0.4f);
param_225 = _e835;
mtY_f((&param_223), (&param_224), (&param_225));
let _e837 = param_223;
(*c_15) = _e837;
param_226 = (_e831 + 0.008f);
let _e839 = mtI_f((&param_226));
let _e841 = (*q_9)[0u];
param_227 = 0.2f;
param_228 = 0.1f;
param_229 = length((fract(vec2<f32>(((_e841 / max(_e825, 0.05f)) * 11f), ((_e786 - 0.163f) * 95f))) - vec2<f32>(0.5f, 0.5f)));
let _e851 = mtM_f((&param_227), (&param_228), (&param_229));
let _e853 = (*c_15);
param_230 = _e853;
param_231 = vec3<f32>(0.86f, 0.72f, 0.42f);
param_232 = ((0.7f * _e839) * _e851);
mtY_f((&param_230), (&param_231), (&param_232));
let _e854 = param_230;
(*c_15) = _e854;
let _e855 = (*q_9)[0u];
let _e859 = (clamp(floor((_e855 * 22.222221f)), -3f, 2f) + 0.5f);
let _e860 = (*q_9);
let _e867 = (_e860 - vec2<f32>((0.045f * _e859), (0.188f + (0.005f * sin((_e859 * 2.4f))))));
k_3 = _e867;
param_233 = vec2<f32>(((_e859 * 0.16666667f) + 0.5f), 0.7f);
let _e871 = piece_f((&param_233));
pc_1 = _e871;
let _e876 = pc_1[3u];
let _e880 = k_3[1u];
let _e883 = pc_1[3u];
if (_e859 < -1f) {
phi_8288_ = vec3<f32>(0.8f, 0.62f, 0.3f);
} else {
phi_8288_ = select(vec3<f32>(0.56f, 0.62f, 0.5f), vec3<f32>(0.78f, 0.36f, 0.3f), vec3((_e859 < 1f)));
}
let _e892 = phi_8288_;
let _e893 = pc_1;
let _e895 = pc_1[3u];
let _e899 = pc_1[3u];
let _e903 = (*c_15);
param_234 = _e903;
param_235 = mix(_e892, (_e893.xyz / vec3(max(_e895, 0.05f))), vec3((0.8f * _e899)));
param_236 = max(((length((_e867 * vec2<f32>(1f, 1.5f))) - 0.0125f) - (0.006f * _e876)), ((abs(_e880) - 0.0085f) - (0.004f * _e883)));
mtS_f((&param_234), (&param_235), (&param_236));
let _e904 = param_234;
(*c_15) = _e904;
let _e905 = (*q_9)[0u];
let _e906 = (*q_9)[0u];
let _e912 = (*q_9)[0u];
let _e915 = given.uMic;
let _e917 = given.uKeys;
let _e922 = (*c_15);
param_237 = _e922;
param_238 = vec2<f32>((_e905 - select(0.245f, -0.245f, (_e906 < 0f))), (_e786 - 0.2f));
param_239 = (_e912 < 0f);
param_240 = clamp((_e792 + (0.7f * (_e915 + _e917))), 0f, 1f);
mtPav_f((&param_237), (&param_238), (&param_239), (&param_240));
let _e923 = param_237;
(*c_15) = _e923;
let _e924 = (_e784 - 0.2f);
let _e927 = (_e786 - (0.77f * max(_e924, 0f)));
let _e928 = (_e924 > 0f);
let _e929 = select(0.08f, 0.065f, _e928);
if _e928 {
phi_8289_ = ((fract((_e924 / _e929)) - 0.5f) * _e929);
} else {
let _e934 = (*q_9)[0u];
phi_8289_ = ((fract(((_e934 / _e929) + 0.5f)) - 0.5f) * _e929);
}
let _e941 = phi_8289_;
let _e942 = (_e924 < 0f);
let _e944 = (_e942 && (_e784 < 0.04f));
if _e928 {
phi_8290_ = _e924;
} else {
let _e947 = (*q_9)[0u];
phi_8290_ = _e947;
}
let _e949 = phi_8290_;
param_241 = _e949;
param_242 = select(0.0333f, 0.026f, _e928);
let _e951 = mtMer_f((&param_241), (&param_242));
let _e956 = max(max(-(_e927), ((_e927 - 0.134f) - (0.017f * _e951))), (_e784 - 0.33f));
if _e942 {
phi_8291_ = (vec3<f32>(0.935f, 0.915f, 0.86f) * (0.96f + (0.3f * _e786)));
} else {
let _e960 = (*q_9)[0u];
phi_8291_ = (select(vec3<f32>(0.83f, 0.79f, 0.7f), vec3<f32>(0.68f, 0.69f, 0.68f), vec3((_e960 < 0f))) * (0.95f + (0.5f * _e924)));
}
let _e968 = phi_8291_;
let _e969 = (*c_15);
param_243 = _e969;
param_244 = _e968;
param_245 = _e956;
mtS_f((&param_243), (&param_244), (&param_245));
let _e970 = param_243;
(*c_15) = _e970;
param_246 = _e956;
let _e971 = mtI_f((&param_246));
let _e972 = (*c_15);
let _e974 = (*rest);
(*c_15) = mix(_e972, vec3<f32>(1f, 0.78f, 0.45f), vec3(((_e971 * ((0.28f * _e789) + (0.06f * _e974))) * (1f - clamp((_e927 * 5f), 0f, 1f)))));
param_247 = _e924;
param_248 = 0.0008f;
let _e984 = mtL_f((&param_247), (&param_248));
param_249 = (_e927 - 0.126f);
param_250 = 0.0007f;
let _e987 = mtL_f((&param_249), (&param_250));
param_251 = (_e927 - 0.112f);
param_252 = 0.0007f;
let _e989 = mtL_f((&param_251), (&param_252));
param_253 = (_e927 - 0.012f);
param_254 = 0.0007f;
let _e991 = mtL_f((&param_253), (&param_254));
let _e997 = (*c_15);
param_255 = _e997;
param_256 = (_e971 * max((0.7f * _e984), (0.5f * max(_e987, max(_e989, _e991)))));
mtE_f((&param_255), (&param_256));
let _e998 = param_255;
(*c_15) = _e998;
let _e999 = (*q_9)[0u];
dm = abs(vec2<f32>(((fract((_e999 * 60f)) - 0.5f) * 0.016666668f), (_e927 - 0.119f)));
let _e1008 = dm[0u];
let _e1010 = dm[1u];
param_257 = ((_e1008 + _e1010) - 0.0042f);
let _e1013 = mtI_f((&param_257));
let _e1015 = (*c_15);
param_258 = _e1015;
param_259 = vec3<f32>(0.7f, 0.26f, 0.18f);
param_260 = (_e971 * _e1013);
mtY_f((&param_258), (&param_259), (&param_260));
let _e1016 = param_258;
(*c_15) = _e1016;
let _e1019 = vec2<f32>(_e941, (_e927 - select(0.028f, 0.012f, _e944)));
w_3 = _e1019;
param_261 = _e1019;
param_262 = vec2<f32>(-0.025f, -0.005f);
param_263 = vec2<f32>(0.025f, select(0.076f, 0.092f, _e944));
let _e1022 = mtBox_f((&param_261), (&param_262), (&param_263));
param_264 = _e1019;
param_265 = select(0.0175f, 0.0135f, _e928);
param_266 = select(0.042f, 0.055f, _e944);
let _e1025 = mtArch_f((&param_264), (&param_265), (&param_266));
param_267 = _e1022;
let _e1026 = mtI_f((&param_267));
let _e1030 = (*c_15);
param_268 = _e1030;
param_269 = vec3<f32>(0.86f, 0.8f, 0.66f);
param_270 = ((0.8f * _e1026) * step(_e924, 0f));
mtY_f((&param_268), (&param_269), (&param_270));
let _e1031 = param_268;
(*c_15) = _e1031;
let _e1032 = (*c_15);
param_271 = _e1025;
let _e1033 = mtI_f((&param_271));
(*c_15) = mix(_e1032, mix((vec3<f32>(0.19f, 0.14f, 0.14f) * _e798), mix(vec3<f32>(1f, 0.8f, 0.4f), _e802, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(_e792)), vec3((_e1033 * _e971)));
if _e944 {
param_272 = (_e1025 + 0.003f);
let _e1038 = mtI_f((&param_272));
let _e1045 = (*c_15);
param_273 = _e1045;
param_274 = vec3<f32>(0.5f, 0.3f, 0.17f);
param_275 = ((_e1038 * step(0.003f, abs(_e941))) * (1f - (0.8f * _e792)));
mtY_f((&param_273), (&param_274), (&param_275));
let _e1046 = param_273;
(*c_15) = _e1046;
} else {
let _e1048 = w_3[1u];
param_276 = max(_e1025, (_e1048 - 0.018f));
let _e1051 = mtI_f((&param_276));
let _e1053 = (*q_9)[0u];
param_277 = _e1053;
param_278 = 0.0055f;
param_279 = 0.0012f;
let _e1054 = mtR_f((&param_277), (&param_278), (&param_279));
let _e1058 = (*c_15);
param_280 = _e1058;
param_281 = _e968;
param_282 = ((_e1051 * _e971) * (0.3f + (0.7f * _e1054)));
mtY_f((&param_280), (&param_281), (&param_282));
let _e1059 = param_280;
(*c_15) = _e1059;
}
param_283 = _e1025;
param_284 = 0.0008f;
let _e1060 = mtL_f((&param_283), (&param_284));
let _e1063 = (*c_15);
param_285 = _e1063;
param_286 = ((0.7f * _e1060) * _e971);
mtE_f((&param_285), (&param_286));
let _e1064 = param_285;
(*c_15) = _e1064;
let _e1065 = (*q_9)[0u];
let _e1069 = (clamp(floor((_e1065 * 30.03003f)), -6f, 5f) + 0.5f);
let _e1070 = (*q_9);
let _e1073 = (_e1070 - vec2<f32>((_e1069 * 0.0333f), 0.158f));
param_287 = vec2<f32>(((_e1069 * 0.083333336f) + 0.5f), 0.42f);
let _e1077 = piece_f((&param_287));
pc_1 = _e1077;
let _e1079 = pc_1[3u];
let _e1083 = mix(vec3<f32>(1f, 0.8f, 0.45f), (_e1077.xyz / vec3(max(_e1079, 0.05f))), vec3<f32>(0.5f, 0.5f, 0.5f));
let _e1084 = (*c_15);
let _e1090 = pc_1[3u];
param_288 = ((length(((_e1073 * vec2<f32>(1.7f, 1f)) - vec2<f32>(0f, 0.003f))) - 0.0035f) - (0.005f * _e1090));
let _e1093 = mtI_f((&param_288));
let _e1094 = pc_1[3u];
let _e1096 = (*rest);
(*c_15) = mix(_e1084, mix(_e1083, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((_e1093 * clamp(((_e1094 * 2f) + (0.5f * _e1096)), 0f, 1f))));
let _e1103 = pc_1[3u];
let _e1106 = given.uEnergy;
let _e1110 = dot(_e1073, _e1073);
let _e1115 = (*c_15);
(*c_15) = (_e1115 + (((_e1083 * _e1103) * (0.12f + (0.25f * _e1106))) * exp((_e1110 * -1600f))));
return;
}
fn mtTree_f(c_16: ptr<function, vec3<f32>>, q_10: ptr<function, vec2<f32>>, h_3: ptr<function, f32>, kind: ptr<function, f32>, seed: ptr<function, f32>) {
var k_4: vec2<f32>;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: f32;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: vec3<f32>;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: vec3<f32>;
var param_307: vec3<f32>;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: vec3<f32>;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: vec3<f32>;
var param_317: vec3<f32>;
var param_318: f32;
var param_319: f32;
var param_320: vec3<f32>;
var param_321: vec3<f32>;
var param_322: f32;
var g_1: vec2<f32>;
var param_323: vec2<f32>;
var param_324: f32;
var param_325: vec2<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: vec3<f32>;
var param_331: vec3<f32>;
var param_332: f32;
var phi_2020_: bool;
var phi_2028_: bool;
var phi_2038_: bool;
var phi_8292_: f32;
var phi_8296_: f32;
var phi_8295_: f32;
var phi_8293_: f32;
let _e748 = (*h_3);
let _e749 = (_e748 < 0.01f);
phi_2020_ = _e749;
if !(_e749) {
let _e752 = (*q_10)[0u];
let _e754 = (*h_3);
phi_2020_ = (abs(_e752) > (_e754 * 0.75f));
}
let _e758 = phi_2020_;
phi_2028_ = _e758;
if !(_e758) {
let _e761 = (*q_10)[1u];
phi_2028_ = (_e761 < -0.01f);
}
let _e764 = phi_2028_;
phi_2038_ = _e764;
if !(_e764) {
let _e767 = (*q_10)[1u];
let _e768 = (*h_3);
phi_2038_ = (_e767 > (_e768 * 1.15f));
}
let _e772 = phi_2038_;
if _e772 {
return;
}
let _e774 = given.uTime;
let _e776 = (*seed);
let _e782 = given.uLow;
let _e787 = (*q_10)[1u];
let _e789 = (*q_10)[1u];
let _e791 = (*h_3);
let _e794 = (*q_10)[0u];
(*q_10)[0u] = (_e794 + (((((0.036f * sin(((_e774 * 0.37f) + (_e776 * 9f)))) * (1f + (1.5f * _e782))) * _e787) * _e789) / _e791));
let _e796 = (*q_10);
let _e797 = (*kind);
if (_e797 < 1.5f) {
let _e799 = (*h_3);
phi_8292_ = (_e799 * 0.46f);
} else {
let _e801 = (*h_3);
phi_8292_ = (_e801 * 0.66f);
}
let _e804 = phi_8292_;
let _e806 = (_e796 - vec2<f32>(0f, _e804));
k_4 = _e806;
let _e808 = k_4[0u];
let _e810 = k_4[1u];
let _e812 = atan2(_e808, (_e810 + 0.00001f));
let _e813 = length(_e806);
let _e814 = (*q_10)[1u];
let _e815 = (*h_3);
let _e817 = clamp((_e814 / _e815), 0f, 1f);
let _e818 = (*kind);
let _e820 = (*kind);
let _e825 = (*h_3);
let _e826 = (*kind);
let _e831 = (*q_10);
param_289 = _e831;
param_290 = vec2<f32>(-0.0055f, -0.004f);
param_291 = vec2<f32>(0.0055f, (_e825 * select(0.5f, 0.1f, (_e826 < 0.5f))));
let _e832 = mtBox_f((&param_289), (&param_290), (&param_291));
param_292 = _e832;
let _e833 = mtI_f((&param_292));
let _e834 = (*c_16);
param_293 = _e834;
param_294 = select(vec3<f32>(0.34f, 0.24f, 0.18f), vec3<f32>(0.52f, 0.56f, 0.36f), vec3(((_e818 < 1.5f) && (_e820 > 0.5f))));
param_295 = _e833;
mtY_f((&param_293), (&param_294), (&param_295));
let _e835 = param_293;
(*c_16) = _e835;
let _e836 = (*kind);
if (_e836 < 0.5f) {
let _e838 = (*q_10)[0u];
let _e840 = (*h_3);
let _e851 = (*q_10)[1u];
let _e852 = (*h_3);
let _e855 = (max((abs(_e838) - ((((0.2f * _e840) * sqrt(_e817)) * (1f - (_e817 * _e817))) * (1.3f - (0.4f * _e817)))), (_e851 - _e852)) * 0.9f);
let _e856 = (*q_10)[0u];
let _e857 = (*h_3);
param_296 = -0.1f;
param_297 = 0.1f;
param_298 = (_e856 / _e857);
let _e859 = mtM_f((&param_296), (&param_297), (&param_298));
param_299 = _e855;
let _e862 = mtI_f((&param_299));
let _e863 = (*c_16);
param_300 = _e863;
param_301 = mix(vec3<f32>(0.1f, 0.19f, 0.15f), vec3<f32>(0.2f, 0.33f, 0.22f), vec3(_e859));
param_302 = _e862;
mtY_f((&param_300), (&param_301), (&param_302));
let _e864 = param_300;
(*c_16) = _e864;
phi_8295_ = _e855;
} else {
let _e865 = (*kind);
if (_e865 < 1.5f) {
let _e870 = (*h_3);
let _e875 = (_e812 - (((((sign(_e812) * 1.15f) * _e813) / _e870) * abs(_e812)) * 0.8f));
let _e879 = clamp(floor(((_e875 * 2.2727273f) + 0.5f)), -3f, 3f);
let _e880 = (*h_3);
let _e881 = (*seed);
param_303 = ((_e881 * 3f) + _e879);
let _e884 = hash11_f((&param_303));
let _e887 = (_e880 * (0.56f + (0.14f * _e884)));
let _e890 = ((_e875 - (_e879 * 0.44f)) * _e813);
let _e892 = clamp((_e813 / _e887), 0f, 1f);
let _e894 = (*h_3);
let _e903 = (max((abs(_e890) - ((0.2f * _e894) * sqrt((_e892 * (1f - _e892))))), (_e813 - _e887)) * 0.8f);
let _e904 = (*seed);
param_304 = (_e904 + (_e879 * 1.7f));
let _e907 = hash11_f((&param_304));
param_305 = _e903;
let _e914 = mtI_f((&param_305));
let _e915 = (*c_16);
param_306 = _e915;
param_307 = mix(vec3<f32>(0.24f, 0.4f, 0.22f), vec3<f32>(0.5f, 0.62f, 0.3f), vec3(((0.6f * _e907) + (0.4f * step(0f, _e890)))));
param_308 = _e914;
mtY_f((&param_306), (&param_307), (&param_308));
let _e916 = param_306;
(*c_16) = _e916;
param_309 = _e903;
param_310 = 0.0006f;
let _e917 = mtL_f((&param_309), (&param_310));
let _e919 = (*c_16);
param_311 = _e919;
param_312 = (0.6f * _e917);
mtE_f((&param_311), (&param_312));
let _e920 = param_311;
(*c_16) = _e920;
param_313 = _e903;
let _e921 = mtI_f((&param_313));
param_314 = _e890;
param_315 = 0.0008f;
let _e922 = mtL_f((&param_314), (&param_315));
let _e924 = (*c_16);
param_316 = _e924;
param_317 = vec3<f32>(0.78f, 0.82f, 0.52f);
param_318 = (_e921 * _e922);
mtY_f((&param_316), (&param_317), (&param_318));
let _e925 = param_316;
(*c_16) = _e925;
phi_8296_ = _e903;
} else {
let _e926 = (*h_3);
let _e928 = (*seed);
let _e935 = (_e813 - (_e926 * (0.36f + (0.025f * sin(((_e812 * 7f) + (_e928 * 5f)))))));
param_319 = _e935;
let _e936 = mtI_f((&param_319));
let _e937 = (*c_16);
param_320 = _e937;
param_321 = vec3<f32>(0.13f, 0.22f, 0.15f);
param_322 = _e936;
mtY_f((&param_320), (&param_321), (&param_322));
let _e938 = param_320;
(*c_16) = _e938;
phi_8296_ = _e935;
}
let _e940 = phi_8296_;
phi_8295_ = _e940;
}
let _e942 = phi_8295_;
let _e943 = (*kind);
let _e945 = (*kind);
if ((_e943 < 0.5f) || (_e945 > 1.5f)) {
let _e948 = (*kind);
let _e951 = (*kind);
g_1 = (_e806 * vec2<f32>(select(92f, 160f, (_e948 < 0.5f)), select(92f, 70f, (_e951 < 0.5f))));
let _e957 = g_1[1u];
let _e965 = g_1[0u];
g_1[0u] = (_e965 + (0.5f * floor((_e957 - (floor((_e957 / 2f)) * 2f)))));
let _e967 = g_1;
let _e968 = floor(_e967);
let _e969 = (*seed);
param_323 = (_e968 + vec2(_e969));
let _e972 = hash21_f((&param_323));
let _e975 = (*kind);
if (_e975 < 0.5f) {
let _e977 = k_4[0u];
let _e979 = (*h_3);
phi_8293_ = ((-2f * _e977) / _e979);
} else {
phi_8293_ = _e812;
}
let _e982 = phi_8293_;
param_324 = ((1.5f * (_e972 - 0.5f)) + _e982);
let _e984 = rot_f((&param_324));
let _e985 = g_1;
let _e989 = k_4[1u];
let _e991 = k_4[0u];
let _e995 = (*h_3);
param_325 = _e968;
let _e999 = hash21_f((&param_325));
param_326 = (_e942 + 0.002f);
let _e1006 = mtI_f((&param_326));
param_327 = 0.1f;
param_328 = -0.15f;
param_329 = (length(((_e984 * (fract(_e985) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>(2.2f, 1f))) - 0.42f);
let _e1010 = mtM_f((&param_327), (&param_328), (&param_329));
let _e1012 = (*c_16);
param_330 = _e1012;
param_331 = mix(vec3<f32>(0.2f, 0.33f, 0.2f), vec3<f32>(0.48f, 0.57f, 0.31f), vec3((clamp((0.5f + ((1.3f * ((_e989 * 0.6f) + (0.5f * _e991))) / _e995)), 0f, 1f) * (0.5f + (0.5f * _e999)))));
param_332 = (_e1006 * _e1010);
mtY_f((&param_330), (&param_331), (&param_332));
let _e1013 = param_330;
(*c_16) = _e1013;
}
return;
}
fn mtRocks_f(c_17: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, base: ptr<function, f32>, k_5: ptr<function, f32>) {
var param_333: vec2<f32>;
var param_334: f32;
var param_335: vec2<f32>;
var param_336: vec3<f32>;
var param_337: vec3<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: vec3<f32>;
var param_346: vec3<f32>;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: vec3<f32>;
var param_351: f32;
var param_352: vec2<f32>;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: vec3<f32>;
var param_360: vec3<f32>;
var param_361: f32;
var phi_8339_: i32;
var phi_8340_: vec3<f32>;
var phi_8341_: vec3<f32>;
phi_8339_ = 9i;
loop {
let _e731 = phi_8339_;
if (_e731 >= 0i) {
let _e733 = f32(_e731);
let _e735 = floor((_e733 * 0.5f));
let _e737 = (0.15f + (0.035f * _e735));
let _e739 = (*p_4)[0u];
let _e748 = (((_e739 / _e737) + (_e735 * 0.37f)) + (0.5f * (_e733 - (floor((_e733 / 2f)) * 2f))));
let _e749 = floor(_e748);
let _e751 = ((_e748 - _e749) - 0.5f);
let _e752 = (_e751 * 2f);
param_333 = vec2<f32>(_e749, (_e733 + 4f));
let _e755 = hash21_f((&param_333));
let _e764 = (*base);
let _e765 = (*k_5);
let _e775 = (*p_4)[1u];
let _e780 = (((_e751 * 0.68f) * _e752) * _e752);
let _e787 = (*p_4)[1u];
let _e793 = ((((_e775 - ((_e764 + (_e765 * ((0.03f + ((_e735 * 0.088f) * (0.55f + (0.45f * sin((((_e735 * 1.3f) + ((_e749 * _e737) * 2.6f)) + 1.2f)))))) + (0.05f * _e755)))) - 0.02f)) + (_e737 * (_e752 * (_e751 + _e780)))) * 0.7f) - (0.006f * sin(((_e787 * 70f) + (_e755 * 20f)))));
if (_e755 < 0.3f) {
phi_8341_ = vec3<f32>(0.83f, 0.56f, 0.5f);
} else {
if (_e755 < 0.6f) {
phi_8340_ = vec3<f32>(0.72f, 0.6f, 0.68f);
} else {
phi_8340_ = select(vec3<f32>(0.56f, 0.63f, 0.55f), vec3<f32>(0.86f, 0.74f, 0.52f), vec3((_e755 < 0.8f)));
}
let _e800 = phi_8340_;
phi_8341_ = _e800;
}
let _e802 = phi_8341_;
let _e805 = (((_e749 * 3f) + _e733) + 64f);
let _e813 = given.uBands[i32((_e805 - (floor((_e805 / 16f)) * 16f)))];
let _e814 = mtN;
let _e815 = (_e813 * _e814);
let _e819 = given.uKind[(_e731 / 2i)];
let _e825 = (mix(_e802, ((_e819 * 0.8f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.94f + (0.3f * _e815)));
param_334 = _e793;
let _e826 = mtI_f((&param_334));
let _e827 = (*k_5);
let _e829 = (_e826 * step(0.001f, _e827));
let _e831 = given.uVar;
let _e840 = (*p_4);
param_335 = ((_e840 * vec2<f32>(40f, 9f)) + vec2((_e755 * 9f)));
let _e845 = noise_f((&param_335));
let _e849 = (*c_17);
param_336 = _e849;
param_337 = (((_e825 * select(0.62f, 1f, (_e831 < 0.5f))) * (0.62f + (0.38f * exp((_e793 * 9f))))) + vec3((0.03f * _e845)));
param_338 = _e829;
mtY_f((&param_336), (&param_337), (&param_338));
let _e850 = param_336;
(*c_17) = _e850;
param_339 = (_e793 + 0.004f);
param_340 = 0.0014f;
let _e856 = mtL_f((&param_339), (&param_340));
param_341 = (_e793 + 0.017f);
param_342 = 0.0008f;
let _e859 = mtL_f((&param_341), (&param_342));
param_343 = (_e793 + 0.033f);
param_344 = 0.0007f;
let _e863 = mtL_f((&param_343), (&param_344));
let _e867 = (*c_17);
param_345 = _e867;
param_346 = mix(_e825, vec3<f32>(0.97f, 0.93f, 0.85f), vec3<f32>(0.75f, 0.75f, 0.75f));
param_347 = ((_e829 * (1f + (0.8f * _e815))) * (((0.8f * _e856) + (0.4f * _e859)) + (0.25f * _e863)));
mtY_f((&param_345), (&param_346), (&param_347));
let _e868 = param_345;
(*c_17) = _e868;
param_348 = _e793;
param_349 = 0.0009f;
let _e869 = mtL_f((&param_348), (&param_349));
let _e871 = (*k_5);
let _e874 = (*c_17);
param_350 = _e874;
param_351 = ((0.7f * _e869) * step(0.001f, _e871));
mtE_f((&param_350), (&param_351));
let _e875 = param_350;
(*c_17) = _e875;
let _e876 = (*p_4);
param_352 = ((_e876 * vec2<f32>(105f, 130f)) + vec2((_e755 * 30f)));
let _e881 = noise_f((&param_352));
param_353 = 0.67f;
param_354 = 0.77f;
param_355 = _e881;
let _e882 = mtM_f((&param_353), (&param_354), (&param_355));
param_356 = -0.06f;
param_357 = -0.006f;
param_358 = _e793;
let _e884 = mtM_f((&param_356), (&param_357), (&param_358));
let _e888 = (*c_17);
param_359 = _e888;
param_360 = vec3<f32>(0.24f, 0.36f, 0.22f);
param_361 = (((_e829 * _e882) * _e884) * step(0.45f, _e755));
mtY_f((&param_359), (&param_360), (&param_361));
let _e889 = param_359;
(*c_17) = _e889;
continue;
} else {
break;
}
continuing {
phi_8339_ = (_e731 - 1i);
}
}
return;
}
fn mtKites_f(c_18: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, k_6: ptr<function, f32>) {
var o_1: vec2<f32>;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: vec3<f32>;
var param_369: vec3<f32>;
var param_370: f32;
var param_371: vec3<f32>;
var param_372: vec3<f32>;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: vec3<f32>;
var param_380: f32;
var t: vec2<f32>;
var param_381: f32;
var param_382: vec3<f32>;
var param_383: vec3<f32>;
var param_384: f32;
var phi_8344_: i32;
var phi_8345_: vec3<f32>;
phi_8344_ = 0i;
loop {
let _e726 = phi_8344_;
if (_e726 < 7i) {
let _e728 = f32(_e726);
let _e736 = (*k_6);
let _e737 = ((0.05f + (0.03f * fract((_e728 * 0.37f)))) * _e736);
let _e740 = mtHw;
let _e743 = given.uTime;
param_362 = ((0.3f * sin((_e728 * 3f))) + (0.12f * sin(((_e743 * 0.37f) + (_e728 * 1.7f)))));
let _e770 = rot_f((&param_362));
let _e771 = (*p_5);
let _e773 = (_e770 * (_e771 - vec2<f32>((((-0.8f + (1.65f * fract(((_e728 * 0.618f) + 0.2f)))) * _e740) + (0.03f * sin(((_e743 * 0.13f) + (_e728 * 2f))))), ((0.02f + (0.4f * fract(((_e728 * 0.414f) + 0.25f)))) + (0.02f * sin(((_e743 * 0.19f) + _e728)))))));
o_1 = _e773;
let _e774 = (*k_6);
let _e777 = o_1[0u];
let _e779 = o_1[1u];
let _e781 = o_1[1u];
let _e784 = o_1[1u];
param_363 = ((_e777 + ((0.25f * _e779) * _e781)) - ((0.1f * _e784) * sin(_e728)));
param_364 = 0.0006f;
let _e789 = mtL_f((&param_363), (&param_364));
let _e791 = o_1[1u];
param_365 = -0.9f;
param_366 = -0.2f;
let _e794 = o_1[1u];
param_367 = _e794;
let _e795 = mtM_f((&param_365), (&param_366), (&param_367));
let _e797 = (*c_18);
param_368 = _e797;
param_369 = vec3<f32>(0.96f, 0.93f, 0.86f);
param_370 = ((((0.7f * _e774) * _e789) * step(_e791, 0f)) * _e795);
mtY_f((&param_368), (&param_369), (&param_370));
let _e798 = param_368;
(*c_18) = _e798;
let _e799 = o_1[0u];
let _e801 = o_1[1u];
let _e806 = (((abs(_e799) + (abs(_e801) * 0.86f)) - _e737) * 0.75f);
let _e816 = given.uKind[(_e726 - (i32(floor((f32(_e726) / f32(5i)))) * 5i))];
let _e817 = mix(_e816, vec3<f32>(0.95f, 0.85f, 0.7f), vec3<f32>(0.25f, 0.25f, 0.25f));
let _e818 = o_1[0u];
if (_e818 > 0f) {
phi_8345_ = _e817;
} else {
phi_8345_ = mix(_e817, vec3<f32>(0.97f, 0.94f, 0.88f), vec3<f32>(0.75f, 0.75f, 0.75f));
}
let _e822 = phi_8345_;
let _e823 = (*c_18);
param_371 = _e823;
param_372 = _e822;
param_373 = _e806;
mtS_f((&param_371), (&param_372), (&param_373));
let _e824 = param_371;
(*c_18) = _e824;
param_374 = _e806;
let _e825 = mtI_f((&param_374));
let _e827 = o_1[0u];
param_375 = _e827;
param_376 = 0.0009f;
let _e828 = mtL_f((&param_375), (&param_376));
let _e829 = o_1[1u];
let _e830 = o_1[0u];
let _e832 = o_1[0u];
param_377 = (_e829 + ((6f * _e830) * _e832));
param_378 = 0.0008f;
let _e835 = mtL_f((&param_377), (&param_378));
let _e838 = (*c_18);
param_379 = _e838;
param_380 = ((0.6f * _e825) * max(_e828, _e835));
mtE_f((&param_379), (&param_380));
let _e839 = param_379;
(*c_18) = _e839;
let _e840 = o_1[1u];
t = (_e773 - vec2<f32>((0.008f * sin(((_e840 * 60f) + (_e743 * 1.1f)))), (_e737 * -1.16f)));
let _e851 = t[0u];
let _e855 = t[1u];
let _e862 = t[1u];
let _e863 = (_e737 * 0.6f);
param_381 = max(((abs(_e851) - 0.003f) - (0.006f * abs((fract((_e855 * 28f)) - 0.5f)))), (abs((_e862 + _e863)) - _e863));
let _e868 = mtI_f((&param_381));
let _e869 = (*c_18);
param_382 = _e869;
param_383 = _e817;
param_384 = _e868;
mtY_f((&param_382), (&param_383), (&param_384));
let _e870 = param_382;
(*c_18) = _e870;
continue;
} else {
break;
}
continuing {
phi_8344_ = (_e726 + 1i);
}
}
return;
}
fn mtFire_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_385: vec2<f32>;
var o_2: vec2<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var phi_8348_: vec3<f32>;
var phi_8347_: i32;
var phi_8350_: f32;
var phi_8349_: i32;
var local_10: f32;
var phi_8354_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: f32;
phi_8348_ = vec3<f32>(0f, 0f, 0f);
phi_8347_ = 0i;
loop {
let _e710 = phi_8348_;
let _e712 = phi_8347_;
local_11 = _e710;
if (_e712 < 6i) {
let _e714 = f32(_e712);
let _e716 = given.uTime;
let _e719 = ((_e716 * 0.055f) + (_e714 * 0.171f));
let _e720 = floor(_e719);
let _e721 = (_e719 - _e720);
param_385 = vec2<f32>(_e714, ((_e720 - (floor((_e720 / 97f)) * 97f)) + 3f));
let _e728 = hash21_f((&param_385));
let _e736 = ((0.12f + (0.1f * fract((_e728 * 37f)))) * (1f - exp((-5f * _e721))));
let _e737 = (*p_6);
let _e744 = mtHw;
let _e754 = (_e737 - vec2<f32>(((-0.75f + (1.5f * fract(((_e714 * 0.618f) + (0.3f * _e728))))) * _e744), ((0.12f + (0.28f * fract((_e728 * 91f)))) - ((0.06f * _e721) * _e721))));
o_2 = _e754;
let _e755 = length(_e754);
if (_e755 > (_e736 + 0.03f)) {
phi_8354_ = _e710;
continue;
}
let _e761 = (14f + (8f * fract((_e728 * 7f))));
let _e763 = o_2[0u];
let _e765 = o_2[1u];
let _e775 = ((((fract((((atan2(_e763, _e765) * 0.15915494f) * _e761) + (_e728 * 9f))) - 0.5f) / _e761) * 6.2831855f) * _e755);
phi_8350_ = 0f;
phi_8349_ = 0i;
loop {
let _e777 = phi_8350_;
let _e779 = phi_8349_;
local_10 = _e777;
if (_e779 < 3i) {
let _e781 = f32(_e779);
let _e786 = (_e755 - (_e736 * (1f - (0.3f * _e781))));
local_12 = (_e777 + (exp((-(((_e775 * _e775) + (_e786 * _e786))) / (0.000012f + (0.000012f * f32((3i - _e779)))))) * (1f - (0.2f * _e781))));
continue;
} else {
break;
}
continuing {
let _e852 = local_12;
phi_8350_ = _e852;
phi_8349_ = (_e779 + 1i);
}
}
param_386 = (0.1f * _e736);
param_387 = _e736;
param_388 = _e755;
let _e807 = mtM_f((&param_386), (&param_387), (&param_388));
let _e810 = local_10;
let _e821 = given.uKind[(_e712 - (i32(floor((f32(_e712) / f32(5i)))) * 5i))];
param_389 = 0f;
param_390 = 0.12f;
param_391 = _e721;
let _e825 = mtM_f((&param_389), (&param_390), (&param_391));
param_392 = 1f;
param_393 = 0.45f;
param_394 = _e721;
let _e827 = mtM_f((&param_392), (&param_393), (&param_394));
let _e832 = given.uBands[(_e712 * 2i)];
let _e834 = mtN;
let _e838 = given.uHits;
phi_8354_ = (_e710 + (((((mix(_e821, vec3<f32>(1f, 0.74f, 0.36f), vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.62f) * (_e810 + ((0.4f * exp(((-(_e775) * _e775) * 160000f))) * _e807))) * _e825) * _e827) * ((0.75f + ((0.5f * _e832) * _e834)) + (0.6f * _e838))));
continue;
} else {
break;
}
continuing {
let _e844 = phi_8354_;
phi_8348_ = _e844;
phi_8347_ = (_e712 + 1i);
}
}
let _e847 = local_11;
return _e847;
}
fn mtEgret_f(c_19: ptr<function, vec3<f32>>, q_11: ptr<function, vec2<f32>>, s_3: ptr<function, f32>, flap: ptr<function, f32>, on_1: ptr<function, f32>) {
var param_395: vec2<f32>;
var param_396: vec2<f32>;
var param_397: vec2<f32>;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: vec3<f32>;
var param_402: vec3<f32>;
var param_403: f32;
let _e712 = (*q_11)[0u];
let _e713 = abs(_e712);
let _e714 = (*q_11)[0u];
let _e715 = (*s_3);
let _e718 = (*q_11)[1u];
let _e719 = vec2<f32>((_e714 * _e715), _e718);
let _e720 = (*q_11)[1u];
let _e721 = (*flap);
let _e727 = (*flap);
param_395 = _e719;
param_396 = vec2<f32>(0.008f, 0.001f);
param_397 = vec2<f32>(0.026f, 0.004f);
let _e744 = mtSeg_f((&param_395), (&param_396), (&param_397));
let _e747 = (*on_1);
param_398 = max((abs(((_e720 - (_e713 * (0.5f + (0.3f * _e721)))) + ((_e713 * _e713) * (11f + (7f * _e727))))) - (0.004f * sqrt(clamp((1f - (_e713 * 22.222221f)), 0f, 1f)))), (_e713 - 0.045f));
let _e748 = mtI_f((&param_398));
let _e749 = (*q_11);
param_399 = (length(_e749) - 0.0045f);
let _e752 = mtI_f((&param_399));
let _e753 = (*s_3);
param_400 = max(min((length((_e719 * vec2<f32>(0.36f, 1f))) - 0.0042f), (_e744 - 0.0016f)), (_e713 - 0.03f));
let _e757 = mtI_f((&param_400));
let _e762 = (*c_19);
param_401 = _e762;
param_402 = vec3<f32>(0.97f, 0.965f, 0.93f);
param_403 = (_e747 * max(_e748, max(_e752, (abs(_e753) * _e757))));
mtY_f((&param_401), (&param_402), (&param_403));
let _e763 = param_401;
(*c_19) = _e763;
return;
}
fn mtRoll_f(x_2: ptr<function, f32>) -> f32 {
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var phi_8298_: f32;
let _e707 = (*x_2);
let _e708 = mtHw;
let _e709 = (_e707 / _e708);
let _e712 = given.uOwn[1i];
let _e715 = sin(((_e709 * 3.6f) + 0.4f));
let _e716 = mtHw;
param_404 = -0.95f;
param_405 = 0.75f;
param_406 = _e709;
let _e719 = mtM_f((&param_404), (&param_405), (&param_406));
param_407 = 0.3f;
param_408 = 1.1f;
param_409 = _e709;
let _e721 = mtM_f((&param_407), (&param_408), (&param_409));
let _e732 = given.uPad;
let _e734 = mtN;
if (_e712 < 0f) {
phi_8298_ = (-0.62f * _e712);
} else {
param_410 = -0.5f;
param_411 = 1f;
param_412 = _e709;
let _e740 = mtM_f((&param_410), (&param_411), (&param_412));
phi_8298_ = ((-0.3f * _e712) * (1f + (0.5f * _e740)));
}
let _e745 = phi_8298_;
return (((0.25f + (clamp((_e716 * 1.25f), 0.35f, 1f) * (((0.4f * _e719) + (0.16f * _e721)) - (0.15f * sqrt(((_e715 * _e715) + 0.08f)))))) - ((0.085f * _e732) * _e734)) + _e745);
}
fn mtCloud_f(c_20: ptr<function, vec3<f32>>, x_3: ptr<function, f32>, n_1: ptr<function, f32>, roll: ptr<function, f32>) {
var param_413: f32;
var param_414: f32;
var top: vec3<f32>;
var param_415: vec2<f32>;
var o_3: vec2<f32>;
var param_416: f32;
var param_417: f32;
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
var param_428: f32;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var phi_8303_: f32;
var phi_8302_: f32;
var phi_8301_: f32;
var phi_8300_: f32;
var phi_8299_: i32;
var phi_8304_: f32;
var phi_8305_: f32;
var phi_8309_: f32;
var phi_8322_: f32;
var phi_8318_: f32;
var phi_8314_: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
let _e722 = (*x_3);
param_413 = (_e722 + 0.01f);
let _e724 = mtRoll_f((&param_413));
let _e725 = (*roll);
let _e728 = mtHw;
let _e730 = clamp((_e728 * 1.1235955f), 0.55f, 1.1f);
let _e731 = (0.135f * _e730);
let _e733 = given.uTime;
let _e737 = (*n_1);
let _e741 = floor(((_e737 / (_e730 * 0.062100004f)) + 1.3f));
let _e743 = (*n_1);
param_414 = ((_e730 * 0.040500004f) - _e743);
let _e745 = mtI_f((&param_414));
if (_e741 < 0f) {
return;
}
top = vec3<f32>(0f, 9f, -9f);
phi_8303_ = _e745;
phi_8302_ = 0f;
phi_8301_ = 0.5f;
phi_8300_ = _e741;
phi_8299_ = 0i;
loop {
let _e748 = phi_8303_;
let _e750 = phi_8302_;
let _e752 = phi_8301_;
let _e754 = phi_8300_;
let _e756 = phi_8299_;
local_13 = _e754;
local_14 = _e752;
local_15 = _e752;
local_16 = _e754;
local_17 = _e750;
local_18 = _e748;
local_19 = _e748;
local_20 = _e748;
if (_e756 < 4i) {
let _e759 = f32(_e756);
let _e762 = ((_e741 - 1f) + floor((_e759 * 0.5f)));
let _e769 = (((0.02f * sin((_e733 * 0.017f))) * (1f + (0.4f * sin(_e762)))) + ((_e762 * 0.437f) * _e731));
let _e770 = (*x_3);
let _e779 = (floor((((_e770 + _e769) / _e731) - 0.5f)) + (_e759 - (floor((_e759 / 2f)) * 2f)));
param_415 = vec2<f32>((_e779 + 80f), (_e762 + 2f));
let _e783 = hash21_f((&param_415));
if (_e762 < 1f) {
let _e786 = ((2f * _e779) + 64f);
let _e794 = given.uBands[i32((_e786 - (floor((_e786 / 16f)) * 16f)))];
phi_8304_ = _e794;
} else {
let _e796 = ((2f * _e779) + 65f);
let _e804 = given.uBands[i32((_e796 - (floor((_e796 / 16f)) * 16f)))];
phi_8304_ = _e804;
}
let _e806 = phi_8304_;
let _e807 = (*x_3);
let _e810 = (_e783 - 0.5f);
let _e815 = (*n_1);
o_3 = vec2<f32>(((_e807 + _e769) - (((_e779 + 0.5f) + (0.24f * _e810)) * _e731)), (_e815 - ((((_e762 * 0.46f) + 0.25f) + (0.2f * _e810)) * _e731)));
let _e824 = o_3[0u];
let _e827 = o_3[1u];
o_3[1u] = (_e827 + (((_e724 - _e725) * 100f) * _e824));
let _e832 = mtN;
let _e841 = (_e731 * (((0.5f + (0.25f * _e783)) + ((0.13f * _e806) * _e832)) + (0.02f * sin(((_e733 * 0.11f) + (_e783 * 40f))))));
let _e842 = o_3[1u];
if (_e842 > 0f) {
let _e844 = o_3[0u];
phi_8305_ = (abs(_e844) - _e841);
} else {
let _e847 = o_3;
phi_8305_ = (length(_e847) - _e841);
}
let _e851 = phi_8305_;
phi_8309_ = _e851;
if (_e762 < 0f) {
phi_8309_ = 1f;
}
let _e854 = phi_8309_;
param_416 = _e854;
let _e855 = mtI_f((&param_416));
local_21 = max(_e748, _e855);
phi_8322_ = _e750;
phi_8318_ = _e752;
phi_8314_ = _e754;
if (_e854 < 0f) {
let _e858 = o_3[0u];
let _e859 = o_3[1u];
top = vec3<f32>(atan2(_e858, (0.00001f - _e859)), _e841, _e854);
phi_8322_ = _e806;
phi_8318_ = _e783;
phi_8314_ = _e762;
}
let _e865 = phi_8322_;
let _e867 = phi_8318_;
let _e869 = phi_8314_;
local_22 = _e865;
local_23 = _e867;
local_24 = _e869;
continue;
} else {
break;
}
continuing {
let _e1029 = local_21;
phi_8303_ = _e1029;
let _e1032 = local_22;
phi_8302_ = _e1032;
let _e1035 = local_23;
phi_8301_ = _e1035;
let _e1038 = local_24;
phi_8300_ = _e1038;
phi_8299_ = (_e756 + 1i);
}
}
let _e872 = top[2u];
let _e875 = top[1u];
let _e876 = (-(_e872) / _e875);
let _e878 = local_13;
let _e880 = exp((-0.5f * _e878));
let _e882 = top[0u];
param_417 = 1.75f;
param_418 = 1.1f;
param_419 = abs(_e882);
let _e884 = mtM_f((&param_417), (&param_418), (&param_419));
let _e887 = given.uKind[1i];
let _e890 = given.uPad;
let _e892 = mtN;
let _e899 = given.uOwn[4i];
let _e909 = local_14;
let _e914 = local_15;
let _e928 = top[2u];
param_420 = (_e928 + 0.0022f);
param_421 = 0.0011f;
let _e930 = mtL_f((&param_420), (&param_421));
param_422 = (0.1f * (_e876 - 0.2f));
param_423 = 0.0008f;
let _e933 = mtL_f((&param_422), (&param_423));
param_424 = (0.1f * (_e876 - 0.36f));
param_425 = 0.0007f;
let _e937 = mtL_f((&param_424), (&param_425));
param_426 = (0.1f * (_e876 - 0.52f));
param_427 = 0.0006f;
let _e942 = mtL_f((&param_426), (&param_427));
let _e945 = top[0u];
param_428 = 1.4f;
param_429 = 0.8f;
param_430 = abs(_e945);
let _e947 = mtM_f((&param_428), (&param_429), (&param_430));
let _e950 = top[0u];
let _e951 = top[1u];
let _e957 = top[2u];
let _e958 = top[1u];
let _e964 = (*x_3);
let _e965 = mtHw;
let _e967 = given.uHits;
let _e973 = abs((_e964 - (_e965 * (0.15f - (0.8f * (1f - _e967))))));
let _e979 = given.uCue;
let _e982 = local_16;
let _e987 = clamp(((exp((_e973 * -5f)) * _e967) + ((0.8f * _e979) * exp(-(_e982)))), 0f, 1f);
let _e995 = mtF;
let _e996 = mtAmb;
param_431 = (length(vec2<f32>(((fract(((_e950 * _e951) * 117.64705f)) - 0.5f) * 0.0085f), (_e957 + (_e958 * 0.1f)))) - 0.0013f);
let _e1000 = mtI_f((&param_431));
let _e1008 = local_17;
let _e1012 = given.uTone;
let _e1018 = (*c_20);
let _e1020 = local_18;
let _e1022 = local_19;
let _e1024 = local_20;
(*c_20) = mix(_e1018, mix(mix(mix(((mix(mix(vec3<f32>(0.15f, 0.18f, 0.215f), (_e887 * 0.4f), vec3((0.2f + ((0.2f * _e890) * _e892)))), vec3<f32>(0.43f, 0.41f, 0.39f), vec3((0.8f * max(-(_e899), 0f)))) * (0.8f + (0.3f * _e880))) + vec3((0.03f * _e909))), mix(vec3<f32>(0.45f, 0.49f, 0.51f), vec3<f32>(0.62f, 0.6f, 0.5f), vec3((0.3f + (0.4f * _e914)))), vec3(((exp((_e876 * -4.5f)) * (0.12f + (0.7f * _e880))) * _e884))), vec3<f32>(1f, 0.8f, 0.4f), vec3((((0.45f * _e987) * exp((_e876 * -4f))) * _e884))), mix((_e995 * _e996), vec3<f32>(1f, 0.8f, 0.38f), vec3(_e987)), vec3(((clamp(max((_e930 + ((((0.45f * _e933) + (0.35f * _e937)) + (0.25f * _e942)) * _e947)), (0.8f * _e1000)), 0f, 1f) * _e884) * (((0.05f + (0.8f * _e880)) + (0.4f * _e1008)) + (0.15f * _e1012))))), vec3<f32>(_e1020, _e1022, _e1024));
return;
}
fn mtField_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_432: vec2<f32>;
var param_433: vec2<f32>;
var phi_8277_: vec3<f32>;
var phi_8279_: vec3<f32>;
var phi_8281_: f32;
let _e702 = given.uOwn[0i];
let _e705 = given.uDrone;
let _e706 = mtN;
let _e707 = (_e705 * _e706);
let _e708 = (_e702 < 0f);
let _e710 = given.uVar;
let _e711 = (_e710 < 0.5f);
let _e712 = vec3(_e711);
if _e711 {
phi_8277_ = select(vec3<f32>(0.64f, 0.29f, 0.22f), vec3<f32>(0.8f, 0.6f, 0.24f), vec3(_e708));
} else {
phi_8277_ = select(vec3<f32>(0.22f, 0.095f, 0.085f), vec3<f32>(0.5f, 0.52f, 0.58f), vec3(_e708));
}
let _e720 = phi_8277_;
let _e721 = vec3(abs(_e702));
if _e711 {
phi_8279_ = select(vec3<f32>(0.85f, 0.56f, 0.4f), vec3<f32>(0.9f, 0.76f, 0.42f), vec3(_e708));
} else {
phi_8279_ = select(vec3<f32>(0.4f, 0.19f, 0.13f), vec3<f32>(0.76f, 0.69f, 0.66f), vec3(_e708));
}
let _e728 = phi_8279_;
let _e732 = given.uOwn[4i];
let _e734 = vec3((_e732 < 0f));
let _e737 = vec3(abs(_e732));
if _e711 {
let _e742 = (*p_7)[1u];
phi_8281_ = max((_e742 + 0.3f), 0f);
} else {
let _e746 = (*p_7)[1u];
phi_8281_ = abs((_e746 - 0.02f));
}
let _e750 = phi_8281_;
let _e753 = given.uSpace;
let _e757 = exp((-(_e750) * (5.6f - (3f * _e753))));
let _e765 = (mix(mix(mix(select(vec3<f32>(0.085f, 0.125f, 0.265f), vec3<f32>(0.325f, 0.415f, 0.385f), _e712), _e720, _e721), select(vec3<f32>(0.055f, 0.085f, 0.2f), vec3<f32>(0.8f, 0.745f, 0.63f), _e734), _e737), mix(mix(select(vec3<f32>(0.165f, 0.235f, 0.4f), vec3<f32>(0.58f, 0.6f, 0.48f), _e712), _e728, _e721), select(vec3<f32>(0.09f, 0.14f, 0.29f), vec3<f32>(0.86f, 0.805f, 0.69f), _e734), _e737), vec3(_e757)) * (1f - ((0.2f * _e707) * (1f - (0.6f * _e757)))));
let _e768 = given.uKind[0i];
let _e776 = (*p_7)[0u];
let _e780 = (*p_7)[1u];
let _e782 = (*p_7)[0u];
param_432 = vec2<f32>(((_e776 * 1.3f) + 3f), ((_e780 * 30f) + (0.6f * sin((_e782 * 3f)))));
let _e788 = noise_f((&param_432));
let _e789 = (*p_7)[0u];
let _e791 = (*p_7)[1u];
let _e795 = given.uTime;
let _e799 = ((((_e789 * 0.55f) + _e791) - 0.08f) - (0.16f * sin((_e795 * 0.021f))));
let _e800 = (*p_7)[1u];
let _e804 = (*p_7)[0u];
let _e814 = (*p_7)[0u];
let _e816 = (*p_7)[1u];
let _e825 = given.uTone;
let _e834 = (*p_7);
param_433 = floor((_e834 * 300f));
let _e837 = hash21_f((&param_433));
return (mix(_e765, (_e765 * (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e768 * 0.5f))), vec3((0.35f * _e707))) * (((((0.945f + (0.06f * _e788)) + (0.02f * (0.5f + (0.5f * sin((((_e800 * 260f) + (5f * _e788)) + (_e804 * 9f))))))) + (0.05f * sin(((_e814 * 2.1f) + (2f * sin((_e816 * 3f))))))) + ((0.1f * (0.6f + (0.8f * _e825))) * exp(((-9f * _e799) * _e799)))) + (0.045f * (_e837 - 0.5f))));
}
fn mtScene_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_434: vec2<f32>;
var m_2: vec2<f32>;
var param_435: f32;
var param_436: vec3<f32>;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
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
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: vec3<f32>;
var param_462: vec3<f32>;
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
var param_478: vec3<f32>;
var param_479: vec2<f32>;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: vec2<f32>;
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
var param_495: vec3<f32>;
var param_496: vec2<f32>;
var param_497: f32;
var org: vec2<f32>;
var q_12: vec2<f32>;
var param_498: f32;
var param_499: f32;
var param_500: f32;
var param_501: vec3<f32>;
var param_502: vec2<f32>;
var param_503: f32;
var param_504: f32;
var param_505: f32;
var param_506: f32;
var param_507: vec3<f32>;
var param_508: vec3<f32>;
var param_509: f32;
var param_510: vec3<f32>;
var param_511: vec2<f32>;
var param_512: vec2<f32>;
var param_513: f32;
var param_514: f32;
var param_515: f32;
var param_516: vec3<f32>;
var param_517: vec3<f32>;
var param_518: f32;
var param_519: vec2<f32>;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: f32;
var param_524: vec3<f32>;
var param_525: vec3<f32>;
var param_526: f32;
var param_527: f32;
var param_528: f32;
var param_529: vec3<f32>;
var param_530: vec3<f32>;
var param_531: f32;
var param_532: f32;
var param_533: f32;
var param_534: f32;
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
var param_548: vec3<f32>;
var param_549: vec2<f32>;
var param_550: f32;
var param_551: f32;
var param_552: f32;
var param_553: vec3<f32>;
var param_554: vec2<f32>;
var param_555: vec2<f32>;
var param_556: f32;
var param_557: f32;
var param_558: vec3<f32>;
var param_559: vec2<f32>;
var param_560: vec2<f32>;
var param_561: f32;
var param_562: f32;
var param_563: vec3<f32>;
var param_564: vec2<f32>;
var param_565: f32;
var param_566: f32;
var param_567: f32;
var param_568: f32;
var param_569: f32;
var param_570: f32;
var param_571: f32;
var param_572: vec3<f32>;
var param_573: vec2<f32>;
var param_574: bool;
var param_575: f32;
var param_576: vec3<f32>;
var param_577: vec2<f32>;
var param_578: f32;
var param_579: vec3<f32>;
var param_580: vec3<f32>;
var param_581: f32;
var param_582: f32;
var param_583: f32;
var param_584: f32;
var param_585: f32;
var param_586: vec2<f32>;
var param_587: f32;
var param_588: vec2<f32>;
var param_589: f32;
var param_590: f32;
var param_591: f32;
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
var param_602: f32;
var param_603: f32;
var param_604: f32;
var param_605: f32;
var param_606: f32;
var param_607: f32;
var param_608: f32;
var param_609: f32;
var param_610: f32;
var cl: vec2<f32>;
var param_611: vec3<f32>;
var param_612: vec3<f32>;
var param_613: f32;
var param_614: vec3<f32>;
var param_615: vec3<f32>;
var param_616: f32;
var param_617: f32;
var param_618: vec3<f32>;
var param_619: vec3<f32>;
var param_620: f32;
var param_621: f32;
var param_622: f32;
var param_623: f32;
var param_624: f32;
var param_625: f32;
var param_626: f32;
var param_627: f32;
var param_628: f32;
var param_629: f32;
var param_630: f32;
var param_631: vec3<f32>;
var param_632: vec3<f32>;
var param_633: f32;
var bt: vec2<f32>;
var param_634: f32;
var param_635: f32;
var param_636: f32;
var param_637: f32;
var param_638: vec3<f32>;
var param_639: vec3<f32>;
var param_640: f32;
var bo: vec2<f32>;
var param_641: f32;
var param_642: f32;
var param_643: f32;
var param_644: vec3<f32>;
var param_645: vec3<f32>;
var param_646: f32;
var param_647: f32;
var param_648: f32;
var param_649: f32;
var param_650: vec3<f32>;
var param_651: vec3<f32>;
var param_652: f32;
var param_653: f32;
var param_654: f32;
var param_655: f32;
var at: vec2<f32>;
var param_656: f32;
var param_657: f32;
var param_658: f32;
var param_659: f32;
var param_660: vec3<f32>;
var param_661: vec2<f32>;
var param_662: f32;
var param_663: f32;
var leaf: array<vec4<f32>, 2>;
var bud: vec3<f32>;
var param_664: f32;
var param_665: f32;
var param_666: f32;
var param_667: f32;
var param_668: f32;
var param_669: f32;
var param_670: f32;
var param_671: f32;
var param_672: f32;
var l_1: vec2<f32>;
var param_673: vec2<f32>;
var param_674: vec2<f32>;
var param_675: vec2<f32>;
var param_676: f32;
var param_677: vec3<f32>;
var param_678: vec3<f32>;
var param_679: f32;
var param_680: f32;
var param_681: vec3<f32>;
var param_682: vec3<f32>;
var param_683: f32;
var param_684: f32;
var param_685: f32;
var param_686: f32;
var param_687: f32;
var param_688: f32;
var param_689: f32;
var param_690: f32;
var param_691: f32;
var param_692: f32;
var param_693: f32;
var param_694: vec3<f32>;
var param_695: vec3<f32>;
var param_696: f32;
var param_697: f32;
var param_698: f32;
var param_699: f32;
var param_700: f32;
var param_701: f32;
var param_702: f32;
var param_703: vec3<f32>;
var param_704: f32;
var param_705: vec3<f32>;
var param_706: vec2<f32>;
var param_707: f32;
var param_708: f32;
var phi_8357_: vec3<f32>;
var phi_8358_: vec3<f32>;
var phi_8360_: vec3<f32>;
var phi_8359_: i32;
var local_25: vec3<f32>;
var phi_8364_: vec3<f32>;
var phi_8361_: i32;
var phi_8363_: vec3<f32>;
var phi_5710_: bool;
var phi_8366_: vec3<f32>;
var phi_5728_: bool;
var phi_8376_: vec3<f32>;
var phi_8367_: f32;
var phi_8368_: vec2<f32>;
var phi_8369_: f32;
var phi_8370_: f32;
var phi_8377_: f32;
var phi_8378_: vec3<f32>;
var phi_8379_: f32;
var phi_8382_: vec3<f32>;
var phi_8386_: vec3<f32>;
var phi_8385_: vec3<f32>;
var phi_8383_: i32;
var phi_6131_: bool;
var phi_8441_: f32;
var phi_8442_: f32;
var phi_8444_: f32;
var phi_8446_: f32;
var phi_8451_: f32;
var phi_8447_: f32;
var phi_8448_: f32;
var local_26: vec3<f32>;
var phi_8387_: vec3<f32>;
var phi_8388_: vec3<f32>;
var phi_8391_: vec3<f32>;
var phi_8389_: f32;
var phi_8392_: vec3<f32>;
var phi_6470_: bool;
var phi_8394_: vec3<f32>;
var phi_8404_: vec3<f32>;
var phi_8395_: i32;
var phi_8437_: f32;
var local_27: vec3<f32>;
var phi_8403_: vec3<f32>;
var phi_8396_: i32;
var phi_8397_: f32;
var phi_8399_: vec2<f32>;
var phi_8400_: vec2<f32>;
var phi_8412_: vec3<f32>;
var phi_8427_: f32;
var phi_8411_: vec3<f32>;
var phi_8408_: i32;
var phi_8413_: f32;
var phi_8414_: f32;
var phi_8415_: vec2<f32>;
var phi_8416_: vec2<f32>;
var phi_8468_: vec3<f32>;
var phi_8470_: f32;
var phi_8469_: f32;
var phi_8466_: vec3<f32>;
var phi_8410_: vec3<f32>;
var phi_8409_: i32;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
var local_30: vec3<f32>;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
var local_36: vec3<f32>;
var local_37: f32;
var local_38: vec3<f32>;
var local_39: vec3<f32>;
var local_40: vec3<f32>;
let _e985 = given.uRes[1u];
let _e986 = (1f / _e985);
let _e988 = given.uLoop;
let _e989 = (6.2831855f * _e988);
let _e992 = given.uOwn[3i];
let _e995 = given.uOwn[0i];
let _e996 = abs(_e995);
mtPx = _e986;
let _e999 = given.uRes[0u];
mtHw = ((0.5f * _e999) / _e985);
let _e1003 = given.uEnergy;
mtN = (0.55f + (0.9f * _e1003));
let _e1007 = given.uVar;
let _e1008 = (_e1007 < 0.5f);
let _e1009 = mtHw;
let _e1011 = clamp((_e1009 * 1.25f), 0.5f, 1.1f);
let _e1014 = given.uOwn[4i];
if _e1008 {
phi_8357_ = mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.98f, 0.84f, 0.76f), vec3<f32>(1f, 0.97f, 0.88f), vec3((_e995 < 0f))), vec3(_e996));
} else {
phi_8357_ = mix(vec3<f32>(0.7f, 0.76f, 0.9f), select(vec3<f32>(0.9f, 0.68f, 0.56f), vec3<f32>(0.98f, 0.95f, 0.95f), vec3((_e995 < 0f))), vec3(_e996));
}
let _e1027 = phi_8357_;
mtAmb = _e1027;
let _e1028 = mtAmb;
mtAmb = mix(_e1028, vec3<f32>(1f, 1f, 1f), vec3(max(-(_e1014), 0f)));
let _e1033 = vec3(_e1008);
let _e1035 = vec3(max(_e1014, 0f));
mtInk = mix(select(vec3<f32>(0.07f, 0.08f, 0.14f), vec3<f32>(0.26f, 0.17f, 0.14f), _e1033), vec3<f32>(0.95f, 0.76f, 0.36f), _e1035);
if _e1008 {
phi_8358_ = vec3<f32>(0.88f, 0.89f, 0.87f);
} else {
phi_8358_ = mix(vec3<f32>(0.97f, 0.945f, 0.84f), vec3<f32>(0.98f, 0.7f, 0.42f), vec3(max(_e995, 0f)));
}
let _e1041 = phi_8358_;
mtF = mix(_e1041, vec3<f32>(0.96f, 0.8f, 0.46f), _e1035);
let _e1043 = (*p_8);
param_434 = _e1043;
let _e1044 = mtField_f((&param_434));
let _e1046 = given.uPad;
let _e1047 = mtN;
let _e1048 = (_e1046 * _e1047);
let _e1049 = cos(_e989);
let _e1054 = given.uOwn[5i];
let _e1058 = mtHw;
let _e1060 = sin(_e989);
let _e1065 = vec2<f32>((((0.22f - (0.05f * _e1049)) - (0.7f * max(_e1054, 0f))) * _e1058), ((0.255f + (0.018f * _e1060)) + (0.01f * _e1048)));
m_2 = _e1065;
let _e1068 = given.uOwn[1i];
let _e1073 = ((0.082f * exp2((1.1f * _e1068))) * mix(_e1011, 1f, 0.5f));
if _e1008 {
let _e1075 = (*p_8)[0u];
param_435 = _e1075;
let _e1076 = mtRoll_f((&param_435));
let _e1078 = (*p_8)[1u];
let _e1079 = (_e1076 - _e1078);
param_436 = _e1044;
let _e1081 = (*p_8)[0u];
param_437 = _e1081;
param_438 = -(_e1079);
param_439 = _e1076;
mtCloud_f((&param_436), (&param_437), (&param_438), (&param_439));
let _e1082 = param_436;
let _e1084 = given.uTexture;
let _e1086 = mtN;
let _e1088 = (0.16f + ((0.84f * _e1084) * _e1086));
let _e1089 = (*p_8)[0u];
let _e1090 = (*p_8)[1u];
param_440 = 0.02f;
param_441 = 0.1f;
param_442 = _e1079;
let _e1093 = mtM_f((&param_440), (&param_441), (&param_442));
param_443 = 0.66f;
param_444 = 0.1f;
param_445 = _e1079;
let _e1094 = mtM_f((&param_443), (&param_444), (&param_445));
let _e1096 = (*p_8)[0u];
let _e1097 = mtHw;
param_446 = 0.75f;
param_447 = -0.35f;
param_448 = ((_e1096 / _e1097) - (0.5f * _e1088));
let _e1101 = mtM_f((&param_446), (&param_447), (&param_448));
let _e1106 = (((_e1093 * _e1094) * _e1101) * clamp((1f + (1.2f * _e1068)), 0f, 1f));
phi_8360_ = _e1082;
phi_8359_ = 0i;
loop {
let _e1108 = phi_8360_;
let _e1110 = phi_8359_;
local_25 = _e1108;
if ((_e1110 < 2i) && (_e1106 > 0f)) {
let _e1114 = (_e1110 == 0i);
let _e1115 = select(0.0093f, 0.0135f, _e1114);
let _e1116 = ((_e1089 + (0.13f * _e1090)) / _e1115);
param_449 = (floor(_e1116) + (57f * f32(_e1110)));
let _e1121 = hash11_f((&param_449));
let _e1122 = (*p_8)[1u];
let _e1128 = given.uTime;
let _e1132 = fract((((_e1122 * select(3.1f, 2.3f, _e1114)) + (_e1121 * 17f)) + (_e1128 * select(0.27f, 0.21f, _e1114))));
param_450 = 0f;
param_451 = 0.12f;
param_452 = _e1132;
let _e1133 = mtM_f((&param_450), (&param_451), (&param_452));
param_453 = 0.75f;
param_454 = 0.5f;
param_455 = _e1132;
let _e1134 = mtM_f((&param_453), (&param_454), (&param_455));
let _e1140 = given.uHigh;
param_456 = (_e1121 - 0.15f);
param_457 = (_e1121 + 0.15f);
param_458 = ((_e1088 * 1.1f) + (0.08f * _e1140));
let _e1143 = mtM_f((&param_456), (&param_457), (&param_458));
param_459 = (((fract(_e1116) - 0.5f) + (0.5f * (_e1121 - 0.5f))) * _e1115);
param_460 = (0.00045f + (0.0003f * _e1088));
let _e1157 = mtL_f((&param_459), (&param_460));
param_461 = _e1108;
param_462 = vec3<f32>(0.9f, 0.92f, 0.9f);
param_463 = (((_e1106 * ((_e1133 * _e1134) * _e1143)) * (0.18f + (0.3f * _e1088))) * _e1157);
mtY_f((&param_461), (&param_462), (&param_463));
let _e1159 = param_461;
local_29 = _e1159;
continue;
} else {
break;
}
continuing {
let _e2443 = local_29;
phi_8360_ = _e2443;
phi_8359_ = (_e1110 + 1i);
}
}
let _e1161 = mtHw;
let _e1163 = (*p_8)[1u];
let _e1165 = ((0.42f - _e1163) / _e1011);
let _e1167 = given.uHits;
param_464 = 0f;
param_465 = 0.5f;
param_466 = (1f - _e1167);
let _e1169 = mtM_f((&param_464), (&param_465), (&param_466));
let _e1170 = (0.33f * _e1169);
param_467 = (0.3f + _e1170);
param_468 = (_e1170 + 0.26000002f);
param_469 = _e1165;
let _e1173 = mtM_f((&param_467), (&param_468), (&param_469));
param_470 = -0.015f;
param_471 = 0f;
param_472 = _e1079;
let _e1174 = mtM_f((&param_470), (&param_471), (&param_472));
let _e1177 = ((_e1173 * _e1174) * step(0f, _e1165));
let _e1178 = (*p_8)[0u];
let _e1204 = ((((((_e1178 - (0.02f * _e1161)) / _e1011) - (0.22f * _e1165)) - (0.075f * (abs((fract(((_e1165 * 4.3f) + 0.1f)) - 0.5f)) - 0.4f))) - (0.042f * (abs((fract(((_e1165 * 11.7f) + 0.3f)) - 0.5f)) - 0.25f))) - (0.016f * abs((fract((_e1165 * 29f)) - 0.5f))));
param_473 = ((_e1204 * 0.72f) * _e1011);
param_474 = mix(0.0026f, 0.0009f, clamp((_e1165 * 1.6f), 0f, 1f));
let _e1210 = mtL_f((&param_473), (&param_474));
let _e1214 = given.uKind[4i];
let _e1215 = mix(vec3<f32>(1f, 0.86f, 0.46f), _e1214, vec3<f32>(0.15f, 0.15f, 0.15f));
param_475 = 0f;
param_476 = 0.4f;
param_477 = _e1167;
let _e1216 = mtM_f((&param_475), (&param_476), (&param_477));
let _e1220 = local_25;
let _e1225 = abs(_e1204);
let _e1235 = -(_e1060);
phi_8364_ = (mix(_e1220, _e1215, vec3(((_e1210 * _e1177) * _e1216))) + ((((((_e1215 * 0.3f) * _e1003) * _e1167) * exp((_e1225 * -30f))) * _e1177) * clamp((_e1165 * 20f), 0f, 1f)));
phi_8361_ = 0i;
loop {
let _e1241 = phi_8364_;
let _e1243 = phi_8361_;
local_31 = _e1241;
if (_e1243 < 4i) {
let _e1245 = f32(_e1243);
let _e1248 = (select(1f, 1.25f, (_e1243 < 2i)) * _e1011);
let _e1254 = mtHw;
let _e1257 = given.uTime;
mtPx = (_e986 / _e1248);
let _e1275 = (*p_8);
let _e1286 = given.uPhrase;
param_478 = _e1241;
param_479 = ((_e1275 - vec2<f32>(((((0.46f + (0.1f * _e1049)) + ((_e1245 - 1f) * 0.085f)) * _e1254) + (0.01f * sin(((_e1257 * 0.05f) + _e1245)))), ((0.06f + (0.032f * select(_e1245, -0.6f, (_e1243 == 1i)))) + (0.012f * sin(((_e1257 * 0.083f) + (_e1245 * 2.1f))))))) / vec2(_e1248));
param_480 = (_e1235 / sqrt(((_e1235 * _e1235) + 0.04f)));
param_481 = (sin(((_e1257 * (1.1f + (0.07f * _e1245))) + (_e1245 * 1.9f))) * (0.5f + (0.4f * _e1286)));
param_482 = clamp((((2f * _e1286) + 2f) - _e1245), 0f, 1f);
mtEgret_f((&param_478), (&param_479), (&param_480), (&param_481), (&param_482));
let _e1294 = param_478;
local_30 = _e1294;
continue;
} else {
break;
}
continuing {
let _e2448 = local_30;
phi_8364_ = _e2448;
phi_8361_ = (_e1243 + 1i);
}
}
let _e2452 = local_31;
phi_8363_ = _e2452;
} else {
let _e1296 = (*p_8);
let _e1297 = (_e1296 * 17f);
param_483 = (floor(_e1297) + vec2<f32>(4f, 4f));
let _e1300 = hash21_f((&param_483));
let _e1301 = (*p_8);
let _e1304 = (length((_e1301 - _e1065)) - _e1073);
let _e1319 = given.uHigh;
param_484 = (((length(((fract(_e1297) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e1300, fract((_e1300 * 57f))) - vec2<f32>(0.5f, 0.5f)) * 0.7f))) * 0.05882353f) - 0.0011f) - (0.0008f * _e1319));
let _e1322 = mtI_f((&param_484));
param_485 = 0.08f;
param_486 = 0.22f;
let _e1325 = (*p_8)[1u];
param_487 = _e1325;
let _e1326 = mtM_f((&param_485), (&param_486), (&param_487));
let _e1329 = given.uTime;
let _e1344 = mtF;
let _e1357 = (*p_8);
let _e1361 = mtF;
param_488 = 0.45f;
param_489 = 1.1f;
param_490 = length((((_e1357 - _e1065) / vec2(_e1073)) - vec2<f32>(-0.15f, 0.2f)));
let _e1364 = mtM_f((&param_488), (&param_489), (&param_490));
param_491 = _e1304;
let _e1367 = mtI_f((&param_491));
param_492 = _e1304;
param_493 = 0.0011f;
let _e1370 = mtL_f((&param_492), (&param_493));
phi_8363_ = mix(mix(mix((_e1044 + vec3((((((0.5f * step(0.62f, _e1300)) * _e1322) * _e1326) * (0.5f + (0.5f * sin(((_e1329 * 0.4f) + (_e1300 * 60f)))))) * (1f - (0.8f * max(-(_e995), 0f)))))), _e1344, vec3(((0.17f * exp((-(max(_e1304, 0f)) * (11f - (5f * _e1048))))) * (0.8f + (0.6f * _e1048))))), (_e1361 - (vec3<f32>(0.07f, 0.06f, 0.05f) * _e1364)), vec3(_e1367)), vec3<f32>(0.8f, 0.62f, 0.3f), vec3((0.9f * _e1370)));
}
let _e1375 = phi_8363_;
let _e1376 = !(_e1008);
phi_5710_ = _e1376;
if _e1376 {
let _e1379 = given.uOwn[7i];
phi_5710_ = (_e1379 < 0f);
}
let _e1382 = phi_5710_;
phi_8366_ = _e1375;
if _e1382 {
let _e1383 = (*p_8);
param_494 = _e1383;
let _e1384 = mtFire_f((&param_494));
let _e1387 = given.uOwn[7i];
phi_8366_ = (_e1375 + (_e1384 * -(_e1387)));
}
let _e1392 = phi_8366_;
phi_5728_ = _e1008;
if _e1008 {
let _e1395 = given.uOwn[7i];
phi_5728_ = (_e1395 < 0f);
}
let _e1398 = phi_5728_;
phi_8376_ = _e1392;
if _e1398 {
let _e1401 = given.uOwn[7i];
param_495 = _e1392;
let _e1403 = (*p_8);
param_496 = _e1403;
param_497 = -(_e1401);
mtKites_f((&param_495), (&param_496), (&param_497));
let _e1404 = param_495;
phi_8376_ = _e1404;
}
let _e1406 = phi_8376_;
let _e1409 = given.uOwn[2i];
if _e1008 {
phi_8367_ = (0.9f * min(_e1011, 1f));
} else {
phi_8367_ = (0.56f * _e1011);
}
let _e1416 = phi_8367_;
let _e1417 = (exp2((0.75f * _e1409)) * _e1416);
if _e1008 {
let _e1420 = mtHw;
phi_8368_ = vec2<f32>(((-0.34f + (0.5f * _e1054)) * _e1420), (-0.5f + (0.036f * _e1417)));
} else {
let _e1429 = mtHw;
phi_8368_ = vec2<f32>(((-0.5f + (select(0.95f, 0.35f, (_e1054 < 0f)) * _e1054)) * _e1429), -0.015f);
}
let _e1433 = phi_8368_;
org = _e1433;
let _e1434 = (*p_8);
let _e1437 = ((_e1434 - _e1433) / vec2(_e1417));
q_12 = _e1437;
let _e1438 = mtHw;
let _e1440 = org[0u];
let _e1442 = ((_e1438 - _e1440) / _e1417);
let _e1443 = (_e1442 - 0.34f);
let _e1444 = (_e986 / _e1417);
mtPx = _e1444;
let _e1446 = max(-(_e992), 0f);
let _e1449 = mix(vec3<f32>(0.45f, 0.53f, 0.36f), vec3<f32>(0.75f, 0.66f, 0.44f), vec3((0.8f * _e1446)));
if _e1008 {
let _e1451 = q_12[0u];
let _e1457 = q_12[0u];
phi_8369_ = ((0.2f + (0.02f * sin(((_e1451 * 1.9f) + 2f)))) + (0.012f * sin((_e1457 * 4.3f))));
} else {
let _e1463 = (*p_8)[0u];
let _e1469 = (*p_8)[0u];
let _e1475 = org[1u];
phi_8369_ = ((((0.04f + (0.018f * sin(((_e1463 * 3.1f) + 1f)))) + (0.008f * sin((_e1469 * 8.3f)))) - _e1475) / _e1417);
}
let _e1479 = phi_8369_;
if _e1008 {
let _e1481 = q_12[0u];
let _e1486 = q_12[0u];
phi_8370_ = ((0.15f + (0.03f * sin((_e1481 * 1.4f)))) + (0.004f * sin((_e1486 * 9f))));
} else {
param_498 = 0.35f;
param_499 = 1.15f;
let _e1492 = q_12[0u];
param_500 = _e1492;
let _e1493 = mtM_f((&param_498), (&param_499), (&param_500));
let _e1496 = q_12[0u];
phi_8370_ = ((0.055f - (0.1f * _e1493)) + (0.012f * sin((_e1496 * 5f))));
}
let _e1502 = phi_8370_;
let _e1505 = given.uOwn[6i];
phi_8378_ = _e1406;
if (_e1505 > 0f) {
mtPx = _e986;
if _e1008 {
let _e1508 = org[1u];
phi_8377_ = (_e1508 + (0.16f * _e1417));
} else {
phi_8377_ = 0f;
}
let _e1512 = phi_8377_;
param_501 = _e1406;
let _e1513 = (*p_8);
param_502 = _e1513;
param_503 = _e1512;
param_504 = _e1505;
mtRocks_f((&param_501), (&param_502), (&param_503), (&param_504));
let _e1514 = param_501;
mtPx = _e1444;
phi_8378_ = _e1514;
}
let _e1516 = phi_8378_;
let _e1517 = mtAmb;
let _e1521 = q_12[1u];
let _e1523 = max((_e1521 - _e1479), 0f);
let _e1530 = mtAmb;
let _e1535 = q_12[1u];
param_505 = (_e1535 - _e1479);
let _e1537 = mtI_f((&param_505));
if _e1008 {
let _e1540 = q_12[1u];
phi_8379_ = (0.88f + (0.9f * _e1540));
} else {
let _e1543 = q_12[1u];
phi_8379_ = (0.75f + (3f * max(_e1543, 0f)));
}
let _e1548 = phi_8379_;
let _e1550 = q_12[1u];
param_506 = (_e1550 - _e1502);
let _e1552 = mtI_f((&param_506));
param_507 = mix(mix(_e1516, (vec3<f32>(0.93f, 0.86f, 0.66f) * _e1517), vec3((select(0.06f, 0.22f, _e1008) * exp((_e1523 * -22f))))), mix((_e1449 * _e1530), _e1044, vec3(select(0.7f, 0.4f, _e1008))), vec3(_e1537));
param_508 = (_e1449 * _e1548);
param_509 = _e1552;
mtY_f((&param_507), (&param_508), (&param_509));
let _e1553 = param_507;
let _e1554 = q_12[1u];
let _e1557 = q_12[0u];
let _e1559 = max((_e1554 - 0.165f), (0.2f - _e1557));
let _e1560 = q_12[1u];
let _e1563 = (0.56f + (1.6f * max(_e1560, 0f)));
phi_8386_ = _e1553;
if _e1008 {
param_510 = _e1553;
param_511 = _e1437;
param_512 = vec2<f32>(0.2f, 9f);
param_513 = 0.16f;
param_514 = 0.2f;
mtWall_f((&param_510), (&param_511), (&param_512), (&param_513), (&param_514));
let _e1564 = param_510;
param_515 = _e1559;
let _e1567 = mtI_f((&param_515));
param_516 = _e1564;
param_517 = mix(vec3<f32>(0.2f, 0.31f, 0.21f), vec3<f32>(0.585f, 0.5148f, 0.3432f), vec3(_e1446));
param_518 = _e1567;
mtY_f((&param_516), (&param_517), (&param_518));
let _e1568 = param_516;
let _e1569 = q_12[0u];
let _e1580 = q_12[1u];
let _e1590 = q_12[0u];
let _e1592 = q_12[1u];
let _e1594 = vec2<f32>((_e1590 * 85f), (_e1592 * 120f));
param_519 = floor(_e1594);
let _e1596 = hash21_f((&param_519));
if (_e1596 > 0.8f) {
phi_8382_ = vec3<f32>(0.86f, 0.42f, 0.42f);
} else {
phi_8382_ = select(vec3<f32>(0.4f, 0.53f, 0.31f), vec3<f32>(0.93f, 0.85f, 0.62f), vec3((_e1596 > 0.6f)));
}
let _e1602 = phi_8382_;
param_520 = _e1559;
let _e1603 = mtI_f((&param_520));
param_521 = 0.35f;
param_522 = 0.2f;
param_523 = length((fract(_e1594) - vec2<f32>(0.5f, 0.5f)));
let _e1607 = mtM_f((&param_521), (&param_522), (&param_523));
param_524 = _e1568;
param_525 = _e1602;
param_526 = ((_e1603 * _e1607) * clamp((0.75f + _e992), 0f, 1f));
mtY_f((&param_524), (&param_525), (&param_526));
let _e1612 = param_524;
param_527 = _e1559;
let _e1613 = mtI_f((&param_527));
param_528 = min(((((0.5f - abs((fract((((_e1569 - 0.52f) / _e1563) * 8.333334f)) - 0.5f))) * 0.12f) * _e1563) - 0.006f), (((0.5f - abs((fract(((_e1580 - 0.024f) * 14.285714f)) - 0.5f))) * 0.07f) - 0.005f));
let _e1614 = mtI_f((&param_528));
param_529 = _e1612;
param_530 = vec3<f32>(0.76f, 0.69f, 0.55f);
param_531 = (_e1613 * _e1614);
mtY_f((&param_529), (&param_530), (&param_531));
let _e1616 = param_529;
phi_8386_ = _e1616;
}
let _e1618 = phi_8386_;
phi_8385_ = _e1618;
phi_8383_ = 0i;
loop {
let _e1620 = phi_8385_;
let _e1622 = phi_8383_;
local_26 = _e1620;
let _e1623 = (_e1622 < 3i);
phi_6131_ = _e1623;
if _e1623 {
let _e1624 = q_12[1u];
phi_6131_ = (_e1624 < 0.62f);
}
let _e1627 = phi_6131_;
if _e1627 {
let _e1628 = (_e1622 > 1i);
let _e1629 = q_12[0u];
let _e1636 = (floor(((_e1629 * 8.695652f) - select(0.5f, -0.5f, _e1628))) + select(0f, 1f, (_e1622 == 1i)));
let _e1639 = ((_e1636 + select(0.5f, 0f, _e1628)) * 0.115f);
param_532 = ((_e1636 * 3.1f) + select(4f, 9f, _e1628));
let _e1643 = hash11_f((&param_532));
let _e1645 = (_e1636 + select(0f, 1f, _e1628));
if ((_e1645 - (floor((_e1645 / 2f)) * 2f)) < 0.5f) {
phi_8441_ = 0f;
} else {
phi_8441_ = select(2f, 1f, (_e1643 < 0.55f));
}
let _e1654 = phi_8441_;
param_533 = (_e1643 - 0.3f);
param_534 = (_e1643 + 0.1f);
param_535 = (0.75f + _e992);
let _e1658 = mtM_f((&param_533), (&param_534), (&param_535));
if (_e1639 > 0f) {
param_536 = 0.29f;
param_537 = 0.36f;
param_538 = _e1639;
let _e1664 = mtM_f((&param_536), (&param_537), (&param_538));
param_539 = _e1443;
param_540 = (_e1442 - 0.42000002f);
param_541 = _e1639;
let _e1666 = mtM_f((&param_539), (&param_540), (&param_541));
phi_8442_ = (_e1664 * _e1666);
} else {
param_542 = -0.35f;
param_543 = -0.4f;
param_544 = _e1639;
let _e1668 = mtM_f((&param_542), (&param_543), (&param_544));
phi_8442_ = _e1668;
}
let _e1670 = phi_8442_;
let _e1671 = ((_e1658 * (1f + (0.2f * max(_e992, 0f)))) * _e1670);
phi_8446_ = _e1671;
if _e1628 {
if _e1008 {
phi_8444_ = (step(0f, _e1639) * 0.5f);
} else {
phi_8444_ = 0f;
}
let _e1675 = phi_8444_;
phi_8446_ = (_e1671 * _e1675);
}
let _e1678 = phi_8446_;
phi_8451_ = _e1678;
if _e1376 {
param_545 = 1f;
param_546 = 0.7f;
param_547 = _e1639;
let _e1679 = mtM_f((&param_545), (&param_546), (&param_547));
phi_8451_ = (_e1678 * _e1679);
}
let _e1682 = phi_8451_;
if _e1008 {
phi_8447_ = (select(0.132f, 0.052f, _e1628) - (0.02f * _e1643));
} else {
phi_8447_ = (0.04f - (0.04f * max((_e1639 - 0.35f), 0f)));
}
let _e1691 = phi_8447_;
if (_e1654 < 0.5f) {
phi_8448_ = (0.24f + (0.05f * _e1643));
} else {
phi_8448_ = 0.18f;
}
let _e1698 = phi_8448_;
param_548 = _e1620;
param_549 = (_e1437 - vec2<f32>(_e1639, _e1691));
param_550 = (_e1698 * _e1682);
param_551 = _e1654;
param_552 = _e1636;
mtTree_f((&param_548), (&param_549), (&param_550), (&param_551), (&param_552));
let _e1700 = param_548;
local_32 = _e1700;
continue;
} else {
break;
}
continuing {
let _e2468 = local_32;
phi_8385_ = _e2468;
phi_8383_ = (_e1622 + 1i);
}
}
let _e1706 = local_26;
param_553 = _e1706;
param_554 = _e1437;
param_555 = select(vec2<f32>(-0.68f, 0.56f), vec2<f32>(0.2f, 9f), vec2(_e1008));
param_556 = 0f;
param_557 = select(0.045f, 0.036f, _e1008);
mtWall_f((&param_553), (&param_554), (&param_555), (&param_556), (&param_557));
let _e1707 = param_553;
phi_8387_ = _e1707;
if _e1008 {
param_558 = _e1707;
param_559 = _e1437;
param_560 = vec2<f32>((_e1442 - 0.344f), 9f);
param_561 = 0.11f;
param_562 = 0.154f;
mtWall_f((&param_558), (&param_559), (&param_560), (&param_561), (&param_562));
let _e1710 = param_558;
phi_8387_ = _e1710;
}
let _e1712 = phi_8387_;
param_563 = _e1712;
param_564 = _e1437;
param_565 = select(0.5f, 0f, _e1008);
mtPalace_f((&param_563), (&param_564), (&param_565));
let _e1714 = param_563;
phi_8388_ = _e1714;
if (_e1505 < 0f) {
param_566 = -0.2f;
param_567 = -0.7f;
param_568 = _e1505;
let _e1716 = mtM_f((&param_566), (&param_567), (&param_568));
param_569 = -0.1f;
param_570 = -1f;
param_571 = _e1505;
let _e1719 = mtM_f((&param_569), (&param_570), (&param_571));
let _e1722 = (0.6f * _e1719);
param_572 = mix(_e1714, _e1712, vec3(_e1716));
param_573 = ((_e1437 - vec2<f32>(-0.24f, 0.04f)) * vec2<f32>(0.8333333f, 0.8333333f));
param_574 = true;
param_575 = _e1722;
mtPav_f((&param_572), (&param_573), (&param_574), (&param_575));
let _e1723 = param_572;
param_576 = _e1723;
param_577 = (_e1437 - vec2<f32>(0.02f, 0.03f));
param_578 = _e1722;
mtGreat_f((&param_576), (&param_577), (&param_578));
let _e1725 = param_576;
phi_8388_ = _e1725;
}
let _e1727 = phi_8388_;
phi_8391_ = _e1727;
if _e1376 {
let _e1728 = q_12[1u];
let _e1732 = q_12[0u];
let _e1736 = q_12[1u];
param_579 = _e1727;
param_580 = vec3<f32>(0.79475f, 0.77775f, 0.731f);
param_581 = max((abs((_e1728 + 0.004f)) - 0.016f), ((abs((_e1732 + 0.06f)) - 0.64f) + _e1736));
mtS_f((&param_579), (&param_580), (&param_581));
let _e1739 = param_579;
phi_8391_ = _e1739;
}
let _e1741 = phi_8391_;
mtPx = _e986;
if _e1008 {
let _e1743 = org[1u];
phi_8389_ = _e1743;
} else {
param_582 = 0.3f;
param_583 = 1f;
let _e1746 = q_12[0u];
param_584 = _e1746;
let _e1747 = mtM_f((&param_582), (&param_583), (&param_584));
phi_8389_ = min(((-0.015f - (0.02f * _e1417)) + (0.03f * _e1747)), 0.016f);
}
let _e1752 = phi_8389_;
let _e1754 = (*p_8)[1u];
let _e1755 = (_e1752 - _e1754);
param_585 = -(_e1755);
let _e1757 = mtI_f((&param_585));
if _e1008 {
let _e1758 = mtAmb;
phi_8392_ = (vec3<f32>(0.4f, 0.5f, 0.51f) * _e1758);
} else {
phi_8392_ = _e1044;
}
let _e1761 = phi_8392_;
let _e1763 = mix(_e1741, _e1761, vec3(_e1757));
phi_6470_ = _e1376;
if _e1376 {
let _e1766 = given.uOwn[7i];
phi_6470_ = (_e1766 < 0f);
}
let _e1769 = phi_6470_;
phi_8394_ = _e1763;
if _e1769 {
let _e1772 = (*p_8)[0u];
let _e1773 = (*p_8)[1u];
let _e1776 = given.uTime;
param_586 = vec2<f32>((_e1772 + (0.012f * sin(((_e1773 * 160f) + (_e1776 * 0.6f))))), (_e1752 + _e1755));
let _e1784 = mtFire_f((&param_586));
let _e1788 = given.uOwn[7i];
phi_8394_ = (_e1763 + ((_e1784 * (0.35f * _e1757)) * -(_e1788)));
}
let _e1793 = phi_8394_;
let _e1795 = (max(_e1755, -0.02f) + 0.07f);
let _e1797 = (log(_e1795) * 54f);
let _e1798 = floor(_e1797);
param_587 = (_e1798 * 1.3f);
let _e1801 = hash11_f((&param_587));
let _e1802 = (*p_8);
let _e1804 = given.uTravel;
let _e1809 = mtHw;
let _e1816 = given.uHits;
let _e1827 = ((exp((-20f * abs((length(((_e1802 - vec2<f32>(((0.02f + (0.06f * sin((_e1804 * 0.031f)))) * _e1809), -0.2f)) * vec2<f32>(1f, 2.4f))) - ((0.1f + (0.22f * (1f - _e1816))) * _e1011))))) * _e1816) * select(1f, 0f, _e1008));
let _e1828 = mtF;
phi_8404_ = mix(_e1793, _e1828, vec3(((0.4f * _e1827) * _e1757)));
phi_8395_ = 0i;
loop {
let _e1834 = phi_8404_;
let _e1836 = phi_8395_;
local_27 = _e1834;
local_34 = _e1834;
if ((_e1836 < 2i) && (_e1757 > 0f)) {
let _e1844 = (*p_8)[0u];
let _e1849 = given.uTime;
let _e1855 = f32(_e1836);
let _e1857 = ((((_e1844 / (_e1795 * select(0.2f, 0.34f, (_e1836 == 0i)))) + (_e1801 * 7f)) + (0.12f * sin(((_e1849 * 0.13f) + _e1798)))) + (3.7f * _e1855));
let _e1859 = (fract(_e1857) - 0.5f);
param_588 = vec2<f32>(floor(_e1857), (_e1798 + (50f * _e1855)));
let _e1864 = hash21_f((&param_588));
let _e1874 = (((((fract(_e1797) - 0.5f) - ((_e1855 - 0.5f) * 0.4f)) + ((1.1f * _e1859) * _e1859)) - 0.1f) * (_e1795 * 0.018518519f));
let _e1875 = (*p_8)[0u];
let _e1877 = m_2[0u];
let _e1887 = max(_e1755, 0f);
let _e1892 = (((_e1875 - _e1877) - (0.02f * sin(((_e1798 * 0.7f) + (_e1849 * 0.11f))))) / (((0.014f + (0.5f * _e1073)) + (0.2f * _e1887)) + (0.015f * _e1048)));
if _e1008 {
phi_8437_ = (0.25f * step(0.4f, _e1864));
} else {
param_589 = (_e1864 - 0.25f);
param_590 = (_e1864 + 0.2f);
param_591 = ((1.2f * exp((-(_e1892) * _e1892))) - 0.14f);
let _e1902 = mtM_f((&param_589), (&param_590), (&param_591));
phi_8437_ = (_e1902 * (0.75f + (0.25f * sin(((_e1849 * 0.5f) + (_e1864 * 40f))))));
}
let _e1911 = phi_8437_;
param_592 = 0.55f;
param_593 = 0.8f;
param_594 = _e1864;
let _e1912 = mtM_f((&param_592), (&param_593), (&param_594));
let _e1915 = given.uTexture;
let _e1917 = mtN;
param_595 = 0.45f;
param_596 = 0.8f;
param_597 = (_e1864 + (0.25f * _e1915));
let _e1921 = mtM_f((&param_595), (&param_596), (&param_597));
let _e1927 = mtF;
let _e1928 = mtAmb;
let _e1931 = abs(_e1859);
param_598 = 0.5f;
param_599 = 0.36f;
param_600 = _e1931;
let _e1932 = mtM_f((&param_598), (&param_599), (&param_600));
param_601 = _e1874;
param_602 = (0.0006f + (_e1795 * 0.00083333335f));
let _e1936 = mtL_f((&param_601), (&param_602));
let _e1943 = mtAmb;
let _e1946 = given.uCue;
let _e1952 = q_12[0u];
param_603 = 0.36f;
param_604 = 0.3f;
param_605 = abs(_e1952);
let _e1954 = mtM_f((&param_603), (&param_604), (&param_605));
param_606 = 0.5f;
param_607 = 0.3f;
param_608 = _e1931;
let _e1963 = mtM_f((&param_606), (&param_607), (&param_608));
param_609 = _e1874;
param_610 = (_e1795 * 0.0046296297f);
let _e1966 = mtL_f((&param_609), (&param_610));
local_33 = mix(mix(_e1834, (_e1927 * select(vec3<f32>(1f, 1f, 1f), _e1928, _e1033)), vec3((((_e1757 * _e1932) * _e1936) * clamp(max(_e1911, (((0.09f * _e1912) + (((0.14f * _e1915) * _e1917) * _e1921)) + (_e1827 * step(0.2f, _e1864)))), 0f, 1f)))), mix((vec3<f32>(0.8f, 0.8f, 0.8f) * _e1943), vec3<f32>(1f, 0.75f, 0.4f), vec3(_e1946)), vec3((((((((0.12f + (0.4f * _e1946)) * _e1757) * _e1954) * select(0f, 1f, _e1376)) * exp(((_e1887 * -14f) / _e1417))) * _e1963) * _e1966)));
continue;
} else {
break;
}
continuing {
let _e2488 = local_33;
phi_8404_ = _e2488;
phi_8395_ = (_e1836 + 1i);
}
}
if _e1008 {
mtPx = _e1444;
let _e1971 = q_12[1u];
let _e1974 = q_12[0u];
let _e1978 = q_12[1u];
let _e1979 = vec2<f32>((((_e1974 - _e1443) - 0.07f) - (0.5f * (_e1971 - 0.12f))), _e1978);
cl = _e1979;
let _e1980 = q_12[1u];
let _e1983 = cl[0u];
let _e1989 = local_27;
param_611 = _e1989;
param_612 = vec3<f32>(0.86f, 0.83f, 0.765f);
param_613 = max((_e1980 - 0.124f), ((-0.07f - _e1983) * 0.9f));
mtS_f((&param_611), (&param_612), (&param_613));
let _e1990 = param_611;
let _e1991 = q_12[1u];
let _e1993 = q_12[1u];
let _e1996 = cl[0u];
let _e1999 = max(max((-0.006f - _e1991), (_e1993 - 0.092f)), (_e1996 * -0.9f));
param_614 = _e1990;
param_615 = vec3<f32>(0.7f, 0.22f, 0.26f);
param_616 = _e1999;
mtS_f((&param_614), (&param_615), (&param_616));
let _e2000 = param_614;
let _e2003 = given.uKind[1i];
let _e2005 = (_e1999 + 0.015f);
param_617 = _e2005;
let _e2006 = mtI_f((&param_617));
param_618 = _e2000;
param_619 = mix(vec3<f32>(0.89f, 0.47f, 0.47f), _e2003, vec3<f32>(0.12f, 0.12f, 0.12f));
param_620 = _e2006;
mtY_f((&param_618), (&param_619), (&param_620));
let _e2007 = param_618;
param_621 = (_e1999 + 0.002f);
let _e2009 = mtI_f((&param_621));
param_622 = (_e1999 + 0.004f);
param_623 = 0.0006f;
let _e2011 = mtL_f((&param_622), (&param_623));
param_624 = _e2005;
param_625 = 0.0006f;
let _e2012 = mtL_f((&param_624), (&param_625));
param_626 = (_e1999 + 0.0095f);
param_627 = 0.0016f;
let _e2015 = mtL_f((&param_626), (&param_627));
let _e2016 = cl[0u];
let _e2017 = q_12[1u];
param_628 = (_e2016 + _e2017);
param_629 = 0.013f;
param_630 = 0.0024f;
let _e2019 = mtR_f((&param_628), (&param_629), (&param_630));
param_631 = _e2007;
param_632 = vec3<f32>(0.95f, 0.84f, 0.62f);
param_633 = (_e2009 * max(max(_e2011, _e2012), (_e2015 * _e2019)));
mtY_f((&param_631), (&param_632), (&param_633));
let _e2023 = param_631;
bt = (_e1979 * vec2<f32>(28f, 34f));
let _e2026 = bt[1u];
let _e2027 = floor(_e2026);
let _e2034 = bt[0u];
bt[0u] = (_e2034 + (0.5f * (_e2027 - (floor((_e2027 / 2f)) * 2f))));
param_634 = (_e1999 + 0.019f);
let _e2037 = mtI_f((&param_634));
let _e2039 = bt;
param_635 = 0.16f;
param_636 = 0.08f;
param_637 = length((fract(_e2039) - vec2<f32>(0.5f, 0.5f)));
let _e2043 = mtM_f((&param_635), (&param_636), (&param_637));
param_638 = _e2023;
param_639 = vec3<f32>(0.97f, 0.8f, 0.74f);
param_640 = ((0.8f * _e2037) * _e2043);
mtY_f((&param_638), (&param_639), (&param_640));
let _e2045 = param_638;
let _e2046 = q_12[0u];
let _e2050 = q_12[1u];
bo = vec2<f32>(abs(((_e2046 - _e1443) - 0.3f)), (_e2050 - 0.062f));
let _e2054 = bo[0u];
let _e2058 = bo[1u];
let _e2061 = (length(vec2<f32>(max((_e2054 - 0.085f), 0f), _e2058)) - 0.021f);
param_641 = 0.012f;
param_642 = -0.02f;
let _e2062 = bo[1u];
param_643 = _e2062;
let _e2063 = mtM_f((&param_641), (&param_642), (&param_643));
param_644 = _e2045;
param_645 = mix(vec3<f32>(0.935f, 0.915f, 0.86f), vec3<f32>(0.66f, 0.6f, 0.6f), vec3(_e2063));
param_646 = _e2061;
mtS_f((&param_644), (&param_645), (&param_646));
let _e2066 = param_644;
param_647 = _e2061;
let _e2067 = mtI_f((&param_647));
let _e2068 = bo[0u];
param_648 = (_e2068 - 0.078f);
param_649 = 0.006f;
let _e2070 = mtL_f((&param_648), (&param_649));
param_650 = _e2066;
param_651 = vec3<f32>(0.7f, 0.3f, 0.25f);
param_652 = (_e2067 * _e2070);
mtY_f((&param_650), (&param_651), (&param_652));
let _e2072 = param_650;
phi_8412_ = _e2072;
} else {
let _e2494 = local_34;
phi_8403_ = _e2494;
phi_8396_ = 0i;
loop {
let _e2074 = phi_8403_;
let _e2076 = phi_8396_;
local_36 = _e2074;
if (_e2076 < 4i) {
let _e2078 = f32(_e2076);
let _e2079 = mtHw;
let _e2081 = ((2f * _e2079) + 0.5f);
let _e2082 = (_e2076 == 0i);
if _e2082 {
phi_8397_ = 1f;
} else {
let _e2083 = (0.25f * _e2078);
param_653 = (_e2083 - 0.25f);
param_654 = _e2083;
param_655 = (0.5f + (0.5f * _e1054));
let _e2087 = mtM_f((&param_653), (&param_654), (&param_655));
phi_8397_ = _e2087;
}
let _e2089 = phi_8397_;
if _e2082 {
phi_8400_ = vec2<f32>(-0.42f, -0.315f);
} else {
if (_e2076 == 1i) {
phi_8399_ = vec2<f32>(-0.08f, -0.2f);
} else {
phi_8399_ = select(vec2<f32>(0.34f, -0.13f), vec2<f32>(-0.86f, -0.38f), vec2((_e2076 == 2i)));
}
let _e2095 = phi_8399_;
phi_8400_ = _e2095;
}
let _e2097 = phi_8400_;
at = _e2097;
let _e2099 = at[1u];
let _e2105 = ((0.45f + (1.7f * (-0.1f - _e2099))) * mix(_e1011, 1f, 0.25f));
let _e2107 = at[0u];
let _e2108 = mtHw;
let _e2114 = (0.5f * _e2081);
let _e2115 = (((_e2107 * _e2108) + (_e1804 * (0.006f + (0.0012f * _e2078)))) + _e2114);
at[0u] = ((_e2115 - (floor((_e2115 / _e2081)) * _e2081)) - _e2114);
mtPx = (_e986 / _e2105);
let _e2123 = given.uTime;
param_656 = (0.02f * sin(((_e2123 * 0.43f) + (_e2078 * 1.3f))));
let _e2129 = rot_f((&param_656));
let _e2130 = (*p_8);
let _e2131 = at;
let _e2144 = given.uLevel;
let _e2148 = given.uPhrase;
let _e2150 = (0.15f * _e2078);
let _e2153 = mtN;
param_657 = (_e2150 - 0.1f);
param_658 = (_e2150 + 0.4f);
param_659 = ((_e2148 * _e2153) + 0.2f);
let _e2156 = mtM_f((&param_657), (&param_658), (&param_659));
let _e2160 = given.uCue;
param_660 = _e2074;
param_661 = ((_e2129 * ((_e2130 - _e2131) - vec2<f32>(0f, (0.0018f * sin(((_e2123 * 0.6f) + (_e2078 * 2f))))))) / vec2(_e2105));
param_662 = clamp((((0.32f + (0.2f * _e2144)) + ((0.7f * _e2148) * _e2156)) + (0.4f * _e2160)), 0f, 1f);
param_663 = _e2089;
mtBoat_f((&param_660), (&param_661), (&param_662), (&param_663));
let _e2164 = param_660;
local_35 = _e2164;
continue;
} else {
break;
}
continuing {
let _e2496 = local_35;
phi_8403_ = _e2496;
phi_8396_ = (_e2076 + 1i);
}
}
let _e2503 = local_36;
phi_8412_ = _e2503;
}
let _e2167 = phi_8412_;
let _e2168 = (*p_8)[1u];
if (_e2168 > -0.05f) {
return _e2167;
}
mtPx = _e986;
leaf[1i] = vec4<f32>(1f, 1f, 0.01f, 0f);
leaf[0i] = vec4<f32>(1f, 1f, 0.01f, 0f);
bud = vec3<f32>(9f, 9f, 0.01f);
let _e2172 = mix(_e1011, 1f, 0.35f);
let _e2173 = max(_e992, 0f);
phi_8427_ = 1000f;
phi_8411_ = _e2167;
phi_8408_ = 0i;
loop {
let _e2175 = phi_8427_;
let _e2177 = phi_8411_;
let _e2179 = phi_8408_;
local_39 = _e2177;
if (_e2179 < 13i) {
let _e2181 = f32(_e2179);
let _e2185 = fract(((_e2181 * 0.618f) + 0.1f));
let _e2187 = fract((_e2181 * 0.731f));
if _e1008 {
param_664 = -0.2f;
param_665 = 0.15f;
param_666 = ((0.6f + (0.5f * _e992)) - _e2185);
let _e2192 = mtM_f((&param_664), (&param_665), (&param_666));
phi_8414_ = ((0.017f * _e1417) * _e2192);
} else {
if ((_e2181 - (floor((_e2181 / 4f)) * 4f)) > 2.5f) {
param_667 = 0f;
param_668 = 0.8f;
param_669 = _e992;
let _e2202 = mtM_f((&param_667), (&param_668), (&param_669));
phi_8413_ = _e2202;
} else {
param_670 = (-1f + (0.6f * _e2185));
param_671 = (-0.5f + (0.4f * _e2185));
param_672 = _e992;
let _e2207 = mtM_f((&param_670), (&param_671), (&param_672));
phi_8413_ = _e2207;
}
let _e2209 = phi_8413_;
phi_8414_ = (((0.055f + (_e2181 * 0.0062500006f)) * _e2172) * _e2209);
}
let _e2212 = phi_8414_;
if _e1008 {
let _e2213 = mtHw;
let _e2215 = mtHw;
phi_8415_ = vec2<f32>(mix(-(_e2213), (_e2215 - (0.38f * _e1417)), (((_e2181 + 0.5f) + (0.6f * _e2185)) * 0.07692308f)), (-0.5f + ((0.01f + (0.014f * _e2187)) * _e1417)));
} else {
let _e2228 = mtHw;
phi_8415_ = vec2<f32>(((_e2228 + 0.04f) - ((_e2185 * ((0.14f + (_e2181 * 0.05166667f)) + ((1.1f * _e2173) * (0.4f + (_e2181 * 0.050000004f))))) * _e2172)), mix(-0.235f, -0.5f, (_e2181 * 0.083333336f)));
}
let _e2243 = phi_8415_;
let _e2246 = given.uTime;
let _e2253 = (*p_8);
let _e2254 = (_e2253 - (_e2243 + vec2((select(0.003f, 0.0006f, _e1008) * sin(((_e2246 * 0.27f) + _e2181))))));
l_1 = _e2254;
let _e2258 = l_1[1u];
l_1[1u] = (_e2258 / (0.42f + (0.14f * _e2187)));
let _e2260 = l_1;
if ((length(_e2260) < _e2212) && (_e2212 > 0.003f)) {
let _e2265 = leaf[0i];
leaf[1i] = _e2265;
let _e2266 = l_1;
leaf[0i] = vec4<f32>(_e2266.x, _e2266.y, _e2212, _e2185);
}
let _e2270 = select(4f, 2f, _e1008);
phi_8469_ = _e2175;
phi_8466_ = _e2177;
if ((_e2181 - (floor((_e2181 / _e2270)) * _e2270)) < 0.5f) {
let _e2277 = (_e2212 * select(0.78f, 1f, _e1008));
if _e1008 {
phi_8416_ = vec2<f32>((0.004f * _e1417), (0.003f * _e1417));
} else {
phi_8416_ = vec2<f32>(0f, (_e2212 * (0.4f + (0.5f * _e2187))));
}
let _e2286 = phi_8416_;
let _e2287 = (_e2254 - _e2286);
let _e2293 = (length((_e2287 - vec2<f32>(0f, (0.5f * _e2277)))) / max(_e2277, 0.002f));
phi_8468_ = _e2177;
if _e1376 {
param_673 = _e2254;
param_674 = vec2<f32>(-0.0018f, 0f);
param_675 = vec2<f32>(0.0018f, (_e2212 * 0.6f));
let _e2296 = mtBox_f((&param_673), (&param_674), (&param_675));
param_676 = _e2296;
let _e2297 = mtI_f((&param_676));
param_677 = _e2177;
param_678 = vec3<f32>(0.42f, 0.54f, 0.38f);
param_679 = (_e2297 * step(0.004f, _e2212));
mtY_f((&param_677), (&param_678), (&param_679));
let _e2300 = param_677;
phi_8468_ = _e2300;
}
let _e2302 = phi_8468_;
phi_8470_ = _e2175;
if ((_e2293 < _e2175) && (_e2277 > 0.003f)) {
bud = vec3<f32>(_e2287.x, _e2287.y, _e2277);
phi_8470_ = _e2293;
}
let _e2310 = phi_8470_;
phi_8469_ = _e2310;
phi_8466_ = _e2302;
}
let _e2312 = phi_8469_;
let _e2314 = phi_8466_;
local_37 = _e2312;
local_38 = _e2314;
continue;
} else {
break;
}
continuing {
let _e2506 = local_37;
phi_8427_ = _e2506;
let _e2509 = local_38;
phi_8411_ = _e2509;
phi_8408_ = (_e2179 + 1i);
}
}
let _e2521 = local_39;
phi_8410_ = _e2521;
phi_8409_ = 1i;
loop {
let _e2317 = phi_8410_;
let _e2319 = phi_8409_;
local_28 = _e2317;
if (_e2319 >= 0i) {
let _e2323 = leaf[_e2319][2u];
let _e2325 = leaf[_e2319];
let _e2327 = length(_e2325.xy);
let _e2330 = leaf[_e2319][1u];
let _e2333 = leaf[_e2319][0u];
let _e2335 = atan2(_e2330, (_e2333 + 0.00001f));
let _e2337 = ((_e2327 - _e2323) * 0.6f);
param_680 = _e2337;
let _e2338 = mtI_f((&param_680));
let _e2341 = leaf[_e2319][3u];
let _e2344 = leaf[_e2319][1u];
let _e2345 = leaf[_e2319][0u];
param_681 = _e2317;
param_682 = (mix(vec3<f32>(0.17f, 0.34f, 0.29f), vec3<f32>(0.36f, 0.53f, 0.38f), vec3(_e2341)) * (0.7f + (0.3f * clamp((0.5f + ((_e2344 - (0.3f * _e2345)) / _e2323)), 0f, 1f))));
param_683 = _e2338;
mtY_f((&param_681), (&param_682), (&param_683));
let _e2354 = param_681;
param_684 = (((fract((_e2335 * 2.069014f)) - 0.5f) * _e2327) * 0.29f);
param_685 = 0.0007f;
let _e2361 = mtL_f((&param_684), (&param_685));
param_686 = _e2323;
param_687 = (_e2323 * 0.6f);
param_688 = _e2327;
let _e2363 = mtM_f((&param_686), (&param_687), (&param_688));
param_689 = 0.05f;
param_690 = 0.2f;
param_691 = (_e2327 / _e2323);
let _e2366 = mtM_f((&param_689), (&param_690), (&param_691));
let _e2369 = leaf[_e2319][3u];
let _e2374 = given.uBands[i32((_e2369 * 15.9f))];
param_692 = (_e2337 + 0.003f);
param_693 = 0.0011f;
let _e2379 = mtL_f((&param_692), (&param_693));
param_694 = _e2354;
param_695 = vec3<f32>(0.7f, 0.8f, 0.62f);
param_696 = (_e2338 * (((0.55f + ((0.4f * _e2173) * _e2374)) * ((_e2361 * _e2363) * _e2366)) + (0.75f * _e2379)));
mtY_f((&param_694), (&param_695), (&param_696));
let _e2383 = param_694;
let _e2385 = leaf[_e2319][3u];
let _e2390 = given.uKind[i32((_e2385 * 4.9f))];
let _e2392 = leaf[_e2319][3u];
let _e2397 = given.uBands[i32((_e2392 * 15.9f))];
let _e2399 = mtN;
param_697 = _e2323;
param_698 = 0f;
param_699 = _e2327;
let _e2404 = mtM_f((&param_697), (&param_698), (&param_699));
param_700 = (_e2337 + 0.0008f);
param_701 = 0.0008f;
let _e2409 = mtL_f((&param_700), (&param_701));
let _e2410 = leaf[_e2319][0u];
param_702 = (abs(_e2410) - (0.04f * _e2327));
let _e2414 = mtI_f((&param_702));
let _e2415 = leaf[_e2319][1u];
param_703 = (_e2383 + (((_e2390 * (_e2173 * _e2338)) * (((0.33f * _e2397) * _e2399) + (0.1f * _e1046))) * _e2404));
param_704 = ((0.7f * _e2338) * max(_e2409, (_e2414 * step(_e2415, 0f))));
mtE_f((&param_703), (&param_704));
let _e2420 = param_703;
local_40 = _e2420;
continue;
} else {
break;
}
continuing {
let _e2523 = local_40;
phi_8410_ = _e2523;
phi_8409_ = (_e2319 - 1i);
}
}
let _e2425 = given.uLow;
let _e2429 = given.uKeys;
let _e2433 = local_28;
param_705 = _e2433;
let _e2434 = bud;
param_706 = _e2434.xy;
let _e2437 = bud[2u];
param_707 = _e2437;
param_708 = ((1f + ((0.05f + (0.2f * _e2173)) * _e2425)) + (0.25f * _e2429));
mtLotus_f((&param_705), (&param_706), (&param_707), (&param_708));
let _e2438 = param_705;
return _e2438;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_709: vec2<f32>;
var param_710: vec3<f32>;
var param_711: vec2<f32>;
var param_712: f32;
var phi_8471_: vec3<f32>;
let _e702 = (*p_9);
param_709 = _e702;
let _e703 = mtScene_f((&param_709));
let _e706 = given.uOwn[7i];
if (_e706 > 0f) {
param_710 = _e703;
let _e708 = (*p_9);
param_711 = _e708;
param_712 = _e706;
let _e709 = mtFrame_f((&param_710), (&param_711), (&param_712));
phi_8471_ = _e709;
} else {
phi_8471_ = _e703;
}
let _e711 = phi_8471_;
return _e711;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_713: f32;
var phi_8472_: f32;
let _e701 = given.uStand[0u];
param_713 = _e701;
let _e702 = rot_f((&param_713));
let _e703 = (*p_10);
(*p_10) = (_e702 * _e703);
let _e707 = given.uBend[0u];
if (_e707 > 1.5f) {
let _e709 = (6.2831855f / _e707);
let _e710 = (*p_10);
let _e711 = length(_e710);
if (_e711 > 0.00001f) {
let _e714 = (*p_10)[1u];
let _e716 = (*p_10)[0u];
phi_8472_ = atan2(_e714, _e716);
} else {
phi_8472_ = 0f;
}
let _e719 = phi_8472_;
let _e726 = abs(((_e719 - (floor((_e719 / _e709)) * _e709)) - (3.1415927f / _e707)));
(*p_10) = (vec2<f32>(cos(_e726), sin(_e726)) * _e711);
}
let _e733 = given.uBend[1u];
let _e735 = (*p_10);
let _e736 = (*p_10);
let _e741 = (*p_10);
(*p_10) = (_e741 * max(0.2f, (1f + ((0.55f * _e733) * dot(_e735, _e736)))));
let _e745 = given.uBend[2u];
let _e748 = (*p_10)[1u];
let _e751 = given.uTime;
let _e755 = (*p_10)[1u];
let _e763 = (*p_10)[0u];
let _e768 = (*p_10)[0u];
let _e777 = (*p_10);
(*p_10) = (_e777 + (vec2<f32>((sin(((_e748 * 9f) + (_e751 * 0.53f))) + (0.6f * sin(((_e755 * 21f) - (_e751 * 0.71f))))), (sin(((_e763 * 8f) - (_e751 * 0.47f))) + (0.6f * sin(((_e768 * 19f) + (_e751 * 0.67f)))))) * (0.02f * _e745)));
let _e779 = (*p_10);
let _e782 = given.uStand[3u];
let _e786 = given.uStand;
return ((_e779 / vec2(_e782)) + _e786.yz);
}
fn main_1() {
var param_714: vec2<f32>;
var param_715: vec2<f32>;
var param_716: vec3<f32>;
var param_717: vec2<f32>;
var param_718: vec3<f32>;
var param_719: f32;
var param_720: vec3<f32>;
var param_721: vec2<f32>;
var phi_8275_: vec2<f32>;
var phi_8276_: vec3<f32>;
let _e706 = gl_FragCoord_1[0u];
let _e709 = given.uRes[1u];
let _e711 = gl_FragCoord_1[1u];
let _e713 = gl_FragCoord_1;
let _e718 = vec4<f32>(_e706, (_e709 - _e711), _e713.z, _e713.w).xy;
let _e720 = given.uRes;
let _e724 = ((_e718 - (_e720 * 0.5f)) / vec2(_e709));
let _e726 = given.uSize;
let _e729 = (_e724 / vec2((0.5f + _e726)));
let _e731 = given.uWorld;
let _e732 = (_e731 > 0.5f);
phi_8275_ = _e729;
if _e732 {
param_714 = _e729;
let _e733 = worldStand_f((&param_714));
phi_8275_ = _e733;
}
let _e735 = phi_8275_;
param_715 = _e735;
let _e736 = render_f((&param_715));
let _e737 = max(_e736, vec3<f32>(0f, 0f, 0f));
phi_8276_ = _e737;
if _e732 {
param_716 = _e737;
param_717 = _e724;
let _e738 = worldColour_f((&param_716), (&param_717));
phi_8276_ = _e738;
}
let _e740 = phi_8276_;
param_718 = _e740;
let _e742 = given.uHue;
param_719 = _e742;
let _e743 = hueShift_f((&param_718), (&param_719));
param_720 = _e743;
let _e744 = grade_f((&param_720));
let _e746 = given.uTime;
param_721 = (_e718 + vec2((fract(_e746) * 91.7f)));
let _e751 = hash21_f((&param_721));
let _e756 = clamp((_e744 + vec3(((_e751 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e756.x, _e756.y, _e756.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
