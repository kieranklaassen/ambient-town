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
var<private> dwLv: array<f32, 5>;
var<private> dwGl: f32;
var<private> dwHi: vec3<f32>;
var<private> dwMid: vec3<f32>;
var<private> dwLo: vec3<f32>;
var<private> dwSkyA: vec3<f32>;
var<private> dwSkyB: vec3<f32>;
var<private> dwSun: vec3<f32>;
var<private> dwHor: f32;
var<private> dwPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e561 = (*p);
(*p) = fract((_e561 * vec2<f32>(105.354f, 406.228f)));
let _e564 = (*p);
let _e565 = (*p);
let _e568 = (*p);
(*p) = (_e568 + vec2(dot(_e564, (_e565 + vec2<f32>(47.04f, 47.04f)))));
let _e572 = (*p)[0u];
let _e574 = (*p)[1u];
return fract((_e572 * _e574));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e561 = (*c);
let _e569 = (*c)[2u];
let _e573 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e561.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e573)) * _e569);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e563 = (*c_1);
let _e568 = (*c_1);
let _e574 = (*c_1)[2u];
let _e576 = (*c_1)[1u];
let _e579 = mix(vec4<f32>(_e563.z, _e563.y, -1f, 0.6666667f), vec4<f32>(_e568.y, _e568.z, 0f, -0.33333334f), vec4(step(_e574, _e576)));
q = _e579;
let _e582 = (*c_1)[0u];
let _e587 = (*c_1)[0u];
let _e592 = q[0u];
let _e593 = (*c_1)[0u];
r = mix(vec4<f32>(_e579.x, _e579.y, _e579.w, _e582), vec4<f32>(_e587, _e579.y, _e579.z, _e579.x), vec4(step(_e592, _e593)));
let _e598 = r[0u];
let _e600 = r[3u];
let _e602 = r[1u];
let _e604 = (_e598 - min(_e600, _e602));
let _e606 = r[2u];
let _e607 = r[3u];
let _e608 = r[1u];
let _e615 = r[0u];
let _e618 = r[0u];
return vec3<f32>(abs((_e606 + ((_e607 - _e608) / ((6f * _e604) + 0.000001f)))), (_e604 / (_e615 + 0.000001f)), _e618);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6712_: bool;
let _e565 = given.uCalm;
let _e566 = (_e565 <= 0f);
phi_6712_ = _e566;
if _e566 {
let _e568 = given.uPull;
phi_6712_ = (_e568 <= 0f);
}
let _e571 = phi_6712_;
if _e571 {
let _e572 = (*c_2);
return _e572;
}
let _e573 = (*c_2);
param = _e573;
let _e574 = gradeToHsv_f((&param));
h = _e574;
let _e576 = given.uArcMid;
let _e578 = given.uArcWide;
let _e580 = h[0u];
let _e588 = h[1u];
let _e591 = h[2u];
param_1 = vec3<f32>(fract((_e576 + (_e578 * sin((6.2831855f * (_e580 - 0.32f)))))), (_e588 * 0.9f), _e591);
let _e593 = gradeToRgb_f((&param_1));
let _e594 = (*c_2);
let _e596 = given.uPull;
(*c_2) = mix(_e594, _e593, vec3(_e596));
let _e599 = (*c_2);
let _e601 = (*c_2);
(*c_2) = mix(_e601, vec3(dot(_e599, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e565));
let _e605 = min(_e565, 0.5f);
let _e606 = (*c_2);
return ((_e606 * (1f - (0.2f * _e605))) + vec3((0.024f * _e605)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e562 = (*turn);
let _e563 = (_e562 * 6.2831855f);
let _e564 = cos(_e563);
let _e565 = (*c_3);
let _e567 = (*c_3);
let _e572 = (*c_3);
return (((_e565 * _e564) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e567) * sin(_e563))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e572)) * (1f - _e564)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e561 = (*c_4);
return dot(_e561, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7173_: f32;
var phi_7174_: vec3<f32>;
var phi_7175_: f32;
let _e565 = (*c_5);
let _e569 = given.uTouch[0u];
(*c_5) = (min(_e565, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e569)));
let _e573 = (*c_5);
let _e576 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e573, vec3((1f + (select(1.1f, 0.7f, (_e576 < 0f)) * _e576)))), vec3<f32>(0f, 0f, 0f));
let _e584 = (*c_5);
param_2 = _e584;
let _e585 = worldLight_f((&param_2));
let _e588 = given.uTouch[3u];
phi_7173_ = _e585;
if (_e588 > 0f) {
let _e590 = (*c_5);
(*c_5) = max((_e590 + vec3((_e588 * (1f - (2f * min(_e585, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e598 = (*c_5);
param_3 = _e598;
let _e599 = worldLight_f((&param_3));
phi_7173_ = _e599;
}
let _e601 = phi_7173_;
let _e603 = given.uToned;
if (_e603 > 0f) {
let _e605 = clamp(_e601, 0f, 1f);
if (_e605 < 0.5f) {
let _e609 = given.uTones[0i];
let _e612 = given.uTones[1i];
phi_7174_ = mix(_e609, _e612, vec3(smoothstep(0f, 0.5f, _e605)));
} else {
let _e618 = given.uTones[1i];
let _e621 = given.uTones[2i];
phi_7174_ = mix(_e618, _e621, vec3(smoothstep(0.5f, 1f, _e605)));
}
let _e626 = phi_7174_;
let _e627 = (*c_5);
(*c_5) = mix(_e627, _e626, vec3(_e603));
}
let _e630 = (*c_5);
param_4 = _e630;
let _e631 = worldLight_f((&param_4));
let _e633 = (*c_5);
let _e636 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e631), _e633, vec3((1f + (select(1.2f, 1f, (_e636 < 0f)) * _e636)))), vec3<f32>(0f, 0f, 0f));
let _e646 = given.uMist[3u];
if (_e646 > 0f) {
let _e649 = (*p_1)[1u];
let _e651 = clamp((0.5f + _e649), 0f, 1f);
let _e653 = given.uMistFrom;
if (_e653 < 0f) {
phi_7175_ = mix(1f, (1f - _e651), -(_e653));
} else {
phi_7175_ = mix(1f, _e651, _e653);
}
let _e660 = phi_7175_;
let _e661 = (*c_5);
let _e663 = given.uMist;
(*c_5) = mix(_e661, _e663.xyz, vec3(clamp((_e646 * mix(1f, (1.4f * _e660), abs(_e653))), 0f, 1f)));
}
let _e672 = (*c_5);
let _e674 = given.uEdge;
let _e675 = (*p_1);
return (_e672 * (1f - (_e674 * smoothstep(0.3f, 1.05f, length((_e675 * vec2<f32>(0.8f, 1.1f)))))));
}
fn dwE_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e563 = (*x);
let _e564 = (*a);
let _e566 = (*b);
let _e567 = (*a);
(*x) = clamp(((_e563 - _e564) / (_e566 - _e567)), 0f, 1f);
let _e571 = (*x);
let _e572 = (*x);
let _e574 = (*x);
return ((_e571 * _e572) * (3f - (2f * _e574)));
}
fn dwIn_f(d: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e562 = (*d);
let _e563 = (*px);
return clamp((0.5f - (_e562 / _e563)), 0f, 1f);
}
fn dwBox_f(p_2: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e563 = (*p_2);
let _e564 = (*c_6);
let _e567 = (*b_1);
(*p_2) = (abs((_e563 - _e564)) - _e567);
let _e570 = (*p_2)[0u];
let _e572 = (*p_2)[1u];
return max(_e570, _e572);
}
fn dwG_f(x_1: ptr<function, f32>) -> f32 {
let _e561 = (*x_1);
let _e563 = (*x_1);
return exp((-(_e561) * _e563));
}
fn dwVan_f(c_7: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, cam: ptr<function, f32>, z: ptr<function, f32>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: f32;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var b_2: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var l: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var phi_1748_: bool;
let _e610 = (*p_3);
let _e611 = (*z);
let _e614 = dwHor;
let _e615 = (*cam);
let _e616 = (*z);
let _e621 = (*z);
let _e622 = ((_e610 - vec2<f32>((-0.2f + (1.83f / _e611)), (_e614 - (_e615 / _e616)))) * _e621);
q_1 = _e622;
let _e623 = dwPx;
let _e624 = (*z);
let _e625 = (_e623 * _e624);
let _e627 = q_1[0u];
let _e629 = (abs(_e627) > 3f);
phi_1748_ = _e629;
if !(_e629) {
let _e632 = q_1[1u];
phi_1748_ = (abs(_e632) > 2.2f);
}
let _e636 = phi_1748_;
if _e636 {
let _e637 = (*c_7);
return _e637;
}
let _e638 = dwSun;
let _e640 = (vec3<f32>(0.74f, 0.72f, 0.7f) * mix(_e638, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)));
let _e641 = q_1[0u];
param_5 = ((_e641 * 1.6f) + 0.4f);
let _e644 = dwG_f((&param_5));
let _e647 = q_1[1u];
param_6 = (_e647 * 5f);
let _e649 = dwG_f((&param_6));
let _e652 = (*c_7);
(*c_7) = (_e652 * (1f - ((0.6f * _e644) * _e649)));
let _e655 = (*p_3)[0u];
let _e658 = (1.47f / max((_e655 - -0.2f), 0.02f));
let _e659 = (*cam);
let _e660 = dwHor;
let _e662 = (*p_3)[1u];
let _e665 = (_e659 - ((_e660 - _e662) * _e658));
let _e667 = (*z);
param_7 = vec2<f32>((_e658 - _e667), _e665);
param_8 = vec2<f32>(1f, 0.64f);
param_9 = vec2<f32>(0.75f, 0.1f);
let _e670 = dwBox_f((&param_7), (&param_8), (&param_9));
param_10 = _e670;
param_11 = _e625;
let _e671 = dwIn_f((&param_10), (&param_11));
let _e675 = (*c_7);
let _e676 = (*z);
param_12 = vec2<f32>((_e658 - _e676), _e665);
param_13 = vec2<f32>(0.95f, 0.48f);
param_14 = vec2<f32>(0.95f, 0.36f);
let _e679 = dwBox_f((&param_12), (&param_13), (&param_14));
let _e680 = q_1[0u];
param_15 = max(_e679, _e680);
param_16 = (_e625 * 1.5f);
let _e683 = dwIn_f((&param_15), (&param_16));
(*c_7) = mix(_e675, mix((_e640 * 0.7f), vec3<f32>(0.1f, 0.1f, 0.1f), vec3((_e671 * 0.85f))), vec3(_e683));
let _e686 = (*c_7);
let _e687 = q_1[0u];
let _e689 = q_1[1u];
param_17 = vec2<f32>(abs(_e687), _e689);
param_18 = vec2<f32>(0.25f, 0.08f);
param_19 = vec2<f32>(0.065f, 0.09f);
let _e691 = dwBox_f((&param_17), (&param_18), (&param_19));
param_20 = _e691;
param_21 = _e625;
let _e692 = dwIn_f((&param_20), (&param_21));
(*c_7) = mix(_e686, vec3<f32>(0.03f, 0.03f, 0.03f), vec3(_e692));
param_22 = 0.45f;
param_23 = 0.85f;
let _e697 = q_1[1u];
param_24 = _e697;
let _e698 = dwE_f((&param_22), (&param_23), (&param_24));
let _e703 = ((abs((_e622 - vec2<f32>(0f, 0.45f))) - vec2<f32>((0.36f - (0.05f * _e698)), 0.37f)) + vec2<f32>(0.1f, 0.1f));
b_2 = _e703;
let _e704 = q_1[1u];
let _e708 = dwSkyA;
let _e710 = q_1[1u];
let _e711 = q_1[0u];
param_25 = 0.5f;
param_26 = 0.8f;
param_27 = (_e710 + (_e711 * 0.4f));
let _e714 = dwE_f((&param_25), (&param_26), (&param_27));
param_28 = _e622;
param_29 = vec2<f32>(0f, 0.62f);
param_30 = vec2<f32>(0.27f, 0.12f);
let _e717 = dwBox_f((&param_28), (&param_29), (&param_30));
param_31 = _e717;
param_32 = _e625;
let _e718 = dwIn_f((&param_31), (&param_32));
let _e721 = (*c_7);
param_33 = _e622;
param_34 = vec2<f32>(0f, 0.2f);
param_35 = vec2<f32>(0.17f, 0.035f);
let _e722 = dwBox_f((&param_33), (&param_34), (&param_35));
param_36 = _e722;
param_37 = _e625;
let _e723 = dwIn_f((&param_36), (&param_37));
let _e730 = b_2[0u];
let _e732 = b_2[1u];
param_38 = ((length(max(_e703, vec2<f32>(0f, 0f))) + min(max(_e730, _e732), 0f)) - 0.1f);
param_39 = _e625;
let _e737 = dwIn_f((&param_38), (&param_39));
(*c_7) = mix(_e721, mix(mix((_e640 * (0.8f + (0.25f * _e704))), mix(vec3<f32>(0.08f, 0.1f, 0.12f), (_e708 * 0.5f), vec3(_e714)), vec3(_e718)), vec3<f32>(0.1f, 0.1f, 0.1f), vec3((0.8f * _e723))), vec3(_e737));
let _e740 = q_1[0u];
let _e743 = q_1[1u];
let _e745 = vec2<f32>((abs(_e740) - 0.23f), (_e743 - 0.33f));
l = _e745;
let _e746 = length(_e745);
param_40 = (_e746 * 5.5f);
let _e748 = dwG_f((&param_40));
let _e756 = l[1u];
let _e757 = abs(_e756);
let _e767 = given.uMic;
let _e771 = (*c_7);
(*c_7) = (_e771 + ((vec3<f32>(1f, 0.84f, 0.5f) * (((0.7f * _e748) + (0.16f * exp((_e746 * -2.6f)))) + (0.3f * exp(((_e757 * -26f) - (_e746 * 1.8f)))))) * (0.75f + (0.7f * _e767))));
let _e773 = (*c_7);
param_41 = (_e746 - 0.075f);
param_42 = _e625;
let _e775 = dwIn_f((&param_41), (&param_42));
let _e778 = q_1[0u];
param_43 = (_e778 * 1.3f);
let _e780 = dwG_f((&param_43));
let _e782 = q_1[1u];
param_44 = ((_e782 * 2f) + 1.1f);
let _e785 = dwG_f((&param_44));
param_45 = 0.2f;
param_46 = -0.1f;
let _e787 = q_1[1u];
param_47 = _e787;
let _e788 = dwE_f((&param_45), (&param_46), (&param_47));
return (mix(_e773, vec3<f32>(1f, 0.97f, 0.86f), vec3(_e775)) + (((vec3<f32>(0.22f, 0.16f, 0.08f) * _e780) * _e785) * _e788));
}
fn dwSeg_f(p_4: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> f32 {
let _e563 = (*b_3);
let _e564 = (*a_1);
let _e565 = (_e563 - _e564);
let _e566 = (*p_4);
let _e567 = (*a_1);
let _e568 = (_e566 - _e567);
return length((_e568 - (_e565 * clamp((dot(_e568, _e565) / dot(_e565, _e565)), 0f, 1f))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e561 = (*n);
return fract((sin((_e561 * 127.1f)) * 43758.547f));
}
fn dwPair_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e561 = (*p_5);
let _e564 = fract((_e561.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
let _e569 = (_e564 + vec3(dot(_e564, (_e564.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
return fract(((_e569.xx + _e569.yz) * _e569.zy));
}
fn dwHeads_f(q_2: ptr<function, vec2<f32>>, t: ptr<function, f32>, on: ptr<function, vec2<f32>>) -> f32 {
var h_1: vec2<f32>;
var param_48: vec2<f32>;
var phi_6887_: f32;
var phi_6886_: i32;
var local: f32;
var local_1: f32;
let _e565 = (*q_2);
let _e567 = floor((_e565 - vec2<f32>(0.5f, 0.5f)));
let _e568 = (*q_2);
(*on) = vec2<f32>(0f, 0f);
phi_6887_ = -9f;
phi_6886_ = 0i;
loop {
let _e571 = phi_6887_;
let _e573 = phi_6886_;
local = _e571;
if (_e573 < 4i) {
let _e580 = vec2<f32>(f32((_e573 & 1i)), f32((_e573 >> u32(1i))));
param_48 = (_e567 + _e580);
let _e582 = dwPair_f((&param_48));
h_1 = _e582;
let _e583 = ((_e568 - _e567) - _e580);
let _e587 = max((abs((_e583 - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.64f, 0.64f)), vec2<f32>(0f, 0f));
let _e589 = (*t);
let _e597 = ((_e583 + vec2<f32>(-0.13f, -0.13f)) - (abs(((fract((vec2(_e589) + _e582)) * 2f) - vec2<f32>(1f, 1f))) * 0.74f));
let _e599 = h_1[1u];
let _e606 = (((1f - (0.5f * _e599)) - dot(_e597, _e597)) - (5f * dot(_e587, _e587)));
let _e607 = (_e606 - _e571);
let _e611 = clamp((0.5f + (_e607 * 2.5f)), 0f, 1f);
let _e617 = (*on);
(*on) = mix(_e617, _e597, vec2(_e611));
local_1 = (mix(_e571, _e606, _e611) + ((0.2f * _e611) * (1f - _e611)));
continue;
} else {
break;
}
continuing {
let _e625 = local_1;
phi_6887_ = _e625;
phi_6886_ = (_e573 + 1i);
}
}
let _e622 = local;
return _e622;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_325_: bool;
var phi_332_: bool;
var phi_339_: bool;
let _e562 = (*uv)[0u];
let _e563 = (_e562 < 0f);
phi_325_ = _e563;
if !(_e563) {
let _e565 = (*uv)[0u];
phi_325_ = (_e565 > 1f);
}
let _e568 = phi_325_;
phi_332_ = _e568;
if !(_e568) {
let _e571 = (*uv)[1u];
phi_332_ = (_e571 < 0f);
}
let _e574 = phi_332_;
phi_339_ = _e574;
if !(_e574) {
let _e577 = (*uv)[1u];
phi_339_ = (_e577 > 1f);
}
let _e580 = phi_339_;
if _e580 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e581 = (*uv);
let _e582 = textureSample(uMapT, uMapS, _e581);
return _e582;
}
fn dwN_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
let _e566 = (*p_6);
let _e567 = floor(_e566);
let _e568 = (*p_6);
let _e569 = (_e568 - _e567);
f = ((_e569 * _e569) * (vec2<f32>(3f, 3f) - (_e569 * 2f)));
param_49 = _e567;
let _e574 = dwPair_f((&param_49));
param_50 = (_e567 + vec2<f32>(1f, 0f));
let _e577 = dwPair_f((&param_50));
let _e580 = f[0u];
param_51 = (_e567 + vec2<f32>(0f, 1f));
let _e583 = dwPair_f((&param_51));
param_52 = (_e567 + vec2<f32>(1f, 1f));
let _e586 = dwPair_f((&param_52));
let _e588 = f[0u];
let _e591 = f[1u];
return mix(mix(_e574.x, _e577.x, _e580), mix(_e583.x, _e586.x, _e588), _e591);
}
fn noise_f(p_7: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
let _e566 = (*p_7);
let _e567 = floor(_e566);
let _e568 = (*p_7);
let _e569 = fract(_e568);
f_1 = ((_e569 * _e569) * (vec2<f32>(3f, 3f) - (_e569 * 2f)));
param_53 = _e567;
let _e574 = hash21_f((&param_53));
param_54 = (_e567 + vec2<f32>(1f, 0f));
let _e576 = hash21_f((&param_54));
let _e578 = f_1[0u];
param_55 = (_e567 + vec2<f32>(0f, 1f));
let _e581 = hash21_f((&param_55));
param_56 = (_e567 + vec2<f32>(1f, 1f));
let _e583 = hash21_f((&param_56));
let _e584 = f_1[0u];
let _e587 = f_1[1u];
return mix(mix(_e574, _e576, _e578), mix(_e581, _e583, _e584), _e587);
}
fn dwBolt_f(p_8: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, s: ptr<function, f32>) -> vec2<f32> {
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
let _e582 = (*p_8);
let _e583 = (*at);
let _e585 = (*s);
let _e587 = ((_e582 - _e583) / vec2(_e585));
let _e588 = dot(_e587, _e587);
let _e590 = given.uHits;
if ((_e590 < 0.01f) || (_e588 > 6f)) {
return vec2<f32>(0f, 0f);
}
let _e594 = (_e587 * 3f);
param_57 = (_e594 + vec2<f32>(4f, 4f));
let _e596 = noise_f((&param_57));
param_58 = (_e594 + vec2<f32>(19f, 19f));
let _e598 = noise_f((&param_58));
let _e602 = (_e587 * 9f);
param_59 = _e602;
let _e603 = noise_f((&param_59));
param_60 = (_e602 + vec2<f32>(31f, 31f));
let _e605 = noise_f((&param_60));
let _e610 = (_e587 + (((vec2<f32>(_e596, _e598) - vec2<f32>(0.5f, 0.5f)) * 0.22f) + ((vec2<f32>(_e603, _e605) - vec2<f32>(0.5f, 0.5f)) * 0.1f)));
param_61 = _e610;
param_62 = vec2<f32>(0f, 0.8f);
param_63 = vec2<f32>(0.1f, 0f);
let _e611 = dwSeg_f((&param_61), (&param_62), (&param_63));
param_64 = _e610;
param_65 = vec2<f32>(0.1f, 0f);
param_66 = vec2<f32>(-0f, -0.8f);
let _e612 = dwSeg_f((&param_64), (&param_65), (&param_66));
param_67 = _e610;
param_68 = vec2<f32>(0.1f, 0f);
param_69 = vec2<f32>(0.6f, -0.5f);
let _e614 = dwSeg_f((&param_67), (&param_68), (&param_69));
param_70 = _e610;
param_71 = vec2<f32>(0f, 0.8f);
param_72 = vec2<f32>(-0.55f, 0.5f);
let _e615 = dwSeg_f((&param_70), (&param_71), (&param_72));
let _e618 = min(min(_e611, _e612), (min(_e614, _e615) + 0.02f));
param_73 = 6f;
param_74 = 2.5f;
param_75 = _e588;
let _e619 = dwE_f((&param_73), (&param_74), (&param_75));
return (vec2<f32>(exp((_e618 * -24f)), exp((_e618 * -2.2f))) * (_e590 * _e619));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e561 = (*x_2);
let _e563 = (clamp(_e561, 0f, 1f) * 15f);
let _e565 = i32(floor(_e563));
let _e568 = given.uBands[_e565];
let _e573 = given.uBands[min((_e565 + 1i), 15i)];
return mix(_e568, _e573, fract(_e563));
}
fn dwWall_f(p_9: ptr<function, vec2<f32>>, size: ptr<function, f32>, lean: ptr<function, f32>) -> vec4<f32> {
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
var param_87: vec2<f32>;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: f32;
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
var param_114: f32;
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
var phi_812_: bool;
var phi_6898_: f32;
var phi_6890_: f32;
var phi_6932_: vec3<f32>;
var phi_6915_: f32;
var phi_6891_: f32;
var phi_6888_: i32;
var phi_6909_: f32;
var phi_6905_: f32;
var phi_6903_: f32;
var phi_6901_: f32;
var phi_6910_: f32;
var phi_6906_: f32;
var phi_6919_: vec2<f32>;
var phi_6961_: vec3<f32>;
var phi_6951_: f32;
var phi_6960_: vec3<f32>;
var phi_6957_: f32;
var phi_6950_: f32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
let _e625 = given.uOwn[7i];
let _e626 = max(_e625, 0f);
let _e627 = (_e626 > 0f);
phi_812_ = _e627;
if _e627 {
let _e629 = (*p_9)[0u];
phi_812_ = (_e629 > (1.22f - (1.2f * _e626)));
}
let _e634 = phi_812_;
phi_6898_ = 0f;
if _e634 {
let _e636 = (1.22f - (1.2f * _e626));
let _e638 = (*p_9)[0u];
(*p_9)[0u] = (_e636 - ((_e638 - _e636) * (1f + (0.18f * _e626))));
phi_6898_ = 1f;
}
let _e645 = phi_6898_;
let _e647 = (1.22f - (1.2f * _e626));
let _e649 = (*p_9)[0u];
let _e654 = (log((max((_e647 - _e649), 0.02f) * 0.8f)) * 3.2258065f);
let _e658 = max(-(_e625), 0f);
let _e659 = (_e658 > 0f);
phi_6890_ = floor((_e654 + 0.5f));
if _e659 {
let _e660 = (*p_9)[0u];
phi_6890_ = floor((mix(_e654, (_e660 * -2.7777777f), _e658) + 0.5f));
}
let _e667 = phi_6890_;
let _e670 = given.uOwn[3i];
let _e675 = given.uTime;
let _e678 = given.uTravel;
let _e680 = ((_e675 * 0.0075f) + (_e678 * 0.004f));
phi_6932_ = vec3<f32>(0f, 0f, 0f);
phi_6915_ = -1f;
phi_6891_ = 1f;
phi_6888_ = 0i;
loop {
let _e682 = phi_6932_;
let _e684 = phi_6915_;
let _e686 = phi_6891_;
let _e688 = phi_6888_;
local_2 = _e686;
local_3 = _e682;
local_4 = _e682;
local_5 = _e682;
if (_e688 < 6i) {
let _e692 = ((_e667 + 3f) - f32(_e688));
if (_e686 < 0.02f) {
break;
}
let _e696 = (1.25f * exp((0.31f * _e692)));
let _e697 = (_e647 - _e696);
let _e698 = pow(_e696, 1.55f);
phi_6909_ = _e697;
phi_6905_ = _e696;
phi_6903_ = _e698;
if _e659 {
phi_6909_ = mix(_e697, (_e692 * -0.36f), _e658);
phi_6905_ = mix(_e696, 1.5f, _e658);
phi_6903_ = mix(_e698, ((1.05f + (0.35f * sin((_e692 * 2.4f)))) + (0.2f * sin(((_e692 * 0.9f) + 1f)))), _e658);
}
let _e714 = phi_6909_;
let _e716 = phi_6905_;
let _e718 = phi_6903_;
phi_6901_ = _e692;
if _e627 {
phi_6901_ = (_e692 + (23f * _e645));
}
let _e722 = phi_6901_;
param_76 = (_e722 + 41.3f);
let _e724 = hash11_f((&param_76));
let _e728 = (*size);
let _e729 = (((0.31f + (0.07f * _e724)) * _e718) * _e728);
let _e732 = given.uLow;
let _e738 = (((0.215f * _e716) * (1f + (0.1f * _e732))) * (1f + (0.55f * _e626)));
let _e740 = (*p_9)[1u];
let _e741 = dwHor;
let _e744 = ((_e740 - _e741) + (0.022f * _e718));
phi_6910_ = _e729;
phi_6906_ = (_e744 / _e729);
if _e627 {
let _e748 = (_e729 * (1f + (1.3f * _e626)));
phi_6910_ = _e748;
phi_6906_ = (_e744 / _e748);
}
let _e751 = phi_6910_;
let _e753 = phi_6906_;
if ((_e753 < -0.2f) || (_e753 > 1.4f)) {
phi_6960_ = _e682;
phi_6957_ = _e684;
phi_6950_ = _e686;
continue;
}
let _e761 = (*lean);
let _e768 = (_e714 + (((_e751 / (1f + (1.3f * _e626))) * _e753) * (((_e761 * _e753) * (1f - (_e658 * 0.7f))) - 0.1f)));
param_77 = 0.2f;
param_78 = 0.75f;
param_79 = _e753;
let _e769 = dwE_f((&param_77), (&param_78), (&param_79));
param_80 = _e753;
let _e772 = band_f((&param_80));
param_81 = 0.75f;
param_82 = 1f;
param_83 = _e753;
let _e775 = dwE_f((&param_81), (&param_82), (&param_83));
let _e779 = (*p_9)[0u];
let _e781 = ((_e779 - _e768) / (_e738 * (((1.02f + (0.22f * _e769)) + (0.12f * _e772)) - (0.12f * _e775))));
let _e783 = max((_e753 - 0.62f), 0f);
let _e784 = (_e783 * 2.2727273f);
let _e788 = ((1f - (_e781 * _e781)) - (_e784 * _e784));
if (_e788 < -0.9f) {
phi_6960_ = _e682;
phi_6957_ = _e684;
phi_6950_ = _e686;
continue;
}
param_84 = 0.004f;
param_85 = 0.03f;
param_86 = _e738;
let _e790 = dwE_f((&param_84), (&param_85), (&param_86));
let _e793 = (_e790 * (0.85f + (0.25f * _e670)));
let _e794 = (*p_9)[0u];
let _e806 = vec2<f32>(((_e722 * 7.3f) - (_e680 * 0.6f)), ((_e722 * 3.1f) - (_e680 * 3f)));
let _e807 = ((vec2<f32>((_e794 - mix(_e714, _e768, 0.4f)), _e744) / vec2(_e738)) * (2f * exp((0.4f * _e670))));
let _e815 = (_e807 + (sin(((_e807.yx * 1.6f) + vec2((_e722 * 2f)))) * 0.25f));
param_87 = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e815) + _e806);
param_88 = (_e675 * 0.006f);
let _e819 = dwHeads_f((&param_87), (&param_88), (&param_89));
let _e820 = param_89;
let _e821 = (_e820 * mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)));
let _e826 = (_e788 + (0.66f * (_e819 - 0.5f)));
param_90 = -0.55f;
param_91 = 0.1f;
param_92 = _e684;
let _e827 = dwE_f((&param_90), (&param_91), (&param_92));
let _e828 = max(_e684, _e826);
if (_e826 < -0.25f) {
phi_6960_ = _e682;
phi_6957_ = _e828;
phi_6950_ = _e686;
continue;
}
param_93 = (((_e815 * 2.1f) + (_e806 * 2.1f)) + (_e821 * 0.6f));
param_94 = 0f;
let _e835 = dwHeads_f((&param_93), (&param_94), (&param_95));
let _e836 = param_95;
let _e838 = (_e836 * 0.5f);
param_96 = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * ((_e815 * 4.7f) + _e838)) + (_e806 * 4.7f));
param_97 = 0f;
let _e843 = dwHeads_f((&param_96), (&param_97), (&param_98));
let _e844 = param_98;
param_99 = ((_e815 * 11f) + (_e806 * 11f));
let _e849 = dwN_f((&param_99));
let _e850 = (_e849 - 0.5f);
param_100 = 0.02f;
param_101 = -0.07f;
param_102 = _e753;
let _e859 = dwE_f((&param_100), (&param_101), (&param_102));
let _e864 = dwPx;
param_103 = 0.4f;
param_104 = 0.95f;
param_105 = _e753;
let _e867 = dwE_f((&param_103), (&param_104), (&param_105));
let _e869 = (((_e864 * 1.5f) / _e738) + mix(0.2f, 0.04f, _e867));
param_106 = (_e869 * -0.4f);
param_107 = _e869;
param_108 = min((_e826 + (((((0.3f * (_e835 - 0.5f)) + (0.14f * (_e843 - 0.5f))) + (0.05f * _e850)) * _e793) - (2.5f * _e859))), ((_e788 + 0.26f) * 1.4f));
let _e872 = dwE_f((&param_106), (&param_107), (&param_108));
phi_6961_ = _e682;
phi_6951_ = _e686;
if (_e872 > 0.003f) {
param_109 = 0.6f;
param_110 = 0.1f;
param_111 = _e753;
let _e875 = dwE_f((&param_109), (&param_110), (&param_111));
let _e888 = (((vec2<f32>(_e781, ((_e783 * 2.5f) - (0.5f * _e875))) * 0.42f) + (_e821 * 0.72f)) + (((_e838 + ((_e844 * mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f))) * 0.24f)) + vec2((0.14f * _e850))) * _e793));
let _e889 = dot(_e888, _e888);
phi_6919_ = _e888;
if (_e889 > 0.96f) {
phi_6919_ = (_e888 * sqrt((0.96f / _e889)));
}
let _e895 = phi_6919_;
param_112 = -0.1f;
param_113 = 0.75f;
param_114 = _e819;
let _e906 = dwE_f((&param_112), (&param_113), (&param_114));
param_115 = 0f;
param_116 = 0.7f;
param_117 = _e835;
let _e909 = dwE_f((&param_115), (&param_116), (&param_117));
param_118 = -0.1f;
param_119 = 0.9f;
param_120 = _e753;
let _e920 = dwE_f((&param_118), (&param_119), (&param_120));
param_121 = 0.6f;
param_122 = 0f;
param_123 = _e819;
let _e925 = dwE_f((&param_121), (&param_122), (&param_123));
let _e927 = mix((((clamp(((dot(vec3<f32>(_e895.x, _e895.y, sqrt((1f - min(_e889, 0.96f)))), vec3<f32>(-0.44943854f, 0.7990019f, 0.39950094f)) * 0.78f) + 0.24f), 0f, 1f) * (((0.55f + (0.45f * _e906)) * (0.72f + (0.28f * _e909))) * (0.94f + ((0.16f * _e850) * _e793)))) * mix(1f, 0.42f, _e827)) * mix(0.45f, 1.2f, _e920)), (0.34f + (0.2f * _e753)), (0.3f * _e925));
let _e928 = dwLo;
let _e929 = dwMid;
let _e934 = dwHi;
param_124 = 0.4f;
param_125 = 1f;
param_126 = _e927;
let _e935 = dwE_f((&param_124), (&param_125), (&param_126));
let _e938 = dwLo;
param_127 = 0.4f;
param_128 = 0f;
param_129 = _e753;
let _e940 = dwE_f((&param_127), (&param_128), (&param_129));
let _e943 = mix(mix(mix(_e928, _e929, vec3(clamp((_e927 * 2.1f), 0f, 1f))), _e934, vec3(_e935)), (_e938 * vec3<f32>(1.25f, 1.05f, 1.2f)), vec3((0.5f * _e940)));
let _e944 = (_e722 + 11f);
let _e949 = i32((_e944 - (floor((_e944 / 5f)) * 5f)));
let _e951 = dwLv[_e949];
param_130 = 0.05f;
param_131 = 0.5f;
param_132 = _e753;
let _e952 = dwE_f((&param_130), (&param_131), (&param_132));
let _e953 = (_e951 * _e952);
let _e956 = given.uKind[_e949];
let _e959 = dwGl;
let _e965 = dwGl;
param_133 = 0.8f;
param_134 = 0.2f;
param_135 = _e819;
let _e968 = dwE_f((&param_133), (&param_134), (&param_135));
let _e971 = dwSkyB;
let _e972 = dwMid;
let _e976 = given.uSpace;
phi_6961_ = (_e682 + (mix((mix(_e943, (_e943 * (vec3<f32>(0.65f, 0.65f, 0.65f) + _e956)), vec3(((_e953 * _e959) * 0.6f))) + ((((_e956 * _e953) * _e965) * 0.16f) * _e968)), mix(_e971, _e972, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((0.85f * exp((-(_e716) * (1.9f - (0.6f * _e976))))))) * (_e686 * _e872)));
phi_6951_ = (_e686 * (1f - _e872));
}
let _e990 = phi_6961_;
let _e992 = phi_6951_;
phi_6960_ = _e990;
phi_6957_ = _e828;
phi_6950_ = _e992;
continue;
} else {
break;
}
continuing {
let _e994 = phi_6960_;
let _e996 = phi_6957_;
let _e998 = phi_6950_;
phi_6932_ = _e994;
phi_6915_ = _e996;
phi_6891_ = _e998;
phi_6888_ = (_e688 + 1i);
}
}
let _e1001 = local_2;
let _e1004 = local_3;
let _e1007 = local_4;
let _e1010 = local_5;
return vec4<f32>(_e1004.x, _e1007.y, _e1010.z, (1f - _e1001));
}
fn dwA_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: vec2<f32>;
var pw: vec2<f32>;
var param_140: vec2<f32>;
var w: vec4<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var bo: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var uv_1: vec2<f32>;
var pm: vec4<f32>;
var param_177: vec2<f32>;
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
var param_188: vec2<f32>;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var v1_: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: vec2<f32>;
var v2_: vec2<f32>;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: vec2<f32>;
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
var q_3: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: vec2<f32>;
var param_247: vec2<f32>;
var u: vec2<f32>;
var v: vec2<f32>;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: vec2<f32>;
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
var param_277: vec3<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var phi_6962_: f32;
var phi_2136_: bool;
var phi_6963_: f32;
var phi_6993_: f32;
var phi_6965_: f32;
var phi_2212_: bool;
var phi_6966_: f32;
var phi_6969_: f32;
var phi_6970_: f32;
var phi_6972_: vec3<f32>;
var phi_6974_: vec3<f32>;
var phi_6999_: vec3<f32>;
var phi_7004_: vec3<f32>;
var phi_7005_: vec3<f32>;
var phi_7000_: i32;
var phi_7003_: vec3<f32>;
var phi_7013_: vec3<f32>;
var phi_7002_: vec3<f32>;
var phi_7001_: i32;
var phi_3428_: bool;
var phi_7022_: f32;
var phi_7020_: f32;
var phi_7016_: vec3<f32>;
var phi_7029_: vec3<f32>;
var phi_7028_: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var phi_7009_: vec3<f32>;
var phi_3809_: bool;
var phi_7010_: vec3<f32>;
var phi_7006_: i32;
var phi_7007_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
let _e738 = given.uOwn[4i];
let _e741 = given.uOwn[5i];
let _e744 = given.uOwn[2i];
let _e745 = max(_e744, 0f);
let _e747 = max(-(_e744), 0f);
dwHor = (-0.21f + (select(0.13f, 0.2f, (_e738 > 0f)) * _e738));
let _e753 = exp((0.55f * _e738));
let _e755 = (*p_10)[0u];
let _e756 = (_e755 - -0.2f);
let _e758 = given.uLevel;
if (_e741 > 0f) {
phi_6962_ = (0.42f * _e741);
} else {
phi_6962_ = (0.95f * _e741);
}
let _e765 = phi_6962_;
let _e767 = ((1f + (0.13f * _e758)) * exp(_e765));
let _e768 = dwSkyB;
let _e769 = dwSkyA;
let _e770 = dwHor;
let _e772 = dwHor;
param_136 = (_e770 - 0.04f);
param_137 = (_e772 + 0.6f);
let _e775 = (*p_10)[1u];
param_138 = _e775;
let _e776 = dwE_f((&param_136), (&param_137), (&param_138));
let _e779 = (*p_10)[0u];
let _e781 = (*p_10)[1u];
let _e785 = given.uTime;
let _e788 = (*p_10)[1u];
param_139 = vec2<f32>((((_e779 * 2f) + (_e781 * 3f)) - (_e785 * 0.004f)), (_e788 * 14f));
let _e791 = noise_f((&param_139));
let _e796 = (*p_10)[0u];
let _e799 = given.uOwn[7i];
let _e800 = max(_e799, 0f);
let _e801 = (_e800 > 0f);
phi_2136_ = _e801;
if _e801 {
let _e802 = (*p_10)[0u];
phi_2136_ = (_e802 > (1.22f - (1.2f * _e800)));
}
let _e807 = phi_2136_;
phi_6963_ = _e796;
if _e807 {
let _e809 = (1.22f - (1.2f * _e800));
let _e810 = (*p_10)[0u];
phi_6963_ = (_e809 - ((_e810 - _e809) * (1f + (0.18f * _e800))));
}
let _e817 = phi_6963_;
let _e819 = (1.22f - (1.2f * _e800));
let _e821 = max((_e819 - _e817), 0.02f);
let _e824 = (pow(_e821, 1.55f) * min(_e767, 1.2f));
let _e826 = max(-(_e799), 0f);
let _e827 = (_e826 > 0f);
phi_6993_ = _e821;
phi_6965_ = _e824;
if _e827 {
phi_6993_ = mix(_e821, 1.5f, _e826);
phi_6965_ = mix(_e824, 1.05f, _e826);
}
let _e831 = phi_6993_;
let _e833 = phi_6965_;
let _e834 = dwHor;
let _e836 = (_e834 - (0.022f * _e833));
let _e837 = (*p_10);
pw = _e837;
let _e840 = given.uOwn[6i];
let _e841 = max(_e840, 0f);
let _e842 = (_e841 > 0f);
phi_2212_ = _e842;
if _e842 {
let _e843 = (*p_10)[1u];
phi_2212_ = (_e843 < _e836);
}
let _e846 = phi_2212_;
if _e846 {
let _e847 = (*p_10)[1u];
let _e848 = (_e836 - _e847);
pw[1u] = (_e836 + (_e848 * (1f - (0.06f * _e841))));
let _e857 = (*p_10)[0u];
param_140 = vec2<f32>(((_e857 * 7f) + (_e785 * 0.05f)), ((2.4f / (_e848 + 0.03f)) + (_e785 * 0.16f)));
let _e866 = noise_f((&param_140));
let _e870 = given.uLow;
let _e875 = pw[0u];
pw[0u] = (_e875 + (((_e841 * (0.02f + (_e848 * 0.12f))) * (_e866 - 0.5f)) * (0.6f + (0.8f * _e870))));
}
let _e883 = pw;
param_141 = _e883;
param_142 = _e767;
param_143 = ((0.3f + (0.12f * _e758)) * (1f + (0.3f * max(_e741, 0f))));
let _e884 = dwWall_f((&param_141), (&param_142), (&param_143));
w = _e884;
let _e887 = w[3u];
let _e888 = dwMid;
let _e889 = dwHi;
let _e890 = (*p_10)[1u];
let _e896 = (*p_10)[0u];
let _e898 = (*p_10)[1u];
let _e902 = (*p_10)[1u];
let _e904 = (*p_10)[0u];
param_144 = vec2<f32>((((_e896 * 2.6f) - _e898) - (_e785 * 0.02f)), (((_e902 * 4.6f) - (_e904 * 1.5f)) - (_e785 * 0.008f)));
let _e910 = noise_f((&param_144));
param_145 = 0.45f;
param_146 = 0.85f;
param_147 = _e910;
let _e911 = dwE_f((&param_145), (&param_146), (&param_147));
let _e914 = mix(_e884.xyz, (mix(_e888, _e889, vec3((0.15f + (0.2f * _e890)))) * _e887), vec3((0.36f * _e911)));
w[0u] = _e914.x;
w[1u] = _e914.y;
w[2u] = _e914.z;
let _e922 = sin((_e785 * 0.05f));
let _e925 = dwHor;
let _e929 = (*p_10);
param_148 = _e929;
param_149 = vec2<f32>((-0.3f + (0.1f * _e922)), (_e925 + (0.36f * _e767)));
param_150 = 0.15f;
let _e930 = dwBolt_f((&param_148), (&param_149), (&param_150));
bo = _e930;
let _e931 = w[3u];
let _e932 = w;
let _e933 = _e932.xyz;
let _e937 = given.uKind[4i];
let _e941 = bo[1u];
let _e944 = bo[0u];
let _e948 = (_e933 + (((((_e933 + vec3<f32>(0.1f, 0.1f, 0.1f)) * mix(vec3<f32>(0.9f, 0.75f, 0.8f), _e937, vec3<f32>(0.3f, 0.3f, 0.3f))) * _e941) + (vec3<f32>(0.5f, 0.42f, 0.5f) * _e944)) * _e931));
w[0u] = _e948.x;
w[1u] = _e948.y;
w[2u] = _e948.z;
let _e952 = dwHor;
let _e953 = (*p_10)[1u];
let _e954 = (_e952 - _e953);
let _e956 = given.uCue;
let _e957 = (1f - _e956);
let _e959 = (-0.75f + (2.3f * _e957));
let _e961 = given.uTravel;
phi_6974_ = (mix(_e768, _e769, vec3(_e776)) + vec3((0.04f * (_e791 - 0.5f))));
if (_e954 > 0.0008f) {
let _e964 = (_e753 / _e954);
let _e965 = (_e756 * _e964);
let _e966 = (_e964 - (_e961 * 0.12f));
let _e967 = dwPx;
let _e972 = ((_e964 * _e967) * (1f + (abs(_e965) / _e753)));
param_151 = vec2<f32>((_e965 * 1.7f), (_e966 * 0.5f));
let _e976 = dwN_f((&param_151));
param_152 = vec2<f32>((_e965 * 22f), (_e966 * 4f));
let _e980 = dwN_f((&param_152));
param_153 = vec2<f32>((_e965 * 60f), (_e966 * 9f));
let _e985 = dwN_f((&param_153));
param_154 = (_e972 * 12f);
let _e988 = dwG_f((&param_154));
param_155 = (_e972 * 32f);
let _e991 = dwG_f((&param_155));
let _e992 = ((_e985 - 0.5f) * _e991);
param_156 = (_e972 * 8f);
let _e998 = dwG_f((&param_156));
let _e1003 = (0.4f * ((_e980 - 0.5f) * _e988));
param_157 = vec2<f32>((_e965 * 0.11f), (_e966 * 0.05f));
let _e1010 = dwN_f((&param_157));
let _e1014 = vec3((((((0.5f + ((0.2f * cos((_e965 * 16.33628f))) * _e998)) + (0.3f * _e976)) + _e1003) + (0.5f * _e992)) + (0.5f * (_e1010 - 0.5f))));
let _e1020 = vec3(_e745);
let _e1022 = dwSun;
let _e1025 = abs((_e965 - 1.83f));
param_158 = (0.48f + _e972);
param_159 = (0.38f - _e972);
param_160 = (_e1025 + (0.06f * _e976));
let _e1030 = dwE_f((&param_158), (&param_159), (&param_160));
let _e1032 = max(-(_e840), 0f);
param_161 = 0.3f;
param_162 = 0.9f;
param_163 = _e1032;
let _e1033 = dwE_f((&param_161), (&param_162), (&param_163));
let _e1036 = (1f - _e841);
param_164 = (_e972 * 6f);
let _e1039 = dwG_f((&param_164));
param_165 = ((_e1025 - 0.2f) * 14.285714f);
let _e1047 = dwG_f((&param_165));
let _e1053 = dwSun;
param_166 = ((_e1025 - 0.6f) * 11.111111f);
let _e1062 = dwG_f((&param_166));
let _e1068 = (mix((mix(mix(mix(vec3<f32>(0.64f, 0.48f, 0.22f), vec3<f32>(0.95f, 0.84f, 0.53f), _e1014), mix(vec3<f32>(0.28f, 0.4f, 0.13f), vec3<f32>(0.66f, 0.74f, 0.33f), _e1014), vec3(_e747)), mix(vec3<f32>(0.74f, 0.78f, 0.82f), vec3<f32>(0.99f, 0.98f, 0.96f), _e1014), _e1020) * _e1022), (mix(vec3<f32>(0.66f, 0.52f, 0.38f), vec3<f32>(0.99f, 0.9f, 0.75f), vec3(((((0.6f + _e1003) + (0.4f * _e992)) + (0.2f * _e976)) - ((0.18f * _e1047) * _e1039)))) * _e1053), vec3((((_e1030 * (1f - _e1033)) * _e1036) * (1f - (0.5f * _e745))))) * (1f - (((0.3f * _e1062) * _e1039) * (1f - _e1032))));
let _e1071 = (2.3f * _e954);
param_167 = vec2<f32>((_e954 * 22f), (3f + (_e785 * 0.006f)));
let _e1079 = noise_f((&param_167));
let _e1082 = (((0.84f - _e1071) - (0.1f * _e741)) + (0.16f * (_e1079 - 0.5f)));
param_168 = ((_e1082 + 0.02f) + (0.25f * _e954));
param_169 = ((_e1082 - 0.02f) - (0.35f * _e954));
let _e1089 = (*p_10)[0u];
param_170 = _e1089;
let _e1090 = dwE_f((&param_168), (&param_169), (&param_170));
phi_6966_ = _e1090;
if _e827 {
param_171 = 0.2f;
param_172 = 0.1f;
param_173 = (_e954 + (0.5f * ((_e1082 - 0.84f) + _e1071)));
let _e1095 = dwE_f((&param_171), (&param_172), (&param_173));
phi_6966_ = mix(_e1090, _e1095, _e826);
}
let _e1098 = phi_6966_;
phi_6969_ = _e1098;
if _e801 {
let _e1100 = (*p_10)[0u];
param_174 = 0.1f;
param_175 = (0.3f + _e954);
param_176 = abs((((_e1100 - _e819) - (0.3f * _e954)) + (0.4f * (_e1082 - 0.84f))));
let _e1108 = dwE_f((&param_174), (&param_175), (&param_176));
phi_6969_ = mix(_e1098, _e1108, _e800);
}
let _e1111 = phi_6969_;
let _e1112 = (*p_10)[0u];
let _e1115 = dwHor;
let _e1118 = vec2<f32>(((_e1112 * 0.52f) + 0.5f), (_e954 / (_e1115 + 0.5f)));
uv_1 = _e1118;
param_177 = clamp(_e1118, vec2<f32>(0.002f, 0.002f), vec2<f32>(0.998f, 0.998f));
let _e1120 = piece_f((&param_177));
param_178 = 0f;
param_179 = 0.06f;
let _e1122 = uv_1[0u];
param_180 = _e1122;
let _e1123 = dwE_f((&param_178), (&param_179), (&param_180));
param_181 = 1f;
param_182 = 0.94f;
let _e1125 = uv_1[0u];
param_183 = _e1125;
let _e1126 = dwE_f((&param_181), (&param_182), (&param_183));
let _e1127 = ((_e1120 * _e1123) * _e1126);
pm = _e1127;
let _e1135 = pm[3u];
let _e1137 = dwGl;
param_184 = 0f;
param_185 = 0.05f;
param_186 = _e954;
let _e1143 = dwE_f((&param_184), (&param_185), (&param_186));
let _e1148 = (*p_10)[0u];
param_187 = (((_e1148 - (0.3f * _e954)) - _e959) * 3.5714285f);
let _e1153 = dwG_f((&param_187));
param_188 = vec2<f32>(((_e965 * 1.2f) - (_e785 * 0.4f)), (_e964 * 0.7f));
let _e1160 = dwN_f((&param_188));
let _e1166 = dwSkyB;
let _e1168 = dwLo;
let _e1169 = dwMid;
let _e1171 = (*p_10)[0u];
param_189 = 0.75f;
param_190 = -0.1f;
param_191 = (_e1171 - (1.2f * max(_e826, _e800)));
let _e1175 = dwE_f((&param_189), (&param_190), (&param_191));
let _e1180 = given.uSpace;
let _e1186 = mix(mix(mix(mix(_e1068, (_e1068 * mix(vec3<f32>(0.47f, 0.39f, 0.42f), vec3<f32>(0.55f, 0.56f, 0.68f), _e1020)), vec3(_e1111)), (_e1068 * (vec3<f32>(0.6f, 0.6f, 0.6f) + (_e1127.xyz * 0.8f))), vec3((((min(_e1135, 1f) * (_e1137 - 0.05f)) * (0.4f + (0.5f * _e1111))) * _e1143))), (_e1068 * 1.08f), vec3(((_e956 * _e1153) * (0.35f + (0.5f * _e1160))))), mix(mix(_e1166, _e1068, vec3<f32>(0.4f, 0.4f, 0.4f)), mix(_e1168, _e1169, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(_e1175)), vec3((exp((-(_e954) * mix(60f, 24f, _e1180))) * 0.85f)));
phi_6972_ = _e1186;
if _e842 {
let _e1187 = dwSkyB;
let _e1188 = dwSkyA;
param_192 = -0.04f;
param_193 = 0.6f;
param_194 = _e954;
let _e1189 = dwE_f((&param_192), (&param_193), (&param_194));
let _e1191 = mix(_e1187, _e1188, vec3(_e1189));
let _e1192 = w;
let _e1194 = w[3u];
if _e846 {
let _e1198 = w[3u];
phi_6970_ = _e1198;
} else {
phi_6970_ = 0f;
}
let _e1200 = phi_6970_;
param_195 = 0.1f;
param_196 = 0.6f;
param_197 = (_e954 / _e753);
let _e1206 = dwE_f((&param_195), (&param_196), (&param_197));
let _e1212 = (*p_10)[0u];
param_198 = vec2<f32>((_e1212 * 3f), ((3f / (_e954 + 0.03f)) + (_e785 * 0.2f)));
let _e1219 = dwN_f((&param_198));
if _e846 {
let _e1225 = w[3u];
w[3u] = (_e1225 * _e1036);
}
phi_6972_ = mix(_e1186, (mix((mix(_e1191, (_e1192.xyz / vec3(max(_e1194, 0.001f))), vec3(_e1200)) * 0.9f), (_e1186 * 0.55f), vec3((0.12f + (0.5f * _e1206)))) + ((_e1191 * 0.05f) * _e1219)), vec3((_e841 * 0.92f)));
}
let _e1228 = phi_6972_;
let _e1229 = (*p_10)[0u];
param_199 = vec2<f32>((((_e1229 * 5f) - (_e785 * 0.22f)) - (_e954 * 9f)), (_e954 * 70f));
let _e1237 = dwN_f((&param_199));
let _e1238 = (*p_10)[0u];
param_200 = vec2<f32>(((_e1238 * 2f) - (_e785 * 0.13f)), ((_e954 * 24f) + 7f));
let _e1245 = dwN_f((&param_200));
let _e1247 = dwMid;
let _e1248 = dwHi;
let _e1254 = given.uTexture;
let _e1259 = given.uOwn[3i];
param_201 = 0.27f;
param_202 = 0.02f;
param_203 = _e954;
let _e1264 = dwE_f((&param_201), (&param_202), (&param_203));
param_204 = 0.8f;
param_205 = 0.1f;
let _e1266 = (*p_10)[0u];
param_206 = _e1266;
let _e1267 = dwE_f((&param_204), (&param_205), (&param_206));
phi_6974_ = mix(_e1228, mix(_e1247, _e1248, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((((clamp((((_e1237 * _e1245) - 0.22f) * 2.6f), 0f, 1f) * ((0.16f + (0.7f * _e1254)) + (0.2f * max(_e1259, 0f)))) * _e1264) * _e1267)));
}
let _e1272 = phi_6974_;
phi_6999_ = _e1272;
if !(_e846) {
let _e1274 = w;
let _e1276 = w[3u];
let _e1280 = w[3u];
param_207 = (_e836 - 0.012f);
param_208 = (_e836 + 0.004f);
let _e1283 = (*p_10)[1u];
param_209 = _e1283;
let _e1284 = dwE_f((&param_207), (&param_208), (&param_209));
phi_6999_ = mix(_e1272, (_e1274.xyz / vec3(max(_e1276, 0.001f))), vec3((_e1280 * _e1284)));
}
let _e1289 = phi_6999_;
let _e1290 = (*p_10)[1u];
let _e1293 = ((_e1290 - _e836) / (0.09f * _e833));
phi_7004_ = _e1289;
if (abs((_e1293 - 0.5f)) < 2f) {
let _e1297 = log(_e831);
let _e1300 = (*p_10)[0u];
let _e1310 = vec2<f32>(((mix((_e1297 * -4.5f), (_e1300 * 4.5f), _e826) - (_e1293 * 0.2f)) - (_e785 * 0.012f)), ((_e1293 * 0.8f) - (_e785 * 0.015f)));
param_210 = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e1310) * 1.5f);
param_211 = (_e785 * 0.01f);
let _e1314 = dwHeads_f((&param_210), (&param_211), (&param_212));
let _e1315 = param_212;
v1_ = _e1315;
param_213 = ((_e1310 * 3.8f) + _e1315);
param_214 = 0f;
let _e1318 = dwHeads_f((&param_213), (&param_214), (&param_215));
let _e1319 = param_215;
v2_ = _e1319;
let _e1328 = v1_[1u];
let _e1332 = v2_[1u];
let _e1336 = v1_[0u];
param_216 = 1.2f;
param_217 = 0f;
param_218 = _e1293;
let _e1340 = dwE_f((&param_216), (&param_217), (&param_218));
let _e1344 = dwLo;
let _e1345 = dwMid;
let _e1347 = dwMid;
let _e1348 = dwHi;
let _e1352 = dwSkyB;
let _e1353 = dwMid;
param_219 = 0f;
param_220 = 0.55f;
param_221 = (((0.55f + (1.3f * (_e1314 - 0.4f))) + (0.4f * (_e1318 - 0.5f))) - _e1293);
let _e1361 = dwE_f((&param_219), (&param_220), (&param_221));
param_222 = -0.8f;
param_223 = -0.05f;
param_224 = ((_e1293 + (0.5f * _e1314)) - 0.3f);
let _e1365 = dwE_f((&param_222), (&param_223), (&param_224));
param_225 = 0.05f;
param_226 = 0.3f;
param_227 = _e831;
let _e1368 = dwE_f((&param_225), (&param_226), (&param_227));
phi_7004_ = mix(_e1289, mix(mix(mix(_e1344, _e1345, vec3<f32>(0.25f, 0.25f, 0.25f)), mix(_e1347, _e1348, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((clamp((((0.3f + (0.5f * _e1328)) + (0.18f * _e1332)) - (0.2f * _e1336)), 0f, 1f) * (0.75f + (0.3f * _e1340))))), mix(_e1352, _e1353, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((0.7f * exp((_e831 * -2f))))), vec3((((_e1361 * _e1365) * 0.9f) * _e1368)));
}
let _e1373 = phi_7004_;
let _e1374 = (_e961 * 0.038709678f);
let _e1375 = fract(_e1374);
let _e1376 = dwLo;
let _e1378 = mix(vec3<f32>(0.12f, 0.085f, 0.075f), (_e1376 * 0.6f), vec3<f32>(0.5f, 0.5f, 0.5f));
let _e1380 = max(-(_e840), 0f);
phi_7003_ = _e1373;
if (((_e1380 < 0.7f) && (_e756 > 0.012f)) && (_e954 < 0f)) {
phi_7005_ = _e1373;
phi_7000_ = -1i;
loop {
let _e1387 = phi_7005_;
let _e1389 = phi_7000_;
local_9 = _e1387;
if (_e1389 <= 1i) {
let _e1393 = (3.3f + (0.24f * f32(_e1389)));
let _e1394 = (_e1393 / _e756);
let _e1398 = fract((((_e1394 - 1.3f) * 0.32258067f) - _e1375));
let _e1399 = dwHor;
let _e1404 = ((2.95f - _e753) - ((0.75f * _e1398) * (1f - _e1398)));
let _e1413 = ((_e1404 / _e1393) + ((0.75f * (1f - (2f * _e1398))) / (3.1f * _e756)));
let _e1414 = (*p_10)[1u];
let _e1422 = given.uKeys;
param_228 = ((fract(((_e1398 * 2f) + 0.3f)) - 0.5f) * 7f);
let _e1429 = dwG_f((&param_228));
let _e1433 = dwPx;
let _e1437 = dwPx;
param_229 = ((abs((_e1414 - (_e1399 + (_e1404 / _e1394)))) / sqrt((1f + (_e1413 * _e1413)))) - max((0.011f / _e1394), (_e1433 * 0.55f)));
param_230 = (_e1437 * 1.4f);
let _e1439 = dwIn_f((&param_229), (&param_230));
param_231 = 0.2f;
param_232 = 0.7f;
param_233 = _e1380;
let _e1441 = dwE_f((&param_231), (&param_232), (&param_233));
let _e1449 = dwPx;
local_8 = mix(_e1387, (_e1378 + ((vec3<f32>(0.6f, 0.66f, 0.7f) * _e1422) * _e1429)), vec3(((((_e1439 * 0.75f) * (1f - _e1441)) * exp((_e1394 * -0.03f))) * min(1f, (((0.015f / _e1394) / _e1449) + 0.35f)))));
continue;
} else {
break;
}
continuing {
let _e1814 = local_8;
phi_7005_ = _e1814;
phi_7000_ = (_e1389 + 2i);
}
}
let _e1818 = local_9;
phi_7003_ = _e1818;
}
let _e1458 = phi_7003_;
phi_7013_ = _e1378;
phi_7002_ = _e1458;
phi_7001_ = 11i;
loop {
let _e1460 = phi_7013_;
let _e1462 = phi_7002_;
let _e1464 = phi_7001_;
local_6 = _e1462;
local_7 = _e1462;
local_10 = _e1462;
if (_e1464 >= 0i) {
let _e1466 = f32(_e1464);
let _e1468 = (3.1f * (_e1466 + _e1375));
let _e1469 = (1.3f + _e1468);
let _e1470 = dwHor;
let _e1472 = (_e1470 - (_e753 / _e1469));
let _e1474 = (_e756 - (3.3f / _e1469));
if (abs(_e1474) > ((0.5f + (2.1f * _e1380)) / _e1469)) {
phi_7029_ = _e1460;
phi_7028_ = _e1462;
continue;
}
let _e1481 = (_e1466 - floor(_e1374));
param_234 = ((_e1481 - (floor((_e1481 / 64f)) * 64f)) + 3f);
let _e1487 = hash11_f((&param_234));
let _e1488 = dwPx;
let _e1492 = (*p_10)[1u];
let _e1496 = (*p_10)[1u];
q_3 = (vec2<f32>((_e1474 - (((_e1487 - 0.5f) * 0.05f) * (_e1492 - _e1472))), (_e1496 - _e1472)) * _e1469);
phi_3428_ = _e842;
if _e842 {
let _e1501 = q_3[1u];
phi_3428_ = (_e1501 < 0f);
}
let _e1504 = phi_3428_;
phi_7022_ = 1f;
if _e1504 {
let _e1508 = (*p_10)[0u];
let _e1511 = q_3[1u];
param_235 = vec2<f32>((_e1508 * 5f), ((_e1511 * 9f) + (_e785 * 0.9f)));
let _e1516 = noise_f((&param_235));
let _e1520 = q_3[0u];
q_3[0u] = (_e1520 + ((0.12f * _e841) * (_e1516 - 0.5f)));
let _e1522 = q_3[1u];
let _e1523 = q_3[1u];
q_3[1u] = mix(_e1522, -(_e1523), _e841);
phi_7022_ = (1f - (0.35f * _e841));
}
let _e1527 = phi_7022_;
let _e1529 = q_3[0u];
let _e1532 = q_3[1u];
let _e1533 = vec2<f32>(abs(_e1529), _e1532);
let _e1534 = q_3[1u];
let _e1538 = q_3;
param_236 = _e1538;
param_237 = vec2<f32>(0f, 1.53f);
param_238 = vec2<f32>((0.05f - (0.004f * _e1534)), 1.53f);
let _e1539 = dwBox_f((&param_236), (&param_237), (&param_238));
let _e1540 = q_3;
param_239 = _e1540;
param_240 = vec2<f32>(0f, 2.89f);
param_241 = vec2<f32>(0.31f, 0.03f);
let _e1541 = dwBox_f((&param_239), (&param_240), (&param_241));
param_242 = _e1533;
param_243 = vec2<f32>(0.24f, 2.97f);
param_244 = vec2<f32>(0.022f, 0.06f);
let _e1543 = dwBox_f((&param_242), (&param_243), (&param_244));
param_245 = _e1533;
param_246 = vec2<f32>(0f, 2.57f);
param_247 = vec2<f32>(0.2f, 2.87f);
let _e1544 = dwSeg_f((&param_245), (&param_246), (&param_247));
let _e1547 = min(min(_e1539, _e1541), min(_e1543, (_e1544 - 0.014f)));
phi_7020_ = _e1547;
phi_7016_ = _e1460;
if (_e1380 > 0f) {
let _e1549 = q_3;
let _e1550 = q_3[1u];
let _e1552 = q_3[1u];
let _e1557 = (_e1549 - vec2<f32>(((((0.12f * _e1550) * _e1552) * _e1380) * 0.4f), 0f));
u = _e1557;
v = (_e1557 - vec2<f32>(0.5f, (1.75f + (0.5f * _e1487))));
let _e1564 = vec2((_e1487 * 40f));
param_248 = ((_e1549 * 3.3f) + _e1564);
let _e1566 = noise_f((&param_248));
let _e1567 = q_3;
param_249 = (((_e1567 * 3.3f) + vec2<f32>(9f, 9f)) + _e1564);
let _e1571 = noise_f((&param_249));
let _e1575 = q_3;
let _e1578 = vec2((_e1487 * 9f));
param_250 = ((_e1575 * 9f) + _e1578);
let _e1580 = noise_f((&param_250));
let _e1581 = q_3;
param_251 = ((_e1581 * 9f) + vec2<f32>(30f, 30f));
let _e1584 = noise_f((&param_251));
let _e1589 = v;
let _e1590 = (_e1589 + (((vec2<f32>(_e1566, _e1571) - vec2<f32>(0.5f, 0.5f)) * 0.34f) + ((vec2<f32>(_e1580, _e1584) - vec2<f32>(0.5f, 0.5f)) * 0.2f)));
v = _e1590;
let _e1596 = u[1u];
param_252 = _e1557;
param_253 = vec2<f32>(0f, 0.9f);
param_254 = vec2<f32>((0.08f - (0.02f * _e1596)), 0.95f);
let _e1600 = dwBox_f((&param_252), (&param_253), (&param_254));
param_255 = 0f;
param_256 = 0.6f;
param_257 = _e1380;
let _e1602 = dwE_f((&param_255), (&param_256), (&param_257));
let _e1605 = v[0u];
let _e1608 = v[1u];
let _e1610 = q_3;
param_258 = ((_e1610 * 8f) + _e1578);
let _e1613 = dwN_f((&param_258));
param_259 = -0.35f;
param_260 = 0.55f;
param_261 = (((_e1605 * 0.7f) + _e1608) + (0.4f * _e1613));
let _e1616 = dwE_f((&param_259), (&param_260), (&param_261));
let _e1620 = dwSun;
let _e1623 = dwLo;
let _e1627 = dwSun;
let _e1629 = v[1u];
let _e1630 = q_3;
param_262 = ((_e1630 * 11f) + _e1578);
let _e1633 = dwN_f((&param_262));
param_263 = -0.1f;
param_264 = 0.5f;
param_265 = (_e1629 + (0.3f * (_e1633 - 0.5f)));
let _e1637 = dwE_f((&param_263), (&param_264), (&param_265));
let _e1640 = q_3[1u];
phi_7020_ = mix(_e1547, min(_e1600, (length((_e1590 * vec2<f32>(0.66f, 1.12f))) - (0.7f * _e1380))), _e1602);
phi_7016_ = mix(_e1460, ((((vec3<f32>(0.16f, 0.17f, 0.08f) * (0.5f + (1.5f * _e1616))) * mix(_e1620, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.2f, 0.2f))) + (_e1623 * 0.12f)) + ((_e1627 * (0.5f * _e745)) * _e1637)), vec3(((_e1380 * step(0.5f, _e1640)) * 0.9f)));
}
let _e1647 = phi_7020_;
let _e1649 = phi_7016_;
let _e1650 = dwSun;
param_266 = 0.01f;
param_267 = 0.05f;
let _e1652 = q_3[0u];
param_268 = _e1652;
let _e1653 = dwE_f((&param_266), (&param_267), (&param_268));
param_269 = 6.5f;
param_270 = 3f;
param_271 = _e1469;
let _e1654 = dwE_f((&param_269), (&param_270), (&param_271));
let _e1661 = dwLo;
let _e1662 = dwMid;
param_272 = _e1647;
param_273 = ((_e1488 * _e1469) * 1.2f);
let _e1671 = dwIn_f((&param_272), (&param_273));
param_274 = 36f;
param_275 = 24f;
param_276 = _e1469;
let _e1672 = dwE_f((&param_274), (&param_275), (&param_276));
phi_7029_ = _e1649;
phi_7028_ = mix(_e1462, mix(mix(_e1649, (vec3<f32>(0.5f, 0.36f, 0.24f) * _e1650), vec3((((_e1653 * _e1654) * 0.75f) * (1f - _e1380)))), mix(_e1661, _e1662, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((1f - exp(((-1.3f - _e1468) * 0.022f))))), vec3(((_e1671 * _e1672) * _e1527)));
continue;
} else {
break;
}
continuing {
let _e1678 = phi_7029_;
let _e1680 = phi_7028_;
phi_7013_ = _e1678;
phi_7002_ = _e1680;
phi_7001_ = (_e1464 - 1i);
}
}
let _e1682 = max(_e1380, _e841);
let _e1832 = local_10;
phi_7009_ = _e1832;
if (_e1682 < 0.6f) {
let _e1687 = local_6;
param_277 = _e1687;
let _e1688 = (*p_10);
param_278 = _e1688;
param_279 = _e753;
param_280 = (9f + (0.7f * _e922));
let _e1689 = dwVan_f((&param_277), (&param_278), (&param_279), (&param_280));
param_281 = 0.1f;
param_282 = 0.6f;
param_283 = _e1682;
let _e1690 = dwE_f((&param_281), (&param_282), (&param_283));
let _e1693 = local_7;
phi_7009_ = mix(_e1689, _e1693, vec3(_e1690));
}
let _e1696 = phi_7009_;
let _e1697 = (*p_10)[1u];
let _e1698 = (_e1697 + 0.53f);
let _e1699 = (_e1698 < 0.17f);
phi_3809_ = _e1699;
if _e1699 {
phi_3809_ = (_e841 < 0.8f);
}
let _e1702 = phi_3809_;
phi_7007_ = _e1696;
if _e1702 {
let _e1703 = (*p_10)[0u];
let _e1705 = (*p_10)[0u];
let _e1713 = (*p_10)[0u];
param_284 = ((_e1713 - _e959) * 3.3333333f);
let _e1716 = dwG_f((&param_284));
let _e1721 = (_e1703 - ((((0.4f + (0.4f * sin(((_e785 * 0.5f) + (_e1705 * 4f))))) + (((16f * _e956) * _e957) * _e1716)) * _e1698) * _e1698));
phi_7010_ = _e1696;
phi_7006_ = -1i;
loop {
let _e1725 = phi_7010_;
let _e1727 = phi_7006_;
local_12 = _e1725;
if (_e1727 <= 1i) {
let _e1730 = (floor((_e1721 * 84f)) + f32(_e1727));
param_285 = _e1730;
let _e1731 = hash11_f((&param_285));
let _e1733 = fract((_e1731 * 57.31f));
param_286 = vec2<f32>((_e1730 * 0.035f), 1f);
let _e1739 = noise_f((&param_286));
let _e1742 = ((0.14f * (0.35f + (0.65f * _e1733))) * (0.55f + (0.6f * _e1739)));
let _e1744 = clamp((_e1698 / _e1742), 0f, 1f);
let _e1764 = dwPx;
param_287 = (abs(((_e1721 - (((_e1730 + 0.5f) + ((_e1731 - 0.5f) * 0.8f)) * 0.011904762f)) - ((((_e1733 - 0.5f) * 0.05f) * _e1744) * _e1744))) - ((0.0027f * (1f - (_e1744 * _e1744))) * (0.7f + (0.5f * _e1731))));
param_288 = (_e1764 * 1.3f);
let _e1766 = dwIn_f((&param_287), (&param_288));
param_289 = _e1742;
param_290 = (_e1742 * 0.93f);
param_291 = _e1698;
let _e1768 = dwE_f((&param_289), (&param_290), (&param_291));
param_292 = 0.05f;
param_293 = 0.3f;
let _e1772 = (*p_10)[0u];
param_294 = _e1772;
let _e1773 = dwE_f((&param_292), (&param_293), (&param_294));
let _e1779 = dwSun;
let _e1780 = (((mix(vec3<f32>(0.6f, 0.45f, 0.25f), vec3<f32>(0.98f, 0.86f, 0.55f), vec3(_e1733)) * mix(0.38f, 1f, _e1773)) * (0.55f + (0.45f * _e1744))) * _e1779);
param_295 = 0.5f;
param_296 = 0.9f;
param_297 = _e738;
let _e1788 = dwE_f((&param_295), (&param_296), (&param_297));
param_298 = 0.2f;
param_299 = 0.8f;
param_300 = _e841;
let _e1791 = dwE_f((&param_298), (&param_299), (&param_300));
local_11 = mix(_e1725, mix(mix(_e1780, (_e1780 * vec3<f32>(0.62f, 0.85f, 0.5f)), vec3(_e747)), ((_e1780 * 0.6f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(_e745)), vec3((((_e1766 * _e1768) * (1f - _e1788)) * (1f - _e1791))));
continue;
} else {
break;
}
continuing {
let _e1836 = local_11;
phi_7010_ = _e1836;
phi_7006_ = (_e1727 + 1i);
}
}
let _e1840 = local_12;
phi_7007_ = _e1840;
}
let _e1798 = phi_7007_;
return _e1798;
}
fn dwGrit_f(p_11: ptr<function, vec2<f32>>, sc: ptr<function, vec2<f32>>, sp: ptr<function, f32>, len: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var g: vec2<f32>;
var param_301: f32;
var h_2: vec2<f32>;
var param_302: vec2<f32>;
var f_2: vec2<f32>;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
let _e577 = (*p_11);
let _e578 = (*sc);
g = (_e577 * _e578);
let _e581 = g[1u];
let _e582 = floor(_e581);
let _e583 = (*seed);
param_301 = (_e582 + _e583);
let _e585 = hash11_f((&param_301));
let _e587 = given.uTime;
let _e588 = (*sp);
let _e596 = g[0u];
g[0u] = (_e596 - (((_e587 * _e588) * (0.7f + (0.6f * _e585))) - (_e585 * 37f)));
let _e598 = g[0u];
let _e600 = (*seed);
param_302 = vec2<f32>(floor(_e598), (_e582 + _e600));
let _e603 = dwPair_f((&param_302));
h_2 = _e603;
let _e604 = g;
f_2 = fract(_e604);
let _e607 = f_2[0u];
let _e610 = (*len);
let _e612 = h_2[0u];
param_303 = 1f;
param_304 = 0f;
param_305 = (abs((_e607 - 0.5f)) / (_e610 * (0.3f + (0.7f * _e612))));
let _e617 = dwE_f((&param_303), (&param_304), (&param_305));
let _e619 = f_2[1u];
let _e622 = h_2[1u];
param_306 = (((_e619 - 0.3f) - (0.4f * _e622)) * 6f);
let _e626 = dwG_f((&param_306));
let _e628 = h_2[0u];
let _e630 = h_2[1u];
param_307 = 0.45f;
param_308 = 0.9f;
param_309 = fract(((_e628 * 7.7f) + (_e630 * 3.3f)));
let _e634 = dwE_f((&param_307), (&param_308), (&param_309));
return ((_e617 * _e626) * _e634);
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e561 = (*a_2);
let _e562 = cos(_e561);
let _e563 = (*a_2);
let _e564 = sin(_e563);
return mat2x2<f32>(vec2<f32>(_e562, -(_e564)), vec2<f32>(_e564, _e562));
}
fn dwHour_f(c_8: ptr<function, vec3<f32>>, eve: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e563 = (*c_8);
let _e564 = (*c_8);
let _e565 = (*eve);
let _e569 = given.uOwn[0i];
let _e574 = (*c_8);
let _e576 = (*night);
return mix(mix(_e563, (_e564 * _e565), vec3(max(-(_e569), 0f))), (_e576 * dot(_e574, vec3<f32>(0.3f, 0.59f, 0.11f))), vec3(max(_e569, 0f)));
}
fn dwB_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: vec2<f32>;
var param_314: vec2<f32>;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: vec2<f32>;
var param_322: vec3<f32>;
var param_323: vec3<f32>;
var param_324: vec3<f32>;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var pm_1: vec4<f32>;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var q_4: vec2<f32>;
var u_1: vec2<f32>;
var param_332: vec2<f32>;
var param_333: vec2<f32>;
var param_334: vec2<f32>;
var param_335: vec2<f32>;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: vec2<f32>;
var param_339: vec2<f32>;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: vec2<f32>;
var param_343: vec2<f32>;
var param_344: vec2<f32>;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var u_2: vec2<f32>;
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var param_349: vec2<f32>;
var param_350: vec2<f32>;
var param_351: vec2<f32>;
var param_352: vec2<f32>;
var param_353: vec2<f32>;
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: vec2<f32>;
var param_357: vec2<f32>;
var param_358: vec2<f32>;
var param_359: vec2<f32>;
var param_360: vec2<f32>;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var u_3: vec2<f32>;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: vec2<f32>;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var u_4: vec2<f32>;
var param_385: vec2<f32>;
var param_386: vec2<f32>;
var param_387: vec2<f32>;
var param_388: vec2<f32>;
var param_389: vec2<f32>;
var param_390: vec2<f32>;
var v_1: vec2<f32>;
var m: vec2<f32>;
var param_391: vec2<f32>;
var param_392: vec2<f32>;
var param_393: vec2<f32>;
var param_394: vec2<f32>;
var param_395: vec2<f32>;
var param_396: vec2<f32>;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: vec2<f32>;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: vec2<f32>;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: vec2<f32>;
var param_411: vec2<f32>;
var param_412: f32;
var param_413: vec2<f32>;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: vec2<f32>;
var param_418: vec2<f32>;
var param_419: vec2<f32>;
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
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: vec2<f32>;
var param_439: f32;
var param_440: vec2<f32>;
var bo_1: vec2<f32>;
var param_441: vec2<f32>;
var param_442: vec2<f32>;
var param_443: f32;
var param_444: f32;
var param_445: vec2<f32>;
var param_446: vec2<f32>;
var v_2: vec2<f32>;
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
var param_458: vec2<f32>;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var gp: vec2<f32>;
var param_462: f32;
var param_463: vec2<f32>;
var param_464: vec2<f32>;
var param_465: vec2<f32>;
var param_466: vec2<f32>;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: vec2<f32>;
var param_471: vec2<f32>;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: vec2<f32>;
var param_476: vec2<f32>;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var phi_4114_: bool;
var phi_7031_: vec3<f32>;
var phi_7030_: i32;
var phi_4462_: bool;
var phi_7149_: f32;
var phi_7148_: f32;
var phi_7076_: f32;
var phi_4553_: bool;
var phi_7042_: f32;
var phi_7151_: f32;
var phi_7146_: f32;
var phi_7074_: f32;
var phi_4701_: bool;
var phi_7067_: vec3<f32>;
var phi_7047_: i32;
var phi_7058_: vec3<f32>;
var phi_4977_: bool;
var phi_7170_: f32;
var phi_7169_: f32;
var phi_7168_: f32;
var phi_7153_: f32;
var phi_7051_: i32;
var phi_7142_: f32;
var phi_7070_: f32;
var phi_5108_: bool;
var phi_7108_: vec3<f32>;
var phi_5151_: bool;
var phi_5261_: bool;
var phi_7085_: f32;
var phi_7086_: f32;
var phi_7087_: f32;
var phi_7088_: f32;
var phi_7089_: f32;
var phi_7157_: f32;
var phi_7156_: f32;
var phi_7110_: vec3<f32>;
var phi_7096_: i32;
var phi_7118_: f32;
var phi_7154_: f32;
var phi_7117_: f32;
var phi_7105_: vec3<f32>;
var phi_7160_: vec3<f32>;
var phi_7138_: f32;
var phi_7133_: f32;
var phi_5528_: bool;
var phi_7161_: f32;
var phi_7164_: vec3<f32>;
var phi_7166_: vec3<f32>;
var local_13: vec3<f32>;
var phi_7032_: vec3<f32>;
var phi_7035_: f32;
var phi_7033_: i32;
var local_14: f32;
var phi_7037_: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: vec3<f32>;
var local_25: f32;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
var local_28: f32;
let _e744 = given.uOwn[4i];
let _e745 = (0.06f * _e744);
let _e746 = (-0.31f + _e745);
let _e749 = given.uOwn[6i];
let _e750 = max(_e749, 0f);
param_310 = (_e745 + -0.306f);
param_311 = (_e745 + -0.314f);
let _e754 = (*p_12)[1u];
param_312 = _e754;
let _e755 = dwE_f((&param_310), (&param_311), (&param_312));
let _e756 = (_e750 * _e755);
let _e757 = (_e750 > 0f);
phi_4114_ = _e757;
if _e757 {
let _e758 = (*p_12)[1u];
phi_4114_ = (_e758 < _e746);
}
let _e761 = phi_4114_;
if _e761 {
let _e762 = (*p_12)[1u];
let _e763 = (_e746 - _e762);
(*p_12)[1u] = (_e746 + (_e763 * (1f - (0.1f * _e750))));
let _e772 = (*p_12)[0u];
let _e775 = given.uTime;
param_313 = vec2<f32>(((_e772 * 6f) + (_e775 * 0.04f)), ((1.8f / (_e763 + 0.03f)) + (_e775 * 0.15f)));
let _e783 = noise_f((&param_313));
let _e786 = (*p_12)[0u];
(*p_12)[0u] = (_e786 + ((_e750 * (0.004f + (_e763 * 0.1f))) * (_e783 - 0.5f)));
}
let _e790 = given.uOwn[2i];
let _e793 = given.uSpace;
let _e797 = exp(((0.8f * _e790) + (0.4f * (0.5f - _e793))));
let _e801 = exp((select(0.55f, 0.4f, (_e744 > 0f)) * _e744));
let _e804 = given.uOwn[5i];
let _e806 = exp((0.95f * _e804));
let _e808 = given.uTime;
let _e811 = given.uTravel;
let _e813 = ((_e808 * 0.011f) + (_e811 * 0.008f));
let _e814 = dwHi;
let _e815 = dwMid;
let _e817 = (mix(_e814, _e815, vec3<f32>(0.12f, 0.12f, 0.12f)) * vec3<f32>(1f, 1.02f, 0.88f));
let _e818 = dwMid;
let _e819 = (_e818 * 1.13f);
let _e820 = dwLo;
let _e821 = dwMid;
let _e823 = (mix(_e820, _e821, vec3<f32>(0.38f, 0.38f, 0.38f)) * vec3<f32>(1f, 0.8f, 0.68f));
let _e824 = (*p_12);
param_314 = ((_e824 * vec2<f32>(1.3f, 2.2f)) + vec2<f32>((_e813 * -2f), _e813));
let _e830 = noise_f((&param_314));
let _e831 = (_e830 - 0.5f);
let _e832 = (*p_12)[1u];
let _e837 = given.uLevel;
let _e839 = (((_e832 + (0.16f * _e831)) + 0.5f) + (0.06f * _e837));
param_315 = 0f;
param_316 = 0.48f;
param_317 = _e839;
let _e840 = dwE_f((&param_315), (&param_316), (&param_317));
param_318 = 0.4f;
param_319 = 1.02f;
param_320 = _e839;
let _e843 = dwE_f((&param_318), (&param_319), (&param_320));
let _e846 = (0.03f * _e806);
let _e847 = (*p_12);
let _e856 = given.uOwn[7i];
let _e858 = max(-(_e856), 0f);
let _e863 = length((_e847 - vec2<f32>(-0.25f, (((-0.03f - (0.04f * _e804)) + (0.2f * max(-(_e804), 0f))) + (0.4f * _e858)))));
let _e864 = (*p_12);
param_321 = ((_e864 * 3.1f) + vec2<f32>((_e813 * -5f), 2f));
let _e869 = noise_f((&param_321));
let _e871 = (0.62f + (0.55f * _e869));
param_322 = vec3<f32>(0.8f, 0.91f, 0.96f);
param_323 = vec3<f32>(1.2f, 0.93f, 0.75f);
param_324 = vec3<f32>(0.9f, 0.98f, 1.1f);
let _e872 = dwHour_f((&param_322), (&param_323), (&param_324));
let _e875 = given.uOwn[1i];
let _e879 = (_e872 * (1f - (0.22f * max(_e875, 0f))));
let _e891 = given.uPhrase;
let _e895 = given.uMic;
let _e899 = (0.2f * _e797);
let _e906 = dwPx;
param_325 = (_e846 + 0.004f);
param_326 = ((_e846 - 0.004f) - _e906);
param_327 = _e863;
let _e908 = dwE_f((&param_325), (&param_326), (&param_327));
let _e915 = mix(mix(mix(mix(_e823, _e819, vec3(_e840)), _e817, vec3(_e843)), _e879, vec3((((((0.3f * exp(((_e863 * -7f) / _e806))) + (0.22f * exp((_e863 * -2.2f)))) * _e871) * ((0.75f + (0.4f * _e891)) + (0.6f * _e895))) * (1.2f - _e899)))), _e879, vec3((_e908 * clamp((((1.35f * _e871) + 0.05f) - _e899), 0f, 1f))));
let _e917 = (*p_12)[0u];
let _e921 = (*p_12)[1u];
param_328 = vec2<f32>(clamp(((_e917 * 0.52f) + 0.5f), 0f, 1f), clamp((0.5f - _e921), 0f, 1f));
let _e925 = piece_f((&param_328));
let _e926 = (*p_12)[0u];
param_329 = 0.95f;
param_330 = 0.8f;
param_331 = abs(_e926);
let _e928 = dwE_f((&param_329), (&param_330), (&param_331));
let _e929 = (_e925 * _e928);
pm_1 = _e929;
let _e930 = _e929.xyz;
let _e937 = pm_1[3u];
let _e939 = dwGl;
let _e943 = (*p_12);
let _e945 = ((_e943 - vec2<f32>(0.06f, -0.3f)) * _e801);
let _e946 = (_e945 + vec2<f32>(0.06f, -0.3f));
q_4 = _e946;
let _e947 = dwPx;
let _e948 = (_e947 * _e801);
let _e950 = ((_e823 * 0.24f) + vec3<f32>(0.018f, 0.009f, 0.009f));
phi_7031_ = mix(_e915, ((_e915 * (vec3<f32>(0.8f, 0.8f, 0.8f) + (_e930 * 0.6f))) + (_e930 * 0.08f)), vec3((min(_e937, 1f) * _e939)));
phi_7030_ = 0i;
loop {
let _e952 = phi_7031_;
let _e954 = phi_7030_;
local_13 = _e952;
local_27 = _e952;
if (_e954 < 5i) {
let _e956 = f32(_e954);
phi_7148_ = 9f;
phi_7076_ = 1f;
if (_e954 == 1i) {
u_1 = (_e945 + vec2<f32>(0.02f, -0.15f));
let _e964 = u_1[0u];
let _e966 = (abs(_e964) < 0.2f);
phi_4462_ = _e966;
if _e966 {
phi_4462_ = (max(-(_e749), 0f) < 0.8f);
}
let _e971 = phi_4462_;
phi_7149_ = 9f;
if _e971 {
let _e972 = u_1[0u];
u_1[0u] = abs(_e972);
let _e974 = u_1;
param_332 = _e974;
param_333 = vec2<f32>(0f, 0.18f);
param_334 = vec2<f32>(0.077f, 0.068f);
let _e975 = dwBox_f((&param_332), (&param_333), (&param_334));
let _e977 = u_1[1u];
let _e979 = u_1[0u];
let _e982 = u_1[1u];
let _e986 = u_1;
param_335 = _e986;
param_336 = vec2<f32>(0.056f, 0.12f);
param_337 = vec2<f32>(0.09f, -0.18f);
let _e987 = dwSeg_f((&param_335), (&param_336), (&param_337));
let _e990 = u_1;
param_338 = _e990;
param_339 = vec2<f32>(0f, -0.035f);
param_340 = vec2<f32>(0.075f, 0.003f);
let _e991 = dwBox_f((&param_338), (&param_339), (&param_340));
let _e992 = u_1;
param_341 = _e992;
param_342 = vec2<f32>(0f, 0f);
param_343 = vec2<f32>(0.006f, 0.13f);
let _e993 = dwBox_f((&param_341), (&param_342), (&param_343));
let _e996 = u_1[1u];
let _e1000 = u_1[0u];
param_344 = vec2<f32>((abs((_e996 - 0.035f)) - 0.07f), _e1000);
param_345 = vec2<f32>(-0.07f, 0f);
param_346 = vec2<f32>(0f, 0.068f);
let _e1002 = dwSeg_f((&param_344), (&param_345), (&param_346));
phi_7149_ = min(min(min(min(_e975, max(((_e977 - 0.335f) + (0.75f * _e979)), (0.243f - _e982))), (_e987 - 0.0055f)), min(_e991, _e993)), (abs(_e1002) - 0.0025f));
}
let _e1007 = phi_7149_;
phi_7148_ = _e1007;
phi_7076_ = (exp((-1.6f * _e797)) * (1f - _e858));
}
let _e1009 = phi_7148_;
let _e1011 = phi_7076_;
let _e1012 = (_e954 == 2i);
let _e1013 = (_e954 == 3i);
let _e1014 = (_e1012 || _e1013);
phi_4553_ = _e1014;
if _e1014 {
phi_4553_ = (max(-(_e749), 0f) < 0.8f);
}
let _e1019 = phi_4553_;
phi_7146_ = _e1009;
phi_7074_ = _e1011;
if _e1019 {
let _e1020 = select(0.62f, 1f, _e1013);
u_2 = ((_e946 - select(vec2<f32>(-0.13f, -0.2f), vec2<f32>(-0.58f, -0.27f), vec2(_e1013))) / vec2(_e1020));
let _e1031 = u_2[1u];
let _e1034 = u_2[0u];
u_2[0u] = (_e1034 - (select(-0.02f, 0.03f, _e1013) * _e1031));
let _e1036 = u_2[0u];
let _e1038 = u_2[1u];
let _e1039 = vec2<f32>(abs(_e1036), _e1038);
let _e1040 = u_2[1u];
let _e1044 = u_2;
param_347 = _e1044;
param_348 = vec2<f32>(0f, 0.2f);
param_349 = vec2<f32>((0.0105f - (0.004f * _e1040)), 0.42f);
let _e1045 = dwBox_f((&param_347), (&param_348), (&param_349));
let _e1046 = u_2;
param_350 = _e1046;
param_351 = vec2<f32>(0f, 0.55f);
param_352 = vec2<f32>(0.075f, 0.007f);
let _e1047 = dwBox_f((&param_350), (&param_351), (&param_352));
param_353 = _e1039;
param_354 = vec2<f32>(0.06f, 0.567f);
param_355 = vec2<f32>(0.005f, 0.014f);
let _e1049 = dwBox_f((&param_353), (&param_354), (&param_355));
param_356 = _e1039;
param_357 = vec2<f32>(0f, 0.48f);
param_358 = vec2<f32>(0.05f, 0.545f);
let _e1050 = dwSeg_f((&param_356), (&param_357), (&param_358));
let _e1054 = (_e1020 * min(min(_e1045, _e1047), min(_e1049, (_e1050 - 0.003f))));
phi_7151_ = _e1054;
if _e1013 {
let _e1056 = q_4[0u];
let _e1057 = (_e1056 + 0.58f);
let _e1058 = (_e1057 * 2.2222223f);
if (_e1058 < 0f) {
let _e1060 = (_e1057 * 0.26666668f);
phi_7042_ = ((0.283f + (_e1060 * _e1058)) - _e1060);
} else {
phi_7042_ = (mix(0.283f, 0.146f, _e1058) - ((_e1057 * 0.22222224f) * (1f - _e1058)));
}
let _e1070 = phi_7042_;
let _e1072 = q_4[1u];
phi_7151_ = min(_e1054, max((abs((_e1072 - _e1070)) - max(0.0015f, (_e948 * 0.4f))), (_e1058 - 1f)));
}
let _e1082 = phi_7151_;
phi_7146_ = _e1082;
phi_7074_ = exp((select(-1.15f, -0.62f, _e1013) * _e797));
}
let _e1084 = phi_7146_;
let _e1086 = phi_7074_;
phi_4701_ = _e1012;
if _e1012 {
phi_4701_ = (max(_e856, 0f) > 0f);
}
let _e1090 = phi_4701_;
phi_7058_ = _e952;
if _e1090 {
phi_7067_ = _e952;
phi_7047_ = 0i;
loop {
let _e1092 = phi_7067_;
let _e1094 = phi_7047_;
local_17 = _e1092;
if (_e1094 < 4i) {
let _e1096 = f32(_e1094);
let _e1101 = (0.55f + (0.3f * fract(((_e1096 * 0.618f) + 0.2f))));
let _e1102 = (*p_12)[1u];
let _e1105 = ((_e1102 + 0.34f) - (0.05f * _e1096));
let _e1108 = (_e1096 * 5f);
let _e1132 = (((((-0.62f + (0.46f * _e1096)) + (0.09f * sin(_e1108))) + (0.07f * sin((((_e1105 * 4f) + (_e808 * 0.13f)) + (_e1096 * 1.7f))))) + (0.03f * sin((((_e1105 * 11f) - (_e808 * 0.21f)) + _e1096)))) + (0.04f * sin(((_e808 * 0.037f) + (_e1096 * 3f)))));
let _e1135 = max(_e1105, 0f);
let _e1141 = given.uLow;
let _e1145 = (*p_12)[0u];
let _e1148 = ((_e1145 - _e1132) / max(((_e1101 * ((0.018f + (0.05f * _e1105)) + ((0.28f * _e1135) * _e1135))) * (1f + (0.12f * _e1141))), 0.004f));
param_359 = vec2<f32>((((asin(clamp(_e1148, -1f, 1f)) * 1.6f) + ((_e1105 * 9f) / _e1101)) - ((_e808 * 0.5f) * (0.6f + (0.3f * _e1101)))), (((_e1105 * 5f) - (_e808 * 0.06f)) + (_e1096 * 7f)));
let _e1166 = dwN_f((&param_359));
param_360 = vec2<f32>((((_e1148 * 3f) + (_e1105 * 23f)) - (_e808 * 0.9f)), ((_e1105 * 17f) + _e1108));
let _e1175 = dwN_f((&param_360));
let _e1178 = ((_e1166 + (0.5f * _e1175)) - 0.75f);
param_361 = 1.25f;
param_362 = 0.55f;
param_363 = (abs(_e1148) + (0.3f * _e1178));
let _e1182 = dwE_f((&param_361), (&param_362), (&param_363));
param_364 = -0.02f;
param_365 = 0.05f;
param_366 = _e1105;
let _e1183 = dwE_f((&param_364), (&param_365), (&param_366));
param_367 = 1.1f;
param_368 = 0.5f;
param_369 = (_e1105 + (0.25f * _e1178));
let _e1187 = dwE_f((&param_367), (&param_368), (&param_369));
let _e1189 = (*p_12)[0u];
param_370 = length((vec2<f32>((_e1189 - _e1132), (_e1105 + 0.01f)) / vec2<f32>((0.13f * _e1101), 0.04f)));
let _e1197 = dwG_f((&param_370));
let _e1199 = -(_e1148);
param_371 = -1f;
param_372 = 0.6f;
param_373 = (_e1199 + _e1178);
let _e1201 = dwE_f((&param_371), (&param_372), (&param_373));
param_374 = 0.1f;
param_375 = 1.1f;
param_376 = (_e1199 + (1.2f * _e1178));
let _e1206 = dwE_f((&param_374), (&param_375), (&param_376));
let _e1209 = mix(mix((_e823 * 0.8f), _e819, vec3(_e1201)), _e817, vec3((0.75f * _e1206)));
let _e1211 = dwLv[_e1094];
let _e1214 = given.uKind[_e1094];
let _e1218 = dwGl;
local_16 = mix(_e1092, mix(_e1209, (_e1209 * (vec3<f32>(0.65f, 0.65f, 0.65f) + (_e1214 * 0.75f))), vec3((_e1211 * _e1218))), vec3(((max(_e856, 0f) * max((((_e1182 * _e1183) * _e1187) * (0.55f + (0.4f * _e1101))), (0.5f * _e1197))) * exp((-0.25f * _e797)))));
continue;
} else {
break;
}
continuing {
let _e2020 = local_16;
phi_7067_ = _e2020;
phi_7047_ = (_e1094 + 1i);
}
}
let _e2024 = local_17;
phi_7058_ = _e2024;
}
let _e1236 = phi_7058_;
let _e1237 = (_e954 == 4i);
phi_4977_ = _e1237;
if _e1237 {
phi_4977_ = (max(-(_e749), 0f) > 0f);
}
let _e1242 = phi_4977_;
phi_7142_ = _e1084;
phi_7070_ = _e1086;
if _e1242 {
u_3 = (_e945 + vec2<f32>(-0.24000001f, 0.119999975f));
let _e1247 = max(-(_e749), 0f);
param_377 = 0.05f;
param_378 = 0.4f;
param_379 = _e1247;
let _e1248 = dwE_f((&param_377), (&param_378), (&param_379));
let _e1251 = u_3[1u];
let _e1253 = u_3[1u];
let _e1255 = u_3[1u];
let _e1261 = u_3[0u];
u_3[0u] = (_e1261 - (((0.35f * _e1251) * _e1253) + (0.03f * sin((_e1255 * 9f)))));
phi_7170_ = 1f;
phi_7169_ = 0.02f;
phi_7168_ = (0.2f * (0.5f + (0.5f * _e1247)));
phi_7153_ = _e1084;
phi_7051_ = 0i;
loop {
let _e1267 = phi_7170_;
let _e1269 = phi_7169_;
let _e1271 = phi_7168_;
let _e1273 = phi_7153_;
let _e1275 = phi_7051_;
local_22 = _e1273;
if (_e1275 < 8i) {
let _e1277 = u_3[1u];
let _e1279 = clamp((_e1277 / _e1271), 0f, 1f);
let _e1280 = u_3;
let _e1292 = u_3[1u];
u_3[1u] = (_e1292 - (_e1271 * 0.96f));
let _e1294 = u_3[0u];
let _e1296 = select(1f, -1f, (_e1294 < 0f));
let _e1297 = u_3[0u];
u_3[0u] = abs(_e1297);
param_380 = -(((0.42f + (0.16f * sin((f32(_e1275) * 2.3f)))) - (0.2f * _e1296)));
let _e1307 = rot_f((&param_380));
let _e1308 = u_3;
let _e1311 = (1.3f - (0.17f * _e1296));
u_3 = ((_e1307 * _e1308) * _e1311);
local_18 = (_e1267 * _e1311);
local_19 = (_e1269 * 0.98f);
local_20 = (_e1271 * 1.02f);
local_21 = min(_e1273, ((length((_e1280 - vec2<f32>(0f, (_e1279 * _e1271)))) - (_e1269 * (1f - (0.36f * _e1279)))) / _e1267));
continue;
} else {
break;
}
continuing {
let _e2028 = local_18;
phi_7170_ = _e2028;
let _e2031 = local_19;
phi_7169_ = _e2031;
let _e2034 = local_20;
phi_7168_ = _e2034;
let _e2037 = local_21;
phi_7153_ = _e2037;
phi_7051_ = (_e1275 + 1i);
}
}
let _e2041 = local_22;
phi_7142_ = _e2041;
phi_7070_ = (exp((-0.2f * _e797)) * _e1248);
}
let _e1318 = phi_7142_;
let _e1320 = phi_7070_;
phi_5108_ = _e1237;
if _e1237 {
phi_5108_ = (max(-(_e749), 0f) >= 0.8f);
}
let _e1325 = phi_5108_;
phi_7108_ = _e1236;
if _e1325 {
let _e1326 = (*p_12)[0u];
param_381 = vec2<f32>((_e1326 * 2.3f), 4f);
let _e1329 = noise_f((&param_381));
let _e1331 = (0.035f * (_e1329 - 0.5f));
param_382 = (_e1331 + -0.3f);
param_383 = (_e1331 + -0.52f);
let _e1336 = q_4[1u];
param_384 = _e1336;
let _e1337 = dwE_f((&param_382), (&param_383), (&param_384));
phi_7108_ = mix(_e1236, (_e823 * 0.55f), vec3(((0.6f * _e1320) * _e1337)));
}
let _e1344 = phi_7108_;
phi_5151_ = _e1237;
if _e1237 {
phi_5151_ = (max(-(_e749), 0f) < 0.8f);
}
let _e1349 = phi_5151_;
phi_7160_ = _e1344;
phi_7138_ = _e1318;
phi_7133_ = _e1320;
if _e1349 {
let _e1350 = (_e945 + vec2<f32>(-0.099999994f, 0.030000001f));
u_4 = _e1350;
let _e1352 = exp((-0.2f * _e797));
let _e1354 = u_4[1u];
param_385 = (_e1350 - vec2<f32>((0.02f * _e1354), 0f));
param_386 = vec2<f32>(-0.02f, -0.02f);
param_387 = vec2<f32>(0.0135f, 0.22f);
let _e1358 = dwBox_f((&param_385), (&param_386), (&param_387));
let _e1359 = u_4[1u];
param_388 = (_e1350 + vec2<f32>((0.05f * _e1359), 0f));
param_389 = vec2<f32>(0.47f, -0.03f);
param_390 = vec2<f32>(0.0145f, 0.23f);
let _e1363 = dwBox_f((&param_388), (&param_389), (&param_390));
let _e1366 = u_4[0u];
let _e1367 = u_4[1u];
let _e1368 = u_4[0u];
v_1 = vec2<f32>(_e1366, (_e1367 + (0.03f * _e1368)));
let _e1372 = u_4[0u];
let _e1376 = v_1[1u];
let _e1377 = vec2<f32>(abs((_e1372 - 0.215f)), _e1376);
m = _e1377;
let _e1378 = v_1[1u];
let _e1379 = (_e1378 + 0.1f);
let _e1389 = m[0u];
param_391 = _e1377;
param_392 = vec2<f32>(0.21f, 0.016f);
param_393 = vec2<f32>(0.007f, 0.13f);
let _e1392 = dwBox_f((&param_391), (&param_392), (&param_393));
param_394 = _e1377;
param_395 = vec2<f32>(0.205f, -0.09f);
param_396 = vec2<f32>(0f, 0.13f);
let _e1393 = dwSeg_f((&param_394), (&param_395), (&param_396));
let _e1397 = min(min(_e1358, _e1363), min(max((abs((_e1379 - (clamp(floor(((_e1379 * 17.24138f) + 0.5f)), 0f, 4f) * 0.058f))) - 0.0072f), (_e1389 - 0.215f)), min(_e1392, (_e1393 - 0.0055f))));
let _e1398 = u_4[0u];
let _e1399 = (_e1398 < 0f);
phi_5261_ = _e1399;
if !(_e1399) {
let _e1401 = u_4[0u];
phi_5261_ = (_e1401 > 0.47f);
}
let _e1404 = phi_5261_;
phi_7154_ = _e1397;
phi_7117_ = _e1352;
phi_7105_ = _e1344;
if _e1404 {
if _e1399 {
let _e1405 = u_4[0u];
phi_7085_ = -(_e1405);
} else {
let _e1407 = u_4[0u];
phi_7085_ = (_e1407 - 0.47f);
}
let _e1410 = phi_7085_;
if _e1399 {
phi_7086_ = (1f / (1f + (_e1410 * 2.2f)));
} else {
phi_7086_ = (1f + (_e1410 * 0.9f));
}
let _e1417 = phi_7086_;
if _e1399 {
let _e1418 = log(_e1417);
phi_7087_ = (_e1418 * -4.3f);
} else {
phi_7087_ = (_e1410 * 4.6f);
}
let _e1423 = phi_7087_;
let _e1425 = floor((_e1423 + 0.5f));
if _e1399 {
phi_7088_ = ((exp((_e1425 * 0.23255813f)) - 1f) * 0.45454544f);
} else {
phi_7088_ = (_e1425 * 0.21739131f);
}
let _e1432 = phi_7088_;
if _e1399 {
phi_7089_ = (-0.1f - (0.1f * _e1417));
} else {
phi_7089_ = (-0.22f - (0.06f * _e1410));
}
let _e1438 = phi_7089_;
phi_7157_ = _e1397;
if (_e1425 > 0.5f) {
param_397 = (_e1425 + select(60f, 5f, _e1399));
let _e1443 = hash11_f((&param_397));
let _e1446 = u_4[1u];
let _e1453 = u_4[1u];
let _e1458 = u_4[1u];
phi_7157_ = min(_e1397, max((abs(((_e1410 - _e1432) - (((_e1443 - 0.5f) * 0.12f) * (_e1446 - _e1438)))) - (0.009f * _e1417)), max(((_e1453 - _e1438) - (0.34f * _e1417)), ((_e1438 - 0.2f) - _e1458))));
}
let _e1464 = phi_7157_;
phi_7156_ = _e1464;
phi_7110_ = _e1344;
phi_7096_ = 0i;
loop {
let _e1466 = phi_7156_;
let _e1468 = phi_7110_;
let _e1470 = phi_7096_;
local_25 = _e1466;
local_26 = _e1468;
if (_e1470 < 3i) {
let _e1474 = ((2f * fract(_e1423)) - 1f);
let _e1475 = u_4[1u];
let _e1477 = f32(_e1470);
let _e1485 = abs(((_e1475 - _e1438) - (_e1417 * ((0.114f + (0.085f * _e1477)) + ((0.016f * _e1474) * _e1474)))));
let _e1492 = given.uKeys;
param_398 = (_e1485 * 200f);
let _e1495 = dwG_f((&param_398));
param_399 = ((fract(((_e1423 * 2f) + (_e1477 * 0.37f))) - 0.5f) * 14f);
let _e1503 = dwG_f((&param_399));
local_23 = min(_e1466, (_e1485 - max((0.0016f * _e1417), (_e948 * 0.4f))));
local_24 = (_e1468 + ((((vec3<f32>(0.6f, 0.8f, 1f) * _e1492) * _e1495) * _e1503) * 0.7f));
continue;
} else {
break;
}
continuing {
let _e2055 = local_23;
phi_7156_ = _e2055;
let _e2058 = local_24;
phi_7110_ = _e2058;
phi_7096_ = (_e1470 + 1i);
}
}
phi_7118_ = _e1352;
if _e1399 {
phi_7118_ = (_e1352 * exp(((_e1410 * -1.5f) * _e797)));
}
let _e1514 = phi_7118_;
let _e2063 = local_25;
phi_7154_ = _e2063;
phi_7117_ = _e1514;
let _e2067 = local_26;
phi_7105_ = _e2067;
}
let _e1516 = phi_7154_;
let _e1518 = phi_7117_;
let _e1520 = phi_7105_;
let _e1521 = (*p_12)[0u];
param_400 = vec2<f32>((_e1521 * 2.3f), 4f);
let _e1524 = noise_f((&param_400));
let _e1526 = (0.035f * (_e1524 - 0.5f));
param_401 = (_e1526 + -0.3f);
param_402 = (_e1526 + -0.52f);
let _e1531 = q_4[1u];
param_403 = _e1531;
let _e1532 = dwE_f((&param_401), (&param_402), (&param_403));
let _e1541 = (*p_12)[0u];
let _e1545 = q_4[1u];
let _e1548 = q_4[1u];
param_404 = vec2<f32>((((_e1541 * 3f) - (_e808 * 0.05f)) - (_e1545 * 8f)), (_e1548 * 60f));
let _e1551 = noise_f((&param_404));
phi_7160_ = (mix(_e1520, (_e823 * 0.55f), vec3(((0.6f * _e1518) * _e1532))) + ((((_e817 - _e823) * 0.16f) * _e1532) * clamp(((_e1551 * 2f) - 0.9f), 0f, 1f)));
phi_7138_ = _e1516;
phi_7133_ = _e1518;
}
let _e1558 = phi_7160_;
let _e1560 = phi_7138_;
let _e1562 = phi_7133_;
let _e1564 = max(-(_e749), 0f);
let _e1565 = (_e1564 > 0f);
phi_5528_ = _e1565;
if _e1565 {
phi_5528_ = (_e1564 < 0.8f);
}
let _e1568 = phi_5528_;
phi_7161_ = _e1562;
if _e1568 {
param_405 = 0.3f;
param_406 = 0.8f;
param_407 = _e1564;
let _e1569 = dwE_f((&param_405), (&param_406), (&param_407));
phi_7161_ = (_e1562 * (1f - (_e1569 * select(1f, 0f, _e1237))));
}
let _e1575 = phi_7161_;
phi_7164_ = _e1558;
if (_e1560 < (_e948 * 4f)) {
param_408 = _e1560;
param_409 = (_e948 * (1.2f + (0.7f * (4f - _e956))));
let _e1582 = dwIn_f((&param_408), (&param_409));
phi_7164_ = mix(_e1558, _e950, vec3(((_e1582 * _e1575) * (0.8f + (0.35f * _e831)))));
}
let _e1590 = phi_7164_;
let _e1593 = (*p_12)[1u];
let _e1596 = given.uLow;
let _e1599 = (*p_12)[0u];
param_410 = vec2<f32>((((_e1599 * 1.5f) - (_e813 * (1.5f + _e956))) + (_e956 * 9.7f)), (_e956 + (_e813 * 0.5f)));
let _e1609 = noise_f((&param_410));
let _e1613 = (*p_12)[0u];
let _e1618 = (_e956 * 5f);
param_411 = vec2<f32>((((_e1613 * 4.6f) - (_e813 * (3f + _e956))) + _e1618), (_e956 * 3f));
let _e1622 = noise_f((&param_411));
param_412 = ((_e956 + 0.5f) * 0.2f);
let _e1628 = band_f((&param_412));
let _e1632 = (*p_12);
param_413 = ((_e1632 * vec2<f32>(9f, 13f)) + vec2<f32>((_e813 * -9f), ((_e956 * 7f) + (_e813 * 3f))));
let _e1640 = noise_f((&param_413));
let _e1643 = ((((((0.33f - (0.17f * _e956)) - _e1593) + ((0.2f + (0.1f * _e1596)) * (_e1609 - 0.5f))) + (0.07f * (_e1622 - 0.5f))) + (0.05f * (_e1628 - 0.2f))) + (0.05f * (_e1640 - 0.5f)));
param_414 = -0.07f;
param_415 = 0.05f;
param_416 = _e1643;
let _e1644 = dwE_f((&param_414), (&param_415), (&param_416));
let _e1646 = dwLv[_e954];
phi_7166_ = _e1590;
if (_e858 > 0f) {
let _e1654 = (*p_12)[0u];
param_417 = vec2<f32>(((_e1654 * (1.9f + (0.5f * _e956))) + (_e956 * 13f)), 2f);
let _e1661 = dwN_f((&param_417));
let _e1665 = (*p_12)[0u];
param_418 = vec2<f32>(((_e1665 * 8f) + _e1618), 4f);
let _e1669 = dwN_f((&param_418));
let _e1673 = (*p_12)[0u];
param_419 = vec2<f32>((_e1673 * 34f), _e956);
let _e1676 = dwN_f((&param_419));
let _e1678 = ((((_e1643 - (0.2f * (1f - (0.25f * _e956)))) + (select(0.2f, 0.07f, (_e956 > 3.5f)) * (_e1661 - 0.5f))) + (0.06f * (_e1669 - 0.5f))) + (0.015f * _e1676));
param_420 = 0f;
param_421 = 3f;
param_422 = _e956;
let _e1679 = dwE_f((&param_420), (&param_421), (&param_422));
param_423 = 2f;
param_424 = 4.5f;
param_425 = _e956;
let _e1682 = dwE_f((&param_423), (&param_424), (&param_425));
param_426 = 0.8f;
param_427 = 4f;
param_428 = _e956;
let _e1686 = dwE_f((&param_426), (&param_427), (&param_428));
let _e1688 = mix(mix(_e817, _e819, vec3(_e1679)), (_e823 * (1.1f - (0.55f * _e1682))), vec3(_e1686));
let _e1691 = given.uKind[_e954];
let _e1697 = dwLv[_e954];
let _e1698 = dwGl;
param_429 = 0f;
param_430 = 0.26f;
param_431 = _e1678;
let _e1704 = dwE_f((&param_429), (&param_430), (&param_431));
let _e1708 = dwPx;
param_432 = ((-(_e1708) * (1f + (3f * (4f - _e956)))) - 0.002f);
let _e1715 = dwPx;
param_433 = _e1715;
param_434 = _e1678;
let _e1716 = dwE_f((&param_432), (&param_433), (&param_434));
phi_7166_ = mix(_e1590, mix(mix(_e1688, ((_e1688 * (vec3<f32>(0.62f, 0.62f, 0.62f) + (_e1691 * 0.75f))) + (_e1691 * 0.05f)), vec3(((_e1697 * _e1698) * 0.8f))), mix(_e817, _e819, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.75f * _e1704))), vec3(((_e858 * _e1716) * 0.96f)));
}
let _e1722 = phi_7166_;
let _e1724 = given.uTone;
param_435 = 0f;
param_436 = 0.22f;
param_437 = _e1643;
let _e1728 = dwE_f((&param_435), (&param_436), (&param_437));
let _e1736 = mix(_e817, _e819, vec3((0.12f + (0.16f * _e956))));
let _e1739 = given.uKind[_e954];
let _e1745 = dwGl;
let _e1749 = max(_e1643, 0f);
let _e1755 = dwGl;
local_15 = mix((_e1722 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.8f, 0.77f, 0.76f), vec3(((_e1644 * (0.2f + (0.4f * _e1724))) * _e1728)))), mix(_e1736, ((_e1736 * (vec3<f32>(0.62f, 0.62f, 0.62f) + (_e1739 * 0.75f))) + (_e1739 * 0.05f)), vec3((_e1646 * _e1745))), vec3((((_e1644 * exp((_e1749 * -7f))) * (0.2f + (((0.25f * _e1646) * _e1755) * 1.6f))) * (0.6f + (0.4f * _e797)))));
continue;
} else {
break;
}
continuing {
let _e2006 = local_15;
phi_7031_ = _e2006;
phi_7030_ = (_e954 + 1i);
}
}
let _e2078 = local_27;
phi_7032_ = _e2078;
if (_e756 > 0f) {
let _e1768 = local_13;
let _e1775 = (*p_12)[0u];
let _e1777 = (*p_12)[1u];
param_438 = vec2<f32>((_e1775 * 3f), ((2f / ((_e1777 - _e746) + 0.03f)) + (_e808 * 0.2f)));
let _e1784 = dwN_f((&param_438));
phi_7032_ = (mix((_e1768 * vec3<f32>(0.8f, 0.8f, 0.82f)), (_e823 * 0.5f), vec3((0.1f * _e756))) + ((_e817 * 0.04f) * _e1784));
}
let _e1788 = phi_7032_;
let _e1790 = (*p_12)[0u];
let _e1791 = (*p_12)[1u];
let _e1796 = given.uCue;
param_439 = ((((_e1790 - (0.5f * _e1791)) + 0.8f) - (2.4f * (1f - _e1796))) * 3.030303f);
let _e1801 = dwG_f((&param_439));
let _e1803 = (*p_12);
param_440 = ((_e1803 * vec2<f32>(4f, 9f)) - vec2<f32>((_e808 * 0.8f), 0f));
let _e1808 = dwN_f((&param_440));
let _e1813 = mix(_e1788, mix(_e817, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(((_e1801 * _e1796) * (0.3f + (0.6f * _e1808)))));
let _e1819 = (*p_12);
param_441 = _e1819;
param_442 = vec2<f32>((0.42f + (0.1f * sin((_e808 * 0.05f)))), 0.2f);
param_443 = 0.2f;
let _e1820 = dwBolt_f((&param_441), (&param_442), (&param_443));
bo_1 = _e1820;
let _e1824 = bo_1[0u];
let _e1829 = given.uKind[4i];
let _e1832 = bo_1[1u];
let _e1840 = (_e1813 + ((((_e1813 * 0.6f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * (((vec3<f32>(1f, 0.9f, 0.85f) * _e1824) * 0.5f) + ((mix(vec3<f32>(1f, 0.85f, 0.7f), _e1829, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e1832) * 0.6f))) * (0.7f + (0.6f * _e831))));
let _e1845 = (-1.4f + (2.8f * fract(((_e808 * 0.021276595f) + 0.05f))));
let _e1847 = fract((_e1845 * 1.7f));
let _e1848 = (*p_12);
let _e1855 = ((_e1848 - vec2<f32>(_e1845, (-0.39f + ((0.28f * _e1847) * (1f - _e1847))))) * vec2<f32>(14.705881f, 14.705881f));
phi_7037_ = _e1840;
if (dot(_e1855, _e1855) < 1.6f) {
param_444 = (_e1845 * 12f);
let _e1859 = rot_f((&param_444));
let _e1860 = (_e1859 * _e1855);
let _e1861 = length(_e1860);
let _e1862 = (_e1860 * 4f);
param_445 = (_e1862 + vec2<f32>(3f, 3f));
let _e1864 = noise_f((&param_445));
param_446 = (_e1862 + vec2<f32>(11f, 11f));
let _e1866 = noise_f((&param_446));
let _e1870 = (_e1860 + ((vec2<f32>(_e1864, _e1866) - vec2<f32>(0.5f, 0.5f)) * 0.12f));
phi_7035_ = 0f;
phi_7033_ = 0i;
loop {
let _e1872 = phi_7035_;
let _e1874 = phi_7033_;
local_14 = _e1872;
if (_e1874 < 11i) {
let _e1876 = f32(_e1874);
param_447 = (_e1876 * 1.37f);
let _e1878 = rot_f((&param_447));
param_448 = (_e1876 + 4f);
let _e1880 = hash11_f((&param_448));
v_2 = (_e1878 * (_e1870 + vec2((0.1f * (_e1880 - 0.5f)))));
param_449 = (_e1876 + 2f);
let _e1887 = hash11_f((&param_449));
let _e1891 = v_2[0u];
v_2[0u] = (_e1891 * (1f + (0.9f * _e1887)));
param_450 = (_e1876 + 9f);
let _e1894 = hash11_f((&param_450));
let _e1898 = v_2[1u];
v_2[1u] = (_e1898 - (0.25f * (_e1894 - 0.5f)));
let _e1900 = v_2;
param_451 = (_e1876 + 5f);
let _e1904 = hash11_f((&param_451));
let _e1909 = dwPx;
param_452 = (abs(((length(_e1900) - 0.55f) - (0.38f * _e1904))) - 0.018f);
param_453 = (_e1909 * 20f);
let _e1911 = dwIn_f((&param_452), (&param_453));
param_454 = _e1876;
let _e1912 = hash11_f((&param_454));
local_28 = max(_e1872, (_e1911 * (0.45f + (0.55f * _e1912))));
continue;
} else {
break;
}
continuing {
let _e2081 = local_28;
phi_7035_ = _e2081;
phi_7033_ = (_e1874 + 1i);
}
}
param_455 = 1f;
param_456 = 0.2f;
param_457 = _e1861;
let _e1919 = dwE_f((&param_455), (&param_456), (&param_457));
param_458 = (_e1870 * 9f);
let _e1921 = noise_f((&param_458));
let _e1926 = local_14;
param_459 = 1.15f;
param_460 = 0.95f;
param_461 = _e1861;
let _e1929 = dwE_f((&param_459), (&param_460), (&param_461));
phi_7037_ = mix(_e1840, (_e950 * 1.15f), vec3((((max(_e1926, (_e1919 * (0.15f + (0.35f * _e1921)))) * 0.95f) * _e1929) * exp((-0.25f * _e797)))));
}
let _e1937 = phi_7037_;
param_462 = 0.1f;
let _e1938 = rot_f((&param_462));
let _e1939 = (*p_12);
let _e1940 = (_e1938 * _e1939);
gp = _e1940;
let _e1943 = given.uOwn[3i];
let _e1944 = max(_e1943, 0f);
let _e1946 = given.uTexture;
let _e1955 = (((0.22f + (0.6f * _e1946)) + (0.7f * _e1944)) * (1f - (0.9f * max(-(_e1943), 0f))));
let _e1957 = (0.22f + (0.24f * _e1944));
let _e1960 = gp[0u];
let _e1965 = gp[1u];
param_463 = vec2<f32>(((_e1960 * 1.4f) - (_e808 * 0.3f)), (_e1965 * 24f));
let _e1968 = dwN_f((&param_463));
let _e1969 = gp[0u];
let _e1973 = gp[1u];
param_464 = vec2<f32>(((_e1969 * 3f) - (_e808 * 0.5f)), (_e1973 * 70f));
let _e1976 = dwN_f((&param_464));
param_465 = _e1940;
param_466 = vec2<f32>(7f, 150f);
param_467 = 0.9f;
param_468 = _e1957;
param_469 = 3f;
let _e1983 = dwGrit_f((&param_465), (&param_466), (&param_467), (&param_468), (&param_469));
param_470 = (_e1940 + vec2<f32>(0.3f, 0.3f));
param_471 = vec2<f32>(3.4f, 80f);
param_472 = 0.7f;
param_473 = _e1957;
param_474 = 40f;
let _e1990 = dwGrit_f((&param_470), (&param_471), (&param_472), (&param_473), (&param_474));
param_475 = (_e1940 + vec2<f32>(0.7f, 0.7f));
param_476 = vec2<f32>(1.7f, 24f);
param_477 = 0.5f;
param_478 = (_e1957 * 1.4f);
param_479 = 90f;
let _e1998 = dwGrit_f((&param_475), (&param_476), (&param_477), (&param_478), (&param_479));
return mix(mix(mix((_e1937 * (1f + ((_e1944 * 0.2f) * ((_e1968 + _e1976) - 1f)))), mix(_e817, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(((_e1983 * 0.45f) * _e1955))), (_e823 * 0.8f), vec3(((_e1990 * 0.35f) * _e1955))), mix(_e819, _e817, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(((_e1998 * 0.3f) * _e1955)));
}
fn dwStuff_f(c_9: ptr<function, vec3<f32>>, black: ptr<function, vec3<f32>>, white: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e563 = (*c_9);
let _e564 = (*black);
let _e567 = given.uOwn[1i];
let _e572 = (*white);
return mix(mix(_e563, _e564, vec3(max(-(_e567), 0f))), _e572, vec3(max(_e567, 0f)));
}
fn dwLight_f() {
var param_480: vec3<f32>;
var param_481: vec3<f32>;
var param_482: vec3<f32>;
var param_483: vec3<f32>;
var param_484: vec3<f32>;
var param_485: vec3<f32>;
var param_486: vec3<f32>;
var param_487: vec3<f32>;
var param_488: vec3<f32>;
var param_489: vec3<f32>;
var param_490: vec3<f32>;
var param_491: vec3<f32>;
var param_492: vec3<f32>;
var param_493: vec3<f32>;
var param_494: vec3<f32>;
var param_495: vec3<f32>;
var param_496: vec3<f32>;
var param_497: vec3<f32>;
var param_498: vec3<f32>;
var param_499: vec3<f32>;
var param_500: vec3<f32>;
var param_501: vec3<f32>;
var param_502: vec3<f32>;
var param_503: vec3<f32>;
var param_504: vec3<f32>;
var param_505: vec3<f32>;
var param_506: vec3<f32>;
let _e588 = given.uDrone;
let _e590 = given.uPad;
let _e592 = given.uTexture;
let _e594 = given.uPhrase;
let _e596 = given.uHits;
dwLv = array<f32, 5>(_e588, _e590, _e592, _e594, _e596);
let _e599 = given.uEnergy;
dwGl = (0.3f + (0.55f * _e599));
let _e604 = given.uTone;
let _e607 = ((0.05f * _e588) + (0.04f * (0.5f - _e604)));
param_480 = vec3<f32>(0.97f, 0.69f, 0.36f);
param_481 = vec3<f32>(0.6f, 0.55f, 0.5f);
param_482 = vec3<f32>(1f, 0.97f, 0.91f);
let _e608 = dwStuff_f((&param_480), (&param_481), (&param_482));
param_483 = _e608;
param_484 = vec3<f32>(1.02f, 0.66f, 0.52f);
param_485 = vec3<f32>(0.66f, 0.8f, 1f);
let _e609 = dwHour_f((&param_483), (&param_484), (&param_485));
dwHi = _e609;
param_486 = vec3<f32>(0.74f, 0.39f, 0.17f);
param_487 = vec3<f32>(0.25f, 0.225f, 0.22f);
param_488 = vec3<f32>(0.79f, 0.75f, 0.71f);
let _e610 = dwStuff_f((&param_486), (&param_487), (&param_488));
param_489 = _e610;
param_490 = vec3<f32>(0.95f, 0.56f, 0.56f);
param_491 = vec3<f32>(0.36f, 0.46f, 0.68f);
let _e611 = dwHour_f((&param_489), (&param_490), (&param_491));
dwMid = _e611;
param_492 = vec3<f32>(0.23f, 0.13f, 0.135f);
param_493 = vec3<f32>(0.055f, 0.05f, 0.06f);
param_494 = vec3<f32>(0.42f, 0.43f, 0.48f);
let _e612 = dwStuff_f((&param_492), (&param_493), (&param_494));
param_495 = _e612;
param_496 = vec3<f32>(0.9f, 0.65f, 0.9f);
param_497 = vec3<f32>(0.36f, 0.4f, 0.62f);
let _e613 = dwHour_f((&param_495), (&param_496), (&param_497));
dwLo = _e613;
let _e615 = (2f * _e607);
let _e616 = (1f - _e615);
let _e618 = dwHi;
dwHi = (_e618 * vec3<f32>((1f + _e607), 1f, _e616));
let _e624 = dwMid;
dwMid = (_e624 * vec3<f32>((1f + _e615), (1f + (0.4f * _e607)), _e616));
param_498 = vec3<f32>(0.46f, 0.69f, 0.7f);
param_499 = vec3<f32>(0.65f, 0.39f, 0.58f);
param_500 = vec3<f32>(0.07f, 0.1f, 0.19f);
let _e626 = dwHour_f((&param_498), (&param_499), (&param_500));
dwSkyA = _e626;
param_501 = vec3<f32>(0.83f, 0.88f, 0.78f);
param_502 = vec3<f32>(1.16f, 0.68f, 0.52f);
param_503 = vec3<f32>(0.18f, 0.25f, 0.37f);
let _e627 = dwHour_f((&param_501), (&param_502), (&param_503));
dwSkyB = _e627;
param_504 = vec3<f32>(1f, 0.95f, 0.82f);
param_505 = vec3<f32>(1f, 0.66f, 0.5f);
param_506 = vec3<f32>(0.36f, 0.48f, 0.72f);
let _e628 = dwHour_f((&param_504), (&param_505), (&param_506));
dwSun = _e628;
return;
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_507: vec2<f32>;
var param_508: vec2<f32>;
var phi_7171_: vec3<f32>;
let _e565 = given.uRes[1u];
dwPx = (1f / max(_e565, 1f));
dwLight_f();
let _e569 = given.uVar;
if (_e569 > 0.5f) {
let _e571 = (*p_13);
param_507 = _e571;
let _e572 = dwB_f((&param_507));
phi_7171_ = _e572;
} else {
let _e573 = (*p_13);
param_508 = _e573;
let _e574 = dwA_f((&param_508));
phi_7171_ = _e574;
}
let _e576 = phi_7171_;
return clamp(_e576, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_509: f32;
var phi_7172_: f32;
let _e564 = given.uStand[0u];
param_509 = _e564;
let _e565 = rot_f((&param_509));
let _e566 = (*p_14);
(*p_14) = (_e565 * _e566);
let _e570 = given.uBend[0u];
if (_e570 > 1.5f) {
let _e572 = (6.2831855f / _e570);
let _e573 = (*p_14);
let _e574 = length(_e573);
if (_e574 > 0.00001f) {
let _e577 = (*p_14)[1u];
let _e579 = (*p_14)[0u];
phi_7172_ = atan2(_e577, _e579);
} else {
phi_7172_ = 0f;
}
let _e582 = phi_7172_;
let _e589 = abs(((_e582 - (floor((_e582 / _e572)) * _e572)) - (3.1415927f / _e570)));
(*p_14) = (vec2<f32>(cos(_e589), sin(_e589)) * _e574);
}
let _e596 = given.uBend[1u];
let _e598 = (*p_14);
let _e599 = (*p_14);
let _e604 = (*p_14);
(*p_14) = (_e604 * max(0.2f, (1f + ((0.55f * _e596) * dot(_e598, _e599)))));
let _e608 = given.uBend[2u];
let _e611 = (*p_14)[1u];
let _e614 = given.uTime;
let _e618 = (*p_14)[1u];
let _e626 = (*p_14)[0u];
let _e631 = (*p_14)[0u];
let _e640 = (*p_14);
(*p_14) = (_e640 + (vec2<f32>((sin(((_e611 * 9f) + (_e614 * 0.53f))) + (0.6f * sin(((_e618 * 21f) - (_e614 * 0.71f))))), (sin(((_e626 * 8f) - (_e614 * 0.47f))) + (0.6f * sin(((_e631 * 19f) + (_e614 * 0.67f)))))) * (0.02f * _e608)));
let _e642 = (*p_14);
let _e645 = given.uStand[3u];
let _e649 = given.uStand;
return ((_e642 / vec2(_e645)) + _e649.yz);
}
fn main_1() {
var param_510: vec2<f32>;
var param_511: vec2<f32>;
var param_512: vec3<f32>;
var param_513: vec2<f32>;
var param_514: vec3<f32>;
var param_515: f32;
var param_516: vec3<f32>;
var param_517: vec2<f32>;
var phi_6884_: vec2<f32>;
var phi_6885_: vec3<f32>;
let _e569 = gl_FragCoord_1[0u];
let _e572 = given.uRes[1u];
let _e574 = gl_FragCoord_1[1u];
let _e576 = gl_FragCoord_1;
let _e581 = vec4<f32>(_e569, (_e572 - _e574), _e576.z, _e576.w).xy;
let _e583 = given.uRes;
let _e587 = ((_e581 - (_e583 * 0.5f)) / vec2(_e572));
let _e589 = given.uSize;
let _e592 = (_e587 / vec2((0.5f + _e589)));
let _e594 = given.uWorld;
let _e595 = (_e594 > 0.5f);
phi_6884_ = _e592;
if _e595 {
param_510 = _e592;
let _e596 = worldStand_f((&param_510));
phi_6884_ = _e596;
}
let _e598 = phi_6884_;
param_511 = _e598;
let _e599 = render_f((&param_511));
let _e600 = max(_e599, vec3<f32>(0f, 0f, 0f));
phi_6885_ = _e600;
if _e595 {
param_512 = _e600;
param_513 = _e587;
let _e601 = worldColour_f((&param_512), (&param_513));
phi_6885_ = _e601;
}
let _e603 = phi_6885_;
param_514 = _e603;
let _e605 = given.uHue;
param_515 = _e605;
let _e606 = hueShift_f((&param_514), (&param_515));
param_516 = _e606;
let _e607 = grade_f((&param_516));
let _e609 = given.uTime;
param_517 = (_e581 + vec2((fract(_e609) * 91.7f)));
let _e614 = hash21_f((&param_517));
let _e619 = clamp((_e607 + vec3(((_e614 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e619.x, _e619.y, _e619.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
