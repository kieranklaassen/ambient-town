const table_0: array<vec4<f32>, 4> = array<vec4<f32>, 4>(vec4<f32>(-0.8f, 0.4f, -0.5f, 1.25f), vec4<f32>(-0.6f, 0.46f, -0.9f, 1.1f), vec4<f32>(-0.9f, 0.22f, -0.7f, 1.2f), vec4<f32>(0.84f, 0.46f, -2.3f, 1.1f));
const table_1: array<vec2<f32>, 4> = array<vec2<f32>, 4>(vec2<f32>(-1.1f, 0.5f), vec2<f32>(-0.8f, 0.56f), vec2<f32>(-1.1f, 0.34f), vec2<f32>(1f, 0.6f));
const table_2: array<vec4<f32>, 10> = array<vec4<f32>, 10>(vec4<f32>(-0.17f, -0.02f, -0.145f, 0.095f), vec4<f32>(-0.145f, 0.095f, -0.245f, 0.17f), vec4<f32>(-0.245f, 0.17f, -0.215f, 0.275f), vec4<f32>(-0.215f, 0.275f, -0.295f, 0.39f), vec4<f32>(-0.245f, 0.17f, -0.4f, 0.165f), vec4<f32>(-0.4f, 0.165f, -0.49f, 0.235f), vec4<f32>(-0.49f, 0.235f, -0.66f, 0.205f), vec4<f32>(-0.145f, 0.095f, -0.055f, 0.15f), vec4<f32>(-0.055f, 0.15f, -0.02f, 0.265f), vec4<f32>(-0.4f, 0.165f, -0.485f, 0.085f));
const table_3: array<vec3<f32>, 9> = array<vec3<f32>, 9>(vec3<f32>(-0.297f, 0.395f, 0.018f), vec3<f32>(-0.21f, 0.29f, 0.012f), vec3<f32>(-0.018f, 0.268f, 0.018f), vec3<f32>(-0.055f, 0.155f, 0.011f), vec3<f32>(-0.665f, 0.202f, 0.018f), vec3<f32>(-0.56f, 0.228f, 0.013f), vec3<f32>(-0.49f, 0.08f, 0.016f), vec3<f32>(-0.335f, 0.175f, 0.013f), vec3<f32>(-0.25f, 0.34f, 0.01f));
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
@group(0) @binding(0)
var<storage> given: U;
var<private> psDens: f32;
var<private> psT: f32;
var<private> psA: f32;
var<private> psPx: f32;
var<private> psPen: f32;
var<private> psGust: f32;
var<private> psId: vec2<f32>;
var<private> psWood: vec2<f32>;
var<private> psSlant: vec2<f32>;
var<private> psLit: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e602 = (*p);
(*p) = fract((_e602 * vec2<f32>(105.354f, 406.228f)));
let _e605 = (*p);
let _e606 = (*p);
let _e609 = (*p);
(*p) = (_e609 + vec2(dot(_e605, (_e606 + vec2<f32>(47.04f, 47.04f)))));
let _e613 = (*p)[0u];
let _e615 = (*p)[1u];
return fract((_e613 * _e615));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e602 = (*c);
let _e610 = (*c)[2u];
let _e614 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e602.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e614)) * _e610);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e604 = (*c_1);
let _e609 = (*c_1);
let _e615 = (*c_1)[2u];
let _e617 = (*c_1)[1u];
let _e620 = mix(vec4<f32>(_e604.z, _e604.y, -1f, 0.6666667f), vec4<f32>(_e609.y, _e609.z, 0f, -0.33333334f), vec4(step(_e615, _e617)));
q = _e620;
let _e623 = (*c_1)[0u];
let _e628 = (*c_1)[0u];
let _e633 = q[0u];
let _e634 = (*c_1)[0u];
r = mix(vec4<f32>(_e620.x, _e620.y, _e620.w, _e623), vec4<f32>(_e628, _e620.y, _e620.z, _e620.x), vec4(step(_e633, _e634)));
let _e639 = r[0u];
let _e641 = r[3u];
let _e643 = r[1u];
let _e645 = (_e639 - min(_e641, _e643));
let _e647 = r[2u];
let _e648 = r[3u];
let _e649 = r[1u];
let _e656 = r[0u];
let _e659 = r[0u];
return vec3<f32>(abs((_e647 + ((_e648 - _e649) / ((6f * _e645) + 0.000001f)))), (_e645 / (_e656 + 0.000001f)), _e659);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5858_: bool;
let _e606 = given.uCalm;
let _e607 = (_e606 <= 0f);
phi_5858_ = _e607;
if _e607 {
let _e609 = given.uPull;
phi_5858_ = (_e609 <= 0f);
}
let _e612 = phi_5858_;
if _e612 {
let _e613 = (*c_2);
return _e613;
}
let _e614 = (*c_2);
param = _e614;
let _e615 = gradeToHsv_f((&param));
h = _e615;
let _e617 = given.uArcMid;
let _e619 = given.uArcWide;
let _e621 = h[0u];
let _e629 = h[1u];
let _e632 = h[2u];
param_1 = vec3<f32>(fract((_e617 + (_e619 * sin((6.2831855f * (_e621 - 0.32f)))))), (_e629 * 0.9f), _e632);
let _e634 = gradeToRgb_f((&param_1));
let _e635 = (*c_2);
let _e637 = given.uPull;
(*c_2) = mix(_e635, _e634, vec3(_e637));
let _e640 = (*c_2);
let _e642 = (*c_2);
(*c_2) = mix(_e642, vec3(dot(_e640, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e606));
let _e646 = min(_e606, 0.5f);
let _e647 = (*c_2);
return ((_e647 * (1f - (0.2f * _e646))) + vec3((0.024f * _e646)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e603 = (*turn);
let _e604 = (_e603 * 6.2831855f);
let _e605 = cos(_e604);
let _e606 = (*c_3);
let _e608 = (*c_3);
let _e613 = (*c_3);
return (((_e606 * _e605) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e608) * sin(_e604))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e613)) * (1f - _e605)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e602 = (*c_4);
return dot(_e602, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6132_: f32;
var phi_6133_: vec3<f32>;
var phi_6134_: f32;
let _e606 = (*c_5);
let _e610 = given.uTouch[0u];
(*c_5) = (min(_e606, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e610)));
let _e614 = (*c_5);
let _e617 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e614, vec3((1f + (select(1.1f, 0.7f, (_e617 < 0f)) * _e617)))), vec3<f32>(0f, 0f, 0f));
let _e625 = (*c_5);
param_2 = _e625;
let _e626 = worldLight_f((&param_2));
let _e629 = given.uTouch[3u];
phi_6132_ = _e626;
if (_e629 > 0f) {
let _e631 = (*c_5);
(*c_5) = max((_e631 + vec3((_e629 * (1f - (2f * min(_e626, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e639 = (*c_5);
param_3 = _e639;
let _e640 = worldLight_f((&param_3));
phi_6132_ = _e640;
}
let _e642 = phi_6132_;
let _e644 = given.uToned;
if (_e644 > 0f) {
let _e646 = clamp(_e642, 0f, 1f);
if (_e646 < 0.5f) {
let _e650 = given.uTones[0i];
let _e653 = given.uTones[1i];
phi_6133_ = mix(_e650, _e653, vec3(smoothstep(0f, 0.5f, _e646)));
} else {
let _e659 = given.uTones[1i];
let _e662 = given.uTones[2i];
phi_6133_ = mix(_e659, _e662, vec3(smoothstep(0.5f, 1f, _e646)));
}
let _e667 = phi_6133_;
let _e668 = (*c_5);
(*c_5) = mix(_e668, _e667, vec3(_e644));
}
let _e671 = (*c_5);
param_4 = _e671;
let _e672 = worldLight_f((&param_4));
let _e674 = (*c_5);
let _e677 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e672), _e674, vec3((1f + (select(1.2f, 1f, (_e677 < 0f)) * _e677)))), vec3<f32>(0f, 0f, 0f));
let _e687 = given.uMist[3u];
if (_e687 > 0f) {
let _e690 = (*p_1)[1u];
let _e692 = clamp((0.5f + _e690), 0f, 1f);
let _e694 = given.uMistFrom;
if (_e694 < 0f) {
phi_6134_ = mix(1f, (1f - _e692), -(_e694));
} else {
phi_6134_ = mix(1f, _e692, _e694);
}
let _e701 = phi_6134_;
let _e702 = (*c_5);
let _e704 = given.uMist;
(*c_5) = mix(_e702, _e704.xyz, vec3(clamp((_e687 * mix(1f, (1.4f * _e701), abs(_e694))), 0f, 1f)));
}
let _e713 = (*c_5);
let _e715 = given.uEdge;
let _e716 = (*p_1);
return (_e713 * (1f - (_e715 * smoothstep(0.3f, 1.05f, length((_e716 * vec2<f32>(0.8f, 1.1f)))))));
}
fn psS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e604 = (*x);
let _e605 = (*a);
let _e607 = (*b);
let _e608 = (*a);
(*x) = clamp(((_e604 - _e605) / (_e607 - _e608)), 0f, 1f);
let _e612 = (*x);
let _e613 = (*x);
let _e615 = (*x);
return ((_e612 * _e613) * (3f - (2f * _e615)));
}
fn psSheet_f(own: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e605 = (*own);
let _e609 = given.uKeys;
let _e611 = (*own);
param_5 = 0.45f;
param_6 = 0.9f;
param_7 = fract((_e611 * 7.3f));
let _e614 = psS_f((&param_5), (&param_6), (&param_7));
return ((0.97f + (0.04f * _e605)) * (1f + ((0.14f * _e609) * _e614)));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e602 = (*k);
(*k) = clamp(_e602, 0f, 4f);
let _e604 = (*k);
let _e606 = i32(floor(_e604));
let _e609 = given.uKind[_e606];
let _e614 = given.uKind[min((_e606 + 1i), 4i)];
let _e615 = (*k);
return mix(_e609, _e614, vec3(fract(_e615)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_424_: bool;
var phi_431_: bool;
var phi_438_: bool;
let _e603 = (*uv)[0u];
let _e604 = (_e603 < 0f);
phi_424_ = _e604;
if !(_e604) {
let _e606 = (*uv)[0u];
phi_424_ = (_e606 > 1f);
}
let _e609 = phi_424_;
phi_431_ = _e609;
if !(_e609) {
let _e612 = (*uv)[1u];
phi_431_ = (_e612 < 0f);
}
let _e615 = phi_431_;
phi_438_ = _e615;
if !(_e615) {
let _e618 = (*uv)[1u];
phi_438_ = (_e618 > 1f);
}
let _e621 = phi_438_;
if _e621 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e622 = (*uv);
let _e623 = textureSample(uMapT, uMapS, _e622);
return _e623;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e602 = (*a_1);
let _e603 = cos(_e602);
let _e604 = (*a_1);
let _e605 = sin(_e604);
return mat2x2<f32>(vec2<f32>(_e603, -(_e605)), vec2<f32>(_e605, _e603));
}
fn psDye_f(p_2: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, o: ptr<function, vec2<f32>>, own_1: ptr<function, f32>, hitAt: ptr<function, vec2<f32>>) -> vec4<f32> {
var mid: vec2<f32>;
var param_8: f32;
var at: vec2<f32>;
var m: vec4<f32>;
var param_9: vec2<f32>;
var k_1: vec3<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var phi_6071_: f32;
let _e616 = psId;
let _e618 = (*c_6);
let _e620 = (*o);
mid = (((_e616 + vec2<f32>(0.5f, 0.5f)) * _e618) + _e620);
let _e624 = given.uOwn[2i];
if (_e624 > 0f) {
param_8 = (-0.7853982f * _e624);
let _e627 = rot_f((&param_8));
let _e628 = mid;
mid = (_e627 * _e628);
}
let _e632 = given.uOwn[1i];
if (_e632 < 0f) {
let _e635 = mid[1u];
let _e637 = (*p_2)[1u];
mid[1u] = mix(_e635, _e637, clamp((-1.7f * _e632), 0f, 1f));
}
let _e641 = mid;
let _e642 = (*p_2);
at = mix(_e641, _e642, vec2<f32>(0.3f, 0.3f));
let _e644 = (*p_2);
let _e645 = (*hitAt);
let _e647 = ((_e644 - _e645) * vec2<f32>(5f, 6.25f));
let _e649 = at[0u];
let _e654 = at[1u];
param_9 = vec2<f32>(clamp(((_e649 * 0.5681818f) + 0.5f), 0f, 1f), clamp((0.5f - (_e654 * 1.1111112f)), 0f, 1f));
let _e659 = piece_f((&param_9));
m = _e659;
let _e660 = _e659.xyz;
let _e662 = m[3u];
let _e665 = (_e660 / vec3((_e662 + 0.02f)));
k_1 = _e665;
let _e667 = k_1[0u];
let _e669 = k_1[1u];
let _e671 = k_1[2u];
k_1 = sqrt(max((_e665 / vec3((max(_e667, max(_e669, _e671)) + 0.02f))), vec3<f32>(0f, 0f, 0f)));
let _e679 = m[3u];
let _e683 = given.uEnergy;
param_10 = 0.3f;
param_11 = 0.75f;
let _e687 = (*own_1);
param_12 = _e687;
let _e688 = psS_f((&param_10), (&param_11), (&param_12));
let _e691 = ((clamp((_e679 * 1.5f), 0f, 1f) * (0.3f + (0.2f * _e683))) * (0.14f + (1.1f * _e688)));
let _e693 = given.uHits;
let _e698 = ((0.55f * _e693) * exp(-(dot(_e647, _e647))));
let _e701 = given.uOwn[5i];
phi_6071_ = _e691;
if (_e701 > 0f) {
let _e703 = (*own_1);
param_13 = floor((fract((_e703 * 17.3f)) * 4f));
let _e708 = kindColour_f((&param_13));
let _e709 = (*own_1);
let _e715 = k_1;
let _e716 = m[3u];
let _e720 = m[3u];
k_1 = mix(_e715, mix((_e708 * (0.85f + (0.5f * fract((_e709 * 53.7f))))), (_e660 / vec3((_e716 + 0.02f))), vec3((0.5f * clamp((_e720 * 1.4f), 0f, 1f)))), vec3(_e701));
let _e728 = m[3u];
phi_6071_ = mix(_e691, (1f + (0.2f * clamp(_e728, 0f, 1f))), _e701);
}
let _e734 = phi_6071_;
let _e737 = given.uKind[4i];
let _e741 = given.uKind[4i][0u];
let _e745 = given.uKind[4i][1u];
let _e749 = given.uKind[4i][2u];
let _e756 = k_1;
let _e761 = mix(_e756, sqrt((_e737 / vec3((max(_e741, max(_e745, _e749)) + 0.02f)))), vec3((_e698 / ((_e698 + _e734) + 0.01f))));
return vec4<f32>(_e761.x, _e761.y, _e761.z, (_e734 + _e698));
}
fn psOwn_f() -> f32 {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var phi_6070_: f32;
let _e603 = psId;
param_14 = (_e603 + vec2<f32>(5f, 5f));
let _e605 = hash21_f((&param_14));
let _e608 = given.uOwn[1i];
phi_6070_ = _e605;
if (_e608 < 0f) {
let _e611 = psId[0u];
param_15 = vec2<f32>((_e611 + 5f), 5f);
let _e614 = hash21_f((&param_15));
phi_6070_ = mix(_e605, _e614, clamp((-1.7f * _e608), 0f, 1f));
}
let _e619 = phi_6070_;
return _e619;
}
fn psStrip_f(y: ptr<function, f32>, w: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
let _e610 = (*s);
let _e612 = (*y);
let _e613 = (*w);
param_16 = -(_e610);
let _e615 = (*s);
param_17 = _e615;
param_18 = (_e612 + _e613);
let _e616 = psS_f((&param_16), (&param_17), (&param_18));
let _e617 = (*s);
let _e619 = (*y);
let _e620 = (*w);
param_19 = -(_e617);
let _e622 = (*s);
param_20 = _e622;
param_21 = (_e619 - _e620);
let _e623 = psS_f((&param_19), (&param_20), (&param_21));
return (_e616 - _e623);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e607 = (*p_3);
let _e608 = floor(_e607);
let _e609 = (*p_3);
let _e610 = fract(_e609);
f = ((_e610 * _e610) * (vec2<f32>(3f, 3f) - (_e610 * 2f)));
param_22 = _e608;
let _e615 = hash21_f((&param_22));
param_23 = (_e608 + vec2<f32>(1f, 0f));
let _e617 = hash21_f((&param_23));
let _e619 = f[0u];
param_24 = (_e608 + vec2<f32>(0f, 1f));
let _e622 = hash21_f((&param_24));
param_25 = (_e608 + vec2<f32>(1f, 1f));
let _e624 = hash21_f((&param_25));
let _e625 = f[0u];
let _e628 = f[1u];
return mix(mix(_e615, _e617, _e619), mix(_e622, _e624, _e625), _e628);
}
fn psPaper_f(p_4: ptr<function, vec2<f32>>, much: ptr<function, f32>) -> f32 {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var q_1: vec2<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var phi_6069_: vec2<f32>;
var phi_6068_: f32;
var phi_6067_: i32;
var local: f32;
var local_1: vec2<f32>;
var local_2: f32;
let _e614 = (*p_4)[0u];
let _e617 = (*p_4)[1u];
let _e620 = (*p_4)[1u];
let _e622 = (*p_4)[0u];
param_26 = ((vec2<f32>(((0.83f * _e614) + (0.56f * _e617)), ((0.83f * _e620) - (0.56f * _e622))) * 11f) + vec2<f32>(3f, 3f));
let _e628 = noise_f((&param_26));
let _e630 = (*p_4)[0u];
let _e632 = (*p_4)[1u];
let _e635 = (*p_4)[1u];
let _e637 = (*p_4)[0u];
param_27 = (vec2<f32>(((0.62f * _e630) + (0.78f * _e632)), ((0.62f * _e635) - (0.78f * _e637))) * 47f);
let _e642 = noise_f((&param_27));
let _e645 = (*p_4);
phi_6069_ = _e645;
phi_6068_ = 0f;
phi_6067_ = 0i;
loop {
let _e647 = phi_6069_;
let _e649 = phi_6068_;
let _e651 = phi_6067_;
local = _e649;
if (_e651 < 4i) {
let _e653 = f32(_e651);
let _e654 = (mat2x2<f32>(vec2<f32>(0.2385f, 0.9711f), vec2<f32>(-0.9711f, 0.2385f)) * _e647);
let _e661 = (((_e654 * vec2<f32>(5f, 13f)) * (1f + (0.16f * _e653))) + vec2((7.3f * _e653)));
let _e662 = floor(_e661);
q_1 = (_e661 - (_e662 + vec2<f32>(0.5f, 0.5f)));
param_28 = (_e662 + vec2((_e653 * 3.7f)));
let _e668 = hash21_f((&param_28));
let _e670 = fract((_e668 * 41.3f));
let _e672 = q_1[0u];
let _e673 = (_e670 - 0.5f);
let _e675 = (_e672 + (0.2f * _e673));
let _e693 = q_1[1u];
q_1[1u] = (_e693 + ((((_e668 - 0.5f) * 0.3f) + (((_e673 * 3.4f) * _e675) * _e675)) + ((((fract((_e668 * 93.1f)) - 0.5f) * 0.3f) * _e675) * (1f + ((9f * _e675) * _e675)))));
param_29 = ((0.4f * _e670) + 0.0001f);
param_30 = (0.1f * _e670);
param_31 = abs(_e675);
let _e699 = psS_f((&param_29), (&param_30), (&param_31));
let _e700 = q_1[1u];
let _e706 = psPx;
param_32 = (_e700 * 0.07692308f);
param_33 = (0.0003f + (((0.0009f * _e670) * _e668) * _e668));
param_34 = (0.0007f + _e706);
let _e708 = psStrip_f((&param_32), (&param_33), (&param_34));
local_1 = _e654;
local_2 = (_e649 + ((_e699 * _e708) * (0.3f + (0.7f * _e668))));
continue;
} else {
break;
}
continuing {
let _e731 = local_1;
phi_6069_ = _e731;
let _e734 = local_2;
phi_6068_ = _e734;
phi_6067_ = (_e651 + 1i);
}
}
let _e717 = (*much);
let _e722 = local;
let _e724 = (*much);
return ((1f + (((((_e628 * 0.65f) + (_e642 * 0.35f)) - 0.5f) * 0.15f) * (1f + _e717))) - ((_e722 * 0.28f) * (0.3f + (0.7f * _e724))));
}
fn psEll_f(p_5: ptr<function, vec2<f32>>, r_1: ptr<function, vec2<f32>>) -> f32 {
let _e603 = (*p_5);
let _e604 = (*r_1);
let _e609 = (*r_1)[0u];
let _e611 = (*r_1)[1u];
return ((length((_e603 / _e604)) - 1f) * min(_e609, _e611));
}
fn psLay_f(cover: ptr<function, f32>, h_1: ptr<function, f32>, dens: ptr<function, f32>) {
let _e604 = psDens;
let _e605 = (*cover);
(*cover) = (_e605 * _e604);
let _e607 = (*cover);
let _e608 = (*dens);
let _e611 = psT;
psT = (_e611 * (1f - (_e607 * _e608)));
let _e613 = (*cover);
let _e614 = (*dens);
let _e617 = (*h_1);
let _e619 = (*h_1);
let _e625 = psA;
psA = (_e625 * (1f - (((_e613 * _e614) * 0.62f) / (1f + ((18f * _e617) * (1f + _e619))))));
return;
}
fn psSoft_f(h_2: ptr<function, f32>) -> f32 {
let _e602 = psPx;
let _e603 = psPen;
let _e604 = (*h_2);
return (_e602 + (_e603 * _e604));
}
fn psTwig_f(p_6: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, bow: ptr<function, f32>, w0_: ptr<function, f32>, h_3: ptr<function, f32>, dens_1: ptr<function, f32>) {
var ab: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
let _e616 = (*b_1);
let _e617 = (*a_2);
let _e618 = (_e616 - _e617);
ab = _e618;
let _e620 = ab[1u];
let _e623 = ab[0u];
let _e625 = dot(_e618, _e618);
let _e626 = (*p_6);
let _e627 = (*a_2);
let _e631 = clamp((dot((_e626 - _e627), _e618) / _e625), 0f, 1f);
let _e632 = (*h_3);
param_35 = _e632;
let _e633 = psSoft_f((&param_35));
let _e634 = (*p_6);
let _e635 = (*a_2);
let _e637 = (_e618 * _e631);
let _e639 = (*p_6);
let _e640 = (*a_2);
let _e644 = (*bow);
let _e646 = (*bow);
let _e648 = (*w0_);
let _e650 = (*w0_);
if (dot(((_e634 - _e635) - _e637), ((_e639 - _e640) - _e637)) > (2f * (((_e625 * _e644) * _e646) + ((_e633 + _e648) * (_e633 + _e650))))) {
return;
}
let _e656 = (*p_6);
let _e657 = (*a_2);
let _e660 = (*bow);
let _e668 = (*w0_);
let _e669 = (*w0_);
param_36 = length((((_e656 - _e657) - _e637) - ((((vec2<f32>(-(_e620), _e623) * _e660) * 4f) * _e631) * (1f - _e631))));
param_37 = mix(_e668, (_e669 * 0.4f), _e631);
param_38 = _e633;
let _e672 = psStrip_f((&param_36), (&param_37), (&param_38));
param_39 = _e672;
let _e673 = (*h_3);
param_40 = _e673;
let _e674 = (*dens_1);
param_41 = _e674;
psLay_f((&param_39), (&param_40), (&param_41));
return;
}
fn psWind_f(at_1: ptr<function, vec2<f32>>, far: ptr<function, f32>) -> vec2<f32> {
var w_1: vec2<f32>;
let _e605 = given.uTime;
let _e608 = (*at_1)[0u];
let _e612 = (*at_1)[1u];
let _e615 = (*far);
w_1 = sin(((((vec2<f32>(0.83f, 0.61f) * _e605) + (vec2<f32>(2.3f, 1.7f) * _e608)) + (vec2<f32>(1.4f, 3.1f) * _e612)) + vec2(_e615)));
let _e619 = psGust;
let _e621 = w_1[0u];
let _e623 = w_1[1u];
let _e627 = w_1[1u];
return (vec2<f32>((_e621 * (0.7f + (0.3f * _e623))), (0.45f * _e627)) * _e619);
}
fn psJug_f(u: ptr<function, f32>) -> f32 {
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
let _e608 = (*u);
let _e610 = ((_e608 - 0.36f) * 2.5f);
param_42 = 0.85f;
param_43 = 1f;
let _e614 = (*u);
param_44 = _e614;
let _e615 = psS_f((&param_42), (&param_43), (&param_44));
let _e617 = (0.017f + (0.009f * _e615));
param_45 = 0.12f;
param_46 = 0f;
let _e622 = (*u);
param_47 = _e622;
let _e623 = psS_f((&param_45), (&param_46), (&param_47));
return sqrt((((0.0064f * pow(max((1f - (_e610 * _e610)), 0f), 1.35f)) + (_e617 * _e617)) + (0.0009f * _e623)));
}
fn psBehind_f(p_7: ptr<function, vec2<f32>>) -> f32 {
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
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var phi_6074_: i32;
var phi_6072_: i32;
let _e623 = given.uOwn[6i];
if (_e623 > 0f) {
phi_6074_ = 0i;
loop {
let _e626 = phi_6074_;
if (_e626 < 3i) {
let _e628 = f32(_e626);
let _e630 = (*p_7)[0u];
let _e637 = psSlant[0u];
let _e640 = (((_e630 * (1.1f + (0.5f * _e628))) + (2.7f * _e628)) + (_e637 * (3f - _e628)));
let _e659 = (*p_7)[1u];
param_48 = 0.012f;
param_49 = -0.012f;
param_50 = (_e659 - ((((-0.06f - (0.12f * _e628)) + (0.1f * sin(((_e640 * 1.9f) + 0.8f)))) + (0.07f * sin(((_e640 * 4.3f) + (2f * _e628))))) + (0.018f * sin((_e640 * 11f)))));
let _e661 = psS_f((&param_48), (&param_49), (&param_50));
param_51 = _e661;
param_52 = (0.6f - (0.2f * _e628));
param_53 = (_e623 * (0.34f + (0.18f * _e628)));
psLay_f((&param_51), (&param_52), (&param_53));
continue;
} else {
break;
}
continuing {
phi_6074_ = (_e626 + 1i);
}
}
let _e668 = (*p_7);
let _e670 = psSlant;
param_54 = 0.205f;
param_55 = 0.195f;
param_56 = length(((_e668 - vec2<f32>(-0.2f, 0.13f)) + (_e670 * 0.6f)));
let _e674 = psS_f((&param_54), (&param_55), (&param_56));
return (_e623 * _e674);
}
if (_e623 < 0f) {
phi_6072_ = 0i;
loop {
let _e678 = phi_6072_;
if (_e678 < 3i) {
let _e680 = f32(_e678);
let _e682 = (0.04f + (0.2f * _e680));
let _e684 = (0.23f - (0.03f * _e680));
let _e685 = (*p_7);
let _e686 = psSlant;
let _e690 = given.uTime;
let _e694 = (*p_7)[1u];
param_57 = (0.3f - (0.35f * _e680));
let _e710 = rot_f((&param_57));
let _e713 = ((_e710 * ((_e685 + (_e686 * _e682)) + vec2<f32>(((0.03f * sin((((_e690 * 0.31f) + _e680) + (_e694 * 3f)))) + (_e690 * (0.008f + (0.004f * _e680)))), (_e690 * (0.045f + (0.012f * _e680)))))) / vec2(_e684));
let _e714 = floor(_e713);
param_58 = (_e714 + vec2((17f * _e680)));
let _e718 = hash21_f((&param_58));
let _e720 = fract((_e718 * 57.3f));
if (_e718 > 0.75f) {
continue;
}
param_59 = ((6.2831855f * _e720) + ((((_e720 - 0.5f) * 2f) * _e690) * 0.6f));
let _e737 = rot_f((&param_59));
param_60 = _e682;
let _e739 = psSoft_f((&param_60));
param_61 = _e739;
param_62 = -(_e739);
param_63 = (length(((_e737 * ((((_e713 - _e714) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e720, fract((_e718 * 91.7f))) - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * _e684)) * vec2<f32>(1f, 1.6f))) - (0.013f + (0.011f * fract((_e720 * 31f)))));
let _e748 = psS_f((&param_61), (&param_62), (&param_63));
param_64 = _e748;
param_65 = _e682;
param_66 = (_e623 * -0.8f);
psLay_f((&param_64), (&param_65), (&param_66));
continue;
} else {
break;
}
continuing {
phi_6072_ = (_e678 + 1i);
}
}
}
return 0f;
}
fn hash22_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_67: vec2<f32>;
var param_68: vec2<f32>;
let _e604 = (*p_8);
param_67 = _e604;
let _e605 = hash21_f((&param_67));
let _e606 = (*p_8);
param_68 = ((_e606 + vec2(_e605)) + vec2<f32>(17.3f, 17.3f));
let _e610 = hash21_f((&param_68));
return vec2<f32>(_e605, _e610);
}
fn psLattice_f(p_9: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, o_1: ptr<function, vec2<f32>>, thin: ptr<function, f32>, thick: ptr<function, f32>, per: ptr<function, f32>) {
var param_69: f32;
var best: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var k_2: vec2<f32>;
var d: vec2<f32>;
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
var phi_6058_: vec2<f32>;
var phi_6054_: vec2<f32>;
var phi_6051_: i32;
var phi_6065_: vec2<f32>;
var phi_6061_: vec2<f32>;
var phi_6055_: f32;
var phi_6052_: i32;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
var local_5: vec2<f32>;
var phi_6064_: f32;
var local_6: vec2<f32>;
var local_7: f32;
var local_8: f32;
var phi_6050_: f32;
var local_9: vec2<f32>;
var local_10: vec2<f32>;
var local_11: f32;
let _e633 = given.uOwn[2i];
if (_e633 > 0f) {
param_69 = (0.7853982f * _e633);
let _e636 = rot_f((&param_69));
let _e637 = (*p_9);
(*p_9) = (_e636 * _e637);
let _e639 = (*thick);
let _e640 = (*thin);
(*thick) = mix(_e639, (_e640 * 1.5f), _e633);
}
let _e643 = (*p_9);
let _e644 = (*o_1);
let _e646 = (*c_7);
psId = floor(((_e643 - _e644) / _e646));
let _e651 = given.uOwn[0i];
let _e654 = (*thin);
(*thin) = (_e654 * exp2((-0.5f * _e651)));
let _e658 = (*thick);
(*thick) = (_e658 * exp2((-0.3f * _e651)));
if (_e633 < 0f) {
let _e661 = (*p_9);
let _e662 = (*o_1);
let _e664 = (*c_7);
let _e665 = ((_e661 - _e662) / _e664);
let _e666 = psId;
best = vec2<f32>(9f, 9f);
phi_6058_ = vec2<f32>(0f, 0f);
phi_6054_ = _e666;
phi_6051_ = 0i;
loop {
let _e669 = phi_6058_;
let _e671 = phi_6054_;
let _e673 = phi_6051_;
local_3 = _e671;
local_4 = _e669;
local_5 = _e669;
local_6 = _e671;
if (_e673 < 9i) {
let _e675 = psId;
let _e689 = (_e675 + vec2<f32>(f32(((_e673 - (i32(floor((f32(_e673) / f32(3i)))) * 3i)) - 1i)), f32(((_e673 / 3i) - 1i))));
param_70 = (_e689 + vec2<f32>(3f, 3f));
let _e693 = hash22_f((&param_70));
let _e698 = (*c_7);
let _e699 = ((((_e689 + vec2<f32>(0.5f, 0.5f)) + ((_e693 - vec2<f32>(0.5f, 0.5f)) * (_e633 * -0.8f))) - _e665) * _e698);
let _e700 = dot(_e699, _e699);
let _e702 = best[0u];
phi_6065_ = _e669;
phi_6061_ = _e671;
if (_e700 < _e702) {
best[0u] = _e700;
phi_6065_ = _e699;
phi_6061_ = _e689;
}
let _e705 = phi_6065_;
let _e707 = phi_6061_;
local_9 = _e705;
local_10 = _e707;
continue;
} else {
break;
}
continuing {
let _e885 = local_9;
phi_6058_ = _e885;
let _e888 = local_10;
phi_6054_ = _e888;
phi_6051_ = (_e673 + 1i);
}
}
phi_6055_ = 9f;
phi_6052_ = 0i;
loop {
let _e710 = phi_6055_;
let _e712 = phi_6052_;
local_7 = _e710;
local_8 = _e710;
if (_e712 < 25i) {
let _e728 = local_3;
let _e729 = (_e728 + vec2<f32>(f32(((_e712 - (i32(floor((f32(_e712) / f32(5i)))) * 5i)) - 2i)), f32(((_e712 / 5i) - 2i))));
param_71 = (_e729 + vec2<f32>(3f, 3f));
let _e733 = hash22_f((&param_71));
let _e738 = (*c_7);
let _e739 = ((((_e729 + vec2<f32>(0.5f, 0.5f)) + ((_e733 - vec2<f32>(0.5f, 0.5f)) * (_e633 * -0.8f))) - _e665) * _e738);
let _e741 = local_4;
let _e742 = (_e739 - _e741);
let _e743 = dot(_e742, _e742);
phi_6064_ = _e710;
if (_e743 > 0.000001f) {
let _e746 = local_5;
phi_6064_ = min(_e710, (dot(((_e746 + _e739) * 0.5f), _e742) * inverseSqrt(_e743)));
}
let _e754 = phi_6064_;
local_11 = _e754;
continue;
} else {
break;
}
continuing {
let _e894 = local_11;
phi_6055_ = _e894;
phi_6052_ = (_e712 + 1i);
}
}
let _e757 = local_6;
psId = _e757;
let _e758 = psPx;
let _e760 = (*thin);
let _e762 = local_7;
let _e764 = psPx;
param_72 = _e764;
param_73 = -(_e758);
param_74 = (_e762 - _e760);
let _e765 = psS_f((&param_72), (&param_73), (&param_74));
let _e766 = psPx;
let _e768 = (*thin);
let _e771 = local_8;
let _e773 = psPx;
param_75 = _e773;
param_76 = -(_e766);
param_77 = (_e771 - (_e768 * 2.2f));
let _e774 = psS_f((&param_75), (&param_76), (&param_77));
psWood = vec2<f32>(_e774, ((_e774 * (1f - _e765)) * 0.6f));
return;
}
let _e779 = (*p_9);
let _e780 = (*o_1);
let _e782 = (*c_7);
let _e785 = floor((((_e779 - _e780) / _e782) + vec2<f32>(0.5f, 0.5f)));
k_2 = _e785;
let _e786 = (*p_9);
let _e787 = (*o_1);
let _e789 = (*c_7);
d = ((_e786 - _e787) - (_e785 * _e789));
let _e793 = k_2[0u];
let _e794 = (_e793 + 0.5f);
let _e795 = (*per);
let _e804 = (*thin);
let _e805 = (*thick);
let _e806 = mix(_e804, _e805, (1f - step(0.5f, abs(((_e794 - (floor((_e794 / _e795)) * _e795)) - 0.5f)))));
let _e807 = (*thin);
let _e810 = given.uOwn[1i];
phi_6050_ = _e807;
if (_e810 < 0f) {
let _e812 = (*thin);
let _e813 = psPx;
phi_6050_ = mix(_e812, ((-2f * _e813) - 0.001f), (_e810 * _e810));
}
let _e819 = phi_6050_;
let _e820 = psPx;
let _e823 = d[0u];
let _e826 = psPx;
param_78 = _e826;
param_79 = -(_e820);
param_80 = (abs(_e823) - _e806);
let _e827 = psS_f((&param_78), (&param_79), (&param_80));
let _e828 = psPx;
let _e831 = d[1u];
let _e834 = psPx;
param_81 = _e834;
param_82 = -(_e828);
param_83 = (abs(_e831) - _e819);
let _e835 = psS_f((&param_81), (&param_82), (&param_83));
let _e837 = (*p_9)[0u];
let _e840 = clamp((_e837 * -0.012f), -0.008f, 0.008f);
let _e842 = (*p_9)[1u];
let _e848 = (clamp((_e842 * -0.014f), -0.006f, 0.006f) * (1f + min(_e810, 0f)));
let _e849 = psPx;
let _e851 = d[0u];
let _e859 = psPx;
param_84 = _e859;
param_85 = -(_e849);
param_86 = ((abs((_e851 - (_e840 * 0.5f))) - _e806) - (abs(_e840) * 0.5f));
let _e860 = psS_f((&param_84), (&param_85), (&param_86));
let _e861 = psPx;
let _e863 = d[1u];
let _e871 = psPx;
param_87 = _e871;
param_88 = -(_e861);
param_89 = ((abs((_e863 - (_e848 * 0.5f))) - _e819) - (abs(_e848) * 0.5f));
let _e872 = psS_f((&param_87), (&param_88), (&param_89));
psWood = vec2<f32>(max(_e860, _e872), (max((_e860 * (1f - _e827)), (_e872 * (1f - _e835))) * (1f - max(_e827, _e835))));
return;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e602 = (*light);
(*light) = max(_e602, vec3<f32>(0f, 0f, 0f));
let _e604 = (*light);
let _e605 = (*light);
let _e609 = (*light);
(*light) = ((_e604 * (vec3<f32>(1f, 1f, 1f) + (_e605 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e609));
let _e612 = (*light);
return pow(_e612, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn psSpray_f(p_10: ptr<function, vec2<f32>>, at_2: ptr<function, vec2<f32>>, ax: ptr<function, f32>, sc: ptr<function, f32>, fat: ptr<function, f32>, h_4: ptr<function, f32>, dens_2: ptr<function, f32>, seed: ptr<function, f32>, n: ptr<function, i32>) {
var way: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var o_2: vec2<f32>;
var v: vec2<f32>;
var d_1: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var phi_6033_: i32;
var phi_6034_: f32;
var phi_6035_: f32;
var phi_6037_: f32;
var phi_1007_: bool;
var phi_1015_: bool;
var phi_6040_: f32;
var phi_6041_: f32;
let _e628 = (*ax);
let _e630 = (*ax);
let _e632 = vec2<f32>(cos(_e628), sin(_e630));
way = _e632;
let _e633 = (*p_10);
let _e634 = (*at_2);
let _e635 = (_e633 - _e634);
let _e637 = (*sc);
let _e639 = (_e635 - ((_e632 * 0.08f) * _e637));
let _e640 = (*h_4);
param_90 = _e640;
let _e641 = psSoft_f((&param_90));
let _e642 = (*sc);
let _e644 = ((0.2f * _e642) + _e641);
if (dot(_e639, _e639) > (_e644 * _e644)) {
return;
}
let _e649 = (*sc);
let _e655 = (*sc);
let _e657 = (*sc);
param_91 = length((_e635 - (_e632 * clamp(dot(_e635, _e632), 0f, (0.1f * _e649)))));
param_92 = ((0.0016f * _e655) * _e657);
param_93 = _e641;
let _e659 = psStrip_f((&param_91), (&param_92), (&param_93));
param_94 = _e659;
let _e660 = (*h_4);
param_95 = _e660;
let _e661 = (*dens_2);
param_96 = _e661;
psLay_f((&param_94), (&param_95), (&param_96));
let _e662 = psGust;
let _e666 = given.uHigh;
let _e670 = given.uTime;
let _e672 = (*seed);
phi_6033_ = 0i;
loop {
let _e678 = phi_6033_;
let _e679 = (*n);
if (_e678 < _e679) {
let _e681 = (*seed);
let _e683 = f32(_e678);
let _e686 = fract(((_e681 * 0.7549f) + (_e683 * 0.5698f)));
let _e688 = fract((_e686 * 37.7f));
let _e690 = fract((_e686 * 91.3f));
let _e691 = (*n);
let _e694 = (_e683 / f32((_e691 - 1i)));
if (_e694 > 0.99f) {
phi_6034_ = 0.15f;
} else {
phi_6034_ = ((f32((_e678 & 1i)) * 2f) - 1f);
}
let _e701 = phi_6034_;
let _e702 = (*sc);
let _e707 = (_e702 * ((0.085f + (0.06f * _e688)) + (0.035f * _e694)));
let _e710 = given.uOwn[3i];
phi_6037_ = _e707;
if (_e710 != 0f) {
if (_e710 > 0f) {
phi_6035_ = (1f - (0.12f * _e710));
} else {
phi_6035_ = (1f - (0.25f * _e710));
}
let _e718 = phi_6035_;
phi_6037_ = (_e707 * _e718);
}
let _e721 = phi_6037_;
let _e723 = (*sc);
let _e726 = (_e635 - (((_e632 * 0.1f) * _e723) * _e694));
o_2 = _e726;
if (dot(_e726, _e726) > ((1.7f * _e721) * _e721)) {
continue;
}
let _e742 = way[1u];
let _e745 = way[0u];
let _e749 = ((_e632 + (vec2<f32>(-(_e742), _e745) * (((_e701 * (1.5f - (0.9f * _e694))) + ((_e686 - 0.5f) * 1.1f)) + dot((sin(((vec2<f32>(0.83f, 1.17f) * _e670) + (vec2<f32>(1f, 1.7f) * _e672))) * ((0.06f + (_e662 * 8f)) + (0.16f * _e666))), (vec2<f32>(_e688, _e690) - vec2<f32>(0.5f, 0.5f)))))) - vec2<f32>(0f, 0.4f));
let _e753 = (_e749 * inverseSqrt((dot(_e749, _e749) + 0.0001f)));
v = _e753;
let _e756 = v[0u];
let _e758 = o_2[1u];
let _e761 = v[1u];
let _e763 = o_2[0u];
d_1 = (vec2<f32>(dot(_e753, _e726), ((_e756 * _e758) - (_e761 * _e763))) / vec2(_e721));
let _e770 = d_1[0u];
let _e771 = (_e770 < -0.3f);
phi_1007_ = _e771;
if !(_e771) {
let _e773 = d_1[0u];
phi_1007_ = (_e773 > 1.3f);
}
let _e776 = phi_1007_;
phi_1015_ = _e776;
if !(_e776) {
let _e779 = d_1[1u];
phi_1015_ = (abs(_e779) > 0.5f);
}
let _e783 = phi_1015_;
if _e783 {
continue;
}
let _e784 = (*h_4);
let _e788 = (_e784 * (0.15f + ((1.5f * _e690) * _e690)));
let _e789 = d_1[0u];
param_97 = (_e788 * mix(1.5f, 0.6f, clamp(_e789, 0f, 1f)));
let _e793 = psSoft_f((&param_97));
let _e794 = (_e793 / _e721);
let _e797 = v[0u];
let _e799 = d_1[0u];
let _e801 = d_1[0u];
let _e804 = d_1[1u];
d_1[1u] = (_e804 + ((((0.14f + (0.12f * _e690)) * _e797) * _e799) * _e801));
let _e806 = d_1[0u];
let _e811 = clamp(((_e806 + _e794) / (1f + (2f * _e794))), 0f, 1f);
let _e812 = (*fat);
let _e816 = (1f - _e811);
let _e820 = ((((_e812 * 2.6f) * sqrt(_e811)) * _e816) * (1.15f - (0.4f * _e811)));
phi_6040_ = _e820;
if (_e710 > 0f) {
phi_6040_ = mix(_e820, ((0.4f * sqrt((_e811 * _e816))) * (1.12f - (0.35f * _e811))), _e710);
}
let _e830 = phi_6040_;
phi_6041_ = _e830;
if (_e710 < 0f) {
phi_6041_ = (_e830 * (1f + (0.68f * _e710)));
}
let _e836 = phi_6041_;
let _e837 = d_1[1u];
param_98 = _e837;
param_99 = _e836;
param_100 = _e794;
let _e838 = psStrip_f((&param_98), (&param_99), (&param_100));
param_101 = _e838;
param_102 = _e788;
let _e839 = (*dens_2);
param_103 = _e839;
psLay_f((&param_101), (&param_102), (&param_103));
continue;
} else {
break;
}
continuing {
phi_6033_ = (_e678 + 1i);
}
}
return;
}
fn psOutside_f(p_11: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>) -> vec3<f32> {
var mv: vec2<f32>;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: i32;
var mv_1: vec2<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: i32;
var param_140: vec3<f32>;
var phi_6099_: i32;
var phi_6100_: i32;
psT = 1f;
let _e649 = given.uOwn[4i];
psDens = (1f + min(_e649, 0f));
phi_6099_ = 0i;
loop {
let _e653 = phi_6099_;
let _e655 = (*p_11)[0u];
if ((abs(_e655) > 0.3f) && (_e653 < 4i)) {
let _e661 = table_0[_e653];
param_104 = _e661.xy;
param_105 = 0f;
let _e663 = psWind_f((&param_104), (&param_105));
mv = _e663;
let _e665 = table_0[_e653];
let _e667 = (_e665.xy + _e663);
let _e669 = table_1[_e653];
let _e672 = (*p_11);
param_106 = _e672;
param_107 = (_e669 + (_e663 * 0.4f));
param_108 = _e667;
param_109 = 0.06f;
param_110 = 0.004f;
param_111 = 0.02f;
param_112 = 1f;
psTwig_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112));
let _e675 = table_0[_e653][2u];
let _e677 = mv[0u];
let _e683 = (*p_11);
param_113 = _e683;
param_114 = _e667;
param_115 = (_e675 + (_e677 * 3f));
let _e686 = table_0[_e653][3u];
param_116 = _e686;
param_117 = 0.064f;
param_118 = 0.02f;
param_119 = 1f;
param_120 = (50f + (f32(_e653) * 2.7f));
param_121 = 7i;
psSpray_f((&param_113), (&param_114), (&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120), (&param_121));
continue;
} else {
break;
}
continuing {
phi_6099_ = (_e653 + 1i);
}
}
phi_6100_ = 0i;
loop {
let _e689 = phi_6100_;
if ((_e649 > 0f) && (_e689 < 8i)) {
let _e693 = f32(_e689);
let _e694 = (0.24f * _e693);
let _e695 = (-0.86f + _e694);
let _e703 = (((0.5f * fract(((_e693 * 0.618f) + 0.1f))) - 0.36f) + (0.5f * abs(_e695)));
let _e704 = vec2<f32>(_e695, _e703);
param_122 = _e704;
param_123 = 0f;
let _e705 = psWind_f((&param_122), (&param_123));
mv_1 = _e705;
let _e706 = (_e704 + _e705);
let _e712 = (*p_11);
param_124 = _e712;
param_125 = (vec2<f32>((_e694 + -0.98f), (_e703 + 0.2f)) + (_e705 * 0.4f));
param_126 = _e706;
param_127 = 0.05f;
param_128 = 0.004f;
param_129 = 0.02f;
param_130 = _e649;
psTwig_f((&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129), (&param_130));
let _e718 = mv_1[0u];
let _e723 = (*p_11);
param_131 = _e723;
param_132 = _e706;
param_133 = ((-0.6f - (1.9f * fract((_e693 * 0.382f)))) + (_e718 * 3f));
param_134 = 1.15f;
param_135 = 0.064f;
param_136 = 0.02f;
param_137 = _e649;
param_138 = (70f + (2.7f * _e693));
param_139 = 6i;
psSpray_f((&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139));
continue;
} else {
break;
}
continuing {
phi_6100_ = (_e689 + 1i);
}
}
let _e725 = (*col);
let _e726 = psT;
param_140 = mix(vec3<f32>(0.0015f, 0.0025f, 0.003f), _e725, vec3(_e726));
let _e729 = screenOf_f((&param_140));
let _e730 = psLit;
return (_e729 * _e730);
}
fn fbm_f(p_12: ptr<function, vec2<f32>>) -> f32 {
var param_141: vec2<f32>;
var param_142: f32;
var phi_6032_: f32;
var phi_6031_: f32;
var phi_6030_: i32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
phi_6032_ = 0.5f;
phi_6031_ = 0f;
phi_6030_ = 0i;
loop {
let _e605 = phi_6032_;
let _e607 = phi_6031_;
let _e609 = phi_6030_;
local_12 = _e607;
if (_e609 < 5i) {
let _e611 = (*p_12);
param_141 = _e611;
let _e612 = noise_f((&param_141));
param_142 = 0.5f;
let _e615 = rot_f((&param_142));
let _e616 = (*p_12);
(*p_12) = (((_e615 * _e616) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_13 = (_e605 * 0.5f);
local_14 = (_e607 + (_e605 * _e612));
continue;
} else {
break;
}
continuing {
let _e626 = local_13;
phi_6032_ = _e626;
let _e629 = local_14;
phi_6031_ = _e629;
phi_6030_ = (_e609 + 1i);
}
}
let _e623 = local_12;
return _e623;
}
fn psWall_f(p_13: ptr<function, vec2<f32>>, d_2: ptr<function, f32>, glow: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
let _e614 = given.uKind[2i];
let _e616 = (*p_13);
param_143 = (_e616 * 9f);
let _e618 = fbm_f((&param_143));
let _e621 = (*p_13);
param_144 = (_e621 * 130f);
let _e623 = noise_f((&param_144));
let _e627 = (*glow);
let _e629 = (*d_2);
param_145 = 0.022f;
param_146 = 0.018f;
let _e636 = (*d_2);
param_147 = _e636;
let _e637 = psS_f((&param_145), (&param_146), (&param_147));
let _e638 = (*glow);
let _e639 = (*d_2);
param_148 = 0.05f;
param_149 = 0.02f;
let _e649 = (*d_2);
param_150 = _e649;
let _e650 = psS_f((&param_148), (&param_149), (&param_150));
return (mix(((mix(vec3<f32>(0.34f, 0.31f, 0.28f), _e614, vec3<f32>(0.8f, 0.8f, 0.8f)) * ((0.78f + (0.3f * _e618)) + (0.1f * _e623))) * (vec3<f32>(0.34f, 0.34f, 0.34f) + ((_e627 * 0.7f) * exp((_e629 * -2.4f))))), (vec3<f32>(0.06f, 0.045f, 0.035f) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e638 * (0.6f + (14f * max((0.012f - _e639), 0f)))))), vec3(_e637)) * (1f - ((0.4f * _e650) * (1f - _e637))));
}
fn psRim_f(p_14: ptr<function, vec2<f32>>) -> f32 {
let _e602 = (*p_14);
let _e607 = given.uOwn[1i];
return (length((_e602 - vec2<f32>(0.02f, 0.02f))) - mix(1.5f, 0.425f, (_e607 * (2f - _e607))));
}
fn psNight_f(p_15: ptr<function, vec2<f32>>) -> vec3<f32> {
var org: vec2<f32>;
var lampAt: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: vec2<f32>;
var param_156: vec3<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: vec3<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var q_2: vec2<f32>;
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
var param_189: f32;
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
var pb: vec2<f32>;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: vec2<f32>;
var param_212: vec2<f32>;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var d_3: vec2<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var w_2: vec2<f32>;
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
var m_1: vec2<f32>;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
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
var mq: vec2<f32>;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: vec2<f32>;
var param_296: f32;
var dye: vec4<f32>;
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: vec2<f32>;
var param_300: f32;
var param_301: vec2<f32>;
var param_302: f32;
var param_303: vec2<f32>;
var param_304: vec3<f32>;
var phi_6101_: f32;
var phi_4231_: bool;
var phi_6102_: f32;
var phi_6104_: f32;
var phi_6108_: f32;
var phi_6107_: f32;
var phi_4483_: bool;
var phi_6110_: i32;
var phi_6128_: f32;
var phi_6111_: i32;
var phi_6125_: f32;
var phi_4730_: bool;
var phi_6113_: f32;
var phi_6112_: i32;
var local_15: f32;
var phi_6121_: f32;
var phi_6115_: f32;
var phi_6116_: vec3<f32>;
var phi_6122_: vec3<f32>;
var phi_6124_: vec3<f32>;
var local_16: f32;
var local_17: f32;
let _e771 = given.uOwn[0i];
let _e774 = (vec2<f32>(0.134f, 0.2105f) * exp2((-1.25f * _e771)));
org = vec2<f32>(-0.464f, -0.4f);
let _e776 = given.uTime;
let _e781 = vec2<f32>((0.29f + (0.012f * sin((_e776 * 0.05f)))), -0.07f);
lampAt = _e781;
let _e783 = given.uLevel;
let _e787 = given.uMic;
let _e791 = given.uCue;
let _e794 = (((0.6f + (0.4f * _e783)) + (0.15f * _e787)) * (1f - (0.15f * _e791)));
let _e796 = (*p_15)[1u];
let _e798 = org[1u];
let _e800 = ((_e796 - _e798) + 0.004f);
let _e803 = given.uOwn[1i];
phi_6101_ = _e800;
if (_e803 > 0f) {
let _e805 = (*p_15);
param_151 = _e805;
let _e806 = psRim_f((&param_151));
let _e807 = (*p_15);
let _e808 = (_e807 - _e781);
if (_e806 > 0f) {
let _e817 = (*p_15);
param_152 = _e817;
param_153 = _e806;
param_154 = (((vec3<f32>(1f, 0.72f, 0.5f) * _e794) * 0.5f) / vec3((1f + (3f * dot(_e808, _e808)))));
let _e818 = psWall_f((&param_152), (&param_153), (&param_154));
let _e820 = (*p_15);
param_155 = _e820;
param_156 = (_e818 * 0.42f);
let _e821 = psOutside_f((&param_155), (&param_156));
return _e821;
}
phi_6101_ = max(_e800, ((0.4f * _e803) - 0.1f));
}
let _e826 = phi_6101_;
if (_e826 < 0f) {
let _e829 = (*p_15)[0u];
let _e831 = (*p_15)[1u];
param_157 = vec2<f32>((_e829 * 3f), (_e831 * 90f));
let _e834 = noise_f((&param_157));
let _e835 = (*p_15)[0u];
let _e837 = lampAt[0u];
let _e838 = (_e835 - _e837);
let _e839 = (*p_15)[0u];
param_158 = 0f;
param_159 = 0.004f;
param_160 = (abs((fract(((_e839 * 3.2258065f) + 0.2f)) - 0.5f)) * 0.31f);
let _e846 = psS_f((&param_158), (&param_159), (&param_160));
param_161 = -0.02f;
param_162 = -0.032f;
param_163 = _e826;
let _e858 = psS_f((&param_161), (&param_162), (&param_163));
param_164 = (vec3<f32>(0.002f, 0.0018f, 0.002f) + ((((((vec3<f32>(0.9f, 0.4f, 0.12f) * _e794) * 0.16f) * exp((((_e826 * 14f) + 0.42f) - ((5f * _e838) * _e838)))) * (0.5f + _e834)) * _e858) * (0.4f + (0.6f * _e846))));
let _e864 = screenOf_f((&param_164));
return _e864;
}
let _e865 = (*p_15);
param_165 = _e865;
param_166 = _e774;
param_167 = vec2<f32>(-0.464f, -0.4f);
param_168 = 0.0032f;
param_169 = 0.014f;
param_170 = 4f;
psLattice_f((&param_165), (&param_166), (&param_167), (&param_168), (&param_169), (&param_170));
let _e867 = psWood[0u];
let _e868 = (_e867 > 0.99f);
phi_4231_ = _e868;
if _e868 {
let _e870 = psWood[1u];
phi_4231_ = (_e870 < 0.01f);
}
let _e873 = phi_4231_;
if _e873 {
let _e874 = (*p_15);
param_171 = _e874;
param_172 = vec3<f32>(0.004f, 0.003f, 0.0025f);
let _e875 = psOutside_f((&param_171), (&param_172));
return _e875;
}
let _e876 = (*p_15);
param_173 = _e876;
let _e877 = psBehind_f((&param_173));
let _e880 = given.uOwn[4i];
psDens = (1f + min(_e880, 0f));
let _e884 = given.uPad;
let _e888 = given.uSpace;
let _e890 = ((0.5f - (0.4f * _e884)) + (0.15f * _e888));
param_174 = _e890;
let _e891 = psSoft_f((&param_174));
let _e893 = psSlant[0u];
let _e895 = vec2<f32>((0.25f * _e893), 0f);
let _e896 = (*p_15);
q_2 = ((_e896 - vec2<f32>(-0.17f, -0.292f)) - _e895);
let _e900 = q_2[0u];
if (abs(_e900) < 0.2f) {
let _e905 = given.uOwn[3i];
phi_6108_ = 0.31f;
phi_6107_ = 1.15f;
if (_e905 != 0f) {
let _e907 = (_e905 > 0f);
if _e907 {
phi_6102_ = (1f - (0.45f * _e905));
} else {
phi_6102_ = (1f - (0.12f * _e905));
}
let _e913 = phi_6102_;
if _e907 {
phi_6104_ = (1f + (0.6f * _e905));
} else {
phi_6104_ = (1f + (0.5f * _e905));
}
let _e920 = phi_6104_;
phi_6108_ = (0.31f * _e913);
phi_6107_ = (1.15f * _e920);
}
let _e923 = phi_6108_;
let _e925 = phi_6107_;
let _e927 = q_2[1u];
param_175 = clamp((_e927 / _e923), 0f, 1f);
let _e930 = psJug_f((&param_175));
let _e932 = q_2[0u];
param_176 = _e932;
param_177 = (_e925 * _e930);
param_178 = _e891;
let _e933 = psStrip_f((&param_176), (&param_177), (&param_178));
let _e934 = -(_e891);
param_179 = _e934;
param_180 = _e891;
let _e935 = q_2[1u];
param_181 = _e935;
let _e936 = psS_f((&param_179), (&param_180), (&param_181));
let _e938 = q_2[1u];
param_182 = _e891;
param_183 = _e934;
param_184 = (_e938 - _e923);
let _e940 = psS_f((&param_182), (&param_183), (&param_184));
param_185 = ((_e933 * _e936) * _e940);
param_186 = _e890;
param_187 = (0.66f + (0.3f * _e884));
psLay_f((&param_185), (&param_186), (&param_187));
}
let _e944 = (*p_15)[1u];
param_188 = (_e944 + 0.304f);
param_189 = 0.012f;
param_190 = _e891;
let _e947 = psStrip_f((&param_188), (&param_189), (&param_190));
let _e949 = (*p_15)[0u];
param_191 = (_e949 - 0.18f);
param_192 = 0.62f;
param_193 = _e891;
let _e951 = psStrip_f((&param_191), (&param_192), (&param_193));
param_194 = (_e947 * _e951);
param_195 = _e890;
param_196 = 0.85f;
psLay_f((&param_194), (&param_195), (&param_196));
let _e953 = (*p_15)[0u];
param_197 = (abs((_e953 - 0.18f)) - 0.55f);
param_198 = 0.012f;
param_199 = _e891;
let _e957 = psStrip_f((&param_197), (&param_198), (&param_199));
let _e959 = (*p_15)[1u];
param_200 = _e891;
param_201 = -(_e891);
param_202 = (_e959 - -0.292f);
let _e961 = psS_f((&param_200), (&param_201), (&param_202));
param_203 = (_e957 * _e961);
param_204 = _e890;
param_205 = 0.8f;
psLay_f((&param_203), (&param_204), (&param_205));
let _e964 = given.uPhrase;
let _e968 = ((0.4f - (0.36f * _e964)) + (0.1f * _e888));
let _e970 = (0.5f + (0.48f * _e964));
let _e971 = (*p_15);
pb = (_e971 - _e895);
let _e974 = given.uHits;
let _e976 = (1f - _e974);
param_206 = vec2<f32>(0f, 0f);
param_207 = 0f;
let _e979 = psWind_f((&param_206), (&param_207));
param_208 = -0.05f;
param_209 = -0.6f;
let _e983 = (*p_15)[0u];
param_210 = _e983;
let _e984 = psS_f((&param_208), (&param_209), (&param_210));
let _e987 = pb[1u];
pb[1u] = (_e987 + (((0.012f * ((4f * _e974) * _e976)) + (0.3f * _e979.y)) * _e984));
let _e989 = (*p_15)[0u];
let _e990 = (_e989 < 0.12f);
phi_4483_ = _e990;
if _e990 {
let _e991 = (*p_15)[1u];
phi_4483_ = (_e991 > -0.12f);
}
let _e994 = phi_4483_;
phi_6110_ = 0i;
loop {
let _e996 = phi_6110_;
if (_e994 && (_e996 < 10i)) {
if (_e996 < 2i) {
phi_6128_ = (0.011f - (0.002f * f32(_e996)));
} else {
phi_6128_ = 0.006f;
}
let _e1008 = phi_6128_;
let _e1009 = pb;
param_211 = _e1009;
let _e1011 = table_2[_e996];
param_212 = _e1011.xy;
let _e1014 = table_2[_e996];
param_213 = _e1014.zw;
param_214 = (0.05f - (0.1f * f32((_e996 & 1i))));
param_215 = _e1008;
param_216 = _e968;
param_217 = _e970;
psTwig_f((&param_211), (&param_212), (&param_213), (&param_214), (&param_215), (&param_216), (&param_217));
continue;
} else {
break;
}
continuing {
phi_6110_ = (_e996 + 1i);
}
}
phi_6111_ = 0i;
loop {
let _e1018 = phi_6111_;
if (_e994 && (_e1018 < 9i)) {
let _e1021 = pb;
let _e1023 = table_3[_e1018];
let _e1025 = (_e1021 - _e1023.xy);
d_3 = _e1025;
let _e1026 = dot(_e1025, _e1025);
if (_e1026 > 0.012f) {
continue;
}
if (_e1026 > 0.0000001f) {
let _e1030 = d_3[1u];
let _e1032 = d_3[0u];
phi_6125_ = cos(((5f * atan2(_e1030, _e1032)) + f32(_e1018)));
} else {
phi_6125_ = 0f;
}
let _e1039 = phi_6125_;
param_218 = _e968;
let _e1040 = psSoft_f((&param_218));
let _e1047 = table_3[_e1018][2u];
param_219 = _e1040;
param_220 = -(_e1040);
param_221 = (sqrt(_e1026) - (((0.75f + (0.6f * _e964)) * _e1047) * (1f + (0.14f * _e1039))));
let _e1053 = psS_f((&param_219), (&param_220), (&param_221));
param_222 = _e1053;
param_223 = _e968;
param_224 = (_e970 * 0.85f);
psLay_f((&param_222), (&param_223), (&param_224));
continue;
} else {
break;
}
continuing {
phi_6111_ = (_e1018 + 1i);
}
}
let _e1056 = (*p_15);
w_2 = ((_e1056 - vec2<f32>(0.5f, -0.292f)) - _e895);
param_225 = 0.2f;
let _e1059 = psSoft_f((&param_225));
let _e1061 = w_2[1u];
let _e1068 = w_2[0u];
param_226 = _e1068;
param_227 = (0.02f + (0.045f * sqrt(clamp((_e1061 * 16.666668f), 0f, 1f))));
param_228 = _e1059;
let _e1069 = psStrip_f((&param_226), (&param_227), (&param_228));
let _e1070 = -(_e1059);
param_229 = _e1070;
param_230 = _e1059;
let _e1071 = w_2[1u];
param_231 = _e1071;
let _e1072 = psS_f((&param_229), (&param_230), (&param_231));
let _e1074 = w_2[1u];
param_232 = _e1059;
param_233 = _e1070;
param_234 = (_e1074 - 0.06f);
let _e1076 = psS_f((&param_232), (&param_233), (&param_234));
param_235 = ((_e1069 * _e1072) * _e1076);
param_236 = 0.2f;
param_237 = 0.85f;
psLay_f((&param_235), (&param_236), (&param_237));
let _e1078 = w_2[1u];
let _e1079 = (_e1078 - 0.06f);
let _e1082 = ((_e1079 > 0f) && (_e1079 < 0.5f));
phi_4730_ = _e1082;
if _e1082 {
let _e1083 = w_2[0u];
phi_4730_ = (abs(_e1083) < 0.22f);
}
let _e1087 = phi_4730_;
phi_6121_ = 0f;
if _e1087 {
phi_6113_ = 0f;
phi_6112_ = 0i;
loop {
let _e1089 = phi_6113_;
let _e1091 = phi_6112_;
local_15 = _e1089;
local_17 = _e1089;
if (_e1091 < 2i) {
let _e1095 = ((f32(_e1091) * 2f) - 1f);
let _e1117 = w_2[0u];
let _e1119 = ((_e1117 - (((0.02f * _e1095) + ((0.012f + (0.1f * _e1079)) * sin((((_e1079 * 11f) - (_e776 * 0.55f)) + (_e1095 * 1.1f))))) + ((0.04f * _e1079) * sin((((_e1079 * 23f) - (_e776 * 0.8f)) + _e1095))))) / (0.012f + (0.055f * _e1079)));
param_238 = 0f;
param_239 = 0.05f;
param_240 = _e1079;
let _e1123 = psS_f((&param_238), (&param_239), (&param_240));
param_241 = 0.5f;
param_242 = 0.1f;
param_243 = _e1079;
let _e1125 = psS_f((&param_241), (&param_242), (&param_243));
local_16 = (_e1089 + (((exp((-(_e1119) * _e1119)) * _e1123) * _e1125) * 0.65f));
continue;
} else {
break;
}
continuing {
let _e1389 = local_16;
phi_6113_ = _e1389;
phi_6112_ = (_e1091 + 1i);
}
}
let _e1131 = local_15;
let _e1134 = given.uTexture;
param_244 = min(_e1131, 1f);
param_245 = 0.5f;
param_246 = (0.26f + (0.4f * _e1134));
psLay_f((&param_244), (&param_245), (&param_246));
let _e1394 = local_17;
phi_6121_ = _e1394;
}
let _e1138 = phi_6121_;
psDens = 1f;
let _e1139 = (1f - _e791);
if (_e791 > 0.004f) {
let _e1141 = (*p_15);
m_1 = ((_e1141 - vec2<f32>((0.8f - (0.9f * _e1139)), 0f)) * vec2<f32>(0.7692308f, 0.7692308f));
let _e1148 = m_1[1u];
let _e1151 = m_1[0u];
m_1[0u] = (_e1151 + (0.09f * _e1148));
let _e1153 = m_1[1u];
param_247 = (_e1153 + 0.1f);
param_248 = 0.03f;
param_249 = 0.06f;
let _e1155 = psStrip_f((&param_247), (&param_248), (&param_249));
param_250 = 0.14f;
param_251 = 0.06f;
let _e1158 = m_1[1u];
param_252 = _e1158;
let _e1159 = psS_f((&param_250), (&param_251), (&param_252));
let _e1163 = m_1[0u];
param_253 = _e1163;
param_254 = (0.026f + ((0.047f - (0.012f * _e1155)) * sqrt(_e1159)));
param_255 = 0.03f;
let _e1164 = psStrip_f((&param_253), (&param_254), (&param_255));
let _e1165 = m_1[1u];
param_256 = 0.03f;
param_257 = -0.03f;
param_258 = (_e1165 - 0.17f);
let _e1167 = psS_f((&param_256), (&param_257), (&param_258));
let _e1169 = m_1;
param_259 = (_e1169 - vec2<f32>(-0.004f, 0.17f));
param_260 = vec2<f32>(0.038f, 0.048f);
let _e1171 = psEll_f((&param_259), (&param_260));
param_261 = 0.028f;
param_262 = -0.026f;
param_263 = _e1171;
let _e1172 = psS_f((&param_261), (&param_262), (&param_263));
param_264 = 0f;
param_265 = 0.35f;
param_266 = _e791;
let _e1174 = psS_f((&param_264), (&param_265), (&param_266));
param_267 = 0f;
param_268 = 0.12f;
param_269 = _e1139;
let _e1176 = psS_f((&param_267), (&param_268), (&param_269));
param_270 = ((max((_e1164 * _e1167), _e1172) * _e1174) * _e1176);
param_271 = 0.5f;
param_272 = 0.8f;
psLay_f((&param_270), (&param_271), (&param_272));
}
param_273 = 0.6f;
let _e1178 = rot_f((&param_273));
let _e1179 = (*p_15);
mq = ((_e1178 * ((_e1179 - vec2<f32>(0.15f, 0.13f)) - (vec2<f32>(0.06f, 0.05f) * _e976))) * vec2<f32>(0.6666667f, 0.6666667f));
let _e1186 = mq[0u];
mq[0u] = abs(_e1186);
let _e1188 = mq;
if (dot(_e1188, _e1188) < 0.01f) {
let _e1192 = (0.01f + (0.3f * _e976));
param_274 = _e1192;
let _e1193 = psSoft_f((&param_274));
param_275 = 0.55f;
let _e1194 = rot_f((&param_275));
let _e1195 = mq;
param_276 = (_e1194 * (_e1195 - vec2<f32>(0.018f, 0.004f)));
param_277 = vec2<f32>(0.021f, 0.0095f);
let _e1198 = psEll_f((&param_276), (&param_277));
param_278 = -0.5f;
let _e1199 = rot_f((&param_278));
let _e1200 = mq;
param_279 = (_e1199 * (_e1200 - vec2<f32>(0.012f, -0.011f)));
param_280 = vec2<f32>(0.013f, 0.008f);
let _e1203 = psEll_f((&param_279), (&param_280));
let _e1205 = mq;
param_281 = _e1205;
param_282 = vec2<f32>(0.0035f, 0.015f);
let _e1206 = psEll_f((&param_281), (&param_282));
param_283 = _e1193;
param_284 = -(_e1193);
param_285 = min(min(_e1198, _e1203), _e1206);
let _e1209 = psS_f((&param_283), (&param_284), (&param_285));
param_286 = 0f;
param_287 = 0.5f;
param_288 = _e974;
let _e1210 = psS_f((&param_286), (&param_287), (&param_288));
param_289 = (_e1209 * _e1210);
param_290 = _e1192;
param_291 = 0.9f;
psLay_f((&param_289), (&param_290), (&param_291));
}
let _e1212 = (*p_15);
let _e1214 = ((_e1212 - _e781) * vec2<f32>(1f, 1.1f));
let _e1215 = dot(_e1214, _e1214);
let _e1223 = (_e794 * ((1.35f / (1f + (34f * _e1215))) + (0.27f * exp((-4.2f * _e1215)))));
let _e1224 = psT;
let _e1225 = (0.945f * _e1224);
let _e1226 = (0.055f + _e1225);
let _e1229 = given.uOwn[6i];
phi_6115_ = _e1223;
if (_e1229 > 0f) {
phi_6115_ = (mix(_e1223, (0.42f * _e794), (0.75f * _e1229)) + (0.95f * _e877));
}
let _e1237 = phi_6115_;
let _e1238 = (_e1237 * _e1226);
let _e1239 = (*p_15);
let _e1240 = (_e1239 - vec2<f32>(-0.66f, -0.3f));
let _e1247 = vec3<f32>((1.75f * _e1238), ((0.84f * _e1238) * sqrt(_e1238)), ((0.36f * _e1238) * _e1238));
let _e1250 = given.uOwn[5i];
let _e1251 = (_e1250 < 0f);
phi_6116_ = _e1247;
if _e1251 {
let _e1254 = given.uKind[1i];
let _e1257 = given.uKind[3i];
let _e1261 = mix(_e1254, _e1257, vec3(clamp((_e1238 * 0.8f), 0f, 1f)));
let _e1268 = given.uKind[0i];
phi_6116_ = mix(_e1247, (((_e1261 * _e1261) * ((1.5f * _e1238) + 0.02f)) + (((_e1268 * _e1268) * 0.12f) * (0.945f - _e1225))), vec3(-(_e1250)));
}
let _e1278 = phi_6116_;
let _e1281 = given.uKind[0i];
let _e1286 = given.uDrone;
let _e1292 = psT;
let _e1299 = given.uTexture;
param_292 = 0.015f;
param_293 = 0.12f;
param_294 = _e1215;
let _e1303 = psS_f((&param_292), (&param_293), (&param_294));
let _e1306 = (((_e1278 + ((((mix(vec3<f32>(0.6f, 0.15f, 0.04f), (_e1281 * _e1281), vec3<f32>(0.2f, 0.2f, 0.2f)) * 0.3f) * _e1286) * exp((-5f * dot(_e1240, _e1240)))) * (0.3f + (0.7f * _e1292)))) + vec3<f32>(0.012f, 0.006f, 0.006f)) * (1f + ((_e1138 * (0.7f + (1.2f * _e1299))) * _e1303)));
let _e1309 = (*p_15);
param_295 = _e1309;
param_296 = (0.2f + (0.5f * _e1299));
let _e1310 = psPaper_f((&param_295), (&param_296));
let _e1311 = psOwn_f();
let _e1312 = (*p_15);
param_297 = _e1312;
param_298 = _e774;
param_299 = vec2<f32>(-0.464f, -0.4f);
param_300 = _e1311;
param_301 = vec2<f32>(0.15f, 0.13f);
let _e1313 = psDye_f((&param_297), (&param_298), (&param_299), (&param_300), (&param_301));
dye = _e1313;
let _e1314 = dot(_e1306, vec3<f32>(0.4f, 0.45f, 0.15f));
let _e1315 = _e1313.xyz;
let _e1316 = (_e1315 * _e1315);
let _e1320 = psT;
let _e1325 = dye[3u];
let _e1329 = mix(_e1306, (((_e1316 * _e1315) * vec3<f32>(1.15f, 0.95f, 0.75f)) * ((1.4f * _e1314) + (0.022f * _e1320))), vec3(clamp((_e1325 * 1.45f), 0f, 1f)));
phi_6122_ = _e1329;
if (_e1250 > 0f) {
phi_6122_ = mix(_e1329, (_e1316 * ((1.5f * _e1314) + 0.02f)), vec3(_e1250));
}
let _e1337 = phi_6122_;
let _e1339 = (*p_15);
let _e1341 = (*p_15);
let _e1343 = dot((_e1339 - vec2<f32>(0.15f, 0.13f)), (_e1341 - vec2<f32>(0.15f, 0.13f)));
param_302 = _e1311;
let _e1351 = psSheet_f((&param_302));
let _e1353 = ((_e1337 + (((vec3<f32>(0.5f, 0.3f, 0.15f) * _e974) * exp((_e1343 * -40f))) * _e1226)) * ((_e1310 * _e1310) * _e1351));
let _e1355 = (vec3<f32>(0.0025f, 0.002f, 0.002f) + (_e1353 * 0.015f));
phi_6124_ = _e1355;
if _e1251 {
let _e1359 = given.uKind[2i];
phi_6124_ = (_e1355 + (((_e1359 * -(_e1250)) * _e1359) * 0.12f));
}
let _e1365 = phi_6124_;
let _e1366 = psWood[0u];
let _e1368 = psWood[1u];
let _e1373 = (*p_15);
param_303 = _e1373;
param_304 = mix(_e1353, _e1365, vec3(max((_e1366 - _e1368), 0f)));
let _e1374 = psOutside_f((&param_303), (&param_304));
return _e1374;
}
fn smin_f(a_3: ptr<function, f32>, b_2: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e604 = (*b_2);
let _e605 = (*a_3);
let _e608 = (*k_3);
let _e611 = clamp((0.5f + ((0.5f * (_e604 - _e605)) / _e608)), 0f, 1f);
let _e612 = (*b_2);
let _e613 = (*a_3);
let _e615 = (*k_3);
return (mix(_e612, _e613, _e611) - ((_e615 * _e611) * (1f - _e611)));
}
fn psBird_f(p_16: ptr<function, vec2<f32>>, leaving: ptr<function, f32>) -> f32 {
var param_305: f32;
var param_306: vec2<f32>;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: vec2<f32>;
var param_312: vec2<f32>;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: vec2<f32>;
var param_318: vec2<f32>;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: vec2<f32>;
var param_324: vec2<f32>;
var param_325: f32;
var param_326: f32;
var param_327: f32;
param_305 = 0.35f;
let _e626 = rot_f((&param_305));
let _e627 = (*p_16);
(*p_16) = (_e626 * _e627);
let _e629 = (*p_16);
param_306 = (_e629 - vec2<f32>(0f, 0.004f));
param_307 = vec2<f32>(0.026f, 0.0155f);
let _e631 = psEll_f((&param_306), (&param_307));
let _e632 = (*p_16);
param_308 = _e631;
param_309 = (length((_e632 - vec2<f32>(-0.023f, 0.014f))) - 0.0105f);
param_310 = 0.008f;
let _e636 = smin_f((&param_308), (&param_309), (&param_310));
let _e637 = (*p_16);
param_311 = (_e637 - vec2<f32>(-0.037f, 0.013f));
param_312 = vec2<f32>(0.007f, 0.0026f);
let _e639 = psEll_f((&param_311), (&param_312));
param_313 = _e636;
param_314 = _e639;
param_315 = 0.003f;
let _e640 = smin_f((&param_313), (&param_314), (&param_315));
param_316 = 0.12f;
let _e641 = rot_f((&param_316));
let _e642 = (*p_16);
param_317 = (_e641 * (_e642 - vec2<f32>(0.041f, -0.001f)));
param_318 = vec2<f32>(0.026f, 0.0042f);
let _e645 = psEll_f((&param_317), (&param_318));
param_319 = _e640;
param_320 = _e645;
param_321 = 0.008f;
let _e646 = smin_f((&param_319), (&param_320), (&param_321));
param_322 = -0.5f;
let _e647 = rot_f((&param_322));
let _e648 = (*p_16);
let _e649 = (*leaving);
let _e654 = (*leaving);
param_323 = (_e647 * (_e648 - vec2<f32>(0.012f, (0.016f * _e649))));
param_324 = vec2<f32>((0.016f + (0.03f * _e654)), 0.006f);
let _e658 = psEll_f((&param_323), (&param_324));
param_325 = _e646;
param_326 = _e658;
param_327 = 0.006f;
let _e659 = smin_f((&param_325), (&param_326), (&param_327));
return _e659;
}
fn psNear_f(p_17: ptr<function, vec2<f32>>, root: ptr<function, vec2<f32>>, t: ptr<function, vec4<f32>>, h_5: ptr<function, f32>, dens_3: ptr<function, f32>, bow_1: ptr<function, f32>, seed_1: ptr<function, f32>) {
var span: vec2<f32>;
var mv_2: vec2<f32>;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: vec2<f32>;
var param_338: vec2<f32>;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: i32;
let _e628 = (*p_17);
let _e629 = (*root);
let _e630 = (*t);
let _e634 = (_e628 - ((_e629 + _e630.xy) * 0.5f));
let _e635 = (*t);
let _e637 = (*root);
span = (abs((_e635.xy - _e637)) * 0.5f);
let _e642 = span[0u];
let _e644 = span[1u];
let _e647 = (*t)[3u];
let _e649 = ((_e642 + _e644) + (0.26f * _e647));
if (dot(_e634, _e634) > (_e649 * _e649)) {
return;
}
let _e653 = (*t);
param_328 = _e653.xy;
param_329 = 0f;
let _e655 = psWind_f((&param_328), (&param_329));
mv_2 = _e655;
let _e656 = (*root);
let _e659 = (*t);
let _e662 = (*p_17);
param_330 = _e662;
param_331 = (_e656 + (_e655 * 0.4f));
param_332 = (_e659.xy + _e655);
let _e663 = (*bow_1);
param_333 = _e663;
param_334 = 0.003f;
let _e664 = (*h_5);
param_335 = _e664;
let _e665 = (*dens_3);
param_336 = _e665;
psTwig_f((&param_330), (&param_331), (&param_332), (&param_333), (&param_334), (&param_335), (&param_336));
let _e666 = (*t);
let _e670 = (*t)[2u];
let _e672 = mv_2[0u];
let _e675 = (*p_17);
param_337 = _e675;
param_338 = (_e666.xy + _e655);
param_339 = (_e670 + (_e672 * 3f));
let _e676 = (*t)[3u];
param_340 = _e676;
param_341 = 0.066f;
let _e677 = (*h_5);
param_342 = _e677;
let _e678 = (*dens_3);
param_343 = _e678;
let _e679 = (*seed_1);
param_344 = _e679;
param_345 = 6i;
psSpray_f((&param_337), (&param_338), (&param_339), (&param_340), (&param_341), (&param_342), (&param_343), (&param_344), (&param_345));
return;
}
fn psFar_f(p_18: ptr<function, vec2<f32>>, t_1: ptr<function, vec4<f32>>, h_6: ptr<function, f32>, dens_4: ptr<function, f32>, seed_2: ptr<function, f32>) {
var param_346: vec2<f32>;
var param_347: f32;
var param_348: vec2<f32>;
var param_349: vec2<f32>;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: i32;
let _e617 = (*p_18);
let _e618 = (*t_1);
let _e621 = (*p_18);
let _e622 = (*t_1);
let _e627 = (*t_1)[3u];
let _e629 = (*t_1)[3u];
if (dot((_e617 - _e618.xy), (_e621 - _e622.xy)) > ((0.12f * _e627) * _e629)) {
return;
}
let _e632 = (*p_18);
let _e633 = (*t_1);
param_346 = _e633.xy;
param_347 = 1f;
let _e635 = psWind_f((&param_346), (&param_347));
param_348 = (_e632 - (_e635 * 1.5f));
let _e638 = (*t_1);
param_349 = _e638.xy;
let _e641 = (*t_1)[2u];
param_350 = _e641;
let _e642 = (*t_1)[3u];
param_351 = _e642;
param_352 = 0.072f;
let _e643 = (*h_6);
param_353 = _e643;
let _e644 = (*dens_4);
param_354 = _e644;
let _e645 = (*seed_2);
param_355 = _e645;
param_356 = 6i;
psSpray_f((&param_348), (&param_349), (&param_350), (&param_351), (&param_352), (&param_353), (&param_354), (&param_355), (&param_356));
return;
}
fn psStalk_f(p_19: ptr<function, vec2<f32>>, x0_: ptr<function, f32>, lean: ptr<function, f32>, w_3: ptr<function, f32>, first: ptr<function, f32>, gap: ptr<function, f32>, h_7: ptr<function, f32>, dens_5: ptr<function, f32>) {
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
let _e616 = (*h_7);
param_357 = _e616;
let _e617 = psSoft_f((&param_357));
let _e619 = (*p_19)[0u];
let _e620 = (*x0_);
let _e622 = (*lean);
let _e624 = (*p_19)[1u];
let _e626 = ((_e619 - _e620) - (_e622 * _e624));
let _e629 = given.uOwn[3i];
let _e632 = (*w_3);
(*w_3) = (_e632 * exp2((0.9f * _e629)));
let _e635 = (*w_3);
if (abs(_e626) > (((_e635 * 1.5f) + _e617) + 0.02f)) {
return;
}
let _e640 = (*p_19)[1u];
let _e642 = (*x0_);
let _e648 = (*p_19)[1u];
let _e649 = (*first);
let _e651 = (*gap);
let _e657 = (*gap);
let _e658 = (abs((fract((((_e648 - _e649) / _e651) + 0.5f)) - 0.5f)) * _e657);
let _e660 = (-(_e658) * _e658);
let _e666 = (*w_3);
param_358 = (_e626 - (0.02f * sin(((_e640 * 2f) + (_e642 * 9f)))));
param_359 = (_e666 * (1f + (0.2f * exp((_e660 / (0.00006f + ((0.3f * _e617) * _e617)))))));
param_360 = _e617;
let _e670 = psStrip_f((&param_358), (&param_359), (&param_360));
let _e674 = exp((_e660 / (0.000006f + (_e617 * _e617))));
param_361 = (_e670 * (1f - ((_e674 * 0.002f) / (0.004f + _e617))));
let _e681 = (*h_7);
param_362 = _e681;
let _e682 = (*dens_5);
param_363 = _e682;
psLay_f((&param_361), (&param_362), (&param_363));
return;
}
fn psDay_f(p_20: ptr<function, vec2<f32>>) -> vec3<f32> {
var org_1: vec2<f32>;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: vec2<f32>;
var param_371: vec2<f32>;
var param_372: f32;
var param_373: vec3<f32>;
var param_374: vec2<f32>;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: vec2<f32>;
var param_379: vec2<f32>;
var param_380: vec2<f32>;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: vec2<f32>;
var param_385: vec2<f32>;
var param_386: vec2<f32>;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: vec2<f32>;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: vec2<f32>;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: vec2<f32>;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: vec2<f32>;
var param_419: vec4<f32>;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: vec2<f32>;
var param_424: vec4<f32>;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: vec2<f32>;
var param_429: vec4<f32>;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: vec2<f32>;
var param_434: vec4<f32>;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: vec2<f32>;
var param_439: vec4<f32>;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: vec2<f32>;
var param_444: vec4<f32>;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: vec2<f32>;
var param_449: f32;
var param_450: vec2<f32>;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: vec2<f32>;
var param_459: f32;
var param_460: vec2<f32>;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var param_464: f32;
var param_465: f32;
var param_466: f32;
var param_467: f32;
var param_468: vec2<f32>;
var param_469: vec2<f32>;
var param_470: vec4<f32>;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: vec2<f32>;
var param_476: vec2<f32>;
var param_477: vec4<f32>;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: vec2<f32>;
var param_483: vec2<f32>;
var param_484: vec4<f32>;
var param_485: f32;
var param_486: f32;
var param_487: f32;
var param_488: f32;
var param_489: vec2<f32>;
var param_490: vec2<f32>;
var param_491: vec4<f32>;
var param_492: f32;
var param_493: f32;
var param_494: f32;
var param_495: f32;
var param_496: vec2<f32>;
var param_497: vec2<f32>;
var param_498: vec4<f32>;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: f32;
var param_503: vec2<f32>;
var param_504: vec2<f32>;
var param_505: vec4<f32>;
var param_506: f32;
var param_507: f32;
var param_508: f32;
var param_509: f32;
var param_510: vec2<f32>;
var param_511: vec2<f32>;
var param_512: vec4<f32>;
var param_513: f32;
var param_514: f32;
var param_515: f32;
var param_516: f32;
var param_517: vec2<f32>;
var param_518: vec2<f32>;
var param_519: vec4<f32>;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: f32;
var param_524: vec2<f32>;
var param_525: vec2<f32>;
var param_526: vec4<f32>;
var param_527: f32;
var param_528: f32;
var param_529: f32;
var param_530: f32;
var param_531: vec2<f32>;
var param_532: vec2<f32>;
var param_533: vec4<f32>;
var param_534: f32;
var param_535: f32;
var param_536: f32;
var param_537: f32;
var param_538: vec2<f32>;
var param_539: vec2<f32>;
var param_540: vec4<f32>;
var param_541: f32;
var param_542: f32;
var param_543: f32;
var param_544: f32;
var param_545: vec2<f32>;
var param_546: vec2<f32>;
var param_547: vec4<f32>;
var param_548: f32;
var param_549: f32;
var param_550: f32;
var param_551: f32;
var param_552: vec2<f32>;
var param_553: vec2<f32>;
var param_554: vec4<f32>;
var param_555: f32;
var param_556: f32;
var param_557: f32;
var param_558: f32;
var pb_1: vec2<f32>;
var param_559: vec2<f32>;
var param_560: f32;
var param_561: f32;
var param_562: f32;
var param_563: f32;
var param_564: f32;
var param_565: f32;
var param_566: f32;
var param_567: f32;
var param_568: f32;
var param_569: f32;
var param_570: f32;
var param_571: f32;
var param_572: f32;
var param_573: f32;
var param_574: f32;
var param_575: f32;
var param_576: f32;
var param_577: vec2<f32>;
var param_578: vec2<f32>;
var param_579: vec2<f32>;
var param_580: f32;
var param_581: f32;
var param_582: f32;
var param_583: f32;
var param_584: vec2<f32>;
var param_585: vec2<f32>;
var param_586: vec2<f32>;
var param_587: f32;
var param_588: f32;
var param_589: f32;
var param_590: f32;
var param_591: vec2<f32>;
var param_592: vec2<f32>;
var param_593: vec2<f32>;
var param_594: f32;
var param_595: f32;
var param_596: f32;
var param_597: f32;
var param_598: f32;
var param_599: vec2<f32>;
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
var param_610: vec2<f32>;
var param_611: f32;
var dye_1: vec4<f32>;
var param_612: vec2<f32>;
var param_613: vec2<f32>;
var param_614: vec2<f32>;
var param_615: f32;
var param_616: vec2<f32>;
var param_617: f32;
var phi_6085_: vec3<f32>;
var phi_6075_: f32;
var phi_6096_: vec3<f32>;
var phi_2886_: bool;
var phi_6076_: i32;
var phi_6077_: vec3<f32>;
var phi_6086_: vec3<f32>;
var phi_6087_: vec3<f32>;
let _e861 = given.uOwn[0i];
let _e864 = (vec2<f32>(0.236f, 0.202f) * exp2((-1.25f * _e861)));
org_1 = vec2<f32>(-0.502f, -0.418f);
let _e866 = given.uLevel;
let _e868 = (0.83f + (0.17f * _e866));
let _e869 = (*p_20);
let _e871 = psSlant;
let _e873 = ((_e869 - vec2<f32>(0.26f, 0.2f)) + (_e871 * 0.8f));
let _e877 = given.uMic;
let _e881 = exp((-(dot(_e873, _e873)) * (1.8f - (0.6f * _e877))));
let _e883 = (*p_20)[0u];
let _e886 = given.uCue;
let _e891 = (*p_20)[1u];
param_364 = 0.5f;
param_365 = 0.15f;
param_366 = abs((((_e883 - 0.95f) + (2.2f * (1f - _e886))) + (0.15f * sin(((_e891 * 4f) + 1f)))));
let _e898 = psS_f((&param_364), (&param_365), (&param_366));
param_367 = 0f;
param_368 = 0.3f;
param_369 = _e886;
let _e899 = psS_f((&param_367), (&param_368), (&param_369));
let _e900 = (_e898 * _e899);
let _e901 = vec3(_e881);
let _e902 = mix(vec3<f32>(0.74f, 0.65f, 0.51f), vec3<f32>(1.05f, 0.99f, 0.85f), _e901);
let _e905 = given.uOwn[5i];
let _e906 = (_e905 < 0f);
phi_6085_ = _e902;
if _e906 {
let _e909 = given.uKind[1i];
let _e912 = given.uKind[3i];
phi_6085_ = mix(_e902, mix(_e909, ((_e912 * 1.05f) + vec3<f32>(0.06f, 0.06f, 0.06f)), _e901), vec3(-(_e905)));
}
let _e920 = phi_6085_;
let _e921 = (*p_20)[1u];
let _e923 = org_1[1u];
let _e924 = (_e921 - _e923);
let _e927 = given.uOwn[1i];
phi_6075_ = _e924;
if (_e927 > 0f) {
let _e929 = (*p_20);
param_370 = _e929;
let _e930 = psRim_f((&param_370));
if (_e930 > 0f) {
let _e933 = (*p_20);
param_371 = _e933;
param_372 = _e930;
param_373 = (_e920 * _e868);
let _e934 = psWall_f((&param_371), (&param_372), (&param_373));
return _e934;
}
phi_6075_ = max(_e924, ((0.4f * _e927) - 0.1f));
}
let _e939 = phi_6075_;
if (_e939 < 0f) {
let _e941 = (*p_20)[0u];
let _e943 = (*p_20)[1u];
let _e948 = (*p_20)[1u];
param_374 = vec2<f32>(((_e941 * 3f) + (0.7f * sin((_e943 * 31f)))), (_e948 * 110f));
let _e951 = noise_f((&param_374));
let _e962 = psPx;
param_375 = (_e939 + 0.019f);
param_376 = 0.001f;
param_377 = (_e962 + 0.001f);
let _e964 = psStrip_f((&param_375), (&param_376), (&param_377));
return (((vec3<f32>(0.15f, 0.105f, 0.072f) * (0.6f + (0.7f * _e951))) + (((_e920 * vec3<f32>(0.2f, 0.15f, 0.1f)) * exp((_e939 * 22f))) * _e881)) * (1f - (0.7f * _e964)));
}
let _e968 = (*p_20);
param_378 = _e968;
param_379 = _e864;
param_380 = vec2<f32>(-0.502f, -0.418f);
param_381 = 0.0034f;
param_382 = 0.013f;
param_383 = 3f;
psLattice_f((&param_378), (&param_379), (&param_380), (&param_381), (&param_382), (&param_383));
phi_6096_ = vec3<f32>(0.1f, 0.075f, 0.058f);
if _e906 {
let _e971 = given.uKind[2i];
phi_6096_ = mix(vec3<f32>(0.1f, 0.075f, 0.058f), (_e971 * 0.5f), vec3(-(_e905)));
}
let _e977 = phi_6096_;
let _e979 = psWood[0u];
let _e980 = (_e979 > 0.99f);
phi_2886_ = _e980;
if _e980 {
let _e982 = psWood[1u];
phi_2886_ = (_e982 < 0.01f);
}
let _e985 = phi_2886_;
if _e985 {
let _e986 = (*p_20);
param_384 = (_e986 * vec2<f32>(40f, 8f));
let _e988 = noise_f((&param_384));
return (_e977 * (0.8f + (0.4f * _e988)));
}
let _e992 = (*p_20);
param_385 = _e992;
let _e993 = psBehind_f((&param_385));
let _e996 = given.uOwn[4i];
psDens = (1f + min(_e996, 0f));
let _e1000 = given.uSpace;
let _e1004 = given.uDrone;
let _e1006 = ((0.75f + (0.35f * _e1000)) - (0.3f * _e1004));
let _e1008 = (0.3f + (0.42f * _e1004));
let _e1009 = psSlant;
let _e1010 = (_e1009 * _e1006);
let _e1011 = (*p_20);
param_386 = (_e1011 + _e1010);
param_387 = -0.66f;
param_388 = 0.07f;
param_389 = 0.034f;
param_390 = 0.1f;
param_391 = 0.4f;
param_392 = _e1006;
param_393 = _e1008;
psStalk_f((&param_386), (&param_387), (&param_388), (&param_389), (&param_390), (&param_391), (&param_392), (&param_393));
let _e1013 = (*p_20);
param_394 = (_e1013 + _e1010);
param_395 = -0.14f;
param_396 = -0.05f;
param_397 = 0.018f;
param_398 = 0.2f;
param_399 = 0.33f;
param_400 = (_e1006 * 0.8f);
param_401 = (_e1008 * 0.8f);
psStalk_f((&param_394), (&param_395), (&param_396), (&param_397), (&param_398), (&param_399), (&param_400), (&param_401));
let _e1017 = (*p_20);
param_402 = (_e1017 + _e1010);
param_403 = 0.98f;
param_404 = 0.12f;
param_405 = 0.03f;
param_406 = 0f;
param_407 = 0.37f;
param_408 = _e1006;
param_409 = _e1008;
psStalk_f((&param_402), (&param_403), (&param_404), (&param_405), (&param_406), (&param_407), (&param_408), (&param_409));
let _e1019 = (*p_20);
param_410 = (_e1019 + _e1010);
param_411 = -1.12f;
param_412 = -0.05f;
param_413 = 0.03f;
param_414 = 0f;
param_415 = 0.37f;
param_416 = _e1006;
param_417 = _e1008;
psStalk_f((&param_410), (&param_411), (&param_412), (&param_413), (&param_414), (&param_415), (&param_416), (&param_417));
let _e1024 = given.uPad;
let _e1026 = ((0.75f + (0.3f * _e1000)) - (0.5f * _e1024));
let _e1027 = (*p_20);
let _e1028 = psSlant;
let _e1030 = (_e1027 + (_e1028 * _e1026));
let _e1032 = (0.3f + (0.42f * _e1024));
param_418 = _e1030;
param_419 = vec4<f32>(-0.78f, 0.42f, -0.9f, 1.9f);
param_420 = _e1026;
param_421 = _e1032;
param_422 = 1f;
psFar_f((&param_418), (&param_419), (&param_420), (&param_421), (&param_422));
param_423 = _e1030;
param_424 = vec4<f32>(-0.36f, 0.5f, -2.2f, 1.8f);
param_425 = _e1026;
param_426 = _e1032;
param_427 = 4.1f;
psFar_f((&param_423), (&param_424), (&param_425), (&param_426), (&param_427));
param_428 = _e1030;
param_429 = vec4<f32>(-1f, 0.1f, -0.6f, 2f);
param_430 = _e1026;
param_431 = _e1032;
param_432 = 7.2f;
psFar_f((&param_428), (&param_429), (&param_430), (&param_431), (&param_432));
param_433 = _e1030;
param_434 = vec4<f32>(0.98f, -0.16f, -2.3f, 1.9f);
param_435 = _e1026;
param_436 = _e1032;
param_437 = 10.3f;
psFar_f((&param_433), (&param_434), (&param_435), (&param_436), (&param_437));
param_438 = _e1030;
param_439 = vec4<f32>(0.06f, -0.06f, -2.1f, 1.7f);
param_440 = _e1026;
param_441 = _e1032;
param_442 = 13.4f;
psFar_f((&param_438), (&param_439), (&param_440), (&param_441), (&param_442));
param_443 = _e1030;
param_444 = vec4<f32>(-0.36f, 0.22f, -0.7f, 1.6f);
param_445 = _e1026;
param_446 = _e1032;
param_447 = 16.5f;
psFar_f((&param_443), (&param_444), (&param_445), (&param_446), (&param_447));
let _e1034 = given.uPhrase;
let _e1036 = (0.14f - (0.1f * _e1034));
let _e1038 = (0.72f + (0.27f * _e1034));
let _e1039 = (*p_20);
let _e1040 = psSlant;
let _e1042 = (_e1039 + (_e1040 * _e1036));
param_448 = vec2<f32>(0.5f, 0f);
param_449 = 0f;
let _e1043 = psWind_f((&param_448), (&param_449));
param_450 = (_e1042 - (_e1043 * 0.3f));
param_451 = 0.5f;
param_452 = -0.07f;
param_453 = 0.018f;
param_454 = 0.14f;
param_455 = 0.32f;
param_456 = _e1036;
param_457 = _e1038;
psStalk_f((&param_450), (&param_451), (&param_452), (&param_453), (&param_454), (&param_455), (&param_456), (&param_457));
param_458 = vec2<f32>(0.7f, 0f);
param_459 = 0f;
let _e1046 = psWind_f((&param_458), (&param_459));
param_460 = (_e1042 - (_e1046 * 0.3f));
param_461 = 0.655f;
param_462 = 0.09f;
param_463 = 0.012f;
param_464 = 0.28f;
param_465 = 0.27f;
param_466 = (_e1036 * 2.5f);
param_467 = (_e1038 * 0.8f);
psStalk_f((&param_460), (&param_461), (&param_462), (&param_463), (&param_464), (&param_465), (&param_466), (&param_467));
let _e1051 = (*p_20)[0u];
if (_e1051 > -0.32f) {
param_468 = _e1042;
param_469 = vec2<f32>(0.49f, 0.14f);
param_470 = vec4<f32>(0.3f, 0.27f, -2.6f, 1.1f);
param_471 = (_e1036 * 0.4f);
param_472 = _e1038;
param_473 = -0.021f;
param_474 = 20f;
psNear_f((&param_468), (&param_469), (&param_470), (&param_471), (&param_472), (&param_473), (&param_474));
param_475 = _e1042;
param_476 = vec2<f32>(0.49f, 0.14f);
param_477 = vec4<f32>(0.63f, 0.24f, -0.1f, 1f);
param_478 = (_e1036 * 1.265f);
param_479 = _e1038;
param_480 = 0.0049f;
param_481 = 22.7f;
psNear_f((&param_475), (&param_476), (&param_477), (&param_478), (&param_479), (&param_480), (&param_481));
param_482 = _e1042;
param_483 = vec2<f32>(0.465f, 0.46f);
param_484 = vec4<f32>(0.24f, 0.44f, -2.75f, 1.15f);
param_485 = (_e1036 * 0.73f);
param_486 = _e1038;
param_487 = 0.0308f;
param_488 = 25.4f;
psNear_f((&param_482), (&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488));
param_489 = _e1042;
param_490 = vec2<f32>(0.3f, 0.27f);
param_491 = vec4<f32>(0.15f, 0.17f, -2.9f, 1f);
param_492 = (_e1036 * 1.596f);
param_493 = _e1038;
param_494 = -0.0133f;
param_495 = 28.1f;
psNear_f((&param_489), (&param_490), (&param_491), (&param_492), (&param_493), (&param_494), (&param_495));
param_496 = _e1042;
param_497 = vec2<f32>(0.515f, -0.18f);
param_498 = vec4<f32>(0.4f, -0.06f, -2.3f, 1.1f);
param_499 = (_e1036 * 1.061f);
param_500 = _e1038;
param_501 = 0.0126f;
param_502 = 30.8f;
psNear_f((&param_496), (&param_497), (&param_498), (&param_499), (&param_500), (&param_501), (&param_502));
param_503 = _e1042;
param_504 = vec2<f32>(0.515f, -0.18f);
param_505 = vec4<f32>(0.64f, -0.06f, -0.4f, 1.15f);
param_506 = (_e1036 * 0.526f);
param_507 = _e1038;
param_508 = 0.0385f;
param_509 = 33.5f;
psNear_f((&param_503), (&param_504), (&param_505), (&param_506), (&param_507), (&param_508), (&param_509));
param_510 = _e1042;
param_511 = vec2<f32>(0.465f, 0.46f);
param_512 = vec4<f32>(0.4f, 0.37f, -1.9f, 1f);
param_513 = (_e1036 * 1.391f);
param_514 = _e1038;
param_515 = -0.0056f;
param_516 = 36.2f;
psNear_f((&param_510), (&param_511), (&param_512), (&param_513), (&param_514), (&param_515), (&param_516));
param_517 = _e1042;
param_518 = vec2<f32>(0.63f, 0.24f);
param_519 = vec4<f32>(0.8f, 0.2f, -0.9f, 1f);
param_520 = (_e1036 * 0.856f);
param_521 = _e1038;
param_522 = 0.0203f;
param_523 = 38.9f;
psNear_f((&param_517), (&param_518), (&param_519), (&param_520), (&param_521), (&param_522), (&param_523));
param_524 = _e1042;
param_525 = vec2<f32>(0.24f, 0.44f);
param_526 = vec4<f32>(0.03f, 0.42f, -2.6f, 1f);
param_527 = (_e1036 * 1.722f);
param_528 = _e1038;
param_529 = 0.0462f;
param_530 = 41.6f;
psNear_f((&param_524), (&param_525), (&param_526), (&param_527), (&param_528), (&param_529), (&param_530));
param_531 = _e1042;
param_532 = vec2<f32>(0.3f, 0.27f);
param_533 = vec4<f32>(0.24f, 0.13f, -1.7f, 0.95f);
param_534 = (_e1036 * 1.187f);
param_535 = _e1038;
param_536 = 0.0021f;
param_537 = 44.3f;
psNear_f((&param_531), (&param_532), (&param_533), (&param_534), (&param_535), (&param_536), (&param_537));
param_538 = _e1042;
param_539 = vec2<f32>(0.465f, 0.46f);
param_540 = vec4<f32>(0.56f, 0.45f, -0.5f, 1f);
param_541 = (_e1036 * 0.652f);
param_542 = _e1038;
param_543 = 0.028f;
param_544 = 47f;
psNear_f((&param_538), (&param_539), (&param_540), (&param_541), (&param_542), (&param_543), (&param_544));
param_545 = _e1042;
param_546 = vec2<f32>(0.4f, -0.06f);
param_547 = vec4<f32>(0.31f, -0.13f, -2.8f, 0.9f);
param_548 = (_e1036 * 1.517f);
param_549 = _e1038;
param_550 = -0.0161f;
param_551 = 49.7f;
psNear_f((&param_545), (&param_546), (&param_547), (&param_548), (&param_549), (&param_550), (&param_551));
}
phi_6076_ = 0i;
loop {
let _e1066 = phi_6076_;
if ((_e996 > 0f) && (_e1066 < 8i)) {
let _e1070 = f32(_e1066);
let _e1071 = (0.24f * _e1070);
let _e1076 = (0.62f * fract(((_e1070 * 0.618f) + 0.1f)));
param_552 = _e1042;
param_553 = vec2<f32>((_e1071 + -0.96000004f), (_e1076 + -0.120000005f));
param_554 = vec4<f32>((-0.86f + _e1071), (_e1076 - 0.28f), (-0.6f - (1.9f * fract((_e1070 * 0.382f)))), 1.15f);
param_555 = (_e1036 * (0.4f + fract((_e1070 * 0.71f))));
param_556 = (0.9f * _e996);
param_557 = 0.01f;
param_558 = (60f + (2.7f * _e1070));
psNear_f((&param_552), (&param_553), (&param_554), (&param_555), (&param_556), (&param_557), (&param_558));
continue;
} else {
break;
}
continuing {
phi_6076_ = (_e1066 + 1i);
}
}
let _e1095 = given.uHits;
let _e1097 = (1f - _e1095);
let _e1099 = (*p_20);
let _e1100 = psSlant;
param_559 = vec2<f32>(-0.5f, 0f);
param_560 = 0.5f;
let _e1103 = psWind_f((&param_559), (&param_560));
pb_1 = ((_e1099 + (_e1100 * 0.2f)) - (_e1103 * 0.6f));
param_561 = -1f;
param_562 = -0.2f;
let _e1107 = (*p_20)[0u];
param_563 = _e1107;
let _e1108 = psS_f((&param_561), (&param_562), (&param_563));
let _e1111 = pb_1[1u];
pb_1[1u] = (_e1111 + ((((4f * _e1095) * _e1097) * 0.035f) * _e1108));
let _e1114 = pb_1[0u];
let _e1120 = pb_1[0u];
let _e1129 = pb_1[0u];
param_564 = 0.2f;
let _e1134 = psSoft_f((&param_564));
param_565 = -0.14f;
param_566 = -0.9f;
let _e1135 = pb_1[0u];
param_567 = _e1135;
let _e1136 = psS_f((&param_565), (&param_566), (&param_567));
let _e1139 = pb_1[1u];
param_568 = ((_e1139 - (((-0.06f + (0.05f * sin(((_e1114 * 4.1f) + 0.5f)))) + (0.03f * (abs((fract(((_e1120 * 2.3f) + 0.2f)) - 0.5f)) - 0.25f))) + (0.01f * sin((_e1129 * 17f))))) * 0.95f);
param_569 = ((0.016f * _e1136) + 0.003f);
param_570 = _e1134;
let _e1142 = psStrip_f((&param_568), (&param_569), (&param_570));
param_571 = -0.15f;
param_572 = -0.19f;
let _e1143 = pb_1[0u];
param_573 = _e1143;
let _e1144 = psS_f((&param_571), (&param_572), (&param_573));
param_574 = (_e1142 * _e1144);
param_575 = 0.2f;
param_576 = 0.88f;
psLay_f((&param_574), (&param_575), (&param_576));
let _e1146 = pb_1;
param_577 = _e1146;
param_578 = vec2<f32>(-0.56f, -0.045f);
param_579 = vec2<f32>(-0.4f, 0.12f);
param_580 = 0.1f;
param_581 = 0.005f;
param_582 = 0.2f;
param_583 = 0.85f;
psTwig_f((&param_577), (&param_578), (&param_579), (&param_580), (&param_581), (&param_582), (&param_583));
let _e1147 = pb_1;
param_584 = _e1147;
param_585 = vec2<f32>(-0.45f, -0.02f);
param_586 = vec2<f32>(-0.28f, -0.18f);
param_587 = -0.08f;
param_588 = 0.004f;
param_589 = 0.2f;
param_590 = 0.85f;
psTwig_f((&param_584), (&param_585), (&param_586), (&param_587), (&param_588), (&param_589), (&param_590));
let _e1148 = pb_1;
param_591 = _e1148;
param_592 = vec2<f32>(-0.8f, -0.03f);
param_593 = vec2<f32>(-0.7f, 0.13f);
param_594 = -0.1f;
param_595 = 0.006f;
param_596 = 0.2f;
param_597 = 0.85f;
psTwig_f((&param_591), (&param_592), (&param_593), (&param_594), (&param_595), (&param_596), (&param_597));
psDens = 1f;
let _e1149 = pb_1;
let _e1152 = ((_e1149 - vec2<f32>(-0.335f, -0.065f)) - (vec2<f32>(-0.05f, 0.11f) * _e1097));
if (dot(_e1152, _e1152) < 0.03f) {
let _e1156 = (0.04f + (0.5f * _e1097));
param_598 = _e1156;
let _e1157 = psSoft_f((&param_598));
param_599 = (_e1152 * vec2<f32>(0.6666667f, 0.6666667f));
param_600 = _e1097;
let _e1160 = psBird_f((&param_599), (&param_600));
param_601 = _e1157;
param_602 = -(_e1157);
param_603 = (_e1160 * 1.5f);
let _e1162 = psS_f((&param_601), (&param_602), (&param_603));
param_604 = 0f;
param_605 = 0.5f;
param_606 = _e1095;
let _e1163 = psS_f((&param_604), (&param_605), (&param_606));
param_607 = (_e1162 * _e1163);
param_608 = _e1156;
param_609 = 0.95f;
psLay_f((&param_607), (&param_608), (&param_609));
}
let _e1165 = psT;
let _e1170 = (mix(_e1165, 0.7f, (_e900 * 0.5f)) * (1f - (0.6f * _e900)));
let _e1172 = psA;
let _e1175 = (mix(vec3<f32>(0.36f, 0.375f, 0.385f), vec3<f32>(0.54f, 0.51f, 0.46f), _e901) * (0.35f + (0.65f * _e1172)));
phi_6077_ = _e1175;
if _e906 {
let _e1178 = given.uKind[0i];
let _e1181 = psA;
phi_6077_ = mix(_e1175, ((_e1178 * mix(0.62f, 0.85f, _e881)) * (0.35f + (0.65f * _e1181))), vec3(-(_e905)));
}
let _e1189 = phi_6077_;
let _e1195 = mix(_e1189, _e920, vec3(((_e1170 * _e868) * (0.72f + (0.28f * _e881)))));
let _e1198 = given.uOwn[6i];
phi_6086_ = _e1195;
if (_e1198 > 0f) {
let _e1205 = given.uKind[3i];
phi_6086_ = mix((_e1195 * (1f - (0.22f * _e1198))), mix(vec3<f32>(1.06f, 0.99f, 0.84f), ((_e1205 * 1.1f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.5f - (0.5f * min(_e905, 0f))))), vec3(((_e993 * 0.85f) * _e1170)));
}
let _e1218 = phi_6086_;
let _e1220 = given.uTexture;
let _e1223 = (*p_20);
param_610 = _e1223;
param_611 = (0.2f + (0.8f * _e1220));
let _e1224 = psPaper_f((&param_610), (&param_611));
let _e1226 = psOwn_f();
let _e1227 = (*p_20);
param_612 = _e1227;
param_613 = _e864;
param_614 = vec2<f32>(-0.502f, -0.418f);
param_615 = _e1226;
param_616 = vec2<f32>(-0.315f, -0.035f);
let _e1228 = psDye_f((&param_612), (&param_613), (&param_614), (&param_615), (&param_616));
dye_1 = _e1228;
let _e1229 = _e1228.xyz;
let _e1231 = dye_1[3u];
let _e1237 = (mix(vec3<f32>(1f, 1f, 1f), _e1229, vec3((_e1231 * 0.75f))) * (1f + (0.05f * _e1220)));
phi_6087_ = _e1237;
if (_e905 > 0f) {
phi_6087_ = mix(_e1237, (_e1229 * 1.12f), vec3(_e905));
}
let _e1243 = phi_6087_;
param_617 = _e1226;
let _e1244 = psSheet_f((&param_617));
let _e1250 = psWood[1u];
let _e1254 = psWood[0u];
let _e1257 = psLit;
return (mix(((_e1218 * _e1224) * (_e1243 * _e1244)), mix(_e977, ((_e920 * _e1243) * 0.45f), vec3((_e1250 * 0.8f))), vec3(_e1254)) * _e1257);
}
fn render_f(p_21: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_618: f32;
var param_619: f32;
var param_620: f32;
var param_621: vec2<f32>;
var param_622: vec2<f32>;
var phi_6130_: vec3<f32>;
let _e609 = given.uRes[1u];
psPx = (0.75f / _e609);
psT = 1f;
psA = 1f;
psWood = vec2<f32>(0f, 0f);
psDens = 1f;
psLit = 1f;
psId = vec2<f32>(0f, 0f);
let _e613 = given.uOwn[7i];
if (_e613 > 0f) {
let _e617 = (*p_21)[0u];
let _e620 = max((1f - ((0.62f * _e613) * _e617)), 0.18f);
let _e621 = (*p_21);
(*p_21) = ((_e621 * (1f + (0.1f * _e613))) / vec2(_e620));
let _e628 = (*p_21)[0u];
(*p_21)[0u] = (_e628 - (0.25f * _e613));
let _e630 = psPx;
psPx = (_e630 / _e620);
psLit = mix(1f, clamp((0.45f + (0.6f * _e620)), 0f, 1f), _e613);
}
if (_e613 < 0f) {
let _e638 = (*p_21)[0u];
let _e640 = ((_e638 * 2.173913f) + 0.5f);
let _e641 = floor(_e640);
let _e643 = ((_e640 - _e641) - 0.5f);
let _e649 = (((_e641 - (floor((_e641 / 2f)) * 2f)) * 2f) - 1f);
let _e656 = (*p_21)[1u];
(*p_21)[1u] = (_e656 * (1f + (((_e613 * -0.3f) * _e649) * _e643)));
param_618 = 0.016f;
param_619 = 0f;
param_620 = ((0.5f - abs(_e643)) * 0.46f);
let _e666 = psS_f((&param_618), (&param_619), (&param_620));
psLit = ((1f + (-(_e613) * ((0.16f * _e649) - 0.16f))) - ((_e613 * -0.7f) * _e666));
}
let _e670 = given.uTone;
psPen = (0.05f * (1.35f - (0.7f * _e670)));
let _e675 = given.uLow;
let _e679 = given.uTime;
let _e682 = (*p_21)[0u];
psGust = ((0.004f + (0.016f * _e675)) * (0.75f + (0.25f * sin(((_e679 * 0.17f) + _e682)))));
let _e689 = given.uLoop;
let _e690 = (6.2831855f * _e689);
let _e691 = sin(_e690);
let _e694 = sin((_e679 * 0.013f));
let _e702 = given.uSpace;
psSlant = (vec2<f32>((0.05f * (_e691 + _e694)), (0.02f * cos(_e690))) * (0.6f + (0.8f * _e702)));
let _e707 = given.uVar;
if (_e707 < 0.5f) {
let _e709 = (*p_21);
param_621 = _e709;
let _e710 = psDay_f((&param_621));
phi_6130_ = _e710;
} else {
let _e711 = (*p_21);
param_622 = _e711;
let _e712 = psNight_f((&param_622));
phi_6130_ = _e712;
}
let _e714 = phi_6130_;
return _e714;
}
fn worldStand_f(p_22: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_623: f32;
var phi_6131_: f32;
let _e605 = given.uStand[0u];
param_623 = _e605;
let _e606 = rot_f((&param_623));
let _e607 = (*p_22);
(*p_22) = (_e606 * _e607);
let _e611 = given.uBend[0u];
if (_e611 > 1.5f) {
let _e613 = (6.2831855f / _e611);
let _e614 = (*p_22);
let _e615 = length(_e614);
if (_e615 > 0.00001f) {
let _e618 = (*p_22)[1u];
let _e620 = (*p_22)[0u];
phi_6131_ = atan2(_e618, _e620);
} else {
phi_6131_ = 0f;
}
let _e623 = phi_6131_;
let _e630 = abs(((_e623 - (floor((_e623 / _e613)) * _e613)) - (3.1415927f / _e611)));
(*p_22) = (vec2<f32>(cos(_e630), sin(_e630)) * _e615);
}
let _e637 = given.uBend[1u];
let _e639 = (*p_22);
let _e640 = (*p_22);
let _e645 = (*p_22);
(*p_22) = (_e645 * max(0.2f, (1f + ((0.55f * _e637) * dot(_e639, _e640)))));
let _e649 = given.uBend[2u];
let _e652 = (*p_22)[1u];
let _e655 = given.uTime;
let _e659 = (*p_22)[1u];
let _e667 = (*p_22)[0u];
let _e672 = (*p_22)[0u];
let _e681 = (*p_22);
(*p_22) = (_e681 + (vec2<f32>((sin(((_e652 * 9f) + (_e655 * 0.53f))) + (0.6f * sin(((_e659 * 21f) - (_e655 * 0.71f))))), (sin(((_e667 * 8f) - (_e655 * 0.47f))) + (0.6f * sin(((_e672 * 19f) + (_e655 * 0.67f)))))) * (0.02f * _e649)));
let _e683 = (*p_22);
let _e686 = given.uStand[3u];
let _e690 = given.uStand;
return ((_e683 / vec2(_e686)) + _e690.yz);
}
fn main_1() {
var param_624: vec2<f32>;
var param_625: vec2<f32>;
var param_626: vec3<f32>;
var param_627: vec2<f32>;
var param_628: vec3<f32>;
var param_629: f32;
var param_630: vec3<f32>;
var param_631: vec2<f32>;
var phi_6028_: vec2<f32>;
var phi_6029_: vec3<f32>;
let _e610 = gl_FragCoord_1[0u];
let _e613 = given.uRes[1u];
let _e615 = gl_FragCoord_1[1u];
let _e617 = gl_FragCoord_1;
let _e622 = vec4<f32>(_e610, (_e613 - _e615), _e617.z, _e617.w).xy;
let _e624 = given.uRes;
let _e628 = ((_e622 - (_e624 * 0.5f)) / vec2(_e613));
let _e630 = given.uSize;
let _e633 = (_e628 / vec2((0.5f + _e630)));
let _e635 = given.uWorld;
let _e636 = (_e635 > 0.5f);
phi_6028_ = _e633;
if _e636 {
param_624 = _e633;
let _e637 = worldStand_f((&param_624));
phi_6028_ = _e637;
}
let _e639 = phi_6028_;
param_625 = _e639;
let _e640 = render_f((&param_625));
let _e641 = max(_e640, vec3<f32>(0f, 0f, 0f));
phi_6029_ = _e641;
if _e636 {
param_626 = _e641;
param_627 = _e628;
let _e642 = worldColour_f((&param_626), (&param_627));
phi_6029_ = _e642;
}
let _e644 = phi_6029_;
param_628 = _e644;
let _e646 = given.uHue;
param_629 = _e646;
let _e647 = hueShift_f((&param_628), (&param_629));
param_630 = _e647;
let _e648 = grade_f((&param_630));
let _e650 = given.uTime;
param_631 = (_e622 + vec2((fract(_e650) * 91.7f)));
let _e655 = hash21_f((&param_631));
let _e660 = clamp((_e648 + vec3(((_e655 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e660.x, _e660.y, _e660.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
