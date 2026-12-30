const table_0: array<vec4<f32>, 11> = array<vec4<f32>, 11>(vec4<f32>(0f, 0.42f, 1f, 4f), vec4<f32>(0f, -0.66f, 3f, 2f), vec4<f32>(1f, -0.4f, 5f, 22f), vec4<f32>(1f, 0.1f, 31f, 25f), vec4<f32>(1f, 0.5f, 21f, 20f), vec4<f32>(0f, -0.2f, 24f, 23f), vec4<f32>(1f, -0.085f, 7f, 26f), vec4<f32>(0f, -0.33f, 32f, 8f), vec4<f32>(0f, 0.16f, 9f, 10f), vec4<f32>(0f, -0.12f, 30f, 29f), vec4<f32>(1f, -0.36f, 28f, 27f));
const table_1: array<vec4<f32>, 13> = array<vec4<f32>, 13>(vec4<f32>(1f, 0.12f, 21f, 0f), vec4<f32>(0f, 0.17f, 12f, 0.75f), vec4<f32>(2f, 0.1f, 7f, 0.9f), vec4<f32>(1f, 0.1f, 34f, 0f), vec4<f32>(0f, 0.085f, 47f, 0f), vec4<f32>(0f, 0.14f, 55f, 0.45f), vec4<f32>(0f, 0.26f, 14f, 0f), vec4<f32>(1f, 0.066f, 23f, 0f), vec4<f32>(2f, 0.055f, 5f, 0.3f), vec4<f32>(0f, 0.1f, 33f, 0.3f), vec4<f32>(1f, 0.055f, 42f, 0f), vec4<f32>(1f, 0.1f, 62f, 0f), vec4<f32>(0f, 0.13f, 55f, 0.24f));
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
var<private> sqLo: vec2<f32>;
var<private> sqHi: vec2<f32>;
var<private> sqD: f32;
var<private> sqN: vec2<f32>;
var<private> sqSeed: f32;
var<private> sqDark: f32;
var<private> sqSew: f32;
var<private> sqWhich: f32;
var<private> sqA: bool;
var<private> sqMid: vec2<f32>;
var<private> sqLong: f32;
var<private> sqSl: vec2<f32>;
var<private> sqSt: f32;
var<private> sqGr: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e588 = (*p);
(*p) = fract((_e588 * vec2<f32>(105.354f, 406.228f)));
let _e591 = (*p);
let _e592 = (*p);
let _e595 = (*p);
(*p) = (_e595 + vec2(dot(_e591, (_e592 + vec2<f32>(47.04f, 47.04f)))));
let _e599 = (*p)[0u];
let _e601 = (*p)[1u];
return fract((_e599 * _e601));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e588 = (*c);
let _e596 = (*c)[2u];
let _e600 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e588.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e600)) * _e596);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e590 = (*c_1);
let _e595 = (*c_1);
let _e601 = (*c_1)[2u];
let _e603 = (*c_1)[1u];
let _e606 = mix(vec4<f32>(_e590.z, _e590.y, -1f, 0.6666667f), vec4<f32>(_e595.y, _e595.z, 0f, -0.33333334f), vec4(step(_e601, _e603)));
q = _e606;
let _e609 = (*c_1)[0u];
let _e614 = (*c_1)[0u];
let _e619 = q[0u];
let _e620 = (*c_1)[0u];
r = mix(vec4<f32>(_e606.x, _e606.y, _e606.w, _e609), vec4<f32>(_e614, _e606.y, _e606.z, _e606.x), vec4(step(_e619, _e620)));
let _e625 = r[0u];
let _e627 = r[3u];
let _e629 = r[1u];
let _e631 = (_e625 - min(_e627, _e629));
let _e633 = r[2u];
let _e634 = r[3u];
let _e635 = r[1u];
let _e642 = r[0u];
let _e645 = r[0u];
return vec3<f32>(abs((_e633 + ((_e634 - _e635) / ((6f * _e631) + 0.000001f)))), (_e631 / (_e642 + 0.000001f)), _e645);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6112_: bool;
let _e592 = given.uCalm;
let _e593 = (_e592 <= 0f);
phi_6112_ = _e593;
if _e593 {
let _e595 = given.uPull;
phi_6112_ = (_e595 <= 0f);
}
let _e598 = phi_6112_;
if _e598 {
let _e599 = (*c_2);
return _e599;
}
let _e600 = (*c_2);
param = _e600;
let _e601 = gradeToHsv_f((&param));
h = _e601;
let _e603 = given.uArcMid;
let _e605 = given.uArcWide;
let _e607 = h[0u];
let _e615 = h[1u];
let _e618 = h[2u];
param_1 = vec3<f32>(fract((_e603 + (_e605 * sin((6.2831855f * (_e607 - 0.32f)))))), (_e615 * 0.9f), _e618);
let _e620 = gradeToRgb_f((&param_1));
let _e621 = (*c_2);
let _e623 = given.uPull;
(*c_2) = mix(_e621, _e620, vec3(_e623));
let _e626 = (*c_2);
let _e628 = (*c_2);
(*c_2) = mix(_e628, vec3(dot(_e626, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e592));
let _e632 = min(_e592, 0.5f);
let _e633 = (*c_2);
return ((_e633 * (1f - (0.2f * _e632))) + vec3((0.024f * _e632)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e589 = (*turn);
let _e590 = (_e589 * 6.2831855f);
let _e591 = cos(_e590);
let _e592 = (*c_3);
let _e594 = (*c_3);
let _e599 = (*c_3);
return (((_e592 * _e591) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e594) * sin(_e590))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e599)) * (1f - _e591)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e588 = (*c_4);
return dot(_e588, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6617_: f32;
var phi_6618_: vec3<f32>;
var phi_6619_: f32;
let _e592 = (*c_5);
let _e596 = given.uTouch[0u];
(*c_5) = (min(_e592, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e596)));
let _e600 = (*c_5);
let _e603 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e600, vec3((1f + (select(1.1f, 0.7f, (_e603 < 0f)) * _e603)))), vec3<f32>(0f, 0f, 0f));
let _e611 = (*c_5);
param_2 = _e611;
let _e612 = worldLight_f((&param_2));
let _e615 = given.uTouch[3u];
phi_6617_ = _e612;
if (_e615 > 0f) {
let _e617 = (*c_5);
(*c_5) = max((_e617 + vec3((_e615 * (1f - (2f * min(_e612, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e625 = (*c_5);
param_3 = _e625;
let _e626 = worldLight_f((&param_3));
phi_6617_ = _e626;
}
let _e628 = phi_6617_;
let _e630 = given.uToned;
if (_e630 > 0f) {
let _e632 = clamp(_e628, 0f, 1f);
if (_e632 < 0.5f) {
let _e636 = given.uTones[0i];
let _e639 = given.uTones[1i];
phi_6618_ = mix(_e636, _e639, vec3(smoothstep(0f, 0.5f, _e632)));
} else {
let _e645 = given.uTones[1i];
let _e648 = given.uTones[2i];
phi_6618_ = mix(_e645, _e648, vec3(smoothstep(0.5f, 1f, _e632)));
}
let _e653 = phi_6618_;
let _e654 = (*c_5);
(*c_5) = mix(_e654, _e653, vec3(_e630));
}
let _e657 = (*c_5);
param_4 = _e657;
let _e658 = worldLight_f((&param_4));
let _e660 = (*c_5);
let _e663 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e658), _e660, vec3((1f + (select(1.2f, 1f, (_e663 < 0f)) * _e663)))), vec3<f32>(0f, 0f, 0f));
let _e673 = given.uMist[3u];
if (_e673 > 0f) {
let _e676 = (*p_1)[1u];
let _e678 = clamp((0.5f + _e676), 0f, 1f);
let _e680 = given.uMistFrom;
if (_e680 < 0f) {
phi_6619_ = mix(1f, (1f - _e678), -(_e680));
} else {
phi_6619_ = mix(1f, _e678, _e680);
}
let _e687 = phi_6619_;
let _e688 = (*c_5);
let _e690 = given.uMist;
(*c_5) = mix(_e688, _e690.xyz, vec3(clamp((_e673 * mix(1f, (1.4f * _e687), abs(_e680))), 0f, 1f)));
}
let _e699 = (*c_5);
let _e701 = given.uEdge;
let _e702 = (*p_1);
return (_e699 * (1f - (_e701 * smoothstep(0.3f, 1.05f, length((_e702 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e590 = (*p_2);
param_5 = _e590;
let _e591 = hash21_f((&param_5));
let _e592 = (*p_2);
param_6 = ((_e592 + vec2(_e591)) + vec2<f32>(17.3f, 17.3f));
let _e596 = hash21_f((&param_6));
return vec2<f32>(_e591, _e596);
}
fn sqIn_f(w: ptr<function, f32>, e: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e590 = (*w);
let _e591 = (*x);
let _e593 = (*e);
(*x) = clamp((((_e590 - _e591) / (2f * _e593)) + 0.5f), 0f, 1f);
let _e598 = (*x);
let _e599 = (*x);
let _e601 = (*x);
return ((_e598 * _e599) * (3f - (2f * _e601)));
}
fn sqRun_f(x_1: ptr<function, f32>) -> f32 {
var param_7: f32;
var param_8: f32;
var param_9: f32;
let _e592 = given.uLoop;
let _e593 = (*x_1);
(*x_1) = (_e593 - _e592);
let _e595 = (*x_1);
let _e597 = (*x_1);
param_7 = 0.97f;
param_8 = 0.03f;
param_9 = _e592;
let _e603 = sqIn_f((&param_7), (&param_8), (&param_9));
return ((exp(((-(_e595) * _e597) * 500f)) * smoothstep(0f, 0.06f, _e592)) * _e603);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e593 = (*p_3);
let _e594 = floor(_e593);
let _e595 = (*p_3);
let _e596 = fract(_e595);
f = ((_e596 * _e596) * (vec2<f32>(3f, 3f) - (_e596 * 2f)));
param_10 = _e594;
let _e601 = hash21_f((&param_10));
param_11 = (_e594 + vec2<f32>(1f, 0f));
let _e603 = hash21_f((&param_11));
let _e605 = f[0u];
param_12 = (_e594 + vec2<f32>(0f, 1f));
let _e608 = hash21_f((&param_12));
param_13 = (_e594 + vec2<f32>(1f, 1f));
let _e610 = hash21_f((&param_13));
let _e611 = f[0u];
let _e614 = f[1u];
return mix(mix(_e601, _e603, _e605), mix(_e608, _e610, _e611), _e614);
}
fn sqYard_f(p_4: ptr<function, vec2<f32>>, pw: ptr<function, vec2<f32>>, yl: ptr<function, f32>, post: ptr<function, f32>) -> vec3<f32> {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var phi_6541_: vec3<f32>;
var phi_6542_: vec3<f32>;
var phi_6544_: vec3<f32>;
var phi_6543_: vec3<f32>;
var phi_6546_: vec3<f32>;
var phi_6545_: vec3<f32>;
let _e629 = given.uRes[1u];
let _e630 = (1f / _e629);
let _e632 = (*p_4)[0u];
let _e636 = (0.014f * sin(((_e632 * 1.7f) + 1f)));
let _e637 = (_e636 - 0.3f);
let _e638 = (*p_4);
let _e639 = (_e638 - vec2<f32>(0.45f, 0.25f));
let _e641 = (*p_4)[1u];
let _e642 = (*p_4)[0u];
let _e648 = dot(_e639, _e639);
let _e654 = mix(mix(vec3<f32>(0.96f, 0.91f, 0.8f), vec3<f32>(0.56f, 0.71f, 0.83f), vec3(smoothstep(-0.35f, 0.65f, (_e641 - (0.12f * _e642))))), vec3<f32>(1f, 0.95f, 0.84f), vec3((exp((_e648 * -2.2f)) * 0.85f)));
let _e657 = given.uOwn[4i];
let _e658 = max(_e657, 0f);
let _e660 = max(-(_e657), 0f);
let _e661 = (_e658 > 0f);
phi_6541_ = _e654;
if _e661 {
let _e662 = (*p_4)[1u];
phi_6541_ = mix(_e654, mix(vec3<f32>(0.9f, 0.9f, 0.9f), vec3<f32>(0.74f, 0.78f, 0.82f), vec3(smoothstep(-0.3f, 0.6f, _e662))), vec3(_e658));
}
let _e669 = phi_6541_;
let _e670 = (_e660 > 0f);
phi_6542_ = _e669;
if _e670 {
let _e671 = (*p_4);
let _e673 = (*p_4);
let _e674 = (_e673 * 34f);
let _e675 = floor(_e674);
param_14 = _e675;
let _e676 = hash22_f((&param_14));
let _e681 = (_e674 - ((_e675 + vec2<f32>(0.5f, 0.5f)) + ((_e676 - vec2<f32>(0.5f, 0.5f)) * 0.7f)));
let _e682 = length((_e671 - vec2<f32>(-0.73f, 0.27f)));
let _e683 = dot(_e681, _e681);
param_15 = (_e675 + vec2<f32>(9f, 9f));
let _e688 = hash21_f((&param_15));
let _e691 = (*p_4)[1u];
param_16 = 0.052f;
param_17 = _e630;
param_18 = _e682;
let _e704 = sqIn_f((&param_16), (&param_17), (&param_18));
phi_6542_ = mix(_e669, ((mix(vec3<f32>(0.2f, 0.22f, 0.27f), vec3<f32>(0.03f, 0.05f, 0.1f), vec3(smoothstep(-0.35f, 0.5f, _e691))) + vec3(((exp((_e683 * -260f)) * step(0.72f, _e688)) * 0.6f))) + (((vec3<f32>(0.55f, 0.6f, 0.66f) * exp(((-(_e682) * _e682) * 9f))) * 0.45f) + ((vec3<f32>(0.95f, 0.92f, 0.82f) * _e704) * 0.75f))), vec3(_e660));
}
let _e712 = phi_6542_;
let _e713 = (*p_4)[1u];
phi_6545_ = _e712;
if (_e713 < (_e636 + -0.14000002f)) {
let _e716 = (*p_4)[0u];
param_19 = vec2<f32>((_e716 * 4f), 2f);
let _e719 = noise_f((&param_19));
let _e720 = (*p_4)[0u];
param_20 = vec2<f32>((_e720 * 13f), 7f);
let _e723 = noise_f((&param_20));
let _e724 = (*p_4);
param_21 = (_e724 * 37f);
let _e726 = noise_f((&param_21));
let _e728 = given.uSpace;
let _e730 = (0.3f + (0.3f * _e728));
param_22 = -0.3f;
param_23 = 0.6f;
let _e740 = (*p_4)[0u];
param_24 = _e740;
let _e741 = sqIn_f((&param_22), (&param_23), (&param_24));
let _e748 = (*p_4)[1u];
param_25 = 0f;
param_26 = 0.012f;
param_27 = (_e748 - (((_e636 + -0.26000002f) + (0.06f * _e719)) + (0.012f * _e723)));
let _e750 = sqIn_f((&param_25), (&param_26), (&param_27));
let _e759 = (*p_4)[1u];
param_28 = 0f;
param_29 = 0.009f;
param_30 = (_e759 - ((((_e636 + -0.294f) + ((0.05f * _e723) * _e719)) + (0.03f * _e741)) + (0.012f * _e726)));
let _e761 = sqIn_f((&param_28), (&param_29), (&param_30));
let _e763 = mix(mix(_e712, mix(vec3<f32>(0.5f, 0.6f, 0.58f), vec3<f32>(0.93f, 0.89f, 0.78f), vec3(_e730)), vec3(_e750)), mix((vec3<f32>(0.27f, 0.34f, 0.22f) * (0.8f + (0.5f * _e726))), vec3<f32>(0.93f, 0.89f, 0.72f), vec3((_e730 * 0.75f))), vec3(_e761));
let _e764 = (*p_4)[1u];
let _e766 = max((_e637 - _e764), 0f);
let _e767 = (*p_4)[0u];
let _e769 = (*p_4)[1u];
param_31 = vec2<f32>((_e767 * 150f), ((_e769 * 30f) + (9f * _e723)));
let _e774 = noise_f((&param_31));
let _e791 = (*p_4)[0u];
let _e793 = (_e766 * 0.9f);
param_32 = 0.58f;
param_33 = 0.08f;
param_34 = abs(((_e791 + 0.12f) + _e793));
let _e796 = sqIn_f((&param_32), (&param_33), (&param_34));
let _e800 = given.uOwn[5i];
let _e801 = min(_e800, 0f);
let _e807 = ((mix(vec3<f32>(0.8f, 0.74f, 0.44f), vec3<f32>(0.5f, 0.52f, 0.22f), vec3(clamp((_e766 * 4.2f), 0f, 1f))) * ((0.8f + (0.2f * _e726)) + ((0.45f * (_e774 - 0.4f)) * clamp((_e766 * 9f), 0f, 1f)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.57f, 0.57f), vec3(((smoothstep(0.085f, 0.13f, (_e766 + (0.016f * _e774))) * _e796) * (1f + (0.8f * _e801))))));
let _e808 = (*p_4)[1u];
param_35 = 0f;
param_36 = 0.005f;
param_37 = ((_e808 - _e637) - (0.006f * _e726));
let _e812 = sqIn_f((&param_35), (&param_36), (&param_37));
phi_6544_ = _e807;
phi_6543_ = _e763;
if _e661 {
let _e821 = (*p_4)[0u];
param_38 = 0.62f;
param_39 = 0.15f;
param_40 = abs(((_e821 + 0.12f) + _e793));
let _e825 = sqIn_f((&param_38), (&param_39), (&param_40));
phi_6544_ = mix(_e807, ((mix(vec3<f32>(0.86f, 0.88f, 0.9f), vec3<f32>(0.96f, 0.955f, 0.94f), vec3(clamp((_e766 * 4f), 0f, 1f))) * (0.96f + (0.07f * _e723))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.72f, 0.8f, 0.9f), vec3(((smoothstep(0.07f, 0.15f, _e766) * _e825) * (1f + _e801))))), vec3(_e658));
phi_6543_ = mix(_e763, mix(_e763, vec3<f32>(0.8f, 0.83f, 0.86f), vec3<f32>(0.45f, 0.45f, 0.45f)), vec3((_e658 * (1f - _e812))));
}
let _e840 = phi_6544_;
let _e842 = phi_6543_;
let _e844 = mix(_e842, _e840, vec3(_e812));
phi_6546_ = _e844;
if _e670 {
param_41 = (_e636 + -0.21000001f);
param_42 = 0.05f;
let _e848 = (*p_4)[1u];
param_43 = _e848;
let _e849 = sqIn_f((&param_41), (&param_42), (&param_43));
phi_6546_ = mix(_e844, (vec3<f32>(0.17f, 0.22f, 0.3f) * dot(_e844, vec3<f32>(0.3f, 0.5f, 0.2f))), vec3((_e660 * _e849)));
}
let _e854 = phi_6546_;
phi_6545_ = _e854;
}
let _e856 = phi_6545_;
let _e857 = (*pw);
(*p_4) = _e857;
let _e858 = (*p_4)[0u];
let _e859 = (*post);
let _e862 = (*p_4)[1u];
let _e865 = (((_e858 + _e859) - 0.715f) + (0.07f * (_e862 - 0.36f)));
let _e866 = (*p_4)[1u];
let _e867 = (*yl);
let _e868 = (_e866 - _e867);
let _e875 = (*p_4)[1u];
param_44 = 0f;
param_45 = _e630;
param_46 = max(((abs((abs(_e865) - max((0.8f * _e868), 0f))) - 0.0065f) - (0.0015f * sin((_e875 * 31f)))), (_e868 - 0.025f));
let _e886 = sqIn_f((&param_44), (&param_45), (&param_46));
let _e889 = (*p_4)[1u];
let _e890 = (*yl);
param_47 = 0.0022f;
param_48 = _e630;
param_49 = abs((_e889 - _e890));
let _e893 = sqIn_f((&param_47), (&param_48), (&param_49));
return mix(mix(_e856, (vec3<f32>(0.27f, 0.21f, 0.17f) * (1f + (70f * clamp(_e865, -0.01f, 0.01f)))), vec3(_e886)), vec3<f32>(0.34f, 0.31f, 0.28f), vec3(_e893));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e588 = (*n);
return fract((sin((_e588 * 127.1f)) * 43758.547f));
}
fn sqFan_f(q_1: ptr<function, vec2<f32>>, g: ptr<function, vec2<f32>>) -> vec2<f32> {
var v: vec2<f32>;
var phi_6363_: f32;
var phi_6362_: i32;
var phi_6368_: f32;
var phi_6369_: f32;
var phi_6366_: f32;
var local: f32;
var local_1: f32;
(*g) = vec2<f32>(1f, 0f);
phi_6363_ = 9f;
phi_6362_ = 0i;
loop {
let _e591 = phi_6363_;
let _e593 = phi_6362_;
local = _e591;
phi_6369_ = 0f;
phi_6366_ = 0f;
if (_e593 < 4i) {
let _e596 = (*q_1)[1u];
let _e601 = (floor((_e596 * 4.255319f)) - select(0f, 1f, (_e593 < 2i)));
let _e605 = (_e601 - (floor((_e601 / 2f)) * 2f));
let _e607 = (_e605 * 0.125f);
let _e609 = (*q_1)[0u];
let _e617 = (*q_1);
let _e622 = (_e617 - vec2<f32>((((ceil(((_e609 - _e607) * 4f)) + select(0f, 1f, ((_e593 & 1i) == 0i))) * 0.25f) + _e607), (_e601 * 0.235f)));
v = _e622;
let _e623 = dot(_e622, _e622);
if ((_e623 < 0.1296f) || (_e593 == 3i)) {
let _e627 = sqrt(_e623);
let _e628 = (_e627 * 16.666668f);
let _e630 = floor((_e628 + 0.5f));
(*g) = ((_e622 / vec2(max(_e627, 0.001f))) * sign((_e630 - _e628)));
let _e641 = v[1u];
let _e643 = v[0u];
phi_6368_ = (abs((_e628 - _e630)) * 0.06f);
if (_e630 < 0.5f) {
phi_6368_ = 0.03f;
}
let _e653 = phi_6368_;
phi_6369_ = (((atan2(_e641, (_e643 - 0.0001f)) * max(_e630, 1f)) * 0.06f) + (_e630 * 0.37f));
phi_6366_ = _e653;
break;
}
local_1 = min(_e591, (sqrt(_e623) - 0.36f));
continue;
} else {
break;
}
continuing {
let _e668 = local_1;
phi_6363_ = _e668;
phi_6362_ = (_e593 + 1i);
}
}
let _e659 = phi_6369_;
let _e661 = phi_6366_;
let _e663 = local;
return vec2<f32>(min(_e663, _e661), _e659);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e588 = (*k);
(*k) = clamp(_e588, 0f, 4f);
let _e590 = (*k);
let _e592 = i32(floor(_e590));
let _e595 = given.uKind[_e592];
let _e600 = given.uKind[min((_e592 + 1i), 4i)];
let _e601 = (*k);
return mix(_e595, _e600, vec3(fract(_e601)));
}
fn sqCloth_f(l: ptr<function, vec2<f32>>, full: ptr<function, f32>, hue: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var k_1: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var phi_6381_: vec3<f32>;
var phi_6382_: vec3<f32>;
var phi_6383_: vec3<f32>;
var phi_6384_: vec3<f32>;
var phi_6385_: vec3<f32>;
var phi_6386_: vec3<f32>;
var phi_6387_: vec3<f32>;
var phi_6372_: vec3<f32>;
var phi_6373_: vec3<f32>;
var phi_6374_: vec3<f32>;
var phi_6375_: vec3<f32>;
var phi_6376_: vec3<f32>;
var phi_6377_: vec3<f32>;
var phi_6378_: vec3<f32>;
var phi_6379_: vec3<f32>;
var phi_6380_: vec3<f32>;
var phi_6388_: vec3<f32>;
let _e608 = sqSeed;
let _e611 = fract(((_e608 * 7.13f) + 0.17f));
let _e612 = sqSeed;
let _e614 = fract((_e612 * 31.7f));
let _e615 = (*px);
let _e618 = clamp((1.6f - (_e615 * 330f)), 0f, 1f);
let _e620 = (*l)[0u];
let _e623 = (*l)[1u];
param_50 = vec2<f32>((_e620 * 24f), (_e623 * 330f));
let _e626 = noise_f((&param_50));
let _e628 = ((_e626 - 0.5f) * _e618);
let _e629 = (*l);
let _e631 = sqSeed;
param_51 = ((_e629 * 6.5f) + vec2((_e631 * 50f)));
let _e635 = noise_f((&param_51));
let _e641 = clamp(((((_e635 * 0.8f) + (0.35f * _e628)) - 0.38f) * 2.8f), 0f, 1f);
let _e642 = sqDark;
if (_e642 > 0.5f) {
let _e644 = sqDark;
if (_e644 > 1.5f) {
phi_6384_ = vec3<f32>(0.7f, 0.17f, 0.12f);
} else {
if (_e611 < 0.3f) {
phi_6383_ = (vec3<f32>(0.13f, 0.18f, 0.29f) + vec3((0.06f * _e614)));
} else {
if (_e611 < 0.52f) {
phi_6382_ = (vec3<f32>(0.25f, 0.35f, 0.49f) + vec3((0.07f * _e614)));
} else {
if (_e611 < 0.74f) {
phi_6381_ = mix(vec3<f32>(0.58f, 0.13f, 0.11f), vec3<f32>(0.67f, 0.22f, 0.14f), vec3(_e614));
} else {
phi_6381_ = select(vec3<f32>(0.21f, 0.22f, 0.24f), vec3<f32>(0.3f, 0.24f, 0.2f), vec3((_e611 < 0.88f)));
}
let _e661 = phi_6381_;
phi_6382_ = _e661;
}
let _e663 = phi_6382_;
phi_6383_ = _e663;
}
let _e665 = phi_6383_;
phi_6384_ = _e665;
}
let _e667 = phi_6384_;
phi_6385_ = _e667;
if (_e611 < 0.52f) {
let _e669 = (*l)[0u];
let _e670 = (*l)[1u];
phi_6385_ = (_e667 + vec3(((0.035f * sin(((_e669 + _e670) * 620f))) * _e618)));
}
let _e679 = phi_6385_;
let _e682 = given.uOwn[3i];
phi_6387_ = _e679;
if (_e682 != 0f) {
if (_e682 > 0f) {
param_52 = floor((_e611 * 4.99f));
let _e687 = kindColour_f((&param_52));
phi_6386_ = (_e687 * (0.55f + (0.4f * _e614)));
} else {
let _e693 = given.uKind[0i];
phi_6386_ = (_e693 * (0.5f + (0.25f * _e614)));
}
let _e698 = phi_6386_;
phi_6387_ = mix(_e679, _e698, vec3(abs(_e682)));
}
let _e703 = phi_6387_;
phi_6388_ = mix((_e703 + vec3((0.1f * _e628))), ((_e703 * 0.7f) + vec3<f32>(0.21f, 0.2f, 0.2f)), vec3((_e641 * 0.5f)));
} else {
if (_e611 < 0.26f) {
phi_6375_ = (vec3<f32>(0.88f, 0.83f, 0.71f) - vec3((0.06f * _e614)));
} else {
if (_e611 < 0.46f) {
phi_6374_ = (vec3<f32>(0.79f, 0.56f, 0.21f) + vec3((0.04f * _e614)));
} else {
if (_e611 < 0.62f) {
phi_6373_ = (vec3<f32>(0.5f, 0.6f, 0.69f) + vec3((0.09f * _e614)));
} else {
if (_e611 < 0.76f) {
phi_6372_ = vec3<f32>(0.87f, 0.83f, 0.73f);
} else {
phi_6372_ = select(vec3<f32>(0.84f, 0.79f, 0.68f), vec3<f32>(0.8f, 0.5f, 0.42f), vec3((_e611 < 0.88f)));
}
let _e729 = phi_6372_;
phi_6373_ = _e729;
}
let _e731 = phi_6373_;
phi_6374_ = _e731;
}
let _e733 = phi_6374_;
phi_6375_ = _e733;
}
let _e735 = phi_6375_;
phi_6376_ = _e735;
if ((_e611 > 0.26f) && (_e611 < 0.46f)) {
let _e739 = (*l)[1u];
phi_6376_ = (_e735 * (1f + ((0.1f * sin((_e739 * 520f))) * _e618)));
}
let _e747 = phi_6376_;
phi_6377_ = _e747;
if ((_e611 > 0.62f) && (_e611 < 0.76f)) {
let _e751 = (*l)[1u];
let _e752 = (_e751 * 26f);
let _e753 = (*px);
let _e754 = (_e753 * 26f);
param_53 = 0.1f;
param_54 = _e754;
param_55 = abs((fract(_e752) - 0.5f));
let _e758 = sqIn_f((&param_53), (&param_54), (&param_55));
param_56 = 0.03f;
param_57 = _e754;
param_58 = abs((fract((_e752 + 0.2f)) - 0.5f));
let _e764 = sqIn_f((&param_56), (&param_57), (&param_58));
phi_6377_ = mix(_e747, vec3<f32>(0.28f, 0.36f, 0.5f), vec3(max((0.8f * _e758), (0.5f * _e764))));
}
let _e770 = phi_6377_;
phi_6378_ = _e770;
if (_e611 > 0.88f) {
let _e772 = (*l);
k_1 = abs((fract((_e772 * 21f)) - vec2<f32>(0.5f, 0.5f)));
let _e777 = (*px);
param_59 = 0.25f;
param_60 = (_e777 * 21f);
let _e780 = k_1[0u];
param_61 = _e780;
let _e781 = sqIn_f((&param_59), (&param_60), (&param_61));
let _e782 = (*px);
param_62 = 0.25f;
param_63 = (_e782 * 21f);
let _e785 = k_1[1u];
param_64 = _e785;
let _e786 = sqIn_f((&param_62), (&param_63), (&param_64));
phi_6378_ = mix(_e770, vec3<f32>(0.62f, 0.2f, 0.17f), vec3((0.45f * (_e781 + _e786))));
}
let _e792 = phi_6378_;
let _e795 = given.uOwn[3i];
phi_6380_ = _e792;
if (_e795 != 0f) {
if (_e795 > 0f) {
param_65 = floor((fract((_e611 + 0.31f)) * 4.99f));
let _e802 = kindColour_f((&param_65));
phi_6379_ = (_e802 * (0.85f + (0.3f * _e614)));
} else {
let _e808 = given.uKind[1i];
phi_6379_ = (mix(_e808, vec3<f32>(0.95f, 0.95f, 0.95f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.88f + (0.12f * _e614)));
}
let _e814 = phi_6379_;
phi_6380_ = mix(_e792, _e814, vec3(abs(_e795)));
}
let _e819 = phi_6380_;
phi_6388_ = mix((_e819 * (1f + (0.15f * _e628))), ((_e819 * 0.8f) + vec3<f32>(0.16f, 0.16f, 0.16f)), vec3((_e641 * 0.55f)));
}
let _e829 = phi_6388_;
let _e830 = dot(_e829, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e831 = vec3(_e830);
let _e836 = (*hue);
let _e842 = (*full);
return max(mix(((mix(_e829, _e831, vec3<f32>(0.34f, 0.34f, 0.34f)) * 0.88f) + vec3<f32>(0.09f, 0.09f, 0.09f)), (mix(mix(_e831, _e829, vec3<f32>(1.25f, 1.25f, 1.25f)), (_e836 * (0.25f + (0.95f * _e830))), vec3<f32>(0.5f, 0.5f, 0.5f)) * 1.06f), vec3(_e842)), vec3<f32>(0.01f, 0.01f, 0.01f));
}
fn sqH_f(n_1: ptr<function, f32>) -> f32 {
let _e588 = (*n_1);
(*n_1) = fract(((_e588 * 0.1031f) + 0.137f));
let _e592 = (*n_1);
let _e594 = (*n_1);
(*n_1) = (_e594 * (_e592 + 33.33f));
let _e596 = (*n_1);
let _e597 = (*n_1);
let _e599 = (*n_1);
(*n_1) = (_e599 * (_e596 + _e597));
let _e601 = (*n_1);
return fract(_e601);
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e588 = (*x_2);
let _e590 = (clamp(_e588, 0f, 1f) * 15f);
let _e592 = i32(floor(_e590));
let _e595 = given.uBands[_e592];
let _e600 = given.uBands[min((_e592 + 1i), 15i)];
return mix(_e595, _e600, fract(_e590));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_324_: bool;
var phi_331_: bool;
var phi_338_: bool;
let _e589 = (*uv)[0u];
let _e590 = (_e589 < 0f);
phi_324_ = _e590;
if !(_e590) {
let _e592 = (*uv)[0u];
phi_324_ = (_e592 > 1f);
}
let _e595 = phi_324_;
phi_331_ = _e595;
if !(_e595) {
let _e598 = (*uv)[1u];
phi_331_ = (_e598 < 0f);
}
let _e601 = phi_331_;
phi_338_ = _e601;
if !(_e601) {
let _e604 = (*uv)[1u];
phi_338_ = (_e604 > 1f);
}
let _e607 = phi_338_;
if _e607 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e608 = (*uv);
let _e609 = textureSample(uMapT, uMapS, _e608);
return _e609;
}
fn sqOther_f(q_2: ptr<function, vec2<f32>>, S: ptr<function, f32>) {
var c_6: vec2<f32>;
var f_1: vec2<f32>;
var param_66: vec2<f32>;
var turn_1: vec2<f32>;
var e_1: vec2<f32>;
var param_67: vec2<f32>;
var g_1: vec2<f32>;
var phi_6393_: vec2<f32>;
var phi_6394_: f32;
var phi_6389_: vec2<f32>;
var phi_6391_: f32;
let _e598 = given.uOwn[0i];
if (_e598 > 0f) {
let _e600 = (*q_2);
let _e601 = (*S);
let _e604 = floor((_e600 / vec2(_e601)));
c_6 = _e604;
let _e605 = (*q_2);
let _e606 = (*S);
f_1 = (fract((_e605 / vec2(_e606))) - vec2<f32>(0.5f, 0.5f));
let _e612 = sqWhich;
param_66 = ((_e604 + vec2<f32>(3.7f, 3.7f)) + vec2((_e612 * 50f)));
let _e616 = hash21_f((&param_66));
if (_e616 > (_e598 * 1.02f)) {
return;
}
let _e620 = c_6[0u];
let _e622 = c_6[1u];
let _e623 = (_e620 + _e622);
let _e630 = vec2<f32>(1f, select(-1f, 1f, ((_e623 - (floor((_e623 / 2f)) * 2f)) < 0.5f)));
turn_1 = _e630;
let _e631 = f_1;
let _e632 = dot(_e631, _e630);
let _e634 = select(0f, 1f, (_e632 > 0f));
e_1 = (vec2<f32>(0.5f, 0.5f) - abs(_e631));
let _e637 = (*S);
let _e639 = (abs(_e632) * 0.7071f);
let _e641 = e_1[0u];
let _e643 = e_1[1u];
sqD = (_e637 * min(_e639, min(_e641, _e643)));
let _e647 = e_1[0u];
let _e648 = e_1[1u];
if (_e639 < min(_e647, _e648)) {
phi_6393_ = ((-(_e630) * 0.7071f) * sign(_e632));
} else {
let _e655 = f_1;
let _e657 = e_1[0u];
let _e658 = e_1[1u];
let _e661 = e_1[0u];
let _e662 = e_1[1u];
phi_6393_ = (sign(_e655) * vec2<f32>(select(0f, 1f, (_e657 < _e658)), select(0f, 1f, (_e661 >= _e662))));
}
let _e668 = phi_6393_;
sqN = _e668;
let _e669 = c_6;
let _e675 = (*S);
sqMid = (((_e669 + vec2<f32>(0.5f, 0.5f)) + ((_e630 * (_e634 - 0.5f)) * 0.34f)) * _e675);
let _e678 = turn_1[1u];
if (_e678 > 0f) {
phi_6394_ = 0f;
} else {
let _e680 = c_6[0u];
phi_6394_ = (_e680 - (floor((_e680 / 2f)) * 2f));
}
let _e686 = phi_6394_;
let _e687 = (_e634 + _e686);
sqDark = (_e687 - (floor((_e687 / 2f)) * 2f));
sqSeed = fract(((_e616 * 7.3f) + (_e634 * 0.37f)));
sqLong = _e634;
} else {
let _e696 = (*q_2);
let _e697 = (*S);
let _e699 = (_e696 / vec2(_e697));
let _e704 = ((_e699 - (floor((_e699 / vec2<f32>(1f, 1.7320508f))) * vec2<f32>(1f, 1.7320508f))) - vec2<f32>(0.5f, 0.8660254f));
let _e705 = (_e699 - vec2<f32>(0.5f, 0.8660254f));
let _e710 = ((_e705 - (floor((_e705 / vec2<f32>(1f, 1.7320508f))) * vec2<f32>(1f, 1.7320508f))) - vec2<f32>(0.5f, 0.8660254f));
let _e715 = select(_e710, _e704, vec2((dot(_e704, _e704) < dot(_e710, _e710))));
f_1 = _e715;
let _e719 = floor((((_e699 - _e715) * 2f) + vec2<f32>(0.5f, 0.5f)));
c_6 = _e719;
let _e721 = sqWhich;
param_67 = ((_e719 + vec2<f32>(1.3f, 1.3f)) + vec2((_e721 * 50f)));
let _e725 = hash21_f((&param_67));
if (_e725 > (_e598 * -1.02f)) {
return;
}
let _e729 = f_1;
let _e730 = abs(_e729);
g_1 = _e730;
let _e731 = dot(_e730, vec2<f32>(0.5f, 0.8660254f));
let _e732 = (*S);
let _e734 = g_1[0u];
sqD = (_e732 * (0.5f - max(_e734, _e731)));
let _e738 = g_1[0u];
if (_e738 > _e731) {
let _e741 = f_1[0u];
phi_6389_ = vec2<f32>(sign(_e741), 0f);
} else {
let _e744 = f_1;
phi_6389_ = (vec2<f32>(0.5f, 0.8660254f) * sign((_e744 + vec2<f32>(0.00001f, 0.00001f))));
}
let _e749 = phi_6389_;
sqN = _e749;
let _e750 = f_1;
let _e752 = (*S);
sqMid = ((_e699 - _e750) * _e752);
if (fract((_e725 * 37f)) < 0.12f) {
phi_6391_ = 2f;
} else {
phi_6391_ = step(0.5f, fract((_e725 * 13.7f)));
}
let _e761 = phi_6391_;
sqDark = _e761;
sqSeed = fract((_e725 * 5.1f));
sqLong = step(0.5f, fract((_e725 * 3.3f)));
}
sqSew = -1f;
let _e767 = sqMid;
let _e768 = (*S);
sqLo = (_e767 - vec2((0.2f * _e768)));
let _e772 = sqMid;
let _e773 = (*S);
sqHi = (_e772 + vec2((0.2f * _e773)));
return;
}
fn sqBars_f(q_3: ptr<function, vec2<f32>>, ax: ptr<function, vec2<f32>>, w_1: ptr<function, f32>, seed: ptr<function, f32>) {
var param_68: f32;
var param_69: f32;
var param_70: f32;
var phi_557_: bool;
var phi_566_: bool;
var phi_6283_: f32;
var phi_598_: bool;
var phi_615_: bool;
var phi_6284_: f32;
var phi_6285_: f32;
let _e594 = (*q_3);
let _e595 = (*ax);
let _e596 = dot(_e594, _e595);
let _e597 = sqLo;
let _e598 = (*ax);
let _e599 = dot(_e597, _e598);
let _e600 = sqHi;
let _e601 = (*ax);
let _e602 = dot(_e600, _e601);
let _e603 = (*q_3);
let _e604 = sqLo;
let _e605 = sqHi;
let _e609 = (*ax);
let _e611 = dot((_e603 - ((_e604 + _e605) * 0.5f)), _e609.yx);
let _e612 = (_e602 - _e599);
let _e613 = (*w_1);
let _e617 = max(floor(((_e612 / _e613) + 0.5f)), 1f);
let _e618 = (_e612 / _e617);
phi_6285_ = 0f;
if (_e617 > 1.5f) {
let _e625 = clamp(floor((((_e596 - _e599) / _e618) + 0.5f)), 1f, (_e617 - 1f));
let _e626 = (*seed);
param_68 = (_e626 + (_e625 * 1.73f));
let _e629 = sqH_f((&param_68));
let _e634 = (_e599 + (_e618 * ((_e625 + (0.55f * _e629)) - 0.27f)));
let _e641 = ((_e596 - _e634) - ((0.13f * (fract((_e629 * 37f)) - 0.5f)) * _e611));
let _e643 = select(-1f, 1f, (_e641 > 0f));
let _e644 = (_e625 + _e643);
let _e645 = (*seed);
param_69 = (_e645 + (_e644 * 1.73f));
let _e648 = sqH_f((&param_69));
let _e653 = (_e599 + (_e618 * ((_e644 + (0.55f * _e648)) - 0.27f)));
let _e660 = ((_e596 - _e653) - ((0.13f * (fract((_e648 * 37f)) - 0.5f)) * _e611));
let _e661 = (_e644 > 0.5f);
phi_557_ = _e661;
if _e661 {
phi_557_ = (_e644 < (_e617 - 0.5f));
}
let _e665 = phi_557_;
phi_566_ = _e665;
if _e665 {
phi_566_ = ((_e660 * _e643) > 0f);
}
let _e669 = phi_566_;
let _e670 = select(_e634, _e653, _e669);
let _e671 = !(_e669);
if (_e665 && _e671) {
phi_6283_ = _e653;
} else {
phi_6283_ = select(_e599, _e602, (_e643 > 0f));
}
let _e676 = phi_6283_;
phi_598_ = _e671;
if _e671 {
let _e678 = sqD;
phi_598_ = (abs(_e641) < _e678);
}
let _e681 = phi_598_;
if _e681 {
sqD = abs(_e641);
let _e683 = (*ax);
sqN = (-(_e683) * _e643);
}
phi_615_ = _e665;
if _e665 {
let _e687 = sqD;
phi_615_ = (abs(_e660) < _e687);
}
let _e690 = phi_615_;
if _e690 {
sqD = abs(_e660);
let _e692 = (*ax);
if _e669 {
phi_6284_ = -(_e643);
} else {
phi_6284_ = _e643;
}
let _e695 = phi_6284_;
sqN = (_e692 * _e695);
}
let _e697 = (*ax);
let _e701 = sqLo;
sqLo = (_e701 + (_e697 * (min(_e670, _e676) - _e599)));
let _e703 = (*ax);
let _e707 = sqHi;
sqHi = (_e707 + (_e703 * (max(_e670, _e676) - _e602)));
phi_6285_ = ((_e625 + min(_e643, 0f)) + select(0f, _e643, _e669));
}
let _e714 = phi_6285_;
let _e715 = sqSeed;
let _e716 = (*seed);
param_70 = ((_e716 + (_e714 * 2.91f)) + 0.7f);
let _e720 = sqH_f((&param_70));
sqSeed = fract((_e715 + _e720));
let _e723 = (*seed);
let _e725 = (_e714 + floor(_e723));
sqDark = (_e725 - (floor((_e725 / 2f)) * 2f));
return;
}
fn sqPiece_f(q_4: ptr<function, vec2<f32>>) {
var c_7: vec4<f32>;
var o: vec2<f32>;
var param_71: f32;
var b: vec4<f32>;
var sz: vec2<f32>;
var w_2: vec4<f32>;
var d: vec4<f32>;
var a: vec4<f32>;
var z: vec4<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var r_1: vec2<f32>;
var k_2: vec2<f32>;
var phi_6287_: i32;
var phi_6286_: i32;
var phi_6288_: f32;
var phi_6292_: i32;
var phi_6293_: i32;
var phi_6320_: f32;
var phi_6318_: i32;
var phi_6295_: i32;
var phi_6296_: i32;
var phi_6297_: i32;
var phi_6319_: f32;
var phi_6317_: i32;
var phi_6347_: f32;
var phi_6345_: f32;
var phi_6346_: f32;
var phi_6344_: f32;
var phi_6361_: vec2<f32>;
var local_2: i32;
var local_3: f32;
var local_4: i32;
sqD = 9f;
sqSew = -1f;
let _e610 = sqWhich;
sqSeed = _e610;
sqDark = 0f;
sqN = vec2<f32>(1f, 0f);
let _e611 = sqA;
if _e611 {
sqLo = vec2<f32>(-2.2f, -1.5f);
sqHi = vec2<f32>(1.6f, 1.3f);
} else {
sqLo = vec2<f32>(-0.6f, -0.68f);
sqHi = vec2<f32>(0.6f, 0f);
}
let _e612 = sqA;
phi_6287_ = select(6i, 0i, _e612);
phi_6286_ = 0i;
loop {
let _e615 = phi_6287_;
let _e617 = phi_6286_;
phi_6292_ = _e615;
if (_e617 < 4i) {
let _e620 = table_0[_e615];
c_7 = _e620;
let _e622 = c_7[0u];
let _e624 = c_7[0u];
let _e625 = vec2<f32>((1f - _e622), _e624);
let _e626 = (*q_4);
let _e627 = sqLo;
let _e628 = sqHi;
o = ((_e626 - ((_e627 + _e628) * 0.5f)) * _e625.yx);
let _e634 = (*q_4);
let _e637 = c_7[1u];
let _e639 = c_7[1u];
param_71 = (_e639 * 91f);
let _e641 = sqH_f((&param_71));
let _e645 = o[0u];
let _e647 = o[1u];
let _e650 = ((dot(_e634, _e625) - _e637) - (((_e641 - 0.5f) * 0.12f) * (_e645 + _e647)));
let _e651 = abs(_e650);
let _e652 = sqD;
if (_e651 < _e652) {
sqD = _e651;
sqN = (-(_e625) * sign(_e650));
}
let _e657 = (_e650 > 0f);
if _e657 {
let _e658 = c_7[1u];
let _e659 = sqLo;
let _e663 = sqLo;
sqLo = (_e663 + (_e625 * (vec2(_e658) - _e659)));
} else {
let _e665 = c_7[1u];
let _e666 = sqHi;
let _e670 = sqHi;
sqHi = (_e670 + (_e625 * (vec2(_e665) - _e666)));
}
if _e657 {
let _e673 = c_7[3u];
phi_6288_ = _e673;
} else {
let _e675 = c_7[2u];
phi_6288_ = _e675;
}
let _e677 = phi_6288_;
let _e678 = i32(_e677);
local_2 = _e678;
if (_e678 > 19i) {
phi_6292_ = _e678;
break;
}
continue;
} else {
break;
}
continuing {
let _e960 = local_2;
phi_6287_ = _e960;
phi_6286_ = (_e617 + 1i);
}
}
let _e682 = phi_6292_;
let _e686 = table_1[clamp((_e682 - 20i), 0i, 12i)];
b = _e686;
let _e687 = sqLo;
let _e688 = sqHi;
sqMid = ((_e687 + _e688) * 0.5f);
let _e692 = b[2u];
let _e694 = b[0u];
if (_e694 > 1.5f) {
let _e696 = (*q_4);
let _e697 = sqMid;
phi_6293_ = 0i;
phi_6320_ = 0f;
phi_6318_ = 4i;
loop {
let _e700 = phi_6293_;
let _e702 = phi_6320_;
let _e704 = phi_6318_;
phi_6319_ = _e702;
phi_6317_ = _e704;
if (_e700 < 5i) {
let _e706 = sqHi;
let _e707 = sqLo;
sz = (_e706 - _e707);
let _e710 = sz[0u];
let _e712 = sz[1u];
let _e715 = b[1u];
if (min(_e710, _e712) < (_e715 * 3.2f)) {
phi_6319_ = _e702;
phi_6317_ = _e704;
break;
}
let _e718 = f32(_e700);
let _e722 = (vec4((_e692 + (_e718 * 7.7f))) + vec4<f32>(0f, 3.7f, 7.4f, 11.1f));
let _e728 = b[1u];
let _e735 = ((vec4<f32>(0.62f, 0.62f, 0.62f, 0.62f) + (fract((fract((_e722 * 0.618f)) * 17.31f)) * 0.8f)) * _e728);
w_2 = _e735;
let _e737 = (*q_4)[0u];
let _e739 = sqLo[0u];
let _e742 = sqHi[1u];
let _e744 = (*q_4)[1u];
let _e747 = sqHi[0u];
let _e748 = (*q_4)[0u];
let _e750 = (*q_4)[1u];
let _e752 = sqLo[1u];
let _e758 = ((vec4<f32>((_e737 - _e739), (_e742 - _e744), (_e747 - _e748), (_e750 - _e752)) - _e735) - (((fract(((_e722 * 0.317f) + vec4<f32>(0.1f, 0.1f, 0.1f, 0.1f))) * 0.15f) - vec4<f32>(0.075f, 0.075f, 0.075f, 0.075f)) * (_e696 - _e697).yxyx));
d = _e758;
a = abs(_e758);
let _e761 = d[0u];
local_3 = _e718;
if (_e761 < 0f) {
phi_6297_ = 0i;
} else {
let _e764 = d[1u];
if (_e764 < 0f) {
phi_6296_ = 1i;
} else {
let _e767 = d[2u];
if (_e767 < 0f) {
phi_6295_ = 2i;
} else {
let _e770 = d[3u];
phi_6295_ = select(4i, 3i, (_e770 < 0f));
}
let _e774 = phi_6295_;
phi_6296_ = _e774;
}
let _e776 = phi_6296_;
phi_6297_ = _e776;
}
let _e778 = phi_6297_;
let _e789 = a;
let _e790 = (_e789 + ((vec3<f32>(select(0f, 1f, (_e778 < 1i)), select(0f, 1f, (_e778 < 2i)), select(0f, 1f, (_e778 < 3i))).xxyz * 9f) * vec4<f32>(0f, 1f, 1f, 1f)));
a = _e790;
let _e792 = a[0u];
let _e794 = a[1u];
let _e797 = a[2u];
let _e799 = a[3u];
let _e801 = min(min(_e792, _e794), min(_e797, _e799));
z = (sign(_e758) * select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (_e790 == vec4(_e801))));
let _e807 = sqD;
local_4 = _e778;
if (_e801 < _e807) {
sqD = _e801;
let _e810 = z[2u];
let _e812 = z[0u];
let _e815 = z[1u];
let _e817 = z[3u];
sqN = vec2<f32>((_e810 - _e812), (_e815 - _e817));
}
if (_e778 == 0i) {
let _e821 = sqLo[0u];
let _e823 = w_2[0u];
sqHi[0u] = (_e821 + _e823);
} else {
let _e826 = w_2[0u];
let _e827 = sqLo[0u];
sqLo[0u] = (_e827 + _e826);
}
if (_e778 == 1i) {
let _e830 = sqHi[1u];
let _e832 = w_2[1u];
sqLo[1u] = (_e830 - _e832);
} else {
if (_e778 > 1i) {
let _e836 = w_2[1u];
let _e837 = sqHi[1u];
sqHi[1u] = (_e837 - _e836);
}
}
if (_e778 == 2i) {
let _e840 = sqHi[0u];
let _e842 = w_2[2u];
sqLo[0u] = (_e840 - _e842);
} else {
if (_e778 > 2i) {
let _e846 = w_2[2u];
let _e847 = sqHi[0u];
sqHi[0u] = (_e847 - _e846);
}
}
if (_e778 == 3i) {
let _e850 = sqLo[1u];
let _e852 = w_2[3u];
sqHi[1u] = (_e850 + _e852);
} else {
if (_e778 > 3i) {
let _e856 = w_2[3u];
let _e857 = sqLo[1u];
sqLo[1u] = (_e857 + _e856);
}
}
if (_e778 < 4i) {
phi_6319_ = _e718;
phi_6317_ = _e778;
break;
}
continue;
} else {
break;
}
continuing {
phi_6293_ = (_e700 + 1i);
let _e967 = local_3;
phi_6320_ = _e967;
let _e970 = local_4;
phi_6318_ = _e970;
}
}
let _e862 = phi_6319_;
let _e864 = phi_6317_;
sqLong = (1f - f32((_e864 & 1i)));
if (_e864 < 4i) {
let _e871 = (_e862 + select(1f, 0f, (_e864 < 2i)));
phi_6347_ = (_e871 - (floor((_e871 / 2f)) * 2f));
phi_6345_ = (_e692 + ((_e862 * 5.3f) + (f32(_e864) * 2.3f)));
} else {
sqSeed = 0.47f;
sqDark = 2f;
b[3u] = 0f;
phi_6347_ = -1f;
phi_6345_ = _e692;
}
let _e883 = phi_6347_;
let _e885 = phi_6345_;
phi_6346_ = _e883;
phi_6344_ = _e885;
} else {
let _e886 = b[0u];
let _e888 = b[0u];
let _e890 = (*q_4);
param_72 = _e890;
param_73 = vec2<f32>((1f - _e886), _e888);
let _e892 = b[1u];
param_74 = _e892;
param_75 = _e692;
sqBars_f((&param_72), (&param_73), (&param_74), (&param_75));
let _e893 = b[0u];
sqLong = (1f - _e893);
let _e895 = sqDark;
let _e896 = sqSeed;
phi_6346_ = _e895;
phi_6344_ = (floor((_e896 * 47f)) + 1f);
}
let _e901 = phi_6346_;
let _e903 = phi_6344_;
let _e905 = b[3u];
if (_e905 > 0f) {
let _e907 = sqLong;
let _e909 = sqLong;
let _e911 = (*q_4);
param_76 = _e911;
param_77 = vec2<f32>((1f - _e907), _e909);
let _e912 = b[3u];
param_78 = _e912;
param_79 = _e903;
sqBars_f((&param_76), (&param_77), (&param_78), (&param_79));
let _e913 = sqSeed;
param_80 = (_e913 * 91f);
let _e915 = sqH_f((&param_80));
if (_e915 < 0.85f) {
sqDark = _e901;
}
}
let _e917 = sqA;
let _e919 = select(vec2<f32>(0.02f, -0.44f), vec2<f32>(-0.5f, -0.3f), vec2(_e917));
let _e920 = (*q_4);
let _e921 = (_e920 - _e919);
r_1 = _e921;
let _e923 = r_1[1u];
let _e925 = r_1[0u];
let _e930 = given.uVar;
let _e934 = (_e921 + ((vec2<f32>(_e923, -(_e925)) * 0.13f) * ((_e930 * 2f) - 1f)));
r_1 = _e934;
k_2 = (vec2<f32>(0.07f, 0.058f) - abs(_e934));
let _e938 = k_2[0u];
let _e940 = k_2[1u];
let _e941 = min(_e938, _e940);
if (_e941 > 0f) {
sqSew = _e941;
sqD = _e941;
let _e943 = k_2[0u];
let _e944 = k_2[1u];
if (_e943 < _e944) {
let _e946 = r_1[0u];
phi_6361_ = vec2<f32>(sign(_e946), 0f);
} else {
let _e949 = r_1[1u];
phi_6361_ = vec2<f32>(0f, sign(_e949));
}
let _e953 = phi_6361_;
sqN = _e953;
sqSeed = (0.83f - (0.71f * _e930));
sqDark = _e930;
sqLong = 0f;
sqMid = _e919;
sqLo = (_e919 - vec2<f32>(0.07f, 0.058f));
sqHi = (_e919 + vec2<f32>(0.07f, 0.058f));
}
return;
}
fn sqQuilt_f(q_5: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> vec3<f32> {
var param_81: vec2<f32>;
var w_3: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var mid: vec2<f32>;
var uv_1: vec2<f32>;
var pc: vec4<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var l_1: vec2<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: f32;
var f_2: vec2<f32>;
var g_2: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var bq: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var m: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var n_2: vec2<f32>;
var m_1: vec2<f32>;
var over: vec2<f32>;
var param_111: f32;
var param_112: f32;
var d_1: vec2<f32>;
var al: vec2<f32>;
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
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var phi_6397_: vec2<f32>;
var phi_6398_: vec2<f32>;
var phi_6401_: vec2<f32>;
var phi_6402_: vec2<f32>;
var phi_6407_: vec3<f32>;
var phi_6406_: f32;
var phi_6408_: vec2<f32>;
var phi_2614_: bool;
var phi_6409_: f32;
var phi_6412_: f32;
var phi_6436_: vec3<f32>;
let _e649 = (*q_5);
let _e655 = (*q_5);
let _e660 = ((sin(((_e649.yx * 9f) + vec2<f32>(1f, 4f))) * 0.006f) + (sin((_e655.yx * 37f)) * 0.002f));
let _e663 = given.uOwn[1i];
if (_e663 == 0f) {
let _e665 = (*q_5);
param_81 = (_e665 + _e660);
sqPiece_f((&param_81));
} else {
let _e668 = exp2((_e663 * 1.1f));
let _e669 = sqA;
let _e671 = select(vec2<f32>(0f, -0.34f), vec2<f32>(-0.2f, 0f), vec2(_e669));
let _e672 = sqA;
let _e674 = select(vec2<f32>(0.6f, 0.34f), vec2<f32>(1.4f, 1.25f), vec2(_e672));
let _e675 = (*q_5);
let _e679 = ((((_e675 + _e660) - _e671) * _e668) + _e674);
let _e680 = (_e668 > 1f);
if _e680 {
let _e681 = (_e674 * 4f);
phi_6397_ = ((_e679 - (floor((_e679 / _e681)) * _e681)) - (_e674 * 2f));
} else {
phi_6397_ = _e679;
}
let _e689 = phi_6397_;
w_3 = _e689;
if _e680 {
let _e691 = w_3[0u];
let _e695 = w_3[1u];
phi_6398_ = vec2<f32>(select(1f, -1f, (_e691 < 0f)), select(1f, -1f, (_e695 < 0f)));
} else {
phi_6398_ = vec2<f32>(1f, 1f);
}
let _e700 = phi_6398_;
param_82 = (((_e689 * _e700) - _e674) + _e671);
sqPiece_f((&param_82));
let _e704 = sqN;
sqN = (_e704 * _e700);
let _e706 = sqD;
sqD = (_e706 / _e668);
let _e708 = sqSew;
sqSew = (_e708 / _e668);
let _e712 = vec2(_e668);
let _e713 = (_e700 / _e712);
let _e719 = ((((_e674 * _e713) + (((_e679 - _e689) - _e674) / _e712)) + _e671) - (_e671 * _e713));
let _e720 = sqMid;
sqMid = ((_e720 * _e713) + _e719);
let _e723 = sqLo;
sqLo = ((_e723 * _e713) + _e719);
let _e726 = sqHi;
sqHi = ((_e726 * _e713) + _e719);
let _e729 = sqMid;
let _e730 = sqLo;
let _e731 = sqHi;
sqMid = mix(_e729, ((_e730 + _e731) * 0.5f), vec2(min((abs(_e663) * 4f), 1f)));
}
let _e741 = given.uOwn[0i];
if (_e741 != 0f) {
let _e743 = (*q_5);
let _e745 = sqA;
param_83 = (_e743 + _e660);
param_84 = (select(0.15f, 0.27f, _e745) * exp2(-(_e663)));
sqOther_f((&param_83), (&param_84));
}
let _e750 = sqLo;
let _e751 = sqHi;
let _e753 = ((_e750 + _e751) * 0.5f);
mid = _e753;
let _e754 = sqA;
if _e754 {
let _e756 = mid[0u];
let _e760 = mid[1u];
phi_6401_ = vec2<f32>(((_e756 + 1.15f) * 0.4761905f), ((0.95f - _e760) * 0.64516133f));
} else {
let _e765 = mid[0u];
let _e769 = mid[1u];
phi_6401_ = vec2<f32>(((_e765 + 0.62f) * 0.8064516f), (_e769 * -1.4285715f));
}
let _e774 = phi_6401_;
uv_1 = _e774;
param_85 = clamp(_e774, vec2<f32>(0.03f, 0.03f), vec2<f32>(0.97f, 0.97f));
let _e776 = piece_f((&param_85));
pc = _e776;
let _e778 = uv_1[1u];
param_86 = clamp((1f - _e778), 0f, 1f);
let _e781 = band_f((&param_86));
let _e784 = pc[3u];
let _e787 = (_e776.xyz / vec3(max(_e784, 0.02f)));
let _e791 = pc[3u];
let _e795 = mix(vec3<f32>(0.6f, 0.6f, 0.6f), mix(vec3(dot(_e787, vec3<f32>(0.333f, 0.333f, 0.333f))), _e787, vec3<f32>(0.85f, 0.85f, 0.85f)), vec3(clamp((_e791 * 50f), 0f, 1f)));
let _e796 = pc[3u];
let _e798 = given.uEnergy;
let _e802 = clamp((_e796 * (1.1f + (1.2f * _e798))), 0f, 1f);
let _e806 = ((1f + (0.7f * _e802)) + (0.8f * _e781));
let _e807 = sqLong;
if (_e807 > 0.5f) {
let _e809 = (*q_5);
phi_6402_ = _e809.yx;
} else {
let _e811 = (*q_5);
phi_6402_ = _e811;
}
let _e813 = phi_6402_;
l_1 = _e813;
let _e814 = sqSeed;
param_87 = (_e814 * 77f);
let _e816 = sqH_f((&param_87));
let _e820 = l_1[1u];
let _e822 = l_1[0u];
let _e827 = sqA;
let _e830 = sqSeed;
l_1 = (((_e813 + (vec2<f32>(_e820, -(_e822)) * ((_e816 - 0.5f) * 0.16f))) * select(1.7f, 1f, _e827)) + vec2((_e830 * 9f)));
let _e835 = given.uHits;
let _e836 = (_e835 > 0f);
phi_6407_ = _e795;
phi_6406_ = 0f;
if _e836 {
let _e837 = sqMid;
let _e838 = sqA;
let _e843 = given.uTime;
let _e847 = ((_e837 - select(vec2<f32>(0f, -0.36f), vec2<f32>(-0.1f, 0.15f), vec2(_e838))) - (vec2<f32>(0.35f, 0.2f) * sin((vec2<f32>(0.11f, 0.083f) * _e843))));
let _e850 = sqA;
let _e854 = (_e835 * exp((-(dot(_e847, _e847)) * select(30f, 16f, _e850))));
let _e857 = given.uKind[4i];
phi_6407_ = mix(_e795, _e857, vec3((_e854 * 0.6f)));
phi_6406_ = _e854;
}
let _e862 = phi_6407_;
let _e864 = phi_6406_;
let _e870 = clamp(((_e802 + ((0.25f * _e781) * _e798)) + (_e864 * 0.6f)), 0f, 1f);
let _e871 = l_1;
param_88 = _e871;
param_89 = _e870;
param_90 = _e862;
let _e872 = (*px_1);
param_91 = _e872;
let _e873 = sqCloth_f((&param_88), (&param_89), (&param_90), (&param_91));
let _e876 = (_e873 * (1f + (0.55f * _e864)));
let _e877 = sqA;
if _e877 {
let _e878 = (*q_5);
phi_6408_ = (_e878 + (_e660.yx * 2f));
} else {
let _e882 = (*q_5);
phi_6408_ = (((_e882 * 1.9f) + (_e660.yx * 4f)) + vec2<f32>(0.3f, 0.1f));
}
let _e889 = phi_6408_;
param_92 = _e889;
let _e890 = sqFan_f((&param_92), (&param_93));
let _e891 = param_93;
g_2 = _e891;
f_2 = _e890;
let _e893 = given.uVar;
if (_e893 > 0.5f) {
let _e895 = f_2;
f_2 = (_e895 * vec2<f32>(0.5263158f, 0.5263158f));
}
let _e897 = sqA;
let _e898 = select(0.62f, 1f, _e897);
let _e900 = f_2[0u];
let _e902 = (0.011f * _e898);
let _e904 = exp((-(_e900) / _e902));
let _e905 = sqD;
let _e908 = exp((-(_e905) / _e902));
let _e911 = given.uOwn[6i];
let _e912 = (_e911 != 0f);
phi_2614_ = _e912;
if !(_e912) {
let _e916 = given.uOwn[2i];
phi_2614_ = (_e916 > 0f);
}
let _e919 = phi_2614_;
phi_6412_ = _e904;
if _e919 {
if (_e911 < 0f) {
phi_6409_ = -(_e911);
} else {
phi_6409_ = (0.6f * _e911);
}
let _e924 = phi_6409_;
let _e927 = given.uOwn[2i];
phi_6412_ = (_e904 * (1f - max(_e924, (0.8f * _e927))));
}
let _e933 = phi_6412_;
let _e937 = f_2[1u];
let _e940 = f_2[0u];
param_94 = vec2<f32>(((_e937 * 95f) / _e898), (_e940 * 26f));
let _e943 = noise_f((&param_94));
let _e945 = (*q_5);
param_95 = (((_e945 * 55f) / vec2(_e898)) + vec2<f32>(4f, 4f));
let _e950 = noise_f((&param_95));
let _e951 = (_e950 - 0.5f);
let _e953 = sqN[1u];
let _e955 = sqN[0u];
let _e957 = vec2<f32>(_e953, -(_e955));
let _e960 = sqN;
let _e967 = g_2[1u];
let _e970 = g_2[0u];
sqSl = ((-((((_e891 * _e933) * 0.42f) + ((_e960 * _e908) * 0.6f))) * _e806) + (((((vec2<f32>(-(_e967), _e970) * (_e943 - 0.5f)) * 0.6f) * sqrt(_e933)) + (vec2<f32>(_e951, (0.5f - _e943)) * 0.2f)) * _e806));
let _e981 = (*q_5);
let _e991 = sqSl;
sqSl = (_e991 + (((_e957 * sin((((dot(_e981, _e957) * 190f) / _e898) + (9f * _e951)))) * 0.22f) * sqrt(_e908)));
if _e836 {
let _e993 = (*q_5);
let _e994 = sqMid;
let _e995 = (_e993 - _e994);
bq = _e995;
let _e997 = (length(_e995) + 0.001f);
let _e1001 = bq[1u];
let _e1004 = bq[0u];
let _e1006 = bq[1u];
let _e1007 = bq[0u];
let _e1024 = sqSl;
sqSl = (_e1024 + (((((((vec2<f32>(-(_e1001), _e1004) * sin(((atan2(_e1006, (_e1007 - 0.0001f)) * 15f) + (2f * _e951)))) * smoothstep(0.02f, 0.14f, _e997)) * 0.5f) + (_e995 * 0.4f)) / vec2(_e997)) * (4f * (1f - _e835))) * _e864));
}
let _e1027 = (*px_1);
let _e1029 = ((0.0021f * _e898) + (0.15f * _e1027));
let _e1030 = f_2[1u];
param_96 = 0.3f;
param_97 = 0.03f;
param_98 = abs((fract((_e1030 / (0.021f * _e898))) - 0.5f));
let _e1036 = sqIn_f((&param_96), (&param_97), (&param_98));
param_99 = _e1029;
let _e1037 = (*px_1);
param_100 = _e1037;
let _e1038 = f_2[0u];
param_101 = _e1038;
let _e1039 = sqIn_f((&param_99), (&param_100), (&param_101));
sqSt = (_e1039 * _e1036);
let _e1041 = sqSew;
if (_e1041 > 0f) {
let _e1043 = (*q_5);
m = ((_e1043 - _e753) / vec2((0.018f * _e898)));
let _e1049 = m[0u];
let _e1051 = m[1u];
let _e1052 = floor(_e1051);
let _e1062 = m[1u];
param_102 = _e1029;
let _e1068 = (*px_1);
param_103 = _e1068;
param_104 = ((abs((fract(_e1062) - 0.5f)) * 0.018f) * _e898);
let _e1069 = sqIn_f((&param_102), (&param_103), (&param_104));
param_105 = 0.29f;
param_106 = 0.03f;
param_107 = abs((fract((_e1049 + (0.5f * (_e1052 - (floor((_e1052 / 2f)) * 2f))))) - 0.5f));
let _e1070 = sqIn_f((&param_105), (&param_106), (&param_107));
let _e1072 = (0.008f * _e898);
let _e1073 = sqSew;
let _e1076 = sqSew;
param_108 = _e1029;
let _e1079 = (*px_1);
param_109 = _e1079;
param_110 = abs((_e1076 - _e1072));
let _e1080 = sqIn_f((&param_108), (&param_109), (&param_110));
sqSt = max(((_e1069 * _e1070) * step(_e1072, _e1073)), (_e1080 * _e1036));
}
sqGr = ((1f - (0.28f * _e933)) - (0.4f * _e908));
if (_e911 > 0f) {
let _e1088 = (0.044f * _e898);
let _e1089 = (*q_5);
let _e1091 = (_e1089 / vec2(_e1088));
let _e1093 = floor((_e1091 + vec2<f32>(0.5f, 0.5f)));
n_2 = _e1093;
m_1 = floor(_e1091);
let _e1096 = m_1[1u];
let _e1098 = n_2[0u];
param_111 = (_e1098 + 40f);
let _e1100 = hash11_f((&param_111));
let _e1103 = (_e1096 + floor((2f * _e1100)));
let _e1109 = m_1[0u];
let _e1111 = n_2[1u];
param_112 = (_e1111 + 7f);
let _e1113 = hash11_f((&param_112));
let _e1116 = (_e1109 + floor((2f * _e1113)));
over = vec2<f32>((_e1103 - (floor((_e1103 / 2f)) * 2f)), (_e1116 - (floor((_e1116 / 2f)) * 2f)));
d_1 = abs((_e1091 - _e1093));
al = abs((fract(_e1091.yx) - vec2<f32>(0.5f, 0.5f)));
let _e1128 = (*px_1);
let _e1129 = (_e1128 / _e1088);
param_113 = 0.13f;
param_114 = _e1129;
let _e1131 = d_1[0u];
param_115 = _e1131;
let _e1132 = sqIn_f((&param_113), (&param_114), (&param_115));
let _e1133 = (_e1129 + 0.05f);
param_116 = 0.43f;
param_117 = _e1133;
let _e1135 = al[0u];
param_118 = _e1135;
let _e1136 = sqIn_f((&param_116), (&param_117), (&param_118));
let _e1139 = over[0u];
param_119 = 0.13f;
param_120 = _e1129;
let _e1142 = d_1[1u];
param_121 = _e1142;
let _e1143 = sqIn_f((&param_119), (&param_120), (&param_121));
param_122 = 0.43f;
param_123 = _e1133;
let _e1145 = al[1u];
param_124 = _e1145;
let _e1146 = sqIn_f((&param_122), (&param_123), (&param_124));
let _e1149 = over[1u];
let _e1152 = sqSt;
sqSt = mix(_e1152, max(((_e1132 * _e1136) * _e1139), ((_e1143 * _e1146) * _e1149)), _e911);
} else {
if (_e911 < 0f) {
let _e1155 = sqA;
let _e1162 = given.uOwn[7i];
let _e1167 = sqD;
let _e1170 = exp((-(_e1167) / ((select(0.02f, 0.04f, _e1155) * exp2((-0.3f * _e663))) * (1f + (0.7f * min(_e1162, 0f))))));
let _e1171 = sqSl;
let _e1172 = sqN;
let _e1181 = sqSl;
sqSl = mix(_e1171, ((((-(_e1172) * _e1170) * 1.35f) * ((1f + (0.4f * _e781)) + (0.3f * _e870))) + (_e1181 * 0.4f)), vec2(-(_e911)));
let _e1191 = sqGr;
sqGr = (_e1191 * (1f + (((_e911 * 0.55f) * _e1170) * _e1170)));
let _e1194 = sqSt;
sqSt = (_e1194 * (1f + _e911));
}
}
let _e1198 = given.uOwn[2i];
phi_6436_ = _e876;
if (_e1198 < 0f) {
let _e1200 = dot(_e876, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e1211 = l_1;
param_125 = (_e1211 * vec2<f32>(9f, 3f));
let _e1213 = noise_f((&param_125));
let _e1214 = l_1;
param_126 = ((_e1214.yx * vec2<f32>(4f, 12f)) + vec2<f32>(8f, 8f));
let _e1218 = noise_f((&param_126));
let _e1222 = sqSl;
sqSl = (_e1222 + ((vec2<f32>(_e1213, _e1218) - vec2<f32>(0.5f, 0.5f)) * (_e1198 * -0.14f)));
phi_6436_ = mix(_e876, (max(mix(vec3(_e1200), _e876, vec3<f32>(1.45f, 1.45f, 1.45f)), vec3<f32>(0.01f, 0.01f, 0.01f)) * (0.35f + (0.65f * _e1200))), vec3(-(_e1198)));
}
let _e1225 = phi_6436_;
return _e1225;
}
fn sqLine_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_6: vec2<f32>;
var in2_: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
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
var param_146: f32;
var param_147: f32;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var m_2: vec2<f32>;
var e_2: vec2<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var phi_6547_: f32;
var phi_6564_: f32;
var phi_6556_: f32;
var phi_6550_: f32;
var phi_6548_: f32;
var phi_6553_: f32;
var phi_6578_: vec3<f32>;
var phi_6559_: f32;
var phi_5117_: bool;
var phi_6567_: vec3<f32>;
var phi_6575_: vec3<f32>;
var phi_6579_: f32;
var phi_6581_: vec3<f32>;
var phi_6583_: vec3<f32>;
var phi_6594_: vec3<f32>;
var phi_6595_: vec3<f32>;
var phi_6608_: vec3<f32>;
var phi_6609_: vec3<f32>;
var phi_6606_: i32;
var phi_6607_: vec3<f32>;
var phi_6614_: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
let _e623 = given.uRes[1u];
let _e624 = (1f / _e623);
let _e626 = given.uTime;
let _e629 = given.uTravel;
let _e631 = ((_e626 * 0.42f) + (_e629 * 0.12f));
let _e632 = (*p_5);
let _e635 = given.uOwn[7i];
let _e636 = max(_e635, 0f);
let _e639 = given.uOwn[5i];
phi_6547_ = _e624;
if (_e639 > 0f) {
let _e641 = (*p_5);
let _e642 = (*p_5);
(*p_5) = mix(_e641, ((_e642 * 0.46f) + vec2<f32>(-0.02f, 0.06f)), vec2(_e639));
phi_6547_ = (_e624 * (1f - (0.54f * _e639)));
}
let _e651 = phi_6547_;
phi_6564_ = 0f;
phi_6556_ = _e651;
if (_e639 < 0f) {
let _e654 = (1f - (1.35f * _e639));
let _e655 = (*p_5);
(*p_5) = (_e655 * _e654);
let _e659 = (*p_5)[1u];
(*p_5)[1u] = (_e659 - (0.2f * _e639));
let _e662 = (*p_5)[1u];
let _e664 = max((0.4f - _e662), 0f);
let _e666 = (*p_5)[0u];
let _e674 = floor((((_e666 + 0.66f) - (((0.12f * _e664) * _e664) * step(_e664, 0.9f))) * 0.75757575f));
let _e675 = (1.32f * _e674);
if (_e674 != 0f) {
sqWhich = fract((0.137f + (0.618f * _e674)));
let _e680 = (*p_5)[0u];
(*p_5)[0u] = (_e680 - _e675);
}
phi_6564_ = _e675;
phi_6556_ = (_e651 * _e654);
}
let _e683 = phi_6564_;
let _e685 = phi_6556_;
let _e693 = (0.5f + ((0.5f * sin((_e626 * 0.13f))) * sin(((_e626 * 0.083f) + 1f))));
let _e695 = (*p_5)[0u];
let _e697 = (*p_5)[0u];
let _e700 = (*p_5)[0u];
let _e705 = ((0.36f + ((0.022f * _e695) * _e697)) - ((0.02f * _e700) * (1f + min(_e639, 0f))));
let _e707 = (*p_5)[1u];
let _e708 = (_e705 - _e707);
let _e710 = clamp((_e708 * 1.4285715f), 0f, 1f);
let _e711 = (*p_5)[0u];
let _e716 = (_e711 - ((_e708 * _e708) * (0.1f + (0.06f * _e693))));
let _e721 = (((_e716 * 11f) - (_e631 * 2f)) + (_e708 * 2.6f));
let _e726 = (((_e716 * 23f) - (_e631 * 2.9f)) - (_e708 * 4f));
let _e730 = given.uLevel;
let _e733 = (_e710 * ((0.5f + (0.3f * _e693)) + (0.25f * _e730)));
let _e735 = given.uCue;
let _e740 = (_e716 - mix(-0.6f, 0.45f, _e735));
let _e744 = exp(((-(_e740) * _e740) * 14f));
let _e745 = (((4f * _e735) * (1f - _e735)) * _e744);
let _e746 = (_e636 > 0f);
phi_6550_ = _e716;
phi_6548_ = _e733;
if _e746 {
phi_6550_ = (_e716 + ((_e636 * _e708) * (0.26f + (0.1f * sin(((_e631 * 1.3f) + (_e708 * 3f)))))));
phi_6548_ = (_e733 * (1f + (1.4f * _e636)));
}
let _e760 = phi_6550_;
let _e762 = phi_6548_;
let _e772 = (*p_5)[0u];
let _e773 = (_e772 + 0.56f);
let _e775 = ((_e773 * 4.4642854f) + 0.5f);
let _e777 = (fract(_e775) - 0.5f);
let _e789 = (((_e762 * (cos(_e721) + (0.4f * cos(_e726)))) - (((_e745 * _e740) * 6f) * _e710)) - ((0.5f * sin((_e773 * 28.049932f))) * exp((_e708 * -6f))));
phi_6553_ = _e708;
if _e746 {
phi_6553_ = (_e708 * (1f + ((_e636 * (0.3f + (0.2f * sin(((_e760 * 4f) - (_e631 * 1.7f)))))) * smoothstep(0f, 0.6f, _e708))));
}
let _e802 = phi_6553_;
let _e820 = vec2<f32>((_e760 + ((0.02f * _e762) * (sin(_e721) + (0.3f * sin(_e726))))), (-((_e802 - (0.016f * sin((3.1415927f * abs(_e777)))))) * ((1f + ((0.05f * _e762) * sin((_e721 - 0.6f)))) + (0.05f * _e745))));
q_6 = _e820;
let _e822 = q_6[0u];
let _e824 = q_6[1u];
let _e831 = q_6[1u];
let _e833 = q_6[0u];
let _e838 = q_6[1u];
in2_ = vec2<f32>((0.6f - abs((_e822 + (0.002f * sin((_e824 * 40f)))))), min(-(_e831), ((0.68f + (0.004f * sin((_e833 * 30f)))) + _e838)));
let _e843 = in2_[0u];
let _e845 = in2_[1u];
let _e846 = min(_e843, _e845);
let _e847 = (_e635 < 0f);
phi_6578_ = vec3<f32>(0f, 0f, 0f);
phi_6559_ = _e846;
if _e847 {
param_127 = _e820;
param_128 = _e685;
let _e848 = sqQuilt_f((&param_127), (&param_128));
let _e849 = sqD;
phi_6578_ = _e848;
phi_6559_ = min(_e846, (_e849 + (0.016f * _e635)));
}
let _e854 = phi_6578_;
let _e856 = phi_6559_;
param_129 = 0f;
param_130 = _e685;
param_131 = _e856;
let _e857 = sqIn_f((&param_129), (&param_130), (&param_131));
let _e858 = (1f - _e857);
let _e859 = (_e858 < 1f);
phi_5117_ = _e859;
if !(_e859) {
let _e863 = given.uOwn[2i];
phi_5117_ = (_e863 > 0f);
}
let _e866 = phi_5117_;
if _e866 {
param_132 = _e632;
let _e867 = (*p_5);
param_133 = _e867;
param_134 = _e705;
param_135 = _e683;
let _e868 = sqYard_f((&param_132), (&param_133), (&param_134), (&param_135));
phi_6567_ = _e868;
} else {
phi_6567_ = vec3<f32>(0f, 0f, 0f);
}
let _e870 = phi_6567_;
phi_6608_ = _e870;
if (_e858 > 0f) {
phi_6575_ = _e854;
if (_e635 >= 0f) {
param_136 = _e820;
param_137 = _e685;
let _e873 = sqQuilt_f((&param_136), (&param_137));
phi_6575_ = _e873;
}
let _e875 = phi_6575_;
let _e876 = (*p_5);
let _e877 = (_e876 - vec2<f32>(0.36f, 0.16f));
let _e878 = dot(_e877, _e877);
let _e881 = exp((_e878 * -2.6f));
let _e883 = given.uTone;
let _e887 = sqSl[0u];
let _e891 = sqSl[1u];
let _e897 = clamp(dot(normalize(vec3<f32>(((-0.9f * _e789) - (0.8f * _e887)), (0.12f - (0.8f * _e891)), 1f)), vec3<f32>(0.7f, 0.3f, 0.65f)), 0f, 1f);
param_138 = 0.0115f;
param_139 = _e685;
param_140 = _e856;
let _e898 = sqIn_f((&param_138), (&param_139), (&param_140));
phi_6579_ = _e898;
if _e847 {
phi_6579_ = (_e898 * (1f + _e635));
}
let _e902 = phi_6579_;
let _e905 = given.uKind[0i];
let _e909 = given.uOwn[3i];
let _e914 = mix(_e875, mix(vec3<f32>(0.5f, 0.17f, 0.14f), (_e905 * 0.75f), vec3(abs(_e909))), vec3(_e902));
param_141 = 0.0075f;
param_142 = _e685;
let _e915 = sqD;
param_143 = _e915;
let _e916 = sqIn_f((&param_141), (&param_142), (&param_143));
let _e924 = clamp((0.6f + ((1.5f * mix(0.7f, 1.3f, _e883)) * _e789)), 0f, 1f);
let _e941 = given.uMic;
let _e944 = ((((((_e914 * mix(_e914, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f))) * vec3<f32>(1.35f, 1.16f, 0.84f)) * (0.32f + (1.05f * _e881))) * (0.35f + (0.85f * _e924))) * ((1f - (0.45f * _e916)) - (0.2f * _e902))) * (((1f + (0.15f * _e730)) + ((0.9f * _e735) * _e744)) + (0.15f * _e941)));
let _e949 = sqGr;
let _e951 = sqGr;
let _e954 = ((((_e914 * vec3<f32>(0.52f, 0.56f, 0.62f)) * (0.4f + (0.75f * _e897))) * _e949) + (_e944 * mix(1f, _e951, 0.35f)));
let _e957 = given.uOwn[4i];
phi_6581_ = _e954;
if (_e957 > 0f) {
let _e963 = sqGr;
phi_6581_ = mix(_e954, ((((_e914 * vec3<f32>(0.62f, 0.65f, 0.7f)) * (0.7f + (0.45f * _e897))) * _e963) + (_e944 * 0.22f)), vec3(_e957));
}
let _e970 = phi_6581_;
phi_6583_ = _e970;
if (_e957 < 0f) {
let _e972 = (*p_5);
let _e973 = (_e972 - vec2<f32>(-0.6f, 0.2f));
let _e978 = sqGr;
let _e981 = dot(_e973, _e973);
phi_6583_ = mix(_e970, ((((_e914 * vec3<f32>(0.3f, 0.36f, 0.45f)) * (0.4f + (1.2f * _e897))) * _e978) + (((_e944 * vec3<f32>(0.4f, 0.48f, 0.6f)) * (0.2f + (0.9f * exp((_e981 * -1.6f))))) * (1f + (0.6f * _e730)))), vec3(-(_e957)));
}
let _e996 = phi_6583_;
let _e999 = given.uOwn[2i];
phi_6594_ = _e996;
if (_e999 < 0f) {
let _e1002 = sqSl[0u];
let _e1005 = sqSl[1u];
let _e1011 = max(dot(normalize(vec3<f32>(((-1.1f * _e789) - (0.9f * _e1002)), (0.1f - (0.9f * _e1005)), 1f)), vec3<f32>(0.37f, 0.41f, 0.83f)), 0f);
let _e1015 = sqGr;
phi_6594_ = (mix(_e996, (((_e914 * (0.25f + (0.9f * _e897))) * _e1015) + (((_e914 * 0.9f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * ((0.75f * pow(_e1011, 12f)) + (0.4f * pow(_e1011, 60f))))), vec3((_e999 * -0.85f))) * (1f - ((min(_e957, 0f) * _e999) * 0.45f)));
}
let _e1036 = phi_6594_;
phi_6595_ = _e1036;
if (_e999 > 0f) {
param_144 = 0.0085f;
param_145 = _e685;
let _e1038 = sqD;
param_146 = _e1038;
let _e1039 = sqIn_f((&param_144), (&param_145), (&param_146));
phi_6595_ = mix(_e1036, mix(((_e870 * mix(vec3<f32>(1f, 1f, 1f), (_e914 * 1.3f), vec3<f32>(0.72f, 0.72f, 0.72f))) * (0.86f + (0.3f * _e924))), (_e1036 * 0.8f), vec3((0.12f + (0.5f * _e1039)))), vec3(_e999));
}
let _e1054 = phi_6595_;
let _e1055 = q_6[0u];
param_147 = ((_e1055 + 0.62f) * 0.8064516f);
let _e1058 = sqRun_f((&param_147));
let _e1064 = given.uKeys;
let _e1068 = sqSt;
let _e1078 = given.uOwn[6i];
phi_6608_ = mix(_e870, (mix(_e1054, (vec3<f32>(0.95f, 0.9f, 0.78f) * (((0.5f + (0.6f * _e881)) + (0.4f * _e1058)) + (0.3f * _e1064))), vec3(((((_e1068 * ((0.5f + (0.3f * _e1058)) + (0.2f * _e1064))) * (1f - _e902)) * (1f + (0.5f * max(_e1078, 0f)))) * (1f + (0.6f * min(_e957, 0f)))))) + ((((vec3<f32>(1f, 0.85f, 0.6f) * exp((_e856 * -260f))) * 0.35f) * _e881) * (1f - (0.8f * abs(_e957))))), vec3(_e858));
}
let _e1103 = phi_6608_;
let _e1106 = given.uOwn[4i];
phi_6607_ = _e1103;
if (_e1106 > 0f) {
phi_6609_ = _e1103;
phi_6606_ = 0i;
loop {
let _e1109 = phi_6609_;
let _e1111 = phi_6606_;
local_6 = _e1109;
if (_e1111 < 2i) {
let _e1113 = f32(_e1111);
let _e1122 = ((_e632 * (9f + (8f * _e1113))) + vec2<f32>((_e626 * 0.12f), (_e626 * (0.9f + (0.3f * _e1113)))));
let _e1123 = floor(_e1122);
param_148 = (_e1123 + vec2((17f * _e1113)));
let _e1127 = hash22_f((&param_148));
param_149 = (_e1123 + vec2<f32>(3.3f, 3.3f));
let _e1139 = hash21_f((&param_149));
local_5 = mix(_e1109, vec3<f32>(0.98f, 0.98f, 0.98f), vec3((((_e1106 * 0.75f) * (1f - smoothstep(0.03f, 0.1f, length((((_e1122 - _e1123) - vec2<f32>(0.5f, 0.5f)) - ((_e1127 - vec2<f32>(0.5f, 0.5f)) * 0.6f)))))) * step(0.45f, _e1139))));
continue;
} else {
break;
}
continuing {
let _e1205 = local_5;
phi_6609_ = _e1205;
phi_6606_ = (_e1111 + 1i);
}
}
let _e1209 = local_6;
phi_6607_ = _e1209;
}
let _e1146 = phi_6607_;
let _e1147 = floor(_e775);
phi_6614_ = _e1146;
if ((_e1147 > -0.5f) && (_e1147 < 5.5f)) {
let _e1155 = (*p_5)[1u];
let _e1159 = (*p_5)[1u];
let _e1161 = vec2<f32>(((_e777 * 0.224f) + ((0.05f * sin((_e1147 * 5f))) * (_e1155 - _e705))), (_e1159 - _e705));
m_2 = _e1161;
e_2 = (abs((_e1161 + vec2<f32>(0f, 0.008f))) - vec2<f32>(0.0055f, 0.026f));
let _e1166 = m_2[0u];
let _e1170 = m_2[0u];
param_150 = 0.0005f;
param_151 = _e685;
param_152 = abs(_e1170);
let _e1172 = sqIn_f((&param_150), (&param_151), (&param_152));
let _e1177 = e_2[0u];
let _e1179 = e_2[1u];
param_153 = 0f;
param_154 = _e685;
param_155 = max(_e1177, _e1179);
let _e1181 = sqIn_f((&param_153), (&param_154), (&param_155));
phi_6614_ = mix(_e1146, ((vec3<f32>(0.78f, 0.63f, 0.43f) * (0.75f + (45f * _e1166))) * (1f - (0.4f * _e1172))), vec3(_e1181));
}
let _e1185 = phi_6614_;
return _e1185;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e588 = (*a_1);
let _e589 = cos(_e588);
let _e590 = (*a_1);
let _e591 = sin(_e590);
return mat2x2<f32>(vec2<f32>(_e589, -(_e591)), vec2<f32>(_e591, _e589));
}
fn sqBed_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var q_7: vec2<f32>;
var k_3: vec2<f32>;
var w_4: vec2<f32>;
var pn: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
var lp: vec2<f32>;
var fl: vec2<f32>;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var sl: vec2<f32>;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var N: vec3<f32>;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var phi_6437_: mat2x2<f32>;
var phi_6440_: f32;
var phi_6439_: vec2<f32>;
var phi_6438_: i32;
var local_7: vec2<f32>;
var local_8: f32;
var phi_6466_: f32;
var phi_6459_: vec2<f32>;
var phi_6443_: vec3<f32>;
var phi_6442_: vec3<f32>;
var phi_6441_: f32;
var phi_6476_: vec3<f32>;
var phi_6450_: f32;
var phi_6448_: vec3<f32>;
var phi_6446_: vec3<f32>;
var phi_6451_: vec3<f32>;
var phi_6500_: vec3<f32>;
var phi_6452_: f32;
var phi_6536_: f32;
var phi_6470_: f32;
var phi_6518_: f32;
var phi_6494_: f32;
var phi_6517_: f32;
var phi_6493_: f32;
var phi_6481_: vec3<f32>;
var phi_6534_: f32;
var phi_6516_: f32;
var phi_6490_: f32;
var phi_6480_: vec3<f32>;
var phi_6505_: vec3<f32>;
var phi_6522_: vec3<f32>;
var phi_6525_: f32;
var phi_6523_: f32;
var phi_6521_: vec3<f32>;
var phi_6540_: vec3<f32>;
var local_9: f32;
var local_10: vec2<f32>;
let _e636 = given.uRes[1u];
ro = vec3<f32>(0f, 1.5f, -1.02f);
let _e638 = (*p_6);
rd = normalize(vec3<f32>(_e638.x, _e638.y, 1.35f));
param_156 = -0.97f;
let _e643 = rot_f((&param_156));
let _e644 = rd;
let _e646 = (_e643 * _e644.yz);
rd[1u] = _e646.x;
rd[2u] = _e646.y;
let _e652 = given.uTime;
let _e656 = (0.2f + (0.006f * sin((_e652 * 0.05f))));
param_157 = _e656;
let _e657 = rot_f((&param_157));
let _e660 = given.uOwn[5i];
phi_6437_ = _e657;
if (_e660 != 0f) {
let _e662 = max(_e660, 0f);
let _e664 = max(-(_e660), 0f);
let _e665 = ro;
ro = mix(mix(_e665, vec3<f32>(-0.25f, 2f, -0.12f), vec3(_e662)), vec3<f32>(-0.15f, 0.5f, -0.75f), vec3(_e664));
let _e670 = (*p_6);
rd = normalize(vec3<f32>(_e670.x, _e670.y, mix(1.35f, 1.25f, _e664)));
param_158 = ((-0.97f - (0.58f * _e662)) + (0.36f * _e664));
let _e680 = rot_f((&param_158));
let _e681 = rd;
let _e683 = (_e680 * _e681.yz);
rd[1u] = _e683.x;
rd[2u] = _e683.y;
param_159 = (_e656 * ((1f - (0.75f * _e662)) + (0.5f * _e664)));
let _e691 = rot_f((&param_159));
phi_6437_ = _e691;
}
let _e693 = phi_6437_;
let _e694 = ro;
let _e696 = (_e693 * _e694.xz);
ro[0u] = _e696.x;
ro[2u] = _e696.y;
let _e701 = rd;
let _e703 = (_e693 * _e701.xz);
rd[0u] = _e703.x;
rd[2u] = _e703.y;
let _e707 = rd[1u];
let _e709 = (-1f / min(_e707, -0.1f));
let _e711 = ro[1u];
let _e712 = (_e711 * _e709);
let _e713 = ro;
let _e715 = rd;
q_7 = (_e713.xz + (_e715.xz * _e712));
let _e721 = given.uOwn[7i];
let _e722 = (_e721 > 0f);
phi_6466_ = 0f;
phi_6459_ = vec2<f32>(0f, 0f);
if _e722 {
let _e723 = q_7;
let _e724 = rd;
phi_6440_ = 0f;
phi_6439_ = vec2<f32>(0f, 0f);
phi_6438_ = 0i;
loop {
let _e728 = phi_6440_;
let _e730 = phi_6439_;
let _e732 = phi_6438_;
local_7 = _e730;
local_8 = _e728;
if (_e732 < 4i) {
let _e734 = q_7;
let _e739 = ((_e734 * vec2<f32>(1.9f, 1.2f)) + (sin((vec2<f32>(0.13f, 0.1f) * _e652)) * 0.03f));
k_3 = (_e739 + (sin(((_e739.yx * 1.4f) + vec2<f32>(0.3f, 1.9f))) * 0.55f));
let _e747 = k_3[0u];
let _e750 = k_3[1u];
let _e752 = ((_e747 * 2.1f) + (_e750 * 1.5f));
let _e753 = k_3[0u];
let _e755 = k_3[1u];
let _e758 = (((_e753 * 1.1f) - (_e755 * 2.6f)) + 1f);
let _e761 = (0.5f + (0.5f * sin(_e752)));
let _e764 = (0.5f + (0.5f * sin(_e758)));
let _e765 = (0.17f * _e761);
let _e767 = (0.1f * _e764);
let _e769 = ((_e765 * _e761) + (_e767 * _e764));
q_7 = (_e723 - (((_e724.xz * _e709) * _e769) * _e721));
local_9 = _e769;
local_10 = ((vec2<f32>(4f, 1.8f) * (_e765 * cos(_e752))) + (vec2<f32>(2.1f, -3.1f) * (_e767 * cos(_e758))));
continue;
} else {
break;
}
continuing {
let _e1320 = local_9;
phi_6440_ = _e1320;
let _e1323 = local_10;
phi_6439_ = _e1323;
phi_6438_ = (_e732 + 1i);
}
}
let _e782 = local_7;
let _e786 = local_8;
phi_6466_ = (_e786 * (_e721 * 3.7037036f));
phi_6459_ = (_e782 * _e721);
}
let _e789 = phi_6466_;
let _e791 = phi_6459_;
let _e792 = ((1f / _e636) * _e712);
let _e793 = (_e792 * 0.75f);
let _e795 = q_7[1u];
let _e801 = q_7[0u];
let _e802 = ((0.86f + (0.014f * sin((_e795 * 7f)))) - _e801);
let _e804 = given.uTone;
let _e808 = given.uLevel;
let _e811 = (mix(vec3<f32>(1f, 0.84f, 0.64f), vec3<f32>(1f, 0.95f, 0.86f), vec3(_e804)) * (0.96f + (0.12f * _e808)));
let _e812 = q_7[0u];
let _e814 = q_7[1u];
let _e817 = q_7[1u];
let _e819 = q_7[0u];
let _e826 = (vec2<f32>(((_e812 * 0.9f) + (_e814 * 0.42f)), ((_e817 * 0.8f) - (_e819 * 0.25f))) + (sin((vec2<f32>(0.021f, 0.017f) * _e652)) * 0.03f));
w_4 = _e826;
pn = abs((fract(((_e826 * vec2<f32>(1.25f, 0.95f)) + vec2<f32>(0.22f, 0.6f))) - vec2<f32>(0.5f, 0.5f)));
let _e836 = ((_e826 * 4f) + (sin((vec2<f32>(0.23f, 0.31f) * _e652)) * 0.1f));
let _e839 = given.uSpace;
let _e841 = (mix(0.05f, 0.02f, _e804) + (0.03f * _e839));
param_160 = 0.462f;
param_161 = _e841;
let _e843 = pn[0u];
param_162 = _e843;
let _e844 = sqIn_f((&param_160), (&param_161), (&param_162));
param_163 = 0.468f;
param_164 = _e841;
let _e846 = pn[1u];
param_165 = _e846;
let _e847 = sqIn_f((&param_163), (&param_164), (&param_165));
param_166 = 0.85f;
param_167 = 0.1f;
let _e850 = w_4[0u];
param_168 = _e850;
let _e851 = sqIn_f((&param_166), (&param_167), (&param_168));
param_169 = (_e836 + (sin((_e836.yx * 3.1f)) * 0.35f));
let _e858 = noise_f((&param_169));
let _e862 = w_4[1u];
let _e866 = (((_e844 * _e847) * _e851) * (1f - ((0.6f * smoothstep(0.45f, 0.75f, _e858)) * smoothstep(-0.2f, 0.6f, _e862))));
let _e869 = given.uOwn[4i];
let _e870 = max(_e869, 0f);
let _e872 = max(-(_e869), 0f);
let _e875 = given.uOwn[2i];
let _e876 = max(_e875, 0f);
let _e877 = (_e870 > 0f);
phi_6443_ = _e811;
phi_6442_ = vec3<f32>(0.5f, 0.54f, 0.61f);
phi_6441_ = _e866;
if _e877 {
let _e878 = q_7[0u];
let _e882 = vec3(_e870);
phi_6443_ = mix(_e811, vec3<f32>(0.95f, 0.96f, 1f), _e882);
phi_6442_ = mix(vec3<f32>(0.5f, 0.54f, 0.61f), vec3<f32>(0.62f, 0.62f, 0.62f), _e882);
phi_6441_ = mix(_e866, (0.6f - (0.12f * _e878)), _e870);
}
let _e886 = phi_6443_;
let _e888 = phi_6442_;
let _e890 = phi_6441_;
phi_6476_ = vec3<f32>(-0.8f, 0.46f, 0.39f);
phi_6450_ = _e890;
phi_6448_ = _e886;
phi_6446_ = _e888;
if (_e872 > 0f) {
let _e892 = q_7;
let _e893 = (_e892 - vec2<f32>(-0.35f, 0.35f));
lp = _e893;
let _e894 = dot(_e893, _e893);
let _e900 = vec3(_e872);
let _e904 = lp[0u];
let _e907 = lp[1u];
phi_6476_ = normalize(mix(vec3<f32>(-0.8f, 0.46f, 0.39f), vec3<f32>(-(_e904), 0.62f, -(_e907)), _e900));
phi_6450_ = mix(_e890, (1.15f * exp((_e894 * -1.35f))), _e872);
phi_6448_ = mix(_e886, vec3<f32>(1.12f, 0.72f, 0.4f), _e900);
phi_6446_ = mix(_e888, vec3<f32>(0.06f, 0.085f, 0.14f), _e900);
}
let _e913 = phi_6476_;
let _e915 = phi_6450_;
let _e917 = phi_6448_;
let _e919 = phi_6446_;
let _e920 = (_e792 * 2.25f);
phi_6500_ = vec3<f32>(0f, 0f, 0f);
if (_e802 < _e920) {
let _e922 = ro;
let _e924 = rd;
let _e926 = ro[1u];
fl = (_e922.xz + ((_e924.xz * (_e926 + 0.5f)) * _e709));
let _e932 = fl[0u];
let _e934 = fl[1u];
let _e937 = ((_e932 + (0.1f * _e934)) * 5f);
let _e941 = floor(_e937);
param_170 = _e941;
let _e942 = sqH_f((&param_170));
let _e945 = fl[0u];
let _e947 = fl[1u];
param_171 = vec2<f32>((_e945 * 70f), ((_e947 * 3f) + (_e941 * 7f)));
let _e952 = noise_f((&param_171));
param_172 = 0.485f;
param_173 = 0.015f;
param_174 = abs((fract(_e937) - 0.5f));
let _e956 = sqIn_f((&param_172), (&param_173), (&param_174));
let _e957 = ((mix(vec3<f32>(0.42f, 0.29f, 0.19f), vec3<f32>(0.55f, 0.4f, 0.27f), vec3(_e942)) * (0.75f + (0.5f * _e952))) * _e956);
phi_6451_ = _e957;
if _e877 {
phi_6451_ = mix(_e957, (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e957 * 0.75f)), vec3(_e870));
}
let _e963 = phi_6451_;
phi_6500_ = (_e963 * ((_e919 * mix(0.2f, 0.75f, clamp((_e802 * -2.2f), 0f, 1f))) + (((_e917 * 0.7f) * _e915) * smoothstep(0.1f, 0.4f, -(_e802)))));
}
let _e976 = phi_6500_;
phi_6525_ = 0f;
phi_6523_ = _e915;
phi_6521_ = _e976;
if (_e802 > 0f) {
let _e979 = given.uCue;
let _e982 = ((4f * _e979) * (1f - _e979));
let _e983 = q_7[1u];
let _e984 = q_7[0u];
let _e988 = ((_e983 + (0.2f * _e984)) - mix(0.9f, -0.35f, _e979));
if (_e979 > 0f) {
phi_6452_ = exp(((-(_e988) * _e988) * 7f));
} else {
phi_6452_ = 0f;
}
let _e995 = phi_6452_;
let _e996 = q_7;
let _e1010 = given.uMic;
sl = ((sin((((_e996.yx * 4.1f) + (sin((_e996 * 3f)) * 1.3f)) + vec2<f32>(3f, (1f + (0.3f * _e652))))) * 0.07f) * (1f + _e1010));
let _e1013 = q_7[1u];
let _e1015 = q_7[0u];
let _e1020 = q_7[0u];
let _e1022 = (((_e1013 - 0.8f) - (0.012f * sin((_e1015 * 5f)))) - (0.03f * _e1020));
let _e1023 = (_e1022 < 0f);
if _e1023 {
let _e1024 = q_7;
param_175 = _e1024;
param_176 = _e793;
let _e1025 = sqQuilt_f((&param_175), (&param_176));
let _e1026 = sl;
sl = (_e1026 + _e791);
phi_6536_ = 0f;
if (_e721 < 0f) {
let _e1029 = sqD;
let _e1031 = (_e1029 + (0.03f * _e721));
param_177 = 0f;
param_178 = _e793;
param_179 = _e1031;
let _e1032 = sqIn_f((&param_177), (&param_178), (&param_179));
let _e1033 = sqN;
let _e1035 = max(_e1031, 0f);
let _e1042 = sqSl;
sqSl = (_e1042 - (((_e1033 * 1.5f) * exp((_e1035 * -90f))) * -(_e721)));
phi_6536_ = _e1032;
}
let _e1045 = phi_6536_;
let _e1046 = sqSl;
let _e1056 = sl;
sl = (_e1056 + ((_e1046 * (1f + ((0.6f * _e982) * _e995))) - ((((vec2<f32>(0.2f, 1f) * _e988) * _e995) * 2.6f) * _e982)));
let _e1058 = sqGr;
let _e1063 = (_e1058 * (1f - (0.6f * exp((_e1022 * 12f)))));
phi_6470_ = _e1063;
if _e722 {
phi_6470_ = (_e1063 * mix(1f, (0.35f + (0.65f * smoothstep(0f, 0.55f, _e789))), _e721));
}
let _e1070 = phi_6470_;
let _e1071 = q_7[0u];
param_180 = ((_e1071 + 1.15f) * 0.4761905f);
let _e1074 = sqRun_f((&param_180));
let _e1075 = sqSt;
let _e1081 = sqSt;
let _e1084 = given.uKeys;
let _e1088 = given.uEnergy;
phi_6534_ = _e1045;
phi_6516_ = (_e1070 + (_e1081 * (0.2f + (((0.8f * _e1074) + (0.4f * _e1084)) * (0.4f + _e1088)))));
phi_6490_ = _e915;
phi_6480_ = mix(_e1025, vec3<f32>(0.93f, 0.89f, 0.78f), vec3((_e1075 * (0.72f + (0.28f * _e1074)))));
} else {
let _e1094 = q_7[0u];
let _e1096 = q_7[1u];
let _e1099 = q_7[1u];
let _e1101 = q_7[0u];
let _e1104 = vec2<f32>(((_e1094 * 3f) + (_e1096 * 5f)), ((_e1099 * 9f) - (_e1101 * 1.5f)));
param_181 = _e1104;
let _e1105 = noise_f((&param_181));
param_182 = (_e1104 + vec2<f32>(0.12f, 0.12f));
let _e1107 = noise_f((&param_182));
let _e1111 = sl;
sl = (_e1111 + ((vec2<f32>(0.5f, 1f) * (_e1105 - _e1107)) * 2f));
if (_e1022 < 0.15f) {
let _e1116 = ((_e1022 * 6.6666665f) - 0.5f);
let _e1117 = q_7[0u];
let _e1119 = q_7[1u];
param_183 = 0.1f;
param_184 = (_e792 * 16.5f);
param_185 = abs((fract(((_e1117 * 22f) + _e1119)) - 0.5f));
let _e1124 = sqIn_f((&param_183), (&param_184), (&param_185));
let _e1130 = ((4f * _e1116) * _e1116);
let _e1135 = sl[1u];
sl[1u] = (_e1135 + (_e1116 * (1.2f + _e1130)));
phi_6517_ = (1f - (0.4f * exp((_e1022 * -40f))));
phi_6493_ = _e915;
phi_6481_ = mix(vec3<f32>(0.83f, 0.79f, 0.7f), vec3<f32>(0.45f, 0.53f, 0.64f), vec3((0.65f * _e1124)));
} else {
let _e1143 = q_7[0u];
let _e1146 = q_7[0u];
let _e1150 = (((_e1022 - 0.36f) - (0.04f * _e1143)) - (0.02f * sin((_e1146 * 4f))));
let _e1151 = abs(_e1150);
let _e1154 = exp((_e1151 * -16f));
let _e1160 = (1f - (0.55f * exp(((0.15f - _e1022) * 22f))));
if (_e1150 > 0f) {
let _e1167 = sl[1u];
sl[1u] = (_e1167 - (1.2f * exp((_e1150 * -9f))));
phi_6518_ = _e1160;
phi_6494_ = _e915;
} else {
phi_6518_ = (_e1160 * (1f - (0.6f * _e1154)));
phi_6494_ = (_e915 * (1f - (0.7f * _e1154)));
}
let _e1176 = phi_6518_;
let _e1178 = phi_6494_;
phi_6517_ = _e1176;
phi_6493_ = _e1178;
phi_6481_ = vec3<f32>(0.77f, 0.75f, 0.71f);
}
let _e1180 = phi_6517_;
let _e1182 = phi_6493_;
let _e1184 = phi_6481_;
phi_6534_ = 0f;
phi_6516_ = _e1180;
phi_6490_ = _e1182;
phi_6480_ = _e1184;
}
let _e1186 = phi_6534_;
let _e1188 = phi_6516_;
let _e1190 = phi_6490_;
let _e1192 = phi_6480_;
let _e1198 = sl[0u];
sl[0u] = (_e1198 + (0.9f * exp((_e802 * -14f))));
let _e1200 = sl[0u];
let _e1203 = sl[1u];
let _e1206 = normalize(vec3<f32>(-(_e1200), 1f, -(_e1203)));
N = _e1206;
let _e1208 = max(dot(_e1206, _e913), 0f);
let _e1213 = ((_e1208 * 2.173913f) * (1.22f / (1f + (_e1208 * 0.47826084f))));
phi_6505_ = vec3<f32>(0f, 0f, 0f);
if (_e875 < 0f) {
let _e1215 = rd;
let _e1219 = max(dot(_e1206, normalize((_e913 - _e1215))), 0f);
phi_6505_ = ((((((_e1192 * 0.8f) + vec3<f32>(0.22f, 0.22f, 0.22f)) * -(_e875)) * ((pow(_e1219, 14f) * 0.9f) + (pow(_e1219, 70f) * 0.5f))) * (_e917 * (0.3f + (0.7f * _e1190)))) * step(_e1022, 0f));
}
let _e1237 = phi_6505_;
if ((_e876 > 0f) && _e1023) {
param_186 = 0.011f;
param_187 = _e793;
let _e1240 = sqD;
param_188 = _e1240;
let _e1241 = sqIn_f((&param_186), (&param_187), (&param_188));
let _e1268 = sqSt;
phi_6522_ = (mix(_e976, mix((_e1192 * ((_e919 * _e1188) + (((_e917 * _e1213) * _e1190) * 0.84f))), (((((_e1192 * mix(_e1192, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f))) * (1f + (0.6f * _e1190))) * (1f - (0.5f * _e1241))) * (1f + ((0.5f * _e979) * _e995))) * mix(vec3<f32>(1.2f, 1.2f, 1.2f), vec3<f32>(1.2f, 0.9f, 0.6f), vec3(_e872))), vec3(_e876)), vec3(smoothstep(0f, _e920, _e802))) + vec3(((_e1268 * 0.1f) * _e876)));
} else {
let _e1274 = N[1u];
phi_6522_ = mix(_e976, (_e1237 + (_e1192 * (((_e919 * (0.62f + (0.38f * _e1274))) * _e1188) + (_e917 * (((_e1213 * ((_e1190 * 0.84f) + ((_e979 * _e995) * 0.35f))) * (0.5f + (0.5f * _e1188))) + (0.1f * _e1188)))))), vec3(smoothstep(0f, _e920, _e802)));
}
let _e1297 = phi_6522_;
phi_6525_ = _e1186;
phi_6523_ = _e1190;
phi_6521_ = _e1297;
}
let _e1299 = phi_6525_;
let _e1301 = phi_6523_;
let _e1303 = phi_6521_;
phi_6540_ = _e1303;
if (_e721 < 0f) {
param_189 = 0f;
param_190 = _e793;
param_191 = -(_e802);
let _e1311 = sqIn_f((&param_189), (&param_190), (&param_191));
phi_6540_ = mix(_e1303, ((vec3<f32>(0.05f, 0.05f, 0.05f) + (vec3<f32>(0.69f, 0.66f, 0.6f) * _e870)) * (0.5f + (0.5f * _e1301))), vec3((_e1299 * _e1311)));
}
let _e1316 = phi_6540_;
return _e1316;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var phi_6615_: vec3<f32>;
let _e591 = given.uVar;
sqA = (_e591 < 0.5f);
sqWhich = 0f;
let _e593 = sqA;
if _e593 {
let _e594 = (*p_7);
param_192 = _e594;
let _e595 = sqBed_f((&param_192));
phi_6615_ = _e595;
} else {
let _e596 = (*p_7);
param_193 = _e596;
let _e597 = sqLine_f((&param_193));
phi_6615_ = _e597;
}
let _e599 = phi_6615_;
return (_e599 / (vec3<f32>(1f, 1f, 1f) + (max((_e599 - vec3<f32>(0.8f, 0.8f, 0.8f)), vec3<f32>(0f, 0f, 0f)) * 0.6f)));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_194: f32;
var phi_6616_: f32;
let _e591 = given.uStand[0u];
param_194 = _e591;
let _e592 = rot_f((&param_194));
let _e593 = (*p_8);
(*p_8) = (_e592 * _e593);
let _e597 = given.uBend[0u];
if (_e597 > 1.5f) {
let _e599 = (6.2831855f / _e597);
let _e600 = (*p_8);
let _e601 = length(_e600);
if (_e601 > 0.00001f) {
let _e604 = (*p_8)[1u];
let _e606 = (*p_8)[0u];
phi_6616_ = atan2(_e604, _e606);
} else {
phi_6616_ = 0f;
}
let _e609 = phi_6616_;
let _e616 = abs(((_e609 - (floor((_e609 / _e599)) * _e599)) - (3.1415927f / _e597)));
(*p_8) = (vec2<f32>(cos(_e616), sin(_e616)) * _e601);
}
let _e623 = given.uBend[1u];
let _e625 = (*p_8);
let _e626 = (*p_8);
let _e631 = (*p_8);
(*p_8) = (_e631 * max(0.2f, (1f + ((0.55f * _e623) * dot(_e625, _e626)))));
let _e635 = given.uBend[2u];
let _e638 = (*p_8)[1u];
let _e641 = given.uTime;
let _e645 = (*p_8)[1u];
let _e653 = (*p_8)[0u];
let _e658 = (*p_8)[0u];
let _e667 = (*p_8);
(*p_8) = (_e667 + (vec2<f32>((sin(((_e638 * 9f) + (_e641 * 0.53f))) + (0.6f * sin(((_e645 * 21f) - (_e641 * 0.71f))))), (sin(((_e653 * 8f) - (_e641 * 0.47f))) + (0.6f * sin(((_e658 * 19f) + (_e641 * 0.67f)))))) * (0.02f * _e635)));
let _e669 = (*p_8);
let _e672 = given.uStand[3u];
let _e676 = given.uStand;
return ((_e669 / vec2(_e672)) + _e676.yz);
}
fn main_1() {
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: vec3<f32>;
var param_198: vec2<f32>;
var param_199: vec3<f32>;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: vec2<f32>;
var phi_6281_: vec2<f32>;
var phi_6282_: vec3<f32>;
let _e596 = gl_FragCoord_1[0u];
let _e599 = given.uRes[1u];
let _e601 = gl_FragCoord_1[1u];
let _e603 = gl_FragCoord_1;
let _e608 = vec4<f32>(_e596, (_e599 - _e601), _e603.z, _e603.w).xy;
let _e610 = given.uRes;
let _e614 = ((_e608 - (_e610 * 0.5f)) / vec2(_e599));
let _e616 = given.uSize;
let _e619 = (_e614 / vec2((0.5f + _e616)));
let _e621 = given.uWorld;
let _e622 = (_e621 > 0.5f);
phi_6281_ = _e619;
if _e622 {
param_195 = _e619;
let _e623 = worldStand_f((&param_195));
phi_6281_ = _e623;
}
let _e625 = phi_6281_;
param_196 = _e625;
let _e626 = render_f((&param_196));
let _e627 = max(_e626, vec3<f32>(0f, 0f, 0f));
phi_6282_ = _e627;
if _e622 {
param_197 = _e627;
param_198 = _e614;
let _e628 = worldColour_f((&param_197), (&param_198));
phi_6282_ = _e628;
}
let _e630 = phi_6282_;
param_199 = _e630;
let _e632 = given.uHue;
param_200 = _e632;
let _e633 = hueShift_f((&param_199), (&param_200));
param_201 = _e633;
let _e634 = grade_f((&param_201));
let _e636 = given.uTime;
param_202 = (_e608 + vec2((fract(_e636) * 91.7f)));
let _e641 = hash21_f((&param_202));
let _e646 = clamp((_e634 + vec3(((_e641 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e646.x, _e646.y, _e646.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
