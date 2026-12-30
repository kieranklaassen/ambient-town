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
var<private> dcPx: f32;
var<private> dcCue: f32;
var<private> dcPos: array<vec3<f32>, 6>;
var<private> dcCol: array<vec3<f32>, 6>;
var<private> dcAir: vec3<f32>;
var<private> dcFive: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e407 = (*p);
(*p) = fract((_e407 * vec2<f32>(105.354f, 406.228f)));
let _e410 = (*p);
let _e411 = (*p);
let _e414 = (*p);
(*p) = (_e414 + vec2(dot(_e410, (_e411 + vec2<f32>(47.04f, 47.04f)))));
let _e418 = (*p)[0u];
let _e420 = (*p)[1u];
return fract((_e418 * _e420));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e407 = (*c);
let _e415 = (*c)[2u];
let _e419 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e407.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e419)) * _e415);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e409 = (*c_1);
let _e414 = (*c_1);
let _e420 = (*c_1)[2u];
let _e422 = (*c_1)[1u];
let _e425 = mix(vec4<f32>(_e409.z, _e409.y, -1f, 0.6666667f), vec4<f32>(_e414.y, _e414.z, 0f, -0.33333334f), vec4(step(_e420, _e422)));
q = _e425;
let _e428 = (*c_1)[0u];
let _e433 = (*c_1)[0u];
let _e438 = q[0u];
let _e439 = (*c_1)[0u];
r = mix(vec4<f32>(_e425.x, _e425.y, _e425.w, _e428), vec4<f32>(_e433, _e425.y, _e425.z, _e425.x), vec4(step(_e438, _e439)));
let _e444 = r[0u];
let _e446 = r[3u];
let _e448 = r[1u];
let _e450 = (_e444 - min(_e446, _e448));
let _e452 = r[2u];
let _e453 = r[3u];
let _e454 = r[1u];
let _e461 = r[0u];
let _e464 = r[0u];
return vec3<f32>(abs((_e452 + ((_e453 - _e454) / ((6f * _e450) + 0.000001f)))), (_e450 / (_e461 + 0.000001f)), _e464);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5316_: bool;
let _e411 = given.uCalm;
let _e412 = (_e411 <= 0f);
phi_5316_ = _e412;
if _e412 {
let _e414 = given.uPull;
phi_5316_ = (_e414 <= 0f);
}
let _e417 = phi_5316_;
if _e417 {
let _e418 = (*c_2);
return _e418;
}
let _e419 = (*c_2);
param = _e419;
let _e420 = gradeToHsv_f((&param));
h = _e420;
let _e422 = given.uArcMid;
let _e424 = given.uArcWide;
let _e426 = h[0u];
let _e434 = h[1u];
let _e437 = h[2u];
param_1 = vec3<f32>(fract((_e422 + (_e424 * sin((6.2831855f * (_e426 - 0.32f)))))), (_e434 * 0.9f), _e437);
let _e439 = gradeToRgb_f((&param_1));
let _e440 = (*c_2);
let _e442 = given.uPull;
(*c_2) = mix(_e440, _e439, vec3(_e442));
let _e445 = (*c_2);
let _e447 = (*c_2);
(*c_2) = mix(_e447, vec3(dot(_e445, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e411));
let _e451 = min(_e411, 0.5f);
let _e452 = (*c_2);
return ((_e452 * (1f - (0.2f * _e451))) + vec3((0.024f * _e451)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e408 = (*turn);
let _e409 = (_e408 * 6.2831855f);
let _e410 = cos(_e409);
let _e411 = (*c_3);
let _e413 = (*c_3);
let _e418 = (*c_3);
return (((_e411 * _e410) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e413) * sin(_e409))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e418)) * (1f - _e410)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e407 = (*c_4);
return dot(_e407, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5883_: f32;
var phi_5884_: vec3<f32>;
var phi_5885_: f32;
let _e411 = (*c_5);
let _e415 = given.uTouch[0u];
(*c_5) = (min(_e411, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e415)));
let _e419 = (*c_5);
let _e422 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e419, vec3((1f + (select(1.1f, 0.7f, (_e422 < 0f)) * _e422)))), vec3<f32>(0f, 0f, 0f));
let _e430 = (*c_5);
param_2 = _e430;
let _e431 = worldLight_f((&param_2));
let _e434 = given.uTouch[3u];
phi_5883_ = _e431;
if (_e434 > 0f) {
let _e436 = (*c_5);
(*c_5) = max((_e436 + vec3((_e434 * (1f - (2f * min(_e431, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e444 = (*c_5);
param_3 = _e444;
let _e445 = worldLight_f((&param_3));
phi_5883_ = _e445;
}
let _e447 = phi_5883_;
let _e449 = given.uToned;
if (_e449 > 0f) {
let _e451 = clamp(_e447, 0f, 1f);
if (_e451 < 0.5f) {
let _e455 = given.uTones[0i];
let _e458 = given.uTones[1i];
phi_5884_ = mix(_e455, _e458, vec3(smoothstep(0f, 0.5f, _e451)));
} else {
let _e464 = given.uTones[1i];
let _e467 = given.uTones[2i];
phi_5884_ = mix(_e464, _e467, vec3(smoothstep(0.5f, 1f, _e451)));
}
let _e472 = phi_5884_;
let _e473 = (*c_5);
(*c_5) = mix(_e473, _e472, vec3(_e449));
}
let _e476 = (*c_5);
param_4 = _e476;
let _e477 = worldLight_f((&param_4));
let _e479 = (*c_5);
let _e482 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e477), _e479, vec3((1f + (select(1.2f, 1f, (_e482 < 0f)) * _e482)))), vec3<f32>(0f, 0f, 0f));
let _e492 = given.uMist[3u];
if (_e492 > 0f) {
let _e495 = (*p_1)[1u];
let _e497 = clamp((0.5f + _e495), 0f, 1f);
let _e499 = given.uMistFrom;
if (_e499 < 0f) {
phi_5885_ = mix(1f, (1f - _e497), -(_e499));
} else {
phi_5885_ = mix(1f, _e497, _e499);
}
let _e506 = phi_5885_;
let _e507 = (*c_5);
let _e509 = given.uMist;
(*c_5) = mix(_e507, _e509.xyz, vec3(clamp((_e492 * mix(1f, (1.4f * _e506), abs(_e499))), 0f, 1f)));
}
let _e518 = (*c_5);
let _e520 = given.uEdge;
let _e521 = (*p_1);
return (_e518 * (1f - (_e520 * smoothstep(0.3f, 1.05f, length((_e521 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e407 = (*light);
(*light) = max(_e407, vec3<f32>(0f, 0f, 0f));
let _e409 = (*light);
let _e410 = (*light);
let _e414 = (*light);
(*light) = ((_e409 * (vec3<f32>(1f, 1f, 1f) + (_e410 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e414));
let _e417 = (*light);
return pow(_e417, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e407 = (*x);
let _e409 = (clamp(_e407, 0f, 1f) * 15f);
let _e411 = i32(floor(_e409));
let _e414 = given.uBands[_e411];
let _e419 = given.uBands[min((_e411 + 1i), 15i)];
return mix(_e414, _e419, fract(_e409));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e407 = (*k);
(*k) = clamp(_e407, 0f, 4f);
let _e409 = (*k);
let _e411 = i32(floor(_e409));
let _e414 = given.uKind[_e411];
let _e419 = given.uKind[min((_e411 + 1i), 4i)];
let _e420 = (*k);
return mix(_e414, _e419, vec3(fract(_e420)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_309_: bool;
var phi_316_: bool;
var phi_323_: bool;
let _e408 = (*uv)[0u];
let _e409 = (_e408 < 0f);
phi_309_ = _e409;
if !(_e409) {
let _e411 = (*uv)[0u];
phi_309_ = (_e411 > 1f);
}
let _e414 = phi_309_;
phi_316_ = _e414;
if !(_e414) {
let _e417 = (*uv)[1u];
phi_316_ = (_e417 < 0f);
}
let _e420 = phi_316_;
phi_323_ = _e420;
if !(_e420) {
let _e423 = (*uv)[1u];
phi_323_ = (_e423 > 1f);
}
let _e426 = phi_323_;
if _e426 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e427 = (*uv);
let _e428 = textureSample(uMapT, uMapS, _e427);
return _e428;
}
fn dcDay_f() -> vec3<f32> {
let _e408 = given.uKind[2i];
let _e413 = given.uLevel;
let _e417 = given.uCue;
return (mix(vec3<f32>(0.95f, 0.98f, 1f), ((_e408 * _e408) * 1.3f), vec3<f32>(0.8f, 0.8f, 0.8f)) * ((0.75f + (0.35f * _e413)) + (0.25f * _e417)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e407 = (*n);
return fract((sin((_e407 * 127.1f)) * 43758.547f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e412 = (*p_2);
let _e413 = floor(_e412);
let _e414 = (*p_2);
let _e415 = fract(_e414);
f = ((_e415 * _e415) * (vec2<f32>(3f, 3f) - (_e415 * 2f)));
param_5 = _e413;
let _e420 = hash21_f((&param_5));
param_6 = (_e413 + vec2<f32>(1f, 0f));
let _e422 = hash21_f((&param_6));
let _e424 = f[0u];
param_7 = (_e413 + vec2<f32>(0f, 1f));
let _e427 = hash21_f((&param_7));
param_8 = (_e413 + vec2<f32>(1f, 1f));
let _e429 = hash21_f((&param_8));
let _e430 = f[0u];
let _e433 = f[1u];
return mix(mix(_e420, _e422, _e424), mix(_e427, _e429, _e430), _e433);
}
fn dcTeeth_f(u: ptr<function, f32>) -> vec2<f32> {
let _e407 = (*u);
let _e409 = (*u);
let _e414 = (*u);
let _e420 = (*u);
let _e425 = (*u);
return vec2<f32>((((_e407 * 37f) + (1.1f * sin((_e409 * 13f)))) + (0.5f * sin(((_e414 * 31f) + 1f)))), ((37f + (14.3f * cos((_e420 * 13f)))) + (15.5f * cos(((_e425 * 31f) + 1f)))));
}
fn dcFold_f(u_1: ptr<function, f32>) -> vec2<f32> {
let _e409 = given.uOwn[0i];
let _e413 = exp2((select(1.4f, 1.5f, (_e409 > 0f)) * _e409));
let _e414 = (*u_1);
(*u_1) = (_e414 * _e413);
let _e416 = (*u_1);
let _e418 = (*u_1);
let _e424 = (*u_1);
let _e431 = given.uTime;
let _e436 = (*u_1);
let _e442 = (*u_1);
return vec2<f32>(((((_e416 * 11.5f) + (2.3f * sin(((_e418 * 2.7f) + 0.5f)))) + (0.8f * sin(((_e424 * 7.1f) + 2f)))) + (0.06f * sin((_e431 * 0.05f)))), (((11.5f + (6.21f * cos(((_e436 * 2.7f) + 0.5f)))) + (5.68f * cos(((_e442 * 7.1f) + 2f)))) * _e413));
}
fn dcHem_f(u_2: ptr<function, f32>) -> f32 {
var phi_5815_: f32;
let _e409 = given.uOwn[5i];
let _e416 = given.uOwn[3i];
if (_e416 < 0f) {
let _e419 = (*u_2);
let _e422 = (*u_2);
phi_5815_ = (-(_e416) * ((0.62f * exp((((0.1f - _e419) * (_e422 - 0.1f)) * 5f))) - 0.16f));
} else {
phi_5815_ = 0f;
}
let _e431 = phi_5815_;
let _e434 = (*u_2);
let _e438 = (*u_2);
return (((((-(select(0.4f, 0.7f, (_e409 > 0f))) * _e409) + _e431) + 0.05f) - (0.42f * smoothstep(-1.1f, 0.5f, _e434))) + (0.85f * smoothstep(0.5f, 1.12f, _e438)));
}
fn dcLampHue_f(was: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5488_: vec3<f32>;
var phi_5489_: vec3<f32>;
let _e409 = given.uOwn[4i];
if (_e409 > 0f) {
let _e411 = (*was);
phi_5489_ = mix(_e411, vec3<f32>(0.72f, 0.88f, 1f), vec3(_e409));
} else {
if (_e409 < 0f) {
let _e415 = (*was);
let _e418 = given.uKind[0i];
phi_5488_ = mix(_e415, ((_e418 * _e418) * 1.25f), vec3(-(_e409)));
} else {
let _e424 = (*was);
phi_5488_ = _e424;
}
let _e426 = phi_5488_;
phi_5489_ = _e426;
}
let _e428 = phi_5489_;
return _e428;
}
fn dcSheet_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var L: vec2<f32>;
var param_9: vec3<f32>;
var param_10: f32;
var f_1: vec2<f32>;
var param_11: f32;
var param_12: f32;
var th: vec2<f32>;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: vec2<f32>;
var dl: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var lv: array<f32, 5>;
var param_33: f32;
var param_34: f32;
var param_35: vec3<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var fj: vec2<f32>;
var param_40: f32;
var param_41: f32;
var q_1: vec2<f32>;
var param_42: f32;
var param_43: vec2<f32>;
var q_2: vec2<f32>;
var param_44: f32;
var param_45: vec3<f32>;
var phi_5823_: vec3<f32>;
var phi_5816_: f32;
var phi_5818_: f32;
var phi_5817_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var phi_5825_: f32;
var phi_5819_: f32;
var phi_5871_: vec3<f32>;
var local_6: f32;
var local_7: f32;
var phi_5829_: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var phi_5832_: f32;
var phi_5831_: f32;
var phi_5833_: vec3<f32>;
var phi_5836_: vec3<f32>;
var phi_5842_: vec3<f32>;
var local_11: f32;
var phi_5853_: vec3<f32>;
var phi_5861_: vec3<f32>;
var phi_5872_: vec3<f32>;
var local_12: f32;
var phi_5877_: vec3<f32>;
var phi_5879_: vec3<f32>;
var local_13: f32;
let _e453 = given.uTime;
let _e458 = dcCue;
let _e466 = given.uOwn[5i];
let _e473 = given.uOwn[3i];
let _e478 = vec2<f32>(((0.02f + (0.06f * sin((_e453 * 0.037f)))) - (0.34f * _e458)), (((0.03f * sin((_e453 * 0.029f))) + (0.4f * max(-(_e466), 0f))) + (0.3f * max(-(_e473), 0f))));
L = _e478;
let _e480 = given.uLevel;
let _e484 = given.uLow;
let _e488 = given.uCue;
let _e490 = (((0.8f + (0.3f * _e480)) + (0.4f * _e484)) + (0.4f * _e488));
let _e493 = given.uOwn[2i];
let _e494 = max(_e493, 0f);
let _e496 = max(-(_e493), 0f);
let _e497 = max(_e473, 0f);
let _e500 = given.uOwn[1i];
let _e502 = max(-(_e500), 0f);
let _e505 = given.uOwn[0i];
let _e509 = exp2((select(1.4f, 1.5f, (_e505 > 0f)) * _e505));
param_9 = vec3<f32>(1f, 0.62f, 0.3f);
let _e510 = dcLampHue_f((&param_9));
phi_5823_ = _e510;
if (_e493 != 0f) {
phi_5823_ = (_e510 * (1f - (0.75f * abs(_e493))));
}
let _e517 = phi_5823_;
let _e518 = max(_e466, 0f);
let _e522 = (*p_3)[1u];
let _e524 = (*p_3)[0u];
param_10 = _e524;
let _e525 = dcHem_f((&param_10));
if (_e509 > 1f) {
phi_5816_ = (1f / _e509);
} else {
phi_5816_ = _e509;
}
let _e535 = phi_5816_;
let _e536 = ((0.058f * (0.2f + (0.8f * (1f - smoothstep(0f, (0.6f + (1.6f * _e518)), (_e522 - _e525)))))) * _e535);
let _e537 = (*p_3)[0u];
phi_5818_ = _e537;
phi_5817_ = 0i;
loop {
let _e539 = phi_5818_;
let _e541 = phi_5817_;
local = _e539;
local_1 = _e539;
local_2 = _e539;
local_3 = _e539;
local_4 = _e539;
local_5 = _e539;
local_6 = _e539;
local_7 = _e539;
local_8 = _e539;
local_9 = _e539;
local_10 = _e539;
local_11 = _e539;
local_12 = _e539;
if (_e541 < 4i) {
param_11 = _e539;
let _e543 = dcFold_f((&param_11));
f_1 = _e543;
let _e545 = f_1[0u];
let _e549 = (*p_3)[0u];
let _e552 = f_1[1u];
let _e554 = f_1[0u];
local_13 = (_e539 - clamp((((_e539 + (_e536 * sin(_e545))) - _e549) / max((1f + ((_e536 * _e552) * cos(_e554))), 0.25f)), -0.1f, 0.1f));
continue;
} else {
break;
}
continuing {
let _e1363 = local_13;
phi_5818_ = _e1363;
phi_5817_ = (_e541 + 1i);
}
}
let _e564 = local;
param_12 = _e564;
let _e565 = dcFold_f((&param_12));
f_1 = _e565;
let _e567 = f_1[1u];
let _e570 = f_1[0u];
let _e574 = max((1f + ((_e536 * _e567) * cos(_e570))), 0.15f);
let _e575 = (_e536 * 1.6f);
let _e576 = f_1[0u];
let _e578 = (_e575 * cos(_e576));
let _e581 = f_1[1u];
let _e583 = f_1[0u];
let _e586 = ((((_e536 * -1.6f) * _e581) * sin(_e583)) / _e574);
let _e587 = (*p_3)[1u];
let _e589 = (_e587 + (_e578 * 0.3f));
let _e591 = local_1;
param_13 = _e591;
let _e592 = dcTeeth_f((&param_13));
th = _e592;
let _e594 = th[0u];
let _e598 = (abs((fract(_e594) - 0.5f)) * 2f);
let _e600 = local_2;
param_14 = vec2<f32>((_e600 * 9f), 4f);
let _e603 = noise_f((&param_14));
let _e611 = local_3;
param_15 = _e611;
let _e612 = dcHem_f((&param_15));
let _e613 = (_e589 - _e612);
phi_5825_ = 1f;
phi_5819_ = _e613;
if (_e497 > 0f) {
let _e616 = local_4;
let _e619 = local_5;
let _e623 = ((_e616 * 5f) + (0.6f * sin((_e619 * 4f))));
let _e624 = floor(_e623);
param_16 = (_e624 + 3f);
let _e626 = hash11_f((&param_16));
let _e633 = (_e497 * ((0.12f + (0.3f * _e626)) + (0.35f * (1f - smoothstep(-0.4f, 0.35f, _e589)))));
param_17 = (_e624 + 19f);
let _e645 = hash11_f((&param_17));
phi_5825_ = (1f - smoothstep((0.97f - _e633), (1.03f - _e633), (abs((fract(_e623) - 0.5f)) * 2f)));
phi_5819_ = (_e613 + ((_e497 * 0.3f) * (_e645 - 0.5f)));
}
let _e650 = phi_5825_;
let _e652 = phi_5819_;
let _e654 = ((((0.006f + (0.016f * _e603)) * (1f + (9f * max(_e500, 0f)))) * _e598) * _e598);
let _e655 = (_e652 - _e654);
let _e658 = (*p_3)[0u];
let _e661 = (*p_3)[0u];
param_18 = vec2<f32>((_e661 * 5f), 1f);
let _e664 = noise_f((&param_18));
let _e667 = (*p_3);
let _e668 = (_e667 - _e478);
dl = _e668;
let _e669 = dot(_e668, _e668);
let _e671 = dl[0u];
let _e673 = dl[1u];
param_19 = vec2<f32>(((atan2(_e671, max((0.02f - _e673), 0.001f)) * 7f) + (0.3f * sin((_e453 * 0.04f)))), 1f);
let _e683 = noise_f((&param_19));
let _e686 = (0.05f + _e669);
let _e696 = given.uSpace;
let _e700 = given.uMic;
let _e704 = (((((((_e517 * _e490) * 0.0075f) / vec3(_e686)) * (0.15f + (_e683 * _e683))) * (1f - smoothstep(0.1f, 0.75f, _e669))) * ((0.7f + (0.6f * _e696)) + (1.5f * _e700))) + vec3<f32>(0.003f, 0.0045f, 0.007f));
let _e705 = (_e494 > 0f);
phi_5871_ = _e704;
if _e705 {
let _e706 = dcDay_f();
let _e713 = (*p_3);
param_20 = (_e713 * 3f);
let _e715 = noise_f((&param_20));
phi_5871_ = mix(_e704, ((_e706 * (0.4f + (0.75f * exp((_e669 * -1.5f))))) * (0.94f + (0.1f * _e715))), vec3(_e494));
}
let _e722 = phi_5871_;
let _e723 = dcPx;
let _e725 = dcPx;
let _e727 = (smoothstep(-(_e723), _e725, _e655) * _e650);
phi_5872_ = _e722;
if (_e727 > 0f) {
let _e730 = local_6;
param_21 = vec2<f32>((_e730 * 2.6f), (_e655 * 2f));
let _e734 = noise_f((&param_21));
let _e739 = local_7;
param_22 = vec2<f32>((_e739 * 23f), (_e655 * 12f));
let _e743 = noise_f((&param_22));
let _e750 = (((_e652 + (0.05f * (_e734 - 0.5f))) + (0.008f * _e743)) - (_e654 * exp((_e652 * -24f))));
let _e753 = given.uOwn[6i];
phi_5829_ = _e750;
if (_e753 != 0f) {
phi_5829_ = (_e750 * exp2((-1.6f * _e753)));
}
let _e759 = phi_5829_;
param_23 = vec2<f32>((_e759 * 58f), 8f);
let _e762 = noise_f((&param_23));
param_24 = vec2<f32>((_e759 * 190f), 5f);
let _e765 = noise_f((&param_24));
let _e767 = local_8;
param_25 = vec2<f32>((_e767 * 85f), (_e655 * 2.5f));
let _e771 = noise_f((&param_25));
param_26 = vec2<f32>((_e759 * 13f), 3f);
let _e774 = noise_f((&param_26));
let _e781 = ((smoothstep(0.5f, 0.66f, _e774) * (0.5f + (0.5f * _e762))) + (0.5f * smoothstep(0.62f, 0.8f, _e762)));
param_27 = vec2<f32>((_e759 * 21f), 17f);
let _e784 = noise_f((&param_27));
let _e785 = smoothstep(0.35f, 0.6f, _e784);
phi_5832_ = _e781;
phi_5831_ = _e785;
if (_e502 > 0f) {
let _e788 = local_9;
param_28 = vec2<f32>((_e788 * 34f), ((_e655 * 1.6f) + 5f));
let _e793 = noise_f((&param_28));
let _e798 = local_10;
param_29 = vec2<f32>((_e798 * 12f), ((_e655 * 0.9f) + 9f));
let _e803 = noise_f((&param_29));
phi_5832_ = mix(_e781, (0.8f * smoothstep(0.5f, 0.85f, _e793)), _e502);
phi_5831_ = mix(_e785, _e803, _e502);
}
let _e806 = phi_5832_;
let _e808 = phi_5831_;
let _e809 = vec3(_e808);
let _e813 = mix(mix(vec3<f32>(0.1f, 0.28f, 0.75f), vec3<f32>(0.28f, 0.85f, 2.2f), _e809), vec3<f32>(0.95f, 2.5f, 4.4f), vec3((_e806 * 0.9f)));
let _e816 = given.uOwn[4i];
phi_5833_ = _e813;
if (_e816 > 0f) {
phi_5833_ = mix(_e813, (vec3<f32>(1.5f, 0.5f, 0.26f) * ((0.25f + (0.9f * _e808)) + (0.9f * _e806))), vec3(_e816));
}
let _e826 = phi_5833_;
phi_5836_ = _e826;
if (_e816 < 0f) {
let _e830 = given.uKind[1i];
let _e833 = given.uKind[3i];
let _e837 = given.uKind[0i];
phi_5836_ = mix(_e826, (-(log(max(mix(mix(_e830, _e833, _e809), _e837, vec3((clamp(_e806, 0f, 1f) * 0.9f))), vec3<f32>(0.03f, 0.03f, 0.03f)))) * ((0.35f + (0.6f * _e808)) + (1.1f * _e806))), vec3(-(_e816)));
}
let _e854 = phi_5836_;
let _e862 = (_e586 * _e586);
let _e867 = -(_e854);
let _e870 = (*p_3);
let _e871 = (_e478 - _e870);
let _e875 = vec3<f32>(_e871.x, _e871.y, (0.26f - _e578));
let _e879 = dot(_e875, _e875);
let _e883 = (dot(normalize(vec3<f32>(-(_e586), 0.05f, 1f)), _e875) / sqrt((_e879 + 0.0001f)));
let _e886 = (0.22f + (0.78f * clamp(_e883, 0f, 1f)));
let _e887 = (*p_3)[0u];
let _e889 = L[0u];
let _e891 = (*p_3)[1u];
let _e896 = L[0u];
let _e898 = (((_e887 - _e889) / (0.6f + (0.4f * (_e891 + 0.5f)))) + (_e896 * 1.4f));
param_30 = vec2<f32>((_e898 * 15f), 2f);
let _e901 = noise_f((&param_30));
param_31 = vec2<f32>((_e898 * 5f), 9f);
let _e906 = noise_f((&param_31));
let _e911 = (1f - ((0.5f * smoothstep(0.6f, 0.78f, _e901)) * smoothstep(-0.2f, 0f, (_e589 - (0.3f * _e906)))));
let _e923 = ((((((_e517 * vec3<f32>(1f, 1.1f, 1.2f)) * _e490) * 0.17f) / vec3(((0.03f + ((_e879 * _e879) * 3f)) + (_e879 * 0.4f)))) * _e886) * _e911);
phi_5842_ = _e923;
if _e705 {
let _e924 = dcDay_f();
phi_5842_ = (_e923 + ((((_e924 * _e494) * 0.8f) * (0.35f + (0.65f * clamp((_e883 + 0.4f), 0f, 1f)))) * _e911));
}
let _e935 = phi_5842_;
let _e936 = (*p_3)[0u];
let _e939 = (*p_3)[1u];
param_32 = vec2<f32>(((_e936 * 0.56179774f) + 0.5f), ((0.42f - _e939) / (0.8f + (0.22f * _e518))));
let _e945 = piece_f((&param_32));
let _e948 = given.uEnergy;
let _e956 = clamp((_e655 * 9.090909f), 0f, 4f);
let _e958 = i32(floor(_e956));
let _e960 = given.uHits;
let _e963 = given.uPhrase;
let _e965 = given.uTexture;
let _e967 = given.uPad;
let _e969 = given.uDrone;
lv = array<f32, 5>((_e960 * 0.5f), _e963, _e965, _e967, _e969);
param_33 = (4f - _e956);
let _e972 = kindColour_f((&param_33));
let _e976 = lv[_e958];
let _e980 = lv[min((_e958 + 1i), 4i)];
let _e994 = (*p_3)[0u];
let _e996 = given.uLoop;
let _e999 = (_e994 - ((_e996 - 0.5f) * 1.4f));
let _e1000 = (*p_3)[1u];
let _e1001 = (*p_3)[0u];
param_34 = _e1001;
let _e1002 = dcHem_f((&param_34));
let _e1007 = (_e1000 - mix(0.35f, _e1002, sqrt(clamp((1f - _e960), 0f, 1f))));
let _e1018 = (((_e935 + ((((_e945.xyz * (0.4f + _e948)) * 0.9f) * _e886) * _e911)) + (((((mix(_e972, (_e517 * 0.8f), vec3<f32>(0.3f, 0.3f, 0.3f)) * mix(_e976, _e980, smoothstep(0.2f, 0.8f, fract(_e956)))) * (0.3f + _e948)) * 1.15f) / vec3((0.6f + (2f * _e669)))) * _e886)) + (((vec3<f32>(1f, 0.85f, 0.65f) * _e960) * 2.2f) * exp((((-(_e999) * _e999) * 160f) - ((_e1007 * _e1007) * 60f)))));
let _e1019 = (_e1018 * exp((_e867 * ((((0.45f + (0.7f * smoothstep(0.1f, 0.6f, _e655))) + (0.35f * _e771)) + (0.2f * _e765)) * sqrt((1f + (_e862 * 1.3f)))))));
let _e1022 = (1f / sqrt((1f + _e862)));
let _e1025 = given.uOwn[7i];
phi_5853_ = _e1019;
if (_e1025 < 0f) {
let _e1028 = local_11;
let _e1029 = (_e1028 * 62f);
let _e1031 = floor(_e1029);
phi_5853_ = (_e1019 * mix(1f, (1.7f * (1f - smoothstep(-0.1f, 0.1f, ((length(((fract(vec2<f32>(_e1029, ((_e652 * 62f) + (0.5f * (_e1031 - (floor((_e1031 / 2f)) * 2f)))))) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(min(_e574, 1f), 1f))) - 0.16f) - (0.26f * clamp(dot(_e1019, vec3<f32>(0.6f, 0.6f, 0.6f)), 0f, 1f)))))), -(_e1025)));
}
let _e1057 = phi_5853_;
phi_5861_ = _e1057;
if (_e496 > 0f) {
let _e1065 = clamp((0.4f + (0.75f * dot(normalize(vec3<f32>((1.6f * _e586), 0.05f, 1f)), vec3<f32>(-0.53f, 0.33f, 0.78f)))), 0f, 1f);
param_35 = vec3<f32>(0.8f, 0.74f, 0.66f);
let _e1069 = dcLampHue_f((&param_35));
phi_5861_ = mix(_e1057, ((exp((_e867 * 0.6f)) * (((_e1069 * (_e1065 * _e1065)) * ((0.5f + (0.35f * _e480)) + (0.3f * _e488))) + (_e1018 * 0.4f))) * ((0.75f + (0.3f * _e771)) + (0.15f * _e765))), vec3(_e496));
}
let _e1087 = phi_5861_;
let _e1099 = clamp((0.5f - ((0.5f * _e586) * _e1022)), 0f, 1f);
let _e1100 = (_e1099 * _e1099);
let _e1101 = (_e1100 * _e1100);
let _e1105 = given.uHigh;
phi_5872_ = mix(_e722, (((_e1087 + (((mix(vec3<f32>(0.8f, 0.7f, 0.6f), vec3<f32>(0.4f, 0.2f, 0.1f), vec3(clamp(_e806, 0f, 1f))) * vec3<f32>(0.01f, 0.014f, 0.02f)) * _e1022) * (0.5f + _e762))) + (((vec3<f32>(0.05f, 0.06f, 0.07f) * (_e1101 * _e1101)) * (0.3f + (1.2f * _e1105))) * (0.4f + _e771))) + ((((_e517 * exp((_e655 * -150f))) * 0.22f) * _e490) / vec3((0.2f + (5f * _e669))))), vec3(_e727));
}
let _e1126 = phi_5872_;
let _e1127 = (*p_3);
param_36 = (_e1127 * vec2<f32>(7f, 14f));
let _e1129 = noise_f((&param_36));
let _e1131 = (*p_3);
param_37 = (_e1131 * vec2<f32>(22f, 34f));
let _e1133 = noise_f((&param_37));
let _e1136 = (*p_3);
param_38 = (_e1136 * 75f);
let _e1138 = noise_f((&param_38));
let _e1140 = (((_e1129 * 0.5f) + (_e1133 * 0.3f)) + (_e1138 * 0.2f));
let _e1141 = (_e589 - ((((0.35f * _e518) + 0.4f) - (0.16f * _e658)) + (0.03f * _e664)));
let _e1144 = smoothstep(-0.003f, 0.006f, (_e1141 - (0.07f * _e1140)));
let _e1152 = max(_e1141, 0f);
let _e1162 = mix(_e1126, ((vec3<f32>(0.003f, 0.0045f, 0.007f) * (0.2f + (1.2f * _e1140))) + ((((((_e517 * 0.07f) * _e1140) * _e1140) * _e490) * exp((_e1152 * -16f))) / vec3((0.25f + _e669)))), vec3(_e1144));
phi_5877_ = _e1162;
if (abs(_e655) < 0.06f) {
let _e1165 = th[0u];
let _e1166 = floor(_e1165);
let _e1168 = th[0u];
let _e1171 = th[1u];
let _e1175 = local_12;
let _e1176 = (_e1175 + (((_e1166 + 0.5f) - _e1168) / max(_e1171, 6f)));
param_39 = (_e1166 + 40f);
let _e1178 = hash11_f((&param_39));
param_40 = _e1176;
let _e1179 = dcFold_f((&param_40));
fj = _e1179;
param_41 = (0.5f + (_e1176 * 0.55f));
let _e1182 = band_f((&param_41));
let _e1188 = fract(((_e453 / (24f + (30f * _e1178))) + (_e1178 * 7f)));
let _e1199 = (((1f - _e497) * step(0.5f, _e1178)) * ((0.0036f + ((0.0025f * _e1188) * (1f - smoothstep(0.97f, 1f, _e1188)))) + (0.0055f * _e1182)));
let _e1200 = (*p_3);
let _e1202 = fj[0u];
param_42 = _e1176;
let _e1206 = dcHem_f((&param_42));
let _e1207 = fj[0u];
let _e1218 = ((_e1200 - vec2<f32>((_e1176 + (_e536 * sin(_e1202))), ((_e1206 - ((_e575 * cos(_e1207)) * 0.3f)) - (_e1199 * 0.5f)))) / vec2(max(_e1199, 0.0001f)));
q_1 = _e1218;
let _e1220 = q_1[1u];
let _e1225 = length((_e1218 * vec2<f32>(1f, select(1f, 0.7f, (_e1220 > 0f)))));
let _e1228 = dcPx;
let _e1232 = step(0.0001f, _e1199);
let _e1234 = (_e1218 - vec2<f32>(0.2f, -0.4f));
let _e1235 = (_e1218 - vec2<f32>(-0.3f, 0.35f));
let _e1236 = dot(_e1234, _e1234);
let _e1240 = dot(_e1235, _e1235);
let _e1245 = (exp((_e1236 * -4f)) + (0.6f * exp((_e1240 * -20f))));
let _e1251 = given.uEnergy;
let _e1256 = given.uKeys;
let _e1258 = (((((_e490 * 0.05f) / _e686) + 0.06f) + ((1.4f * _e1182) * (0.3f + _e1251))) + (0.4f * _e1256));
let _e1264 = (1f - _e1144);
phi_5877_ = (mix(_e1162, ((vec3<f32>(1f, 0.78f, 0.5f) * _e1258) * (0.03f + ((1.6f * _e1245) * _e1245))), vec3(((clamp(((((1f - _e1225) * _e1199) / _e1228) + 0.5f), 0f, 1f) * _e1232) * _e1264))) + (((((((vec3<f32>(1f, 0.75f, 0.45f) * _e1258) * 0.1f) * exp((_e1225 * -1.1f))) * (1f - smoothstep(2f, 4f, _e1225))) * (1f - smoothstep(0.5f, 0.9f, _e598))) * _e1264) * _e1232));
}
let _e1284 = phi_5877_;
let _e1287 = given.uOwn[7i];
phi_5879_ = _e1284;
if (_e1287 > 0f) {
let _e1289 = dcDay_f();
let _e1293 = (*p_3)[1u];
let _e1294 = (*p_3);
param_43 = ((_e1294 * vec2<f32>(2f, 4f)) + vec2<f32>((50f + (0.04f * _e453)), 9f));
let _e1300 = noise_f((&param_43));
phi_5879_ = mix(_e1284, (_e1289 * (0.22f + (0.4f * _e494))), vec3((_e1287 * (0.25f + (0.7f * (1f - smoothstep(-0.5f, 0.45f, (_e1293 + (0.25f * (_e1300 - 0.5f))))))))));
}
let _e1312 = phi_5879_;
let _e1314 = given.uHits;
let _e1315 = (1f - _e1314);
let _e1317 = given.uLoop;
let _e1319 = ((_e1317 - 0.5f) * 1.4f);
let _e1323 = (*p_3);
param_44 = _e1319;
let _e1324 = dcHem_f((&param_44));
q_2 = (_e1323 - vec2<f32>(_e1319, mix((_e1324 - 0.03f), -0.62f, clamp(((_e1315 * _e1315) * 6f), 0f, 1f))));
let _e1333 = q_2[1u];
if (_e1333 > 0f) {
let _e1338 = q_2[1u];
q_2[1u] = (_e1338 * (0.006f / (0.006f + (0.14f * _e1315))));
}
let _e1340 = q_2;
let _e1341 = length(_e1340);
let _e1354 = given.uTone;
param_45 = ((_e1312 + ((vec3<f32>(1f, 0.88f, 0.7f) * (_e1314 * (1f - smoothstep(0.3f, 0.75f, _e1315)))) * ((1.2f * (1f - smoothstep(0.004f, 0.006f, _e1341))) + (0.0001f / (0.0006f + ((_e1341 * _e1341) * 4f)))))) * (1.4f + (0.5f * _e1354)));
let _e1358 = screenOf_f((&param_45));
return _e1358;
}
fn dcSide_f(L_1: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>, w: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e410 = (*L_1);
let _e411 = (*w);
let _e412 = (_e410 - _e411);
let _e413 = dot(_e412, _e412);
let _e414 = (*c_6);
let _e418 = (*n_1);
return ((_e414 / vec3((0.4f + _e413))) * clamp((0.08f + (dot(_e418, _e412) * inverseSqrt((_e413 + 0.01f)))), 0f, 1f));
}
fn dcRoof_f(x_1: ptr<function, f32>, z: ptr<function, f32>) -> f32 {
let _e408 = (*x_1);
let _e411 = (*z);
let _e417 = (*x_1);
let _e419 = (*z);
return ((1.95f + (0.17f * sin((((_e408 * 0.8f) + 1f) + (_e411 * 0.45f))))) + (0.07f * sin(((_e417 * 2.1f) - (_e419 * 0.9f)))));
}
fn dcStone_f(was_1: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> vec3<f32> {
let _e410 = given.uOwn[4i];
if (_e410 > 0f) {
let _e412 = (*was_1);
let _e413 = (*t);
return mix(_e412, mix(vec3<f32>(0.08f, 0.26f, 0.42f), vec3<f32>(0.78f, 0.94f, 1f), vec3(_e413)), vec3(_e410));
}
if (_e410 < 0f) {
let _e419 = (*was_1);
let _e422 = given.uKind[1i];
let _e424 = (*t);
return mix(_e419, (_e422 * mix((_e422 * 0.35f), vec3<f32>(1f, 1f, 1f), vec3(_e424))), vec3(-(_e410)));
}
let _e431 = (*was_1);
return _e431;
}
fn dcLight_f(w_1: ptr<function, vec3<f32>>, five: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e409 = dcPos[0i];
let _e410 = (*w_1);
let _e411 = (_e409 - _e410);
let _e413 = (*w_1)[2u];
let _e414 = (_e413 - 6f);
let _e416 = dcCol[0i];
let _e421 = (*five);
return ((_e416 / vec3((0.4f + dot(_e411, _e411)))) + (_e421 / vec3((1f + ((0.08f * _e414) * _e414)))));
}
fn dcLamp_f(q_3: ptr<function, vec2<f32>>, cam: ptr<function, f32>, zw: ptr<function, f32>, L_2: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>) {
var phi_5491_: f32;
let _e411 = (*q_3);
let _e413 = (*L_2)[0u];
let _e414 = (*cam);
let _e417 = (*L_2)[2u];
let _e419 = (*zw);
let _e420 = (*L_2)[2u];
if (_e419 < _e420) {
let _e423 = (*L_2)[1u];
phi_5491_ = -(_e423);
} else {
let _e426 = (*L_2)[1u];
phi_5491_ = _e426;
}
let _e428 = phi_5491_;
let _e430 = (*L_2)[2u];
let _e433 = (_e411 - vec2<f32>(((_e413 - _e414) / _e417), ((_e428 - 0.62f) / _e430)));
let _e434 = dot(_e433, _e433);
let _e435 = (*c_7);
let _e442 = dcAir;
dcAir = (_e442 + (_e435 * ((0.0009f / (0.005f + _e434)) + (0.0016f / (0.06f + _e434)))));
let _e444 = (*c_7);
let _e449 = dcFive;
dcFive = (_e449 + (_e444 / vec3((2f + (40f * _e434)))));
return;
}
fn dcRing_f(w_2: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, far: ptr<function, f32>, s: ptr<function, f32>) -> vec2<f32> {
let _e410 = (*w_2);
let _e411 = (*c_8);
let _e412 = (_e410 - _e411);
let _e414 = (length(_e412) + 0.001f);
let _e415 = (*far);
let _e416 = (_e414 - _e415);
let _e428 = (*s);
return ((((_e412 / vec2(_e414)) * cos((_e416 * 16f))) * exp((((_e416 * -8f) * (_e416 * 8f)) * 0.12f))) * _e428);
}
fn dcCave_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var bend: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var w_3: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var d: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var pc: vec4<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var q_4: vec2<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: f32;
var C: vec3<f32>;
var param_121: f32;
var param_122: f32;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: f32;
var param_153: vec3<f32>;
var param_154: vec3<f32>;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec3<f32>;
var phi_5496_: vec3<f32>;
var phi_5492_: f32;
var phi_5518_: vec3<f32>;
var phi_5513_: f32;
var phi_5498_: f32;
var phi_5497_: i32;
var phi_5499_: f32;
var phi_5500_: f32;
var phi_5611_: f32;
var phi_1346_: bool;
var phi_5519_: f32;
var phi_5538_: vec3<f32>;
var phi_5533_: f32;
var phi_5527_: f32;
var phi_5526_: f32;
var phi_5525_: i32;
var phi_5787_: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var phi_5534_: vec3<f32>;
var local_22: f32;
var phi_5625_: vec3<f32>;
var phi_5539_: f32;
var phi_5549_: f32;
var phi_5556_: f32;
var phi_5558_: f32;
var phi_1841_: bool;
var phi_1842_: bool;
var phi_5566_: f32;
var phi_5565_: f32;
var phi_5570_: f32;
var phi_5568_: f32;
var phi_5585_: vec3<f32>;
var phi_5572_: f32;
var phi_5587_: vec3<f32>;
var phi_5640_: vec3<f32>;
var phi_5638_: f32;
var phi_5634_: vec3<f32>;
var phi_5636_: f32;
var phi_5635_: vec3<f32>;
var phi_5753_: vec3<f32>;
var phi_5651_: f32;
var phi_5752_: vec3<f32>;
var phi_5650_: f32;
var phi_5751_: vec3<f32>;
var phi_5649_: f32;
var phi_5648_: i32;
var phi_5668_: vec3<f32>;
var phi_5669_: vec3<f32>;
var phi_5670_: vec3<f32>;
var phi_5685_: f32;
var phi_2613_: bool;
var phi_2621_: bool;
var phi_2634_: bool;
var phi_2635_: bool;
var phi_5687_: f32;
var phi_5715_: vec3<f32>;
var phi_5814_: vec3<f32>;
var phi_5796_: f32;
var phi_5813_: vec3<f32>;
var phi_5795_: f32;
var local_23: f32;
var phi_5774_: vec3<f32>;
var phi_5765_: f32;
var phi_5771_: vec3<f32>;
var phi_5770_: vec3<f32>;
var phi_5767_: i32;
var local_24: vec3<f32>;
var phi_5775_: vec3<f32>;
var phi_5776_: vec3<f32>;
var phi_5779_: vec3<f32>;
var phi_5780_: vec3<f32>;
var phi_5777_: i32;
var phi_5781_: f32;
var phi_5782_: f32;
var phi_5778_: vec3<f32>;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: vec3<f32>;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: f32;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
let _e531 = (*p_4)[0u];
let _e533 = (*p_4)[1u];
let _e537 = given.uOwn[5i];
let _e539 = ((_e533 + 0.07f) + (0.3f * _e537));
let _e541 = given.uTime;
let _e544 = given.uOwn[2i];
let _e545 = max(_e544, 0f);
let _e547 = max(-(_e544), 0f);
let _e550 = given.uOwn[3i];
let _e551 = max(_e550, 0f);
let _e554 = given.uOwn[4i];
let _e558 = given.uOwn[7i];
let _e559 = max(_e558, 0f);
let _e562 = given.uOwn[1i];
let _e563 = max(_e562, 0f);
let _e565 = max(-(_e562), 0f);
let _e568 = given.uOwn[0i];
let _e570 = max(-(_e568), 0f);
let _e573 = (((_e570 + _e563) + _e565) > 0f);
let _e575 = ((_e559 + _e545) > 0f);
phi_5496_ = vec3<f32>(0f, 0f, 0f);
if _e575 {
let _e579 = dcDay_f();
phi_5496_ = (((_e579 * ((0.55f * _e545) + (0.3f * _e559))) * (0.7f + (0.5f * exp(((-(_e539) * _e539) * 9f))))) * (1f - (_e547 * 0.8f)));
}
let _e592 = phi_5496_;
let _e595 = (0.2f * sin((_e541 * 0.019f)));
if (_e539 < -0.001f) {
phi_5492_ = (-0.62f / _e539);
} else {
phi_5492_ = 1000f;
}
let _e600 = phi_5492_;
let _e602 = given.uHits;
let _e603 = (1f - _e602);
let _e605 = given.uLoop;
let _e606 = (_e605 - 0.5f);
bend = vec2<f32>(0f, 0f);
let _e608 = (_e600 < 12f);
if _e608 {
let _e610 = vec2<f32>((_e531 * _e600), _e600);
let _e612 = given.uCue;
let _e613 = (1f - _e612);
param_46 = _e610;
param_47 = vec2<f32>((_e606 * 3.77f), 2.9f);
param_48 = (1.5f * max((0.85f - _e602), 0f));
param_49 = ((0.16f * _e602) * smoothstep(0.1f, 0.3f, _e603));
let _e622 = dcRing_f((&param_46), (&param_47), (&param_48), (&param_49));
bend = _e622;
param_50 = _e610;
param_51 = vec2<f32>(0.9f, 4f);
param_52 = (0.2f + (2.6f * _e613));
param_53 = ((_e612 * _e613) * 0.12f);
let _e627 = dcRing_f((&param_50), (&param_51), (&param_52), (&param_53));
let _e628 = bend;
bend = (_e628 + _e627);
let _e630 = (_e541 * 0.107526876f);
let _e631 = fract(_e630);
let _e632 = floor(_e630);
let _e636 = (_e632 - (floor((_e632 / 61f)) * 61f));
param_54 = _e636;
let _e637 = hash11_f((&param_54));
param_55 = (_e636 + 9f);
let _e641 = hash11_f((&param_55));
let _e648 = given.uLevel;
let _e652 = (1f - _e631);
param_56 = _e610;
param_57 = vec2<f32>(((_e637 - 0.5f) * 4f), (2.4f + (3f * _e641)));
param_58 = (0.05f + (2.2f * _e631));
param_59 = ((((0.025f * clamp((_e648 * 3f), 0f, 1f)) * _e652) * _e652) * clamp((_e631 * 12f), 0f, 1f));
let _e658 = dcRing_f((&param_56), (&param_57), (&param_58), (&param_59));
let _e659 = bend;
bend = (_e659 + _e658);
}
if ((_e550 < 0f) && _e608) {
let _e664 = vec2<f32>((_e531 * _e600), _e600);
param_60 = ((_e664 * vec2<f32>(1.4f, 5f)) + vec2<f32>((90f + (0.5f * _e541)), 50f));
let _e670 = noise_f((&param_60));
param_61 = ((_e664 * vec2<f32>(1.1f, 4f)) + vec2<f32>(30f, (80f - (0.6f * _e541))));
let _e676 = noise_f((&param_61));
let _e681 = bend;
bend = (_e681 - (((vec2<f32>(_e670, _e676) - vec2<f32>(0.5f, 0.5f)) * _e550) * vec2<f32>(0.07f, 0.17f)));
}
let _e683 = bend;
let _e684 = length(_e683);
dcFive = vec3<f32>(0f, 0f, 0f);
dcAir = vec3<f32>(0f, 0f, 0f);
let _e686 = (vec2<f32>(_e531, _e539) - _e683);
param_62 = _e686;
param_63 = _e595;
param_64 = _e600;
let _e688 = dcPos[1i];
param_65 = _e688;
let _e690 = dcCol[1i];
param_66 = _e690;
dcLamp_f((&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
param_67 = _e686;
param_68 = _e595;
param_69 = _e600;
let _e692 = dcPos[2i];
param_70 = _e692;
let _e694 = dcCol[2i];
param_71 = _e694;
dcLamp_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
param_72 = _e686;
param_73 = _e595;
param_74 = _e600;
let _e696 = dcPos[3i];
param_75 = _e696;
let _e698 = dcCol[3i];
param_76 = _e698;
dcLamp_f((&param_72), (&param_73), (&param_74), (&param_75), (&param_76));
param_77 = _e686;
param_78 = _e595;
param_79 = _e600;
let _e700 = dcPos[4i];
param_80 = _e700;
let _e702 = dcCol[4i];
param_81 = _e702;
dcLamp_f((&param_77), (&param_78), (&param_79), (&param_80), (&param_81));
param_82 = _e686;
param_83 = _e595;
param_84 = _e600;
let _e704 = dcPos[5i];
param_85 = _e704;
let _e706 = dcCol[5i];
param_86 = _e706;
dcLamp_f((&param_82), (&param_83), (&param_84), (&param_85), (&param_86));
let _e707 = dcFive;
param_87 = _e686;
param_88 = _e595;
param_89 = _e600;
let _e709 = dcPos[0i];
param_90 = _e709;
let _e711 = dcCol[0i];
param_91 = _e711;
dcLamp_f((&param_87), (&param_88), (&param_89), (&param_90), (&param_91));
let _e712 = dcAir;
let _e713 = (_e712 + _e592);
phi_5518_ = vec3<f32>(0f, 0f, 0f);
phi_5513_ = 1f;
phi_5498_ = 1.25f;
phi_5497_ = 0i;
loop {
let _e715 = phi_5518_;
let _e717 = phi_5513_;
let _e719 = phi_5498_;
let _e721 = phi_5497_;
phi_5774_ = _e715;
phi_5765_ = _e717;
if (_e721 < 8i) {
let _e723 = f32(_e721);
let _e724 = (_e719 > _e600);
if _e724 {
let _e726 = bend[0u];
phi_5499_ = (_e531 + _e726);
} else {
phi_5499_ = _e531;
}
let _e729 = phi_5499_;
if _e724 {
let _e731 = bend[1u];
phi_5500_ = (_e539 + _e731);
} else {
phi_5500_ = _e539;
}
let _e734 = phi_5500_;
let _e735 = (_e595 / _e719);
let _e736 = (_e729 + _e735);
let _e737 = (_e736 * _e719);
let _e740 = abs((0.62f + (_e734 * _e719)));
let _e741 = select(1f, 0.7f, _e724);
let _e744 = given.uSpace;
let _e746 = ((_e719 * 0.012f) * (1f + _e744));
phi_5611_ = _e746;
if _e575 {
phi_5611_ = (1f - ((1f - _e746) * exp(((-(_e719) * _e719) * ((0.04f * _e559) + (0.006f * _e545))))));
}
let _e758 = phi_5611_;
let _e760 = ((_e551 > 0f) && _e724);
phi_1346_ = _e760;
if _e760 {
phi_1346_ = (_e600 > (_e719 * 0.7518797f));
}
let _e764 = phi_1346_;
phi_5538_ = _e715;
phi_5533_ = _e717;
if _e764 {
let _e767 = vec2<f32>(((_e531 * _e600) + _e595), _e600);
w_3 = _e767;
param_92 = ((_e767 * 2.6f) + vec2<f32>(40f, 40f));
let _e770 = noise_f((&param_92));
param_93 = (_e767 * vec2<f32>(24f, 18f));
let _e773 = noise_f((&param_93));
param_94 = (_e767 * 70f);
let _e777 = noise_f((&param_94));
let _e782 = mix((((0.4f * _e770) + (0.3f * _e773)) + (0.3f * _e777)), 0.5f, clamp((_e600 * 0.08f), 0f, 1f));
let _e784 = w_3[0u];
param_95 = vec3<f32>(_e784, 0f, _e600);
param_96 = _e707;
let _e786 = dcLight_f((&param_95), (&param_96));
param_97 = mix(vec3<f32>(0.4f, 0.28f, 0.17f), vec3<f32>(0.9f, 0.78f, 0.6f), vec3(_e782));
param_98 = _e782;
let _e792 = dcStone_f((&param_97), (&param_98));
let _e797 = (_e717 * _e551);
if _e575 {
phi_5519_ = (1f - exp(((-(_e600) * _e600) * ((0.04f * _e559) + (0.006f * _e545)))));
} else {
phi_5519_ = 0f;
}
let _e812 = phi_5519_;
phi_5538_ = ((_e715 + ((((_e713 + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e797) * _e684) * 4f)) + (mix(((((_e786 * 1.3f) + (_e592 * 0.35f)) * _e792) * (0.25f + (0.9f * _e782))), _e713, vec3(_e812)) * _e797));
phi_5533_ = (_e717 * (1f - _e551));
}
let _e820 = phi_5538_;
let _e822 = phi_5533_;
param_99 = _e737;
param_100 = _e719;
let _e823 = dcRoof_f((&param_99), (&param_100));
phi_5625_ = _e820;
phi_5539_ = _e822;
if (_e740 > _e823) {
phi_5527_ = 1.95f;
phi_5526_ = 1f;
phi_5525_ = 0i;
loop {
let _e826 = phi_5527_;
let _e828 = phi_5526_;
let _e830 = phi_5525_;
local_14 = _e828;
local_15 = _e828;
local_16 = _e828;
local_17 = _e828;
local_18 = _e826;
local_19 = _e828;
local_20 = _e828;
local_21 = _e828;
local_22 = _e828;
if (_e830 < 2i) {
if _e724 {
phi_5787_ = ((_e826 + 0.62f) / max(-(_e734), 0.02f));
} else {
phi_5787_ = ((_e826 - 0.62f) / max(_e734, 0.02f));
}
let _e840 = phi_5787_;
let _e841 = clamp(_e840, 0.5f, 11f);
param_101 = ((_e729 * _e841) + _e595);
param_102 = _e841;
let _e844 = dcRoof_f((&param_101), (&param_102));
local_27 = _e844;
local_28 = _e841;
continue;
} else {
break;
}
continuing {
let _e1939 = local_27;
phi_5527_ = _e1939;
let _e1942 = local_28;
phi_5526_ = _e1942;
phi_5525_ = (_e830 + 1i);
}
}
let _e847 = local_14;
let _e849 = ((_e729 * _e847) + _e595);
let _e851 = local_15;
let _e852 = vec2<f32>(_e849, _e851);
param_103 = (_e852 * 3.1f);
let _e854 = noise_f((&param_103));
param_104 = (_e852 * 23f);
let _e857 = noise_f((&param_104));
let _e859 = local_16;
let _e866 = local_17;
let _e868 = mix(((_e854 * 0.6f) + (mix(_e857, 0.5f, clamp((_e859 * 0.14f), 0f, 1f)) * 0.5f)), 0.5f, (_e866 * 0.06f));
let _e869 = dcPos[0i];
let _e871 = (_e852 - _e869.xz);
d = _e871;
let _e873 = d[0u];
let _e875 = d[1u];
param_105 = vec2<f32>((atan2(_e873, max(-(_e875), 0.05f)) * 15f), (length(_e871) * 0.4f));
let _e883 = noise_f((&param_105));
let _e888 = local_18;
let _e891 = local_19;
param_106 = vec3<f32>(_e849, (_e888 - 0.3f), _e891);
param_107 = _e707;
let _e893 = dcLight_f((&param_106), (&param_107));
param_108 = mix(vec3<f32>(0.42f, 0.25f, 0.13f), vec3<f32>(0.85f, 0.75f, 0.6f), vec3(_e868));
param_109 = _e868;
let _e899 = dcStone_f((&param_108), (&param_109));
let _e901 = ((((_e893 * (0.35f + (0.65f * smoothstep(0.2f, 0.7f, _e883)))) * smoothstep(0.15f, 0.85f, _e868)) * _e899) * 0.7f);
phi_5534_ = _e901;
if _e575 {
param_110 = vec3<f32>(0.5f, 0.42f, 0.34f);
param_111 = _e868;
let _e904 = dcStone_f((&param_110), (&param_111));
let _e908 = local_20;
let _e911 = local_21;
phi_5534_ = mix((_e901 + (((_e592 * 0.5f) * _e868) * _e904)), _e713, vec3((1f - exp(((-(_e908) * _e911) * ((0.05f * _e559) + (0.008f * _e545)))))));
}
let _e922 = phi_5534_;
let _e927 = local_22;
phi_5625_ = (_e820 + (((_e922 + (vec3<f32>(0.005f, 0.007f, 0.01f) * _e868)) + ((_e713 * _e927) * 0.012f)) * (_e822 * _e741)));
phi_5539_ = 0f;
}
let _e934 = phi_5625_;
let _e936 = phi_5539_;
if (_e936 <= 0f) {
phi_5774_ = _e934;
phi_5765_ = _e936;
break;
}
let _e938 = (_e721 < 2i);
if _e938 {
phi_5549_ = 0.14f;
} else {
phi_5549_ = select(0.066f, 0.095f, (_e721 < 5i));
}
let _e942 = phi_5549_;
let _e949 = ((_e942 / _e719) * exp2((-(select(2f, 1.1f, (_e568 > 0f))) * _e568)));
let _e951 = floor((_e736 / _e949));
param_112 = vec2<f32>(_e951, (_e723 + 3f));
let _e954 = hash21_f((&param_112));
let _e958 = fract(((_e954 * 91.7f) + (_e951 * 0.618f)));
let _e960 = (0.5f * _e958);
let _e962 = (((_e951 + 0.25f) + _e960) * _e949);
let _e967 = (_e719 * (1f + (0.18f * fract((_e954 * 17.3f)))));
let _e968 = (_e962 * _e719);
let _e973 = (0.5f * sin(((_e968 * 1.7f) + (_e723 * 2.3f))));
let _e977 = abs((0.62f + (_e734 * _e967)));
let _e996 = (_e977 - _e823);
let _e997 = (_e996 + min(((((0.08f + (((1.1f * _e958) * _e958) * _e958)) + (0.4f * fract((_e954 * 41f)))) * (_e973 + 0.85f)) * (((1f + (0.35f * _e570)) + (0.3f * _e563)) + (0.5f * _e565))), 1.75f));
phi_5556_ = _e962;
if (_e565 > 0f) {
phi_5556_ = (_e962 + ((_e565 * _e949) * ((0.2f * sin(((_e997 * 6f) + (_e954 * 40f)))) + (0.08f * sin(((_e997 * 17f) + (_e958 * 50f)))))));
}
let _e1014 = phi_5556_;
let _e1022 = (((_e954 < (select(0.55f, 0.3f, _e938) + (0.45f * (0.5f + _e973)))) && (_e997 > -0.1f)) && (_e977 < _e823));
phi_1842_ = _e1022;
if _e1022 {
phi_1841_ = _e573;
if !(_e573) {
if (_e997 < 0.09f) {
phi_5558_ = 0.034f;
} else {
let _e1028 = dcPx;
phi_5558_ = (0.011f + (_e1028 * _e719));
}
let _e1032 = phi_5558_;
phi_1841_ = ((abs((_e736 - _e1014)) * _e719) < _e1032);
}
let _e1035 = phi_1841_;
phi_1842_ = _e1035;
}
let _e1037 = phi_1842_;
phi_5752_ = _e934;
phi_5650_ = _e936;
if _e1037 {
param_113 = vec2<f32>((0.5f + ((_e1014 - _e735) * 0.56179774f)), (1f - (_e723 * 0.14285715f)));
let _e1044 = piece_f((&param_113));
pc = _e1044;
let _e1046 = pc[3u];
let _e1047 = clamp(_e1046, 0f, 1f);
let _e1048 = (_e736 - _e1014);
let _e1054 = fract(((_e541 / (26f + (30f * _e958))) + (_e954 * 5f)));
let _e1063 = (((0.0042f + (0.0035f * fract((_e958 * 9.7f)))) + (0.003f * exp((_e996 * 5f)))) / _e967);
let _e1064 = dcPx;
phi_5566_ = _e1063;
phi_5565_ = max(_e1063, (0.5f * _e1064));
if _e573 {
param_114 = vec2<f32>((_e954 * 90f), (_e997 * 7f));
let _e1082 = noise_f((&param_114));
let _e1093 = clamp(_e997, 0f, 1f);
let _e1110 = dcPx;
let _e1112 = min(((_e1063 * ((1f + (3.5f * _e570)) + (_e565 * (((3f * clamp((_e997 * 1.4f), 0f, 1f)) * (0.75f + (0.5f * _e1082))) - 0.5f)))) + ((((((_e563 * (0.11f + (0.15f * _e570))) * _e1093) * (0.4f + (0.6f * _e958))) * (1f + (0.07f * sin(((_e997 * 40f) + (_e954 * 30f)))))) + ((0.05f * _e570) * _e1093)) / _e967)), max(((_e949 * (0.5f - abs((_e960 - 0.25f)))) - ((_e565 * 0.15f) * _e949)), _e1110));
let _e1113 = dcPx;
phi_5566_ = _e1112;
phi_5565_ = max(_e1112, (0.5f * _e1113));
}
let _e1117 = phi_5566_;
let _e1119 = phi_5565_;
let _e1120 = abs(_e1048);
let _e1122 = dcPx;
let _e1128 = dcPx;
let _e1134 = smoothstep(0f, 0.1f, (_e823 - _e977));
let _e1135 = (((clamp((((_e1119 - _e1120) / _e1122) + 0.5f), 0f, 1f) * (_e1117 / _e1119)) * smoothstep(-0.5f, 0.5f, (_e997 / (_e1128 * _e967)))) * _e1134);
let _e1148 = (1f - _e547);
let _e1151 = (((((0.008f + ((0.005f * _e1054) * (1f - smoothstep(0.97f, 1f, _e1054)))) + (0.01f * _e1047)) / _e967) * (1f + (0.7f * _e570))) * (1f - ((0.7f * _e565) * _e1148)));
let _e1152 = dcPx;
let _e1154 = max(_e1151, (0.6f * _e1152));
let _e1160 = (vec2<f32>(_e1048, ((_e997 / _e967) + (_e1151 * 0.7f))) / vec2(_e1154));
q_4 = _e1160;
let _e1162 = q_4[1u];
let _e1167 = length((_e1160 * vec2<f32>(1f, select(1f, 0.75f, (_e1162 > 0f)))));
let _e1170 = dcPx;
let _e1173 = clamp(((((1f - _e1167) * _e1154) / _e1170) + 0.5f), 0f, 1f);
phi_5570_ = _e1119;
phi_5568_ = _e1135;
if (_e558 < 0f) {
let _e1187 = dcPx;
let _e1191 = min(max((((0.009f + (0.008f * _e958)) * (1f + (2f * _e570))) / _e967), (0.7f * _e1187)), (0.020000001f / _e967));
let _e1195 = dcPx;
let _e1202 = -(_e558);
phi_5570_ = mix(_e1119, max(_e1191, _e1119), _e1202);
phi_5568_ = mix(_e1135, ((clamp((((_e1191 - length(vec2<f32>(_e1048, ((fract((max(_e997, 0f) * 20f)) - 0.5f) * (0.05f / _e967))))) / _e1195) + 0.5f), 0f, 1f) * smoothstep(-0.01f, 0.01f, _e997)) * _e1134), _e1202);
}
let _e1207 = phi_5570_;
let _e1209 = phi_5568_;
phi_5585_ = vec3<f32>(0f, 0f, 0f);
if ((_e1209 + _e1173) > 0.004f) {
param_115 = vec3<f32>(_e968, _e977, _e967);
param_116 = _e707;
let _e1213 = dcLight_f((&param_115), (&param_116));
phi_5585_ = _e1213;
}
let _e1215 = phi_5585_;
let _e1217 = clamp((_e1048 / _e1207), -1f, 1f);
phi_5640_ = _e934;
phi_5638_ = _e936;
phi_5634_ = _e1215;
if (_e1209 > 0.004f) {
let _e1219 = (_e1217 * _e1217);
let _e1223 = dcPos[0i][0u];
if _e573 {
param_117 = vec2<f32>(((_e1217 * 2.2f) + (_e954 * 90f)), ((_e977 * 5f) + (_e954 * 30f)));
let _e1236 = noise_f((&param_117));
phi_5572_ = ((2.4f * _e1236) - 1.4f);
} else {
phi_5572_ = sin(((_e977 * 70f) + (_e954 * 40f)));
}
let _e1244 = phi_5572_;
let _e1249 = fract((_e954 * 7.7f));
let _e1253 = mix(vec3<f32>(1f, 0.95f, 0.86f), vec3<f32>(0.85f, 0.5f, 0.25f), vec3((smoothstep(0.6f, 1f, _e1249) * 0.7f)));
param_118 = mix(_e1253, (_e1253 * vec3<f32>(0.42f, 0.28f, 0.18f)), vec3(_e565));
param_119 = (0.55f + (0.45f * _e1249));
let _e1259 = dcStone_f((&param_118), (&param_119));
phi_5587_ = _e1215;
if (_e545 > 0f) {
phi_5587_ = (_e1215 + (_e592 * (0.05f + ((0.75f * _e1217) * _e1217))));
}
let _e1267 = phi_5587_;
let _e1277 = max(_e997, 0f);
let _e1284 = given.uEnergy;
phi_5640_ = (_e934 + (mix(((_e1259 * (((_e1267 * (((0.4f + _e1219) + ((0.5f * sign((_e1223 - _e968))) * _e1217)) * (0.85f + (0.2f * _e1244)))) * 1.8f) + (vec3<f32>(0.024f, 0.031f, 0.04f) * (0.3f + ((1.2f * _e1217) * _e1217))))) + (((_e1044.xyz * exp((_e1277 * -7f))) * 0.35f) * (0.4f + _e1284))), _e713, vec3(_e758)) * ((_e936 * _e1209) * _e741)));
phi_5638_ = (_e936 * (1f - (_e1209 * (1f - ((0.55f * max(_e554, 0f)) * (1f - _e1219))))));
phi_5634_ = _e1267;
}
let _e1302 = phi_5640_;
let _e1304 = phi_5638_;
let _e1306 = phi_5634_;
phi_5753_ = _e1302;
phi_5651_ = _e1304;
if (_e1167 < 4f) {
let _e1309 = pc[3u];
let _e1315 = given.uEnergy;
let _e1317 = (mix(vec3<f32>(1f, 1f, 1f), (_e1044.xyz / vec3(max(_e1309, 0.05f))), vec3<f32>(0.7f, 0.7f, 0.7f)) * (0.4f + _e1315));
let _e1318 = (_e1160 - vec2<f32>(0.3f, -0.35f));
let _e1319 = (_e1160 - vec2<f32>(-0.3f, 0.4f));
let _e1320 = dot(_e1318, _e1318);
let _e1324 = dot(_e1319, _e1319);
let _e1329 = (exp((_e1320 * -6f)) + (0.7f * exp((_e1324 * -22f))));
phi_5636_ = _e1047;
phi_5635_ = _e1317;
if (_e547 > 0f) {
param_120 = (fract((_e954 * 23f)) * 3f);
let _e1334 = kindColour_f((&param_120));
let _e1339 = given.uLevel;
phi_5636_ = max(_e1047, (_e547 * ((0.2f + (0.25f * _e1339)) + (0.15f * sin(((_e541 * 0.4f) + (_e954 * 70f)))))));
phi_5635_ = mix(_e1317, _e1334, vec3((0.8f * _e547)));
}
let _e1351 = phi_5636_;
let _e1353 = phi_5635_;
let _e1364 = ((_e1148 * step(0.93f, fract((_e954 * 5.3f)))) * (0.5f + (0.5f * sin(((_e541 * 0.3f) + (_e954 * 60f))))));
let _e1382 = given.uKeys;
let _e1393 = (_e1304 * (1f - (_e1173 * 0.9f)));
phi_5753_ = ((_e1302 + ((((_e1306 * (0.2f + (4f * _e1329))) + ((((_e1353 * _e1351) + ((vec3<f32>(1f, 0.8f, 0.5f) * _e1364) * 0.5f)) * (0.12f + (1.7f * _e1329))) * (1f + _e547))) + ((vec3<f32>(0.012f, 0.018f, 0.026f) * (0.5f + (8f * _e1329))) * (1f + (2f * _e1382)))) * ((_e1304 * _e1173) * _e741))) + (((((_e1353 * (_e1393 * _e741)) * ((_e1351 * 0.09f) + (_e1364 * 0.04f))) * exp((_e1167 * -1.2f))) * (1f - smoothstep(2.5f, 4f, _e1167))) * (1f - smoothstep(0.02f, 0.034f, (_e1120 * _e719)))));
phi_5651_ = _e1393;
}
let _e1413 = phi_5753_;
let _e1415 = phi_5651_;
phi_5752_ = _e1413;
phi_5650_ = _e1415;
}
let _e1417 = phi_5752_;
let _e1419 = phi_5650_;
phi_5751_ = _e1417;
phi_5649_ = _e1419;
phi_5648_ = 0i;
loop {
let _e1421 = phi_5751_;
let _e1423 = phi_5649_;
let _e1425 = phi_5648_;
local_25 = _e1421;
local_26 = _e1423;
local_23 = _e1423;
local_31 = _e1421;
local_32 = _e1423;
let _e1428 = given.uOwn[6i];
if (_e1425 < select(1i, 2i, (_e1428 > 0f))) {
if (_e721 == 3i) {
phi_5670_ = vec3<f32>(-2.13f, 0.19f, 0f);
} else {
if (_e721 == 4i) {
phi_5669_ = vec3<f32>(2.92f, 0.23f, 0f);
} else {
if (_e721 == 5i) {
phi_5668_ = vec3<f32>(1.41f, 0.18f, 0f);
} else {
phi_5668_ = select(vec3<f32>(2.85f, 0.21f, 0f), vec3<f32>(0.094f, 0.19f, 0.39f), vec3((_e721 == 6i)));
}
let _e1439 = phi_5668_;
phi_5669_ = _e1439;
}
let _e1441 = phi_5669_;
phi_5670_ = _e1441;
}
let _e1443 = phi_5670_;
C = _e1443;
let _e1444 = (_e723 + 1f);
if (_e1428 < 0f) {
let _e1449 = C[1u];
C[1u] = (_e1449 * (1f + (0.999f * _e1428)));
}
let _e1451 = (_e1425 > 0i);
phi_5685_ = _e1444;
if _e1451 {
let _e1453 = (0.37f * _e723);
let _e1455 = floor(((_e737 * 0.43478262f) + _e1453));
param_121 = (_e1455 + (_e723 * 7f));
let _e1459 = hash11_f((&param_121));
param_122 = (_e1455 + (_e723 * 3f));
let _e1467 = hash11_f((&param_122));
C = vec3<f32>(((((_e1455 + 0.3f) + (0.4f * _e1459)) - _e1453) * 2.3f), ((0.34f * _e1428) * (0.4f + (0.6f * _e1467))), 0f);
phi_5685_ = (_e1444 + (_e1455 + 20f));
}
let _e1475 = phi_5685_;
let _e1477 = C[0u];
let _e1479 = abs((_e737 - _e1477));
let _e1480 = (_e721 > 2i);
phi_2613_ = _e1480;
if !(_e1480) {
phi_2613_ = (_e1451 && (_e721 > 0i));
}
let _e1485 = phi_2613_;
phi_2621_ = _e1485;
if _e1485 {
let _e1487 = C[1u];
phi_2621_ = (_e1479 < (_e1487 * 2.5f));
}
let _e1491 = phi_2621_;
phi_2635_ = _e1491;
if _e1491 {
let _e1493 = C[2u];
let _e1494 = (_e1493 == 0f);
phi_2634_ = _e1494;
if !(_e1494) {
let _e1496 = C[2u];
phi_2634_ = (_e740 < _e1496);
}
let _e1499 = phi_2634_;
phi_2635_ = _e1499;
}
let _e1501 = phi_2635_;
phi_5813_ = _e1421;
phi_5795_ = _e1423;
if _e1501 {
let _e1503 = C[0u];
param_123 = vec2<f32>((_e740 * 2.1f), (_e1475 + (0.5f * sign((_e737 - _e1503)))));
let _e1509 = noise_f((&param_123));
let _e1512 = C[0u];
param_124 = vec2<f32>((_e740 * 8f), ((_e1475 + 7.5f) + (0.5f * sign((_e737 - _e1512)))));
let _e1518 = noise_f((&param_124));
let _e1520 = (_e1509 + (0.2f * _e1518));
let _e1522 = C[2u];
if (_e1522 > 0f) {
let _e1525 = C[1u];
let _e1534 = C[2u];
phi_5687_ = ((_e1525 * ((0.35f + (0.5f * _e1520)) + (1.3f * exp((_e740 * -9f))))) * sqrt(clamp(((1f - (_e740 / _e1534)) * 2.2f), 0f, 1f)));
} else {
let _e1542 = C[1u];
phi_5687_ = (_e1542 * (((0.2f + (0.75f * _e1520)) + (0.7f * exp((_e740 * -4f)))) + (1.3f * exp(((_e740 - _e823) * 2.5f)))));
}
let _e1557 = phi_5687_;
let _e1559 = dcPx;
let _e1566 = (clamp((((_e1557 - _e1479) / (_e1559 * _e719)) + 0.5f), 0f, 1f) * smoothstep(0f, 0.5f, (_e823 - _e740)));
phi_5814_ = _e1421;
phi_5796_ = _e1423;
if (_e1566 > 0f) {
let _e1568 = C[0u];
let _e1572 = clamp(((_e737 - _e1568) / max(_e1557, 0.001f)), -1f, 1f);
let _e1573 = asin(_e1572);
param_125 = vec2<f32>(((_e1573 * 4f) + (_e1475 * 9f)), (_e740 * 2f));
let _e1579 = noise_f((&param_125));
param_126 = vec2<f32>((_e1573 * 11f), ((_e740 * 5f) + _e1475));
let _e1585 = noise_f((&param_126));
let _e1587 = ((_e1579 * 0.6f) + (_e1585 * 0.4f));
let _e1595 = vec3<f32>(_e1572, ((_e1587 - 0.5f) * 0.8f), -(sqrt(max((1f - (_e1572 * _e1572)), 0f))));
let _e1596 = C[0u];
let _e1597 = vec3<f32>(_e1596, _e740, _e719);
let _e1598 = dcPos[0i];
param_127 = _e1598;
let _e1599 = dcCol[0i];
param_128 = _e1599;
param_129 = _e1597;
param_130 = _e1595;
let _e1600 = dcSide_f((&param_127), (&param_128), (&param_129), (&param_130));
let _e1601 = dcPos[1i];
param_131 = _e1601;
let _e1602 = dcCol[1i];
param_132 = _e1602;
param_133 = _e1597;
param_134 = _e1595;
let _e1603 = dcSide_f((&param_131), (&param_132), (&param_133), (&param_134));
let _e1604 = dcPos[2i];
param_135 = _e1604;
let _e1605 = dcCol[2i];
param_136 = _e1605;
param_137 = _e1597;
param_138 = _e1595;
let _e1606 = dcSide_f((&param_135), (&param_136), (&param_137), (&param_138));
let _e1608 = dcPos[3i];
param_139 = _e1608;
let _e1609 = dcCol[3i];
param_140 = _e1609;
param_141 = _e1597;
param_142 = _e1595;
let _e1610 = dcSide_f((&param_139), (&param_140), (&param_141), (&param_142));
let _e1612 = dcPos[4i];
param_143 = _e1612;
let _e1613 = dcCol[4i];
param_144 = _e1613;
param_145 = _e1597;
param_146 = _e1595;
let _e1614 = dcSide_f((&param_143), (&param_144), (&param_145), (&param_146));
let _e1616 = dcPos[5i];
param_147 = _e1616;
let _e1617 = dcCol[5i];
param_148 = _e1617;
param_149 = _e1597;
param_150 = _e1595;
let _e1618 = dcSide_f((&param_147), (&param_148), (&param_149), (&param_150));
let _e1621 = (_e1600 + (((((_e1603 + _e1606) + _e1610) + _e1614) + _e1618) * 0.6f));
phi_5715_ = _e1621;
if (_e545 > 0f) {
phi_5715_ = (_e1621 + (_e592 * (0.03f + (((0.5f * _e1572) * _e1572) * _e1587))));
}
let _e1630 = phi_5715_;
param_151 = mix(vec3<f32>(0.45f, 0.27f, 0.15f), vec3<f32>(0.95f, 0.84f, 0.68f), vec3(_e1587));
param_152 = _e1587;
let _e1633 = dcStone_f((&param_151), (&param_152));
phi_5814_ = (_e1421 + (mix((((_e1630 * _e1633) * 1.3f) + (vec3<f32>(0.004f, 0.0055f, 0.008f) * _e1587)), _e713, vec3(_e758)) * ((_e1423 * _e1566) * _e741)));
phi_5796_ = (_e1423 * (1f - _e1566));
}
let _e1647 = phi_5814_;
let _e1649 = phi_5796_;
phi_5813_ = _e1647;
phi_5795_ = _e1649;
}
let _e1651 = phi_5813_;
let _e1653 = phi_5795_;
local_29 = _e1651;
local_30 = _e1653;
continue;
} else {
break;
}
continuing {
let _e1980 = local_29;
phi_5751_ = _e1980;
let _e1983 = local_30;
phi_5649_ = _e1983;
phi_5648_ = (_e1425 + 1i);
}
}
let _e1656 = local_23;
if (_e1656 < 0.02f) {
let _e2002 = local_31;
phi_5774_ = _e2002;
let _e2005 = local_32;
phi_5765_ = _e2005;
break;
}
continue;
} else {
break;
}
continuing {
let _e1924 = local_25;
phi_5518_ = _e1924;
let _e1927 = local_26;
phi_5513_ = _e1927;
phi_5498_ = (_e719 * 1.32f);
phi_5497_ = (_e721 + 1i);
}
}
let _e1661 = phi_5774_;
let _e1663 = phi_5765_;
phi_5775_ = _e1661;
if (_e1663 > 0.02f) {
let _e1665 = (11f > _e600);
let _e1667 = bend[0u];
let _e1668 = select(0f, 1f, _e1665);
let _e1672 = (((_e531 + (_e1667 * _e1668)) * 11f) + _e595);
let _e1674 = bend[1u];
let _e1679 = abs((0.62f + ((_e539 + (_e1674 * _e1668)) * 11f)));
param_153 = vec3<f32>(_e1672, _e1679, 10f);
param_154 = _e707;
let _e1682 = dcLight_f((&param_153), (&param_154));
param_155 = vec2<f32>(((_e1672 * 1.3f) + (0.3f * sin((_e1679 * 4f)))), (_e1679 * 1.5f));
let _e1691 = noise_f((&param_155));
let _e1695 = ((_e713 * 0.3f) + ((_e1682 * vec3<f32>(0.5f, 0.38f, 0.26f)) * (0.1f + (0.5f * _e1691))));
phi_5771_ = _e1695;
if ((_e545 + _e559) > 0f) {
let _e1698 = dcDay_f();
phi_5771_ = mix(_e1695, (((((_e1698 * 1.5f) * _e545) * (0.45f + (0.75f * exp((((1.5f - _e1672) * (_e1672 - 1.5f)) * 0.05f))))) + _e592) * (1f - (0.4f * clamp(((_e1679 * 0.4f) - 0.2f), 0f, 1f)))), vec3(max(_e545, (0.9f * _e559))));
}
let _e1721 = phi_5771_;
phi_5770_ = _e1721;
phi_5767_ = 0i;
loop {
let _e1723 = phi_5770_;
let _e1725 = phi_5767_;
local_24 = _e1723;
if (_e1725 < 2i) {
let _e1727 = f32(_e1725);
let _e1729 = (1.5f - (0.6f * _e1727));
let _e1731 = ((_e1672 / _e1729) + 0.37f);
let _e1732 = floor(_e1731);
param_156 = ((_e1732 + (50f * _e1727)) + 3f);
let _e1736 = hash11_f((&param_156));
let _e1741 = (((fract(_e1731) - 0.3f) - (0.4f * _e1736)) * _e1729);
param_157 = vec2<f32>((_e1679 * 2.6f), _e1732);
let _e1757 = noise_f((&param_157));
let _e1760 = ((0.04f + (0.13f * fract((_e1736 * 7.7f)))) * (((0.5f + (0.8f * exp((_e1679 * -5f)))) + exp(((_e1679 - 1.9f) * 2.5f))) + (0.8f * _e1757)));
let _e1763 = dcPx;
let _e1775 = given.uOwn[6i];
let _e1785 = dcPos[0i][0u];
param_158 = vec3<f32>(_e1672, _e1679, 9f);
param_159 = _e707;
let _e1795 = dcLight_f((&param_158), (&param_159));
local_33 = mix(_e1723, ((_e1723 * (0.22f + (0.3f * f32((1i - _e1725))))) + (((_e1795 * vec3<f32>(0.9f, 0.7f, 0.45f)) * smoothstep(0.3f, 1f, ((_e1741 / _e1760) * sign((_e1785 - _e1672))))) * 0.35f)), vec3(((((clamp((((_e1760 - abs(_e1741)) / (_e1763 * 11f)) + 0.5f), 0f, 1f) * (1f - smoothstep(1.5f, 2f, _e1679))) * step(0.25f, _e1736)) * (1f + min(_e1775, 0f))) * (1f - (0.85f * _e559)))));
continue;
} else {
break;
}
continuing {
let _e2009 = local_33;
phi_5770_ = _e2009;
phi_5767_ = (_e1725 + 1i);
}
}
let _e1812 = local_24;
phi_5775_ = (_e1661 + ((_e1812 + (_e713 * (exp((_e1679 * -40f)) * 0.6f))) * (_e1663 * select(1f, 0.7f, _e1665))));
}
let _e1817 = phi_5775_;
phi_5776_ = _e1817;
if _e608 {
let _e1821 = exp(((1f - _e600) * 0.9f));
param_160 = (vec2<f32>((_e531 * _e600), _e600) * 5f);
let _e1829 = noise_f((&param_160));
phi_5776_ = (((_e1817 * (1f - (0.35f * _e1821))) + ((vec3<f32>(0.002f, 0.008f, 0.01f) * _e1821) * (0.4f + _e1829))) + ((((_e713 + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e684) * 5f) * (1f - _e551)));
}
let _e1840 = phi_5776_;
let _e1842 = given.uMic;
phi_5779_ = _e1840;
if (_e1842 > 0f) {
let _e1847 = abs((_e539 + 0.05f));
param_161 = vec2<f32>(((_e531 * 5f) + (_e541 * 0.1f)), (_e539 * 14f));
let _e1857 = noise_f((&param_161));
phi_5779_ = (_e1840 + ((((_e713 + vec3<f32>(0.02f, 0.02f, 0.02f)) * _e1842) * exp((_e1847 * -22f))) * (0.3f + _e1857)));
}
let _e1862 = phi_5779_;
let _e1866 = mix(0.28f, -0.214f, clamp(((_e603 * _e603) * 14f), 0f, 1f));
let _e1869 = (_e602 * (1f - smoothstep(0.35f, 0.65f, _e603)));
phi_5778_ = _e1862;
if (_e1869 > 0.01f) {
phi_5780_ = _e1862;
phi_5777_ = 0i;
loop {
let _e1875 = phi_5780_;
let _e1877 = phi_5777_;
local_35 = _e1875;
if (_e1877 < 2i) {
let _e1879 = (_e1877 == 0i);
if _e1879 {
phi_5781_ = _e1866;
} else {
phi_5781_ = (-0.428f - _e1866);
}
let _e1882 = phi_5781_;
let _e1883 = (_e539 - _e1882);
if (_e1883 > 0f) {
phi_5782_ = ((_e1883 * 0.006f) / (0.006f + (0.12f * _e603)));
} else {
phi_5782_ = _e1883;
}
let _e1888 = phi_5782_;
let _e1890 = length(vec2<f32>((_e531 - (_e606 * 1.3f)), _e1888));
let _e1893 = given.uKind[4i];
local_34 = (_e1875 + (((mix(vec3<f32>(1f, 0.9f, 0.75f), _e1893, vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1869) * select(0.5f, 1f, _e1879)) * ((2f * (1f - smoothstep(0.005f, 0.008f, _e1890))) + ((0.00035f / (0.0007f + ((_e1890 * _e1890) * 3f))) * (1f - smoothstep(0.1f, 0.3f, _e1890))))));
continue;
} else {
break;
}
continuing {
let _e2017 = local_34;
phi_5780_ = _e2017;
phi_5777_ = (_e1877 + 1i);
}
}
let _e2023 = local_35;
phi_5778_ = _e2023;
}
let _e1913 = phi_5778_;
let _e1915 = given.uTone;
param_162 = (_e1913 * (1.1f + (0.5f * _e1915)));
let _e1919 = screenOf_f((&param_162));
return _e1919;
}
fn dcSet_f() {
var param_163: vec3<f32>;
var phi_5490_: i32;
let _e409 = given.uRes[1u];
dcPx = (1f / _e409);
let _e412 = given.uCue;
dcCue = ((4f * _e412) * (1f - _e412));
let _e417 = given.uLevel;
let _e421 = given.uLow;
let _e423 = ((0.7f + (0.2f * _e417)) + (0.4f * _e421));
let _e425 = given.uTime;
let _e430 = dcCue;
dcPos[0i] = vec3<f32>(((2.3f + (0.35f * sin((_e425 * 0.031f)))) - (1.5f * _e430)), 0.9f, 7.6f);
param_163 = vec3<f32>(1f, 0.68f, 0.34f);
let _e435 = dcLampHue_f((&param_163));
let _e442 = given.uOwn[2i];
let _e444 = max(-(_e442), 0f);
dcCol[0i] = (((_e435 * ((2.6f + (1.3f * _e423)) + _e412)) * (1f - (0.94f * _e444))) * (1f - (0.5f * max(_e442, 0f))));
dcPos[1i] = vec3<f32>(-3.6f, 0.7f, 7.8f);
dcPos[2i] = vec3<f32>(4.4f, 0.6f, 5.4f);
dcPos[3i] = vec3<f32>(-1.1f, 0.9f, 9.4f);
dcPos[4i] = vec3<f32>(-2.1f, 1f, 4.3f);
let _e458 = given.uLoop;
dcPos[5i] = vec3<f32>(((_e458 - 0.5f) * 4f), 0.5f, 4f);
let _e464 = given.uEnergy;
let _e470 = given.uVar;
phi_5490_ = 1i;
loop {
let _e476 = phi_5490_;
if (_e476 < 6i) {
let _e481 = given.uKind[(_e476 - 1i)];
dcCol[_e476] = (((vec3<f32>(0.35f, 0.28f, 0.19f) + (_e481 * 0.65f)) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e481 * 0.6f))) * ((((0.4f + _e464) * _e423) * 1.3f) * (1f - ((0.75f * _e444) * (1f - _e470)))));
continue;
} else {
break;
}
continuing {
phi_5490_ = (_e476 + 1i);
}
}
let _e491 = given.uDrone;
let _e493 = dcCol[1i];
dcCol[1i] = (_e493 * _e491);
let _e496 = given.uPad;
let _e498 = dcCol[2i];
dcCol[2i] = (_e498 * _e496);
let _e501 = given.uTexture;
let _e503 = dcCol[3i];
dcCol[3i] = (_e503 * _e501);
let _e506 = given.uPhrase;
let _e508 = dcCol[4i];
dcCol[4i] = (_e508 * _e506);
let _e511 = given.uHits;
let _e514 = dcCol[5i];
dcCol[5i] = (_e514 * (_e511 * 0.4f));
return;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var phi_5881_: vec3<f32>;
var phi_5880_: vec3<f32>;
dcSet_f();
let _e410 = given.uVar;
phi_5881_ = vec3<f32>(0f, 0f, 0f);
if (_e410 < 0.5f) {
let _e412 = (*p_5);
param_164 = _e412;
let _e413 = dcCave_f((&param_164));
phi_5881_ = _e413;
}
let _e415 = phi_5881_;
phi_5880_ = _e415;
if (_e410 >= 0.5f) {
let _e417 = (*p_5);
param_165 = _e417;
let _e418 = dcSheet_f((&param_165));
phi_5880_ = _e418;
}
let _e420 = phi_5880_;
return _e420;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e407 = (*a);
let _e408 = cos(_e407);
let _e409 = (*a);
let _e410 = sin(_e409);
return mat2x2<f32>(vec2<f32>(_e408, -(_e410)), vec2<f32>(_e410, _e408));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_166: f32;
var phi_5882_: f32;
let _e410 = given.uStand[0u];
param_166 = _e410;
let _e411 = rot_f((&param_166));
let _e412 = (*p_6);
(*p_6) = (_e411 * _e412);
let _e416 = given.uBend[0u];
if (_e416 > 1.5f) {
let _e418 = (6.2831855f / _e416);
let _e419 = (*p_6);
let _e420 = length(_e419);
if (_e420 > 0.00001f) {
let _e423 = (*p_6)[1u];
let _e425 = (*p_6)[0u];
phi_5882_ = atan2(_e423, _e425);
} else {
phi_5882_ = 0f;
}
let _e428 = phi_5882_;
let _e435 = abs(((_e428 - (floor((_e428 / _e418)) * _e418)) - (3.1415927f / _e416)));
(*p_6) = (vec2<f32>(cos(_e435), sin(_e435)) * _e420);
}
let _e442 = given.uBend[1u];
let _e444 = (*p_6);
let _e445 = (*p_6);
let _e450 = (*p_6);
(*p_6) = (_e450 * max(0.2f, (1f + ((0.55f * _e442) * dot(_e444, _e445)))));
let _e454 = given.uBend[2u];
let _e457 = (*p_6)[1u];
let _e460 = given.uTime;
let _e464 = (*p_6)[1u];
let _e472 = (*p_6)[0u];
let _e477 = (*p_6)[0u];
let _e486 = (*p_6);
(*p_6) = (_e486 + (vec2<f32>((sin(((_e457 * 9f) + (_e460 * 0.53f))) + (0.6f * sin(((_e464 * 21f) - (_e460 * 0.71f))))), (sin(((_e472 * 8f) - (_e460 * 0.47f))) + (0.6f * sin(((_e477 * 19f) + (_e460 * 0.67f)))))) * (0.02f * _e454)));
let _e488 = (*p_6);
let _e491 = given.uStand[3u];
let _e495 = given.uStand;
return ((_e488 / vec2(_e491)) + _e495.yz);
}
fn main_1() {
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: vec3<f32>;
var param_170: vec2<f32>;
var param_171: vec3<f32>;
var param_172: f32;
var param_173: vec3<f32>;
var param_174: vec2<f32>;
var phi_5486_: vec2<f32>;
var phi_5487_: vec3<f32>;
let _e415 = gl_FragCoord_1[0u];
let _e418 = given.uRes[1u];
let _e420 = gl_FragCoord_1[1u];
let _e422 = gl_FragCoord_1;
let _e427 = vec4<f32>(_e415, (_e418 - _e420), _e422.z, _e422.w).xy;
let _e429 = given.uRes;
let _e433 = ((_e427 - (_e429 * 0.5f)) / vec2(_e418));
let _e435 = given.uSize;
let _e438 = (_e433 / vec2((0.5f + _e435)));
let _e440 = given.uWorld;
let _e441 = (_e440 > 0.5f);
phi_5486_ = _e438;
if _e441 {
param_167 = _e438;
let _e442 = worldStand_f((&param_167));
phi_5486_ = _e442;
}
let _e444 = phi_5486_;
param_168 = _e444;
let _e445 = render_f((&param_168));
let _e446 = max(_e445, vec3<f32>(0f, 0f, 0f));
phi_5487_ = _e446;
if _e441 {
param_169 = _e446;
param_170 = _e433;
let _e447 = worldColour_f((&param_169), (&param_170));
phi_5487_ = _e447;
}
let _e449 = phi_5487_;
param_171 = _e449;
let _e451 = given.uHue;
param_172 = _e451;
let _e452 = hueShift_f((&param_171), (&param_172));
param_173 = _e452;
let _e453 = grade_f((&param_173));
let _e455 = given.uTime;
param_174 = (_e427 + vec2((fract(_e455) * 91.7f)));
let _e460 = hash21_f((&param_174));
let _e465 = clamp((_e453 + vec3(((_e460 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e465.x, _e465.y, _e465.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
