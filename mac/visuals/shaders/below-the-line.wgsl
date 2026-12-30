const table_0: array<vec4<f32>, 12> = array<vec4<f32>, 12>(vec4<f32>(0.95f, -0.3f, 0.2f, 0.92f), vec4<f32>(0.45f, -0.42f, 0.8f, 0.8f), vec4<f32>(-0.25f, -0.22f, 0.95f, 0.84f), vec4<f32>(-0.85f, -0.35f, 0.42f, 0.88f), vec4<f32>(-0.8f, -0.5f, -0.4f, 0.9f), vec4<f32>(0.1f, -0.4f, -0.9f, 0.9f), vec4<f32>(0.75f, -0.3f, -0.6f, 0.95f), vec4<f32>(0.55f, 0.75f, 0.35f, 0.62f), vec4<f32>(-0.45f, 0.8f, 0.4f, 0.6f), vec4<f32>(0.05f, 0.8f, -0.6f, 0.7f), vec4<f32>(0.1f, -0.75f, 0.65f, 0.82f), vec4<f32>(-0.55f, 0.2f, 0.82f, 0.9f));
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
var<private> blLean: f32;
var<private> blWide: f32;
var<private> blSide: f32;
var<private> blSea: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> blT: f32;
var<private> blThick: f32;
var<private> blCover: f32;
var<private> blN: vec3<f32>;
var<private> blEnd: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e516 = (*p);
(*p) = fract((_e516 * vec2<f32>(105.354f, 406.228f)));
let _e519 = (*p);
let _e520 = (*p);
let _e523 = (*p);
(*p) = (_e523 + vec2(dot(_e519, (_e520 + vec2<f32>(47.04f, 47.04f)))));
let _e527 = (*p)[0u];
let _e529 = (*p)[1u];
return fract((_e527 * _e529));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e516 = (*c);
let _e524 = (*c)[2u];
let _e528 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e516.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e528)) * _e524);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e518 = (*c_1);
let _e523 = (*c_1);
let _e529 = (*c_1)[2u];
let _e531 = (*c_1)[1u];
let _e534 = mix(vec4<f32>(_e518.z, _e518.y, -1f, 0.6666667f), vec4<f32>(_e523.y, _e523.z, 0f, -0.33333334f), vec4(step(_e529, _e531)));
q = _e534;
let _e537 = (*c_1)[0u];
let _e542 = (*c_1)[0u];
let _e547 = q[0u];
let _e548 = (*c_1)[0u];
r = mix(vec4<f32>(_e534.x, _e534.y, _e534.w, _e537), vec4<f32>(_e542, _e534.y, _e534.z, _e534.x), vec4(step(_e547, _e548)));
let _e553 = r[0u];
let _e555 = r[3u];
let _e557 = r[1u];
let _e559 = (_e553 - min(_e555, _e557));
let _e561 = r[2u];
let _e562 = r[3u];
let _e563 = r[1u];
let _e570 = r[0u];
let _e573 = r[0u];
return vec3<f32>(abs((_e561 + ((_e562 - _e563) / ((6f * _e559) + 0.000001f)))), (_e559 / (_e570 + 0.000001f)), _e573);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5505_: bool;
let _e520 = given.uCalm;
let _e521 = (_e520 <= 0f);
phi_5505_ = _e521;
if _e521 {
let _e523 = given.uPull;
phi_5505_ = (_e523 <= 0f);
}
let _e526 = phi_5505_;
if _e526 {
let _e527 = (*c_2);
return _e527;
}
let _e528 = (*c_2);
param = _e528;
let _e529 = gradeToHsv_f((&param));
h = _e529;
let _e531 = given.uArcMid;
let _e533 = given.uArcWide;
let _e535 = h[0u];
let _e543 = h[1u];
let _e546 = h[2u];
param_1 = vec3<f32>(fract((_e531 + (_e533 * sin((6.2831855f * (_e535 - 0.32f)))))), (_e543 * 0.9f), _e546);
let _e548 = gradeToRgb_f((&param_1));
let _e549 = (*c_2);
let _e551 = given.uPull;
(*c_2) = mix(_e549, _e548, vec3(_e551));
let _e554 = (*c_2);
let _e556 = (*c_2);
(*c_2) = mix(_e556, vec3(dot(_e554, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e520));
let _e560 = min(_e520, 0.5f);
let _e561 = (*c_2);
return ((_e561 * (1f - (0.2f * _e560))) + vec3((0.024f * _e560)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e517 = (*turn);
let _e518 = (_e517 * 6.2831855f);
let _e519 = cos(_e518);
let _e520 = (*c_3);
let _e522 = (*c_3);
let _e527 = (*c_3);
return (((_e520 * _e519) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e522) * sin(_e518))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e527)) * (1f - _e519)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e516 = (*c_4);
return dot(_e516, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5844_: f32;
var phi_5845_: vec3<f32>;
var phi_5846_: f32;
let _e520 = (*c_5);
let _e524 = given.uTouch[0u];
(*c_5) = (min(_e520, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e524)));
let _e528 = (*c_5);
let _e531 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e528, vec3((1f + (select(1.1f, 0.7f, (_e531 < 0f)) * _e531)))), vec3<f32>(0f, 0f, 0f));
let _e539 = (*c_5);
param_2 = _e539;
let _e540 = worldLight_f((&param_2));
let _e543 = given.uTouch[3u];
phi_5844_ = _e540;
if (_e543 > 0f) {
let _e545 = (*c_5);
(*c_5) = max((_e545 + vec3((_e543 * (1f - (2f * min(_e540, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e553 = (*c_5);
param_3 = _e553;
let _e554 = worldLight_f((&param_3));
phi_5844_ = _e554;
}
let _e556 = phi_5844_;
let _e558 = given.uToned;
if (_e558 > 0f) {
let _e560 = clamp(_e556, 0f, 1f);
if (_e560 < 0.5f) {
let _e564 = given.uTones[0i];
let _e567 = given.uTones[1i];
phi_5845_ = mix(_e564, _e567, vec3(smoothstep(0f, 0.5f, _e560)));
} else {
let _e573 = given.uTones[1i];
let _e576 = given.uTones[2i];
phi_5845_ = mix(_e573, _e576, vec3(smoothstep(0.5f, 1f, _e560)));
}
let _e581 = phi_5845_;
let _e582 = (*c_5);
(*c_5) = mix(_e582, _e581, vec3(_e558));
}
let _e585 = (*c_5);
param_4 = _e585;
let _e586 = worldLight_f((&param_4));
let _e588 = (*c_5);
let _e591 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e586), _e588, vec3((1f + (select(1.2f, 1f, (_e591 < 0f)) * _e591)))), vec3<f32>(0f, 0f, 0f));
let _e601 = given.uMist[3u];
if (_e601 > 0f) {
let _e604 = (*p_1)[1u];
let _e606 = clamp((0.5f + _e604), 0f, 1f);
let _e608 = given.uMistFrom;
if (_e608 < 0f) {
phi_5846_ = mix(1f, (1f - _e606), -(_e608));
} else {
phi_5846_ = mix(1f, _e606, _e608);
}
let _e615 = phi_5846_;
let _e616 = (*c_5);
let _e618 = given.uMist;
(*c_5) = mix(_e616, _e618.xyz, vec3(clamp((_e601 * mix(1f, (1.4f * _e615), abs(_e608))), 0f, 1f)));
}
let _e627 = (*c_5);
let _e629 = given.uEdge;
let _e630 = (*p_1);
return (_e627 * (1f - (_e629 * smoothstep(0.3f, 1.05f, length((_e630 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e516 = (*n);
return fract((sin((_e516 * 127.1f)) * 43758.547f));
}
fn blKeyed_f(p_2: ptr<function, vec2<f32>>, foot: ptr<function, vec2<f32>>, head: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> f32 {
var param_5: f32;
var phi_5702_: f32;
var phi_5701_: i32;
var local: f32;
var local_1: f32;
let _e521 = given.uKeys;
if (_e521 < 0.002f) {
return 0f;
}
phi_5702_ = 0f;
phi_5701_ = 0i;
loop {
let _e524 = phi_5702_;
let _e526 = phi_5701_;
local = _e524;
if (_e526 < 6i) {
let _e528 = f32(_e526);
let _e530 = given.uTime;
let _e534 = fract(((_e530 * 0.07f) + (_e528 * 0.27f)));
param_5 = (_e528 + 2.3f);
let _e536 = hash11_f((&param_5));
let _e537 = (*foot);
let _e538 = (_e536 - 0.5f);
let _e542 = (*head);
let _e554 = (mix((_e537 + vec2<f32>((_e538 * 0.7f), 0f)), (_e542 + vec2<f32>((_e538 * 0.3f), 0f)), vec2(_e534)) + vec2<f32>((0.012f * sin(((_e530 * 0.9f) + (_e528 * 2f)))), 0f));
let _e558 = ((0.011f + (0.007f * _e536)) * mix(1.3f, 0.7f, _e534));
let _e559 = (*p_2);
let _e561 = length((_e559 - _e554));
let _e562 = (*px);
let _e564 = (*px);
let _e573 = (*px);
let _e575 = (*p_2);
local_1 = (_e524 + (((((1f - smoothstep((_e558 - _e562), (_e558 + _e564), _e561)) * smoothstep((0.2f * _e558), _e558, _e561)) * 0.7f) + (1f - smoothstep(0f, ((0.4f * _e558) + _e573), length(((_e575 - _e554) - (vec2<f32>(-0.3f, 0.35f) * _e558)))))) * sin((3.1415927f * _e534))));
continue;
} else {
break;
}
continuing {
let _e593 = local_1;
phi_5702_ = _e593;
phi_5701_ = (_e526 + 1i);
}
}
let _e589 = local;
return (_e589 * _e521);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_6: vec2<f32>;
var param_7: vec2<f32>;
let _e518 = (*p_3);
param_6 = _e518;
let _e519 = hash21_f((&param_6));
let _e520 = (*p_3);
param_7 = ((_e520 + vec2(_e519)) + vec2<f32>(17.3f, 17.3f));
let _e524 = hash21_f((&param_7));
return vec2<f32>(_e519, _e524);
}
fn blBubbles_f(q_1: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed: ptr<function, f32>, size: ptr<function, f32>, many: ptr<function, f32>, px_1: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e524 = (*q_1);
let _e525 = (*cell);
let _e527 = (_e524 / vec2(_e525));
let _e528 = floor(_e527);
let _e532 = (_e528 - (floor((_e528 / vec2<f32>(256f, 256f))) * vec2<f32>(256f, 256f)));
let _e533 = (*seed);
param_8 = (_e532 + vec2(_e533));
let _e536 = hash22_f((&param_8));
h_1 = _e536;
let _e537 = (*size);
let _e539 = h_1[1u];
let _e541 = h_1[1u];
let _e544 = (_e537 * (0.3f + ((0.7f * _e539) * _e541)));
let _e550 = (*cell);
let _e551 = (((fract(_e527) - vec2<f32>(0.5f, 0.5f)) - ((_e536 - vec2<f32>(0.5f, 0.5f)) * 0.6f)) * _e550);
let _e552 = length(_e551);
let _e553 = (*px_1);
let _e555 = (*px_1);
let _e563 = (*px_1);
let _e572 = (*many);
let _e573 = (*seed);
param_9 = ((_e532 + vec2(_e573)) + vec2<f32>(3.7f, 3.7f));
let _e577 = hash21_f((&param_9));
return (((((1f - smoothstep((_e544 - _e553), (_e544 + _e555), _e552)) * smoothstep((0.3f * _e544), _e544, _e552)) * 0.6f) + (1f - smoothstep(0f, ((0.4f * _e544) + _e563), length((_e551 - (vec2<f32>(-0.3f, 0.35f) * _e544)))))) * smoothstep(0f, 0.25f, (_e572 - _e577)));
}
fn blThread_f(q_2: ptr<function, vec2<f32>>, px_2: ptr<function, f32>) -> f32 {
var param_10: f32;
var param_11: f32;
var phi_5700_: f32;
var phi_5699_: i32;
var local_2: f32;
var local_3: f32;
let _e520 = (*q_2)[1u];
let _e522 = max(-(_e520), 0f);
phi_5700_ = 0f;
phi_5699_ = 0i;
loop {
let _e524 = phi_5700_;
let _e526 = phi_5699_;
local_2 = _e524;
if (_e526 < 2i) {
let _e529 = select(21f, 34f, (_e526 == 0i));
let _e531 = (*q_2)[0u];
let _e534 = given.uTime;
let _e538 = (*q_2)[0u];
let _e541 = f32(_e526);
let _e547 = ((_e531 + ((_e522 * 0.1f) * sin(((((_e534 * 0.23f) + (_e522 * 5f)) + (_e538 * 3f)) + (_e541 * 2f))))) * _e529);
let _e548 = floor(_e547);
param_10 = (_e548 + (40f * _e541));
let _e551 = hash11_f((&param_10));
let _e555 = (1f - smoothstep(0.25f, 0.5f, abs((_e548 / _e529))));
let _e560 = given.uPhrase;
let _e563 = ((((0.5f + (0.5f * _e551)) * _e555) + (0.1f * _e560)) + 0.02f);
param_11 = (_e548 + 7f);
let _e567 = hash11_f((&param_11));
let _e571 = (abs(((fract(_e547) - 0.2f) - (0.6f * _e567))) / _e529);
let _e572 = (*px_2);
let _e593 = (fract(((((_e522 * 6f) * (0.5f + _e551)) - (_e534 * 0.05f)) + (_e551 * 9f))) - 0.5f);
local_3 = ((_e524 + (((_e555 * (1f - smoothstep(0f, (2f * _e572), _e571))) * (1f - smoothstep((0.4f * _e563), _e563, _e522))) * (0.4f + (0.6f * _e551)))) + (((_e555 * exp(-((((_e571 * _e571) * 90000f) + ((_e593 * _e593) * 60f))))) * (1f - smoothstep((0.6f * _e563), _e563, _e522))) * _e551));
continue;
} else {
break;
}
continuing {
let _e613 = local_3;
phi_5700_ = _e613;
phi_5699_ = (_e526 + 1i);
}
}
let _e610 = local_2;
return _e610;
}
fn blDn_f(x: ptr<function, f32>) -> f32 {
let _e516 = (*x);
return max(-(_e516), 0f);
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e521 = (*p_4);
let _e522 = floor(_e521);
let _e523 = (*p_4);
let _e524 = fract(_e523);
f = ((_e524 * _e524) * (vec2<f32>(3f, 3f) - (_e524 * 2f)));
param_12 = _e522;
let _e529 = hash21_f((&param_12));
param_13 = (_e522 + vec2<f32>(1f, 0f));
let _e531 = hash21_f((&param_13));
let _e533 = f[0u];
param_14 = (_e522 + vec2<f32>(0f, 1f));
let _e536 = hash21_f((&param_14));
param_15 = (_e522 + vec2<f32>(1f, 1f));
let _e538 = hash21_f((&param_15));
let _e539 = f[0u];
let _e542 = f[1u];
return mix(mix(_e529, _e531, _e533), mix(_e536, _e538, _e539), _e542);
}
fn blStuff_f(ice: ptr<function, vec3<f32>>, behind: ptr<function, vec3<f32>>, q_3: ptr<function, vec2<f32>>, n_1: ptr<function, vec3<f32>>, lit: ptr<function, f32>, veil: ptr<function, f32>) -> vec3<f32> {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
let _e527 = given.uOwn[3i];
if (_e527 > 0f) {
let _e530 = (*q_3)[1u];
let _e533 = (*q_3)[0u];
let _e536 = (*veil);
param_16 = vec2<f32>((((_e530 * 26f) + (_e533 * 5f)) + (3f * _e536)), 1.5f);
let _e540 = noise_f((&param_16));
let _e541 = (*q_3);
param_17 = (_e541 * 90f);
let _e543 = noise_f((&param_17));
let _e546 = given.uKind[1i];
let _e550 = given.uKind[2i];
let _e552 = (*ice);
let _e560 = (*lit);
(*ice) = mix(_e552, ((sqrt((mix((_e546 * _e546), (_e550 * _e550), vec3(smoothstep(0.35f, 0.7f, _e540))) * (0.75f + (0.5f * _e543)))) * (0.1f + _e560)) * (0.75f + (0.5f * _e540))), vec3(_e527));
}
if (_e527 < 0f) {
let _e571 = given.uKind[1i];
let _e572 = blThick;
let _e579 = (*n_1)[2u];
let _e582 = (1f - clamp(abs(_e579), 0f, 1f));
let _e583 = (*n_1);
let _e585 = clamp(dot(_e583, vec3<f32>(-0.45f, 0.75f, 0.5f)), 0f, 1f);
let _e586 = (*ice);
let _e587 = (*behind);
let _e591 = given.uPad;
let _e595 = (*veil);
let _e607 = (*lit);
(*ice) = mix(_e586, (((((_e587 * exp(((vec3<f32>(1.12f, 1.12f, 1.12f) - _e571) * (_e572 * -3.2f)))) * 1.1f) + ((_e571 * (0.16f + (0.35f * _e591))) * (0.4f + _e595))) + (((_e571 * 0.3f) * _e582) * _e582)) + (vec3<f32>(1f, 0.98f, 0.94f) * (((((0.5f * _e585) * _e585) * _e585) * _e585) + (0.12f * _e607)))), vec3(-(_e527)));
}
let _e615 = (*ice);
let _e618 = given.uOwn[4i];
param_18 = _e618;
let _e619 = blDn_f((&param_18));
param_19 = _e618;
let _e623 = blDn_f((&param_19));
let _e626 = given.uKind[1i];
let _e629 = given.uPad;
let _e633 = (*veil);
let _e635 = (*veil);
return ((_e615 * (1f - (0.6f * _e619))) + ((((_e626 * _e623) * (0.35f + (0.8f * _e629))) * _e633) * _e635));
}
fn blSheet_f(d: ptr<function, f32>, px_3: ptr<function, f32>) -> f32 {
let _e517 = (*px_3);
let _e519 = (*px_3);
let _e520 = (*d);
let _e522 = (*d);
let _e523 = max(_e522, 0f);
let _e528 = (*d);
let _e529 = max(_e528, 0f);
return (smoothstep((-1.5f * _e517), _e519, _e520) * ((0.45f * exp((_e523 * -34f))) + (0.75f * exp((_e529 * -300f)))));
}
fn blZig_f(x_1: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_20: f32;
var param_21: f32;
let _e519 = (*x_1);
let _e520 = floor(_e519);
let _e521 = (*s);
param_20 = (_e520 + _e521);
let _e523 = hash11_f((&param_20));
let _e525 = (*s);
param_21 = ((_e520 + 1f) + _e525);
let _e527 = hash11_f((&param_21));
let _e528 = (*x_1);
return (mix(_e523, _e527, (_e528 - _e520)) - 0.5f);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_369_: bool;
var phi_376_: bool;
var phi_383_: bool;
let _e517 = (*uv)[0u];
let _e518 = (_e517 < 0f);
phi_369_ = _e518;
if !(_e518) {
let _e520 = (*uv)[0u];
phi_369_ = (_e520 > 1f);
}
let _e523 = phi_369_;
phi_376_ = _e523;
if !(_e523) {
let _e526 = (*uv)[1u];
phi_376_ = (_e526 < 0f);
}
let _e529 = phi_376_;
phi_383_ = _e529;
if !(_e529) {
let _e532 = (*uv)[1u];
phi_383_ = (_e532 > 1f);
}
let _e535 = phi_383_;
if _e535 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e536 = (*uv);
let _e537 = textureSample(uMapT, uMapS, _e536);
return _e537;
}
fn blHollow_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var u: vec2<f32>;
let _e519 = (*q_4);
param_22 = (_e519 * 0.7f);
let _e521 = noise_f((&param_22));
let _e522 = (*q_4);
param_23 = ((_e522 * 0.9f) + vec2<f32>(21f, 21f));
let _e525 = noise_f((&param_23));
let _e526 = (*q_4);
u = ((_e526 * vec2<f32>(1.5f, 1.3f)) + (vec2<f32>(_e521, _e525) * 3.2f));
let _e535 = u[0u];
let _e538 = u[1u];
return (((0.55f * _e521) + (0.5f * _e525)) - ((0.75f * sqrt((0.012f + abs((sin(_e535) * sin(_e538)))))) * _e521));
}
fn blSkin_f(q_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
let _e519 = (*q_5);
param_24 = _e519;
let _e520 = blHollow_f((&param_24));
let _e521 = (*q_5);
param_25 = (_e521 + vec2<f32>(0.12f, 0f));
let _e523 = blHollow_f((&param_25));
let _e525 = (*q_5);
param_26 = (_e525 + vec2<f32>(0f, 0.12f));
let _e527 = blHollow_f((&param_26));
return vec3<f32>((_e523 - _e520), (_e527 - _e520), _e520);
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e516 = (*x_2);
let _e518 = (clamp(_e516, 0f, 1f) * 15f);
let _e520 = i32(floor(_e518));
let _e523 = given.uBands[_e520];
let _e528 = given.uBands[min((_e520 + 1i), 15i)];
return mix(_e523, _e528, fract(_e518));
}
fn blFlute_f(x_3: ptr<function, f32>) -> f32 {
var param_27: f32;
let _e517 = (*x_3);
let _e521 = (*x_3);
param_27 = clamp((_e521 * 0.0625f), 0f, 1f);
let _e524 = band_f((&param_27));
return (abs(sin((3.1415927f * _e517))) * (0.3f + _e524));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e516 = (*a);
let _e517 = cos(_e516);
let _e518 = (*a);
let _e519 = sin(_e518);
return mat2x2<f32>(vec2<f32>(_e517, -(_e519)), vec2<f32>(_e519, _e517));
}
fn blHue_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5697_: vec3<f32>;
let _e518 = given.uOwn[4i];
if (_e518 == 0f) {
let _e520 = (*c_6);
return _e520;
}
let _e521 = (*c_6);
let _e522 = dot(_e521, vec3<f32>(0.3f, 0.6f, 0.1f));
let _e525 = given.uKind[0i];
let _e526 = (*c_6);
if (_e518 > 0f) {
phi_5697_ = mix(_e525, mix(_e525, vec3<f32>(1f, 0.985f, 0.95f), vec3<f32>(0.85f, 0.85f, 0.85f)), vec3(smoothstep(0.12f, 0.85f, _e522)));
} else {
phi_5697_ = (((_e525 * mix(_e525, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f))) * (0.05f + ((0.5f * _e522) * _e522))) + (vec3<f32>(0.5f, 0.53f, 0.5f) * smoothstep(0.78f, 1.15f, _e522)));
}
let _e542 = phi_5697_;
return mix(_e526, _e542, vec3(abs(_e518)));
}
fn blCeil_f(c_7: ptr<function, vec2<f32>>, sun: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> vec3<f32> {
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var q_6: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: vec3<f32>;
var phi_5803_: vec2<f32>;
var phi_5806_: f32;
var phi_5804_: f32;
var local_4: f32;
var local_5: f32;
var phi_5807_: vec3<f32>;
var local_6: f32;
let _e533 = (*c_7)[1u];
let _e536 = given.uCue;
let _e541 = (*c_7)[0u];
let _e545 = (((_e533 - 2.6f) + (3f * (1f - _e536))) + (0.25f * sin((_e541 * 1.3f))));
let _e547 = (*c_7);
let _e549 = (*c_7);
let _e551 = (*t);
param_28 = ((_e549 * 1.9f) + vec2((0.03f * _e551)));
let _e555 = noise_f((&param_28));
let _e556 = (*c_7);
let _e559 = (*t);
param_29 = (((_e556 * 1.9f) + vec2<f32>(9f, 9f)) - vec2((0.03f * _e559)));
let _e563 = noise_f((&param_29));
let _e568 = (*c_7);
let _e570 = (*t);
param_30 = ((_e568 * 7f) + vec2((40f * sin((0.0025f * _e570)))));
let _e576 = noise_f((&param_30));
let _e577 = (*c_7);
param_31 = ((_e577 * 7f) + vec2<f32>(5f, 5f));
let _e580 = noise_f((&param_31));
let _e584 = (((_e547 * 1.7f) + ((vec2<f32>(_e555, _e563) - vec2<f32>(0.5f, 0.5f)) * 0.5f)) + ((vec2<f32>(_e576, _e580) - vec2<f32>(0.5f, 0.5f)) * 0.06f));
let _e587 = given.uOwn[5i];
phi_5803_ = _e584;
if (_e587 > 0f) {
phi_5803_ = (_e584 * (1f - (0.7f * _e587)));
}
let _e593 = phi_5803_;
let _e595 = (*t);
let _e602 = (*t);
let _e609 = (*t);
let _e616 = (*t);
let _e623 = (*t);
let _e630 = (*t);
let _e636 = (*c_7)[1u];
let _e641 = (*c_7);
let _e643 = (*t);
param_32 = ((_e641 * 1.4f) + vec2<f32>((0.05f * _e643), 4f));
let _e647 = noise_f((&param_32));
let _e650 = (((((0.34f * sin((dot(_e593, vec2<f32>(1.3f, 8f)) + (0.42f * _e595)))) + (0.3f * sin(((dot(_e593, vec2<f32>(-4.6f, 10.5f)) + 1f) + (0.5f * _e602))))) + (0.24f * sin((dot(_e593, vec2<f32>(5.2f, 15f)) + (0.63f * _e609))))) + ((((0.2f * sin((dot(_e593, vec2<f32>(-9f, 23f)) + (0.8f * _e616)))) + (0.16f * sin(((dot(_e593, vec2<f32>(14f, 31f)) + 2f) - (0.95f * _e623))))) + (0.12f * sin((dot(_e593, vec2<f32>(-23f, 47f)) + (1.2f * _e630))))) * (1f - smoothstep(0.5f, 2.6f, _e636)))) * (0.55f + (0.9f * _e647)));
let _e651 = (*c_7);
let _e652 = (*sun);
let _e654 = (*c_7);
let _e655 = (*sun);
let _e657 = dot((_e651 - _e652), (_e654 - _e655));
let _e660 = exp((_e657 * -0.9f));
let _e661 = (*c_7)[1u];
let _e673 = smoothstep(-0.55f, 0.65f, (((_e650 - (0.6f * (_e661 - 0.85f))) + (0.35f * _e660)) + ((0.75f * _e536) * exp(((_e545 * -2.2f) * (_e545 * 2.2f))))));
let _e679 = mix(mix(vec3<f32>(0.2f, 0.335f, 0.33f), vec3<f32>(0.47f, 0.62f, 0.58f), vec3(smoothstep(0f, 0.55f, _e673))), vec3<f32>(0.8f, 0.875f, 0.82f), vec3(smoothstep(0.45f, 1f, _e673)));
phi_5807_ = _e679;
if (_e587 < 0f) {
let _e681 = (*c_7);
param_33 = (_e681 * 3f);
let _e683 = noise_f((&param_33));
let _e685 = (*c_7);
param_34 = (_e685 * 11f);
let _e687 = noise_f((&param_34));
phi_5806_ = 1f;
phi_5804_ = 0f;
loop {
let _e691 = phi_5806_;
let _e693 = phi_5804_;
local_4 = _e691;
local_5 = _e691;
if (_e693 < 3f) {
param_35 = ((1.1f * _e693) + 0.4f);
let _e697 = rot_f((&param_35));
let _e698 = (*c_7);
q_6 = (_e697 * _e698);
let _e701 = q_6[0u];
let _e702 = (_e701 + _e693);
let _e709 = q_6[1u];
param_36 = (_e709 * 1.7f);
param_37 = _e693;
let _e711 = blZig_f((&param_36), (&param_37));
let _e714 = q_6[1u];
param_38 = (_e714 * 9f);
param_39 = (_e693 + 5f);
let _e717 = blZig_f((&param_38), (&param_39));
local_6 = min(_e691, (abs(((((_e702 - (floor((_e702 / 1.5f)) * 1.5f)) - 0.75f) + (0.5f * _e711)) + (0.07f * _e717))) * (1f + _e693)));
continue;
} else {
break;
}
continuing {
let _e769 = local_6;
phi_5806_ = _e769;
phi_5804_ = (_e693 + 1f);
}
}
let _e731 = local_4;
let _e738 = local_5;
phi_5807_ = mix(_e679, ((mix(vec3<f32>(0.5f, 0.66f, 0.68f), vec3<f32>(0.93f, 0.95f, 0.93f), vec3((((_e683 * 0.6f) + (_e687 * 0.4f)) * (0.6f + (0.6f * _e660))))) - vec3((0.5f * (1f - smoothstep(0f, 0.02f, _e731))))) - vec3((0.14f * (1f - smoothstep(0f, 0.16f, _e738))))), vec3(-(_e587)));
}
let _e748 = phi_5807_;
param_40 = _e748;
let _e749 = blHue_f((&param_40));
let _e752 = given.uOwn[4i];
let _e758 = given.uHigh;
return (_e749 + (((vec3<f32>(0.2f, 0.19f, 0.14f) * (1f - (0.6f * _e752))) * _e660) * (0.35f + ((0.85f + (0.5f * _e758)) * smoothstep(0.1f, 0.8f, _e650)))));
}
fn blLump_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, c_8: ptr<function, vec3<f32>>, r_1: ptr<function, vec3<f32>>, yaw: ptr<function, f32>, px_4: ptr<function, f32>) {
var param_41: f32;
var o: vec3<f32>;
var d_1: vec3<f32>;
var n_2: vec3<f32>;
var f_1: vec4<f32>;
var phi_5679_: f32;
var phi_5678_: f32;
var phi_5677_: i32;
var phi_5687_: f32;
var phi_5691_: f32;
var phi_5690_: f32;
var phi_605_: bool;
var local_7: f32;
var local_8: f32;
var phi_5680_: f32;
var local_9: f32;
var phi_5683_: f32;
var phi_5682_: f32;
var phi_5684_: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
let _e527 = (*yaw);
param_41 = _e527;
let _e528 = rot_f((&param_41));
let _e529 = blWide;
let _e530 = blWide;
let _e532 = (*r_1);
(*r_1) = (_e532 * vec3<f32>(_e529, 1f, _e530));
let _e534 = (*ro);
let _e535 = (*c_8);
let _e536 = (_e534 - _e535);
o = _e536;
let _e537 = (*rd);
d_1 = _e537;
let _e539 = (_e528 * _e536.xz);
o[0u] = _e539.x;
o[2u] = _e539.y;
let _e545 = (_e528 * _e537.xz);
d_1[0u] = _e545.x;
d_1[2u] = _e545.y;
let _e550 = (*r_1);
let _e551 = o;
o = (_e551 / _e550);
let _e553 = (*r_1);
let _e554 = d_1;
d_1 = (_e554 / _e553);
let _e556 = blEnd;
n_2 = vec3<f32>(0f, 0f, 1f);
phi_5679_ = -9f;
phi_5678_ = _e556;
phi_5677_ = 0i;
loop {
let _e558 = phi_5679_;
let _e560 = phi_5678_;
let _e562 = phi_5677_;
local_7 = _e560;
local_8 = _e558;
local_9 = _e558;
local_12 = _e558;
if (_e562 < 12i) {
let _e565 = table_0[_e562];
f_1 = _e565;
let _e566 = blLean;
let _e568 = f_1[1u];
f_1[1u] = (_e568 * _e566);
let _e570 = f_1;
let _e571 = _e570.xyz;
let _e572 = d_1;
let _e573 = dot(_e571, _e572);
let _e575 = f_1[3u];
let _e576 = o;
phi_5687_ = _e573;
if (abs(_e573) < 0.0001f) {
phi_5687_ = 0.0001f;
}
let _e582 = phi_5687_;
let _e583 = ((_e575 - dot(_e571, _e576)) / _e582);
if (_e582 < 0f) {
let _e585 = (_e583 - _e558);
let _e589 = clamp((0.5f + (_e585 * 35.714283f)), 0f, 1f);
let _e590 = n_2;
let _e591 = f_1;
let _e593 = (*r_1);
n_2 = mix(_e590, (_e591.xyz / _e593), vec3(_e589));
phi_5691_ = _e560;
phi_5690_ = (mix(_e558, _e583, _e589) + ((0.008f * _e589) * (1f - _e589)));
} else {
phi_5691_ = min(_e560, _e583);
phi_5690_ = _e558;
}
let _e604 = phi_5691_;
let _e606 = phi_5690_;
let _e607 = (_e606 > _e604);
local_10 = _e606;
local_11 = _e604;
phi_605_ = _e607;
if _e607 {
let _e610 = given.uOwn[6i];
phi_605_ = (_e610 <= 0f);
}
let _e613 = phi_605_;
if _e613 {
return;
}
continue;
} else {
break;
}
continuing {
let _e698 = local_10;
phi_5679_ = _e698;
let _e701 = local_11;
phi_5678_ = _e701;
phi_5677_ = (_e562 + 1i);
}
}
let _e616 = local_7;
let _e618 = local_8;
let _e619 = (_e616 - _e618);
let _e622 = given.uOwn[6i];
let _e713 = local_12;
phi_5683_ = _e713;
phi_5682_ = _e619;
if (_e622 > 0f) {
let _e624 = d_1;
let _e626 = max(dot(_e624, _e624), 0.0001f);
let _e627 = o;
let _e628 = dot(_e627, _e624);
let _e633 = ((_e628 * _e628) - (_e626 * (dot(_e627, _e627) - 0.86f)));
let _e635 = sqrt(max(_e633, 0f));
let _e638 = ((-(_e628) - _e635) / _e626);
if (_e633 < 0f) {
phi_5680_ = _e633;
} else {
let _e642 = blEnd;
phi_5680_ = min(((2f * _e635) / _e626), (_e642 - _e638));
}
let _e646 = phi_5680_;
let _e648 = n_2;
let _e649 = o;
let _e650 = d_1;
let _e653 = (*r_1);
n_2 = mix(_e648, ((_e649 + (_e650 * _e638)) / _e653), vec3(_e622));
let _e658 = local_9;
phi_5683_ = mix(_e658, _e638, _e622);
phi_5682_ = mix(_e619, _e646, _e622);
}
let _e661 = phi_5683_;
let _e663 = phi_5682_;
if (_e663 <= 0f) {
return;
}
let _e665 = n_2;
let _e667 = (_e665.xz * _e528);
n_2[0u] = _e667.x;
n_2[2u] = _e667.y;
let _e672 = n_2;
n_2 = normalize(_e672);
let _e674 = (*px_4);
let _e675 = smoothstep(0f, _e674, _e663);
let _e676 = blT;
if (_e676 > 8f) {
phi_5684_ = 1f;
} else {
let _e678 = blT;
phi_5684_ = (_e675 * clamp((0.5f + ((_e678 - _e661) * 28f)), 0f, 1f));
}
let _e685 = phi_5684_;
let _e686 = blN;
let _e687 = n_2;
blN = mix(_e686, _e687, vec3(_e685));
let _e690 = blT;
blT = mix(_e690, _e661, _e685);
let _e692 = blThick;
blThick = (_e692 + _e663);
let _e694 = blCover;
blCover = max(_e694, _e675);
return;
}
fn blClear_f(end: ptr<function, f32>) {
blT = 9f;
blThick = 0f;
blCover = 0f;
blN = vec3<f32>(0f, 0f, 1f);
let _e516 = (*end);
blEnd = _e516;
return;
}
fn blPlate_f(q_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
let _e521 = (*q_7)[1u];
let _e524 = (*q_7)[0u];
let _e526 = ((_e521 * 15f) + (_e524 * 1.2f));
let _e527 = floor(_e526);
let _e528 = (_e526 - _e527);
param_42 = _e527;
let _e529 = hash11_f((&param_42));
param_43 = (_e527 + 1f);
let _e531 = hash11_f((&param_43));
let _e536 = given.uOwn[6i];
param_44 = _e536;
let _e537 = blDn_f((&param_44));
let _e541 = (*q_7)[0u];
(*q_7)[0u] = (_e541 + ((_e537 * 0.2f) * (mix(_e529, _e531, smoothstep(0.86f, 1f, _e528)) - 0.5f)));
param_45 = _e536;
let _e543 = blDn_f((&param_45));
let _e547 = (*q_7)[1u];
(*q_7)[1u] = (_e547 + ((_e543 * 0.05f) * (_e528 - 0.5f)));
let _e549 = (*q_7);
return _e549;
}
fn blUp_f(x_4: ptr<function, f32>) -> f32 {
let _e516 = (*x_4);
return max(_e516, 0f);
}
fn blCell_f(q_8: ptr<function, vec2<f32>>, D: ptr<function, f32>) -> f32 {
var param_46: f32;
var phi_5698_: f32;
let _e520 = given.uOwn[1i];
let _e525 = (*q_8);
(*q_8) = (_e525 * (1f + (select(-1.7f, 1.3f, (_e520 > 0f)) * _e520)));
let _e527 = (*D);
param_46 = _e520;
let _e528 = blUp_f((&param_46));
(*D) = mix(4.5f, _e527, _e528);
let _e531 = (*q_8)[0u];
let _e532 = (*D);
phi_5698_ = floor(((_e531 / _e532) + 0.5f));
if (_e520 <= 0f) {
phi_5698_ = 0f;
}
let _e538 = phi_5698_;
let _e539 = (*D);
let _e541 = (*q_8)[0u];
(*q_8)[0u] = (_e541 - (_e538 * _e539));
return _e538;
}
fn blBeneath_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var bent: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var l: vec2<f32>;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: vec2<f32>;
var a_1: vec2<f32>;
var param_55: f32;
var param_56: f32;
var rd_1: vec3<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: f32;
var param_68: f32;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: vec3<f32>;
var s_1: vec2<f32>;
var param_85: f32;
var param_86: vec2<f32>;
var n_3: vec3<f32>;
var loc: vec3<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: f32;
var skin: vec3<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var pc: vec4<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: vec2<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var z: vec2<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var phi_5810_: f32;
var phi_5813_: f32;
var phi_5816_: f32;
var phi_5814_: f32;
var phi_5817_: vec3<f32>;
var phi_5818_: vec3<f32>;
var phi_5819_: vec3<f32>;
var phi_5833_: f32;
var phi_5823_: i32;
var phi_5832_: f32;
var phi_4804_: bool;
var phi_5834_: vec3<f32>;
var phi_5836_: vec3<f32>;
var phi_5840_: vec3<f32>;
var phi_5838_: f32;
var phi_5837_: i32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
let _e604 = given.uRes[1u];
let _e605 = (1f / _e604);
let _e607 = given.uTime;
let _e609 = given.uLevel;
let _e610 = clamp(_e609, 0f, 1f);
let _e611 = (*p_5);
param_47 = (_e611 * 23f);
let _e613 = noise_f((&param_47));
let _e614 = (*p_5);
param_48 = ((_e614 * 23f) + vec2<f32>(5f, 5f));
let _e617 = noise_f((&param_48));
let _e620 = (*p_5);
let _e621 = (*p_5);
param_49 = ((_e621 * 5f) + vec2<f32>(3f, 3f));
let _e624 = noise_f((&param_49));
let _e625 = (*p_5);
param_50 = ((_e625 * 5f) + vec2<f32>(11f, 11f));
let _e628 = noise_f((&param_50));
bent = ((_e620 + ((vec2<f32>(_e624, _e628) - vec2<f32>(0.5f, 0.5f)) * 0.05f)) + ((vec2<f32>(_e613, _e617) - vec2<f32>(0.5f, 0.5f)) * 0.014f));
let _e635 = (*p_5);
l = _e635;
let _e638 = given.uOwn[1i];
phi_5813_ = 0f;
if (_e638 != 0f) {
let _e640 = l;
let _e641 = bent;
param_51 = _e638;
let _e643 = blUp_f((&param_51));
let _e647 = (mix(4.5f, 1.25f, _e643) / (1f + (1.3f * _e643)));
if (_e643 > 0f) {
let _e650 = l[1u];
phi_5810_ = floor(((_e650 / _e647) + 0.5f));
} else {
phi_5810_ = 0f;
}
let _e655 = phi_5810_;
let _e658 = l[1u];
l[1u] = (_e658 - (_e655 * _e647));
let _e663 = l[0u];
l[0u] = (_e663 + (0.15f + (0.31f * _e655)));
let _e665 = l;
param_52 = _e665;
param_53 = 1.35f;
let _e666 = blCell_f((&param_52), (&param_53));
let _e667 = param_52;
l = _e667;
let _e670 = l[0u];
l[0u] = (_e670 - 0.15f);
let _e672 = l;
bent = (_e672 - (_e640 - _e641));
phi_5813_ = (_e666 + (7f * _e655));
}
let _e675 = phi_5813_;
let _e678 = given.uOwn[6i];
if (_e678 < 0f) {
let _e680 = bent;
param_54 = _e680;
let _e681 = blPlate_f((&param_54));
bent = _e681;
}
a_1 = vec2<f32>(0.88f, 0.47f);
let _e684 = given.uOwn[0i];
let _e687 = given.uOwn[2i];
phi_5816_ = 0f;
if (_e687 != 0f) {
let _e689 = a_1;
a_1 = mix(_e689, select(vec2<f32>(1f, 0f), vec2<f32>(0.42f, 0.91f), vec2((_e687 > 0f))), vec2(abs(_e687)));
param_55 = _e687;
let _e696 = blUp_f((&param_55));
param_56 = _e687;
let _e698 = blDn_f((&param_56));
phi_5816_ = ((1.25f * _e696) - (0.65f * _e698));
}
let _e702 = phi_5816_;
let _e704 = (*p_5)[0u];
let _e706 = a_1[0u];
let _e708 = (*p_5)[1u];
let _e710 = a_1[1u];
let _e713 = a_1[1u];
let _e714 = (*p_5)[1u];
let _e715 = a_1[0u];
let _e718 = vec3<f32>(_e704, (_e706 + (_e708 * _e710)), (_e713 - (_e714 * _e715)));
rd_1 = _e718;
let _e720 = bent[0u];
let _e721 = a_1[0u];
let _e723 = bent[1u];
let _e724 = a_1[1u];
let _e727 = a_1[1u];
let _e728 = bent[1u];
let _e729 = a_1[0u];
let _e732 = vec3<f32>(_e720, (_e721 + (_e723 * _e724)), (_e727 - (_e728 * _e729)));
let _e734 = given.uLoop;
let _e735 = (6.2831855f * _e734);
let _e744 = rd_1[1u];
let _e746 = (1.5f / max(_e744, 0.2f));
let _e748 = given.uDrone;
let _e750 = (0.7f + (0.35f * _e748));
let _e756 = (((0.25f * sin((_e607 * 0.012f))) + 0.5f) + (_e675 * 1.7f));
phi_5814_ = _e750;
if (_e675 != 0f) {
param_57 = _e675;
let _e758 = hash11_f((&param_57));
phi_5814_ = (_e750 * (0.6f + (0.6f * _e758)));
}
let _e763 = phi_5814_;
param_58 = _e684;
let _e764 = blUp_f((&param_58));
param_59 = _e684;
let _e767 = blDn_f((&param_59));
let _e770 = (_e763 * ((1f + (0.3f * _e764)) - (0.6f * _e767)));
param_60 = _e684;
let _e771 = blUp_f((&param_60));
param_61 = _e684;
let _e774 = blDn_f((&param_61));
blWide = ((1f - (0.45f * _e771)) + (0.5f * _e774));
param_62 = _e746;
blClear_f((&param_62));
blLean = 1.6f;
let _e780 = (4f / _e604);
param_63 = vec3<f32>(0f, 0f, 0f);
param_64 = _e732;
param_65 = vec3<f32>(-0.3f, 1.5f, (0.65f + _e702));
param_66 = vec3<f32>(0.8f, _e770, 0.62f);
param_67 = _e756;
param_68 = _e780;
blLump_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68));
param_69 = vec3<f32>(0f, 0f, 0f);
param_70 = _e732;
param_71 = vec3<f32>(0.2f, 1.5f, (0.8f + _e702));
param_72 = vec3<f32>(0.58f, (_e770 * 0.8f), 0.5f);
param_73 = (_e756 + 1.7f);
param_74 = _e780;
blLump_f((&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74));
param_75 = vec3<f32>(0f, 0f, 0f);
param_76 = _e732;
param_77 = vec3<f32>(-0.55f, 1.5f, (0.9f + _e702));
param_78 = vec3<f32>(0.55f, (_e770 * 0.7f), 0.45f);
param_79 = (_e756 + 4.4f);
param_80 = _e780;
blLump_f((&param_75), (&param_76), (&param_77), (&param_78), (&param_79), (&param_80));
blLean = 1f;
let _e791 = blCover;
let _e793 = blThick;
phi_5817_ = vec3<f32>(0.5f, 0.63f, 0.6f);
if ((_e791 < 1f) || (_e793 < 0.6f)) {
param_81 = (_e718.xz * _e746);
param_82 = vec2<f32>((0.95f + (0.15f * sin(_e735))), (0.55f + (0.1f * cos(_e735))));
param_83 = _e607;
let _e798 = blCeil_f((&param_81), (&param_82), (&param_83));
let _e802 = given.uSpace;
phi_5817_ = mix(_e798, vec3<f32>(0.5f, 0.63f, 0.6f), vec3(((0.16f * (1f - _e610)) + (0.08f * _e802))));
}
let _e808 = phi_5817_;
phi_5818_ = _e808;
if (_e687 > 0f) {
param_84 = vec3<f32>(0.17f, 0.28f, 0.28f);
let _e810 = blHue_f((&param_84));
let _e811 = rd_1[1u];
phi_5818_ = mix(_e808, _e810, vec3((_e687 * (1f - smoothstep(0.06f, 0.42f, _e811)))));
}
let _e818 = phi_5818_;
let _e821 = given.uOwn[7i];
phi_5819_ = _e818;
if (_e821 < 0f) {
let _e823 = (*p_5);
let _e824 = (_e823 - vec2<f32>(0.32f, 0.24f));
s_1 = _e824;
param_85 = _e821;
let _e825 = blDn_f((&param_85));
let _e827 = given.uHigh;
let _e833 = s_1[0u];
let _e835 = s_1[1u];
param_86 = vec2<f32>((9f * atan2(_e833, (0.15f + abs(_e835)))), (0.1f * _e607));
let _e842 = noise_f((&param_86));
let _e843 = dot(_e824, _e824);
phi_5819_ = (_e818 + (((vec3<f32>(1f, 0.97f, 0.85f) * (_e825 * (0.16f + (0.1f * _e827)))) * smoothstep(0.4f, 0.8f, (_e842 + (0.2f * exp((-4f * _e843)))))) * exp((-1.2f * _e843))));
}
let _e855 = phi_5819_;
let _e856 = blCover;
phi_5836_ = _e855;
if (_e856 > 0f) {
let _e858 = blT;
let _e859 = (_e732 * _e858);
let _e860 = blN;
n_3 = _e860;
loc = (_e859 - vec3<f32>(-0.2f, 1.5f, (0.75f + _e702)));
param_87 = _e756;
let _e864 = rot_f((&param_87));
let _e865 = loc;
let _e867 = (_e864 * _e865.xz);
loc[0u] = _e867.x;
loc[2u] = _e867.y;
let _e872 = loc[0u];
let _e876 = loc[1u];
let _e879 = loc[0u];
let _e881 = loc[2u];
param_88 = vec2<f32>((_e879 * 3f), (_e881 * 3f));
let _e884 = noise_f((&param_88));
let _e887 = (((8f + (_e872 * 7f)) + (_e876 * 2f)) + (0.9f * (_e884 - 0.5f)));
param_89 = _e887;
let _e888 = blFlute_f((&param_89));
param_90 = (_e887 + 0.06f);
let _e890 = blFlute_f((&param_90));
let _e891 = (_e890 - _e888);
let _e894 = loc[1u];
let _e896 = loc[2u];
param_91 = vec2<f32>((_e887 * 2f), ((_e894 * 16f) + (_e896 * 7f)));
let _e900 = blSkin_f((&param_91));
skin = _e900;
let _e901 = n_3;
let _e903 = skin[0u];
let _e905 = given.uTone;
let _e911 = skin[1u];
let _e917 = normalize((_e901 + vec3<f32>((_e891 + (_e903 * (0.5f + (0.8f * _e905)))), 0f, (_e911 * (0.4f + (0.7f * _e905))))));
n_3 = _e917;
let _e921 = clamp((0.45f + (0.6f * dot(_e917, vec3<f32>(0.9890707f, -0.06593805f, -0.1318761f)))), 0f, 1f);
let _e922 = blThick;
let _e926 = skin[2u];
let _e929 = max(((_e922 - (0.04f * _e888)) - (0.05f * _e926)), 0f);
let _e936 = (_e859.xz - (_e917.xz * 0.2f));
param_92 = (_e936 * vec2<f32>(6f, 4f));
let _e938 = noise_f((&param_92));
param_93 = ((_e936 * vec2<f32>(17f, 10f)) + vec2<f32>(4f, 4f));
let _e942 = noise_f((&param_93));
let _e944 = ((_e938 * 0.6f) + (_e942 * 0.4f));
let _e945 = (_e921 * _e921);
let _e951 = (_e936 - vec2<f32>(-0.25f, 0.7f));
let _e952 = dot(_e951, _e951);
let _e958 = given.uEnergy;
let _e962 = given.uPad;
let _e966 = given.uMic;
let _e974 = (*p_5)[0u];
let _e978 = n_3[0u];
let _e981 = (*p_5)[1u];
let _e984 = n_3[2u];
param_94 = vec2<f32>(((0.5f + (_e974 * 0.8f)) - (_e978 * 0.08f)), ((0.5f - _e981) - (_e984 * 0.05f)));
let _e988 = piece_f((&param_94));
pc = _e988;
let _e992 = pc[3u];
let _e997 = pc[3u];
let _e1007 = loc[2u];
let _e1017 = (0.5f + (0.5f * sin((((_e1007 * 7f) + (_e607 * 0.7f)) + (2.4f * floor((_e887 + 0.5f)))))));
let _e1020 = abs(cos((3.1415927f * _e887)));
let _e1021 = (_e1020 * _e1020);
let _e1022 = (_e1021 * _e1021);
let _e1025 = given.uKind[3i];
let _e1029 = given.uPhrase;
let _e1038 = ((((mix(vec3<f32>(0.045f, 0.105f, 0.112f), vec3<f32>(0.17f, 0.3f, 0.295f), vec3(_e945)) * (0.6f + (0.8f * _e944))) + (((vec3<f32>(0.14f, 0.25f, 0.235f) * exp((_e952 * -5f))) * ((0.15f + ((0.3f + (0.8f * _e958)) * _e962)) + (0.4f * _e966))) * (0.4f + (1.1f * _e944)))) + ((((vec3<f32>(0.15f, 0.15f, 0.15f) + ((_e988.xyz * 0.85f) / vec3(max(_e992, 0.02f)))) * clamp(_e997, 0f, 1f)) * (0.04f + ((0.22f * _e944) * _e944))) * (0.5f + _e958))) + (((((((vec3<f32>(0.3f, 0.3f, 0.3f) + (_e1025 * 0.7f)) * _e1029) * _e1017) * _e1017) * _e1022) * _e1022) * (0.08f + (0.25f * _e958))));
let _e1040 = given.uHits;
phi_5832_ = 0f;
if (_e1040 > 0.002f) {
phi_5833_ = 0f;
phi_5823_ = 0i;
loop {
let _e1043 = phi_5833_;
let _e1045 = phi_5823_;
local_15 = _e1043;
if (_e1045 < 2i) {
let _e1047 = f32(_e1045);
let _e1048 = (*p_5)[1u];
let _e1049 = (_e1048 * 1.4f);
let _e1050 = (0.5f - _e1049);
param_95 = (_e1050 * 3.5f);
param_96 = (5f + (7f * _e1047));
let _e1058 = blZig_f((&param_95), (&param_96));
param_97 = (_e1050 * 12f);
param_98 = (20f * _e1047);
let _e1063 = blZig_f((&param_97), (&param_98));
let _e1066 = (*p_5)[0u];
let _e1068 = n_3[0u];
let _e1075 = ((-0.5f - _e1049) + _e1040);
param_99 = ((((((-0.26f + ((0.36f * _e1050) * (0.4f + _e1047))) + (0.11f * _e1058)) + (0.02f * _e1063)) - _e1066) + (_e1068 * 0.03f)) * ((_e1047 * 2f) - 1f));
param_100 = _e605;
let _e1081 = blSheet_f((&param_99), (&param_100));
local_14 = (_e1043 + ((exp(((_e1075 * -3f) * (_e1075 * 3f))) * 0.8f) * _e1081));
continue;
} else {
break;
}
continuing {
let _e1260 = local_14;
phi_5833_ = _e1260;
phi_5823_ = (_e1045 + 1i);
}
}
let _e1264 = local_15;
phi_5832_ = _e1264;
}
let _e1086 = phi_5832_;
let _e1089 = given.uOwn[3i];
let _e1090 = (_e1089 != 0f);
phi_4804_ = _e1090;
if !(_e1090) {
let _e1094 = given.uOwn[4i];
phi_4804_ = (_e1094 < 0f);
}
let _e1097 = phi_4804_;
phi_5834_ = _e1038;
if _e1097 {
let _e1098 = loc[0u];
let _e1099 = loc[2u];
let _e1102 = loc[1u];
param_101 = _e1038;
param_102 = _e855;
param_103 = vec2<f32>((_e1098 + (0.6f * _e1099)), _e1102);
let _e1104 = n_3;
param_104 = _e1104;
param_105 = _e945;
param_106 = _e944;
let _e1105 = blStuff_f((&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106));
phi_5834_ = _e1105;
}
let _e1107 = phi_5834_;
let _e1110 = given.uKind[4i];
param_107 = _e1089;
let _e1118 = blUp_f((&param_107));
let _e1124 = given.uOwn[4i];
param_108 = _e1124;
let _e1125 = blDn_f((&param_108));
param_109 = _e1089;
let _e1129 = blDn_f((&param_109));
let _e1142 = given.uSpace;
let _e1148 = blCover;
phi_5836_ = mix(_e855, min(mix(mix(((_e1107 + (((vec3<f32>(0.34f, 0.44f, 0.43f) + (_e1110 * 0.35f)) * _e1086) * _e1040)) + (((((vec3<f32>(0.86f, 0.93f, 0.89f) * exp((vec3<f32>(8.5f, 4.6f, 4.3f) * -(_e929)))) * 0.95f) * (1f - (0.9f * _e1118))) * (1f - (0.6f * _e1125))) * (1f - (0.75f * _e1129)))), _e855, vec3((0.4f * exp((_e929 * -12f))))), vec3<f32>(0.22f, 0.35f, 0.34f), vec3(((0.14f * (1f - _e610)) + (0.08f * _e1142)))), vec3<f32>(0.96f, 0.96f, 0.96f)), vec3(_e1148));
}
let _e1152 = phi_5836_;
phi_5840_ = _e1152;
if (_e821 > 0f) {
let _e1154 = (*p_5);
let _e1155 = (vec2<f32>(0f, 0.55f) - _e1154);
z = _e1155;
let _e1158 = given.uKind[2i];
let _e1162 = z[0u];
let _e1164 = z[1u];
param_110 = vec2<f32>((0.4f * atan2(_e1162, _e1164)), (0.3f - length(_e1155)));
param_111 = _e605;
let _e1170 = blThread_f((&param_110), (&param_111));
phi_5840_ = mix(_e1152, mix(vec3<f32>(0.75f, 0.82f, 0.78f), _e1158, vec3<f32>(0.75f, 0.75f, 0.75f)), vec3(((0.8f * _e821) * clamp(_e1170, 0f, 1f))));
}
let _e1176 = phi_5840_;
let _e1178 = given.uHits;
let _e1179 = (*p_5);
let _e1181 = (*p_5);
let _e1183 = dot((_e1179 - vec2<f32>(0.02f, -0.12f)), (_e1181 - vec2<f32>(0.02f, -0.12f)));
let _e1187 = (_e1178 * exp((_e1183 * -30f)));
let _e1189 = given.uTexture;
phi_5838_ = 0f;
phi_5837_ = 0i;
loop {
let _e1194 = phi_5838_;
let _e1196 = phi_5837_;
local_13 = _e1194;
if (_e1196 < 3i) {
let _e1199 = f32(_e1196);
let _e1201 = ((_e607 * 0.045f) + (_e1199 * 0.33333334f));
let _e1202 = fract(_e1201);
let _e1205 = exp(((1.5f * _e1202) - 0.5f));
let _e1207 = floor(_e1201);
let _e1214 = (*p_5);
param_112 = (((_e1214 - vec2<f32>(0f, 0.534f)) * _e1205) + vec2<f32>(40f, 40f));
param_113 = 0.11f;
param_114 = ((_e1199 * 17f) + (3f * (_e1207 - (floor((_e1207 / 64f)) * 64f))));
param_115 = 0.0065f;
param_116 = ((0.2f + (0.6f * _e1189)) + _e1187);
param_117 = (_e605 * _e1205);
let _e1219 = blBubbles_f((&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117));
local_16 = (_e1194 + (_e1219 * sin((3.1415927f * _e1202))));
continue;
} else {
break;
}
continuing {
let _e1271 = local_16;
phi_5838_ = _e1271;
phi_5837_ = (_e1196 + 1i);
}
}
let _e1225 = (*p_5)[0u];
let _e1227 = (*p_5)[1u];
param_118 = vec2<f32>(((8f * _e1225) / max((1.1f - _e1227), 0.1f)), (2f + (0.02f * _e607)));
let _e1234 = noise_f((&param_118));
let _e1237 = local_13;
let _e1247 = (*p_5);
param_119 = _e1247;
param_120 = vec2<f32>(0.15f, -0.5f);
param_121 = vec2<f32>(0.05f, 0.5f);
param_122 = _e605;
let _e1248 = blKeyed_f((&param_119), (&param_120), (&param_121), (&param_122));
return ((_e1176 + ((vec3<f32>(0.4f, 0.45f, 0.43f) * _e1237) * (((0.1f + (0.9f * smoothstep(0.42f, 0.72f, _e1234))) * (0.3f + (0.9f * _e1189))) + _e1187))) + (vec3<f32>(0.52f, 0.57f, 0.54f) * _e1248));
}
fn blWater_f(p_6: ptr<function, vec2<f32>>, clear: ptr<function, f32>) -> vec3<f32> {
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: vec3<f32>;
var phi_5703_: vec3<f32>;
let _e523 = (*p_6)[1u];
let _e524 = blSea;
let _e526 = (_e523 - (_e524 * 0.7f));
let _e533 = (*clear);
let _e540 = (*p_6)[0u];
let _e542 = (*p_6)[1u];
let _e546 = given.uTime;
param_123 = vec2<f32>((((_e540 * 2.6f) + (_e542 * 0.9f)) + (0.02f * _e546)), (0.03f * _e546));
let _e551 = noise_f((&param_123));
let _e556 = (mix(mix(vec3<f32>(0.63f, 0.745f, 0.705f), vec3<f32>(0.36f, 0.51f, 0.49f), vec3((1f - smoothstep(-0.1f, 0.28f, _e526)))), vec3<f32>(0.125f, 0.235f, 0.24f), vec3(((1f - smoothstep(-0.6f, 0.02f, _e526)) * (1f - (0.15f * _e533))))) + ((vec3<f32>(0.11f, 0.12f, 0.1f) * (_e551 - 0.5f)) * smoothstep(-0.45f, 0.25f, _e526)));
let _e559 = given.uOwn[7i];
phi_5703_ = _e556;
if (_e559 < 0f) {
let _e561 = (*p_6)[0u];
let _e563 = (*p_6)[1u];
let _e566 = (0.05f * _e546);
param_124 = vec2<f32>((((_e561 * 7f) - (_e563 * 3f)) + _e566), (0.06f * _e546));
let _e570 = noise_f((&param_124));
let _e572 = (*p_6)[0u];
let _e574 = (*p_6)[1u];
param_125 = vec2<f32>(((_e572 * 19f) - (_e574 * 8f)), (_e566 + 5f));
let _e579 = noise_f((&param_125));
param_126 = _e559;
let _e582 = blDn_f((&param_126));
phi_5703_ = (_e556 + (((vec3<f32>(0.5f, 0.5f, 0.42f) * _e582) * smoothstep(0.42f, 0.85f, ((_e570 * 0.7f) + (_e579 * 0.3f)))) * smoothstep(-0.6f, 0.3f, _e526)));
}
let _e590 = phi_5703_;
param_127 = _e590;
let _e591 = blHue_f((&param_127));
let _e592 = (*p_6);
let _e593 = (*p_6);
return (_e591 * (1f - (0.16f * min(dot(_e592, _e593), 1f))));
}
fn blAir_f(p_7: ptr<function, vec2<f32>>, hor: ptr<function, f32>, L: ptr<function, vec3<f32>>, turn_1: ptr<function, f32>, px_5: ptr<function, f32>) -> vec3<f32> {
var param_128: vec2<f32>;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: f32;
var cq: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var q_9: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var param_153: f32;
var param_154: f32;
var param_155: vec3<f32>;
var param_156: vec3<f32>;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: vec3<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var phi_5704_: vec3<f32>;
var phi_5711_: vec3<f32>;
var phi_5705_: f32;
var phi_1806_: bool;
var phi_2024_: bool;
var phi_5717_: vec3<f32>;
let _e565 = blSea;
let _e569 = (*p_7)[1u];
let _e570 = (*p_7);
param_128 = (_e570 * vec2<f32>(2f, 9f));
let _e572 = noise_f((&param_128));
let _e577 = mix(vec3<f32>(0.875f, 0.855f, 0.81f), vec3<f32>(0.6f, 0.685f, 0.715f), vec3(smoothstep((0.29f + min(_e565, 0.2f)), 0.53f, (_e569 + (0.03f * _e572)))));
let _e580 = given.uOwn[4i];
phi_5704_ = _e577;
if (_e580 != 0f) {
param_129 = _e577;
let _e582 = blHue_f((&param_129));
phi_5704_ = _e582;
}
let _e584 = phi_5704_;
let _e585 = (_e580 < 0f);
phi_5711_ = _e584;
if _e585 {
let _e586 = (*p_7);
let _e587 = (*hor);
let _e589 = blSea;
param_130 = _e589;
let _e590 = blDn_f((&param_130));
let _e595 = length((_e586 - vec2<f32>(0.42f, ((_e587 + 0.1f) + (0.5f * _e590)))));
param_131 = _e580;
let _e596 = blDn_f((&param_131));
phi_5711_ = (_e584 + ((vec3<f32>(0.9f, 0.86f, 0.74f) * _e596) * ((1f - smoothstep(0.031f, 0.034f, _e595)) + (0.1f * exp((_e595 * -9f))))));
}
let _e608 = phi_5711_;
let _e609 = (*p_7)[1u];
let _e610 = (*hor);
let _e611 = (_e609 - _e610);
let _e613 = (*p_7)[0u];
let _e614 = (*p_7)[0u];
cq = vec2<f32>((_e614 + 0.12f), _e611);
let _e619 = given.uOwn[1i];
let _e621 = blSea;
phi_5705_ = _e611;
if ((_e619 != 0f) || (_e621 != 0f)) {
let _e624 = cq;
param_132 = _e624;
param_133 = 1.15f;
let _e625 = blCell_f((&param_132), (&param_133));
let _e626 = param_132;
cq = _e626;
let _e627 = blSea;
param_134 = _e627;
let _e628 = blDn_f((&param_134));
let _e630 = (1f + (4.6f * _e628));
if (_e625 != 0f) {
param_135 = _e625;
let _e632 = hash11_f((&param_135));
let _e635 = cq[1u];
cq[1u] = (_e635 / (0.5f + _e632));
}
let _e638 = cq[0u];
let _e641 = (*p_7)[1u];
(*p_7) = vec2<f32>(((_e638 / _e630) - 0.12f), _e641);
let _e644 = cq[1u];
let _e647 = (*turn_1);
(*turn_1) = (_e647 + (_e625 * 1.7f));
phi_5705_ = (_e644 / _e630);
}
let _e650 = phi_5705_;
let _e651 = (*p_7)[0u];
param_136 = 9f;
blClear_f((&param_136));
let _e653 = (_e650 < 0.16f);
phi_1806_ = _e653;
if _e653 {
let _e654 = (*p_7)[0u];
phi_1806_ = (abs((_e654 + 0.15f)) < 0.42f);
}
let _e659 = phi_1806_;
if _e659 {
let _e660 = (*p_7)[0u];
q_9 = vec2<f32>((_e660 + 0.2f), _e650);
let _e665 = given.uOwn[0i];
if (_e665 != 0f) {
param_137 = _e665;
let _e667 = blUp_f((&param_137));
param_138 = _e665;
let _e670 = blDn_f((&param_138));
param_139 = _e665;
let _e673 = blUp_f((&param_139));
param_140 = _e665;
let _e676 = blDn_f((&param_140));
let _e680 = q_9;
q_9 = (_e680 * vec2<f32>(((1f + (0.5f * _e667)) - (0.45f * _e670)), ((1f - (0.4f * _e673)) + (0.9f * _e676))));
}
let _e683 = q_9[0u];
q_9[0u] = ((_e683 - (0.25f * _e650)) * (1f + (7f * max(_e650, 0f))));
let _e690 = (*p_7);
param_141 = (_e690 * 34f);
let _e692 = noise_f((&param_141));
let _e693 = (*p_7);
param_142 = ((_e693 * 34f) + vec2<f32>(9f, 9f));
let _e696 = noise_f((&param_142));
let _e700 = q_9;
let _e701 = (_e700 + ((vec2<f32>(_e692, _e696) - vec2<f32>(0.5f, 0.5f)) * 0.016f));
q_9 = _e701;
let _e704 = vec3<f32>(_e701.x, _e701.y, 2f);
let _e705 = (*turn_1);
let _e707 = (*px_5);
param_143 = _e704;
param_144 = vec3<f32>(0f, 0.03f, -1f);
param_145 = vec3<f32>(0f, 0f, 0f);
param_146 = vec3<f32>(0.17f, -0.115f, 0.12f);
param_147 = (_e705 + 0.9f);
param_148 = (2f * _e707);
blLump_f((&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148));
let _e709 = (*turn_1);
let _e711 = (*px_5);
param_149 = _e704;
param_150 = vec3<f32>(0f, 0.03f, -1f);
param_151 = vec3<f32>(0.16f, -0.01f, 0.03f);
param_152 = vec3<f32>(0.12f, -0.055f, 0.1f);
param_153 = (_e709 + 2.3f);
param_154 = (2f * _e711);
blLump_f((&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154));
let _e713 = (*turn_1);
let _e715 = (*px_5);
param_155 = _e704;
param_156 = vec3<f32>(0f, 0.03f, -1f);
param_157 = vec3<f32>(-0.12f, -0.015f, 0.03f);
param_158 = vec3<f32>(0.09f, -0.04f, 0.08f);
param_159 = (_e713 + 4f);
param_160 = (2f * _e715);
blLump_f((&param_155), (&param_156), (&param_157), (&param_158), (&param_159), (&param_160));
}
(*p_7)[0u] = _e613;
let _e717 = (*p_7)[1u];
let _e718 = (*hor);
let _e719 = (_e717 - _e718);
let _e720 = (*p_7)[0u];
let _e722 = (*p_7);
param_161 = (_e722 * 60f);
let _e724 = noise_f((&param_161));
let _e726 = ((_e720 - 0.61f) - (0.02f * _e724));
param_162 = vec3<f32>(0.9f, 0.89f, 0.865f);
let _e737 = blHue_f((&param_162));
let _e740 = mix(_e608, _e737, vec3((0.6f * (1f - smoothstep(-0.004f, 0.004f, (((_e719 - 0.026f) + (abs(_e726) * 0.55f)) + (0.2f * max(-(_e726), 0f))))))));
let _e741 = blN;
let _e742 = (*L);
let _e746 = (*p_7);
param_163 = (_e746 * vec2<f32>(60f, 150f));
let _e748 = noise_f((&param_163));
let _e752 = clamp(((0.1f + (1.15f * dot(_e741, _e742))) + (0.16f * (_e748 - 0.5f))), 0f, 1f);
let _e759 = mix(mix(vec3<f32>(0.52f, 0.65f, 0.7f), vec3<f32>(0.985f, 0.98f, 0.955f), vec3(_e752)), vec3<f32>(0.6f, 0.8f, 0.8f), vec3((0.5f * (1f - smoothstep(0f, 0.025f, _e719)))));
let _e762 = given.uOwn[3i];
let _e763 = (_e762 != 0f);
phi_2024_ = _e763;
if !(_e763) {
phi_2024_ = _e585;
}
let _e766 = phi_2024_;
phi_5717_ = _e759;
if _e766 {
let _e767 = (*p_7);
param_164 = (_e767 * 12f);
let _e769 = noise_f((&param_164));
param_165 = _e759;
param_166 = _e740;
param_167 = vec2<f32>(_e651, _e650);
let _e772 = blN;
param_168 = _e772;
param_169 = _e752;
param_170 = (0.3f + (0.15f * _e769));
let _e773 = blStuff_f((&param_165), (&param_166), (&param_167), (&param_168), (&param_169), (&param_170));
phi_5717_ = _e773;
}
let _e775 = phi_5717_;
let _e776 = blCover;
return mix(_e740, _e775, vec3((_e776 * 0.96f)));
}
fn blSplit_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_171: f32;
var param_172: f32;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: f32;
var param_179: vec3<f32>;
var param_180: vec2<f32>;
var w: vec2<f32>;
var param_181: vec2<f32>;
var param_182: f32;
var q_10: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var bent_1: vec2<f32>;
var param_196: vec2<f32>;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: f32;
var param_206: f32;
var param_207: vec3<f32>;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: f32;
var param_212: f32;
var param_213: vec3<f32>;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var param_216: vec3<f32>;
var param_217: f32;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: vec3<f32>;
var param_222: vec3<f32>;
var param_223: f32;
var param_224: f32;
var n_4: vec3<f32>;
var loc_1: vec3<f32>;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var skin_1: vec3<f32>;
var param_229: vec2<f32>;
var in2_: vec2<f32>;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var thin: vec3<f32>;
var pc_1: vec4<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: vec3<f32>;
var param_237: vec3<f32>;
var param_238: vec2<f32>;
var param_239: vec3<f32>;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: vec3<f32>;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec3<f32>;
var param_253: vec3<f32>;
var param_254: f32;
var param_255: f32;
var param_256: vec3<f32>;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: vec2<f32>;
var param_278: vec2<f32>;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: vec2<f32>;
var param_284: vec2<f32>;
var param_285: vec3<f32>;
var param_286: vec3<f32>;
var phi_5718_: f32;
var phi_5719_: vec2<f32>;
var phi_5721_: vec3<f32>;
var phi_5784_: vec3<f32>;
var phi_5722_: vec2<f32>;
var phi_5723_: vec3<f32>;
var phi_5761_: vec3<f32>;
var phi_5731_: f32;
var phi_5737_: f32;
var phi_5734_: f32;
var phi_2690_: bool;
var phi_3060_: bool;
var phi_5755_: vec3<f32>;
var phi_5753_: f32;
var phi_5751_: i32;
var phi_5797_: f32;
var phi_5752_: f32;
var phi_5757_: vec3<f32>;
var phi_3299_: bool;
var phi_5775_: vec3<f32>;
var phi_5796_: vec3<f32>;
var local_17: f32;
var local_18: f32;
let _e643 = given.uRes[1u];
let _e644 = (1f / _e643);
let _e646 = given.uTime;
let _e648 = given.uLevel;
let _e649 = clamp(_e648, 0f, 1f);
let _e651 = given.uCue;
let _e653 = (1f - _e651);
let _e656 = (*p_8)[0u];
let _e658 = (_e656 - mix(-1.1f, 1.1f, _e653));
let _e661 = given.uOwn[2i];
if (_e661 > 0f) {
phi_5718_ = (-0.5f * _e661);
} else {
phi_5718_ = (-0.175f * _e661);
}
let _e666 = phi_5718_;
blSea = _e666;
let _e669 = given.uOwn[5i];
param_171 = _e669;
let _e670 = blUp_f((&param_171));
let _e672 = given.uLow;
let _e676 = (*p_8)[0u];
let _e681 = (*p_8)[0u];
let _e683 = (_e646 * 0.7f);
let _e689 = ((_e670 * (0.03f + (0.012f * _e672))) * (sin(((_e676 * 5f) + (_e646 * 0.55f))) + (0.5f * sin((((_e681 * 11f) - _e683) + 1f)))));
param_172 = _e669;
let _e690 = blDn_f((&param_172));
let _e691 = blSea;
let _e697 = (*p_8)[0u];
let _e704 = (*p_8)[0u];
let _e716 = (((((0.296f + _e691) + _e689) + ((0.0012f + (0.0016f * _e672)) * sin(((_e646 * 0.5f) + (_e697 * 3f))))) + (0.0008f * sin(((_e646 * 0.31f) - (_e704 * 7f))))) + ((0.026f * ((4f * _e651) * _e653)) * exp(((-(_e658) * _e658) * 9f))));
let _e720 = ((0.22f * sin((_e646 * 0.011f))) + 0.1f);
let _e722 = given.uLoop;
let _e728 = normalize(vec3<f32>(((0.5f * sin((6.2831855f * _e722))) - 0.55f), 0.75f, 0.5f));
let _e729 = blSea;
let _e731 = ((0.3055f + _e729) + _e689);
let _e732 = (*p_8);
let _e734 = (*p_8)[1u];
phi_5719_ = _e732;
if (_e734 < _e731) {
let _e736 = (*p_8)[0u];
let _e737 = (*p_8)[0u];
let _e739 = (*p_8)[1u];
param_173 = vec2<f32>((_e737 * 20f), ((_e739 * 400f) + (_e646 * 0.2f)));
let _e744 = noise_f((&param_173));
let _e748 = (*p_8)[1u];
phi_5719_ = vec2<f32>((_e736 + (0.01f * (_e744 - 0.5f))), (_e731 + (1.6f * (_e731 - _e748))));
}
let _e754 = phi_5719_;
let _e755 = (*p_8)[1u];
let _e756 = (2f / _e643);
if (_e755 < (_e716 - _e756)) {
phi_5721_ = vec3<f32>(0.8f, 0.8f, 0.8f);
} else {
param_174 = _e754;
param_175 = _e731;
param_176 = _e728;
param_177 = _e720;
param_178 = _e644;
let _e759 = blAir_f((&param_174), (&param_175), (&param_176), (&param_177), (&param_178));
phi_5721_ = _e759;
}
let _e761 = phi_5721_;
let _e762 = (*p_8)[1u];
phi_5784_ = _e761;
if (_e762 < _e731) {
param_179 = vec3<f32>(0.5f, 0.62f, 0.63f);
let _e764 = blHue_f((&param_179));
phi_5784_ = mix(_e761, _e764, vec3<f32>(0.4f, 0.4f, 0.4f));
}
let _e767 = phi_5784_;
let _e768 = (_e716 - 0.026f);
let _e771 = (*p_8)[1u];
let _e773 = (*p_8)[0u];
let _e779 = (*p_8)[1u];
param_180 = vec2<f32>(((_e773 * 9f) + (40f * sin((_e646 * 0.003f)))), (((_e779 - _e768) * 160f) - (80f * sin(((_e646 * 0.0031f) + 1f)))));
let _e788 = noise_f((&param_180));
let _e789 = (_e788 - 0.5f);
let _e790 = (*p_8)[1u];
if (_e790 > _e768) {
let _e792 = (*p_8)[0u];
let _e796 = (*p_8)[1u];
phi_5722_ = vec2<f32>((_e792 + (_e789 * 0.02f)), (((2f * _e768) - _e796) - (_e789 * 0.012f)));
} else {
let _e801 = (*p_8);
phi_5722_ = _e801;
}
let _e803 = phi_5722_;
w = _e803;
param_181 = _e803;
param_182 = _e649;
let _e804 = blWater_f((&param_181), (&param_182));
let _e806 = given.uDrone;
let _e808 = (0.86f + (0.34f * _e806));
let _e810 = w[0u];
let _e813 = w[1u];
q_10 = vec2<f32>((_e810 + 0.12f), (_e813 - _e768));
let _e817 = q_10[1u];
let _e819 = max(-(_e817), 0f);
let _e822 = given.uOwn[0i];
let _e825 = given.uOwn[7i];
phi_5761_ = _e804;
if (_e825 > 0f) {
let _e829 = given.uKind[2i];
let _e831 = q_10;
param_183 = _e831;
param_184 = _e644;
let _e832 = blThread_f((&param_183), (&param_184));
let _e834 = ((mix(vec3<f32>(0.8f, 0.86f, 0.8f), _e829, vec3<f32>(0.75f, 0.75f, 0.75f)) * _e832) * _e825);
let _e837 = given.uOwn[4i];
if (_e837 > 0f) {
phi_5723_ = (_e804 * (vec3<f32>(1f, 1f, 1f) - (clamp(_e834, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.65f)));
} else {
phi_5723_ = (_e804 + (_e834 * 0.65f));
}
let _e846 = phi_5723_;
phi_5761_ = _e846;
}
let _e848 = phi_5761_;
let _e851 = given.uOwn[1i];
phi_5737_ = _e720;
phi_5734_ = _e808;
if ((_e851 != 0f) || (_e822 != 0f)) {
let _e855 = q_10;
param_185 = _e855;
param_186 = 1.15f;
let _e856 = blCell_f((&param_185), (&param_186));
let _e857 = param_185;
q_10 = _e857;
param_187 = _e856;
let _e860 = hash11_f((&param_187));
let _e861 = (_e856 != 0f);
phi_5731_ = _e808;
if _e861 {
phi_5731_ = (_e808 * (0.45f + (0.8f * _e860)));
}
let _e866 = phi_5731_;
param_188 = _e822;
let _e867 = blUp_f((&param_188));
param_189 = _e822;
let _e870 = blDn_f((&param_189));
param_190 = _e822;
let _e874 = blUp_f((&param_190));
param_191 = _e822;
let _e877 = blDn_f((&param_191));
blWide = ((1f - (0.5f * _e874)) + (0.55f * _e877));
param_192 = _e822;
let _e880 = blUp_f((&param_192));
blLean = (1f - (0.5f * _e880));
if _e861 {
param_193 = (_e856 + 5f);
let _e884 = hash11_f((&param_193));
let _e887 = blWide;
blWide = (_e887 * (0.7f + (0.35f * _e884)));
}
phi_5737_ = (_e720 + (_e856 * 1.7f));
phi_5734_ = (_e866 * ((1f + (0.45f * _e867)) - (0.62f * _e870)));
}
let _e890 = phi_5737_;
let _e892 = phi_5734_;
let _e893 = q_10;
param_194 = (_e893 * 24f);
let _e895 = noise_f((&param_194));
let _e896 = q_10;
param_195 = ((_e896 * 24f) + vec2<f32>(7f, 7f));
let _e899 = noise_f((&param_195));
let _e902 = q_10;
param_196 = ((_e902 * 5f) + vec2<f32>(3f, 3f));
let _e905 = noise_f((&param_196));
let _e906 = q_10;
param_197 = ((_e906 * 5f) + vec2<f32>(11f, 11f));
let _e909 = noise_f((&param_197));
bent_1 = ((_e902 + ((vec2<f32>(_e905, _e909) - vec2<f32>(0.5f, 0.5f)) * 0.05f)) + ((vec2<f32>(_e895, _e899) - vec2<f32>(0.5f, 0.5f)) * 0.012f));
let _e918 = given.uOwn[6i];
if (_e918 < 0f) {
let _e920 = bent_1;
param_198 = _e920;
let _e921 = blPlate_f((&param_198));
bent_1 = _e921;
}
let _e922 = bent_1;
let _e923 = (_e922 * 0.64f);
let _e926 = vec3<f32>(_e923.x, _e923.y, 1.2f);
let _e927 = (_e922 * 0.3f);
let _e930 = vec3<f32>(_e927.x, _e927.y, -1f);
param_199 = 9f;
blClear_f((&param_199));
let _e932 = q_10[0u];
param_200 = _e822;
let _e934 = blDn_f((&param_200));
if (abs(_e932) < (0.62f + (0.3f * _e934))) {
let _e942 = (3f / _e643);
param_201 = _e926;
param_202 = _e930;
param_203 = vec3<f32>(-0.06f, (-0.17f * _e892), 0f);
param_204 = vec3<f32>(0.42f, (0.38f * _e892), 0.3f);
param_205 = _e890;
param_206 = _e942;
blLump_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206));
let _e943 = q_10[0u];
if (_e943 > -0.06f) {
param_207 = _e926;
param_208 = _e930;
param_209 = vec3<f32>(0.28f, (-0.22f * _e892), 0.06f);
param_210 = vec3<f32>(0.2f, (0.27f * _e892), 0.2f);
param_211 = (_e890 + 1.3f);
param_212 = _e942;
blLump_f((&param_207), (&param_208), (&param_209), (&param_210), (&param_211), (&param_212));
}
let _e950 = q_10[0u];
if (_e950 < -0.06f) {
param_213 = _e926;
param_214 = _e930;
param_215 = vec3<f32>(-0.37f, (-0.16f * _e892), -0.05f);
param_216 = vec3<f32>(0.17f, (0.22f * _e892), 0.18f);
param_217 = (_e890 + 2.6f);
param_218 = _e942;
blLump_f((&param_213), (&param_214), (&param_215), (&param_216), (&param_217), (&param_218));
}
let _e957 = q_10[1u];
let _e958 = (_e957 < -0.04f);
phi_2690_ = _e958;
if _e958 {
let _e959 = q_10[0u];
phi_2690_ = (abs((_e959 - 0.06f)) < 0.4f);
}
let _e964 = phi_2690_;
if _e964 {
param_219 = _e926;
param_220 = _e930;
param_221 = vec3<f32>(0.06f, (-0.4f * _e892), -0.07f);
param_222 = vec3<f32>(0.23f, (0.36f * _e892), 0.24f);
param_223 = (_e890 + 0.5f);
param_224 = _e942;
blLump_f((&param_219), (&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
}
}
let _e970 = blCover;
phi_5757_ = _e848;
if (_e970 > 0f) {
let _e972 = blT;
let _e974 = (_e926 + (_e930 * _e972));
let _e975 = blN;
n_4 = _e975;
loc_1 = (_e974 + vec3<f32>(0.05f, 0f, 0.3f));
param_225 = _e890;
let _e977 = rot_f((&param_225));
let _e978 = loc_1;
let _e980 = (_e977 * _e978.xz);
loc_1[0u] = _e980.x;
loc_1[2u] = _e980.y;
let _e985 = loc_1[0u];
let _e986 = loc_1[2u];
let _e991 = loc_1[0u];
let _e994 = loc_1[1u];
param_226 = vec2<f32>((_e991 * 3f), (_e994 * 3.5f));
let _e997 = noise_f((&param_226));
let _e1000 = ((((atan2(_e985, _e986) * 0.31830987f) + 0.5f) * 16f) + (1.1f * (_e997 - 0.5f)));
let _e1001 = loc_1[1u];
let _e1002 = (_e1001 / _e892);
param_227 = _e1000;
let _e1003 = blFlute_f((&param_227));
param_228 = (_e1000 + 0.06f);
let _e1005 = blFlute_f((&param_228));
let _e1006 = (_e1005 - _e1003);
param_229 = vec2<f32>((_e1000 * 2f), (_e1002 * 22f));
let _e1011 = blSkin_f((&param_229));
skin_1 = _e1011;
let _e1012 = n_4;
let _e1015 = skin_1[0u];
let _e1017 = given.uTone;
let _e1023 = skin_1[1u];
let _e1029 = normalize((_e1012 + vec3<f32>(((_e1006 * 1.4166667f) + (_e1015 * (0.4f + (0.7f * _e1017)))), (_e1023 * (0.35f + (0.6f * _e1017))), 0f)));
n_4 = _e1029;
let _e1033 = n_4[1u];
let _e1043 = (clamp(((0.22f * (0.5f + (0.5f * _e1033))) + (0.95f * clamp(dot(_e1029, _e728), 0f, 1f))), 0f, 1f) * (1f - (0.45f * smoothstep(0f, 0.5f, _e819))));
let _e1049 = (_e974.xy - (_e1029.xy * 0.13f));
in2_ = _e1049;
param_230 = (_e1049 * vec2<f32>(8f, 5f));
let _e1051 = noise_f((&param_230));
param_231 = ((_e1049 * vec2<f32>(23f, 12f)) + vec2<f32>(4f, 4f));
let _e1055 = noise_f((&param_231));
let _e1057 = ((_e1051 * 0.6f) + (_e1055 * 0.4f));
let _e1059 = in2_[1u];
let _e1061 = in2_[0u];
param_232 = vec2<f32>((((_e1059 + (0.22f * _e1061)) + (0.03f * _e1057)) * 34f), 2.5f);
let _e1068 = noise_f((&param_232));
let _e1079 = blThick;
thin = exp((vec3<f32>(6.5f, 2.8f, 2.6f) * -(_e1079)));
let _e1084 = thin[1u];
let _e1090 = (_e1049 - vec2<f32>(-0.03f, (-0.2f * _e892)));
let _e1091 = dot(_e1090, _e1090);
let _e1097 = given.uEnergy;
let _e1100 = given.uPad;
let _e1104 = given.uMic;
let _e1110 = (mix((mix(vec3<f32>(0.27f, 0.46f, 0.485f), vec3<f32>(1.08f, 1.085f, 1.05f), vec3(_e1043)) + (((vec3<f32>(0.12f, 0.15f, 0.14f) * (_e1057 - 0.5f)) + (vec3<f32>(0.16f, 0.15f, 0.13f) * smoothstep(0.62f, 0.85f, _e1068))) - (vec3<f32>(0.14f, 0.07f, 0.05f) * (1f - smoothstep(0.18f, 0.38f, _e1068))))), vec3<f32>(0.53f, 0.83f, 0.8f), vec3((0.6f * _e1084))) + (((vec3<f32>(0.15f, 0.2f, 0.18f) * exp((_e1091 * -12f))) * ((0.3f + ((0.5f + _e1097) * _e1100)) + (0.4f * _e1104))) * (0.5f + _e1057)));
let _e1111 = in2_[0u];
let _e1113 = in2_[1u];
param_233 = vec2<f32>((_e1111 + 0.5f), clamp((_e1113 * -1.3333334f), 0f, 1f));
let _e1118 = piece_f((&param_233));
pc_1 = _e1118;
let _e1121 = pc_1[3u];
let _e1124 = (_e1118.xyz / vec3(max(_e1121, 0.02f)));
let _e1125 = dot(_e1124, vec3<f32>(0.33f, 0.33f, 0.33f));
let _e1134 = pc_1[3u];
let _e1151 = (0.5f + (0.5f * sin((((_e1002 * 14f) + _e683) + (2.4f * floor((_e1000 + 0.5f)))))));
let _e1154 = abs(cos((3.1415927f * _e1000)));
let _e1155 = (_e1154 * _e1154);
let _e1156 = (_e1155 * _e1155);
let _e1159 = given.uKind[3i];
let _e1163 = given.uPhrase;
let _e1173 = (mix(_e1110, (_e1110 * (vec3((0.62f + (0.4f * _e1125))) + ((_e1124 - vec3(_e1125)) * 0.5f))), vec3(((0.75f * clamp((_e1134 * 1.3f), 0f, 1f)) * (0.4f + (0.6f * _e1057))))) + ((((((((vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1159 * 0.5f)) * _e1163) * _e1151) * _e1151) * _e1151) * _e1156) * _e1156) * (0.12f + (0.35f * _e1097))));
let _e1176 = given.uOwn[3i];
let _e1177 = (_e1176 != 0f);
phi_3060_ = _e1177;
if !(_e1177) {
let _e1181 = given.uOwn[4i];
phi_3060_ = (_e1181 < 0f);
}
let _e1184 = phi_3060_;
phi_5755_ = _e1173;
if _e1184 {
let _e1185 = n_4;
param_234 = (_e803 + (_e1185.xy * 0.16f));
param_235 = _e649;
let _e1189 = blWater_f((&param_234), (&param_235));
param_236 = _e1173;
param_237 = _e1189;
param_238 = _e1049;
let _e1190 = n_4;
param_239 = _e1190;
param_240 = _e1043;
param_241 = _e1057;
let _e1191 = blStuff_f((&param_236), (&param_237), (&param_238), (&param_239), (&param_240), (&param_241));
phi_5755_ = _e1191;
}
let _e1193 = phi_5755_;
let _e1195 = given.uHits;
phi_5752_ = 0f;
if (_e1195 > 0.002f) {
phi_5753_ = 0f;
phi_5751_ = 0i;
loop {
let _e1198 = phi_5753_;
let _e1200 = phi_5751_;
local_18 = _e1198;
if (_e1200 < 2i) {
let _e1202 = f32(_e1200);
let _e1203 = in2_[1u];
let _e1205 = (-0.09f - _e1203);
let _e1206 = (_e1205 * 2.7777777f);
if (_e1200 == 0i) {
phi_5797_ = (-0.1f - (_e1205 * 0.44444442f));
} else {
phi_5797_ = (0.06f + (_e1205 * 0.41666666f));
}
let _e1213 = phi_5797_;
param_242 = (_e1205 * 11.111111f);
param_243 = (3f + (7f * _e1202));
let _e1217 = blZig_f((&param_242), (&param_243));
param_244 = (_e1205 * 36.11111f);
param_245 = (20f * _e1202);
let _e1222 = blZig_f((&param_244), (&param_245));
let _e1225 = in2_[0u];
let _e1233 = ((_e1206 - 0.15f) - (0.85f * (1f - _e1195)));
param_246 = ((((_e1213 + (0.1f * _e1217)) + (0.015f * _e1222)) - _e1225) * ((_e1202 * 2f) - 1f));
param_247 = _e644;
let _e1240 = blSheet_f((&param_246), (&param_247));
local_17 = (_e1198 + ((smoothstep(0f, 0.05f, _e1206) * exp(((_e1233 * -2.4f) * (_e1233 * 2.4f)))) * _e1240));
continue;
} else {
break;
}
continuing {
let _e1527 = local_17;
phi_5753_ = _e1527;
phi_5751_ = (_e1200 + 1i);
}
}
let _e1532 = local_18;
phi_5752_ = _e1532;
}
let _e1245 = phi_5752_;
let _e1248 = given.uKind[4i];
let _e1254 = q_10[1u];
let _e1258 = (*p_8)[0u];
let _e1262 = (((_e1254 + 0.02f) + (0.75f * _e653)) + (0.05f * sin((_e1258 * 5f))));
let _e1269 = ((_e1193 + (((vec3<f32>(0.95f, 0.95f, 0.95f) + (_e1248 * 0.5f)) * _e1245) * _e1195)) + ((vec3<f32>(0.32f, 0.34f, 0.31f) * _e651) * exp(((_e1262 * -8f) * (_e1262 * 8f)))));
let _e1274 = given.uSpace;
let _e1295 = blCover;
phi_5757_ = mix(_e804, mix((min(_e1269, vec3<f32>(0.78f, 0.78f, 0.78f)) + ((vec3<f32>(1f, 1f, 1f) - exp((-(max((_e1269 - vec3<f32>(0.78f, 0.78f, 0.78f)), vec3<f32>(0f, 0f, 0f))) * 5f))) * 0.2f)), (_e804 * 1.03f), vec3((1f - exp(((-0.06f - (_e819 * 0.3f)) - ((_e819 * _e819) * ((3.8f + (1.4f * _e1274)) - (2.6f * _e649)))))))), vec3((_e1295 * (1f - smoothstep(0.42f, (0.8f + (0.08f * _e649)), _e819)))));
}
let _e1304 = phi_5757_;
param_248 = vec3<f32>(0.79f, 0.87f, 0.83f);
let _e1305 = blHue_f((&param_248));
let _e1310 = mix(_e1304, _e1305, vec3((smoothstep((_e768 - _e644), (_e768 + _e644), _e771) * (0.3f + (0.5f * _e789)))));
blLean = 1f;
blWide = 1f;
let _e1311 = (*p_8)[0u];
let _e1314 = (abs((_e1311 - 0.62f)) < 0.2f);
phi_3299_ = _e1314;
if _e1314 {
let _e1315 = (*p_8)[1u];
phi_3299_ = (_e1315 < _e768);
}
let _e1318 = phi_3299_;
phi_5775_ = _e1310;
if _e1318 {
param_249 = 9f;
blClear_f((&param_249));
let _e1319 = (*p_8)[0u];
let _e1322 = bent_1[0u];
let _e1324 = q_10[0u];
let _e1327 = bent_1[1u];
param_250 = vec3<f32>((((_e1319 - 0.62f) + _e1322) - _e1324), _e1327, 2f);
param_251 = vec3<f32>(0f, 0f, -1f);
param_252 = vec3<f32>(0f, -0.05f, 0f);
param_253 = vec3<f32>(0.13f, 0.11f, 0.1f);
param_254 = (_e890 + 5f);
param_255 = 0.05f;
blLump_f((&param_250), (&param_251), (&param_252), (&param_253), (&param_254), (&param_255));
param_256 = vec3<f32>(0.74f, 0.83f, 0.8f);
let _e1330 = blHue_f((&param_256));
let _e1332 = blN[1u];
let _e1336 = blCover;
phi_5775_ = mix(_e1310, (_e1330 * (0.88f + (0.12f * _e1332))), vec3(((_e1336 * 0.22f) * (1f - smoothstep(0f, 0.26f, _e819)))));
}
let _e1344 = phi_5775_;
let _e1346 = (*p_8)[1u];
let _e1349 = sin(((_e646 * 0.6f) + (_e1346 * 24f)));
let _e1351 = (*p_8)[0u];
param_257 = vec2<f32>((_e1351 * 11f), (4f + (0.02f * _e646)));
let _e1356 = noise_f((&param_257));
let _e1358 = q_10[0u];
let _e1362 = (*p_8)[1u];
let _e1366 = (*p_8)[1u];
let _e1373 = blCover;
let _e1377 = (*p_8);
let _e1379 = given.uHits;
let _e1380 = (1f - _e1379);
let _e1384 = (_e1377 - vec2<f32>(-0.22f, (-0.16f + (0.06f * _e1380))));
let _e1391 = (_e1379 * exp((-(dot(_e1384, _e1384)) / (0.004f + (0.02f * _e1380)))));
let _e1393 = given.uTexture;
let _e1396 = ((0.14f + (0.6f * _e1393)) + _e1391);
let _e1397 = (*p_8);
param_258 = (_e1397 + vec2<f32>((0.006f * _e1349), (_e646 * -0.021f)));
param_259 = 0.024f;
param_260 = 5f;
param_261 = 0.0014f;
param_262 = _e1396;
param_263 = _e644;
let _e1402 = blBubbles_f((&param_258), (&param_259), (&param_260), (&param_261), (&param_262), (&param_263));
let _e1404 = (*p_8);
param_264 = (_e1404 + vec2<f32>((_e1349 * 0.0084f), (_e646 * -0.034f)));
param_265 = 0.047f;
param_266 = 14f;
param_267 = 0.0029f;
param_268 = (_e1396 * 0.7f);
param_269 = _e644;
let _e1410 = blBubbles_f((&param_264), (&param_265), (&param_266), (&param_267), (&param_268), (&param_269));
param_270 = 0.4f;
let _e1419 = rot_f((&param_270));
let _e1420 = (*p_8);
let _e1423 = given.uTravel;
param_271 = ((_e1419 * _e1420) + vec2<f32>((0.006f * _e1423), (0.002f * _e1423)));
param_272 = 0.061f;
param_273 = 31f;
param_274 = 0.0014f;
param_275 = 0.8f;
param_276 = _e644;
let _e1428 = blBubbles_f((&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276));
let _e1431 = (*p_8)[1u];
let _e1436 = (*p_8);
param_277 = _e1436;
param_278 = vec2<f32>(-0.1f, -0.38f);
param_279 = vec2<f32>(-0.1f, 0.24f);
param_280 = _e644;
let _e1437 = blKeyed_f((&param_277), (&param_278), (&param_279), (&param_280));
let _e1439 = (((_e1344 + ((vec3<f32>(0.6f, 0.66f, 0.63f) * ((_e1402 * 0.8f) + _e1410)) * (((((((1f - smoothstep(0.2f, 0.58f, abs(_e1358))) * smoothstep(-0.62f, -0.3f, _e1362)) * (1f - smoothstep((_e716 - 0.085999995f), _e768, _e1366))) * (0.08f + (0.92f * smoothstep(0.45f, 0.75f, _e1356)))) * (1f - (0.2f * _e1373))) * (0.4f + (0.9f * _e1393))) + _e1391))) + ((vec3<f32>(0.07f, 0.08f, 0.075f) * _e1428) * (1f - smoothstep((_e716 - 0.076000005f), _e768, _e1431)))) + (vec3<f32>(0.52f, 0.57f, 0.54f) * _e1437));
let _e1440 = (*p_8)[1u];
let _e1441 = (_e1440 - _e716);
let _e1444 = (_e1441 / ((1.4f / _e643) + 0.0012f));
let _e1453 = mix(mix(_e1439, (_e1439 * vec3<f32>(0.6f, 0.72f, 0.71f)), vec3((smoothstep(-0.012f, 0f, _e1441) * 0.7f))), _e767, vec3(smoothstep((-1f / _e643), _e644, _e1441)));
phi_5796_ = _e1453;
if (_e690 > 0f) {
let _e1455 = (*p_8)[0u];
param_281 = vec2<f32>((_e1455 * 6f), 3f);
let _e1458 = noise_f((&param_281));
let _e1461 = (*p_8)[0u];
param_282 = vec2<f32>((_e1461 * 25f), 8f);
let _e1464 = noise_f((&param_282));
let _e1467 = (_e690 * ((0.028f + (0.02f * _e1458)) + (0.012f * _e1464)));
let _e1468 = (*p_8)[0u];
param_283 = vec2<f32>((_e1468 * 9f), 1f);
let _e1471 = noise_f((&param_283));
let _e1479 = (*p_8);
param_284 = (_e1479 * vec2<f32>(60f, 200f));
let _e1481 = noise_f((&param_284));
param_285 = ((vec3<f32>(0.93f, 0.95f, 0.96f) * (0.82f + (0.18f * smoothstep(-0.02f, _e1467, _e1441)))) + vec3((0.1f * (_e1481 - 0.5f))));
let _e1486 = blHue_f((&param_285));
let _e1495 = -((_e690 * (0.02f + (0.035f * _e1471))));
phi_5796_ = mix(_e1453, (_e1486 * mix(vec3<f32>(0.5f, 0.68f, 0.72f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(-0.02f, 0.005f, _e1441)))), vec3(((1f - smoothstep((_e1467 - _e644), (_e1467 + _e644), _e1441)) * smoothstep((_e1495 - _e756), _e1495, _e1441))));
}
let _e1502 = phi_5796_;
param_286 = vec3<f32>(0.965f, 0.975f, 0.955f);
let _e1503 = blHue_f((&param_286));
return mix(_e1502, _e1503, vec3(((exp((-(_e1444) * _e1444)) * 0.8f) * (1f - _e690))));
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var phi_5842_: vec3<f32>;
var phi_5841_: vec3<f32>;
let _e519 = given.uVar;
phi_5842_ = vec3<f32>(0f, 0f, 0f);
if (_e519 < 0.5f) {
let _e521 = (*p_9);
param_287 = _e521;
let _e522 = blSplit_f((&param_287));
phi_5842_ = _e522;
}
let _e524 = phi_5842_;
phi_5841_ = _e524;
if (_e519 >= 0.5f) {
let _e526 = (*p_9);
param_288 = _e526;
let _e527 = blBeneath_f((&param_288));
phi_5841_ = _e527;
}
let _e529 = phi_5841_;
let _e531 = given.uTone;
return (_e529 * (0.93f + (0.12f * _e531)));
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_289: f32;
var phi_5843_: f32;
let _e519 = given.uStand[0u];
param_289 = _e519;
let _e520 = rot_f((&param_289));
let _e521 = (*p_10);
(*p_10) = (_e520 * _e521);
let _e525 = given.uBend[0u];
if (_e525 > 1.5f) {
let _e527 = (6.2831855f / _e525);
let _e528 = (*p_10);
let _e529 = length(_e528);
if (_e529 > 0.00001f) {
let _e532 = (*p_10)[1u];
let _e534 = (*p_10)[0u];
phi_5843_ = atan2(_e532, _e534);
} else {
phi_5843_ = 0f;
}
let _e537 = phi_5843_;
let _e544 = abs(((_e537 - (floor((_e537 / _e527)) * _e527)) - (3.1415927f / _e525)));
(*p_10) = (vec2<f32>(cos(_e544), sin(_e544)) * _e529);
}
let _e551 = given.uBend[1u];
let _e553 = (*p_10);
let _e554 = (*p_10);
let _e559 = (*p_10);
(*p_10) = (_e559 * max(0.2f, (1f + ((0.55f * _e551) * dot(_e553, _e554)))));
let _e563 = given.uBend[2u];
let _e566 = (*p_10)[1u];
let _e569 = given.uTime;
let _e573 = (*p_10)[1u];
let _e581 = (*p_10)[0u];
let _e586 = (*p_10)[0u];
let _e595 = (*p_10);
(*p_10) = (_e595 + (vec2<f32>((sin(((_e566 * 9f) + (_e569 * 0.53f))) + (0.6f * sin(((_e573 * 21f) - (_e569 * 0.71f))))), (sin(((_e581 * 8f) - (_e569 * 0.47f))) + (0.6f * sin(((_e586 * 19f) + (_e569 * 0.67f)))))) * (0.02f * _e563)));
let _e597 = (*p_10);
let _e600 = given.uStand[3u];
let _e604 = given.uStand;
return ((_e597 / vec2(_e600)) + _e604.yz);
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
var phi_5675_: vec2<f32>;
var phi_5676_: vec3<f32>;
blLean = 1f;
blWide = 1f;
blSide = 1f;
blSea = 0f;
let _e524 = gl_FragCoord_1[0u];
let _e527 = given.uRes[1u];
let _e529 = gl_FragCoord_1[1u];
let _e531 = gl_FragCoord_1;
let _e536 = vec4<f32>(_e524, (_e527 - _e529), _e531.z, _e531.w).xy;
let _e538 = given.uRes;
let _e542 = ((_e536 - (_e538 * 0.5f)) / vec2(_e527));
let _e544 = given.uSize;
let _e547 = (_e542 / vec2((0.5f + _e544)));
let _e549 = given.uWorld;
let _e550 = (_e549 > 0.5f);
phi_5675_ = _e547;
if _e550 {
param_290 = _e547;
let _e551 = worldStand_f((&param_290));
phi_5675_ = _e551;
}
let _e553 = phi_5675_;
param_291 = _e553;
let _e554 = render_f((&param_291));
let _e555 = max(_e554, vec3<f32>(0f, 0f, 0f));
phi_5676_ = _e555;
if _e550 {
param_292 = _e555;
param_293 = _e542;
let _e556 = worldColour_f((&param_292), (&param_293));
phi_5676_ = _e556;
}
let _e558 = phi_5676_;
param_294 = _e558;
let _e560 = given.uHue;
param_295 = _e560;
let _e561 = hueShift_f((&param_294), (&param_295));
param_296 = _e561;
let _e562 = grade_f((&param_296));
let _e564 = given.uTime;
param_297 = (_e536 + vec2((fract(_e564) * 91.7f)));
let _e569 = hash21_f((&param_297));
let _e574 = clamp((_e562 + vec3(((_e569 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e574.x, _e574.y, _e574.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
