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
var<private> tpPx: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> tpE: f32;
var<private> tpTn: vec4<f32>;
var<private> tpSun: vec2<f32>;
var<private> tpUp: vec2<f32>;
var<private> tpHalo: vec3<f32>;
var<private> tpN: f32;
var<private> tpGain: f32;
var<private> tpKick: f32;
var<private> tpP: vec2<f32>;
var<private> tpLift: f32;
var<private> tpH: f32;
var<private> tpG: vec2<f32>;
var<private> tpBlur: f32;
var<private> tpDay: vec3<f32>;
var<private> tpUnder: vec3<f32>;
var<private> tpAo: f32;
var<private> tpFuzz: f32;
var<private> tpPxV: f32;
var<private> tpCov: f32;
var<private> tpTone: vec3<f32>;
var<private> tpInk: vec3<f32>;
var<private> tpSl2_: f32;
var<private> tpQ: vec4<f32>;
var<private> tpMd: vec4<f32>;
var<private> tpC: vec4<f32>;
var<private> tpCue: f32;
var<private> tpB: vec4<f32>;
var<private> tpSl: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e603 = (*p);
(*p) = fract((_e603 * vec2<f32>(105.354f, 406.228f)));
let _e606 = (*p);
let _e607 = (*p);
let _e610 = (*p);
(*p) = (_e610 + vec2(dot(_e606, (_e607 + vec2<f32>(47.04f, 47.04f)))));
let _e614 = (*p)[0u];
let _e616 = (*p)[1u];
return fract((_e614 * _e616));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e603 = (*c);
let _e611 = (*c)[2u];
let _e615 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e603.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e615)) * _e611);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e605 = (*c_1);
let _e610 = (*c_1);
let _e616 = (*c_1)[2u];
let _e618 = (*c_1)[1u];
let _e621 = mix(vec4<f32>(_e605.z, _e605.y, -1f, 0.6666667f), vec4<f32>(_e610.y, _e610.z, 0f, -0.33333334f), vec4(step(_e616, _e618)));
q = _e621;
let _e624 = (*c_1)[0u];
let _e629 = (*c_1)[0u];
let _e634 = q[0u];
let _e635 = (*c_1)[0u];
r = mix(vec4<f32>(_e621.x, _e621.y, _e621.w, _e624), vec4<f32>(_e629, _e621.y, _e621.z, _e621.x), vec4(step(_e634, _e635)));
let _e640 = r[0u];
let _e642 = r[3u];
let _e644 = r[1u];
let _e646 = (_e640 - min(_e642, _e644));
let _e648 = r[2u];
let _e649 = r[3u];
let _e650 = r[1u];
let _e657 = r[0u];
let _e660 = r[0u];
return vec3<f32>(abs((_e648 + ((_e649 - _e650) / ((6f * _e646) + 0.000001f)))), (_e646 / (_e657 + 0.000001f)), _e660);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5304_: bool;
let _e607 = given.uCalm;
let _e608 = (_e607 <= 0f);
phi_5304_ = _e608;
if _e608 {
let _e610 = given.uPull;
phi_5304_ = (_e610 <= 0f);
}
let _e613 = phi_5304_;
if _e613 {
let _e614 = (*c_2);
return _e614;
}
let _e615 = (*c_2);
param = _e615;
let _e616 = gradeToHsv_f((&param));
h = _e616;
let _e618 = given.uArcMid;
let _e620 = given.uArcWide;
let _e622 = h[0u];
let _e630 = h[1u];
let _e633 = h[2u];
param_1 = vec3<f32>(fract((_e618 + (_e620 * sin((6.2831855f * (_e622 - 0.32f)))))), (_e630 * 0.9f), _e633);
let _e635 = gradeToRgb_f((&param_1));
let _e636 = (*c_2);
let _e638 = given.uPull;
(*c_2) = mix(_e636, _e635, vec3(_e638));
let _e641 = (*c_2);
let _e643 = (*c_2);
(*c_2) = mix(_e643, vec3(dot(_e641, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e607));
let _e647 = min(_e607, 0.5f);
let _e648 = (*c_2);
return ((_e648 * (1f - (0.2f * _e647))) + vec3((0.024f * _e647)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e604 = (*turn);
let _e605 = (_e604 * 6.2831855f);
let _e606 = cos(_e605);
let _e607 = (*c_3);
let _e609 = (*c_3);
let _e614 = (*c_3);
return (((_e607 * _e606) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e609) * sin(_e605))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e614)) * (1f - _e606)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e603 = (*c_4);
return dot(_e603, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5743_: f32;
var phi_5744_: vec3<f32>;
var phi_5745_: f32;
let _e607 = (*c_5);
let _e611 = given.uTouch[0u];
(*c_5) = (min(_e607, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e611)));
let _e615 = (*c_5);
let _e618 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e615, vec3((1f + (select(1.1f, 0.7f, (_e618 < 0f)) * _e618)))), vec3<f32>(0f, 0f, 0f));
let _e626 = (*c_5);
param_2 = _e626;
let _e627 = worldLight_f((&param_2));
let _e630 = given.uTouch[3u];
phi_5743_ = _e627;
if (_e630 > 0f) {
let _e632 = (*c_5);
(*c_5) = max((_e632 + vec3((_e630 * (1f - (2f * min(_e627, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e640 = (*c_5);
param_3 = _e640;
let _e641 = worldLight_f((&param_3));
phi_5743_ = _e641;
}
let _e643 = phi_5743_;
let _e645 = given.uToned;
if (_e645 > 0f) {
let _e647 = clamp(_e643, 0f, 1f);
if (_e647 < 0.5f) {
let _e651 = given.uTones[0i];
let _e654 = given.uTones[1i];
phi_5744_ = mix(_e651, _e654, vec3(smoothstep(0f, 0.5f, _e647)));
} else {
let _e660 = given.uTones[1i];
let _e663 = given.uTones[2i];
phi_5744_ = mix(_e660, _e663, vec3(smoothstep(0.5f, 1f, _e647)));
}
let _e668 = phi_5744_;
let _e669 = (*c_5);
(*c_5) = mix(_e669, _e668, vec3(_e645));
}
let _e672 = (*c_5);
param_4 = _e672;
let _e673 = worldLight_f((&param_4));
let _e675 = (*c_5);
let _e678 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e673), _e675, vec3((1f + (select(1.2f, 1f, (_e678 < 0f)) * _e678)))), vec3<f32>(0f, 0f, 0f));
let _e688 = given.uMist[3u];
if (_e688 > 0f) {
let _e691 = (*p_1)[1u];
let _e693 = clamp((0.5f + _e691), 0f, 1f);
let _e695 = given.uMistFrom;
if (_e695 < 0f) {
phi_5745_ = mix(1f, (1f - _e693), -(_e695));
} else {
phi_5745_ = mix(1f, _e693, _e695);
}
let _e702 = phi_5745_;
let _e703 = (*c_5);
let _e705 = given.uMist;
(*c_5) = mix(_e703, _e705.xyz, vec3(clamp((_e688 * mix(1f, (1.4f * _e702), abs(_e695))), 0f, 1f)));
}
let _e714 = (*c_5);
let _e716 = given.uEdge;
let _e717 = (*p_1);
return (_e714 * (1f - (_e716 * smoothstep(0.3f, 1.05f, length((_e717 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tpSoft_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e604 = (*w);
let _e606 = (*w);
let _e607 = (*d);
return (1f - smoothstep(-(_e604), _e606, _e607));
}
fn tpGrey_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e603 = (*c_6);
return dot(_e603, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_285_: bool;
var phi_292_: bool;
var phi_299_: bool;
let _e604 = (*uv)[0u];
let _e605 = (_e604 < 0f);
phi_285_ = _e605;
if !(_e605) {
let _e607 = (*uv)[0u];
phi_285_ = (_e607 > 1f);
}
let _e610 = phi_285_;
phi_292_ = _e610;
if !(_e610) {
let _e613 = (*uv)[1u];
phi_292_ = (_e613 < 0f);
}
let _e616 = phi_292_;
phi_299_ = _e616;
if !(_e616) {
let _e619 = (*uv)[1u];
phi_299_ = (_e619 > 1f);
}
let _e622 = phi_299_;
if _e622 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e623 = (*uv);
let _e624 = textureSample(uMapT, uMapS, _e623);
return _e624;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e608 = (*p_2);
let _e609 = floor(_e608);
let _e610 = (*p_2);
let _e611 = fract(_e610);
f = ((_e611 * _e611) * (vec2<f32>(3f, 3f) - (_e611 * 2f)));
param_5 = _e609;
let _e616 = hash21_f((&param_5));
param_6 = (_e609 + vec2<f32>(1f, 0f));
let _e618 = hash21_f((&param_6));
let _e620 = f[0u];
param_7 = (_e609 + vec2<f32>(0f, 1f));
let _e623 = hash21_f((&param_7));
param_8 = (_e609 + vec2<f32>(1f, 1f));
let _e625 = hash21_f((&param_8));
let _e626 = f[0u];
let _e629 = f[1u];
return mix(mix(_e616, _e618, _e620), mix(_e623, _e625, _e626), _e629);
}
fn tpStuff_f(c_7: ptr<function, vec3<f32>>, m: ptr<function, f32>, s: ptr<function, f32>, q_1: ptr<function, vec2<f32>>, L: ptr<function, f32>, lv: ptr<function, f32>, ink: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var pc: vec4<f32>;
var param_16: vec2<f32>;
var param_17: vec3<f32>;
var phi_5476_: vec4<f32>;
var phi_5477_: vec4<f32>;
var phi_5478_: f32;
let _e619 = tpPx;
let _e622 = clamp((1.3f - (260f * _e619)), 0f, 1f);
let _e623 = (*m);
if (_e623 < 0.5f) {
phi_5477_ = vec4<f32>(3.5f, 12f, 11f, 330f);
} else {
let _e625 = (*m);
if (_e625 < 1.5f) {
phi_5476_ = vec4<f32>(22f, 22f, 190f, 210f);
} else {
let _e627 = (*m);
phi_5476_ = select(vec4<f32>(11f, 9f, 150f, 300f), vec4<f32>(14f, 34f, 80f, 130f), vec4((_e627 < 2.5f)));
}
let _e632 = phi_5476_;
phi_5477_ = _e632;
}
let _e634 = phi_5477_;
let _e635 = (*q_1);
let _e638 = (*s);
param_9 = ((_e635 * _e634.xy) + (vec2<f32>(9f, 3f) * _e638));
let _e641 = noise_f((&param_9));
let _e642 = (*q_1);
let _e645 = (*s);
param_10 = ((_e642 * _e634.zw) + vec2(_e645));
let _e648 = noise_f((&param_10));
let _e649 = (*m);
if (_e649 < 0.5f) {
let _e652 = (*q_1)[0u];
phi_5478_ = _e652;
} else {
let _e654 = (*q_1)[0u];
let _e656 = (*q_1)[1u];
phi_5478_ = (_e654 + _e656);
}
let _e659 = phi_5478_;
let _e661 = (*q_1)[1u];
let _e664 = (*m);
let _e669 = (*s);
param_11 = (((vec2<f32>(_e659, _e661) * vec2<f32>(34f, 480f)) * select(vec2<f32>(9f, 0.4f), vec2<f32>(1f, 1f), vec2((_e664 < 0.5f)))) + vec2((_e669 * 5f)));
let _e673 = noise_f((&param_11));
let _e674 = (*m);
if (_e674 < 0.5f) {
let _e676 = (*q_1)[1u];
let _e681 = (*q_1)[0u];
let _e685 = sin(((((_e676 * 70f) + (_e641 * 2.6f)) + (_e681 * 1.5f)) * 4f));
let _e700 = (*c_7);
(*c_7) = (_e700 * (((1f + (0.28f * (_e641 - 0.5f))) + (_e685 * 0.06f)) + (_e622 * ((0.3f * (_e648 - 0.5f)) - (0.2f * smoothstep(0.66f, 0.9f, _e673))))));
let _e702 = (*c_7);
let _e703 = (*c_7);
(*c_7) = mix(_e702, (_e703 * vec3<f32>(1.05f, 0.95f, 0.84f)), vec3(((0.5f + (0.5f * _e685)) * 0.5f)));
} else {
let _e708 = (*m);
if (_e708 < 1.5f) {
let _e719 = (*c_7);
(*c_7) = (_e719 * ((1f + ((_e622 * 0.28f) * ((_e648 + (0.7f * _e673)) - 0.85f))) + (0.14f * (_e641 - 0.5f))));
} else {
let _e721 = (*m);
if (_e721 < 2.5f) {
let _e723 = (*c_7);
(*c_7) = ((_e723 * ((0.9f + (0.22f * _e641)) + (0.1f * (_e648 - 0.5f)))) + vec3(((0.05f * (1f - smoothstep(0f, 0.03f, abs((_e641 - 0.55f))))) * _e648)));
} else {
let _e745 = (*c_7);
(*c_7) = (_e745 * ((1f + ((_e622 * 0.1f) * (_e648 - 0.5f))) + (0.09f * (_e641 - 0.5f))));
}
}
}
let _e747 = (*ink);
param_12 = _e747;
let _e748 = tpGrey_f((&param_12));
let _e750 = (*ink);
let _e751 = mix(vec3(_e748), _e750, vec3<f32>(0.54f, 0.54f, 0.54f));
let _e752 = (*c_7);
let _e753 = (*c_7);
param_13 = _e753;
let _e754 = tpGrey_f((&param_13));
param_14 = _e751;
let _e755 = tpGrey_f((&param_14));
let _e760 = (*lv);
let _e763 = (*c_7);
param_15 = _e763;
let _e764 = tpGrey_f((&param_15));
(*c_7) = mix(_e752, (_e751 * min((_e754 / max(_e755, 0.1f)), 1.8f)), vec3(((0.08f + (0.44f * _e760)) * (1.15f - (0.45f * _e764)))));
let _e770 = (*m);
if (_e770 > 2.5f) {
let _e773 = (*q_1)[0u];
let _e774 = (*L);
let _e779 = (*s);
let _e784 = (*q_1)[1u];
param_16 = vec2<f32>((0.5f + (0.47f * clamp((_e773 / _e774), -1f, 1f))), (((fract((_e779 * 0.31f)) * 0.6f) + 0.2f) - (_e784 * 1.5f)));
let _e788 = piece_f((&param_16));
pc = _e788;
let _e791 = pc[0u];
let _e793 = pc[1u];
let _e795 = pc[2u];
let _e800 = (_e788.xyz / vec3(max(max(_e791, max(_e793, _e795)), 0.1f)));
param_17 = _e800;
let _e801 = tpGrey_f((&param_17));
let _e807 = pc[3u];
let _e811 = (*c_7);
(*c_7) = (_e811 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.42f, 0.42f, 0.42f) + (mix(vec3(_e801), _e800, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.55f)), vec3((0.85f * _e807))));
}
let _e813 = (*c_7);
return _e813;
}
fn tpSteep_f(u: ptr<function, f32>, L_1: ptr<function, f32>) -> f32 {
let _e606 = given.uOwn[2i];
let _e608 = (*L_1);
let _e612 = tpE;
let _e617 = (*u);
let _e619 = (*L_1);
let _e623 = tpTn[0u];
return ((((-(_e606) * (0.055f + (0.16f * _e608))) * (1f - (0.4f * _e612))) * 9f) * cos((((_e617 * 9f) + (40f * _e619)) + (_e623 * 9f))));
}
fn tpLeaf_f(x: ptr<function, f32>) -> f32 {
let _e603 = (*x);
(*x) = clamp(_e603, -1f, 1f);
let _e605 = (*x);
let _e606 = (0.5f * _e605);
let _e607 = (0.5f + _e606);
let _e608 = (*x);
let _e609 = (*x);
let _e612 = (*x);
let _e623 = tpE;
let _e627 = given.uOwn[2i];
return mix(1f, mix(((1f - (_e608 * _e609)) * (1.1f - (0.3f * _e612))), (((2.1f * (0.5f - _e606)) * smoothstep(0f, 0.42f, _e607)) * (1f - (0.25f * _e607))), _e623), max(_e627, 0f));
}
fn tpWind_f(u_1: ptr<function, f32>, L_2: ptr<function, f32>) -> f32 {
let _e606 = given.uOwn[2i];
let _e608 = (*L_2);
let _e612 = tpE;
let _e616 = (*u_1);
let _e618 = (*L_2);
let _e622 = tpTn[0u];
return (((-(_e606) * (0.055f + (0.16f * _e608))) * (1f - (0.4f * _e612))) * sin((((_e616 * 9f) + (40f * _e618)) + (_e622 * 9f))));
}
fn tpBend_f(bend: ptr<function, f32>, u_2: ptr<function, f32>, L_3: ptr<function, f32>, lean: ptr<function, f32>) -> f32 {
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
let _e610 = (*L_3);
let _e611 = (*L_3);
let _e612 = (_e610 * _e611);
let _e613 = (*bend);
let _e614 = (*u_2);
let _e615 = (*u_2);
let _e618 = (_e613 * min((_e614 * _e615), _e612));
let _e619 = (*u_2);
let _e620 = (*lean);
let _e622 = (_e619 - (_e618 * _e620));
let _e625 = given.uOwn[2i];
if (_e625 < 0f) {
let _e627 = (*u_2);
param_18 = _e627;
let _e628 = (*L_3);
param_19 = _e628;
let _e629 = tpWind_f((&param_18), (&param_19));
let _e630 = (_e618 + _e629);
let _e631 = tpE;
if (_e631 < 0.5f) {
return _e630;
}
let _e633 = (*u_2);
let _e634 = (*lean);
let _e636 = (_e633 - (_e630 * _e634));
let _e637 = (*bend);
param_20 = _e636;
let _e641 = (*L_3);
param_21 = _e641;
let _e642 = tpWind_f((&param_20), (&param_21));
return ((_e637 * min((_e636 * _e636), _e612)) + _e642);
}
let _e644 = (*bend);
return (_e644 * min((_e622 * _e622), _e612));
}
fn tpMany_f(i: ptr<function, f32>) -> f32 {
var phi_5499_: f32;
let _e603 = (*i);
let _e605 = (*i);
if ((_e603 > 9.5f) || (_e605 == 7f)) {
phi_5499_ = 0f;
} else {
let _e610 = given.uOwn[3i];
let _e612 = (*i);
phi_5499_ = smoothstep(0f, 0.5f, (-(_e610) - (0.05f * _e612)));
}
let _e617 = phi_5499_;
return _e617;
}
fn tpLay_f(i_1: ptr<function, f32>, a: ptr<function, vec4<f32>>, cut: ptr<function, vec4<f32>>) {
var td: vec2<f32>;
var param_22: f32;
var phi_5500_: vec2<f32>;
var phi_5501_: vec2<f32>;
var phi_5502_: f32;
var phi_5503_: vec2<f32>;
var phi_5505_: vec2<f32>;
var phi_5504_: vec2<f32>;
var phi_5506_: f32;
let _e607 = (*i_1);
let _e610 = fract(((_e607 * 0.618f) + 0.13f));
let _e611 = (*i_1);
let _e612 = (_e611 * 4f);
let _e616 = (_e612 - (floor((_e612 / 15f)) * 15f));
let _e617 = (*i_1);
let _e621 = (_e617 - (floor((_e617 / 2f)) * 2f));
let _e623 = ((_e621 * 2f) - 1f);
let _e626 = given.uOwn[0i];
if (_e626 > 0f) {
let _e630 = (_e610 - 0.5f);
let _e634 = (*i_1);
let _e638 = tpE;
let _e641 = tpE;
let _e644 = (*a);
let _e648 = tpE;
let _e653 = (*a);
let _e655 = vec2(_e626);
let _e656 = mix(_e653.xy, mix(vec2<f32>(((_e616 - 7f) * 0.125f), (_e630 * 0.3f)), vec2<f32>((_e630 * 0.8f), (-0.6f + (_e634 * 0.085f))), vec2(_e638)), _e655);
let _e657 = (*a);
let _e660 = normalize(mix(_e657.zw, (mix(vec2<f32>(0.165f, 0.986f), vec2<f32>(0.995f, 0.1f), vec2(_e641)) * select(1f, -1f, ((dot(_e644.zw, vec2<f32>(0.165f, 0.986f)) < 0f) && (_e648 < 0.5f)))), _e655));
(*a) = vec4<f32>(_e656.x, _e656.y, _e660.x, _e660.y);
let _e666 = (*cut);
let _e669 = (*cut)[0u];
let _e673 = (*cut)[1u];
let _e677 = mix(_e666.xy, vec2<f32>((0.24f + (0.6f * _e669)), (0.026f + (0.32f * _e673))), _e655);
(*cut)[0u] = _e677.x;
(*cut)[1u] = _e677.y;
}
if (_e626 < 0f) {
let _e681 = (*i_1);
let _e683 = (_e681 + (0.4f * _e610));
let _e685 = (_e683 * 0.41887906f);
let _e686 = (*i_1);
let _e687 = (_e686 - 7f);
let _e688 = (_e687 * 0.1369863f);
let _e693 = (_e623 * sqrt(max((1f - (_e688 * _e688)), 0f)));
let _e696 = vec2<f32>(cos(_e685), sin(_e685));
let _e697 = tpE;
if (_e697 > 0.5f) {
phi_5500_ = vec2<f32>((_e687 * -0.08493151f), (0.36f * _e693));
} else {
phi_5500_ = _e696;
}
let _e703 = phi_5500_;
td = _e703;
let _e704 = tpE;
if (_e704 > 0.5f) {
phi_5501_ = vec2<f32>((0.62f * _e693), ((_e687 * 0.05479452f) - 0.03f));
} else {
let _e714 = (*cut)[0u];
phi_5501_ = (vec2<f32>(0.1f, 0.02f) + (_e696 * ((0.17f + ((0.2f * _e610) * _e610)) + (0.8f * _e714))));
}
let _e720 = phi_5501_;
let _e721 = tpE;
if (_e721 > 0.5f) {
let _e724 = td[0u];
let _e727 = td;
let _e728 = (_e727 * select(1f, -1f, (_e724 < 0f)));
td = _e728;
let _e729 = td[0u];
td[0u] = max(_e729, ((0.35f * length(_e728)) + 0.01f));
} else {
let _e734 = td;
let _e735 = (*a);
td = (_e734 * select(1f, -1f, (dot(_e734, _e735.zw) < 0f)));
}
let _e741 = (*a);
let _e743 = -(_e626);
let _e744 = vec2(_e743);
let _e745 = mix(_e741.xy, _e720, _e744);
let _e746 = (*a);
let _e748 = td;
let _e751 = normalize(mix(_e746.zw, normalize(_e748), _e744));
(*a) = vec4<f32>(_e745.x, _e745.y, _e751.x, _e751.y);
let _e758 = (*cut)[0u];
let _e759 = tpE;
if (_e759 > 0.5f) {
let _e761 = (*cut)[0u];
phi_5502_ = (0.1f + (0.15f * _e761));
} else {
let _e764 = (*cut)[0u];
phi_5502_ = (0.08f + (0.8f * _e764));
}
let _e768 = phi_5502_;
(*cut)[0u] = mix(_e758, _e768, _e743);
}
let _e772 = given.uOwn[7i];
if (_e772 < 0f) {
let _e774 = (_e621 > 0.5f);
if _e774 {
phi_5503_ = vec2<f32>(((_e610 - 0.5f) * 0.7f), ((_e616 - 7f) * 0.062f));
} else {
phi_5503_ = vec2<f32>(((_e616 - 7f) * 0.115f), ((_e610 - 0.5f) * 0.3f));
}
let _e786 = phi_5503_;
let _e789 = tpE;
phi_5505_ = _e786;
phi_5504_ = select(vec2<f32>(-0.06f, 0.998f), vec2<f32>(0.998f, 0.06f), vec2(_e774));
if (_e789 > 0.5f) {
let _e793 = (*i_1);
let _e803 = (*i_1);
phi_5505_ = vec2<f32>(((((_e793 - (floor((_e793 / 3f)) * 3f)) - 1f) * 0.6f) + ((_e610 - 0.5f) * 0.2f)), (-0.55f + (_e803 * 0.078f)));
phi_5504_ = vec2<f32>(0.8f, (0.6f * _e623));
}
let _e808 = phi_5505_;
let _e810 = phi_5504_;
let _e811 = (*a);
let _e815 = tpE;
let _e820 = (*a);
let _e824 = mix(_e820.xy, _e808, vec2((-0.85f * _e772)));
let _e825 = (*a);
let _e827 = -(_e772);
let _e830 = normalize(mix(_e825.zw, (_e810 * select(1f, -1f, ((dot(_e810, _e811.zw) < 0f) && (_e815 < 0.5f)))), vec2(_e827)));
(*a) = vec4<f32>(_e824.x, _e824.y, _e830.x, _e830.y);
let _e837 = (*cut)[0u];
let _e838 = (*cut)[0u];
(*cut)[0u] = mix(_e837, (0.2f + (0.6f * _e838)), _e827);
}
let _e842 = tpE;
if (_e842 > 0.5f) {
let _e845 = (*a)[2u];
(*a)[2u] = max(_e845, 0.3f);
let _e847 = (*a);
let _e849 = normalize(_e847.zw);
(*a)[2u] = _e849.x;
(*a)[3u] = _e849.y;
}
let _e855 = given.uOwn[1i];
if (_e855 > 0f) {
let _e858 = (*cut)[1u];
let _e859 = tpE;
let _e862 = (*cut)[1u];
(*cut)[1u] = mix(_e858, (0.032f + ((1.5f - (0.4f * _e859)) * _e862)), _e855);
}
if (_e855 < 0f) {
let _e868 = (*cut)[1u];
let _e869 = tpE;
if (_e869 > 0.5f) {
phi_5506_ = -0.013f;
} else {
let _e871 = (*cut)[1u];
phi_5506_ = (0.0034f + (0.05f * _e871));
}
let _e875 = phi_5506_;
(*cut)[1u] = mix(_e868, _e875, -(_e855));
let _e882 = (*cut)[0u];
(*cut)[0u] = (_e882 * (1f - ((0.2f + _e610) * _e855)));
}
let _e886 = given.uOwn[2i];
if (_e886 > 0f) {
let _e890 = (*cut);
let _e892 = (_e890.zw * (vec2<f32>(1f, 1f) - (vec2<f32>(0.5f, 1f) * _e886)));
(*cut)[2u] = _e892.x;
(*cut)[3u] = _e892.y;
let _e897 = tpE;
let _e900 = tpE;
let _e906 = (*cut);
let _e908 = (_e906.xy * (vec2<f32>(1f, 1f) + (vec2<f32>((0.15f - (0.5f * _e897)), (0.35f + (0.35f * _e900))) * _e886)));
(*cut)[0u] = _e908.x;
(*cut)[1u] = _e908.y;
}
let _e915 = given.uOwn[3i];
if (_e915 < 0f) {
let _e919 = (*cut);
let _e921 = (_e919.xy * (1f - (0.45f * _e915)));
(*cut)[0u] = _e921.x;
(*cut)[1u] = _e921.y;
let _e926 = (*a);
let _e928 = (*a);
let _e934 = mix(_e926.xy, ((_e928.xy * 0.8f) - vec2<f32>(0.1f, 0f)), vec2(-(_e915)));
(*a)[0u] = _e934.x;
(*a)[1u] = _e934.y;
let _e939 = (*i_1);
param_22 = _e939;
let _e940 = tpMany_f((&param_22));
let _e942 = (*cut);
let _e944 = (_e942.xy * (1f - _e940));
(*cut)[0u] = _e944.x;
(*cut)[1u] = _e944.y;
}
return;
}
fn tpBar_f(a_1: ptr<function, vec4<f32>>, b: ptr<function, vec4<f32>>, cut_1: ptr<function, vec4<f32>>, w_1: ptr<function, vec4<f32>>, s_1: ptr<function, vec2<f32>>, tone: ptr<function, vec3<f32>>, v: ptr<function, vec4<f32>>, ink_1: ptr<function, vec3<f32>>, hit: ptr<function, f32>) {
var param_23: f32;
var param_24: vec4<f32>;
var param_25: vec4<f32>;
var param_26: f32;
var d_1: vec2<f32>;
var r_1: vec2<f32>;
var V: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var q_2: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var e: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var o: vec2<f32>;
var param_38: f32;
var f_1: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: vec3<f32>;
var phi_2571_: bool;
var phi_2578_: bool;
var phi_2585_: bool;
var phi_2592_: bool;
var phi_2614_: bool;
var phi_2627_: bool;
var phi_5660_: f32;
var phi_5662_: f32;
var phi_5667_: f32;
var phi_5665_: f32;
var phi_5671_: f32;
var phi_5678_: vec3<f32>;
var phi_5676_: f32;
var phi_3356_: bool;
let _e637 = (*a_1);
let _e638 = (*b);
let _e639 = tpE;
(*a_1) = mix(_e637, _e638, vec4(_e639));
let _e642 = tpN;
let _e643 = tpN;
tpN = (_e643 + 1f);
let _e647 = given.uOwn[0i];
let _e648 = (_e647 != 0f);
phi_2571_ = _e648;
if !(_e648) {
let _e652 = given.uOwn[1i];
phi_2571_ = (_e652 != 0f);
}
let _e655 = phi_2571_;
phi_2578_ = _e655;
if !(_e655) {
let _e659 = given.uOwn[2i];
phi_2578_ = (_e659 != 0f);
}
let _e662 = phi_2578_;
phi_2585_ = _e662;
if !(_e662) {
let _e666 = given.uOwn[3i];
phi_2585_ = (_e666 < 0f);
}
let _e669 = phi_2585_;
phi_2592_ = _e669;
if !(_e669) {
let _e673 = given.uOwn[7i];
phi_2592_ = (_e673 < 0f);
}
let _e676 = phi_2592_;
if _e676 {
param_23 = _e642;
let _e677 = (*a_1);
param_24 = _e677;
let _e678 = (*cut_1);
param_25 = _e678;
tpLay_f((&param_23), (&param_24), (&param_25));
let _e679 = param_24;
(*a_1) = _e679;
let _e680 = param_25;
(*cut_1) = _e680;
}
let _e683 = given.uOwn[3i];
let _e684 = (_e683 < 0f);
phi_2614_ = _e684;
if _e684 {
param_26 = _e642;
let _e685 = tpMany_f((&param_26));
phi_2614_ = (_e685 > 0.98f);
}
let _e688 = phi_2614_;
if _e688 {
return;
}
let _e691 = given.uOwn[5i];
let _e692 = (_e691 != 0f);
phi_2627_ = _e692;
if !(_e692) {
let _e696 = given.uOwn[6i];
phi_2627_ = (_e696 > 0f);
}
let _e699 = phi_2627_;
if _e699 {
let _e700 = (*tone);
let _e701 = (*ink_1);
let _e711 = given.uOwn[6i];
(*tone) = mix(_e700, (_e701 * (0.55f + (0.75f * fract(((_e642 * 0.618f) + 0.2f))))), vec3(min(1f, (1.1f * max(abs(_e691), _e711)))));
}
let _e718 = (*v)[1u];
let _e719 = tpGain;
let _e721 = clamp((_e718 * _e719), 0f, 1f);
let _e723 = (*cut_1)[0u];
let _e725 = (*v)[0u];
let _e729 = (_e723 * (1f + (abs(_e725) * _e721)));
let _e731 = (*s_1)[0u];
let _e732 = tpE;
let _e744 = given.uOwn[7i];
let _e748 = (((_e731 * _e732) * ((1f - (0.75f * max(_e647, 0f))) - (0.45f * max(-(_e647), 0f)))) * (1f + (0.85f * min(_e744, 0f))));
let _e750 = (*cut_1)[1u];
let _e751 = (*a_1);
let _e754 = (*v)[3u];
let _e756 = (*a_1)[3u];
let _e759 = (*a_1)[2u];
let _e762 = (_e751.zw + (vec2<f32>(-(_e756), _e759) * _e754));
d_1 = _e762;
let _e764 = d_1[1u];
let _e767 = d_1[0u];
let _e768 = vec2<f32>(-(_e764), _e767);
let _e770 = (*v)[2u];
let _e771 = (*cut_1)[0u];
let _e772 = (*v)[0u];
let _e777 = (*hit);
let _e779 = tpKick;
let _e783 = (*a_1);
let _e785 = (_e783.xy + (_e762 * ((_e770 + (((_e771 * _e772) * _e721) * 0.8f)) + ((_e777 * 0.12f) * _e779))));
(*a_1)[0u] = _e785.x;
(*a_1)[1u] = _e785.y;
let _e794 = given.uLow;
let _e798 = tpE;
let _e799 = mix(_e750, ((_e750 + 0.022f) * ((0.8f + (0.3f * _e721)) + (0.25f * _e794))), _e798);
let _e800 = tpP;
let _e801 = (*a_1);
r_1 = (_e800 - _e801.xy);
let _e804 = tpUp;
let _e805 = tpE;
V = mix(_e768, _e804, vec2(_e805));
let _e808 = d_1[0u];
let _e810 = V[1u];
let _e812 = d_1[1u];
let _e814 = V[0u];
let _e817 = (1f / ((_e808 * _e810) - (_e812 * _e814)));
let _e819 = r_1[0u];
let _e820 = V[1u];
let _e823 = r_1[1u];
let _e824 = V[0u];
let _e827 = (((_e819 * _e820) - (_e823 * _e824)) * _e817);
let _e828 = V[1u];
let _e829 = V[0u];
let _e833 = (dot(_e768, vec2<f32>(_e828, -(_e829))) * _e817);
param_27 = _e748;
param_28 = _e827;
param_29 = _e729;
param_30 = _e833;
let _e834 = tpBend_f((&param_27), (&param_28), (&param_29), (&param_30));
let _e837 = d_1[0u];
let _e838 = r_1[1u];
let _e840 = d_1[1u];
let _e841 = r_1[0u];
q_2 = vec2<f32>((_e827 - (_e834 * _e833)), ((((_e837 * _e838) - (_e840 * _e841)) - _e834) * _e817));
let _e848 = q_2[0u];
let _e850 = clamp((_e848 / _e729), -1.2f, 1.2f);
let _e852 = (*cut_1)[2u];
let _e858 = given.uOwn[2i];
let _e859 = (_e858 > 0f);
if _e859 {
let _e860 = q_2[0u];
param_31 = (_e860 / _e729);
let _e862 = tpLeaf_f((&param_31));
phi_5660_ = _e862;
} else {
phi_5660_ = 1f;
}
let _e864 = phi_5660_;
let _e865 = ((_e799 * (1f + (_e852 * _e850))) * _e864);
let _e867 = (*w_1)[0u];
let _e870 = tpE;
let _e872 = ((0.0025f + (0.09f * _e867)) * (1f + _e870));
let _e873 = (_e858 < 0f);
phi_5667_ = 0f;
if _e873 {
param_32 = _e827;
param_33 = _e729;
let _e874 = tpSteep_f((&param_32), (&param_33));
let _e875 = tpE;
if (_e875 < 0.5f) {
phi_5662_ = sqrt((1f + (_e874 * _e874)));
} else {
phi_5662_ = 1f;
}
let _e881 = phi_5662_;
let _e883 = q_2[1u];
q_2[1u] = (_e883 / _e881);
phi_5667_ = _e874;
}
let _e886 = phi_5667_;
let _e887 = tpE;
let _e890 = q_2[1u];
q_2[1u] = (_e890 - (_e887 * _e865));
let _e892 = q_2[0u];
let _e894 = (*cut_1)[3u];
let _e895 = q_2[1u];
let _e900 = q_2[1u];
let _e903 = vec2<f32>((abs((_e892 + (_e894 * _e895))) - _e729), (abs(_e900) - _e865));
e = _e903;
let _e905 = e[0u];
let _e907 = e[1u];
let _e908 = max(_e905, _e907);
let _e909 = (*w_1)[0u];
let _e910 = tpLift;
let _e914 = (*hit);
let _e916 = tpKick;
let _e920 = (*w_1)[3u];
let _e923 = tpLift;
let _e929 = given.uOwn[6i];
if (_e929 < 0f) {
let _e932 = tpE;
phi_5665_ = ((-(_e929) * (1f - _e932)) * (0.06f + (0.013f * _e642)));
} else {
phi_5665_ = 0f;
}
let _e939 = phi_5665_;
let _e940 = ((((((_e909 * _e910) + (0.014f * _e721)) + ((_e914 * 0.02f) * _e916)) + (((_e920 * _e850) * _e850) * _e923)) + _e872) + _e939);
let _e941 = tpH;
let _e943 = max((_e940 - _e941), 0.001f);
let _e944 = tpP;
let _e945 = tpSun;
let _e948 = tpG;
let _e949 = tpE;
let _e952 = (*a_1);
r_1 = (mix((_e944 + (_e945 * _e943)), _e948, vec2(_e949)) - _e952.xy);
let _e955 = tpSun;
let _e957 = tpE;
V = mix(_e768, -(_e955), vec2(_e957));
let _e960 = d_1[0u];
let _e961 = V[1u];
let _e963 = d_1[1u];
let _e964 = V[0u];
let _e966 = ((_e960 * _e961) - (_e963 * _e964));
let _e970 = (1f / select(_e966, 0.03f, (abs(_e966) < 0.03f)));
let _e971 = d_1[0u];
let _e972 = r_1[1u];
let _e974 = d_1[1u];
let _e975 = r_1[0u];
let _e978 = r_1[0u];
let _e979 = V[1u];
let _e981 = r_1[1u];
let _e982 = V[0u];
let _e985 = (((_e978 * _e979) - (_e981 * _e982)) * _e970);
let _e986 = V[1u];
let _e987 = V[0u];
let _e991 = (dot(_e768, vec2<f32>(_e986, -(_e987))) * _e970);
param_34 = _e748;
param_35 = _e985;
param_36 = _e729;
param_37 = _e991;
let _e992 = tpBend_f((&param_34), (&param_35), (&param_36), (&param_37));
let _e993 = (((_e971 * _e972) - (_e974 * _e975)) - _e992);
o = vec2<f32>((_e985 - (_e992 * _e991)), (_e993 * _e970));
let _e998 = tpE;
if (_e873 && (_e998 < 0.5f)) {
let _e1005 = o[1u];
o[1u] = (_e1005 / sqrt((1f + (_e886 * _e886))));
}
phi_5671_ = _e865;
if _e859 {
let _e1007 = (*cut_1)[2u];
let _e1009 = o[0u];
let _e1015 = o[0u];
param_38 = (_e1015 / _e729);
let _e1017 = tpLeaf_f((&param_38));
phi_5671_ = ((_e799 * (1f + (_e1007 * clamp((_e1009 / _e729), -1.2f, 1.2f)))) * _e1017);
}
let _e1020 = phi_5671_;
let _e1022 = o[1u];
let _e1024 = tpE;
let _e1025 = mix(_e943, max(_e1022, 0f), _e1024);
let _e1026 = tpH;
let _e1030 = tpE;
let _e1031 = mix(_e1020, max((_e1020 - (0.5f * _e1026)), 0f), _e1030);
let _e1033 = o[0u];
let _e1034 = (*cut_1)[3u];
let _e1035 = o[1u];
let _e1037 = tpE;
let _e1043 = o[1u];
let _e1044 = tpE;
f_1 = vec2<f32>((abs((_e1033 + ((_e1034 * _e1035) * (1f - _e1037)))) - _e729), (abs((_e1043 - (_e1044 * _e1031))) - _e1031));
let _e1050 = tpBlur;
let _e1054 = f_1[0u];
let _e1056 = f_1[1u];
param_39 = max(_e1054, _e1056);
param_40 = (0.0014f + (_e1050 * _e1025));
let _e1058 = tpSoft_f((&param_39), (&param_40));
let _e1061 = tpE;
let _e1066 = (_e1058 * (1f - (0.3f * clamp(mix((_e943 * 14f), (2.5f * _e1025), _e1061), 0f, 1f))));
let _e1067 = (*tone);
let _e1068 = (*ink_1);
let _e1074 = (*s_1)[1u];
let _e1076 = tpE;
let _e1077 = ((mix(_e1067, (_e1068 * 1.25f), vec3((0.65f * _e721))) * _e1074) * _e1076);
let _e1078 = (_e691 > 0f);
phi_5678_ = _e1077;
if _e1078 {
let _e1079 = (*tone);
phi_5678_ = mix(_e1077, (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1079 * 0.75f)), vec3((0.8f * _e691)));
}
let _e1086 = phi_5678_;
phi_5676_ = _e1066;
if (_e929 > 0f) {
let _e1088 = f_1[0u];
let _e1093 = tpE;
let _e1096 = max(mix(_e903, vec2<f32>(_e1088, (abs(_e993) - (0.5f * _e799))), vec2(_e1093)), vec2<f32>(0f, 0f));
let _e1101 = (*ink_1);
param_41 = _e1101;
let _e1102 = tpGrey_f((&param_41));
let _e1104 = (*ink_1);
let _e1105 = mix(vec3(_e1102), _e1104, vec3<f32>(0.75f, 0.75f, 0.75f));
let _e1110 = (*hit);
let _e1113 = given.uHits;
let _e1120 = tpHalo;
tpHalo = (_e1120 + ((((_e1105 * _e929) * _e1105) * ((0.12f + (0.5f * _e721)) + ((0.7f * _e1110) * _e1113))) / vec3((1f + (dot(_e1096, _e1096) / (0.0012f + (0.0035f * _e721)))))));
phi_5676_ = (_e1066 * (1f - _e929));
}
let _e1125 = phi_5676_;
let _e1129 = tpDay;
tpDay = (_e1129 * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - _e1086) * _e1125)));
let _e1132 = tpE;
let _e1136 = tpUnder;
tpUnder = (_e1136 * (1f - ((0.6f * _e1125) * (1f - _e1132))));
let _e1141 = tpE;
let _e1142 = mix((0.003f + (0.2f * _e943)), (0.5f * _e799), _e1141);
let _e1144 = f_1[0u];
let _e1146 = tpE;
let _e1150 = (_e1142 / (_e1142 + max(mix(_e908, max(abs(_e993), _e1144), _e1146), 0f)));
let _e1153 = tpE;
let _e1157 = tpAo;
tpAo = (_e1157 * (1f - (mix(0.2f, 0.3f, _e1153) * (_e1150 * (_e1150 * _e1150)))));
let _e1160 = (*w_1)[1u];
let _e1162 = tpFuzz;
let _e1164 = (_e908 + select(0f, _e1162, (_e1160 == 1f)));
let _e1165 = tpPxV;
let _e1168 = clamp((0.5f - (_e1164 / _e1165)), 0f, 1f);
let _e1169 = (_e1168 > 0f);
phi_3356_ = _e1169;
if _e1169 {
let _e1170 = tpE;
let _e1171 = tpCov;
phi_3356_ = ((_e1170 * _e1171) == 0f);
}
let _e1175 = phi_3356_;
if _e1175 {
let _e1176 = tpTone;
let _e1177 = tpDay;
let _e1181 = tpAo;
tpUnder = ((_e1176 * (vec3<f32>(0.42f, 0.42f, 0.42f) + (_e1177 * 0.58f))) * _e1181);
tpCov = _e1168;
let _e1183 = tpTone;
tpDay = vec3<f32>(1f, 1f, 1f);
tpAo = 1f;
let _e1184 = (*tone);
tpTone = _e1184;
let _e1185 = (*ink_1);
tpInk = _e1185;
if _e1078 {
let _e1186 = (*tone);
let _e1187 = (*tone);
let _e1191 = (*ink_1);
tpTone = mix(_e1186, ((_e1183 * (vec3<f32>(0.22f, 0.22f, 0.22f) + (_e1187 * 1.05f))) + (_e1191 * 0.06f)), vec3((0.85f * _e691)));
}
tpSl2_ = _e886;
let _e1197 = q_2;
tpQ = vec4<f32>(_e1197.x, _e1197.y, _e729, _e721);
let _e1201 = (*w_1);
tpMd = vec4<f32>(_e1201.y, _e1201.z, _e762.x, _e762.y);
let _e1208 = (*w_1)[3u];
let _e1209 = tpE;
let _e1212 = tpPx;
let _e1218 = (*hit);
let _e1220 = (*s_1)[1u];
tpC = vec4<f32>(_e865, mix(_e1208, _e748, _e1209), (1f - smoothstep(0f, max((0.5f * _e872), (1.4f * _e1212)), -(_e1164))), ((4f * _e1218) + _e1220));
let _e1223 = q_2[1u];
let _e1224 = (_e1223 + _e865);
let _e1225 = tpH;
let _e1227 = tpE;
tpH = mix(mix(_e1225, _e940, _e1168), _e1224, _e1227);
let _e1229 = tpP;
let _e1230 = tpUp;
let _e1232 = tpE;
tpG = (_e1229 - ((_e1230 * _e1224) * _e1232));
} else {
if (_e1078 && _e1169) {
let _e1236 = (*tone);
let _e1243 = tpTone;
tpTone = (_e1243 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e1236 * 0.6f)), vec3(((0.7f * _e691) * _e1168))));
}
}
return;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_42: vec2<f32>;
var param_43: vec2<f32>;
let _e605 = (*p_3);
param_42 = _e605;
let _e606 = hash21_f((&param_42));
let _e607 = (*p_3);
param_43 = ((_e607 + vec2(_e606)) + vec2<f32>(17.3f, 17.3f));
let _e611 = hash21_f((&param_43));
return vec2<f32>(_e606, _e611);
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e603 = (*a_2);
let _e604 = cos(_e603);
let _e605 = (*a_2);
let _e606 = sin(_e605);
return mat2x2<f32>(vec2<f32>(_e604, -(_e606)), vec2<f32>(_e606, _e604));
}
fn tpLitter_f(c_8: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, sun: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_44: f32;
var param_45: f32;
var id: vec2<f32>;
var r_2: vec2<f32>;
var param_46: vec2<f32>;
var v_1: vec2<f32>;
var dv: vec2<f32>;
var w_2: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var u_3: vec2<f32>;
var o_1: vec2<f32>;
var param_50: f32;
var param_51: f32;
var phi_5510_: vec3<f32>;
var phi_5509_: f32;
var phi_5508_: f32;
var phi_5507_: i32;
var phi_5559_: f32;
var phi_5512_: vec2<f32>;
var phi_5513_: vec2<f32>;
var phi_5514_: vec2<f32>;
var phi_5515_: f32;
var phi_5516_: i32;
var phi_5594_: f32;
var phi_5576_: vec3<f32>;
var phi_5554_: f32;
var phi_5534_: f32;
var phi_5593_: f32;
var phi_5575_: vec3<f32>;
var phi_5553_: f32;
var phi_5533_: f32;
var phi_5522_: i32;
var phi_5524_: f32;
var phi_5525_: f32;
var phi_5526_: f32;
var phi_5527_: vec3<f32>;
var phi_5528_: vec3<f32>;
var phi_5529_: vec3<f32>;
var phi_5568_: f32;
var phi_5547_: f32;
var phi_5546_: f32;
var phi_5548_: f32;
var phi_5569_: vec3<f32>;
var phi_5654_: f32;
var phi_5658_: f32;
var phi_5656_: vec3<f32>;
var phi_5653_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var phi_5511_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
let _e623 = given.uOwn[3i];
let _e626 = given.uOwn[2i];
let _e627 = max(_e626, 0f);
phi_5510_ = vec3<f32>(0f, 0f, 0f);
phi_5509_ = 0f;
phi_5508_ = 0f;
phi_5507_ = 0i;
phi_5559_ = 1000f;
loop {
let _e629 = phi_5510_;
let _e631 = phi_5509_;
let _e633 = phi_5508_;
let _e635 = phi_5507_;
let _e637 = phi_5559_;
local = _e633;
local_1 = _e631;
local_2 = _e631;
local_3 = _e629;
local_4 = _e631;
local_5 = _e631;
local_6 = _e631;
local_7 = _e631;
if (_e635 < 2i) {
let _e641 = tpE;
let _e644 = (select(0.074f, 0.115f, (_e635 == 0i)) * (1.3f - (0.3f * _e641)));
let _e645 = f32(_e635);
let _e646 = tpE;
if (_e646 > 0.5f) {
let _e648 = (*p_4);
phi_5512_ = _e648;
} else {
param_44 = (0.6f + _e645);
let _e650 = rot_f((&param_44));
let _e651 = (*p_4);
phi_5512_ = (_e650 * _e651);
}
let _e654 = phi_5512_;
let _e658 = vec2((_e645 * 5.3f));
let _e659 = ((_e654 / vec2(_e644)) + _e658);
let _e660 = tpE;
if (_e660 > 0.5f) {
phi_5513_ = _e659;
} else {
phi_5513_ = (_e659 - vec2<f32>(0.5f, 0.5f));
}
let _e664 = phi_5513_;
let _e666 = tpE;
if (_e666 > 0.5f) {
let _e668 = tpSun;
phi_5514_ = _e668;
} else {
param_45 = (0.6f + _e645);
let _e670 = rot_f((&param_45));
let _e671 = (*sun);
let _e675 = given.uOwn[6i];
phi_5514_ = ((_e670 * _e671) * (0.5f - min(_e675, 0f)));
}
let _e680 = phi_5514_;
let _e681 = tpE;
if (_e681 > 0.5f) {
let _e683 = tpSun;
phi_5515_ = min(1f, (1.5f / length(_e683)));
} else {
phi_5515_ = 0.16f;
}
let _e688 = phi_5515_;
let _e689 = (_e680 * _e688);
let _e690 = tpE;
phi_5516_ = select(0i, -1i, (_e690 > 0.5f));
phi_5594_ = _e631;
phi_5576_ = _e629;
phi_5554_ = _e637;
phi_5534_ = _e633;
loop {
let _e694 = phi_5516_;
let _e696 = phi_5594_;
let _e698 = phi_5576_;
let _e700 = phi_5554_;
let _e702 = phi_5534_;
local_8 = _e698;
local_9 = _e696;
local_10 = _e702;
local_11 = _e700;
let _e703 = tpE;
if (_e694 <= select(1i, 2i, (_e703 > 0.5f))) {
let _e707 = tpE;
phi_5593_ = _e696;
phi_5575_ = _e698;
phi_5553_ = _e700;
phi_5533_ = _e702;
phi_5522_ = select(0i, -1i, (_e707 > 0.5f));
loop {
let _e711 = phi_5593_;
let _e713 = phi_5575_;
let _e715 = phi_5553_;
let _e717 = phi_5533_;
let _e719 = phi_5522_;
local_12 = _e711;
local_13 = _e713;
local_14 = _e715;
local_15 = _e717;
let _e720 = tpE;
if (_e719 <= select(1i, 2i, (_e720 > 0.5f))) {
let _e727 = (floor(_e664) + vec2<f32>(f32(_e719), f32(_e694)));
id = _e727;
param_46 = (_e727 + vec2((17f * _e645)));
let _e731 = hash22_f((&param_46));
r_2 = _e731;
let _e736 = (((_e659 - _e727) - vec2<f32>(0.5f, 0.5f)) - ((_e731 - vec2<f32>(0.5f, 0.5f)) * 0.7f));
v_1 = _e736;
let _e738 = r_2[0u];
let _e741 = r_2[1u];
let _e744 = fract(((_e738 * 37.7f) + (_e741 * 11.3f)));
let _e745 = (0.8f * _e744);
let _e747 = smoothstep(_e745, (_e745 + 0.2f), _e623);
let _e748 = (_e744 < 0.25f);
if _e748 {
let _e750 = given.uDrone;
phi_5526_ = _e750;
} else {
if (_e744 < 0.5f) {
let _e753 = given.uPad;
phi_5525_ = _e753;
} else {
if (_e744 < 0.75f) {
let _e756 = given.uTexture;
phi_5524_ = _e756;
} else {
let _e758 = given.uPhrase;
phi_5524_ = _e758;
}
let _e760 = phi_5524_;
phi_5525_ = _e760;
}
let _e762 = phi_5525_;
phi_5526_ = _e762;
}
let _e764 = phi_5526_;
if _e748 {
let _e767 = given.uKind[0i];
phi_5529_ = _e767;
} else {
if (_e744 < 0.5f) {
let _e771 = given.uKind[1i];
phi_5528_ = _e771;
} else {
if (_e744 < 0.75f) {
let _e775 = given.uKind[2i];
phi_5527_ = _e775;
} else {
let _e778 = given.uKind[3i];
phi_5527_ = _e778;
}
let _e780 = phi_5527_;
phi_5528_ = _e780;
}
let _e782 = phi_5528_;
phi_5529_ = _e782;
}
let _e784 = phi_5529_;
let _e785 = tpE;
if (_e785 > 0.5f) {
let _e787 = r_2[1u];
let _e792 = (((0.35f + (0.5f * _e787)) + (0.12f * _e764)) * _e747);
let _e796 = given.uOwn[1i];
let _e799 = ((0.05f * _e747) * (1f + (0.6f * _e796)));
let _e801 = v_1[1u];
let _e803 = tpUp[1u];
let _e807 = clamp((_e801 / max((_e803 * _e792), 0.001f)), 0f, 1f);
let _e814 = clamp((-(dot(_e736, _e689)) / max((dot(_e689, _e689) * _e792), 0.001f)), 0f, 1f);
let _e815 = tpUp;
phi_5568_ = _e807;
phi_5547_ = (length((_e736 - ((_e815 * _e792) * _e807))) - (_e799 * mix(1f, (1f - (0.9f * _e807)), _e627)));
phi_5546_ = (length((_e736 + ((_e689 * _e792) * _e814))) - (_e799 * (1f + (0.6f * _e814))));
} else {
let _e833 = r_2[1u];
let _e834 = (6.2831855f * _e833);
dv = vec2<f32>(cos(_e834), sin(_e834));
let _e838 = (_e736 + _e689);
w_2 = _e838;
let _e841 = given.uOwn[0i];
if (_e841 > 0f) {
param_47 = (0.6f + _e645);
let _e844 = rot_f((&param_47));
let _e845 = (_e844 * vec2<f32>(0.165f, 0.986f));
let _e846 = dv;
dv = normalize(mix((_e846 * select(1f, -1f, (dot(_e846, _e845) < 0f))), _e845, vec2((0.94f * _e841))));
}
let _e857 = given.uOwn[7i];
if (_e857 < 0f) {
param_48 = (0.6f + _e645);
let _e860 = rot_f((&param_48));
let _e861 = r_2[0u];
let _e865 = (_e860 * select(vec2<f32>(-0.06f, 0.998f), vec2<f32>(0.998f, 0.06f), vec2((_e861 < 0.5f))));
let _e866 = dv;
dv = normalize(mix((_e866 * select(1f, -1f, (dot(_e866, _e865) < 0f))), _e865, vec2((-0.94f * _e857))));
}
if (_e841 < 0f) {
param_49 = (0.6f + _e645);
let _e880 = rot_f((&param_49));
let _e882 = ((((_e727 + vec2<f32>(0.5f, 0.5f)) - _e658) * _e644) - (_e880 * vec2<f32>(0.1f, 0.02f)));
let _e886 = (_e882 / vec2((length(_e882) + 0.001f)));
let _e887 = dv;
dv = normalize((mix((_e887 * select(1f, -1f, (dot(_e887, _e886) < 0f))), _e886, vec2((-0.94f * _e841))) + vec2<f32>(0.0001f, 0.0001f)));
}
let _e897 = r_2[0u];
let _e905 = (((0.28f + (0.24f * _e897)) * (0.4f + (0.6f * _e747))) * (1f + (0.2f * _e764)));
let _e913 = given.uOwn[1i];
let _e917 = (((_e905 * ((0.11f + (0.13f * _e744)) + (0.07f * _e627))) * exp2((1.1f * _e913))) * _e747);
let _e918 = dv;
let _e921 = dv[0u];
let _e923 = v_1[1u];
let _e926 = dv[1u];
let _e928 = v_1[0u];
u_3 = vec2<f32>(dot(_e736, _e918), ((_e921 * _e923) - (_e926 * _e928)));
let _e933 = dv[0u];
let _e935 = w_2[1u];
let _e937 = dv[1u];
let _e939 = w_2[0u];
o_1 = vec2<f32>(dot(_e838, _e918), ((_e933 * _e935) - (_e937 * _e939)));
let _e945 = r_2[1u];
let _e948 = ((max(-(_e626), 0f) * (_e945 - 0.5f)) * 2.2f);
let _e950 = u_3[0u];
let _e952 = u_3[0u];
let _e955 = u_3[1u];
u_3[1u] = (_e955 - ((_e948 * _e950) * _e952));
let _e958 = o_1[0u];
let _e960 = o_1[0u];
let _e963 = o_1[1u];
o_1[1u] = (_e963 - ((_e948 * _e958) * _e960));
let _e965 = u_3[0u];
let _e968 = u_3[1u];
let _e970 = u_3[0u];
param_50 = (_e970 / _e905);
let _e972 = tpLeaf_f((&param_50));
let _e976 = o_1[0u];
let _e979 = o_1[1u];
let _e981 = o_1[0u];
param_51 = (_e981 / _e905);
let _e983 = tpLeaf_f((&param_51));
let _e987 = u_3[1u];
phi_5568_ = (0.5f + ((0.5f * _e987) / max(_e917, 0.001f)));
phi_5547_ = max((abs(_e965) - _e905), (abs(_e968) - (_e917 * _e972)));
phi_5546_ = max((abs(_e976) - _e905), (abs(_e979) - (_e917 * _e983)));
}
let _e993 = phi_5568_;
let _e995 = phi_5547_;
let _e997 = phi_5546_;
let _e1003 = (*px);
let _e1008 = (clamp((0.5f - ((_e995 * _e644) / _e1003)), 0f, 1f) * step(0.01f, _e747));
let _e1009 = tpE;
local_19 = max(_e717, (_e747 * (1f - smoothstep(-0.02f, 0.06f, _e997))));
if (_e1009 > 0.5f) {
let _e1012 = id[1u];
let _e1013 = r_2[1u];
phi_5548_ = ((_e1012 + (0.7f * _e1013)) * _e644);
} else {
phi_5548_ = 0f;
}
let _e1018 = phi_5548_;
phi_5658_ = _e711;
phi_5656_ = _e713;
phi_5653_ = _e715;
if ((_e1008 > 0f) && (_e1018 < _e715)) {
let _e1024 = r_2[0u];
let _e1030 = given.uOwn[5i];
let _e1034 = given.uOwn[6i];
let _e1035 = max(_e1034, 0f);
let _e1044 = (mix(mix(vec3<f32>(0.66f, 0.53f, 0.38f), vec3<f32>(0.3f, 0.27f, 0.25f), vec3(_e744)), (_e784 * (0.8f + (0.4f * _e1024))), vec3((0.3f + (0.7f * max(abs(_e1030), _e1035))))) * (0.78f + (0.4f * clamp(_e993, 0f, 1f))));
phi_5569_ = _e1044;
if (_e1030 > 0f) {
let _e1046 = (*c_8);
phi_5569_ = mix(_e1044, ((_e1046 * (vec3<f32>(0.35f, 0.35f, 0.35f) + _e784)) + (_e784 * 0.1f)), vec3((0.65f * _e1030)));
}
let _e1055 = phi_5569_;
let _e1057 = given.uHits;
let _e1064 = tpE;
phi_5654_ = _e715;
if ((_e1064 > 0.5f) && (_e1008 > 0.6f)) {
phi_5654_ = _e1018;
}
let _e1069 = phi_5654_;
let _e1076 = tpHalo;
tpHalo = (_e1076 + ((((_e784 * _e1035) * _e784) * (0.12f + (0.5f * _e764))) * _e1008));
phi_5658_ = max(_e711, _e1008);
phi_5656_ = mix(_e713, (_e1055 + ((_e784 * _e1057) * 0.25f)), vec3(_e1008));
phi_5653_ = _e1069;
}
let _e1079 = phi_5658_;
let _e1081 = phi_5656_;
let _e1083 = phi_5653_;
local_16 = _e1079;
local_17 = _e1081;
local_18 = _e1083;
continue;
} else {
break;
}
continuing {
let _e1156 = local_16;
phi_5593_ = _e1156;
let _e1159 = local_17;
phi_5575_ = _e1159;
let _e1162 = local_18;
phi_5553_ = _e1162;
let _e1165 = local_19;
phi_5533_ = _e1165;
phi_5522_ = (_e719 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5516_ = (_e694 + 1i);
let _e1144 = local_12;
phi_5594_ = _e1144;
let _e1147 = local_13;
phi_5576_ = _e1147;
let _e1150 = local_14;
phi_5554_ = _e1150;
let _e1153 = local_15;
phi_5534_ = _e1153;
}
}
continue;
} else {
break;
}
continuing {
let _e1126 = local_8;
phi_5510_ = _e1126;
let _e1129 = local_9;
phi_5509_ = _e1129;
let _e1132 = local_10;
phi_5508_ = _e1132;
phi_5507_ = (_e635 + 1i);
let _e1136 = local_11;
phi_5559_ = _e1136;
}
}
let _e1088 = local;
let _e1090 = (*px);
let _e1096 = (*c_8);
(*c_8) = (_e1096 * (1f - ((0.42f * _e1088) * clamp((1.4f - (14f * _e1090)), 0f, 1f))));
let _e1099 = local_1;
if (_e1099 > 0f) {
let _e1101 = (*c_8);
let _e1103 = local_2;
let _e1107 = local_3;
let _e1110 = local_4;
let _e1114 = local_5;
let _e1116 = local_6;
let _e1118 = local_7;
phi_5511_ = mix(_e1101, ((_e1107 / vec3(max(_e1103, 0.01f))) * min(_e1110, 1f)), vec3<f32>(_e1114, _e1116, _e1118));
} else {
let _e1121 = (*c_8);
phi_5511_ = _e1121;
}
let _e1123 = phi_5511_;
return _e1123;
}
fn tpGround_f(was: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, sun_1: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> vec3<f32> {
var param_52: f32;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var q_3: vec2<f32>;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec3<f32>;
let _e618 = given.uOwn[4i];
if (_e618 > 0f) {
let _e622 = given.uKind[0i];
param_52 = 0.5f;
let _e624 = rot_f((&param_52));
let _e625 = (*p_5);
param_53 = (((_e624 * _e625) * vec2<f32>(1.3f, 3.4f)) + vec2<f32>(4f, 4f));
let _e629 = noise_f((&param_53));
let _e630 = (*p_5);
param_54 = (_e630 * 210f);
let _e632 = noise_f((&param_54));
let _e633 = (*was);
let _e641 = (*px_1);
(*was) = mix(_e633, (((vec3<f32>(0.013f, 0.013f, 0.013f) + ((_e622 * _e622) * 0.09f)) * (0.55f + (0.9f * _e629))) + vec3(((0.02f * smoothstep(0.8f, 1f, _e632)) * clamp((1.3f - (160f * _e641)), 0f, 1f)))), vec3(min(1f, (1.25f * _e618))));
}
if (_e618 < 0f) {
param_55 = 0.35f;
let _e653 = rot_f((&param_55));
let _e654 = (*p_5);
let _e655 = (_e653 * _e654);
q_3 = _e655;
let _e656 = (*p_5);
param_56 = ((_e656 * 1.4f) + vec2<f32>(2f, 2f));
let _e659 = noise_f((&param_56));
param_57 = ((_e655 * vec2<f32>(2.2f, 4f)) + vec2<f32>(7f, 7f));
let _e662 = noise_f((&param_57));
param_58 = (_e655 * vec2<f32>(6f, 9f));
let _e664 = noise_f((&param_58));
let _e668 = q_3[1u];
let _e673 = given.uTime;
let _e674 = (_e673 * 0.16f);
let _e679 = (((_e668 * 46f) + (7f * (_e662 + (0.5f * _e664)))) + (_e674 - (floor((_e674 / 6.2831855f)) * 6.2831855f)));
let _e680 = (*px_1);
let _e683 = clamp((1.4f - (110f * _e680)), 0f, 1f);
let _e690 = ((0.6f * sin(_e679)) + (0.25f * sin(((2f * _e679) + 1f))));
let _e691 = (*p_5);
param_59 = (_e691 * 320f);
let _e693 = noise_f((&param_59));
let _e697 = given.uKind[0i];
param_60 = _e697;
let _e698 = tpGrey_f((&param_60));
let _e712 = (*px_1);
let _e726 = (*was);
(*was) = mix(_e726, ((mix(vec3(_e698), _e697, vec3<f32>(0.9f, 0.9f, 0.9f)) * (((0.93f + (0.2f * (_e659 - 0.5f))) + ((_e683 * (0.11f * _e690)) * (0.4f + (1.2f * smoothstep(0.25f, 0.75f, _e659))))) + ((0.12f * (_e693 - 0.5f)) * clamp((1.3f - (240f * _e712)), 0f, 1f)))) + vec3((((0.07f * _e683) * smoothstep(0.55f, 0.85f, _e690)) * smoothstep(0.3f, 0.7f, _e659)))), vec3(min(1f, (-1.2f * _e618))));
}
let _e731 = (*was);
return _e731;
}
fn tpBoard_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_61: vec2<f32>;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var phi_5481_: f32;
var phi_5480_: f32;
var phi_5479_: i32;
var phi_5487_: f32;
var phi_5486_: f32;
var phi_5484_: i32;
var phi_5498_: f32;
var phi_5497_: f32;
var phi_5495_: f32;
var local_20: f32;
var local_21: f32;
var phi_5483_: vec3<f32>;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
let _e618 = (*p_6);
param_61 = ((_e618 * 2.3f) + vec2<f32>(3f, 3f));
let _e621 = noise_f((&param_61));
param_62 = 0.45f;
let _e622 = rot_f((&param_62));
let _e623 = (*p_6);
param_63 = ((_e622 * _e623) * vec2<f32>(5f, 62f));
let _e626 = noise_f((&param_63));
param_64 = -0.9f;
let _e627 = rot_f((&param_64));
let _e628 = (*p_6);
param_65 = (((_e627 * _e628) * vec2<f32>(60f, 6f)) + vec2<f32>(9f, 9f));
let _e632 = noise_f((&param_65));
let _e633 = (*p_6);
param_66 = ((_e633 * 3.1f) + vec2<f32>(11f, 11f));
let _e636 = noise_f((&param_66));
let _e638 = mix(_e626, _e632, smoothstep(0.35f, 0.65f, _e636));
param_67 = 0.45f;
let _e639 = rot_f((&param_67));
let _e640 = (*p_6);
param_68 = ((_e639 * _e640) * vec2<f32>(14f, 260f));
let _e643 = noise_f((&param_68));
param_69 = 0.2f;
let _e650 = rot_f((&param_69));
let _e651 = (*p_6);
param_70 = (((_e650 * _e651) * vec2<f32>(3f, 9f)) + vec2<f32>(21f, 21f));
let _e655 = noise_f((&param_70));
let _e662 = tpPx;
let _e668 = (mix(mix(vec3<f32>(0.875f, 0.865f, 0.835f), vec3<f32>(0.94f, 0.933f, 0.91f), vec3(((0.55f * _e638) + (0.45f * _e621)))), vec3<f32>(0.8f, 0.8f, 0.785f), vec3(((0.4f * smoothstep(0.62f, 0.9f, _e655)) * _e638))) * (1f + ((0.035f * (_e643 - 0.5f)) * clamp((1.3f - (160f * _e662)), 0f, 1f))));
let _e669 = (*p_6);
param_71 = ((_e669 * 1.7f) + vec2<f32>(31f, 31f));
let _e672 = noise_f((&param_71));
let _e673 = (*p_6);
param_72 = (_e673 * 9f);
let _e675 = noise_f((&param_72));
let _e679 = smoothstep(0.5f, 0.8f, (_e672 + (0.25f * (_e675 - 0.5f))));
phi_5483_ = _e668;
if (_e679 > 0f) {
let _e681 = (*p_6);
let _e683 = (*p_6);
param_73 = (_e683 * 34f);
let _e685 = noise_f((&param_73));
let _e686 = (*p_6);
param_74 = ((_e686 * 34f) + vec2<f32>(5f, 5f));
let _e689 = noise_f((&param_74));
let _e692 = ((_e681 * vec2<f32>(24f, 30f)) + (vec2<f32>(_e685, _e689) * 1.1f));
let _e693 = floor(_e692);
phi_5481_ = 9f;
phi_5480_ = 9f;
phi_5479_ = -1i;
loop {
let _e696 = phi_5481_;
let _e698 = phi_5480_;
let _e700 = phi_5479_;
local_20 = _e698;
local_21 = _e696;
if (_e700 <= 1i) {
phi_5487_ = _e698;
phi_5486_ = _e696;
phi_5484_ = -1i;
loop {
let _e703 = phi_5487_;
let _e705 = phi_5486_;
let _e707 = phi_5484_;
local_22 = _e705;
local_23 = _e703;
if (_e707 <= 1i) {
let _e711 = vec2<f32>(f32(_e707), f32(_e700));
param_75 = (_e693 + _e711);
let _e713 = hash22_f((&param_75));
let _e715 = ((_e711 + _e713) - (_e692 - _e693));
let _e716 = dot(_e715, _e715);
if (_e716 < _e705) {
phi_5497_ = _e705;
phi_5495_ = _e716;
} else {
phi_5498_ = _e703;
if (_e716 < _e703) {
phi_5498_ = _e716;
}
let _e720 = phi_5498_;
phi_5497_ = _e720;
phi_5495_ = _e705;
}
let _e722 = phi_5497_;
let _e724 = phi_5495_;
local_24 = _e722;
local_25 = _e724;
continue;
} else {
break;
}
continuing {
let _e759 = local_24;
phi_5487_ = _e759;
let _e762 = local_25;
phi_5486_ = _e762;
phi_5484_ = (_e707 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e752 = local_22;
phi_5481_ = _e752;
let _e755 = local_23;
phi_5480_ = _e755;
phi_5479_ = (_e700 + 1i);
}
}
let _e728 = tpPx;
let _e732 = local_20;
let _e735 = local_21;
let _e742 = tpPx;
phi_5483_ = (_e668 * (1f - (((0.15f * _e679) * (1f - smoothstep(0f, max(0.0012f, (1.2f * _e728)), ((sqrt(_e732) - sqrt(_e735)) * 0.037037037f)))) * min(1f, (0.0018f / _e742)))));
}
let _e749 = phi_5483_;
return _e749;
}
fn tpPicture_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var sun_2: vec2<f32>;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec3<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec4<f32>;
var param_89: vec4<f32>;
var param_90: vec4<f32>;
var param_91: vec4<f32>;
var param_92: vec2<f32>;
var param_93: vec3<f32>;
var param_94: vec4<f32>;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: vec4<f32>;
var param_98: vec4<f32>;
var param_99: vec4<f32>;
var param_100: vec4<f32>;
var param_101: vec2<f32>;
var param_102: vec3<f32>;
var param_103: vec4<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: vec4<f32>;
var param_107: vec4<f32>;
var param_108: vec4<f32>;
var param_109: vec4<f32>;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: vec4<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: vec4<f32>;
var param_116: vec4<f32>;
var param_117: vec4<f32>;
var param_118: vec4<f32>;
var param_119: vec2<f32>;
var param_120: vec3<f32>;
var param_121: vec4<f32>;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: vec4<f32>;
var param_125: vec4<f32>;
var param_126: vec4<f32>;
var param_127: vec4<f32>;
var param_128: vec2<f32>;
var param_129: vec3<f32>;
var param_130: vec4<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: vec4<f32>;
var param_134: vec4<f32>;
var param_135: vec4<f32>;
var param_136: vec4<f32>;
var param_137: vec2<f32>;
var param_138: vec3<f32>;
var param_139: vec4<f32>;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: vec4<f32>;
var param_143: vec4<f32>;
var param_144: vec4<f32>;
var param_145: vec4<f32>;
var param_146: vec2<f32>;
var param_147: vec3<f32>;
var param_148: vec4<f32>;
var param_149: vec3<f32>;
var param_150: f32;
var param_151: vec4<f32>;
var param_152: vec4<f32>;
var param_153: vec4<f32>;
var param_154: vec4<f32>;
var param_155: vec2<f32>;
var param_156: vec3<f32>;
var param_157: vec4<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: vec4<f32>;
var param_161: vec4<f32>;
var param_162: vec4<f32>;
var param_163: vec4<f32>;
var param_164: vec2<f32>;
var param_165: vec3<f32>;
var param_166: vec4<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: vec4<f32>;
var param_170: vec4<f32>;
var param_171: vec4<f32>;
var param_172: vec4<f32>;
var param_173: vec2<f32>;
var param_174: vec3<f32>;
var param_175: vec4<f32>;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: vec4<f32>;
var param_179: vec4<f32>;
var param_180: vec4<f32>;
var param_181: vec4<f32>;
var param_182: vec2<f32>;
var param_183: vec3<f32>;
var param_184: vec4<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: vec4<f32>;
var param_188: vec4<f32>;
var param_189: vec4<f32>;
var param_190: vec4<f32>;
var param_191: vec2<f32>;
var param_192: vec3<f32>;
var param_193: vec4<f32>;
var param_194: vec3<f32>;
var param_195: f32;
var param_196: vec4<f32>;
var param_197: vec4<f32>;
var param_198: vec4<f32>;
var param_199: vec4<f32>;
var param_200: vec2<f32>;
var param_201: vec3<f32>;
var param_202: vec4<f32>;
var param_203: vec3<f32>;
var param_204: f32;
var param_205: vec4<f32>;
var param_206: vec4<f32>;
var param_207: vec4<f32>;
var param_208: vec4<f32>;
var param_209: vec2<f32>;
var param_210: vec3<f32>;
var param_211: vec4<f32>;
var param_212: vec3<f32>;
var param_213: f32;
var param_214: vec4<f32>;
var param_215: vec4<f32>;
var param_216: vec4<f32>;
var param_217: vec4<f32>;
var param_218: vec2<f32>;
var param_219: vec3<f32>;
var param_220: vec4<f32>;
var param_221: vec3<f32>;
var param_222: f32;
var q_4: vec2<f32>;
var d_2: vec2<f32>;
var to: vec2<f32>;
var param_223: vec3<f32>;
var param_224: f32;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: vec3<f32>;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec3<f32>;
var t: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var phi_5739_: f32;
var phi_5697_: vec3<f32>;
var phi_5698_: vec3<f32>;
var phi_5699_: vec3<f32>;
var phi_5700_: f32;
var phi_4360_: bool;
var phi_5705_: vec3<f32>;
var phi_5706_: f32;
var phi_5703_: f32;
var phi_5707_: f32;
var phi_5709_: vec3<f32>;
var phi_5719_: vec3<f32>;
var phi_5717_: vec3<f32>;
var phi_5720_: vec3<f32>;
var phi_5723_: vec3<f32>;
var phi_5741_: vec3<f32>;
let _e770 = tpE;
let _e774 = given.uLoop;
param_76 = ((0.28f - (0.08f * _e770)) * sin((6.2831855f * _e774)));
let _e778 = rot_f((&param_76));
let _e779 = tpE;
let _e782 = (_e778 * mix(vec2<f32>(-0.75f, 0.66f), vec2<f32>(0.62f, 0.78f), vec2(_e779)));
sun_2 = _e782;
let _e783 = tpE;
let _e785 = tpE;
let _e789 = given.uSpace;
let _e792 = tpE;
let _e795 = tpCue;
tpSun = (_e782 * ((mix(1.7f, 1.2f, _e783) + ((0.9f - (0.2f * _e785)) * _e789)) + ((2f - (0.7f * _e792)) * _e795)));
let _e799 = (*p_7);
let _e801 = (*p_7)[0u];
let _e803 = (*p_7)[1u];
let _e806 = (*p_7)[1u];
let _e810 = tpE;
tpP = mix(_e799, (vec2<f32>(_e801, (_e803 * 1.21f)) * (1f + (0.16f * _e806))), vec2(_e810));
tpUp = vec2<f32>(0f, 0.68f);
let _e815 = given.uOwn[7i];
phi_5739_ = 0f;
if (_e815 > 0f) {
let _e818 = (*p_7)[1u];
let _e821 = (1f - ((1.15f * _e815) * (_e818 + 0.12f)));
let _e823 = (1f / max(_e821, 0.1f));
let _e826 = (*p_7)[0u];
let _e828 = (*p_7)[1u];
tpP = vec2<f32>((_e826 * _e823), (((_e828 + (0.12f * _e815)) * _e823) * (1f + (0.7f * _e815))));
let _e837 = tpPx;
tpPx = (_e837 * min(_e823, 5f));
let _e842 = tpUp[1u];
tpUp[1u] = (_e842 * (1f + (0.75f * _e815)));
phi_5739_ = (1f - smoothstep(0.14f, 0.45f, _e821));
}
let _e845 = phi_5739_;
let _e848 = given.uOwn[6i];
let _e849 = (_e848 < 0f);
if _e849 {
let _e850 = tpE;
let _e854 = tpSun;
tpSun = (_e854 * (1f - ((1.5f * _e850) * _e848)));
}
let _e856 = tpPx;
let _e857 = tpE;
tpPxV = (_e856 * (1f + (0.5f * _e857)));
let _e862 = given.uTone;
let _e865 = tpE;
tpBlur = mix(mix(0.55f, 0.2f, _e862), mix(0.2f, 0.07f, _e862), _e865);
let _e868 = given.uLow;
tpLift = (0.8f + (0.8f * _e868));
if _e849 {
let _e871 = tpE;
let _e877 = tpLift;
tpLift = (_e877 + (((_e871 - 1f) * _e848) * (3f + _e868)));
let _e879 = tpE;
let _e885 = tpBlur;
tpBlur = (_e885 * (1f + ((0.3f - (0.6f * _e879)) * -(_e848))));
}
let _e887 = tpE;
let _e889 = tpP;
param_77 = (_e889 * 260f);
let _e891 = noise_f((&param_77));
let _e894 = tpP;
param_78 = (_e894 * 60f);
let _e896 = noise_f((&param_78));
tpFuzz = ((1f - _e887) * ((0.0035f * (_e891 - 0.5f)) + (0.002f * (_e896 - 0.5f))));
let _e903 = given.uOwn[4i];
phi_5697_ = vec3<f32>(0f, 0f, 0f);
if (abs(_e903) < 0.84f) {
let _e906 = tpP;
param_79 = _e906;
let _e907 = tpBoard_f((&param_79));
phi_5697_ = _e907;
}
let _e909 = phi_5697_;
let _e912 = given.uOwn[1i];
let _e917 = tpFuzz;
tpFuzz = (_e917 * clamp((1f - max(_e848, -(_e912))), 0f, 1f));
tpHalo = vec3<f32>(0f, 0f, 0f);
tpSl2_ = 0f;
tpN = 0f;
phi_5698_ = _e909;
if (_e903 != 0f) {
param_80 = _e909;
let _e920 = tpP;
param_81 = _e920;
param_82 = _e782;
let _e921 = tpPx;
param_83 = _e921;
let _e922 = tpGround_f((&param_80), (&param_81), (&param_82), (&param_83));
phi_5698_ = _e922;
}
let _e924 = phi_5698_;
let _e927 = given.uOwn[3i];
phi_5699_ = _e924;
if (_e927 > 0f) {
param_84 = _e924;
let _e929 = tpP;
param_85 = _e929;
param_86 = _e782;
let _e930 = tpPx;
param_87 = _e930;
let _e931 = tpLitter_f((&param_84), (&param_85), (&param_86), (&param_87));
phi_5699_ = _e931;
}
let _e933 = phi_5699_;
let _e934 = (*p_7);
let _e935 = (_e934 - vec2<f32>(-0.45f, 0.08f));
let _e937 = given.uMic;
let _e944 = (_e933 * (1f + ((0.07f * _e937) * exp((-3f * dot(_e935, _e935))))));
tpTone = _e944;
tpUnder = vec3<f32>(0f, 0f, 0f);
tpInk = vec3<f32>(0f, 0f, 0f);
tpDay = vec3<f32>(1f, 1f, 1f);
tpAo = 1f;
tpH = 0f;
tpCov = 0f;
let _e945 = tpP;
tpG = _e945;
tpC = vec4<f32>(1f, 1f, 1f, 1f);
tpMd = vec4<f32>(1f, 1f, 1f, 1f);
tpQ = vec4<f32>(1f, 1f, 1f, 1f);
let _e947 = tpB[0u];
let _e949 = tpSl[0u];
let _e951 = tpTn[1u];
param_88 = vec4<f32>(-0.45f, 0.27f, 0.8139f, -0.581f);
param_89 = vec4<f32>(0.42f, -0.5f, 0.995f, 0.0998f);
param_90 = vec4<f32>(0.075f, 0.004f, 0.3f, 0.5f);
param_91 = vec4<f32>(0.003f, 0f, 12.2f, 0.004f);
param_92 = vec2<f32>(0f, 0.1f);
param_93 = vec3<f32>(0.16f, 0.13f, 0.12f);
param_94 = vec4<f32>(1f, _e947, _e949, _e951);
let _e955 = given.uKind[0i];
param_95 = _e955;
param_96 = 0f;
tpBar_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
let _e957 = tpB[1u];
let _e959 = tpSl[1u];
let _e960 = tpTn[1u];
param_97 = vec4<f32>(-0.02f, 0.25f, 0.8776f, -0.4794f);
param_98 = vec4<f32>(0.62f, -0.42f, 0.9211f, -0.3894f);
param_99 = vec4<f32>(0.08f, 0.0048f, -0.2f, 0.5f);
param_100 = vec4<f32>(0.004f, 0f, 13.9f, 0.006f);
param_101 = vec2<f32>(0.8f, 0.3f);
param_102 = vec3<f32>(0.72f, 0.57f, 0.38f);
param_103 = vec4<f32>(-1f, _e957, _e959, _e960);
let _e964 = given.uKind[1i];
param_104 = _e964;
param_105 = 0f;
tpBar_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
let _e966 = tpB[2u];
let _e968 = tpSl[2u];
let _e970 = tpTn[2u];
param_106 = vec4<f32>(0.53f, 0.25f, 0.9131f, 0.4078f);
param_107 = vec4<f32>(-0.16f, -0.45f, 0.9759f, 0.2182f);
param_108 = vec4<f32>(0.1f, 0.0036f, 0.2f, 0.4f);
param_109 = vec4<f32>(0.003f, 3f, 14.4f, 0.006f);
param_110 = vec2<f32>(0f, 0.1f);
param_111 = vec3<f32>(0.2f, 0.22f, 0.25f);
param_112 = vec4<f32>(-0.8f, _e966, _e968, _e970);
let _e974 = given.uKind[2i];
param_113 = _e974;
param_114 = 0f;
tpBar_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
let _e976 = tpB[3u];
let _e978 = tpSl[3u];
let _e979 = tpTn[2u];
param_115 = vec4<f32>(-0.35f, -0.15f, 0.9553f, -0.2955f);
param_116 = vec4<f32>(-0.45f, -0.28f, 0.9689f, -0.2474f);
param_117 = vec4<f32>(0.08f, 0.0042f, 0.2f, 0.5f);
param_118 = vec4<f32>(0.003f, 0f, 15.8f, 0.006f);
param_119 = vec2<f32>(0.6f, 0.2f);
param_120 = vec3<f32>(0.5f, 0.33f, 0.22f);
param_121 = vec4<f32>(0.9f, _e976, _e978, _e979);
let _e983 = given.uKind[3i];
param_122 = _e983;
param_123 = 0f;
tpBar_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120), (&param_121), (&param_122), (&param_123));
let _e985 = given.uPhrase;
let _e986 = tpSl[0u];
let _e988 = tpTn[3u];
param_124 = vec4<f32>(0.79f, -0.22f, 0.2092f, 0.9779f);
param_125 = vec4<f32>(0.68f, -0.29f, 0.9888f, 0.1494f);
param_126 = vec4<f32>(0.15f, 0.027f, 0f, 0f);
param_127 = vec4<f32>(0.006f, 1f, 7.4f, 0.004f);
param_128 = vec2<f32>(0.9f, 0.05f);
param_129 = vec3<f32>(0.55f, 0.31f, 0.24f);
param_130 = vec4<f32>(0.5f, _e985, _e986, _e988);
param_131 = _e983;
param_132 = 0f;
tpBar_f((&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131), (&param_132));
let _e990 = tpSl[1u];
let _e991 = tpTn[3u];
param_133 = vec4<f32>(-0.2f, 0.1f, 0.5403f, -0.8415f);
param_134 = vec4<f32>(0.1f, -0.26f, 0.9888f, 0.1494f);
param_135 = vec4<f32>(0.12f, 0.022f, 0.25f, 0.3f);
param_136 = vec4<f32>(0.004f, 0f, 10.1f, 0.016f);
param_137 = vec2<f32>(-1f, 0.5f);
param_138 = vec3<f32>(0.56f, 0.35f, 0.23f);
param_139 = vec4<f32>(0.6f, _e985, _e990, _e991);
param_140 = _e983;
param_141 = 0f;
tpBar_f((&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140), (&param_141));
let _e994 = given.uTexture;
let _e995 = tpSl[2u];
let _e997 = tpTn[0u];
param_142 = vec4<f32>(0.66f, -0.42f, 0.9359f, -0.3523f);
param_143 = vec4<f32>(0.33f, -0.1f, 0.995f, -0.0998f);
param_144 = vec4<f32>(0.28f, 0.031f, -0.04f, 0.2f);
param_145 = vec4<f32>(0.008f, 0f, 6.6f, 0.018f);
param_146 = vec2<f32>(0.45f, 0.4f);
param_147 = vec3<f32>(0.67f, 0.5f, 0.33f);
param_148 = vec4<f32>(-0.35f, _e994, _e995, _e997);
param_149 = _e974;
param_150 = 0f;
tpBar_f((&param_142), (&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148), (&param_149), (&param_150));
let _e1000 = given.uPad;
let _e1001 = tpSl[3u];
let _e1002 = tpTn[0u];
param_151 = vec4<f32>(0.72f, -0.005f, 0.9611f, -0.2764f);
param_152 = vec4<f32>(0.835f, -0.035f, 0.7518f, -0.6594f);
param_153 = vec4<f32>(0.2f, 0.062f, -0.05f, 0.04f);
param_154 = vec4<f32>(0.01f, 1f, 3.1f, 0.005f);
param_155 = vec2<f32>(0.35f, 0f);
param_156 = vec3<f32>(0.45f, 0.48f, 0.41f);
param_157 = vec4<f32>(-0.4f, _e1000, _e1001, _e1002);
param_158 = _e964;
param_159 = 0f;
tpBar_f((&param_151), (&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158), (&param_159));
let _e1004 = tpSl[0u];
let _e1005 = tpTn[1u];
param_160 = vec4<f32>(0.44f, 0.065f, 0.9872f, -0.1593f);
param_161 = vec4<f32>(-0.4f, 0.06f, 0.8525f, -0.5227f);
param_162 = vec4<f32>(0.23f, 0.016f, 0.04f, 0.3f);
param_163 = vec4<f32>(0.016f, 3f, 9.5f, 0.01f);
param_164 = vec2<f32>(0f, 0f);
param_165 = vec3<f32>(0.21f, 0.21f, 0.225f);
param_166 = vec4<f32>(0.3f, _e994, _e1004, _e1005);
param_167 = _e974;
param_168 = 0f;
tpBar_f((&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165), (&param_166), (&param_167), (&param_168));
let _e1008 = given.uDrone;
let _e1009 = tpSl[1u];
let _e1010 = tpTn[1u];
param_169 = vec4<f32>(0.37f, -0.135f, 0.8419f, -0.5396f);
param_170 = vec4<f32>(0.16f, 0.14f, 0.9394f, -0.3429f);
param_171 = vec4<f32>(0.44f, 0.035f, 0.02f, 0.12f);
param_172 = vec4<f32>(0.012f, 0f, 2.7f, 0.012f);
param_173 = vec2<f32>(0.2f, 0.05f);
param_174 = vec3<f32>(0.34f, 0.235f, 0.175f);
param_175 = vec4<f32>(-0.3f, _e1008, _e1009, _e1010);
param_176 = _e955;
param_177 = 0f;
tpBar_f((&param_169), (&param_170), (&param_171), (&param_172), (&param_173), (&param_174), (&param_175), (&param_176), (&param_177));
let _e1012 = tpSl[2u];
let _e1013 = tpTn[2u];
param_178 = vec4<f32>(0.6f, -0.29f, 0.557f, 0.8305f);
param_179 = vec4<f32>(0.5f, 0.24f, 0.9131f, 0.4078f);
param_180 = vec4<f32>(0.22f, 0.094f, 0.06f, 0f);
param_181 = vec4<f32>(0.022f, 2f, 1.3f, 0f);
param_182 = vec2<f32>(0f, 0f);
param_183 = vec3<f32>(0.36f, 0.4f, 0.44f);
param_184 = vec4<f32>(0.25f, _e1008, _e1012, _e1013);
param_185 = _e955;
param_186 = 0f;
tpBar_f((&param_178), (&param_179), (&param_180), (&param_181), (&param_182), (&param_183), (&param_184), (&param_185), (&param_186));
let _e1015 = tpSl[3u];
let _e1016 = tpTn[2u];
param_187 = vec4<f32>(0.205f, 0f, 0.6675f, -0.7446f);
param_188 = vec4<f32>(-0.02f, 0.36f, 0.9872f, 0.1593f);
param_189 = vec4<f32>(0.34f, 0.021f, 0.05f, -0.3f);
param_190 = vec4<f32>(0.024f, 0f, 5.2f, 0.03f);
param_191 = vec2<f32>(-0.6f, 0.6f);
param_192 = vec3<f32>(0.82f, 0.71f, 0.55f);
param_193 = vec4<f32>(0.28f, _e994, _e1015, _e1016);
param_194 = _e974;
param_195 = 0f;
tpBar_f((&param_187), (&param_188), (&param_189), (&param_190), (&param_191), (&param_192), (&param_193), (&param_194), (&param_195));
let _e1018 = tpSl[0u];
let _e1019 = tpTn[3u];
param_196 = vec4<f32>(0.09f, -0.225f, 0.9131f, -0.4078f);
param_197 = vec4<f32>(0.27f, 0.46f, 0.8139f, -0.581f);
param_198 = vec4<f32>(0.25f, 0.033f, 0f, 0f);
param_199 = vec4<f32>(0.01f, 3f, 8.8f, 0.024f);
param_200 = vec2<f32>(0.5f, 0.6f);
param_201 = vec3<f32>(0.86f, 0.8f, 0.7f);
param_202 = vec4<f32>(-0.35f, _e985, _e1018, _e1019);
param_203 = _e983;
param_204 = 0f;
tpBar_f((&param_196), (&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203), (&param_204));
let _e1021 = tpSl[1u];
let _e1022 = tpTn[3u];
param_205 = vec4<f32>(0.21f, -0.385f, 0.9801f, 0.1987f);
param_206 = vec4<f32>(0.68f, 0.48f, 0.9759f, -0.2182f);
param_207 = vec4<f32>(0.19f, 0.054f, 0.32f, 0.1f);
param_208 = vec4<f32>(0.005f, 3f, 4.9f, 0.007f);
param_209 = vec2<f32>(0f, 0.4f);
param_210 = vec3<f32>(0.67f, 0.665f, 0.64f);
param_211 = vec4<f32>(-0.4f, _e1000, _e1021, _e1022);
param_212 = _e964;
param_213 = 0f;
tpBar_f((&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210), (&param_211), (&param_212), (&param_213));
let _e1024 = tpSl[2u];
let _e1025 = tpTn[0u];
param_214 = vec4<f32>(0.24f, -0.05f, 0.9801f, -0.1987f);
param_215 = vec4<f32>(-0.61f, 0.325f, 0.9553f, 0.2955f);
param_216 = vec4<f32>(0.125f, 0.0056f, 0.2f, 0.6f);
param_217 = vec4<f32>(0.03f, 0f, 17.6f, 0.007f);
param_218 = vec2<f32>(0f, 0f);
param_219 = vec3<f32>(0.66f, 0.27f, 0.17f);
param_220 = vec4<f32>(0f, 0f, _e1024, _e1025);
let _e1029 = given.uKind[4i];
param_221 = _e1029;
param_222 = 1f;
tpBar_f((&param_214), (&param_215), (&param_216), (&param_217), (&param_218), (&param_219), (&param_220), (&param_221), (&param_222));
let _e1031 = given.uLevel;
let _e1035 = given.uCue;
let _e1041 = tpE;
let _e1044 = tpE;
let _e1048 = (mix(vec3<f32>(0.88f, 0.79f, 0.69f), vec3<f32>(0.86f, 0.79f, 0.71f), vec3(_e1041)) * (mix(0.62f, 0.66f, _e1044) + (0.1f * _e1035)));
let _e1049 = tpCov;
if (_e1049 > 0f) {
let _e1051 = tpQ;
let _e1052 = _e1051.xy;
q_4 = _e1052;
let _e1053 = tpMd;
let _e1054 = _e1053.zw;
d_2 = _e1054;
let _e1057 = d_2[0u];
let _e1059 = sun_2[1u];
let _e1062 = d_2[1u];
let _e1064 = sun_2[0u];
let _e1067 = vec2<f32>(dot(_e782, _e1054), ((_e1057 * _e1059) - (_e1062 * _e1064)));
to = _e1067;
let _e1069 = tpC[3u];
let _e1070 = step(3.5f, _e1069);
let _e1071 = tpTone;
param_223 = _e1071;
let _e1073 = tpMd[0u];
param_224 = _e1073;
let _e1075 = tpMd[1u];
param_225 = _e1075;
param_226 = _e1052;
let _e1077 = tpQ[2u];
param_227 = _e1077;
let _e1079 = tpQ[3u];
param_228 = _e1079;
let _e1080 = tpInk;
param_229 = _e1080;
let _e1081 = tpStuff_f((&param_223), (&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
let _e1083 = tpC[2u];
let _e1085 = q_4[0u];
let _e1087 = tpQ[2u];
let _e1090 = q_4[1u];
let _e1093 = tpC[0u];
if ((abs(_e1085) - _e1087) > (abs(_e1090) - _e1093)) {
let _e1096 = q_4[0u];
let _e1099 = to[0u];
let _e1101 = tpE;
phi_5700_ = ((sign(_e1096) * _e1099) * (1f - _e1101));
} else {
let _e1104 = q_4[1u];
let _e1107 = to[1u];
let _e1108 = tpE;
phi_5700_ = (sign(_e1104) * mix(_e1107, 1f, _e1108));
}
let _e1112 = phi_5700_;
let _e1113 = (_e1083 * _e1112);
let _e1116 = given.uOwn[2i];
let _e1117 = (_e1116 < 0f);
phi_4360_ = _e1117;
if !(_e1117) {
let _e1121 = given.uOwn[5i];
phi_4360_ = (_e1121 > 0f);
}
let _e1124 = phi_4360_;
phi_5705_ = _e1081;
if _e1124 {
let _e1125 = tpTone;
let _e1128 = given.uOwn[5i];
phi_5705_ = mix(_e1081, _e1125, vec3((0.7f * max(_e1128, 0f))));
}
let _e1134 = phi_5705_;
let _e1136 = tpC[1u];
let _e1138 = q_4[0u];
let _e1140 = tpQ[2u];
let _e1143 = to[0u];
let _e1145 = (1f - ((((1.9f * _e1136) * _e1138) / _e1140) * _e1143));
let _e1146 = d_2[0u];
let _e1149 = tpC[1u];
let _e1151 = q_4[0u];
phi_5706_ = _e1145;
phi_5703_ = (select(-1f, 1f, (_e1146 < 0f)) * dot(vec2<f32>(((-2f * _e1149) * _e1151), 1f), _e1067));
if _e1117 {
let _e1156 = d_2[0u];
let _e1159 = tpC[1u];
let _e1161 = q_4[0u];
let _e1163 = tpSl2_;
let _e1168 = tpSl2_;
let _e1169 = tpSl2_;
let _e1174 = tpSl2_;
let _e1177 = to[0u];
phi_5706_ = (_e1145 * (1f + ((0.14f * clamp(_e1174, -1.5f, 1.5f)) * _e1177)));
phi_5703_ = ((select(-1f, 1f, (_e1156 < 0f)) * dot(vec2<f32>((((-2f * _e1159) * _e1161) - _e1163), 1f), _e1067)) / sqrt((1f + (_e1168 * _e1169))));
}
let _e1182 = phi_5706_;
let _e1184 = phi_5703_;
let _e1185 = q_4[1u];
let _e1186 = tpC[0u];
let _e1187 = (_e1185 + _e1186);
let _e1194 = tpDay;
let _e1200 = tpDay;
let _e1206 = tpC[3u];
let _e1212 = tpDay;
let _e1217 = tpAo;
let _e1219 = tpE;
if (_e1113 > 0f) {
let _e1224 = tpE;
phi_5707_ = (0.25f + (0.3f * _e1224));
} else {
phi_5707_ = 0.45f;
}
let _e1228 = phi_5707_;
let _e1233 = tpE;
let _e1235 = tpDay;
let _e1240 = given.uHits;
let _e1244 = given.uEnergy;
let _e1249 = (((_e1134 * mix(((vec3(_e1182) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - _e1212) * _e1048))) * _e1217), (((vec3<f32>(0.6f, 0.62f, 0.66f) + vec3((0.18f * exp((_e1187 * -20f))))) + ((_e1194 * 0.62f) * max(_e1184, 0f))) + (((((vec3<f32>(0.25f, 0.25f, 0.25f) + _e1134) * _e1200) * max(-(_e1184), 0f)) * 0.65f) * (_e1206 - (4f * _e1070)))), vec3(_e1219))) * (1f + (_e1228 * _e1113))) + (((vec3<f32>(0.05f, 0.05f, 0.05f) + (_e1235 * (0.1f * _e1233))) * max(_e1113, 0f)) + ((vec3<f32>(0.5f, 0.34f, 0.16f) * (_e1070 * _e1240)) * (0.5f + (0.5f * _e1244)))));
let _e1252 = given.uOwn[5i];
phi_5709_ = _e1249;
if (_e1252 > 0f) {
let _e1255 = tpC[2u];
let _e1257 = tpDay;
let _e1261 = tpInk;
let _e1263 = tpQ[3u];
let _e1266 = tpDay;
let _e1269 = q_4[0u];
let _e1271 = q_4[1u];
let _e1274 = tpMd[1u];
phi_5709_ = mix(_e1249, ((((_e1249 * 0.9f) + ((vec3<f32>(0.3f, 0.3f, 0.3f) + _e1257) * (0.16f * _e1255))) + (((_e1261 * 0.16f) * (0.3f + _e1263)) * _e1266)) + vec3((0.05f * (1f - smoothstep(0f, 0.25f, abs((fract((((_e1269 * 1.7f) + (_e1271 * 3f)) + _e1274)) - 0.5f))))))), vec3(_e1252));
}
let _e1287 = phi_5709_;
let _e1288 = (_e848 > 0f);
phi_5719_ = _e1287;
if _e1288 {
let _e1289 = tpInk;
param_230 = _e1289;
let _e1290 = tpGrey_f((&param_230));
let _e1292 = tpInk;
let _e1294 = tpC[2u];
let _e1297 = tpQ[3u];
param_231 = _e1287;
let _e1301 = tpGrey_f((&param_231));
let _e1305 = tpQ[3u];
let _e1308 = q_4[1u];
let _e1310 = tpC[0u];
let _e1316 = tpInk;
phi_5719_ = mix(_e1287, (((mix(vec3(_e1290), _e1292, vec3<f32>(0.85f, 0.85f, 0.85f)) * ((0.4f + (0.2f * _e1294)) + (0.75f * _e1297))) * (0.75f + (0.35f * _e1301))) + (mix(_e1316, vec3<f32>(0.9f, 0.9f, 0.9f), vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.04f + (0.3f * _e1305)) * (1f - smoothstep(0f, 1f, (abs(_e1308) / max(_e1310, 0.001f))))))), vec3(_e848));
}
let _e1323 = phi_5719_;
if _e1288 {
let _e1324 = tpUnder;
let _e1328 = tpHalo;
phi_5717_ = ((_e1324 * (1f - (0.9f * _e848))) + (_e1328 * (vec3<f32>(0.3f, 0.3f, 0.3f) + _e944)));
} else {
let _e1332 = tpUnder;
phi_5717_ = _e1332;
}
let _e1334 = phi_5717_;
let _e1335 = tpCov;
phi_5720_ = mix(_e1334, _e1323, vec3(_e1335));
} else {
let _e1338 = tpDay;
let _e1342 = tpAo;
phi_5720_ = (_e944 * ((vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - _e1338) * _e1048)) * _e1342));
}
let _e1346 = phi_5720_;
let _e1348 = tpCov;
phi_5723_ = _e1346;
if ((_e848 > 0f) && (_e1348 <= 0f)) {
let _e1354 = tpHalo;
phi_5723_ = ((_e1346 * (1f - (0.9f * _e848))) + (_e1354 * (vec3<f32>(0.3f, 0.3f, 0.3f) + _e944)));
}
let _e1359 = phi_5723_;
let _e1360 = (*p_7);
let _e1364 = (*p_7);
let _e1365 = (*p_7);
let _e1370 = (_e1359 * (mix(vec3<f32>(0.99f, 0.99f, 0.99f), vec3<f32>(1.02f, 0.955f, 0.85f), vec3(clamp(((0.15f + (0.2f * _e1031)) + (0.5f * _e1035)), 0f, 1f))) * ((1f + (0.1f * dot(_e1360, _e782))) - (0.06f * dot(_e1364, _e1365)))));
phi_5741_ = _e1370;
if (_e845 > 0f) {
param_232 = _e944;
let _e1372 = tpGrey_f((&param_232));
phi_5741_ = mix(_e1370, ((mix(vec3(_e1372), _e944, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.9f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((_e845 * _e815)));
}
let _e1381 = phi_5741_;
param_233 = -0.42f;
let _e1382 = rot_f((&param_233));
let _e1383 = (*p_7);
let _e1384 = tpE;
let _e1389 = given.uHits;
t = (_e1382 * ((_e1383 - mix(vec2<f32>(0.1f, 0.1f), vec2<f32>(-0.2f, -0.24f), vec2(_e1384))) - (vec2<f32>(-0.45f, 0.1f) * (1f - _e1389))));
let _e1395 = t[1u];
param_234 = (abs(_e1395) - 0.045f);
param_235 = 0.02f;
let _e1398 = tpSoft_f((&param_234), (&param_235));
let _e1400 = t[0u];
param_236 = (abs(_e1400) - 0.24f);
param_237 = 0.05f;
let _e1403 = tpSoft_f((&param_236), (&param_237));
let _e1410 = given.uEnergy;
return mix(_e1381, min(((_e1381 * vec3<f32>(1.26f, 1.18f, 1.06f)) + vec3<f32>(0.06f, 0.035f, 0.01f)), vec3<f32>(1f, 0.965f, 0.88f)), vec3((((_e1398 * _e1403) * _e1389) * (0.6f + (0.4f * _e1410)))));
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_238: vec2<f32>;
let _e606 = given.uRes[0u];
let _e609 = given.uRes[1u];
let _e613 = clamp(((1.2f - (_e606 / _e609)) * 1.6666666f), 0f, 1f);
let _e615 = (1f + (0.55f * _e613));
let _e616 = (*p_8);
(*p_8) = ((_e616 * _e615) + vec2<f32>((0.28f * _e613), 0f));
tpPx = (_e615 / _e609);
let _e623 = given.uEnergy;
tpGain = (0.55f + _e623);
let _e626 = given.uHits;
tpKick = ((4f * _e626) * (1f - _e626));
let _e631 = given.uCue;
tpCue = ((4f * _e631) * (1f - _e631));
let _e636 = given.uTime;
let _e642 = given.uTravel;
tpSl = ((sin(((vec4<f32>(0.043f, 0.037f, 0.051f, 0.033f) * _e636) + vec4<f32>(0.6f, 2.9f, 4.4f, 1.7f))) * 0.022f) + (sin(((vec4<f32>(0.11f, 0.09f, 0.07f, 0.13f) * _e642) + vec4<f32>(1.3f, 5.2f, 3.1f, 0.2f))) * 0.026f));
tpTn = (sin(((vec4<f32>(0.031f, 0.027f, 0.036f, 0.023f) * _e636) + vec4<f32>(2f, 0.4f, 5.1f, 3.3f))) * 0.022f);
let _e654 = given.uBands[1i];
let _e657 = given.uBands[4i];
let _e660 = given.uBands[7i];
let _e663 = given.uBands[11i];
let _e667 = given.uKeys;
tpB = ((vec4<f32>(_e654, _e657, _e660, _e663) * 0.65f) + vec4((0.6f * _e667)));
let _e672 = given.uVar;
tpE = step(0.5f, _e672);
let _e674 = (*p_8);
param_238 = _e674;
let _e675 = tpPicture_f((&param_238));
return _e675;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_239: f32;
var phi_5742_: f32;
let _e606 = given.uStand[0u];
param_239 = _e606;
let _e607 = rot_f((&param_239));
let _e608 = (*p_9);
(*p_9) = (_e607 * _e608);
let _e612 = given.uBend[0u];
if (_e612 > 1.5f) {
let _e614 = (6.2831855f / _e612);
let _e615 = (*p_9);
let _e616 = length(_e615);
if (_e616 > 0.00001f) {
let _e619 = (*p_9)[1u];
let _e621 = (*p_9)[0u];
phi_5742_ = atan2(_e619, _e621);
} else {
phi_5742_ = 0f;
}
let _e624 = phi_5742_;
let _e631 = abs(((_e624 - (floor((_e624 / _e614)) * _e614)) - (3.1415927f / _e612)));
(*p_9) = (vec2<f32>(cos(_e631), sin(_e631)) * _e616);
}
let _e638 = given.uBend[1u];
let _e640 = (*p_9);
let _e641 = (*p_9);
let _e646 = (*p_9);
(*p_9) = (_e646 * max(0.2f, (1f + ((0.55f * _e638) * dot(_e640, _e641)))));
let _e650 = given.uBend[2u];
let _e653 = (*p_9)[1u];
let _e656 = given.uTime;
let _e660 = (*p_9)[1u];
let _e668 = (*p_9)[0u];
let _e673 = (*p_9)[0u];
let _e682 = (*p_9);
(*p_9) = (_e682 + (vec2<f32>((sin(((_e653 * 9f) + (_e656 * 0.53f))) + (0.6f * sin(((_e660 * 21f) - (_e656 * 0.71f))))), (sin(((_e668 * 8f) - (_e656 * 0.47f))) + (0.6f * sin(((_e673 * 19f) + (_e656 * 0.67f)))))) * (0.02f * _e650)));
let _e684 = (*p_9);
let _e687 = given.uStand[3u];
let _e691 = given.uStand;
return ((_e684 / vec2(_e687)) + _e691.yz);
}
fn main_1() {
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec3<f32>;
var param_243: vec2<f32>;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: vec2<f32>;
var phi_5474_: vec2<f32>;
var phi_5475_: vec3<f32>;
let _e611 = gl_FragCoord_1[0u];
let _e614 = given.uRes[1u];
let _e616 = gl_FragCoord_1[1u];
let _e618 = gl_FragCoord_1;
let _e623 = vec4<f32>(_e611, (_e614 - _e616), _e618.z, _e618.w).xy;
let _e625 = given.uRes;
let _e629 = ((_e623 - (_e625 * 0.5f)) / vec2(_e614));
let _e631 = given.uSize;
let _e634 = (_e629 / vec2((0.5f + _e631)));
let _e636 = given.uWorld;
let _e637 = (_e636 > 0.5f);
phi_5474_ = _e634;
if _e637 {
param_240 = _e634;
let _e638 = worldStand_f((&param_240));
phi_5474_ = _e638;
}
let _e640 = phi_5474_;
param_241 = _e640;
let _e641 = render_f((&param_241));
let _e642 = max(_e641, vec3<f32>(0f, 0f, 0f));
phi_5475_ = _e642;
if _e637 {
param_242 = _e642;
param_243 = _e629;
let _e643 = worldColour_f((&param_242), (&param_243));
phi_5475_ = _e643;
}
let _e645 = phi_5475_;
param_244 = _e645;
let _e647 = given.uHue;
param_245 = _e647;
let _e648 = hueShift_f((&param_244), (&param_245));
param_246 = _e648;
let _e649 = grade_f((&param_246));
let _e651 = given.uTime;
param_247 = (_e623 + vec2((fract(_e651) * 91.7f)));
let _e656 = hash21_f((&param_247));
let _e661 = clamp((_e649 + vec3(((_e656 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e661.x, _e661.y, _e661.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
