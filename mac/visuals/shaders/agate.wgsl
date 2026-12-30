const table_0: array<vec3<f32>, 17> = array<vec3<f32>, 17>(vec3<f32>(-0.69f, -0.02f, 0.62f), vec3<f32>(-0.63f, 0.17f, 0.66f), vec3<f32>(-0.45f, 0.25f, 0.8f), vec3<f32>(-0.32f, 0.37f, 0.95f), vec3<f32>(-0.1f, 0.355f, 1.05f), vec3<f32>(0.1f, 0.42f, 1.2f), vec3<f32>(0.28f, 0.365f, 1.35f), vec3<f32>(0.46f, 0.33f, 1.4f), vec3<f32>(0.61f, 0.19f, 1.35f), vec3<f32>(0.68f, 0.02f, 1.2f), vec3<f32>(0.6f, -0.16f, 1.15f), vec3<f32>(0.4f, -0.23f, 1.1f), vec3<f32>(0.29f, -0.36f, 0.95f), vec3<f32>(0.06f, -0.4f, 0.85f), vec3<f32>(-0.16f, -0.345f, 0.75f), vec3<f32>(-0.36f, -0.39f, 0.7f), vec3<f32>(-0.58f, -0.25f, 0.6f));
const table_1: array<vec3<f32>, 6> = array<vec3<f32>, 6>(vec3<f32>(-0.5f, 0.16f, 0.22f), vec3<f32>(-0.04f, 0.2f, 0.17f), vec3<f32>(0.42f, 0.17f, 0.25f), vec3<f32>(-0.28f, -0.22f, 0.16f), vec3<f32>(0.13f, -0.2f, 0.2f), vec3<f32>(0.6f, -0.26f, 0.13f));
const table_2: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(-0.4f, -0.29f, 0.9f), vec3<f32>(0.2f, 0.31f, 1.5f), vec3<f32>(0.47f, -0.135f, 1.5f), vec3<f32>(-0.16f, 0.285f, 1.3f), vec3<f32>(-0.54f, 0.12f, 0.95f));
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
var<private> agSeam: f32;
var<private> agPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e508 = (*p);
(*p) = fract((_e508 * vec2<f32>(105.354f, 406.228f)));
let _e511 = (*p);
let _e512 = (*p);
let _e515 = (*p);
(*p) = (_e515 + vec2(dot(_e511, (_e512 + vec2<f32>(47.04f, 47.04f)))));
let _e519 = (*p)[0u];
let _e521 = (*p)[1u];
return fract((_e519 * _e521));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e508 = (*c);
let _e516 = (*c)[2u];
let _e520 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e508.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e520)) * _e516);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e510 = (*c_1);
let _e515 = (*c_1);
let _e521 = (*c_1)[2u];
let _e523 = (*c_1)[1u];
let _e526 = mix(vec4<f32>(_e510.z, _e510.y, -1f, 0.6666667f), vec4<f32>(_e515.y, _e515.z, 0f, -0.33333334f), vec4(step(_e521, _e523)));
q = _e526;
let _e529 = (*c_1)[0u];
let _e534 = (*c_1)[0u];
let _e539 = q[0u];
let _e540 = (*c_1)[0u];
r = mix(vec4<f32>(_e526.x, _e526.y, _e526.w, _e529), vec4<f32>(_e534, _e526.y, _e526.z, _e526.x), vec4(step(_e539, _e540)));
let _e545 = r[0u];
let _e547 = r[3u];
let _e549 = r[1u];
let _e551 = (_e545 - min(_e547, _e549));
let _e553 = r[2u];
let _e554 = r[3u];
let _e555 = r[1u];
let _e562 = r[0u];
let _e565 = r[0u];
return vec3<f32>(abs((_e553 + ((_e554 - _e555) / ((6f * _e551) + 0.000001f)))), (_e551 / (_e562 + 0.000001f)), _e565);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5462_: bool;
let _e512 = given.uCalm;
let _e513 = (_e512 <= 0f);
phi_5462_ = _e513;
if _e513 {
let _e515 = given.uPull;
phi_5462_ = (_e515 <= 0f);
}
let _e518 = phi_5462_;
if _e518 {
let _e519 = (*c_2);
return _e519;
}
let _e520 = (*c_2);
param = _e520;
let _e521 = gradeToHsv_f((&param));
h = _e521;
let _e523 = given.uArcMid;
let _e525 = given.uArcWide;
let _e527 = h[0u];
let _e535 = h[1u];
let _e538 = h[2u];
param_1 = vec3<f32>(fract((_e523 + (_e525 * sin((6.2831855f * (_e527 - 0.32f)))))), (_e535 * 0.9f), _e538);
let _e540 = gradeToRgb_f((&param_1));
let _e541 = (*c_2);
let _e543 = given.uPull;
(*c_2) = mix(_e541, _e540, vec3(_e543));
let _e546 = (*c_2);
let _e548 = (*c_2);
(*c_2) = mix(_e548, vec3(dot(_e546, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e512));
let _e552 = min(_e512, 0.5f);
let _e553 = (*c_2);
return ((_e553 * (1f - (0.2f * _e552))) + vec3((0.024f * _e552)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e509 = (*turn);
let _e510 = (_e509 * 6.2831855f);
let _e511 = cos(_e510);
let _e512 = (*c_3);
let _e514 = (*c_3);
let _e519 = (*c_3);
return (((_e512 * _e511) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e514) * sin(_e510))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e519)) * (1f - _e511)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e508 = (*c_4);
return dot(_e508, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5947_: f32;
var phi_5948_: vec3<f32>;
var phi_5949_: f32;
let _e512 = (*c_5);
let _e516 = given.uTouch[0u];
(*c_5) = (min(_e512, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e516)));
let _e520 = (*c_5);
let _e523 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e520, vec3((1f + (select(1.1f, 0.7f, (_e523 < 0f)) * _e523)))), vec3<f32>(0f, 0f, 0f));
let _e531 = (*c_5);
param_2 = _e531;
let _e532 = worldLight_f((&param_2));
let _e535 = given.uTouch[3u];
phi_5947_ = _e532;
if (_e535 > 0f) {
let _e537 = (*c_5);
(*c_5) = max((_e537 + vec3((_e535 * (1f - (2f * min(_e532, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e545 = (*c_5);
param_3 = _e545;
let _e546 = worldLight_f((&param_3));
phi_5947_ = _e546;
}
let _e548 = phi_5947_;
let _e550 = given.uToned;
if (_e550 > 0f) {
let _e552 = clamp(_e548, 0f, 1f);
if (_e552 < 0.5f) {
let _e556 = given.uTones[0i];
let _e559 = given.uTones[1i];
phi_5948_ = mix(_e556, _e559, vec3(smoothstep(0f, 0.5f, _e552)));
} else {
let _e565 = given.uTones[1i];
let _e568 = given.uTones[2i];
phi_5948_ = mix(_e565, _e568, vec3(smoothstep(0.5f, 1f, _e552)));
}
let _e573 = phi_5948_;
let _e574 = (*c_5);
(*c_5) = mix(_e574, _e573, vec3(_e550));
}
let _e577 = (*c_5);
param_4 = _e577;
let _e578 = worldLight_f((&param_4));
let _e580 = (*c_5);
let _e583 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e578), _e580, vec3((1f + (select(1.2f, 1f, (_e583 < 0f)) * _e583)))), vec3<f32>(0f, 0f, 0f));
let _e593 = given.uMist[3u];
if (_e593 > 0f) {
let _e596 = (*p_1)[1u];
let _e598 = clamp((0.5f + _e596), 0f, 1f);
let _e600 = given.uMistFrom;
if (_e600 < 0f) {
phi_5949_ = mix(1f, (1f - _e598), -(_e600));
} else {
phi_5949_ = mix(1f, _e598, _e600);
}
let _e607 = phi_5949_;
let _e608 = (*c_5);
let _e610 = given.uMist;
(*c_5) = mix(_e608, _e610.xyz, vec3(clamp((_e593 * mix(1f, (1.4f * _e607), abs(_e600))), 0f, 1f)));
}
let _e619 = (*c_5);
let _e621 = given.uEdge;
let _e622 = (*p_1);
return (_e619 * (1f - (_e621 * smoothstep(0.3f, 1.05f, length((_e622 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e508 = (*light);
(*light) = max(_e508, vec3<f32>(0f, 0f, 0f));
let _e510 = (*light);
let _e511 = (*light);
let _e515 = (*light);
(*light) = ((_e510 * (vec3<f32>(1f, 1f, 1f) + (_e511 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e515));
let _e518 = (*light);
return pow(_e518, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn agS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e510 = (*x);
let _e511 = (*a);
let _e513 = (*b);
let _e514 = (*a);
(*x) = clamp(((_e510 - _e511) / (_e513 - _e514)), 0f, 1f);
let _e518 = (*x);
let _e519 = (*x);
let _e521 = (*x);
return ((_e518 * _e519) * (3f - (2f * _e521)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e513 = (*p_2);
let _e514 = floor(_e513);
let _e515 = (*p_2);
let _e516 = fract(_e515);
f = ((_e516 * _e516) * (vec2<f32>(3f, 3f) - (_e516 * 2f)));
param_5 = _e514;
let _e521 = hash21_f((&param_5));
param_6 = (_e514 + vec2<f32>(1f, 0f));
let _e523 = hash21_f((&param_6));
let _e525 = f[0u];
param_7 = (_e514 + vec2<f32>(0f, 1f));
let _e528 = hash21_f((&param_7));
param_8 = (_e514 + vec2<f32>(1f, 1f));
let _e530 = hash21_f((&param_8));
let _e531 = f[0u];
let _e534 = f[1u];
return mix(mix(_e521, _e523, _e525), mix(_e528, _e530, _e531), _e534);
}
fn agMend_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
let _e515 = given.uOwn[6i];
if (_e515 <= 0f) {
let _e517 = (*c_6);
return _e517;
}
let _e518 = (*p_3);
param_9 = (_e518 * 26f);
let _e520 = noise_f((&param_9));
let _e523 = (*c_6);
let _e527 = given.uKind[4i];
let _e530 = given.uHits;
let _e533 = (0.008f * _e515);
let _e534 = agPx;
param_10 = _e533;
param_11 = (_e533 + (_e534 * 2f));
let _e537 = agSeam;
param_12 = _e537;
let _e538 = agS_f((&param_10), (&param_11), (&param_12));
return mix(_e523, ((vec3<f32>(1.25f, 0.8f, 0.3f) * (0.5f + (0.9f * _e520))) + ((_e527 + vec3<f32>(0.4f, 0.4f, 0.4f)) * _e530)), vec3(((1f - _e538) * min((_e515 * 3f), 1f))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e508 = (*n);
return fract((sin((_e508 * 127.1f)) * 43758.547f));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e508 = (*a_1);
let _e509 = cos(_e508);
let _e510 = (*a_1);
let _e511 = sin(_e510);
return mat2x2<f32>(vec2<f32>(_e509, -(_e511)), vec2<f32>(_e511, _e509));
}
fn agFern_f(q_1: ptr<function, vec2<f32>>, seed: ptr<function, f32>, w: ptr<function, f32>, grow: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var phi_2837_: bool;
var phi_5763_: f32;
var phi_5760_: f32;
var phi_5758_: f32;
var phi_5753_: f32;
var phi_5751_: f32;
var phi_5750_: f32;
var phi_5749_: f32;
var phi_5748_: i32;
var phi_5756_: f32;
var phi_5764_: f32;
var phi_5768_: f32;
var phi_5774_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
let _e519 = (*q_1)[1u];
let _e520 = (_e519 < -0.1f);
phi_2837_ = _e520;
if !(_e520) {
let _e522 = (*q_1);
let _e523 = (*q_1);
phi_2837_ = (dot(_e522, _e523) > 1.2f);
}
let _e527 = phi_2837_;
if _e527 {
return 0f;
}
let _e528 = (*q_1)[1u];
let _e530 = (*q_1);
let _e533 = (*seed);
let _e538 = (*q_1);
let _e541 = (*seed);
let _e547 = (*q_1);
(*q_1) = (_e547 + ((sin(((_e530.yx * vec2<f32>(6f, 5f)) + vec2(_e533))) * (0.03f * _e528)) + (sin(((_e538.yx * vec2<f32>(37f, 33f)) + vec2(_e541))) * 0.005f)));
let _e550 = (*q_1)[0u];
let _e551 = (*q_1)[1u];
let _e554 = (*seed);
param_13 = _e554;
let _e555 = hash11_f((&param_13));
let _e562 = clamp(floor((((atan2(_e550, (_e551 + 0.04f)) + (0.3f * (_e555 - 0.5f))) * 2.7777777f) + 0.5f)), -3f, 3f);
param_14 = (_e562 * -0.36f);
let _e565 = rot_f((&param_14));
let _e566 = (*q_1);
(*q_1) = (_e565 * (_e566 + vec2<f32>(0f, 0.04f)));
let _e569 = (*seed);
param_15 = (_e562 + _e569);
let _e571 = hash11_f((&param_15));
let _e572 = (*q_1)[1u];
let _e573 = (*q_1)[0u];
let _e574 = (*q_1)[1u];
let _e580 = (*q_1)[1u];
let _e583 = abs(_e562);
let _e590 = (*grow);
let _e593 = (*seed);
(*seed) = (_e593 + (_e562 * 5f));
phi_5763_ = 0f;
phi_5760_ = 0.052f;
phi_5758_ = 0f;
phi_5753_ = (_e573 - ((0.05f * sin(((_e574 * 4f) + (_e571 * 9f)))) * _e580));
phi_5751_ = (((1.02f - (0.12f * _e583)) - ((0.42f * _e571) * step(0.5f, _e583))) * _e590);
phi_5750_ = _e572;
phi_5749_ = 0.0058f;
phi_5748_ = 0i;
loop {
let _e596 = phi_5763_;
let _e598 = phi_5760_;
let _e600 = phi_5758_;
let _e602 = phi_5753_;
let _e604 = phi_5751_;
let _e606 = phi_5750_;
let _e608 = phi_5749_;
let _e610 = phi_5748_;
phi_5774_ = _e600;
if (_e610 < 4i) {
let _e619 = (*seed);
let _e624 = ((_e608 * (1f - (0.5f * clamp((_e606 / max(_e604, 0.001f)), 0f, 1f)))) * (1f + (0.3f * sin(((_e606 * 90f) + _e619)))));
let _e625 = (_e610 == 0i);
phi_5756_ = _e624;
if _e625 {
phi_5756_ = (_e624 * (0.8f + (1.1f * (1f - clamp((_e606 * 1.2f), 0f, 1f)))));
}
let _e633 = phi_5756_;
let _e642 = (*w);
param_16 = -(_e642);
let _e644 = (*w);
param_17 = _e644;
param_18 = (length(vec2<f32>(_e602, (max((_e606 - _e604), 0f) + max(-(_e606), 0f)))) - _e633);
let _e645 = agS_f((&param_16), (&param_17), (&param_18));
let _e648 = (*w);
let _e653 = max(_e600, ((1f - _e645) * min(1f, (((_e633 * 1.6f) / _e648) + 0.3f))));
let _e654 = step(0f, _e602);
let _e655 = abs(_e602);
let _e659 = (0.5f * _e654);
let _e660 = (((_e606 - (_e655 * 0.85f)) / _e598) + _e659);
let _e661 = floor(_e660);
let _e664 = (((_e661 + 0.5f) - _e659) * _e598);
let _e667 = (*seed);
param_19 = (((_e661 + (13f * _e654)) + _e667) + (f32(_e610) * 31f));
let _e672 = hash11_f((&param_19));
local_2 = _e653;
if _e625 {
phi_5764_ = ((0.3f * _e664) + 0.01f);
} else {
phi_5764_ = _e596;
}
let _e676 = phi_5764_;
local = (_e598 * 0.98f);
local_3 = (((fract(_e660) - 0.5f) * _e598) * 0.76f);
local_5 = (_e655 * 1.3157895f);
if ((_e664 > select(0f, 0.08f, _e625)) && (_e664 < _e604)) {
phi_5768_ = min(((_e604 - _e664) * (0.25f + (0.45f * _e672))), (_e676 * (0.7f + (0.3f * _e672))));
} else {
phi_5768_ = -1f;
}
let _e696 = phi_5768_;
local_4 = _e696;
if (_e696 < 0f) {
phi_5774_ = _e653;
break;
}
let _e701 = (*seed);
(*seed) = (_e701 + ((_e661 * 3.7f) + (_e654 * 17f)));
local_1 = (_e598 * 0.5f);
local_6 = (_e608 * 0.82f);
continue;
} else {
break;
}
continuing {
let _e711 = local;
phi_5763_ = _e711;
let _e714 = local_1;
phi_5760_ = _e714;
let _e717 = local_2;
phi_5758_ = _e717;
let _e720 = local_3;
phi_5753_ = _e720;
let _e723 = local_4;
phi_5751_ = _e723;
let _e726 = local_5;
phi_5750_ = _e726;
let _e729 = local_6;
phi_5749_ = _e729;
phi_5748_ = (_e610 + 1i);
}
}
let _e707 = phi_5774_;
return _e707;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_341_: bool;
var phi_348_: bool;
var phi_355_: bool;
let _e509 = (*uv)[0u];
let _e510 = (_e509 < 0f);
phi_341_ = _e510;
if !(_e510) {
let _e512 = (*uv)[0u];
phi_341_ = (_e512 > 1f);
}
let _e515 = phi_341_;
phi_348_ = _e515;
if !(_e515) {
let _e518 = (*uv)[1u];
phi_348_ = (_e518 < 0f);
}
let _e521 = phi_348_;
phi_355_ = _e521;
if !(_e521) {
let _e524 = (*uv)[1u];
phi_355_ = (_e524 > 1f);
}
let _e527 = phi_355_;
if _e527 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e528 = (*uv);
let _e529 = textureSample(uMapT, uMapS, _e528);
return _e529;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e508 = (*x_1);
let _e510 = (clamp(_e508, 0f, 1f) * 15f);
let _e512 = i32(floor(_e510));
let _e515 = given.uBands[_e512];
let _e520 = given.uBands[min((_e512 + 1i), 15i)];
return mix(_e515, _e520, fract(_e510));
}
fn agLay_f(x_2: ptr<function, f32>, w_1: ptr<function, f32>, seed_1: ptr<function, f32>) -> vec2<f32> {
var param_20: f32;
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
let _e522 = (*x_2);
let _e524 = floor((_e522 + 0.5f));
let _e525 = (*x_2);
let _e526 = (_e525 - _e524);
let _e528 = (*seed_1);
param_20 = ((_e524 - 1f) + _e528);
let _e530 = hash11_f((&param_20));
let _e531 = (*seed_1);
param_21 = (_e524 + _e531);
let _e533 = hash11_f((&param_21));
let _e534 = (*w_1);
param_22 = -(_e534);
let _e536 = (*w_1);
param_23 = _e536;
param_24 = _e526;
let _e537 = agS_f((&param_22), (&param_23), (&param_24));
let _e540 = (*seed_1);
param_25 = (((_e524 * 1.7f) + _e540) + 3f);
let _e543 = hash11_f((&param_25));
let _e546 = (0.03f + ((0.16f * _e543) * _e543));
let _e548 = (*w_1);
let _e551 = (*w_1);
param_26 = (_e546 - (_e548 * 0.6f));
param_27 = (_e546 + (_e551 * 0.6f));
param_28 = abs(_e526);
let _e555 = agS_f((&param_26), (&param_27), (&param_28));
let _e559 = (*w_1);
param_29 = 0.4f;
param_30 = 1f;
let _e563 = (*w_1);
param_31 = _e563;
let _e564 = agS_f((&param_29), (&param_30), (&param_31));
return vec2<f32>(mix(mix(_e530, _e533, _e537), 0.5f, _e564), mix(((step(0.5f, _e543) * (1f - _e555)) * min(1f, ((_e546 * 2f) / _e559))), 0.12f, _e564));
}
fn agBeds_f(x_3: ptr<function, f32>, seed_2: ptr<function, f32>) -> vec2<f32> {
var a_2: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var b_1: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var c_7: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
let _e521 = (*x_3);
let _e522 = (*x_3);
let _e524 = (*seed_2);
let _e529 = (*x_3);
let _e534 = agPx;
let _e538 = given.uOwn[0i];
let _e540 = exp2((1.5f * _e538));
let _e542 = given.uTime;
let _e546 = given.uOwn[7i];
let _e549 = ((((_e521 + (0.012f * sin(((_e522 * 46f) + _e524)))) + (0.0035f * sin((_e529 * 103f)))) + ((_e542 * 0.005f) * _e546)) * _e540);
let _e550 = ((_e534 * 1.3f) * _e540);
param_32 = (_e549 * 22f);
param_33 = (22f * _e550);
let _e553 = (*seed_2);
param_34 = _e553;
let _e554 = agLay_f((&param_32), (&param_33), (&param_34));
a_2 = _e554;
let _e557 = (*seed_2);
param_35 = (_e549 * 63f);
param_36 = (63f * _e550);
param_37 = (_e557 + 8f);
let _e559 = agLay_f((&param_35), (&param_36), (&param_37));
b_1 = _e559;
let _e562 = (*seed_2);
param_38 = (_e549 * 170f);
param_39 = (170f * _e550);
param_40 = (_e562 + 3f);
let _e564 = agLay_f((&param_38), (&param_39), (&param_40));
c_7 = _e564;
let _e566 = a_2[0u];
let _e570 = b_1[0u];
let _e575 = c_7[0u];
let _e580 = a_2[1u];
let _e583 = b_1[1u];
let _e587 = c_7[1u];
return vec2<f32>((((0.35f + (0.9f * _e566)) * (0.55f + (0.7f * _e570))) * (0.75f + (0.5f * _e575))), clamp((((_e580 * 0.8f) + (_e583 * 0.6f)) + (_e587 * 0.4f)), 0f, 1f));
}
fn agUp_f(x_4: ptr<function, f32>) -> f32 {
let _e508 = (*x_4);
return max(_e508, 0f);
}
fn agRidge_f(x_5: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var phi_5780_: f32;
let _e518 = given.uOwn[1i];
phi_5780_ = 0f;
if (_e518 > 0f) {
let _e520 = (*x_5);
let _e522 = (*k);
let _e525 = (*k);
param_41 = vec2<f32>(((_e520 * 3.1f) + (_e522 * 4.3f)), (_e525 + 20f));
let _e528 = noise_f((&param_41));
let _e533 = (*k);
let _e537 = (*x_5);
let _e539 = (*k);
let _e541 = (*k);
param_42 = vec2<f32>(((_e537 * 7f) + _e539), (_e541 + 30f));
let _e544 = noise_f((&param_42));
phi_5780_ = (_e518 * (((0.3f * abs(((_e528 * 2f) - 1f))) * (1f - (0.25f * _e533))) + (0.12f * (0.5f - abs((_e544 - 0.5f))))));
}
let _e552 = phi_5780_;
let _e553 = -(_e518);
param_43 = _e553;
let _e554 = agUp_f((&param_43));
param_44 = _e553;
let _e557 = agUp_f((&param_44));
let _e560 = (*x_5);
let _e562 = (*k);
let _e565 = (*k);
param_45 = vec2<f32>(((_e560 * 2.3f) + (_e562 * 9.1f)), _e565);
let _e567 = noise_f((&param_45));
let _e570 = (*x_5);
let _e572 = (*k);
let _e575 = (*k);
param_46 = vec2<f32>(((_e570 * 6f) + (_e572 * 5f)), (_e575 + 3f));
let _e578 = noise_f((&param_46));
let _e582 = (*x_5);
let _e584 = (*k);
param_47 = vec2<f32>((_e582 * 24f), (_e584 + 8f));
let _e587 = noise_f((&param_47));
return ((_e552 - (0.17f * _e554)) + ((1f - (0.85f * _e557)) * ((((_e567 - 0.5f) * 0.2f) + ((_e578 - 0.5f) * 0.07f)) + ((_e587 - 0.5f) * 0.016f))));
}
fn agBank_f(x_6: ptr<function, f32>) -> f32 {
var param_48: vec2<f32>;
var param_49: vec2<f32>;
let _e510 = (*x_6);
param_48 = vec2<f32>((_e510 * 2.2f), 4f);
let _e513 = noise_f((&param_48));
let _e517 = (*x_6);
param_49 = vec2<f32>((_e517 * 11f), 7f);
let _e520 = noise_f((&param_49));
return ((-0.335f + (0.07f * (_e513 - 0.5f))) + (0.02f * (_e520 - 0.5f)));
}
fn agTwo_f(q_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_50: vec2<f32>;
var param_51: vec2<f32>;
let _e510 = (*q_2);
param_50 = _e510;
let _e511 = noise_f((&param_50));
let _e512 = (*q_2);
param_51 = (_e512 + vec2<f32>(31f, 31f));
let _e514 = noise_f((&param_51));
return (vec2<f32>(_e511, _e514) - vec2<f32>(0.5f, 0.5f));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_52: vec2<f32>;
var param_53: vec2<f32>;
let _e510 = (*p_4);
param_52 = _e510;
let _e511 = hash21_f((&param_52));
let _e512 = (*p_4);
param_53 = ((_e512 + vec2(_e511)) + vec2<f32>(17.3f, 17.3f));
let _e516 = hash21_f((&param_53));
return vec2<f32>(_e511, _e516);
}
fn agBreak_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var phi_5637_: vec2<f32>;
var phi_5636_: f32;
var phi_5635_: f32;
var phi_5634_: i32;
var phi_5641_: vec2<f32>;
var phi_5640_: f32;
var phi_5639_: f32;
var local_7: f32;
var local_8: f32;
var local_9: vec2<f32>;
var local_10: vec2<f32>;
var local_11: f32;
var local_12: f32;
let _e512 = (*p_5);
let _e514 = (*p_5);
param_54 = (_e514 * 5f);
let _e516 = noise_f((&param_54));
let _e517 = (*p_5);
param_55 = ((_e517 * 5f) + vec2<f32>(9f, 9f));
let _e520 = noise_f((&param_55));
let _e523 = ((_e512 * 2.3f) + (vec2<f32>(_e516, _e520) * 0.12f));
phi_5637_ = vec2<f32>(0f, 0f);
phi_5636_ = 9f;
phi_5635_ = 9f;
phi_5634_ = 0i;
loop {
let _e527 = phi_5637_;
let _e529 = phi_5636_;
let _e531 = phi_5635_;
let _e533 = phi_5634_;
local_7 = _e531;
local_8 = _e529;
local_9 = _e527;
if (_e533 < 9i) {
let _e545 = vec2<f32>(f32((_e533 - (i32(floor((f32(_e533) / f32(3i)))) * 3i))), f32((_e533 / 3i)));
let _e548 = (floor(_e523) + (_e545 - vec2<f32>(1f, 1f)));
param_56 = (_e548 + vec2<f32>(71f, 71f));
let _e550 = hash22_f((&param_56));
let _e553 = (((_e545 + vec2<f32>(-0.9f, -0.9f)) + (_e550 * 0.8f)) - fract(_e523));
let _e554 = dot(_e553, _e553);
if (_e554 < _e529) {
phi_5641_ = _e548;
phi_5640_ = _e554;
phi_5639_ = _e529;
} else {
phi_5641_ = _e527;
phi_5640_ = _e529;
phi_5639_ = min(_e531, _e554);
}
let _e558 = phi_5641_;
let _e560 = phi_5640_;
let _e562 = phi_5639_;
local_10 = _e558;
local_11 = _e560;
local_12 = _e562;
continue;
} else {
break;
}
continuing {
let _e586 = local_10;
phi_5637_ = _e586;
let _e589 = local_11;
phi_5636_ = _e589;
let _e592 = local_12;
phi_5635_ = _e592;
phi_5634_ = (_e533 + 1i);
}
}
let _e565 = local_7;
let _e568 = local_8;
agSeam = ((sqrt(_e565) - sqrt(_e568)) * 0.43478262f);
let _e572 = (*p_5);
let _e574 = local_9;
param_57 = (_e574 + vec2<f32>(8f, 8f));
let _e576 = hash22_f((&param_57));
let _e581 = given.uOwn[6i];
return (_e572 + (((_e576 - vec2<f32>(0.5f, 0.5f)) * 0.05f) * _e581));
}
fn agCountry_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var he: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var q_3: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var n_1: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var soft: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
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
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var rs: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var rg: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var bed: vec2<f32>;
var param_117: f32;
var param_118: f32;
var pc: vec4<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var lv: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var bl: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var f_1: vec3<f32>;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec3<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var phi_5836_: f32;
var phi_5782_: f32;
var phi_5781_: i32;
var phi_5880_: vec2<f32>;
var phi_5882_: f32;
var phi_5883_: f32;
var phi_5928_: f32;
var local_13: f32;
var phi_5785_: vec3<f32>;
var phi_5783_: vec3<f32>;
var phi_4015_: bool;
var phi_5794_: vec3<f32>;
var phi_5793_: vec3<f32>;
var phi_5787_: i32;
var phi_5864_: f32;
var phi_4162_: bool;
var phi_5867_: vec3<f32>;
var phi_5868_: vec3<f32>;
var phi_5898_: vec3<f32>;
var phi_5791_: vec3<f32>;
var local_14: vec3<f32>;
var phi_5795_: vec3<f32>;
var phi_5796_: vec3<f32>;
var phi_5797_: vec3<f32>;
var phi_5799_: vec3<f32>;
var phi_4655_: bool;
var phi_5806_: vec3<f32>;
var phi_5803_: f32;
var phi_5800_: i32;
var phi_5845_: vec3<f32>;
var phi_5846_: vec3<f32>;
var phi_5849_: f32;
var phi_5851_: vec3<f32>;
var phi_4786_: bool;
var phi_5861_: f32;
var phi_5899_: f32;
var phi_5802_: f32;
var phi_5801_: i32;
var phi_5838_: bool;
var phi_5840_: f32;
var phi_5900_: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: vec3<f32>;
var local_20: f32;
let _e638 = given.uRes[1u];
agPx = (1f / _e638);
let _e642 = given.uRes[0u];
let _e643 = (_e642 / _e638);
let _e645 = clamp((_e643 * 0.58823526f), 0.36f, 1.1f);
let _e647 = given.uCue;
let _e649 = given.uEnergy;
let _e650 = (0.5f + _e649);
let _e656 = given.uOwn[4i];
param_58 = -(_e656);
let _e658 = agUp_f((&param_58));
he = ((vec2<f32>((0.5f * _e643), 0.5f) - vec2<f32>(0.035f, 0.035f)) + vec2((0.5f * _e658)));
param_59 = _e656;
let _e662 = agUp_f((&param_59));
let _e665 = given.uOwn[5i];
param_60 = _e665;
let _e666 = agUp_f((&param_60));
param_61 = -(_e665);
let _e668 = agUp_f((&param_61));
let _e671 = given.uOwn[6i];
if (_e671 > 0f) {
let _e673 = (*p_6);
param_62 = _e673;
let _e674 = agBreak_f((&param_62));
(*p_6) = _e674;
}
let _e675 = (*p_6);
param_63 = (_e675 * 60f);
let _e677 = noise_f((&param_63));
let _e678 = (*p_6);
param_64 = ((_e678 * 7f) + vec2<f32>(2f, 2f));
let _e681 = noise_f((&param_64));
let _e683 = (*p_6);
param_65 = (_e683 * 23f);
let _e685 = noise_f((&param_65));
let _e689 = (((0.016f * _e681) + (0.012f * _e685)) + (0.006f * _e677));
let _e691 = he[0u];
let _e694 = (*p_6)[0u];
let _e697 = (*p_6)[1u];
let _e700 = (*p_6)[0u];
let _e701 = he[0u];
let _e706 = he[1u];
let _e708 = (*p_6)[1u];
let _e710 = (*p_6)[0u];
let _e713 = (*p_6)[1u];
let _e714 = he[1u];
let _e718 = max(max(((-(_e691) - _e694) + (0.008f * _e697)), ((_e700 - _e701) + _e689)), max(((-(_e706) - _e708) - (0.006f * _e710)), ((_e713 - _e714) + _e689)));
let _e720 = given.uTime;
let _e723 = (0.5f * sin((_e720 * 0.017f)));
let _e724 = (*p_6)[0u];
let _e726 = given.uLoop;
let _e729 = he[0u];
let _e731 = (_e724 - (((_e726 - 0.5f) * 2.1f) * _e729));
let _e732 = (*p_6)[0u];
let _e735 = (*p_6)[0u];
let _e739 = (*p_6)[1u];
let _e740 = (*p_6)[1u];
let _e744 = exp((((-((_e732 - _e723)) * (_e735 - _e723)) * 1.2f) - ((_e739 * _e740) * 1.5f)));
let _e748 = max(_e718, 0f);
let _e755 = vec3(_e662);
let _e756 = mix(((vec3<f32>(1.4f, 1.31f, 1.18f) * (0.75f + (0.25f * _e744))) * (1f - (0.5f * exp((_e748 * -111.111115f))))), vec3<f32>(0.03f, 0.028f, 0.032f), _e755);
let _e757 = agPx;
if (_e718 > _e757) {
return _e756;
}
let _e759 = (*p_6);
q_3 = _e759;
let _e760 = (*p_6);
param_66 = (_e760 * 4f);
let _e762 = noise_f((&param_66));
let _e764 = (*p_6);
param_67 = (_e764 * 9f);
let _e766 = noise_f((&param_67));
let _e767 = (*p_6);
param_68 = (_e767 * 19f);
let _e769 = noise_f((&param_68));
phi_5836_ = 0f;
phi_5782_ = 0f;
phi_5781_ = 0i;
loop {
let _e772 = phi_5836_;
let _e774 = phi_5782_;
let _e776 = phi_5781_;
local_13 = _e774;
local_17 = _e772;
if (_e776 < 3i) {
let _e778 = (_e776 == 0i);
if _e778 {
phi_5880_ = vec2<f32>(0.913f, -0.408f);
} else {
phi_5880_ = select(vec2<f32>(0.978f, -0.209f), vec2<f32>(0.929f, 0.37f), vec2((_e776 == 1i)));
}
let _e783 = phi_5880_;
n_1 = _e783;
let _e784 = (*p_6);
if _e778 {
phi_5883_ = (0.17f * _e645);
} else {
if (_e776 == 1i) {
phi_5882_ = (-0.62f * max(_e645, 0.6f));
} else {
phi_5882_ = (0.62f * _e645);
}
let _e792 = phi_5882_;
phi_5883_ = _e792;
}
let _e794 = phi_5883_;
let _e796 = (_e776 == 1i);
let _e801 = (((dot(_e784, _e783) - _e794) + (select(0.03f, -0.03f, _e796) * (_e762 - 0.5f))) + (0.01f * (_e769 - 0.5f)));
if (_e801 > 0f) {
let _e804 = n_1[1u];
let _e807 = n_1[0u];
let _e811 = q_3;
q_3 = (_e811 + (vec2<f32>(-(_e804), _e807) * select(0.022f, -0.014f, _e796)));
}
let _e813 = agPx;
let _e815 = abs(_e801);
param_69 = (_e813 * 1.2f);
param_70 = 0f;
param_71 = (_e815 - (0.0025f * max((_e766 - 0.4f), 0f)));
let _e820 = agS_f((&param_69), (&param_70), (&param_71));
let _e823 = given.uHits;
local_18 = max(_e774, _e820);
if (_e823 < 0.004f) {
phi_5928_ = _e772;
continue;
}
let _e825 = (*p_6)[1u];
let _e827 = ((_e825 - 0.58f) + _e823);
phi_5928_ = max(_e772, ((select(0.3f, 1.4f, _e778) * ((exp((_e815 * -28.571428f)) * 0.4f) + exp((_e815 * -333.33334f)))) * exp(((_e827 * -6.25f) * (_e827 * 6.25f)))));
continue;
} else {
break;
}
continuing {
let _e844 = phi_5928_;
phi_5836_ = _e844;
let _e1656 = local_18;
phi_5782_ = _e1656;
phi_5781_ = (_e776 + 1i);
}
}
let _e849 = local_13;
let _e851 = q_3;
param_72 = (_e851 * 4f);
let _e853 = agTwo_f((&param_72));
let _e855 = q_3;
param_73 = (_e855 * 16f);
let _e857 = noise_f((&param_73));
soft = ((_e853 * 0.05f) + vec2((0.012f * (_e857 - 0.5f))));
param_74 = 0.6f;
let _e862 = rot_f((&param_74));
let _e863 = q_3;
param_75 = ((_e862 * _e863) * 330f);
let _e866 = noise_f((&param_75));
param_76 = 0.7f;
let _e867 = rot_f((&param_76));
let _e868 = q_3;
param_77 = (((_e867 * _e868) * 5f) + vec2<f32>(2f, 2f));
let _e872 = noise_f((&param_77));
param_78 = 1.8f;
let _e874 = rot_f((&param_78));
let _e875 = q_3;
param_79 = ((_e874 * _e875) * 12f);
let _e878 = noise_f((&param_79));
let _e882 = soft[1u];
let _e884 = (((_e872 * 0.5f) + (_e878 * 0.3f)) + (_e882 * 4f));
let _e886 = q_3[0u];
let _e889 = q_3[1u];
param_80 = (vec2<f32>((_e886 * 2f), (_e889 * 6f)) + vec2<f32>(11f, 11f));
let _e893 = noise_f((&param_80));
let _e895 = q_3[0u];
let _e897 = q_3[1u];
param_81 = (vec2<f32>((_e895 * 4.6f), (_e897 * 13f)) + vec2<f32>(5f, 5f));
let _e901 = noise_f((&param_81));
let _e903 = ((_e893 * 0.55f) + (_e901 * 0.4f));
if (_e671 < 0f) {
let _e905 = q_3;
param_82 = ((_e905 * 2.6f) + vec2<f32>(5f, 5f));
let _e908 = agTwo_f((&param_82));
let _e910 = q_3;
param_83 = (_e910 * 6f);
let _e912 = agTwo_f((&param_83));
let _e916 = soft;
soft = (_e916 - (((_e908 * 0.3f) + (_e912 * 0.12f)) * _e671));
}
let _e918 = q_3;
param_84 = ((_e918 * 6f) + vec2<f32>(8f, 8f));
let _e921 = noise_f((&param_84));
param_85 = 0.35f;
param_86 = 0.65f;
param_87 = _e921;
let _e922 = agS_f((&param_85), (&param_86), (&param_87));
param_88 = 0f;
param_89 = 0.1f;
param_90 = _e726;
let _e923 = agS_f((&param_88), (&param_89), (&param_90));
param_91 = 1f;
param_92 = 0.9f;
param_93 = _e726;
let _e924 = agS_f((&param_91), (&param_92), (&param_93));
let _e929 = given.uLevel;
let _e940 = (*p_6)[0u];
let _e941 = he[0u];
let _e944 = ((_e940 / (2f * _e941)) + 0.5f);
let _e945 = (0.2f * _e645);
let _e946 = q_3;
let _e947 = soft;
let _e952 = length((((_e946 + _e947) - vec2<f32>(_e945, 0.13f)) * vec2<f32>(1f, 1.15f)));
let _e953 = q_3[1u];
let _e955 = (0.2f * (_e903 - 0.4f));
param_94 = -0.04f;
param_95 = 0.34f;
param_96 = (_e953 + _e955);
let _e957 = agS_f((&param_94), (&param_95), (&param_96));
let _e962 = (mix(vec3<f32>(1.4f, 1.02f, 0.62f), vec3<f32>(0.5f, 0.6f, 0.68f), vec3(_e957)) * (0.7f + (0.6f * _e903)));
let _e963 = (_e666 > 0f);
phi_5785_ = _e962;
if _e963 {
let _e966 = given.uKind[3i];
let _e970 = given.uKind[1i];
let _e972 = q_3[1u];
param_97 = -0.04f;
param_98 = 0.34f;
param_99 = (_e972 + _e955);
let _e974 = agS_f((&param_97), (&param_98), (&param_99));
phi_5785_ = mix(_e962, (mix((_e966 * _e966), (_e970 * _e970), vec3(_e974)) * (0.9f + (0.8f * _e903))), vec3(_e666));
}
let _e983 = phi_5785_;
let _e984 = q_3[0u];
param_100 = _e984;
let _e985 = agBank_f((&param_100));
let _e986 = q_3[1u];
let _e987 = (_e985 - _e986);
let _e990 = given.uOwn[2i];
param_101 = _e990;
let _e991 = agUp_f((&param_101));
param_102 = -(_e990);
let _e995 = agUp_f((&param_102));
let _e998 = q_3[1u];
let _e1000 = q_3[0u];
param_103 = vec2<f32>((_e1000 * 3f), 3f);
let _e1003 = noise_f((&param_103));
let _e1006 = q_3[0u];
param_104 = vec2<f32>((_e1006 * 21f), 3f);
let _e1009 = noise_f((&param_104));
let _e1011 = (((((-0.185f + (0.25f * _e991)) - (0.5f * _e995)) - _e998) + (0.016f * _e1003)) + (0.004f * _e1009));
let _e1012 = agPx;
if (_e1011 > _e1012) {
phi_5783_ = vec3<f32>(-9f, -9f, -9f);
} else {
let _e1014 = q_3[0u];
param_105 = _e1014;
param_106 = 0f;
let _e1015 = agRidge_f((&param_105), (&param_106));
let _e1018 = q_3[0u];
param_107 = _e1018;
param_108 = 1f;
let _e1019 = agRidge_f((&param_107), (&param_108));
let _e1022 = q_3[0u];
param_109 = _e1022;
param_110 = 2f;
let _e1023 = agRidge_f((&param_109), (&param_110));
let _e1027 = q_3[1u];
phi_5783_ = (vec3<f32>((0.1f + (_e1015 * 1.05f)), (0.005f + (_e1019 * 0.85f)), (-0.09f + (_e1023 * 0.65f))) - vec3(_e1027));
}
let _e1031 = phi_5783_;
rs = _e1031;
let _e1032 = agPx;
let _e1033 = (_e1011 < _e1032);
phi_4015_ = _e1033;
if _e1033 {
let _e1035 = rs[0u];
let _e1037 = rs[1u];
let _e1039 = rs[2u];
let _e1042 = agPx;
phi_4015_ = (max(_e1035, max(_e1037, _e1039)) < _e1042);
}
let _e1045 = phi_4015_;
phi_5794_ = _e983;
if _e1045 {
param_111 = ((_e952 * 0.9f) + (0.03f * _e903));
param_112 = 5f;
let _e1049 = agBeds_f((&param_111), (&param_112));
rg = _e1049;
param_113 = (_e952 * 1.5f);
let _e1051 = band_f((&param_113));
let _e1053 = rg[0u];
let _e1058 = rg[0u];
let _e1063 = rg[1u];
let _e1073 = given.uSpace;
let _e1083 = given.uMic;
let _e1089 = given.uKeys;
let _e1091 = rg[1u];
param_114 = 0.5f;
param_115 = 0.1f;
param_116 = _e952;
let _e1093 = agS_f((&param_114), (&param_115), (&param_116));
let _e1098 = (_e952 - (0.75f * (1f - _e647)));
phi_5794_ = (((mix((_e983 * ((0.84f + (0.2f * _e1053)) + (((0.14f * _e650) * _e1051) * _e1058))), vec3<f32>(1.4f, 1.2f, 0.95f), vec3((_e1063 * (0.12f + ((0.22f * _e650) * _e1051))))) + (((vec3<f32>(1f, 0.7f, 0.38f) * ((0.3f + (0.4f * _e929)) + (0.6f * _e647))) + (vec3<f32>(0.7f, 0.3f, 0.1f) * _e1083)) * exp(((-(_e952) * _e952) * mix(44f, 20f, _e1073))))) + (((vec3<f32>(0.8f, 0.6f, 0.35f) * _e1089) * _e1091) * _e1093)) + ((vec3<f32>(0.5f, 0.32f, 0.16f) * _e647) * exp(((_e1098 * -14.285714f) * (_e1098 * 14.285714f)))));
}
let _e1107 = phi_5794_;
phi_5793_ = _e1107;
phi_5787_ = 0i;
loop {
let _e1109 = phi_5793_;
let _e1111 = phi_5787_;
local_14 = _e1109;
local_19 = _e1109;
if (_e1111 < 3i) {
let _e1113 = f32(_e1111);
let _e1115 = rs[_e1111];
if (_e1111 < 2i) {
let _e1119 = rs[(_e1111 + 1i)];
phi_5864_ = _e1119;
} else {
phi_5864_ = _e1011;
}
let _e1121 = phi_5864_;
let _e1122 = agPx;
let _e1124 = (_e1115 < -(_e1122));
phi_4162_ = _e1124;
if !(_e1124) {
let _e1127 = agPx;
phi_4162_ = (max(_e1121, _e1011) > _e1127);
}
let _e1130 = phi_4162_;
if _e1130 {
phi_5898_ = _e1109;
continue;
}
if (_e1111 == 0i) {
phi_5867_ = vec3<f32>(0.42f, 0.4f, 0.4f);
} else {
phi_5867_ = select(vec3<f32>(0.52f, 0.17f, 0.05f), vec3<f32>(0.8f, 0.4f, 0.14f), vec3((_e1111 == 1i)));
}
let _e1136 = phi_5867_;
phi_5868_ = _e1136;
if _e963 {
let _e1139 = given.uKind[2i];
let _e1142 = given.uKind[0i];
let _e1145 = mix(_e1139, _e1142, vec3((0.5f * _e1113)));
phi_5868_ = mix(_e1136, ((_e1145 * _e1145) * (1.1f - (0.2f * _e1113))), vec3(_e666));
}
let _e1153 = phi_5868_;
let _e1155 = soft[0u];
let _e1158 = soft[1u];
param_117 = ((_e1115 + (_e1155 * 0.5f)) + _e1158);
param_118 = ((_e1113 * 17f) + 2f);
let _e1162 = agBeds_f((&param_117), (&param_118));
bed = _e1162;
param_119 = vec2<f32>(_e944, ((_e1113 + 0.6f) * 0.23809525f));
let _e1166 = piece_f((&param_119));
pc = _e1166;
let _e1168 = bed[0u];
let _e1170 = given.uTone;
param_120 = 0f;
param_121 = 0.2f;
param_122 = (_e1115 + (0.4f * (_e884 - 0.5f)));
let _e1182 = agS_f((&param_120), (&param_121), (&param_122));
let _e1184 = given.uSpace;
let _e1193 = bed[1u];
let _e1198 = _e1166.xyz;
let _e1200 = pc[3u];
let _e1205 = pc[3u];
let _e1214 = bed[0u];
param_123 = 0.01f;
param_124 = 0f;
param_125 = (_e1115 + (0.012f * (_e866 - 0.5f)));
let _e1222 = agS_f((&param_123), (&param_124), (&param_125));
let _e1224 = q_3;
param_126 = (_e1224 * 12f);
let _e1226 = noise_f((&param_126));
param_127 = 0.2f;
param_128 = 0.7f;
param_129 = _e1226;
let _e1227 = agS_f((&param_127), (&param_128), (&param_129));
let _e1234 = agPx;
param_130 = -(_e1234);
let _e1236 = agPx;
param_131 = _e1236;
param_132 = _e1115;
let _e1237 = agS_f((&param_130), (&param_131), (&param_132));
phi_5898_ = mix(_e1109, mix(((mix(mix(((_e1153 * mix(0.6f, _e1168, (0.7f + (0.3f * _e1170)))) * (0.35f + (1.3f * _e884))), (_e983 * vec3<f32>(0.95f, 0.8f, 0.6f)), vec3((_e1182 * ((0.5f + (0.4f * _e1184)) - (0.2f * _e1113))))), vec3<f32>(1.2f, 1f, 0.78f), vec3(((_e1193 * 0.4f) * _e922))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e1198 / vec3(max(_e1200, 0.05f)))), vec3((0.5f * clamp(_e1205, 0f, 1f))))) + (((((_e1198 * _e1198) * _e650) * 0.4f) * _e1214) * (0.4f + _e884))), vec3<f32>(0.08f, 0.035f, 0.018f), vec3((((0.8f * _e1222) * _e1227) * (0.3f + (0.35f * _e1113))))), vec3(_e1237));
continue;
} else {
break;
}
continuing {
let _e1241 = phi_5898_;
phi_5793_ = _e1241;
phi_5787_ = (_e1111 + 1i);
}
}
let _e1243 = agPx;
let _e1246 = agPx;
let _e1678 = local_19;
phi_5795_ = _e1678;
if ((_e1011 > -(_e1243)) && (_e987 < _e1246)) {
param_133 = _e1011;
param_134 = 33f;
let _e1249 = agBeds_f((&param_133), (&param_134));
lv = _e1249;
let _e1250 = q_3[0u];
let _e1252 = soft[0u];
let _e1254 = ((_e1250 + _e1252) - _e945);
let _e1261 = exp(((_e1254 * -3f) * (_e1254 * 3f)));
let _e1265 = lv[0u];
let _e1273 = (mix(vec3<f32>(0.16f, 0.26f, 0.33f), mix(vec3<f32>(0.6f, 0.62f, 0.6f), (vec3<f32>(1.5f, 1.1f, 0.66f) * (1f + (0.4f * _e647))), vec3(_e1261)), vec3(clamp(((_e1265 * 1.2f) - 0.2f), 0f, 1f))) * (0.7f + (0.5f * _e903)));
phi_5791_ = _e1273;
if _e963 {
let _e1276 = given.uKind[0i];
let _e1283 = lv[0u];
phi_5791_ = mix(_e1273, (mix(((_e1276 * _e1276) * 0.6f), _e983, vec3((0.35f + (0.5f * _e1261)))) * (0.5f + (0.8f * _e1283))), vec3(_e666));
}
let _e1290 = phi_5791_;
let _e1293 = given.uKind[2i];
let _e1301 = max((_e1011 - (0.04f * (_e922 - 0.3f))), 0f);
let _e1309 = lv[1u];
let _e1311 = given.uHigh;
param_135 = 0.01f;
param_136 = 0.03f;
param_137 = _e1011;
let _e1315 = agS_f((&param_135), (&param_136), (&param_137));
let _e1319 = agPx;
param_138 = -(_e1319);
let _e1321 = agPx;
param_139 = _e1321;
param_140 = _e1011;
let _e1322 = agS_f((&param_138), (&param_139), (&param_140));
let _e1325 = local_14;
phi_5795_ = mix(_e1325, mix(mix(_e1290, mix(vec3<f32>(0.42f, 0.17f, 0.06f), ((_e1293 * _e1293) * 0.6f), vec3(_e666)), vec3((exp((_e1301 * -33.333336f)) * 0.7f))), vec3<f32>(1.2f, 1.1f, 0.95f), vec3(((_e1309 * (0.2f + (0.4f * _e1311))) * _e1315))), vec3(_e1322));
}
let _e1328 = phi_5795_;
let _e1329 = agPx;
phi_5796_ = _e1328;
if (_e987 > -(_e1329)) {
let _e1333 = soft[0u];
let _e1336 = soft[1u];
param_141 = ((_e987 + (_e1333 * 0.7f)) + (_e1336 * 0.6f));
param_142 = 71f;
let _e1339 = agBeds_f((&param_141), (&param_142));
bl = _e1339;
param_143 = vec2<f32>(_e944, 0.85f);
let _e1341 = piece_f((&param_143));
param_144 = 0f;
param_145 = 0.14f;
param_146 = (_e987 + (0.2f * (_e884 - 0.5f)));
let _e1345 = agS_f((&param_144), (&param_145), (&param_146));
let _e1350 = given.uKind[0i];
let _e1358 = bl[0u];
let _e1364 = bl[1u];
let _e1369 = _e1341.xyz;
let _e1373 = bl[0u];
let _e1375 = bl[0u];
let _e1378 = agPx;
param_147 = -(_e1378);
let _e1380 = agPx;
param_148 = _e1380;
param_149 = _e987;
let _e1381 = agS_f((&param_147), (&param_148), (&param_149));
phi_5796_ = mix(_e1328, (mix((((mix(vec3<f32>(0.07f, 0.035f, 0.022f), vec3<f32>(0.34f, 0.1f, 0.03f), vec3(_e1345)) * mix(vec3<f32>(1f, 1f, 1f), ((_e1350 * _e1350) * vec3<f32>(2f, 5f, 12f)), vec3((_e666 * 0.7f)))) * _e1358) * (0.35f + (1.3f * _e884))), vec3<f32>(1f, 0.8f, 0.58f), vec3(((_e1364 * 0.35f) * _e922))) + (((((_e1369 * _e1369) * _e650) * 0.26f) * _e1373) * _e1375)), vec3(_e1381));
}
let _e1385 = phi_5796_;
let _e1386 = (_e1385 * ((0.85f + (0.3f * _e744)) + ((((0.12f + (0.5f * _e929)) * _e650) * (_e923 * _e924)) * exp(((-(_e731) * _e731) * 26f)))));
phi_5797_ = _e1386;
if (_e668 > 0f) {
phi_5797_ = mix(_e1386, (vec3<f32>(1.3f, 1.24f, 1.12f) * clamp((0.2f + (0.62f * dot((_e1386 * _e1386), vec3<f32>(0.4f, 0.55f, 0.25f)))), 0f, 1f)), vec3(_e668));
}
let _e1397 = phi_5797_;
let _e1398 = (_e662 > 0f);
phi_5799_ = _e1397;
if _e1398 {
let _e1408 = q_3[0u];
phi_5799_ = (_e1397 * mix(vec3<f32>(1f, 1f, 1f), ((vec3<f32>(0.2f, 0.27f, 0.4f) + ((vec3<f32>(0.95f, 1f, 1.05f) * (0.6f + (0.6f * _e929))) * exp(((-(_e952) * _e952) * 9f)))) + ((vec3<f32>(0.5f, 0.5f, 0.5f) * exp(-(pow((abs((_e1408 - _e945)) * 4f), 2f)))) * step(0f, _e1011))), _e755));
}
let _e1422 = phi_5799_;
let _e1423 = agPx;
let _e1425 = (_e1398 && (_e1011 < _e1423));
phi_4655_ = _e1425;
if _e1425 {
let _e1427 = rs[0u];
let _e1429 = rs[1u];
let _e1431 = rs[2u];
let _e1434 = agPx;
phi_4655_ = (max(_e1427, max(_e1429, _e1431)) < _e1434);
}
let _e1437 = phi_4655_;
phi_5806_ = _e1422;
if _e1437 {
param_150 = 0.072f;
param_151 = 0.066f;
param_152 = _e952;
let _e1439 = agS_f((&param_150), (&param_151), (&param_152));
phi_5806_ = (_e1422 + (((vec3<f32>(1.3f, 1.25f, 1.1f) * _e662) * _e1439) * (0.7f + (0.5f * _e884))));
}
let _e1446 = phi_5806_;
phi_5803_ = 0f;
phi_5800_ = 0i;
loop {
let _e1449 = phi_5803_;
let _e1451 = phi_5800_;
local_20 = _e1449;
let _e1454 = given.uOwn[3i];
let _e1455 = (_e1454 > 0f);
local_15 = _e1454;
if (_e1451 < select(3i, 6i, _e1455)) {
let _e1458 = (_e1451 == 0i);
if _e1458 {
let _e1460 = given.uDrone;
phi_5846_ = vec3<f32>(-0.5f, 0.6f, _e1460);
} else {
if (_e1451 == 1i) {
let _e1464 = given.uPhrase;
phi_5845_ = vec3<f32>(-0.17f, 0.22f, _e1464);
} else {
let _e1467 = given.uTexture;
phi_5845_ = vec3<f32>(0.56f, 0.34f, _e1467);
}
let _e1470 = phi_5845_;
phi_5846_ = _e1470;
}
let _e1472 = phi_5846_;
f_1 = _e1472;
if _e1455 {
if (_e1451 < 3i) {
let _e1474 = f_1;
phi_5851_ = (_e1474 * vec3<f32>(1f, (1f + (0.3f * _e1454)), 1f));
} else {
let _e1479 = (_e1451 == 3i);
if _e1479 {
phi_5849_ = 0.16f;
} else {
phi_5849_ = select(0.82f, -0.78f, (_e1451 == 4i));
}
let _e1483 = phi_5849_;
let _e1488 = given.uPad;
phi_5851_ = vec3<f32>(_e1483, ((select(0.5f, 0.72f, _e1479) * _e1454) + 0.001f), _e1488);
}
let _e1491 = phi_5851_;
f_1 = _e1491;
}
let _e1493 = f_1;
let _e1495 = (_e1493.xy * vec2<f32>(_e645, sqrt(_e645)));
f_1[0u] = _e1495.x;
f_1[1u] = _e1495.y;
let _e1500 = q_3[0u];
let _e1501 = f_1[0u];
let _e1504 = f_1[1u];
let _e1506 = (abs((_e1500 - _e1501)) > (_e1504 * 1.1f));
phi_4786_ = _e1506;
if !(_e1506) {
let _e1508 = q_3[1u];
let _e1509 = f_1[1u];
phi_4786_ = (_e1508 > ((_e1509 * 1.1f) - 0.3f));
}
let _e1514 = phi_4786_;
if _e1514 {
phi_5899_ = _e1449;
continue;
}
let _e1515 = q_3;
let _e1516 = f_1[0u];
let _e1517 = f_1[0u];
param_153 = _e1517;
let _e1518 = agBank_f((&param_153));
let _e1522 = f_1[1u];
if _e1458 {
phi_5861_ = 3f;
} else {
phi_5861_ = select(15f, 8f, (_e1451 == 1i));
}
let _e1528 = phi_5861_;
let _e1529 = agPx;
let _e1530 = f_1[1u];
let _e1533 = f_1[2u];
param_154 = ((_e1515 - vec2<f32>(_e1516, (_e1518 - 0.01f))) / vec2(_e1522));
param_155 = _e1528;
param_156 = (_e1529 / _e1530);
param_157 = (0.86f + (0.15f * _e1533));
let _e1536 = agFern_f((&param_154), (&param_155), (&param_156), (&param_157));
phi_5899_ = max(_e1449, _e1536);
continue;
} else {
break;
}
continuing {
let _e1539 = phi_5899_;
phi_5803_ = _e1539;
phi_5800_ = (_e1451 + 1i);
}
}
let _e1695 = local_20;
phi_5802_ = _e1695;
phi_5801_ = 0i;
loop {
let _e1542 = phi_5802_;
let _e1544 = phi_5801_;
local_16 = _e1542;
if (_e1544 < 2i) {
let _e1546 = (_e1544 == 0i);
if _e1546 {
phi_5838_ = (abs(_e987) > 0.12f);
} else {
let _e1550 = rs[1u];
phi_5838_ = (abs((_e1550 + 0.02f)) > 0.06f);
}
let _e1555 = phi_5838_;
if _e1555 {
phi_5900_ = _e1542;
continue;
}
let _e1556 = select(0.05f, 0.075f, _e1546);
let _e1557 = q_3[0u];
let _e1559 = floor((_e1557 / _e1556));
param_158 = ((_e1559 + 3f) + (f32(_e1544) * 60f));
let _e1564 = hash11_f((&param_158));
let _e1566 = ((_e1559 + 0.5f) * _e1556);
let _e1569 = (_e1556 * (0.6f + (0.5f * _e1564)));
if (_e1564 < select(0.45f, 0.2f, _e1546)) {
phi_5900_ = _e1542;
continue;
}
if _e1546 {
param_159 = _e1566;
let _e1572 = agBank_f((&param_159));
phi_5840_ = (_e1572 - 0.008f);
} else {
param_160 = _e1566;
param_161 = 1f;
let _e1574 = agRidge_f((&param_160), (&param_161));
phi_5840_ = ((_e1574 * 0.85f) + 0.001f);
}
let _e1578 = phi_5840_;
let _e1579 = q_3;
let _e1585 = agPx;
let _e1588 = given.uPad;
param_162 = ((_e1579 - vec2<f32>(_e1566, _e1578)) / vec2(_e1569));
param_163 = (_e1564 * 40f);
param_164 = (_e1585 / _e1569);
param_165 = (0.88f + (0.12f * _e1588));
let _e1591 = agFern_f((&param_162), (&param_163), (&param_164), (&param_165));
phi_5900_ = max(_e1542, (_e1591 * select(0.75f, 1f, _e1546)));
continue;
} else {
break;
}
continuing {
let _e1596 = phi_5900_;
phi_5802_ = _e1596;
phi_5801_ = (_e1544 + 1i);
}
}
let _e1599 = local_15;
param_166 = -(_e1599);
let _e1601 = agUp_f((&param_166));
let _e1604 = local_16;
let _e1617 = given.uKind[4i];
let _e1622 = local_17;
let _e1625 = given.uHits;
param_167 = (mix((mix(_e1446, vec3<f32>(0.02f, 0.012f, 0.009f), vec3(((_e1604 * (1f - _e1601)) * 0.96f))) * (0.92f + (0.16f * _e866))), vec3<f32>(1.2f, 1.1f, 0.95f), vec3(((_e849 * (0.3f + (0.7f * _e766))) * 0.55f))) + (((((((_e1617 * _e1617) * 0.6f) + vec3<f32>(0.5f, 0.4f, 0.27f)) * _e1622) * _e1625) * _e650) * 1.3f));
let _e1630 = (*p_6);
param_168 = _e1630;
let _e1631 = agMend_f((&param_167), (&param_168));
let _e1635 = (*p_6)[0u];
let _e1636 = he[0u];
let _e1638 = (*p_6)[1u];
let _e1639 = he[1u];
param_169 = -0.02f;
param_170 = -0.005f;
param_171 = (max((_e1635 - _e1636), (_e1638 - _e1639)) + _e689);
let _e1643 = agS_f((&param_169), (&param_170), (&param_171));
let _e1647 = agPx;
param_172 = -(_e1647);
let _e1649 = agPx;
param_173 = _e1649;
param_174 = _e718;
let _e1650 = agS_f((&param_172), (&param_173), (&param_174));
return mix(mix(_e1631, (vec3<f32>(0.95f, 0.86f, 0.72f) * (0.55f + (0.6f * _e677))), vec3((_e1643 * 0.8f))), _e756, vec3(_e1650));
}
fn agCrystals_f(p_7: ptr<function, vec2<f32>>, lamp: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_175: vec2<f32>;
var h_1: vec2<f32>;
var param_176: vec2<f32>;
var v: vec2<f32>;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var phi_5694_: vec2<f32>;
var phi_5693_: f32;
var phi_5692_: f32;
var phi_5691_: i32;
var phi_5698_: vec2<f32>;
var phi_5697_: f32;
var phi_5696_: f32;
var local_21: f32;
var local_22: f32;
var local_23: vec2<f32>;
var local_24: vec2<f32>;
var local_25: f32;
var local_26: f32;
let _e521 = (*p_7);
let _e522 = (_e521 * vec2<f32>(30.30303f, 30.30303f));
(*at) = vec2<f32>(0f, 0f);
phi_5694_ = vec2<f32>(0f, 0f);
phi_5693_ = 9f;
phi_5692_ = 9f;
phi_5691_ = 0i;
loop {
let _e526 = phi_5694_;
let _e528 = phi_5693_;
let _e530 = phi_5692_;
let _e532 = phi_5691_;
local_21 = _e530;
local_22 = _e528;
local_23 = _e526;
if (_e532 < 9i) {
let _e544 = vec2<f32>(f32((_e532 - (i32(floor((f32(_e532) / f32(3i)))) * 3i))), f32((_e532 / 3i)));
let _e547 = (floor(_e522) + (_e544 - vec2<f32>(1f, 1f)));
param_175 = (_e547 + vec2<f32>(40f, 40f));
let _e549 = hash22_f((&param_175));
let _e552 = (((_e544 + vec2<f32>(-0.9f, -0.9f)) + (_e549 * 0.8f)) - fract(_e522));
let _e553 = dot(_e552, _e552);
if (_e553 < _e528) {
(*at) = _e552;
phi_5698_ = _e547;
phi_5697_ = _e553;
phi_5696_ = _e528;
} else {
phi_5698_ = _e526;
phi_5697_ = _e528;
phi_5696_ = min(_e530, _e553);
}
let _e557 = phi_5698_;
let _e559 = phi_5697_;
let _e561 = phi_5696_;
local_24 = _e557;
local_25 = _e559;
local_26 = _e561;
continue;
} else {
break;
}
continuing {
let _e642 = local_24;
phi_5694_ = _e642;
let _e645 = local_25;
phi_5693_ = _e645;
let _e648 = local_26;
phi_5692_ = _e648;
phi_5691_ = (_e532 + 1i);
}
}
let _e564 = local_21;
let _e567 = local_22;
let _e571 = local_23;
param_176 = (_e571 + vec2<f32>(5f, 5f));
let _e573 = hash22_f((&param_176));
h_1 = _e573;
let _e574 = (*at);
let _e578 = (-(_e574) + ((_e573 - vec2<f32>(0.5f, 0.5f)) * 0.55f));
v = _e578;
let _e579 = (*at);
(*at) = (_e579 * 0.033f);
let _e582 = h_1[0u];
let _e583 = (_e582 * 6.2831855f);
let _e585 = v[1u];
let _e588 = v[0u];
let _e590 = (atan2((_e585 + 0.00001f), _e588) - _e583);
let _e592 = (_e590 * 0.9549296f);
let _e593 = floor(_e592);
let _e594 = fract(_e592);
let _e595 = agPx;
let _e597 = length(_e578);
let _e600 = (_e593 + 0.5f);
let _e603 = ((_e600 * 1.0471976f) + _e583);
let _e607 = (*lamp);
let _e608 = (*p_7);
let _e614 = (0.5f + (0.5f * dot(vec2<f32>(cos(_e603), sin(_e603)), normalize(((_e607 - _e608) + vec2<f32>(0.0001f, 0.0001f))))));
let _e615 = (_e593 + 12f);
let _e621 = h_1[1u];
param_177 = ((_e615 - (floor((_e615 / 6f)) * 6f)) + (_e621 * 50f));
let _e624 = hash11_f((&param_177));
param_178 = (0.05f + ((_e595 * 30.30303f) / (_e597 + 0.02f)));
param_179 = 0f;
param_180 = min(_e594, (1f - _e594));
let _e635 = agS_f((&param_178), (&param_179), (&param_180));
param_181 = 0.05f;
param_182 = 0.3f;
param_183 = _e597;
let _e636 = agS_f((&param_181), (&param_182), (&param_183));
let _e638 = h_1[1u];
return vec4<f32>(((0.08f + (((0.92f * _e614) * _e614) * _e614)) * (0.3f + (0.9f * _e624))), (_e635 * _e636), (sqrt(_e564) - sqrt(_e567)), _e638);
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e508 = (*k_1);
(*k_1) = clamp(_e508, 0f, 4f);
let _e510 = (*k_1);
let _e512 = i32(floor(_e510));
let _e515 = given.uKind[_e512];
let _e520 = given.uKind[min((_e512 + 1i), 4i)];
let _e521 = (*k_1);
return mix(_e515, _e520, vec3(fract(_e521)));
}
fn agThrough_f(t: ptr<function, f32>) -> vec3<f32> {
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
param_184 = 0.02f;
param_185 = 0.1f;
let _e529 = (*t);
param_186 = _e529;
let _e530 = agS_f((&param_184), (&param_185), (&param_186));
param_187 = 0.14f;
param_188 = 0.26f;
let _e533 = (*t);
param_189 = _e533;
let _e534 = agS_f((&param_187), (&param_188), (&param_189));
param_190 = 0.24f;
param_191 = 0.36f;
let _e537 = (*t);
param_192 = _e537;
let _e538 = agS_f((&param_190), (&param_191), (&param_192));
param_193 = 0.4f;
param_194 = 0.5f;
let _e541 = (*t);
param_195 = _e541;
let _e542 = agS_f((&param_193), (&param_194), (&param_195));
param_196 = 0.5f;
param_197 = 0.56f;
let _e545 = (*t);
param_198 = _e545;
let _e546 = agS_f((&param_196), (&param_197), (&param_198));
param_199 = 0.58f;
param_200 = 0.7f;
let _e549 = (*t);
param_201 = _e549;
let _e550 = agS_f((&param_199), (&param_200), (&param_201));
param_202 = 0.72f;
param_203 = 0.8f;
let _e553 = (*t);
param_204 = _e553;
let _e554 = agS_f((&param_202), (&param_203), (&param_204));
return mix(mix(mix(mix(mix(mix(mix(vec3<f32>(0.05f, 0.035f, 0.028f), vec3<f32>(0.17f, 0.12f, 0.095f), vec3(_e530)), vec3<f32>(0.34f, 0.15f, 0.055f), vec3(_e534)), vec3<f32>(1f, 0.39f, 0.065f), vec3(_e538)), vec3<f32>(1f, 0.68f, 0.33f), vec3(_e542)), vec3<f32>(0.5f, 0.63f, 0.75f), vec3(_e546)), vec3<f32>(0.12f, 0.25f, 0.5f), vec3(_e550)), vec3<f32>(0.72f, 0.82f, 0.95f), vec3(_e554));
}
fn agSway_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e508 = (*p_8);
let _e510 = (*p_8)[1u];
let _e514 = (*p_8)[1u];
let _e517 = (*p_8)[0u];
let _e523 = (*p_8)[0u];
let _e527 = (*p_8)[0u];
let _e529 = (*p_8)[1u];
return (_e508 + (vec2<f32>((sin(((_e510 * 9f) + 1f)) + (0.6f * sin(((_e514 * 21f) + (_e517 * 7f))))), (sin(((_e523 * 8f) + 2f)) + (0.7f * sin(((_e527 * 17f) - (_e529 * 6f)))))) * 0.018f));
}
fn agWall_f(p_9: ptr<function, vec2<f32>>, eyes: ptr<function, bool>) -> vec2<f32> {
var b_2: vec3<f32>;
var a_3: vec3<f32>;
var h_2: vec2<f32>;
var param_205: vec2<f32>;
var phi_5675_: f32;
var phi_5645_: f32;
var phi_5644_: f32;
var phi_5643_: f32;
var phi_5642_: i32;
var phi_5690_: f32;
var phi_5686_: f32;
var phi_785_: bool;
var phi_5687_: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var phi_5671_: f32;
var phi_5650_: f32;
var phi_5648_: f32;
var phi_5651_: f32;
var phi_5646_: i32;
var local_30: f32;
var phi_5657_: f32;
var phi_5653_: f32;
var phi_907_: bool;
var phi_5658_: f32;
var phi_5654_: i32;
var local_31: f32;
var phi_5663_: f32;
var phi_5664_: f32;
var phi_5661_: i32;
var phi_5662_: f32;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
b_2 = vec3<f32>(-0.58f, -0.25f, 0.6f);
phi_5675_ = 0f;
phi_5645_ = 0f;
phi_5644_ = -1f;
phi_5643_ = 9f;
phi_5642_ = 0i;
loop {
let _e519 = phi_5675_;
let _e521 = phi_5645_;
let _e523 = phi_5644_;
let _e525 = phi_5643_;
let _e527 = phi_5642_;
local_27 = _e525;
local_28 = _e523;
local_29 = _e521;
local_36 = _e521;
local_37 = _e523;
local_38 = _e525;
if (_e527 < 17i) {
let _e530 = table_0[_e527];
a_3 = _e530;
let _e531 = b_2;
let _e533 = _e530.xy;
let _e534 = (_e531.xy - _e533);
let _e535 = (*p_9);
let _e536 = (_e535 - _e533);
let _e537 = length(_e534);
let _e541 = clamp((dot(_e536, _e534) / (_e537 * _e537)), 0f, 1f);
let _e546 = a_3[2u];
let _e548 = b_2[2u];
let _e550 = (length((_e536 - (_e534 * _e541))) * mix(_e546, _e548, _e541));
phi_5690_ = _e521;
phi_5686_ = _e525;
if (_e550 < _e525) {
phi_5690_ = (_e519 + ((1f - _e541) * _e537));
phi_5686_ = _e550;
}
let _e556 = phi_5690_;
let _e558 = phi_5686_;
let _e560 = a_3[1u];
let _e562 = (*p_9)[1u];
let _e565 = b_2[1u];
let _e566 = (*p_9)[1u];
let _e568 = ((_e560 > _e562) != (_e565 > _e566));
local_33 = _e556;
local_35 = _e558;
phi_785_ = _e568;
if _e568 {
let _e570 = (*p_9)[0u];
let _e572 = b_2[0u];
let _e574 = a_3[0u];
let _e576 = (*p_9)[1u];
let _e577 = a_3[1u];
let _e580 = b_2[1u];
let _e581 = a_3[1u];
let _e584 = a_3[0u];
phi_785_ = (_e570 < ((((_e572 - _e574) * (_e576 - _e577)) / (_e580 - _e581)) + _e584));
}
let _e588 = phi_785_;
phi_5687_ = _e523;
if _e588 {
phi_5687_ = -(_e523);
}
let _e591 = phi_5687_;
b_2 = _e530;
local_32 = (_e519 + _e537);
local_34 = _e591;
continue;
} else {
break;
}
continuing {
let _e752 = local_32;
phi_5675_ = _e752;
let _e755 = local_33;
phi_5645_ = _e755;
let _e758 = local_34;
phi_5644_ = _e758;
let _e761 = local_35;
phi_5643_ = _e761;
phi_5642_ = (_e527 + 1i);
}
}
let _e596 = given.uOwn[1i];
let _e772 = local_36;
phi_5671_ = _e772;
let _e775 = local_37;
phi_5650_ = _e775;
let _e778 = local_38;
phi_5648_ = _e778;
if (_e596 > 0f) {
let _e599 = local_27;
let _e601 = local_28;
let _e603 = (*p_9);
let _e607 = mix((_e599 * _e601), ((0.4f - length(_e603)) * 0.95f), _e596);
let _e609 = (*p_9)[1u];
let _e611 = (*p_9)[0u];
let _e616 = local_29;
phi_5671_ = mix(_e616, (0.4f * atan2(_e609, (_e611 - 0.00001f))), _e596);
phi_5650_ = sign(_e607);
phi_5648_ = abs(_e607);
}
let _e621 = phi_5671_;
let _e623 = phi_5650_;
let _e625 = phi_5648_;
phi_5657_ = _e625;
phi_5653_ = _e623;
if (_e596 < 0f) {
phi_5651_ = -9f;
phi_5646_ = 0i;
loop {
let _e628 = phi_5651_;
let _e630 = phi_5646_;
local_30 = _e628;
if (_e630 < 6i) {
let _e632 = (*p_9);
let _e634 = table_1[_e630];
let _e647 = table_1[_e630][2u];
local_39 = max(_e628, ((1f - (length(((_e632 - _e634.xy) * vec2<f32>(1f, (1f + (0.25f * sin((f32(_e630) * 2f))))))) / _e647)) * 0.37f));
continue;
} else {
break;
}
continuing {
let _e781 = local_39;
phi_5651_ = _e781;
phi_5646_ = (_e630 + 1i);
}
}
let _e656 = local_30;
let _e657 = mix((_e625 * _e623), _e656, -(_e596));
phi_5657_ = abs(_e657);
phi_5653_ = sign(_e657);
}
let _e661 = phi_5657_;
let _e663 = phi_5653_;
let _e664 = (*eyes);
phi_907_ = _e664;
if _e664 {
let _e667 = given.uOwn[3i];
phi_907_ = (_e667 > 0f);
}
let _e670 = phi_907_;
let _e671 = (_e663 > 0f);
phi_5663_ = _e661;
if (_e670 && _e671) {
let _e673 = (*p_9);
let _e674 = (_e673 * 5.2f);
phi_5658_ = 9f;
phi_5654_ = 0i;
loop {
let _e677 = phi_5658_;
let _e679 = phi_5654_;
local_31 = _e677;
if (_e679 < 9i) {
let _e692 = (floor(_e674) + vec2<f32>(f32((_e679 - (i32(floor((f32(_e679) / f32(3i)))) * 3i))), f32((_e679 / 3i))));
param_205 = (_e692 + vec2<f32>(12f, 12f));
let _e695 = hash22_f((&param_205));
h_2 = _e695;
let _e702 = h_2[1u];
let _e705 = h_2[0u];
local_40 = min(_e677, ((length((((_e692 + vec2<f32>(-0.8f, -0.8f)) + (_e695 * 0.6f)) - _e674)) * (0.75f + ((0.9f * _e702) * _e705))) * 0.1923077f));
continue;
} else {
break;
}
continuing {
let _e789 = local_40;
phi_5658_ = _e789;
phi_5654_ = (_e679 + 1i);
}
}
let _e713 = local_31;
let _e719 = given.uOwn[3i];
phi_5663_ = mix(_e661, min(_e661, (0.05f + (_e713 * 2.1f))), _e719);
}
let _e722 = phi_5663_;
let _e723 = (*eyes);
phi_5662_ = _e722;
if (_e723 && _e671) {
phi_5664_ = _e722;
phi_5661_ = 0i;
loop {
let _e726 = phi_5664_;
let _e728 = phi_5661_;
local_42 = _e726;
if (_e728 < 5i) {
let _e733 = (*p_9);
let _e735 = table_2[_e728];
let _e741 = table_2[_e728][2u];
local_41 = min(_e726, (((0.4f * abs(_e596)) + 0.016f) + (length((_e733 - _e735.xy)) * _e741)));
continue;
} else {
break;
}
continuing {
let _e795 = local_41;
phi_5664_ = _e795;
phi_5661_ = (_e728 + 1i);
}
}
let _e799 = local_42;
phi_5662_ = _e799;
}
let _e747 = phi_5662_;
return vec2<f32>((_e747 * _e663), _e621);
}
fn agWarp_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_206: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
let _e511 = (*p_10);
param_206 = _e511;
let _e512 = agSway_f((&param_206));
let _e513 = (*p_10);
param_207 = (_e513 * 15f);
let _e515 = agTwo_f((&param_207));
let _e518 = (*p_10);
param_208 = (_e518 * 41f);
let _e520 = agTwo_f((&param_208));
return ((_e512 + (_e515 * 0.024f)) + (_e520 * 0.008f));
}
fn agSlice_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_209: vec2<f32>;
var wall: vec2<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: bool;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: vec2<f32>;
var param_222: bool;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var A: vec2<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var B: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var C: vec2<f32>;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var pc_1: vec4<f32>;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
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
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var cr: vec4<f32>;
var param_292: vec2<f32>;
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var hot: vec3<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: vec2<f32>;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var halo: vec3<f32>;
var param_316: vec3<f32>;
var param_317: vec2<f32>;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var phi_5699_: f32;
var phi_5704_: f32;
var phi_5701_: vec3<f32>;
var phi_5707_: vec3<f32>;
var phi_5705_: f32;
var phi_5740_: vec3<f32>;
var phi_5739_: vec3<f32>;
var phi_5710_: f32;
var phi_5711_: f32;
var phi_1926_: bool;
var phi_5717_: f32;
var phi_5721_: vec3<f32>;
var phi_5724_: vec3<f32>;
var phi_5725_: vec3<f32>;
var phi_5731_: vec3<f32>;
let _e630 = given.uRes[0u];
let _e633 = given.uRes[1u];
let _e634 = (_e630 / _e633);
let _e635 = (_e634 < 1f);
if _e635 {
phi_5699_ = (_e634 * 1.75f);
} else {
phi_5699_ = _e634;
}
let _e638 = phi_5699_;
let _e640 = min(1f, (_e638 * 0.64102566f));
agPx = (1f / (_e633 * _e640));
if _e635 {
let _e644 = (*p_11)[1u];
let _e646 = (*p_11)[0u];
(*p_11) = vec2<f32>(_e644, -(_e646));
}
let _e649 = (*p_11);
(*p_11) = (_e649 / vec2(_e640));
let _e652 = (*p_11);
let _e655 = given.uOwn[6i];
let _e656 = (_e655 > 0f);
if _e656 {
let _e657 = (*p_11);
param_209 = _e657;
let _e658 = agBreak_f((&param_209));
(*p_11) = _e658;
}
let _e659 = (*p_11);
param_210 = _e659;
let _e660 = agWarp_f((&param_210));
param_211 = _e660;
param_212 = true;
let _e661 = agWall_f((&param_211), (&param_212));
wall = _e661;
let _e663 = wall[0u];
let _e665 = wall[1u];
let _e666 = fwidth(_e663);
let _e667 = max(_e666, 0.00001f);
let _e669 = given.uCue;
let _e671 = given.uEnergy;
let _e672 = (0.5f + _e671);
let _e674 = given.uTime;
let _e687 = (vec2<f32>((0.03f + (0.3f * sin((_e674 * 0.021f)))), (0.03f + (0.14f * cos((_e674 * 0.027f))))) + (vec2<f32>(-0.9f, 0.4f) * (_e669 * (1f - _e669))));
let _e688 = (*p_11);
let _e690 = (*p_11);
let _e692 = dot((_e688 - _e687), (_e690 - _e687));
let _e695 = given.uSpace;
let _e699 = exp((-(_e692) / (0.1f + (0.14f * _e695))));
let _e704 = (*p_11);
param_213 = 0.9f;
param_214 = -0.9f;
param_215 = dot(_e704, vec2<f32>(0.8f, -0.6f));
let _e706 = agS_f((&param_213), (&param_214), (&param_215));
let _e710 = (*p_11);
param_216 = (_e710 * 230f);
let _e712 = noise_f((&param_216));
let _e714 = (*p_11);
param_217 = (_e714 * 70f);
let _e716 = noise_f((&param_217));
let _e719 = ((vec3<f32>(1.75f, 1.6f, 1.38f) * ((0.36f + (0.5f * exp((_e692 * -1.1f)))) + (0.22f * _e706))) * (0.965f + ((0.07f * _e712) * _e716)));
phi_5704_ = _e667;
if _e656 {
let _e720 = agPx;
phi_5704_ = min(_e667, (_e720 * 4f));
}
let _e724 = phi_5704_;
let _e727 = given.uOwn[4i];
let _e728 = (_e727 > 0f);
phi_5701_ = _e719;
if _e728 {
phi_5701_ = mix(_e719, (vec3<f32>(0.03f, 0.028f, 0.03f) * (0.5f + exp((_e692 * -2f)))), vec3(_e727));
}
let _e736 = phi_5701_;
phi_5707_ = _e736;
if (_e727 < 0f) {
let _e740 = given.uKind[0i];
let _e746 = (*p_11)[0u];
let _e749 = (*p_11)[1u];
let _e751 = (*p_11)[1u];
let _e753 = (*p_11);
param_218 = (_e753 * 3f);
let _e755 = noise_f((&param_218));
param_219 = vec2<f32>(((_e746 * 4f) + _e749), ((_e751 * 90f) + (4f * _e755)));
let _e759 = noise_f((&param_219));
phi_5707_ = mix(_e736, (((((_e740 * _e740) * 1.1f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * _e736) * (0.65f + (0.5f * _e759))), vec3(-(_e727)));
}
let _e767 = phi_5707_;
phi_5739_ = _e767;
if (_e663 < _e724) {
let _e769 = (_e652 * vec2<f32>(1.16f, 1.75f));
if (dot(_e769, _e769) < 1f) {
param_220 = (_e652 + vec2<f32>(-0.075f, 0.075f));
let _e773 = agSway_f((&param_220));
param_221 = _e773;
param_222 = false;
let _e774 = agWall_f((&param_221), (&param_222));
phi_5705_ = _e774.x;
} else {
phi_5705_ = -1f;
}
let _e777 = phi_5705_;
param_223 = 0.015f;
param_224 = 0.1f;
param_225 = _e777;
let _e778 = agS_f((&param_223), (&param_224), (&param_225));
param_226 = -0.06f;
param_227 = 0.08f;
param_228 = _e777;
let _e781 = agS_f((&param_226), (&param_227), (&param_228));
let _e786 = min(_e663, 0f);
let _e791 = ((_e767 * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.36f, 0.26f, 0.21f), vec3<f32>(1.5f, 0.72f, 0.24f), vec3(_e778)), vec3((_e781 * 0.8f)))) * (1f - (0.5f * exp((_e786 * 100f)))));
phi_5740_ = _e791;
if _e728 {
let _e794 = given.uLevel;
phi_5740_ = (_e791 + ((((vec3<f32>(0.5f, 0.2f, 0.06f) * _e727) * (0.3f + (0.5f * _e794))) * exp((_e786 * 16.666668f))) * 0.5f));
}
let _e804 = phi_5740_;
if (_e663 < -(_e724)) {
return _e804;
}
phi_5739_ = _e804;
}
let _e808 = phi_5739_;
let _e809 = (_e663 * 2.7777777f);
let _e812 = given.uOwn[3i];
let _e813 = (_e812 < 0f);
phi_5710_ = _e809;
if _e813 {
let _e815 = (*p_11)[1u];
let _e818 = (*p_11);
param_229 = (_e818 * vec2<f32>(1.6f, 4f));
let _e820 = noise_f((&param_229));
phi_5710_ = mix(_e809, ((0.46f + (_e815 * 1.2f)) + (0.1f * _e820)), -(_e812));
}
let _e826 = phi_5710_;
let _e827 = (_e655 < 0f);
phi_5711_ = _e826;
if _e827 {
let _e828 = (*p_11);
param_230 = ((_e828 * 2.7f) + vec2<f32>(9f, 9f));
let _e831 = noise_f((&param_230));
let _e834 = (*p_11);
param_231 = ((_e834 * 6.5f) + vec2<f32>(3f, 3f));
let _e837 = noise_f((&param_231));
phi_5711_ = (_e826 - (_e655 * ((0.42f * (_e831 - 0.5f)) + (0.16f * (_e837 - 0.5f)))));
}
let _e844 = phi_5711_;
let _e845 = (*p_11);
param_232 = ((_e845 * 3.1f) + vec2<f32>(4f, 4f));
let _e848 = noise_f((&param_232));
let _e849 = (*p_11);
param_233 = ((_e849 * 8f) + vec2<f32>(17f, 17f));
let _e852 = noise_f((&param_233));
let _e863 = given.uLow;
let _e872 = given.uOwn[7i];
let _e878 = given.uOwn[0i];
let _e882 = exp2((_e878 * select(2.2f, 1.1f, (_e878 > 0f))));
phi_1926_ = _e813;
if !(_e813) {
phi_1926_ = _e827;
}
let _e885 = phi_1926_;
phi_5717_ = (_e724 * 2.7777777f);
if _e885 {
let _e886 = fwidth(_e844);
phi_5717_ = clamp(_e886, (_e724 * 0.8333333f), 0.1f);
}
let _e890 = phi_5717_;
let _e891 = (_e890 * _e882);
let _e892 = (((((_e844 + (0.012f * sin(((_e844 * 41f) + 1f)))) + (0.0035f * sin((_e844 * 97f)))) + ((_e863 * 0.006f) * sin((_e844 * 24f)))) + ((_e674 * 0.008f) * _e872)) * _e882);
param_234 = (_e892 * 15f);
param_235 = (_e891 * 15f);
param_236 = 2f;
let _e895 = agLay_f((&param_234), (&param_235), (&param_236));
A = _e895;
param_237 = (_e892 * 44f);
param_238 = (_e891 * 44f);
param_239 = 20f;
let _e898 = agLay_f((&param_237), (&param_238), (&param_239));
B = _e898;
param_240 = (_e892 * 120f);
param_241 = (_e891 * 120f);
param_242 = 61f;
let _e901 = agLay_f((&param_240), (&param_241), (&param_242));
C = _e901;
param_243 = 0.3f;
param_244 = 0.6f;
let _e903 = A[0u];
param_245 = _e903;
let _e904 = agS_f((&param_243), (&param_244), (&param_245));
param_246 = 0.15f;
param_247 = 0.45f;
param_248 = _e848;
let _e905 = agS_f((&param_246), (&param_247), (&param_248));
let _e906 = (_e904 * _e905);
let _e907 = A[0u];
let _e912 = B[0u];
let _e915 = ((_e844 + (0.1f * (_e907 - 0.5f))) + (0.06f * (_e912 - 0.5f)));
param_249 = _e915;
let _e916 = agThrough_f((&param_249));
let _e919 = given.uOwn[5i];
let _e920 = (_e919 > 0f);
phi_5721_ = _e916;
if _e920 {
param_250 = clamp(((_e915 * 4.6f) - 0.5f), 0f, 3f);
let _e924 = kindColour_f((&param_250));
phi_5721_ = mix(_e916, (((_e924 * _e924) * 1.25f) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3(_e919));
}
let _e931 = phi_5721_;
let _e932 = B[0u];
let _e937 = C[0u];
let _e943 = given.uTone;
let _e949 = (*p_11);
param_251 = ((_e949 * 9f) + vec2<f32>(3f, 3f));
let _e952 = noise_f((&param_251));
let _e954 = (*p_11);
param_252 = ((_e954 * 23f) + vec2<f32>(3f, 3f));
let _e957 = noise_f((&param_252));
param_253 = vec2<f32>((_e665 * 170f), (_e844 * 12f));
let _e963 = noise_f((&param_253));
let _e972 = (pow(max((((_e931 * (0.4f + (0.85f * _e932))) * mix(1f, (0.35f + (1.2f * _e937)), ((0.35f + (0.65f * _e906)) * (0.3f + (0.7f * _e943))))) * ((0.72f + (0.56f * ((0.6f * _e952) + (0.4f * _e957)))) * (0.88f + (0.24f * _e963)))), vec3<f32>(0f, 0f, 0f)), vec3<f32>(1.45f, 1.45f, 1.45f)) * 1.15f);
let _e973 = (_e844 * 1.15f);
let _e976 = (*p_11)[1u];
param_254 = vec2<f32>(clamp(_e973, 0f, 1f), (0.5f - (_e976 * 1.15f)));
let _e980 = piece_f((&param_254));
pc_1 = _e980;
let _e983 = pc_1[3u];
let _e986 = (_e980.xyz / vec3(max(_e983, 0.05f)));
let _e988 = given.uLoop;
let _e989 = (_e973 - _e988);
param_255 = 0f;
param_256 = 0.06f;
param_257 = _e988;
let _e994 = agS_f((&param_255), (&param_256), (&param_257));
param_258 = 1f;
param_259 = 0.94f;
param_260 = _e988;
let _e996 = agS_f((&param_258), (&param_259), (&param_260));
let _e1000 = given.uHits;
let _e1003 = ((_e844 - 0.72f) + (0.72f * (1f - _e1000)));
param_261 = (_e844 * 1.2f);
let _e1010 = band_f((&param_261));
let _e1012 = pc_1[3u];
let _e1019 = (_e672 * ((((0.55f * _e1010) + (0.4f * _e1012)) + (2.2f * ((exp(((_e989 * -28.571428f) * (_e989 * 28.571428f))) * _e994) * _e996))) + (2.2f * (exp(((_e1003 * -20f) * (_e1003 * 20f))) * _e1000))));
let _e1021 = given.uLevel;
let _e1036 = pc_1[3u];
let _e1040 = mix(vec3<f32>(1f, 1f, 1f), (((_e986 * _e986) * 1.9f) + (_e986 * 0.2f)), vec3((clamp(_e1036, 0f, 1f) * 0.75f)));
let _e1042 = given.uDrone;
let _e1045 = given.uKind[0i];
param_262 = 0.3f;
param_263 = 0.14f;
param_264 = _e844;
let _e1048 = agS_f((&param_262), (&param_263), (&param_264));
let _e1051 = given.uPad;
let _e1054 = given.uKind[1i];
param_265 = 0.2f;
param_266 = 0.3f;
param_267 = _e844;
let _e1057 = agS_f((&param_265), (&param_266), (&param_267));
param_268 = 0.54f;
param_269 = 0.44f;
param_270 = _e844;
let _e1059 = agS_f((&param_268), (&param_269), (&param_270));
let _e1063 = given.uTexture;
let _e1066 = given.uKind[2i];
param_271 = 0.48f;
param_272 = 0.6f;
param_273 = _e844;
let _e1069 = agS_f((&param_271), (&param_272), (&param_273));
let _e1076 = B[0u];
let _e1078 = C[0u];
let _e1084 = (((_e972 * (((vec3<f32>(1.6f, 1.36f, 1.1f) * ((0.75f + (0.2f * _e1021)) + (0.35f * _e669))) * (0.36f + (1.5f * _e699))) * (1f + _e1019))) * _e1040) + ((((((((((_e1045 * _e1042) * _e1045) * _e1048) + ((((_e1054 * _e1051) * _e1054) * _e1057) * _e1059)) + (((_e1066 * _e1063) * _e1066) * _e1069)) * 0.4f) * _e672) * _e1076) * (0.5f + (1.2f * _e1078))) * (0.4f + _e699)));
let _e1090 = ((_e1084 * (vec3<f32>(1f, 1f, 1f) + (_e1084 * 0.1f))) / (vec3<f32>(1f, 1f, 1f) + (_e1084 * 0.22f)));
phi_5724_ = _e1090;
if (_e919 < 0f) {
let _e1094 = (*p_11);
param_274 = 0.9f;
param_275 = -0.9f;
param_276 = dot(_e1094, vec2<f32>(0.8f, -0.6f));
let _e1096 = agS_f((&param_274), (&param_275), (&param_276));
phi_5724_ = mix(_e1090, (((((pow(_e972, vec3<f32>(0.75f, 0.75f, 0.75f)) * _e1040) * (0.55f + (0.35f * _e1096))) * (1f + (0.6f * _e1019))) * (0.8f + (0.5f * _e1021))) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(-(_e919)));
}
let _e1111 = phi_5724_;
let _e1113 = A[1u];
let _e1115 = B[1u];
param_277 = 0.35f;
param_278 = 0.7f;
param_279 = _e852;
let _e1117 = agS_f((&param_277), (&param_278), (&param_279));
let _e1121 = C[1u];
param_280 = 0.07f;
param_281 = 0.13f;
param_282 = _e844;
let _e1126 = agS_f((&param_280), (&param_281), (&param_282));
let _e1128 = (_e844 * 9f);
param_283 = vec2<f32>((_e665 * 14f), _e1128);
let _e1130 = noise_f((&param_283));
let _e1141 = pc_1[3u];
let _e1152 = given.uOwn[2i];
param_284 = _e1152;
let _e1153 = agUp_f((&param_284));
param_285 = -(_e1152);
let _e1157 = agUp_f((&param_285));
let _e1159 = ((_e809 + (0.52f * _e1153)) - (0.8f * _e1157));
let _e1160 = (*p_11);
param_286 = (_e1160 * 60f);
let _e1162 = noise_f((&param_286));
param_287 = 0.055f;
param_288 = 0.02f;
param_289 = (_e809 + (0.03f * (_e1162 - 0.5f)));
let _e1166 = agS_f((&param_287), (&param_288), (&param_289));
let _e1167 = (*p_11);
param_290 = (_e1167 * 130f);
let _e1169 = noise_f((&param_290));
let _e1171 = (*p_11);
param_291 = (_e1171 * 50f);
let _e1173 = noise_f((&param_291));
let _e1178 = mix(mix(_e1111, (((vec3<f32>(1.4f, 1.26f, 1.06f) * (0.5f + (0.8f * _e699))) * (1f + (0.3f * _e1019))) * mix(vec3<f32>(1f, 1f, 1f), _e986, vec3((0.3f * clamp(_e1141, 0f, 1f))))), vec3(((clamp(((_e1113 + ((_e1115 * 0.8f) * _e1117)) + ((_e1121 * 0.5f) * _e906)), 0f, 1f) * (_e1126 * (0.6f + (0.4f * _e1130)))) * 0.85f))), (vec3<f32>(0.1f, 0.06f, 0.036f) * (0.25f + ((1.5f * _e1169) * _e1173))), vec3(_e1166));
let _e1183 = max(cos((vec3((_e674 * 0.11f)) + vec3<f32>(0f, 2.094f, 4.189f))), vec3<f32>(0f, 0f, 0f));
phi_5731_ = _e1178;
if (_e1159 > 0.6f) {
let _e1185 = (*p_11);
param_292 = _e1185;
param_293 = _e687;
let _e1186 = agCrystals_f((&param_292), (&param_293), (&param_294));
let _e1187 = param_294;
cr = _e1186;
let _e1188 = (*p_11);
let _e1189 = (_e1187 + _e1188);
let _e1190 = (_e1189 - vec2<f32>(0.139f, -0.014f));
let _e1192 = (_e1189 - vec2<f32>(0.305f, 0.153f));
let _e1194 = (_e1189 - vec2<f32>(-0.11f, 0.042f));
let _e1196 = vec3<f32>(dot(_e1190, _e1190), dot(_e1192, _e1192), dot(_e1194, _e1194));
hot = (_e1183 * exp((_e1196 * vec3<f32>(-3333.3333f, -3333.3333f, -3333.3333f))));
let _e1202 = cr[2u];
let _e1207 = cr[3u];
let _e1210 = ((_e1159 + (0.075f * min(_e1202, 0.35f))) + (0.04f * (_e1207 - 0.5f)));
param_295 = _e1152;
let _e1211 = agUp_f((&param_295));
param_296 = 0.78f;
param_297 = mix(0.96f, 1.4f, _e1211);
param_298 = _e1159;
let _e1213 = agS_f((&param_296), (&param_297), (&param_298));
let _e1215 = mix(vec3<f32>(0.62f, 0.57f, 0.7f), vec3<f32>(0.15f, 0.055f, 0.23f), vec3(_e1213));
phi_5725_ = _e1215;
if _e920 {
let _e1218 = given.uKind[3i];
phi_5725_ = mix(_e1215, (((_e1218 * _e1218) * mix(0.9f, 0.3f, _e1213)) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e919));
}
let _e1226 = phi_5725_;
let _e1229 = cr[0u];
let _e1240 = cr[1u];
let _e1242 = cr[0u];
param_299 = 0f;
param_300 = 0.1f;
let _e1250 = cr[2u];
param_301 = _e1250;
let _e1251 = agS_f((&param_299), (&param_300), (&param_301));
param_302 = 0.1f;
param_303 = 0.5f;
let _e1258 = cr[2u];
param_304 = _e1258;
let _e1259 = agS_f((&param_302), (&param_303), (&param_304));
let _e1266 = given.uKind[3i];
let _e1270 = given.uPhrase;
let _e1279 = cr[0u];
let _e1281 = cr[0u];
let _e1285 = given.uMic;
let _e1288 = cr[0u];
let _e1294 = given.uKind[4i];
let _e1299 = hot[0u];
let _e1301 = hot[1u];
let _e1304 = hot[2u];
let _e1307 = cr[0u];
param_305 = vec2<f32>((_e665 * 90f), (_e844 * 5f));
let _e1315 = noise_f((&param_305));
param_306 = vec2<f32>((_e665 * 260f), _e1128);
let _e1319 = noise_f((&param_306));
let _e1329 = given.uKeys;
param_307 = 0.69f;
param_308 = 0.71f;
param_309 = _e1159;
let _e1333 = agS_f((&param_307), (&param_308), (&param_309));
param_310 = 0.75f;
param_311 = 0.785f;
param_312 = _e1210;
let _e1337 = agS_f((&param_310), (&param_311), (&param_312));
param_313 = (0.785f - _e890);
param_314 = (0.785f + _e890);
param_315 = _e1210;
let _e1343 = agS_f((&param_313), (&param_314), (&param_315));
phi_5731_ = mix((mix(_e1178, (((vec3<f32>(0.9f, 0.93f, 1f) * (0.3f + (0.75f * _e699))) * (0.45f + (0.9f * ((_e1315 * 0.6f) + (_e1319 * 0.4f))))) * (1f + (0.8f * _e1329))), vec3((_e1333 * 0.8f))) * (1f - (0.45f * _e1337))), ((((((((((_e1226 * (mix(0.3f, 0.1f, _e1213) + (1.5f * _e1229))) * (0.3f + (1.2f * _e699))) * (0.8f + (0.3f * _e1021))) + (((vec3<f32>(1f, 0.95f, 0.9f) * _e1240) * (0.06f + (0.5f * _e1242))) * (1f - (0.5f * _e1213)))) * (0.3f + (0.7f * _e1251))) + (((((_e1226 * vec3<f32>(1f, 0.6f, 0.3f)) * 0.35f) * _e699) * _e1259) * (1f - _e1213))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1266 * 1.4f)), vec3((0.45f * _e1270)))) + ((((((_e1266 * _e1266) * _e1270) * _e672) * 0.5f) * _e1279) * _e1281)) + (((vec3<f32>(0.5f, 0.26f, 0.1f) * _e1285) * _e1213) * (0.3f + _e1288))) + (((((_e1294 * _e1294) + vec3<f32>(0.7f, 0.7f, 0.7f)) * _e1000) * ((_e1299 + _e1301) + _e1304)) * (3f + (3f * _e1307)))), vec3(_e1343));
}
let _e1347 = phi_5731_;
let _e1348 = (*p_11);
let _e1351 = (*p_11);
let _e1354 = (*p_11);
let _e1357 = vec3<f32>(length((_e1348 - vec2<f32>(0.139f, -0.014f))), length((_e1351 - vec2<f32>(0.305f, 0.153f))), length((_e1354 - vec2<f32>(-0.11f, 0.042f))));
halo = (_e1183 * exp((_e1357 * vec3<f32>(-28.571428f, -28.571428f, -28.571428f))));
let _e1364 = given.uKind[4i];
let _e1371 = halo[0u];
let _e1373 = halo[1u];
let _e1376 = halo[2u];
param_316 = (_e1347 + ((((((_e1364 * _e1364) * 0.8f) + vec3<f32>(0.4f, 0.36f, 0.3f)) * _e1000) * _e672) * ((_e1371 + _e1373) + _e1376)));
let _e1380 = (*p_11);
param_317 = _e1380;
let _e1381 = agMend_f((&param_316), (&param_317));
param_318 = -(_e724);
param_319 = _e724;
param_320 = _e663;
let _e1383 = agS_f((&param_318), (&param_319), (&param_320));
return mix(_e808, _e1381, vec3(_e1383));
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_321: vec2<f32>;
var param_322: vec2<f32>;
var param_323: vec3<f32>;
var phi_5945_: vec3<f32>;
let _e512 = given.uVar;
if (_e512 < 0.5f) {
let _e514 = (*p_12);
param_321 = _e514;
let _e515 = agSlice_f((&param_321));
phi_5945_ = _e515;
} else {
let _e516 = (*p_12);
param_322 = _e516;
let _e517 = agCountry_f((&param_322));
phi_5945_ = _e517;
}
let _e519 = phi_5945_;
param_323 = _e519;
let _e520 = screenOf_f((&param_323));
return _e520;
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_324: f32;
var phi_5946_: f32;
let _e511 = given.uStand[0u];
param_324 = _e511;
let _e512 = rot_f((&param_324));
let _e513 = (*p_13);
(*p_13) = (_e512 * _e513);
let _e517 = given.uBend[0u];
if (_e517 > 1.5f) {
let _e519 = (6.2831855f / _e517);
let _e520 = (*p_13);
let _e521 = length(_e520);
if (_e521 > 0.00001f) {
let _e524 = (*p_13)[1u];
let _e526 = (*p_13)[0u];
phi_5946_ = atan2(_e524, _e526);
} else {
phi_5946_ = 0f;
}
let _e529 = phi_5946_;
let _e536 = abs(((_e529 - (floor((_e529 / _e519)) * _e519)) - (3.1415927f / _e517)));
(*p_13) = (vec2<f32>(cos(_e536), sin(_e536)) * _e521);
}
let _e543 = given.uBend[1u];
let _e545 = (*p_13);
let _e546 = (*p_13);
let _e551 = (*p_13);
(*p_13) = (_e551 * max(0.2f, (1f + ((0.55f * _e543) * dot(_e545, _e546)))));
let _e555 = given.uBend[2u];
let _e558 = (*p_13)[1u];
let _e561 = given.uTime;
let _e565 = (*p_13)[1u];
let _e573 = (*p_13)[0u];
let _e578 = (*p_13)[0u];
let _e587 = (*p_13);
(*p_13) = (_e587 + (vec2<f32>((sin(((_e558 * 9f) + (_e561 * 0.53f))) + (0.6f * sin(((_e565 * 21f) - (_e561 * 0.71f))))), (sin(((_e573 * 8f) - (_e561 * 0.47f))) + (0.6f * sin(((_e578 * 19f) + (_e561 * 0.67f)))))) * (0.02f * _e555)));
let _e589 = (*p_13);
let _e592 = given.uStand[3u];
let _e596 = given.uStand;
return ((_e589 / vec2(_e592)) + _e596.yz);
}
fn main_1() {
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: vec3<f32>;
var param_328: vec2<f32>;
var param_329: vec3<f32>;
var param_330: f32;
var param_331: vec3<f32>;
var param_332: vec2<f32>;
var phi_5632_: vec2<f32>;
var phi_5633_: vec3<f32>;
let _e516 = gl_FragCoord_1[0u];
let _e519 = given.uRes[1u];
let _e521 = gl_FragCoord_1[1u];
let _e523 = gl_FragCoord_1;
let _e528 = vec4<f32>(_e516, (_e519 - _e521), _e523.z, _e523.w).xy;
let _e530 = given.uRes;
let _e534 = ((_e528 - (_e530 * 0.5f)) / vec2(_e519));
let _e536 = given.uSize;
let _e539 = (_e534 / vec2((0.5f + _e536)));
let _e541 = given.uWorld;
let _e542 = (_e541 > 0.5f);
phi_5632_ = _e539;
if _e542 {
param_325 = _e539;
let _e543 = worldStand_f((&param_325));
phi_5632_ = _e543;
}
let _e545 = phi_5632_;
param_326 = _e545;
let _e546 = render_f((&param_326));
let _e547 = max(_e546, vec3<f32>(0f, 0f, 0f));
phi_5633_ = _e547;
if _e542 {
param_327 = _e547;
param_328 = _e534;
let _e548 = worldColour_f((&param_327), (&param_328));
phi_5633_ = _e548;
}
let _e550 = phi_5633_;
param_329 = _e550;
let _e552 = given.uHue;
param_330 = _e552;
let _e553 = hueShift_f((&param_329), (&param_330));
param_331 = _e553;
let _e554 = grade_f((&param_331));
let _e556 = given.uTime;
param_332 = (_e528 + vec2((fract(_e556) * 91.7f)));
let _e561 = hash21_f((&param_332));
let _e566 = clamp((_e554 + vec3(((_e561 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e566.x, _e566.y, _e566.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
