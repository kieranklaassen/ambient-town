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
var<private> gC: array<vec3<f32>, 5>;
var<private> gR: array<f32, 5>;
var<private> lmTurn: array<vec4<f32>, 5>;
var<private> lmBig: f32;
var<private> gShake: vec3<f32>;
var<private> lmKey: vec3<f32>;
var<private> lmSun: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e322 = (*p);
(*p) = fract((_e322 * vec2<f32>(105.354f, 406.228f)));
let _e325 = (*p);
let _e326 = (*p);
let _e329 = (*p);
(*p) = (_e329 + vec2(dot(_e325, (_e326 + vec2<f32>(47.04f, 47.04f)))));
let _e333 = (*p)[0u];
let _e335 = (*p)[1u];
return fract((_e333 * _e335));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e322 = (*c);
let _e330 = (*c)[2u];
let _e334 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e322.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e334)) * _e330);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e324 = (*c_1);
let _e329 = (*c_1);
let _e335 = (*c_1)[2u];
let _e337 = (*c_1)[1u];
let _e340 = mix(vec4<f32>(_e324.z, _e324.y, -1f, 0.6666667f), vec4<f32>(_e329.y, _e329.z, 0f, -0.33333334f), vec4(step(_e335, _e337)));
q = _e340;
let _e343 = (*c_1)[0u];
let _e348 = (*c_1)[0u];
let _e353 = q[0u];
let _e354 = (*c_1)[0u];
r = mix(vec4<f32>(_e340.x, _e340.y, _e340.w, _e343), vec4<f32>(_e348, _e340.y, _e340.z, _e340.x), vec4(step(_e353, _e354)));
let _e359 = r[0u];
let _e361 = r[3u];
let _e363 = r[1u];
let _e365 = (_e359 - min(_e361, _e363));
let _e367 = r[2u];
let _e368 = r[3u];
let _e369 = r[1u];
let _e376 = r[0u];
let _e379 = r[0u];
return vec3<f32>(abs((_e367 + ((_e368 - _e369) / ((6f * _e365) + 0.000001f)))), (_e365 / (_e376 + 0.000001f)), _e379);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4500_: bool;
let _e326 = given.uCalm;
let _e327 = (_e326 <= 0f);
phi_4500_ = _e327;
if _e327 {
let _e329 = given.uPull;
phi_4500_ = (_e329 <= 0f);
}
let _e332 = phi_4500_;
if _e332 {
let _e333 = (*c_2);
return _e333;
}
let _e334 = (*c_2);
param = _e334;
let _e335 = gradeToHsv_f((&param));
h = _e335;
let _e337 = given.uArcMid;
let _e339 = given.uArcWide;
let _e341 = h[0u];
let _e349 = h[1u];
let _e352 = h[2u];
param_1 = vec3<f32>(fract((_e337 + (_e339 * sin((6.2831855f * (_e341 - 0.32f)))))), (_e349 * 0.9f), _e352);
let _e354 = gradeToRgb_f((&param_1));
let _e355 = (*c_2);
let _e357 = given.uPull;
(*c_2) = mix(_e355, _e354, vec3(_e357));
let _e360 = (*c_2);
let _e362 = (*c_2);
(*c_2) = mix(_e362, vec3(dot(_e360, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e326));
let _e366 = min(_e326, 0.5f);
let _e367 = (*c_2);
return ((_e367 * (1f - (0.2f * _e366))) + vec3((0.024f * _e366)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e323 = (*turn);
let _e324 = (_e323 * 6.2831855f);
let _e325 = cos(_e324);
let _e326 = (*c_3);
let _e328 = (*c_3);
let _e333 = (*c_3);
return (((_e326 * _e325) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e328) * sin(_e324))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e333)) * (1f - _e325)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e322 = (*c_4);
return dot(_e322, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4888_: f32;
var phi_4889_: vec3<f32>;
var phi_4890_: f32;
let _e326 = (*c_5);
let _e330 = given.uTouch[0u];
(*c_5) = (min(_e326, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e330)));
let _e334 = (*c_5);
let _e337 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e334, vec3((1f + (select(1.1f, 0.7f, (_e337 < 0f)) * _e337)))), vec3<f32>(0f, 0f, 0f));
let _e345 = (*c_5);
param_2 = _e345;
let _e346 = worldLight_f((&param_2));
let _e349 = given.uTouch[3u];
phi_4888_ = _e346;
if (_e349 > 0f) {
let _e351 = (*c_5);
(*c_5) = max((_e351 + vec3((_e349 * (1f - (2f * min(_e346, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e359 = (*c_5);
param_3 = _e359;
let _e360 = worldLight_f((&param_3));
phi_4888_ = _e360;
}
let _e362 = phi_4888_;
let _e364 = given.uToned;
if (_e364 > 0f) {
let _e366 = clamp(_e362, 0f, 1f);
if (_e366 < 0.5f) {
let _e370 = given.uTones[0i];
let _e373 = given.uTones[1i];
phi_4889_ = mix(_e370, _e373, vec3(smoothstep(0f, 0.5f, _e366)));
} else {
let _e379 = given.uTones[1i];
let _e382 = given.uTones[2i];
phi_4889_ = mix(_e379, _e382, vec3(smoothstep(0.5f, 1f, _e366)));
}
let _e387 = phi_4889_;
let _e388 = (*c_5);
(*c_5) = mix(_e388, _e387, vec3(_e364));
}
let _e391 = (*c_5);
param_4 = _e391;
let _e392 = worldLight_f((&param_4));
let _e394 = (*c_5);
let _e397 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e392), _e394, vec3((1f + (select(1.2f, 1f, (_e397 < 0f)) * _e397)))), vec3<f32>(0f, 0f, 0f));
let _e407 = given.uMist[3u];
if (_e407 > 0f) {
let _e410 = (*p_1)[1u];
let _e412 = clamp((0.5f + _e410), 0f, 1f);
let _e414 = given.uMistFrom;
if (_e414 < 0f) {
phi_4890_ = mix(1f, (1f - _e412), -(_e414));
} else {
phi_4890_ = mix(1f, _e412, _e414);
}
let _e421 = phi_4890_;
let _e422 = (*c_5);
let _e424 = given.uMist;
(*c_5) = mix(_e422, _e424.xyz, vec3(clamp((_e407 * mix(1f, (1.4f * _e421), abs(_e414))), 0f, 1f)));
}
let _e433 = (*c_5);
let _e435 = given.uEdge;
let _e436 = (*p_1);
return (_e433 * (1f - (_e435 * smoothstep(0.3f, 1.05f, length((_e436 * vec2<f32>(0.8f, 1.1f)))))));
}
fn skyAt_f(y: ptr<function, f32>, by: ptr<function, f32>) -> vec3<f32> {
let _e325 = given.uKind[1i];
let _e328 = given.uKind[3i];
let _e329 = (*by);
let _e333 = mix(_e325, _e328, vec3((0.35f + (0.3f * _e329))));
let _e336 = given.uKind[0i];
let _e337 = (_e336 * 0.75f);
let _e342 = (*y);
let _e343 = (*y);
let _e351 = given.uLevel;
let _e355 = (*by);
let _e356 = (*by);
let _e357 = (_e355 * _e356);
let _e358 = (_e357 * _e357);
let _e361 = (*by);
let _e364 = (*by);
return ((mix(((_e333 * _e333) * 1.15f), ((_e337 * _e337) * 0.8f), vec3(smoothstep(0f, 0.62f, sqrt((_e342 * sqrt(_e343)))))) * (0.75f + (0.35f * _e351))) + ((mix(_e328, vec3<f32>(1f, 0.9f, 0.75f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (((1.6f * smoothstep(0.9974f, 0.9982f, _e361)) + (0.55f * pow(_e364, 60f))) + (0.22f * (_e358 * _e358)))) * (0.7f + (0.5f * _e351))));
}
fn drop_f(w: ptr<function, vec3<f32>>, r_1: ptr<function, f32>, tu: ptr<function, vec4<f32>>) -> f32 {
var e: vec3<f32>;
let _e326 = (*w)[0u];
let _e328 = (*tu)[0u];
let _e331 = (*w)[1u];
let _e333 = (*tu)[1u];
let _e335 = ((_e326 * _e328) - (_e331 * _e333));
let _e336 = (*w)[0u];
let _e337 = (*tu)[1u];
let _e339 = (*w)[1u];
let _e340 = (*tu)[0u];
let _e342 = ((_e336 * _e337) + (_e339 * _e340));
(*w)[0u] = _e335;
(*w)[1u] = _e342;
let _e344 = (*w)[1u];
let _e346 = (*tu)[2u];
let _e349 = (*w)[2u];
let _e351 = (*tu)[3u];
let _e353 = ((_e344 * _e346) - (_e349 * _e351));
let _e354 = (*w)[1u];
let _e355 = (*tu)[3u];
let _e357 = (*w)[2u];
let _e358 = (*tu)[2u];
let _e360 = ((_e354 * _e355) + (_e357 * _e358));
(*w)[1u] = _e353;
(*w)[2u] = _e360;
let _e364 = given.uOwn[5i];
if (_e364 > 0f) {
let _e366 = (*w);
let _e369 = (*r_1);
let _e373 = (*w)[1u];
let _e376 = (*r_1);
return (length(vec2<f32>((length(_e366.xz) - ((1.15f * _e369) * _e364)), _e373)) - (_e376 * (1f - (0.66f * _e364))));
}
let _e381 = (*w);
let _e383 = (*r_1);
let _e386 = (abs(_e381) - vec3((0.72f * _e383)));
e = _e386;
let _e387 = (*w);
let _e389 = (*r_1);
let _e394 = e[0u];
let _e396 = e[1u];
let _e398 = e[2u];
let _e403 = (*r_1);
return mix((length(_e387) - _e389), (((length(max(_e386, vec3<f32>(0f, 0f, 0f))) + min(max(_e394, max(_e396, _e398)), 0f)) - (0.07f * _e403)) - 0.02f), -(_e364));
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e324 = (*b);
let _e325 = (*a);
let _e328 = (*k);
let _e331 = clamp((0.5f + ((0.5f * (_e324 - _e325)) / _e328)), 0f, 1f);
let _e332 = (*b);
let _e333 = (*a);
let _e335 = (*k);
return (mix(_e332, _e333, _e331) - ((_e335 * _e331) * (1f - _e331)));
}
fn map_f(p_2: ptr<function, vec3<f32>>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: vec3<f32>;
var param_9: f32;
var param_10: vec4<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var q_1: vec3<f32>;
var id: vec3<f32>;
var pc: vec3<f32>;
var edge: vec3<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var phi_4684_: f32;
var phi_4680_: i32;
var phi_4681_: f32;
var local: f32;
var local_1: f32;
var phi_4689_: f32;
var phi_4685_: i32;
var local_2: bool;
var local_3: f32;
var phi_4686_: f32;
var local_4: f32;
var phi_4695_: f32;
var phi_4694_: f32;
var local_5: bool;
var local_6: f32;
var phi_4690_: f32;
var local_7: bool;
var local_8: f32;
var phi_4691_: f32;
var phi_4698_: f32;
var phi_4696_: f32;
var phi_4700_: f32;
var phi_4699_: f32;
var local_9: f32;
var phi_4701_: f32;
var phi_4702_: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
phi_4684_ = 9f;
phi_4680_ = 0i;
loop {
let _e339 = phi_4684_;
let _e341 = phi_4680_;
let _e342 = (*p_2);
let _e344 = gC[_e341];
let _e348 = given.uOwn[0i];
let _e349 = (_e348 > 0f);
local_2 = _e349;
local_3 = _e348;
local_10 = _e348;
local_5 = _e349;
local_6 = _e348;
local_13 = _e348;
local_7 = _e349;
local_8 = _e348;
local_14 = _e348;
if _e349 {
phi_4681_ = _e348;
} else {
phi_4681_ = (_e348 * 1.15f);
}
let _e352 = phi_4681_;
let _e358 = gR[_e341];
let _e362 = given.uOwn[5i];
let _e363 = abs(_e362);
let _e369 = given.uOwn[1i];
let _e373 = ((0.42f * (1f - (0.72f * _e363))) * (1f - (0.45f * abs(_e369))));
param_5 = _e339;
param_6 = (length(((_e342 - _e344) * exp2((vec3<f32>(0.42f, -0.85f, 0.42f) * _e352)))) - _e358);
param_7 = _e373;
let _e374 = smin_f((&param_5), (&param_6), (&param_7));
local = _e362;
local_1 = _e374;
local_4 = _e373;
local_12 = _e374;
local_9 = _e363;
continue;
continuing {
let _e375 = (_e341 + 1i);
phi_4684_ = _e374;
phi_4680_ = _e375;
break if !((_e375 < 5i));
}
}
let _e379 = local;
let _e669 = local_12;
phi_4694_ = _e669;
if (_e379 != 0f) {
let _e381 = lmBig;
let _e383 = local_1;
let _e384 = (_e383 - _e381);
phi_4695_ = _e384;
if (_e384 < 0.46f) {
phi_4689_ = 9f;
phi_4685_ = 0i;
loop {
let _e387 = phi_4689_;
let _e389 = phi_4685_;
let _e390 = (*p_2);
let _e392 = gC[_e389];
let _e395 = local_2;
if _e395 {
let _e662 = local_10;
phi_4686_ = _e662;
} else {
let _e397 = local_3;
phi_4686_ = (_e397 * 1.15f);
}
let _e400 = phi_4686_;
param_8 = ((_e390 - _e392) * exp2((vec3<f32>(0.42f, -0.85f, 0.42f) * _e400)));
let _e405 = gR[_e389];
param_9 = _e405;
let _e407 = lmTurn[_e389];
param_10 = _e407;
let _e408 = drop_f((&param_8), (&param_9), (&param_10));
param_11 = _e387;
param_12 = _e408;
let _e410 = local_4;
param_13 = _e410;
let _e411 = smin_f((&param_11), (&param_12), (&param_13));
local_11 = _e411;
continue;
continuing {
let _e412 = (_e389 + 1i);
phi_4689_ = _e411;
phi_4685_ = _e412;
break if !((_e412 < 5i));
}
}
let _e666 = local_11;
phi_4695_ = _e666;
}
let _e416 = phi_4695_;
phi_4694_ = _e416;
}
let _e418 = phi_4694_;
let _e420 = local_5;
if _e420 {
let _e674 = local_13;
phi_4690_ = _e674;
} else {
let _e422 = local_6;
phi_4690_ = (_e422 * 1.15f);
}
let _e425 = phi_4690_;
let _e430 = local_7;
if _e430 {
let _e679 = local_14;
phi_4691_ = _e679;
} else {
let _e432 = local_8;
phi_4691_ = (_e432 * 1.15f);
}
let _e435 = phi_4691_;
let _e442 = (_e418 * (1f / max(1f, max(exp2((vec3<f32>(0.42f, -0.85f, 0.42f) * _e425)).x, exp2((vec3<f32>(0.42f, -0.85f, 0.42f) * _e435)).y))));
let _e445 = given.uOwn[2i];
let _e448 = (0.9f * max(-(_e445), 0f));
phi_4699_ = _e442;
if (_e448 < 0.4f) {
let _e450 = (*p_2);
let _e453 = given.uTime;
let _e457 = given.uTravel;
let _e461 = ((_e450 * 0.85f) + vec3<f32>(0.3f, ((_e453 * -0.06f) - (_e457 * 0.04f)), 0.1f));
q_1 = _e461;
let _e465 = q_1[2u];
let _e468 = q_1[0u];
let _e471 = ((_e461.xz * 0.8776f) + (vec2<f32>(-(_e465), _e468) * 0.4794f));
q_1[0u] = _e471.x;
q_1[2u] = _e471.y;
let _e474 = max(_e445, 0f);
let _e476 = (1f + (0.4f * _e474));
let _e477 = q_1;
let _e478 = (_e477 * _e476);
q_1 = _e478;
let _e479 = floor(_e478);
id = _e479;
let _e482 = mix(vec2<f32>(0.32f, 0.36f), vec2<f32>(0.38f, 0.24f), vec2(_e474));
let _e491 = (((_e478 - _e479) - vec3(_e482.x)) - (fract((_e479.yzx * vec3<f32>(0.37f, 0.61f, 0.79f))) * _e482.y));
let _e493 = id[0u];
let _e496 = id[1u];
let _e500 = id[2u];
let _e503 = sin((((_e493 * 1.7f) + (_e496 * 2.3f)) + (_e500 * 3.1f)));
let _e504 = (0.1f * _e503);
let _e507 = given.uHigh;
let _e510 = (*p_2);
let _e511 = (*p_2);
let _e518 = (_e445 > 0f);
phi_4698_ = 9f;
phi_4696_ = (((0.02f + _e504) + (0.04f * _e507)) - (0.3f * clamp(((dot(_e510, _e511) - 2.9f) * 0.7f), 0f, 1f)));
if _e518 {
let _e522 = (-(_e491) / vec3((0.85f * _e476)));
pc = _e522;
let _e523 = q_1;
edge = (vec3<f32>(0.5f, 0.5f, 0.5f) - abs(((_e523 - _e479) - vec3<f32>(0.5f, 0.5f, 0.5f))));
let _e531 = pc[2u];
let _e533 = pc[0u];
let _e537 = ((_e522.xz * 0.8776f) + (vec2<f32>(_e531, -(_e533)) * 0.4794f));
pc[0u] = _e537.x;
pc[2u] = _e537.y;
let _e540 = (*p_2);
let _e541 = pc;
let _e542 = (_e541 + _e540);
pc = _e542;
let _e544 = edge[0u];
let _e546 = edge[1u];
let _e548 = edge[2u];
phi_4698_ = (((min(_e544, min(_e546, _e548)) + 0.05f) + (0.07f * _e445)) / (0.95f * _e476));
phi_4696_ = ((mix((0.03f + _e504), (0.14f + (0.085f * _e503)), _e445) + (0.03f * _e507)) - (0.3f * clamp(((dot(_e542, _e542) - 2.4f) * 0.75f), 0f, 1f)));
}
let _e569 = phi_4698_;
let _e571 = phi_4696_;
param_14 = _e442;
param_15 = (((length(_e491) - _e571) / (0.85f * _e476)) + _e448);
param_16 = (0.2f - (0.12f * _e474));
let _e579 = smin_f((&param_14), (&param_15), (&param_16));
phi_4700_ = _e579;
if _e518 {
phi_4700_ = min(_e579, mix(_e579, _e569, smoothstep(0f, 0.2f, _e445)));
}
let _e584 = phi_4700_;
phi_4699_ = _e584;
}
let _e586 = phi_4699_;
let _e588 = (*p_2)[0u];
let _e591 = given.uTime;
let _e594 = sin(((_e588 * 3.1f) + (_e591 * 0.7f)));
let _e596 = local_9;
let _e602 = (*p_2)[1u];
let _e607 = (*p_2)[2u];
let _e612 = (_e586 + (((0.02f * (1f - (0.8f * _e596))) * _e594) * sin((((_e602 * 3.7f) - (_e591 * 0.5f)) + (_e607 * 2.9f)))));
let _e615 = given.uOwn[7i];
phi_4701_ = _e612;
if (_e615 > 0f) {
let _e620 = (*p_2)[1u];
let _e623 = (*p_2)[2u];
phi_4701_ = (_e612 + (((0.024f * _e615) * smoothstep(0.12f, 0.03f, _e612)) * sin((((_e620 * 30f) + _e594) + (2f * _e623)))));
}
let _e630 = phi_4701_;
let _e632 = given.uHits;
phi_4702_ = _e630;
if (_e632 > 0.01f) {
let _e634 = (*p_2);
let _e635 = gShake;
let _e637 = length((_e634 - _e635));
phi_4702_ = (_e630 + (((0.035f * _e632) * sin(((_e637 * 16f) - ((1f - _e632) * 12f)))) / (1f + (_e637 * _e637))));
}
let _e650 = phi_4702_;
return _e650;
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e323 = (*c_6);
let _e326 = (*c_6);
let _e327 = (*k_1);
return max(mix(vec3(dot(_e323, vec3<f32>(0.33f, 0.33f, 0.33f))), _e326, vec3(_e327)), vec3<f32>(0f, 0f, 0f));
}
fn tintAt_f(p_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_17: vec3<f32>;
var param_18: f32;
var phi_4727_: f32;
var phi_4726_: vec3<f32>;
var phi_4725_: i32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: vec3<f32>;
phi_4727_ = 0f;
phi_4726_ = vec3<f32>(0f, 0f, 0f);
phi_4725_ = 0i;
loop {
let _e325 = phi_4727_;
let _e327 = phi_4726_;
let _e329 = phi_4725_;
let _e330 = (*p_3);
let _e332 = gC[_e329];
let _e336 = gR[_e329];
let _e340 = exp((-7f * max((length((_e330 - _e332)) - _e336), -0.2f)));
let _e343 = given.uKind[_e329];
let _e345 = (_e327 + (_e343 * _e340));
let _e346 = (_e325 + _e340);
local_15 = _e346;
local_16 = _e346;
local_17 = _e346;
local_18 = _e345;
continue;
continuing {
let _e347 = (_e329 + 1i);
phi_4727_ = _e346;
phi_4726_ = _e345;
phi_4725_ = _e347;
break if !((_e347 < 5i));
}
}
let _e351 = local_15;
let _e353 = local_16;
let _e355 = local_17;
let _e358 = local_18;
param_17 = (_e358 / vec3<f32>(_e351, _e353, _e355));
param_18 = 1.5f;
let _e360 = rich_f((&param_17), (&param_18));
return _e360;
}
fn stuffAt_f(was: ptr<function, vec3<f32>>, pos: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, ndv: ptr<function, f32>, mirror: ptr<function, vec3<f32>>, far: ptr<function, vec3<f32>>, tb3_: ptr<function, vec3<f32>>, tb: ptr<function, f32>, ri: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: f32;
var param_23: f32;
var phi_4732_: vec3<f32>;
var phi_4734_: vec3<f32>;
var phi_4733_: vec3<f32>;
let _e336 = (*pos);
param_19 = _e336;
let _e337 = tintAt_f((&param_19));
let _e338 = (*was);
let _e341 = given.uOwn[4i];
phi_4734_ = _e338;
if (_e341 > 0f) {
let _e343 = (*n);
let _e344 = lmKey;
let _e348 = clamp(((dot(_e343, _e344) * 0.62f) + 0.38f), 0f, 1f);
let _e350 = (*n)[1u];
let _e353 = (*pos);
let _e354 = (*n);
param_20 = (_e353 + (_e354 * 0.22f));
let _e357 = map_f((&param_20));
let _e361 = (*pos);
let _e362 = lmKey;
let _e365 = (*n);
param_21 = ((_e361 + (_e362 * 0.42f)) + (_e365 * 0.05f));
let _e368 = map_f((&param_21));
let _e375 = given.uOwn[2i];
let _e378 = mix((clamp((0.5f + (2.2f * _e357)), 0f, 1f) * clamp((0.45f + (1.3f * _e368)), 0f, 1f)), 0.85f, clamp((_e375 * 3f), 0f, 1f));
let _e381 = (_e337 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e337 * 0.65f)));
let _e393 = given.uLevel;
let _e404 = (*ndv);
let _e413 = (*rd);
let _e414 = (*n);
let _e416 = lmKey;
let _e421 = (((((_e381 * (((((1.15f * _e348) * _e348) * (0.35f + (0.65f * _e378))) + ((0.16f * (0.5f + (0.5f * _e350))) * _e378)) + 0.05f)) * (0.8f + (0.4f * _e393))) + ((((_e381 * vec3<f32>(1f, 0.7f, 0.5f)) * 0.12f) * smoothstep(0.15f, 0.4f, _e348)) * smoothstep(0.65f, 0.4f, _e348))) + (mix(vec3<f32>(1f, 1f, 1f), _e337, vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.1f * pow((1f - _e404), 3f)) * (0.4f + _e348)))) + (vec3<f32>(0.16f, 0.1536f, 0.144f) * pow(clamp(dot(reflect(_e413, _e414), _e416), 0f, 1f), 14f)));
let _e424 = given.uOwn[3i];
phi_4732_ = _e421;
if (_e424 < 0f) {
let _e426 = (*n)[1u];
let _e428 = (*n);
let _e429 = lmSun;
param_22 = abs(_e426);
param_23 = clamp(dot(_e428, _e429), 0f, 1f);
let _e432 = skyAt_f((&param_22), (&param_23));
phi_4732_ = mix(_e421, (_e421 * ((_e432 * 1.4f) + vec3<f32>(0.45f, 0.45f, 0.45f))), vec3(-(_e424)));
}
let _e440 = phi_4732_;
let _e441 = (*was);
phi_4734_ = mix(_e441, _e440, vec3(_e341));
}
let _e445 = phi_4734_;
phi_4733_ = _e445;
if (_e341 < 0f) {
let _e447 = (*far);
let _e448 = (*tb3_);
let _e452 = (*tb);
let _e461 = (*tb);
let _e468 = given.uLevel;
let _e472 = (*tb);
let _e477 = (*ndv);
let _e480 = (0.75f * pow((1f - _e477), 4f));
let _e484 = (*mirror);
let _e488 = (*ndv);
let _e494 = given.uOwn[3i];
let _e499 = (*rd);
let _e500 = (*n);
let _e502 = lmKey;
let _e507 = (*ri);
let _e508 = lmKey;
let _e518 = (*was);
phi_4733_ = mix(_e518, (((((((_e447 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.15f, 0.15f, 0.15f) + (mix(_e337, _e448, vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.95f)), vec3(clamp((0.35f + (0.4f * _e452)), 0f, 1f)))) * exp((((_e337 - vec3<f32>(1f, 1f, 1f)) * _e461) * 0.5f))) + (((_e337 * _e337) * (0.03f + (0.16f * _e468))) * clamp((_e472 * 0.6f), 0f, 1f))) * (0.95f - _e480)) + ((_e484 * (0.05f + _e480)) * 1.1f)) * (1f - ((0.45f * pow((1f - _e488), 3f)) * max(_e494, 0f)))) + (vec3<f32>(1f, 0.97f, 0.92f) * (vec3((0.9f * pow(clamp(dot(reflect(_e499, _e500), _e502), 0f, 1f), 60f))) + (_e337 * (0.35f * pow(clamp(dot(_e507, _e508), 0f, 1f), 3f)))))), vec3(-(_e341)));
}
let _e523 = phi_4733_;
return _e523;
}
fn film_f(nm: ptr<function, f32>, cosv: ptr<function, f32>) -> vec3<f32> {
let _e323 = (*cosv);
let _e324 = (*cosv);
let _e330 = (*nm);
let _e337 = (vec3<f32>(0.5f, 0.5f, 0.5f) - (cos((vec3(((16.713272f * _e330) * sqrt((1f - ((1f - (_e323 * _e324)) * 0.56497175f))))) * vec3<f32>(0.0015384615f, 0.0018867925f, 0.002173913f))) * 0.5f));
return (_e337 * _e337);
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e322 = (*p_4);
(*p_4) = fract((_e322 * 0.1031f));
let _e325 = (*p_4);
let _e326 = (*p_4);
let _e330 = (*p_4);
(*p_4) = (_e330 + vec3(dot(_e325, (_e326.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e334 = (*p_4)[0u];
let _e336 = (*p_4)[1u];
let _e339 = (*p_4)[2u];
return fract(((_e334 + _e336) * _e339));
}
fn noise_f(p_5: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
let _e331 = (*p_5);
let _e332 = floor(_e331);
let _e333 = (*p_5);
let _e334 = fract(_e333);
f = ((_e334 * _e334) * (vec3<f32>(3f, 3f, 3f) - (_e334 * 2f)));
param_24 = _e332;
let _e339 = hash31_f((&param_24));
param_25 = (_e332 + vec3<f32>(1f, 0f, 0f));
let _e341 = hash31_f((&param_25));
let _e343 = f[0u];
param_26 = (_e332 + vec3<f32>(0f, 1f, 0f));
let _e346 = hash31_f((&param_26));
param_27 = (_e332 + vec3<f32>(1f, 1f, 0f));
let _e348 = hash31_f((&param_27));
let _e349 = f[0u];
let _e352 = f[1u];
param_28 = (_e332 + vec3<f32>(0f, 0f, 1f));
let _e355 = hash31_f((&param_28));
param_29 = (_e332 + vec3<f32>(1f, 0f, 1f));
let _e357 = hash31_f((&param_29));
let _e358 = f[0u];
param_30 = (_e332 + vec3<f32>(0f, 1f, 1f));
let _e361 = hash31_f((&param_30));
param_31 = (_e332 + vec3<f32>(1f, 1f, 1f));
let _e363 = hash31_f((&param_31));
let _e364 = f[0u];
let _e366 = f[1u];
let _e369 = f[2u];
return mix(mix(mix(_e339, _e341, _e343), mix(_e346, _e348, _e349), _e352), mix(mix(_e355, _e357, _e358), mix(_e361, _e363, _e364), _e366), _e369);
}
fn facing_f(p_6: ptr<function, vec3<f32>>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_32: vec3<f32>;
var param_33: f32;
var phi_4731_: f32;
var phi_4730_: vec3<f32>;
var phi_4729_: vec3<f32>;
var phi_4728_: i32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
phi_4731_ = 0f;
phi_4730_ = vec3<f32>(0f, 0f, 0f);
phi_4729_ = vec3<f32>(0f, 0f, 0f);
phi_4728_ = 0i;
loop {
let _e326 = phi_4731_;
let _e328 = phi_4730_;
let _e330 = phi_4729_;
let _e332 = phi_4728_;
let _e333 = (*p_6);
let _e335 = gC[_e332];
let _e336 = (_e333 - _e335);
let _e337 = length(_e336);
let _e339 = gR[_e332];
let _e343 = exp((-7f * max((_e337 - _e339), -0.2f)));
let _e346 = (_e330 + (_e336 * (_e343 / _e337)));
let _e349 = given.uKind[_e332];
let _e351 = (_e328 + (_e349 * _e343));
let _e352 = (_e326 + _e343);
local_19 = _e352;
local_20 = _e352;
local_21 = _e352;
local_22 = _e351;
local_23 = _e346;
continue;
continuing {
let _e353 = (_e332 + 1i);
phi_4731_ = _e352;
phi_4730_ = _e351;
phi_4729_ = _e346;
phi_4728_ = _e353;
break if !((_e353 < 5i));
}
}
let _e357 = local_19;
let _e359 = local_20;
let _e361 = local_21;
let _e364 = local_22;
param_32 = (_e364 / vec3<f32>(_e357, _e359, _e361));
param_33 = 1.5f;
let _e366 = rich_f((&param_32), (&param_33));
(*tint) = _e366;
let _e368 = local_23;
return normalize(_e368);
}
fn normalAt_f(p_7: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_34: vec3<f32>;
var phi_4707_: vec3<f32>;
var phi_4703_: i32;
var phi_4704_: vec3<f32>;
var phi_4705_: vec3<f32>;
var local_24: vec3<f32>;
phi_4707_ = vec3<f32>(0f, 0f, 0f);
phi_4703_ = 0i;
loop {
let _e324 = phi_4707_;
let _e326 = phi_4703_;
if (_e326 == 3i) {
phi_4705_ = vec3<f32>(1f, 1f, 1f);
} else {
if (_e326 == 0i) {
phi_4704_ = vec3<f32>(1f, -1f, -1f);
} else {
phi_4704_ = select(vec3<f32>(-1f, 1f, -1f), vec3<f32>(-1f, -1f, 1f), vec3((_e326 == 1i)));
}
let _e333 = phi_4704_;
phi_4705_ = _e333;
}
let _e335 = phi_4705_;
let _e336 = (_e335 * 0.003f);
let _e337 = (*p_7);
param_34 = (_e337 + _e336);
let _e339 = map_f((&param_34));
let _e341 = (_e324 + (_e336 * _e339));
local_24 = _e341;
continue;
continuing {
let _e342 = (_e326 + 1i);
phi_4707_ = _e341;
phi_4703_ = _e342;
break if !((_e342 < 4i));
}
}
let _e346 = local_24;
return normalize(_e346);
}
fn march_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t: ptr<function, f32>, steps: ptr<function, i32>, tmax: ptr<function, f32>) -> f32 {
var param_35: vec3<f32>;
var phi_4724_: i32;
phi_4724_ = 0i;
loop {
let _e328 = phi_4724_;
let _e329 = (*ro);
let _e330 = (*rd_1);
let _e331 = (*t);
param_35 = (_e329 + (_e330 * _e331));
let _e334 = map_f((&param_35));
if (_e334 < 0.004f) {
let _e336 = (*t);
return _e336;
}
let _e337 = (*t);
let _e338 = (*tmax);
if (_e337 > _e338) {
break;
}
let _e340 = (*t);
(*t) = (_e340 + _e334);
continue;
continuing {
let _e342 = (_e328 + 1i);
let _e343 = (*steps);
phi_4724_ = _e342;
break if !((_e342 < _e343));
}
}
return -1f;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e322 = (*light);
(*light) = max(_e322, vec3<f32>(0f, 0f, 0f));
let _e324 = (*light);
let _e325 = (*light);
let _e329 = (*light);
(*light) = ((_e324 * (vec3<f32>(1f, 1f, 1f) + (_e325 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e329));
let _e332 = (*light);
return pow(_e332, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn mirrored_f(d: ptr<function, vec3<f32>>, from_: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_36: f32;
var param_37: f32;
var phi_4718_: f32;
var phi_4719_: vec3<f32>;
let _e327 = given.uKind[0i];
let _e328 = mix(vec3<f32>(0.86f, 0.84f, 0.8f), _e327, vec3<f32>(0.62f, 0.62f, 0.62f));
let _e331 = given.uOwn[3i];
if (_e331 > 0f) {
let _e334 = (*d);
let _e335 = lmKey;
let _e341 = given.uLevel;
let _e346 = (*d)[1u];
let _e350 = (*d);
let _e352 = given.uTime;
let _e354 = ((_e352 * 0.07f) + 1.45f);
let _e360 = (*d)[1u];
let _e368 = (*d);
let _e369 = lmKey;
phi_4719_ = (((((_e328 * _e328) * ((0.62f + (0.4f * smoothstep(-0.5f, 0.9f, dot(_e334, _e335)))) + (0.12f * _e341))) * mix(1f, 0.8f, smoothstep(0f, -0.8f, _e346))) * (1f - (0.9f * (smoothstep(0.12f, 0.5f, dot(_e350, vec3<f32>(sin(_e354), 0.02f, cos(_e354)))) * smoothstep(0.75f, 0.5f, abs((_e360 - 0.05f))))))) + ((vec3<f32>(1f, 0.98f, 0.94f) * smoothstep(0.8f, 0.9f, dot(_e368, _e369))) * 0.9f));
} else {
let _e376 = (*d)[0u];
let _e379 = (*d)[2u];
let _e381 = ((_e376 * 3f) + (_e379 * 2f));
let _e386 = (*d)[2u];
let _e393 = (*d)[1u];
if (_e393 < 0f) {
let _e395 = (*d)[1u];
phi_4718_ = (0.25f + (0.75f * pow((1f - clamp(-(_e395), 0f, 1f)), 3f)));
} else {
phi_4718_ = 1f;
}
let _e403 = phi_4718_;
let _e404 = (_e327 * _e327);
let _e408 = given.uKind[1i];
let _e411 = given.uKind[3i];
let _e412 = mix(_e408, _e411, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e415 = (*d)[1u];
let _e417 = (*d)[0u];
let _e418 = (*d)[1u];
let _e420 = (*d)[2u];
let _e422 = lmSun;
param_36 = abs(_e415);
param_37 = clamp(dot(vec3<f32>(_e417, abs(_e418), _e420), _e422), 0f, 1f);
let _e425 = skyAt_f((&param_36), (&param_37));
let _e426 = (*d)[1u];
phi_4719_ = ((mix(_e425, mix((_e404 * 0.14f), (_e412 * _e412), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(smoothstep(0.012f, -0.012f, (abs(_e426) - ((0.07f + (0.03f * sin(_e381))) + (0.02f * sin(((_e381 * 2.3f) + (_e386 * 4f))))))))) * _e403) + ((_e404 * 0.07f) * (1f - _e403)));
}
let _e438 = phi_4719_;
return _e438;
}
fn noise_ff(p_8: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
let _e327 = (*p_8);
let _e328 = floor(_e327);
let _e329 = (*p_8);
let _e330 = fract(_e329);
f_1 = ((_e330 * _e330) * (vec2<f32>(3f, 3f) - (_e330 * 2f)));
param_38 = _e328;
let _e335 = hash21_f((&param_38));
param_39 = (_e328 + vec2<f32>(1f, 0f));
let _e337 = hash21_f((&param_39));
let _e339 = f_1[0u];
param_40 = (_e328 + vec2<f32>(0f, 1f));
let _e342 = hash21_f((&param_40));
param_41 = (_e328 + vec2<f32>(1f, 1f));
let _e344 = hash21_f((&param_41));
let _e345 = f_1[0u];
let _e348 = f_1[1u];
return mix(mix(_e335, _e337, _e339), mix(_e342, _e344, _e345), _e348);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_409_: bool;
var phi_416_: bool;
var phi_423_: bool;
let _e323 = (*uv)[0u];
let _e324 = (_e323 < 0f);
phi_409_ = _e324;
if !(_e324) {
let _e326 = (*uv)[0u];
phi_409_ = (_e326 > 1f);
}
let _e329 = phi_409_;
phi_416_ = _e329;
if !(_e329) {
let _e332 = (*uv)[1u];
phi_416_ = (_e332 < 0f);
}
let _e335 = phi_416_;
phi_423_ = _e335;
if !(_e335) {
let _e338 = (*uv)[1u];
phi_423_ = (_e338 > 1f);
}
let _e341 = phi_423_;
if _e341 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e342 = (*uv);
let _e343 = textureSample(uMapT, uMapS, _e342);
return _e343;
}
fn open_f(d_1: ptr<function, vec3<f32>>, from_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var r_2: vec3<f32>;
var f_2: vec3<f32>;
var rip: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var phi_4717_: f32;
var phi_4716_: vec3<f32>;
let _e337 = (*d_1);
r_2 = _e337;
let _e339 = (*d_1)[1u];
let _e340 = step(_e339, 0f);
let _e342 = (*from_1)[1u];
let _e344 = (*d_1)[1u];
let _e347 = min(((-1.5f - _e342) / min(_e344, -0.001f)), 200f);
let _e348 = (*from_1);
let _e349 = (*d_1);
let _e351 = (_e348 + (_e349 * _e347));
f_2 = _e351;
let _e352 = (*d_1)[1u];
phi_4717_ = 1f;
phi_4716_ = vec3<f32>(0f, 0f, 0f);
if (_e352 < 0f) {
let _e357 = (0.16f * exp((_e347 * -0.16f)));
let _e359 = (_e351.xz * 1.7f);
let _e362 = given.uTime;
param_42 = ((_e359 * vec2<f32>(1f, 2.3f)) + vec2((_e362 * 0.21f)));
let _e366 = noise_ff((&param_42));
param_43 = (((_e359 * vec2<f32>(1.9f, 1.1f)) + vec2<f32>(31f, 31f)) - vec2((_e362 * 0.18f)));
let _e372 = noise_ff((&param_43));
param_44 = ((_e359 * 4.1f) - vec2((_e362 * 0.3f)));
let _e379 = noise_ff((&param_44));
param_45 = (((_e359 * 4.3f) + vec2<f32>(11f, 11f)) + vec2((_e362 * 0.27f)));
let _e385 = noise_ff((&param_45));
rip = (((vec2<f32>(_e366, _e372) - vec2<f32>(0.5f, 0.5f)) + (vec2<f32>(_e379, _e385) * 0.5f)) - vec2<f32>(0.25f, 0.25f));
let _e390 = (*d_1);
let _e392 = rip[0u];
let _e395 = rip[1u];
r_2 = reflect(_e390, normalize(vec3<f32>((_e392 * _e357), 1f, (_e395 * _e357))));
let _e401 = r_2[1u];
r_2[1u] = (abs(_e401) + 0.005f);
let _e404 = (*d_1)[1u];
let _e409 = (0.75f * pow((1f - clamp(-(_e404), 0f, 1f)), 3f));
let _e410 = (0.25f + _e409);
let _e412 = f_2[0u];
let _e416 = f_2[2u];
param_46 = vec2<f32>(((_e412 * 0.11111111f) + 0.5f), ((_e416 * 0.16666667f) + 0.5f));
let _e420 = piece_f((&param_46));
let _e421 = _e420.xyz;
let _e429 = given.uKind[0i];
phi_4717_ = _e410;
phi_4716_ = ((((_e421 * _e421) * 0.75f) * (1f - (_e410 * 0.6f))) + (((_e429 * _e429) * 0.07f) * (0.75f - _e409)));
}
let _e436 = phi_4717_;
let _e438 = phi_4716_;
let _e440 = r_2[1u];
let _e441 = max(_e440, 0f);
let _e442 = r_2;
let _e443 = lmSun;
let _e445 = clamp(dot(_e442, _e443), 0f, 1f);
param_47 = _e441;
param_48 = _e445;
let _e446 = skyAt_f((&param_47), (&param_48));
let _e447 = r_2;
let _e448 = _e447.xz;
let _e451 = (_e448 / vec2((_e441 + 0.16f)));
let _e453 = normalize((_e448 + vec2<f32>(0.0001f, 0.0001f)));
let _e456 = given.uTime;
param_49 = ((_e451 * 0.8f) + vec2((_e456 * 0.012f)));
let _e460 = noise_ff((&param_49));
param_50 = ((_e451 * 2.3f) + vec2<f32>(9f, 9f));
let _e464 = noise_ff((&param_50));
let _e472 = given.uKind[1i];
param_51 = ((_e453 * 3.1f) + vec2<f32>(7f, 7f));
let _e482 = noise_ff((&param_51));
param_52 = (_e453 * 17f);
let _e486 = noise_ff((&param_52));
let _e489 = (0.008f * _e340);
let _e493 = given.uKind[0i];
let _e498 = given.uKind[3i];
let _e499 = mix(_e472, _e498, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e503 = r_2[1u];
return (_e438 + (mix((_e446 + ((mix((_e472 * _e472), vec3<f32>(0.8f, 0.8f, 0.8f), vec3<f32>(0.2f, 0.2f, 0.2f)) * (smoothstep(0.5f, 0.8f, ((_e460 * 0.65f) + (0.35f * _e464))) * smoothstep(0.02f, 0.2f, _e441))) * (0.16f + (0.35f * _e445)))), mix(((_e493 * _e493) * 0.14f), (_e499 * _e499), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(smoothstep((0.004f + _e489), (-0.004f - _e489), (_e503 - ((0.032f + (0.077f * _e482)) + (0.018f * _e486)))))) * mix(1f, (_e436 * 0.92f), _e340)));
}
fn studio_f(d_2: ptr<function, vec3<f32>>, from_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var f_3: vec3<f32>;
var m: vec4<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var phi_4715_: f32;
var phi_4711_: i32;
var phi_4712_: f32;
var local_25: f32;
let _e329 = given.uKind[0i];
let _e330 = mix(vec3<f32>(0.86f, 0.84f, 0.8f), _e329, vec3<f32>(0.62f, 0.62f, 0.62f));
let _e331 = (_e330 * _e330);
let _e332 = (*d_2);
let _e333 = lmKey;
let _e339 = given.uLevel;
let _e344 = given.uKind[1i];
let _e349 = (*d_2)[1u];
let _e353 = (mix(_e331, (_e331 * mix(vec3<f32>(1f, 1f, 1f), (_e344 + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3<f32>(0.5f, 0.5f, 0.5f))), vec3(smoothstep(-0.1f, 0.8f, _e349))) * ((0.62f + (0.4f * smoothstep(-0.5f, 0.9f, dot(_e332, _e333)))) + (0.12f * _e339)));
let _e354 = (*d_2)[1u];
if (_e354 > -0.02f) {
return _e353;
}
let _e357 = (*from_2)[1u];
let _e359 = (*d_2)[1u];
let _e361 = (*from_2);
let _e362 = (*d_2);
let _e364 = (_e361 + (_e362 * ((-1.5f - _e357) / _e359)));
f_3 = _e364;
let _e365 = _e364.xz;
let _e366 = length(_e365);
phi_4715_ = 1f;
phi_4711_ = 0i;
loop {
let _e369 = phi_4715_;
let _e371 = phi_4711_;
let _e374 = gC[_e371][1u];
let _e376 = max((_e374 + 1.5f), 0.05f);
let _e378 = gR[_e371];
let _e381 = given.uOwn[0i];
if (_e381 > 0f) {
phi_4712_ = _e381;
} else {
phi_4712_ = (_e381 * 1.15f);
}
let _e385 = phi_4712_;
let _e392 = ((_e378 / exp2((vec3<f32>(0.42f, -0.85f, 0.42f) * _e385)).x) * (1f + (0.16f * _e376)));
let _e394 = gC[_e371];
let _e397 = lmKey;
let _e400 = lmKey[1u];
let _e406 = ((_e365 - _e394.xz) + (((_e397.xz / vec2(max(_e400, 0.3f))) * _e376) * 0.8f));
let _e419 = (_e369 * (1f - ((0.62f / (1f + ((0.35f * _e376) * _e376))) * exp(((-(dot(_e406, _e406)) / (_e392 * _e392)) * 1.1f)))));
local_25 = _e419;
continue;
continuing {
let _e420 = (_e371 + 1i);
phi_4715_ = _e419;
phi_4711_ = _e420;
break if !((_e420 < 5i));
}
}
let _e424 = f_3[0u];
let _e428 = f_3[2u];
param_53 = vec2<f32>(((_e424 * 0.14285715f) + 0.5f), ((_e428 * 0.2f) + 0.5f));
let _e432 = piece_f((&param_53));
m = _e432;
let _e433 = f_3[0u];
let _e436 = f_3[2u];
let _e441 = m[3u];
m[3u] = (_e441 * (smoothstep(3.5f, 2.6f, abs(_e433)) * smoothstep(2.5f, 1.7f, abs(_e436))));
let _e443 = m;
let _e446 = m[0u];
let _e448 = m[1u];
let _e450 = m[2u];
let _e456 = ((_e443.xyz / vec3(max(max(_e446, max(_e448, _e450)), 0.03f))) * 0.8f);
let _e461 = m[3u];
param_54 = (_e365 * 40f);
let _e468 = noise_ff((&param_54));
let _e473 = local_25;
let _e475 = lmKey;
return mix((((((_e331 * 1.12f) * mix(vec3<f32>(1f, 1f, 1f), (((_e456 * _e456) * 1.2f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.62f * smoothstep(0.02f, 0.8f, _e461))))) * (0.96f + (0.06f * _e468))) * _e473) * (0.72f + (0.4f * smoothstep(-1f, 1f, (dot(_e365, normalize(_e475.xz)) / (1.2f + _e366)))))), _e353, vec3(smoothstep(2.5f, 7.5f, _e366)));
}
fn beyond_f(was_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, ro_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: i32;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var phi_4735_: vec3<f32>;
var phi_3070_: bool;
var phi_4736_: vec3<f32>;
var phi_3221_: bool;
var phi_3241_: bool;
var phi_4741_: vec3<f32>;
var phi_4740_: vec3<f32>;
var phi_4739_: vec3<f32>;
var phi_4742_: vec3<f32>;
let _e339 = (*was_1);
let _e342 = given.uOwn[3i];
phi_4742_ = _e339;
if (_e342 != 0f) {
if (_e342 > 0f) {
let _e345 = (*rd_2);
param_55 = _e345;
let _e346 = (*ro_1);
param_56 = _e346;
let _e347 = studio_f((&param_55), (&param_56));
phi_4735_ = _e347;
} else {
let _e348 = (*rd_2);
param_57 = _e348;
let _e349 = (*ro_1);
param_58 = _e349;
let _e350 = open_f((&param_57), (&param_58));
phi_4735_ = _e350;
}
let _e352 = phi_4735_;
let _e353 = (_e342 < 0f);
phi_3070_ = _e353;
if _e353 {
let _e355 = (*rd_2)[1u];
phi_3070_ = (_e355 < -0.03f);
}
let _e358 = phi_3070_;
phi_4739_ = _e352;
if _e358 {
let _e360 = (*ro_1)[1u];
let _e363 = (*rd_2)[1u];
let _e365 = (*ro_1);
let _e366 = (*rd_2);
let _e368 = (_e365 + (_e366 * ((-1.5f - _e360) / _e363)));
let _e370 = (*rd_2)[0u];
let _e371 = (*rd_2)[1u];
let _e374 = (*rd_2)[2u];
let _e376 = _e368.xz;
let _e379 = given.uTime;
param_59 = ((_e376 * vec2<f32>(3f, 5f)) + vec2((_e379 * 0.3f)));
let _e383 = noise_ff((&param_59));
param_60 = ((_e376 * vec2<f32>(4f, 3f)) - vec2((_e379 * 0.26f)));
let _e389 = noise_ff((&param_60));
let _e394 = normalize((vec3<f32>(_e370, -(_e371), _e374) + (vec3<f32>((_e383 - 0.5f), 0f, (_e389 - 0.5f)) * 0.035f)));
let _e395 = dot(_e368, _e394);
let _e399 = (((_e395 * _e395) - dot(_e368, _e368)) + 4.84f);
phi_4740_ = _e352;
if (_e399 > 0f) {
let _e401 = -(_e395);
let _e402 = sqrt(_e399);
param_61 = _e368;
param_62 = _e394;
param_63 = max((_e401 - _e402), 0f);
param_64 = 18i;
param_65 = (_e401 + _e402);
let _e406 = march_f((&param_61), (&param_62), (&param_63), (&param_64), (&param_65));
phi_4741_ = _e352;
if (_e406 > 0f) {
let _e409 = (_e368 + (_e394 * _e406));
param_66 = _e409;
let _e410 = facing_f((&param_66), (&param_67));
let _e411 = param_67;
let _e414 = given.uOwn[4i];
if (_e414 > 0f) {
let _e417 = lmKey;
phi_4736_ = ((_e411 * _e411) * (0.25f + (0.5f * clamp(dot(_e410, _e417), 0f, 1f))));
} else {
param_68 = reflect(_e394, _e410);
param_69 = _e409;
let _e424 = mirrored_f((&param_68), (&param_69));
phi_4736_ = (_e424 * mix(vec3<f32>(0.9f, 0.9f, 0.9f), _e411, vec3<f32>(0.5f, 0.5f, 0.5f)));
}
let _e428 = phi_4736_;
let _e430 = given.uVar;
let _e431 = (_e430 > 0.5f);
phi_3221_ = _e431;
if _e431 {
phi_3221_ = (_e414 <= 0f);
}
let _e434 = phi_3221_;
let _e437 = (*rd_2)[1u];
phi_3241_ = _e431;
if _e431 {
phi_3241_ = (_e414 <= 0f);
}
let _e447 = phi_3241_;
phi_4741_ = mix(_e352, (_e428 * select(1f, 0.75f, _e434)), vec3(((0.62f * (0.35f + (0.65f * pow((1f - clamp(-(_e437), 0f, 1f)), 2f)))) * select(1f, 0.45f, _e447))));
}
let _e453 = phi_4741_;
phi_4740_ = _e453;
}
let _e455 = phi_4740_;
phi_4739_ = _e455;
}
let _e457 = phi_4739_;
let _e458 = (*was_1);
phi_4742_ = mix(_e458, _e457, vec3(abs(_e342)));
}
let _e463 = phi_4742_;
return _e463;
}
fn room_f(d_3: ptr<function, vec3<f32>>, from_3: ptr<function, vec3<f32>>, air: ptr<function, f32>) -> vec3<f32> {
var lv: array<f32, 5>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: f32;
var f_4: vec3<f32>;
var param_74: vec2<f32>;
var g: vec2<f32>;
var param_75: vec3<f32>;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: f32;
var phi_4721_: vec3<f32>;
var phi_4722_: vec3<f32>;
var phi_4723_: vec3<f32>;
let _e339 = given.uDrone;
let _e341 = given.uPad;
let _e343 = given.uTexture;
let _e345 = given.uPhrase;
let _e347 = given.uHits;
lv = array<f32, 5>(_e339, _e341, _e343, _e345, _e347);
let _e350 = (*d_3)[0u];
let _e352 = (*d_3)[2u];
let _e355 = given.uTime;
let _e357 = (atan2(_e350, _e352) - (_e355 * 0.03f));
let _e359 = (_e357 * 0.7957747f);
let _e361 = floor((_e359 + 0.5f));
let _e363 = abs((_e359 - _e361));
let _e365 = (_e363 * 1.2566371f);
let _e370 = i32((_e361 - (floor((_e361 / 5f)) * 5f)));
let _e376 = (0.15f + (0.07f * (_e361 - (floor((_e361 / 2f)) * 2f))));
let _e380 = (*d_3)[1u];
let _e388 = (smoothstep(_e376, (_e376 * 0.85f), _e365) * smoothstep(0.7f, 0.64f, abs(((_e380 - 0.12f) - (0.05f * sin((_e361 * 3f)))))));
let _e391 = given.uKind[_e370];
param_70 = _e391;
param_71 = 1.9f;
let _e392 = rich_f((&param_70), (&param_71));
let _e395 = lv[_e370];
param_72 = _e391;
param_73 = 1.2f;
let _e403 = rich_f((&param_72), (&param_73));
let _e409 = (*d_3)[1u];
let _e414 = lv[_e370];
let _e420 = given.uTone;
let _e422 = mix(vec3<f32>(0.7f, 0.85f, 1f), vec3<f32>(1f, 0.9f, 0.75f), vec3(_e420));
let _e423 = (*d_3)[1u];
let _e427 = given.uLevel;
let _e432 = (*d_3)[1u];
let _e434 = abs((_e432 + 0.2f));
let _e442 = (*air);
let _e445 = (*d_3)[1u];
let _e450 = (*air);
let _e452 = (((((((_e392 * _e388) * (0.22f + (3.4f * _e395))) * (0.55f + (0.45f * smoothstep(_e376, 0f, _e365)))) + (((_e403 * smoothstep(0.014f, 0.006f, abs(((_e365 - _e376) - 0.1f)))) * step(abs((_e409 - 0.1f)), 0.8f)) * (0.15f + (1.2f * _e414)))) + ((_e422 * smoothstep(0.72f, 0.84f, _e423)) * (0.4f + (1.6f * _e427)))) + (((_e422 * exp((_e434 * -9f))) * (0.05f + (0.25f * _e427))) * _e442)) + (((vec3<f32>(0.05f, 0.07f, 0.11f) * smoothstep(-0.2f, 0.9f, _e445)) * (0.5f + _e427)) * _e450));
let _e453 = (*d_3)[1u];
phi_4721_ = _e452;
if (_e453 < -0.22f) {
let _e455 = (*from_3);
let _e456 = (*d_3);
let _e458 = (*from_3)[1u];
let _e460 = (*d_3)[1u];
f_4 = (_e455 + (_e456 * ((-1.5f - _e458) / _e460)));
let _e465 = f_4[0u];
let _e469 = f_4[2u];
param_74 = vec2<f32>(((_e465 * 0.11111111f) + 0.5f), ((_e469 * 0.16666667f) + 0.5f));
let _e473 = piece_f((&param_74));
let _e474 = f_4[0u];
let _e475 = f_4[2u];
g = abs((fract((vec2<f32>(_e474, _e475) * 2f)) - vec2<f32>(0.5f, 0.5f)));
param_75 = _e473.xyz;
param_76 = 1.8f;
let _e482 = rich_f((&param_75), (&param_76));
let _e484 = g[0u];
let _e486 = g[1u];
phi_4721_ = (_e452 + ((_e482 * (0.5f + (1.2f * smoothstep(0.38f, 0.5f, max(_e484, _e486))))) * 1.3f));
}
let _e495 = phi_4721_;
let _e498 = given.uOwn[3i];
phi_4723_ = _e495;
if (_e498 != 0f) {
let _e500 = (*d_3);
param_77 = _e500;
let _e501 = (*from_3);
param_78 = _e501;
let _e502 = mirrored_f((&param_77), (&param_78));
if (_e498 > 0f) {
let _e507 = lv[_e370];
phi_4722_ = mix(_e502, (_e502 * mix(vec3<f32>(1f, 1f, 1f), (_e391 * _e391), vec3<f32>(0.9f, 0.9f, 0.9f))), vec3((_e388 * (0.35f + (0.65f * _e507)))));
} else {
param_79 = _e391;
param_80 = 1.3f;
let _e513 = rich_f((&param_79), (&param_80));
let _e515 = lv[_e370];
let _e518 = (*d_3)[1u];
phi_4722_ = (_e502 + ((((_e513 * _e388) * _e515) * 0.55f) * smoothstep(-0.05f, 0.2f, _e518)));
}
let _e523 = phi_4722_;
phi_4723_ = mix(_e495, _e523, vec3(abs(_e498)));
}
let _e528 = phi_4723_;
return _e528;
}
fn place_f() {
var lv_1: array<f32, 5>;
var phi_4672_: i32;
var phi_623_: bool;
var phi_631_: bool;
var phi_639_: bool;
var phi_647_: bool;
let _e323 = given.uDrone;
let _e325 = given.uPad;
let _e327 = given.uTexture;
let _e329 = given.uPhrase;
let _e331 = given.uHits;
lv_1 = array<f32, 5>(_e323, _e325, _e327, _e329, _e331);
let _e334 = given.uTime;
let _e337 = given.uTravel;
let _e339 = ((_e334 * 0.16f) + (_e337 * 0.05f));
let _e341 = given.uCue;
let _e343 = (1f + (0.3f * _e341));
phi_4672_ = 0i;
loop {
let _e345 = phi_4672_;
let _e346 = f32(_e345);
let _e351 = ((_e339 * (0.7f + (0.23f * _e346))) + (_e346 * 2.4f));
let _e356 = ((_e339 * (0.5f + (0.17f * _e346))) + (_e346 * 1.7f));
let _e363 = sin(_e356);
let _e365 = sin(_e351);
let _e366 = cos(_e356);
let _e373 = given.uVar;
gC[_e345] = ((vec3<f32>((cos(_e351) * (0.75f + (0.2f * sin((_e356 * 1.3f))))), (_e363 * 0.55f), (_e365 * (0.7f + (0.2f * _e366)))) * _e343) * mix(1f, 1.1f, _e373));
let _e378 = lv_1[_e345];
gR[_e345] = ((0.27f + (0.47f * sqrt(_e378))) * mix(1f, 1.12f, _e373));
let _e387 = given.uOwn[0i];
let _e388 = (_e387 != 0f);
phi_623_ = _e388;
if !(_e388) {
let _e392 = given.uOwn[1i];
phi_623_ = (_e392 != 0f);
}
let _e395 = phi_623_;
phi_631_ = _e395;
if !(_e395) {
let _e399 = given.uOwn[2i];
phi_631_ = (_e399 != 0f);
}
let _e402 = phi_631_;
phi_639_ = _e402;
if !(_e402) {
let _e406 = given.uOwn[5i];
phi_639_ = (_e406 != 0f);
}
let _e409 = phi_639_;
phi_647_ = _e409;
if !(_e409) {
let _e413 = given.uOwn[7i];
phi_647_ = (_e413 > 0f);
}
let _e416 = phi_647_;
if _e416 {
let _e421 = ((_e334 * (0.07f + (0.013f * _e346))) + (_e346 * 1.9f));
let _e425 = ((_e421 * 0.7f) + _e346);
lmTurn[_e345] = vec4<f32>(cos(_e421), sin(_e421), cos(_e425), sin(_e425));
let _e432 = given.uOwn[1i];
if (_e432 > 0f) {
let _e434 = gC[_e345];
gC[_e345] = mix(_e434, (vec3<f32>((0.16f * _e363), (-1.28f + (0.66f * _e346)), (0.16f * _e366)) * vec3<f32>(1f, (0.9f + (0.1f * _e343)), 1f)), vec3(_e432));
}
if (_e432 < 0f) {
let _e450 = ((_e339 * 0.5f) + (_e346 * 1.2566371f));
let _e451 = gC[_e345];
gC[_e345] = mix(_e451, vec3<f32>(((1.25f * cos(_e450)) * _e343), (0.06f * _e365), ((1.25f * sin(_e450)) * _e343)), vec3(-(_e432)));
}
let _e468 = gC[_e345][1u];
gC[_e345][1u] = (_e468 * (1f - (0.45f * max(_e387, 0f))));
let _e472 = given.uOwn[2i];
let _e476 = gR[_e345];
gR[_e345] = (_e476 * (1f - (0.5f * max(_e472, 0f))));
let _e478 = gR[_e345];
let _e479 = gR[_e345];
gR[_e345] = mix(_e478, (0.3f + (_e479 * 0.78f)), max(-(_e472), 0f));
let _e492 = gR[_e345];
gR[_e345] = (_e492 * ((1f - (0.12f * max(_e432, 0f))) - (0.27f * max(-(_e432), 0f))));
}
continue;
continuing {
let _e494 = (_e345 + 1i);
phi_4672_ = _e494;
break if !((_e494 < 5i));
}
}
let _e499 = given.uOwn[5i];
let _e503 = gR[0i];
let _e505 = gR[1i];
let _e508 = gR[2i];
let _e510 = gR[3i];
let _e514 = gR[4i];
lmBig = (((0.55f * abs(_e499)) * max(max(max(_e503, _e505), max(_e508, _e510)), _e514)) + 0.02f);
let _e519 = gC[4i];
let _e520 = gC[4i];
let _e523 = gR[4i];
gShake = (_e519 + (normalize((_e520 + vec3<f32>(0.01f, 0.01f, 0.01f))) * _e523));
return;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var ta: vec3<f32>;
var back: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: i32;
var param_92: f32;
var param_93: vec3<f32>;
var pos_1: vec3<f32>;
var param_94: vec3<f32>;
var pb: vec3<f32>;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: i32;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: f32;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var param_119: vec3<f32>;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: vec3<f32>;
var phi_4744_: f32;
var phi_4743_: vec3<f32>;
var phi_4748_: f32;
var phi_4746_: vec3<f32>;
var phi_3473_: bool;
var phi_3480_: bool;
var phi_3487_: bool;
var phi_3494_: bool;
var phi_4754_: i32;
var phi_4756_: vec3<f32>;
var phi_4755_: vec3<f32>;
var phi_3624_: bool;
var phi_4826_: vec3<f32>;
var phi_4792_: vec3<f32>;
var phi_4782_: vec3<f32>;
var phi_4824_: vec3<f32>;
var phi_4814_: f32;
var phi_4790_: vec3<f32>;
var phi_4780_: vec3<f32>;
var phi_3666_: bool;
var phi_4762_: vec3<f32>;
var phi_4773_: i32;
var phi_4767_: f32;
var phi_4775_: f32;
var phi_4777_: vec3<f32>;
var phi_4776_: vec3<f32>;
var phi_4880_: vec3<f32>;
var phi_4872_: f32;
var phi_4860_: vec3<f32>;
var phi_4805_: vec3<f32>;
var phi_4798_: vec3<f32>;
var phi_4832_: vec3<f32>;
var phi_4811_: vec3<f32>;
var phi_4839_: vec3<f32>;
var phi_4838_: vec3<f32>;
var phi_4851_: vec3<f32>;
var phi_4885_: vec3<f32>;
var phi_4886_: vec3<f32>;
place_f();
let _e381 = given.uTime;
let _e382 = (_e381 * 0.07f);
let _e383 = (_e382 + 0.6f);
let _e384 = sin(_e383);
let _e386 = (_e381 * 0.05f);
let _e390 = cos(_e383);
let _e392 = vec3<f32>((_e384 * 3.6f), (0.5f + (0.3f * sin(_e386))), (_e390 * 3.6f));
ta = vec3<f32>(0f, 0f, 0f);
let _e395 = given.uOwn[6i];
phi_4744_ = 1.15f;
phi_4743_ = _e392;
if (_e395 > 0f) {
ta[1u] = (0.16f * _e395);
phi_4744_ = (1.15f + (0.1f * _e395));
phi_4743_ = mix(_e392, vec3<f32>((_e384 * 2.9f), -1.02f, (_e390 * 2.9f)), vec3(_e395));
}
let _e407 = phi_4744_;
let _e409 = phi_4743_;
phi_4748_ = _e407;
phi_4746_ = _e409;
if (_e395 < 0f) {
phi_4748_ = (_e407 + (_e395 * -0.25f));
phi_4746_ = mix(_e409, vec3<f32>((_e384 * 0.05f), 3.9f, (_e390 * 0.05f)), vec3(sin((_e395 * -1.5707964f))));
}
let _e422 = phi_4748_;
let _e424 = phi_4746_;
let _e425 = (_e382 + 1f);
lmSun = normalize(vec3<f32>(-(sin(_e425)), 0.1f, -(cos(_e425))));
let _e432 = (_e382 + -0.54999995f);
lmKey = normalize(vec3<f32>(sin(_e432), 1f, cos(_e432)));
let _e439 = given.uOwn[3i];
if (_e439 < 0f) {
let _e441 = lmKey;
let _e442 = (_e382 + -1.3f);
lmKey = normalize(mix(_e441, vec3<f32>(sin(_e442), 0.55f, cos(_e442)), vec3(-(_e439))));
}
let _e450 = ta;
let _e452 = normalize((_e450 - _e424));
let _e454 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e452));
let _e458 = (*p_9)[0u];
let _e462 = (*p_9)[1u];
let _e465 = normalize((((_e452 * _e422) + (_e454 * _e458)) + (cross(_e452, _e454) * _e462)));
let _e466 = dot(_e424, _e465);
let _e470 = (((_e466 * _e466) - dot(_e424, _e424)) + 4.84f);
param_81 = _e465;
param_82 = _e424;
param_83 = 0f;
let _e471 = room_f((&param_81), (&param_82), (&param_83));
back = _e471;
let _e473 = back[0u];
let _e475 = back[1u];
let _e477 = back[2u];
let _e487 = ((_e471 * (0.05f / (1f + (0.6f * max(_e473, max(_e475, _e477)))))) * (1f + max(-(_e395), 0f)));
back = _e487;
param_84 = _e487;
param_85 = _e465;
param_86 = _e424;
let _e488 = beyond_f((&param_84), (&param_85), (&param_86));
if (_e470 < 0f) {
param_87 = _e488;
let _e490 = screenOf_f((&param_87));
return _e490;
}
let _e491 = -(_e466);
let _e492 = sqrt(_e470);
let _e497 = given.uOwn[0i];
let _e498 = (_e497 != 0f);
phi_3473_ = _e498;
if !(_e498) {
let _e502 = given.uOwn[1i];
phi_3473_ = (_e502 != 0f);
}
let _e505 = phi_3473_;
phi_3480_ = _e505;
if !(_e505) {
let _e509 = given.uOwn[2i];
phi_3480_ = (_e509 != 0f);
}
let _e512 = phi_3480_;
phi_3487_ = _e512;
if !(_e512) {
let _e516 = given.uOwn[5i];
phi_3487_ = (_e516 != 0f);
}
let _e519 = phi_3487_;
phi_3494_ = _e519;
if !(_e519) {
let _e523 = given.uOwn[7i];
phi_3494_ = (_e523 > 0f);
}
let _e526 = phi_3494_;
if _e526 {
let _e529 = given.uOwn[2i];
phi_4754_ = select(40i, 72i, (_e529 > 0.3f));
} else {
phi_4754_ = 28i;
}
let _e533 = phi_4754_;
param_88 = _e424;
param_89 = _e465;
param_90 = max((_e491 - _e492), 0f);
param_91 = _e533;
param_92 = (_e491 + _e492);
let _e535 = march_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
let _e537 = given.uVar;
let _e538 = (_e537 > 0.5f);
if (_e535 < 0f) {
param_93 = _e488;
let _e540 = screenOf_f((&param_93));
return _e540;
}
let _e542 = (_e424 + (_e465 * _e535));
pos_1 = _e542;
param_94 = _e542;
let _e543 = normalAt_f((&param_94));
let _e546 = given.uOwn[7i];
phi_4755_ = _e543;
if (_e546 < 0f) {
let _e548 = (_e543 * 1.7f);
let _e558 = normalize(mix(_e543, normalize(((floor((_e548 + vec3<f32>(0.5f, 0.5f, 0.5f))) + (_e548 * 0.05f)) + vec3<f32>(0.013f, 0.021f, 0.017f))), vec3(-(_e546))));
let _e559 = dot(_e558, _e465);
phi_4756_ = _e558;
if (_e559 > -0.02f) {
phi_4756_ = normalize((_e558 - (_e465 * (_e559 + 0.03f))));
}
let _e566 = phi_4756_;
phi_4755_ = _e566;
}
let _e568 = phi_4755_;
let _e569 = -(_e465);
let _e571 = clamp(dot(_e568, _e569), 0f, 1f);
let _e572 = (1f - _e571);
let _e573 = pow(_e572, 4f);
let _e574 = reflect(_e465, _e568);
pb = _e542;
let _e576 = !(_e538);
phi_3624_ = _e576;
if _e576 {
let _e579 = given.uOwn[4i];
phi_3624_ = (_e579 < 1f);
}
let _e582 = phi_3624_;
phi_4824_ = vec3<f32>(0f, 0f, 0f);
phi_4814_ = -1f;
phi_4790_ = _e542;
phi_4780_ = _e574;
if _e582 {
let _e584 = (_e542 + (_e568 * 0.02f));
param_95 = _e584;
param_96 = _e574;
param_97 = 0.02f;
param_98 = 10i;
param_99 = 3f;
let _e585 = march_f((&param_95), (&param_96), (&param_97), (&param_98), (&param_99));
phi_4826_ = vec3<f32>(0f, 0f, 0f);
phi_4792_ = _e542;
phi_4782_ = _e574;
if (_e585 > 0f) {
let _e588 = (_e584 + (_e574 * _e585));
param_100 = _e588;
let _e589 = facing_f((&param_100), (&param_101));
let _e590 = param_101;
phi_4826_ = _e590;
phi_4792_ = _e588;
phi_4782_ = reflect(_e574, _e589);
}
let _e593 = phi_4826_;
let _e595 = phi_4792_;
let _e597 = phi_4782_;
phi_4824_ = _e593;
phi_4814_ = _e585;
phi_4790_ = _e595;
phi_4780_ = _e597;
}
let _e599 = phi_4824_;
let _e601 = phi_4814_;
let _e603 = phi_4790_;
let _e605 = phi_4780_;
phi_3666_ = _e538;
if _e576 {
let _e608 = given.uOwn[4i];
phi_3666_ = (_e608 < 0f);
}
let _e611 = phi_3666_;
phi_4880_ = _e465;
phi_4872_ = 0.06f;
phi_4860_ = vec3<f32>(0f, 0f, 0f);
phi_4805_ = vec3<f32>(0f, 0f, 0f);
phi_4798_ = -(_e568);
if _e611 {
phi_4762_ = _e465;
if _e576 {
phi_4762_ = refract(_e465, _e568, 0.74f);
}
let _e614 = phi_4762_;
phi_4773_ = 0i;
phi_4767_ = 0.06f;
loop {
let _e616 = phi_4773_;
let _e618 = phi_4767_;
param_102 = (_e542 + (_e614 * _e618));
let _e621 = map_f((&param_102));
let _e622 = -(_e621);
if ((_e622 < 0.006f) || (_e618 > 4.5f)) {
phi_4775_ = _e618;
break;
}
let _e626 = (_e618 + _e622);
continue;
continuing {
let _e627 = (_e616 + 1i);
phi_4773_ = _e627;
phi_4767_ = _e626;
phi_4775_ = _e626;
break if !((_e627 < 10i));
}
}
let _e631 = phi_4775_;
let _e633 = (_e542 + (_e614 * _e631));
pb = _e633;
param_103 = _e633;
let _e634 = facing_f((&param_103), (&param_104));
let _e635 = param_104;
let _e636 = -(_e634);
let _e640 = given.uOwn[4i];
phi_4776_ = reflect(_e465, _e636);
if (_e640 < 0f) {
let _e643 = refract(_e614, _e636, select(1.3f, 1.1f, _e538));
phi_4777_ = _e643;
if (dot(_e643, _e643) < 0.01f) {
phi_4777_ = reflect(_e614, _e636);
}
let _e648 = phi_4777_;
phi_4776_ = _e648;
}
let _e650 = phi_4776_;
param_105 = _e650;
let _e651 = pb;
param_106 = _e651;
param_107 = 1f;
let _e652 = room_f((&param_105), (&param_106), (&param_107));
phi_4880_ = _e614;
phi_4872_ = _e631;
phi_4860_ = _e635;
phi_4805_ = _e652;
phi_4798_ = _e636;
}
let _e654 = phi_4880_;
let _e656 = phi_4872_;
let _e658 = phi_4860_;
let _e660 = phi_4805_;
let _e662 = phi_4798_;
param_108 = _e605;
param_109 = _e603;
param_110 = 1f;
let _e663 = room_f((&param_108), (&param_109), (&param_110));
if _e576 {
param_111 = _e542;
let _e664 = tintAt_f((&param_111));
let _e665 = mix(vec3<f32>(0.92f, 0.92f, 0.92f), _e664, vec3<f32>(0.42f, 0.42f, 0.42f));
phi_4832_ = _e663;
if (_e601 > 0f) {
phi_4832_ = (((_e663 * mix(vec3<f32>(0.92f, 0.92f, 0.92f), _e599, vec3<f32>(0.42f, 0.42f, 0.42f))) * 0.75f) + vec3<f32>(0.01f, 0.01f, 0.01f));
}
let _e672 = phi_4832_;
phi_4838_ = (((_e672 * _e665) * (0.82f + (0.18f * _e573))) + ((_e665 * 0.012f) + ((vec3<f32>(0.6f, 0.8f, 1f) * _e573) * 0.05f)));
} else {
let _e684 = vec3<f32>(0f, (_e381 * 0.12f), _e386);
param_112 = ((_e542 * 2.2f) + _e684);
let _e686 = noise_f((&param_112));
param_113 = ((_e542 * 5f) - vec3((_e381 * 0.1f)));
let _e691 = noise_f((&param_113));
let _e695 = pos_1[1u];
let _e702 = given.uTone;
let _e703 = (0.3f * _e702);
let _e710 = given.uHits;
let _e712 = gShake;
param_114 = ((180f + (560f * clamp(((((0.42f - (0.3f * _e695)) + (0.42f * ((_e686 + (0.5f * _e691)) - 0.75f))) + _e703) - 0.15f), 0f, 1f))) + ((120f * _e710) * sin((length((_e542 - _e712)) * 9f))));
param_115 = _e571;
let _e719 = film_f((&param_114), (&param_115));
let _e725 = given.uLevel;
let _e737 = clamp(dot(_e662, _e569), 0f, 1f);
let _e739 = pb[1u];
let _e742 = pb;
param_116 = ((_e742 * 2.2f) + _e684);
let _e745 = noise_f((&param_116));
param_117 = (180f + (560f * clamp(((((0.42f - (0.3f * _e739)) + (0.42f * (_e745 - 0.5f))) + _e703) - 0.15f), 0f, 1f)));
param_118 = _e737;
let _e754 = film_f((&param_117), (&param_118));
let _e755 = (1f - _e737);
let _e768 = (((((_e719 * (0.05f + (0.95f * pow(_e572, 1.6f)))) * (0.5f + (1.2f * _e725))) + ((_e663 * (0.05f + (0.6f * _e573))) * (vec3<f32>(0.6f, 0.6f, 0.6f) + (_e719 * 0.4f)))) + ((_e754 * (0.03f + (0.6f * pow(_e755, 1.6f)))) * (0.4f + (0.9f * _e725)))) + (_e660 * (0.03f + (0.35f * pow(_e755, 4f)))));
phi_4839_ = _e768;
if (_e439 != 0f) {
let _e775 = ((_e488 * abs(_e439)) * (0.9f - (0.75f * pow(_e572, 2.5f))));
phi_4811_ = _e775;
if (_e439 > 0f) {
phi_4811_ = (_e775 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e719 * 1.3f)), vec3((0.4f + (0.5f * pow(_e572, 1.5f))))));
}
let _e786 = phi_4811_;
phi_4839_ = ((_e768 * (1f - (0.45f * max(_e439, 0f)))) + _e786);
}
let _e793 = phi_4839_;
phi_4838_ = _e793;
}
let _e795 = phi_4838_;
let _e798 = given.uOwn[4i];
phi_4886_ = _e795;
if (_e798 != 0f) {
if (_e601 > 0f) {
phi_4851_ = (_e663 * 0.7f);
} else {
phi_4851_ = _e663;
}
let _e803 = phi_4851_;
param_119 = _e795;
param_120 = _e542;
param_121 = _e465;
param_122 = _e568;
param_123 = _e571;
param_124 = _e803;
param_125 = _e660;
param_126 = _e658;
param_127 = _e656;
param_128 = _e654;
let _e804 = stuffAt_f((&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
phi_4885_ = _e804;
if _e538 {
let _e806 = pos_1[1u];
param_129 = ((_e542 * 1.6f) + vec3<f32>(0f, (_e381 * 0.08f), 0f));
let _e813 = noise_f((&param_129));
let _e819 = (200f + (520f * clamp(((0.5f - (0.25f * _e806)) + (0.5f * (_e813 - 0.5f))), 0f, 1f)));
param_130 = _e819;
param_131 = _e571;
let _e820 = film_f((&param_130), (&param_131));
param_132 = _e819;
param_133 = _e571;
let _e824 = film_f((&param_132), (&param_133));
let _e829 = given.uLevel;
phi_4885_ = mix(_e804, ((_e804 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e820 * 1.2f))) + (((_e824 * 0.1f) * pow(_e572, 1.5f)) * (0.5f + _e829))), vec3(abs(_e798)));
}
let _e837 = phi_4885_;
phi_4886_ = _e837;
}
let _e839 = phi_4886_;
param_134 = _e839;
let _e840 = screenOf_f((&param_134));
return _e840;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e322 = (*a_1);
let _e323 = cos(_e322);
let _e324 = (*a_1);
let _e325 = sin(_e324);
return mat2x2<f32>(vec2<f32>(_e323, -(_e325)), vec2<f32>(_e325, _e323));
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_135: f32;
var phi_4887_: f32;
let _e325 = given.uStand[0u];
param_135 = _e325;
let _e326 = rot_f((&param_135));
let _e327 = (*p_10);
(*p_10) = (_e326 * _e327);
let _e331 = given.uBend[0u];
if (_e331 > 1.5f) {
let _e333 = (6.2831855f / _e331);
let _e334 = (*p_10);
let _e335 = length(_e334);
if (_e335 > 0.00001f) {
let _e338 = (*p_10)[1u];
let _e340 = (*p_10)[0u];
phi_4887_ = atan2(_e338, _e340);
} else {
phi_4887_ = 0f;
}
let _e343 = phi_4887_;
let _e350 = abs(((_e343 - (floor((_e343 / _e333)) * _e333)) - (3.1415927f / _e331)));
(*p_10) = (vec2<f32>(cos(_e350), sin(_e350)) * _e335);
}
let _e357 = given.uBend[1u];
let _e359 = (*p_10);
let _e360 = (*p_10);
let _e365 = (*p_10);
(*p_10) = (_e365 * max(0.2f, (1f + ((0.55f * _e357) * dot(_e359, _e360)))));
let _e369 = given.uBend[2u];
let _e372 = (*p_10)[1u];
let _e375 = given.uTime;
let _e379 = (*p_10)[1u];
let _e387 = (*p_10)[0u];
let _e392 = (*p_10)[0u];
let _e401 = (*p_10);
(*p_10) = (_e401 + (vec2<f32>((sin(((_e372 * 9f) + (_e375 * 0.53f))) + (0.6f * sin(((_e379 * 21f) - (_e375 * 0.71f))))), (sin(((_e387 * 8f) - (_e375 * 0.47f))) + (0.6f * sin(((_e392 * 19f) + (_e375 * 0.67f)))))) * (0.02f * _e369)));
let _e403 = (*p_10);
let _e406 = given.uStand[3u];
let _e410 = given.uStand;
return ((_e403 / vec2(_e406)) + _e410.yz);
}
fn main_1() {
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec3<f32>;
var param_139: vec2<f32>;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: vec2<f32>;
var phi_4670_: vec2<f32>;
var phi_4671_: vec3<f32>;
let _e330 = gl_FragCoord_1[0u];
let _e333 = given.uRes[1u];
let _e335 = gl_FragCoord_1[1u];
let _e337 = gl_FragCoord_1;
let _e342 = vec4<f32>(_e330, (_e333 - _e335), _e337.z, _e337.w).xy;
let _e344 = given.uRes;
let _e348 = ((_e342 - (_e344 * 0.5f)) / vec2(_e333));
let _e350 = given.uSize;
let _e353 = (_e348 / vec2((0.5f + _e350)));
let _e355 = given.uWorld;
let _e356 = (_e355 > 0.5f);
phi_4670_ = _e353;
if _e356 {
param_136 = _e353;
let _e357 = worldStand_f((&param_136));
phi_4670_ = _e357;
}
let _e359 = phi_4670_;
param_137 = _e359;
let _e360 = render_f((&param_137));
let _e361 = max(_e360, vec3<f32>(0f, 0f, 0f));
phi_4671_ = _e361;
if _e356 {
param_138 = _e361;
param_139 = _e348;
let _e362 = worldColour_f((&param_138), (&param_139));
phi_4671_ = _e362;
}
let _e364 = phi_4671_;
param_140 = _e364;
let _e366 = given.uHue;
param_141 = _e366;
let _e367 = hueShift_f((&param_140), (&param_141));
param_142 = _e367;
let _e368 = grade_f((&param_142));
let _e370 = given.uTime;
param_143 = (_e342 + vec2((fract(_e370) * 91.7f)));
let _e375 = hash21_f((&param_143));
let _e380 = clamp((_e368 + vec3(((_e375 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e380.x, _e380.y, _e380.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
