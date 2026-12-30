const table_0: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0.04f, 0.5f, 0.2f), vec3<f32>(0.5f, 0.5f, 0.08f), vec3<f32>(0.8f, 0.26f, 0.07f), vec3<f32>(0.4f, 0.06f, 0.28f), vec3<f32>(0.04f, 0.2f, 0.48f));
const table_1: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.5f, 0.06f, 0.46f, 0.9f), vec4<f32>(0.36f, 0.34f, 0.31f, 0f), vec4<f32>(0.42f, 0.12f, 0.3f, 0f), vec4<f32>(0.58f, -0.04f, 0.36f, 0f), vec4<f32>(0.33f, 0.2f, 0.25f, 0f));
const table_2: array<f32, 5> = array<f32, 5>(0.2f, 0.15f, 0.45f, 0.35f, 1.3f);
struct bdBug {
l: vec2<f32>,
ang: f32,
aa: f32,
sp: f32,
open: f32,
hit: f32,
lit: f32,
near: f32,
h: vec4<f32>,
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
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> bdW: vec3<f32>;
var<private> bdWx: vec3<f32>;
var<private> bdWy: vec3<f32>;
var<private> bdKey: vec3<f32>;
var<private> bdSky: vec3<f32>;
var<private> bdSlide: f32;
var<private> bdRoom: vec3<f32>;
var<private> bdFw: vec3<f32>;
var<private> bdRt: vec3<f32>;
var<private> bdUp: vec3<f32>;
var<private> bdRo: vec3<f32>;
var<private> bdFo: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e480 = (*p);
(*p) = fract((_e480 * vec2<f32>(105.354f, 406.228f)));
let _e483 = (*p);
let _e484 = (*p);
let _e487 = (*p);
(*p) = (_e487 + vec2(dot(_e483, (_e484 + vec2<f32>(47.04f, 47.04f)))));
let _e491 = (*p)[0u];
let _e493 = (*p)[1u];
return fract((_e491 * _e493));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e480 = (*c);
let _e488 = (*c)[2u];
let _e492 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e480.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e492)) * _e488);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e482 = (*c_1);
let _e487 = (*c_1);
let _e493 = (*c_1)[2u];
let _e495 = (*c_1)[1u];
let _e498 = mix(vec4<f32>(_e482.z, _e482.y, -1f, 0.6666667f), vec4<f32>(_e487.y, _e487.z, 0f, -0.33333334f), vec4(step(_e493, _e495)));
q = _e498;
let _e501 = (*c_1)[0u];
let _e506 = (*c_1)[0u];
let _e511 = q[0u];
let _e512 = (*c_1)[0u];
r = mix(vec4<f32>(_e498.x, _e498.y, _e498.w, _e501), vec4<f32>(_e506, _e498.y, _e498.z, _e498.x), vec4(step(_e511, _e512)));
let _e517 = r[0u];
let _e519 = r[3u];
let _e521 = r[1u];
let _e523 = (_e517 - min(_e519, _e521));
let _e525 = r[2u];
let _e526 = r[3u];
let _e527 = r[1u];
let _e534 = r[0u];
let _e537 = r[0u];
return vec3<f32>(abs((_e525 + ((_e526 - _e527) / ((6f * _e523) + 0.000001f)))), (_e523 / (_e534 + 0.000001f)), _e537);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6897_: bool;
let _e484 = given.uCalm;
let _e485 = (_e484 <= 0f);
phi_6897_ = _e485;
if _e485 {
let _e487 = given.uPull;
phi_6897_ = (_e487 <= 0f);
}
let _e490 = phi_6897_;
if _e490 {
let _e491 = (*c_2);
return _e491;
}
let _e492 = (*c_2);
param = _e492;
let _e493 = gradeToHsv_f((&param));
h = _e493;
let _e495 = given.uArcMid;
let _e497 = given.uArcWide;
let _e499 = h[0u];
let _e507 = h[1u];
let _e510 = h[2u];
param_1 = vec3<f32>(fract((_e495 + (_e497 * sin((6.2831855f * (_e499 - 0.32f)))))), (_e507 * 0.9f), _e510);
let _e512 = gradeToRgb_f((&param_1));
let _e513 = (*c_2);
let _e515 = given.uPull;
(*c_2) = mix(_e513, _e512, vec3(_e515));
let _e518 = (*c_2);
let _e520 = (*c_2);
(*c_2) = mix(_e520, vec3(dot(_e518, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e484));
let _e524 = min(_e484, 0.5f);
let _e525 = (*c_2);
return ((_e525 * (1f - (0.2f * _e524))) + vec3((0.024f * _e524)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e481 = (*turn);
let _e482 = (_e481 * 6.2831855f);
let _e483 = cos(_e482);
let _e484 = (*c_3);
let _e486 = (*c_3);
let _e491 = (*c_3);
return (((_e484 * _e483) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e486) * sin(_e482))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e491)) * (1f - _e483)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e480 = (*c_4);
return dot(_e480, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7491_: f32;
var phi_7492_: vec3<f32>;
var phi_7493_: f32;
let _e484 = (*c_5);
let _e488 = given.uTouch[0u];
(*c_5) = (min(_e484, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e488)));
let _e492 = (*c_5);
let _e495 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e492, vec3((1f + (select(1.1f, 0.7f, (_e495 < 0f)) * _e495)))), vec3<f32>(0f, 0f, 0f));
let _e503 = (*c_5);
param_2 = _e503;
let _e504 = worldLight_f((&param_2));
let _e507 = given.uTouch[3u];
phi_7491_ = _e504;
if (_e507 > 0f) {
let _e509 = (*c_5);
(*c_5) = max((_e509 + vec3((_e507 * (1f - (2f * min(_e504, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e517 = (*c_5);
param_3 = _e517;
let _e518 = worldLight_f((&param_3));
phi_7491_ = _e518;
}
let _e520 = phi_7491_;
let _e522 = given.uToned;
if (_e522 > 0f) {
let _e524 = clamp(_e520, 0f, 1f);
if (_e524 < 0.5f) {
let _e528 = given.uTones[0i];
let _e531 = given.uTones[1i];
phi_7492_ = mix(_e528, _e531, vec3(smoothstep(0f, 0.5f, _e524)));
} else {
let _e537 = given.uTones[1i];
let _e540 = given.uTones[2i];
phi_7492_ = mix(_e537, _e540, vec3(smoothstep(0.5f, 1f, _e524)));
}
let _e545 = phi_7492_;
let _e546 = (*c_5);
(*c_5) = mix(_e546, _e545, vec3(_e522));
}
let _e549 = (*c_5);
param_4 = _e549;
let _e550 = worldLight_f((&param_4));
let _e552 = (*c_5);
let _e555 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e550), _e552, vec3((1f + (select(1.2f, 1f, (_e555 < 0f)) * _e555)))), vec3<f32>(0f, 0f, 0f));
let _e565 = given.uMist[3u];
if (_e565 > 0f) {
let _e568 = (*p_1)[1u];
let _e570 = clamp((0.5f + _e568), 0f, 1f);
let _e572 = given.uMistFrom;
if (_e572 < 0f) {
phi_7493_ = mix(1f, (1f - _e570), -(_e572));
} else {
phi_7493_ = mix(1f, _e570, _e572);
}
let _e579 = phi_7493_;
let _e580 = (*c_5);
let _e582 = given.uMist;
(*c_5) = mix(_e580, _e582.xyz, vec3(clamp((_e565 * mix(1f, (1.4f * _e579), abs(_e572))), 0f, 1f)));
}
let _e591 = (*c_5);
let _e593 = given.uEdge;
let _e594 = (*p_1);
return (_e591 * (1f - (_e593 * smoothstep(0.3f, 1.05f, length((_e594 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e480 = (*light);
(*light) = max(_e480, vec3<f32>(0f, 0f, 0f));
let _e482 = (*light);
let _e483 = (*light);
let _e487 = (*light);
(*light) = ((_e482 * (vec3<f32>(1f, 1f, 1f) + (_e483 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e487));
let _e490 = (*light);
return pow(_e490, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e480 = (*n);
return fract((sin((_e480 * 127.1f)) * 43758.547f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e480 = (*x);
let _e482 = (clamp(_e480, 0f, 1f) * 15f);
let _e484 = i32(floor(_e482));
let _e487 = given.uBands[_e484];
let _e492 = given.uBands[min((_e484 + 1i), 15i)];
return mix(_e487, _e492, fract(_e482));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_352_: bool;
var phi_359_: bool;
var phi_366_: bool;
let _e481 = (*uv)[0u];
let _e482 = (_e481 < 0f);
phi_352_ = _e482;
if !(_e482) {
let _e484 = (*uv)[0u];
phi_352_ = (_e484 > 1f);
}
let _e487 = phi_352_;
phi_359_ = _e487;
if !(_e487) {
let _e490 = (*uv)[1u];
phi_359_ = (_e490 < 0f);
}
let _e493 = phi_359_;
phi_366_ = _e493;
if !(_e493) {
let _e496 = (*uv)[1u];
phi_366_ = (_e496 > 1f);
}
let _e499 = phi_366_;
if _e499 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e500 = (*uv);
let _e501 = textureSample(uMapT, uMapS, _e500);
return _e501;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e482 = (*p_2);
param_5 = _e482;
let _e483 = hash21_f((&param_5));
let _e484 = (*p_2);
param_6 = ((_e484 + vec2(_e483)) + vec2<f32>(17.3f, 17.3f));
let _e488 = hash21_f((&param_6));
return vec2<f32>(_e483, _e488);
}
fn bdO_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e482 = (*a);
let _e483 = (*b);
let _e484 = (*x_1);
return (1f - smoothstep(_e482, _e483, _e484));
}
fn bdPane_f(r_1: ptr<function, vec3<f32>>, s: ptr<function, f32>) -> f32 {
var w: vec2<f32>;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
let _e488 = (*r_1);
let _e489 = bdW;
let _e490 = dot(_e488, _e489);
if (_e490 < 0.08f) {
return 0f;
}
let _e492 = (*r_1);
let _e493 = bdWx;
let _e495 = (*r_1);
let _e496 = bdWy;
w = (vec2<f32>(dot(_e492, _e493), dot(_e495, _e496)) / vec2(_e490));
let _e501 = (*s);
let _e503 = (*s);
let _e506 = w[0u];
param_7 = (0.4f - _e501);
param_8 = (0.4f + _e503);
param_9 = abs(_e506);
let _e508 = bdO_f((&param_7), (&param_8), (&param_9));
let _e509 = (*s);
let _e511 = (*s);
let _e514 = w[1u];
param_10 = (0.5f - _e509);
param_11 = (0.5f + _e511);
param_12 = abs(_e514);
let _e516 = bdO_f((&param_10), (&param_11), (&param_12));
let _e518 = (*s);
let _e520 = w[0u];
let _e524 = (*s);
let _e526 = w[1u];
let _e532 = (*s);
return ((_e508 * _e516) * mix(1f, (smoothstep(0f, (0.05f + _e518), (abs(_e520) - 0.005f)) * smoothstep(0f, (0.05f + _e524), (abs((_e526 - 0.12f)) - 0.005f))), (0.75f / (1f + (6f * _e532)))));
}
fn bdEnv_f(r_2: ptr<function, vec3<f32>>, s_1: ptr<function, f32>) -> vec3<f32> {
var param_13: vec3<f32>;
var param_14: f32;
let _e483 = (*r_2);
let _e484 = bdW;
let _e488 = clamp((0.5f + (0.5f * dot(_e483, _e484))), 0f, 1f);
let _e489 = bdRoom;
let _e490 = bdSky;
let _e495 = (*r_2)[1u];
let _e499 = bdKey;
let _e506 = bdKey;
let _e508 = given.uPad;
let _e512 = (*r_2);
param_13 = _e512;
let _e513 = (*s_1);
param_14 = _e513;
let _e514 = bdPane_f((&param_13), (&param_14));
return ((mix(_e489, (_e490 * (0.25f + (1.9f * _e488))), vec3(smoothstep(-0.5f, 0.35f, _e495))) + (((((_e499 * 0.55f) * _e488) * _e488) * _e488) * _e488)) + ((_e506 * (2.1f + (0.9f * _e508))) * _e514));
}
fn bdFilm_f(x_2: ptr<function, f32>) -> vec3<f32> {
let _e482 = (*x_2);
(*x_2) = (fract(_e482) * 5f);
let _e485 = (*x_2);
let _e488 = i32(min(floor(_e485), 4f));
let _e490 = table_0[_e488];
let _e491 = (_e488 + 1i);
let _e500 = table_0[(_e491 - (i32(floor((f32(_e491) / f32(5i)))) * 5i))];
let _e501 = (*x_2);
return mix(_e490, _e500, vec3(smoothstep(0f, 1f, fract(_e501))));
}
fn bdSeg_f(p_3: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e482 = (*a_1);
let _e483 = (*p_3);
(*p_3) = (_e483 - _e482);
let _e485 = (*a_1);
let _e486 = (*b_1);
(*b_1) = (_e486 - _e485);
let _e488 = (*p_3);
let _e489 = (*b_1);
let _e490 = (*p_3);
let _e491 = (*b_1);
let _e493 = (*b_1);
let _e494 = (*b_1);
return length((_e488 - (_e489 * clamp((dot(_e490, _e491) / (dot(_e493, _e494) + 0.000001f)), 0f, 1f))));
}
fn bdLeg_f(p_4: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>) -> f32 {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e489 = (*p_4);
param_15 = _e489;
let _e490 = (*a_2);
param_16 = _e490;
let _e491 = (*b_2);
param_17 = _e491;
let _e492 = bdSeg_f((&param_15), (&param_16), (&param_17));
let _e493 = (*p_4);
param_18 = _e493;
let _e494 = (*b_2);
param_19 = _e494;
let _e495 = (*c_6);
param_20 = _e495;
let _e496 = bdSeg_f((&param_18), (&param_19), (&param_20));
return min(_e492, _e496);
}
fn bdSee_f(q_1: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e480 = bdRo;
let _e481 = (*q_1);
(*q_1) = (_e481 - _e480);
let _e483 = bdFo;
let _e484 = (*q_1);
let _e485 = bdRt;
let _e487 = (*q_1);
let _e488 = bdUp;
let _e492 = (*q_1);
let _e493 = bdFw;
return ((vec2<f32>(dot(_e484, _e485), dot(_e487, _e488)) * _e483) / vec2(max(dot(_e492, _e493), 0.05f)));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e480 = (*a_3);
let _e481 = cos(_e480);
let _e482 = (*a_3);
let _e483 = sin(_e482);
return mat2x2<f32>(vec2<f32>(_e481, -(_e483)), vec2<f32>(_e483, _e481));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
let _e485 = (*p_5);
let _e486 = floor(_e485);
let _e487 = (*p_5);
let _e488 = fract(_e487);
f = ((_e488 * _e488) * (vec2<f32>(3f, 3f) - (_e488 * 2f)));
param_21 = _e486;
let _e493 = hash21_f((&param_21));
param_22 = (_e486 + vec2<f32>(1f, 0f));
let _e495 = hash21_f((&param_22));
let _e497 = f[0u];
param_23 = (_e486 + vec2<f32>(0f, 1f));
let _e500 = hash21_f((&param_23));
param_24 = (_e486 + vec2<f32>(1f, 1f));
let _e502 = hash21_f((&param_24));
let _e503 = f[0u];
let _e506 = f[1u];
return mix(mix(_e493, _e495, _e497), mix(_e500, _e502, _e503), _e506);
}
fn bdBehind_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_25: vec3<f32>;
var param_26: f32;
var q_2: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var q_3: vec2<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var h_1: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var phi_7458_: vec3<f32>;
var phi_7459_: vec3<f32>;
var phi_7456_: f32;
var local: vec3<f32>;
var phi_7461_: vec3<f32>;
var phi_7460_: vec3<f32>;
var local_1: vec3<f32>;
let _e505 = bdSky;
let _e508 = (*rd)[1u];
let _e512 = bdKey;
let _e515 = given.uSpace;
let _e518 = (*rd);
param_25 = _e518;
param_26 = (0.06f + (0.1f * _e515));
let _e519 = bdPane_f((&param_25), (&param_26));
let _e521 = given.uCue;
let _e525 = (*rd);
let _e526 = bdW;
let _e535 = (mix(vec3<f32>(0.02f, 0.013f, 0.009f), (_e505 * vec3<f32>(0.2f, 0.16f, 0.13f)), vec3(smoothstep(-0.2f, 0.6f, _e508))) + ((_e512 * vec3<f32>(0.8f, 0.95f, 1.2f)) * ((_e519 * (0.6f + (0.35f * _e521))) + (0.07f * pow(clamp((0.5f + (0.5f * dot(_e525, _e526))), 0f, 1f), 8f)))));
let _e536 = (*rd)[1u];
phi_7458_ = _e535;
if (_e536 < -0.02f) {
let _e538 = bdRo;
let _e540 = (*rd);
let _e542 = (*rd)[1u];
let _e546 = bdRo[1u];
let _e549 = (_e538.xz - ((_e540.xz / vec2(_e542)) * (_e546 + 0.75f)));
q_2 = _e549;
let _e552 = exp((-0.24f * length(_e549)));
let _e555 = given.uOwn[1i];
let _e562 = bdKey;
let _e564 = bdSky;
let _e568 = q_2[0u];
let _e571 = q_2[1u];
let _e572 = q_2[0u];
let _e576 = vec2<f32>((_e568 * 0.6666667f), ((_e571 + (0.3f * _e572)) * 0.5263158f));
let _e578 = fract(_e576);
param_27 = (floor(_e576) + vec2<f32>(5f, 5f));
let _e581 = hash21_f((&param_27));
param_28 = 0.1f;
param_29 = 0.42f;
param_30 = length(((_e578 - vec2<f32>(0.6f, 0.45f)) * vec2<f32>(1f, 0.8f)));
let _e587 = bdO_f((&param_28), (&param_29), (&param_30));
param_31 = _e581;
let _e591 = bdFilm_f((&param_31));
param_32 = 0f;
param_33 = 0.16f;
param_34 = length((_e578 - vec2<f32>(0.42000002f, 0.6f)));
let _e594 = bdO_f((&param_32), (&param_33), (&param_34));
let _e598 = bdKey;
let _e599 = bdSky;
param_35 = 0.06f;
param_36 = 0.42f;
param_37 = length(((_e578 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 0.8f)));
let _e602 = bdO_f((&param_35), (&param_36), (&param_37));
let _e608 = (*rd)[1u];
phi_7458_ = mix(_e535, (((mix(((mix(vec3<f32>(0.5f, 0.42f, 0.28f), mix(vec3<f32>(0.03f, 0.04f, 0.06f), vec3<f32>(0.1f, 0.18f, 0.13f), vec3(step(0f, _e555))), vec3(abs(_e555))) * ((_e562 * 0.75f) + _e564)) * (1f - (0.6f * _e587))), ((_e591 * (0.12f + (0.6f * _e594))) * (_e598 + _e599)), vec3(_e602)) * _e552) * _e552) * 1.3f), vec3(smoothstep(0.02f, 0.25f, -(_e608))));
}
let _e614 = phi_7458_;
let _e617 = given.uOwn[7i];
if (_e617 < 0f) {
let _e619 = (*rd)[1u];
let _e622 = (*rd)[0u];
let _e628 = (*rd)[0u];
let _e633 = (*rd);
let _e634 = bdW;
let _e635 = dot(_e633, _e634);
let _e636 = bdKey;
let _e637 = (*rd)[1u];
let _e642 = bdKey;
let _e654 = bdRo;
let _e656 = (*rd);
let _e658 = (*rd)[1u];
let _e663 = bdRo[1u];
let _e666 = (_e654.xz - ((_e656.xz / vec2(min(_e658, -0.03f))) * (_e663 + 0.75f)));
q_3 = _e666;
let _e667 = bdKey;
let _e673 = q_3[1u];
param_38 = (_e666 * 0.8f);
let _e676 = noise_f((&param_38));
let _e683 = bdSky;
param_39 = -0.012f;
param_40 = 0.012f;
param_41 = (((_e619 + 0.03f) - (0.05f * sin(((_e622 * 2.3f) + 0.6f)))) - (0.02f * sin((_e628 * 5.1f))));
let _e687 = bdO_f((&param_39), (&param_40), (&param_41));
phi_7460_ = mix(_e614, mix((((_e636 * mix(vec3<f32>(1f, 0.72f, 0.46f), vec3<f32>(0.42f, 0.5f, 0.62f), vec3(smoothstep(0f, 0.7f, _e637)))) + (_e642 * ((0.5f * pow(clamp(_e635, 0f, 1f), 30f)) + ((2f * smoothstep(0.988f, 0.993f, _e635)) * (0.7f + (0.4f * _e521)))))) * 0.8f), (vec3<f32>(0.75f, 0.46f, 0.24f) * ((_e667 * (0.35f + ((0.35f * exp((-0.12f * dot(_e666, _e666)))) * sin(((_e673 * 5f) + (4f * _e676)))))) + _e683)), vec3(_e687)), vec3(max(-(_e617), 0f)));
} else {
phi_7461_ = _e614;
if (_e617 > 0f) {
let _e695 = bdKey;
let _e696 = bdSky;
let _e699 = (*rd)[1u];
let _e701 = (*rd)[0u];
phi_7459_ = mix(vec3<f32>(0.02f, 0.06f, 0.02f), (vec3<f32>(0.3f, 0.45f, 0.12f) * (_e695 + _e696)), vec3(smoothstep(-0.4f, 0.9f, (_e699 + (0.4f * _e701)))));
phi_7456_ = 0f;
loop {
let _e708 = phi_7459_;
let _e710 = phi_7456_;
local = _e708;
if (_e710 < 3f) {
param_42 = (_e710 * 1.1f);
let _e713 = rot_f((&param_42));
let _e714 = (*rd);
let _e725 = given.uTime;
let _e731 = ((((_e713 * _e714.xy) / vec2((0.16f + (0.07f * _e710)))) + vec2((7f * _e710))) + vec2((0.03f * sin(((_e725 * 0.1f) + _e710)))));
let _e732 = floor(_e731);
param_43 = (_e732 + vec2((_e710 * 9f)));
let _e736 = hash22_f((&param_43));
h_1 = _e736;
let _e737 = bdKey;
let _e739 = h_1[0u];
param_44 = 0.3f;
param_45 = 0.4f;
param_46 = length((((_e731 - _e732) - vec2<f32>(0.35f, 0.35f)) - (_e736 * 0.3f)));
let _e749 = bdO_f((&param_44), (&param_45), (&param_46));
let _e752 = h_1[1u];
let _e755 = (*rd)[1u];
local_1 = (_e708 + (((((_e737 * mix(vec3<f32>(0.2f, 0.4f, 0.08f), vec3<f32>(0.8f, 0.85f, 0.4f), vec3(_e739))) * 0.3f) * _e749) * step(0.5f, _e752)) * clamp((0.6f + _e755), 0f, 1f)));
continue;
} else {
break;
}
continuing {
let _e773 = local_1;
phi_7459_ = _e773;
phi_7456_ = (_e710 + 1f);
}
}
let _e764 = local;
phi_7461_ = mix(_e614, _e764, vec3(max(_e617, 0f)));
}
let _e767 = phi_7461_;
phi_7460_ = _e767;
}
let _e769 = phi_7460_;
return _e769;
}
fn bdEye_f(ta: ptr<function, vec3<f32>>, pitch: ptr<function, f32>, yaw: ptr<function, f32>, dist: ptr<function, f32>, fo: ptr<function, f32>) {
let _e484 = (*yaw);
let _e486 = (*pitch);
let _e489 = (*pitch);
let _e492 = (*yaw);
let _e494 = (*pitch);
bdFw = vec3<f32>((sin(_e484) * cos(_e486)), -(sin(_e489)), (cos(_e492) * cos(_e494)));
let _e498 = bdFw;
bdRt = normalize(cross(vec3<f32>(0f, 1f, 0f), _e498));
let _e501 = bdFw;
let _e502 = bdRt;
bdUp = cross(_e501, _e502);
let _e504 = (*ta);
let _e505 = bdFw;
let _e506 = (*dist);
bdRo = (_e504 - (_e505 * _e506));
let _e509 = (*fo);
bdFo = _e509;
return;
}
fn bdLight_f(w_1: ptr<function, vec3<f32>>) {
let _e482 = given.uOwn[0i];
let _e484 = max(-(_e482), 0f);
let _e485 = max(_e482, 0f);
let _e486 = (*w_1);
(*w_1) = mix(_e486, vec3<f32>(1.1f, 0.55f, 0.3f), vec3((0.8f * _e484)));
let _e490 = (*w_1);
bdW = normalize(_e490);
let _e492 = bdW;
bdWx = normalize(cross(vec3<f32>(0f, 1f, 0f), _e492));
let _e495 = bdW;
let _e496 = bdWx;
bdWy = cross(_e495, _e496);
let _e498 = vec3(_e484);
let _e500 = vec3(_e485);
let _e503 = given.uPad;
let _e507 = given.uLevel;
bdKey = ((mix(mix(vec3<f32>(0.93f, 0.98f, 1.06f), vec3<f32>(1.15f, 0.66f, 0.3f), _e498), vec3<f32>(1.2f, 0.92f, 0.78f), _e500) * ((0.92f + (0.28f * _e503)) + (0.12f * _e507))) * ((1f - (0.35f * _e484)) + (0.35f * _e485)));
bdSky = mix(mix(vec3<f32>(0.13f, 0.15f, 0.19f), vec3<f32>(0.05f, 0.05f, 0.08f), _e498), vec3<f32>(0.3f, 0.29f, 0.31f), _e500);
let _e519 = given.uTime;
let _e529 = given.uDrone;
bdSlide = (((0.05f * sin((_e519 * 0.043f))) + (0.04f * sin(((_e519 * 0.11f) + 1f)))) + (0.26f * _e529));
return;
}
fn bdBack_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_47: vec3<f32>;
var ax: vec3<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var pp: vec2<f32>;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: f32;
var q_4: vec3<f32>;
var ev: vec3<f32>;
var h_2: vec4<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var foot: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var r_3: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var ti: vec2<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var h2_: vec2<f32>;
var param_92: vec2<f32>;
var m: vec4<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var hue: vec3<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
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
var param_116: f32;
var param_117: f32;
var phi_7487_: vec3<f32>;
var phi_7486_: vec3<f32>;
var phi_7475_: f32;
var phi_7462_: f32;
var phi_7463_: vec3<f32>;
var phi_7464_: vec3<f32>;
var phi_7467_: f32;
var phi_7470_: vec3<f32>;
var phi_7479_: vec3<f32>;
var phi_7488_: vec3<f32>;
let _e564 = given.uRes[1u];
let _e565 = (1f / _e564);
let _e568 = given.uOwn[1i];
let _e571 = given.uOwn[3i];
let _e574 = given.uOwn[4i];
let _e577 = given.uOwn[5i];
bdRoom = vec3<f32>(0.1f, 0.07f, 0.035f);
let _e580 = given.uOwn[7i];
param_47 = normalize(vec3<f32>(-0.5f, (0.42f - (0.25f * max(-(_e580), 0f))), 0.8f));
bdLight_f((&param_47));
let _e592 = mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.72f, 0.9f, 1.5f), vec3<f32>(1.08f, 1.18f, 0.72f), vec3((_e574 < 0f))), vec3(abs(_e574)));
let _e593 = (vec3<f32>(1f, 0.64f, 1.9f) * _e592);
ax = _e593;
let _e595 = ax[1u];
let _e604 = given.uTime;
param_48 = vec3<f32>(0.16f, (0.62f * _e595), -0.35f);
param_49 = (0.37f - ((0.2f * _e577) * select(2.4f, 1f, (_e577 > 0f))));
param_50 = (-0.34f + (0.02f * sin((_e604 * 0.037f))));
param_51 = (1.1f + (0.15f * _e577));
param_52 = 1.05f;
bdEye_f((&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
param_53 = 0.14f;
let _e611 = rot_f((&param_53));
let _e612 = (*p_6);
let _e613 = (_e611 * _e612);
pp = _e613;
let _e614 = bdFw;
let _e615 = bdFo;
let _e617 = bdRt;
let _e619 = pp[0u];
let _e622 = bdUp;
let _e624 = pp[1u];
let _e627 = normalize((((_e614 * _e615) + (_e617 * _e619)) + (_e622 * _e624)));
let _e628 = bdRo;
let _e629 = (_e628 / _e593);
let _e630 = (_e627 / _e593);
let _e631 = dot(_e630, _e630);
let _e632 = dot(_e629, _e630);
let _e637 = ((_e632 * _e632) - (_e631 * (dot(_e629, _e629) - 1f)));
let _e643 = (_e637 / ((_e631 * 0.004f) + ((abs(_e632) * _e565) * 2f)));
phi_7486_ = vec3<f32>(0f, 0f, 0f);
if ((_e643 < 1f) || (_e632 > 0f)) {
param_54 = _e627;
let _e647 = bdBehind_f((&param_54));
let _e649 = ax[2u];
let _e651 = vec3<f32>(0f, -0.06f, (_e649 + 0.28f));
let _e652 = (_e592 * vec3<f32>(0.8f, 0.7168f, 0.684f));
param_55 = (_e651 + vec3<f32>(0.24f, 0.55f, 0.5f));
let _e654 = bdSee_f((&param_55));
param_56 = (_e651 + vec3<f32>(0.66f, 0.78f, 0.6f));
let _e656 = bdSee_f((&param_56));
param_57 = (_e651 + vec3<f32>(1.3f, (0.66f + (0.03f * sin((_e604 * 0.3f)))), 0.4f));
let _e663 = bdSee_f((&param_57));
param_58 = (_e651 + vec3<f32>(-0.24f, 0.55f, 0.5f));
let _e665 = bdSee_f((&param_58));
param_59 = (_e651 + vec3<f32>(-0.55f, 0.84f, 0.6f));
let _e667 = bdSee_f((&param_59));
param_60 = (_e651 + vec3<f32>(-1.2f, (0.86f + (0.03f * sin(((_e604 * 0.27f) + 2f)))), 0.6f));
let _e675 = bdSee_f((&param_60));
param_61 = _e613;
param_62 = _e654;
param_63 = _e656;
param_64 = _e663;
let _e676 = bdLeg_f((&param_61), (&param_62), (&param_63), (&param_64));
param_65 = _e613;
param_66 = _e665;
param_67 = _e667;
param_68 = _e675;
let _e677 = bdLeg_f((&param_65), (&param_66), (&param_67), (&param_68));
param_69 = _e613;
param_70 = mix(_e656, _e663, vec2<f32>(0.8f, 0.8f));
param_71 = _e663;
let _e680 = bdSeg_f((&param_69), (&param_70), (&param_71));
param_72 = _e613;
param_73 = mix(_e667, _e675, vec2<f32>(0.8f, 0.8f));
param_74 = _e675;
let _e682 = bdSeg_f((&param_72), (&param_73), (&param_74));
let _e686 = bdSky;
param_75 = 0.001f;
param_76 = 0.014f;
param_77 = min(min(_e676, _e677), (min(_e680, _e682) - 0.006f));
let _e689 = bdO_f((&param_75), (&param_76), (&param_77));
let _e692 = mix(_e647, (vec3<f32>(0.012f, 0.011f, 0.012f) + (_e686 * 0.1f)), vec3((0.85f * _e689)));
let _e693 = bdRo;
let _e695 = ((_e693 - _e651) / _e652);
let _e696 = (_e627 / _e652);
let _e697 = dot(_e696, _e696);
let _e698 = dot(_e695, _e696);
let _e703 = ((_e698 * _e698) - (_e697 * (dot(_e695, _e695) - 1f)));
let _e705 = smoothstep(-0.01f, 0.06f, (_e703 / _e697));
phi_7487_ = _e692;
if ((_e705 > 0f) && (_e698 < 0f)) {
let _e717 = normalize(((_e695 + (_e696 * ((-(_e698) - sqrt(max(_e703, 0f))) / _e697))) / _e652));
let _e721 = (1f - clamp(-(dot(_e717, _e627)), 0f, 1f));
let _e724 = bdSlide;
param_78 = (((-0.02f + (0.3f * _e721)) + (0.6f * _e724)) + (select(0.36f, 0.3f, (_e568 < 0f)) * _e568));
let _e731 = bdFilm_f((&param_78));
param_79 = reflect(_e627, _e717);
param_80 = 0.1f;
let _e733 = bdEnv_f((&param_79), (&param_80));
let _e735 = bdSky;
let _e740 = bdW;
phi_7487_ = mix(_e692, (((_e731 * _e733) + ((_e735 * 2f) * pow(_e721, 3f))) * (0.15f + (0.6f * smoothstep(-0.2f, 0.9f, dot(_e717, _e740))))), vec3(_e705));
}
let _e749 = phi_7487_;
phi_7486_ = _e749;
}
let _e751 = phi_7486_;
phi_7488_ = _e751;
if ((_e637 > 0f) && (_e632 < 0f)) {
let _e758 = ((-(_e632) - sqrt(_e637)) / _e631);
let _e760 = (_e629 + (_e630 * _e758));
q_4 = _e760;
let _e762 = q_4[2u];
let _e764 = asin(clamp(_e762, -1f, 1f));
let _e766 = q_4[0u];
let _e768 = q_4[1u];
let _e770 = atan2(_e766, (_e768 + 0.00001f));
let _e772 = max(cos(_e764), 0.02f);
let _e774 = normalize((_e760 / _e593));
let _e776 = ax[0u];
let _e779 = ax[1u];
let _e784 = normalize(vec3<f32>((_e776 * cos(_e770)), (-(_e779) * sin(_e770)), 0f));
let _e786 = normalize(cross(_e774, _e784));
ev = _e786;
let _e788 = ev[2u];
ev = (_e786 * select(1f, -1f, (_e788 < 0f)));
let _e794 = given.uOwn[2i];
let _e796 = exp2((0.6f * _e794));
let _e797 = (0.082f / _e796);
let _e798 = (0.05f / _e796);
let _e800 = select(1f, -1f, (_e770 < 0f));
let _e801 = abs(_e770);
let _e802 = (_e801 / _e797);
let _e803 = floor(_e802);
let _e804 = (_e802 - _e803);
let _e805 = (_e804 - 0.5f);
let _e815 = (_e764 / _e798);
let _e816 = (_e815 + (((_e803 - (floor((_e803 / 2f)) * 2f)) * 0.5f) + (0.2f * sin((_e803 * 1.7f)))));
let _e817 = floor(_e816);
param_81 = vec2<f32>((_e803 + (40f * _e800)), _e817);
let _e823 = hash22_f((&param_81));
let _e824 = (_e803 * _e800);
param_82 = vec2<f32>(_e817, (_e824 + 9f));
let _e827 = hash22_f((&param_82));
let _e832 = vec4<f32>(_e823.x, _e823.y, _e827.x, _e827.y);
h_2 = _e832;
let _e833 = (_e758 * _e565);
let _e834 = bdFo;
let _e836 = ax[0u];
let _e840 = bdFo;
let _e843 = ax[2u];
let _e848 = dot(_e774, -(_e627));
foot = vec2<f32>(((_e833 / _e834) / ((_e797 * _e836) * _e772)), (((_e833 / _e840) / ((_e798 * _e843) * _e772)) / max(_e848, 0.12f)));
let _e853 = foot[0u];
let _e855 = foot[1u];
let _e856 = max(_e853, _e855);
param_83 = 0.25f;
param_84 = 0.7f;
param_85 = _e856;
let _e857 = bdO_f((&param_83), (&param_84), (&param_85));
let _e859 = (_e857 * step(0.5f, _e803));
let _e864 = (vec2<f32>(_e805, ((_e816 - _e817) - 0.5f)) - ((_e832.xy - vec2<f32>(0.5f, 0.5f)) * 0.12f));
r_3 = _e864;
let _e865 = q_4[2u];
let _e868 = clamp((0.5f + (0.6f * _e865)), 0f, 1f);
let _e871 = given.uOwn[6i];
let _e876 = smoothstep(0f, 0.2f, ((1.2f * max(-(_e871), 0f)) - _e868));
let _e880 = smoothstep(0f, 0.2f, ((1.2f * max(_e871, 0f)) - _e868));
let _e882 = h_2[2u];
let _e884 = (0.25f + (0.07f * _e882));
let _e886 = max(-(_e571), 0f);
let _e889 = max(_e571, 0f);
let _e895 = (((1f - (_e886 * 0.9f)) * (1f + (0.5f * _e889))) * (1f - (1.9f * _e876)));
let _e898 = mix(_e884, min((_e884 * 1.45f), 0.44f), _e876);
let _e901 = (length((_e864 * vec2<f32>(1f, 0.9f))) / _e898);
let _e902 = (1.2f * _e856);
param_86 = (0.95f - _e902);
param_87 = (_e902 + 1.12f);
param_88 = _e901;
let _e907 = bdO_f((&param_86), (&param_87), (&param_88));
let _e909 = (1f - _e880);
let _e910 = ((_e907 * _e859) * _e909);
ti = vec2<f32>(_e824, 0f);
let _e919 = (_e871 > 0f);
phi_7475_ = 1f;
phi_7462_ = 0f;
if _e919 {
let _e921 = ((_e770 / _e797) * 0.8f);
let _e922 = floor(_e921);
let _e931 = ((_e921 - _e922) - 0.5f);
let _e934 = (((_e815 * 0.55f) + (0.5f * (_e922 - (floor((_e922 / 2f)) * 2f)))) - ((1.3f * _e931) * _e931));
ti = vec2<f32>(_e922, floor(_e934));
let _e938 = ti[1u];
let _e939 = (_e934 - _e938);
phi_7475_ = (smoothstep(0f, (0.2f + _e856), _e939) * smoothstep(0f, (0.1f + _e856), (0.5f - abs(_e931))));
phi_7462_ = _e939;
}
let _e948 = phi_7475_;
let _e950 = phi_7462_;
let _e953 = (_e784 * _e800);
param_89 = 0.2f;
param_90 = 0.6f;
let _e961 = foot[0u];
param_91 = _e961;
let _e962 = bdO_f((&param_89), (&param_90), (&param_91));
let _e967 = r_3[0u];
let _e969 = ev;
let _e971 = r_3[1u];
let _e974 = vec3(_e898);
let _e979 = r_3[0u];
let _e981 = r_3[1u];
let _e988 = (((_e774 + (_e953 * (((((0.5f - _e804) * 2f) * (0.2f + (0.75f * _e889))) * (1f - ((4f * _e805) * _e805))) * _e962))) - (((((_e953 * _e967) + (_e969 * _e971)) / _e974) * _e910) * _e895)) + ((((((_e953 * _e979) + (_e969 * _e981)) / _e974) * ((exp((((1.15f - _e901) * (_e901 - 1.15f)) * 22f)) * _e859) * _e909)) * 0.35f) * _e895));
phi_7463_ = _e988;
if _e919 {
let _e989 = ti;
param_92 = (_e989 + vec2<f32>(3f, 3f));
let _e991 = hash22_f((&param_92));
h2_ = _e991;
let _e992 = ev;
let _e997 = h2_[0u];
phi_7463_ = (_e988 + (((_e992 * (0.32f - (0.6f * _e950))) + ((_e784 * (_e997 - 0.5f)) * 0.35f)) * _e880));
}
let _e1005 = phi_7463_;
let _e1006 = normalize(_e1005);
let _e1016 = q_4[2u];
param_93 = vec2<f32>(clamp((0.5f + (0.62f * _e770)), 0f, 1f), (0.455f - (0.375f * _e1016)));
let _e1020 = piece_f((&param_93));
m = _e1020;
param_94 = clamp((_e801 * 0.7692308f), 0f, 1f);
let _e1023 = band_f((&param_94));
let _e1025 = given.uEnergy;
let _e1026 = (_e1023 * _e1025);
let _e1028 = m[3u];
let _e1032 = clamp((_e1028 * (0.6f + (0.6f * _e1025))), 0f, 1f);
let _e1033 = m[3u];
if (_e1033 > 0.004f) {
let _e1036 = m[3u];
phi_7464_ = (_e1020.xyz / vec3(_e1036));
} else {
let _e1041 = given.uKind[0i];
phi_7464_ = _e1041;
}
let _e1043 = phi_7464_;
hue = _e1043;
let _e1045 = hue[0u];
let _e1047 = hue[1u];
let _e1050 = hue[2u];
hue = (_e1043 / vec3(max(max(_e1045, _e1047), max(_e1050, 0.05f))));
let _e1058 = bdSlide;
let _e1067 = clamp(_e895, 0f, 1f);
let _e1068 = (_e910 * _e1067);
let _e1070 = h_2[3u];
let _e1078 = (((((-0.06f + (0.22f * (1f - clamp(-(dot(_e774, _e627)), 0f, 1f)))) + (0.6f * _e1058)) + (0.09f * sin(((_e770 * 1.3f) + (_e764 * 2f))))) + (_e1068 * (0.05f + (0.3f * _e1070)))) + (select(0.36f, 0.3f, (_e568 < 0f)) * _e568));
phi_7467_ = _e1078;
if _e919 {
let _e1079 = ti;
param_95 = (_e1079 + vec2<f32>(9f, 9f));
let _e1081 = hash21_f((&param_95));
phi_7467_ = (_e1078 + (_e880 * ((0.2f * _e1081) + (0.12f * _e950))));
}
let _e1088 = phi_7467_;
param_96 = _e1088;
let _e1089 = bdFilm_f((&param_96));
let _e1092 = (_e1089 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e1089 * 0.9f)));
let _e1095 = given.uTone;
param_97 = reflect(_e627, _e1006);
param_98 = ((0.12f - (0.06f * _e1095)) + (0.3f * clamp(_e856, 0f, 1f)));
let _e1101 = bdEnv_f((&param_97), (&param_98));
let _e1102 = bdW;
let _e1105 = (0.1f + smoothstep(-0.35f, 0.8f, dot(_e1006, _e1102)));
param_99 = 0.08f;
param_100 = 0.26f;
param_101 = length((fract(vec2<f32>((_e802 * 3f), (_e816 * 3f))) - vec2<f32>(0.5f, 0.5f)));
let _e1112 = bdO_f((&param_99), (&param_100), (&param_101));
let _e1113 = (1f - _e910);
param_102 = 0.06f;
param_103 = 0.2f;
param_104 = _e856;
let _e1115 = bdO_f((&param_102), (&param_103), (&param_104));
let _e1117 = (_e1101 * _e1105);
let _e1119 = bdSky;
let _e1124 = given.uTexture;
let _e1137 = bdW;
let _e1141 = clamp((0.5f + (0.9f * dot((_e1006 - _e774), _e1137))), 0f, 1f);
let _e1142 = bdW;
let _e1145 = ev;
let _e1146 = bdW;
let _e1148 = vec2<f32>((dot(_e784, _e1142) * _e800), dot(_e1145, _e1146));
let _e1166 = hue;
let _e1173 = ((_e1092 + vec3<f32>(0.02f, 0.02f, 0.02f)) * _e1026);
let _e1177 = given.uKeys;
let _e1183 = (((((_e1092 * ((_e1117 * 1.2f) + (_e1119 * 0.2f))) * (1f - ((0.2f + (0.6f * _e1124)) * ((_e1112 * _e1113) * _e1115)))) + (_e1117 * (0.01f + (0.5f * pow((1f - clamp(-(dot(_e1006, _e627)), 0f, 1f)), 4f))))) * (1f - (_e1068 * (0.9f - ((0.6f * _e1141) * _e1141))))) + (((((mix(vec3<f32>(1f, 0.3f, 0.05f), ((_e1166 * _e1166) * _e1166), vec3<f32>(0.75f, 0.75f, 0.75f)) * _e1032) * 1.9f) + (_e1173 * 2.2f)) + (vec3<f32>(1f, 0.4f, 0.1f) * ((_e1177 * 0.5f) + 0.06f))) * (((_e910 * clamp((_e895 + 0.2f), 0f, 1f)) * clamp((1.2f - _e901), 0f, 1f)) * (0.05f + (((1.25f * _e1141) * _e1141) * _e1141)))));
phi_7470_ = _e1183;
if (_e871 < 0f) {
param_105 = 0.9f;
param_106 = 1.8f;
param_107 = _e901;
let _e1187 = bdO_f((&param_105), (&param_106), (&param_107));
let _e1193 = bdKey;
let _e1198 = (_e876 * _e910);
let _e1201 = hue;
let _e1208 = bdKey;
param_108 = 0.1f;
param_109 = 0.5f;
param_110 = length((((_e864 / vec2(_e898)) * 0.9f) - (_e1148 * 0.42f)));
let _e1216 = bdO_f((&param_108), (&param_109), (&param_110));
phi_7470_ = (mix((_e1183 * (1f - ((((0.75f * _e876) * _e1113) * _e1187) * _e859))), ((_e1183 * 1.1f) + (((_e1092 * _e1193) * 0.25f) * _e1105)), vec3(_e1198)) + (((((((_e1201 * _e1201) * _e1032) * 1.3f) + ((_e1092 * _e1026) * 1.4f)) + ((_e1208 * 0.25f) * _e1216)) * _e1198) * (0.3f + (0.7f * _e1141))));
}
let _e1225 = phi_7470_;
phi_7479_ = _e1225;
if _e919 {
let _e1231 = hue;
phi_7479_ = ((_e1225 * mix(1f, (0.12f + (0.88f * _e948)), _e880)) + (((((mix(_e1092, (_e1231 * _e1231), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1032) * (0.25f + ((1.3f * _e950) * _e950))) + (_e1173 * _e950)) + (((_e1092 * 0.3f) * _e1101) * smoothstep(0.6f, 1f, _e950))) * (_e880 * _e948)));
}
let _e1249 = phi_7479_;
let _e1251 = q_4[2u];
let _e1257 = given.uHits;
let _e1260 = (length(vec2<f32>((_e770 - 0.25f), ((_e1251 + 0.45f) * 1.4f))) - (1.3f * (1f - _e1257)));
let _e1261 = q_4[2u];
let _e1264 = given.uCue;
let _e1266 = ((_e1261 + 0.95f) - (1.5f * _e1264));
let _e1276 = given.uKind[4i];
let _e1285 = bdKey;
let _e1308 = bdW;
let _e1315 = ax[0u];
let _e1317 = ((_e801 * _e1315) * _e772);
let _e1323 = ax[2u];
let _e1330 = ((((_e764 * _e1323) + (0.5f * _e1317)) + ((14f * _e1317) * _e1317)) * 55.555557f);
let _e1331 = floor(_e1330);
param_111 = (_e1331 + (90f * _e800));
let _e1334 = hash11_f((&param_111));
let _e1337 = (0.02f + ((0.05f * _e1334) * _e1334));
let _e1342 = (0.13f * (1f - (0.8f * clamp((_e1317 / _e1337), 0f, 1f))));
let _e1343 = bdFo;
let _e1347 = (((_e833 / _e1343) * 55.555557f) / max(_e848, 0.2f));
param_112 = (_e1342 - (_e1347 * 0.5f));
param_113 = (_e1342 + _e1347);
param_114 = abs((((_e1330 - _e1331) - 0.5f) + (0.3f * (_e1334 - 0.5f))));
let _e1357 = bdO_f((&param_112), (&param_113), (&param_114));
param_115 = (0.8f * _e1337);
param_116 = _e1337;
param_117 = _e1317;
let _e1359 = bdO_f((&param_115), (&param_116), (&param_117));
let _e1365 = given.uMic;
let _e1373 = bdKey;
let _e1375 = given.uPhrase;
let _e1379 = bdSky;
phi_7488_ = mix(_e751, mix(((((_e1249 + ((((_e1276 * (((0.05f + ((1.6f * _e910) * _e1141)) + (_e880 * _e950)) + (0.5f * _e886))) * _e1257) * exp(((-(_e1260) * _e1260) * 26f))) + (((((_e1092 + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e1285) * _e1264) * exp(((-(_e1266) * _e1266) * 22f))) * (1f - (0.6f * _e910))))) * ((1f - (((0.85f * _e910) * _e1067) * smoothstep(0.55f, 1.15f, length(((_e864 / vec2(_e898)) + (_e1148 * 0.75f)))))) * (0.4f + (0.6f * smoothstep(-0.3f, 0.6f, dot(_e774, _e1308)))))) * (0.08f + (0.92f * smoothstep(0.0036f, (0.0216f + _e833), _e1317)))) + (((vec3<f32>(1f, 0.5f, 0.15f) * _e1365) * 0.3f) * exp((_e1317 * -14f)))), (vec3<f32>(0.85f, 0.6f, 0.28f) * ((_e1373 * (0.35f + (0.35f * _e1375))) + _e1379)), vec3((0.85f * ((_e1357 * _e1359) / (1f + (_e1347 * 2f)))))), vec3(clamp(_e643, 0f, 1f)));
}
let _e1389 = phi_7488_;
return (_e1389 * 1.1f);
}
fn bdWood_f(q_5: ptr<function, vec2<f32>>, c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_118: vec2<f32>;
var param_119: vec2<f32>;
let _e484 = (*q_5)[0u];
let _e486 = (*q_5);
param_118 = (_e486 * vec2<f32>(1.5f, 5f));
let _e488 = noise_f((&param_118));
let _e492 = (*q_5)[1u];
param_119 = vec2<f32>(((_e484 * 3f) + (1.5f * _e488)), (_e492 * 70f));
let _e495 = noise_f((&param_119));
let _e496 = (*c_7);
return (_e496 * (0.7f + (0.5f * _e495)));
}
fn bdOval_f(l: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, ab: ptr<function, vec2<f32>>, sq: ptr<function, f32>, egg: ptr<function, f32>, n_1: ptr<function, vec3<f32>>, H: ptr<function, f32>) -> f32 {
var q_6: vec2<f32>;
let _e487 = (*l);
let _e488 = (*c_8);
let _e490 = (*ab);
q_6 = ((_e487 - _e488) / _e490);
let _e492 = (*egg);
let _e494 = q_6[1u];
let _e499 = q_6[0u];
q_6[0u] = (_e499 / max((1f + (_e492 * _e494)), 0.3f));
let _e501 = q_6[1u];
let _e502 = q_6[1u];
let _e503 = (_e501 * _e502);
let _e504 = q_6[0u];
let _e505 = q_6[0u];
let _e508 = (*sq);
let _e510 = ((_e504 * _e505) + mix(_e503, (_e503 * _e503), _e508));
let _e514 = q_6[0u];
let _e515 = q_6[1u];
let _e516 = q_6[1u];
let _e519 = (*sq);
let _e522 = (*ab);
let _e523 = (vec2<f32>(_e514, mix(_e515, ((2f * _e516) * _e503), _e519)) / _e522);
let _e525 = (*H);
(*n_1) = vec3<f32>(_e523.x, _e523.y, ((sqrt(max((1f - _e510), 0f)) + 0.03f) / _e525));
let _e531 = sqrt((_e510 + 0.000001f));
return (((_e531 - 1f) * _e531) / (length(_e523) + 0.001f));
}
fn bdDraw_f(b_3: ptr<function, bdBug>) -> vec4<f32> {
var F: vec4<f32>;
var a_4: vec2<f32>;
var n_2: vec3<f32>;
var e: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: f32;
var hq: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var w_2: vec2<f32>;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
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
var N: vec3<f32>;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var pf: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: vec2<f32>;
var kc: vec3<f32>;
var param_190: f32;
var param_191: vec3<f32>;
var param_192: f32;
var phi_7069_: f32;
var phi_7084_: f32;
var phi_7076_: vec3<f32>;
var phi_7071_: f32;
var phi_7075_: vec3<f32>;
var phi_7070_: f32;
var phi_7172_: f32;
var phi_7082_: f32;
var phi_7171_: f32;
var phi_7081_: f32;
var phi_1314_: bool;
var phi_1347_: bool;
var phi_7217_: f32;
var phi_7209_: f32;
var phi_7188_: f32;
var phi_7167_: f32;
var phi_7090_: f32;
var phi_7208_: f32;
var phi_7130_: vec3<f32>;
var phi_7124_: f32;
var phi_7104_: vec3<f32>;
var phi_7106_: f32;
var phi_7107_: f32;
var phi_7157_: f32;
var phi_7147_: f32;
var phi_7131_: vec3<f32>;
var phi_7125_: f32;
var phi_7116_: f32;
var phi_7155_: f32;
var phi_7145_: f32;
var phi_7129_: vec3<f32>;
var phi_7123_: f32;
var phi_7114_: f32;
var phi_7153_: f32;
var phi_7143_: f32;
var phi_7127_: vec3<f32>;
var phi_7121_: f32;
var phi_7112_: f32;
var phi_7152_: f32;
var phi_7142_: f32;
var phi_7126_: vec3<f32>;
var phi_7120_: f32;
var phi_7111_: f32;
var phi_7162_: f32;
var phi_7161_: vec3<f32>;
var phi_7151_: f32;
var phi_7227_: vec3<f32>;
let _e567 = (*b_3).sp;
let _e568 = i32(_e567);
let _e571 = given.uOwn[4i];
let _e573 = (abs(_e571) * 0.9f);
let _e574 = (_e571 < 0f);
let _e575 = select(4i, 0i, _e574);
let _e577 = table_1[_e568];
let _e579 = table_1[_e575];
F = mix(_e577, _e579, vec4(_e573));
let _e583 = F[0u];
let _e585 = F[1u];
let _e587 = F[2u];
let _e589 = F[3u];
let _e591 = table_2[_e568];
let _e593 = table_2[_e575];
let _e594 = mix(_e591, _e593, _e573);
let _e597 = (*b_3).l[0u];
let _e601 = (*b_3).l[1u];
let _e602 = vec2<f32>(abs(_e597), _e601);
a_4 = _e602;
let _e604 = (*b_3).aa;
n_2 = vec3<f32>(0f, 0f, 1f);
e = _e602;
let _e606 = (*b_3).near;
phi_7069_ = 1000f;
if (_e606 > 0.01f) {
param_120 = _e602;
param_121 = vec2<f32>((_e587 * 0.7f), 0.42f);
param_122 = vec2<f32>((_e587 + 0.2f), 0.62f);
param_123 = vec2<f32>((_e587 + 0.26f), 0.9f);
let _e614 = bdLeg_f((&param_120), (&param_121), (&param_122), (&param_123));
let _e616 = (_e583 * 0.6f);
param_124 = _e602;
param_125 = vec2<f32>(_e616, 0.08f);
param_126 = vec2<f32>((_e583 + 0.22f), 0.12f);
param_127 = vec2<f32>((_e583 + 0.3f), -0.16f);
let _e622 = bdLeg_f((&param_124), (&param_125), (&param_126), (&param_127));
param_128 = _e602;
param_129 = vec2<f32>(_e616, -0.2f);
param_130 = vec2<f32>((_e583 + 0.2f), -0.38f);
param_131 = vec2<f32>((_e583 + 0.24f), -0.72f);
let _e629 = bdLeg_f((&param_128), (&param_129), (&param_130), (&param_131));
let _e631 = (*b_3).near;
phi_7069_ = (min(min(min(1000f, _e614), _e622), _e629) + (0.03f - (0.056f * _e631)));
}
let _e636 = phi_7069_;
let _e642 = (vec2<f32>(0.1f, 0.78f) + vec2<f32>((0.16f + (0.12f * _e594)), (0.2f + (0.1f * _e594))));
param_132 = _e602;
param_133 = vec2<f32>(0.1f, 0.78f);
param_134 = _e642;
param_135 = (_e642 + (vec2<f32>(0.36f, -0.62f) * _e594));
let _e645 = bdLeg_f((&param_132), (&param_133), (&param_134), (&param_135));
let _e648 = -(_e604);
param_136 = _e648;
param_137 = _e604;
param_138 = min(_e636, (_e645 - 0.016f));
let _e649 = bdO_f((&param_136), (&param_137), (&param_138));
phi_7084_ = 0f;
if (_e649 > 0f) {
n_2 = vec3<f32>(0.3f, 0.2f, 1f);
phi_7084_ = 2f;
}
let _e652 = phi_7084_;
param_139 = _e602;
param_140 = vec2<f32>(0f, 0.76f);
param_141 = vec2<f32>((_e587 * 0.5f), 0.15f);
param_142 = 0f;
param_143 = 0f;
param_145 = 0.16f;
let _e655 = bdOval_f((&param_139), (&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145));
let _e656 = param_144;
phi_7075_ = _e656;
phi_7070_ = _e655;
if (_e589 > 0.02f) {
hq = (_e602 - vec2<f32>(0f, 0.84f));
let _e660 = hq[1u];
let _e664 = (*b_3).h[2u];
let _e667 = (smoothstep(0.2f, 0.62f, _e660) * (0.1f + (0.06f * _e664)));
let _e669 = hq[0u];
let _e672 = hq[1u];
let _e679 = hq[1u];
let _e681 = hq[1u];
let _e686 = (max((abs((_e669 - _e667)) - (0.075f * (1f - (0.75f * clamp((_e672 * 1.6129032f), 0f, 1f))))), max(-(_e679), (_e681 - (0.62f * _e589)))) * 0.8f);
phi_7076_ = _e656;
phi_7071_ = _e655;
if (_e686 < _e655) {
let _e688 = hq[0u];
phi_7076_ = vec3<f32>(((_e688 - _e667) * 9f), 0.25f, 1f);
phi_7071_ = _e686;
}
let _e693 = phi_7076_;
let _e695 = phi_7071_;
phi_7075_ = _e693;
phi_7070_ = _e695;
}
let _e697 = phi_7075_;
let _e699 = phi_7070_;
param_146 = _e648;
param_147 = _e604;
param_148 = _e699;
let _e700 = bdO_f((&param_146), (&param_147), (&param_148));
phi_7172_ = 1f;
phi_7082_ = _e652;
if ((_e700 > 0.4f) || (_e700 > _e649)) {
n_2 = _e697;
e = _e602;
phi_7172_ = smoothstep(-0.01f, (0.05f + _e604), -(_e699));
phi_7082_ = 1f;
}
let _e708 = phi_7172_;
let _e710 = phi_7082_;
let _e711 = max(_e649, _e700);
param_149 = _e602;
param_150 = vec2<f32>(0f, 0.46f);
param_151 = vec2<f32>(_e587, 0.28f);
param_152 = 0.35f;
param_153 = -0.22f;
param_155 = 0.27f;
let _e713 = bdOval_f((&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155));
let _e714 = param_154;
param_156 = _e648;
param_157 = _e604;
param_158 = _e713;
let _e715 = bdO_f((&param_156), (&param_157), (&param_158));
phi_7171_ = _e708;
phi_7081_ = _e710;
if ((_e715 > 0.4f) || (_e715 > _e711)) {
n_2 = _e714;
e = (_e602 - vec2<f32>(0f, 0.46f));
phi_7171_ = smoothstep(-0.01f, (0.06f + _e604), -(_e713));
phi_7081_ = 1f;
}
let _e724 = phi_7171_;
let _e726 = phi_7081_;
let _e727 = max(_e711, _e715);
let _e729 = e;
e = select(_e602, _e729, vec2((_e726 == 1f)));
let _e733 = (*b_3).open;
param_159 = _e733;
let _e734 = rot_f((&param_159));
let _e737 = ((_e734 * (_e602 - vec2<f32>(0.07f, 0.2f))) + vec2<f32>(0.07f, 0.2f));
w_2 = _e737;
param_160 = _e737;
param_161 = vec2<f32>(0f, -0.38f);
param_162 = vec2<f32>(_e583, 0.64f);
param_163 = 0.3f;
param_164 = _e585;
param_166 = 0.36f;
let _e739 = bdOval_f((&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165), (&param_166));
let _e740 = param_165;
let _e749 = w_2[0u];
param_167 = 0f;
param_168 = 0.03f;
let _e751 = (*b_3).open;
param_169 = _e751;
let _e752 = bdO_f((&param_167), (&param_168), (&param_169));
let _e755 = max(_e739, (-(_e749) - (0.03f * _e752)));
param_170 = _e648;
param_171 = _e604;
param_172 = _e755;
let _e756 = bdO_f((&param_170), (&param_171), (&param_172));
param_173 = _e648;
param_174 = _e604;
param_175 = ((length(((_e602 + vec2<f32>(0f, 0.36f)) / vec2<f32>((_e583 * 0.86f), 0.58f))) - 1f) * 0.4f);
let _e757 = bdO_f((&param_173), (&param_174), (&param_175));
let _e758 = (_e756 > 0.4f);
phi_1314_ = _e758;
if !(_e758) {
let _e760 = (*b_3).open;
phi_1314_ = (_e756 > max(_e727, (_e757 * step(0.02f, _e760))));
}
let _e766 = phi_1314_;
if _e766 {
n_2 = _e740;
e = _e737;
param_176 = 0f;
param_177 = (0.018f + (1.6f * _e604));
let _e772 = w_2[0u];
param_178 = _e772;
let _e773 = bdO_f((&param_176), (&param_177), (&param_178));
phi_7209_ = 0f;
phi_7188_ = _e773;
phi_7167_ = smoothstep(-0.012f, (0.05f + _e604), -(_e739));
phi_7090_ = 0f;
} else {
let _e776 = ((_e757 > 0.4f) && (_e726 < 0.5f));
phi_1347_ = _e776;
if _e776 {
let _e777 = (*b_3).open;
phi_1347_ = (_e777 > 0.005f);
}
let _e780 = phi_1347_;
phi_7217_ = 0f;
if _e780 {
phi_7217_ = 1f;
}
let _e782 = phi_7217_;
phi_7209_ = _e782;
phi_7188_ = 0f;
phi_7167_ = _e724;
phi_7090_ = _e726;
}
let _e784 = phi_7209_;
let _e786 = phi_7188_;
let _e788 = phi_7167_;
let _e790 = phi_7090_;
let _e791 = (_e790 == 2f);
phi_7208_ = _e784;
if (_e791 && (_e757 > 0.4f)) {
phi_7208_ = 1f;
}
let _e795 = phi_7208_;
let _e796 = (*b_3).open;
let _e800 = max(_e727, max(_e756, (_e757 * smoothstep(0.01f, 0.04f, _e796))));
if (_e800 < 0.004f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e802 = (*b_3).l[0u];
let _e806 = n_2[0u];
n_2[0u] = (_e806 * select(1f, -1f, (_e802 < 0f)));
let _e809 = (*b_3).ang;
param_179 = _e809;
let _e810 = rot_f((&param_179));
let _e811 = n_2;
let _e813 = (_e810 * _e811.xy);
n_2[0u] = _e813.x;
n_2[1u] = _e813.y;
let _e817 = n_2;
N = normalize(_e817.xzy);
let _e820 = bdFw;
param_180 = 0.015f;
param_181 = 0.06f;
param_182 = _e604;
let _e822 = bdO_f((&param_180), (&param_181), (&param_182));
let _e823 = (*b_3).sp;
let _e826 = (*b_3).h[0u];
let _e827 = (_e826 * 0.26f);
if (_e823 < 0.5f) {
let _e832 = (*b_3).h[2u];
phi_7152_ = 0.045f;
phi_7142_ = 0.34f;
phi_7126_ = mix(vec3<f32>(0.1f, 0.025f, 0.012f), vec3<f32>(0.02f, 0.016f, 0.02f), vec3(_e832));
phi_7120_ = 0.34f;
phi_7111_ = (_e827 + 0.46f);
} else {
if (_e823 < 1.5f) {
let _e838 = (*b_3).h[3u];
if (_e790 < 0.5f) {
let _e843 = N;
let _e846 = e[0u];
N = normalize((_e843 + (vec3<f32>(sin((_e846 * 60f)), 0f, 0f) * (0.1f * _e822))));
}
phi_7153_ = 0.07f;
phi_7143_ = 0.5f;
phi_7127_ = vec3<f32>(0.03f, 0.025f, 0.03f);
phi_7121_ = 1.05f;
phi_7112_ = (_e827 + select(0.3f, -0.04f, (_e838 < 0.5f)));
} else {
if (_e823 < 2.5f) {
phi_7130_ = vec3<f32>(0.03f, 0.025f, 0.03f);
phi_7124_ = 0.6f;
if (_e790 < 0.5f) {
let _e856 = e;
let _e862 = (fract((_e856 * vec2<f32>((15f / (_e583 + 0.3f)), 17f))) - vec2<f32>(0.5f, 0.5f));
pf = _e862;
param_183 = 0.12f;
param_184 = 0.4f;
param_185 = length(_e862);
let _e864 = bdO_f((&param_183), (&param_184), (&param_185));
let _e865 = N;
let _e867 = given.uTexture;
let _e873 = pf[0u];
let _e875 = pf[1u];
N = normalize((_e865 + ((vec3<f32>(_e873, 0f, _e875) * ((_e822 * (0.35f + (1.4f * _e867))) * _e864)) * 2.2f)));
phi_7130_ = (vec3<f32>(0.03f, 0.025f, 0.03f) * (1f - (0.5f * _e864)));
phi_7124_ = (0.6f * (1f - (((0.6f * _e867) * _e864) * _e822)));
}
let _e890 = phi_7130_;
let _e892 = phi_7124_;
phi_7155_ = 0.07f;
phi_7145_ = 0.34f;
phi_7129_ = _e890;
phi_7123_ = _e892;
phi_7114_ = (_e827 + 0.12f);
} else {
if (_e823 < 3.5f) {
let _e896 = (*b_3).h[1u];
let _e900 = (*b_3).h[2u];
if (_e900 < 0.4f) {
phi_7104_ = vec3<f32>(0.55f, 0.06f, 0.02f);
} else {
let _e902 = (*b_3).h[2u];
phi_7104_ = select(vec3<f32>(0.03f, 0.16f, 0.3f), vec3<f32>(0.62f, 0.34f, 0.03f), vec3((_e902 < 0.7f)));
}
let _e907 = phi_7104_;
if (_e790 > 0.5f) {
phi_7107_ = 0.8f;
} else {
let _e911 = (*b_3).h[3u];
if (_e911 < 0.5f) {
let _e914 = e;
param_186 = 0.07f;
param_187 = (0.09f + _e604);
param_188 = min(length((_e914 - vec2<f32>((_e583 * 0.5f), -0.12f))), min(length((_e914 - vec2<f32>((_e583 * 0.45f), -0.56f))), length((_e914 - vec2<f32>(0.02f, 0.1f)))));
let _e927 = bdO_f((&param_186), (&param_187), (&param_188));
phi_7106_ = _e927;
} else {
let _e929 = e[1u];
let _e932 = e[0u];
phi_7106_ = smoothstep(0f, 0.2f, (sin(((_e929 * 13f) + (1.5f * sin((_e932 * 7f))))) - 0.2f));
}
let _e941 = phi_7106_;
phi_7107_ = _e941;
}
let _e943 = phi_7107_;
phi_7157_ = 0.05f;
phi_7147_ = 0.18f;
phi_7131_ = mix(_e907, vec3<f32>(0.015f, 0.012f, 0.014f), vec3(_e943));
phi_7125_ = (0.55f * (0.35f + (0.3f * _e943)));
phi_7116_ = (_e827 + _e896);
} else {
let _e951 = e[1u];
let _e953 = (*b_3).h[0u];
let _e957 = e;
let _e960 = (*b_3).h;
param_189 = ((_e957 * 14f) + (_e960.xy * 20f));
let _e964 = noise_f((&param_189));
let _e971 = (*b_3).h[1u];
phi_7157_ = 0.2f;
phi_7147_ = 0.34f;
phi_7131_ = mix(vec3<f32>(0.05f, 0.06f, 0.08f), mix(vec3<f32>(0.4f, 0.4f, 0.36f), vec3<f32>(0.45f, 0.27f, 0.1f), vec3(step(0.5f, _e971))), vec3(select(0.2f, smoothstep(-0.25f, 0.25f, (sin(((_e951 * 10.5f) + (2f * _e953))) + (0.5f * (_e964 - 0.5f)))), (_e790 < 0.5f))));
phi_7125_ = 0.3f;
phi_7116_ = (_e827 + 0.82f);
}
let _e980 = phi_7157_;
let _e982 = phi_7147_;
let _e984 = phi_7131_;
let _e986 = phi_7125_;
let _e988 = phi_7116_;
phi_7155_ = _e980;
phi_7145_ = _e982;
phi_7129_ = _e984;
phi_7123_ = _e986;
phi_7114_ = _e988;
}
let _e990 = phi_7155_;
let _e992 = phi_7145_;
let _e994 = phi_7129_;
let _e996 = phi_7123_;
let _e998 = phi_7114_;
phi_7153_ = _e990;
phi_7143_ = _e992;
phi_7127_ = _e994;
phi_7121_ = _e996;
phi_7112_ = _e998;
}
let _e1000 = phi_7153_;
let _e1002 = phi_7143_;
let _e1004 = phi_7127_;
let _e1006 = phi_7121_;
let _e1008 = phi_7112_;
phi_7152_ = _e1000;
phi_7142_ = _e1002;
phi_7126_ = _e1004;
phi_7120_ = _e1006;
phi_7111_ = _e1008;
}
let _e1010 = phi_7152_;
let _e1012 = phi_7142_;
let _e1014 = phi_7126_;
let _e1016 = phi_7120_;
let _e1018 = phi_7111_;
phi_7162_ = (_e1016 * (1f + (select(0.4f, 0.6f, _e574) * _e571)));
phi_7161_ = mix(_e1014, vec3<f32>(0.012f, 0.01f, 0.009f), vec3(max(-(_e571), 0f)));
phi_7151_ = _e1010;
if _e791 {
phi_7162_ = 0.08f;
phi_7161_ = vec3<f32>(0.016f, 0.012f, 0.011f);
phi_7151_ = 0.2f;
}
let _e1030 = phi_7162_;
let _e1032 = phi_7161_;
let _e1034 = phi_7151_;
let _e1037 = given.uKind[_e568];
kc = _e1037;
let _e1039 = kc[0u];
let _e1041 = kc[1u];
let _e1044 = kc[2u];
kc = (_e1037 / vec3(max(max(_e1039, _e1041), max(_e1044, 0.05f))));
let _e1049 = N;
let _e1050 = dot(_e1049, -(_e820));
let _e1055 = N[0u];
let _e1058 = bdSlide;
param_190 = ((((_e1018 + (0.4f * _e571)) + (_e1012 * (1f - _e1050))) + (0.1f * _e1055)) + _e1058);
let _e1060 = bdFilm_f((&param_190));
let _e1061 = kc;
let _e1064 = (*b_3).lit;
let _e1069 = (_e1060 * mix(vec3<f32>(1f, 1f, 1f), (_e1061 * 1.1f), vec3((0.25f + (0.2f * _e1064)))));
let _e1070 = bdKey;
let _e1071 = N;
let _e1072 = bdW;
let _e1078 = bdSky;
let _e1079 = ((_e1070 * (0.12f + (0.75f * clamp(dot(_e1071, _e1072), 0f, 1f)))) + _e1078);
let _e1082 = given.uTone;
param_191 = reflect(_e820, _e1071);
param_192 = ((_e1034 * (1.7f - (1.4f * _e1082))) + (2.2f * _e604));
let _e1088 = bdEnv_f((&param_191), (&param_192));
let _e1094 = N;
let _e1095 = bdW;
let _e1099 = (0.25f + (0.95f * smoothstep(-0.2f, 0.95f, dot(_e1094, _e1095))));
let _e1105 = given.uEnergy;
let _e1108 = (*b_3).lit;
phi_7227_ = (((((_e1032 * _e1079) + ((((_e1069 * _e1088) * _e1030) * _e1099) * (0.95f + ((0.7f + (0.6f * _e1105)) * _e1108)))) + ((((_e1069 * _e1030) * 0.2f) * _e1079) * _e1099)) + ((_e1088 * (0.05f + (0.6f * pow((1f - clamp(_e1050, 0f, 1f)), 4f)))) * select(0.55f, 0.22f, (_e790 > 1.5f)))) * (mix(0.25f, 1f, _e788) * (1f - (0.75f * _e786))));
if (_e795 > 0.5f) {
let _e1130 = a_4[0u];
let _e1133 = a_4[1u];
let _e1138 = a_4[1u];
let _e1140 = a_4[0u];
let _e1146 = kc;
let _e1150 = (*b_3).lit;
let _e1153 = (*b_3).hit;
let _e1156 = a_4[1u];
phi_7227_ = (((mix(vec3<f32>(0.6f, 0.27f, 0.06f), (_e1146 * vec3<f32>(0.8f, 0.5f, 0.35f)), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((_e1079 * 0.2f) + vec3((((0.2f + _e1150) + (1.5f * _e1153)) * (0.4f + (0.6f * clamp((1f + _e1156), 0f, 1f))))))) * (0.45f + (0.55f * smoothstep(0f, 0.35f, min(abs(sin(((_e1130 * 34f) + (_e1133 * 5f)))), abs(sin(((_e1138 * 13f) + (_e1140 * 9f))))))))) * (0.12f + (0.88f * smoothstep(0f, (0.07f + (2f * _e604)), _e755))));
}
let _e1176 = phi_7227_;
return vec4<f32>(_e1176.x, _e1176.y, _e1176.z, _e800);
}
fn bdMoth_f(b_4: ptr<function, bdBug>) -> vec4<f32> {
var a_5: vec2<f32>;
var param_193: vec2<f32>;
var n_3: vec3<f32>;
var w_3: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: vec2<f32>;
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
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var phi_7244_: f32;
var phi_7242_: vec3<f32>;
var phi_7239_: i32;
var phi_7245_: f32;
var phi_7247_: f32;
var phi_7252_: vec3<f32>;
var phi_7240_: f32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: vec3<f32>;
let _e522 = (*b_4).l[0u];
let _e526 = (*b_4).l[1u];
a_5 = vec2<f32>(abs(_e522), _e526);
let _e529 = (*b_4).open;
let _e531 = (_e529 * 1.3461539f);
let _e532 = (1f - _e531);
let _e534 = (*b_4).l;
let _e538 = (*b_4).h[0u];
param_193 = ((_e534 * 23f) + vec2((_e538 * 9f)));
let _e542 = noise_f((&param_193));
let _e547 = a_5[0u];
a_5[0u] = (_e547 / max(_e532, 0.4f));
let _e550 = (*b_4).sp;
let _e554 = given.uKind[i32(_e550)];
let _e557 = mix(_e554, vec3(dot(_e554, vec3<f32>(0.4f, 0.4f, 0.4f))), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e559 = (mix(vec3<f32>(0.3f, 0.2f, 0.12f), _e557, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.55f);
let _e560 = mix(vec3<f32>(0.8f, 0.68f, 0.48f), _e557, vec3<f32>(0.4f, 0.4f, 0.4f));
n_3 = vec3<f32>(0f, 0f, 1f);
phi_7244_ = 0f;
phi_7242_ = vec3<f32>(0f, 0f, 0f);
phi_7239_ = 0i;
loop {
let _e562 = phi_7244_;
let _e564 = phi_7242_;
let _e566 = phi_7239_;
local_2 = _e564;
local_3 = _e564;
local_4 = _e564;
local_5 = _e562;
if (_e566 < 2i) {
let _e568 = a_5;
let _e569 = (_e566 > 0i);
let _e572 = (_e568 - vec2<f32>(0.02f, select(0.06f, 0.14f, _e569)));
w_3 = _e572;
let _e573 = length(_e572);
let _e575 = w_3[1u];
let _e577 = w_3[0u];
let _e579 = atan2(_e575, (_e577 + 0.0001f));
if _e569 {
phi_7245_ = ((_e579 + 0.12f) * 1.0204082f);
} else {
phi_7245_ = ((_e579 + 1.42f) * 0.6666667f);
}
let _e585 = phi_7245_;
if _e569 {
param_194 = 0.84f;
param_195 = 1.04f;
param_196 = _e585;
let _e590 = bdO_f((&param_194), (&param_195), (&param_196));
phi_7247_ = (((0.72f + (0.34f * _e585)) * smoothstep(-0.1f, 0.3f, _e585)) * _e590);
} else {
param_197 = 0.75f;
param_198 = 1.1f;
param_199 = _e585;
let _e595 = bdO_f((&param_197), (&param_198), (&param_199));
phi_7247_ = (((0.8f - (0.2f * _e585)) * sqrt((smoothstep(0f, 0.4f, _e585) * _e595))) + (0.025f * sin((_e579 * 22f))));
}
let _e604 = phi_7247_;
let _e605 = (0.02f + _e604);
let _e607 = (_e573 / max(_e605, 0.05f));
let _e609 = (*b_4).aa;
param_200 = -(_e609);
let _e613 = (*b_4).aa;
param_201 = _e613;
param_202 = ((_e573 - _e605) * 0.6f);
let _e614 = bdO_f((&param_200), (&param_201), (&param_202));
let _e621 = (*b_4).h[2u];
let _e624 = (length((_e572 - select(vec2<f32>(0.4f, -0.34f), vec2<f32>(0.58f, 0.34f), vec2(_e569)))) / (0.1f + (0.05f * _e621)));
let _e627 = (*b_4).h[1u];
let _e635 = (*b_4).h[0u];
param_203 = vec2<f32>((_e607 * 9f), (_e579 * 26f));
let _e649 = noise_f((&param_203));
param_204 = 0f;
param_205 = 0.03f;
param_206 = abs((_e607 - 0.95f));
let _e659 = bdO_f((&param_204), (&param_205), (&param_206));
let _e664 = (*b_4).h[3u];
param_207 = 0.5f;
param_208 = 0.55f;
param_209 = (abs((_e624 - 0.72f)) * 3f);
let _e672 = bdO_f((&param_207), (&param_208), (&param_209));
param_210 = 0.1f;
param_211 = 0.2f;
param_212 = _e624;
let _e675 = bdO_f((&param_210), (&param_211), (&param_212));
let _e678 = (*b_4).aa;
param_213 = 0.95f;
param_214 = (1.05f + (_e678 * 8f));
param_215 = _e624;
let _e681 = bdO_f((&param_213), (&param_214), (&param_215));
let _e684 = mix(mix(mix((mix(_e559, _e560, vec3((0.5f + ((0.5f * sin((((_e607 * (9f + (9f * _e627))) + (0.8f * sin((_e579 * 5f)))) + (_e635 * 6f)))) * clamp((_e607 * 2f), 0f, 1f))))) * (0.7f + (0.6f * _e649))), (_e559 * 0.25f), vec3(smoothstep(0.8f, 0.9f, _e607))), _e560, vec3(_e659)), mix(mix(vec3<f32>(0.02f, 0.02f, 0.02f), (_e557 * 1.3f), vec3(_e672)), vec3<f32>(0.9f, 0.9f, 0.9f), vec3(_e675)), vec3(((step(0.35f, _e664) * select(1f, 0.6f, _e569)) * _e681)));
phi_7252_ = _e684;
if (_e566 < 1i) {
param_216 = -0.2f;
param_217 = 0.1f;
param_218 = _e579;
let _e686 = bdO_f((&param_216), (&param_217), (&param_218));
phi_7252_ = (_e684 * (0.6f + (0.4f * _e686)));
}
let _e691 = phi_7252_;
local_6 = max(_e562, _e614);
local_7 = mix(_e564, _e691, vec3(_e614));
continue;
} else {
break;
}
continuing {
let _e816 = local_6;
phi_7244_ = _e816;
let _e819 = local_7;
phi_7242_ = _e819;
phi_7239_ = (_e566 + 1i);
}
}
let _e696 = (*b_4).l[0u];
if (_e532 < 1f) {
phi_7240_ = (_e531 + 0.39999998f);
} else {
phi_7240_ = 0.4f;
}
let _e702 = phi_7240_;
n_3[0u] = ((-0.35f * sign(_e696)) * _e702);
let _e706 = (*b_4).ang;
param_219 = _e706;
let _e707 = rot_f((&param_219));
let _e708 = n_3;
let _e710 = (_e707 * _e708.xy);
n_3[0u] = _e710.x;
n_3[1u] = _e710.y;
let _e714 = n_3;
let _e717 = bdW;
let _e720 = bdKey;
let _e724 = bdSky;
let _e727 = local_2;
let _e730 = (*b_4).lit;
let _e735 = given.uKind[4i];
let _e737 = local_3;
let _e740 = (*b_4).hit;
let _e743 = (*b_4).h[0u];
let _e744 = bdSlide;
let _e747 = a_5[0u];
param_220 = ((_e743 + (2f * _e744)) + (0.4f * _e747));
let _e750 = bdFilm_f((&param_220));
let _e752 = local_4;
let _e754 = (*b_4).lit;
let _e757 = given.uEnergy;
let _e760 = (*b_4).l;
let _e765 = (*b_4).l;
let _e771 = a_5;
param_221 = _e771;
param_222 = vec2<f32>(0.04f, 0.33f);
param_223 = vec2<f32>(0.24f, 0.62f);
let _e772 = bdSeg_f((&param_221), (&param_222), (&param_223));
let _e775 = a_5[1u];
let _e781 = min((min((length(((_e760 - vec2<f32>(0f, -0.12f)) * vec2<f32>(2f, 0.625f))) - 0.22f), (length((_e765 - vec2<f32>(0f, 0.24f))) - 0.13f)) + (0.07f * (_e542 - 0.5f))), ((_e772 - 0.012f) - (0.03f * clamp(((_e775 - 0.33f) * 3f), 0f, 1f))));
let _e783 = (*b_4).aa;
let _e786 = (*b_4).aa;
param_224 = (-0.01f - _e783);
param_225 = (_e786 + 0.01f);
param_226 = _e781;
let _e788 = bdO_f((&param_224), (&param_225), (&param_226));
let _e789 = (*b_4).l[1u];
let _e796 = bdKey;
param_227 = -0.1f;
param_228 = 0.06f;
param_229 = _e781;
let _e797 = bdO_f((&param_227), (&param_228), (&param_229));
let _e801 = bdSky;
let _e806 = mix(((((_e727 * ((_e720 * (0.1f + (0.5f * clamp(dot(normalize(_e714.xzy), _e717), 0f, 1f)))) + _e724)) * (1f + _e730)) + ((_e737 * _e735) * _e740)) + (((_e752 * _e750) * _e754) * _e757)), (mix(_e559, _e560, vec3((0.4f + (0.4f * sin((_e789 * 34f)))))) * ((_e796 * (0.1f + (0.6f * _e797))) + _e801)), vec3((_e788 * 0.9f)));
let _e808 = local_5;
return vec4<f32>(_e806.x, _e806.y, _e806.z, max(_e808, _e788));
}
fn bdEgg_f(b_5: ptr<function, bdBug>) -> vec4<f32> {
var n_4: vec3<f32>;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: vec3<f32>;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var N_1: vec3<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: vec3<f32>;
var param_244: f32;
let _e499 = (*b_5).h[0u];
let _e504 = (*b_5).l;
param_230 = _e504;
param_231 = vec2<f32>(0f, 0f);
param_232 = (vec2<f32>(0.56f, 0.74f) * (0.85f + (0.2f * _e499)));
param_233 = 0f;
param_234 = -0.12f;
param_236 = 0.42f;
let _e505 = bdOval_f((&param_230), (&param_231), (&param_232), (&param_233), (&param_234), (&param_235), (&param_236));
let _e506 = param_235;
n_4 = _e506;
let _e508 = (*b_5).aa;
param_237 = -(_e508);
let _e510 = (*b_5).aa;
param_238 = _e510;
param_239 = _e505;
let _e511 = bdO_f((&param_237), (&param_238), (&param_239));
if (_e511 < 0.004f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e514 = (*b_5).ang;
param_240 = _e514;
let _e515 = rot_f((&param_240));
let _e516 = n_4;
let _e518 = (_e515 * _e516.xy);
n_4[0u] = _e518.x;
n_4[1u] = _e518.y;
let _e523 = n_4;
let _e525 = normalize(_e523.xzy);
N_1 = _e525;
let _e526 = bdFw;
let _e529 = (*b_5).sp;
let _e533 = given.uKind[i32(_e529)];
let _e537 = (*b_5).h[2u];
let _e542 = (*b_5).l;
let _e543 = (*b_5).l;
let _e544 = (*b_5).l;
let _e550 = (*b_5).h;
let _e553 = ((_e542 * (1f + (0.3f * dot(_e543, _e544)))) + (_e550.xy * 31f));
let _e556 = (*b_5).h[3u];
param_241 = (_e553 * (6f + (8f * _e556)));
let _e560 = noise_f((&param_241));
param_242 = (_e553 * 21f);
let _e562 = noise_f((&param_242));
let _e567 = (*b_5).h[1u];
let _e572 = (*b_5).l[1u];
let _e575 = (*b_5).h[0u];
let _e577 = ((0.98f - (0.3f * _e567)) - ((0.2f * smoothstep(0f, 0.6f, _e572)) * _e575));
let _e581 = (*b_5).aa;
let _e586 = mix(mix(vec3<f32>(0.8f, 0.76f, 0.64f), (_e533 * 0.9f), vec3((0.65f * step(0.25f, _e537)))), (vec3<f32>(0.16f, 0.1f, 0.07f) + (_e533 * 0.2f)), vec3((0.85f * smoothstep(_e577, ((_e577 + 0.07f) + _e581), (_e560 + (0.4f * _e562))))));
let _e588 = clamp(dot(_e525, -(_e526)), 0f, 1f);
let _e589 = bdW;
let _e591 = bdKey;
let _e596 = bdSky;
let _e598 = N_1[1u];
let _e603 = bdRoom;
let _e605 = N_1[1u];
param_243 = reflect(_e526, _e525);
param_244 = 0.16f;
let _e611 = bdEnv_f((&param_243), (&param_244));
let _e617 = (*b_5).lit;
let _e623 = (*b_5).hit;
let _e627 = (*b_5).open;
let _e633 = (*b_5).aa;
let _e638 = ((((_e586 * (((_e591 * (0.04f + (1.15f * smoothstep(-0.25f, 1f, dot(_e525, _e589))))) + (_e596 * (0.5f + (0.5f * _e598)))) + ((_e603 * 0.3f) * (1f - _e605)))) + (_e611 * 0.1f)) + ((_e586 * mix(vec3<f32>(1f, 0.45f, 0.15f), _e533, vec3<f32>(0.5f, 0.5f, 0.5f))) * ((((0.9f * _e617) * (0.3f + (0.7f * _e588))) + (1.3f * _e623)) + ((3f * _e627) * _e588)))) * mix(0.45f, 1f, smoothstep(0f, (0.12f + _e633), -(_e505))));
return vec4<f32>(_e638.x, _e638.y, _e638.z, _e511);
}
fn bdThing_f(b_6: ptr<function, bdBug>) -> vec4<f32> {
var param_245: bdBug;
var param_246: bdBug;
var c_9: vec4<f32>;
var param_247: bdBug;
var o: vec4<f32>;
var param_248: bdBug;
var param_249: bdBug;
var phi_7257_: vec4<f32>;
let _e489 = given.uOwn[6i];
if (_e489 >= 1f) {
let _e491 = (*b_6);
param_245 = _e491;
let _e492 = bdEgg_f((&param_245));
return _e492;
}
if (_e489 <= -1f) {
let _e494 = (*b_6);
param_246 = _e494;
let _e495 = bdMoth_f((&param_246));
return _e495;
}
let _e496 = (*b_6);
param_247 = _e496;
let _e497 = bdDraw_f((&param_247));
c_9 = _e497;
if (_e489 > 0f) {
let _e499 = (*b_6);
param_248 = _e499;
let _e500 = bdEgg_f((&param_248));
phi_7257_ = _e500;
} else {
let _e501 = (*b_6);
param_249 = _e501;
let _e502 = bdMoth_f((&param_249));
phi_7257_ = _e502;
}
let _e504 = phi_7257_;
o = _e504;
let _e509 = (*b_6).h[0u];
let _e512 = clamp(((abs(_e489) * 6f) - (5f * _e509)), 0f, 1f);
let _e514 = c_9[3u];
let _e516 = o[3u];
let _e517 = mix(_e514, _e516, _e512);
let _e519 = c_9[3u];
let _e522 = o[3u];
let _e528 = (mix((_e497.xyz * _e519), (_e504.xyz * _e522), vec3(_e512)) / vec3(max(_e517, 0.001f)));
return vec4<f32>(_e528.x, _e528.y, _e528.z, _e517);
}
fn bdDrawer_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var rd_1: vec3<f32>;
var q0_: vec2<f32>;
var qt: vec2<f32>;
var qc: vec3<f32>;
var wp: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var w_4: vec2<f32>;
var param_263: f32;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: vec2<f32>;
var w_5: vec2<f32>;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var qs: vec2<f32>;
var bug: vec4<f32>;
var c_10: vec2<f32>;
var h_3: vec4<f32>;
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
var param_295: f32;
var y: vec2<f32>;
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
var param_307: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: vec2<f32>;
var param_315: vec2<f32>;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var l_1: vec2<f32>;
var param_320: vec2<f32>;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var b2_: vec4<f32>;
var param_328: bdBug;
var param_329: bdBug;
var param_330: vec2<f32>;
var param_331: vec3<f32>;
var param_332: vec2<f32>;
var param_333: vec3<f32>;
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
var param_346: vec2<f32>;
var param_347: vec3<f32>;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var q1_: vec2<f32>;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: vec3<f32>;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var phi_7258_: f32;
var phi_7263_: f32;
var phi_7261_: vec3<f32>;
var phi_7284_: f32;
var phi_7262_: f32;
var phi_7260_: vec3<f32>;
var phi_7304_: f32;
var phi_7299_: vec3<f32>;
var phi_7294_: f32;
var phi_7289_: vec3<f32>;
var phi_7278_: f32;
var phi_7274_: bdBug;
var phi_7270_: bdBug;
var phi_7267_: f32;
var phi_7264_: i32;
var phi_7351_: bdBug;
var phi_7342_: f32;
var phi_7328_: f32;
var phi_7322_: vec3<f32>;
var phi_7320_: f32;
var phi_7313_: i32;
var phi_7420_: vec3<f32>;
var phi_7394_: f32;
var phi_7382_: bdBug;
var phi_3510_: bool;
var phi_7316_: f32;
var phi_7315_: f32;
var phi_7442_: vec3<f32>;
var phi_7334_: f32;
var phi_7324_: f32;
var phi_7449_: f32;
var phi_7424_: vec3<f32>;
var phi_7335_: f32;
var phi_3932_: bool;
var phi_3950_: bool;
var phi_7455_: bdBug;
var phi_7453_: f32;
var phi_7404_: f32;
var phi_7392_: bdBug;
var phi_7454_: bdBug;
var phi_7452_: f32;
var phi_7446_: f32;
var phi_7437_: vec3<f32>;
var phi_7432_: f32;
var phi_7421_: vec3<f32>;
var phi_7395_: f32;
var phi_7383_: bdBug;
var phi_7431_: f32;
var phi_7419_: vec3<f32>;
var phi_7418_: f32;
var phi_7417_: vec3<f32>;
var phi_7393_: f32;
var phi_7381_: bdBug;
var phi_7380_: bdBug;
var phi_7379_: f32;
var phi_7269_: bdBug;
var phi_7266_: f32;
var phi_7265_: i32;
var phi_4146_: bool;
var local_8: f32;
var local_9: f32;
var local_10: vec3<f32>;
var local_11: f32;
var local_12: f32;
var local_13: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var phi_7307_: vec3<f32>;
var phi_7308_: vec3<f32>;
var phi_7309_: vec3<f32>;
var phi_7311_: vec3<f32>;
var phi_4484_: bool;
var phi_7312_: vec3<f32>;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: f32;
var local_20: vec3<f32>;
var local_21: f32;
var local_22: bdBug;
var local_23: bdBug;
var local_24: f32;
var local_25: bdBug;
var local_26: bdBug;
var local_27: f32;
var local_28: f32;
let _e610 = given.uOwn[5i];
let _e613 = given.uRes[1u];
let _e614 = (1f / _e613);
bdRoom = vec3<f32>(0.2f, 0.17f, 0.12f);
param_250 = vec3<f32>(-0.62f, 0.66f, 0.42f);
bdLight_f((&param_250));
let _e617 = given.uOwn[0i];
let _e627 = given.uTime;
param_251 = vec3<f32>(0.04f, 0f, (0.24f + (0.1f * _e610)));
param_252 = (0.87f - (select(0.27f, 0.5f, (_e610 < 0f)) * _e610));
param_253 = (0.14f + (0.012f * sin((_e627 * 0.05f))));
param_254 = (2.05f - (0.2f * abs(_e610)));
param_255 = 1.3f;
bdEye_f((&param_251), (&param_252), (&param_253), (&param_254), (&param_255));
let _e635 = bdFw;
let _e636 = bdFo;
let _e638 = bdRt;
let _e640 = (*p_7)[0u];
let _e643 = bdUp;
let _e645 = (*p_7)[1u];
let _e648 = normalize((((_e635 * _e636) + (_e638 * _e640)) + (_e643 * _e645)));
rd_1 = _e648;
let _e650 = rd_1[1u];
let _e651 = min(_e650, -0.02f);
let _e653 = bdRo[1u];
let _e657 = bdFo;
let _e658 = ((_e614 * (-(_e653) / _e651)) / _e657);
let _e661 = (_e648.xz / vec2(_e651));
let _e662 = bdRo;
let _e664 = bdRo[1u];
let _e666 = (_e662.xz - (_e661 * _e664));
q0_ = _e666;
let _e669 = given.uOwn[7i];
let _e670 = abs(_e669);
let _e671 = (5f * _e670);
let _e672 = (-0.5f - _e671);
let _e673 = (7f * _e670);
let _e674 = (1.12f + _e673);
let _e675 = (6f * _e670);
let _e678 = (_e666 + (_e661 * 0.17f));
qt = _e678;
let _e680 = mix(vec3<f32>(0.2f, 0.1f, 0.05f), vec3<f32>(0.34f, 0.24f, 0.16f), vec3(max(_e617, 0f)));
let _e681 = (_e666 - vec2<f32>(-0.75f, 0.4f));
let _e683 = given.uSpace;
let _e688 = (1f + ((0.75f - (0.35f * _e683)) * dot(_e681, _e681)));
let _e689 = (1f / _e688);
let _e691 = q0_[1u];
let _e695 = (smoothstep(0.55f, 1.02f, _e691) * (1f - (0.75f * _e670)));
let _e697 = bdRo[2u];
let _e700 = rd_1[2u];
let _e702 = (((1.02f + _e675) - _e697) / max(_e700, 0.02f));
let _e703 = bdRo;
let _e705 = (_e703 + (_e648 * _e702));
qc = _e705;
let _e707 = bdFo;
let _e708 = ((_e614 * _e702) / _e707);
let _e710 = -(_e658);
let _e712 = q0_[0u];
let _e716 = qt[0u];
let _e718 = smoothstep(_e710, _e658, (_e716 - _e674));
let _e719 = qt[0u];
let _e722 = smoothstep(_e710, _e658, ((_e719 - _e674) - 0.075f));
let _e723 = rd_1[2u];
if (_e723 > 0.02f) {
let _e727 = qc[1u];
phi_7258_ = smoothstep((-0.007f - _e708), (_e708 + 0.007f), (_e727 - 0.2f));
} else {
phi_7258_ = 0f;
}
let _e731 = phi_7258_;
let _e733 = qt[1u];
let _e735 = smoothstep(_e710, _e658, (_e672 - _e733));
let _e737 = qt[1u];
phi_7307_ = vec3<f32>(0f, 0f, 0f);
if (max(max(_e718, _e731), _e735) < 1f) {
param_256 = -0.5f;
let _e743 = rot_f((&param_256));
wp = ((_e743 * (_e666 - vec2<f32>((-0.2f + (0.05f * sin((_e627 * 0.021f)))), 0.2f))) * vec2<f32>(1f, 0.8f));
let _e753 = wp[0u];
param_257 = 0.35f;
param_258 = 0.75f;
param_259 = abs(_e753);
let _e755 = bdO_f((&param_257), (&param_258), (&param_259));
let _e757 = wp[1u];
param_260 = 0.45f;
param_261 = 0.95f;
param_262 = abs(_e757);
let _e759 = bdO_f((&param_260), (&param_261), (&param_262));
let _e761 = wp[0u];
let _e765 = wp[1u];
let _e771 = ((_e755 * _e759) * (0.45f + ((0.55f * smoothstep(0.01f, 0.09f, abs(_e761))) * smoothstep(0.01f, 0.1f, abs((_e765 - 0.08f))))));
phi_7284_ = _e771;
phi_7262_ = 1f;
phi_7260_ = vec3<f32>(0.88f, 0.74f, 0.5f);
if (_e669 != 0f) {
if (_e669 < 0f) {
param_263 = 0.35f;
let _e774 = rot_f((&param_263));
let _e775 = (_e774 * _e666);
w_4 = _e775;
param_264 = (_e775 * vec2<f32>(2.2f, 3.4f));
let _e777 = noise_f((&param_264));
let _e779 = w_4[1u];
let _e784 = w_4[0u];
let _e790 = fract(((((_e779 * 17f) + (5f * _e777)) + (0.7f * sin((_e784 * 4f)))) * 0.15915494f));
param_265 = 0.82f;
param_266 = 1f;
param_267 = _e790;
let _e792 = bdO_f((&param_265), (&param_266), (&param_267));
param_268 = (_e666 * 90f);
let _e796 = noise_f((&param_268));
phi_7263_ = ((mix(0.62f, 1.22f, (smoothstep(0f, 0.72f, _e790) * _e792)) + (0.16f * (_e796 - 0.5f))) - (0.1f * _e777));
phi_7261_ = mix(vec3<f32>(0.88f, 0.74f, 0.5f), vec3<f32>(0.95f, 0.68f, 0.4f), vec3(max(-(_e669), 0f)));
} else {
param_269 = -0.5f;
let _e806 = rot_f((&param_269));
let _e808 = (_e806 * (_e666 - vec2<f32>(0.15f, 0.1f)));
w_5 = _e808;
let _e810 = w_5[0u];
let _e811 = abs(_e810);
let _e813 = w_5[1u];
let _e822 = abs((fract((((_e813 - (0.75f * _e811)) + ((0.2f * _e811) * _e811)) * 4.7619047f)) - 0.5f));
param_270 = 0f;
param_271 = 0.035f;
param_272 = abs((_e811 - 0.012f));
let _e825 = bdO_f((&param_270), (&param_271), (&param_272));
param_273 = 0.6f;
let _e831 = rot_f((&param_273));
param_274 = ((_e831 * _e808) * 38f);
let _e834 = noise_f((&param_274));
phi_7263_ = (((0.78f + (0.3f * smoothstep(0.05f, 0.4f, (0.5f - _e822)))) + (0.14f * _e834)) - (0.25f * smoothstep(0.3f, 0.42f, _e822)));
phi_7261_ = mix(vec3<f32>(0.88f, 0.74f, 0.5f), mix(vec3<f32>(0.2f, 0.42f, 0.1f), vec3<f32>(0.62f, 0.72f, 0.3f), vec3(clamp((_e825 + (0.75f * smoothstep((0.44f - (_e658 * 3f)), 0.49f, _e822))), 0f, 1f))), vec3(max(_e669, 0f)));
}
let _e851 = phi_7263_;
let _e853 = phi_7261_;
param_275 = ((_e666 * 1.7f) + vec2((0.05f * sin((_e627 * 0.07f)))));
let _e860 = noise_f((&param_275));
param_276 = (_e666 * 5f);
let _e862 = noise_f((&param_276));
phi_7284_ = mix(_e771, smoothstep(0.3f, 0.75f, (_e860 + (0.3f * _e862))), (_e670 * (0.4f + (0.6f * max(_e669, 0f)))));
phi_7262_ = _e851;
phi_7260_ = _e853;
}
let _e872 = phi_7284_;
let _e874 = phi_7262_;
let _e876 = phi_7260_;
let _e879 = given.uOwn[1i];
param_277 = (_e666 * vec2<f32>(70f, 190f));
let _e888 = noise_f((&param_277));
param_278 = 0.003f;
param_279 = 0.02f;
param_280 = _e658;
let _e890 = bdO_f((&param_278), (&param_279), (&param_280));
let _e897 = given.uOwn[2i];
let _e902 = exp2((-(select(0.5f, 0.62f, (_e897 < 0f))) * _e897));
let _e905 = given.uOwn[3i];
let _e906 = max(_e905, 0f);
let _e909 = (1f - max(-(_e905), 0f));
let _e913 = (((_e666 - vec2<f32>(0.1f, -0.42f)) / vec2(_e902)) + vec2<f32>(0.1f, -0.42f));
qs = _e913;
bug = vec4<f32>(0f, 0f, 0f, 0f);
let _e914 = bdW;
let _e918 = bdW[1u];
let _e923 = qs[1u];
let _e930 = floor((log(max((1f - ((_e923 + 0.2f) * 0.46511626f)), 0.06f)) * -4.4814916f));
phi_7304_ = 0f;
phi_7299_ = vec3<f32>(0f, 0f, 0f);
phi_7294_ = 1f;
phi_7289_ = (mix(_e876, mix(vec3<f32>(0.035f, 0.05f, 0.075f), vec3<f32>(0.17f, 0.3f, 0.22f), vec3(step(0f, _e879))), vec3(abs(_e879))) * (mix(1f, _e874, _e670) * (0.93f + ((0.13f * _e888) * _e890))));
phi_7278_ = 1000f;
phi_7274_ = bdBug(vec2<f32>(9f, 9f), 0f, 0.1f, 0f, 0f, 0f, 0f, 0f, vec4<f32>(0f, 0f, 0f, 0f));
phi_7270_ = bdBug(vec2<f32>(9f, 9f), 0f, 0.1f, 0f, 0f, 0f, 0f, 0f, vec4<f32>(0f, 0f, 0f, 0f));
phi_7267_ = 1000f;
phi_7264_ = 1i;
loop {
let _e932 = phi_7304_;
let _e934 = phi_7299_;
let _e936 = phi_7294_;
let _e938 = phi_7289_;
let _e940 = phi_7278_;
let _e942 = phi_7274_;
let _e944 = phi_7270_;
let _e946 = phi_7267_;
let _e948 = phi_7264_;
local_25 = _e944;
local_26 = _e942;
local_27 = _e946;
local_8 = _e940;
local_9 = _e940;
local_10 = _e938;
local_11 = _e936;
local_12 = _e936;
local_13 = _e934;
local_14 = _e932;
local_15 = _e932;
local_16 = _e932;
if (_e948 >= 0i) {
let _e951 = (_e930 + f32(_e948));
if ((_e951 < 0f) || (_e951 > 9f)) {
phi_7431_ = _e932;
phi_7419_ = _e934;
phi_7418_ = _e936;
phi_7417_ = _e938;
phi_7393_ = _e940;
phi_7381_ = _e942;
phi_7380_ = _e944;
phi_7379_ = _e946;
continue;
}
let _e955 = pow(0.8f, _e951);
let _e956 = (0.5f * _e955);
let _e958 = ((_e951 * 0.775f) + 0.1f);
let _e960 = qs[0u];
phi_7351_ = _e944;
phi_7342_ = _e946;
phi_7328_ = _e932;
phi_7322_ = _e938;
phi_7320_ = _e936;
phi_7313_ = 0i;
phi_7420_ = _e934;
phi_7394_ = _e940;
phi_7382_ = _e942;
loop {
let _e966 = phi_7351_;
let _e968 = phi_7342_;
let _e970 = phi_7328_;
let _e972 = phi_7322_;
let _e974 = phi_7320_;
let _e976 = phi_7313_;
let _e978 = phi_7420_;
let _e980 = phi_7394_;
let _e982 = phi_7382_;
local_17 = _e970;
local_18 = _e978;
local_19 = _e974;
local_20 = _e972;
local_21 = _e980;
local_22 = _e982;
local_23 = _e966;
local_24 = _e968;
if (_e976 <= 1i) {
let _e985 = (floor((((_e960 / _e956) - _e958) - 0.5f)) + f32(_e976));
let _e991 = vec2<f32>((((_e985 + 0.5f) + _e958) * _e956), (1.95f - (2.15f * _e955)));
c_10 = _e991;
let _e998 = given.uOwn[4i];
if (length((_e913 - _e991)) > (_e955 * ((0.46f + (0.06f * _e906)) + (0.1f * max(-(_e998), 0f))))) {
phi_7454_ = _e966;
phi_7452_ = _e968;
phi_7446_ = _e970;
phi_7437_ = _e972;
phi_7432_ = _e974;
phi_7421_ = _e978;
phi_7395_ = _e980;
phi_7383_ = _e982;
continue;
}
param_281 = vec2<f32>((_e985 + 31f), ((_e951 * 7f) + 3f));
let _e1009 = hash22_f((&param_281));
param_282 = vec2<f32>((_e985 + 77f), ((_e951 * 5f) + 11f));
let _e1014 = hash22_f((&param_282));
let _e1019 = vec4<f32>(_e1009.x, _e1009.y, _e1014.x, _e1014.y);
h_3 = _e1019;
let _e1030 = c_10;
c_10 = (_e1030 + (((((_e1019.xy - vec2<f32>(0.5f, 0.5f)) * _e909) * 0.16f) + (((_e1019.zw - vec2<f32>(0.5f, 0.5f)) * _e906) * vec2<f32>(0.2f, 0.4f))) * _e956));
let _e1040 = c_10[0u];
let _e1043 = c_10[1u];
c_10[1u] = (_e1043 + ((((_e909 * 0.02f) * _e955) * (fract(((_e951 * 0.62f) + 0.3f)) - 0.5f)) * _e1040));
let _e1045 = c_10;
let _e1048 = (((_e1045 - vec2<f32>(0.1f, -0.42f)) * _e902) + vec2<f32>(0.1f, -0.42f));
c_10 = _e1048;
let _e1052 = h_3[2u];
let _e1059 = ((((0.205f * _e955) * _e902) * (0.8f + (0.3f * _e1052))) * (1f - (0.22f * min(_e998, 0f))));
let _e1060 = (_e666 - _e1048);
let _e1061 = dot(_e1060, _e1060);
if (_e1061 > ((3.4f * _e1059) * _e1059)) {
phi_7454_ = _e966;
phi_7452_ = _e968;
phi_7446_ = _e970;
phi_7437_ = _e972;
phi_7432_ = _e974;
phi_7421_ = _e978;
phi_7395_ = _e980;
phi_7383_ = _e982;
continue;
}
let _e1067 = c_10[0u];
param_283 = (_e673 + 1.05f);
param_284 = (_e673 + 1.07f);
param_285 = (_e1067 + (_e1059 * 0.6f));
let _e1070 = bdO_f((&param_283), (&param_284), (&param_285));
param_286 = (_e675 + 0.99f);
param_287 = (_e675 + 1.05f);
let _e1073 = c_10[1u];
param_288 = _e1073;
let _e1074 = bdO_f((&param_286), (&param_287), (&param_288));
param_289 = 6.5f;
param_290 = 9f;
param_291 = _e951;
let _e1076 = bdO_f((&param_289), (&param_290), (&param_291));
let _e1078 = (_e1059 * ((_e1070 * _e1074) * _e1076));
if (_e1078 < 0.004f) {
phi_7454_ = _e966;
phi_7452_ = _e968;
phi_7446_ = _e970;
phi_7437_ = _e972;
phi_7432_ = _e974;
phi_7421_ = _e978;
phi_7395_ = _e980;
phi_7383_ = _e982;
continue;
}
let _e1082 = ((_e951 == 1f) && (_e985 == -1f));
phi_3510_ = _e1082;
if _e1082 {
phi_3510_ = (_e669 == 0f);
}
let _e1085 = phi_3510_;
let _e1087 = h_3[3u];
let _e1092 = h_3[0u];
let _e1096 = (((_e909 * (_e1087 - 0.5f)) * 0.36f) + ((_e906 * (_e1092 - 0.5f)) * 3.6f));
let _e1098 = h_3[1u];
let _e1099 = (_e951 < 0.5f);
let _e1103 = floor(min((_e1098 * select(5f, 2.6f, _e1099)), 4f));
param_292 = _e1096;
let _e1104 = rot_f((&param_292));
let _e1106 = abs((_e951 - 0.6f));
let _e1112 = ((-(_e914.xz) / vec2(max(_e918, 0.3f))) * _e1078);
if _e1085 {
let _e1114 = given.uMic;
param_293 = 0.9f;
param_294 = 1.1f;
param_295 = length((((_e1060 * _e1104) / vec2(_e1078)) * vec2<f32>(2f, 1.0526316f)));
let _e1122 = bdO_f((&param_293), (&param_294), (&param_295));
phi_7442_ = (_e972 * (1f + ((0.07f + (0.2f * _e1114)) * _e1122)));
phi_7334_ = _e974;
} else {
let _e1129 = table_1[i32(_e1103)][0u];
let _e1132 = given.uOwn[6i];
let _e1134 = max(-(_e1132), 0f);
let _e1136 = (_e1129 + (0.45f * _e1134));
let _e1140 = vec2(_e1078);
let _e1141 = (((_e1060 - (_e1112 * 0.3f)) * _e1104) / _e1140);
let _e1145 = length((_e1141 / vec2<f32>((_e1136 + 0.1f), 0.94f)));
let _e1153 = length(((((_e1060 - (_e1112 * 0.62f)) * _e1104) / _e1140) / vec2<f32>((_e1136 + 0.2f), 1.1f)));
phi_7316_ = _e1153;
phi_7315_ = _e1145;
if (_e1132 < 0f) {
y = _e1141;
let _e1156 = y[0u];
y[0u] = abs(_e1156);
let _e1158 = y;
let _e1167 = (0.12f + (0.95f * min(length(((_e1158 - vec2<f32>(0.45f, 0.36f)) * vec2<f32>(2f, 2.631579f))), length(((_e1158 - vec2<f32>(0.3f, -0.28f)) * vec2<f32>(2.5f, 2.3809524f))))));
phi_7316_ = mix(_e1153, ((_e1167 * 0.8f) + 0.1f), _e1134);
phi_7315_ = mix(_e1145, _e1167, _e1134);
}
let _e1173 = phi_7316_;
let _e1175 = phi_7315_;
param_296 = 0.65f;
param_297 = 1.2f;
param_298 = _e1175;
let _e1176 = bdO_f((&param_296), (&param_297), (&param_298));
param_299 = 0.4f;
param_300 = 1.4f;
param_301 = _e1173;
let _e1179 = bdO_f((&param_299), (&param_300), (&param_301));
param_302 = 2.2f;
param_303 = 3.4f;
param_304 = (_e1061 / (_e1078 * _e1078));
let _e1183 = bdO_f((&param_302), (&param_303), (&param_304));
phi_7442_ = _e972;
phi_7334_ = (_e974 * ((1f - (0.62f * _e1176)) * (1f - ((0.55f * _e1179) * _e1183))));
}
let _e1189 = phi_7442_;
let _e1191 = phi_7334_;
let _e1193 = ((_e1104 * vec2<f32>(0.17f, 0.02f)) * _e1078);
let _e1195 = ((0.95f * _e1078) + 0.02f);
let _e1199 = (_e658 * (0.8f + (0.7f * min(_e1106, 2f))));
let _e1202 = ((0.032f * _e1078) + (0.15f * _e658));
let _e1204 = (_e661 * _e1195);
let _e1206 = (((_e1060 - _e1193) + _e1204) * vec2<f32>(1f, 0.75f));
let _e1208 = (_e1206 - (vec2<f32>(-0.5f, 0.6f) * _e1202));
let _e1209 = (0.3f * _e1202);
if _e1085 {
phi_7324_ = 0f;
} else {
phi_7324_ = (0.5f * _e1078);
}
let _e1215 = phi_7324_;
param_305 = _e1060;
param_306 = (_e1193 - (_e661 * _e1215));
param_307 = (_e1193 - _e1204);
let _e1219 = bdSeg_f((&param_305), (&param_306), (&param_307));
param_308 = (_e1209 - (0.5f * _e1199));
param_309 = (_e1209 + _e1199);
param_310 = _e1219;
let _e1220 = bdO_f((&param_308), (&param_309), (&param_310));
let _e1222 = (_e1202 * 1.7f);
param_311 = (_e1222 - _e1199);
param_312 = (_e1222 + _e1199);
param_313 = length(_e1206);
let _e1226 = bdO_f((&param_311), (&param_312), (&param_313));
let _e1227 = (1f - _e670);
let _e1229 = (_e1226 * _e1227);
let _e1230 = max(((0.8f * _e1220) * _e1227), _e1229);
phi_7449_ = _e970;
phi_7424_ = _e978;
if (_e1230 > _e970) {
let _e1232 = bdKey;
let _e1235 = given.uKeys;
phi_7449_ = _e1230;
phi_7424_ = (_e1232 * (mix(0.1f, 0.05f, _e1229) + ((1f + (3f * _e1235)) / (1f + ((6f * dot(_e1208, _e1208)) / ((_e1202 * _e1202) + ((2f * _e1199) * _e1199)))))));
}
let _e1250 = phi_7449_;
let _e1252 = phi_7424_;
let _e1257 = vec2(_e1078);
param_314 = _e1060;
param_315 = _e1193;
param_316 = (_e1193 + (((_e1112 * _e1195) / _e1257) * 0.95f));
let _e1261 = bdSeg_f((&param_314), (&param_315), (&param_316));
param_317 = 0.0015f;
param_318 = (0.007f + _e658);
param_319 = _e1261;
let _e1262 = bdO_f((&param_317), (&param_318), (&param_319));
let _e1265 = (_e1191 * (1f - ((select(0.35f, 0.5f, _e1085) * _e1227) * _e1262)));
let _e1270 = (((_e1060 + ((_e661 * 0.28f) * _e1078)) * _e1104) / _e1257);
l_1 = _e1270;
let _e1275 = given.uOwn[6i];
let _e1279 = ((abs(_e998) * 0.25f) + (0.4f * max(-(_e1275), 0f)));
phi_3932_ = _e1085;
if !(_e1085) {
let _e1282 = l_1[0u];
if (_e1099 || (_e1103 > 3.5f)) {
phi_7335_ = 0.9f;
} else {
phi_7335_ = select(0.63f, 0.75f, ((_e1103 < 0.5f) || (_e1103 > 2.5f)));
}
let _e1291 = phi_7335_;
phi_3932_ = (abs(_e1282) > (_e1279 + _e1291));
}
let _e1295 = phi_3932_;
phi_3950_ = _e1295;
if !(_e1295) {
let _e1298 = l_1[1u];
let _e1299 = (_e1103 < 0.5f);
phi_3950_ = (abs((_e1298 - select(0.03f, 0.19f, _e1299))) > (_e1279 + select(1.12f, 1.25f, _e1299)));
}
let _e1307 = phi_3950_;
if _e1307 {
phi_7454_ = _e966;
phi_7452_ = _e968;
phi_7446_ = _e1250;
phi_7437_ = _e1189;
phi_7432_ = _e1265;
phi_7421_ = _e1252;
phi_7395_ = _e980;
phi_7383_ = _e982;
continue;
}
let _e1309 = l_1[0u];
let _e1313 = l_1[1u];
let _e1318 = (max((abs(_e1309) * 1.3f), abs(_e1313)) - select(0f, 0.2f, (_e951 == _e930)));
phi_7455_ = _e966;
phi_7453_ = _e968;
phi_7404_ = _e980;
phi_7392_ = _e982;
if (_e1318 < _e968) {
let _e1325 = ((fract(((_e627 * 0.045f) + (_e951 * 0.31f))) * 4f) - 2f);
let _e1329 = select(0f, 1f, ((_e951 == 0f) && (_e985 == 0f)));
let _e1330 = c_10[0u];
let _e1334 = c_10[1u];
param_320 = vec2<f32>(clamp(((_e1330 + 1.2f) * 0.41666666f), 0f, 1f), clamp((1f - ((_e1334 + 0.35f) * 0.6666667f)), 0f, 1f));
let _e1340 = piece_f((&param_320));
let _e1343 = given.uEnergy;
let _e1349 = given.uPhrase;
let _e1351 = c_10[0u];
let _e1354 = c_10[0u];
param_321 = 1.4f;
param_322 = 2f;
param_323 = abs(_e1325);
let _e1361 = bdO_f((&param_321), (&param_322), (&param_323));
let _e1364 = clamp((clamp((_e1340.w * (0.6f + (0.5f * _e1343))), 0f, 1f) + (((0.7f * _e1349) * exp(((-((_e1351 - _e1325)) * (_e1354 - _e1325)) * 7f))) * _e1361)), 0f, 1f);
let _e1365 = c_10;
let _e1369 = given.uHits;
let _e1370 = (1f - _e1369);
let _e1372 = (length((_e1365 - vec2<f32>(0.2f, -0.2f))) - (1.6f * _e1370));
let _e1376 = h_3[3u];
let _e1386 = (_e1329 * _e1369);
let _e1388 = h_3[0u];
param_324 = fract(((_e1388 * 3f) + (_e985 * 0.19f)));
let _e1393 = band_f((&param_324));
param_325 = 0f;
param_326 = 1f;
param_327 = _e951;
let _e1406 = bdO_f((&param_325), (&param_326), (&param_327));
phi_7455_ = bdBug(_e1270, _e1096, (((0.9f * _e658) + (((0.0035f * min(_e1106, 3f)) * (0.4f + _e683)) * _e902)) / _e1078), _e1103, (0.26f * clamp(((_e1364 * (0.3f + (0.7f * _e1376))) + (((_e1329 * 4f) * _e1369) * _e1370)), 0f, 1f)), _e1386, clamp(((((0.75f * _e1364) + ((0.9f * _e1393) * _e1343)) + _e1386) + ((0.8f * _e1369) * exp(((-(_e1372) * _e1372) * 9f)))), 0f, 1f), _e1406, _e1019);
phi_7453_ = _e1318;
phi_7404_ = _e968;
phi_7392_ = _e966;
}
let _e1409 = phi_7455_;
let _e1411 = phi_7453_;
let _e1413 = phi_7404_;
let _e1415 = phi_7392_;
phi_7454_ = _e1409;
phi_7452_ = _e1411;
phi_7446_ = _e1250;
phi_7437_ = _e1189;
phi_7432_ = _e1265;
phi_7421_ = _e1252;
phi_7395_ = _e1413;
phi_7383_ = _e1415;
continue;
} else {
break;
}
continuing {
let _e1417 = phi_7454_;
let _e1419 = phi_7452_;
let _e1421 = phi_7446_;
let _e1423 = phi_7437_;
let _e1425 = phi_7432_;
let _e1427 = phi_7421_;
let _e1429 = phi_7395_;
let _e1431 = phi_7383_;
phi_7351_ = _e1417;
phi_7342_ = _e1419;
phi_7328_ = _e1421;
phi_7322_ = _e1423;
phi_7320_ = _e1425;
phi_7313_ = (_e976 + 1i);
phi_7420_ = _e1427;
phi_7394_ = _e1429;
phi_7382_ = _e1431;
}
}
let _e1805 = local_17;
phi_7431_ = _e1805;
let _e1808 = local_18;
phi_7419_ = _e1808;
let _e1811 = local_19;
phi_7418_ = _e1811;
let _e1814 = local_20;
phi_7417_ = _e1814;
let _e1817 = local_21;
phi_7393_ = _e1817;
let _e1820 = local_22;
phi_7381_ = _e1820;
let _e1823 = local_23;
phi_7380_ = _e1823;
let _e1826 = local_24;
phi_7379_ = _e1826;
continue;
} else {
break;
}
continuing {
let _e1434 = phi_7431_;
let _e1436 = phi_7419_;
let _e1438 = phi_7418_;
let _e1440 = phi_7417_;
let _e1442 = phi_7393_;
let _e1444 = phi_7381_;
let _e1446 = phi_7380_;
let _e1448 = phi_7379_;
phi_7304_ = _e1434;
phi_7299_ = _e1436;
phi_7294_ = _e1438;
phi_7289_ = _e1440;
phi_7278_ = _e1442;
phi_7274_ = _e1444;
phi_7270_ = _e1446;
phi_7267_ = _e1448;
phi_7264_ = (_e948 - 1i);
}
}
let _e1829 = local_25;
phi_7269_ = _e1829;
let _e1834 = local_27;
phi_7266_ = _e1834;
phi_7265_ = 0i;
loop {
let _e1451 = phi_7269_;
let _e1453 = phi_7266_;
let _e1455 = phi_7265_;
if (_e1455 < 2i) {
let _e1457 = (_e1453 > 1.6f);
phi_4146_ = _e1457;
if !(_e1457) {
let _e1460 = bug[3u];
phi_4146_ = (_e1460 > 0.995f);
}
let _e1463 = phi_4146_;
if _e1463 {
break;
}
let _e1466 = given.uOwn[6i];
if (_e1466 == 0f) {
param_328 = _e1451;
let _e1468 = bdDraw_f((&param_328));
b2_ = _e1468;
} else {
param_329 = _e1451;
let _e1469 = bdThing_f((&param_329));
b2_ = _e1469;
}
let _e1470 = b2_;
let _e1473 = b2_[3u];
let _e1474 = (_e1470.xyz * _e1473);
let _e1475 = b2_[3u];
let _e1481 = bug[3u];
let _e1484 = bug;
bug = (_e1484 + (vec4<f32>(_e1474.x, _e1474.y, _e1474.z, _e1475) * (1f - _e1481)));
let _e1487 = local_8;
let _e1490 = local_9;
local_28 = select(9f, _e1490, (_e1487 < 1.15f));
continue;
} else {
break;
}
continuing {
let _e1831 = local_26;
phi_7269_ = _e1831;
let _e1836 = local_28;
phi_7266_ = _e1836;
phi_7265_ = (_e1455 + 1i);
}
}
let _e1493 = (_e666 - vec2<f32>(0.3f, -0.25f));
let _e1496 = given.uKind[4i];
let _e1498 = given.uHits;
let _e1500 = dot(_e1493, _e1493);
let _e1506 = bdKey;
let _e1512 = bdSky;
let _e1517 = q0_[0u];
let _e1522 = q0_[1u];
let _e1530 = local_10;
let _e1533 = local_11;
let _e1536 = local_12;
let _e1544 = (mix(1f, 0.25f, _e695) * (0.5f + (0.8f / _e688)));
let _e1546 = bug[3u];
let _e1549 = bug;
let _e1554 = local_13;
let _e1557 = local_14;
let _e1559 = local_15;
let _e1561 = local_16;
phi_7307_ = mix((((((_e1530 * (((((_e1496 * _e1498) * exp((_e1500 * -16f))) * 1.2f) + (((((_e1506 * (0.34f + (0.95f * _e872))) * _e689) * 1.5f) + _e1512) * mix(1f, 0.1f, _e695))) * ((0.5f + (0.5f * smoothstep(0f, 0.12f, (_e674 - _e1517)))) * (0.6f + (0.4f * smoothstep(0f, 0.2f, (_e1522 - _e672))))))) * _e1533) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.86f, 0.92f, 1.1f), vec3((1f - _e1536)))) * (1f - _e1546)) + (_e1549.xyz * _e1544)), (_e1554 * _e1544), vec3<f32>(_e1557, _e1559, _e1561));
}
let _e1565 = phi_7307_;
let _e1566 = max(smoothstep(_e710, _e658, (_e712 - _e674)), _e718);
phi_7308_ = _e1565;
if (_e1566 > 0f) {
let _e1568 = q0_[1u];
let _e1569 = q0_[0u];
param_330 = mix(vec2<f32>(_e1568, (_e1569 * 0.3f)), _e678.yx, vec2(_e718));
param_331 = _e680;
let _e1575 = bdWood_f((&param_330), (&param_331));
let _e1576 = bdKey;
let _e1580 = bdSky;
let _e1586 = bdKey;
let _e1588 = bdSky;
phi_7308_ = mix(_e1565, mix(((_e1575 * (((_e1576 * mix(0.5f, 1.1f, _e718)) * _e689) + _e1580)) * mix(1f, 0.2f, _e695)), ((_e680 * 0.1f) * ((_e1586 * 0.3f) + _e1588)), vec3(_e722)), vec3(_e1566));
}
let _e1596 = phi_7308_;
phi_7309_ = _e1596;
if (_e731 > 0f) {
let _e1599 = qc[1u];
let _e1600 = (_e1599 - 0.2f);
let _e1604 = (_e1600 - (floor((_e1600 / 0.3f)) * 0.3f));
let _e1606 = qc[0u];
let _e1607 = (_e1606 + 0.35f);
let _e1614 = vec2<f32>(((_e1607 - (floor((_e1607 / 0.9f)) * 0.9f)) - 0.45f), (_e1604 - 0.15f));
param_332 = _e705.xy;
param_333 = (_e680 * 0.75f);
let _e1617 = bdWood_f((&param_332), (&param_333));
let _e1618 = bdKey;
let _e1620 = bdSky;
param_334 = 0.27f;
param_335 = 0.3f;
param_336 = _e1604;
let _e1625 = bdO_f((&param_334), (&param_335), (&param_336));
param_337 = -1.2f;
param_338 = 1.2f;
let _e1629 = qc[0u];
param_339 = _e1629;
let _e1630 = bdO_f((&param_337), (&param_338), (&param_339));
let _e1634 = bdKey;
param_340 = 0f;
param_341 = 0.05f;
param_342 = length((_e1614 - vec2<f32>(-0.015f, 0.02f)));
let _e1637 = bdO_f((&param_340), (&param_341), (&param_342));
let _e1641 = bdSky;
param_343 = 0.03f;
param_344 = 0.06f;
param_345 = length(_e1614);
let _e1646 = bdO_f((&param_343), (&param_344), (&param_345));
phi_7309_ = mix(_e1596, mix((((_e1617 * ((_e1618 * 0.16f) + (_e1620 * 0.6f))) * mix(0.2f, 1f, (smoothstep(0f, 0.03f, _e1604) * _e1625))) * (0.6f + (0.5f * _e1630))), (vec3<f32>(0.5f, 0.34f, 0.12f) * ((_e1634 * (0.06f + (0.5f * _e1637))) + (_e1641 * 0.4f))), vec3(_e1646)), vec3(_e731));
}
let _e1652 = phi_7309_;
phi_7311_ = _e1652;
if (_e735 > 0f) {
param_346 = _e678;
param_347 = (_e680 * 1.35f);
let _e1655 = bdWood_f((&param_346), (&param_347));
let _e1656 = bdKey;
let _e1659 = bdSky;
let _e1662 = qt[1u];
param_348 = 0f;
param_349 = 0.025f;
param_350 = abs((_e1662 - _e672));
let _e1665 = bdO_f((&param_348), (&param_349), (&param_350));
let _e1670 = bdKey;
let _e1673 = bdSky;
phi_7311_ = mix(_e1652, mix(((_e1655 * (((_e1656 * 0.8f) * _e689) + _e1659)) * (0.75f + (0.6f * _e1665))), ((_e680 * 0.25f) * (((_e1670 * 0.3f) * _e689) + _e1673)), vec3(smoothstep(_e710, _e658, ((-0.585f - _e671) - _e737)))), vec3(_e735));
}
let _e1681 = phi_7311_;
let _e1686 = ((_e666 + (_e661 * 0.1f)) - vec2<f32>(0.34f, (-0.6f - _e671)));
q1_ = _e1686;
let _e1689 = (length((_e1686 * vec2<f32>(1f, 1.6129032f))) - 0.2f);
let _e1691 = q1_[1u];
let _e1692 = (_e1691 < 0.06f);
phi_4484_ = _e1692;
if _e1692 {
phi_4484_ = (abs(_e1689) < 0.1f);
}
let _e1696 = phi_4484_;
phi_7312_ = _e1681;
if _e1696 {
let _e1697 = (2f * _e658);
param_351 = (0.02f - _e1697);
param_352 = (_e1697 + 0.028f);
param_353 = abs(_e1689);
let _e1703 = bdO_f((&param_351), (&param_352), (&param_353));
let _e1711 = (normalize(_e1686) * ((2f * clamp(((_e1689 * 20.833334f) + 0.5f), 0f, 1f)) - 1f));
param_354 = reflect(_e648, normalize(vec3<f32>(_e1711.x, _e1711.y, 0.45f).xzy));
param_355 = 0.12f;
let _e1718 = bdEnv_f((&param_354), (&param_355));
param_356 = 0.02f;
param_357 = 0.05f;
let _e1720 = q1_[1u];
param_358 = _e1720;
let _e1721 = bdO_f((&param_356), (&param_357), (&param_358));
phi_7312_ = mix(_e1681, (vec3<f32>(0.62f, 0.42f, 0.15f) * _e1718), vec3((_e1703 * _e1721)));
}
let _e1726 = phi_7312_;
let _e1727 = (*p_7)[1u];
let _e1728 = (*p_7)[0u];
let _e1733 = given.uCue;
let _e1735 = (((_e1727 + (0.32f * _e1728)) + 0.8f) - (1.3f * _e1733));
param_359 = 0.1f;
param_360 = 0.15f;
param_361 = abs(_e1735);
let _e1737 = bdO_f((&param_359), (&param_360), (&param_361));
let _e1753 = bdKey;
return (_e1726 + (_e1753 * ((_e1737 * smoothstep(0f, 0.02f, (abs((_e1735 - 0.02f)) - 0.008f))) * (((((0.26f * (1f - _e670)) * _e1733) * (1f - _e722)) * (1f - _e731)) * (1f - _e735)))));
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_362: vec2<f32>;
var param_363: vec2<f32>;
var param_364: vec3<f32>;
var phi_7489_: vec3<f32>;
let _e484 = given.uVar;
if (_e484 < 0.5f) {
let _e486 = (*p_8);
param_362 = _e486;
let _e487 = bdDrawer_f((&param_362));
phi_7489_ = _e487;
} else {
let _e488 = (*p_8);
param_363 = _e488;
let _e489 = bdBack_f((&param_363));
phi_7489_ = _e489;
}
let _e491 = phi_7489_;
param_364 = _e491;
let _e492 = screenOf_f((&param_364));
return _e492;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_365: f32;
var phi_7490_: f32;
let _e483 = given.uStand[0u];
param_365 = _e483;
let _e484 = rot_f((&param_365));
let _e485 = (*p_9);
(*p_9) = (_e484 * _e485);
let _e489 = given.uBend[0u];
if (_e489 > 1.5f) {
let _e491 = (6.2831855f / _e489);
let _e492 = (*p_9);
let _e493 = length(_e492);
if (_e493 > 0.00001f) {
let _e496 = (*p_9)[1u];
let _e498 = (*p_9)[0u];
phi_7490_ = atan2(_e496, _e498);
} else {
phi_7490_ = 0f;
}
let _e501 = phi_7490_;
let _e508 = abs(((_e501 - (floor((_e501 / _e491)) * _e491)) - (3.1415927f / _e489)));
(*p_9) = (vec2<f32>(cos(_e508), sin(_e508)) * _e493);
}
let _e515 = given.uBend[1u];
let _e517 = (*p_9);
let _e518 = (*p_9);
let _e523 = (*p_9);
(*p_9) = (_e523 * max(0.2f, (1f + ((0.55f * _e515) * dot(_e517, _e518)))));
let _e527 = given.uBend[2u];
let _e530 = (*p_9)[1u];
let _e533 = given.uTime;
let _e537 = (*p_9)[1u];
let _e545 = (*p_9)[0u];
let _e550 = (*p_9)[0u];
let _e559 = (*p_9);
(*p_9) = (_e559 + (vec2<f32>((sin(((_e530 * 9f) + (_e533 * 0.53f))) + (0.6f * sin(((_e537 * 21f) - (_e533 * 0.71f))))), (sin(((_e545 * 8f) - (_e533 * 0.47f))) + (0.6f * sin(((_e550 * 19f) + (_e533 * 0.67f)))))) * (0.02f * _e527)));
let _e561 = (*p_9);
let _e564 = given.uStand[3u];
let _e568 = given.uStand;
return ((_e561 / vec2(_e564)) + _e568.yz);
}
fn main_1() {
var param_366: vec2<f32>;
var param_367: vec2<f32>;
var param_368: vec3<f32>;
var param_369: vec2<f32>;
var param_370: vec3<f32>;
var param_371: f32;
var param_372: vec3<f32>;
var param_373: vec2<f32>;
var phi_7067_: vec2<f32>;
var phi_7068_: vec3<f32>;
let _e488 = gl_FragCoord_1[0u];
let _e491 = given.uRes[1u];
let _e493 = gl_FragCoord_1[1u];
let _e495 = gl_FragCoord_1;
let _e500 = vec4<f32>(_e488, (_e491 - _e493), _e495.z, _e495.w).xy;
let _e502 = given.uRes;
let _e506 = ((_e500 - (_e502 * 0.5f)) / vec2(_e491));
let _e508 = given.uSize;
let _e511 = (_e506 / vec2((0.5f + _e508)));
let _e513 = given.uWorld;
let _e514 = (_e513 > 0.5f);
phi_7067_ = _e511;
if _e514 {
param_366 = _e511;
let _e515 = worldStand_f((&param_366));
phi_7067_ = _e515;
}
let _e517 = phi_7067_;
param_367 = _e517;
let _e518 = render_f((&param_367));
let _e519 = max(_e518, vec3<f32>(0f, 0f, 0f));
phi_7068_ = _e519;
if _e514 {
param_368 = _e519;
param_369 = _e506;
let _e520 = worldColour_f((&param_368), (&param_369));
phi_7068_ = _e520;
}
let _e522 = phi_7068_;
param_370 = _e522;
let _e524 = given.uHue;
param_371 = _e524;
let _e525 = hueShift_f((&param_370), (&param_371));
param_372 = _e525;
let _e526 = grade_f((&param_372));
let _e528 = given.uTime;
param_373 = (_e500 + vec2((fract(_e528) * 91.7f)));
let _e533 = hash21_f((&param_373));
let _e538 = clamp((_e526 + vec3(((_e533 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e538.x, _e538.y, _e538.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
