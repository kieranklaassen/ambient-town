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
var<private> ifV: f32;
var<private> ifSz: f32;
var<private> ifCell: f32;
var<private> ifLen: f32;
var<private> ifThick: f32;
var<private> ifStep: f32;
var<private> ifSharp: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> ifPX: vec3<f32>;
var<private> ifQX: vec3<f32>;
var<private> ifPY: vec3<f32>;
var<private> ifQY: vec3<f32>;
var<private> ifS: vec3<f32>;
var<private> ifT: vec3<f32>;
var<private> ifB: vec3<f32>;
var<private> ifBx: vec3<f32>;
var<private> ifBy: vec3<f32>;
var<private> ifGel: vec3<f32>;
var<private> ifDye: vec4<f32>;
var<private> ifThrough: vec3<f32>;
var<private> ifSun: vec2<f32>;
var<private> ifPx: f32;
var<private> ifBlur: f32;
var<private> ifShade: f32;
var<private> ifInk: vec3<f32>;
var<private> ifCov: f32;
var<private> ifLoft: vec3<f32>;
var<private> ifX: vec4<f32>;
var<private> ifZ: vec4<f32>;
var<private> ifA: vec4<f32>;
var<private> ifTopMost: f32;
var<private> ifSlim: f32;
var<private> ifAt: vec2<f32>;
var<private> ifLean: vec2<f32>;
var<private> ifWt: vec4<f32>;
var<private> ifE: f32;
var<private> ifGE: vec2<f32>;
var<private> ifWarp: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e494 = (*p);
(*p) = fract((_e494 * vec2<f32>(105.354f, 406.228f)));
let _e497 = (*p);
let _e498 = (*p);
let _e501 = (*p);
(*p) = (_e501 + vec2(dot(_e497, (_e498 + vec2<f32>(47.04f, 47.04f)))));
let _e505 = (*p)[0u];
let _e507 = (*p)[1u];
return fract((_e505 * _e507));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e494 = (*c);
let _e502 = (*c)[2u];
let _e506 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e494.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e506)) * _e502);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e496 = (*c_1);
let _e501 = (*c_1);
let _e507 = (*c_1)[2u];
let _e509 = (*c_1)[1u];
let _e512 = mix(vec4<f32>(_e496.z, _e496.y, -1f, 0.6666667f), vec4<f32>(_e501.y, _e501.z, 0f, -0.33333334f), vec4(step(_e507, _e509)));
q = _e512;
let _e515 = (*c_1)[0u];
let _e520 = (*c_1)[0u];
let _e525 = q[0u];
let _e526 = (*c_1)[0u];
r = mix(vec4<f32>(_e512.x, _e512.y, _e512.w, _e515), vec4<f32>(_e520, _e512.y, _e512.z, _e512.x), vec4(step(_e525, _e526)));
let _e531 = r[0u];
let _e533 = r[3u];
let _e535 = r[1u];
let _e537 = (_e531 - min(_e533, _e535));
let _e539 = r[2u];
let _e540 = r[3u];
let _e541 = r[1u];
let _e548 = r[0u];
let _e551 = r[0u];
return vec3<f32>(abs((_e539 + ((_e540 - _e541) / ((6f * _e537) + 0.000001f)))), (_e537 / (_e548 + 0.000001f)), _e551);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5705_: bool;
let _e498 = given.uCalm;
let _e499 = (_e498 <= 0f);
phi_5705_ = _e499;
if _e499 {
let _e501 = given.uPull;
phi_5705_ = (_e501 <= 0f);
}
let _e504 = phi_5705_;
if _e504 {
let _e505 = (*c_2);
return _e505;
}
let _e506 = (*c_2);
param = _e506;
let _e507 = gradeToHsv_f((&param));
h = _e507;
let _e509 = given.uArcMid;
let _e511 = given.uArcWide;
let _e513 = h[0u];
let _e521 = h[1u];
let _e524 = h[2u];
param_1 = vec3<f32>(fract((_e509 + (_e511 * sin((6.2831855f * (_e513 - 0.32f)))))), (_e521 * 0.9f), _e524);
let _e526 = gradeToRgb_f((&param_1));
let _e527 = (*c_2);
let _e529 = given.uPull;
(*c_2) = mix(_e527, _e526, vec3(_e529));
let _e532 = (*c_2);
let _e534 = (*c_2);
(*c_2) = mix(_e534, vec3(dot(_e532, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e498));
let _e538 = min(_e498, 0.5f);
let _e539 = (*c_2);
return ((_e539 * (1f - (0.2f * _e538))) + vec3((0.024f * _e538)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e495 = (*turn);
let _e496 = (_e495 * 6.2831855f);
let _e497 = cos(_e496);
let _e498 = (*c_3);
let _e500 = (*c_3);
let _e505 = (*c_3);
return (((_e498 * _e497) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e500) * sin(_e496))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e505)) * (1f - _e497)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e494 = (*c_4);
return dot(_e494, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6134_: f32;
var phi_6135_: vec3<f32>;
var phi_6136_: f32;
let _e498 = (*c_5);
let _e502 = given.uTouch[0u];
(*c_5) = (min(_e498, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e502)));
let _e506 = (*c_5);
let _e509 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e506, vec3((1f + (select(1.1f, 0.7f, (_e509 < 0f)) * _e509)))), vec3<f32>(0f, 0f, 0f));
let _e517 = (*c_5);
param_2 = _e517;
let _e518 = worldLight_f((&param_2));
let _e521 = given.uTouch[3u];
phi_6134_ = _e518;
if (_e521 > 0f) {
let _e523 = (*c_5);
(*c_5) = max((_e523 + vec3((_e521 * (1f - (2f * min(_e518, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e531 = (*c_5);
param_3 = _e531;
let _e532 = worldLight_f((&param_3));
phi_6134_ = _e532;
}
let _e534 = phi_6134_;
let _e536 = given.uToned;
if (_e536 > 0f) {
let _e538 = clamp(_e534, 0f, 1f);
if (_e538 < 0.5f) {
let _e542 = given.uTones[0i];
let _e545 = given.uTones[1i];
phi_6135_ = mix(_e542, _e545, vec3(smoothstep(0f, 0.5f, _e538)));
} else {
let _e551 = given.uTones[1i];
let _e554 = given.uTones[2i];
phi_6135_ = mix(_e551, _e554, vec3(smoothstep(0.5f, 1f, _e538)));
}
let _e559 = phi_6135_;
let _e560 = (*c_5);
(*c_5) = mix(_e560, _e559, vec3(_e536));
}
let _e563 = (*c_5);
param_4 = _e563;
let _e564 = worldLight_f((&param_4));
let _e566 = (*c_5);
let _e569 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e564), _e566, vec3((1f + (select(1.2f, 1f, (_e569 < 0f)) * _e569)))), vec3<f32>(0f, 0f, 0f));
let _e579 = given.uMist[3u];
if (_e579 > 0f) {
let _e582 = (*p_1)[1u];
let _e584 = clamp((0.5f + _e582), 0f, 1f);
let _e586 = given.uMistFrom;
if (_e586 < 0f) {
phi_6136_ = mix(1f, (1f - _e584), -(_e586));
} else {
phi_6136_ = mix(1f, _e584, _e586);
}
let _e593 = phi_6136_;
let _e594 = (*c_5);
let _e596 = given.uMist;
(*c_5) = mix(_e594, _e596.xyz, vec3(clamp((_e579 * mix(1f, (1.4f * _e593), abs(_e586))), 0f, 1f)));
}
let _e605 = (*c_5);
let _e607 = given.uEdge;
let _e608 = (*p_1);
return (_e605 * (1f - (_e607 * smoothstep(0.3f, 1.05f, length((_e608 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ifStrips_f(r_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e494 = (*r_1);
let _e496 = (*r_1);
let _e501 = (_e494.xz / vec2((length(_e496.xz) + 0.001f)));
let _e510 = (*r_1)[1u];
let _e513 = (*r_1)[1u];
return ((((vec3<f32>(2.6f, 2.5f, 2.35f) * smoothstep(0.88f, 0.97f, dot(_e501, vec2<f32>(-0.94f, -0.34f)))) + (vec3<f32>(1.3f, 1.45f, 1.6f) * smoothstep(0.93f, 0.97f, dot(_e501, vec2<f32>(0.96f, 0.28f))))) * smoothstep(-0.75f, -0.45f, _e510)) * (1f - smoothstep(0.5f, 0.75f, _e513)));
}
fn ifStudio_f(r_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h_1: vec2<f32>;
var s: vec2<f32>;
var g: vec4<f32>;
let _e497 = (*r_2);
let _e499 = (*r_2);
let _e504 = (_e497.xz / vec2((length(_e499.xz) + 0.001f)));
h_1 = _e504;
let _e506 = (*r_2)[1u];
let _e513 = (*r_2);
let _e515 = (*r_2)[1u];
s = (abs(((_e513.xz / vec2(max(_e515, 0.05f))) - vec2<f32>(-0.8f, 0.5f))) - vec2<f32>(0.7f, 0.5f));
let _e524 = given.uOwn[6i];
let _e530 = s[0u];
let _e532 = s[1u];
let _e537 = (*r_2)[1u];
let _e541 = (*r_2)[1u];
let _e544 = given.uDrone;
let _e546 = given.uPad;
let _e548 = given.uTexture;
let _e550 = given.uPhrase;
let _e553 = h_1[0u];
let _e556 = h_1[1u];
g = (vec4<f32>(_e544, _e546, _e548, _e550) * exp(((((vec4<f32>(-0.589f, -0.951f, 0.001f, 0.952f) * _e553) + (vec4<f32>(0.808f, -0.31f, -1f, -0.307f) * _e556)) * 4f) - vec4<f32>(4f, 4f, 4f, 4f))));
let _e565 = given.uKind[0i];
let _e568 = g[0u];
let _e572 = given.uKind[1i];
let _e575 = g[1u];
let _e580 = given.uKind[2i];
let _e583 = g[2u];
let _e588 = given.uKind[3i];
let _e591 = g[3u];
let _e596 = given.uKind[4i];
let _e599 = given.uHits;
let _e601 = given.uCue;
let _e611 = given.uEnergy;
return ((vec3((0.02f + (0.12f * (1f - smoothstep(0f, 0.5f, abs(_e506)))))) + (((vec3<f32>(1f, 0.98f, 0.95f) * (2.6f - (2.2f * max(_e524, 0f)))) * (1f - smoothstep(-0.05f, 0.15f, max(_e530, _e532)))) * smoothstep(0.05f, 0.15f, _e537))) + ((((((((_e565 * _e565) * _e568) + ((_e572 * _e572) * _e575)) + ((_e580 * _e580) * _e583)) + ((_e588 * _e588) * _e591)) + (((_e596 * _e596) * max(_e599, _e601)) * exp(((4f * dot(_e504, vec2<f32>(0.587f, 0.81f))) - 4f)))) * (0.5f + (1.8f * _e611))) * exp((((0.22f - _e541) * (_e541 - 0.22f)) * 15f))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e499 = (*p_2);
let _e500 = floor(_e499);
let _e501 = (*p_2);
let _e502 = fract(_e501);
f = ((_e502 * _e502) * (vec2<f32>(3f, 3f) - (_e502 * 2f)));
param_5 = _e500;
let _e507 = hash21_f((&param_5));
param_6 = (_e500 + vec2<f32>(1f, 0f));
let _e509 = hash21_f((&param_6));
let _e511 = f[0u];
param_7 = (_e500 + vec2<f32>(0f, 1f));
let _e514 = hash21_f((&param_7));
param_8 = (_e500 + vec2<f32>(1f, 1f));
let _e516 = hash21_f((&param_8));
let _e517 = f[0u];
let _e520 = f[1u];
return mix(mix(_e507, _e509, _e511), mix(_e514, _e516, _e517), _e520);
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e496 = (*b);
let _e497 = (*a);
let _e500 = (*k);
let _e503 = clamp((0.5f + ((0.5f * (_e496 - _e497)) / _e500)), 0f, 1f);
let _e504 = (*b);
let _e505 = (*a);
let _e507 = (*k);
return (mix(_e504, _e505, _e503) - ((_e507 * _e503) * (1f - _e503)));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e496 = (*p_3);
param_9 = _e496;
let _e497 = hash21_f((&param_9));
let _e498 = (*p_3);
param_10 = ((_e498 + vec2(_e497)) + vec2<f32>(17.3f, 17.3f));
let _e502 = hash21_f((&param_10));
return vec2<f32>(_e497, _e502);
}
fn ifPool_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var g_1: vec2<f32>;
var id: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var phi_5974_: f32;
var phi_5975_: f32;
var phi_5976_: f32;
let _e499 = (*q_1)[0u];
let _e500 = (*q_1)[0u];
let _e505 = (*q_1)[1u];
let _e506 = (*q_1)[1u];
let _e510 = (*q_1)[0u];
let _e512 = (*q_1)[1u];
let _e515 = (*q_1)[0u];
let _e517 = (*q_1)[0u];
let _e519 = (*q_1)[0u];
let _e521 = ((((1f - ((_e499 * _e500) * 2f)) - ((_e505 * _e506) * 2.5f)) - ((0.5f * _e510) * _e512)) - (((0.5f * _e515) * _e517) * _e519));
let _e524 = given.uOwn[1i];
phi_5974_ = _e521;
if (_e524 < 0f) {
let _e526 = (*q_1)[0u];
let _e527 = (*q_1)[0u];
let _e531 = (*q_1)[1u];
let _e532 = (*q_1)[1u];
phi_5974_ = mix(_e521, ((1f - ((_e526 * _e527) * 1.7f)) - ((_e531 * _e532) * 14f)), -(_e524));
}
let _e539 = phi_5974_;
let _e542 = given.uOwn[6i];
phi_5975_ = _e539;
if (_e542 > 0f) {
phi_5975_ = mix(_e539, max(_e539, 1f), _e542);
}
let _e547 = phi_5975_;
phi_5976_ = _e547;
if (_e542 < 0f) {
let _e549 = (*q_1);
g_1 = (_e549 * vec2<f32>(2.7777777f, 3.2258065f));
let _e552 = g_1[1u];
let _e553 = floor(_e552);
let _e561 = g_1[0u];
g_1[0u] = (_e561 + ((0.5f * (_e553 - (floor((_e553 / 2f)) * 2f))) + 0.2f));
let _e563 = g_1;
let _e564 = floor(_e563);
id = _e564;
param_11 = _e564;
let _e567 = hash22_f((&param_11));
let _e570 = (((_e563 - _e564) - vec2<f32>(0.5f, 0.5f)) - ((_e567 - vec2<f32>(0.5f, 0.5f)) * 0.12f));
let _e573 = id[1u];
param_12 = (_e564 + vec2<f32>(5f, 5f));
let _e584 = hash21_f((&param_12));
let _e587 = length((((_e564 + vec2<f32>(0.5f, 0.5f)) - vec2<f32>(((0.5f * (_e573 - (floor((_e573 / 2f)) * 2f))) + 0.2f), 0f)) * vec2<f32>(0.36f, 0.31f)));
let _e590 = ((0.3f + (0.2f * _e584)) * (1f - smoothstep(0.6f, 0.78f, _e587)));
phi_5976_ = mix(_e547, (((5f * ((_e590 * _e590) - dot(_e570, _e570))) - 0.05f) - (0.4f * smoothstep(0.7f, 0.8f, _e587))), -(_e542));
}
let _e602 = phi_5976_;
return _e602;
}
fn ifFluidD_f(q_2: ptr<function, vec3<f32>>) -> f32 {
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var phi_5977_: f32;
var phi_5978_: f32;
var phi_5981_: f32;
var phi_5982_: f32;
var phi_3762_: bool;
let _e498 = (*q_2);
param_13 = _e498.xz;
let _e500 = ifPool_f((&param_13));
if (_e500 < 0f) {
let _e503 = (*q_2)[1u];
return (_e503 - (_e500 * 0.2f));
}
let _e509 = given.uOwn[6i];
let _e514 = (_e500 / ((_e500 + 0.05f) + (0.4f * max(-(_e509), 0f))));
let _e516 = (*q_2)[1u];
let _e517 = ifE;
let _e518 = ifGE;
let _e519 = (*q_2);
let _e521 = ifAt;
let _e530 = (*q_2)[1u];
let _e534 = (1f / (1f + (2.6f * max(_e530, 0f))));
let _e535 = (*q_2);
let _e537 = ifLean;
let _e540 = (_e535.xz - (_e537 * (1f - _e534)));
let _e541 = ifWarp;
let _e544 = ifStep;
let _e545 = ifStep;
let _e548 = (((_e540 + _e541) * mat2x2<f32>(vec2<f32>(0.945f, 0.327f), vec2<f32>(-0.327f, 0.945f))) / vec2<f32>(_e544, (_e545 * 1.7320508f)));
let _e555 = (((floor(_e548) + vec2<f32>(0.5f, 0.5f)) - _e548) * vec2<f32>(1f, 1.7320508f));
let _e556 = ((floor((_e548 + vec2<f32>(0.5f, 0.5f))) - _e548) * vec2<f32>(1f, 1.7320508f));
let _e563 = ifStep;
let _e564 = ((mat2x2<f32>(vec2<f32>(0.945f, 0.327f), vec2<f32>(-0.327f, 0.945f)) * select(_e556, _e555, vec2((dot(_e555, _e555) < dot(_e556, _e556))))) * _e563);
let _e565 = ifE;
let _e566 = ifGE;
let _e568 = ifAt;
let _e571 = ifE;
let _e576 = (_e565 * (1f + clamp((dot(_e566, ((_e540 + _e564) - _e568)) / (_e571 + 0.02f)), -0.6f, 0.25f)));
let _e578 = length(_e564);
let _e581 = ifStep;
let _e582 = ifStep;
let _e586 = max((1f - (((4f * _e578) * _e578) / (_e581 * _e582))), 0f);
let _e592 = ((_e516 - (_e514 * (0.04f + (0.14f * max((_e517 + dot(_e518, (_e519.xz - _e521))), 0f))))) - ((((0.035f * _e514) * smoothstep(0.07f, 0.3f, _e576)) * _e586) * _e586));
let _e596 = ((((0.5f * _e514) * _e576) * smoothstep(0.1f, 0.42f, _e576)) - 0.03f);
let _e598 = ifSharp;
phi_5977_ = _e596;
if (_e598 != 0f) {
let _e600 = ifSharp;
let _e603 = ifSharp;
phi_5977_ = (_e596 * (1f + (select(0.6f, 0.5f, (_e600 > 0f)) * _e603)));
}
let _e608 = phi_5977_;
let _e609 = max(_e608, 0.004f);
let _e611 = (max(_e592, 0f) / _e609);
let _e612 = (1f - _e611);
let _e613 = ifStep;
let _e618 = ifSlim;
let _e622 = (((((0.34f * _e613) * smoothstep(0f, 0.17f, _e609)) * _e612) * mix(1f, _e612, _e618)) * mix(1f, _e534, 0.6f));
let _e623 = ifSharp;
phi_5978_ = _e622;
if (_e623 > 0f) {
let _e625 = ifSharp;
phi_5978_ = (_e622 * (1f - (0.35f * _e625)));
}
let _e630 = phi_5978_;
let _e631 = ifSharp;
phi_5981_ = _e630;
if (_e631 < 0f) {
let _e633 = ifStep;
let _e642 = ifSharp;
phi_5981_ = mix(_e630, (((0.44f * _e633) * smoothstep(0f, 0.1f, _e609)) * sqrt(max((1f - (_e611 * _e611)), 0f))), -(_e642));
}
let _e646 = phi_5981_;
if (_e592 < _e609) {
phi_5982_ = ((_e578 - _e646) * 0.95f);
} else {
phi_5982_ = length(vec2<f32>(_e578, (_e592 - _e609)));
}
let _e654 = phi_5982_;
let _e657 = given.uOwn[2i];
let _e667 = ifE;
param_14 = (((_e654 * (1f - (0.4f * abs(_e657)))) - 0.002f) + (0.06f * (1f - smoothstep(0f, 0.08f, _e596))));
param_15 = (_e592 * 0.9f);
param_16 = ((0.025f * smoothstep(0.1f, 0.3f, _e667)) + 0.001f);
let _e671 = smin_f((&param_14), (&param_15), (&param_16));
let _e672 = ifStep;
let _e675 = ifStep;
let _e678 = (*q_2)[1u];
let _e680 = ifE;
let _e682 = ifSharp;
let _e691 = given.uOwn[1i];
let _e692 = (_e691 < 0f);
phi_3762_ = _e692;
if !(_e692) {
let _e696 = given.uOwn[5i];
phi_3762_ = (_e696 > 0f);
}
let _e699 = phi_3762_;
return min(_e671, max(max(((0.75f * _e672) - _e578), (0.3f * _e675)), ((0.5f * ((_e678 - 0.07f) - ((0.55f * _e680) * (1f + (0.5f * max(_e682, 0f)))))) * select(1f, 0.7f, _e699))));
}
fn ifPull_f(at: ptr<function, vec2<f32>>) {
var a_1: vec4<f32>;
let _e496 = (*at)[0u];
let _e497 = ifX;
let _e499 = (vec4(_e496) - _e497);
let _e501 = (*at)[1u];
let _e502 = ifZ;
let _e504 = (vec4(_e501) - _e502);
let _e509 = (vec4<f32>(1f, 1f, 1f, 1f) + (((_e499 * _e499) + (_e504 * _e504)) * vec4<f32>(12f, 18f, 30f, 32f)));
let _e510 = (vec4<f32>(1f, 1f, 1f, 1f) / _e509);
let _e511 = ifA;
let _e513 = ((_e511 * _e510) * _e510);
a_1 = _e513;
let _e515 = ((vec4<f32>(-48f, -72f, -120f, -128f) / _e509) * _e513);
let _e517 = a_1[0u];
let _e519 = a_1[1u];
let _e522 = a_1[2u];
let _e525 = a_1[3u];
let _e526 = (((_e517 + _e519) + _e522) + _e525);
let _e527 = (*at);
ifAt = _e527;
ifLean = (vec2<f32>(dot(_e513, _e499), dot(_e513, _e504)) / vec2((0.1f + _e526)));
ifWt = _e513;
let _e536 = given.uOwn[2i];
if (_e536 > 0f) {
let _e540 = ifLean[1u];
let _e543 = ifLean[0u];
let _e546 = ifLean;
ifLean = (_e546 + (vec2<f32>(-(_e540), _e543) * (_e536 * 2f)));
}
if (_e536 < 0f) {
let _e551 = ifLean;
ifLean = (_e551 * (1f + (2.8f * _e536)));
}
let _e553 = (*at);
let _e555 = ifX[1u];
let _e557 = ifZ[1u];
let _e562 = given.uHits;
let _e566 = (length((_e553 - vec2<f32>(_e555, _e557))) - (0.5f * (1f - clamp(_e562, 0f, 1f))));
let _e575 = (_e526 + (((1.2f * _e562) * (1f - _e562)) * exp(((_e566 * -8f) * (_e566 * 8f)))));
let _e578 = (1f / (1f + (0.3f * _e575)));
ifE = (_e575 * _e578);
ifGE = ((vec2<f32>(dot(_e515, _e499), dot(_e515, _e504)) * _e578) * _e578);
let _e585 = (*at);
ifWarp = (sin(((_e585.yx * 7f) + vec2<f32>(0f, 1.7f))) * 0.022f);
return;
}
fn ifDishH_f(r_3: ptr<function, f32>) -> f32 {
let _e494 = (*r_3);
let _e499 = given.uOwn[6i];
let _e503 = (*r_3);
let _e509 = given.uOwn[5i];
return ((((0.2f * smoothstep(0.75f, 1.12f, _e494)) * (1f - max(_e499, 0f))) - (0.24f * smoothstep(1.13f, 1.2f, _e503))) * (1f - (0.85f * max(_e509, 0f))));
}
fn ifTurn_f() -> f32 {
let _e494 = given.uCue;
return ((4f * _e494) * (1f - _e494));
}
fn ifCrowns_f() {
let _e494 = given.uTime;
let _e495 = (_e494 * 0.017f);
ifX = (vec4<f32>(-0.16f, 0.28f, 0.17f, -0.3f) + (sin(((vec4<f32>(2f, 2.3f, 2.6f, 2.9f) * _e495) + vec4<f32>(0f, 2.1f, 4.2f, 6.3f))) * 0.045f));
ifZ = (vec4<f32>(0.02f, 0.16f, -0.3f, -0.33f) + (cos(((vec4<f32>(1.7f, 1.9f, 2.2f, 2.4f) * _e495) + vec4<f32>(0f, 1.3f, 2.6f, 3.9f))) * 0.045f));
let _e508 = given.uOwn[0i];
ifStep = (0.118f * exp2((0.8f * _e508)));
let _e514 = given.uOwn[7i];
ifSharp = _e514;
let _e517 = given.uOwn[1i];
if (_e517 > 0f) {
let _e521 = (vec3<f32>(0.6f, 2.694f, 4.789f) + vec3((0.02f * _e494)));
let _e522 = ifX;
let _e524 = (cos(_e521) * 0.4f);
let _e529 = vec4(_e517);
ifX = mix(_e522, vec4<f32>(0f, _e524.x, _e524.y, _e524.z), _e529);
let _e531 = ifZ;
let _e533 = (sin(_e521) * 0.4f);
ifZ = mix(_e531, vec4<f32>(0f, _e533.x, _e533.y, _e533.z), _e529);
}
if (_e517 < 0f) {
let _e540 = ifX;
let _e542 = vec4(-(_e517));
ifX = mix(_e540, vec4<f32>(-0.16f, 0.2f, 0.52f, -0.5f), _e542);
let _e544 = ifZ;
ifZ = mix(_e544, (sin(((vec4<f32>(5f, 4.2f, 4.6f, 5.4f) * _e495) + vec4<f32>(0f, 2f, 4f, 1f))) * 0.03f), _e542);
}
let _e551 = given.uDrone;
let _e553 = given.uPad;
let _e555 = given.uTexture;
let _e557 = given.uPhrase;
let _e559 = given.uKeys;
let _e561 = given.uMic;
ifA = (vec4<f32>(0.5f, 0.16f, 0.02f, 0.02f) + (vec4<f32>(0.5f, 0.68f, 0.75f, 0.75f) * sqrt(clamp(vec4<f32>(_e551, _e553, _e555, max(_e557, max(_e559, _e561))), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f)))));
let _e569 = ifTurn_f();
let _e572 = ifA;
ifA = (_e572 * (1f - (0.85f * _e569)));
let _e575 = ifA[0u];
let _e577 = ifA[1u];
let _e580 = ifA[2u];
let _e582 = ifA[3u];
let _e587 = given.uHits;
let _e589 = ((1.4f * max(max(_e575, _e577), max(_e580, _e582))) + (0.3f * _e587));
let _e594 = ifSharp;
ifTopMost = (0.07f + (((0.62f * _e589) / (1f + (0.3f * _e589))) * (1f + (0.5f * max(_e594, 0f)))));
let _e601 = given.uTone;
let _e604 = given.uHigh;
let _e608 = given.uMid;
ifSlim = mix(0.2f, 0.75f, clamp((((0.35f * _e601) + (0.5f * _e604)) + (0.3f * _e608)), 0f, 1f));
return;
}
fn ifFluid_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var s_1: vec2<f32>;
var ro: vec3<f32>;
var rd: vec3<f32>;
var q_3: vec3<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var q_4: vec3<f32>;
var param_25: f32;
var q_5: vec3<f32>;
var f_1: vec4<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var n: vec3<f32>;
var param_30: f32;
var param_31: f32;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var r_4: vec3<f32>;
var param_36: vec2<f32>;
var param_37: vec3<f32>;
var param_38: vec2<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec2<f32>;
var a_2: vec3<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec3<f32>;
var param_45: vec2<f32>;
var phi_5984_: f32;
var phi_5983_: f32;
var phi_5994_: f32;
var phi_5993_: f32;
var phi_4192_: bool;
var phi_4199_: bool;
var phi_4213_: bool;
var phi_5985_: i32;
var phi_5986_: i32;
var phi_6023_: f32;
var phi_6014_: f32;
var phi_5997_: f32;
var phi_5988_: f32;
var phi_5987_: i32;
var phi_6009_: f32;
var phi_6084_: f32;
var phi_6083_: f32;
var phi_6008_: f32;
var phi_6131_: f32;
var phi_6130_: f32;
var phi_6129_: f32;
var phi_6082_: f32;
var phi_6022_: f32;
var phi_6013_: f32;
var local: f32;
var phi_4394_: bool;
var phi_6034_: f32;
var phi_6033_: i32;
var phi_6037_: f32;
var phi_6045_: bool;
var phi_6036_: f32;
var phi_6044_: bool;
var phi_6035_: f32;
var phi_6039_: vec3<f32>;
var phi_6038_: vec3<f32>;
var phi_6062_: vec3<f32>;
var phi_6056_: vec3<f32>;
var phi_6067_: f32;
var phi_6089_: f32;
var phi_6091_: vec3<f32>;
var phi_6103_: vec3<f32>;
var phi_6102_: vec3<f32>;
var phi_6065_: f32;
var phi_6051_: i32;
var phi_6064_: f32;
var phi_6101_: vec3<f32>;
var phi_6109_: vec3<f32>;
var phi_6122_: vec3<f32>;
var phi_6110_: vec3<f32>;
var phi_6123_: vec3<f32>;
var phi_6124_: vec3<f32>;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
ifCrowns_f();
let _e535 = given.uOwn[5i];
let _e536 = max(_e535, 0f);
let _e541 = given.uOwn[3i];
let _e542 = max(_e541, 0f);
let _e544 = max(-(_e541), 0f);
let _e547 = given.uOwn[6i];
let _e548 = max(_e547, 0f);
phi_5984_ = 0.866f;
phi_5983_ = 0.5f;
if (_e535 != 0f) {
let _e551 = mix(mix(0.5f, 0.23f, _e536), 0.985f, max(-(_e535), 0f));
phi_5984_ = sqrt((1f - (_e551 * _e551)));
phi_5983_ = _e551;
}
let _e556 = phi_5984_;
let _e558 = phi_5983_;
let _e561 = given.uRes[0u];
let _e564 = given.uRes[1u];
let _e568 = (2.3f * clamp(((_e561 / _e564) * 0.6666667f), 0.48f, 1f));
let _e569 = (*p_4);
s_1 = (_e569 - vec2<f32>(-0.03f, -0.03f));
let _e572 = given.uTime;
let _e578 = vec3<f32>((0.12f * sin((_e572 * 0.021f))), (2.75f * _e558), (-2.75f * _e556));
ro = _e578;
let _e580 = s_1[0u];
let _e582 = s_1[1u];
let _e587 = s_1[1u];
rd = normalize(vec3<f32>(_e580, ((_e582 * _e556) - (_e568 * _e558)), ((_e568 * _e556) + (_e587 * _e558))));
let _e593 = rd[1u];
let _e594 = rd[1u];
rd[1u] = min(_e594, -0.02f);
let _e597 = (min(_e564, 700f) * _e568);
let _e598 = (0.7f / _e597);
let _e600 = ro[1u];
let _e602 = rd[1u];
let _e603 = ((-0.04f - _e600) / _e602);
let _e608 = ro[1u];
let _e610 = rd[1u];
let _e611 = (((0.22f - max((0.16f * _e536), (0.169f * _e548))) - _e608) / _e610);
let _e612 = rd;
let _e613 = _e612.xz;
let _e614 = dot(_e613, _e613);
let _e615 = _e578.xz;
let _e616 = dot(_e615, _e613);
let _e621 = given.uOwn[1i];
let _e626 = ((_e616 * _e616) - (_e614 * (dot(_e615, _e615) - select(0.36f, 0.6f, (_e621 != 0f)))));
phi_5993_ = _e611;
if (_e626 > 0f) {
let _e628 = -(_e616);
let _e629 = sqrt(_e626);
let _e631 = ((_e628 - _e629) / _e614);
let _e634 = ifTopMost;
let _e635 = ro[1u];
let _e637 = rd[1u];
let _e638 = ((_e634 - _e635) / _e637);
phi_5994_ = _e611;
if ((_e631 < _e611) && (((_e628 + _e629) / _e614) > _e638)) {
phi_5994_ = max(_e631, _e638);
}
let _e644 = phi_5994_;
phi_5993_ = _e644;
}
let _e646 = phi_5993_;
let _e649 = given.uOwn[2i];
let _e650 = (_e649 != 0f);
phi_4192_ = _e650;
if !(_e650) {
phi_4192_ = (_e621 < 0f);
}
let _e654 = phi_4192_;
phi_4199_ = _e654;
if !(_e654) {
phi_4199_ = (_e535 > 0f);
}
let _e658 = phi_4199_;
let _e659 = (_e626 <= 0f);
phi_4213_ = _e659;
if _e659 {
phi_4213_ = (((_e536 > 0f) && (_e593 > -0.02f)) || (_e548 == 1f));
}
let _e666 = phi_4213_;
if _e666 {
phi_5986_ = 1i;
} else {
if _e658 {
phi_5985_ = 38i;
} else {
phi_5985_ = select(21i, 34i, (_e547 < 0f));
}
let _e670 = phi_5985_;
phi_5986_ = _e670;
}
let _e672 = phi_5986_;
phi_6023_ = 0f;
phi_6014_ = 0f;
phi_5997_ = 9f;
phi_5988_ = _e646;
phi_5987_ = 0i;
loop {
let _e674 = phi_6023_;
let _e676 = phi_6014_;
let _e678 = phi_5997_;
let _e680 = phi_5988_;
let _e682 = phi_5987_;
local = _e680;
phi_6082_ = _e678;
phi_6022_ = _e674;
phi_6013_ = _e676;
if (_e682 < _e672) {
let _e684 = rd;
let _e686 = (_e578 + (_e684 * _e680));
q_3 = _e686;
param_17 = _e686.xz;
let _e688 = ifPool_f((&param_17));
let _e691 = q_3[1u];
let _e692 = q_3;
param_18 = length(_e692.xz);
let _e695 = ifDishH_f((&param_18));
let _e696 = (_e691 - _e695);
let _e697 = q_3;
let _e702 = (max((length(_e697.xz) - 0.71f), 0f) + 0.05f);
local_1 = _e696;
phi_6009_ = _e702;
if (_e621 < 0f) {
let _e705 = q_3[2u];
phi_6009_ = max(_e702, ((abs(_e705) - sqrt((1.2f / mix(2f, 14f, max(-(_e621), 0f))))) + 0.04f));
}
let _e716 = phi_6009_;
phi_6083_ = _e678;
phi_6008_ = _e716;
if (_e688 > -0.2f) {
let _e717 = q_3;
param_19 = _e717.xz;
ifPull_f((&param_19));
let _e719 = q_3;
param_20 = _e719;
let _e720 = ifFluidD_f((&param_20));
let _e721 = q_3[1u];
phi_6084_ = _e678;
if (_e721 > 0.06f) {
phi_6084_ = min(_e678, (_e720 / (_e598 * _e680)));
}
let _e727 = phi_6084_;
let _e728 = min(_e720, _e696);
if (_e728 > ((_e598 * _e680) * 2f)) {
if _e658 {
phi_6131_ = _e720;
phi_6130_ = _e727;
phi_6129_ = (_e680 + (_e728 * 0.8f));
continue;
}
let _e735 = (_e680 + (_e728 * 0.9f));
let _e736 = rd;
let _e738 = (_e578 + (_e736 * _e735));
q_3 = _e738;
param_21 = _e738;
let _e739 = ifFluidD_f((&param_21));
let _e740 = q_3[1u];
let _e741 = q_3;
param_22 = length(_e741.xz);
let _e744 = ifDishH_f((&param_22));
phi_6131_ = _e720;
phi_6130_ = _e727;
phi_6129_ = (_e735 + (0.8f * max(min(_e739, (_e740 - _e744)), 0f)));
continue;
}
phi_6083_ = _e727;
phi_6008_ = _e720;
}
let _e751 = phi_6083_;
let _e753 = phi_6008_;
let _e754 = min(_e753, _e696);
if ((_e754 < ((_e598 * _e680) * 0.6f)) || (_e680 > _e603)) {
phi_6082_ = _e751;
phi_6022_ = _e696;
phi_6013_ = _e753;
break;
}
phi_6131_ = _e753;
phi_6130_ = _e751;
phi_6129_ = (_e680 + (_e754 * 0.9f));
continue;
} else {
break;
}
continuing {
let _e763 = phi_6131_;
let _e765 = phi_6130_;
let _e767 = phi_6129_;
let _e1327 = local_1;
phi_6023_ = _e1327;
phi_6014_ = _e763;
phi_5997_ = _e765;
phi_5988_ = _e767;
phi_5987_ = (_e682 + 1i);
}
}
let _e770 = phi_6082_;
let _e772 = phi_6022_;
let _e774 = phi_6013_;
let _e776 = local;
let _e777 = min(_e776, _e603);
let _e778 = (_e774 < _e772);
phi_4394_ = _e778;
if _e778 {
phi_4394_ = (_e774 < ((_e598 * _e777) * 2f));
}
let _e783 = phi_4394_;
phi_6044_ = _e783;
phi_6035_ = _e777;
if !(_e783) {
let _e785 = ro[1u];
let _e787 = rd[1u];
let _e788 = ((0.045f - _e785) / _e787);
let _e789 = rd;
let _e792 = (_e615 + (_e789.xz * _e788));
param_23 = _e792;
let _e793 = ifPool_f((&param_23));
if (_e793 > 0.04f) {
param_24 = _e792;
ifPull_f((&param_24));
phi_6045_ = true;
phi_6036_ = _e788;
} else {
phi_6037_ = _e777;
if (_e772 > ((_e598 * _e777) * 2f)) {
phi_6034_ = _e777;
phi_6033_ = 0i;
loop {
let _e799 = phi_6034_;
let _e801 = phi_6033_;
local_3 = _e799;
if (_e801 < 6i) {
let _e803 = rd;
let _e805 = (_e578 + (_e803 * _e799));
q_4 = _e805;
let _e807 = q_4[1u];
param_25 = length(_e805.xz);
let _e810 = ifDishH_f((&param_25));
local_2 = (_e799 + (0.85f * (_e807 - _e810)));
continue;
} else {
break;
}
continuing {
let _e1346 = local_2;
phi_6034_ = _e1346;
phi_6033_ = (_e801 + 1i);
}
}
let _e1350 = local_3;
phi_6037_ = _e1350;
}
let _e816 = phi_6037_;
phi_6045_ = _e783;
phi_6036_ = _e816;
}
let _e818 = phi_6045_;
let _e820 = phi_6036_;
phi_6044_ = _e818;
phi_6035_ = _e820;
}
let _e822 = phi_6044_;
let _e824 = phi_6035_;
let _e825 = min(_e824, _e603);
let _e826 = rd;
let _e828 = (_e578 + (_e826 * _e825));
q_5 = _e828;
let _e829 = (_e542 > 0f);
phi_6039_ = vec3<f32>(0.4f, 0.41f, 0.43f);
phi_6038_ = vec3<f32>(0.86f, 0.86f, 0.845f);
if _e829 {
let _e832 = given.uKind[0i];
let _e836 = vec3(_e542);
let _e840 = given.uKind[1i];
phi_6039_ = mix(vec3<f32>(0.4f, 0.41f, 0.43f), (vec3<f32>(0.006f, 0.006f, 0.006f) + ((_e840 * 0.03f) * _e840)), _e836);
phi_6038_ = mix(vec3<f32>(0.86f, 0.86f, 0.845f), (vec3<f32>(0.02f, 0.02f, 0.02f) + ((_e832 * 0.07f) * _e832)), _e836);
}
let _e846 = phi_6039_;
let _e848 = phi_6038_;
let _e849 = (_e544 > 0f);
phi_6062_ = _e848;
phi_6056_ = _e846;
if _e849 {
let _e852 = given.uKind[0i];
let _e854 = vec3(_e544);
let _e858 = given.uKind[1i];
phi_6062_ = mix(_e848, (_e852 * _e852), _e854);
phi_6056_ = mix(_e846, ((_e858 * _e858) * 0.7f), _e854);
}
let _e863 = phi_6062_;
let _e865 = phi_6056_;
let _e866 = _e828.xz;
let _e867 = length(_e866);
if _e822 {
let _e871 = (vec2<f32>(1f, -1f) * max(0.002f, ((_e598 * _e825) * 1.8f)));
let _e872 = _e871.xyy;
param_26 = (_e828 + _e872);
let _e874 = ifFluidD_f((&param_26));
f_1[0u] = _e874;
let _e876 = _e871.yyx;
param_27 = (_e828 + _e876);
let _e878 = ifFluidD_f((&param_27));
f_1[1u] = _e878;
let _e880 = _e871.yxy;
param_28 = (_e828 + _e880);
let _e882 = ifFluidD_f((&param_28));
f_1[2u] = _e882;
let _e884 = _e871.xxx;
param_29 = (_e828 + _e884);
let _e886 = ifFluidD_f((&param_29));
f_1[3u] = _e886;
let _e888 = f_1[0u];
let _e890 = f_1[1u];
let _e893 = f_1[2u];
let _e896 = f_1[3u];
n = normalize((((((_e872 * _e888) + (_e876 * _e890)) + (_e880 * _e893)) + (_e884 * _e896)) + vec3<f32>(0f, 0.000001f, 0f)));
} else {
param_30 = (_e867 + 0.004f);
let _e906 = ifDishH_f((&param_30));
param_31 = (_e867 - 0.004f);
let _e908 = ifDishH_f((&param_31));
let _e911 = ((-((_e866 / vec2((_e867 + 0.0001f)))) * (_e906 - _e908)) * vec2<f32>(124.99999f, 124.99999f));
n = normalize(vec3<f32>(_e911.x, _e911.y, 1f).xzy);
}
let _e917 = (_e548 > 0f);
if (_e822 && _e917) {
let _e922 = ((_e866 * 9f) + vec2<f32>(0f, (_e572 * 0.11f)));
let _e923 = n;
let _e926 = q_5[1u];
param_32 = _e922;
let _e931 = noise_f((&param_32));
let _e933 = (_e922 * 2.7f);
param_33 = _e933;
let _e934 = noise_f((&param_33));
param_34 = (_e922 + vec2<f32>(31f, 31f));
let _e939 = noise_f((&param_34));
param_35 = (_e933 + vec2<f32>(9f, 9f));
let _e942 = noise_f((&param_35));
n = normalize((_e923 + (vec3<f32>(((_e931 - 0.5f) + (0.5f * (_e934 - 0.5f))), 0f, ((_e939 - 0.5f) + (0.5f * (_e942 - 0.5f)))) * ((_e548 * 0.12f) * (1f - smoothstep(0f, 0.12f, (_e926 - 0.04f)))))));
}
let _e950 = rd;
let _e951 = n;
let _e952 = reflect(_e950, _e951);
r_4 = _e952;
let _e956 = (1f - clamp(-(dot(_e951, _e950)), 0f, 1f));
let _e962 = (_e956 * ((((select(0.7f, 0.22f, _e822) * _e956) * _e956) * _e956) * _e956));
phi_6067_ = 1f;
if _e822 {
let _e963 = n;
let _e967 = ((_e828 + (_e963 * 0.01f)) + (_e952 * 0.12f));
param_36 = _e967.xz;
ifPull_f((&param_36));
param_37 = _e967;
let _e969 = ifFluidD_f((&param_37));
phi_6067_ = clamp((0.6f + (_e969 * 27.777777f)), 0f, 1f);
}
let _e974 = phi_6067_;
if _e822 {
let _e977 = q_5[1u];
let _e980 = r_4[1u];
let _e985 = (_e866 + ((_e952.xz * _e977) / vec2(max(-(_e980), 0.03f))));
param_38 = _e985;
let _e986 = ifPool_f((&param_38));
let _e987 = smoothstep(-0.15f, 0.1f, _e986);
let _e988 = length(_e985);
let _e999 = r_4[0u];
let _e1000 = r_4[1u];
let _e1003 = r_4[2u];
param_39 = vec3<f32>(_e999, abs(_e1000), _e1003);
let _e1005 = ifStudio_f((&param_39));
let _e1006 = r_4[1u];
if (_e1006 > 0f) {
phi_6089_ = 1f;
} else {
phi_6089_ = (0.15f * _e987);
}
let _e1010 = phi_6089_;
param_40 = _e952;
let _e1013 = ifStrips_f((&param_40));
let _e1014 = (mix(((_e863 * mix(0.12f, (0.5f + (0.5f * smoothstep(0.7f, 1.05f, _e988))), (1f - smoothstep(1.1f, 1.5f, _e988)))) * (1f - _e987)), _e1005, vec3(_e1010)) + _e1013);
let _e1025 = (vec3<f32>(0.005f, 0.005f, 0.007f) + min((((_e1014 * (0.07f + (0.93f * _e962))) * mix(0.06f, 1f, _e974)) * 1.15f), vec3((0.3f + (0.5f * _e542)))));
let _e1028 = given.uOwn[4i];
phi_6102_ = _e1025;
if (_e1028 != 0f) {
param_41 = _e866;
ifPull_f((&param_41));
let _e1032 = given.uKind[0i];
let _e1034 = ifWt[0u];
let _e1038 = given.uKind[1i];
let _e1040 = ifWt[1u];
let _e1045 = given.uKind[2i];
let _e1047 = ifWt[2u];
let _e1052 = given.uKind[3i];
let _e1054 = ifWt[3u];
let _e1059 = ifWt[0u];
let _e1060 = ifWt[1u];
let _e1062 = ifWt[2u];
let _e1064 = ifWt[3u];
let _e1068 = ((((((_e1032 * _e1034) + (_e1038 * _e1040)) + (_e1045 * _e1047)) + (_e1052 * _e1054)) + (_e1032 * 0.0001f)) / vec3(((((_e1059 + _e1060) + _e1062) + _e1064) + 0.0001f)));
let _e1069 = (_e1068 * _e1068);
let _e1070 = n;
phi_6091_ = _e1025;
if (_e1028 > 0f) {
let _e1074 = n[1u];
let _e1085 = n;
let _e1086 = rd;
let _e1095 = q_5[1u];
phi_6091_ = mix(_e1025, (((_e1069 * (((0.12f + (0.18f * clamp(_e1074, 0f, 1f))) + ((0.85f * clamp(((dot(_e1070, vec3<f32>(-0.52146214f, 0.74208075f, 0.42118096f)) * 0.8f) + 0.2f), 0f, 1f)) * mix(0.35f, 1f, _e974))) + (0.5f * pow((1f - clamp(-(dot(_e1085, _e1086)), 0f, 1f)), 3f)))) * (0.6f + (1.2f * clamp((_e1095 * 3f), 0f, 1f)))) + ((_e1014 * 0.03f) * _e974)), vec3(_e1028));
}
let _e1107 = phi_6091_;
phi_6103_ = _e1107;
if (_e1028 < 0f) {
let _e1113 = r_4[1u];
phi_6103_ = mix(_e1107, (((vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1069 * 0.75f)) * ((min(_e1014, vec3<f32>(1.6f, 1.6f, 1.6f)) * 0.75f) + vec3((0.3f * smoothstep(-0.3f, 0.9f, _e1113))))) * mix(0.25f, 1f, _e974)), vec3(-(_e1028)));
}
let _e1125 = phi_6103_;
phi_6102_ = _e1125;
}
let _e1127 = phi_6102_;
phi_6101_ = _e1127;
} else {
phi_6064_ = 1f;
if (_e867 < 0.95f) {
phi_6065_ = 1f;
phi_6051_ = 0i;
loop {
let _e1130 = phi_6065_;
let _e1132 = phi_6051_;
local_5 = _e1130;
if (_e1132 < 2i) {
let _e1135 = select(0.24f, 0.09f, (_e1132 == 0i));
let _e1137 = (_e828 + (vec3<f32>(-0.52146214f, 0.74208075f, 0.42118096f) * _e1135));
a_2 = _e1137;
let _e1138 = _e1137.xz;
param_42 = _e1138;
ifPull_f((&param_42));
let _e1140 = a_2[1u];
let _e1142 = ifE;
let _e1144 = ifE;
param_43 = _e1138;
let _e1147 = ifPool_f((&param_43));
local_4 = min(_e1130, clamp((0.5f + ((2.5f * ((_e1140 - 0.05f) - (((0.4f * _e1142) * smoothstep(0.1f, 0.42f, _e1144)) * smoothstep(-0.1f, 0.15f, _e1147)))) / _e1135)), 0f, 1f));
continue;
} else {
break;
}
continuing {
let _e1366 = local_4;
phi_6065_ = _e1366;
phi_6051_ = (_e1132 + 1i);
}
}
let _e1370 = local_5;
phi_6064_ = _e1370;
}
let _e1158 = phi_6064_;
let _e1159 = n;
let _e1163 = (1f - smoothstep(1.17f, 1.185f, _e867));
let _e1164 = (*p_4);
let _e1181 = max((_e867 - 0.66f), 0f);
param_44 = _e952;
let _e1193 = ifStudio_f((&param_44));
param_45 = _e866;
let _e1203 = ifPool_f((&param_45));
phi_6101_ = (((mix((_e865 * (1.1f - (0.22f * length((_e1164 - vec2<f32>(-0.5f, 0.2f)))))), _e863, vec3(_e1163)) * ((0.28f * (1f - (0.6f * exp((_e1181 * -14f))))) + ((0.8f * clamp(dot(_e1159, vec3<f32>(-0.52146214f, 0.74208075f, 0.42118096f)), 0f, 1f)) * mix(0.2f, 1f, (_e1158 * mix((0.35f + (0.65f * smoothstep(-0.1f, 0.3f, (length((_e866 - vec2<f32>(0.16f, -0.14f))) - 1.15f)))), 1f, _e1163)))))) + ((((_e1193 * _e974) - vec3<f32>(0.15f, 0.15f, 0.15f)) * _e1163) * (0.04f + (0.5f * _e962)))) * ((0.3f + (0.7f * smoothstep(0f, ((2.8f / _e597) * _e825), -(_e1203)))) * (0.15f + (0.85f * smoothstep(0.3f, 1.5f, _e770)))));
}
let _e1214 = phi_6101_;
let _e1215 = ro[1u];
let _e1217 = rd[1u];
let _e1218 = ((0.2f - _e1215) / _e1217);
let _e1219 = rd;
let _e1229 = ro[2u];
let _e1231 = rd[2u];
phi_6122_ = _e1214;
if (((_e1229 + (_e1231 * _e1218)) > 0f) && !(_e822)) {
if (_e541 == 0f) {
phi_6109_ = vec3<f32>(0.45f, 0.45f, 0.45f);
} else {
phi_6109_ = mix(_e1214, (_e863 * 0.6f), vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e1241 = phi_6109_;
phi_6122_ = mix(_e1214, _e1241, vec3(((0.6f * max((1f - abs(((length((_e615 + (_e1219.xz * _e1218))) - 1.128f) / ((_e598 * _e1218) * 2.6f)))), 0f)) * (1f - _e548))));
}
let _e1251 = phi_6122_;
phi_6124_ = _e1251;
if ((_e536 > 0f) || _e917) {
let _e1258 = mix(vec3<f32>(0.46f, 0.47f, 0.49f), vec3<f32>(0.6f, 0.6f, 0.6f), vec3(clamp(((_e593 * 4f) + 0.2f), 0f, 1f)));
phi_6110_ = _e1258;
if _e829 {
let _e1261 = given.uKind[1i];
let _e1267 = given.uKind[0i];
phi_6110_ = mix(_e1258, mix((vec3<f32>(0.04f, 0.04f, 0.04f) + ((_e1261 * 0.2f) * _e1261)), (vec3<f32>(0.01f, 0.01f, 0.01f) + ((_e1267 * 0.04f) * _e1267)), vec3(clamp(((_e593 * 5f) + 0.1f), 0f, 1f))), vec3(_e542));
}
let _e1279 = phi_6110_;
phi_6123_ = _e1279;
if _e849 {
let _e1282 = given.uKind[1i];
let _e1286 = given.uKind[0i];
phi_6123_ = mix(_e1279, mix((_e1282 * _e1282), (((_e1286 * 0.5f) * _e1286) + ((_e1282 * 0.3f) * _e1282)), vec3(clamp(((_e593 * 5f) + 0.1f), 0f, 1f))), vec3(_e544));
}
let _e1300 = phi_6123_;
let _e1302 = max((_e825 - 3f), 0f);
phi_6124_ = mix(_e1251, _e1300, vec3((max(_e536, _e548) * (1f - exp(((_e1302 * -0.3f) * (_e1302 * 0.3f)))))));
}
let _e1313 = phi_6124_;
return pow(max(_e1313, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn ifStuff_f(c_6: ptr<function, vec3<f32>>, lit: ptr<function, f32>, up: ptr<function, f32>) -> vec3<f32> {
let _e498 = given.uOwn[3i];
if (_e498 > 0f) {
let _e500 = (*c_6);
let _e501 = (*lit);
let _e503 = (*lit);
let _e507 = (*up);
let _e511 = ifGel;
let _e515 = ifGel;
let _e516 = (*lit);
(*c_6) = mix(_e500, ((((vec3<f32>(0.95f, 0.93f, 0.89f) * (0.3f + ((1.2f * _e501) * _e503))) * (0.45f + (0.55f * _e507))) * (vec3<f32>(1f, 1f, 1f) - (_e511 * 0.5f))) + (_e515 * (0.3f + (0.7f * _e516)))), vec3(_e498));
}
let _e525 = given.uOwn[4i];
if (_e525 > 0f) {
let _e527 = (*c_6);
let _e528 = ifDye;
let _e530 = (*lit);
let _e534 = (*up);
let _e538 = ifGel;
(*c_6) = mix(_e527, (((_e528.xyz * (0.4f + (0.8f * _e530))) * (0.5f + (0.5f * _e534))) * (vec3<f32>(1f, 1f, 1f) + (_e538 * 0.5f))), vec3(_e525));
}
if (_e525 < 0f) {
let _e545 = (*c_6);
let _e546 = ifDye;
let _e548 = ifDye;
let _e551 = (*up);
let _e555 = ifDye;
let _e559 = (*lit);
let _e562 = (*up);
(*c_6) = mix(_e545, (((_e546.xyz * _e548.xyz) * (0.15f + (0.5f * _e551))) + (((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e555.xyz * 0.65f)) * smoothstep(0.4f, 0.75f, _e559)) * (0.4f + (0.75f * _e562)))), vec3(-(_e525)));
}
let _e570 = (*c_6);
return _e570;
}
fn ifNeedle_f(d: ptr<function, vec2<f32>>, h_2: ptr<function, vec3<f32>>, w: ptr<function, f32>, on: ptr<function, f32>, tone: ptr<function, f32>) {
var v: vec2<f32>;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: f32;
var phi_5888_: f32;
var phi_1553_: bool;
var phi_5890_: vec3<f32>;
let _e502 = (*h_2);
let _e505 = (*h_2)[2u];
let _e506 = ifV;
let _e509 = (_e502.xy + vec2<f32>(0f, (_e505 * _e506)));
let _e510 = (*h_2);
let _e512 = ifSun;
let _e513 = (*h_2)[2u];
let _e515 = (_e510.xy + (_e512 * _e513));
let _e516 = (*d);
let _e517 = (*h_2)[2u];
let _e518 = ifV;
let _e521 = (_e516 - vec2<f32>(0f, (_e517 * _e518)));
let _e522 = (*d);
let _e523 = ifSun;
let _e524 = (*h_2)[2u];
let _e526 = (_e522 - (_e523 * _e524));
let _e531 = clamp((dot(_e521, _e509) / (dot(_e509, _e509) + 0.0000001f)), -1f, 1f);
let _e536 = clamp((dot(_e526, _e515) / (dot(_e515, _e515) + 0.0000001f)), -1f, 1f);
let _e540 = (*w);
let _e542 = ifPx;
let _e544 = ifBlur;
let _e546 = (*h_2)[2u];
let _e551 = ifShade;
let _e555 = (*on);
ifShade = max(_e551, (((1f - smoothstep(0f, (((((_e540 * 1.5f) + _e542) + _e544) + ((_e546 * (_e536 + 1f)) * 0.1f)) * 1.5f), length((_e526 - (_e515 * _e536))))) * _e555) * (0.6f - (0.12f * _e536))));
let _e562 = (_e521 - (_e509 * _e531));
v = _e562;
let _e564 = ifPx;
let _e566 = ifBlur;
let _e567 = ((_e564 * 0.7f) + _e566);
let _e568 = (*w);
let _e574 = (_e568 * (1f - ((((0.75f * _e531) * _e531) * _e531) * _e531)));
let _e577 = given.uOwn[7i];
phi_5888_ = _e574;
if (_e577 > 0f) {
let _e579 = (*w);
let _e583 = (0.65f * _e531);
phi_5888_ = mix(_e574, (((1.2f * _e579) * (1f - _e531)) * (_e583 + 0.95000005f)), _e577);
}
let _e589 = phi_5888_;
let _e597 = (*on);
let _e598 = (((1f - smoothstep((_e589 - _e567), (_e589 + _e567), length(_e562))) * min(1f, (_e589 / _e567))) * _e597);
if (_e598 < 0.003f) {
return;
}
let _e601 = v[0u];
let _e604 = v[1u];
let _e608 = (*w);
let _e612 = clamp((0.5f - ((0.6f * ((_e601 * 0.84f) - (_e604 * 0.54f))) / (_e608 + _e567))), 0f, 1f);
let _e613 = (*tone);
let _e619 = (*h_2)[2u];
let _e621 = (*h_2);
let _e629 = ifGel;
let _e632 = ((vec3(_e613) * (0.3f + ((1.2f * _e612) * _e612))) + ((vec3<f32>(0.3f, 0.3f, 0.3f) + _e629) * (((0.05f + ((0.3f * _e619) / (length(_e621) + 0.00001f))) * _e612) * smoothstep(-0.4f, 1f, _e531))));
let _e635 = given.uOwn[3i];
let _e636 = (_e635 > 0f);
phi_1553_ = _e636;
if !(_e636) {
let _e640 = given.uOwn[4i];
phi_1553_ = (_e640 != 0f);
}
let _e643 = phi_1553_;
phi_5890_ = _e632;
if _e643 {
param_46 = _e632;
param_47 = _e612;
param_48 = smoothstep(-1f, 0.8f, _e531);
let _e645 = ifStuff_f((&param_46), (&param_47), (&param_48));
phi_5890_ = _e645;
}
let _e647 = phi_5890_;
let _e648 = ifInk;
ifInk = mix(_e648, _e647, vec3(_e598));
let _e651 = ifCov;
ifCov = mix(_e651, 1f, _e598);
return;
}
fn ifStand_f(q_6: ptr<function, vec2<f32>>, cell: ptr<function, f32>, len: ptr<function, f32>, w_1: ptr<function, f32>, seed: ptr<function, f32>, from_: ptr<function, f32>) {
var h_3: vec4<f32>;
var param_49: vec2<f32>;
var d_1: vec2<f32>;
var f_2: vec3<f32>;
var n_1: vec3<f32>;
var param_50: vec2<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var phi_5907_: i32;
var phi_5908_: i32;
let _e509 = (*q_6);
let _e510 = (*cell);
let _e512 = (_e509 / vec2(_e510));
phi_5907_ = 1i;
loop {
let _e515 = phi_5907_;
let _e518 = given.uOwn[5i];
if (_e515 >= select(-1i, -2i, (_e518 > 0f))) {
phi_5908_ = -1i;
loop {
let _e523 = phi_5908_;
if (_e523 <= 1i) {
let _e528 = (floor(_e512) + vec2<f32>(f32(_e523), f32(_e515)));
let _e529 = (*seed);
param_49 = (_e528 + vec2(_e529));
let _e532 = hash21_f((&param_49));
let _e534 = fract((vec4<f32>(1f, 31.7f, 97.3f, 411.1f) * _e532));
h_3 = _e534;
let _e541 = (*cell);
let _e542 = ((((_e512 - _e528) - vec2<f32>(0.5f, 0.5f)) - ((_e534.xy - vec2<f32>(0.5f, 0.5f)) * 0.7f)) * _e541);
d_1 = _e542;
let _e543 = (*len);
let _e545 = h_3[0u];
let _e548 = (_e543 * (0.5f + (0.6f * _e545)));
let _e557 = given.uOwn[7i];
let _e561 = ifSz;
let _e563 = ifSz;
if (dot(_e542, _e542) > (((_e548 * _e548) * (3.6f + (2.4f * max(_e518, 0f)))) + (((0.0001f * max(-(_e557), 0f)) * _e561) * _e563))) {
continue;
}
let _e567 = ifB;
let _e568 = ifBx;
let _e570 = d_1[0u];
let _e573 = ifBy;
let _e575 = d_1[1u];
f_2 = ((_e567 - (_e568 * _e570)) - (_e573 * _e575));
let _e580 = given.uOwn[6i];
if (_e580 > 0f) {
let _e583 = f_2[2u];
let _e587 = f_2;
let _e591 = f_2[2u];
f_2[2u] = (_e591 + ((_e580 * select(0.6f, -0.6f, (_e583 < 0f))) * length(_e587.xy)));
}
let _e593 = f_2;
let _e594 = length(_e593);
let _e596 = h_3[2u];
let _e597 = h_3[2u];
let _e599 = (*from_);
let _e600 = (*from_);
let _e604 = smoothstep(_e596, (_e597 + 0.12f), (1.12f * smoothstep(_e599, (_e600 + 0.2f), _e594)));
if (_e604 < 0.01f) {
continue;
}
let _e606 = f_2;
let _e609 = (_e606 / vec3((_e594 + 0.00001f)));
n_1 = _e609;
let _e611 = n_1[2u];
let _e614 = (_e609 * select(1f, -1f, (_e611 < 0f)));
n_1 = _e614;
let _e616 = h_3[3u];
let _e620 = n_1[1u];
let _e623 = n_1[0u];
let _e627 = (_e614.xy + (vec2<f32>(-(_e620), _e623) * ((_e616 - 0.5f) * 0.25f)));
n_1[0u] = _e627.x;
n_1[1u] = _e627.y;
let _e630 = n_1;
let _e636 = (*w_1);
let _e638 = h_3[1u];
let _e642 = h_3[3u];
let _e644 = h_3[3u];
param_50 = _e542;
param_51 = ((_e630 * _e548) * (0.45f + (0.6f * smoothstep(0.1f, 0.9f, _e594))));
param_52 = (_e636 * (0.6f + (0.7f * _e638)));
param_53 = _e604;
param_54 = (0.02f + ((0.07f * _e642) * _e644));
ifNeedle_f((&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
continue;
} else {
break;
}
continuing {
phi_5908_ = (_e523 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5907_ = (_e515 - 1i);
}
}
return;
}
fn ifLie_f(q_7: ptr<function, vec2<f32>>, cell_1: ptr<function, f32>, len_1: ptr<function, f32>, w_2: ptr<function, f32>, seed_1: ptr<function, f32>, along: ptr<function, vec2<f32>>, loose: ptr<function, f32>, dens: ptr<function, f32>, lo: ptr<function, i32>) {
var h_4: vec4<f32>;
var param_55: vec2<f32>;
var v_1: vec2<f32>;
var param_56: vec3<f32>;
var param_57: f32;
var param_58: f32;
var phi_5891_: i32;
var phi_5892_: i32;
var phi_1694_: bool;
var phi_5894_: f32;
var phi_1846_: bool;
var phi_5896_: vec3<f32>;
let _e508 = (*q_7);
let _e509 = (*cell_1);
let _e511 = (_e508 / vec2(_e509));
let _e512 = (*lo);
let _e519 = (*along)[1u];
let _e522 = (*along)[0u];
let _e524 = (*lo);
let _e527 = ifPx;
let _e529 = ifBlur;
let _e530 = ((_e527 * 0.7f) + _e529);
phi_5891_ = 1i;
loop {
let _e532 = phi_5891_;
let _e533 = (*lo);
if (_e532 >= _e533) {
let _e535 = (*lo);
phi_5892_ = _e535;
loop {
let _e537 = phi_5892_;
if (_e537 <= 1i) {
let _e542 = (floor((_e511 - vec2(select(0f, 0.5f, (_e512 == 0i))))) + vec2<f32>(f32(_e537), f32(_e532)));
let _e543 = (*seed_1);
param_55 = (_e542 + vec2(_e543));
let _e546 = hash21_f((&param_55));
let _e548 = fract((vec4<f32>(1f, 31.7f, 97.3f, 411.1f) * _e546));
h_4 = _e548;
let _e550 = h_4[2u];
let _e551 = h_4[2u];
let _e553 = (*dens);
let _e555 = smoothstep(_e550, (_e551 + 0.12f), (_e553 * 1.12f));
let _e562 = (*cell_1);
let _e563 = ((((_e511 - _e542) - vec2<f32>(0.5f, 0.5f)) - ((_e548.xy - vec2<f32>(0.5f, 0.5f)) * select(0.75f, 0.5f, (_e524 == 0i)))) * _e562);
let _e564 = (*len_1);
let _e566 = h_4[0u];
let _e569 = (_e564 * (0.5f + (0.6f * _e566)));
let _e570 = (_e555 < 0.01f);
phi_1694_ = _e570;
if !(_e570) {
let _e574 = ifThick;
let _e576 = ifThick;
phi_1694_ = (dot(_e563, _e563) > ((_e569 * _e569) + ((0.00002f * _e574) * _e576)));
}
let _e581 = phi_1694_;
if _e581 {
continue;
}
let _e582 = (*along);
let _e584 = h_4[3u];
let _e586 = (*loose);
let _e592 = (normalize(((_e582 + (vec2<f32>(-(_e519), _e522) * ((_e584 - 0.5f) * _e586))) + vec2<f32>(0.00001f, 0.00001f))) * _e569);
let _e596 = clamp((dot(_e563, _e592) / (_e569 * _e569)), -1f, 1f);
let _e597 = (*w_2);
let _e599 = h_4[1u];
let _e608 = ((_e597 * (0.6f + (0.7f * _e599))) * (1f - ((((0.6f * _e596) * _e596) * _e596) * _e596)));
let _e610 = (_e563 - (_e592 * _e596));
v_1 = _e610;
let _e613 = given.uOwn[7i];
phi_5894_ = _e608;
if (_e613 > 0f) {
phi_5894_ = (_e608 * (1f - ((_e613 * _e596) * _e596)));
}
let _e620 = phi_5894_;
let _e622 = (_e620 + _e530);
let _e629 = (((1f - smoothstep((_e620 - _e530), _e622, length(_e610))) * min(1f, (_e620 / _e530))) * _e555);
let _e630 = ifShade;
let _e633 = ifSun;
ifShade = max(_e630, (((1f - smoothstep(0f, ((_e620 * 1.5f) + _e530), length((_e610 - ((_e633 * _e620) * 1.6f))))) * _e555) * 0.6f));
let _e644 = v_1[0u];
let _e647 = v_1[1u];
let _e653 = clamp((0.5f - ((0.6f * ((_e644 * 0.84f) - (_e647 * 0.54f))) / _e622)), 0f, 1f);
let _e654 = h_4[3u];
let _e656 = h_4[3u];
let _e664 = h_4[1u];
let _e668 = ifGel;
let _e670 = ((vec3((0.02f + ((0.09f * _e654) * _e656))) * (0.3f + ((1.2f * _e653) * _e653))) + (_e668 * ((0.04f + (0.12f * _e664)) * _e653)));
let _e673 = given.uOwn[3i];
let _e674 = (_e673 > 0f);
phi_1846_ = _e674;
if !(_e674) {
let _e678 = given.uOwn[4i];
phi_1846_ = (_e678 != 0f);
}
let _e681 = phi_1846_;
phi_5896_ = _e670;
if _e681 {
let _e682 = h_4[3u];
param_56 = _e670;
param_57 = _e653;
param_58 = (0.6f + (0.4f * _e682));
let _e685 = ifStuff_f((&param_56), (&param_57), (&param_58));
phi_5896_ = _e685;
}
let _e687 = phi_5896_;
let _e688 = ifInk;
ifInk = mix(_e688, _e687, vec3(_e629));
let _e691 = ifCov;
ifCov = mix(_e691, 1f, _e629);
continue;
} else {
break;
}
continuing {
phi_5892_ = (_e537 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5891_ = (_e532 - 1i);
}
}
return;
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e494 = (*a_3);
let _e495 = cos(_e494);
let _e496 = (*a_3);
let _e497 = sin(_e496);
return mat2x2<f32>(vec2<f32>(_e495, -(_e497)), vec2<f32>(_e497, _e495));
}
fn fbm_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_59: vec2<f32>;
var param_60: f32;
var phi_5887_: f32;
var phi_5886_: f32;
var phi_5885_: i32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
phi_5887_ = 0.5f;
phi_5886_ = 0f;
phi_5885_ = 0i;
loop {
let _e497 = phi_5887_;
let _e499 = phi_5886_;
let _e501 = phi_5885_;
local_6 = _e499;
if (_e501 < 5i) {
let _e503 = (*p_5);
param_59 = _e503;
let _e504 = noise_f((&param_59));
param_60 = 0.5f;
let _e507 = rot_f((&param_60));
let _e508 = (*p_5);
(*p_5) = (((_e507 * _e508) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_7 = (_e497 * 0.5f);
local_8 = (_e499 + (_e497 * _e504));
continue;
} else {
break;
}
continuing {
let _e518 = local_7;
phi_5887_ = _e518;
let _e521 = local_8;
phi_5886_ = _e521;
phi_5885_ = (_e501 + 1i);
}
}
let _e515 = local_6;
return _e515;
}
fn ifGround_f(was: ptr<function, vec3<f32>>, p_6: ptr<function, vec2<f32>>, q_8: ptr<function, vec2<f32>>, lamp: ptr<function, f32>, tooth: ptr<function, f32>) -> vec3<f32> {
var param_61: vec2<f32>;
let _e501 = given.uOwn[3i];
if (_e501 > 0f) {
let _e503 = (*was);
let _e506 = given.uKind[0i];
let _e509 = given.uKind[1i];
let _e511 = (*p_6)[0u];
let _e518 = (*lamp);
let _e522 = (*tooth);
(*was) = mix(_e503, (((vec3<f32>(0.035f, 0.035f, 0.035f) + (mix(_e506, _e509, vec3(clamp((0.5f + _e511), 0f, 1f))) * 0.07f)) * ((2f * _e518) - 0.8f)) + vec3((0.02f * _e522))), vec3(_e501));
}
if (_e501 < 0f) {
let _e529 = (*q_8);
param_61 = ((_e529 * vec2<f32>(1.7f, 2.6f)) + vec2<f32>(3f, 3f));
let _e532 = fbm_f((&param_61));
let _e533 = (*was);
let _e536 = given.uKind[0i];
let _e539 = given.uKind[1i];
let _e541 = (*p_6)[1u];
let _e552 = (*lamp);
let _e556 = (*tooth);
(*was) = mix(_e533, ((((mix(_e536, _e539, vec3(smoothstep(-0.55f, 0.6f, (_e541 + (1.1f * (_e532 - 0.5f)))))) * (0.82f + (0.4f * _e532))) + vec3<f32>(0.05f, 0.05f, 0.05f)) * (0.2f + (0.85f * _e552))) + vec3((0.03f * _e556))), vec3(-(_e501)));
}
let _e563 = (*was);
return _e563;
}
fn ifThree_f(q_9: ptr<function, vec2<f32>>, px: ptr<function, vec3<f32>>, py: ptr<function, vec3<f32>>, s_2: ptr<function, vec3<f32>>, dp: ptr<function, vec3<f32>>, go: ptr<function, vec3<f32>>, kc: ptr<function, mat3x3<f32>>, gw: ptr<function, f32>) {
var b_1: vec3<f32>;
var n_2: vec3<f32>;
let _e504 = (*q_9)[0u];
let _e505 = (*px);
let _e507 = (vec3(_e504) - _e505);
let _e509 = (*q_9)[1u];
let _e510 = (*py);
let _e512 = (vec3(_e509) - _e510);
let _e516 = (*dp);
let _e517 = (*dp);
let _e520 = inverseSqrt((((_e507 * _e507) + (_e512 * _e512)) + (_e516 * _e517)));
let _e521 = (_e520 * _e520);
let _e522 = (*s_2);
let _e525 = (*dp);
let _e527 = (*dp);
let _e528 = ((((_e522 * _e521) * _e520) * _e525) * _e527);
b_1 = _e528;
let _e530 = ((_e528 * 3f) * _e521);
let _e531 = (_e530 * _e507);
let _e532 = (_e530 * _e512);
let _e533 = (*dp);
let _e534 = (_e533 * _e520);
let _e536 = b_1[0u];
let _e538 = b_1[1u];
let _e541 = b_1[2u];
let _e542 = ((_e536 + _e538) + _e541);
let _e545 = (*dp);
let _e548 = ifB;
ifB = (_e548 + vec3<f32>(dot(_e528, _e507), dot(_e528, _e512), dot(_e528, _e545)));
let _e554 = (*dp);
let _e558 = ifBx;
ifBx = (_e558 + vec3<f32>((_e542 - dot(_e531, _e507)), -(dot(_e531, _e512)), -(dot(_e531, _e554))));
let _e564 = (*dp);
let _e568 = ifBy;
ifBy = (_e568 + vec3<f32>(-(dot(_e532, _e507)), (_e542 - dot(_e532, _e512)), -(dot(_e532, _e564))));
let _e570 = (_e534 * _e534);
let _e571 = (_e570 * _e570);
n_2 = _e571;
let _e573 = n_2[0u];
let _e575 = n_2[1u];
let _e578 = n_2[2u];
let _e581 = (*gw);
(*gw) = (_e581 + (0.5f * ((_e573 + _e575) + _e578)));
let _e583 = (*kc);
let _e584 = (*go);
let _e587 = ifGel;
ifGel = (_e587 + (_e583 * (_e571 * _e584)));
let _e591 = given.uOwn[4i];
if (_e591 != 0f) {
let _e593 = (*kc);
let _e594 = n_2;
let _e595 = (_e593 * _e594);
let _e596 = n_2[0u];
let _e597 = n_2[1u];
let _e599 = n_2[2u];
let _e605 = ifDye;
ifDye = (_e605 + vec4<f32>(_e595.x, _e595.y, _e595.z, ((_e596 + _e597) + _e599)));
}
let _e607 = n_2;
let _e608 = (*go);
let _e610 = (_e607 * (_e607 * _e608));
n_2 = _e610;
let _e611 = n_2[0u];
let _e612 = n_2[1u];
let _e614 = n_2[2u];
let _e616 = (*kc);
let _e620 = ifThrough;
ifThrough = (_e620 + (vec3(((_e611 + _e612) + _e614)) - (_e616 * _e610)));
return;
}
fn ifField_f(q_10: ptr<function, vec2<f32>>) {
var param_62: vec2<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: mat3x3<f32>;
var param_69: f32;
var param_70: vec2<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: mat3x3<f32>;
var param_77: f32;
var param_78: f32;
var phi_1071_: bool;
ifThrough = vec3<f32>(0f, 0f, 0f);
ifGel = vec3<f32>(0f, 0f, 0f);
ifBy = vec3<f32>(0f, 0f, 0f);
ifBx = vec3<f32>(0f, 0f, 0f);
ifB = vec3<f32>(0f, 0f, 0f);
let _e513 = given.uKind[0i];
let _e514 = (_e513 * 0.0000001f);
ifDye = vec4<f32>(_e514.x, _e514.y, _e514.z, 0.0000001f);
let _e520 = given.uDrone;
let _e522 = given.uPad;
let _e524 = given.uTexture;
let _e528 = given.uKind[1i];
let _e531 = given.uKind[2i];
let _e542 = (*q_10);
param_62 = _e542;
let _e543 = ifPX;
param_63 = _e543;
let _e544 = ifPY;
param_64 = _e544;
let _e545 = ifS;
param_65 = _e545;
param_66 = vec3<f32>(0.1f, 0.085f, 0.055f);
param_67 = vec3<f32>(_e520, _e522, _e524);
param_68 = mat3x3<f32>(_e513, _e528, _e531);
param_69 = 0.03f;
ifThree_f((&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
let _e546 = param_69;
let _e548 = given.uPhrase;
let _e550 = given.uHits;
let _e552 = given.uCue;
let _e555 = given.uKeys;
let _e557 = given.uMic;
let _e562 = given.uKind[3i];
let _e565 = given.uKind[4i];
let _e573 = (*q_10);
param_70 = _e573;
let _e574 = ifQX;
param_71 = _e574;
let _e575 = ifQY;
param_72 = _e575;
let _e576 = ifT;
param_73 = _e576;
param_74 = vec3<f32>(0.05f, 0.05f, 0.045f);
param_75 = vec3<f32>(_e548, max(_e550, _e552), max(_e555, _e557));
param_76 = mat3x3<f32>(_e562, _e565, _e562);
param_77 = _e546;
ifThree_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
let _e577 = param_77;
let _e578 = (*q_10);
let _e580 = ifQX[1u];
let _e582 = ifQY[1u];
let _e584 = (_e578 - vec2<f32>(_e580, _e582));
let _e585 = (*q_10);
let _e587 = ifPX[1u];
let _e589 = ifPY[1u];
let _e591 = (_e585 - vec2<f32>(_e587, _e589));
let _e595 = dot(_e584, _e584);
let _e603 = dot(_e591, _e591);
let _e609 = ifThrough;
ifThrough = (_e609 + (((((vec3<f32>(1f, 1f, 1f) - _e565) * 0.45f) * _e550) * exp((_e595 * -60f))) + ((((vec3<f32>(1f, 1f, 1f) - _e528) * 0.5f) * _e552) * exp((_e603 * -30f)))));
let _e611 = ifGel;
ifGel = min((_e611 / vec3(_e577)), vec3<f32>(1f, 1f, 1f));
let _e616 = ifDye[3u];
let _e617 = ifDye;
let _e620 = (_e617.xyz / vec3(_e616));
ifDye[0u] = _e620.x;
ifDye[1u] = _e620.y;
ifDye[2u] = _e620.z;
let _e629 = given.uOwn[3i];
let _e630 = (_e629 > 0f);
phi_1071_ = _e630;
if !(_e630) {
let _e634 = given.uOwn[4i];
phi_1071_ = (_e634 > 0f);
}
let _e637 = phi_1071_;
if _e637 {
let _e649 = ifGel;
ifGel = (_e649 + ((((_e565 * 2f) * _e550) * exp((_e595 * -13f))) + (((_e528 * 1.2f) * _e552) * exp((_e603 * -25f)))));
}
let _e653 = given.uOwn[2i];
if (_e653 != 0f) {
param_78 = (_e653 * select(1.5708f, 1.05f, (_e653 > 0f)));
let _e658 = rot_f((&param_78));
let _e659 = ifB;
let _e661 = (_e658 * _e659.xy);
ifB[0u] = _e661.x;
ifB[1u] = _e661.y;
let _e666 = ifBx;
let _e668 = (_e658 * _e666.xy);
ifBx[0u] = _e668.x;
ifBx[1u] = _e668.y;
let _e673 = ifBy;
let _e675 = (_e658 * _e673.xy);
ifBy[0u] = _e675.x;
ifBy[1u] = _e675.y;
}
return;
}
fn ifPoles_f() {
var u: vec3<f32>;
var v_2: vec3<f32>;
let _e496 = given.uTime;
let _e497 = (_e496 * 0.013f);
let _e500 = given.uRes[0u];
let _e503 = given.uRes[1u];
let _e506 = clamp(((_e500 / _e503) * 0.58823526f), 0.36f, 1.2f);
let _e508 = select(1f, 1.15f, (_e506 < 0.6f));
ifPX = ((vec3<f32>(-0.31f, 0.25f, 0.5f) + (sin(((vec3<f32>(2f, 2.31f, 2.62f) * _e497) + vec3<f32>(0f, 2.1f, 4.2f))) * 0.055f)) * _e506);
let _e515 = (vec3<f32>(2.93f, 3.24f, 3.55f) * _e497);
ifQX = ((vec3<f32>(-0.13f, 0.1f, -0.66f) + (sin((_e515 + vec3<f32>(6.3f, 8.4f, 10.5f))) * 0.055f)) * _e506);
ifPY = ((vec3<f32>(0.08f, -0.1f, 0.27f) * _e508) + (cos(((vec3<f32>(1.7f, 1.93f, 2.16f) * _e497) + vec3<f32>(0f, 1.3f, 2.6f))) * 0.055f));
let _e529 = (vec3<f32>(2.39f, 2.62f, 2.85f) * _e497);
ifQY = ((vec3<f32>(-0.36f, 0.33f, -0.27f) * _e508) + (cos((_e529 + vec3<f32>(3.9f, 5.2f, 6.5f))) * 0.055f));
let _e537 = given.uOwn[1i];
if (_e537 > 0f) {
let _e540 = vec3((0.02f * _e496));
u = (vec3<f32>(0f, 1.2566f, 2.5132f) + _e540);
v_2 = (vec3<f32>(3.7698f, 5.0264f, 2.5132f) + _e540);
let _e544 = (0.44f * min(_e506, 1f));
let _e545 = (0.37f * _e508);
let _e546 = ifPX;
let _e548 = u[0u];
let _e552 = u[1u];
let _e556 = vec3(_e537);
ifPX = mix(_e546, vec3<f32>(0f, (_e544 * cos(_e548)), (_e544 * cos(_e552))), _e556);
let _e558 = ifPY;
let _e559 = u[0u];
let _e562 = u[1u];
ifPY = mix(_e558, vec3<f32>(0f, (_e545 * sin(_e559)), (_e545 * sin(_e562))), _e556);
let _e567 = ifQX;
let _e569 = v_2[2u];
let _e571 = v_2[0u];
let _e573 = v_2[1u];
ifQX = mix(_e567, (cos(vec3<f32>(_e569, _e571, _e573)) * _e544), _e556);
let _e578 = ifQY;
let _e579 = v_2[2u];
let _e580 = v_2[0u];
let _e581 = v_2[1u];
ifQY = mix(_e578, (sin(vec3<f32>(_e579, _e580, _e581)) * _e545), _e556);
}
if (_e537 < 0f) {
let _e587 = ifPX;
let _e590 = vec3(-(_e537));
ifPX = mix(_e587, (vec3<f32>(-0.14f, 0.2f, 0.74f) * _e506), _e590);
let _e592 = ifPY;
ifPY = mix(_e592, (sin(((vec3<f32>(5f, 4.2f, 4.6f) * _e497) + vec3<f32>(0f, 2f, 4f))) * 0.03f), _e590);
let _e598 = ifQX;
ifQX = mix(_e598, (vec3<f32>(-0.43f, 0.48f, -0.72f) * _e506), _e590);
let _e601 = ifQY;
ifQY = mix(_e601, (sin(((vec3<f32>(4.4f, 5.2f, 4.8f) * _e497) + vec3<f32>(1f, 3f, 5f))) * 0.03f), _e590);
}
let _e608 = given.uDrone;
let _e610 = given.uPad;
let _e612 = given.uTexture;
ifS = (vec3<f32>(0.5f, 0.5f, 0.03f) + (vec3<f32>(0.55f, 0.6f, 0.85f) * sqrt(clamp(vec3<f32>(_e608, _e610, _e612), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
let _e618 = ifTurn_f();
let _e622 = ifS[1u];
ifS[1u] = (_e622 * ((1.8f * _e618) - 1f));
let _e625 = given.uPhrase;
let _e631 = given.uLevel;
let _e635 = given.uKeys;
let _e637 = given.uMic;
ifT = vec3<f32>((0.03f + (0.9f * sqrt(clamp(_e625, 0f, 1f)))), (-0.02f - (0.55f * _e631)), (-0.02f - (0.8f * max(_e635, _e637))));
return;
}
fn ifPaper_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_11: vec2<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var d0_: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec3<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: i32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: i32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var phi_5929_: f32;
var phi_5923_: f32;
var phi_5916_: f32;
var phi_5915_: i32;
var local_9: f32;
var phi_5937_: f32;
var phi_5918_: f32;
var phi_5941_: f32;
var phi_5924_: vec3<f32>;
var phi_5931_: vec3<f32>;
var phi_5932_: vec3<f32>;
var phi_5942_: f32;
var phi_5943_: f32;
var phi_5944_: f32;
var phi_5948_: vec3<f32>;
var phi_5951_: vec3<f32>;
var local_10: f32;
ifPoles_f();
let _e542 = given.uOwn[5i];
let _e543 = max(_e542, 0f);
let _e545 = max(-(_e542), 0f);
let _e548 = given.uOwn[6i];
let _e549 = max(_e548, 0f);
let _e551 = max(-(_e548), 0f);
let _e554 = given.uOwn[7i];
let _e555 = max(_e554, 0f);
let _e557 = max(-(_e554), 0f);
let _e560 = given.uOwn[0i];
ifSz = exp2((_e560 * select(0.7f, 1.1f, (_e560 > 0f))));
let _e565 = ifSz;
ifCell = (_e565 * (1f + (0.5f * _e555)));
let _e569 = ifSz;
let _e570 = (0.6f * _e555);
let _e574 = (1f - (0.75f * _e557));
ifLen = ((_e569 * (1f + _e570)) * _e574);
let _e576 = ifSz;
ifThick = ((_e576 * (1f + (3.2f * _e555))) * (1f + (2.6f * _e557)));
let _e585 = (0.4f * _e545);
ifV = ((0.6f + (0.45f * _e543)) - _e585);
let _e592 = (*p_7)[1u];
let _e596 = (1f / max((1f - (((0.2f + (0.4f * _e543)) * (1f - _e545)) * _e592)), 0.15f));
let _e598 = (*p_7)[0u];
let _e599 = (*p_7)[1u];
q_11 = (vec2<f32>(_e598, (_e599 * 1.1764705f)) * _e596);
let _e603 = (_e543 > 0f);
if _e603 {
let _e605 = q_11[1u];
let _e606 = (*p_7)[1u];
q_11[1u] = mix(_e605, (((_e606 * 1.6666666f) * _e596) - 0.17f), _e543);
}
let _e613 = given.uRes[1u];
ifPx = (_e596 / _e613);
let _e615 = (*p_7)[1u];
ifBlur = (0.003f * smoothstep(0.25f, 0.6f, abs((_e615 + 0.02f))));
let _e620 = max(_e545, 0.01f);
let _e621 = (0.465f / _e620);
let _e622 = (*p_7);
let _e623 = length(_e622);
let _e624 = (_e545 > 0f);
phi_5929_ = 1f;
phi_5923_ = 1f;
if _e624 {
let _e630 = sqrt(max((1f - ((_e623 * _e623) / (_e621 * _e621))), 0f));
let _e631 = ifPx;
let _e635 = (1f - smoothstep((_e621 - (1.5f * _e631)), _e621, _e623));
let _e636 = q_11;
let _e637 = (*p_7);
q_11 = mix(_e636, (_e637 * ((asin(min((_e623 / _e621), 1f)) * _e621) / max(_e623, 0.0001f))), vec2(min((_e545 * 4f), 1f)));
if (_e635 <= 0f) {
let _e650 = (*p_7);
q_11 = _e650;
}
let _e652 = ifPx;
ifPx = (_e652 / max(_e630, 0.12f));
let _e654 = ifBlur;
ifBlur = mix(_e654, 0f, _e545);
phi_5929_ = _e635;
phi_5923_ = _e630;
}
let _e657 = phi_5929_;
let _e659 = phi_5923_;
let _e661 = given.uTime;
param_79 = (0.15f * sin((_e661 * 0.017f)));
let _e665 = rot_f((&param_79));
let _e668 = given.uSpace;
ifSun = ((_e665 * vec2<f32>(0.85f, -0.55f)) * (0.7f + (0.5f * _e668)));
let _e672 = q_11;
param_80 = _e672;
ifField_f((&param_80));
let _e673 = ifB;
let _e674 = length(_e673);
let _e677 = clamp((1f - (_e674 * 16f)), 0f, 1f);
let _e678 = ifB;
let _e682 = ifB;
let _e684 = vec2((length(_e678.xy) + 0.0001f));
let _e685 = (_e682.xy / _e684);
d0_ = _e685;
let _e686 = ifBx;
let _e689 = d0_[0u];
let _e691 = ifBy;
let _e694 = d0_[1u];
let _e697 = (((_e686.xy * _e689) + (_e691.xy * _e694)) / _e684);
let _e700 = (_e697 - (_e685 * dot(_e697, _e685)));
let _e706 = ifSz;
phi_5916_ = 0f;
phi_5915_ = -2i;
loop {
let _e709 = phi_5916_;
let _e711 = phi_5915_;
local_9 = _e709;
if (_e711 <= 2i) {
let _e715 = ifSz;
let _e716 = ((f32(_e711) * 0.013f) * _e715);
let _e717 = q_11;
param_81 = ((((_e717 + (_e685 * _e716)) + ((((_e700 * min(1f, (18f / (length(_e700) + 0.001f)))) * 0.5f) * _e716) * _e716)) * (110f / _e706)) + vec2<f32>(40f, 40f));
let _e726 = noise_f((&param_81));
local_10 = (_e709 + _e726);
continue;
} else {
break;
}
continuing {
let _e1028 = local_10;
phi_5916_ = _e1028;
phi_5915_ = (_e711 + 1i);
}
}
let _e730 = local_9;
let _e731 = (_e730 * 0.2f);
let _e732 = smoothstep(0.38f, 0.6f, _e731);
let _e734 = sqrt(smoothstep(0.004f, 0.085f, _e674));
let _e745 = ((mix(0.05f, 1f, (_e732 * _e734)) * mix(0.45f, 1f, _e734)) * (1f - ((0.4f * smoothstep(0.07f, 0.12f, _e674)) * (1f - smoothstep(0.14f, 0.24f, _e674)))));
phi_5937_ = _e677;
phi_5918_ = _e745;
if (_e549 > 0f) {
phi_5937_ = (_e677 * (1f - _e549));
phi_5918_ = mix(_e745, (0.3f + (0.7f * _e732)), _e549);
}
let _e753 = phi_5937_;
let _e755 = phi_5918_;
let _e756 = (_e551 > 0f);
phi_5941_ = _e755;
if _e756 {
phi_5941_ = (_e755 * mix(1f, smoothstep(0.06f, 0.2f, _e674), _e551));
}
let _e761 = phi_5941_;
let _e762 = (*p_7);
let _e767 = (1f - (0.22f * smoothstep(0.1f, 1.7f, length((_e762 - vec2<f32>(-0.6f, 0.45f))))));
let _e768 = q_11;
param_82 = floor((_e768 * 420f));
let _e771 = hash21_f((&param_82));
let _e772 = (_e771 - 0.5f);
let _e780 = (mix(vec3<f32>(0.93f, 0.945f, 0.965f), vec3<f32>(0.975f, 0.965f, 0.94f), vec3(clamp(((_e767 * 3f) - 2f), 0f, 1f))) * (_e767 + (0.02f * _e772)));
let _e783 = given.uOwn[3i];
phi_5924_ = _e780;
if (_e783 != 0f) {
param_83 = _e780;
let _e785 = (*p_7);
param_84 = _e785;
let _e786 = q_11;
param_85 = _e786;
param_86 = _e767;
param_87 = _e772;
let _e787 = ifGround_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
phi_5924_ = _e787;
}
let _e789 = phi_5924_;
phi_5931_ = _e789;
if _e624 {
let _e790 = (*p_7);
let _e793 = (*p_7);
let _e795 = (_e793 / vec2(_e621));
ifLoft = vec3<f32>(_e795.x, _e795.y, _e659);
let _e806 = (_e789 * (1f - (_e585 * (1f - smoothstep((0.093f / _e620), (0.53475f / _e620), length((_e790 - (vec2<f32>(0.2f, -0.24f) * _e621))))))));
if (_e657 <= 0f) {
return _e806;
}
phi_5931_ = _e806;
}
let _e809 = phi_5931_;
phi_5932_ = _e809;
if _e624 {
param_88 = vec3<f32>(0.9f, 0.9f, 0.9f);
let _e810 = (*p_7);
param_89 = _e810;
let _e811 = q_11;
param_90 = _e811;
param_91 = 1f;
param_92 = _e772;
let _e812 = ifGround_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
phi_5932_ = mix(_e809, _e812, vec3(_e545));
}
let _e816 = phi_5932_;
let _e817 = ifThrough;
let _e820 = given.uEnergy;
let _e825 = (_e816 * exp((-(_e817) * (0.5f + (1.3f * _e820)))));
ifShade = 0f;
ifInk = vec3<f32>(0f, 0f, 0f);
ifCov = 0f;
let _e826 = q_11;
let _e828 = ifQX[1u];
let _e830 = ifQY[1u];
let _e835 = given.uHits;
let _e839 = (length((_e826 - vec2<f32>(_e828, _e830))) - (0.34f * (1f - clamp(_e835, 0f, 1f))));
let _e847 = (((4f * _e835) * (1f - _e835)) * exp(((_e839 * -16.666668f) * (_e839 * 16.666668f))));
let _e851 = ((0.45f + (3.5f * _e753)) + (5f * _e847));
let _e856 = given.uTone;
let _e859 = given.uHigh;
let _e862 = (mix(1.25f, 0.8f, _e856) * (1.1f - (0.25f * _e859)));
let _e864 = (1f - smoothstep(0.17f, 0.25f, _e674));
let _e872 = ((smoothstep(0.5f, 0.6f, (_e731 + (0.35f * _e772))) * smoothstep(0.02f, 0.07f, _e674)) * (0.35f + (0.65f * _e864)));
phi_5942_ = _e872;
if _e756 {
phi_5942_ = (_e872 * mix(1f, smoothstep(0.1f, 0.3f, _e674), _e551));
}
let _e877 = phi_5942_;
phi_5943_ = _e877;
if (_e557 > 0f) {
phi_5943_ = (_e877 * _e574);
}
let _e881 = phi_5943_;
phi_5944_ = _e881;
if (_e555 > 0f) {
phi_5944_ = (_e881 * (1f - _e570));
}
let _e886 = phi_5944_;
phi_5948_ = _e825;
if (_e783 > 0f) {
let _e889 = ifGel;
phi_5948_ = (_e825 + (((vec3<f32>(0.3f, 0.3f, 0.3f) * _e886) + ((_e889 * (0.2f + (0.35f * _e820))) * smoothstep(0.1f, 0.8f, _e674))) * _e783));
}
let _e899 = phi_5948_;
let _e902 = given.uOwn[4i];
phi_5951_ = _e899;
if (_e902 > 0f) {
let _e904 = ifDye;
phi_5951_ = mix(_e899, (_e904.xyz * 0.55f), vec3(((0.8f * _e886) * _e902)));
}
let _e912 = phi_5951_;
let _e920 = ifGel;
if (_e864 > 0f) {
let _e929 = ifCell;
let _e931 = ifLen;
let _e933 = (0.0008f * _e862);
let _e934 = ifThick;
let _e936 = (clamp((_e761 + (0.5f * _e847)), 0f, 1f) * _e864);
let _e937 = q_11;
param_93 = _e937;
param_94 = (0.012f * _e929);
param_95 = (0.0125f * _e931);
param_96 = (_e933 * _e934);
param_97 = 17f;
param_98 = _e685;
param_99 = _e851;
param_100 = _e936;
param_101 = -1i;
ifLie_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100), (&param_101));
if (_e734 > 0.1f) {
let _e939 = ifCell;
let _e941 = ifLen;
let _e943 = ifThick;
let _e948 = q_11;
param_102 = _e948;
param_103 = (0.0105f * _e939);
param_104 = (0.0068f * _e941);
param_105 = (_e933 * _e943);
param_106 = 3f;
param_107 = _e685;
param_108 = (_e851 * 1.2f);
param_109 = (_e936 * smoothstep(0.1f, 0.4f, _e734));
param_110 = 0i;
ifLie_f((&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110));
}
}
let _e949 = ifSz;
let _e957 = ((_e949 * ((1f + (0.15f * _e555)) - (0.7f * _e557))) * (1f - (0.15f * _e543)));
let _e958 = ifSz;
let _e964 = ((_e958 * (1f + (2.2f * _e555))) * (1f + (2.2f * _e557)));
let _e965 = (0.2f * _e549);
if (_e674 > (0.11f - _e965)) {
let _e968 = ifSz;
let _e974 = q_11;
param_111 = _e974;
param_112 = (0.018f * _e968);
param_113 = (0.0255f * _e957);
param_114 = ((0.0016f * _e862) * _e964);
param_115 = 41f;
param_116 = (0.1f - _e965);
ifStand_f((&param_111), (&param_112), (&param_113), (&param_114), (&param_115), (&param_116));
}
if (_e674 > 0.2f) {
let _e976 = ifSz;
let _e981 = q_11;
param_117 = _e981;
param_118 = (0.026f * _e976);
param_119 = (0.033f * _e957);
param_120 = ((0.0021f * _e862) * _e964);
param_121 = 53f;
param_122 = 0.18f;
ifStand_f((&param_117), (&param_118), (&param_119), (&param_120), (&param_121), (&param_122));
}
let _e982 = ifShade;
let _e985 = (((_e912 * (1f - (0.72f * (_e886 * (1f - max(max(_e783, _e902), 0f)))))) * (vec3<f32>(1f, 1f, 1f) - (((vec3<f32>(1f, 1f, 1f) - (_e920 * 0.75f)) * 0.5f) * smoothstep(0.12f, 0.75f, _e674)))) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.82f, 0.8f, 0.75f) * _e982)));
if _e603 {
let _e986 = ifInk;
let _e987 = ifCov;
let _e991 = ifCov;
let _e994 = (*p_7)[1u];
return mix(mix(_e985, (_e986 / vec3(max(_e987, 0.001f))), vec3(_e991)), _e809, vec3((_e543 * smoothstep(0.1f, 0.5f, _e994))));
}
if _e624 {
let _e999 = ifLoft;
let _e1002 = ifInk;
let _e1003 = ifCov;
let _e1007 = ifCov;
return mix(_e809, (mix(_e985, (_e1002 / vec3(max(_e1003, 0.001f))), vec3(_e1007)) * mix(1f, (0.42f + (0.75f * clamp(dot(_e999, vec3<f32>(-0.55f, 0.5f, 0.67f)), 0f, 1f))), _e545)), vec3(_e657));
}
let _e1016 = ifInk;
let _e1017 = ifCov;
let _e1021 = ifCov;
return mix(_e985, (_e1016 / vec3(max(_e1017, 0.001f))), vec3(_e1021));
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_123: vec2<f32>;
var param_124: vec2<f32>;
let _e497 = given.uVar;
if (_e497 < 0.5f) {
let _e499 = (*p_8);
param_123 = _e499;
let _e500 = ifPaper_f((&param_123));
return _e500;
}
let _e501 = (*p_8);
param_124 = _e501;
let _e502 = ifFluid_f((&param_124));
return _e502;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_125: f32;
var phi_6133_: f32;
let _e497 = given.uStand[0u];
param_125 = _e497;
let _e498 = rot_f((&param_125));
let _e499 = (*p_9);
(*p_9) = (_e498 * _e499);
let _e503 = given.uBend[0u];
if (_e503 > 1.5f) {
let _e505 = (6.2831855f / _e503);
let _e506 = (*p_9);
let _e507 = length(_e506);
if (_e507 > 0.00001f) {
let _e510 = (*p_9)[1u];
let _e512 = (*p_9)[0u];
phi_6133_ = atan2(_e510, _e512);
} else {
phi_6133_ = 0f;
}
let _e515 = phi_6133_;
let _e522 = abs(((_e515 - (floor((_e515 / _e505)) * _e505)) - (3.1415927f / _e503)));
(*p_9) = (vec2<f32>(cos(_e522), sin(_e522)) * _e507);
}
let _e529 = given.uBend[1u];
let _e531 = (*p_9);
let _e532 = (*p_9);
let _e537 = (*p_9);
(*p_9) = (_e537 * max(0.2f, (1f + ((0.55f * _e529) * dot(_e531, _e532)))));
let _e541 = given.uBend[2u];
let _e544 = (*p_9)[1u];
let _e547 = given.uTime;
let _e551 = (*p_9)[1u];
let _e559 = (*p_9)[0u];
let _e564 = (*p_9)[0u];
let _e573 = (*p_9);
(*p_9) = (_e573 + (vec2<f32>((sin(((_e544 * 9f) + (_e547 * 0.53f))) + (0.6f * sin(((_e551 * 21f) - (_e547 * 0.71f))))), (sin(((_e559 * 8f) - (_e547 * 0.47f))) + (0.6f * sin(((_e564 * 19f) + (_e547 * 0.67f)))))) * (0.02f * _e541)));
let _e575 = (*p_9);
let _e578 = given.uStand[3u];
let _e582 = given.uStand;
return ((_e575 / vec2(_e578)) + _e582.yz);
}
fn main_1() {
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec3<f32>;
var param_129: vec2<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: vec2<f32>;
var phi_5883_: vec2<f32>;
var phi_5884_: vec3<f32>;
ifV = 0.6f;
ifSz = 1f;
ifCell = 1f;
ifLen = 1f;
ifThick = 1f;
ifStep = 0.118f;
ifSharp = 0f;
let _e502 = gl_FragCoord_1[0u];
let _e505 = given.uRes[1u];
let _e507 = gl_FragCoord_1[1u];
let _e509 = gl_FragCoord_1;
let _e514 = vec4<f32>(_e502, (_e505 - _e507), _e509.z, _e509.w).xy;
let _e516 = given.uRes;
let _e520 = ((_e514 - (_e516 * 0.5f)) / vec2(_e505));
let _e522 = given.uSize;
let _e525 = (_e520 / vec2((0.5f + _e522)));
let _e527 = given.uWorld;
let _e528 = (_e527 > 0.5f);
phi_5883_ = _e525;
if _e528 {
param_126 = _e525;
let _e529 = worldStand_f((&param_126));
phi_5883_ = _e529;
}
let _e531 = phi_5883_;
param_127 = _e531;
let _e532 = render_f((&param_127));
let _e533 = max(_e532, vec3<f32>(0f, 0f, 0f));
phi_5884_ = _e533;
if _e528 {
param_128 = _e533;
param_129 = _e520;
let _e534 = worldColour_f((&param_128), (&param_129));
phi_5884_ = _e534;
}
let _e536 = phi_5884_;
param_130 = _e536;
let _e538 = given.uHue;
param_131 = _e538;
let _e539 = hueShift_f((&param_130), (&param_131));
param_132 = _e539;
let _e540 = grade_f((&param_132));
let _e542 = given.uTime;
param_133 = (_e514 + vec2((fract(_e542) * 91.7f)));
let _e547 = hash21_f((&param_133));
let _e552 = clamp((_e540 + vec3(((_e547 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e552.x, _e552.y, _e552.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
