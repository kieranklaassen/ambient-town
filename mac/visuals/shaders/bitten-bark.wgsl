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
var<private> btD: f32;
var<private> btW: f32;
var<private> btI: f32;
var<private> btK: f32;
var<private> btT: f32;
var<private> btG: f32;
var<private> btPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e568 = (*p);
(*p) = fract((_e568 * vec2<f32>(105.354f, 406.228f)));
let _e571 = (*p);
let _e572 = (*p);
let _e575 = (*p);
(*p) = (_e575 + vec2(dot(_e571, (_e572 + vec2<f32>(47.04f, 47.04f)))));
let _e579 = (*p)[0u];
let _e581 = (*p)[1u];
return fract((_e579 * _e581));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e568 = (*c);
let _e576 = (*c)[2u];
let _e580 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e568.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e580)) * _e576);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e570 = (*c_1);
let _e575 = (*c_1);
let _e581 = (*c_1)[2u];
let _e583 = (*c_1)[1u];
let _e586 = mix(vec4<f32>(_e570.z, _e570.y, -1f, 0.6666667f), vec4<f32>(_e575.y, _e575.z, 0f, -0.33333334f), vec4(step(_e581, _e583)));
q = _e586;
let _e589 = (*c_1)[0u];
let _e594 = (*c_1)[0u];
let _e599 = q[0u];
let _e600 = (*c_1)[0u];
r = mix(vec4<f32>(_e586.x, _e586.y, _e586.w, _e589), vec4<f32>(_e594, _e586.y, _e586.z, _e586.x), vec4(step(_e599, _e600)));
let _e605 = r[0u];
let _e607 = r[3u];
let _e609 = r[1u];
let _e611 = (_e605 - min(_e607, _e609));
let _e613 = r[2u];
let _e614 = r[3u];
let _e615 = r[1u];
let _e622 = r[0u];
let _e625 = r[0u];
return vec3<f32>(abs((_e613 + ((_e614 - _e615) / ((6f * _e611) + 0.000001f)))), (_e611 / (_e622 + 0.000001f)), _e625);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6478_: bool;
let _e572 = given.uCalm;
let _e573 = (_e572 <= 0f);
phi_6478_ = _e573;
if _e573 {
let _e575 = given.uPull;
phi_6478_ = (_e575 <= 0f);
}
let _e578 = phi_6478_;
if _e578 {
let _e579 = (*c_2);
return _e579;
}
let _e580 = (*c_2);
param = _e580;
let _e581 = gradeToHsv_f((&param));
h = _e581;
let _e583 = given.uArcMid;
let _e585 = given.uArcWide;
let _e587 = h[0u];
let _e595 = h[1u];
let _e598 = h[2u];
param_1 = vec3<f32>(fract((_e583 + (_e585 * sin((6.2831855f * (_e587 - 0.32f)))))), (_e595 * 0.9f), _e598);
let _e600 = gradeToRgb_f((&param_1));
let _e601 = (*c_2);
let _e603 = given.uPull;
(*c_2) = mix(_e601, _e600, vec3(_e603));
let _e606 = (*c_2);
let _e608 = (*c_2);
(*c_2) = mix(_e608, vec3(dot(_e606, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e572));
let _e612 = min(_e572, 0.5f);
let _e613 = (*c_2);
return ((_e613 * (1f - (0.2f * _e612))) + vec3((0.024f * _e612)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e569 = (*turn);
let _e570 = (_e569 * 6.2831855f);
let _e571 = cos(_e570);
let _e572 = (*c_3);
let _e574 = (*c_3);
let _e579 = (*c_3);
return (((_e572 * _e571) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e574) * sin(_e570))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e579)) * (1f - _e571)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e568 = (*c_4);
return dot(_e568, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6921_: f32;
var phi_6922_: vec3<f32>;
var phi_6923_: f32;
let _e572 = (*c_5);
let _e576 = given.uTouch[0u];
(*c_5) = (min(_e572, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e576)));
let _e580 = (*c_5);
let _e583 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e580, vec3((1f + (select(1.1f, 0.7f, (_e583 < 0f)) * _e583)))), vec3<f32>(0f, 0f, 0f));
let _e591 = (*c_5);
param_2 = _e591;
let _e592 = worldLight_f((&param_2));
let _e595 = given.uTouch[3u];
phi_6921_ = _e592;
if (_e595 > 0f) {
let _e597 = (*c_5);
(*c_5) = max((_e597 + vec3((_e595 * (1f - (2f * min(_e592, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e605 = (*c_5);
param_3 = _e605;
let _e606 = worldLight_f((&param_3));
phi_6921_ = _e606;
}
let _e608 = phi_6921_;
let _e610 = given.uToned;
if (_e610 > 0f) {
let _e612 = clamp(_e608, 0f, 1f);
if (_e612 < 0.5f) {
let _e616 = given.uTones[0i];
let _e619 = given.uTones[1i];
phi_6922_ = mix(_e616, _e619, vec3(smoothstep(0f, 0.5f, _e612)));
} else {
let _e625 = given.uTones[1i];
let _e628 = given.uTones[2i];
phi_6922_ = mix(_e625, _e628, vec3(smoothstep(0.5f, 1f, _e612)));
}
let _e633 = phi_6922_;
let _e634 = (*c_5);
(*c_5) = mix(_e634, _e633, vec3(_e610));
}
let _e637 = (*c_5);
param_4 = _e637;
let _e638 = worldLight_f((&param_4));
let _e640 = (*c_5);
let _e643 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e638), _e640, vec3((1f + (select(1.2f, 1f, (_e643 < 0f)) * _e643)))), vec3<f32>(0f, 0f, 0f));
let _e653 = given.uMist[3u];
if (_e653 > 0f) {
let _e656 = (*p_1)[1u];
let _e658 = clamp((0.5f + _e656), 0f, 1f);
let _e660 = given.uMistFrom;
if (_e660 < 0f) {
phi_6923_ = mix(1f, (1f - _e658), -(_e660));
} else {
phi_6923_ = mix(1f, _e658, _e660);
}
let _e667 = phi_6923_;
let _e668 = (*c_5);
let _e670 = given.uMist;
(*c_5) = mix(_e668, _e670.xyz, vec3(clamp((_e653 * mix(1f, (1.4f * _e667), abs(_e660))), 0f, 1f)));
}
let _e679 = (*c_5);
let _e681 = given.uEdge;
let _e682 = (*p_1);
return (_e679 * (1f - (_e681 * smoothstep(0.3f, 1.05f, length((_e682 * vec2<f32>(0.8f, 1.1f)))))));
}
fn btS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e570 = (*x);
let _e571 = (*a);
let _e573 = (*b);
let _e574 = (*a);
(*x) = clamp(((_e570 - _e571) / (_e573 - _e574)), 0f, 1f);
let _e578 = (*x);
let _e579 = (*x);
let _e581 = (*x);
return ((_e578 * _e579) * (3f - (2f * _e581)));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e570 = (*p_2);
param_5 = _e570;
let _e571 = hash21_f((&param_5));
let _e572 = (*p_2);
param_6 = ((_e572 + vec2(_e571)) + vec2<f32>(17.3f, 17.3f));
let _e576 = hash21_f((&param_6));
return vec2<f32>(_e571, _e576);
}
fn btFlake_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var n: vec2<f32>;
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e574 = (*p_3);
let _e577 = given.uTime;
let _e580 = (*p_3)[1u];
let _e586 = given.uTravel;
let _e587 = (_e586 * 0.45f);
let _e593 = ((_e574 * 9f) + vec2<f32>((0.5f * sin(((_e577 * 0.2f) + (_e580 * 5f)))), (_e587 - (floor((_e587 / 64f)) * 64f))));
let _e594 = floor(_e593);
n = _e594;
let _e596 = n[0u];
let _e598 = n[1u];
param_7 = vec2<f32>(_e596, (_e598 - (floor((_e598 / 64f)) * 64f)));
let _e604 = hash22_f((&param_7));
h_1 = _e604;
param_8 = 0.13f;
param_9 = 0.02f;
param_10 = length((((_e593 - _e594) - vec2<f32>(0.25f, 0.25f)) - (_e604 * 0.5f)));
let _e610 = btS_f((&param_8), (&param_9), (&param_10));
let _e612 = h_1[1u];
return (_e610 * step(0.45f, _e612));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e568 = (*a_1);
let _e569 = cos(_e568);
let _e570 = (*a_1);
let _e571 = sin(_e570);
return mat2x2<f32>(vec2<f32>(_e569, -(_e571)), vec2<f32>(_e571, _e569));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e573 = (*p_4);
let _e574 = floor(_e573);
let _e575 = (*p_4);
let _e576 = fract(_e575);
f = ((_e576 * _e576) * (vec2<f32>(3f, 3f) - (_e576 * 2f)));
param_11 = _e574;
let _e581 = hash21_f((&param_11));
param_12 = (_e574 + vec2<f32>(1f, 0f));
let _e583 = hash21_f((&param_12));
let _e585 = f[0u];
param_13 = (_e574 + vec2<f32>(0f, 1f));
let _e588 = hash21_f((&param_13));
param_14 = (_e574 + vec2<f32>(1f, 1f));
let _e590 = hash21_f((&param_14));
let _e591 = f[0u];
let _e594 = f[1u];
return mix(mix(_e581, _e583, _e585), mix(_e588, _e590, _e591), _e594);
}
fn btDrift_f(g: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
let _e578 = (*g);
param_15 = (_e578 * 2f);
let _e580 = noise_f((&param_15));
let _e581 = (*g);
param_16 = ((_e581 * 2f) + vec2<f32>(8f, 8f));
let _e584 = noise_f((&param_16));
let _e587 = (*g);
(*g) = (_e587 + (vec2<f32>(_e580, _e584) * 0.15f));
param_17 = 0.35f;
let _e589 = rot_f((&param_17));
let _e590 = (*g);
let _e592 = ((_e589 * _e590) * vec2<f32>(3.2f, 8.5f));
param_18 = 0.35f;
let _e593 = rot_f((&param_18));
let _e594 = (*g);
let _e596 = ((_e593 * _e594) * 34f);
param_19 = _e592;
let _e597 = noise_f((&param_19));
param_20 = (_e592 + vec2<f32>(0.09f, 0f));
let _e599 = noise_f((&param_20));
param_21 = (_e592 + vec2<f32>(0f, 0.09f));
let _e601 = noise_f((&param_21));
param_22 = _e596;
let _e602 = noise_f((&param_22));
param_23 = (_e596 + vec2<f32>(0.12f, 0f));
let _e604 = noise_f((&param_23));
param_24 = (_e596 + vec2<f32>(0f, 0.12f));
let _e606 = noise_f((&param_24));
return ((vec2<f32>((_e599 - _e597), (_e601 - _e597)) * vec2<f32>(1.1f, 2.6f)) + (vec2<f32>((_e604 - _e602), (_e606 - _e602)) * 0.5f));
}
fn btTwig_f(g_1: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> f32 {
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var v: vec2<f32>;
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
let _e585 = given.uTime;
param_25 = (0.5f + (0.012f * sin((_e585 * 0.23f))));
let _e590 = rot_f((&param_25));
let _e591 = (*g_1);
(*g_1) = (_e590 * (_e591 - vec2<f32>(0.1f, (0.02f + (0.006f * sin((_e585 * 0.31f)))))));
let _e600 = (*g_1)[0u];
let _e605 = (*g_1)[0u];
let _e611 = (*g_1)[1u];
(*g_1)[1u] = (_e611 + ((0.06f * sin(((_e600 * 3.1f) + 0.5f))) + (0.015f * sin((_e605 * 11f)))));
let _e613 = (*g_1)[0u];
let _e616 = (0.0095f - (0.005f * clamp(_e613, -1f, 1f)));
let _e617 = (*soft);
let _e619 = (*soft);
let _e622 = (*g_1)[1u];
param_26 = (_e616 + _e617);
param_27 = (_e616 - (_e619 * 0.6f));
param_28 = abs(_e622);
let _e624 = btS_f((&param_26), (&param_27), (&param_28));
let _e625 = (*g_1)[1u];
let _e627 = select(1f, -1f, (_e625 < 0f));
let _e628 = (*g_1)[0u];
let _e629 = (*g_1)[1u];
let _e636 = clamp(floor((((_e628 - (0.75f * abs(_e629))) * 5.882353f) + 0.5f)), -6f, 5f);
param_29 = (0.86f + (0.12f * sin(((_e636 * 5.1f) + _e627))));
let _e642 = rot_f((&param_29));
let _e643 = (*g_1)[0u];
let _e648 = (*g_1)[1u];
v = (_e642 * vec2<f32>(((_e643 - (_e636 * 0.17f)) - (0.04f * _e627)), abs(_e648)));
let _e656 = (0.1f * sin(((_e636 * 3.7f) + (_e627 * 2f))));
let _e657 = (0.22f + _e656);
let _e659 = v[0u];
let _e663 = (0.0045f * (1.3f - min((_e659 / _e657), 1f)));
let _e664 = v[0u];
let _e666 = v[0u];
let _e668 = v[0u];
let _e674 = v[1u];
v[1u] = (_e674 - (((0.35f * _e664) * _e666) - (0.006f * sin((_e668 * 50f)))));
param_30 = -0.01f;
param_31 = 0.02f;
let _e676 = v[0u];
param_32 = _e676;
let _e677 = btS_f((&param_30), (&param_31), (&param_32));
param_33 = _e657;
param_34 = (_e656 + 0.17f);
let _e679 = v[0u];
param_35 = _e679;
let _e680 = btS_f((&param_33), (&param_34), (&param_35));
let _e683 = (*soft);
let _e685 = (*soft);
let _e688 = v[1u];
param_36 = (_e663 + _e683);
param_37 = (_e663 - (_e685 * 0.6f));
param_38 = abs(_e688);
let _e690 = btS_f((&param_36), (&param_37), (&param_38));
return max(_e624, (((_e677 * _e680) * 0.85f) * _e690));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e568 = (*light);
(*light) = max(_e568, vec3<f32>(0f, 0f, 0f));
let _e570 = (*light);
let _e571 = (*light);
let _e575 = (*light);
(*light) = ((_e570 * (vec3<f32>(1f, 1f, 1f) + (_e571 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e575));
let _e578 = (*light);
return pow(_e578, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e568 = (*n_1);
return fract((sin((_e568 * 127.1f)) * 43758.547f));
}
fn btLake_f(p_5: ptr<function, vec2<f32>>, day: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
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
var param_56: f32;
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
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var phi_6668_: vec3<f32>;
var phi_6667_: f32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e605 = (*p_5)[1u];
let _e606 = (_e605 + 0.04f);
let _e607 = (*p_5);
let _e610 = given.uTime;
param_39 = ((_e607 * vec2<f32>(5f, 70f)) + vec2<f32>((0.05f * _e610), 0f));
let _e614 = noise_f((&param_39));
let _e616 = (*p_5);
param_40 = ((_e616 * vec2<f32>(19f, 160f)) - vec2<f32>((0.07f * _e610), 0f));
let _e621 = noise_f((&param_40));
let _e623 = ((_e614 * 0.6f) + (0.4f * _e621));
let _e624 = (*day);
let _e627 = given.uOwn[0i];
let _e628 = clamp(_e627, 0f, 1f);
let _e632 = (*day);
param_41 = 0f;
param_42 = 0.55f;
param_43 = _e606;
let _e634 = btS_f((&param_41), (&param_42), (&param_43));
let _e637 = (*day);
let _e641 = given.uOwn[1i];
let _e642 = clamp(_e641, 0f, 1f);
let _e648 = (*p_5)[0u];
param_44 = vec2<f32>((_e648 * 2.3f), 5f);
let _e651 = noise_f((&param_44));
let _e654 = (*p_5)[0u];
param_45 = vec2<f32>((_e654 * 30f), 2f);
let _e657 = noise_f((&param_45));
param_46 = 0.008f;
param_47 = -0.004f;
param_48 = (((_e605 + -0.02f) - (0.05f * _e651)) - (0.01f * _e657));
let _e660 = btS_f((&param_46), (&param_47), (&param_48));
let _e663 = (*day);
let _e665 = (*day);
param_49 = 0f;
param_50 = -0.5f;
param_51 = _e606;
let _e667 = btS_f((&param_49), (&param_50), (&param_51));
let _e670 = (*p_5)[0u];
let _e680 = (*day);
param_52 = 0.35f;
param_53 = 0.8f;
param_54 = _e623;
let _e681 = btS_f((&param_52), (&param_53), (&param_54));
param_55 = 0.5f;
param_56 = 0.75f;
param_57 = _e623;
let _e686 = btS_f((&param_55), (&param_56), (&param_57));
let _e689 = given.uHigh;
param_58 = 0.004f;
param_59 = -0.004f;
param_60 = _e606;
let _e698 = btS_f((&param_58), (&param_59), (&param_60));
phi_6668_ = mix(mix(mix((_e624 * mix(vec3<f32>(0.95f, 0.95f, 0.95f), vec3<f32>(1.25f, 0.95f, 0.7f), vec3(_e628))), (_e632 * vec3<f32>(0.42f, 0.55f, 0.75f)), vec3(_e634)), ((_e637 * vec3<f32>(0.3f, 0.36f, 0.42f)) * (1f - (0.5f * _e642))), vec3(_e660)), ((mix((_e663 * vec3<f32>(0.55f, 0.62f, 0.7f)), (_e665 * vec3<f32>(0.09f, 0.13f, 0.16f)), vec3(_e667)) + (_e680 * ((0.22f * _e681) + ((((0.35f + (0.6f * _e628)) * exp(-(pow(((abs((_e670 - 0.36f)) * 4f) / max((0.46f - _e605), 0.001f)), 2f)))) * _e686) * (1f + _e689))))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.75f, 1f, 0.6f), vec3(_e642))), vec3(_e698));
phi_6667_ = 0f;
loop {
let _e702 = phi_6668_;
let _e704 = phi_6667_;
local = _e702;
if (_e704 < 2f) {
let _e706 = (*p_5)[0u];
let _e707 = (9f * _e704);
let _e711 = ((_e706 * (26f - _e707)) + (5f * _e704));
let _e712 = floor(_e711);
param_61 = (_e712 + _e707);
let _e714 = hash11_f((&param_61));
let _e716 = (*p_5)[0u];
param_62 = -0.2f;
param_63 = 0.9f;
param_64 = abs((_e716 - 0.1f));
let _e719 = btS_f((&param_62), (&param_63), (&param_64));
let _e723 = ((-0.42f + ((0.34f * _e714) * _e719)) + (0.1f * _e714));
let _e727 = (*p_5)[1u];
let _e737 = (*p_5)[1u];
let _e741 = (*day);
let _e746 = (*p_5)[1u];
param_65 = 0.1f;
param_66 = 0f;
param_67 = abs(((_e746 - _e723) + 0.06f));
let _e750 = btS_f((&param_65), (&param_66), (&param_67));
param_68 = 0.07f;
param_69 = 0.02f;
param_70 = (abs(((((_e711 - _e712) - 0.5f) - ((_e714 - 0.5f) * (0.5f + (1.6f * (_e727 + 0.5f))))) - ((0.12f * sin(((_e610 * 0.4f) + _e712))) * (_e737 + 0.5f)))) - (0.04f * _e750));
let _e753 = btS_f((&param_68), (&param_69), (&param_70));
param_71 = (_e723 + 0.01f);
param_72 = _e723;
let _e756 = (*p_5)[1u];
param_73 = _e756;
let _e757 = btS_f((&param_71), (&param_72), (&param_73));
local_1 = mix(_e702, (_e741 * vec3<f32>(0.05f, 0.06f, 0.05f)), vec3((((0.6f + (0.4f * _e704)) * _e753) * _e757)));
continue;
} else {
break;
}
continuing {
let _e766 = local_1;
phi_6668_ = _e766;
phi_6667_ = (_e704 + 1f);
}
}
let _e763 = local;
return _e763;
}
fn btFrost_f(p_6: ptr<function, vec2<f32>>, much: ptr<function, f32>) -> f32 {
var v_1: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
let _e576 = (*p_6);
let _e577 = (_e576 - vec2<f32>(1.15f, -0.75f));
v_1 = _e577;
let _e578 = length(_e577);
let _e580 = v_1[0u];
let _e582 = v_1[1u];
let _e583 = atan2(_e580, _e582);
let _e584 = (*p_6);
param_74 = (_e584 * 6f);
let _e586 = noise_f((&param_74));
param_75 = vec2<f32>(((_e583 * 34f) + (3f * _e586)), (_e578 * 7f));
let _e592 = noise_f((&param_75));
param_76 = vec2<f32>(((_e583 * 110f) + (5f * _e586)), (_e578 * 22f));
let _e599 = noise_f((&param_76));
let _e601 = ((_e592 * 0.6f) + (0.4f * _e599));
let _e603 = (*p_6)[0u];
let _e606 = (*p_6)[1u];
let _e612 = (*much);
param_77 = 0f;
param_78 = 0.5f;
param_79 = ((((((_e603 * 0.5f) - (_e606 * 0.9f)) - 0.52f) + (0.2f * _e586)) + _e612) + (0.5f * (_e601 - 0.5f)));
let _e617 = btS_f((&param_77), (&param_78), (&param_79));
return (_e617 * (0.25f + (0.95f * _e601)));
}
fn btWood_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var phi_6659_: vec3<f32>;
var phi_6658_: i32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e608 = given.uOwn[0i];
let _e610 = clamp(-(_e608), 0f, 1f);
let _e611 = clamp(_e608, 0f, 1f);
let _e614 = given.uOwn[1i];
let _e615 = clamp(_e614, 0f, 1f);
let _e617 = (*p_7)[1u];
param_80 = -0.1f;
param_81 = 0.5f;
param_82 = _e617;
let _e618 = btS_f((&param_80), (&param_81), (&param_82));
param_83 = -0.1f;
param_84 = 0.48f;
param_85 = _e617;
let _e621 = btS_f((&param_83), (&param_84), (&param_85));
let _e624 = vec3(_e611);
param_86 = -0.2f;
param_87 = 0.5f;
param_88 = _e617;
let _e626 = btS_f((&param_86), (&param_87), (&param_88));
let _e629 = vec3(_e610);
let _e635 = vec3(_e615);
let _e637 = (mix(mix(mix(vec3<f32>(1.5f, 1.75f, 2.05f), vec3<f32>(1.05f, 1.38f, 1.9f), vec3(_e618)), mix(vec3<f32>(2.3f, 1f, 0.45f), vec3<f32>(0.55f, 0.55f, 1f), vec3(_e621)), _e624), mix(vec3<f32>(0.25f, 0.36f, 0.62f), vec3<f32>(0.08f, 0.13f, 0.32f), vec3(_e626)), _e629) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.95f, 1f, 0.72f), _e635));
let _e639 = (mix(mix(vec3<f32>(0.52f, 0.66f, 0.88f), vec3<f32>(0.4f, 0.22f, 0.3f), _e624), vec3<f32>(0.05f, 0.08f, 0.17f), _e629) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.72f, 0.34f), _e635));
let _e642 = (*p_7);
param_89 = ((_e642 * vec2<f32>(8f, 4f)) + vec2<f32>(3f, 3f));
let _e645 = noise_f((&param_89));
let _e647 = (*p_7);
param_90 = (_e647 * vec2<f32>(26f, 11f));
let _e649 = noise_f((&param_90));
param_91 = 0f;
param_92 = 0.5f;
param_93 = ((((_e645 * 0.6f) + (0.4f * _e649)) - 0.15f) - (1.3f * _e617));
let _e658 = btS_f((&param_91), (&param_92), (&param_93));
param_94 = -0.22f;
param_95 = -0.1f;
param_96 = _e617;
let _e660 = btS_f((&param_94), (&param_95), (&param_96));
let _e665 = (*p_7)[0u];
param_97 = -0.12f;
param_98 = -0.21f;
param_99 = (_e617 + (0.02f * sin((_e665 * 4f))));
let _e670 = btS_f((&param_97), (&param_98), (&param_99));
phi_6659_ = mix(mix(_e637, (_e639 * 1.02f), vec3((((0.8f + (0.2f * _e615)) * _e658) * _e660))), (mix(mix(vec3<f32>(1.35f, 1.55f, 1.85f), vec3<f32>(0.95f, 0.72f, 0.95f), _e624), vec3<f32>(0.2f, 0.28f, 0.5f), _e629) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.56f, 0.2f), _e635)), vec3(_e670));
phi_6658_ = 0i;
loop {
let _e674 = phi_6659_;
let _e676 = phi_6658_;
local_2 = _e674;
if (_e676 < 2i) {
let _e678 = f32(_e676);
let _e679 = (*p_7)[0u];
let _e681 = given.uTime;
let _e690 = (((_e679 + (0.012f * sin(((_e681 * 0.05f) + _e678)))) + (_e678 * 0.13f)) * mix(13f, 4.6f, _e678));
let _e691 = floor(_e690);
param_100 = (_e691 + (31f * _e678));
let _e694 = hash11_f((&param_100));
let _e702 = ((((_e690 - _e691) - 0.35f) - (0.3f * _e694)) - ((0.2f * (_e694 - 0.5f)) * _e617));
let _e706 = (mix(0.09f, 0.1f, _e678) * (0.6f + (0.8f * _e694)));
let _e709 = given.uSpace;
let _e711 = (mix(0.07f, 0.03f, _e678) * (0.8f + _e709));
param_101 = (_e706 + _e711);
param_102 = (_e706 - _e711);
param_103 = abs(_e702);
let _e715 = btS_f((&param_101), (&param_102), (&param_103));
let _e717 = (0.06f * _e694);
param_104 = (mix(-0.17f, -0.31f, _e678) - _e717);
param_105 = (mix(-0.12f, -0.28f, _e678) - _e717);
param_106 = _e617;
let _e721 = btS_f((&param_104), (&param_105), (&param_106));
param_107 = vec2<f32>(((_e702 * 8f) + (_e691 * 7f)), (_e617 * 64f));
let _e732 = noise_f((&param_107));
param_108 = vec2<f32>((_e691 * 3f), (_e617 * 10f));
let _e737 = noise_f((&param_108));
param_109 = 0.6f;
param_110 = 0.78f;
param_111 = ((_e732 * 0.7f) + (0.42f * _e737));
let _e740 = btS_f((&param_109), (&param_110), (&param_111));
param_112 = (_e706 * 1.1f);
param_113 = (_e706 * -0.7f);
param_114 = _e702;
let _e746 = btS_f((&param_112), (&param_113), (&param_114));
local_3 = mix(_e674, mix((_e639 * 0.95f), (mix((_e639 * 1.15f), (_e637 * 1.06f), vec3(_e746)) * (1f - ((0.6f * _e740) * (0.6f + (0.4f * _e694))))), vec3(_e678)), vec3(((((_e715 * _e721) * _e706) / (_e706 + (0.5f * _e711))) * mix(0.5f, 0.92f, _e678))));
continue;
} else {
break;
}
continuing {
let _e797 = local_3;
phi_6659_ = _e797;
phi_6658_ = (_e676 + 1i);
}
}
let _e763 = (*p_7);
let _e765 = length((_e763 - vec2<f32>(0.6f, 0.3f)));
param_115 = 0.034f;
param_116 = 0.022f;
param_117 = _e765;
let _e767 = btS_f((&param_115), (&param_116), (&param_117));
let _e776 = local_2;
let _e778 = (*p_7);
let _e779 = (_e778 - vec2<f32>(0.36f, -0.02f));
let _e781 = dot(_e779, _e779);
return mix(((_e776 + ((vec3<f32>(0.9f, 1f, 1.2f) * _e610) * ((0.9f * _e767) + (0.22f * exp((_e765 * -6f)))))) + ((vec3<f32>(2f, 0.8f, 0.25f) * _e611) * exp((_e781 * -22f)))), (vec3<f32>(1.35f, 1.5f, 1.65f) * (1f - (0.7f * _e610))), vec3((0.5f * clamp(-(_e614), 0f, 1f))));
}
fn btPane_f(p_8: ptr<function, vec2<f32>>, day_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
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
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
let _e598 = given.uRes[1u];
let _e599 = (1f / _e598);
let _e600 = (*p_8);
param_118 = _e600;
let _e601 = btWood_f((&param_118));
let _e603 = given.uDrone;
let _e607 = given.uLevel;
let _e611 = (*day_1);
let _e615 = given.uOwn[1i];
let _e620 = clamp(_e615, 0f, 1f);
let _e624 = given.uTime;
let _e629 = (*p_8);
param_119 = _e629;
param_120 = (((0.02f + (0.5f * clamp(-(_e615), 0f, 1f))) - (0.6f * _e620)) + (0.05f * sin((_e624 * 0.031f))));
let _e630 = btFrost_f((&param_119), (&param_120));
let _e634 = (*p_8);
param_121 = _e634;
let _e635 = btFlake_f((&param_121));
let _e636 = (*day_1);
let _e644 = (*p_8)[0u];
let _e649 = (*p_8)[1u];
let _e653 = min((abs((_e644 - 0.535f)) - 0.021f), (abs((_e649 - 0.235f)) - 0.014f));
let _e654 = (*day_1);
let _e655 = (*p_8);
param_122 = (_e655 * vec2<f32>(60f, 6f));
let _e657 = noise_f((&param_122));
param_123 = 0.006f;
param_124 = 0f;
param_125 = -(_e653);
let _e661 = btS_f((&param_123), (&param_124), (&param_125));
param_126 = 0f;
param_127 = 0.02f;
param_128 = _e653;
let _e665 = btS_f((&param_126), (&param_127), (&param_128));
let _e669 = (-1f / _e598);
param_129 = _e599;
param_130 = _e669;
param_131 = _e653;
let _e670 = btS_f((&param_129), (&param_130), (&param_131));
let _e673 = (*p_8)[1u];
let _e674 = (_e673 + 0.452f);
let _e675 = (*p_8)[0u];
let _e676 = (_e675 + 0.1f);
let _e678 = (*day_1);
param_132 = -0.06f;
param_133 = 0f;
param_134 = _e674;
let _e679 = btS_f((&param_132), (&param_133), (&param_134));
let _e683 = (*p_8);
param_135 = (_e683 * vec2<f32>(5f, 90f));
let _e685 = noise_f((&param_135));
let _e689 = (*day_1);
param_136 = -0.06f;
param_137 = 0f;
param_138 = _e674;
let _e694 = btS_f((&param_136), (&param_137), (&param_138));
param_139 = -0.006f;
param_140 = -0.001f;
param_141 = _e674;
let _e696 = btS_f((&param_139), (&param_140), (&param_141));
param_142 = _e599;
param_143 = _e669;
param_144 = _e674;
let _e702 = btS_f((&param_142), (&param_143), (&param_144));
return mix(mix(((mix((_e601 * ((0.74f + (0.22f * _e603)) + (0.12f * _e607))), (_e611 * 1.05f), vec3((0.85f * _e630))) + (((_e636 * _e635) * 0.3f) * (1f - (0.8f * _e620)))) * (0.72f + (0.28f * _e665))), (_e654 * ((0.1f + (0.03f * _e657)) + (0.16f * _e661))), vec3(_e670)), (((_e678 * (0.16f + (0.1f * _e679))) * (0.9f + (0.2f * _e685))) + (_e689 * (((vec3<f32>(0.3f, 0.15f, 0.05f) * exp(((_e676 * -2.6f) * (_e676 * 2.6f)))) * _e694) + vec3((0.3f * _e696))))), vec3(_e702));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e568 = (*k);
(*k) = clamp(_e568, 0f, 4f);
let _e570 = (*k);
let _e572 = i32(floor(_e570));
let _e575 = given.uKind[_e572];
let _e580 = given.uKind[min((_e572 + 1i), 4i)];
let _e581 = (*k);
return mix(_e575, _e580, vec3(fract(_e581)));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e568 = (*x_1);
let _e570 = (clamp(_e568, 0f, 1f) * 15f);
let _e572 = i32(floor(_e570));
let _e575 = given.uBands[_e572];
let _e580 = given.uBands[min((_e572 + 1i), 15i)];
return mix(_e575, _e580, fract(_e570));
}
fn btDepth_f(m: ptr<function, vec4<f32>>, rest: ptr<function, f32>, hue: ptr<function, vec3<f32>>) -> f32 {
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var phi_6666_: f32;
var phi_6665_: f32;
var phi_6664_: f32;
var phi_6663_: f32;
let _e577 = given.uEnergy;
let _e579 = (0.55f + (0.75f * _e577));
let _e581 = (*m)[3u];
let _e584 = (*rest);
let _e585 = (*m);
let _e587 = (*m)[3u];
let _e591 = (*m)[3u];
(*hue) = mix(vec3<f32>(1f, 1f, 1f), (_e585.xyz / vec3(max(_e587, 0.004f))), vec3((0.6f * clamp((_e591 * 2f), 0f, 1f))));
let _e599 = given.uCue;
let _e602 = (_e584 + ((0.75f * clamp((_e581 * _e579), 0f, 1f)) + (0.4f * _e599)));
let _e603 = btK;
if (_e603 < 0.5f) {
let _e606 = given.uLevel;
phi_6663_ = (_e602 + (0.22f + (0.2f * _e606)));
} else {
let _e610 = btK;
if (_e610 < 1.5f) {
let _e612 = btT;
param_145 = _e612;
let _e613 = band_f((&param_145));
let _e614 = (_e613 * _e579);
let _e617 = (*hue);
let _e618 = btT;
param_146 = (_e618 * 3f);
let _e620 = kindColour_f((&param_146));
(*hue) = mix(_e617, _e620, vec3((0.5f * clamp(_e614, 0f, 1f))));
phi_6664_ = (_e602 + (0.9f * _e614));
} else {
let _e625 = btK;
if (_e625 < 3.5f) {
let _e627 = btT;
let _e630 = given.uTravel;
let _e636 = pow((0.5f + (0.5f * sin(((_e627 * 16f) - (_e630 * 1.1f))))), 6f);
let _e638 = given.uPhrase;
let _e641 = btK;
let _e646 = (*hue);
let _e649 = given.uKind[3i];
(*hue) = mix(_e646, _e649, vec3(((0.7f * _e636) * _e638)));
phi_6665_ = (_e602 + (((_e638 * _e636) * _e579) * select(0.8f, 1.3f, (_e641 > 2.5f))));
} else {
let _e654 = btK;
phi_6666_ = _e602;
if (_e654 > 4.5f) {
let _e657 = given.uHits;
let _e661 = given.uKind[4i];
(*hue) = mix(vec3<f32>(1f, 1f, 1f), _e661, vec3<f32>(0.6f, 0.6f, 0.6f));
phi_6666_ = (_e657 * 1.5f);
}
let _e664 = phi_6666_;
phi_6665_ = _e664;
}
let _e666 = phi_6665_;
phi_6664_ = _e666;
}
let _e668 = phi_6664_;
phi_6663_ = _e668;
}
let _e670 = phi_6663_;
let _e671 = btI;
param_147 = ((_e671 * 0.137f) + 2f);
let _e674 = hash11_f((&param_147));
param_148 = 0.7f;
param_149 = 0.88f;
param_150 = _e674;
let _e675 = btS_f((&param_148), (&param_149), (&param_150));
let _e677 = given.uKeys;
let _e680 = given.uMic;
let _e687 = (*hue);
(*hue) = (_e687 + (vec3<f32>(2.4f, 1.5f, 0.3f) * (_e675 * _e677)));
let _e690 = btW;
return (min((_e670 + (_e675 * ((0.12f + _e677) + (0.6f * _e680)))), 1.4f) * _e690);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_400_: bool;
var phi_407_: bool;
var phi_414_: bool;
let _e569 = (*uv)[0u];
let _e570 = (_e569 < 0f);
phi_400_ = _e570;
if !(_e570) {
let _e572 = (*uv)[0u];
phi_400_ = (_e572 > 1f);
}
let _e575 = phi_400_;
phi_407_ = _e575;
if !(_e575) {
let _e578 = (*uv)[1u];
phi_407_ = (_e578 < 0f);
}
let _e581 = phi_407_;
phi_414_ = _e581;
if !(_e581) {
let _e584 = (*uv)[1u];
phi_414_ = (_e584 > 1f);
}
let _e587 = phi_414_;
if _e587 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e588 = (*uv);
let _e589 = textureSample(uMapT, uMapS, _e588);
return _e589;
}
fn btPut_f(o: ptr<function, vec2<f32>>, l: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, w: ptr<function, f32>, id: ptr<function, f32>, k_1: ptr<function, f32>, t: ptr<function, f32>) {
let _e574 = (*o);
let _e576 = (*r_1);
let _e577 = (*id);
let _e585 = ((_e574 * vec2<f32>(0.8f, 1f)) / vec2((_e576 * (0.82f + (0.36f * fract(((_e577 * 0.618f) + 0.3f)))))));
let _e586 = length(_e585);
let _e587 = btD;
if (_e586 < _e587) {
btD = _e586;
let _e589 = (*w);
btW = _e589;
let _e590 = (*id);
btI = _e590;
let _e591 = (*k_1);
btK = _e591;
let _e592 = (*t);
btT = _e592;
let _e593 = (*l);
btG = dot(_e585, _e593);
}
return;
}
fn btBite_f(v_2: ptr<function, vec2<f32>>, l_1: ptr<function, vec2<f32>>) {
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
let _e577 = (*v_2)[0u];
let _e581 = clamp(floor(((_e577 * 62.499996f) + 0.5f)), -2f, 2f);
let _e582 = (*v_2);
let _e589 = given.uHits;
param_151 = (_e582 - vec2<f32>((_e581 * 0.016f), ((-0.0035f * _e581) * _e581)));
let _e594 = (*l_1);
param_152 = _e594;
param_153 = (0.0072f * clamp((0.1f + (2.5f * _e589)), 0f, 1f));
param_154 = 1f;
param_155 = 900f;
param_156 = 5f;
param_157 = 0f;
btPut_f((&param_151), (&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157));
return;
}
fn btHem_f(v_3: ptr<function, vec2<f32>>, l_2: ptr<function, vec2<f32>>, w_1: ptr<function, f32>) {
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
let _e578 = (*v_3)[0u];
let _e581 = floor(((_e578 * 86.95652f) + 0.5f));
let _e582 = (*v_3);
let _e584 = (_e581 + 3f);
param_158 = (_e582 - vec2<f32>((_e581 * 0.0115f), (0.02f * (0.5f - abs((1f - ((_e584 - (floor((_e584 / 6f)) * 6f)) * 0.33333334f)))))));
let _e596 = (*l_2);
param_159 = _e596;
param_160 = 0.0038f;
let _e597 = (*w_1);
param_161 = _e597;
param_162 = _e581;
param_163 = 2f;
param_164 = 0f;
btPut_f((&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163), (&param_164));
return;
}
fn btFold_f(v_4: ptr<function, vec2<f32>>, l_3: ptr<function, vec2<f32>>, n_2: ptr<function, vec2<f32>>) {
let _e570 = (*v_4);
let _e571 = (*n_2);
let _e572 = dot(_e570, _e571);
if (_e572 > 0f) {
let _e575 = (*n_2);
let _e577 = (*v_4);
(*v_4) = (_e577 - (_e575 * (2f * _e572)));
let _e579 = (*l_3);
let _e580 = (*n_2);
let _e583 = (*n_2);
let _e585 = (*l_3);
(*l_3) = (_e585 - (_e583 * (2f * dot(_e579, _e580))));
}
return;
}
fn btStar_f(v_5: ptr<function, vec2<f32>>, l_4: ptr<function, vec2<f32>>, z: ptr<function, f32>, w_2: ptr<function, f32>, k_2: ptr<function, f32>) {
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
let _e599 = (*z);
let _e601 = select(0.0036f, 0.0044f, (_e599 > 0.04f));
let _e603 = (*v_5)[0u];
let _e607 = (*v_5)[1u];
let _e611 = (*l_4);
(*l_4) = (_e611 * vec2<f32>(select(1f, -1f, (_e603 < 0f)), select(1f, -1f, (_e607 < 0f))));
let _e613 = (*v_5);
(*v_5) = abs(_e613);
let _e615 = (*v_5);
param_165 = _e615;
let _e616 = (*l_4);
param_166 = _e616;
param_167 = vec2<f32>(-0.7071f, 0.7071f);
btFold_f((&param_165), (&param_166), (&param_167));
let _e617 = param_165;
(*v_5) = _e617;
let _e618 = param_166;
(*l_4) = _e618;
let _e619 = (*v_5);
param_168 = _e619;
let _e620 = (*l_4);
param_169 = _e620;
param_170 = vec2<f32>(-0.38268f, 0.92388f);
btFold_f((&param_168), (&param_169), (&param_170));
let _e621 = param_168;
(*v_5) = _e621;
let _e622 = param_169;
(*l_4) = _e622;
let _e624 = (*v_5);
param_171 = _e624;
let _e625 = (*l_4);
param_172 = _e625;
param_173 = (_e601 * 1.15f);
let _e626 = (*w_2);
param_174 = _e626;
param_175 = 1f;
let _e627 = (*k_2);
param_176 = _e627;
param_177 = 0f;
btPut_f((&param_171), (&param_172), (&param_173), (&param_174), (&param_175), (&param_176), (&param_177));
let _e628 = (*z);
let _e630 = select(2f, 4f, (_e628 > 0.04f));
let _e631 = (*z);
let _e632 = (vec2<f32>(-0.53f, 0.195f) * _e631);
let _e633 = (*v_5);
let _e634 = (*z);
let _e644 = (floor(((clamp((dot((_e633 - (vec2<f32>(1f, 0f) * _e634)), _e632) / dot(_e632, _e632)), 0f, 1f) * _e630) + 0.5f)) / _e630);
let _e645 = (*v_5);
let _e646 = (*z);
param_178 = ((_e645 - (vec2<f32>(1f, 0f) * _e646)) - (_e632 * _e644));
let _e652 = (*l_4);
param_179 = _e652;
param_180 = _e601;
let _e653 = (*w_2);
param_181 = _e653;
param_182 = (_e644 * 9f);
let _e654 = (*k_2);
param_183 = _e654;
param_184 = 0f;
btPut_f((&param_178), (&param_179), (&param_180), (&param_181), (&param_182), (&param_183), (&param_184));
let _e655 = (*z);
if (_e655 > 0.04f) {
let _e657 = (*v_5)[0u];
let _e658 = (*z);
let _e663 = clamp(floor((((_e657 / _e658) * 5f) + 0.5f)), 1f, 4f);
let _e664 = (*v_5);
let _e665 = (*z);
param_185 = (_e664 - vec2<f32>(((_e663 * _e665) * 0.2f), 0f));
let _e672 = (*l_4);
param_186 = _e672;
param_187 = (_e601 * 0.8f);
let _e673 = (*w_2);
param_188 = _e673;
param_189 = (_e663 * 3f);
let _e674 = (*k_2);
param_190 = _e674;
param_191 = 0f;
btPut_f((&param_185), (&param_186), (&param_187), (&param_188), (&param_189), (&param_190), (&param_191));
}
return;
}
fn btLeaf_f(v_6: ptr<function, vec2<f32>>, l_5: ptr<function, vec2<f32>>, len: ptr<function, f32>, wid: ptr<function, f32>, n_3: ptr<function, f32>, rib: ptr<function, f32>, w_3: ptr<function, f32>, id_1: ptr<function, f32>, k_3: ptr<function, f32>, t_1: ptr<function, f32>) {
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var phi_570_: bool;
var phi_582_: bool;
let _e592 = (*v_6)[1u];
let _e594 = select(1f, -1f, (_e592 < 0f));
let _e595 = (*v_6)[1u];
(*v_6)[1u] = (_e595 * _e594);
let _e598 = (*l_5)[1u];
(*l_5)[1u] = (_e598 * _e594);
let _e600 = (*len);
let _e601 = (*n_3);
let _e602 = (_e600 / _e601);
let _e604 = (*v_6)[0u];
let _e606 = (_e604 < -(_e602));
phi_570_ = _e606;
if !(_e606) {
let _e608 = (*v_6)[0u];
let _e609 = (*len);
phi_570_ = (_e608 > (_e609 + _e602));
}
let _e613 = phi_570_;
phi_582_ = _e613;
if !(_e613) {
let _e615 = (*v_6)[1u];
let _e616 = (*wid);
phi_582_ = (_e615 > ((_e616 * 1.2f) + _e602));
}
let _e621 = phi_582_;
if _e621 {
return;
}
let _e622 = (*v_6)[0u];
let _e626 = (*n_3);
let _e627 = clamp(floor(((_e622 / _e602) + 0.5f)), 0f, _e626);
let _e628 = (*n_3);
let _e629 = (_e627 / _e628);
let _e630 = (*wid);
let _e637 = ((((_e630 * 4f) * _e629) * (1f - _e629)) * (1.3f - (0.6f * _e629)));
let _e638 = (*v_6);
let _e639 = (_e627 * _e602);
let _e642 = (*id_1);
param_192 = (_e638 - vec2<f32>(_e639, _e637));
let _e647 = (*l_5);
param_193 = _e647;
param_194 = 0.0037f;
let _e648 = (*w_3);
param_195 = _e648;
param_196 = ((_e642 + (_e627 * 1.7f)) + (_e594 * 5.3f));
let _e649 = (*k_3);
param_197 = _e649;
let _e650 = (*t_1);
param_198 = _e650;
btPut_f((&param_192), (&param_193), (&param_194), (&param_195), (&param_196), (&param_197), (&param_198));
if ((_e627 > 0.5f) && (_e637 > 0.0095f)) {
let _e654 = (*v_6);
let _e657 = (*w_3);
let _e658 = (*rib);
let _e660 = (*id_1);
param_199 = (_e654 - vec2<f32>(_e639, 0f));
let _e663 = (*l_5);
param_200 = _e663;
param_201 = 0.0028f;
param_202 = (_e657 * _e658);
param_203 = (_e660 + (_e627 * 2.3f));
let _e664 = (*k_3);
param_204 = _e664;
let _e665 = (*t_1);
param_205 = _e665;
btPut_f((&param_199), (&param_200), (&param_201), (&param_202), (&param_203), (&param_204), (&param_205));
}
return;
}
fn btRings_f(q_1: ptr<function, vec2<f32>>, l_6: ptr<function, vec2<f32>>) {
var param_206: f32;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: f32;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var phi_6669_: f32;
let _e607 = (*q_1);
let _e608 = length(_e607);
if (_e608 > 0.0001f) {
let _e611 = (*q_1)[1u];
let _e613 = (*q_1)[0u];
phi_6669_ = atan2(_e611, _e613);
} else {
phi_6669_ = 0f;
}
let _e616 = phi_6669_;
let _e617 = (_e616 * 1.9098593f);
let _e619 = floor((_e617 + 0.5f));
let _e621 = (floor(_e617) + 0.5f);
param_206 = (_e619 * 0.5235988f);
let _e623 = rot_f((&param_206));
param_207 = (_e621 * 0.5235988f);
let _e625 = rot_f((&param_207));
let _e626 = (*q_1);
let _e627 = (_e623 * _e626);
let _e628 = (*q_1);
let _e629 = (_e625 * _e628);
let _e631 = (*l_6);
let _e635 = given.uOwn[6i];
let _e637 = clamp(-(_e635), 0f, 1f);
param_208 = (_e629 - vec2<f32>(0.12f, 0f));
param_209 = (_e625 * _e631);
param_210 = 0.085f;
param_211 = 0.017f;
param_212 = 7f;
param_213 = 0.8f;
param_214 = _e637;
param_215 = (_e621 * 7f);
param_216 = 2f;
param_217 = (abs(_e621) * 0.16666667f);
btLeaf_f((&param_208), (&param_209), (&param_210), (&param_211), (&param_212), (&param_213), (&param_214), (&param_215), (&param_216), (&param_217));
let _e642 = (*l_6);
let _e646 = (abs(_e619) * 0.16666667f);
param_218 = (_e627 - vec2<f32>(0.185f, 0f));
param_219 = (_e623 * _e642);
param_220 = 0.115f;
param_221 = 0.027f;
param_222 = 9f;
param_223 = 0.8f;
param_224 = _e637;
param_225 = (_e619 * 7f);
param_226 = 2f;
param_227 = _e646;
btLeaf_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223), (&param_224), (&param_225), (&param_226), (&param_227));
let _e648 = (*l_6);
param_228 = (_e629 - vec2<f32>(0.262f, 0f));
param_229 = (_e625 * _e648);
param_230 = 0.032f;
param_231 = _e637;
param_232 = 2f;
btStar_f((&param_228), (&param_229), (&param_230), (&param_231), (&param_232));
param_233 = _e616;
let _e655 = rot_f((&param_233));
let _e656 = (*l_6);
param_234 = vec2<f32>((_e616 * 0.3623958f), (_e608 - 0.342f));
param_235 = (_e655 * _e656);
param_236 = _e637;
btHem_f((&param_234), (&param_235), (&param_236));
let _e659 = (*l_6);
param_237 = (_e627 - vec2<f32>(0.327f, 0f));
param_238 = (_e623 * _e659);
param_239 = 0.0045f;
param_240 = _e637;
param_241 = _e619;
param_242 = 3f;
param_243 = _e646;
btPut_f((&param_237), (&param_238), (&param_239), (&param_240), (&param_241), (&param_242), (&param_243));
return;
}
fn btFlower_f(v_7: ptr<function, vec2<f32>>, l_7: ptr<function, vec2<f32>>, z_1: ptr<function, f32>, w_4: ptr<function, f32>) {
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: vec2<f32>;
var param_251: vec2<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var phi_6657_: f32;
let _e587 = (*z_1);
let _e589 = (*v_7);
param_244 = _e589;
let _e590 = (*l_7);
param_245 = _e590;
param_246 = (_e587 * 0.47f);
param_247 = 1f;
param_248 = 0f;
btStar_f((&param_244), (&param_245), (&param_246), (&param_247), (&param_248));
let _e591 = (*v_7);
let _e592 = (*v_7);
if (dot(_e591, _e592) > 0.00000001f) {
let _e596 = (*v_7)[1u];
let _e598 = (*v_7)[0u];
phi_6657_ = atan2(_e596, _e598);
} else {
phi_6657_ = 0f;
}
let _e601 = phi_6657_;
let _e604 = floor(((_e601 * 2.546479f) + 0.5f));
param_249 = (_e604 * 0.3926991f);
let _e606 = rot_f((&param_249));
let _e607 = (*v_7);
let _e609 = (*z_1);
let _e613 = (*l_7);
let _e615 = (*z_1);
let _e617 = (*z_1);
param_250 = ((_e606 * _e607) - vec2<f32>((_e609 * 0.55f), 0f));
param_251 = (_e606 * _e613);
param_252 = (_e615 * 0.45f);
param_253 = (_e617 * 0.068f);
param_254 = 5f;
param_255 = 0f;
let _e623 = (*w_4);
param_256 = _e623;
param_257 = ((_e604 * 7f) + 20f);
param_258 = 1f;
param_259 = (abs(_e604) * 0.125f);
btLeaf_f((&param_250), (&param_251), (&param_252), (&param_253), (&param_254), (&param_255), (&param_256), (&param_257), (&param_258), (&param_259));
return;
}
fn btFly_f(v_8: ptr<function, vec2<f32>>, l_8: ptr<function, vec2<f32>>, z_2: ptr<function, f32>, w_5: ptr<function, f32>) {
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
let _e600 = (*v_8)[1u];
let _e602 = select(1f, -1f, (_e600 < 0f));
let _e604 = (*v_8)[0u];
let _e605 = (*z_2);
let _e610 = clamp(floor(((_e604 / (_e605 * 0.115f)) + 0.5f)), -8f, 2f);
let _e611 = (*v_8)[1u];
(*v_8)[1u] = (_e611 * _e602);
let _e614 = (*l_8)[1u];
(*l_8)[1u] = (_e614 * _e602);
let _e616 = (*v_8);
let _e617 = (*z_2);
param_260 = -2f;
param_261 = 1f;
param_262 = _e610;
let _e622 = btS_f((&param_260), (&param_261), (&param_262));
param_263 = (_e616 - vec2<f32>(((_e610 * _e617) * 0.115f), 0f));
let _e626 = (*l_8);
param_264 = _e626;
param_265 = (0.0036f + (0.0016f * _e622));
let _e627 = (*w_5);
param_266 = _e627;
param_267 = (70f + _e610);
param_268 = 4f;
param_269 = 0f;
btPut_f((&param_263), (&param_264), (&param_265), (&param_266), (&param_267), (&param_268), (&param_269));
let _e628 = (*v_8);
let _e629 = (*z_2);
let _e631 = (*z_2);
param_270 = (_e628 - vec2<f32>((_e629 * 0.32f), (0.05f * _e631)));
let _e635 = (*l_8);
param_271 = _e635;
param_272 = 0.0042f;
let _e636 = (*w_5);
param_273 = _e636;
param_274 = 70f;
param_275 = 4f;
param_276 = 0f;
btPut_f((&param_270), (&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276));
let _e637 = (*z_2);
let _e639 = (*v_8)[0u];
let _e640 = step((0.06f * _e637), _e639);
param_277 = mix(1.86f, 1.32f, _e640);
let _e642 = rot_f((&param_277));
let _e643 = (*v_8);
let _e644 = (*z_2);
let _e645 = (0.1f * _e640);
let _e650 = (*l_8);
let _e652 = (*z_2);
let _e655 = (*z_2);
param_278 = (_e642 * (_e643 - (vec2<f32>(_e645, 0.06f) * _e644)));
param_279 = (_e642 * _e650);
param_280 = (_e652 * (0.7f + _e645));
param_281 = (_e655 * 0.1f);
param_282 = 9f;
param_283 = 0f;
let _e658 = (*w_5);
param_284 = _e658;
param_285 = (80f + _e640);
param_286 = 4f;
param_287 = 0f;
btLeaf_f((&param_278), (&param_279), (&param_280), (&param_281), (&param_282), (&param_283), (&param_284), (&param_285), (&param_286), (&param_287));
return;
}
fn btSpray_f(v_9: ptr<function, vec2<f32>>, l_9: ptr<function, vec2<f32>>, n_4: ptr<function, f32>, gap: ptr<function, f32>, leaf: ptr<function, f32>, shrink: ptr<function, f32>, w_6: ptr<function, f32>, id_2: ptr<function, f32>) {
var param_288: vec2<f32>;
var param_289: vec2<f32>;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: vec2<f32>;
var param_297: vec2<f32>;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var phi_802_: bool;
var phi_6655_: vec2<f32>;
var phi_6653_: f32;
var phi_6651_: f32;
let _e593 = (*n_4);
let _e595 = (*gap);
let _e596 = ((_e593 + 0.6f) * _e595);
let _e597 = (*gap);
let _e598 = (_e597 * 0.25f);
let _e600 = (*v_9)[0u];
let _e606 = clamp(floor(((_e600 / _e598) + 0.5f)), 0f, floor((_e596 / _e598)));
let _e607 = (*v_9);
let _e608 = (_e606 * _e598);
let _e611 = (*id_2);
param_288 = (_e607 - vec2<f32>(_e608, 0f));
let _e613 = (*l_9);
param_289 = _e613;
param_290 = 0.0037f;
let _e614 = (*w_6);
param_291 = _e614;
param_292 = (_e611 + _e606);
param_293 = 3f;
param_294 = _e608;
btPut_f((&param_288), (&param_289), (&param_290), (&param_291), (&param_292), (&param_293), (&param_294));
let _e616 = (*v_9)[1u];
let _e618 = select(1f, -1f, (_e616 < 0f));
let _e619 = (*v_9)[1u];
(*v_9)[1u] = (_e619 * _e618);
let _e622 = (*l_9)[1u];
(*l_9)[1u] = (_e622 * _e618);
param_295 = 0.8f;
let _e624 = rot_f((&param_295));
let _e625 = (*v_9)[0u];
let _e626 = (*v_9)[1u];
let _e629 = (*gap);
let _e633 = (*n_4);
let _e634 = clamp(floor((((_e625 - (0.97f * _e626)) / _e629) + 0.5f)), 0f, _e633);
let _e635 = (*leaf);
let _e636 = (*shrink);
let _e638 = (*n_4);
let _e643 = (*id_2);
let _e650 = (*v_9);
let _e651 = (*gap);
let _e657 = (*l_9);
(*l_9) = (_e624 * _e657);
let _e659 = (*v_9)[0u];
let _e660 = (_e659 > _e596);
phi_802_ = _e660;
if _e660 {
let _e661 = (*v_9)[1u];
let _e662 = (*leaf);
phi_802_ = (_e661 < (0.2f * _e662));
}
let _e666 = phi_802_;
phi_6655_ = ((_e624 * (_e650 - vec2<f32>((_e634 * _e651), 0.004f))) - vec2<f32>(0.008f, 0f));
phi_6653_ = _e634;
phi_6651_ = ((_e635 * (1f - ((_e636 * _e634) / _e638))) * (0.9f + (0.1f * sin((((_e634 * 2.4f) + _e643) + _e618)))));
if _e666 {
let _e667 = (*v_9);
let _e670 = (*leaf);
let _e671 = (*shrink);
let _e675 = (*n_4);
phi_6655_ = (_e667 - vec2<f32>(_e596, 0f));
phi_6653_ = (_e675 + 1f);
phi_6651_ = (_e670 * (1f - (0.7f * _e671)));
}
let _e678 = phi_6655_;
let _e680 = phi_6653_;
let _e682 = phi_6651_;
let _e685 = (*id_2);
let _e689 = (*gap);
param_296 = _e678;
let _e691 = (*l_9);
param_297 = _e691;
param_298 = (_e682 * 0.86f);
param_299 = (_e682 * 0.2f);
param_300 = 7f;
param_301 = 0.8f;
let _e692 = (*w_6);
param_302 = _e692;
param_303 = ((_e685 + (_e680 * 11f)) + _e618);
param_304 = 2f;
param_305 = (_e680 * _e689);
btLeaf_f((&param_296), (&param_297), (&param_298), (&param_299), (&param_300), (&param_301), (&param_302), (&param_303), (&param_304), (&param_305));
return;
}
fn btMarks_f(q_2: ptr<function, vec2<f32>>, l_10: ptr<function, vec2<f32>>, held: ptr<function, bool>) -> vec2<f32> {
var f_1: vec2<f32>;
var kind: vec4<f32>;
var sz: vec4<f32>;
var v_10: vec2<f32>;
var param_306: f32;
var fly: vec2<f32>;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: vec2<f32>;
var param_311: vec2<f32>;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: vec2<f32>;
var param_319: vec2<f32>;
var param_320: f32;
var param_321: f32;
var param_322: vec2<f32>;
var param_323: vec2<f32>;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: vec2<f32>;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: f32;
var param_333: f32;
var param_334: vec2<f32>;
var param_335: vec2<f32>;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var phi_6670_: f32;
var phi_3292_: bool;
var phi_6687_: vec2<f32>;
var phi_6688_: vec2<f32>;
var phi_6686_: vec2<f32>;
var phi_6690_: vec2<f32>;
var phi_6689_: vec2<f32>;
var phi_6696_: vec2<f32>;
var phi_6692_: vec2<f32>;
var phi_6685_: vec2<f32>;
var phi_6673_: f32;
var phi_6671_: f32;
let _e609 = given.uOwn[3i];
let _e615 = given.uOwn[6i];
let _e617 = clamp(-(_e615), 0f, 1f);
let _e618 = (1f - _e617);
let _e619 = ((1f - clamp(-(_e609), 0f, 1f)) * _e618);
let _e621 = (*q_2)[1u];
let _e624 = (*q_2)[1u];
let _e625 = step(0f, _e624);
btD = 9f;
btW = 0f;
btI = 0f;
btK = 2f;
btT = 0f;
btG = 0f;
let _e627 = (*q_2)[0u];
let _e628 = (*q_2)[1u];
f_1 = vec2<f32>(_e627, abs(_e628));
kind = vec4<f32>(14f, 0.058f, 0.075f, 0.35f);
let _e631 = clamp(_e609, 0f, 1f);
sz = vec4<f32>(0.085f, 0.03f, _e619, _e631);
let _e633 = (*held);
if _e633 {
phi_6670_ = 1f;
} else {
phi_6670_ = ((_e625 * 2f) - 1f);
}
let _e637 = phi_6670_;
let _e639 = (*l_10)[1u];
(*l_10)[1u] = (_e639 * _e637);
let _e641 = (*held);
if _e641 {
let _e642 = (*q_2)[0u];
f_1[0u] = (0.46f - abs((abs(_e642) - 0.46f)));
sz[1u] = 0.026f;
if (_e625 > 0.5f) {
param_306 = 0.98f;
let _e650 = rot_f((&param_306));
let _e651 = f_1;
v_10 = (_e650 * (_e651 - vec2<f32>(0.066f, 0.097f)));
let _e655 = v_10[0u];
let _e657 = v_10[0u];
let _e660 = v_10[1u];
v_10[1u] = (_e660 + ((0.55f * _e655) * _e657));
kind = vec4<f32>(5f, 0.053f, 0.092f, 0.45f);
param_307 = 0.35f;
let _e662 = rot_f((&param_307));
let _e663 = f_1;
fly = (_e662 * (_e663 - vec2<f32>(0.3f, 0.1f)));
let _e666 = f_1[0u];
let _e667 = (_e666 < 0.17f);
phi_3292_ = _e667;
if _e667 {
let _e669 = f_1[1u];
phi_3292_ = (_e669 > 0.1f);
}
let _e672 = phi_3292_;
if _e672 {
let _e673 = (*q_2)[1u];
let _e675 = f_1[0u];
fly = vec2<f32>((_e673 - 0.265f), _e675);
sz[0u] = 0.13f;
}
let _e678 = f_1;
let _e680 = f_1[0u];
phi_6687_ = (_e678 - vec2<f32>(0.36f, 0.25f));
if (_e680 < 0.22f) {
let _e682 = f_1;
sz[1u] = 0.022f;
sz[2u] = _e631;
phi_6687_ = (_e682 - vec2<f32>(0.09f, 0.395f));
}
let _e687 = phi_6687_;
phi_6686_ = _e687;
} else {
param_308 = 0.42f;
let _e688 = rot_f((&param_308));
let _e689 = f_1;
v_10 = (_e688 * (_e689 - vec2<f32>(0.1f, 0.06f)));
let _e693 = v_10[0u];
let _e695 = v_10[0u];
let _e698 = v_10[1u];
v_10[1u] = (_e698 - ((0.5f * _e693) * _e695));
kind = vec4<f32>(5f, 0.043f, 0.066f, 0.35f);
let _e700 = f_1[0u];
if (_e700 < 0.06f) {
let _e703 = f_1[1u];
let _e705 = (*q_2)[0u];
v_10 = vec2<f32>((_e703 - 0.13f), _e705);
kind = vec4<f32>(3f, 0.036f, 0.05f, 0.3f);
}
fly = vec2<f32>(9f, 9f);
let _e707 = f_1;
let _e709 = f_1[0u];
phi_6688_ = (_e707 - vec2<f32>(0.145f, 0.235f));
if (_e709 > 0.23f) {
let _e711 = f_1;
sz[1u] = 0.02f;
sz[2u] = _e631;
phi_6688_ = (_e711 - vec2<f32>(0.31f, 0.045f));
}
let _e716 = phi_6688_;
phi_6686_ = _e716;
}
let _e718 = phi_6686_;
let _e719 = f_1;
let _e725 = given.uTime;
let _e728 = (0.5f * sin((_e725 * 0.047f)));
let _e729 = (0.75f + _e728);
param_309 = (_e728 + -0.82000005f);
let _e731 = rot_f((&param_309));
let _e732 = f_1;
phi_6696_ = (_e731 * (_e732 - (vec2<f32>(cos(_e729), sin(_e729)) * (0.22f + (0.09f * sin((_e725 * 0.071f)))))));
phi_6692_ = (_e719 - vec2<f32>(0f, (0.315f + (0.12f * _e625))));
phi_6685_ = _e718;
phi_6673_ = select(130f, 40f, (_e621 > 0f));
} else {
let _e744 = f_1[0u];
let _e747 = f_1[1u];
let _e749 = f_1[0u];
v_10 = vec2<f32>((_e744 + 0.36f), ((_e747 - 0.085f) - (0.03f * sin(((_e749 * 8f) + 2.2f)))));
let _e756 = (*q_2)[0u];
let _e758 = f_1[1u];
fly = vec2<f32>((_e756 + 0.16f), _e758);
let _e760 = (*q_2)[0u];
if (_e760 > 0.06f) {
let _e762 = (*q_2)[0u];
fly[0u] = (_e762 - 0.27f);
sz[0u] = 0.07f;
}
let _e766 = f_1;
let _e768 = (*q_2)[0u];
phi_6690_ = (_e766 - vec2<f32>(-0.65f, 0.11f));
if (_e768 > -0.56f) {
let _e770 = f_1;
sz[1u] = 0.039f;
sz[2u] = _e618;
phi_6690_ = (_e770 - vec2<f32>(0.08f, 0f));
}
let _e776 = phi_6690_;
let _e777 = f_1[1u];
phi_6689_ = _e776;
if (_e777 > 0.195f) {
let _e779 = f_1[0u];
let _e780 = f_1[0u];
let _e786 = f_1[1u];
sz[1u] = 0.026f;
sz[2u] = _e631;
phi_6689_ = vec2<f32>((_e779 - (floor(((_e780 * 6.25f) + 0.5f)) * 0.16f)), (_e786 - 0.23f));
}
let _e793 = phi_6689_;
let _e794 = f_1;
let _e797 = given.uTime;
phi_6696_ = (_e794 - vec2<f32>((-0.1f + (0.4f * sin((_e797 * 0.047f)))), (0.1f + (0.04f * sin((_e797 * 0.081f))))));
phi_6692_ = (_e794 - vec2<f32>(0f, 0.277f));
phi_6685_ = _e793;
phi_6673_ = 40f;
}
let _e809 = phi_6696_;
let _e811 = phi_6692_;
let _e813 = phi_6685_;
let _e815 = phi_6673_;
let _e817 = (*l_10)[0u];
let _e818 = (*l_10)[1u];
let _e819 = (*held);
if _e819 {
phi_6671_ = 1f;
} else {
phi_6671_ = ((_e625 * 2f) - 1f);
}
let _e823 = phi_6671_;
let _e826 = v_10;
param_310 = _e826;
let _e827 = (*l_10);
param_311 = _e827;
let _e829 = kind[0u];
param_312 = _e829;
let _e831 = kind[1u];
param_313 = _e831;
let _e833 = kind[2u];
param_314 = _e833;
let _e835 = kind[3u];
param_315 = _e835;
param_316 = _e619;
param_317 = _e815;
btSpray_f((&param_310), (&param_311), (&param_312), (&param_313), (&param_314), (&param_315), (&param_316), (&param_317));
let _e836 = fly;
param_318 = _e836;
let _e837 = (*l_10);
param_319 = _e837;
let _e839 = sz[0u];
param_320 = _e839;
param_321 = _e619;
btFly_f((&param_318), (&param_319), (&param_320), (&param_321));
param_322 = _e813;
let _e840 = (*l_10);
param_323 = _e840;
let _e842 = sz[1u];
param_324 = _e842;
let _e844 = sz[2u];
param_325 = _e844;
param_326 = 2f;
btStar_f((&param_322), (&param_323), (&param_324), (&param_325), (&param_326));
param_327 = _e811;
let _e846 = (*l_10);
param_328 = _e846;
param_329 = (_e631 * _e618);
btHem_f((&param_327), (&param_328), (&param_329));
let _e847 = (*held);
if !(_e847) {
let _e851 = f_1[0u];
f_1[0u] = (_e851 + (0.5f * _e618));
} else {
let _e853 = (*q_2);
f_1 = _e853;
}
let _e855 = f_1;
param_330 = _e855;
let _e856 = (*l_10);
param_331 = _e856;
param_332 = 0.115f;
param_333 = max(_e619, _e617);
btFlower_f((&param_330), (&param_331), (&param_332), (&param_333));
if (_e615 < 0f) {
let _e858 = (*q_2);
param_334 = _e858;
param_335 = vec2<f32>(_e817, (_e818 * _e823));
btRings_f((&param_334), (&param_335));
}
let _e860 = given.uHits;
if (_e860 > 0.003f) {
param_336 = _e809;
let _e862 = (*l_10);
param_337 = _e862;
btBite_f((&param_336), (&param_337));
}
return _e809;
}
fn btScrap_f(v_11: ptr<function, vec2<f32>>, l_11: ptr<function, vec2<f32>>, h_2: ptr<function, f32>) {
var param_338: vec2<f32>;
var param_339: vec2<f32>;
var param_340: f32;
var param_341: f32;
var param_342: vec2<f32>;
var param_343: vec2<f32>;
var param_344: f32;
var param_345: f32;
var param_346: vec2<f32>;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: vec2<f32>;
var param_352: vec2<f32>;
var param_353: f32;
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: vec2<f32>;
var param_363: vec2<f32>;
btD = 9f;
btW = 0f;
btI = 0f;
btK = 2f;
let _e596 = (*h_2);
btT = _e596;
btG = 0f;
let _e597 = (*h_2);
if (_e597 < 0.34f) {
let _e599 = (*v_11);
param_338 = _e599;
let _e600 = (*l_11);
param_339 = _e600;
param_340 = 0.07f;
param_341 = 1f;
btFlower_f((&param_338), (&param_339), (&param_340), (&param_341));
} else {
let _e601 = (*h_2);
if (_e601 < 0.56f) {
let _e603 = (*v_11);
param_342 = (_e603 - vec2<f32>(0.02f, 0f));
let _e605 = (*l_11);
param_343 = _e605;
param_344 = 0.075f;
param_345 = 1f;
btFly_f((&param_342), (&param_343), (&param_344), (&param_345));
} else {
let _e606 = (*h_2);
if (_e606 < 0.78f) {
let _e608 = (*v_11);
param_346 = _e608;
let _e609 = (*l_11);
param_347 = _e609;
param_348 = 0.048f;
param_349 = 1f;
param_350 = 2f;
btStar_f((&param_346), (&param_347), (&param_348), (&param_349), (&param_350));
let _e611 = (*v_11)[0u];
let _e613 = (*v_11)[1u];
param_351 = vec2<f32>(_e611, (abs(_e613) - 0.064f));
let _e617 = (*l_11);
param_352 = _e617;
param_353 = 1f;
btHem_f((&param_351), (&param_352), (&param_353));
} else {
let _e618 = (*v_11);
param_354 = (_e618 + vec2<f32>(0.07f, 0f));
let _e620 = (*l_11);
param_355 = _e620;
param_356 = 3f;
param_357 = 0.036f;
param_358 = 0.05f;
param_359 = 0.4f;
param_360 = 1f;
let _e621 = (*h_2);
param_361 = _e621;
btSpray_f((&param_354), (&param_355), (&param_356), (&param_357), (&param_358), (&param_359), (&param_360), (&param_361));
}
}
}
let _e623 = given.uHits;
if (_e623 > 0.003f) {
let _e625 = (*v_11);
param_362 = (_e625 - vec2<f32>(0.03f, 0.03f));
let _e627 = (*l_11);
param_363 = _e627;
btBite_f((&param_362), (&param_363));
}
return;
}
fn btBark_f(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_364: vec2<f32>;
var param_365: vec2<f32>;
var param_366: vec2<f32>;
var param_367: vec2<f32>;
var param_368: vec2<f32>;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var g_2: vec2<f32>;
var param_378: f32;
var h_3: vec2<f32>;
var param_379: vec2<f32>;
var e: vec2<f32>;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: vec2<f32>;
var phi_6662_: f32;
var phi_6661_: i32;
var local_4: f32;
var local_5: f32;
let _e594 = (*q_3);
param_364 = (_e594 * vec2<f32>(5f, 2f));
let _e596 = noise_f((&param_364));
let _e599 = (*q_3)[1u];
(*q_3)[1u] = (_e599 + (0.012f * _e596));
let _e601 = (*q_3);
param_365 = ((_e601 * vec2<f32>(2.6f, 11f)) + vec2<f32>(4f, 4f));
let _e604 = noise_f((&param_365));
let _e605 = (*q_3);
param_366 = (_e605 * vec2<f32>(50f, 20f));
let _e607 = noise_f((&param_366));
let _e609 = (_e604 + (0.12f * _e607));
let _e610 = (*q_3);
param_367 = (_e610 * vec2<f32>(9f, 120f));
let _e612 = noise_f((&param_367));
let _e614 = (*q_3);
param_368 = (_e614 * vec2<f32>(26f, 330f));
let _e616 = noise_f((&param_368));
param_369 = 0.004f;
param_370 = 0.0015f;
let _e619 = btPx;
param_371 = _e619;
let _e620 = btS_f((&param_369), (&param_370), (&param_371));
param_372 = 0.58f;
param_373 = 0.6f;
param_374 = _e609;
let _e625 = btS_f((&param_372), (&param_373), (&param_374));
param_375 = 0.3f;
param_376 = 0.28f;
param_377 = _e609;
let _e628 = btS_f((&param_375), (&param_376), (&param_377));
phi_6662_ = 0f;
phi_6661_ = 0i;
loop {
let _e632 = phi_6662_;
let _e634 = phi_6661_;
local_4 = _e632;
if (_e634 < 2i) {
let _e636 = f32(_e634);
let _e637 = (*q_3);
g_2 = ((_e637 * mix(vec2<f32>(5.5f, 24f), vec2<f32>(13f, 62f), vec2(_e636))) + vec2<f32>(0f, (0.37f + _e636)));
let _e645 = g_2[1u];
param_378 = (floor(_e645) + (3f * _e636));
let _e649 = hash11_f((&param_378));
let _e652 = g_2[0u];
g_2[0u] = (_e652 + (7.3f * _e649));
let _e654 = g_2;
let _e655 = floor(_e654);
param_379 = (_e655 + vec2((17f * _e636)));
let _e659 = hash22_f((&param_379));
h_3 = _e659;
let _e660 = g_2;
let _e664 = h_3[0u];
let _e666 = h_3[0u];
let _e670 = h_3[1u];
e = (((_e660 - _e655) - vec2<f32>(0.5f, 0.5f)) / vec2<f32>((0.12f + ((0.36f * _e664) * _e666)), (0.07f + (0.1f * _e670))));
let _e676 = e[0u];
let _e677 = e[0u];
let _e679 = (1f - (_e676 * _e677));
let _e680 = btPx;
let _e683 = h_3[1u];
let _e686 = ((_e680 * mix(24f, 62f, _e636)) / (0.07f + (0.1f * _e683)));
let _e687 = h_3[1u];
let _e693 = e[1u];
param_380 = (-0.2f - _e686);
param_381 = (_e686 + 0.2f);
param_382 = (_e679 - abs(_e693));
let _e696 = btS_f((&param_380), (&param_381), (&param_382));
param_383 = 0f;
param_384 = 0.25f;
param_385 = _e679;
let _e700 = btS_f((&param_383), (&param_384), (&param_385));
local_5 = max(_e632, (((step(0.42f, _e687) * _e696) * mix(1f, 0.6f, _e636)) * _e700));
continue;
} else {
break;
}
continuing {
let _e713 = local_5;
phi_6662_ = _e713;
phi_6661_ = (_e634 + 1i);
}
}
let _e704 = (*q_3);
param_386 = ((_e704 * vec2<f32>(1.7f, 4f)) + vec2<f32>(9f, 9f));
let _e707 = noise_f((&param_386));
let _e709 = local_4;
return vec3<f32>((((1f + (0.2f * ((_e612 - 0.5f) + ((0.7f * (_e616 - 0.5f)) * _e620)))) + (0.2f * _e625)) - (0.16f * _e628)), _e709, _e707);
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_387: f32;
var param_388: f32;
var param_389: f32;
var at: vec2<f32>;
var param_390: f32;
var l_12: vec2<f32>;
var q_4: vec2<f32>;
var param_391: f32;
var b_1: vec2<f32>;
var param_392: f32;
var param_393: vec2<f32>;
var param_394: vec2<f32>;
var param_395: vec2<f32>;
var param_396: vec2<f32>;
var param_397: vec2<f32>;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var pl: vec2<f32>;
var param_407: vec2<f32>;
var gr: vec2<f32>;
var n_5: vec2<f32>;
var h_4: vec2<f32>;
var param_408: vec2<f32>;
var ctr: vec2<f32>;
var param_409: f32;
var param_410: f32;
var v_12: vec2<f32>;
var param_411: vec2<f32>;
var sz_1: vec2<f32>;
var param_412: vec2<f32>;
var param_413: vec2<f32>;
var u: vec2<f32>;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var bk: vec3<f32>;
var param_420: vec2<f32>;
var param_421: vec2<f32>;
var param_422: vec2<f32>;
var param_423: f32;
var param_424: f32;
var param_425: vec2<f32>;
var param_426: vec2<f32>;
var param_427: bool;
var param_428: vec2<f32>;
var param_429: vec4<f32>;
var param_430: f32;
var param_431: vec3<f32>;
var param_432: vec2<f32>;
var param_433: vec3<f32>;
var param_434: vec2<f32>;
var param_435: vec3<f32>;
var param_436: f32;
var param_437: f32;
var param_438: f32;
var param_439: vec2<f32>;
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
var f_2: vec2<f32>;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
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
var param_488: vec3<f32>;
var param_489: vec2<f32>;
var param_490: f32;
var param_491: vec2<f32>;
var back: vec2<f32>;
var far: vec2<f32>;
var param_492: f32;
var param_493: f32;
var param_494: f32;
var param_495: f32;
var param_496: vec2<f32>;
var param_497: vec2<f32>;
var w_7: vec2<f32>;
var param_498: f32;
var param_499: vec2<f32>;
var param_500: vec2<f32>;
var param_501: f32;
var param_502: f32;
var param_503: f32;
var param_504: f32;
var param_505: f32;
var param_506: vec2<f32>;
var param_507: vec2<f32>;
var param_508: vec2<f32>;
var param_509: f32;
var param_510: f32;
var param_511: f32;
var param_512: f32;
var param_513: f32;
var param_514: f32;
var param_515: vec2<f32>;
var param_516: f32;
var param_517: f32;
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
var param_529: f32;
var param_530: f32;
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
var param_541: vec2<f32>;
var param_542: vec2<f32>;
var param_543: f32;
var param_544: f32;
var param_545: f32;
var param_546: f32;
var param_547: f32;
var param_548: f32;
var param_549: vec2<f32>;
var param_550: vec3<f32>;
var phi_6699_: f32;
var phi_6698_: f32;
var phi_6774_: f32;
var phi_6733_: f32;
var phi_6725_: f32;
var phi_6713_: f32;
var phi_6700_: f32;
var phi_6708_: f32;
var phi_6702_: vec2<f32>;
var phi_6703_: vec2<f32>;
var phi_6704_: f32;
var phi_6714_: vec2<f32>;
var phi_6776_: f32;
var phi_6745_: f32;
var phi_6726_: f32;
var phi_6716_: f32;
var phi_6881_: f32;
var phi_6820_: f32;
var phi_6770_: f32;
var phi_6752_: f32;
var phi_6743_: f32;
var phi_6723_: f32;
var phi_6718_: f32;
var phi_6715_: f32;
var phi_6721_: f32;
var phi_6739_: vec2<f32>;
var phi_6740_: vec2<f32>;
var phi_6761_: vec2<f32>;
var phi_6757_: f32;
var phi_6758_: vec2<f32>;
var phi_6872_: vec3<f32>;
var phi_6873_: vec3<f32>;
var phi_6891_: vec3<f32>;
var phi_6890_: vec3<f32>;
var phi_6917_: vec3<f32>;
var phi_6848_: vec3<f32>;
var phi_6843_: vec3<f32>;
var phi_6762_: f32;
var phi_6811_: f32;
var phi_6825_: f32;
var phi_6850_: f32;
var phi_6849_: vec3<f32>;
var phi_6857_: f32;
var phi_6853_: vec3<f32>;
var phi_6851_: f32;
let _e750 = given.uVar;
let _e751 = (_e750 < 0.5f);
let _e754 = given.uOwn[2i];
let _e757 = given.uOwn[5i];
let _e759 = clamp(-(_e757), 0f, 1f);
let _e760 = clamp(_e757, 0f, 1f);
let _e763 = given.uOwn[4i];
let _e765 = (1f + (0.36f * _e763));
let _e767 = given.uCue;
let _e770 = ((4f * _e767) * (1f - _e767));
let _e773 = given.uRes[1u];
btPx = (_e765 / _e773);
let _e777 = given.uRes[0u];
param_387 = 0.55f;
param_388 = 1.3f;
param_389 = (_e777 / _e773);
let _e779 = btS_f((&param_387), (&param_388), (&param_389));
let _e786 = vec2<f32>(((-0.05f - (0.185f * _e779)) + (0.03f * _e763)), (-0.1f - (0.07f * _e763)));
at = _e786;
let _e787 = (*p_9);
let _e790 = (*p_9)[1u];
let _e794 = ((_e787 * _e765) / vec2((1f - (0.32f * _e790))));
let _e796 = given.uTime;
param_390 = (0.1f * sin((_e796 * 0.037f)));
let _e800 = rot_f((&param_390));
let _e801 = (_e800 * vec2<f32>(-0.8f, 0.6f));
l_12 = vec2<f32>(0f, 0f);
if _e751 {
param_391 = (0.13f + (0.015f * sin((_e796 * 0.09f))));
let _e806 = rot_f((&param_391));
let _e807 = (*p_9);
let _e810 = ((_e806 * (_e807 - _e786)) * _e765);
q_4 = _e810;
b_1 = _e810;
phi_6699_ = 0.75f;
phi_6698_ = (((0.13f + (0.03f * sin((_e796 * 0.13f)))) + (0.62f * _e760)) + ((0.95f * _e770) * (1f - (0.4f * _e760))));
} else {
param_392 = (0.2f + (0.008f * sin((_e796 * 0.07f))));
let _e826 = rot_f((&param_392));
let _e831 = (_e826 * (_e794 - vec2<f32>((0.32f - (0.34f * _e779)), 0.015f)));
q_4 = _e831;
l_12 = (_e826 * _e801);
b_1 = _e831.yx;
phi_6699_ = 0.6f;
phi_6698_ = min((((0.06f + (0.02f * sin((_e796 * 0.13f)))) + (0.95f * _e760)) + _e770), 1.2f);
}
let _e843 = phi_6699_;
let _e845 = phi_6698_;
let _e847 = b_1[0u];
phi_6774_ = 0f;
if (_e847 > 0f) {
let _e849 = sin(_e845);
let _e852 = b_1[0u];
let _e855 = b_1[0u];
b_1[0u] = (_e855 / (cos(_e845) + ((_e843 * _e849) * _e852)));
let _e858 = b_1[0u];
let _e863 = b_1[1u];
b_1[1u] = (_e863 * (1f - ((select(0.1f, _e843, _e751) * _e858) * _e849)));
phi_6774_ = _e849;
}
let _e866 = phi_6774_;
let _e867 = !(_e751);
if _e867 {
let _e868 = b_1;
b_1 = _e868.yx;
}
let _e871 = b_1[1u];
param_393 = vec2<f32>((_e871 * 110f), 1f);
let _e874 = noise_f((&param_393));
let _e875 = b_1[1u];
param_394 = vec2<f32>((_e875 * 9f), 2f);
let _e878 = noise_f((&param_394));
let _e880 = b_1[1u];
param_395 = vec2<f32>((_e880 * 36f), 7f);
let _e883 = noise_f((&param_395));
let _e887 = (((_e878 * 0.06f) + (_e883 * 0.02f)) + (_e874 * 0.006f));
let _e888 = b_1[1u];
let _e890 = select(15f, 5f, (_e888 > 0f));
let _e891 = b_1[0u];
param_396 = vec2<f32>((_e891 * 3.5f), _e890);
let _e894 = noise_f((&param_396));
let _e896 = b_1[0u];
param_397 = vec2<f32>((_e896 * 28f), (_e890 + 3f));
let _e900 = noise_f((&param_397));
let _e902 = ((_e894 * 0.03f) + (_e900 * 0.007f));
let _e905 = given.uOwn[3i];
let _e906 = clamp(_e905, 0f, 1f);
let _e910 = clamp(-(_e905), 0f, 1f);
let _e912 = ((0.215f + (0.1f * _e906)) - (0.06f * _e910));
let _e914 = (0.83f - (0.14f * _e910));
if _e751 {
let _e915 = b_1[0u];
param_398 = 0.1f;
param_399 = 0.5f;
let _e927 = b_1[0u];
param_400 = _e927;
let _e928 = btS_f((&param_398), (&param_399), (&param_400));
let _e931 = b_1[1u];
let _e933 = b_1[1u];
let _e939 = b_1;
param_401 = -0.3f;
param_402 = 0.5f;
let _e956 = b_1[1u];
param_403 = _e956;
let _e957 = btS_f((&param_401), (&param_402), (&param_403));
let _e964 = given.uOwn[6i];
let _e968 = (((((0.46f + (0.22f * _e906)) - (0.1f * _e910)) - (0.16f * _e957)) - (0.12f * _e759)) + (1.5f * clamp(-(_e964), 0f, 1f)));
param_404 = -0.42f;
param_405 = 0.42f;
let _e969 = b_1[1u];
param_406 = _e969;
let _e970 = btS_f((&param_404), (&param_405), (&param_406));
let _e975 = (0.008f + ((0.07f * _e970) * (1f + (0.7f * _e759))));
let _e977 = b_1[0u];
let _e979 = min(min(min(((((_e915 + 0.42f) + (0.4f * _e906)) - (0.16f * _e910)) - _e887), min((((((0.46f + (0.3f * _e906)) - (0.17f * _e910)) - _e902) - (0.05f * _e928)) - _e931), ((_e933 + 0.35f) - (0.7f * _e902)))), (((((dot((_e939 + vec2<f32>(0.36f, 0.22f)), vec2<f32>(0.5f, 0.866f)) + 0.06f) + (0.5f * _e906)) - (0.012f * _e874)) - (2f * _e902)) - (0.3f * _e887))), ((_e968 + _e975) - _e977));
phi_6733_ = _e975;
phi_6725_ = _e968;
phi_6713_ = _e979;
phi_6700_ = _e979;
} else {
let _e981 = given.uTravel;
let _e994 = given.uOwn[6i];
let _e998 = ((((0.6f + (0.05f * sin((_e981 * 0.045f)))) - (0.5f * _e759)) - ((0.3f * _e910) * (1f - _e759))) + (1.6f * clamp(-(_e994), 0f, 1f)));
let _e1000 = (0.088f + (0.05f * _e759));
let _e1001 = b_1[0u];
let _e1004 = b_1[0u];
let _e1008 = b_1[1u];
let _e1013 = q_4[0u];
let _e1019 = q_4[1u];
phi_6733_ = _e1000;
phi_6725_ = _e998;
phi_6713_ = min((_e1000 - abs((_e1013 - _e998))), (((_e912 + 0.012f) - abs(_e1019)) - (0.5f * _e902)));
phi_6700_ = min(min(((_e1001 + _e914) - _e887), (_e998 - _e1004)), ((_e912 - _e902) - abs(_e1008)));
}
let _e1026 = phi_6733_;
let _e1028 = phi_6725_;
let _e1030 = phi_6713_;
let _e1032 = phi_6700_;
let _e1033 = b_1;
pl = _e1033;
let _e1036 = given.uOwn[6i];
let _e1037 = (_e1036 < 0f);
phi_6708_ = _e1032;
if _e1037 {
let _e1040 = b_1;
param_407 = (_e1040 * 11f);
let _e1044 = noise_f((&param_407));
phi_6708_ = mix(_e1032, (((0.39f + (0.005f * _e874)) - length(_e1040)) + (0.016f * _e1044)), clamp(-(_e1036), 0f, 1f));
}
let _e1051 = phi_6708_;
let _e1052 = (_e1036 > 0f);
phi_6881_ = 0f;
phi_6820_ = -1f;
phi_6770_ = _e866;
phi_6752_ = 0f;
phi_6743_ = 0f;
phi_6723_ = _e1028;
phi_6718_ = _e1030;
phi_6715_ = _e1051;
if _e1052 {
if _e751 {
let _e1053 = (*p_9);
phi_6702_ = (_e1053 * _e765);
} else {
phi_6702_ = _e794;
}
let _e1056 = phi_6702_;
gr = _e1056;
let _e1058 = select(vec2<f32>(0.27f, 0.27f), vec2<f32>(0.29f, 0.25f), vec2(_e751));
let _e1060 = floor((_e1056 / _e1058));
n_5 = _e1060;
param_408 = (_e1060 + vec2<f32>(40f, 40f));
let _e1062 = hash22_f((&param_408));
h_4 = _e1062;
if _e751 {
let _e1065 = n_5[0u];
param_409 = _e1065;
let _e1066 = hash11_f((&param_409));
let _e1070 = gr[1u];
let _e1074 = n_5[0u];
let _e1080 = h_4[1u];
phi_6703_ = vec2<f32>(((0.34f * (_e1066 - 0.5f)) + (0.05f * sin((((_e1070 * 2f) + (_e796 * 0.15f)) + _e1074)))), (0.1f * (_e1080 - 0.5f)));
} else {
phi_6703_ = ((_e1062 - vec2<f32>(0.5f, 0.5f)) * 0.3f);
}
let _e1087 = phi_6703_;
let _e1089 = (((_e1060 + vec2<f32>(0.5f, 0.5f)) + _e1087) * _e1058);
ctr = _e1089;
if _e751 {
let _e1091 = h_4[0u];
let _e1095 = h_4[0u];
phi_6704_ = ((0.5f * (_e1091 - 0.5f)) + (0.06f * sin(((_e796 * 0.21f) + (_e1095 * 9f)))));
} else {
let _e1102 = h_4[0u];
phi_6704_ = (5f * _e1102);
}
let _e1105 = phi_6704_;
param_410 = _e1105;
let _e1106 = rot_f((&param_410));
let _e1108 = (_e1106 * (_e1056 - _e1089));
v_12 = _e1108;
param_411 = (_e1060 + vec2<f32>(7f, 7f));
let _e1110 = hash21_f((&param_411));
let _e1113 = clamp(_e1036, 0f, 1f);
let _e1117 = h_4[1u];
sz_1 = ((vec2<f32>(0.088f, 0.074f) + (_e1062 * 0.016f)) * (((_e1113 * 1.1f) - 0.1f) - (1.2f * step(_e1117, (0.1f + (0.3f * _e910))))));
param_412 = ((_e1108 * 26f) + (_e1062 * 40f));
let _e1127 = noise_f((&param_412));
param_413 = (_e1108 * 90f);
let _e1130 = noise_f((&param_413));
let _e1134 = sz_1[0u];
let _e1136 = v_12[0u];
let _e1140 = sz_1[1u];
let _e1142 = v_12[1u];
let _e1149 = h_4[0u];
let _e1152 = v_12[0u];
let _e1153 = v_12[1u];
let _e1154 = h_4[1u];
let _e1161 = min((min((_e1134 - abs(_e1136)), (_e1140 - abs(_e1142))) - ((_e1127 * 0.014f) + (_e1130 * 0.004f))), (((0.135f * _e1113) + (0.02f * _e1149)) - abs((_e1152 + (_e1153 * select(-1f, 1f, (_e1154 > 0.5f)))))));
let _e1162 = (0.85f * _e1113);
let _e1163 = (_e1051 - _e1162);
let _e1165 = (_e1106 * _e801);
u = (_e1108 + (_e1165 * select(0.022f, 0f, _e751)));
let _e1169 = sz_1[0u];
let _e1171 = u[0u];
let _e1174 = sz_1[1u];
let _e1176 = u[1u];
let _e1182 = gr[0u];
let _e1184 = ctr[0u];
phi_6776_ = _e866;
phi_6745_ = 0f;
phi_6726_ = _e1028;
phi_6716_ = _e1163;
if (_e1161 > _e1163) {
b_1 = _e1108;
l_12 = _e1165;
if _e751 {
phi_6714_ = (_e1089 - _e786);
} else {
phi_6714_ = _e1089;
}
let _e1189 = phi_6714_;
pl = _e1189;
phi_6776_ = 0f;
phi_6745_ = 1f;
phi_6726_ = 9f;
phi_6716_ = _e1161;
}
let _e1191 = phi_6776_;
let _e1193 = phi_6745_;
let _e1195 = phi_6726_;
let _e1197 = phi_6716_;
phi_6881_ = (_e1182 - _e1184);
phi_6820_ = (min((_e1169 - abs(_e1171)), (_e1174 - abs(_e1176))) - 0.01f);
phi_6770_ = _e1191;
phi_6752_ = _e1110;
phi_6743_ = _e1193;
phi_6723_ = _e1195;
phi_6718_ = (_e1030 - _e1162);
phi_6715_ = _e1197;
}
let _e1199 = phi_6881_;
let _e1201 = phi_6820_;
let _e1203 = phi_6770_;
let _e1205 = phi_6752_;
let _e1207 = phi_6743_;
let _e1209 = phi_6723_;
let _e1211 = phi_6718_;
let _e1213 = phi_6715_;
let _e1214 = btPx;
param_414 = -(_e1214);
let _e1216 = btPx;
param_415 = _e1216;
param_416 = _e1213;
let _e1217 = btS_f((&param_414), (&param_415), (&param_416));
let _e1218 = btPx;
param_417 = -(_e1218);
let _e1220 = btPx;
param_418 = _e1220;
param_419 = _e1211;
let _e1221 = btS_f((&param_417), (&param_418), (&param_419));
if _e751 {
let _e1222 = b_1[0u];
phi_6721_ = _e1222;
} else {
let _e1224 = q_4[0u];
phi_6721_ = _e1224;
}
let _e1226 = phi_6721_;
let _e1228 = ((_e1226 - _e1209) / _e1026);
let _e1229 = clamp(_e1228, -1f, 1f);
let _e1232 = sqrt((1f - (_e1229 * _e1229)));
let _e1234 = (_e867 && (_e1221 > 0.5f));
if _e751 {
let _e1235 = b_1;
phi_6740_ = _e1235;
} else {
if _e1234 {
let _e1236 = b_1[1u];
phi_6739_ = vec2<f32>(_e1236, ((_e1209 + 0.3f) + (asin(_e1229) * _e1026)));
} else {
let _e1242 = b_1;
phi_6739_ = _e1242.yx;
}
let _e1245 = phi_6739_;
phi_6740_ = _e1245;
}
let _e1247 = phi_6740_;
param_420 = _e1247;
let _e1248 = btBark_f((&param_420));
bk = _e1248;
if (_e1052 && (_e1207 > 0.5f)) {
let _e1251 = b_1;
param_421 = _e1251;
let _e1252 = l_12;
param_422 = _e1252;
param_423 = _e1205;
btScrap_f((&param_421), (&param_422), (&param_423));
let _e1253 = b_1;
param_424 = (_e1205 * 91f);
let _e1256 = hash11_f((&param_424));
bk[2u] = _e1256;
phi_6761_ = (_e1253 - vec2<f32>(0.03f, 0.03f));
} else {
let _e1258 = b_1;
param_425 = _e1258;
let _e1259 = l_12;
param_426 = _e1259;
param_427 = _e751;
let _e1260 = btMarks_f((&param_425), (&param_426), (&param_427));
phi_6761_ = _e1260;
}
let _e1262 = phi_6761_;
let _e1263 = pl;
let _e1264 = length(_e1263);
if (_e1264 > 0.0001f) {
let _e1267 = pl[1u];
let _e1270 = pl[0u];
phi_6757_ = (atan2(abs(_e1267), abs(_e1270)) * 0.63661975f);
} else {
phi_6757_ = 0f;
}
let _e1275 = phi_6757_;
if _e751 {
phi_6758_ = vec2<f32>((0.02f + (0.96f * _e1275)), clamp((_e1264 * 2f), 0f, 1f));
} else {
let _e1282 = pl[0u];
let _e1287 = pl[1u];
phi_6758_ = vec2<f32>(clamp(((_e1282 + 0.8f) * 0.6896551f), 0f, 1f), clamp((0.5f - (_e1287 / (2f * mix(_e912, 0.45f, max(clamp(_e1036, 0f, 1f), clamp(-(_e1036), 0f, 1f)))))), 0f, 1f));
}
let _e1299 = phi_6758_;
param_428 = _e1299;
let _e1300 = piece_f((&param_428));
param_429 = _e1300;
param_430 = select(0.65f, 0.3f, _e751);
let _e1302 = btDepth_f((&param_429), (&param_430), (&param_431));
let _e1303 = param_431;
let _e1304 = clamp(_e1302, 0f, 1f);
let _e1306 = mix(vec3<f32>(1f, 1f, 1f), _e1303, vec3(_e1304));
let _e1308 = given.uHits;
let _e1317 = given.uKind[4i];
let _e1319 = (mix(vec3<f32>(0.8f, 0.72f, 0.6f), _e1317, vec3<f32>(0.5f, 0.5f, 0.5f)) * (_e1308 * exp((-(dot(_e1262, _e1262)) * select(220f, 400f, _e751)))));
if _e751 {
let _e1322 = given.uOwn[0i];
let _e1323 = clamp(_e1322, 0f, 1f);
let _e1332 = given.uOwn[7i];
let _e1334 = clamp(-(_e1332), 0f, 1f);
let _e1335 = vec3(_e1334);
let _e1336 = mix(mix(mix(vec3<f32>(1.45f, 1.65f, 1.9f), vec3<f32>(1.8f, 1.25f, 1.1f), vec3(_e1323)), vec3<f32>(0.4f, 0.5f, 0.75f), vec3(clamp(-(_e1322), 0f, 1f))), vec3<f32>(1.9f, 0.95f, 0.42f), _e1335);
let _e1337 = (*p_9);
let _e1344 = ((_e1337 - _e786) - vec2<f32>(0.02f, (-0.05f + (0.006f * sin((_e796 * 0.7f))))));
let _e1345 = (*p_9);
param_432 = _e1345;
param_433 = _e1336;
let _e1346 = btPane_f((&param_432), (&param_433));
let _e1347 = (_e1332 > 0f);
phi_6872_ = _e1346;
if _e1347 {
let _e1348 = (*p_9);
param_434 = _e1348;
param_435 = _e1336;
let _e1349 = btLake_f((&param_434), (&param_435));
param_436 = 0f;
param_437 = 0.4f;
param_438 = clamp(_e1332, 0f, 1f);
let _e1351 = btS_f((&param_436), (&param_437), (&param_438));
phi_6872_ = mix(_e1346, _e1349, vec3(_e1351));
}
let _e1355 = phi_6872_;
let _e1356 = (_e1332 < 0f);
phi_6873_ = _e1355;
if _e1356 {
let _e1363 = (*p_9);
param_439 = (_e1363 * vec2<f32>(3f, 60f));
let _e1365 = noise_f((&param_439));
phi_6873_ = mix(_e1355, ((_e1336 * (0.008f + (0.1f * exp((-5f * dot(_e1344, _e1344)))))) * (0.8f + (0.4f * _e1365))), _e1335);
}
let _e1371 = phi_6873_;
if _e1052 {
let _e1374 = btPx;
let _e1376 = btPx;
param_440 = (1.2f * _e1374);
param_441 = (0.3f * _e1376);
param_442 = abs(_e1199);
let _e1379 = btS_f((&param_440), (&param_441), (&param_442));
phi_6890_ = (_e1371 * (1f - ((0.45f * clamp(_e1036, 0f, 1f)) * _e1379)));
} else {
phi_6891_ = _e1371;
if _e1347 {
let _e1385 = btPx;
let _e1387 = btPx;
let _e1390 = (*p_9)[0u];
let _e1392 = at[0u];
param_443 = (1.6f * _e1385);
param_444 = (0.5f * _e1387);
param_445 = abs(((_e1390 - _e1392) + 0.02f));
let _e1396 = btS_f((&param_443), (&param_444), (&param_445));
let _e1399 = at[1u];
let _e1400 = (*p_9)[1u];
phi_6891_ = (_e1371 * (1f - (((0.7f * clamp(_e1332, 0f, 1f)) * _e1396) * step(_e1399, _e1400))));
}
let _e1406 = phi_6891_;
phi_6890_ = _e1406;
}
let _e1408 = phi_6890_;
param_446 = -0.035f;
param_447 = 0f;
param_448 = _e1213;
let _e1409 = btS_f((&param_446), (&param_447), (&param_448));
let _e1413 = btPx;
param_449 = (1.05f + (_e1413 * 105.26316f));
param_450 = 0.1f;
let _e1417 = btD;
param_451 = _e1417;
let _e1418 = btS_f((&param_449), (&param_450), (&param_451));
param_452 = -1f;
param_453 = -1.25f;
param_454 = _e1228;
let _e1419 = btS_f((&param_452), (&param_453), (&param_454));
let _e1421 = bk[0u];
let _e1423 = given.uTexture;
let _e1430 = bk[1u];
let _e1433 = (_e874 * 0.016f);
param_455 = (0.012f + _e1433);
param_456 = _e1433;
param_457 = _e1213;
let _e1435 = btS_f((&param_455), (&param_456), (&param_457));
let _e1438 = b_1;
f_2 = abs(_e1438);
let _e1441 = f_2[0u];
let _e1443 = f_2[1u];
let _e1444 = min(_e1441, _e1443);
let _e1445 = f_2[0u];
let _e1446 = f_2[1u];
let _e1448 = abs((_e1445 - _e1446));
param_458 = 0.3f;
param_459 = 0.1f;
param_460 = _e1264;
let _e1460 = btS_f((&param_458), (&param_459), (&param_460));
let _e1464 = b_1[0u];
param_461 = 0f;
param_462 = 0.004f;
let _e1467 = f_2[0u];
param_463 = _e1467;
let _e1468 = btS_f((&param_461), (&param_462), (&param_463));
let _e1470 = b_1[1u];
param_464 = 0f;
param_465 = 0.004f;
let _e1473 = f_2[1u];
param_466 = _e1473;
let _e1474 = btS_f((&param_464), (&param_465), (&param_466));
param_467 = 2.1f;
param_468 = 1.1f;
let _e1479 = btD;
param_469 = _e1479;
let _e1480 = btS_f((&param_467), (&param_468), (&param_469));
param_470 = 0.7f;
param_471 = 1.1f;
let _e1482 = btD;
param_472 = _e1482;
let _e1483 = btS_f((&param_470), (&param_471), (&param_472));
let _e1492 = btPx;
param_473 = (-1f - (_e1492 / _e1026));
param_474 = -1f;
param_475 = _e1228;
let _e1495 = btS_f((&param_473), (&param_474), (&param_475));
param_476 = -0.25f;
param_477 = -0.3f;
param_478 = ((_e1228 + (_e874 * 0.096f)) - 0.2f);
let _e1499 = btS_f((&param_476), (&param_477), (&param_478));
param_479 = -2.6f;
param_480 = -1f;
param_481 = _e1228;
let _e1506 = btS_f((&param_479), (&param_480), (&param_481));
let _e1513 = bk[2u];
let _e1517 = given.uPad;
let _e1529 = given.uTone;
param_482 = 0f;
param_483 = -0.4f;
let _e1533 = (*p_9)[1u];
param_484 = _e1533;
let _e1534 = btS_f((&param_482), (&param_483), (&param_484));
let _e1539 = given.uDrone;
let _e1540 = (0.3f * _e1539);
let _e1543 = given.uLevel;
let _e1548 = (*p_9);
let _e1549 = (_e1548 - vec2<f32>(0.36f, -0.02f));
let _e1551 = dot(_e1549, _e1549);
let _e1559 = given.uOwn[1i];
let _e1563 = (*p_9);
let _e1574 = (((((_e1336 * mix(vec3<f32>(0.92f, 0.96f, 1f), vec3<f32>(1.03f, 1f, 0.97f), vec3(_e1534))) * ((1f + _e1540) + (0.12f * _e1543))) * 1.12f) + ((vec3<f32>(1.2f, 0.35f, 0f) * _e1323) * exp((_e1551 * -9f)))) * ((mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.92f, 1f, 0.72f), vec3(clamp(_e1559, 0f, 1f))) * max((1.06f - (0.5f * dot((_e1563 - _e786), vec2<f32>(0.6f, -0.6f)))), 0.5f)) * (1f - ((0.3f * _e1203) * _e1203))));
phi_6917_ = _e1574;
if _e1356 {
phi_6917_ = (_e1574 * mix(1f, (0.12f + ((1.75f * exp((-6.5f * dot(_e1344, _e1344)))) * (0.8f + _e1540))), _e1334));
}
let _e1585 = phi_6917_;
let _e1600 = btD;
param_485 = 0.3f;
param_486 = 0.1f;
param_487 = _e1264;
let _e1614 = btS_f((&param_485), (&param_486), (&param_487));
let _e1629 = bk[1u];
let _e1636 = (*p_9);
let _e1637 = (*p_9);
param_488 = (mix((_e1408 * (1f - (0.2f * _e1409))), ((((_e1585 * exp((-((mix(mix(mix(vec3<f32>(0.62f, 1.12f, 1.95f), vec3<f32>(0.56f, 1.28f, 1.75f), vec3(_e1513)), vec3<f32>(0.42f, 1.2f, 2.5f), vec3((0.4f * _e1517))), select(vec3<f32>(0.42f, 0.56f, 0.78f), vec3<f32>(1.1f, 2.4f, 3.2f), vec3((_e754 > 0f))), vec3((abs(_e754) * 0.85f))) * (0.85f + (0.3f * _e1529)))) * (mix((((((_e1421 + (((0.55f + (0.5f * _e1423)) * (1f + (0.6f * _e754))) * _e1430)) - (0.45f * _e1435)) - ((0.2f * exp(((-(_e1444) * _e1444) * 111111.11f))) + ((0.1f * exp((((_e1448 * -0.7071f) * (_e1448 * 0.7071f)) * 166666.66f))) * _e1460))) + (((0.05f * sign(_e1464)) * _e1468) + ((0.04f * sign(_e1470)) * _e1474))) + ((((0.16f * _e1302) * _e1480) * _e1483) * _e1419)), 0.1f, (clamp(((_e1418 * _e1302) * 1.15f), 0f, 1f) * _e1419)) + ((_e1495 * (0.35f + ((mix(1f, 0.35f, _e1499) * 0.8f) / (0.35f + _e1232)))) + ((0.25f * _e1506) * (1f - _e1495))))))) * mix(vec3<f32>(1f, 1f, 1f), (_e1306 * 1.35f), vec3((((0.5f * _e1418) * _e1304) * _e1419)))) + ((_e1585 * _e1419) * ((((_e1306 * _e1302) * ((0.1f * _e1418) + (0.09f * exp((_e1600 * -0.85f))))) + (_e1319 * 0.6f)) + ((vec3<f32>(0.34f, 0.25f, 0.14f) * _e767) * (exp((_e1444 * -26f)) + (exp((_e1448 * -24.041399f)) * _e1614)))))) + ((((_e1336 * _e1495) * vec3<f32>(0.17f, 0.15f, 0.145f)) * pow(clamp(((0.75f * _e1232) - (0.65f * _e1229)), 0f, 1f), 1.5f)) * (1f - (0.7f * _e1629)))), vec3(_e1217)) * (1f - (0.22f * dot(_e1636, _e1637))));
let _e1642 = screenOf_f((&param_488));
return _e1642;
}
let _e1645 = given.uOwn[0i];
let _e1647 = vec3(clamp(_e1645, 0f, 1f));
let _e1650 = clamp(-(_e1645), 0f, 1f);
let _e1651 = vec3(_e1650);
let _e1654 = given.uDrone;
let _e1658 = given.uLevel;
let _e1664 = given.uOwn[1i];
let _e1666 = clamp(-(_e1664), 0f, 1f);
let _e1669 = ((mix(mix(vec3<f32>(2.35f, 1.95f, 1.5f), vec3<f32>(2.6f, 1.15f, 0.6f), _e1647), vec3<f32>(0.55f, 0.7f, 1f), _e1651) * ((0.82f + (0.25f * _e1654)) + (0.1f * _e1658))) * (1f - (0.45f * _e1666)));
let _e1676 = (mix(mix(vec3<f32>(0.2f, 0.34f, 0.72f), vec3<f32>(0.26f, 0.24f, 0.62f), _e1647), vec3<f32>(0.04f, 0.075f, 0.2f), _e1651) + ((vec3<f32>(0.3f, 0.33f, 0.36f) * _e1666) * (1f - (0.85f * _e1650))));
let _e1679 = given.uOwn[7i];
let _e1680 = (_e1679 < 0f);
phi_6848_ = _e1669;
phi_6843_ = _e1676;
if _e1680 {
let _e1681 = (_e794 - vec2<f32>(-0.35f, 0.22f));
let _e1689 = given.uPad;
let _e1695 = vec3(clamp(-(_e1679), 0f, 1f));
phi_6848_ = mix(_e1669, ((vec3<f32>(2.6f, 1.35f, 0.55f) * (0.06f + (1.1f * exp((-3.2f * dot(_e1681, _e1681)))))) * (0.85f + (0.3f * _e1689))), _e1695);
phi_6843_ = mix(_e1676, vec3<f32>(0.05f, 0.032f, 0.03f), _e1695);
}
let _e1699 = phi_6848_;
let _e1701 = phi_6843_;
let _e1703 = clamp(-(_e1679), 0f, 1f);
if _e1234 {
phi_6762_ = 0.06f;
} else {
phi_6762_ = (0.012f * _e1217);
}
let _e1708 = phi_6762_;
let _e1712 = given.uSpace;
param_489 = (_e794 - (_e801 * _e1708));
param_490 = (0.003f + (0.01f * _e1712));
let _e1715 = btTwig_f((&param_489), (&param_490));
let _e1717 = (1f - ((0.85f * (1f - _e1703)) * _e1715));
param_491 = _e794;
let _e1718 = btDrift_f((&param_491));
let _e1725 = clamp((0.24f - ((1.9f * dot(_e1718, _e801)) * (1f - (0.5f * _e1666)))), 0f, 1f);
let _e1726 = q_4;
let _e1727 = l_12;
let _e1731 = (_e1726 + (_e1727 * (0.03f + (0.16f * _e1203))));
back = _e1731;
far = (_e1726 + (_e1727 * 0.1f));
let _e1735 = back[0u];
let _e1739 = back[0u];
let _e1746 = back[1u];
let _e1751 = far[0u];
let _e1756 = far[1u];
let _e1760 = max(min(min((((_e1735 + _e914) - 0.03f) - _e887), ((_e1209 - _e1739) + _e1026)), (((_e912 - 0.012f) - _e902) - abs(_e1746))), min((_e1026 - abs((_e1751 - _e1209))), (_e912 - abs(_e1756))));
phi_6811_ = _e1760;
if _e1037 {
phi_6811_ = mix(_e1760, (0.38f - length(_e1731)), clamp(-(_e1036), 0f, 1f));
}
let _e1767 = phi_6811_;
phi_6825_ = _e1767;
if _e1052 {
phi_6825_ = max((_e1767 - (0.85f * clamp(_e1036, 0f, 1f))), _e1201);
}
let _e1773 = phi_6825_;
param_492 = -0.012f;
param_493 = 0.018f;
param_494 = _e1773;
let _e1774 = btS_f((&param_492), (&param_493), (&param_494));
param_495 = 0.7f;
let _e1775 = rot_f((&param_495));
param_496 = ((_e1775 * _e794) * 31f);
let _e1778 = noise_f((&param_496));
param_497 = (_e794 * 83f);
let _e1782 = noise_f((&param_497));
let _e1786 = clamp(_e1664, 0f, 1f);
let _e1787 = vec3(_e1786);
let _e1788 = mix(vec3<f32>(0.86f, 0.9f, 0.96f), (vec3<f32>(0.16f, 0.2f, 0.06f) * ((0.35f + (0.8f * _e1778)) + (0.5f * _e1782))), _e1787);
phi_6850_ = _e1725;
phi_6849_ = _e1788;
if _e1680 {
param_498 = -0.12f;
let _e1789 = rot_f((&param_498));
let _e1790 = (_e1789 * _e794);
w_7 = _e1790;
let _e1792 = w_7[1u];
let _e1794 = floor((_e1792 * 5.263158f));
let _e1795 = w_7[1u];
let _e1801 = w_7[0u];
param_499 = (_e1790 * vec2<f32>(3f, 20f));
let _e1806 = noise_f((&param_499));
let _e1808 = w_7[1u];
param_500 = vec2<f32>((((_e1801 * 2.2f) + (_e1794 * 5f)) + _e1806), (_e1808 * 70f));
let _e1811 = noise_f((&param_500));
param_501 = (_e1794 + 3f);
let _e1815 = hash11_f((&param_501));
param_502 = 0.48f;
param_503 = 0.495f;
param_504 = abs((fract((_e1795 * 5.263158f)) - 0.5f));
let _e1819 = btS_f((&param_502), (&param_503), (&param_504));
phi_6850_ = mix(_e1725, 0.5f, _e1703);
phi_6849_ = mix(_e1788, ((mix(vec3<f32>(0.2f, 0.1f, 0.055f), vec3<f32>(0.42f, 0.24f, 0.13f), vec3(_e1811)) * (0.75f + (0.5f * _e1815))) * (1f - (0.75f * _e1819))), vec3(_e1703));
}
let _e1827 = phi_6850_;
let _e1829 = phi_6849_;
phi_6857_ = _e1827;
phi_6853_ = _e1829;
phi_6851_ = 0f;
if (_e1679 > 0f) {
param_505 = 0.2f;
let _e1831 = rot_f((&param_505));
let _e1832 = (_e1831 * _e794);
param_506 = ((_e1832 * 4f) + vec2((0.04f * _e796)));
let _e1837 = noise_f((&param_506));
let _e1840 = (_e1832 + vec2((0.06f * _e1837)));
param_507 = ((_e1840 * vec2<f32>(3.5f, 13f)) + (vec2<f32>(0.05f, 0.11f) * _e796));
let _e1844 = noise_f((&param_507));
param_508 = ((_e1840 * vec2<f32>(13f, 38f)) - (vec2<f32>(0.09f, 0.05f) * _e796));
let _e1848 = noise_f((&param_508));
let _e1866 = ((_e1844 + (0.45f * _e1848)) + (((0.16f * sin(((max(-(_e1213), 0f) * 75f) - (_e796 * 0.8f)))) * exp((_e1213 * (9f + (60f * clamp(_e1036, 0f, 1f)))))) * (0.5f + _e1308)));
param_509 = 0.35f;
param_510 = 1.15f;
param_511 = _e1866;
let _e1870 = btS_f((&param_509), (&param_510), (&param_511));
param_512 = 1.1f;
param_513 = 1.4f;
param_514 = _e1866;
let _e1876 = btS_f((&param_512), (&param_513), (&param_514));
let _e1879 = clamp(_e1679, 0f, 1f);
phi_6857_ = mix(_e1827, 0f, _e1879);
phi_6853_ = mix(_e1829, (((vec3<f32>(0.07f, 0.12f, 0.12f) * (_e1701 + (_e1699 * 0.1f))) + ((_e1701 * _e1870) * mix(vec3<f32>(0.75f, 0.95f, 1f), vec3<f32>(0.5f, 0.8f, 0.4f), _e1787))) + ((_e1699 * 0.55f) * _e1876)), vec3(_e1879));
phi_6851_ = _e1879;
}
let _e1884 = phi_6857_;
let _e1886 = phi_6853_;
let _e1888 = phi_6851_;
let _e1889 = (_e794 * 150f);
let _e1890 = floor(_e1889);
param_515 = (_e1890 - (floor((_e1890 / vec2<f32>(256f, 256f))) * vec2<f32>(256f, 256f)));
let _e1895 = hash21_f((&param_515));
param_516 = 0.965f;
param_517 = 1f;
param_518 = _e1895;
let _e1896 = btS_f((&param_516), (&param_517), (&param_518));
param_519 = 0.45f;
param_520 = 0.1f;
param_521 = length(((_e1889 - _e1890) - vec2<f32>(0.5f, 0.5f)));
let _e1900 = btS_f((&param_519), (&param_520), (&param_521));
param_522 = 0.006f;
param_523 = 0.003f;
let _e1909 = btPx;
param_524 = _e1909;
let _e1910 = btS_f((&param_522), (&param_523), (&param_524));
let _e1928 = (1f - (0.9f * _e1774));
let _e1937 = given.uHigh;
let _e1943 = ((((_e1886 * _e1888) * (1f - (0.5f * _e1774))) + ((_e1886 * (1f - _e1888)) * ((_e1701 * (1f + (0.5f * _e1884))) + (((_e1699 * _e1884) * _e1717) * _e1928)))) + (((((_e1699 * _e1717) * _e1928) * ((((_e1896 * _e1900) * (0.5f + (0.5f * sin(((_e796 * 0.4f) + (_e1895 * 900f)))))) * _e1910) * (1f - max(_e1703, clamp(_e1679, 0f, 1f))))) * (0.4f + (0.8f * _e1937))) * (1f - _e1786)));
let _e1944 = btD;
let _e1946 = btD;
let _e1949 = exp(((-(_e1944) * _e1946) * 1.1f));
let _e1950 = btD;
let _e1951 = (_e1950 - 1.5f);
let _e1953 = b_1[1u];
let _e1957 = (_e1953 / mix(_e912, 0.46f, clamp(-(_e1036), 0f, 1f)));
let _e1958 = b_1[1u];
let _e1959 = (_e1958 - 0.003f);
let _e1961 = b_1[1u];
let _e1962 = (_e1961 + 0.003f);
let _e1964 = btG;
let _e1974 = l_12[1u];
let _e1989 = l_12[1u];
param_525 = -0.002f;
param_526 = 0.002f;
let _e1991 = b_1[1u];
param_527 = _e1991;
let _e1992 = btS_f((&param_525), (&param_526), (&param_527));
let _e1996 = bk[2u];
param_528 = 0.9f;
param_529 = 1.25f;
let _e2000 = bk[0u];
param_530 = _e2000;
let _e2001 = btS_f((&param_528), (&param_529), (&param_530));
let _e2004 = mix(mix(vec3<f32>(0.85f, 0.66f, 0.44f), vec3<f32>(0.9f, 0.62f, 0.5f), vec3(_e1996)), vec3<f32>(0.9f, 0.82f, 0.74f), vec3((0.45f * _e2001)));
let _e2007 = given.uPad;
let _e2012 = vec3((_e754 > 0f));
let _e2014 = abs(_e754);
let _e2019 = given.uTexture;
let _e2023 = bk[1u];
let _e2026 = (0.5f * _e1949);
let _e2031 = given.uTone;
let _e2042 = bk[0u];
let _e2051 = b_1[1u];
let _e2052 = abs(_e2051);
param_531 = 0.006f;
param_532 = 0f;
param_533 = _e1213;
let _e2059 = btS_f((&param_531), (&param_532), (&param_533));
let _e2067 = b_1[0u];
param_534 = 0.07f;
param_535 = 0f;
param_536 = ((_e1209 - _e1026) - _e2067);
let _e2069 = btS_f((&param_534), (&param_535), (&param_536));
let _e2075 = bk[2u];
let _e2083 = bk[1u];
param_537 = 0.1f;
param_538 = 0.5f;
param_539 = _e1232;
let _e2085 = btS_f((&param_537), (&param_538), (&param_539));
let _e2095 = l_12[0u];
param_540 = 0.35f;
let _e2105 = rot_f((&param_540));
param_541 = (((_e2105 * _e794) * vec2<f32>(2.6f, 8f)) + vec2<f32>(2f, 2f));
let _e2109 = noise_f((&param_541));
param_542 = (_e794 * 23f);
let _e2112 = noise_f((&param_542));
let _e2117 = ((((_e2109 * 0.88f) + (0.12f * _e2112)) - 1.4f) + (0.86f * _e1666));
param_543 = 0.16f;
param_544 = 0.04f;
param_545 = _e2117;
let _e2119 = btS_f((&param_543), (&param_544), (&param_545));
param_546 = 0f;
param_547 = 0.1f;
param_548 = _e2117;
let _e2122 = btS_f((&param_546), (&param_547), (&param_548));
let _e2125 = (*p_9);
param_549 = _e2125;
let _e2126 = btFlake_f((&param_549));
let _e2133 = (*p_9);
let _e2134 = (*p_9);
param_550 = ((mix(mix(mix(_e1943, (((mix(mix(_e2004, (_e2004 * vec3<f32>(1.05f, 0.82f, 0.58f)), vec3((0.5f * _e2007))), select(vec3<f32>(0.95f, 0.94f, 0.93f), vec3<f32>(0.4f, 0.17f, 0.1f), _e2012), vec3((_e2014 * 0.85f))) * ((mix(vec3<f32>(1f, 1f, 1f), _e1306, vec3(_e2026)) * (1f - ((0.5f + (0.35f * _e2019)) * _e2023))) * (0.94f + (0.12f * _e2031)))) * ((_e1701 * (1.15f - (_e2026 * _e1304))) + (_e1699 * (((vec3((clamp((((0.46f + (0.5f * ((_e1302 * _e1964) * ((0.5f * exp(((_e1951 * -2.857143f) * (_e1951 * 2.857143f)))) - (2.6f * _e1949))))) + ((_e1974 * ((((0.32f * _e1957) * _e1957) * _e1957) + (0.25f * (exp(((_e1959 * -333.33334f) * (_e1959 * 333.33334f))) - exp(((_e1962 * -333.33334f) * (_e1962 * 333.33334f))))))) - (((0.5f * _e1203) * _e1989) * _e1992))) + (0.18f * (_e2042 - 1f))), 0f, 1f) * _e1717)) + _e1319) + vec3(((_e767 * 0.3f) * exp((_e2052 * -26f))))) + vec3((0.12f * _e2059)))))) * (1f - (0.4f * _e2069))), vec3(_e1217)), ((mix(mix(vec3<f32>(0.9f, 0.87f, 0.85f), vec3<f32>(0.86f, 0.72f, 0.66f), vec3((0.6f * _e2075))), select(vec3<f32>(0.96f, 0.96f, 0.96f), vec3<f32>(0.42f, 0.2f, 0.14f), _e2012), vec3((_e2014 * 0.8f))) * (1f - ((0.75f * _e2083) * _e2085))) * ((_e1701 * (0.5f + (0.6f * _e1232))) + ((_e1699 * clamp(((0.36f * _e1232) + ((0.9f * _e1229) * _e2095)), 0f, 1f)) * _e1717))), vec3(_e1221)), (_e1943 + ((_e1699 * 0.15f) * _e2119)), vec3(_e2122)) + (((_e1701 + (_e1699 * 0.3f)) * (_e1666 * _e2126)) * 0.6f)) * (1f - (0.25f * dot(_e2133, _e2134))));
let _e2139 = screenOf_f((&param_550));
return _e2139;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_551: f32;
var phi_6920_: f32;
let _e571 = given.uStand[0u];
param_551 = _e571;
let _e572 = rot_f((&param_551));
let _e573 = (*p_10);
(*p_10) = (_e572 * _e573);
let _e577 = given.uBend[0u];
if (_e577 > 1.5f) {
let _e579 = (6.2831855f / _e577);
let _e580 = (*p_10);
let _e581 = length(_e580);
if (_e581 > 0.00001f) {
let _e584 = (*p_10)[1u];
let _e586 = (*p_10)[0u];
phi_6920_ = atan2(_e584, _e586);
} else {
phi_6920_ = 0f;
}
let _e589 = phi_6920_;
let _e596 = abs(((_e589 - (floor((_e589 / _e579)) * _e579)) - (3.1415927f / _e577)));
(*p_10) = (vec2<f32>(cos(_e596), sin(_e596)) * _e581);
}
let _e603 = given.uBend[1u];
let _e605 = (*p_10);
let _e606 = (*p_10);
let _e611 = (*p_10);
(*p_10) = (_e611 * max(0.2f, (1f + ((0.55f * _e603) * dot(_e605, _e606)))));
let _e615 = given.uBend[2u];
let _e618 = (*p_10)[1u];
let _e621 = given.uTime;
let _e625 = (*p_10)[1u];
let _e633 = (*p_10)[0u];
let _e638 = (*p_10)[0u];
let _e647 = (*p_10);
(*p_10) = (_e647 + (vec2<f32>((sin(((_e618 * 9f) + (_e621 * 0.53f))) + (0.6f * sin(((_e625 * 21f) - (_e621 * 0.71f))))), (sin(((_e633 * 8f) - (_e621 * 0.47f))) + (0.6f * sin(((_e638 * 19f) + (_e621 * 0.67f)))))) * (0.02f * _e615)));
let _e649 = (*p_10);
let _e652 = given.uStand[3u];
let _e656 = given.uStand;
return ((_e649 / vec2(_e652)) + _e656.yz);
}
fn main_1() {
var param_552: vec2<f32>;
var param_553: vec2<f32>;
var param_554: vec3<f32>;
var param_555: vec2<f32>;
var param_556: vec3<f32>;
var param_557: f32;
var param_558: vec3<f32>;
var param_559: vec2<f32>;
var phi_6649_: vec2<f32>;
var phi_6650_: vec3<f32>;
let _e576 = gl_FragCoord_1[0u];
let _e579 = given.uRes[1u];
let _e581 = gl_FragCoord_1[1u];
let _e583 = gl_FragCoord_1;
let _e588 = vec4<f32>(_e576, (_e579 - _e581), _e583.z, _e583.w).xy;
let _e590 = given.uRes;
let _e594 = ((_e588 - (_e590 * 0.5f)) / vec2(_e579));
let _e596 = given.uSize;
let _e599 = (_e594 / vec2((0.5f + _e596)));
let _e601 = given.uWorld;
let _e602 = (_e601 > 0.5f);
phi_6649_ = _e599;
if _e602 {
param_552 = _e599;
let _e603 = worldStand_f((&param_552));
phi_6649_ = _e603;
}
let _e605 = phi_6649_;
param_553 = _e605;
let _e606 = render_f((&param_553));
let _e607 = max(_e606, vec3<f32>(0f, 0f, 0f));
phi_6650_ = _e607;
if _e602 {
param_554 = _e607;
param_555 = _e594;
let _e608 = worldColour_f((&param_554), (&param_555));
phi_6650_ = _e608;
}
let _e610 = phi_6650_;
param_556 = _e610;
let _e612 = given.uHue;
param_557 = _e612;
let _e613 = hueShift_f((&param_556), (&param_557));
param_558 = _e613;
let _e614 = grade_f((&param_558));
let _e616 = given.uTime;
param_559 = (_e588 + vec2((fract(_e616) * 91.7f)));
let _e621 = hash21_f((&param_559));
let _e626 = clamp((_e614 + vec3(((_e621 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e626.x, _e626.y, _e626.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
