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
var<private> duSunX: f32;
var<private> duLv: array<f32, 4>;
var<private> duCol: array<vec3<f32>, 4>;
var<private> duSunE: f32;
var<private> duDisc: f32;
var<private> duCover: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e335 = (*p);
(*p) = fract((_e335 * vec2<f32>(105.354f, 406.228f)));
let _e338 = (*p);
let _e339 = (*p);
let _e342 = (*p);
(*p) = (_e342 + vec2(dot(_e338, (_e339 + vec2<f32>(47.04f, 47.04f)))));
let _e346 = (*p)[0u];
let _e348 = (*p)[1u];
return fract((_e346 * _e348));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e335 = (*c);
let _e343 = (*c)[2u];
let _e347 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e335.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e347)) * _e343);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e337 = (*c_1);
let _e342 = (*c_1);
let _e348 = (*c_1)[2u];
let _e350 = (*c_1)[1u];
let _e353 = mix(vec4<f32>(_e337.z, _e337.y, -1f, 0.6666667f), vec4<f32>(_e342.y, _e342.z, 0f, -0.33333334f), vec4(step(_e348, _e350)));
q = _e353;
let _e356 = (*c_1)[0u];
let _e361 = (*c_1)[0u];
let _e366 = q[0u];
let _e367 = (*c_1)[0u];
r = mix(vec4<f32>(_e353.x, _e353.y, _e353.w, _e356), vec4<f32>(_e361, _e353.y, _e353.z, _e353.x), vec4(step(_e366, _e367)));
let _e372 = r[0u];
let _e374 = r[3u];
let _e376 = r[1u];
let _e378 = (_e372 - min(_e374, _e376));
let _e380 = r[2u];
let _e381 = r[3u];
let _e382 = r[1u];
let _e389 = r[0u];
let _e392 = r[0u];
return vec3<f32>(abs((_e380 + ((_e381 - _e382) / ((6f * _e378) + 0.000001f)))), (_e378 / (_e389 + 0.000001f)), _e392);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3933_: bool;
let _e339 = given.uCalm;
let _e340 = (_e339 <= 0f);
phi_3933_ = _e340;
if _e340 {
let _e342 = given.uPull;
phi_3933_ = (_e342 <= 0f);
}
let _e345 = phi_3933_;
if _e345 {
let _e346 = (*c_2);
return _e346;
}
let _e347 = (*c_2);
param = _e347;
let _e348 = gradeToHsv_f((&param));
h = _e348;
let _e350 = given.uArcMid;
let _e352 = given.uArcWide;
let _e354 = h[0u];
let _e362 = h[1u];
let _e365 = h[2u];
param_1 = vec3<f32>(fract((_e350 + (_e352 * sin((6.2831855f * (_e354 - 0.32f)))))), (_e362 * 0.9f), _e365);
let _e367 = gradeToRgb_f((&param_1));
let _e368 = (*c_2);
let _e370 = given.uPull;
(*c_2) = mix(_e368, _e367, vec3(_e370));
let _e373 = (*c_2);
let _e375 = (*c_2);
(*c_2) = mix(_e375, vec3(dot(_e373, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e339));
let _e379 = min(_e339, 0.5f);
let _e380 = (*c_2);
return ((_e380 * (1f - (0.2f * _e379))) + vec3((0.024f * _e379)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e336 = (*turn);
let _e337 = (_e336 * 6.2831855f);
let _e338 = cos(_e337);
let _e339 = (*c_3);
let _e341 = (*c_3);
let _e346 = (*c_3);
return (((_e339 * _e338) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e341) * sin(_e337))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e346)) * (1f - _e338)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e335 = (*c_4);
return dot(_e335, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4189_: f32;
var phi_4190_: vec3<f32>;
var phi_4191_: f32;
let _e339 = (*c_5);
let _e343 = given.uTouch[0u];
(*c_5) = (min(_e339, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e343)));
let _e347 = (*c_5);
let _e350 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e347, vec3((1f + (select(1.1f, 0.7f, (_e350 < 0f)) * _e350)))), vec3<f32>(0f, 0f, 0f));
let _e358 = (*c_5);
param_2 = _e358;
let _e359 = worldLight_f((&param_2));
let _e362 = given.uTouch[3u];
phi_4189_ = _e359;
if (_e362 > 0f) {
let _e364 = (*c_5);
(*c_5) = max((_e364 + vec3((_e362 * (1f - (2f * min(_e359, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e372 = (*c_5);
param_3 = _e372;
let _e373 = worldLight_f((&param_3));
phi_4189_ = _e373;
}
let _e375 = phi_4189_;
let _e377 = given.uToned;
if (_e377 > 0f) {
let _e379 = clamp(_e375, 0f, 1f);
if (_e379 < 0.5f) {
let _e383 = given.uTones[0i];
let _e386 = given.uTones[1i];
phi_4190_ = mix(_e383, _e386, vec3(smoothstep(0f, 0.5f, _e379)));
} else {
let _e392 = given.uTones[1i];
let _e395 = given.uTones[2i];
phi_4190_ = mix(_e392, _e395, vec3(smoothstep(0.5f, 1f, _e379)));
}
let _e400 = phi_4190_;
let _e401 = (*c_5);
(*c_5) = mix(_e401, _e400, vec3(_e377));
}
let _e404 = (*c_5);
param_4 = _e404;
let _e405 = worldLight_f((&param_4));
let _e407 = (*c_5);
let _e410 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e405), _e407, vec3((1f + (select(1.2f, 1f, (_e410 < 0f)) * _e410)))), vec3<f32>(0f, 0f, 0f));
let _e420 = given.uMist[3u];
if (_e420 > 0f) {
let _e423 = (*p_1)[1u];
let _e425 = clamp((0.5f + _e423), 0f, 1f);
let _e427 = given.uMistFrom;
if (_e427 < 0f) {
phi_4191_ = mix(1f, (1f - _e425), -(_e427));
} else {
phi_4191_ = mix(1f, _e425, _e427);
}
let _e434 = phi_4191_;
let _e435 = (*c_5);
let _e437 = given.uMist;
(*c_5) = mix(_e435, _e437.xyz, vec3(clamp((_e420 * mix(1f, (1.4f * _e434), abs(_e427))), 0f, 1f)));
}
let _e446 = (*c_5);
let _e448 = given.uEdge;
let _e449 = (*p_1);
return (_e446 * (1f - (_e448 * smoothstep(0.3f, 1.05f, length((_e449 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e335 = (*light);
(*light) = max(_e335, vec3<f32>(0f, 0f, 0f));
let _e337 = (*light);
let _e338 = (*light);
let _e342 = (*light);
(*light) = ((_e337 * (vec3<f32>(1f, 1f, 1f) + (_e338 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e342));
let _e345 = (*light);
return pow(_e345, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn duDyed_f(was: ptr<function, vec3<f32>>) -> vec3<f32> {
var k: vec3<f32>;
let _e338 = given.uOwn[5i];
if (_e338 <= 0f) {
let _e340 = (*was);
return _e340;
}
let _e343 = given.uKind[2i];
let _e344 = (_e343 * _e343);
k = _e344;
let _e345 = (*was);
let _e347 = k[0u];
let _e349 = k[1u];
let _e351 = k[2u];
let _e358 = (*was)[0u];
let _e360 = (*was)[1u];
let _e362 = (*was)[2u];
return mix(_e345, (((_e344 / vec3(max(max(_e347, max(_e349, _e351)), 0.02f))) * max(_e358, max(_e360, _e362))) * 0.95f), vec3(_e338));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e340 = (*p_2);
let _e341 = floor(_e340);
let _e342 = (*p_2);
let _e343 = fract(_e342);
f = ((_e343 * _e343) * (vec2<f32>(3f, 3f) - (_e343 * 2f)));
param_5 = _e341;
let _e348 = hash21_f((&param_5));
param_6 = (_e341 + vec2<f32>(1f, 0f));
let _e350 = hash21_f((&param_6));
let _e352 = f[0u];
param_7 = (_e341 + vec2<f32>(0f, 1f));
let _e355 = hash21_f((&param_7));
param_8 = (_e341 + vec2<f32>(1f, 1f));
let _e357 = hash21_f((&param_8));
let _e358 = f[0u];
let _e361 = f[1u];
return mix(mix(_e348, _e350, _e352), mix(_e355, _e357, _e358), _e361);
}
fn duAir_f(x: ptr<function, f32>, e: ptr<function, f32>) -> vec3<f32> {
var param_9: vec3<f32>;
var param_10: f32;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec3<f32>;
var phi_4123_: f32;
var phi_4116_: f32;
var phi_4121_: f32;
var phi_4120_: f32;
var phi_4112_: vec3<f32>;
var phi_4109_: i32;
var phi_4113_: vec3<f32>;
var phi_4110_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var phi_4118_: vec3<f32>;
var phi_4119_: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
let _e341 = (*x);
let _e342 = duSunX;
let _e343 = (_e341 - _e342);
let _e346 = given.uOwn[5i];
if (_e346 < 0f) {
let _e348 = (*e);
let _e349 = (*e);
(*e) = mix(_e348, abs((0.6f - _e349)), -(_e346));
}
let _e354 = (*e);
let _e357 = (_e354 + ((0.06f * _e343) * _e343));
let _e360 = given.uOwn[6i];
let _e361 = (_e360 > 0f);
phi_4123_ = _e357;
phi_4116_ = 1f;
if _e361 {
let _e362 = (_e357 * 9f);
let _e363 = (*x);
let _e372 = (*x);
let _e376 = given.uTime;
let _e381 = ((_e362 + (0.55f * sin(((_e363 * 2.3f) + (floor((_e357 * 4f)) * 1.9f))))) + (0.22f * sin((((_e372 * 5.1f) + _e362) + (_e376 * 0.02f)))));
let _e382 = floor(_e381);
let _e383 = (_e381 - _e382);
phi_4123_ = mix(_e357, max(((_e382 + 0.5f) * 0.11111111f), 0f), _e360);
phi_4116_ = (1f - (_e360 * ((0.6f * exp(((_e383 - 1f) * 4f))) - 0.15f)));
}
let _e397 = phi_4123_;
let _e399 = phi_4116_;
phi_4121_ = 0f;
phi_4120_ = 0f;
phi_4112_ = vec3<f32>(0f, 0f, 0f);
phi_4109_ = 0i;
loop {
let _e401 = phi_4121_;
let _e403 = phi_4120_;
let _e405 = phi_4112_;
let _e407 = phi_4109_;
local = _e405;
local_2 = _e405;
local_7 = _e405;
if (_e407 < 4i) {
let _e409 = f32(_e407);
let _e413 = duLv[_e407];
let _e415 = (0.02f + ((0.07f + (0.018f * _e409)) * _e413));
let _e418 = (_e401 + ((_e403 + _e415) * 0.8f));
let _e420 = ((_e397 - _e418) / _e415);
let _e430 = duCol[_e407];
param_9 = _e430;
param_10 = (-0.055f * clamp(_e420, -1.6f, 1.6f));
let _e431 = hueShift_f((&param_9), (&param_10));
let _e434 = (-(_e420) * _e420);
let _e441 = duLv[_e407];
let _e443 = duLv[_e407];
let _e446 = duLv[_e407];
local_3 = _e418;
local_4 = _e415;
local_5 = (_e405 + ((((max(_e431, vec3<f32>(0f, 0f, 0f)) * (exp(_e434) + (0.22f * exp((_e434 * 0.2f))))) * ((0.006f + ((1.05f * _e441) * _e443)) + (0.2f * _e446))) * exp(((-(_e343) * _e343) * (1.1f - (0.25f * _e409))))) * exp((_e418 * -2.4f))));
continue;
} else {
break;
}
continuing {
let _e592 = local_3;
phi_4121_ = _e592;
let _e595 = local_4;
phi_4120_ = _e595;
let _e598 = local_5;
phi_4112_ = _e598;
phi_4109_ = (_e407 + 1i);
}
}
let _e459 = given.uOwn[4i];
let _e609 = local_7;
phi_4118_ = _e609;
if (_e459 < 0f) {
phi_4113_ = vec3<f32>(0f, 0f, 0f);
phi_4110_ = 0i;
loop {
let _e462 = phi_4113_;
let _e464 = phi_4110_;
local_1 = _e462;
if (_e464 < 4i) {
let _e466 = f32(_e464);
let _e467 = (*x);
let _e468 = (*x);
let _e471 = given.uTime;
let _e478 = (_e467 + (0.05f * sin((((_e468 * 4f) + (_e471 * 0.07f)) + (_e466 * 2f)))));
let _e492 = (_e471 * 0.05f);
let _e498 = (*e);
let _e499 = (_e498 - (((0.09f + (0.085f * _e466)) + (0.06f * sin((((_e478 * (2.2f + (0.4f * _e466))) + (_e466 * 2.4f)) + (_e471 * 0.03f))))) + (0.025f * sin((((_e478 * 7f) - _e492) + _e466)))));
param_11 = vec2<f32>((((_e478 * 5f) + (20f * _e466)) + 60f), _e492);
let _e505 = noise_f((&param_11));
param_12 = vec2<f32>(((((_e478 * 38f) + (_e466 * 31f)) + 90f) + (4f * _e505)), ((_e471 * 0.11f) + 4f));
let _e515 = noise_f((&param_12));
let _e517 = duLv[_e464];
let _e523 = duCol[_e464];
let _e537 = duLv[_e464];
local_6 = (_e462 + (((((_e523 * smoothstep(-0.004f, 0.02f, _e499)) * exp((-(max(_e499, 0f)) / ((0.07f + (0.2f * _e517)) * (0.5f + _e505))))) * (0.3f + (0.7f * _e505))) * (0.45f + (0.55f * _e515))) * (0.05f + (1.5f * _e537))));
continue;
} else {
break;
}
continuing {
let _e602 = local_6;
phi_4113_ = _e602;
phi_4110_ = (_e464 + 1i);
}
}
let _e544 = local;
let _e547 = local_1;
let _e552 = local_2;
phi_4118_ = mix(((_e544 * 0.12f) + _e547), _e552, vec3((1f + _e459)));
}
let _e555 = phi_4118_;
phi_4119_ = _e555;
if _e361 {
phi_4119_ = (_e555 * _e399);
}
let _e558 = phi_4119_;
param_13 = vec3<f32>(0.55f, 0.15f, 0.04f);
let _e559 = duDyed_f((&param_13));
let _e563 = (*e);
let _e569 = given.uLow;
let _e579 = (*e);
let _e583 = given.uLevel;
return ((_e558 + ((((_e559 * (1f + min(_e459, 0f))) * exp((_e563 * -33.333336f))) * (0.04f + (0.22f * _e569))) * exp(((-(_e343) * _e343) * 0.8f)))) + ((vec3<f32>(0.002f, 0.005f, 0.016f) * smoothstep(0.7f, 0f, _e579)) * (0.4f + (0.6f * _e583))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e335 = (*n);
return fract((sin((_e335 * 127.1f)) * 43758.547f));
}
fn duReeds_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_14: f32;
var phi_4131_: vec2<f32>;
var phi_4130_: f32;
var phi_4134_: vec2<f32>;
var phi_4132_: f32;
var phi_4137_: vec2<f32>;
var local_8: vec2<f32>;
var local_9: vec2<f32>;
var local_10: vec2<f32>;
phi_4131_ = vec2<f32>(0f, 0f);
phi_4130_ = 0f;
loop {
let _e337 = phi_4131_;
let _e339 = phi_4130_;
local_8 = _e337;
if (_e339 < 3f) {
let _e342 = (11f + (6f * _e339));
let _e344 = (*p_3)[0u];
phi_4134_ = _e337;
phi_4132_ = -2f;
loop {
let _e348 = phi_4134_;
let _e350 = phi_4132_;
local_9 = _e348;
if (_e350 <= 2f) {
let _e352 = (floor((_e344 * _e342)) + _e350);
param_14 = (_e352 + (71f * _e339));
let _e355 = hash11_f((&param_14));
let _e357 = fract((_e355 * 57.3f));
let _e359 = (*p_3)[1u];
let _e366 = ((0.35f + ((0.75f * _e355) * _e355)) * (1.05f - (0.16f * _e339)));
let _e367 = ((_e359 + 0.72f) / _e366);
let _e371 = given.uTime;
phi_4137_ = _e348;
if (_e367 < 1f) {
let _e380 = (*p_3)[0u];
let _e395 = (1f - (0.2f * _e339));
let _e410 = smoothstep(0.0016f, -0.0016f, (abs(((_e380 - (((_e352 + 0.2f) + (0.6f * _e357)) / _e342)) - ((((((_e357 - 0.5f) * 0.35f) + (0.03f * sin(((_e371 * (0.3f + (0.2f * _e357))) + _e352)))) * _e367) * _e367) * _e366))) - max(((0.0065f * (1f - (0.8f * _e367))) * _e395), (((step(0.45f, _e357) * 0.0125f) * sqrt(clamp(sin((3.1415927f * clamp(((_e367 - 0.7f) * 3.5714285f), 0f, 1f))), 0f, 1f))) * _e395))));
phi_4137_ = max(_e348, vec2<f32>(_e410, (_e410 * smoothstep(0.35f, 1f, _e367))));
}
let _e416 = phi_4137_;
local_10 = _e416;
continue;
} else {
break;
}
continuing {
let _e427 = local_10;
phi_4134_ = _e427;
phi_4132_ = (_e350 + 1f);
}
}
continue;
} else {
break;
}
continuing {
let _e423 = local_9;
phi_4131_ = _e423;
phi_4130_ = (_e339 + 1f);
}
}
let _e420 = local_8;
return _e420;
}
fn duPale_f(c_6: ptr<function, vec3<f32>>, up: ptr<function, f32>) -> vec3<f32> {
let _e337 = (*c_6)[0u];
let _e339 = (*c_6)[1u];
let _e341 = (*c_6)[2u];
let _e344 = max(_e337, max(_e339, max(_e341, 0.001f)));
let _e348 = (*c_6);
let _e351 = (*up);
let _e364 = (*c_6);
return (((vec3<f32>(1.3f, 1.26f, 1.2f) * (0.8f + (0.25f * exp((_e351 * -3f))))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.06f, 0.06f, 0.06f) + ((_e348 / vec3(_e344)) * 0.97f)), vec3((0.85f * (1f - exp((-3.5f * _e344))))))) + (_e364 * 0.25f));
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e335 = (*k_1);
(*k_1) = clamp(_e335, 0f, 4f);
let _e337 = (*k_1);
let _e339 = i32(floor(_e337));
let _e342 = given.uKind[_e339];
let _e347 = given.uKind[min((_e339 + 1i), 4i)];
let _e348 = (*k_1);
return mix(_e342, _e347, vec3(fract(_e348)));
}
fn duRidges_f(col: ptr<function, vec3<f32>>, x_1: ptr<function, f32>, e_1: ptr<function, f32>, much: ptr<function, f32>, pale: ptr<function, f32>) -> vec3<f32> {
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec3<f32>;
var param_23: f32;
var phi_4127_: i32;
var phi_4128_: vec3<f32>;
let _e348 = (*x_1);
param_15 = _e348;
param_16 = 0.06f;
let _e349 = duAir_f((&param_15), (&param_16));
let _e352 = duCol[3i];
let _e354 = duLv[3i];
let _e359 = duCol[2i];
let _e361 = duLv[2i];
param_17 = 4f;
let _e368 = kindColour_f((&param_17));
let _e371 = given.uHits;
let _e373 = (*x_1);
let _e375 = given.uTime;
let _e379 = (0.6f * sin(((_e375 * 0.13f) + 1f)));
phi_4127_ = 0i;
loop {
let _e388 = phi_4127_;
if (_e388 < 5i) {
let _e390 = f32(_e388);
let _e391 = (_e390 * 0.25f);
let _e392 = (*x_1);
let _e401 = ((((_e392 * (1.6f - (_e390 * 0.125f))) + (17f * _e390)) + 40f) + ((_e375 * 0.0012f) * _e390));
param_18 = vec2<f32>((_e401 * 1.7f), 3f);
let _e404 = noise_f((&param_18));
param_19 = vec2<f32>((_e401 * 4.3f), 8f);
let _e408 = noise_f((&param_19));
param_20 = vec2<f32>((_e401 * 11f), 1f);
let _e413 = noise_f((&param_20));
param_21 = vec2<f32>((_e401 * 29f), 5f);
let _e418 = noise_f((&param_21));
let _e427 = (*much);
let _e430 = ((mix(0.1f, -0.25f, _e391) + ((0.2f + (_e390 * 0.0075f)) * (((((_e404 * 0.6f) + (_e408 * 0.27f)) + (_e413 * 0.1f)) + (_e418 * 0.035f)) - 0.35f))) - (0.16f * (1f - _e427)));
let _e431 = (*e_1);
let _e435 = i32(min(_e390, 3f));
let _e440 = duCol[_e435];
let _e442 = duLv[_e435];
let _e444 = duLv[_e435];
let _e450 = (_e390 * 0.15f);
let _e453 = mix(((((_e349 * 0.8f) * (1.1f - (_e390 * 0.075f))) + (_e440 * (0.03f + ((0.3f * _e442) * _e444)))) + vec3<f32>(0.01f, 0.013f, 0.02f)), ((((_e352 * (0.12f + (0.75f * _e354))) + (_e359 * (0.1f + (0.5f * _e361)))) * 0.75f) + vec3<f32>(0.008f, 0.008f, 0.008f)), vec3((0.3f + _e450)));
let _e454 = (*pale);
phi_4128_ = _e453;
if (_e454 > 0f) {
param_22 = _e453;
param_23 = 0.1f;
let _e456 = duPale_f((&param_22), (&param_23));
let _e458 = (*pale);
phi_4128_ = mix(_e453, (_e456 * 0.9f), vec3(_e458));
}
let _e462 = phi_4128_;
let _e467 = (*e_1);
let _e473 = ((_e462 * mix(0.62f, 0.045f, _e391)) + (((_e462 * mix(0.25f, 0.5f, _e391)) * smoothstep(0f, 0.2f, (_e430 - _e467))) * (1f - _e450)));
let _e478 = (*e_1);
let _e480 = max((_e430 - _e478), 0f);
let _e485 = (*x_1);
let _e495 = (*col);
let _e496 = (*much);
(*col) = mix(_e495, mix(_e473, ((_e473 * 0.6f) + (((mix(_e368, vec3<f32>(1f, 0.3f, 0.16f), vec3<f32>(0.4f, 0.4f, 0.4f)) * _e371) * exp(-(pow((((_e373 - _e379) + 0.1f) * 2.6f), 2f)))) * 0.8f)), vec3((((0.33f * _e371) * exp((_e480 * -9f))) * exp(-(pow((((_e485 - _e379) + 0.1f) * 2.6f), 2f)))))), vec3((smoothstep(-0.002f, 0.002f, (_e430 - _e431)) * min((_e496 * 2f), 1f))));
continue;
} else {
break;
}
continuing {
phi_4127_ = (_e388 + 1i);
}
}
let _e503 = (*col);
return _e503;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_308_: bool;
var phi_315_: bool;
var phi_322_: bool;
let _e336 = (*uv)[0u];
let _e337 = (_e336 < 0f);
phi_308_ = _e337;
if !(_e337) {
let _e339 = (*uv)[0u];
phi_308_ = (_e339 > 1f);
}
let _e342 = phi_308_;
phi_315_ = _e342;
if !(_e342) {
let _e345 = (*uv)[1u];
phi_315_ = (_e345 < 0f);
}
let _e348 = phi_315_;
phi_322_ = _e348;
if !(_e348) {
let _e351 = (*uv)[1u];
phi_322_ = (_e351 > 1f);
}
let _e354 = phi_322_;
if _e354 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e355 = (*uv);
let _e356 = textureSample(uMapT, uMapS, _e355);
return _e356;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e337 = (*p_4);
param_24 = _e337;
let _e338 = hash21_f((&param_24));
let _e339 = (*p_4);
param_25 = ((_e339 + vec2(_e338)) + vec2<f32>(17.3f, 17.3f));
let _e343 = hash21_f((&param_25));
return vec2<f32>(_e338, _e343);
}
fn duLanterns_f(x_2: ptr<function, f32>, d: ptr<function, f32>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_26: vec2<f32>;
var ed: vec2<f32>;
var m: vec4<f32>;
var param_27: vec2<f32>;
var param_28: vec3<f32>;
var phi_4139_: vec3<f32>;
var phi_4138_: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
phi_4139_ = vec3<f32>(0f, 0f, 0f);
phi_4138_ = 0f;
loop {
let _e343 = phi_4139_;
let _e345 = phi_4138_;
local_11 = _e343;
if (_e345 < 3f) {
let _e348 = (2.4f + (2.6f * _e345));
let _e350 = (0.024f - (0.007f * _e345));
let _e351 = (*x_2);
let _e354 = given.uTime;
let _e356 = (0.2f * _e345);
let _e364 = (*d);
let _e372 = vec2<f32>(((((_e351 * _e348) + (((0.06f * _e354) * (0.4f + _e356)) / _e348)) + 90f) + (13f * _e345)), ((((_e364 * _e348) * 1.3f) - ((0.05f * _e354) * (0.5f + _e356))) + 70f));
let _e373 = floor(_e372);
param_26 = ((_e373 - (floor((_e373 / vec2<f32>(97f, 97f))) * vec2<f32>(97f, 97f))) + vec2((31f * _e345)));
let _e381 = hash22_f((&param_26));
h_1 = _e381;
let _e382 = fract(_e372);
ed = smoothstep(vec2<f32>(0f, 0f), vec2<f32>(0.22f, 0.22f), min(_e382, (vec2<f32>(1f, 1f) - _e382)));
let _e393 = (*x_2);
let _e398 = h_1[0u];
param_27 = vec2<f32>(clamp(((_e393 * 0.56179774f) + 0.5f), 0f, 1f), _e398);
let _e400 = piece_f((&param_27));
m = _e400;
let _e402 = h_1[1u];
let _e405 = length(((((_e382 - vec2<f32>(0.5f, 0.5f)) - ((_e381 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) / vec2<f32>(_e348, (_e348 * 1.3f))) * vec2<f32>(1f, 0.8f)));
let _e407 = m[3u];
let _e412 = h_1[0u];
param_28 = vec3<f32>(1f, 0.62f, 0.25f);
let _e418 = duDyed_f((&param_28));
let _e420 = m[3u];
let _e424 = m[3u];
let _e443 = ed[0u];
let _e446 = ed[1u];
local_12 = (_e343 + ((((mix(_e418, (_e400.xyz / vec3(max(_e420, 0.05f))), vec3((0.5f * clamp((_e424 * 2f), 0f, 1f)))) * step(_e402, 0.4f)) * ((0.35f + (1.2f * clamp(_e407, 0f, 1f))) + (0.15f * sin(((_e354 * 0.7f) + (_e412 * 40f)))))) * ((smoothstep(_e350, (_e350 * 0.5f), _e405) * 1.1f) + (((0.22f * exp(((-(_e405) * _e405) / ((_e350 * _e350) * 5f)))) * _e443) * _e446))) * (1f - _e356)));
continue;
} else {
break;
}
continuing {
let _e458 = local_12;
phi_4139_ = _e458;
phi_4138_ = (_e345 + 1f);
}
}
let _e455 = local_11;
return _e455;
}
fn duStars_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var h_2: vec2<f32>;
var param_29: vec2<f32>;
let _e337 = (*p_5);
let _e338 = (_e337 * 46f);
param_29 = floor(_e338);
let _e342 = hash22_f((&param_29));
h_2 = _e342;
let _e344 = h_2[0u];
let _e353 = given.uTime;
let _e355 = h_2[1u];
let _e358 = h_2[1u];
return ((pow(_e344, 18f) * smoothstep(0.1f, 0f, length(((fract(_e338) - vec2<f32>(0.5f, 0.5f)) - ((_e342 - vec2<f32>(0.5f, 0.5f)) * 0.7f))))) * (0.7f + (0.3f * sin(((_e353 * (0.6f + _e355)) + (_e358 * 30f))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e335 = (*a);
let _e336 = cos(_e335);
let _e337 = (*a);
let _e338 = sin(_e337);
return mat2x2<f32>(vec2<f32>(_e336, -(_e338)), vec2<f32>(_e338, _e336));
}
fn fbm_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_30: vec2<f32>;
var param_31: f32;
var phi_4108_: f32;
var phi_4107_: f32;
var phi_4106_: i32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
phi_4108_ = 0.5f;
phi_4107_ = 0f;
phi_4106_ = 0i;
loop {
let _e338 = phi_4108_;
let _e340 = phi_4107_;
let _e342 = phi_4106_;
local_13 = _e340;
if (_e342 < 5i) {
let _e344 = (*p_6);
param_30 = _e344;
let _e345 = noise_f((&param_30));
param_31 = 0.5f;
let _e348 = rot_f((&param_31));
let _e349 = (*p_6);
(*p_6) = (((_e348 * _e349) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_14 = (_e338 * 0.5f);
local_15 = (_e340 + (_e338 * _e345));
continue;
} else {
break;
}
continuing {
let _e359 = local_14;
phi_4108_ = _e359;
let _e362 = local_15;
phi_4107_ = _e362;
phi_4106_ = (_e342 + 1i);
}
}
let _e356 = local_13;
return _e356;
}
fn duSun_f(x_3: ptr<function, f32>, e_2: ptr<function, f32>) -> vec3<f32> {
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var phi_4124_: f32;
var phi_4125_: vec3<f32>;
var phi_4126_: vec3<f32>;
let _e341 = (*x_3);
let _e342 = duSunX;
let _e345 = (*e_2);
let _e346 = duSunE;
let _e348 = vec2<f32>(((_e341 - _e342) * 0.62f), (_e345 - _e346));
let _e351 = given.uOwn[0i];
let _e353 = max(-(_e351), 0f);
let _e354 = max(_e351, 0f);
let _e356 = given.uLow;
let _e358 = (0.05f + (0.1f * _e356));
let _e359 = dot(_e348, _e348);
let _e360 = (_e353 > 0f);
phi_4124_ = _e358;
if _e360 {
phi_4124_ = (_e358 * (1f - (0.6f * _e353)));
}
let _e365 = phi_4124_;
param_32 = vec3<f32>(1f, 0.55f, 0.16f);
let _e366 = duDyed_f((&param_32));
param_33 = vec3<f32>(1f, 0.2f, 0.12f);
let _e375 = duDyed_f((&param_33));
let _e382 = (0.5f * _e356);
let _e385 = (((_e366 * exp((-(_e359) / (_e365 * _e365)))) * (0.35f + (2.2f * _e356))) + ((_e375 * exp((-(sqrt(_e359)) / (_e365 * 1.25f)))) * (0.06f + _e382)));
let _e386 = (*x_3);
let _e387 = duSunX;
let _e389 = (*e_2);
let _e390 = duSunE;
let _e393 = length(vec2<f32>((_e386 - _e387), (_e389 - _e390)));
let _e398 = ((0.085f + (0.03f * _e356)) * (1f + (1.1f * _e354)));
phi_4125_ = _e385;
if _e360 {
let _e402 = (*x_3);
let _e403 = duSunX;
let _e405 = (*e_2);
let _e406 = duSunE;
let _e408 = vec2<f32>((_e402 - _e403), (_e405 - _e406));
let _e410 = length(_e408);
phi_4125_ = ((_e385 * (1f - (0.85f * _e353))) + ((vec3<f32>(1f, 0.97f, 0.9f) * _e353) * (((smoothstep(0.05f, 0.047f, _e410) * smoothstep(0.044f, 0.05f, length((_e408 - vec2<f32>(-0.016f, 0.014f))))) * (1.2f + (0.8f * _e356))) + ((0.015f + (0.05f * _e356)) * exp((_e410 * -9f))))));
}
let _e429 = phi_4125_;
let _e430 = (*e_2);
let _e431 = duSunE;
let _e433 = (2f * _e398);
param_34 = mix(vec3<f32>(1f, 0.16f, 0.1f), vec3<f32>(1f, 0.82f, 0.4f), vec3(clamp((0.5f + ((_e430 - _e431) / _e433)), 0f, 1f)));
let _e439 = duDyed_f((&param_34));
let _e444 = duDisc;
let _e446 = (_e429 + (((_e439 * smoothstep(_e398, (_e398 - 0.012f), _e393)) * 1.6f) * _e444));
phi_4126_ = _e446;
if (_e354 > 0f) {
let _e448 = duDisc;
duCover = ((_e354 * _e448) * smoothstep(_e398, (_e398 - 0.006f), _e393));
let _e453 = (*e_2);
let _e454 = duSunE;
param_35 = mix(vec3<f32>(1f, 0.16f, 0.1f), vec3<f32>(1f, 0.82f, 0.4f), vec3(clamp((0.5f + ((_e453 - _e454) / _e433)), 0f, 1f)));
let _e461 = duDyed_f((&param_35));
let _e464 = duCover;
phi_4126_ = mix(_e446, (_e461 * (1.1f + _e382)), vec3(_e464));
}
let _e468 = phi_4126_;
let _e470 = given.uCue;
let _e471 = (1f - _e470);
param_36 = vec3<f32>(1f, 0.55f, 0.35f);
let _e474 = duDyed_f((&param_36));
return (_e468 + ((((_e474 * _e470) * 0.6f) * exp(-(pow(((_e393 - (0.08f + (0.75f * _e471))) * 28.571428f), 2f)))) * smoothstep(0f, 0.05f, _e471)));
}
fn duView_f(p_7: ptr<function, vec2<f32>>, h_3: ptr<function, f32>) -> vec3<f32> {
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: f32;
var cq: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec3<f32>;
var param_65: f32;
var param_66: f32;
var r_1: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var phi_4161_: f32;
var phi_4140_: f32;
var phi_4142_: vec3<f32>;
var phi_4151_: vec3<f32>;
var phi_4147_: f32;
var phi_4146_: f32;
var phi_4145_: f32;
var phi_4153_: vec3<f32>;
var phi_4154_: vec3<f32>;
var phi_4163_: vec3<f32>;
var phi_2505_: bool;
var phi_4170_: vec3<f32>;
var phi_2539_: bool;
var phi_4174_: vec3<f32>;
var phi_4172_: vec3<f32>;
var phi_4171_: vec3<f32>;
var phi_4177_: vec3<f32>;
var phi_4175_: f32;
var phi_4178_: vec3<f32>;
let _e395 = (*p_7)[0u];
let _e397 = (*p_7)[1u];
let _e398 = (*h_3);
let _e399 = (_e397 - _e398);
let _e400 = step(_e399, 0f);
let _e401 = abs(_e399);
let _e402 = (_e401 + 0.03f);
let _e403 = (1f / _e402);
let _e410 = given.uTime;
let _e411 = (_e410 * 0.03f);
param_37 = vec2<f32>(((((_e395 * 0.7f) * _e403) * 0.2f) + 3f), ((1.9f / _e402) + _e411));
let _e414 = noise_f((&param_37));
param_38 = vec2<f32>((((_e395 * 2f) * _e403) * 0.2f), ((6f / _e402) - (_e410 * 0.05f)));
let _e423 = noise_f((&param_38));
let _e425 = ((_e414 * 0.65f) + (0.35f * _e423));
let _e426 = smoothstep(0.3f, 0.66f, _e425);
let _e429 = mix(_e401, (_e401 * mix(1.7f, 1.03f, _e426)), _e400);
let _e432 = given.uOwn[2i];
let _e434 = max(-(_e432), 0f);
let _e437 = given.uOwn[4i];
let _e438 = max(_e437, 0f);
let _e441 = ((_e434 > 0f) && (_e400 > 0.5f));
phi_4161_ = 0.5f;
phi_4140_ = _e429;
if _e441 {
let _e442 = (_e395 * _e403);
param_39 = vec2<f32>((((_e442 * 0.3f) + 60f) + (0.04f * _e410)), (((1.1f / _e402) + 50f) - (_e410 * 0.12f)));
let _e452 = noise_f((&param_39));
param_40 = vec2<f32>(((_e442 * 0.8f) + 90f), (((3f / _e402) + 80f) - (_e410 * 0.2f)));
let _e461 = noise_f((&param_40));
let _e463 = ((0.6f * _e452) + (0.4f * _e461));
phi_4161_ = _e463;
phi_4140_ = mix(_e429, (0.01f + (((0.95f * _e463) * _e463) * _e463)), _e434);
}
let _e470 = phi_4161_;
let _e472 = phi_4140_;
duCover = 0f;
param_41 = _e395;
param_42 = _e472;
let _e473 = duSun_f((&param_41), (&param_42));
param_43 = _e395;
param_44 = _e472;
let _e474 = duAir_f((&param_43), (&param_44));
let _e475 = duCover;
let _e478 = ((_e474 * (1f - _e475)) + _e473);
let _e479 = (_e438 > 0f);
phi_4142_ = _e478;
if _e479 {
param_45 = _e478;
param_46 = _e472;
let _e480 = duPale_f((&param_45), (&param_46));
let _e482 = duCover;
phi_4142_ = mix(_e478, mix(_e480, (_e473 * 1.3f), vec3(_e482)), vec3(_e438));
}
let _e488 = phi_4142_;
let _e494 = (_e395 - ((0.6f * sin(((_e410 * 0.13f) + 1f))) - 0.1f));
let _e496 = given.uHits;
let _e501 = (_e496 * exp(((-(_e494) * _e494) * 11.111111f)));
let _e505 = ((_e494 * _e494) + ((_e472 * _e472) * 3f));
param_47 = 4f;
let _e510 = kindColour_f((&param_47));
let _e511 = mix(_e510, vec3<f32>(1f, 0.22f, 0.12f), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e512 = (_e511 * _e501);
let _e526 = (_e488 + ((_e512 * ((1.3f * exp((_e472 * -28.571428f))) + (0.3f * exp((_e472 * -8.333334f))))) + (((_e511 + vec3<f32>(0.5f, 0.35f, 0.2f)) * (_e496 * exp((_e505 * -142.85713f)))) * 2.2f)));
phi_4151_ = _e526;
if _e479 {
phi_4151_ = mix(_e526, (_e526 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e511 * 0.6f))), vec3((((_e438 * 0.8f) * _e501) * exp((_e472 * -7.142857f)))));
}
let _e538 = phi_4151_;
let _e539 = (_e472 + 0.045f);
cq = vec2<f32>((((_e395 * (1f / _e539)) * 0.42f) + (_e410 * 0.006f)), (0.62f / _e539));
let _e549 = given.uOwn[3i];
let _e550 = max(_e549, 0f);
let _e552 = max(-(_e549), 0f);
let _e553 = (_e550 > 0f);
if _e553 {
let _e556 = cq;
cq = (_e556 * (vec2<f32>(1f, 1f) + (vec2<f32>(0.9f, 0.5f) * _e550)));
}
let _e558 = cq;
let _e560 = given.uTravel;
let _e562 = vec2<f32>(0f, (_e560 * 0.004f));
param_48 = (_e558 + _e562);
let _e564 = fbm_f((&param_48));
let _e565 = cq;
let _e567 = duSunX;
let _e570 = clamp(((_e395 - _e567) * 3f), -1f, 1f);
param_49 = ((_e565 + _e562) + vec2<f32>((_e570 * -0.05f), 0.11f));
let _e575 = fbm_f((&param_49));
let _e576 = smoothstep(0f, 0.03f, _e472);
let _e578 = (_e576 * smoothstep(0.62f, 0.22f, _e472));
phi_4147_ = _e575;
phi_4146_ = _e578;
phi_4145_ = _e564;
if _e553 {
let _e580 = cq[1u];
let _e582 = cq;
param_50 = ((_e582 * 1.3f) + vec2<f32>(40f, 40f));
let _e585 = noise_f((&param_50));
let _e589 = cq[0u];
let _e594 = cq;
param_51 = ((_e594 * 0.8f) + vec2<f32>(70f, 70f));
let _e597 = noise_f((&param_51));
let _e598 = ((0.11f * sin((((_e580 * 13f) + (3f * _e585)) + (_e589 * 1.5f)))) * _e597);
phi_4147_ = (_e575 + (_e550 * (0.07f - (0.6f * _e598))));
phi_4146_ = mix(_e578, _e576, _e550);
phi_4145_ = (_e564 + (_e550 * (_e598 + 0.07f)));
}
let _e608 = phi_4147_;
let _e610 = phi_4146_;
let _e612 = phi_4145_;
let _e615 = (1f - _e552);
let _e616 = ((smoothstep(0.52f, 0.76f, _e612) * _e610) * _e615);
let _e624 = (((clamp((((_e612 - _e608) * 7f) + 0.2f), 0f, 1f) * smoothstep(0.44f, 0.6f, _e612)) * _e610) * _e615);
let _e625 = duSunX;
let _e626 = (_e395 - _e625);
let _e634 = (0.5f * _e438);
let _e638 = (_e538 * (1f - ((0.8f - _e634) * _e616)));
phi_4153_ = _e638;
if _e553 {
param_52 = _e395;
param_53 = (_e472 * 0.6f);
let _e641 = duAir_f((&param_52), (&param_53));
let _e644 = duCol[1i];
let _e646 = duLv[1i];
phi_4153_ = (_e638 + ((((_e641 * 1.4f) + (_e644 * (0.02f + (0.2f * _e646)))) * (_e550 * _e624)) * (1f - (0.7f * _e438))));
}
let _e657 = phi_4153_;
param_54 = vec3<f32>(1f, 0.33f, 0.2f);
let _e658 = duDyed_f((&param_54));
let _e660 = given.uLow;
let _e672 = vec2<f32>(_e395, _e472);
param_55 = 0.2f;
let _e673 = rot_f((&param_55));
param_56 = (_e672 * _e673);
let _e675 = duStars_f((&param_56));
let _e684 = ((_e657 + ((((_e658 * (0.1f + (1.6f * _e660))) * (exp(((-(_e626) * _e626) * 1.3f)) * exp((_e472 * -5.5f)))) + ((_e512 * exp((_e472 * -14f))) * 1.2f)) * _e624)) + (((((vec3<f32>(0.7f, 0.8f, 1f) * _e675) * smoothstep(0.3f, 0.6f, _e472)) * (1f - _e616)) * (1f - _e400)) * 0.8f));
phi_4154_ = _e684;
if (_e552 > 0f) {
param_57 = ((_e672 * 4f) + vec2<f32>(20f, 20f));
let _e691 = noise_f((&param_57));
let _e697 = exp(-(pow((((((_e395 * 0.75f) - _e472) + 0.12f) + (0.1f * _e691)) * 5f), 2f)));
param_58 = 0.5f;
let _e699 = rot_f((&param_58));
param_59 = (_e672 * _e699);
let _e701 = duStars_f((&param_59));
param_60 = ((_e672 * 1.9f) + vec2<f32>(7f, 7f));
let _e705 = duStars_f((&param_60));
param_61 = ((_e672 * 3.1f) + vec2<f32>(19f, 19f));
let _e712 = duStars_f((&param_61));
param_62 = ((_e672 * 5f) + vec2<f32>(30f, 30f));
let _e719 = fbm_f((&param_62));
let _e730 = duCover;
phi_4154_ = (_e684 + ((((((vec3<f32>(0.75f, 0.82f, 1f) * _e552) * ((((_e701 * 1.3f) + (_e705 * (0.5f + (2.2f * _e697)))) + ((_e712 * 1.6f) * _e697)) + ((0.02f * _e697) * _e719))) * smoothstep(0f, 0.3f, _e472)) * (1f - (0.5f * _e400))) * (1f - _e438)) * (1f - _e730)));
}
let _e735 = phi_4154_;
let _e736 = duSunX;
param_63 = vec2<f32>(((((_e395 * 14f) * _e403) * 0.12f) + 5f), ((9f / _e402) - (_e410 * 0.2f)));
let _e753 = noise_f((&param_63));
param_64 = vec3<f32>(1f, 0.55f, 0.25f);
let _e755 = duDyed_f((&param_64));
let _e765 = duDisc;
let _e774 = ((_e735 + (((((_e755 * (exp(-(pow(((_e395 - _e736) / (0.05f + (0.5f * _e401))), 2f))) * _e400)) * smoothstep(0.62f, 0.8f, _e753)) * (0.1f + (1.2f * _e660))) * exp((_e401 * -5f))) * (1f + (2f * _e765)))) * mix(1f, ((0.78f - _e401) * mix(0.5f, 1f, _e426)), _e400));
phi_4163_ = _e774;
if _e441 {
phi_4163_ = (_e774 * mix(1f, (0.2f + ((2.3f * _e470) * _e470)), _e434));
}
let _e781 = phi_4163_;
let _e784 = given.uOwn[7i];
let _e785 = (_e784 > 0f);
phi_2505_ = _e785;
if _e785 {
let _e787 = given.uVar;
phi_2505_ = (_e787 < 0.5f);
}
let _e790 = phi_2505_;
phi_4170_ = _e781;
if _e790 {
param_65 = (_e395 + ((_e400 * 0.03f) * (_e425 - 0.5f)));
param_66 = _e401;
let _e795 = duLanterns_f((&param_65), (&param_66));
phi_4170_ = (_e781 + (((_e795 * _e784) * mix(1f, 0.4f, _e400)) * (1f - _e634)));
}
let _e803 = phi_4170_;
let _e804 = (_e784 < 0f);
phi_2539_ = _e804;
if _e804 {
let _e806 = given.uVar;
phi_2539_ = (_e806 < 0.5f);
}
let _e809 = phi_2539_;
phi_4174_ = _e803;
if _e809 {
r_1 = vec2<f32>((_e395 + (_e472 * 0.28f)), _e472);
let _e814 = r_1[0u];
let _e820 = r_1[1u];
param_67 = vec2<f32>((((_e814 * 4f) + 50f) - (_e410 * 0.02f)), ((_e820 * 0.7f) + 9f));
let _e824 = noise_f((&param_67));
let _e826 = r_1[0u];
let _e830 = r_1[1u];
param_68 = vec2<f32>((((_e826 * 17f) + 30f) - _e411), (_e830 * 1.1f));
let _e833 = noise_f((&param_68));
let _e836 = smoothstep(0.3f, 0.75f, ((_e824 * 0.7f) + (0.3f * _e833)));
let _e837 = r_1[0u];
let _e840 = r_1[1u];
let _e843 = (_e410 * 1.6f);
param_69 = vec2<f32>(((_e837 * 150f) + 300f), (((_e840 * 5f) + 40f) + (_e843 - (floor((_e843 / 512f)) * 512f))));
let _e850 = noise_f((&param_69));
param_70 = _e395;
param_71 = 0.05f;
let _e858 = duAir_f((&param_70), (&param_71));
phi_4174_ = ((_e803 * (1f + (((_e784 * 0.85f) * _e836) * smoothstep(0.75f, 0.1f, _e472)))) + ((((((_e858 * 0.5f) + vec3<f32>(0.01f, 0.01f, 0.01f)) * -(_e784)) * (1f - _e836)) * (0.25f + (0.5f * _e850))) * smoothstep(0.5f, 0f, _e472)));
}
let _e871 = phi_4174_;
let _e872 = (_e432 > 0f);
phi_4177_ = _e871;
if _e872 {
let _e874 = (1f / (_e401 + 0.06f));
let _e881 = vec2<f32>((((_e395 * _e874) * 0.8f) + 30f), ((_e874 + 20f) + (_e560 * 0.006f)));
let _e882 = duSunX;
let _e885 = clamp(((_e395 - _e882) * 2f), -1f, 1f);
param_72 = _e881;
let _e889 = fbm_f((&param_72));
param_73 = (_e881 + vec2<f32>((_e885 * -0.12f), 0.2f));
let _e891 = fbm_f((&param_73));
let _e895 = clamp((0.45f + ((_e889 - _e891) * 5f)), 0f, 1f);
param_74 = vec2<f32>(((_e395 * 5f) + 9f), 2f);
let _e899 = noise_f((&param_74));
param_75 = vec2<f32>((_e395 * 13f), 6f);
let _e903 = noise_f((&param_75));
param_76 = vec2<f32>((_e395 * 31f), 7f);
let _e908 = noise_f((&param_76));
param_77 = _e395;
param_78 = 0.02f;
let _e913 = duAir_f((&param_77), (&param_78));
param_79 = _e395;
param_80 = 0.03f;
let _e914 = duSun_f((&param_79), (&param_80));
let _e918 = duCol[1i];
let _e920 = duLv[1i];
let _e924 = ((_e913 + (_e914 * 0.35f)) + (_e918 * (0.02f + (0.2f * _e920))));
let _e926 = duCol[3i];
let _e928 = duLv[3i];
let _e933 = duCol[2i];
let _e935 = duLv[2i];
let _e939 = ((_e926 * (0.03f + (0.16f * _e928))) + (_e933 * (0.02f + (0.14f * _e935))));
phi_4172_ = _e939;
phi_4171_ = _e924;
if _e479 {
param_81 = _e924;
param_82 = 0f;
let _e940 = duPale_f((&param_81), (&param_82));
let _e941 = vec3(_e438);
param_83 = _e939;
param_84 = 0.4f;
let _e943 = duPale_f((&param_83), (&param_84));
phi_4172_ = mix(_e939, (_e943 * 0.3f), _e941);
phi_4171_ = mix(_e924, _e940, _e941);
}
let _e947 = phi_4172_;
let _e949 = phi_4171_;
let _e961 = mix((_e949 + (_e511 * (((1f - _e438) * 0.5f) * _e501))), (_e949 * (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e511 * 0.6f))), vec3(((0.75f * _e438) * _e501)));
let _e963 = given.uLevel;
let _e983 = ((0.02f + (0.05f * (((_e899 * 0.6f) + (_e903 * 0.3f)) + (_e908 * 0.12f)))) * 0.3f);
phi_4177_ = mix(_e871, mix((mix(_e947, (_e961 * (0.75f + (0.5f * _e963))), vec3(((_e895 * _e895) * (0.3f + (0.7f * exp((_e401 * -2.5f))))))) * (0.25f + (1.2f * _e889))), _e961, vec3((exp((_e401 * -22f)) * 0.8f))), vec3((_e432 * smoothstep((_e983 + 0.004f), (_e983 - 0.004f), _e399))));
}
let _e991 = phi_4177_;
param_85 = vec2<f32>(((_e395 * 2.3f) + 4f), 0.5f);
let _e995 = noise_f((&param_85));
param_86 = vec2<f32>(((_e395 * 7f) + 1f), 3.5f);
let _e1000 = noise_f((&param_86));
param_87 = vec2<f32>((_e395 * 31f), 7.5f);
let _e1005 = noise_f((&param_87));
let _e1007 = ((0.004f + ((0.016f * _e995) * _e1000)) + (0.006f * _e1005));
phi_4175_ = _e1007;
if _e872 {
phi_4175_ = mix(_e1007, -0.02f, _e432);
}
let _e1010 = phi_4175_;
let _e1015 = (_e1010 * -0.5f);
let _e1024 = duCol[0i];
let _e1026 = duLv[0i];
let _e1036 = duSunX;
let _e1043 = ((_e991 * mix(1f, 0.04f, ((smoothstep((_e1010 + 0.002f), (_e1010 - 0.002f), _e399) * smoothstep((_e1015 - 0.004f), _e1015, _e399)) * step(0f, _e1010)))) + (((_e1024 * (0.02f + (0.25f * _e1026))) * exp(-(pow(((_e399 + 0.012f) * 166.66667f), 2f)))) * exp(-(pow(((_e395 - _e1036) * 1.2f), 2f)))));
let _e1046 = given.uOwn[1i];
phi_4178_ = _e1043;
if (_e1046 > 0f) {
param_88 = _e1043;
param_89 = _e395;
param_90 = _e399;
param_91 = _e1046;
param_92 = _e438;
let _e1048 = duRidges_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
phi_4178_ = _e1048;
}
let _e1050 = phi_4178_;
return _e1050;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var at: vec2<f32>;
var middle: vec2<f32>;
var g: vec2<f32>;
var param_93: vec3<f32>;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var g_1: vec2<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var c_7: vec2<f32>;
var r_2: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: vec3<f32>;
var phi_4179_: f32;
var phi_4184_: f32;
var phi_4181_: f32;
var phi_4180_: vec2<f32>;
var phi_4182_: vec3<f32>;
var phi_4185_: vec3<f32>;
var phi_4186_: vec3<f32>;
var phi_4187_: vec3<f32>;
let _e355 = (*p_8);
at = _e355;
let _e356 = (*p_8);
middle = _e356;
let _e359 = given.uOwn[6i];
let _e361 = max(-(_e359), 0f);
let _e362 = (_e361 > 0f);
if _e362 {
let _e363 = (*p_8);
g = (_e363 * 44f);
let _e366 = g[1u];
let _e367 = floor(_e366);
let _e374 = g[0u];
g[0u] = (_e374 + (0.5f * (_e367 - (floor((_e367 / 2f)) * 2f))));
let _e376 = g;
middle = (floor(_e376) + vec2<f32>(0.5f, 0.5f));
let _e379 = g[1u];
let _e380 = floor(_e379);
let _e387 = middle[0u];
middle[0u] = (_e387 - (0.5f * (_e380 - (floor((_e380 / 2f)) * 2f))));
let _e389 = middle;
let _e390 = (_e389 * vec2<f32>(0.022727273f, 0.022727273f));
middle = _e390;
let _e391 = (*p_8);
(*p_8) = mix(_e391, _e390, vec2(_e361));
}
let _e395 = given.uTexture;
duLv[0i] = _e395;
let _e398 = given.uPhrase;
duLv[1i] = _e398;
let _e401 = given.uPad;
duLv[2i] = _e401;
let _e404 = given.uDrone;
duLv[3i] = _e404;
let _e408 = given.uKind[2i];
let _e411 = given.uKind[1i];
let _e414 = given.uKind[0i];
param_93 = max(mix(vec3(dot(_e408, vec3<f32>(0.333f, 0.333f, 0.333f))), _e408, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
param_94 = -0.03f;
let _e419 = hueShift_f((&param_93), (&param_94));
duCol[0i] = (max(_e419, vec3<f32>(0f, 0f, 0f)) * vec3<f32>(1.25f, 0.9f, 0.7f));
duCol[1i] = vec3<f32>(1f, 0.2f, 0.34f);
param_95 = max(mix(vec3(dot(_e411, vec3<f32>(0.333f, 0.333f, 0.333f))), _e411, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
param_96 = 0.025f;
let _e428 = hueShift_f((&param_95), (&param_96));
duCol[2i] = (max(_e428, vec3<f32>(0f, 0f, 0f)) * vec3<f32>(0.85f, 0.7f, 0.95f));
param_97 = max(mix(vec3(dot(_e414, vec3<f32>(0.333f, 0.333f, 0.333f))), _e414, vec3<f32>(2f, 2f, 2f)), vec3<f32>(0f, 0f, 0f));
param_98 = 0.045f;
let _e436 = hueShift_f((&param_97), (&param_98));
duCol[3i] = (max(_e436, vec3<f32>(0f, 0f, 0f)) * 0.8f);
let _e442 = given.uOwn[5i];
if (_e442 > 0f) {
let _e444 = duCol[0i];
let _e447 = vec3(_e442);
duCol[0i] = mix(_e444, ((_e408 * _e408) * 1.2f), _e447);
let _e449 = duCol[1i];
let _e452 = given.uKind[3i];
duCol[1i] = mix(_e449, ((_e452 * _e452) * 1.1f), _e447);
let _e456 = duCol[2i];
duCol[2i] = mix(_e456, (_e411 * _e411), _e447);
let _e459 = duCol[3i];
duCol[3i] = mix(_e459, (_e414 * _e414), _e447);
}
let _e463 = given.uTime;
let _e466 = (0.1f * sin((_e463 * 0.021f)));
duSunX = (0.16f + _e466);
let _e469 = given.uVar;
if (_e469 < 0.5f) {
duSunE = -0.03f;
duDisc = 0f;
let _e473 = given.uOwn[0i];
if (_e473 > 0f) {
let _e476 = duSunE;
duSunE = (_e476 + (0.21f * _e473));
duDisc = _e473;
let _e479 = duSunX;
duSunX = (_e479 - (0.14f * _e473));
}
if (_e473 < 0f) {
let _e483 = duSunE;
duSunE = (_e483 - (0.36f * _e473));
}
let _e485 = (*p_8);
param_99 = _e485;
param_100 = -0.2f;
let _e486 = duView_f((&param_99), (&param_100));
phi_4185_ = _e486;
} else {
let _e489 = given.uOwn[0i];
let _e490 = min(_e489, 0f);
duSunE = (0.13f - (0.14f * _e490));
duDisc = (1f + _e490);
duSunX = (-0.1f + _e466);
let _e497 = given.uOwn[7i];
let _e498 = max(_e497, 0f);
phi_4179_ = 15f;
if (_e497 < 0f) {
phi_4179_ = (15f * exp2((1.7f * _e497)));
}
let _e504 = phi_4179_;
let _e505 = (*p_8);
let _e509 = ((dot(_e505, vec2<f32>(0.9553365f, 0.29552022f)) * _e504) + (_e463 * 0.02f));
let _e510 = floor(_e509);
let _e511 = fract(_e509);
let _e512 = (_e511 - 0.5f);
let _e524 = (*p_8);
let _e529 = (_e524 - (((vec2<f32>(0.9553365f, 0.29552022f) * ((_e512 * (2.4f + (0.6f * sin((_e510 * 1.7f))))) + (0.35f * sin(((_e510 * 2.4f) + (_e463 * 0.11f)))))) / vec2(_e504)) * 1f));
let _e534 = sqrt(max((1f - ((4f * _e512) * _e512)), 0f));
let _e535 = (_e498 > 0f);
phi_4184_ = 1f;
phi_4181_ = _e534;
phi_4180_ = _e529;
if _e535 {
let _e536 = (*p_8);
g_1 = ((_e536 * 7f) + vec2<f32>((0.02f * _e463), 60f));
let _e542 = g_1[1u];
let _e543 = floor(_e542);
let _e550 = g_1[0u];
g_1[0u] = (_e550 + (0.5f * (_e543 - (floor((_e543 / 2f)) * 2f))));
let _e552 = g_1;
let _e554 = (fract(_e552) - vec2<f32>(0.5f, 0.5f));
let _e555 = length(_e554);
let _e561 = (*p_8);
let _e572 = smoothstep(0.49f, 0.45f, _e555);
phi_4184_ = (1f - _e498);
phi_4181_ = mix(_e534, (((0.2f + (1.15f * sqrt(max((1f - ((4.2f * _e555) * _e555)), 0f)))) * (0.06f + (0.94f * _e572))) - (1.12f * (1f - _e572))), _e498);
phi_4180_ = mix(_e529, ((_e561 * 0.8f) - (_e554 * (0.42f + ((1.1f * _e555) * _e555)))), vec2(_e498));
}
let _e582 = phi_4184_;
let _e584 = phi_4181_;
let _e586 = phi_4180_;
param_101 = (_e586 * 0.92f);
param_102 = -0.17f;
let _e588 = duView_f((&param_101), (&param_102));
let _e591 = (_e588 * (0.62f + (0.5f * _e584)));
phi_4182_ = _e591;
if _e535 {
let _e593 = (*p_8)[0u];
let _e598 = (*p_8)[1u];
c_7 = vec2<f32>(((_e593 * 7f) + (0.02f * _e463)), ((_e598 * 7f) + 60f));
let _e603 = c_7[1u];
let _e604 = floor(_e603);
let _e611 = c_7[0u];
c_7[0u] = (_e611 + (0.5f * (_e604 - (floor((_e604 / 2f)) * 2f))));
let _e614 = c_7;
phi_4182_ = (_e591 * (1f - ((0.9f * _e498) * smoothstep(0.44f, 0.48f, length((fract(_e614) - vec2<f32>(0.5f, 0.5f)))))));
}
let _e623 = phi_4182_;
let _e637 = given.uLevel;
phi_4185_ = ((_e623 + ((((_e623 * 1.4f) * smoothstep(0.1f, 0f, abs((_e511 - 0.8f)))) * 0.35f) * _e582)) + (((vec3<f32>(0.02f, 0.025f, 0.035f) * smoothstep(0.06f, 0f, abs((_e511 + -0.13999999f)))) * (0.3f + _e637)) * _e582));
}
let _e643 = phi_4185_;
let _e646 = given.uOwn[1i];
phi_4186_ = _e643;
if (_e646 < 0f) {
param_103 = _e355;
let _e648 = duReeds_f((&param_103));
r_2 = _e648;
let _e651 = r_2[0u];
let _e657 = r_2[1u];
let _e659 = r_2[0u];
let _e662 = (*p_8)[0u];
param_104 = _e662;
param_105 = 0.04f;
let _e663 = duAir_f((&param_104), (&param_105));
let _e665 = duCol[0i];
let _e667 = duLv[0i];
phi_4186_ = ((_e643 * (1f + ((_e646 * 0.965f) * _e651))) + (((_e663 * 0.025f) + ((_e665 * 0.015f) * _e667)) * ((-(_e646) * _e657) * _e659)));
}
let _e673 = phi_4186_;
phi_4187_ = _e673;
if _e362 {
let _e678 = at[1u];
let _e679 = fwidth(_e678);
let _e682 = middle;
phi_4187_ = (_e673 * mix(1f, ((1.5f * smoothstep((_e679 * 44f), (_e679 * -44f), ((length(((_e355 - _e682) * 44f)) - 0.12f) - (0.4f * sqrt(clamp(dot(_e673, vec3<f32>(0.35f, 0.45f, 0.2f)), 0f, 1f)))))) + 0.02f), _e361));
}
let _e695 = phi_4187_;
let _e696 = (*p_8);
let _e697 = (*p_8);
param_106 = (_e695 * (1f - (0.3f * dot(_e696, _e697))));
let _e702 = screenOf_f((&param_106));
let _e706 = clamp(mix(vec3(dot(_e702, vec3<f32>(0.3f, 0.5f, 0.2f))), _e702, vec3<f32>(1.3f, 1.3f, 1.3f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
return mix(_e706, ((_e706 * _e706) * (vec3<f32>(3f, 3f, 3f) - (_e706 * 2f))), vec3<f32>(0.6f, 0.6f, 0.6f));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_107: f32;
var phi_4188_: f32;
let _e338 = given.uStand[0u];
param_107 = _e338;
let _e339 = rot_f((&param_107));
let _e340 = (*p_9);
(*p_9) = (_e339 * _e340);
let _e344 = given.uBend[0u];
if (_e344 > 1.5f) {
let _e346 = (6.2831855f / _e344);
let _e347 = (*p_9);
let _e348 = length(_e347);
if (_e348 > 0.00001f) {
let _e351 = (*p_9)[1u];
let _e353 = (*p_9)[0u];
phi_4188_ = atan2(_e351, _e353);
} else {
phi_4188_ = 0f;
}
let _e356 = phi_4188_;
let _e363 = abs(((_e356 - (floor((_e356 / _e346)) * _e346)) - (3.1415927f / _e344)));
(*p_9) = (vec2<f32>(cos(_e363), sin(_e363)) * _e348);
}
let _e370 = given.uBend[1u];
let _e372 = (*p_9);
let _e373 = (*p_9);
let _e378 = (*p_9);
(*p_9) = (_e378 * max(0.2f, (1f + ((0.55f * _e370) * dot(_e372, _e373)))));
let _e382 = given.uBend[2u];
let _e385 = (*p_9)[1u];
let _e388 = given.uTime;
let _e392 = (*p_9)[1u];
let _e400 = (*p_9)[0u];
let _e405 = (*p_9)[0u];
let _e414 = (*p_9);
(*p_9) = (_e414 + (vec2<f32>((sin(((_e385 * 9f) + (_e388 * 0.53f))) + (0.6f * sin(((_e392 * 21f) - (_e388 * 0.71f))))), (sin(((_e400 * 8f) - (_e388 * 0.47f))) + (0.6f * sin(((_e405 * 19f) + (_e388 * 0.67f)))))) * (0.02f * _e382)));
let _e416 = (*p_9);
let _e419 = given.uStand[3u];
let _e423 = given.uStand;
return ((_e416 / vec2(_e419)) + _e423.yz);
}
fn main_1() {
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec3<f32>;
var param_111: vec2<f32>;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: vec2<f32>;
var phi_4104_: vec2<f32>;
var phi_4105_: vec3<f32>;
let _e343 = gl_FragCoord_1[0u];
let _e346 = given.uRes[1u];
let _e348 = gl_FragCoord_1[1u];
let _e350 = gl_FragCoord_1;
let _e355 = vec4<f32>(_e343, (_e346 - _e348), _e350.z, _e350.w).xy;
let _e357 = given.uRes;
let _e361 = ((_e355 - (_e357 * 0.5f)) / vec2(_e346));
let _e363 = given.uSize;
let _e366 = (_e361 / vec2((0.5f + _e363)));
let _e368 = given.uWorld;
let _e369 = (_e368 > 0.5f);
phi_4104_ = _e366;
if _e369 {
param_108 = _e366;
let _e370 = worldStand_f((&param_108));
phi_4104_ = _e370;
}
let _e372 = phi_4104_;
param_109 = _e372;
let _e373 = render_f((&param_109));
let _e374 = max(_e373, vec3<f32>(0f, 0f, 0f));
phi_4105_ = _e374;
if _e369 {
param_110 = _e374;
param_111 = _e361;
let _e375 = worldColour_f((&param_110), (&param_111));
phi_4105_ = _e375;
}
let _e377 = phi_4105_;
param_112 = _e377;
let _e379 = given.uHue;
param_113 = _e379;
let _e380 = hueShift_f((&param_112), (&param_113));
param_114 = _e380;
let _e381 = grade_f((&param_114));
let _e383 = given.uTime;
param_115 = (_e355 + vec2((fract(_e383) * 91.7f)));
let _e388 = hash21_f((&param_115));
let _e393 = clamp((_e381 + vec3(((_e388 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e393.x, _e393.y, _e393.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
