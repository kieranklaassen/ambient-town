struct TcC {
c: vec2<f32>,
r: f32,
d: f32,
k: f32,
rim: f32,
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
var<private> tcM: f32;
var<private> tcB: vec4<f32>;
var<private> tcX: vec4<f32>;
var<private> tcY: vec4<f32>;
var<private> tcK: vec4<f32>;
var<private> tcBend: f32;
var<private> tcBare: f32;
var<private> tcFar1_: f32;
var<private> tcLamp: f32;
var<private> tcPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e465 = (*p);
(*p) = fract((_e465 * vec2<f32>(105.354f, 406.228f)));
let _e468 = (*p);
let _e469 = (*p);
let _e472 = (*p);
(*p) = (_e472 + vec2(dot(_e468, (_e469 + vec2<f32>(47.04f, 47.04f)))));
let _e476 = (*p)[0u];
let _e478 = (*p)[1u];
return fract((_e476 * _e478));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e465 = (*c);
let _e473 = (*c)[2u];
let _e477 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e465.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e477)) * _e473);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e467 = (*c_1);
let _e472 = (*c_1);
let _e478 = (*c_1)[2u];
let _e480 = (*c_1)[1u];
let _e483 = mix(vec4<f32>(_e467.z, _e467.y, -1f, 0.6666667f), vec4<f32>(_e472.y, _e472.z, 0f, -0.33333334f), vec4(step(_e478, _e480)));
q = _e483;
let _e486 = (*c_1)[0u];
let _e491 = (*c_1)[0u];
let _e496 = q[0u];
let _e497 = (*c_1)[0u];
r = mix(vec4<f32>(_e483.x, _e483.y, _e483.w, _e486), vec4<f32>(_e491, _e483.y, _e483.z, _e483.x), vec4(step(_e496, _e497)));
let _e502 = r[0u];
let _e504 = r[3u];
let _e506 = r[1u];
let _e508 = (_e502 - min(_e504, _e506));
let _e510 = r[2u];
let _e511 = r[3u];
let _e512 = r[1u];
let _e519 = r[0u];
let _e522 = r[0u];
return vec3<f32>(abs((_e510 + ((_e511 - _e512) / ((6f * _e508) + 0.000001f)))), (_e508 / (_e519 + 0.000001f)), _e522);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6155_: bool;
let _e469 = given.uCalm;
let _e470 = (_e469 <= 0f);
phi_6155_ = _e470;
if _e470 {
let _e472 = given.uPull;
phi_6155_ = (_e472 <= 0f);
}
let _e475 = phi_6155_;
if _e475 {
let _e476 = (*c_2);
return _e476;
}
let _e477 = (*c_2);
param = _e477;
let _e478 = gradeToHsv_f((&param));
h = _e478;
let _e480 = given.uArcMid;
let _e482 = given.uArcWide;
let _e484 = h[0u];
let _e492 = h[1u];
let _e495 = h[2u];
param_1 = vec3<f32>(fract((_e480 + (_e482 * sin((6.2831855f * (_e484 - 0.32f)))))), (_e492 * 0.9f), _e495);
let _e497 = gradeToRgb_f((&param_1));
let _e498 = (*c_2);
let _e500 = given.uPull;
(*c_2) = mix(_e498, _e497, vec3(_e500));
let _e503 = (*c_2);
let _e505 = (*c_2);
(*c_2) = mix(_e505, vec3(dot(_e503, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e469));
let _e509 = min(_e469, 0.5f);
let _e510 = (*c_2);
return ((_e510 * (1f - (0.2f * _e509))) + vec3((0.024f * _e509)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e466 = (*turn);
let _e467 = (_e466 * 6.2831855f);
let _e468 = cos(_e467);
let _e469 = (*c_3);
let _e471 = (*c_3);
let _e476 = (*c_3);
return (((_e469 * _e468) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e471) * sin(_e467))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e476)) * (1f - _e468)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e465 = (*c_4);
return dot(_e465, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7513_: f32;
var phi_7514_: vec3<f32>;
var phi_7515_: f32;
let _e469 = (*c_5);
let _e473 = given.uTouch[0u];
(*c_5) = (min(_e469, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e473)));
let _e477 = (*c_5);
let _e480 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e477, vec3((1f + (select(1.1f, 0.7f, (_e480 < 0f)) * _e480)))), vec3<f32>(0f, 0f, 0f));
let _e488 = (*c_5);
param_2 = _e488;
let _e489 = worldLight_f((&param_2));
let _e492 = given.uTouch[3u];
phi_7513_ = _e489;
if (_e492 > 0f) {
let _e494 = (*c_5);
(*c_5) = max((_e494 + vec3((_e492 * (1f - (2f * min(_e489, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e502 = (*c_5);
param_3 = _e502;
let _e503 = worldLight_f((&param_3));
phi_7513_ = _e503;
}
let _e505 = phi_7513_;
let _e507 = given.uToned;
if (_e507 > 0f) {
let _e509 = clamp(_e505, 0f, 1f);
if (_e509 < 0.5f) {
let _e513 = given.uTones[0i];
let _e516 = given.uTones[1i];
phi_7514_ = mix(_e513, _e516, vec3(smoothstep(0f, 0.5f, _e509)));
} else {
let _e522 = given.uTones[1i];
let _e525 = given.uTones[2i];
phi_7514_ = mix(_e522, _e525, vec3(smoothstep(0.5f, 1f, _e509)));
}
let _e530 = phi_7514_;
let _e531 = (*c_5);
(*c_5) = mix(_e531, _e530, vec3(_e507));
}
let _e534 = (*c_5);
param_4 = _e534;
let _e535 = worldLight_f((&param_4));
let _e537 = (*c_5);
let _e540 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e535), _e537, vec3((1f + (select(1.2f, 1f, (_e540 < 0f)) * _e540)))), vec3<f32>(0f, 0f, 0f));
let _e550 = given.uMist[3u];
if (_e550 > 0f) {
let _e553 = (*p_1)[1u];
let _e555 = clamp((0.5f + _e553), 0f, 1f);
let _e557 = given.uMistFrom;
if (_e557 < 0f) {
phi_7515_ = mix(1f, (1f - _e555), -(_e557));
} else {
phi_7515_ = mix(1f, _e555, _e557);
}
let _e564 = phi_7515_;
let _e565 = (*c_5);
let _e567 = given.uMist;
(*c_5) = mix(_e565, _e567.xyz, vec3(clamp((_e550 * mix(1f, (1.4f * _e564), abs(_e557))), 0f, 1f)));
}
let _e576 = (*c_5);
let _e578 = given.uEdge;
let _e579 = (*p_1);
return (_e576 * (1f - (_e578 * smoothstep(0.3f, 1.05f, length((_e579 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tcBeyond_f(col: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e466 = (*p_2);
let _e473 = given.uOwn[2i];
let _e474 = max(_e473, 0f);
let _e475 = (*col);
return ((_e475 * (0.62f - ((0.45f * (1f - smoothstep(0.34f, 0.62f, length((_e466 - vec2<f32>(0.1f, -0.1f)))))) * (1f - (0.3f * _e474))))) * (1f + (0.5f * _e474)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e470 = (*p_3);
let _e471 = floor(_e470);
let _e472 = (*p_3);
let _e473 = fract(_e472);
f = ((_e473 * _e473) * (vec2<f32>(3f, 3f) - (_e473 * 2f)));
param_5 = _e471;
let _e478 = hash21_f((&param_5));
param_6 = (_e471 + vec2<f32>(1f, 0f));
let _e480 = hash21_f((&param_6));
let _e482 = f[0u];
param_7 = (_e471 + vec2<f32>(0f, 1f));
let _e485 = hash21_f((&param_7));
param_8 = (_e471 + vec2<f32>(1f, 1f));
let _e487 = hash21_f((&param_8));
let _e488 = f[0u];
let _e491 = f[1u];
return mix(mix(_e478, _e480, _e482), mix(_e485, _e487, _e488), _e491);
}
fn tcGround_f(c_6: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e470 = (*p_4);
param_9 = ((_e470 * 2.3f) + vec2<f32>(11f, 11f));
let _e473 = noise_f((&param_9));
let _e474 = (*p_4);
param_10 = (_e474 * 61f);
let _e476 = noise_f((&param_10));
let _e478 = (*p_4);
param_11 = (_e478 * 170f);
let _e480 = noise_f((&param_11));
let _e483 = (0.5f * (_e476 + _e480));
let _e486 = given.uOwn[2i];
if (_e486 > 0f) {
let _e488 = (*c_6);
let _e491 = given.uKind[1i];
return mix(_e488, (mix(vec3<f32>(0.83f, 0.815f, 0.775f), _e491, vec3<f32>(0.14f, 0.14f, 0.14f)) * ((0.95f + (0.07f * _e473)) + (0.07f * (_e483 - 0.5f)))), vec3(_e486));
}
let _e501 = (*c_6);
let _e504 = given.uKind[0i];
let _e512 = (*soft);
return mix(_e501, ((vec3<f32>(0.02f, 0.023f, 0.031f) + ((_e504 * 0.07f) * _e504)) * ((0.7f + (0.5f * _e473)) + ((0.4f * (_e483 - 0.5f)) * _e512))), vec3(-(_e486)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e465 = (*a);
let _e466 = cos(_e465);
let _e467 = (*a);
let _e468 = sin(_e467);
return mat2x2<f32>(vec2<f32>(_e466, -(_e468)), vec2<f32>(_e468, _e466));
}
fn fbm_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_12: vec2<f32>;
var param_13: f32;
var phi_6330_: f32;
var phi_6329_: f32;
var phi_6328_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_6330_ = 0.5f;
phi_6329_ = 0f;
phi_6328_ = 0i;
loop {
let _e468 = phi_6330_;
let _e470 = phi_6329_;
let _e472 = phi_6328_;
local = _e470;
if (_e472 < 5i) {
let _e474 = (*p_5);
param_12 = _e474;
let _e475 = noise_f((&param_12));
param_13 = 0.5f;
let _e478 = rot_f((&param_13));
let _e479 = (*p_5);
(*p_5) = (((_e478 * _e479) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e468 * 0.5f);
local_2 = (_e470 + (_e468 * _e475));
continue;
} else {
break;
}
continuing {
let _e489 = local_1;
phi_6330_ = _e489;
let _e492 = local_2;
phi_6329_ = _e492;
phi_6328_ = (_e472 + 1i);
}
}
let _e486 = local;
return _e486;
}
fn tcSky_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_14: vec2<f32>;
let _e467 = (*p_6)[1u];
let _e471 = (*p_6);
let _e474 = given.uTime;
param_14 = ((_e471 * vec2<f32>(2.2f, 8f)) + vec2<f32>((_e474 * 0.006f), 3f));
let _e478 = fbm_f((&param_14));
let _e479 = vec3(clamp(((_e467 - 0.28f) * 4f), 0f, 1f));
let _e483 = given.uKind[1i];
let _e487 = given.uKind[0i];
let _e494 = given.uOwn[2i];
let _e506 = given.uLevel;
return ((mix(mix(mix(vec3<f32>(0.8f, 0.755f, 0.69f), vec3<f32>(0.5f, 0.555f, 0.6f), _e479), mix(mix(vec3<f32>(0.93f, 0.91f, 0.87f), _e483, vec3<f32>(0.2f, 0.2f, 0.2f)), mix(vec3<f32>(0.72f, 0.76f, 0.8f), _e487, vec3<f32>(0.25f, 0.25f, 0.25f)), _e479), vec3(max(_e494, 0f))), mix(mix(vec3<f32>(0.13f, 0.14f, 0.17f), _e483, vec3<f32>(0.16f, 0.16f, 0.16f)), vec3<f32>(0.02f, 0.024f, 0.036f), _e479), vec3(max(-(_e494), 0f))) * (0.9f + (0.2f * _e478))) * (0.9f + (0.2f * _e506)));
}
fn tcEye_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var v: vec3<f32>;
var param_15: f32;
var param_16: f32;
tcBare = 0f;
tcFar1_ = 0f;
tcLamp = 1f;
let _e470 = given.uOwn[3i];
if (_e470 > 0f) {
let _e472 = (0.43f / _e470);
let _e473 = (*p_7);
let _e475 = (_e473 / vec2(_e472));
let _e476 = dot(_e475, _e475);
if (_e476 >= 1f) {
tcBare = (((sqrt(_e476) - 1f) * _e472) + 0.0001f);
let _e482 = (*p_7);
return _e482;
}
let _e487 = vec3<f32>(_e475.x, _e475.y, sqrt((1f - _e476)));
v = _e487;
let _e490 = given.uOwn[2i];
tcLamp = mix(1f, (((0.12f + (0.2f * max(_e490, 0f))) + (1.15f * max(dot(_e487, vec3<f32>(-0.5f, 0.55f, 0.67f)), 0f))) * (1f - ((0.35f * _e476) * _e476))), _e470);
let _e504 = v[2u];
let _e505 = (_e470 * _e470);
let _e508 = given.uTime;
param_15 = ((_e505 * 0.45f) * sin((_e508 * 0.021f)));
let _e517 = rot_f((&param_15));
let _e518 = v;
let _e520 = (_e517 * _e518.yz);
v[1u] = _e520.x;
v[2u] = _e520.y;
param_16 = ((_e505 * 0.9f) * sin(((_e508 * 0.017f) + 0.6f)));
let _e524 = rot_f((&param_16));
let _e525 = v;
let _e527 = (_e524 * _e525.xz);
v[0u] = _e527.x;
v[2u] = _e527.y;
let _e531 = v[2u];
let _e533 = max((1f + _e531), 0.02f);
let _e538 = tcPx;
tcPx = (_e538 * ((2f / _e533) / max(sqrt(_e504), 0.3f)));
let _e541 = v;
return ((_e541.xy * (0.86f / _e470)) / vec2(_e533));
}
let _e549 = (*p_7)[1u];
let _e551 = (1f - ((_e470 * -2.6f) * _e549));
if (_e551 < 0.03f) {
tcBare = -1f;
let _e553 = (*p_7);
return _e553;
}
tcFar1_ = (1f - smoothstep(0.03f, 0.5f, _e551));
let _e556 = mix(1f, 2.1f, -(_e470));
let _e559 = tcPx;
tcPx = (_e559 * (_e556 / pow(_e551, 1.5f)));
let _e562 = (*p_7)[0u];
let _e563 = (*p_7)[1u];
return (((vec2<f32>(_e562, _e563) * _e556) / vec2(_e551)) + vec2<f32>(0f, (_e470 * -0.08f)));
}
fn tcRelief_f(c_7: ptr<function, vec3<f32>>, v_1: ptr<function, vec2<f32>>, clear: ptr<function, f32>) -> vec3<f32> {
var phi_6354_: f32;
var phi_6355_: vec3<f32>;
let _e469 = given.uOwn[1i];
let _e471 = (*v_1);
let _e472 = (*v_1);
let _e474 = min(dot(_e471, _e472), 1f);
let _e476 = select(-1f, 1f, (_e469 > 0f));
let _e477 = (*v_1);
let _e478 = (_e477 * _e476);
let _e484 = vec3<f32>(_e478.x, _e478.y, sqrt((1.001f - _e474)));
let _e486 = max(dot(_e484, vec3<f32>(-0.52f, 0.56f, 0.645f)), 0f);
let _e488 = dot(reflect(vec3<f32>(0f, 0f, -1f), _e484), vec3<f32>(-0.52f, 0.56f, 0.645f));
let _e489 = (_e476 > 0f);
if _e489 {
let _e493 = (*v_1);
phi_6354_ = ((0.16f + (1.15f * _e486)) + ((0.16f * _e474) * max(-(dot(_e493, vec2<f32>(-0.52f, 0.56f))), 0f)));
} else {
phi_6354_ = ((0.12f + (1.2f * _e486)) * (1f - (0.25f * (1f - _e474))));
}
let _e505 = phi_6354_;
let _e506 = (*c_7);
let _e507 = (_e506 * _e505);
if _e489 {
let _e514 = (*clear);
let _e520 = given.uOwn[2i];
phi_6355_ = (_e507 + (((vec3<f32>(1f, 0.97f, 0.92f) * ((0.5f * smoothstep(0.9f, 0.985f, _e488)) + (0.12f * smoothstep(0.5f, 1f, _e488)))) * (1f - (0.5f * _e514))) * (1f - (0.65f * max(_e520, 0f)))));
} else {
let _e526 = (*c_7);
let _e530 = (*v_1);
phi_6355_ = (_e507 + (((_e526 * 0.5f) * smoothstep(0.75f, 1f, _e474)) * max(dot(_e530, vec2<f32>(0.52f, -0.56f)), 0f)));
}
let _e536 = phi_6355_;
let _e537 = (*c_7);
let _e538 = (*clear);
return mix(_e537, _e536, vec3((abs(_e469) * (1f - (0.75f * _e538)))));
}
fn tcClear_f(v_2: ptr<function, vec2<f32>>, tint: ptr<function, vec3<f32>>, loud: ptr<function, f32>) -> vec3<f32> {
var g: vec2<f32>;
var param_17: f32;
var h_1: vec2<f32>;
var param_18: f32;
let _e471 = (*v_2);
let _e473 = min(length(_e471), 1f);
let _e476 = given.uOwn[1i];
let _e477 = max(_e476, 0f);
let _e478 = (*v_2);
param_17 = 0.6f;
let _e479 = rot_f((&param_17));
g = ((_e478 * _e479) - vec2<f32>(-0.03f, 0.62f));
let _e482 = (*v_2);
param_18 = 0.6f;
let _e483 = rot_f((&param_18));
h_1 = ((_e482 * _e483) + vec2<f32>(0f, 0.72f));
let _e486 = (*tint);
let _e489 = (((0.5f * _e473) * _e473) * _e473);
let _e492 = (_e489 + 0.1f);
let _e494 = (*loud);
let _e496 = ((0.35f * _e494) * _e473);
let _e502 = g[1u];
let _e504 = g[1u];
let _e508 = g[0u];
let _e509 = g[0u];
let _e516 = h_1[1u];
let _e518 = h_1[1u];
let _e522 = h_1[0u];
let _e523 = h_1[0u];
let _e533 = (*loud);
return (((_e486 * (_e473 * (_e492 + _e496))) + vec3((_e477 * ((0.65f * exp((((-(_e502) * _e504) * 190f) - ((_e508 * _e509) * 12f)))) + (0.22f * exp((((-(_e516) * _e518) * 240f) - ((_e522 * _e523) * 9f)))))))) * ((0.4f + (0.6f * _e533)) + (_e477 * 0.25f)));
}
fn tcRings_f(d: ptr<function, f32>, w: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e467 = (*d);
let _e468 = (*w);
let _e473 = (*w);
let _e475 = (*w);
let _e477 = (*px);
let _e479 = (*w);
let _e481 = (*px);
let _e484 = (*px);
let _e485 = (*w);
return mix(smoothstep(((0.25f * _e475) - _e477), ((0.25f * _e479) + _e481), (abs((fract((_e467 / _e468)) - 0.5f)) * _e473)), 0.5f, smoothstep(0.2f, 0.6f, (_e484 / _e485)));
}
fn tcDye_f(k: ptr<function, f32>) -> vec3<f32> {
var phi_6356_: vec3<f32>;
var phi_6357_: vec3<f32>;
var phi_6358_: vec3<f32>;
let _e465 = (*k);
if (_e465 < 0.5f) {
let _e469 = given.uKind[1i];
phi_6358_ = _e469;
} else {
let _e470 = (*k);
if (_e470 < 1.5f) {
let _e474 = given.uKind[3i];
phi_6357_ = _e474;
} else {
let _e475 = (*k);
if (_e475 < 2.5f) {
let _e479 = given.uKind[0i];
phi_6356_ = _e479;
} else {
let _e482 = given.uKind[2i];
phi_6356_ = _e482;
}
let _e484 = phi_6356_;
phi_6357_ = _e484;
}
let _e486 = phi_6357_;
phi_6358_ = _e486;
}
let _e488 = phi_6358_;
return _e488;
}
fn tcForm_f(v_3: ptr<function, vec2<f32>>, d_1: ptr<function, f32>, r_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
var phi_6352_: f32;
var phi_6353_: f32;
var phi_6350_: f32;
var phi_6351_: f32;
let _e469 = (*v_3)[1u];
let _e471 = (*v_3)[0u];
let _e472 = (*v_3)[0u];
let _e476 = atan2(_e469, (_e471 + select(0f, 0.000001f, (_e472 == 0f))));
let _e477 = (*v_3);
let _e478 = length(_e477);
let _e481 = given.uOwn[4i];
if (_e481 > 0f) {
let _e483 = (*k_1);
if (_e483 < 0.5f) {
phi_6353_ = 8f;
} else {
let _e485 = (*k_1);
if (_e485 < 1.5f) {
phi_6352_ = 5f;
} else {
let _e487 = (*k_1);
phi_6352_ = select(6f, 12f, (_e487 < 2.5f));
}
let _e491 = phi_6352_;
phi_6353_ = _e491;
}
let _e493 = phi_6353_;
let _e496 = given.uTime;
let _e498 = (*k_1);
let _e511 = (*d_1);
let _e512 = (*d_1);
let _e513 = (*r_1);
let _e516 = (*r_1);
return mix(_e511, ((min(((0.34f + (0.65f * sqrt((abs(cos(((0.5f * _e493) * (_e476 + (0.25f * sin(((_e496 * 0.07f) + _e498))))))) + 0.002f)))) - _e478), (_e512 / _e513)) * _e516) * 0.8f), _e481);
}
let _e520 = (*k_1);
if (_e520 < 0.5f) {
phi_6351_ = 6f;
} else {
let _e522 = (*k_1);
if (_e522 < 1.5f) {
phi_6350_ = 4f;
} else {
let _e524 = (*k_1);
phi_6350_ = select(5f, 8f, (_e524 < 2.5f));
}
let _e528 = phi_6350_;
phi_6351_ = _e528;
}
let _e530 = phi_6351_;
let _e531 = (6.2831855f / _e530);
let _e532 = (*k_1);
let _e536 = given.uTime;
let _e538 = (*k_1);
let _e543 = ((_e476 + (0.7f * _e532)) + (0.12f * sin(((_e536 * 0.06f) + (_e538 * 2f)))));
let _e548 = (3.1415927f / _e530);
let _e550 = (*d_1);
let _e556 = (*r_1);
return mix(_e550, (((cos(_e548) * 1.02f) - (_e478 * cos(((_e543 - (floor((_e543 / _e531)) * _e531)) - _e548)))) * _e556), -(_e481));
}
fn tcCue_f(size: ptr<function, f32>) -> f32 {
let _e465 = (*size);
let _e467 = given.uCue;
let _e470 = (_e465 - (1.15f * (1f - _e467)));
return (clamp((_e467 * 1.6f), 0f, 1f) * exp(((_e470 * -5f) * (_e470 * 5f))));
}
fn tcStruck_f(v_4: ptr<function, f32>, rim: ptr<function, f32>) -> f32 {
let _e466 = (*v_4);
let _e469 = log((abs(_e466) + 0.000001f));
let _e470 = tcM;
let _e473 = ((_e469 - log(_e470)) * 1.0390431f);
let _e475 = floor((_e473 + 0.5f));
let _e480 = (*v_4);
let _e482 = select(1f, 0f, (_e480 < 0f));
let _e483 = (*rim);
let _e494 = given.uVar;
return ((((_e483 * step(abs((_e473 - _e475)), 0.03f)) * step(abs(((_e475 - (floor((_e475 / 2f)) * 2f)) - _e482)), 0.5f)) * smoothstep(0.15f, 0.75f, (1f - (abs(_e469) / select(1.924848f, 0.962424f, (_e494 < 0.5f)))))) * max(_e482, (1f - _e494)));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e465 = (*x);
let _e467 = (clamp(_e465, 0f, 1f) * 15f);
let _e469 = i32(floor(_e467));
let _e472 = given.uBands[_e469];
let _e477 = given.uBands[min((_e469 + 1i), 15i)];
return mix(_e472, _e477, fract(_e467));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_376_: bool;
var phi_383_: bool;
var phi_390_: bool;
let _e466 = (*uv)[0u];
let _e467 = (_e466 < 0f);
phi_376_ = _e467;
if !(_e467) {
let _e469 = (*uv)[0u];
phi_376_ = (_e469 > 1f);
}
let _e472 = phi_376_;
phi_383_ = _e472;
if !(_e472) {
let _e475 = (*uv)[1u];
phi_383_ = (_e475 < 0f);
}
let _e478 = phi_383_;
phi_390_ = _e478;
if !(_e478) {
let _e481 = (*uv)[1u];
phi_390_ = (_e481 > 1f);
}
let _e484 = phi_390_;
if _e484 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e485 = (*uv);
let _e486 = textureSample(uMapT, uMapS, _e485);
return _e486;
}
fn tcPiece_f(c_8: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_19: vec2<f32>;
let _e467 = (*c_8)[0u];
let _e471 = (*c_8)[1u];
param_19 = clamp(vec2<f32>(((_e467 * 0.6666667f) + 0.5f), (0.5f - _e471)), vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e475 = piece_f((&param_19));
return _e475;
}
fn tcSize_f(r_2: ptr<function, f32>) -> f32 {
let _e465 = (*r_2);
return clamp((log2((0.3f / max(_e465, 0.0001f))) * 0.16666667f), 0f, 1f);
}
fn tcFind_f(z: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> TcC {
var f_1: vec4<f32>;
var o: TcC;
var m: vec4<f32>;
var phi_6341_: vec4<f32>;
var phi_6338_: vec4<f32>;
var phi_6335_: vec4<f32>;
var phi_6331_: i32;
var phi_6332_: vec4<f32>;
var phi_6333_: vec4<f32>;
var phi_6345_: vec4<f32>;
var phi_6344_: vec4<f32>;
var phi_6343_: vec4<f32>;
var phi_6346_: f32;
var phi_6347_: f32;
var local_3: vec4<f32>;
var local_4: vec4<f32>;
var local_5: vec4<f32>;
let _e469 = tcB;
let _e470 = tcX;
let _e471 = tcY;
let _e472 = (*z);
let _e473 = (*z);
let _e477 = (*z)[0u];
let _e480 = (*z)[1u];
let _e485 = tcK;
let _e486 = (((_e469 * dot(_e472, _e473)) - (((_e470 * _e477) + (_e471 * _e480)) * 2f)) + _e485);
f_1 = _e486;
let _e487 = (*z);
o = TcC(_e487, 0f, 0f, 0f, 0f);
m = step(_e486, vec4<f32>(0f, 0f, 0f, 0f));
m[3u] = 0f;
let _e491 = (*px_1);
phi_6341_ = _e471;
phi_6338_ = _e470;
phi_6335_ = _e469;
phi_6331_ = 0i;
loop {
let _e495 = phi_6341_;
let _e497 = phi_6338_;
let _e499 = phi_6335_;
let _e501 = phi_6331_;
if (_e501 < 34i) {
let _e503 = m;
phi_6345_ = _e495;
phi_6344_ = _e497;
phi_6343_ = _e499;
if (dot(_e503, vec4<f32>(1f, 1f, 1f, 1f)) < 0.5f) {
let _e507 = f_1[0u];
let _e509 = f_1[1u];
let _e512 = f_1[2u];
let _e514 = f_1[3u];
let _e516 = max(max(_e507, _e509), max(_e512, _e514));
let _e517 = f_1[0u];
if (_e517 == _e516) {
phi_6333_ = vec4<f32>(1f, 0f, 0f, 0f);
} else {
let _e519 = f_1[1u];
if (_e519 == _e516) {
phi_6332_ = vec4<f32>(0f, 1f, 0f, 0f);
} else {
let _e521 = f_1[2u];
phi_6332_ = select(vec4<f32>(0f, 0f, 0f, 1f), vec4<f32>(0f, 0f, 1f, 0f), vec4((_e521 == _e516)));
}
let _e526 = phi_6332_;
phi_6333_ = _e526;
}
let _e528 = phi_6333_;
m = _e528;
let _e529 = f_1;
f_1 = (_e529 + (_e528 * ((2f * dot(_e529, vec4<f32>(1f, 1f, 1f, 1f))) - (4f * _e516))));
let _e542 = (_e499 + (_e528 * ((2f * dot(_e499, vec4<f32>(1f, 1f, 1f, 1f))) - (4f * dot(_e499, _e528)))));
let _e549 = (_e497 + (_e528 * ((2f * dot(_e497, vec4<f32>(1f, 1f, 1f, 1f))) - (4f * dot(_e497, _e528)))));
let _e556 = (_e495 + (_e528 * ((2f * dot(_e495, vec4<f32>(1f, 1f, 1f, 1f))) - (4f * dot(_e495, _e528)))));
local_3 = _e556;
local_4 = _e549;
local_5 = _e542;
if (dot(_e542, _e528) > (1.6666666f / _e491)) {
break;
}
let _e559 = f_1;
let _e560 = m;
if (dot(_e559, _e560) > 0f) {
m = vec4<f32>(0f, 0f, 0f, 0f);
continue;
}
phi_6345_ = _e556;
phi_6344_ = _e549;
phi_6343_ = _e542;
}
let _e564 = phi_6345_;
let _e566 = phi_6344_;
let _e568 = phi_6343_;
let _e569 = m;
let _e571 = max(dot(_e568, _e569), 0.0001f);
let _e574 = vec2<f32>(dot(_e566, _e569), dot(_e564, _e569));
o.c = (_e574 / vec2(_e571));
if (_e571 < 1f) {
let _e579 = f_1;
let _e580 = m;
let _e583 = (*z);
phi_6346_ = (-(dot(_e579, _e580)) / (1f + length(((_e583 * _e571) - _e574))));
} else {
let _e590 = (*z);
let _e591 = o.c;
phi_6346_ = ((1f / _e571) - length((_e590 - _e591)));
}
let _e596 = phi_6346_;
o.d = _e596;
o.r = (1f / _e571);
let _e600 = m;
o.k = dot(_e600, vec4<f32>(0f, 1f, 2f, 3f));
let _e604 = given.uVar;
if (_e604 < 0.5f) {
let _e606 = o.c;
let _e607 = o.c;
let _e610 = o.r;
phi_6347_ = step((_e571 - ((dot(_e606, _e607) * _e571) - _e610)), 3f);
} else {
let _e616 = o.c[1u];
let _e619 = tcBend;
phi_6347_ = step(abs((((_e616 * _e571) - 1f) - ((_e619 * (dot(_e574, _e574) - 1f)) / _e571))), 0.02f);
}
let _e628 = phi_6347_;
o.rim = _e628;
break;
} else {
break;
}
continuing {
let _e634 = local_3;
phi_6341_ = _e634;
let _e637 = local_4;
phi_6338_ = _e637;
let _e640 = local_5;
phi_6335_ = _e640;
phi_6331_ = (_e501 + 1i);
}
}
let _e631 = o;
return _e631;
}
fn tcRing_f() {
let _e464 = tcM;
let _e465 = (vec3<f32>(-1f, 0.381966f, 2.618034f) * _e464);
let _e466 = (_e465 * _e465);
let _e467 = (vec3<f32>(1f, 1f, 1f) + _e466);
let _e470 = abs((_e465 - _e465.yzx));
let _e475 = ((_e470 * _e470.zxy) / (_e470.yzx * _e467));
let _e477 = ((vec3<f32>(1f, 1f, 1f) / _e475) + vec3<f32>(1f, 1f, 1f));
tcB = vec4<f32>(_e477.x, _e477.y, _e477.z, -1f);
let _e483 = (_e467 * _e475);
let _e484 = ((_e466 - vec3<f32>(1f, 1f, 1f)) / _e483);
tcX = vec4<f32>(_e484.x, _e484.y, _e484.z, 0f);
let _e490 = ((_e465 * -2f) / _e483);
tcY = vec4<f32>(_e490.x, _e490.y, _e490.z, 0f);
let _e495 = tcB;
let _e497 = (_e495.xyz - vec3<f32>(2f, 2f, 2f));
tcK = vec4<f32>(_e497.x, _e497.y, _e497.z, 1f);
return;
}
fn tcOther_f(n: ptr<function, f32>) -> f32 {
let _e466 = given.uTravel;
let _e469 = given.uLoop;
let _e475 = (*n);
return exp((5.774542f * (fract(((((0.0085f * _e466) + (0.02f * sin((6.2831855f * _e469)))) + 0.17f) + _e475)) - 0.5f)));
}
fn tcInner_f(t: ptr<function, TcC>, c_9: ptr<function, vec2<f32>>, z_1: ptr<function, vec2<f32>>, r_3: ptr<function, f32>, px_2: ptr<function, f32>) {
var param_20: f32;
var u: TcC;
var param_21: vec2<f32>;
var param_22: f32;
let _e473 = tcM;
let _e476 = given.uOwn[0i];
let _e479 = (*t).k;
param_20 = (0.31f + (0.17f * _e479));
let _e482 = tcOther_f((&param_20));
tcM = _e482;
tcRing_f();
let _e483 = (*z_1);
let _e485 = (*px_2);
let _e486 = (*r_3);
param_21 = (_e483 * vec2<f32>(1.0638298f, 1.0638298f));
param_22 = (_e485 / (_e486 * 0.94f));
let _e489 = tcFind_f((&param_21), (&param_22));
u = _e489;
tcM = _e473;
let _e491 = u.d;
let _e492 = (1f - clamp(_e476, 0f, 1f));
let _e496 = u.r;
let _e499 = ((_e491 - (0.5f * _e492)) - ((1.2f * _e496) * _e492));
let _e500 = u.r;
if ((_e500 > 0f) && (_e499 > 0f)) {
let _e504 = (*t).k;
let _e507 = u.k;
let _e512 = ((_e504 + 1f) + (_e507 - (floor((_e507 / 3f)) * 3f)));
(*t).k = (_e512 - (floor((_e512 / 4f)) * 4f));
let _e517 = u.r;
(*t).r = (_e517 * 0.94f);
(*t).d = (_e499 * 0.94f);
let _e523 = u.c;
(*t).c = (_e523 * 0.94f);
(*t).rim = 2f;
}
return;
}
fn tcLine_f() {
let _e464 = tcM;
let _e465 = (vec3<f32>(-1f, 0.381966f, 2.618034f) * _e464);
let _e466 = (vec3<f32>(1f, 1f, 1f) + _e465);
let _e468 = (vec3<f32>(-0.62f, -0.62f, -0.62f) + (_e465 * 0.8f));
let _e472 = (abs((_e465 - _e465.yzx)) * 1.42f);
let _e477 = ((_e472.yzx * 2f) / (_e472 * _e472.zxy));
let _e478 = (_e477 * _e466);
let _e479 = (_e478 * _e466);
tcB = vec4<f32>(_e479.x, _e479.y, _e479.z, 0f);
let _e484 = (_e478 * _e468);
tcX = vec4<f32>(_e484.x, _e484.y, _e484.z, 0f);
tcY = vec4<f32>(1f, 1f, 1f, -1f);
let _e490 = ((_e477 * _e468) * _e468);
tcK = vec4<f32>(_e490.x, _e490.y, _e490.z, 0f);
let _e495 = tcBend;
if (_e495 > 0f) {
let _e497 = tcBend;
let _e499 = tcY;
let _e501 = tcBend;
let _e502 = tcBend;
let _e504 = tcK;
let _e507 = tcB;
tcB = (_e507 + ((_e499 * (2f * _e497)) + (_e504 * (_e501 * _e502))));
let _e509 = tcBend;
let _e510 = tcK;
let _e512 = tcY;
tcY = (_e512 + (_e510 * _e509));
}
return;
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e465 = (*n_1);
return fract((sin((_e465 * 127.1f)) * 43758.547f));
}
fn tcPaper_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_23: f32;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var gp: vec2<f32>;
var param_32: vec3<f32>;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: vec3<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var z_2: vec2<f32>;
var s: vec2<f32>;
var k_2: vec2<f32>;
var j: vec2<f32>;
var t_1: TcC;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: vec2<f32>;
var par: TcC;
var param_42: TcC;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var c_10: vec2<f32>;
var pp: vec2<f32>;
var C: vec2<f32>;
var a_1: vec2<f32>;
var m_1: vec4<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: vec2<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var phi_7065_: vec3<f32>;
var phi_7064_: i32;
var phi_7499_: f32;
var local_6: vec3<f32>;
var phi_7066_: vec3<f32>;
var phi_7069_: f32;
var phi_7079_: f32;
var phi_7075_: f32;
var phi_7073_: f32;
var phi_7077_: f32;
var phi_7090_: f32;
var phi_7487_: f32;
var phi_7093_: bool;
var phi_7089_: f32;
var phi_7095_: f32;
var phi_7114_: vec3<f32>;
var phi_4499_: bool;
var phi_7115_: f32;
var phi_4528_: bool;
var phi_4534_: bool;
var phi_7142_: vec2<f32>;
var phi_7144_: f32;
var phi_7145_: f32;
var phi_7206_: f32;
var phi_7161_: f32;
var phi_7151_: vec3<f32>;
var phi_7152_: vec3<f32>;
var phi_7153_: vec3<f32>;
var phi_7154_: vec3<f32>;
var phi_7155_: vec3<f32>;
var phi_7185_: f32;
var phi_7262_: vec3<f32>;
var phi_7227_: f32;
var phi_7199_: f32;
var phi_5058_: bool;
var phi_7323_: f32;
var phi_7232_: f32;
var phi_7235_: f32;
var phi_7264_: f32;
var phi_7288_: f32;
var phi_7315_: f32;
var phi_7316_: vec3<f32>;
var phi_7337_: vec3<f32>;
var phi_7409_: vec3<f32>;
var phi_7344_: f32;
var phi_7347_: f32;
var phi_7361_: f32;
var phi_7420_: f32;
var phi_5391_: bool;
var phi_7410_: f32;
var phi_7495_: f32;
var phi_7453_: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
let _e521 = tcPx;
let _e523 = given.uEnergy;
let _e524 = (0.55f + _e523);
let _e527 = given.uRes[0u];
let _e530 = given.uRes[1u];
let _e533 = clamp(((_e527 / _e530) * 0.56179774f), 0.45f, 1.25f);
param_23 = 0.35f;
let _e534 = rot_f((&param_23));
let _e535 = (*p_8);
param_24 = ((_e534 * _e535) * vec2<f32>(16f, 150f));
let _e538 = noise_f((&param_24));
param_25 = -1.2f;
let _e540 = rot_f((&param_25));
let _e541 = (*p_8);
param_26 = (((_e540 * _e541) * vec2<f32>(22f, 170f)) + vec2<f32>(7f, 7f));
let _e545 = noise_f((&param_26));
let _e548 = (*p_8);
param_27 = (_e548 * vec2<f32>(7f, 260f));
let _e550 = noise_f((&param_27));
let _e552 = (((0.5f * _e538) + (0.3f * _e545)) + (0.2f * _e550));
let _e553 = (*p_8);
param_28 = ((_e553 * 1.9f) + vec2<f32>(3f, 3f));
let _e556 = fbm_f((&param_28));
let _e559 = (*p_8);
param_29 = (_e559 * 70f);
let _e561 = noise_f((&param_29));
let _e568 = given.uTexture;
let _e574 = (*p_8);
let _e581 = (*p_8);
param_30 = (_e581 * 4.5f);
let _e583 = noise_f((&param_30));
let _e587 = given.uPad;
let _e589 = (((length(((_e574 - vec2<f32>((0.86f * _e533), 0.42f)) * vec2<f32>(0.8f, 1f))) - 0.36f) - (0.09f * _e583)) - (0.02f * _e587));
let _e590 = abs(_e589);
phi_7065_ = ((mix(vec3<f32>(0.8f, 0.69f, 0.49f), vec3<f32>(0.905f, 0.835f, 0.675f), vec3((((smoothstep(0.25f, 0.75f, _e556) * 0.75f) + (0.25f * _e561)) - 0.04f))) * (0.965f + ((0.05f + (0.05f * _e568)) * _e552))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.93f, 0.87f, 0.77f), vec3(((0.35f + (0.65f * exp((_e590 * -70f)))) * (1f - smoothstep(-0.004f, 0.004f, _e589))))));
phi_7064_ = 0i;
loop {
let _e603 = phi_7065_;
let _e605 = phi_7064_;
local_6 = _e603;
local_8 = _e603;
if (_e605 < 2i) {
let _e608 = (*p_8)[0u];
let _e614 = (*p_8)[1u];
let _e618 = ((_e608 - (select(0.345f, -0.335f, (_e605 == 0i)) * _e533)) - (0.002f * sin((_e614 * 9f))));
let _e621 = given.uOwn[3i];
if (_e621 != 0f) {
phi_7499_ = 1f;
} else {
let _e623 = abs(_e618);
let _e628 = (*p_8)[1u];
param_31 = vec2<f32>((_e628 * 60f), (_e618 * 200f));
let _e632 = noise_f((&param_31));
let _e635 = max(_e618, 0f);
phi_7499_ = (((1f - ((0.1f * exp((_e623 * -340f))) * _e632)) - ((0.045f * exp((_e635 * -26f))) * step(0f, _e618))) + ((0.03f * exp((min(_e618, 0f) * 40f))) * step(_e618, 0f)));
}
let _e651 = phi_7499_;
local_7 = (_e603 * _e651);
continue;
} else {
break;
}
continuing {
let _e1490 = local_7;
phi_7065_ = _e1490;
phi_7064_ = (_e605 + 1i);
}
}
let _e654 = (*p_8);
gp = _e654;
let _e657 = given.uOwn[2i];
let _e1496 = local_8;
phi_7066_ = _e1496;
if (_e657 != 0f) {
let _e660 = local_6;
param_32 = _e660;
let _e661 = (*p_8);
param_33 = _e661;
param_34 = 1f;
let _e662 = tcGround_f((&param_32), (&param_33), (&param_34));
phi_7066_ = _e662;
}
let _e664 = phi_7066_;
let _e665 = tcBare;
if (_e665 != 0f) {
param_35 = _e664;
let _e667 = (*p_8);
param_36 = _e667;
let _e668 = tcBeyond_f((&param_35), (&param_36));
let _e670 = given.uTone;
return (_e668 * (0.9f + (0.16f * _e670)));
}
let _e676 = given.uOwn[3i];
let _e677 = (_e676 > 0f);
phi_7069_ = -0.315f;
if _e677 {
phi_7069_ = mix(-0.315f, -0.3f, _e676);
}
let _e680 = phi_7069_;
let _e683 = given.uOwn[6i];
phi_7079_ = _e533;
phi_7075_ = _e680;
if (_e683 < 0f) {
let _e685 = -(_e683);
let _e686 = (_e683 + 1f);
let _e689 = (0.262f + ((2.4f * _e686) * _e686));
let _e690 = mix(_e680, -0.455f, _e685);
let _e692 = (*p_8)[1u];
let _e695 = floor(((_e692 - _e690) / _e689));
if ((_e695 != 0f) || (_e685 > 0.6f)) {
param_37 = (_e695 + 4f);
let _e704 = hash11_f((&param_37));
let _e708 = gp[0u];
gp[0u] = (_e708 + ((_e704 - 0.5f) * 0.9f));
param_38 = (_e704 * 3f);
let _e711 = tcOther_f((&param_38));
tcM = _e711;
}
phi_7079_ = (_e533 * mix(1f, 0.4f, _e685));
phi_7075_ = (_e690 + (_e695 * _e689));
}
let _e713 = phi_7079_;
let _e715 = phi_7075_;
tcBend = 0f;
phi_7077_ = _e715;
if (_e683 > 0f) {
if _e677 {
phi_7073_ = (1f + _e676);
} else {
phi_7073_ = 1f;
}
let _e720 = phi_7073_;
tcBend = ((1.12f * _e683) / _e720);
phi_7077_ = mix(_e715, select(-0.45f, -0.315f, _e677), _e683);
}
let _e725 = phi_7077_;
let _e726 = gp;
let _e727 = vec2<f32>(0f, _e725);
z_2 = ((_e726 - _e727) / vec2(_e713));
let _e732 = z_2[1u];
let _e735 = (*p_8)[1u];
let _e738 = tcBend;
if (_e738 > 0f) {
let _e740 = z_2;
s = _e740;
let _e741 = tcBend;
let _e743 = s[1u];
let _e746 = tcBend;
let _e748 = s[0u];
let _e750 = vec2<f32>((1f - (_e741 * _e743)), (_e746 * _e748));
k_2 = _e750;
let _e752 = max(dot(_e750, _e750), 0.0001f);
let _e754 = s[1u];
let _e756 = k_2[0u];
let _e758 = s[0u];
let _e760 = k_2[1u];
z_2 = (vec2<f32>(dot(_e740, _e750), ((_e754 * _e756) - (_e758 * _e760))) / vec2(_e752));
let _e766 = z_2[1u];
let _e767 = (_e766 < 0f);
let _e768 = tcBend;
let _e769 = z_2[1u];
let _e772 = tcBend;
let _e775 = z_2[0u];
let _e777 = vec2<f32>((1f + (_e768 * _e769)), (-(_e772) * _e775));
let _e778 = z_2[1u];
let _e784 = z_2[1u];
z_2[1u] = abs(_e784);
let _e786 = tcBend;
let _e787 = z_2[1u];
let _e790 = tcBend;
let _e792 = z_2[0u];
let _e794 = vec2<f32>((1f + (_e786 * _e787)), (-(_e790) * _e792));
j = _e794;
let _e796 = max(dot(_e794, _e794), 0.0001f);
phi_7090_ = _e521;
if _e767 {
phi_7090_ = (_e521 / max(1f, (0.5f * abs((_e796 * _e752)))));
}
let _e803 = phi_7090_;
let _e804 = z_2;
let _e806 = z_2[1u];
let _e808 = j[0u];
let _e810 = z_2[0u];
let _e812 = j[1u];
z_2 = (vec2<f32>(dot(_e804, _e794), ((_e806 * _e808) - (_e810 * _e812))) / vec2(_e796));
phi_7487_ = ((abs(_e778) / max(dot(_e777, _e777), 0.0001f)) * _e713);
phi_7093_ = _e767;
phi_7089_ = _e803;
} else {
let _e818 = z_2[1u];
z_2[1u] = abs(_e818);
phi_7487_ = abs((_e735 - _e725));
phi_7093_ = (_e732 < 0f);
phi_7089_ = _e521;
}
let _e821 = phi_7487_;
let _e823 = phi_7093_;
let _e825 = phi_7089_;
tcLine_f();
let _e827 = z_2;
param_39 = _e827;
param_40 = (_e825 / _e713);
let _e828 = tcFind_f((&param_39), (&param_40));
t_1 = _e828;
let _e829 = (*p_8);
param_41 = (_e829 * vec2<f32>(40f, 55f));
let _e831 = noise_f((&param_41));
let _e833 = (0.75f + (0.35f * _e831));
if _e823 {
let _e835 = given.uMic;
phi_7095_ = (0.1f + (0.15f * _e835));
} else {
phi_7095_ = 1f;
}
let _e839 = phi_7095_;
let _e841 = max(-(_e657), 0f);
let _e844 = given.uOwn[7i];
let _e845 = max(_e844, 0f);
phi_7114_ = vec3<f32>(0.085f, 0.075f, 0.075f);
if (_e841 > 0f) {
let _e849 = given.uKind[1i];
phi_7114_ = mix(vec3<f32>(0.085f, 0.075f, 0.075f), mix(vec3<f32>(0.8f, 0.78f, 0.71f), _e849, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(_e841));
}
let _e854 = phi_7114_;
phi_4499_ = _e823;
if _e823 {
phi_4499_ = (_e676 != 0f);
}
let _e857 = phi_4499_;
phi_7115_ = _e839;
if _e857 {
phi_7115_ = mix(_e839, select(0.6f, 1f, _e677), abs(_e676));
}
let _e862 = phi_7115_;
let _e864 = t_1.r;
if (_e864 > 0f) {
let _e866 = t_1;
par = _e866;
let _e869 = given.uOwn[0i];
let _e870 = (_e869 > 0f);
phi_4528_ = _e870;
if _e870 {
let _e871 = t_1.r;
phi_4528_ = ((_e871 * _e713) > 0.022f);
}
let _e875 = phi_4528_;
phi_4534_ = _e875;
if _e875 {
let _e876 = t_1.r;
phi_4534_ = (_e876 < 1.6f);
}
let _e879 = phi_4534_;
if _e879 {
let _e880 = z_2;
let _e882 = t_1.c;
let _e884 = t_1.r;
let _e887 = t_1.r;
let _e889 = t_1;
param_42 = _e889;
let _e890 = t_1.c;
param_43 = _e890;
param_44 = ((_e880 - _e882) / vec2(_e884));
param_45 = (_e887 * _e713);
param_46 = _e825;
tcInner_f((&param_42), (&param_43), (&param_44), (&param_45), (&param_46));
let _e891 = param_42;
t_1 = _e891;
let _e893 = t_1.rim;
if (_e893 > 1.5f) {
let _e896 = par.c;
let _e897 = t_1.c;
let _e899 = par.r;
t_1.c = (_e896 + (_e897 * _e899));
let _e902 = par.r;
let _e903 = t_1.r;
t_1.r = (_e903 * _e902);
let _e905 = par.r;
let _e907 = t_1.d;
t_1.d = (_e907 * _e905);
t_1.rim = 0f;
}
}
let _e909 = t_1.r;
let _e910 = (_e909 * _e713);
param_47 = _e910;
let _e911 = tcSize_f((&param_47));
let _e913 = smoothstep(_e825, (3.5f * _e825), _e910);
let _e915 = t_1.c;
let _e917 = ((_e915 * _e713) + _e727);
c_10 = _e917;
let _e918 = tcBend;
if (_e918 > 0f) {
let _e920 = z_2;
phi_7142_ = ((_e920 * _e713) + _e727);
} else {
let _e924 = gp[0u];
let _e925 = z_2[1u];
phi_7142_ = vec2<f32>(_e924, (_e725 + (_e925 * _e713)));
}
let _e930 = phi_7142_;
pp = _e930;
let _e931 = (_e930 - _e917);
let _e933 = (_e931 / vec2(_e910));
let _e934 = length(_e931);
let _e936 = t_1.d;
let _e937 = (_e936 * _e713);
let _e940 = par.c[0u];
let _e941 = tcBend;
phi_7144_ = _e940;
if (_e941 > 0f) {
let _e943 = tcBend;
let _e945 = vec2<f32>(0f, (0.5f / _e943));
C = _e945;
let _e947 = par.c;
let _e948 = (_e947 - _e945);
let _e954 = C[1u];
let _e956 = (_e945 + ((_e948 / vec2(max(length(_e948), 0.00001f))) * _e954));
a_1 = _e956;
let _e957 = tcBend;
let _e959 = a_1[1u];
let _e962 = tcBend;
let _e964 = a_1[0u];
let _e966 = vec2<f32>((1f - (_e957 * _e959)), (_e962 * _e964));
phi_7144_ = (dot(_e956, _e966) / max(dot(_e966, _e966), 0.0001f));
}
let _e972 = phi_7144_;
let _e973 = gp;
let _e974 = (*p_8);
param_48 = (_e917 - (_e973 - _e974));
let _e977 = tcPiece_f((&param_48));
m_1 = _e977;
let _e979 = m_1[3u];
let _e985 = (clamp(((_e979 * 1.2f) * _e524), 0f, 1f) * (1f - smoothstep(1f, 2.6f, _e910)));
param_49 = _e911;
let _e986 = band_f((&param_49));
let _e989 = (0.8f - _e972);
if (abs(_e989) < 0.0001f) {
phi_7145_ = 0.0001f;
} else {
phi_7145_ = _e989;
}
let _e993 = phi_7145_;
param_50 = ((_e972 + 0.62f) / _e993);
let _e996 = par.rim;
param_51 = _e996;
let _e997 = tcStruck_f((&param_50), (&param_51));
let _e999 = given.uHits;
let _e1001 = max(_e937, 0f);
let _e1009 = ((_e997 * _e999) * mix(1f, (0.16f + (0.84f * exp((_e1001 * -28.571428f)))), smoothstep(0.08f, 0.22f, _e910)));
param_52 = _e911;
let _e1010 = tcCue_f((&param_52));
let _e1016 = max((0.85f * _e1009), ((0.5f * _e1010) * (1f - smoothstep(0.12f, 0.7f, _e910))));
let _e1017 = (_e869 < 0f);
phi_7206_ = 1f;
if _e1017 {
phi_7206_ = smoothstep(0.75f, 1.15f, (_e910 / ((_e869 * -0.07f) * min(1f, (1.6f * _e713)))));
}
let _e1026 = phi_7206_;
let _e1029 = given.uOwn[4i];
let _e1030 = (_e1029 != 0f);
phi_7161_ = _e937;
if _e1030 {
param_53 = _e933;
param_54 = _e937;
param_55 = _e910;
let _e1032 = t_1.k;
param_56 = _e1032;
let _e1033 = tcForm_f((&param_53), (&param_54), (&param_55), (&param_56));
phi_7161_ = _e1033;
}
let _e1035 = phi_7161_;
let _e1037 = t_1.k;
if (_e1037 < 0.5f) {
phi_7152_ = vec3<f32>(0.78f, 0.3f, 0.18f);
} else {
let _e1039 = t_1.k;
if (_e1039 < 1.5f) {
phi_7151_ = vec3<f32>(0.24f, 0.34f, 0.5f);
} else {
let _e1041 = t_1.k;
phi_7151_ = select(vec3<f32>(0.45f, 0.47f, 0.42f), vec3<f32>(0.8f, 0.62f, 0.28f), vec3((_e1041 < 2.5f)));
}
let _e1046 = phi_7151_;
phi_7152_ = _e1046;
}
let _e1048 = phi_7152_;
let _e1049 = t_1.k;
if (_e1049 < 0.5f) {
let _e1053 = given.uKind[3i];
phi_7155_ = _e1053;
} else {
let _e1054 = t_1.k;
if (_e1054 < 1.5f) {
let _e1058 = given.uKind[0i];
phi_7154_ = _e1058;
} else {
let _e1059 = t_1.k;
if (_e1059 < 2.5f) {
let _e1063 = given.uKind[1i];
phi_7153_ = _e1063;
} else {
let _e1066 = given.uKind[2i];
phi_7153_ = _e1066;
}
let _e1068 = phi_7153_;
phi_7154_ = _e1068;
}
let _e1070 = phi_7154_;
phi_7155_ = _e1070;
}
let _e1072 = phi_7155_;
let _e1073 = _e977.xyz;
let _e1074 = m_1[3u];
let _e1083 = (0.3f * _e985);
let _e1089 = given.uKind[4i];
let _e1093 = mix(mix(_e1048, clamp((mix(_e1072, (_e1073 / vec3(max(_e1074, 0.02f))), vec3((0.6f * _e985))) * 1.15f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3((0.2f + _e1083))), mix(vec3<f32>(0.93f, 0.3f, 0.17f), _e1089, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3((0.75f * _e1009)));
let _e1094 = max(_e1035, 0f);
let _e1105 = c_10[1u];
let _e1107 = pp[1u];
let _e1117 = (((((0.66f + (0.5f * exp((_e1094 * -142.85713f)))) + (0.22f * exp((_e1094 * -25f)))) + ((0.18f * (_e1105 - _e1107)) / _e910)) + (0.16f * (_e552 - 0.5f))) + (0.5f * (_e556 - 0.5f)));
let _e1120 = t_1.k;
let _e1123 = t_1.k;
let _e1130 = t_1.k;
let _e1139 = smoothstep(0f, (2f * _e825), _e1035);
let _e1140 = ((clamp((((((((smoothstep(0.35f, 0.6f, _e911) * 0.35f) * step(_e1120, 1.5f)) + (0.06f * step(_e1123, 0.5f))) + (0.66f * _e985)) + ((0.35f * (_e986 * _e524)) * step(_e1130, 2.5f))) + _e1016) * _e1117), 0f, 1f) * _e913) * _e1139);
phi_7262_ = _e1093;
phi_7227_ = _e1140;
if (_e844 != 0f) {
let _e1142 = t_1.k;
param_57 = _e1142;
let _e1143 = tcDye_f((&param_57));
let _e1144 = m_1[3u];
if (_e844 > 0f) {
phi_7185_ = mix(_e1140, ((clamp((((0.72f + _e1083) + _e1016) * (0.75f + (0.35f * _e1117))), 0f, 1f) * _e913) * _e1139), _e845);
} else {
phi_7185_ = (_e1140 * mix(1f, clamp(((1.3f * _e985) + _e1016), 0f, 1f), -(_e844)));
}
let _e1171 = phi_7185_;
phi_7262_ = mix(_e1093, (mix(_e1143, (_e1073 / vec3(max(_e1144, 0.02f))), vec3(_e1083)) * (0.85f + _e1083)), vec3(_e845));
phi_7227_ = _e1171;
}
let _e1173 = phi_7262_;
let _e1175 = phi_7227_;
let _e1178 = given.uOwn[5i];
let _e1179 = (_e1178 < 0f);
if _e1179 {
param_58 = _e1035;
param_59 = (0.024f * clamp(_e713, 0.5f, 1.2f));
param_60 = _e825;
let _e1182 = tcRings_f((&param_58), (&param_59), (&param_60));
phi_7199_ = _e1182;
} else {
phi_7199_ = 0.5f;
}
let _e1184 = phi_7199_;
phi_5058_ = _e1017;
if !(_e1017) {
phi_5058_ = _e1030;
}
let _e1187 = phi_5058_;
phi_7323_ = _e913;
phi_7232_ = _e1175;
if _e1187 {
phi_7323_ = (_e913 * _e1026);
phi_7232_ = (_e1175 * (_e1026 * smoothstep(-(_e825), _e825, _e1035)));
}
let _e1194 = phi_7323_;
let _e1196 = phi_7232_;
phi_7235_ = _e1196;
if _e1179 {
phi_7235_ = (_e1196 * (1f + ((_e1178 * 0.9f) * _e1184)));
}
let _e1202 = phi_7235_;
let _e1203 = (_e1178 > 0f);
phi_7264_ = _e1202;
if _e1203 {
phi_7264_ = (_e1202 * mix(1f, clamp((((0.35f * _e985) + _e1016) + exp((-(_e1094) / (0.004f + (0.06f * _e910))))), 0f, 1f), _e1178));
}
let _e1215 = phi_7264_;
let _e1216 = max(_e841, _e845);
if _e823 {
phi_7288_ = mix(0.12f, 0.9f, max(_e676, 0f));
} else {
phi_7288_ = 0.9f;
}
let _e1220 = phi_7288_;
let _e1224 = (_e664 * mix(vec3<f32>(1f, 1f, 1f), _e1173, vec3((_e1215 * _e1220))));
phi_7316_ = _e1224;
if (_e1216 > 0f) {
if _e823 {
phi_7315_ = (0.9f * _e862);
} else {
phi_7315_ = 0.95f;
}
let _e1233 = phi_7315_;
phi_7316_ = mix(_e1224, mix(_e664, (_e1173 * ((0.6f + (0.45f * _e985)) + (0.4f * _e1016))), vec3((_e1215 * _e1233))), vec3(_e1216));
}
let _e1240 = phi_7316_;
phi_7337_ = _e1240;
if _e1203 {
param_61 = _e933;
param_62 = _e1173;
param_63 = _e985;
let _e1241 = tcClear_f((&param_61), (&param_62), (&param_63));
let _e1248 = given.uOwn[1i];
phi_7337_ = (_e1240 + (((((_e1241 * _e1178) * _e1194) * _e1139) * _e862) * (_e841 + (0.25f * max(_e1248, 0f)))));
}
let _e1255 = phi_7337_;
let _e1258 = given.uOwn[1i];
let _e1259 = (_e1258 != 0f);
phi_7409_ = _e1255;
if _e1259 {
param_64 = _e1255;
param_65 = _e933;
param_66 = max(_e1178, 0f);
let _e1261 = tcRelief_f((&param_64), (&param_65), (&param_66));
phi_7409_ = mix(_e1255, _e1261, vec3((((_e1194 * _e1139) * max(_e862, 0.15f)) * (1f - smoothstep(1f, 3f, _e910)))));
}
let _e1271 = phi_7409_;
let _e1276 = given.uDrone;
let _e1283 = ((0.0008f + (0.0016f * smoothstep(0.02f, 0.2f, _e910))) + ((((0.0008f * _e1276) * _e524) + (0.0016f * _e1010)) * smoothstep(0.03f, 0.2f, _e910)));
let _e1284 = (0.6f * _e825);
let _e1292 = (0.2f * _e910);
let _e1311 = max(max(((1f - smoothstep((_e1283 - _e1284), (_e1283 + _e1284), abs((_e1035 - _e1283)))) * _e833), (((0.75f * _e833) * (1f - smoothstep(0f, (0.0005f + _e1284), abs((_e1035 - (min(0.0085f, _e1292) + (2f * _e1283))))))) * smoothstep((4f * _e825), (8f * _e825), _e910))), (0.8f * (1f - smoothstep(0.005f, 0.0075f, _e910))));
phi_7344_ = _e1311;
if _e1030 {
phi_7344_ = (_e1311 * smoothstep((-2f * _e1283), 0f, _e1035));
}
let _e1316 = phi_7344_;
phi_7347_ = _e1316;
if _e1179 {
phi_7347_ = max(_e1316, ((((_e1178 * -0.5f) * _e833) * (1f - abs(((_e1184 * 2f) - 1f)))) * smoothstep(0f, _e825, _e1035)));
}
let _e1329 = phi_7347_;
let _e1330 = mix(0.55f, _e1329, _e1194);
phi_7361_ = _e1330;
if _e1017 {
phi_7361_ = (_e1330 * _e1026);
}
let _e1333 = phi_7361_;
phi_7420_ = _e1333;
if (_e1259 || (_e845 > 0f)) {
phi_7420_ = (_e1333 * (1f - max((0.8f * abs(_e1258)), (0.6f * _e845))));
}
let _e1343 = phi_7420_;
let _e1344 = smoothstep(0.012f, 0.03f, _e910);
let _e1348 = (1f - abs(_e1258));
let _e1354 = ((((1f - max(_e683, 0f)) * _e1348) * (1f - max(_e676, 0f))) * (1f - _e845));
phi_5391_ = _e1259;
if !(_e1259) {
phi_5391_ = _e1017;
}
let _e1357 = phi_5391_;
phi_7410_ = _e1344;
if _e1357 {
phi_7410_ = (_e1344 * (_e1026 * _e1348));
}
let _e1361 = phi_7410_;
let _e1363 = given.uPhrase;
let _e1366 = clamp(((_e1363 * 1.5f) * _e524), 0f, 1f);
let _e1372 = pp[0u];
let _e1374 = c_10[0u];
let _e1379 = pp[1u];
let _e1380 = c_10[1u];
let _e1384 = t_1.rim;
let _e1387 = -(_e825);
let _e1388 = c_10[0u];
let _e1403 = t_1.rim;
let _e1416 = given.uKeys;
phi_7495_ = ((((_e1366 * _e1384) * _e1194) * (1f - smoothstep(_e1387, _e825, (length((_e930 - vec2<f32>(_e1388, _e725))) - min(0.009f, (0.22f * _e910)))))) * _e1354);
phi_7453_ = mix(mix(_e1271, vec3<f32>(0.66f, 0.16f, 0.09f), vec3((((((((1f - smoothstep(0f, ((0.0004f + (0.0004f * _e1366)) + (0.8f * _e825)), abs((_e1372 - _e1374)))) * step(_e1379, _e1380)) * _e1361) * (0.4f + (0.6f * _e1366))) * _e1403) * _e862) * _e1354))), _e854, vec3(((clamp(max(max(_e1343, (_e1361 * (1f - smoothstep(0.0008f, (0.0016f + (0.7f * _e825)), _e934)))), ((_e1416 * _e1361) * (1f - smoothstep(_e1387, _e825, (_e934 - min(0.011f, _e1292)))))), 0f, 1f) * _e862) * 0.92f)));
} else {
let _e1432 = given.uOwn[0i];
phi_7495_ = 0f;
phi_7453_ = mix(_e664, _e854, vec3(((0.5f * _e862) * (1f - clamp((_e1432 * -2f), 0f, 1f)))));
}
let _e1441 = phi_7495_;
let _e1443 = phi_7453_;
let _e1447 = given.uDrone;
let _e1458 = given.uKind[3i];
let _e1468 = (*p_8)[1u];
let _e1477 = (*p_8);
let _e1484 = given.uTone;
return (((mix(mix(_e1443, _e854, vec3((_e833 * (1f - smoothstep(-(_e825), _e825, ((_e821 - 0.0016f) - ((0.0012f * _e1447) * _e524))))))), mix(vec3<f32>(0.7f, 0.15f, 0.08f), _e1458, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(_e1441)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.8f, 0.68f, 0.5f), vec3((((0.75f * (1f - abs(_e657))) * (1f - abs(_e676))) * smoothstep(0.36f, 0.56f, (abs(_e1468) + (0.05f * _e556))))))) * (1.06f - (0.22f * smoothstep(-0.8f, 0.9f, dot(_e1477, vec2<f32>(0.8f, -0.6f)))))) * (0.9f + (0.16f * _e1484)));
}
fn tcHeight_f(p_9: ptr<function, vec2<f32>>, kn: ptr<function, f32>, line: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var phi_6359_: f32;
var phi_6360_: f32;
let _e476 = (*p_9)[1u];
if (_e476 > 0.205f) {
phi_6359_ = 1f;
} else {
let _e478 = (*p_9)[1u];
phi_6359_ = select(2f, 0f, (_e478 > -0.235f));
}
let _e482 = phi_6359_;
let _e483 = (*p_9);
let _e487 = (_e483 + vec2<f32>((_e482 * 5.3f), (_e482 * 1.7f)));
q_1 = _e487;
let _e488 = (*p_9)[1u];
if (_e482 < 0.5f) {
phi_6360_ = -0.06f;
} else {
phi_6360_ = select(-0.47f, 0.5f, (_e482 < 1.5f));
}
let _e493 = phi_6360_;
param_67 = (_e487 * vec2<f32>(1.4f, 1.1f));
let _e496 = noise_f((&param_67));
param_68 = (_e487 * vec2<f32>(6f, 5f));
let _e500 = noise_f((&param_68));
let _e502 = (((_e488 - _e493) + (0.05f * _e496)) + (0.012f * _e500));
let _e503 = (*p_9);
let _e504 = (_e503 - vec2<f32>(0.62f, 0.03f));
let _e505 = (_e504 * vec2<f32>(0.8f, 1.5f));
let _e506 = dot(_e505, _e505);
(*kn) = exp((_e506 * -55f));
let _e513 = q_1[0u];
param_69 = (_e487 * vec2<f32>(2f, 9f));
let _e518 = noise_f((&param_69));
param_70 = (_e504 * 9f);
let _e525 = noise_f((&param_70));
let _e528 = (*kn);
let _e530 = mix(((135f * (((_e502 * _e502) * 1.7f) + (0.034f * _e513))) + (2f * _e518)), ((length((_e504 * vec2<f32>(0.55f, 1f))) * 90f) + (2f * _e525)), smoothstep(0.08f, 0.9f, _e528));
let _e531 = fract(_e530);
param_71 = (floor(_e530) + (_e482 * 31f));
let _e535 = hash11_f((&param_71));
(*line) = ((smoothstep(0.15f, 0.9f, _e531) * (1f - smoothstep(0.9f, 1f, _e531))) * (0.35f + (0.65f * _e535)));
let _e543 = q_1[0u];
let _e546 = q_1[1u];
let _e548 = (*line);
param_72 = vec2<f32>((_e543 * 9f), ((_e546 * 150f) + (_e548 * 2f)));
let _e552 = noise_f((&param_72));
let _e553 = q_1[0u];
let _e555 = q_1[1u];
param_73 = vec2<f32>((_e553 * 26f), (_e555 * 330f));
let _e558 = noise_f((&param_73));
let _e559 = (*line);
return (((0.42f * _e559) + (0.36f * _e552)) + (0.22f * _e558));
}
fn tcBoard_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var nl: vec2<f32>;
var param_83: vec3<f32>;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var q_2: vec2<f32>;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var t_2: TcC;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var par_1: TcC;
var param_100: f32;
var param_101: TcC;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var e: vec2<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var m_2: vec4<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec3<f32>;
var param_128: f32;
var g_1: vec2<f32>;
var param_129: f32;
var param_130: vec3<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var phi_6361_: f32;
var phi_6363_: f32;
var phi_6364_: f32;
var phi_6714_: f32;
var phi_6440_: f32;
var phi_6373_: vec3<f32>;
var phi_6378_: f32;
var phi_6376_: vec2<f32>;
var phi_6379_: vec2<f32>;
var phi_6381_: vec2<f32>;
var phi_6380_: f32;
var phi_7041_: f32;
var phi_6385_: f32;
var phi_6383_: vec2<f32>;
var phi_6382_: f32;
var phi_7042_: f32;
var phi_7062_: f32;
var phi_7049_: f32;
var phi_7045_: vec2<f32>;
var local_9: vec2<f32>;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var phi_6396_: f32;
var phi_6394_: vec2<f32>;
var phi_6391_: f32;
var phi_6397_: vec2<f32>;
var phi_2521_: bool;
var phi_6804_: f32;
var phi_6619_: f32;
var phi_6416_: f32;
var phi_6414_: vec2<f32>;
var phi_6412_: bool;
var phi_6421_: vec2<f32>;
var phi_2623_: bool;
var phi_2650_: bool;
var phi_6500_: vec3<f32>;
var phi_6501_: vec3<f32>;
var phi_6502_: vec3<f32>;
var phi_6503_: vec3<f32>;
var phi_6504_: vec3<f32>;
var phi_6505_: f32;
var phi_6506_: f32;
var phi_6507_: f32;
var phi_6508_: f32;
var phi_6584_: f32;
var phi_6558_: vec3<f32>;
var phi_6521_: f32;
var phi_6538_: f32;
var phi_6536_: f32;
var phi_6646_: vec3<f32>;
var phi_6679_: vec3<f32>;
var phi_6685_: f32;
var phi_6678_: vec3<f32>;
var phi_6680_: vec3<f32>;
var phi_6726_: vec2<f32>;
var phi_6772_: vec3<f32>;
var phi_6766_: vec2<f32>;
var phi_6773_: vec2<f32>;
var phi_3588_: bool;
var phi_6791_: f32;
var phi_6796_: f32;
var phi_7032_: f32;
var phi_6898_: vec3<f32>;
var phi_6862_: f32;
var phi_6866_: f32;
var phi_6899_: vec3<f32>;
var phi_3762_: bool;
var phi_7024_: vec3<f32>;
var phi_7025_: f32;
var local_13: f32;
var local_14: f32;
var local_15: vec2<f32>;
let _e533 = tcPx;
let _e535 = given.uEnergy;
let _e536 = (0.55f + _e535);
let _e537 = (*p_10);
param_74 = _e537;
let _e538 = tcHeight_f((&param_74), (&param_75), (&param_76));
let _e539 = param_75;
let _e540 = (*p_10);
param_77 = (_e540 + vec2<f32>(-0.0015f, 0.0032f));
let _e542 = tcHeight_f((&param_77), (&param_78), (&param_79));
let _e545 = given.uTone;
let _e549 = given.uTexture;
let _e554 = clamp(((_e538 - _e542) * ((0.8f + (0.3f * _e545)) + ((0.9f * _e549) * _e536))), -0.45f, 0.45f);
let _e555 = (*p_10);
param_80 = ((_e555 * vec2<f32>(1.3f, 2.7f)) + vec2<f32>(4f, 4f));
let _e558 = noise_f((&param_80));
let _e566 = (*p_10)[0u];
let _e570 = (*p_10)[1u];
param_81 = vec2<f32>(((_e566 * 3.5f) + 9f), (_e570 * 95f));
let _e573 = noise_f((&param_81));
let _e576 = (*p_10);
param_82 = ((_e576 * vec2<f32>(2f, 8f)) + vec2<f32>(8f, 8f));
let _e579 = noise_f((&param_82));
let _e590 = (*p_10)[1u];
if (_e590 > 0.205f) {
phi_6361_ = 0.94f;
} else {
let _e592 = (*p_10)[1u];
phi_6361_ = select(0.98f, 1.03f, (_e592 > -0.235f));
}
let _e596 = phi_6361_;
let _e599 = (*p_10)[1u];
let _e602 = (*p_10)[1u];
let _e606 = (*p_10)[0u];
let _e609 = (*p_10)[1u];
if (_e609 > 0.205f) {
let _e611 = (*p_10)[1u];
phi_6364_ = (_e611 - 0.35f);
} else {
let _e613 = (*p_10)[1u];
if (_e613 > -0.235f) {
let _e615 = (*p_10)[1u];
phi_6363_ = (_e615 + 0.02f);
} else {
let _e617 = (*p_10)[1u];
phi_6363_ = (_e617 + 0.37f);
}
let _e620 = phi_6363_;
phi_6364_ = _e620;
}
let _e622 = phi_6364_;
let _e623 = vec2<f32>((abs(_e606) - 0.8f), _e622);
nl = _e623;
let _e628 = given.uOwn[2i];
let _e630 = (1f - abs(_e628));
let _e632 = nl[0u];
let _e633 = (*p_10)[1u];
let _e642 = nl[1u];
let _e646 = nl[1u];
let _e652 = ((mix((mix(vec3<f32>(0.25f, 0.17f, 0.12f), vec3<f32>(0.62f, 0.475f, 0.345f), vec3((1f - smoothstep(0.1f, 0.75f, (_e538 + (0.08f * _e549)))))) * (1f - ((0.5f * smoothstep(0.8f, 0.93f, _e573)) * smoothstep(0.35f, 0.6f, _e579)))), vec3<f32>(0.5f, 0.465f, 0.42f), vec3((0.5f * _e558))) * ((1f - (0.6f * smoothstep(0.55f, 1f, _e539))) * _e596)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.42f, 0.33f), vec3(((((1f - smoothstep(0f, 0.011f, abs((_e632 + (0.003f * sin((_e633 * 60f))))))) * (1f - smoothstep(-0.01f, 0f, _e642))) * smoothstep(-0.17f, 0f, _e646)) * 0.75f))));
let _e655 = given.uRes[0u];
let _e658 = given.uRes[1u];
let _e661 = clamp(((_e655 / _e658) * 0.56179774f), 0.3f, 1.1f);
let _e663 = vec2<f32>((-0.27f * _e661), -0.085f);
phi_6714_ = _e554;
phi_6440_ = _e538;
phi_6373_ = _e652;
if (_e628 != 0f) {
param_83 = _e652;
let _e665 = (*p_10);
param_84 = _e665;
param_85 = 1f;
let _e666 = tcGround_f((&param_83), (&param_84), (&param_85));
phi_6714_ = (_e554 * _e630);
phi_6440_ = mix(0.36f, _e538, _e630);
phi_6373_ = _e666;
}
let _e670 = phi_6714_;
let _e672 = phi_6440_;
let _e674 = phi_6373_;
let _e675 = tcBare;
if (_e675 != 0f) {
param_86 = _e674;
let _e677 = (*p_10);
param_87 = _e677;
let _e678 = tcBeyond_f((&param_86), (&param_87));
return (_e678 * (0.84f + (0.22f * _e545)));
}
let _e684 = given.uOwn[3i];
let _e685 = (_e684 > 0f);
phi_6378_ = 0.535f;
phi_6376_ = _e663;
if _e685 {
phi_6378_ = mix(0.535f, 0.46f, _e684);
phi_6376_ = mix(_e663, vec2<f32>(0f, 0f), vec2(_e684));
}
let _e690 = phi_6378_;
let _e692 = phi_6376_;
let _e693 = (_e684 < 0f);
phi_6379_ = _e692;
if _e693 {
phi_6379_ = mix(_e692, vec2<f32>(0f, 0.2f), vec2(-(_e684)));
}
let _e698 = phi_6379_;
let _e701 = given.uOwn[6i];
phi_6381_ = _e698;
phi_6380_ = _e690;
if (_e701 < 0f) {
phi_6381_ = mix(_e698, vec2<f32>(-0.35f, 0.3f), vec2(-(_e701)));
phi_6380_ = (_e690 * exp2((_e701 * -1.35f)));
}
let _e710 = phi_6381_;
let _e712 = phi_6380_;
let _e713 = (_e701 > 0f);
phi_6396_ = 0f;
phi_6394_ = _e710;
phi_6391_ = _e712;
if _e713 {
let _e714 = (1f - _e701);
let _e717 = (_e712 * exp2((-1.75f * _e701)));
let _e721 = ((2.22f * _e717) + ((3f * _e714) * _e714));
let _e723 = mix(_e710, vec2<f32>(0f, 0f), vec2(_e701));
let _e724 = (*p_10);
let _e727 = ((_e724 - _e723) / vec2(_e721));
q_2 = _e727;
let _e729 = q_2[1u];
phi_7041_ = 1000f;
phi_6385_ = 0f;
phi_6383_ = vec2<f32>(0f, 0f);
phi_6382_ = 0f;
loop {
let _e733 = phi_7041_;
let _e735 = phi_6385_;
let _e737 = phi_6383_;
let _e739 = phi_6382_;
local_9 = _e737;
local_10 = _e735;
local_11 = _e735;
local_12 = _e735;
if (_e739 < 1.5f) {
let _e741 = (floor((_e729 * 1.1547005f)) + _e739);
let _e746 = (0.5f * (_e741 - (floor((_e741 / 2f)) * 2f)));
let _e748 = q_2[0u];
let _e751 = floor(((_e748 - _e746) + 0.5f));
let _e754 = vec2<f32>((_e751 + _e746), (_e741 * 0.8660254f));
let _e755 = (_e727 - _e754);
let _e756 = dot(_e755, _e755);
phi_7062_ = _e733;
phi_7049_ = _e735;
phi_7045_ = _e737;
if (_e756 < _e733) {
if ((_e751 == 0f) && (_e741 == 0f)) {
phi_7042_ = 0f;
} else {
param_88 = (vec2<f32>(_e751, _e741) + vec2<f32>(3f, 3f));
let _e763 = hash21_f((&param_88));
phi_7042_ = _e763;
}
let _e765 = phi_7042_;
phi_7062_ = _e756;
phi_7049_ = _e765;
phi_7045_ = _e754;
}
let _e767 = phi_7062_;
let _e769 = phi_7049_;
let _e771 = phi_7045_;
local_13 = _e767;
local_14 = _e769;
local_15 = _e771;
continue;
} else {
break;
}
continuing {
let _e1614 = local_13;
phi_7041_ = _e1614;
let _e1617 = local_14;
phi_6385_ = _e1617;
let _e1620 = local_15;
phi_6383_ = _e1620;
phi_6382_ = (_e739 + 1f);
}
}
let _e774 = local_9;
let _e778 = local_10;
if (_e778 > 0f) {
let _e781 = local_11;
param_89 = _e781;
let _e782 = tcOther_f((&param_89));
tcM = _e782;
}
let _e784 = local_12;
phi_6396_ = (_e784 * 6.2831855f);
phi_6394_ = (_e723 + (_e774 * _e721));
phi_6391_ = _e717;
}
let _e787 = phi_6396_;
let _e789 = phi_6394_;
let _e791 = phi_6391_;
let _e792 = (_e791 * 1.8691587f);
param_90 = -0.5f;
let _e793 = rot_f((&param_90));
let _e794 = (*p_10);
let _e798 = ((_e793 * (_e794 - _e789)) / vec2(_e791));
let _e799 = (_e787 != 0f);
phi_6397_ = _e798;
if _e799 {
param_91 = -(_e787);
let _e801 = rot_f((&param_91));
phi_6397_ = (_e801 * _e798);
}
let _e804 = phi_6397_;
let _e805 = length(_e804);
let _e806 = (_e805 > 1f);
phi_2521_ = _e806;
if _e806 {
phi_2521_ = _e685;
}
let _e808 = phi_2521_;
phi_6804_ = _e805;
phi_6619_ = 1f;
phi_6416_ = _e533;
phi_6414_ = _e804;
phi_6412_ = _e806;
if _e808 {
let _e810 = (_e805 * _e805);
phi_6804_ = (1f / _e805);
phi_6619_ = smoothstep(0.2f, 0.8f, _e684);
phi_6416_ = (_e533 / _e810);
phi_6414_ = (_e804 / vec2(_e810));
phi_6412_ = false;
}
let _e816 = phi_6804_;
let _e818 = phi_6619_;
let _e820 = phi_6416_;
let _e822 = phi_6414_;
let _e824 = phi_6412_;
tcRing_f();
if _e824 {
phi_6421_ = (_e822 / vec2(max(dot(_e822, _e822), 0.000001f)));
} else {
phi_6421_ = _e822;
}
let _e830 = phi_6421_;
param_92 = _e830;
param_93 = (_e820 / _e791);
let _e832 = tcFind_f((&param_92), (&param_93));
t_2 = _e832;
let _e833 = (*p_10);
param_94 = ((_e833 * vec2<f32>(2.6f, 4.2f)) + vec2<f32>(1.7f, 1.7f));
let _e836 = noise_f((&param_94));
let _e838 = (*p_10);
param_95 = ((_e838 * vec2<f32>(13f, 30f)) + vec2<f32>(5f, 5f));
let _e841 = noise_f((&param_95));
let _e844 = (*p_10);
param_96 = (_e844 * vec2<f32>(38f, 150f));
let _e846 = noise_f((&param_96));
param_97 = 0.7f;
let _e849 = rot_f((&param_97));
let _e850 = (*p_10);
param_98 = ((_e849 * _e850) * 230f);
let _e853 = noise_f((&param_98));
let _e856 = (0.3f * _e672);
let _e857 = (((((0.46f * _e836) + (0.2f * _e841)) + (0.17f * _e846)) + (0.1f * _e853)) + _e856);
let _e860 = given.uPad;
let _e862 = ((0.1f * _e860) * _e536);
let _e863 = !(_e824);
phi_2623_ = _e863;
if _e863 {
let _e865 = t_2.r;
phi_2623_ = (_e865 > 0f);
}
let _e868 = phi_2623_;
phi_7032_ = _e670;
phi_6898_ = _e674;
if _e868 {
if _e799 {
param_99 = _e787;
let _e869 = rot_f((&param_99));
let _e871 = t_2.c;
t_2.c = (_e869 * _e871);
}
let _e873 = t_2;
par_1 = _e873;
let _e876 = given.uOwn[0i];
let _e877 = (_e876 > 0f);
phi_2650_ = _e877;
if _e877 {
let _e879 = t_2.r;
phi_2650_ = ((_e879 * _e791) > 0.022f);
}
let _e883 = phi_2650_;
if _e883 {
param_100 = _e787;
let _e884 = rot_f((&param_100));
let _e887 = t_2.c;
let _e890 = t_2.r;
let _e893 = t_2.r;
let _e895 = t_2;
param_101 = _e895;
let _e896 = t_2.c;
param_102 = _e896;
param_103 = (((_e884 * _e822) - _e887) / vec2(_e890));
param_104 = (_e893 * _e791);
param_105 = _e820;
tcInner_f((&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
let _e897 = param_101;
t_2 = _e897;
let _e899 = t_2.rim;
if (_e899 > 1.5f) {
let _e902 = par_1.c;
let _e903 = t_2.c;
let _e905 = par_1.r;
t_2.c = (_e902 + (_e903 * _e905));
let _e908 = par_1.r;
let _e909 = t_2.r;
t_2.r = (_e909 * _e908);
let _e911 = par_1.r;
let _e913 = t_2.d;
t_2.d = (_e913 * _e911);
t_2.rim = 0f;
}
}
param_106 = 0.5f;
let _e915 = rot_f((&param_106));
let _e917 = t_2.c;
let _e920 = (((_e915 * _e917) * _e791) + _e789);
let _e921 = t_2.c;
let _e922 = t_2.c;
e = (_e921 / vec2(max(length(_e922), 0.00001f)));
param_107 = 0.5f;
let _e927 = rot_f((&param_107));
param_108 = _e787;
let _e928 = rot_f((&param_108));
let _e935 = t_2.r;
let _e939 = ((((((_e927 * _e928) * _e822) * _e791) + _e789) - _e920) / vec2(max((_e935 * _e791), 0.00001f)));
if _e799 {
param_109 = -(_e787);
let _e941 = rot_f((&param_109));
let _e943 = par_1.c;
let _e945 = par_1.c;
e = ((_e941 * _e943) / vec2(max(length(_e945), 0.00001f)));
} else {
if _e877 {
let _e951 = par_1.c;
let _e952 = par_1.c;
e = (_e951 / vec2(max(length(_e952), 0.00001f)));
}
}
let _e957 = t_2.r;
let _e958 = (_e957 * _e791);
let _e960 = t_2.d;
let _e961 = (_e960 * _e791);
param_110 = _e958;
let _e964 = tcSize_f((&param_110));
param_111 = _e920;
let _e965 = tcPiece_f((&param_111));
m_2 = _e965;
let _e967 = m_2[3u];
let _e970 = clamp(((_e967 * 0.95f) * _e536), 0f, 1f);
param_112 = _e964;
let _e971 = band_f((&param_112));
let _e972 = (_e971 * _e536);
let _e974 = t_2.k;
if (_e974 < 0.5f) {
phi_6501_ = vec3<f32>(0.755f, 0.715f, 0.63f);
} else {
let _e976 = t_2.k;
if (_e976 < 1.5f) {
phi_6500_ = vec3<f32>(0.62f, 0.185f, 0.11f);
} else {
let _e978 = t_2.k;
phi_6500_ = select(vec3<f32>(0.7f, 0.49f, 0.21f), vec3<f32>(0.1f, 0.155f, 0.285f), vec3((_e978 < 2.5f)));
}
let _e983 = phi_6500_;
phi_6501_ = _e983;
}
let _e985 = phi_6501_;
let _e986 = t_2.k;
if (_e986 < 0.5f) {
let _e990 = given.uKind[1i];
phi_6504_ = _e990;
} else {
let _e991 = t_2.k;
if (_e991 < 1.5f) {
let _e995 = given.uKind[3i];
phi_6503_ = _e995;
} else {
let _e996 = t_2.k;
if (_e996 < 2.5f) {
let _e1000 = given.uKind[0i];
phi_6502_ = _e1000;
} else {
let _e1003 = given.uKind[2i];
phi_6502_ = _e1003;
}
let _e1005 = phi_6502_;
phi_6503_ = _e1005;
}
let _e1007 = phi_6503_;
phi_6504_ = _e1007;
}
let _e1009 = phi_6504_;
let _e1010 = t_2.k;
if (_e1010 < 2.5f) {
phi_6505_ = (0.46f + (0.1f * smoothstep(0.35f, 0.6f, _e964)));
} else {
phi_6505_ = (0.2f + (0.2f * smoothstep(0.2f, 0.5f, _e964)));
}
let _e1019 = phi_6505_;
let _e1020 = t_2.k;
if (_e1020 < 0.5f) {
phi_6508_ = _e860;
} else {
let _e1022 = t_2.k;
if (_e1022 < 1.5f) {
let _e1025 = given.uPhrase;
phi_6507_ = _e1025;
} else {
let _e1026 = t_2.k;
if (_e1026 < 2.5f) {
let _e1029 = given.uDrone;
phi_6506_ = _e1029;
} else {
phi_6506_ = _e549;
}
let _e1031 = phi_6506_;
phi_6507_ = _e1031;
}
let _e1033 = phi_6507_;
phi_6508_ = _e1033;
}
let _e1035 = phi_6508_;
let _e1036 = _e965.xyz;
let _e1037 = m_2[3u];
let _e1043 = mix(_e1009, (_e1036 / vec3(max(_e1037, 0.02f))), vec3((0.6f * _e970)));
let _e1052 = t_2.k;
let _e1058 = mix(_e985, min(((_e1043 * (dot(_e985, vec3<f32>(0.3f, 0.6f, 0.1f)) + 0.05f)) / vec3(max(dot(_e1043, vec3<f32>(0.3f, 0.6f, 0.1f)), 0.08f))), vec3<f32>(1f, 1f, 1f)), vec3((0.1f + (select(0.38f, 0.16f, (_e1052 < 0.5f)) * _e970))));
let _e1060 = e[1u];
let _e1063 = e[0u];
param_113 = (-(_e1060) / max((1f - _e1063), 0.00001f));
let _e1068 = par_1.rim;
param_114 = _e1068;
let _e1069 = tcStruck_f((&param_113), (&param_114));
let _e1071 = given.uHits;
let _e1073 = (_e876 < 0f);
phi_6584_ = 1f;
if _e1073 {
phi_6584_ = smoothstep(0.75f, 1.15f, (_e958 / ((_e876 * -0.085f) * min(1f, _e792))));
}
let _e1081 = phi_6584_;
let _e1084 = given.uOwn[7i];
let _e1085 = (_e1084 > 0f);
phi_6558_ = _e1058;
if _e1085 {
let _e1086 = t_2.k;
param_115 = _e1086;
let _e1087 = tcDye_f((&param_115));
let _e1088 = m_2[3u];
phi_6558_ = mix(_e1058, (mix(_e1087, (_e1036 / vec3(max(_e1088, 0.02f))), vec3((0.3f * _e970))) * (0.8f + (0.35f * _e970))), vec3(_e1084));
}
let _e1101 = phi_6558_;
param_116 = _e964;
let _e1102 = tcCue_f((&param_116));
let _e1103 = max((_e1069 * _e1071), _e1102);
let _e1112 = (((((_e1019 + (0.42f * _e970)) + (0.13f * _e972)) + _e862) + ((0.07f * _e1035) * _e536)) + _e1103);
phi_6538_ = _e1112;
if (_e1084 != 0f) {
if _e1085 {
phi_6521_ = (0.5f * _e1084);
} else {
phi_6521_ = ((_e1019 * _e1084) * 1.25f);
}
let _e1118 = phi_6521_;
phi_6538_ = (_e1112 + _e1118);
}
let _e1121 = phi_6538_;
let _e1124 = given.uOwn[4i];
let _e1125 = (_e1124 != 0f);
phi_6536_ = _e961;
if _e1125 {
param_117 = 0.5f;
let _e1126 = rot_f((&param_117));
param_118 = (_e1126 * _e939);
param_119 = _e961;
param_120 = _e958;
let _e1128 = t_2.k;
param_121 = _e1128;
let _e1129 = tcForm_f((&param_118), (&param_119), (&param_120), (&param_121));
phi_6536_ = _e1129;
}
let _e1131 = phi_6536_;
let _e1133 = min(0.0034f, (0.16f * _e958));
let _e1135 = max((_e1131 - _e1133), 0f);
let _e1137 = (0.05f * _e958);
let _e1150 = ((min((0.12f + (0.68f * (_e1121 - (0.14f * exp((-(_e1135) / (0.01f + _e1137))))))), 0.585f) + (0.3f * _e1103)) + (0.25f * max(_e1084, 0f)));
let _e1155 = smoothstep((_e857 - 0.06f), (_e857 + 0.34f), _e1150);
let _e1158 = (2f * _e820);
let _e1160 = smoothstep(_e1158, (7f * _e820), _e958);
let _e1162 = (0.7f * _e820);
let _e1166 = (mix(clamp((_e1150 * 1.4f), 0f, 1f), smoothstep((_e857 - 0.095f), (_e857 + -0.024999999f), _e1150), _e1160) * smoothstep((_e1133 - _e1162), (_e1133 + _e1162), _e1131));
let _e1167 = (*p_10);
param_122 = (_e1167 * vec2<f32>(9f, 60f));
let _e1169 = noise_f((&param_122));
let _e1184 = (((_e1101 * ((0.8f + (0.16f * _e1169)) + (0.24f * _e558))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e674 * 0.5f)), vec3((0.6f - (0.4f * _e1155))))) * (0.94f + (0.22f * _e972)));
let _e1189 = mix(_e1184, min(((_e1184 * 1.35f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3<f32>(1f, 1f, 1f)), vec3(_e1103));
let _e1191 = (smoothstep(_e820, (3.5f * _e820), _e958) * (_e1081 * _e818));
let _e1194 = given.uOwn[5i];
phi_6646_ = _e1189;
if (_e1194 < 0f) {
param_123 = _e1131;
param_124 = (0.026f * clamp(_e792, 0.45f, 1.5f));
param_125 = _e820;
let _e1198 = tcRings_f((&param_123), (&param_124), (&param_125));
phi_6646_ = mix(_e1189, (mix(_e674, _e1189, vec3<f32>(0.16f, 0.16f, 0.16f)) * (1f - (0.1f * _e1198))), vec3(((-(_e1194) * _e1198) * (1f - (0.5f * _e1103)))));
}
let _e1211 = phi_6646_;
phi_6685_ = _e1166;
phi_6678_ = _e674;
if (_e1194 > 0f) {
param_126 = _e939;
param_127 = _e1211;
param_128 = _e970;
let _e1223 = tcClear_f((&param_126), (&param_127), (&param_128));
let _e1224 = smoothstep(0f, _e1158, _e1131);
let _e1233 = given.uOwn[1i];
let _e1242 = ((_e674 * (1f - ((((0.35f * _e1194) * _e1191) * max(_e1233, 0f)) * _e1224))) + (((((_e1223 * _e1224) * _e1194) * _e1191) * _e1160) * mix(1f, 0.25f, max(_e628, 0f))));
phi_6679_ = _e1242;
if (_e628 > 0f) {
phi_6679_ = mix(_e1242, (_e1242 * mix(vec3<f32>(1f, 1f, 1f), _e1211, vec3<f32>(0.75f, 0.75f, 0.75f))), vec3(((((_e1194 * _e628) * _e1191) * _e1224) * (0.3f + (0.5f * dot(_e939, _e939))))));
}
let _e1256 = phi_6679_;
phi_6685_ = (_e1166 * mix(1f, max((1f - smoothstep(0f, (0.0035f + _e1137), _e1135)), (((0.55f * _e970) * _e970) + (0.75f * _e1103))), _e1194));
phi_6678_ = _e1256;
}
let _e1258 = phi_6685_;
let _e1260 = phi_6678_;
phi_6680_ = _e1260;
if _e1125 {
phi_6680_ = (_e1260 * (1f - ((((0.5f * abs(_e1124)) * _e1081) * (1f - smoothstep(-(_e820), _e820, _e1131))) * exp((min(_e1131, 0f) / (0.006f + (0.08f * _e958)))))));
}
let _e1277 = phi_6680_;
let _e1287 = (_e670 * (1f - ((0.6f * _e1258) * _e1155)));
let _e1289 = (1f - _e1258);
param_129 = 0.5f;
let _e1294 = rot_f((&param_129));
if _e685 {
phi_6726_ = _e939;
} else {
let _e1295 = (*p_10);
phi_6726_ = ((_e1295 - _e920) / vec2(_e958));
}
let _e1300 = phi_6726_;
g_1 = ((_e1294 * _e1300) - vec2<f32>(0f, 0.3f));
let _e1306 = g_1[1u];
let _e1308 = g_1[1u];
let _e1312 = g_1[0u];
let _e1313 = g_1[0u];
let _e1324 = ((mix(_e1277, _e1211, vec3(((_e1258 * (0.82f + (0.15f * _e1155))) * _e1191))) * (1f - (((0.5f * _e1258) * _e1289) * _e1191))) + ((((vec3<f32>(0.16f, 0.17f, 0.18f) * _e1103) * _e1258) * exp((((-(_e1306) * _e1308) * 22f) - ((_e1312 * _e1313) * 2f)))) * ((0.5f + (_e1287 * 2f)) + (0.5f * _e672))));
let _e1327 = given.uOwn[1i];
let _e1328 = (_e1327 != 0f);
phi_6772_ = _e1324;
if _e1328 {
param_130 = _e1324;
param_131 = _e939;
param_132 = (max(_e1194, 0f) * _e1289);
let _e1333 = tcRelief_f((&param_130), (&param_131), (&param_132));
phi_6772_ = mix(_e1324, _e1333, vec3((_e1191 * smoothstep(0f, _e1158, _e1131))));
}
let _e1337 = phi_6772_;
let _e1339 = (_e1131 - (0.5f * _e1133));
if _e685 {
phi_6766_ = _e939;
} else {
let _e1340 = (*p_10);
phi_6766_ = ((_e1340 - _e920) / vec2(_e958));
}
let _e1345 = phi_6766_;
if _e685 {
phi_6773_ = (_e939 * _e958);
} else {
let _e1369 = (*p_10);
phi_6773_ = (_e1369 - _e920);
}
let _e1372 = phi_6773_;
let _e1373 = length(_e1372);
let _e1374 = smoothstep(0.012f, 0.03f, _e958);
phi_3588_ = _e1328;
if !(_e1328) {
phi_3588_ = _e1073;
}
let _e1377 = phi_3588_;
phi_6791_ = _e1374;
if _e1377 {
phi_6791_ = (_e1374 * (_e1081 * (1f - abs(_e1327))));
}
let _e1383 = phi_6791_;
phi_6796_ = _e1383;
if _e685 {
phi_6796_ = (_e1383 * _e818);
}
let _e1386 = phi_6796_;
let _e1388 = given.uKeys;
phi_7032_ = _e1287;
phi_6898_ = (mix(((_e1337 * (1f - ((0.65f * _e1191) * (1f - smoothstep(0f, (0.0012f + (0.6f * _e820)), abs(_e1339)))))) * (1f + ((((0.35f * _e1191) * dot(_e1345, vec2<f32>(0.55f, -0.83f))) * (1f - smoothstep(0f, (0.0025f + _e820), abs((_e1339 - 0.0022f))))) * smoothstep(0.01f, 0.03f, _e958)))), vec3<f32>(0.755f, 0.715f, 0.63f), vec3(((_e1388 * _e1386) * (1f - smoothstep(-(_e820), _e820, (_e1373 - min(0.011f, (0.2f * _e958)))))))) * (1f - ((0.85f * _e1386) * (1f - smoothstep(0.0012f, (0.0022f + _e820), _e1373)))));
}
let _e1407 = phi_7032_;
let _e1409 = phi_6898_;
let _e1411 = given.uDrone;
let _e1414 = (0.026f + ((0.016f * _e1411) * _e536));
let _e1416 = ((_e816 - 1f) * _e791);
phi_6862_ = _e1414;
if _e713 {
phi_6862_ = (_e1414 * mix(1f, (_e791 * 2.6168222f), _e701));
}
let _e1421 = phi_6862_;
phi_6866_ = _e1421;
if _e685 {
phi_6866_ = (_e1421 * (1f - (0.5f * _e684)));
}
let _e1426 = phi_6866_;
let _e1427 = -(_e820);
let _e1436 = (0.2f * _e1411);
let _e1443 = given.uOwn[7i];
phi_6899_ = vec3<f32>(0.1f, 0.155f, 0.285f);
if (_e1443 > 0f) {
let _e1447 = given.uKind[0i];
phi_6899_ = mix(vec3<f32>(0.1f, 0.155f, 0.285f), _e1447, vec3(_e1443));
}
let _e1451 = phi_6899_;
let _e1455 = given.uKind[0i];
let _e1475 = (mix(_e1409, (mix((_e1451 * 0.62f), (_e1455 * 0.28f), vec3((0.25f + _e1436))) * (0.85f + _e856)), vec3(((smoothstep(_e1427, _e820, _e1416) * (1f - smoothstep((_e1426 - _e820), (_e1426 + _e820), _e1416))) * (0.3f + (0.64f * smoothstep((_e857 - 0.099999994f), (_e857 + -0.02f), ((0.56f + (_e1436 * _e536)) + _e862))))))) * (1f - (0.55f * (1f - smoothstep(0f, (0.0012f + _e820), abs(((_e1416 - _e1426) - 0.007f)))))));
phi_3762_ = _e824;
if _e824 {
let _e1477 = t_2.r;
phi_3762_ = (_e1477 > 0f);
}
let _e1480 = phi_3762_;
phi_7024_ = _e1475;
if _e1480 {
let _e1482 = t_2.r;
let _e1483 = (_e1482 * _e791);
if _e799 {
param_133 = _e787;
let _e1488 = rot_f((&param_133));
let _e1490 = t_2.c;
t_2.c = (_e1488 * _e1490);
}
param_134 = 0.5f;
let _e1492 = rot_f((&param_134));
let _e1494 = t_2.c;
let _e1496 = t_2.c;
let _e1507 = given.uKind[3i];
let _e1510 = t_2.rim;
let _e1512 = given.uPhrase;
let _e1519 = (*p_10);
phi_7024_ = mix(_e1475, mix(vec3<f32>(0.755f, 0.715f, 0.63f), _e1507, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3((((_e1510 * (0.12f + (0.88f * clamp(((_e1512 * 1.6f) * _e536), 0f, 1f)))) * (1f - smoothstep(_e1427, _e820, (length((_e1519 - ((((_e1492 * _e1494) / vec2(max(length(_e1496), 0.00001f))) * (_e791 + (0.5f * _e1426))) + _e789))) - min((0.0085f * min(_e792, 1f)), (0.25f * _e1483)))))) * smoothstep((2f * _e820), (5f * _e820), _e1483))));
}
let _e1533 = phi_7024_;
let _e1534 = tcPx;
let _e1553 = (*p_10);
let _e1557 = given.uTime;
let _e1565 = (*p_10);
let _e1575 = given.uSpace;
let _e1576 = (0.2f * _e1575);
let _e1581 = ((1.25f - (0.22f * smoothstep(-0.9f, 0.7f, dot(_e1565, vec2<f32>(0.7f, -0.7f))))) - (((0.5f * _e630) * (1f - abs(_e684))) * smoothstep((-0.16f - _e1576), (0.16f + _e1576), (((dot(_e1553, vec2<f32>(0.94f, 0.34f)) - 0.46f) - (0.02f * sin((_e1557 * 0.05f)))) - (0.25f * (_e661 - 1f))))));
phi_7025_ = _e1581;
if _e693 {
phi_7025_ = mix(_e1581, 1f, -(_e684));
}
let _e1585 = phi_7025_;
let _e1589 = given.uMic;
return ((mix((_e1533 * (1f - ((0.85f * _e630) * (1f - smoothstep(0.0012f, (0.003f + _e1534), min(abs((_e599 - 0.205f)), abs((_e602 + 0.235f)))))))), (vec3<f32>(0.13f, 0.11f, 0.1f) * (1f + (60f * max(dot(_e623, vec2<f32>(-0.6f, 0.8f)), 0f)))), vec3((_e630 * (1f - smoothstep(-(_e1534), _e1534, (length(_e623) - 0.0062f)))))) * ((_e1585 * ((0.84f + (0.22f * _e545)) + (0.08f * _e1589))) * (1f + (_e1407 * 1.2f)))) * mix(vec3<f32>(0.94f, 0.97f, 1.06f), vec3<f32>(1.03f, 1f, 0.95f), vec3(clamp(_e1585, 0f, 1f))));
}
fn tcSlide_f() -> f32 {
let _e465 = given.uTravel;
let _e468 = given.uLoop;
return (5.774542f * (fract((((0.0085f * _e465) + (0.02f * sin((6.2831855f * _e468)))) + 0.17f)) - 0.5f));
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec3<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: vec3<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var phi_7511_: vec3<f32>;
var phi_7506_: vec3<f32>;
var phi_7505_: vec3<f32>;
var phi_7509_: vec3<f32>;
var phi_7508_: vec3<f32>;
var phi_7507_: vec3<f32>;
var phi_7510_: vec3<f32>;
let _e481 = given.uRes[1u];
let _e482 = (1f / _e481);
tcPx = _e482;
let _e483 = tcSlide_f();
tcM = exp(_e483);
let _e487 = given.uOwn[3i];
if (_e487 == 0f) {
tcFar1_ = 0f;
tcBare = 0f;
tcLamp = 1f;
let _e490 = given.uVar;
if (_e490 < 0.5f) {
let _e492 = (*p_11);
param_135 = _e492;
let _e493 = tcBoard_f((&param_135));
phi_7511_ = _e493;
} else {
let _e494 = (*p_11);
param_136 = _e494;
let _e495 = tcPaper_f((&param_136));
phi_7511_ = _e495;
}
let _e497 = phi_7511_;
return _e497;
}
let _e498 = (*p_11);
param_137 = _e498;
let _e499 = tcEye_f((&param_137));
let _e500 = tcBare;
if (_e500 < 0f) {
let _e502 = (*p_11);
param_138 = (_e502 + vec2<f32>(0f, (0.28f + (0.373f / max(_e487, 0.0001f)))));
let _e508 = tcSky_f((&param_138));
return _e508;
}
let _e509 = tcBare;
if (_e509 > 0f) {
tcPx = _e482;
let _e512 = given.uVar;
if (_e512 < 0.5f) {
let _e514 = (*p_11);
param_139 = _e514;
let _e515 = tcBoard_f((&param_139));
phi_7506_ = _e515;
} else {
let _e516 = (*p_11);
param_140 = _e516;
let _e517 = tcPaper_f((&param_140));
phi_7506_ = _e517;
}
let _e519 = phi_7506_;
phi_7507_ = _e519;
} else {
let _e521 = given.uVar;
let _e522 = (_e521 < 0.5f);
if _e522 {
param_141 = _e499;
let _e523 = tcBoard_f((&param_141));
phi_7505_ = _e523;
} else {
param_142 = _e499;
let _e524 = tcPaper_f((&param_142));
phi_7505_ = _e524;
}
let _e526 = phi_7505_;
let _e527 = tcLamp;
let _e528 = (_e526 * _e527);
phi_7508_ = _e528;
if (_e487 > 0f) {
let _e531 = (0.43f / max(_e487, 0.0001f));
let _e534 = (*p_11);
let _e536 = smoothstep((_e531 - (2f / _e481)), _e531, length(_e534));
phi_7509_ = _e528;
if (_e536 > 0f) {
param_143 = select(vec3<f32>(0.86f, 0.78f, 0.6f), vec3<f32>(0.4f, 0.33f, 0.27f), vec3(_e522));
let _e540 = (*p_11);
param_144 = _e540;
param_145 = 1f;
let _e541 = tcGround_f((&param_143), (&param_144), (&param_145));
param_146 = _e541;
let _e542 = (*p_11);
param_147 = _e542;
let _e543 = tcBeyond_f((&param_146), (&param_147));
phi_7509_ = mix(_e528, _e543, vec3(_e536));
}
let _e547 = phi_7509_;
phi_7508_ = _e547;
}
let _e549 = phi_7508_;
phi_7507_ = _e549;
}
let _e551 = phi_7507_;
let _e552 = tcFar1_;
if (_e552 > 0f) {
let _e555 = (*p_11)[0u];
param_148 = vec2<f32>(_e555, 0.28f);
let _e557 = tcSky_f((&param_148));
let _e558 = tcFar1_;
let _e559 = tcFar1_;
phi_7510_ = mix(_e551, _e557, vec3((_e558 * _e559)));
} else {
phi_7510_ = _e551;
}
let _e564 = phi_7510_;
return _e564;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_149: f32;
var phi_7512_: f32;
let _e468 = given.uStand[0u];
param_149 = _e468;
let _e469 = rot_f((&param_149));
let _e470 = (*p_12);
(*p_12) = (_e469 * _e470);
let _e474 = given.uBend[0u];
if (_e474 > 1.5f) {
let _e476 = (6.2831855f / _e474);
let _e477 = (*p_12);
let _e478 = length(_e477);
if (_e478 > 0.00001f) {
let _e481 = (*p_12)[1u];
let _e483 = (*p_12)[0u];
phi_7512_ = atan2(_e481, _e483);
} else {
phi_7512_ = 0f;
}
let _e486 = phi_7512_;
let _e493 = abs(((_e486 - (floor((_e486 / _e476)) * _e476)) - (3.1415927f / _e474)));
(*p_12) = (vec2<f32>(cos(_e493), sin(_e493)) * _e478);
}
let _e500 = given.uBend[1u];
let _e502 = (*p_12);
let _e503 = (*p_12);
let _e508 = (*p_12);
(*p_12) = (_e508 * max(0.2f, (1f + ((0.55f * _e500) * dot(_e502, _e503)))));
let _e512 = given.uBend[2u];
let _e515 = (*p_12)[1u];
let _e518 = given.uTime;
let _e522 = (*p_12)[1u];
let _e530 = (*p_12)[0u];
let _e535 = (*p_12)[0u];
let _e544 = (*p_12);
(*p_12) = (_e544 + (vec2<f32>((sin(((_e515 * 9f) + (_e518 * 0.53f))) + (0.6f * sin(((_e522 * 21f) - (_e518 * 0.71f))))), (sin(((_e530 * 8f) - (_e518 * 0.47f))) + (0.6f * sin(((_e535 * 19f) + (_e518 * 0.67f)))))) * (0.02f * _e512)));
let _e546 = (*p_12);
let _e549 = given.uStand[3u];
let _e553 = given.uStand;
return ((_e546 / vec2(_e549)) + _e553.yz);
}
fn main_1() {
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: vec3<f32>;
var param_157: vec2<f32>;
var phi_6326_: vec2<f32>;
var phi_6327_: vec3<f32>;
let _e473 = gl_FragCoord_1[0u];
let _e476 = given.uRes[1u];
let _e478 = gl_FragCoord_1[1u];
let _e480 = gl_FragCoord_1;
let _e485 = vec4<f32>(_e473, (_e476 - _e478), _e480.z, _e480.w).xy;
let _e487 = given.uRes;
let _e491 = ((_e485 - (_e487 * 0.5f)) / vec2(_e476));
let _e493 = given.uSize;
let _e496 = (_e491 / vec2((0.5f + _e493)));
let _e498 = given.uWorld;
let _e499 = (_e498 > 0.5f);
phi_6326_ = _e496;
if _e499 {
param_150 = _e496;
let _e500 = worldStand_f((&param_150));
phi_6326_ = _e500;
}
let _e502 = phi_6326_;
param_151 = _e502;
let _e503 = render_f((&param_151));
let _e504 = max(_e503, vec3<f32>(0f, 0f, 0f));
phi_6327_ = _e504;
if _e499 {
param_152 = _e504;
param_153 = _e491;
let _e505 = worldColour_f((&param_152), (&param_153));
phi_6327_ = _e505;
}
let _e507 = phi_6327_;
param_154 = _e507;
let _e509 = given.uHue;
param_155 = _e509;
let _e510 = hueShift_f((&param_154), (&param_155));
param_156 = _e510;
let _e511 = grade_f((&param_156));
let _e513 = given.uTime;
param_157 = (_e485 + vec2((fract(_e513) * 91.7f)));
let _e518 = hash21_f((&param_157));
let _e523 = clamp((_e511 + vec3(((_e518 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e523.x, _e523.y, _e523.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
