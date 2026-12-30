const table_0: array<vec3<f32>, 13> = array<vec3<f32>, 13>(vec3<f32>(0.1f, 0.25f, 0.66f), vec3<f32>(0.78f, 0.27f, 0.52f), vec3<f32>(0.96f, 0.69f, 0.14f), vec3<f32>(0.13f, 0.5f, 0.3f), vec3<f32>(0.88f, 0.25f, 0.15f), vec3<f32>(0.96f, 0.75f, 0.7f), vec3<f32>(0.09f, 0.11f, 0.17f), vec3<f32>(0.64f, 0.81f, 0.89f), vec3<f32>(0.8f, 0.89f, 0.76f), vec3<f32>(0.97f, 0.84f, 0.42f), vec3<f32>(0.86f, 0.87f, 0.8f), vec3<f32>(0.95f, 0.58f, 0.38f), vec3<f32>(0.36f, 0.28f, 0.52f));
const table_1: array<vec4<f32>, 7> = array<vec4<f32>, 7>(vec4<f32>(0.36f, 0.06f, -0f, 1f), vec4<f32>(0.36f, -0.34f, -0f, 1f), vec4<f32>(0.31f, 0.4f, -1f, -0f), vec4<f32>(0.07f, -0.4f, 1f, 0f), vec4<f32>(0.085f, -0.29f, 0.557f, 0.83f), vec4<f32>(0.085f, -0.06f, 0.557f, 0.83f), vec4<f32>(0.085f, 0.135f, 0.697f, 0.717f));
const table_2: array<vec3<f32>, 7> = array<vec3<f32>, 7>(vec3<f32>(0.27f, 0.1f, 1f), vec3<f32>(0.32f, 0.105f, 0f), vec3<f32>(0.22f, 0.08f, 3f), vec3<f32>(0.23f, 0.075f, 2f), vec3<f32>(0.24f, 0.085f, 1f), vec3<f32>(0.24f, 0.085f, 0f), vec3<f32>(0.215f, 0.075f, 4f));
const table_3: array<vec2<f32>, 3> = array<vec2<f32>, 3>(vec2<f32>(-0.275f, 0.09f), vec2<f32>(-0.035f, 0.12f), vec2<f32>(0.23f, 0.13f));
const table_4: array<i32, 14> = array<i32, 14>(5i, 0i, 6i, 1i, 7i, 2i, 8i, 9i, 3i, 5i, 4i, 10i, 11i, 12i);
const table_5: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.345f, 0.215f, 0.062f, 0.253f), vec4<f32>(0.325f, 0.27f, -0.039f, 0.191f), vec4<f32>(0.595f, -0.315f, 0.012f, 0.119f), vec4<f32>(0.63f, -0.075f, 0.063f, 0.05f), vec4<f32>(-0.795f, -0.3f, 0.069f, 0.188f), vec4<f32>(-0.6f, -0.3f, -0.071f, -0.171f), vec4<f32>(0.06f, -0.25f, 0.072f, 0.203f), vec4<f32>(0.825f, -0.2f, 0.038f, 0.186f));
const table_6: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.7f, 0.17f, -0.041f, 0.257f), vec4<f32>(0f, 0.25f, 0.039f, 0.191f), vec4<f32>(0.595f, 0.345f, -0.058f, 0.105f), vec4<f32>(0.67f, 0.125f, 0.071f, 0.036f), vec4<f32>(-0.385f, -0.25f, -0.02f, 0.199f), vec4<f32>(-0.215f, -0.27f, -0.026f, -0.183f), vec4<f32>(0.365f, -0.23f, -0.021f, 0.214f), vec4<f32>(0.8f, 0.27f, 0.019f, 0.189f));
const table_7: array<i32, 8> = array<i32, 8>(0i, 1i, 3i, 3i, 2i, 5i, 4i, 2i);
const table_8: array<vec4<f32>, 14> = array<vec4<f32>, 14>(vec4<f32>(-0.33f, 0.2f, 0.22f, 0.36f), vec4<f32>(-0.72f, 0.21f, 0.215f, 0.34f), vec4<f32>(0.32f, 0.25f, 0.19f, 0.3f), vec4<f32>(-0.015f, 0.26f, 0.19f, 0.265f), vec4<f32>(0.71f, -0.15f, 0.215f, 0.3f), vec4<f32>(0.71f, 0.3f, 0.225f, 0.275f), vec4<f32>(0.06f, -0.27f, 0.22f, 0.268f), vec4<f32>(-0.7f, -0.335f, 0.225f, 0.2f), vec4<f32>(-0.295f, -0.295f, 0.19f, 0.25f), vec4<f32>(0.72f, -0.52f, 0.225f, 0.075f), vec4<f32>(0.36f, -0.275f, 0.152f, 0.285f), vec4<f32>(-1.23f, -0.15f, 0.32f, 0.5f), vec4<f32>(1.23f, 0.3f, 0.31f, 0.34f), vec4<f32>(1.23f, -0.35f, 0.31f, 0.31f));
const table_9: array<i32, 8> = array<i32, 8>(0i, 1i, 2i, 2i, 3i, 3i, 4i, 2i);
struct ClForm {
a: vec4<f32>,
b: vec4<f32>,
c: vec4<f32>,
d: vec4<f32>,
dx: vec4<f32>,
dy: vec4<f32>,
dc: vec4<f32>,
ex: vec4<f32>,
ey: vec4<f32>,
ec: vec4<f32>,
one: f32,
two: f32,
}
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
var<private> clL: vec2<f32>;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> clPx: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> clTurn: i32;
var<private> clLong: f32;
var<private> clAt: vec2<f32>;
var<private> clCell: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e612 = (*p);
(*p) = fract((_e612 * vec2<f32>(105.354f, 406.228f)));
let _e615 = (*p);
let _e616 = (*p);
let _e619 = (*p);
(*p) = (_e619 + vec2(dot(_e615, (_e616 + vec2<f32>(47.04f, 47.04f)))));
let _e623 = (*p)[0u];
let _e625 = (*p)[1u];
return fract((_e623 * _e625));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e612 = (*c);
let _e620 = (*c)[2u];
let _e624 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e612.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e624)) * _e620);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e614 = (*c_1);
let _e619 = (*c_1);
let _e625 = (*c_1)[2u];
let _e627 = (*c_1)[1u];
let _e630 = mix(vec4<f32>(_e614.z, _e614.y, -1f, 0.6666667f), vec4<f32>(_e619.y, _e619.z, 0f, -0.33333334f), vec4(step(_e625, _e627)));
q = _e630;
let _e633 = (*c_1)[0u];
let _e638 = (*c_1)[0u];
let _e643 = q[0u];
let _e644 = (*c_1)[0u];
r = mix(vec4<f32>(_e630.x, _e630.y, _e630.w, _e633), vec4<f32>(_e638, _e630.y, _e630.z, _e630.x), vec4(step(_e643, _e644)));
let _e649 = r[0u];
let _e651 = r[3u];
let _e653 = r[1u];
let _e655 = (_e649 - min(_e651, _e653));
let _e657 = r[2u];
let _e658 = r[3u];
let _e659 = r[1u];
let _e666 = r[0u];
let _e669 = r[0u];
return vec3<f32>(abs((_e657 + ((_e658 - _e659) / ((6f * _e655) + 0.000001f)))), (_e655 / (_e666 + 0.000001f)), _e669);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5401_: bool;
let _e616 = given.uCalm;
let _e617 = (_e616 <= 0f);
phi_5401_ = _e617;
if _e617 {
let _e619 = given.uPull;
phi_5401_ = (_e619 <= 0f);
}
let _e622 = phi_5401_;
if _e622 {
let _e623 = (*c_2);
return _e623;
}
let _e624 = (*c_2);
param = _e624;
let _e625 = gradeToHsv_f((&param));
h = _e625;
let _e627 = given.uArcMid;
let _e629 = given.uArcWide;
let _e631 = h[0u];
let _e639 = h[1u];
let _e642 = h[2u];
param_1 = vec3<f32>(fract((_e627 + (_e629 * sin((6.2831855f * (_e631 - 0.32f)))))), (_e639 * 0.9f), _e642);
let _e644 = gradeToRgb_f((&param_1));
let _e645 = (*c_2);
let _e647 = given.uPull;
(*c_2) = mix(_e645, _e644, vec3(_e647));
let _e650 = (*c_2);
let _e652 = (*c_2);
(*c_2) = mix(_e652, vec3(dot(_e650, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e616));
let _e656 = min(_e616, 0.5f);
let _e657 = (*c_2);
return ((_e657 * (1f - (0.2f * _e656))) + vec3((0.024f * _e656)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e613 = (*turn);
let _e614 = (_e613 * 6.2831855f);
let _e615 = cos(_e614);
let _e616 = (*c_3);
let _e618 = (*c_3);
let _e623 = (*c_3);
return (((_e616 * _e615) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e618) * sin(_e614))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e623)) * (1f - _e615)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e612 = (*c_4);
return dot(_e612, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5990_: f32;
var phi_5991_: vec3<f32>;
var phi_5992_: f32;
let _e616 = (*c_5);
let _e620 = given.uTouch[0u];
(*c_5) = (min(_e616, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e620)));
let _e624 = (*c_5);
let _e627 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e624, vec3((1f + (select(1.1f, 0.7f, (_e627 < 0f)) * _e627)))), vec3<f32>(0f, 0f, 0f));
let _e635 = (*c_5);
param_2 = _e635;
let _e636 = worldLight_f((&param_2));
let _e639 = given.uTouch[3u];
phi_5990_ = _e636;
if (_e639 > 0f) {
let _e641 = (*c_5);
(*c_5) = max((_e641 + vec3((_e639 * (1f - (2f * min(_e636, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e649 = (*c_5);
param_3 = _e649;
let _e650 = worldLight_f((&param_3));
phi_5990_ = _e650;
}
let _e652 = phi_5990_;
let _e654 = given.uToned;
if (_e654 > 0f) {
let _e656 = clamp(_e652, 0f, 1f);
if (_e656 < 0.5f) {
let _e660 = given.uTones[0i];
let _e663 = given.uTones[1i];
phi_5991_ = mix(_e660, _e663, vec3(smoothstep(0f, 0.5f, _e656)));
} else {
let _e669 = given.uTones[1i];
let _e672 = given.uTones[2i];
phi_5991_ = mix(_e669, _e672, vec3(smoothstep(0.5f, 1f, _e656)));
}
let _e677 = phi_5991_;
let _e678 = (*c_5);
(*c_5) = mix(_e678, _e677, vec3(_e654));
}
let _e681 = (*c_5);
param_4 = _e681;
let _e682 = worldLight_f((&param_4));
let _e684 = (*c_5);
let _e687 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e682), _e684, vec3((1f + (select(1.2f, 1f, (_e687 < 0f)) * _e687)))), vec3<f32>(0f, 0f, 0f));
let _e697 = given.uMist[3u];
if (_e697 > 0f) {
let _e700 = (*p_1)[1u];
let _e702 = clamp((0.5f + _e700), 0f, 1f);
let _e704 = given.uMistFrom;
if (_e704 < 0f) {
phi_5992_ = mix(1f, (1f - _e702), -(_e704));
} else {
phi_5992_ = mix(1f, _e702, _e704);
}
let _e711 = phi_5992_;
let _e712 = (*c_5);
let _e714 = given.uMist;
(*c_5) = mix(_e712, _e714.xyz, vec3(clamp((_e697 * mix(1f, (1.4f * _e711), abs(_e704))), 0f, 1f)));
}
let _e723 = (*c_5);
let _e725 = given.uEdge;
let _e726 = (*p_1);
return (_e723 * (1f - (_e725 * smoothstep(0.3f, 1.05f, length((_e726 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e612 = (*a);
let _e613 = cos(_e612);
let _e614 = (*a);
let _e615 = sin(_e614);
return mat2x2<f32>(vec2<f32>(_e613, -(_e615)), vec2<f32>(_e615, _e613));
}
fn clIn_f(d: ptr<function, f32>) -> f32 {
let _e612 = clPx;
let _e614 = clPx;
let _e615 = (*d);
return (1f - smoothstep(-(_e612), _e614, _e615));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e617 = (*p_2);
let _e618 = floor(_e617);
let _e619 = (*p_2);
let _e620 = fract(_e619);
f = ((_e620 * _e620) * (vec2<f32>(3f, 3f) - (_e620 * 2f)));
param_5 = _e618;
let _e625 = hash21_f((&param_5));
param_6 = (_e618 + vec2<f32>(1f, 0f));
let _e627 = hash21_f((&param_6));
let _e629 = f[0u];
param_7 = (_e618 + vec2<f32>(0f, 1f));
let _e632 = hash21_f((&param_7));
param_8 = (_e618 + vec2<f32>(1f, 1f));
let _e634 = hash21_f((&param_8));
let _e635 = f[0u];
let _e638 = f[1u];
return mix(mix(_e625, _e627, _e629), mix(_e632, _e634, _e635), _e638);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e612 = (*n);
return fract((sin((_e612 * 127.1f)) * 43758.547f));
}
fn clBrush_f(q_1: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> vec2<f32> {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e618 = (*seed);
(*seed) = (fract((_e618 * 0.618f)) * 8f);
let _e622 = (*seed);
let _e625 = (*seed);
param_9 = ((floor(_e622) * 0.78f) + (0.2f * fract((_e625 * 5f))));
let _e630 = rot_f((&param_9));
let _e631 = (*q_1);
let _e633 = (*seed);
(*q_1) = ((_e630 * _e631) + vec2(_e633));
let _e637 = (*q_1)[0u];
let _e639 = (*q_1)[1u];
let _e641 = (*seed);
let _e646 = (_e637 + (0.007f * sin(((_e639 * 6f) + (_e641 * 5f)))));
let _e647 = (_e646 * 15.151515f);
let _e648 = floor(_e647);
let _e650 = (*seed);
param_10 = (_e648 + _e650);
let _e652 = hash11_f((&param_10));
let _e654 = (*seed);
param_11 = ((_e648 - 1f) + _e654);
let _e656 = hash11_f((&param_11));
let _e660 = (*q_1)[1u];
let _e662 = (_e660 + (9f * _e652));
param_12 = vec2<f32>((_e646 * 380f), (_e662 * 10f));
let _e666 = noise_f((&param_12));
param_13 = vec2<f32>((_e646 * 120f), (_e662 * 2.6f));
let _e670 = noise_f((&param_13));
return vec2<f32>(((mix(_e656, _e652, smoothstep(0f, 0.22f, (_e647 - _e648))) - 0.5f) + (0.7f * (_e670 - 0.5f))), ((_e666 * 0.6f) + (_e670 * 0.4f)));
}
fn clKind_f(k: ptr<function, i32>) -> f32 {
var phi_5597_: f32;
var phi_5598_: f32;
var phi_5599_: f32;
var phi_5600_: f32;
let _e612 = (*k);
if (_e612 == 0i) {
let _e615 = given.uDrone;
phi_5600_ = _e615;
} else {
let _e616 = (*k);
if (_e616 == 1i) {
let _e619 = given.uPad;
phi_5599_ = _e619;
} else {
let _e620 = (*k);
if (_e620 == 2i) {
let _e623 = given.uTexture;
phi_5598_ = _e623;
} else {
let _e624 = (*k);
if (_e624 == 3i) {
let _e627 = given.uPhrase;
phi_5597_ = _e627;
} else {
let _e629 = given.uHits;
phi_5597_ = _e629;
}
let _e631 = phi_5597_;
phi_5598_ = _e631;
}
let _e633 = phi_5598_;
phi_5599_ = _e633;
}
let _e635 = phi_5599_;
phi_5600_ = _e635;
}
let _e637 = phi_5600_;
return _e637;
}
fn clPaint_f(k_1: ptr<function, i32>) -> vec3<f32> {
var param_14: i32;
var phi_5601_: vec3<f32>;
let _e614 = (*k_1);
let _e615 = clTurn;
let _e616 = (_e614 + _e615);
(*k_1) = (_e616 - (i32(floor((f32(_e616) / f32(5i)))) * 5i));
let _e624 = (*k_1);
let _e626 = table_0[_e624];
let _e627 = (*k_1);
let _e630 = given.uKind[_e627];
let _e633 = given.uOwn[4i];
let _e638 = mix(_e626, _e630, vec3((0.22f + (0.74f * max(_e633, 0f)))));
phi_5601_ = _e638;
if (_e633 < 0f) {
let _e640 = (*k_1);
let _e643 = given.uKind[_e640];
phi_5601_ = mix(_e638, (vec3<f32>(0.9f, 0.89f, 0.86f) + (_e643 * 0.08f)), vec3(-(_e633)));
}
let _e650 = phi_5601_;
let _e652 = (*k_1);
param_14 = _e652;
let _e653 = clKind_f((&param_14));
let _e655 = given.uEnergy;
return mix(mix(_e650, vec3<f32>(0.95f, 0.91f, 0.84f), vec3<f32>(0.19f, 0.19f, 0.19f)), _e650, vec3(clamp((_e653 * (1.1f + _e655)), 0f, 1f)));
}
fn clPin_f(col: ptr<function, vec3<f32>>, q_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_15: f32;
let _e614 = (*q_2);
let _e615 = clL;
let _e623 = (*col);
(*col) = (_e623 * (1f - (0.4f * (1f - smoothstep(0.003f, 0.011f, length((_e614 + (_e615 * 0.009f))))))));
let _e625 = (*q_2);
let _e626 = clL;
let _e635 = given.uKeys;
let _e638 = (*col);
let _e639 = (*q_2);
param_15 = ((length(_e639) - 0.0062f) - (0.002f * _e635));
let _e644 = clIn_f((&param_15));
return mix(_e638, (mix(vec3<f32>(0.16f, 0.16f, 0.18f), vec3<f32>(0.95f, 0.95f, 0.95f), vec3((1f - smoothstep(0f, 0.004f, length((_e625 - (_e626 * 0.0025f))))))) + (vec3<f32>(0.9f, 0.75f, 0.4f) * _e635)), vec3(_e644));
}
fn clOff_f(x: ptr<function, f32>) -> f32 {
var phi_5574_: f32;
let _e612 = (*x);
if (abs(_e612) < 0.05f) {
let _e615 = (*x);
phi_5574_ = select(0.05f, -0.05f, (_e615 < 0f));
} else {
let _e618 = (*x);
phi_5574_ = _e618;
}
let _e620 = phi_5574_;
return _e620;
}
fn clPrick_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var param_16: f32;
var param_17: vec2<f32>;
param_16 = 0.4f;
let _e614 = rot_f((&param_16));
let _e615 = (*q_3);
(*q_3) = ((_e614 * _e615) * vec2<f32>(29.411762f, 29.411762f));
let _e619 = (*q_3)[1u];
let _e620 = floor(_e619);
let _e627 = (*q_3)[0u];
(*q_3)[0u] = (_e627 + (0.5f * (_e620 - (floor((_e620 / 2f)) * 2f))));
let _e629 = (*q_3);
let _e634 = (*q_3);
param_17 = (floor(_e634) * 0.31f);
let _e637 = noise_f((&param_17));
return (((length((fract(_e629) - vec2<f32>(0.5f, 0.5f))) - 0.12f) - (0.2f * _e637)) * 0.034f);
}
fn clSteps_f(a_1: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, d_1: ptr<function, f32>, dS: ptr<function, f32>, n_1: ptr<function, f32>, way: ptr<function, f32>) -> vec3<f32> {
var phi_5595_: f32;
var phi_5596_: f32;
let _e617 = (*d_1);
let _e619 = (_e617 * -64.51613f);
let _e621 = (*n_1);
let _e622 = clamp(floor(_e619), 0f, _e621);
let _e624 = max((_e619 - _e622), 0f);
let _e625 = (*a_1);
let _e626 = (*b);
let _e628 = (*n_1);
let _e632 = (*a_1);
let _e633 = (*b);
let _e634 = (*n_1);
let _e638 = clPx;
let _e645 = (*dS);
let _e646 = (*d_1);
let _e647 = (_e645 - _e646);
let _e650 = clamp((_e647 * 90.32258f), -1f, 1f);
let _e651 = (*way);
if (_e651 > 0f) {
let _e653 = (*n_1);
if (_e622 < _e653) {
phi_5595_ = ((1f - smoothstep(0.45f, 1f, (1f - _e624))) * clamp(-(_e650), 0f, 1f));
} else {
phi_5595_ = 0f;
}
let _e662 = phi_5595_;
phi_5596_ = _e662;
} else {
phi_5596_ = (exp((_e624 * -2.2f)) * clamp(_e650, 0f, 1f));
}
let _e669 = phi_5596_;
let _e681 = (*way);
return ((mix(mix(_e625, _e626, vec3(((_e622 - 1f) / _e628))), mix(_e632, _e633, vec3((_e622 / _e634))), vec3(smoothstep(0f, ((_e638 * 96.77419f) + 0.01f), _e624))) * (1f - (0.5f * _e669))) + vec3(((((0.12f * exp(((-(_e624) * _e624) * 60f))) * step(0.5f, _e622)) * _e650) * _e681)));
}
fn clPod_f(q_4: ptr<function, vec2<f32>>, l: ptr<function, f32>) -> f32 {
var phi_5782_: f32;
let _e614 = (*q_4)[0u];
let _e615 = abs(_e614);
let _e617 = (*q_4)[1u];
let _e618 = (*l);
let _e619 = (_e617 / _e618);
let _e620 = (*l);
let _e626 = (*l);
let _e632 = (*l);
let _e638 = max(((_e615 - ((_e620 * 0.52f) * (1f - _e619))) * 0.887f), max(((_e615 - ((_e626 * 0.9f) * (1f + _e619))) * 0.743f), (_e615 - (_e632 * (0.4f - (0.1f * _e619))))));
let _e641 = given.uOwn[1i];
if (_e641 == 0f) {
return _e638;
}
if (_e641 > 0f) {
let _e645 = (*q_4)[1u];
let _e648 = (*l);
phi_5782_ = ((length(vec2<f32>((_e615 * 1.6666666f), _e645)) - _e648) * 0.6f);
} else {
let _e651 = (*l);
phi_5782_ = ((_e615 - (((_e651 * 0.6f) * sqrt(clamp((1f - (_e619 * _e619)), 0f, 1f))) * (0.5f + (0.5f * abs(cos((_e619 * 4.7f))))))) * 0.6f);
}
let _e667 = phi_5782_;
let _e668 = (*q_4)[1u];
let _e670 = (*l);
return mix(_e638, max(_e667, (abs(_e668) - _e670)), abs(_e641));
}
fn clMax_f(v: ptr<function, vec4<f32>>) -> f32 {
let _e612 = (*v);
let _e614 = (*v);
let _e616 = max(_e612.xy, _e614.zw);
(*v)[0u] = _e616.x;
(*v)[1u] = _e616.y;
let _e621 = (*v)[0u];
let _e622 = (*v)[1u];
return max(_e621, _e622);
}
fn clHalf_f(u: ptr<function, f32>, v_1: ptr<function, f32>, len: ptr<function, f32>, dp: ptr<function, f32>) -> f32 {
var param_18: vec4<f32>;
var phi_5781_: f32;
let _e616 = (*u);
let _e617 = (*len);
let _e618 = (_e616 / _e617);
let _e619 = (*v_1);
let _e620 = (*dp);
param_18 = ((vec4(_e619) - ((vec4<f32>(0f, 0.36f, 1.66f, 3.1f) + (vec4<f32>(3.2f, 1.4f, -1.05f, -3.1f) * _e618)) * _e620)) * vec4<f32>(0.65f, 0.89f, 0.93f, 0.67f));
let _e627 = clMax_f((&param_18));
let _e628 = (*v_1);
let _e631 = (*v_1);
let _e632 = (*dp);
let _e637 = max(max(_e627, -(_e628)), (_e631 - (_e632 * (1f - (0.06f * _e618)))));
let _e640 = given.uOwn[1i];
if (_e640 == 0f) {
return _e637;
}
let _e643 = ((2f * _e618) - 1f);
let _e648 = sqrt(sqrt(clamp((1f - (_e643 * _e643)), 0f, 1f)));
let _e652 = ((1.2f * _e648) * sin((_e643 * 9.4f)));
if (_e640 > 0f) {
let _e654 = (*v_1);
let _e655 = (*dp);
let _e660 = (*dp);
phi_5781_ = ((length(vec2<f32>(_e643, (_e654 / _e655))) - 1f) * _e660);
} else {
let _e662 = (*v_1);
let _e663 = (*dp);
let _e668 = given.uTime;
let _e685 = (*len);
phi_5781_ = max(((_e662 - (((_e663 * 1.15f) * _e648) * (0.45f + (0.55f * abs(cos(((_e643 * 4.7f) + (0.2f * sin((_e668 * 0.3f)))))))))) / sqrt((1f + (_e652 * _e652)))), (((abs(_e643) - 1f) * _e685) * 0.5f));
}
let _e690 = phi_5781_;
let _e691 = (*v_1);
return mix(_e637, max(_e690, -(_e691)), abs(_e640));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_300_: bool;
var phi_307_: bool;
var phi_314_: bool;
let _e613 = (*uv)[0u];
let _e614 = (_e613 < 0f);
phi_300_ = _e614;
if !(_e614) {
let _e616 = (*uv)[0u];
phi_300_ = (_e616 > 1f);
}
let _e619 = phi_300_;
phi_307_ = _e619;
if !(_e619) {
let _e622 = (*uv)[1u];
phi_307_ = (_e622 < 0f);
}
let _e625 = phi_307_;
phi_314_ = _e625;
if !(_e625) {
let _e628 = (*uv)[1u];
phi_314_ = (_e628 > 1f);
}
let _e631 = phi_314_;
if _e631 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e632 = (*uv);
let _e633 = textureSample(uMapT, uMapS, _e632);
return _e633;
}
fn clUnder_f(p_3: ptr<function, vec2<f32>>, paper: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_19: vec2<f32>;
var param_20: f32;
var m: vec4<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e619 = (*p_3)[0u];
let _e622 = (*p_3)[1u];
param_19 = vec2<f32>((_e619 * 5f), (_e622 * 190f));
let _e625 = noise_f((&param_19));
let _e626 = (*p_3)[1u];
let _e627 = (*p_3)[0u];
let _e634 = (((_e626 + (0.008f * sin((_e627 * 5f)))) + (0.004f * _e625)) * 17.24138f);
let _e635 = floor(_e634);
param_20 = (_e635 + 41f);
let _e638 = hash11_f((&param_20));
let _e639 = (*p_3)[0u];
let _e644 = ((0.5f + (_e639 * 0.5555556f)) + (0.03f * (_e638 - 0.5f)));
param_21 = vec2<f32>(_e644, (0.5f - ((_e635 - 0.5f) * 0.058f)));
let _e649 = piece_f((&param_21));
param_22 = vec2<f32>(_e644, (0.5f - ((_e635 + 0.5f) * 0.058f)));
let _e654 = piece_f((&param_22));
let _e657 = mix(_e649, _e654, vec4(smoothstep(0f, 0.14f, (_e634 - _e635))));
m = _e657;
let _e660 = m[3u];
let _e663 = (_e657.xyz / vec3(max(_e660, 0.02f)));
let _e667 = (((_e663 * _e663) * 0.4f) + (_e663 * 0.6f));
let _e677 = (*paper);
let _e678 = (_e625 * 0.4f);
let _e680 = m[3u];
return mix(_e677, (max(mix(vec3(dot(_e667, vec3<f32>(0.333f, 0.333f, 0.333f))), _e667, vec3<f32>(1.18f, 1.18f, 1.18f)), vec3<f32>(0.02f, 0.02f, 0.02f)) * ((0.84f + (0.16f * _e638)) + (0.14f * _e625))), vec3((0.96f * smoothstep(_e678, (_e678 + 0.12f), ((_e680 * 1.15f) - 0.04f)))));
}
fn clGround_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e612 = (*c_6);
let _e615 = given.uKind[0i];
let _e621 = given.uOwn[3i];
return mix(_e612, (_e615 * (vec3<f32>(0.06f, 0.06f, 0.06f) + (_e615 * 0.22f))), vec3(max(_e621, 0f)));
}
fn clB_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: vec3<f32>;
var param_28: f32;
var q_5: vec2<f32>;
var L: vec2<f32>;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: vec3<f32>;
var param_32: f32;
var m_1: vec2<f32>;
var Lm: vec2<f32>;
var w: vec2<f32>;
var lw: vec2<f32>;
var a_2: vec2<f32>;
var o: vec2<f32>;
var u_1: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var fold: vec2<f32>;
var e: vec2<f32>;
var es: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: i32;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: i32;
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
var param_84: i32;
var g: vec2<f32>;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: f32;
var param_91: vec3<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var phi_5783_: vec3<f32>;
var phi_5785_: vec3<f32>;
var phi_5804_: vec3<f32>;
var phi_5859_: f32;
var phi_5786_: f32;
var phi_5791_: vec3<f32>;
var phi_5790_: vec3<f32>;
var phi_5949_: f32;
var phi_5793_: i32;
var phi_5792_: i32;
var phi_5959_: f32;
var phi_5951_: i32;
var local: i32;
var local_1: i32;
var local_2: i32;
var local_3: i32;
var phi_5794_: vec2<f32>;
var phi_5805_: vec3<f32>;
var phi_5813_: vec3<f32>;
var phi_5810_: f32;
var phi_5807_: f32;
var phi_5812_: vec3<f32>;
var phi_5809_: f32;
var phi_5806_: f32;
var phi_5818_: vec3<f32>;
var phi_5938_: f32;
var phi_5915_: f32;
var phi_5892_: vec2<f32>;
var phi_5820_: f32;
var phi_5821_: f32;
var phi_5823_: f32;
var phi_5824_: f32;
var phi_5825_: f32;
var phi_5838_: f32;
var phi_5839_: vec3<f32>;
var phi_5843_: vec3<f32>;
var phi_5931_: f32;
var phi_5908_: f32;
var phi_5885_: vec2<f32>;
var phi_5844_: i32;
var phi_5864_: vec2<f32>;
var phi_5865_: f32;
var phi_5927_: f32;
var phi_5904_: f32;
var phi_5881_: vec2<f32>;
var phi_5879_: vec2<f32>;
var local_4: f32;
var local_5: i32;
let _e704 = (*p_4);
param_23 = (_e704 * 14f);
let _e706 = noise_f((&param_23));
let _e709 = (vec3<f32>(0.885f, 0.88f, 0.855f) * (0.985f + (0.03f * _e706)));
let _e712 = given.uOwn[0i];
let _e715 = given.uOwn[7i];
let _e720 = max(_e715, 0f);
let _e721 = clCell;
param_24 = (_e721 + vec2<f32>(2.3f, 2.3f));
let _e723 = hash21_f((&param_24));
let _e726 = given.uOwn[3i];
phi_5783_ = _e709;
if (_e726 < 0f) {
let _e730 = given.uKind[1i];
let _e733 = clAt;
param_25 = _e733;
param_26 = 3f;
let _e734 = clBrush_f((&param_25), (&param_26));
phi_5783_ = mix(_e709, (((_e730 * 0.75f) + vec3<f32>(0.08f, 0.08f, 0.08f)) * (0.94f + (0.12f * _e734.y))), vec3(-(_e726)));
}
let _e743 = phi_5783_;
param_27 = _e743;
let _e744 = clGround_f((&param_27));
let _e747 = given.uOwn[4i];
phi_5785_ = vec3<f32>(0.84f, 0.23f, 0.16f);
if (_e747 > 0f) {
let _e749 = clTurn;
let _e750 = (_e749 + 4i);
let _e760 = given.uKind[(_e750 - (i32(floor((f32(_e750) / f32(5i)))) * 5i))];
phi_5785_ = mix(vec3<f32>(0.84f, 0.23f, 0.16f), _e760, vec3(_e747));
}
let _e764 = phi_5785_;
phi_5804_ = _e764;
if (_e747 < 0f) {
phi_5804_ = mix(_e764, vec3<f32>(0.93f, 0.92f, 0.89f), vec3(-(_e747)));
}
let _e770 = phi_5804_;
let _e772 = given.uTime;
let _e779 = given.uOwn[6i];
let _e783 = -(_e779);
param_28 = ((((-0.09f + (0.004f * sin((_e772 * 0.21f)))) + (0.3f * max(_e779, 0f))) + (0.09f * max(_e783, 0f))) + (max(_e712, 0f) * (((0.2f * _e723) - 0.1f) + (0.03f * sin(((_e772 * 0.4f) + (_e723 * 9f)))))));
let _e798 = rot_f((&param_28));
let _e799 = (*p_4);
q_5 = (_e798 * (_e799 - vec2<f32>(-0.2f, -0.01f)));
let _e802 = clL;
L = (_e798 * _e802);
let _e804 = (*p_4);
phi_5859_ = 1f;
phi_5786_ = 0f;
if (_e720 > 0f) {
let _e807 = q_5[0u];
let _e809 = q_5[1u];
let _e810 = atan2(_e807, _e809);
let _e811 = (_e810 + 0.5235988f);
let _e816 = ((_e811 - (floor((_e811 / 1.0471976f)) * 1.0471976f)) - 0.5235988f);
let _e817 = q_5;
param_29 = (_e810 - _e816);
let _e820 = rot_f((&param_29));
let _e821 = q_5;
let _e828 = vec2(_e720);
q_5 = mix(_e821, (((vec2<f32>(sin(_e816), cos(_e816)) * length(_e817)) * 1.85f) - vec2<f32>(0f, 0.385f)), _e828);
let _e830 = L;
L = mix(_e830, (_e820 * _e830), _e828);
let _e835 = (1f + (0.85f * _e720));
let _e836 = clPx;
clPx = (_e836 * _e835);
phi_5859_ = _e835;
phi_5786_ = (0.5f * _e720);
}
let _e839 = phi_5859_;
let _e841 = phi_5786_;
let _e842 = clAt;
param_30 = _e842;
param_31 = vec3<f32>(0.93f, 0.915f, 0.87f);
let _e843 = clUnder_f((&param_30), (&param_31));
let _e845 = q_5[0u];
let _e850 = q_5[1u];
let _e853 = max(((abs(_e845) - 0.35f) - _e841), (abs(_e850) - 0.39f));
let _e856 = given.uOwn[5i];
let _e857 = (_e856 > 0f);
phi_5791_ = _e843;
phi_5790_ = _e744;
if _e857 {
let _e864 = given.uKind[1i];
let _e868 = given.uLevel;
let _e872 = max(_e853, 0f);
phi_5791_ = (_e843 * (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(1f, 0.88f, 0.68f) * (3.6f * _e856))));
phi_5790_ = (_e744 + ((((_e864 + vec3<f32>(0.3f, 0.3f, 0.3f)) * _e856) * (0.4f + (0.6f * _e868))) * exp((_e872 * -4.5f))));
}
let _e879 = phi_5791_;
let _e881 = phi_5790_;
param_32 = _e853;
let _e882 = clIn_f((&param_32));
let _e884 = mix(_e881, _e879, vec3(_e882));
let _e885 = q_5[0u];
let _e887 = select(1f, -1f, (_e885 < 0f));
let _e888 = q_5[0u];
let _e890 = q_5[1u];
let _e891 = q_5[0u];
let _e895 = vec2<f32>((_e888 * _e887), (_e890 + select(0f, 0.005f, (_e891 > 0f))));
m_1 = _e895;
let _e897 = L[0u];
let _e900 = L[1u];
let _e901 = vec2<f32>((_e897 * _e887), _e900);
Lm = _e901;
w = vec2<f32>(9f, 9f);
let _e902 = L;
lw = _e902;
phi_5949_ = 9f;
phi_5793_ = 0i;
phi_5792_ = 0i;
loop {
let _e904 = phi_5949_;
let _e906 = phi_5793_;
let _e908 = phi_5792_;
local = _e906;
local_1 = _e906;
local_2 = _e906;
local_3 = _e906;
if (_e908 < 7i) {
let _e911 = table_1[_e908];
let _e912 = _e911.zw;
a_2 = _e912;
let _e914 = (_e895 - _e911.xy);
o = _e914;
let _e917 = a_2[0u];
let _e919 = o[1u];
let _e922 = a_2[1u];
let _e924 = o[0u];
let _e927 = vec2<f32>(dot(_e914, _e912), ((_e917 * _e919) - (_e922 * _e924)));
u_1 = _e927;
let _e929 = u_1[1u];
let _e932 = u_1[0u];
param_33 = _e932;
param_34 = abs(_e929);
let _e935 = table_2[_e908][0u];
param_35 = _e935;
let _e938 = table_2[_e908][1u];
param_36 = _e938;
let _e939 = clHalf_f((&param_33), (&param_34), (&param_35), (&param_36));
phi_5959_ = _e904;
phi_5951_ = _e906;
if (_e939 < _e904) {
w = _e927;
let _e942 = a_2[0u];
let _e944 = Lm[1u];
let _e946 = a_2[1u];
let _e948 = Lm[0u];
lw = vec2<f32>(dot(_e901, _e912), ((_e942 * _e944) - (_e946 * _e948)));
phi_5959_ = _e939;
phi_5951_ = _e908;
}
let _e953 = phi_5959_;
let _e955 = phi_5951_;
local_4 = _e953;
local_5 = _e955;
continue;
} else {
break;
}
continuing {
let _e1531 = local_4;
phi_5949_ = _e1531;
let _e1534 = local_5;
phi_5793_ = _e1534;
phi_5792_ = (_e908 + 1i);
}
}
let _e958 = local;
let _e961 = table_2[_e958][0u];
let _e963 = local_1;
let _e966 = table_2[_e963][1u];
let _e968 = local_2;
let _e969 = f32(_e968);
let _e971 = local_3;
let _e974 = table_2[_e971][2u];
let _e976 = i32((_e974 + 0.5f));
let _e977 = q_5[1u];
if (_e977 < -0.17f) {
phi_5794_ = vec2<f32>(-0.275f, 0.09f);
} else {
let _e979 = q_5[1u];
phi_5794_ = select(vec2<f32>(0.23f, 0.13f), vec2<f32>(-0.035f, 0.12f), vec2((_e979 < 0.1f)));
}
let _e984 = phi_5794_;
fold = _e984;
let _e985 = q_5[0u];
let _e990 = q_5[0u];
let _e997 = given.uSpace;
let _e1001 = given.uMic;
let _e1005 = clLong;
let _e1006 = ((((0.008f + (0.02f * clamp((_e985 * 2.5f), 0f, 1f))) + (0.008f * clamp((_e990 * -2.5f), 0f, 1f))) * ((0.6f + (0.8f * _e997)) + (0.3f * _e1001))) * _e1005);
let _e1007 = q_5;
let _e1010 = vec2<f32>((0.36f + _e841), 0.4f);
e = (abs(_e1007) - _e1010);
let _e1012 = L;
es = (abs((_e1007 + (_e1012 * _e1006))) - _e1010);
let _e1018 = e[0u];
let _e1020 = e[1u];
let _e1023 = w[0u];
param_37 = _e1023;
let _e1025 = w[1u];
param_38 = _e1025;
param_39 = _e961;
param_40 = _e966;
let _e1026 = clHalf_f((&param_37), (&param_38), (&param_39), (&param_40));
let _e1029 = q_5;
let _e1031 = fold[0u];
param_41 = (_e1029 - vec2<f32>(0f, _e1031));
let _e1035 = fold[1u];
param_42 = _e1035;
let _e1036 = clPod_f((&param_41), (&param_42));
let _e1038 = max(max(max(_e1018, _e1020), -(_e1026)), -(_e1036));
let _e1040 = es[0u];
let _e1042 = es[1u];
let _e1044 = w[0u];
let _e1046 = lw[0u];
let _e1049 = w[1u];
let _e1051 = lw[1u];
param_43 = (_e1044 + (_e1046 * _e1006));
param_44 = (_e1049 + (_e1051 * _e1006));
param_45 = _e961;
param_46 = _e966;
let _e1054 = clHalf_f((&param_43), (&param_44), (&param_45), (&param_46));
let _e1057 = q_5;
let _e1058 = L;
let _e1061 = fold[0u];
param_47 = ((_e1057 + (_e1058 * _e1006)) - vec2<f32>(0f, _e1061));
let _e1064 = fold[1u];
param_48 = _e1064;
let _e1065 = clPod_f((&param_47), (&param_48));
let _e1067 = max(max(max(_e1040, _e1042), -(_e1054)), -(_e1065));
let _e1070 = given.uOwn[2i];
phi_5812_ = _e884;
phi_5809_ = _e1067;
phi_5806_ = _e1038;
if (_e1070 != 0f) {
let _e1072 = w[0u];
param_49 = _e1072;
let _e1073 = w[1u];
param_50 = _e1073;
param_51 = _e961;
param_52 = _e966;
let _e1074 = clHalf_f((&param_49), (&param_50), (&param_51), (&param_52));
let _e1075 = q_5;
let _e1076 = fold[0u];
param_53 = (_e1075 - vec2<f32>(0f, _e1076));
let _e1079 = fold[1u];
param_54 = _e1079;
let _e1080 = clPod_f((&param_53), (&param_54));
let _e1081 = min(_e1074, _e1080);
let _e1082 = w[0u];
let _e1083 = lw[0u];
let _e1086 = w[1u];
let _e1087 = lw[1u];
param_55 = (_e1082 + (_e1083 * _e1006));
param_56 = (_e1086 + (_e1087 * _e1006));
param_57 = _e961;
param_58 = _e966;
let _e1090 = clHalf_f((&param_55), (&param_56), (&param_57), (&param_58));
let _e1091 = q_5;
let _e1092 = L;
let _e1095 = fold[0u];
param_59 = ((_e1091 + (_e1092 * _e1006)) - vec2<f32>(0f, _e1095));
let _e1098 = fold[1u];
param_60 = _e1098;
let _e1099 = clPod_f((&param_59), (&param_60));
let _e1100 = min(_e1090, _e1099);
if (_e1070 > 0f) {
if (_e1081 < -0.0465f) {
phi_5805_ = (_e884 * (1f - (0.5f * exp((min((_e1100 + 0.0465f), 0f) * 60f)))));
} else {
param_61 = _e976;
let _e1111 = clPaint_f((&param_61));
param_62 = (_e770 * 0.85f);
param_63 = mix(_e1111, _e884, vec3<f32>(0.4f, 0.4f, 0.4f));
param_64 = _e1081;
param_65 = _e1100;
param_66 = 3f;
param_67 = -1f;
let _e1113 = clSteps_f((&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
phi_5805_ = _e1113;
}
let _e1115 = phi_5805_;
param_68 = _e853;
let _e1116 = clIn_f((&param_68));
phi_5813_ = mix(_e884, _e1115, vec3(((_e1070 * _e1116) * step(_e1081, 0f))));
phi_5810_ = _e1067;
phi_5807_ = _e1038;
} else {
let _e1122 = q_5;
param_69 = _e1122;
let _e1123 = clPrick_f((&param_69));
let _e1126 = (0.03f * (1f + _e1070));
let _e1129 = q_5;
let _e1130 = L;
param_70 = (_e1129 + ((_e1130 * _e1006) * 0.4f));
let _e1134 = clPrick_f((&param_70));
phi_5813_ = _e884;
phi_5810_ = max(_e1067, (-(_e1134) - _e1126));
phi_5807_ = max(_e1038, (-(_e1123) - _e1126));
}
let _e1139 = phi_5813_;
let _e1141 = phi_5810_;
let _e1143 = phi_5807_;
phi_5812_ = _e1139;
phi_5809_ = _e1141;
phi_5806_ = _e1143;
}
let _e1145 = phi_5812_;
let _e1147 = phi_5809_;
let _e1149 = phi_5806_;
param_71 = _e1149;
let _e1150 = clIn_f((&param_71));
let _e1159 = q_5[0u];
let _e1164 = q_5[0u];
let _e1171 = q_5[1u];
let _e1176 = q_5[1u];
let _e1188 = (((_e770 * select(0.88f, 1f, (_e1159 < 0f))) * ((1f + ((0.16f * _e887) * (1f - smoothstep(0f, 0.03f, abs((_e1164 - 0.006f)))))) - ((0.05f * (1f - smoothstep(0f, 0.02f, abs(_e1171)))) * sign(_e1176)))) + vec3(((0.1f * smoothstep(-0.0025f, 0f, _e1149)) * clamp(((_e1147 - _e1149) / _e1006), -1f, 1f))));
phi_5818_ = _e1188;
if _e857 {
phi_5818_ = (_e1188 + ((_e843 * _e856) * (vec3((0.45f * exp((min(_e1149, 0f) * 30f)))) + (_e1188 * 0.5f))));
}
let _e1200 = phi_5818_;
let _e1202 = mix((_e1145 * (1f - (0.36f * (1f - smoothstep((_e1006 * -0.6f), (_e1006 * 0.6f), _e1147))))), _e1200, vec3(_e1150));
phi_5938_ = 0f;
phi_5915_ = 0f;
phi_5892_ = _e804;
if (_e1150 > 0.5f) {
let _e1204 = q_5;
phi_5938_ = 1f;
phi_5915_ = 5f;
phi_5892_ = _e1204;
}
let _e1206 = phi_5938_;
let _e1208 = phi_5915_;
let _e1210 = phi_5892_;
let _e1211 = q_5[0u];
let _e1214 = given.uCue;
let _e1217 = ((_e1211 + 0.6f) - (1.4f * (1f - _e1214)));
let _e1221 = q_5[1u];
let _e1227 = q_5[0u];
let _e1238 = (_e976 == 4i);
let _e1240 = (_e1238 && (_e887 > 0f));
if _e1238 {
phi_5820_ = 0f;
} else {
param_72 = _e976;
let _e1241 = clKind_f((&param_72));
phi_5820_ = _e1241;
}
let _e1243 = phi_5820_;
if _e1240 {
let _e1262 = given.uHits;
phi_5821_ = ((3.4f * _e1262) * (1f - _e1262));
} else {
phi_5821_ = 0f;
}
let _e1267 = phi_5821_;
let _e1268 = ((((2f + (0.85f * _e1243)) + (0.07f * sin((((_e772 * (0.33f + (0.05f * _e969))) + (_e969 * 1.7f)) + _e887)))) + ((0.14f * _e887) * sin(((_e969 * 2.3f) + 0.6f)))) + _e1267);
phi_5825_ = _e1268;
if (_e779 != 0f) {
if (_e779 > 0f) {
phi_5824_ = mix(_e1268, ((2.75f + (0.2f * _e1243)) + (0.1f * sin(((_e772 * 0.3f) + _e969)))), _e779);
} else {
if _e1240 {
let _e1287 = given.uHits;
phi_5823_ = ((2.4f * _e1287) * (1f - _e1287));
} else {
phi_5823_ = 0f;
}
let _e1292 = phi_5823_;
phi_5824_ = mix(_e1268, (((0.3f + (0.5f * _e1243)) + (0.1f * sin(((_e772 * 0.3f) + _e969)))) + _e1292), _e783);
}
let _e1296 = phi_5824_;
phi_5825_ = _e1296;
}
let _e1298 = phi_5825_;
param_73 = cos(_e1298);
let _e1300 = clOff_f((&param_73));
let _e1301 = sin(_e1298);
let _e1302 = lw[1u];
param_74 = (_e1300 - ((_e1302 * 0.6f) * _e1301));
let _e1306 = clOff_f((&param_74));
let _e1307 = w[1u];
let _e1308 = (_e1307 / _e1306);
let _e1309 = w[1u];
let _e1311 = w[0u];
param_75 = _e1311;
param_76 = (_e1309 / _e1300);
param_77 = _e961;
param_78 = _e966;
let _e1312 = clHalf_f((&param_75), (&param_76), (&param_77), (&param_78));
let _e1315 = w[0u];
let _e1316 = lw[0u];
param_79 = (_e1315 + (((_e1316 * 0.6f) * _e1301) * _e1308));
param_80 = _e1308;
param_81 = _e961;
param_82 = _e966;
let _e1321 = clHalf_f((&param_79), (&param_80), (&param_81), (&param_82));
let _e1322 = abs(_e1306);
let _e1324 = (0.012f * _e1301);
param_83 = (_e1312 * abs(_e1300));
let _e1326 = clIn_f((&param_83));
if (_e1300 < 0f) {
param_84 = _e976;
let _e1342 = clPaint_f((&param_84));
if _e1240 {
let _e1344 = given.uHits;
phi_5838_ = _e1344;
} else {
phi_5838_ = _e1243;
}
let _e1346 = phi_5838_;
phi_5839_ = mix(vec3<f32>(0.96f, 0.93f, 0.87f), _e1342, vec3((0.45f + (0.5f * _e1346))));
} else {
phi_5839_ = _e770;
}
let _e1352 = phi_5839_;
let _e1353 = lw;
let _e1361 = (_e1352 * clamp((dot((vec3<f32>(0f, -(_e1301), _e1300) * sign(_e1300)), normalize(vec3<f32>(_e1353.x, _e1353.y, 1.3f))) * 1.26f), 0.6f, 1.12f));
phi_5843_ = _e1361;
if _e1240 {
let _e1364 = given.uKind[4i];
let _e1367 = given.uHits;
phi_5843_ = mix(_e1361, (_e1364 * 1.25f), vec3((0.6f * _e1367)));
}
let _e1372 = phi_5843_;
let _e1373 = q_5;
let _e1374 = (_e1373 - vec2<f32>(0.16f, 0.2f));
g = _e1374;
let _e1377 = given.uKind[4i];
let _e1381 = given.uHits;
let _e1383 = dot(_e1374, _e1374);
phi_5931_ = _e1206;
phi_5908_ = _e1208;
phi_5885_ = _e1210;
if (_e1326 > 0.5f) {
let _e1392 = w;
phi_5931_ = 0.8f;
phi_5908_ = (_e969 + 20f);
phi_5885_ = _e1392;
}
let _e1395 = phi_5931_;
let _e1397 = phi_5908_;
let _e1399 = phi_5885_;
let _e1401 = (*p_4)[1u];
if (_e1401 < -0.16f) {
phi_5844_ = 0i;
} else {
let _e1404 = (*p_4)[0u];
phi_5844_ = select(2i, 1i, (_e1404 > 0.58f));
}
let _e1408 = phi_5844_;
let _e1409 = f32(_e1408);
let _e1412 = table_3[_e1408][1u];
let _e1415 = (_e1412 * (1f - (0.999f * clamp((3f * max(_e712, -(_e715))), 0f, 1f))));
let _e1416 = clPx;
clPx = (_e1416 / _e839);
let _e1418 = (*p_4);
let _e1419 = (_e1408 == 0i);
if _e1419 {
phi_5864_ = vec2<f32>(0.47f, -0.27f);
} else {
phi_5864_ = select(vec2<f32>(0.47f, 0.19f), vec2<f32>(0.67f, -0.03f), vec2((_e1408 == 1i)));
}
let _e1424 = phi_5864_;
if _e1419 {
phi_5865_ = 0.5f;
} else {
phi_5865_ = select(0.16f, -0.3f, (_e1408 == 1i));
}
let _e1429 = phi_5865_;
param_85 = (_e1429 + (0.03f * sin(((_e772 * (0.35f + (0.07f * _e1409))) + (_e1409 * 2f)))));
let _e1438 = rot_f((&param_85));
let _e1439 = (_e1438 * (_e1418 - _e1424));
w = _e1439;
let _e1440 = w[0u];
let _e1442 = (0.06f * abs(_e1440));
let _e1443 = (0.004f + _e1442);
param_86 = _e1439;
param_87 = _e1415;
let _e1444 = clPod_f((&param_86), (&param_87));
let _e1445 = w;
let _e1446 = clL;
param_88 = (_e1445 + ((_e1438 * _e1446) * _e1443));
param_89 = _e1415;
let _e1450 = clPod_f((&param_88), (&param_89));
param_90 = _e1444;
let _e1451 = clIn_f((&param_90));
let _e1460 = clPx;
let _e1462 = clPx;
let _e1463 = w[0u];
phi_5927_ = _e1395;
phi_5904_ = _e1397;
phi_5881_ = _e1399;
if (_e1451 > 0.5f) {
let _e1479 = w;
phi_5927_ = 1f;
phi_5904_ = (40f + _e1409);
phi_5881_ = _e1479;
}
let _e1482 = phi_5927_;
let _e1484 = phi_5904_;
let _e1486 = phi_5881_;
let _e1488 = (*p_4)[0u];
if (_e1488 > 0.36f) {
let _e1490 = w;
phi_5879_ = (_e1490 - vec2<f32>(0.01f, (_e1415 * 0.4f)));
} else {
let _e1495 = m_1[0u];
let _e1497 = q_5[1u];
phi_5879_ = (vec2<f32>((_e1495 - 0.335f), (_e1497 - 0.375f)) + vec2((_e720 * 9f)));
}
let _e1504 = phi_5879_;
param_91 = mix((mix(((mix(_e1202, min(((_e1202 * 1.35f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3<f32>(1f, 1f, 1f)), vec3((((_e1214 * (1f - smoothstep(0.09f, 0.17f, abs((_e1221 + 0.02f))))) * (1f - smoothstep(0.34f, 0.36f, abs(_e1227)))) * exp(((-4f * _e1217) * _e1217))))) * (1f - (((0.36f * (1f - smoothstep((-0.003f - _e1324), (0.003f + _e1324), (_e1321 * _e1322)))) * smoothstep(0.05f, 0.3f, _e1322)) * (1f - _e1326)))) + ((((_e1377 * 0.3f) + vec3<f32>(0.06f, 0.06f, 0.06f)) * _e1381) * exp((_e1383 * -70f)))), _e1372, vec3(_e1326)) * (1f - ((0.36f * (1f - smoothstep((-0.004f - _e1442), _e1443, _e1450))) * (1f - _e1451)))), ((_e770 * (1f - (0.14f * smoothstep(-(_e1460), _e1462, _e1463)))) + vec3(((0.1f * smoothstep(-0.0025f, 0f, _e1444)) * clamp(((_e1450 - _e1444) / _e1443), -1f, 1f)))), vec3(_e1451));
param_92 = _e1504;
let _e1505 = clPin_f((&param_91), (&param_92));
param_93 = _e1486;
param_94 = _e1484;
let _e1506 = clBrush_f((&param_93), (&param_94));
g = _e1506;
let _e1509 = g[0u];
let _e1512 = (_e1505 * (1f - ((0.09f * _e1482) * _e1509)));
let _e1517 = g[1u];
return mix(_e1512, ((_e1512 * 0.75f) + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(((0.18f * _e1482) * smoothstep(0.55f, 0.85f, _e1517))));
}
fn clPanel_f(k_2: ptr<function, i32>) -> vec3<f32> {
var param_95: f32;
var param_96: i32;
var param_97: vec3<f32>;
var param_98: i32;
var phi_1541_: bool;
var phi_5603_: vec3<f32>;
var phi_5604_: vec3<f32>;
var phi_5602_: vec3<f32>;
let _e619 = (*k_2);
let _e621 = table_4[_e619];
let _e624 = given.uOwn[3i];
let _e625 = (_e624 != 0f);
phi_1541_ = _e625;
if !(_e625) {
let _e629 = given.uOwn[4i];
phi_1541_ = (_e629 != 0f);
}
let _e632 = phi_1541_;
if _e632 {
let _e633 = (*k_2);
param_95 = f32(_e633);
let _e635 = hash11_f((&param_95));
let _e636 = clTurn;
let _e637 = (_e621 + _e636);
let _e647 = given.uKind[(_e637 - (i32(floor((f32(_e637) / f32(5i)))) * 5i))];
if (_e621 < 5i) {
param_96 = _e621;
let _e649 = clPaint_f((&param_96));
phi_5604_ = _e649;
} else {
let _e651 = table_0[_e621];
if ((_e621 - (i32(floor((f32(_e621) / f32(4i)))) * 4i)) == 2i) {
phi_5603_ = (_e647 * 0.3f);
} else {
phi_5603_ = mix(_e647, vec3<f32>(0.93f, 0.91f, 0.86f), vec3<f32>(0.62f, 0.62f, 0.62f));
}
let _e663 = phi_5603_;
let _e666 = given.uOwn[4i];
phi_5604_ = mix(_e651, _e663, vec3(max(_e666, 0f)));
}
let _e671 = phi_5604_;
let _e677 = given.uOwn[4i];
param_97 = mix(mix(_e671, (vec3<f32>(0.86f, 0.855f, 0.83f) + vec3((0.06f * _e635))), vec3(max(-(_e677), 0f))), (vec3<f32>(0.93f, 0.91f, 0.86f) - vec3((0.05f * _e635))), vec3(max(-(_e624), 0f)));
let _e689 = clGround_f((&param_97));
let _e697 = given.uLevel;
return ((_e689 * (1f + (max(_e624, 0f) * ((0.25f * _e635) - 0.07f)))) * mix(vec3<f32>(0.95f, 0.975f, 1f), vec3<f32>(1.03f, 1f, 0.93f), vec3(_e697)));
}
if (_e621 < 5i) {
param_98 = _e621;
let _e702 = clPaint_f((&param_98));
phi_5602_ = _e702;
} else {
let _e704 = table_0[_e621];
let _e706 = given.uLevel;
phi_5602_ = (_e704 * mix(vec3<f32>(0.95f, 0.975f, 1f), vec3<f32>(1.03f, 1f, 0.93f), vec3(_e706)));
}
let _e711 = phi_5602_;
return _e711;
}
fn clSoft_f(q_6: ptr<function, vec2<f32>>, f_1: ptr<function, ClForm>) -> f32 {
var e_1: vec2<f32>;
let _e616 = (*f_1).a[0u];
let _e619 = (*f_1).c[0u];
let _e620 = (_e616 + _e619);
let _e624 = given.uOwn[1i];
if (_e624 > 0f) {
let _e627 = ((_e620 * 0.33f) + 0.27f);
let _e629 = (*q_6)[0u];
let _e630 = (*f_1).a[0u];
let _e631 = (*f_1).c[0u];
let _e637 = (*q_6)[1u];
e_1 = vec2<f32>(((_e629 - (0.5f * (_e630 - _e631))) / _e627), (_e637 * 1.0526316f));
let _e641 = (*f_1).one;
let _e645 = e_1[1u];
let _e646 = e_1[1u];
let _e651 = e_1[0u];
e_1[0u] = (_e651 + (select(0.12f, 0.4f, (_e641 < 1f)) * ((_e645 * _e646) - 0.4f)));
let _e653 = e_1;
return (((length(_e653) - 1f) * _e627) * 0.9f);
}
let _e659 = (*q_6)[0u];
let _e661 = (*q_6)[1u];
let _e664 = (*q_6)[1u];
let _e667 = given.uTime;
let _e675 = abs((_e659 - ((0.07f * (_e661 + 1f)) * sin((((_e664 * 2.6f) - (_e667 * 0.4f)) + (_e620 * 10f))))));
let _e676 = (*q_6)[1u];
let _e681 = (((_e676 * 10f) - (_e675 * 7f)) + (_e620 * 4.5f));
let _e682 = (*q_6)[1u];
let _e683 = (*q_6)[1u];
let _e688 = sqrt(clamp((1f - ((_e682 * _e683) * 0.98f)), 0f, 1f));
let _e691 = ((2.1f * _e688) * cos(_e681));
let _e704 = (*q_6)[1u];
return max(((_e675 - (_e688 * (0.1f + ((0.18f * (1f + sin(_e681))) * (0.7f + (0.5f * _e620)))))) / sqrt((1f + (_e691 * _e691)))), (abs(_e704) - 1f));
}
fn clPoly_f(q_7: ptr<function, vec2<f32>>, f_2: ptr<function, ClForm>) -> f32 {
var param_99: vec4<f32>;
var param_100: vec4<f32>;
var param_101: vec4<f32>;
var param_102: vec2<f32>;
var param_103: ClForm;
var phi_5594_: f32;
let _e619 = (*q_7)[0u];
let _e622 = (*q_7)[1u];
let _e624 = ((vec4<f32>(0.999f, 0.972f, 0.877f, 0.559f) * _e619) + (vec4<f32>(0.044f, 0.234f, 0.481f, 0.829f) * _e622));
let _e625 = (*q_7)[0u];
let _e627 = (*q_7)[1u];
let _e629 = ((vec4<f32>(-0.214f, -0.765f, -0.938f, -0.991f) * _e625) + (vec4<f32>(0.977f, 0.644f, 0.346f, 0.135f) * _e627));
let _e631 = (*f_2).a;
let _e634 = (*f_2).b;
let _e639 = (*f_2).c;
let _e643 = (*f_2).d;
param_99 = max(max((_e624 - _e631), (_e629 - _e634)), max((-(_e624) - _e639), (-(_e629) - _e643)));
let _e647 = clMax_f((&param_99));
let _e649 = (*f_2).dx;
let _e650 = (*q_7)[0u];
let _e653 = (*f_2).dy;
let _e654 = (*q_7)[1u];
let _e658 = (*f_2).dc;
param_100 = (((_e649 * _e650) + (_e653 * _e654)) - _e658);
let _e660 = clMax_f((&param_100));
let _e662 = (*f_2).one;
let _e665 = (*f_2).ex;
let _e666 = (*q_7)[0u];
let _e669 = (*f_2).ey;
let _e670 = (*q_7)[1u];
let _e674 = (*f_2).ec;
param_101 = (((_e665 * _e666) + (_e669 * _e670)) - _e674);
let _e676 = clMax_f((&param_101));
let _e678 = (*f_2).two;
let _e682 = max(_e647, -(min((_e660 + _e662), (_e676 + _e678))));
let _e685 = given.uOwn[1i];
if (_e685 == 0f) {
phi_5594_ = _e682;
} else {
let _e687 = (*q_7);
param_102 = _e687;
let _e688 = (*f_2);
param_103 = _e688;
let _e689 = clSoft_f((&param_102), (&param_103));
phi_5594_ = mix(_e682, _e689, abs(_e685));
}
let _e693 = phi_5594_;
return _e693;
}
fn clForm_f(o_1: ptr<function, i32>) -> ClForm {
var f_3: ClForm;
var phi_5575_: vec4<f32>;
var phi_5576_: vec4<f32>;
var phi_5577_: vec4<f32>;
var phi_5578_: vec4<f32>;
var phi_5579_: vec4<f32>;
var phi_5580_: vec4<f32>;
var phi_5581_: vec4<f32>;
var phi_5582_: vec4<f32>;
var phi_5583_: vec4<f32>;
var phi_5584_: vec4<f32>;
var phi_5585_: vec4<f32>;
var phi_5586_: vec4<f32>;
var phi_5587_: vec4<f32>;
var phi_5588_: vec4<f32>;
var phi_5589_: vec4<f32>;
var phi_5590_: vec4<f32>;
var phi_5591_: vec4<f32>;
var phi_5592_: vec4<f32>;
var phi_5593_: vec4<f32>;
let _e613 = (*o_1);
let _e615 = (*o_1);
let _e618 = (*o_1);
f_3.one = select(9f, 0f, (((_e613 == 1i) || (_e615 == 4i)) || (_e618 == 5i)));
let _e623 = (*o_1);
f_3.two = select(9f, 0f, (_e623 == 4i));
let _e627 = (*o_1);
if (_e627 == 1i) {
phi_5575_ = vec4<f32>(-0.76f, -1f, -0.73f, -0.73f);
} else {
let _e629 = (*o_1);
phi_5575_ = select(vec4<f32>(0.89f, 1f, 0.99f, 0.92f), vec4<f32>(-0.39f, -0.43f, -0.43f, -0.43f), vec4((_e629 == 4i)));
}
let _e634 = phi_5575_;
f_3.dx = _e634;
let _e636 = (*o_1);
if (_e636 == 1i) {
phi_5576_ = vec4<f32>(-0.65f, 0.1f, 0.68f, 0.68f);
} else {
let _e638 = (*o_1);
phi_5576_ = select(vec4<f32>(0.45f, 0.09f, -0.13f, -0.39f), vec4<f32>(-0.92f, 0.9f, 0.9f, 0.9f), vec4((_e638 == 4i)));
}
let _e643 = phi_5576_;
f_3.dy = _e643;
let _e645 = (*o_1);
if (_e645 == 1i) {
phi_5577_ = vec4<f32>(-0.11f, -0.36f, -0.28f, -0.28f);
} else {
let _e647 = (*o_1);
phi_5577_ = select(vec4<f32>(0.21f, 0.1f, 0.12f, 0.26f), vec4<f32>(-0.34f, 0.2f, 0.2f, 0.2f), vec4((_e647 == 4i)));
}
let _e652 = phi_5577_;
f_3.dc = _e652;
f_3.ex = vec4<f32>(-0.71f, -0.31f, -0.31f, -0.31f);
f_3.ey = vec4<f32>(-0.71f, 0.95f, 0.95f, 0.95f);
f_3.ec = vec4<f32>(0.03f, -0.29f, -0.29f, -0.29f);
let _e657 = (*o_1);
if (_e657 == 0i) {
phi_5581_ = vec4<f32>(0.42f, 0.46f, 0.57f, 0.86f);
} else {
let _e659 = (*o_1);
if (_e659 == 1i) {
phi_5580_ = vec4<f32>(0.61f, 0.64f, 0.73f, 0.84f);
} else {
let _e661 = (*o_1);
if (_e661 == 2i) {
phi_5579_ = vec4<f32>(0.32f, 0.34f, 0.42f, 0.72f);
} else {
let _e663 = (*o_1);
if (_e663 == 3i) {
phi_5578_ = vec4<f32>(0.62f, 0.63f, 0.74f, 0.87f);
} else {
let _e665 = (*o_1);
phi_5578_ = select(vec4<f32>(0.44f, 0.46f, 0.53f, 0.76f), vec4<f32>(0.51f, 0.52f, 0.57f, 0.83f), vec4((_e665 == 4i)));
}
let _e670 = phi_5578_;
phi_5579_ = _e670;
}
let _e672 = phi_5579_;
phi_5580_ = _e672;
}
let _e674 = phi_5580_;
phi_5581_ = _e674;
}
let _e676 = phi_5581_;
f_3.a = _e676;
let _e678 = (*o_1);
if (_e678 == 0i) {
phi_5585_ = vec4<f32>(0.96f, 0.62f, 0.44f, 0.4f);
} else {
let _e680 = (*o_1);
if (_e680 == 1i) {
phi_5584_ = vec4<f32>(0.96f, 0.73f, 0.67f, 0.6f);
} else {
let _e682 = (*o_1);
if (_e682 == 2i) {
phi_5583_ = vec4<f32>(1.02f, 0.8f, 0.53f, 0.33f);
} else {
let _e684 = (*o_1);
if (_e684 == 3i) {
phi_5582_ = vec4<f32>(0.89f, 0.78f, 0.69f, 0.65f);
} else {
let _e686 = (*o_1);
phi_5582_ = select(vec4<f32>(1f, 0.74f, 0.46f, 0.29f), vec4<f32>(0.98f, 0.64f, 0.5f, 0.46f), vec4((_e686 == 4i)));
}
let _e691 = phi_5582_;
phi_5583_ = _e691;
}
let _e693 = phi_5583_;
phi_5584_ = _e693;
}
let _e695 = phi_5584_;
phi_5585_ = _e695;
}
let _e697 = phi_5585_;
f_3.b = _e697;
let _e699 = (*o_1);
if (_e699 == 0i) {
phi_5589_ = vec4<f32>(0.38f, 0.43f, 0.57f, 0.85f);
} else {
let _e701 = (*o_1);
if (_e701 == 1i) {
phi_5588_ = vec4<f32>(0.61f, 0.64f, 0.69f, 0.85f);
} else {
let _e703 = (*o_1);
if (_e703 == 2i) {
phi_5587_ = vec4<f32>(0.23f, 0.39f, 0.62f, 0.92f);
} else {
let _e705 = (*o_1);
if (_e705 == 3i) {
phi_5586_ = vec4<f32>(0.62f, 0.62f, 0.64f, 0.75f);
} else {
let _e707 = (*o_1);
phi_5586_ = select(vec4<f32>(0.18f, 0.37f, 0.6f, 0.91f), vec4<f32>(0.46f, 0.45f, 0.58f, 0.83f), vec4((_e707 == 4i)));
}
let _e712 = phi_5586_;
phi_5587_ = _e712;
}
let _e714 = phi_5587_;
phi_5588_ = _e714;
}
let _e716 = phi_5588_;
phi_5589_ = _e716;
}
let _e718 = phi_5589_;
f_3.c = _e718;
let _e720 = (*o_1);
if (_e720 == 0i) {
phi_5593_ = vec4<f32>(0.94f, 0.63f, 0.46f, 0.43f);
} else {
let _e722 = (*o_1);
if (_e722 == 1i) {
phi_5592_ = vec4<f32>(0.97f, 0.86f, 0.72f, 0.64f);
} else {
let _e724 = (*o_1);
if (_e724 == 2i) {
phi_5591_ = vec4<f32>(0.94f, 0.53f, 0.35f, 0.32f);
} else {
let _e726 = (*o_1);
if (_e726 == 3i) {
phi_5590_ = vec4<f32>(0.83f, 0.67f, 0.65f, 0.63f);
} else {
let _e728 = (*o_1);
phi_5590_ = select(vec4<f32>(0.95f, 0.64f, 0.5f, 0.45f), vec4<f32>(0.98f, 0.64f, 0.53f, 0.52f), vec4((_e728 == 4i)));
}
let _e733 = phi_5590_;
phi_5591_ = _e733;
}
let _e735 = phi_5591_;
phi_5592_ = _e735;
}
let _e737 = phi_5592_;
phi_5593_ = _e737;
}
let _e739 = phi_5593_;
f_3.d = _e739;
let _e741 = f_3;
return _e741;
}
fn clHung_f(k_3: ptr<function, i32>) -> vec4<f32> {
var h_1: vec4<f32>;
var param_104: f32;
var param_105: f32;
let _e617 = (*k_3);
let _e619 = table_5[_e617];
h_1 = _e619;
let _e622 = given.uOwn[6i];
if (_e622 == 0f) {
let _e624 = h_1;
return _e624;
}
let _e625 = (*k_3);
let _e626 = f32(_e625);
let _e627 = max(_e622, 0f);
param_104 = (_e626 + 3f);
let _e629 = hash11_f((&param_104));
let _e630 = (_e629 - 0.5f);
let _e631 = h_1;
let _e632 = (*k_3);
let _e634 = table_6[_e632];
h_1 = mix(_e631, ((_e634 * vec4<f32>(1f, 1f, 0.97f, 0.97f)) + vec4<f32>(0.028f, -0.02f, 0.012f, 0f)), vec4(max(-(_e622), 0f)));
let _e643 = given.uTime;
param_105 = (_e627 * ((3.4f * _e630) + (0.12f * sin(((_e643 * 0.17f) + (_e626 * 1.9f))))));
let _e651 = rot_f((&param_105));
let _e652 = h_1;
let _e654 = (_e651 * _e652.zw);
h_1[2u] = _e654.x;
h_1[3u] = _e654.y;
let _e677 = h_1;
let _e679 = (_e677.xy + (((vec2<f32>(0.14f, 0.16f) * (vec2<f32>(fract((_e630 * 37.3f)), fract((_e630 * 91.1f))) - vec2<f32>(0.5f, 0.5f))) + (vec2<f32>(sin(((_e643 * 0.13f) + _e626)), cos(((_e643 * 0.11f) + (_e626 * 2f)))) * 0.02f)) * _e627));
h_1[0u] = _e679.x;
h_1[1u] = _e679.y;
let _e684 = h_1;
return _e684;
}
fn clNear_f(h_2: ptr<function, vec4<f32>>, p_5: ptr<function, vec2<f32>>) -> f32 {
let _e613 = (*p_5);
let _e614 = (*h_2);
let _e616 = (_e613 - _e614.xy);
let _e617 = (*h_2);
let _e619 = (*h_2);
let _e622 = (*h_2);
let _e624 = (*h_2);
let _e630 = (_e616 - (_e617.zw * clamp((dot(_e616, _e619.zw) / dot(_e622.zw, _e624.zw)), -0.65f, 0.65f)));
return dot(_e630, _e630);
}
fn clA_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_106: vec4<f32>;
var param_107: vec2<f32>;
var param_108: i32;
var param_109: vec4<f32>;
var param_110: vec2<f32>;
var ay: vec2<f32>;
var param_111: i32;
var param_112: vec2<f32>;
var param_113: ClForm;
var param_114: vec2<f32>;
var param_115: ClForm;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var q_8: vec2<f32>;
var e_2: vec2<f32>;
var es_1: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: i32;
var param_121: i32;
var param_122: vec2<f32>;
var param_123: vec3<f32>;
var param_124: i32;
var param_125: i32;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: i32;
var param_134: i32;
var param_135: f32;
var q_9: vec2<f32>;
var toL: vec2<f32>;
var qs: vec2<f32>;
var param_136: i32;
var param_137: i32;
var param_138: vec2<f32>;
var param_139: ClForm;
var param_140: vec2<f32>;
var param_141: ClForm;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: ClForm;
var param_146: vec2<f32>;
var param_147: ClForm;
var param_148: f32;
var param_149: f32;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec2<f32>;
var g_1: vec2<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var phi_5756_: f32;
var phi_5668_: f32;
var phi_5658_: f32;
var phi_5642_: i32;
var phi_5606_: i32;
var phi_5605_: i32;
var phi_5780_: f32;
var phi_5762_: i32;
var phi_5777_: f32;
var phi_5775_: f32;
var phi_5772_: i32;
var local_6: i32;
var local_7: i32;
var phi_5617_: f32;
var phi_5610_: f32;
var phi_5615_: f32;
var phi_5614_: f32;
var phi_5613_: f32;
var phi_5612_: f32;
var phi_5611_: i32;
var phi_5608_: i32;
var phi_5607_: i32;
var phi_5769_: f32;
var phi_5768_: f32;
var phi_5766_: f32;
var phi_5765_: i32;
var phi_5763_: i32;
var local_8: i32;
var local_9: i32;
var local_10: i32;
var local_11: i32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var phi_2251_: bool;
var local_19: i32;
var local_20: i32;
var phi_5625_: vec3<f32>;
var phi_5626_: vec3<f32>;
var phi_5633_: vec3<f32>;
var phi_5632_: vec3<f32>;
var local_21: i32;
var local_22: i32;
var local_23: i32;
var phi_5645_: f32;
var local_24: i32;
var local_25: i32;
var phi_5699_: f32;
var phi_5675_: f32;
var phi_5650_: f32;
var phi_5649_: f32;
var phi_5648_: f32;
var phi_2662_: bool;
var local_26: f32;
var local_27: f32;
var phi_5672_: f32;
var phi_5691_: vec3<f32>;
var phi_5694_: f32;
var phi_5700_: vec3<f32>;
var phi_5704_: vec3<f32>;
var phi_5742_: f32;
var phi_5729_: f32;
var phi_5716_: vec2<f32>;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var local_31: i32;
var local_32: i32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: i32;
var local_38: i32;
let _e684 = given.uSpace;
let _e686 = clLong;
let _e687 = (mix(0.004f, 0.008f, _e684) * _e686);
let _e688 = (_e687 + 0.005f);
phi_5756_ = 1000f;
phi_5668_ = 1000f;
phi_5658_ = 1000f;
phi_5642_ = 0i;
phi_5606_ = 0i;
phi_5605_ = 0i;
loop {
let _e690 = phi_5756_;
let _e692 = phi_5668_;
let _e694 = phi_5658_;
let _e696 = phi_5642_;
let _e698 = phi_5606_;
let _e700 = phi_5605_;
local_6 = _e698;
local_7 = _e698;
local_20 = _e698;
local_21 = _e696;
local_22 = _e696;
local_23 = _e696;
local_24 = _e696;
local_25 = _e696;
local_26 = _e694;
local_27 = _e692;
if (_e700 < 8i) {
let _e703 = table_6[_e700];
param_106 = _e703;
let _e704 = (*p_6);
param_107 = _e704;
let _e705 = clNear_f((&param_106), (&param_107));
param_108 = _e700;
let _e706 = clHung_f((&param_108));
param_109 = _e706;
let _e707 = (*p_6);
param_110 = _e707;
let _e708 = clNear_f((&param_109), (&param_110));
phi_5780_ = _e690;
phi_5762_ = _e698;
if (_e705 < _e690) {
phi_5780_ = _e705;
phi_5762_ = _e700;
}
let _e711 = phi_5780_;
let _e713 = phi_5762_;
local_28 = _e711;
local_32 = _e713;
if (_e708 < _e692) {
phi_5777_ = _e708;
phi_5775_ = _e692;
phi_5772_ = _e700;
} else {
phi_5777_ = _e692;
phi_5775_ = min(_e694, _e708);
phi_5772_ = _e696;
}
let _e717 = phi_5777_;
let _e719 = phi_5775_;
let _e721 = phi_5772_;
local_29 = _e717;
local_30 = _e719;
local_31 = _e721;
continue;
} else {
break;
}
continuing {
let _e1334 = local_28;
phi_5756_ = _e1334;
let _e1337 = local_29;
phi_5668_ = _e1337;
let _e1340 = local_30;
phi_5658_ = _e1340;
let _e1343 = local_31;
phi_5642_ = _e1343;
let _e1346 = local_32;
phi_5606_ = _e1346;
phi_5605_ = (_e700 + 1i);
}
}
let _e724 = local_6;
let _e726 = table_6[_e724];
let _e727 = _e726.zw;
let _e728 = length(_e727);
let _e729 = vec2(_e728);
ay = (_e727 / _e729);
let _e731 = (*p_6);
let _e733 = (_e731 - _e726.xy);
let _e735 = ay[1u];
let _e737 = ay[0u];
let _e738 = ay[0u];
let _e740 = ay[1u];
let _e743 = mat2x2<f32>(vec2<f32>(_e735, _e737), vec2<f32>(-(_e738), _e740));
let _e745 = local_7;
let _e747 = table_7[_e745];
param_111 = _e747;
let _e748 = clForm_f((&param_111));
param_112 = ((_e743 * _e733) / _e729);
param_113 = _e748;
let _e751 = clPoly_f((&param_112), (&param_113));
let _e752 = (_e751 * _e728);
let _e753 = clL;
param_114 = ((_e743 * (_e733 + (_e753 * _e688))) / _e729);
param_115 = _e748;
let _e758 = clPoly_f((&param_114), (&param_115));
let _e759 = (_e758 * _e728);
let _e762 = given.uOwn[2i];
let _e763 = (_e762 < 0f);
phi_5617_ = _e759;
phi_5610_ = _e752;
if _e763 {
let _e764 = (*p_6);
param_116 = _e764;
let _e765 = clPrick_f((&param_116));
let _e767 = (0.03f * (1f + _e762));
let _e769 = (*p_6);
let _e770 = clL;
param_117 = (_e769 + ((_e770 * _e688) * 0.4f));
let _e774 = clPrick_f((&param_117));
phi_5617_ = min(_e759, (_e774 + _e767));
phi_5610_ = min(_e752, (_e765 + _e767));
}
let _e779 = phi_5617_;
let _e781 = phi_5610_;
phi_5615_ = 0f;
phi_5614_ = 0f;
phi_5613_ = 1f;
phi_5612_ = 0f;
phi_5611_ = 0i;
phi_5608_ = 0i;
phi_5607_ = 0i;
loop {
let _e783 = phi_5615_;
let _e785 = phi_5614_;
let _e787 = phi_5613_;
let _e789 = phi_5612_;
let _e791 = phi_5611_;
let _e793 = phi_5608_;
let _e795 = phi_5607_;
local_8 = _e793;
local_9 = _e793;
local_10 = _e791;
local_11 = _e793;
local_12 = _e789;
local_13 = _e789;
local_14 = _e789;
local_15 = _e787;
local_16 = _e785;
local_17 = _e783;
local_18 = _e785;
local_19 = _e793;
if (_e795 < 14i) {
let _e798 = table_8[_e795];
let _e807 = given.uOwn[6i];
let _e813 = (*p_6);
let _e815 = (_e813 - _e798.xy);
q_8 = _e815;
let _e817 = q_8[1u];
let _e820 = q_8[0u];
let _e823 = (_e815 + (vec2<f32>(-(_e817), _e820) * (((fract(((f32(_e795) * 0.618f) + 0.3f)) - 0.5f) * 0.05f) * (1f + (_e807 * select(1f, 6f, (_e807 > 0f)))))));
q_8 = _e823;
let _e825 = _e798.zw;
e_2 = (abs(_e823) - _e825);
let _e827 = clL;
es_1 = (abs((_e823 + (_e827 * _e687))) - _e825);
let _e833 = e_2[0u];
let _e835 = e_2[1u];
let _e836 = max(_e833, _e835);
let _e838 = es_1[0u];
let _e840 = es_1[1u];
let _e841 = max(_e838, _e840);
param_118 = _e836;
let _e842 = clIn_f((&param_118));
local_35 = mix((_e787 * (1f - (0.42f * (1f - smoothstep(-(_e687), _e687, _e841))))), 1f, _e842);
phi_5769_ = _e783;
phi_5768_ = _e785;
phi_5766_ = _e789;
phi_5765_ = _e791;
phi_5763_ = _e793;
if (_e842 > 0f) {
phi_5769_ = _e841;
phi_5768_ = _e836;
phi_5766_ = _e842;
phi_5765_ = _e793;
phi_5763_ = _e795;
}
let _e852 = phi_5769_;
let _e854 = phi_5768_;
let _e856 = phi_5766_;
let _e858 = phi_5765_;
let _e860 = phi_5763_;
local_33 = _e852;
local_34 = _e854;
local_36 = _e856;
local_37 = _e858;
local_38 = _e860;
continue;
} else {
break;
}
continuing {
let _e1359 = local_33;
phi_5615_ = _e1359;
let _e1362 = local_34;
phi_5614_ = _e1362;
let _e1365 = local_35;
phi_5613_ = _e1365;
let _e1368 = local_36;
phi_5612_ = _e1368;
let _e1371 = local_37;
phi_5611_ = _e1371;
let _e1374 = local_38;
phi_5608_ = _e1374;
phi_5607_ = (_e795 + 1i);
}
}
let _e862 = (*p_6);
let _e864 = local_8;
let _e866 = table_8[_e864];
let _e870 = local_9;
param_119 = _e781;
let _e874 = clIn_f((&param_119));
let _e878 = local_10;
param_120 = _e878;
let _e879 = clPanel_f((&param_120));
let _e881 = local_11;
param_121 = _e881;
let _e882 = clPanel_f((&param_121));
let _e884 = local_12;
let _e886 = local_13;
let _e888 = local_14;
let _e892 = local_15;
let _e895 = local_16;
let _e899 = local_17;
let _e901 = local_18;
let _e916 = ((mix(_e879, _e882, vec3<f32>(_e884, _e886, _e888)) * _e892) + vec3((((0.1f * smoothstep(-0.0025f, 0f, _e895)) * clamp(((_e899 - _e901) / _e687), -1f, 1f)) + ((0.1f * (1f - smoothstep(0f, 0.0025f, abs(_e781)))) * clamp(((_e781 - _e779) / _e688), -1f, 1f)))));
let _e917 = clAt;
param_122 = _e917;
param_123 = vec3<f32>(0.955f, 0.935f, 0.89f);
let _e918 = clUnder_f((&param_122), (&param_123));
let _e919 = (_e762 > 0f);
phi_2251_ = _e919;
if !(_e919) {
let _e923 = given.uOwn[5i];
phi_2251_ = (_e923 > 0f);
}
let _e926 = phi_2251_;
phi_5633_ = _e918;
phi_5632_ = _e916;
if _e926 {
phi_5626_ = _e918;
if _e919 {
if (_e781 < -0.062f) {
phi_5625_ = (_e918 * (1f - (0.5f * exp((min((_e779 + 0.062f), 0f) * 90f)))));
} else {
let _e936 = local_19;
param_124 = _e936;
let _e937 = clPanel_f((&param_124));
let _e940 = local_20;
let _e941 = (_e940 + 2i);
param_125 = (_e941 - (i32(floor((f32(_e941) / f32(5i)))) * 5i));
let _e949 = clPaint_f((&param_125));
param_126 = (_e937 * 0.93f);
param_127 = (mix(_e949, _e918, vec3<f32>(0.35f, 0.35f, 0.35f)) * 0.75f);
param_128 = _e781;
param_129 = _e779;
param_130 = 4f;
param_131 = -1f;
let _e952 = clSteps_f((&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131));
phi_5625_ = _e952;
}
let _e954 = phi_5625_;
phi_5626_ = mix(_e918, _e954, vec3(_e762));
}
let _e958 = phi_5626_;
let _e961 = given.uOwn[5i];
let _e962 = max(_e961, 0f);
let _e968 = max(_e781, 0f);
phi_5633_ = (_e958 * (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(1f, 0.88f, 0.68f) * (3.6f * _e962))));
phi_5632_ = (_e916 + ((_e918 * _e962) * (vec3((0.5f * exp((_e968 * -22f)))) + (_e916 * 0.25f))));
}
let _e979 = phi_5633_;
let _e981 = phi_5632_;
param_132 = _e781;
let _e988 = clIn_f((&param_132));
let _e992 = local_21;
param_133 = _e992;
let _e993 = clHung_f((&param_133));
let _e995 = local_22;
let _e997 = table_9[_e995];
let _e999 = local_23;
let _e1000 = (_e999 == 6i);
if _e1000 {
phi_5645_ = 0f;
} else {
param_134 = _e997;
let _e1001 = clKind_f((&param_134));
phi_5645_ = _e1001;
}
let _e1003 = phi_5645_;
let _e1005 = local_24;
let _e1006 = f32(_e1005);
let _e1007 = _e993.zw;
let _e1008 = length(_e1007);
ay = (_e1007 / vec2(_e1008));
let _e1011 = (*p_6);
let _e1017 = given.uTime;
param_135 = ((0.012f + (0.05f * _e1003)) * sin(((_e1017 * (0.43f + (0.06f * _e1006))) + (_e1006 * 2.1f))));
let _e1025 = rot_f((&param_135));
let _e1026 = ay[1u];
let _e1027 = ay[0u];
let _e1028 = ay[0u];
let _e1030 = ay[1u];
let _e1034 = (_e1025 * mat2x2<f32>(vec2<f32>(_e1026, _e1027), vec2<f32>(-(_e1028), _e1030)));
let _e1037 = (_e1008 * (1f + (0.07f * _e1003)));
let _e1038 = (_e1034 * (_e1011 - _e993.xy));
q_9 = _e1038;
let _e1042 = (_e1038 - vec2<f32>(select(0f, -0.02f, _e1000), (0.42f * _e1037)));
let _e1046 = given.uMic;
let _e1060 = clLong;
let _e1064 = given.uOwn[6i];
let _e1068 = ((((0.004f + (_e687 * (((0.8f + (1.4f * _e1003)) + _e1046) + (0.2f * sin(((_e1017 * 0.31f) + _e1006)))))) * (0.35f + ((1.1f * length(_e1042)) / _e1037))) * _e1060) * (1f + (1.2f * max(_e1064, 0f))));
let _e1069 = clL;
let _e1070 = (_e1034 * _e1069);
toL = _e1070;
let _e1072 = (_e1038 + (_e1070 * _e1068));
qs = _e1072;
param_136 = _e997;
let _e1073 = clPaint_f((&param_136));
let _e1075 = local_25;
let _e1077 = table_7[_e1075];
param_137 = _e1077;
let _e1078 = clForm_f((&param_137));
let _e1079 = vec2(_e1037);
param_138 = (_e1038 / _e1079);
param_139 = _e1078;
let _e1081 = clPoly_f((&param_138), (&param_139));
let _e1082 = (_e1081 * _e1037);
param_140 = (_e1072 / _e1079);
param_141 = _e1078;
let _e1084 = clPoly_f((&param_140), (&param_141));
let _e1089 = max((_e1084 * _e1037), (length(_e1072) - (1.03f * _e1037)));
phi_5699_ = 1f;
phi_5675_ = 1f;
phi_5650_ = _e1089;
phi_5649_ = 9f;
phi_5648_ = _e1082;
if _e1000 {
let _e1091 = q_9[0u];
let _e1094 = qs[0u];
let _e1101 = given.uHits;
let _e1105 = ((0.45f + (0.08f * sin((_e1017 * 0.37f)))) + ((6f * _e1101) * (1f - _e1101)));
let _e1106 = sin(_e1105);
param_142 = cos(_e1105);
let _e1108 = clOff_f((&param_142));
let _e1110 = toL[0u];
param_143 = (_e1108 - ((_e1110 * 0.55f) * _e1106));
let _e1114 = clOff_f((&param_143));
let _e1115 = q_9[0u];
let _e1116 = (_e1115 / _e1114);
let _e1117 = q_9[0u];
let _e1120 = q_9[1u];
param_144 = (vec2<f32>((_e1117 / _e1108), _e1120) / _e1079);
param_145 = _e1078;
let _e1123 = clPoly_f((&param_144), (&param_145));
let _e1127 = q_9[0u];
let _e1132 = q_9[1u];
let _e1134 = toL[1u];
param_146 = (vec2<f32>(_e1116, (_e1132 + (((_e1134 * 0.55f) * _e1106) * _e1116))) / _e1079);
param_147 = _e1078;
let _e1141 = clPoly_f((&param_146), (&param_147));
let _e1145 = abs(_e1114);
phi_5699_ = _e1108;
phi_5675_ = (1f - ((0.42f * (1f - smoothstep(-0.012f, 0.012f, (max((_e1141 * _e1037), -(_e1116)) * _e1145)))) * smoothstep(0.05f, 0.2f, _e1145)));
phi_5650_ = max(_e1089, _e1094);
phi_5649_ = max(((_e1123 * _e1037) * abs(_e1108)), (-(_e1127) * sign(_e1108)));
phi_5648_ = max(_e1082, _e1091);
}
let _e1154 = phi_5699_;
let _e1156 = phi_5675_;
let _e1158 = phi_5650_;
let _e1160 = phi_5649_;
let _e1162 = phi_5648_;
param_148 = _e1162;
let _e1163 = clIn_f((&param_148));
param_149 = _e1160;
let _e1164 = clIn_f((&param_149));
let _e1168 = clLong;
let _e1169 = (_e1168 > 1f);
phi_2662_ = _e1169;
if !(_e1169) {
phi_2662_ = (_e1064 > 0f);
}
let _e1173 = phi_2662_;
phi_5672_ = _e1158;
if _e1173 {
let _e1175 = local_26;
let _e1177 = local_27;
phi_5672_ = (_e1158 + (0.08f * (1f - smoothstep(0f, 0.008f, (_e1175 - _e1177)))));
}
let _e1184 = phi_5672_;
let _e1199 = q_9[0u];
let _e1202 = q_9[1u];
let _e1216 = given.uOwn[5i];
let _e1220 = (((_e1073 * (1.02f - (((0.08f + (0.08f * _e1003)) * ((_e1199 * 0.8f) - (_e1202 * 0.4f))) / _e1037))) + vec3(((0.1f * clamp(((_e1158 - _e1162) / _e1068), -1f, 1f)) * smoothstep(-0.0025f, 0f, _e1162)))) * (1f + (1.6f * max(_e1216, 0f))));
phi_5691_ = _e1220;
if _e919 {
param_150 = (_e1220 * 0.86f);
param_151 = mix(_e1220, vec3<f32>(0.97f, 0.94f, 0.87f), vec3<f32>(0.5f, 0.5f, 0.5f));
param_152 = _e1162;
param_153 = _e1184;
param_154 = 4f;
param_155 = 1f;
let _e1223 = clSteps_f((&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155));
phi_5691_ = mix(_e1220, _e1223, vec3(_e762));
}
let _e1227 = phi_5691_;
phi_5694_ = _e1163;
if (_e763 && !(_e1000)) {
param_156 = (_e1038 + vec2<f32>(3f, 3f));
let _e1231 = clPrick_f((&param_156));
param_157 = (_e1231 + (0.03f * (1f + _e762)));
let _e1235 = clIn_f((&param_157));
phi_5694_ = (_e1163 * (1f - (_e1235 * 0.8f)));
}
let _e1240 = phi_5694_;
let _e1243 = mix((mix(_e981, (_e979 * (1f - (0.45f * smoothstep((-0.005f - _e687), (_e688 * 0.8f), _e779)))), vec3(_e988)) * mix(((1f - (0.45f * (1f - smoothstep((_e1068 * -0.8f), (_e1068 * 0.8f), _e1184)))) * _e1156), 1f, max(_e1163, _e1164))), (_e1227 * _e1156), vec3(_e1240));
phi_5704_ = _e1243;
if _e1000 {
if (_e1154 > 0f) {
phi_5700_ = (_e1073 * (0.78f + (0.3f * _e1154)));
} else {
phi_5700_ = (mix(vec3<f32>(0.97f, 0.9f, 0.84f), _e1073, vec3<f32>(0.12f, 0.12f, 0.12f)) * (0.9f - (0.12f * _e1154)));
}
let _e1253 = phi_5700_;
let _e1256 = given.uKind[4i];
let _e1258 = given.uHits;
phi_5704_ = mix(_e1243, (_e1253 + ((_e1256 * _e1258) * 0.3f)), vec3(_e1164));
}
let _e1265 = phi_5704_;
let _e1266 = (*p_6);
let _e1267 = (_e1266 - vec2<f32>(0.06f, -0.25f));
let _e1270 = given.uKind[4i];
let _e1272 = given.uHits;
let _e1275 = dot(_e1267, _e1267);
phi_5742_ = select(1f, 0.15f, (_e874 > 0.5f));
phi_5729_ = ((f32(_e870) * 3.7f) + 1f);
phi_5716_ = (_e862 - _e866.xy);
if (min(_e1162, _e1160) < 0f) {
phi_5742_ = 1f;
phi_5729_ = ((_e1006 * 2.3f) + 7f);
phi_5716_ = _e1038;
}
let _e1288 = phi_5742_;
let _e1290 = phi_5729_;
let _e1292 = phi_5716_;
param_158 = (_e1265 + ((((_e1270 * _e1272) * 0.16f) * exp((_e1275 * -30f))) * (1f - _e1240)));
param_159 = _e1042;
let _e1293 = clPin_f((&param_158), (&param_159));
param_160 = _e1292;
param_161 = _e1290;
let _e1294 = clBrush_f((&param_160), (&param_161));
g_1 = _e1294;
let _e1297 = g_1[0u];
let _e1300 = (_e1293 * (1f - ((0.1f * _e1288) * _e1297)));
let _e1305 = g_1[1u];
let _e1309 = mix(_e1300, ((_e1300 * 0.75f) + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(((0.2f * _e1288) * smoothstep(0.55f, 0.85f, _e1305))));
let _e1311 = (*p_6)[0u];
let _e1314 = given.uCue;
let _e1317 = ((_e1311 + 1f) - (2.4f * (1f - _e1314)));
let _e1322 = (*p_6)[1u];
return mix(_e1309, min(((_e1309 * 1.3f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3<f32>(1f, 1f, 1f)), vec3(((_e1314 * (1f - smoothstep(-0.06f, 0.06f, _e1322))) * exp(((-1.44f * _e1317) * _e1317)))));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_10: vec2<f32>;
var c_7: vec2<f32>;
var drawn: vec2<f32>;
var w_1: vec2<f32>;
var e_3: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: i32;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: i32;
var param_169: f32;
var w_2: vec2<f32>;
var param_170: f32;
var phi_5960_: f32;
var phi_4554_: bool;
var phi_5961_: f32;
var phi_5980_: f32;
var phi_5978_: f32;
var phi_5965_: vec2<f32>;
var phi_4722_: bool;
var phi_4729_: bool;
var phi_4786_: bool;
var phi_5971_: f32;
var phi_5969_: vec3<f32>;
var phi_5983_: vec3<f32>;
var phi_5984_: vec3<f32>;
var phi_5988_: f32;
var phi_5986_: vec3<f32>;
var phi_5987_: f32;
var phi_5985_: vec3<f32>;
let _e628 = given.uVar;
let _e629 = (_e628 < 0.5f);
if _e629 {
phi_5960_ = 1f;
} else {
let _e632 = given.uRes[1u];
let _e636 = given.uRes[0u];
phi_5960_ = clamp(((0.8f * _e632) / _e636), 1f, 1.4f);
}
let _e640 = phi_5960_;
let _e641 = (*p_7);
(*p_7) = ((_e641 * _e640) - vec2<f32>((0.5f * (_e640 - 1f)), 0f));
let _e650 = given.uRes[1u];
clPx = ((0.75f * _e640) / _e650);
clL = vec2<f32>(-0.6f, 0.8f);
let _e652 = (*p_7);
clAt = _e652;
clCell = vec2<f32>(0f, 0f);
clTurn = 0i;
let _e655 = given.uOwn[5i];
let _e656 = -(_e655);
clLong = (1f + (2.4f * max(_e656, 0f)));
let _e660 = (*p_7);
q_10 = _e660;
let _e661 = clPx;
if (_e655 < 0f) {
let _e663 = clL;
clL = mix(_e663, vec2<f32>(-0.97f, 0.25f), vec2(_e656));
}
let _e668 = given.uOwn[0i];
let _e669 = (_e668 != 0f);
phi_4554_ = _e669;
if !(_e669) {
let _e673 = given.uOwn[7i];
phi_4554_ = (_e673 != 0f);
}
let _e676 = phi_4554_;
phi_5971_ = 9f;
if _e676 {
let _e677 = (_e668 > 0f);
if _e677 {
phi_5961_ = (1f + (1.5f * _e668));
} else {
phi_5961_ = exp2((0.9f * _e668));
}
let _e683 = phi_5961_;
c_7 = vec2<f32>(1.84f, 1.08f);
let _e686 = given.uOwn[7i];
let _e687 = -(_e686);
let _e689 = vec2(_e629);
let _e692 = exp2((select(vec2<f32>(0.9f, -0.22f), vec2<f32>(1f, -0.75f), _e689) * max(_e687, 0f)));
drawn = _e692;
if (_e628 > 0.5f) {
c_7 = mix(vec2<f32>(2.8f, 1.6f), vec2<f32>(0.96f, 1.03f), vec2(clamp((3f * max(_e668, _e687)), 0f, 1f)));
phi_5978_ = 9f;
phi_5965_ = vec2<f32>(0.2f, 0.01f);
} else {
phi_5980_ = 9f;
if (_e686 > 0f) {
let _e700 = (*p_7);
let _e701 = (_e700 + vec2<f32>(0.16f, 0.06f));
w_1 = _e701;
let _e703 = max(length(_e701), 0.01f);
let _e705 = normalize((_e700 + vec2<f32>(0.16001f, 0.060009997f)));
e_3 = _e705;
let _e706 = q_10;
let _e708 = w_1[0u];
let _e710 = w_1[1u];
let _e716 = vec2(_e686);
q_10 = mix(_e706, (vec2<f32>(atan2(_e708, _e710), log((_e703 * 2.7777777f))) * 0.5857f), _e716);
let _e718 = clL;
let _e720 = clL[0u];
let _e722 = e_3[1u];
let _e725 = clL[1u];
let _e727 = e_3[0u];
let _e730 = clL;
clL = mix(_e718, vec2<f32>(((_e720 * _e722) - (_e725 * _e727)), dot(_e730, _e705)), _e716);
let _e736 = clPx;
clPx = (_e736 * mix(1f, (0.5857f / _e703), _e686));
phi_5980_ = _e703;
}
let _e739 = phi_5980_;
phi_5978_ = _e739;
phi_5965_ = vec2<f32>(0f, 0.01f);
}
let _e741 = phi_5978_;
let _e743 = phi_5965_;
if (_e668 < 0f) {
let _e747 = q_10;
q_10 = (_e747 + (select(vec2<f32>(0.2f, 0f), vec2<f32>(0.33f, -0.02f), _e689) * _e668));
}
let _e750 = q_10;
q_10 = (_e750 * (_e692 * _e683));
let _e752 = clL;
clL = (_e752 * _e692);
let _e755 = drawn[0u];
let _e760 = clPx;
clPx = (_e760 * (((_e683 * max(_e755, 1f)) * 0.8f) + 0.2f));
phi_4722_ = _e629;
if !(_e629) {
phi_4722_ = _e677;
}
let _e764 = phi_4722_;
phi_4729_ = _e764;
if !(_e764) {
phi_4729_ = (_e686 < 0f);
}
let _e768 = phi_4729_;
if _e768 {
let _e769 = q_10;
q_10 = (_e769 + _e743);
let _e772 = q_10[1u];
let _e774 = c_7[1u];
clCell[1u] = floor(((_e772 / _e774) + 0.5f));
let _e780 = c_7[0u];
let _e782 = clCell[1u];
let _e789 = q_10[0u];
q_10[0u] = (_e789 + ((0.5f * _e780) * (_e782 - (floor((_e782 / 2f)) * 2f))));
let _e791 = q_10[0u];
let _e792 = c_7[0u];
clCell[0u] = floor(((_e791 / _e792) + 0.5f));
let _e797 = clCell;
let _e798 = c_7;
let _e800 = q_10;
q_10 = (_e800 - (_e797 * _e798));
let _e802 = clCell[0u];
let _e804 = clCell[1u];
let _e806 = ((_e802 * 2f) + (_e804 * 3f));
clTurn = i32(((_e806 - (floor((_e806 / 5f)) * 5f)) + 0.5f));
phi_4786_ = _e629;
if _e629 {
let _e813 = clCell[0u];
phi_4786_ = ((_e813 - (floor((_e813 / 2f)) * 2f)) > 0.5f);
}
let _e820 = phi_4786_;
if _e820 {
let _e821 = q_10[0u];
q_10[0u] = -(_e821);
let _e824 = clL[0u];
clL[0u] = -(_e824);
}
let _e826 = q_10;
q_10 = (_e826 - _e743);
}
phi_5971_ = _e741;
}
let _e829 = phi_5971_;
if _e629 {
let _e830 = q_10;
param_162 = _e830;
let _e831 = clA_f((&param_162));
phi_5969_ = _e831;
} else {
let _e832 = q_10;
param_163 = _e832;
let _e833 = clB_f((&param_163));
phi_5969_ = _e833;
}
let _e835 = phi_5969_;
phi_5983_ = _e835;
if (_e829 < 9f) {
clTurn = 0i;
clPx = _e661;
let _e839 = given.uOwn[7i];
param_164 = 3i;
let _e846 = clPaint_f((&param_164));
let _e847 = clAt;
param_165 = _e847;
param_166 = 2f;
let _e848 = clBrush_f((&param_165), (&param_166));
param_167 = (_e829 - 0.145f);
let _e854 = clIn_f((&param_167));
param_168 = 0i;
let _e858 = clPaint_f((&param_168));
param_169 = (_e829 - 0.07f);
let _e860 = clIn_f((&param_169));
phi_5983_ = mix(mix((_e835 * (1f - ((0.4f * _e839) * (1f - smoothstep(0.135f, 0.17f, _e829))))), (_e846 * (1f - (0.08f * _e848.x))), vec3((_e839 * _e854))), _e858, vec3((_e839 * _e860)));
}
let _e865 = phi_5983_;
let _e866 = (_e655 > 0f);
phi_5984_ = _e865;
if _e866 {
phi_5984_ = (_e865 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.27f, 0.25f, 0.28f), vec3(_e655)));
}
let _e871 = phi_5984_;
let _e872 = (*p_7);
let _e878 = (_e871 * mix(vec3<f32>(1.06f, 1.04f, 1f), vec3<f32>(0.85f, 0.845f, 0.89f), vec3(smoothstep(0.1f, 1.7f, length((_e872 - vec2<f32>(-0.5f, 0.4f)))))));
param_170 = 0.5f;
let _e879 = rot_f((&param_170));
let _e880 = (*p_7);
let _e883 = given.uTime;
w_2 = ((_e879 * _e880) + vec2<f32>((0.06f * sin((_e883 * 0.011f))), (0.03f * sin((_e883 * 0.017f)))));
let _e893 = given.uTone;
let _e894 = mix(0.07f, 0.015f, _e893);
let _e896 = w_2[0u];
let _e898 = abs((_e896 + 0.12f));
let _e903 = (0.02f + _e894);
let _e907 = w_2[1u];
let _e912 = (((1f - smoothstep((0.31f - _e894), (0.31f + _e894), _e898)) * smoothstep(0.004f, _e903, _e898)) * smoothstep(0f, _e903, abs((abs(_e907) - 0.22f))));
phi_5987_ = _e912;
phi_5985_ = _e878;
if (_e655 != 0f) {
if _e866 {
phi_5988_ = (_e912 * (1f - _e655));
phi_5986_ = _e878;
} else {
phi_5988_ = (_e912 * (1f - (8f * _e655)));
phi_5986_ = (_e878 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.58f, 0.68f), vec3(_e656)));
}
let _e923 = phi_5988_;
let _e925 = phi_5986_;
phi_5987_ = _e923;
phi_5985_ = _e925;
}
let _e927 = phi_5987_;
let _e929 = phi_5985_;
let _e932 = given.uLevel;
return (_e929 * (vec3<f32>(1f, 1f, 1f) + ((vec3<f32>(0.12f, 0.095f, 0.04f) * _e927) * (0.8f + (0.5f * _e932)))));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_171: f32;
var phi_5989_: f32;
let _e615 = given.uStand[0u];
param_171 = _e615;
let _e616 = rot_f((&param_171));
let _e617 = (*p_8);
(*p_8) = (_e616 * _e617);
let _e621 = given.uBend[0u];
if (_e621 > 1.5f) {
let _e623 = (6.2831855f / _e621);
let _e624 = (*p_8);
let _e625 = length(_e624);
if (_e625 > 0.00001f) {
let _e628 = (*p_8)[1u];
let _e630 = (*p_8)[0u];
phi_5989_ = atan2(_e628, _e630);
} else {
phi_5989_ = 0f;
}
let _e633 = phi_5989_;
let _e640 = abs(((_e633 - (floor((_e633 / _e623)) * _e623)) - (3.1415927f / _e621)));
(*p_8) = (vec2<f32>(cos(_e640), sin(_e640)) * _e625);
}
let _e647 = given.uBend[1u];
let _e649 = (*p_8);
let _e650 = (*p_8);
let _e655 = (*p_8);
(*p_8) = (_e655 * max(0.2f, (1f + ((0.55f * _e647) * dot(_e649, _e650)))));
let _e659 = given.uBend[2u];
let _e662 = (*p_8)[1u];
let _e665 = given.uTime;
let _e669 = (*p_8)[1u];
let _e677 = (*p_8)[0u];
let _e682 = (*p_8)[0u];
let _e691 = (*p_8);
(*p_8) = (_e691 + (vec2<f32>((sin(((_e662 * 9f) + (_e665 * 0.53f))) + (0.6f * sin(((_e669 * 21f) - (_e665 * 0.71f))))), (sin(((_e677 * 8f) - (_e665 * 0.47f))) + (0.6f * sin(((_e682 * 19f) + (_e665 * 0.67f)))))) * (0.02f * _e659)));
let _e693 = (*p_8);
let _e696 = given.uStand[3u];
let _e700 = given.uStand;
return ((_e693 / vec2(_e696)) + _e700.yz);
}
fn main_1() {
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: vec3<f32>;
var param_175: vec2<f32>;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: vec3<f32>;
var param_179: vec2<f32>;
var phi_5572_: vec2<f32>;
var phi_5573_: vec3<f32>;
clL = vec2<f32>(-0.6f, 0.8f);
let _e620 = gl_FragCoord_1[0u];
let _e623 = given.uRes[1u];
let _e625 = gl_FragCoord_1[1u];
let _e627 = gl_FragCoord_1;
let _e632 = vec4<f32>(_e620, (_e623 - _e625), _e627.z, _e627.w).xy;
let _e634 = given.uRes;
let _e638 = ((_e632 - (_e634 * 0.5f)) / vec2(_e623));
let _e640 = given.uSize;
let _e643 = (_e638 / vec2((0.5f + _e640)));
let _e645 = given.uWorld;
let _e646 = (_e645 > 0.5f);
phi_5572_ = _e643;
if _e646 {
param_172 = _e643;
let _e647 = worldStand_f((&param_172));
phi_5572_ = _e647;
}
let _e649 = phi_5572_;
param_173 = _e649;
let _e650 = render_f((&param_173));
let _e651 = max(_e650, vec3<f32>(0f, 0f, 0f));
phi_5573_ = _e651;
if _e646 {
param_174 = _e651;
param_175 = _e638;
let _e652 = worldColour_f((&param_174), (&param_175));
phi_5573_ = _e652;
}
let _e654 = phi_5573_;
param_176 = _e654;
let _e656 = given.uHue;
param_177 = _e656;
let _e657 = hueShift_f((&param_176), (&param_177));
param_178 = _e657;
let _e658 = grade_f((&param_178));
let _e660 = given.uTime;
param_179 = (_e632 + vec2((fract(_e660) * 91.7f)));
let _e665 = hash21_f((&param_179));
let _e670 = clamp((_e658 + vec3(((_e665 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e670.x, _e670.y, _e670.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
