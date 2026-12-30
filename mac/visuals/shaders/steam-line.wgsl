const table_0: array<vec2<f32>, 6> = array<vec2<f32>, 6>(vec2<f32>(-0.2f, 0.13f), vec2<f32>(0.02f, 0.22f), vec2<f32>(-0.16f, 0.31f), vec2<f32>(0f, 0.43f), vec2<f32>(-0.25f, -0.03f), vec2<f32>(-0.07f, 0.07f));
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
var<private> slPx: f32;
var<private> slHz: f32;
var<private> slMp: vec2<f32>;
var<private> slLow: vec3<f32>;
var<private> slTop: vec3<f32>;
var<private> slDw: f32;
var<private> slMn: vec3<f32>;
var<private> slMr: f32;
var<private> slDk: f32;
var<private> slFr: f32;
var<private> slHw: f32;
var<private> slBend: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e580 = (*p);
(*p) = fract((_e580 * vec2<f32>(105.354f, 406.228f)));
let _e583 = (*p);
let _e584 = (*p);
let _e587 = (*p);
(*p) = (_e587 + vec2(dot(_e583, (_e584 + vec2<f32>(47.04f, 47.04f)))));
let _e591 = (*p)[0u];
let _e593 = (*p)[1u];
return fract((_e591 * _e593));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e580 = (*c);
let _e588 = (*c)[2u];
let _e592 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e580.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e592)) * _e588);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e582 = (*c_1);
let _e587 = (*c_1);
let _e593 = (*c_1)[2u];
let _e595 = (*c_1)[1u];
let _e598 = mix(vec4<f32>(_e582.z, _e582.y, -1f, 0.6666667f), vec4<f32>(_e587.y, _e587.z, 0f, -0.33333334f), vec4(step(_e593, _e595)));
q = _e598;
let _e601 = (*c_1)[0u];
let _e606 = (*c_1)[0u];
let _e611 = q[0u];
let _e612 = (*c_1)[0u];
r = mix(vec4<f32>(_e598.x, _e598.y, _e598.w, _e601), vec4<f32>(_e606, _e598.y, _e598.z, _e598.x), vec4(step(_e611, _e612)));
let _e617 = r[0u];
let _e619 = r[3u];
let _e621 = r[1u];
let _e623 = (_e617 - min(_e619, _e621));
let _e625 = r[2u];
let _e626 = r[3u];
let _e627 = r[1u];
let _e634 = r[0u];
let _e637 = r[0u];
return vec3<f32>(abs((_e625 + ((_e626 - _e627) / ((6f * _e623) + 0.000001f)))), (_e623 / (_e634 + 0.000001f)), _e637);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7102_: bool;
let _e584 = given.uCalm;
let _e585 = (_e584 <= 0f);
phi_7102_ = _e585;
if _e585 {
let _e587 = given.uPull;
phi_7102_ = (_e587 <= 0f);
}
let _e590 = phi_7102_;
if _e590 {
let _e591 = (*c_2);
return _e591;
}
let _e592 = (*c_2);
param = _e592;
let _e593 = gradeToHsv_f((&param));
h = _e593;
let _e595 = given.uArcMid;
let _e597 = given.uArcWide;
let _e599 = h[0u];
let _e607 = h[1u];
let _e610 = h[2u];
param_1 = vec3<f32>(fract((_e595 + (_e597 * sin((6.2831855f * (_e599 - 0.32f)))))), (_e607 * 0.9f), _e610);
let _e612 = gradeToRgb_f((&param_1));
let _e613 = (*c_2);
let _e615 = given.uPull;
(*c_2) = mix(_e613, _e612, vec3(_e615));
let _e618 = (*c_2);
let _e620 = (*c_2);
(*c_2) = mix(_e620, vec3(dot(_e618, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e584));
let _e624 = min(_e584, 0.5f);
let _e625 = (*c_2);
return ((_e625 * (1f - (0.2f * _e624))) + vec3((0.024f * _e624)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e581 = (*turn);
let _e582 = (_e581 * 6.2831855f);
let _e583 = cos(_e582);
let _e584 = (*c_3);
let _e586 = (*c_3);
let _e591 = (*c_3);
return (((_e584 * _e583) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e586) * sin(_e582))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e591)) * (1f - _e583)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e580 = (*c_4);
return dot(_e580, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7422_: f32;
var phi_7423_: vec3<f32>;
var phi_7424_: f32;
let _e584 = (*c_5);
let _e588 = given.uTouch[0u];
(*c_5) = (min(_e584, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e588)));
let _e592 = (*c_5);
let _e595 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e592, vec3((1f + (select(1.1f, 0.7f, (_e595 < 0f)) * _e595)))), vec3<f32>(0f, 0f, 0f));
let _e603 = (*c_5);
param_2 = _e603;
let _e604 = worldLight_f((&param_2));
let _e607 = given.uTouch[3u];
phi_7422_ = _e604;
if (_e607 > 0f) {
let _e609 = (*c_5);
(*c_5) = max((_e609 + vec3((_e607 * (1f - (2f * min(_e604, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e617 = (*c_5);
param_3 = _e617;
let _e618 = worldLight_f((&param_3));
phi_7422_ = _e618;
}
let _e620 = phi_7422_;
let _e622 = given.uToned;
if (_e622 > 0f) {
let _e624 = clamp(_e620, 0f, 1f);
if (_e624 < 0.5f) {
let _e628 = given.uTones[0i];
let _e631 = given.uTones[1i];
phi_7423_ = mix(_e628, _e631, vec3(smoothstep(0f, 0.5f, _e624)));
} else {
let _e637 = given.uTones[1i];
let _e640 = given.uTones[2i];
phi_7423_ = mix(_e637, _e640, vec3(smoothstep(0.5f, 1f, _e624)));
}
let _e645 = phi_7423_;
let _e646 = (*c_5);
(*c_5) = mix(_e646, _e645, vec3(_e622));
}
let _e649 = (*c_5);
param_4 = _e649;
let _e650 = worldLight_f((&param_4));
let _e652 = (*c_5);
let _e655 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e650), _e652, vec3((1f + (select(1.2f, 1f, (_e655 < 0f)) * _e655)))), vec3<f32>(0f, 0f, 0f));
let _e665 = given.uMist[3u];
if (_e665 > 0f) {
let _e668 = (*p_1)[1u];
let _e670 = clamp((0.5f + _e668), 0f, 1f);
let _e672 = given.uMistFrom;
if (_e672 < 0f) {
phi_7424_ = mix(1f, (1f - _e670), -(_e672));
} else {
phi_7424_ = mix(1f, _e670, _e672);
}
let _e679 = phi_7424_;
let _e680 = (*c_5);
let _e682 = given.uMist;
(*c_5) = mix(_e680, _e682.xyz, vec3(clamp((_e665 * mix(1f, (1.4f * _e679), abs(_e672))), 0f, 1f)));
}
let _e691 = (*c_5);
let _e693 = given.uEdge;
let _e694 = (*p_1);
return (_e691 * (1f - (_e693 * smoothstep(0.3f, 1.05f, length((_e694 * vec2<f32>(0.8f, 1.1f)))))));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e580 = (*x);
let _e582 = (clamp(_e580, 0f, 1f) * 15f);
let _e584 = i32(floor(_e582));
let _e587 = given.uBands[_e584];
let _e592 = given.uBands[min((_e584 + 1i), 15i)];
return mix(_e587, _e592, fract(_e582));
}
fn slLamp_f(n: ptr<function, f32>) -> f32 {
var param_5: f32;
let _e582 = given.uPhrase;
let _e586 = given.uEnergy;
let _e589 = (*n);
param_5 = ((_e589 + 0.5f) * 0.16666667f);
let _e592 = band_f((&param_5));
return ((0.4f + (0.45f * _e582)) + ((0.3f + (0.6f * _e586)) * _e592));
}
fn slGo_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var j: vec2<f32>;
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e587 = (*q_1);
let _e589 = (floor(_e587) + vec2<f32>(99f, 99f));
let _e593 = (_e589 - (floor((_e589 / vec2<f32>(198f, 198f))) * vec2<f32>(198f, 198f)));
let _e594 = (_e593 - vec2<f32>(99f, 99f));
i = _e594;
let _e595 = (_e593 + vec2<f32>(1f, 1f));
let _e600 = ((_e595 - (floor((_e595 / vec2<f32>(198f, 198f))) * vec2<f32>(198f, 198f))) - vec2<f32>(99f, 99f));
j = _e600;
let _e601 = (*q_1);
let _e602 = fract(_e601);
f = (_e602 * (_e602 * (vec2<f32>(3f, 3f) - (_e602 * 2f))));
param_6 = _e594;
let _e607 = hash21_f((&param_6));
let _e609 = j[0u];
let _e611 = i[1u];
param_7 = vec2<f32>(_e609, _e611);
let _e613 = hash21_f((&param_7));
let _e615 = f[0u];
let _e618 = i[0u];
let _e620 = j[1u];
param_8 = vec2<f32>(_e618, _e620);
let _e622 = hash21_f((&param_8));
param_9 = _e600;
let _e623 = hash21_f((&param_9));
let _e624 = f[0u];
let _e627 = f[1u];
return mix(mix(_e607, _e613, _e615), mix(_e622, _e623, _e624), _e627);
}
fn slHeap_f(q_2: ptr<function, vec2<f32>>, age: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var param_10: vec2<f32>;
var phi_7278_: f32;
var phi_7277_: f32;
var phi_7276_: f32;
var phi_7275_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
let _e583 = (*age);
phi_7278_ = (0.25f + (0.4f * _e583));
phi_7277_ = 0f;
phi_7276_ = 0f;
phi_7275_ = 0i;
loop {
let _e587 = phi_7278_;
let _e589 = phi_7277_;
let _e591 = phi_7276_;
let _e593 = phi_7275_;
local = _e591;
local_1 = _e589;
if (_e593 < 4i) {
let _e595 = (*q_2);
param_10 = _e595;
let _e596 = slGo_f((&param_10));
let _e598 = ((2f * _e596) - 1f);
let _e600 = (*soft);
let _e606 = (*age);
let _e610 = (*q_2);
(*q_2) = (((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e610) * 2.1f) + vec2<f32>(3.7f, 3.7f));
local_2 = (_e587 * (0.58f - (0.06f * _e606)));
local_3 = (_e589 + _e587);
local_4 = (_e591 + (_e587 * sqrt(((_e598 * _e598) + _e600))));
continue;
} else {
break;
}
continuing {
let _e622 = local_2;
phi_7278_ = _e622;
let _e625 = local_3;
phi_7277_ = _e625;
let _e628 = local_4;
phi_7276_ = _e628;
phi_7275_ = (_e593 + 1i);
}
}
let _e616 = local;
let _e618 = local_1;
return (_e616 / _e618);
}
fn slLit_f(q_3: ptr<function, vec2<f32>>, age_1: ptr<function, f32>, soft_1: ptr<function, f32>, l: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
let _e589 = (*q_3);
param_11 = _e589;
let _e590 = (*age_1);
param_12 = _e590;
let _e591 = (*soft_1);
param_13 = _e591;
let _e592 = slHeap_f((&param_11), (&param_12), (&param_13));
let _e593 = (*q_3);
let _e594 = (*l);
param_14 = (_e593 + (_e594 * 0.13f));
let _e597 = (*age_1);
param_15 = _e597;
let _e598 = (*soft_1);
param_16 = _e598;
let _e599 = slHeap_f((&param_14), (&param_15), (&param_16));
return vec2<f32>(_e592, (_e592 - _e599));
}
fn slBell_f(x_1: ptr<function, f32>) -> f32 {
let _e580 = (*x_1);
let _e582 = (*x_1);
return exp((-(_e580) * _e582));
}
fn slH_f(n_1: ptr<function, f32>) -> f32 {
let _e580 = (*n_1);
(*n_1) = fract((_e580 * 0.1031f));
let _e583 = (*n_1);
let _e585 = (*n_1);
(*n_1) = (_e585 * (_e583 + 33.33f));
let _e587 = (*n_1);
let _e588 = (*n_1);
let _e590 = (*n_1);
(*n_1) = (_e590 * (_e587 + _e588));
let _e592 = (*n_1);
return fract(_e592);
}
fn slN1_f(x_2: ptr<function, f32>) -> f32 {
var param_17: f32;
var param_18: f32;
let _e582 = (*x_2);
let _e583 = floor(_e582);
let _e584 = (*x_2);
let _e585 = (_e584 - _e583);
param_17 = _e583;
let _e586 = slH_f((&param_17));
param_18 = (_e583 + 1f);
let _e588 = slH_f((&param_18));
return mix(_e586, _e588, ((_e585 * _e585) * (3f - (2f * _e585))));
}
fn slIn_f(d: ptr<function, f32>) -> f32 {
let _e580 = slPx;
let _e582 = slPx;
let _e583 = (*d);
return (1f - smoothstep(-(_e580), _e582, _e583));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e585 = (*p_2);
let _e586 = floor(_e585);
let _e587 = (*p_2);
let _e588 = fract(_e587);
f_1 = ((_e588 * _e588) * (vec2<f32>(3f, 3f) - (_e588 * 2f)));
param_19 = _e586;
let _e593 = hash21_f((&param_19));
param_20 = (_e586 + vec2<f32>(1f, 0f));
let _e595 = hash21_f((&param_20));
let _e597 = f_1[0u];
param_21 = (_e586 + vec2<f32>(0f, 1f));
let _e600 = hash21_f((&param_21));
param_22 = (_e586 + vec2<f32>(1f, 1f));
let _e602 = hash21_f((&param_22));
let _e603 = f_1[0u];
let _e606 = f_1[1u];
return mix(mix(_e593, _e595, _e597), mix(_e600, _e602, _e603), _e606);
}
fn slCurve_f(s: ptr<function, f32>) -> f32 {
let _e581 = slBend[0u];
let _e583 = slBend[1u];
let _e584 = (*s);
return (_e581 + (_e583 * ((0.03f / (_e584 + 0.06f)) - 0.06f)));
}
fn slBox_f(q_4: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, r_1: ptr<function, vec2<f32>>) -> f32 {
let _e582 = (*q_4);
let _e583 = (*c_6);
let _e586 = (*r_1);
(*q_4) = (abs((_e582 - _e583)) - _e586);
let _e589 = (*q_4)[0u];
let _e591 = (*q_4)[1u];
return max(_e589, _e591);
}
fn slDn_f(a: ptr<function, f32>, b: ptr<function, f32>, x_3: ptr<function, f32>) -> f32 {
let _e582 = (*a);
let _e583 = (*b);
let _e584 = (*x_3);
return (1f - smoothstep(_e582, _e583, _e584));
}
fn slUp_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x_4: ptr<function, f32>) -> f32 {
let _e582 = (*a_1);
let _e583 = (*b_1);
let _e584 = (*x_4);
return smoothstep(_e582, _e583, _e584);
}
fn slN2_f(q_5: ptr<function, vec2<f32>>) -> f32 {
var param_23: vec2<f32>;
var param_24: vec2<f32>;
let _e582 = (*q_5);
param_23 = _e582;
let _e583 = noise_f((&param_23));
let _e585 = (*q_5);
param_24 = ((_e585 * 2.4f) + vec2<f32>(4f, 4f));
let _e588 = noise_f((&param_24));
return ((0.65f * _e583) + (0.35f * _e588));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_329_: bool;
var phi_336_: bool;
var phi_343_: bool;
let _e581 = (*uv)[0u];
let _e582 = (_e581 < 0f);
phi_329_ = _e582;
if !(_e582) {
let _e584 = (*uv)[0u];
phi_329_ = (_e584 > 1f);
}
let _e587 = phi_329_;
phi_336_ = _e587;
if !(_e587) {
let _e590 = (*uv)[1u];
phi_336_ = (_e590 < 0f);
}
let _e593 = phi_336_;
phi_343_ = _e593;
if !(_e593) {
let _e596 = (*uv)[1u];
phi_343_ = (_e596 > 1f);
}
let _e599 = phi_343_;
if _e599 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e600 = (*uv);
let _e601 = textureSample(uMapT, uMapS, _e600);
return _e601;
}
fn slCutting_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var heard: vec4<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: vec2<f32>;
var param_115: f32;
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
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var l1_: vec2<f32>;
var l2_: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var h_1: vec2<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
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
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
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
var param_246: f32;
var param_247: f32;
var param_248: vec2<f32>;
var q_6: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: vec2<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var phi_7363_: f32;
var phi_7398_: vec3<f32>;
var phi_7364_: i32;
var phi_7416_: f32;
var phi_7366_: f32;
var phi_7365_: i32;
var local_5: f32;
var local_6: f32;
var phi_7369_: f32;
var phi_7368_: f32;
var phi_7367_: f32;
var phi_7370_: f32;
var phi_7371_: f32;
var phi_7378_: vec3<f32>;
var phi_7383_: vec3<f32>;
var phi_7384_: vec3<f32>;
var phi_7397_: vec3<f32>;
var phi_7387_: f32;
var phi_7386_: i32;
var local_7: f32;
var local_8: f32;
var phi_7388_: f32;
var phi_7390_: vec3<f32>;
var phi_7392_: f32;
var phi_7406_: vec3<f32>;
var phi_7405_: vec3<f32>;
var phi_7401_: i32;
var phi_7409_: f32;
var phi_7411_: f32;
var phi_7403_: vec3<f32>;
var phi_7402_: i32;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var phi_7407_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: f32;
var local_13: f32;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
let _e819 = given.uOwn[0i];
let _e821 = max(-(_e819), 0f);
let _e825 = given.uOwn[1i];
let _e829 = (max(_e825, 0f) - max(-(_e825), 0f));
let _e832 = given.uOwn[2i];
let _e834 = (*p_3)[0u];
let _e837 = given.uOwn[4i];
slHz = (0.12f - (0.13f * _e837));
let _e840 = slFr;
let _e844 = given.uOwn[5i];
if (_e844 > 0f) {
phi_7363_ = (1f + (2.2f * _e844));
} else {
phi_7363_ = (1f + (2.8f * _e844));
}
let _e853 = phi_7363_;
slBend = vec2<f32>(((0.14f * _e840) + (0.1f * _e844)), _e853);
let _e855 = vec3(_e821);
let _e857 = vec3(max(_e819, 0f));
let _e858 = mix(mix(vec3<f32>(0.66f, 0.645f, 0.64f), vec3<f32>(0.11f, 0.135f, 0.19f), _e855), vec3<f32>(0.8f, 0.56f, 0.45f), _e857);
let _e860 = mix(mix(vec3<f32>(0.44f, 0.49f, 0.56f), vec3<f32>(0.035f, 0.05f, 0.09f), _e855), vec3<f32>(0.38f, 0.35f, 0.46f), _e857);
let _e862 = mix(mix(vec3<f32>(1f, 0.95f, 0.84f), vec3<f32>(0.5f, 0.56f, 0.66f), _e855), vec3<f32>(1f, 0.68f, 0.4f), _e857);
let _e864 = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.24f, 0.33f), _e855), vec3<f32>(1f, 0.78f, 0.68f), _e857);
let _e866 = (vec3<f32>(0.1f, 0.085f, 0.085f) * mix(1f, 0.3f, _e821));
let _e869 = given.uOwn[6i];
let _e870 = max(_e869, 0f);
let _e871 = abs(_e869);
let _e874 = given.uOwn[7i];
let _e876 = max(-(_e874), 0f);
let _e877 = max(_e874, 0f);
let _e879 = (_e877 * max(_e829, 0f));
let _e880 = (9f * _e877);
let _e881 = (2.3f + _e880);
let _e885 = (*p_3)[1u];
param_25 = vec2<f32>(((_e834 * 0.56179774f) + 0.5f), clamp((0.5f - _e885), 0f, 1f));
let _e889 = piece_f((&param_25));
heard = _e889;
let _e890 = slHz;
let _e891 = (*p_3)[1u];
let _e892 = (_e890 - _e891);
let _e893 = -(_e892);
let _e894 = slFr;
let _e896 = slHz;
let _e899 = (*p_3);
let _e901 = length((_e899 - vec2<f32>(mix(-0.1f, 0.44f, _e894), (_e896 + 0.23f))));
let _e904 = given.uTravel;
let _e907 = (*p_3)[1u];
param_26 = vec2<f32>(((_e834 * 1.6f) + (_e904 * 0.006f)), (_e907 * 6f));
let _e910 = slN2_f((&param_26));
param_27 = 0f;
param_28 = 0.5f;
param_29 = _e893;
let _e911 = slUp_f((&param_27), (&param_28), (&param_29));
param_30 = 0.35f;
param_31 = 0.8f;
param_32 = _e910;
let _e914 = slUp_f((&param_30), (&param_31), (&param_32));
let _e919 = given.uPad;
param_33 = -0.004f;
param_34 = 0.004f;
param_35 = (_e901 - 0.05f);
let _e929 = slDn_f((&param_33), (&param_34), (&param_35));
param_36 = 0.4f;
param_37 = 0.7f;
param_38 = _e910;
let _e930 = slUp_f((&param_36), (&param_37), (&param_38));
phi_7398_ = mix(mix(mix(_e858, _e860, vec3(_e911)), _e858, vec3((0.6f * _e914))), _e862, vec3(((0.6f + (0.4f * _e919)) * max(((0.2f + (0.75f * _e919)) * exp((_e901 * -4f))), (_e929 * (1f - (0.4f * _e930)))))));
phi_7364_ = 0i;
loop {
let _e939 = phi_7398_;
let _e941 = phi_7364_;
local_14 = _e939;
if (_e941 < 2i) {
let _e943 = f32(_e941);
let _e945 = (0.13f + (0.13f * _e943));
let _e949 = (((_e834 + (0.31f * _e943)) + 0.05f) / _e945);
let _e950 = floor(_e949);
param_39 = (_e950 + (17f * _e943));
let _e953 = slH_f((&param_39));
param_40 = ((_e950 + 40f) + (9f * _e943));
let _e957 = slH_f((&param_40));
let _e960 = (((_e949 - _e950) - 0.5f) * _e945);
let _e961 = abs(_e960);
let _e964 = (_e945 * (0.28f + (0.18f * _e953)));
let _e965 = slHz;
let _e970 = (_e965 + ((0.012f + (0.03f * _e943)) * (0.3f + _e957)));
let _e971 = (*p_3)[1u];
let _e980 = (*p_3)[1u];
let _e987 = (*p_3)[1u];
let _e992 = (*p_3)[1u];
param_41 = vec2<f32>((_e960 - (_e964 * 0.4f)), _e992);
param_42 = vec2<f32>(0f, (_e970 + (_e964 * 0.35f)));
param_43 = vec2<f32>(0.006f, 0.018f);
let _e997 = slBox_f((&param_41), (&param_42), (&param_43));
if (_e941 == 0i) {
phi_7416_ = 1f;
} else {
param_44 = 0.02f;
let _e1004 = slCurve_f((&param_44));
param_45 = 0.16f;
param_46 = 0.18f;
param_47 = abs(((((_e950 + 0.5f) * _e945) - 0.36f) - _e1004));
let _e1007 = slUp_f((&param_45), (&param_46), (&param_47));
phi_7416_ = _e1007;
}
let _e1009 = phi_7416_;
let _e1010 = (step(0.25f, _e953) * _e1009);
let _e1012 = (0.55f - (0.3f * _e943));
let _e1014 = (*p_3);
param_48 = (_e1014 * vec2<f32>(60f, 200f));
let _e1016 = noise_f((&param_48));
param_49 = min(max((_e961 - (_e964 * 0.88f)), (_e987 - _e970)), _e997);
let _e1022 = slIn_f((&param_49));
param_50 = max(((_e971 - _e970) - ((_e964 * (0.45f + (0.2f * _e957))) * (1f - (_e961 / _e964)))), max((_e970 - _e980), (_e961 - _e964)));
let _e1036 = slIn_f((&param_50));
let _e1042 = (*p_3)[1u];
param_51 = vec2<f32>((_e960 + (_e964 * 0.3f)), _e1042);
param_52 = vec2<f32>(0f, (_e970 - 0.013f));
param_53 = vec2<f32>(0.005f, 0.006f);
let _e1046 = slBox_f((&param_51), (&param_52), (&param_53));
param_54 = _e1046;
let _e1047 = slIn_f((&param_54));
let _e1050 = given.uKeys;
local_11 = mix(mix(mix(_e939, mix(((vec3<f32>(0.36f, 0.25f, 0.22f) * _e864) * (0.85f + (0.2f * _e1016))), _e858, vec3(_e1012)), vec3(((_e1022 * _e1010) * step(_e892, 0.03f)))), mix((mix(vec3<f32>(0.33f, 0.3f, 0.32f), vec3<f32>(0.95f, 0.95f, 0.95f), vec3(clamp((0.8f + _e829), 0f, 1f))) * _e864), _e858, vec3((_e1012 * 0.8f))), vec3((_e1036 * _e1010))), vec3<f32>(1f, 0.66f, 0.26f), vec3(((_e1047 * _e1010) * clamp(((0.15f + (0.8f * _e1050)) + _e821), 0f, 1f))));
continue;
} else {
break;
}
continuing {
let _e2114 = local_11;
phi_7398_ = _e2114;
phi_7364_ = (_e941 + 1i);
}
}
param_55 = (_e834 * 11f);
let _e1060 = slN1_f((&param_55));
let _e1062 = (1f - _e876);
let _e2135 = local_14;
phi_7397_ = _e2135;
if (_e892 > ((0.007f * _e1060) * _e1062)) {
param_56 = _e892;
let _e1065 = slCurve_f((&param_56));
let _e1068 = ((_e834 - _e1065) / (0.36f * _e892));
let _e1071 = ((0.6f * (1f - _e870)) * _e1062);
phi_7369_ = _e1068;
phi_7368_ = 0f;
phi_7367_ = _e892;
if (abs(_e1068) > _e881) {
phi_7366_ = _e892;
phi_7365_ = 0i;
loop {
let _e1075 = phi_7366_;
let _e1077 = phi_7365_;
local_5 = _e1075;
local_6 = _e1075;
local_13 = _e1075;
if (_e1077 < 2i) {
param_57 = _e1075;
let _e1079 = slCurve_f((&param_57));
local_12 = ((_e892 + ((_e1071 * abs((_e834 - _e1079))) * 2.7777777f)) / (1f + (_e1071 * _e881)));
continue;
} else {
break;
}
continuing {
let _e2119 = local_12;
phi_7366_ = _e2119;
phi_7365_ = (_e1077 + 1i);
}
}
let _e1090 = local_5;
param_58 = _e1090;
let _e1091 = slCurve_f((&param_58));
let _e1094 = local_6;
let _e1096 = ((_e834 - _e1091) / (0.36f * _e1094));
phi_7369_ = _e1096;
phi_7368_ = (max((abs(_e1096) - _e881), 0f) * _e1071);
let _e2127 = local_13;
phi_7367_ = _e2127;
}
let _e1102 = phi_7369_;
let _e1104 = phi_7368_;
let _e1106 = phi_7367_;
let _e1107 = max(_e1106, 0.012f);
let _e1108 = (1f / _e1107);
let _e1113 = given.uSpace;
if (_e1104 > 0f) {
let _e1129 = vec2<f32>(((2.2f / _e1107) + (_e1104 * 0.5f)), ((_e1104 * 5f) + select(0f, 11f, (_e1102 > 0f))));
param_59 = _e1129;
let _e1130 = slN2_f((&param_59));
param_60 = (_e1129 * 5f);
let _e1133 = noise_f((&param_60));
param_61 = (_e1129 * vec2<f32>(26f, 9f));
let _e1137 = noise_f((&param_61));
param_62 = 4f;
param_63 = 9f;
param_64 = _e1108;
let _e1140 = slUp_f((&param_62), (&param_63), (&param_64));
let _e1141 = mix((((0.5f * _e1130) + (0.3f * _e1133)) + (0.2f * _e1137)), 0.5f, _e1140);
param_65 = 0.4f;
param_66 = 0.56f;
param_67 = ((_e1141 + (0.3f * _e829)) + (0.1f * (_e1104 - 0.5f)));
let _e1147 = slUp_f((&param_65), (&param_66), (&param_67));
param_68 = 0f;
param_69 = 0.3f;
param_70 = _e1104;
let _e1164 = slUp_f((&param_68), (&param_69), (&param_70));
phi_7378_ = (mix((mix(vec3<f32>(0.3f, 0.24f, 0.205f), vec3<f32>(0.27f, 0.265f, 0.18f), vec3(max(-(_e829), 0f))) * (0.4f + _e1141)), mix(vec3<f32>(0.5f, 0.55f, 0.63f), vec3<f32>(0.83f, 0.81f, 0.79f), vec3(clamp((((2f * _e1141) - 0.5f) - (0.4f * step(0f, _e1102))), 0f, 1f))), vec3(_e1147)) * (0.7f + (0.3f * _e1164)));
} else {
let _e1170 = vec2<f32>((_e1102 * 3f), (5f / _e1107));
param_71 = _e1170;
let _e1171 = noise_f((&param_71));
param_72 = (_e1170 * vec2<f32>(5f, 4f));
let _e1174 = noise_f((&param_72));
let _e1176 = ((0.6f * _e1171) + (0.4f * _e1174));
let _e1177 = abs(_e1102);
if ((_e1177 < 2.1f) || (_e877 == 0f)) {
phi_7371_ = (_e1177 - 1.05f);
} else {
if (_e1177 < (_e880 + 2.2f)) {
phi_7370_ = ((_e1177 - (floor((_e1177 / 2.1f)) * 2.1f)) - 1.05f);
} else {
phi_7370_ = 9f;
}
let _e1190 = phi_7370_;
phi_7371_ = _e1190;
}
let _e1192 = phi_7371_;
let _e1193 = abs(_e1192);
let _e1195 = abs((_e1193 - 0.46f));
param_73 = 0.7f;
param_74 = 0.74f;
param_75 = _e1193;
let _e1196 = slDn_f((&param_73), (&param_74), (&param_75));
let _e1197 = slPx;
let _e1201 = max(0.04f, ((1.2f * _e1197) / (0.36f * _e1106)));
param_76 = 0.5f;
param_77 = 0.62f;
param_78 = (((_e1176 + (0.25f * _e829)) + (0.3f * _e879)) - 0.05f);
let _e1214 = slUp_f((&param_76), (&param_77), (&param_78));
param_79 = 0.35f;
param_80 = 0.6f;
param_81 = (abs((fract((5.5f / _e1107)) - 0.5f)) * 2f);
let _e1223 = slUp_f((&param_79), (&param_80), (&param_81));
param_82 = 3.5f;
param_83 = 8f;
param_84 = _e1108;
let _e1224 = slDn_f((&param_82), (&param_83), (&param_84));
param_85 = _e1201;
param_86 = (_e1201 * 2.4f);
param_87 = _e1195;
let _e1233 = slDn_f((&param_85), (&param_86), (&param_87));
param_88 = (_e1201 * 0.6f);
param_89 = (_e1201 * 1.2f);
param_90 = _e1195;
let _e1242 = slDn_f((&param_88), (&param_89), (&param_90));
param_91 = vec2<f32>((3f / _e1107), _e1102);
let _e1248 = noise_f((&param_91));
phi_7378_ = mix(mix(mix(mix(mix(vec3<f32>(0.17f, 0.145f, 0.14f), vec3<f32>(0.31f, 0.28f, 0.27f), vec3(_e1176)), (vec3<f32>(0.62f, 0.65f, 0.71f) + vec3((0.2f * _e879))), vec3(((0.8f + (0.15f * _e879)) * _e1214))), vec3<f32>(0.13f, 0.105f, 0.1f), vec3(((mix(0.35f, _e1223, _e1224) * _e1196) * (1f - (0.4f * _e829))))), vec3<f32>(0.17f, 0.11f, 0.085f), vec3((0.8f * _e1233))), (mix(_e858, _e862, vec3<f32>(0.6f, 0.6f, 0.6f)) / max(_e864, vec3<f32>(0.3f, 0.3f, 0.3f))), vec3(((_e1242 * min(1f, (0.056f / _e1201))) * (0.6f + (0.4f * _e1248)))));
}
let _e1255 = phi_7378_;
let _e1256 = (_e1255 * _e864);
phi_7383_ = _e1256;
if (_e870 > 0f) {
let _e1258 = abs(_e1102);
let _e1261 = slPx;
let _e1263 = (0.36f * _e1106);
param_92 = 0.05f;
param_93 = (0.07f + ((3f * _e1261) / _e1263));
param_94 = abs((_e1258 - 2.35f));
let _e1266 = slDn_f((&param_92), (&param_93), (&param_94));
let _e1267 = slPx;
param_95 = 2.35f;
param_96 = (2.4f + ((2f * _e1267) / _e1263));
param_97 = _e1258;
let _e1271 = slUp_f((&param_95), (&param_96), (&param_97));
param_98 = vec2<f32>((_e1102 * 2f), (7f / _e1107));
let _e1275 = noise_f((&param_98));
phi_7383_ = mix(_e1256, mix(((mix(vec3<f32>(0.36f, 0.33f, 0.31f), vec3<f32>(0.5f, 0.46f, 0.42f), vec3(_e1275)) * (0.75f + (0.25f * step(0.04f, abs((fract((2f / _e1107)) - 0.5f)))))) * _e864), (_e858 * 0.85f), vec3((0.7f * _e1266))), vec3(((_e870 * _e1271) * step(_e1258, 60f))));
}
let _e1297 = phi_7383_;
phi_7384_ = _e1297;
if (_e876 > 0f) {
param_99 = vec2<f32>(((_e834 * 9f) / (0.12f + _e1106)), ((log((_e1106 + 0.03f)) * 34f) - (_e904 * 0.16f)));
let _e1308 = slGo_f((&param_99));
let _e1309 = (_e1308 - 0.5f);
let _e1310 = slPx;
let _e1315 = abs(_e1102);
param_100 = vec2<f32>((9f / _e1107), _e1102);
let _e1318 = noise_f((&param_100));
param_101 = 2.45f;
param_102 = (2.6f + ((2f * _e1310) / (0.36f * _e1106)));
param_103 = ((_e1315 + (0.5f * _e1318)) - 0.25f);
let _e1322 = slUp_f((&param_101), (&param_102), (&param_103));
let _e1323 = slFr;
let _e1327 = (0.3f + _e1106);
param_104 = 0f;
param_105 = 0.6f;
param_106 = (_e1106 + ((0.35f * _e1309) * _e1327));
let _e1336 = slUp_f((&param_104), (&param_105), (&param_106));
param_107 = (((_e834 - mix(-0.1f, 0.44f, _e1323)) + ((0.05f * _e1309) * _e1327)) / (0.05f + (0.12f * _e1106)));
let _e1345 = slBell_f((&param_107));
param_108 = -0.1f;
param_109 = 0.3f;
param_110 = (_e1308 + -0.3f);
let _e1348 = slUp_f((&param_108), (&param_109), (&param_110));
param_111 = 0f;
param_112 = 0.05f;
param_113 = _e1106;
let _e1350 = slUp_f((&param_111), (&param_112), (&param_113));
param_114 = vec2<f32>((_e1102 * 9f), (14f / _e1107));
let _e1356 = noise_f((&param_114));
param_115 = 1.9f;
param_116 = 2.1f;
param_117 = _e1315;
let _e1360 = slDn_f((&param_115), (&param_116), (&param_117));
phi_7384_ = mix(_e1297, mix(mix((mix(vec3<f32>(0.2f, 0.17f, 0.16f), vec3<f32>(0.42f, 0.39f, 0.37f), vec3(_e1356)) * _e864), _e1297, vec3(_e1360)), ((mix(_e858, _e860, vec3(_e1336)) * (0.86f - (0.3f * _e1106))) + ((((_e862 * (0.3f + (0.5f * _e919))) * _e1345) * _e1348) * _e1350)), vec3(_e1322)), vec3(_e876));
}
let _e1368 = phi_7384_;
param_118 = 2.3f;
param_119 = 3f;
param_120 = abs(_e1102);
let _e1370 = slUp_f((&param_118), (&param_119), (&param_120));
phi_7397_ = mix(_e1368, _e858, vec3(((1f - exp((-(max((_e1108 - 1.6f), 0f)) * ((0.15f + (0.06f * _e1113)) + (0.05f * _e832))))) * mix(1f, 0.45f, (_e876 * _e1370)))));
}
let _e1377 = phi_7397_;
phi_7406_ = _e1377;
if (_e870 > 0f) {
let _e1379 = (*p_3)[0u];
param_121 = 0.2f;
let _e1380 = slCurve_f((&param_121));
phi_7387_ = (max(abs((_e1379 - _e1380)), abs(_e893)) * 0.6f);
phi_7386_ = 0i;
loop {
let _e1387 = phi_7387_;
let _e1389 = phi_7386_;
local_7 = _e1387;
local_8 = _e1387;
local_16 = _e1387;
if (_e1389 < 4i) {
param_122 = _e1387;
let _e1391 = slCurve_f((&param_122));
let _e1392 = (_e834 - _e1391);
let _e1393 = max(_e893, 0f);
let _e1395 = (_e1393 * 0.11834321f);
let _e1406 = ((_e1393 * -0.11834321f) + sqrt(((_e1395 * _e1395) + (3.976f * (((_e1392 * _e1392) * 0.3265306f) + ((_e1393 * _e1393) * 0.59171605f))))));
local_15 = (_e1406 * 0.5030181f);
continue;
} else {
break;
}
continuing {
let _e2138 = local_15;
phi_7387_ = _e2138;
phi_7386_ = (_e1389 + 1i);
}
}
let _e1411 = local_7;
param_123 = _e1411;
let _e1412 = slCurve_f((&param_123));
let _e1415 = (abs((_e834 - _e1412)) * 0.5714286f);
let _e1417 = local_8;
let _e1419 = step((0.1f * _e1417), _e893);
let _e1420 = (_e1419 < 0.5f);
let _e2144 = local_16;
phi_7388_ = _e2144;
if _e1420 {
phi_7388_ = _e1415;
}
let _e1422 = phi_7388_;
let _e1423 = max(_e1422, 0.02f);
let _e1424 = (1f / _e1423);
let _e1430 = atan2((max((_e893 - (0.1f * _e1422)), 0f) * 0.7692308f), (_e1415 + 0.0001f));
let _e1431 = (_e1430 * 0.63661975f);
let _e1432 = slPx;
let _e1433 = (_e1432 / _e1423);
let _e1439 = (abs((fract((1.1111112f / _e1423)) - 0.5f)) * 0.9f);
let _e1440 = ((_e1433 * 0.9f) * _e1424);
let _e1441 = (_e1440 * 0.8f);
param_124 = (0.048f - _e1441);
param_125 = (_e1441 + 0.052f);
param_126 = _e1439;
let _e1445 = slDn_f((&param_124), (&param_125), (&param_126));
param_127 = 0.035f;
param_128 = (0.035f + (_e1433 * 1.8f));
param_129 = (abs((fract((_e1430 * 3.1830988f)) - 0.5f)) * 0.4f);
let _e1456 = slDn_f((&param_127), (&param_128), (&param_129));
param_130 = 0.05f;
param_131 = (0.07f + (_e1440 * 8f));
param_132 = (abs((fract((6.666667f / _e1423)) - 0.5f)) * 0.33f);
let _e1464 = slDn_f((&param_130), (&param_131), (&param_132));
param_133 = 5f;
param_134 = 9f;
param_135 = _e1424;
let _e1465 = slDn_f((&param_133), (&param_134), (&param_135));
param_136 = vec2<f32>((5f / _e1423), (_e1430 * 4.4563384f));
let _e1470 = noise_f((&param_136));
let _e1477 = given.uSpace;
param_137 = 0.25f;
param_138 = 1f;
param_139 = _e1431;
let _e1486 = slUp_f((&param_137), (&param_138), (&param_139));
param_140 = 0.24f;
param_141 = 0.26f;
param_142 = _e1431;
let _e1494 = slUp_f((&param_140), (&param_141), (&param_142));
let _e1503 = slHz;
let _e1504 = (*p_3)[1u];
let _e1507 = ((_e1503 - _e1504) / max(_e1422, 0.01f));
phi_7390_ = mix(((_e866 * 1.5f) + (vec3<f32>(0.05f, 0.045f, 0.045f) * _e864)), ((mix(_e858, _e860, vec3((_e1430 * 0.31830987f))) * (0.74f + (0.5f * _e1486))) * (0.75f + (0.25f * _e1470))), vec3(((_e1494 * (1f - (0.55f * (_e1464 * _e1465)))) * (1f - (0.8f * _e1456)))));
if _e1420 {
param_143 = 0.95f;
param_144 = 1f;
param_145 = _e1507;
let _e1516 = slUp_f((&param_143), (&param_144), (&param_145));
param_146 = vec2<f32>((40f / _e1423), (_e1507 * 18f));
let _e1521 = noise_f((&param_146));
let _e1526 = given.uKeys;
param_147 = 0f;
param_148 = 0.02f;
param_149 = (length((vec2<f32>((_e1439 - 0.45f), max((0.25f - _e1507), 0f)) * vec2<f32>(1f, 0.8f))) - 0.24f);
let _e1533 = slDn_f((&param_147), (&param_148), (&param_149));
phi_7390_ = mix(((vec3<f32>(0.34f, 0.2f, 0.16f) * _e864) * (0.7f + (0.3f * _e1521))), mix((vec3<f32>(1f, 0.66f, 0.26f) * ((0.25f + (0.5f * _e1526)) + (0.4f * _e821))), _e858, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(((_e1533 * (1f - _e1516)) * step(_e1507, 0.8f))));
}
let _e1541 = phi_7390_;
if (_e1419 > 0.5f) {
phi_7392_ = 1f;
} else {
phi_7392_ = step(max(_e892, 0f), _e1422);
}
let _e1550 = phi_7392_;
param_150 = 0f;
param_151 = 0.006f;
param_152 = (abs((_e1422 - 0.125f)) - 0.004f);
let _e1561 = slDn_f((&param_150), (&param_151), (&param_152));
phi_7406_ = mix(mix(_e1377, mix(mix(_e1541, (_e866 * 0.8f), vec3((_e1445 * min(1f, (0.05f / (_e1441 + 0.002f)))))), _e858, vec3(((1f - exp((-(max((_e1424 - 1.6f), 0f)) * (0.12f + (0.05f * _e1477))))) * 0.85f))), vec3(((step(0.125f, _e1422) * _e1550) * _e870))), mix(_e866, _e858, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((((_e1561 * step(-(_e1422), _e893)) * _e870) * step(0.5f, _e1419))));
}
let _e1572 = phi_7406_;
phi_7405_ = _e1572;
phi_7401_ = 0i;
loop {
let _e1574 = phi_7405_;
let _e1576 = phi_7401_;
local_10 = _e1574;
if (_e1576 < 3i) {
let _e1578 = f32(_e1576);
let _e1579 = (_e1576 == 0i);
if _e1579 {
phi_7409_ = 0.25f;
} else {
phi_7409_ = select(0.09f, 0.15f, (_e1576 == 1i));
}
let _e1583 = phi_7409_;
let _e1585 = select(2f, -2.05f, (_e1576 == 1i));
let _e1586 = sign(_e1585);
let _e1588 = slHz;
let _e1591 = (_e1588 + (_e1583 * select(1f, 0.85f, _e1579)));
param_153 = _e1583;
let _e1592 = slCurve_f((&param_153));
let _e1597 = (*p_3)[1u];
let _e1598 = vec2<f32>(((_e834 - _e1592) - ((_e1585 * 0.36f) * _e1583)), _e1597);
let _e1601 = (0.1f * _e1583);
let _e1604 = (_e1598 - vec2<f32>(((_e1586 * -0.3f) * _e1583), (_e1591 - _e1601)));
l1_ = _e1604;
let _e1607 = (_e1604 + vec2<f32>(0f, (0.38f * _e1583)));
l2_ = _e1607;
let _e1608 = slHz;
let _e1615 = slHz;
param_154 = _e1598;
param_155 = vec2<f32>(0f, (0.5f * ((_e1608 - _e1583) + _e1591)));
param_156 = vec2<f32>(((0.012f * _e1583) + 0.0008f), (0.5f * ((_e1591 - _e1615) + _e1583)));
let _e1620 = slBox_f((&param_154), (&param_155), (&param_156));
let _e1622 = l1_[0u];
let _e1624 = l1_[1u];
let _e1628 = l2_[1u];
param_157 = vec2<f32>(_e1622, min(abs((_e1624 + _e1601)), abs((_e1628 + _e1601))));
param_158 = vec2<f32>(((_e1586 * 0.14f) * _e1583), 0f);
param_159 = vec2<f32>((0.17f * _e1583), (0.014f * _e1583));
let _e1639 = slBox_f((&param_157), (&param_158), (&param_159));
let _e1643 = min(length(_e1604), length(_e1607));
let _e1644 = l1_[1u];
let _e1645 = l1_[1u];
let _e1647 = l2_[1u];
let _e1648 = l2_[1u];
if ((_e1644 * _e1645) < (_e1647 * _e1648)) {
param_160 = (0.2f + (0.3f * _e1578));
let _e1653 = band_f((&param_160));
let _e1656 = given.uKeys;
phi_7411_ = ((0.6f * _e1653) + _e1656);
} else {
param_161 = (0.35f + (0.25f * _e1578));
let _e1660 = band_f((&param_161));
phi_7411_ = (0.9f * _e1660);
}
let _e1663 = phi_7411_;
let _e1665 = clamp((0.25f + _e1663), 0f, 1f);
let _e1668 = l1_[1u];
param_162 = (-0.02f * _e1583);
param_163 = (0.02f * _e1583);
param_164 = (_e1668 + (0.19f * _e1583));
let _e1671 = slUp_f((&param_162), (&param_163), (&param_164));
let _e1673 = mix(vec3<f32>(0.9f, 0.2f, 0.08f), vec3<f32>(1f, 0.66f, 0.26f), vec3(_e1671));
let _e1674 = (1f / _e1583);
let _e1681 = (1f - exp(((1.6f - _e1674) * (0.09f + (0.05f * _e832)))));
param_165 = min(min(_e1620, _e1639), (_e1643 - (0.085f * _e1583)));
let _e1687 = slIn_f((&param_165));
param_166 = (_e1643 - (0.06f * _e1583));
let _e1695 = slIn_f((&param_166));
local_17 = (mix(mix(_e1574, mix(_e866, _e858, vec3(_e1681)), vec3(_e1687)), (_e1673 * (0.3f + (0.75f * _e1665))), vec3((_e1695 * (1f - (0.4f * _e1681))))) + (((_e1673 * _e1665) * 0.14f) * exp(((_e1643 * -9f) / _e1583))));
continue;
} else {
break;
}
continuing {
let _e2150 = local_17;
phi_7405_ = _e2150;
phi_7401_ = (_e1576 + 1i);
}
}
let _e1711 = given.uLoop;
let _e1718 = given.uCue;
let _e1722 = slFr;
let _e1726 = (*p_3)[1u];
let _e1729 = (((_e834 / mix(0.5f, 1f, _e1722)) + 0.2f) - (0.75f * (_e1726 + 0.4f)));
let _e1731 = given.uDrone;
let _e1739 = given.uLow;
param_167 = (_e1729 * 1.7f);
let _e1745 = slBell_f((&param_167));
let _e1752 = (*p_3);
param_168 = ((_e1752 * 2.8f) - vec2<f32>((_e904 * 0.012f), (_e904 * 0.05f)));
param_169 = 0.7f;
param_170 = 0.09f;
param_171 = vec2<f32>(0.62f, 0.7f);
let _e1758 = slLit_f((&param_168), (&param_169), (&param_170), (&param_171));
h_1 = _e1758;
param_172 = 0f;
param_173 = 0.45f;
param_174 = _e834;
let _e1759 = slUp_f((&param_172), (&param_173), (&param_174));
let _e1762 = (*p_3)[1u];
let _e1766 = h_1[0u];
let _e1769 = ((((((((((((-0.42f + (0.16f * _e1731)) + (0.26f * (0.5f + (0.5f * cos((6.2831855f * (_e1711 - 0.42f))))))) + (0.3f * _e832)) + (0.06f * _e1739)) + (0.7f * ((4f * _e1718) * (1f - _e1718)))) + (0.54f * _e1745)) - (0.22f * _e877)) - (0.2f * _e876)) - (0.38f * _e1759)) - _e1762) * 3f) + ((_e1766 - 0.48f) * 3.6f));
let _e1771 = h_1[1u];
let _e1774 = h_1[0u];
let _e1779 = (*p_3)[1u];
param_175 = -0.4f;
param_176 = 0.12f;
param_177 = (_e1779 + (0.15f * _e1729));
let _e1782 = slUp_f((&param_175), (&param_176), (&param_177));
let _e1788 = (mix(vec3<f32>(0.4f, 0.395f, 0.45f), vec3<f32>(1f, 0.97f, 0.92f), vec3((clamp(((0.5f + (1.9f * _e1771)) + (1.5f * (_e1774 - 0.48f))), 0f, 1f) * mix(0.6f, 1f, _e1782)))) * mix(vec3<f32>(1f, 1f, 1f), _e864, vec3<f32>(0.85f, 0.85f, 0.85f)));
let _e1792 = heard[3u];
let _e1798 = heard[3u];
phi_7403_ = mix(_e1788, (_e1788 * (vec3<f32>(0.45f, 0.45f, 0.45f) + ((_e889.xyz * 0.75f) / vec3(max(_e1792, 0.05f))))), vec3((0.12f * _e1798)));
phi_7402_ = 0i;
loop {
let _e1803 = phi_7403_;
let _e1805 = phi_7402_;
local_9 = _e1803;
if (_e1805 < 6i) {
let _e1808 = f32(_e1805);
let _e1810 = (mix(-6f, 13f, _e1711) + (0.9f * _e1808));
let _e1811 = max(_e1810, 1f);
let _e1812 = (1f / _e1811);
let _e1813 = (*p_3);
param_178 = _e1812;
let _e1814 = slCurve_f((&param_178));
let _e1817 = slHz;
let _e1823 = ((_e1813 - vec2<f32>((_e1814 - (0.18f / _e1811)), (_e1817 - (0.62f / _e1811)))) / vec2(_e1812));
let _e1826 = max((abs(_e1823) - vec2<f32>(0.02f, 0.04f)), vec2<f32>(0f, 0f));
param_179 = _e1808;
let _e1827 = slLamp_f((&param_179));
let _e1828 = dot(_e1826, _e1826);
let _e1832 = dot(_e1823, _e1823);
param_180 = 1.1f;
param_181 = 1.6f;
param_182 = _e1810;
let _e1840 = slUp_f((&param_180), (&param_181), (&param_182));
param_183 = 6f;
param_184 = 13f;
param_185 = _e1810;
let _e1842 = slDn_f((&param_183), (&param_184), (&param_185));
local_18 = mix(_e1803, vec3<f32>(1f, 0.78f, 0.42f), vec3(((clamp((_e1827 * (exp((_e1828 * -400f)) + (0.2f * exp((_e1832 * -25f))))), 0f, 1f) * _e1840) * _e1842)));
continue;
} else {
break;
}
continuing {
let _e2156 = local_18;
phi_7403_ = _e2156;
phi_7402_ = (_e1805 + 1i);
}
}
let _e1847 = slFr;
let _e1850 = (*p_3)[1u];
let _e1854 = given.uHits;
let _e1859 = length(vec2<f32>((_e834 + (0.22f * _e1847)), (_e1850 + 0.46f)));
let _e1864 = h_1[0u];
let _e1871 = local_9;
let _e1872 = mix(_e1871, vec3<f32>(0.93f, 0.4f, 0.2f), vec3(clamp(((((0.08f + (1.1f * _e1854)) + (0.4f * _e1718)) * exp((_e1859 * -5f))) * (0.3f + (2f * _e1864))), 0f, 1f)));
param_186 = 0f;
param_187 = 1f;
param_188 = _e1769;
let _e1873 = slUp_f((&param_186), (&param_187), (&param_188));
let _e1877 = local_10;
let _e1878 = mix(_e1877, _e1872, vec3((_e1873 * 0.95f)));
let _e1879 = slFr;
let _e1882 = (mix(-0.22f, -0.7f, _e1879) - (0.5f * _e871));
let _e1885 = max(((_e834 - _e1882) + 0.95f), 0.2f);
let _e1889 = (((_e892 / _e1885) - 0.075f) - (2f * _e871));
let _e1890 = (_e1889 * 3.0769231f);
param_189 = vec2<f32>((40f / _e1885), (_e1889 * 27.692308f));
let _e1894 = slN2_f((&param_189));
phi_7407_ = _e1878;
if (_e834 > (_e1882 - 0.02f)) {
let _e1899 = given.uOwn[3i];
let _e1901 = exp((0.55f * _e1899));
let _e1902 = (11f * _e1901);
let _e1903 = (_e1902 / _e1885);
let _e1905 = slPx;
let _e1911 = (_e1905 * ((_e1902 / (_e1885 * _e1885)) + ((_e1901 * 5.1150002f) / _e1885)));
let _e1913 = (0.075f + (0.02f * _e1899));
let _e1914 = (_e1890 * (_e1901 * 1.6500001f));
let _e1917 = (0.5f - fract((_e1903 + _e1914)));
let _e1920 = (fract((_e1903 - _e1914)) - 0.5f);
let _e1921 = abs(_e1917);
let _e1922 = abs(_e1920);
let _e1926 = given.uTexture;
let _e1929 = clamp(((0.3f + (0.4f * _e829)) + (0.8f * _e1926)), 0f, 1f);
param_190 = 0f;
param_191 = 0.02f;
param_192 = _e1890;
let _e1930 = slUp_f((&param_190), (&param_191), (&param_192));
param_193 = 0.98f;
param_194 = 1f;
param_195 = _e1890;
let _e1931 = slDn_f((&param_193), (&param_194), (&param_195));
let _e1932 = (_e1930 * _e1931);
param_196 = 0.7f;
param_197 = 2.3f;
param_198 = _e1885;
let _e1933 = slDn_f((&param_196), (&param_197), (&param_198));
let _e1935 = (_e1913 - _e1911);
let _e1936 = (_e1913 + _e1911);
param_199 = _e1935;
param_200 = _e1936;
param_201 = _e1921;
let _e1937 = slDn_f((&param_199), (&param_200), (&param_201));
param_202 = _e1935;
param_203 = _e1936;
param_204 = _e1922;
let _e1939 = slDn_f((&param_202), (&param_203), (&param_204));
param_205 = 0.5f;
param_206 = 0.75f;
param_207 = _e1894;
let _e1942 = slUp_f((&param_205), (&param_206), (&param_207));
let _e1945 = mix(_e866, (vec3<f32>(0.36f, 0.19f, 0.12f) * _e864), vec3((0.75f * _e1942)));
let _e1948 = (_e1913 * 0.4f);
param_208 = _e1948;
param_209 = _e1913;
param_210 = _e1917;
let _e1949 = slUp_f((&param_208), (&param_209), (&param_210));
let _e1953 = vec3((0.62f * _e1933));
param_211 = _e1948;
param_212 = _e1913;
param_213 = _e1920;
let _e1958 = slUp_f((&param_211), (&param_212), (&param_213));
param_214 = 0.03f;
param_215 = (0.03f + _e1911);
param_216 = length(vec2<f32>(_e1921, _e1922));
let _e1970 = slDn_f((&param_214), (&param_215), (&param_216));
let _e1975 = slPx;
let _e1977 = ((_e1975 * 3.1f) / _e1885);
param_217 = 0.1f;
param_218 = (0.1f + _e1911);
param_219 = (abs((fract(((_e1903 * 0.2f) + 0.04f)) - 0.5f)) * 5f);
let _e1985 = slDn_f((&param_217), (&param_218), (&param_219));
param_220 = 0f;
param_221 = 0.02f;
param_222 = _e1890;
let _e1986 = slUp_f((&param_220), (&param_221), (&param_222));
param_223 = (-0.11f - _e1977);
param_224 = (-0.11f + _e1977);
param_225 = _e1890;
let _e1990 = slUp_f((&param_223), (&param_224), (&param_225));
param_226 = (0.03f - _e1977);
param_227 = (0.03f + _e1977);
param_228 = _e1890;
let _e1993 = slDn_f((&param_226), (&param_227), (&param_228));
param_229 = (0.95f - _e1977);
param_230 = (0.95f + _e1977);
param_231 = _e1890;
let _e1997 = slUp_f((&param_229), (&param_230), (&param_231));
param_232 = (1.05f - _e1977);
param_233 = (1.05f + _e1977);
param_234 = _e1890;
let _e2000 = slDn_f((&param_232), (&param_233), (&param_234));
param_235 = -0.06f;
param_236 = -0.02f;
param_237 = _e1890;
let _e2003 = slDn_f((&param_235), (&param_236), (&param_237));
param_238 = 1f;
param_239 = (1f + _e1977);
param_240 = _e1890;
let _e2009 = slDn_f((&param_238), (&param_239), (&param_240));
param_241 = (_e1903 * 9f);
let _e2016 = slN1_f((&param_241));
let _e2021 = -(_e1977);
param_242 = _e2021;
param_243 = _e1977;
param_244 = (((_e1890 + 0.11f) + (0.02f * _e2016)) + (0.03f * _e829));
let _e2022 = slUp_f((&param_242), (&param_243), (&param_244));
param_245 = _e2021;
param_246 = _e1977;
param_247 = (_e1890 + 0.075f);
let _e2024 = slDn_f((&param_245), (&param_246), (&param_247));
let _e2031 = (*p_3);
param_248 = floor((_e2031 * 260f));
let _e2034 = hash21_f((&param_248));
phi_7407_ = mix(mix(mix(mix(mix(_e1878, mix(mix((_e1945 * 0.7f), (vec3<f32>(0.85f, 0.85f, 0.85f) * _e864), vec3((_e1929 * _e1949))), _e858, _e1953), vec3((_e1937 * _e1932))), mix(mix(_e1945, (vec3<f32>(0.9f, 0.9f, 0.9f) * _e864), vec3((_e1929 * _e1958))), _e858, _e1953), vec3((_e1939 * _e1932))), mix((_e1945 * 2.2f), _e858, _e1953), vec3(((_e1970 * _e1932) * 0.8f))), mix((_e1945 * (0.6f + (1.1f * _e2003))), _e858, _e1953), vec3(max(((_e1985 * _e1986) * _e2009), max((_e1990 * _e1993), (_e1997 * _e2000))))), ((vec3<f32>(0.95f, 0.95f, 0.97f) * _e864) + vec3(((step(0.96f, _e2034) * _e1926) * 0.5f))), vec3(((_e2022 * _e2024) * clamp((1f + (1.5f * _e829)), 0f, 1f))));
}
let _e2043 = phi_7407_;
let _e2044 = (*p_3);
let _e2045 = slHz;
let _e2048 = (_e2044 - vec2<f32>(_e1882, (_e2045 + 0.17f)));
q_6 = _e2048;
param_249 = _e2048;
param_250 = vec2<f32>(0f, -0.2f);
param_251 = vec2<f32>(0.0055f, 0.19f);
let _e2049 = slBox_f((&param_249), (&param_250), (&param_251));
let _e2051 = q_6[0u];
let _e2055 = q_6[1u];
let _e2059 = q_6[1u];
let _e2063 = max(((abs(_e2051) - 0.012f) - (0.28f * (_e2055 + 0.01f))), (abs((_e2059 - 0.012f)) - 0.022f));
let _e2064 = q_6[0u];
let _e2067 = q_6[1u];
let _e2071 = q_6[1u];
param_252 = min(min(_e2049, max(((abs(_e2064) - 0.03f) + (1.3f * (_e2067 - 0.034f))), (0.034f - _e2071))), _e2063);
let _e2077 = slIn_f((&param_252));
let _e2081 = given.uMic;
param_253 = (_e2063 + 0.004f);
let _e2086 = slIn_f((&param_253));
let _e2100 = length((_e2048 - vec2<f32>(0f, 0.01f)));
param_254 = 0f;
param_255 = 1.6f;
param_256 = (_e1769 - 1.5f);
let _e2107 = slUp_f((&param_254), (&param_255), (&param_256));
return mix((mix(mix(_e2043, mix(_e866, _e858, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(_e2077)), (vec3<f32>(1f, 0.66f, 0.26f) * (1f + (0.2f * _e2081))), vec3((_e2086 * (0.75f + (0.25f * _e2081))))) + ((vec3<f32>(1f, 0.66f, 0.26f) * (((0.16f + (0.3f * _e821)) + (0.4f * _e2081)) + (0.3f * _e1718))) * exp((_e2100 * -13f)))), _e1872, vec3((_e2107 * 0.88f)));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e580 = (*light);
(*light) = max(_e580, vec3<f32>(0f, 0f, 0f));
let _e582 = (*light);
let _e583 = (*light);
let _e587 = (*light);
(*light) = ((_e582 * (vec3<f32>(1f, 1f, 1f) + (_e583 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e587));
let _e590 = (*light);
return pow(_e590, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn slTrain_f(b_2: ptr<function, f32>, y: ptr<function, f32>) -> vec3<f32> {
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var param_268: vec2<f32>;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: vec2<f32>;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
let _e602 = (*b_2);
let _e603 = (*y);
let _e604 = vec2<f32>(_e602, _e603);
param_257 = _e604;
param_258 = vec2<f32>(0.051f, 0.0185f);
param_259 = vec2<f32>(0.047f, 0.0095f);
let _e605 = slBox_f((&param_257), (&param_258), (&param_259));
param_260 = _e604;
param_261 = vec2<f32>(0.018f, 0.034f);
param_262 = vec2<f32>(0.005f, 0.01f);
let _e606 = slBox_f((&param_260), (&param_261), (&param_262));
param_263 = _e604;
param_264 = vec2<f32>(0.099f, 0.021f);
param_265 = vec2<f32>(0.012f, 0.019f);
let _e608 = slBox_f((&param_263), (&param_264), (&param_265));
param_266 = _e604;
param_267 = vec2<f32>(0.099f, 0.0405f);
param_268 = vec2<f32>(0.016f, 0.0016f);
let _e609 = slBox_f((&param_266), (&param_267), (&param_268));
let _e612 = (*b_2);
let _e615 = (*b_2);
let _e618 = (*b_2);
let _e623 = (*y);
param_269 = _e604;
param_270 = vec2<f32>(0.092f, 0.0155f);
param_271 = vec2<f32>(0.056f, 0.013f);
let _e629 = slBox_f((&param_269), (&param_270), (&param_271));
let _e630 = (*b_2);
let _e635 = (*b_2);
let _e639 = clamp(floor(((_e635 - 0.156f) * 6.849315f)), 0f, 2f);
let _e640 = (*b_2);
let _e643 = ((_e640 - 0.225f) - (0.146f * _e639));
let _e644 = step(0f, _e643);
let _e645 = (*y);
param_272 = vec2<f32>(_e643, _e645);
param_273 = vec2<f32>(0f, (0.0265f - ((1.5f * _e643) * _e643)));
param_274 = vec2<f32>(0.069f, 0.02f);
let _e651 = slBox_f((&param_272), (&param_273), (&param_274));
let _e656 = (*y);
param_275 = vec2<f32>(((_e643 + 0.034f) - (0.068f * _e644)), _e656);
param_276 = vec2<f32>(0f, 0.0275f);
param_277 = vec2<f32>(0.022f, 0.0065f);
let _e658 = slBox_f((&param_275), (&param_276), (&param_277));
return vec3<f32>(min(min(min(min(min(_e605, _e606), min(_e608, _e609)), (length(vec2<f32>(min(abs((_e612 - 0.028f)), min(abs((_e615 - 0.052f)), abs((_e618 - 0.076f)))), (_e623 - 0.0075f))) - 0.0085f)), (_e629 + (9f * step(_e630, 0.112f)))), _e651), _e658, ((_e639 * 2f) + _e644));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_278: vec2<f32>;
var param_279: vec2<f32>;
let _e582 = (*p_4);
param_278 = _e582;
let _e583 = hash21_f((&param_278));
let _e584 = (*p_4);
param_279 = ((_e584 + vec2(_e583)) + vec2<f32>(17.3f, 17.3f));
let _e588 = hash21_f((&param_279));
return vec2<f32>(_e583, _e588);
}
fn slSky_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: vec2<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
let _e603 = (*p_5)[1u];
let _e604 = slHz;
let _e605 = (_e603 - _e604);
let _e606 = (*p_5);
let _e607 = slMp;
let _e609 = length((_e606 - _e607));
let _e610 = slLow;
let _e611 = slTop;
param_280 = -0.02f;
param_281 = 0.36f;
param_282 = _e605;
let _e612 = slUp_f((&param_280), (&param_281), (&param_282));
let _e615 = slDw;
let _e617 = max(_e605, 0f);
let _e624 = (*p_5)[0u];
let _e627 = given.uTravel;
let _e630 = (*p_5)[1u];
let _e632 = (*p_5)[0u];
param_283 = vec2<f32>(((_e624 * 1.3f) + (_e627 * 0.006f)), ((_e630 * 6f) - (_e632 * 0.7f)));
let _e636 = slN2_f((&param_283));
param_284 = 0.45f;
param_285 = 0.8f;
param_286 = _e636;
let _e637 = slUp_f((&param_284), (&param_285), (&param_286));
let _e638 = slMn;
let _e641 = given.uKind[1i];
let _e644 = given.uPad;
let _e665 = slPx;
let _e667 = slPx;
let _e669 = slMr;
param_287 = (-1.5f * _e665);
param_288 = (1.5f * _e667);
param_289 = (_e609 - _e669);
let _e671 = slDn_f((&param_287), (&param_288), (&param_289));
let _e672 = slMn;
let _e676 = (*p_5);
let _e677 = slMp;
let _e679 = slMr;
param_290 = ((((_e676 - _e677) / vec2(_e679)) * 1.7f) + vec2<f32>(3f, 3f));
let _e684 = noise_f((&param_290));
param_291 = 0.3f;
param_292 = 0.65f;
param_293 = _e684;
let _e685 = slUp_f((&param_291), (&param_292), (&param_293));
let _e694 = (*p_5);
let _e695 = (_e694 * 42f);
let _e696 = floor(_e695);
param_294 = (_e696 + vec2<f32>(7f, 7f));
let _e698 = hash21_f((&param_294));
param_295 = _e696;
let _e702 = hash22_f((&param_295));
param_296 = 0f;
param_297 = 0.07f;
param_298 = length((((_e695 - _e696) - vec2<f32>(0.2f, 0.2f)) - (_e702 * 0.6f)));
let _e706 = slDn_f((&param_296), (&param_297), (&param_298));
let _e710 = slDk;
let _e714 = slDw;
let _e719 = given.uOwn[7i];
param_299 = 0.02f;
param_300 = 0.2f;
param_301 = _e605;
let _e725 = slUp_f((&param_299), (&param_300), (&param_301));
return (mix(((mix(_e610, _e611, vec3(_e612)) + ((vec3<f32>(0.5f, 0.2f, 0.1f) * _e615) * exp((_e617 * -9f)))) + ((((_e638 * mix(vec3<f32>(1f, 1f, 1f), (_e641 * 1.5f), vec3((0.3f * _e644)))) * (0.5f + (0.9f * _e644))) * ((0.2f * exp((_e609 * -10f))) + (0.06f * exp((_e609 * -3f))))) * (0.5f + (1.3f * _e637)))), ((_e672 * (0.8f + (0.8f * _e644))) * (0.6f + (0.5f * _e685))), vec3((_e671 * (1f - (0.5f * _e637))))) + vec3((((((((step(0.8f, _e698) * _e706) * (_e698 - 0.75f)) * (0.25f + (2.6f * _e710))) * (1f - _e714)) * min((1f + _e719), 1f)) * (1f - _e637)) * _e725)));
}
fn slRidge_f(x_5: ptr<function, f32>) -> f32 {
var param_302: f32;
let _e581 = (*x_5);
param_302 = _e581;
let _e582 = slN1_f((&param_302));
return (1f - abs(((2f * _e582) - 1f)));
}
fn slHill_f(x_6: ptr<function, f32>, i_1: ptr<function, i32>) -> f32 {
var param_303: f32;
var param_304: f32;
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
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var phi_7281_: f32;
var phi_7282_: f32;
var phi_7279_: f32;
var phi_7280_: f32;
let _e600 = (*i_1);
let _e601 = f32(_e600);
let _e602 = (*x_6);
let _e608 = (((_e602 * (1.1f + (0.7f * _e601))) + (4.7f * _e601)) + 2f);
param_303 = _e608;
let _e609 = slN1_f((&param_303));
param_304 = ((_e608 * 2.3f) + 8f);
let _e612 = slN1_f((&param_304));
param_305 = (_e608 * 6.1f);
let _e616 = slN1_f((&param_305));
let _e618 = ((_e609 + (0.45f * _e612)) + (0.16f * _e616));
let _e621 = given.uOwn[7i];
let _e623 = (*i_1);
if ((_e621 > 0f) && (_e623 < 2i)) {
let _e626 = (*i_1);
param_306 = ((_e608 * select(0.8f, 1.15f, (_e626 == 0i))) + 0.35f);
let _e631 = slRidge_f((&param_306));
let _e632 = (0.36f * _e631);
param_307 = (_e608 * 3.3f);
let _e635 = slRidge_f((&param_307));
let _e636 = (0.1f * _e635);
param_308 = (_e608 * 8.7f);
let _e641 = slRidge_f((&param_308));
param_309 = (_e608 * 23f);
let _e645 = slRidge_f((&param_309));
let _e647 = (((_e631 * (_e632 + _e636)) + (0.035f * _e641)) + (0.012f * _e645));
let _e648 = (*i_1);
if (_e648 == 0i) {
param_310 = 0.1f;
param_311 = 0.9f;
let _e652 = (*x_6);
param_312 = _e652;
let _e653 = slUp_f((&param_310), (&param_311), (&param_312));
phi_7281_ = ((-0.03f + (0.065f * _e618)) + (0.1f * _e653));
} else {
param_313 = -0.9f;
param_314 = 0.2f;
let _e658 = (*x_6);
param_315 = _e658;
let _e659 = slDn_f((&param_313), (&param_314), (&param_315));
phi_7281_ = ((0.02f + (0.075f * _e618)) + (0.07f * _e659));
}
let _e663 = phi_7281_;
let _e664 = (*i_1);
if (_e664 == 0i) {
phi_7282_ = ((_e647 * 0.95f) - 0.02f);
} else {
phi_7282_ = ((_e647 * 0.55f) - 0.01f);
}
let _e671 = phi_7282_;
let _e673 = slHz;
return (_e673 + mix(_e663, _e671, _e621));
}
let _e675 = slHz;
let _e676 = (*i_1);
if (_e676 == 0i) {
param_316 = 0.1f;
param_317 = 0.9f;
let _e680 = (*x_6);
param_318 = _e680;
let _e681 = slUp_f((&param_316), (&param_317), (&param_318));
phi_7280_ = ((-0.03f + (0.065f * _e618)) + (0.1f * _e681));
} else {
let _e684 = (*i_1);
if (_e684 == 1i) {
param_319 = -0.9f;
param_320 = 0.2f;
let _e688 = (*x_6);
param_321 = _e688;
let _e689 = slDn_f((&param_319), (&param_320), (&param_321));
phi_7279_ = ((0.02f + (0.075f * _e618)) + (0.07f * _e689));
} else {
phi_7279_ = (0.06f + (0.1f * _e618));
}
let _e695 = phi_7279_;
phi_7280_ = _e695;
}
let _e697 = phi_7280_;
return (_e675 + _e697);
}
fn slValley_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var heard_1: vec4<f32>;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: i32;
var param_331: vec2<f32>;
var param_332: f32;
var param_333: i32;
var param_334: f32;
var param_335: vec2<f32>;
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
var param_346: i32;
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var param_349: vec2<f32>;
var param_350: vec2<f32>;
var param_351: f32;
var param_352: i32;
var param_353: f32;
var param_354: i32;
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
var param_367: vec2<f32>;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: vec2<f32>;
var param_372: vec2<f32>;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: vec2<f32>;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: vec2<f32>;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: vec2<f32>;
var param_388: vec2<f32>;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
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
var fq: vec2<f32>;
var param_419: vec2<f32>;
var param_420: vec2<f32>;
var param_421: vec2<f32>;
var param_422: f32;
var param_423: f32;
var param_424: vec2<f32>;
var param_425: vec2<f32>;
var param_426: vec2<f32>;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: vec2<f32>;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var bq: vec2<f32>;
var param_437: vec2<f32>;
var param_438: vec2<f32>;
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
var tr: vec3<f32>;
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
var param_461: f32;
var param_462: vec2<f32>;
var param_463: vec2<f32>;
var param_464: vec2<f32>;
var param_465: f32;
var h_2: vec2<f32>;
var param_466: vec2<f32>;
var param_467: f32;
var param_468: f32;
var param_469: vec2<f32>;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: f32;
var param_476: f32;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: f32;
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
var param_494: f32;
var param_495: f32;
var param_496: f32;
var param_497: f32;
var param_498: f32;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: f32;
var param_503: f32;
var param_504: vec2<f32>;
var param_505: vec2<f32>;
var param_506: vec2<f32>;
var param_507: f32;
var param_508: f32;
var param_509: vec2<f32>;
var param_510: f32;
var param_511: f32;
var param_512: f32;
var param_513: f32;
var q_7: vec2<f32>;
var h_3: vec2<f32>;
var param_514: vec2<f32>;
var param_515: f32;
var param_516: f32;
var param_517: vec2<f32>;
var param_518: f32;
var param_519: f32;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: f32;
var param_524: f32;
var param_525: f32;
var param_526: f32;
var param_527: f32;
var param_528: f32;
var param_529: vec2<f32>;
var param_530: vec2<f32>;
var param_531: f32;
var param_532: f32;
var param_533: f32;
var param_534: f32;
var param_535: f32;
var param_536: f32;
var q_8: vec2<f32>;
var param_537: vec2<f32>;
var u: vec2<f32>;
var rr: vec2<f32>;
var param_538: vec2<f32>;
var param_539: vec2<f32>;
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
var param_550: f32;
var param_551: f32;
var param_552: vec3<f32>;
var phi_7283_: vec3<f32>;
var phi_7290_: vec3<f32>;
var phi_7284_: i32;
var phi_7347_: vec3<f32>;
var phi_7353_: vec3<f32>;
var phi_7285_: f32;
var local_19: vec3<f32>;
var phi_7291_: vec3<f32>;
var phi_7293_: vec3<f32>;
var phi_7292_: i32;
var local_20: vec3<f32>;
var phi_2478_: bool;
var phi_7294_: f32;
var phi_7295_: f32;
var phi_7307_: vec3<f32>;
var phi_7298_: f32;
var phi_7299_: f32;
var phi_7309_: f32;
var phi_7319_: vec3<f32>;
var phi_7321_: vec3<f32>;
var phi_7325_: vec3<f32>;
var phi_7324_: vec3<f32>;
var phi_7322_: i32;
var phi_7323_: vec3<f32>;
var phi_7326_: vec3<f32>;
var phi_7331_: vec3<f32>;
var phi_7330_: vec3<f32>;
var phi_7328_: f32;
var phi_7327_: i32;
var local_21: f32;
var phi_7336_: f32;
var phi_7335_: f32;
var phi_7333_: f32;
var phi_7332_: i32;
var phi_7338_: vec2<f32>;
var phi_7362_: f32;
var phi_7354_: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var phi_7337_: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
var local_28: vec3<f32>;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
let _e826 = given.uOwn[1i];
let _e827 = max(_e826, 0f);
let _e829 = max(-(_e826), 0f);
let _e832 = given.uOwn[2i];
let _e833 = max(_e832, 0f);
let _e835 = (*p_6)[0u];
let _e838 = given.uOwn[0i];
slDk = max(-(_e838), 0f);
slDw = max(_e838, 0f);
let _e844 = given.uOwn[4i];
slHz = (0.1f - (0.15f * _e844));
let _e847 = slHz;
let _e851 = given.uOwn[3i];
let _e855 = (((_e847 - 0.1f) + (0.1f * _e851)) + (0.04f * _e844));
let _e856 = slHz;
let _e857 = (_e856 - 0.215f);
let _e858 = slDk;
let _e861 = slDw;
slTop = mix(mix(vec3<f32>(0.005f, 0.0115f, 0.027f), vec3<f32>(0.001f, 0.002f, 0.005f), vec3(_e858)), vec3<f32>(0.07f, 0.12f, 0.22f), vec3(_e861));
let _e864 = slDk;
let _e867 = slDw;
slLow = mix(mix(vec3<f32>(0.036f, 0.064f, 0.1f), vec3<f32>(0.006f, 0.01f, 0.018f), vec3(_e864)), vec3<f32>(0.42f, 0.3f, 0.28f), vec3(_e867));
let _e870 = vec3(_e829);
let _e872 = slLow;
slLow = (_e872 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.35f, 0.95f, 0.6f), _e870));
let _e875 = slDk;
slMn = (mix(vec3<f32>(0.86f, 0.92f, 1f), vec3<f32>(1.15f, 0.66f, 0.3f), _e870) * (1f - (0.9f * _e875)));
let _e879 = slFr;
slMp = vec2<f32>(mix(-0.12f, -0.47f, _e879), (0.33f - ((0.1f * _e829) * (1f - (0.4f * _e844)))));
slMr = (0.027f + (0.02f * _e829));
let _e891 = given.uOwn[7i];
let _e893 = max(-(_e891), 0f);
let _e894 = max(_e891, 0f);
let _e895 = slTop;
let _e896 = vec3(_e893);
slTop = mix(_e895, vec3<f32>(0.16f, 0.3f, 0.5f), _e896);
let _e898 = slLow;
slLow = mix(_e898, (vec3<f32>(0.95f, 0.92f, 0.84f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.1f, 0.9f, 0.68f), _e870)), _e896);
let _e902 = slMn;
slMn = mix(_e902, vec3<f32>(1.5f, 1.4f, 1.2f), _e896);
let _e904 = slHw;
let _e905 = min(_e904, 1.2f);
let _e908 = slHw;
let _e912 = given.uLoop;
let _e913 = mix((-0.06f - _e905), (min(_e908, 1.2f) + 0.78f), _e912);
param_322 = 0f;
param_323 = 0.06f;
param_324 = _e912;
let _e914 = slUp_f((&param_322), (&param_323), (&param_324));
param_325 = 0.8f;
param_326 = 0.97f;
param_327 = _e912;
let _e915 = slDn_f((&param_325), (&param_326), (&param_327));
let _e916 = (_e914 * _e915);
let _e919 = slHz;
let _e922 = (*p_6)[1u];
param_328 = vec2<f32>(((_e835 * 0.56179774f) + 0.5f), clamp((((_e919 + 0.12f) - _e922) * 2f), 0f, 1f));
let _e927 = piece_f((&param_328));
heard_1 = _e927;
let _e928 = _e927.xyz;
let _e930 = heard_1[3u];
let _e934 = heard_1[3u];
let _e937 = mix(vec3<f32>(1f, 1f, 1f), (_e928 / vec3(max(_e930, 0.05f))), vec3((0.3f * _e934)));
let _e938 = slLow;
let _e940 = slMn;
let _e942 = slMp[0u];
let _e944 = abs((_e835 - _e942));
let _e951 = ((_e938 * 0.75f) + (_e940 * (0.012f + (0.04f * exp((_e944 * -2.5f))))));
let _e953 = vec3(_e827);
let _e955 = slMn;
let _e957 = slLow;
let _e960 = slDw;
let _e965 = (vec3<f32>(1f, 0.4f, 0.085f) * (1f - (0.6f * _e893)));
let _e966 = abs(_e891);
let _e969 = (vec3<f32>(1f, 0.15f, 0.04f) * (1f + (2f * _e966)));
let _e974 = mix(mix(mix(vec3<f32>(0.2f, 0.27f, 0.28f), vec3<f32>(0.6f, 0.4f, 0.2f), _e870), vec3<f32>(1.7f, 1.85f, 2f), _e953), mix(vec3<f32>(0.34f, 0.46f, 0.2f), vec3<f32>(0.9f, 0.62f, 0.28f), _e870), vec3((_e893 * (1f - _e827))));
let _e977 = ((((_e955 * 0.08f) + (_e957 * 0.5f)) + (vec3<f32>(0.16f, 0.1f, 0.07f) * _e960)) * (1f + (0.5f * _e893)));
let _e978 = slHz;
let _e979 = (*p_6)[1u];
let _e980 = (_e978 - _e979);
let _e981 = (_e913 - _e835);
let _e982 = (*p_6)[1u];
param_329 = _e835;
param_330 = 0i;
let _e983 = slHill_f((&param_329), (&param_330));
let _e984 = slPx;
if (_e982 > (_e983 - _e984)) {
let _e987 = (*p_6);
param_331 = _e987;
let _e988 = slSky_f((&param_331));
phi_7283_ = _e988;
} else {
phi_7283_ = vec3<f32>(0f, 0f, 0f);
}
let _e990 = phi_7283_;
phi_7290_ = _e990;
phi_7284_ = 2i;
loop {
let _e992 = phi_7290_;
let _e994 = phi_7284_;
local_19 = _e992;
local_25 = _e992;
if (_e994 >= 0i) {
let _e996 = f32(_e994);
param_332 = _e835;
param_333 = _e994;
let _e997 = slHill_f((&param_332), (&param_333));
let _e998 = (*p_6)[1u];
param_334 = (_e998 - _e997);
let _e1000 = slIn_f((&param_334));
let _e1001 = (*p_6)[1u];
let _e1002 = (_e997 - _e1001);
if (_e1000 <= 0f) {
phi_7353_ = _e992;
continue;
}
param_335 = vec2<f32>(((_e835 * 6f) + (_e996 * 9f)), (_e1002 * 20f));
let _e1009 = noise_f((&param_335));
let _e1013 = fract(((_e1002 * 70f) + (2f * _e1009)));
param_336 = 0.35f;
param_337 = 0.8f;
param_338 = _e1013;
let _e1014 = slUp_f((&param_336), (&param_337), (&param_338));
param_339 = 0.85f;
param_340 = 1f;
param_341 = _e1013;
let _e1015 = slDn_f((&param_339), (&param_340), (&param_341));
param_342 = 0.3f;
param_343 = 0.6f;
param_344 = _e1009;
let _e1017 = slUp_f((&param_342), (&param_343), (&param_344));
let _e1021 = (_e974 * _e977);
param_345 = (_e835 - 0.012f);
param_346 = _e994;
let _e1023 = slHill_f((&param_345), (&param_346));
let _e1030 = (_e1021 * ((0.4f + clamp(((_e997 - _e1023) * 16f), -0.3f, 0.6f)) + (1.4f * (((_e1014 * _e1015) * _e1017) * step(_e996, 1.5f)))));
phi_7347_ = _e1030;
if ((_e894 > 0f) && (_e994 < 2i)) {
let _e1041 = vec2<f32>((((_e835 * 5f) + (_e996 * 3f)) - (0.5f * _e1002)), ((_e1002 * 7f) + _e835));
param_347 = _e1041;
let _e1042 = slN2_f((&param_347));
let _e1043 = (_e1041 * 5.3f);
param_348 = _e1043;
let _e1044 = noise_f((&param_348));
let _e1046 = (_e1042 + (0.4f * _e1044));
param_349 = (_e1041 + vec2<f32>(0.22f, -0.12f));
let _e1048 = slN2_f((&param_349));
param_350 = (_e1043 + vec2<f32>(0.5f, -0.3f));
let _e1051 = noise_f((&param_350));
let _e1053 = ((_e1046 - _e1048) - (0.4f * _e1051));
param_351 = _e835;
param_352 = _e994;
let _e1055 = slHill_f((&param_351), (&param_352));
param_353 = (_e835 - 0.02f);
param_354 = _e994;
let _e1057 = slHill_f((&param_353), (&param_354));
let _e1060 = ((_e1053 * 2.6f) + ((_e1055 - _e1057) * 9f));
let _e1061 = (*p_6)[1u];
let _e1062 = slHz;
param_355 = 0.02f;
param_356 = 0.1f;
param_357 = (((((_e1061 - _e1062) - 0.09f) + (0.25f * (_e1046 - 0.7f))) + (0.04f * _e996)) + (0.14f * _e827));
let _e1072 = slUp_f((&param_355), (&param_356), (&param_357));
let _e1073 = abs(_e1053);
param_358 = -0.75f;
param_359 = -0.3f;
param_360 = ((_e1073 * -2.2f) - (0.12f * _e1060));
let _e1078 = slUp_f((&param_358), (&param_359), (&param_360));
param_361 = -0.5f;
param_362 = 0.6f;
param_363 = _e1060;
let _e1082 = slUp_f((&param_361), (&param_362), (&param_363));
let _e1087 = slMn;
param_364 = -0.6f;
param_365 = 0.7f;
param_366 = _e1060;
let _e1090 = slUp_f((&param_364), (&param_365), (&param_366));
phi_7347_ = mix(_e1030, mix(((_e1021 * mix(0.5f, 0.2f, _e827)) * (0.35f + (0.7f * _e1082))), (((_e977 * 1.4f) + (_e1087 * 0.06f)) * (0.25f + (0.85f * _e1090))), vec3((_e1072 * _e1078))), vec3(_e894));
}
let _e1099 = phi_7347_;
let _e1103 = given.uSpace;
let _e1112 = given.uTravel;
let _e1117 = (*p_6)[1u];
param_367 = vec2<f32>((((_e835 * 3f) + (_e1112 * 0.012f)) + (_e996 * 7f)), (_e1117 * 14f));
let _e1120 = noise_f((&param_367));
param_368 = 0.03f;
param_369 = 0.11f;
param_370 = ((_e1002 + (0.05f * _e1120)) + (0.05f * _e832));
let _e1125 = slUp_f((&param_368), (&param_369), (&param_370));
let _e1127 = given.uDrone;
phi_7353_ = mix(_e992, mix(mix(_e1099, _e951, vec3(((0.16f + (0.22f * _e996)) + (0.12f * _e1103)))), ((_e951 * 1.4f) * _e937), vec3((_e1125 * (0.45f + (0.35f * _e1127))))), vec3(_e1000));
continue;
} else {
break;
}
continuing {
let _e1136 = phi_7353_;
phi_7290_ = _e1136;
phi_7284_ = (_e994 - 1i);
}
}
let _e2492 = local_25;
phi_7291_ = _e2492;
if (_e980 > 0f) {
let _e1140 = (0.3f / max(_e980, 0.01f));
let _e1142 = log((_e1140 + 0.2f));
let _e1144 = vec2<f32>((_e835 * _e1140), _e1140);
param_371 = (_e1144 * vec2<f32>(2.5f, 6f));
let _e1146 = noise_f((&param_371));
param_372 = (_e1144 * vec2<f32>(9f, 26f));
let _e1149 = noise_f((&param_372));
let _e1151 = ((0.6f * _e1146) + (0.25f * _e1149));
let _e1154 = given.uOwn[5i];
param_373 = 0f;
param_374 = 0.3f;
param_375 = _e980;
let _e1163 = slDn_f((&param_373), (&param_374), (&param_375));
if (_e1154 > 0f) {
phi_7285_ = (0.62f + (2.5f * _e1154));
} else {
phi_7285_ = (0.62f + (0.45f * _e1154));
}
let _e1174 = phi_7285_;
param_376 = ((_e1144 * vec2<f32>(1.3f, 4f)) + vec2<f32>(3.7f, 3.7f));
let _e1186 = slN2_f((&param_376));
let _e1191 = min(((((abs((_e835 - (((0.5f - (2.6f * _e980)) + ((1.6f * _e980) * _e980)) + ((0.05f * sin((_e980 * 24f))) * _e1163)))) - (_e980 * _e1174)) - 0.008f) / _e980) + ((_e1151 - 0.42f) * 0.6f)), ((((0.78f - (0.2f * _e1154)) - _e1186) - (0.2f * _e1151)) * 1.2f));
let _e1192 = slPx;
let _e1195 = slPx;
param_377 = ((-2f * _e1192) / _e980);
param_378 = ((2f * _e1195) / _e980);
param_379 = _e1191;
let _e1198 = slDn_f((&param_377), (&param_378), (&param_379));
param_380 = 0f;
param_381 = 0.25f;
param_382 = _e1191;
let _e1203 = slUp_f((&param_380), (&param_381), (&param_382));
param_383 = ((_e1144 * vec2<f32>(1.6f, 4f)) + vec2<f32>(8f, 8f));
let _e1209 = noise_f((&param_383));
param_384 = 0.5f;
param_385 = 0.7f;
param_386 = _e1209;
let _e1210 = slUp_f((&param_384), (&param_385), (&param_386));
let _e1219 = given.uTravel;
param_387 = vec2<f32>(((_e835 * 11f) / (0.25f + _e980)), ((_e1142 * 62f) - (_e1219 * 0.5f)));
let _e1223 = slGo_f((&param_387));
let _e1224 = (_e1223 - 0.5f);
param_388 = vec2<f32>((_e835 * 34f), ((_e1142 * 130f) + (_e1219 * 0.7f)));
let _e1230 = slGo_f((&param_388));
let _e1231 = (_e1230 - 0.5f);
param_389 = -0.12f;
param_390 = 0.3f;
param_391 = (_e1224 + (0.8f * _e1231));
let _e1234 = slUp_f((&param_389), (&param_390), (&param_391));
let _e1235 = slLow;
let _e1236 = slTop;
param_392 = 0f;
param_393 = 0.5f;
param_394 = (_e980 + (0.1f * _e1224));
let _e1239 = slUp_f((&param_392), (&param_393), (&param_394));
let _e1242 = slMn;
let _e1243 = slMp[0u];
let _e1245 = abs((_e835 - _e1243));
param_395 = 0.04f;
param_396 = 0.2f;
param_397 = (_e980 + (0.05f * _e1224));
let _e1255 = slUp_f((&param_395), (&param_396), (&param_397));
let _e1258 = slMn;
let _e1259 = slMp[0u];
param_398 = (((_e835 - _e1259) + (_e1224 * 0.06f)) / (0.014f + (0.13f * _e980)));
let _e1266 = slBell_f((&param_398));
let _e1270 = given.uPad;
let _e1275 = (*p_6)[1u];
let _e1276 = (_e857 - _e1275);
let _e1278 = ((_e855 - _e857) + 0.0275f);
let _e1282 = ((_e981 - (0.034f * _e1224)) - (0.01f * _e1231));
let _e1284 = ((_e1282 - 0.156f) * 13.69863f);
let _e1286 = clamp(floor(_e1284), 0f, 5f);
param_399 = -0.02f;
param_400 = 0.02f;
param_401 = _e1276;
let _e1287 = slUp_f((&param_399), (&param_400), (&param_401));
let _e1288 = (_e1276 - _e1278);
let _e1289 = abs(_e1288);
param_402 = 0.2f;
param_403 = 0.5f;
param_404 = abs(((_e1284 - _e1286) - 0.48f));
let _e1293 = slDn_f((&param_402), (&param_403), (&param_404));
let _e1299 = given.uTone;
param_405 = _e1286;
let _e1307 = slLamp_f((&param_405));
let _e1312 = given.uHits;
param_406 = ((_e1282 - 0.1f) * 20f);
let _e1317 = slBell_f((&param_406));
param_407 = 0.004f;
param_408 = 0.009f;
param_409 = (abs((fract((((_e913 - _e1282) * 9.523809f) + 0.5f)) - 0.5f)) * 0.105f);
let _e1335 = slDn_f((&param_407), (&param_408), (&param_409));
param_410 = (_e1278 * 0.5f);
param_411 = _e1278;
param_412 = _e1276;
let _e1337 = slDn_f((&param_410), (&param_411), (&param_412));
param_413 = 0.006f;
param_414 = 0.016f;
param_415 = abs((_e1288 + 0.035f));
let _e1341 = slDn_f((&param_413), (&param_414), (&param_415));
param_416 = 0f;
param_417 = 0.012f;
param_418 = _e980;
let _e1354 = slUp_f((&param_416), (&param_417), (&param_418));
let _e1357 = local_19;
phi_7291_ = mix(_e1357, mix(mix(((((_e974 * _e977) * (0.45f + (0.5f * _e1151))) * (0.4f + (0.6f * _e1203))) * (1f - (0.5f * _e1210))), ((((((mix(_e1235, _e1236, vec3(_e1239)) + (_e1242 * (0.012f + (0.02f * exp((_e1245 * -4f)))))) * mix(0.35f, 1f, _e1255)) + (((_e1258 * _e1266) * _e1234) * (0.5f + (0.6f * _e1270)))) + ((((((_e965 * _e1293) * exp((-(max((_e1289 - 0.012f), 0f)) * (19f - (8f * _e1299))))) * _e1287) * _e1234) * _e1307) * 1.1f)) + (((((((_e969 * _e1312) * _e916) * _e1317) * exp((_e1289 * -9f))) * _e1287) * _e1234) * 1.3f)) * (1f - ((0.5f * _e1287) * max((_e1335 * _e1337), _e1341)))), vec3(_e1198)), _e951, vec3((exp((_e980 * -13f)) * 0.8f))), vec3(_e1354));
}
let _e1360 = phi_7291_;
let _e1361 = (*p_6);
let _e1362 = slFr;
let _e1364 = slHz;
let _e1367 = (_e1361 - vec2<f32>(mix(0.16f, 0.43f, _e1362), (_e1364 + 0.012f)));
fq = _e1367;
let _e1368 = (_e974 * _e977);
param_419 = _e1367;
param_420 = vec2<f32>(0f, 0f);
param_421 = vec2<f32>(0.017f, 0.008f);
let _e1370 = slBox_f((&param_419), (&param_420), (&param_421));
param_422 = _e1370;
let _e1371 = slIn_f((&param_422));
let _e1378 = fq[0u];
let _e1382 = fq[1u];
let _e1385 = fq[1u];
param_423 = max((((abs(_e1378) * 0.75f) + _e1382) - 0.022f), (0.006f - _e1385));
let _e1388 = slIn_f((&param_423));
param_424 = _e1367;
param_425 = vec2<f32>(0.005f, 0f);
param_426 = vec2<f32>(0.0028f, 0.003f);
let _e1392 = slBox_f((&param_424), (&param_425), (&param_426));
param_427 = _e1392;
let _e1393 = slIn_f((&param_427));
let _e1396 = given.uMic;
let _e1400 = length(_e1367);
phi_7293_ = (mix(mix(_e1360, (_e1368 * 0.5f), vec3(_e1371)), (mix((_e974 * 0.3f), vec3<f32>(2f, 2f, 2f), _e953) * _e977), vec3(_e1388)) + (((_e965 * 1.4f) * _e1393) + ((_e965 * (0.1f + (0.5f * _e1396))) * exp((_e1400 * -60f)))));
phi_7292_ = 1i;
loop {
let _e1408 = phi_7293_;
let _e1410 = phi_7292_;
local_20 = _e1408;
if (_e1410 < 7i) {
let _e1412 = f32(_e1410);
let _e1413 = (*p_6);
param_428 = _e1412;
let _e1416 = slH_f((&param_428));
let _e1419 = slFr;
let _e1422 = slHz;
param_429 = (_e1412 + 20f);
let _e1425 = slH_f((&param_429));
let _e1429 = (_e1413 - vec2<f32>((((-0.75f + (0.25f * _e1412)) + (0.1f * _e1416)) * mix(0.35f, 1f, _e1419)), ((_e1422 + 0.02f) + (0.05f * _e1425))));
let _e1430 = dot(_e1429, _e1429);
let _e1440 = given.uKeys;
local_26 = (_e1408 + ((vec3<f32>(1f, 0.6f, 0.25f) * (exp((_e1430 * -160000f)) + (0.1f * exp((_e1430 * -6000f))))) * (0.15f + (1.6f * _e1440))));
continue;
} else {
break;
}
continuing {
let _e2495 = local_26;
phi_7293_ = _e2495;
phi_7292_ = (_e1410 + 1i);
}
}
let _e1448 = given.uTravel;
let _e1449 = (_e1448 * 0.02f);
let _e1451 = (*p_6)[1u];
param_430 = vec2<f32>(((_e835 * 2.2f) + _e1449), (_e1451 * 11f));
let _e1454 = slN2_f((&param_430));
let _e1455 = (*p_6)[1u];
let _e1456 = slHz;
let _e1462 = given.uLow;
let _e1466 = given.uDrone;
param_431 = (((((_e1455 - _e1456) + 0.035f) - (0.06f * _e832)) - (0.03f * _e1462)) / ((0.04f + (0.04f * _e1466)) + (0.06f * _e833)));
let _e1472 = slBell_f((&param_431));
param_432 = 0.3f;
param_433 = 0.75f;
param_434 = (_e1454 + (0.2f * _e832));
let _e1475 = slUp_f((&param_432), (&param_433), (&param_434));
let _e1477 = (0.5f * _e1466);
let _e1484 = slMn;
let _e1490 = given.uEnergy;
let _e1496 = local_20;
let _e1497 = mix(_e1496, ((((_e951 * 1.5f) + (_e1484 * 0.03f)) * _e937) + ((_e928 * 0.1f) * _e1490)), vec3(clamp(((_e1472 * _e1475) * clamp(((0.5f + _e1477) + (0.4f * _e832)), 0f, 1f)), 0f, 1f)));
let _e1498 = (*p_6)[1u];
let _e1500 = (_e1498 < (_e855 + 0.01f));
phi_2478_ = _e1500;
if _e1500 {
let _e1501 = (*p_6)[1u];
phi_2478_ = (_e1501 > (_e856 - 0.245f));
}
let _e1505 = phi_2478_;
phi_7319_ = _e1497;
if _e1505 {
let _e1506 = (_e855 - _e857);
let _e1507 = (*p_6)[1u];
let _e1511 = clamp(((_e855 - _e1507) / max(_e1506, 0.01f)), 0f, 1f);
let _e1517 = abs(((fract(((_e835 * 9.523809f) + 0.5f)) - 0.5f) * 0.105f));
let _e1520 = (_e1517 - (0.008f + (0.012f * _e1511)));
let _e1534 = (*p_6)[1u];
let _e1542 = (*p_6)[1u];
let _e1544 = (*p_6)[1u];
let _e1546 = (_e835 * 12f);
param_435 = _e1546;
let _e1547 = slN1_f((&param_435));
let _e1552 = (*p_6)[1u];
let _e1556 = (*p_6)[1u];
let _e1559 = (*p_6)[1u];
let _e1561 = max((_e1556 - _e855), ((_e855 - 0.0195f) - _e1559));
let _e1563 = (*p_6)[1u];
let _e1574 = ((abs(((((_e855 - 0.0035f) - _e1563) * 80f) - (abs((fract((_e835 * 47.61905f)) - 0.5f)) * 2f))) * 0.0075f) - 0.0011f);
let _e1575 = (abs(((_e1552 - _e855) + 0.0105f)) > 0.0062f);
if _e1575 {
phi_7294_ = _e1561;
} else {
phi_7294_ = max(_e1561, _e1574);
}
let _e1578 = phi_7294_;
let _e1579 = min(max(min(min((abs(_e1520) - 0.0023f), max((((abs((abs(((_e1511 * 2f) - 1f)) - (_e1517 * 50f))) * _e1506) * 0.4f) - 0.0012f), _e1520)), max((abs(((_e1534 - _e855) + (0.5f * _e1506))) - 0.0016f), _e1520)), max((_e1542 - _e855), ((_e857 - _e1544) - (0.006f * _e1547)))), _e1578);
let _e1580 = slLow;
let _e1582 = ((_e1580 * 0.06f) + vec3<f32>(0.0008f, 0.0012f, 0.002f));
let _e1585 = given.uOwn[6i];
phi_7307_ = _e1582;
phi_7298_ = _e1579;
if (_e1585 < 0f) {
let _e1591 = (abs((fract((_e835 * 4.7619047f)) - 0.5f)) * 0.21f);
let _e1597 = max((_e855 - 0.114f), ((_e857 + (0.3f * _e1506)) - 0.02f));
let _e1598 = (*p_6)[1u];
if (_e1598 > _e1597) {
let _e1600 = (*p_6)[1u];
phi_7295_ = (length(vec2<f32>(_e1591, (((_e1600 - _e1597) * 0.084f) / max(((_e855 - 0.03f) - _e1597), 0.01f)))) - 0.084f);
} else {
phi_7295_ = (_e1591 - 0.084f);
}
let _e1611 = phi_7295_;
let _e1612 = (*p_6)[1u];
let _e1615 = (*p_6)[1u];
param_436 = _e1546;
let _e1617 = slN1_f((&param_436));
let _e1624 = clamp(-(_e1585), 0f, 1f);
let _e1626 = (*p_6);
bq = (_e1626 * vec2<f32>(120f, 260f));
let _e1629 = bq[1u];
let _e1630 = floor(_e1629);
let _e1637 = bq[0u];
bq[0u] = (_e1637 + (0.5f * (_e1630 - (floor((_e1630 / 2f)) * 2f))));
let _e1639 = bq;
param_437 = floor(_e1639);
let _e1641 = hash21_f((&param_437));
let _e1644 = (*p_6);
param_438 = (_e1644 * vec2<f32>(14f, 30f));
let _e1646 = noise_f((&param_438));
param_439 = 0.002f;
param_440 = 0.012f;
param_441 = _e1611;
let _e1649 = slDn_f((&param_439), (&param_440), (&param_441));
param_442 = -0.004f;
param_443 = 0f;
param_444 = _e1611;
let _e1650 = slUp_f((&param_442), (&param_443), (&param_444));
let _e1651 = (_e1649 * _e1650);
param_445 = -0.05f;
param_446 = 0.05f;
param_447 = (_e1591 - 0.05f);
let _e1654 = slUp_f((&param_445), (&param_446), (&param_447));
let _e1660 = slMn;
phi_7307_ = mix(_e1582, (((_e1368 * ((0.6f + (0.5f * _e1641)) + (0.6f * _e1646))) * ((0.35f + (0.4f * _e1654)) + (0.5f * _e1651))) + ((_e1660 * 0.012f) * _e1651)), vec3(_e1624));
phi_7298_ = mix(_e1579, max(max(((_e1612 - _e855) - 0.003f), ((_e857 - _e1615) - (0.006f * _e1617))), -(_e1611)), _e1624);
}
let _e1667 = phi_7307_;
let _e1669 = phi_7298_;
phi_7309_ = _e1669;
if (_e1585 > 0f) {
let _e1675 = (abs((fract((_e835 * 1.6666666f)) - 0.5f)) * 0.6f);
let _e1682 = (*p_6)[1u];
let _e1685 = (*p_6)[1u];
if _e1575 {
phi_7299_ = _e1561;
} else {
phi_7299_ = max(_e1561, _e1574);
}
let _e1690 = phi_7299_;
phi_7309_ = mix(_e1669, min(max(max((abs(((_e1675 + -0.28800002f) + (0.006f * _e1511))) - 0.012f), (_e1682 - _e855)), (_e857 - _e1685)), _e1690), clamp(_e1585, 0f, 1f));
}
let _e1695 = phi_7309_;
param_448 = _e1695;
let _e1696 = slIn_f((&param_448));
let _e1699 = slMn;
let _e1701 = (*p_6)[1u];
param_449 = (abs(((_e1701 - _e855) + 0.001f)) - 0.0012f);
let _e1706 = slIn_f((&param_449));
phi_7319_ = (mix(_e1497, _e1667, vec3(_e1696)) + ((_e1699 * 0.09f) * _e1706));
}
let _e1710 = phi_7319_;
phi_7321_ = _e1710;
if ((_e981 > -0.03f) && (_e981 < 0.63f)) {
let _e1714 = (*p_6)[1u];
param_450 = _e981;
param_451 = (_e1714 - _e855);
let _e1716 = slTrain_f((&param_450), (&param_451));
tr = _e1716;
let _e1718 = tr[2u];
param_452 = _e1718;
let _e1719 = slLamp_f((&param_452));
let _e1720 = slLow;
let _e1724 = tr[0u];
param_453 = _e1724;
let _e1725 = slIn_f((&param_453));
let _e1728 = slMn;
let _e1730 = tr[0u];
param_454 = (abs((_e1730 + 0.0012f)) - 0.0008f);
let _e1734 = slIn_f((&param_454));
let _e1736 = (*p_6)[1u];
param_455 = 0.028f;
param_456 = 0.042f;
param_457 = (_e1736 - _e855);
let _e1738 = slUp_f((&param_455), (&param_456), (&param_457));
let _e1741 = (*p_6)[1u];
param_458 = 0.02f;
param_459 = 0.034f;
param_460 = (_e1741 - _e855);
let _e1743 = slUp_f((&param_458), (&param_459), (&param_460));
let _e1751 = tr[1u];
param_461 = _e1751;
let _e1752 = slIn_f((&param_461));
let _e1757 = tr[1u];
let _e1758 = max(_e1757, 0f);
let _e1765 = given.uHits;
let _e1769 = (*p_6)[1u];
param_462 = vec2<f32>(_e981, (_e1769 - _e855));
param_463 = vec2<f32>(0.1f, 0.026f);
param_464 = vec2<f32>(0.006f, 0.006f);
let _e1772 = slBox_f((&param_462), (&param_463), (&param_464));
param_465 = _e1772;
let _e1773 = slIn_f((&param_465));
phi_7321_ = ((mix((mix(_e1710, (vec3<f32>(0.002f, 0.0024f, 0.003f) + (_e1720 * 0.03f)), vec3(_e1725)) + (((_e1728 * 0.12f) * _e1734) * _e1738)), (mix(_e965, vec3<f32>(1f, 0.7f, 0.3f), vec3((0.4f * _e1743))) * (0.4f + (1.2f * _e1719))), vec3(_e1752)) + (((_e965 * _e1719) * 0.1f) * exp((_e1758 * -75f)))) + ((vec3<f32>(1f, 0.3f, 0.07f) * (0.06f + (1.7f * _e1765))) * _e1773));
}
let _e1777 = phi_7321_;
let _e1778 = (_e981 - 0.018f);
phi_7323_ = _e1777;
if (_e1778 > -0.04f) {
let _e1780 = max(_e1778, 0.0005f);
let _e1800 = given.uLevel;
let _e1806 = (*p_6)[1u];
let _e1808 = ((_e1806 - ((((_e855 + 0.05f) + (0.07f * (1f - exp((_e1780 * -7f))))) + (0.05f * _e1780)) + (0.012f * sin(((_e1780 * 7f) - (_e1448 * 0.12f)))))) / ((0.012f + (0.088f * sqrt(_e1780))) * ((0.75f + (0.35f * _e1800)) + (0.45f * _e832))));
phi_7325_ = _e1777;
if (abs(_e1808) < 2f) {
let _e1811 = (*p_6);
param_466 = ((_e1811 * vec2<f32>(7f, 9.5f)) + vec2<f32>(_e1449, (_e1448 * -0.03f)));
param_467 = clamp((_e1780 * 1.2f), 0f, 1f);
param_468 = 0.015f;
param_469 = vec2<f32>(-0.5f, 0.85f);
let _e1819 = slLit_f((&param_466), (&param_467), (&param_468), (&param_469));
h_2 = _e1819;
let _e1826 = h_2[0u];
param_470 = 0.76f;
param_471 = 0.99f;
param_472 = _e912;
let _e1833 = slUp_f((&param_470), (&param_471), (&param_472));
let _e1837 = h_2[1u];
let _e1842 = clamp(((0.42f + (2.2f * _e1837)) + (0.32f * _e1808)), 0f, 1f);
let _e1843 = h_2[1u];
let _e1848 = clamp(((0.55f - (1.6f * _e1843)) - (0.4f * _e1808)), 0f, 1f);
let _e1849 = slMn;
let _e1851 = slLow;
let _e1858 = slDw;
param_473 = clamp((((_e981 - 0.15599999f) * 13.69863f) - 0.5f), 0f, 5f);
let _e1866 = slLamp_f((&param_473));
param_474 = 0.06f;
param_475 = 0.24f;
param_476 = _e1778;
let _e1867 = slUp_f((&param_474), (&param_475), (&param_476));
param_477 = 0.5f;
param_478 = 0.75f;
param_479 = _e1778;
let _e1869 = slDn_f((&param_477), (&param_478), (&param_479));
let _e1876 = (*p_6)[1u];
let _e1879 = max(((_e1876 - _e855) - 0.045f), 0f);
param_480 = ((_e981 - 0.088f) * 8.333334f);
let _e1887 = slBell_f((&param_480));
let _e1890 = given.uHits;
let _e1898 = given.uTone;
param_481 = 0f;
param_482 = mix(0.9f, 0.45f, _e1898);
param_483 = ((((1f - ((_e1808 * _e1808) * select(1f, 1.4f, (_e1808 < 0f)))) + ((_e1826 - 0.42f) * (1.8f + _e1780))) - (0.35f * _e1780)) - (1.8f * _e1833));
let _e1900 = slUp_f((&param_481), (&param_482), (&param_483));
param_484 = -0.02f;
param_485 = 0.012f;
param_486 = _e1778;
let _e1904 = slUp_f((&param_484), (&param_485), (&param_486));
param_487 = 0f;
param_488 = 0.03f;
param_489 = _e912;
let _e1906 = slUp_f((&param_487), (&param_488), (&param_489));
phi_7325_ = mix(_e1777, ((((((_e1849 * 0.3f) + (_e1851 * 0.5f)) * (0.1f + ((1.25f * _e1842) * _e1842))) + ((vec3<f32>(0.4f, 0.25f, 0.18f) * _e1858) * _e1842)) + (((((_e965 * _e1867) * _e1869) * _e1866) * (0.04f + ((0.85f * _e1848) * _e1848))) * exp((_e1879 * -11f)))) + (((_e969 * _e1887) * (0.03f + (1.4f * _e1890))) * (0.15f + _e1848))), vec3((((_e1900 * exp((_e1780 * -0.55f))) * _e1904) * _e1906)));
}
let _e1911 = phi_7325_;
phi_7324_ = _e1911;
phi_7322_ = 0i;
loop {
let _e1913 = phi_7324_;
let _e1915 = phi_7322_;
local_28 = _e1913;
if (_e1915 < 9i) {
let _e1917 = f32(_e1915);
let _e1919 = given.uTime;
param_490 = (_e1917 + 3f);
let _e1924 = slH_f((&param_490));
let _e1926 = fract(((_e1919 * (0.16f + (0.02f * _e1917))) + _e1924));
let _e1928 = (*p_6)[1u];
param_491 = _e1917;
let _e1933 = slH_f((&param_491));
param_492 = (_e1917 + 9f);
let _e1935 = slH_f((&param_492));
let _e1945 = ((vec2<f32>((0.018f - _e981), ((_e1928 - _e855) - 0.05f)) - ((vec2<f32>(-0.2f, 0.1f) * _e1926) * (vec2<f32>(_e1933, _e1935) + vec2<f32>(0.4f, 0.4f)))) - vec2((0.012f * sin(((_e1926 * 9f) + _e1917)))));
let _e1949 = given.uTexture;
let _e1951 = dot(_e1945, _e1945);
param_493 = 0f;
param_494 = 0.1f;
param_495 = _e1926;
let _e1958 = slUp_f((&param_493), (&param_494), (&param_495));
local_27 = (_e1913 + ((((((_e965 * 4f) * _e916) * _e1949) * exp((_e1951 * -150000f))) * (1f - _e1926)) * _e1958));
continue;
} else {
break;
}
continuing {
let _e2510 = local_27;
phi_7324_ = _e2510;
phi_7322_ = (_e1915 + 1i);
}
}
let _e2514 = local_28;
phi_7323_ = _e2514;
}
let _e1963 = phi_7323_;
let _e1966 = given.uOwn[6i];
phi_7326_ = _e1963;
if (_e1966 > 0f) {
let _e1970 = (fract((_e835 * 1.6666666f)) - 0.5f);
let _e1971 = (_e1970 * 0.6f);
let _e1974 = ((0.13f + (0.05f * _e851)) * _e1966);
let _e1975 = (*p_6)[1u];
let _e1976 = (_e1975 - _e855);
let _e1980 = (_e1974 * (1f - ((_e1971 * _e1971) * 11.560694f)));
let _e1981 = (0.022f * _e1966);
let _e1984 = (((_e1970 * 1.2f) * _e1974) * 11.560694f);
let _e1987 = inverseSqrt((1f + (_e1984 * _e1984)));
let _e1988 = (_e1976 - _e1980);
let _e1997 = (_e1970 * 20.000002f);
let _e2030 = slLow;
param_496 = min(min(min(((min(abs(_e1988), abs(((_e1976 - (_e1980 * 0.97f)) + _e1981))) * _e1987) - 0.0024f), max(((abs((fract((_e1997 + 0.5f)) - 0.5f)) * 0.03f) - 0.0011f), max(_e1988, -(_e1976)))), max(max(((abs(((abs((fract(_e1997) - 0.5f)) * 2f) - clamp(((_e1980 - _e1976) / max(_e1981, 0.003f)), 0f, 1f))) * 0.012f) - 0.0009f), _e1988), ((_e1980 - _e1981) - _e1976))), max((abs((_e1976 - 0.011f)) - 0.0011f), 0f));
let _e2033 = slIn_f((&param_496));
param_497 = 0f;
param_498 = 0.15f;
param_499 = _e1966;
let _e2034 = slUp_f((&param_497), (&param_498), (&param_499));
let _e2038 = slMn;
param_500 = ((abs((_e1988 - 0.0016f)) * _e1987) - 0.0009f);
let _e2044 = slIn_f((&param_500));
param_501 = 0f;
param_502 = 0.15f;
param_503 = _e1966;
let _e2046 = slUp_f((&param_501), (&param_502), (&param_503));
phi_7326_ = (mix(_e1963, ((_e2030 * 0.05f) + vec3<f32>(0.001f, 0.0014f, 0.002f)), vec3((_e2033 * _e2034))) + (((_e2038 * 0.06f) * _e2044) * _e2046));
}
let _e2050 = phi_7326_;
let _e2051 = (*p_6);
let _e2052 = slFr;
let _e2055 = (_e2051 - vec2<f32>(mix(0.2f, 0.54f, _e2052), _e855));
param_504 = _e2055;
param_505 = vec2<f32>(0f, 0.03f);
param_506 = vec2<f32>(0.0014f, 0.03f);
let _e2056 = slBox_f((&param_504), (&param_505), (&param_506));
param_507 = _e2056;
let _e2057 = slIn_f((&param_507));
let _e2061 = length((_e2055 - vec2<f32>(0f, 0.058f)));
param_508 = (_e2061 - 0.004f);
let _e2063 = slIn_f((&param_508));
let _e2065 = given.uHits;
let _e2081 = (*p_6)[1u];
param_509 = vec2<f32>(((_e835 * 1.7f) - (_e1448 * 0.016f)), ((_e2081 * 13f) + 5f));
let _e2085 = slN2_f((&param_509));
let _e2086 = (*p_6)[1u];
param_510 = ((((_e2086 - _e857) + 0.02f) - (0.03f * _e832)) / ((0.028f + (0.03f * _e1466)) + (0.04f * _e833)));
let _e2096 = slBell_f((&param_510));
param_511 = 0.45f;
param_512 = 0.85f;
param_513 = ((_e2085 + (0.15f * _e832)) + (0.1f * _e1466));
let _e2101 = slUp_f((&param_511), (&param_512), (&param_513));
let _e2109 = slMn;
let _e2117 = mix((mix(_e2050, vec3<f32>(0.002f, 0.002f, 0.002f), vec3(_e2057)) + (_e969 * ((_e2063 * (0.25f + (1.6f * _e2065))) + ((0.01f + (0.35f * _e2065)) * exp((_e2061 * -40f)))))), (((_e951 * 1.2f) + (_e2109 * 0.02f)) + ((_e928 * 0.06f) * _e1490)), vec3(clamp(((_e2096 * _e2101) * clamp(((0.35f + _e1477) + (0.6f * _e832)), 0f, 1f)), 0f, 1f)));
let _e2119 = given.uCue;
phi_7330_ = _e2117;
if (_e2119 > 0.003f) {
let _e2121 = (1f - _e2119);
let _e2122 = (*p_6);
let _e2123 = slFr;
let _e2125 = slHw;
let _e2127 = slHw;
let _e2133 = (_e2122 - vec2<f32>(mix((0.1f * _e2123), clamp(_e913, (-0.65f * _e2125), (0.65f * _e2127)), _e916), (_e855 + 0.05f)));
let _e2136 = length(_e2133);
let _e2141 = (_e2117 + (((_e965 * 0.5f) * _e2119) * exp((_e2136 * -11f))));
let _e2149 = ((_e2133 - vec2<f32>(0f, (0.03f + (0.26f * _e2121)))) / vec2((0.07f + (0.45f * _e2121))));
q_7 = _e2149;
let _e2150 = dot(_e2149, _e2149);
phi_7331_ = _e2141;
if (_e2150 < 4f) {
param_514 = ((_e2149 * 1.7f) + vec2<f32>(3f, (_e2119 - 1f)));
param_515 = 0.6f;
param_516 = 0.03f;
param_517 = vec2<f32>(-0.5f, 0.85f);
let _e2156 = slLit_f((&param_514), (&param_515), (&param_516), (&param_517));
h_3 = _e2156;
let _e2158 = h_3[1u];
let _e2164 = clamp(((0.45f + (2.2f * _e2158)) + (0.25f * dot(_e2149, vec2<f32>(-0.5f, 0.85f)))), 0f, 1f);
let _e2165 = slMn;
let _e2167 = slLow;
param_518 = -0.6f;
param_519 = 0.3f;
let _e2178 = q_7[1u];
param_520 = _e2178;
let _e2179 = slDn_f((&param_518), (&param_519), (&param_520));
let _e2185 = h_3[0u];
param_521 = 0f;
param_522 = 1f;
param_523 = ((1f - (_e2150 * 0.8f)) + ((_e2185 - 0.42f) * 2f));
let _e2189 = slUp_f((&param_521), (&param_522), (&param_523));
phi_7331_ = mix(_e2141, ((((_e2165 * 0.3f) + (_e2167 * 0.5f)) * (0.12f + ((1.2f * _e2164) * _e2164))) + (((_e965 * 0.16f) * (1f - _e2164)) * _e2179)), vec3((((_e2189 * clamp((_e2119 * 1.6f), 0f, 1f)) * clamp((_e2121 * 5f), 0f, 1f)) * 0.85f)));
}
let _e2200 = phi_7331_;
phi_7330_ = _e2200;
}
let _e2202 = phi_7330_;
let _e2203 = slHw;
let _e2207 = ((_e835 - min(_e2203, 0.95f)) - (0.75f * _e966));
let _e2208 = slFr;
param_524 = -1f;
param_525 = 0.1f;
param_526 = (_e2207 / mix(0.5f, 1f, _e2208));
let _e2211 = slUp_f((&param_524), (&param_525), (&param_526));
param_527 = (_e835 * 4f);
let _e2215 = slN1_f((&param_527));
let _e2217 = ((-0.5f + (0.2f * _e2211)) + (0.02f * _e2215));
phi_7328_ = _e2217;
phi_7327_ = 0i;
loop {
let _e2219 = phi_7328_;
let _e2221 = phi_7327_;
local_21 = _e2219;
if (_e2221 < 2i) {
let _e2223 = f32(_e2221);
let _e2227 = (*p_6)[1u];
let _e2234 = given.uTime;
let _e2243 = ((_e835 * (80f + (50f * _e2223))) + (((_e2227 - _e2217) * (12f + (8f * _e2223))) * sin(((_e835 * 7f) + (0.6f * sin(((_e2234 * 0.3f) + (_e835 * 3f))))))));
param_528 = (floor(_e2243) + (31f * _e2223));
let _e2247 = slH_f((&param_528));
local_29 = max(_e2219, (_e2217 + ((0.045f * _e2247) * max(0f, (1f - (2.4f * abs((fract(_e2243) - 0.5f))))))));
continue;
} else {
break;
}
continuing {
let _e2520 = local_29;
phi_7328_ = _e2520;
phi_7327_ = (_e2221 + 1i);
}
}
let _e2259 = (*p_6)[1u];
let _e2261 = local_21;
let _e2262 = (_e2261 - _e2259);
let _e2263 = max(_e2262, 0f);
let _e2266 = exp((_e2263 * -30f));
let _e2270 = (*p_6);
param_529 = (_e2270 * vec2<f32>(60f, 25f));
let _e2272 = noise_f((&param_529));
let _e2277 = slMn;
let _e2280 = given.uTexture;
let _e2283 = slMn;
let _e2287 = (*p_6);
param_530 = floor((_e2287 * 130f));
let _e2290 = hash21_f((&param_530));
let _e2293 = (*p_6);
param_531 = 0.1f;
param_532 = 0.3f;
param_533 = length((fract((_e2293 * 130f)) - vec2<f32>(0.5f, 0.5f)));
let _e2298 = slDn_f((&param_531), (&param_532), (&param_533));
let _e2303 = slPx;
let _e2306 = slPx;
param_534 = (_e2303 * -1.5f);
param_535 = (_e2306 * 1.5f);
param_536 = _e2262;
let _e2308 = slUp_f((&param_534), (&param_535), (&param_536));
let _e2310 = mix(_e2202, ((((_e1368 * (0.08f + (0.5f * _e2266))) * (0.5f + _e2272)) * mix(0.5f, 1f, _e827)) + ((((_e2277 * 0.03f) * _e2280) * _e2266) + ((((_e2283 * (0.05f + (0.25f * _e2280))) * step(0.97f, _e2290)) * _e2298) * _e2266))), vec3(_e2308));
phi_7337_ = _e2310;
if (_e2207 > -0.5f) {
let _e2312 = (*p_6)[1u];
let _e2314 = slFr;
let _e2317 = (vec2<f32>(_e2207, _e2312) / vec2(mix(0.6f, 1f, _e2314)));
q_8 = _e2317;
let _e2319 = q_8[1u];
let _e2326 = q_8[0u];
let _e2330 = q_8[1u];
let _e2333 = q_8[1u];
param_537 = (_e2317 * vec2<f32>(60f, 22f));
let _e2337 = noise_f((&param_537));
phi_7336_ = 1f;
phi_7335_ = (max(((abs((_e2326 - (-0.07f - (0.07f * sin(((_e2319 + 0.2f) * 4.2f)))))) - 0.017f) + (0.018f * _e2330)), (_e2333 - 0.4f)) + (0.004f * (_e2337 - 0.5f)));
phi_7333_ = 0f;
phi_7332_ = 0i;
loop {
let _e2342 = phi_7336_;
let _e2344 = phi_7335_;
let _e2346 = phi_7333_;
let _e2348 = phi_7332_;
local_22 = _e2346;
local_23 = _e2344;
local_24 = _e2342;
if (_e2348 < 6i) {
let _e2351 = table_0[_e2348];
u = (_e2317 - _e2351);
if (_e2348 == 3i) {
phi_7338_ = vec2<f32>(0.19f, 0.06f);
} else {
phi_7338_ = vec2<f32>(select(0.15f, 0.1f, (_e2348 == 4i)), 0.034f);
}
let _e2358 = phi_7338_;
rr = _e2358;
let _e2361 = table_0[_e2348][1u];
let _e2369 = table_0[_e2348][0u];
let _e2370 = ((-0.07f - (0.07f * sin(((_e2361 + 0.2f) * 4.2f)))) - _e2369);
let _e2372 = u[0u];
let _e2374 = clamp((_e2372 / _e2370), 0f, 1f);
let _e2376 = u[1u];
let _e2384 = u[0u];
let _e2385 = sign(_e2370);
let _e2389 = u[0u];
let _e2396 = u[0u];
let _e2398 = u[0u];
let _e2401 = rr[0u];
let _e2403 = u[1u];
u[1u] = (_e2403 + (((0.25f * _e2396) * _e2398) / _e2401));
let _e2406 = given.uTime;
let _e2412 = u[0u];
u[0u] = (_e2412 - (0.004f * sin(((_e2406 * 0.4f) + f32(_e2348)))));
let _e2414 = u[1u];
local_31 = min(_e2344, max(((abs(((_e2376 + 0.012f) + (0.03f * _e2374))) - 0.004f) - (0.004f * _e2374)), max(((_e2384 * _e2385) - abs(_e2370)), ((-(_e2389) * _e2385) - 0.05f))));
if (_e2414 < 0f) {
let _e2416 = u[1u];
u[1u] = (_e2416 * 1.9f);
}
let _e2418 = u;
let _e2423 = rr[1u];
let _e2424 = ((length((_e2418 / _e2358)) - 1f) * _e2423);
phi_7362_ = _e2342;
phi_7354_ = _e2346;
if (_e2424 < _e2342) {
let _e2426 = u[1u];
let _e2427 = rr[1u];
phi_7362_ = _e2424;
phi_7354_ = (_e2426 / _e2427);
}
let _e2430 = phi_7362_;
let _e2432 = phi_7354_;
local_30 = _e2430;
local_32 = _e2432;
continue;
} else {
break;
}
continuing {
let _e2525 = local_30;
phi_7336_ = _e2525;
let _e2528 = local_31;
phi_7335_ = _e2528;
let _e2531 = local_32;
phi_7333_ = _e2531;
phi_7332_ = (_e2348 + 1i);
}
}
param_538 = (_e2317 * vec2<f32>(46f, 40f));
let _e2435 = noise_f((&param_538));
param_539 = (_e2317 * vec2<f32>(150f, 70f));
let _e2438 = noise_f((&param_539));
let _e2440 = ((0.6f * _e2435) + (0.4f * _e2438));
let _e2442 = local_22;
let _e2444 = ((_e2442 + _e2440) - 0.5f);
let _e2445 = slPx;
let _e2448 = local_23;
param_540 = -(_e2445);
let _e2450 = slPx;
param_541 = _e2450;
param_542 = -(_e2448);
let _e2451 = slUp_f((&param_540), (&param_541), (&param_542));
param_543 = 0.1f;
param_544 = 1.2f;
param_545 = _e2444;
let _e2457 = slUp_f((&param_543), (&param_544), (&param_545));
param_546 = 0.1f;
param_547 = 0.7f;
param_548 = _e2444;
let _e2461 = slUp_f((&param_546), (&param_547), (&param_548));
let _e2465 = slPx;
let _e2468 = slPx;
let _e2471 = local_24;
param_549 = (_e2465 * -1.5f);
param_550 = (_e2468 * 1.5f);
param_551 = (-(_e2471) - ((_e2440 - 0.5f) * 0.036f));
let _e2476 = slUp_f((&param_549), (&param_550), (&param_551));
phi_7337_ = mix(mix(_e2310, vec3<f32>(0.0015f, 0.002f, 0.003f), vec3(_e2451)), mix((vec3<f32>(0.001f, 0.002f, 0.0025f) + (((_e977 * 0.1f) * (1f + _e893)) * _e2457)), (vec3<f32>(1.6f, 1.6f, 1.6f) * _e977), vec3((_e827 * _e2461))), vec3(_e2476));
}
let _e2480 = phi_7337_;
param_552 = (_e2480 * 1.3f);
let _e2482 = screenOf_f((&param_552));
return _e2482;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_553: f32;
var param_554: f32;
var param_555: f32;
var param_556: vec2<f32>;
var param_557: vec2<f32>;
var phi_7420_: vec3<f32>;
let _e587 = given.uRes[1u];
slPx = (1f / _e587);
let _e591 = given.uRes[0u];
slHw = ((0.5f * _e591) / _e587);
let _e594 = slHw;
param_553 = 0.5f;
param_554 = 1.4f;
param_555 = (2f * _e594);
let _e596 = slUp_f((&param_553), (&param_554), (&param_555));
slFr = _e596;
let _e598 = given.uVar;
if (_e598 < 0.5f) {
let _e600 = (*p_7);
param_556 = _e600;
let _e601 = slValley_f((&param_556));
phi_7420_ = _e601;
} else {
let _e602 = (*p_7);
param_557 = _e602;
let _e603 = slCutting_f((&param_557));
phi_7420_ = clamp(_e603, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
let _e606 = phi_7420_;
return _e606;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e580 = (*a_2);
let _e581 = cos(_e580);
let _e582 = (*a_2);
let _e583 = sin(_e582);
return mat2x2<f32>(vec2<f32>(_e581, -(_e583)), vec2<f32>(_e583, _e581));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_558: f32;
var phi_7421_: f32;
let _e583 = given.uStand[0u];
param_558 = _e583;
let _e584 = rot_f((&param_558));
let _e585 = (*p_8);
(*p_8) = (_e584 * _e585);
let _e589 = given.uBend[0u];
if (_e589 > 1.5f) {
let _e591 = (6.2831855f / _e589);
let _e592 = (*p_8);
let _e593 = length(_e592);
if (_e593 > 0.00001f) {
let _e596 = (*p_8)[1u];
let _e598 = (*p_8)[0u];
phi_7421_ = atan2(_e596, _e598);
} else {
phi_7421_ = 0f;
}
let _e601 = phi_7421_;
let _e608 = abs(((_e601 - (floor((_e601 / _e591)) * _e591)) - (3.1415927f / _e589)));
(*p_8) = (vec2<f32>(cos(_e608), sin(_e608)) * _e593);
}
let _e615 = given.uBend[1u];
let _e617 = (*p_8);
let _e618 = (*p_8);
let _e623 = (*p_8);
(*p_8) = (_e623 * max(0.2f, (1f + ((0.55f * _e615) * dot(_e617, _e618)))));
let _e627 = given.uBend[2u];
let _e630 = (*p_8)[1u];
let _e633 = given.uTime;
let _e637 = (*p_8)[1u];
let _e645 = (*p_8)[0u];
let _e650 = (*p_8)[0u];
let _e659 = (*p_8);
(*p_8) = (_e659 + (vec2<f32>((sin(((_e630 * 9f) + (_e633 * 0.53f))) + (0.6f * sin(((_e637 * 21f) - (_e633 * 0.71f))))), (sin(((_e645 * 8f) - (_e633 * 0.47f))) + (0.6f * sin(((_e650 * 19f) + (_e633 * 0.67f)))))) * (0.02f * _e627)));
let _e661 = (*p_8);
let _e664 = given.uStand[3u];
let _e668 = given.uStand;
return ((_e661 / vec2(_e664)) + _e668.yz);
}
fn main_1() {
var param_559: vec2<f32>;
var param_560: vec2<f32>;
var param_561: vec3<f32>;
var param_562: vec2<f32>;
var param_563: vec3<f32>;
var param_564: f32;
var param_565: vec3<f32>;
var param_566: vec2<f32>;
var phi_7273_: vec2<f32>;
var phi_7274_: vec3<f32>;
let _e588 = gl_FragCoord_1[0u];
let _e591 = given.uRes[1u];
let _e593 = gl_FragCoord_1[1u];
let _e595 = gl_FragCoord_1;
let _e600 = vec4<f32>(_e588, (_e591 - _e593), _e595.z, _e595.w).xy;
let _e602 = given.uRes;
let _e606 = ((_e600 - (_e602 * 0.5f)) / vec2(_e591));
let _e608 = given.uSize;
let _e611 = (_e606 / vec2((0.5f + _e608)));
let _e613 = given.uWorld;
let _e614 = (_e613 > 0.5f);
phi_7273_ = _e611;
if _e614 {
param_559 = _e611;
let _e615 = worldStand_f((&param_559));
phi_7273_ = _e615;
}
let _e617 = phi_7273_;
param_560 = _e617;
let _e618 = render_f((&param_560));
let _e619 = max(_e618, vec3<f32>(0f, 0f, 0f));
phi_7274_ = _e619;
if _e614 {
param_561 = _e619;
param_562 = _e606;
let _e620 = worldColour_f((&param_561), (&param_562));
phi_7274_ = _e620;
}
let _e622 = phi_7274_;
param_563 = _e622;
let _e624 = given.uHue;
param_564 = _e624;
let _e625 = hueShift_f((&param_563), (&param_564));
param_565 = _e625;
let _e626 = grade_f((&param_565));
let _e628 = given.uTime;
param_566 = (_e600 + vec2((fract(_e628) * 91.7f)));
let _e633 = hash21_f((&param_566));
let _e638 = clamp((_e626 + vec3(((_e633 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e638.x, _e638.y, _e638.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
