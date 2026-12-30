const table_0: array<vec3<f32>, 8> = array<vec3<f32>, 8>(vec3<f32>(0f, 0.58f, 0.36f), vec3<f32>(0.371f, 0.456f, 0.36f), vec3<f32>(-0.548f, 0.31f, 0.36f), vec3<f32>(0.437f, 0.408f, 0.36f), vec3<f32>(-0.64f, 0.1f, 0.26f), vec3<f32>(-0.2f, 0.1f, 0.26f), vec3<f32>(0.24f, 0.1f, 0.26f), vec3<f32>(0.68f, 0.1f, 0.26f));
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
var<private> pgPx: f32;
var<private> pgHand: f32;
var<private> pgFit: f32;
var<private> pgShell: vec2<f32>;
var<private> pgShade: vec3<f32>;
var<private> pgLime: vec3<f32>;
var<private> pgFlesh: vec3<f32>;
var<private> pgThin: vec3<f32>;
var<private> pgForm: vec3<f32>;
var<private> pgPuff: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e493 = (*p);
(*p) = fract((_e493 * vec2<f32>(105.354f, 406.228f)));
let _e496 = (*p);
let _e497 = (*p);
let _e500 = (*p);
(*p) = (_e500 + vec2(dot(_e496, (_e497 + vec2<f32>(47.04f, 47.04f)))));
let _e504 = (*p)[0u];
let _e506 = (*p)[1u];
return fract((_e504 * _e506));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e493 = (*c);
let _e501 = (*c)[2u];
let _e505 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e493.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e505)) * _e501);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e495 = (*c_1);
let _e500 = (*c_1);
let _e506 = (*c_1)[2u];
let _e508 = (*c_1)[1u];
let _e511 = mix(vec4<f32>(_e495.z, _e495.y, -1f, 0.6666667f), vec4<f32>(_e500.y, _e500.z, 0f, -0.33333334f), vec4(step(_e506, _e508)));
q = _e511;
let _e514 = (*c_1)[0u];
let _e519 = (*c_1)[0u];
let _e524 = q[0u];
let _e525 = (*c_1)[0u];
r = mix(vec4<f32>(_e511.x, _e511.y, _e511.w, _e514), vec4<f32>(_e519, _e511.y, _e511.z, _e511.x), vec4(step(_e524, _e525)));
let _e530 = r[0u];
let _e532 = r[3u];
let _e534 = r[1u];
let _e536 = (_e530 - min(_e532, _e534));
let _e538 = r[2u];
let _e539 = r[3u];
let _e540 = r[1u];
let _e547 = r[0u];
let _e550 = r[0u];
return vec3<f32>(abs((_e538 + ((_e539 - _e540) / ((6f * _e536) + 0.000001f)))), (_e536 / (_e547 + 0.000001f)), _e550);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7192_: bool;
let _e497 = given.uCalm;
let _e498 = (_e497 <= 0f);
phi_7192_ = _e498;
if _e498 {
let _e500 = given.uPull;
phi_7192_ = (_e500 <= 0f);
}
let _e503 = phi_7192_;
if _e503 {
let _e504 = (*c_2);
return _e504;
}
let _e505 = (*c_2);
param = _e505;
let _e506 = gradeToHsv_f((&param));
h = _e506;
let _e508 = given.uArcMid;
let _e510 = given.uArcWide;
let _e512 = h[0u];
let _e520 = h[1u];
let _e523 = h[2u];
param_1 = vec3<f32>(fract((_e508 + (_e510 * sin((6.2831855f * (_e512 - 0.32f)))))), (_e520 * 0.9f), _e523);
let _e525 = gradeToRgb_f((&param_1));
let _e526 = (*c_2);
let _e528 = given.uPull;
(*c_2) = mix(_e526, _e525, vec3(_e528));
let _e531 = (*c_2);
let _e533 = (*c_2);
(*c_2) = mix(_e533, vec3(dot(_e531, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e497));
let _e537 = min(_e497, 0.5f);
let _e538 = (*c_2);
return ((_e538 * (1f - (0.2f * _e537))) + vec3((0.024f * _e537)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e494 = (*turn);
let _e495 = (_e494 * 6.2831855f);
let _e496 = cos(_e495);
let _e497 = (*c_3);
let _e499 = (*c_3);
let _e504 = (*c_3);
return (((_e497 * _e496) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e499) * sin(_e495))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e504)) * (1f - _e496)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e493 = (*c_4);
return dot(_e493, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7559_: f32;
var phi_7560_: vec3<f32>;
var phi_7561_: f32;
let _e497 = (*c_5);
let _e501 = given.uTouch[0u];
(*c_5) = (min(_e497, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e501)));
let _e505 = (*c_5);
let _e508 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e505, vec3((1f + (select(1.1f, 0.7f, (_e508 < 0f)) * _e508)))), vec3<f32>(0f, 0f, 0f));
let _e516 = (*c_5);
param_2 = _e516;
let _e517 = worldLight_f((&param_2));
let _e520 = given.uTouch[3u];
phi_7559_ = _e517;
if (_e520 > 0f) {
let _e522 = (*c_5);
(*c_5) = max((_e522 + vec3((_e520 * (1f - (2f * min(_e517, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e530 = (*c_5);
param_3 = _e530;
let _e531 = worldLight_f((&param_3));
phi_7559_ = _e531;
}
let _e533 = phi_7559_;
let _e535 = given.uToned;
if (_e535 > 0f) {
let _e537 = clamp(_e533, 0f, 1f);
if (_e537 < 0.5f) {
let _e541 = given.uTones[0i];
let _e544 = given.uTones[1i];
phi_7560_ = mix(_e541, _e544, vec3(smoothstep(0f, 0.5f, _e537)));
} else {
let _e550 = given.uTones[1i];
let _e553 = given.uTones[2i];
phi_7560_ = mix(_e550, _e553, vec3(smoothstep(0.5f, 1f, _e537)));
}
let _e558 = phi_7560_;
let _e559 = (*c_5);
(*c_5) = mix(_e559, _e558, vec3(_e535));
}
let _e562 = (*c_5);
param_4 = _e562;
let _e563 = worldLight_f((&param_4));
let _e565 = (*c_5);
let _e568 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e563), _e565, vec3((1f + (select(1.2f, 1f, (_e568 < 0f)) * _e568)))), vec3<f32>(0f, 0f, 0f));
let _e578 = given.uMist[3u];
if (_e578 > 0f) {
let _e581 = (*p_1)[1u];
let _e583 = clamp((0.5f + _e581), 0f, 1f);
let _e585 = given.uMistFrom;
if (_e585 < 0f) {
phi_7561_ = mix(1f, (1f - _e583), -(_e585));
} else {
phi_7561_ = mix(1f, _e583, _e585);
}
let _e592 = phi_7561_;
let _e593 = (*c_5);
let _e595 = given.uMist;
(*c_5) = mix(_e593, _e595.xyz, vec3(clamp((_e578 * mix(1f, (1.4f * _e592), abs(_e585))), 0f, 1f)));
}
let _e604 = (*c_5);
let _e606 = given.uEdge;
let _e607 = (*p_1);
return (_e604 * (1f - (_e606 * smoothstep(0.3f, 1.05f, length((_e607 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e493 = (*light);
(*light) = max(_e493, vec3<f32>(0f, 0f, 0f));
let _e495 = (*light);
let _e496 = (*light);
let _e500 = (*light);
(*light) = ((_e495 * (vec3<f32>(1f, 1f, 1f) + (_e496 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e500));
let _e503 = (*light);
return pow(_e503, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn pgLum_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e493 = (*c_6);
return dot(_e493, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn pgDye_f(c_7: ptr<function, vec3<f32>>, dye: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
var param_5: vec3<f32>;
var param_6: vec3<f32>;
let _e497 = (*c_7);
let _e498 = (*c_7);
param_5 = _e498;
let _e499 = pgLum_f((&param_5));
let _e500 = (*dye);
let _e502 = (*dye);
param_6 = _e502;
let _e503 = pgLum_f((&param_6));
let _e507 = (*k);
return mix(_e497, ((_e500 * _e499) / vec3(max(_e503, 0.02f))), vec3(_e507));
}
fn pgDn_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e495 = (*b);
let _e496 = (*a);
let _e497 = (*x);
return (1f - smoothstep(_e495, _e496, _e497));
}
fn pgInk_f(k_1: ptr<function, i32>) -> vec3<f32> {
let _e493 = (*k_1);
let _e496 = given.uKind[_e493];
return (((_e496 * _e496) * 1.5f) + (_e496 * 0.1f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e498 = (*p_2);
let _e499 = floor(_e498);
let _e500 = (*p_2);
let _e501 = fract(_e500);
f = ((_e501 * _e501) * (vec2<f32>(3f, 3f) - (_e501 * 2f)));
param_7 = _e499;
let _e506 = hash21_f((&param_7));
param_8 = (_e499 + vec2<f32>(1f, 0f));
let _e508 = hash21_f((&param_8));
let _e510 = f[0u];
param_9 = (_e499 + vec2<f32>(0f, 1f));
let _e513 = hash21_f((&param_9));
param_10 = (_e499 + vec2<f32>(1f, 1f));
let _e515 = hash21_f((&param_10));
let _e516 = f[0u];
let _e519 = f[1u];
return mix(mix(_e506, _e508, _e510), mix(_e513, _e515, _e516), _e519);
}
fn pgSmoke_f(col: ptr<function, vec3<f32>>, q_1: ptr<function, vec2<f32>>, light_1: ptr<function, vec3<f32>>) {
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: i32;
var phi_699_: bool;
var phi_7369_: f32;
var phi_7368_: f32;
var phi_7367_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
let _e501 = given.uHits;
let _e502 = (_e501 < 0.01f);
phi_699_ = _e502;
if !(_e502) {
let _e504 = (*q_1);
phi_699_ = (length(_e504) > 0.45f);
}
let _e508 = phi_699_;
if _e508 {
return;
}
let _e509 = (1f - _e501);
phi_7369_ = 0f;
phi_7368_ = 0.5f;
phi_7367_ = 0i;
loop {
let _e511 = phi_7369_;
let _e513 = phi_7368_;
let _e515 = phi_7367_;
local = _e513;
local_1 = _e511;
if (_e515 < 7i) {
let _e517 = f32(_e515);
let _e518 = (*q_1);
let _e532 = (((_e518 * vec2<f32>(4.166667f, 4.166667f)) - (vec2<f32>(sin((_e517 * 2.4f)), (0.2f + (0.23f * _e517))) * (0.3f + (0.3f * _e509)))) / vec2((0.34f + (0.16f * _e509))));
let _e534 = (*q_1);
param_11 = ((_e534 * 30f) + vec2(_e517));
let _e538 = noise_f((&param_11));
param_12 = 1f;
param_13 = 0.35f;
param_14 = (length(_e532) + (0.7f * (_e538 - 0.5f)));
let _e542 = pgDn_f((&param_12), (&param_13), (&param_14));
local_2 = max(_e511, _e542);
local_3 = mix(_e513, (0.5f + (0.5f * dot(_e532, vec2<f32>(-0.6f, 0.8f)))), _e542);
continue;
} else {
break;
}
continuing {
let _e568 = local_2;
phi_7369_ = _e568;
let _e571 = local_3;
phi_7368_ = _e571;
phi_7367_ = (_e515 + 1i);
}
}
let _e549 = (*col);
let _e551 = local;
let _e554 = (*light_1);
param_15 = 4i;
let _e556 = pgInk_f((&param_15));
let _e561 = local_1;
(*col) = mix(_e549, ((_e554 * mix(0.3f, 1.1f, clamp(_e551, 0f, 1f))) + (_e556 * 0.2f)), vec3((_e561 * sqrt(_e501))));
return;
}
fn pgBrush_f(q_2: ptr<function, vec2<f32>>, along: ptr<function, f32>, over: ptr<function, f32>) -> f32 {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
let _e497 = (*along);
let _e498 = (*over);
let _e500 = (*q_2);
(*q_2) = (_e500 * vec2<f32>(_e497, _e498));
let _e502 = (*q_2);
param_16 = _e502;
let _e503 = noise_f((&param_16));
let _e505 = (*q_2);
param_17 = ((_e505 * 2.7f) + vec2<f32>(5f, 5f));
let _e508 = noise_f((&param_17));
return ((0.6f * _e503) + (0.4f * _e508));
}
fn pgWood_f(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
let _e496 = (*q_3);
param_18 = _e496;
param_19 = 50f;
param_20 = 3f;
let _e497 = pgBrush_f((&param_18), (&param_19), (&param_20));
return (vec3<f32>(0.34f, 0.19f, 0.085f) * (0.4f + _e497));
}
fn pgIn_f(d: ptr<function, f32>) -> f32 {
var param_21: f32;
var param_22: f32;
var param_23: f32;
let _e496 = pgPx;
let _e498 = pgPx;
param_21 = _e498;
param_22 = -(_e496);
let _e499 = (*d);
param_23 = _e499;
let _e500 = pgDn_f((&param_21), (&param_22), (&param_23));
return _e500;
}
fn pgWing_f(p_3: ptr<function, vec2<f32>>, x_1: ptr<function, f32>, lit: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_24: f32;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
let _e502 = (*lit);
let _e504 = (*x_1);
let _e510 = (*lit);
let _e512 = (*x_1);
param_24 = (abs((abs((_e512 - 0.16f)) - 0.03f)) - 0.004f);
let _e518 = pgIn_f((&param_24));
let _e521 = (*x_1);
let _e523 = (*p_3)[1u];
param_25 = vec2<f32>(_e521, _e523);
let _e525 = pgWood_f((&param_25));
param_26 = 0.045f;
param_27 = 0.004f;
let _e526 = (*x_1);
param_28 = _e526;
let _e527 = pgDn_f((&param_26), (&param_27), (&param_28));
let _e531 = (*lit);
let _e532 = pgShade;
let _e535 = (*x_1);
param_29 = (_e535 - 0.046f);
let _e537 = pgIn_f((&param_29));
let _e540 = (*lit);
let _e542 = (*x_1);
let _e544 = (*p_3)[1u];
param_30 = (length(vec2<f32>((_e542 - 0.01f), ((fract((_e544 * 8f)) - 0.5f) * 0.125f))) - 0.0045f);
let _e552 = pgIn_f((&param_30));
return mix(mix(mix((((_e502 * 0.08f) * exp((_e504 * -7f))) + vec3<f32>(0.006f, 0.006f, 0.006f)), (vec3<f32>(0.2f, 0.14f, 0.08f) * _e510), vec3(_e518)), ((_e525 * (0.35f + (1.2f * _e527))) * (_e531 + _e532)), vec3(_e537)), (_e540 * 0.6f), vec3(_e552));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e493 = (*n);
return fract((sin((_e493 * 127.1f)) * 43758.547f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_414_: bool;
var phi_421_: bool;
var phi_428_: bool;
let _e494 = (*uv)[0u];
let _e495 = (_e494 < 0f);
phi_414_ = _e495;
if !(_e495) {
let _e497 = (*uv)[0u];
phi_414_ = (_e497 > 1f);
}
let _e500 = phi_414_;
phi_421_ = _e500;
if !(_e500) {
let _e503 = (*uv)[1u];
phi_421_ = (_e503 < 0f);
}
let _e506 = phi_421_;
phi_428_ = _e506;
if !(_e506) {
let _e509 = (*uv)[1u];
phi_428_ = (_e509 > 1f);
}
let _e512 = phi_428_;
if _e512 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e513 = (*uv);
let _e514 = textureSample(uMapT, uMapS, _e513);
return _e514;
}
fn pgPiece_f(c_8: ptr<function, vec3<f32>>, uv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var m: vec4<f32>;
var param_31: vec2<f32>;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: f32;
let _e499 = (*uv_1);
param_31 = _e499;
let _e500 = piece_f((&param_31));
m = _e500;
let _e503 = m[3u];
let _e507 = m[3u];
let _e511 = (*c_8);
param_32 = _e511;
param_33 = (_e500.xyz / vec3(max(_e503, 0.05f)));
param_34 = (clamp((_e507 * 1.3f), 0f, 1f) * 0.65f);
let _e512 = pgDye_f((&param_32), (&param_33), (&param_34));
let _e513 = m[3u];
return (_e512 * (1f + (0.5f * _e513)));
}
fn pgPaint_f(t: ptr<function, f32>, dye_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: f32;
let _e497 = (*t);
(*t) = clamp(_e497, 0f, 1f);
let _e499 = (*t);
let _e503 = (*t);
param_35 = mix(mix(vec3<f32>(0.02f, 0.017f, 0.021f), vec3<f32>(0.19f, 0.16f, 0.14f), vec3(smoothstep(0f, 0.5f, _e499))), vec3<f32>(0.74f, 0.67f, 0.53f), vec3(smoothstep(0.4f, 1f, _e503)));
let _e507 = (*dye_1);
param_36 = _e507;
let _e508 = pgHand;
param_37 = _e508;
let _e509 = pgDye_f((&param_35), (&param_36), (&param_37));
return _e509;
}
fn pgSky_f(p_4: ptr<function, vec2<f32>>, lit_1: ptr<function, vec3<f32>>, v: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var o: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: vec3<f32>;
var phi_7477_: vec3<f32>;
var phi_7480_: vec3<f32>;
var phi_7478_: i32;
var phi_7479_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
let _e515 = (*v);
let _e516 = length(_e515);
let _e518 = (*v)[1u];
let _e520 = (*v)[0u];
let _e522 = atan2(_e518, (_e520 + 0.00001f));
let _e523 = (*p_4);
param_38 = _e523;
param_39 = 5f;
param_40 = 42f;
let _e524 = pgBrush_f((&param_38), (&param_39), (&param_40));
let _e525 = (_e524 - 0.5f);
let _e536 = (*p_4)[1u];
let _e551 = (*p_4)[1u];
param_41 = ((((0.62f - (0.5f * _e536)) + ((0.18f * smoothstep(-0.35f, 0.35f, sin((((_e522 * 15f) + (0.5f * sin((_e522 * 4f)))) + (1.5f * _e525))))) * exp((_e516 * -2f)))) + (0.3f * _e525)) + (0.25f * exp((_e516 * -4f))));
param_42 = mix(vec3<f32>(1f, 0.72f, 0.42f), vec3<f32>(0.26f, 0.54f, 0.8f), vec3(smoothstep(0.15f, 0.6f, (_e551 + (0.6f * _e516)))));
let _e557 = pgPaint_f((&param_41), (&param_42));
let _e559 = (*p_4)[0u];
let _e561 = pgFit;
let _e564 = (*p_4)[1u];
param_43 = _e557;
param_44 = vec2<f32>((0.5f + ((0.55f * _e559) / _e561)), (0.75f - (1.3f * _e564)));
let _e568 = pgPiece_f((&param_43), (&param_44));
let _e571 = given.uOwn[7i];
let _e572 = max(_e571, 0f);
let _e577 = given.uOwn[6i];
let _e579 = max(-(_e577), 0f);
let _e580 = (_e579 > 0f);
phi_7477_ = _e568;
if _e580 {
param_45 = ((0.2f + (0.2f * _e525)) + (0.5f * exp((_e516 * -5f))));
param_46 = vec3<f32>(0.4f, 0.5f, 0.95f);
let _e587 = pgPaint_f((&param_45), (&param_46));
phi_7477_ = mix(_e568, _e587, vec3((0.9f * _e579)));
}
let _e592 = phi_7477_;
param_47 = (0.9f - (0.2f * _e525));
param_48 = mix(vec3<f32>(1f, 0.66f, 0.22f), vec3<f32>(1f, 0.26f, 0.12f), vec3(_e572));
let _e595 = pgPaint_f((&param_47), (&param_48));
let _e597 = given.uMic;
param_49 = (((_e516 - 0.12f) - (0.07f * max(_e577, 0f))) - (0.04f * _e572));
let _e607 = pgIn_f((&param_49));
let _e608 = (*v);
param_50 = (length((_e608 - vec2<f32>(0.055f, 0.03f))) - 0.1f);
let _e612 = pgIn_f((&param_50));
let _e617 = mix(_e592, (_e595 * (1f + (0.3f * _e597))), vec3((_e607 * (1f - (_e579 * _e612)))));
phi_7479_ = _e617;
if _e580 {
phi_7480_ = _e617;
phi_7478_ = 0i;
loop {
let _e619 = phi_7480_;
let _e621 = phi_7478_;
local_5 = _e619;
if (_e621 < 2i) {
let _e623 = (*p_4)[0u];
let _e624 = f32(_e621);
let _e626 = (5f + (2f * _e624));
let _e629 = ((_e623 * _e626) + (0.4f * _e624));
let _e630 = floor(_e629);
param_51 = (_e630 + (17f * _e624));
let _e633 = hash11_f((&param_51));
let _e634 = (_e633 * 9f);
let _e644 = given.uTime;
let _e650 = (*p_4)[1u];
let _e656 = vec2<f32>((((((_e629 - _e630) - 0.3f) - (0.4f * _e633)) / _e626) + (0.006f * sin(((_e644 * 0.3f) + _e634)))), ((_e650 - 0.06f) - (0.36f * fract((_e633 * 37f)))));
o = _e656;
let _e658 = o[0u];
let _e660 = o[1u];
let _e663 = (atan2(_e658, (_e660 + 0.00001f)) + 0.62831855f);
let _e669 = abs(((_e663 - (floor((_e663 / 1.2566371f)) * 1.2566371f)) - 0.62831855f));
let _e678 = o[0u];
param_52 = (abs(_e678) - 0.0006f);
let _e681 = pgIn_f((&param_52));
let _e682 = o[1u];
let _e688 = o[1u];
let _e689 = o[0u];
param_53 = (0.75f + (12f * (_e688 - _e689)));
param_54 = vec3<f32>(1f, 0.8f, 0.45f);
let _e693 = pgPaint_f((&param_53), (&param_54));
let _e698 = given.uBands[i32((_e633 * 15f))];
let _e702 = given.uKeys;
param_55 = (((length(_e656) * (cos(_e669) + (1.2f * sin(_e669)))) - (0.018f + (0.02f * fract(_e634)))) * 0.8f);
let _e706 = pgIn_f((&param_55));
local_4 = mix(mix(_e619, (_e619 * 0.45f), vec3(((_e681 * step(0f, _e682)) * _e579))), (_e693 * ((1.2f + (2f * _e698)) + _e702)), vec3((_e706 * _e579)));
continue;
} else {
break;
}
continuing {
let _e726 = local_4;
phi_7480_ = _e726;
phi_7478_ = (_e621 + 1i);
}
}
let _e730 = local_5;
phi_7479_ = _e730;
}
let _e712 = phi_7479_;
let _e713 = pgShade;
let _e714 = (*lit_1);
let _e715 = (*lit_1);
param_56 = _e715;
let _e716 = pgLum_f((&param_56));
return (_e712 * (_e713 + (_e714 / vec3((0.75f + (0.35f * _e716))))));
}
fn pgIn_ff(d_1: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_57: f32;
var param_58: f32;
var param_59: f32;
let _e497 = (*s);
let _e499 = (*s);
param_57 = _e499;
param_58 = -(_e497);
let _e500 = (*d_1);
param_59 = _e500;
let _e501 = pgDn_f((&param_57), (&param_58), (&param_59));
return _e501;
}
fn pgCut_f(i: ptr<function, i32>, q_4: ptr<function, vec2<f32>>, size: ptr<function, f32>, d_2: ptr<function, f32>, lit_2: ptr<function, vec3<f32>>, under: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec3<f32>;
var param_72: vec2<f32>;
var o_1: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var gf: vec2<f32>;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var phi_7454_: vec3<f32>;
var phi_7455_: vec3<f32>;
var phi_7452_: f32;
var phi_7451_: i32;
var phi_7466_: f32;
var phi_7461_: f32;
var phi_7456_: f32;
var phi_5305_: bool;
var phi_7462_: vec3<f32>;
var phi_7474_: vec3<f32>;
var phi_7471_: f32;
var local_6: f32;
var phi_7453_: vec3<f32>;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: vec3<f32>;
let _e530 = (*i);
let _e531 = f32(_e530);
let _e532 = (*i);
let _e541 = select(-1f, 1f, ((_e532 - (i32(floor((f32(_e532) / f32(2i)))) * 2i)) == 0i));
let _e544 = given.uOwn[6i];
let _e545 = max(_e544, 0f);
phi_7454_ = vec3<f32>(0f, 0f, 0f);
if (_e545 > 0f) {
let _e548 = (*q_4)[0u];
let _e550 = given.uPad;
let _e555 = given.uTime;
let _e563 = ((_e548 + ((_e541 * (0.05f + (0.04f * _e550))) * sin(((_e555 * 0.23f) + (_e531 * 1.3f))))) + (_e531 * 0.37f));
let _e564 = (*size);
let _e568 = given.uEnergy;
let _e571 = (_e531 * 3f);
let _e579 = given.uBands[i32((_e571 - (floor((_e571 / 16f)) * 16f)))];
let _e583 = (*q_4)[1u];
let _e584 = (*size);
let _e587 = pgForm[1u];
let _e589 = (_e583 / ((_e584 * 0.95f) * _e587));
let _e603 = (0.35f + ((0.6f * (0.75f + ((0.2f + (0.5f * _e568)) * _e579))) * pow((1f - abs(sin((3.1415927f * (fract(((_e563 / (_e564 * 1.5f)) + (((0.24f * _e541) * _e589) * _e589))) - 0.5f))))), 1.3f)));
let _e605 = (*size);
let _e608 = (_e603 - _e589);
let _e612 = (*q_4);
param_60 = (_e612 * 30f);
let _e614 = noise_f((&param_60));
let _e618 = (0.5f * cos(((_e608 * 21.99115f) + (0.8f * _e614))));
let _e619 = (0.5f + _e618);
let _e625 = (*q_4);
param_61 = _e625;
param_62 = 12f;
param_63 = 60f;
let _e626 = pgBrush_f((&param_61), (&param_62), (&param_63));
param_64 = (((0.16f + (0.1f * _e531)) + ((0.3f * _e619) * _e619)) + (0.2f * (_e626 - 0.5f)));
param_65 = mix(vec3<f32>(0.16f, 0.42f, 0.62f), vec3<f32>(0.5f, 0.85f, 0.85f), vec3(_e619));
let _e632 = pgPaint_f((&param_64), (&param_65));
let _e633 = pgShade;
let _e634 = (*lit_2);
let _e637 = (*under);
param_66 = vec2<f32>((_e563 * 60f), _e531);
let _e644 = noise_f((&param_66));
let _e648 = (*size);
param_67 = 0.3f;
param_68 = 0.05f;
param_69 = (((_e608 * 7f) - (0.35f * _e644)) - (0.25f * abs(sin(((_e563 * 8.4f) / _e648)))));
let _e654 = pgDn_f((&param_67), (&param_68), (&param_69));
param_70 = 0.95f;
param_71 = vec3<f32>(1f, 0.95f, 0.85f);
let _e655 = pgPaint_f((&param_70), (&param_71));
let _e656 = pgShade;
let _e657 = (*lit_2);
let _e663 = (*d_2);
(*d_2) = mix(_e663, (((_e589 - _e603) * _e605) * 0.45f), _e545);
phi_7454_ = mix(((_e632 * (_e633 + _e634)) + ((_e637 * (_e618 + 1.1f)) * 0.8f)), (_e655 * (_e656 + (_e657 * 1.2f))), vec3(_e654));
}
let _e666 = phi_7454_;
let _e669 = given.uOwn[7i];
let _e671 = max(-(_e669), 0f);
let _e672 = max(_e669, 0f);
let _e673 = (_e671 + _e672);
phi_7453_ = _e666;
if (_e673 > 0f) {
let _e675 = (*size);
let _e677 = (_e675 * mix(0.62f, 0.78f, _e671));
let _e679 = (*q_4)[0u];
let _e681 = given.uPad;
let _e684 = given.uTime;
let _e688 = ((_e684 * 0.003f) * (1f - (0.2f * _e531)));
let _e689 = (_e677 * 64f);
let _e699 = (((_e679 + (_e541 * ((0.03f * _e681) - (_e688 - (floor((_e688 / _e689)) * _e689))))) + (_e531 * 0.37f)) + 9f);
phi_7455_ = _e666;
phi_7452_ = 1f;
phi_7451_ = -1i;
loop {
let _e703 = phi_7455_;
let _e705 = phi_7452_;
let _e707 = phi_7451_;
local_6 = _e705;
local_9 = _e703;
if (_e707 <= 1i) {
let _e710 = (floor((_e699 / _e677)) + f32(_e707));
let _e714 = (_e710 - (floor((_e710 / 64f)) * 64f));
param_72 = vec2<f32>(_e714, (_e531 + 5f));
let _e717 = hash21_f((&param_72));
let _e720 = ((_e714 * 5f) + (_e531 * 3f));
let _e728 = given.uBands[i32((_e720 - (floor((_e720 / 16f)) * 16f)))];
let _e729 = (*size);
let _e730 = (0.8f * _e717);
let _e735 = given.uEnergy;
let _e738 = ((_e729 * (0.8f + _e730)) * (1f + ((0.15f * _e728) * _e735)));
let _e746 = (*q_4)[1u];
let _e747 = vec2<f32>((_e699 - (((_e710 + 0.5f) + (0.3f * (_e717 - 0.5f))) * _e677)), _e746);
o_1 = _e747;
let _e748 = (_e672 > 0f);
if _e748 {
let _e749 = (_e738 * 1.25f);
let _e751 = o_1[1u];
let _e753 = clamp((_e751 / _e749), 0f, 1f);
let _e756 = o_1[0u];
let _e757 = (*size);
let _e766 = fract(((_e753 * 6f) + (0.35f * abs((fract((((_e756 / _e757) * 8f) + _e717)) - 0.5f)))));
let _e767 = (*size);
let _e775 = o_1[0u];
let _e778 = o_1[1u];
param_73 = 0.75f;
param_74 = 0.1f;
param_75 = _e766;
let _e784 = pgDn_f((&param_73), (&param_74), (&param_75));
let _e786 = o_1[0u];
let _e787 = (*size);
param_76 = (_e747 + vec2(_e717));
param_77 = 90f;
param_78 = 30f;
let _e794 = pgBrush_f((&param_76), (&param_77), (&param_78));
phi_7466_ = 0f;
phi_7461_ = ((((0.26f + (0.1f * _e531)) + ((0.35f * _e784) * (0.6f - (_e786 / _e787)))) + (0.25f * (_e794 - 0.5f))) - (0.3f * smoothstep(0.75f, 1f, _e766)));
phi_7456_ = (max((abs(_e775) - (((_e767 * 0.44f) * (1f - _e753)) * (0.62f + (0.45f * (1f - _e766))))), (_e778 - _e749)) * 0.8f);
} else {
let _e801 = (*size);
let _e806 = (_e801 * (0.28f + (0.14f * fract((_e717 * 7f)))));
let _e807 = (_e738 * 0.6f);
let _e809 = o_1[0u];
let _e817 = (_e807 + ((_e806 - abs(_e809)) * (0.7f + (0.8f * fract((_e717 * 17f))))));
let _e818 = o_1[0u];
let _e822 = o_1[1u];
let _e826 = o_1[0u];
let _e829 = o_1[1u];
let _e830 = (*size);
let _e833 = vec2<f32>(((_e826 / _e806) * 1.5f), ((_e829 / _e830) * 4.2f));
gf = (fract(_e833) - vec2<f32>(0.5f, 0.5f));
param_79 = ((floor(_e833) + vec2(_e714)) + vec2(_e531));
let _e841 = hash21_f((&param_79));
let _e845 = given.uKeys;
let _e849 = o_1[1u];
let _e850 = (*size);
let _e855 = (*size);
let _e857 = o_1[1u];
let _e861 = gf[0u];
let _e865 = gf[1u];
param_80 = max((abs(_e861) - 0.24f), (abs(_e865) - 0.3f));
param_81 = 0.06f;
let _e869 = pgIn_ff((&param_80), (&param_81));
let _e871 = o_1[1u];
let _e872 = (*size);
let _e878 = o_1[0u];
let _e886 = o_1[1u];
let _e888 = (*size);
param_82 = _e747;
param_83 = 60f;
param_84 = 20f;
let _e896 = pgBrush_f((&param_82), (&param_83), (&param_84));
phi_7466_ = (((step(_e841, ((0.3f + (0.5f * _e728)) + (0.3f * _e845))) * step((_e849 + (0.07f * _e850)), _e807)) * step((0.06f * _e855), _e857)) * _e869);
phi_7461_ = (mix((((0.3f + (0.07f * _e531)) - (0.1f * (_e878 / _e806))) + (0.25f * _e717)), ((0.2f + (0.1f * _e531)) + (0.18f * step(0.5f, fract((((_e817 - _e886) / _e888) * 14f))))), step(_e807, (_e871 - (0.01f * _e872)))) + (0.2f * (_e896 - 0.5f)));
phi_7456_ = (max((abs(_e818) - _e806), (_e822 - _e817)) * 0.8f);
}
let _e901 = phi_7466_;
let _e903 = phi_7461_;
let _e905 = phi_7456_;
let _e906 = (_e905 < _e705);
phi_5305_ = _e906;
if _e906 {
phi_5305_ = ((_e905 < 0f) || (_e705 > 0f));
}
let _e911 = phi_5305_;
phi_7474_ = _e703;
phi_7471_ = _e705;
if _e911 {
if _e748 {
phi_7462_ = vec3<f32>(0.32f, 0.52f, 0.36f);
} else {
phi_7462_ = mix(vec3<f32>(1f, 0.6f, 0.4f), vec3<f32>(0.6f, 0.65f, 0.8f), vec3(_e717));
}
let _e915 = phi_7462_;
param_85 = _e903;
param_86 = _e915;
let _e916 = pgPaint_f((&param_85), (&param_86));
let _e917 = pgShade;
let _e919 = (*lit_2);
let _e922 = (*under);
let _e926 = (*lit_2);
param_87 = 0.008f;
param_88 = 0f;
param_89 = -(_e905);
let _e929 = pgDn_f((&param_87), (&param_88), (&param_89));
let _e932 = given.uKeys;
let _e940 = given.uHits;
phi_7474_ = mix((((_e916 * ((_e917 * 1.3f) + _e919)) + ((_e922 * 0.5f) * _e903)) + (((_e926 * vec3<f32>(1f, 0.7f, 0.4f)) * _e929) * (0.3f + _e932))), (vec3<f32>(1f, 0.62f, 0.2f) * (((0.6f + _e730) + (0.6f * _e728)) + (_e940 * step(0.5f, fract((_e717 * 31f)))))), vec3(_e901));
phi_7471_ = _e905;
}
let _e950 = phi_7474_;
let _e952 = phi_7471_;
local_7 = _e950;
local_8 = _e952;
continue;
} else {
break;
}
continuing {
let _e963 = local_7;
phi_7455_ = _e963;
let _e966 = local_8;
phi_7452_ = _e966;
phi_7451_ = (_e707 + 1i);
}
}
let _e954 = (*d_2);
let _e956 = local_6;
(*d_2) = mix(_e954, _e956, _e673);
let _e978 = local_9;
phi_7453_ = _e978;
}
let _e959 = phi_7453_;
return _e959;
}
fn pgCloud_f(q_5: ptr<function, vec2<f32>>, size_1: ptr<function, f32>, seed: ptr<function, f32>, d_3: ptr<function, f32>) {
var t_1: vec3<f32>;
var phi_4536_: bool;
var phi_7446_: f32;
var phi_7445_: i32;
var local_10: f32;
var local_11: f32;
let _e498 = pgForm;
let _e500 = (*size_1);
let _e502 = (*q_5);
(*q_5) = (_e502 / (_e498.xy * _e500));
let _e505 = (*q_5)[0u];
let _e507 = (abs(_e505) > 1.35f);
phi_4536_ = _e507;
if !(_e507) {
let _e510 = (*q_5)[1u];
let _e512 = pgForm[2u];
phi_4536_ = (_e510 > (1.35f * _e512));
}
let _e516 = phi_4536_;
if _e516 {
return;
}
phi_7446_ = 9f;
phi_7445_ = 0i;
loop {
let _e518 = phi_7446_;
let _e520 = phi_7445_;
local_10 = _e518;
if (_e520 < 8i) {
let _e523 = table_0[_e520];
t_1 = _e523;
let _e524 = (*seed);
let _e529 = fract(((_e524 * 0.37f) + (f32(_e520) * 0.618f)));
let _e530 = (*q_5);
let _e532 = t_1[0u];
let _e537 = t_1[1u];
let _e539 = pgForm[2u];
let _e544 = t_1[2u];
let _e549 = ((_e530 - vec2<f32>((_e532 + (0.14f * (_e529 - 0.5f))), (_e537 * _e539))) / vec2((_e544 * (0.8f + (0.45f * _e529)))));
let _e550 = dot(_e549, _e549);
if (_e550 < 1f) {
pgPuff = _e549;
}
local_11 = min(_e518, _e550);
continue;
} else {
break;
}
continuing {
let _e566 = local_11;
phi_7446_ = _e566;
phi_7445_ = (_e520 + 1i);
}
}
let _e554 = (*d_3);
let _e556 = local_10;
let _e560 = (*size_1);
(*d_3) = min(_e554, (((sqrt(_e556) - 1f) * 0.35f) * _e560));
return;
}
fn pgRow_f(i_1: ptr<function, i32>, q_6: ptr<function, vec2<f32>>, size_2: ptr<function, f32>) -> f32 {
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var phi_7450_: f32;
var phi_7449_: i32;
var local_12: f32;
var local_13: f32;
let _e500 = (*i_1);
let _e501 = f32(_e500);
let _e502 = (*size_2);
let _e503 = (_e502 * 2.1f);
let _e504 = (*i_1);
let _e515 = (*q_6)[0u];
let _e517 = given.uPad;
let _e520 = given.uTime;
let _e526 = (_e520 * (0.004f + (0.007f * fract(((_e501 * 0.618f) + 0.9f)))));
let _e527 = (_e502 * 134.4f);
let _e537 = (((_e515 + (select(-1f, 1f, ((_e504 - (i32(floor((f32(_e504) / f32(2i)))) * 2i)) == 0i)) * ((0.06f * _e517) - (_e526 - (floor((_e526 / _e527)) * _e527))))) + (_e501 * 0.37f)) + 9f);
phi_7450_ = 1f;
phi_7449_ = -1i;
loop {
let _e541 = phi_7450_;
let _e543 = phi_7449_;
local_12 = _e541;
if (_e543 <= 1i) {
let _e546 = (floor((_e537 / _e503)) + f32(_e543));
let _e550 = (_e546 - (floor((_e546 / 64f)) * 64f));
param_90 = vec2<f32>(_e550, (_e501 + 2f));
let _e553 = hash21_f((&param_90));
let _e555 = given.uEnergy;
let _e560 = ((_e550 * 5f) + (_e501 * 3f));
let _e568 = given.uBands[i32((_e560 - (floor((_e560 / 16f)) * 16f)))];
let _e582 = (*q_6)[1u];
let _e586 = (*size_2);
param_91 = vec2<f32>((_e537 - (((_e546 + 0.3f) + (0.4f * _e553)) * _e503)), (_e582 / (1f + (((0.15f + (0.4f * _e555)) * _e568) + (0.02f * sin(((_e520 * 0.21f) + (_e550 * 2f))))))));
param_92 = (_e586 * (0.75f + (0.5f * _e553)));
param_93 = ((_e550 * 1.7f) + (_e501 * 13f));
param_94 = _e541;
pgCloud_f((&param_91), (&param_92), (&param_93), (&param_94));
let _e593 = param_94;
local_13 = _e593;
continue;
} else {
break;
}
continuing {
let _e599 = local_13;
phi_7450_ = _e599;
phi_7449_ = (_e543 + 1i);
}
}
let _e596 = local_12;
return _e596;
}
fn pgFoil_f(p_5: ptr<function, vec2<f32>>, y: ptr<function, f32>) -> vec2<f32> {
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
let _e500 = (*p_5)[0u];
let _e501 = (_e500 * 62f);
let _e502 = floor(_e501);
param_95 = (_e502 + 4f);
let _e504 = hash11_f((&param_95));
let _e507 = given.uOwn[5i];
let _e510 = max(_e507, 0f);
let _e511 = (*p_5)[0u];
let _e512 = pgFit;
param_96 = (abs(((_e511 / _e512) - 0.32f)) - 0.2f);
param_97 = 0.04f;
let _e517 = pgIn_ff((&param_96), (&param_97));
param_98 = (_e502 + 9f);
let _e523 = hash11_f((&param_98));
let _e528 = (0.4f * _e504);
let _e532 = (*p_5)[1u];
let _e535 = (*p_5)[1u];
let _e536 = (*y);
let _e539 = ((clamp((3f * (((_e517 * (1f - max(-(_e507), 0f))) + (1.2f * _e510)) - (0.75f * _e523))), 0f, 1f) * step(((_e528 * _e504) - 0.2f), _e532)) * step(_e535, mix(_e536, 0.6f, _e510)));
if (_e539 <= 0f) {
return vec2<f32>(0f, 0f);
}
let _e541 = (*p_5)[1u];
let _e548 = given.uTime;
let _e554 = (((_e541 * (14f + (22f * _e504))) + (_e504 * 40f)) + (1.5f * sin(((_e548 * 0.35f) + (_e504 * 9f)))));
let _e569 = given.uTexture;
param_99 = (((abs((((_e501 - _e502) - 0.3f) - _e528)) * 0.016129032f) - 0.0007f) - (0.0034f * abs(cos(_e554))));
let _e581 = pgIn_f((&param_99));
return vec2<f32>(((0.1f + (0.25f * abs(sin(_e554)))) + (pow((0.5f + (0.5f * sin(((_e554 * 2f) + 1f)))), 7f) * (0.6f + (1.8f * _e569)))), (_e539 * _e581));
}
fn pgCotton_f(q_7: ptr<function, vec2<f32>>, d_4: ptr<function, f32>, body: ptr<function, f32>, lit_3: ptr<function, vec3<f32>>, under_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
let _e505 = (*q_7);
let _e506 = pgPuff;
param_100 = (_e505 + (_e506 * 0.03f));
param_101 = 70f;
param_102 = 130f;
let _e509 = pgBrush_f((&param_100), (&param_101), (&param_102));
let _e510 = (_e509 - 0.5f);
let _e511 = pgPuff;
let _e514 = pgPuff;
let _e518 = (smoothstep(0.2f, 1f, length(_e511)) * clamp((0.25f + dot(_e514, vec2<f32>(-0.45f, 0.85f))), 0f, 1f));
let _e519 = (*body);
let _e521 = pgPuff[1u];
let _e528 = (((_e519 + (0.16f * _e521)) + ((0.6f * _e518) * _e518)) + (0.2f * _e510));
param_103 = _e528;
param_104 = mix(vec3<f32>(0.4f, 0.42f, 0.85f), vec3<f32>(1f, 0.76f, 0.52f), vec3(smoothstep(0.25f, 0.8f, _e528)));
let _e532 = pgPaint_f((&param_103), (&param_104));
let _e533 = pgShade;
let _e534 = (*lit_3);
let _e537 = (*lit_3);
let _e539 = (*d_4);
param_105 = 0.012f;
param_106 = 0f;
param_107 = -(_e539);
let _e541 = pgDn_f((&param_105), (&param_106), (&param_107));
let _e544 = given.uKeys;
let _e549 = (*under_1);
let _e550 = pgPuff[1u];
return (((_e532 * (_e533 + _e534)) + (((_e537 * vec3<f32>(1f, 0.66f, 0.28f)) * _e541) * (0.4f + (1.5f * _e544)))) + ((_e549 * clamp((0.6f - (0.6f * _e550)), 0f, 1f)) * (0.7f + (0.8f * _e510))));
}
fn pgBy_f(low: ptr<function, f32>, mid: ptr<function, f32>, high: ptr<function, f32>, q_8: ptr<function, f32>) -> f32 {
var phi_7365_: f32;
let _e496 = (*q_8);
if (_e496 < 0f) {
let _e498 = (*mid);
let _e499 = (*low);
let _e500 = (*q_8);
phi_7365_ = mix(_e498, _e499, -(_e500));
} else {
let _e503 = (*mid);
let _e504 = (*high);
let _e505 = (*q_8);
phi_7365_ = mix(_e503, _e504, _e505);
}
let _e508 = phi_7365_;
return _e508;
}
fn pgRails_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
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
var q_9: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: i32;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var fo: vec2<f32>;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: i32;
var param_140: i32;
var param_141: i32;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: i32;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: vec2<f32>;
var param_171: vec3<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var param_175: vec3<f32>;
var param_176: f32;
var param_177: vec3<f32>;
var param_178: vec2<f32>;
var param_179: vec3<f32>;
var phi_7489_: vec3<f32>;
var phi_7488_: vec3<f32>;
var phi_7484_: f32;
var phi_7482_: f32;
var phi_7481_: i32;
var phi_7510_: vec3<f32>;
var phi_7498_: f32;
var phi_7492_: f32;
var phi_7493_: f32;
var phi_7494_: f32;
var phi_7495_: f32;
var phi_6379_: bool;
var phi_7520_: f32;
var phi_7528_: vec3<f32>;
var phi_7522_: f32;
var phi_7523_: f32;
var phi_7529_: vec3<f32>;
var phi_7555_: vec3<f32>;
var phi_7552_: f32;
var phi_7556_: vec3<f32>;
var phi_7553_: f32;
var phi_7554_: vec3<f32>;
var phi_7551_: f32;
var phi_7541_: f32;
var local_14: bool;
var local_15: f32;
var phi_7486_: vec3<f32>;
var local_16: f32;
var local_17: vec3<f32>;
var phi_7490_: vec3<f32>;
var local_18: vec3<f32>;
var local_19: f32;
var local_20: f32;
var local_21: vec3<f32>;
let _e568 = (*p_6)[0u];
param_108 = 1.35f;
param_109 = 0.6f;
param_110 = 0.12f;
let _e571 = given.uOwn[3i];
param_111 = _e571;
let _e572 = pgBy_f((&param_108), (&param_109), (&param_110), (&param_111));
let _e573 = pgFit;
let _e575 = (_e568 - (_e572 * _e573));
param_112 = 1.5f;
param_113 = 1f;
param_114 = 0.65f;
let _e578 = given.uOwn[1i];
param_115 = _e578;
let _e579 = pgBy_f((&param_112), (&param_113), (&param_114), (&param_115));
let _e580 = (*p_6);
let _e582 = given.uLoop;
let _e583 = (6.2831855f * _e582);
let _e589 = given.uOwn[6i];
let _e590 = max(_e589, 0f);
let _e595 = given.uOwn[7i];
let _e596 = max(_e595, 0f);
let _e599 = pgFit;
let _e609 = (_e580 - vec2<f32>(((((-0.3f + (0.16f * sin(_e583))) + (0.5f * _e590)) + (0.32f * _e596)) * _e599), (((0.18f + (0.06f * cos(_e583))) - (0.06f * _e590)) - (0.07f * _e596))));
let _e610 = pgLime;
let _e618 = given.uEnergy;
let _e622 = given.uDrone;
let _e626 = given.uLevel;
let _e629 = ((_e610 * (0.16f + (0.95f * exp((-2.6f * dot(_e609, _e609)))))) * ((0.95f + ((0.25f + (0.6f * _e618)) * _e622)) + (0.25f * _e626)));
pgPuff = vec2<f32>(0f, 0f);
param_116 = 1.5f;
param_117 = 1f;
param_118 = 0.94f;
let _e632 = given.uOwn[2i];
param_119 = _e632;
let _e633 = pgBy_f((&param_116), (&param_117), (&param_118), (&param_119));
param_120 = 0.5f;
param_121 = 0.85f;
param_122 = 0.9f;
param_123 = _e632;
let _e634 = pgBy_f((&param_120), (&param_121), (&param_122), (&param_123));
pgForm = vec3<f32>(_e633, _e634, (1f + (0.28f * max(_e632, 0f))));
let _e639 = (*p_6);
let _e640 = pgFit;
let _e643 = given.uTime;
let _e653 = given.uPhrase;
let _e658 = max(-(_e595), 0f);
let _e664 = (_e639 - vec2<f32>(((0.32f * _e640) + (0.012f * sin((0.13f * _e643)))), (((0.27f + (0.006f * sin((0.21f * _e643)))) - (0.04f * _e653)) + (0.6f * min(((_e590 + _e596) + _e658), 1f)))));
q_9 = _e664;
param_124 = _e664;
param_125 = 0.24f;
param_126 = 5f;
param_127 = 1f;
pgCloud_f((&param_124), (&param_125), (&param_126), (&param_127));
let _e665 = param_127;
let _e666 = (*p_6);
param_128 = (_e666 * 80f);
let _e668 = noise_f((&param_128));
param_129 = (_e665 + (0.012f * (_e668 - 0.5f)));
param_130 = 0.003f;
let _e672 = pgIn_ff((&param_129), (&param_130));
let _e674 = q_9[1u];
let _e676 = (_e672 * step(0f, _e674));
let _e677 = q_9[1u];
phi_7489_ = vec3<f32>(0f, 0f, 0f);
if (_e676 > 0f) {
let _e683 = pgLime;
param_131 = 3i;
let _e685 = pgInk_f((&param_131));
let _e688 = (*p_6);
param_132 = _e688;
param_133 = _e665;
param_134 = 0.34f;
param_135 = (_e683 * 0.45f);
param_136 = ((_e685 * _e653) * 0.5f);
let _e689 = pgCotton_f((&param_132), (&param_133), (&param_134), (&param_135), (&param_136));
phi_7489_ = (_e689 * _e676);
}
let _e692 = phi_7489_;
phi_7488_ = _e692;
phi_7484_ = 1f;
phi_7482_ = (1f - _e676);
phi_7481_ = 0i;
loop {
let _e694 = phi_7488_;
let _e696 = phi_7484_;
let _e698 = phi_7482_;
let _e700 = phi_7481_;
local_15 = _e696;
local_16 = _e698;
local_17 = _e694;
local_21 = _e694;
let _e702 = (_e698 > 0.03f);
local_14 = _e702;
if ((_e700 < 5i) && _e702) {
phi_7510_ = _e694;
phi_7498_ = _e698;
if (_e700 == 3i) {
let _e706 = (*p_6)[1u];
let _e707 = q_9[1u];
let _e709 = (*p_6);
param_137 = _e709;
param_138 = (_e706 - _e707);
let _e710 = pgFoil_f((&param_137), (&param_138));
fo = _e710;
let _e712 = fo[1u];
let _e713 = (_e712 * _e698);
let _e715 = fo[0u];
param_139 = 2i;
let _e719 = pgInk_f((&param_139));
let _e722 = given.uTexture;
phi_7510_ = (_e694 + ((((_e629 + vec3<f32>(0.2f, 0.2f, 0.2f)) * (_e713 * _e715)) * mix(vec3<f32>(1f, 1f, 1f), (_e719 + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.5f * _e722)))) * 1.5f));
phi_7498_ = (_e698 - _e713);
}
let _e731 = phi_7510_;
let _e733 = phi_7498_;
let _e734 = f32(_e700);
let _e735 = (_e734 * 0.25f);
let _e741 = (((0.31f - (0.066f * _e734)) + ((0.0034f * _e734) * _e734)) * _e579);
let _e743 = (*p_6)[1u];
let _e749 = (((_e743 + 0.465f) - (0.125f * _e734)) + ((0.006f * _e734) * _e734));
let _e750 = (_e700 + 4i);
let _e757 = (_e750 - (i32(floor((f32(_e750) / f32(5i)))) * 5i));
param_140 = _e757;
let _e758 = pgInk_f((&param_140));
if (_e757 == 0i) {
phi_7495_ = _e622;
} else {
if (_e757 == 1i) {
let _e765 = given.uPad;
phi_7494_ = _e765;
} else {
if (_e757 == 2i) {
let _e768 = given.uTexture;
phi_7493_ = _e768;
} else {
if (_e757 == 3i) {
phi_7492_ = _e653;
} else {
let _e771 = given.uHits;
phi_7492_ = _e771;
}
let _e773 = phi_7492_;
phi_7493_ = _e773;
}
let _e775 = phi_7493_;
phi_7494_ = _e775;
}
let _e777 = phi_7494_;
phi_7495_ = _e777;
}
let _e779 = phi_7495_;
let _e780 = ((_e758 * (0.1f + (0.8f * _e618))) * _e779);
pgPuff = vec2<f32>(0f, 0f);
let _e783 = min(((_e590 + _e658) + _e596), 1f);
let _e784 = (_e749 > 0f);
phi_6379_ = _e784;
if _e784 {
let _e786 = pgForm[1u];
let _e789 = pgForm[2u];
phi_6379_ = (_e749 < (_e741 * max(((1.9f * _e786) * _e789), (2.5f * _e783))));
}
let _e796 = phi_6379_;
if _e796 {
let _e797 = (_e783 < 1f);
phi_7520_ = 1f;
if _e797 {
let _e798 = (*p_6)[0u];
param_141 = _e700;
param_142 = vec2<f32>(_e798, _e749);
param_143 = _e741;
let _e800 = pgRow_f((&param_141), (&param_142), (&param_143));
phi_7520_ = _e800;
}
let _e802 = phi_7520_;
phi_7528_ = vec3<f32>(0f, 0f, 0f);
phi_7522_ = _e802;
if (_e783 > 0f) {
let _e804 = (*p_6)[0u];
param_144 = _e700;
param_145 = vec2<f32>(_e804, _e749);
param_146 = _e741;
param_147 = _e802;
param_148 = (_e629 * mix(0.5f, 1f, _e735));
param_149 = _e780;
let _e808 = pgCut_f((&param_144), (&param_145), (&param_146), (&param_147), (&param_148), (&param_149));
let _e809 = param_147;
phi_7528_ = _e808;
phi_7522_ = _e809;
}
let _e811 = phi_7528_;
let _e813 = phi_7522_;
phi_7523_ = _e813;
if (abs((_e813 + 0.006f)) < ((0.1f * _e741) + 0.006f)) {
let _e820 = (14f / _e741);
let _e821 = (*p_6);
param_150 = _e821;
param_151 = _e820;
param_152 = _e820;
let _e822 = pgBrush_f((&param_150), (&param_151), (&param_152));
phi_7523_ = (_e813 + ((_e741 * 0.09f) * (_e822 - 0.5f)));
}
let _e827 = phi_7523_;
let _e828 = mix(_e827, _e813, _e783);
let _e829 = pgPx;
param_153 = _e828;
param_154 = (_e829 + (_e741 * 0.006f));
let _e832 = pgIn_ff((&param_153), (&param_154));
let _e833 = (_e733 * _e832);
phi_7555_ = _e731;
phi_7552_ = _e733;
if (_e833 > 0f) {
if _e797 {
let _e841 = (*p_6);
param_155 = _e841;
param_156 = _e828;
param_157 = (mix(0.16f, 0.6f, _e735) + ((0.2f * _e749) / _e741));
param_158 = (_e629 * mix(0.5f, 1f, _e735));
param_159 = _e780;
let _e842 = pgCotton_f((&param_155), (&param_156), (&param_157), (&param_158), (&param_159));
phi_7529_ = _e842;
} else {
phi_7529_ = _e811;
}
let _e844 = phi_7529_;
phi_7555_ = (_e731 + ((mix(_e844, _e811, vec3(_e783)) * _e833) * (0.3f + (0.7f * _e696))));
phi_7552_ = (_e733 - _e833);
}
let _e854 = phi_7555_;
let _e856 = phi_7552_;
phi_7554_ = _e854;
phi_7551_ = _e856;
phi_7541_ = _e828;
} else {
phi_7556_ = _e731;
phi_7553_ = _e733;
if (_e749 <= 0f) {
let _e859 = (0.01f - (_e734 * 0.0015f));
let _e862 = (*p_6);
param_160 = (_e862 + vec2(_e735));
param_161 = 7f;
param_162 = 60f;
let _e865 = pgBrush_f((&param_160), (&param_161), (&param_162));
param_163 = ((0.34f + (_e734 * 0.075f)) + (0.3f * (_e865 - 0.5f)));
param_164 = vec3<f32>(0.34f, 0.44f, 0.85f);
let _e869 = pgPaint_f((&param_163), (&param_164));
let _e870 = pgShade;
let _e874 = -(_e749);
let _e875 = (_e874 - _e859);
let _e878 = (*p_6);
param_165 = _e878.yx;
let _e880 = pgWood_f((&param_165));
let _e881 = pgShade;
param_166 = (_e859 * 0.5f);
param_167 = 0f;
param_168 = _e874;
let _e885 = pgDn_f((&param_166), (&param_167), (&param_168));
param_169 = _e875;
let _e889 = pgIn_f((&param_169));
phi_7556_ = (_e731 + ((mix(((_e869 * (_e870 + (_e629 * 0.7f))) * smoothstep(-0.02f, 0.03f, _e875)), ((_e880 * (_e881 + _e629)) * (0.35f + (1.1f * _e885))), vec3(_e889)) * _e733) * (0.3f + (0.7f * _e696))));
phi_7553_ = 0f;
}
let _e898 = phi_7556_;
let _e900 = phi_7553_;
phi_7554_ = _e898;
phi_7551_ = _e900;
phi_7541_ = 1f;
}
let _e902 = phi_7554_;
let _e904 = phi_7551_;
let _e906 = phi_7541_;
local_18 = _e902;
local_19 = ((0.3f + (0.7f * smoothstep(-0.02f, 0.2f, (_e906 / _e741)))) * (0.7f + (0.3f * smoothstep(0f, 0.07f, _e749))));
local_20 = _e904;
continue;
} else {
break;
}
continuing {
let _e958 = local_18;
phi_7488_ = _e958;
let _e961 = local_19;
phi_7484_ = _e961;
let _e964 = local_20;
phi_7482_ = _e964;
phi_7481_ = (_e700 + 1i);
}
}
let _e917 = local_14;
let _e992 = local_21;
phi_7490_ = _e992;
if _e917 {
let _e918 = (*p_6);
param_170 = _e918;
param_171 = _e629;
param_172 = _e609;
let _e919 = pgSky_f((&param_170), (&param_171), (&param_172));
let _e921 = local_15;
let _e927 = ((_e919 * (0.4f + (0.6f * _e921))) * (0.65f + (0.35f * smoothstep(-0.02f, 0.07f, max(_e665, -(_e677))))));
let _e928 = pgPx;
if (_e575 > -(_e928)) {
let _e931 = (*p_6);
param_173 = _e931;
param_174 = _e575;
param_175 = _e629;
let _e932 = pgWing_f((&param_173), (&param_174), (&param_175));
param_176 = -(_e575);
let _e934 = pgIn_f((&param_176));
phi_7486_ = mix(_e927, _e932, vec3(_e934));
} else {
phi_7486_ = _e927;
}
let _e938 = phi_7486_;
let _e940 = local_16;
let _e943 = local_17;
phi_7490_ = (_e943 + (_e938 * _e940));
}
let _e946 = phi_7490_;
let _e947 = (*p_6);
let _e948 = pgFit;
let _e952 = pgShade;
param_177 = _e946;
param_178 = (_e947 - vec2<f32>((-0.12f * _e948), -0.3f));
param_179 = (_e629 + _e952);
pgSmoke_f((&param_177), (&param_178), (&param_179));
let _e954 = param_177;
return _e954;
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_180: vec2<f32>;
var param_181: vec2<f32>;
let _e495 = (*p_7);
param_180 = _e495;
let _e496 = hash21_f((&param_180));
let _e497 = (*p_7);
param_181 = ((_e497 + vec2(_e496)) + vec2<f32>(17.3f, 17.3f));
let _e501 = hash21_f((&param_181));
return vec2<f32>(_e496, _e501);
}
fn pgBubbles_f(col_1: ptr<function, vec3<f32>>, p_8: ptr<function, vec2<f32>>) {
var sc: vec2<f32>;
var id: vec2<f32>;
var h_1: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: i32;
var param_191: f32;
sc = vec2<f32>(12f, 6f);
let _e507 = (*p_8);
let _e510 = given.uTime;
let _e511 = (_e510 * 0.2f);
let _e517 = ((_e507 * vec2<f32>(12f, 6f)) - vec2<f32>(0f, (_e511 - (floor((_e511 / 256f)) * 256f))));
let _e518 = floor(_e517);
id = _e518;
let _e520 = id[0u];
let _e522 = id[1u];
let _e527 = vec2<f32>(_e520, (_e522 - (floor((_e522 / 256f)) * 256f)));
param_182 = _e527;
let _e528 = hash22_f((&param_182));
h_1 = _e528;
let _e530 = given.uTexture;
let _e531 = (0.6f * _e530);
param_183 = (_e527 + vec2<f32>(5.5f, 5.5f));
let _e535 = hash21_f((&param_183));
param_184 = (_e531 + 0.25f);
param_185 = (0.15f + _e531);
param_186 = _e535;
let _e536 = pgDn_f((&param_184), (&param_185), (&param_186));
let _e538 = h_1[1u];
let _e540 = h_1[1u];
let _e542 = h_1[1u];
let _e547 = sc[0u];
let _e548 = ((_e536 * (0.07f + (((0.24f * _e538) * _e540) * _e542))) / _e547);
if (_e536 <= 0f) {
return;
}
let _e557 = (((((_e517 - _e518) - vec2<f32>(0.5f, 0.5f)) + ((_e528 - vec2<f32>(0.5f, 0.5f)) * 0.4f)) * vec2<f32>(0.083333336f, 0.16666667f)) / vec2(_e548));
let _e558 = length(_e557);
param_187 = 0.35f;
param_188 = 0.1f;
param_189 = length((_e557 - vec2<f32>(-0.4f, 0.45f)));
let _e563 = pgDn_f((&param_187), (&param_188), (&param_189));
let _e566 = (*col_1);
let _e567 = (*col_1);
let _e569 = pgLime;
param_190 = 2i;
let _e572 = pgInk_f((&param_190));
param_191 = ((_e558 * _e548) - _e548);
let _e583 = pgIn_f((&param_191));
(*col_1) = mix(_e566, ((_e567 * 0.7f) + (((((_e569 * 0.3f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * mix(vec3<f32>(0.8f, 0.8f, 0.8f), (_e572 + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3<f32>(0.6f, 0.6f, 0.6f))) * ((0.5f * smoothstep(0.55f, 0.96f, _e558)) + (1.2f * _e563))) * (0.5f + (0.7f * _e530)))), vec3(_e583));
return;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e493 = (*a_1);
let _e494 = cos(_e493);
let _e495 = (*a_1);
let _e496 = sin(_e495);
return mat2x2<f32>(vec2<f32>(_e494, -(_e496)), vec2<f32>(_e496, _e494));
}
fn pgShoal_f(col_2: ptr<function, vec3<f32>>, p_9: ptr<function, vec2<f32>>, much: ptr<function, f32>) {
var o_2: vec2<f32>;
var param_192: f32;
var param_193: vec2<f32>;
var q_10: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: i32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var phi_7410_: i32;
let _e505 = (*p_9);
let _e506 = pgFit;
let _e509 = given.uPhrase;
o_2 = (_e505 - vec2<f32>((0.12f * _e506), (0.02f + (0.04f * _e509))));
let _e515 = o_2[1u];
o_2[1u] = (_e515 * 1.6129032f);
param_192 = 0.22f;
let _e517 = rot_f((&param_192));
let _e518 = o_2;
let _e519 = (_e517 * _e518);
o_2 = _e519;
let _e520 = length(_e519);
let _e522 = floor((_e520 * 14.285714f));
if ((_e522 < 1f) || (_e522 > 7f)) {
return;
}
phi_7410_ = 0i;
loop {
let _e527 = phi_7410_;
if (_e527 < 2i) {
let _e530 = (_e522 + f32(_e527));
let _e535 = ((_e530 * 0.07f) + (0.012f * sin((_e530 * 5f))));
let _e538 = floor(((_e535 * 26f) + 2f));
if ((_e530 < 2f) || (_e530 > 7f)) {
continue;
}
let _e542 = o_2[1u];
let _e544 = o_2[0u];
let _e549 = given.uTime;
let _e557 = (((_e549 * (0.016f + (0.004f * fract((_e530 * 0.618f))))) * 0.6f) + (_e530 * 0.37f));
let _e563 = (((atan2(_e542, (_e544 + 0.00001f)) * 0.15915494f) + (_e557 - (floor((_e557 / 1f)) * 1f))) * _e538);
let _e564 = floor(_e563);
param_193 = vec2<f32>((_e564 - (floor((_e564 / _e538)) * _e538)), _e530);
let _e570 = hash21_f((&param_193));
let _e571 = (*much);
let _e578 = given.uBands[i32((_e570 * 15f))];
if (_e570 > ((0.25f + (0.6f * _e571)) + (0.15f * _e578))) {
continue;
}
q_10 = (vec2<f32>(((((((_e563 - _e564) - 0.5f) - (0.3f * (_e570 - 0.5f))) * 6.2831855f) * _e535) / _e538), ((_e520 - _e535) - (0.02f * (fract((_e570 * 57f)) - 0.5f)))) / vec2((0.058f * (0.7f + (0.6f * fract((_e570 * 13f)))))));
let _e605 = q_10[0u];
let _e613 = q_10[0u];
let _e618 = q_10[1u];
q_10[1u] = (_e618 + ((0.12f * sin((((_e605 * 3f) - (_e549 * 2f)) + (_e570 * 40f)))) * clamp((0.4f - _e613), 0f, 1f)));
let _e620 = pgPx;
let _e622 = q_10[1u];
let _e624 = q_10[0u];
let _e629 = q_10[0u];
let _e635 = q_10[1u];
let _e637 = q_10[0u];
let _e641 = q_10[0u];
let _e645 = q_10[0u];
param_194 = min(max((abs(_e622) - ((0.27f * sqrt(clamp((_e624 + 0.75f), 0f, 1f))) * sqrt(clamp((1f - _e629), 0f, 1f)))), (abs((_e645 - 0.1f)) - 0.86f)), max(((abs(_e635) + (0.75f * _e637)) + 0.35f), (-1.15f - _e641)));
param_195 = (_e620 * 17.24138f);
let _e651 = pgIn_ff((&param_194), (&param_195));
let _e652 = (*much);
let _e654 = q_10[1u];
let _e656 = o_2[1u];
let _e663 = o_2[1u];
let _e664 = o_2[0u];
param_196 = 3i;
let _e675 = pgInk_f((&param_196));
let _e682 = pgLime;
let _e686 = given.uHits;
let _e690 = pgShade;
let _e693 = q_10;
param_197 = 0.085f;
param_198 = 0.05f;
param_199 = length((_e693 - vec2<f32>(0.7f, 0.04f)));
let _e696 = pgDn_f((&param_197), (&param_198), (&param_199));
let _e699 = (*col_2);
(*col_2) = mix(_e699, (mix((mix(vec3<f32>(0.03f, 0.05f, 0.06f), mix(_e675, vec3<f32>(0.9f, 0.9f, 0.9f), vec3<f32>(0.6f, 0.6f, 0.6f)), vec3((clamp((0.5f - ((_e654 * 2.2f) * clamp(((_e656 + 0.3f) * 5f), -1f, 1f))), 0f, 1f) * (0.45f + (0.65f * (0.5f + (0.5f * sin((((atan2(_e663, (_e664 + 0.00001f)) * 2f) - (_e549 * 0.3f)) + (_e570 * 2f)))))))))) * ((_e682 * ((0.85f + (0.6f * _e509)) + (1.2f * _e686))) + _e690)), vec3<f32>(0.004f, 0.004f, 0.004f), vec3(_e696)) * (0.6f + (_e530 * 0.05714286f))), vec3((_e651 * _e652)));
continue;
} else {
break;
}
continuing {
phi_7410_ = (_e527 + 1i);
}
}
return;
}
fn pgLay_f(o_3: ptr<function, vec4<f32>>, c_9: ptr<function, vec3<f32>>, a_2: ptr<function, f32>) {
let _e495 = (*o_3);
let _e497 = (*c_9);
let _e498 = (*a_2);
let _e500 = mix(_e495.xyz, _e497, vec3(_e498));
(*o_3)[0u] = _e500.x;
(*o_3)[1u] = _e500.y;
(*o_3)[2u] = _e500.z;
let _e507 = (*a_2);
let _e509 = (*o_3)[3u];
let _e512 = (*o_3)[3u];
(*o_3)[3u] = (_e512 + (_e507 * (1f - _e509)));
return;
}
fn pgFan_f(o_4: ptr<function, vec4<f32>>, d_5: ptr<function, vec2<f32>>, dir: ptr<function, vec2<f32>>, spread: ptr<function, f32>, R: ptr<function, f32>, e: ptr<function, f32>) {
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: vec4<f32>;
var param_206: vec3<f32>;
var param_207: f32;
let _e506 = (*d_5);
let _e507 = length(_e506);
let _e508 = (*R);
let _e510 = (*e);
if (_e507 < ((_e508 * 1.05f) + (2f * _e510))) {
let _e514 = (*dir);
(*dir) = normalize(_e514);
let _e516 = (*d_5);
let _e517 = (*dir);
let _e520 = (*dir)[0u];
let _e522 = (*d_5)[1u];
let _e525 = (*dir)[1u];
let _e527 = (*d_5)[0u];
(*d_5) = vec2<f32>(dot(_e516, _e517), ((_e520 * _e522) - (_e525 * _e527)));
let _e531 = (*d_5)[0u];
let _e532 = max(_e531, 0.0001f);
let _e533 = (*d_5)[1u];
let _e536 = (*d_5)[1u];
let _e538 = (*d_5)[1u];
let _e542 = (*spread);
let _e543 = (((_e532 * _e533) / ((_e532 * _e532) + ((0.28f * _e536) * _e538))) / _e542);
let _e544 = (*e);
let _e548 = (*spread);
let _e549 = (((_e544 + 0.004f) / max(_e507, 0.03f)) / _e548);
let _e550 = (*R);
let _e555 = (_e507 / (_e550 * (1f - ((0.3f * _e543) * _e543))));
let _e559 = (0.5f + (0.5f * cos((_e543 * 46f))));
let _e560 = smoothstep(0f, 0.8f, _e555);
let _e561 = pgFlesh;
let _e562 = pgThin;
let _e572 = (*R);
let _e574 = (*e);
param_200 = ((_e555 - 1f) * _e572);
param_201 = (_e574 + 0.01f);
let _e576 = pgIn_ff((&param_200), (&param_201));
param_202 = (1f + _e549);
param_203 = (1f - _e549);
param_204 = abs(_e543);
let _e580 = pgDn_f((&param_202), (&param_203), (&param_204));
let _e582 = (*d_5)[1u];
let _e584 = (*d_5)[0u];
let _e593 = (*o_4);
param_205 = _e593;
param_206 = (mix(_e561, (_e562 * (0.7f + (0.5f * _e559))), vec3(_e560)) * (0.85f + (0.2f * _e543)));
param_207 = (((_e576 * _e580) * step(abs(_e582), (1.2f * _e584))) * (1f - (_e560 * (0.4f - (0.15f * _e559)))));
pgLay_f((&param_205), (&param_206), (&param_207));
let _e594 = param_205;
(*o_4) = _e594;
}
return;
}
fn pgFish_f(col_3: ptr<function, vec3<f32>>, p_10: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, size_3: ptr<function, f32>, go: ptr<function, vec3<f32>>, t_2: ptr<function, f32>, coat: ptr<function, f32>, soft: ptr<function, f32>) {
var q_11: vec2<f32>;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: i32;
var o_5: vec4<f32>;
var d_6: vec2<f32>;
var param_218: vec4<f32>;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: vec4<f32>;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec4<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: vec4<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var n_1: vec3<f32>;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var ey: vec2<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec4<f32>;
var param_270: vec3<f32>;
var param_271: f32;
var param_272: vec4<f32>;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec3<f32>;
var param_279: vec3<f32>;
var param_280: f32;
var phi_2550_: bool;
var phi_7408_: f32;
let _e578 = (*p_10);
let _e579 = (*at);
let _e581 = (*size_3);
let _e583 = ((_e578 - _e579) / vec2(_e581));
q_11 = _e583;
let _e587 = given.uOwn[2i];
if (dot(_e583, _e583) > select(2.1f, 2.8f, (_e587 > 0f))) {
return;
}
let _e591 = pgPx;
let _e592 = (*size_3);
let _e594 = (*soft);
let _e595 = ((_e591 / _e592) + _e594);
param_208 = 0.66f;
param_209 = 1f;
param_210 = 1.2f;
param_211 = _e587;
let _e596 = pgBy_f((&param_208), (&param_209), (&param_210), (&param_211));
param_212 = 0.65f;
param_213 = 1f;
param_214 = 1.4f;
param_215 = _e587;
let _e597 = pgBy_f((&param_212), (&param_213), (&param_214), (&param_215));
let _e599 = (*go)[1u];
let _e600 = cos(_e599);
let _e601 = (*t_2);
let _e603 = sin((_e601 * 1.3f));
let _e605 = (*go)[0u];
let _e607 = q_11[0u];
q_11[0u] = (_e607 * _e605);
let _e610 = (*go)[2u];
param_216 = -(_e610);
let _e612 = rot_f((&param_216));
let _e613 = q_11;
q_11 = (_e612 * _e613);
let _e615 = q_11[0u];
let _e616 = (_e615 > 0.65f);
phi_2550_ = _e616;
if !(_e616) {
let _e619 = q_11[1u];
phi_2550_ = (abs(_e619) > (0.72f * max(_e597, 1f)));
}
let _e625 = phi_2550_;
if _e625 {
return;
}
let _e626 = pgLime;
let _e628 = pgShade;
pgFlesh = (vec3<f32>(0.84f, 0.085f, 0.006f) * ((_e626 * 0.55f) + _e628));
let _e631 = pgLime;
param_217 = 3i;
let _e635 = pgInk_f((&param_217));
let _e638 = given.uPhrase;
pgThin = ((vec3<f32>(1f, 0.38000003f, 0.0736f) * ((_e631 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + _e635), vec3((0.6f * _e638))));
let _e643 = pgFlesh;
let _e647 = vec4<f32>(_e643.x, _e643.y, _e643.z, 0f);
o_5 = _e647;
let _e648 = q_11[0u];
let _e649 = (_e648 / _e600);
let _e651 = q_11[1u];
let _e652 = vec2<f32>(_e649, _e651);
let _e655 = (*go)[1u];
let _e662 = q_11[1u];
d_6 = vec2<f32>((((_e649 + 0.5f) * _e600) / mix(max(cos((_e655 + (0.75f * _e603))), 0.3f), 1f, 0.3f)), (_e662 - 0.015f));
let _e666 = d_6[0u];
let _e668 = max(-(_e666), 0f);
let _e671 = (*t_2);
let _e681 = d_6[1u];
d_6[1u] = (_e681 + (((0.1f * _e668) * sin(((_e668 * 5f) - (_e671 * 1.3f)))) + (((0.22f * _e597) * _e668) * _e668)));
param_218 = _e647;
let _e684 = d_6;
param_219 = _e684;
param_220 = vec2<f32>(-0.89f, 0.46f);
param_221 = 0.44f;
param_222 = (0.74f * _e597);
param_223 = _e595;
pgFan_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223));
let _e685 = param_218;
o_5 = _e685;
param_224 = _e685;
let _e690 = d_6;
param_225 = _e690;
param_226 = vec2<f32>(-0.94f, ((0.05f * _e603) - 0.35f));
param_227 = 0.5f;
param_228 = (0.8f * _e597);
param_229 = _e595;
pgFan_f((&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
let _e691 = param_224;
o_5 = _e691;
let _e693 = ((_e649 + 0.6f) * 0.8333333f);
let _e694 = clamp(_e693, 0f, 1f);
let _e697 = max(((2f * _e694) - 1f), 0f);
let _e698 = q_11[1u];
let _e703 = ((_e698 + 0.02f) - (0.03f * sin((_e694 * 3f))));
let _e715 = ((((0.07f + (0.26f * smoothstep(-0.02f, 0.62f, _e694))) * sqrt(max((1f - pow(_e697, 2.3f)), 0f))) * _e596) * select(1.12f, 1f, (_e703 > 0f)));
if (_e694 < 0.62f) {
phi_7408_ = ((4.2f * _e694) * (0.62f - _e694));
} else {
phi_7408_ = ((-1.1f * _e697) * _e697);
}
let _e723 = phi_7408_;
let _e728 = o_5;
param_230 = _e728;
param_231 = (_e652 - vec2<f32>(0.12f, (0.12f * _e596)));
param_232 = vec2<f32>(-0.76f, 0.64f);
param_233 = 0.75f;
param_234 = (0.48f * _e597);
param_235 = _e595;
pgFan_f((&param_230), (&param_231), (&param_232), (&param_233), (&param_234), (&param_235));
let _e729 = param_230;
o_5 = _e729;
let _e730 = (*t_2);
let _e732 = sin((_e730 * 0.9f));
param_236 = _e729;
param_237 = (_e652 - vec2<f32>(0.04f, (-0.25f * _e596)));
param_238 = vec2<f32>(-0.66f, ((_e732 * 0.126f) - 0.75f));
param_239 = 0.34f;
param_240 = (0.38f * _e597);
param_241 = _e595;
pgFan_f((&param_236), (&param_237), (&param_238), (&param_239), (&param_240), (&param_241));
let _e741 = param_236;
o_5 = _e741;
param_242 = ((abs(_e703) - _e715) * 0.8f);
param_243 = _e595;
let _e745 = pgIn_ff((&param_242), (&param_243));
let _e749 = ((_e745 * smoothstep(0f, 0.03f, _e693)) * step(_e693, 1f));
if (_e749 > 0f) {
let _e753 = clamp((_e703 / max(_e715, 0.001f)), -1f, 1f);
let _e756 = sqrt((1f - (_e753 * _e753)));
let _e762 = smoothstep(-0.06f, 0.06f, ((_e649 - 0.25f) + (((0.9f * _e753) * _e753) * _e715)));
let _e765 = ((asin(_e753) * 5f) + 20f);
let _e766 = floor(_e765);
let _e768 = ((_e765 - _e766) - 0.5f);
let _e779 = fract((((_e649 * 17f) + (0.5f * (_e766 - (floor((_e766 / 2f)) * 2f)))) + ((2f * _e768) * _e768)));
param_244 = 0.05f;
param_245 = 0.012f;
param_246 = _e595;
let _e780 = pgDn_f((&param_244), (&param_245), (&param_246));
let _e784 = ((_e780 * (1f - _e762)) * smoothstep(0f, 0.5f, _e756));
n_1 = normalize(vec3<f32>((-(_e723) + (((_e779 - 0.45f) * 0.5f) * _e784)), (_e753 + ((_e768 * 0.35f) * _e784)), ((_e756 * 1.6129032f) + 0.02f)));
let _e797 = (*go)[1u];
param_247 = _e797;
let _e798 = rot_f((&param_247));
let _e799 = n_1;
let _e801 = (_e798 * _e799.xz);
n_1[0u] = _e801.x;
n_1[2u] = _e801.y;
let _e806 = (*go)[0u];
let _e807 = n_1[0u];
n_1[0u] = (_e807 * _e806);
param_248 = 0.7f;
param_249 = -0.4f;
param_250 = _e753;
let _e809 = pgDn_f((&param_248), (&param_249), (&param_250));
param_251 = 0f;
param_252 = -0.9f;
param_253 = _e753;
let _e812 = pgDn_f((&param_251), (&param_252), (&param_253));
let _e816 = (*coat);
param_254 = vec2<f32>(((_e649 * 3.4f) + 9f), ((_e753 * 1.3f) + 4f));
let _e822 = noise_f((&param_254));
let _e835 = n_1;
let _e839 = clamp((0.12f + (0.88f * dot(_e835, vec3<f32>(-0.49264073f, 0.7488139f, 0.44337666f)))), 0f, 1f);
let _e844 = pgLime;
let _e848 = n_1[1u];
let _e854 = pgShade;
let _e855 = n_1[1u];
let _e860 = n_1[1u];
let _e866 = pgLime;
let _e869 = given.uTone;
let _e880 = q_11[1u];
let _e885 = (length((vec2<f32>((_e649 - 0.43f), (_e880 + 0.02f)) * vec2<f32>(0.9f, 0.75f))) - 0.19f);
param_255 = 0.45f;
param_256 = 0.33f;
param_257 = _e649;
let _e886 = pgDn_f((&param_255), (&param_256), (&param_257));
param_258 = 0.035f;
param_259 = 0f;
param_260 = _e885;
let _e888 = pgDn_f((&param_258), (&param_259), (&param_260));
param_261 = (abs(((_e703 + 0.05f) - (0.2f * (_e649 - 0.56f)))) - 0.004f);
param_262 = (_e595 + 0.004f);
let _e901 = pgIn_ff((&param_261), (&param_262));
let _e911 = ((_e652 - vec2<f32>(0.44f, (0.065f * _e596))) * vec2<f32>(_e600, 1f));
ey = _e911;
let _e912 = length(_e911);
let _e914 = ey[1u];
let _e920 = pgLime;
param_263 = (_e912 - 0.046f);
param_264 = _e595;
let _e923 = pgIn_ff((&param_263), (&param_264));
param_265 = (_e912 - 0.034f);
param_266 = (_e595 + 0.003f);
let _e928 = pgIn_ff((&param_265), (&param_266));
let _e931 = (*go)[0u];
param_267 = (length((_e911 - vec2<f32>((-0.011f * _e931), 0.015f))) - 0.009f);
param_268 = _e595;
let _e937 = pgIn_ff((&param_267), (&param_268));
let _e941 = o_5;
param_269 = _e941;
param_270 = (mix(mix((((((mix(mix(mix(vec3<f32>(0.84f, 0.085f, 0.006f), vec3<f32>(1f, 0.31f, 0.022f), vec3(_e809)), vec3<f32>(1f, 0.66f, 0.28f), vec3((0.6f * _e812))), vec3<f32>(0.92f, 0.84f, 0.72f), vec3((_e816 * smoothstep(0.5f, 0.58f, _e822)))) * mix(1f, ((0.62f + (0.5f * smoothstep(0f, 0.7f, _e779))) - (0.4f * smoothstep(0.84f, 1f, _e779))), _e784)) * (((_e844 * (((1.5f * _e839) * _e839) + (0.6f * pow(clamp(_e848, 0f, 1f), 5f)))) + (_e854 * (0.6f + (0.4f * _e855)))) + (vec3<f32>(0.06f, 0.13f, 0.12f) * clamp(-(_e860), 0f, 1f)))) + (((_e866 * pow(clamp(dot(_e835, normalize(vec3<f32>(-0.49264073f, 0.7488139f, 1.4433767f))), 0f, 1f), 30f)) * (0.6f + (0.6f * _e869))) * ((0.5f + (0.5f * _e784)) + (0.4f * _e762)))) * (1f - (((0.5f * _e886) * _e888) * smoothstep(-0.006f, 0.004f, _e885)))) * (1f - ((0.7f * _e901) * smoothstep(0.5f, 0.54f, _e649)))), ((vec3<f32>(1f, 0.31f, 0.022f) * (0.4f + clamp((0.5f + (10f * _e914)), 0f, 1f))) * _e920), vec3(_e923)), vec3<f32>(0.006f, 0.006f, 0.006f), vec3(_e928)) + vec3((1.2f * _e937)));
param_271 = _e749;
pgLay_f((&param_269), (&param_270), (&param_271));
let _e942 = param_269;
o_5 = _e942;
}
let _e950 = o_5;
param_272 = _e950;
param_273 = (_e652 - vec2<f32>(0.17f, (-0.11f * _e596)));
param_274 = vec2<f32>(-0.76f, (-0.64f - (_e732 * 0.27f)));
param_275 = 0.42f;
param_276 = (0.3f * _e597);
param_277 = _e595;
pgFan_f((&param_272), (&param_273), (&param_274), (&param_275), (&param_276), (&param_277));
let _e951 = param_272;
o_5 = _e951;
let _e952 = (*col_3);
let _e955 = given.uOwn[4i];
let _e957 = max(-(_e955), 0f);
param_278 = _e951.xyz;
param_279 = vec3<f32>(0.9f, 1f, 1.1f);
param_280 = _e957;
let _e959 = pgDye_f((&param_278), (&param_279), (&param_280));
let _e963 = o_5[3u];
(*col_3) = mix(_e952, (_e959 * (1f + _e957)), vec3(_e963));
return;
}
fn pgJelly_f(col_4: ptr<function, vec3<f32>>, p_11: ptr<function, vec2<f32>>, at_1: ptr<function, vec2<f32>>, size_4: ptr<function, f32>, t_3: ptr<function, f32>, dye_2: ptr<function, vec3<f32>>) {
var q_12: vec2<f32>;
var param_281: f32;
var param_282: f32;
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
var param_297: f32;
var phi_3233_: bool;
var phi_3241_: bool;
var phi_7409_: i32;
let _e516 = (*t_3);
param_281 = (0.2f * sin((_e516 * 0.3f)));
let _e520 = rot_f((&param_281));
let _e521 = (*p_11);
let _e522 = (*at_1);
let _e525 = (*size_4);
q_12 = ((_e520 * (_e521 - _e522)) / vec2(_e525));
let _e528 = (*t_3);
let _e531 = (0.05f * sin((_e528 * 0.8f)));
let _e534 = q_12[0u];
let _e536 = (abs(_e534) > 0.8f);
phi_3233_ = _e536;
if !(_e536) {
let _e539 = q_12[1u];
phi_3233_ = (_e539 > 0.6f);
}
let _e542 = phi_3233_;
phi_3241_ = _e542;
if !(_e542) {
let _e545 = q_12[1u];
phi_3241_ = (_e545 < -1.5f);
}
let _e548 = phi_3241_;
if _e548 {
return;
}
let _e549 = pgPx;
let _e550 = (*size_4);
let _e551 = (_e549 / _e550);
let _e553 = q_12[1u];
let _e555 = (_e553 / (0.44f - _e531));
let _e556 = q_12[0u];
let _e557 = (_e556 / (0.46f + _e531));
let _e564 = ((-0.1f + (0.07f * cos((_e557 * 19f)))) - ((0.1f * _e557) * _e557));
let _e565 = pgLime;
let _e567 = pgShade;
let _e569 = (*dye_2);
let _e571 = (((_e565 * 0.5f) + _e567) + (_e569 * 0.5f));
phi_7409_ = 0i;
loop {
let _e573 = phi_7409_;
if (_e573 < 9i) {
let _e576 = (f32(_e573) - 4f);
let _e577 = q_12[1u];
let _e579 = max(-(_e577), 0f);
let _e588 = select(0f, 1f, ((_e573 - (i32(floor((f32(_e573) / f32(3i)))) * 3i)) == 1i));
let _e589 = q_12[0u];
let _e596 = given.uPad;
let _e600 = (*t_3);
let _e623 = (0.7f + (0.5f * fract(((_e576 * 0.618f) + 3f))));
let _e624 = (*col_4);
let _e627 = (*dye_2);
param_282 = (abs(((_e589 - ((_e576 * 0.1f) * (1f - (0.25f * _e579)))) - (((0.03f + (0.05f * _e596)) * sin((((_e579 * 6f) - (_e600 * 1.1f)) + (_e576 * 1.7f)))) * (0.4f + _e579)))) - mix(0.003f, ((0.04f * (1f + (0.4f * sin(((_e579 * 37f) + _e576))))) * (1f - _e579)), _e588));
param_283 = _e551;
let _e634 = pgIn_ff((&param_282), (&param_283));
let _e635 = q_12[1u];
param_284 = _e623;
param_285 = (_e623 * 0.4f);
param_286 = _e579;
let _e639 = pgDn_f((&param_284), (&param_285), (&param_286));
(*col_4) = mix(_e624, ((_e571 * mix(0.8f, 1f, _e588)) * mix(vec3<f32>(1f, 1f, 1f), ((_e627 * 2f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3<f32>(0.5f, 0.5f, 0.5f))), vec3((((_e634 * step(_e635, 0.02f)) * _e639) * mix(0.75f, 0.4f, _e588))));
continue;
} else {
break;
}
continuing {
phi_7409_ = (_e573 + 1i);
}
}
let _e648 = length(vec2<f32>(_e557, max(_e555, 0f)));
param_287 = ((_e648 - 1f) * 0.4f);
param_288 = _e551;
let _e651 = pgIn_ff((&param_287), (&param_288));
let _e653 = (_e651 * step(_e564, _e555));
if (_e653 > 0f) {
let _e678 = (*col_4);
let _e679 = (*dye_2);
let _e689 = (*dye_2);
let _e691 = pgLime;
param_289 = 0.12f;
param_290 = 0.04f;
param_291 = abs(((length(vec2<f32>(_e557, ((_e555 - 0.4f) * 1.3f))) - 0.24f) - (0.08f * cos((4f * atan2(_e557, (_e555 - 0.4001f)))))));
let _e706 = pgDn_f((&param_289), (&param_290), (&param_291));
let _e711 = pgLime;
param_292 = 0.2f;
param_293 = 0f;
param_294 = length((vec2<f32>((_e557 + 0.4f), (_e555 - 0.6f)) * vec2<f32>(1.6f, 1f)));
let _e717 = pgDn_f((&param_292), (&param_293), (&param_294));
param_295 = 0.07f;
param_296 = 0f;
param_297 = abs((_e555 - _e564));
let _e721 = pgDn_f((&param_295), (&param_296), (&param_297));
let _e726 = given.uTone;
let _e731 = (*col_4);
let _e733 = given.uHits;
(*col_4) = mix(_e731, ((mix(mix(_e678, ((_e571 * mix(vec3<f32>(1f, 1f, 1f), ((_e679 * 2.5f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.6f, 0.6f, 0.6f))) * (0.35f + clamp((((0.4f * _e555) - (0.5f * _e557)) + 0.5f), 0f, 1f))), vec3(clamp(((0.3f + (0.55f * smoothstep(0.55f, 1f, _e648))) + ((0.3f * pow((0.5f + (0.5f * cos((atan2(_e557, (_e555 + 0.5f)) * 26f)))), 3f)) * (1f - _e555))), 0f, 1f))), ((_e689 * 2.2f) + (_e691 * 0.15f)), vec3(((0.7f * _e706) * sqrt(max((1f - (_e648 * _e648)), 0f))))) + ((_e711 * ((0.9f * _e717) + (0.5f * _e721))) * (0.5f + (0.5f * _e726)))) * (1f + (0.5f * _e733))), vec3(_e653));
}
return;
}
fn pgWeed_f(q_13: ptr<function, vec2<f32>>, col_5: ptr<function, vec3<f32>>) {
var param_298: i32;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: i32;
var param_302: f32;
var phi_7406_: f32;
var phi_7407_: f32;
let _e500 = (*q_13)[1u];
let _e501 = (_e500 + 0.46f);
let _e502 = (*q_13)[1u];
let _e505 = (*q_13)[0u];
let _e509 = given.uTime;
let _e511 = (((_e502 * 5f) + (_e505 * 4f)) + (_e509 * 0.4f));
let _e512 = (*q_13)[0u];
let _e514 = given.uPad;
let _e522 = pgFit;
let _e523 = ((_e512 - (((0.02f + (0.05f * _e514)) * sin(_e511)) * smoothstep(0f, 0.4f, _e501))) / _e522);
let _e524 = (_e523 < 0f);
if _e524 {
phi_7406_ = ((_e523 + 0.94f) * 10f);
} else {
phi_7406_ = ((_e523 - 0.4f) * 8f);
}
let _e530 = phi_7406_;
let _e531 = floor(_e530);
let _e535 = (((_e530 - _e531) - 0.5f) * select(0.125f, 0.1f, _e524));
if ((_e531 < 0f) || (_e531 > 3f)) {
return;
}
let _e540 = (_e531 + select(4f, 0f, _e524));
let _e542 = fract((_e540 * 0.618f));
let _e546 = given.uEnergy;
let _e554 = given.uBands[((i32(_e540) * 2i) + 1i)];
let _e557 = (_e501 / ((0.3f + (0.28f * _e542)) + ((0.2f + (0.4f * _e546)) * _e554)));
let _e558 = (*q_13)[1u];
let _e564 = fract((((_e558 * 11f) + select(0.5f, 0f, (_e535 < 0f))) + _e542));
let _e565 = (_e557 > 1f);
if _e565 {
phi_7407_ = 0.0006f;
} else {
phi_7407_ = (0.005f + (((0.042f * (1f - _e564)) * smoothstep(0f, 0.16f, _e564)) * (1f - ((_e557 * _e557) * _e557))));
}
let _e576 = phi_7407_;
let _e585 = abs(_e535);
param_298 = 1i;
let _e590 = pgInk_f((&param_298));
param_299 = (((0.36f + ((0.26f * cos(_e511)) * sign(_e535))) + (0.2f * (1f - _e564))) * (0.5f + (0.5f * smoothstep(0f, 0.006f, _e585))));
param_300 = mix(vec3<f32>(0.46f, 0.6f, 0.3f), (_e590 + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3((0.75f * _e514)));
let _e595 = pgPaint_f((&param_299), (&param_300));
let _e596 = pgShade;
let _e598 = pgLime;
param_301 = 1i;
let _e601 = pgInk_f((&param_301));
let _e606 = (*col_5);
param_302 = (_e585 - _e576);
let _e608 = pgIn_f((&param_302));
(*col_5) = mix(_e606, (_e595 * (((_e596 * 1.5f) + (_e598 * 0.3f)) + ((_e601 * _e514) * _e546))), vec3((_e608 * select(1f, 0.4f, _e565))));
return;
}
fn pgStone_f(q_14: ptr<function, vec2<f32>>) -> vec3<f32> {
var f_1: vec2<f32>;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: vec3<f32>;
var phi_999_: bool;
var phi_7380_: vec2<f32>;
var phi_7381_: f32;
let _e503 = pgFit;
let _e504 = (0.5f * _e503);
let _e506 = (*q_14)[0u];
let _e511 = ((fract(((_e506 / _e504) + 0.28f)) - 0.5f) * _e504);
let _e513 = (*q_14)[1u];
let _e514 = (_e513 - 0.1f);
let _e515 = pgFit;
let _e516 = (0.17f * _e515);
let _e518 = length(vec2<f32>(_e511, _e514));
let _e519 = (_e514 > 0f);
phi_999_ = _e519;
if _e519 {
phi_999_ = (_e518 < (_e516 + 0.075f));
}
let _e523 = phi_999_;
if _e523 {
phi_7380_ = vec2<f32>((atan2(_e514, _e511) * 4.2f), ((_e518 - _e516) * 13.333333f));
} else {
let _e529 = (*q_14)[0u];
let _e531 = pgFit;
let _e533 = (*q_14)[1u];
let _e535 = floor((_e533 * 13f));
let _e542 = (*q_14)[1u];
phi_7380_ = vec2<f32>((((_e529 * 9f) / _e531) + (0.5f * (_e535 - (floor((_e535 / 2f)) * 2f)))), (_e542 * 13f));
}
let _e546 = phi_7380_;
f_1 = fract(_e546);
param_303 = (floor(_e546) + vec2<f32>(3f, 3f));
let _e550 = hash21_f((&param_303));
let _e552 = f_1[0u];
let _e553 = f_1[0u];
let _e558 = f_1[1u];
let _e559 = f_1[1u];
if _e519 {
phi_7381_ = 0f;
} else {
phi_7381_ = (clamp(((abs(_e511) - _e516) / max(((_e503 * 0.25f) - _e516), 0.01f)), 0f, 1f) * sign(_e511));
}
let _e573 = phi_7381_;
let _e577 = (*q_14);
param_304 = _e577;
param_305 = 20f;
param_306 = 60f;
let _e578 = pgBrush_f((&param_304), (&param_305), (&param_306));
let _e584 = f_1[1u];
param_307 = 0.1f;
param_308 = 0f;
param_309 = abs((_e584 - 0.85f));
let _e587 = pgDn_f((&param_307), (&param_308), (&param_309));
param_310 = (((((0.5f + (0.18f * (_e550 - 0.5f))) + (0.22f * (_e578 - 0.5f))) - (0.16f * _e573)) + (0.2f * _e587)) * (0.45f + (0.55f * smoothstep(0.02f, 0.14f, min((min(_e552, (1f - _e553)) * 1.4f), min(_e558, (1f - _e559)))))));
param_311 = mix(vec3<f32>(1f, 0.62f, 0.42f), vec3<f32>(1f, 0.86f, 0.66f), vec3(_e550));
let _e596 = pgPaint_f((&param_310), (&param_311));
return _e596;
}
fn pgRock_f(q_15: ptr<function, vec2<f32>>, seed_1: ptr<function, f32>, wash: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_312: f32;
var param_313: vec2<f32>;
var param_314: vec2<f32>;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: vec3<f32>;
var phi_7374_: f32;
var phi_7373_: f32;
var phi_7372_: vec2<f32>;
var phi_7371_: f32;
var phi_7370_: i32;
var phi_7379_: f32;
var phi_7378_: f32;
var phi_7377_: vec2<f32>;
var phi_7376_: f32;
var local_22: f32;
var local_23: vec2<f32>;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: vec2<f32>;
var local_31: f32;
param_312 = 0.5f;
let _e502 = rot_f((&param_312));
let _e503 = (*q_15);
let _e506 = (*seed_1);
let _e510 = (*q_15);
let _e512 = (*seed_1);
param_313 = ((_e510 * 5f) + vec2(_e512));
let _e515 = noise_f((&param_313));
let _e518 = ((((_e502 * _e503) * vec2<f32>(7f, 3.4f)) + vec2((_e506 * 7.3f))) + vec2((0.9f * _e515)));
phi_7374_ = 9f;
phi_7373_ = 9f;
phi_7372_ = vec2<f32>(0f, 0f);
phi_7371_ = 0f;
phi_7370_ = 0i;
loop {
let _e522 = phi_7374_;
let _e524 = phi_7373_;
let _e526 = phi_7372_;
let _e528 = phi_7371_;
let _e530 = phi_7370_;
local_22 = _e528;
local_23 = _e526;
local_24 = _e528;
local_25 = _e524;
local_26 = _e522;
local_27 = _e528;
if (_e530 < 4i) {
let _e543 = (floor((_e518 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e530 - (i32(floor((f32(_e530) / f32(2i)))) * 2i))), f32((_e530 / 2i))));
param_314 = _e543;
let _e544 = hash21_f((&param_314));
let _e551 = (((_e518 - _e543) - vec2<f32>(0.25f, 0.25f)) - (vec2<f32>(_e544, fract((_e544 * 57.3f))) * 0.5f));
let _e552 = dot(_e551, _e551);
if (_e552 < _e522) {
phi_7379_ = _e552;
phi_7378_ = _e522;
phi_7377_ = _e551;
phi_7376_ = _e544;
} else {
phi_7379_ = _e522;
phi_7378_ = min(_e524, _e552);
phi_7377_ = _e526;
phi_7376_ = _e528;
}
let _e556 = phi_7379_;
let _e558 = phi_7378_;
let _e560 = phi_7377_;
let _e562 = phi_7376_;
local_28 = _e556;
local_29 = _e558;
local_30 = _e560;
local_31 = _e562;
continue;
} else {
break;
}
continuing {
let _e615 = local_28;
phi_7374_ = _e615;
let _e618 = local_29;
phi_7373_ = _e618;
let _e621 = local_30;
phi_7372_ = _e621;
let _e624 = local_31;
phi_7371_ = _e624;
phi_7370_ = (_e530 + 1i);
}
}
let _e565 = local_22;
param_315 = (0.5f + (1.3f * _e565));
let _e568 = rot_f((&param_315));
let _e569 = (*q_15);
param_316 = ((_e568 * _e569) * vec2<f32>(13f, 80f));
let _e572 = noise_f((&param_316));
let _e573 = (_e572 - 0.5f);
let _e575 = local_23;
let _e580 = local_24;
let _e585 = (((0.42f + (0.6f * dot(_e575, vec2<f32>(-0.75f, 0.62f)))) + (0.25f * (_e580 - 0.5f))) + (0.5f * _e573));
let _e586 = (_e585 * 5f);
let _e594 = local_25;
let _e597 = local_26;
let _e606 = (*wash);
let _e608 = local_27;
param_317 = (mix(_e585, ((floor(_e586) + smoothstep(0.3f, 0.7f, fract(_e586))) * 0.2f), 0.7f) * (0.35f + (0.65f * smoothstep(0f, 0.14f, ((sqrt(_e594) - sqrt(_e597)) + (0.1f * _e573))))));
param_318 = mix(vec3<f32>(1f, 1f, 1f), _e606, vec3((0.4f + _e608)));
let _e612 = pgPaint_f((&param_317), (&param_318));
return _e612;
}
fn pgFlat_f(i_2: ptr<function, i32>, q_16: ptr<function, vec2<f32>>) -> f32 {
var c_10: vec2<f32>;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: vec2<f32>;
var phi_7382_: f32;
let _e505 = (*q_16)[0u];
let _e511 = abs(((2f * fract(((_e505 * 4.6f) + 0.2f))) - 1f));
let _e512 = (*i_2);
if (_e512 == 0i) {
let _e515 = (*q_16)[1u];
let _e519 = given.uOwn[7i];
let _e526 = (*q_16)[0u];
let _e531 = (*q_16)[0u];
let _e532 = pgFit;
return (0.8f * (((((_e515 + 0.39f) + (0.05f * max(-(_e519), 0f))) - (0.05f * _e511)) - (0.02f * sin((_e526 * 41f)))) - (0.16f * smoothstep(0.35f, 0.85f, abs(((_e531 / _e532) + 0.1f))))));
}
let _e540 = (*q_16);
let _e542 = (*q_16)[1u];
let _e548 = (_e540 - vec2<f32>((-0.14f + (0.05f * sin((_e542 * 6f)))), -0.12f));
c_10 = _e548;
let _e550 = c_10[1u];
let _e552 = c_10[0u];
let _e555 = (*q_16)[0u];
param_319 = floor(((_e555 * 4.6f) + 0.7f));
let _e559 = hash11_f((&param_319));
let _e562 = c_10[1u];
let _e565 = c_10[0u];
param_320 = 0.5f;
param_321 = 0.2f;
param_322 = abs(_e565);
let _e567 = pgDn_f((&param_320), (&param_321), (&param_322));
param_323 = 0.62f;
param_324 = 1f;
param_325 = 1.45f;
let _e572 = given.uOwn[3i];
param_326 = _e572;
let _e573 = pgBy_f((&param_323), (&param_324), (&param_325), (&param_326));
param_327 = vec2<f32>((atan2(_e550, (_e552 + 0.00001f)) * 4f), 2f);
let _e576 = noise_f((&param_327));
let _e580 = pgFit;
let _e591 = given.uOwn[7i];
let _e595 = ((0.36f * (((_e573 + (0.3f * (_e576 - 0.5f))) - length((_e548 / vec2<f32>((0.56f * _e580), 0.36f)))) - (0.42f * (_e511 * (((0.4f + (0.6f * _e559)) * smoothstep(0f, 0.3f, _e562)) * _e567))))) + (0.6f * max(-(_e591), 0f)));
let _e596 = max(_e591, 0f);
phi_7382_ = _e595;
if (_e596 > 0f) {
let _e598 = (*q_16)[0u];
let _e600 = pgFit;
let _e607 = pgFit;
let _e609 = (*q_16)[1u];
let _e612 = pgFit;
phi_7382_ = mix(_e595, (((0.17f * _e612) - length(vec2<f32>(((abs((fract((((_e598 * 2f) / _e600) + 0.28f)) - 0.5f)) * 0.5f) * _e607), max((_e609 - 0.1f), 0f)))) * 0.9f), _e596);
}
let _e620 = phi_7382_;
return _e620;
}
fn pgClam_f(q_17: ptr<function, vec2<f32>>) -> vec4<f32> {
var c_11: vec2<f32>;
var d_7: vec2<f32>;
var param_328: vec2<f32>;
var o_6: vec4<f32>;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: vec3<f32>;
var param_334: f32;
var param_335: f32;
var param_336: vec2<f32>;
var param_337: f32;
var param_338: vec3<f32>;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: vec2<f32>;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: vec3<f32>;
var param_352: f32;
var param_353: f32;
var phi_1315_: bool;
var phi_7383_: i32;
let _e522 = (*q_17);
let _e523 = pgShell;
let _e525 = ((_e522 - _e523) * vec2<f32>(4f, 4f));
c_11 = _e525;
let _e527 = c_11[0u];
let _e529 = (abs(_e527) > 1.3f);
phi_1315_ = _e529;
if !(_e529) {
let _e532 = c_11[1u];
phi_1315_ = (abs(_e532) > 1.1f);
}
let _e536 = phi_1315_;
if _e536 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e537 = pgPx;
let _e538 = (_e537 * 5f);
d_7 = (_e525 + vec2<f32>(0f, 0.26f));
let _e541 = given.uHits;
let _e546 = given.uLow;
let _e550 = given.uTime;
let _e558 = d_7[1u];
d_7[1u] = (_e558 / (0.8f + (0.2f * ((((4f * _e541) * (1f - _e541)) + (0.3f * _e546)) + (0.1f * sin((_e550 * 0.23f)))))));
let _e560 = d_7;
let _e561 = length(_e560);
let _e563 = d_7[0u];
let _e564 = d_7[1u];
let _e566 = atan2(_e563, (_e564 + 0.00001f));
let _e568 = (_e566 * 14.765485f);
let _e574 = ((1.08f - ((0.06f * _e566) * _e566)) + (0.05f * cos(_e568)));
let _e576 = smoothstep(0.1f, 1f, (_e561 / _e574));
let _e581 = max((_e561 - _e574), ((abs(_e566) - 1.42f) * _e561));
param_328 = vec2<f32>((_e566 * 22f), (_e561 * 4f));
let _e592 = noise_f((&param_328));
param_329 = 0.05f;
param_330 = 0.03f;
param_331 = abs((_e581 + 0.035f));
let _e598 = pgDn_f((&param_329), (&param_330), (&param_331));
param_332 = ((((0.16f + (0.6f * _e576)) + ((0.17f * sin((_e568 + 0.9f))) * _e576)) + (0.2f * (_e592 - 0.5f))) + (0.4f * _e598));
param_333 = vec3<f32>(1f, 0.65f, 0.5f);
let _e601 = pgPaint_f((&param_332), (&param_333));
param_334 = _e581;
param_335 = _e538;
let _e602 = pgIn_ff((&param_334), (&param_335));
o_6 = vec4<f32>(_e601.x, _e601.y, _e601.z, _e602);
let _e607 = (_e525 + vec2<f32>(0f, 0.2f));
d_7 = _e607;
let _e611 = d_7[1u];
let _e612 = d_7[0u];
let _e618 = ((length((_e607 * vec2<f32>(1f, 2.5f))) - 0.8f) - (0.05f * sin((atan2(_e611, (_e612 + 0.00001f)) * 24f))));
param_336 = (_e525 * 30f);
let _e622 = noise_f((&param_336));
param_337 = ((0.36f + (1.2f * _e618)) + (0.3f * _e622));
param_338 = vec3<f32>(0.2f, 0.72f, 0.75f);
let _e625 = pgPaint_f((&param_337), (&param_338));
let _e627 = (_e625 * smoothstep(-0.36f, -0.1f, _e618));
let _e628 = o_6;
param_339 = _e618;
param_340 = _e538;
let _e633 = pgIn_ff((&param_339), (&param_340));
o_6 = mix(_e628, vec4<f32>(_e627.x, _e627.y, _e627.z, 1f), vec4(_e633));
phi_7383_ = 0i;
loop {
let _e637 = phi_7383_;
if (_e637 < 5i) {
let _e639 = d_7;
let _e640 = f32(_e637);
let _e643 = (_e637 * 2i);
let _e656 = ((_e639 - vec2<f32>((-0.42f + (0.21f * _e640)), (-0.035f + (0.025f * f32((_e643 - (i32(floor((f32(_e643) / f32(3i)))) * 3i))))))) * vec2<f32>(11.111111f, 11.111111f));
param_341 = 0.35f;
param_342 = 0.1f;
param_343 = length((_e656 - vec2<f32>(-0.3f, 0.4f)));
let _e665 = pgDn_f((&param_341), (&param_342), (&param_343));
let _e668 = o_6;
let _e672 = given.uKeys;
param_344 = (length(_e656) - 1f);
param_345 = (_e537 * 50f);
let _e685 = pgIn_ff((&param_344), (&param_345));
let _e687 = mix(_e668.xyz, ((vec3<f32>(1f, 0.92f, 0.85f) * ((0.12f + (0.6f * clamp((0.5f + (0.5f * dot(_e656, vec2<f32>(-0.6f, 0.8f)))), 0f, 1f))) + (0.9f * _e665))) * (0.75f + ((2f * _e672) * (0.5f + (0.5f * sin(((_e640 * 2f) + _e550))))))), vec3(_e685));
o_6[0u] = _e687.x;
o_6[1u] = _e687.y;
o_6[2u] = _e687.z;
continue;
} else {
break;
}
continuing {
phi_7383_ = (_e637 + 1i);
}
}
let _e695 = c_11[0u];
let _e696 = (_e695 * 0.9615385f);
let _e697 = abs(_e696);
let _e700 = (6.2831855f * (2.2f + (0.4f * _e697)));
let _e707 = ((-0.27f + (0.085f * cos((_e696 * _e700)))) + ((_e695 * 0.115384616f) * _e696));
let _e709 = c_11[1u];
let _e712 = clamp(((_e707 - _e709) * 1.6666666f), 0f, 1f);
let _e717 = (_e700 * (_e696 / max((1f - (0.55f * _e712)), 0.3f)));
let _e724 = (_e695 * 0.1923077f);
param_346 = vec2<f32>((_e717 * 2f), (_e712 * 7f));
let _e729 = noise_f((&param_346));
let _e733 = c_11[1u];
let _e741 = c_11[1u];
let _e746 = o_6;
let _e747 = c_11[1u];
param_347 = 0.055f;
param_348 = 0.04f;
param_349 = (_e707 - _e747);
let _e749 = pgDn_f((&param_347), (&param_348), (&param_349));
param_350 = (((((0.56f + (0.28f * cos((_e717 + 0.8f)))) - (0.5f * _e712)) - _e724) + (0.22f * (_e729 - 0.5f))) + (0.5f * _e749));
param_351 = vec3<f32>(1f, 0.83f, 0.63f);
let _e752 = pgPaint_f((&param_350), (&param_351));
param_352 = max((_e733 - _e707), (((-0.27f - (0.6f * pow(max((1f - (_e696 * _e696)), 0f), 0.4f))) - _e741) + (_e724 * _e696)));
param_353 = _e538;
let _e757 = pgIn_ff((&param_352), (&param_353));
return mix(_e746, vec4<f32>(_e752.x, _e752.y, _e752.z, 1f), vec4((_e757 * step(_e697, 1f))));
}
fn pgSet_f(q_18: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var clam: vec4<f32>;
var param_358: vec2<f32>;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: i32;
var param_363: vec2<f32>;
var param_364: f32;
var param_365: vec2<f32>;
var param_366: f32;
var param_367: vec3<f32>;
var param_368: vec2<f32>;
var param_369: vec3<f32>;
var param_370: vec2<f32>;
var param_371: i32;
var param_372: vec2<f32>;
var v_1: vec2<f32>;
var param_373: vec2<f32>;
var param_374: f32;
var param_375: vec3<f32>;
var param_376: f32;
var param_377: vec3<f32>;
var param_378: f32;
var param_379: f32;
var param_380: vec2<f32>;
var param_381: vec2<f32>;
var param_382: f32;
var param_383: vec3<f32>;
var param_384: f32;
var param_385: vec3<f32>;
var param_386: vec3<f32>;
var param_387: vec2<f32>;
var param_388: f32;
var param_389: f32;
var phi_7391_: vec3<f32>;
var phi_7389_: f32;
var phi_7385_: f32;
var phi_7384_: i32;
var phi_7393_: vec3<f32>;
var phi_7405_: vec3<f32>;
var phi_7397_: f32;
var phi_7403_: f32;
var local_32: bool;
var phi_7387_: vec3<f32>;
var local_33: f32;
var local_34: f32;
var local_35: vec3<f32>;
var phi_7392_: vec3<f32>;
var local_36: vec3<f32>;
var local_37: f32;
var local_38: f32;
var local_39: vec3<f32>;
param_354 = -0.5f;
let _e531 = rot_f((&param_354));
let _e532 = (*q_18);
let _e533 = pgShell;
let _e537 = given.uOwn[7i];
let _e539 = max(-(_e537), 0f);
param_355 = 0.5f;
param_356 = 0.26f;
param_357 = length(((_e531 * (((_e532 - _e533) - vec2<f32>(0f, (0.7f * _e539))) - vec2<f32>(-0.02f, 0.1f))) * vec2<f32>(1.15f, 0.8f)));
let _e547 = pgDn_f((&param_355), (&param_356), (&param_357));
let _e548 = pgShade;
let _e550 = given.uLevel;
let _e554 = pgLime;
let _e556 = given.uEnergy;
let _e559 = given.uDrone;
let _e563 = given.uHits;
let _e569 = ((_e548 * (0.9f + (0.5f * _e550))) + (_e554 * ((_e547 * ((1.5f + ((0.3f + _e556) * _e559)) + (0.6f * _e563))) + 0.07f)));
let _e570 = (*q_18);
param_358 = _e570;
let _e571 = pgClam_f((&param_358));
clam = _e571;
let _e575 = clam[3u];
let _e577 = clam[3u];
let _e579 = (*q_18);
let _e580 = pgShell;
param_359 = 1.15f;
param_360 = 0.75f;
param_361 = length((((_e579 - _e580) - vec2<f32>(0.06f, -0.03f)) * vec2<f32>(3.8f, 4.6f)));
let _e585 = pgDn_f((&param_359), (&param_360), (&param_361));
phi_7391_ = ((_e571.xyz * _e569) * _e575);
phi_7389_ = (1f - (0.8f * _e585));
phi_7385_ = (1f - _e577);
phi_7384_ = 0i;
loop {
let _e589 = phi_7391_;
let _e591 = phi_7389_;
let _e593 = phi_7385_;
let _e595 = phi_7384_;
local_33 = _e593;
local_34 = _e591;
local_35 = _e589;
local_39 = _e589;
let _e597 = (_e593 > 0.02f);
local_32 = _e597;
if ((_e595 < 2i) && _e597) {
param_362 = _e595;
let _e599 = (*q_18);
param_363 = _e599;
let _e600 = pgFlat_f((&param_362), (&param_363));
param_364 = _e600;
let _e601 = pgIn_f((&param_364));
let _e602 = (_e593 * _e601);
phi_7405_ = _e589;
phi_7397_ = _e593;
if (_e602 > 0f) {
let _e609 = (*q_18);
param_365 = _e609;
param_366 = (f32(_e595) + 1f);
param_367 = select(vec3<f32>(0.42f, 0.6f, 0.74f), vec3<f32>(1f, 0.7f, 0.4f), vec3((_e595 == 0i)));
let _e610 = pgRock_f((&param_365), (&param_366), (&param_367));
let _e611 = max(_e537, 0f);
phi_7393_ = _e610;
if ((_e611 > 0f) && (_e595 == 1i)) {
let _e615 = (*q_18);
param_368 = _e615;
let _e616 = pgStone_f((&param_368));
phi_7393_ = mix(_e610, _e616, vec3(_e611));
}
let _e620 = phi_7393_;
let _e622 = (*q_18)[0u];
let _e624 = pgFit;
let _e628 = (*q_18)[1u];
param_369 = _e620;
param_370 = vec2<f32>((0.5f + ((0.52f * _e622) / _e624)), (0.5f - _e628));
let _e631 = pgPiece_f((&param_369), (&param_370));
phi_7405_ = (_e589 + ((((_e631 * _e602) * 0.8f) * _e569) * _e591));
phi_7397_ = (_e593 - _e602);
}
let _e639 = phi_7405_;
let _e641 = phi_7397_;
local_36 = _e639;
local_38 = _e641;
phi_7403_ = _e591;
if (_e641 > 0.02f) {
let _e643 = (*q_18);
param_371 = _e595;
param_372 = (_e643 + vec2<f32>(-0.03f, 0.03f));
let _e645 = pgFlat_f((&param_371), (&param_372));
phi_7403_ = min(_e591, (0.25f + (0.75f * smoothstep(-0.02f, 0.035f, _e645))));
}
let _e651 = phi_7403_;
local_37 = _e651;
continue;
} else {
break;
}
continuing {
let _e778 = local_36;
phi_7391_ = _e778;
let _e781 = local_37;
phi_7389_ = _e781;
let _e784 = local_38;
phi_7385_ = _e784;
phi_7384_ = (_e595 + 1i);
}
}
let _e654 = local_32;
let _e797 = local_39;
phi_7392_ = _e797;
if _e654 {
let _e655 = (*q_18);
let _e657 = given.uLoop;
let _e658 = (6.2831855f * _e657);
let _e662 = pgFit;
let _e670 = (_e655 - vec2<f32>(((0.02f + (0.2f * sin(_e658))) * _e662), ((0.06f + (0.06f * cos(_e658))) + (0.3f * _e539))));
v_1 = _e670;
let _e671 = length(_e670);
let _e673 = v_1[1u];
let _e675 = v_1[0u];
let _e677 = atan2(_e673, (_e675 + 0.00001f));
param_373 = vec2<f32>((_e677 * 70f), (_e671 * 7f));
let _e681 = noise_f((&param_373));
let _e682 = (_e681 - 0.5f);
param_374 = (((0.72f - (0.55f * smoothstep(0.1f, 0.65f, _e671))) + ((0.12f * sin(((_e677 * 18f) + (0.6f * sin((_e677 * 5f)))))) * smoothstep(0.1f, 0.2f, _e671))) + (0.2f * _e682));
param_375 = vec3<f32>(0.44f, 0.7f, 0.78f);
let _e698 = pgPaint_f((&param_374), (&param_375));
param_376 = (0.88f - (0.3f * _e682));
param_377 = vec3<f32>(1f, 0.5f, 0.05f);
let _e701 = pgPaint_f((&param_376), (&param_377));
let _e703 = (_e671 - 0.085f);
param_378 = _e703;
param_379 = 0.002f;
let _e704 = pgIn_ff((&param_378), (&param_379));
let _e706 = mix(_e698, (_e701 * 1.4f), vec3(_e704));
phi_7387_ = _e706;
if (_e539 > 0f) {
let _e710 = given.uTime;
param_380 = vec2<f32>((_e677 * 9f), (3f + (_e710 * 0.03f)));
let _e714 = noise_f((&param_380));
param_381 = vec2<f32>((_e677 * 23f), (7f - (_e710 * 0.04f)));
let _e720 = noise_f((&param_381));
let _e724 = (0.1f * _e682);
param_382 = (0.2f + _e724);
param_383 = vec3<f32>(0.2f, 0.5f, 0.7f);
let _e726 = pgPaint_f((&param_382), (&param_383));
param_384 = (0.95f + _e724);
param_385 = vec3<f32>(0.6f, 0.85f, 0.85f);
let _e728 = pgPaint_f((&param_384), (&param_385));
let _e737 = (*q_18)[0u];
let _e739 = pgFit;
let _e743 = (*q_18)[1u];
param_386 = mix(_e726, _e728, vec3((exp((-1.7f * _e671)) * (0.5f + (0.8f * smoothstep(0.35f, 0.75f, ((0.6f * _e714) + (0.4f * _e720))))))));
param_387 = vec2<f32>((0.5f + ((0.52f * _e737) / _e739)), (0.5f - _e743));
let _e746 = pgPiece_f((&param_386), (&param_387));
param_388 = _e703;
param_389 = 0.01f;
let _e748 = pgIn_ff((&param_388), (&param_389));
phi_7387_ = mix(_e706, (_e746 + ((_e706 * 0.25f) * _e748)), vec3(_e539));
}
let _e754 = phi_7387_;
let _e756 = local_33;
let _e758 = pgShade;
let _e759 = pgLime;
let _e768 = local_34;
let _e772 = local_35;
phi_7392_ = (_e772 + (((_e754 * _e756) * ((_e758 + (_e759 * (0.27f + (0.25f * _e550)))) + (_e569 * 0.42f))) * mix(_e768, 1f, 0.3f)));
}
let _e775 = phi_7392_;
return _e775;
}
fn pgTank_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: vec2<f32>;
var param_395: vec2<f32>;
var param_396: vec3<f32>;
var param_397: vec3<f32>;
var param_398: vec2<f32>;
var param_399: vec3<f32>;
var f_2: vec4<f32>;
var s_1: vec4<f32>;
var at_2: vec2<f32>;
var param_400: i32;
var param_401: vec3<f32>;
var param_402: vec2<f32>;
var param_403: vec2<f32>;
var param_404: f32;
var param_405: f32;
var param_406: vec3<f32>;
var param_407: vec3<f32>;
var param_408: vec2<f32>;
var param_409: vec2<f32>;
var param_410: f32;
var param_411: vec3<f32>;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: vec3<f32>;
var param_416: vec2<f32>;
var param_417: f32;
var param_418: vec3<f32>;
var param_419: vec2<f32>;
var param_420: vec2<f32>;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: vec2<f32>;
var phi_7412_: vec2<f32>;
var phi_7433_: vec3<f32>;
var phi_7413_: i32;
var phi_7414_: f32;
var phi_7416_: vec4<f32>;
var phi_7417_: vec4<f32>;
var phi_7418_: vec4<f32>;
var phi_7422_: f32;
var phi_7423_: f32;
var phi_7426_: f32;
var phi_7439_: vec3<f32>;
var phi_7437_: f32;
var phi_7444_: vec3<f32>;
var phi_7441_: vec3<f32>;
var phi_7442_: vec3<f32>;
var phi_7443_: vec3<f32>;
param_390 = 1.3f;
param_391 = 1f;
param_392 = 0.76f;
let _e539 = given.uOwn[5i];
param_393 = _e539;
let _e540 = pgBy_f((&param_390), (&param_391), (&param_392), (&param_393));
let _e541 = (*p_12);
(*p_12) = ((_e541 * _e540) - vec2<f32>(0f, (0.05f * max(_e539, 0f))));
let _e547 = pgPx;
pgPx = (_e547 * _e540);
let _e549 = pgFit;
let _e553 = given.uOwn[7i];
let _e556 = (0.7f * max(-(_e553), 0f));
pgShell = vec2<f32>((-0.3f * _e549), (-0.19f - _e556));
let _e560 = (*p_12)[0u];
let _e563 = given.uTime;
let _e570 = given.uMic;
let _e572 = (*p_12)[0u];
let _e578 = ((0.425f + (0.004f * sin(((_e560 * 7f) + (_e563 * 0.5f))))) + ((0.003f * _e570) * sin(((_e572 * 60f) + (_e563 * 2f)))));
let _e579 = (_e578 - 0.035f);
let _e581 = (*p_12)[1u];
let _e582 = (_e581 < _e579);
if _e582 {
let _e583 = (*p_12);
let _e585 = (*p_12);
let _e591 = (*p_12);
phi_7412_ = ((_e583 * 0.97f) + (sin((((_e585.yx * vec2<f32>(13f, 11f)) + vec2((_e563 * 0.3f))) + (sin((_e591 * 5f)) * 2f))) * 0.004f));
} else {
let _e599 = (*p_12);
phi_7412_ = _e599;
}
let _e601 = phi_7412_;
param_394 = _e601;
let _e602 = pgSet_f((&param_394));
param_395 = _e601;
param_396 = _e602;
pgWeed_f((&param_395), (&param_396));
let _e603 = param_396;
let _e604 = pgShell;
let _e609 = pgLime;
let _e611 = pgShade;
param_397 = _e603;
param_398 = ((_e601 - _e604) - vec2<f32>(0.27f, (-0.16f + _e556)));
param_399 = ((_e609 * 0.6f) + _e611);
pgSmoke_f((&param_397), (&param_398), (&param_399));
let _e613 = param_397;
if _e582 {
let _e616 = given.uSpace;
let _e622 = given.uOwn[1i];
let _e623 = max(_e622, 0f);
let _e625 = max(-(_e622), 0f);
phi_7433_ = ((_e613 * vec3<f32>(0.93f, 0.98f, 0.95f)) + vec3((0.012f * _e616)));
phi_7413_ = 0i;
loop {
let _e627 = phi_7433_;
let _e629 = phi_7413_;
phi_7441_ = _e627;
if (_e629 < 5i) {
let _e631 = (_e629 > 2i);
if (_e631 && (_e623 <= 0f)) {
phi_7441_ = _e627;
break;
}
let _e634 = f32(_e629);
let _e635 = (_e629 == 1i);
if _e635 {
let _e637 = given.uPhrase;
phi_7414_ = -(_e637);
} else {
let _e640 = given.uPhrase;
phi_7414_ = _e640;
}
let _e642 = phi_7414_;
let _e643 = (_e629 == 0i);
if _e643 {
phi_7418_ = vec4<f32>(0.33f, 0.09f, 0.35f, -1f);
} else {
if _e635 {
phi_7417_ = vec4<f32>(-0.56f, 0.2f, 0.21f, 1f);
} else {
if (_e629 == 2i) {
phi_7416_ = vec4<f32>(0.7f, -0.33f, 0.43f, -1f);
} else {
phi_7416_ = select(vec4<f32>(-0.66f, -0.03f, 0.19f, 1f), vec4<f32>(-0.02f, 0.3f, 0.13f, -1f), vec4((_e629 == 3i)));
}
let _e649 = phi_7416_;
phi_7417_ = _e649;
}
let _e651 = phi_7417_;
phi_7418_ = _e651;
}
let _e653 = phi_7418_;
f_2 = _e653;
let _e659 = sin((((vec4<f32>(0.11f, 0.17f, 0.09f, 0.13f) * _e563) + vec4((_e634 * 2.1f))) + vec4<f32>(0.6f, 0.6f, 0.6f, 0.6f)));
s_1 = _e659;
let _e661 = f_2[2u];
let _e662 = pgFit;
if _e631 {
phi_7423_ = _e623;
} else {
if _e643 {
phi_7422_ = ((1f + (0.5f * _e625)) - (0.25f * _e623));
} else {
phi_7422_ = (1f - ((0.15f * _e634) * _e623));
}
let _e675 = phi_7422_;
phi_7423_ = _e675;
}
let _e677 = phi_7423_;
let _e678 = ((_e661 * (0.75f + (0.25f * min(_e662, 1f)))) * _e677);
let _e680 = pgFit;
at_2 = (((_e653.xy * vec2<f32>(_e680, 1f)) + (vec2<f32>(0.022f, 0.014f) * _e659.xy)) + vec2<f32>(0f, (0.04f * _e642)));
if _e635 {
phi_7426_ = -0.9f;
} else {
phi_7426_ = sign(_e634);
}
let _e691 = phi_7426_;
let _e694 = at_2[0u];
at_2[0u] = (_e694 + (_e625 * _e691));
let _e697 = f_2[3u];
let _e699 = s_1[2u];
let _e706 = s_1[3u];
let _e715 = given.uOwn[6i];
let _e717 = max(-(_e715), 0f);
phi_7439_ = _e627;
phi_7437_ = _e678;
if (_e717 > 0f) {
let _e719 = at_2;
param_400 = _e629;
let _e727 = pgInk_f((&param_400));
param_401 = _e627;
let _e728 = (*p_12);
param_402 = _e728;
param_403 = (_e719 + vec2<f32>(0f, (0.12f * _e678)));
param_404 = ((_e678 * 0.95f) * _e717);
param_405 = (_e563 + (_e634 * 2.3f));
param_406 = _e727;
pgJelly_f((&param_401), (&param_402), (&param_403), (&param_404), (&param_405), (&param_406));
let _e729 = param_401;
let _e731 = (_e678 * (1f - _e717));
if (_e731 < 0.02f) {
phi_7444_ = _e729;
continue;
}
phi_7439_ = _e729;
phi_7437_ = _e731;
}
let _e734 = phi_7439_;
let _e736 = phi_7437_;
let _e739 = (_e736 * (1f - max(_e715, 0f)));
if (_e739 < 0.02f) {
phi_7441_ = _e734;
break;
}
param_407 = _e734;
let _e746 = (*p_12);
param_408 = _e746;
let _e747 = at_2;
param_409 = _e747;
param_410 = _e739;
param_411 = vec3<f32>(_e697, ((0.3f * _e699) + ((0.35f * _e642) * cos(_e634))), (((0.1f * _e706) + (0.14f * _e642)) + select(0.1f, -0.16f, _e635)));
param_412 = (_e563 + (_e634 * 2.3f));
param_413 = select(0f, 1f, _e635);
param_414 = select(0f, 0.012f, (_e629 == 2i));
pgFish_f((&param_407), (&param_408), (&param_409), (&param_410), (&param_411), (&param_412), (&param_413), (&param_414));
let _e748 = param_407;
phi_7444_ = _e748;
continue;
} else {
break;
}
continuing {
let _e750 = phi_7444_;
phi_7433_ = _e750;
phi_7413_ = (_e629 + 1i);
}
}
let _e753 = phi_7441_;
let _e756 = given.uOwn[6i];
let _e757 = max(_e756, 0f);
phi_7442_ = _e753;
if (_e757 > 0f) {
param_415 = _e753;
let _e759 = (*p_12);
param_416 = _e759;
param_417 = _e757;
pgShoal_f((&param_415), (&param_416), (&param_417));
let _e760 = param_415;
phi_7442_ = _e760;
}
let _e762 = phi_7442_;
param_418 = _e762;
let _e763 = (*p_12);
param_419 = _e763;
pgBubbles_f((&param_418), (&param_419));
let _e764 = param_418;
phi_7443_ = _e764;
} else {
let _e765 = (*p_12);
param_420 = (_e765 + vec2(sin((0.04f * _e563))));
param_421 = 9f;
param_422 = 70f;
let _e770 = pgBrush_f((&param_420), (&param_421), (&param_422));
let _e771 = pgLime;
let _e777 = (*p_12)[1u];
param_423 = (_e777 - _e578);
let _e779 = pgIn_f((&param_423));
phi_7443_ = mix(_e613, (_e771 * (0.05f + (((0.7f * _e770) * _e770) * _e770))), vec3((0.85f * _e779)));
}
let _e784 = phi_7443_;
let _e785 = pgLime;
let _e786 = (*p_12)[1u];
param_424 = 0.005f;
param_425 = 0f;
param_426 = abs((_e786 - _e578));
let _e789 = pgDn_f((&param_424), (&param_425), (&param_426));
let _e791 = given.uLevel;
let _e795 = (*p_12)[1u];
param_427 = 0.003f;
param_428 = 0f;
param_429 = abs((_e795 - _e579));
let _e798 = pgDn_f((&param_427), (&param_428), (&param_429));
let _e803 = (*p_12)[1u];
let _e804 = (22.2f * _e803);
let _e805 = (-10.1f - _e804);
let _e811 = pgLime;
let _e813 = (*p_12);
param_430 = _e813.yx;
let _e815 = pgWood_f((&param_430));
let _e816 = pgLime;
return mix((_e784 + (_e785 * ((_e789 * (0.6f + (0.4f * _e791))) + (0.3f * _e798)))), (((vec3<f32>(0.17f, 0.1f, 0.04f) * (1f - smoothstep(0f, 0.5f, abs((-10.5f - _e804))))) * _e811) + (((_e815 * _e816) * 0.14f) * step(1f, _e805))), vec3(smoothstep(-0.02f, 0.02f, _e805)));
}
fn pgBy_ff(low_1: ptr<function, vec3<f32>>, mid_1: ptr<function, vec3<f32>>, high_1: ptr<function, vec3<f32>>, q_19: ptr<function, f32>) -> vec3<f32> {
var phi_7366_: vec3<f32>;
let _e496 = (*q_19);
if (_e496 < 0f) {
let _e498 = (*mid_1);
let _e499 = (*low_1);
let _e500 = (*q_19);
phi_7366_ = mix(_e498, _e499, vec3(-(_e500)));
} else {
let _e504 = (*mid_1);
let _e505 = (*high_1);
let _e506 = (*q_19);
phi_7366_ = mix(_e504, _e505, vec3(_e506));
}
let _e510 = phi_7366_;
return _e510;
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: vec3<f32>;
var param_436: vec3<f32>;
var param_437: vec3<f32>;
var param_438: f32;
var param_439: vec3<f32>;
var param_440: vec3<f32>;
var param_441: vec3<f32>;
var param_442: f32;
var param_443: i32;
var param_444: vec2<f32>;
var param_445: vec2<f32>;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: i32;
var param_450: vec3<f32>;
var param_451: vec3<f32>;
var param_452: f32;
var param_453: vec3<f32>;
var phi_7557_: vec3<f32>;
let _e518 = given.uRes[1u];
pgPx = (1f / _e518);
let _e522 = given.uRes[0u];
pgFit = clamp(((_e522 / _e518) * 0.56179774f), 0.42f, 1.3f);
let _e527 = given.uVar;
param_431 = 0f;
param_432 = (0.36f + (0.34f * _e527));
param_433 = 1f;
let _e532 = given.uOwn[4i];
param_434 = _e532;
let _e533 = pgBy_f((&param_431), (&param_432), (&param_433), (&param_434));
pgHand = _e533;
param_435 = vec3<f32>(0.4f, 0.62f, 1.05f);
param_436 = vec3<f32>(1.2f, 0.98f, 0.66f);
param_437 = vec3<f32>(1.4f, 0.56f, 0.2f);
let _e536 = given.uOwn[0i];
param_438 = _e536;
let _e537 = pgBy_ff((&param_435), (&param_436), (&param_437), (&param_438));
pgLime = _e537;
param_439 = vec3<f32>(0.03f, 0.06f, 0.14f);
param_440 = vec3<f32>(0.125f, 0.11f, 0.12f);
param_441 = vec3<f32>(0.14f, 0.05f, 0.06f);
param_442 = _e536;
let _e538 = pgBy_ff((&param_439), (&param_440), (&param_441), (&param_442));
pgShade = _e538;
param_443 = 0i;
let _e539 = pgInk_f((&param_443));
let _e542 = given.uDrone;
let _e546 = pgLime;
pgLime = (_e546 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + _e539), vec3((0.3f * _e542))));
if (_e527 < 0.5f) {
let _e549 = (*p_13);
param_444 = _e549;
let _e550 = pgTank_f((&param_444));
phi_7557_ = _e550;
} else {
let _e551 = (*p_13);
param_445 = _e551;
let _e552 = pgRails_f((&param_445));
phi_7557_ = _e552;
}
let _e554 = phi_7557_;
let _e556 = given.uCue;
let _e557 = (*p_13);
let _e558 = pgFit;
param_446 = 1.6f;
param_447 = 1.3f;
param_448 = (length((_e557 + vec2<f32>((0.3f * _e558), 0.1f))) + (1.1f * _e556));
let _e565 = pgDn_f((&param_446), (&param_447), (&param_448));
param_449 = 4i;
let _e567 = pgInk_f((&param_449));
param_450 = _e554;
param_451 = mix(_e567, vec3<f32>(0.9f, 0.35f, 0.5f), vec3<f32>(0.4f, 0.4f, 0.4f));
param_452 = (0.75f * (_e556 * _e565));
let _e570 = pgDye_f((&param_450), (&param_451), (&param_452));
let _e572 = (*p_13);
let _e573 = pgFit;
param_453 = ((_e570 * 1.6f) * (1f - (0.45f * smoothstep(0.45f, 1.1f, length((_e572 * vec2<f32>((0.8f / max(_e573, 0.6f)), 1.15f)))))));
let _e583 = screenOf_f((&param_453));
return _e583;
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_454: f32;
var phi_7558_: f32;
let _e496 = given.uStand[0u];
param_454 = _e496;
let _e497 = rot_f((&param_454));
let _e498 = (*p_14);
(*p_14) = (_e497 * _e498);
let _e502 = given.uBend[0u];
if (_e502 > 1.5f) {
let _e504 = (6.2831855f / _e502);
let _e505 = (*p_14);
let _e506 = length(_e505);
if (_e506 > 0.00001f) {
let _e509 = (*p_14)[1u];
let _e511 = (*p_14)[0u];
phi_7558_ = atan2(_e509, _e511);
} else {
phi_7558_ = 0f;
}
let _e514 = phi_7558_;
let _e521 = abs(((_e514 - (floor((_e514 / _e504)) * _e504)) - (3.1415927f / _e502)));
(*p_14) = (vec2<f32>(cos(_e521), sin(_e521)) * _e506);
}
let _e528 = given.uBend[1u];
let _e530 = (*p_14);
let _e531 = (*p_14);
let _e536 = (*p_14);
(*p_14) = (_e536 * max(0.2f, (1f + ((0.55f * _e528) * dot(_e530, _e531)))));
let _e540 = given.uBend[2u];
let _e543 = (*p_14)[1u];
let _e546 = given.uTime;
let _e550 = (*p_14)[1u];
let _e558 = (*p_14)[0u];
let _e563 = (*p_14)[0u];
let _e572 = (*p_14);
(*p_14) = (_e572 + (vec2<f32>((sin(((_e543 * 9f) + (_e546 * 0.53f))) + (0.6f * sin(((_e550 * 21f) - (_e546 * 0.71f))))), (sin(((_e558 * 8f) - (_e546 * 0.47f))) + (0.6f * sin(((_e563 * 19f) + (_e546 * 0.67f)))))) * (0.02f * _e540)));
let _e574 = (*p_14);
let _e577 = given.uStand[3u];
let _e581 = given.uStand;
return ((_e574 / vec2(_e577)) + _e581.yz);
}
fn main_1() {
var param_455: vec2<f32>;
var param_456: vec2<f32>;
var param_457: vec3<f32>;
var param_458: vec2<f32>;
var param_459: vec3<f32>;
var param_460: f32;
var param_461: vec3<f32>;
var param_462: vec2<f32>;
var phi_7363_: vec2<f32>;
var phi_7364_: vec3<f32>;
let _e501 = gl_FragCoord_1[0u];
let _e504 = given.uRes[1u];
let _e506 = gl_FragCoord_1[1u];
let _e508 = gl_FragCoord_1;
let _e513 = vec4<f32>(_e501, (_e504 - _e506), _e508.z, _e508.w).xy;
let _e515 = given.uRes;
let _e519 = ((_e513 - (_e515 * 0.5f)) / vec2(_e504));
let _e521 = given.uSize;
let _e524 = (_e519 / vec2((0.5f + _e521)));
let _e526 = given.uWorld;
let _e527 = (_e526 > 0.5f);
phi_7363_ = _e524;
if _e527 {
param_455 = _e524;
let _e528 = worldStand_f((&param_455));
phi_7363_ = _e528;
}
let _e530 = phi_7363_;
param_456 = _e530;
let _e531 = render_f((&param_456));
let _e532 = max(_e531, vec3<f32>(0f, 0f, 0f));
phi_7364_ = _e532;
if _e527 {
param_457 = _e532;
param_458 = _e519;
let _e533 = worldColour_f((&param_457), (&param_458));
phi_7364_ = _e533;
}
let _e535 = phi_7364_;
param_459 = _e535;
let _e537 = given.uHue;
param_460 = _e537;
let _e538 = hueShift_f((&param_459), (&param_460));
param_461 = _e538;
let _e539 = grade_f((&param_461));
let _e541 = given.uTime;
param_462 = (_e513 + vec2((fract(_e541) * 91.7f)));
let _e546 = hash21_f((&param_462));
let _e551 = clamp((_e539 + vec3(((_e546 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e551.x, _e551.y, _e551.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
