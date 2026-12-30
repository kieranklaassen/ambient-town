const table_0: array<vec3<f32>, 9> = array<vec3<f32>, 9>(vec3<f32>(0.5f, 0.2f, 0.07f), vec3<f32>(0.17f, 0.07f, 0.09f), vec3<f32>(0.74f, 0.7f, 0.6f), vec3<f32>(0.8f, 0.34f, 0.06f), vec3<f32>(0.2f, 0.27f, 0.08f), vec3<f32>(0.56f, 0.045f, 0.02f), vec3<f32>(0.82f, 0.5f, 0.075f), vec3<f32>(0.78f, 0.74f, 0.64f), vec3<f32>(0.4f, 0.3f, 0.2f));
const table_1: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(-1.25f, 3.62f, 0.3f, 0.04f), vec4<f32>(2.02f, 3.1f, 0.5f, 0.04f), vec4<f32>(-1.95f, 3.05f, 0.66f, 0.026f), vec4<f32>(0.3f, 3.4f, 0.4f, 0.045f), vec4<f32>(-0.52f, 2.92f, 0.52f, 0.027f), vec4<f32>(0.92f, 2.5f, 0.76f, 0.08f), vec4<f32>(-0.98f, 1.72f, 0.98f, 0.035f), vec4<f32>(0.72f, 1.38f, 0.5f, 0.025f), vec4<f32>(0.03f, 2.12f, 0.3f, 0.03f));
const table_2: array<vec2<f32>, 9> = array<vec2<f32>, 9>(vec2<f32>(-1.15f, 3.35f), vec2<f32>(2.1f, 3.2f), vec2<f32>(-2.2f, 2.5f), vec2<f32>(1.05f, 3.35f), vec2<f32>(-0.05f, 3.35f), vec2<f32>(1.05f, 2.4f), vec2<f32>(-1.15f, 1.45f), vec2<f32>(-0.05f, 1.45f), vec2<f32>(-0.05f, 2.4f));
const table_3: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(-3.3f, 5.6f, 1.7f, 2.2f), vec4<f32>(0.9f, 5.3f, 1.25f, 1.5f), vec4<f32>(4.1f, 6.6f, 1.4f, 2.4f), vec4<f32>(-0.9f, 8.4f, 1.4f, 2.2f), vec4<f32>(3.4f, 10.6f, 1.9f, 2.6f), vec4<f32>(-5.6f, 10.4f, 2.2f, 3f), vec4<f32>(0.9f, 13.6f, 2.2f, 3.4f), vec4<f32>(-3.6f, 16.6f, 2.4f, 4f), vec4<f32>(6.9f, 15f, 2.6f, 4f));
const table_4: array<f32, 9> = array<f32, 9>(-0.28f, 0.2f, -0.02f, 0.5f, 0.85f, 0.6f, 1.5f, 1.9f, 1.3f);
const table_5: array<vec2<f32>, 9> = array<vec2<f32>, 9>(vec2<f32>(0.46f, 0.46f), vec2<f32>(0.52f, 0.34f), vec2<f32>(0.6f, 0.26f), vec2<f32>(0.47f, 0.47f), vec2<f32>(0.45f, 0.45f), vec2<f32>(0.8f, 0.22f), vec2<f32>(0.46f, 0.38f), vec2<f32>(0.62f, 0.25f), vec2<f32>(0.46f, 0.46f));
const table_6: array<i32, 9> = array<i32, 9>(0i, 2i, 1i, 4i, 3i, 1i, 0i, 2i, 3i);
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
var<private> gySun: vec3<f32>;
var<private> gySky: vec3<f32>;
var<private> gyFog: vec3<f32>;
var<private> gyZ: f32;
var<private> gyCov: f32;
var<private> gyId: f32;
var<private> gyN: vec2<f32>;
var<private> gyO: f32;
var<private> gyL: vec2<f32>;
var<private> gyPx: f32;
var<private> gyThin: f32;
var<private> gyFrom: vec2<f32>;
var<private> gyTo: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e556 = (*p);
(*p) = fract((_e556 * vec2<f32>(105.354f, 406.228f)));
let _e559 = (*p);
let _e560 = (*p);
let _e563 = (*p);
(*p) = (_e563 + vec2(dot(_e559, (_e560 + vec2<f32>(47.04f, 47.04f)))));
let _e567 = (*p)[0u];
let _e569 = (*p)[1u];
return fract((_e567 * _e569));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e556 = (*c);
let _e564 = (*c)[2u];
let _e568 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e556.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e568)) * _e564);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e558 = (*c_1);
let _e563 = (*c_1);
let _e569 = (*c_1)[2u];
let _e571 = (*c_1)[1u];
let _e574 = mix(vec4<f32>(_e558.z, _e558.y, -1f, 0.6666667f), vec4<f32>(_e563.y, _e563.z, 0f, -0.33333334f), vec4(step(_e569, _e571)));
q = _e574;
let _e577 = (*c_1)[0u];
let _e582 = (*c_1)[0u];
let _e587 = q[0u];
let _e588 = (*c_1)[0u];
r = mix(vec4<f32>(_e574.x, _e574.y, _e574.w, _e577), vec4<f32>(_e582, _e574.y, _e574.z, _e574.x), vec4(step(_e587, _e588)));
let _e593 = r[0u];
let _e595 = r[3u];
let _e597 = r[1u];
let _e599 = (_e593 - min(_e595, _e597));
let _e601 = r[2u];
let _e602 = r[3u];
let _e603 = r[1u];
let _e610 = r[0u];
let _e613 = r[0u];
return vec3<f32>(abs((_e601 + ((_e602 - _e603) / ((6f * _e599) + 0.000001f)))), (_e599 / (_e610 + 0.000001f)), _e613);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6266_: bool;
let _e560 = given.uCalm;
let _e561 = (_e560 <= 0f);
phi_6266_ = _e561;
if _e561 {
let _e563 = given.uPull;
phi_6266_ = (_e563 <= 0f);
}
let _e566 = phi_6266_;
if _e566 {
let _e567 = (*c_2);
return _e567;
}
let _e568 = (*c_2);
param = _e568;
let _e569 = gradeToHsv_f((&param));
h = _e569;
let _e571 = given.uArcMid;
let _e573 = given.uArcWide;
let _e575 = h[0u];
let _e583 = h[1u];
let _e586 = h[2u];
param_1 = vec3<f32>(fract((_e571 + (_e573 * sin((6.2831855f * (_e575 - 0.32f)))))), (_e583 * 0.9f), _e586);
let _e588 = gradeToRgb_f((&param_1));
let _e589 = (*c_2);
let _e591 = given.uPull;
(*c_2) = mix(_e589, _e588, vec3(_e591));
let _e594 = (*c_2);
let _e596 = (*c_2);
(*c_2) = mix(_e596, vec3(dot(_e594, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e560));
let _e600 = min(_e560, 0.5f);
let _e601 = (*c_2);
return ((_e601 * (1f - (0.2f * _e600))) + vec3((0.024f * _e600)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e557 = (*turn);
let _e558 = (_e557 * 6.2831855f);
let _e559 = cos(_e558);
let _e560 = (*c_3);
let _e562 = (*c_3);
let _e567 = (*c_3);
return (((_e560 * _e559) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e562) * sin(_e558))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e567)) * (1f - _e559)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e556 = (*c_4);
return dot(_e556, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6772_: f32;
var phi_6773_: vec3<f32>;
var phi_6774_: f32;
let _e560 = (*c_5);
let _e564 = given.uTouch[0u];
(*c_5) = (min(_e560, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e564)));
let _e568 = (*c_5);
let _e571 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e568, vec3((1f + (select(1.1f, 0.7f, (_e571 < 0f)) * _e571)))), vec3<f32>(0f, 0f, 0f));
let _e579 = (*c_5);
param_2 = _e579;
let _e580 = worldLight_f((&param_2));
let _e583 = given.uTouch[3u];
phi_6772_ = _e580;
if (_e583 > 0f) {
let _e585 = (*c_5);
(*c_5) = max((_e585 + vec3((_e583 * (1f - (2f * min(_e580, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e593 = (*c_5);
param_3 = _e593;
let _e594 = worldLight_f((&param_3));
phi_6772_ = _e594;
}
let _e596 = phi_6772_;
let _e598 = given.uToned;
if (_e598 > 0f) {
let _e600 = clamp(_e596, 0f, 1f);
if (_e600 < 0.5f) {
let _e604 = given.uTones[0i];
let _e607 = given.uTones[1i];
phi_6773_ = mix(_e604, _e607, vec3(smoothstep(0f, 0.5f, _e600)));
} else {
let _e613 = given.uTones[1i];
let _e616 = given.uTones[2i];
phi_6773_ = mix(_e613, _e616, vec3(smoothstep(0.5f, 1f, _e600)));
}
let _e621 = phi_6773_;
let _e622 = (*c_5);
(*c_5) = mix(_e622, _e621, vec3(_e598));
}
let _e625 = (*c_5);
param_4 = _e625;
let _e626 = worldLight_f((&param_4));
let _e628 = (*c_5);
let _e631 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e626), _e628, vec3((1f + (select(1.2f, 1f, (_e631 < 0f)) * _e631)))), vec3<f32>(0f, 0f, 0f));
let _e641 = given.uMist[3u];
if (_e641 > 0f) {
let _e644 = (*p_1)[1u];
let _e646 = clamp((0.5f + _e644), 0f, 1f);
let _e648 = given.uMistFrom;
if (_e648 < 0f) {
phi_6774_ = mix(1f, (1f - _e646), -(_e648));
} else {
phi_6774_ = mix(1f, _e646, _e648);
}
let _e655 = phi_6774_;
let _e656 = (*c_5);
let _e658 = given.uMist;
(*c_5) = mix(_e656, _e658.xyz, vec3(clamp((_e641 * mix(1f, (1.4f * _e655), abs(_e648))), 0f, 1f)));
}
let _e667 = (*c_5);
let _e669 = given.uEdge;
let _e670 = (*p_1);
return (_e667 * (1f - (_e669 * smoothstep(0.3f, 1.05f, length((_e670 * vec2<f32>(0.8f, 1.1f)))))));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e556 = (*x);
let _e558 = (clamp(_e556, 0f, 1f) * 15f);
let _e560 = i32(floor(_e558));
let _e563 = given.uBands[_e560];
let _e568 = given.uBands[min((_e560 + 1i), 15i)];
return mix(_e563, _e568, fract(_e558));
}
fn gyLv_f(k: ptr<function, i32>) -> f32 {
var phi_6438_: f32;
var phi_6439_: f32;
var phi_6440_: f32;
var phi_6441_: f32;
let _e556 = (*k);
if (_e556 == 0i) {
let _e559 = given.uDrone;
phi_6441_ = _e559;
} else {
let _e560 = (*k);
if (_e560 == 1i) {
let _e563 = given.uPad;
phi_6440_ = _e563;
} else {
let _e564 = (*k);
if (_e564 == 2i) {
let _e567 = given.uTexture;
phi_6439_ = _e567;
} else {
let _e568 = (*k);
if (_e568 == 3i) {
let _e571 = given.uPhrase;
phi_6438_ = _e571;
} else {
let _e573 = given.uHits;
phi_6438_ = _e573;
}
let _e575 = phi_6438_;
phi_6439_ = _e575;
}
let _e577 = phi_6439_;
phi_6440_ = _e577;
}
let _e579 = phi_6440_;
phi_6441_ = _e579;
}
let _e581 = phi_6441_;
return _e581;
}
fn gyFly_f(s: ptr<function, f32>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e559 = given.uOwn[3i];
let _e563 = given.uCue;
let _e568 = (*k_1);
let _e569 = (_e568 * 2f);
let _e578 = gyFrom[0u];
let _e579 = gyFrom[0u];
let _e581 = gyTo[0u];
let _e583 = (*k_1);
let _e587 = (*s);
let _e591 = gyFrom[1u];
let _e593 = gyTo[1u];
let _e594 = (*s);
let _e597 = (*s);
let _e599 = (*s);
let _e603 = (*s);
let _e607 = (*s);
return vec3<f32>((_e578 - (((_e579 - _e581) * (0.86f + (0.075f * _e583))) * _e587)), (mix(_e591, _e593, _e594) + (((4f * (((0.335f + (0.12f * _e559)) + ((0.4f * _e563) * (1f - _e563))) * (0.8f + (0.1f * (_e569 - (floor((_e569 / 5f)) * 5f)))))) * _e597) * (1f - _e599))), (0.03f + ((0.2f * clamp((_e603 * 1.4f), 0f, 1f)) * (1.1f - (0.35f * _e607)))));
}
fn gyLum_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e556 = (*c_6);
return dot(_e556, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn gyDye_f(c_7: ptr<function, vec3<f32>>, k_2: ptr<function, vec3<f32>>, a: ptr<function, f32>) -> vec3<f32> {
var param_5: vec3<f32>;
var param_6: vec3<f32>;
let _e560 = (*k_2);
let _e561 = (*k_2);
(*k_2) = ((_e560 * _e561) + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e564 = (*c_7);
let _e565 = (*k_2);
let _e566 = (*c_7);
param_5 = _e566;
let _e567 = gyLum_f((&param_5));
let _e569 = (*k_2);
param_6 = _e569;
let _e570 = gyLum_f((&param_6));
let _e573 = (*a);
return mix(_e564, ((_e565 * _e567) / vec3(_e570)), vec3(clamp(_e573, 0f, 1f)));
}
fn gyS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e558 = (*x_1);
let _e559 = (*a_1);
let _e561 = (*b);
let _e562 = (*a_1);
(*x_1) = clamp(((_e558 - _e559) / (_e561 - _e562)), 0f, 1f);
let _e566 = (*x_1);
let _e567 = (*x_1);
let _e569 = (*x_1);
return ((_e566 * _e567) * (3f - (2f * _e569)));
}
fn gyH_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e556 = (*p_2);
let _e559 = fract((_e556.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
let _e564 = (_e559 + vec3(dot(_e559, (_e559.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
return fract(((_e564.xx + _e564.yz) * _e564.zy));
}
fn gyHeap_f(q_1: ptr<function, vec2<f32>>, hs: ptr<function, vec2<f32>>, bend: ptr<function, f32>, fill: ptr<function, f32>, seed: ptr<function, f32>, px: ptr<function, f32>, lift: ptr<function, f32>) {
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var a_2: vec2<f32>;
var e: vec2<f32>;
var s_1: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var phi_6443_: f32;
var phi_6442_: i32;
var phi_6446_: f32;
var phi_6444_: i32;
var phi_798_: bool;
var phi_6454_: f32;
var local: f32;
var local_1: f32;
gyZ = -0.15f;
gyCov = 0f;
gyId = 0.5f;
gyN = vec2<f32>(0f, 0f);
gyO = 0f;
phi_6443_ = -1f;
phi_6442_ = 0i;
loop {
let _e577 = phi_6443_;
let _e579 = phi_6442_;
local = _e577;
if (_e579 < 2i) {
let _e581 = f32(_e579);
let _e582 = (*q_1);
let _e584 = (_e582 + (vec2<f32>(0.47f, 0.53f) * _e581));
phi_6446_ = _e577;
phi_6444_ = 0i;
loop {
let _e588 = phi_6446_;
let _e590 = phi_6444_;
local_1 = _e588;
if (_e590 < 4i) {
let _e598 = (floor((_e584 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e590 & 1i)), f32((_e590 >> u32(1i)))));
let _e599 = (*seed);
param_7 = ((_e598 + vec2(_e599)) + vec2((_e581 * 37.3f)));
let _e605 = gyH_f((&param_7));
h_1 = _e605;
let _e607 = h_1[0u];
let _e610 = h_1[1u];
let _e613 = fract(((_e607 * 91.7f) + (_e610 * 37.1f)));
let _e616 = (*fill);
param_8 = (_e613 - 0.06f);
param_9 = (_e613 + 0.06f);
param_10 = ((_e616 * 1.12f) - 0.06f);
let _e619 = gyS_f((&param_8), (&param_9), (&param_10));
if (_e619 <= 0f) {
phi_6454_ = _e588;
continue;
}
let _e625 = (((_e584 - _e598) - vec2<f32>(0.5f, 0.5f)) - ((_e605 - vec2<f32>(0.5f, 0.5f)) * 0.42f));
let _e627 = (_e605.yx - vec2<f32>(0.5f, 0.5f));
let _e631 = (_e627 / vec2(max(length(_e627), 0.01f)));
a_2 = _e631;
let _e634 = a_2[1u];
let _e637 = a_2[0u];
e = vec2<f32>(dot(_e625, _e631), dot(_e625, vec2<f32>(-(_e634), _e637)));
let _e641 = (*bend);
let _e643 = e[0u];
let _e644 = e[0u];
let _e649 = e[1u];
e[1u] = (_e649 + (_e641 * ((_e643 * _e644) - 0.2f)));
let _e651 = (*hs);
let _e657 = e;
let _e658 = (_e657 / ((_e651 * (0.75f + (0.2f * _e613))) * sqrt(_e619)));
e = _e658;
let _e659 = length(_e658);
let _e661 = h_1[1u];
let _e664 = (*lift);
let _e666 = (((_e581 * 0.3f) + (0.35f * _e661)) + (_e664 * _e613));
let _e669 = (*hs)[1u];
let _e671 = (*px);
let _e674 = clamp(((((1f - _e659) * _e669) / _e671) + 0.5f), 0f, 1f);
let _e675 = gyL;
let _e677 = (_e625 - (_e675 * 0.15f));
let _e679 = a_2[1u];
let _e681 = a_2[0u];
s_1 = vec2<f32>(dot(_e677, _e631), dot(_e677, vec2<f32>(-(_e679), _e681)));
let _e685 = (*bend);
let _e687 = s_1[0u];
let _e688 = s_1[0u];
let _e693 = s_1[1u];
s_1[1u] = (_e693 + (_e685 * ((_e687 * _e688) - 0.2f)));
let _e697 = s_1;
let _e698 = (*hs);
param_11 = 0.9f;
param_12 = 0.55f;
param_13 = length((_e697 / _e698));
let _e701 = gyS_f((&param_11), (&param_12), (&param_13));
let _e705 = (_e674 > 0f);
phi_798_ = _e705;
if _e705 {
let _e706 = gyZ;
phi_798_ = (_e666 > (_e706 - 0.12f));
}
let _e710 = phi_798_;
if _e710 {
let _e717 = e[0u];
let _e720 = (*hs)[0u];
let _e721 = (*hs)[1u];
let _e725 = a_2[1u];
let _e727 = a_2[0u];
let _e729 = e[1u];
let _e732 = gyZ;
gyZ = mix(_e732, (_e666 + (0.4f * sqrt(max((1f - (_e659 * _e659)), 0f)))), _e674);
let _e734 = gyN;
gyN = mix(_e734, (((_e631 * _e717) / vec2((_e720 / _e721))) + (vec2<f32>(-(_e725), _e727) * _e729)), vec2(_e674));
let _e737 = gyId;
let _e739 = h_1[0u];
gyId = mix(_e737, fract(((_e613 * 7.7f) + _e739)), _e674);
let _e743 = gyCov;
gyCov = max(_e743, _e674);
}
phi_6454_ = max(_e588, ((((_e666 + 0.75f) * _e619) * _e701) - 0.5f));
continue;
} else {
break;
}
continuing {
let _e746 = phi_6454_;
phi_6446_ = _e746;
phi_6444_ = (_e590 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e756 = local_1;
phi_6443_ = _e756;
phi_6442_ = (_e579 + 1i);
}
}
let _e749 = gyZ;
let _e751 = local;
param_14 = 0.02f;
param_15 = 0.3f;
param_16 = (_e751 - _e749);
let _e753 = gyS_f((&param_14), (&param_15), (&param_16));
gyO = _e753;
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_329_: bool;
var phi_336_: bool;
var phi_343_: bool;
let _e557 = (*uv)[0u];
let _e558 = (_e557 < 0f);
phi_329_ = _e558;
if !(_e558) {
let _e560 = (*uv)[0u];
phi_329_ = (_e560 > 1f);
}
let _e563 = phi_329_;
phi_336_ = _e563;
if !(_e563) {
let _e566 = (*uv)[1u];
phi_336_ = (_e566 < 0f);
}
let _e569 = phi_336_;
phi_343_ = _e569;
if !(_e569) {
let _e572 = (*uv)[1u];
phi_343_ = (_e572 > 1f);
}
let _e575 = phi_343_;
if _e575 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e576 = (*uv);
let _e577 = textureSample(uMapT, uMapS, _e576);
return _e577;
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e556 = (*a_3);
let _e557 = cos(_e556);
let _e558 = (*a_3);
let _e559 = sin(_e558);
return mat2x2<f32>(vec2<f32>(_e557, -(_e559)), vec2<f32>(_e559, _e557));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e561 = (*p_3);
let _e562 = floor(_e561);
let _e563 = (*p_3);
let _e564 = fract(_e563);
f = ((_e564 * _e564) * (vec2<f32>(3f, 3f) - (_e564 * 2f)));
param_17 = _e562;
let _e569 = hash21_f((&param_17));
param_18 = (_e562 + vec2<f32>(1f, 0f));
let _e571 = hash21_f((&param_18));
let _e573 = f[0u];
param_19 = (_e562 + vec2<f32>(0f, 1f));
let _e576 = hash21_f((&param_19));
param_20 = (_e562 + vec2<f32>(1f, 1f));
let _e578 = hash21_f((&param_20));
let _e579 = f[0u];
let _e582 = f[1u];
return mix(mix(_e569, _e571, _e573), mix(_e576, _e578, _e579), _e582);
}
fn gyMud_f(g: ptr<function, vec2<f32>>, fine: ptr<function, f32>, bump: ptr<function, f32>) -> vec3<f32> {
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var u: vec2<f32>;
var h_2: vec2<f32>;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
let _e577 = (*g);
param_21 = ((_e577 * 1.1f) + vec2<f32>(3f, 3f));
let _e580 = noise_f((&param_21));
let _e581 = (*g);
let _e582 = (*g);
param_22 = ((_e582 * 1.7f) + vec2<f32>(9f, 9f));
let _e585 = noise_f((&param_22));
param_23 = 0.3f;
let _e589 = rot_f((&param_23));
param_24 = (((_e581 + (vec2<f32>(_e580, _e585) * 0.5f)) * _e589) * vec2<f32>(3f, 13f));
let _e592 = noise_f((&param_24));
let _e593 = (*g);
param_25 = (_e593 * 43f);
let _e595 = noise_f((&param_25));
let _e596 = (_e592 - 0.5f);
let _e598 = (*fine);
let _e605 = (*fine);
(*bump) = ((((_e596 * 0.28f) * _e598) + ((_e580 - 0.5f) * 0.25f)) + (((_e595 - 0.5f) * 0.12f) * _e605));
let _e613 = (*fine);
let _e616 = (mix(vec3<f32>(0.37f, 0.255f, 0.165f), vec3<f32>(0.47f, 0.345f, 0.235f), vec3(_e580)) * ((0.84f + (0.14f * _e592)) + ((0.2f * _e595) * _e613)));
let _e620 = given.uOwn[5i];
let _e624 = mix(_e616, mix(_e616, vec3<f32>(0.66f, 0.63f, 0.58f), vec3<f32>(0.85f, 0.85f, 0.85f)), vec3(clamp(-(_e620), 0f, 1f)));
let _e629 = (*g);
param_26 = ((_e629 * 2.3f) + vec2<f32>(9f, 9f));
let _e632 = noise_f((&param_26));
param_27 = 0.014f;
param_28 = 0f;
param_29 = abs(((_e632 - 0.5f) + (0.1f * _e596)));
let _e637 = gyS_f((&param_27), (&param_28), (&param_29));
param_30 = 0.5f;
param_31 = 0.65f;
param_32 = _e580;
let _e639 = gyS_f((&param_30), (&param_31), (&param_32));
let _e641 = (*fine);
let _e645 = (*g);
let _e646 = (_e645 * 9f);
u = _e646;
let _e647 = floor(_e646);
param_33 = _e647;
let _e648 = gyH_f((&param_33));
h_2 = _e648;
let _e649 = u;
let _e656 = h_2[0u];
param_34 = (_e656 * 6.3f);
let _e658 = rot_f((&param_34));
u = ((((_e649 - _e647) - vec2<f32>(0.5f, 0.5f)) - ((_e648 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * _e658);
let _e661 = u[1u];
let _e663 = u[0u];
let _e665 = u[0u];
let _e670 = u[0u];
let _e674 = h_2[1u];
param_35 = 0.02f;
param_36 = -0.005f;
param_37 = max((abs((_e661 + ((0.4f * _e663) * _e665))) - 0.016f), ((abs(_e670) - 0.05f) - (0.24f * _e674)));
let _e678 = gyS_f((&param_35), (&param_36), (&param_37));
let _e679 = h_2[1u];
let _e685 = (*fine);
return mix((mix(_e624, (_e624 * vec3<f32>(0.42f, 0.2f, 0.15f)), vec3(clamp(_e620, 0f, 1f))) * (1f - (((0.45f * _e637) * _e639) * _e641))), vec3<f32>(0.62f, 0.48f, 0.27f), vec3((((_e678 * step(0.5f, fract((_e679 * 37f)))) * 0.6f) * _e685)));
}
fn gyWinnow_f(p0_: ptr<function, vec2<f32>>) -> vec3<f32> {
var p_4: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var dq: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var sh: vec2<f32>;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec2<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: vec2<f32>;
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
var c0_: vec2<f32>;
var pm: vec2<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var pc: vec4<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var bq: vec2<f32>;
var param_139: f32;
var bo: vec2<f32>;
var bs: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var o: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: f32;
var id: vec2<f32>;
var h_3: vec2<f32>;
var param_187: vec2<f32>;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: i32;
var y: vec3<f32>;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var id_1: vec2<f32>;
var h_4: vec2<f32>;
var param_201: vec2<f32>;
var c_8: vec2<f32>;
var at: vec3<f32>;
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
var d: vec2<f32>;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var phi_6730_: f32;
var phi_3915_: bool;
var phi_6736_: vec3<f32>;
var phi_6734_: vec2<f32>;
var phi_6739_: vec3<f32>;
var phi_6740_: vec3<f32>;
var phi_6742_: vec3<f32>;
var phi_6745_: vec3<f32>;
var phi_4479_: bool;
var phi_6746_: vec2<f32>;
var phi_6748_: vec3<f32>;
var phi_6751_: vec3<f32>;
var phi_6749_: vec3<f32>;
var phi_6752_: vec3<f32>;
var phi_6757_: vec3<f32>;
var phi_6753_: i32;
var phi_6756_: vec3<f32>;
var phi_6755_: vec3<f32>;
var phi_6754_: i32;
var phi_6762_: vec3<f32>;
var phi_6758_: i32;
var phi_6763_: f32;
var phi_6769_: vec3<f32>;
var phi_6767_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
let _e763 = given.uOwn[4i];
let _e771 = gyThin;
let _e773 = (((1f + (0.28f * max(_e763, 0f))) - (0.36f * max(-(_e763), 0f))) + (0.8f * _e771));
let _e774 = gyPx;
let _e775 = (_e774 * _e773);
let _e776 = (*p0_);
let _e780 = gyThin;
let _e782 = ((vec2<f32>(-0.02f, -0.1f) + ((_e776 - vec2<f32>(-0.02f, -0.1f)) * _e773)) + (vec2<f32>(0.13f, -0.06f) * _e780));
p_4 = _e782;
param_38 = (floor((_e782 * 150f)) + vec2<f32>(300f, 300f));
let _e786 = gyH_f((&param_38));
let _e789 = given.uCue;
let _e793 = given.uTravel;
let _e797 = gySun;
let _e798 = (_e797 * 0.62f);
let _e800 = p_4[1u];
let _e803 = p_4[0u];
let _e807 = p_4[0u];
param_39 = vec2<f32>((_e807 * 45f), 1f);
let _e810 = noise_f((&param_39));
let _e813 = p_4[0u];
param_40 = vec2<f32>((_e813 * 8f), 2f);
let _e816 = noise_f((&param_40));
let _e818 = (((((_e800 - 0.37f) + (0.1f * _e803)) + (0.03f * sin((_e793 * 0.012f)))) + (0.014f * _e810)) + (0.035f * _e816));
param_41 = 0.008f;
param_42 = -0.008f;
param_43 = _e818;
let _e819 = gyS_f((&param_41), (&param_42), (&param_43));
let _e820 = p_4[0u];
let _e824 = p_4[1u];
dq = vec2<f32>((abs((_e820 + 0.17f)) - 0.43f), (_e824 - 0.33f));
let _e829 = given.uOwn[7i];
let _e830 = (_e829 > 0f);
if _e830 {
let _e832 = dq;
dq = (_e832 - (vec2<f32>(1.4f, 1f) * _e829));
}
let _e834 = (_e829 < 0f);
if _e834 {
let _e836 = p_4[1u];
let _e841 = p_4[0u];
param_44 = vec2<f32>((_e841 * 3.1f), 5f);
let _e844 = noise_f((&param_44));
let _e848 = p_4[0u];
param_45 = vec2<f32>((_e848 * 17f), 5f);
let _e851 = noise_f((&param_45));
param_46 = -(_e775);
param_47 = _e775;
param_48 = (((_e836 - mix(0.8f, -0.3f, max(-(_e829), 0f))) - (0.09f * (_e844 - 0.5f))) - (0.03f * (_e851 - 0.5f)));
let _e855 = gyS_f((&param_46), (&param_47), (&param_48));
phi_6730_ = _e855;
} else {
phi_6730_ = 0f;
}
let _e857 = phi_6730_;
let _e859 = dq[0u];
let _e861 = dq[1u];
let _e862 = max(_e859, _e861);
let _e863 = dq[0u];
let _e865 = dq[1u];
let _e867 = max((_e863 - 0.045f), (_e865 - 0.05f));
let _e868 = p_4[0u];
let _e872 = dq[1u];
param_49 = 0.02f;
param_50 = -0.006f;
param_51 = max((abs((_e868 + 0.2f)) - 0.475f), (_e872 - 0.05f));
let _e875 = gyS_f((&param_49), (&param_50), (&param_51));
let _e879 = -(_e775);
let _e880 = (_e867 > _e879);
phi_3915_ = _e880;
if _e880 {
let _e881 = p_4[1u];
phi_3915_ = (_e881 > -0.27f);
}
let _e884 = phi_3915_;
phi_6736_ = vec3<f32>(0f, 0f, 0f);
if _e884 {
param_52 = ((_e782 * 2.3f) + vec2<f32>(7f, 7f));
param_53 = 1f;
let _e887 = gyMud_f((&param_52), (&param_53), (&param_54));
let _e888 = param_54;
let _e891 = given.uOwn[5i];
let _e901 = gySky;
let _e905 = gySun;
phi_6736_ = ((_e887 * (1.4f - (0.2f * clamp(-(_e891), 0f, 1f)))) * ((((_e798 * (_e819 * (1f - (0.8f * _e875)))) * (0.95f + (1.2f * _e888))) + (_e901 * (1f + _e888))) + (_e905 * vec3<f32>(0.1f, 0.08f, 0.05f))));
}
let _e910 = phi_6736_;
let _e911 = dq[0u];
let _e912 = dq[1u];
if (_e911 > (_e912 - 0.02f)) {
let _e915 = p_4[0u];
let _e917 = p_4[1u];
phi_6734_ = vec2<f32>((_e915 * 120f), (_e917 * 5f));
} else {
let _e920 = p_4[0u];
let _e922 = p_4[1u];
phi_6734_ = vec2<f32>((_e920 * 5f), (_e922 * 120f));
}
let _e926 = phi_6734_;
param_55 = _e926;
let _e927 = noise_f((&param_55));
param_56 = 0.008f;
param_57 = -0.008f;
param_58 = _e818;
let _e930 = gyS_f((&param_56), (&param_57), (&param_58));
let _e935 = gySky;
param_59 = 0.014f;
param_60 = 0f;
param_61 = _e862;
let _e938 = gyS_f((&param_59), (&param_60), (&param_61));
param_62 = _e775;
param_63 = _e879;
param_64 = _e867;
let _e942 = gyS_f((&param_62), (&param_63), (&param_64));
let _e943 = (1f - _e857);
let _e946 = mix(_e910, ((mix(vec3<f32>(0.13f, 0.07f, 0.04f), vec3<f32>(0.33f, 0.21f, 0.13f), vec3(_e927)) * (((_e798 * _e930) * (0.8f + (0.5f * _e927))) + _e935)) * (1f - (0.5f * _e938))), vec3((_e942 * _e943)));
let _e947 = max(_e829, 0f);
phi_6739_ = _e946;
if _e834 {
let _e948 = p_4[0u];
param_65 = vec2<f32>(((_e948 * 1.7f) + 3f), 1f);
let _e952 = noise_f((&param_65));
let _e955 = p_4[0u];
param_66 = vec2<f32>((_e955 * 8f), 4f);
let _e958 = noise_f((&param_66));
let _e961 = p_4[0u];
param_67 = vec2<f32>(((_e961 * 2.6f) + 9f), 7f);
let _e965 = noise_f((&param_67));
let _e968 = gyFog;
let _e970 = gyFog;
let _e971 = gySky;
param_68 = -0.1f;
param_69 = 0.6f;
let _e974 = p_4[1u];
param_70 = _e974;
let _e975 = gyS_f((&param_68), (&param_69), (&param_70));
let _e978 = gyFog;
let _e979 = gySky;
let _e983 = p_4[1u];
param_71 = _e775;
param_72 = _e879;
param_73 = (_e983 - ((-0.02f + (0.09f * _e952)) + (0.02f * _e958)));
let _e985 = gyS_f((&param_71), (&param_72), (&param_73));
let _e988 = gyFog;
let _e989 = gySun;
let _e990 = gySky;
let _e995 = p_4[1u];
param_74 = _e775;
param_75 = _e879;
param_76 = (_e995 - (-0.12f + (0.07f * _e965)));
let _e997 = gyS_f((&param_74), (&param_75), (&param_76));
phi_6739_ = mix(_e946, mix(mix(mix((_e968 * 1.02f), mix(_e970, (_e971 * 2.4f), vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(_e975)), (mix(_e978, (_e979 * 1.6f), vec3<f32>(0.45f, 0.45f, 0.45f)) * 0.8f), vec3(_e985)), (mix(_e988, (vec3<f32>(0.2f, 0.17f, 0.12f) * (_e989 + _e990)), vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.8f), vec3(_e997)), vec3(_e857));
}
let _e1003 = phi_6739_;
param_77 = _e775;
param_78 = _e879;
param_79 = _e862;
let _e1004 = gyS_f((&param_77), (&param_78), (&param_79));
let _e1005 = (_e1004 * _e943);
let _e1006 = p_4[1u];
let _e1008 = p_4[0u];
let _e1013 = p_4[0u];
param_80 = vec2<f32>((_e1013 * 26f), 3f);
let _e1016 = noise_f((&param_80));
let _e1019 = p_4[0u];
let _e1021 = p_4[1u];
let _e1024 = p_4[1u];
param_81 = vec2<f32>(((_e1019 * 70f) + (12f * _e1021)), (_e1024 * 4f));
let _e1027 = noise_f((&param_81));
param_82 = 0.03f;
param_83 = -0.12f;
param_84 = (((_e1006 + 0.08f) + (0.05f * sin((_e1008 * 9f)))) + (0.05f * _e1016));
let _e1029 = gyS_f((&param_82), (&param_83), (&param_84));
let _e1031 = (vec3<f32>(0.014f, 0.009f, 0.008f) + ((vec3<f32>(0.05f, 0.027f, 0.011f) * _e1027) * _e1029));
phi_6740_ = _e1031;
if _e830 {
param_85 = 0.5f;
let _e1033 = rot_f((&param_85));
sh = ((_e782 - vec2<f32>(0.1f, 0f)) * _e1033);
let _e1036 = sh[0u];
let _e1038 = sh[0u];
let _e1042 = sh[0u];
let _e1045 = sh[1u];
let _e1048 = given.uTime;
param_86 = vec2<f32>((_e1042 * 14f), ((_e1045 * 0.8f) + (_e1048 * 0.02f)));
let _e1052 = noise_f((&param_86));
param_87 = -0.55f;
param_88 = 0.5f;
let _e1056 = p_4[1u];
param_89 = _e1056;
let _e1057 = gyS_f((&param_87), (&param_88), (&param_89));
let _e1064 = given.uMid;
phi_6740_ = (mix(_e1031, vec3<f32>(0.012f, 0.012f, 0.016f), vec3(_e947)) + (((vec3<f32>(0.17f, 0.14f, 0.1f) * _e947) * ((exp(((-(_e1036) * _e1038) * 26f)) * (0.65f + (0.35f * _e1052))) * _e1057)) * (0.6f + (0.5f * _e1064))));
}
let _e1070 = phi_6740_;
let _e1071 = gySun;
let _e1076 = mix(_e1003, (_e1070 * ((_e1071 * vec3<f32>(0.8333333f, 0.8333333f, 0.8333333f)) + vec3<f32>(0.12f, 0.12f, 0.12f))), vec3(_e1005));
let _e1077 = p_4[1u];
let _e1079 = p_4[0u];
param_90 = vec2<f32>((_e1079 * 30f), 0f);
let _e1082 = noise_f((&param_90));
param_91 = _e775;
param_92 = _e879;
param_93 = ((_e1077 + 0.255f) + (0.006f * _e1082));
let _e1085 = gyS_f((&param_91), (&param_92), (&param_93));
phi_6745_ = _e1076;
if (_e1085 > 0f) {
let _e1087 = p_4[1u];
let _e1090 = (0.16f / max((-0.095f - _e1087), 0.02f));
let _e1091 = p_4[0u];
param_94 = 2.2f;
param_95 = 0.7f;
param_96 = _e1090;
let _e1095 = gyS_f((&param_94), (&param_95), (&param_96));
param_97 = (vec2<f32>((_e1091 * _e1090), _e1090) * 2.2f);
param_98 = _e1095;
let _e1096 = gyMud_f((&param_97), (&param_98), (&param_99));
let _e1097 = param_99;
param_100 = 0.35f;
let _e1099 = rot_f((&param_100));
param_101 = ((_e782 * _e1099) * vec2<f32>(34f, 190f));
let _e1102 = noise_f((&param_101));
param_102 = -0.3f;
let _e1103 = rot_f((&param_102));
param_103 = ((_e782 * _e1103) * vec2<f32>(40f, 220f));
let _e1106 = noise_f((&param_103));
param_104 = 0.72f;
param_105 = 0.85f;
param_106 = max(_e1102, _e1106);
let _e1108 = gyS_f((&param_104), (&param_105), (&param_106));
let _e1110 = p_4[1u];
param_107 = 0.05f;
param_108 = -0.2f;
param_109 = (_e1110 + 0.5f);
let _e1112 = gyS_f((&param_107), (&param_108), (&param_109));
let _e1119 = gySky;
param_110 = -0.31f;
param_111 = -0.255f;
let _e1123 = p_4[1u];
param_112 = _e1123;
let _e1124 = gyS_f((&param_110), (&param_111), (&param_112));
let _e1130 = (_e782 - vec2<f32>(-0.2f, -0.36f));
let _e1131 = dot(_e1130, _e1130);
let _e1139 = (((((_e1096 * 1.4f) + ((vec3<f32>(0.22f, 0.16f, 0.07f) * _e1108) * (1f - _e1112))) * ((_e798 * (0.9f + (0.5f * _e1097))) + _e1119)) * (1f - (((0.75f * _e1005) * _e1124) * (1f - _e947)))) * (1f - (_e947 * (1f - (0.9f * exp((_e1131 * -6f)))))));
phi_6742_ = _e1139;
if _e834 {
let _e1140 = gyFog;
param_113 = -0.4f;
param_114 = -0.25f;
let _e1145 = p_4[1u];
param_115 = _e1145;
let _e1146 = gyS_f((&param_113), (&param_114), (&param_115));
phi_6742_ = mix(_e1139, (_e1140 * 0.8f), vec3(((0.7f * max(-(_e829), 0f)) * _e1146)));
}
let _e1151 = phi_6742_;
phi_6745_ = mix(_e1076, _e1151, vec3(_e1085));
}
let _e1155 = phi_6745_;
let _e1158 = given.uOwn[1i];
let _e1165 = mix(mix(vec3<f32>(0.95f, 0.58f, 0.15f), vec3<f32>(0.9f, 0.86f, 0.76f), vec3(clamp(-(_e1158), 0f, 1f))), vec3<f32>(0.17f, 0.075f, 0.09f), vec3(clamp(_e1158, 0f, 1f)));
let _e1168 = given.uOwn[3i];
let _e1173 = given.uOwn[6i];
let _e1175 = max(-(_e1173), 0f);
let _e1176 = max(_e1173, 0f);
let _e1178 = (0.33f + (0.36f * _e1175));
let _e1180 = ((0.2f + (0.035f * _e1168)) + (0.3f * _e1175));
c0_ = ((_e782 - vec2<f32>(-0.2f, -0.37f)) - (vec2<f32>(0.08f, -0.03f) * _e1175));
pm = _e782;
let _e1184 = (_e1173 > 0f);
phi_4479_ = _e1184;
if _e1184 {
let _e1185 = p_4[0u];
phi_4479_ = (_e1185 < -0.2f);
}
let _e1188 = phi_4479_;
if _e1188 {
let _e1189 = p_4[0u];
pm[0u] = (-0.4f - _e1189);
}
let _e1193 = pm[0u];
let _e1194 = p_4[0u];
let _e1196 = select(_e1176, 1f, (_e1193 == _e1194));
let _e1197 = pm[0u];
let _e1198 = p_4[0u];
let _e1200 = select(1f, 0f, (_e1197 == _e1198));
let _e1203 = c0_[0u];
let _e1208 = c0_[1u];
param_116 = 0.12f;
param_117 = -0.1f;
param_118 = (length(vec2<f32>(((_e1203 + 0.17f) / (_e1178 * 1.25f)), (_e1208 * 14.705881f))) - 1f);
let _e1213 = gyS_f((&param_116), (&param_117), (&param_118));
let _e1216 = (_e1155 * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(0.66f, 0.62f, 0.55f) * _e1085) * _e1213)));
let _e1217 = c0_[0u];
let _e1218 = c0_[0u];
let _e1225 = c0_[1u];
let _e1227 = c0_[1u];
let _e1228 = c0_[0u];
let _e1229 = c0_[0u];
let _e1241 = (min(((_e1180 * (1.09f - (sqrt(((_e1217 * _e1218) + 0.0012f)) / _e1178))) - _e1225), (_e1227 + (sqrt(max((1f - ((_e1228 * _e1229) / (_e1178 * _e1178))), 0f)) * 0.052f))) + (0.004f * (_e786.x - 0.5f)));
let _e1242 = c0_[0u];
let _e1244 = c0_[1u];
let _e1250 = max((length(vec2<f32>((_e1242 / _e1178), ((_e1244 - 0.01f) * 16.666668f))) - 1f), 0f);
let _e1255 = ((0.5f * exp((_e1250 * -3.4f))) * _e1085);
phi_6748_ = _e1216;
if ((_e1241 > -0.01f) || (_e1255 > 0.05f)) {
let _e1259 = c0_[1u];
let _e1262 = (1f - clamp((_e1259 / _e1180), 0f, 1f));
let _e1265 = c0_[0u];
let _e1267 = clamp((_e1265 / max((_e1178 * _e1262), 0.02f)), -0.96f, 0.96f);
let _e1270 = sqrt((1f - (_e1267 * _e1267)));
param_119 = _e879;
param_120 = _e775;
param_121 = _e1241;
let _e1271 = gyS_f((&param_119), (&param_120), (&param_121));
let _e1272 = (_e1271 > 0.5f);
if _e1272 {
let _e1273 = c0_[0u];
let _e1275 = c0_[1u];
phi_6746_ = vec2<f32>((_e1273 * 117.64705f), ((_e1275 + ((_e1270 * 0.05f) * _e1262)) * 151.51515f));
} else {
phi_6746_ = (_e782 * vec2<f32>(117.64705f, 166.66667f));
}
let _e1283 = phi_6746_;
let _e1284 = c0_[0u];
let _e1291 = c0_[1u];
param_122 = vec2<f32>(clamp((0.5f + ((_e1284 * 1.35f) / (1f + (1.1f * _e1175)))), 0f, 1f), clamp((0.9f - (((_e1291 + 0.04f) * 3.6f) / (1f + (1.5f * _e1175)))), 0f, 1f));
let _e1300 = piece_f((&param_122));
pc = _e1300;
param_123 = _e1283;
param_124 = vec2<f32>(0.58f, 0.38f);
param_125 = 0f;
param_126 = select(_e1255, 1.1f, _e1272);
param_127 = 3f;
param_128 = (_e775 * 117.64705f);
param_129 = 0f;
gyHeap_f((&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
let _e1306 = pc[3u];
let _e1310 = pc[3u];
let _e1313 = given.uEnergy;
param_130 = (_e1165 * 0.88f);
param_131 = (_e1300.xyz / vec3(max(_e1306, 0.05f)));
param_132 = ((_e1310 * 0.55f) * (0.3f + _e1313));
let _e1316 = gyDye_f((&param_130), (&param_131), (&param_132));
let _e1317 = gyId;
param_133 = -0.1f;
param_134 = 0.6f;
let _e1321 = gyZ;
param_135 = _e1321;
let _e1322 = gyS_f((&param_133), (&param_134), (&param_135));
let _e1326 = given.uKeys;
param_136 = 0.94f;
param_137 = 0.97f;
let _e1328 = gyId;
param_138 = _e1328;
let _e1329 = gyS_f((&param_136), (&param_137), (&param_138));
let _e1338 = gyN[0u];
let _e1340 = gyCov;
let _e1347 = gyO;
let _e1351 = gySky;
let _e1355 = gyCov;
phi_6748_ = mix(_e1216, ((((_e1316 * (0.7f + (0.55f * _e1317))) * mix(0.4f, 1.1f, _e1322)) * (1f + ((1.5f * _e1326) * _e1329))) * (((_e798 * mix(1f, (clamp((dot(vec3<f32>((_e1267 * 0.62f), 0.72f, (_e1270 * 0.62f)), vec3<f32>(0.7f, 0.5f, 0.4f)) + ((0.3f * _e1338) * _e1340)), 0f, 1f) * 1.35f), _e1271)) * (1f - (0.5f * _e1347))) + (_e1351 * 0.8f))), vec3(max(_e1271, _e1355)));
}
let _e1360 = phi_6748_;
let _e1362 = given.uTime;
let _e1374 = ((vec2<f32>(0.68f, ((-0.2f + (sin((_e1362 * 0.5235988f)) * 0.012f)) + (0.2f * (_e789 * (1f - _e789))))) + (vec2<f32>(0.6f, 0.32f) * _e1175)) + (vec2<f32>(-0.06f, 0f) * _e1176));
let _e1375 = pm;
param_139 = 0.3f;
let _e1377 = rot_f((&param_139));
let _e1378 = ((_e1375 - _e1374) * _e1377);
bq = _e1378;
let _e1379 = (_e1378 * vec2<f32>(2.9411764f, 2.9411764f));
bo = _e1379;
gyFrom = (_e1374 + vec2<f32>(-0.27f, 0.03f));
gyTo = (vec2<f32>(-0.2f, -0.37f) + vec2<f32>((0.08f * _e1175), (_e1180 - (0.02f * _e1175))));
let _e1387 = bo[0u];
let _e1389 = bo[1u];
let _e1392 = length(vec2<f32>(_e1387, (_e1389 * 3.3333333f)));
let _e1393 = bo[0u];
let _e1394 = bo[1u];
let _e1398 = length(vec2<f32>(_e1393, ((_e1394 + 0.02f) * 1.923077f)));
let _e1399 = bo[1u];
let _e1401 = bo[0u];
let _e1403 = atan2((_e1399 * 3.3333333f), (_e1401 + 0.0001f));
param_140 = -0.15f;
let _e1405 = rot_f((&param_140));
bs = ((_e1379 + vec2<f32>(0.25f, 0.3f)) * _e1405);
let _e1408 = bs[0u];
let _e1410 = bs[1u];
param_141 = 1.15f;
param_142 = 0.85f;
param_143 = length(vec2<f32>(_e1408, (_e1410 * 3.030303f)));
let _e1414 = gyS_f((&param_141), (&param_142), (&param_143));
let _e1423 = (_e1360 * (1f - (((0.5f * _e1414) * (1f - (max(_e1005, _e857) * (1f - _e1085)))) * _e1196)));
let _e1424 = bo[1u];
phi_6751_ = _e1423;
if (((_e1424 < 0f) && (_e1398 < 1.05f)) && (_e1392 > 0.9f)) {
let _e1430 = bo[1u];
let _e1432 = bo[0u];
let _e1442 = gySky;
let _e1444 = bo[0u];
let _e1450 = gySun;
param_144 = (_e775 * 3f);
param_145 = (_e775 * -3f);
param_146 = (_e1398 - 1f);
let _e1457 = gyS_f((&param_144), (&param_145), (&param_146));
phi_6751_ = mix(_e1423, ((vec3<f32>(0.5f, 0.33f, 0.17f) * (0.7f + ((0.3f * sin((atan2((_e1430 * 2f), _e1432) * 46f))) * sin((_e1398 * 60f))))) * (((_e1442 * 1.1f) + (_e798 * (0.1f + (0.25f * clamp(_e1444, 0f, 1f))))) + (_e1450 * 0.1f))), vec3((_e1457 * _e1196)));
}
let _e1462 = phi_6751_;
phi_6752_ = _e1462;
if (_e1392 < 1.06f) {
let _e1465 = (_e1392 * 15f);
param_147 = 0.8f;
param_148 = -0.9f;
let _e1478 = bo[0u];
param_149 = _e1478;
let _e1479 = gyS_f((&param_147), (&param_148), (&param_149));
let _e1483 = gySky;
let _e1485 = ((vec3<f32>(0.68f, 0.45f, 0.22f) * ((0.75f + (0.22f * sin(((_e1403 * 46f) + (floor(_e1465) * 3.1415927f))))) + (0.25f * abs((fract(_e1465) - 0.5f))))) * ((_e798 * (0.5f + (0.4f * _e1479))) + _e1483));
let _e1486 = bo[0u];
let _e1488 = bo[1u];
let _e1497 = ((length(vec2<f32>((_e1486 + 0.25f), ((_e1488 + 0.02f) * 4.5454545f))) - 0.62f) + (0.05f * sin((_e1403 * 6f))));
phi_6749_ = _e1485;
if (_e1497 < 0.1f) {
let _e1500 = bq[0u];
let _e1502 = bq[1u];
param_150 = 0.1f;
param_151 = -0.1f;
param_152 = _e1497;
let _e1506 = gyS_f((&param_150), (&param_151), (&param_152));
param_153 = (vec2<f32>(_e1500, (_e1502 * 2.1f)) * vec2<f32>(105.26316f, 105.26316f));
param_154 = vec2<f32>(0.56f, 0.36f);
param_155 = 0f;
param_156 = _e1506;
param_157 = 9f;
param_158 = (_e775 * 105.26316f);
param_159 = 0f;
gyHeap_f((&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158), (&param_159));
let _e1508 = gyId;
param_160 = -0.1f;
param_161 = 0.6f;
let _e1512 = gyZ;
param_162 = _e1512;
let _e1513 = gyS_f((&param_160), (&param_161), (&param_162));
let _e1516 = gyO;
let _e1520 = gySky;
let _e1523 = gyCov;
param_163 = 0f;
param_164 = -0.2f;
param_165 = _e1497;
let _e1524 = gyS_f((&param_163), (&param_164), (&param_165));
phi_6749_ = mix(_e1485, (((_e1165 * (0.7f + (0.5f * _e1508))) * mix(0.4f, 1f, _e1513)) * ((_e798 * (1f - (0.5f * _e1516))) + _e1520)), vec3(max(_e1523, _e1524)));
}
let _e1529 = phi_6749_;
param_166 = 0.93f;
param_167 = 0.95f;
param_168 = _e1392;
let _e1530 = gyS_f((&param_166), (&param_167), (&param_168));
param_169 = 0.8f;
param_170 = 0.93f;
param_171 = _e1392;
let _e1531 = gyS_f((&param_169), (&param_170), (&param_171));
let _e1544 = bo[1u];
let _e1547 = gySky;
param_172 = (_e775 * 4f);
param_173 = (_e775 * -4f);
param_174 = (_e1392 - 1.04f);
let _e1555 = gyS_f((&param_172), (&param_173), (&param_174));
phi_6752_ = mix(_e1462, mix((_e1529 * (1f - ((0.35f * _e1531) * (1f - _e1530)))), ((vec3<f32>(0.5f, 0.31f, 0.14f) * (0.75f + (0.35f * sin(((_e1403 * 90f) + (_e1392 * 60f)))))) * ((_e798 * (0.75f + _e1544)) + _e1547)), vec3(_e1530)), vec3((_e1555 * _e1196)));
}
let _e1560 = phi_6752_;
let _e1563 = given.uOwn[2i];
let _e1565 = (1f + (0.7f * _e1563));
let _e1566 = (_e1362 * 0.071428575f);
param_175 = 0.45f;
param_176 = 1f;
let _e1567 = gyFly_f((&param_175), (&param_176));
o = ((_e782 - _e1567.xy) + (vec2<f32>(0.1f, -0.05f) * _e1175));
let _e1573 = o[0u];
let _e1574 = -(_e1573);
let _e1579 = o[1u];
let _e1584 = (((_e1579 + 0.02f) + ((_e1573 * -0.22f) * _e1574)) / (0.035f + (0.25f * max(_e1574, 0f))));
param_177 = -0.16f;
param_178 = 0.12f;
param_179 = _e1574;
let _e1591 = gyS_f((&param_177), (&param_178), (&param_179));
param_180 = 1.2f;
param_181 = 0.1f;
param_182 = _e1574;
let _e1593 = gyS_f((&param_180), (&param_181), (&param_182));
let _e1596 = given.uLow;
let _e1600 = given.uMic;
let _e1608 = max((((((exp(((-(_e1584) * _e1584) * select(0.8f, 2f, (_e1584 > 0f)))) * _e1591) * _e1593) * (((0.62f + (0.35f * _e1596)) + (0.3f * _e1600)) + (0.5f * _e789))) * _e1565) - 0.01f), 0f);
phi_6756_ = _e1560;
if (_e1608 > 0f) {
let _e1610 = (_e1362 * 0.05f);
param_183 = vec2<f32>(((_e1573 * -4f) - _e1610), (_e1584 * 2f));
let _e1615 = noise_f((&param_183));
let _e1617 = (_e1584 + (0.5f * _e1615));
param_184 = vec2<f32>(((_e1573 * -3f) - _e1610), (_e1617 * 4f));
let _e1622 = noise_f((&param_184));
param_185 = vec2<f32>(((_e1573 * -7f) - (_e1362 * 0.1f)), ((_e1617 * 13f) + 9f));
let _e1630 = noise_f((&param_185));
let _e1632 = ((_e1622 * 0.6f) + (_e1630 * 0.4f));
let _e1635 = gySky;
let _e1637 = (mix(_e1165, vec3<f32>(1f, 0.87f, 0.62f), vec3<f32>(0.7f, 0.7f, 0.7f)) * ((_e798 * 1.7f) + _e1635));
phi_6757_ = mix(_e1560, _e1637, vec3(min((_e1608 * (0.1f + ((1.7f * _e1632) * _e1632))), 0.9f)));
phi_6753_ = 0i;
loop {
let _e1646 = phi_6757_;
let _e1648 = phi_6753_;
local_4 = _e1646;
if (_e1648 < 2i) {
let _e1650 = f32(_e1648);
let _e1652 = (44f + (40f * _e1650));
let _e1654 = p_4[0u];
param_186 = (0.3f - (0.52f * _e1650));
let _e1663 = rot_f((&param_186));
let _e1673 = ((((_e782 + vec2<f32>(0f, (0.012f * sin(((_e1362 * 0.4f) + (_e1654 * 5f)))))) * _e1663) * _e1652) + vec2<f32>((fract((((_e1362 * 0.03f) * _e1652) * 0.010309278f)) * 97f), (_e1650 * 7.3f)));
let _e1674 = floor(_e1673);
id = _e1674;
let _e1676 = id[0u];
let _e1682 = id[1u];
param_187 = vec2<f32>((_e1676 - (floor((_e1676 / 97f)) * 97f)), _e1682);
let _e1684 = gyH_f((&param_187));
h_3 = _e1684;
let _e1686 = h_3[0u];
let _e1689 = h_3[1u];
let _e1692 = fract(((_e1686 * 57f) + (_e1689 * 131f)));
let _e1698 = h_3[0u];
let _e1701 = h_3[1u];
param_188 = ((_e1698 * 6.3f) + (0.5f * sin(((_e1362 * 0.5f) + (_e1701 * 9f)))));
let _e1707 = rot_f((&param_188));
let _e1712 = h_3[1u];
let _e1714 = h_3[1u];
param_189 = ((_e775 * _e1652) * 3f);
param_190 = (_e879 * _e1652);
param_191 = ((length((((((_e1673 - _e1674) - vec2<f32>(0.5f, 0.5f)) - ((_e1684 - vec2<f32>(0.5f, 0.5f)) * 0.7f)) * _e1707) * vec2<f32>(1f, 3f))) - 0.04f) - ((0.12f * _e1712) * _e1714));
let _e1721 = gyS_f((&param_189), (&param_190), (&param_191));
param_192 = _e1692;
param_193 = (_e1692 + 0.2f);
param_194 = ((_e1608 * (0.3f + (1.6f * _e1632))) - 0.12f);
let _e1727 = gyS_f((&param_192), (&param_193), (&param_194));
local_3 = mix(_e1646, (_e1637 * 1.25f), vec3(((_e1721 * _e1727) * 0.9f)));
continue;
} else {
break;
}
continuing {
let _e1970 = local_3;
phi_6757_ = _e1970;
phi_6753_ = (_e1648 + 1i);
}
}
let _e1974 = local_4;
phi_6756_ = _e1974;
}
let _e1734 = phi_6756_;
phi_6755_ = _e1734;
phi_6754_ = 0i;
loop {
let _e1736 = phi_6755_;
let _e1738 = phi_6754_;
local_2 = _e1736;
if (_e1738 < 5i) {
let _e1740 = f32(_e1738);
param_195 = _e1738;
let _e1741 = gyLv_f((&param_195));
let _e1743 = gyFrom[0u];
let _e1745 = gyTo[0u];
let _e1750 = gyFrom[0u];
let _e1751 = pm[0u];
let _e1753 = ((_e1750 - _e1751) / ((_e1743 - _e1745) * (0.86f + (0.075f * _e1740))));
if ((_e1753 < -0.05f) || (_e1753 > 1.15f)) {
phi_6767_ = _e1736;
continue;
}
param_196 = _e1753;
param_197 = _e1740;
let _e1757 = gyFly_f((&param_196), (&param_197));
y = _e1757;
param_198 = (_e1753 + 0.02f);
param_199 = _e1740;
let _e1759 = gyFly_f((&param_198), (&param_199));
let _e1763 = normalize((_e1759.xy - _e1757.xy));
let _e1765 = pm[1u];
let _e1767 = y[1u];
let _e1770 = y[2u];
let _e1771 = ((_e1765 - _e1767) / _e1770);
if (abs(_e1771) > 1.3f) {
phi_6767_ = _e1736;
continue;
}
let _e1775 = (54f - (4f * _e1740));
let _e1779 = (fract(((_e1566 * _e1775) * 0.015625f)) * 64f);
param_200 = _e1753;
let _e1780 = band_f((&param_200));
let _e1783 = given.uEnergy;
phi_6762_ = _e1736;
phi_6758_ = 0i;
loop {
let _e1792 = phi_6762_;
let _e1794 = phi_6758_;
local_5 = _e1792;
if (_e1794 < 4i) {
let _e1802 = (floor((vec2<f32>(((_e1753 * _e1775) - _e1779), (_e1771 * 9f)) - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e1794 & 1i)), f32((_e1794 >> u32(1i)))));
id_1 = _e1802;
let _e1804 = id_1[0u];
let _e1810 = id_1[1u];
param_201 = ((vec2<f32>((_e1804 - (floor((_e1804 / 64f)) * 64f)), _e1810) + vec2((_e1740 * 71f))) + vec2((_e1200 * 29f)));
let _e1818 = gyH_f((&param_201));
h_4 = _e1818;
c_8 = ((_e1802 + vec2<f32>(0.5f, 0.5f)) + ((_e1818 - vec2<f32>(0.5f, 0.5f)) * 0.6f));
let _e1824 = c_8[0u];
let _e1826 = ((_e1824 + _e1779) / _e1775);
let _e1828 = c_8[1u];
let _e1829 = (_e1828 * 0.11111111f);
let _e1831 = h_4[0u];
let _e1834 = h_4[1u];
let _e1837 = fract(((_e1831 * 57f) + (_e1834 * 131f)));
let _e1849 = given.uHits;
let _e1850 = ((_e1826 - 1f) + _e1849);
let _e1864 = (((((0.3f + (0.34f * (0.5f + (0.5f * cos((((6.2831855f * (_e1826 - _e1566)) + (_e1740 * 0.5f)) + (_e1200 * 2.3f))))))) + ((0.4f * _e1741) * (0.5f + _e1783))) + ((0.25f * _e1780) * _e1783)) * _e1565) * exp((((_e1828 * -0.11111111f) * _e1829) * 2.4f)));
let _e1865 = (_e1837 - 0.08f);
if (_e1864 < _e1865) {
phi_6769_ = _e1792;
continue;
}
param_202 = _e1826;
param_203 = _e1740;
let _e1867 = gyFly_f((&param_202), (&param_203));
at = _e1867;
param_204 = _e1865;
param_205 = (_e1837 + 0.08f);
param_206 = _e1864;
let _e1869 = gyS_f((&param_204), (&param_205), (&param_206));
param_207 = 0f;
param_208 = 0.05f;
param_209 = _e1826;
let _e1870 = gyS_f((&param_207), (&param_208), (&param_209));
param_210 = 1.06f;
param_211 = 0.97f;
param_212 = _e1826;
let _e1872 = gyS_f((&param_210), (&param_211), (&param_212));
let _e1873 = ((_e1869 * _e1870) * _e1872);
let _e1874 = h_4[1u];
let _e1876 = h_4[1u];
let _e1881 = (((0.0015f + ((0.0023f * _e1874) * _e1876)) + (0.0005f * _e1740)) * _e1873);
phi_6763_ = _e1873;
if _e1184 {
let _e1883 = at[0u];
param_213 = -0.008f;
param_214 = -0.002f;
param_215 = (_e1883 - -0.2f);
let _e1885 = gyS_f((&param_213), (&param_214), (&param_215));
phi_6763_ = (_e1873 * mix(1f, _e1885, min((_e1173 * 4f), 1f)));
}
let _e1891 = phi_6763_;
let _e1892 = pm;
let _e1896 = at[2u];
let _e1899 = ((_e1892 - _e1867.xy) - vec2<f32>(0f, (_e1829 * _e1896)));
let _e1903 = (_e1899 - (_e1763 * clamp(dot(_e1899, _e1763), -0.0035f, 0.0035f)));
d = _e1903;
let _e1909 = given.uKeys;
param_216 = 0.9f;
param_217 = 0.95f;
param_218 = _e1837;
let _e1911 = gyS_f((&param_216), (&param_217), (&param_218));
param_219 = _e1165;
let _e1918 = given.uKind[_e1738];
param_220 = _e1918;
param_221 = (min(_e1741, 1f) * 0.34f);
let _e1919 = gyDye_f((&param_219), (&param_220), (&param_221));
let _e1924 = d[1u];
let _e1932 = gySky;
param_222 = (_e1881 + _e775);
param_223 = max((_e1881 - _e775), 0f);
param_224 = length(_e1903);
let _e1939 = gyS_f((&param_222), (&param_223), (&param_224));
phi_6769_ = mix(_e1792, ((_e1919 * (0.6f + (0.7f * _e1837))) * ((_e798 * ((1.2f + ((0.25f * _e1924) / max(_e1881, 0.001f))) + (1.6f * ((_e1849 * exp(((_e1850 * -5f) * (_e1850 * 5f)))) + ((0.7f * _e1909) * _e1911))))) + _e1932)), vec3(((_e1939 * clamp((_e1891 * 3f), 0f, 1f)) * _e1196)));
continue;
} else {
break;
}
continuing {
let _e1947 = phi_6769_;
phi_6762_ = _e1947;
phi_6758_ = (_e1794 + 1i);
}
}
let _e1983 = local_5;
phi_6767_ = _e1983;
continue;
} else {
break;
}
continuing {
let _e1950 = phi_6767_;
phi_6755_ = _e1950;
phi_6754_ = (_e1738 + 1i);
}
}
let _e1953 = local_2;
return _e1953;
}
fn gyBar_f(p_5: ptr<function, vec2<f32>>, d_1: ptr<function, vec2<f32>>) -> f32 {
let _e557 = (*p_5);
let _e558 = (*d_1);
let _e559 = (*p_5);
let _e560 = (*d_1);
let _e562 = (*d_1);
let _e563 = (*d_1);
return length((_e557 - (_e558 * clamp((dot(_e559, _e560) / dot(_e562, _e563)), 0f, 1f))));
}
fn gyRake_f(g_1: ptr<function, vec2<f32>>) -> f32 {
var dir: vec2<f32>;
var u_1: vec2<f32>;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
let _e566 = given.uOwn[7i];
dir = vec2<f32>(0.35112345f, -0.9363292f);
let _e572 = dir[1u];
let _e575 = dir[0u];
let _e577 = (*g_1);
let _e578 = (_e577 - (vec2<f32>(1.12f, 2.4f) + (vec2<f32>(0.1f, -0.08f) * max(-(_e566), 0f))));
let _e581 = vec2<f32>(dot(_e578, vec2<f32>(-(_e572), _e575)), dot(_e578, vec2<f32>(0.35112345f, -0.9363292f)));
u_1 = _e581;
param_225 = _e581;
param_226 = vec2<f32>(0f, 1.1f);
let _e582 = gyBar_f((&param_225), (&param_226));
let _e585 = u_1[0u];
let _e588 = u_1[1u];
param_227 = vec2<f32>(abs(_e585), _e588);
param_228 = vec2<f32>(0.27f, 0f);
let _e590 = gyBar_f((&param_227), (&param_228));
let _e593 = u_1[0u];
let _e594 = u_1[0u];
let _e601 = u_1[1u];
param_229 = vec2<f32>((_e593 - (clamp(floor(((_e594 * 12.5f) + 0.5f)), -3f, 3f) * 0.08f)), _e601);
param_230 = vec2<f32>(0f, -0.1f);
let _e603 = gyBar_f((&param_229), (&param_230));
return min(min((_e582 - 0.02f), (_e590 - 0.027f)), (_e603 - 0.011f));
}
fn gyCol_f(i: ptr<function, i32>) -> vec3<f32> {
let _e557 = (*i);
let _e559 = table_0[_e557];
let _e567 = given.uOwn[1i];
return mix(mix(_e559, ((_e559 * 0.25f) + vec3<f32>(0.5f, 0.47f, 0.41f)), vec3(clamp(-(_e567), 0f, 1f))), (mix(_e559, _e559.zyx, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.26f), vec3(clamp(_e567, 0f, 1f)));
}
fn gyFur_f(d_2: ptr<function, vec2<f32>>, i_1: ptr<function, f32>, fr: ptr<function, f32>) -> f32 {
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var phi_6462_: f32;
var phi_6463_: f32;
let _e564 = (*d_2);
let _e565 = length(_e564);
let _e567 = (*d_2)[1u];
let _e570 = (*d_2)[0u];
let _e571 = atan2((_e567 + 0.0001f), _e570);
let _e574 = given.uOwn[3i];
let _e575 = (*fr);
let _e580 = (*i_1);
let _e585 = (*i_1);
let _e587 = cos((((((6.2831855f * _e575) * _e565) + _e571) + (0.5f * sin(((_e571 * 3f) + _e580)))) + _e585));
phi_6462_ = _e587;
if (_e574 < 0f) {
param_231 = 0.05f;
param_232 = 0.4f;
param_233 = _e565;
let _e593 = gyS_f((&param_231), (&param_232), (&param_233));
phi_6462_ = mix(_e587, (cos(((_e571 * 18f) + (5f * _e565))) * _e593), -(_e574));
}
let _e598 = phi_6462_;
phi_6463_ = _e598;
if (_e574 > 0f) {
let _e600 = (*d_2)[0u];
let _e601 = (*i_1);
let _e604 = (*d_2)[1u];
let _e605 = (*i_1);
let _e609 = (*fr);
let _e612 = (*d_2)[1u];
phi_6463_ = mix(_e598, cos((((((_e600 * cos(_e601)) + (_e604 * sin(_e605))) * _e609) * 6f) + (1.2f * sin((_e612 * 2f))))), _e574);
}
let _e620 = phi_6463_;
param_234 = 0f;
param_235 = 0.12f;
param_236 = _e565;
let _e621 = gyS_f((&param_234), (&param_235), (&param_236));
return (_e620 * _e621);
}
fn gyLen_f(d_3: ptr<function, vec2<f32>>) -> f32 {
var a_4: vec2<f32>;
var param_237: f32;
var phi_6459_: f32;
let _e558 = (*d_3);
let _e559 = length(_e558);
let _e562 = given.uOwn[7i];
phi_6459_ = _e559;
if (_e562 < 0f) {
let _e564 = (*d_3);
param_237 = 0.04f;
let _e565 = rot_f((&param_237));
let _e568 = (abs((_e564 * _e565)) * 1.06f);
let _e569 = (_e568 * _e568);
let _e570 = (_e569 * _e569);
a_4 = (_e570 * _e570);
let _e573 = a_4[0u];
let _e575 = a_4[1u];
phi_6459_ = mix(_e559, sqrt(sqrt(sqrt(((_e573 + _e575) + 0.000000001f)))), max(-(_e562), 0f));
}
let _e585 = phi_6459_;
return _e585;
}
fn gyAt_f(i_2: ptr<function, i32>) -> vec2<f32> {
var phi_6457_: vec2<f32>;
var phi_6458_: vec2<f32>;
let _e558 = (*i_2);
let _e560 = table_1[_e558];
let _e561 = _e560.xy;
let _e564 = given.uOwn[7i];
phi_6458_ = _e561;
if (_e564 < 0f) {
let _e566 = (*i_2);
if (_e566 == 2i) {
phi_6457_ = vec2<f32>(-1.1f, 2.4f);
} else {
let _e568 = (*i_2);
let _e570 = table_2[_e568];
phi_6457_ = _e570;
}
let _e572 = phi_6457_;
phi_6458_ = mix(_e561, _e572, vec2(max(-(_e564), 0f)));
}
let _e578 = phi_6458_;
return _e578;
}
fn gyRad_f(i_3: ptr<function, i32>) -> f32 {
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var phi_6461_: f32;
var phi_1038_: bool;
let _e566 = (*i_3);
let _e569 = table_1[_e566][2u];
let _e572 = given.uOwn[2i];
let _e574 = clamp(-(_e572), 0f, 1f);
let _e575 = clamp(_e572, 0f, 1f);
let _e578 = given.uOwn[7i];
phi_6461_ = _e569;
if (_e578 < 0f) {
phi_6461_ = mix(_e569, 0.5f, max(-(_e578), 0f));
}
let _e584 = phi_6461_;
let _e585 = (_e572 == 0f);
phi_1038_ = _e585;
if _e585 {
phi_1038_ = (_e578 >= 0f);
}
let _e588 = phi_1038_;
if _e588 {
let _e589 = (*i_3);
let _e591 = (*i_3);
return select(_e584, 0f, ((_e589 == 0i) || (_e591 == 8i)));
}
let _e595 = (*i_3);
let _e597 = (*i_3);
if ((_e595 == 0i) || (_e597 == 8i)) {
param_238 = 0.05f;
param_239 = 0.9f;
param_240 = _e575;
let _e600 = gyS_f((&param_238), (&param_239), (&param_240));
param_241 = 0.1f;
param_242 = 0.65f;
param_243 = _e574;
let _e603 = gyS_f((&param_241), (&param_242), (&param_243));
return (_e584 * max(_e600, (max(-(_e578), 0f) * (1f - _e603))));
}
let _e608 = (*i_3);
if (_e608 == 6i) {
return (_e584 * (1f - (0.12f * _e575)));
}
let _e613 = (*i_3);
if (_e613 == 5i) {
return (_e584 * (1f + (0.1f * _e574)));
}
param_244 = 0.1f;
param_245 = 0.65f;
param_246 = _e574;
let _e618 = gyS_f((&param_244), (&param_245), (&param_246));
return ((_e584 * (1f - _e618)) * (1f + ((0.22f * _e575) * (1f - max(-(_e578), 0f)))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e556 = (*n);
return fract((sin((_e556 * 127.1f)) * 43758.547f));
}
fn gyVillage_f(p_6: ptr<function, vec2<f32>>, hy: ptr<function, f32>, f_1: ptr<function, f32>, H: ptr<function, f32>, zo: ptr<function, f32>) -> vec3<f32> {
var rd: vec3<f32>;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var h_5: vec4<f32>;
var mn: vec3<f32>;
var mx: vec3<f32>;
var q_2: vec3<f32>;
var h_6: vec4<f32>;
var param_255: vec2<f32>;
var e_1: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: i32;
var param_261: i32;
var param_262: vec3<f32>;
var param_263: vec3<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var w: vec2<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var phi_6467_: i32;
var phi_6466_: f32;
var phi_6465_: i32;
var phi_6464_: i32;
var phi_6479_: i32;
var phi_6486_: i32;
var phi_6484_: f32;
var phi_6482_: i32;
var local_6: i32;
var local_7: f32;
var local_8: i32;
var local_9: i32;
var phi_6471_: vec3<f32>;
var phi_6469_: i32;
var local_10: i32;
var local_11: i32;
var local_12: i32;
var phi_6468_: vec3<f32>;
var local_13: i32;
var phi_6472_: vec3<f32>;
var phi_6470_: vec3<f32>;
var local_14: f32;
var local_15: i32;
var local_16: f32;
var local_17: i32;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
let _e599 = (*H);
let _e600 = (*zo);
let _e601 = vec3<f32>(0f, _e599, _e600);
let _e603 = (*p_6)[0u];
let _e605 = (*p_6)[1u];
let _e606 = (*hy);
let _e608 = (*f_1);
let _e609 = vec3<f32>(_e603, (_e605 - _e606), _e608);
rd = _e609;
let _e610 = (*p_6)[1u];
let _e611 = (*hy);
let _e613 = (*p_6)[0u];
param_247 = vec2<f32>(((_e613 * 2.3f) + 4f), 1f);
let _e617 = noise_f((&param_247));
let _e620 = (*p_6)[0u];
param_248 = vec2<f32>((_e620 * 9f), 2f);
let _e623 = noise_f((&param_248));
let _e626 = gyFog;
param_249 = -0.9f;
param_250 = 1.1f;
let _e627 = (*p_6)[0u];
param_251 = _e627;
let _e628 = gyS_f((&param_249), (&param_250), (&param_251));
let _e631 = (_e626 * mix(vec3<f32>(1.15f, 1.1f, 1f), vec3<f32>(0.72f, 0.82f, 1.05f), vec3(_e628)));
let _e633 = gyPx;
let _e636 = gyPx;
param_252 = _e636;
param_253 = -(_e633);
param_254 = ((_e610 - _e611) - ((0.035f + (0.05f * _e617)) + (0.02f * _e623)));
let _e637 = gyS_f((&param_252), (&param_253), (&param_254));
phi_6467_ = 0i;
phi_6466_ = 10000f;
phi_6465_ = -1i;
phi_6464_ = 0i;
loop {
let _e642 = phi_6467_;
let _e644 = phi_6466_;
let _e646 = phi_6465_;
let _e648 = phi_6464_;
local_6 = _e646;
local_7 = _e644;
local_8 = _e646;
local_9 = _e642;
local_10 = _e646;
local_11 = _e646;
local_12 = _e642;
local_13 = _e646;
local_14 = _e644;
if (_e648 < 9i) {
let _e651 = table_3[_e648];
h_5 = _e651;
let _e653 = h_5[0u];
let _e655 = h_5[2u];
let _e658 = h_5[1u];
let _e660 = h_5[0u];
let _e661 = h_5[2u];
let _e664 = table_4[_e648];
let _e666 = h_5[1u];
let _e668 = h_5[3u];
let _e672 = (vec3<f32>(1f, 1f, 1f) / (_e609 + vec3<f32>(0.000001f, 0.000001f, 0.000001f)));
let _e674 = ((vec3<f32>((_e653 - _e655), -6f, _e658) - _e601) * _e672);
let _e676 = ((vec3<f32>((_e660 + _e661), -(_e664), (_e666 + _e668)) - _e601) * _e672);
mn = min(_e674, _e676);
mx = max(_e674, _e676);
let _e680 = mn[0u];
let _e682 = mn[1u];
let _e684 = mn[2u];
let _e686 = max(_e680, max(_e682, _e684));
let _e688 = mx[0u];
let _e690 = mx[1u];
let _e692 = mx[2u];
phi_6486_ = _e642;
phi_6484_ = _e644;
phi_6482_ = _e646;
if (((_e686 < min(_e688, min(_e690, _e692))) && (_e686 > 0f)) && (_e686 < _e644)) {
let _e700 = mn[1u];
if (_e686 == _e700) {
phi_6479_ = 1i;
} else {
let _e702 = mn[0u];
phi_6479_ = select(2i, 0i, (_e686 == _e702));
}
let _e706 = phi_6479_;
phi_6486_ = _e706;
phi_6484_ = _e686;
phi_6482_ = _e648;
}
let _e708 = phi_6486_;
let _e710 = phi_6484_;
let _e712 = phi_6482_;
local_15 = _e708;
local_16 = _e710;
local_17 = _e712;
continue;
} else {
break;
}
continuing {
let _e928 = local_15;
phi_6467_ = _e928;
let _e931 = local_16;
phi_6466_ = _e931;
let _e934 = local_17;
phi_6465_ = _e934;
phi_6464_ = (_e648 + 1i);
}
}
let _e715 = local_6;
if (_e715 < 0i) {
return mix(_e631, (_e631 * vec3<f32>(0.8f, 0.84f, 0.92f)), vec3((_e637 * 0.6f)));
}
let _e718 = local_7;
let _e720 = (_e601 + (_e609 * _e718));
q_2 = _e720;
let _e722 = local_8;
let _e724 = table_3[_e722];
h_6 = _e724;
let _e727 = given.uOwn[5i];
let _e737 = _e720.xz;
let _e740 = q_2[1u];
param_255 = ((_e737 * 2f) + vec2((_e740 * 3f)));
let _e744 = noise_f((&param_255));
let _e747 = (mix(mix(vec3<f32>(0.45f, 0.33f, 0.22f), vec3<f32>(0.7f, 0.67f, 0.62f), vec3((clamp(-(_e727), 0f, 1f) * 0.9f))), vec3<f32>(0.25f, 0.12f, 0.09f), vec3((clamp(_e727, 0f, 1f) * 0.8f))) * (0.85f + (0.3f * _e744)));
let _e749 = local_9;
if (_e749 == 1i) {
let _e754 = h_6[3u];
let _e757 = ((_e737 - _e724.xy) - vec2<f32>(0f, (_e754 * 0.5f)));
let _e759 = h_6[2u];
let _e760 = h_6[3u];
e_1 = (vec2<f32>(_e759, (_e760 * 0.5f)) - abs(_e757));
let _e765 = gySun;
let _e767 = gySky;
let _e770 = gySun;
let _e772 = gySky;
let _e776 = e_1[0u];
let _e778 = e_1[1u];
param_256 = 0.12f;
param_257 = 0.09f;
param_258 = min(_e776, _e778);
let _e780 = gyS_f((&param_256), (&param_257), (&param_258));
phi_6471_ = mix((_e747 * ((_e765 * 0.55f) + _e767)), (_e747 * ((_e770 * 0.75f) + _e772)), vec3(_e780));
phi_6469_ = 0i;
loop {
let _e784 = phi_6471_;
let _e786 = phi_6469_;
local_19 = _e784;
if (_e786 < 2i) {
let _e789 = local_10;
let _e790 = (_e789 * 2i);
param_259 = (f32((_e790 + _e786)) + 3f);
let _e794 = hash11_f((&param_259));
let _e797 = h_6[2u];
let _e801 = h_6[2u];
let _e804 = h_6[3u];
let _e811 = ((_e790 + (_e786 * 5i)) + 3i);
param_260 = (_e811 - (i32(floor((f32(_e811) / f32(9i)))) * 9i));
let _e819 = gyCol_f((&param_260));
let _e821 = local_11;
let _e828 = (_e821 - (i32(floor((f32(_e821) / f32(5i)))) * 5i));
param_261 = _e828;
let _e829 = gyLv_f((&param_261));
param_262 = _e819;
let _e833 = given.uKind[_e828];
param_263 = _e833;
param_264 = (_e829 * 0.4f);
let _e834 = gyDye_f((&param_262), (&param_263), (&param_264));
let _e835 = gySun;
let _e837 = gySky;
let _e840 = length((_e757 - vec2<f32>(((f32(_e786) - 0.5f) * _e801), (((_e794 - 0.5f) * _e804) * 0.3f))));
param_265 = 0.02f;
param_266 = -0.02f;
param_267 = (_e840 - ((0.13f + (0.12f * _e794)) * _e797));
let _e847 = gyS_f((&param_265), (&param_266), (&param_267));
local_18 = mix(_e784, ((_e834 * ((_e835 * 0.6f) + _e837)) * (1f + (0.15f * sin((_e840 * 22f))))), vec3(_e847));
continue;
} else {
break;
}
continuing {
let _e946 = local_18;
phi_6471_ = _e946;
phi_6469_ = (_e786 + 1i);
}
}
let _e956 = local_19;
phi_6470_ = _e956;
} else {
let _e852 = local_12;
if (_e852 == 0i) {
let _e855 = rd[0u];
if (_e855 > 0f) {
let _e857 = gySun;
let _e859 = gySky;
phi_6468_ = ((_e857 * 0.95f) + _e859);
} else {
let _e861 = gySky;
phi_6468_ = (_e861 * 1.2f);
}
let _e864 = phi_6468_;
phi_6472_ = (_e747 * _e864);
} else {
let _e867 = gySky;
let _e869 = gySun;
let _e874 = q_2[0u];
let _e876 = h_6[0u];
let _e879 = h_6[2u];
let _e885 = q_2[1u];
let _e887 = local_13;
let _e889 = table_4[_e887];
w = vec2<f32>((fract(((((_e874 - _e876) / _e879) * 1.5f) + 0.5f)) - 0.5f), (((_e885 + _e889) + 0.42f) * 6.6666665f));
let _e895 = w[0u];
param_268 = 0.11f;
param_269 = 0.09f;
param_270 = abs(_e895);
let _e897 = gyS_f((&param_268), (&param_269), (&param_270));
let _e900 = w[1u];
param_271 = 1f;
param_272 = 0.8f;
param_273 = abs(_e900);
let _e902 = gyS_f((&param_271), (&param_272), (&param_273));
phi_6472_ = (((_e747 * vec3<f32>(0.95f, 0.9f, 0.9f)) * ((_e867 * 1.5f) + (_e869 * 0.12f))) * (1f - ((0.6f * _e897) * _e902)));
}
let _e907 = phi_6472_;
phi_6470_ = _e907;
}
let _e909 = phi_6470_;
let _e910 = (*f_1);
let _e912 = local_14;
let _e918 = given.uSpace;
return mix(_e909, _e631, vec3((1f - exp((-(max(((_e912 * _e910) - 4f), 0f)) * (0.05f + (0.06f * _e918)))))));
}
fn gyDrying_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var edge: vec2<f32>;
var g_2: vec2<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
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
var param_295: f32;
var param_296: f32;
var param_297: i32;
var param_298: i32;
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var dir_1: vec3<f32>;
var m: vec4<f32>;
var param_307: i32;
var param_308: i32;
var d_4: vec2<f32>;
var param_309: vec2<f32>;
var param_310: i32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: vec2<f32>;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var pc_1: vec4<f32>;
var param_330: vec2<f32>;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: vec2<f32>;
var param_339: f32;
var param_340: f32;
var param_341: vec2<f32>;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: i32;
var param_354: vec3<f32>;
var param_355: vec3<f32>;
var param_356: f32;
var param_357: vec3<f32>;
var param_358: vec3<f32>;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var nn: vec2<f32>;
var q_3: vec2<f32>;
var param_364: vec2<f32>;
var param_365: vec2<f32>;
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
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: vec2<f32>;
var param_387: vec2<f32>;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: vec2<f32>;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: vec2<f32>;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: vec2<f32>;
var phi_2240_: bool;
var phi_6703_: vec3<f32>;
var phi_6702_: i32;
var local_20: vec3<f32>;
var phi_6578_: f32;
var phi_6495_: f32;
var phi_6492_: f32;
var phi_6491_: i32;
var phi_6490_: i32;
var phi_6489_: i32;
var phi_6719_: f32;
var phi_6714_: f32;
var phi_6706_: i32;
var phi_6729_: f32;
var phi_6709_: i32;
var phi_6728_: f32;
var phi_6716_: f32;
var phi_6712_: f32;
var phi_6708_: i32;
var phi_6704_: i32;
var local_21: i32;
var local_22: i32;
var local_23: i32;
var local_24: i32;
var local_25: f32;
var phi_2493_: bool;
var phi_6499_: vec3<f32>;
var phi_6496_: f32;
var phi_6502_: f32;
var phi_6503_: f32;
var local_26: f32;
var local_27: f32;
var phi_6680_: f32;
var phi_6659_: f32;
var phi_6644_: vec3<f32>;
var phi_6550_: f32;
var phi_6524_: f32;
var phi_6519_: f32;
var phi_6523_: f32;
var phi_6518_: f32;
var phi_6632_: f32;
var phi_6622_: f32;
var phi_6590_: f32;
var phi_6521_: f32;
var phi_6520_: f32;
var phi_6535_: f32;
var phi_6525_: f32;
var phi_6528_: vec3<f32>;
var phi_6526_: f32;
var phi_6529_: f32;
var phi_6530_: vec3<f32>;
var phi_6538_: f32;
var phi_6649_: f32;
var phi_6614_: vec3<f32>;
var phi_6612_: f32;
var phi_6582_: f32;
var local_28: f32;
var phi_6689_: f32;
var local_29: f32;
var phi_6665_: f32;
var local_30: f32;
var phi_6691_: f32;
var phi_6690_: vec3<f32>;
var local_31: f32;
var phi_6692_: vec3<f32>;
var phi_3565_: bool;
var phi_3572_: bool;
var phi_6695_: vec3<f32>;
var local_32: vec3<f32>;
var local_33: f32;
let _e693 = (*p_7);
let _e694 = gyThin;
let _e698 = gyThin;
(*p_7) = ((_e693 * (1f + (0.5f * _e694))) + (vec2<f32>(0.3f, 0f) * _e698));
let _e703 = given.uOwn[4i];
let _e704 = clamp(_e703, 0f, 1f);
let _e706 = clamp(-(_e703), 0f, 1f);
let _e708 = mix(mix(0.57f, 0.34f, _e704), 1.5f, _e706);
let _e710 = mix(mix(1.4f, 1.45f, _e704), 1.75f, _e706);
let _e712 = (_e708 * mix(1.72f, 1.85f, _e704));
let _e714 = (2.5f - (1.78f * _e710));
let _e716 = (*p_7)[1u];
let _e717 = (_e708 - _e716);
let _e719 = given.uTravel;
let _e725 = given.uTime;
let _e729 = ((0.36f + (0.16f * sin((_e719 * 0.013f)))) + (0.04f * sin((_e725 * 0.02f))));
gyL = vec2<f32>(-(cos(_e729)), sin(_e729));
edge = vec2<f32>(0.2f, 0.98f);
let _e734 = max(_e717, 0.02f);
let _e736 = ((_e712 * _e710) / _e734);
let _e738 = (*p_7)[0u];
let _e742 = vec2<f32>(((_e738 * _e736) / _e710), (_e736 + _e714));
g_2 = _e742;
let _e744 = (dot(_e742, vec2<f32>(0.2f, 0.98f)) - 3.95f);
let _e746 = edge[1u];
let _e749 = (*p_7)[0u];
let _e751 = edge[0u];
let _e753 = edge[1u];
let _e759 = (_e712 - (_e717 * ((3.95f - (_e714 * _e746)) / max(((_e749 * _e751) + (_e710 * _e753)), 0.05f))));
let _e762 = (((_e712 - 0.085f) * _e710) / _e734);
let _e763 = (*p_7)[0u];
let _e767 = vec2<f32>(((_e763 * _e762) / _e710), (_e762 + _e714));
let _e769 = (dot(_e767, vec2<f32>(0.2f, 0.98f)) - 3.95f);
let _e770 = (_e717 < 0.02f);
phi_2240_ = _e770;
if !(_e770) {
phi_2240_ = (((_e744 > 0f) && (_e759 > 0.085f)) && (_e769 > 0.16f));
}
let _e778 = phi_2240_;
if _e778 {
phi_6703_ = vec3<f32>(0f, 0f, 0f);
phi_6702_ = 0i;
loop {
let _e780 = phi_6703_;
let _e782 = phi_6702_;
local_20 = _e780;
if (_e782 < 2i) {
let _e784 = (*p_7);
let _e788 = gyPx;
param_274 = (_e784 + ((vec2<f32>(0.5f, 0.5f) * (f32(_e782) - 0.5f)) * _e788));
param_275 = _e708;
param_276 = _e710;
param_277 = _e712;
param_278 = _e714;
let _e791 = gyVillage_f((&param_274), (&param_275), (&param_276), (&param_277), (&param_278));
local_32 = (_e780 + _e791);
continue;
} else {
break;
}
continuing {
let _e1590 = local_32;
phi_6703_ = _e1590;
phi_6702_ = (_e782 + 1i);
}
}
let _e795 = local_20;
return (_e795 * 0.5f);
}
if (_e744 > 0f) {
param_279 = -0.01f;
param_280 = 0.01f;
param_281 = _e769;
let _e798 = gyS_f((&param_279), (&param_280), (&param_281));
let _e799 = (*p_7)[0u];
param_282 = mix(vec2<f32>((_e799 * 3f), (_e759 * 5f)), _e767, vec2(_e798));
param_283 = 0.6f;
let _e805 = gyMud_f((&param_282), (&param_283), (&param_284));
let _e806 = param_284;
let _e807 = gySky;
let _e809 = gySun;
let _e812 = gySun;
let _e815 = gySky;
param_285 = 0f;
param_286 = 0.08f;
param_287 = _e759;
let _e820 = gyS_f((&param_285), (&param_286), (&param_287));
let _e824 = gyFog;
return mix(((_e805 * mix(((_e807 * 1.5f) + (_e809 * 0.22f)), ((_e812 * (0.8f + _e806)) + _e815), vec3(_e798))) * (0.75f + (0.25f * _e820))), _e824, vec3<f32>(0.2f, 0.2f, 0.2f));
}
let _e827 = gyPx;
let _e828 = ((_e736 / _e710) * _e827);
let _e830 = gyPx;
let _e831 = ((_e736 / _e734) * _e830);
let _e832 = (_e717 / _e710);
let _e834 = sqrt((_e828 * _e831));
param_288 = 0.04f;
param_289 = 0.012f;
param_290 = _e834;
let _e835 = gyS_f((&param_288), (&param_289), (&param_290));
let _e837 = given.uTone;
let _e838 = (0.04f * _e837);
let _e839 = (0.09f - _e838);
let _e840 = (_e838 - 0.09f);
let _e842 = gyL[1u];
let _e845 = gyL[0u];
param_291 = _e840;
param_292 = _e839;
param_293 = (dot(_e742, vec2<f32>(-(_e842), _e845)) + 1.34f);
let _e849 = gyS_f((&param_291), (&param_292), (&param_293));
let _e850 = gyL;
param_294 = _e840;
param_295 = _e839;
param_296 = (dot(_e742, _e850) + 0.12f);
let _e853 = gyS_f((&param_294), (&param_295), (&param_296));
phi_6578_ = 1000f;
phi_6495_ = 1f;
phi_6492_ = 0f;
phi_6491_ = -1i;
phi_6490_ = -1i;
phi_6489_ = 0i;
loop {
let _e856 = phi_6578_;
let _e858 = phi_6495_;
let _e860 = phi_6492_;
let _e862 = phi_6491_;
let _e864 = phi_6490_;
let _e866 = phi_6489_;
local_21 = _e864;
local_22 = _e864;
local_23 = _e862;
local_24 = _e864;
local_25 = _e860;
local_26 = _e860;
local_27 = _e858;
local_33 = _e858;
local_28 = _e856;
local_29 = _e856;
local_30 = _e856;
local_31 = _e858;
if (_e866 < 9i) {
param_297 = _e866;
let _e868 = gyRad_f((&param_297));
if (_e868 < 0.02f) {
phi_6728_ = _e856;
phi_6716_ = _e858;
phi_6712_ = _e860;
phi_6708_ = _e862;
phi_6704_ = _e864;
continue;
}
param_298 = _e866;
let _e870 = gyAt_f((&param_298));
let _e871 = (_e742 - _e870);
param_299 = _e871;
let _e872 = gyLen_f((&param_299));
let _e873 = (_e872 - _e868);
phi_6719_ = _e858;
if ((_e873 > 0f) && (_e873 < 0.07f)) {
let _e877 = gyL;
param_300 = (_e871 + (_e877 * 0.035f));
let _e880 = gyLen_f((&param_300));
param_301 = 0.02f;
param_302 = -0.03f;
param_303 = (_e880 - _e868);
let _e882 = gyS_f((&param_301), (&param_302), (&param_303));
phi_6719_ = (_e858 * (1f - (0.6f * _e882)));
}
let _e887 = phi_6719_;
phi_6714_ = _e860;
phi_6706_ = _e864;
if (_e873 < _e828) {
phi_6714_ = _e873;
phi_6706_ = _e866;
}
let _e890 = phi_6714_;
let _e892 = phi_6706_;
phi_6729_ = _e856;
phi_6709_ = _e862;
if (_e873 < _e856) {
phi_6729_ = _e873;
phi_6709_ = _e866;
}
let _e895 = phi_6729_;
let _e897 = phi_6709_;
phi_6728_ = _e895;
phi_6716_ = _e887;
phi_6712_ = _e890;
phi_6708_ = _e897;
phi_6704_ = _e892;
continue;
} else {
break;
}
continuing {
let _e899 = phi_6728_;
let _e901 = phi_6716_;
let _e903 = phi_6712_;
let _e905 = phi_6708_;
let _e907 = phi_6704_;
phi_6578_ = _e899;
phi_6495_ = _e901;
phi_6492_ = _e903;
phi_6491_ = _e905;
phi_6490_ = _e907;
phi_6489_ = (_e866 + 1i);
}
}
let _e910 = local_21;
let _e911 = (_e910 >= 0i);
let _e913 = local_22;
let _e915 = local_23;
let _e916 = select(_e915, _e913, _e911);
let _e918 = local_24;
let _e919 = (_e918 < 0i);
phi_2493_ = _e919;
if !(_e919) {
let _e923 = local_25;
phi_2493_ = (_e923 > -(_e828));
}
let _e926 = phi_2493_;
phi_6499_ = vec3<f32>(0f, 0f, 0f);
phi_6496_ = 0f;
if _e926 {
param_304 = _e742;
param_305 = _e835;
let _e927 = gyMud_f((&param_304), (&param_305), (&param_306));
let _e928 = param_306;
phi_6499_ = _e927;
phi_6496_ = _e928;
}
let _e930 = phi_6499_;
let _e932 = phi_6496_;
let _e933 = gyL[0u];
let _e934 = gyL[1u];
let _e936 = normalize(vec3<f32>(_e933, 0.42f, _e934));
dir_1 = _e936;
if (_e916 >= 0i) {
let _e939 = table_1[_e916];
m = _e939;
let _e941 = table_5[_e916];
let _e944 = given.uOwn[6i];
let _e945 = max(_e944, 0f);
param_307 = _e916;
let _e948 = gyRad_f((&param_307));
let _e949 = max(_e948, 0.02f);
let _e950 = f32(_e916);
param_308 = _e916;
let _e951 = gyAt_f((&param_308));
m[0u] = _e951.x;
m[1u] = _e951.y;
let _e956 = m;
let _e960 = ((_e742 - _e956.xy) / vec2(_e949));
d_4 = _e960;
param_309 = _e960;
let _e961 = gyLen_f((&param_309));
if (_e944 > 0f) {
phi_6502_ = (_e944 * select(1.7f, 0.6f, (_e916 == 5i)));
} else {
phi_6502_ = (1.1f * _e944);
}
let _e968 = phi_6502_;
let _e971 = m[3u];
m[3u] = (_e971 * exp2(_e968));
let _e974 = table_6[_e916];
param_310 = _e974;
let _e975 = gyLv_f((&param_310));
let _e977 = given.uEnergy;
let _e979 = (_e975 * (0.6f + _e977));
if (_e974 == 4i) {
phi_6503_ = 0f;
} else {
phi_6503_ = min(_e979, 1f);
}
let _e983 = phi_6503_;
phi_6680_ = 0f;
phi_6659_ = _e932;
phi_6644_ = _e930;
let _e1626 = local_33;
phi_6550_ = _e1626;
if _e911 {
let _e984 = (70f * _e949);
param_311 = 2f;
param_312 = 0.5f;
param_313 = ((_e831 * _e984) / _e949);
let _e987 = gyS_f((&param_311), (&param_312), (&param_313));
let _e989 = d_4[0u];
let _e993 = d_4[1u];
let _e996 = (sin((_e989 * _e984)) * sin((_e993 * _e984)));
param_314 = 0.02f;
param_315 = 0.012f;
param_316 = abs((abs((_e961 - 0.86f)) - 0.03f));
let _e1005 = gyS_f((&param_314), (&param_315), (&param_316));
param_317 = (_e742 * 9f);
let _e1010 = noise_f((&param_317));
let _e1014 = d_4[1u];
let _e1015 = d_4[0u];
param_318 = 0.955f;
param_319 = 0.975f;
param_320 = _e961;
let _e1023 = gyS_f((&param_318), (&param_319), (&param_320));
param_321 = _e828;
param_322 = -(_e828);
let _e1028 = local_26;
param_323 = _e1028;
let _e1029 = gyS_f((&param_321), (&param_322), (&param_323));
param_324 = 0.93f;
param_325 = 0.99f;
param_326 = _e961;
let _e1034 = gyS_f((&param_324), (&param_325), (&param_326));
let _e1036 = gyL;
let _e1042 = local_27;
phi_6680_ = _e1029;
phi_6659_ = mix(_e932, (((0.12f * _e996) * _e987) + ((0.5f * _e1034) * dot(_e960, _e1036))), _e1029);
phi_6644_ = mix(_e930, ((((vec3<f32>(0.5f, 0.37f, 0.2f) * (1f + ((0.3f * _e996) * _e987))) * (1f - (0.45f * _e1005))) * (0.85f + (0.3f * _e1010))) * mix(1f, (0.8f + ((0.22f * sin((atan2(_e1014, (_e1015 + 0.0001f)) * 120f))) * _e987)), _e1023)), vec3(_e1029));
phi_6550_ = mix(_e1042, 1f, _e1029);
}
let _e1045 = phi_6680_;
let _e1047 = phi_6659_;
let _e1049 = phi_6644_;
let _e1051 = phi_6550_;
let _e1053 = d_4[1u];
let _e1055 = d_4[0u];
let _e1057 = atan2(_e1053, (_e1055 + 0.0001f));
let _e1065 = ((0.85f + (0.07f * _e983)) + (0.03f * sin(((_e1057 * 4f) + (_e950 * 2f)))));
param_327 = (_e1065 + 0.05f);
param_328 = (_e1065 - 0.1f);
param_329 = _e961;
let _e1068 = gyS_f((&param_327), (&param_328), (&param_329));
pc_1 = vec4<f32>(0f, 0f, 0f, 0f);
let _e1069 = (_e916 == 6i);
if _e1069 {
let _e1070 = d_4[0u];
let _e1075 = d_4[1u];
param_330 = vec2<f32>(clamp((0.5f + ((_e1070 + 0.1f) * 0.62f)), 0f, 1f), clamp((0.45f - (_e1075 * 0.6f)), 0f, 1f));
let _e1080 = piece_f((&param_330));
pc_1 = _e1080;
let _e1082 = pc_1[3u];
phi_6523_ = (_e1068 * (1f + (0.4f * _e1082)));
phi_6518_ = _e1068;
} else {
phi_6524_ = _e1068;
phi_6519_ = _e1068;
if (_e916 == 5i) {
let _e1088 = length((_e960 - vec2<f32>(0.42f, -0.42f)));
let _e1089 = (_e1088 - 0.68f);
param_331 = -0.03f;
param_332 = 0.06f;
param_333 = (_e1089 + (0.03f * sin((_e1057 * 13f))));
let _e1094 = gyS_f((&param_331), (&param_332), (&param_333));
param_334 = -0.02f;
param_335 = 0.08f;
param_336 = _e1089;
let _e1096 = gyS_f((&param_334), (&param_335), (&param_336));
phi_6524_ = (_e1068 * _e1094);
phi_6519_ = (_e1068 * (_e1096 * (1f + (0.6f * exp((((0.68f - _e1088) * _e1089) * 60f))))));
}
let _e1106 = phi_6524_;
let _e1108 = phi_6519_;
phi_6523_ = _e1106;
phi_6518_ = _e1108;
}
let _e1110 = phi_6523_;
let _e1112 = phi_6518_;
let _e1113 = (_e949 * 7.5f);
param_337 = _e961;
let _e1115 = band_f((&param_337));
let _e1122 = given.uLoop;
let _e1128 = exp((6f * (cos((_e1057 - (6.2831855f * _e1122))) - 1f)));
let _e1131 = ((((0.55f + ((1.2f * _e977) * _e1115)) + (0.3f * _e983)) * _e1112) * (1f + (_e1128 * 0.5f)));
param_338 = _e960;
param_339 = _e950;
param_340 = _e1113;
let _e1132 = gyFur_f((&param_338), (&param_339), (&param_340));
let _e1133 = gyL;
param_341 = (_e960 + (((_e1133 * 0.05f) / vec2(_e1113)) * 2f));
param_342 = _e950;
param_343 = _e1113;
let _e1139 = gyFur_f((&param_341), (&param_342), (&param_343));
phi_6632_ = 0f;
phi_6622_ = 0f;
phi_6590_ = _e1139;
phi_6521_ = _e1131;
phi_6520_ = _e1132;
if _e1069 {
let _e1143 = abs((length((_e960 - vec2<f32>(-0.2f, 1.1f))) - 1.05f));
let _e1144 = d_4[0u];
let _e1145 = (_e1144 * 0.6f);
param_344 = 0.2f;
param_345 = 0.08f;
param_346 = _e1143;
let _e1147 = gyS_f((&param_344), (&param_345), (&param_346));
let _e1149 = given.uCue;
param_347 = 0.12f;
param_348 = -0.12f;
param_349 = ((_e1145 + 0.15f) - (1.2f * (1f - (_e1149 * _e1149))));
let _e1158 = gyS_f((&param_347), (&param_348), (&param_349));
let _e1159 = ((clamp((1.6f * _e1149), 0f, 1f) * _e1147) * _e1158);
let _e1162 = d_4[1u];
phi_6632_ = _e1147;
phi_6622_ = _e1159;
phi_6590_ = mix(_e1139, cos(((_e1143 + (0.01f * sign(_e1162))) * 90f)), _e1159);
phi_6521_ = (_e1131 * (1f + _e1159));
phi_6520_ = mix(_e1132, cos((_e1143 * 90f)), _e1159);
}
let _e1173 = phi_6632_;
let _e1175 = phi_6622_;
let _e1177 = phi_6590_;
let _e1179 = phi_6521_;
let _e1181 = phi_6520_;
let _e1190 = (_e1110 * mix(1.1f, (0.72f + (0.45f * clamp((0.6f + (0.6f * _e1181)), 0f, 1f))), clamp((_e1179 * 1.1f), 0f, 1f)));
phi_6535_ = _e1190;
if (_e961 > (_e1065 - 0.05f)) {
phi_6535_ = max(_e1190, (0.13f * exp(((-(max((_e961 - _e1065), 0f)) * _e949) * 11f))));
}
let _e1202 = phi_6535_;
let _e1206 = given.uHits;
let _e1209 = (length((_e960 - vec2<f32>(-0.45f, 0.2f))) - (1.2f * (1f - _e1206)));
let _e1210 = (_e916 == 5i);
if _e1210 {
phi_6525_ = (_e1206 * exp(((-(_e1209) * _e1209) * 7f)));
} else {
phi_6525_ = 0f;
}
let _e1217 = phi_6525_;
let _e1218 = m[3u];
let _e1219 = (_e834 / _e1218);
param_350 = 0.75f;
param_351 = 0.3f;
param_352 = _e1219;
let _e1220 = gyS_f((&param_350), (&param_351), (&param_352));
param_353 = _e916;
let _e1226 = gyCol_f((&param_353));
phi_6528_ = _e1226;
if _e1069 {
let _e1227 = pc_1;
let _e1230 = pc_1[3u];
let _e1234 = pc_1[3u];
param_354 = _e1226;
param_355 = (_e1227.xyz / vec3(max(_e1230, 0.05f)));
param_356 = (min(_e1234, 0.7f) * (0.4f + (0.5f * _e977)));
let _e1239 = gyDye_f((&param_354), (&param_355), (&param_356));
phi_6528_ = _e1239;
}
let _e1241 = phi_6528_;
if _e1069 {
phi_6526_ = 0.15f;
} else {
phi_6526_ = select(0.3f, 0.14f, _e1210);
}
let _e1245 = phi_6526_;
param_357 = _e1241;
let _e1249 = given.uKind[_e974];
param_358 = _e1249;
param_359 = (min(_e979, 1f) * _e1245);
let _e1250 = gyDye_f((&param_357), (&param_358), (&param_359));
phi_6530_ = _e1250;
if (_e944 != 0f) {
let _e1254 = ((_e916 * 2i) + (_e916 / 5i));
let _e1264 = given.uKind[(_e1254 - (i32(floor((f32(_e1254) / f32(5i)))) * 5i))];
param_360 = (0.1f * _e950);
let _e1268 = band_f((&param_360));
if (_e944 < 0f) {
phi_6529_ = (-0.92f * _e944);
} else {
phi_6529_ = (0.75f * _e944);
}
let _e1277 = phi_6529_;
phi_6530_ = mix(_e1250, (((_e1264 * _e1264) + vec3<f32>(0.02f, 0.02f, 0.02f)) * (0.75f + ((0.5f * _e1268) * _e977))), vec3(_e1277));
}
let _e1281 = phi_6530_;
let _e1283 = (_e1281 * mix(0.82f, 0.7f, _e1220));
param_361 = 0f;
param_362 = 0.55f;
param_363 = _e1202;
let _e1284 = gyS_f((&param_361), (&param_362), (&param_363));
nn = vec2<f32>(0f, 0f);
phi_6649_ = _e1051;
phi_6614_ = _e1283;
phi_6612_ = 0f;
phi_6582_ = _e1284;
if (_e1220 > 0f) {
let _e1286 = m;
let _e1289 = m[3u];
q_3 = ((_e742 - _e1286.xy) / vec2(_e1289));
let _e1293 = q_3[1u];
q_3[1u] = (_e1293 / mix(1f, clamp((1f / max(_e832, 0.2f)), 1f, 1.9f), select(0.62f, 0.25f, _e1210)));
let _e1295 = q_3;
q_3 = (_e1295 * 1.02f);
if _e1210 {
phi_6538_ = (0.28f - (0.2f * _e945));
} else {
phi_6538_ = 0f;
}
let _e1300 = phi_6538_;
let _e1303 = q_3;
param_364 = _e1303;
param_365 = mix(_e941, vec2<f32>(0.5f, 0.44f), vec2(_e945));
param_366 = _e1300;
param_367 = min(_e1202, 1f);
param_368 = (_e950 * 7.3f);
param_369 = _e1219;
param_370 = _e1217;
gyHeap_f((&param_364), (&param_365), (&param_366), (&param_367), (&param_368), (&param_369), (&param_370));
let _e1304 = gyId;
param_371 = -0.1f;
param_372 = 0.65f;
let _e1308 = gyZ;
param_373 = _e1308;
let _e1309 = gyS_f((&param_371), (&param_372), (&param_373));
let _e1313 = given.uKeys;
param_374 = 0.93f;
param_375 = 0.97f;
let _e1315 = gyId;
param_376 = _e1315;
let _e1316 = gyS_f((&param_374), (&param_375), (&param_376));
param_377 = 0.5f;
param_378 = 0.85f;
param_379 = _e1202;
let _e1320 = gyS_f((&param_377), (&param_378), (&param_379));
let _e1322 = gyCov;
let _e1327 = gyCov;
let _e1330 = gyO;
let _e1332 = gyN;
let _e1334 = gyCov;
nn = ((_e1332 * _e1220) * _e1334);
let _e1336 = gyO;
let _e1338 = gyCov;
phi_6649_ = (_e1051 * mix(1f, (1f - ((0.75f * _e1336) * (1f - _e1338))), ((_e1220 * (1f - _e1320)) * step(0.02f, _e1202))));
phi_6614_ = mix(_e1283, mix((_e1281 * 0.22f), (((_e1281 * (0.72f + (0.56f * _e1304))) * mix(0.45f, 1.05f, _e1309)) * (1f + ((2.2f * _e1313) * _e1316))), vec3(_e1322)), vec3(_e1220));
phi_6612_ = (_e1330 * _e1220);
phi_6582_ = mix(_e1284, max(_e1327, _e1320), _e1220);
}
let _e1349 = phi_6649_;
let _e1351 = phi_6614_;
let _e1353 = phi_6612_;
let _e1355 = phi_6582_;
phi_6689_ = _e1355;
if _e919 {
param_380 = 0.4f;
param_381 = 0f;
let _e1357 = local_28;
param_382 = _e1357;
let _e1358 = gyS_f((&param_380), (&param_381), (&param_382));
phi_6689_ = (_e1355 * _e1358);
}
let _e1361 = phi_6689_;
let _e1363 = ((_e1177 - _e1181) * _e1179);
let _e1364 = (_e1363 * 0.75f);
param_383 = 0.15f;
param_384 = 0.9f;
param_385 = _e1363;
let _e1365 = gyS_f((&param_383), (&param_384), (&param_385));
let _e1367 = nn[0u];
let _e1369 = gyL[0u];
let _e1373 = nn[1u];
let _e1375 = gyL[1u];
let _e1383 = dir_1[1u];
let _e1391 = gySun;
let _e1395 = gySky;
let _e1409 = given.uCue;
let _e1414 = gySun;
let _e1418 = gySky;
let _e1420 = (_e1049 * (((_e1414 * _e1349) * (0.62f + _e1047)) + _e1418));
let _e1423 = given.uOwn[7i];
phi_6691_ = _e1361;
phi_6690_ = _e1420;
if (_e1423 > 0f) {
let _e1430 = ((_e742 * vec2<f32>(2.2f, 7f)) + vec2<f32>((_e725 * 0.05f), (_e725 * -0.03f)));
param_386 = _e1430;
let _e1431 = noise_f((&param_386));
param_387 = ((_e1430 * 2.3f) + vec2<f32>((_e725 * -0.11f), 3f));
let _e1436 = noise_f((&param_387));
let _e1443 = (1f + (((9f * _e832) * _e832) * _e832));
if _e919 {
let _e1446 = local_29;
phi_6665_ = (0.5f + (0.5f * cos(((60f * _e1446) - (_e725 * 0.5f)))));
} else {
phi_6665_ = 0f;
}
let _e1454 = phi_6665_;
let _e1457 = local_30;
let _e1458 = max(_e1457, 0f);
let _e1464 = given.uLow;
let _e1467 = (((_e1431 + (0.5f * _e1436)) - 0.75f) + (((0.5f * _e1454) * exp((_e1458 * -9f))) * (0.4f + _e1464)));
let _e1468 = gySky;
let _e1471 = gyFog;
let _e1473 = gySky;
let _e1484 = gySun;
let _e1490 = given.uHigh;
param_388 = 0.42f;
param_389 = 0.75f;
param_390 = (((_e1467 + (0.15f / _e1443)) - 0.05f) + (0.2f * _e1490));
let _e1493 = gyS_f((&param_388), (&param_389), (&param_390));
phi_6691_ = (_e1361 * mix(1f, _e1045, _e1423));
phi_6690_ = mix(_e1420, ((mix(mix(vec3<f32>(0.02f, 0.06f, 0.07f), (_e1468 * 0.35f), vec3<f32>(0.5f, 0.5f, 0.5f)), ((_e1471 * 0.95f) + (_e1473 * 0.3f)), vec3(clamp(((1f / _e1443) * (0.6f + (0.55f * _e1467))), 0f, 1f))) * mix(0.45f, 1f, _e1349)) + (((_e1484 * 0.3f) * _e1493) * _e1349)), vec3((_e1423 * (1f - _e1045))));
}
let _e1504 = phi_6691_;
let _e1506 = phi_6690_;
phi_6692_ = mix(_e1506, ((_e1351 * (((_e1391 * min((((clamp(dot(normalize(vec3<f32>(((_e1367 * 0.9f) - (_e1369 * _e1364)), 1f, ((_e1373 * 0.9f) - (_e1375 * _e1364)))), _e936), 0f, 1f) / _e1383) * (1f - (0.72f * _e1353))) * (1f - (0.55f * _e1365))), 2.2f)) * 0.62f) + (_e1395 * (1f + ((0.3f * _e1181) * _e1179))))) * ((((1f + (3f * _e1217)) + (_e1128 * 0.06f)) + (1.3f * _e1175)) + ((0.5f * _e1409) * _e1173))), vec3(clamp(_e1504, 0f, 1f)));
} else {
let _e1510 = gySun;
let _e1512 = local_31;
let _e1516 = gySky;
phi_6692_ = (_e930 * (((_e1510 * _e1512) * (0.62f + _e932)) + _e1516));
}
let _e1520 = phi_6692_;
let _e1521 = gySky;
let _e1522 = gySky;
let _e1523 = gySun;
let _e1531 = (_e1520 * mix(vec3<f32>(1f, 1f, 1f), ((_e1521 / max((_e1522 + (_e1523 * 0.62f)), vec3<f32>(0.001f, 0.001f, 0.001f))) * 1.5f), vec3((_e849 * _e853))));
let _e1533 = g_2[0u];
let _e1534 = (_e1533 > 0.7f);
phi_3565_ = _e1534;
if _e1534 {
let _e1535 = g_2[0u];
phi_3565_ = (_e1535 < 2f);
}
let _e1538 = phi_3565_;
phi_3572_ = _e1538;
if _e1538 {
let _e1540 = g_2[1u];
phi_3572_ = (_e1540 < 2.9f);
}
let _e1543 = phi_3572_;
phi_6695_ = _e1531;
if _e1543 {
let _e1544 = gyL;
param_391 = (_e742 + (_e1544 * 0.075f));
let _e1547 = gyRake_f((&param_391));
param_392 = 0.012f;
param_393 = -0.012f;
param_394 = _e1547;
let _e1548 = gyS_f((&param_392), (&param_393), (&param_394));
param_395 = _e742;
let _e1552 = gyRake_f((&param_395));
param_396 = _e828;
param_397 = -(_e828);
param_398 = _e1552;
let _e1554 = gyS_f((&param_396), (&param_397), (&param_398));
let _e1555 = gyL;
param_399 = (_e742 + (_e1555 * 0.008f));
let _e1558 = gyRake_f((&param_399));
let _e1560 = gySun;
let _e1564 = gySky;
phi_6695_ = mix((_e1531 * (1f - (0.68f * _e1548))), (vec3<f32>(0.27f, 0.145f, 0.07f) * ((_e1560 * (0.55f + (45f * (_e1558 - _e1552)))) + _e1564)), vec3(_e1554));
}
let _e1570 = phi_6695_;
let _e1571 = gyFog;
let _e1573 = g_2[1u];
let _e1575 = max((_e1573 - 2.4f), 0f);
let _e1581 = given.uSpace;
return mix(_e1570, _e1571, vec3(((1f - exp((_e1575 * -0.07f))) * (0.6f + (0.8f * _e1581)))));
}
fn gyHour_f() {
let _e557 = given.uOwn[0i];
let _e561 = vec3(clamp(-(_e557), 0f, 1f));
let _e563 = vec3(clamp(_e557, 0f, 1f));
gySun = mix(mix(vec3<f32>(1.62f, 1.2f, 0.72f), vec3<f32>(0.27f, 0.38f, 0.66f), _e561), vec3<f32>(1.62f, 0.68f, 0.25f), _e563);
gySky = mix(mix(vec3<f32>(0.15f, 0.21f, 0.36f), vec3<f32>(0.03f, 0.045f, 0.1f), _e561), vec3<f32>(0.17f, 0.12f, 0.3f), _e563);
gyFog = mix(mix(vec3<f32>(0.88f, 0.7f, 0.49f), vec3<f32>(0.028f, 0.048f, 0.11f), _e561), vec3<f32>(0.78f, 0.3f, 0.17f), _e563);
let _e570 = given.uLevel;
let _e573 = gySun;
gySun = (_e573 * (0.94f + (0.12f * _e570)));
return;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: vec2<f32>;
var param_404: vec2<f32>;
var phi_6770_: vec3<f32>;
let _e563 = given.uRes[0u];
let _e566 = given.uRes[1u];
param_400 = 1.3f;
param_401 = 0.6f;
param_402 = (_e563 / _e566);
let _e568 = gyS_f((&param_400), (&param_401), (&param_402));
gyThin = _e568;
gyPx = (1f / _e566);
gyHour_f();
let _e571 = given.uVar;
if (_e571 < 0.5f) {
let _e573 = (*p_8);
param_403 = _e573;
let _e574 = gyDrying_f((&param_403));
phi_6770_ = _e574;
} else {
let _e575 = (*p_8);
param_404 = _e575;
let _e576 = gyWinnow_f((&param_404));
phi_6770_ = _e576;
}
let _e578 = phi_6770_;
let _e579 = max(_e578, vec3<f32>(0f, 0f, 0f));
return pow(clamp(((_e579 * (vec3<f32>(1f, 1f, 1f) + (_e579 * 0.1f))) / (vec3<f32>(1f, 1f, 1f) + (_e579 * 0.22f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_405: f32;
var phi_6771_: f32;
let _e559 = given.uStand[0u];
param_405 = _e559;
let _e560 = rot_f((&param_405));
let _e561 = (*p_9);
(*p_9) = (_e560 * _e561);
let _e565 = given.uBend[0u];
if (_e565 > 1.5f) {
let _e567 = (6.2831855f / _e565);
let _e568 = (*p_9);
let _e569 = length(_e568);
if (_e569 > 0.00001f) {
let _e572 = (*p_9)[1u];
let _e574 = (*p_9)[0u];
phi_6771_ = atan2(_e572, _e574);
} else {
phi_6771_ = 0f;
}
let _e577 = phi_6771_;
let _e584 = abs(((_e577 - (floor((_e577 / _e567)) * _e567)) - (3.1415927f / _e565)));
(*p_9) = (vec2<f32>(cos(_e584), sin(_e584)) * _e569);
}
let _e591 = given.uBend[1u];
let _e593 = (*p_9);
let _e594 = (*p_9);
let _e599 = (*p_9);
(*p_9) = (_e599 * max(0.2f, (1f + ((0.55f * _e591) * dot(_e593, _e594)))));
let _e603 = given.uBend[2u];
let _e606 = (*p_9)[1u];
let _e609 = given.uTime;
let _e613 = (*p_9)[1u];
let _e621 = (*p_9)[0u];
let _e626 = (*p_9)[0u];
let _e635 = (*p_9);
(*p_9) = (_e635 + (vec2<f32>((sin(((_e606 * 9f) + (_e609 * 0.53f))) + (0.6f * sin(((_e613 * 21f) - (_e609 * 0.71f))))), (sin(((_e621 * 8f) - (_e609 * 0.47f))) + (0.6f * sin(((_e626 * 19f) + (_e609 * 0.67f)))))) * (0.02f * _e603)));
let _e637 = (*p_9);
let _e640 = given.uStand[3u];
let _e644 = given.uStand;
return ((_e637 / vec2(_e640)) + _e644.yz);
}
fn main_1() {
var param_406: vec2<f32>;
var param_407: vec2<f32>;
var param_408: vec3<f32>;
var param_409: vec2<f32>;
var param_410: vec3<f32>;
var param_411: f32;
var param_412: vec3<f32>;
var param_413: vec2<f32>;
var phi_6436_: vec2<f32>;
var phi_6437_: vec3<f32>;
let _e564 = gl_FragCoord_1[0u];
let _e567 = given.uRes[1u];
let _e569 = gl_FragCoord_1[1u];
let _e571 = gl_FragCoord_1;
let _e576 = vec4<f32>(_e564, (_e567 - _e569), _e571.z, _e571.w).xy;
let _e578 = given.uRes;
let _e582 = ((_e576 - (_e578 * 0.5f)) / vec2(_e567));
let _e584 = given.uSize;
let _e587 = (_e582 / vec2((0.5f + _e584)));
let _e589 = given.uWorld;
let _e590 = (_e589 > 0.5f);
phi_6436_ = _e587;
if _e590 {
param_406 = _e587;
let _e591 = worldStand_f((&param_406));
phi_6436_ = _e591;
}
let _e593 = phi_6436_;
param_407 = _e593;
let _e594 = render_f((&param_407));
let _e595 = max(_e594, vec3<f32>(0f, 0f, 0f));
phi_6437_ = _e595;
if _e590 {
param_408 = _e595;
param_409 = _e582;
let _e596 = worldColour_f((&param_408), (&param_409));
phi_6437_ = _e596;
}
let _e598 = phi_6437_;
param_410 = _e598;
let _e600 = given.uHue;
param_411 = _e600;
let _e601 = hueShift_f((&param_410), (&param_411));
param_412 = _e601;
let _e602 = grade_f((&param_412));
let _e604 = given.uTime;
param_413 = (_e576 + vec2((fract(_e604) * 91.7f)));
let _e609 = hash21_f((&param_413));
let _e614 = clamp((_e602 + vec3(((_e609 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e614.x, _e614.y, _e614.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
