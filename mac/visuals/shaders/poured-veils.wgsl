const table_0: array<f32, 6> = array<f32, 6>(-0.17f, 0.1f, -0.08f, 0.22f, -0.13f, 0.02f);
const table_1: array<f32, 6> = array<f32, 6>(0.46f, 0.84f, 0.64f, 1f, 0.75f, 0.55f);
const table_2: array<f32, 6> = array<f32, 6>(1.12f, 1.16f, 1.22f, 1.1f, 1.04f, 1.36f);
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
var<private> pvPx: f32;
var<private> pvOver: vec3<f32>;
var<private> pvLay: f32;
var<private> pvSoak: vec3<f32>;
var<private> pvTint: vec3<f32>;
var<private> pvHigh: f32;
var<private> pvHalo: vec3<f32>;
var<private> pvTall: f32;
var<private> pvWet: f32;
var<private> pvFilm: f32;
var<private> pvGlint: f32;
var<private> pvOpen: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e408 = (*p);
(*p) = fract((_e408 * vec2<f32>(105.354f, 406.228f)));
let _e411 = (*p);
let _e412 = (*p);
let _e415 = (*p);
(*p) = (_e415 + vec2(dot(_e411, (_e412 + vec2<f32>(47.04f, 47.04f)))));
let _e419 = (*p)[0u];
let _e421 = (*p)[1u];
return fract((_e419 * _e421));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e408 = (*c);
let _e416 = (*c)[2u];
let _e420 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e408.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e420)) * _e416);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e410 = (*c_1);
let _e415 = (*c_1);
let _e421 = (*c_1)[2u];
let _e423 = (*c_1)[1u];
let _e426 = mix(vec4<f32>(_e410.z, _e410.y, -1f, 0.6666667f), vec4<f32>(_e415.y, _e415.z, 0f, -0.33333334f), vec4(step(_e421, _e423)));
q = _e426;
let _e429 = (*c_1)[0u];
let _e434 = (*c_1)[0u];
let _e439 = q[0u];
let _e440 = (*c_1)[0u];
r = mix(vec4<f32>(_e426.x, _e426.y, _e426.w, _e429), vec4<f32>(_e434, _e426.y, _e426.z, _e426.x), vec4(step(_e439, _e440)));
let _e445 = r[0u];
let _e447 = r[3u];
let _e449 = r[1u];
let _e451 = (_e445 - min(_e447, _e449));
let _e453 = r[2u];
let _e454 = r[3u];
let _e455 = r[1u];
let _e462 = r[0u];
let _e465 = r[0u];
return vec3<f32>(abs((_e453 + ((_e454 - _e455) / ((6f * _e451) + 0.000001f)))), (_e451 / (_e462 + 0.000001f)), _e465);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4750_: bool;
let _e412 = given.uCalm;
let _e413 = (_e412 <= 0f);
phi_4750_ = _e413;
if _e413 {
let _e415 = given.uPull;
phi_4750_ = (_e415 <= 0f);
}
let _e418 = phi_4750_;
if _e418 {
let _e419 = (*c_2);
return _e419;
}
let _e420 = (*c_2);
param = _e420;
let _e421 = gradeToHsv_f((&param));
h = _e421;
let _e423 = given.uArcMid;
let _e425 = given.uArcWide;
let _e427 = h[0u];
let _e435 = h[1u];
let _e438 = h[2u];
param_1 = vec3<f32>(fract((_e423 + (_e425 * sin((6.2831855f * (_e427 - 0.32f)))))), (_e435 * 0.9f), _e438);
let _e440 = gradeToRgb_f((&param_1));
let _e441 = (*c_2);
let _e443 = given.uPull;
(*c_2) = mix(_e441, _e440, vec3(_e443));
let _e446 = (*c_2);
let _e448 = (*c_2);
(*c_2) = mix(_e448, vec3(dot(_e446, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e412));
let _e452 = min(_e412, 0.5f);
let _e453 = (*c_2);
return ((_e453 * (1f - (0.2f * _e452))) + vec3((0.024f * _e452)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e409 = (*turn);
let _e410 = (_e409 * 6.2831855f);
let _e411 = cos(_e410);
let _e412 = (*c_3);
let _e414 = (*c_3);
let _e419 = (*c_3);
return (((_e412 * _e411) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e414) * sin(_e410))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e419)) * (1f - _e411)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e408 = (*c_4);
return dot(_e408, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5164_: f32;
var phi_5165_: vec3<f32>;
var phi_5166_: f32;
let _e412 = (*c_5);
let _e416 = given.uTouch[0u];
(*c_5) = (min(_e412, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e416)));
let _e420 = (*c_5);
let _e423 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e420, vec3((1f + (select(1.1f, 0.7f, (_e423 < 0f)) * _e423)))), vec3<f32>(0f, 0f, 0f));
let _e431 = (*c_5);
param_2 = _e431;
let _e432 = worldLight_f((&param_2));
let _e435 = given.uTouch[3u];
phi_5164_ = _e432;
if (_e435 > 0f) {
let _e437 = (*c_5);
(*c_5) = max((_e437 + vec3((_e435 * (1f - (2f * min(_e432, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e445 = (*c_5);
param_3 = _e445;
let _e446 = worldLight_f((&param_3));
phi_5164_ = _e446;
}
let _e448 = phi_5164_;
let _e450 = given.uToned;
if (_e450 > 0f) {
let _e452 = clamp(_e448, 0f, 1f);
if (_e452 < 0.5f) {
let _e456 = given.uTones[0i];
let _e459 = given.uTones[1i];
phi_5165_ = mix(_e456, _e459, vec3(smoothstep(0f, 0.5f, _e452)));
} else {
let _e465 = given.uTones[1i];
let _e468 = given.uTones[2i];
phi_5165_ = mix(_e465, _e468, vec3(smoothstep(0.5f, 1f, _e452)));
}
let _e473 = phi_5165_;
let _e474 = (*c_5);
(*c_5) = mix(_e474, _e473, vec3(_e450));
}
let _e477 = (*c_5);
param_4 = _e477;
let _e478 = worldLight_f((&param_4));
let _e480 = (*c_5);
let _e483 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e478), _e480, vec3((1f + (select(1.2f, 1f, (_e483 < 0f)) * _e483)))), vec3<f32>(0f, 0f, 0f));
let _e493 = given.uMist[3u];
if (_e493 > 0f) {
let _e496 = (*p_1)[1u];
let _e498 = clamp((0.5f + _e496), 0f, 1f);
let _e500 = given.uMistFrom;
if (_e500 < 0f) {
phi_5166_ = mix(1f, (1f - _e498), -(_e500));
} else {
phi_5166_ = mix(1f, _e498, _e500);
}
let _e507 = phi_5166_;
let _e508 = (*c_5);
let _e510 = given.uMist;
(*c_5) = mix(_e508, _e510.xyz, vec3(clamp((_e493 * mix(1f, (1.4f * _e507), abs(_e500))), 0f, 1f)));
}
let _e519 = (*c_5);
let _e521 = given.uEdge;
let _e522 = (*p_1);
return (_e519 * (1f - (_e521 * smoothstep(0.3f, 1.05f, length((_e522 * vec2<f32>(0.8f, 1.1f)))))));
}
fn pvInk_f(k: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e409 = (*k)[0u];
let _e411 = (*k)[1u];
let _e413 = (*k)[2u];
let _e417 = (*k);
(*k) = (_e417 / vec3(max(max(_e409, max(_e411, _e413)), 0.05f)));
let _e420 = (*k);
return (vec3<f32>(0.1f, 0.1f, 0.1f) + clamp((log(max(_e420, vec3<f32>(0.01f, 0.01f, 0.01f))) * -1.6f), vec3<f32>(0.03f, 0.03f, 0.03f), vec3<f32>(2.2f, 2.2f, 2.2f)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e408 = (*a);
let _e409 = cos(_e408);
let _e410 = (*a);
let _e411 = sin(_e410);
return mat2x2<f32>(vec2<f32>(_e409, -(_e411)), vec2<f32>(_e411, _e409));
}
fn pvFilmOf_f(k_1: ptr<function, vec3<f32>>, w: ptr<function, f32>) {
let _e409 = pvOver;
let _e410 = (*k_1);
let _e411 = (*w);
pvOver = mix(_e409, _e410, vec3(_e411));
let _e414 = pvLay;
let _e416 = (*w);
let _e418 = pvLay;
pvLay = (_e418 + ((1f - _e414) * _e416));
return;
}
fn pvBody_f(k_2: ptr<function, vec3<f32>>, amt: ptr<function, f32>, a_1: ptr<function, f32>) {
var param_5: vec3<f32>;
var param_6: f32;
let _e412 = (*a_1);
let _e414 = (*amt);
let _e420 = (*k_2);
param_5 = _e420;
param_6 = ((_e412 * 0.94f) * (1f - exp((-3.4f * max(_e414, 0f)))));
pvFilmOf_f((&param_5), (&param_6));
return;
}
fn pvStain_f(d: ptr<function, f32>, soft: ptr<function, f32>, body: ptr<function, f32>, rim: ptr<function, f32>, ink: ptr<function, vec3<f32>>, amt_1: ptr<function, f32>) {
var param_7: vec3<f32>;
var param_8: f32;
var param_9: f32;
let _e418 = given.uOwn[4i];
let _e420 = max(-(_e418), 0f);
let _e422 = (*soft);
(*soft) = (_e422 + (0.05f * _e420));
let _e424 = max(_e418, 0f);
let _e427 = (*body);
(*body) = (_e427 * (1f - (0.9f * _e424)));
let _e432 = (*rim);
(*rim) = (_e432 * ((1f + (0.6f * _e424)) - _e420));
let _e434 = (*soft);
let _e436 = pvPx;
let _e438 = (*soft);
let _e439 = pvPx;
let _e441 = (*d);
let _e442 = smoothstep((-(_e434) - _e436), (_e438 + _e439), _e441);
let _e443 = (*d);
let _e444 = (*soft);
let _e447 = max((_e443 - (0.6f * _e444)), 0f);
let _e449 = ((_e447 - 0.026f) * 66.66667f);
let _e451 = (1f + (_e447 * 22f));
let _e464 = (((1.4f * exp((_e447 * -181.81818f))) + (0.24f * max((1f - (_e449 * _e449)), 0f))) + ((0.38f / _e451) * (1f / _e451)));
let _e465 = (*ink);
let _e466 = (*amt_1);
let _e469 = (*body);
let _e470 = (*rim);
let _e472 = given.uTone;
let _e476 = (*soft);
let _e482 = pvSoak;
pvSoak = (_e482 + (((_e465 * _e466) * _e442) * (_e469 + (((_e470 * (0.5f + _e472)) * _e464) / (1f + (_e476 * 60f))))));
let _e484 = (*amt_1);
let _e486 = (*body);
let _e488 = (*rim);
let _e493 = pvTint;
param_7 = _e493;
param_8 = ((_e484 * _e442) * ((0.75f * _e486) + ((0.55f * _e488) * _e464)));
param_9 = 1f;
pvBody_f((&param_7), (&param_8), (&param_9));
let _e494 = (*amt_1);
let _e497 = (*d);
let _e501 = (*d);
let _e509 = pvHigh;
pvHigh = (_e509 + ((min(_e494, 1.2f) * 0.6f) * (1f - exp(((-(max((_e497 + 0.012f), 0f)) * max((_e501 + 0.012f), 0f)) * 625f)))));
let _e511 = (*d);
let _e514 = given.uMic;
let _e518 = (1f + (abs(_e511) / (0.02f + (0.016f * _e514))));
let _e519 = pvHalo;
let _e520 = (*amt_1);
let _e526 = pvSoak;
pvSoak = (_e526 + ((_e519 * _e520) / vec3(((_e518 * _e518) * _e518))));
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_311_: bool;
var phi_318_: bool;
var phi_325_: bool;
let _e409 = (*uv)[0u];
let _e410 = (_e409 < 0f);
phi_311_ = _e410;
if !(_e410) {
let _e412 = (*uv)[0u];
phi_311_ = (_e412 > 1f);
}
let _e415 = phi_311_;
phi_318_ = _e415;
if !(_e415) {
let _e418 = (*uv)[1u];
phi_318_ = (_e418 < 0f);
}
let _e421 = phi_318_;
phi_325_ = _e421;
if !(_e421) {
let _e424 = (*uv)[1u];
phi_325_ = (_e424 > 1f);
}
let _e427 = phi_325_;
if _e427 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e428 = (*uv);
let _e429 = textureSample(uMapT, uMapS, _e428);
return _e429;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e408 = (*x);
let _e410 = (clamp(_e408, 0f, 1f) * 15f);
let _e412 = i32(floor(_e410));
let _e415 = given.uBands[_e412];
let _e420 = given.uBands[min((_e412 + 1i), 15i)];
return mix(_e415, _e420, fract(_e410));
}
fn smin_f(a_2: ptr<function, f32>, b: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e410 = (*b);
let _e411 = (*a_2);
let _e414 = (*k_3);
let _e417 = clamp((0.5f + ((0.5f * (_e410 - _e411)) / _e414)), 0f, 1f);
let _e418 = (*b);
let _e419 = (*a_2);
let _e421 = (*k_3);
return (mix(_e418, _e419, _e417) - ((_e421 * _e417) * (1f - _e417)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e413 = (*p_2);
let _e414 = floor(_e413);
let _e415 = (*p_2);
let _e416 = fract(_e415);
f = ((_e416 * _e416) * (vec2<f32>(3f, 3f) - (_e416 * 2f)));
param_10 = _e414;
let _e421 = hash21_f((&param_10));
param_11 = (_e414 + vec2<f32>(1f, 0f));
let _e423 = hash21_f((&param_11));
let _e425 = f[0u];
param_12 = (_e414 + vec2<f32>(0f, 1f));
let _e428 = hash21_f((&param_12));
param_13 = (_e414 + vec2<f32>(1f, 1f));
let _e430 = hash21_f((&param_13));
let _e431 = f[0u];
let _e434 = f[1u];
return mix(mix(_e421, _e423, _e425), mix(_e428, _e430, _e431), _e434);
}
fn pvPool_f(p_3: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, R: ptr<function, f32>, sd: ptr<function, f32>, k_4: ptr<function, vec3<f32>>, turn_1: ptr<function, f32>, lev: ptr<function, f32>, bleed: ptr<function, f32>, fine: ptr<function, f32>, ns: ptr<function, vec4<f32>>) {
var v: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var e0_: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: vec3<f32>;
var param_29: f32;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: vec3<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var bv: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec3<f32>;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: f32;
var param_44: f32;
var phi_2177_: bool;
var phi_5109_: vec3<f32>;
var phi_5105_: f32;
var phi_5103_: i32;
var phi_5106_: f32;
var phi_5111_: f32;
var phi_5128_: vec3<f32>;
var phi_2786_: bool;
var local: vec3<f32>;
var phi_5119_: vec3<f32>;
var phi_5118_: vec3<f32>;
var local_1: f32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e451 = (*p_3);
let _e452 = (*c_6);
v = (_e451 - _e452);
let _e456 = given.uOwn[3i];
let _e457 = max(_e456, 0f);
let _e459 = max(-(_e456), 0f);
let _e462 = given.uOwn[7i];
let _e463 = (_e462 > 0f);
phi_2177_ = _e463;
if _e463 {
let _e465 = v[1u];
phi_2177_ = (_e465 < 0f);
}
let _e468 = phi_2177_;
if _e468 {
let _e470 = v[0u];
let _e472 = (*sd);
let _e475 = (*sd);
param_14 = vec2<f32>(((_e470 * 9f) + (_e472 * 5f)), _e475);
let _e477 = noise_f((&param_14));
let _e482 = (*R);
let _e485 = v[1u];
let _e489 = v[1u];
v[1u] = (_e489 / (1f + ((_e462 * (0.25f + (3.2f * smoothstep(0.35f, 0.95f, _e477)))) * smoothstep(0f, (-0.6f * _e482), _e485))));
}
if (_e462 < 0f) {
let _e493 = v[1u];
let _e495 = (*sd);
let _e498 = (*sd);
param_15 = vec2<f32>(((_e493 * 8f) + (_e495 * 5f)), _e498);
let _e500 = noise_f((&param_15));
let _e505 = (*R);
let _e507 = (*R);
let _e510 = v[0u];
let _e514 = v[0u];
v[0u] = (_e514 / (1f - ((_e462 * (0.3f + (2.4f * (_e500 * _e500)))) * smoothstep((-0.3f * _e505), (0.6f * _e507), _e510))));
}
let _e516 = (*R);
let _e518 = ((_e516 * 1.5f) + 0.05f);
let _e519 = v;
if (dot(_e519, _e519) > (_e518 * _e518)) {
return;
}
let _e523 = (1f - _e457);
let _e525 = (*R);
let _e527 = v;
let _e529 = (*R);
let _e532 = (*sd);
param_16 = (((_e527 * 1.5f) / vec2(_e529)) + vec2(_e532));
let _e535 = noise_f((&param_16));
let _e536 = v;
let _e538 = (*R);
let _e541 = (*sd);
param_17 = ((((_e536 * 1.5f) / vec2(_e538)) + vec2(_e541)) + vec2<f32>(21f, 21f));
let _e545 = noise_f((&param_17));
let _e549 = v;
v = (_e549 + ((vec2<f32>(_e535, _e545) - vec2<f32>(0.5f, 0.5f)) * ((0.42f * _e523) * _e525)));
if (_e459 > 0f) {
let _e552 = (*R);
let _e554 = v;
let _e556 = (*R);
let _e559 = (*sd);
param_18 = (((_e554 * 3.6f) / vec2(_e556)) + vec2(_e559));
let _e562 = noise_f((&param_18));
let _e563 = v;
let _e565 = (*R);
let _e568 = (*sd);
param_19 = ((((_e563 * 3.6f) / vec2(_e565)) + vec2(_e568)) + vec2<f32>(31f, 31f));
let _e572 = noise_f((&param_19));
let _e576 = v;
let _e578 = (*R);
let _e581 = (*sd);
param_20 = (((_e576 * 9f) / vec2(_e578)) - vec2(_e581));
let _e584 = noise_f((&param_20));
let _e585 = v;
let _e587 = (*R);
let _e590 = (*sd);
param_21 = ((((_e585 * 9f) / vec2(_e587)) + vec2(_e590)) + vec2<f32>(11f, 11f));
let _e594 = noise_f((&param_21));
let _e600 = v;
v = (_e600 + ((((vec2<f32>(_e562, _e572) - vec2<f32>(0.5f, 0.5f)) * 0.8f) + ((vec2<f32>(_e584, _e594) - vec2<f32>(0.5f, 0.5f)) * 0.35f)) * (_e459 * _e552)));
}
let _e602 = (*R);
let _e603 = (*lev);
let _e606 = (_e602 * (1f + (0.1f * _e603)));
let _e607 = (*sd);
let _e610 = (*sd);
let _e613 = vec2<f32>(cos((_e607 * 2.4f)), sin((_e610 * 2.4f)));
e0_ = _e613;
let _e615 = e0_[1u];
let _e618 = e0_[0u];
let _e619 = vec2<f32>(-(_e615), _e618);
let _e620 = v;
let _e624 = (*R);
let _e631 = (*R);
param_22 = (length(_e620) - (0.78f * _e606));
param_23 = (length((_e620 - (_e613 * (0.66f * _e624)))) - (0.46f * _e606));
param_24 = (0.3f * _e631);
let _e633 = smin_f((&param_22), (&param_23), (&param_24));
let _e634 = v;
let _e635 = (*R);
let _e645 = (*R);
param_25 = _e633;
param_26 = (length((_e634 - (((_e619 * 0.427f) - (_e613 * 0.904f)) * (0.8f * _e635)))) - (0.24f * _e606));
param_27 = (0.3f * _e645);
let _e647 = smin_f((&param_25), (&param_26), (&param_27));
let _e648 = v;
let _e655 = (*ns)[2u];
let _e658 = (*fine);
let _e663 = (-(mix(_e647, (length(_e648) - (0.98f * _e606)), _e457)) + (((0.003f * (_e655 - 0.5f)) + _e658) * (1f - (0.8f * _e457))));
let _e664 = (*lev);
let _e666 = (0.6f + (0.9f * _e664));
let _e667 = (*bleed);
let _e669 = pvPx;
let _e671 = (*bleed);
let _e672 = pvPx;
let _e674 = smoothstep((-(_e667) - _e669), (_e671 + _e672), _e663);
let _e675 = pvHalo;
let _e679 = given.uMic;
let _e685 = pvSoak;
pvSoak = (_e685 + (_e675 * exp((-(abs(_e663)) / (0.015f + (0.012f * _e679))))));
if (_e663 < -0.04f) {
return;
}
let _e688 = (*turn_1);
let _e690 = (*k_4);
param_28 = _e690;
param_29 = -(_e688);
let _e691 = hueShift_f((&param_28), (&param_29));
param_30 = _e691;
let _e692 = pvInk_f((&param_30));
let _e693 = (*k_4);
param_31 = _e693;
let _e694 = (*turn_1);
param_32 = _e694;
let _e695 = hueShift_f((&param_31), (&param_32));
param_33 = _e695;
let _e696 = pvInk_f((&param_33));
let _e697 = (*p_3);
let _e699 = (*sd);
let _e704 = given.uTime;
param_34 = (((_e697 * 6f) + vec2((_e699 * 3f))) + vec2((0.011f * _e704)));
let _e708 = noise_f((&param_34));
let _e709 = (*ns)[2u];
let _e710 = pvFilm;
pvFilm = max(_e710, _e674);
let _e712 = vec3(_e708);
let _e724 = given.uOwn[4i];
let _e725 = max(_e724, 0f);
let _e729 = max(-(_e724), 0f);
phi_5109_ = (((mix(_e692, _e696, _e712) * _e674) * ((0.05f + ((0.32f * _e708) * _e708)) + ((0.1f * _e709) * _e709))) * ((1f - (0.85f * _e725)) + _e729));
phi_5105_ = 0f;
phi_5103_ = 0i;
loop {
let _e733 = phi_5109_;
let _e735 = phi_5105_;
let _e737 = phi_5103_;
local = _e733;
local_2 = _e733;
local_3 = _e733;
if (_e737 < 4i) {
let _e740 = (*R);
if ((_e737 > 2i) && (_e740 < 0.2f)) {
break;
}
let _e743 = f32(_e737);
let _e744 = (*sd);
let _e748 = fract(((_e744 * 3.31f) + (_e743 * 0.618f)));
let _e750 = (*ns)[0u];
let _e752 = (*ns)[1u];
let _e756 = (*R);
let _e760 = (*R);
let _e765 = ((_e663 - (_e735 * _e756)) - ((((_e743 * 0.11f) * _e760) * (mix(_e750, _e752, fract((_e748 * 7f))) - 0.4f)) * _e523));
let _e766 = (*sd);
local_1 = (_e735 + (0.1f + (0.15f * fract(((_e766 * 5.17f) + (_e743 * 0.381f))))));
if (_e765 < -0.04f) {
phi_5128_ = _e733;
continue;
}
let _e775 = (*bleed);
let _e777 = pvPx;
let _e779 = (*bleed);
let _e780 = pvPx;
let _e782 = smoothstep((-(_e775) - _e777), (_e779 + _e780), _e765);
let _e783 = max(_e765, 0f);
let _e787 = (1f + (_e783 / (0.04f + (0.06f * _e748))));
let _e790 = given.uTone;
if (_e737 == 0i) {
phi_5106_ = 0.8f;
} else {
param_35 = ((_e743 + 0.5f) * 0.25f);
let _e806 = band_f((&param_35));
let _e809 = (*ns)[1u];
let _e810 = (*ns)[0u];
phi_5106_ = (((0.12f + ((0.45f * _e748) * _e748)) + (0.5f * _e806)) * smoothstep(0.15f, 0.6f, mix(_e809, (1f - _e810), fract((_e748 * 19f)))));
}
let _e818 = phi_5106_;
let _e838 = ((_e783 - 0.011f) * 142.85713f);
let _e843 = pvWet;
let _e845 = given.uKeys;
if ((_e737 - (i32(floor((f32(_e737) / f32(2i)))) * 2i)) == 0i) {
let _e858 = (*ns)[3u];
phi_5111_ = _e858;
} else {
let _e860 = (*ns)[3u];
phi_5111_ = (1f - _e860);
}
let _e863 = phi_5111_;
pvWet = max(_e843, (((0.2f + (0.8f * _e845)) * (max((1f - (_e838 * _e838)), 0f) * _e782)) * smoothstep(0.5f, 0.8f, _e863)));
phi_5128_ = (_e733 + ((mix(_e692, _e696, vec3((_e743 * 0.33333334f))) * _e782) * (0.04f + ((((((((0.5f + _e790) * 1.2f) * exp((_e783 * -181.81818f))) + ((0.48f / _e787) * (1f / _e787))) * (1f - ((0.6f * _e725) * smoothstep(0.012f, 0.03f, _e783)))) * _e818) * (1f + _e725)) * (1f - (0.96f * _e729))))));
continue;
} else {
break;
}
continuing {
let _e868 = phi_5128_;
phi_5109_ = _e868;
let _e1028 = local_1;
phi_5105_ = _e1028;
phi_5103_ = (_e737 + 1i);
}
}
let _e870 = (*R);
let _e873 = ((_e870 > 0.3f) && (_e457 < 0.99f));
phi_2786_ = _e873;
if _e873 {
phi_2786_ = (_e724 > -0.99f);
}
let _e876 = phi_2786_;
let _e1040 = local_3;
phi_5118_ = _e1040;
if _e876 {
let _e877 = (*p_3);
let _e878 = (*c_6);
let _e880 = (*R);
bv = ((_e877 - _e878) - (((_e613 * -0.307f) - (_e619 * 0.952f)) * (0.42f * _e880)));
let _e887 = (*R);
let _e889 = (*p_3);
let _e891 = (*sd);
param_36 = ((_e889 * 5f) + vec2(_e891));
let _e894 = noise_f((&param_36));
let _e895 = (*p_3);
let _e897 = (*sd);
param_37 = ((_e895 * 5f) - vec2(_e897));
let _e900 = noise_f((&param_37));
let _e904 = bv;
let _e905 = (_e904 + ((vec2<f32>(_e894, _e900) - vec2<f32>(0.5f, 0.5f)) * (0.22f * _e887)));
bv = _e905;
let _e907 = (*R);
let _e909 = (*R);
let _e1037 = local_2;
phi_5119_ = _e1037;
if (dot(_e905, _e905) < ((0.25f * _e907) * _e909)) {
let _e913 = bv[1u];
let _e915 = bv[0u];
let _e917 = atan2(_e913, (_e915 + 0.00001f));
let _e919 = (*sd);
let _e926 = (*sd);
let _e944 = (*R);
let _e948 = bv;
let _e951 = (*fine);
let _e953 = (((_e944 * (0.22f + (0.15f * (((abs(sin(((_e917 * 2.5f) + _e919))) * 0.45f) + (abs(sin(((_e917 * 6.5f) + sin(((_e917 * 2f) + _e926))))) * 0.15f)) + ((abs(sin(((_e917 * 14.5f) + (1.5f * sin((_e917 * 3f)))))) * 0.05f) * _e708))))) - length(_e948)) + (0.7f * _e951));
let _e954 = (*bleed);
let _e956 = pvPx;
let _e958 = (*bleed);
let _e960 = pvPx;
let _e963 = max(_e953, 0f);
let _e966 = (smoothstep(((-2f * _e954) - _e956), ((2f * _e958) + _e960), _e953) * (_e523 * (1f - _e729)));
let _e974 = local;
phi_5119_ = ((_e974 * (1f - (((0.45f * _e966) * smoothstep(-0.005f, 0.02f, _e953)) * smoothstep(0f, 0.1f, _e663)))) + (((mix(_e692, _e696, vec3<f32>(0.7f, 0.7f, 0.7f)) * _e966) * smoothstep(0.02f, 0.1f, _e663)) * ((0.35f * exp((_e963 * -200f))) + (0.16f * exp((_e963 * -40f))))));
}
let _e991 = phi_5119_;
phi_5118_ = _e991;
}
let _e993 = phi_5118_;
let _e995 = pvSoak;
pvSoak = (_e995 + (_e993 * _e666));
let _e997 = (*turn_1);
let _e999 = (*k_4);
param_38 = _e999;
param_39 = -(_e997);
let _e1000 = hueShift_f((&param_38), (&param_39));
let _e1001 = (*k_4);
param_40 = _e1001;
let _e1002 = (*turn_1);
param_41 = _e1002;
let _e1003 = hueShift_f((&param_40), (&param_41));
param_42 = mix(_e1000, _e1003, _e712);
param_43 = (_e666 * dot(_e993, vec3<f32>(0.5f, 0.5f, 0.5f)));
param_44 = 1f;
pvBody_f((&param_42), (&param_43), (&param_44));
let _e1007 = (*fine);
let _e1010 = max(((_e663 - _e1007) + 0.01f), 0f);
let _e1022 = pvHigh;
pvHigh = (_e1022 + (((min(_e666, 1.2f) * 0.75f) * (1f - exp(((-(_e1010) * _e1010) * 333.33334f)))) * (0.9f + (0.1f * _e708))));
return;
}
fn pvPools_f(p_4: ptr<function, vec2<f32>>) {
var q_1: vec2<f32>;
var ns_1: vec4<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var cx: vec4<f32>;
var cy: vec4<f32>;
var rs: vec4<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: vec4<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec4<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec4<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: vec4<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: vec4<f32>;
var at: vec2<f32>;
var m: vec4<f32>;
var param_103: vec2<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var param_119: f32;
var phi_5130_: vec2<f32>;
var phi_5131_: i32;
var phi_5138_: f32;
var phi_5139_: f32;
var phi_5140_: f32;
var phi_5132_: i32;
var phi_5133_: vec2<f32>;
var phi_5134_: vec2<f32>;
let _e492 = given.uRes[0u];
let _e495 = given.uRes[1u];
let _e496 = (_e492 < _e495);
if _e496 {
let _e498 = (*p_4)[1u];
let _e501 = (*p_4)[0u];
phi_5130_ = (vec2<f32>(-(_e498), _e501) * 1.4f);
} else {
let _e504 = (*p_4);
phi_5130_ = _e504;
}
let _e506 = phi_5130_;
q_1 = _e506;
if _e496 {
let _e507 = pvPx;
pvPx = (_e507 * 1.4f);
}
let _e511 = given.uTime;
param_45 = ((_e506 * 3.4f) + vec2((0.012f * _e511)));
let _e515 = noise_f((&param_45));
param_46 = (((_e506 * 3.1f) + vec2<f32>(50f, 50f)) - vec2((0.009f * _e511)));
let _e521 = noise_f((&param_46));
param_47 = 0.6f;
let _e522 = rot_f((&param_47));
param_48 = ((_e522 * _e506) * 64f);
let _e525 = noise_f((&param_48));
param_49 = ((_e506 * 4f) + vec2<f32>((_e511 * 0.03f), (_e511 * -0.02f)));
let _e532 = noise_f((&param_49));
let _e533 = vec4<f32>(_e515, _e521, _e525, _e532);
ns_1 = _e533;
param_50 = ((_e506 * 23f) + vec2<f32>(5f, 5f));
let _e536 = noise_f((&param_50));
let _e540 = ns_1[2u];
let _e543 = ((0.01f * (_e536 - 0.5f)) + (0.006f * (_e540 - 0.5f)));
let _e544 = (*p_4);
param_51 = ((_e544 * 2.3f) + vec2<f32>(5f, 5f));
let _e547 = noise_f((&param_51));
let _e550 = given.uOwn[4i];
let _e556 = given.uSpace;
let _e562 = (((0.05f * max(-(_e550), 0f)) + 0.0015f) + ((((0.008f + (0.02f * _e556)) * _e547) * _e547) * _e547));
let _e565 = given.uOwn[1i];
let _e566 = max(_e565, 0f);
let _e568 = max(-(_e565), 0f);
let _e571 = given.uOwn[2i];
let _e572 = max(_e571, 0f);
let _e574 = max(-(_e571), 0f);
let _e575 = vec4(_e566);
let _e579 = vec4(_e568);
rs = (mix(mix(vec4<f32>(0.5f, 0.38f, 0.25f, 0.14f), vec4<f32>(0.22f, 0.2f, 0.19f, 0.17f), _e575), vec4<f32>(0.52f, 0.38f, 0.26f, 0.13f), _e579) * (vec4((1f - (0.52f * _e572))) + (vec4<f32>(0.45f, 0.35f, -0.94f, -0.94f) * _e574)));
cy = (mix(mix(vec4<f32>(-0.15f, 0.15f, -0.27f, -0.2f), vec4<f32>(-0.02f, 0.03f, -0.01f, 0.02f), _e575), vec4<f32>(0f, -0.02f, 0.02f, 0f), _e579) + (vec4<f32>(0.02f, 0.1f, 0f, 0f) * _e574));
let _e596 = (1f - _e566);
cx = ((mix(mix(vec4<f32>(-0.46f, 0.14f, 0.05f, 0.56f), vec4<f32>(-0.63f, -0.2f, 0.22f, 0.62f), _e575), vec4<f32>(0f, 0.03f, -0.03f, 0.02f), _e579) + (vec4<f32>(0.1f, 0.26f, 0.2f, 0.3f) * _e574)) + (((vec4<f32>(0f, 0.1f, -0.3f, 0.1f) * _e572) * (1f - _e568)) * _e596));
let _e600 = cx[0u];
let _e602 = cy[0u];
param_52 = _e506;
param_53 = vec2<f32>(_e600, _e602);
let _e605 = rs[0u];
param_54 = _e605;
param_55 = 1.3f;
let _e608 = given.uKind[0i];
param_56 = _e608;
param_57 = 0.05f;
let _e610 = given.uDrone;
param_58 = _e610;
param_59 = _e562;
param_60 = _e543;
param_61 = _e533;
pvPool_f((&param_52), (&param_53), (&param_54), (&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60), (&param_61));
let _e612 = cx[1u];
let _e614 = cy[1u];
param_62 = _e506;
param_63 = vec2<f32>(_e612, _e614);
let _e617 = rs[1u];
param_64 = _e617;
param_65 = 4.1f;
let _e620 = given.uKind[1i];
param_66 = _e620;
param_67 = 0.06f;
let _e622 = given.uPad;
param_68 = _e622;
param_69 = _e562;
param_70 = _e543;
param_71 = _e533;
pvPool_f((&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
let _e624 = cx[2u];
let _e626 = cy[2u];
param_72 = _e506;
param_73 = vec2<f32>(_e624, _e626);
let _e629 = rs[2u];
param_74 = _e629;
param_75 = 0.4f;
let _e632 = given.uKind[2i];
param_76 = _e632;
param_77 = 0.05f;
let _e634 = given.uTexture;
param_78 = _e634;
param_79 = _e562;
param_80 = _e543;
param_81 = _e533;
pvPool_f((&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81));
let _e636 = cx[3u];
let _e638 = cy[3u];
param_82 = _e506;
param_83 = vec2<f32>(_e636, _e638);
let _e641 = rs[3u];
param_84 = _e641;
param_85 = 3.6f;
let _e644 = given.uKind[3i];
param_86 = _e644;
param_87 = 0.05f;
let _e646 = given.uPhrase;
param_88 = _e646;
param_89 = _e562;
param_90 = _e543;
param_91 = _e533;
pvPool_f((&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91));
if (_e572 > 0f) {
let _e648 = (_e506 * vec2<f32>(3.7037036f, 4f));
phi_5131_ = 0i;
loop {
let _e651 = phi_5131_;
if (_e651 < 4i) {
let _e661 = (floor((_e648 + vec2<f32>(99.5f, 99.5f))) + vec2<f32>(f32((_e651 & 1i)), f32((_e651 >> u32(1i)))));
param_92 = _e661;
let _e662 = hash21_f((&param_92));
let _e664 = fract((_e662 * 53.7f));
let _e666 = fract((_e662 * 171.3f));
let _e676 = i32((_e662 * 3.99f));
if (_e676 == 0i) {
phi_5140_ = _e610;
} else {
if (_e676 == 1i) {
phi_5139_ = _e622;
} else {
if (_e676 == 2i) {
phi_5138_ = _e634;
} else {
phi_5138_ = _e646;
}
let _e686 = phi_5138_;
phi_5139_ = _e686;
}
let _e688 = phi_5139_;
phi_5140_ = _e688;
}
let _e690 = phi_5140_;
param_93 = _e506;
param_94 = (((_e661 + vec2<f32>(-99.5f, -99.5f)) + ((vec2<f32>(_e664, _e666) - vec2<f32>(0.5f, 0.5f)) * (0.5f * _e596))) * vec2<f32>(0.27f, 0.25f));
param_95 = (_e572 * (0.045f + (0.06f * _e664)));
param_96 = (2f + (9f * _e666));
let _e694 = given.uKind[_e676];
param_97 = _e694;
param_98 = 0.05f;
param_99 = (0.75f * _e690);
param_100 = _e562;
param_101 = _e543;
param_102 = _e533;
pvPool_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
continue;
} else {
break;
}
continuing {
phi_5131_ = (_e651 + 1i);
}
}
}
let _e697 = q_1[0u];
let _e701 = q_1[1u];
let _e708 = (vec2<f32>(((_e697 * 0.58823526f) + 0.5f), (0.5f - (_e701 * 0.95f))) + ((_e533.xy - vec2<f32>(0.5f, 0.5f)) * 0.13f));
at = _e708;
param_103 = _e708;
let _e709 = piece_f((&param_103));
let _e711 = at[0u];
let _e714 = at[0u];
let _e717 = ((_e709 * smoothstep(0f, 0.12f, _e711)) * (1f - smoothstep(0.88f, 1f, _e714)));
m = _e717;
let _e718 = _e717.xyz;
let _e720 = m[3u];
param_104 = (_e718 / vec3(max(_e720, 0.02f)));
let _e724 = pvInk_f((&param_104));
let _e725 = m[3u];
let _e728 = pvFilm;
let _e731 = given.uEnergy;
let _e736 = ns_1[1u];
let _e738 = ns_1[1u];
let _e741 = ns_1[2u];
let _e745 = pvSoak;
pvSoak = (_e745 + ((((_e724 * clamp(_e725, 0f, 1f)) * _e728) * (0.1f + (0.8f * _e731))) * ((0.15f + ((0.75f * _e736) * _e738)) + (0.3f * _e741))));
let _e747 = m[3u];
let _e751 = m[3u];
let _e753 = pvFilm;
let _e758 = ns_1[1u];
param_105 = (_e718 / vec3(max(_e747, 0.02f)));
param_106 = (((clamp(_e751, 0f, 1f) * _e753) * (0.1f + (0.5f * _e731))) * _e758);
pvFilmOf_f((&param_105), (&param_106));
phi_5132_ = 0i;
loop {
let _e761 = phi_5132_;
if (_e761 < 3i) {
let _e763 = f32(_e761);
if (_e761 == 0i) {
phi_5134_ = vec2<f32>(0.64f, 0.19f);
} else {
if (_e761 == 1i) {
let _e768 = given.uOwn[6i];
phi_5133_ = vec2<f32>(-0.22f, (0.33f - (0.27f * max(_e768, 0f))));
} else {
let _e775 = given.uOwn[6i];
phi_5133_ = vec2<f32>(0.36f, (-0.36f + (0.26f * max(_e775, 0f))));
}
let _e781 = phi_5133_;
phi_5134_ = _e781;
}
let _e783 = phi_5134_;
let _e787 = (length((_e506 - _e783)) + (1.5f * _e543));
if (_e787 > 0.3f) {
continue;
}
let _e790 = given.uLoop;
let _e800 = given.uKind[4i];
pvTint = _e800;
param_107 = (_e506 * 60f);
let _e805 = noise_f((&param_107));
param_108 = _e800;
let _e809 = pvInk_f((&param_108));
param_109 = (((0.013f + (0.006f * _e763)) - _e787) - (0.012f * (_e805 - 0.5f)));
param_110 = 0.001f;
param_111 = 0.2f;
param_112 = 0.5f;
param_113 = _e809;
param_114 = 0.6f;
pvStain_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
let _e812 = given.uHits;
param_115 = ((_e506 * 7f) + vec2(_e763));
let _e819 = noise_f((&param_115));
let _e822 = (((_e787 - 0.115f) - (0.07f * (1f - _e812))) + (0.05f * (_e819 - 0.5f)));
param_116 = _e800;
let _e823 = pvInk_f((&param_116));
let _e825 = clamp((smoothstep(0.6f, 0.88f, (0.5f + (0.5f * cos((6.2831855f * (_e790 - (_e763 * 0.33333334f))))))) * _e812), 0f, 1f);
let _e830 = exp(((-(_e822) * _e822) * 8333.334f));
let _e833 = (1f - smoothstep(-0.004f, 0.004f, _e822));
let _e842 = pvSoak;
pvSoak = (_e842 + ((_e823 * _e825) * ((1.1f * _e830) + (_e833 * (0.24f + (0.4f * exp((min(_e822, 0f) * 33.333336f))))))));
param_117 = _e800;
param_118 = (_e825 * ((1.3f * _e830) + (0.35f * _e833)));
param_119 = 1f;
pvBody_f((&param_117), (&param_118), (&param_119));
continue;
} else {
break;
}
continuing {
phi_5132_ = (_e761 + 1i);
}
}
return;
}
fn pvMax_f(a_3: ptr<function, f32>, b_1: ptr<function, f32>, k_5: ptr<function, f32>) -> f32 {
var param_120: f32;
var param_121: f32;
var param_122: f32;
let _e413 = (*a_3);
let _e415 = (*b_1);
param_120 = -(_e413);
param_121 = -(_e415);
let _e417 = (*k_5);
param_122 = _e417;
let _e418 = smin_f((&param_120), (&param_121), (&param_122));
return -(_e418);
}
fn pvVeils_f(p_5: ptr<function, vec2<f32>>) {
var q_2: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: f32;
var streak: array<f32, 3>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var m_1: vec4<f32>;
var param_159: vec2<f32>;
var param_160: vec3<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: f32;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var phi_4923_: f32;
var phi_4930_: f32;
var phi_4928_: f32;
var phi_4927_: f32;
var phi_4952_: f32;
var phi_4948_: f32;
var phi_4931_: f32;
var phi_949_: bool;
var phi_4935_: f32;
var phi_4934_: i32;
var phi_4953_: f32;
var phi_4954_: f32;
var phi_4955_: f32;
var phi_4956_: f32;
var phi_4965_: vec3<f32>;
var phi_4966_: vec3<f32>;
var phi_4967_: vec3<f32>;
var phi_4974_: f32;
var phi_4975_: f32;
var phi_4976_: f32;
var phi_4977_: f32;
var phi_5000_: f32;
var phi_4999_: f32;
var phi_5003_: f32;
var phi_5002_: f32;
var phi_1560_: bool;
var phi_5049_: f32;
var phi_5046_: i32;
var phi_5047_: f32;
var phi_5053_: vec3<f32>;
var phi_5083_: f32;
var local_4: f32;
var local_5: f32;
var phi_4941_: i32;
var local_6: f32;
var local_7: f32;
let _e463 = given.uTime;
let _e464 = (_e463 * 0.02f);
let _e467 = given.uOwn[3i];
let _e470 = max(-(_e467), 0f);
let _e471 = (1f - max(_e467, 0f));
let _e473 = (_e471 + (1.6f * _e470));
let _e474 = (*p_5);
let _e478 = (*p_5);
let _e480 = vec2(_e464);
param_123 = ((_e478 * 4f) + _e480);
let _e482 = noise_f((&param_123));
let _e483 = (*p_5);
param_124 = (((_e483 * 4f) + vec2<f32>(19f, 19f)) - _e480);
let _e487 = noise_f((&param_124));
let _e495 = (*p_5);
param_125 = (_e495 * 21f);
let _e497 = noise_f((&param_125));
let _e501 = ((_e474 + ((vec2<f32>(_e482, _e487) - vec2<f32>(0.5f, 0.5f)) * ((0.02f * _e471) + (0.09f * _e470)))) + vec2((((0.006f * _e471) + (0.035f * _e470)) * (_e497 - 0.5f))));
q_2 = _e501;
let _e502 = (*p_5);
param_126 = (_e502 * vec2<f32>(150f, 34f));
let _e504 = noise_f((&param_126));
let _e505 = (*p_5);
param_127 = (_e505 * vec2<f32>(34f, 150f));
let _e507 = noise_f((&param_127));
let _e511 = q_2[1u];
let _e513 = max((0.8f - _e511), 0.02f);
let _e514 = pow(_e513, 0.66f);
let _e515 = pvTall;
let _e520 = given.uOwn[1i];
let _e521 = max(_e520, 0f);
let _e523 = max(-(_e520), 0f);
let _e525 = pvTall;
let _e527 = mix((_e514 * min(_e515, 1f)), (1.75f * _e525), _e521);
let _e529 = q_2[0u];
let _e530 = pvTall;
let _e534 = (((_e529 / _e530) + mix(0.62f, 0.8f, _e521)) / mix(_e514, 1.75f, _e521));
phi_4930_ = _e513;
phi_4928_ = _e527;
phi_4927_ = _e534;
if (_e523 > 0f) {
let _e537 = length((_e501 - vec2<f32>(0f, 0.06f)));
if (_e537 > 0.0001f) {
let _e539 = q_2[0u];
let _e540 = q_2[1u];
phi_4923_ = atan2(_e539, (0.06f - _e540));
} else {
phi_4923_ = 0f;
}
let _e544 = phi_4923_;
phi_4930_ = mix(_e513, ((2.3f * _e537) + 0.02f), _e523);
phi_4928_ = mix(_e527, (4.8f * _e537), _e523);
phi_4927_ = mix(_e534, ((0.42f + (_e544 * 0.205f)) + (0.02f * sin((_e537 * 5f)))), _e523);
}
let _e558 = phi_4930_;
let _e560 = phi_4928_;
let _e562 = phi_4927_;
let _e565 = given.uOwn[2i];
let _e566 = max(_e565, 0f);
let _e568 = max(-(_e565), 0f);
let _e569 = (_e566 > 0f);
phi_4952_ = 0f;
phi_4948_ = _e560;
phi_4931_ = _e562;
if _e569 {
let _e570 = mix(3f, 1.22f, _e566);
let _e572 = (1f + (2.4f * _e566));
let _e574 = ((_e562 * _e572) + 0.17f);
let _e577 = floor((_e574 / _e570));
phi_4952_ = _e577;
phi_4948_ = (_e560 / _e572);
phi_4931_ = (_e574 - ((_e577 * _e570) + 0.17f));
}
let _e582 = phi_4952_;
let _e584 = phi_4948_;
let _e586 = phi_4931_;
let _e600 = (_e586 + (_e473 * ((0.018f * sin(((_e558 * 5f) + (_e586 * 6f)))) + (0.01f * sin((((_e558 * 9f) - (_e586 * 11f)) + 2f))))));
if ((_e600 > 1.22f) || (_e600 < -0.36f)) {
return;
}
let _e606 = given.uOwn[6i];
let _e607 = (_e606 > 0f);
phi_949_ = _e607;
if _e607 {
let _e608 = q_2[1u];
phi_949_ = (_e608 > 0.79f);
}
let _e611 = phi_949_;
if _e611 {
return;
}
let _e612 = (*p_5);
param_128 = ((_e612 * 2.3f) + vec2<f32>(5f, 5f));
let _e615 = noise_f((&param_128));
let _e617 = given.uSpace;
let _e623 = (0.0008f + ((((0.006f + (0.016f * _e617)) * _e615) * _e615) * _e615));
let _e627 = ((_e558 * 1.8f) - (_e463 * 0.03f));
param_129 = vec2<f32>((_e600 * 55f), _e627);
let _e629 = noise_f((&param_129));
param_130 = vec2<f32>(((_e600 * 80f) + 40f), _e627);
let _e633 = noise_f((&param_130));
let _e634 = (_e558 * 5.5f);
let _e638 = (_e558 * 12f);
let _e641 = sin(vec4<f32>((_e634 + _e464), ((_e634 + 1.57f) - _e464), _e638, (_e638 + 1.57f)));
let _e642 = (_e600 * 7.5f);
let _e644 = (_e600 * 16f);
param_131 = clamp((_e600 + 0.15f), 0f, 1f);
let _e650 = band_f((&param_131));
param_132 = vec2<f32>((_e600 * 13f), ((_e558 * 1.1f) - _e464));
let _e655 = noise_f((&param_132));
param_133 = vec2<f32>(((_e600 * 15f) + 9f), ((_e558 * 0.9f) - _e464));
let _e661 = noise_f((&param_133));
param_134 = vec2<f32>(((_e600 * 11f) + 30f), ((_e558 * 1.3f) - _e464));
let _e667 = noise_f((&param_134));
streak = array<f32, 3>(_e655, _e661, _e667);
phi_4935_ = -1f;
phi_4934_ = 0i;
loop {
let _e670 = phi_4935_;
let _e672 = phi_4934_;
local_4 = _e670;
local_5 = _e670;
if (_e672 < 6i) {
let _e674 = f32(_e672);
let _e678 = (((_e674 * 7.31f) + 1.7f) + (_e582 * 3.7f));
let _e679 = (_e672 == 0i);
if _e679 {
let _e681 = given.uDrone;
phi_4956_ = _e681;
} else {
if (_e672 == 1i) {
let _e684 = given.uPad;
phi_4955_ = _e684;
} else {
if (_e672 == 2i) {
let _e687 = given.uTexture;
phi_4954_ = _e687;
} else {
if (_e672 == 3i) {
let _e690 = given.uPhrase;
phi_4953_ = _e690;
} else {
let _e692 = given.uLevel;
phi_4953_ = (0.5f * _e692);
}
let _e695 = phi_4953_;
phi_4954_ = _e695;
}
let _e697 = phi_4954_;
phi_4955_ = _e697;
}
let _e699 = phi_4955_;
phi_4956_ = _e699;
}
let _e701 = phi_4956_;
if (_e569 && (_e582 != 0f)) {
param_135 = vec2<f32>(_e674, (_e582 + 0.5f));
let _e706 = hash21_f((&param_135));
let _e711 = given.uKind[i32((_e706 * 4.99f))];
phi_4967_ = _e711;
} else {
if (_e672 < 4i) {
let _e715 = given.uKind[_e672];
phi_4966_ = _e715;
} else {
if (_e672 == 4i) {
phi_4965_ = vec3<f32>(0.8f, 0.5f, 0.26f);
} else {
let _e719 = given.uKind[4i];
phi_4965_ = _e719;
}
let _e721 = phi_4965_;
phi_4966_ = _e721;
}
let _e723 = phi_4966_;
phi_4967_ = _e723;
}
let _e725 = phi_4967_;
let _e727 = table_0[_e672];
let _e729 = table_1[_e672];
let _e733 = table_2[_e672];
let _e738 = given.uOwn[7i];
let _e739 = max(_e738, 0f);
param_136 = vec2<f32>(_e674, _e582);
let _e746 = hash21_f((&param_136));
if _e679 {
phi_4977_ = 0f;
} else {
if (_e672 == 1i) {
phi_4976_ = 2f;
} else {
if (_e672 == 2i) {
phi_4975_ = 4f;
} else {
if (_e672 == 3i) {
phi_4974_ = 1f;
} else {
phi_4974_ = select(5f, 3f, (_e672 == 4i));
}
let _e757 = phi_4974_;
phi_4975_ = _e757;
}
let _e759 = phi_4975_;
phi_4976_ = _e759;
}
let _e761 = phi_4976_;
phi_4977_ = _e761;
}
let _e763 = phi_4977_;
let _e764 = (0.205f * _e763);
let _e766 = (_e521 * _e521);
let _e772 = (0.185f * _e763);
let _e774 = (_e523 * _e523);
let _e787 = (_e566 * 0.3f);
param_137 = vec2<f32>((_e674 + 9f), _e582);
let _e790 = hash21_f((&param_137));
let _e793 = (mix(mix(_e727, (-0.16f + _e764), _e766), (-0.14f + _e772), _e774) + (_e787 * (_e790 - 0.5f)));
param_138 = vec2<f32>((_e674 + 5f), _e582);
let _e796 = hash21_f((&param_138));
let _e799 = (mix(mix((_e729 + (0.06f * _e701)), ((0.08f + _e764) + (0.05f * _e701)), _e766), ((0.06f + _e772) + (0.03f * _e701)), _e774) + (_e787 * (_e796 - 0.5f)));
let _e800 = (_e672 == 3i);
phi_5000_ = _e799;
phi_4999_ = _e793;
if _e800 {
phi_5000_ = (_e799 + ((0.55f * _e568) * _e521));
phi_4999_ = (_e793 + ((0.16f * _e568) * _e521));
}
let _e808 = phi_5000_;
let _e810 = phi_4999_;
phi_5003_ = _e810;
phi_5002_ = _e808;
if _e679 {
phi_5003_ = (_e810 - ((0.1f * _e568) * _e521));
phi_5002_ = (_e808 + ((0.16f * _e568) * _e521));
}
let _e818 = phi_5003_;
let _e820 = phi_5002_;
let _e822 = select(_e568, 0f, (_e679 || _e800));
let _e829 = (1f - _e523);
let _e830 = (((max((0.3f * (_e820 - _e818)), 0f) * _e566) * (1f - _e521)) * _e829);
if (_e822 >= 1f) {
phi_5083_ = _e670;
continue;
}
let _e835 = (_e818 + (_e830 - (select(0f, 0.04f, _e800) * _e568)));
let _e838 = (_e820 - (_e830 - (0.1f * _e568)));
let _e841 = (fract((vec4<f32>(0.731f, 0.417f, 0.913f, 0.279f) * _e678)) - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f));
param_139 = (((_e600 - _e835) - (_e473 * dot(_e641, (_e841 * vec4<f32>(0.07f, 0.07f, 0.04f, 0.04f))))) * _e584);
param_140 = (((_e838 + (_e473 * dot(_e641, (_e841.yxwz * vec4<f32>(0.08f, -0.08f, 0.04f, -0.04f))))) - _e600) * _e584);
param_141 = 0.05f;
let _e855 = smin_f((&param_139), (&param_140), (&param_141));
if (_e855 < -0.12f) {
phi_5083_ = _e670;
continue;
}
let _e868 = ((mix(((_e733 + (0.08f * _e701)) + (((-0.22f * _e739) + (0.38f * min(_e738, 0f))) + ((_e566 * 0.34f) * (_e746 - 0.5f)))), ((1.14f + (0.12f * _e701)) + (0.1f * sin((_e763 * 2.2f)))), _e774) - (((0.42f * (1f - (0.8f * _e521))) * _e829) * max(_e600, 0f))) + (_e473 * dot(sin(vec4<f32>(_e642, (_e642 + 1.57f), _e644, (_e644 + 1.57f))), (_e841.zwxy * vec4<f32>(0.2f, 0.2f, 0.12f, 0.12f)))));
let _e871 = (1f - smoothstep(0f, 0.3f, (_e838 - _e600)));
let _e874 = (_e868 - ((0.26f * _e871) * _e871));
param_142 = _e855;
param_143 = (_e874 - _e558);
param_144 = 0.2f;
let _e876 = smin_f((&param_142), (&param_143), (&param_144));
let _e878 = (_e558 > (_e874 - 0.15f));
phi_1560_ = _e878;
if _e878 {
phi_1560_ = (_e558 < ((_e874 + 0.56f) + (0.8f * _e739)));
}
let _e884 = phi_1560_;
phi_5047_ = _e876;
if _e884 {
phi_5049_ = _e876;
phi_5046_ = 0i;
loop {
let _e890 = phi_5049_;
let _e892 = phi_5046_;
local_7 = _e890;
if (_e892 <= 1i) {
let _e895 = (floor((((_e600 * 10f) + _e678) - 0.5f)) + f32(_e892));
param_145 = vec2<f32>(_e895, _e678);
let _e897 = hash21_f((&param_145));
let _e899 = fract((_e897 * 37.7f));
let _e904 = ((((_e895 + 0.35f) + (0.3f * _e899)) - _e678) * 0.1f);
let _e906 = (_e838 - _e904);
let _e908 = smoothstep(0.06f, 0.12f, min((_e904 - _e835), _e906));
let _e910 = (1f - smoothstep(0f, 0.3f, _e906));
let _e936 = (_e558 - ((_e868 - ((0.26f * _e910) * _e910)) + ((((((0.02f + (0.34f * mix(((_e899 * _e899) * _e899), _e899, _e739))) * (0.75f + (0.6f * _e650))) * (1f + (1.2f * _e739))) * (1f - (0.95f * max(-(_e738), 0f)))) * _e908) * _e908)));
param_146 = _e890;
param_147 = (((((0.008f + ((0.028f * _e897) * _e897)) * (0.8f + (0.4f * (1f - smoothstep(0f, 0.1f, abs(_e936)))))) * _e908) - (0.08f * (1f - _e908))) - length(vec2<f32>(((_e600 - _e904) * _e584), max(_e936, 0f))));
param_148 = (0.03f + (0.02f * _e899));
let _e955 = pvMax_f((&param_146), (&param_147), (&param_148));
local_6 = _e955;
continue;
} else {
break;
}
continuing {
let _e1239 = local_6;
phi_5049_ = _e1239;
phi_5046_ = (_e892 + 1i);
}
}
let _e1243 = local_7;
phi_5047_ = _e1243;
}
let _e958 = phi_5047_;
let _e965 = (_e958 + (((0.0025f + (0.3f * _e623)) * (1f + (3f * _e470))) * ((_e504 + _e507) - 1f)));
if (_e965 < -0.07f) {
phi_5083_ = _e670;
continue;
}
let _e975 = streak[(_e672 - (i32(floor((f32(_e672) / f32(3i)))) * 3i))];
if (_e672 == 4i) {
let _e987 = given.uKind[1i];
let _e990 = given.uKind[2i];
phi_5053_ = mix(_e987, _e990, vec3<f32>(0.5f, 0.5f, 0.5f));
} else {
phi_5053_ = _e725;
}
let _e993 = phi_5053_;
pvTint = _e993;
param_149 = _e725;
let _e994 = pvInk_f((&param_149));
param_150 = _e965;
param_151 = _e623;
param_152 = ((0.14f + ((0.34f * _e975) * _e975)) + (0.14f * mix(_e629, _e633, fract((_e678 * 1.37f)))));
param_153 = 0.42f;
param_154 = _e994;
param_155 = ((0.58f + _e701) * (1f - _e822));
pvStain_f((&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155));
phi_5083_ = max(_e670, _e965);
continue;
} else {
break;
}
continuing {
let _e1000 = phi_5083_;
phi_4935_ = _e1000;
phi_4934_ = (_e672 + 1i);
}
}
let _e1003 = local_4;
let _e1004 = (_e1003 - 0.01f);
let _e1013 = given.uOwn[4i];
let _e1017 = ((exp(((_e1004 * -285.71426f) * (_e1004 * 285.71426f))) * smoothstep(0.75f, 1f, _e558)) * (1f - max(-(_e1013), 0f)));
if (_e1017 > 0.01f) {
let _e1020 = given.uKeys;
param_156 = vec2<f32>(((_e600 * 6f) - (_e463 * 0.04f)), ((_e558 * 4f) - (_e463 * 0.06f)));
let _e1030 = noise_f((&param_156));
let _e1036 = pvWet;
pvWet = (_e1036 + ((_e1017 * smoothstep((0.5f - (0.3f * _e1020)), 0.8f, _e1030)) * (0.4f + (0.6f * _e1020))));
}
param_157 = vec2<f32>((_e600 * 85f), ((_e558 * 3.5f) - (_e463 * 0.08f)));
let _e1043 = noise_f((&param_157));
param_158 = vec2<f32>(((_e600 * 9f) + _e464), ((_e558 * 1.7f) - (_e463 * 0.04f)));
let _e1050 = noise_f((&param_158));
let _e1051 = (_e1043 * _e1050);
let _e1053 = local_5;
pvFilm = smoothstep(0f, 0.04f, _e1053);
pvGlint = smoothstep(0.2f, 0.6f, _e1051);
let _e1056 = pvFilm;
let _e1060 = pvWet;
pvWet = (_e1060 + ((0.32f * _e1056) * smoothstep(0.38f, 0.75f, _e1051)));
let _e1065 = (_e629 - 0.5f);
let _e1067 = ((_e558 + (0.22f * (_e633 - 0.5f))) + (0.06f * _e1065));
param_159 = vec2<f32>(((_e1067 - 0.3f) * 0.952381f), (0.05f + (0.9f * clamp((((_e600 + (0.02f * _e1065)) + 0.14f) * 1.3333334f), 0f, 1f))));
let _e1078 = piece_f((&param_159));
m_1 = _e1078;
let _e1081 = m_1[3u];
let _e1084 = (_e1078.xyz / vec3(max(_e1081, 0.02f)));
let _e1085 = m_1[3u];
let _e1087 = given.uEnergy;
pvOpen = vec4<f32>(_e1084.x, _e1084.y, _e1084.z, ((clamp((_e1085 * (0.5f + (0.5f * _e1087))), 0f, 1f) * (0.15f + (0.8f * _e629))) * smoothstep(0.3f, 0.5f, _e1067)));
phi_4941_ = 0i;
loop {
let _e1102 = phi_4941_;
if (_e1102 < 3i) {
let _e1104 = f32(_e1102);
let _e1111 = given.uOwn[7i];
let _e1115 = ((1.16f - (0.1f * _e1104)) - (0.36f * max(-(_e1111), 0f)));
let _e1117 = given.uLoop;
let _e1131 = (((_e600 - (0.44f + (0.2f * _e1104))) - (0.006f * sin(((_e558 * 17f) + _e1104)))) * _e584);
if (abs(_e1131) > 0.17f) {
continue;
}
let _e1145 = given.uKind[4i];
pvTint = _e1145;
param_160 = _e1145;
let _e1146 = pvInk_f((&param_160));
param_161 = ((0.004f + (0.004f * smoothstep((_e1115 - 0.08f), _e1115, _e558))) - length(vec2<f32>(_e1131, max((_e558 - _e1115), 0f))));
param_162 = 0.001f;
param_163 = 0.25f;
param_164 = 0.3f;
param_165 = _e1146;
param_166 = 0.5f;
pvStain_f((&param_161), (&param_162), (&param_163), (&param_164), (&param_165), (&param_166));
let _e1149 = given.uHits;
let _e1152 = mix(0.8f, (_e1115 + 0.04f), (1f - (_e1149 * _e1149)));
let _e1153 = (_e558 - _e1152);
let _e1155 = vec2<f32>(_e1131, max(_e1153, 0f));
let _e1161 = clamp((smoothstep(0.6f, 0.88f, (0.5f + (0.5f * cos((6.2831855f * (_e1117 - (_e1104 * 0.33333334f))))))) * _e1149), 0f, 1f);
let _e1165 = (_e1161 * smoothstep(-0.002f, 0.002f, ((0.011f + (0.011f * smoothstep((_e1152 - 0.16f), _e1152, _e558))) - length(_e1155))));
let _e1166 = dot(_e1155, _e1155);
let _e1173 = ((_e1161 * exp((_e1166 * -166.66667f))) * (0.4f + (0.6f * _e629)));
let _e1174 = pvOpen;
pvOpen = mix(_e1174, vec4<f32>(_e1145.x, _e1145.y, _e1145.z, 1f), vec4(max(_e1165, (0.7f * _e1173))));
param_167 = _e1145;
let _e1183 = pvInk_f((&param_167));
let _e1184 = (1.3f * _e1165);
let _e1188 = pvSoak;
pvSoak = (_e1188 + (_e1183 * (_e1184 + (0.55f * _e1173))));
param_168 = _e1145;
param_169 = (_e1184 + (0.4f * _e1173));
param_170 = 1f;
pvBody_f((&param_168), (&param_169), (&param_170));
let _e1193 = pvHigh;
pvHigh = (_e1193 + (0.6f * _e1165));
let _e1206 = pvWet;
pvWet = (_e1206 + ((1.5f * _e1165) * (1f - smoothstep(0.001f, 0.007f, length(vec2<f32>((_e1131 + 0.006f), max((abs((_e1153 + 0.03f)) - 0.03f), 0f)))))));
let _e1208 = pvFilm;
pvFilm = max(_e1208, _e1165);
continue;
} else {
break;
}
continuing {
phi_4941_ = (_e1102 + 1i);
}
}
return;
}
fn pvCloth_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var t: vec2<f32>;
var f_1: vec2<f32>;
let _e412 = (*p_6);
param_171 = (_e412 * vec2<f32>(8f, 210f));
let _e414 = noise_f((&param_171));
let _e415 = (*p_6);
param_172 = ((_e415 * vec2<f32>(210f, 8f)) + vec2<f32>(3f, 3f));
let _e418 = noise_f((&param_172));
let _e419 = (*p_6);
let _e423 = ((_e419 * 150f) + (vec2<f32>(_e414, _e418) * 0.35f));
t = _e423;
f_1 = sin((_e423 * 3.1415927f));
let _e427 = t[0u];
let _e430 = t[1u];
let _e437 = pvPx;
let _e440 = (1f - smoothstep(0.3f, 0.75f, (150f * _e437)));
let _e442 = f_1[1u];
let _e443 = f_1[1u];
let _e446 = f_1[0u];
let _e447 = f_1[0u];
let _e450 = mix(0.5f, mix((_e442 * _e443), (_e446 * _e447), (0.5f + (0.5f * cos((3.1415927f * (floor(_e427) + floor(_e430))))))), _e440);
let _e454 = (((_e414 * _e414) + (_e418 * _e418)) - 0.6f);
return vec2<f32>(((((_e450 - 0.5f) * 0.05f) * ((0.4f + _e414) + _e418)) + ((_e454 * 0.034f) * _e440)), (((_e450 * 0.6f) + 0.2f) + (_e454 * 0.35f)));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_173: vec2<f32>;
var cl: vec2<f32>;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec3<f32>;
var nn: vec3<f32>;
var phi_5161_: f32;
var phi_5150_: f32;
var phi_5144_: f32;
var phi_5145_: vec3<f32>;
var phi_5152_: vec3<f32>;
var phi_5153_: f32;
var phi_5162_: vec3<f32>;
let _e419 = given.uRes[1u];
pvPx = (1f / _e419);
let _e423 = given.uRes[0u];
pvTall = clamp((((0.5f * _e423) / _e419) * 1.1235955f), 0.4f, 1.2f);
pvHalo = vec3<f32>(0.01f, 0.03f, 0.075f);
pvSoak = vec3<f32>(0f, 0f, 0f);
pvWet = 0f;
pvFilm = 0f;
pvGlint = 0f;
pvOpen = vec4<f32>(0f, 0f, 0f, 0f);
pvOver = vec3<f32>(0f, 0f, 0f);
pvLay = 0f;
pvHigh = 0f;
pvTint = vec3<f32>(0f, 0f, 0f);
let _e429 = (*p_7)[0u];
let _e430 = dpdx(_e429);
let _e431 = (*p_7)[0u];
let _e432 = dpdy(_e431);
let _e437 = (*p_7)[1u];
let _e438 = dpdx(_e437);
let _e439 = (*p_7)[1u];
let _e440 = dpdy(_e439);
let _e447 = given.uOwn[6i];
phi_5161_ = 0f;
if (_e447 > 0f) {
let _e450 = (*p_7)[1u];
let _e454 = max((1f - ((1.25f * _e447) * (_e450 + 0.08f))), 0.22f);
let _e458 = (*p_7);
let _e459 = (*p_7)[0u];
let _e460 = (*p_7)[1u];
(*p_7) = mix(_e458, (vec2<f32>(_e459, (_e460 * 1.15f)) / vec2(_e454)), vec2(min((4f * _e447), 1f)));
let _e470 = pvPx;
pvPx = (_e470 * (1f / _e454));
phi_5161_ = (_e447 * (1f - smoothstep(0.4f, 1.2f, _e454)));
}
let _e473 = phi_5161_;
phi_5150_ = 1f;
if (_e447 < 0f) {
let _e476 = (*p_7)[0u];
let _e478 = (*p_7)[1u];
param_173 = vec2<f32>((_e476 * 2.4f), ((_e478 * 0.5f) + 4f));
let _e482 = noise_f((&param_173));
let _e485 = given.uTime;
let _e487 = (*p_7)[1u];
let _e493 = (*p_7)[0u];
let _e496 = ((_e493 * 15f) + (9f * ((0.9f * _e482) + (0.06f * sin(((_e485 * 0.09f) + (_e487 * 2f)))))));
let _e497 = (*p_7)[0u];
let _e508 = (sin(_e496) + (0.3f * sin(((2f * _e496) + 1f))));
let _e509 = (-(_e447) * (0.55f + (0.45f * sin(((_e497 * 3.1f) + 1f)))));
let _e524 = (*p_7);
(*p_7) = (_e524 + (vec2<f32>((0.034f * cos(_e496)), (0.012f * _e508)) * _e509));
phi_5150_ = ((1f + (_e509 * ((0.24f * _e508) - 0.12f))) - ((_e447 * -0.14f) * (1f - smoothstep(-1.2f, 0.4f, _e508))));
}
let _e527 = phi_5150_;
let _e528 = (*p_7);
param_174 = _e528;
let _e529 = pvCloth_f((&param_174));
cl = _e529;
let _e531 = given.uVar;
let _e532 = (_e531 < 0.5f);
if _e532 {
let _e533 = (*p_7);
param_175 = _e533;
pvVeils_f((&param_175));
} else {
let _e534 = (*p_7);
param_176 = _e534;
pvPools_f((&param_176));
}
let _e535 = (*p_7);
let _e538 = given.uCue;
let _e541 = (dot(_e535, vec2<f32>(0.86f, -0.5f)) - mix(-0.45f, 0.85f, (1f - _e538)));
let _e546 = (_e538 * exp(((-(_e541) * _e541) * 40f)));
let _e548 = cl[0u];
let _e551 = (*p_7);
let _e559 = (((vec3<f32>(0.965f, 0.928f, 0.85f) * (1f + _e548)) * (1.02f - (0.12f * length((_e551 - vec2<f32>(-0.3f, 0.25f)))))) * (1f - (0.09f * _e546)));
let _e562 = given.uOwn[5i];
phi_5144_ = 1f;
if (_e562 < 0f) {
let _e564 = pvSoak;
let _e569 = max((1f - exp((-0.75f * dot(_e564, vec3<f32>(0.4f, 0.4f, 0.4f))))), 0f);
let _e570 = pvLay;
let _e575 = given.uOwn[0i];
let _e577 = mix(_e569, max(_e569, (0.8f * _e570)), abs(_e575));
param_177 = 0.35f;
let _e578 = rot_f((&param_177));
let _e579 = (*p_7);
let _e581 = ((_e578 * _e579) * vec2<f32>(52.63158f, 52.63158f));
let _e582 = floor(_e581);
param_178 = _e582;
let _e583 = hash21_f((&param_178));
let _e588 = ((0.62f * sqrt(_e577)) * (0.8f + (0.4f * _e583)));
let _e597 = pvPx;
let _e600 = min((_e597 * 78.94737f), 0.5f);
let _e608 = -(_e562);
let _e609 = mix(1f, ((1f - smoothstep((_e588 - _e600), (_e588 + _e600), length((((_e581 - _e582) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e583, fract((_e583 * 41f))) - vec2<f32>(0.5f, 0.5f)) * 0.2f))))) * smoothstep(0.03f, 0.08f, _e577)), _e608);
let _e612 = pvSoak;
pvSoak = (_e612 * mix(1f, (1.7f * _e609), _e608));
phi_5144_ = _e609;
}
let _e615 = phi_5144_;
let _e617 = given.uTone;
let _e621 = pvOpen;
param_179 = _e621.xyz;
let _e623 = pvInk_f((&param_179));
let _e627 = pvOpen[3u];
let _e629 = mix((vec3<f32>(1.45f, 2.05f, 2.6f) * (0.85f + (0.3f * _e617))), (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e623 * 1.25f)), vec3(_e627));
let _e630 = pvSoak;
pvSoak = (_e629 * (vec3<f32>(1f, 1f, 1f) - exp((-(_e630) / _e629))));
let _e636 = pvSoak;
let _e639 = cl[1u];
let _e644 = (_e559 * exp((-(_e636) * (0.86f + (0.3f * _e639)))));
let _e647 = given.uOwn[0i];
let _e649 = max(_e562, 0f);
let _e650 = max(abs(_e647), _e649);
phi_5145_ = _e644;
if (_e650 > 0f) {
let _e652 = cl[0u];
let _e656 = (*p_7);
let _e661 = max(_e647, 0f);
let _e666 = given.uKind[0i];
let _e667 = cl[0u];
let _e671 = (*p_7);
let _e681 = pvOver;
let _e682 = pvLay;
let _e686 = pvOpen;
let _e688 = pvOpen[3u];
let _e692 = cl[1u];
let _e693 = (_e692 - 0.2f);
let _e701 = pvLay;
let _e704 = ((mix((_e681 / vec3(max(_e682, 0.001f))), _e686.xyz, vec3((0.8f * _e688))) * (0.96f + ((_e693 * 0.15f) * (1f - (0.9f * _e649))))) * (0.72f + (0.4f * _e701)));
let _e705 = pvLay;
let _e711 = pvLay;
phi_5145_ = mix(_e644, (mix(mix(mix(_e559, ((vec3<f32>(0.02f, 0.021f, 0.026f) * (1f + (5f * _e652))) * (1.3f - (0.8f * length(_e656)))), vec3(_e661)), ((_e666 * (0.62f + (1.6f * _e667))) * (1.05f - (0.35f * length((_e671 - vec2<f32>(-0.3f, 0.25f)))))), vec3(max(-(_e647), 0f))), _e704, vec3((clamp((_e705 * 1.05f), 0f, 1f) * _e615))) + (((_e704 * (0.1f * exp((-12f * abs((_e711 - 0.3f)))))) * _e661) * _e615)), vec3(_e650));
}
let _e724 = phi_5145_;
phi_5152_ = _e724;
if (_e562 > 0f) {
let _e726 = pvHigh;
let _e730 = (0.05f * (1f - exp((-1.1f * _e726))));
let _e731 = dpdx(_e730);
let _e732 = dpdy(_e730);
let _e736 = (vec2<f32>(_e731, -(_e732)) / max(vec2<f32>(length(vec2<f32>(_e430, -(_e432))), length(vec2<f32>(_e438, -(_e440)))), vec2<f32>(0.00001f, 0.00001f)));
let _e741 = (_e736 / vec2((1f + (0.45f * length(_e736)))));
let _e742 = -(_e741);
let _e746 = normalize(vec3<f32>(_e742.x, _e742.y, 1.1f));
nn = _e746;
let _e747 = dot(_e746, vec3<f32>(-0.4617571f, 0.5541085f, 0.69263566f));
let _e753 = pvLay;
let _e758 = (_e562 * smoothstep(0.05f, 0.6f, _e753));
let _e762 = given.uHits;
let _e772 = nn[1u];
phi_5152_ = ((_e724 * mix(1f, clamp((0.35f + (_e747 * 0.94202894f)), 0.25f, 1.35f), _e758)) + vec3((_e758 * ((((0.42f + (0.6f * _e762)) * pow(max(dot(_e746, normalize(vec3<f32>(-0.4617571f, 0.5541085f, 1.6926357f))), 0f), 34f)) * smoothstep(0.02f, 0.2f, length(_e741))) + ((0.07f + (0.2f * _e762)) * max(_e772, 0f))))));
}
let _e780 = phi_5152_;
let _e781 = (_e780 * _e527);
let _e782 = pvFilm;
if _e532 {
let _e784 = pvGlint;
phi_5153_ = (2f * _e784);
} else {
let _e786 = cl[1u];
phi_5153_ = (0.5f * _e786);
}
let _e789 = phi_5153_;
let _e793 = pvWet;
pvWet = (_e793 + ((_e546 * _e782) * (0.5f + (1.3f * _e789))));
let _e795 = pvWet;
let _e801 = (_e781 + (((vec3<f32>(0.95f, 0.97f, 1f) * clamp(_e795, 0f, 1f)) * 0.34f) * (vec3<f32>(1f, 1f, 1f) - _e781)));
phi_5162_ = _e801;
if (_e473 > 0f) {
phi_5162_ = (_e801 * (1f - (0.35f * _e473)));
}
let _e807 = phi_5162_;
return _e807;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_180: f32;
var phi_5163_: f32;
let _e411 = given.uStand[0u];
param_180 = _e411;
let _e412 = rot_f((&param_180));
let _e413 = (*p_8);
(*p_8) = (_e412 * _e413);
let _e417 = given.uBend[0u];
if (_e417 > 1.5f) {
let _e419 = (6.2831855f / _e417);
let _e420 = (*p_8);
let _e421 = length(_e420);
if (_e421 > 0.00001f) {
let _e424 = (*p_8)[1u];
let _e426 = (*p_8)[0u];
phi_5163_ = atan2(_e424, _e426);
} else {
phi_5163_ = 0f;
}
let _e429 = phi_5163_;
let _e436 = abs(((_e429 - (floor((_e429 / _e419)) * _e419)) - (3.1415927f / _e417)));
(*p_8) = (vec2<f32>(cos(_e436), sin(_e436)) * _e421);
}
let _e443 = given.uBend[1u];
let _e445 = (*p_8);
let _e446 = (*p_8);
let _e451 = (*p_8);
(*p_8) = (_e451 * max(0.2f, (1f + ((0.55f * _e443) * dot(_e445, _e446)))));
let _e455 = given.uBend[2u];
let _e458 = (*p_8)[1u];
let _e461 = given.uTime;
let _e465 = (*p_8)[1u];
let _e473 = (*p_8)[0u];
let _e478 = (*p_8)[0u];
let _e487 = (*p_8);
(*p_8) = (_e487 + (vec2<f32>((sin(((_e458 * 9f) + (_e461 * 0.53f))) + (0.6f * sin(((_e465 * 21f) - (_e461 * 0.71f))))), (sin(((_e473 * 8f) - (_e461 * 0.47f))) + (0.6f * sin(((_e478 * 19f) + (_e461 * 0.67f)))))) * (0.02f * _e455)));
let _e489 = (*p_8);
let _e492 = given.uStand[3u];
let _e496 = given.uStand;
return ((_e489 / vec2(_e492)) + _e496.yz);
}
fn main_1() {
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec3<f32>;
var param_184: vec2<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: vec3<f32>;
var param_188: vec2<f32>;
var phi_4921_: vec2<f32>;
var phi_4922_: vec3<f32>;
let _e416 = gl_FragCoord_1[0u];
let _e419 = given.uRes[1u];
let _e421 = gl_FragCoord_1[1u];
let _e423 = gl_FragCoord_1;
let _e428 = vec4<f32>(_e416, (_e419 - _e421), _e423.z, _e423.w).xy;
let _e430 = given.uRes;
let _e434 = ((_e428 - (_e430 * 0.5f)) / vec2(_e419));
let _e436 = given.uSize;
let _e439 = (_e434 / vec2((0.5f + _e436)));
let _e441 = given.uWorld;
let _e442 = (_e441 > 0.5f);
phi_4921_ = _e439;
if _e442 {
param_181 = _e439;
let _e443 = worldStand_f((&param_181));
phi_4921_ = _e443;
}
let _e445 = phi_4921_;
param_182 = _e445;
let _e446 = render_f((&param_182));
let _e447 = max(_e446, vec3<f32>(0f, 0f, 0f));
phi_4922_ = _e447;
if _e442 {
param_183 = _e447;
param_184 = _e434;
let _e448 = worldColour_f((&param_183), (&param_184));
phi_4922_ = _e448;
}
let _e450 = phi_4922_;
param_185 = _e450;
let _e452 = given.uHue;
param_186 = _e452;
let _e453 = hueShift_f((&param_185), (&param_186));
param_187 = _e453;
let _e454 = grade_f((&param_187));
let _e456 = given.uTime;
param_188 = (_e428 + vec2((fract(_e456) * 91.7f)));
let _e461 = hash21_f((&param_188));
let _e466 = clamp((_e454 + vec3(((_e461 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e466.x, _e466.y, _e466.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
