const table_0: array<vec3<f32>, 12> = array<vec3<f32>, 12>(vec3<f32>(-0.291f, 0.12f, 0.143f), vec3<f32>(-0.137f, 0.053f, 0.125f), vec3<f32>(0.123f, 0.076f, 0.148f), vec3<f32>(0.331f, 0.113f, 0.121f), vec3<f32>(-0.349f, 0.002f, 0.144f), vec3<f32>(-0.18f, -0.059f, 0.111f), vec3<f32>(0.186f, 0.011f, 0.173f), vec3<f32>(0.33f, -0.022f, 0.085f), vec3<f32>(-0.499f, -0.137f, 0.091f), vec3<f32>(-0.111f, -0.136f, 0.163f), vec3<f32>(0.123f, -0.082f, 0.124f), vec3<f32>(0.464f, -0.155f, 0.128f));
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
var<private> wmGlow: f32;
var<private> wmPp: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> wmK: array<f32, 5>;
var<private> wmPh: array<f32, 5>;
var<private> wmR: f32;
var<private> wmD: array<f32, 5>;
var<private> wmZ: array<f32, 5>;
var<private> wmY: array<f32, 5>;
var<private> wmL: f32;
var<private> wmPx: f32;
var<private> wmDark: f32;
var<private> wmDay: f32;
var<private> wmCard: f32;
var<private> wmFog: f32;
var<private> wmTint: array<vec3<f32>, 5>;
var<private> wmLv: array<f32, 5>;
var<private> wmDye: f32;
var<private> wmBare: f32;
var<private> wmLow: f32;
var<private> wmSl: f32;
var<private> wmFoc: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e571 = (*p);
(*p) = fract((_e571 * vec2<f32>(105.354f, 406.228f)));
let _e574 = (*p);
let _e575 = (*p);
let _e578 = (*p);
(*p) = (_e578 + vec2(dot(_e574, (_e575 + vec2<f32>(47.04f, 47.04f)))));
let _e582 = (*p)[0u];
let _e584 = (*p)[1u];
return fract((_e582 * _e584));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e571 = (*c);
let _e579 = (*c)[2u];
let _e583 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e571.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e583)) * _e579);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e573 = (*c_1);
let _e578 = (*c_1);
let _e584 = (*c_1)[2u];
let _e586 = (*c_1)[1u];
let _e589 = mix(vec4<f32>(_e573.z, _e573.y, -1f, 0.6666667f), vec4<f32>(_e578.y, _e578.z, 0f, -0.33333334f), vec4(step(_e584, _e586)));
q = _e589;
let _e592 = (*c_1)[0u];
let _e597 = (*c_1)[0u];
let _e602 = q[0u];
let _e603 = (*c_1)[0u];
r = mix(vec4<f32>(_e589.x, _e589.y, _e589.w, _e592), vec4<f32>(_e597, _e589.y, _e589.z, _e589.x), vec4(step(_e602, _e603)));
let _e608 = r[0u];
let _e610 = r[3u];
let _e612 = r[1u];
let _e614 = (_e608 - min(_e610, _e612));
let _e616 = r[2u];
let _e617 = r[3u];
let _e618 = r[1u];
let _e625 = r[0u];
let _e628 = r[0u];
return vec3<f32>(abs((_e616 + ((_e617 - _e618) / ((6f * _e614) + 0.000001f)))), (_e614 / (_e625 + 0.000001f)), _e628);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6510_: bool;
let _e575 = given.uCalm;
let _e576 = (_e575 <= 0f);
phi_6510_ = _e576;
if _e576 {
let _e578 = given.uPull;
phi_6510_ = (_e578 <= 0f);
}
let _e581 = phi_6510_;
if _e581 {
let _e582 = (*c_2);
return _e582;
}
let _e583 = (*c_2);
param = _e583;
let _e584 = gradeToHsv_f((&param));
h = _e584;
let _e586 = given.uArcMid;
let _e588 = given.uArcWide;
let _e590 = h[0u];
let _e598 = h[1u];
let _e601 = h[2u];
param_1 = vec3<f32>(fract((_e586 + (_e588 * sin((6.2831855f * (_e590 - 0.32f)))))), (_e598 * 0.9f), _e601);
let _e603 = gradeToRgb_f((&param_1));
let _e604 = (*c_2);
let _e606 = given.uPull;
(*c_2) = mix(_e604, _e603, vec3(_e606));
let _e609 = (*c_2);
let _e611 = (*c_2);
(*c_2) = mix(_e611, vec3(dot(_e609, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e575));
let _e615 = min(_e575, 0.5f);
let _e616 = (*c_2);
return ((_e616 * (1f - (0.2f * _e615))) + vec3((0.024f * _e615)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e572 = (*turn);
let _e573 = (_e572 * 6.2831855f);
let _e574 = cos(_e573);
let _e575 = (*c_3);
let _e577 = (*c_3);
let _e582 = (*c_3);
return (((_e575 * _e574) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e577) * sin(_e573))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e582)) * (1f - _e574)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e571 = (*c_4);
return dot(_e571, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7037_: f32;
var phi_7038_: vec3<f32>;
var phi_7039_: f32;
let _e575 = (*c_5);
let _e579 = given.uTouch[0u];
(*c_5) = (min(_e575, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e579)));
let _e583 = (*c_5);
let _e586 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e583, vec3((1f + (select(1.1f, 0.7f, (_e586 < 0f)) * _e586)))), vec3<f32>(0f, 0f, 0f));
let _e594 = (*c_5);
param_2 = _e594;
let _e595 = worldLight_f((&param_2));
let _e598 = given.uTouch[3u];
phi_7037_ = _e595;
if (_e598 > 0f) {
let _e600 = (*c_5);
(*c_5) = max((_e600 + vec3((_e598 * (1f - (2f * min(_e595, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e608 = (*c_5);
param_3 = _e608;
let _e609 = worldLight_f((&param_3));
phi_7037_ = _e609;
}
let _e611 = phi_7037_;
let _e613 = given.uToned;
if (_e613 > 0f) {
let _e615 = clamp(_e611, 0f, 1f);
if (_e615 < 0.5f) {
let _e619 = given.uTones[0i];
let _e622 = given.uTones[1i];
phi_7038_ = mix(_e619, _e622, vec3(smoothstep(0f, 0.5f, _e615)));
} else {
let _e628 = given.uTones[1i];
let _e631 = given.uTones[2i];
phi_7038_ = mix(_e628, _e631, vec3(smoothstep(0.5f, 1f, _e615)));
}
let _e636 = phi_7038_;
let _e637 = (*c_5);
(*c_5) = mix(_e637, _e636, vec3(_e613));
}
let _e640 = (*c_5);
param_4 = _e640;
let _e641 = worldLight_f((&param_4));
let _e643 = (*c_5);
let _e646 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e641), _e643, vec3((1f + (select(1.2f, 1f, (_e646 < 0f)) * _e646)))), vec3<f32>(0f, 0f, 0f));
let _e656 = given.uMist[3u];
if (_e656 > 0f) {
let _e659 = (*p_1)[1u];
let _e661 = clamp((0.5f + _e659), 0f, 1f);
let _e663 = given.uMistFrom;
if (_e663 < 0f) {
phi_7039_ = mix(1f, (1f - _e661), -(_e663));
} else {
phi_7039_ = mix(1f, _e661, _e663);
}
let _e670 = phi_7039_;
let _e671 = (*c_5);
let _e673 = given.uMist;
(*c_5) = mix(_e671, _e673.xyz, vec3(clamp((_e656 * mix(1f, (1.4f * _e670), abs(_e663))), 0f, 1f)));
}
let _e682 = (*c_5);
let _e684 = given.uEdge;
let _e685 = (*p_1);
return (_e682 * (1f - (_e684 * smoothstep(0.3f, 1.05f, length((_e685 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e571 = (*light);
(*light) = max(_e571, vec3<f32>(0f, 0f, 0f));
let _e573 = (*light);
let _e574 = (*light);
let _e578 = (*light);
(*light) = ((_e573 * (vec3<f32>(1f, 1f, 1f) + (_e574 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e578));
let _e581 = (*light);
return pow(_e581, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn wmF_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e573 = (*a);
let _e574 = (*b);
let _e575 = (*x);
return (1f - smoothstep(_e573, _e574, _e575));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e571 = (*x_1);
let _e573 = (clamp(_e571, 0f, 1f) * 15f);
let _e575 = i32(floor(_e573));
let _e578 = given.uBands[_e575];
let _e583 = given.uBands[min((_e575 + 1i), 15i)];
return mix(_e578, _e583, fract(_e573));
}
fn wmLamp_f(x_2: ptr<function, f32>) -> f32 {
var param_5: f32;
let _e572 = (*x_2);
param_5 = ((_e572 * 0.43478262f) + 0.5f);
let _e575 = band_f((&param_5));
let _e577 = given.uTime;
let _e579 = (*x_2);
let _e584 = given.uLevel;
let _e589 = given.uEnergy;
let _e594 = given.uHigh;
let _e600 = wmGlow;
return ((((0.5f + (0.75f * _e584)) + ((0.55f * _e575) * (0.5f + _e589))) * (1f + ((0.04f + (0.2f * _e594)) * sin(((_e577 * 4.7f) + (_e579 * 9f)))))) * _e600);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e571 = (*a_1);
let _e572 = cos(_e571);
let _e573 = (*a_1);
let _e574 = sin(_e573);
return mat2x2<f32>(vec2<f32>(_e572, -(_e574)), vec2<f32>(_e574, _e572));
}
fn wmSnow_f(p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_6: vec2<f32>;
var o: vec2<f32>;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var phi_7019_: vec3<f32>;
var phi_7018_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
phi_7019_ = vec3<f32>(0f, 0f, 0f);
phi_7018_ = 0i;
loop {
let _e579 = phi_7019_;
let _e581 = phi_7018_;
local = _e579;
if (_e581 < 4i) {
let _e583 = f32(_e581);
let _e585 = (7f + (4.5f * _e583));
let _e586 = (*p_2);
let _e590 = given.uTime;
let _e600 = ((_e586 * _e585) + vec2<f32>(((_e583 * 3.7f) + (0.35f * sin(((_e590 * 0.23f) + _e583)))), (_e590 * (0.5f + (0.09f * _e583)))));
let _e601 = floor(_e600);
param_6 = (_e601 + vec2((_e583 * 17f)));
let _e605 = hash21_f((&param_6));
o = ((((_e600 - _e601) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e605, fract((_e605 * 57.3f))) - vec2<f32>(0.5f, 0.5f)) * 0.5f)) - (vec2<f32>(sin(((_e590 * (0.6f + _e605)) + (_e605 * 40f))), 0f) * 0.12f));
let _e630 = (0.35f + (0.65f * abs(sin(((_e590 * (0.5f + (0.7f * _e605))) + (_e605 * 60f))))));
let _e634 = (0.07f + (0.06f * fract((_e605 * 31f))));
param_7 = ((_e605 * 6f) + ((_e590 * 0.2f) * (_e605 - 0.5f)));
let _e640 = rot_f((&param_7));
let _e641 = o;
o = (_e640 * _e641);
let _e644 = o[1u];
o[1u] = (_e644 / _e630);
let _e648 = given.uRes[1u];
let _e649 = (_e585 / _e648);
let _e653 = o[0u];
let _e655 = o[1u];
param_8 = (_e634 - _e649);
param_9 = (_e634 + _e649);
param_10 = max(abs(_e653), abs(_e655));
let _e658 = wmF_f((&param_8), (&param_9), (&param_10));
let _e663 = given.uOwn[7i];
let _e674 = (*p_2)[0u];
param_11 = (_e674 * 1.6f);
let _e676 = wmLamp_f((&param_11));
let _e680 = (*p_2)[1u];
let _e687 = given.uMid;
let _e690 = wmDark;
let _e695 = wmDay;
let _e700 = given.uKeys;
local_1 = (_e579 + (((((((vec3<f32>(1f, 0.6f, 0.28f) * _e676) * 0.5f) * exp(((-0.35f - _e680) * 2.2f))) + (vec3<f32>(0.5f, 0.68f, 0.95f) * ((0.22f + (0.3f * _e687)) + (0.3f * _e690)))) + vec3((_e695 * 0.45f))) + vec3((0.3f * _e700))) * (((_e658 * step(fract((_e605 * 91f)), (_e663 * 0.5f))) * (0.25f + (0.75f * _e630))) * mix(1f, 0.55f, (_e583 * 0.33333334f)))));
continue;
} else {
break;
}
continuing {
let _e711 = local_1;
phi_7019_ = _e711;
phi_7018_ = (_e581 + 1i);
}
}
let _e708 = local;
return _e708;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e576 = (*p_3);
let _e577 = floor(_e576);
let _e578 = (*p_3);
let _e579 = fract(_e578);
f = ((_e579 * _e579) * (vec2<f32>(3f, 3f) - (_e579 * 2f)));
param_12 = _e577;
let _e584 = hash21_f((&param_12));
param_13 = (_e577 + vec2<f32>(1f, 0f));
let _e586 = hash21_f((&param_13));
let _e588 = f[0u];
param_14 = (_e577 + vec2<f32>(0f, 1f));
let _e591 = hash21_f((&param_14));
param_15 = (_e577 + vec2<f32>(1f, 1f));
let _e593 = hash21_f((&param_15));
let _e594 = f[0u];
let _e597 = f[1u];
return mix(mix(_e584, _e586, _e588), mix(_e591, _e593, _e594), _e597);
}
fn wmHouse_f(c_6: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, d: ptr<function, f32>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var s: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var phi_7011_: vec3<f32>;
var phi_7012_: f32;
var phi_7014_: vec3<f32>;
let _e617 = given.uRes[1u];
let _e619 = wmPp;
let _e620 = ((1.5f / _e617) * _e619);
let _e622 = (*p_4)[0u];
let _e625 = (*p_4)[1u];
q_1 = vec2<f32>(abs(_e622), _e625);
let _e627 = (*p_4)[0u];
param_16 = (_e627 * 1.2f);
let _e629 = wmLamp_f((&param_16));
let _e630 = clamp(_e629, 0f, 1f);
let _e631 = (*p_4)[1u];
let _e635 = exp(((-0.34f - _e631) * 4.2f));
let _e636 = (*d);
param_17 = 0f;
param_18 = 0.075f;
let _e640 = (*d);
param_19 = _e640;
let _e641 = wmF_f((&param_17), (&param_18), (&param_19));
let _e643 = (0.5f + ((0.5f * cos((_e636 * 190f))) * _e641));
let _e644 = (*p_4);
param_20 = (_e644 * vec2<f32>(9f, 60f));
let _e646 = noise_f((&param_20));
let _e651 = ((vec3<f32>(0.1f, 0.062f, 0.036f) * (0.7f + (0.5f * _e646))) * mix(0.35f, 1f, _e643));
let _e652 = wmCard;
phi_7011_ = _e651;
if (_e652 > 0f) {
let _e656 = wmCard;
phi_7011_ = mix(_e651, (vec3<f32>(0.44f, 0.396f, 0.3135f) * mix(0.7f, 1f, _e643)), vec3(_e656));
}
let _e660 = phi_7011_;
let _e663 = (*d);
let _e664 = max(_e663, 0f);
let _e671 = wmCard;
let _e673 = wmDark;
let _e677 = (*d);
let _e678 = max(_e677, 0f);
let _e686 = ((vec3<f32>(0.5f, 0.204f, 0.0448f) * _e630) * _e635);
let _e689 = (*d);
param_21 = 0f;
param_22 = ((_e620 * 2f) + 0.003f);
param_23 = abs((_e689 - 0.004f));
let _e692 = wmF_f((&param_21), (&param_22), (&param_23));
let _e697 = q_1[1u];
if (_e697 > 0.2f) {
let _e700 = q_1[0u];
phi_7012_ = _e700;
} else {
let _e701 = q_1[1u];
phi_7012_ = (_e701 + 0.1f);
}
let _e704 = phi_7012_;
let _e710 = (*d);
param_24 = 0.002f;
param_25 = 0.008f;
param_26 = length(vec2<f32>((abs((fract((_e704 * 50f)) - 0.5f)) * 0.02f), (_e710 - 0.026f)));
let _e714 = wmF_f((&param_24), (&param_25), (&param_26));
let _e716 = (*d);
param_27 = -0.004f;
param_28 = 0.004f;
param_29 = (_e716 - 0.026f);
let _e718 = wmF_f((&param_27), (&param_28), (&param_29));
let _e724 = (*c_6);
let _e725 = -(_e620);
let _e726 = (*d);
(*c_6) = mix(_e724, (((_e660 * ((((((vec3<f32>(1f, 0.6f, 0.28f) * _e630) * _e635) * exp((_e664 * -9f))) * 0.8f) + vec3<f32>(0.012f, 0.011f, 0.012f)) + (((vec3<f32>(0.62f, 0.63f, 0.65f) * _e671) * (1f - (0.9f * _e673))) * exp((_e678 * -0.7f))))) + ((_e686 * _e692) * 0.35f)) + (((_e686 * _e714) * (0.12f + (0.88f * _e718))) * 0.3f)), vec3(smoothstep(_e725, _e620, _e726)));
let _e730 = (*p_4);
let _e731 = (_e730 - vec2<f32>(-0.95f, 0.5f));
let _e732 = length(_e731);
param_30 = 0.2f;
param_31 = 1.5f;
param_32 = _e732;
let _e741 = wmF_f((&param_30), (&param_31), (&param_32));
let _e746 = given.uMid;
let _e749 = given.uCue;
param_33 = _e725;
param_34 = _e620;
let _e752 = (*d);
param_35 = _e752;
let _e753 = wmF_f((&param_33), (&param_34), (&param_35));
let _e755 = (*c_6);
(*c_6) = (_e755 + ((((vec3<f32>(0.5f, 0.68f, 0.95f) * (exp(-(pow((abs(dot(_e731, vec2<f32>(0.5f, 0.866f))) / (0.04f + (0.13f * _e732))), 2f))) * _e741)) * 0.022f) * ((0.5f + _e746) + _e749)) * _e753));
let _e757 = (*p_4)[1u];
let _e758 = (_e757 + 0.345f);
let _e759 = (*p_4)[0u];
let _e761 = (*p_4)[1u];
param_36 = vec2<f32>((_e759 * 5f), (_e761 * 90f));
let _e764 = noise_f((&param_36));
let _e773 = (((vec3<f32>(0.085f, 0.054f, 0.034f) * (0.6f + (0.6f * _e764))) * (0.02f + (0.1f * exp((_e758 * 12f))))) * vec3<f32>(1f, 0.6f, 0.28f));
let _e774 = wmCard;
phi_7014_ = _e773;
if (_e774 > 0f) {
let _e776 = wmCard;
let _e779 = wmDark;
phi_7014_ = (_e773 + (((vec3<f32>(0.8f, 0.72f, 0.57f) * _e776) * 0.22f) * (1f - (0.9f * _e779))));
}
let _e785 = phi_7014_;
param_37 = 0f;
param_38 = (0.004f + _e620);
param_39 = (abs((_e757 + 0.349f)) - 0.0015f);
let _e791 = wmF_f((&param_37), (&param_38), (&param_39));
param_40 = 0.6f;
param_41 = 0.78f;
let _e795 = q_1[0u];
param_42 = _e795;
let _e796 = wmF_f((&param_40), (&param_41), (&param_42));
let _e799 = (*c_6);
param_43 = _e725;
param_44 = _e620;
param_45 = _e758;
let _e800 = wmF_f((&param_43), (&param_44), (&param_45));
(*c_6) = mix(_e799, (_e785 + ((((vec3<f32>(0.3f, 0.18f, 0.08f) * _e630) * _e791) * 0.25f) * _e796)), vec3(_e800));
let _e803 = (*p_4)[0u];
let _e807 = clamp(floor(((_e803 * 11.428572f) + 0.5f)), -8f, 8f);
let _e808 = (*p_4)[0u];
let _e811 = vec2<f32>((_e808 - (_e807 * 0.0875f)), _e758);
s = _e811;
param_46 = (_e807 * 0.14f);
let _e813 = wmLamp_f((&param_46));
let _e815 = length((_e811 * vec2<f32>(1f, 1.1f)));
let _e816 = (vec3<f32>(1f, 0.6f, 0.28f) * _e813);
param_47 = 0.5f;
param_48 = 0.9f;
let _e830 = q_1[0u];
param_49 = _e830;
let _e831 = wmF_f((&param_47), (&param_48), (&param_49));
let _e834 = (*c_6);
(*c_6) = (_e834 + ((((_e816 * 0.16f) * exp(((-(_e815) * _e815) * 700f))) * vec3<f32>(1f, 0.9f, 0.8f)) + (((_e816 * 0.02f) * exp((((-0.345f - _e757) * _e758) * 90f))) * _e831)));
if (abs(_e758) > 0.05f) {
let _e838 = (*c_6);
return _e838;
}
let _e840 = s[0u];
let _e844 = (0.5f + (0.5f * cos((_e840 * 760f))));
let _e849 = s[1u];
param_50 = _e725;
param_51 = _e620;
param_52 = max(((_e815 - 0.027f) - (0.0014f * _e844)), -(_e849));
let _e852 = wmF_f((&param_50), (&param_51), (&param_52));
let _e853 = (*c_6);
param_53 = 0f;
param_54 = 0.0065f;
param_55 = abs((_e815 - 0.0265f));
let _e863 = wmF_f((&param_53), (&param_54), (&param_55));
(*c_6) = mix(_e853, (((vec3<f32>(0.035f, 0.026f, 0.02f) * (0.25f + (0.75f * _e844))) * (0.4f + (_e813 * 0.6f))) + ((_e816 * 0.55f) * _e863)), vec3(_e852));
let _e868 = (*c_6);
return _e868;
}
fn wmRow_f(c_7: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, ro: ptr<function, vec3<f32>>, vp: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_56: f32;
var l: vec3<f32>;
var o_1: vec2<f32>;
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
var phi_7015_: i32;
var phi_7016_: i32;
param_56 = 0f;
let _e587 = wmLamp_f((&param_56));
let _e589 = (*p_5)[0u];
phi_7015_ = select(-1i, 9i, (_e589 > 0.2f));
loop {
let _e593 = phi_7015_;
if (_e593 >= 0i) {
let _e599 = (*ro);
l = (vec3<f32>((-1.1f + (0.25f * f32(_e593))), 0.09f, -0.03f) - _e599);
let _e601 = wmFoc;
let _e603 = l[0u];
let _e604 = (_e601 / _e603);
let _e605 = (*p_5);
let _e606 = (*vp);
let _e609 = l[2u];
let _e612 = l[1u];
let _e617 = (((_e605 - _e606) - (vec2<f32>(-(_e609), _e612) * _e604)) / vec2(_e604));
o_1 = _e617;
let _e618 = wmPx;
let _e620 = wmFoc;
let _e622 = (((1.2f * _e618) * _e620) / _e604);
let _e623 = dot(_e617, _e617);
let _e625 = (*p_5)[0u];
let _e633 = (*c_7);
(*c_7) = (_e633 + ((((vec3<f32>(1f, 0.6f, 0.28f) * _e587) * smoothstep(0.2f, 0.42f, _e625)) * 0.0009f) / vec3((0.02f + (_e623 * 8f)))));
if (_e623 < 0.04f) {
let _e636 = l[0u];
let _e638 = (*ro)[0u];
param_57 = (_e636 + _e638);
let _e640 = wmLamp_f((&param_57));
let _e646 = (*c_7);
let _e650 = o_1[0u];
let _e655 = o_1[1u];
let _e663 = o_1[0u];
param_58 = -(_e622);
param_59 = _e622;
param_60 = max((length(((_e617 * vec2<f32>(1.15f, 0.9f)) - vec2<f32>(0.045f, -0.01f))) - 0.062f), (-0.015f - _e663));
let _e666 = wmF_f((&param_58), (&param_59), (&param_60));
(*c_7) = mix(_e646, (vec3<f32>(0.006f, 0.005f, 0.004f) + ((((vec3<f32>(1f, 0.6f, 0.28f) * _e640) * 0.3f) * smoothstep(-0.08f, 0.06f, -(_e650))) * (0.7f + (0.3f * cos((_e655 * 170f)))))), vec3(_e666));
let _e669 = (*c_7);
param_61 = 0.006f;
param_62 = (0.016f + _e622);
param_63 = length(((_e617 * vec2<f32>(1f, 0.55f)) * 0.85f));
let _e674 = wmF_f((&param_61), (&param_62), (&param_63));
(*c_7) = mix(_e669, (vec3<f32>(1.6f, 1.25f, 0.75f) * _e640), vec3(_e674));
}
continue;
} else {
break;
}
continuing {
phi_7015_ = (_e593 - 1i);
}
}
let _e680 = given.uRes[1u];
let _e681 = (1f / _e680);
let _e682 = (*p_5)[0u];
phi_7016_ = select(3i, 0i, (_e682 < -0.5f));
loop {
let _e686 = phi_7016_;
if (_e686 < 3i) {
let _e688 = f32(_e686);
let _e689 = (*p_5)[0u];
let _e697 = (*p_5)[1u];
let _e703 = given.uTime;
let _e708 = (((((_e689 + 0.8f) - (0.055f * _e688)) - ((0.012f * _e688) * _e688)) + ((0.01f * _e697) * (_e688 - 1f))) + (0.0015f * sin(((_e703 * 0.3f) + _e688))));
let _e710 = (0.009f - (0.0015f * _e688));
let _e711 = (_e708 / _e710);
let _e712 = (*p_5)[1u];
let _e726 = (*p_5)[1u];
let _e728 = max((_e726 + 0.3f), 0f);
let _e738 = (*c_7);
param_64 = (_e710 - _e681);
param_65 = (_e710 + _e681);
param_66 = abs(_e708);
let _e742 = wmF_f((&param_64), (&param_65), (&param_66));
(*c_7) = mix(_e738, ((vec3<f32>(0.16f, 0.12f, 0.075f) * (0.3f + (0.7f * (0.5f + (0.5f * sin(((_e712 * 260f) + (_e711 * 1.6f)))))))) * (((vec3<f32>(0.25f, 0.15f, 0.07f) * clamp(((_e711 * 0.7f) + 0.3f), 0f, 1f)) * exp((_e728 * -2f))) + (vec3<f32>(0.025f, 0.034f, 0.0475f) * clamp((0.4f - _e711), 0f, 1f)))), vec3(_e742));
continue;
} else {
break;
}
continuing {
phi_7016_ = (_e686 + 1i);
}
}
let _e746 = (*c_7);
return _e746;
}
fn wmRake_f(q_2: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_67: f32;
let _e574 = (*q_2)[1u];
let _e577 = (*q_2)[2u];
let _e579 = vec3<f32>(0.6f, (0.05f - _e574), (-0.02f - _e577));
let _e580 = length(_e579);
let _e582 = (*q_2)[0u];
param_67 = _e582;
let _e583 = wmLamp_f((&param_67));
let _e585 = (*n);
let _e598 = (*n);
let _e603 = (*n);
let _e608 = (*q_2);
let _e611 = (*q_2);
return (((((((vec3<f32>(1f, 0.6f, 0.28f) * _e583) * clamp((((dot(_e585, _e579) / _e580) * 0.8f) + 0.2f), 0f, 1f)) * 0.9f) / vec3((0.6f + ((_e580 * _e580) * 0.5f)))) + (vec3<f32>(0.12f, 0.1632f, 0.228f) * clamp(dot(_e598, vec3<f32>(-0.5f, 0.8f, 0.2f)), 0f, 1f))) + ((vec3<f32>(0.5f, 0.3f, 0.14f) * clamp((dot(_e603, vec3<f32>(-0.8164966f, 0.4082483f, -0.4082483f)) + 0.1f), 0f, 1f)) / vec3((0.6f + (dot((_e608.yz - vec2<f32>(0.6f, 0.7f)), (_e611.yz - vec2<f32>(0.6f, 0.7f))) * 1.5f))))) + vec3<f32>(0.006f, 0.008f, 0.011f));
}
fn wmBar_f(tint: ptr<function, vec4<f32>>, n_1: ptr<function, vec3<f32>>, best: ptr<function, f32>, ro_1: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, a_2: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>, r_1: ptr<function, f32>, col: ptr<function, vec3<f32>>) {
var param_68: f32;
var param_69: f32;
var param_70: f32;
var phi_3933_: bool;
let _e582 = (*ro_1);
let _e583 = (*a_2);
let _e584 = (_e582 - _e583);
let _e585 = (*rd);
let _e586 = (*v);
let _e587 = dot(_e585, _e586);
let _e588 = (*v);
let _e589 = (*v);
let _e591 = (*rd);
let _e593 = (*v);
let _e602 = (*a_2);
let _e603 = (*v);
let _e605 = (_e602 + (_e603 * clamp(((dot(_e593, _e584) - (_e587 * dot(_e591, _e584))) / max((dot(_e588, _e589) - (_e587 * _e587)), 0.000001f)), 0f, 1f)));
let _e606 = (*ro_1);
let _e608 = (*rd);
let _e609 = dot((_e605 - _e606), _e608);
let _e610 = (*ro_1);
let _e611 = (*rd);
let _e614 = ((_e610 + (_e611 * _e609)) - _e605);
let _e615 = length(_e614);
let _e616 = (*r_1);
let _e617 = wmPx;
let _e620 = (*r_1);
let _e621 = wmPx;
param_68 = (_e616 - (_e609 * _e617));
param_69 = (_e620 + (_e609 * _e621));
param_70 = _e615;
let _e624 = wmF_f((&param_68), (&param_69), (&param_70));
let _e625 = (*best);
let _e626 = (_e609 > _e625);
phi_3933_ = _e626;
if !(_e626) {
let _e629 = (*tint)[3u];
phi_3933_ = (_e624 <= select(0f, 0.5f, (_e629 > 0.5f)));
}
let _e634 = phi_3933_;
if _e634 {
return;
}
let _e635 = (*r_1);
let _e638 = (*rd);
let _e640 = (*r_1);
let _e641 = (*r_1);
(*n_1) = ((_e614 / vec3(_e635)) - (_e638 * sqrt(max((1f - ((_e615 * _e615) / (_e640 * _e641))), 0f))));
let _e649 = (*col);
(*tint) = vec4<f32>(_e649.x, _e649.y, _e649.z, _e624);
if (_e624 > 0.5f) {
(*best) = _e609;
}
return;
}
fn wmTurn_f(i: ptr<function, i32>, x_3: ptr<function, f32>) -> vec2<f32> {
let _e572 = (*i);
let _e574 = wmK[_e572];
let _e575 = (*x_3);
let _e579 = (*i);
let _e581 = wmPh[_e579];
let _e586 = ((fract(((vec2<f32>(0.75f, 0.5f) + vec2((_e574 * _e575))) - vec2(_e581))) * 2f) - vec2<f32>(1f, 1f));
let _e590 = ((_e586 * 4f) * (vec2<f32>(1f, 1f) - abs(_e586)));
return (_e590 + (((_e590 * abs(_e590)) - _e590) * 0.225f));
}
fn wmBox_f(o_2: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, h_1: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, t: ptr<function, vec2<f32>>) -> bool {
var a_3: vec3<f32>;
var e: vec3<f32>;
let _e577 = (*d_1);
let _e578 = (_e577 + vec3<f32>(0.00001f, 0.00001f, 0.00001f));
let _e581 = (*h_1);
let _e582 = (abs((vec3<f32>(1f, 1f, 1f) / _e578)) * _e581);
let _e583 = (vec3<f32>(-1f, -1f, -1f) / _e578);
let _e584 = (*o_2);
let _e586 = ((_e583 * _e584) - _e582);
a_3 = _e586;
let _e587 = (*o_2);
e = ((_e583 * _e587) + _e582);
let _e591 = a_3[0u];
let _e593 = a_3[1u];
let _e596 = a_3[2u];
let _e599 = e[0u];
let _e601 = e[1u];
let _e604 = e[2u];
(*t) = vec2<f32>(max(max(_e591, _e593), _e596), min(min(_e599, _e601), _e604));
let _e607 = (*d_1);
(*n_2) = ((-(sign(_e607)) * step(_e586.yzx, _e586)) * step(_e586.zxy, _e586));
let _e617 = (*t)[1u];
let _e619 = (*t)[0u];
return (_e617 > max(_e619, 0f));
}
fn wmRidge_f(c_8: ptr<function, f32>, s_1: ptr<function, f32>) -> f32 {
let _e574 = given.uOwn[3i];
if (_e574 > 0f) {
let _e576 = (*c_8);
let _e577 = (*c_8);
let _e578 = (*c_8);
let _e580 = (*c_8);
(*c_8) = mix(_e576, (_e577 * (((4f * _e578) * _e580) - 3f)), _e574);
let _e585 = (*s_1);
let _e586 = (*s_1);
let _e587 = (*s_1);
let _e589 = (*s_1);
(*s_1) = mix(_e585, (_e586 * (3f - ((4f * _e587) * _e589))), _e574);
}
let _e594 = (*c_8);
let _e596 = (0.5f + (0.5f * _e594));
(*c_8) = (_e596 * _e596);
if (_e574 < 0f) {
let _e599 = (*c_8);
let _e600 = (*c_8);
let _e601 = (*c_8);
let _e603 = (*c_8);
let _e605 = (*c_8);
(*c_8) = mix(_e599, ((((_e600 * _e601) * _e603) * _e605) * 1.15f), -(_e574));
}
let _e610 = (*c_8);
let _e611 = (*c_8);
let _e613 = given.uTone;
let _e618 = (*s_1);
return ((_e610 * mix(1f, _e611, (0.25f + (0.6f * _e613)))) * (1f + (0.3f * _e618)));
}
fn wmD2_f(o_3: ptr<function, vec2<f32>>, u: ptr<function, vec2<f32>>, i_1: ptr<function, i32>) -> f32 {
var param_71: f32;
var param_72: f32;
let _e575 = (*o_3);
let _e577 = max(length(_e575), 0.0001f);
let _e578 = wmR;
let _e580 = (*i_1);
let _e582 = wmD[_e580];
let _e583 = (*o_3);
let _e584 = (*u);
let _e588 = (*o_3)[1u];
let _e590 = (*u)[0u];
let _e593 = (*o_3)[0u];
let _e595 = (*u)[1u];
param_71 = (dot(_e583, _e584) / _e577);
param_72 = (((_e588 * _e590) - (_e593 * _e595)) / _e577);
let _e599 = wmRidge_f((&param_71), (&param_72));
return ((_e577 - _e578) - (_e582 * _e599));
}
fn wmD3_f(q_3: ptr<function, vec3<f32>>, i_2: ptr<function, i32>) -> f32 {
var param_73: i32;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: i32;
let _e578 = (*q_3)[2u];
let _e579 = (*i_2);
let _e581 = wmZ[_e579];
let _e584 = (*q_3)[1u];
let _e585 = (*i_2);
let _e587 = wmY[_e585];
let _e590 = (*i_2);
param_73 = _e590;
let _e592 = (*q_3)[0u];
param_74 = _e592;
let _e593 = wmTurn_f((&param_73), (&param_74));
param_75 = vec2<f32>((_e578 - _e581), (_e584 - _e587));
param_76 = _e593;
let _e594 = (*i_2);
param_77 = _e594;
let _e595 = wmD2_f((&param_75), (&param_76), (&param_77));
return _e595;
}
fn wmEnd_f(q_4: ptr<function, vec3<f32>>, i_3: ptr<function, i32>) -> vec3<f32> {
var o_4: vec2<f32>;
var u_1: vec2<f32>;
var param_78: i32;
var param_79: f32;
var k: vec2<f32>;
var param_80: vec3<f32>;
var param_81: i32;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var phi_6831_: vec3<f32>;
let _e588 = (*q_4)[2u];
let _e589 = (*i_3);
let _e591 = wmZ[_e589];
let _e594 = (*q_4)[1u];
let _e595 = (*i_3);
let _e597 = wmY[_e595];
let _e599 = vec2<f32>((_e588 - _e591), (_e594 - _e597));
o_4 = _e599;
let _e600 = wmL;
let _e602 = (*i_3);
param_78 = _e602;
param_79 = -(_e600);
let _e603 = wmTurn_f((&param_78), (&param_79));
u_1 = _e603;
let _e606 = o_4[1u];
let _e608 = u_1[0u];
let _e611 = o_4[0u];
let _e613 = u_1[1u];
k = vec2<f32>(dot(_e599, _e603), ((_e606 * _e608) - (_e611 * _e613)));
let _e617 = (*i_3);
let _e619 = length(_e599);
let _e620 = (*q_4);
param_80 = _e620;
let _e621 = (*i_3);
param_81 = _e621;
let _e622 = wmD3_f((&param_80), (&param_81));
let _e625 = k[0u];
let _e628 = k[1u];
param_82 = vec2<f32>((_e625 * 14f), (_e628 * 150f));
let _e631 = noise_f((&param_82));
let _e632 = k[1u];
let _e637 = (abs((fract((_e632 * 14.285714f)) - 0.5f)) * 0.07f);
let _e641 = k[1u];
param_83 = vec2<f32>(floor((_e641 * 14.285714f)), f32(_e617));
let _e645 = hash21_f((&param_83));
let _e652 = (((vec3<f32>(0.2f, 0.125f, 0.07f) * (0.55f + (0.7f * _e631))) * (0.8f + (0.3f * _e645))) * smoothstep(0f, 0.004f, (0.036f - _e637)));
let _e653 = wmCard;
phi_6831_ = _e652;
if (_e653 > 0f) {
let _e658 = wmCard;
phi_6831_ = mix(_e652, (vec3<f32>(0.32f, 0.288f, 0.228f) * (0.8f + (0.4f * _e631))), vec3(_e658));
}
let _e662 = phi_6831_;
param_84 = 0.012f;
param_85 = 0.016f;
param_86 = -(_e622);
let _e663 = wmF_f((&param_84), (&param_85), (&param_86));
param_87 = 0.047f;
param_88 = 0.05f;
param_89 = _e619;
let _e672 = wmF_f((&param_87), (&param_88), (&param_89));
return ((mix((mix(_e662, vec3<f32>(0.4f, 0.36f, 0.285f), vec3(_e663)) * ((smoothstep(0f, 0.006f, abs((-0.016f - _e622))) * 0.6f) + 0.4f)), vec3<f32>(0.03f, 0.03f, 0.03f), vec3(_e672)) * (0.55f + (0.45f * smoothstep(0.05f, 0.12f, _e619)))) * 1.4f);
}
fn wmCarpentry_f(c_9: ptr<function, vec3<f32>>, best_1: ptr<function, f32>, ro_2: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, id: ptr<function, i32>) {
var w: vec3<f32>;
var bar: vec4<f32>;
var param_90: vec3<f32>;
var param_91: i32;
var o_5: vec3<f32>;
var d_2: vec3<f32>;
var t_1: vec2<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: vec2<f32>;
var q_5: vec3<f32>;
var param_97: vec2<f32>;
var u_2: vec2<f32>;
var param_98: i32;
var param_99: f32;
var param_100: vec4<f32>;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: vec4<f32>;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: f32;
var param_117: vec3<f32>;
var param_118: vec4<f32>;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var phi_6844_: f32;
var phi_6840_: vec3<f32>;
var phi_6855_: vec3<f32>;
var phi_6835_: f32;
var phi_6833_: f32;
var phi_6832_: i32;
var phi_6859_: f32;
var phi_4113_: bool;
var phi_4119_: bool;
var phi_6887_: vec3<f32>;
var phi_6870_: f32;
var phi_6865_: f32;
var local_2: f32;
var local_3: f32;
var phi_6837_: vec2<f32>;
var local_4: f32;
var local_5: f32;
var phi_6849_: f32;
var phi_6847_: vec3<f32>;
var phi_6853_: vec3<f32>;
var phi_6845_: i32;
var phi_6892_: vec3<f32>;
var phi_6851_: vec3<f32>;
var phi_6850_: f32;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
let _e621 = wmSl;
let _e622 = (*ro_2);
let _e623 = (*rd_1);
let _e624 = wmL;
let _e628 = (*ro_2)[0u];
let _e631 = (*rd_1)[0u];
w = (_e622 + (_e623 * (((-0.17f - _e624) - _e628) / max(_e631, 0.05f))));
let _e637 = w[1u];
let _e639 = wmY[0i];
let _e642 = w[2u];
let _e644 = wmZ[0i];
let _e647 = ((_e637 - _e639) - ((_e642 - _e644) * _e621));
bar = vec4<f32>(0f, 0f, 0f, 0f);
if (_e647 > 0.5f) {
return;
}
let _e649 = (*id);
phi_6844_ = 0f;
phi_6840_ = vec3<f32>(0f, 0f, 0f);
if (_e649 >= 0i) {
let _e651 = (*ro_2);
let _e652 = (*rd_1);
let _e653 = (*best_1);
param_90 = (_e651 + (_e652 * _e653));
let _e656 = (*id);
param_91 = _e656;
let _e657 = wmEnd_f((&param_90), (&param_91));
phi_6844_ = 1f;
phi_6840_ = _e657;
}
let _e659 = phi_6844_;
let _e661 = phi_6840_;
phi_6855_ = vec3<f32>(-1f, 0f, 0f);
phi_6835_ = -1f;
phi_6833_ = 0f;
phi_6832_ = select(4i, 0i, (_e647 < 0.1f));
loop {
let _e665 = phi_6855_;
let _e667 = phi_6835_;
let _e669 = phi_6833_;
let _e671 = phi_6832_;
local_2 = _e669;
local_3 = _e667;
local_4 = _e669;
local_5 = _e669;
local_10 = _e665;
if (_e671 < 4i) {
let _e673 = (_e671 == 0i);
if _e673 {
phi_6859_ = 1.2f;
} else {
phi_6859_ = (0.62f * f32(_e671));
}
let _e677 = phi_6859_;
let _e678 = (*ro_2);
let _e679 = wmL;
let _e682 = wmY[0i];
let _e683 = wmZ[0i];
o_5 = (_e678 - vec3<f32>((-0.11f - _e679), ((_e682 + ((_e677 - _e683) * _e621)) - select(0.5f, 0f, _e673)), _e677));
let _e691 = (*rd_1);
d_2 = _e691;
if _e673 {
let _e693 = o_5[2u];
let _e696 = o_5[1u];
o_5[1u] = (_e696 - (_e693 * _e621));
let _e699 = d_2[2u];
let _e702 = d_2[1u];
d_2[1u] = (_e702 - (_e699 * _e621));
}
let _e706 = o_5;
param_92 = _e706;
let _e707 = d_2;
param_93 = _e707;
param_94 = select(vec3<f32>(0.03f, 0.46f, 0.035f), vec3<f32>(0.035f, 0.04f, 1.15f), vec3(_e673));
let _e708 = wmBox_f((&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
let _e709 = param_95;
let _e710 = param_96;
t_1 = _e710;
phi_4113_ = _e708;
if _e708 {
let _e712 = t_1[0u];
let _e713 = (*best_1);
phi_4113_ = (_e712 < _e713);
}
let _e716 = phi_4113_;
phi_4119_ = _e716;
if _e716 {
let _e718 = t_1[0u];
phi_4119_ = (_e718 > 0f);
}
let _e721 = phi_4119_;
phi_6887_ = _e665;
phi_6870_ = _e667;
phi_6865_ = _e669;
if _e721 {
let _e723 = t_1[0u];
(*best_1) = _e723;
let _e725 = t_1[1u];
let _e726 = t_1[0u];
let _e728 = t_1[0u];
let _e729 = wmPx;
phi_6887_ = _e709;
phi_6870_ = f32(_e671);
phi_6865_ = clamp(((_e725 - _e726) / ((_e728 * _e729) * 2.5f)), 0f, 1f);
}
let _e736 = phi_6887_;
let _e738 = phi_6870_;
let _e740 = phi_6865_;
local_7 = _e736;
local_8 = _e738;
local_9 = _e740;
continue;
} else {
break;
}
continuing {
let _e894 = local_7;
phi_6855_ = _e894;
let _e897 = local_8;
phi_6835_ = _e897;
let _e900 = local_9;
phi_6833_ = _e900;
phi_6832_ = (_e671 + 1i);
}
}
let _e743 = local_2;
phi_6849_ = _e659;
phi_6847_ = _e661;
if (_e743 > 0f) {
let _e745 = (*ro_2);
let _e746 = (*rd_1);
let _e747 = (*best_1);
q_5 = (_e745 + (_e746 * _e747));
let _e751 = local_3;
if (_e751 < 0.5f) {
let _e754 = q_5[2u];
let _e757 = q_5[1u];
let _e758 = q_5[2u];
let _e763 = q_5[0u];
phi_6837_ = vec2<f32>((_e754 * 5f), (((_e757 - (_e758 * _e621)) * 90f) + (_e763 * 70f)));
} else {
let _e768 = q_5[1u];
let _e771 = q_5[2u];
let _e774 = q_5[0u];
phi_6837_ = vec2<f32>((_e768 * 5f), ((_e771 * 90f) + (_e774 * 70f)));
}
let _e779 = phi_6837_;
param_97 = _e779;
let _e780 = noise_f((&param_97));
let _e786 = local_4;
let _e791 = local_5;
phi_6849_ = max(_e659, _e791);
phi_6847_ = mix(_e661, (vec3<f32>(0.15f, 0.095f, 0.055f) * (0.5f + (0.8f * _e780))), vec3(max(_e786, step(_e659, 0f))));
}
let _e794 = phi_6849_;
let _e796 = phi_6847_;
let _e917 = local_10;
phi_6853_ = _e917;
phi_6845_ = select(-1i, 4i, (abs(_e647) < 0.3f));
loop {
let _e801 = phi_6853_;
let _e803 = phi_6845_;
local_6 = _e801;
if (_e803 >= 0i) {
let _e805 = w[2u];
let _e807 = wmZ[_e803];
phi_6892_ = _e801;
if (abs((_e805 - _e807)) < 0.26f) {
let _e811 = wmL;
param_98 = _e803;
param_99 = -(_e811);
let _e813 = wmTurn_f((&param_98), (&param_99));
u_2 = (_e813 * 0.12f);
let _e815 = wmL;
let _e819 = wmY[_e803];
let _e820 = wmZ[_e803];
let _e821 = vec3<f32>((-0.17f - _e815), _e819, _e820);
let _e823 = u_2[1u];
let _e825 = u_2[0u];
let _e827 = (_e821 + vec3<f32>(0f, _e823, _e825));
let _e829 = bar;
param_100 = _e829;
param_101 = _e801;
let _e830 = (*best_1);
param_102 = _e830;
let _e831 = (*ro_2);
param_103 = _e831;
let _e832 = (*rd_1);
param_104 = _e832;
param_105 = (_e821 + vec3<f32>(0.12f, 0f, 0f));
param_106 = vec3<f32>(-0.16f, 0f, 0f);
param_107 = 0.026f;
param_108 = vec3<f32>(0.05f, 0.05f, 0.055f);
wmBar_f((&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108));
let _e833 = param_100;
bar = _e833;
let _e834 = param_101;
let _e835 = param_102;
(*best_1) = _e835;
param_109 = _e833;
param_110 = _e834;
let _e837 = (*best_1);
param_111 = _e837;
let _e838 = (*ro_2);
param_112 = _e838;
let _e839 = (*rd_1);
param_113 = _e839;
param_114 = _e821;
param_115 = (_e827 - _e821);
param_116 = 0.016f;
param_117 = vec3<f32>(0.06f, 0.06f, 0.065f);
wmBar_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117));
let _e840 = param_109;
bar = _e840;
let _e841 = param_110;
let _e842 = param_111;
(*best_1) = _e842;
let _e844 = wmTint[_e803];
let _e847 = wmLv[_e803];
param_118 = _e840;
param_119 = _e841;
let _e852 = (*best_1);
param_120 = _e852;
let _e853 = (*ro_2);
param_121 = _e853;
let _e854 = (*rd_1);
param_122 = _e854;
param_123 = _e827;
param_124 = vec3<f32>(-0.17f, 0f, 0f);
param_125 = 0.019f;
param_126 = mix(vec3<f32>(0.3f, 0.17f, 0.08f), (_e844 * 0.4f), vec3((0.3f + (0.4f * _e847))));
wmBar_f((&param_118), (&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126));
let _e855 = param_118;
bar = _e855;
let _e856 = param_119;
let _e857 = param_120;
(*best_1) = _e857;
phi_6892_ = _e856;
}
let _e859 = phi_6892_;
local_11 = _e859;
continue;
} else {
break;
}
continuing {
let _e919 = local_11;
phi_6853_ = _e919;
phi_6845_ = (_e803 - 1i);
}
}
let _e862 = bar[3u];
phi_6851_ = _e796;
phi_6850_ = _e794;
if (_e862 > 0f) {
let _e864 = bar;
let _e866 = bar[3u];
let _e871 = bar[3u];
phi_6851_ = mix(_e796, _e864.xyz, vec3(max(_e866, step(_e794, 0f))));
phi_6850_ = max(_e794, _e871);
}
let _e874 = phi_6851_;
let _e876 = phi_6850_;
if (_e876 > 0f) {
let _e878 = (*c_9);
let _e879 = (*ro_2);
let _e880 = (*rd_1);
let _e881 = (*best_1);
param_127 = (_e879 + (_e880 * _e881));
let _e885 = local_6;
param_128 = _e885;
let _e886 = wmRake_f((&param_127), (&param_128));
(*c_9) = mix(_e878, (_e874 * _e886), vec3(_e876));
}
return;
}
fn wmWing_f(ro_3: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, far: ptr<function, f32>, b_1: ptr<function, bool>, tw: ptr<function, f32>) -> vec4<f32> {
var q_6: vec3<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var phi_6781_: f32;
var phi_6794_: f32;
var phi_6786_: f32;
var phi_6785_: f32;
var phi_6784_: f32;
var phi_6783_: f32;
var phi_6782_: i32;
var phi_3297_: bool;
var phi_3307_: bool;
var phi_3308_: bool;
var phi_6830_: f32;
var phi_6825_: f32;
var phi_6820_: f32;
var phi_6815_: f32;
var phi_6826_: f32;
var phi_6821_: f32;
var phi_6816_: f32;
var phi_6811_: f32;
var phi_6810_: f32;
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
var local_22: f32;
var local_23: f32;
var local_24: f32;
var phi_6791_: vec3<f32>;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var phi_6789_: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
let _e586 = (*rd_2)[2u];
if (abs(_e586) < 0.0001f) {
phi_6781_ = 0.0001f;
} else {
let _e589 = (*rd_2)[2u];
phi_6781_ = _e589;
}
let _e591 = phi_6781_;
(*tw) = 100000f;
phi_6794_ = 0f;
phi_6786_ = 1f;
phi_6785_ = 0f;
phi_6784_ = 1f;
phi_6783_ = 0f;
phi_6782_ = 0i;
loop {
let _e593 = phi_6794_;
let _e595 = phi_6786_;
let _e597 = phi_6785_;
let _e599 = phi_6784_;
let _e601 = phi_6783_;
let _e603 = phi_6782_;
local_12 = _e601;
local_13 = _e599;
local_14 = _e597;
local_15 = _e595;
local_16 = _e599;
local_17 = _e597;
local_18 = _e597;
local_19 = _e597;
local_20 = _e599;
local_21 = _e595;
local_22 = _e597;
local_23 = _e599;
local_24 = _e599;
local_25 = _e597;
local_26 = _e597;
local_27 = _e599;
local_28 = _e593;
local_29 = _e597;
local_30 = _e595;
local_31 = _e599;
local_32 = _e601;
let _e604 = (*b_1);
if (_e603 < select(3i, 2i, _e604)) {
let _e607 = f32(_e603);
let _e609 = (2.24f - (0.88f * _e607));
let _e611 = (*ro_3)[2u];
let _e613 = ((_e609 - _e611) / _e591);
let _e614 = (*ro_3);
let _e615 = (*rd_2);
q_6 = (_e614 + (_e615 * _e613));
let _e619 = (*far);
let _e621 = ((_e613 <= 0f) || (_e613 > _e619));
phi_3297_ = _e621;
if !(_e621) {
let _e624 = q_6[1u];
phi_3297_ = (_e624 < -0.02f);
}
let _e627 = phi_3297_;
phi_3308_ = _e627;
if !(_e627) {
let _e629 = (*b_1);
phi_3307_ = _e629;
if _e629 {
let _e631 = q_6[0u];
phi_3307_ = (_e631 < 0f);
}
let _e634 = phi_3307_;
phi_3308_ = _e634;
}
let _e636 = phi_3308_;
if _e636 {
phi_6826_ = _e593;
phi_6821_ = _e595;
phi_6816_ = _e597;
phi_6811_ = _e599;
phi_6810_ = _e601;
continue;
}
let _e638 = q_6[0u];
let _e639 = sign(_e638);
let _e640 = wmBare;
let _e646 = q_6[1u];
let _e657 = q_6[1u];
param_129 = 0f;
param_130 = 0.55f;
let _e667 = q_6[1u];
param_131 = _e667;
let _e668 = wmF_f((&param_129), (&param_130), (&param_131));
let _e671 = q_6[1u];
let _e675 = q_6[0u];
let _e677 = (abs(_e675) - ((((((1.37f + (1.1f * _e640)) - (0.11f * _e607)) + (0.13f * abs((fract((((_e646 * 1.3f) + (_e609 * 1.7f)) + (_e639 * 0.2f))) - 0.5f)))) + (0.07f * abs((fract((((_e657 * 3.1f) - _e609) + (_e639 * 0.3f))) - 0.5f)))) - (0.1f * _e668)) + (0.1f * smoothstep(0.8f, 1.8f, _e671))));
let _e679 = wmPx;
let _e681 = wmPx;
let _e683 = q_6[1u];
let _e686 = smoothstep((-(_e613) * _e679), (_e613 * _e681), min(_e677, (_e683 * 2f)));
phi_6830_ = _e593;
phi_6825_ = _e595;
phi_6820_ = _e597;
phi_6815_ = _e599;
if ((_e686 > 0.5f) || (_e686 > _e601)) {
(*tw) = _e613;
let _e690 = q_6[1u];
let _e691 = q_6[0u];
phi_6830_ = _e691;
phi_6825_ = _e609;
phi_6820_ = _e690;
phi_6815_ = _e677;
}
let _e693 = phi_6830_;
let _e695 = phi_6825_;
let _e697 = phi_6820_;
let _e699 = phi_6815_;
phi_6826_ = _e693;
phi_6821_ = _e695;
phi_6816_ = _e697;
phi_6811_ = _e699;
phi_6810_ = max(_e601, _e686);
continue;
} else {
break;
}
continuing {
let _e702 = phi_6826_;
let _e704 = phi_6821_;
let _e706 = phi_6816_;
let _e708 = phi_6811_;
let _e710 = phi_6810_;
phi_6794_ = _e702;
phi_6786_ = _e704;
phi_6785_ = _e706;
phi_6784_ = _e708;
phi_6783_ = _e710;
phi_6782_ = (_e603 + 1i);
}
}
let _e713 = local_12;
if (_e713 <= 0f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e716 = local_13;
let _e719 = local_14;
let _e722 = local_15;
param_132 = vec2<f32>((_e716 * 5f), ((_e719 * 4f) + (_e722 * 3f)));
let _e726 = noise_f((&param_132));
let _e728 = local_16;
let _e731 = local_17;
let _e735 = local_18;
param_133 = vec2<f32>(((_e728 * 11f) + (_e731 * 3f)), (_e735 * 26f));
let _e738 = noise_f((&param_133));
let _e740 = local_19;
let _e743 = local_20;
let _e749 = local_21;
let _e755 = local_22;
let _e758 = local_23;
let _e773 = (*rd_2)[2u];
param_134 = 0.004f;
param_135 = 0.022f;
let _e780 = local_24;
param_136 = _e780;
let _e781 = wmF_f((&param_134), (&param_135), (&param_136));
let _e784 = mix(mix(vec3<f32>(0.03f, 0.035f, 0.042f), vec3<f32>(0.2f, 0.19f, 0.17f), vec3(mix(0.35f, clamp((smoothstep(0.1f, 0.65f, (abs((fract(((((_e740 * 1.5f) - (_e743 * 2.2f)) + (_e726 * 0.8f)) + _e749)) - 0.5f)) + (0.7f * abs((fract((((_e755 * 2.3f) + (_e758 * 3.1f)) - (_e726 * 0.6f))) - 0.5f))))) * (0.6f + (0.6f * _e738))), 0f, 1f), smoothstep(0.1f, 0.5f, abs(_e773))))), vec3<f32>(0.48f, 0.432f, 0.342f), vec3((_e781 * 0.6f)));
let _e785 = wmCard;
phi_6791_ = _e784;
if (_e785 > 0f) {
let _e787 = wmCard;
phi_6791_ = mix(_e784, vec3<f32>(0.56f, 0.504f, 0.399f), vec3(_e787));
}
let _e791 = phi_6791_;
let _e792 = (*b_1);
if _e792 {
let _e794 = local_25;
let _e797 = local_26;
let _e802 = local_27;
phi_6789_ = exp(((((1f - _e797) * (_e794 - 1f)) * 2f) - _e802));
} else {
phi_6789_ = 0f;
}
let _e806 = phi_6789_;
let _e808 = local_28;
param_137 = _e808;
let _e809 = wmLamp_f((&param_137));
let _e812 = local_29;
let _e816 = local_30;
let _e822 = local_31;
let _e823 = max(_e822, 0f);
let _e830 = wmDark;
let _e835 = wmDay;
let _e839 = given.uKind[1i];
let _e842 = wmCard;
let _e844 = wmDark;
let _e850 = (_e791 * ((((((vec3<f32>(0.36f, 0.216f, 0.1008f) * _e809) / vec3(((0.5f + (1.2f * _e812)) + (0.8f * _e816)))) * exp((_e823 * -1.6f))) + (vec3<f32>(0.5f, 0.68f, 0.95f) * ((0.045f + (0.2f * _e806)) + (0.25f * _e830)))) + (_e839 * (_e835 * 0.22f))) + vec3(((_e842 * 0.45f) * (1f - (0.9f * _e844))))));
let _e855 = local_32;
return vec4<f32>(_e850.x, _e850.y, _e850.z, _e855);
}
fn wmMist_f(c_10: ptr<function, vec3<f32>>, q_7: ptr<function, vec3<f32>>, t_2: ptr<function, f32>) -> vec3<f32> {
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var phi_6708_: f32;
let _e579 = (*q_7)[0u];
let _e582 = given.uTime;
let _e586 = (*q_7)[1u];
let _e589 = (*q_7)[2u];
param_138 = vec2<f32>(((_e579 * 1.1f) + (_e582 * 0.05f)), ((_e586 * 2.2f) + (_e589 * 1.7f)));
let _e593 = noise_f((&param_138));
let _e595 = (*q_7)[0u];
let _e599 = (*q_7)[1u];
let _e601 = (*q_7)[2u];
param_139 = vec2<f32>(((_e595 * 2.7f) - (_e582 * 0.07f)), ((_e599 * 4f) + (_e601 * 3f)));
let _e605 = noise_f((&param_139));
let _e609 = given.uVar;
if (_e609 < 0.5f) {
let _e611 = (*q_7)[2u];
phi_6708_ = clamp(((_e611 * 0.42f) + 0.1f), 0f, 1f);
} else {
let _e615 = (*t_2);
phi_6708_ = clamp(((_e615 * 0.2f) - 0.15f), 0f, 1f);
}
let _e620 = phi_6708_;
let _e621 = (*c_10);
let _e624 = given.uKind[0i];
let _e627 = wmGlow;
let _e629 = wmDay;
let _e632 = wmDark;
let _e635 = wmCard;
let _e639 = given.uLevel;
let _e643 = wmGlow;
let _e645 = (*q_7)[2u];
let _e652 = wmFog;
let _e657 = (*q_7)[1u];
let _e658 = (*q_7)[2u];
param_140 = 0.3f;
param_141 = 1.7f;
param_142 = (_e657 - (0.25f * _e658));
let _e661 = wmF_f((&param_140), (&param_141), (&param_142));
let _e663 = (*q_7)[2u];
return mix(_e621, ((((_e624 * 0.3f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * (((((0.35f * _e627) + (0.75f * _e629)) + (0.35f * _e632)) + (0.4f * _e635)) + (0.3f * _e639))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.6f, 0.96f, 0.448f), vec3(((0.3f * _e643) * (1f - smoothstep(0f, 1f, _e645)))))), vec3(clamp((((((_e652 * _e620) * (0.35f + (1.1f * ((_e593 * 0.6f) + (_e605 * 0.4f))))) * _e661) * smoothstep(-0.05f, 0.5f, _e663)) * 1.3f), 0f, 1f)));
}
fn wmCloud_f(q_8: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec2<f32> {
var b_2: vec3<f32>;
var o_6: vec2<f32>;
var phi_1911_: bool;
var phi_6721_: f32;
var phi_6719_: f32;
var phi_6718_: i32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
let _e576 = (*q_8)[0u];
let _e578 = (abs(_e576) > 0.68f);
phi_1911_ = _e578;
if !(_e578) {
let _e581 = (*q_8)[1u];
phi_1911_ = (abs(_e581) > 0.32f);
}
let _e585 = phi_1911_;
phi_6721_ = 0f;
phi_6719_ = -1f;
phi_6718_ = select(0i, 12i, _e585);
loop {
let _e588 = phi_6721_;
let _e590 = phi_6719_;
let _e592 = phi_6718_;
local_33 = _e590;
local_34 = _e588;
if (_e592 < 12i) {
let _e595 = table_0[_e592];
b_2 = _e595;
let _e597 = b_2[2u];
let _e598 = (*q_8);
o_6 = (_e598 - _e595.xy);
let _e602 = o_6[1u];
if (_e602 < 0f) {
let _e604 = o_6[1u];
o_6[1u] = (_e604 * 0.5f);
}
let _e606 = o_6;
let _e608 = (_e597 - length(_e606));
let _e609 = o_6[1u];
let _e610 = (_e609 / _e597);
let _e613 = clamp((1f - (_e608 * 8f)), 0f, 1f);
let _e621 = o_6[0u];
let _e627 = (*px);
let _e629 = (*px);
local_35 = mix(_e588, (((_e613 * _e613) * (0.9f + (0.3f * _e613))) * clamp(((0.45f + _e610) + ((0.4f * _e621) / _e597)), 0f, 1f)), (smoothstep(-(_e627), _e629, _e608) * smoothstep(-0.75f, 0.1f, _e610)));
local_36 = max(_e590, _e608);
continue;
} else {
break;
}
continuing {
let _e662 = local_35;
phi_6721_ = _e662;
let _e665 = local_36;
phi_6719_ = _e665;
phi_6718_ = (_e592 + 1i);
}
}
let _e635 = (*px);
let _e637 = (*px);
let _e639 = (*q_8)[1u];
let _e641 = (*q_8)[0u];
let _e648 = local_33;
let _e651 = (*q_8)[1u];
let _e656 = local_34;
return vec2<f32>(smoothstep(-(_e635), _e637, min(_e648, ((_e639 + 0.17f) - (0.03f * abs(sin((_e641 * 7f))))))), (_e656 * clamp((0.6f + (_e651 * 1.6f)), 0f, 1f)));
}
fn wmBack_f(ro_4: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_9: vec3<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var mo: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var cq: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var k_1: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: vec3<f32>;
var param_177: vec3<f32>;
var param_178: f32;
var phi_6726_: vec3<f32>;
var phi_6734_: vec3<f32>;
var phi_6727_: vec3<f32>;
var phi_6728_: vec3<f32>;
var phi_6730_: vec3<f32>;
var phi_6735_: f32;
var phi_6736_: vec3<f32>;
var phi_6743_: vec3<f32>;
var phi_6744_: f32;
var phi_6742_: vec3<f32>;
var phi_6741_: i32;
var phi_6754_: f32;
var phi_6768_: vec3<f32>;
var phi_6762_: vec3<f32>;
var phi_6769_: vec3<f32>;
var local_37: vec3<f32>;
var local_38: f32;
var phi_6753_: vec3<f32>;
var local_39: f32;
var local_40: vec3<f32>;
var local_41: vec3<f32>;
let _e612 = (*ro_4);
let _e613 = (*rd_3);
let _e615 = (*ro_4)[2u];
let _e619 = (*rd_3)[2u];
q_9 = (_e612 + ((_e613 * (2.75f - _e615)) / vec3(_e619)));
let _e623 = (*ro_4)[2u];
let _e625 = (*rd_3)[2u];
let _e626 = ((2.75f - _e623) / _e625);
let _e627 = wmPx;
let _e628 = (_e626 * _e627);
let _e630 = q_9[0u];
let _e633 = q_9[1u];
param_143 = vec2<f32>((_e630 * 1.3f), (_e633 * 9f));
let _e636 = noise_f((&param_143));
let _e637 = q_9[0u];
let _e639 = q_9[0u];
let _e644 = q_9[1u];
let _e649 = (0.5f + (0.5f * sin((((_e637 * 7f) + (1.6f * sin((_e639 * 2.1f)))) + (0.4f * _e644)))));
let _e650 = q_9[1u];
let _e651 = (_e650 - 0.5f);
let _e652 = (_e636 - 0.5f);
let _e658 = q_9[0u];
let _e661 = q_9[1u];
let _e663 = q_9[0u];
param_144 = vec2<f32>(((_e658 * 0.9f) + 3f), ((_e661 * 5.5f) + (0.4f * _e663)));
let _e667 = noise_f((&param_144));
let _e672 = (0.2f * _e649);
let _e674 = (mix(mix(vec3<f32>(0.64f, 0.576f, 0.456f), vec3<f32>(0.07f, 0.1f, 0.135f), vec3(smoothstep(-0.15f, 0.75f, (_e651 + (0.2f * _e652))))), vec3<f32>(0.4f, 0.36f, 0.285f), vec3((smoothstep(0.56f, 0.75f, _e667) * 0.5f))) * (0.8f + _e672));
let _e675 = wmCard;
phi_6726_ = _e674;
if (_e675 > 0f) {
let _e679 = wmCard;
phi_6726_ = mix(_e674, (vec3<f32>(0.8f, 0.72f, 0.57f) * (0.75f + _e672)), vec3(_e679));
}
let _e683 = phi_6726_;
let _e684 = q_9[0u];
param_145 = _e684;
let _e685 = wmLamp_f((&param_145));
let _e690 = ((_e685 * 0.42f) / (0.5f + (1.5f * max(_e651, 0f))));
let _e691 = q_9[0u];
let _e693 = q_9[0u];
let _e699 = q_9[0u];
let _e702 = q_9[0u];
let _e710 = wmTint[4i];
let _e712 = wmLv[4i];
let _e718 = ((((((vec3<f32>(1f, 0.6f, 0.28f) * _e690) * 1.1f) + (vec3<f32>(0.375f, 0.51f, 0.7125f) * exp((((-0.5f - _e699) * (_e702 + 0.5f)) * 0.7f)))) + ((_e710 * _e712) * 0.15f)) * exp(((-(_e691) * _e693) * 0.35f))) * smoothstep(-0.15f, 0.15f, _e651));
let _e719 = wmDay;
phi_6734_ = _e683;
phi_6727_ = _e718;
if (_e719 > 0f) {
let _e723 = given.uKind[1i];
let _e726 = given.uKind[0i];
let _e731 = mix(_e723, _e726, vec3(smoothstep(-0.1f, 1.2f, (_e651 + (0.25f * _e652)))));
let _e732 = wmDay;
let _e748 = given.uLevel;
let _e752 = wmDay;
phi_6734_ = mix(_e683, vec3<f32>(1f, 1f, 1f), vec3(_e732));
phi_6727_ = mix(_e718, ((((_e731 * (vec3<f32>(0.2f, 0.2f, 0.2f) + _e731)) * (0.75f + (0.5f * exp((((0.5f - _e650) * _e651) * 3f))))) * (0.93f + (0.07f * _e649))) * (0.9f + (0.3f * _e748))), vec3(_e752));
}
let _e756 = phi_6734_;
let _e758 = phi_6727_;
let _e759 = wmCard;
phi_6728_ = _e758;
if (_e759 > 0f) {
let _e761 = wmCard;
let _e763 = wmDay;
let _e766 = wmDark;
phi_6728_ = (_e758 + (((vec3<f32>(0.6f, 0.62f, 0.66f) * _e761) * (1f - _e763)) * (1f - (0.9f * _e766))));
}
let _e772 = phi_6728_;
let _e773 = wmDark;
phi_6730_ = _e772;
if (_e773 > 0f) {
let _e775 = wmDark;
let _e778 = q_9;
let _e781 = length((_e778.xy - vec2<f32>(0.5f, 1f)));
phi_6730_ = (_e772 + (((vec3<f32>(0.5f, 0.68f, 0.95f) * _e775) * 0.3f) * exp((_e781 * -0.9f))));
}
let _e788 = phi_6730_;
let _e790 = given.uCue;
let _e793 = ((1.36f * _e790) * (1f - _e790));
let _e794 = (*ro_4);
let _e795 = (*rd_3);
let _e796 = (*ro_4)[2u];
let _e799 = (*rd_3)[2u];
let _e802 = (_e794 + ((_e795 * (2.45f - _e796)) / vec3(_e799)));
q_9 = _e802;
mo = (_e802.xy - vec2<f32>(0.62f, (1f + _e793)));
let _e807 = wmBare;
if (_e807 > 0f) {
let _e809 = mo;
let _e810 = q_9;
let _e816 = wmBare;
mo = mix(_e809, ((_e810.xy - vec2<f32>(0.1f, (0.95f + _e793))) * vec2<f32>(0.37037036f, 0.37037036f)), vec2(_e816));
}
let _e819 = mo;
let _e820 = length(_e819);
let _e821 = (0.5f * _e790);
let _e828 = (_e788 + ((vec3<f32>(0.9f, 0.85f, 0.7f) * (0.12f + _e821)) * exp((_e820 * -2.6f))));
let _e830 = wmDay;
let _e831 = wmCard;
param_146 = -0.06f;
param_147 = 0.1f;
param_148 = (length((_e819 - vec2<f32>(0.03f, 0.05f))) - 0.24f);
let _e839 = wmF_f((&param_146), (&param_147), (&param_148));
let _e843 = -(_e628);
let _e845 = mo[0u];
let _e849 = mo[1u];
param_149 = _e843;
param_150 = _e628;
param_151 = max((abs(_e845) - 0.025f), _e849);
let _e851 = wmF_f((&param_149), (&param_150), (&param_151));
param_152 = 0f;
param_153 = 0.02f;
param_154 = (abs((_e820 - 0.2f)) - 0.006f);
let _e858 = wmF_f((&param_152), (&param_153), (&param_154));
if (_e820 < 0.26f) {
let _e861 = mo;
param_155 = (_e861 * 14f);
let _e863 = noise_f((&param_155));
phi_6735_ = _e863;
} else {
phi_6735_ = 0f;
}
let _e865 = phi_6735_;
let _e873 = given.uLevel;
let _e879 = mo[1u];
let _e883 = wmDark;
let _e886 = (((mix(vec3<f32>(0.8f, 0.72f, 0.57f), vec3<f32>(0.496f, 0.4608f, 0.3762f), vec3(clamp(((smoothstep(0.45f, 0.7f, _e865) * 0.5f) + (_e858 * 0.25f)), 0f, 1f))) * ((0.42f + (0.25f * _e873)) + (0.9f * _e790))) * (0.8f - (_e879 * 1.2f))) * (1f + (0.9f * _e883)));
let _e887 = wmDay;
phi_6736_ = _e886;
if (_e887 > 0f) {
let _e891 = given.uKind[3i];
let _e897 = wmDay;
phi_6736_ = mix(_e886, (mix(_e891, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((0.75f + (0.5f * _e873)) + _e821)), vec3(_e897));
}
let _e901 = phi_6736_;
let _e902 = wmCard;
let _e903 = wmDay;
let _e906 = wmDark;
param_156 = _e843;
param_157 = _e628;
param_158 = (_e820 - 0.24f);
let _e913 = wmF_f((&param_156), (&param_157), (&param_158));
let _e915 = mix(mix(((_e756 * _e828) * (1f - ((0.5f - (0.42f * max(_e830, (_e831 * 0.6f)))) * _e839))), (vec3<f32>(0.05f, 0.035f, 0.02f) * _e828), vec3(_e851)), (_e901 + vec3((((_e902 * (1f - _e903)) * (1f - _e906)) * 0.45f))), vec3(_e913));
let _e917 = given.uHits;
phi_6743_ = _e915;
if (_e917 > 0.004f) {
let _e919 = (*ro_4);
let _e920 = (*rd_3);
let _e921 = (*ro_4)[2u];
let _e924 = (*rd_3)[2u];
q_9 = (_e919 + ((_e920 * (2.4f - _e921)) / vec3(_e924)));
let _e928 = q_9[0u];
let _e931 = given.uTime;
let _e936 = q_9[1u];
let _e937 = (1.75f - _e936);
let _e941 = (0.75f + (0.75f * smoothstep(0f, 0.6f, (1f - _e917))));
let _e954 = (((_e928 + 0.45f) + (0.25f * sin((_e931 * 0.043f)))) - (((abs((fract((_e937 * 2.2f)) - 0.5f)) - 0.25f) * 0.34f) + (_e937 * 0.1f)));
param_159 = _e843;
param_160 = _e628;
param_161 = (abs(_e954) - (0.055f * clamp((1.02f - (_e937 / _e941)), 0f, 1f)));
let _e957 = wmF_f((&param_159), (&param_160), (&param_161));
param_162 = 0.2f;
param_163 = 1.6f;
param_164 = _e937;
let _e981 = wmF_f((&param_162), (&param_163), (&param_164));
phi_6743_ = (mix(_e915, (mix(vec3<f32>(1f, 0.66f, 0.25f), vec3<f32>(1f, 0.9f, 0.66f), vec3(smoothstep(-0.01f, 0.02f, _e954))) * (0.5f + (1.7f * _e917))), vec3((((_e957 * step(0f, _e937)) * step(_e937, _e941)) * clamp((_e917 * 5f), 0f, 1f)))) + (((((_e756 * vec3<f32>(1f, 0.75f, 0.4f)) * _e917) * 1.1f) * exp(((-(_e954) * _e954) * 6.8f))) * _e981));
}
let _e985 = phi_6743_;
phi_6744_ = _e626;
phi_6742_ = _e985;
phi_6741_ = 0i;
loop {
let _e987 = phi_6744_;
let _e989 = phi_6742_;
let _e991 = phi_6741_;
local_37 = _e989;
local_38 = _e987;
local_41 = _e989;
let _e992 = wmLow;
if (_e991 < select(2i, 4i, (_e992 > 0f))) {
let _e996 = f32(_e991);
let _e999 = (*ro_4)[2u];
let _e1001 = (*rd_3)[2u];
let _e1002 = (((2.3f - (0.25f * _e996)) - _e999) / _e1001);
let _e1003 = (*ro_4);
let _e1004 = (*rd_3);
let _e1006 = (_e1003 + (_e1004 * _e1002));
q_9 = _e1006;
let _e1008 = (_e996 < 0.5f);
local_39 = _e1002;
if _e1008 {
let _e1010 = given.uTime;
phi_6754_ = (0.75f + (0.12f * sin((_e1010 * 0.031f))));
} else {
let _e1016 = given.uTime;
phi_6754_ = (-0.75f + (0.16f * sin(((_e1016 * 0.024f) + 2f))));
}
let _e1023 = phi_6754_;
cq = (_e1006.xy - vec2<f32>(_e1023, select(1.5f, 1.62f, _e1008)));
if (_e991 > 1i) {
let _e1028 = q_9;
let _e1033 = given.uTime;
let _e1040 = wmLow;
cq = (_e1028.xy - vec2<f32>((((_e996 - 2.4f) * 1.7f) + (0.2f * sin(((_e1033 * 0.027f) + (_e996 * 2f))))), ((1.05f + (1.3f * (1f - _e1040))) + (0.12f * _e996))));
}
let _e1048 = wmLow;
let _e1050 = wmBare;
let _e1054 = cq[1u];
cq[1u] = (_e1054 + ((0.3f * _e1048) - (1.3f * _e1050)));
if (_e996 > 0.5f) {
let _e1058 = cq[0u];
cq[0u] = -(_e1058);
}
let _e1063 = cq;
let _e1065 = wmLow;
let _e1069 = ((_e1063 / (vec2<f32>(1.2f, 0.85f) * (1f + (0.15f * _e996)))) / vec2((1f + (0.55f * _e1065))));
cq = _e1069;
param_165 = -0.1f;
param_166 = 0.14f;
param_167 = (length(max((abs((_e1069 - vec2<f32>(-0.03f, 0.06f))) - vec2<f32>(0.36f, 0.03f)), vec2<f32>(0f, 0f))) - 0.09f);
let _e1076 = wmF_f((&param_165), (&param_166), (&param_167));
let _e1080 = wmPx;
let _e1084 = cq[0u];
param_168 = 0.004f;
param_169 = (0.008f + (_e1002 * _e1080));
param_170 = abs((abs(_e1084) - 0.34f));
let _e1088 = wmF_f((&param_168), (&param_169), (&param_170));
let _e1089 = cq[1u];
let _e1097 = wmPx;
let _e1099 = cq;
param_171 = _e1099;
param_172 = (_e1002 * _e1097);
let _e1100 = wmCloud_f((&param_171), (&param_172));
k_1 = _e1100;
let _e1102 = k_1[1u];
let _e1107 = clamp(((0.06f + (_e1102 * 1.1f)) + (0.3f * _e652)), 0f, 1f);
let _e1109 = mix(vec3<f32>(0.065f, 0.085f, 0.105f), vec3<f32>(0.8f, 0.72f, 0.57f), vec3(_e1107));
let _e1110 = wmCard;
phi_6768_ = _e1109;
if (_e1110 > 0f) {
let _e1115 = wmCard;
phi_6768_ = mix(_e1109, (vec3<f32>(0.8f, 0.72f, 0.57f) * (0.5f + (0.5f * _e1107))), vec3(_e1115));
}
let _e1119 = phi_6768_;
param_173 = -0.17f;
param_174 = 0.05f;
let _e1123 = cq[1u];
param_175 = _e1123;
let _e1124 = wmF_f((&param_173), (&param_174), (&param_175));
let _e1128 = wmTint[3i];
let _e1130 = wmLv[3i];
let _e1134 = given.uMic;
let _e1139 = (((((vec3<f32>(1f, 0.6f, 0.28f) * _e685) * 0.24f) + vec3<f32>(0.13f, 0.1768f, 0.247f)) + (vec3<f32>(0.5f, 0.3f, 0.14f) * _e1124)) + ((((_e1128 * _e1130) * 0.14f) + ((vec3<f32>(0.5f, 0.42f, 0.3f) * _e1134) * 0.6f)) * _e1107));
let _e1140 = wmDay;
let _e1141 = wmCard;
phi_6762_ = _e1139;
if ((_e1140 + _e1141) > 0f) {
let _e1144 = wmDay;
let _e1147 = given.uKind[1i];
let _e1153 = wmCard;
let _e1155 = wmDark;
phi_6762_ = (_e1139 + ((((vec3<f32>(0.15f, 0.15f, 0.15f) + (_e1147 * 0.5f)) * _e1144) * (0.3f + _e1107)) + vec3(((_e1153 * 0.4f) * (1f - (0.9f * _e1155))))));
}
let _e1163 = phi_6762_;
let _e1164 = wmDark;
phi_6769_ = _e1163;
if (_e1164 > 0f) {
let _e1166 = wmDark;
phi_6769_ = (_e1163 + (((vec3<f32>(0.5f, 0.68f, 0.95f) * _e1166) * 0.4f) * _e1107));
}
let _e1172 = phi_6769_;
let _e1175 = k_1[0u];
local_40 = mix(mix((_e989 * (1f - (0.5f * _e1076))), (vec3<f32>(0.1f, 0.075f, 0.045f) * (0.3f + _e690)), vec3(((_e1088 * step(0f, _e1089)) * 0.8f))), (_e1119 * _e1172), vec3(_e1175));
continue;
} else {
break;
}
continuing {
let _e1206 = local_39;
phi_6744_ = _e1206;
let _e1209 = local_40;
phi_6742_ = _e1209;
phi_6741_ = (_e991 + 1i);
}
}
let _e1179 = wmFog;
if (_e1179 > 0f) {
let _e1181 = (*ro_4);
let _e1182 = (*rd_3);
let _e1183 = (*ro_4)[2u];
let _e1185 = (*rd_3)[2u];
let _e1190 = local_37;
param_176 = _e1190;
param_177 = (_e1181 + (_e1182 * ((2.4f - _e1183) / _e1185)));
let _e1192 = local_38;
param_178 = _e1192;
let _e1193 = wmMist_f((&param_176), (&param_177), (&param_178));
phi_6753_ = _e1193;
} else {
let _e1219 = local_41;
phi_6753_ = _e1219;
}
let _e1195 = phi_6753_;
return _e1195;
}
fn wmPool_f(q_10: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e571 = (*q_10);
let _e574 = given.uTime;
let _e580 = (_e571.xz - vec2<f32>((0.15f + (0.1f * sin((_e574 * 0.021f)))), 1.2f));
let _e583 = wmDark;
let _e589 = given.uTone;
let _e593 = given.uCue;
let _e597 = given.uMid;
let _e601 = wmDark;
return (((vec3<f32>(0.5f, 0.68f, 0.95f) * exp((-(dot(_e580, _e580)) * mix(0.45f, 0.2f, _e583)))) * (((0.45f + (0.4f * _e589)) + (0.5f * _e593)) + (0.35f * _e597))) * (1f + (1.3f * _e601)));
}
fn wmFloor_f(ro_5: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_11: vec3<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var param_191: f32;
var phi_6778_: vec3<f32>;
var phi_6779_: vec3<f32>;
var phi_6780_: vec3<f32>;
let _e587 = (*ro_5)[1u];
let _e590 = (*rd_4)[1u];
let _e592 = (-(_e587) / min(_e590, -0.001f));
let _e593 = (*ro_5);
let _e594 = (*rd_4);
let _e596 = (_e593 + (_e594 * _e592));
q_11 = _e596;
let _e598 = q_11[0u];
let _e599 = (_e598 * 8.333334f);
let _e603 = wmPx;
let _e606 = (*rd_4)[0u];
let _e607 = (*rd_4)[1u];
param_179 = 0.1f;
param_180 = 0.4f;
param_181 = (((_e592 * _e603) * (1f - (_e606 / min(_e607, -0.02f)))) * 8f);
let _e613 = wmF_f((&param_179), (&param_180), (&param_181));
param_182 = vec2<f32>(floor(_e599), 3f);
let _e616 = hash21_f((&param_182));
let _e619 = q_11[0u];
let _e622 = q_11[2u];
param_183 = vec2<f32>((_e619 * 60f), (_e622 * 4f));
let _e625 = noise_f((&param_183));
let _e629 = smoothstep(0.44f, 0.5f, abs((fract(_e599) - 0.5f)));
let _e634 = (vec3<f32>(0.13f, 0.085f, 0.05f) * mix(0.8f, (((0.6f + (0.5f * _e616)) * (0.8f + (0.4f * _e625))) * (1f - (0.6f * _e629))), _e613));
let _e635 = wmCard;
phi_6778_ = _e634;
if (_e635 > 0f) {
let _e641 = wmCard;
phi_6778_ = mix(_e634, (vec3<f32>(0.48f, 0.432f, 0.342f) * (0.8f + (0.2f * (1f - _e629)))), vec3(_e641));
}
let _e645 = phi_6778_;
let _e647 = q_11[0u];
param_184 = _e647;
let _e648 = wmLamp_f((&param_184));
let _e651 = q_11[2u];
param_185 = 0f;
param_186 = 1.2f;
let _e657 = q_11[2u];
param_187 = _e657;
let _e658 = wmF_f((&param_185), (&param_186), (&param_187));
let _e660 = q_11[2u];
let _e662 = ((((((_e645 * vec3<f32>(1f, 0.6f, 0.28f)) * _e648) * 1.6f) / vec3((0.2f + (3f * max(_e651, 0f))))) * _e658) * smoothstep(-0.05f, 0f, _e660));
let _e663 = wmDay;
let _e664 = wmDark;
let _e666 = wmCard;
phi_6779_ = _e662;
if (((_e663 + _e664) + _e666) > 0f) {
let _e669 = wmDay;
let _e673 = given.uKind[1i];
let _e675 = wmDark;
param_188 = _e596;
let _e676 = wmPool_f((&param_188));
let _e680 = wmCard;
let _e682 = wmDark;
let _e689 = q_11[2u];
phi_6779_ = (_e662 + ((_e645 * (((_e673 * (_e669 * 0.45f)) + ((_e676 * _e675) * 0.4f)) + vec3(((_e680 * 0.4f) * (1f - (0.9f * _e682)))))) * smoothstep(-0.05f, 0.05f, _e689)));
}
let _e694 = phi_6779_;
let _e695 = wmFog;
if (_e695 > 0f) {
param_189 = _e694;
param_190 = _e596;
param_191 = _e592;
let _e697 = wmMist_f((&param_189), (&param_190), (&param_191));
phi_6780_ = mix(_e694, _e697, vec3<f32>(0.55f, 0.55f, 0.55f));
} else {
phi_6780_ = _e694;
}
let _e700 = phi_6780_;
return _e700;
}
fn wmBoxes_f(ro_6: ptr<function, vec3<f32>>, rd_5: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_12: vec3<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
let _e578 = (*ro_6)[2u];
let _e581 = (*rd_5)[2u];
let _e584 = (*ro_6);
let _e585 = (*rd_5);
q_12 = (_e584 + (_e585 * ((-3.2f - _e578) / min(_e581, -0.02f))));
let _e589 = q_12[1u];
let _e591 = fract((_e589 * 1.3333334f));
param_192 = 0.3f;
param_193 = 0.42f;
param_194 = _e591;
let _e593 = wmF_f((&param_192), (&param_193), (&param_194));
let _e594 = (smoothstep(0f, 0.1f, _e591) * _e593);
let _e596 = q_12[0u];
let _e601 = wmCard;
let _e604 = smoothstep(0.05f, 0.12f, abs((fract((_e596 * 0.8f)) - 0.5f)));
let _e608 = wmDark;
let _e612 = q_12[1u];
param_195 = 0.5f;
let _e622 = wmLamp_f((&param_195));
let _e624 = q_12[0u];
let _e626 = abs((_e624 - 1f));
let _e629 = q_12[1u];
return (((((vec3<f32>(0.8f, 0.72f, 0.57f) * _e601) * (0.16f + ((0.06f * _e594) * _e604))) * (1f - (0.9f * _e608))) * exp((-0.12f * max(_e612, 0f)))) + (((((((vec3<f32>(0.012f, 0.007f, 0.004f) * _e594) * _e604) * 0.6f) + vec3<f32>(0.002f, 0.002f, 0.002f)) * vec3<f32>(1f, 0.6f, 0.28f)) * _e622) * exp(((_e626 * -0.25f) - (max(_e629, 0f) * 0.35f)))));
}
fn wmFoot_f(q_13: ptr<function, vec3<f32>>, n_3: ptr<function, vec3<f32>>, i_4: ptr<function, i32>, La: ptr<function, f32>) -> f32 {
var v_1: vec2<f32>;
var up: vec2<f32>;
var u_3: vec2<f32>;
var param_196: i32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var phi_6707_: f32;
let _e582 = (*q_13)[2u];
let _e585 = given.uVar;
let _e589 = (*q_13)[1u];
let _e591 = vec2<f32>((-0.02f - _e582), ((0.04f + (0.4f * _e585)) - _e589));
let _e593 = max(length(_e591), 0.05f);
let _e595 = (_e591 / vec2(_e593));
v_1 = _e595;
let _e596 = (*i_4);
phi_6707_ = 1f;
if (_e596 > 0i) {
let _e598 = (*i_4);
let _e601 = wmZ[(_e598 - 1i)];
let _e602 = (*q_13)[2u];
let _e604 = (*i_4);
let _e607 = wmY[(_e604 - 1i)];
let _e608 = (*q_13)[1u];
let _e612 = v_1[1u];
let _e614 = v_1[0u];
let _e616 = vec2<f32>(_e612, -(_e614));
up = _e616;
let _e617 = (*i_4);
param_196 = (_e617 - 1i);
let _e620 = (*q_13)[0u];
param_197 = _e620;
let _e621 = wmTurn_f((&param_196), (&param_197));
u_3 = _e621;
let _e622 = wmR;
let _e623 = (*i_4);
let _e626 = wmD[(_e623 - 1i)];
let _e629 = up[1u];
let _e631 = u_3[0u];
let _e634 = up[0u];
let _e636 = u_3[1u];
param_198 = dot(_e616, _e621);
param_199 = ((_e629 * _e631) - (_e634 * _e636));
let _e639 = wmRidge_f((&param_198), (&param_199));
phi_6707_ = smoothstep(-0.05f, 0.045f, (-(dot(vec2<f32>((_e601 - _e602), (_e607 - _e608)), _e616)) - (_e622 + (_e626 * _e639))));
}
let _e647 = phi_6707_;
let _e648 = (*n_3);
let _e655 = (*La);
return ((((_e647 * clamp(((dot(_e648.zy, _e595) * 0.9f) + 0.1f), 0f, 1f)) * _e655) * 1.5f) / (1f + (_e593 * 0.4f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_387_: bool;
var phi_394_: bool;
var phi_401_: bool;
let _e572 = (*uv)[0u];
let _e573 = (_e572 < 0f);
phi_387_ = _e573;
if !(_e573) {
let _e575 = (*uv)[0u];
phi_387_ = (_e575 > 1f);
}
let _e578 = phi_387_;
phi_394_ = _e578;
if !(_e578) {
let _e581 = (*uv)[1u];
phi_394_ = (_e581 < 0f);
}
let _e584 = phi_394_;
phi_401_ = _e584;
if !(_e584) {
let _e587 = (*uv)[1u];
phi_401_ = (_e587 > 1f);
}
let _e590 = phi_401_;
if _e590 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e591 = (*uv);
let _e592 = textureSample(uMapT, uMapS, _e591);
return _e592;
}
fn wmCanvas_f(q_14: ptr<function, vec3<f32>>, i_5: ptr<function, i32>, t_3: ptr<function, f32>, rd_6: ptr<function, vec3<f32>>) -> vec3<f32> {
var o_7: vec2<f32>;
var u_4: vec2<f32>;
var param_200: i32;
var param_201: f32;
var k_2: vec2<f32>;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: i32;
var n_4: vec3<f32>;
var param_205: i32;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: i32;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: i32;
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: i32;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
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
var param_237: vec2<f32>;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: i32;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: f32;
var phi_6709_: vec3<f32>;
var phi_6712_: vec3<f32>;
var phi_6710_: f32;
var phi_6713_: vec3<f32>;
var phi_6716_: vec3<f32>;
var phi_6717_: vec3<f32>;
let _e625 = (*q_14)[2u];
let _e626 = (*i_5);
let _e628 = wmZ[_e626];
let _e631 = (*q_14)[1u];
let _e632 = (*i_5);
let _e634 = wmY[_e632];
let _e636 = vec2<f32>((_e625 - _e628), (_e631 - _e634));
o_7 = _e636;
let _e637 = (*i_5);
param_200 = _e637;
let _e639 = (*q_14)[0u];
param_201 = _e639;
let _e640 = wmTurn_f((&param_200), (&param_201));
u_4 = _e640;
k_2 = vec2<f32>(0.0025f, 0f);
let _e641 = length(_e636);
let _e642 = dot(_e636, _e640);
let _e643 = (*i_5);
let _e644 = f32(_e643);
let _e645 = (_e644 * 7.3f);
let _e647 = o_7[1u];
let _e649 = u_4[0u];
let _e652 = o_7[0u];
let _e654 = u_4[1u];
let _e657 = atan2(((_e647 * _e649) - (_e652 * _e654)), _e642);
param_202 = _e636;
param_203 = _e640;
let _e658 = (*i_5);
param_204 = _e658;
let _e659 = wmD2_f((&param_202), (&param_203), (&param_204));
let _e660 = (*q_14)[0u];
let _e662 = k_2[0u];
let _e664 = (*i_5);
param_205 = _e664;
param_206 = (_e660 + _e662);
let _e665 = wmTurn_f((&param_205), (&param_206));
param_207 = _e636;
param_208 = _e665;
let _e666 = (*i_5);
param_209 = _e666;
let _e667 = wmD2_f((&param_207), (&param_208), (&param_209));
param_210 = (_e636 + vec2<f32>(0f, 0.0025f));
param_211 = _e640;
let _e669 = (*i_5);
param_212 = _e669;
let _e670 = wmD2_f((&param_210), (&param_211), (&param_212));
param_213 = (_e636 + vec2<f32>(0.0025f, 0f));
param_214 = _e640;
let _e672 = (*i_5);
param_215 = _e672;
let _e673 = wmD2_f((&param_213), (&param_214), (&param_215));
let _e678 = normalize(((vec3<f32>(_e667, _e670, _e673) - vec3(_e659)) + vec3<f32>(0.0000001f, 0.0000001f, 0.0000001f)));
n_4 = _e678;
let _e679 = (*t_3);
let _e680 = wmPx;
let _e682 = wmR;
let _e684 = (*rd_6);
let _e688 = (((_e679 * _e680) / _e682) / max(0.25f, -(dot(_e678, _e684))));
let _e689 = (*q_14)[0u];
param_216 = vec2<f32>(((_e689 * 4f) + _e645), (_e657 * 5f));
let _e694 = noise_f((&param_216));
let _e695 = (*q_14)[0u];
param_217 = vec2<f32>((_e695 * 46f), ((_e657 * 8f) + _e645));
let _e700 = noise_f((&param_217));
let _e701 = (_e694 - 0.5f);
let _e703 = (_e657 + (_e701 * 0.14f));
let _e704 = (*q_14)[0u];
param_218 = _e704;
let _e705 = wmLamp_f((&param_218));
let _e708 = (0.5f + ((0.5f * _e642) / _e641));
let _e717 = (mix(vec3<f32>(0.012f, 0.026f, 0.042f), vec3<f32>(0.052f, 0.11f, 0.165f), vec3(smoothstep(0f, 0.8f, (_e708 + (0.2f * _e701))))) * (0.75f + (0.6f * smoothstep(0.3f, 0.75f, _e694))));
let _e719 = (*i_5);
let _e721 = wmTint[_e719];
let _e724 = (*i_5);
let _e726 = wmLv[_e724];
let _e730 = mix(_e717, ((_e721 * dot(_e717, vec3<f32>(0.35f, 0.5f, 0.3f))) * 2.1f), vec3((0.1f + (0.38f * _e726))));
let _e731 = (*i_5);
let _e733 = wmTint[_e731];
let _e736 = given.uOwn[3i];
let _e737 = max(_e736, 0f);
let _e738 = wmDye;
phi_6709_ = _e730;
if (_e738 > 0f) {
let _e749 = (*i_5);
let _e751 = wmLv[_e749];
let _e755 = wmDye;
phi_6709_ = mix(_e730, (((_e733 * (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e733 * 0.4f))) * (0.6f + (0.6f * smoothstep(0.2f, 0.8f, (_e708 + (0.3f * _e701)))))) * (0.75f + (0.5f * _e751))), vec3(_e755));
}
let _e759 = phi_6709_;
let _e760 = wmCard;
phi_6712_ = _e759;
if (_e760 > 0f) {
let _e764 = (*i_5);
let _e766 = wmLv[_e764];
let _e775 = wmCard;
phi_6712_ = mix(_e759, (mix(vec3<f32>(0.496f, 0.4464f, 0.3534f), ((_e733 * 0.55f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((0.12f + (0.5f * _e766)))) * (0.8f + (0.25f * smoothstep(0.2f, 0.8f, _e694)))), vec3(_e775));
}
let _e779 = phi_6712_;
let _e780 = (*q_14)[0u];
let _e786 = abs(sin((((_e780 * 15f) + _e645) + (0.6f * _e657))));
let _e789 = (0.16f + ((0.2f * _e786) * _e786));
let _e790 = -(_e703);
param_219 = (_e789 - _e688);
param_220 = ((_e789 + _e688) + 0.02f);
param_221 = _e790;
let _e794 = wmF_f((&param_219), (&param_220), (&param_221));
let _e804 = (_e688 + 0.05f);
let _e805 = (_e790 - _e789);
param_222 = 0f;
param_223 = _e804;
param_224 = (abs((_e805 + 0.1f)) - 0.015f);
let _e809 = wmF_f((&param_222), (&param_223), (&param_224));
param_225 = 0f;
param_226 = _e804;
param_227 = (abs((_e805 - 0.22f)) - 0.018f);
let _e816 = wmF_f((&param_225), (&param_226), (&param_227));
let _e825 = (_e688 + 0.06f);
param_228 = 0f;
param_229 = _e825;
param_230 = (abs(((0.75f - _e703) + (0.1f * _e694))) - 0.02f);
let _e831 = wmF_f((&param_228), (&param_229), (&param_230));
param_231 = 0f;
param_232 = _e825;
param_233 = (abs((-1.35f - _e703)) - 0.025f);
let _e838 = wmF_f((&param_231), (&param_232), (&param_233));
let _e843 = (((((_e794 * smoothstep((-0.2f - _e688), -0.1f, _e790)) * (0.7f + (0.3f * smoothstep(0.3f, 0.6f, (_e694 + (0.3f * _e700)))))) * (1f - (0.55f * _e809))) + ((_e816 * 0.6f) * smoothstep(0.2f, 0.5f, (0.5f * (_e700 + _e694))))) + (((_e831 * 0.4f) * smoothstep(0.4f, 0.6f, _e694)) + ((_e838 * 0.3f) * smoothstep(0.35f, 0.6f, _e694))));
phi_6710_ = _e843;
if (_e737 > 0f) {
let _e845 = (_e642 / _e641);
phi_6710_ = mix(_e843, (smoothstep(0.72f, 0.9f, (mix(_e845, (_e845 * ((((4f * _e642) * _e642) / (_e641 * _e641)) - 3f)), _e737) + (0.3f * (_e700 - 0.5f)))) * 0.9f), _e737);
}
let _e860 = phi_6710_;
let _e862 = wmCard;
let _e867 = given.uKeys;
let _e871 = (0.25f * _e700);
let _e877 = (*q_14)[0u];
let _e886 = (*t_3);
let _e887 = wmPx;
param_234 = 0f;
param_235 = (0.004f + (_e886 * _e887));
param_236 = (abs((fract(((_e877 * 2.1f) + (_e644 * 2.7010002f))) - 0.5f)) * 0.4761905f);
let _e890 = wmF_f((&param_234), (&param_235), (&param_236));
let _e895 = (*q_14)[1u];
let _e896 = (*i_5);
let _e898 = wmY[_e896];
let _e900 = wmR;
let _e904 = clamp(((((_e895 - _e898) / _e900) * 0.5f) + 0.62f), 0f, 1f);
let _e909 = (*q_14)[0u];
let _e913 = (*i_5);
param_237 = vec2<f32>(clamp(((_e909 * 0.3125f) + 0.5f), 0f, 1f), (0.95f - (0.2f * f32(_e913))));
let _e918 = piece_f((&param_237));
let _e920 = (*q_14);
param_238 = _e920;
param_239 = _e678;
let _e921 = (*i_5);
param_240 = _e921;
param_241 = _e705;
let _e922 = wmFoot_f((&param_238), (&param_239), (&param_240), (&param_241));
let _e925 = given.uVar;
let _e926 = (_e925 < 0.5f);
let _e929 = (*q_14);
param_242 = _e929;
let _e930 = wmPool_f((&param_242));
let _e934 = given.uEnergy;
let _e950 = n_4[2u];
let _e955 = (((((vec3<f32>(0.988f, 0.636f, 0.3544f) * _e922) * select(3.4f, 1.5f, _e926)) + ((((_e930 * select(0.4f, 1.1f, _e926)) + ((_e918.xyz * (0.5f + _e934)) * (0.5f - (0.3f * _e925)))) * clamp(((dot(_e678, vec3<f32>(-0.6411202f, 0.7445266f, 0.18613166f)) * 0.9f) + 0.06f), 0f, 1f)) * _e904)) + (vec3<f32>(0.02f, 0.026f, 0.034f) * _e904)) + ((((vec3<f32>(0.12f, 0.072f, 0.0336f) * _e705) * _e904) * _e904) * clamp((0.4f - (0.6f * _e950)), 0f, 1f)));
let _e956 = wmDay;
phi_6713_ = _e955;
if (_e956 > 0f) {
let _e958 = wmDay;
let _e961 = given.uKind[1i];
let _e964 = n_4[2u];
let _e967 = n_4[1u];
let _e974 = n_4[1u];
phi_6713_ = (_e955 + ((((mix(vec3<f32>(1f, 1f, 1f), (_e961 * 1.4f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.35f + (1.5f * clamp(((_e964 * 0.8f) + (_e967 * 0.35f)), 0f, 1f)))) + (vec3<f32>(0.3f, 0.33f, 0.36f) * clamp((0.5f + (0.5f * _e974)), 0f, 1f))) * _e958) * _e904));
}
let _e984 = phi_6713_;
let _e985 = wmCard;
phi_6716_ = _e984;
if (_e985 > 0f) {
let _e987 = wmCard;
let _e995 = wmDark;
phi_6716_ = (_e984 + ((((vec3<f32>(0.85f, 0.86f, 0.88f) * _e987) * (0.15f + (0.7f * clamp(dot(_e678, vec3<f32>(-0.45f, 0.75f, -0.48f)), 0f, 1f)))) * _e904) * (1f - (0.9f * _e995))));
}
let _e1001 = phi_6716_;
let _e1004 = given.uLevel;
let _e1008 = given.uSpace;
let _e1011 = (*q_14)[2u];
let _e1014 = (*q_14)[0u];
let _e1021 = mix(((mix(_e779, ((vec3<f32>(0.8f, 0.72f, 0.57f) * (0.8f + (0.4f * _e867))) * (0.8f + _e871)), vec3(((clamp(_e860, 0f, 1f) * (1f - (0.45f * _e862))) * 0.9f))) * ((0.82f + _e871) * (1f - (0.35f * _e890)))) * _e1001), (vec3<f32>(0.06f, 0.07f, 0.085f) * (0.4f + _e1004)), vec3((((_e1008 * _e1008) * 0.4f) * clamp(((_e1011 * 0.3f) + ((0.12f * _e925) * (_e1014 + 1f))), 0f, 1f))));
let _e1022 = wmFog;
if (_e1022 > 0f) {
param_243 = _e1021;
let _e1024 = (*q_14);
param_244 = _e1024;
let _e1025 = (*t_3);
param_245 = _e1025;
let _e1026 = wmMist_f((&param_243), (&param_244), (&param_245));
phi_6717_ = _e1026;
} else {
phi_6717_ = _e1021;
}
let _e1028 = phi_6717_;
return _e1028;
}
fn wmHit_f(ro_7: ptr<function, vec3<f32>>, rd_7: ptr<function, vec3<f32>>, i_6: ptr<function, i32>, steps: ptr<function, i32>, far_1: ptr<function, f32>) -> vec3<f32> {
var param_246: vec3<f32>;
var param_247: i32;
var phi_6682_: f32;
var phi_6705_: f32;
var phi_6686_: f32;
var phi_6689_: f32;
var phi_6688_: f32;
var phi_6687_: i32;
var phi_6695_: f32;
var phi_6701_: f32;
var phi_6696_: f32;
var phi_6700_: f32;
var phi_6697_: f32;
var phi_6694_: f32;
var phi_838_: bool;
var phi_6702_: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
let _e578 = (*ro_7)[2u];
let _e579 = (*i_6);
let _e581 = wmZ[_e579];
let _e584 = (*ro_7)[1u];
let _e585 = (*i_6);
let _e587 = wmY[_e585];
let _e589 = vec2<f32>((_e578 - _e581), (_e584 - _e587));
let _e590 = (*rd_7);
let _e591 = _e590.zy;
let _e593 = max(dot(_e591, _e591), 0.00001f);
let _e594 = dot(_e589, _e591);
let _e595 = wmR;
let _e596 = (*i_6);
let _e598 = wmD[_e596];
let _e601 = ((_e595 + (_e598 * 1.06f)) + 0.004f);
let _e607 = ((_e594 * _e594) - (_e593 * (dot(_e589, _e589) - (_e601 * _e601))));
if (_e607 < 0f) {
return vec3<f32>(100000f, 99f, 0f);
}
let _e609 = sqrt(_e607);
let _e610 = -(_e594);
let _e613 = max(((_e610 - _e609) / _e593), 0f);
let _e617 = (*rd_7)[0u];
if (abs(_e617) < 0.00001f) {
phi_6682_ = 0.00001f;
} else {
let _e620 = (*rd_7)[0u];
phi_6682_ = _e620;
}
let _e622 = phi_6682_;
let _e623 = wmL;
let _e626 = (*ro_7)[0u];
let _e628 = ((-(_e623) - _e626) / _e622);
let _e629 = wmL;
let _e630 = (*ro_7)[0u];
let _e632 = ((_e629 - _e630) / _e622);
let _e633 = min(_e628, _e632);
phi_6705_ = 0f;
phi_6686_ = _e613;
if (_e633 > _e613) {
phi_6705_ = 1f;
phi_6686_ = _e633;
}
let _e636 = phi_6705_;
let _e638 = phi_6686_;
let _e640 = min(((_e610 + _e609) / _e593), max(_e628, _e632));
let _e642 = (*far_1);
if ((_e640 <= _e638) || (_e638 > _e642)) {
return vec3<f32>(100000f, 99f, 0f);
}
phi_6689_ = 99f;
phi_6688_ = _e638;
phi_6687_ = 0i;
phi_6695_ = _e638;
loop {
let _e646 = phi_6689_;
let _e648 = phi_6688_;
let _e650 = phi_6687_;
let _e652 = phi_6695_;
let _e653 = (*steps);
phi_6700_ = _e646;
phi_6697_ = _e648;
phi_6694_ = _e652;
if (_e650 < _e653) {
let _e655 = (*ro_7);
let _e656 = (*rd_7);
param_246 = (_e655 + (_e656 * _e648));
let _e659 = (*i_6);
param_247 = _e659;
let _e660 = wmD3_f((&param_246), (&param_247));
let _e663 = given.uOwn[3i];
let _e666 = (_e660 * mix(1f, 0.6f, abs(_e663)));
let _e667 = wmPx;
let _e669 = (_e666 / (_e648 * _e667));
phi_6701_ = _e646;
phi_6696_ = _e652;
if (_e669 < _e646) {
phi_6701_ = _e669;
phi_6696_ = _e648;
}
let _e672 = phi_6701_;
let _e674 = phi_6696_;
local_42 = _e672;
local_44 = _e674;
if (_e669 < 0.7f) {
return vec3<f32>(_e648, 0f, select(0f, _e636, (_e650 == 0i)));
}
let _e680 = (_e648 + (_e666 * 0.86f));
local_43 = _e680;
if (_e680 > _e640) {
phi_6700_ = _e672;
phi_6697_ = _e680;
phi_6694_ = _e674;
break;
}
continue;
} else {
break;
}
continuing {
let _e706 = local_42;
phi_6689_ = _e706;
let _e709 = local_43;
phi_6688_ = _e709;
phi_6687_ = (_e650 + 1i);
let _e713 = local_44;
phi_6695_ = _e713;
}
}
let _e684 = phi_6700_;
let _e686 = phi_6697_;
let _e688 = phi_6694_;
let _e689 = (_e686 < _e640);
phi_838_ = _e689;
if _e689 {
let _e691 = given.uVar;
phi_838_ = (_e691 > 0.5f);
}
let _e694 = phi_838_;
if _e694 {
phi_6702_ = (max((_e684 - 1f), 0f) * 0.33333334f);
} else {
phi_6702_ = _e684;
}
let _e699 = phi_6702_;
return vec3<f32>(_e688, _e699, 0f);
}
fn wmStage_f(ro_8: ptr<function, vec3<f32>>, rd_8: ptr<function, vec3<f32>>, b_3: ptr<function, bool>) -> vec3<f32> {
var h_2: vec3<f32>;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: i32;
var param_251: i32;
var param_252: f32;
var cs: array<vec3<f32>, 2>;
var param_253: vec3<f32>;
var param_254: i32;
var param_255: f32;
var param_256: vec3<f32>;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var param_261: vec3<f32>;
var param_262: vec3<f32>;
var wing: vec4<f32>;
var param_263: vec3<f32>;
var param_264: vec3<f32>;
var param_265: f32;
var param_266: bool;
var param_267: f32;
var param_268: vec3<f32>;
var param_269: f32;
var param_270: vec3<f32>;
var param_271: vec3<f32>;
var param_272: i32;
var phi_6897_: f32;
var phi_6893_: i32;
var phi_6978_: f32;
var phi_6956_: f32;
var phi_6919_: i32;
var phi_6910_: f32;
var phi_6903_: i32;
var phi_6895_: i32;
var phi_6980_: f32;
var phi_6921_: i32;
var phi_6917_: f32;
var phi_4446_: bool;
var phi_6960_: f32;
var phi_6914_: f32;
var phi_6907_: i32;
var phi_7006_: f32;
var phi_6979_: f32;
var phi_6957_: f32;
var phi_6920_: i32;
var phi_6911_: f32;
var phi_6904_: i32;
var phi_6977_: f32;
var phi_6918_: i32;
var phi_6916_: f32;
var local_45: i32;
var local_46: f32;
var phi_6925_: i32;
var local_47: f32;
var local_48: i32;
var phi_6943_: vec3<f32>;
var phi_6928_: f32;
var phi_4548_: bool;
var phi_4557_: bool;
var phi_6948_: vec3<f32>;
var phi_6947_: vec3<f32>;
var phi_4593_: bool;
var phi_6945_: vec3<f32>;
var phi_6942_: vec3<f32>;
var phi_6929_: f32;
var local_49: f32;
var local_50: f32;
var local_51: f32;
var local_52: f32;
var phi_6969_: vec3<f32>;
var local_53: f32;
var local_54: f32;
var local_55: f32;
var local_56: f32;
var phi_7001_: vec3<f32>;
var phi_7004_: vec3<f32>;
var local_57: f32;
var local_58: f32;
var local_59: f32;
var local_60: i32;
var local_61: f32;
var local_62: i32;
phi_6897_ = 100000f;
phi_6893_ = 0i;
phi_6978_ = 0f;
phi_6956_ = 1f;
phi_6919_ = -1i;
phi_6910_ = 100000f;
phi_6903_ = -1i;
loop {
let _e602 = phi_6897_;
let _e604 = phi_6893_;
let _e606 = phi_6978_;
let _e608 = phi_6956_;
let _e610 = phi_6919_;
let _e612 = phi_6910_;
let _e614 = phi_6903_;
local_45 = _e614;
local_46 = _e612;
local_47 = _e612;
local_48 = _e614;
local_49 = _e612;
local_50 = _e608;
local_51 = _e608;
local_52 = _e608;
local_53 = _e612;
local_54 = _e608;
local_55 = _e608;
local_56 = _e608;
phi_6977_ = _e606;
phi_6918_ = _e610;
phi_6916_ = _e602;
if (_e604 < 5i) {
let _e618 = given.uOwn[3i];
if (_e618 != 0f) {
phi_6895_ = 26i;
} else {
let _e620 = (*b_3);
phi_6895_ = select(10i, 16i, _e620);
}
let _e623 = phi_6895_;
let _e624 = (*ro_8);
param_248 = _e624;
let _e625 = (*rd_8);
param_249 = _e625;
param_250 = _e604;
param_251 = _e623;
param_252 = _e602;
let _e626 = wmHit_f((&param_248), (&param_249), (&param_250), (&param_251), (&param_252));
h_2 = _e626;
let _e628 = h_2[1u];
if (_e628 <= 0f) {
let _e631 = h_2[0u];
phi_6980_ = _e606;
phi_6921_ = _e610;
phi_6917_ = _e602;
if (_e631 < _e602) {
let _e633 = h_2[0u];
let _e635 = h_2[2u];
phi_6980_ = _e635;
phi_6921_ = _e604;
phi_6917_ = _e633;
}
let _e637 = phi_6980_;
let _e639 = phi_6921_;
let _e641 = phi_6917_;
let _e642 = (*b_3);
if !(_e642) {
phi_6977_ = _e637;
phi_6918_ = _e639;
phi_6916_ = _e641;
break;
}
phi_7006_ = _e641;
phi_6979_ = _e637;
phi_6957_ = _e608;
phi_6920_ = _e639;
phi_6911_ = _e612;
phi_6904_ = _e614;
} else {
let _e644 = h_2[1u];
let _e645 = (_e644 < 1f);
phi_4446_ = _e645;
if _e645 {
let _e647 = h_2[0u];
phi_4446_ = (_e647 < _e602);
}
let _e650 = phi_4446_;
phi_6960_ = _e608;
phi_6914_ = _e612;
phi_6907_ = _e614;
if _e650 {
let _e652 = h_2[0u];
let _e653 = h_2[1u];
phi_6960_ = _e653;
phi_6914_ = _e652;
phi_6907_ = _e604;
}
let _e655 = phi_6960_;
let _e657 = phi_6914_;
let _e659 = phi_6907_;
phi_7006_ = _e602;
phi_6979_ = _e606;
phi_6957_ = _e655;
phi_6920_ = _e610;
phi_6911_ = _e657;
phi_6904_ = _e659;
}
let _e661 = phi_7006_;
let _e663 = phi_6979_;
let _e665 = phi_6957_;
let _e667 = phi_6920_;
let _e669 = phi_6911_;
let _e671 = phi_6904_;
local_57 = _e661;
local_58 = _e663;
local_59 = _e665;
local_60 = _e667;
local_61 = _e669;
local_62 = _e671;
continue;
} else {
break;
}
continuing {
let _e820 = local_57;
phi_6897_ = _e820;
phi_6893_ = (_e604 + 1i);
let _e824 = local_58;
phi_6978_ = _e824;
let _e827 = local_59;
phi_6956_ = _e827;
let _e830 = local_60;
phi_6919_ = _e830;
let _e833 = local_61;
phi_6910_ = _e833;
let _e836 = local_62;
phi_6903_ = _e836;
}
}
let _e674 = phi_6977_;
let _e676 = phi_6918_;
let _e678 = phi_6916_;
let _e680 = local_45;
let _e683 = local_46;
let _e685 = ((_e680 >= 0i) && (_e683 < _e678));
let _e686 = (_e676 >= 0i);
phi_6925_ = select(1i, 0i, _e686);
loop {
let _e689 = phi_6925_;
if (_e689 < select(1i, 2i, _e685)) {
let _e692 = (_e689 == 0i);
let _e694 = local_47;
let _e695 = select(_e694, _e678, _e692);
let _e696 = (*ro_8);
let _e697 = (*rd_8);
let _e701 = local_48;
param_253 = (_e696 + (_e697 * _e695));
param_254 = select(_e701, _e676, _e692);
param_255 = _e695;
let _e703 = (*rd_8);
param_256 = _e703;
let _e704 = wmCanvas_f((&param_253), (&param_254), (&param_255), (&param_256));
cs[_e689] = _e704;
continue;
} else {
break;
}
continuing {
phi_6925_ = (_e689 + 1i);
}
}
phi_6943_ = vec3<f32>(0f, 0f, 0f);
if _e686 {
let _e708 = cs[0i];
phi_6943_ = _e708;
}
let _e710 = phi_6943_;
phi_6942_ = _e710;
phi_6929_ = _e678;
if (_e676 < 0i) {
let _e713 = (*rd_8)[1u];
if (_e713 < -0.001f) {
let _e716 = (*ro_8)[1u];
let _e718 = (*rd_8)[1u];
phi_6928_ = (-(_e716) / _e718);
} else {
phi_6928_ = 10000f;
}
let _e721 = phi_6928_;
let _e723 = (*ro_8)[2u];
let _e725 = (*rd_8)[2u];
let _e727 = (_e723 + (_e725 * _e721));
let _e728 = (*b_3);
phi_4548_ = _e728;
if _e728 {
let _e729 = (*rd_8)[2u];
phi_4548_ = (_e729 < 0f);
}
let _e732 = phi_4548_;
phi_4557_ = _e732;
if _e732 {
phi_4557_ = ((_e727 < -0.05f) || (_e721 > 9000f));
}
let _e737 = phi_4557_;
let _e738 = !(_e737);
let _e742 = ((_e738 && (_e721 < 9000f)) && (_e727 < 2f));
phi_6948_ = _e710;
if _e737 {
let _e743 = (*ro_8);
param_257 = _e743;
let _e744 = (*rd_8);
param_258 = _e744;
let _e745 = wmBoxes_f((&param_257), (&param_258));
phi_6948_ = _e745;
}
let _e747 = phi_6948_;
phi_6947_ = _e747;
if _e742 {
let _e748 = (*ro_8);
param_259 = _e748;
let _e749 = (*rd_8);
param_260 = _e749;
let _e750 = wmFloor_f((&param_259), (&param_260));
phi_6947_ = _e750;
}
let _e752 = phi_6947_;
let _e754 = (_e738 && !(_e742));
phi_4593_ = _e754;
if _e754 {
let _e755 = (*rd_8)[2u];
phi_4593_ = (_e755 > 0.02f);
}
let _e758 = phi_4593_;
phi_6945_ = _e752;
if _e758 {
let _e759 = (*ro_8);
param_261 = _e759;
let _e760 = (*rd_8);
param_262 = _e760;
let _e761 = wmBack_f((&param_261), (&param_262));
phi_6945_ = _e761;
}
let _e763 = phi_6945_;
phi_6942_ = _e763;
phi_6929_ = 10000f;
}
let _e765 = phi_6942_;
let _e767 = phi_6929_;
let _e768 = (*ro_8);
param_263 = _e768;
let _e769 = (*rd_8);
param_264 = _e769;
param_265 = _e767;
let _e770 = (*b_3);
param_266 = _e770;
let _e771 = wmWing_f((&param_263), (&param_264), (&param_265), (&param_266), (&param_267));
let _e772 = param_267;
wing = _e771;
let _e774 = local_49;
phi_6969_ = _e765;
if (_e685 && (_e774 > _e772)) {
let _e778 = cs[1i];
let _e780 = local_50;
let _e782 = local_51;
let _e784 = local_52;
phi_6969_ = mix(_e778, _e765, vec3<f32>(_e780, _e782, _e784));
}
let _e788 = phi_6969_;
let _e791 = wing[3u];
let _e793 = mix(_e788, _e771.xyz, vec3(_e791));
let _e795 = local_53;
phi_7001_ = _e793;
if (_e685 && (_e795 <= _e772)) {
let _e799 = cs[1i];
let _e801 = local_54;
let _e803 = local_55;
let _e805 = local_56;
phi_7001_ = mix(_e799, _e793, vec3<f32>(_e801, _e803, _e805));
}
let _e809 = phi_7001_;
let _e810 = (*b_3);
phi_7004_ = _e809;
if _e810 {
param_268 = _e809;
param_269 = _e767;
let _e813 = (*ro_8);
param_270 = _e813;
let _e814 = (*rd_8);
param_271 = _e814;
param_272 = select(-1i, _e676, (_e674 > 0.5f));
wmCarpentry_f((&param_268), (&param_269), (&param_270), (&param_271), (&param_272));
let _e815 = param_268;
phi_7004_ = _e815;
}
let _e817 = phi_7004_;
return _e817;
}
fn wmArch_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var q_15: vec2<f32>;
var phi_7009_: f32;
var phi_7010_: f32;
let _e573 = (*p_6)[0u];
let _e576 = (*p_6)[1u];
q_15 = vec2<f32>(abs(_e573), _e576);
let _e579 = q_15[1u];
if (_e579 < 0.2f) {
let _e582 = q_15[0u];
phi_7009_ = (_e582 - 0.735f);
} else {
phi_7009_ = 0f;
}
let _e585 = phi_7009_;
let _e586 = q_15[1u];
phi_7010_ = _e585;
if (_e586 >= 0.2f) {
let _e589 = q_15[0u];
let _e590 = q_15[1u];
let _e592 = vec2<f32>(_e589, (_e590 - 0.2f));
let _e594 = length((_e592 * vec2<f32>(1.3605442f, 4.4444447f)));
phi_7010_ = (((_e594 - 1f) * _e594) / max(length((_e592 * vec2<f32>(1.8510804f, 19.753088f))), 0.01f));
}
let _e602 = phi_7010_;
return _e602;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 5>;
var pit: array<f32, 5>;
var sp: array<f32, 5>;
var vp_1: vec2<f32>;
var ro_9: vec3<f32>;
var rd_9: vec3<f32>;
var pp: vec2<f32>;
var param_273: vec2<f32>;
var param_274: vec3<f32>;
var param_275: vec3<f32>;
var param_276: bool;
var param_277: vec3<f32>;
var param_278: vec2<f32>;
var param_279: vec3<f32>;
var param_280: vec2<f32>;
var param_281: vec3<f32>;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: vec2<f32>;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: vec3<f32>;
var phi_7020_: i32;
var phi_7030_: f32;
var phi_7032_: f32;
var phi_7034_: f32;
var phi_7021_: f32;
var phi_6028_: bool;
var phi_6029_: bool;
var phi_7022_: vec3<f32>;
var phi_7025_: vec3<f32>;
var phi_7028_: vec3<f32>;
var phi_7026_: f32;
var phi_7029_: vec3<f32>;
let _e595 = given.uHits;
let _e600 = given.uPhrase;
let _e602 = given.uTexture;
let _e604 = given.uPad;
let _e606 = given.uDrone;
lv = array<f32, 5>(((4f * _e595) * (1f - _e595)), _e600, _e602, _e604, _e606);
pit = array<f32, 5>(0.66f, -0.74f, 0.6f, -0.68f, 0.58f);
sp = array<f32, 5>(0.073f, -0.057f, 0.083f, -0.049f, 0.038f);
let _e609 = given.uVar;
let _e610 = (_e609 > 0.5f);
let _e613 = given.uOwn[0i];
let _e614 = max(_e613, 0f);
let _e616 = max(-(_e613), 0f);
let _e619 = given.uOwn[1i];
let _e620 = (_e619 > 0f);
let _e632 = given.uOwn[3i];
wmR = (0.125f * exp2((_e619 * select(-0.5f, -0.8f, _e620))));
let _e644 = given.uOwn[2i];
wmSl = ((0.125f + (_e644 * select(0.115f, 0.13f, (_e644 > 0f)))) * 2.3809524f);
let _e652 = given.uOwn[4i];
wmDye = max(_e652, 0f);
wmCard = max(-(_e652), 0f);
let _e658 = given.uOwn[5i];
wmDay = max(_e658, 0f);
wmDark = max(-(_e658), 0f);
let _e664 = given.uOwn[6i];
wmBare = max(_e664, 0f);
wmLow = max(-(_e664), 0f);
let _e670 = given.uOwn[7i];
wmFog = max(-(_e670), 0f);
let _e673 = wmDay;
let _e676 = wmDark;
wmGlow = ((1f - (0.65f * _e673)) - (0.88f * _e676));
let _e681 = given.uRes[1u];
wmPx = (1f / _e681);
phi_7020_ = 0i;
loop {
let _e684 = phi_7020_;
if (_e684 < 5i) {
let _e686 = f32(_e684);
let _e687 = (_e684 == 0i);
if _e687 {
phi_7030_ = _e595;
} else {
let _e689 = lv[_e684];
phi_7030_ = _e689;
}
let _e691 = phi_7030_;
wmLv[_e684] = _e691;
let _e696 = given.uKind[(4i - _e684)];
wmTint[_e684] = _e696;
wmZ[_e684] = (0.36f + (0.42f * _e686));
let _e702 = pit[_e684];
wmK[_e684] = ((1f / _e702) * exp2((_e619 * select(1.25f, 0.95f, _e620))));
if (_e644 == 0f) {
phi_7032_ = 0.125f;
} else {
let _e707 = wmSl;
phi_7032_ = (_e707 * 0.42f);
}
let _e710 = phi_7032_;
let _e714 = given.uLow;
wmY[_e684] = ((0.17f + (_e710 * _e686)) + (0.05f * _e714));
if _e687 {
let _e719 = lv[0i];
phi_7034_ = (0.034f * _e719);
} else {
let _e722 = lv[_e684];
let _e723 = lv[_e684];
let _e725 = lv[_e684];
let _e727 = lv[_e684];
phi_7034_ = (_e722 * (0.06f + (((0.032f * _e723) * _e725) * _e727)));
}
let _e732 = phi_7034_;
wmD[_e684] = (0.058f + _e732);
let _e735 = wmD[_e684];
wmD[_e684] = (_e735 * exp2((((-0.5f * max(_e619, 0f)) + (0.3f * max(-(_e619), 0f))) + (0.4f * max(-(_e632), 0f)))));
let _e738 = given.uTravel;
let _e740 = sp[_e684];
let _e744 = given.uTime;
wmPh[_e684] = ((fract((_e738 * _e740)) + (0.008f * sin(((_e744 * 0.21f) + _e686)))) + (_e686 * 0.334f));
continue;
} else {
break;
}
continuing {
phi_7020_ = (_e684 + 1i);
}
}
vp_1 = vec2<f32>(0.35f, 0.24f);
let _e754 = !(_e610);
if _e754 {
wmL = 2.2f;
wmFoc = 1.5f;
ro_9 = vec3<f32>(0f, 0.55f, -2.4f);
let _e756 = (*p_7)[0u];
let _e758 = (*p_7)[1u];
let _e759 = wmFoc;
rd_9 = normalize(vec3<f32>(_e756, _e758, _e759));
} else {
wmL = 1.35f;
wmFoc = 1.2f;
ro_9 = vec3<f32>(-3.3f, 1.25f, 0.5f);
let _e762 = wmFoc;
let _e764 = (*p_7)[1u];
let _e766 = vp_1[1u];
let _e769 = vp_1[0u];
let _e771 = (*p_7)[0u];
rd_9 = normalize(vec3<f32>(_e762, (_e764 - _e766), (_e769 - _e771)));
}
let _e775 = wmFoc;
let _e776 = wmPx;
wmPx = (_e776 / _e775);
let _e778 = (*p_7);
pp = _e778;
if (_e613 != 0f) {
if _e754 {
let _e783 = ro_9;
let _e784 = (_e783 + ((vec3<f32>(0f, 0.06f, 1.55f) * _e614) + (vec3<f32>(0f, 1.4f, -0.1f) * _e616)));
ro_9 = _e784;
let _e786 = (*p_7)[0u];
let _e788 = (*p_7)[1u];
let _e793 = wmFoc;
let _e795 = normalize(vec3<f32>(_e786, ((_e788 + (0.04f * _e614)) - (0.9f * _e616)), _e793));
rd_9 = _e795;
let _e799 = ro_9[2u];
let _e802 = rd_9[2u];
pp = (((_e784.xy - ((_e795.xy * _e799) / vec2(_e802))) - vec2<f32>(0f, 0.55f)) * 0.625f);
let _e808 = ro_9[2u];
wmPp = (_e808 * -0.41666666f);
} else {
let _e814 = vp_1;
vp_1 = (_e814 + ((vec2<f32>(0.1f, -0.1f) * _e614) + (vec2<f32>(-0.2f, 0.55f) * _e616)));
let _e819 = ro_9;
ro_9 = (_e819 + ((vec3<f32>(1f, -0.4f, 0.25f) * _e614) + (vec3<f32>(0.5f, 1.5f, 0.5f) * _e616)));
let _e821 = wmFoc;
let _e823 = (*p_7)[1u];
let _e825 = vp_1[1u];
let _e828 = vp_1[0u];
let _e830 = (*p_7)[0u];
rd_9 = normalize(vec3<f32>(_e821, (_e823 - _e825), (_e828 - _e830)));
}
}
if _e610 {
phi_7021_ = -1f;
} else {
let _e834 = pp;
param_273 = _e834;
let _e835 = wmArch_f((&param_273));
phi_7021_ = _e835;
}
let _e837 = phi_7021_;
let _e838 = (_e837 < 0.01f);
phi_6029_ = _e838;
if _e838 {
phi_6028_ = _e610;
if _e754 {
let _e840 = pp[1u];
phi_6028_ = (_e840 > -0.36f);
}
let _e843 = phi_6028_;
phi_6029_ = _e843;
}
let _e845 = phi_6029_;
phi_7022_ = vec3<f32>(0f, 0f, 0f);
if _e845 {
let _e846 = ro_9;
param_274 = _e846;
let _e847 = rd_9;
param_275 = _e847;
param_276 = _e610;
let _e848 = wmStage_f((&param_274), (&param_275), (&param_276));
phi_7022_ = _e848;
}
let _e850 = phi_7022_;
phi_7025_ = _e850;
if _e610 {
param_277 = _e850;
let _e851 = (*p_7);
param_278 = _e851;
let _e852 = ro_9;
param_279 = _e852;
let _e853 = vp_1;
param_280 = _e853;
let _e854 = wmRow_f((&param_277), (&param_278), (&param_279), (&param_280));
phi_7025_ = _e854;
}
let _e856 = phi_7025_;
phi_7028_ = _e856;
if _e754 {
param_281 = _e856;
let _e857 = pp;
param_282 = _e857;
param_283 = _e837;
let _e858 = wmHouse_f((&param_281), (&param_282), (&param_283));
phi_7028_ = _e858;
}
let _e860 = phi_7028_;
phi_7029_ = _e860;
if (_e670 > 0f) {
let _e862 = (*p_7);
param_284 = _e862;
let _e863 = wmSnow_f((&param_284));
if _e610 {
phi_7026_ = 1f;
} else {
param_285 = -0.004f;
param_286 = 0.004f;
param_287 = _e837;
let _e864 = wmF_f((&param_285), (&param_286), (&param_287));
let _e866 = pp[1u];
phi_7026_ = (_e864 * smoothstep(-0.36f, -0.3f, _e866));
}
let _e870 = phi_7026_;
phi_7029_ = (_e860 + (_e863 * _e870));
}
let _e874 = phi_7029_;
param_288 = (_e874 * 1.9f);
let _e876 = screenOf_f((&param_288));
return _e876;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_289: f32;
var phi_7036_: f32;
let _e574 = given.uStand[0u];
param_289 = _e574;
let _e575 = rot_f((&param_289));
let _e576 = (*p_8);
(*p_8) = (_e575 * _e576);
let _e580 = given.uBend[0u];
if (_e580 > 1.5f) {
let _e582 = (6.2831855f / _e580);
let _e583 = (*p_8);
let _e584 = length(_e583);
if (_e584 > 0.00001f) {
let _e587 = (*p_8)[1u];
let _e589 = (*p_8)[0u];
phi_7036_ = atan2(_e587, _e589);
} else {
phi_7036_ = 0f;
}
let _e592 = phi_7036_;
let _e599 = abs(((_e592 - (floor((_e592 / _e582)) * _e582)) - (3.1415927f / _e580)));
(*p_8) = (vec2<f32>(cos(_e599), sin(_e599)) * _e584);
}
let _e606 = given.uBend[1u];
let _e608 = (*p_8);
let _e609 = (*p_8);
let _e614 = (*p_8);
(*p_8) = (_e614 * max(0.2f, (1f + ((0.55f * _e606) * dot(_e608, _e609)))));
let _e618 = given.uBend[2u];
let _e621 = (*p_8)[1u];
let _e624 = given.uTime;
let _e628 = (*p_8)[1u];
let _e636 = (*p_8)[0u];
let _e641 = (*p_8)[0u];
let _e650 = (*p_8);
(*p_8) = (_e650 + (vec2<f32>((sin(((_e621 * 9f) + (_e624 * 0.53f))) + (0.6f * sin(((_e628 * 21f) - (_e624 * 0.71f))))), (sin(((_e636 * 8f) - (_e624 * 0.47f))) + (0.6f * sin(((_e641 * 19f) + (_e624 * 0.67f)))))) * (0.02f * _e618)));
let _e652 = (*p_8);
let _e655 = given.uStand[3u];
let _e659 = given.uStand;
return ((_e652 / vec2(_e655)) + _e659.yz);
}
fn main_1() {
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var param_293: vec2<f32>;
var param_294: vec3<f32>;
var param_295: f32;
var param_296: vec3<f32>;
var param_297: vec2<f32>;
var phi_6680_: vec2<f32>;
var phi_6681_: vec3<f32>;
wmGlow = 1f;
wmPp = 1f;
let _e579 = gl_FragCoord_1[0u];
let _e582 = given.uRes[1u];
let _e584 = gl_FragCoord_1[1u];
let _e586 = gl_FragCoord_1;
let _e591 = vec4<f32>(_e579, (_e582 - _e584), _e586.z, _e586.w).xy;
let _e593 = given.uRes;
let _e597 = ((_e591 - (_e593 * 0.5f)) / vec2(_e582));
let _e599 = given.uSize;
let _e602 = (_e597 / vec2((0.5f + _e599)));
let _e604 = given.uWorld;
let _e605 = (_e604 > 0.5f);
phi_6680_ = _e602;
if _e605 {
param_290 = _e602;
let _e606 = worldStand_f((&param_290));
phi_6680_ = _e606;
}
let _e608 = phi_6680_;
param_291 = _e608;
let _e609 = render_f((&param_291));
let _e610 = max(_e609, vec3<f32>(0f, 0f, 0f));
phi_6681_ = _e610;
if _e605 {
param_292 = _e610;
param_293 = _e597;
let _e611 = worldColour_f((&param_292), (&param_293));
phi_6681_ = _e611;
}
let _e613 = phi_6681_;
param_294 = _e613;
let _e615 = given.uHue;
param_295 = _e615;
let _e616 = hueShift_f((&param_294), (&param_295));
param_296 = _e616;
let _e617 = grade_f((&param_296));
let _e619 = given.uTime;
param_297 = (_e591 + vec2((fract(_e619) * 91.7f)));
let _e624 = hash21_f((&param_297));
let _e629 = clamp((_e617 + vec3(((_e624 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e629.x, _e629.y, _e629.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
