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
var<private> twD: vec4<f32>;
var<private> twE: vec4<f32>;
var<private> twH: vec4<f32>;
var<private> twD4_: f32;
var<private> twE4_: f32;
var<private> twOver: vec3<f32>;
var<private> twOverA: f32;
var<private> twLit: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> twOpen: f32;
var<private> twG: f32;
var<private> twSide: f32;
var<private> twSlow: vec2<f32>;
var<private> twP: vec2<f32>;
var<private> twStep: vec2<f32>;
var<private> twPx: f32;
var<private> twWeather: vec3<f32>;
var<private> twSun: vec2<f32>;
var<private> twFibre: f32;
var<private> twHard: f32;
var<private> twBack: f32;
var<private> twLeft: f32;
var<private> twThick: f32;
var<private> twFray: vec2<f32>;
var<private> twClean: f32;
var<private> twReach: f32;
var<private> twCurl: f32;
var<private> twBurn: f32;
var<private> twCol: vec3<f32>;
var<private> twTear: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e787 = (*p);
(*p) = fract((_e787 * vec2<f32>(105.354f, 406.228f)));
let _e790 = (*p);
let _e791 = (*p);
let _e794 = (*p);
(*p) = (_e794 + vec2(dot(_e790, (_e791 + vec2<f32>(47.04f, 47.04f)))));
let _e798 = (*p)[0u];
let _e800 = (*p)[1u];
return fract((_e798 * _e800));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e787 = (*c);
let _e795 = (*c)[2u];
let _e799 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e787.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e799)) * _e795);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e789 = (*c_1);
let _e794 = (*c_1);
let _e800 = (*c_1)[2u];
let _e802 = (*c_1)[1u];
let _e805 = mix(vec4<f32>(_e789.z, _e789.y, -1f, 0.6666667f), vec4<f32>(_e794.y, _e794.z, 0f, -0.33333334f), vec4(step(_e800, _e802)));
q = _e805;
let _e808 = (*c_1)[0u];
let _e813 = (*c_1)[0u];
let _e818 = q[0u];
let _e819 = (*c_1)[0u];
r = mix(vec4<f32>(_e805.x, _e805.y, _e805.w, _e808), vec4<f32>(_e813, _e805.y, _e805.z, _e805.x), vec4(step(_e818, _e819)));
let _e824 = r[0u];
let _e826 = r[3u];
let _e828 = r[1u];
let _e830 = (_e824 - min(_e826, _e828));
let _e832 = r[2u];
let _e833 = r[3u];
let _e834 = r[1u];
let _e841 = r[0u];
let _e844 = r[0u];
return vec3<f32>(abs((_e832 + ((_e833 - _e834) / ((6f * _e830) + 0.000001f)))), (_e830 / (_e841 + 0.000001f)), _e844);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4994_: bool;
let _e791 = given.uCalm;
let _e792 = (_e791 <= 0f);
phi_4994_ = _e792;
if _e792 {
let _e794 = given.uPull;
phi_4994_ = (_e794 <= 0f);
}
let _e797 = phi_4994_;
if _e797 {
let _e798 = (*c_2);
return _e798;
}
let _e799 = (*c_2);
param = _e799;
let _e800 = gradeToHsv_f((&param));
h = _e800;
let _e802 = given.uArcMid;
let _e804 = given.uArcWide;
let _e806 = h[0u];
let _e814 = h[1u];
let _e817 = h[2u];
param_1 = vec3<f32>(fract((_e802 + (_e804 * sin((6.2831855f * (_e806 - 0.32f)))))), (_e814 * 0.9f), _e817);
let _e819 = gradeToRgb_f((&param_1));
let _e820 = (*c_2);
let _e822 = given.uPull;
(*c_2) = mix(_e820, _e819, vec3(_e822));
let _e825 = (*c_2);
let _e827 = (*c_2);
(*c_2) = mix(_e827, vec3(dot(_e825, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e791));
let _e831 = min(_e791, 0.5f);
let _e832 = (*c_2);
return ((_e832 * (1f - (0.2f * _e831))) + vec3((0.024f * _e831)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e788 = (*turn);
let _e789 = (_e788 * 6.2831855f);
let _e790 = cos(_e789);
let _e791 = (*c_3);
let _e793 = (*c_3);
let _e798 = (*c_3);
return (((_e791 * _e790) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e793) * sin(_e789))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e798)) * (1f - _e790)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e787 = (*c_4);
return dot(_e787, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5302_: f32;
var phi_5303_: vec3<f32>;
var phi_5304_: f32;
let _e791 = (*c_5);
let _e795 = given.uTouch[0u];
(*c_5) = (min(_e791, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e795)));
let _e799 = (*c_5);
let _e802 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e799, vec3((1f + (select(1.1f, 0.7f, (_e802 < 0f)) * _e802)))), vec3<f32>(0f, 0f, 0f));
let _e810 = (*c_5);
param_2 = _e810;
let _e811 = worldLight_f((&param_2));
let _e814 = given.uTouch[3u];
phi_5302_ = _e811;
if (_e814 > 0f) {
let _e816 = (*c_5);
(*c_5) = max((_e816 + vec3((_e814 * (1f - (2f * min(_e811, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e824 = (*c_5);
param_3 = _e824;
let _e825 = worldLight_f((&param_3));
phi_5302_ = _e825;
}
let _e827 = phi_5302_;
let _e829 = given.uToned;
if (_e829 > 0f) {
let _e831 = clamp(_e827, 0f, 1f);
if (_e831 < 0.5f) {
let _e835 = given.uTones[0i];
let _e838 = given.uTones[1i];
phi_5303_ = mix(_e835, _e838, vec3(smoothstep(0f, 0.5f, _e831)));
} else {
let _e844 = given.uTones[1i];
let _e847 = given.uTones[2i];
phi_5303_ = mix(_e844, _e847, vec3(smoothstep(0.5f, 1f, _e831)));
}
let _e852 = phi_5303_;
let _e853 = (*c_5);
(*c_5) = mix(_e853, _e852, vec3(_e829));
}
let _e856 = (*c_5);
param_4 = _e856;
let _e857 = worldLight_f((&param_4));
let _e859 = (*c_5);
let _e862 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e857), _e859, vec3((1f + (select(1.2f, 1f, (_e862 < 0f)) * _e862)))), vec3<f32>(0f, 0f, 0f));
let _e872 = given.uMist[3u];
if (_e872 > 0f) {
let _e875 = (*p_1)[1u];
let _e877 = clamp((0.5f + _e875), 0f, 1f);
let _e879 = given.uMistFrom;
if (_e879 < 0f) {
phi_5304_ = mix(1f, (1f - _e877), -(_e879));
} else {
phi_5304_ = mix(1f, _e877, _e879);
}
let _e886 = phi_5304_;
let _e887 = (*c_5);
let _e889 = given.uMist;
(*c_5) = mix(_e887, _e889.xyz, vec3(clamp((_e872 * mix(1f, (1.4f * _e886), abs(_e879))), 0f, 1f)));
}
let _e898 = (*c_5);
let _e900 = given.uEdge;
let _e901 = (*p_1);
return (_e898 * (1f - (_e900 * smoothstep(0.3f, 1.05f, length((_e901 * vec2<f32>(0.8f, 1.1f)))))));
}
fn twShade_f(s: ptr<function, f32>) -> vec3<f32> {
let _e788 = given.uTone;
let _e791 = (*s);
return mix(mix(vec3<f32>(0.42f, 0.43f, 0.5f), vec3<f32>(0.27f, 0.28f, 0.36f), vec3(_e788)), vec3<f32>(1f, 1f, 1f), vec3(_e791));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e787 = (*a);
let _e788 = cos(_e787);
let _e789 = (*a);
let _e790 = sin(_e789);
return mat2x2<f32>(vec2<f32>(_e788, -(_e790)), vec2<f32>(_e790, _e788));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e792 = (*p_2);
let _e793 = floor(_e792);
let _e794 = (*p_2);
let _e795 = fract(_e794);
f = ((_e795 * _e795) * (vec2<f32>(3f, 3f) - (_e795 * 2f)));
param_5 = _e793;
let _e800 = hash21_f((&param_5));
param_6 = (_e793 + vec2<f32>(1f, 0f));
let _e802 = hash21_f((&param_6));
let _e804 = f[0u];
param_7 = (_e793 + vec2<f32>(0f, 1f));
let _e807 = hash21_f((&param_7));
param_8 = (_e793 + vec2<f32>(1f, 1f));
let _e809 = hash21_f((&param_8));
let _e810 = f[0u];
let _e813 = f[1u];
return mix(mix(_e800, _e802, _e804), mix(_e807, _e809, _e810), _e813);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_5169_: f32;
var phi_5168_: f32;
var phi_5167_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5169_ = 0.5f;
phi_5168_ = 0f;
phi_5167_ = 0i;
loop {
let _e790 = phi_5169_;
let _e792 = phi_5168_;
let _e794 = phi_5167_;
local = _e792;
if (_e794 < 5i) {
let _e796 = (*p_3);
param_9 = _e796;
let _e797 = noise_f((&param_9));
param_10 = 0.5f;
let _e800 = rot_f((&param_10));
let _e801 = (*p_3);
(*p_3) = (((_e800 * _e801) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e790 * 0.5f);
local_2 = (_e792 + (_e790 * _e797));
continue;
} else {
break;
}
continuing {
let _e811 = local_1;
phi_5169_ = _e811;
let _e814 = local_2;
phi_5168_ = _e814;
phi_5167_ = (_e794 + 1i);
}
}
let _e808 = local;
return _e808;
}
fn twTri_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e793 = (*p_4)[1u];
let _e796 = (*p_4)[0u];
(*p_4)[0u] = (_e796 + (_e793 * 0.37f));
let _e798 = (*p_4);
let _e799 = floor(_e798);
let _e800 = (*p_4);
f_1 = (_e800 - _e799);
param_11 = _e799;
let _e802 = hash21_f((&param_11));
param_12 = (_e799 + vec2<f32>(1f, 1f));
let _e804 = hash21_f((&param_12));
let _e806 = f_1[0u];
let _e808 = f_1[1u];
if (_e806 > _e808) {
param_13 = (_e799 + vec2<f32>(1f, 0f));
let _e811 = hash21_f((&param_13));
let _e813 = f_1[0u];
let _e817 = f_1[1u];
return ((_e802 + ((_e811 - _e802) * _e813)) + ((_e804 - _e811) * _e817));
}
param_14 = (_e799 + vec2<f32>(0f, 1f));
let _e821 = hash21_f((&param_14));
let _e823 = f_1[1u];
let _e827 = f_1[0u];
return ((_e802 + ((_e821 - _e802) * _e823)) + ((_e804 - _e821) * _e827));
}
fn twLime_f(p_5: ptr<function, vec2<f32>>, under: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var phi_5221_: mat2x2<f32>;
var phi_5222_: vec3<f32>;
let _e794 = (*p_5);
param_15 = (_e794 * 3f);
let _e796 = noise_f((&param_15));
let _e797 = (*p_5);
let _e800 = (_e797 + vec2((0.06f * _e796)));
let _e801 = twSun;
let _e804 = (*p_5);
param_16 = (_e804 * vec2<f32>(9f, 30f));
let _e806 = noise_f((&param_16));
phi_5221_ = mat2x2<f32>(vec2<f32>(7f, 90f), vec2<f32>(2f, 26f));
if ((_e796 + (0.35f * _e806)) > 0.68f) {
phi_5221_ = mat2x2<f32>(vec2<f32>(60f, 2f), vec2<f32>(-95f, 7f));
}
let _e811 = phi_5221_;
param_17 = (_e811 * _e800);
let _e813 = noise_f((&param_17));
param_18 = (_e811 * (_e800 + (_e801 * 0.004f)));
let _e815 = noise_f((&param_18));
let _e816 = (*p_5);
param_19 = ((_e816 * vec2<f32>(5f, 3f)) + vec2<f32>(11f, 11f));
let _e819 = noise_f((&param_19));
let _e823 = smoothstep(0.35f, 0.85f, ((_e819 * 0.75f) + (_e813 * 0.3f)));
let _e824 = (*p_5);
param_20 = (_e824 * vec2<f32>(34f, 22f));
let _e826 = twTri_f((&param_20));
let _e833 = given.uOwn[3i];
if (_e833 > 0f) {
let _e837 = given.uKind[1i];
phi_5222_ = mix(vec3<f32>(0.9f, 0.905f, 0.9f), _e837, vec3(_e833));
} else {
phi_5222_ = vec3<f32>(0.9f, 0.905f, 0.9f);
}
let _e841 = phi_5222_;
let _e842 = (*under);
return ((mix(_e841, max(_e842, vec3((0.35f - (0.3f * max(_e833, 0f))))), vec3(max((0.04f + ((0.3f * _e823) * _e823)), (0.55f * smoothstep(0f, 0.015f, (((_e826 * 0.5f) + _e819) - 1.17f)))))) * (1f + (0.13f * (_e813 - _e815)))) * (0.98f + (0.04f * _e796)));
}
fn twSheet_f(i: ptr<function, i32>, p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var m: vec2<f32>;
var param_23: f32;
var sd: vec2<f32>;
var phi_5170_: vec3<f32>;
var phi_5171_: vec3<f32>;
var phi_5172_: vec3<f32>;
var phi_5195_: vec3<f32>;
var phi_5183_: vec3<f32>;
var phi_5198_: vec3<f32>;
var phi_5186_: vec3<f32>;
var phi_5197_: vec3<f32>;
var phi_5185_: vec3<f32>;
var phi_5196_: vec3<f32>;
var phi_5184_: vec3<f32>;
var phi_5194_: vec3<f32>;
var phi_5182_: vec3<f32>;
var phi_5193_: vec3<f32>;
var phi_5181_: vec3<f32>;
var phi_5192_: vec3<f32>;
var phi_5179_: vec3<f32>;
var phi_5173_: vec3<f32>;
var phi_5174_: vec3<f32>;
var phi_5175_: vec3<f32>;
var phi_5176_: vec3<f32>;
var phi_5177_: vec3<f32>;
var phi_5203_: vec3<f32>;
var phi_5206_: vec3<f32>;
var phi_5204_: vec3<f32>;
var phi_5213_: vec3<f32>;
var phi_5208_: vec3<f32>;
var phi_5220_: f32;
var phi_5219_: f32;
var phi_5218_: f32;
var phi_5217_: f32;
let _e794 = (*i);
let _e795 = f32(_e794);
let _e796 = (*p_6);
let _e803 = (*p_6)[1u];
let _e806 = (*p_6)[0u];
q_1 = (((_e796 + (vec2<f32>(-(_e803), _e806) * ((fract(((_e795 * 0.37f) + 0.3f)) * 0.06f) - 0.03f))) + (vec2<f32>(0.31f, 0.17f) * _e795)) + vec2<f32>(0.06f, 0.1f));
let _e819 = given.uOwn[4i];
let _e823 = exp2((select(-1.2f, -1.7f, (_e819 > 0f)) * _e819));
let _e824 = ((0.58f - (0.04f * _e795)) * _e823);
let _e825 = ((0.84f - (0.06f * _e795)) * _e823);
let _e827 = q_1[0u];
let _e829 = floor((_e827 / _e824));
let _e831 = q_1[1u];
param_21 = vec2<f32>(_e829, ((_e795 * 3.1f) + 2f));
let _e836 = hash21_f((&param_21));
let _e837 = ((_e831 / _e825) + _e836);
let _e838 = floor(_e837);
let _e839 = q_1[0u];
let _e843 = vec2<f32>(((_e839 / _e824) - _e829), (_e837 - _e838));
param_22 = vec2<f32>((_e829 + (_e795 * 11.3f)), (_e838 - (_e795 * 5.7f)));
let _e849 = hash21_f((&param_22));
let _e851 = fract((_e849 * 17.31f));
let _e852 = (*i);
if (_e852 == 0i) {
if (_e849 < 0.48f) {
phi_5171_ = vec3<f32>(0.9f, 0.85f, 0.73f);
} else {
if (_e849 < 0.6f) {
phi_5170_ = vec3<f32>(0.115f, 0.11f, 0.12f);
} else {
phi_5170_ = select(vec3<f32>(0.78f, 0.82f, 0.76f), vec3<f32>(0.87f, 0.71f, 0.42f), vec3((_e849 < 0.8f)));
}
let _e860 = phi_5170_;
phi_5171_ = _e860;
}
let _e862 = phi_5171_;
if (_e849 < 0.4f) {
phi_5172_ = vec3<f32>(0.596f, 0.242f, 0.206f);
} else {
phi_5172_ = select(vec3<f32>(0.16f, 0.15f, 0.15f), vec3<f32>(0.9f, 0.85f, 0.73f), vec3(((_e849 < 0.6f) && (_e849 > 0.48f))));
}
let _e870 = phi_5172_;
phi_5192_ = _e870;
phi_5179_ = _e862;
} else {
let _e871 = (*i);
if (_e871 == 1i) {
let _e875 = given.uKind[2i];
phi_5193_ = select(vec3<f32>(0.9f, 0.85f, 0.73f), vec3<f32>(0.075f, 0.07f, 0.075f), vec3((_e849 < 0.5f)));
phi_5181_ = mix(vec3<f32>(0.83f, 0.57f, 0.15f), _e875, vec3<f32>(0.25f, 0.25f, 0.25f));
} else {
let _e880 = (*i);
if (_e880 == 2i) {
let _e884 = given.uKind[3i];
let _e885 = (_e884 * vec3<f32>(0.5f, 0.55f, 0.58f));
phi_5195_ = _e885;
phi_5183_ = vec3<f32>(0.92f, 0.83f, 0.71f);
if (_e849 < 0.55f) {
phi_5195_ = vec3<f32>(0.92f, 0.83f, 0.71f);
phi_5183_ = _e885;
}
let _e888 = phi_5195_;
let _e890 = phi_5183_;
phi_5194_ = _e888;
phi_5182_ = _e890;
} else {
let _e891 = (*i);
if (_e891 == 3i) {
let _e895 = given.uKind[4i];
phi_5196_ = select(vec3<f32>(0.075f, 0.07f, 0.075f), vec3<f32>(0.92f, 0.66f, 0.5f), vec3((_e849 < 0.5f)));
phi_5184_ = mix(vec3<f32>(0.52f, 0.09f, 0.075f), _e895, vec3<f32>(0.28f, 0.28f, 0.28f));
} else {
let _e900 = (*i);
if (_e900 == 4i) {
let _e904 = given.uKind[1i];
let _e906 = mix(vec3<f32>(0.075f, 0.07f, 0.075f), (_e904 * 0.35f), vec3<f32>(0.4f, 0.4f, 0.4f));
let _e908 = mix((_e904 * 0.92f), vec3<f32>(0.72f, 0.36f, 0.38f), vec3<f32>(0.45f, 0.45f, 0.45f));
phi_5198_ = _e908;
phi_5186_ = _e906;
if (_e849 > 0.5f) {
phi_5198_ = _e906;
phi_5186_ = _e908;
}
let _e911 = phi_5198_;
let _e913 = phi_5186_;
phi_5197_ = _e911;
phi_5185_ = _e913;
} else {
let _e916 = given.uKind[0i];
phi_5197_ = select(vec3<f32>(0.9f, 0.85f, 0.73f), vec3<f32>(0.0588f, 0.1806f, 0.168f), vec3((_e849 < 0.5f)));
phi_5185_ = mix(vec3<f32>(0.14f, 0.43f, 0.4f), _e916, vec3<f32>(0.3f, 0.3f, 0.3f));
}
let _e922 = phi_5197_;
let _e924 = phi_5185_;
phi_5196_ = _e922;
phi_5184_ = _e924;
}
let _e926 = phi_5196_;
let _e928 = phi_5184_;
phi_5194_ = _e926;
phi_5182_ = _e928;
}
let _e930 = phi_5194_;
let _e932 = phi_5182_;
phi_5193_ = _e930;
phi_5181_ = _e932;
}
let _e934 = phi_5193_;
let _e936 = phi_5181_;
phi_5192_ = _e934;
phi_5179_ = _e936;
}
let _e938 = phi_5192_;
let _e940 = phi_5179_;
let _e943 = given.uOwn[3i];
phi_5206_ = _e938;
phi_5204_ = _e940;
if (_e943 > 0f) {
let _e945 = (*i);
if (_e945 == 0i) {
let _e949 = given.uKind[1i];
phi_5177_ = _e949;
} else {
let _e950 = (*i);
if (_e950 == 1i) {
let _e954 = given.uKind[2i];
phi_5176_ = _e954;
} else {
let _e955 = (*i);
if (_e955 == 2i) {
let _e959 = given.uKind[3i];
phi_5175_ = _e959;
} else {
let _e960 = (*i);
if (_e960 == 3i) {
let _e964 = given.uKind[4i];
phi_5174_ = _e964;
} else {
let _e965 = (*i);
if (_e965 == 4i) {
let _e969 = given.uKind[1i];
let _e972 = given.uKind[0i];
phi_5173_ = mix(_e969, _e972, vec3<f32>(0.5f, 0.5f, 0.5f));
} else {
let _e976 = given.uKind[0i];
phi_5173_ = _e976;
}
let _e978 = phi_5173_;
phi_5174_ = _e978;
}
let _e980 = phi_5174_;
phi_5175_ = _e980;
}
let _e982 = phi_5175_;
phi_5176_ = _e982;
}
let _e984 = phi_5176_;
phi_5177_ = _e984;
}
let _e986 = phi_5177_;
let _e989 = (_e986 * (0.9f + (0.2f * _e849)));
let _e990 = vec3(_e943);
if (_e849 < 0.5f) {
phi_5203_ = mix(_e989, vec3<f32>(1f, 0.97f, 0.9f), vec3<f32>(0.4f, 0.4f, 0.4f));
} else {
phi_5203_ = (_e989 * 0.55f);
}
let _e996 = phi_5203_;
phi_5206_ = mix(_e938, _e996, _e990);
phi_5204_ = mix(_e940, _e989, _e990);
}
let _e999 = phi_5206_;
let _e1001 = phi_5204_;
phi_5213_ = _e999;
phi_5208_ = _e1001;
if (_e943 < 0f) {
let _e1007 = (vec3<f32>(0.955f, 0.93f, 0.87f) * ((0.94f + (0.06f * _e849)) - (0.02f * _e795)));
let _e1009 = vec3(-(_e943));
phi_5213_ = mix(_e999, (_e1007 * 0.95f), _e1009);
phi_5208_ = mix(_e1001, _e1007, _e1009);
}
let _e1014 = phi_5213_;
let _e1016 = phi_5208_;
let _e1018 = vec2<f32>(_e824, _e825);
let _e1021 = (((_e843 - vec2<f32>(0.5f, 0.5f)) * _e1018) / vec2(_e823));
m = _e1021;
let _e1022 = twPx;
let _e1024 = ((_e1022 * 1.2f) / _e823);
if (_e851 < 0.22f) {
phi_5217_ = smoothstep(-(_e1024), _e1024, (0.21f - length((_e1021 - vec2<f32>(0.1f, 0.06f)))));
} else {
if (_e851 < 0.42f) {
let _e1034 = m[1u];
let _e1037 = m[0u];
phi_5218_ = smoothstep(-(_e1024), _e1024, (((_e1034 * 0.9f) + ((_e1037 * (_e849 - 0.5f)) * 1.6f)) - 0.1f));
} else {
if (_e851 < 0.52f) {
let _e1047 = m[0u];
let _e1050 = m[1u];
phi_5219_ = smoothstep(-(_e1024), _e1024, (0.034f - (abs((fract(((_e1047 * 6.5f) + ((_e1050 * (_e849 - 0.5f)) * 5f))) - 0.5f)) * 0.15384616f)));
} else {
phi_5220_ = 0f;
if (_e851 < 0.72f) {
param_23 = 0.5f;
let _e1062 = rot_f((&param_23));
let _e1068 = m[1u];
let _e1077 = given.uKeys;
phi_5220_ = smoothstep(-(_e1024), _e1024, (((clamp(((0.45f + ((1.1f * _e1068) / _e825)) + (0.5f * (_e849 - 0.5f))), 0f, 1f) * (0.6f + (0.12f * _e1077))) - length((fract(((_e1062 * _e1021) * 34f)) - vec2<f32>(0.5f, 0.5f)))) * 0.029411765f));
}
let _e1087 = phi_5220_;
phi_5219_ = _e1087;
}
let _e1089 = phi_5219_;
phi_5218_ = _e1089;
}
let _e1091 = phi_5218_;
phi_5217_ = _e1091;
}
let _e1093 = phi_5217_;
sd = (min(_e843, (vec2<f32>(1f, 1f) - _e843)) * _e1018);
let _e1104 = sd[0u];
let _e1106 = sd[1u];
let _e1111 = (mix(_e1016, _e1014, vec3(((_e1093 * 0.9f) * (1f + min(_e819, 0f))))) * (0.75f + (0.25f * smoothstep(0f, 0.003f, min(_e1104, _e1106)))));
let _e1114 = twWeather[0u];
let _e1120 = twWeather[1u];
let _e1123 = twWeather[2u];
let _e1131 = twWeather[1u];
return (mix(mix(_e1111, mix(vec3<f32>(0.955f, 0.93f, 0.87f), _e1111, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3((0.4f * smoothstep(0.5f, 0.95f, _e1114)))), vec3<f32>(0.9168f, 0.8928f, 0.8352f), vec3((0.32f * smoothstep(0f, 0.16f, (((_e1120 * 0.75f) + (_e1123 * 0.5f)) - 0.98f))))) * (0.9f + (0.16f * _e1131)));
}
fn twLayer_f(i_1: ptr<function, i32>, d: ptr<function, f32>, e: ptr<function, f32>, h_1: ptr<function, f32>) {
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: i32;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec3<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var phi_5239_: f32;
var phi_5237_: f32;
var phi_5240_: f32;
var phi_5252_: f32;
var phi_5246_: f32;
var phi_2079_: bool;
var phi_5242_: vec3<f32>;
var phi_5257_: vec3<f32>;
var phi_5258_: vec3<f32>;
var phi_5262_: f32;
var phi_5261_: vec3<f32>;
var phi_5260_: vec3<f32>;
var phi_5263_: vec3<f32>;
var phi_5264_: vec3<f32>;
var phi_5265_: vec3<f32>;
let _e800 = twLeft;
if (_e800 < 0.004f) {
return;
}
let _e802 = (*i_1);
let _e803 = f32(_e802);
let _e804 = (*d);
phi_5252_ = 0f;
phi_5246_ = 0f;
if (_e804 < 0.11f) {
let _e806 = twP;
param_24 = ((_e806 * vec2<f32>(7f, 3.4f)) + vec2((_e803 * 13.7f)));
let _e811 = twTri_f((&param_24));
let _e812 = (_e811 - 0.5f);
let _e814 = given.uVar;
let _e817 = (_e812 * (0.1f - (0.03f * _e814)));
let _e821 = (((_e811 - 0.83000004f) * 0.22f) - (0.06f * _e814));
let _e822 = (*d);
let _e823 = (*e);
let _e827 = twThick;
if (max((max(_e822, _e823) + _e817), _e821) < (-0.03f - (0.05f * _e827))) {
return;
}
let _e831 = twP;
param_25 = ((mat2x2<f32>(vec2<f32>(21f, 10f), vec2<f32>(-14f, 15f)) * _e831) - vec2((_e803 * 5.3f)));
let _e836 = twTri_f((&param_25));
let _e837 = (_e836 - 0.5f);
let _e838 = (_e837 * 0.02f);
let _e840 = twFray[0u];
let _e842 = given.uHigh;
let _e847 = (_e817 + (_e838 + (_e840 * (0.004f + (0.004f * _e842)))));
let _e848 = twFray[0u];
let _e851 = (_e821 + (_e838 + (_e848 * 0.004f)));
let _e852 = twClean;
phi_5239_ = _e847;
phi_5237_ = _e851;
if (_e852 > 0f) {
let _e854 = twClean;
let _e858 = twClean;
phi_5239_ = (_e847 * (1f - (0.96f * _e854)));
phi_5237_ = (_e851 - (0.3f * _e858));
}
let _e862 = phi_5239_;
let _e864 = phi_5237_;
let _e867 = given.uOwn[1i];
phi_5240_ = _e864;
if (_e867 != 0f) {
phi_5240_ = (_e864 - (0.3f * abs(_e867)));
}
let _e873 = phi_5240_;
let _e874 = (*d);
(*d) = max((_e874 + _e862), _e873);
let _e877 = (*e);
(*e) = max((_e877 + _e862), _e873);
phi_5252_ = _e812;
phi_5246_ = _e837;
}
let _e881 = phi_5252_;
let _e883 = phi_5246_;
let _e884 = (*d);
let _e885 = (*h_1);
(*d) = min(_e884, _e885);
let _e887 = twPx;
let _e889 = twPx;
let _e890 = (*d);
let _e891 = smoothstep(-(_e887), _e889, _e890);
if (_e891 > 0.002f) {
let _e893 = (*i_1);
param_26 = _e893;
let _e894 = twP;
param_27 = _e894;
let _e895 = twSheet_f((&param_26), (&param_27));
let _e896 = (*i_1);
let _e897 = (_e896 == 0i);
phi_2079_ = _e897;
if _e897 {
let _e899 = given.uVar;
phi_2079_ = (_e899 > 0.5f);
}
let _e902 = phi_2079_;
phi_5242_ = _e895;
if _e902 {
let _e903 = twP;
param_28 = _e903;
param_29 = _e895;
let _e904 = twLime_f((&param_28), (&param_29));
phi_5242_ = _e904;
}
let _e906 = phi_5242_;
let _e907 = twBack;
phi_5257_ = _e906;
if (_e907 > 0f) {
let _e918 = given.uKind[0i];
let _e925 = given.uKind[3i];
let _e927 = twP[1u];
let _e929 = twP[0u];
let _e932 = given.uTravel;
let _e942 = given.uDrone;
let _e945 = twP;
let _e951 = twP;
param_30 = (_e951 * 2.4f);
let _e953 = noise_f((&param_30));
let _e957 = (mix(_e918, _e925, vec3(smoothstep(-0.45f, 0.4f, (_e927 + (0.12f * sin(((_e929 * 2f) + (_e932 * 0.05f)))))))) * (((0.82f + (0.2f * _e942)) * (1.12f - (0.35f * length((_e945 * vec2<f32>(0.8f, 1f)))))) * (0.9f + (0.2f * _e953))));
let _e958 = twP;
let _e959 = (_e958 - vec2<f32>(-0.22f, -0.12f));
let _e968 = dot(_e959, _e959);
let _e975 = (*i_1);
let _e979 = twBack;
phi_5257_ = mix(_e906, select((((_e906 * _e906) * ((0.16f + (0.05f * _e803)) + ((0.035f * _e803) * _e803))) + (((_e918 * _e906) * 0.03f) * _e803)), (_e957 + (((((vec3<f32>(1f, 1f, 1f) - _e957) * _e925) * 0.5f) * (1f - smoothstep(0.09f, 0.1f, length(_e959)))) + ((_e925 * 0.16f) * exp((_e968 * -7f))))), vec3((_e975 == 5i))), vec3(_e979));
}
let _e983 = phi_5257_;
let _e984 = (*d);
phi_5264_ = _e983;
if (_e984 < 0.11f) {
let _e986 = (*e);
let _e987 = (*d);
let _e989 = twReach;
let _e990 = twCurl;
let _e993 = clamp(((_e986 - _e987) / (_e989 * _e990)), -1f, 1f);
let _e995 = given.uHigh;
let _e999 = (*i_1);
let _e1001 = (*i_1);
let _e1014 = (0.002f + (((0.018f + (0.008f * _e995)) * clamp((0.55f - ((0.6f * _e993) * select(-1f, 1f, ((_e999 == 0i) || (_e1001 == 2i))))), 0f, 1f)) * clamp(((0.35f + (1.6f * _e883)) + _e881), 0f, 1f)));
let _e1015 = (*d);
let _e1018 = twFray[1u];
let _e1022 = (*d);
let _e1028 = twFray[0u];
let _e1031 = (vec3<f32>(0.955f, 0.93f, 0.87f) * ((0.88f + (0.14f * clamp((_e1022 / _e1014), 0f, 1f))) + (0.14f * _e1028)));
let _e1032 = twClean;
let _e1034 = (smoothstep(-0.0015f, 0.0015f, ((_e1014 - _e1015) + (_e1018 * 0.006f))) * (1f - _e1032));
let _e1035 = twBack;
phi_5258_ = _e1031;
if (_e1035 > 0f) {
let _e1039 = given.uKind[0i];
let _e1044 = given.uLevel;
let _e1048 = twBack;
phi_5258_ = mix(_e1031, ((_e1031 * (vec3<f32>(0.18f, 0.18f, 0.18f) + (_e1039 * 0.75f))) * (0.75f + (0.3f * _e1044))), vec3(_e1048));
}
let _e1052 = phi_5258_;
let _e1053 = twBurn;
phi_5262_ = _e1034;
phi_5261_ = _e1052;
phi_5260_ = _e983;
if (_e1053 > 0f) {
let _e1055 = (*d);
let _e1059 = twFray[1u];
let _e1061 = ((max(_e1055, 0f) + (0.012f * _e883)) + (0.006f * _e1059));
let _e1062 = twBurn;
let _e1063 = max(_e1061, 0f);
let _e1071 = twFray[0u];
let _e1075 = twBurn;
let _e1082 = twBurn;
phi_5262_ = mix(_e1034, (1f - smoothstep(-0.004f, 0.004f, (_e1061 - (_e1014 * 1.5f)))), _e1082);
phi_5261_ = mix(_e1052, (vec3<f32>(0.035f, 0.026f, 0.022f) * (1f + (0.8f * _e1071))), vec3(_e1075));
phi_5260_ = (_e983 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.24f, 0.14f), vec3((_e1062 * exp((_e1063 * -30f))))));
}
let _e1085 = phi_5262_;
let _e1087 = phi_5261_;
let _e1089 = phi_5260_;
let _e1091 = mix(_e1089, _e1087, vec3(_e1085));
let _e1092 = twBurn;
phi_5263_ = _e1091;
if (_e1092 > 0f) {
let _e1094 = twBurn;
let _e1096 = (*d);
let _e1097 = max(_e1096, 0f);
let _e1103 = given.uLevel;
let _e1107 = twP;
let _e1110 = given.uTime;
param_31 = ((_e1107 * 9f) + vec2<f32>((_e1110 * 0.12f), _e803));
let _e1114 = noise_f((&param_31));
let _e1115 = (1.4f * _e1114);
phi_5263_ = (_e1091 + ((((vec3<f32>(1f, 0.36f, 0.1f) * _e1094) * exp((_e1097 * -260f))) * (0.25f + (0.5f * _e1103))) * clamp((_e1115 + -0.14999999f), 0f, 1f)));
}
let _e1122 = phi_5263_;
let _e1124 = (*d);
let _e1125 = max(_e1124, 0f);
let _e1130 = twCurl;
phi_5264_ = (_e1122 * (1f + (((0.3f * _e993) * exp((_e1125 * -55f))) * min(_e1130, 1.2f))));
}
let _e1136 = phi_5264_;
let _e1137 = twLeft;
let _e1140 = twBack;
if (_e1140 > 0f) {
let _e1142 = twLit;
param_32 = _e1142;
let _e1143 = twShade_f((&param_32));
let _e1144 = twBack;
phi_5265_ = mix(_e1143, vec3<f32>(1f, 1f, 1f), vec3((_e1144 * 0.85f)));
} else {
let _e1148 = twLit;
param_33 = _e1148;
let _e1149 = twShade_f((&param_33));
phi_5265_ = _e1149;
}
let _e1151 = phi_5265_;
let _e1153 = twCol;
twCol = (_e1153 + ((_e1136 * (_e1137 * _e891)) * _e1151));
let _e1156 = twLeft;
twLeft = (_e1156 * (1f - _e891));
}
let _e1158 = twLit;
let _e1159 = twHard;
let _e1161 = twThick;
let _e1165 = twHard;
let _e1166 = twThick;
let _e1170 = (*e);
twLit = min(_e1158, (1f - smoothstep((-(_e1159) * (1f + (2f * _e1161))), (_e1165 * (1f + (2f * _e1166))), _e1170)));
return;
}
fn twKeep_f(p_7: ptr<function, vec2<f32>>) -> f32 {
let _e788 = (*p_7)[1u];
let _e791 = (*p_7)[0u];
return (0.043f - abs(((_e788 + 0.063f) - (0.8f * max((_e791 - 0.62f), 0f)))));
}
fn twFlap_f(F: ptr<function, vec4<f32>>, G: ptr<function, vec3<f32>>, n: ptr<function, vec2<f32>>) {
var o: vec2<f32>;
var param_34: vec2<f32>;
var Lq: vec2<f32>;
var so: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var phi_5223_: f32;
var phi_5227_: f32;
var phi_5226_: vec2<f32>;
var phi_5225_: f32;
var phi_1798_: bool;
var phi_1826_: bool;
var phi_5228_: vec3<f32>;
var phi_5230_: vec3<f32>;
var phi_5235_: vec3<f32>;
var phi_5236_: vec3<f32>;
let _e796 = (*F)[3u];
if (_e796 < 0.02f) {
return;
}
let _e798 = (*F);
let _e799 = _e798.xy;
let _e800 = twP;
let _e802 = twSun;
let _e804 = (*F)[3u];
let _e806 = ((_e800 - _e799) + ((_e802 * 0.4f) * _e804));
let _e809 = (*G)[2u];
if (_e809 > 2.5f) {
let _e812 = given.uCue;
phi_5223_ = (0.02f + (0.5f * _e812));
} else {
let _e815 = (*F)[3u];
let _e817 = (*F)[3u];
phi_5223_ = ((2f * _e815) * _e817);
}
let _e820 = phi_5223_;
if (dot(_e806, _e806) > _e820) {
return;
}
let _e823 = given.uCue;
let _e826 = ((4f * _e823) * (1f - _e823));
let _e828 = given.uTime;
let _e829 = (*G)[2u];
let _e833 = (*G)[2u];
let _e839 = (*G)[2u];
let _e843 = twG;
let _e846 = given.uLow;
let _e850 = given.uMic;
let _e852 = (((select(0.15f, 0.4f, (_e839 < 1.5f)) * (0.5f + (0.5f * sin(((_e828 * (0.23f + (0.05f * _e829))) + (_e833 * 2f)))))) + ((0.35f * _e843) * _e846)) + (0.25f * _e850));
let _e853 = (*G)[2u];
phi_5227_ = 1f;
phi_5226_ = _e799;
phi_5225_ = _e852;
if (_e853 > 2.5f) {
let _e855 = (2.3f * _e826);
let _e857 = (*n);
let _e858 = (*F)[3u];
phi_5227_ = (1f + _e855);
phi_5226_ = (_e799 + ((_e857 * _e858) * _e855));
phi_5225_ = (_e852 + (0.4f * _e826));
}
let _e865 = phi_5227_;
let _e867 = phi_5226_;
let _e869 = phi_5225_;
let _e870 = min(_e869, 1.1f);
let _e871 = twP;
let _e872 = (_e871 - _e867);
let _e874 = (*n)[1u];
let _e876 = (*n)[0u];
let _e880 = (*n);
let _e884 = (vec2<f32>(dot(_e872, vec2<f32>(_e874, -(_e876))), dot(_e872, _e880)) / vec2(_e865));
o = _e884;
let _e886 = (*G)[2u];
param_34 = ((_e884 * 34f) + vec2((_e886 * 7f)));
let _e890 = twTri_f((&param_34));
let _e893 = twFibre;
let _e895 = (((_e890 - 0.5f) * 0.02f) + (_e893 * 0.004f));
let _e898 = (1f - ((0.4f * _e870) * _e870));
let _e900 = o[1u];
let _e901 = (*F)[3u];
let _e903 = (_e900 / (_e901 * _e898));
let _e905 = (*G)[1u];
let _e907 = (*F)[2u];
let _e908 = (_e905 * _e907);
let _e909 = o[1u];
let _e911 = (*F)[3u];
let _e912 = (-(_e909) / _e911);
let _e914 = o[0u];
let _e919 = (*F)[2u];
let _e925 = o[1u];
let _e926 = (*F)[3u];
let _e928 = o[0u];
let _e930 = (*F)[2u];
let _e936 = o[1u];
let _e941 = (max(max(((abs((_e914 - ((_e908 * _e903) * _e903))) - (_e919 * (1f - (0.75f * _e903)))) * 0.85f), (_e925 - ((_e926 * _e898) * (0.92f - ((0.25f * _e928) / _e930))))), -(_e936)) + (_e895 * smoothstep(0f, 0.15f, _e903)));
let _e942 = o[0u];
let _e947 = (*F)[2u];
let _e953 = o[1u];
let _e955 = (*F)[3u];
let _e956 = o[0u];
let _e958 = (*F)[2u];
let _e964 = o[1u];
let _e968 = twH;
let _e970 = (*G)[0u];
twH = min(_e968, (vec4(((max(max(((abs((_e942 - ((_e908 * _e912) * _e912))) - (_e947 * (1f - (0.75f * _e912)))) * 0.85f), (-(_e953) - (_e955 * (0.92f - ((0.25f * _e956) / _e958))))), _e964) * _e865) + _e895)) + (step(vec4((_e970 + 0.5f)), vec4<f32>(0f, 1f, 2f, 3f)) * 9f)));
let _e978 = twSun;
let _e979 = (*n)[1u];
let _e980 = (*n)[0u];
let _e984 = twSun;
let _e985 = (*n);
let _e988 = (*F)[3u];
let _e994 = given.uSpace;
let _e997 = (((vec2<f32>(dot(_e978, vec2<f32>(_e979, -(_e980))), dot(_e984, _e985)) * _e988) * (0.3f + (0.9f * _e870))) * (0.5f + (0.6f * _e994)));
Lq = _e997;
let _e999 = Lq[1u];
let _e1000 = (*F)[3u];
so = (_e884 + (_e997 * (0.06f + max((_e903 / max((1f - (_e999 / (_e1000 * _e898))), 0.3f)), 0f))));
let _e1011 = so[1u];
let _e1012 = (*F)[3u];
let _e1014 = (_e1011 / (_e1012 * _e898));
let _e1016 = so[0u];
let _e1021 = (*F)[2u];
let _e1027 = so[1u];
let _e1028 = (*F)[3u];
let _e1033 = so[1u];
let _e1039 = twLit;
let _e1040 = twHard;
let _e1043 = twHard;
twLit = min(_e1039, smoothstep((-0.002f - _e1040), (_e1043 + 0.002f), (max(max(((abs((_e1016 - ((_e908 * _e1014) * _e1014))) - (_e1021 * (1f - (0.75f * _e1014)))) * 0.85f), (_e1027 - ((_e1028 * _e898) * 0.92f))), (-0.004f - _e1033)) + (_e895 * 0.5f))));
let _e1047 = twPx;
let _e1049 = twPx;
let _e1052 = smoothstep(-(_e1047), _e1049, (-(_e941) * _e865));
if (_e1052 <= 0f) {
return;
}
let _e1055 = (*G)[2u];
param_35 = ((_e884 * vec2<f32>(24f, 15f)) + vec2((_e1055 * 3f)));
let _e1059 = twTri_f((&param_35));
let _e1060 = twFibre;
let _e1063 = clamp(_e903, 0f, 1f);
param_36 = (_e884 * vec2<f32>(130f, 16f));
let _e1065 = noise_f((&param_36));
let _e1067 = mix(vec3<f32>(0.86f, 0.82f, 0.73f), vec3<f32>(0.74f, 0.69f, 0.6f), vec3(_e1065));
let _e1068 = (*G)[2u];
let _e1069 = (_e1068 > 1.5f);
phi_1798_ = _e1069;
if _e1069 {
let _e1070 = (*G)[2u];
phi_1798_ = (_e1070 < 2.5f);
}
let _e1073 = phi_1798_;
let _e1075 = select(vec3<f32>(0.168f, 0.516f, 0.48f), vec3<f32>(0.83f, 0.57f, 0.15f), vec3(_e1073));
let _e1078 = given.uOwn[3i];
phi_5235_ = _e1075;
if (_e1078 != 0f) {
if (_e1078 < 0f) {
phi_5230_ = (_e1067 * 0.9f);
} else {
let _e1082 = (*G)[2u];
let _e1083 = (_e1082 > 1.5f);
phi_1826_ = _e1083;
if _e1083 {
let _e1084 = (*G)[2u];
phi_1826_ = (_e1084 < 2.5f);
}
let _e1087 = phi_1826_;
if _e1087 {
let _e1090 = given.uKind[2i];
phi_5228_ = _e1090;
} else {
let _e1093 = given.uKind[3i];
phi_5228_ = _e1093;
}
let _e1095 = phi_5228_;
phi_5230_ = _e1095;
}
let _e1097 = phi_5230_;
phi_5235_ = mix(_e1075, _e1097, vec3(abs(_e1078)));
}
let _e1102 = phi_5235_;
let _e1106 = mix(_e1067, _e1102, vec3((0.8f * smoothstep(0.7f, 0.73f, (_e1059 + (_e1060 * 0.12f))))));
phi_5236_ = _e1106;
if (_e1078 > 0f) {
let _e1110 = given.uKind[1i];
let _e1113 = given.uKind[2i];
phi_5236_ = (_e1106 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (mix(_e1110, _e1113, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.65f)), vec3(_e1078)));
}
let _e1121 = phi_5236_;
let _e1122 = twBack;
let _e1136 = (*n);
let _e1137 = twSun;
let _e1142 = twFibre;
let _e1150 = twOver;
twOver = mix(_e1150, mix(((_e1121 * (1f - (0.7f * _e1122))) * (((0.8f + ((0.22f * smoothstep(0f, 0.2f, _e1063)) * (1f - (0.8f * smoothstep(0.25f, 0.75f, _e1063))))) + (0.2f * smoothstep(0.7f, 1f, _e1063))) + (0.08f * dot(_e1136, _e1137)))), vec3<f32>(0.955f, 0.93f, 0.87f), vec3((smoothstep(-0.007f, -0.003f, (_e941 + (_e1142 * 0.006f))) * smoothstep(0f, 0.1f, _e903)))), vec3(_e1052));
let _e1153 = twOverA;
twOverA = max(_e1153, _e1052);
return;
}
fn twRip_f(x: ptr<function, vec4<f32>>, y: ptr<function, vec4<f32>>, c_6: ptr<function, vec4<f32>>, at: ptr<function, vec3<f32>>, k: ptr<function, f32>, loud: ptr<function, f32>) {
var a_1: vec4<f32>;
var o_1: vec2<f32>;
let _e794 = twOpen;
let _e795 = (*k);
let _e799 = given.uVar;
let _e803 = twG;
let _e805 = (*loud);
let _e809 = (*at)[0u];
let _e810 = twSide;
let _e814 = twSlow[0u];
let _e816 = twSlow[1u];
let _e818 = (*at)[2u];
let _e820 = (((_e794 + (((select(0.055f, 0.075f, (_e795 > 4.5f)) * (1f - (0.28f * _e799))) * _e803) * _e805)) + (_e809 * _e810)) + mix(_e814, _e816, _e818));
let _e821 = (*x);
let _e823 = twP[0u];
let _e825 = (*y);
let _e827 = twP[1u];
let _e830 = (*c_6);
a_1 = (((_e821 * _e823) + (_e825 * _e827)) - _e830);
let _e833 = a_1[0u];
let _e835 = a_1[1u];
let _e838 = a_1[2u];
let _e840 = a_1[3u];
let _e843 = (max(max(_e833, _e835), max(_e838, _e840)) - _e820);
if (_e843 > 0.12f) {
return;
}
let _e845 = (*x);
let _e847 = twStep[0u];
let _e849 = (*y);
let _e851 = twStep[1u];
let _e854 = a_1;
a_1 = (_e854 + ((_e845 * _e847) + (_e849 * _e851)));
let _e856 = a_1[0u];
let _e857 = a_1[1u];
let _e859 = a_1[2u];
let _e860 = a_1[3u];
let _e863 = (max(max(_e856, _e857), max(_e859, _e860)) - _e820);
let _e864 = twP;
let _e865 = (*at);
o_1 = (_e864 - _e865.xy);
let _e868 = (*at)[2u];
let _e874 = o_1[1u];
let _e876 = (*at)[2u];
let _e882 = o_1[0u];
let _e884 = ((((fract((_e868 * 7f)) - 0.5f) * 0.22f) * _e874) + (((fract((_e876 * 13f)) - 0.5f) * 0.36f) * _e882));
let _e885 = (*at)[2u];
let _e894 = (*k);
let _e898 = (max(((vec4<f32>(0f, 1f, 2f, 3f) * (0.003f + (0.018f * fract((_e885 * 3.7f))))) + (vec4<f32>(0f, 1f, -0.7f, 1.4f) * _e884)), vec4<f32>(0f, 0f, 0f, 0f)) + (step(vec4(_e894), vec4<f32>(0.5f, 1.5f, 2.5f, 3.5f)) * 9f));
let _e899 = twD;
twD = min(_e899, (vec4(_e843) + _e898));
let _e903 = twE;
twE = min(_e903, (vec4(_e863) + _e898));
let _e907 = (*k);
if (_e907 > 4.5f) {
let _e909 = (*at)[2u];
let _e913 = max(((0.06f - (0.12f * _e909)) - _e884), 0.01f);
let _e914 = twD4_;
twD4_ = min(_e914, (_e843 + _e913));
let _e917 = twE4_;
twE4_ = min(_e917, (_e863 + _e913));
}
return;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e787 = (*x_1);
let _e789 = (clamp(_e787, 0f, 1f) * 15f);
let _e791 = i32(floor(_e789));
let _e794 = given.uBands[_e791];
let _e799 = given.uBands[min((_e791 + 1i), 15i)];
return mix(_e794, _e799, fract(_e789));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_326_: bool;
var phi_333_: bool;
var phi_340_: bool;
let _e788 = (*uv)[0u];
let _e789 = (_e788 < 0f);
phi_326_ = _e789;
if !(_e789) {
let _e791 = (*uv)[0u];
phi_326_ = (_e791 > 1f);
}
let _e794 = phi_326_;
phi_333_ = _e794;
if !(_e794) {
let _e797 = (*uv)[1u];
phi_333_ = (_e797 < 0f);
}
let _e800 = phi_333_;
phi_340_ = _e800;
if !(_e800) {
let _e803 = (*uv)[1u];
phi_340_ = (_e803 > 1f);
}
let _e806 = phi_340_;
if _e806 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e807 = (*uv);
let _e808 = textureSample(uMapT, uMapS, _e807);
return _e808;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var wf: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec4<f32>;
var param_50: vec4<f32>;
var param_51: vec4<f32>;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: vec4<f32>;
var param_56: vec4<f32>;
var param_57: vec4<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: vec4<f32>;
var param_62: vec4<f32>;
var param_63: vec4<f32>;
var param_64: vec3<f32>;
var param_65: f32;
var param_66: f32;
var param_67: vec4<f32>;
var param_68: vec4<f32>;
var param_69: vec4<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: f32;
var param_73: vec4<f32>;
var param_74: vec4<f32>;
var param_75: vec4<f32>;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: f32;
var param_79: vec4<f32>;
var param_80: vec4<f32>;
var param_81: vec4<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: vec4<f32>;
var param_86: vec4<f32>;
var param_87: vec4<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: f32;
var param_91: vec4<f32>;
var param_92: vec4<f32>;
var param_93: vec4<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: f32;
var param_97: vec4<f32>;
var param_98: vec4<f32>;
var param_99: vec4<f32>;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: f32;
var param_103: vec4<f32>;
var param_104: vec4<f32>;
var param_105: vec4<f32>;
var param_106: vec3<f32>;
var param_107: f32;
var param_108: f32;
var d_1: vec4<f32>;
var e_1: vec4<f32>;
var q_2: vec2<f32>;
var o_2: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: vec4<f32>;
var param_114: vec3<f32>;
var param_115: vec2<f32>;
var param_116: vec4<f32>;
var param_117: vec3<f32>;
var param_118: vec2<f32>;
var param_119: vec4<f32>;
var param_120: vec3<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: i32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: i32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: i32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: i32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: i32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: i32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: f32;
var o_3: vec2<f32>;
var os: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: vec2<f32>;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var phi_5266_: f32;
var phi_5267_: vec2<f32>;
var phi_5270_: f32;
var phi_5269_: f32;
var phi_5268_: i32;
var phi_5277_: f32;
var phi_5278_: f32;
var phi_5279_: f32;
var phi_5280_: f32;
var phi_5287_: f32;
var phi_5286_: f32;
var phi_5295_: f32;
var phi_5289_: f32;
var local_3: f32;
var local_4: f32;
var phi_3761_: bool;
var phi_5271_: vec3<f32>;
var phi_5273_: vec3<f32>;
var phi_5272_: vec3<f32>;
var phi_5274_: vec3<f32>;
var phi_5275_: vec3<f32>;
var phi_5276_: vec3<f32>;
var local_5: f32;
var local_6: f32;
let _e939 = given.uRes[1u];
twPx = (1f / _e939);
let _e942 = given.uEnergy;
twG = (0.5f + (1.1f * _e942));
let _e946 = given.uTime;
twSun = normalize(vec2<f32>((-0.55f + (0.07f * sin((_e946 * 0.013f)))), 0.9f));
let _e955 = given.uOwn[5i];
twThick = max(_e955, 0f);
twBack = max(-(_e955), 0f);
let _e961 = given.uOwn[2i];
twBurn = max(_e961, 0f);
twClean = max(-(_e961), 0f);
let _e967 = given.uOwn[1i];
if (_e967 < 0f) {
let _e970 = twSun[0u];
let _e972 = twSun[1u];
twSun = normalize(vec2<f32>(_e970, mix(_e972, -0.75f, -(_e967))));
}
let _e978 = given.uSpace;
twReach = (0.009f + (0.012f * _e978));
let _e982 = given.uTone;
twHard = mix(0.006f, 0.0015f, _e982);
let _e984 = twG;
let _e987 = (*p_8)[0u];
let _e991 = (*p_8)[1u];
param_37 = clamp(vec2<f32>(((_e987 * 0.5f) + 0.5f), (0.5f - (_e991 * 0.9f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e996 = piece_f((&param_37));
twOpen = (((0.02f * _e984) * _e996.w) - 0.01f);
let _e1001 = given.uHits;
let _e1003 = (1f - _e1001);
twTear = ((4f * _e1001) * _e1003);
let _e1006 = given.uLoop;
twSide = (0.026f * sin((6.2831855f * _e1006)));
let _e1011 = given.uTravel;
twSlow = (sin((vec2<f32>(0f, 2.6f) + (vec2<f32>(0.021f, 0.017f) * _e1011))) * 0.011f);
let _e1016 = (*p_8);
param_38 = (_e1016 * vec2<f32>(34f, 2.6f));
let _e1018 = noise_f((&param_38));
let _e1019 = (*p_8);
param_39 = ((_e1019 * vec2<f32>(7f, 4f)) + vec2<f32>(4f, 4f));
let _e1022 = noise_f((&param_39));
let _e1023 = (*p_8);
param_40 = (mat2x2<f32>(vec2<f32>(105f, 81f), vec2<f32>(-57f, 149f)) * _e1023);
let _e1025 = noise_f((&param_40));
twWeather = vec3<f32>(_e1018, _e1022, _e1025);
let _e1027 = (*p_8);
param_41 = ((_e1027 * 3.1f) + vec2<f32>(30f, 30f));
let _e1030 = noise_f((&param_41));
let _e1031 = (*p_8);
let _e1035 = ((mat2x2<f32>(vec2<f32>(8f, 1.1f), vec2<f32>(-1.6f, 2.6f)) * _e1031) + vec2((1.1f * _e1030)));
param_42 = _e1035;
let _e1036 = noise_f((&param_42));
let _e1037 = twSun;
param_43 = (_e1035 + ((mat2x2<f32>(vec2<f32>(8f, 1.1f), vec2<f32>(-1.6f, 2.6f)) * _e1037) * 0.007f));
let _e1041 = noise_f((&param_43));
let _e1046 = (vec2<f32>(1f, 1f) - abs(((vec2<f32>(_e1036, _e1041) * 2f) - vec2<f32>(1f, 1f))));
let _e1047 = (_e1046 * _e1046);
let _e1048 = (_e1047 * _e1047);
wf = (_e1048 * _e1048);
let _e1051 = wf[0u];
let _e1053 = wf[1u];
let _e1057 = twG;
let _e1059 = (*p_8)[0u];
param_44 = clamp(((_e1059 * 0.55f) + 0.5f), 0f, 1f);
let _e1063 = band_f((&param_44));
let _e1067 = (*p_8);
param_45 = ((_e1067 * vec2<f32>(5f, 4f)) + vec2<f32>(3.7f, 3.7f));
let _e1070 = twTri_f((&param_45));
twCurl = _e1070;
let _e1071 = twCurl;
let _e1073 = twCurl;
let _e1075 = twG;
let _e1078 = given.uLow;
twCurl = (0.25f + (((1.7f * _e1071) * _e1073) * (1f + ((0.6f * _e1075) * _e1078))));
let _e1083 = twThick;
if (_e1083 > 0f) {
let _e1085 = twCurl;
let _e1086 = twCurl;
let _e1089 = twThick;
twCurl = mix(_e1085, (0.9f + (0.35f * _e1086)), _e1089);
let _e1091 = twThick;
let _e1094 = twReach;
twReach = (_e1094 * (1f + (5f * _e1091)));
}
let _e1096 = (*p_8);
twP = _e1096;
let _e1097 = twSun;
let _e1098 = twReach;
let _e1100 = twCurl;
twStep = ((_e1097 * _e1098) * _e1100);
let _e1104 = given.uOwn[0i];
if (_e1104 > 0f) {
phi_5266_ = (1f + (1.3f * _e1104));
} else {
phi_5266_ = exp2((1.1f * _e1104));
}
let _e1111 = phi_5266_;
let _e1112 = (_e1104 != 0f);
if _e1112 {
let _e1113 = (*p_8);
let _e1117 = (*p_8);
param_46 = ((_e1117 * 1.4f) + vec2<f32>(4f, 4f));
let _e1120 = noise_f((&param_46));
let _e1121 = (*p_8);
param_47 = ((_e1121 * 1.4f) + vec2<f32>(31f, 31f));
let _e1124 = noise_f((&param_47));
if (_e1104 < 0f) {
phi_5267_ = (vec2<f32>(0.2f, 0f) * _e1104);
} else {
phi_5267_ = vec2<f32>(0f, 0f);
}
let _e1132 = phi_5267_;
twP = (((_e1113 * _e1111) + ((vec2<f32>(_e1120, _e1124) - vec2<f32>(0.5f, 0.5f)) * (max(_e1104, 0f) * 0.7f))) + _e1132);
let _e1135 = twP[0u];
let _e1136 = (_e1135 - 1f);
let _e1145 = twP[1u];
let _e1146 = (_e1145 - 0.56f);
twP = vec2<f32>((abs(((_e1136 - (floor((_e1136 / 4f)) * 4f)) - 2f)) - 1f), (abs(((_e1146 - (floor((_e1146 / 2.24f)) * 2.24f)) - 1.12f)) - 0.56f));
let _e1155 = twStep;
twStep = (_e1155 * _e1111);
}
let _e1157 = (*p_8);
param_48 = (_e1157 * vec2<f32>(140f, 150f));
let _e1159 = noise_f((&param_48));
twFibre = (_e1159 - 0.5f);
let _e1162 = given.uVar;
let _e1163 = vec4(_e1162);
let _e1167 = vec3(_e1162);
param_49 = mix(vec4<f32>(0.975f, 0.756f, -0.973f, -0.933f), vec4<f32>(0.949f, 0.812f, -0.946f, -0.969f), _e1163);
param_50 = mix(vec4<f32>(0.221f, -0.655f, -0.23f, 0.359f), vec4<f32>(0.314f, -0.584f, -0.323f, 0.248f), _e1163);
param_51 = mix(vec4<f32>(-0.376f, 0.01f, 0.696f, 0.668f), vec4<f32>(-0.121f, 0.01f, 0.35f, 0.442f), _e1163);
param_52 = mix(vec3<f32>(-0.52f, -0.06f, 0.11f), vec3<f32>(-0.27f, 0.1f, 0.11f), _e1167);
param_53 = 5f;
let _e1170 = given.uDrone;
param_54 = _e1170;
twRip_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
param_55 = mix(vec4<f32>(0.968f, 0.957f, -0.986f, -0.905f), vec4<f32>(0.948f, 0.989f, -0.997f, -0.923f), _e1163);
param_56 = mix(vec4<f32>(0.251f, -0.292f, -0.164f, 0.424f), vec4<f32>(0.319f, -0.146f, -0.079f, 0.385f), _e1163);
param_57 = mix(vec4<f32>(0.043f, -0.128f, 0.198f, 0.448f), vec4<f32>(-0.133f, -0.189f, 0.308f, 0.325f), _e1163);
param_58 = mix(vec3<f32>(-0.17f, 0.3f, 0.53f), vec3<f32>(-0.25f, -0.12f, 0.93f), _e1167);
param_59 = 3f;
let _e1175 = twTear;
param_60 = _e1175;
twRip_f((&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60));
param_61 = mix(vec4<f32>(0.996f, 0.756f, -0.997f, -0.851f), vec4<f32>(0.858f, 1f, -0.896f, -0.981f), _e1163);
param_62 = mix(vec4<f32>(0.092f, -0.655f, -0.074f, 0.525f), vec4<f32>(0.513f, -0.021f, -0.444f, 0.196f), _e1163);
param_63 = mix(vec4<f32>(0.6f, 0.487f, -0.193f, -0.078f), vec4<f32>(-0.118f, -0.059f, 0.275f, 0.292f), _e1163);
param_64 = mix(vec3<f32>(0.4f, 0.12f, 0.29f), vec3<f32>(-0.17f, -0.14f, 0.53f), _e1167);
param_65 = 4f;
let _e1181 = given.uPad;
param_66 = _e1181;
twRip_f((&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
param_67 = mix(vec4<f32>(0.827f, 0.954f, -0.922f, -0.832f), vec4<f32>(0.954f, 0.601f, -0.994f, -0.772f), _e1163);
param_68 = mix(vec4<f32>(0.562f, -0.3f, -0.386f, 0.555f), vec4<f32>(-0.301f, -0.799f, 0.106f, 0.635f), _e1163);
param_69 = mix(vec4<f32>(-0.125f, 0.142f, 0.376f, 0.081f), vec4<f32>(0.468f, 0.492f, -0.254f, -0.386f), _e1163);
param_70 = mix(vec3<f32>(-0.1f, -0.4f, 0.71f), vec3<f32>(0.35f, -0.24f, 0.21f), _e1167);
param_71 = 1f;
let _e1187 = given.uTexture;
param_72 = _e1187;
twRip_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
param_73 = mix(vec4<f32>(0.918f, 1f, -0.934f, -0.974f), vec4<f32>(0.994f, 0.934f, -0.995f, -0.969f), _e1163);
param_74 = mix(vec4<f32>(0.397f, -0.018f, -0.357f, 0.224f), vec4<f32>(0.108f, -0.357f, -0.099f, 0.247f), _e1163);
param_75 = mix(vec4<f32>(0.663f, 0.865f, -0.546f, -0.561f), vec4<f32>(-0.282f, -0.326f, 0.395f, 0.465f), _e1163);
param_76 = mix(vec3<f32>(0.73f, -0.24f, 0.37f), vec3<f32>(-0.36f, 0.22f, 0.29f), _e1167);
param_77 = 2f;
let _e1193 = given.uPhrase;
param_78 = _e1193;
twRip_f((&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78));
param_79 = mix(vec4<f32>(0.998f, 0.975f, -1f, -0.97f), vec4<f32>(1f, 0.914f, -1f, -0.834f), _e1163);
param_80 = mix(vec4<f32>(0.065f, -0.224f, 0.011f, 0.244f), vec4<f32>(0.022f, -0.405f, 0.03f, 0.552f), _e1163);
param_81 = mix(vec4<f32>(0.209f, 0.21f, -0.08f, -0.136f), vec4<f32>(0.701f, 0.55f, -0.601f, -0.289f), _e1163);
param_82 = mix(vec3<f32>(0.14f, -0.2f, 0.83f), vec3<f32>(0.64f, 0.26f, 0.37f), _e1167);
param_83 = 2f;
param_84 = _e1193;
twRip_f((&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
param_85 = mix(vec4<f32>(0.959f, 0.983f, -0.938f, -0.974f), vec4<f32>(0.996f, 0.949f, -0.993f, -0.961f), _e1163);
param_86 = mix(vec4<f32>(0.282f, -0.182f, -0.346f, 0.229f), vec4<f32>(0.094f, -0.316f, -0.12f, 0.278f), _e1163);
param_87 = mix(vec4<f32>(-0.609f, -0.748f, 0.797f, 0.988f), vec4<f32>(0.575f, 0.445f, -0.456f, -0.385f), _e1163);
param_88 = mix(vec3<f32>(-0.83f, 0.28f, 0.47f), vec3<f32>(0.5f, 0.22f, 0.61f), _e1167);
param_89 = 1f;
param_90 = _e1187;
twRip_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
param_91 = mix(vec4<f32>(0.781f, 1f, -0.939f, -0.906f), vec4<f32>(0.986f, 0.882f, -1f, -0.787f), _e1163);
param_92 = mix(vec4<f32>(0.625f, -0.015f, -0.345f, 0.423f), vec4<f32>(0.165f, -0.472f, 0.018f, 0.617f), _e1163);
param_93 = mix(vec4<f32>(0.508f, 0.153f, -0.172f, 0.283f), vec4<f32>(0.694f, 0.395f, -0.478f, -0.15f), _e1163);
param_94 = mix(vec3<f32>(0.1f, 0.42f, 0.93f), vec3<f32>(0.55f, 0.3f, 0.71f), _e1167);
param_95 = 5f;
param_96 = _e1170;
twRip_f((&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
param_97 = mix(vec4<f32>(0.974f, 0.897f, -0.934f, -0.992f), vec4<f32>(0.945f, 0.677f, -0.97f, -0.658f), _e1163);
param_98 = mix(vec4<f32>(0.226f, -0.442f, -0.356f, 0.13f), vec4<f32>(-0.326f, -0.736f, 0.243f, 0.753f), _e1163);
param_99 = mix(vec4<f32>(1.152f, 1.079f, -0.846f, -0.935f), vec4<f32>(0.691f, 0.679f, -0.542f, -0.581f), _e1163);
param_100 = mix(vec3<f32>(1.04f, 0.16f, 0.21f), vec3<f32>(0.54f, -0.36f, 0.47f), _e1167);
param_101 = 5f;
param_102 = _e1170;
twRip_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
param_103 = mix(vec4<f32>(0.997f, 0.926f, -0.994f, -0.942f), vec4<f32>(0.993f, 0.698f, -0.944f, -0.675f), _e1163);
param_104 = mix(vec4<f32>(0.083f, -0.378f, -0.113f, 0.336f), vec4<f32>(-0.118f, -0.716f, 0.33f, 0.738f), _e1163);
param_105 = mix(vec4<f32>(-0.969f, -0.839f, 1.242f, 1.023f), vec4<f32>(0.609f, 0.558f, -0.423f, -0.466f), _e1163);
param_106 = mix(vec3<f32>(-1.08f, -0.2f, 0.61f), vec3<f32>(0.44f, -0.3f, 0.83f), _e1167);
param_107 = 4f;
param_108 = _e1181;
twRip_f((&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108));
if _e1112 {
let _e1214 = (*p_8);
twP = _e1214;
let _e1215 = twStep;
twStep = (_e1215 / vec2(_e1111));
let _e1218 = twD;
let _e1219 = vec4(_e1111);
twD = (_e1218 / _e1219);
let _e1221 = twE;
twE = (_e1221 / _e1219);
let _e1223 = twD4_;
twD4_ = (_e1223 / _e1111);
let _e1225 = twE4_;
twE4_ = (_e1225 / _e1111);
if (_e1111 > 1f) {
let _e1229 = (0.072000004f / _e1111);
let _e1230 = (0.1176f / _e1111);
let _e1231 = twD;
let _e1235 = (smoothstep(vec4(_e1229), vec4(_e1230), _e1231) * 0.2f);
let _e1236 = twD;
twD = (_e1236 + _e1235);
let _e1238 = twE;
twE = (_e1238 + _e1235);
let _e1240 = twD4_;
let _e1242 = (0.2f * smoothstep(_e1229, _e1230, _e1240));
let _e1243 = twD4_;
twD4_ = (_e1243 + _e1242);
let _e1245 = twE4_;
twE4_ = (_e1245 + _e1242);
}
}
if (_e967 != 0f) {
d_1 = vec4<f32>(0f, 0f, 0f, 0f);
e_1 = vec4<f32>(0f, 0f, 0f, 0f);
phi_5270_ = 0f;
phi_5269_ = 0f;
phi_5268_ = 0i;
loop {
let _e1249 = phi_5270_;
let _e1251 = phi_5269_;
let _e1253 = phi_5268_;
local_3 = _e1251;
local_4 = _e1249;
if (_e1253 < 5i) {
let _e1255 = f32(_e1253);
if (_e1253 == 0i) {
phi_5280_ = _e1187;
} else {
if (_e1253 == 1i) {
phi_5279_ = _e1193;
} else {
if (_e1253 == 2i) {
let _e1259 = twTear;
phi_5278_ = _e1259;
} else {
if (_e1253 == 3i) {
phi_5277_ = _e1181;
} else {
phi_5277_ = _e1170;
}
let _e1262 = phi_5277_;
phi_5278_ = _e1262;
}
let _e1264 = phi_5278_;
phi_5279_ = _e1264;
}
let _e1266 = phi_5279_;
phi_5280_ = _e1266;
}
let _e1268 = phi_5280_;
let _e1269 = twG;
let _e1272 = twOpen;
let _e1276 = twSlow[0u];
let _e1278 = twSlow[1u];
let _e1279 = (0.2f * _e1255);
let _e1282 = ((((0.032f * _e1269) * _e1268) + (_e1272 * 0.5f)) + (0.2f * mix(_e1276, _e1278, _e1279)));
let _e1283 = twP;
q_2 = _e1283;
let _e1284 = twP;
let _e1285 = twStep;
let _e1286 = (_e1284 + _e1285);
o_2 = _e1286;
if (_e967 > 0f) {
let _e1296 = vec2<f32>((0.06f + (0.02f * sin((_e1255 * 2.4f)))), (-0.01f + (0.02f * cos((_e1255 * 1.7f)))));
let _e1300 = (((0.47f - (0.094f * _e1255)) + _e1282) / _e1111);
let _e1305 = (0.1f / _e1111);
let _e1309 = vec2((_e1255 * 5f));
param_109 = (((_e1283 * 3.4f) * _e1111) + _e1309);
let _e1311 = noise_f((&param_109));
param_110 = (((_e1286 * 3.4f) * _e1111) + _e1309);
let _e1322 = noise_f((&param_110));
phi_5287_ = ((length(((_e1286 - _e1296) * vec2<f32>(0.86f, 1f))) - _e1300) - (_e1305 * (_e1322 - 0.5f)));
phi_5286_ = ((length(((_e1283 - _e1296) * vec2<f32>(0.86f, 1f))) - _e1300) - (_e1305 * (_e1311 - 0.5f)));
} else {
let _e1331 = (((-0.37f + (0.185f * _e1255)) - ((0.011f * _e1255) * _e1255)) - _e1282);
let _e1333 = ((1.5f + _e1279) * _e1111);
let _e1335 = (0.17f - (0.008f * _e1255));
let _e1337 = q_2[0u];
let _e1339 = (_e1255 * 4.7f);
let _e1342 = (_e1255 * 3f);
param_111 = vec2<f32>((((_e1337 * _e1333) + _e1339) + 2f), _e1342);
let _e1344 = noise_f((&param_111));
let _e1350 = q_2[1u];
let _e1353 = o_2[0u];
param_112 = vec2<f32>((((_e1353 * _e1333) + _e1339) + 2f), _e1342);
let _e1358 = noise_f((&param_112));
let _e1364 = o_2[1u];
phi_5287_ = ((_e1331 + ((_e1335 * (_e1358 - 0.5f)) * 1.6f)) - _e1364);
phi_5286_ = ((_e1331 + ((_e1335 * (_e1344 - 0.5f)) * 1.6f)) - _e1350);
}
let _e1367 = phi_5287_;
let _e1369 = phi_5286_;
if (_e1253 < 4i) {
d_1[_e1253] = _e1369;
e_1[_e1253] = _e1367;
phi_5295_ = _e1249;
phi_5289_ = _e1251;
} else {
phi_5295_ = _e1367;
phi_5289_ = _e1369;
}
let _e1374 = phi_5295_;
let _e1376 = phi_5289_;
local_5 = _e1374;
local_6 = _e1376;
continue;
} else {
break;
}
continuing {
let _e1903 = local_5;
phi_5270_ = _e1903;
let _e1906 = local_6;
phi_5269_ = _e1906;
phi_5268_ = (_e1253 + 1i);
}
}
let _e1378 = abs(_e967);
let _e1379 = twD;
let _e1380 = d_1;
let _e1381 = vec4(_e1378);
twD = mix(_e1379, _e1380, _e1381);
let _e1383 = twE;
let _e1384 = e_1;
twE = mix(_e1383, _e1384, _e1381);
let _e1386 = twD4_;
let _e1388 = local_3;
twD4_ = mix(_e1386, _e1388, _e1378);
let _e1390 = twE4_;
let _e1392 = local_4;
twE4_ = mix(_e1390, _e1392, _e1378);
}
let _e1394 = abs(_e967);
let _e1396 = (1f - (0.95f * _e1394));
let _e1398 = vec4<f32>(1f, 1f, _e1396, _e1396);
let _e1402 = vec2(_e1162);
param_113 = (_e1398 * mix(vec4<f32>(-0.39f, -0.12f, 0.085f, 0.22f), vec4<f32>(-0.3f, -0.22f, 0.08f, 0.2f), _e1163));
param_114 = mix(vec3<f32>(2f, 0.5f, 1f), vec3<f32>(2f, 0.5f, 1f), _e1167);
param_115 = mix(vec2<f32>(-0.416f, -0.909f), vec2<f32>(-0.416f, -0.909f), _e1402);
twFlap_f((&param_113), (&param_114), (&param_115));
param_116 = (_e1398 * mix(vec4<f32>(0.6f, 0.22f, 0.07f, 0.17f), vec4<f32>(0.6f, 0.06f, 0.05f, 0.15f), _e1163));
param_117 = mix(vec3<f32>(2f, -0.4f, 2f), vec3<f32>(1f, -0.4f, 2f), _e1167);
param_118 = mix(vec2<f32>(0.219f, -0.976f), vec2<f32>(0.071f, -0.997f), _e1402);
twFlap_f((&param_116), (&param_117), (&param_118));
param_119 = mix(vec4<f32>(0.27f, -0.24f, 0.075f, 0.075f), vec4<f32>(0.462f, 0.2f, 0.065f, 0.065f), _e1163);
param_120 = mix(vec3<f32>(2f, 0f, 3f), vec3<f32>(2f, 0f, 3f), _e1167);
param_121 = mix(vec2<f32>(-0.589f, 0.808f), vec2<f32>(-0.955f, 0.296f), _e1402);
twFlap_f((&param_119), (&param_120), (&param_121));
let _e1411 = (_e1162 > 0.5f);
phi_3761_ = _e1411;
if _e1411 {
let _e1412 = (*p_8)[0u];
phi_3761_ = (_e1412 > 0.22f);
}
let _e1415 = phi_3761_;
if _e1415 {
let _e1416 = (*p_8);
param_122 = _e1416;
let _e1417 = twKeep_f((&param_122));
let _e1418 = (0.2f * _e1394);
let _e1419 = (_e1417 - _e1418);
let _e1420 = (*p_8);
let _e1421 = twStep;
param_123 = (_e1420 + _e1421);
let _e1423 = twKeep_f((&param_123));
let _e1424 = (_e1423 - _e1418);
let _e1425 = twD;
twD = max(_e1425, vec4(_e1419));
let _e1428 = twE;
twE = max(_e1428, vec4(_e1424));
let _e1431 = twD4_;
twD4_ = max(_e1431, _e1419);
let _e1433 = twE4_;
twE4_ = max(_e1433, _e1424);
}
twCol = vec3<f32>(0f, 0f, 0f);
twLeft = 1f;
twFray = vec2<f32>(0f, 0f);
let _e1436 = twD[0u];
let _e1438 = twH[0u];
if (min(_e1436, _e1438) < 0.11f) {
let _e1441 = (*p_8);
param_124 = (_e1441 * vec2<f32>(210f, 150f));
let _e1443 = noise_f((&param_124));
let _e1444 = (*p_8);
param_125 = ((_e1444 * vec2<f32>(90f, 120f)) + vec2<f32>(40f, 40f));
let _e1447 = noise_f((&param_125));
twFray = (vec2<f32>(_e1443, _e1447) - vec2<f32>(0.5f, 0.5f));
}
param_126 = 0i;
let _e1450 = twD[0u];
param_127 = _e1450;
let _e1452 = twE[0u];
param_128 = _e1452;
let _e1453 = twH[0u];
param_129 = _e1453;
twLayer_f((&param_126), (&param_127), (&param_128), (&param_129));
param_130 = 1i;
let _e1455 = twD[1u];
param_131 = _e1455;
let _e1457 = twE[1u];
param_132 = _e1457;
let _e1459 = twH[1u];
param_133 = _e1459;
twLayer_f((&param_130), (&param_131), (&param_132), (&param_133));
param_134 = 2i;
let _e1461 = twD[2u];
param_135 = _e1461;
let _e1463 = twE[2u];
param_136 = _e1463;
let _e1465 = twH[2u];
param_137 = _e1465;
twLayer_f((&param_134), (&param_135), (&param_136), (&param_137));
param_138 = 3i;
let _e1467 = twD[3u];
param_139 = _e1467;
let _e1469 = twE[3u];
param_140 = _e1469;
let _e1471 = twH[3u];
param_141 = _e1471;
twLayer_f((&param_138), (&param_139), (&param_140), (&param_141));
param_142 = 4i;
let _e1472 = twD4_;
param_143 = _e1472;
let _e1473 = twE4_;
param_144 = _e1473;
param_145 = 0.2f;
twLayer_f((&param_142), (&param_143), (&param_144), (&param_145));
param_146 = 5i;
param_147 = 0.2f;
param_148 = 0.2f;
param_149 = 0.2f;
twLayer_f((&param_146), (&param_147), (&param_148), (&param_149));
let _e1476 = given.uOwn[6i];
if (_e1476 > 0f) {
let _e1478 = (*p_8);
let _e1479 = (*p_8);
param_150 = (_e1479 * 2.3f);
let _e1481 = noise_f((&param_150));
let _e1482 = (*p_8);
param_151 = ((_e1482 * 2.3f) + vec2<f32>(20f, 20f));
let _e1485 = noise_f((&param_151));
let _e1489 = (_e1478 + ((vec2<f32>(_e1481, _e1485) - vec2<f32>(0.5f, 0.5f)) * 0.22f));
let _e1490 = twSun;
let _e1491 = (_e1490 * 0.012f);
let _e1492 = (_e1489 * 2.9f);
param_152 = 0.8f;
let _e1493 = rot_f((&param_152));
let _e1496 = (((_e1493 * _e1489) * 6.3f) + vec2<f32>(7f, 7f));
param_153 = 0.8f;
let _e1497 = rot_f((&param_153));
param_154 = (_e1492 + (_e1491 * 2.9f));
let _e1502 = noise_f((&param_154));
param_155 = _e1492;
let _e1506 = noise_f((&param_155));
param_156 = (_e1496 + ((_e1497 * _e1491) * 6.3f));
let _e1513 = noise_f((&param_156));
param_157 = _e1496;
let _e1517 = noise_f((&param_157));
param_158 = (_e1489 * 9f);
let _e1525 = twTri_f((&param_158));
param_159 = ((_e1489 + _e1491) * 9f);
let _e1528 = twTri_f((&param_159));
let _e1536 = twCol;
twCol = (_e1536 * (1f + (_e1476 * clamp((6f * (((0.75f * (abs(((2f * _e1502) - 1f)) - abs(((2f * _e1506) - 1f)))) + (0.5f * (abs(((2f * _e1513) - 1f)) - abs(((2f * _e1517) - 1f))))) + (0.35f * (_e1525 - _e1528)))), -0.5f, 0.35f))));
}
let _e1538 = twCol;
let _e1542 = twOver;
let _e1543 = twOverA;
let _e1545 = mix((_e1538 * (1f + (0.5f * (((_e1051 - _e1053) * smoothstep(0.25f, 0.7f, _e1030)) * (0.35f + ((2.2f * _e1057) * _e1063)))))), _e1542, vec3(_e1543));
phi_5271_ = _e1545;
if (_e1476 < 0f) {
let _e1547 = (*p_8);
param_160 = ((_e1547 * 2.6f) + vec2<f32>(3f, 3f));
let _e1550 = fbm_f((&param_160));
param_161 = 0.6f;
let _e1551 = rot_f((&param_161));
let _e1552 = (*p_8);
param_162 = ((_e1551 * _e1552) * 15f);
let _e1555 = noise_f((&param_162));
param_163 = 0.25f;
let _e1558 = rot_f((&param_163));
let _e1559 = (*p_8);
param_164 = ((_e1558 * _e1559) * 34f);
let _e1562 = noise_f((&param_164));
param_165 = 1f;
let _e1565 = rot_f((&param_165));
let _e1566 = (*p_8);
param_166 = ((_e1565 * _e1566) * 80f);
let _e1569 = noise_f((&param_166));
let _e1571 = (((_e1550 + (0.13f * _e1555)) + (0.09f * _e1562)) + (0.06f * _e1569));
let _e1576 = (*p_8);
param_167 = ((_e1576 * 8f) + vec2<f32>(40f, 40f));
let _e1579 = noise_f((&param_167));
let _e1581 = ((_e1571 - 0.77f) + ((_e1476 * -0.15f) + (0.02f * _e1187)));
let _e1585 = (smoothstep(0f, 0.025f, _e1581) * clamp((_e1476 * -4f), 0f, 1f));
let _e1590 = given.uKind[2i];
let _e1593 = given.uKind[3i];
param_168 = 0.4f;
let _e1597 = rot_f((&param_168));
let _e1598 = (*p_8);
param_169 = ((_e1597 * _e1598) * 100f);
let _e1601 = noise_f((&param_169));
phi_5271_ = (mix(_e1545, ((mix(_e1590, _e1593, vec3(smoothstep(0.35f, 0.65f, _e1579))) * ((0.62f + (0.3f * _e1601)) + (0.35f * (1f - smoothstep(0f, 0.07f, _e1581))))) * (0.85f + (0.25f * smoothstep(0f, 0.1f, (_e1571 - 0.8f))))), vec3((_e1585 * 0.94f))) * (1f - (((_e1476 * -0.3f) * smoothstep(-0.05f, 0f, _e1581)) * (1f - _e1585))));
}
let _e1623 = phi_5271_;
phi_5272_ = _e1623;
if (_e1001 > 0.003f) {
let _e1625 = smoothstep(0f, 0.3f, _e1001);
let _e1635 = ((select(vec2<f32>(-0.22f, 0.16f), vec2<f32>(-0.15f, 0.22f), vec2((_e1162 < 0.5f))) + (vec2<f32>(mix(0.34f, -0.36f, _e1162), 0.1f) * _e1003)) - ((vec2<f32>(0f, 0.5f) * _e1003) * _e1003));
param_170 = (0.3f + (2.4f * _e1003));
let _e1638 = rot_f((&param_170));
let _e1639 = (*p_8);
let _e1640 = (_e1639 - _e1635);
o_3 = _e1640;
phi_5273_ = _e1623;
if (dot(_e1640, _e1640) < 0.12f) {
let _e1643 = o_3;
o_3 = (_e1638 * _e1643);
let _e1645 = (*p_8);
let _e1647 = twSun;
os = (_e1638 * ((_e1645 - _e1635) + (_e1647 * (0.02f + ((0.16f * _e1003) * (1f - (0.5f * _e1003)))))));
let _e1657 = sin((_e1003 * 5f));
let _e1660 = (1f - ((0.45f * _e1657) * _e1657));
let _e1662 = o_3[0u];
o_3[0u] = (_e1662 / _e1660);
let _e1665 = os[0u];
os[0u] = (_e1665 / _e1660);
let _e1667 = o_3;
param_171 = (_e1667 * 27f);
let _e1669 = twTri_f((&param_171));
let _e1672 = o_3;
param_172 = (_e1672 * 80f);
let _e1674 = twTri_f((&param_172));
let _e1678 = twFibre;
let _e1680 = ((((_e1669 - 0.5f) * 0.034f) + ((_e1674 - 0.5f) * 0.008f)) + (_e1678 * 0.003f));
let _e1681 = o_3[0u];
let _e1686 = o_3[1u];
let _e1691 = ((((abs((_e1681 + 0.02f)) * 0.85f) + (abs(_e1686) * 0.52f)) - 0.062f) + _e1680);
let _e1692 = os[0u];
let _e1697 = os[1u];
param_173 = 0f;
let _e1703 = twShade_f((&param_173));
let _e1704 = twHard;
let _e1707 = twHard;
let _e1717 = given.uKind[4i];
let _e1719 = twPx;
let _e1721 = twPx;
let _e1722 = o_3[0u];
let _e1723 = o_3[1u];
let _e1730 = o_3[0u];
let _e1737 = twFray[1u];
let _e1745 = twPx;
let _e1747 = twPx;
phi_5273_ = mix((_e1623 * mix(vec3<f32>(1f, 1f, 1f), _e1703, vec3((_e1625 * smoothstep((-0.002f - _e1704), (_e1707 + 0.002f), -(((((abs((_e1692 + 0.02f)) * 0.85f) + (abs(_e1697) * 0.52f)) - 0.062f) + _e1680))))))), mix((mix(mix(vec3<f32>(0.52f, 0.09f, 0.075f), _e1717, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3<f32>(0.9f, 0.85f, 0.73f), vec3(smoothstep(-(_e1719), _e1721, ((_e1722 + (_e1723 * 0.4f)) - 0.02f)))) * ((0.92f + (1.2f * _e1730)) + (0.08f * _e1657))), vec3<f32>(0.955f, 0.93f, 0.87f), vec3(smoothstep(-0.009f, -0.005f, ((_e1691 + (_e1737 * 0.008f)) + (_e1680 * 0.25f))))), vec3((_e1625 * smoothstep(-(_e1745), _e1747, -(_e1691)))));
}
let _e1754 = phi_5273_;
phi_5272_ = _e1754;
}
let _e1756 = phi_5272_;
let _e1758 = given.uCue;
phi_5274_ = _e1756;
if ((_e1001 + _e1758) > 0.002f) {
let _e1761 = (*p_8);
let _e1763 = vec2((_e1162 < 0.5f));
let _e1765 = (_e1761 - select(vec2<f32>(-0.22f, 0.16f), vec2<f32>(-0.15f, 0.22f), _e1763));
let _e1766 = (*p_8);
let _e1768 = (_e1766 - select(vec2<f32>(0.36f, 0.23f), vec2<f32>(0.22f, -0.18f), _e1763));
let _e1772 = dot(_e1765, _e1765);
let _e1778 = dot(_e1768, _e1768);
phi_5274_ = (_e1756 + ((_e1756 * max((vec3<f32>(1f, 1f, 1f) - _e1756), vec3<f32>(0f, 0f, 0f))) * ((_e1001 * exp((_e1772 * -40f))) + ((1.1f * _e1758) * exp((_e1778 * -14f))))));
}
let _e1787 = phi_5274_;
let _e1790 = given.uOwn[7i];
phi_5275_ = _e1787;
if (_e1790 > 0f) {
let _e1792 = (*p_8);
let _e1795 = (*p_8)[1u];
let _e1800 = (*p_8)[0u];
let _e1806 = ((_e1792 * vec2<f32>(1f, 1.15f)) + (vec2<f32>(sin(((_e946 * 0.19f) + (_e1795 * 3f))), sin(((_e946 * 0.15f) + (_e1800 * 2f)))) * 0.02f));
param_174 = 0.6f;
let _e1814 = rot_f((&param_174));
param_175 = ((_e1814 * (_e1806 + (vec2<f32>(sin((_e946 * 0.27f)), cos((_e946 * 0.23f))) * 0.015f))) * vec2<f32>(6f, 14f));
let _e1817 = noise_f((&param_175));
param_176 = -0.5f;
let _e1819 = rot_f((&param_176));
param_177 = (((_e1819 * _e1806) * vec2<f32>(16f, 7f)) + vec2<f32>(9f, 9f));
let _e1823 = noise_f((&param_177));
param_178 = ((_e1806 * 1.8f) + vec2<f32>(5f, 5f));
let _e1828 = noise_f((&param_178));
phi_5275_ = (_e1787 * mix(vec3<f32>(1.06f, 1.03f, 0.97f), vec3<f32>(0.36f, 0.41f, 0.49f), vec3((_e1790 * smoothstep(0.44f, 0.56f, (((0.55f * _e1817) + (0.45f * _e1823)) + (0.5f * (_e1828 - 0.5f))))))));
}
let _e1838 = phi_5275_;
phi_5276_ = _e1838;
if (_e1790 < 0f) {
let _e1840 = (*p_8);
let _e1841 = (_e1840 - vec2<f32>(-0.3f, 0.3f));
let _e1842 = dot(_e1841, _e1841);
let _e1847 = given.uLevel;
phi_5276_ = (_e1838 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.1f, 0.12f, 0.2f) + ((vec3<f32>(1.15f, 0.86f, 0.52f) * (0.95f + (0.15f * _e1847))) * exp((_e1842 * -3f)))), vec3(-(_e1790))));
}
let _e1858 = phi_5276_;
let _e1859 = (*p_8)[1u];
let _e1861 = (*p_8)[0u];
let _e1870 = twBack;
let _e1881 = given.uLevel;
let _e1884 = (*p_8)[1u];
let _e1885 = (*p_8)[0u];
let _e1892 = (*p_8);
param_179 = floor((_e1892 * 900f));
let _e1895 = hash21_f((&param_179));
return (((_e1858 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.56f, 0.6f, 0.71f), vec3(((smoothstep(-0.012f, 0.012f, (((_e1859 - 0.47f) - (0.3f * _e1861)) - (0.02f * sin((_e946 * 0.017f))))) * 0.9f) * (1f - max(_e1870, max(abs(_e1790), _e1394))))))) * (mix(vec3<f32>(1.06f, 1.02f, 0.95f), vec3<f32>(1.04f, 1.02f, 0.985f), _e1167) * ((0.93f + (0.07f * _e1881)) + (0.05f * (_e1884 - (_e1885 * 0.5f)))))) * (0.98f + (0.04f * _e1895)));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_180: f32;
var phi_5301_: f32;
let _e790 = given.uStand[0u];
param_180 = _e790;
let _e791 = rot_f((&param_180));
let _e792 = (*p_9);
(*p_9) = (_e791 * _e792);
let _e796 = given.uBend[0u];
if (_e796 > 1.5f) {
let _e798 = (6.2831855f / _e796);
let _e799 = (*p_9);
let _e800 = length(_e799);
if (_e800 > 0.00001f) {
let _e803 = (*p_9)[1u];
let _e805 = (*p_9)[0u];
phi_5301_ = atan2(_e803, _e805);
} else {
phi_5301_ = 0f;
}
let _e808 = phi_5301_;
let _e815 = abs(((_e808 - (floor((_e808 / _e798)) * _e798)) - (3.1415927f / _e796)));
(*p_9) = (vec2<f32>(cos(_e815), sin(_e815)) * _e800);
}
let _e822 = given.uBend[1u];
let _e824 = (*p_9);
let _e825 = (*p_9);
let _e830 = (*p_9);
(*p_9) = (_e830 * max(0.2f, (1f + ((0.55f * _e822) * dot(_e824, _e825)))));
let _e834 = given.uBend[2u];
let _e837 = (*p_9)[1u];
let _e840 = given.uTime;
let _e844 = (*p_9)[1u];
let _e852 = (*p_9)[0u];
let _e857 = (*p_9)[0u];
let _e866 = (*p_9);
(*p_9) = (_e866 + (vec2<f32>((sin(((_e837 * 9f) + (_e840 * 0.53f))) + (0.6f * sin(((_e844 * 21f) - (_e840 * 0.71f))))), (sin(((_e852 * 8f) - (_e840 * 0.47f))) + (0.6f * sin(((_e857 * 19f) + (_e840 * 0.67f)))))) * (0.02f * _e834)));
let _e868 = (*p_9);
let _e871 = given.uStand[3u];
let _e875 = given.uStand;
return ((_e868 / vec2(_e871)) + _e875.yz);
}
fn main_1() {
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec3<f32>;
var param_184: vec2<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: vec3<f32>;
var param_188: vec2<f32>;
var phi_5165_: vec2<f32>;
var phi_5166_: vec3<f32>;
twD = vec4<f32>(0.2f, 0.2f, 0.2f, 0.2f);
twE = vec4<f32>(0.2f, 0.2f, 0.2f, 0.2f);
twH = vec4<f32>(0.2f, 0.2f, 0.2f, 0.2f);
twD4_ = 0.2f;
twE4_ = 0.2f;
twOver = vec3<f32>(0f, 0f, 0f);
twOverA = 0f;
twLit = 1f;
let _e795 = gl_FragCoord_1[0u];
let _e798 = given.uRes[1u];
let _e800 = gl_FragCoord_1[1u];
let _e802 = gl_FragCoord_1;
let _e807 = vec4<f32>(_e795, (_e798 - _e800), _e802.z, _e802.w).xy;
let _e809 = given.uRes;
let _e813 = ((_e807 - (_e809 * 0.5f)) / vec2(_e798));
let _e815 = given.uSize;
let _e818 = (_e813 / vec2((0.5f + _e815)));
let _e820 = given.uWorld;
let _e821 = (_e820 > 0.5f);
phi_5165_ = _e818;
if _e821 {
param_181 = _e818;
let _e822 = worldStand_f((&param_181));
phi_5165_ = _e822;
}
let _e824 = phi_5165_;
param_182 = _e824;
let _e825 = render_f((&param_182));
let _e826 = max(_e825, vec3<f32>(0f, 0f, 0f));
phi_5166_ = _e826;
if _e821 {
param_183 = _e826;
param_184 = _e813;
let _e827 = worldColour_f((&param_183), (&param_184));
phi_5166_ = _e827;
}
let _e829 = phi_5166_;
param_185 = _e829;
let _e831 = given.uHue;
param_186 = _e831;
let _e832 = hueShift_f((&param_185), (&param_186));
param_187 = _e832;
let _e833 = grade_f((&param_187));
let _e835 = given.uTime;
param_188 = (_e807 + vec2((fract(_e835) * 91.7f)));
let _e840 = hash21_f((&param_188));
let _e845 = clamp((_e833 + vec3(((_e840 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e845.x, _e845.y, _e845.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
