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
var<private> psMoved: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> psG: f32;
var<private> psPx: f32;
var<private> psRad: f32;
var<private> psPow: f32;
var<private> psV: vec2<f32>;
var<private> psC: array<vec3<f32>, 6>;
var<private> psDim: f32;
var<private> psNight: f32;
var<private> psDusk: f32;
var<private> psAx: f32;
var<private> psTurn: f32;
var<private> psFoot: f32;
var<private> psLamp: vec3<f32>;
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
var phi_6545_: bool;
let _e498 = given.uCalm;
let _e499 = (_e498 <= 0f);
phi_6545_ = _e499;
if _e499 {
let _e501 = given.uPull;
phi_6545_ = (_e501 <= 0f);
}
let _e504 = phi_6545_;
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
var phi_6918_: f32;
var phi_6919_: vec3<f32>;
var phi_6920_: f32;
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
phi_6918_ = _e518;
if (_e521 > 0f) {
let _e523 = (*c_5);
(*c_5) = max((_e523 + vec3((_e521 * (1f - (2f * min(_e518, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e531 = (*c_5);
param_3 = _e531;
let _e532 = worldLight_f((&param_3));
phi_6918_ = _e532;
}
let _e534 = phi_6918_;
let _e536 = given.uToned;
if (_e536 > 0f) {
let _e538 = clamp(_e534, 0f, 1f);
if (_e538 < 0.5f) {
let _e542 = given.uTones[0i];
let _e545 = given.uTones[1i];
phi_6919_ = mix(_e542, _e545, vec3(smoothstep(0f, 0.5f, _e538)));
} else {
let _e551 = given.uTones[1i];
let _e554 = given.uTones[2i];
phi_6919_ = mix(_e551, _e554, vec3(smoothstep(0.5f, 1f, _e538)));
}
let _e559 = phi_6919_;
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
phi_6920_ = mix(1f, (1f - _e584), -(_e586));
} else {
phi_6920_ = mix(1f, _e584, _e586);
}
let _e593 = phi_6920_;
let _e594 = (*c_5);
let _e596 = given.uMist;
(*c_5) = mix(_e594, _e596.xyz, vec3(clamp((_e579 * mix(1f, (1.4f * _e593), abs(_e586))), 0f, 1f)));
}
let _e605 = (*c_5);
let _e607 = given.uEdge;
let _e608 = (*p_1);
return (_e605 * (1f - (_e607 * smoothstep(0.3f, 1.05f, length((_e608 * vec2<f32>(0.8f, 1.1f)))))));
}
fn psS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e496 = (*x);
let _e497 = (*a);
let _e499 = (*b);
let _e500 = (*a);
(*x) = clamp(((_e496 - _e497) / (_e499 - _e500)), 0f, 1f);
let _e504 = (*x);
let _e505 = (*x);
let _e507 = (*x);
return ((_e504 * _e505) * (3f - (2f * _e507)));
}
fn psCut_f(d: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e497 = psPx;
let _e499 = psPx;
param_5 = _e499;
param_6 = -(_e497);
let _e500 = (*d);
param_7 = _e500;
let _e501 = psS_f((&param_5), (&param_6), (&param_7));
return _e501;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e499 = (*p_2);
let _e500 = floor(_e499);
let _e501 = (*p_2);
let _e502 = fract(_e501);
f = ((_e502 * _e502) * (vec2<f32>(3f, 3f) - (_e502 * 2f)));
param_8 = _e500;
let _e507 = hash21_f((&param_8));
param_9 = (_e500 + vec2<f32>(1f, 0f));
let _e509 = hash21_f((&param_9));
let _e511 = f[0u];
param_10 = (_e500 + vec2<f32>(0f, 1f));
let _e514 = hash21_f((&param_10));
param_11 = (_e500 + vec2<f32>(1f, 1f));
let _e516 = hash21_f((&param_11));
let _e517 = f[0u];
let _e520 = f[1u];
return mix(mix(_e507, _e509, _e511), mix(_e514, _e516, _e517), _e520);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e494 = (*k);
(*k) = clamp(_e494, 0f, 4f);
let _e496 = (*k);
let _e498 = i32(floor(_e496));
let _e501 = given.uKind[_e498];
let _e506 = given.uKind[min((_e498 + 1i), 4i)];
let _e507 = (*k);
return mix(_e501, _e506, vec3(fract(_e507)));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e494 = (*x_1);
let _e496 = (clamp(_e494, 0f, 1f) * 15f);
let _e498 = i32(floor(_e496));
let _e501 = given.uBands[_e498];
let _e506 = given.uBands[min((_e498 + 1i), 15i)];
return mix(_e501, _e506, fract(_e496));
}
fn psGlint_f(g: ptr<function, vec4<f32>>) -> f32 {
var param_12: f32;
var param_13: f32;
var param_14: f32;
let _e498 = (*g)[3u];
let _e503 = given.uKeys;
let _e507 = given.uHits;
let _e512 = given.uTime;
let _e514 = (*g)[3u];
param_12 = 0.6f;
param_13 = 0.1f;
let _e522 = (*g)[2u];
param_14 = _e522;
let _e523 = psS_f((&param_12), (&param_13), (&param_14));
return (((step(0.972f, fract((_e498 * 313f))) * ((0.1f + (0.6f * _e503)) + (0.5f * _e507))) * (0.5f + (0.5f * sin(((_e512 * 0.7f) + (_e514 * 400f)))))) * _e523);
}
fn psNow_f(at: ptr<function, f32>) -> f32 {
let _e494 = (*at);
let _e496 = given.uLoop;
(*at) = ((_e494 - _e496) * 8f);
let _e500 = given.uTone;
let _e504 = given.uEnergy;
let _e507 = (*at);
let _e509 = (*at);
return ((0.92f + (0.16f * _e500)) + (((0.12f + (0.3f * _e504)) * exp((-(_e507) * _e509))) * clamp((4f * sin((3.1415927f * _e496))), 0f, 1f)));
}
fn psDot_f(g_1: ptr<function, vec4<f32>>, square: ptr<function, f32>) -> f32 {
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
param_15 = 0.34f;
param_16 = 0.74f;
let _e502 = (*g_1)[2u];
param_17 = _e502;
let _e503 = psS_f((&param_15), (&param_16), (&param_17));
let _e506 = psV;
let _e511 = (*square);
let _e512 = psG;
let _e514 = psPx;
param_18 = 1.2f;
param_19 = 3.6f;
param_20 = ((_e511 * _e512) / _e514);
let _e516 = psS_f((&param_18), (&param_19), (&param_20));
return mix(0.96f, (((1f - (0.62f * _e503)) + (0.42f * dot(_e506, vec2<f32>(-0.6f, 0.8f)))) * 1.06f), _e516);
}
fn psDye_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e494 = (*c_6);
let _e495 = dot(_e494, vec3<f32>(0.3f, 0.6f, 0.1f));
let _e498 = (*c_6);
(*c_6) = (vec3((0.15f + (0.06f * _e495))) + (_e498 * 0.74f));
let _e502 = (*c_6);
let _e508 = given.uOwn[1i];
return clamp(mix(_e502, vec3(((1.35f * _e495) - 0.1f)), vec3((0.75f * clamp(-(_e508), 0f, 1f)))), vec3<f32>(0.04f, 0.04f, 0.04f), vec3<f32>(0.95f, 0.95f, 0.95f));
}
fn psIn_f(d_1: ptr<function, f32>) -> f32 {
var param_21: f32;
var param_22: f32;
var param_23: f32;
let _e497 = psG;
let _e499 = psG;
param_21 = (-0.4f * _e497);
param_22 = (0.4f * _e499);
let _e501 = (*d_1);
param_23 = _e501;
let _e502 = psS_f((&param_21), (&param_22), (&param_23));
return _e502;
}
fn psSkin_f(k_1: ptr<function, i32>, h_1: ptr<function, f32>, dye: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) -> vec3<f32> {
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: vec3<f32>;
var phi_6813_: vec3<f32>;
var phi_6811_: vec3<f32>;
var phi_6812_: vec3<f32>;
var phi_6807_: vec3<f32>;
var phi_6808_: vec3<f32>;
var phi_6809_: f32;
var phi_6810_: vec3<f32>;
let _e501 = (*k_1);
let _e508 = (_e501 - (i32(floor((f32(_e501) / f32(3i)))) * 3i));
param_24 = 0.02f;
param_25 = 0.5f;
let _e509 = (*a_1);
param_26 = _e509;
let _e510 = psS_f((&param_24), (&param_25), (&param_26));
(*a_1) = _e510;
let _e511 = (*h_1);
if (_e511 < 0.5f) {
let _e513 = (_e508 == 0i);
if _e513 {
let _e515 = psC[4i];
phi_6813_ = (_e515 * 0.45f);
} else {
let _e520 = psC[select(5i, 3i, (_e508 == 1i))];
phi_6813_ = _e520;
}
let _e522 = phi_6813_;
let _e523 = (*dye);
let _e526 = (*a_1);
return mix(_e522, (_e523 * select(0.8f, 0.35f, _e513)), vec3((0.25f * _e526)));
}
let _e530 = (*h_1);
if (_e530 < 0.84f) {
if (_e508 == 0i) {
let _e534 = psC[3i];
phi_6812_ = (_e534 * 0.8f);
} else {
if (_e508 == 1i) {
let _e538 = psC[4i];
phi_6811_ = (_e538 * 0.5f);
} else {
let _e541 = psC[2i];
phi_6811_ = _e541;
}
let _e543 = phi_6811_;
phi_6812_ = _e543;
}
let _e545 = phi_6812_;
let _e546 = (*dye);
let _e547 = (*a_1);
return mix(_e545, _e546, vec3((0.9f * _e547)));
}
if (_e508 == 0i) {
let _e553 = psC[5i];
phi_6808_ = _e553;
} else {
if (_e508 == 1i) {
let _e556 = psC[0i];
phi_6807_ = _e556;
} else {
let _e558 = psC[1i];
phi_6807_ = (_e558 * 0.7f);
}
let _e561 = phi_6807_;
phi_6808_ = _e561;
}
let _e563 = phi_6808_;
let _e564 = (*k_1);
if (_e564 > 5i) {
phi_6810_ = _e563;
} else {
let _e566 = (*k_1);
let _e570 = given.uKind[(_e566 / 3i)];
param_27 = _e570;
let _e571 = psDye_f((&param_27));
let _e572 = (*k_1);
if (_e572 < 3i) {
let _e575 = given.uDrone;
phi_6809_ = _e575;
} else {
let _e577 = given.uPad;
phi_6809_ = _e577;
}
let _e579 = phi_6809_;
phi_6810_ = mix(_e563, _e571, vec3((0.9f * _e579)));
}
let _e584 = phi_6810_;
return _e584;
}
fn psDyeOf_f(m: ptr<function, vec4<f32>>) -> vec3<f32> {
var param_28: vec3<f32>;
let _e495 = (*m);
let _e498 = (*m)[3u];
param_28 = (_e495.xyz / vec3(max(_e498, 0.004f)));
let _e502 = psDye_f((&param_28));
return _e502;
}
fn smin_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e496 = (*b_1);
let _e497 = (*a_2);
let _e500 = (*k_2);
let _e503 = clamp((0.5f + ((0.5f * (_e496 - _e497)) / _e500)), 0f, 1f);
let _e504 = (*b_1);
let _e505 = (*a_2);
let _e507 = (*k_2);
return (mix(_e504, _e505, _e503) - ((_e507 * _e503) * (1f - _e503)));
}
fn psSmax_f(a_3: ptr<function, f32>, b_2: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
var param_29: f32;
var param_30: f32;
var param_31: f32;
let _e499 = (*a_3);
let _e501 = (*b_2);
param_29 = -(_e499);
param_30 = -(_e501);
let _e503 = (*k_3);
param_31 = _e503;
let _e504 = smin_f((&param_29), (&param_30), (&param_31));
return -(_e504);
}
fn psH_f(n: ptr<function, f32>) -> f32 {
let _e494 = (*n);
(*n) = fract((_e494 * 0.1031f));
let _e497 = (*n);
let _e499 = (*n);
(*n) = (_e499 * (_e497 + 33.33f));
let _e501 = (*n);
let _e502 = (*n);
let _e504 = (*n);
(*n) = (_e504 * (_e501 + _e502));
let _e506 = (*n);
return fract(_e506);
}
fn psHeaps_f(x_2: ptr<function, f32>, wide: ptr<function, f32>, seed: ptr<function, f32>, steep: ptr<function, f32>) -> f32 {
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var phi_6800_: f32;
var phi_6799_: i32;
var phi_6801_: f32;
var phi_6802_: f32;
var local: f32;
var local_1: f32;
let _e504 = (*x_2);
let _e505 = (*wide);
let _e507 = (*seed);
phi_6800_ = -9f;
phi_6799_ = -1i;
loop {
let _e512 = phi_6800_;
let _e514 = phi_6799_;
local = _e512;
if (_e514 <= 1i) {
let _e517 = (floor(((_e504 / _e505) + (_e507 * 0.37f))) + f32(_e514));
let _e519 = (*seed);
param_32 = ((_e517 * 1.7f) + (_e519 * 13.1f));
let _e522 = psH_f((&param_32));
let _e524 = fract((_e522 * 57.1f));
let _e529 = (*seed);
let _e532 = (*wide);
let _e534 = (*wide);
let _e539 = given.uTime;
let _e549 = (*x_2);
let _e550 = (_e549 - ((((_e517 + 0.5f) + (0.5f * (_e522 - 0.5f))) - (_e529 * 0.37f)) * _e532));
if (_e550 < 0f) {
phi_6801_ = (0.72f + (0.4f * _e522));
} else {
phi_6801_ = (1.1f - (0.35f * _e524));
}
let _e557 = phi_6801_;
let _e562 = given.uOwn[7i];
let _e565 = (0.05f * max(-(_e562), 0f));
let _e566 = (*wide);
let _e568 = (*wide);
let _e573 = (*wide);
let _e575 = (*wide);
let _e580 = ((sqrt((((_e550 * _e550) + 0.00012f) + ((_e565 * _e566) * _e568))) - 0.011f) - (sqrt((0.00012f + ((_e565 * _e573) * _e575))) - 0.010954451f));
let _e581 = max(_e562, 0f);
phi_6802_ = _e580;
if (_e581 > 0f) {
let _e583 = (*wide);
let _e585 = (0.085f + (0.05f * _e583));
let _e587 = ((_e580 / _e585) + _e522);
param_33 = 0.9f;
param_34 = 1f;
param_35 = fract(_e587);
let _e590 = psS_f((&param_33), (&param_34), (&param_35));
phi_6802_ = mix(_e580, (_e585 * max(((floor(_e587) + _e590) - _e522), 0f)), _e581);
}
let _e597 = phi_6802_;
let _e598 = (*steep);
let _e600 = (*wide);
let _e608 = (*wide);
param_36 = _e512;
param_37 = (_e598 * (((_e534 * (0.06f + (0.44f * _e524))) * (1f + (0.12f * sin(((_e539 * (0.021f + (0.017f * _e522))) + (_e522 * 40f)))))) - ((_e557 * _e597) * (1f - (0.28f * min((_e597 / _e600), 1.4f))))));
param_38 = (0.02f * _e608);
let _e610 = psSmax_f((&param_36), (&param_37), (&param_38));
local_1 = _e610;
continue;
} else {
break;
}
continuing {
let _e616 = local_1;
phi_6800_ = _e616;
phi_6799_ = (_e514 + 1i);
}
}
let _e613 = local;
return _e613;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_394_: bool;
var phi_401_: bool;
var phi_408_: bool;
let _e495 = (*uv)[0u];
let _e496 = (_e495 < 0f);
phi_394_ = _e496;
if !(_e496) {
let _e498 = (*uv)[0u];
phi_394_ = (_e498 > 1f);
}
let _e501 = phi_394_;
phi_401_ = _e501;
if !(_e501) {
let _e504 = (*uv)[1u];
phi_401_ = (_e504 < 0f);
}
let _e507 = phi_401_;
phi_408_ = _e507;
if !(_e507) {
let _e510 = (*uv)[1u];
phi_408_ = (_e510 > 1f);
}
let _e513 = phi_408_;
if _e513 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e514 = (*uv);
let _e515 = textureSample(uMapT, uMapS, _e514);
return _e515;
}
fn psTri_f(o: ptr<function, f32>, a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e497 = (*b_3);
let _e498 = (*a_4);
let _e499 = (*o);
let _e504 = (*c_7);
let _e505 = (*o);
return mix(mix(_e497, _e498, vec3(clamp(-(_e499), 0f, 1f))), _e504, vec3(clamp(_e505, 0f, 1f)));
}
fn hash31_f(p_3: ptr<function, vec3<f32>>) -> f32 {
let _e494 = (*p_3);
(*p_3) = fract((_e494 * 0.1031f));
let _e497 = (*p_3);
let _e498 = (*p_3);
let _e502 = (*p_3);
(*p_3) = (_e502 + vec3(dot(_e497, (_e498.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e506 = (*p_3)[0u];
let _e508 = (*p_3)[1u];
let _e511 = (*p_3)[2u];
return fract(((_e506 + _e508) * _e511));
}
fn psWide_f(y: ptr<function, f32>) -> f32 {
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var phi_6719_: f32;
var phi_6720_: f32;
let _e500 = (*y);
let _e502 = psRad;
let _e503 = ((_e500 - -0.42f) / _e502);
if (_e503 < 0f) {
phi_6719_ = (-0.62f * _e503);
} else {
phi_6719_ = _e503;
}
let _e507 = phi_6719_;
let _e508 = (*y);
if (_e508 < -0.42f) {
let _e510 = psPow;
phi_6720_ = max(_e510, 2f);
} else {
let _e512 = psPow;
phi_6720_ = _e512;
}
let _e514 = phi_6720_;
let _e515 = psRad;
param_39 = 0.3f;
param_40 = 0.45f;
let _e523 = (*y);
param_41 = _e523;
let _e524 = psS_f((&param_39), (&param_40), (&param_41));
param_42 = (_e515 * pow(max((1f - pow((_e507 + 0.0001f), _e514)), 0f), (1f / _e514)));
param_43 = (0.155f + (0.02f * _e524));
param_44 = 0.1f;
let _e527 = psSmax_f((&param_42), (&param_43), (&param_44));
return _e527;
}
fn psGrain_f(q_1: ptr<function, vec2<f32>>, turned: ptr<function, f32>) -> vec4<f32> {
var best: vec4<f32>;
var param_45: f32;
var param_46: vec3<f32>;
var c_8: vec2<f32>;
var phi_6722_: i32;
var phi_6723_: f32;
var phi_6724_: i32;
let _e500 = (*q_1)[1u];
let _e501 = psG;
let _e502 = (_e500 / _e501);
best = vec4<f32>(0f, 0f, 9f, 0f);
phi_6722_ = 0i;
loop {
let _e506 = phi_6722_;
if (_e506 < 2i) {
let _e509 = (floor((_e502 - 0.5f)) + f32(_e506));
let _e510 = (*turned);
phi_6723_ = 1f;
if (_e510 > 0.5f) {
let _e513 = psG;
param_45 = (0.06f + ((((_e509 + 0.5f) * _e513) - 0.06f) * 1.1f));
let _e518 = psWide_f((&param_45));
phi_6723_ = max(_e518, 0.1f);
}
let _e521 = phi_6723_;
let _e523 = (*q_1)[0u];
let _e525 = psG;
let _e526 = ((_e523 * _e521) / _e525);
phi_6724_ = 0i;
loop {
let _e530 = phi_6724_;
if (_e530 < 2i) {
let _e533 = (floor((_e526 - 0.5f)) + f32(_e530));
param_46 = vec3<f32>(_e533, _e509, 7f);
let _e536 = hash31_f((&param_46));
let _e543 = ((vec2<f32>(_e533, _e509) + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(_e536, fract((_e536 * 61.7f))) - vec2<f32>(0.5f, 0.5f)) * 0.56f));
c_8 = _e543;
let _e545 = (vec2<f32>(_e526, _e502) - _e543);
let _e551 = (dot(_e545, _e545) * (0.75f + (0.6f * fract((_e536 * 17.3f)))));
let _e553 = best[2u];
if (_e551 < _e553) {
let _e556 = c_8[0u];
let _e557 = psG;
let _e561 = c_8[1u];
let _e562 = psG;
best = vec4<f32>(((_e556 * _e557) / _e521), (_e561 * _e562), _e551, _e536);
psV = _e545;
}
continue;
} else {
break;
}
continuing {
phi_6724_ = (_e530 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_6722_ = (_e506 + 1i);
}
}
let _e568 = best[2u];
best[2u] = sqrt(_e568);
let _e570 = best;
return _e570;
}
fn psPanes_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var g_2: vec4<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var wall: vec3<f32>;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var m_1: vec4<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec4<f32>;
var param_74: f32;
var param_75: i32;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: f32;
var param_80: i32;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec3<f32>;
var param_106: vec4<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec4<f32>;
var param_113: f32;
var param_114: f32;
var param_115: vec3<f32>;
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
var m_2: vec4<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: vec4<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var q_2: vec2<f32>;
var param_136: vec2<f32>;
var c_9: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var n_1: vec2<f32>;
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
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var q_3: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: f32;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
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
var fq: vec2<f32>;
var param_197: f32;
var param_198: f32;
var phi_6820_: f32;
var phi_6830_: vec3<f32>;
var phi_6823_: f32;
var phi_6814_: i32;
var phi_4324_: bool;
var phi_6816_: f32;
var phi_4449_: bool;
var phi_6836_: vec3<f32>;
var phi_6835_: vec3<f32>;
var phi_6834_: f32;
var phi_6849_: vec3<f32>;
var phi_6848_: vec3<f32>;
var phi_6844_: i32;
var phi_4854_: bool;
var phi_6889_: vec3<f32>;
var phi_6890_: vec3<f32>;
var phi_6898_: vec3<f32>;
var phi_6845_: f32;
var phi_6853_: f32;
var phi_6851_: vec3<f32>;
var local_2: vec3<f32>;
var phi_5222_: bool;
var phi_5230_: bool;
var phi_6867_: vec3<f32>;
var phi_6854_: i32;
var phi_6883_: vec3<f32>;
var phi_6873_: i32;
var phi_6911_: vec3<f32>;
var phi_6905_: vec3<f32>;
var phi_6864_: vec3<f32>;
var phi_6869_: vec3<f32>;
var phi_6868_: vec3<f32>;
var phi_6870_: vec3<f32>;
var phi_6871_: vec3<f32>;
var phi_6872_: vec3<f32>;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
let _e655 = (*p_4);
param_47 = _e655;
param_48 = 0f;
let _e656 = psGrain_f((&param_47), (&param_48));
g_2 = _e656;
let _e658 = g_2[3u];
let _e660 = fract((_e658 * 91.3f));
let _e662 = fract((_e658 * 37.7f));
let _e663 = (*p_4);
let _e665 = length((_e663 - vec2<f32>(0.29f, 0.03f)));
let _e668 = given.uOwn[4i];
param_49 = _e668;
param_50 = vec3<f32>(0.15f, 0.18f, 0.21f);
param_51 = vec3<f32>(0.88f, 0.91f, 0.88f);
param_52 = vec3<f32>(0.36f, 0.64f, 0.7f);
let _e669 = psTri_f((&param_49), (&param_50), (&param_51), (&param_52));
let _e671 = psDusk;
let _e675 = psNight;
let _e677 = mix(mix(_e669, (_e669 * vec3<f32>(1.05f, 0.62f, 0.44f)), vec3(_e671)), (_e669 * vec3<f32>(0.18f, 0.26f, 0.42f)), vec3(_e675));
wall = _e677;
let _e680 = given.uOwn[0i];
param_53 = _e680;
param_54 = vec3<f32>(0.66f, 0.75f, 0.86f);
param_55 = vec3<f32>(1f, 0.79f, 0.5f);
param_56 = vec3<f32>(1f, 0.4f, 0.16f);
let _e681 = psTri_f((&param_53), (&param_54), (&param_55), (&param_56));
param_57 = -0.1f;
param_58 = 0.5f;
let _e683 = (*p_4)[1u];
param_59 = _e683;
let _e684 = psS_f((&param_57), (&param_58), (&param_59));
param_60 = 0.3f;
param_61 = 1.2f;
param_62 = _e665;
let _e689 = psS_f((&param_60), (&param_61), (&param_62));
let _e695 = given.uSpace;
let _e704 = given.uLevel;
let _e712 = psDusk;
let _e715 = psDusk;
param_63 = 0.125f;
param_64 = 0.085f;
param_65 = _e665;
let _e721 = psS_f((&param_63), (&param_64), (&param_65));
let _e723 = given.uMic;
let _e728 = mix((mix(((_e677 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.66f, 0.78f, 0.8f), vec3((_e684 * 0.8f)))) * (1f - (0.16f * _e689))), _e681, vec3((0.55f * exp((-(_e665) * (3.6f - (1.2f * _e695))))))) + ((_e681 * (0.08f + (0.16f * _e704))) * exp((_e665 * -5.5f)))), min((_e681 + vec3<f32>(0.17f, (0.17f + (0.22f * _e712)), (0.17f + (0.2f * _e715)))), vec3<f32>(1f, 1f, 1f)), vec3((_e721 * (0.85f + (0.15f * _e723)))));
let _e731 = given.uOwn[2i];
let _e733 = exp2((0.9f * _e731));
let _e737 = given.uOwn[6i];
let _e738 = max(_e737, 0f);
let _e742 = psC[4i];
let _e748 = given.uOwn[5i];
let _e749 = (0.15f * _e748);
let _e752 = g_2[0u];
let _e755 = g_2[0u];
let _e761 = g_2[0u];
let _e764 = g_2[0u];
let _e772 = (((0.13f * exp((((-0.4f - _e752) * (_e755 + 0.4f)) * 9f))) - (0.07f * exp((((0.3f - _e761) * (_e764 - 0.3f)) * 16f)))) * (1f + _e731));
let _e773 = (_e738 > 0f);
phi_6820_ = _e772;
if _e773 {
let _e774 = g_2[0u];
let _e776 = g_2[0u];
phi_6820_ = mix(_e772, ((0.2f * exp(((-(_e774) * _e776) * 20f))) - 0.17f), _e738);
}
let _e784 = phi_6820_;
phi_6830_ = (_e742 * 0.5f);
phi_6823_ = (-0.62f - (0.2f * _e738));
phi_6814_ = 0i;
loop {
let _e786 = phi_6830_;
let _e788 = phi_6823_;
let _e790 = phi_6814_;
let _e791 = (_e790 < 8i);
phi_4324_ = _e791;
if _e791 {
let _e792 = (*p_4)[1u];
phi_4324_ = (_e792 < ((-0.2f + (0.42f * _e733)) + _e749));
}
let _e795 = phi_4324_;
phi_6835_ = _e786;
phi_6834_ = _e788;
if _e795 {
let _e796 = f32(_e790);
if (_e790 == 5i) {
phi_6816_ = 1.25f;
} else {
phi_6816_ = (1f - (0.085f * _e796));
}
let _e801 = phi_6816_;
let _e802 = g_2[0u];
param_66 = vec2<f32>(clamp((0.5f + (_e802 * 0.42f)), 0f, 1f), (0.93f - (0.1f * _e796)));
let _e809 = piece_f((&param_66));
m_1 = _e809;
let _e811 = m_1[3u];
let _e813 = given.uEnergy;
let _e816 = clamp((_e811 * (0.65f + _e813)), 0f, 1f);
let _e817 = g_2[0u];
let _e819 = (_e796 * 2f);
let _e823 = g_2[0u];
let _e827 = g_2[0u];
param_67 = (_e796 + 5f);
let _e831 = psH_f((&param_67));
param_68 = (_e827 + ((0.004f * sin(((_e817 * 37f) + _e819))) * sin((_e823 * 13f))));
param_69 = _e801;
param_70 = (_e796 + 1f);
param_71 = ((0.62f * _e733) * (0.8f + (0.5f * _e831)));
let _e835 = psHeaps_f((&param_68), (&param_69), (&param_70), (&param_71));
let _e850 = g_2[0u];
let _e858 = max(((((((_e835 - 0.52f) - (0.16f * _e738)) + (0.06f * _e796)) + (0.04f * _e816)) + _e749) + (_e784 * min((_e796 * 0.25f), 1f))), (_e788 + ((0.007f + (0.03f * _e816)) * (0.55f + (0.45f * sin(((_e850 * 3f) + _e819)))))));
let _e860 = g_2[1u];
let _e861 = psG;
let _e863 = (_e860 > (_e788 - _e861));
local_4 = _e858;
phi_4449_ = _e863;
if _e863 {
let _e864 = g_2[1u];
phi_4449_ = (_e864 < (_e858 + 0.02f));
}
let _e868 = phi_4449_;
phi_6836_ = _e786;
if _e868 {
let _e869 = g_2[1u];
param_72 = (_e796 + 0.7f);
let _e872 = psH_f((&param_72));
let _e876 = g_2[0u];
let _e884 = ((((_e858 - _e869) / (0.013f + (0.011f * _e872))) + (0.5f * sin(((_e876 * 9f) + _e796)))) + (0.3f * (_e660 - 0.5f)));
let _e885 = floor(_e884);
param_73 = _e809;
let _e886 = psDyeOf_f((&param_73));
let _e889 = (_e796 * 17f);
param_74 = (((_e885 - 1f) * 3.7f) + _e889);
let _e891 = psH_f((&param_74));
param_75 = _e790;
param_76 = _e891;
param_77 = _e886;
param_78 = _e816;
let _e892 = psSkin_f((&param_75), (&param_76), (&param_77), (&param_78));
param_79 = ((_e885 * 3.7f) + _e889);
let _e895 = psH_f((&param_79));
param_80 = _e790;
param_81 = _e895;
param_82 = _e886;
param_83 = _e816;
let _e896 = psSkin_f((&param_80), (&param_81), (&param_82), (&param_83));
param_84 = 0f;
param_85 = 0.2f;
param_86 = fract(_e884);
let _e898 = psS_f((&param_84), (&param_85), (&param_86));
let _e901 = g_2[1u];
param_87 = 0f;
param_88 = 0.16f;
param_89 = (_e858 - _e901);
let _e903 = psS_f((&param_87), (&param_88), (&param_89));
let _e907 = g_2[1u];
param_90 = (_e907 - _e788);
let _e909 = psIn_f((&param_90));
phi_6836_ = mix(_e786, (mix(_e892, _e896, vec3(_e898)) * (1f - (0.22f * _e903))), vec3(_e909));
}
let _e913 = phi_6836_;
let _e914 = g_2[1u];
local_3 = _e913;
if (_e858 > (_e914 + 0.15f)) {
phi_6835_ = _e913;
phi_6834_ = _e858;
break;
}
continue;
} else {
break;
}
continuing {
let _e1759 = local_3;
phi_6830_ = _e1759;
let _e1762 = local_4;
phi_6823_ = _e1762;
phi_6814_ = (_e790 + 1i);
}
}
let _e919 = phi_6835_;
let _e921 = phi_6834_;
let _e923 = g_2[1u];
let _e924 = (_e921 - _e923);
let _e926 = given.uCue;
let _e927 = g_2[0u];
param_91 = 0.75f;
param_92 = 0.2f;
param_93 = abs(((_e927 + 0.6f) - (1.6f * (1f - _e926))));
let _e933 = psS_f((&param_91), (&param_92), (&param_93));
let _e937 = given.uKind[4i];
param_94 = _e937;
let _e938 = psDye_f((&param_94));
let _e939 = mix(_e938, vec3<f32>(1f, 0.8f, 0.45f), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e941 = psC[5i];
let _e944 = given.uKind[3i];
param_95 = _e944;
let _e945 = psDye_f((&param_95));
let _e947 = given.uPhrase;
let _e951 = g_2[0u];
param_96 = 0.022f;
param_97 = 0.006f;
param_98 = ((_e924 + (0.01f * sin((_e951 * 14f)))) + (0.012f * _e662));
let _e958 = psS_f((&param_96), (&param_97), (&param_98));
param_99 = 0.1f;
param_100 = 0.06f;
param_101 = (_e924 + (0.02f * _e662));
let _e964 = psS_f((&param_99), (&param_100), (&param_101));
let _e969 = given.uHits;
let _e970 = (1f - _e969);
let _e974 = g_2[0u];
let _e976 = max(-(_e737), 0f);
param_102 = (0.27f + (0.08f * _e970));
param_103 = 0.06f;
param_104 = (length(vec2<f32>(((_e974 + (0.36f * (1f - (0.7f * (_e976 + _e738))))) - (0.32f * _e970)), (_e924 * 1.8f))) + (0.06f * _e662));
let _e989 = psS_f((&param_102), (&param_103), (&param_104));
let _e995 = given.uKind[2i];
param_105 = _e995;
let _e996 = psDye_f((&param_105));
let _e998 = given.uTexture;
param_106 = _e656;
param_107 = 1f;
let _e1006 = psDot_f((&param_106), (&param_107));
let _e1009 = (_e1006 * (0.84f + (0.32f * _e660)));
let _e1010 = psLamp;
let _e1012 = g_2[0u];
param_108 = (0.5f + (_e1012 * 0.42f));
let _e1015 = psNow_f((&param_108));
param_109 = 0.02f;
param_110 = 0f;
param_111 = _e924;
let _e1018 = psS_f((&param_109), (&param_110), (&param_111));
let _e1026 = psLamp;
param_112 = _e656;
let _e1027 = psGlint_f((&param_112));
let _e1029 = (mix((mix(mix(mix(mix(_e919, mix(_e941, _e945, vec3((0.75f * _e947))), vec3((0.85f * _e958))), _e939, vec3(((_e926 * _e933) * _e964))), (_e939 * 1.1f), vec3((_e969 * _e989))), _e996, vec3((0.8f * clamp((((_e998 * 0.08f) - _e662) * 40f), 0f, 1f)))) * ((_e1010 * _e1009) * _e1015)), _e681, vec3((((0.5f * _e1018) + 0.15f) * exp((_e665 * -4.5f))))) + (_e1026 * _e1027));
phi_6849_ = _e728;
if _e773 {
let _e1030 = (*p_4)[1u];
let _e1031 = (_e1030 + 0.05f);
param_113 = fract(((_e1031 * 1.7f) + 0.5f));
let _e1035 = band_f((&param_113));
let _e1041 = ((0.004f + (0.005f * _e1035)) + (0.008f * clamp((-0.05f - _e1030), 0f, 1f)));
let _e1043 = psC[3i];
let _e1047 = given.uLoop;
param_114 = (4f * fract(((0.5f + (_e1031 * 2f)) + (0.1f * _e1047))));
let _e1052 = kindColour_f((&param_114));
param_115 = _e1052;
let _e1053 = psDye_f((&param_115));
let _e1055 = psLamp;
let _e1057 = psPx;
let _e1061 = (*p_4)[0u];
let _e1062 = (*p_4)[1u];
let _e1065 = given.uTime;
param_116 = (_e1041 + _e1057);
param_117 = (_e1041 * 0.3f);
param_118 = abs((_e1061 + (0.003f * sin(((_e1062 * 30f) + (_e1065 * 0.3f))))));
let _e1072 = psS_f((&param_116), (&param_117), (&param_118));
let _e1076 = (*p_4)[1u];
let _e1078 = (_e1065 * 9f);
phi_6849_ = mix(_e728, (mix(_e1043, _e1053, vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1055), vec3((((_e738 * _e1072) * step(_e1031, 0.03f)) * (0.6f + (0.4f * sin(((_e1076 * 90f) + (_e1078 - (floor((_e1078 / 6.2831855f)) * 6.2831855f)))))))));
}
let _e1091 = phi_6849_;
let _e1093 = (*p_4)[0u];
let _e1094 = (_e1093 + 0.9f);
phi_6848_ = _e1091;
phi_6844_ = 0i;
loop {
let _e1096 = phi_6848_;
let _e1098 = phi_6844_;
local_2 = _e1096;
let _e1100 = psG;
let _e1102 = ((_e1098 < 2i) && (_e924 < _e1100));
phi_4854_ = _e1102;
if _e1102 {
phi_4854_ = (_e738 < 0.9f);
}
let _e1105 = phi_4854_;
if _e1105 {
let _e1110 = (floor(((_e1094 * 8.888889f) - 0.5f)) + f32(_e1098));
if ((_e1110 < 0f) || (_e1110 > 15f)) {
phi_6898_ = _e1096;
continue;
}
param_119 = (_e1110 + 2.3f);
let _e1115 = psH_f((&param_119));
let _e1119 = given.uBands[i32(_e1110)];
let _e1120 = (*p_4)[1u];
let _e1122 = max((0.5f - _e1120), 0f);
let _e1129 = given.uTime;
let _e1134 = (*p_4)[1u];
let _e1143 = abs((_e1094 - ((((_e1110 + 0.5f) + (0.6f * (_e1115 - 0.5f))) * 0.1125f) + (((0.004f * sin(((_e1129 * 0.4f) + _e1110))) + (0.003f * sin(((_e1134 * 9f) + _e1110)))) * _e1122))));
let _e1144 = (*p_4)[1u];
let _e1146 = (_e1129 * 9f);
let _e1152 = (*p_4)[1u];
let _e1165 = ((0.0012f + (0.0022f * _e1119)) + (0.0022f * _e1122));
let _e1173 = (_e1110 - (floor((_e1110 / 3f)) * 3f));
if (_e1173 < 0.5f) {
let _e1175 = psC[4i];
phi_6890_ = (_e1175 * 0.6f);
} else {
if (_e1173 < 1.5f) {
let _e1179 = psC[3i];
phi_6889_ = _e1179;
} else {
let _e1181 = psC[2i];
phi_6889_ = (_e1181 * 0.8f);
}
let _e1184 = phi_6889_;
phi_6890_ = _e1184;
}
let _e1186 = phi_6890_;
let _e1187 = psLamp;
let _e1188 = (_e1186 * _e1187);
let _e1189 = clamp((select(0f, 0.55f, (_e1115 > 0.7f)) + (0.8f * _e1119)), 0f, 1f);
let _e1190 = psPx;
param_120 = (_e1165 + _e1190);
param_121 = (_e1165 * 0.2f);
param_122 = _e1143;
let _e1193 = psS_f((&param_120), (&param_121), (&param_122));
phi_6898_ = mix(mix(_e1096, _e1188, vec3(((_e1189 * _e1193) * (0.25f + (0.75f * (0.5f + (0.5f * sin((((_e1144 * 80f) + (_e1146 - (floor((_e1146 / 6.2831855f)) * 6.2831855f))) + (2.5f * sin(((_e1152 * 23f) + (_e1110 * 9f))))))))))))), _e1188, vec3(((0.1f * _e1189) * exp(((-(_e1143) * _e1143) / ((_e1165 * _e1165) * (20f + (60f * _e1122))))))));
continue;
} else {
break;
}
continuing {
let _e1213 = phi_6898_;
phi_6848_ = _e1213;
phi_6844_ = (_e1098 + 1i);
}
}
let _e1219 = clamp(_e748, 0f, 1f);
let _e1221 = ((0.455f - (0.2f * clamp(-(_e748), 0f, 1f))) + (0.06f * _e1219));
let _e1225 = g_2[0u];
let _e1229 = (((_e1221 + 0.017f) + (0.2f * _e1219)) + (0.012f * sin((_e1225 * 4f))));
let _e1231 = psC[3i];
let _e1232 = psC[4i];
let _e1234 = g_2[1u];
let _e1236 = g_2[0u];
param_123 = 0.35f;
param_124 = 0.6f;
param_125 = fract((((_e1234 * 22f) + (0.3f * sin((_e1236 * 5f)))) + (0.3f * _e660)));
let _e1244 = psS_f((&param_123), (&param_124), (&param_125));
let _e1246 = mix(_e1231, (_e1232 * 0.5f), vec3(_e1244));
phi_6853_ = _e1229;
phi_6851_ = _e1246;
if _e773 {
let _e1247 = g_2[1u];
let _e1248 = (_e1247 + 0.05f);
let _e1251 = g_2[0u];
let _e1256 = g_2[0u];
let _e1258 = g_2[0u];
let _e1263 = (((0.24f - (0.05f * _e748)) + (0.012f * sin((_e1251 * 9f)))) - (0.1f * exp(((-(_e1256) * _e1258) * 26f))));
let _e1264 = (_e1263 - _e1248);
let _e1267 = ((_e1264 * 13f) + (0.25f * _e660));
let _e1268 = g_2[0u];
param_126 = vec2<f32>(clamp((0.5f + _e1268), 0f, 1f), clamp((0.1f + (_e1264 * 2.4f)), 0f, 1f));
let _e1276 = piece_f((&param_126));
m_2 = _e1276;
param_127 = (floor(_e1267) + 3f);
let _e1279 = psH_f((&param_127));
let _e1283 = psC[i32((5.99f * _e1279))];
let _e1285 = psC[2i];
param_128 = 0.8f;
param_129 = 1f;
param_130 = fract(_e1267);
let _e1287 = psS_f((&param_128), (&param_129), (&param_130));
param_131 = _e1276;
let _e1290 = psDyeOf_f((&param_131));
param_132 = 0.02f;
param_133 = 0.5f;
let _e1292 = m_2[3u];
param_134 = _e1292;
let _e1293 = psS_f((&param_132), (&param_133), (&param_134));
if ((_e1248 > 0f) && (_e1248 < _e1263)) {
let _e1302 = g_2[1u];
let _e1303 = psG;
phi_6845_ = (_e1302 - _e1303);
} else {
phi_6845_ = 9f;
}
let _e1306 = phi_6845_;
phi_6853_ = mix(_e1229, _e1306, step(0.02f, _e738));
phi_6851_ = mix(_e1246, mix(mix(_e1283, _e1285, vec3(_e1287)), _e1290, vec3((0.85f * _e1293))), vec3(_e738));
}
let _e1310 = phi_6853_;
let _e1312 = phi_6851_;
let _e1314 = psLamp;
let _e1316 = g_2[1u];
param_135 = (_e1316 - _e1310);
let _e1318 = psIn_f((&param_135));
let _e1321 = local_2;
let _e1322 = mix(_e1321, ((_e1312 * _e1009) * _e1314), vec3(_e1318));
let _e1323 = psG;
let _e1324 = (_e924 < _e1323);
phi_5222_ = _e1324;
if _e1324 {
let _e1325 = (*p_4)[1u];
phi_5222_ = (_e1325 > (_e1221 - 0.2f));
}
let _e1329 = phi_5222_;
phi_5230_ = _e1329;
if _e1329 {
let _e1330 = (*p_4)[1u];
phi_5230_ = (_e1330 < (_e1221 + 0.06f));
}
let _e1334 = phi_5230_;
phi_6864_ = _e1322;
if _e1334 {
let _e1335 = (*p_4)[0u];
let _e1337 = given.uTravel;
let _e1342 = (*p_4)[1u];
let _e1346 = (vec2<f32>((_e1335 + (0.02f * sin((_e1337 * 0.06f)))), ((_e1342 - _e1221) * 1.1111112f)) * vec2<f32>(13.513514f, 13.513514f));
q_2 = _e1346;
let _e1348 = q_2[1u];
phi_6867_ = _e1322;
phi_6854_ = -1i;
loop {
let _e1352 = phi_6867_;
let _e1354 = phi_6854_;
local_6 = _e1352;
if (_e1354 <= 1i) {
let _e1357 = (floor((_e1348 + 0.5f)) + f32(_e1354));
let _e1358 = (_e1357 + 8f);
let _e1363 = (0.5f * (_e1358 - (floor((_e1358 / 2f)) * 2f)));
if ((_e1357 > 0.5f) || (_e1357 < -2.5f)) {
phi_6905_ = _e1352;
continue;
}
let _e1368 = q_2[0u];
phi_6883_ = _e1352;
phi_6873_ = -1i;
loop {
let _e1373 = phi_6883_;
let _e1375 = phi_6873_;
local_5 = _e1373;
if (_e1375 <= 1i) {
let _e1378 = (floor(((_e1368 - _e1363) + 0.5f)) + f32(_e1375));
param_136 = (vec2<f32>(_e1378, _e1357) + vec2<f32>(91f, 91f));
let _e1381 = hash21_f((&param_136));
let _e1389 = (vec2<f32>((_e1378 + _e1363), _e1357) + ((vec2<f32>(_e1381, fract((_e1381 * 31.7f))) - vec2<f32>(0.5f, 0.5f)) * 0.22f));
c_9 = _e1389;
let _e1391 = c_9[1u];
let _e1395 = c_9[0u];
let _e1401 = c_9[0u];
param_137 = -0.02f;
param_138 = 0.03f;
param_139 = ((((_e1391 * 0.067f) + 0.07f) + (0.055f * sin(((_e1395 * 0.35f) + 0.6f)))) + (0.04f * sin((_e1401 * 0.9f))));
let _e1406 = psS_f((&param_137), (&param_138), (&param_139));
let _e1413 = (((0.36f + (0.17f * fract((_e1381 * 77f)))) * _e1406) * (1f - _e738));
if (_e1413 < 0.03f) {
phi_6911_ = _e1373;
continue;
}
let _e1417 = ((_e1346 - _e1389) / vec2(_e1413));
n_1 = _e1417;
let _e1418 = length(_e1417);
let _e1419 = psPx;
let _e1422 = ((_e1419 / (0.074f * _e1413)) * 1.5f);
let _e1424 = wall[0u];
let _e1426 = wall[1u];
let _e1429 = wall[2u];
let _e1435 = n_1[1u];
param_140 = 0.8f;
param_141 = 0.98f;
param_142 = _e1418;
let _e1441 = psS_f((&param_140), (&param_141), (&param_142));
param_143 = 0.1f;
param_144 = 0f;
param_145 = abs((_e1418 - 0.74f));
let _e1447 = psS_f((&param_143), (&param_144), (&param_145));
param_146 = 0.3f;
param_147 = 1f;
param_148 = dot(_e1417, vec2<f32>(0.45f, -0.89f));
let _e1450 = psS_f((&param_146), (&param_147), (&param_148));
let _e1454 = psNight;
param_149 = 0.2f;
param_150 = 0.04f;
param_151 = length((_e1417 - vec2<f32>(-0.42f, 0.42f)));
let _e1460 = psS_f((&param_149), (&param_150), (&param_151));
param_152 = (1f + _e1422);
param_153 = (1f - _e1422);
param_154 = _e1418;
let _e1466 = psS_f((&param_152), (&param_153), (&param_154));
phi_6911_ = mix(_e1373, mix(mix(mix((mix(_e728, (vec3<f32>(1f, 1f, 1f) * max(max(_e1424, _e1426), _e1429)), vec3<f32>(0.3f, 0.3f, 0.3f)) + ((_e681 * 0.16f) * clamp(-(_e1435), 0f, 1f))), (_e677 * vec3<f32>(0.2f, 0.24f, 0.26f)), vec3((_e1441 * 0.85f))), _e681, vec3(((0.6f * _e1447) * _e1450))), vec3<f32>(1f, 1f, 1f), vec3((((1f - (0.6f * _e1454)) * 0.8f) * _e1460))), vec3((_e1466 * _e1406)));
continue;
} else {
break;
}
continuing {
let _e1471 = phi_6911_;
phi_6883_ = _e1471;
phi_6873_ = (_e1375 + 1i);
}
}
let _e1790 = local_5;
phi_6905_ = _e1790;
continue;
} else {
break;
}
continuing {
let _e1474 = phi_6905_;
phi_6867_ = _e1474;
phi_6854_ = (_e1354 + 1i);
}
}
let _e1793 = local_6;
phi_6864_ = _e1793;
}
let _e1477 = phi_6864_;
phi_6869_ = _e1029;
phi_6868_ = _e1477;
if _e773 {
let _e1479 = g_2[0u];
let _e1480 = g_2[1u];
param_155 = 0.24f;
param_156 = 0.06f;
param_157 = (length(vec2<f32>(_e1479, ((_e1480 + 0.2f) + (0.15f * _e970)))) + (0.05f * _e662));
let _e1488 = psS_f((&param_155), (&param_156), (&param_157));
let _e1489 = ((_e738 * _e969) * _e1488);
let _e1490 = (_e939 * 1.2f);
let _e1493 = (*p_4)[0u];
param_158 = 0.02f;
param_159 = 0.005f;
param_160 = abs(_e1493);
let _e1495 = psS_f((&param_158), (&param_159), (&param_160));
phi_6869_ = mix(_e1029, _e1490, vec3(_e1489));
phi_6868_ = mix(_e1477, _e1490, vec3((_e1489 * _e1495)));
}
let _e1500 = phi_6869_;
let _e1502 = phi_6868_;
param_161 = _e924;
let _e1503 = psIn_f((&param_161));
let _e1504 = g_2[1u];
param_162 = (_e1504 + 0.09f);
let _e1506 = psIn_f((&param_162));
let _e1511 = mix(_e1502, _e1500, vec3((_e1503 * (1f - (_e738 * _e1506)))));
phi_6870_ = _e1511;
if _e773 {
let _e1512 = (*p_4)[0u];
let _e1514 = (*p_4)[1u];
q_3 = vec2<f32>(abs(_e1512), (_e1514 + 0.05f));
let _e1518 = q_3[1u];
let _e1521 = clamp((abs(_e1518) * 2.3255813f), 0f, 1f);
param_163 = -0.03f;
param_164 = 0.8f;
param_165 = _e1521;
let _e1522 = psS_f((&param_163), (&param_164), (&param_165));
let _e1537 = (1f - _e738);
let _e1539 = ((0.012f + (((0.32f * _e1522) * (1f + (0.4f * (1f - _e1521)))) * sqrt(max((1f - pow((max((_e1521 - 0.5f), 0f) * 1.980198f), 2.4f)), 0f)))) + (2.5f * _e1537));
let _e1541 = q_3[0u];
let _e1543 = q_3[1u];
let _e1545 = (2f * _e1537);
let _e1547 = max((_e1541 - _e1539), ((_e1543 - 0.44f) - _e1545));
let _e1548 = q_3[0u];
let _e1552 = q_3[1u];
let _e1557 = q_3[0u];
let _e1559 = q_3[1u];
let _e1565 = (max((_e1557 - 0.44f), (abs((abs(_e1559) - 0.455f)) - 0.026f)) + _e1545);
let _e1566 = psC[4i];
let _e1567 = psC[3i];
let _e1568 = (*p_4);
param_166 = (_e1568 * vec2<f32>(8f, 90f));
let _e1570 = noise_f((&param_166));
let _e1575 = psLamp;
let _e1577 = ((mix(_e1566, _e1567, vec3((0.4f + (0.3f * _e1570)))) * _e1575) * 0.55f);
let _e1578 = (*p_4)[1u];
param_167 = ((_e1578 + 0.53f) + _e1545);
let _e1581 = psCut_f((&param_167));
let _e1584 = (*p_4);
param_168 = (_e1584 * vec2<f32>(3f, 60f));
let _e1586 = noise_f((&param_168));
let _e1591 = (*p_4)[0u];
let _e1593 = abs((_e1591 - 0.29f));
let _e1601 = -(_e1547);
param_169 = 0f;
param_170 = 0.12f;
param_171 = _e1601;
let _e1602 = psS_f((&param_169), (&param_170), (&param_171));
param_172 = _e1601;
let _e1606 = psCut_f((&param_172));
let _e1610 = q_3[1u];
let _e1614 = psPx;
param_173 = (0.005f + _e1614);
param_174 = 0f;
param_175 = abs(_e1547);
let _e1617 = psS_f((&param_173), (&param_174), (&param_175));
let _e1621 = psLamp;
param_176 = 0.005f;
param_177 = 0f;
param_178 = abs((_e1547 + 0.014f));
let _e1625 = psS_f((&param_176), (&param_177), (&param_178));
let _e1627 = q_3[1u];
let _e1631 = psLamp;
let _e1633 = (*p_4)[0u];
param_179 = 0.012f;
param_180 = 0.006f;
param_181 = abs((_e1633 + (_e1539 * 0.72f)));
let _e1637 = psS_f((&param_179), (&param_180), (&param_181));
let _e1639 = q_3[1u];
param_182 = 0.16f;
param_183 = 0.05f;
param_184 = abs((abs(_e1639) - 0.22f));
let _e1643 = psS_f((&param_182), (&param_183), (&param_184));
param_185 = 0.02f;
param_186 = -0.02f;
param_187 = (_e1565 + 0.01f);
let _e1650 = psS_f((&param_185), (&param_186), (&param_187));
let _e1652 = (*p_4)[1u];
param_188 = min(_e1565, (max((abs((_e1548 - 0.405f)) - 0.011f), (abs(_e1552) - 0.44f)) + _e1545));
let _e1660 = psCut_f((&param_188));
phi_6870_ = mix((mix(mix((_e1511 * mix(vec3<f32>(0.94f, 0.94f, 0.94f), vec3<f32>(1f, 1f, 1f), vec3(_e1602))), mix(_e728, ((mix((_e677 * 0.45f), _e1577, vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.8f + (0.3f * _e1586))) + ((_e681 * 0.35f) * exp((_e1593 * -5f)))), vec3(_e1581)), vec3(_e1606)), (_e677 * 0.35f), vec3(((0.75f * step(abs(_e1610), 0.44f)) * _e1617))) + ((((_e1621 * 0.4f) * _e1625) * step(abs(_e1627), 0.43f)) + ((((_e1631 * 0.3f) * _e1637) * _e1643) * step(_e1547, 0f)))), (_e1577 * (1f + ((0.5f * _e1650) * step(0f, (_e1652 + -0.41f))))), vec3(_e1660));
}
let _e1664 = phi_6870_;
phi_6871_ = _e1664;
if (_e976 > 0f) {
let _e1666 = (*p_4);
param_189 = 0f;
param_190 = 1f;
param_191 = _e976;
let _e1669 = psS_f((&param_189), (&param_190), (&param_191));
let _e1671 = (length((_e1666 - vec2<f32>(0f, -0.05f))) - mix(1.5f, 0.43f, _e1669));
let _e1672 = (*p_4)[0u];
let _e1675 = (*p_4)[1u];
let _e1679 = psLamp;
let _e1681 = (*p_4);
let _e1685 = max((length((_e1681 - vec2<f32>(-0.03f, -0.085f))) - 0.46f), 0f);
let _e1692 = psC[4i];
let _e1694 = psC[4i];
let _e1698 = (*p_4);
let _e1707 = psLamp;
param_192 = -0.05f;
param_193 = 0f;
param_194 = _e1671;
let _e1709 = psS_f((&param_192), (&param_193), (&param_194));
param_195 = -(_e1671);
let _e1714 = psCut_f((&param_195));
param_196 = (0.03f - _e1671);
let _e1718 = psCut_f((&param_196));
phi_6871_ = mix(mix((_e1664 * (1f - (0.4f * _e1709))), (mix((_e1692 * 0.4f), (_e1694 + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(clamp((0.5f + ((12f * (_e1671 - 0.014f)) * dot(normalize((_e1698 + vec2<f32>(0.0001f, 0.05f))), vec2<f32>(-0.6f, 0.8f)))), 0f, 1f))) * _e1707), vec3(_e1714)), (((_e677 * ((0.97f - (0.12f * _e1672)) - (0.1f * _e1675))) * _e1679) * (1f - (0.5f * exp((_e1685 * -12f))))), vec3(_e1718));
}
let _e1722 = phi_6871_;
let _e1723 = (*p_4);
let _e1725 = (abs(_e1723) - vec2<f32>(1.27f, 0.6f));
fq = _e1725;
let _e1729 = fq[0u];
let _e1731 = fq[1u];
let _e1734 = (length(max(_e1725, vec2<f32>(0f, 0f))) + min(max(_e1729, _e1731), 0f));
phi_6872_ = _e1722;
if (_e1734 > -0.01f) {
let _e1736 = psLamp;
let _e1739 = max((_e1734 - 0.045f), 0f);
param_197 = (0.045f - _e1734);
let _e1747 = psCut_f((&param_197));
param_198 = -(_e1734);
let _e1751 = psCut_f((&param_198));
phi_6872_ = mix(_e1722, mix((_e1736 * 0.09f), (_e677 * (0.92f - (0.35f * exp((_e1739 * -14f))))), vec3(_e1747)), vec3(_e1751));
}
let _e1755 = phi_6872_;
return _e1755;
}
fn psHill_f(col: ptr<function, vec3<f32>>, deep: ptr<function, f32>, m_3: ptr<function, vec4<f32>>, lead: ptr<function, vec3<f32>>, pad: ptr<function, f32>, w: ptr<function, f32>, seed_1: ptr<function, f32>, h_2: ptr<function, f32>, line: ptr<function, vec3<f32>>, wet: ptr<function, f32>) -> vec3<f32> {
var param_199: vec3<f32>;
var param_200: vec4<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
let _e514 = (*lead);
let _e517 = given.uKind[1i];
param_199 = _e517;
let _e518 = psDye_f((&param_199));
let _e519 = (*pad);
let _e521 = given.uPad;
let _e525 = (*m_3);
param_200 = _e525;
let _e526 = psDyeOf_f((&param_200));
let _e528 = (*m_3)[3u];
(*lead) = mix(mix(_e514, _e518, vec3((_e519 * _e521))), _e526, vec3((0.7f * clamp((_e528 * 1.2f), 0f, 1f))));
let _e534 = (*deep);
let _e535 = (*w);
let _e537 = (*h_2);
let _e540 = ((_e534 / _e535) + (0.2f * (_e537 - 0.5f)));
let _e543 = (*seed_1);
let _e544 = ((5.7f * floor(_e540)) + _e543);
param_201 = (_e544 - 5.7f);
let _e546 = psH_f((&param_201));
let _e550 = psC[i32((5.99f * _e546))];
param_202 = _e544;
let _e551 = psH_f((&param_202));
let _e555 = psC[i32((5.99f * _e551))];
param_203 = 0f;
param_204 = 0.12f;
param_205 = fract(_e540);
let _e557 = psS_f((&param_203), (&param_204), (&param_205));
let _e560 = (*col);
let _e561 = (*lead);
let _e564 = given.uOwn[1i];
let _e570 = (*col);
let _e571 = (*wet);
let _e574 = psDim;
let _e576 = (*deep);
param_206 = _e576;
let _e577 = psIn_f((&param_206));
(*col) = mix(_e560, (mix(mix(_e561, mix(_e550, _e555, vec3(_e557)), vec3((0.5f + (0.3f * clamp(_e564, 0f, 1f))))), _e570, vec3(_e571)) * _e574), vec3(_e577));
let _e580 = (*col);
let _e581 = (*line);
let _e582 = psDim;
let _e584 = psG;
let _e586 = psG;
let _e588 = (*deep);
let _e589 = psG;
param_207 = (1.4f * _e584);
param_208 = (0.5f * _e586);
param_209 = abs((_e588 - (0.3f * _e589)));
let _e593 = psS_f((&param_207), (&param_208), (&param_209));
return mix(_e580, (_e581 * _e582), vec3((_e593 * 0.6f)));
}
fn psRange_f(x_3: ptr<function, f32>, f_1: ptr<function, f32>, seed_2: ptr<function, f32>) -> f32 {
let _e496 = (*x_3);
let _e497 = (*f_1);
let _e499 = (*seed_2);
let _e504 = (*x_3);
let _e505 = (*f_1);
let _e508 = (*seed_2);
let _e514 = (*x_3);
let _e515 = (*f_1);
let _e518 = (*seed_2);
return (((0.5f + (0.27f * sin(((_e496 * _e497) + _e499)))) + (0.15f * sin((((_e504 * _e505) * 2.17f) + (_e508 * 2.3f))))) + (0.08f * sin((((_e514 * _e515) * 4.9f) + (_e518 * 4.1f)))));
}
fn psAshen_f(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_210: f32;
var param_211: f32;
var param_212: f32;
let _e497 = (*c_10);
let _e499 = (*c_10);
param_210 = 0.12f;
param_211 = 0.95f;
param_212 = dot(_e497, vec3<f32>(0.3f, 0.6f, 0.1f));
let _e500 = psS_f((&param_210), (&param_211), (&param_212));
let _e506 = given.uOwn[1i];
return mix(_e499, vec3(((_e500 * 0.96f) + 0.03f)), vec3((0.92f * clamp(-(_e506), 0f, 1f))));
}
fn psPacked_f(s: ptr<function, vec2<f32>>, h_3: ptr<function, f32>) -> vec3<f32> {
var param_213: vec3<f32>;
var m_4: vec4<f32>;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: vec4<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec3<f32>;
var lay: array<vec4<f32>, 9>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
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
var m_5: vec4<f32>;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: vec3<f32>;
var param_263: f32;
var param_264: vec4<f32>;
var param_265: vec3<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec3<f32>;
var param_271: f32;
var param_272: f32;
var param_273: vec3<f32>;
var param_274: vec3<f32>;
var param_275: vec3<f32>;
var param_276: vec3<f32>;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var q_4: vec2<f32>;
var param_285: vec3<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var tq: vec2<f32>;
var f_2: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var m_6: vec4<f32>;
var param_293: vec2<f32>;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: vec3<f32>;
var param_298: f32;
var param_299: vec4<f32>;
var param_300: vec3<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: vec3<f32>;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var q_5: vec2<f32>;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: vec3<f32>;
var param_323: f32;
var c_11: vec2<f32>;
var m_7: vec4<f32>;
var param_324: vec2<f32>;
var param_325: f32;
var param_326: vec4<f32>;
var param_327: f32;
var param_328: f32;
var param_329: vec3<f32>;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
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
var param_352: vec3<f32>;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var phi_6767_: f32;
var phi_6760_: i32;
var phi_6768_: f32;
var phi_6770_: i32;
var phi_6773_: vec3<f32>;
var phi_6764_: f32;
var phi_6762_: vec3<f32>;
var phi_6761_: i32;
var local_7: f32;
var local_8: vec3<f32>;
var phi_6734_: vec3<f32>;
var phi_6731_: f32;
var phi_6735_: vec3<f32>;
var local_9: vec3<f32>;
var phi_6736_: f32;
var phi_6749_: vec3<f32>;
var phi_6738_: f32;
var phi_6758_: f32;
var phi_6748_: vec3<f32>;
var phi_6739_: f32;
var phi_6754_: f32;
var phi_6750_: vec3<f32>;
var phi_6740_: f32;
var phi_6747_: vec3<f32>;
var phi_6741_: f32;
var phi_6742_: f32;
var phi_6743_: f32;
var phi_6744_: vec3<f32>;
var phi_6753_: vec3<f32>;
var phi_6763_: vec3<f32>;
var local_10: f32;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
let _e648 = (*h_3);
let _e650 = fract((_e648 * 91.3f));
let _e651 = (*h_3);
let _e653 = fract((_e651 * 37.7f));
let _e655 = (*s)[0u];
let _e657 = (*s)[1u];
let _e660 = clamp((0.5f + (_e655 * 0.5f)), 0f, 1f);
let _e663 = given.uKind[4i];
param_213 = _e663;
let _e664 = psDye_f((&param_213));
let _e665 = mix(_e664, vec3<f32>(1f, 0.85f, 0.6f), vec3<f32>(0.3f, 0.3f, 0.3f));
if (_e657 < -0.118f) {
phi_6767_ = 0f;
phi_6760_ = 0i;
loop {
let _e668 = phi_6767_;
let _e670 = phi_6760_;
local_7 = _e668;
if (_e670 < 9i) {
let _e672 = f32(_e670);
param_214 = vec2<f32>(_e660, (0.95f - (0.088f * _e672)));
let _e676 = piece_f((&param_214));
m_4 = _e676;
let _e678 = m_4[3u];
let _e680 = given.uEnergy;
let _e683 = clamp((_e678 * (0.65f + _e680)), 0f, 1f);
param_215 = ((_e672 * 5.3f) + 3.1f);
let _e686 = psH_f((&param_215));
let _e691 = (_e670 == 2i);
if _e691 {
let _e693 = given.uDrone;
phi_6768_ = (1.5f * _e693);
} else {
phi_6768_ = 0f;
}
let _e696 = phi_6768_;
let _e697 = (((0.45f + (0.75f * _e686)) + (2.2f * _e683)) + _e696);
let _e704 = (_e670 - (i32(floor((f32(_e670) / f32(2i)))) * 2i));
if (_e704 == 1i) {
phi_6770_ = select(1i, 2i, (_e670 == 5i));
} else {
phi_6770_ = select(5i, 0i, ((_e670 - (i32(floor((f32(_e670) / f32(4i)))) * 4i)) == 0i));
}
let _e718 = phi_6770_;
let _e720 = psC[_e718];
param_216 = _e676;
let _e721 = psDyeOf_f((&param_216));
param_217 = 0.02f;
param_218 = 0.5f;
param_219 = _e683;
let _e722 = psS_f((&param_217), (&param_218), (&param_219));
let _e725 = mix(_e720, _e721, vec3((0.92f * _e722)));
phi_6773_ = _e725;
if _e691 {
let _e728 = given.uKind[0i];
param_220 = _e728;
let _e729 = psDye_f((&param_220));
let _e731 = given.uDrone;
phi_6773_ = mix(_e725, _e729, vec3((0.85f * _e731)));
}
let _e736 = phi_6773_;
let _e739 = (_e736 * select(0.86f, 1.12f, (_e704 == 0i)));
lay[_e670] = vec4<f32>(_e739.x, _e739.y, _e739.z, _e697);
local_10 = (_e668 + _e697);
continue;
} else {
break;
}
continuing {
let _e1656 = local_10;
phi_6767_ = _e1656;
phi_6760_ = (_e670 + 1i);
}
}
param_221 = ((floor((_e657 * 42f)) * 3.3f) + 900f);
let _e751 = psH_f((&param_221));
let _e755 = psC[i32((_e751 * 2.99f))];
phi_6764_ = -0.47f;
phi_6762_ = _e755;
phi_6761_ = 0i;
loop {
let _e757 = phi_6764_;
let _e759 = phi_6762_;
let _e761 = phi_6761_;
local_8 = _e759;
if (_e761 < 9i) {
let _e764 = lay[_e761];
let _e766 = (_e657 - _e757);
param_222 = _e766;
let _e767 = psIn_f((&param_222));
let _e771 = psC[4i];
let _e773 = psG;
let _e775 = psG;
param_223 = (0.75f * _e773);
param_224 = (0.3f * _e775);
param_225 = abs(_e766);
let _e778 = psS_f((&param_223), (&param_224), (&param_225));
let _e793 = lay[_e761][3u];
let _e795 = local_7;
local_11 = (_e757 + ((_e793 / _e795) * 0.29f));
local_12 = mix(mix(_e759, _e764.xyz, vec3(_e767)), (_e771 * 0.8f), vec3((_e778 * select(0.25f, 0.75f, ((_e761 - (i32(floor((f32(_e761) / f32(2i)))) * 2i)) == 0i)))));
continue;
} else {
break;
}
continuing {
let _e1663 = local_11;
phi_6764_ = _e1663;
let _e1666 = local_12;
phi_6762_ = _e1666;
phi_6761_ = (_e761 + 1i);
}
}
let _e801 = ((_e655 + 1f) * 8f);
let _e803 = clamp(floor(_e801), 0f, 15f);
let _e807 = given.uBands[i32(_e803)];
let _e812 = (1f - (2f * abs((fract(_e801) - 0.5f))));
let _e814 = ((_e657 + 0.178f) * 16.666668f);
let _e816 = psC[5i];
param_226 = -0.02f;
param_227 = 0.06f;
param_228 = _e814;
let _e817 = psS_f((&param_226), (&param_227), (&param_228));
let _e820 = local_8;
let _e827 = psC[3i];
param_229 = (_e803 * 0.25f);
let _e829 = kindColour_f((&param_229));
param_230 = _e829;
let _e830 = psDye_f((&param_230));
param_231 = -0.05f;
param_232 = 0.05f;
param_233 = ((_e812 * (0.45f + (0.5f * _e807))) - _e814);
let _e835 = psS_f((&param_231), (&param_232), (&param_233));
let _e837 = step(0f, (_e814 + 0.05f));
let _e842 = psC[4i];
param_234 = -0.05f;
param_235 = 0.05f;
param_236 = (((_e812 * 0.35f) - _e814) + 0.02f);
let _e846 = psS_f((&param_234), (&param_235), (&param_236));
phi_6763_ = mix(mix(mix(_e820, _e816, vec3(_e817)), mix(_e827, _e830, vec3((0.25f + (0.6f * _e807)))), vec3((_e835 * _e837))), _e842, vec3((_e846 * _e837)));
} else {
let _e855 = given.uOwn[0i];
param_237 = _e855;
param_238 = vec3<f32>(0.3f, 0.34f, 0.46f);
param_239 = vec3<f32>(0.93f, 0.84f, 0.7f);
param_240 = vec3<f32>(0.95f, 0.52f, 0.26f);
let _e856 = psTri_f((&param_237), (&param_238), (&param_239), (&param_240));
param_241 = _e855;
param_242 = vec3<f32>(0.07f, 0.09f, 0.19f);
param_243 = vec3<f32>(0.66f, 0.74f, 0.78f);
param_244 = vec3<f32>(0.6f, 0.3f, 0.36f);
let _e857 = psTri_f((&param_241), (&param_242), (&param_243), (&param_244));
param_245 = _e856;
let _e858 = psAshen_f((&param_245));
let _e861 = given.uKind[1i];
param_246 = _e861;
let _e862 = psDye_f((&param_246));
let _e864 = given.uPad;
let _e869 = given.uMic;
let _e871 = (mix(_e858, _e862, vec3((0.35f * _e864))) + (vec3<f32>(0.12f, 0.1f, 0.06f) * _e869));
param_247 = _e857;
let _e872 = psAshen_f((&param_247));
param_248 = -0.22f;
param_249 = 0.22f;
param_250 = ((clamp(((_e657 - 0.055f) * 3.846154f), 0f, 1f) - 0.15f) - (0.7f * _e650));
let _e876 = psS_f((&param_248), (&param_249), (&param_250));
let _e879 = psNight;
let _e880 = psDusk;
let _e882 = psAx;
param_251 = 0.2f;
let _e883 = psWide_f((&param_251));
let _e886 = given.uOwn[7i];
let _e887 = max(_e886, 0f);
let _e889 = exp2((2.4f * _e887));
let _e891 = psTurn;
param_252 = 0.042f;
param_253 = 0.037f;
param_254 = length(vec2<f32>((_e882 + (_e883 * sin(((0.06f / _e889) + _e891)))), (1.16f * ((_e657 - 0.18f) - (0.17f * _e887)))));
let _e902 = psS_f((&param_252), (&param_253), (&param_254));
let _e906 = psNight;
param_255 = 0.988f;
param_256 = 0.994f;
param_257 = _e653;
let _e907 = psS_f((&param_255), (&param_256), (&param_257));
phi_6734_ = mix(mix(mix(_e871, _e872, vec3(_e876)), vec3<f32>(0.96f, 0.93f, 0.83f), vec3(((_e879 + _e880) * _e902))), vec3<f32>(0.9f, 0.9f, 0.9f), vec3(((_e906 * _e907) * step(0.1f, _e657))));
phi_6731_ = 0f;
loop {
let _e914 = phi_6734_;
let _e916 = phi_6731_;
local_9 = _e914;
if (_e916 < 2f) {
param_258 = vec2<f32>(_e660, (0.34f + (0.12f * _e916)));
let _e921 = piece_f((&param_258));
m_5 = _e921;
param_259 = _e655;
param_260 = (3.3f + (1.9f * _e916));
param_261 = (4.3f + (3.7f * _e916));
let _e926 = psRange_f((&param_259), (&param_260), (&param_261));
let _e942 = given.uOwn[2i];
let _e957 = m_5[3u];
let _e971 = given.uSpace;
param_262 = _e914;
param_263 = ((0.067f + ((((0.135f - (0.06f * _e916)) * (1f + (0.8f * _e942))) * mix(_e926, ((1.5f * (0.25f + (0.75f * _e926))) * (1f - (2f * abs((fract((((_e655 * (2.6f + (1.4f * _e916))) + 0.15f) + (0.37f * _e916))) - 0.5f))))), (0.8f - (0.4f * _e916)))) * ((0.95f + (0.25f * _e864)) + (0.3f * _e957)))) - _e657);
param_264 = _e921;
param_265 = select(vec3<f32>(0.56f, 0.34f, 0.22f), vec3<f32>(0.48f, 0.48f, 0.53f), vec3((_e916 < 0.5f)));
param_266 = 0.6f;
param_267 = 0.022f;
param_268 = (11f + (20f * _e916));
let _e975 = (*h_3);
param_269 = _e975;
let _e977 = psC[5i];
param_270 = _e977;
param_271 = ((0.2f - (0.1f * _e916)) + (0.2f * (_e971 - 0.5f)));
let _e978 = psHill_f((&param_262), (&param_263), (&param_264), (&param_265), (&param_266), (&param_267), (&param_268), (&param_269), (&param_270), (&param_271));
local_13 = _e978;
continue;
} else {
break;
}
continuing {
let _e1672 = local_13;
phi_6734_ = _e1672;
phi_6731_ = (_e916 + 1f);
}
}
param_272 = _e855;
param_273 = vec3<f32>(0.16f, 0.21f, 0.31f);
param_274 = vec3<f32>(0.54f, 0.65f, 0.68f);
param_275 = mix(vec3<f32>(0.54f, 0.65f, 0.68f), _e871, vec3<f32>(0.45f, 0.45f, 0.45f));
let _e981 = psTri_f((&param_272), (&param_273), (&param_274), (&param_275));
param_276 = _e981;
let _e982 = psAshen_f((&param_276));
let _e983 = (0.055f - _e657);
let _e985 = psC[5i];
let _e986 = psDim;
let _e989 = (_e655 * 7f);
param_277 = 0.45f;
param_278 = 0.9f;
param_279 = (sin(((_e657 * 230f) + (2f * sin(_e989)))) + (0.9f * (_e650 - 0.5f)));
let _e997 = psS_f((&param_277), (&param_278), (&param_279));
let _e1003 = given.uKind[3i];
param_280 = _e1003;
let _e1004 = psDye_f((&param_280));
let _e1006 = given.uPhrase;
let _e1020 = (0.06f * _e653);
param_281 = (0.1f + (_e983 * 0.6f));
param_282 = 0f;
param_283 = (abs(((_e655 - 0.24f) - (0.02f * sin((_e657 * 90f))))) + _e1020);
let _e1022 = psS_f((&param_281), (&param_282), (&param_283));
let _e1025 = mix(mix(_e982, (_e985 * _e986), vec3((0.45f * _e997))), mix(vec3<f32>(0.98f, 0.9f, 0.72f), _e1004, vec3((0.4f * _e1006))), vec3(((0.2f + (0.75f * _e1006)) * _e1022)));
let _e1028 = given.uOwn[6i];
let _e1029 = max(_e1028, 0f);
let _e1030 = (_e1029 > 0f);
phi_6735_ = _e1025;
if _e1030 {
let _e1032 = psC[2i];
let _e1034 = psC[0i];
let _e1047 = psDim;
let _e1049 = (*h_3);
phi_6735_ = mix(_e1025, (mix(_e1032, _e1034, vec3((0.5f + (0.5f * sin((((_e983 * 150f) + (5f * sin((_e655 * 4f)))) + (1.5f * _e650))))))) * _e1047), vec3(step(fract((_e1049 * 53f)), _e1029)));
}
let _e1056 = phi_6735_;
param_284 = _e983;
let _e1057 = psIn_f((&param_284));
let _e1060 = local_9;
let _e1064 = given.uTime;
q_4 = vec2<f32>(((_e655 - 0.17f) - (0.05f * sin((_e1064 * 0.017f)))), (_e657 - 0.018f));
let _e1072 = q_4[1u];
let _e1074 = select(1f, 0.35f, (_e1072 < 0f));
let _e1076 = (0.135f + (0.055f * _e1006));
let _e1077 = q_4[1u];
if (_e1077 < 0f) {
let _e1079 = q_4[1u];
phi_6736_ = ((_e1079 * -1.3f) + (0.012f * sin((_e657 * 400f))));
} else {
let _e1086 = q_4[1u];
phi_6736_ = _e1086;
}
let _e1088 = phi_6736_;
q_4[1u] = _e1088;
let _e1089 = q_4[1u];
let _e1092 = clamp(((_e1089 - 0.014f) / _e1076), 0f, 1f);
let _e1094 = q_4[0u];
let _e1103 = q_4[0u];
let _e1106 = q_4[1u];
let _e1108 = q_4[1u];
let _e1112 = min(min((_e1094 + 0.004f), ((((0.085f + (0.03f * _e1006)) * (1f - _e1092)) * (1f + (0.5f * _e1092))) - _e1103)), min((_e1106 - 0.022f), ((_e1076 - _e1108) + 0.014f)));
let _e1113 = q_4[0u];
let _e1116 = q_4[0u];
let _e1122 = q_4[1u];
let _e1124 = min(min((-0.004f - _e1113), (_e1116 + (0.06f * (1f - (_e1092 * 1.2f))))), (_e1122 - 0.026f));
let _e1125 = step(_e1112, _e1124);
let _e1126 = q_4[1u];
let _e1128 = q_4[1u];
let _e1131 = q_4[0u];
let _e1135 = q_4[1u];
param_285 = _e1003;
let _e1140 = psDye_f((&param_285));
let _e1149 = psNight;
param_286 = max(_e1112, _e1124);
let _e1154 = psIn_f((&param_286));
let _e1156 = (1f - _e1029);
let _e1161 = psC[3i];
param_287 = min(min((_e1126 + 0.002f), (0.018f - _e1128)), ((0.085f - abs((_e1131 - 0.012f))) + (0.9f * (_e1135 - 0.016f))));
let _e1163 = psIn_f((&param_287));
phi_6749_ = mix(mix(mix(_e1060, _e1056, vec3(_e1057)), ((mix(vec3<f32>(0.97f, 0.94f, 0.87f), _e1140, vec3(((0.25f + (0.65f * _e1125)) * _e1006))) * (1f - (0.14f * _e1125))) * (1f - (0.28f * _e1149))), vec3(((_e1154 * _e1074) * _e1156))), (_e1161 * 0.55f), vec3(((_e1163 * _e1074) * _e1156)));
phi_6738_ = 0f;
loop {
let _e1169 = phi_6749_;
let _e1171 = phi_6738_;
local_15 = _e1169;
if (_e1171 < 5f) {
param_288 = (_e1171 + 8f);
let _e1174 = psH_f((&param_288));
let _e1175 = psAx;
let _e1176 = psFoot;
let _e1183 = psTurn;
tq = vec2<f32>(abs((_e1175 - (_e1176 * sin(((((((0.085f * _e1171) + (0.05f * _e1174)) - 0.5f) * 1.5151515f) / _e889) - _e1183))))), ((_e657 + 0.02f) / (0.13f + (0.06f * _e1174))));
let _e1195 = tq[1u];
let _e1199 = tq[1u];
let _e1203 = tq[0u];
let _e1204 = (((0.052f * sqrt(clamp(_e1195, 0f, 1f))) * (1f - _e1199)) - _e1203);
phi_6758_ = _e1204;
if _e1030 {
let _e1205 = tq[1u];
tq[1u] = (_e1205 * 0.75f);
let _e1207 = tq[0u];
let _e1208 = tq[1u];
let _e1211 = vec2<f32>(_e1207, ((_e1208 - 0.74f) * 0.13f));
f_2 = _e1211;
let _e1212 = length(_e1211);
let _e1214 = f_2[1u];
let _e1220 = f_2[0u];
let _e1222 = atan2((_e1214 + (((0.9f * _e1212) * _e1212) * 16.666668f)), (_e1220 + 0.00001f));
let _e1223 = tq[0u];
let _e1225 = tq[1u];
param_289 = -1.1f;
param_290 = -0.6f;
param_291 = _e1222;
let _e1235 = psS_f((&param_289), (&param_290), (&param_291));
phi_6758_ = mix(_e1204, max(((0.007f - _e1223) - (0.5f * max((_e1225 - 0.74f), 0f))), min(((0.012f + ((0.046f * clamp(sin(((_e1222 * 7f) + 1f)), 0f, 1f)) * _e1235)) - _e1212), 0.006f)), _e1029);
}
let _e1243 = phi_6758_;
let _e1247 = psDim;
param_292 = _e1243;
let _e1249 = psIn_f((&param_292));
let _e1250 = tq[1u];
let _e1255 = given.uOwn[2i];
local_14 = mix(_e1169, ((vec3<f32>(0.2f, 0.21f, 0.15f) * (0.7f + (0.5f * _e653))) * _e1247), vec3((((_e1249 * step(0f, _e1250)) * clamp((1f + _e1255), 0f, 1f)) * (1f - (_e1029 * (_e1171 - (floor((_e1171 / 2f)) * 2f)))))));
continue;
} else {
break;
}
continuing {
let _e1679 = local_14;
phi_6749_ = _e1679;
phi_6738_ = (_e1171 + 1f);
}
}
let _e1684 = local_15;
phi_6748_ = _e1684;
phi_6739_ = 0f;
loop {
let _e1270 = phi_6748_;
let _e1272 = phi_6739_;
local_17 = _e1270;
local_19 = _e1270;
if (_e1272 < 2f) {
param_293 = vec2<f32>(_e660, (0.52f + (0.14f * _e1272)));
let _e1277 = piece_f((&param_293));
m_6 = _e1277;
let _e1278 = (_e1272 < 0.5f);
if _e1278 {
phi_6754_ = ((_e655 * 2.6f) - 2.1f);
} else {
phi_6754_ = ((_e655 * 2.2f) + 1.9f);
}
let _e1284 = phi_6754_;
let _e1287 = (0.5f + (0.5f * sin(_e1284)));
let _e1295 = given.uOwn[2i];
param_294 = _e655;
param_295 = 4f;
param_296 = (5f + (4f * _e1272));
let _e1301 = psRange_f((&param_294), (&param_295), (&param_296));
let _e1308 = m_6[3u];
let _e1313 = ((((((0.025f + (((0.145f - (0.03f * _e1272)) * _e1287) * _e1287)) * (1f + (0.6f * _e1295))) * (0.75f + (0.5f * _e1301))) * ((0.9f + (0.12f * _e864)) + (0.22f * _e1308))) - 0.125f) - _e657);
let _e1322 = psC[4i];
param_297 = _e1270;
param_298 = _e1313;
param_299 = _e1277;
param_300 = select(vec3<f32>(0.58f, 0.42f, 0.24f), vec3<f32>(0.45f, 0.27f, 0.17f), vec3(_e1278));
param_301 = (0.5f * _e1272);
param_302 = (0.026f - (0.006f * _e1272));
param_303 = (57f + (9f * _e1272));
let _e1324 = (*h_3);
param_304 = _e1324;
param_305 = (_e1322 * 0.8f);
param_306 = 0f;
let _e1325 = psHill_f((&param_297), (&param_298), (&param_299), (&param_300), (&param_301), (&param_302), (&param_303), (&param_304), (&param_305), (&param_306));
let _e1327 = given.uHits;
let _e1330 = given.uCue;
param_307 = _e1313;
let _e1332 = psIn_f((&param_307));
let _e1333 = (_e1332 * _e1272);
param_308 = 0.34f;
param_309 = 0.1f;
param_310 = (length(vec2<f32>(((_e655 + 0.3f) - (0.4f * (1f - _e1327))), ((1.5f * _e1313) - 0.02f))) + _e1020);
let _e1343 = psS_f((&param_308), (&param_309), (&param_310));
param_311 = 0.07f;
param_312 = 0.03f;
param_313 = (_e1313 + (0.01f * _e653));
let _e1350 = psS_f((&param_311), (&param_312), (&param_313));
param_314 = 0.5f;
param_315 = 0.1f;
param_316 = abs(((_e655 + 0.5f) - (1.2f * (1f - _e1330))));
let _e1356 = psS_f((&param_314), (&param_315), (&param_316));
local_16 = mix(mix(_e1325, _e665, vec3(((_e1333 * _e1327) * _e1343))), _e665, vec3((((_e1333 * _e1330) * _e1350) * _e1356)));
continue;
} else {
break;
}
continuing {
let _e1686 = local_16;
phi_6748_ = _e1686;
phi_6739_ = (_e1272 + 1f);
}
}
let _e1697 = local_19;
phi_6747_ = _e1697;
if _e1030 {
let _e1691 = local_17;
phi_6750_ = _e1691;
phi_6740_ = 0f;
loop {
let _e1362 = phi_6750_;
let _e1364 = phi_6740_;
local_20 = _e1362;
if (_e1364 < 4f) {
param_317 = (_e1364 + 3f);
let _e1373 = psH_f((&param_317));
let _e1375 = (((-0.34f + (0.19f * _e1364)) + (0.02f * sin((_e1064 * 0.02f)))) + (0.02f * _e1373));
let _e1380 = (0.5f + (0.5f * sin(((_e1375 * 2.2f) + 1.9f))));
let _e1381 = (*s);
let _e1387 = given.uOwn[2i];
param_318 = _e1375;
param_319 = 4f;
param_320 = 9f;
let _e1391 = psRange_f((&param_318), (&param_319), (&param_320));
let _e1399 = ((_e1381 - vec2<f32>(_e1375, (((((0.025f + ((0.115f * _e1380) * _e1380)) * (1f + (0.6f * _e1387))) * (0.75f + (0.5f * _e1391))) * 0.95f) - 0.136f))) * vec2<f32>(9.523809f, 9.523809f));
q_5 = _e1399;
let _e1400 = (_e1399 - vec2<f32>(0.36f, 0.5f));
let _e1425 = q_5[0u];
let _e1433 = q_5[1u];
let _e1438 = min(min(min(min((length(((_e1399 - vec2<f32>(0f, 0.55f)) * vec2<f32>(0.5f, 1f))) - 0.19f), (length(((_e1399 - vec2<f32>(-0.04f, 0.74f)) * vec2<f32>(0.85f, 1f))) - 0.16f)), (length((_e1400 - (vec2<f32>(0.24f, 0.43f) * clamp((dot(_e1400, vec2<f32>(0.24f, 0.43f)) * 4.123711f), 0f, 1f)))) - 0.07f)), (length((((_e1399 - vec2<f32>(0.6f, 0.93f)) * vec2<f32>(0.55f, 1f)) - vec2<f32>(0.05f, 0f))) - 0.075f)), max((abs((abs((abs(_e1425) - 0.27f)) - 0.075f)) - 0.034f), (abs((_e1433 - 0.26f)) - 0.3f)));
let _e1440 = psC[4i];
param_321 = (1f + _e1364);
let _e1443 = kindColour_f((&param_321));
param_322 = _e1443;
let _e1444 = psDye_f((&param_322));
let _e1445 = q_5[0u];
let _e1449 = q_5[1u];
let _e1457 = psDim;
param_323 = (_e1438 * -0.105f);
let _e1461 = psIn_f((&param_323));
local_18 = mix(_e1362, (mix((_e1440 * 0.9f), _e1444, vec3(((step(abs((_e1445 + 0.04f)), 0.2f) * step(0.52f, _e1449)) * (0.5f + (0.5f * _e1006))))) * _e1457), vec3((_e1461 * _e1029)));
continue;
} else {
break;
}
continuing {
let _e1693 = local_18;
phi_6750_ = _e1693;
phi_6740_ = (_e1364 + 1f);
}
}
let _e1699 = local_20;
phi_6747_ = _e1699;
}
let _e1467 = phi_6747_;
let _e1469 = max(-(_e1028), 0f);
phi_6753_ = _e1467;
if (_e1469 > 0f) {
let _e1472 = ((_e657 + 0.118f) * 13.888889f);
let _e1473 = floor(_e1472);
let _e1474 = fract(_e1472);
let _e1478 = (_e1473 - (floor((_e1473 / 4f)) * 4f));
let _e1480 = (_e989 + (0.5f * _e1478));
let _e1482 = (fract(_e1480) - 0.5f);
let _e1485 = (_e1474 - 0.5f);
c_11 = vec2<f32>((abs(_e1482) * 2f), (abs(_e1485) * 2f));
param_324 = vec2<f32>(_e660, (0.8f - (0.1f * _e1473)));
let _e1492 = piece_f((&param_324));
m_7 = _e1492;
let _e1494 = m_7[3u];
let _e1498 = c_11[0u];
let _e1500 = c_11[1u];
let _e1501 = (_e1498 + _e1500);
let _e1503 = c_11[0u];
let _e1506 = (_e1478 < 1f);
if _e1506 {
phi_6743_ = (0.85f - _e1501);
} else {
if (_e1478 < 2f) {
phi_6742_ = (0.28f - abs(((_e1474 - 0.2f) - (0.6f * _e1503))));
} else {
if (_e1478 < 3f) {
phi_6741_ = ((_e1482 * _e1485) * 6f);
} else {
let _e1514 = c_11[0u];
let _e1515 = c_11[1u];
phi_6741_ = (0.62f - abs((_e1514 - _e1515)));
}
let _e1520 = phi_6741_;
phi_6742_ = _e1520;
}
let _e1522 = phi_6742_;
phi_6743_ = _e1522;
}
let _e1524 = phi_6743_;
let _e1525 = (_e1473 * 2.3f);
param_325 = (_e1525 + 1f);
let _e1527 = psH_f((&param_325));
let _e1531 = psC[i32((5.99f * _e1527))];
param_326 = _e1492;
let _e1532 = psDyeOf_f((&param_326));
param_327 = (_e1525 + 41f);
let _e1537 = psH_f((&param_327));
let _e1541 = psC[i32((5.99f * _e1537))];
let _e1543 = (_e1473 + floor(_e1480));
param_328 = (_e1543 - (floor((_e1543 / 5f)) * 5f));
let _e1548 = kindColour_f((&param_328));
param_329 = _e1548;
let _e1549 = psDye_f((&param_329));
param_330 = (0.5f + (0.5f * _e655));
let _e1552 = band_f((&param_330));
let _e1558 = mix(_e1541, _e1549, vec3(((0.35f + (0.5f * _e1552)) + (0.3f * _e1006))));
phi_6744_ = _e1558;
if _e1506 {
let _e1559 = psC[5i];
param_331 = 0.45f;
param_332 = 0.38f;
param_333 = _e1501;
let _e1560 = psS_f((&param_331), (&param_332), (&param_333));
phi_6744_ = mix(_e1558, _e1559, vec3(_e1560));
}
let _e1564 = phi_6744_;
param_334 = -0.12f;
param_335 = 0.12f;
param_336 = _e1524;
let _e1565 = psS_f((&param_334), (&param_335), (&param_336));
let _e1569 = psC[4i];
param_337 = 0.2f;
param_338 = 0.1f;
param_339 = abs(_e1524);
let _e1572 = psS_f((&param_337), (&param_338), (&param_339));
let _e1576 = psC[4i];
param_340 = 0.1f;
param_341 = 0.05f;
param_342 = min(_e1474, (1f - _e1474));
let _e1580 = psS_f((&param_340), (&param_341), (&param_342));
let _e1584 = given.uHits;
param_343 = 0.22f;
param_344 = 0.1f;
param_345 = (abs(((_e655 + 0.6f) - (1.2f * (1f - _e1584)))) + (0.05f * _e653));
let _e1592 = psS_f((&param_343), (&param_344), (&param_345));
let _e1595 = given.uCue;
param_346 = 0.5f;
param_347 = 0.4f;
param_348 = abs((_e1472 - (4f * (1f - _e1595))));
let _e1600 = psS_f((&param_346), (&param_347), (&param_348));
let _e1605 = psDim;
let _e1607 = (*h_3);
phi_6753_ = mix(_e1467, (mix(mix(mix(mix(mix(_e1531, _e1532, vec3((0.6f * clamp((_e1494 * 1.2f), 0f, 1f)))), _e1564, vec3(_e1565)), (_e1569 * 0.7f), vec3((_e1572 * 0.85f))), (_e1576 * 0.8f), vec3(_e1580)), _e665, vec3(((_e1584 * _e1592) + (_e1595 * _e1600)))) * _e1605), vec3(step(fract((_e1607 * 53f)), _e1469)));
}
let _e1614 = phi_6753_;
let _e1616 = psC[4i];
let _e1618 = psG;
let _e1620 = psG;
param_349 = (0.9f * _e1618);
param_350 = (0.4f * _e1620);
param_351 = abs((_e657 + 0.118f));
let _e1624 = psS_f((&param_349), (&param_350), (&param_351));
phi_6763_ = mix(_e1614, (_e1616 * 0.8f), vec3(_e1624));
}
let _e1628 = phi_6763_;
let _e1631 = given.uKind[2i];
param_352 = _e1631;
let _e1632 = psDye_f((&param_352));
let _e1634 = given.uTexture;
param_353 = 0.05f;
param_354 = -0.02f;
param_355 = _e657;
let _e1640 = psS_f((&param_353), (&param_354), (&param_355));
let _e1647 = (*h_3);
return ((mix(_e1628, _e1632, vec3(((0.85f * clamp((((_e1634 * 0.1f) - _e653) * 30f), 0f, 1f)) * _e1640))) * (0.86f + (0.28f * _e650))) * (1f - (0.45f * step(0.965f, fract((_e1647 * 211f))))));
}
fn psBottle_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var w0_: vec2<f32>;
var param_356: f32;
var param_357: vec3<f32>;
var indexable: array<vec3<f32>, 6>;
var indexable_1: array<vec3<f32>, 6>;
var param_358: f32;
var param_359: vec3<f32>;
var param_360: vec3<f32>;
var param_361: vec3<f32>;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: vec2<f32>;
var param_366: vec2<f32>;
var param_367: f32;
var sh: vec2<f32>;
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
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var g_3: vec4<f32>;
var param_397: vec2<f32>;
var param_398: f32;
var param_399: f32;
var param_400: vec2<f32>;
var param_401: f32;
var param_402: vec3<f32>;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: vec3<f32>;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: vec4<f32>;
var param_411: f32;
var param_412: f32;
var param_413: vec4<f32>;
var param_414: vec3<f32>;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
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
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var lq: vec2<f32>;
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
var phi_6780_: i32;
var phi_6790_: f32;
var phi_6787_: f32;
var phi_6782_: f32;
var phi_6792_: f32;
var phi_3289_: bool;
var phi_6795_: vec3<f32>;
var phi_6798_: vec3<f32>;
let _e600 = given.uOwn[5i];
let _e602 = clamp(-(_e600), 0f, 1f);
let _e605 = clamp(_e600, 0f, 1f);
let _e610 = given.uOwn[7i];
let _e611 = max(_e610, 0f);
let _e613 = exp2((2.4f * _e611));
psRad = (((0.74f - (0.1f * _e602)) + (0.06f * _e605)) * _e613);
psPow = mix(mix(2f, 5.5f, _e602), 1.25f, _e605);
let _e617 = (*p_5);
w0_ = _e617;
let _e619 = max(-(_e610), 0f);
let _e620 = (_e619 > 0f);
phi_6790_ = 0f;
phi_6787_ = 0f;
if _e620 {
let _e622 = (1.72f / max(_e619, 0.0001f));
let _e624 = (*p_5)[0u];
let _e628 = floor((((_e624 - -0.27f) / _e622) + 0.5f));
let _e630 = (*p_5)[0u];
(*p_5)[0u] = (_e630 - (_e628 * _e622));
param_356 = ((_e628 * 3.7f) + 5f);
let _e634 = psH_f((&param_356));
phi_6780_ = 0i;
loop {
let _e636 = phi_6780_;
if (_e636 < 6i) {
let _e640 = (_e636 + i32((_e634 * 5f)));
indexable = array<vec3<f32>, 6>(vec3<f32>(0.86f, 0.79f, 0.66f), vec3<f32>(0.67f, 0.64f, 0.59f), vec3<f32>(0.76f, 0.62f, 0.43f), vec3<f32>(0.55f, 0.3f, 0.17f), vec3<f32>(0.33f, 0.26f, 0.21f), vec3<f32>(0.94f, 0.9f, 0.82f));
let _e649 = indexable[(_e640 - (i32(floor((f32(_e640) / f32(6i)))) * 6i))];
param_357 = _e649;
let _e650 = psAshen_f((&param_357));
let _e653 = (_e636 + i32((_e634 * 6f)));
indexable_1 = array<vec3<f32>, 6>(vec3<f32>(0.95f, 0.74f, 0.22f), vec3<f32>(0.16f, 0.52f, 0.58f), vec3<f32>(0.9f, 0.43f, 0.18f), vec3<f32>(0.72f, 0.14f, 0.15f), vec3<f32>(0.13f, 0.17f, 0.42f), vec3<f32>(0.96f, 0.91f, 0.8f));
let _e662 = indexable_1[(_e653 - (i32(floor((f32(_e653) / f32(6i)))) * 6i))];
let _e665 = given.uOwn[1i];
psC[_e636] = mix(_e650, _e662, vec3(clamp(_e665, 0f, 1f)));
continue;
} else {
break;
}
continuing {
phi_6780_ = (_e636 + 1i);
}
}
psMoved = (_e628 * 1.3f);
phi_6790_ = _e634;
phi_6787_ = _e628;
}
let _e673 = phi_6790_;
let _e675 = phi_6787_;
let _e678 = given.uOwn[4i];
param_358 = _e678;
param_359 = vec3<f32>(0.085f, 0.085f, 0.095f);
param_360 = vec3<f32>(0.9f, 0.86f, 0.79f);
param_361 = vec3<f32>(0.36f, 0.53f, 0.6f);
let _e679 = psTri_f((&param_358), (&param_359), (&param_360), (&param_361));
let _e681 = w0_[0u];
let _e683 = w0_[1u];
param_362 = -0.5f;
param_363 = 1.1f;
param_364 = (_e681 - (0.4f * _e683));
let _e686 = psS_f((&param_362), (&param_363), (&param_364));
let _e688 = (1.04f - (0.17f * _e686));
param_365 = (_e617 * vec2<f32>(9f, 7f));
let _e690 = noise_f((&param_365));
param_366 = (_e617 * vec2<f32>(3f, 45f));
let _e702 = noise_f((&param_366));
let _e709 = (*p_5)[1u];
param_367 = (_e709 - -0.335f);
let _e711 = psCut_f((&param_367));
let _e714 = (*p_5);
let _e716 = given.uSpace;
sh = (_e714 - vec2<f32>((0.03f + (0.05f * _e716)), -0.075f));
let _e721 = (*p_5)[1u];
if (_e721 < -0.335f) {
let _e723 = (*p_5)[1u];
let _e727 = sh[0u];
sh[0u] = (_e727 - ((-0.335f - _e723) * 0.5f));
}
let _e730 = sh[0u];
let _e733 = sh[1u];
param_368 = min(_e733, 0.44f);
let _e735 = psWide_f((&param_368));
param_369 = 0.09f;
param_370 = -0.1f;
param_371 = (abs(_e730) - _e735);
let _e737 = psS_f((&param_369), (&param_370), (&param_371));
param_372 = 0.5f;
param_373 = 0.4f;
let _e738 = sh[1u];
param_374 = _e738;
let _e739 = psS_f((&param_372), (&param_373), (&param_374));
param_375 = 0.3f;
param_376 = 0.38f;
let _e741 = sh[1u];
param_377 = _e741;
let _e742 = psS_f((&param_375), (&param_376), (&param_377));
let _e745 = ((_e737 * _e739) * (1f - (0.65f * _e742)));
phi_6782_ = _e745;
if _e620 {
let _e748 = sh[0u];
sh[0u] = (_e748 + (1.72f / max(_e619, 0.0001f)));
let _e750 = sh[0u];
let _e752 = sh[1u];
param_378 = min(_e752, 0.44f);
let _e754 = psWide_f((&param_378));
param_379 = 0.09f;
param_380 = -0.1f;
param_381 = (abs(_e750) - _e754);
let _e756 = psS_f((&param_379), (&param_380), (&param_381));
param_382 = 0.5f;
param_383 = 0.4f;
let _e757 = sh[1u];
param_384 = _e757;
let _e758 = psS_f((&param_382), (&param_383), (&param_384));
param_385 = 0.3f;
param_386 = 0.38f;
let _e760 = sh[1u];
param_387 = _e760;
let _e761 = psS_f((&param_385), (&param_386), (&param_387));
param_388 = -1.5f;
param_389 = -0.7f;
let _e766 = (*p_5)[1u];
param_390 = _e766;
let _e767 = psS_f((&param_388), (&param_389), (&param_390));
phi_6782_ = (max(_e745, ((_e756 * _e758) * (1f - (0.65f * _e761)))) * mix(1f, _e767, _e619));
}
let _e771 = phi_6782_;
let _e772 = psLamp;
let _e773 = psNight;
let _e779 = (mix((_e679 * (_e688 + (0.035f * (_e690 - 0.5f)))), (((mix(_e679, vec3<f32>(0.7f, 0.54f, 0.38f), vec3((0.6f - (0.4f * clamp(-(_e678), 0f, 1f))))) * (0.97f + (0.1f * _e702))) * _e688) * 1.04f), vec3(_e711)) * (_e772 * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.6f, 0.5f, 0.43f), vec3<f32>(0.62f, 0.55f, 0.6f), vec3(_e773)), vec3(_e771))));
if (_e675 != 0f) {
let _e785 = psRad;
psRad = (_e785 * (1f - (0.2f * fract((_e673 * 7f)))));
if (_e673 < 0.33f) {
phi_6792_ = 1.35f;
} else {
phi_6792_ = select(4.6f, 2f, (_e673 < 0.66f));
}
let _e791 = phi_6792_;
psPow = _e791;
}
let _e793 = (*p_5)[0u];
let _e794 = (_e793 - -0.27f);
let _e795 = (*p_5)[1u];
param_391 = _e795;
let _e796 = psWide_f((&param_391));
let _e797 = (*p_5)[1u];
param_392 = (_e797 + 0.004f);
let _e799 = psWide_f((&param_392));
let _e800 = (_e799 - _e796);
let _e801 = (_e800 * 249.99998f);
let _e808 = (*p_5)[1u];
let _e810 = min(((_e796 - abs(_e794)) / sqrt((1f + (_e801 * _e801)))), (_e808 + 1.04f));
let _e812 = (0.405f + (1.5f * _e611));
let _e814 = (*p_5)[1u];
let _e817 = given.uLoop;
let _e823 = ((_e793 - -0.24000001f) - ((_e814 - 0.3f) * (0.22f + (0.04f * sin((6.2831855f * _e817))))));
param_393 = -0.011f;
param_394 = 0.011f;
param_395 = -(_e823);
let _e825 = psS_f((&param_393), (&param_394), (&param_395));
let _e828 = psLamp;
let _e829 = (mix(vec3<f32>(0.32f, 0.2f, 0.11f), vec3<f32>(0.85f, 0.66f, 0.42f), vec3(_e825)) * _e828);
param_396 = (abs(_e823) - 0.0105f);
let _e832 = psCut_f((&param_396));
let _e833 = (2f * _e611);
let _e835 = (*p_5)[1u];
let _e837 = (_e832 * step((0.2f + _e833), _e835));
let _e838 = psPx;
let _e840 = (_e810 > (-2f * _e838));
phi_3289_ = _e840;
if _e840 {
let _e841 = (*p_5)[1u];
phi_3289_ = (_e841 < _e812);
}
let _e844 = phi_3289_;
phi_6798_ = _e779;
if _e844 {
let _e848 = clamp((_e794 / max((_e796 - 0.012f), 0.05f)), -0.999f, 0.999f);
let _e849 = asin(_e848);
let _e852 = sqrt((1f - (_e848 * _e848)));
let _e855 = given.uTravel;
let _e860 = psMoved;
psTurn = (((0.22f / _e613) * sin(((_e855 * 0.045f) + 0.4f))) + _e860);
let _e862 = (*p_5)[1u];
let _e868 = ((_e862 - 0.06f) * (1f - (((0.26f * _e852) * _e796) / _e613)));
let _e869 = (0.06f + _e868);
let _e870 = psTurn;
param_397 = vec2<f32>((_e849 + _e870), _e869);
param_398 = 1f;
let _e873 = psGrain_f((&param_397), (&param_398));
g_3 = _e873;
let _e875 = g_3[0u];
let _e876 = psTurn;
psAx = (_e796 * sin((_e875 - _e876)));
param_399 = -0.04f;
let _e880 = psWide_f((&param_399));
psFoot = _e880;
let _e890 = abs(_e848);
let _e901 = given.uCue;
let _e906 = (((0.315f + _e833) + (0.02f * cos((_e848 * 2.4f)))) + (((0.12f * _e901) * (1f - _e901)) * _e852));
let _e907 = g_3[0u];
let _e911 = g_3[1u];
param_400 = vec2<f32>(((_e907 * 0.66f) * _e613), _e911);
let _e914 = g_3[3u];
param_401 = _e914;
let _e915 = psPacked_f((&param_400), (&param_401));
let _e918 = given.uKind[4i];
param_402 = _e918;
let _e919 = psDye_f((&param_402));
let _e923 = g_3[3u];
param_403 = 0.17f;
param_404 = 0.05f;
param_405 = ((_e906 - _e869) + (0.03f * _e923));
let _e926 = psS_f((&param_403), (&param_404), (&param_405));
let _e929 = mix(_e915, _e919, vec3((clamp((_e901 * 1.2f), 0f, 1f) * _e926)));
phi_6795_ = _e929;
if _e620 {
param_406 = _e918;
let _e930 = psDye_f((&param_406));
let _e933 = given.uHits;
let _e938 = g_3[3u];
param_407 = 0.1f;
param_408 = 0.05f;
param_409 = (abs(((_e868 + 0.81f) - _e933)) + (0.04f * _e938));
let _e941 = psS_f((&param_407), (&param_408), (&param_409));
phi_6795_ = mix(_e929, _e930, vec3((((_e619 * 0.9f) * _e933) * _e941)));
}
let _e946 = phi_6795_;
param_410 = _e873;
param_411 = (0.4f + (0.6f * _e852));
let _e949 = psDot_f((&param_410), (&param_411));
let _e951 = psLamp;
let _e953 = g_3[0u];
param_412 = (0.5f + ((_e953 * 0.33f) * _e613));
let _e957 = psNow_f((&param_412));
let _e959 = psNight;
let _e964 = psLamp;
param_413 = _e873;
let _e965 = psGlint_f((&param_413));
param_414 = _e918;
let _e975 = psDye_f((&param_414));
let _e976 = (*p_5)[1u];
param_415 = 0.006f;
param_416 = 0f;
param_417 = abs((_e794 - (0.01f * sin((_e976 * 30f)))));
let _e982 = psS_f((&param_415), (&param_416), (&param_417));
let _e986 = g_3[1u];
param_418 = (_e906 - _e986);
let _e988 = psIn_f((&param_418));
let _e992 = psLamp;
let _e995 = psPx;
let _e997 = psPx;
param_419 = (0.02f + _e995);
param_420 = (0.02f - _e997);
param_421 = _e810;
let _e999 = psS_f((&param_419), (&param_420), (&param_421));
let _e1004 = psPx;
param_422 = ((3f * _e1004) + 0.003f);
param_423 = 0f;
param_424 = _e810;
let _e1007 = psS_f((&param_422), (&param_423), (&param_424));
let _e1011 = psLamp;
let _e1013 = psPx;
param_425 = (0.004f + _e1013);
param_426 = 0f;
param_427 = abs((_e810 - 0.011f));
let _e1017 = psS_f((&param_425), (&param_426), (&param_427));
let _e1022 = (mix(mix(mix(mix(mix(((_e779 * (0.93f - (0.35f * pow(_e890, 8f)))) + vec3<f32>(0.03f, 0.03f, 0.03f)), _e829, vec3(_e837)), _e975, vec3((_e982 * _e901))), ((_e946 * (((_e951 * (_e949 * ((0.5f + (0.62f * max(dot(normalize(vec3<f32>(_e848, (_e800 * -199.99998f), (_e852 + 0.05f))), vec3<f32>(-0.62f, 0.42f, 0.66f)), 0f))) * (1f - (0.35f * pow(_e890, 6f)))))) * _e957) * (1f + (0.15f * _e959)))) + (_e964 * _e965)), vec3(_e988)), ((_e779 * 0.62f) + (_e992 * 0.11f)), vec3((_e999 * 0.75f))), (_e779 * 0.42f), vec3((0.8f * _e1007))) + (((_e1011 * 0.35f) * _e1017) * select(0.35f, 1f, (_e848 < 0f))));
let _e1024 = abs((_e849 + 0.8f));
param_428 = 0.097f;
param_429 = 0.081f;
param_430 = _e1024;
let _e1025 = psS_f((&param_428), (&param_429), (&param_430));
let _e1026 = (*p_5)[1u];
let _e1028 = (*p_5)[1u];
param_431 = 0f;
param_432 = 0.03f;
param_433 = min((_e1026 + 0.58f), (0.255f - _e1028));
let _e1031 = psS_f((&param_431), (&param_432), (&param_433));
param_434 = 0.012f;
param_435 = 0.006f;
param_436 = _e1024;
let _e1033 = psS_f((&param_434), (&param_435), (&param_436));
let _e1037 = (*p_5)[1u];
param_437 = 0.014f;
param_438 = 0.008f;
param_439 = abs((_e1037 + 0.12f));
let _e1040 = psS_f((&param_437), (&param_438), (&param_439));
let _e1044 = psLamp;
let _e1046 = given.uTone;
param_440 = 0.55f;
param_441 = 0f;
param_442 = _e1024;
let _e1050 = psS_f((&param_440), (&param_441), (&param_442));
param_443 = -(_e810);
let _e1059 = psCut_f((&param_443));
phi_6798_ = mix(_e779, (_e1022 + ((_e1044 * (((((_e1025 * _e1031) * (1f - (0.85f * _e1033))) * (1f - (0.85f * _e1040))) * (0.42f + (0.1f * _e1046))) + (0.06f * _e1050))) * (vec3<f32>(1f, 1f, 1f) - (_e1022 * 0.5f)))), vec3(_e1059));
}
let _e1063 = phi_6798_;
let _e1064 = (*p_5)[1u];
let _e1069 = (*p_5)[1u];
let _e1073 = (abs(vec2<f32>(_e794, (_e1069 - _e812))) - vec2<f32>(0.185f, 0.004f));
lq = _e1073;
let _e1077 = lq[0u];
let _e1079 = lq[1u];
let _e1082 = (length(max(_e1073, vec2<f32>(0f, 0f))) + min(max(_e1077, _e1079), 0f));
let _e1084 = (*p_5)[1u];
let _e1087 = (_e794 * 5f);
let _e1092 = psLamp;
param_444 = 0.3f;
param_445 = 0f;
param_446 = abs((((_e1084 - _e812) * 43.47826f) - 0.35f));
let _e1095 = psS_f((&param_444), (&param_445), (&param_446));
param_447 = 0.5f;
param_448 = 0.1f;
param_449 = abs((_e1087 + 0.45f));
let _e1099 = psS_f((&param_447), (&param_448), (&param_449));
param_450 = 0.006f;
param_451 = 0f;
param_452 = (0.019f - _e1082);
let _e1106 = psS_f((&param_450), (&param_451), (&param_452));
param_453 = (_e1082 - 0.019f);
let _e1110 = psCut_f((&param_453));
return mix(mix(_e1063, _e829, vec3((_e837 * step(_e812, _e1064)))), mix(((_e779 * (0.7f - ((_e794 * 1.25f) * _e1087))) + (_e1092 * (0.08f + ((0.5f * _e1095) * _e1099)))), (_e779 * 0.45f), vec3((_e1106 * 0.6f))), vec3(_e1110));
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_454: f32;
var param_455: vec3<f32>;
var param_456: vec3<f32>;
var param_457: vec3<f32>;
var param_458: vec3<f32>;
var indexable_2: array<vec3<f32>, 6>;
var indexable_3: array<vec3<f32>, 6>;
var param_459: vec2<f32>;
var param_460: vec2<f32>;
var phi_6912_: i32;
var phi_6064_: bool;
var phi_6914_: f32;
var phi_6915_: f32;
var phi_6916_: vec3<f32>;
let _e505 = given.uOwn[0i];
psNight = clamp(-(_e505), 0f, 1f);
psDusk = clamp(_e505, 0f, 1f);
let _e509 = psNight;
psDim = (1f - (0.25f * _e509));
param_454 = _e505;
param_455 = vec3<f32>(0.3f, 0.38f, 0.56f);
param_456 = vec3<f32>(1f, 0.985f, 0.96f);
param_457 = vec3<f32>(1.06f, 0.82f, 0.6f);
let _e512 = psTri_f((&param_454), (&param_455), (&param_456), (&param_457));
psLamp = _e512;
phi_6912_ = 0i;
loop {
let _e514 = phi_6912_;
if (_e514 < 6i) {
indexable_2 = array<vec3<f32>, 6>(vec3<f32>(0.86f, 0.79f, 0.66f), vec3<f32>(0.67f, 0.64f, 0.59f), vec3<f32>(0.76f, 0.62f, 0.43f), vec3<f32>(0.55f, 0.3f, 0.17f), vec3<f32>(0.33f, 0.26f, 0.21f), vec3<f32>(0.94f, 0.9f, 0.82f));
let _e517 = indexable_2[_e514];
param_458 = _e517;
let _e518 = psAshen_f((&param_458));
indexable_3 = array<vec3<f32>, 6>(vec3<f32>(0.95f, 0.74f, 0.22f), vec3<f32>(0.16f, 0.52f, 0.58f), vec3<f32>(0.9f, 0.43f, 0.18f), vec3<f32>(0.72f, 0.14f, 0.15f), vec3<f32>(0.13f, 0.17f, 0.42f), vec3<f32>(0.96f, 0.91f, 0.8f));
let _e520 = indexable_3[_e514];
let _e523 = given.uOwn[1i];
psC[_e514] = mix(_e518, _e520, vec3(clamp(_e523, 0f, 1f)));
continue;
} else {
break;
}
continuing {
phi_6912_ = (_e514 + 1i);
}
}
let _e531 = given.uRes[0u];
let _e534 = given.uRes[1u];
let _e540 = given.uOwn[3i];
let _e545 = (clamp((0.95f / (_e531 / _e534)), 1f, 1.8f) * exp2((_e540 * select(0.5f, 0.9f, (_e540 < 0f)))));
let _e547 = given.uVar;
let _e548 = (_e547 < 0.5f);
let _e550 = select(vec2<f32>(0f, -0.05f), vec2<f32>(-0.06f, 0.06f), vec2(_e548));
let _e551 = (*p_6);
(*p_6) = (((_e551 - _e550) * _e545) + _e550);
let _e557 = given.uOwn[7i];
let _e559 = max(-(_e557), 0f);
let _e560 = (_e559 > 0f);
phi_6064_ = _e560;
if _e560 {
phi_6064_ = _e548;
}
let _e562 = phi_6064_;
phi_6914_ = _e545;
if _e562 {
let _e564 = (1f + (1.5f * _e559));
let _e566 = (*p_6);
(*p_6) = ((_e566 * _e564) - (vec2<f32>(0.2f, 0.36f) * _e559));
phi_6914_ = (_e545 * _e564);
}
let _e571 = phi_6914_;
psPx = ((0.75f * _e571) / _e534);
if _e548 {
phi_6915_ = (0.0062f * (1f + (0.9f * _e559)));
} else {
phi_6915_ = 0.0054f;
}
let _e578 = phi_6915_;
psG = _e578;
if _e548 {
let _e579 = (*p_6);
param_459 = _e579;
let _e580 = psBottle_f((&param_459));
phi_6916_ = _e580;
} else {
let _e581 = (*p_6);
param_460 = _e581;
let _e582 = psPanes_f((&param_460));
phi_6916_ = _e582;
}
let _e584 = phi_6916_;
return clamp(_e584, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn rot_f(a_5: ptr<function, f32>) -> mat2x2<f32> {
let _e494 = (*a_5);
let _e495 = cos(_e494);
let _e496 = (*a_5);
let _e497 = sin(_e496);
return mat2x2<f32>(vec2<f32>(_e495, -(_e497)), vec2<f32>(_e497, _e495));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_461: f32;
var phi_6917_: f32;
let _e497 = given.uStand[0u];
param_461 = _e497;
let _e498 = rot_f((&param_461));
let _e499 = (*p_7);
(*p_7) = (_e498 * _e499);
let _e503 = given.uBend[0u];
if (_e503 > 1.5f) {
let _e505 = (6.2831855f / _e503);
let _e506 = (*p_7);
let _e507 = length(_e506);
if (_e507 > 0.00001f) {
let _e510 = (*p_7)[1u];
let _e512 = (*p_7)[0u];
phi_6917_ = atan2(_e510, _e512);
} else {
phi_6917_ = 0f;
}
let _e515 = phi_6917_;
let _e522 = abs(((_e515 - (floor((_e515 / _e505)) * _e505)) - (3.1415927f / _e503)));
(*p_7) = (vec2<f32>(cos(_e522), sin(_e522)) * _e507);
}
let _e529 = given.uBend[1u];
let _e531 = (*p_7);
let _e532 = (*p_7);
let _e537 = (*p_7);
(*p_7) = (_e537 * max(0.2f, (1f + ((0.55f * _e529) * dot(_e531, _e532)))));
let _e541 = given.uBend[2u];
let _e544 = (*p_7)[1u];
let _e547 = given.uTime;
let _e551 = (*p_7)[1u];
let _e559 = (*p_7)[0u];
let _e564 = (*p_7)[0u];
let _e573 = (*p_7);
(*p_7) = (_e573 + (vec2<f32>((sin(((_e544 * 9f) + (_e547 * 0.53f))) + (0.6f * sin(((_e551 * 21f) - (_e547 * 0.71f))))), (sin(((_e559 * 8f) - (_e547 * 0.47f))) + (0.6f * sin(((_e564 * 19f) + (_e547 * 0.67f)))))) * (0.02f * _e541)));
let _e575 = (*p_7);
let _e578 = given.uStand[3u];
let _e582 = given.uStand;
return ((_e575 / vec2(_e578)) + _e582.yz);
}
fn main_1() {
var param_462: vec2<f32>;
var param_463: vec2<f32>;
var param_464: vec3<f32>;
var param_465: vec2<f32>;
var param_466: vec3<f32>;
var param_467: f32;
var param_468: vec3<f32>;
var param_469: vec2<f32>;
var phi_6717_: vec2<f32>;
var phi_6718_: vec3<f32>;
psMoved = 0f;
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
phi_6717_ = _e525;
if _e528 {
param_462 = _e525;
let _e529 = worldStand_f((&param_462));
phi_6717_ = _e529;
}
let _e531 = phi_6717_;
param_463 = _e531;
let _e532 = render_f((&param_463));
let _e533 = max(_e532, vec3<f32>(0f, 0f, 0f));
phi_6718_ = _e533;
if _e528 {
param_464 = _e533;
param_465 = _e520;
let _e534 = worldColour_f((&param_464), (&param_465));
phi_6718_ = _e534;
}
let _e536 = phi_6718_;
param_466 = _e536;
let _e538 = given.uHue;
param_467 = _e538;
let _e539 = hueShift_f((&param_466), (&param_467));
param_468 = _e539;
let _e540 = grade_f((&param_468));
let _e542 = given.uTime;
param_469 = (_e514 + vec2((fract(_e542) * 91.7f)));
let _e547 = hash21_f((&param_469));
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
