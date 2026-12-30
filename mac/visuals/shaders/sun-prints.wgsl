const table_0: array<vec2<f32>, 5> = array<vec2<f32>, 5>(vec2<f32>(-0.05f, 0.3f), vec2<f32>(0.64f, -0.3f), vec2<f32>(-0.1f, -0.3f), vec2<f32>(-0.68f, 0.04f), vec2<f32>(0.18f, 0.06f));
const table_1: array<vec2<f32>, 5> = array<vec2<f32>, 5>(vec2<f32>(-0.6f, 0.2f), vec2<f32>(0.02f, 0.31f), vec2<f32>(0.66f, -0.2f), vec2<f32>(0.28f, -0.27f), vec2<f32>(-0.3f, -0.33f));
const table_2: array<vec4<f32>, 4> = array<vec4<f32>, 4>(vec4<f32>(-0.74f, -0.4f, 0.66f, 1.36f), vec4<f32>(0.2f, -0.47f, 1.87f, 0.98f), vec4<f32>(-0.62f, 0.5f, -0.75f, 0.95f), vec4<f32>(0.86f, -0.5f, 2f, 0.92f));
const table_3: array<vec4<f32>, 4> = array<vec4<f32>, 4>(vec4<f32>(-0.45f, 29f, 0.165f, 0f), vec4<f32>(0.3f, 21f, 0.2f, 1f), vec4<f32>(0.5f, 23f, 0.18f, 0.6f), vec4<f32>(-0.4f, 19f, 0.2f, 0.3f));
const table_4: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.5f, -0.42f, 1.45f, 0.64f), vec4<f32>(0.42f, -0.44f, 1.75f, 0.74f), vec4<f32>(0.86f, 0.36f, -2.6f, 0.6f), vec4<f32>(0.22f, -0.43f, 1.5f, 0.86f), vec4<f32>(0.22f, -0.43f, 1.35f, 0.74f), vec4<f32>(0.74f, 0.38f, -2.3f, 0.66f), vec4<f32>(-0.6f, -0.43f, 1.6f, 0.86f), vec4<f32>(-0.62f, 0.42f, -1.2f, 0.55f));
const table_5: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(1f, 0.0115f, -1f, 3f), vec4<f32>(1f, 0.012f, -1f, 23f), vec4<f32>(0.9f, 0.012f, -1f, 13f), vec4<f32>(1.15f, 0.0055f, 0.045f, 11f), vec4<f32>(1.1f, 0.0055f, 0.03f, 29f), vec4<f32>(0.9f, 0.006f, 0.06f, 47f), vec4<f32>(1.1f, 0.0055f, 0.05f, 53f), vec4<f32>(0.9f, 0.005f, 0.05f, 37f));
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
var<private> suStain: vec3<f32>;
var<private> suDye: vec3<f32>;
var<private> suLv: f32;
var<private> suKeep: f32;
var<private> suInk: vec3<f32>;
var<private> suT: f32;
var<private> suTint: vec3<f32>;
var<private> suFine: f32;
var<private> suSun: vec2<f32>;
var<private> suPx: f32;
var<private> suSoft: f32;
var<private> suWarp: vec4<f32>;
var<private> suWide: f32;
var<private> suHalf: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e466 = (*p);
(*p) = fract((_e466 * vec2<f32>(105.354f, 406.228f)));
let _e469 = (*p);
let _e470 = (*p);
let _e473 = (*p);
(*p) = (_e473 + vec2(dot(_e469, (_e470 + vec2<f32>(47.04f, 47.04f)))));
let _e477 = (*p)[0u];
let _e479 = (*p)[1u];
return fract((_e477 * _e479));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e466 = (*c);
let _e474 = (*c)[2u];
let _e478 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e466.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e478)) * _e474);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e468 = (*c_1);
let _e473 = (*c_1);
let _e479 = (*c_1)[2u];
let _e481 = (*c_1)[1u];
let _e484 = mix(vec4<f32>(_e468.z, _e468.y, -1f, 0.6666667f), vec4<f32>(_e473.y, _e473.z, 0f, -0.33333334f), vec4(step(_e479, _e481)));
q = _e484;
let _e487 = (*c_1)[0u];
let _e492 = (*c_1)[0u];
let _e497 = q[0u];
let _e498 = (*c_1)[0u];
r = mix(vec4<f32>(_e484.x, _e484.y, _e484.w, _e487), vec4<f32>(_e492, _e484.y, _e484.z, _e484.x), vec4(step(_e497, _e498)));
let _e503 = r[0u];
let _e505 = r[3u];
let _e507 = r[1u];
let _e509 = (_e503 - min(_e505, _e507));
let _e511 = r[2u];
let _e512 = r[3u];
let _e513 = r[1u];
let _e520 = r[0u];
let _e523 = r[0u];
return vec3<f32>(abs((_e511 + ((_e512 - _e513) / ((6f * _e509) + 0.000001f)))), (_e509 / (_e520 + 0.000001f)), _e523);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6023_: bool;
let _e470 = given.uCalm;
let _e471 = (_e470 <= 0f);
phi_6023_ = _e471;
if _e471 {
let _e473 = given.uPull;
phi_6023_ = (_e473 <= 0f);
}
let _e476 = phi_6023_;
if _e476 {
let _e477 = (*c_2);
return _e477;
}
let _e478 = (*c_2);
param = _e478;
let _e479 = gradeToHsv_f((&param));
h = _e479;
let _e481 = given.uArcMid;
let _e483 = given.uArcWide;
let _e485 = h[0u];
let _e493 = h[1u];
let _e496 = h[2u];
param_1 = vec3<f32>(fract((_e481 + (_e483 * sin((6.2831855f * (_e485 - 0.32f)))))), (_e493 * 0.9f), _e496);
let _e498 = gradeToRgb_f((&param_1));
let _e499 = (*c_2);
let _e501 = given.uPull;
(*c_2) = mix(_e499, _e498, vec3(_e501));
let _e504 = (*c_2);
let _e506 = (*c_2);
(*c_2) = mix(_e506, vec3(dot(_e504, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e470));
let _e510 = min(_e470, 0.5f);
let _e511 = (*c_2);
return ((_e511 * (1f - (0.2f * _e510))) + vec3((0.024f * _e510)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e467 = (*turn);
let _e468 = (_e467 * 6.2831855f);
let _e469 = cos(_e468);
let _e470 = (*c_3);
let _e472 = (*c_3);
let _e477 = (*c_3);
return (((_e470 * _e469) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e472) * sin(_e468))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e477)) * (1f - _e469)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e466 = (*c_4);
return dot(_e466, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6658_: f32;
var phi_6659_: vec3<f32>;
var phi_6660_: f32;
let _e470 = (*c_5);
let _e474 = given.uTouch[0u];
(*c_5) = (min(_e470, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e474)));
let _e478 = (*c_5);
let _e481 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e478, vec3((1f + (select(1.1f, 0.7f, (_e481 < 0f)) * _e481)))), vec3<f32>(0f, 0f, 0f));
let _e489 = (*c_5);
param_2 = _e489;
let _e490 = worldLight_f((&param_2));
let _e493 = given.uTouch[3u];
phi_6658_ = _e490;
if (_e493 > 0f) {
let _e495 = (*c_5);
(*c_5) = max((_e495 + vec3((_e493 * (1f - (2f * min(_e490, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e503 = (*c_5);
param_3 = _e503;
let _e504 = worldLight_f((&param_3));
phi_6658_ = _e504;
}
let _e506 = phi_6658_;
let _e508 = given.uToned;
if (_e508 > 0f) {
let _e510 = clamp(_e506, 0f, 1f);
if (_e510 < 0.5f) {
let _e514 = given.uTones[0i];
let _e517 = given.uTones[1i];
phi_6659_ = mix(_e514, _e517, vec3(smoothstep(0f, 0.5f, _e510)));
} else {
let _e523 = given.uTones[1i];
let _e526 = given.uTones[2i];
phi_6659_ = mix(_e523, _e526, vec3(smoothstep(0.5f, 1f, _e510)));
}
let _e531 = phi_6659_;
let _e532 = (*c_5);
(*c_5) = mix(_e532, _e531, vec3(_e508));
}
let _e535 = (*c_5);
param_4 = _e535;
let _e536 = worldLight_f((&param_4));
let _e538 = (*c_5);
let _e541 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e536), _e538, vec3((1f + (select(1.2f, 1f, (_e541 < 0f)) * _e541)))), vec3<f32>(0f, 0f, 0f));
let _e551 = given.uMist[3u];
if (_e551 > 0f) {
let _e554 = (*p_1)[1u];
let _e556 = clamp((0.5f + _e554), 0f, 1f);
let _e558 = given.uMistFrom;
if (_e558 < 0f) {
phi_6660_ = mix(1f, (1f - _e556), -(_e558));
} else {
phi_6660_ = mix(1f, _e556, _e558);
}
let _e565 = phi_6660_;
let _e566 = (*c_5);
let _e568 = given.uMist;
(*c_5) = mix(_e566, _e568.xyz, vec3(clamp((_e551 * mix(1f, (1.4f * _e565), abs(_e558))), 0f, 1f)));
}
let _e577 = (*c_5);
let _e579 = given.uEdge;
let _e580 = (*p_1);
return (_e577 * (1f - (_e579 * smoothstep(0.3f, 1.05f, length((_e580 * vec2<f32>(0.8f, 1.1f)))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_375_: bool;
var phi_382_: bool;
var phi_389_: bool;
let _e467 = (*uv)[0u];
let _e468 = (_e467 < 0f);
phi_375_ = _e468;
if !(_e468) {
let _e470 = (*uv)[0u];
phi_375_ = (_e470 > 1f);
}
let _e473 = phi_375_;
phi_382_ = _e473;
if !(_e473) {
let _e476 = (*uv)[1u];
phi_382_ = (_e476 < 0f);
}
let _e479 = phi_382_;
phi_389_ = _e479;
if !(_e479) {
let _e482 = (*uv)[1u];
phi_389_ = (_e482 > 1f);
}
let _e485 = phi_389_;
if _e485 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e486 = (*uv);
let _e487 = textureSample(uMapT, uMapS, _e486);
return _e487;
}
fn suDyed_f(e: ptr<function, f32>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e467 = (*d);
let _e469 = (*e);
let _e473 = (*d);
let _e475 = (*e);
let _e479 = (*d);
let _e481 = (*e);
let _e485 = (*d);
let _e487 = (*e);
return mix(mix(mix(mix(vec3<f32>(0.94f, 0.925f, 0.88f), mix(vec3<f32>(0.9f, 0.9f, 0.9f), _e467, vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(smoothstep(0f, 0.3f, _e469))), (_e473 * 0.92f), vec3(smoothstep(0.2f, 0.55f, _e475))), (_e479 * 0.58f), vec3(smoothstep(0.45f, 0.82f, _e481))), (_e485 * 0.3f), vec3(smoothstep(0.75f, 1.15f, _e487)));
}
fn suPrint_f(e_1: ptr<function, f32>) -> vec3<f32> {
let _e466 = (*e_1);
let _e470 = (*e_1);
let _e474 = (*e_1);
let _e478 = (*e_1);
return mix(mix(mix(mix(vec3<f32>(0.925f, 0.925f, 0.885f), vec3<f32>(0.62f, 0.765f, 0.86f), vec3(smoothstep(0f, 0.3f, _e466))), vec3<f32>(0.2f, 0.42f, 0.66f), vec3(smoothstep(0.2f, 0.55f, _e470))), vec3<f32>(0.045f, 0.165f, 0.4f), vec3(smoothstep(0.45f, 0.82f, _e474))), vec3<f32>(0.018f, 0.065f, 0.2f), vec3(smoothstep(0.75f, 1.15f, _e478)));
}
fn suCov_f(d_1: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
var phi_6194_: f32;
let _e467 = (*b);
let _e469 = (*b);
let _e470 = (*d_1);
let _e472 = (1f - smoothstep(-(_e467), _e469, _e470));
let _e475 = given.uOwn[7i];
phi_6194_ = _e472;
if (_e475 < 0f) {
let _e477 = (*b);
let _e478 = (0.6f * _e477);
let _e483 = (*d_1);
phi_6194_ = (_e472 * (1f + ((0.95f * _e475) * (1f - smoothstep((-2f * (0.0018f + _e478)), (-0.0018f - _e478), _e483)))));
}
let _e490 = phi_6194_;
return _e490;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e466 = (*n);
return fract((sin((_e466 * 127.1f)) * 43758.547f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e466 = (*a);
let _e467 = cos(_e466);
let _e468 = (*a);
let _e469 = sin(_e468);
return mat2x2<f32>(vec2<f32>(_e467, -(_e469)), vec2<f32>(_e469, _e467));
}
fn suLay_f(a_1: ptr<function, f32>) {
let _e466 = (*a_1);
let _e468 = suKeep;
(*a_1) = (clamp(_e466, 0f, 1f) * _e468);
let _e472 = given.uOwn[0i];
if (_e472 < 0f) {
let _e474 = suInk;
let _e475 = suDye;
let _e476 = (*a_1);
let _e477 = suT;
let _e478 = (*a_1);
suInk = mix(_e474, _e475, vec3((_e476 / max((1f - (_e477 * (1f - _e478))), 0.001f))));
}
let _e486 = (*a_1);
let _e488 = suT;
suT = (_e488 * (1f - _e486));
let _e490 = suTint;
let _e491 = suStain;
let _e492 = (*a_1);
let _e493 = suLv;
suTint = mix(_e490, _e491, vec3((_e492 * _e493)));
return;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e466 = (*x);
let _e468 = (clamp(_e466, 0f, 1f) * 15f);
let _e470 = i32(floor(_e468));
let _e473 = given.uBands[_e470];
let _e478 = given.uBands[min((_e470 + 1i), 15i)];
return mix(_e473, _e478, fract(_e468));
}
fn suRise_f(s: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_5: f32;
let _e468 = (*s);
param_5 = (_e468 * 0.9f);
let _e470 = band_f((&param_5));
let _e472 = given.uEnergy;
let _e476 = (*s);
let _e479 = given.uTravel;
let _e482 = (*seed);
return ((_e470 * (0.5f + (1.1f * _e472))) * (0.55f + (0.45f * sin((((_e476 * 9f) - (_e479 * 1.1f)) + _e482)))));
}
fn suLine_f(d_2: ptr<function, f32>, w: ptr<function, f32>, b_1: ptr<function, f32>) -> f32 {
let _e468 = (*w);
let _e469 = (*b_1);
let _e471 = (*w);
let _e472 = (*b_1);
let _e474 = (*d_2);
let _e477 = (*w);
let _e479 = (*w);
let _e480 = (*b_1);
let _e481 = (*w);
return (((1f - smoothstep((_e468 - _e469), (_e471 + _e472), _e474)) * _e477) / (_e479 + (0.8f * max((_e480 - _e481), 0f))));
}
fn suArc_f(q_1: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> vec2<f32> {
var e_2: vec2<f32>;
let _e468 = (*k);
if (abs(_e468) < 0.004f) {
(*k) = 0.004f;
}
let _e471 = (*k);
let _e473 = (*q_1)[0u];
let _e475 = (*k);
let _e477 = (*q_1)[1u];
let _e480 = vec2<f32>((_e471 * _e473), (1f - (_e475 * _e477)));
e_2 = _e480;
let _e482 = e_2[0u];
let _e484 = e_2[1u];
let _e489 = (*k);
return (vec2<f32>(atan2(_e482, _e484), (1f - length(_e480))) / vec2(_e489));
}
fn suStem_f(p_2: ptr<function, vec2<f32>>, base: ptr<function, vec2<f32>>, ang: ptr<function, f32>, len: ptr<function, f32>, k_1: ptr<function, f32>, seed_1: ptr<function, f32>, lift: ptr<function, f32>) -> vec3<f32> {
var param_6: f32;
var q_2: vec2<f32>;
var a_2: vec2<f32>;
var param_7: vec2<f32>;
var param_8: f32;
let _e479 = given.uOwn[7i];
let _e480 = max(_e479, 0f);
let _e481 = (*ang);
let _e485 = given.uTime;
let _e487 = (*seed_1);
param_6 = (_e481 + ((0.02f + (0.07f * _e480)) * sin(((_e485 * 0.13f) + _e487))));
let _e492 = rot_f((&param_6));
let _e493 = (*p_2);
let _e494 = (*base);
let _e497 = (*len);
let _e499 = ((_e492 * (_e493 - _e494)) / vec2(_e497));
q_2 = _e499;
let _e500 = suSun;
let _e502 = (*lift);
let _e505 = q_2[0u];
let _e508 = (_e499 + (((_e492 * _e500) * _e502) * clamp(_e505, 0f, 1f)));
q_2 = _e508;
let _e509 = (*k_1);
let _e513 = (*seed_1);
param_7 = _e508;
param_8 = (_e509 + ((0.05f + (0.4f * _e480)) * sin(((_e485 * 0.097f) + _e513))));
let _e518 = suArc_f((&param_7), (&param_8));
a_2 = _e518;
if (_e480 > 0f) {
let _e522 = a_2[0u];
let _e526 = (*seed_1);
let _e530 = a_2[0u];
let _e534 = a_2[1u];
a_2[1u] = (_e534 + (((_e480 * 0.035f) * sin((((_e522 * 7f) - (_e485 * 0.41f)) + _e526))) * clamp(_e530, 0f, 1f)));
}
let _e536 = a_2;
let _e537 = suPx;
let _e538 = (*len);
let _e540 = (*lift);
let _e542 = a_2[0u];
let _e545 = a_2[0u];
let _e550 = suSoft;
return vec3<f32>(_e536.x, _e536.y, ((_e537 / _e538) + ((_e540 * (0.001f + ((0.014f * clamp(_e542, 0f, 1f)) * clamp(_e545, 0f, 1f)))) * _e550)));
}
fn suBegin_f(k_2: ptr<function, i32>) -> f32 {
var c_6: vec3<f32>;
var phi_6195_: f32;
var phi_6196_: f32;
var phi_6197_: f32;
var phi_6198_: f32;
let _e467 = (*k_2);
let _e470 = given.uKind[_e467];
c_6 = _e470;
let _e472 = c_6[0u];
let _e474 = c_6[1u];
let _e476 = c_6[2u];
suStain = mix(vec3<f32>(1f, 1f, 1f), (_e470 / vec3(max(max(_e472, max(_e474, _e476)), 0.05f))), vec3<f32>(0.75f, 0.75f, 0.75f));
suDye = (_e470 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e470 * 0.65f)));
let _e486 = (*k_2);
if (_e486 == 0i) {
let _e489 = given.uDrone;
phi_6198_ = _e489;
} else {
let _e490 = (*k_2);
if (_e490 == 1i) {
let _e493 = given.uPad;
phi_6197_ = _e493;
} else {
let _e494 = (*k_2);
if (_e494 == 2i) {
let _e497 = given.uTexture;
phi_6196_ = _e497;
} else {
let _e498 = (*k_2);
if (_e498 == 3i) {
let _e501 = given.uPhrase;
phi_6195_ = _e501;
} else {
let _e503 = given.uHits;
phi_6195_ = _e503;
}
let _e505 = phi_6195_;
phi_6196_ = _e505;
}
let _e507 = phi_6196_;
phi_6197_ = _e507;
}
let _e509 = phi_6197_;
phi_6198_ = _e509;
}
let _e511 = phi_6198_;
let _e513 = clamp((1.15f * _e511), 0f, 1f);
suLv = _e513;
return _e513;
}
fn suUmbel_f(p_3: ptr<function, vec2<f32>>, base_1: ptr<function, vec2<f32>>) {
var param_9: i32;
var a_3: vec3<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var q_3: vec2<f32>;
var param_24: f32;
var param_25: f32;
var dir: vec2<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var w_1: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var fl: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var phi_1820_: bool;
var phi_1854_: bool;
var phi_6211_: f32;
var phi_1960_: bool;
var phi_6212_: i32;
var phi_2067_: bool;
var phi_6213_: f32;
let _e501 = suKeep;
let _e502 = (_e501 < 0.004f);
phi_1820_ = _e502;
if !(_e502) {
let _e505 = (*p_3)[0u];
let _e507 = (*base_1)[0u];
let _e513 = given.uOwn[7i];
phi_1820_ = (abs(((_e505 - _e507) - 0.12f)) > (0.34f + (0.25f * max(_e513, 0f))));
}
let _e519 = phi_1820_;
if _e519 {
return;
}
param_9 = 3i;
let _e520 = suBegin_f((&param_9));
let _e521 = (1f - _e520);
let _e523 = (*p_3);
param_10 = _e523;
let _e524 = (*base_1);
param_11 = _e524;
param_12 = 1.46f;
param_13 = 0.68f;
param_14 = -0.22f;
param_15 = 3f;
param_16 = (_e521 * 0.6f);
let _e525 = suStem_f((&param_10), (&param_11), (&param_12), (&param_13), (&param_14), (&param_15), (&param_16));
a_3 = _e525;
let _e527 = a_3[0u];
let _e528 = (_e527 > -0.02f);
phi_1854_ = _e528;
if _e528 {
let _e529 = a_3[0u];
phi_1854_ = (_e529 < 1f);
}
let _e532 = phi_1854_;
if _e532 {
let _e534 = a_3[1u];
let _e536 = a_3[0u];
param_17 = abs(_e534);
param_18 = mix(0.007f, 0.004f, clamp(_e536, 0f, 1f));
let _e540 = a_3[2u];
param_19 = _e540;
let _e541 = suLine_f((&param_17), (&param_18), (&param_19));
let _e542 = a_3[0u];
param_20 = _e542;
param_21 = 2f;
let _e543 = suRise_f((&param_20), (&param_21));
param_22 = (_e541 * (0.75f + (0.25f * _e543)));
suLay_f((&param_22));
}
let _e549 = given.uOwn[7i];
let _e550 = max(_e549, 0f);
let _e554 = given.uTime;
let _e559 = (-0.22f + ((0.05f + (0.4f * _e550)) * sin(((_e554 * 0.097f) + 3f))));
phi_6211_ = _e559;
if (abs(_e559) < 0.004f) {
phi_6211_ = 0.004f;
}
let _e563 = phi_6211_;
param_23 = (1.46f + ((0.02f + (0.07f * _e550)) * sin(((_e554 * 0.13f) + 3f))));
let _e577 = rot_f((&param_23));
let _e578 = (*p_3);
let _e579 = (*base_1);
let _e583 = suSun;
q_3 = (((_e577 * (_e578 - _e579)) * vec2<f32>(1.4705882f, 1.4705882f)) + (((_e577 * _e583) * _e521) * 0.6f));
param_24 = _e563;
let _e588 = rot_f((&param_24));
let _e589 = q_3;
let _e593 = (((_e588 * (_e589 - (vec2<f32>(sin(_e563), (1f - cos(_e563))) / vec2(_e563)))) * 0.68f) * vec2<f32>(4.347826f, 4.347826f));
q_3 = _e593;
let _e595 = (length(_e593) > 1.25f);
phi_1960_ = _e595;
if !(_e595) {
let _e598 = q_3[0u];
phi_1960_ = (_e598 < -0.35f);
}
let _e601 = phi_1960_;
if _e601 {
return;
}
let _e602 = suPx;
let _e605 = suSoft;
let _e607 = ((_e602 * 4.347826f) + ((_e521 * 0.016f) * _e605));
let _e609 = q_3[1u];
let _e611 = q_3[0u];
phi_6212_ = -2i;
loop {
let _e618 = phi_6212_;
let _e620 = (floor(((atan2(_e609, (_e611 + 0.00001f)) * 5f) + 0.5f)) + f32(_e618));
param_25 = ((_e620 * 3.7f) + 9f);
let _e623 = hash11_f((&param_25));
let _e626 = abs(_e620);
if (_e626 > 6f) {
continue;
}
let _e631 = ((_e620 * 0.2f) + ((_e623 - 0.5f) * 0.12f));
let _e636 = ((0.78f + (0.16f * fract((_e623 * 77.7f)))) - (_e626 * 0.020000001f));
let _e639 = vec2<f32>(cos(_e631), sin(_e631));
dir = _e639;
let _e640 = q_3;
let _e641 = dot(_e640, _e639);
let _e643 = dir[1u];
let _e646 = dir[0u];
let _e651 = (_e641 - _e636);
let _e653 = (dot(_e640, vec2<f32>(-(_e643), _e646)) - (((0.25f * _e631) * _e641) * _e651));
let _e654 = (_e641 < -0.02f);
phi_2067_ = _e654;
if !(_e654) {
phi_2067_ = (abs(_e653) > 0.32f);
}
let _e659 = phi_2067_;
if _e659 {
continue;
}
if (_e641 < _e636) {
param_26 = abs(_e653);
param_27 = 0.011f;
param_28 = _e607;
let _e662 = suLine_f((&param_26), (&param_27), (&param_28));
param_29 = (_e662 * 0.75f);
suLay_f((&param_29));
}
let _e664 = vec2<f32>(_e651, _e653);
w_1 = _e664;
let _e665 = length(_e664);
if ((_e665 > 0.3f) || (_e665 < 0.0001f)) {
continue;
}
let _e670 = w_1[1u];
let _e672 = w_1[0u];
let _e675 = (_e623 * 4f);
let _e676 = ((atan2(_e670, _e672) * 2.9411764f) + _e675);
let _e677 = floor(_e676);
param_30 = ((_e677 * 5.3f) + _e620);
let _e680 = hash11_f((&param_30));
if (abs((_e677 - _e675)) > 4.6f) {
continue;
}
let _e690 = (((((_e676 - _e677) - 0.5f) + ((_e680 - 0.5f) * 0.3f)) * 0.34f) * _e665);
let _e692 = (0.15f + (0.07f * _e680));
if (_e665 < _e692) {
param_31 = abs(_e690);
param_32 = 0.006f;
param_33 = _e607;
let _e695 = suLine_f((&param_31), (&param_32), (&param_33));
param_34 = (_e695 * 0.6f);
suLay_f((&param_34));
}
let _e698 = vec2<f32>((_e665 - _e692), _e690);
fl = _e698;
let _e701 = fl[1u];
let _e703 = fl[0u];
let _e716 = suFine;
if (_e716 < 1f) {
let _e718 = suFine;
let _e719 = suFine;
phi_6213_ = (_e718 * _e719);
} else {
phi_6213_ = 1f;
}
let _e722 = phi_6213_;
param_35 = (length(_e698) - (((0.023f * (0.85f + (0.15f * cos(((5f * atan2(_e701, (_e703 + 0.00001f))) + (_e680 * 20f)))))) * (0.6f + (0.8f * _e680))) / _e722));
param_36 = _e607;
let _e725 = suCov_f((&param_35), (&param_36));
let _e729 = given.uKeys;
param_37 = (_e725 * ((0.6f + (0.25f * _e520)) + (0.3f * _e729)));
suLay_f((&param_37));
continue;
continuing {
let _e733 = (_e618 + 1i);
phi_6212_ = _e733;
break if !((_e733 < 3i));
}
}
return;
}
fn suFern_f(p_4: ptr<function, vec2<f32>>, base_2: ptr<function, vec2<f32>>, ang_1: ptr<function, f32>, len_1: ptr<function, f32>, k_3: ptr<function, f32>, n_1: ptr<function, f32>, wide: ptr<function, f32>, form: ptr<function, f32>, seed_2: ptr<function, f32>, kind: ptr<function, i32>) {
var param_38: i32;
var param_39: f32;
var q_4: vec2<f32>;
var a_4: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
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
var phi_736_: bool;
var phi_744_: bool;
var phi_823_: bool;
var phi_6204_: f32;
var phi_6202_: f32;
var phi_6199_: i32;
var phi_6200_: f32;
var phi_6208_: f32;
var phi_6207_: f32;
var local: f32;
var local_1: f32;
let _e497 = suKeep;
if (_e497 < 0.004f) {
return;
}
let _e499 = (*kind);
param_38 = _e499;
let _e500 = suBegin_f((&param_38));
let _e502 = (1f - (0.88f * _e500));
let _e505 = given.uOwn[7i];
let _e506 = max(_e505, 0f);
let _e507 = suFine;
let _e508 = (*n_1);
(*n_1) = (_e508 * _e507);
let _e512 = given.uOwn[3i];
let _e515 = (*wide);
(*wide) = (_e515 * (1f - (0.15f * _e512)));
let _e517 = (*ang_1);
let _e521 = given.uTime;
let _e523 = (*seed_2);
param_39 = (_e517 + ((0.012f + (0.09f * _e506)) * sin(((_e521 * 0.11f) + _e523))));
let _e528 = rot_f((&param_39));
let _e529 = (*p_4);
let _e530 = (*base_2);
let _e533 = (*len_1);
let _e535 = ((_e528 * (_e529 - _e530)) / vec2(_e533));
q_4 = _e535;
let _e536 = suSun;
let _e540 = q_4[0u];
q_4 = (_e535 + ((((_e528 * _e536) * _e502) * clamp(_e540, 0f, 1f)) * 0.5f));
let _e545 = q_4[0u];
let _e546 = (_e545 < -0.1f);
phi_736_ = _e546;
if !(_e546) {
let _e548 = q_4[0u];
phi_736_ = (_e548 > 1.15f);
}
let _e551 = phi_736_;
phi_744_ = _e551;
if !(_e551) {
let _e554 = q_4[1u];
phi_744_ = (abs(_e554) > 0.5f);
}
let _e558 = phi_744_;
if _e558 {
return;
}
let _e559 = (*k_3);
let _e563 = (*seed_2);
let _e569 = q_4;
param_40 = _e569;
param_41 = (_e559 + ((0.03f + (0.5f * _e506)) * sin(((_e521 * 0.083f) + (_e563 * 2f)))));
let _e570 = suArc_f((&param_40), (&param_41));
a_4 = _e570;
if (_e506 > 0f) {
let _e574 = a_4[0u];
let _e578 = (*seed_2);
let _e582 = a_4[0u];
let _e586 = a_4[1u];
a_4[1u] = (_e586 + (((_e506 * 0.03f) * sin((((_e574 * 8f) - (_e521 * 0.37f)) + _e578))) * clamp(_e582, 0f, 1f)));
}
let _e589 = a_4[0u];
let _e591 = a_4[1u];
let _e592 = abs(_e591);
let _e593 = a_4[1u];
let _e595 = select(1f, -1f, (_e593 < 0f));
let _e598 = ((_e589 < -0.06f) || (_e589 > 1.04f));
phi_823_ = _e598;
if !(_e598) {
let _e600 = (*wide);
phi_823_ = (_e592 > (_e600 * 1.35f));
}
let _e604 = phi_823_;
if _e604 {
return;
}
let _e605 = suPx;
let _e606 = (*len_1);
let _e612 = suSoft;
let _e616 = given.uTone;
let _e619 = (((_e605 / _e606) + ((_e502 * (0.0025f + ((0.013f * _e589) * _e589))) * _e612)) + (0.0015f * (1f - _e616)));
param_42 = _e589;
let _e620 = (*seed_2);
param_43 = _e620;
let _e621 = suRise_f((&param_42), (&param_43));
let _e628 = (*form);
let _e630 = (mix(0.32f, 0.85f, (_e589 * _e589)) + (0.1f * _e628));
let _e636 = (*n_1);
let _e638 = (0.23f * _e595);
let _e640 = (*seed_2);
let _e641 = (((((_e589 - (_e592 * _e630)) - ((0.5f * _e592) * _e592)) * _e636) + _e638) + _e640);
let _e642 = floor(_e641);
phi_6204_ = 0f;
phi_6202_ = 0f;
phi_6199_ = 0i;
loop {
let _e645 = phi_6204_;
let _e647 = phi_6202_;
let _e649 = phi_6199_;
if (_e649 == 0i) {
phi_6200_ = 0f;
} else {
phi_6200_ = select(1f, -1f, ((_e641 - _e642) < 0.5f));
}
let _e654 = phi_6200_;
let _e655 = (_e642 + _e654);
let _e659 = (*seed_2);
param_44 = (((_e655 * 1.7f) + (_e595 * 31f)) + _e659);
let _e661 = hash11_f((&param_44));
let _e663 = fract((_e661 * 57.3f));
let _e665 = fract((_e661 * 311.7f));
let _e668 = (*seed_2);
let _e670 = (*n_1);
let _e671 = ((((_e655 + 0.5f) - _e638) - _e668) / _e670);
if ((_e671 < 0.14f) || (_e671 > 1f)) {
phi_6208_ = _e647;
phi_6207_ = _e645;
continue;
}
let _e677 = inverseSqrt((1f + (_e630 * _e630)));
let _e678 = (_e592 / _e677);
let _e679 = (*form);
let _e684 = (*form);
let _e689 = (*form);
let _e693 = (*wide);
let _e701 = ((((_e693 * ((smoothstep(0.1f, (0.45f - (0.23f * _e679)), _e671) * pow((1f - _e671), (0.75f + (0.15f * _e684)))) * (1.45f - (0.35f * _e689)))) * (0.84f + (0.26f * _e661))) * select(1f, 0.45f, (_e665 > 0.93f))) + 0.004f);
let _e704 = (*n_1);
let _e716 = ((((((_e641 - _e655) - 0.5f) / _e704) * _e677) + (((_e663 - 0.5f) * 0.14f) * _e678)) + (((((_e665 - 0.5f) * 0.35f) * _e678) * _e678) / _e701));
let _e717 = (_e678 / _e701);
if (_e717 > 1.1f) {
phi_6208_ = _e647;
phi_6207_ = _e645;
continue;
}
let _e719 = (*n_1);
let _e724 = (((0.5f / _e719) * _e677) * (1.02f + (0.3f * _e663)));
let _e726 = max((_e724 * 0.62f), 0.004f);
let _e727 = abs(_e716);
if (_e727 > ((1.2f * _e724) + _e619)) {
phi_6208_ = _e647;
phi_6207_ = _e645;
continue;
}
let _e737 = (_e661 * 3f);
let _e738 = ((((_e678 - (_e727 * 0.55f)) / _e726) + select(0f, 0.4f, (_e716 < 0f))) + _e737);
let _e739 = floor(_e738);
let _e740 = (_e738 - _e739);
let _e742 = ((_e740 - 0.5f) * _e726);
let _e747 = clamp(((((_e739 + 0.5f) - _e737) * _e726) / _e701), 0f, 1f);
let _e761 = ((((_e724 * (1f - _e747)) * (1f + (0.75f * _e747))) * smoothstep(-0.12f, 0.12f, _e747)) * (0.85f + (0.3f * fract(((_e739 * 0.618f) + (_e661 * 37f))))));
let _e763 = min((0.44f * _e726), _e761);
let _e771 = (1f - _e717);
param_45 = min(max(min((length(vec2<f32>(_e742, max((_e727 - (_e761 - _e763)), 0f))) - _e763), (_e727 - ((0.28f * _e724) * _e771))), (_e678 - _e701)), ((_e592 - (0.0035f * (1f - _e589))) + (0.02f * (1f - smoothstep(0.14f, 0.2f, _e589)))));
param_46 = _e619;
let _e798 = suCov_f((&param_45), (&param_46));
param_47 = _e727;
param_48 = ((0.0011f * _e771) + 0.0003f);
param_49 = _e619;
let _e806 = suLine_f((&param_47), (&param_48), (&param_49));
param_50 = abs(_e742);
param_51 = 0.0004f;
param_52 = _e619;
let _e811 = suLine_f((&param_50), (&param_51), (&param_52));
phi_6208_ = (1f - ((1f - _e647) * (1f - ((_e798 * ((0.52f + (0.2f * _e500)) + (0.25f * _e621))) * ((0.72f + (0.4f * _e665)) * ((0.86f + ((0.5f * clamp((1f - (_e727 / _e724)), 0f, 1f)) * _e771)) - (0.14f * clamp(_e740, 0f, 1f))))))));
phi_6207_ = max(max(_e645, (_e806 * step(_e717, 1f))), ((0.35f * _e811) * step(_e727, _e761)));
continue;
continuing {
let _e817 = phi_6208_;
let _e819 = phi_6207_;
let _e820 = (_e649 + 1i);
phi_6204_ = _e819;
phi_6202_ = _e817;
phi_6199_ = _e820;
local = _e819;
local_1 = _e817;
break if !((_e820 < 2i));
}
}
param_53 = _e592;
param_54 = mix(0.0075f, 0.0018f, sqrt(clamp(_e589, 0f, 1f)));
param_55 = (0.6f * _e619);
let _e827 = suLine_f((&param_53), (&param_54), (&param_55));
let _e833 = local;
let _e836 = local_1;
param_56 = _e836;
suLay_f((&param_56));
param_57 = (max(_e833, ((_e827 * step(_e589, 1f)) * smoothstep(-0.04f, -0.03f, _e589))) * (0.42f + (0.28f * _e500)));
suLay_f((&param_57));
return;
}
fn suStrand_f(r_1: ptr<function, f32>, th: ptr<function, f32>, r0_: ptr<function, f32>, m0_: ptr<function, f32>, r1_: ptr<function, f32>, m: ptr<function, f32>) -> f32 {
let _e471 = (*r_1);
let _e472 = (*r0_);
let _e474 = (*r1_);
let _e475 = (*r0_);
let _e477 = ((_e471 - _e472) / (_e474 - _e475));
let _e478 = min(_e477, 1f);
let _e479 = (*r_1);
let _e480 = (*m);
let _e481 = (*m0_);
let _e490 = (*r1_);
let _e491 = (*r0_);
let _e493 = ((((_e479 * (_e480 - _e481)) * (1.6f - (1.2f * _e478))) * clamp((_e477 * 3.5f), 0f, 1f)) / (_e490 - _e491));
let _e494 = (*th);
let _e495 = (*m0_);
let _e496 = (*m);
let _e502 = (*r_1);
return (((_e494 - mix(_e495, _e496, (_e478 * (1.6f - (0.6f * _e478))))) * _e502) / sqrt((1f + (_e493 * _e493))));
}
fn suEnd_f(h_1: ptr<function, f32>, l: ptr<function, i32>, r0_1: ptr<function, f32>, wide_1: ptr<function, f32>, rib: ptr<function, bool>, last: ptr<function, bool>) -> f32 {
var phi_6219_: f32;
var phi_2316_: bool;
var phi_2317_: bool;
var phi_2333_: bool;
var phi_6220_: f32;
let _e471 = (*h_1);
let _e473 = fract((_e471 * 63.7f));
let _e474 = (*r0_1);
let _e475 = (*l);
if (_e475 == 0i) {
phi_6219_ = 0.06f;
} else {
let _e477 = (*rib);
phi_6219_ = (select(0.05f, 0.075f, _e477) + (0.1f * _e473));
}
let _e482 = phi_6219_;
let _e483 = (_e474 + _e482);
let _e484 = (*l);
let _e485 = (*rib);
let _e487 = (_e484 == select(8i, 6i, _e485));
phi_2317_ = _e487;
if !(_e487) {
let _e489 = (*l);
let _e490 = (_e489 > 2i);
phi_2316_ = _e490;
if _e490 {
let _e491 = (*h_1);
phi_2316_ = (fract((_e491 * 417.3f)) > 0.84f);
}
let _e496 = phi_2316_;
phi_2317_ = _e496;
}
let _e498 = phi_2317_;
let _e500 = (_e498 || (_e483 > 0.97f));
phi_2333_ = _e500;
if !(_e500) {
let _e502 = (*wide_1);
let _e504 = (*rib);
phi_2333_ = ((_e502 * _e483) < select(0.034f, 0.055f, _e504));
}
let _e508 = phi_2333_;
(*last) = _e508;
let _e509 = (*last);
if _e509 {
phi_6220_ = min((_e483 + (0.22f * _e473)), 1.02f);
} else {
phi_6220_ = _e483;
}
let _e514 = phi_6220_;
return _e514;
}
fn suWeed_f(p_5: ptr<function, vec2<f32>>, base_3: ptr<function, vec2<f32>>, ang_2: ptr<function, f32>, size: ptr<function, f32>, fan: ptr<function, f32>, w0_: ptr<function, f32>, hair: ptr<function, f32>, seed_3: ptr<function, f32>, kind_1: ptr<function, i32>) {
var param_58: i32;
var param_59: f32;
var v: vec2<f32>;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: i32;
var param_66: f32;
var param_67: f32;
var param_68: bool;
var param_69: bool;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: i32;
var param_79: f32;
var param_80: f32;
var param_81: bool;
var param_82: bool;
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
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var phi_6221_: f32;
var phi_6226_: f32;
var phi_6225_: i32;
var phi_6224_: f32;
var phi_6223_: f32;
var phi_6222_: f32;
var phi_6261_: f32;
var phi_6245_: f32;
var phi_6240_: f32;
var phi_6232_: f32;
var phi_6313_: f32;
var phi_6262_: f32;
var phi_6254_: f32;
var phi_6250_: f32;
var phi_6246_: f32;
var phi_6241_: f32;
var phi_6260_: f32;
var phi_6253_: f32;
var phi_6249_: f32;
var phi_6244_: f32;
var phi_6239_: f32;
var phi_6231_: f32;
var phi_6230_: f32;
var local_2: f32;
var local_3: bool;
var local_4: f32;
var local_5: f32;
var local_6: bool;
var local_7: f32;
var phi_6233_: f32;
var phi_6296_: f32;
var phi_6285_: f32;
var phi_6270_: f32;
var local_8: f32;
var phi_6256_: f32;
var local_9: f32;
var phi_6307_: f32;
var phi_6283_: f32;
var local_10: f32;
var local_11: f32;
var phi_2827_: bool;
var phi_6290_: i32;
var local_12: f32;
var local_13: f32;
let _e524 = suKeep;
if (_e524 < 0.004f) {
return;
}
let _e526 = (*hair);
let _e527 = (_e526 < 0f);
let _e528 = suFine;
let _e529 = (*w0_);
(*w0_) = (_e529 / _e528);
let _e531 = !(_e527);
if _e531 {
let _e532 = suFine;
let _e533 = (*hair);
(*hair) = (_e533 * _e532);
}
let _e535 = (*kind_1);
param_58 = _e535;
let _e536 = suBegin_f((&param_58));
let _e538 = (*kind_1);
if (_e538 == 3i) {
let _e541 = given.uMic;
phi_6221_ = (0.5f * _e541);
} else {
phi_6221_ = 0f;
}
let _e544 = phi_6221_;
let _e546 = clamp(((1f - _e536) + _e544), 0f, 1f);
let _e547 = (*ang_2);
let _e549 = given.uTime;
let _e551 = (*seed_3);
param_59 = (_e547 + (0.015f * sin(((_e549 * 0.09f) + _e551))));
let _e556 = rot_f((&param_59));
let _e557 = (*p_5);
let _e558 = (*base_3);
let _e561 = (*size);
let _e563 = ((_e556 * (_e557 - _e558)) / vec2(_e561));
v = _e563;
if (dot(_e563, _e563) > 1.35f) {
return;
}
let _e566 = suSun;
let _e569 = v;
let _e573 = (_e569 + ((((_e556 * _e566) * _e546) * length(_e569)) * 0.6f));
let _e574 = suWarp;
let _e578 = suWarp;
let _e584 = (_e573 + (((_e574.xy * select(0.24f, 0.1f, _e527)) + (_e578.zw * 0.07f)) * length(_e573)));
v = _e584;
let _e585 = length(_e584);
if ((_e585 > 1.05f) || (_e585 < 0.0001f)) {
return;
}
let _e590 = v[1u];
let _e592 = v[0u];
let _e593 = atan2(_e590, _e592);
let _e594 = (*w0_);
let _e597 = suPx;
let _e598 = (*size);
param_60 = ((_e585 - _e594) - 0.006f);
param_61 = ((_e597 / _e598) + 0.004f);
let _e601 = suCov_f((&param_60), (&param_61));
param_62 = (_e601 * 0.6f);
suLay_f((&param_62));
let _e604 = (*fan);
if (abs(_e593) > _e604) {
return;
}
let _e606 = (*fan);
let _e608 = (*fan);
let _e609 = (*seed_3);
phi_6226_ = 0f;
phi_6225_ = 0i;
phi_6224_ = -(_e606);
phi_6223_ = _e608;
phi_6222_ = _e609;
phi_6261_ = 0f;
phi_6245_ = 0f;
phi_6240_ = 0f;
phi_6232_ = 0f;
loop {
let _e611 = phi_6226_;
let _e613 = phi_6225_;
let _e615 = phi_6224_;
let _e617 = phi_6223_;
let _e619 = phi_6222_;
let _e621 = phi_6261_;
let _e623 = phi_6245_;
let _e625 = phi_6240_;
let _e627 = phi_6232_;
param_63 = _e619;
let _e628 = hash11_f((&param_63));
param_64 = _e628;
param_65 = _e613;
param_66 = _e611;
param_67 = (_e617 - _e615);
param_68 = _e527;
let _e630 = suEnd_f((&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
let _e631 = param_69;
let _e634 = mix(_e615, _e617, (0.3f + (0.4f * _e628)));
let _e635 = f32(_e613);
let _e636 = (_e585 < _e630);
local_2 = _e630;
local_3 = _e636;
local_4 = _e630;
local_5 = _e634;
local_6 = _e631;
local_7 = _e630;
local_8 = _e635;
local_9 = _e635;
local_10 = _e635;
local_11 = _e635;
local_12 = _e635;
local_13 = _e635;
if (_e636 || _e631) {
phi_6260_ = _e621;
phi_6253_ = _e617;
phi_6249_ = _e615;
phi_6244_ = _e623;
phi_6239_ = _e625;
phi_6231_ = _e627;
phi_6230_ = _e611;
break;
}
let _e642 = ((fract(((_e619 * 1.37f) + 0.317f)) * 91f) + 1f);
let _e647 = ((fract(((_e619 * 1.91f) + 0.713f)) * 97f) + 2f);
if (_e593 < _e634) {
phi_6313_ = _e642;
phi_6262_ = _e617;
phi_6254_ = _e634;
phi_6250_ = _e615;
phi_6246_ = _e634;
phi_6241_ = _e647;
} else {
phi_6313_ = _e647;
phi_6262_ = _e634;
phi_6254_ = _e617;
phi_6250_ = _e634;
phi_6246_ = _e615;
phi_6241_ = _e642;
}
let _e650 = phi_6313_;
let _e652 = phi_6262_;
let _e654 = phi_6254_;
let _e656 = phi_6250_;
let _e658 = phi_6246_;
let _e660 = phi_6241_;
continue;
continuing {
let _e661 = (_e613 + 1i);
phi_6226_ = _e630;
phi_6225_ = _e661;
phi_6224_ = _e656;
phi_6223_ = _e654;
phi_6222_ = _e650;
phi_6261_ = _e652;
phi_6245_ = _e658;
phi_6240_ = _e660;
phi_6232_ = _e634;
phi_6260_ = _e652;
phi_6253_ = _e654;
phi_6249_ = _e656;
phi_6244_ = _e658;
phi_6239_ = _e660;
phi_6231_ = _e634;
phi_6230_ = _e630;
break if !((_e661 < 9i));
}
}
let _e665 = phi_6260_;
let _e667 = phi_6253_;
let _e669 = phi_6249_;
let _e671 = phi_6244_;
let _e673 = phi_6239_;
let _e675 = phi_6231_;
let _e677 = phi_6230_;
let _e679 = local_2;
if ((_e585 > _e679) && _e531) {
return;
}
let _e683 = local_3;
phi_6296_ = 1f;
phi_6285_ = 0f;
phi_6270_ = 1f;
if _e683 {
param_70 = _e585;
param_71 = _e593;
param_72 = _e677;
param_73 = _e675;
let _e685 = local_4;
param_74 = _e685;
let _e687 = local_5;
param_75 = _e687;
let _e688 = suStrand_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
let _e693 = local_6;
if _e693 {
let _e696 = local_7;
phi_6233_ = smoothstep(0.75f, 1f, ((_e585 - _e677) / (_e696 - _e677)));
} else {
phi_6233_ = 0f;
}
let _e701 = phi_6233_;
phi_6296_ = select(1f, -1f, (_e688 < 0f));
phi_6285_ = _e701;
phi_6270_ = abs(_e688);
}
let _e703 = phi_6296_;
let _e705 = phi_6285_;
let _e707 = phi_6270_;
let _e709 = local_8;
phi_6307_ = 1f;
phi_6283_ = _e707;
if (_e709 > 0.5f) {
param_76 = _e673;
let _e711 = hash11_f((&param_76));
if (_e671 < _e669) {
phi_6256_ = (_e667 - _e593);
} else {
phi_6256_ = (_e593 - _e669);
}
let _e716 = phi_6256_;
let _e719 = local_9;
param_77 = _e711;
param_78 = i32(_e719);
param_79 = _e677;
param_80 = (_e665 - _e671);
param_81 = _e527;
let _e722 = suEnd_f((&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82));
param_83 = _e585;
param_84 = _e593;
param_85 = _e677;
param_86 = _e675;
param_87 = _e722;
param_88 = mix(_e671, _e665, (0.3f + (0.4f * _e711)));
let _e726 = suStrand_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
phi_6307_ = (_e716 * _e585);
phi_6283_ = min(_e707, (abs(_e726) + (0.3f * max((_e585 - _e722), 0f))));
}
let _e734 = phi_6307_;
let _e736 = phi_6283_;
let _e739 = ((0.5f * (_e667 - _e669)) * _e585);
let _e740 = suPx;
let _e741 = (*size);
let _e747 = suSoft;
let _e753 = given.uTone;
let _e756 = (((_e740 / _e741) + min(((_e546 * (0.001f + ((0.016f * _e585) * _e585))) * _e747), (_e739 * 0.8f))) + (0.0015f * (1f - _e753)));
param_89 = _e585;
let _e757 = (*seed_3);
param_90 = _e757;
let _e758 = suRise_f((&param_89), (&param_90));
if _e527 {
let _e759 = (*w0_);
let _e764 = (*seed_3);
let _e774 = (((_e759 * (1f - (0.4f * _e585))) * (1f + (0.12f * sin(((_e585 * 34f) + _e764))))) * sqrt((1f - ((_e705 * _e705) * 0.96f))));
param_91 = (_e736 - _e774);
param_92 = _e756;
let _e776 = suCov_f((&param_91), (&param_92));
param_93 = ((_e776 * clamp((_e734 * 200f), 0f, 1f)) * ((0.45f + (0.2f * _e536)) + (0.25f * _e758)));
suLay_f((&param_93));
param_94 = _e736;
param_95 = (_e774 * 0.14f);
param_96 = _e756;
let _e786 = suLine_f((&param_94), (&param_95), (&param_96));
param_97 = (_e786 * 0.5f);
suLay_f((&param_97));
return;
}
let _e788 = (*w0_);
let _e790 = local_10;
param_98 = _e736;
param_99 = ((_e788 * pow(0.7f, _e790)) + 0.0007f);
param_100 = _e756;
let _e794 = suLine_f((&param_98), (&param_99), (&param_100));
let _e795 = (1f - _e705);
param_101 = (((_e794 * _e795) * (0.85f + (0.15f * cos((_e585 * 260f))))) * ((0.56f + (0.34f * _e536)) + (0.3f * _e758)));
suLay_f((&param_101));
let _e808 = local_11;
let _e809 = (_e808 < 1f);
phi_2827_ = _e809;
if !(_e809) {
let _e811 = (*hair);
phi_2827_ = (_e736 > (_e811 * 1.35f));
}
let _e815 = phi_2827_;
if _e815 {
return;
}
phi_6290_ = 0i;
loop {
let _e817 = phi_6290_;
let _e818 = (_e817 == 0i);
let _e819 = select(118f, 46f, _e818);
let _e822 = (0.7f + (select(20f, 11f, _e818) * _e736));
let _e830 = local_12;
let _e835 = ((((_e585 - (_e736 * _e822)) * _e819) + (_e703 * 0.25f)) + (0.4f * sin(((_e585 * 41f) + (_e830 * 2f)))));
let _e838 = local_13;
let _e843 = (*seed_3);
param_102 = (((floor(_e835) + (_e838 * 9f)) + (_e703 * 3f)) + _e843);
let _e845 = hash11_f((&param_102));
let _e846 = (*hair);
let _e856 = min((((_e846 * select(0.45f, 1f, _e818)) * (0.35f + (0.9f * _e845))) * (1.1f - (0.4f * _e585))), (_e739 * 1.3f));
if (_e736 > _e856) {
continue;
}
param_103 = (abs((fract(_e835) - 0.5f)) / (_e819 * sqrt((1f + ((4f * _e822) * _e822)))));
param_104 = 0.0009f;
param_105 = _e756;
let _e867 = suLine_f((&param_103), (&param_104), (&param_105));
let _e878 = given.uHigh;
let _e883 = given.uKeys;
param_106 = (((_e867 * _e795) * (1f - smoothstep((_e856 * 0.5f), _e856, _e736))) * ((((0.42f + (0.26f * _e536)) + (0.35f * _e758)) + ((0.25f * _e878) * _e536)) + (0.3f * _e883)));
suLay_f((&param_106));
continue;
continuing {
let _e887 = (_e817 + 1i);
phi_6290_ = _e887;
break if !((_e887 < 2i));
}
}
return;
}
fn hash22_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_107: vec2<f32>;
var param_108: vec2<f32>;
let _e468 = (*p_6);
param_107 = _e468;
let _e469 = hash21_f((&param_107));
let _e470 = (*p_6);
param_108 = ((_e470 + vec2(_e469)) + vec2<f32>(17.3f, 17.3f));
let _e474 = hash21_f((&param_108));
return vec2<f32>(_e469, _e474);
}
fn suSprigs_f(p_7: ptr<function, vec2<f32>>, sea: ptr<function, bool>) {
var h_2: vec2<f32>;
var param_109: vec2<f32>;
var h2_: vec2<f32>;
var param_110: vec2<f32>;
var c_7: vec2<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: i32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: i32;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
let _e494 = (*sea);
let _e495 = select(1.1f, 1.36f, _e494);
let _e496 = suPx;
let _e497 = (*p_7);
let _e500 = (*p_7)[0u];
let _e503 = floor(((_e500 * 4.3f) + 0.5f));
let _e511 = ((_e497 * 4.3f) + vec2<f32>(0.5f, (0.15f + (0.5f * (_e503 - (floor((_e503 / 2f)) * 2f))))));
let _e512 = floor(_e511);
param_109 = (_e512 + vec2<f32>(5f, 5f));
let _e514 = hash22_f((&param_109));
h_2 = _e514;
param_110 = (_e512 + vec2<f32>(47f, 47f));
let _e516 = hash22_f((&param_110));
h2_ = _e516;
let _e518 = ((_e511 - _e512) - vec2<f32>(0.5f, 0.5f));
c_7 = abs(_e518);
let _e521 = c_7[0u];
let _e523 = c_7[1u];
let _e527 = suKeep;
suKeep = (_e527 * (1f - smoothstep(0.465f, 0.5f, max(_e521, _e523))));
let _e530 = h2_[0u];
param_111 = ((_e530 - 0.5f) * 1.5f);
let _e533 = rot_f((&param_111));
let _e538 = ((_e533 * (_e518 + ((_e514 - vec2<f32>(0.5f, 0.5f)) * 0.12f))) * _e495);
let _e540 = h_2[0u];
let _e542 = i32((_e540 * 3.99f));
let _e544 = h2_[1u];
let _e545 = (_e544 - 0.5f);
let _e548 = suPx;
suPx = (_e548 * (4.3f * _e495));
let _e550 = (*sea);
if _e550 {
let _e554 = h_2[1u];
let _e557 = h_2[0u];
let _e560 = h_2[0u];
let _e563 = h2_[0u];
param_112 = _e538;
param_113 = vec2<f32>((_e545 * -0.14f), -0.44f);
param_114 = 1.57f;
param_115 = 0.84f;
param_116 = (0.75f + (0.3f * _e554));
param_117 = select(0.01f, 0.02f, (_e557 < 0.34f));
param_118 = select(0.06f, -1f, (_e560 < 0.34f));
param_119 = (5f + (17f * floor((_e563 * 7f))));
param_120 = _e542;
suWeed_f((&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120));
} else {
let _e568 = h_2[0u];
if (_e568 < 0.62f) {
let _e574 = h2_[0u];
param_121 = _e538;
param_122 = vec2<f32>((_e545 * -0.168f), -0.46f);
param_123 = (1.57f + (_e545 * 0.42000002f));
param_124 = 0.92f;
param_125 = (_e545 * 1.4f);
param_126 = 13f;
param_127 = 0.26f;
let _e577 = h_2[1u];
param_128 = _e577;
param_129 = (3f * _e574);
param_130 = _e542;
suFern_f((&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129), (&param_130));
} else {
param_131 = ((_e538 - vec2<f32>(-0.1f, -0.5f)) * 0.95f);
param_132 = vec2<f32>(0f, 0f);
suUmbel_f((&param_131), (&param_132));
}
}
suPx = _e496;
return;
}
fn noise_f(p_8: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
let _e471 = (*p_8);
let _e472 = floor(_e471);
let _e473 = (*p_8);
let _e474 = fract(_e473);
f = ((_e474 * _e474) * (vec2<f32>(3f, 3f) - (_e474 * 2f)));
param_133 = _e472;
let _e479 = hash21_f((&param_133));
param_134 = (_e472 + vec2<f32>(1f, 0f));
let _e481 = hash21_f((&param_134));
let _e483 = f[0u];
param_135 = (_e472 + vec2<f32>(0f, 1f));
let _e486 = hash21_f((&param_135));
param_136 = (_e472 + vec2<f32>(1f, 1f));
let _e488 = hash21_f((&param_136));
let _e489 = f[0u];
let _e492 = f[1u];
return mix(mix(_e479, _e481, _e483), mix(_e486, _e488, _e489), _e492);
}
fn suKelp_f(p_9: ptr<function, vec2<f32>>, base_4: ptr<function, vec2<f32>>) {
var param_137: i32;
var a_5: vec3<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var phi_3014_: bool;
let _e489 = suKeep;
if (_e489 < 0.004f) {
return;
}
param_137 = 0i;
let _e491 = suBegin_f((&param_137));
let _e493 = (*p_9);
param_138 = _e493;
let _e494 = (*base_4);
param_139 = _e494;
param_140 = -0.5f;
param_141 = 1.3f;
param_142 = 0.35f;
param_143 = 2f;
param_144 = (1f - _e491);
let _e495 = suStem_f((&param_138), (&param_139), (&param_140), (&param_141), (&param_142), (&param_143), (&param_144));
a_5 = _e495;
let _e497 = a_5[0u];
let _e499 = a_5[1u];
let _e500 = (_e497 * 7f);
let _e504 = (_e499 + (0.018f * sin((_e500 + 2f))));
let _e507 = ((_e497 < -0.05f) || (_e497 > 1.02f));
phi_3014_ = _e507;
if !(_e507) {
let _e512 = given.uOwn[3i];
phi_3014_ = (abs(_e504) > (0.104f * max(1f, (1f - (0.5f * _e512)))));
}
let _e519 = phi_3014_;
if _e519 {
return;
}
let _e520 = abs(_e504);
param_145 = _e497;
param_146 = 2f;
let _e523 = suRise_f((&param_145), (&param_146));
param_147 = vec2<f32>(((_e497 * 26f) + (select(1f, -1f, (_e504 < 0f)) * 9f)), ((_e520 * 12f) + 2f));
let _e536 = noise_f((&param_147));
let _e543 = given.uOwn[3i];
let _e547 = ((((0.065f * (smoothstep(0.1f, 0.3f, _e497) * pow(max((1f - (_e497 * _e497)), 0f), 0.6f))) * (0.85f + (0.3f * _e536))) * (1f - (0.5f * _e543))) + 0.0005f);
let _e548 = (_e520 / _e547);
let _e550 = clamp((1f - _e548), 0f, 1f);
let _e553 = a_5[2u];
param_148 = (_e520 - _e547);
param_149 = (_e553 + 0.0005f);
let _e555 = suCov_f((&param_148), (&param_149));
let _e558 = (_e555 * (1f - smoothstep(0.985f, 1f, _e497)));
param_150 = vec2<f32>(_e500, (_e504 * 90f));
let _e567 = noise_f((&param_150));
param_151 = (_e558 * (((0.36f + (0.06f * _e567)) + (0.2f * _e491)) + ((0.25f * _e523) * _e550)));
suLay_f((&param_151));
param_152 = ((_e558 * ((smoothstep(0.3f, 0.7f, _e536) * (1f - smoothstep(0.1f, 0.65f, _e550))) * smoothstep(0f, 0.05f, _e550))) * 0.5f);
suLay_f((&param_152));
param_153 = ((_e558 * 0.3f) * (1f - smoothstep(0f, 0.2f, abs((_e548 - 0.2f)))));
suLay_f((&param_153));
param_154 = _e520;
param_155 = 0.006f;
let _e584 = a_5[2u];
param_156 = _e584;
let _e585 = suLine_f((&param_154), (&param_155), (&param_156));
param_157 = (((_e585 * (1f - smoothstep(0.12f, 0.34f, _e497))) * smoothstep(-0.05f, -0.045f, _e497)) * 0.9f);
suLay_f((&param_157));
return;
}
fn suGrass_f(p_10: ptr<function, vec2<f32>>, base_5: ptr<function, vec2<f32>>) {
var param_158: i32;
var param_159: f32;
var o: vec2<f32>;
var a_6: vec3<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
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
var phi_1422_: bool;
var phi_6209_: i32;
let _e501 = suKeep;
let _e502 = (_e501 < 0.004f);
phi_1422_ = _e502;
if !(_e502) {
let _e505 = (*p_10)[0u];
let _e507 = (*base_5)[0u];
let _e512 = given.uOwn[7i];
let _e517 = (*p_10)[1u];
let _e519 = (*base_5)[1u];
phi_1422_ = (abs((_e505 - _e507)) > (0.1f + ((0.45f + (0.3f * max(_e512, 0f))) * max((_e517 - _e519), 0f))));
}
let _e526 = phi_1422_;
if _e526 {
return;
}
param_158 = 2i;
let _e527 = suBegin_f((&param_158));
let _e530 = given.uMic;
phi_6209_ = 0i;
loop {
let _e535 = phi_6209_;
let _e536 = (_e535 + 1i);
let _e537 = f32(_e536);
param_159 = ((_e537 * 2.3f) + 4f);
let _e540 = hash11_f((&param_159));
let _e543 = (_e535 > 2i);
let _e548 = ((_e540 - 0.62f) * 1.5f);
let _e552 = ((1.65f - (_e537 * 0.085f)) + (0.2f * fract((_e540 * 91.7f))));
let _e553 = (*base_5);
let _e558 = (_e553 + vec2<f32>(((_e537 - 3f) * 0.016f), (-0.02f * _e540)));
let _e559 = (*p_10);
o = (_e559 - _e558);
let _e562 = o[0u];
let _e564 = o[1u];
let _e574 = given.uOwn[7i];
let _e578 = o[1u];
if (abs((_e562 - (_e564 * (1.57f - _e552)))) > (0.08f + (((0.1f + (0.6f * abs(_e548))) + (0.4f * max(_e574, 0f))) * max(_e578, 0f)))) {
continue;
}
let _e584 = (*p_10);
param_160 = _e584;
param_161 = _e558;
param_162 = _e552;
param_163 = (select(0.5f, 0.56f, _e543) + (0.22f * _e540));
param_164 = _e548;
param_165 = (_e537 * 1.9f);
param_166 = clamp(((1f - _e527) + (0.5f * _e530)), 0f, 1f);
let _e585 = suStem_f((&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165), (&param_166));
a_6 = _e585;
let _e587 = a_6[0u];
let _e589 = a_6[1u];
let _e590 = abs(_e589);
if (((_e587 < -0.02f) || (_e587 > 1.05f)) || (_e590 > 0.1f)) {
continue;
}
if !(_e543) {
let _e605 = suFine;
param_167 = (_e590 - ((((0.0105f * pow(max((1f - _e587), 0f), 0.6f)) * (0.6f + (0.6f * smoothstep(0f, 0.3f, _e587)))) / _e605) + 0.0004f));
let _e610 = a_6[2u];
param_168 = _e610;
let _e611 = suCov_f((&param_167), (&param_168));
param_169 = (_e611 * (0.55f + (0.25f * _e527)));
suLay_f((&param_169));
param_170 = _e590;
param_171 = 0.0012f;
let _e615 = a_6[2u];
param_172 = _e615;
let _e616 = suLine_f((&param_170), (&param_171), (&param_172));
param_173 = ((_e616 * 0.5f) * step(_e587, 1f));
suLay_f((&param_173));
continue;
}
param_174 = _e590;
param_175 = mix(0.0026f, 0.0008f, _e587);
let _e622 = a_6[2u];
param_176 = _e622;
let _e623 = suLine_f((&param_174), (&param_175), (&param_176));
param_177 = ((_e623 * step(_e587, 0.99f)) * 0.9f);
suLay_f((&param_177));
if (_e587 < 0.45f) {
continue;
}
let _e628 = a_6[2u];
a_6[2u] = min(_e628, 0.006f);
let _e630 = a_6[1u];
let _e632 = select(1f, -1f, (_e630 < 0f));
let _e637 = select(0f, 0.5f, (_e632 < 0f));
let _e638 = (((_e587 - (_e590 * 1.5f)) * 13f) + _e637);
let _e639 = floor(_e638);
param_178 = ((_e639 + (_e632 * 7f)) + (_e537 * 13f));
let _e644 = hash11_f((&param_178));
let _e647 = (((_e639 + 0.5f) - _e637) * 0.07692308f);
if ((_e647 < 0.52f) || (_e647 > 0.96f)) {
continue;
}
let _e655 = ((0.075f * (1.02f - _e647)) * (0.4f + (0.9f * _e644)));
let _e657 = ((_e638 - _e639) - 0.5f);
let _e659 = (_e657 * 0.042307694f);
param_179 = abs(_e659);
param_180 = 0.0007f;
let _e661 = a_6[2u];
param_181 = _e661;
let _e662 = suLine_f((&param_179), (&param_180), (&param_181));
param_182 = ((_e662 * step(_e590, _e655)) * 0.7f);
suLay_f((&param_182));
let _e666 = (_e590 - _e655);
o = vec2<f32>((_e666 - 0.012f), (_e659 + (0.15f * _e666)));
let _e671 = suFine;
let _e673 = o[0u];
let _e679 = o[0u];
let _e684 = o[1u];
param_183 = (abs(_e684) - (((0.0058f / _e671) * (1f - clamp((abs(_e673) * 41.666668f), 0f, 1f))) * (1.2f + (_e679 * 25f))));
let _e687 = a_6[2u];
param_184 = _e687;
let _e688 = suCov_f((&param_183), (&param_184));
let _e690 = given.uHigh;
param_185 = (_e688 * (0.75f + (0.2f * _e690)));
suLay_f((&param_185));
let _e694 = o[1u];
let _e695 = o[0u];
param_186 = abs((_e694 - ((_e695 - 0.02f) * 0.25f)));
param_187 = 0.0005f;
let _e700 = a_6[2u];
param_188 = _e700;
let _e701 = suLine_f((&param_186), (&param_187), (&param_188));
let _e702 = o[0u];
let _e705 = o[0u];
param_189 = (((_e701 * step(0.015f, _e702)) * step(_e705, 0.05f)) * 0.7f);
suLay_f((&param_189));
continue;
continuing {
phi_6209_ = _e536;
break if !((_e536 < 6i));
}
}
return;
}
fn suPetals_f(p_11: ptr<function, vec2<f32>>, sea_1: ptr<function, bool>) {
var param_190: i32;
var q_5: vec2<f32>;
var param_191: f32;
var param_192: f32;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var phi_6321_: f32;
var phi_6318_: i32;
var phi_6327_: f32;
var phi_6319_: vec2<f32>;
var phi_6325_: f32;
var phi_6324_: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var phi_6329_: f32;
var phi_6328_: f32;
var local_18: f32;
param_190 = 4i;
let _e481 = suBegin_f((&param_190));
let _e483 = given.uTime;
let _e487 = (*p_11);
q_5 = _e487;
phi_6321_ = 1f;
phi_6318_ = 0i;
phi_6327_ = 0f;
loop {
let _e489 = phi_6321_;
let _e491 = phi_6318_;
let _e493 = phi_6327_;
let _e494 = (*p_11);
let _e495 = (*sea_1);
if _e495 {
let _e497 = table_0[_e491];
phi_6319_ = _e497;
} else {
let _e499 = table_1[_e491];
phi_6319_ = _e499;
}
let _e501 = phi_6319_;
let _e502 = suWide;
let _e505 = (_e494 - (_e501 * vec2<f32>(_e502, 1f)));
let _e506 = dot(_e505, _e505);
phi_6325_ = _e493;
phi_6324_ = _e489;
if (_e506 < _e489) {
q_5 = _e505;
phi_6325_ = f32(_e491);
phi_6324_ = _e506;
}
let _e510 = phi_6325_;
let _e512 = phi_6324_;
local_14 = _e512;
local_15 = _e510;
local_16 = _e510;
local_17 = _e510;
local_18 = _e512;
continue;
continuing {
let _e513 = (_e491 + 1i);
phi_6321_ = _e512;
phi_6318_ = _e513;
phi_6327_ = _e510;
break if !((_e513 < 5i));
}
}
let _e517 = local_14;
if (_e517 > 0.026f) {
return;
}
let _e520 = local_15;
let _e522 = (*sea_1);
param_191 = ((_e520 * 4.1f) + select(20f, 60f, _e522));
let _e525 = hash11_f((&param_191));
let _e529 = local_16;
param_192 = ((_e525 * 6.2831855f) + (0.06f * sin(((_e483 * 0.07f) + _e529))));
let _e534 = rot_f((&param_192));
let _e535 = q_5;
let _e537 = (*sea_1);
q_5 = ((_e534 * _e535) * vec2<f32>(1f, select(1f, 1.35f, _e537)));
let _e542 = local_17;
let _e544 = abs(((fract((_e483 * 0.023f)) * 5f) - _e542));
let _e546 = min(_e544, (5f - _e544));
let _e548 = given.uHits;
let _e552 = (_e548 * exp(((-2.5f * _e546) * _e546)));
suLv = _e552;
let _e553 = suPx;
let _e557 = (*sea_1);
if _e557 {
let _e558 = q_5;
let _e559 = length(_e558);
let _e561 = q_5[1u];
let _e563 = q_5[0u];
let _e565 = atan2(_e561, (_e563 + 0.00001f));
let _e568 = vec2<f32>(cos(_e565), sin(_e565));
param_193 = ((_e568 * 1.3f) + vec2((_e525 * 20f)));
let _e574 = noise_f((&param_193));
param_194 = ((_e568 * 6f) + vec2((_e525 * 9f)));
let _e581 = noise_f((&param_194));
let _e583 = (((_e559 - 0.06f) - (0.06f * _e574)) - (0.014f * _e581));
param_195 = ((_e568 * 3f) + vec2<f32>((_e559 * 9f), (_e525 * 19f)));
let _e589 = noise_f((&param_195));
phi_6329_ = (((0.6f * (1f - smoothstep(0f, 0.1f, abs((_e589 - 0.5f))))) * smoothstep(0f, 0.05f, _e559)) + (0.4f * (1f - smoothstep(0f, 0.012f, abs((_e583 + 0.006f))))));
phi_6328_ = _e583;
} else {
let _e604 = q_5[0u];
q_5[0u] = (_e604 + 0.085f);
let _e606 = q_5;
let _e607 = length(_e606);
let _e609 = q_5[1u];
let _e610 = q_5[0u];
let _e612 = atan2(_e609, (_e610 + 0.00001f));
let _e629 = (_e525 * 9f);
param_196 = vec2<f32>((_e607 * 22f), _e629);
let _e638 = noise_f((&param_196));
phi_6329_ = (((0.4f * pow((0.5f + (0.5f * cos(((_e612 * 26f) + (3f * _e638))))), 3f)) * smoothstep(0f, 0.05f, _e607)) + (0.5f * (1f - smoothstep(0f, 0.06f, _e607))));
phi_6328_ = (((_e607 - ((0.175f * pow(max(cos(min((abs(_e612) * 1.35f), 1.57f)), 0f), 0.7f)) * (1f - (0.07f * exp(((-(_e612) * _e612) * 30f)))))) - (0.005f * sin(((_e612 * 7f) + _e629)))) * 0.7f);
}
let _e653 = phi_6329_;
let _e655 = phi_6328_;
param_197 = _e655;
param_198 = (_e553 + (0.009f * (1f - _e552)));
let _e656 = suCov_f((&param_197), (&param_198));
param_199 = (_e656 * (((0.06f + (0.14f * fract((_e525 * 7.7f)))) + (0.6f * _e552)) + (_e653 * (0.1f + (0.5f * _e552)))));
suLay_f((&param_199));
let _e670 = local_18;
param_200 = ((0.3f * _e552) * (1f - smoothstep(0f, 0.026f, _e670)));
suLay_f((&param_200));
return;
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var lim: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var blot: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: i32;
var param_211: f32;
var param_212: f32;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
var param_220: bool;
var f_1: vec4<f32>;
var g: vec4<f32>;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: i32;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var f_2: vec4<f32>;
var g_1: vec4<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: i32;
var param_250: vec2<f32>;
var param_251: bool;
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: f32;
var param_263: f32;
var param_264: vec3<f32>;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var m_1: vec4<f32>;
var param_268: vec2<f32>;
var param_269: vec2<f32>;
var phi_6332_: f32;
var phi_6334_: f32;
var phi_6333_: f32;
var phi_6340_: f32;
var phi_6339_: f32;
var phi_6338_: i32;
var phi_6480_: f32;
var phi_6430_: f32;
var phi_6374_: i32;
var phi_6376_: i32;
var phi_6377_: f32;
var phi_6378_: f32;
var phi_6381_: f32;
var phi_6382_: f32;
var phi_6390_: i32;
var phi_6391_: f32;
var phi_6396_: vec2<f32>;
var phi_6394_: vec2<f32>;
var phi_6398_: vec2<f32>;
var phi_6407_: i32;
var phi_4422_: bool;
var phi_6408_: i32;
var phi_6413_: f32;
var phi_6416_: vec2<f32>;
var phi_6421_: vec2<f32>;
var phi_4645_: bool;
var phi_6343_: i32;
var phi_6344_: i32;
var phi_6345_: f32;
var phi_6346_: f32;
var phi_6347_: f32;
var phi_6351_: vec2<f32>;
var phi_6358_: vec2<f32>;
var phi_6366_: i32;
var phi_6367_: i32;
var phi_4869_: bool;
var phi_6370_: i32;
var phi_6372_: i32;
var phi_6373_: i32;
var phi_6426_: f32;
var phi_6473_: f32;
var phi_6474_: f32;
var phi_6570_: f32;
var phi_6635_: f32;
var phi_6630_: f32;
var phi_6571_: f32;
var phi_6576_: vec3<f32>;
var phi_6642_: f32;
var phi_6640_: f32;
var phi_6637_: vec3<f32>;
var phi_6638_: vec3<f32>;
var phi_6643_: f32;
var local_19: f32;
var local_20: f32;
let _e548 = given.uRes[1u];
suPx = (0.9f / _e548);
let _e552 = given.uRes[0u];
suHalf = ((0.5f * _e552) / _e548);
let _e555 = suHalf;
suWide = clamp((_e555 * 1.1235955f), 0.34f, 1.15f);
let _e559 = given.uVar;
let _e560 = (_e559 > 0.5f);
suKeep = 1f;
let _e563 = given.uOwn[3i];
suFine = exp2((0.9f * _e563));
suInk = vec3<f32>(0.3f, 0.3f, 0.3f);
suDye = vec3<f32>(0.3f, 0.3f, 0.3f);
let _e568 = given.uOwn[0i];
let _e570 = max(-(_e568), 0f);
let _e573 = given.uOwn[5i];
let _e574 = max(_e573, 0f);
let _e576 = max(-(_e573), 0f);
let _e579 = given.uOwn[2i];
let _e581 = max(-(_e579), 0f);
let _e582 = max(_e579, 0f);
let _e585 = given.uOwn[4i];
let _e586 = max(_e585, 0f);
let _e588 = max(-(_e585), 0f);
let _e590 = given.uSpace;
suSoft = (0.6f + (0.8f * _e590));
suT = 1f;
suTint = vec3<f32>(1f, 1f, 1f);
let _e596 = given.uTime;
suSun = (vec2<f32>((1f + (0.5f * sin((_e596 * 0.031f)))), (0.7f * cos((_e596 * 0.023f)))) * (0.012f + (0.012f * _e590)));
let _e606 = suHalf;
lim = vec2<f32>((_e606 - 0.055f), 0.44f);
let _e611 = given.uOwn[1i];
if (_e611 > 0f) {
let _e614 = lim;
lim = (_e614 + (vec2<f32>(0.3f, 0.2f) * _e611));
}
let _e617 = (*p_12)[1u];
let _e620 = (*p_12)[0u];
let _e624 = ((_e617 * 8f) + (0.2f * sin((_e620 * 2.5f))));
let _e625 = floor(_e624);
param_201 = (_e625 + 3f);
let _e627 = hash11_f((&param_201));
param_202 = (_e625 + 4f);
let _e629 = hash11_f((&param_202));
let _e632 = mix(_e627, _e629, smoothstep(0.75f, 1f, (_e624 - _e625)));
let _e633 = (*p_12)[0u];
let _e635 = (*p_12)[1u];
param_203 = vec2<f32>((_e633 * 4f), (_e635 * 70f));
let _e638 = noise_f((&param_203));
let _e640 = (*p_12)[0u];
let _e643 = (*p_12)[1u];
param_204 = vec2<f32>(((_e640 * 6f) + 4f), (_e643 * 190f));
let _e646 = noise_f((&param_204));
let _e648 = ((_e638 * 0.55f) + (_e646 * 0.45f));
let _e650 = lim[0u];
let _e651 = (*p_12)[0u];
let _e658 = (((_e650 - abs(_e651)) - (0.05f * _e632)) - ((0.06f * _e648) * _e648));
let _e660 = lim[1u];
let _e661 = (*p_12)[1u];
let _e664 = ((_e660 - abs(_e661)) + 0.006f);
phi_6332_ = _e664;
if (_e664 < 0.2f) {
let _e666 = (*p_12)[0u];
let _e668 = (*p_12)[1u];
param_205 = vec2<f32>((_e666 * 5f), (sign(_e668) * 7f));
let _e672 = noise_f((&param_205));
phi_6332_ = (_e664 - (0.012f * _e672));
}
let _e676 = phi_6332_;
phi_6334_ = _e676;
phi_6333_ = _e658;
if (_e611 < 0f) {
let _e678 = (*p_12);
let _e686 = -(_e611);
let _e687 = mix(_e658, (((0.435f - length(_e678)) - (0.035f * _e632)) - ((0.03f * _e648) * _e648)), _e686);
phi_6334_ = mix(_e676, (max(_e676, _e687) + 0.1f), _e686);
phi_6333_ = _e687;
}
let _e692 = phi_6334_;
let _e694 = phi_6333_;
let _e695 = (*p_12);
param_206 = (_e695 * 210f);
let _e697 = noise_f((&param_206));
let _e700 = ((0.7f * _e697) + (0.3f * _e648));
let _e702 = (_e700 - 0.5f);
let _e710 = (smoothstep(0f, 1f, (((_e694 * 33.333336f) + (1.3f * _e702)) + 0.3f)) * smoothstep(-0.003f, 0.01f, (_e692 + (0.014f * _e702))));
let _e713 = max(min((_e694 - 0.02f), _e692), 0f);
blot = vec2<f32>(0.5f, 0.5f);
let _e718 = (*p_12);
let _e720 = (_e570 > 0f);
phi_6635_ = 0f;
phi_6630_ = 1f;
phi_6571_ = 0f;
if ((_e710 > 0.001f) || _e720) {
let _e722 = (_e574 > 0f);
if _e722 {
let _e723 = (*p_12);
param_207 = (_e723 * vec2<f32>(11f, 2.5f));
let _e725 = noise_f((&param_207));
let _e728 = (*p_12)[0u];
param_208 = vec2<f32>((_e728 * 13f), 3f);
let _e731 = noise_f((&param_208));
let _e734 = (*p_12);
param_209 = (_e734 * vec2<f32>(50f, 4f));
let _e736 = noise_f((&param_209));
let _e742 = (*p_12);
(*p_12) = (_e742 + (vec2<f32>((0.022f * (_e725 - 0.5f)), ((0.032f * (_e731 - 0.5f)) + (0.03f * (_e736 - 0.5f)))) * _e574));
}
let _e746 = given.uOwn[6i];
if (_e746 > 0f) {
param_210 = 1i;
let _e748 = suBegin_f((&param_210));
let _e749 = suDye;
suDye = mix(_e749, vec3<f32>(0.75f, 0.7f, 0.6f), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e751 = (*p_12);
let _e755 = suWide;
let _e761 = suPx;
let _e762 = suSoft;
param_211 = (length((_e751 - (vec2<f32>(select(0.26f, -0.16f, _e560), select(0.07f, 0.02f, _e560)) * vec2<f32>(_e755, 1f)))) - 0.29f);
param_212 = (_e761 + (0.004f * _e762));
let _e765 = suCov_f((&param_211), (&param_212));
let _e768 = given.uPad;
let _e771 = (*p_12);
param_213 = (_e771 * 6f);
let _e773 = noise_f((&param_213));
param_214 = ((_e765 * _e746) * ((0.66f + (0.16f * _e768)) + (0.1f * (_e773 - 0.5f))));
suLay_f((&param_214));
}
let _e778 = (_e746 < 0f);
phi_6480_ = 0f;
phi_6430_ = 1f;
if _e778 {
let _e779 = (*p_12)[1u];
phi_6340_ = 0f;
phi_6339_ = (0.34f + (0.05f * _e779));
phi_6338_ = 0i;
loop {
let _e783 = phi_6340_;
let _e785 = phi_6339_;
let _e787 = phi_6338_;
let _e788 = f32(_e787);
let _e793 = (*p_12)[0u];
param_215 = vec2<f32>(((_e793 * (1.3f + (0.35f * _e788))) + (7.3f * _e788)), 2f);
let _e800 = noise_f((&param_215));
let _e804 = (*p_12)[0u];
param_216 = vec2<f32>((_e804 * 31f), _e788);
let _e807 = noise_f((&param_216));
let _e811 = (*p_12)[0u];
param_217 = vec2<f32>((_e811 * 160f), _e788);
let _e814 = noise_f((&param_217));
let _e818 = (*p_12)[1u];
let _e819 = (((((0.24f - (0.135f * _e788)) + ((0.13f - (0.01f * _e788)) * (_e800 - 0.5f))) + (0.012f * (_e807 - 0.5f))) + (0.004f * (_e814 - 0.5f))) - _e818);
let _e820 = suPx;
let _e822 = suPx;
let _e823 = smoothstep(-(_e820), _e822, _e819);
let _e826 = mix(_e785, (0.42f + (0.17f * _e788)), _e823);
let _e827 = (*p_12);
param_218 = (_e827 * vec2<f32>(60f, 90f));
let _e829 = noise_f((&param_218));
let _e834 = mix(_e783, (1f - smoothstep(0.004f, 0.011f, (_e819 + (0.006f * _e829)))), _e823);
local_19 = _e834;
local_20 = _e826;
continue;
continuing {
let _e835 = (_e787 + 1i);
phi_6340_ = _e834;
phi_6339_ = _e826;
phi_6338_ = _e835;
break if !((_e835 < 5i));
}
}
let _e1679 = local_19;
phi_6480_ = _e1679;
let _e1682 = local_20;
phi_6430_ = _e1682;
}
let _e839 = phi_6480_;
let _e841 = phi_6430_;
let _e842 = (*p_12);
param_219 = _e842;
param_220 = _e560;
suPetals_f((&param_219), (&param_220));
let _e843 = (1f - _e582);
let _e844 = (1f - _e581);
let _e845 = (_e843 * _e844);
let _e846 = !(_e560);
if (_e846 && (_e582 >= 1f)) {
} else {
if _e846 {
let _e850 = select(2i, 0i, (_e586 < 1f));
if (_e581 >= 1f) {
phi_6374_ = 1i;
} else {
phi_6374_ = select(2i, 4i, (_e588 > 0f));
}
let _e855 = phi_6374_;
if (_e850 < _e855) {
phi_6376_ = _e850;
loop {
let _e858 = phi_6376_;
let _e859 = (_e858 < 1i);
if _e859 {
phi_6378_ = (_e843 * (1f - _e586));
} else {
if (_e858 < 2i) {
phi_6377_ = (1f - _e586);
} else {
phi_6377_ = _e588;
}
let _e865 = phi_6377_;
phi_6378_ = (_e845 * _e865);
}
let _e868 = phi_6378_;
suKeep = _e868;
let _e870 = table_2[_e858];
f_1 = _e870;
let _e872 = table_3[_e858];
g = _e872;
let _e874 = f_1[0u];
let _e875 = suWide;
let _e878 = f_1[1u];
if _e859 {
phi_6382_ = 0.37f;
} else {
if (_e858 < 2i) {
phi_6381_ = 5.21f;
} else {
phi_6381_ = select(7.7f, 2.6f, (_e858 < 3i));
}
let _e884 = phi_6381_;
phi_6382_ = _e884;
}
let _e886 = phi_6382_;
let _e887 = (*p_12);
param_221 = _e887;
param_222 = vec2<f32>((_e874 * _e875), _e878);
let _e889 = f_1[2u];
param_223 = _e889;
let _e891 = f_1[3u];
param_224 = _e891;
let _e893 = g[0u];
param_225 = _e893;
let _e895 = g[1u];
param_226 = _e895;
let _e897 = g[2u];
param_227 = _e897;
let _e899 = g[3u];
param_228 = _e899;
param_229 = _e886;
param_230 = _e858;
suFern_f((&param_221), (&param_222), (&param_223), (&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230));
continue;
continuing {
let _e900 = (_e858 + 1i);
phi_6376_ = _e900;
break if !((_e900 < _e855));
}
}
}
let _e903 = (_e586 > 0f);
let _e904 = select(1i, 3i, _e903);
let _e905 = (_e588 < 1f);
let _e906 = (_e581 < 1f);
if (_e905 && _e906) {
phi_6390_ = 0i;
loop {
let _e909 = phi_6390_;
let _e910 = (_e909 < 1i);
if _e910 {
phi_6391_ = (_e845 * (1f - _e588));
} else {
phi_6391_ = (_e845 * _e586);
}
let _e915 = phi_6391_;
suKeep = _e915;
let _e916 = (_e909 < 2i);
if _e916 {
let _e917 = (*p_12);
phi_6396_ = _e917;
} else {
let _e918 = (*p_12)[0u];
let _e920 = (*p_12)[1u];
phi_6396_ = (vec2<f32>(-(_e918), _e920) * 1.25f);
}
let _e924 = phi_6396_;
if _e910 {
let _e925 = suWide;
phi_6398_ = vec2<f32>((0.63f * _e925), -0.46f);
} else {
if _e916 {
let _e928 = suWide;
phi_6394_ = vec2<f32>((-0.66f * _e928), -0.5f);
} else {
phi_6394_ = vec2<f32>(0.02f, -0.6f);
}
let _e932 = phi_6394_;
phi_6398_ = _e932;
}
let _e934 = phi_6398_;
param_231 = _e924;
param_232 = _e934;
suGrass_f((&param_231), (&param_232));
continue;
continuing {
let _e935 = (_e909 + 1i);
phi_6390_ = _e935;
break if !((_e935 < _e904));
}
}
}
let _e938 = (_e581 * _e586);
if _e906 {
phi_6407_ = 0i;
} else {
phi_6407_ = (_e904 - 1i);
}
let _e941 = phi_6407_;
phi_4422_ = _e905;
if _e905 {
phi_4422_ = (_e906 || _e903);
}
let _e944 = phi_4422_;
if _e944 {
phi_6408_ = _e941;
loop {
let _e946 = phi_6408_;
let _e947 = (_e904 - 1i);
if (_e946 < _e947) {
phi_6413_ = (_e845 * _e586);
} else {
phi_6413_ = ((_e843 * (1f - (_e581 * (1f - _e586)))) * (1f - _e588));
}
let _e957 = phi_6413_;
suKeep = _e957;
if (_e946 == _e947) {
let _e959 = (*p_12);
let _e960 = suWide;
phi_6421_ = (((_e959 - (vec2<f32>((0.4f * _e960), -0.48f) * (1f - _e938))) * (1f - (0.2f * _e938))) + (vec2<f32>(0.1f, 0.48f) * _e938));
} else {
if (_e946 < 1i) {
let _e972 = (*p_12);
let _e973 = suWide;
phi_6416_ = ((_e972 - vec2<f32>((-0.4f * _e973), -0.5f)) * 0.86f);
} else {
let _e978 = suWide;
let _e980 = (*p_12)[0u];
let _e982 = (*p_12)[1u];
phi_6416_ = (vec2<f32>(((0.13f * _e978) - _e980), (_e982 + 0.5f)) * 1.5f);
}
let _e987 = phi_6416_;
phi_6421_ = _e987;
}
let _e989 = phi_6421_;
param_233 = _e989;
param_234 = vec2<f32>(0f, 0f);
suUmbel_f((&param_233), (&param_234));
continue;
continuing {
let _e990 = (_e946 + 1i);
phi_6408_ = _e990;
break if !((_e990 < _e904));
}
}
}
} else {
let _e998 = given.uOwn[7i];
let _e999 = max(_e998, 0f);
let _e1000 = (*p_12);
let _e1002 = vec2<f32>((0.4f * sin((_e596 * 0.02f))), 0f);
param_235 = ((_e1000 * 4.4f) + _e1002);
let _e1004 = noise_f((&param_235));
let _e1005 = (*p_12);
param_236 = (((_e1005 * 4.4f) + vec2<f32>(40f, 40f)) - _e1002);
let _e1009 = noise_f((&param_236));
let _e1010 = (*p_12);
param_237 = (_e1010 * 15f);
let _e1012 = noise_f((&param_237));
let _e1013 = (*p_12);
param_238 = ((_e1013 * 15f) + vec2<f32>(70f, 70f));
let _e1016 = noise_f((&param_238));
suWarp = (vec4<f32>(_e1004, _e1009, _e1012, _e1016) - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f));
if (_e999 > 0f) {
let _e1020 = suWarp;
let _e1021 = (*p_12)[1u];
let _e1023 = (*p_12)[0u];
let _e1029 = (*p_12)[0u];
let _e1031 = (*p_12)[1u];
let _e1038 = (*p_12)[1u];
let _e1044 = (*p_12)[0u];
suWarp = mix(_e1020, vec4<f32>(sin((((_e1021 * 7f) + (_e1023 * 2f)) - (_e596 * 0.31f))), (0.6f * sin((((_e1029 * 6f) - (_e1031 * 2f)) + (_e596 * 0.23f)))), (0.5f * sin(((_e1038 * 15f) - (_e596 * 0.47f)))), (0.4f * sin(((_e1044 * 13f) + (_e596 * 0.39f))))), vec4((_e999 * 0.75f)));
}
let _e1054 = (_e586 < 1f);
let _e1055 = (_e581 < 1f);
if (_e1054 && _e1055) {
suKeep = (_e845 * (1f - _e586));
let _e1059 = suWide;
let _e1062 = (*p_12);
param_239 = _e1062;
param_240 = vec2<f32>((-0.74f * _e1059), 0.38f);
suKelp_f((&param_239), (&param_240));
}
let _e1063 = (_e581 * _e588);
let _e1064 = suWide;
phi_4645_ = _e1054;
if _e1054 {
phi_4645_ = (_e1055 || (_e588 > 0f));
}
let _e1071 = phi_4645_;
if _e1071 {
phi_6343_ = 0i;
} else {
phi_6343_ = select(3i, 1i, ((_e588 > 0f) && _e1055));
}
let _e1076 = phi_6343_;
phi_6344_ = _e1076;
loop {
let _e1078 = phi_6344_;
let _e1079 = (_e1078 < 1i);
if _e1079 {
phi_6347_ = ((_e843 * (1f - _e586)) * (1f - (_e581 * (1f - _e588))));
} else {
if (_e1078 < 3i) {
phi_6346_ = (_e845 * _e588);
} else {
if (_e1078 < 6i) {
phi_6345_ = (1f - _e588);
} else {
phi_6345_ = _e586;
}
let _e1093 = phi_6345_;
phi_6346_ = (select(_e845, _e843, (_e1078 < 5i)) * _e1093);
}
let _e1096 = phi_6346_;
phi_6347_ = _e1096;
}
let _e1098 = phi_6347_;
suKeep = _e1098;
let _e1100 = table_4[_e1078];
f_2 = _e1100;
let _e1102 = table_5[_e1078];
g_1 = _e1102;
if _e1079 {
let _e1103 = suWide;
phi_6358_ = vec2<f32>(((-0.5f * _e1103) * (1f - _e1063)), -0.42f);
} else {
if ((_e1078 == 3i) || (_e1078 == 4i)) {
phi_6351_ = vec2<f32>(((0.22f * _e1064) * _e844), -0.43f);
} else {
let _e1112 = f_2[0u];
let _e1113 = suWide;
let _e1116 = f_2[1u];
phi_6351_ = vec2<f32>((_e1112 * _e1113), _e1116);
}
let _e1119 = phi_6351_;
phi_6358_ = _e1119;
}
let _e1121 = phi_6358_;
if _e1079 {
let _e1124 = f_2[2u];
f_2[2u] = (_e1124 + (0.1f * _e1063));
let _e1128 = f_2[3u];
f_2[3u] = (_e1128 + (0.28f * _e1063));
}
if (_e1078 == 3i) {
let _e1133 = f_2[3u];
f_2[3u] = (_e1133 + (0.07f * _e581));
}
if (_e1078 == 4i) {
let _e1138 = f_2[2u];
f_2[2u] = (_e1138 + (0.2f * _e581));
}
if (_e1079 || (_e1078 == 7i)) {
phi_6367_ = 1i;
} else {
if ((_e1078 == 2i) || (_e1078 == 5i)) {
phi_6366_ = 3i;
} else {
phi_6366_ = select(2i, 0i, (_e1078 == 6i));
}
let _e1148 = phi_6366_;
phi_6367_ = _e1148;
}
let _e1150 = phi_6367_;
let _e1151 = (*p_12);
param_241 = _e1151;
param_242 = _e1121;
let _e1153 = f_2[2u];
param_243 = _e1153;
let _e1155 = f_2[3u];
param_244 = _e1155;
let _e1157 = g_1[0u];
param_245 = _e1157;
let _e1159 = g_1[1u];
param_246 = _e1159;
let _e1161 = g_1[2u];
param_247 = _e1161;
let _e1163 = g_1[3u];
param_248 = _e1163;
param_249 = _e1150;
suWeed_f((&param_241), (&param_242), (&param_243), (&param_244), (&param_245), (&param_246), (&param_247), (&param_248), (&param_249));
let _e1164 = (_e1078 + 1i);
let _e1165 = (_e1164 == 1i);
phi_4869_ = _e1165;
if _e1165 {
phi_4869_ = ((_e588 <= 0f) || (_e581 >= 1f));
}
let _e1170 = phi_4869_;
phi_6370_ = _e1164;
if _e1170 {
phi_6370_ = 3i;
}
let _e1172 = phi_6370_;
phi_6372_ = _e1172;
if ((_e1172 == 3i) && (_e588 >= 1f)) {
phi_6372_ = 6i;
}
let _e1177 = phi_6372_;
continue;
continuing {
if (_e581 >= 1f) {
phi_6373_ = 5i;
} else {
phi_6373_ = select(6i, 8i, (_e586 > 0f));
}
let _e1182 = phi_6373_;
phi_6344_ = _e1177;
break if !((_e1177 < _e1182));
}
}
}
}
suKeep = _e582;
if (_e582 > 0f) {
let _e1186 = (*p_12);
param_250 = _e1186;
param_251 = _e560;
suSprigs_f((&param_250), (&param_251));
}
(*p_12) = _e718;
let _e1187 = (*p_12);
param_252 = ((_e1187 * 2.3f) + vec2<f32>(sin((_e596 * 0.007f)), 4f));
let _e1193 = noise_f((&param_252));
let _e1194 = (*p_12);
param_253 = ((_e1194 * 7f) + vec2<f32>(8f, 8f));
let _e1197 = noise_f((&param_253));
let _e1198 = vec2<f32>(_e1193, _e1197);
blot = _e1198;
let _e1200 = (*p_12)[0u];
let _e1202 = (*p_12)[1u];
param_254 = vec2<f32>((_e1200 * 1.3f), (_e1202 * 26f));
let _e1205 = noise_f((&param_254));
let _e1211 = given.uLevel;
let _e1224 = (*p_12)[0u];
let _e1225 = suHalf;
let _e1228 = suHalf;
let _e1231 = given.uLoop;
let _e1233 = (_e1224 - mix((-0.35f - _e1225), (_e1228 + 0.35f), _e1231));
let _e1242 = ((((((0.72f + (0.06f * _e1211)) + (0.3f * (dot(_e1198, vec2<f32>(0.65f, 0.35f)) - 0.5f))) + (0.2f * ((0.5f * (_e1205 + _e648)) - 0.5f))) + (0.12f * (_e632 - 0.5f))) + (exp((_e713 * -60f)) * 0.12f)) + ((0.16f * exp(((-(_e1233) * _e1233) * 30f))) * (0.4f + (0.6f * _e1211))));
let _e1244 = given.uCue;
phi_6426_ = _e1242;
if (_e1244 > 0.001f) {
let _e1246 = (*p_12)[1u];
let _e1247 = (1f - _e1244);
let _e1250 = (*p_12)[0u];
param_255 = vec2<f32>((_e1250 * 5f), 1f);
let _e1253 = noise_f((&param_255));
let _e1255 = ((_e1246 - mix(0.3f, -0.85f, _e1247)) + (0.07f * _e1253));
phi_6426_ = ((_e1242 - ((0.5f * sqrt(_e1244)) * exp(((-(_e1255) * _e1255) * select(1500f, 22f, (_e1255 > 0f)))))) + (((0.25f * _e1244) * _e1247) * smoothstep(0f, 0.5f, _e1255)));
}
let _e1272 = phi_6426_;
phi_6473_ = _e1272;
if _e778 {
phi_6473_ = mix(_e1272, ((_e1272 * _e841) * 1.15f), -(_e746));
}
let _e1278 = phi_6473_;
phi_6474_ = _e1278;
if _e722 {
let _e1279 = (*p_12)[0u];
param_256 = vec2<f32>((_e1279 * 13f), 1f);
let _e1282 = noise_f((&param_256));
let _e1284 = (*p_12)[0u];
let _e1287 = (*p_12)[1u];
param_257 = vec2<f32>(((_e1284 * 37f) + 3f), (_e1287 * 1.5f));
let _e1290 = noise_f((&param_257));
let _e1292 = ((_e1282 * 0.6f) + (_e1290 * 0.4f));
let _e1293 = (*p_12)[1u];
let _e1297 = smoothstep(-0.45f, 0.5f, (_e1293 + (0.45f * (_e1292 - 0.5f))));
let _e1306 = blot[1u];
let _e1310 = abs(((_e1297 - 0.5f) - (0.2f * (_e1306 - 0.5f))));
phi_6474_ = mix(_e1278, (((_e1278 * mix(1.22f, 0.5f, _e1297)) - ((0.22f * smoothstep(0.58f, 0.8f, _e1292)) * _e1297)) + (0.14f * exp((_e1310 * -30f)))), _e574);
}
let _e1318 = phi_6474_;
let _e1324 = suT;
let _e1326 = ((mix(_e1318, 0f, ((_e839 * 0.75f) * max(-(_e746), 0f))) * _e1324) * _e710);
phi_6570_ = _e1326;
if (_e576 > 0f) {
let _e1328 = (*p_12);
param_258 = (_e1328 * 24f);
let _e1330 = noise_f((&param_258));
let _e1331 = (_e1330 - 0.5f);
let _e1332 = (0.01f * _e1331);
let _e1333 = (*p_12)[0u];
let _e1334 = suWide;
let _e1339 = (*p_12)[0u];
let _e1340 = suWide;
let _e1347 = (*p_12)[1u];
let _e1351 = (*p_12);
param_259 = (_e1351 * vec2<f32>(31f, 34f));
let _e1353 = noise_f((&param_259));
let _e1355 = (*p_12);
param_260 = (_e1355 * 97f);
let _e1357 = noise_f((&param_260));
let _e1359 = ((_e1353 * 0.6f) + (_e1357 * 0.4f));
let _e1366 = (*p_12);
param_261 = (_e1366 * 5f);
let _e1368 = noise_f((&param_261));
phi_6570_ = max((_e1326 * (1f - (_e576 * ((0.85f * clamp(((1f - smoothstep(0f, 0.018f, (min(min(abs(((_e1333 - (0.31f * _e1334)) + _e1332)), abs(((_e1339 + (0.35f * _e1340)) + (_e1331 * 0.005f)))), abs(((_e1347 - 0.03f) - _e1332))) - (0.03f * smoothstep(0.55f, 0.9f, _e1359))))) + (0.5f * smoothstep(0.64f, 0.8f, ((_e1368 * 0.6f) + (_e1359 * 0.4f))))), 0f, 1f)) + 0.2f)))), 0f);
}
let _e1383 = phi_6570_;
phi_6635_ = _e839;
phi_6630_ = _e841;
phi_6571_ = (_e1383 + ((0.1f * _e702) * smoothstep(0.02f, 0.4f, _e1383)));
}
let _e1389 = phi_6635_;
let _e1391 = phi_6630_;
let _e1393 = phi_6571_;
let _e1394 = max(_e1393, 0f);
param_262 = _e1394;
let _e1395 = suPrint_f((&param_262));
phi_6576_ = _e1395;
if (_e568 > 0f) {
let _e1399 = given.uKind[0i];
let _e1402 = given.uKind[1i];
let _e1404 = blot[0u];
let _e1407 = (*p_12)[1u];
param_263 = _e1394;
param_264 = mix(_e1399, _e1402, vec3(smoothstep(0.3f, 0.75f, (((_e1404 * 0.7f) + 0.15f) + (0.4f * _e1407)))));
let _e1413 = suDyed_f((&param_263), (&param_264));
phi_6576_ = mix(_e1395, _e1413, vec3(_e568));
}
let _e1417 = phi_6576_;
let _e1419 = (1f - smoothstep(0.1f, 0.75f, _e1393));
let _e1420 = suTint;
let _e1425 = (_e1417 * mix(vec3<f32>(1f, 1f, 1f), _e1420, vec3(((0.34f * _e1419) * _e710))));
phi_6642_ = _e1419;
phi_6640_ = _e710;
phi_6637_ = _e1425;
if _e720 {
let _e1427 = (*p_12)[0u];
let _e1428 = suHalf;
let _e1443 = smoothstep(0f, 1f, ((((_e570 * 1.15f) - clamp(((((_e1427 / (2f * _e1428)) + 0.5f) + (0.1f * (_e648 - 0.5f))) + (0.04f * _e632)), 0f, 1f)) + (0.04f * smoothstep(0.8f, 1f, _e570))) * 6.6666665f));
let _e1444 = suT;
let _e1450 = given.uLevel;
let _e1454 = clamp((((1f - _e1444) * (0.92f + (0.35f * _e702))) * (1f + (0.5f * _e1450))), 0f, 1f);
let _e1456 = blot[0u];
let _e1459 = blot[1u];
let _e1464 = blot[0u];
let _e1468 = (vec3<f32>(0.925f, 0.91f, 0.855f) * (0.97f + (0.05f * (_e1464 - 0.5f))));
let _e1469 = suInk;
let _e1472 = given.uKind[1i];
let _e1479 = mix(_e1468, (_e1468 * mix(vec3<f32>(1f, 1f, 1f), _e1472, vec3<f32>(0.45f, 0.45f, 0.45f))), vec3(max(((_e574 * smoothstep(0.35f, 0.7f, ((_e1456 * 0.6f) + (_e1459 * 0.4f)))) * 0.8f), (_e574 * 0.25f))));
let _e1482 = given.uKind[0i];
let _e1492 = given.uOwn[6i];
let _e1499 = blot[1u];
let _e1510 = (*p_12)[0u];
let _e1511 = suHalf;
let _e1514 = suHalf;
let _e1517 = given.uLoop;
let _e1519 = (_e1510 - mix((-0.35f - _e1511), (_e1514 + 0.35f), _e1517));
let _e1527 = given.uCue;
let _e1529 = (*p_12)[1u];
let _e1537 = (mix(mix(_e1479, ((_e1479 * mix(vec3<f32>(1f, 1f, 1f), mix(_e1482, _e1472, vec3(_e1391)), vec3<f32>(0.8f, 0.8f, 0.8f))) * (1.18f - (0.35f * _e1391))), vec3((max(-(_e1492), 0f) * (1f - _e1389)))), ((_e1472 * (0.82f + (0.16f * _e1499))) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(((0.75f * max(-(_e611), 0f)) * _e710))) * ((1f - (0.05f * exp(((-(_e1519) * _e1519) * 30f)))) - ((0.1f * _e1527) * (1f - smoothstep(-0.1f, 0.3f, (_e1529 - mix(0.3f, -0.85f, (1f - _e1527))))))));
phi_6642_ = mix(_e1419, (1f - (0.5f * _e1454)), _e1443);
phi_6640_ = mix(_e710, 1f, _e1443);
phi_6637_ = mix(_e1425, mix(_e1537, min((_e1469 * (0.85f + (0.3f * _e700))), _e1537), vec3((_e1454 * 0.96f))), vec3(_e1443));
}
let _e1552 = phi_6642_;
let _e1554 = phi_6640_;
let _e1556 = phi_6637_;
phi_6638_ = _e1556;
if (_e576 > 0f) {
let _e1558 = (*p_12);
param_265 = ((_e1558 * 9f) + vec2<f32>(3f, 3f));
let _e1561 = noise_f((&param_265));
let _e1563 = (*p_12);
param_266 = (_e1563 * 37f);
let _e1565 = noise_f((&param_266));
let _e1569 = (*p_12);
param_267 = (_e1569 * 24f);
let _e1571 = noise_f((&param_267));
let _e1572 = (_e1571 - 0.5f);
let _e1573 = (0.01f * _e1572);
let _e1574 = (*p_12)[0u];
let _e1575 = suWide;
let _e1579 = abs(((_e1574 - (0.31f * _e1575)) + _e1573));
let _e1583 = (*p_12)[0u];
let _e1584 = suWide;
let _e1589 = abs(((_e1583 + (0.35f * _e1584)) + (_e1572 * 0.005f)));
let _e1594 = (*p_12)[1u];
let _e1597 = abs(((_e1594 - 0.03f) - _e1573));
let _e1604 = blot[0u];
phi_6638_ = (mix(_e1556, (_e1556 * vec3<f32>(0.93f, 0.86f, 0.72f)), vec3((_e576 * (0.7f + (0.3f * _e1604))))) * (vec3<f32>(1f, 1f, 1f) - (((vec3<f32>(0.16f, 0.26f, 0.36f) * smoothstep(0.66f, 0.8f, ((_e1561 * 0.75f) + (0.25f * _e1565)))) + vec3((0.22f * min(((exp((_e1579 * -130f)) + exp((_e1589 * -130f))) + exp((_e1597 * -130f))), 1f)))) * _e576)));
}
let _e1619 = phi_6638_;
let _e1620 = (*p_12)[0u];
let _e1621 = lim[0u];
let _e1625 = (*p_12)[1u];
let _e1629 = blot;
param_268 = (vec2<f32>(((_e1620 / (2f * _e1621)) + 0.5f), (0.5f - (_e1625 * 1.1363636f))) + ((_e1629 - vec2<f32>(0.5f, 0.5f)) * 0.05f));
let _e1633 = piece_f((&param_268));
m_1 = _e1633;
let _e1641 = m_1[3u];
if (_e1552 > 0.02f) {
let _e1650 = (*p_12);
param_269 = ((_e1650 * 210f) + vec2<f32>(-0.45f, 0.45f));
let _e1653 = noise_f((&param_269));
phi_6643_ = (_e1552 * (_e1653 - _e697));
} else {
phi_6643_ = 0f;
}
let _e1657 = phi_6643_;
let _e1660 = (*p_12);
let _e1661 = (*p_12);
let _e1665 = (*p_12)[1u];
let _e1666 = (*p_12)[0u];
return (mix(_e1619, ((_e1619 * 0.75f) + ((_e1633.xyz * 0.35f) * (vec3<f32>(0.3f, 0.3f, 0.3f) + _e1619))), vec3((((0.8f * clamp(_e1641, 0f, 1f)) * _e1554) * (1f - _e1552)))) * (((1f - (0.055f * _e1657)) - (0.05f * dot(_e1660, _e1661))) + (0.02f * (_e1665 - _e1666))));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_270: f32;
var phi_6657_: f32;
let _e469 = given.uStand[0u];
param_270 = _e469;
let _e470 = rot_f((&param_270));
let _e471 = (*p_13);
(*p_13) = (_e470 * _e471);
let _e475 = given.uBend[0u];
if (_e475 > 1.5f) {
let _e477 = (6.2831855f / _e475);
let _e478 = (*p_13);
let _e479 = length(_e478);
if (_e479 > 0.00001f) {
let _e482 = (*p_13)[1u];
let _e484 = (*p_13)[0u];
phi_6657_ = atan2(_e482, _e484);
} else {
phi_6657_ = 0f;
}
let _e487 = phi_6657_;
let _e494 = abs(((_e487 - (floor((_e487 / _e477)) * _e477)) - (3.1415927f / _e475)));
(*p_13) = (vec2<f32>(cos(_e494), sin(_e494)) * _e479);
}
let _e501 = given.uBend[1u];
let _e503 = (*p_13);
let _e504 = (*p_13);
let _e509 = (*p_13);
(*p_13) = (_e509 * max(0.2f, (1f + ((0.55f * _e501) * dot(_e503, _e504)))));
let _e513 = given.uBend[2u];
let _e516 = (*p_13)[1u];
let _e519 = given.uTime;
let _e523 = (*p_13)[1u];
let _e531 = (*p_13)[0u];
let _e536 = (*p_13)[0u];
let _e545 = (*p_13);
(*p_13) = (_e545 + (vec2<f32>((sin(((_e516 * 9f) + (_e519 * 0.53f))) + (0.6f * sin(((_e523 * 21f) - (_e519 * 0.71f))))), (sin(((_e531 * 8f) - (_e519 * 0.47f))) + (0.6f * sin(((_e536 * 19f) + (_e519 * 0.67f)))))) * (0.02f * _e513)));
let _e547 = (*p_13);
let _e550 = given.uStand[3u];
let _e554 = given.uStand;
return ((_e547 / vec2(_e550)) + _e554.yz);
}
fn main_1() {
var param_271: vec2<f32>;
var param_272: vec2<f32>;
var param_273: vec3<f32>;
var param_274: vec2<f32>;
var param_275: vec3<f32>;
var param_276: f32;
var param_277: vec3<f32>;
var param_278: vec2<f32>;
var phi_6192_: vec2<f32>;
var phi_6193_: vec3<f32>;
let _e474 = gl_FragCoord_1[0u];
let _e477 = given.uRes[1u];
let _e479 = gl_FragCoord_1[1u];
let _e481 = gl_FragCoord_1;
let _e486 = vec4<f32>(_e474, (_e477 - _e479), _e481.z, _e481.w).xy;
let _e488 = given.uRes;
let _e492 = ((_e486 - (_e488 * 0.5f)) / vec2(_e477));
let _e494 = given.uSize;
let _e497 = (_e492 / vec2((0.5f + _e494)));
let _e499 = given.uWorld;
let _e500 = (_e499 > 0.5f);
phi_6192_ = _e497;
if _e500 {
param_271 = _e497;
let _e501 = worldStand_f((&param_271));
phi_6192_ = _e501;
}
let _e503 = phi_6192_;
param_272 = _e503;
let _e504 = render_f((&param_272));
let _e505 = max(_e504, vec3<f32>(0f, 0f, 0f));
phi_6193_ = _e505;
if _e500 {
param_273 = _e505;
param_274 = _e492;
let _e506 = worldColour_f((&param_273), (&param_274));
phi_6193_ = _e506;
}
let _e508 = phi_6193_;
param_275 = _e508;
let _e510 = given.uHue;
param_276 = _e510;
let _e511 = hueShift_f((&param_275), (&param_276));
param_277 = _e511;
let _e512 = grade_f((&param_277));
let _e514 = given.uTime;
param_278 = (_e486 + vec2((fract(_e514) * 91.7f)));
let _e519 = hash21_f((&param_278));
let _e524 = clamp((_e512 + vec3(((_e519 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e524.x, _e524.y, _e524.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
