const table_0: array<vec4<f32>, 17> = array<vec4<f32>, 17>(vec4<f32>(0.05f, -0.069f, 0.36f, 1f), vec4<f32>(0.155f, -0.074f, 0.17f, 3f), vec4<f32>(0.27f, -0.206f, 0.42f, 2f), vec4<f32>(0.375f, -0.1f, 0.15f, 3f), vec4<f32>(0.5f, -0.1f, 0.17f, 4f), vec4<f32>(0.6f, -0.023f, 0.34f, 2f), vec4<f32>(0.715f, -0.17f, 0.36f, 0f), vec4<f32>(0.83f, -0.156f, 0.3f, 1f), vec4<f32>(0.94f, -0.09f, 0.21f, 3f), vec4<f32>(0.085f, -0.25f, 0.5f, 0f), vec4<f32>(0.32f, -0.424f, 0.24f, 3f), vec4<f32>(0.44f, -0.377f, 0.46f, 1f), vec4<f32>(0.69f, -0.297f, 0.2f, 3f), vec4<f32>(0.88f, -0.422f, 0.56f, 2f), vec4<f32>(0.13f, -0.981f, 0.2f, 3f), vec4<f32>(0.4f, -0.786f, 0.5f, 0f), vec4<f32>(0.8f, -0.7f, 0.22f, 3f));
const table_1: array<vec4<f32>, 17> = array<vec4<f32>, 17>(vec4<f32>(13.81f, 4.49f, 5.23f, 1f), vec4<f32>(7.64f, 11.24f, 2.31f, 3f), vec4<f32>(-0.6f, 4.78f, 2.02f, 2f), vec4<f32>(-7.04f, 7.04f, 1.49f, 3f), vec4<f32>(-9.94f, 0f, 1.69f, 4f), vec4<f32>(-13.48f, -9.79f, 5.66f, 2f), vec4<f32>(-1.28f, -5.72f, 2.11f, 0f), vec4<f32>(3.09f, -5.61f, 1.92f, 1f), vec4<f32>(10.29f, -4.07f, 2.32f, 3f), vec4<f32>(3.41f, 2.02f, 1.98f, 0f), vec4<f32>(-0.97f, 2.07f, 0.55f, 3f), vec4<f32>(-2.41f, 0.95f, 1.19f, 1f), vec4<f32>(-1.22f, -3.08f, 0.66f, 3f), vec4<f32>(1.68f, -1.57f, 1.29f, 2f), vec4<f32>(0.6f, 0.64f, 0.17f, 3f), vec4<f32>(-0.93f, 0.68f, 0.58f, 0f), vec4<f32>(0.41f, -1.25f, 0.29f, 3f));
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
var<private> swL: vec2<f32>;
var<private> swSun: vec3<f32>;
var<private> swGlow: f32;
var<private> swDim: vec3<f32>;
var<private> swWave: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e609 = (*p);
(*p) = fract((_e609 * vec2<f32>(105.354f, 406.228f)));
let _e612 = (*p);
let _e613 = (*p);
let _e616 = (*p);
(*p) = (_e616 + vec2(dot(_e612, (_e613 + vec2<f32>(47.04f, 47.04f)))));
let _e620 = (*p)[0u];
let _e622 = (*p)[1u];
return fract((_e620 * _e622));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e609 = (*c);
let _e617 = (*c)[2u];
let _e621 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e609.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e621)) * _e617);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e611 = (*c_1);
let _e616 = (*c_1);
let _e622 = (*c_1)[2u];
let _e624 = (*c_1)[1u];
let _e627 = mix(vec4<f32>(_e611.z, _e611.y, -1f, 0.6666667f), vec4<f32>(_e616.y, _e616.z, 0f, -0.33333334f), vec4(step(_e622, _e624)));
q = _e627;
let _e630 = (*c_1)[0u];
let _e635 = (*c_1)[0u];
let _e640 = q[0u];
let _e641 = (*c_1)[0u];
r = mix(vec4<f32>(_e627.x, _e627.y, _e627.w, _e630), vec4<f32>(_e635, _e627.y, _e627.z, _e627.x), vec4(step(_e640, _e641)));
let _e646 = r[0u];
let _e648 = r[3u];
let _e650 = r[1u];
let _e652 = (_e646 - min(_e648, _e650));
let _e654 = r[2u];
let _e655 = r[3u];
let _e656 = r[1u];
let _e663 = r[0u];
let _e666 = r[0u];
return vec3<f32>(abs((_e654 + ((_e655 - _e656) / ((6f * _e652) + 0.000001f)))), (_e652 / (_e663 + 0.000001f)), _e666);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7230_: bool;
let _e613 = given.uCalm;
let _e614 = (_e613 <= 0f);
phi_7230_ = _e614;
if _e614 {
let _e616 = given.uPull;
phi_7230_ = (_e616 <= 0f);
}
let _e619 = phi_7230_;
if _e619 {
let _e620 = (*c_2);
return _e620;
}
let _e621 = (*c_2);
param = _e621;
let _e622 = gradeToHsv_f((&param));
h = _e622;
let _e624 = given.uArcMid;
let _e626 = given.uArcWide;
let _e628 = h[0u];
let _e636 = h[1u];
let _e639 = h[2u];
param_1 = vec3<f32>(fract((_e624 + (_e626 * sin((6.2831855f * (_e628 - 0.32f)))))), (_e636 * 0.9f), _e639);
let _e641 = gradeToRgb_f((&param_1));
let _e642 = (*c_2);
let _e644 = given.uPull;
(*c_2) = mix(_e642, _e641, vec3(_e644));
let _e647 = (*c_2);
let _e649 = (*c_2);
(*c_2) = mix(_e649, vec3(dot(_e647, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e613));
let _e653 = min(_e613, 0.5f);
let _e654 = (*c_2);
return ((_e654 * (1f - (0.2f * _e653))) + vec3((0.024f * _e653)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e610 = (*turn);
let _e611 = (_e610 * 6.2831855f);
let _e612 = cos(_e611);
let _e613 = (*c_3);
let _e615 = (*c_3);
let _e620 = (*c_3);
return (((_e613 * _e612) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e615) * sin(_e611))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e620)) * (1f - _e612)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e609 = (*c_4);
return dot(_e609, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_8965_: f32;
var phi_8966_: vec3<f32>;
var phi_8967_: f32;
let _e613 = (*c_5);
let _e617 = given.uTouch[0u];
(*c_5) = (min(_e613, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e617)));
let _e621 = (*c_5);
let _e624 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e621, vec3((1f + (select(1.1f, 0.7f, (_e624 < 0f)) * _e624)))), vec3<f32>(0f, 0f, 0f));
let _e632 = (*c_5);
param_2 = _e632;
let _e633 = worldLight_f((&param_2));
let _e636 = given.uTouch[3u];
phi_8965_ = _e633;
if (_e636 > 0f) {
let _e638 = (*c_5);
(*c_5) = max((_e638 + vec3((_e636 * (1f - (2f * min(_e633, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e646 = (*c_5);
param_3 = _e646;
let _e647 = worldLight_f((&param_3));
phi_8965_ = _e647;
}
let _e649 = phi_8965_;
let _e651 = given.uToned;
if (_e651 > 0f) {
let _e653 = clamp(_e649, 0f, 1f);
if (_e653 < 0.5f) {
let _e657 = given.uTones[0i];
let _e660 = given.uTones[1i];
phi_8966_ = mix(_e657, _e660, vec3(smoothstep(0f, 0.5f, _e653)));
} else {
let _e666 = given.uTones[1i];
let _e669 = given.uTones[2i];
phi_8966_ = mix(_e666, _e669, vec3(smoothstep(0.5f, 1f, _e653)));
}
let _e674 = phi_8966_;
let _e675 = (*c_5);
(*c_5) = mix(_e675, _e674, vec3(_e651));
}
let _e678 = (*c_5);
param_4 = _e678;
let _e679 = worldLight_f((&param_4));
let _e681 = (*c_5);
let _e684 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e679), _e681, vec3((1f + (select(1.2f, 1f, (_e684 < 0f)) * _e684)))), vec3<f32>(0f, 0f, 0f));
let _e694 = given.uMist[3u];
if (_e694 > 0f) {
let _e697 = (*p_1)[1u];
let _e699 = clamp((0.5f + _e697), 0f, 1f);
let _e701 = given.uMistFrom;
if (_e701 < 0f) {
phi_8967_ = mix(1f, (1f - _e699), -(_e701));
} else {
phi_8967_ = mix(1f, _e699, _e701);
}
let _e708 = phi_8967_;
let _e709 = (*c_5);
let _e711 = given.uMist;
(*c_5) = mix(_e709, _e711.xyz, vec3(clamp((_e694 * mix(1f, (1.4f * _e708), abs(_e701))), 0f, 1f)));
}
let _e720 = (*c_5);
let _e722 = given.uEdge;
let _e723 = (*p_1);
return (_e720 * (1f - (_e722 * smoothstep(0.3f, 1.05f, length((_e723 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e609 = (*n);
return fract((sin((_e609 * 127.1f)) * 43758.547f));
}
fn swX_f(hi: ptr<function, f32>, lo: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e611 = (*lo);
let _e612 = (*hi);
let _e613 = (*x);
return (1f - smoothstep(_e611, _e612, _e613));
}
fn swHouse_f(z: ptr<function, vec2<f32>>, e: ptr<function, f32>) -> vec4<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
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
let _e626 = (*z)[0u];
let _e630 = (*z)[1u];
let _e633 = (*z)[1u];
let _e635 = (*z)[1u];
let _e638 = (*z)[0u];
let _e640 = (*z)[1u];
let _e645 = max(max((_e633 - 1f), (0.45f - _e635)), ((abs(_e638) + ((_e640 - 0.45f) * 0.45f)) - 0.86f));
let _e646 = (*z)[0u];
let _e651 = (*z)[1u];
let _e656 = (*e);
let _e660 = (*e);
param_5 = _e660;
param_6 = -(_e656);
param_7 = min(min(max((abs(_e626) - 0.75f), (_e630 - 0.5f)), _e645), max((abs((abs(_e646) - 0.6f)) - 0.07f), (abs((_e651 - 1f)) - 0.16f)));
let _e661 = swX_f((&param_5), (&param_6), (&param_7));
let _e662 = (*z)[1u];
let _e664 = (_e661 * step(-0.1f, _e662));
let _e665 = (*z)[0u];
let _e667 = swL[0u];
param_8 = 0.2f;
param_9 = -0.2f;
param_10 = (_e665 * clamp((_e667 * 4f), -1f, 1f));
let _e671 = swX_f((&param_8), (&param_9), (&param_10));
let _e674 = (*e);
let _e676 = (*z)[0u];
let _e681 = (*z)[1u];
let _e686 = (*e);
param_11 = _e686;
param_12 = -(_e674);
param_13 = max((abs((abs(_e676) - 0.38f)) - 0.085f), (abs((_e681 - 0.26f)) - 0.1f));
let _e687 = swX_f((&param_11), (&param_12), (&param_13));
let _e689 = given.uMic;
let _e699 = given.uOwn[4i];
swGlow = ((_e687 * _e664) * max(_e699, 0f));
let _e702 = (*e);
let _e704 = (*z)[0u];
let _e707 = (*z)[1u];
let _e710 = (*e);
param_14 = _e710;
param_15 = -(_e702);
param_16 = max((abs(_e704) - 0.1f), (_e707 - 0.36f));
let _e711 = swX_f((&param_14), (&param_15), (&param_16));
let _e716 = given.uOwn[2i];
let _e721 = (*e);
let _e723 = (*e);
param_17 = _e723;
param_18 = -(_e721);
param_19 = _e645;
let _e724 = swX_f((&param_17), (&param_18), (&param_19));
let _e726 = mix(mix(mix(mix(vec3<f32>(0.95f, 0.91f, 0.84f), vec3<f32>(0.8f, 0.78f, 0.8f), vec3(_e671)), mix(vec3<f32>(0.25f, 0.27f, 0.33f), vec3<f32>(1f, 0.78f, 0.36f), vec3((0.3f + (0.7f * _e689)))), vec3(_e687)), vec3<f32>(0.5f, 0.25f, 0.2f), vec3(_e711)), mix(vec3<f32>(0.38f, 0.39f, 0.46f), vec3<f32>(0.95f, 0.97f, 1f), vec3((0.9f * max(_e716, 0f)))), vec3(_e724));
return vec4<f32>(_e726.x, _e726.y, _e726.z, _e664);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
let _e614 = (*p_2);
let _e615 = floor(_e614);
let _e616 = (*p_2);
let _e617 = fract(_e616);
f = ((_e617 * _e617) * (vec2<f32>(3f, 3f) - (_e617 * 2f)));
param_20 = _e615;
let _e622 = hash21_f((&param_20));
param_21 = (_e615 + vec2<f32>(1f, 0f));
let _e624 = hash21_f((&param_21));
let _e626 = f[0u];
param_22 = (_e615 + vec2<f32>(0f, 1f));
let _e629 = hash21_f((&param_22));
param_23 = (_e615 + vec2<f32>(1f, 1f));
let _e631 = hash21_f((&param_23));
let _e632 = f[0u];
let _e635 = f[1u];
return mix(mix(_e622, _e624, _e626), mix(_e629, _e631, _e632), _e635);
}
fn swStone_f(z_1: ptr<function, vec2<f32>>, seed: ptr<function, f32>, e_1: ptr<function, f32>) -> vec4<f32> {
var param_24: f32;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
let _e618 = (*seed);
param_24 = (_e618 + 2f);
let _e620 = hash11_f((&param_24));
let _e624 = (*z_1)[1u];
let _e627 = (*z_1)[0u];
(*z_1)[0u] = (_e627 - (((_e620 - 0.5f) * 0.3f) * _e624));
let _e629 = (*z_1);
let _e631 = (*seed);
param_25 = ((_e629 * 9f) + vec2((_e631 * 7f)));
let _e635 = noise_f((&param_25));
let _e636 = (*z_1)[1u];
let _e641 = ((0.2f - (0.09f * _e636)) + (0.03f * (_e635 - 0.5f)));
let _e642 = (*z_1)[0u];
let _e645 = (*z_1)[1u];
let _e647 = (*z_1)[0u];
let _e648 = (*seed);
param_26 = _e648;
let _e649 = hash11_f((&param_26));
let _e653 = (*z_1)[0u];
let _e655 = (*z_1)[0u];
let _e659 = (*z_1)[0u];
let _e662 = swL[0u];
let _e664 = (*z_1);
let _e666 = (*seed);
param_27 = ((_e664 * vec2<f32>(16f, 9f)) + vec2(_e666));
let _e669 = noise_f((&param_27));
let _e674 = swSun;
let _e681 = mix(mix(vec3<f32>(0.42f, 0.41f, 0.5f), (vec3<f32>(0.85f, 0.79f, 0.73f) * _e674), vec3(smoothstep(-0.35f, 0.45f, (((_e659 / _e641) * _e662) + (0.5f * (_e669 - 0.5f)))))), vec3<f32>(0.72f, 0.66f, 0.4f), vec3((0.5f * smoothstep(0.6f, 0.75f, _e635))));
let _e682 = (*e_1);
let _e684 = (*e_1);
param_28 = _e684;
param_29 = -(_e682);
param_30 = max((abs(_e642) - _e641), (((_e645 - 0.95f) - (_e647 * (_e649 - 0.5f))) + ((5f * _e653) * _e655)));
let _e685 = swX_f((&param_28), (&param_29), (&param_30));
let _e686 = (*z_1)[1u];
let _e687 = (*z_1)[0u];
return vec4<f32>(_e681.x, _e681.y, _e681.z, (_e685 * smoothstep(-0.04f, 0.03f, (_e686 + (0.04f * sin((_e687 * 75f)))))));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_31: vec2<f32>;
var param_32: vec2<f32>;
let _e611 = (*p_3);
param_31 = _e611;
let _e612 = hash21_f((&param_31));
let _e613 = (*p_3);
param_32 = ((_e613 + vec2(_e612)) + vec2<f32>(17.3f, 17.3f));
let _e617 = hash21_f((&param_32));
return vec2<f32>(_e612, _e617);
}
fn swCrown_f(z_2: ptr<function, vec2<f32>>, a: ptr<function, vec4<f32>>, b: ptr<function, vec4<f32>>, c_6: ptr<function, vec4<f32>>) -> vec3<f32> {
var phi_7409_: vec3<f32>;
var phi_7410_: vec3<f32>;
let _e612 = (*z_2);
let _e613 = (*a);
let _e616 = (*a);
let _e618 = ((_e612 - _e613.xy) / _e616.zw);
let _e619 = (*z_2);
let _e620 = (*b);
let _e623 = (*b);
let _e625 = ((_e619 - _e620.xy) / _e623.zw);
let _e626 = (*z_2);
let _e627 = (*c_6);
let _e630 = (*c_6);
let _e632 = ((_e626 - _e627.xy) / _e630.zw);
let _e633 = dot(_e618, _e618);
let _e634 = dot(_e625, _e625);
let _e635 = dot(_e632, _e632);
if ((_e633 < _e634) && (_e633 < _e635)) {
phi_7410_ = vec3<f32>(_e618.x, _e618.y, _e633);
} else {
if (_e634 < _e635) {
phi_7409_ = vec3<f32>(_e625.x, _e625.y, _e634);
} else {
phi_7409_ = vec3<f32>(_e632.x, _e632.y, _e635);
}
let _e650 = phi_7409_;
phi_7410_ = _e650;
}
let _e652 = phi_7410_;
return _e652;
}
fn swDye_f(c_7: ptr<function, vec3<f32>>, k: ptr<function, vec3<f32>>) -> vec3<f32> {
var d: vec3<f32>;
let _e611 = (*c_7);
let _e613 = (*k);
let _e616 = (*k);
d = (_e616 * (0.35f + ((0.65f * dot(_e611, vec3<f32>(0.3f, 0.59f, 0.11f))) / max(dot(_e613, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.1f))));
let _e622 = d[0u];
let _e624 = d[1u];
let _e626 = d[2u];
let _e628 = max(_e622, max(_e624, _e626));
if (_e628 > 1f) {
let _e630 = d;
d = mix((_e630 / vec3(_e628)), vec3<f32>(1f, 1f, 1f), vec3(clamp(((_e628 - 1f) * 0.5f), 0f, 1f)));
}
let _e638 = (*c_7);
let _e639 = d;
let _e642 = given.uOwn[7i];
return mix(_e638, _e639, vec3((0.92f * max(_e642, 0f))));
}
fn swInk_f(c_8: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e610 = (*c_8);
let _e613 = (*c_8);
let _e614 = (*k_1);
return clamp(mix(vec3(dot(_e610, vec3<f32>(0.3f, 0.59f, 0.11f))), _e613, vec3(_e614)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn swTree_f(z_3: ptr<function, vec2<f32>>, kind: ptr<function, f32>, seed_1: ptr<function, f32>, e_2: ptr<function, f32>, lean: ptr<function, f32>) -> vec4<f32> {
var a_1: vec4<f32>;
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
var param_50: vec2<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var s: vec3<f32>;
var param_59: vec2<f32>;
var param_60: vec4<f32>;
var param_61: vec4<f32>;
var param_62: vec4<f32>;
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
var param_74: f32;
var r_1: vec2<f32>;
var param_75: vec2<f32>;
var n_1: vec3<f32>;
var param_76: vec2<f32>;
var param_77: vec4<f32>;
var param_78: vec4<f32>;
var param_79: vec4<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var phi_7414_: vec4<f32>;
var phi_7412_: vec4<f32>;
var phi_7413_: vec4<f32>;
var phi_7411_: vec4<f32>;
var phi_7417_: f32;
var phi_7416_: vec4<f32>;
var phi_7415_: vec4<f32>;
var phi_7446_: vec4<f32>;
var phi_7437_: vec4<f32>;
var phi_7418_: f32;
var phi_7419_: f32;
var phi_7426_: vec3<f32>;
var phi_7420_: vec3<f32>;
var phi_7421_: vec3<f32>;
var phi_7422_: vec3<f32>;
var phi_7462_: vec3<f32>;
var phi_7427_: vec3<f32>;
var phi_7428_: vec3<f32>;
var phi_7468_: vec3<f32>;
var phi_7454_: f32;
var phi_7457_: f32;
var phi_7469_: vec3<f32>;
var phi_1372_: bool;
var phi_7493_: vec3<f32>;
var phi_7491_: f32;
var phi_7472_: i32;
var phi_7499_: f32;
var phi_7497_: vec3<f32>;
var phi_7498_: f32;
var phi_7496_: vec3<f32>;
var local: f32;
var local_1: vec3<f32>;
let _e667 = (*lean);
let _e669 = (*z_3)[1u];
let _e671 = (*z_3)[1u];
let _e674 = (*z_3)[0u];
(*z_3)[0u] = (_e674 - ((_e667 * _e669) * _e671));
let _e676 = (*kind);
if (_e676 < 0.5f) {
a_1 = vec4<f32>(0.05f, 0.63f, 0.36f, 0.2f);
phi_7413_ = vec4<f32>(-0.2f, 0.54f, 0.2f, 0.12f);
phi_7411_ = vec4<f32>(0.3f, 0.76f, 0.27f, 0.14f);
} else {
let _e678 = (*kind);
if (_e678 < 1.5f) {
a_1 = vec4<f32>(0f, 0.5f, 0.16f, 0.24f);
phi_7414_ = vec4<f32>(-0.08f, 0.38f, 0.13f, 0.12f);
phi_7412_ = vec4<f32>(0.03f, 0.78f, 0.1f, 0.22f);
} else {
a_1 = vec4<f32>(0.03f, 0.9f, 0.2f, 0.1f);
phi_7414_ = vec4<f32>(-0.15f, 0.63f, 0.19f, 0.06f);
phi_7412_ = vec4<f32>(0.17f, 0.74f, 0.24f, 0.075f);
}
let _e681 = phi_7414_;
let _e683 = phi_7412_;
phi_7413_ = _e681;
phi_7411_ = _e683;
}
let _e685 = phi_7413_;
let _e687 = phi_7411_;
let _e690 = given.uOwn[1i];
let _e691 = max(_e690, 0f);
let _e693 = max(-(_e690), 0f);
let _e694 = (_e691 > 0f);
phi_7417_ = 0.86f;
phi_7416_ = _e685;
phi_7415_ = _e687;
if _e694 {
let _e695 = a_1;
let _e696 = vec4(_e691);
a_1 = mix(_e695, vec4<f32>(0f, 0.3f, 0.27f, 0.17f), _e696);
phi_7417_ = mix(0.86f, 1f, _e691);
phi_7416_ = mix(_e685, vec4<f32>(0f, 0.88f, 0.085f, 0.22f), _e696);
phi_7415_ = mix(_e687, vec4<f32>(0f, 0.58f, 0.18f, 0.18f), _e696);
}
let _e702 = phi_7417_;
let _e704 = phi_7416_;
let _e706 = phi_7415_;
let _e707 = (_e693 > 0f);
phi_7446_ = _e704;
phi_7437_ = _e706;
phi_7418_ = _e702;
if _e707 {
let _e708 = (*seed_1);
param_33 = (_e708 * 3.1f);
let _e710 = hash11_f((&param_33));
let _e713 = (*kind);
let _e715 = (*kind);
let _e719 = ((0.26f + (0.16f * _e710)) * select(1f, 0.7f, ((_e713 > 0.5f) && (_e715 < 1.5f))));
let _e720 = (*seed_1);
param_34 = (_e720 * 5.3f);
let _e722 = hash11_f((&param_34));
let _e724 = (0.13f + (0.08f * _e722));
let _e725 = a_1;
let _e727 = vec4(_e693);
a_1 = mix(_e725, vec4<f32>(0.02f, 0.74f, _e719, _e724), _e727);
phi_7446_ = mix(_e704, vec4<f32>(0f, 0.72f, (_e719 * 0.9f), (_e724 * 0.8f)), _e727);
phi_7437_ = mix(_e706, vec4<f32>(0f, 0.79f, (_e719 * 0.8f), _e724), _e727);
phi_7418_ = mix(_e702, 0.78f, _e693);
}
let _e738 = phi_7446_;
let _e740 = phi_7437_;
let _e742 = phi_7418_;
let _e743 = (*z_3)[1u];
let _e752 = (((0.032f * (1.15f - _e743)) + (0.03f * exp((_e743 * -14f)))) + (0.02f * _e693));
let _e753 = (*z_3)[0u];
let _e754 = (_e743 * 7f);
let _e755 = (*seed_1);
let _e760 = (_e753 - (0.02f * sin((_e754 + (_e755 * 9f)))));
let _e761 = (*e_2);
let _e765 = (*e_2);
param_35 = _e765;
param_36 = -(_e761);
param_37 = (abs(_e760) - _e752);
let _e766 = swX_f((&param_35), (&param_36), (&param_37));
param_38 = _e742;
param_39 = (_e742 - 0.06f);
param_40 = _e743;
let _e770 = swX_f((&param_38), (&param_39), (&param_40));
let _e781 = (*e_2);
let _e784 = (*e_2);
param_41 = _e784;
param_42 = -(_e781);
param_43 = (min(abs((_e760 - ((_e743 - 0.3f) * 0.8f))), abs((_e760 + ((_e743 - 0.28f) * 0.66f)))) - 0.012f);
let _e785 = swX_f((&param_41), (&param_42), (&param_43));
let _e788 = (*kind);
if (_e788 == 1f) {
phi_7419_ = (_e743 + 0.2f);
} else {
phi_7419_ = _e743;
}
let _e792 = phi_7419_;
param_44 = 0.66f;
param_45 = 0.56f;
param_46 = _e792;
let _e793 = swX_f((&param_44), (&param_45), (&param_46));
param_47 = 0.25f;
param_48 = 0.05f;
param_49 = abs(_e690);
let _e796 = swX_f((&param_47), (&param_48), (&param_49));
let _e802 = swL[0u];
let _e807 = (*kind);
let _e809 = (*kind);
let _e811 = ((_e807 > 0.5f) && (_e809 < 1.5f));
let _e812 = vec3(_e811);
let _e816 = mix(select(vec3<f32>(0.2f, 0.15f, 0.16f), vec3<f32>(0.5f, 0.46f, 0.5f), _e812), select(vec3<f32>(0.55f, 0.4f, 0.3f), vec3<f32>(0.95f, 0.91f, 0.84f), _e812), vec3(smoothstep(-0.5f, 0.5f, ((_e760 / max(_e752, 0.004f)) * clamp((_e802 * 4f), -1f, 1f)))));
phi_7426_ = _e816;
if _e811 {
let _e819 = (*seed_1);
param_50 = vec2<f32>((_e760 * 20f), ((_e743 * 38f) + _e819));
let _e822 = noise_f((&param_50));
phi_7426_ = (_e816 * (1f - (0.45f * step(0.72f, _e822))));
}
let _e828 = phi_7426_;
let _e829 = (*kind);
if (_e829 > 1.5f) {
phi_7420_ = vec3<f32>(0.2f, 0.31f, 0.27f);
} else {
phi_7420_ = select(vec3<f32>(0.42f, 0.43f, 0.2f), vec3<f32>(0.72f, 0.55f, 0.2f), _e812);
}
let _e833 = phi_7420_;
let _e836 = given.uKind[3i];
param_51 = _e836;
param_52 = 1f;
let _e837 = swInk_f((&param_51), (&param_52));
let _e840 = given.uPhrase;
let _e844 = mix(_e833, (_e837 * 0.85f), vec3((0.12f + (0.4f * _e840))));
phi_7421_ = _e844;
if _e694 {
let _e845 = (*seed_1);
param_53 = (_e845 * 7.7f);
let _e847 = hash11_f((&param_53));
phi_7421_ = mix(_e844, (vec3<f32>(0.15f, 0.27f, 0.25f) + vec3((0.12f * (_e847 - 0.4f)))), vec3((0.85f * _e691)));
}
let _e856 = phi_7421_;
phi_7422_ = _e856;
if _e707 {
let _e857 = (*seed_1);
param_54 = (_e857 * 9.1f);
let _e859 = hash11_f((&param_54));
phi_7422_ = mix(_e856, mix(vec3<f32>(0.66f, 0.42f, 0.32f), vec3<f32>(0.86f, 0.76f, 0.6f), vec3(_e859)), vec3((0.9f * _e693)));
}
let _e866 = phi_7422_;
let _e869 = given.uOwn[7i];
phi_7462_ = _e828;
phi_7427_ = _e866;
if (_e869 > 0f) {
param_55 = _e866;
param_56 = _e836;
let _e871 = swDye_f((&param_55), (&param_56));
param_57 = _e828;
let _e874 = given.uKind[4i];
param_58 = _e874;
let _e875 = swDye_f((&param_57), (&param_58));
phi_7462_ = _e875;
phi_7427_ = _e871;
}
let _e877 = phi_7462_;
let _e879 = phi_7427_;
let _e882 = given.uOwn[2i];
phi_7428_ = _e879;
if (_e882 < 0f) {
phi_7428_ = mix(_e879, ((_e879 * vec3<f32>(1.15f, 1.05f, 0.8f)) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(-(_e882)));
}
let _e890 = phi_7428_;
let _e892 = ((_e890 * vec3<f32>(0.4f, 0.42f, 0.55f)) + vec3<f32>(0.02f, 0.02f, 0.05f));
let _e896 = swSun;
let _e897 = (mix(((_e890 * 1.3f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(1f, 0.9f, 0.6f), vec3<f32>(0.25f, 0.25f, 0.25f)) * _e896);
phi_7468_ = _e897;
if (_e882 > 0f) {
phi_7468_ = mix(_e897, vec3<f32>(0.95f, 0.97f, 1f), vec3((0.9f * _e882)));
}
let _e903 = phi_7468_;
let _e904 = (*z_3);
param_59 = _e904;
let _e905 = a_1;
param_60 = _e905;
param_61 = _e740;
param_62 = _e738;
let _e906 = swCrown_f((&param_59), (&param_60), (&param_61), (&param_62));
s = _e906;
let _e907 = (*z_3)[0u];
param_63 = 0.75f;
param_64 = 0.55f;
let _e915 = s[2u];
param_65 = _e915;
let _e916 = swX_f((&param_63), (&param_64), (&param_65));
phi_7454_ = _e916;
if _e694 {
let _e927 = (*e_2);
let _e929 = (*z_3)[0u];
let _e932 = (*e_2);
param_66 = _e932;
param_67 = -(_e927);
param_68 = (abs(_e929) - ((0.5f * (0.33f - (0.31f * clamp(((_e743 - 0.1f) * 1.0869565f), 0f, 1f)))) * (1.7f - fract((_e754 + 0.1f)))));
let _e933 = swX_f((&param_66), (&param_67), (&param_68));
param_69 = 1.05f;
param_70 = 1f;
param_71 = _e743;
let _e936 = swX_f((&param_69), (&param_70), (&param_71));
phi_7454_ = mix(_e916, ((_e933 * smoothstep(0.1f, 0.12f, _e743)) * _e936), _e691);
}
let _e940 = phi_7454_;
phi_7457_ = _e940;
if _e707 {
let _e942 = a_1[1u];
let _e943 = (_e942 - 0.06f);
let _e944 = (*e_2);
let _e947 = a_1[2u];
let _e950 = (*e_2);
let _e952 = a_1[2u];
param_72 = (1f + ((2.5f * _e944) / _e947));
param_73 = (1f - ((2.5f * _e950) / _e952));
let _e955 = s[2u];
param_74 = _e955;
let _e956 = swX_f((&param_72), (&param_73), (&param_74));
let _e957 = (*e_2);
let _e959 = (*e_2);
phi_7457_ = mix(_e940, (_e956 * smoothstep((_e943 - _e957), (_e943 + _e959), _e743)), _e693);
}
let _e965 = phi_7457_;
let _e966 = max((max(((_e766 * step(-0.08f, _e743)) * _e770), (((_e785 * smoothstep(0.26f, 0.3f, _e743)) * _e793) * _e796)) * smoothstep(-0.06f, 0.03f, (_e743 + (0.06f * sin((_e907 * 160f)))))), _e965);
if _e707 {
let _e967 = _e906.xy;
let _e968 = swL;
let _e973 = swL;
let _e977 = s[1u];
phi_7469_ = mix(_e892, mix(mix(_e892, _e890, vec3(smoothstep(-0.7f, 0.1f, dot(_e967, _e968)))), _e903, vec3((smoothstep(0.2f, 1f, dot(_e967, _e973)) * smoothstep(0.3f, 1f, (_e977 + 0.6f))))), vec3(_e693));
} else {
phi_7469_ = _e892;
}
let _e986 = phi_7469_;
let _e990 = mix(_e877, _e986, vec3((_e965 / max(_e966, 0.001f))));
let _e991 = (*z_3);
let _e995 = (_e693 >= 1f);
phi_1372_ = _e995;
if !(_e995) {
phi_1372_ = ((_e691 >= 1f) && (_e965 < 0.01f));
}
let _e1001 = phi_1372_;
let _e1002 = select(0i, 9i, _e1001);
phi_7498_ = _e966;
phi_7496_ = _e990;
if ((_e693 < 1f) && (_e1002 < 9i)) {
phi_7493_ = _e990;
phi_7491_ = _e966;
phi_7472_ = _e1002;
loop {
let _e1007 = phi_7493_;
let _e1009 = phi_7491_;
let _e1011 = phi_7472_;
let _e1023 = ((floor((_e991 * 15f)) - vec2<f32>(1f, 1f)) + vec2<f32>(f32((_e1011 - (i32(floor((f32(_e1011) / f32(3i)))) * 3i))), f32((_e1011 / 3i))));
let _e1024 = (*seed_1);
param_75 = (_e1023 + vec2((_e1024 * 13f)));
let _e1028 = hash22_f((&param_75));
r_1 = _e1028;
let _e1032 = (((_e1023 + vec2<f32>(0.15f, 0.15f)) + (_e1028 * 0.7f)) * vec2<f32>(0.06666667f, 0.06666667f));
let _e1033 = (*z_3);
let _e1036 = length(((_e1033 - _e1032) * vec2<f32>(0.8f, 1.15f)));
let _e1037 = (*e_2);
if (_e1036 > (0.052f + _e1037)) {
phi_7499_ = _e1009;
phi_7497_ = _e1007;
continue;
}
param_76 = _e1032;
let _e1040 = a_1;
param_77 = _e1040;
param_78 = _e740;
param_79 = _e738;
let _e1041 = swCrown_f((&param_76), (&param_77), (&param_78), (&param_79));
n_1 = _e1041;
let _e1042 = (*e_2);
let _e1044 = (*e_2);
param_80 = (0.052f + _e1042);
param_81 = (0.052f - _e1044);
param_82 = _e1036;
let _e1046 = swX_f((&param_80), (&param_81), (&param_82));
let _e1048 = n_1[2u];
let _e1050 = r_1[0u];
let _e1058 = (((_e1046 * step((_e1048 + (0.25f * _e1050)), 1.12f)) * (1f - _e693)) * mix(1f, _e965, _e691));
let _e1060 = swL;
let _e1065 = r_1[1u];
let _e1068 = ((0.5f + (0.45f * dot(_e1041.xy, _e1060))) + (0.5f * (_e1065 - 0.5f)));
let _e1075 = max(_e1009, _e1058);
phi_7499_ = _e1075;
phi_7497_ = mix(_e1007, mix(mix(_e892, _e890, vec3(smoothstep(0.15f, 0.5f, _e1068))), _e903, vec3(smoothstep(0.55f, 0.95f, _e1068))), vec3((_e1058 / max(_e1075, 0.001f))));
continue;
continuing {
let _e1081 = phi_7499_;
let _e1083 = phi_7497_;
let _e1084 = (_e1011 + 1i);
phi_7493_ = _e1083;
phi_7491_ = _e1081;
phi_7472_ = _e1084;
local = _e1081;
local_1 = _e1083;
break if !((_e1084 < 9i));
}
}
let _e1125 = local;
phi_7498_ = _e1125;
let _e1128 = local_1;
phi_7496_ = _e1128;
}
let _e1088 = phi_7498_;
let _e1090 = phi_7496_;
return vec4<f32>(_e1090.x, _e1090.y, _e1090.z, _e1088);
}
fn swTower_f(z_4: ptr<function, vec2<f32>>, seed_2: ptr<function, f32>, e_3: ptr<function, f32>) -> vec4<f32> {
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var wz: vec2<f32>;
var wf: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var phi_7505_: f32;
var phi_7508_: vec3<f32>;
let _e636 = (*seed_2);
param_83 = ((_e636 * 3.7f) + 1f);
let _e639 = hash11_f((&param_83));
let _e640 = (*seed_2);
param_84 = ((_e640 * 5.1f) + 2f);
let _e643 = hash11_f((&param_84));
let _e644 = (*seed_2);
param_85 = ((_e644 * 7.9f) + 3f);
let _e647 = hash11_f((&param_85));
let _e652 = (_e647 > 0.7f);
let _e654 = ((0.35f + (0.4f * _e643)) * select(1f, 1.25f, _e652));
if _e652 {
phi_7505_ = 0.5f;
} else {
phi_7505_ = (1.1f + _e639);
}
let _e658 = phi_7505_;
let _e659 = ((0.17f + (0.16f * _e639)) * select(1f, 0.55f, _e652));
let _e661 = (*z_4)[0u];
let _e665 = (*z_4)[1u];
let _e667 = max((abs(_e661) - _e659), (_e665 - _e654));
let _e669 = (*z_4)[1u];
let _e671 = (*z_4)[0u];
let _e677 = (*z_4)[1u];
let _e681 = max(((_e654 - 0.01f) - _e669), ((((abs(_e671) - (_e659 * 1.18f)) * _e658) * 0.9f) + ((_e677 - _e654) * 0.8f)));
let _e682 = (*e_3);
let _e685 = (*e_3);
param_86 = _e685;
param_87 = -(_e682);
param_88 = min(_e667, _e681);
let _e686 = swX_f((&param_86), (&param_87), (&param_88));
let _e687 = (*z_4)[1u];
let _e689 = (_e686 * step(-0.12f, _e687));
if (_e643 > 0.5f) {
let _e698 = given.uKind[0i];
phi_7508_ = _e698;
} else {
let _e701 = given.uKind[2i];
phi_7508_ = _e701;
}
let _e703 = phi_7508_;
param_89 = mix(mix(vec3<f32>(0.93f, 0.88f, 0.78f), vec3<f32>(0.82f, 0.62f, 0.5f), vec3(_e643)), vec3<f32>(0.75f, 0.75f, 0.78f), vec3(step(0.75f, _e639)));
param_90 = _e703;
let _e704 = swDye_f((&param_89), (&param_90));
let _e705 = (*z_4)[0u];
let _e708 = swL[0u];
param_91 = 0.25f;
param_92 = -0.25f;
param_93 = ((_e705 / _e659) * -(clamp((_e708 * 4f), -1f, 1f)));
let _e713 = swX_f((&param_91), (&param_92), (&param_93));
let _e715 = swSun;
let _e719 = (*z_4)[0u];
let _e722 = (*z_4)[1u];
let _e725 = vec2<f32>(((_e719 / _e659) * 1.5f), ((_e654 - _e722) * 7f));
wz = _e725;
wf = abs((fract(_e725) - vec2<f32>(0.5f, 0.5f)));
let _e730 = (*e_3);
let _e731 = (_e730 * 7f);
let _e734 = wf[0u];
let _e737 = wf[1u];
param_94 = _e731;
param_95 = (_e730 * -7f);
param_96 = max((_e734 - 0.17f), (_e737 - 0.25f));
let _e740 = swX_f((&param_94), (&param_95), (&param_96));
let _e742 = wz[0u];
param_97 = 0.5f;
param_98 = 0.2f;
param_99 = _e731;
let _e748 = swX_f((&param_97), (&param_98), (&param_99));
let _e749 = (((_e740 * step(abs(_e742), 1.5f)) * step(_e667, 0f)) * _e748);
let _e756 = given.uOwn[4i];
let _e759 = (*seed_2);
param_100 = (floor(_e725) + vec2((_e759 * 17f)));
let _e763 = hash21_f((&param_100));
let _e765 = given.uPhrase;
swGlow = (((_e749 * _e689) * max(_e756, 0f)) * step(_e763, (0.26f + (0.5f * _e765))));
param_101 = mix(vec3<f32>(0.6f, 0.33f, 0.25f), vec3<f32>(0.4f, 0.42f, 0.5f), vec3(step(0.6f, _e643)));
let _e775 = given.uKind[3i];
param_102 = _e775;
let _e776 = swDye_f((&param_101), (&param_102));
let _e779 = given.uOwn[2i];
let _e787 = (*e_3);
let _e789 = (*e_3);
param_103 = _e789;
param_104 = -(_e787);
param_105 = _e681;
let _e790 = swX_f((&param_103), (&param_104), (&param_105));
let _e792 = mix(mix(mix((_e704 * vec3<f32>(0.62f, 0.62f, 0.72f)), (_e704 * _e715), vec3(_e713)), vec3<f32>(0.3f, 0.3f, 0.36f), vec3((_e749 * 0.8f))), (mix(_e776, vec3<f32>(0.95f, 0.97f, 1f), vec3((0.9f * max(_e779, 0f)))) * (0.75f + (0.4f * _e713))), vec3(_e790));
return vec4<f32>(_e792.x, _e792.y, _e792.z, _e689);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_341_: bool;
var phi_348_: bool;
var phi_355_: bool;
let _e610 = (*uv)[0u];
let _e611 = (_e610 < 0f);
phi_341_ = _e611;
if !(_e611) {
let _e613 = (*uv)[0u];
phi_341_ = (_e613 > 1f);
}
let _e616 = phi_341_;
phi_348_ = _e616;
if !(_e616) {
let _e619 = (*uv)[1u];
phi_348_ = (_e619 < 0f);
}
let _e622 = phi_348_;
phi_355_ = _e622;
if !(_e622) {
let _e625 = (*uv)[1u];
phi_355_ = (_e625 > 1f);
}
let _e628 = phi_355_;
if _e628 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e629 = (*uv);
let _e630 = textureSample(uMapT, uMapS, _e629);
return _e630;
}
fn swSeam_f(u: ptr<function, f32>) -> f32 {
var param_106: f32;
var param_107: f32;
var param_108: f32;
let _e612 = (*u);
param_106 = 1f;
param_107 = 0.97f;
let _e614 = (*u);
param_108 = _e614;
let _e615 = swX_f((&param_106), (&param_107), (&param_108));
return (smoothstep(0f, 0.03f, _e612) * _e615);
}
fn swLoud_f(u_1: ptr<function, f32>) -> f32 {
var param_109: f32;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
let _e612 = (*u_1);
param_109 = _e612;
let _e613 = swSeam_f((&param_109));
let _e614 = (*u_1);
param_110 = vec2<f32>(_e614, 0.22f);
let _e616 = piece_f((&param_110));
let _e618 = (*u_1);
param_111 = vec2<f32>(_e618, 0.5f);
let _e620 = piece_f((&param_111));
return (_e613 * max(_e616.w, _e620.w));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e609 = (*a_2);
let _e610 = cos(_e609);
let _e611 = (*a_2);
let _e612 = sin(_e611);
return mat2x2<f32>(vec2<f32>(_e610, -(_e612)), vec2<f32>(_e612, _e610));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e609 = (*x_1);
let _e611 = (clamp(_e609, 0f, 1f) * 15f);
let _e613 = i32(floor(_e611));
let _e616 = given.uBands[_e613];
let _e621 = given.uBands[min((_e613 + 1i), 15i)];
return mix(_e616, _e621, fract(_e611));
}
fn swSky_f(dir: ptr<function, vec2<f32>>, l: ptr<function, f32>, p_4: ptr<function, vec2<f32>>, sun: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: f32;
var h_1: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var phi_7511_: vec3<f32>;
var phi_7510_: i32;
var local_2: vec3<f32>;
var phi_7523_: f32;
var phi_7516_: vec3<f32>;
var phi_7515_: vec3<f32>;
var phi_7518_: vec3<f32>;
var phi_7517_: vec3<f32>;
var phi_7520_: vec3<f32>;
var phi_7519_: vec3<f32>;
var phi_7524_: vec3<f32>;
var phi_7525_: vec3<f32>;
var phi_7526_: vec3<f32>;
let _e643 = (*l);
let _e646 = (1f / sinh(max(_e643, 0.05f)));
let _e648 = given.uTravel;
let _e651 = given.uTime;
let _e653 = ((_e648 * 0.00033f) + (_e651 * 0.00007f));
let _e654 = (*l);
let _e658 = (*l);
let _e661 = mix(mix(vec3<f32>(0.97f, 0.89f, 0.79f), vec3<f32>(0.87f, 0.89f, 0.86f), vec3(smoothstep(0f, 0.45f, _e654))), vec3<f32>(0.66f, 0.78f, 0.84f), vec3(smoothstep(0.3f, 1.4f, _e658)));
param_112 = 0.6f;
let _e662 = rot_f((&param_112));
let _e663 = (*dir);
let _e671 = ((((_e662 * _e663) * _e646) * 1.7f) + (vec2<f32>(cos(_e653), sin(_e653)) * 60f));
let _e672 = (_e671 * 0.9f);
param_113 = (_e672 + vec2<f32>(5f, 5f));
let _e674 = noise_f((&param_113));
param_114 = (_e672 + vec2<f32>(11f, 11f));
let _e676 = noise_f((&param_114));
let _e679 = (_e671 + (vec2<f32>(_e674, _e676) * 0.8f));
param_115 = 10f;
param_116 = 2.5f;
param_117 = _e646;
let _e680 = swX_f((&param_115), (&param_116), (&param_117));
param_118 = _e679;
let _e681 = noise_f((&param_118));
param_119 = 1f;
let _e683 = rot_f((&param_119));
param_120 = (((_e683 * _e679) * 2.1f) + vec2<f32>(4f, 4f));
let _e687 = noise_f((&param_120));
param_121 = 2.1f;
let _e691 = rot_f((&param_121));
param_122 = (((_e691 * _e679) * 4.6f) + vec2<f32>(9f, 9f));
let _e695 = noise_f((&param_122));
let _e699 = (((0.5f * _e681) + (0.28f * mix(0.5f, _e687, _e680))) + (0.22f * mix(0.5f, _e695, (_e680 * _e680))));
let _e700 = (*sun);
let _e701 = (*p_4);
let _e703 = length((_e700 - _e701));
let _e706 = given.uOwn[4i];
let _e708 = max(-(_e706), 0f);
let _e709 = max(_e706, 0f);
let _e710 = smoothstep(0.45f, 0.69f, _e699);
let _e714 = mix(vec3<f32>(0.985f, 0.95f, 0.9f), vec3<f32>(0.8f, 0.81f, 0.85f), vec3((0.7f * smoothstep(0.56f, 0.82f, _e699))));
let _e715 = (_e709 > 0f);
phi_7523_ = _e710;
phi_7516_ = _e714;
phi_7515_ = _e661;
if _e715 {
let _e716 = (*l);
let _e720 = (*l);
phi_7511_ = mix(vec3<f32>(0.2f, 0.25f, 0.36f), mix(vec3<f32>(0.08f, 0.1f, 0.19f), vec3<f32>(0.02f, 0.025f, 0.06f), vec3(smoothstep(0.3f, 1.3f, _e716))), vec3(smoothstep(0f, 0.4f, _e720)));
phi_7510_ = 0i;
loop {
let _e725 = phi_7511_;
let _e727 = phi_7510_;
let _e728 = (_e727 == 0i);
let _e729 = select(48f, 26f, _e728);
param_123 = (0.4f + f32(_e727));
let _e732 = rot_f((&param_123));
let _e733 = (*p_4);
let _e735 = ((_e732 * _e733) * _e729);
param_124 = (floor(_e735) + vec2<f32>(7f, 7f));
let _e738 = hash22_f((&param_124));
h_1 = _e738;
let _e740 = h_1[0u];
let _e742 = h_1[0u];
let _e744 = h_1[0u];
let _e746 = (0.06f + (((0.09f * _e740) * _e742) * _e744));
let _e755 = given.uRes[1u];
let _e756 = (_e729 / _e755);
param_125 = (_e746 + _e756);
param_126 = (_e746 - _e756);
param_127 = length(((fract(_e735) - vec2<f32>(0.5f, 0.5f)) - ((_e738 - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e759 = swX_f((&param_125), (&param_126), (&param_127));
let _e762 = h_1[1u];
let _e765 = h_1[0u];
let _e768 = h_1[1u];
let _e777 = (_e725 + ((((vec3<f32>(0.95f, 0.95f, 1f) * _e759) * step(0.62f, _e762)) * (0.5f + (0.35f * sin(((_e651 * (0.4f + _e765)) + (_e768 * 40f)))))) * select(0.6f, 1f, _e728)));
local_2 = _e777;
continue;
continuing {
let _e778 = (_e727 + 1i);
phi_7511_ = _e777;
phi_7510_ = _e778;
break if !((_e778 < 2i));
}
}
let _e781 = vec3(_e709);
let _e783 = local_2;
phi_7523_ = (_e710 * (1f - (0.75f * _e709)));
phi_7516_ = mix(_e714, vec3<f32>(0.16f, 0.19f, 0.28f), _e781);
phi_7515_ = mix(_e661, _e783, _e781);
}
let _e790 = phi_7523_;
let _e792 = phi_7516_;
let _e794 = phi_7515_;
let _e795 = (_e708 > 0f);
phi_7518_ = _e792;
phi_7517_ = _e794;
if _e795 {
let _e796 = (*l);
let _e800 = (*l);
let _e804 = (*l);
let _e808 = vec3(_e708);
let _e810 = (*l);
phi_7518_ = mix(_e792, mix(vec3<f32>(0.98f, 0.64f, 0.44f), vec3<f32>(0.48f, 0.34f, 0.46f), vec3(smoothstep(0.1f, 1.2f, _e810))), _e808);
phi_7517_ = mix(_e794, mix(mix(mix(vec3<f32>(1f, 0.77f, 0.48f), vec3<f32>(0.86f, 0.47f, 0.4f), vec3(smoothstep(0f, 0.4f, _e796))), vec3<f32>(0.42f, 0.3f, 0.44f), vec3(smoothstep(0.25f, 0.95f, _e800))), vec3<f32>(0.2f, 0.19f, 0.33f), vec3(smoothstep(0.8f, 1.7f, _e804))), _e808);
}
let _e816 = phi_7518_;
let _e818 = phi_7517_;
let _e821 = given.uOwn[7i];
phi_7520_ = _e816;
phi_7519_ = _e818;
if (_e821 > 0f) {
let _e825 = given.uKind[1i];
let _e827 = (*l);
param_128 = _e818;
param_129 = mix(mix(_e825, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f)), _e825, vec3(smoothstep(0f, 0.9f, _e827)));
let _e831 = swDye_f((&param_128), (&param_129));
param_130 = _e816;
param_131 = mix(_e825, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e833 = swDye_f((&param_130), (&param_131));
phi_7520_ = _e833;
phi_7519_ = _e831;
}
let _e835 = phi_7520_;
let _e837 = phi_7519_;
let _e839 = (*l);
let _e843 = mix(_e837, _e835, vec3(((_e790 * 0.75f) * smoothstep(0.02f, 0.35f, _e839))));
phi_7524_ = _e843;
if _e715 {
phi_7524_ = mix(_e843, vec3<f32>(0.6f, 0.68f, 0.85f), vec3(((0.35f * _e709) * exp((_e703 * -9f)))));
}
let _e852 = phi_7524_;
let _e858 = given.uLevel;
let _e859 = (0.35f * _e858);
param_132 = 0.034f;
param_133 = 0.031f;
param_134 = _e703;
let _e868 = swX_f((&param_132), (&param_133), (&param_134));
let _e880 = mix(mix(_e852, mix(vec3<f32>(1f, 0.92f, 0.78f), vec3<f32>(1f, 0.66f, 0.36f), vec3(_e708)), vec3((((1f - (0.95f * _e709)) * (0.3f + _e859)) * exp((_e703 * -4.5f))))), vec3<f32>(1f, 0.975f, 0.91f), vec3(((max(_e868, (0.5f * exp(((-(_e703) * _e703) * 260f)))) * (0.65f + _e859)) * (1f - abs(_e706)))));
phi_7525_ = _e880;
if _e795 {
let _e882 = (*sun)[1u];
let _e884 = (*p_4)[1u];
param_135 = 0.002f;
param_136 = -0.002f;
param_137 = ((_e703 - 0.032f) - (0.083f * _e708));
let _e896 = swX_f((&param_135), (&param_136), (&param_137));
phi_7525_ = mix(_e880, mix(vec3<f32>(1f, 0.8f, 0.48f), vec3<f32>(0.98f, 0.52f, 0.32f), vec3(clamp((0.5f + ((_e882 - _e884) * 4f)), 0f, 1f))), vec3(((clamp((_e708 * 4f), 0f, 1f) * _e896) * (0.8f + (0.2f * _e858)))));
}
let _e904 = phi_7525_;
phi_7526_ = _e904;
if _e715 {
let _e905 = (*p_4);
let _e906 = (*sun);
param_138 = (((_e905 - _e906) * 42f) + vec2<f32>(4f, 4f));
let _e910 = noise_f((&param_138));
param_139 = 0.052f;
param_140 = 0.049f;
param_141 = _e703;
let _e914 = swX_f((&param_139), (&param_140), (&param_141));
phi_7526_ = mix(_e904, (vec3<f32>(0.93f, 0.92f, 0.86f) * (0.8f + (0.25f * _e910))), vec3(((_e709 * _e914) * (0.85f + (0.15f * _e858)))));
}
let _e922 = phi_7526_;
return _e922;
}
fn swFold0_f(k_2: ptr<function, i32>, a_3: ptr<function, f32>) -> f32 {
let _e610 = (*k_2);
if (_e610 == 0i) {
let _e612 = (*a_3);
let _e618 = (*a_3);
return ((-0.09f + (0.06f * sin(((2f * _e612) + 1f)))) + (0.045f * sin(((5f * _e618) + 2f))));
}
let _e624 = (*k_2);
if (_e624 == 1i) {
let _e626 = (*a_3);
let _e632 = (*a_3);
return ((-0.36f + (0.11f * sin(((3f * _e626) + 0.5f)))) + (0.08f * sin((_e632 + 2f))));
}
let _e637 = (*k_2);
if (_e637 == 2i) {
let _e639 = (*a_3);
let _e645 = (*a_3);
return ((-0.8f + (0.14f * sin(((2f * _e639) + 4f)))) + (0.07f * sin((5f * _e645))));
}
let _e650 = (*a_3);
return (-1.25f + (0.12f * sin(((3f * _e650) + 2f))));
}
fn swLine_f(x_2: ptr<function, f32>, per: ptr<function, f32>, seed_3: ptr<function, f32>) -> f32 {
var param_142: vec2<f32>;
var param_143: vec2<f32>;
let _e613 = (*x_2);
let _e614 = floor(_e613);
let _e615 = (*x_2);
let _e616 = (_e615 - _e614);
let _e621 = (*per);
let _e626 = (*seed_3);
param_142 = vec2<f32>((_e614 - (floor((_e614 / _e621)) * _e621)), _e626);
let _e628 = hash21_f((&param_142));
let _e629 = (_e614 + 1f);
let _e630 = (*per);
let _e635 = (*seed_3);
param_143 = vec2<f32>((_e629 - (floor((_e629 / _e630)) * _e630)), _e635);
let _e637 = hash21_f((&param_143));
return mix(_e628, _e637, ((_e616 * _e616) * (3f - (2f * _e616))));
}
fn swFold_f(k_3: ptr<function, i32>, a_4: ptr<function, f32>) -> f32 {
var param_144: i32;
var param_145: f32;
var phi_7403_: f32;
var phi_7404_: f32;
var phi_7407_: f32;
var phi_7408_: f32;
let _e612 = (*k_3);
param_144 = _e612;
let _e613 = (*a_4);
param_145 = _e613;
let _e614 = swFold0_f((&param_144), (&param_145));
let _e617 = given.uOwn[6i];
phi_7407_ = _e614;
if (_e617 != 0f) {
let _e619 = (*k_3);
if (_e619 == 0i) {
phi_7404_ = -0.09f;
} else {
let _e621 = (*k_3);
if (_e621 == 1i) {
phi_7403_ = -0.36f;
} else {
let _e623 = (*k_3);
phi_7403_ = select(-1.25f, -0.8f, (_e623 == 2i));
}
let _e627 = phi_7403_;
phi_7404_ = _e627;
}
let _e629 = phi_7404_;
phi_7407_ = (_e629 + ((_e614 - _e629) * (1f + _e617)));
}
let _e635 = phi_7407_;
let _e636 = (*k_3);
phi_7408_ = _e635;
if (_e636 == 0i) {
let _e640 = given.uOwn[3i];
phi_7408_ = mix(_e635, -0.06f, max(_e640, 0f));
}
let _e644 = phi_7408_;
return _e644;
}
fn swGap_f(a_5: ptr<function, f32>, b_1: ptr<function, f32>) -> f32 {
let _e610 = (*a_5);
let _e611 = (*b_1);
return (fract(((_e610 - _e611) + 0.5f)) - 0.5f);
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var q_1: vec2<f32>;
var er: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec3<f32>;
var top: array<f32, 4>;
var param_154: i32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var o: vec4<f32>;
var param_161: f32;
var param_162: f32;
var param_163: i32;
var param_164: f32;
var param_165: i32;
var param_166: f32;
var own: array<i32, 3>;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: f32;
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
var param_184: vec3<f32>;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec3<f32>;
var param_191: vec3<f32>;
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
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: vec3<f32>;
var param_213: f32;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var pc: vec4<f32>;
var sg: vec2<f32>;
var param_225: f32;
var o_1: vec4<f32>;
var dg: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var o_2: vec4<f32>;
var param_232: f32;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: vec2<f32>;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: vec2<f32>;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec3<f32>;
var param_270: f32;
var param_271: vec3<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec3<f32>;
var param_278: vec3<f32>;
var param_279: vec3<f32>;
var param_280: vec3<f32>;
var tz: vec2<f32>;
var tf: vec2<f32>;
var th: vec2<f32>;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: vec3<f32>;
var param_289: vec3<f32>;
var param_290: vec3<f32>;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var hh: vec2<f32>;
var param_298: vec2<f32>;
var z_5: vec2<f32>;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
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
var hh_1: vec2<f32>;
var param_314: vec2<f32>;
var z_6: vec2<f32>;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: vec2<f32>;
var param_324: vec3<f32>;
var param_325: f32;
var param_326: vec3<f32>;
var param_327: vec3<f32>;
var param_328: f32;
var param_329: f32;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: vec2<f32>;
var param_334: i32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var z_7: vec2<f32>;
var c_9: vec4<f32>;
var param_339: vec2<f32>;
var param_340: f32;
var param_341: f32;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var o_3: vec4<f32>;
var param_347: i32;
var param_348: f32;
var param_349: i32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var c_10: vec4<f32>;
var param_354: vec2<f32>;
var param_355: f32;
var param_356: f32;
var param_357: vec2<f32>;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: vec2<f32>;
var param_363: f32;
var param_364: f32;
var param_365: vec2<f32>;
var param_366: f32;
var param_367: vec3<f32>;
var param_368: vec3<f32>;
var param_369: f32;
var param_370: f32;
var z_8: vec2<f32>;
var param_371: f32;
var param_372: vec3<f32>;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var fz: vec2<f32>;
var h_2: vec2<f32>;
var param_382: vec2<f32>;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: vec2<f32>;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var phi_7527_: vec2<f32>;
var phi_7528_: vec2<f32>;
var phi_7533_: f32;
var phi_7530_: vec2<f32>;
var phi_7531_: vec2<f32>;
var phi_7535_: f32;
var phi_7534_: vec2<f32>;
var phi_7536_: vec2<f32>;
var phi_2751_: bool;
var phi_7540_: vec2<f32>;
var phi_7545_: vec2<f32>;
var phi_7546_: vec2<f32>;
var phi_7562_: f32;
var phi_7551_: f32;
var phi_7552_: vec3<f32>;
var phi_7556_: f32;
var phi_7640_: i32;
var phi_7557_: i32;
var phi_7948_: i32;
var phi_7791_: i32;
var phi_7663_: i32;
var phi_7662_: i32;
var phi_7789_: i32;
var phi_7566_: i32;
var phi_7568_: i32;
var phi_7573_: i32;
var phi_7574_: i32;
var phi_7575_: f32;
var phi_7576_: f32;
var phi_7606_: f32;
var phi_3246_: bool;
var phi_3293_: bool;
var phi_3294_: bool;
var phi_7635_: bool;
var phi_3305_: bool;
var phi_3315_: bool;
var phi_3326_: bool;
var phi_7636_: bool;
var phi_7944_: i32;
var phi_7658_: i32;
var local_3: i32;
var local_4: i32;
var local_5: i32;
var local_6: f32;
var phi_7714_: f32;
var phi_7707_: i32;
var phi_7733_: f32;
var phi_7709_: f32;
var phi_7711_: f32;
var phi_7730_: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var phi_7736_: vec3<f32>;
var phi_7735_: f32;
var local_11: f32;
var phi_7737_: vec3<f32>;
var phi_3820_: bool;
var phi_7775_: vec3<f32>;
var local_12: f32;
var phi_8280_: vec3<f32>;
var phi_8257_: vec3<f32>;
var local_13: i32;
var phi_7822_: f32;
var phi_7816_: i32;
var phi_7817_: f32;
var phi_7823_: f32;
var phi_7830_: f32;
var phi_7825_: i32;
var local_14: f32;
var phi_7882_: f32;
var phi_7860_: f32;
var phi_7850_: f32;
var phi_7831_: i32;
var phi_7832_: f32;
var phi_7833_: f32;
var phi_7836_: f32;
var phi_7837_: f32;
var phi_7871_: f32;
var phi_7870_: f32;
var phi_7913_: f32;
var phi_7912_: f32;
var phi_7892_: f32;
var phi_7878_: f32;
var local_15: f32;
var local_16: f32;
var phi_8192_: f32;
var phi_8167_: f32;
var phi_7904_: f32;
var phi_8029_: f32;
var phi_7914_: f32;
var local_17: f32;
var phi_8189_: f32;
var phi_8164_: f32;
var phi_8094_: f32;
var phi_8069_: f32;
var phi_8031_: f32;
var phi_8028_: f32;
var phi_8026_: f32;
var phi_8018_: f32;
var phi_8013_: f32;
var local_18: i32;
var phi_8255_: vec3<f32>;
var phi_7989_: i32;
var local_19: i32;
var phi_8047_: f32;
var phi_8043_: vec3<f32>;
var phi_8054_: f32;
var phi_8048_: vec3<f32>;
var phi_8052_: vec3<f32>;
var phi_8051_: vec3<f32>;
var phi_8060_: f32;
var phi_8063_: vec3<f32>;
var phi_8074_: vec3<f32>;
var phi_8073_: i32;
var local_20: f32;
var phi_5266_: bool;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: vec3<f32>;
var phi_8085_: vec3<f32>;
var phi_8109_: f32;
var phi_8129_: f32;
var phi_8172_: f32;
var phi_8143_: vec3<f32>;
var phi_8148_: vec3<f32>;
var phi_8149_: vec3<f32>;
var phi_8363_: vec3<f32>;
var phi_8362_: vec3<f32>;
var phi_8361_: vec3<f32>;
var phi_8308_: i32;
var phi_8306_: f32;
var phi_8309_: f32;
var phi_8310_: f32;
var phi_5788_: bool;
var phi_8315_: f32;
var phi_8329_: f32;
var phi_8318_: i32;
var phi_8321_: i32;
var phi_8319_: f32;
var phi_8324_: i32;
var local_25: f32;
var phi_8330_: f32;
var phi_5923_: bool;
var phi_5930_: bool;
var phi_5945_: bool;
var phi_8349_: vec4<f32>;
var phi_8471_: vec3<f32>;
var phi_8470_: vec3<f32>;
var phi_8406_: i32;
var phi_8407_: f32;
var phi_8408_: f32;
var phi_8418_: f32;
var local_26: f32;
var phi_6079_: bool;
var phi_8432_: f32;
var phi_6146_: bool;
var phi_6168_: bool;
var phi_8435_: vec4<f32>;
var phi_8436_: vec3<f32>;
var phi_8538_: vec3<f32>;
var local_27: i32;
var phi_8537_: vec3<f32>;
var phi_8543_: vec3<f32>;
var phi_8542_: vec3<f32>;
var phi_8539_: i32;
var phi_8544_: vec3<f32>;
var phi_8546_: vec3<f32>;
var phi_8550_: vec3<f32>;
var phi_8553_: vec3<f32>;
var phi_8551_: i32;
var phi_8554_: f32;
var phi_8556_: vec3<f32>;
var phi_8557_: vec3<f32>;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
let _e893 = given.uVar;
let _e894 = (_e893 > 0.5f);
let _e897 = given.uRes[0u];
let _e901 = given.uRes[1u];
let _e903 = smoothstep(0.2f, 0.75f, ((0.5f * _e897) / _e901));
let _e904 = (*p_5);
let _e905 = (*p_5);
param_146 = (_e905 * 30f);
let _e907 = noise_f((&param_146));
let _e908 = (*p_5);
param_147 = ((_e908 * 30f) + vec2<f32>(31f, 31f));
let _e911 = noise_f((&param_147));
if _e894 {
phi_7527_ = vec2<f32>((0.07f * _e903), 0.015f);
} else {
phi_7527_ = vec2<f32>((-0.17f * _e903), -0.045f);
}
let _e921 = phi_7527_;
let _e924 = given.uSpace;
let _e928 = ((select(0.275f, 0.29f, _e894) * mix(1.04f, 0.96f, _e924)) * mix(0.52f, 1f, _e903));
let _e931 = given.uOwn[0i];
let _e932 = max(_e931, 0f);
let _e935 = given.uOwn[5i];
let _e936 = max(_e935, 0f);
let _e938 = max(-(_e935), 0f);
let _e940 = max(-(_e931), 0f);
let _e943 = given.uOwn[3i];
let _e944 = max(_e943, 0f);
let _e946 = max(-(_e943), 0f);
let _e949 = given.uOwn[2i];
let _e950 = max(_e949, 0f);
let _e952 = max(-(_e949), 0f);
phi_7533_ = _e928;
phi_7530_ = _e921;
if (_e936 > 0f) {
if _e894 {
phi_7528_ = vec2<f32>((0.12f * _e903), 0.1f);
} else {
phi_7528_ = vec2<f32>((0.1f * _e903), -0.82f);
}
let _e959 = phi_7528_;
phi_7533_ = (_e928 * (1f + (select(1.35f, 0.75f, _e894) * _e936)));
phi_7530_ = mix(_e921, _e959, vec2(_e936));
}
let _e967 = phi_7533_;
let _e969 = phi_7530_;
phi_7535_ = _e967;
phi_7534_ = _e969;
if (_e938 > 0f) {
if _e894 {
phi_7531_ = vec2<f32>(0f, 0.05f);
} else {
phi_7531_ = vec2<f32>((0.02f * _e903), -0.06f);
}
let _e974 = phi_7531_;
phi_7535_ = (_e967 * (1f - (select(0.58f, 0.52f, _e894) * _e938)));
phi_7534_ = mix(_e969, _e974, vec2(_e938));
}
let _e982 = phi_7535_;
let _e984 = phi_7534_;
if _e894 {
phi_7536_ = (vec2<f32>(-0.34f, 0.4f) * _e982);
} else {
phi_7536_ = vec2<f32>(mix(0.16f, 0.62f, _e903), 0.33f);
}
let _e989 = phi_7536_;
let _e990 = (_e984 + _e989);
let _e991 = !(_e894);
phi_2751_ = _e991;
if _e991 {
phi_2751_ = (_e935 != 0f);
}
let _e994 = phi_2751_;
phi_7540_ = _e990;
if _e994 {
phi_7540_ = (_e990 + (((_e921 - _e984) * mix(1f, 0.85f, _e936)) + vec2<f32>(0f, 0.02f)));
}
let _e1001 = phi_7540_;
let _e1004 = given.uOwn[4i];
phi_7546_ = _e1001;
if (_e1004 < 0f) {
if _e894 {
phi_7545_ = vec2<f32>(-0.5f, 0.42f);
} else {
phi_7545_ = mix(vec2<f32>(0.95f, 0.75f), vec2<f32>(0.35f, 1.02f), vec2(_e936));
}
let _e1009 = phi_7545_;
phi_7546_ = mix(_e1001, (_e984 + (_e1009 * _e982)), vec2(-(_e1004)));
}
let _e1016 = phi_7546_;
let _e1018 = normalize((_e1016 - _e984));
let _e1019 = ((_e904 + ((vec2<f32>(_e907, _e911) - vec2<f32>(0.5f, 0.5f)) * 0.003f)) - _e984);
q_1 = _e1019;
let _e1021 = max(length(_e1019), 0.0005f);
let _e1023 = (_e1019 / vec2(_e1021));
er = _e1023;
let _e1025 = er[1u];
let _e1028 = er[0u];
let _e1030 = (_e1021 / _e982);
let _e1031 = log(_e1030);
phi_7562_ = _e1031;
if _e894 {
phi_7562_ = -(_e1031);
}
let _e1034 = phi_7562_;
let _e1036 = given.uTravel;
let _e1038 = fract((_e1036 * 0.007f));
let _e1040 = q_1[1u];
let _e1042 = q_1[0u];
if (abs(_e1042) < 0.000001f) {
phi_7551_ = 0.000001f;
} else {
let _e1045 = q_1[0u];
phi_7551_ = _e1045;
}
let _e1047 = phi_7551_;
let _e1049 = (atan2(_e1040, _e1047) * 0.15915494f);
let _e1051 = fract((_e1049 + _e1038));
let _e1052 = (_e1051 * 6.2831855f);
let _e1053 = (_e901 * _e1021);
let _e1054 = (0.9f / _e1053);
let _e1056 = sin(_e1052);
let _e1057 = vec2<f32>(cos(_e1052), _e1056);
swL = normalize(vec2<f32>(dot(_e1018, vec2<f32>(-(_e1025), _e1028)), 0.45f));
let _e1062 = given.uLevel;
swSun = mix(vec3<f32>(0.94f, 0.94f, 0.98f), vec3<f32>(1.06f, 1f, 0.9f), vec3((0.3f + (0.7f * _e1062))));
swGlow = 0f;
let _e1067 = max(_e1004, 0f);
let _e1068 = vec3(_e1067);
let _e1072 = vec3(max(-(_e1004), 0f));
swDim = (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.29f, 0.36f, 0.54f), _e1068) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.72f, 0.55f, 0.56f), _e1072));
param_148 = _e1051;
let _e1076 = given.uLoop;
param_149 = _e1076;
let _e1077 = swGap_f((&param_148), (&param_149));
let _e1081 = exp(((-(_e1077) * _e1077) * 130f));
let _e1084 = given.uCue;
let _e1085 = (1f - _e1084);
param_150 = (_e1049 - 0.25f);
param_151 = _e1085;
let _e1086 = swGap_f((&param_150), (&param_151));
let _e1090 = exp(((-(_e1086) * _e1086) * 60f));
let _e1091 = (_e1090 * _e1084);
swWave = (((_e1090 * 4f) * _e1084) * _e1085);
let _e1102 = (select(1.2f, 1.25f, _e894) * ((1f + (select(0.65f, 0.2f, _e894) * _e938)) - (_e936 * select(0.3f, 0.15f, _e894))));
phi_7552_ = vec3<f32>(0.94f, 0.89f, 0.83f);
if (_e1004 != 0f) {
phi_7552_ = mix(vec3<f32>(0.94f, 0.89f, 0.83f), select(vec3<f32>(0.95f, 0.66f, 0.46f), vec3<f32>(0.2f, 0.25f, 0.36f), vec3((_e1004 > 0f))), vec3(abs(_e1004)));
}
let _e1111 = phi_7552_;
let _e1114 = given.uKind[1i];
param_152 = _e1111;
param_153 = mix(_e1114, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f));
let _e1116 = swDye_f((&param_152), (&param_153));
if _e894 {
phi_7556_ = -0.6f;
} else {
phi_7556_ = min(1f, _e1030);
}
let _e1121 = phi_7556_;
let _e1123 = (0.5f + ((0.5f * dot(_e1023, _e1018)) * _e1121));
phi_7640_ = 4i;
phi_7557_ = 0i;
phi_7948_ = -1i;
phi_7791_ = -1i;
phi_7663_ = -1i;
loop {
let _e1125 = phi_7640_;
let _e1127 = phi_7557_;
let _e1129 = phi_7948_;
let _e1131 = phi_7791_;
let _e1133 = phi_7663_;
let _e1134 = f32(_e1127);
param_154 = _e1127;
param_155 = _e1052;
let _e1135 = swFold_f((&param_154), (&param_155));
let _e1137 = (41f - (6f * _e1134));
param_156 = (_e1051 * _e1137);
param_157 = _e1137;
param_158 = (30f + _e1134);
let _e1140 = swLine_f((&param_156), (&param_157), (&param_158));
let _e1143 = (1f - _e944);
let _e1147 = given.uOwn[6i];
let _e1149 = max(-(_e1147), 0f);
let _e1150 = (0.8f * _e1149);
top[_e1127] = (_e1135 + (((0.03f * (_e1140 - 0.5f)) * _e1143) * (1f - _e1150)));
let _e1155 = top[_e1127];
phi_7662_ = _e1133;
local_6 = _e1147;
local_11 = _e1149;
local_12 = _e1150;
local_15 = _e1143;
local_16 = _e1143;
local_17 = _e1143;
local_26 = _e1147;
if (_e1034 < (_e1155 - _e1054)) {
phi_7662_ = _e1127;
}
let _e1159 = phi_7662_;
let _e1160 = top[_e1127];
let _e1164 = (_e1034 < ((_e1160 + 0.03f) + (0.03f * _e1134)));
phi_7789_ = _e1131;
local_4 = _e1159;
local_5 = _e1159;
if _e1164 {
phi_7789_ = _e1127;
}
let _e1166 = phi_7789_;
phi_7636_ = _e1164;
local_13 = _e1166;
local_19 = _e1166;
if (_e1127 < 3i) {
let _e1168 = (_e1127 == 0i);
if _e1168 {
phi_7566_ = 9i;
} else {
phi_7566_ = select(3i, 5i, (_e1127 == 1i));
}
let _e1172 = phi_7566_;
if _e1168 {
phi_7568_ = 0i;
} else {
phi_7568_ = select(14i, 9i, (_e1127 == 1i));
}
let _e1176 = phi_7568_;
let _e1177 = top[_e1127];
phi_7574_ = (_e1176 + min(i32((fract((_e1051 - (0.035f * max((_e1034 - _e1177), 0f)))) * f32(_e1172))), (_e1172 - 1i)));
if (_e940 > 0.5f) {
if _e1168 {
param_159 = _e1051;
param_160 = 0.5f;
let _e1190 = swGap_f((&param_159), (&param_160));
phi_7573_ = select(2i, 4i, (abs(_e1190) < 0.07f));
} else {
phi_7573_ = select(15i, 9i, (_e1127 == 1i));
}
let _e1197 = phi_7573_;
phi_7574_ = _e1197;
}
let _e1199 = phi_7574_;
let _e1201 = table_0[_e1199];
o = _e1201;
param_161 = _e1051;
let _e1203 = o[0u];
param_162 = _e1203;
let _e1204 = swGap_f((&param_161), (&param_162));
let _e1208 = o[2u];
let _e1209 = (_e1208 * _e1102);
phi_7606_ = _e1209;
if (_e940 > 0f) {
if (_e1199 == 2i) {
phi_7576_ = 1.2f;
} else {
if (_e1199 == 4i) {
phi_7575_ = 1.1f;
} else {
phi_7575_ = select(0f, 1.2f, (_e1199 == 15i));
}
let _e1216 = phi_7575_;
phi_7576_ = _e1216;
}
let _e1218 = phi_7576_;
phi_7606_ = (_e1209 * mix(1f, _e1218, _e940));
}
let _e1222 = phi_7606_;
let _e1223 = (_e943 != 0f);
phi_3246_ = _e1223;
if !(_e1223) {
phi_3246_ = (_e1147 != 0f);
}
let _e1227 = phi_3246_;
if _e1227 {
let _e1228 = o[0u];
param_163 = _e1127;
param_164 = (_e1228 * 6.2831855f);
let _e1230 = swFold_f((&param_163), (&param_164));
let _e1231 = o[0u];
param_165 = _e1127;
param_166 = (_e1231 * 6.2831855f);
let _e1233 = swFold0_f((&param_165), (&param_166));
let _e1236 = o[1u];
o[1u] = (_e1236 + (_e1230 - _e1233));
}
phi_7635_ = _e1164;
if ((_e932 > 0f) || (_e946 > 0f)) {
phi_3294_ = _e1164;
if !(_e1164) {
let _e1242 = top[_e1127];
let _e1244 = (_e1034 > (_e1242 - 0.1f));
phi_3293_ = _e1244;
if _e1244 {
let _e1245 = top[_e1127];
phi_3293_ = (_e1034 < (_e1245 + 0.55f));
}
let _e1249 = phi_3293_;
phi_3294_ = _e1249;
}
let _e1251 = phi_3294_;
phi_7635_ = _e1251;
}
let _e1253 = phi_7635_;
let _e1254 = (_e1222 > 0.03f);
phi_3305_ = _e1254;
if _e1254 {
let _e1256 = o[1u];
phi_3305_ = (_e1034 > (_e1256 - 0.03f));
}
let _e1260 = phi_3305_;
phi_3315_ = _e1260;
if _e1260 {
let _e1262 = o[1u];
phi_3315_ = (_e1034 < (_e1262 + (_e1222 * 1.5f)));
}
let _e1267 = phi_3315_;
phi_3326_ = _e1267;
if _e1267 {
let _e1269 = o[3u];
phi_3326_ = ((abs(_e1204) * 6.2831855f) < (_e1222 * select(1.2f, 0.75f, (_e1269 == 1f))));
}
let _e1275 = phi_3326_;
own[_e1127] = select(-1i, _e1199, _e1275);
phi_7636_ = (_e1253 || _e1275);
}
let _e1280 = phi_7636_;
phi_7944_ = _e1129;
phi_7658_ = _e1125;
if _e1280 {
phi_7944_ = _e1127;
phi_7658_ = min(_e1125, _e1127);
}
let _e1283 = phi_7944_;
let _e1285 = phi_7658_;
local_3 = _e1285;
local_18 = _e1283;
local_27 = _e1283;
continue;
continuing {
let _e1286 = (_e1127 + 1i);
phi_7640_ = _e1285;
phi_7557_ = _e1286;
phi_7948_ = _e1283;
phi_7791_ = _e1166;
phi_7663_ = _e1159;
break if !((_e1286 < 4i));
}
}
let _e1290 = local_3;
let _e1292 = local_4;
let _e1293 = max(_e1290, _e1292);
let _e1295 = local_5;
phi_8257_ = vec3<f32>(0f, 0f, 0f);
if (_e1295 < 0i) {
param_167 = _e1023;
param_168 = _e1034;
let _e1297 = (*p_5);
param_169 = _e1297;
param_170 = _e1016;
let _e1298 = swSky_f((&param_167), (&param_168), (&param_169), (&param_170));
let _e1300 = local_6;
let _e1301 = max(_e1300, 0f);
phi_8280_ = _e1298;
if (_e1034 < (0.6f + _e1301)) {
param_171 = (1f - abs(((2f * fract((_e1051 + 0.1f))) - 1f)));
let _e1310 = band_f((&param_171));
let _e1311 = (_e1051 * 5f);
param_172 = _e1311;
param_173 = 5f;
param_174 = 1f;
let _e1312 = swLine_f((&param_172), (&param_173), (&param_174));
param_175 = (_e1051 * 17f);
param_176 = 17f;
param_177 = 2f;
let _e1317 = swLine_f((&param_175), (&param_176), (&param_177));
param_178 = (_e1051 * 70f);
param_179 = 70f;
param_180 = 3f;
let _e1321 = swLine_f((&param_178), (&param_179), (&param_180));
param_181 = (_e1051 * 23f);
param_182 = 23f;
param_183 = 7f;
let _e1326 = swLine_f((&param_181), (&param_182), (&param_183));
let _e1330 = ((((0.03f + (0.27f * pow(_e1312, 1.7f))) + (0.06f * _e1317)) + (0.014f * _e1321)) + ((0.16f * _e1310) * (0.35f + (0.65f * _e1326))));
let _e1333 = given.uKind[0i];
param_184 = _e1333;
param_185 = 0.7f;
let _e1334 = swInk_f((&param_184), (&param_185));
let _e1338 = given.uDrone;
let _e1345 = (mix(vec3<f32>(0.57f, 0.64f, 0.77f), ((_e1334 * 0.6f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.1f + (0.25f * _e1338)))) * (0.92f + (0.16f * _e1123)));
phi_7736_ = _e1345;
phi_7735_ = _e1330;
if (_e1301 > 0f) {
phi_7714_ = 0f;
phi_7707_ = 0i;
phi_7733_ = 0f;
loop {
let _e1348 = phi_7714_;
let _e1350 = phi_7707_;
let _e1352 = phi_7733_;
let _e1353 = (_e1350 == 0i);
let _e1354 = select(19f, 11f, _e1353);
let _e1356 = f32(_e1350);
let _e1358 = ((_e1051 * _e1354) + (0.5f * _e1356));
let _e1359 = floor(_e1358);
param_186 = vec2<f32>((_e1359 - (floor((_e1359 / _e1354)) * _e1354)), (51f + _e1356));
let _e1366 = hash21_f((&param_186));
let _e1369 = (0.4f * _e1366);
param_187 = vec2<f32>((_e1051 * 90f), (_e1034 * 16f));
let _e1374 = noise_f((&param_187));
param_188 = vec2<f32>((_e1051 * 240f), (_e1034 * 45f));
let _e1380 = noise_f((&param_188));
let _e1384 = (((fract(_e1358) - 0.3f) - _e1369) + ((0.1f * (_e1374 - 0.5f)) + (0.07f * (_e1380 - 0.5f))));
if _e1353 {
phi_7709_ = (0.38f + _e1369);
} else {
phi_7709_ = (0.25f + (0.24f * _e1366));
}
let _e1389 = phi_7709_;
if (_e1384 < 0f) {
phi_7711_ = (0.42f + (0.3f * _e1366));
} else {
phi_7711_ = (0.72f - (0.3f * _e1366));
}
let _e1397 = phi_7711_;
let _e1402 = ((_e1389 * (1f - (abs(_e1384) / _e1397))) + (0.08f * _e1310));
let _e1403 = max(_e1348, _e1402);
phi_7730_ = _e1352;
local_7 = _e1403;
if (_e1034 < _e1402) {
let _e1406 = swL[0u];
phi_7730_ = smoothstep(-0.03f, 0.03f, (_e1384 * -(clamp((_e1406 * 5f), -1f, 1f))));
}
let _e1413 = phi_7730_;
local_8 = _e1413;
local_9 = _e1413;
local_10 = _e1413;
continue;
continuing {
let _e1414 = (_e1350 + 1i);
phi_7714_ = _e1403;
phi_7707_ = _e1414;
phi_7733_ = _e1413;
break if !((_e1414 < 2i));
}
}
let _e1418 = local_7;
let _e1421 = local_8;
let _e1423 = local_9;
let _e1425 = local_10;
let _e1426 = vec3<f32>(_e1421, _e1423, _e1425);
param_189 = vec2<f32>((_e1051 * 120f), (_e1034 * 8f));
let _e1432 = noise_f((&param_189));
phi_7736_ = mix(_e1345, mix(mix(vec3<f32>(0.22f, 0.26f, 0.36f), vec3<f32>(0.56f, 0.52f, 0.53f), _e1426), mix(vec3<f32>(0.6f, 0.68f, 0.83f), vec3<f32>(1f, 0.98f, 0.96f), _e1426), vec3(smoothstep(0.2f, 0.25f, ((_e1034 + (0.16f * _e1432)) + (0.12f * _e950))))), vec3((0.95f * _e1301)));
phi_7735_ = mix(_e1330, _e1418, _e1301);
}
let _e1444 = phi_7736_;
let _e1446 = phi_7735_;
let _e1448 = local_11;
let _e1453 = given.uOwn[7i];
let _e1454 = (_e1453 > 0f);
phi_7737_ = _e1444;
if _e1454 {
param_190 = _e1444;
param_191 = mix(_e1333, _e1114, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e1456 = swDye_f((&param_190), (&param_191));
phi_7737_ = mix(_e1456, _e1444, vec3((0.6f * _e1301)));
}
let _e1461 = phi_7737_;
let _e1470 = swDim;
param_192 = 0.12f;
param_193 = -0.02f;
param_194 = _e1034;
let _e1477 = swX_f((&param_192), (&param_193), (&param_194));
let _e1482 = (-0.9f / _e1053);
param_195 = _e1054;
param_196 = _e1482;
param_197 = (_e1034 - (_e1446 - (0.9f * _e1448)));
let _e1484 = swX_f((&param_195), (&param_196), (&param_197));
param_198 = (_e1051 * 9f);
param_199 = 9f;
param_200 = 11f;
let _e1488 = swLine_f((&param_198), (&param_199), (&param_200));
param_201 = (_e1051 * 31f);
param_202 = 31f;
param_203 = 12f;
let _e1493 = swLine_f((&param_201), (&param_202), (&param_203));
param_204 = (_e1311 + 0.5f);
param_205 = 5f;
param_206 = 14f;
let _e1498 = swLine_f((&param_204), (&param_205), (&param_206));
let _e1500 = (((-0.05f + (0.24f * pow(_e1488, 1.4f))) + (0.04f * _e1493)) + ((0.2f * _e1338) * _e1498));
let _e1501 = (_e1051 * 13f);
param_207 = _e1501;
param_208 = 13f;
param_209 = 8f;
let _e1502 = swLine_f((&param_207), (&param_208), (&param_209));
let _e1503 = (_e1051 * 260f);
param_210 = vec2<f32>(floor(_e1503), 5f);
let _e1512 = hash21_f((&param_210));
let _e1519 = (smoothstep(0.45f, 0.6f, _e1502) * smoothstep(-0.07f, -0.02f, (_e1034 - _e1500)));
param_211 = (((_e1057 * exp(_e1034)) * 8f) + vec2<f32>(3f, 3f));
let _e1530 = noise_f((&param_211));
let _e1535 = (0.82f + (0.3f * _e1123));
param_212 = _e1333;
param_213 = 0.8f;
let _e1540 = swInk_f((&param_212), (&param_213));
let _e1544 = mix(mix((mix(vec3<f32>(0.6f, 0.52f, 0.61f), vec3<f32>(0.65f, 0.65f, 0.5f), vec3(smoothstep(0.2f, 0.8f, _e1530))) * _e1535), vec3<f32>(0.33f, 0.43f, 0.45f), vec3((0.85f * _e1519))), (_e1540 * 0.75f), vec3((0.3f * _e1338)));
let _e1545 = (_e949 != 0f);
phi_3820_ = _e1545;
if !(_e1545) {
phi_3820_ = _e1454;
}
let _e1548 = phi_3820_;
phi_7775_ = _e1544;
if _e1548 {
param_214 = mix(mix(_e1544, mix(vec3<f32>(0.9f, 0.93f, 0.99f), vec3<f32>(0.4f, 0.48f, 0.56f), vec3((0.8f * _e1519))), vec3((0.85f * _e950))), (vec3<f32>(0.87f, 0.7f, 0.5f) * _e1535), vec3((0.9f * _e952)));
param_215 = _e1333;
let _e1559 = swDye_f((&param_214), (&param_215));
phi_7775_ = _e1559;
}
let _e1561 = phi_7775_;
let _e1562 = swDim;
let _e1566 = local_12;
param_216 = (_e1501 + 0.5f);
param_217 = 13f;
param_218 = 4f;
let _e1572 = swLine_f((&param_216), (&param_217), (&param_218));
param_219 = 0.05f;
param_220 = -0.1f;
param_221 = (_e1034 - (0.06f * _e1572));
let _e1575 = swX_f((&param_219), (&param_220), (&param_221));
param_222 = _e1054;
param_223 = _e1482;
param_224 = (_e1034 - ((_e1500 + (((0.04f * (max(0f, (1f - (2.4f * abs((fract(_e1503) - 0.5f))))) * (0.4f + (0.6f * _e1512)))) * smoothstep(0.5f, 0.62f, _e1502)) * (1f - _e952))) - (_e1566 + (0.6f * _e944))));
let _e1581 = swX_f((&param_222), (&param_223), (&param_224));
phi_8280_ = mix(mix(_e1298, mix((mix(_e1461, (vec3<f32>(0.9f, 0.93f, 1f) * (0.85f + (0.2f * _e1123))), vec3(((0.65f * _e950) * (1f - _e1301)))) * _e1470), _e1116, vec3(((((1f - (0.6f * _e1301)) * 0.15f) + (0.2f * _e924)) + (0.5f * _e1477)))), vec3(_e1484)), mix((_e1561 * _e1562), _e1116, vec3((0.08f + ((0.2f + (0.5f * _e924)) * _e1575)))), vec3(_e1581));
}
let _e1585 = phi_8280_;
phi_8257_ = _e1585;
}
let _e1587 = phi_8257_;
let _e1588 = -(_e1034);
let _e1590 = sinh(max(_e1588, 0.08f));
let _e1591 = (1f / _e1590);
let _e1592 = (_e1057 * _e1591);
pc = vec4<f32>(0f, 0f, 0f, 0f);
let _e1594 = local_13;
phi_8189_ = 0f;
phi_8164_ = 0f;
phi_8094_ = 0f;
phi_8069_ = 0f;
phi_8031_ = 0f;
phi_8028_ = 0f;
phi_8026_ = 0f;
phi_8018_ = 0f;
phi_8013_ = 0f;
if (_e1594 >= 0i) {
param_225 = (_e1038 * -6.2831855f);
let _e1598 = rot_f((&param_225));
let _e1599 = (_e1598 * _e1018);
sg = _e1599;
phi_7822_ = 0f;
phi_7816_ = 0i;
loop {
let _e1601 = phi_7822_;
let _e1603 = phi_7816_;
let _e1605 = table_1[_e1603];
o_1 = _e1605;
let _e1607 = (_e1592 - _e1605.xy);
dg = _e1607;
let _e1611 = o_1[2u];
let _e1613 = (-(dot(_e1607, _e1599)) / (_e1611 * 1.8f));
let _e1615 = dg[0u];
let _e1617 = sg[1u];
let _e1620 = dg[1u];
let _e1622 = sg[0u];
let _e1626 = o_1[2u];
let _e1629 = o_1[3u];
if (_e1629 < 2.5f) {
phi_7817_ = (0.04f + (0.2f * smoothstep(0.4f, 0.75f, _e1613)));
} else {
phi_7817_ = 0.14f;
}
let _e1635 = phi_7817_;
phi_7823_ = _e1613;
if (_e940 > 0f) {
phi_7823_ = mix(_e1613, select(9f, _e1613, (((_e1603 == 2i) || (_e1603 == 4i)) || (_e1603 == 15i))), _e940);
}
let _e1645 = phi_7823_;
param_226 = 1.05f;
param_227 = 0.5f;
param_228 = _e1645;
let _e1647 = swX_f((&param_226), (&param_227), (&param_228));
param_229 = 0.05f;
param_230 = -0.05f;
param_231 = ((abs(((_e1615 * _e1617) - (_e1620 * _e1622))) / _e1626) - _e1635);
let _e1650 = swX_f((&param_229), (&param_230), (&param_231));
let _e1652 = max(_e1601, ((smoothstep(-0.02f, 0.02f, _e1645) * _e1647) * _e1650));
local_30 = _e1652;
continue;
continuing {
let _e1653 = (_e1603 + 1i);
phi_7822_ = _e1652;
phi_7816_ = _e1653;
break if !((_e1653 < 17i));
}
}
let _e1656 = (_e944 > 0f);
phi_7882_ = 0f;
if _e1656 {
phi_7830_ = 9f;
phi_7825_ = 0i;
loop {
let _e1658 = phi_7830_;
let _e1660 = phi_7825_;
let _e1662 = table_0[_e1660];
o_2 = _e1662;
param_232 = _e1051;
let _e1664 = o_2[0u];
param_233 = _e1664;
let _e1665 = swGap_f((&param_232), (&param_233));
let _e1668 = o_2[2u];
let _e1673 = o_2[1u];
let _e1676 = o_2[2u];
let _e1678 = o_2[1u];
let _e1684 = vec2<f32>(((_e1665 * 6.2831855f) / (0.36f + (0.3f * _e1668))), (((_e1034 - _e1673) + 0.09f) / (0.1f + ((0.3f * _e1676) * select(0.6f, 1f, (_e1678 < -0.25f))))));
let _e1686 = min(_e1658, dot(_e1684, _e1684));
local_14 = _e1686;
continue;
continuing {
let _e1687 = (_e1660 + 1i);
phi_7830_ = _e1686;
phi_7825_ = _e1687;
break if !((_e1687 < 17i));
}
}
param_234 = vec2<f32>(((_e1056 * 4f) + 9f), (_e1034 * 6f));
let _e1694 = noise_f((&param_234));
param_235 = ((_e1057 * 9f) + vec2((_e1034 * 7f)));
let _e1699 = noise_f((&param_235));
let _e1704 = local_14;
phi_7882_ = smoothstep(0f, 0.12f, ((_e1704 - mix(9.5f, 0.55f, _e944)) + (0.5f * ((_e1694 + (_e1699 * 0.6f)) - 0.8f))));
}
let _e1711 = phi_7882_;
param_236 = ((_e1592 * 1.6f) + vec2<f32>(3f, 3f));
let _e1714 = noise_f((&param_236));
param_237 = ((_e1592 * 5f) + vec2<f32>(11f, 11f));
let _e1717 = noise_f((&param_237));
param_238 = ((_e1592 * 2.6f) + vec2<f32>(27f, 27f));
let _e1720 = noise_f((&param_238));
let _e1721 = (_e1057 * _e1021);
param_239 = ((_e1721 * select(140f, 75f, _e894)) + vec2<f32>(9f, 9f));
let _e1725 = noise_f((&param_239));
param_240 = 9f;
param_241 = 4f;
param_242 = _e1591;
let _e1726 = swX_f((&param_240), (&param_241), (&param_242));
let _e1727 = mix(0.5f, _e1717, _e1726);
param_243 = 12f;
param_244 = 6f;
param_245 = _e1591;
let _e1728 = swX_f((&param_243), (&param_244), (&param_245));
phi_7871_ = 0f;
phi_7870_ = 0f;
if (_e946 < 1f) {
phi_7860_ = 0f;
phi_7850_ = 0f;
phi_7831_ = 0i;
loop {
let _e1732 = phi_7860_;
let _e1734 = phi_7850_;
let _e1736 = phi_7831_;
let _e1737 = (_e1736 == 0i);
if _e1737 {
phi_7833_ = 0.2f;
} else {
if (_e1736 == 1i) {
phi_7832_ = 0.56f;
} else {
phi_7832_ = select(0.06f, 0.755f, (_e1736 == 2i));
}
let _e1742 = phi_7832_;
phi_7833_ = _e1742;
}
let _e1744 = phi_7833_;
let _e1745 = (6.2831855f * _e1744);
if _e1737 {
phi_7837_ = 2.6f;
} else {
if (_e1736 == 1i) {
phi_7836_ = 1.75f;
} else {
phi_7836_ = select(0.42f, 3.2f, (_e1736 == 2i));
}
let _e1750 = phi_7836_;
phi_7837_ = _e1750;
}
let _e1752 = phi_7837_;
let _e1760 = given.uPad;
param_246 = _e1744;
let _e1763 = swSeam_f((&param_246));
param_247 = vec2<f32>(_e1744, 0.5f);
let _e1766 = piece_f((&param_247));
param_248 = _e1745;
let _e1771 = rot_f((&param_248));
let _e1781 = min(_e1752, 1f);
let _e1785 = (((length(((_e1771 * (_e1592 - (vec2<f32>(cos(_e1745), sin(_e1745)) * _e1752))) * vec2<f32>(1.25f, 0.8f))) - (max(_e1752, 1.1f) * ((0.17f + (0.07f * _e1760)) + ((0.09f * _e1763) * _e1766.w)))) + (select(0.6f, 0.1f, (_e1752 < 1f)) * (_e1714 - 0.5f))) + ((0.2f * _e1781) * (_e1727 - 0.5f)));
param_249 = 0.02f;
param_250 = -0.02f;
param_251 = _e1785;
let _e1786 = swX_f((&param_249), (&param_250), (&param_251));
let _e1787 = max(_e1734, _e1786);
param_252 = 0.07f;
param_253 = 0f;
param_254 = (_e1785 / _e1781);
let _e1789 = swX_f((&param_252), (&param_253), (&param_254));
let _e1790 = max(_e1732, _e1789);
local_28 = _e1790;
local_29 = _e1787;
continue;
continuing {
let _e1791 = (_e1736 + 1i);
phi_7860_ = _e1790;
phi_7850_ = _e1787;
phi_7831_ = _e1791;
break if !((_e1791 < select(4i, 3i, _e894)));
}
}
let _e3336 = local_28;
phi_7871_ = _e3336;
let _e3339 = local_29;
phi_7870_ = _e3339;
}
let _e1796 = phi_7871_;
let _e1798 = phi_7870_;
let _e1799 = (1f - _e946);
let _e1800 = (_e1798 * _e1799);
let _e1801 = (_e1796 * _e1799);
phi_7912_ = _e1725;
phi_7892_ = _e1800;
phi_7878_ = _e1801;
if (_e952 > 0f) {
phi_7913_ = _e1725;
if _e894 {
param_255 = ((_e1721 * 230f) + vec2<f32>(9f, 9f));
let _e1810 = noise_f((&param_255));
phi_7913_ = mix(_e1725, _e1810, _e952);
}
let _e1813 = phi_7913_;
phi_7912_ = _e1813;
phi_7892_ = (_e1800 * (1f - _e952));
phi_7878_ = (_e1801 * (1f - (0.6f * _e952)));
}
let _e1815 = phi_7912_;
let _e1817 = phi_7892_;
let _e1819 = phi_7878_;
phi_8192_ = _e1817;
phi_8167_ = _e1819;
if _e1656 {
let _e1821 = local_15;
let _e1828 = local_16;
phi_8192_ = max((_e1817 * _e1828), _e1711);
phi_8167_ = max((_e1819 * _e1821), ((4f * _e1711) * (1f - _e1711)));
}
let _e1832 = phi_8192_;
let _e1834 = phi_8167_;
param_256 = vec2<f32>(_e1051, clamp((0.06f - (_e1034 * 0.7f)), 0f, 1f));
let _e1839 = piece_f((&param_256));
param_257 = _e1051;
let _e1840 = swSeam_f((&param_257));
if _e894 {
phi_7904_ = 1f;
} else {
phi_7904_ = smoothstep(0.6f, 1.7f, _e1591);
}
let _e1844 = phi_7904_;
pc = ((_e1839 * _e1840) * _e1844);
phi_8029_ = _e1815;
phi_7914_ = _e1727;
if _e991 {
param_258 = 1.6f;
param_259 = 0.3f;
param_260 = _e1591;
let _e1846 = swX_f((&param_258), (&param_259), (&param_260));
let _e1847 = (0.6f * _e1846);
phi_8029_ = mix(_e1815, 0.5f, _e1847);
phi_7914_ = mix(_e1727, 0.5f, _e1847);
}
let _e1851 = phi_8029_;
let _e1853 = phi_7914_;
let _e1856 = local_17;
param_261 = 0.06f;
param_262 = 0.045f;
param_263 = abs(((((_e1591 - 1.25f) - (0.45f * sin((_e1052 + 1f)))) - (0.3f * sin((_e1051 * 18.849556f)))) + (0.12f * (_e1853 - 0.5f))));
let _e1872 = swX_f((&param_261), (&param_262), (&param_263));
phi_8189_ = _e1832;
phi_8164_ = _e1834;
let _e3356 = local_30;
phi_8094_ = _e3356;
phi_8069_ = ((((1f - _e952) * _e1856) * _e1799) * _e1872);
phi_8031_ = mix(0.45f, _e1720, _e1728);
phi_8028_ = _e1851;
phi_8026_ = _e1853;
phi_8018_ = _e1714;
phi_8013_ = _e1711;
}
let _e1875 = phi_8189_;
let _e1877 = phi_8164_;
let _e1879 = phi_8094_;
let _e1881 = phi_8069_;
let _e1883 = phi_8031_;
let _e1885 = phi_8028_;
let _e1887 = phi_8026_;
let _e1889 = phi_8018_;
let _e1891 = phi_8013_;
let _e1893 = local_18;
phi_8537_ = _e1587;
if (_e1293 <= _e1893) {
phi_8255_ = _e1587;
phi_7989_ = _e1293;
loop {
let _e1896 = phi_8255_;
let _e1898 = phi_7989_;
let _e1899 = f32(_e1898);
let _e1901 = local_19;
phi_8362_ = _e1896;
if (_e1898 <= _e1901) {
let _e1904 = (0.03f + (0.028f * _e1899));
let _e1906 = top[_e1898];
let _e1907 = (_e1906 - _e1034);
let _e1908 = max(_e1907, 0f);
let _e1911 = floor((31.415928f / _e1904));
let _e1913 = given.uTime;
let _e1920 = swWave;
let _e1923 = (_e1034 - _e1906);
let _e1926 = max((_e1923 + (0.4f * _e1904)), 0f);
let _e1931 = (_e1051 - ((((((0.15f + (0.15f * sin(((_e1913 * 0.7f) + (_e1051 * 31.415928f))))) + (1.4f * _e1920)) * _e1926) * _e1926) / _e1904) * 0.15915494f));
let _e1932 = (_e1931 * _e1911);
let _e1934 = floor((_e1911 * 0.4f));
let _e1936 = ((_e1931 * _e1934) + 0.3f);
let _e1942 = floor(_e1932);
param_264 = vec2<f32>((_e1942 - (floor((_e1942 / _e1911)) * _e1911)), _e1899);
let _e1948 = hash21_f((&param_264));
let _e1955 = floor(_e1936);
param_265 = vec2<f32>((_e1955 - (floor((_e1955 / _e1934)) * _e1934)), (_e1899 + 9f));
let _e1962 = hash21_f((&param_265));
param_266 = (_e1051 * 47f);
param_267 = 47f;
param_268 = (_e1899 + 60f);
let _e1967 = swLine_f((&param_266), (&param_267), (&param_268));
let _e1974 = given.uTexture;
let _e1978 = (1f - _e1891);
let _e1993 = smoothstep((-0.9f / _e1053), _e1054, ((_e1906 + (((((((_e1904 * max(((1f - (2f * abs((fract(_e1932) - 0.5f)))) * _e1948), ((1f - (2f * abs((fract(_e1936) - 0.5f)))) * _e1962))) * (0.25f + (1.1f * _e1967))) * (1f + (0.3f * _e1974))) * _e1978) * (1f - ((0.9f + (0.09f * _e952)) * _e952))) * (1f - (0.7f * _e950))) * (1f - (0.8f * _e946)))) - _e1034));
phi_8363_ = _e1896;
if (_e1993 > 0f) {
let _e1995 = swGlow;
swGlow = 0f;
let _e2000 = (_e1885 - 0.5f);
let _e2005 = mix(vec3<f32>(0.56f, 0.64f, 0.42f), vec3<f32>(0.91f, 0.84f, 0.61f), vec3(smoothstep(0.38f, 0.62f, (((_e1889 * 0.55f) + (_e1887 * 0.3f)) + (select(0.3f, 0.14f, _e894) * _e2000)))));
let _e2016 = pc[3u];
let _e2019 = smoothstep(0.5f, 0.56f, ((((((_e1883 * 0.6f) + (0.3f * _e1887)) + 0.05f) + (select(0.16f, 0.12f, _e894) * _e2000)) + (0.08f * _e1974)) + (0.1f * _e2016)));
let _e2022 = given.uKind[2i];
param_269 = _e2022;
param_270 = 1f;
let _e2023 = swInk_f((&param_269), (&param_270));
let _e2030 = pc;
let _e2032 = pc[3u];
param_271 = (_e2030.xyz / vec3(max(_e2032, 0.04f)));
param_272 = 1f;
let _e2036 = swInk_f((&param_271), (&param_272));
let _e2040 = pc[3u];
let _e2045 = mix(mix(vec3<f32>(0.62f, 0.42f, 0.57f), ((_e2023 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.12f + (0.4f * _e1974)))), ((_e2036 * 0.75f) + vec3<f32>(0.28f, 0.28f, 0.28f)), vec3((select(0.55f, 0.75f, _e894) * clamp((_e2040 * 1.5f), 0f, 1f))));
phi_8047_ = _e2019;
phi_8043_ = _e2005;
if (_e952 > 0f) {
param_273 = (_e1051 * 13f);
param_274 = 13f;
param_275 = (40f + _e1899);
let _e2055 = swLine_f((&param_273), (&param_274), (&param_275));
param_276 = vec2<f32>(((_e1056 * 2f) + (_e1899 * 5f)), (_e1034 * 3f));
let _e2064 = noise_f((&param_276));
phi_8047_ = (_e2019 * (1f - (0.85f * _e952)));
phi_8043_ = mix(_e2005, mix(vec3<f32>(0.72f, 0.53f, 0.38f), vec3<f32>(0.96f, 0.83f, 0.62f), vec3(smoothstep(0.2f, 0.8f, ((_e2064 + (select(0.16f, 0.26f, _e894) * sin(((((_e1034 * 60f) / (1f + (0.4f * _e1899))) + (6f * _e1889)) + (3f * _e2055))))) + (0.2f * _e2000))))), vec3(_e952));
}
let _e2079 = phi_8047_;
let _e2081 = phi_8043_;
phi_8054_ = _e2079;
phi_8048_ = _e2081;
if (_e950 > 0f) {
phi_8054_ = (_e2079 * (1f - (0.8f * _e950)));
phi_8048_ = mix(_e2081, mix(vec3<f32>(0.74f, 0.8f, 0.9f), vec3<f32>(0.98f, 0.98f, 1f), vec3(smoothstep(0.3f, 0.7f, (((_e1889 * 0.7f) + (0.2f * _e1883)) + (0.1f * _e1885))))), vec3((0.94f * _e950)));
}
let _e2098 = phi_8054_;
let _e2100 = phi_8048_;
let _e2103 = given.uOwn[7i];
phi_8052_ = _e2045;
phi_8051_ = _e2100;
if (_e2103 > 0f) {
param_277 = _e2100;
let _e2107 = given.uKind[0i];
param_278 = _e2107;
let _e2108 = swDye_f((&param_277), (&param_278));
param_279 = _e2045;
param_280 = _e2022;
let _e2109 = swDye_f((&param_279), (&param_280));
phi_8052_ = _e2109;
phi_8051_ = _e2108;
}
let _e2111 = phi_8052_;
let _e2113 = phi_8051_;
let _e2119 = (mix(_e2113, _e2111, vec3((_e2098 * 0.8f))) * (0.86f + (0.22f * _e1885)));
phi_8063_ = _e2119;
if (_e946 > 0f) {
let _e2121 = (_e1034 * 9f);
let _e2122 = floor(_e2121);
let _e2130 = vec2<f32>(((_e1051 * 44f) + (0.5f * (_e2122 - (floor((_e2122 / 2f)) * 2f)))), _e2121);
tz = _e2130;
let _e2132 = tz[0u];
let _e2133 = floor(_e2132);
tf = (fract(_e2130) - vec2<f32>(0.5f, 0.5f));
param_281 = (vec2<f32>((_e2133 - (floor((_e2133 / 44f)) * 44f)), _e2122) + vec2<f32>(3f, 3f));
let _e2142 = hash22_f((&param_281));
th = _e2142;
let _e2143 = (8.099999f / _e1053);
let _e2147 = tf[0u];
param_282 = (0.43f + _e2143);
param_283 = (0.43f - _e2143);
param_284 = abs(_e2147);
let _e2149 = swX_f((&param_282), (&param_283), (&param_284));
let _e2153 = tf[1u];
param_285 = (0.36f + _e2143);
param_286 = (0.36f - _e2143);
param_287 = abs(_e2153);
let _e2155 = swX_f((&param_285), (&param_286), (&param_287));
let _e2156 = (_e2149 * _e2155);
let _e2158 = th[0u];
if (_e2158 > 0.5f) {
let _e2160 = tf[0u];
phi_8060_ = _e2160;
} else {
let _e2161 = tf[1u];
phi_8060_ = _e2161;
}
let _e2163 = phi_8060_;
let _e2165 = th[1u];
let _e2168 = th[1u];
let _e2174 = given.uKind[3i];
let _e2177 = given.uKind[0i];
let _e2178 = th[0u];
param_288 = mix(mix(vec3<f32>(0.66f, 0.38f, 0.28f), vec3<f32>(0.8f, 0.55f, 0.38f), vec3(_e2165)), vec3<f32>(0.5f, 0.52f, 0.58f), vec3(step(0.8f, _e2168)));
param_289 = mix(_e2174, _e2177, vec3(_e2178));
let _e2181 = swDye_f((&param_288), (&param_289));
let _e2190 = th[1u];
param_290 = vec3<f32>(0.86f, 0.8f, 0.7f);
param_291 = mix(_e2177, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
let _e2196 = swDye_f((&param_290), (&param_291));
param_292 = 0.45f;
param_293 = 0.25f;
param_294 = _e2143;
let _e2197 = swX_f((&param_292), (&param_293), (&param_294));
param_295 = -0.02f;
param_296 = -0.12f;
param_297 = _e1923;
let _e2201 = swX_f((&param_295), (&param_296), (&param_297));
let _e2204 = mix(_e2119, mix(_e2196, mix((mix(_e2181, vec3<f32>(0.93f, 0.95f, 1f), vec3((0.9f * _e950))) * (0.82f + (0.3f * smoothstep((-8.099999f / _e1053), _e2143, _e2163)))), (_e2119 * 0.9f), vec3(step(_e2190, 0.14f))), vec3((_e2156 * _e2197))), vec3((_e946 * _e2201)));
let _e2206 = pc;
let _e2210 = pc[3u];
let _e2221 = th[0u];
swGlow = (((((1f - _e2156) * _e1067) * _e946) * 0.2f) * step(_e2221, 0.5f));
phi_8063_ = mix(_e2204, ((_e2204 * 0.5f) + (_e2206.xyz * 0.6f)), vec3((((_e946 * clamp(_e2210, 0f, 1f)) * _e2156) * 0.8f)));
}
let _e2225 = phi_8063_;
phi_8074_ = mix(_e2225, vec3<f32>(0.93f, 0.86f, 0.74f), vec3((_e1881 * 0.9f)));
phi_8073_ = 0i;
loop {
let _e2230 = phi_8074_;
let _e2232 = phi_8073_;
let _e2235 = floor((5.7119865f / _e1904));
let _e2237 = f32(_e2232);
let _e2239 = ((_e1907 / _e1904) + (_e2237 * 0.5f));
let _e2240 = floor(_e2239);
let _e2245 = (((_e1931 * _e2235) + (0.37f * _e2240)) + (0.5f * _e2237));
let _e2246 = floor(_e2245);
param_298 = vec2<f32>((_e2246 - (floor((_e2246 / _e2235)) * _e2235)), ((_e2240 + (50f * _e1899)) + (25f * _e2237)));
let _e2256 = hash22_f((&param_298));
hh = _e2256;
let _e2260 = hh[0u];
let _e2266 = vec2<f32>(((fract(_e2245) - 0.5f) - (0.3f * (_e2260 - 0.5f))), (1f - (_e2239 - _e2240)));
z_5 = _e2266;
let _e2267 = (_e1054 / _e1904);
let _e2268 = step(0f, _e2240);
param_299 = 0.24f;
param_300 = 0.1f;
param_301 = _e2267;
let _e2269 = swX_f((&param_299), (&param_300), (&param_301));
let _e2274 = hh[1u];
let _e2285 = z_5[0u];
let _e2287 = z_5[1u];
let _e2290 = (_e2285 / (0.2f + (0.36f * _e2287)));
let _e2294 = hh[0u];
let _e2297 = ((1f - ((1.5f * _e2290) * _e2290)) * (0.5f + (0.5f * _e2294)));
let _e2299 = hh[0u];
let _e2304 = z_5[1u];
let _e2309 = -(_e2267);
let _e2310 = z_5[1u];
param_302 = _e2267;
param_303 = _e2309;
param_304 = (_e2310 - _e2297);
let _e2312 = swX_f((&param_302), (&param_303), (&param_304));
param_305 = 0.5f;
param_306 = 0.4f;
param_307 = abs(_e2290);
let _e2315 = swX_f((&param_305), (&param_306), (&param_307));
let _e2323 = z_5[1u];
let _e2329 = (1f - _e1881);
let _e2336 = given.uKeys;
let _e2343 = hh[1u];
param_308 = 0.6f;
param_309 = 0.2f;
param_310 = _e2267;
let _e2350 = swX_f((&param_308), (&param_309), (&param_310));
param_311 = _e2267;
param_312 = _e2309;
param_313 = (length((_e2266 - vec2<f32>(0.12f, 0.45f))) - (0.05f + (0.15f * _e2336)));
let _e2352 = swX_f((&param_311), (&param_312), (&param_313));
let _e2355 = mix(mix(_e2230, mix((_e2230 * vec3<f32>(0.74f, 0.76f, 0.78f)), mix(vec3<f32>(0.98f, 0.9f, 0.62f), ((_e2111 * 1.25f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3(_e2098)), vec3(smoothstep(0.1f, 0.8f, _e2323))), vec3((((((((((step((0.45f - (0.25f * _e1967)), _e2274) * (_e2268 * _e2269)) * (1f - _e952)) * (1f - (0.8f * _e950))) * (1f - _e946)) * _e2312) * _e2315) * smoothstep(-0.3f, 0.3f, ((sin(((_e2290 * 30f) + (_e2299 * 9f))) + 0.9f) - (_e2304 / max(_e2297, 0.1f))))) * select(0.85f, 0.6f, _e894)) * _e2329))), select(vec3<f32>(0.98f, 0.84f, 0.35f), vec3<f32>(0.99f, 0.97f, 0.92f), vec3((_e2232 == 0i))), vec3(((((step(_e2343, 0.2f) * _e2268) * (1f - max(max(_e952, _e950), _e946))) * _e2350) * _e2352)));
local_20 = _e2336;
local_21 = _e2336;
local_22 = _e2336;
local_23 = _e2329;
local_24 = _e2355;
local_31 = _e2355;
continue;
continuing {
let _e2356 = (_e2232 + 1i);
phi_8074_ = _e2355;
phi_8073_ = _e2356;
break if !((_e2356 < 2i));
}
}
phi_5266_ = _e991;
if _e991 {
let _e2360 = local_20;
phi_5266_ = (_e2360 > 0.01f);
}
let _e2363 = phi_5266_;
let _e3385 = local_31;
phi_8085_ = _e3385;
if (_e2363 && (_e1591 < 4f)) {
let _e2366 = (_e1592 * 3.4f);
param_314 = (floor(_e2366) + vec2<f32>(70f, 70f));
let _e2369 = hash22_f((&param_314));
hh_1 = _e2369;
let _e2373 = ((fract(_e2366) - vec2<f32>(0.3f, 0.3f)) - (_e2369 * 0.4f));
z_6 = _e2373;
let _e2376 = ((5.3999996f / _e1053) / max(_e1588, 0.3f));
let _e2377 = length(_e2373);
let _e2379 = local_21;
let _e2382 = z_6[1u];
let _e2384 = z_6[0u];
let _e2394 = hh_1[1u];
param_315 = _e2376;
param_316 = -(_e2376);
param_317 = (_e2377 - ((0.2f * _e2379) * (1f + (0.13f * cos((5f * atan2(_e2382, (_e2384 + 0.00001f))))))));
let _e2397 = swX_f((&param_315), (&param_316), (&param_317));
param_318 = 4f;
param_319 = 2f;
param_320 = _e1591;
let _e2399 = swX_f((&param_318), (&param_319), (&param_320));
let _e2402 = local_22;
let _e2410 = local_23;
let _e2414 = local_24;
phi_8085_ = mix(_e2414, mix(vec3<f32>(1f, 0.8f, 0.3f), vec3<f32>(1f, 0.98f, 0.94f), vec3(smoothstep(0.03f, 0.06f, _e2377))), vec3(((((step(_e2394, 0.55f) * _e2397) * _e2399) * clamp((_e2402 * 6f), 0f, 1f)) * _e2410)));
}
let _e2417 = phi_8085_;
let _e2425 = mix(select(0.68f, 0.82f, _e894), 1.16f, smoothstep(0.15f, 0.75f, _e1123));
let _e2432 = swSun;
if _e894 {
phi_8109_ = 1f;
} else {
phi_8109_ = smoothstep(0.1f, 1.3f, _e1591);
}
let _e2441 = phi_8109_;
let _e2444 = given.uEnergy;
let _e2457 = swDim;
let _e2459 = ((_e2417 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.74f, 0.74f, 0.82f), vec3((smoothstep(0.02f, 0.45f, _e1908) * 0.8f)))) * ((((((mix(select(vec3<f32>(0.86f, 0.95f, 1.22f), vec3<f32>(0.82f, 0.84f, 0.97f), vec3(_e894)), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.78f, 1f, _e2425))) * _e2425) * _e2432) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.52f, 0.55f, 0.74f), vec3((_e1879 * 0.8f)))) * (vec3<f32>(1f, 1f, 1f) + (((vec3<f32>(0.3f, 0.25f, 0.14f) * _e1081) * _e2441) * ((0.4f + (0.6f * _e2444)) + (0.5f * _e1062))))) + ((vec3<f32>(0.4f, 0.37f, 0.3f) * _e1091) * (0.4f + (0.8f * _e1885)))) * _e2457));
param_321 = _e1051;
param_322 = 0.4f;
let _e2463 = swGap_f((&param_321), (&param_322));
if _e894 {
phi_8129_ = ((_e1034 * 42f) + (3f * sin((_e1913 * 0.04f))));
} else {
phi_8129_ = ((6f / _e1590) + sin((_e1913 * 0.06f)));
}
let _e2476 = phi_8129_;
param_323 = vec2<f32>((abs(_e2463) * 31f), _e2476);
let _e2478 = noise_f((&param_323));
param_324 = _e1114;
param_325 = 0.9f;
let _e2485 = swInk_f((&param_324), (&param_325));
let _e2489 = given.uPad;
let _e2493 = mix(mix(vec3<f32>(0.56f, 0.7f, 0.81f), vec3<f32>(0.96f, 0.94f, 0.89f), vec3(smoothstep(0.25f, 0.75f, (_e2478 + (0.5f * (_e1889 - 0.5f)))))), ((_e2485 * 0.5f) + vec3<f32>(0.45f, 0.45f, 0.45f)), vec3((0.12f + (0.45f * _e2489))));
let _e2494 = (_e944 > 0f);
phi_8172_ = select(0f, 1f, ((_e1898 < 3i) || _e991));
if _e2494 {
phi_8172_ = 1f;
}
let _e2496 = phi_8172_;
phi_8143_ = _e2493;
if (((abs(_e1004) + _e950) + (_e2103 * step(0f, _e2103))) > 0f) {
param_326 = _e2493;
param_327 = _e1114;
let _e2503 = swDye_f((&param_326), (&param_327));
phi_8143_ = ((mix(_e2503, vec3<f32>(0.88f, 0.92f, 0.96f), vec3((0.6f * _e950))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.28f, 0.36f, 0.54f), _e1068)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.05f, 0.68f, 0.5f), _e1072));
}
let _e2512 = phi_8143_;
phi_8148_ = _e2512;
if _e2494 {
param_328 = _e1051;
param_329 = 0.4f;
let _e2513 = swGap_f((&param_328), (&param_329));
let _e2514 = abs(_e2513);
param_330 = vec2<f32>((_e2514 * 42f), ((_e1034 * 22f) - (_e1913 * 0.09f)));
let _e2520 = noise_f((&param_330));
param_331 = vec2<f32>(((_e2514 * 110f) + 3f), ((_e1034 * 64f) + (_e1913 * 0.12f)));
let _e2528 = noise_f((&param_331));
let _e2530 = ((0.65f * _e2520) + (0.35f * _e2528));
let _e2541 = pc;
phi_8148_ = mix(_e2512, ((((_e2512 * mix(vec3<f32>(0.58f, 0.72f, 0.78f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.34f, 0.66f, _e2530)))) * (0.75f + (0.4f * _e1123))) * (1f + (0.4f * _e1081))) + ((_e2541.xyz * 0.45f) * smoothstep(0.35f, 0.65f, _e2530))), vec3(_e944));
}
let _e2550 = phi_8148_;
if _e2494 {
phi_8149_ = mix((_e2459 * vec3<f32>(0.45f, 0.42f, 0.42f)), (((_e2459 * 0.5f) + (_e2550 * 0.6f)) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(_e944));
} else {
phi_8149_ = (_e2459 * vec3<f32>(0.45f, 0.42f, 0.42f));
}
let _e2560 = phi_8149_;
let _e2581 = swGlow;
swGlow = mix(_e1995, _e2581, _e1993);
phi_8363_ = mix(_e1896, mix(mix(mix(_e2459, _e2560, vec3(((0.8f * _e1877) * _e2496))), _e2550, vec3((_e1875 * _e2496))), _e1116, vec3(((((_e1978 * 0.4f) * exp((_e1899 * -1.3f))) * smoothstep(0.02f, 0.16f, _e1908)) * (0.5f + _e924)))), vec3(_e1993));
}
let _e2584 = phi_8363_;
phi_8362_ = _e2584;
}
let _e2586 = phi_8362_;
let _e2587 = (_e932 > 0f);
let _e2588 = (_e946 > 0f);
let _e2590 = (_e1898 < 3i);
phi_8470_ = _e2586;
if ((_e2587 || _e2588) && _e2590) {
phi_8361_ = _e2586;
phi_8308_ = 0i;
loop {
let _e2593 = phi_8361_;
let _e2595 = phi_8308_;
let _e2596 = (_e1898 == 0i);
if _e2596 {
phi_8306_ = 31f;
} else {
phi_8306_ = select(14f, 21f, (_e1898 == 1i));
}
let _e2600 = phi_8306_;
let _e2601 = f32(_e2595);
let _e2603 = (0.5f * _e2601);
let _e2605 = floor(((_e1051 * _e2600) + _e2603));
let _e2609 = (_e2605 - (floor((_e2605 / _e2600)) * _e2600));
param_332 = vec2<f32>(_e2609, (((_e1899 * 7f) + (_e2601 * 31f)) + 4f));
let _e2615 = hash21_f((&param_332));
param_333 = vec2<f32>((_e2609 + 3f), ((_e1899 * 5f) + (_e2601 * 17f)));
let _e2621 = hash21_f((&param_333));
let _e2627 = ((((_e2605 + 0.5f) - _e2603) + (0.3f * (_e2615 - 0.5f))) / _e2600);
if _e2587 {
let _e2628 = (_e2621 * 0.8f);
phi_8309_ = smoothstep(_e2628, (_e2628 + 0.3f), (_e932 * 1.15f));
} else {
phi_8309_ = 0f;
}
let _e2633 = phi_8309_;
if _e2588 {
let _e2634 = (_e2615 * 0.7f);
phi_8310_ = smoothstep(_e2634, (_e2634 + 0.3f), (_e946 * 1.05f));
} else {
phi_8310_ = 0f;
}
let _e2639 = phi_8310_;
let _e2640 = (_e2639 > 0f);
phi_5788_ = _e2640;
if _e2640 {
phi_5788_ = ((_e2621 < 0.82f) || (_e932 == 0f));
}
let _e2645 = phi_5788_;
param_334 = _e1898;
param_335 = (_e2627 * 6.2831855f);
let _e2647 = swFold_f((&param_334), (&param_335));
if _e2645 {
phi_8315_ = 1.5f;
} else {
let _e2654 = given.uOwn[1i];
phi_8315_ = mix(1.15f, 1.6f, max(_e2654, 0f));
}
let _e2658 = phi_8315_;
let _e2664 = ((((6.2831855f / _e2600) * _e2658) * (0.65f + (0.6f * _e2621))) * select(_e2633, _e2639, _e2645));
phi_8329_ = _e2664;
if !(_e2645) {
param_336 = fract(_e2627);
let _e2667 = swLoud_f((&param_336));
phi_8329_ = (_e2664 * (1f + (0.3f * _e2667)));
}
let _e2672 = phi_8329_;
phi_8330_ = _e2672;
if (_e944 > 0f) {
if _e2596 {
phi_8318_ = 0i;
} else {
phi_8318_ = select(14i, 9i, (_e1898 == 1i));
}
let _e2677 = phi_8318_;
phi_8321_ = _e2677;
phi_8319_ = 1f;
loop {
let _e2679 = phi_8321_;
let _e2681 = phi_8319_;
param_337 = _e2627;
let _e2684 = table_0[_e2679][0u];
param_338 = _e2684;
let _e2685 = swGap_f((&param_337), (&param_338));
let _e2690 = table_0[_e2679][2u];
let _e2694 = min(_e2681, ((abs(_e2685) * 6.2831855f) / (0.36f + (0.3f * _e2690))));
local_25 = _e2694;
continue;
continuing {
let _e2695 = (_e2679 + 1i);
if _e2596 {
phi_8324_ = 9i;
} else {
phi_8324_ = select(17i, 14i, (_e1898 == 1i));
}
let _e2699 = phi_8324_;
phi_8321_ = _e2695;
phi_8319_ = _e2694;
break if !((_e2695 < _e2699));
}
}
let _e2703 = local_25;
phi_8330_ = (_e2672 * mix(1f, step(_e2703, 0.55f), _e944));
}
let _e2708 = phi_8330_;
if (_e2708 < 0.02f) {
phi_8471_ = _e2593;
continue;
}
let _e2718 = (vec2<f32>(((fract(((_e1051 - _e2627) + 0.5f)) - 0.5f) * 6.2831855f), (_e1034 - ((_e2647 - 0.04f) - (0.06f * _e2601)))) / vec2(_e2708));
z_7 = _e2718;
let _e2720 = z_7[0u];
let _e2722 = (abs(_e2720) > 0.6f);
phi_5923_ = _e2722;
if !(_e2722) {
let _e2725 = z_7[1u];
phi_5923_ = (_e2725 < -0.1f);
}
let _e2728 = phi_5923_;
phi_5930_ = _e2728;
if !(_e2728) {
let _e2731 = z_7[1u];
phi_5930_ = (_e2731 > 1.5f);
}
let _e2734 = phi_5930_;
if _e2734 {
phi_8471_ = _e2593;
continue;
}
let _e2735 = swGlow;
swGlow = 0f;
phi_5945_ = _e2588;
if _e2588 {
phi_5945_ = (_e2645 || (_e932 == 0f));
}
let _e2739 = phi_5945_;
if _e2739 {
param_339 = _e2718;
param_340 = (((_e2609 * 0.31f) + _e1899) + _e2603);
param_341 = (_e1054 / _e2708);
let _e2744 = swTower_f((&param_339), (&param_340), (&param_341));
phi_8349_ = _e2744;
} else {
let _e2751 = given.uTime;
let _e2757 = swWave;
param_342 = _e2718;
param_343 = floor((_e2615 * 2.99f));
param_344 = ((_e2609 * 0.37f) + _e2601);
param_345 = (_e1054 / _e2708);
param_346 = ((0.05f + (0.02f * sin(((_e2751 * 0.8f) + _e2609)))) + (0.3f * _e2757));
let _e2760 = swTree_f((&param_342), (&param_343), (&param_344), (&param_345), (&param_346));
phi_8349_ = _e2760;
}
let _e2762 = phi_8349_;
c_9 = _e2762;
let _e2764 = swDim;
let _e2770 = c_9[3u];
let _e2773 = swGlow;
let _e2774 = c_9[3u];
swGlow = mix(_e2735, _e2773, _e2774);
phi_8471_ = mix(_e2593, mix((_e2762.xyz * _e2764), _e1116, vec3(select(0f, 0.12f, _e2596))), vec3(_e2770));
continue;
continuing {
let _e2777 = phi_8471_;
let _e2778 = (_e2595 + 1i);
phi_8361_ = _e2777;
phi_8308_ = _e2778;
local_32 = _e2777;
break if !((_e2778 < 2i));
}
}
let _e3415 = local_32;
phi_8470_ = _e3415;
}
let _e2782 = phi_8470_;
if _e2590 {
let _e2785 = own[min(_e1898, 2i)];
phi_8406_ = _e2785;
} else {
phi_8406_ = -1i;
}
let _e2787 = phi_8406_;
phi_8538_ = _e2782;
if (_e2787 >= 0i) {
let _e2791 = table_0[max(_e2787, 0i)];
o_3 = _e2791;
let _e2793 = o_3[2u];
let _e2794 = (_e2793 * _e1102);
phi_8418_ = _e2794;
if (_e940 > 0f) {
if (_e2787 == 2i) {
phi_8408_ = 1.2f;
} else {
if (_e2787 == 4i) {
phi_8407_ = 1.1f;
} else {
phi_8407_ = select(0f, 1.2f, (_e2787 == 15i));
}
let _e2801 = phi_8407_;
phi_8408_ = _e2801;
}
let _e2803 = phi_8408_;
phi_8418_ = (_e2794 * mix(1f, _e2803, _e940));
}
let _e2807 = phi_8418_;
let _e2808 = (_e943 != 0f);
phi_6079_ = _e2808;
if !(_e2808) {
let _e2811 = local_26;
phi_6079_ = (_e2811 != 0f);
}
let _e2814 = phi_6079_;
if _e2814 {
let _e2816 = o_3[0u];
param_347 = _e1898;
param_348 = (_e2816 * 6.2831855f);
let _e2818 = swFold_f((&param_347), (&param_348));
let _e2819 = o_3[0u];
param_349 = _e1898;
param_350 = (_e2819 * 6.2831855f);
let _e2821 = swFold0_f((&param_349), (&param_350));
let _e2824 = o_3[1u];
o_3[1u] = (_e2824 + (_e2818 - _e2821));
}
let _e2826 = max(_e2807, 0.02f);
let _e2828 = o_3[3u];
phi_8432_ = _e2826;
if (_e2828 < 2.5f) {
let _e2831 = o_3[0u];
param_351 = _e2831;
let _e2832 = swLoud_f((&param_351));
let _e2836 = given.uPhrase;
phi_8432_ = (_e2826 * ((1f + (0.35f * _e2832)) + (0.08f * _e2836)));
}
let _e2841 = phi_8432_;
param_352 = _e1051;
let _e2843 = o_3[0u];
param_353 = _e2843;
let _e2844 = swGap_f((&param_352), (&param_353));
let _e2847 = o_3[1u];
let _e2851 = (vec2<f32>((_e2844 * 6.2831855f), (_e1034 - _e2847)) / vec2(_e2841));
c_10 = vec4<f32>(0f, 0f, 0f, 0f);
let _e2852 = swGlow;
swGlow = 0f;
let _e2853 = (_e946 > 0.5f);
phi_6146_ = _e2853;
if _e2853 {
let _e2854 = o_3[3u];
phi_6146_ = (_e2854 != 4f);
}
let _e2857 = phi_6146_;
if _e2857 {
param_354 = _e2851;
param_355 = (f32(_e2787) + 2f);
param_356 = (_e1054 / _e2841);
let _e2861 = swTower_f((&param_354), (&param_355), (&param_356));
c_10 = _e2861;
} else {
let _e2862 = (_e946 <= 0.5f);
phi_6168_ = _e2862;
if _e2862 {
let _e2863 = o_3[3u];
phi_6168_ = (_e2863 < 2.5f);
}
let _e2866 = phi_6168_;
if _e2866 {
let _e2867 = f32(_e2787);
let _e2872 = given.uTime;
let _e2878 = swWave;
param_357 = _e2851;
let _e2881 = o_3[3u];
param_358 = _e2881;
param_359 = ((_e2867 * 0.37f) + 0.2f);
param_360 = (_e1054 / _e2841);
param_361 = ((0.14f + (0.012f * sin(((_e2872 * 0.8f) + _e2867)))) + (0.3f * _e2878));
let _e2882 = swTree_f((&param_357), (&param_358), (&param_359), (&param_360), (&param_361));
c_10 = _e2882;
} else {
let _e2883 = o_3[3u];
if (_e2883 < 3.5f) {
param_362 = _e2851;
param_363 = f32(_e2787);
param_364 = (_e1054 / _e2841);
let _e2887 = swStone_f((&param_362), (&param_363), (&param_364));
phi_8435_ = _e2887;
} else {
param_365 = _e2851;
param_366 = (_e1054 / _e2841);
let _e2889 = swHouse_f((&param_365), (&param_366));
phi_8435_ = _e2889;
}
let _e2891 = phi_8435_;
c_10 = _e2891;
}
}
let _e2892 = o_3[3u];
if (_e2892 > 2.5f) {
let _e2894 = o_3[3u];
if (_e2894 < 3.5f) {
let _e2898 = given.uKind[2i];
phi_8436_ = _e2898;
} else {
let _e2901 = given.uKind[4i];
phi_8436_ = mix(_e2901, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e2904 = phi_8436_;
let _e2905 = c_10;
param_367 = _e2905.xyz;
param_368 = _e2904;
let _e2907 = swDye_f((&param_367), (&param_368));
c_10[0u] = _e2907.x;
c_10[1u] = _e2907.y;
c_10[2u] = _e2907.z;
}
let _e2914 = c_10;
let _e2916 = swDim;
let _e2921 = mix((_e2914.xyz * _e2916), _e1116, vec3(select(0f, 0.1f, (_e1898 == 0i))));
c_10[0u] = _e2921.x;
c_10[1u] = _e2921.y;
c_10[2u] = _e2921.z;
let _e2928 = c_10;
let _e2931 = c_10[3u];
let _e2934 = swGlow;
let _e2935 = c_10[3u];
swGlow = mix(_e2852, _e2934, _e2935);
phi_8538_ = mix(_e2782, _e2928.xyz, vec3(_e2931));
}
let _e2938 = phi_8538_;
local_33 = _e2938;
continue;
continuing {
let _e2939 = (_e1898 + 1i);
let _e2941 = local_27;
phi_8255_ = _e2938;
phi_7989_ = _e2939;
break if !((_e2939 <= _e2941));
}
}
let _e3431 = local_33;
phi_8537_ = _e3431;
}
let _e2945 = phi_8537_;
let _e2947 = given.uHits;
let _e2948 = (_e1077 * _e1077);
let _e2950 = (_e1034 - 0.1f);
let _e2956 = (_e2947 * exp((-9f * ((_e2948 * 12f) + ((_e2950 * _e2950) * 0.5f)))));
let _e2957 = swGlow;
let _e2962 = mix(_e2945, vec3<f32>(1f, 0.8f, 0.42f), vec3((_e2957 * (0.75f + (0.25f * _e1062)))));
phi_8543_ = _e2962;
if (_e1004 > 0f) {
param_369 = _e1051;
param_370 = 0.5f;
let _e2964 = swGap_f((&param_369), (&param_370));
let _e2968 = (vec2<f32>((_e2964 * 6.2831855f), (_e1034 + 0.06f)) * vec2<f32>(3.3333333f, 3.3333333f));
let _e2975 = given.uMic;
phi_8543_ = (_e2962 + (((vec3<f32>(0.5f, 0.33f, 0.12f) * _e1004) * exp((-2f * dot(_e2968, _e2968)))) * (0.5f + _e2975)));
}
let _e2980 = phi_8543_;
let _e2982 = select(5i, 0i, (_e2947 > 0.01f));
phi_8546_ = _e2980;
if (_e2982 < 5i) {
phi_8542_ = _e2980;
phi_8539_ = _e2982;
loop {
let _e2985 = phi_8542_;
let _e2987 = phi_8539_;
let _e2988 = f32(_e2987);
let _e2989 = (1f - _e2947);
param_371 = (_e2988 + 3f);
let _e2998 = hash11_f((&param_371));
z_8 = (vec2<f32>((_e1077 * 6.2831855f), _e1034) - vec2<f32>(((_e2988 - 2f) * (0.13f + (0.07f * _e2989))), ((0.5f * _e2989) + (0.16f * _e2998))));
phi_8544_ = _e2985;
if (_e2987 == 0i) {
let _e3006 = given.uKind[4i];
param_372 = _e3006;
param_373 = 1f;
let _e3007 = swInk_f((&param_372), (&param_373));
let _e3011 = (_e1034 + 0.05f);
phi_8544_ = mix(_e2985, mix(vec3<f32>(1f, 0.93f, 0.76f), _e3007, vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(((0.75f * _e2947) * exp((-9f * ((_e2948 * 30f) + (_e3011 * _e3011)))))));
}
let _e3020 = phi_8544_;
let _e3022 = z_8[0u];
z_8[0u] = abs(_e3022);
let _e3025 = z_8[1u];
let _e3026 = z_8[0u];
let _e3029 = given.uTime;
let _e3036 = z_8[0u];
let _e3037 = z_8[0u];
let _e3044 = z_8[0u];
param_374 = (0.006f + _e1054);
param_375 = (0.006f - _e1054);
param_376 = (abs(((_e3025 - ((_e3026 * 0.7f) * sin(((_e3029 * 8f) + (_e2988 * 2f))))) + ((_e3036 * _e3037) * 6f))) - (0.003f * (1f - (_e3044 * 14f))));
let _e3049 = swX_f((&param_374), (&param_375), (&param_376));
param_377 = 0.05f;
param_378 = 0.042f;
let _e3050 = z_8[0u];
param_379 = _e3050;
let _e3051 = swX_f((&param_377), (&param_378), (&param_379));
let _e3056 = mix(_e3020, vec3<f32>(0.2f, 0.17f, 0.24f), vec3(((_e3049 * _e3051) * smoothstep(0f, 0.2f, _e2947))));
local_34 = _e3056;
continue;
continuing {
let _e3057 = (_e2987 + 1i);
phi_8542_ = _e3056;
phi_8539_ = _e3057;
break if !((_e3057 < 5i));
}
}
let _e3438 = local_34;
phi_8546_ = _e3438;
}
let _e3061 = phi_8546_;
let _e3062 = (_e950 > 0f);
phi_8550_ = _e3061;
if _e3062 {
let _e3065 = given.uKind[4i];
phi_8550_ = mix(_e3061, _e3065, vec3(((0.5f * _e2956) * _e950)));
}
let _e3071 = phi_8550_;
param_380 = _e1051;
param_381 = 0.5f;
let _e3072 = swGap_f((&param_380), (&param_381));
let _e3076 = (vec2<f32>((_e3072 * 6.2831855f), (_e1034 + 0.03f)) * vec2<f32>(4.166667f, 4.166667f));
let _e3078 = given.uMic;
let _e3097 = mix(mix(_e3071, vec3<f32>(1f, 0.76f, 0.38f), vec3((((0.7f * _e3078) * exp(-(dot(_e3076, _e3076)))) * clamp(dot(_e3071, vec3<f32>(0.5f, 0.5f, 0.5f)), 0f, 1f)))), vec3<f32>(1f, 0.96f, 0.88f), vec3((((0.35f * _e1091) * exp(((-6f * _e1034) * _e1034))) * smoothstep(-0.2f, 0.1f, _e1034))));
phi_8556_ = _e3097;
if _e3062 {
phi_8553_ = _e3097;
phi_8551_ = 0i;
loop {
let _e3099 = phi_8553_;
let _e3101 = phi_8551_;
let _e3103 = select(96f, 60f, (_e3101 == 0i));
let _e3105 = select(1f, -1f, _e894);
let _e3110 = given.uTime;
let _e3115 = ((((_e1034 * _e3105) * _e3103) * 0.15915494f) + ((_e3105 * _e3110) * (0.35f + (0.2f * f32(_e3101)))));
let _e3116 = floor(_e3115);
let _e3123 = vec2<f32>(((_e1051 * _e3103) + (0.4f * sin(((_e3110 * 0.3f) + _e3116)))), _e3115);
fz = _e3123;
let _e3125 = fz[0u];
let _e3126 = floor(_e3125);
param_382 = (vec2<f32>((_e3126 - (floor((_e3126 / _e3103)) * _e3103)), (_e3116 - (floor((_e3116 / 512f)) * 512f))) + vec2<f32>(11f, 11f));
let _e3137 = hash22_f((&param_382));
h_2 = _e3137;
let _e3139 = ((_e1054 * _e3103) * 0.15915494f);
let _e3141 = h_2[0u];
let _e3143 = h_2[0u];
let _e3145 = (0.05f + ((0.1f * _e3141) * _e3143));
let _e3147 = h_2[1u];
if _e894 {
phi_8554_ = smoothstep(-0.6f, 0f, _e1034);
} else {
phi_8554_ = smoothstep(-0.25f, 0.15f, _e1034);
}
let _e3154 = phi_8554_;
param_383 = (_e3145 + _e3139);
param_384 = max((_e3145 - _e3139), 0f);
param_385 = length(((fract(_e3123) - vec2<f32>(0.5f, 0.5f)) - ((_e3137 - vec2<f32>(0.5f, 0.5f)) * 0.55f)));
let _e3165 = swX_f((&param_383), (&param_384), (&param_385));
param_386 = 1f;
param_387 = 0.35f;
param_388 = _e3139;
let _e3167 = swX_f((&param_386), (&param_387), (&param_388));
let _e3170 = mix(_e3099, vec3<f32>(0.98f, 0.99f, 1f), vec3((((((_e950 * step(0.76f, _e3147)) * 0.85f) * _e3154) * _e3165) * _e3167)));
local_35 = _e3170;
continue;
continuing {
let _e3171 = (_e3101 + 1i);
phi_8553_ = _e3170;
phi_8551_ = _e3171;
break if !((_e3171 < 2i));
}
}
let _e3445 = local_35;
phi_8556_ = _e3445;
}
let _e3175 = phi_8556_;
let _e3178 = given.uOwn[7i];
phi_8557_ = _e3175;
if (_e3178 < 0f) {
let _e3182 = sqrt(clamp(dot(_e3175, vec3<f32>(0.3f, 0.59f, 0.11f)), 0f, 1f));
let _e3185 = max(0.0062f, (3.2f / _e901));
let _e3187 = ((0.8f / _e901) / _e3185);
let _e3188 = (*p_5);
param_389 = (_e3188 * 9f);
let _e3190 = noise_f((&param_389));
let _e3191 = (0.3f * _e3190);
let _e3198 = (*p_5)[0u];
let _e3201 = (*p_5)[1u];
let _e3212 = (0.44f * clamp(((0.93f - _e3182) * 1.6f), 0f, 1f));
let _e3216 = (0.36f * clamp(((0.52f - _e3182) * 2.2f), 0f, 1f));
param_390 = (_e3212 + _e3187);
param_391 = (_e3212 - _e3187);
param_392 = abs((fract(((_e1021 / _e3185) + _e3191)) - 0.5f));
let _e3219 = swX_f((&param_390), (&param_391), (&param_392));
param_393 = (_e3216 + _e3187);
param_394 = (_e3216 - _e3187);
param_395 = abs((fract(((((_e3198 * 0.8f) + (_e3201 * 0.6f)) / _e3185) + _e3191)) - 0.5f));
let _e3224 = swX_f((&param_393), (&param_394), (&param_395));
let _e3230 = given.uKind[4i];
param_396 = 0.26f;
param_397 = 0.16f;
param_398 = _e3182;
let _e3236 = swX_f((&param_396), (&param_397), (&param_398));
phi_8557_ = mix(_e3175, mix(mix(vec3<f32>(0.96f, 0.93f, 0.86f), _e3230, vec3((0.6f * _e2956))), mix(vec3<f32>(0.13f, 0.12f, 0.14f), (_e3175 * 0.6f), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(max(max((_e3219 * smoothstep(0f, 0.06f, _e3212)), (_e3224 * smoothstep(0f, 0.06f, _e3216))), _e3236))), vec3(-(_e3178)));
}
let _e3244 = phi_8557_;
let _e3247 = given.uTone;
return (mix(_e3244, smoothstep(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), _e3244), vec3((0.5f * (_e3247 - 0.5f)))) * mix(vec3<f32>(0.96f, 0.98f, 1.03f), vec3<f32>(1.02f, 1f, 0.97f), vec3(_e3247)));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_399: f32;
var phi_8964_: f32;
let _e612 = given.uStand[0u];
param_399 = _e612;
let _e613 = rot_f((&param_399));
let _e614 = (*p_6);
(*p_6) = (_e613 * _e614);
let _e618 = given.uBend[0u];
if (_e618 > 1.5f) {
let _e620 = (6.2831855f / _e618);
let _e621 = (*p_6);
let _e622 = length(_e621);
if (_e622 > 0.00001f) {
let _e625 = (*p_6)[1u];
let _e627 = (*p_6)[0u];
phi_8964_ = atan2(_e625, _e627);
} else {
phi_8964_ = 0f;
}
let _e630 = phi_8964_;
let _e637 = abs(((_e630 - (floor((_e630 / _e620)) * _e620)) - (3.1415927f / _e618)));
(*p_6) = (vec2<f32>(cos(_e637), sin(_e637)) * _e622);
}
let _e644 = given.uBend[1u];
let _e646 = (*p_6);
let _e647 = (*p_6);
let _e652 = (*p_6);
(*p_6) = (_e652 * max(0.2f, (1f + ((0.55f * _e644) * dot(_e646, _e647)))));
let _e656 = given.uBend[2u];
let _e659 = (*p_6)[1u];
let _e662 = given.uTime;
let _e666 = (*p_6)[1u];
let _e674 = (*p_6)[0u];
let _e679 = (*p_6)[0u];
let _e688 = (*p_6);
(*p_6) = (_e688 + (vec2<f32>((sin(((_e659 * 9f) + (_e662 * 0.53f))) + (0.6f * sin(((_e666 * 21f) - (_e662 * 0.71f))))), (sin(((_e674 * 8f) - (_e662 * 0.47f))) + (0.6f * sin(((_e679 * 19f) + (_e662 * 0.67f)))))) * (0.02f * _e656)));
let _e690 = (*p_6);
let _e693 = given.uStand[3u];
let _e697 = given.uStand;
return ((_e690 / vec2(_e693)) + _e697.yz);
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
var phi_7401_: vec2<f32>;
var phi_7402_: vec3<f32>;
let _e617 = gl_FragCoord_1[0u];
let _e620 = given.uRes[1u];
let _e622 = gl_FragCoord_1[1u];
let _e624 = gl_FragCoord_1;
let _e629 = vec4<f32>(_e617, (_e620 - _e622), _e624.z, _e624.w).xy;
let _e631 = given.uRes;
let _e635 = ((_e629 - (_e631 * 0.5f)) / vec2(_e620));
let _e637 = given.uSize;
let _e640 = (_e635 / vec2((0.5f + _e637)));
let _e642 = given.uWorld;
let _e643 = (_e642 > 0.5f);
phi_7401_ = _e640;
if _e643 {
param_400 = _e640;
let _e644 = worldStand_f((&param_400));
phi_7401_ = _e644;
}
let _e646 = phi_7401_;
param_401 = _e646;
let _e647 = render_f((&param_401));
let _e648 = max(_e647, vec3<f32>(0f, 0f, 0f));
phi_7402_ = _e648;
if _e643 {
param_402 = _e648;
param_403 = _e635;
let _e649 = worldColour_f((&param_402), (&param_403));
phi_7402_ = _e649;
}
let _e651 = phi_7402_;
param_404 = _e651;
let _e653 = given.uHue;
param_405 = _e653;
let _e654 = hueShift_f((&param_404), (&param_405));
param_406 = _e654;
let _e655 = grade_f((&param_406));
let _e657 = given.uTime;
param_407 = (_e629 + vec2((fract(_e657) * 91.7f)));
let _e662 = hash21_f((&param_407));
let _e667 = clamp((_e655 + vec3(((_e662 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e667.x, _e667.y, _e667.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
