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
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e398 = (*p);
(*p) = fract((_e398 * vec2<f32>(105.354f, 406.228f)));
let _e401 = (*p);
let _e402 = (*p);
let _e405 = (*p);
(*p) = (_e405 + vec2(dot(_e401, (_e402 + vec2<f32>(47.04f, 47.04f)))));
let _e409 = (*p)[0u];
let _e411 = (*p)[1u];
return fract((_e409 * _e411));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e398 = (*c);
let _e406 = (*c)[2u];
let _e410 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e398.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e410)) * _e406);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e400 = (*c_1);
let _e405 = (*c_1);
let _e411 = (*c_1)[2u];
let _e413 = (*c_1)[1u];
let _e416 = mix(vec4<f32>(_e400.z, _e400.y, -1f, 0.6666667f), vec4<f32>(_e405.y, _e405.z, 0f, -0.33333334f), vec4(step(_e411, _e413)));
q = _e416;
let _e419 = (*c_1)[0u];
let _e424 = (*c_1)[0u];
let _e429 = q[0u];
let _e430 = (*c_1)[0u];
r = mix(vec4<f32>(_e416.x, _e416.y, _e416.w, _e419), vec4<f32>(_e424, _e416.y, _e416.z, _e416.x), vec4(step(_e429, _e430)));
let _e435 = r[0u];
let _e437 = r[3u];
let _e439 = r[1u];
let _e441 = (_e435 - min(_e437, _e439));
let _e443 = r[2u];
let _e444 = r[3u];
let _e445 = r[1u];
let _e452 = r[0u];
let _e455 = r[0u];
return vec3<f32>(abs((_e443 + ((_e444 - _e445) / ((6f * _e441) + 0.000001f)))), (_e441 / (_e452 + 0.000001f)), _e455);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5778_: bool;
let _e402 = given.uCalm;
let _e403 = (_e402 <= 0f);
phi_5778_ = _e403;
if _e403 {
let _e405 = given.uPull;
phi_5778_ = (_e405 <= 0f);
}
let _e408 = phi_5778_;
if _e408 {
let _e409 = (*c_2);
return _e409;
}
let _e410 = (*c_2);
param = _e410;
let _e411 = gradeToHsv_f((&param));
h = _e411;
let _e413 = given.uArcMid;
let _e415 = given.uArcWide;
let _e417 = h[0u];
let _e425 = h[1u];
let _e428 = h[2u];
param_1 = vec3<f32>(fract((_e413 + (_e415 * sin((6.2831855f * (_e417 - 0.32f)))))), (_e425 * 0.9f), _e428);
let _e430 = gradeToRgb_f((&param_1));
let _e431 = (*c_2);
let _e433 = given.uPull;
(*c_2) = mix(_e431, _e430, vec3(_e433));
let _e436 = (*c_2);
let _e438 = (*c_2);
(*c_2) = mix(_e438, vec3(dot(_e436, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e402));
let _e442 = min(_e402, 0.5f);
let _e443 = (*c_2);
return ((_e443 * (1f - (0.2f * _e442))) + vec3((0.024f * _e442)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e399 = (*turn);
let _e400 = (_e399 * 6.2831855f);
let _e401 = cos(_e400);
let _e402 = (*c_3);
let _e404 = (*c_3);
let _e409 = (*c_3);
return (((_e402 * _e401) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e404) * sin(_e400))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e409)) * (1f - _e401)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e398 = (*c_4);
return dot(_e398, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6922_: f32;
var phi_6923_: vec3<f32>;
var phi_6924_: f32;
let _e402 = (*c_5);
let _e406 = given.uTouch[0u];
(*c_5) = (min(_e402, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e406)));
let _e410 = (*c_5);
let _e413 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e410, vec3((1f + (select(1.1f, 0.7f, (_e413 < 0f)) * _e413)))), vec3<f32>(0f, 0f, 0f));
let _e421 = (*c_5);
param_2 = _e421;
let _e422 = worldLight_f((&param_2));
let _e425 = given.uTouch[3u];
phi_6922_ = _e422;
if (_e425 > 0f) {
let _e427 = (*c_5);
(*c_5) = max((_e427 + vec3((_e425 * (1f - (2f * min(_e422, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e435 = (*c_5);
param_3 = _e435;
let _e436 = worldLight_f((&param_3));
phi_6922_ = _e436;
}
let _e438 = phi_6922_;
let _e440 = given.uToned;
if (_e440 > 0f) {
let _e442 = clamp(_e438, 0f, 1f);
if (_e442 < 0.5f) {
let _e446 = given.uTones[0i];
let _e449 = given.uTones[1i];
phi_6923_ = mix(_e446, _e449, vec3(smoothstep(0f, 0.5f, _e442)));
} else {
let _e455 = given.uTones[1i];
let _e458 = given.uTones[2i];
phi_6923_ = mix(_e455, _e458, vec3(smoothstep(0.5f, 1f, _e442)));
}
let _e463 = phi_6923_;
let _e464 = (*c_5);
(*c_5) = mix(_e464, _e463, vec3(_e440));
}
let _e467 = (*c_5);
param_4 = _e467;
let _e468 = worldLight_f((&param_4));
let _e470 = (*c_5);
let _e473 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e468), _e470, vec3((1f + (select(1.2f, 1f, (_e473 < 0f)) * _e473)))), vec3<f32>(0f, 0f, 0f));
let _e483 = given.uMist[3u];
if (_e483 > 0f) {
let _e486 = (*p_1)[1u];
let _e488 = clamp((0.5f + _e486), 0f, 1f);
let _e490 = given.uMistFrom;
if (_e490 < 0f) {
phi_6924_ = mix(1f, (1f - _e488), -(_e490));
} else {
phi_6924_ = mix(1f, _e488, _e490);
}
let _e497 = phi_6924_;
let _e498 = (*c_5);
let _e500 = given.uMist;
(*c_5) = mix(_e498, _e500.xyz, vec3(clamp((_e483 * mix(1f, (1.4f * _e497), abs(_e490))), 0f, 1f)));
}
let _e509 = (*c_5);
let _e511 = given.uEdge;
let _e512 = (*p_1);
return (_e509 * (1f - (_e511 * smoothstep(0.3f, 1.05f, length((_e512 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e398 = (*light);
(*light) = max(_e398, vec3<f32>(0f, 0f, 0f));
let _e400 = (*light);
let _e401 = (*light);
let _e405 = (*light);
(*light) = ((_e400 * (vec3<f32>(1f, 1f, 1f) + (_e401 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e405));
let _e408 = (*light);
return pow(_e408, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e398 = (*k);
(*k) = clamp(_e398, 0f, 4f);
let _e400 = (*k);
let _e402 = i32(floor(_e400));
let _e405 = given.uKind[_e402];
let _e410 = given.uKind[min((_e402 + 1i), 4i)];
let _e411 = (*k);
return mix(_e405, _e410, vec3(fract(_e411)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e398 = (*n);
return fract((sin((_e398 * 127.1f)) * 43758.547f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e398 = (*a);
let _e399 = cos(_e398);
let _e400 = (*a);
let _e401 = sin(_e400);
return mat2x2<f32>(vec2<f32>(_e399, -(_e401)), vec2<f32>(_e401, _e399));
}
fn lfBehind_f(p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var g: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: vec2<f32>;
var f: vec2<f32>;
var param_8: f32;
var phi_5988_: vec3<f32>;
var phi_5987_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e406 = given.uKind[0i];
let _e411 = given.uKind[1i];
let _e415 = (*p_2)[1u];
let _e421 = given.uLevel;
phi_5988_ = (mix(((_e406 * _e406) * 0.06f), ((_e411 * _e411) * 0.16f), vec3(clamp((0.5f + _e415), 0f, 1f))) * (0.6f + (0.5f * _e421)));
phi_5987_ = 0i;
loop {
let _e426 = phi_5988_;
let _e428 = phi_5987_;
local = _e426;
if (_e428 < 3i) {
let _e430 = f32(_e428);
let _e436 = given.uTime;
param_5 = ((0.9f - (0.75f * _e430)) + (0.025f * sin(((_e436 * (0.13f + (0.05f * _e430))) + _e430))));
let _e444 = rot_f((&param_5));
let _e445 = (*p_2);
g = ((_e444 * (_e445 + vec2<f32>((0.17f * _e430), (0.31f * _e430)))) * (1.05f - (0.2f * _e430)));
let _e453 = g[0u];
let _e455 = g[0u];
let _e458 = g[1u];
g[1u] = (_e458 + ((0.06f * _e453) * _e455));
let _e460 = g[0u];
g[0u] = (_e460 * 0.5263158f);
let _e462 = g[1u];
let _e465 = floor(((_e462 * 2.6f) + 0.5f));
param_6 = ((_e465 * 3.1f) + _e430);
let _e468 = hash11_f((&param_6));
let _e470 = g[0u];
g[0u] = (_e470 + (0.5f * _e468));
let _e472 = g[0u];
param_7 = (vec2<f32>(floor(_e472), _e465) + vec2((7f * _e430)));
let _e478 = hash21_f((&param_7));
let _e479 = g[0u];
let _e482 = g[1u];
f = vec2<f32>((fract(_e479) - 0.5f), (_e482 - (_e465 * 0.3846154f)));
let _e490 = f[0u];
let _e492 = f[0u];
let _e498 = f[0u];
let _e501 = (0.012f * _e430);
let _e502 = (0.04f - _e501);
let _e505 = f[1u];
let _e509 = f[0u];
let _e510 = f[1u];
let _e515 = fract(((_e509 - (0.4f * abs(_e510))) * 14f));
param_8 = (0.2f + (2.4f * _e478));
let _e519 = kindColour_f((&param_8));
let _e526 = f[1u];
let _e530 = f[1u];
local_1 = mix(_e426, (_e519 * (((_e519 * (0.1f + (0.13f * _e430))) * (0.5f + (0.7f * _e421))) * (((0.55f + (0.5f * step(0f, _e526))) + (0.4f * exp((-(abs(_e530)) / (0.012f + (_e502 * 0.4f)))))) + (0.12f * exp((((0.5f - _e515) * (_e515 - 0.5f)) * 60f)))))), vec3((smoothstep((_e501 - 0.04f), _e502, ((((0.135f * (0.7f + (0.3f * _e478))) * sqrt(max((1f - ((4.6f * _e490) * _e492)), 0f))) * (0.9f - _e498)) - abs(_e505))) * step(0.2f, _e478))));
continue;
} else {
break;
}
continuing {
let _e556 = local_1;
phi_5988_ = _e556;
phi_5987_ = (_e428 + 1i);
}
}
let _e553 = local;
return _e553;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e400 = (*p_3);
param_9 = _e400;
let _e401 = hash21_f((&param_9));
let _e402 = (*p_3);
param_10 = ((_e402 + vec2(_e401)) + vec2<f32>(17.3f, 17.3f));
let _e406 = hash21_f((&param_10));
return vec2<f32>(_e401, _e406);
}
fn lfBokeh_f(p_4: ptr<function, vec2<f32>>, warm: ptr<function, vec3<f32>>, cool: ptr<function, vec3<f32>>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_11: vec2<f32>;
let _e402 = (*p_4);
let _e404 = given.uTime;
let _e408 = ((_e402 + vec2<f32>((0.006f * _e404), 0f)) * 3.4f);
param_11 = floor(_e408);
let _e412 = hash22_f((&param_11));
h_1 = _e412;
let _e414 = h_1[1u];
let _e416 = (0.14f + (0.24f * _e414));
let _e420 = length(((fract(_e408) - vec2<f32>(0.5f, 0.5f)) - ((_e412 - vec2<f32>(0.5f, 0.5f)) * 0.5f)));
let _e428 = (*warm);
let _e429 = (*cool);
let _e431 = h_1[0u];
let _e435 = h_1[1u];
let _e437 = h_1[0u];
let _e443 = h_1[0u];
return (((mix(_e428, _e429, vec3(_e431)) * (smoothstep(_e416, (_e416 * 0.55f), _e420) * (0.7f + (0.3f * smoothstep((_e416 * 0.4f), _e416, _e420))))) * step(0.5f, fract(((_e435 * 5.3f) + _e437)))) * (0.5f + (0.5f * sin(((_e404 * 0.3f) + (_e443 * 30f))))));
}
fn lfBeads_f(q_1: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>, sun: ptr<function, vec2<f32>>, px: ptr<function, f32>, many: ptr<function, f32>, bright: ptr<function, f32>, size: ptr<function, f32>) -> vec3<f32> {
var param_12: f32;
var h_2: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var phi_5985_: i32;
let _e408 = (*sun);
let _e409 = (*q_1);
let _e412 = normalize(((_e408 - _e409) + vec2<f32>(0.001f, 0.001f)));
phi_5985_ = 0i;
loop {
let _e414 = phi_5985_;
if (_e414 < 2i) {
let _e418 = (*size);
let _e419 = (select(21f, 8f, (_e414 == 0i)) / _e418);
let _e420 = f32(_e414);
let _e421 = (0.5f * _e420);
param_12 = (0.4f + _e421);
let _e423 = rot_f((&param_12));
let _e424 = (*q_1);
let _e429 = (((_e423 * _e424) * _e419) + vec2((3.7f * _e420)));
param_13 = floor(_e429);
let _e433 = hash22_f((&param_13));
h_2 = _e433;
let _e435 = h_2[0u];
let _e437 = h_2[0u];
let _e443 = h_2[1u];
let _e446 = (*many);
let _e448 = h_2[1u];
let _e454 = (((0.1f + ((0.36f * _e435) * _e437)) * step((0.12f + (0.2f * _e420)), _e443)) * smoothstep(0f, 1f, ((_e446 * 1.6f) - (0.6f * fract((_e448 * 7.1f))))));
if (_e454 < 0.02f) {
continue;
}
param_14 = (-0.4f - _e421);
let _e467 = rot_f((&param_14));
let _e468 = (_e467 * (((fract(_e429) - vec2<f32>(0.5f, 0.5f)) - ((fract((_e433.yx * 13.7f)) - vec2<f32>(0.5f, 0.5f)) * (0.96f - (2f * _e454)))) / vec2(_e454)));
let _e469 = length(_e468);
let _e472 = (*px);
let _e478 = smoothstep(1f, (1f - min(0.6f, (((2.5f * _e472) * _e419) / _e454))), _e469);
let _e480 = given.uHits;
let _e481 = h_2[0u];
let _e487 = given.uCue;
let _e489 = h_2[0u];
let _e505 = (*col);
(*col) = (_e505 * (1f - ((0.45f * exp(-(pow((length((_e468 + (_e412 * 0.4f))) * 0.86956525f), 4f)))) * (1f - _e478))));
let _e507 = (*col);
let _e508 = clamp(dot(_e468, -(_e412)), 0f, 1f);
let _e512 = (*col);
let _e518 = (*bright);
let _e530 = given.uKind[4i];
let _e537 = (*col);
(*col) = mix(_e537, ((((_e507 * (0.45f + (0.8f * _e508))) + (((vec3<f32>(0.02f, 0.02f, 0.02f) + (_e512 * 0.5f)) * _e508) * _e508)) + ((vec3<f32>(1f, 0.98f, 0.94f) * (0.5f + (0.5f * _e518))) * smoothstep(0.32f, 0.12f, length((_e468 - (_e412 * 0.48f)))))) + (((_e530 * 1.4f) * clamp(((_e480 * step(0.6f, fract((_e481 * 5.3f)))) + ((0.6f * _e487) * step(0.5f, _e489))), 0f, 1f)) * (1f - (0.6f * _e469)))), vec3(_e478));
continue;
} else {
break;
}
continuing {
phi_5985_ = (_e414 + 1i);
}
}
let _e541 = (*col);
return _e541;
}
fn lfDew_f(q_2: ptr<function, vec2<f32>>, col_1: ptr<function, vec3<f32>>, sun_1: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, squash: ptr<function, vec2<f32>>, shift: ptr<function, vec2<f32>>, small: ptr<function, f32>, bright_1: ptr<function, f32>) -> vec3<f32> {
var c_6: vec2<f32>;
var param_15: f32;
var dq: vec2<f32>;
var ld: vec2<f32>;
var phi_6008_: f32;
var phi_5989_: f32;
var phi_6007_: f32;
var phi_6000_: f32;
var phi_5990_: f32;
var phi_6006_: f32;
var phi_5999_: f32;
var phi_5991_: f32;
var phi_6005_: f32;
var phi_5998_: f32;
var phi_5992_: f32;
var phi_6004_: f32;
var phi_5997_: f32;
var phi_5993_: f32;
var phi_6003_: f32;
var phi_5996_: f32;
var phi_5994_: f32;
var phi_6002_: f32;
var phi_5995_: f32;
let _e411 = given.uOwn[6i];
if (_e411 < 0f) {
let _e415 = (*small);
(*small) = (_e415 * (1f + (2.4f * _e411)));
let _e417 = (*small);
if (_e417 < 0.03f) {
let _e419 = (*col_1);
return _e419;
}
}
c_6 = vec2<f32>(0f, 0f);
let _e420 = (*squash);
let _e422 = (*shift);
let _e423 = ((vec2<f32>(-0.4f, 0.21f) * _e420) + _e422);
let _e424 = (*q_2);
let _e427 = (*small);
let _e429 = (length((_e424 - _e423)) / (0.066f * _e427));
phi_6008_ = 1f;
phi_5989_ = 1000f;
if (_e429 < 1000f) {
c_6 = _e423;
let _e431 = (*small);
phi_6008_ = (0.066f * _e431);
phi_5989_ = _e429;
}
let _e434 = phi_6008_;
let _e436 = phi_5989_;
let _e437 = (*squash);
let _e439 = (*shift);
let _e440 = ((vec2<f32>(0.2f, -0.15f) * _e437) + _e439);
let _e441 = (*q_2);
let _e444 = (*small);
let _e446 = (length((_e441 - _e440)) / (0.092f * _e444));
phi_6007_ = _e434;
phi_6000_ = 0f;
phi_5990_ = _e436;
if (_e446 < _e436) {
c_6 = _e440;
let _e448 = (*small);
phi_6007_ = (0.092f * _e448);
phi_6000_ = 1f;
phi_5990_ = _e446;
}
let _e451 = phi_6007_;
let _e453 = phi_6000_;
let _e455 = phi_5990_;
let _e456 = (*squash);
let _e458 = (*shift);
let _e459 = ((vec2<f32>(0.5f, 0.24f) * _e456) + _e458);
let _e460 = (*q_2);
let _e463 = (*small);
let _e465 = (length((_e460 - _e459)) / (0.042f * _e463));
phi_6006_ = _e451;
phi_5999_ = _e453;
phi_5991_ = _e455;
if (_e465 < _e455) {
c_6 = _e459;
let _e467 = (*small);
phi_6006_ = (0.042f * _e467);
phi_5999_ = 2f;
phi_5991_ = _e465;
}
let _e470 = phi_6006_;
let _e472 = phi_5999_;
let _e474 = phi_5991_;
let _e475 = (*squash);
let _e477 = (*shift);
let _e478 = ((vec2<f32>(-0.13f, -0.36f) * _e475) + _e477);
let _e479 = (*q_2);
let _e482 = (*small);
let _e484 = (length((_e479 - _e478)) / (0.036f * _e482));
phi_6005_ = _e470;
phi_5998_ = _e472;
phi_5992_ = _e474;
if (_e484 < _e474) {
c_6 = _e478;
let _e486 = (*small);
phi_6005_ = (0.036f * _e486);
phi_5998_ = 3f;
phi_5992_ = _e484;
}
let _e489 = phi_6005_;
let _e491 = phi_5998_;
let _e493 = phi_5992_;
let _e494 = (*squash);
let _e496 = (*shift);
let _e497 = ((vec2<f32>(0.64f, -0.06f) * _e494) + _e496);
let _e498 = (*q_2);
let _e501 = (*small);
let _e503 = (length((_e498 - _e497)) / (0.03f * _e501));
phi_6004_ = _e489;
phi_5997_ = _e491;
phi_5993_ = _e493;
if (_e503 < _e493) {
c_6 = _e497;
let _e505 = (*small);
phi_6004_ = (0.03f * _e505);
phi_5997_ = 4f;
phi_5993_ = _e503;
}
let _e508 = phi_6004_;
let _e510 = phi_5997_;
let _e512 = phi_5993_;
let _e513 = (*squash);
let _e515 = (*shift);
let _e516 = ((vec2<f32>(-0.72f, -0.12f) * _e513) + _e515);
let _e517 = (*q_2);
let _e520 = (*small);
let _e522 = (length((_e517 - _e516)) / (0.048f * _e520));
phi_6003_ = _e508;
phi_5996_ = _e510;
phi_5994_ = _e512;
if (_e522 < _e512) {
c_6 = _e516;
let _e524 = (*small);
phi_6003_ = (0.048f * _e524);
phi_5996_ = 5f;
phi_5994_ = _e522;
}
let _e527 = phi_6003_;
let _e529 = phi_5996_;
let _e531 = phi_5994_;
let _e532 = (*squash);
let _e534 = (*shift);
let _e535 = ((vec2<f32>(0.03f, 0.38f) * _e532) + _e534);
let _e536 = (*q_2);
let _e539 = (*small);
phi_6002_ = _e527;
phi_5995_ = _e529;
if ((length((_e536 - _e535)) / (0.027f * _e539)) < _e531) {
c_6 = _e535;
let _e543 = (*small);
phi_6002_ = (0.027f * _e543);
phi_5995_ = 6f;
}
let _e546 = phi_6002_;
let _e548 = phi_5995_;
param_15 = ((_e548 * 3.3f) + 1f);
let _e551 = hash11_f((&param_15));
let _e553 = given.uHits;
let _e559 = given.uCue;
let _e561 = c_6[0u];
let _e573 = clamp(((_e553 * (0.3f + (0.7f * step(0.45f, _e551)))) + (_e559 * exp(-(pow(((((_e561 * 0.6f) + 0.5f) - ((1f - _e559) * 1.4f)) * 3f), 2f))))), 0f, 1f);
let _e574 = (*q_2);
let _e575 = c_6;
let _e578 = ((_e574 - _e575) / vec2(_e546));
dq = _e578;
let _e581 = dq[1u];
let _e583 = dq[0u];
let _e590 = given.uTime;
let _e592 = (_e548 * 2f);
let _e598 = (_e578 / vec2((1f + (((_e573 * 0.1f) * sin(((atan2(_e581, _e583) * 3f) + _e548))) * sin(((_e590 * 14f) + _e592))))));
let _e599 = length(_e598);
let _e600 = (*sun_1);
let _e602 = normalize((_e600 - _e575));
ld = _e602;
let _e604 = dot(_e598, -(_e602));
let _e606 = ld[1u];
let _e609 = ld[0u];
let _e614 = (1f + ((0.5f * _e599) * _e599));
let _e615 = (_e604 * _e614);
let _e616 = (dot(_e598, vec2<f32>(-(_e606), _e609)) * _e614);
let _e626 = ((_e615 + 0.06f) - ((0.05f * sin(((_e616 * 7f) + _e592))) * sin(((_e616 * 3.1f) + _e548))));
let _e631 = (*bright_1);
let _e638 = length(vec2<f32>((_e615 - 0.2f), (_e616 + 0.14f)));
let _e647 = (*bright_1);
let _e655 = given.uKind[4i];
let _e664 = (*col_1);
let _e667 = (*col_1);
let _e669 = (*bright_1);
let _e690 = (*bright_1);
let _e701 = (*bright_1);
let _e707 = (*px_1);
let _e711 = smoothstep(1f, (1f - ((2.5f * _e707) / _e546)), _e599);
let _e720 = max((_e599 - 1f), 0f);
let _e725 = (*col_1);
let _e727 = (1f - _e711);
(*col_1) = ((_e725 * (1f - ((0.5f * exp(-(pow((length((_e578 + (_e602 * 0.3f))) * 0.8333333f), 4f)))) * _e727))) + (((mix(vec3<f32>(1f, 0.9f, 0.6f), (_e655 * 1.6f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (_e573 * exp((_e720 * -3.5f)))) * 0.35f) * _e727));
let _e737 = (*col_1);
return mix(_e737, ((((mix((((mix(vec3<f32>(1f, 0.76f, 0.3f), vec3<f32>(0.16f, 0.45f, 0.5f), vec3(clamp((_e615 * 1.2f), 0f, 1f))) * (0.3f + (0.6f * _e631))) + ((vec3<f32>(1f, 0.95f, 0.8f) * ((1.6f * smoothstep(0.13f, 0.08f, _e638)) + (0.7f * exp((_e638 * -5f))))) * ((0.5f + _e647) + (3f * _e573)))) + (((mix(vec3<f32>(1f, 0.9f, 0.7f), (_e655 * 2f), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e573) * 1.5f) * exp((_e638 * -2.5f)))), mix(((_e664 * 0.25f) + vec3<f32>(0.004f, 0.02f, 0.01f)), ((_e667 * 0.7f) + (vec3<f32>(0.02f, 0.035f, 0.03f) * _e669)), vec3(smoothstep(0f, -0.3f, _e626))), vec3(smoothstep(0.07f, -0.07f, _e626))) * (0.45f + (0.55f * sqrt(clamp((1f - (_e599 * _e599)), 0f, 1f))))) + (((vec3<f32>(1f, 0.9f, 0.55f) * pow(clamp(_e604, 0f, 1f), 2f)) * smoothstep(0.5f, 0.97f, _e599)) * (0.3f + (0.6f * _e690)))) + (vec3<f32>(0.51f, 0.6f, 0.6f) * smoothstep(0.17f, 0.07f, length(((_e598 - vec2<f32>(-0.38f, 0.42f)) * vec2<f32>(1f, 1.4f)))))) + ((vec3<f32>(0.084f, 0.102f, 0.096f) * (0.4f + _e701)) * smoothstep(0.75f, 0.98f, _e599))), vec3(_e711));
}
fn pal_f(t: ptr<function, f32>, a_1: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e402 = (*a_1);
let _e403 = (*b);
let _e404 = (*c_7);
let _e405 = (*t);
let _e407 = (*d);
return (_e402 + (_e403 * cos((((_e404 * _e405) + _e407) * 6.2831855f))));
}
fn lfLine_f(d_1: ptr<function, f32>, w: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
let _e400 = (*w);
let _e401 = (*s);
let _e403 = (*w);
let _e404 = (*s);
let _e406 = (*d_1);
let _e408 = (*w);
let _e410 = (*w);
let _e411 = (*s);
let _e412 = (*w);
return ((smoothstep((_e400 + _e401), (_e403 - _e404), _e406) * _e408) / (_e410 + (0.8f * max((_e411 - _e412), 0f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_332_: bool;
var phi_339_: bool;
var phi_346_: bool;
let _e399 = (*uv)[0u];
let _e400 = (_e399 < 0f);
phi_332_ = _e400;
if !(_e400) {
let _e402 = (*uv)[0u];
phi_332_ = (_e402 > 1f);
}
let _e405 = phi_332_;
phi_339_ = _e405;
if !(_e405) {
let _e408 = (*uv)[1u];
phi_339_ = (_e408 < 0f);
}
let _e411 = phi_339_;
phi_346_ = _e411;
if !(_e411) {
let _e414 = (*uv)[1u];
phi_346_ = (_e414 > 1f);
}
let _e417 = phi_346_;
if _e417 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e418 = (*uv);
let _e419 = textureSample(uMapT, uMapS, _e418);
return _e419;
}
fn lfHex_f(x: ptr<function, vec2<f32>>, id: ptr<function, f32>) -> f32 {
var g_1: vec2<f32>;
var param_16: vec2<f32>;
let _e401 = (*x);
let _e406 = ((_e401 - (floor((_e401 / vec2<f32>(1f, 1.7320508f))) * vec2<f32>(1f, 1.7320508f))) - vec2<f32>(0.5f, 0.8660254f));
let _e407 = (*x);
let _e408 = (_e407 - vec2<f32>(0.5f, 0.8660254f));
let _e413 = ((_e408 - (floor((_e408 / vec2<f32>(1f, 1.7320508f))) * vec2<f32>(1f, 1.7320508f))) - vec2<f32>(0.5f, 0.8660254f));
let _e418 = select(_e413, _e406, vec2((dot(_e406, _e406) < dot(_e413, _e413))));
g_1 = _e418;
let _e419 = (*x);
param_16 = floor((((_e419 - _e418) * vec2<f32>(2f, 1.1547005f)) + vec2<f32>(0.5f, 0.5f)));
let _e424 = hash21_f((&param_16));
(*id) = _e424;
let _e425 = g_1;
let _e426 = abs(_e425);
g_1 = _e426;
let _e429 = g_1[0u];
return (0.5f - max(dot(_e426, vec2<f32>(0.5f, 0.8660254f)), _e429));
}
fn lfNet_f(x_1: ptr<function, vec2<f32>>, centre: ptr<function, vec2<f32>>, id_1: ptr<function, f32>) -> f32 {
var o: vec2<f32>;
var param_17: vec2<f32>;
var phi_5952_: vec2<f32>;
var phi_5951_: vec2<f32>;
var phi_5950_: i32;
var phi_5958_: f32;
var phi_5956_: f32;
var phi_5959_: vec2<f32>;
var phi_5957_: f32;
var phi_5955_: f32;
var phi_5953_: i32;
var phi_5962_: vec2<f32>;
var phi_5970_: f32;
var phi_5964_: vec2<f32>;
var phi_5971_: vec2<f32>;
var phi_5969_: f32;
var phi_5967_: f32;
var phi_5963_: vec2<f32>;
var local_2: vec2<f32>;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
var local_5: vec2<f32>;
var local_6: vec2<f32>;
var local_7: vec2<f32>;
var local_8: vec2<f32>;
var local_9: f32;
var local_10: f32;
var local_11: vec2<f32>;
var local_12: f32;
var local_13: f32;
var local_14: vec2<f32>;
let _e402 = (*x_1);
let _e404 = (*x_1);
(*id_1) = 0f;
phi_5952_ = vec2<f32>(8f, 8f);
phi_5951_ = vec2<f32>(8f, 8f);
phi_5950_ = -1i;
phi_5958_ = 64f;
phi_5956_ = 64f;
loop {
let _e407 = phi_5952_;
let _e409 = phi_5951_;
let _e411 = phi_5950_;
let _e413 = phi_5958_;
let _e415 = phi_5956_;
local_2 = _e409;
local_3 = _e409;
local_4 = _e407;
local_5 = _e407;
local_6 = _e409;
if (_e411 <= 1i) {
phi_5959_ = _e409;
phi_5957_ = _e413;
phi_5955_ = _e415;
phi_5953_ = -1i;
phi_5962_ = _e407;
loop {
let _e418 = phi_5959_;
let _e420 = phi_5957_;
let _e422 = phi_5955_;
let _e424 = phi_5953_;
let _e426 = phi_5962_;
local_7 = _e426;
local_8 = _e418;
local_9 = _e420;
local_10 = _e422;
if (_e424 <= 1i) {
let _e430 = vec2<f32>(f32(_e424), f32(_e411));
param_17 = (floor(_e402) + _e430);
let _e432 = hash22_f((&param_17));
o = _e432;
let _e436 = (((_e430 + vec2<f32>(0.12f, 0.12f)) + (_e432 * 0.76f)) - fract(_e404));
let _e437 = dot(_e436, _e436);
if (_e437 < _e422) {
let _e440 = o[0u];
let _e443 = o[1u];
(*id_1) = fract(((_e440 * 7.3f) + (_e443 * 3.7f)));
phi_5971_ = _e436;
phi_5969_ = _e422;
phi_5967_ = _e437;
phi_5963_ = _e418;
} else {
phi_5970_ = _e420;
phi_5964_ = _e426;
if (_e437 < _e420) {
phi_5970_ = _e437;
phi_5964_ = _e436;
}
let _e449 = phi_5970_;
let _e451 = phi_5964_;
phi_5971_ = _e418;
phi_5969_ = _e449;
phi_5967_ = _e422;
phi_5963_ = _e451;
}
let _e453 = phi_5971_;
let _e455 = phi_5969_;
let _e457 = phi_5967_;
let _e459 = phi_5963_;
local_11 = _e453;
local_12 = _e455;
local_13 = _e457;
local_14 = _e459;
continue;
} else {
break;
}
continuing {
let _e494 = local_11;
phi_5959_ = _e494;
let _e497 = local_12;
phi_5957_ = _e497;
let _e500 = local_13;
phi_5955_ = _e500;
phi_5953_ = (_e424 + 1i);
let _e504 = local_14;
phi_5962_ = _e504;
}
}
continue;
} else {
break;
}
continuing {
let _e481 = local_7;
phi_5952_ = _e481;
let _e484 = local_8;
phi_5951_ = _e484;
phi_5950_ = (_e411 + 1i);
let _e488 = local_9;
phi_5958_ = _e488;
let _e491 = local_10;
phi_5956_ = _e491;
}
}
let _e462 = (*x_1);
let _e464 = local_2;
(*centre) = (_e462 + _e464);
let _e467 = local_3;
let _e469 = local_4;
let _e473 = local_5;
let _e475 = local_6;
return dot(((_e467 + _e469) * 0.5f), normalize((_e473 - _e475)));
}
fn lfWingShape_f(q_3: ptr<function, vec2<f32>>, w_1: ptr<function, f32>, across: ptr<function, f32>) -> f32 {
var phi_633_: bool;
var phi_5983_: f32;
var phi_5979_: f32;
var phi_5978_: f32;
var phi_5984_: f32;
var phi_5980_: f32;
let _e401 = (*q_3)[0u];
let _e408 = sqrt(clamp((1f - pow((max((_e401 - 0.05f), 0f) * 1.3333334f), 2.4f)), 0f, 1f));
let _e409 = (*q_3)[0u];
let _e412 = (1f + (0.2f * min(_e409, 0f)));
let _e413 = (*q_3)[0u];
let _e415 = (0.07f - (0.05f * _e413));
let _e418 = given.uOwn[0i];
let _e419 = (_e418 > 0f);
phi_633_ = _e419;
if !(_e419) {
let _e423 = given.uOwn[1i];
phi_633_ = (_e423 > 0f);
}
let _e426 = phi_633_;
phi_5983_ = _e412;
if _e426 {
let _e427 = (*q_3)[0u];
let _e434 = given.uOwn[1i];
phi_5983_ = (_e412 * mix(1f, (0.2f + (0.8f * smoothstep(-1f, -0.25f, _e427))), max(max(_e418, 0f), max(_e434, 0f))));
}
let _e440 = phi_5983_;
let _e443 = given.uOwn[2i];
phi_5979_ = 0.31f;
phi_5978_ = 0.17f;
if (_e443 > 0f) {
let _e445 = (*q_3)[0u];
let _e446 = smoothstep(-0.95f, 0.1f, _e445);
let _e452 = (*q_3)[0u];
let _e459 = (*q_3)[0u];
phi_5979_ = (0.31f * (1f + ((_e443 * _e446) * ((0.75f + (0.18f * (abs(sin((_e452 * 10.5f))) - 0.6f))) + (0.5f * exp(-(pow(((_e459 - 0.28f) * 9f), 2f))))))));
phi_5978_ = (0.17f * (1f + ((0.25f * _e443) * _e446)));
}
let _e471 = phi_5979_;
let _e473 = phi_5978_;
phi_5984_ = _e471;
phi_5980_ = _e473;
if (_e443 < 0f) {
phi_5984_ = (_e471 * (1f + (0.5f * _e443)));
phi_5980_ = (_e473 * (1f + (0.45f * _e443)));
}
let _e482 = phi_5984_;
let _e484 = phi_5980_;
let _e487 = (_e415 + ((_e484 * _e408) * _e440));
let _e490 = (_e415 - ((_e482 * _e408) * _e440));
(*across) = max((_e487 - _e490), 0.001f);
let _e494 = (*q_3)[1u];
let _e496 = (*across);
(*w_1) = ((_e494 - _e490) / _e496);
let _e498 = (*q_3)[1u];
let _e500 = (*q_3)[1u];
let _e503 = (*q_3)[0u];
return min(min((_e487 - _e498), (_e500 - _e490)), ((0.8f - _e503) * 0.6f));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
let _e403 = (*p_5);
let _e404 = floor(_e403);
let _e405 = (*p_5);
let _e406 = fract(_e405);
f_1 = ((_e406 * _e406) * (vec2<f32>(3f, 3f) - (_e406 * 2f)));
param_18 = _e404;
let _e411 = hash21_f((&param_18));
param_19 = (_e404 + vec2<f32>(1f, 0f));
let _e413 = hash21_f((&param_19));
let _e415 = f_1[0u];
param_20 = (_e404 + vec2<f32>(0f, 1f));
let _e418 = hash21_f((&param_20));
param_21 = (_e404 + vec2<f32>(1f, 1f));
let _e420 = hash21_f((&param_21));
let _e421 = f_1[0u];
let _e424 = f_1[1u];
return mix(mix(_e411, _e413, _e415), mix(_e418, _e420, _e421), _e424);
}
fn smin_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e400 = (*b_1);
let _e401 = (*a_2);
let _e404 = (*k_1);
let _e407 = clamp((0.5f + ((0.5f * (_e400 - _e401)) / _e404)), 0f, 1f);
let _e408 = (*b_1);
let _e409 = (*a_2);
let _e411 = (*k_1);
return (mix(_e408, _e409, _e407) - ((_e411 * _e407) * (1f - _e407)));
}
fn lfGround_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
let _e403 = given.uKind[0i];
let _e404 = (*p_6);
let _e405 = (_e404 - vec2<f32>(-0.3f, 0.25f));
let _e406 = (*p_6);
param_22 = (_e406 * 130f);
let _e408 = noise_f((&param_22));
let _e411 = (*p_6);
param_23 = (_e411 * vec2<f32>(34f, 60f));
let _e413 = noise_f((&param_23));
let _e416 = (*p_6);
param_24 = (_e416 * 6f);
let _e418 = noise_f((&param_24));
let _e422 = dot(_e405, _e405);
let _e431 = given.uLevel;
return ((((_e403 * _e403) * (0.5f + (0.75f * exp((_e422 * -0.9f))))) * (((0.86f + (0.18f * _e408)) + (0.14f * _e413)) - (0.1f * _e418))) * (0.95f + (0.2f * _e431)));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_25: vec2<f32>;
var q_4: vec2<f32>;
var param_26: f32;
var uv_1: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var rel: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var c1_: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: vec2<f32>;
var param_43: f32;
var m: vec4<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var from_: vec2<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var cc: vec2<f32>;
var param_65: f32;
var param_66: f32;
var at: vec2<f32>;
var m_1: vec4<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var sv: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: vec3<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec3<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec2<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var q2_: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec2<f32>;
var param_127: vec3<f32>;
var phi_1941_: bool;
var phi_6009_: f32;
var phi_6221_: vec3<f32>;
var phi_6172_: vec3<f32>;
var phi_6014_: f32;
var phi_6022_: f32;
var phi_6015_: f32;
var phi_6016_: f32;
var phi_6017_: f32;
var phi_6024_: f32;
var phi_6026_: f32;
var phi_2425_: bool;
var phi_6044_: f32;
var phi_6039_: f32;
var phi_6887_: f32;
var phi_6046_: f32;
var phi_6013_: f32;
var phi_6872_: f32;
var phi_6492_: f32;
var phi_6442_: f32;
var phi_6375_: f32;
var phi_6351_: f32;
var phi_6313_: f32;
var phi_6297_: f32;
var phi_6284_: f32;
var phi_6264_: vec2<f32>;
var phi_6194_: f32;
var phi_6142_: f32;
var phi_6117_: f32;
var phi_6094_: f32;
var phi_6090_: f32;
var phi_6086_: vec2<f32>;
var phi_6070_: f32;
var phi_6055_: f32;
var phi_6048_: f32;
var phi_6042_: f32;
var phi_6040_: vec2<f32>;
var phi_6084_: f32;
var phi_6256_: f32;
var phi_6343_: f32;
var phi_6272_: f32;
var phi_6267_: f32;
var phi_6367_: f32;
var phi_6335_: f32;
var phi_6329_: vec3<f32>;
var phi_6403_: vec3<f32>;
var phi_6333_: vec3<f32>;
var phi_6332_: vec3<f32>;
var phi_6404_: vec3<f32>;
var phi_6413_: vec3<f32>;
var phi_6431_: vec3<f32>;
var phi_6504_: f32;
var phi_6763_: f32;
var phi_6522_: vec3<f32>;
var phi_6537_: vec3<f32>;
var phi_6548_: vec3<f32>;
var phi_6112_: f32;
var phi_6184_: f32;
var phi_6135_: vec3<f32>;
var phi_6183_: f32;
var phi_6136_: vec3<f32>;
var phi_6156_: vec3<f32>;
var phi_6185_: vec3<f32>;
var phi_6231_: vec3<f32>;
var phi_6229_: f32;
var phi_6233_: vec3<f32>;
var phi_6261_: vec3<f32>;
var phi_6793_: f32;
var phi_6759_: f32;
var phi_6591_: f32;
var phi_6549_: vec3<f32>;
var phi_6715_: vec3<f32>;
var phi_6609_: vec3<f32>;
var phi_6630_: vec3<f32>;
var phi_6642_: vec3<f32>;
var phi_6688_: vec3<f32>;
var phi_6681_: f32;
var phi_6674_: f32;
var phi_6675_: vec3<f32>;
var phi_6694_: vec3<f32>;
var phi_6691_: vec3<f32>;
var phi_6697_: vec3<f32>;
var phi_6695_: vec3<f32>;
var phi_6698_: vec3<f32>;
var phi_6815_: vec3<f32>;
var phi_6753_: vec3<f32>;
var phi_6817_: f32;
var phi_6816_: vec3<f32>;
var phi_6819_: vec3<f32>;
var phi_6920_: vec3<f32>;
let _e513 = given.uTime;
let _e515 = given.uTravel;
let _e517 = given.uVar;
let _e518 = (_e517 > 0.5f);
let _e520 = given.uLevel;
let _e522 = (0.95f * smoothstep(0.3f, 1f, _e520));
let _e523 = (0.25f + _e522);
let _e526 = given.uOwn[0i];
let _e527 = max(_e526, 0f);
let _e530 = given.uOwn[1i];
let _e531 = max(_e530, 0f);
let _e533 = max(-(_e530), 0f);
let _e536 = given.uOwn[3i];
let _e537 = max(_e536, 0f);
let _e540 = given.uOwn[4i];
let _e541 = max(_e540, 0f);
let _e543 = max(-(_e540), 0f);
let _e546 = given.uOwn[6i];
let _e549 = max((-0.4f - _e546), 0f);
let _e550 = (_e549 * 1.6666666f);
let _e553 = given.uOwn[7i];
let _e554 = abs(_e553);
let _e556 = max(-(_e553), 0f);
phi_1941_ = _e518;
if _e518 {
phi_1941_ = (_e526 > 0f);
}
let _e559 = phi_1941_;
let _e566 = (exp2((select(1.35f, 0.8f, _e559) * _e526)) * exp2((_e531 * select(2.1f, 1.25f, _e518))));
let _e569 = given.uOwn[5i];
let _e571 = exp2((-1.35f * _e569));
let _e572 = (_e566 > 1f);
if _e572 {
phi_6009_ = sqrt(_e566);
} else {
phi_6009_ = 1f;
}
let _e575 = phi_6009_;
let _e578 = (_e575 * exp2((0.7f * _e569)));
let _e581 = max(max(_e537, _e543), (0.7f * _e541));
let _e583 = max(max(_e527, _e531), _e537);
let _e584 = (_e554 > 0f);
phi_6221_ = vec3<f32>(1f, 0.8f, 0.34f);
if _e584 {
let _e587 = given.uKind[3i];
phi_6221_ = mix(vec3<f32>(1f, 0.8f, 0.34f), ((_e587 * _e587) * 1.2f), vec3(_e554));
}
let _e593 = phi_6221_;
let _e596 = given.uKind[0i];
let _e599 = given.uKind[3i];
let _e600 = vec3(_e537);
let _e601 = mix(_e596, _e599, _e600);
let _e602 = (_e537 > 0f);
phi_6172_ = vec3<f32>(0f, 0f, 0f);
if _e602 {
let _e603 = (*p_7);
param_25 = _e603;
let _e604 = lfGround_f((&param_25));
phi_6172_ = _e604;
}
let _e606 = phi_6172_;
let _e609 = (4f * exp2((1.3f * _e533)));
let _e610 = !(_e518);
if _e610 {
let _e611 = (*p_7);
let _e620 = (_e611 - vec2<f32>((0.02f * sin((_e513 * 0.13f))), (0.014f * sin(((_e513 * 0.17f) + 1f)))));
let _e629 = ((0.12f + (0.07f * sin((_e513 * 0.21f)))) + (0.04f * sin(((_e513 * 0.34f) + 2f))));
q_4 = (_e620 / vec2((1f + (_e629 * dot(_e620, vec2<f32>(0.8869949f, 0.46177918f))))));
param_26 = (0.48f + (0.03f * sin((_e513 * 0.11f))));
let _e639 = rot_f((&param_26));
let _e640 = q_4;
q_4 = ((_e639 * _e640) * 1.12f);
let _e644 = (_e531 > 0f);
if ((_e526 != 0f) || _e644) {
let _e646 = q_4;
q_4 = (_e646 * _e566);
let _e652 = q_4[0u];
q_4[0u] = (_e652 - ((0.15f * _e527) * (1f - _e531)));
}
phi_6022_ = 1000f;
if _e644 {
let _e659 = q_4[0u];
q_4[0u] = (_e659 + ((2.1f * (1f - _e531)) - (0.15f * _e531)));
let _e661 = q_4;
if (length(_e661) > 0.0001f) {
let _e665 = q_4[1u];
let _e666 = q_4[0u];
phi_6014_ = atan2(_e665, _e666);
} else {
phi_6014_ = 0f;
}
let _e669 = phi_6014_;
let _e671 = (1f + (6f * _e531));
let _e672 = (6.2831855f / _e671);
let _e676 = q_4;
let _e677 = length(_e676);
let _e684 = (_e669 - (floor(((_e669 / _e672) + 0.5f)) * _e672));
q_4 = ((vec2<f32>(cos(_e684), sin(_e684)) * _e677) - vec2<f32>(2.1f, 0f));
phi_6022_ = (_e677 * min(sin(min((3.1415927f - abs(_e669)), 1.5f)), sin(min(((3.1415927f / _e671) - abs(_e684)), 1.5f))));
}
let _e697 = phi_6022_;
let _e699 = q_4[0u];
let _e701 = q_4[1u];
let _e702 = (1f - _e531);
let _e704 = q_4[0u];
let _e706 = q_4[0u];
uv_1 = vec2<f32>(_e699, ((_e701 - (((0.09f * _e702) * _e704) * _e706)) + (0.03f * _e702)));
let _e714 = given.uRes[1u];
let _e716 = ((1.6f / _e714) * _e566);
let _e718 = uv_1[0u];
let _e728 = mix(exp(-(pow((((_e718 - 0.1f) - (0.25f * sin((_e513 * 0.08f)))) * 1.25f), 2f))), 1f, _e583);
let _e731 = (_e716 + (0.011f * (1f - _e728)));
let _e732 = uv_1[0u];
let _e739 = (0.7f * sqrt(max((1f - pow(((_e732 + 0.2f) * 0.5263158f), 2f)), 0f)));
phi_6015_ = _e739;
if _e644 {
phi_6015_ = (_e739 * (1f + (0.3f * _e531)));
}
let _e744 = phi_6015_;
let _e747 = given.uOwn[2i];
let _e748 = (_e747 < 0f);
phi_6016_ = _e744;
if _e748 {
phi_6016_ = (_e744 * (1f + (0.76f * _e747)));
}
let _e753 = phi_6016_;
let _e754 = (_e583 > 0f);
phi_6017_ = _e753;
if _e754 {
let _e755 = uv_1[0u];
phi_6017_ = (_e753 * mix(1f, sqrt(clamp(((1.72f - _e755) * 0.7f), 0f, 1f)), _e583));
}
let _e763 = phi_6017_;
let _e765 = uv_1[1u];
let _e766 = abs(_e765);
let _e767 = uv_1[1u];
let _e769 = select(1f, -1f, (_e767 < 0f));
let _e770 = uv_1[0u];
let _e779 = ((((_e770 - (0.75f * _e766)) - ((1.1f * _e766) * _e766)) * _e609) + select(0f, 0.5f, (_e769 > 0f)));
let _e780 = floor(_e779);
param_27 = vec2<f32>(_e780, ((_e769 * 7f) + 11f));
let _e786 = hash21_f((&param_27));
let _e789 = (((_e779 - _e780) - 0.5f) - ((_e786 - 0.5f) * 0.36f));
let _e790 = abs(_e789);
let _e795 = (_e609 * length(vec2<f32>(1f, (0.75f + (2.2f * _e766)))));
let _e801 = ((_e763 + (0.022f * (1f - smoothstep(0f, 0.5f, _e790)))) - _e766);
phi_6024_ = _e801;
if (_e747 > 0f) {
let _e804 = (_e766 / max(_e763, 0.05f));
phi_6024_ = min(_e801, max(((((0.52f * sqrt(clamp((1.02f - (_e804 * _e804)), 0f, 1f))) * (0.55f + (0.45f * smoothstep(0f, 0.4f, _e804)))) - _e790) / _e795), ((_e763 * mix(0.95f, 0.1f, _e747)) - _e766)));
}
let _e822 = phi_6024_;
phi_6026_ = _e822;
if _e644 {
param_28 = _e822;
param_29 = (_e697 - (0.02f * _e531));
param_30 = (0.16f * _e531);
let _e826 = smin_f((&param_28), (&param_29), (&param_30));
phi_6026_ = _e826;
}
let _e828 = phi_6026_;
phi_2425_ = _e754;
if !(_e754) {
phi_2425_ = _e748;
}
let _e831 = phi_2425_;
phi_6044_ = _e828;
if _e831 {
phi_6044_ = min(_e828, (((_e763 * (1.2f - (0.2f * _e531))) - _e766) - (2.2f * _e731)));
}
let _e840 = phi_6044_;
let _e842 = (0.04347826f / _e571);
phi_6039_ = _e842;
if _e572 {
phi_6039_ = (_e842 * pow(_e566, 0.8f));
}
let _e846 = phi_6039_;
let _e847 = uv_1;
param_31 = (_e847 * 9f);
let _e849 = noise_f((&param_31));
let _e850 = uv_1;
param_32 = ((_e850 * 9f) + vec2<f32>(31f, 31f));
let _e853 = noise_f((&param_32));
phi_6872_ = 1000f;
phi_6492_ = (_e790 / _e795);
phi_6442_ = _e780;
phi_6375_ = _e769;
phi_6351_ = _e728;
phi_6313_ = _e779;
phi_6297_ = _e789;
phi_6284_ = _e763;
phi_6264_ = vec2<f32>((0.24f + (0.06f * sin((_e513 * 0.05f)))), 0.15f);
phi_6194_ = _e731;
phi_6142_ = _e716;
phi_6117_ = _e629;
phi_6094_ = 1f;
phi_6090_ = _e846;
phi_6086_ = ((_e847 + (vec2<f32>(_e849, _e853) * 0.012f)) / vec2(_e846));
phi_6070_ = 1f;
phi_6055_ = 0f;
phi_6048_ = _e766;
phi_6042_ = _e840;
} else {
let _e864 = (*p_7);
let _e873 = (_e864 - vec2<f32>((0.02f * sin((_e513 * 0.12f))), (0.012f * sin(((_e513 * 0.19f) + 2f)))));
let _e882 = ((0.1f + (0.08f * sin((_e513 * 0.23f)))) + (0.04f * sin(((_e513 * 0.37f) + 1f))));
q_4 = (_e873 / vec2((1f + (_e882 * dot(_e873, vec2<f32>(0.29552022f, 0.9553365f))))));
phi_6887_ = 1000f;
if (_e531 > 0f) {
let _e889 = mix(-2f, 0f, _e531);
let _e891 = q_4[0u];
q_4[0u] = (_e889 + abs((_e891 - _e889)));
let _e895 = q_4[0u];
let _e899 = q_4[1u];
q_4[1u] = (_e899 - (0.1f * _e531));
phi_6887_ = (_e895 - _e889);
}
let _e902 = phi_6887_;
param_33 = ((-0.3f + (0.025f * sin((_e513 * 0.1f)))) + (0.52f * _e531));
let _e909 = rot_f((&param_33));
let _e910 = q_4;
let _e917 = (1f - _e531);
let _e926 = (((_e909 * _e910) * (0.8f * _e566)) + vec2<f32>(((0.1f - (0.93f * _e531)) - ((0.16f * _e527) * _e917)), ((0.02f - (0.02f * _e531)) - ((0.1f * _e527) * _e917))));
q_4 = _e926;
uv_1 = _e926;
let _e929 = given.uRes[1u];
let _e931 = ((1.2f / _e929) * _e566);
let _e933 = q_4[0u];
let _e943 = mix(exp(-(pow((((_e933 + 0.05f) - (0.2f * sin((_e513 * 0.08f)))) * 1.1764705f), 2f))), 1f, _e583);
param_34 = _e926;
let _e947 = lfWingShape_f((&param_34), (&param_35), (&param_36));
let _e948 = param_35;
let _e949 = param_36;
phi_6046_ = _e947;
if (_e527 > 0f) {
let _e951 = q_4[0u];
phi_6046_ = min(_e947, ((((_e951 + 1.02f) * 0.3f) + 1f) - _e527));
}
let _e958 = phi_6046_;
let _e959 = q_4;
let _e960 = (_e959 - vec2<f32>(0.1f, -0.5f));
rel = _e960;
let _e962 = max(length(_e960), 0.001f);
let _e963 = (15f * _e571);
phi_6013_ = _e963;
if _e572 {
phi_6013_ = (_e963 / pow(_e566, 0.55f));
}
let _e967 = phi_6013_;
let _e970 = rel[1u];
let _e972 = rel[0u];
phi_6872_ = _e902;
phi_6492_ = 1f;
phi_6442_ = 0f;
phi_6375_ = 1f;
phi_6351_ = _e943;
phi_6313_ = 0f;
phi_6297_ = 0f;
phi_6284_ = 1f;
phi_6264_ = vec2<f32>(0.9f, 0.75f);
phi_6194_ = (_e931 + (0.006f * (1f - _e943)));
phi_6142_ = _e931;
phi_6117_ = _e882;
phi_6094_ = _e962;
phi_6090_ = (_e962 / _e967);
phi_6086_ = (vec2<f32>(log(_e962), atan2(_e970, _e972)) * _e967);
phi_6070_ = _e949;
phi_6055_ = _e948;
phi_6048_ = 0f;
phi_6042_ = _e958;
}
let _e978 = phi_6872_;
let _e980 = phi_6492_;
let _e982 = phi_6442_;
let _e984 = phi_6375_;
let _e986 = phi_6351_;
let _e988 = phi_6313_;
let _e990 = phi_6297_;
let _e992 = phi_6284_;
let _e994 = phi_6264_;
let _e996 = phi_6194_;
let _e998 = phi_6142_;
let _e1000 = phi_6117_;
let _e1002 = phi_6094_;
let _e1004 = phi_6090_;
let _e1006 = phi_6086_;
let _e1008 = phi_6070_;
let _e1010 = phi_6055_;
let _e1012 = phi_6048_;
let _e1014 = phi_6042_;
let _e1015 = (_e550 > 0f);
phi_6256_ = _e1014;
if _e1015 {
if _e518 {
let _e1016 = q_4;
phi_6040_ = (_e1016 * 1.6f);
} else {
let _e1018 = uv_1;
phi_6040_ = _e1018;
}
let _e1020 = phi_6040_;
let _e1022 = sqrt(_e566);
let _e1023 = vec2(_e1022);
param_37 = (((_e1020 * 4.3f) / _e1023) + vec2<f32>(5f, 5f));
let _e1026 = noise_f((&param_37));
param_38 = ((_e1020 * 11f) / _e1023);
let _e1030 = noise_f((&param_38));
if _e518 {
phi_6084_ = ((_e1010 - 0.8f) * _e1008);
} else {
phi_6084_ = ((0.02f * _e578) - _e1012);
}
let _e1042 = phi_6084_;
phi_6256_ = min(_e1014, max((((((0.75f * _e1026) + (0.25f * _e1030)) - mix(0.02f, 0.36f, _e550)) * 0.22f) * _e1022), _e1042));
}
let _e1046 = phi_6256_;
param_39 = _e1006;
let _e1047 = lfNet_f((&param_39), (&param_40), (&param_41));
let _e1048 = param_40;
c1_ = _e1048;
let _e1049 = param_41;
let _e1050 = (_e1047 * _e1004);
if _e610 {
let _e1051 = c1_;
c1_ = (_e1051 * _e1004);
param_42 = (_e1006 * 3.6f);
let _e1054 = lfHex_f((&param_42), (&param_43));
let _e1055 = param_43;
phi_6343_ = _e1054;
phi_6272_ = _e1055;
if _e572 {
let _e1058 = smoothstep(1.2f, 4f, (_e1004 / (3.6f * _e998)));
phi_6343_ = mix(0.14f, _e1054, _e1058);
phi_6272_ = mix(0.5f, _e1055, _e1058);
}
let _e1062 = phi_6343_;
let _e1064 = phi_6272_;
let _e1066 = c1_[1u];
let _e1067 = abs(_e1066);
let _e1069 = c1_[0u];
param_44 = vec2<f32>((0.02f + (0.96f * clamp((_e1067 * 1.6129032f), 0f, 1f))), clamp(((((_e1069 - (0.75f * _e1067)) - ((1.1f * _e1067) * _e1067)) + 1.7f) * 0.3846154f), 0f, 1f));
let _e1083 = piece_f((&param_44));
m = _e1083;
let _e1086 = m[3u];
let _e1091 = (pow((_e1083.xyz / vec3(max(_e1086, 0.001f))), vec3<f32>(1.5f, 1.5f, 1.5f)) * 1.5f);
let _e1092 = uv_1;
let _e1094 = length((_e1092 - _e994));
phi_6267_ = _e1094;
if _e572 {
phi_6267_ = (_e1094 / _e566);
}
let _e1097 = phi_6267_;
let _e1101 = exp(((-(_e1097) * _e1097) * 4.5f));
let _e1103 = exp((_e1097 * -1.7f));
let _e1104 = uv_1;
param_45 = ((_e1104 * 2.1f) + vec2<f32>((_e513 * 0.05f), (_e513 * -0.03f)));
let _e1111 = noise_f((&param_45));
let _e1112 = smoothstep(0.3f, 0.72f, _e1111);
let _e1126 = ((((0.03f + (((0.5f * _e1103) * _e1103) * (0.4f + (0.6f * _e523)))) + ((0.12f * _e1103) * _e523)) + ((1.5f * _e1101) * _e523)) * mix(0.3f, 1f, _e1112));
let _e1130 = (_e581 > 0f);
phi_6367_ = _e1126;
if _e1130 {
let _e1131 = (*p_7);
let _e1133 = (*p_7);
let _e1135 = dot((_e1131 - vec2<f32>(-0.3f, 0.25f)), (_e1133 - vec2<f32>(-0.3f, 0.25f)));
phi_6367_ = mix(_e1126, (((0.3f + (0.34f * exp((_e1135 * -1.6f)))) * (0.8f + (0.35f * _e523))) * mix(0.8f, 1f, _e1112)), _e581);
}
let _e1148 = phi_6367_;
phi_6335_ = _e1101;
if _e1130 {
phi_6335_ = (_e1101 * (1f - (0.8f * _e581)));
}
let _e1153 = phi_6335_;
let _e1159 = mix(vec3<f32>(0.008f, 0.17f, 0.035f), vec3<f32>(0.2f, 0.6f, 0.02f), vec3((0.5f * (_e1049 + _e1064))));
phi_6403_ = vec3<f32>(0.6f, 0.95f, 0.2f);
phi_6333_ = vec3<f32>(1f, 0.62f, 0.06f);
phi_6332_ = _e1159;
if _e584 {
let _e1160 = uv_1;
let _e1162 = sqrt(_e566);
let _e1163 = vec2(_e1162);
param_46 = (((_e1160 * vec2<f32>(1.1f, 1.7f)) / _e1163) + vec2<f32>(4f, 4f));
let _e1166 = noise_f((&param_46));
let _e1167 = uv_1;
param_47 = (((_e1167 * vec2<f32>(2.6f, 2f)) / _e1163) + vec2<f32>(19f, 19f));
let _e1171 = noise_f((&param_47));
let _e1174 = given.uKind[1i];
let _e1183 = given.uKind[2i];
let _e1189 = mix(mix(_e601, _e1174, vec3(smoothstep(0.3f, 0.7f, (_e1166 + (0.2f * (_e1049 - 0.5f)))))), _e1183, vec3(smoothstep(0.5f, 0.8f, (_e1171 + (0.2f * (_e1064 - 0.5f))))));
phi_6329_ = _e1189;
if (_e556 > 0f) {
let _e1191 = max(_e992, 0.05f);
let _e1194 = ((_e1012 / _e1191) - 0.52f);
let _e1202 = ((abs(_e990) + ((1.6f * _e1194) * _e1194)) + (0.05f * sin(((_e1012 * 40f) / _e1162))));
phi_6329_ = mix(_e1189, mix(mix(mix(_e601, _e1174, vec3(smoothstep(0.41f, 0.33f, _e1202))), _e1183, vec3((smoothstep(0.24f, 0.17f, _e1202) * smoothstep(0.5f, 0.62f, (fract((0.5f * _e988)) + 0.4f))))), _e1183, vec3(smoothstep(0.1f, 0.07f, ((_e1046 / _e1191) + (0.03f * _e1171))))), vec3(_e556));
}
let _e1223 = phi_6329_;
let _e1228 = vec3(_e554);
phi_6403_ = mix(vec3<f32>(0.6f, 0.95f, 0.2f), mix((_e599 * _e599), vec3<f32>(0.7f, 0.7f, 0.7f), vec3<f32>(0.25f, 0.25f, 0.25f)), _e1228);
phi_6333_ = mix(vec3<f32>(1f, 0.62f, 0.06f), ((mix(_e599, _e1223, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e599) * 1.1f), _e1228);
phi_6332_ = mix(_e1159, ((_e1223 * _e1223) * (0.75f + (0.35f * _e1049))), _e1228);
}
let _e1238 = phi_6403_;
let _e1240 = phi_6333_;
let _e1242 = phi_6332_;
let _e1249 = mix(_e1242, _e1240, vec3(clamp(((_e1153 * 0.85f) + ((0.25f * _e1064) * _e1103)), 0f, 1f)));
let _e1261 = ((((_e1249 * _e1148) * mix(1f, ((0.55f + (0.6f * smoothstep(0f, 0.14f, _e1062))) * (0.75f + (0.5f * _e1064))), _e986)) * (0.85f + (0.3f * _e1049))) * 1.7f);
phi_6404_ = _e1261;
if (_e543 > 0f) {
from_ = vec2<f32>(-0.5070201f, 0.86193424f);
let _e1272 = abs(_e990);
let _e1281 = uv_1;
let _e1282 = c1_;
let _e1294 = from_[1u];
let _e1302 = ((((((dot(normalize(vec2<f32>(1f, (-(_e984) * (0.75f + (2.2f * _e1012))))), vec2<f32>(-0.5070201f, 0.86193424f)) * sign(_e990)) * -(exp((_e1272 * -4f)))) * smoothstep(0f, 0.05f, _e1272)) * 0.9f) + (((dot((_e1281 - _e1282), vec2<f32>(-0.5070201f, 0.86193424f)) / _e1004) * 0.75f) * smoothstep(1.6f, 0.5f, (((_e1004 / _e998) * 0.02f) + 0.5f)))) + ((_e984 * _e1294) * (0.3f - (0.75f * exp((_e1012 * -5f))))));
param_48 = ((_e1281 * 60f) / vec2(_e566));
let _e1311 = noise_f((&param_48));
phi_6404_ = mix(_e1261, (((((_e1249 * 1.25f) + vec3<f32>(0.015f, 0.015f, 0.015f)) * ((_e1148 * (0.35f + clamp((0.5f + (0.55f * _e1302)), 0f, 1f))) * (0.8f + (0.4f * _e1311)))) * 1.7f) + (((vec3<f32>(0.02f, 0.02f, 0.02f) + (_e1238 * 0.17f)) * _e1148) * pow(clamp((0.35f + (0.65f * _e1302)), 0f, 1f), 5f))), vec3(_e543));
}
let _e1331 = phi_6404_;
phi_6413_ = _e1331;
if _e602 {
phi_6413_ = mix(_e1331, ((_e1331 * 0.9f) + ((_e606 * 0.35f) * _e1249)), vec3((_e537 * (1f - _e543))));
}
let _e1341 = phi_6413_;
let _e1346 = m[3u];
let _e1352 = m[3u];
let _e1354 = m[3u];
phi_6431_ = _e1238;
if _e602 {
phi_6431_ = mix(_e1238, mix((_e1238 * 0.75f), ((_e599 * _e599) * 0.5f), vec3(_e541)), _e600);
}
let _e1369 = phi_6431_;
let _e1370 = (0.0011f * _e578);
param_49 = _e1050;
param_50 = _e1370;
param_51 = _e996;
let _e1371 = lfLine_f((&param_49), (&param_50), (&param_51));
let _e1372 = (0.006f * _e578);
let _e1378 = (_e1369 * _e1148);
let _e1379 = (_e1378 * 1.1f);
param_52 = ((_e982 - select(0f, 1f, (_e990 < 0f))) + (_e984 * 3f));
let _e1389 = hash11_f((&param_52));
let _e1398 = (abs((fract((((_e1012 * 8f) + _e1389) + (0.12f * sin((_e988 * 6.2831855f))))) - 0.5f)) * 0.125f);
param_53 = _e1398;
param_54 = (0.0014f * _e578);
param_55 = _e996;
let _e1400 = lfLine_f((&param_53), (&param_54), (&param_55));
let _e1411 = given.uKind[2i];
let _e1415 = given.uHigh;
let _e1419 = uv_1;
param_56 = ((_e1419 * 5f) + vec2<f32>((_e515 * 0.7f), 0f));
let _e1424 = noise_f((&param_56));
let _e1436 = ((0.0015f + (0.006f * clamp((1f - (_e1012 / max(_e992, 0.05f))), 0f, 1f))) * _e578);
phi_6504_ = _e1436;
if (_e533 > 0f) {
phi_6504_ = (_e1436 * (1f - (0.4f * _e533)));
}
let _e1442 = phi_6504_;
param_57 = _e980;
param_58 = _e1442;
param_59 = _e996;
let _e1443 = lfLine_f((&param_57), (&param_58), (&param_59));
let _e1464 = given.uKind[1i];
param_60 = (_e982 + _e984);
let _e1466 = hash11_f((&param_60));
let _e1472 = given.uMid;
let _e1484 = uv_1[0u];
let _e1493 = ((0.005f + (0.016f * clamp((1f - ((_e1484 + 1f) * 0.41666666f)), 0f, 1f))) * (0.5f + (0.5f * _e578)));
param_61 = _e1012;
param_62 = _e1493;
param_63 = _e996;
let _e1494 = lfLine_f((&param_61), (&param_62), (&param_63));
let _e1508 = uv_1[0u];
let _e1519 = given.uLow;
let _e1530 = (mix(((mix(((mix((mix(((mix(_e1341, (_e1091 * ((dot(_e1341, vec3<f32>(0.3f, 0.6f, 0.1f)) * 1.6f) + 0.015f)), vec3((0.5f * clamp((_e1346 * 1.3f), 0f, 1f)))) + (((((_e1091 * _e1352) * _e1354) * 0.12f) * smoothstep(0f, 0.01f, _e1050)) * (0.3f + _e1148))) * (1f - ((0.25f * smoothstep(_e1372, _e1370, _e1050)) * _e986))), _e1379, vec3((_e1371 * 0.55f))) * (1f - ((0.2f * smoothstep(0.007f, 0.0014f, _e1398)) * _e986))), _e1379, vec3((_e1400 * 0.5f))) + ((((mix(_e593, (_e1411 * 1.6f), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1415) * max(_e1371, _e1400)) * (0.2f + (1.3f * _e1424))) * 0.7f)) * (1f - (0.35f * smoothstep(((_e1442 * 4f) + _e996), _e1442, _e980)))), (_e1378 * 1.4f), vec3(_e1443)) + ((((mix(_e593, (mix(_e1464, _e599, vec3(_e1466)) * 1.7f), vec3<f32>(0.65f, 0.65f, 0.65f)) * _e1472) * pow((0.5f + (0.5f * sin((((_e1012 * 12f) - (_e515 * 2.6f)) + (_e982 * 2.1f))))), 3f)) * (_e1443 + (0.35f * exp((_e980 * -83.333336f))))) * 0.6f)) * (1f - (0.4f * smoothstep(((_e1493 * 3.5f) + _e996), _e1493, _e1012)))), ((_e1378 * 1.6f) * (0.75f + (0.25f * smoothstep(_e1493, 0f, _e1012)))), vec3(_e1494)) + ((mix(_e593, (_e596 * 1.7f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.04f + ((0.9f * _e1519) * pow((0.5f + (0.5f * sin(((_e1508 * 5f) - (_e515 * 2f))))), 3f)))) * (_e1494 + (0.45f * exp((_e1012 * -33.333336f))))));
let _e1531 = (_e541 > 0f);
phi_6763_ = 0f;
if _e1531 {
let _e1538 = m[3u];
let _e1539 = m[3u];
phi_6763_ = clamp((((max(max((_e1371 * 1.6f), _e1400), (max(_e1443, _e1494) * 1.5f)) + 0.03f) + ((_e1538 * _e1539) * (0.3f + (0.2f * _e1049)))) + (0.5f * exp((-(max(_e1046, 0f)) / _e1372)))), 0f, 1f);
}
let _e1553 = phi_6763_;
phi_6522_ = _e1530;
if _e1531 {
phi_6522_ = mix(_e1530, ((_e1369 * ((_e1148 * 0.9f) + 0.12f)) * (1f - (0.6f * _e537))), vec3(((_e541 * 0.5f) * clamp(((_e1371 * 1.6f) + _e1400), 0f, 1f))));
}
let _e1568 = phi_6522_;
phi_6537_ = _e1568;
if (_e531 > 0f) {
let _e1572 = given.uKind[4i];
let _e1577 = uv_1[0u];
let _e1579 = max((_e1577 + 1.8f), 0f);
phi_6537_ = mix(_e1568, ((mix(_e1572, _e1411, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1572) * _e1148), vec3(((_e531 * _e554) * exp((_e1579 * -2.2f)))));
}
let _e1587 = phi_6537_;
let _e1588 = uv_1[0u];
let _e1591 = uv_1[1u];
let _e1602 = (_e1587 + (vec3<f32>(0.01f, 0.02f, 0.0225f) * exp(-(pow((((((_e1588 * 0.5f) + _e1591) - 0.2f) + (3f * (_e1000 - 0.12f))) * 2.4f), 2f)))));
phi_6548_ = _e1602;
if _e1015 {
let _e1604 = max(_e1046, 0f);
let _e1609 = uv_1;
param_64 = (_e1609 * 4f);
let _e1611 = noise_f((&param_64));
phi_6548_ = (_e1602 * (1f - (((_e549 * 1.25f) * exp((_e1604 * -33.333336f))) * (0.4f + (0.6f * _e1611)))));
}
let _e1618 = phi_6548_;
phi_6759_ = _e1553;
phi_6591_ = (_e523 * (0.4f + (0.6f * _e1112)));
phi_6549_ = (_e1618 + ((((_e593 * _e1148) * 0.5f) * (1f - (0.8f * _e537))) * exp((-(max(_e1046, 0f)) / _e1372))));
} else {
let _e1631 = c1_;
c1_ = (_e1631 * (_e1004 / _e1002));
let _e1634 = c1_[0u];
let _e1637 = c1_[1u];
let _e1639 = c1_[1u];
cc = (vec2<f32>(0.1f, -0.5f) + (vec2<f32>(cos(_e1637), sin(_e1639)) * exp(_e1634)));
let _e1645 = cc[1u];
let _e1647 = q_4[1u];
let _e1652 = step(0.86f, _e1010);
if _e572 {
phi_6112_ = pow((_e571 / _e566), 0.35f);
} else {
phi_6112_ = pow(_e571, 0.35f);
}
let _e1657 = phi_6112_;
let _e1660 = ((18f * _e1657) * (1f + _e533));
let _e1662 = q_4[0u];
let _e1664 = q_4[0u];
let _e1668 = ((_e1662 * _e1660) + (0.3f * sin((_e1664 * 5f))));
let _e1669 = floor(_e1668);
param_65 = _e1669;
let _e1670 = hash11_f((&param_65));
let _e1679 = (_e1010 - 0.86f);
let _e1680 = abs(_e1679);
let _e1681 = (1f - _e1010);
let _e1686 = mix(_e1050, min(((0.5f - abs((fract((_e1668 - ((_e1670 - 0.5f) * 0.3f))) - 0.5f))) / _e1660), (min(_e1680, abs(_e1681)) * _e1008)), _e1652);
param_66 = ((_e1669 * 1.7f) + 4f);
let _e1689 = hash11_f((&param_66));
let _e1690 = mix(_e1049, _e1689, _e1652);
let _e1692 = cc[0u];
at = mix(vec2<f32>(_e1692, ((_e1645 - (_e1647 - (_e1010 * _e1008))) / _e1008)), vec2<f32>(((_e1669 + 0.5f) / _e1660), 0.93f), vec2(_e1652));
let _e1700 = at[0u];
let _e1705 = at[1u];
param_67 = vec2<f32>(clamp(((_e1700 + 0.85f) * 0.625f), 0f, 1f), clamp((1f - _e1705), 0f, 1f));
let _e1709 = piece_f((&param_67));
m_1 = _e1709;
let _e1712 = m_1[3u];
let _e1718 = m_1[3u];
let _e1720 = given.uEnergy;
let _e1724 = clamp((_e1718 * (0.7f + (0.6f * _e1720))), 0f, 1f);
let _e1725 = q_4[0u];
let _e1729 = (_e1010 + ((0.3f * (_e1725 + 1f)) * _e1681));
let _e1732 = (5f * exp2((1.2f * _e533)));
let _e1733 = (_e1729 * _e1732);
let _e1734 = (_e1733 + 0.5f);
let _e1740 = q_4[0u];
let _e1750 = min((((((abs((fract(_e1734) - 0.5f)) / _e1732) * _e1008) / max((1f - (0.3f * (_e1740 + 1f))), 0.2f)) * (1f - _e1652)) + _e1652), (_e1680 * _e1008));
let _e1752 = q_4;
param_68 = (_e1752 * 2.6f);
let _e1754 = noise_f((&param_68));
let _e1759 = q_4[0u];
let _e1765 = ((((((_e1690 * 0.14f) + (1.3f * _e1754)) + (_e1010 * 0.9f)) + (_e1759 * 0.5f)) + (_e1000 * 4f)) + (_e513 * 0.02f));
param_69 = _e1765;
param_70 = vec3<f32>(0.5f, 0.45f, 0.55f);
param_71 = vec3<f32>(0.45f, 0.4f, 0.45f);
param_72 = vec3<f32>(1f, 1f, 1f);
param_73 = vec3<f32>(0f, 0.35f, 0.6f);
let _e1766 = pal_f((&param_69), (&param_70), (&param_71), (&param_72), (&param_73));
phi_6183_ = 0f;
phi_6136_ = _e1766;
if _e584 {
let _e1767 = q_4;
param_74 = (((_e1767 * 3f) / vec2(sqrt(_e566))) + vec2<f32>(4f, 4f));
let _e1773 = noise_f((&param_74));
let _e1776 = given.uKind[1i];
let _e1788 = given.uKind[2i];
let _e1790 = q_4;
param_75 = ((_e1790 * 5f) + vec2<f32>(9f, 9f));
let _e1793 = noise_f((&param_75));
let _e1798 = mix(mix(_e601, _e1776, vec3(smoothstep(0.35f, 0.65f, ((fract((_e1765 * 0.5f)) * 0.5f) + (_e1773 * 0.6f))))), _e1788, vec3(smoothstep(0.55f, 0.8f, ((0.6f * _e1690) + (0.5f * _e1793)))));
phi_6184_ = 0f;
phi_6135_ = _e1798;
if (_e556 > 0f) {
let _e1800 = q_4[0u];
let _e1810 = (((_e1800 + (0.16f * sin((_e1010 * 5f)))) + (0.04f * sin((_e1010 * 31f)))) + (0.04f * _e1773));
let _e1820 = q_4[0u];
let _e1832 = q_4[0u];
let _e1837 = length(vec2<f32>((_e1832 - 0.3f), ((_e1010 - 0.45f) * _e1008)));
phi_6184_ = (smoothstep(0.065f, 0.02f, _e1837) * _e556);
phi_6135_ = mix(_e1798, mix(mix(mix(mix(mix(_e601, _e1776, vec3(smoothstep(0.06f, 0.1f, abs((fract(((_e1810 * 1.25f) + 0.1f)) - 0.5f))))), _e1788, vec3((smoothstep(0.17f, 0.1f, abs(((_e1010 - 0.02f) - (0.05f * abs(sin((_e1820 * 18f))))))) + smoothstep(0.6f, 0.66f, _e1810)))), (_e1788 * 0.5f), vec3(smoothstep(0.125f, 0.115f, _e1837))), _e599, vec3(smoothstep(0.1f, 0.092f, _e1837))), (_e1788 * 0.3f), vec3(smoothstep(0.065f, 0.055f, _e1837))), vec3(_e556));
}
let _e1854 = phi_6184_;
let _e1856 = phi_6135_;
phi_6183_ = _e1854;
phi_6136_ = mix(_e1766, ((_e1856 * _e1856) * 1.15f), vec3(_e554));
}
let _e1862 = phi_6183_;
let _e1864 = phi_6136_;
let _e1865 = q_4[0u];
let _e1867 = q_4[1u];
let _e1880 = exp(-(pow((((((_e1865 * 0.8f) + (_e1867 * 0.6f)) - (0.7f * sin((_e513 * 0.115f)))) + ((_e1690 - 0.5f) * 0.35f)) * 4.5454545f), 2f)));
let _e1881 = smoothstep(0f, 0.016f, _e1686);
let _e1887 = (0.5f + (0.5f * _e1881));
let _e1891 = (((_e1864 * (0.008f + ((0.16f * _e1880) * _e523))) * _e1887) * (0.4f + (1.2f * _e1690)));
phi_6156_ = _e1891;
if (_e543 > 0f) {
let _e1893 = q_4[0u];
let _e1897 = sqrt(_e566);
sv = (vec2<f32>((_e1893 * 46f), (_e1010 * 34f)) / vec2(_e1897));
let _e1901 = sv[1u];
let _e1902 = floor(_e1901);
let _e1909 = sv[0u];
sv[0u] = (_e1909 + (0.5f * (_e1902 - (floor((_e1902 / 2f)) * 2f))));
let _e1911 = sv;
param_76 = floor(_e1911);
let _e1920 = hash21_f((&param_76));
let _e1929 = (*p_7);
let _e1931 = (*p_7);
let _e1933 = dot((_e1929 - vec2<f32>(-0.3f, 0.25f)), (_e1931 - vec2<f32>(-0.3f, 0.25f)));
phi_6156_ = mix(_e1891, ((((_e1864 + vec3<f32>(0.02f, 0.02f, 0.02f)) * mix((0.72f + ((0.42f * smoothstep(0.5f, 0.1f, length((((fract(_e1911) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 0.75f)) - vec2<f32>(0f, 0.12f))))) * (0.6f + (0.8f * _e1920)))), 0.95f, smoothstep(0.35f, 0.8f, ((_e998 * 46f) / _e1897)))) * (((0.35f + (0.45f * exp((_e1933 * -1.4f)))) * (0.75f + (0.45f * _e523))) * (0.8f + (0.35f * sin((_e1733 * 6.2831855f)))))) * (0.8f + (0.3f * _e1881))), vec3(_e543));
}
let _e1956 = phi_6156_;
phi_6185_ = _e1956;
if _e602 {
phi_6185_ = mix(_e1956, ((((_e606 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e1864 * 0.95f)), vec3<f32>(0.75f, 0.75f, 0.75f))) * (0.75f + (0.25f * _e1690))) * (0.8f + (0.2f * _e1881))) + (_e1956 * 0.4f)), vec3((_e537 * (1f - _e543))));
}
let _e1974 = phi_6185_;
let _e1977 = given.uKind[4i];
let _e1981 = given.uHits;
let _e1983 = given.uCue;
let _e2003 = given.uHigh;
let _e2006 = q_4;
param_77 = ((_e2006 * 14f) + vec2<f32>((_e515 * 0.8f), (_e1690 * 9f)));
let _e2012 = noise_f((&param_77));
let _e2015 = (((_e1974 + (((_e1977 * _e1862) * 0.6f) * clamp((_e1981 + _e1983), 0f, 1f))) + ((((((pow((_e1709.xyz / vec3(max(_e1712, 0.001f))), vec3<f32>(1.3f, 1.3f, 1.3f)) * 1.3f) * mix(vec3<f32>(1f, 1f, 1f), (_e1864 * 1.6f), vec3<f32>(0.4f, 0.4f, 0.4f))) * _e1724) * (0.15f + (1.3f * _e1724))) * (0.4f + (0.6f * _e1881))) * (0.55f + (0.45f * _e1690)))) + (((_e1864 * _e2003) * 0.25f) * pow(_e2012, 3f)));
phi_6231_ = _e2015;
if _e584 {
phi_6231_ = (_e2015 + ((((((_e1864 * _e554) * (0.1f + (0.25f * _e523))) * (0.6f + (0.6f * _e1690))) * _e1887) * (1f - _e543)) * (1f - _e537)));
}
let _e2031 = phi_6231_;
let _e2036 = ((0.07f + ((0.5f * _e1880) * _e523)) + (0.5f * _e1724));
phi_6229_ = _e2036;
if (_e581 > 0f) {
phi_6229_ = mix(_e2036, (0.4f + (0.4f * _e1724)), (_e581 * (1f - (0.75f * _e537))));
}
let _e2045 = phi_6229_;
param_78 = _e1686;
param_79 = ((0.0011f * _e578) * (1f + _e537));
param_80 = _e996;
let _e2049 = lfLine_f((&param_78), (&param_79), (&param_80));
let _e2050 = (_e593 * _e2045);
let _e2054 = given.uKind[2i];
let _e2059 = q_4;
param_81 = ((_e2059 * 6f) + vec2<f32>((_e515 * 0.6f), 0f));
let _e2064 = noise_f((&param_81));
param_82 = _e1750;
param_83 = (0.0024f * _e578);
param_84 = _e996;
let _e2070 = lfLine_f((&param_82), (&param_83), (&param_84));
let _e2071 = q_4[0u];
let _e2081 = pow((0.5f + (0.5f * sin((((_e2071 * 9f) - (_e515 * 2.4f)) + (floor(_e1734) * 1.9f))))), 3f);
let _e2085 = given.uKind[1i];
let _e2093 = given.uMid;
let _e2097 = ((_e2050 * 0.6f) + (((mix(_e593, (mix(_e2085, _e599, vec3(fract((_e1729 * 2.5f)))) * 1.7f), vec3<f32>(0.65f, 0.65f, 0.65f)) * _e2093) * _e2081) * 1.2f));
phi_6233_ = _e2097;
if (_e533 > 0f) {
phi_6233_ = mix(_e2097, (_e593 * (0.1f + _e2045)), vec3(((0.8f * _e533) * (1f - _e537))));
}
let _e2107 = phi_6233_;
let _e2118 = (_e1681 * _e1008);
param_85 = _e2118;
param_86 = (0.006f * _e578);
param_87 = _e996;
let _e2120 = lfLine_f((&param_85), (&param_86), (&param_87));
let _e2121 = q_4[0u];
let _e2128 = pow((0.5f + (0.5f * sin(((_e2121 * 5f) - (_e515 * 2f))))), 3f);
let _e2135 = given.uLow;
let _e2140 = ((_e593 * (0.1f + (_e2045 * 0.9f))) + (mix(_e593, (_e596 * 1.7f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.05f + ((1.3f * _e2135) * _e2128))));
let _e2151 = q_4[0u];
let _e2153 = q_4[0u];
let _e2169 = mix((mix((mix(mix(_e2031, ((_e2050 * 0.5f) + (((mix(_e593, (_e2054 * 1.5f), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e2003) * 0.5f) * _e2064)), vec3(_e2049)), _e2107, vec3(_e2070)) + ((((_e2107 * 0.25f) * exp((_e1750 * -100f))) * _e2093) * _e2081)), _e2140, vec3(_e2120)) + ((((_e2140 * 0.3f) * exp((_e2118 * -33.333336f))) * _e2135) * _e2128)), ((vec3<f32>(0.25f, 0.1f, 0.03f) * (0.3f + _e2045)) + ((_e1977 * 1.6f) * clamp((_e1981 + (0.7f * _e1983)), 0f, 1f))), vec3((smoothstep(0f, 0.008f, min(min((_e2151 - 0.44f), (0.57f - _e2153)), (_e1679 * _e1008))) * 0.9f)));
phi_6261_ = _e2169;
if _e1015 {
let _e2171 = max(_e1046, 0f);
phi_6261_ = (_e2169 * (1f - ((_e549 * 1.1666666f) * exp((_e2171 * -40f)))));
}
let _e2179 = phi_6261_;
let _e2183 = -(max(_e1046, 0f));
phi_6793_ = 0f;
if (_e541 > 0f) {
phi_6793_ = clamp((((max((_e2049 * 1.5f), max(_e2070, _e2120)) + 0.04f) + ((_e1724 * _e1724) * 0.5f)) + (0.5f * exp((_e2183 / (0.005f * _e578))))), 0f, 1f);
}
let _e2204 = phi_6793_;
phi_6759_ = _e2204;
phi_6591_ = (_e523 * 0.7f);
phi_6549_ = (_e2179 + (((_e593 * 0.2f) * _e2045) * exp((_e2183 / (0.004f * _e578)))));
}
let _e2206 = phi_6759_;
let _e2208 = phi_6591_;
let _e2210 = phi_6549_;
let _e2211 = vec2(_e518);
let _e2215 = uv_1;
param_88 = _e2215;
param_89 = _e2210;
param_90 = _e994;
param_91 = _e998;
param_92 = select(vec2<f32>(1f, 1f), vec2<f32>(1.05f, 0.5f), _e2211);
param_93 = select(vec2<f32>(0f, 0f), vec2<f32>(0f, 0.05f), _e2211);
param_94 = select(1f, 0.55f, _e518);
param_95 = _e2208;
let _e2216 = lfDew_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95));
phi_6715_ = _e2216;
if (_e546 > 0f) {
let _e2221 = uv_1;
param_96 = _e2221;
param_97 = _e2216;
param_98 = _e994;
param_99 = _e998;
param_100 = _e546;
param_101 = _e2208;
param_102 = (select(1f, 0.62f, _e518) * sqrt(_e566));
let _e2222 = lfBeads_f((&param_96), (&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
phi_6715_ = _e2222;
}
let _e2224 = phi_6715_;
if _e518 {
let _e2225 = (*p_7);
param_103 = _e2225;
param_104 = vec3<f32>(0.3f, 0.2f, 0.06f);
param_105 = vec3<f32>(0.03f, 0.12f, 0.14f);
let _e2226 = lfBokeh_f((&param_103), (&param_104), (&param_105));
phi_6609_ = (_e2226 * (0.03f + (0.08f * _e520)));
} else {
let _e2230 = (*p_7);
param_106 = _e2230;
param_107 = vec3<f32>(0.5f, 0.36f, 0.08f);
param_108 = vec3<f32>(0.06f, 0.25f, 0.1f);
let _e2231 = lfBokeh_f((&param_106), (&param_107), (&param_108));
phi_6609_ = (vec3<f32>(0.004f, 0.012f, 0.007f) + (_e2231 * (0.1f + (0.25f * _e520))));
}
let _e2237 = phi_6609_;
phi_6642_ = _e2237;
if (_e536 != 0f) {
if _e602 {
phi_6630_ = (_e606 * (1f - ((0.6f * (1f - (0.75f * _e541))) * smoothstep((-0.16f * sqrt(_e566)), 0.02f, _e1046))));
} else {
let _e2248 = (*p_7);
param_109 = _e2248;
let _e2249 = lfBehind_f((&param_109));
phi_6630_ = _e2249;
}
let _e2251 = phi_6630_;
phi_6642_ = mix(_e2237, _e2251, vec3(abs(_e536)));
}
let _e2256 = phi_6642_;
phi_6688_ = _e2256;
if ((_e610 && (_e583 > 0f)) && (_e531 < 1f)) {
let _e2262 = uv_1[1u];
let _e2264 = uv_1[0u];
let _e2267 = uv_1[0u];
param_110 = abs((_e2262 + ((0.04f * (_e2264 + 2f)) * (_e2267 + 2f))));
param_111 = 0.03f;
param_112 = _e996;
let _e2272 = lfLine_f((&param_110), (&param_111), (&param_112));
let _e2273 = uv_1[0u];
let _e2276 = uv_1[0u];
phi_6688_ = mix(_e2256, mix(((_e599 * _e599) * 0.3f), (_e593 * 0.25f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((((_e2272 * step(_e2273, -1.7f)) * smoothstep(-3.1f, -2.9f, _e2276)) * _e583) * (1f - _e531))));
}
let _e2289 = phi_6688_;
phi_6815_ = _e2289;
phi_6753_ = _e2224;
if _e518 {
let _e2292 = (0.03f * sin((_e513 * 0.09f)));
let _e2293 = (-0.72f + _e2292);
param_113 = _e2293;
let _e2294 = rot_f((&param_113));
let _e2295 = (*p_7);
q2_ = (((_e2294 * (_e2295 - vec2<f32>(-0.25f, 0.1f))) * 0.8f) + vec2<f32>(-0.25f, 0f));
if (_e527 > 0f) {
let _e2301 = q2_;
param_114 = _e2293;
let _e2302 = rot_f((&param_114));
let _e2303 = (*p_7);
q2_ = mix(_e2301, (((_e2302 * (_e2303 - vec2<f32>(-0.25f, 0.1f))) * (0.8f * _e566)) + vec2<f32>(-0.55f, 0f)), vec2(_e527));
}
let _e2311 = (_e531 > 0f);
if _e2311 {
let _e2312 = q2_;
param_115 = (-0.22f + _e2292);
let _e2314 = rot_f((&param_115));
let _e2316 = (*p_7)[0u];
let _e2323 = (*p_7)[1u];
q2_ = mix(_e2312, (((_e2314 * vec2<f32>(abs((_e2316 - (0.02f * sin((_e513 * 0.12f))))), (_e2323 - 0.02f))) * (0.86f * _e566)) + vec2<f32>(-0.83f, 0f)), vec2(_e531));
}
let _e2332 = q2_;
param_116 = _e2332;
let _e2333 = lfWingShape_f((&param_116), (&param_117), (&param_118));
let _e2334 = param_117;
phi_6681_ = _e2333;
if _e2311 {
phi_6681_ = (_e2333 * (1f + (2f * _e531)));
}
let _e2339 = phi_6681_;
let _e2341 = q2_[0u];
let _e2346 = (_e2334 + ((0.3f * (_e2341 + 1f)) * (1f - _e2334)));
let _e2356 = ((pow(abs(cos((_e2346 * 15.707964f))), 6f) * (1f - smoothstep(0.8f, 0.9f, _e2334))) + smoothstep(0.84f, 0.99f, _e2334));
phi_6674_ = _e2356;
if _e2311 {
let _e2358 = q2_;
param_119 = ((_e2358 * vec2<f32>(13f, 17f)) * _e571);
let _e2361 = lfHex_f((&param_119), (&param_120));
phi_6674_ = mix(_e2356, max((0.5f * _e2356), (smoothstep(0.1f, 0.02f, _e2361) * step(_e2334, 0.9f))), _e531);
}
let _e2368 = phi_6674_;
let _e2370 = q2_[0u];
param_121 = (((_e2334 * 0.9f) + (_e2370 * 0.5f)) + (_e1000 * 4f));
param_122 = vec3<f32>(0.5f, 0.45f, 0.55f);
param_123 = vec3<f32>(0.45f, 0.4f, 0.45f);
param_124 = vec3<f32>(1f, 1f, 1f);
param_125 = vec3<f32>(0f, 0.35f, 0.6f);
let _e2375 = pal_f((&param_121), (&param_122), (&param_123), (&param_124), (&param_125));
let _e2381 = (((_e2375 * 0.012f) + ((_e593 * 0.04f) * _e2368)) * (_e522 + 0.75f));
let _e2382 = (_e543 > 0f);
phi_6694_ = _e2381;
if (_e584 || _e2382) {
let _e2386 = given.uKind[1i];
let _e2387 = q2_;
param_126 = (_e2387 * 4f);
let _e2389 = noise_f((&param_126));
let _e2392 = mix(_e2386, _e601, vec3(smoothstep(0.3f, 0.7f, _e2389)));
phi_6675_ = _e2392;
if (_e556 > 0f) {
let _e2396 = given.uKind[2i];
let _e2397 = q2_[0u];
phi_6675_ = mix(_e2392, _e2396, vec3((_e556 * smoothstep(0.06f, 0.1f, abs((fract(((_e2397 * 1.4f) + (0.12f * sin((_e2334 * 6f))))) - 0.5f))))));
}
let _e2411 = phi_6675_;
phi_6694_ = mix(_e2381, ((((mix((_e2375 * _e2375), (_e2411 * _e2411), vec3(_e554)) * ((0.03f + (0.3f * _e543)) + ((0.12f * _e531) * _e554))) * (0.5f + (0.6f * _e523))) * (1f - (0.45f * _e2368))) + ((_e593 * 0.06f) * _e2368)), vec3(max(_e543, _e554)));
}
let _e2435 = phi_6694_;
phi_6691_ = _e2289;
if _e602 {
phi_6691_ = (_e2289 * (1f - ((0.45f * _e537) * smoothstep((-0.12f * sqrt(_e566)), 0.02f, _e2339))));
}
let _e2444 = phi_6691_;
phi_6697_ = _e2444;
if _e2382 {
phi_6697_ = (_e2444 * (1f - ((0.9f * _e543) * smoothstep(-0.01f, 0.03f, _e2339))));
}
let _e2451 = phi_6697_;
phi_6695_ = _e2435;
if _e2311 {
phi_6695_ = (_e2435 * (1f + (1.5f * _e531)));
}
let _e2456 = phi_6695_;
phi_6698_ = _e2456;
if _e602 {
phi_6698_ = mix(_e2456, ((_e2451 * 0.3f) * _e2375), vec3(((_e537 * (1f - _e543)) * 0.5f)));
}
let _e2465 = phi_6698_;
let _e2466 = smoothstep(-0.01f, 0.03f, _e2339);
phi_6815_ = (_e2451 + (_e2465 * _e2466));
phi_6753_ = (_e2224 + (((_e2465 * 0.5f) * (1f - _e543)) * _e2466));
}
let _e2475 = phi_6815_;
let _e2477 = phi_6753_;
phi_6817_ = _e2206;
phi_6816_ = _e2477;
if ((_e546 < 0f) || (_e566 != 1f)) {
let _e2482 = given.uHits;
let _e2486 = given.uCue;
let _e2496 = (clamp(((_e2482 * step(0.8f, _e1049)) + (_e2486 * step(0.6f, fract((_e1049 * 7.3f))))), 0f, 1f) * (0.4f + (0.6f * smoothstep(0f, 0.3f, _e1047))));
let _e2499 = given.uKind[4i];
phi_6817_ = max(_e2206, (0.6f * _e2496));
phi_6816_ = mix(_e2477, (((_e2499 * _e2499) * 1.3f) + (_e2477 * 0.3f)), vec3((0.75f * _e2496)));
}
let _e2510 = phi_6817_;
let _e2512 = phi_6816_;
phi_6819_ = _e2512;
if (_e541 > 0f) {
phi_6819_ = mix((_e2475 * mix(1f, 0.85f, _e537)), _e2512, vec3(mix(1f, _e2510, _e541)));
}
let _e2520 = phi_6819_;
let _e2524 = mix(_e2475, _e2520, vec3(smoothstep(-(_e996), _e996, _e1046)));
phi_6920_ = _e2524;
if (_e978 < 0.2f) {
let _e2527 = (*p_7)[1u];
let _e2528 = (_e2527 - 0.06f);
let _e2530 = ((_e2527 - 0.099999994f) * 10f);
let _e2544 = cos((_e2528 * 90f));
let _e2548 = max((0.04f * sqrt(clamp((1f - (_e2530 * _e2530)), 0f, 1f))), (((0.024f * sqrt(clamp((1f + (_e2528 * 2.3809524f)), 0f, 1f))) * step(_e2528, 0.06f)) * (1f + (0.1f * _e2544))));
let _e2549 = (_e2548 - _e978);
let _e2556 = given.uKind[2i];
let _e2568 = given.uLow;
phi_6920_ = mix(_e2524, ((mix((_e593 * 0.1f), ((_e2556 * _e2556) * 0.5f), vec3((0.4f + (0.5f * _e554)))) * (0.15f + (0.9f * sqrt(clamp((_e2549 / max(_e2548, 0.001f)), 0f, 1f))))) * ((0.7f + (0.5f * _e2568)) + (0.3f * _e2544))), vec3(((smoothstep(-0.002f, 0.002f, _e2549) * step(0.0001f, _e2548)) * _e531)));
}
let _e2581 = phi_6920_;
let _e2585 = (*p_7);
let _e2586 = (*p_7);
let _e2591 = (_e2581 * (1f - ((0.45f * (1f - (0.6f * _e537))) * min(dot(_e2585, _e2586), 1f))));
param_127 = (max(mix(vec3(dot(_e2591, vec3<f32>(0.3f, 0.6f, 0.1f))), _e2591, vec3<f32>(1.2f, 1.2f, 1.2f)), vec3<f32>(0f, 0f, 0f)) * 1.3f);
let _e2597 = screenOf_f((&param_127));
return _e2597;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_128: f32;
var phi_6921_: f32;
let _e401 = given.uStand[0u];
param_128 = _e401;
let _e402 = rot_f((&param_128));
let _e403 = (*p_8);
(*p_8) = (_e402 * _e403);
let _e407 = given.uBend[0u];
if (_e407 > 1.5f) {
let _e409 = (6.2831855f / _e407);
let _e410 = (*p_8);
let _e411 = length(_e410);
if (_e411 > 0.00001f) {
let _e414 = (*p_8)[1u];
let _e416 = (*p_8)[0u];
phi_6921_ = atan2(_e414, _e416);
} else {
phi_6921_ = 0f;
}
let _e419 = phi_6921_;
let _e426 = abs(((_e419 - (floor((_e419 / _e409)) * _e409)) - (3.1415927f / _e407)));
(*p_8) = (vec2<f32>(cos(_e426), sin(_e426)) * _e411);
}
let _e433 = given.uBend[1u];
let _e435 = (*p_8);
let _e436 = (*p_8);
let _e441 = (*p_8);
(*p_8) = (_e441 * max(0.2f, (1f + ((0.55f * _e433) * dot(_e435, _e436)))));
let _e445 = given.uBend[2u];
let _e448 = (*p_8)[1u];
let _e451 = given.uTime;
let _e455 = (*p_8)[1u];
let _e463 = (*p_8)[0u];
let _e468 = (*p_8)[0u];
let _e477 = (*p_8);
(*p_8) = (_e477 + (vec2<f32>((sin(((_e448 * 9f) + (_e451 * 0.53f))) + (0.6f * sin(((_e455 * 21f) - (_e451 * 0.71f))))), (sin(((_e463 * 8f) - (_e451 * 0.47f))) + (0.6f * sin(((_e468 * 19f) + (_e451 * 0.67f)))))) * (0.02f * _e445)));
let _e479 = (*p_8);
let _e482 = given.uStand[3u];
let _e486 = given.uStand;
return ((_e479 / vec2(_e482)) + _e486.yz);
}
fn main_1() {
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec3<f32>;
var param_132: vec2<f32>;
var param_133: vec3<f32>;
var param_134: f32;
var param_135: vec3<f32>;
var param_136: vec2<f32>;
var phi_5948_: vec2<f32>;
var phi_5949_: vec3<f32>;
let _e406 = gl_FragCoord_1[0u];
let _e409 = given.uRes[1u];
let _e411 = gl_FragCoord_1[1u];
let _e413 = gl_FragCoord_1;
let _e418 = vec4<f32>(_e406, (_e409 - _e411), _e413.z, _e413.w).xy;
let _e420 = given.uRes;
let _e424 = ((_e418 - (_e420 * 0.5f)) / vec2(_e409));
let _e426 = given.uSize;
let _e429 = (_e424 / vec2((0.5f + _e426)));
let _e431 = given.uWorld;
let _e432 = (_e431 > 0.5f);
phi_5948_ = _e429;
if _e432 {
param_129 = _e429;
let _e433 = worldStand_f((&param_129));
phi_5948_ = _e433;
}
let _e435 = phi_5948_;
param_130 = _e435;
let _e436 = render_f((&param_130));
let _e437 = max(_e436, vec3<f32>(0f, 0f, 0f));
phi_5949_ = _e437;
if _e432 {
param_131 = _e437;
param_132 = _e424;
let _e438 = worldColour_f((&param_131), (&param_132));
phi_5949_ = _e438;
}
let _e440 = phi_5949_;
param_133 = _e440;
let _e442 = given.uHue;
param_134 = _e442;
let _e443 = hueShift_f((&param_133), (&param_134));
param_135 = _e443;
let _e444 = grade_f((&param_135));
let _e446 = given.uTime;
param_136 = (_e418 + vec2((fract(_e446) * 91.7f)));
let _e451 = hash21_f((&param_136));
let _e456 = clamp((_e444 + vec3(((_e451 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e456.x, _e456.y, _e456.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
