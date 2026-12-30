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
var<private> gLv: array<f32, 5>;
var<private> gR: f32;
var<private> gSpin: mat3x3<f32>;
var<private> gDye: f32;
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
var phi_4608_: bool;
let _e339 = given.uCalm;
let _e340 = (_e339 <= 0f);
phi_4608_ = _e340;
if _e340 {
let _e342 = given.uPull;
phi_4608_ = (_e342 <= 0f);
}
let _e345 = phi_4608_;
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
var phi_5235_: f32;
var phi_5236_: vec3<f32>;
var phi_5237_: f32;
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
phi_5235_ = _e359;
if (_e362 > 0f) {
let _e364 = (*c_5);
(*c_5) = max((_e364 + vec3((_e362 * (1f - (2f * min(_e359, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e372 = (*c_5);
param_3 = _e372;
let _e373 = worldLight_f((&param_3));
phi_5235_ = _e373;
}
let _e375 = phi_5235_;
let _e377 = given.uToned;
if (_e377 > 0f) {
let _e379 = clamp(_e375, 0f, 1f);
if (_e379 < 0.5f) {
let _e383 = given.uTones[0i];
let _e386 = given.uTones[1i];
phi_5236_ = mix(_e383, _e386, vec3(smoothstep(0f, 0.5f, _e379)));
} else {
let _e392 = given.uTones[1i];
let _e395 = given.uTones[2i];
phi_5236_ = mix(_e392, _e395, vec3(smoothstep(0.5f, 1f, _e379)));
}
let _e400 = phi_5236_;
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
phi_5237_ = mix(1f, (1f - _e425), -(_e427));
} else {
phi_5237_ = mix(1f, _e425, _e427);
}
let _e434 = phi_5237_;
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
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e335 = (*a);
let _e336 = cos(_e335);
let _e337 = (*a);
let _e338 = sin(_e337);
return mat2x2<f32>(vec2<f32>(_e336, -(_e338)), vec2<f32>(_e338, _e336));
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
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_4784_: f32;
var phi_4783_: f32;
var phi_4782_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4784_ = 0.5f;
phi_4783_ = 0f;
phi_4782_ = 0i;
loop {
let _e338 = phi_4784_;
let _e340 = phi_4783_;
let _e342 = phi_4782_;
local = _e340;
if (_e342 < 5i) {
let _e344 = (*p_3);
param_9 = _e344;
let _e345 = noise_f((&param_9));
param_10 = 0.5f;
let _e348 = rot_f((&param_10));
let _e349 = (*p_3);
(*p_3) = (((_e348 * _e349) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e338 * 0.5f);
local_2 = (_e340 + (_e338 * _e345));
continue;
} else {
break;
}
continuing {
let _e359 = local_1;
phi_4784_ = _e359;
let _e362 = local_2;
phi_4783_ = _e362;
phi_4782_ = (_e342 + 1i);
}
}
let _e356 = local;
return _e356;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_446_: bool;
var phi_453_: bool;
var phi_460_: bool;
let _e336 = (*uv)[0u];
let _e337 = (_e336 < 0f);
phi_446_ = _e337;
if !(_e337) {
let _e339 = (*uv)[0u];
phi_446_ = (_e339 > 1f);
}
let _e342 = phi_446_;
phi_453_ = _e342;
if !(_e342) {
let _e345 = (*uv)[1u];
phi_453_ = (_e345 < 0f);
}
let _e348 = phi_453_;
phi_460_ = _e348;
if !(_e348) {
let _e351 = (*uv)[1u];
phi_460_ = (_e351 > 1f);
}
let _e354 = phi_460_;
if _e354 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e355 = (*uv);
let _e356 = textureSample(uMapT, uMapS, _e355);
return _e356;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e335 = (*x);
let _e337 = (clamp(_e335, 0f, 1f) * 15f);
let _e339 = i32(floor(_e337));
let _e342 = given.uBands[_e339];
let _e347 = given.uBands[min((_e339 + 1i), 15i)];
return mix(_e342, _e347, fract(_e337));
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e336 = (*c_6);
let _e339 = (*c_6);
let _e340 = (*k);
return max(mix(vec3(dot(_e336, vec3<f32>(0.33f, 0.33f, 0.33f))), _e339, vec3(_e340)), vec3<f32>(0f, 0f, 0f));
}
fn stage_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e339 = given.uKind[0i];
let _e343 = given.uKind[1i];
let _e347 = given.uOwn[1i];
if (_e347 > 0f) {
let _e351 = (*p_4)[1u];
let _e359 = (*p_4);
let _e364 = (*p_4);
param_11 = (_e364 * 2f);
let _e366 = noise_f((&param_11));
return ((mix(vec3<f32>(1f, 0.97f, 0.92f), (_e339 * 1.15f), vec3((0.16f + (0.2f * clamp((_e351 + 0.5f), 0f, 1f))))) * _e347) * ((1.15f - (0.45f * length((_e359 - vec2<f32>(-0.2f, 0.15f))))) + (0.12f * _e366)));
}
let _e375 = (*p_4)[1u];
let _e376 = (*p_4);
param_12 = ((_e376 * vec2<f32>(1.4f, 5f)) + vec2<f32>(3f, 3f));
let _e379 = noise_f((&param_12));
return (mix((((_e343 * _e343) * 0.85f) + vec3<f32>(0.02f, 0.02f, 0.02f)), ((_e339 * _e339) * 0.5f), vec3(smoothstep(-0.45f, 0.5f, (_e375 + (0.12f * (_e379 - 0.5f)))))) * -(_e347));
}
fn dotsOn_f(d: ptr<function, vec3<f32>>, n: ptr<function, f32>) -> vec3<f32> {
let _e337 = (*d)[1u];
let _e341 = ((asin(clamp(_e337, -1f, 1f)) * 0.31830987f) + 0.5f);
let _e342 = (*n);
let _e344 = floor((_e341 * _e342));
let _e346 = (*n);
let _e350 = (*n);
let _e352 = cos(((((_e344 + 0.5f) / _e346) - 0.5f) * 3.1415927f));
let _e356 = max(floor((((2f * _e350) * _e352) + 0.5f)), 1f);
let _e358 = (*d)[2u];
let _e360 = (*d)[0u];
let _e371 = ((((atan2(_e358, (_e360 + 0.000001f)) * 0.15915494f) + 0.5f) * _e356) + (0.5f * (_e344 - (floor((_e344 / 2f)) * 2f))));
let _e372 = floor(_e371);
let _e378 = (*n);
let _e383 = (*n);
let _e387 = (*n);
return vec3<f32>(((length(vec2<f32>((((((_e371 - _e372) - 0.5f) * 6.2831855f) * _e352) / _e356), (((((_e341 * _e378) - _e344) - 0.5f) * 3.1415927f) / _e383))) * _e387) * 0.31830987f), _e344, (_e372 - (floor((_e372 / _e356)) * _e356)));
}
fn hash31_f(p_5: ptr<function, vec3<f32>>) -> f32 {
let _e335 = (*p_5);
(*p_5) = fract((_e335 * 0.1031f));
let _e338 = (*p_5);
let _e339 = (*p_5);
let _e343 = (*p_5);
(*p_5) = (_e343 + vec3(dot(_e338, (_e339.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e347 = (*p_5)[0u];
let _e349 = (*p_5)[1u];
let _e352 = (*p_5)[2u];
return fract(((_e347 + _e349) * _e352));
}
fn noise_ff(p_6: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
let _e344 = (*p_6);
let _e345 = floor(_e344);
let _e346 = (*p_6);
let _e347 = fract(_e346);
f_1 = ((_e347 * _e347) * (vec3<f32>(3f, 3f, 3f) - (_e347 * 2f)));
param_13 = _e345;
let _e352 = hash31_f((&param_13));
param_14 = (_e345 + vec3<f32>(1f, 0f, 0f));
let _e354 = hash31_f((&param_14));
let _e356 = f_1[0u];
param_15 = (_e345 + vec3<f32>(0f, 1f, 0f));
let _e359 = hash31_f((&param_15));
param_16 = (_e345 + vec3<f32>(1f, 1f, 0f));
let _e361 = hash31_f((&param_16));
let _e362 = f_1[0u];
let _e365 = f_1[1u];
param_17 = (_e345 + vec3<f32>(0f, 0f, 1f));
let _e368 = hash31_f((&param_17));
param_18 = (_e345 + vec3<f32>(1f, 0f, 1f));
let _e370 = hash31_f((&param_18));
let _e371 = f_1[0u];
param_19 = (_e345 + vec3<f32>(0f, 1f, 1f));
let _e374 = hash31_f((&param_19));
param_20 = (_e345 + vec3<f32>(1f, 1f, 1f));
let _e376 = hash31_f((&param_20));
let _e377 = f_1[0u];
let _e379 = f_1[1u];
let _e382 = f_1[2u];
return mix(mix(mix(_e352, _e354, _e356), mix(_e359, _e361, _e362), _e365), mix(mix(_e368, _e370, _e371), mix(_e374, _e376, _e377), _e379), _e382);
}
fn skein_f(d_1: ptr<function, vec3<f32>>) -> vec2<f32> {
var ax: array<vec3<f32>, 4>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var phi_4800_: f32;
var phi_4799_: f32;
var phi_4798_: f32;
var phi_4797_: i32;
var phi_4804_: f32;
var phi_4803_: f32;
var phi_4802_: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
ax = array<vec3<f32>, 4>(vec3<f32>(0.8f, 0.6f, 0f), vec3<f32>(-0.48f, 0.36f, 0.8f), vec3<f32>(-0.2f, 0.45f, -0.87f), vec3<f32>(0.4f, -0.85f, 0.34f));
phi_4800_ = 9f;
phi_4799_ = 0f;
phi_4798_ = 0f;
phi_4797_ = 0i;
loop {
let _e339 = phi_4800_;
let _e341 = phi_4799_;
let _e343 = phi_4798_;
let _e345 = phi_4797_;
local_3 = _e343;
local_4 = _e341;
if (_e345 < 4i) {
let _e347 = (*d_1);
let _e349 = ax[_e345];
let _e350 = dot(_e347, _e349);
let _e352 = (*d_1);
let _e354 = f32(_e345);
param_21 = ((_e352 * 2f) + vec3((_e354 * 9f)));
let _e358 = noise_ff((&param_21));
let _e360 = (abs(_e350) - (0.12f * _e358));
phi_4804_ = _e339;
phi_4803_ = _e341;
phi_4802_ = _e343;
if (_e360 < _e339) {
phi_4804_ = _e360;
phi_4803_ = _e354;
phi_4802_ = _e350;
}
let _e363 = phi_4804_;
let _e365 = phi_4803_;
let _e367 = phi_4802_;
local_5 = _e363;
local_6 = _e365;
local_7 = _e367;
continue;
} else {
break;
}
continuing {
let _e383 = local_5;
phi_4800_ = _e383;
let _e386 = local_6;
phi_4799_ = _e386;
let _e389 = local_7;
phi_4798_ = _e389;
phi_4797_ = (_e345 + 1i);
}
}
let _e370 = local_3;
let _e372 = (*d_1);
param_22 = (_e372 * 4f);
let _e374 = noise_ff((&param_22));
let _e379 = local_4;
return vec2<f32>(sin(((_e370 * 70f) + (2.2f * _e374))), _e379);
}
fn fire_f(x_1: ptr<function, f32>, hue: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_4792_: vec3<f32>;
let _e336 = (*x_1);
(*x_1) = clamp(_e336, 0f, 1f);
let _e338 = (*x_1);
if (_e338 < 0.6f) {
let _e340 = (*hue);
let _e341 = (*hue);
let _e344 = (*hue);
let _e345 = (*x_1);
phi_4792_ = mix(((_e340 * _e341) * 0.22f), _e344, vec3((_e345 * 1.6666666f)));
} else {
let _e349 = (*hue);
let _e350 = (*hue);
let _e352 = (*x_1);
phi_4792_ = mix(_e349, mix(_e350, vec3<f32>(1f, 0.95f, 0.85f), vec3<f32>(0.7f, 0.7f, 0.7f)), vec3(((_e352 - 0.6f) * 2.5f)));
}
let _e358 = phi_4792_;
return _e358;
}
fn fbm_ff(p_7: ptr<function, vec3<f32>>) -> f32 {
var param_23: vec3<f32>;
var phi_4787_: f32;
var phi_4786_: f32;
var phi_4785_: i32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
phi_4787_ = 0.5f;
phi_4786_ = 0f;
phi_4785_ = 0i;
loop {
let _e337 = phi_4787_;
let _e339 = phi_4786_;
let _e341 = phi_4785_;
local_8 = _e339;
if (_e341 < 4i) {
let _e343 = (*p_7);
param_23 = _e343;
let _e344 = noise_ff((&param_23));
let _e347 = (*p_7);
(*p_7) = ((_e347 * 2.03f) + vec3<f32>(3.7f, 3.7f, 3.7f));
local_9 = (_e337 * 0.5f);
local_10 = (_e339 + (_e337 * _e344));
continue;
} else {
break;
}
continuing {
let _e356 = local_9;
phi_4787_ = _e356;
let _e359 = local_10;
phi_4786_ = _e359;
phi_4785_ = (_e341 + 1i);
}
}
let _e353 = local_8;
return _e353;
}
fn spot_f(k_1: ptr<function, i32>) -> vec3<f32> {
let _e335 = (*k_1);
let _e336 = f32(_e335);
let _e338 = ((_e336 * 2.4f) + 0.5f);
return normalize(vec3<f32>(cos(_e338), (0.55f * sin(((_e336 * 1.7f) + 0.3f))), sin(_e338)));
}
fn lift_f(d_2: ptr<function, vec3<f32>>) -> f32 {
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: i32;
var param_27: vec3<f32>;
var phi_4789_: f32;
var phi_4788_: i32;
var local_11: f32;
var phi_4790_: f32;
var phi_4791_: f32;
var local_12: f32;
var local_13: f32;
let _e340 = given.uLow;
let _e343 = (*d_2);
let _e346 = given.uTime;
param_24 = ((_e343 * 1.9f) + vec3<f32>(0f, (_e346 * 0.06f), 0f));
let _e350 = noise_ff((&param_24));
let _e353 = (*d_2);
param_25 = ((_e353 * 6f) + vec3<f32>(3f, (_e346 * -0.1f), 1f));
let _e359 = noise_ff((&param_25));
let _e361 = given.uMid;
let _e367 = (_e359 * _e359);
let _e369 = given.uHigh;
phi_4789_ = ((((0.05f + (0.1f * _e340)) * (_e350 - 0.5f)) + ((0.02f + (0.06f * _e361)) * (_e359 - 0.5f))) + (((_e369 * 0.2f) * _e367) * _e367));
phi_4788_ = 0i;
loop {
let _e375 = phi_4789_;
let _e377 = phi_4788_;
local_11 = _e375;
local_13 = _e375;
if (_e377 < 5i) {
let _e379 = (*d_2);
param_26 = _e377;
let _e380 = spot_f((&param_26));
let _e382 = max(dot(_e379, _e380), 0f);
let _e383 = (_e382 * _e382);
let _e384 = (_e383 * _e383);
let _e386 = gLv[_e377];
local_12 = (_e375 + (((0.1f * _e386) * _e384) * _e384));
continue;
} else {
break;
}
continuing {
let _e426 = local_12;
phi_4789_ = _e426;
phi_4788_ = (_e377 + 1i);
}
}
let _e394 = given.uOwn[2i];
let _e431 = local_13;
phi_4790_ = _e431;
if (_e394 < 0f) {
let _e399 = local_11;
phi_4790_ = (_e399 * (1f + (0.97f * _e394)));
}
let _e402 = phi_4790_;
phi_4791_ = _e402;
if (_e394 > 0f) {
let _e404 = (*d_2);
param_27 = ((_e404 * 8.5f) + vec3<f32>(7f, 2f, (_e346 * 0.05f)));
let _e409 = noise_ff((&param_27));
let _e410 = (_e409 * _e409);
phi_4791_ = (_e402 + ((_e394 * (0.75f + (0.5f * _e361))) * ((((0.52f * _e410) * _e410) + ((0.1f * _e367) * _e367)) - 0.05f)));
}
let _e423 = phi_4791_;
return _e423;
}
fn map_f(p_8: ptr<function, vec3<f32>>) -> f32 {
var param_28: vec3<f32>;
let _e336 = (*p_8);
let _e337 = length(_e336);
let _e338 = gR;
let _e340 = gSpin;
let _e341 = (*p_8);
param_28 = (_e340 * (_e341 / vec3(_e337)));
let _e345 = lift_f((&param_28));
let _e349 = given.uOwn[2i];
return (((_e337 - _e338) - _e345) * (0.5f - (0.16f * max(_e349, 0f))));
}
fn hueAt_f(d_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_29: i32;
var param_30: vec3<f32>;
var param_31: f32;
var param_32: vec3<f32>;
var param_33: f32;
var phi_4795_: vec3<f32>;
var phi_4796_: f32;
var phi_4794_: vec3<f32>;
var phi_4793_: i32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: vec3<f32>;
let _e341 = given.uTone;
let _e344 = (mix(vec3<f32>(1f, 0.3f, 0.04f), vec3<f32>(1f, 0.55f, 0.2f), vec3(_e341)) * 0.12f);
let _e345 = gDye;
phi_4795_ = _e344;
if (_e345 > 0f) {
let _e349 = given.uKind[0i];
let _e352 = given.uKind[1i];
let _e354 = (*d_3)[1u];
let _e356 = (*d_3)[0u];
let _e363 = gDye;
phi_4795_ = mix(_e344, (mix(_e349, _e352, vec3(smoothstep(-0.6f, 0.6f, (_e354 + (0.4f * _e356))))) * 0.12f), vec3(_e363));
}
let _e367 = phi_4795_;
phi_4796_ = 0.12f;
phi_4794_ = _e367;
phi_4793_ = 0i;
loop {
let _e369 = phi_4796_;
let _e371 = phi_4794_;
let _e373 = phi_4793_;
local_14 = _e369;
local_15 = _e369;
local_16 = _e369;
local_17 = _e371;
if (_e373 < 5i) {
let _e375 = (*d_3);
param_29 = _e373;
let _e376 = spot_f((&param_29));
let _e378 = max(dot(_e375, _e376), 0f);
let _e380 = gLv[_e373];
let _e384 = (_e380 * (0.02f + ((_e378 * _e378) * _e378)));
let _e387 = given.uKind[_e373];
param_30 = _e387;
param_31 = 1.8f;
let _e388 = rich_f((&param_30), (&param_31));
local_18 = (_e369 + _e384);
local_19 = (_e371 + (_e388 * _e384));
continue;
} else {
break;
}
continuing {
let _e410 = local_18;
phi_4796_ = _e410;
let _e413 = local_19;
phi_4794_ = _e413;
phi_4793_ = (_e373 + 1i);
}
}
let _e394 = local_14;
let _e396 = local_15;
let _e398 = local_16;
let _e401 = local_17;
let _e403 = gDye;
param_32 = (_e401 / vec3<f32>(_e394, _e396, _e398));
param_33 = (1.5f - (0.4f * _e403));
let _e406 = rich_f((&param_32), (&param_33));
return _e406;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var pWas: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var pl: vec2<f32>;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var d3_: vec3<f32>;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: vec2<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var k_2: vec2<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var k_3: vec3<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec2<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: vec2<f32>;
var c_7: vec3<f32>;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: vec3<f32>;
var uv_1: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec3<f32>;
var phi_4900_: f32;
var phi_5102_: f32;
var phi_4899_: f32;
var phi_4805_: f32;
var phi_1277_: bool;
var phi_4807_: f32;
var phi_4806_: i32;
var phi_4809_: f32;
var phi_4812_: f32;
var phi_4810_: f32;
var phi_4808_: f32;
var phi_4814_: f32;
var phi_4813_: f32;
var phi_4815_: vec3<f32>;
var phi_4816_: vec3<f32>;
var phi_4817_: vec3<f32>;
var phi_4818_: vec3<f32>;
var phi_4828_: vec3<f32>;
var phi_4819_: f32;
var phi_4942_: vec3<f32>;
var phi_4868_: f32;
var phi_4941_: vec3<f32>;
var phi_4867_: f32;
var phi_4850_: f32;
var phi_4829_: f32;
var phi_4830_: vec3<f32>;
var phi_4835_: f32;
var phi_4832_: f32;
var phi_4836_: f32;
var phi_4838_: f32;
var phi_2405_: bool;
var phi_4840_: f32;
var phi_2481_: bool;
var phi_4870_: f32;
var phi_4917_: f32;
var phi_4924_: f32;
var phi_2566_: bool;
var phi_4878_: f32;
var phi_4875_: f32;
var phi_4876_: f32;
var phi_4874_: f32;
var phi_4921_: f32;
var phi_4958_: f32;
var phi_4919_: vec3<f32>;
var phi_4957_: f32;
var phi_4952_: vec3<f32>;
var phi_2652_: bool;
var phi_4966_: vec3<f32>;
var phi_4967_: vec3<f32>;
var phi_4953_: i32;
var phi_5164_: f32;
var phi_5166_: vec3<f32>;
var phi_5167_: vec3<f32>;
var phi_4965_: vec3<f32>;
var phi_4963_: f32;
var phi_4991_: vec3<f32>;
var phi_4968_: i32;
var phi_5158_: f32;
var phi_5189_: vec3<f32>;
var phi_4987_: vec3<f32>;
var local_20: vec3<f32>;
var phi_4996_: vec3<f32>;
var phi_4994_: vec3<f32>;
var phi_5040_: vec3<f32>;
var phi_5039_: vec3<f32>;
var phi_5038_: vec3<f32>;
var phi_5041_: vec3<f32>;
var phi_4997_: i32;
var phi_5134_: vec3<f32>;
var phi_5136_: f32;
var phi_5150_: vec3<f32>;
var phi_5153_: vec3<f32>;
var phi_5209_: vec3<f32>;
var phi_5037_: vec3<f32>;
var phi_3724_: bool;
var phi_3734_: bool;
var phi_3743_: bool;
var phi_5032_: vec3<f32>;
var phi_5043_: vec3<f32>;
var phi_5044_: vec3<f32>;
var phi_5131_: vec3<f32>;
var phi_5132_: vec3<f32>;
var phi_5045_: i32;
var phi_5130_: vec3<f32>;
var phi_5133_: vec3<f32>;
var local_21: f32;
var local_22: f32;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
var local_30: vec3<f32>;
let _e417 = given.uVar;
let _e418 = (_e417 > 0.5f);
let _e421 = given.uOwn[0i];
let _e425 = given.uOwn[1i];
let _e430 = given.uOwn[2i];
let _e431 = abs(_e430);
let _e435 = given.uOwn[3i];
let _e440 = given.uOwn[4i];
let _e441 = abs(_e440);
let _e445 = given.uOwn[5i];
let _e450 = given.uOwn[6i];
let _e455 = given.uOwn[7i];
gDye = min((2f * (((((((abs(_e421) + abs(_e425)) + _e431) + abs(_e435)) + _e441) + abs(_e445)) + abs(_e450)) + abs(_e455))), 1f);
let _e460 = max(_e425, 0f);
let _e461 = (*p_9);
pWas = _e461;
phi_5102_ = 0f;
phi_4899_ = 0f;
if (_e445 > 0f) {
let _e464 = (-0.8f + (0.63f * _e445));
let _e466 = (*p_9)[1u];
let _e468 = max((_e464 - _e466), 0f);
phi_4900_ = 0f;
if (_e468 > 0f) {
let _e470 = (0.04f + _e468);
let _e473 = clamp((_e468 * 9f), 0f, 1f);
let _e475 = (*p_9)[0u];
let _e479 = given.uTime;
let _e480 = (_e479 * 0.5f);
param_34 = vec2<f32>((_e475 * 3f), ((6f / _e470) + (_e480 - (floor((_e480 / 1024f)) * 1024f))));
let _e487 = noise_f((&param_34));
let _e488 = (*p_9)[0u];
let _e494 = (_e479 * 0.7f);
param_35 = vec2<f32>(((_e488 * 9f) * (0.4f + (_e468 * 3f))), ((14f / _e470) - (_e494 - (floor((_e494 / 1024f)) * 1024f))));
let _e501 = noise_f((&param_35));
let _e508 = given.uLow;
(*p_9)[1u] = ((_e464 + (_e468 * 0.9f)) + ((_e473 * ((0.05f + (0.05f * _e508)) + (0.16f * _e468))) * ((_e487 + (0.6f * _e501)) - 0.8f)));
let _e518 = (*p_9)[0u];
let _e521 = (_e479 * 0.6f);
param_36 = vec2<f32>((_e518 * 14f), ((11f / _e470) + (_e521 - (floor((_e521 / 1024f)) * 1024f))));
let _e528 = noise_f((&param_36));
let _e531 = (*p_9)[0u];
(*p_9)[0u] = (_e531 + (((_e473 * 0.22f) * _e468) * (_e528 - 0.5f)));
phi_4900_ = 1f;
}
let _e534 = phi_4900_;
phi_5102_ = _e468;
phi_4899_ = _e534;
}
let _e536 = phi_5102_;
let _e538 = phi_4899_;
let _e540 = given.uDrone;
let _e542 = given.uPad;
let _e544 = given.uTexture;
let _e546 = given.uPhrase;
let _e548 = given.uHits;
gLv = array<f32, 5>(_e540, _e542, _e544, _e546, _e548);
if _e418 {
phi_4805_ = 0.62f;
} else {
let _e551 = given.uLow;
let _e555 = given.uTime;
phi_4805_ = ((0.6f + (0.2f * _e551)) + (0.03f * sin((_e555 * 0.5f))));
}
let _e561 = phi_4805_;
gR = _e561;
let _e562 = !(_e418);
phi_1277_ = _e562;
if _e562 {
phi_1277_ = (_e430 > 0f);
}
let _e565 = phi_1277_;
if _e565 {
let _e568 = gR;
gR = (_e568 * (1f - (0.27f * _e430)));
}
let _e570 = (_e421 < 0f);
if _e570 {
let _e573 = gR;
gR = (_e573 * (1f + (0.16f * _e421)));
}
let _e575 = (_e455 > 0f);
if _e575 {
let _e578 = gR;
gR = (_e578 * (1f - (0.4f * _e455)));
}
let _e581 = given.uTime;
let _e582 = (_e581 * 0.05f);
let _e584 = given.uTravel;
let _e586 = (_e582 + (_e584 * 0.03f));
let _e587 = cos(_e586);
let _e588 = sin(_e586);
gSpin = mat3x3<f32>(vec3<f32>(_e587, 0f, _e588), vec3<f32>(0f, 1f, 0f), vec3<f32>(-(_e588), 0f, _e587));
let _e593 = (_e581 * 0.04f);
let _e596 = vec3<f32>(0f, (0.25f * sin(_e593)), -3.4f);
let _e597 = sin(_e582);
let _e601 = normalize((vec3<f32>((0.12f * _e597), 0f, 0f) - _e596));
let _e603 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e601));
let _e604 = cross(_e601, _e603);
let _e607 = (*p_9)[0u];
let _e611 = (*p_9)[1u];
let _e614 = normalize((((_e601 * 1.5f) + (_e603 * _e607)) + (_e604 * _e611)));
let _e616 = -(dot(_e596, _e614));
let _e618 = (_e596 + (_e614 * _e616));
let _e619 = length(_e618);
let _e622 = vec2<f32>(dot(_e618, _e603), dot(_e618, _e604));
pl = _e622;
let _e623 = gSpin;
let _e627 = (_e623 * (_e618 / vec3(max(_e619, 0.0001f))));
param_37 = _e627;
let _e628 = hueAt_f((&param_37));
phi_4941_ = vec3<f32>(0f, 0f, 0f);
phi_4867_ = 1f;
phi_4850_ = 1000000000f;
if _e562 {
let _e629 = gR;
let _e633 = ((_e629 + 0.42f) + (0.3f * max(_e430, 0f)));
let _e636 = ((_e633 * _e633) - (_e619 * _e619));
phi_4813_ = 1000000000f;
if (_e636 > 0f) {
let _e638 = sqrt(_e636);
phi_4807_ = (_e616 - _e638);
phi_4806_ = 0i;
phi_4809_ = 1f;
loop {
let _e642 = phi_4807_;
let _e644 = phi_4806_;
let _e646 = phi_4809_;
phi_4812_ = _e642;
phi_4810_ = 1000000000f;
phi_4808_ = _e646;
if (_e644 < 36i) {
param_38 = (_e596 + (_e614 * _e642));
let _e650 = map_f((&param_38));
local_22 = _e650;
if (_e650 < 0.003f) {
phi_4812_ = _e642;
phi_4810_ = _e642;
phi_4808_ = _e650;
break;
}
let _e652 = (_e642 + _e650);
local_21 = _e652;
if (_e652 > (_e616 + _e638)) {
phi_4812_ = _e652;
phi_4810_ = 1000000000f;
phi_4808_ = _e650;
break;
}
continue;
} else {
break;
}
continuing {
let _e2231 = local_21;
phi_4807_ = _e2231;
phi_4806_ = (_e644 + 1i);
let _e2235 = local_22;
phi_4809_ = _e2235;
}
}
let _e656 = phi_4812_;
let _e658 = phi_4810_;
let _e660 = phi_4808_;
phi_4814_ = _e658;
if ((_e660 < 0.02f) && (_e658 > 100000000f)) {
phi_4814_ = _e656;
}
let _e665 = phi_4814_;
phi_4813_ = _e665;
}
let _e667 = phi_4813_;
phi_4942_ = vec3<f32>(0f, 0f, 0f);
phi_4868_ = 1f;
if (_e667 < 100000000f) {
let _e670 = (_e596 + (_e614 * _e667));
param_39 = (_e670 + vec3<f32>(0.006f, -0.006f, -0.006f));
let _e672 = map_f((&param_39));
param_40 = (_e670 + vec3<f32>(-0.006f, -0.006f, 0.006f));
let _e675 = map_f((&param_40));
param_41 = (_e670 + vec3<f32>(-0.006f, 0.006f, -0.006f));
let _e679 = map_f((&param_41));
param_42 = (_e670 + vec3<f32>(0.006f, 0.006f, 0.006f));
let _e683 = map_f((&param_42));
let _e686 = normalize(((((vec3<f32>(0.006f, -0.006f, -0.006f) * _e672) + (vec3<f32>(-0.006f, -0.006f, 0.006f) * _e675)) + (vec3<f32>(-0.006f, 0.006f, -0.006f) * _e679)) + (vec3<f32>(0.006f, 0.006f, 0.006f) * _e683)));
let _e687 = gSpin;
let _e689 = (_e687 * normalize(_e670));
d3_ = _e689;
let _e691 = gR;
param_43 = ((_e689 * 2.7f) - vec3(_e582));
let _e700 = noise_ff((&param_43));
param_44 = (((_e689 * 4.2f) + vec3<f32>(0f, (_e581 * 0.09f), 0f)) + vec3((1.3f * _e700)));
let _e704 = fbm_ff((&param_44));
param_45 = ((_e689 * 9f) + vec3<f32>((_e581 * 0.12f), 0f, 0f));
let _e709 = noise_ff((&param_45));
let _e711 = abs((_e709 - 0.5f));
let _e715 = clamp(dot(_e686, -(_e614)), 0f, 1f);
let _e726 = given.uLevel;
let _e728 = (((((2.3f * (_e704 - 0.27f)) * (0.3f + (_e711 * 1.4f))) + (1.5f * max((length(_e670) - _e691), -0.02f))) + 0.05f) + (0.25f * _e726));
param_46 = _e689;
let _e729 = hueAt_f((&param_46));
param_47 = _e728;
param_48 = _e729;
let _e730 = fire_f((&param_47), (&param_48));
let _e738 = (1f - _e715);
let _e742 = (((_e730 * (0.45f + (0.9f * _e728))) * (0.6f + (0.4f * pow(_e715, 0.5f)))) + ((_e729 * pow(_e738, 2.5f)) * 0.35f));
phi_4815_ = _e742;
if (_e430 < 0f) {
param_49 = ((_e689 * vec3<f32>(2f, 5f, 2f)) + vec3<f32>((_e581 * 0.03f), 0f, 0f));
let _e748 = fbm_ff((&param_49));
let _e749 = (_e748 - 0.5f);
let _e751 = d3_[1u];
let _e753 = d3_[1u];
param_50 = vec2<f32>((_e753 * 4f), 3f);
let _e756 = noise_f((&param_50));
let _e765 = d3_[0u];
let _e767 = d3_[1u];
let _e772 = d3_[2u];
param_51 = vec3<f32>((_e765 * 4f), ((_e767 * 38f) + (6f * _e749)), (_e772 * 4f));
let _e775 = noise_ff((&param_51));
phi_4815_ = mix(_e742, ((mix(((_e729 * _e729) * 0.5f), mix(_e729, vec3<f32>(1f, 0.95f, 0.88f), vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((((0.5f + (0.5f * sin((((_e751 * 15f) + (5f * _e756)) + (3.2f * _e749))))) * 0.75f) + (0.35f * (_e775 - 0.3f))))) * (0.3f + (0.75f * sqrt(_e715)))) * (0.75f + (0.6f * _e726))), vec3(-(_e430)));
}
let _e796 = phi_4815_;
param_52 = (_e689 * 22f);
let _e798 = noise_ff((&param_52));
phi_4816_ = _e796;
if (_e435 > 0f) {
param_53 = (_e689 * 6f);
let _e802 = noise_ff((&param_53));
let _e805 = ((_e689 * 3.3f) + vec3((0.5f * _e802)));
param_54 = (_e805 + vec3<f32>(0f, (_e581 * 0.012f), 0f));
let _e809 = noise_ff((&param_54));
let _e811 = abs((_e809 - 0.5f));
param_55 = ((_e805 * 2.7f) + vec3<f32>(5f, 5f, 5f));
let _e814 = noise_ff((&param_55));
let _e816 = abs((_e814 - 0.5f));
let _e827 = (exp((_e811 * -26f)) + ((0.5f * exp((_e816 * -30f))) * exp((_e811 * -5f))));
param_56 = ((0.2f + (0.42f * _e827)) + (0.2f * _e726));
param_57 = _e729;
let _e843 = fire_f((&param_56), (&param_57));
phi_4816_ = mix(_e796, ((((mix(vec3<f32>(0.045f, 0.04f, 0.042f), (_e729 * 0.08f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.3f + (1.4f * clamp(((dot(_e686, vec3<f32>(-0.5150262f, 0.7210367f, -0.4635236f)) * 0.8f) + 0.2f), 0f, 1f)))) * (0.5f + _e798)) + ((((_e843 * _e827) * _e827) * (0.8f + (1.2f * _e726))) + (((_e729 * _e729) * _e827) * 0.35f))) + ((_e729 * pow(_e738, 3f)) * 0.25f)), vec3(_e435));
}
let _e861 = phi_4816_;
phi_4817_ = _e861;
if (_e435 < 0f) {
let _e864 = smoothstep(-0.25f, 1f, dot(_e686, vec3<f32>(-0.65927607f, 0.53167427f, -0.53167427f)));
let _e867 = given.uKind[0i];
let _e870 = given.uKind[1i];
param_58 = ((_e689 * 2.4f) + vec3<f32>(3f, 3f, 3f));
let _e873 = fbm_ff((&param_58));
let _e883 = given.uKind[3i];
let _e886 = given.uKind[2i];
param_59 = (_e689 * 3f);
let _e888 = noise_ff((&param_59));
let _e899 = mix((mix(mix(_e867, _e870, vec3(smoothstep(0.3f, 0.7f, _e873))), _e729, vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.94f + (0.12f * _e798))), mix(_e883, _e886, vec3(smoothstep(0.35f, 0.95f, (_e715 + (0.25f * (_e888 - 0.5f)))))), vec3((0.4f * (1f - smoothstep(0.35f, 0.9f, _e715)))));
let _e918 = clamp(dot(reflect(_e614, _e686), vec3<f32>(-0.65927607f, 0.53167427f, -0.53167427f)), 0f, 1f);
phi_4817_ = mix(_e861, ((((((_e899 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e899 * 0.6f))) * ((0.07f + (0.1f * _e460)) + ((1.25f * _e864) * _e864))) + (((_e899 * 0.12f) * pow(_e738, 2f)) * (1f + (2f * _e460)))) + ((vec3<f32>(1f, 0.97f, 0.92f) * ((0.5f * pow(_e918, 24f)) + (0.1f * pow(_e918, 4f)))) * (1f - (0.5f * max(-(_e430), 0f))))) * (0.85f + (0.3f * _e726))) + ((_e729 * (0.06f + ((_e728 * _e728) * 0.25f))) * _e726)), vec3(-(_e435)));
}
let _e944 = phi_4817_;
phi_4818_ = _e944;
if (_e450 > 0f) {
param_60 = _e689;
let _e946 = skein_f((&param_60));
k_2 = _e946;
let _e949 = k_2[0u];
let _e950 = k_2[0u];
let _e958 = k_2[1u];
let _e962 = given.uKind[i32(_e958)];
param_61 = (_e689 * 70f);
let _e971 = noise_ff((&param_61));
phi_4818_ = mix(_e944, ((((mix(_e729, _e962, vec3<f32>(0.55f, 0.55f, 0.55f)) * (0.35f + (0.8f * dot(_e944, vec3<f32>(0.33f, 0.33f, 0.33f))))) * (0.22f + (0.9f * mix(0.6f, sqrt(max((1f - (_e949 * _e950)), 0f)), smoothstep(0.05f, 0.4f, _e715))))) * (0.75f + (0.5f * _e971))) * (0.35f + (0.8f * _e715))), vec3(_e450));
}
let _e981 = phi_4818_;
phi_4828_ = _e981;
phi_4819_ = 1f;
if (_e450 < 0f) {
param_62 = _e689;
param_63 = 46f;
let _e983 = dotsOn_f((&param_62), (&param_63));
k_3 = _e983;
let _e987 = (0.25f * clamp((dot(_e981, vec3<f32>(0.4f, 0.4f, 0.4f)) + 0.15f), 0f, 1f));
let _e992 = k_3[0u];
phi_4828_ = (_e981 * (1f - (_e450 * 0.35f)));
phi_4819_ = mix(1f, smoothstep((_e987 + 0.17f), (_e987 + 0.030000001f), _e992), (_e450 * -0.97f));
}
let _e1001 = phi_4828_;
let _e1003 = phi_4819_;
phi_4942_ = (_e1001 * _e1003);
phi_4868_ = _e1003;
}
let _e1006 = phi_4942_;
let _e1008 = phi_4868_;
phi_4941_ = _e1006;
phi_4867_ = _e1008;
phi_4850_ = _e667;
}
let _e1010 = phi_4941_;
let _e1012 = phi_4867_;
let _e1014 = phi_4850_;
let _e1015 = gR;
let _e1019 = max((_e619 - (_e1015 * select(0.96f, 1f, _e418))), 0f);
param_64 = ((_e627 * 3.2f) + vec3<f32>(0f, _e582, 0f));
let _e1023 = noise_ff((&param_64));
param_65 = ((_e627 * 11f) + vec3<f32>((_e581 * 0.07f), 0f, 2f));
let _e1028 = noise_ff((&param_65));
if _e418 {
let _e1030 = given.uLevel;
let _e1034 = given.uHigh;
phi_4829_ = ((0.2f + (0.28f * _e1030)) + (0.22f * _e1034));
} else {
let _e1038 = given.uLevel;
let _e1042 = given.uHigh;
phi_4829_ = ((0.07f + (0.2f * _e1038)) + (0.2f * _e1042));
}
let _e1046 = phi_4829_;
let _e1054 = -(_e1019);
let _e1069 = (((exp((_e1054 / (_e1046 * (0.35f + (0.9f * _e1023))))) * ((0.35f + ((1.3f * _e1023) * _e1023)) * (0.55f + ((0.9f * _e1028) * _e1028)))) / (1f + ((_e1019 * _e1019) * 6f))) + (select(1.3f, 0.5f, _e418) * exp((_e1019 * -14f))));
if _e418 {
let _e1070 = gDye;
phi_4830_ = mix(vec3<f32>(0.85f, 0.9f, 1f), _e628, vec3((0.55f + (0.35f * _e1070))));
} else {
phi_4830_ = mix(_e628, vec3<f32>(1f, 0.9f, 0.8f), vec3<f32>(0.2f, 0.2f, 0.2f));
}
let _e1077 = phi_4830_;
phi_4835_ = _e1069;
if (_e440 > 0f) {
param_66 = (0.02f * _e597);
let _e1080 = rot_f((&param_66));
let _e1085 = ((_e1080 * _e622) / vec2(max(length(_e622), 0.0001f)));
let _e1086 = (_e1085 * 31f);
param_67 = vec3<f32>(_e1086.x, _e1086.y, (5f + (_e581 * 0.02f)));
let _e1092 = noise_ff((&param_67));
let _e1093 = (_e1085 * 11f);
param_68 = vec3<f32>(_e1093.x, _e1093.y, (9f + (_e581 * 0.03f)));
let _e1099 = noise_ff((&param_68));
let _e1104 = smoothstep(0.52f, 0.8f, _e1092);
phi_4835_ = mix(_e1069, ((((0.15f + ((1.9f * _e1104) * _e1104)) * exp((_e1054 / ((0.1f + (((1.5f * _e1099) * _e1099) * _e1099)) * (0.35f + (2.2f * _e1046)))))) * 0.8f) + (0.5f * exp((_e1019 * -9f)))), _e440);
}
let _e1121 = phi_4835_;
phi_4836_ = _e1121;
if (_e440 < 0f) {
let _e1125 = given.uLow;
let _e1127 = ((_e619 - 1.12f) - (0.04f * _e1125));
let _e1129 = (_e619 - 1.52f);
if ((_e1127 * 28.571428f) < 0f) {
phi_4832_ = (_e1127 * 51.42857f);
} else {
phi_4832_ = (_e1127 * 10f);
}
let _e1142 = phi_4832_;
let _e1144 = given.uMid;
let _e1155 = given.uHigh;
phi_4836_ = mix(_e1121, (((0.6f * exp((_e1019 * -2.2f))) + (0.5f * exp((_e1019 * -9f)))) + ((((0.35f + (0.5f * _e1144)) * exp((-(_e1142) * _e1142))) * (0.7f + (0.5f * _e1023))) + ((0.12f + (0.3f * _e1155)) * exp(((_e1129 * -16.666668f) * (_e1129 * 16.666668f)))))), -(_e440));
}
let _e1167 = phi_4836_;
let _e1168 = (_e435 < 0f);
phi_4838_ = _e1167;
if (_e1168 && _e562) {
phi_4838_ = (_e1167 * (1f + ((0.92f * _e435) * (1f - (0.6f * max(_e441, 0f))))));
}
let _e1178 = phi_4838_;
phi_2405_ = _e418;
if _e418 {
phi_2405_ = (_e450 < 0f);
}
let _e1181 = phi_2405_;
phi_4840_ = _e1178;
if _e1181 {
let _e1182 = (_e619 * 24f);
let _e1183 = floor(_e1182);
let _e1184 = (_e1183 + 0.5f);
let _e1191 = pl[1u];
let _e1193 = pl[0u];
let _e1212 = given.uLevel;
let _e1219 = (0.5f * sqrt(clamp(((_e1178 * (0.5f + (0.9f * _e1212))) * 1.6f), 0f, 1f)));
phi_4840_ = mix(_e1178, ((1f - smoothstep((_e1219 - 0.06f), (_e1219 + 0.06f), length(vec2<f32>((fract(((((atan2(_e1191, (_e1193 + 0.000001f)) * 0.15915494f) + 0.5f) * floor(((_e1184 * 6.2831855f) + 0.5f))) + (0.5f * (_e1183 - (floor((_e1183 / 2f)) * 2f))))) - 0.5f), ((_e1182 - _e1183) - 0.5f))))) * (0.5f + _e1178)), -(_e450));
}
let _e1229 = phi_4840_;
phi_2481_ = _e418;
if _e418 {
phi_2481_ = (_e450 > 0f);
}
let _e1232 = phi_2481_;
phi_4870_ = _e1229;
if _e1232 {
param_69 = ((_e627 * 2.6f) + vec3<f32>(3f, 3f, 3f));
let _e1236 = noise_ff((&param_69));
let _e1245 = given.uRes[1u];
phi_4870_ = mix(_e1229, ((smoothstep((0.08f + (50.6f / _e1245)), 0.08f, (0.5f - abs((fract((((15f * _e1019) + ((5f * (_e1236 - 0.5f)) * min((_e1019 * 4f), 1f))) - _e593)) - 0.5f)))) * (0.12f + (1.6f * _e1229))) + (0.2f * _e1229)), _e450);
}
let _e1261 = phi_4870_;
let _e1263 = select(1f, 0f, (_e1014 < 100000000f));
let _e1264 = (_e1012 < 1f);
phi_4917_ = _e1261;
if _e1264 {
let _e1265 = gR;
let _e1267 = gR;
phi_4917_ = (_e1261 * mix(1f, 0.2f, smoothstep((_e1265 + 0.1f), (_e1267 * 0.8f), _e619)));
}
let _e1273 = phi_4917_;
phi_4924_ = _e1263;
if _e1264 {
phi_4924_ = max(_e1263, (1f - _e1012));
}
let _e1277 = phi_4924_;
let _e1278 = gR;
phi_2566_ = _e418;
if _e418 {
phi_2566_ = (_e430 != 0f);
}
let _e1281 = phi_2566_;
phi_4876_ = _e619;
phi_4874_ = _e1278;
if _e1281 {
if (_e430 > 0f) {
phi_4878_ = _e619;
phi_4875_ = (_e1278 * (1f - (0.15f * _e430)));
} else {
let _e1288 = gR;
phi_4878_ = length((_e622 - (((vec2<f32>(-0.4f, -0.2f) * _e430) * -1f) * (_e1288 * 1.6129032f))));
phi_4875_ = _e1278;
}
let _e1294 = phi_4878_;
let _e1296 = phi_4875_;
phi_4876_ = _e1294;
phi_4874_ = _e1296;
}
let _e1298 = phi_4876_;
let _e1300 = phi_4874_;
phi_4921_ = _e1277;
if _e418 {
phi_4921_ = smoothstep((_e1300 - 0.004f), (_e1300 + 0.004f), _e1298);
}
let _e1305 = phi_4921_;
let _e1306 = (_e425 != 0f);
phi_4957_ = _e1273;
phi_4952_ = _e1010;
if _e1306 {
let _e1308 = (*p_9);
param_70 = select(_e461, _e1308, vec2((_e538 > 0f)));
let _e1311 = stage_f((&param_70));
phi_4958_ = _e1273;
phi_4919_ = _e1311;
if (_e460 > 0f) {
phi_4958_ = (_e1273 * (1f - (0.35f * _e460)));
phi_4919_ = (_e1311 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1077 * 0.65f)), vec3((_e460 * clamp((_e1273 * 0.9f), 0f, 1f)))));
}
let _e1325 = phi_4958_;
let _e1327 = phi_4919_;
phi_4957_ = _e1325;
phi_4952_ = (_e1010 + (_e1327 * _e1305));
}
let _e1331 = phi_4957_;
let _e1333 = phi_4952_;
phi_2652_ = _e418;
if _e418 {
phi_2652_ = (_e430 != 0f);
}
let _e1336 = phi_2652_;
phi_4966_ = _e1333;
if _e1336 {
let _e1338 = gR;
let _e1339 = gR;
let _e1344 = sqrt(max((1f - ((_e619 * _e619) / (_e1338 * _e1339))), 0f));
let _e1353 = given.uLevel;
let _e1364 = gR;
let _e1366 = gR;
phi_4966_ = (_e1333 + (((((mix((_e1077 * _e1077), mix(_e1077, vec3<f32>(1f, 0.96f, 0.88f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(smoothstep(0f, 0.8f, _e1344))) * (((0.75f + (0.5f * _e1344)) + (0.6f * _e1353)) + (0.9f * max(_e430, 0f)))) * min((_e431 * 4f), 1f)) * _e1305) * (1f - smoothstep((_e1364 - 0.004f), (_e1366 + 0.004f), _e619))) * (0.75f + (0.5f * _e1028))));
}
let _e1376 = phi_4966_;
phi_4965_ = _e1376;
if _e575 {
phi_4967_ = _e1376;
phi_4953_ = 0i;
loop {
let _e1378 = phi_4967_;
let _e1380 = phi_4953_;
local_24 = _e1378;
if (_e1380 < 3i) {
let _e1382 = f32(_e1380);
param_71 = ((_e627 * (2f + _e1382)) + vec3((_e1382 * 7f)));
let _e1392 = noise_ff((&param_71));
let _e1393 = gR;
let _e1406 = (_e622 * (5f + (3f * _e1382)));
let _e1412 = vec3<f32>(_e1406.x, _e1406.y, ((_e1382 * 5f) + (_e581 * 0.02f)));
param_72 = (_e1412 * 0.5f);
let _e1414 = noise_ff((&param_72));
param_73 = (_e1412 + vec3((2f * _e1414)));
let _e1418 = fbm_ff((&param_73));
let _e1422 = ((_e619 - ((((_e1393 + 0.3f) + (0.34f * _e1382)) + (0.06f * sin((_e582 + (_e1382 * 2f))))) + ((0.42f * (_e1392 - 0.45f)) * (0.5f + (0.35f * _e1382))))) / (0.04f + (0.035f * _e1382)));
if (_e1422 < 0f) {
phi_5164_ = (0.3f * exp((_e1422 * 0.12f)));
} else {
phi_5164_ = 0f;
}
let _e1431 = phi_5164_;
if (_e1380 == 0i) {
let _e1436 = given.uKind[3i];
phi_5167_ = _e1436;
} else {
if (_e1380 == 1i) {
let _e1440 = given.uKind[1i];
phi_5166_ = _e1440;
} else {
let _e1443 = given.uKind[0i];
phi_5166_ = _e1443;
}
let _e1445 = phi_5166_;
phi_5167_ = _e1445;
}
let _e1447 = phi_5167_;
param_74 = _e1447;
param_75 = 1.3f;
let _e1448 = rich_f((&param_74), (&param_75));
param_76 = (0.2f + (0.3f * _e1382));
let _e1457 = band_f((&param_76));
let _e1461 = given.uLevel;
local_23 = (_e1378 + ((((((_e1448 * _e455) * (exp((-(_e1422) * _e1422)) + _e1431)) * (0.15f + ((2.6f * _e1418) * _e1418))) * ((0.4f + (0.5f * _e1457)) + (0.5f * _e1461))) * _e1305) * (1f - (0.5f * _e460))));
continue;
} else {
break;
}
continuing {
let _e2278 = local_23;
phi_4967_ = _e2278;
phi_4953_ = (_e1380 + 1i);
}
}
let _e2285 = local_24;
phi_4965_ = _e2285;
}
let _e1472 = phi_4965_;
if _e418 {
let _e1476 = given.uLevel;
phi_4963_ = (0.55f + (1.1f * _e1476));
} else {
let _e1480 = given.uLevel;
phi_4963_ = (0.3f + (0.8f * _e1480));
}
let _e1484 = phi_4963_;
phi_4991_ = (_e1472 + (((_e1077 * _e1331) * _e1305) * _e1484));
phi_4968_ = 0i;
loop {
let _e1488 = phi_4991_;
let _e1490 = phi_4968_;
local_20 = _e1488;
local_25 = _e1488;
local_26 = _e1488;
if (_e1490 < 2i) {
let _e1492 = (_e1490 == 0i);
if _e1492 {
phi_5158_ = _e548;
} else {
let _e1494 = given.uCue;
phi_5158_ = _e1494;
}
let _e1496 = phi_5158_;
if (_e1496 < 0.01f) {
phi_5189_ = _e1488;
continue;
}
let _e1500 = ((_e581 * 0.03f) + select(3.6f, 0.9f, _e1492));
let _e1501 = cos(_e1500);
let _e1503 = sin(_e1500);
let _e1505 = ((_e603 * _e1501) + (_e604 * _e1503));
let _e1510 = (1f - _e1496);
let _e1513 = (0.1f + (select(0.7f, 0.42f, _e1492) * _e1510));
let _e1514 = gR;
let _e1517 = (_e1505 * (_e1514 + (_e1513 * 0.55f)));
let _e1521 = (dot((_e1517 - _e596), _e601) / dot(_e614, _e601));
let _e1524 = ((_e596 + (_e614 * _e1521)) - _e1517);
let _e1525 = dot(_e1524, ((-(_e603) * _e1503) + (_e604 * _e1501)));
let _e1526 = dot(_e1524, _e1505);
param_77 = vec2<f32>((atan2(_e1525, _e1526) * 3f), ((_e581 * 0.3f) + (f32(_e1490) * 7f)));
let _e1541 = noise_f((&param_77));
let _e1550 = gR;
let _e1552 = gR;
let _e1561 = given.uKind[4i];
param_78 = _e1561;
param_79 = 1.5f;
let _e1562 = rich_f((&param_78), (&param_79));
let _e1569 = gR;
let _e1572 = length((_e618 - (_e1505 * _e1569)));
phi_5189_ = ((_e1488 + ((((_e1562 + vec3<f32>(0.8f, 0.5f, 0.3f)) * ((((0.35f + (0.65f * _e1541)) * exp((-(abs((length(vec2<f32>((_e1525 * (1f + (0.5f * _e1510))), _e1526)) - _e1513))) * (19f - (9f * _e1510))))) * smoothstep((_e1550 - 0.05f), (_e1552 + 0.05f), _e619)) * select(0f, 1f, (_e1521 < _e1014)))) * sqrt(_e1496)) * 2.2f)) + ((((vec3<f32>(1f, 0.9f, 0.8f) * exp((_e1572 * -9f))) * _e1496) * 1.2f) * select(1f, _e1305, _e418)));
continue;
} else {
break;
}
continuing {
let _e1583 = phi_5189_;
phi_4991_ = _e1583;
phi_4968_ = (_e1490 + 1i);
}
}
let _e2301 = local_26;
phi_5038_ = _e2301;
if _e418 {
let _e2298 = local_25;
phi_5039_ = _e2298;
if (_e1298 < _e1300) {
phi_4987_ = _e618;
if (_e430 < 0f) {
let _e1588 = pl[0u];
let _e1590 = gR;
let _e1596 = pl[1u];
let _e1598 = gR;
phi_4987_ = ((_e603 * (_e1588 + (((_e430 * 0.4f) * _e1590) * 1.6129032f))) + (_e604 * (_e1596 + (((_e430 * 0.2f) * _e1598) * 1.6129032f))));
}
let _e1605 = phi_4987_;
let _e1613 = normalize((_e1605 - (_e614 * sqrt(max(((_e1300 * _e1300) - (_e1298 * _e1298)), 0f)))));
let _e1617 = (1f - clamp(dot(_e1613, -(_e614)), 0f, 1f));
param_80 = (_e1613 * 6f);
let _e1623 = noise_ff((&param_80));
let _e1628 = local_20;
let _e1629 = (_e1628 + ((vec3<f32>(0.05f, 0.08f, 0.14f) * (0.02f + (0.1f * pow(_e1617, 3f)))) * (0.6f + (0.4f * _e1623))));
phi_4996_ = _e1629;
if (_e435 > 0f) {
let _e1631 = gSpin;
let _e1632 = (_e1631 * _e1613);
let _e1634 = smoothstep(-0.12f, 0.75f, dot(_e1613, vec3<f32>(-0.80178374f, 0.5879747f, -0.1069045f)));
param_81 = ((_e1632 * 2.7f) + vec3<f32>(2f, 2f, 2f));
let _e1637 = fbm_ff((&param_81));
param_82 = ((_e1632 * vec3<f32>(2.5f, 5f, 2.5f)) + vec3<f32>((_e581 * 0.01f), 4f, 0f));
let _e1642 = fbm_ff((&param_82));
let _e1646 = given.uKind[2i];
let _e1651 = given.uKind[0i];
param_83 = (_e1632 * 18f);
let _e1657 = noise_ff((&param_83));
let _e1667 = given.uLevel;
let _e1673 = given.uKind[1i];
phi_4996_ = (_e1629 + (((mix((mix(((_e1646 * _e1646) * 0.6f), (_e1651 * 0.9f), vec3(smoothstep(0.44f, 0.54f, _e1637))) * (0.7f + (0.6f * _e1657))), vec3<f32>(0.9f, 0.9f, 0.9f), vec3((smoothstep(0.5f, 0.72f, _e1642) * 0.8f))) * (((_e1634 * 1.1f) + 0.015f) + (0.1f * _e1667))) + (((_e1673 * 0.8f) * pow(_e1617, 4f)) * (0.15f + _e1634))) * _e435));
}
let _e1683 = phi_4996_;
phi_5040_ = _e1683;
if _e1168 {
let _e1684 = (_e1298 / _e1300);
let _e1685 = (_e1684 * _e1684);
let _e1698 = given.uLevel;
if _e1306 {
param_84 = (-(_e461) * (0.7f + _e1685));
let _e1706 = stage_f((&param_84));
phi_4994_ = (_e1706 * (1f - (0.5f * _e1685)));
} else {
phi_4994_ = vec3<f32>(0f, 0f, 0f);
}
let _e1711 = phi_4994_;
let _e1714 = clamp(dot(reflect(_e614, _e1613), vec3<f32>(-0.5025189f, 0.7035265f, -0.5025189f)), 0f, 1f);
phi_5040_ = (_e1683 + ((((((_e628 * (0.08f + ((((0.75f * _e1685) * _e1685) * _e1685) * (0.5f + _e1023)))) + ((_e1077 * exp((_e1685 * -9f))) * (0.35f + (0.8f * _e1698)))) + (_e1711 * 0.8f)) + (vec3<f32>(0.9f, 0.9f, 0.9f) * pow(_e1714, 60f))) + ((_e628 * 0.2f) * pow(_e1714, 6f))) * -(_e435)));
}
let _e1728 = phi_5040_;
phi_5039_ = _e1728;
}
let _e1730 = phi_5039_;
phi_5038_ = _e1730;
}
let _e1732 = phi_5038_;
phi_5037_ = _e1732;
if (_e421 > 0f) {
phi_5041_ = _e1732;
phi_4997_ = 0i;
loop {
let _e1735 = phi_5041_;
let _e1737 = phi_4997_;
local_28 = _e1735;
if (_e1737 < 2i) {
let _e1739 = f32(_e1737);
let _e1745 = (((_e581 * (0.07f - (0.02f * _e1739))) + 2.4f) + (2.3f * _e1739));
let _e1746 = (_e1737 == 0i);
let _e1747 = select(1.42f, 1.12f, _e1746);
let _e1749 = (select(0.1f, 0.17f, _e1746) * _e421);
let _e1752 = sin(_e1745);
let _e1758 = vec3<f32>((cos(_e1745) * _e1747), (_e1752 * (0.34f - (0.5f * _e1739))), ((_e1752 * _e1747) * 0.9f));
c_7 = _e1758;
let _e1759 = (_e1758 - _e596);
let _e1762 = (_e1759 - (_e614 * dot(_e1759, _e614)));
let _e1763 = length(_e1762);
if _e1746 {
let _e1766 = given.uKind[1i];
phi_5134_ = _e1766;
} else {
let _e1769 = given.uKind[3i];
phi_5134_ = _e1769;
}
let _e1771 = phi_5134_;
param_85 = mix(_e1771, _e628, vec3<f32>(0.2f, 0.2f, 0.2f));
param_86 = 1.4f;
let _e1773 = rich_f((&param_85), (&param_86));
if _e1746 {
phi_5136_ = _e542;
} else {
phi_5136_ = _e546;
}
let _e1775 = phi_5136_;
let _e1776 = (0.9f * _e1775);
let _e1777 = (0.5f + _e1776);
let _e1779 = c_7[2u];
let _e1781 = select(_e1305, 1f, (_e1779 < 0f));
if (_e1763 < _e1749) {
let _e1792 = ((-(_e1762) - (_e614 * sqrt(max(((_e1749 * _e1749) - (_e1763 * _e1763)), 0f)))) / vec3(_e1749));
let _e1793 = gSpin;
param_87 = (((_e1793 * _e1792) * 3f) + vec3((_e1739 * 5f)));
let _e1799 = fbm_ff((&param_87));
param_88 = (0.25f + ((0.7f * _e1799) * (_e1776 + 1.1f)));
param_89 = _e1773;
let _e1807 = fire_f((&param_88), (&param_89));
let _e1815 = ((_e1807 * (0.3f + (0.7f * _e1777))) + ((_e1773 * 0.3f) * pow((1f - clamp(dot(_e1792, -(_e614)), 0f, 1f)), 2f)));
phi_5150_ = _e1815;
if _e1168 {
let _e1817 = clamp(dot(_e1792, vec3<f32>(-0.65927607f, 0.53167427f, -0.53167427f)), 0f, 1f);
phi_5150_ = mix(_e1815, ((_e1773 * (0.06f + (1.2f * _e1817))) + vec3((0.4f * pow(_e1817, 30f)))), vec3(-(_e435)));
}
let _e1829 = phi_5150_;
phi_5153_ = _e1829;
if (_e435 > 0f) {
phi_5153_ = (_e1829 * (1f - (0.6f * _e435)));
}
let _e1835 = phi_5153_;
phi_5209_ = mix(_e1735, _e1835, vec3(((_e1781 * (1f - smoothstep((_e1749 - 0.006f), _e1749, _e1763))) * min((_e421 * 6f), 1f))));
} else {
let _e1847 = (_e1763 - _e1749);
phi_5209_ = (_e1735 + ((((((_e1773 * _e1781) * _e421) * exp((_e1847 * -11f))) * 0.4f) * _e1777) * (1f - (0.6f * _e460))));
}
let _e1859 = phi_5209_;
local_27 = _e1859;
continue;
} else {
break;
}
continuing {
let _e2304 = local_27;
phi_5041_ = _e2304;
phi_4997_ = (_e1737 + 1i);
}
}
let _e2313 = local_28;
phi_5037_ = _e2313;
}
let _e1862 = phi_5037_;
phi_5044_ = _e1862;
if _e570 {
let _e1863 = dot(_e614, vec3<f32>(0.33737862f, 0.8930611f, -0.29768702f));
let _e1869 = (-(dot(_e596, vec3<f32>(0.33737862f, 0.8930611f, -0.29768702f))) / select(_e1863, 0.001f, (abs(_e1863) < 0.001f)));
let _e1871 = (_e596 + (_e614 * _e1869));
let _e1872 = length(_e1871);
let _e1874 = normalize(cross(vec3<f32>(0.33737862f, 0.8930611f, -0.29768702f), vec3<f32>(0f, 0f, 1f)));
let _e1878 = vec2<f32>(dot(_e1871, _e1874), dot(_e1871, cross(vec3<f32>(0.33737862f, 0.8930611f, -0.29768702f), _e1874)));
uv_1 = _e1878;
let _e1881 = ((_e581 * 0.12f) / max(_e1872, 0.5f));
param_90 = vec2<f32>((_e1872 * 26f), 3f);
let _e1884 = noise_f((&param_90));
param_91 = vec2<f32>((_e1872 * 7f), 8f);
let _e1888 = noise_f((&param_91));
let _e1890 = ((_e1884 * 0.55f) + (_e1888 * 0.6f));
param_92 = (_e1881 - (floor((_e1881 * 0.15915494f)) * 6.2831855f));
let _e1895 = rot_f((&param_92));
let _e1896 = gR;
let _e1898 = gR;
let _e1901 = gR;
let _e1903 = gR;
param_93 = (_e1878 * 30f);
let _e1911 = noise_f((&param_93));
let _e1915 = (_e1869 > _e1014);
phi_3724_ = _e1915;
if !(_e1915) {
phi_3724_ = ((_e418 && (_e1298 < _e1300)) && (_e1869 > _e616));
}
let _e1922 = phi_3724_;
phi_3743_ = _e1922;
if !(_e1922) {
phi_3734_ = _e418;
if _e418 {
phi_3734_ = (_e430 != 0f);
}
let _e1926 = phi_3734_;
let _e1927 = gR;
phi_3743_ = ((_e1926 && (_e619 < _e1927)) && (_e1869 > _e616));
}
let _e1933 = phi_3743_;
let _e1936 = uv_1[1u];
let _e1938 = uv_1[0u];
let _e1942 = ((atan2(_e1936, (_e1938 + 0.000001f)) * 0.15915494f) + 0.5f);
let _e1943 = gR;
param_94 = vec2<f32>(_e1942, clamp((1f - (((_e1872 / _e1943) - 1.3f) * 0.6666667f)), 0f, 1f));
let _e1950 = piece_f((&param_94));
let _e1953 = given.uKind[2i];
let _e1956 = given.uKind[1i];
let _e1960 = given.uLevel;
let _e1963 = gR;
let _e1964 = (_e1872 - _e1963);
let _e1978 = ((mix(_e1953, _e1956, vec3(_e1890)) * ((0.16f + (0.5f * _e1960)) + (0.5f * exp((_e1964 * -2f))))) + (((_e1950.xyz * 0.7f) * smoothstep(0f, 0.05f, _e1942)) * (1f - smoothstep(0.95f, 1f, _e1942))));
phi_5032_ = _e1978;
if (_e460 > 0f) {
phi_5032_ = (_e1978 * (1f + (0.4f * _e460)));
}
let _e1984 = phi_5032_;
phi_5043_ = _e1984;
if _e1168 {
let _e1985 = dot(_e1871, vec3<f32>(-0.65927607f, 0.53167427f, -0.53167427f));
let _e1989 = gR;
let _e1991 = gR;
phi_5043_ = (_e1984 * (1f + (((_e435 * 0.85f) * (1f - smoothstep((_e1989 - 0.05f), (_e1991 + 0.05f), length((_e1871 - (vec3<f32>(-0.65927607f, 0.53167427f, -0.53167427f) * _e1985)))))) * step(_e1985, 0f))));
}
let _e2002 = phi_5043_;
phi_5044_ = mix(_e1862, _e2002, vec3((((_e421 * -0.92f) * (((smoothstep((_e1896 * 1.3f), (_e1898 * 1.42f), _e1872) * (1f - smoothstep((_e1901 * 2.3f), (_e1903 * 3f), _e1872))) * smoothstep(0.25f, 0.75f, _e1890)) * (0.75f + (0.5f * _e1911)))) * select(1f, 0f, _e1933))));
}
let _e2010 = phi_5044_;
phi_5131_ = _e2010;
if (_e455 < 0f) {
let _e2012 = (_e581 * 0.02f);
let _e2022 = ((_e461 * vec2<f32>(1.5f, 4.2f)) + vec2<f32>((_e2012 - (floor((_e2012 / 512f)) * 512f)), (0.35f * sin((_e581 * 0.03f)))));
param_95 = ((_e2022 * 1.3f) + vec2<f32>(4f, 4f));
let _e2025 = noise_f((&param_95));
param_96 = ((_e2022 * 1.1f) + vec2<f32>(11f, 11f));
let _e2028 = noise_f((&param_96));
let _e2031 = (_e2022 + (vec2<f32>(_e2025, _e2028) * 0.5f));
param_97 = (_e2031 + vec2<f32>(3f, 3f));
let _e2033 = fbm_f((&param_97));
let _e2034 = (_e2031 * 1.6f);
param_98 = (_e2034 + vec2<f32>(7.1f, 6.7f));
let _e2037 = fbm_f((&param_98));
let _e2038 = smoothstep(0.36f, 0.66f, _e2033);
let _e2044 = given.uLevel;
param_99 = _e461;
let _e2056 = stage_f((&param_99));
let _e2063 = given.uKind[0i];
phi_5131_ = mix(_e2010, ((((((_e1077 * exp((_e619 * -1.15f))) * (0.75f + (1.2f * _e2044))) * (0.25f + ((1.6f * _e2038) * (1f - _e2038)))) * (0.6f + (0.8f * _e2037))) + (_e2056 * (0.35f + (0.5f * _e2037)))) + (((_e2063 * _e2063) * 0.06f) * (0.4f + _e2037))), vec3(((-(_e455) * _e2038) * 0.95f)));
}
let _e2075 = phi_5131_;
phi_5130_ = _e2075;
if (_e445 < 0f) {
phi_5132_ = _e2075;
phi_5045_ = 0i;
loop {
let _e2078 = phi_5132_;
let _e2080 = phi_5045_;
local_30 = _e2078;
if (_e2080 < 4i) {
let _e2082 = f32(_e2080);
let _e2084 = pWas[0u];
let _e2089 = ((_e2084 * (0.8f + (0.55f * _e2082))) + (_e2082 * 5.3f));
param_100 = vec2<f32>((_e2089 * 1.3f), _e2082);
let _e2096 = noise_f((&param_100));
param_101 = vec2<f32>((_e2089 * 4.3f), (_e2082 + 4f));
let _e2105 = noise_f((&param_101));
param_102 = vec2<f32>((_e2089 * 26f), _e2082);
let _e2111 = noise_f((&param_102));
let _e2115 = pWas[1u];
let _e2116 = ((((((-0.5f - (0.33f * _e445)) - (0.1f * _e2082)) + ((0.24f * (_e2096 - 0.5f)) * -(_e445))) + (0.05f * (_e2105 - 0.5f))) + (0.007f * _e2111)) - _e2115);
let _e2117 = pWas[0u];
let _e2121 = (_e581 * (0.01f + (0.004f * _e2082)));
let _e2127 = pWas[1u];
param_103 = vec2<f32>(((_e2117 * 2.2f) + (_e2121 - (floor((_e2121 / 512f)) * 512f))), ((_e2127 * 9f) + _e2082));
let _e2131 = noise_f((&param_103));
let _e2133 = pWas[0u];
let _e2135 = (_e581 * 0.02f);
let _e2141 = pWas[1u];
param_104 = vec2<f32>(((_e2133 * 6f) - (_e2135 - (floor((_e2135 / 512f)) * 512f))), (_e2141 * 21f));
let _e2144 = noise_f((&param_104));
let _e2148 = length((_e461 * vec2<f32>(1f, 1.6f)));
let _e2154 = given.uLevel;
let _e2160 = given.uKind[1i];
param_105 = _e461;
let _e2164 = stage_f((&param_105));
let _e2165 = (0.15f * _e2082);
let _e2168 = ((((_e1077 * exp((_e2148 * -1.8f))) * (0.12f + (0.4f * _e2154))) + ((_e2160 * _e2160) * 0.12f)) + (_e2164 * (0.75f - _e2165)));
let _e2171 = given.uKind[2i];
let _e2188 = given.uRes[1u];
local_29 = mix(_e2078, (mix((((_e2171 * _e2171) * 0.12f) + vec3<f32>(0.004f, 0.004f, 0.004f)), _e2168, vec3((0.5f - _e2165))) + (((_e2168 * (0.5f + (0.7f * ((_e2131 * 0.6f) + (0.4f * _e2144))))) * smoothstep(0.02f, 0.2f, _e2116)) * (0.9f - _e2165))), vec3(smoothstep(-1f, 1f, (_e2116 * _e2188))));
continue;
} else {
break;
}
continuing {
let _e2323 = local_29;
phi_5132_ = _e2323;
phi_5045_ = (_e2080 + 1i);
}
}
let _e2327 = local_30;
phi_5130_ = _e2327;
}
let _e2195 = phi_5130_;
phi_5133_ = _e2195;
if (_e538 > 0f) {
let _e2200 = (0.5f * exp((_e536 * -5f)));
let _e2205 = given.uKind[0i];
let _e2212 = (*p_9)[0u];
param_106 = vec2<f32>(_e2212, 0.4f);
let _e2214 = stage_f((&param_106));
phi_5133_ = ((((_e2195 * (0.45f + _e2200)) + ((((_e2205 * _e2205) * 0.05f) + vec3<f32>(0.004f, 0.004f, 0.004f)) * (0.55f - _e2200))) + (_e2214 * 0.12f)) * ((smoothstep(0f, 0.012f, _e536) * 0.35f) + 0.65f));
}
let _e2222 = phi_5133_;
param_107 = _e2222;
let _e2223 = screenOf_f((&param_107));
return _e2223;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_108: f32;
var phi_5234_: f32;
let _e338 = given.uStand[0u];
param_108 = _e338;
let _e339 = rot_f((&param_108));
let _e340 = (*p_10);
(*p_10) = (_e339 * _e340);
let _e344 = given.uBend[0u];
if (_e344 > 1.5f) {
let _e346 = (6.2831855f / _e344);
let _e347 = (*p_10);
let _e348 = length(_e347);
if (_e348 > 0.00001f) {
let _e351 = (*p_10)[1u];
let _e353 = (*p_10)[0u];
phi_5234_ = atan2(_e351, _e353);
} else {
phi_5234_ = 0f;
}
let _e356 = phi_5234_;
let _e363 = abs(((_e356 - (floor((_e356 / _e346)) * _e346)) - (3.1415927f / _e344)));
(*p_10) = (vec2<f32>(cos(_e363), sin(_e363)) * _e348);
}
let _e370 = given.uBend[1u];
let _e372 = (*p_10);
let _e373 = (*p_10);
let _e378 = (*p_10);
(*p_10) = (_e378 * max(0.2f, (1f + ((0.55f * _e370) * dot(_e372, _e373)))));
let _e382 = given.uBend[2u];
let _e385 = (*p_10)[1u];
let _e388 = given.uTime;
let _e392 = (*p_10)[1u];
let _e400 = (*p_10)[0u];
let _e405 = (*p_10)[0u];
let _e414 = (*p_10);
(*p_10) = (_e414 + (vec2<f32>((sin(((_e385 * 9f) + (_e388 * 0.53f))) + (0.6f * sin(((_e392 * 21f) - (_e388 * 0.71f))))), (sin(((_e400 * 8f) - (_e388 * 0.47f))) + (0.6f * sin(((_e405 * 19f) + (_e388 * 0.67f)))))) * (0.02f * _e382)));
let _e416 = (*p_10);
let _e419 = given.uStand[3u];
let _e423 = given.uStand;
return ((_e416 / vec2(_e419)) + _e423.yz);
}
fn main_1() {
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: vec2<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec2<f32>;
var phi_4780_: vec2<f32>;
var phi_4781_: vec3<f32>;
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
phi_4780_ = _e366;
if _e369 {
param_109 = _e366;
let _e370 = worldStand_f((&param_109));
phi_4780_ = _e370;
}
let _e372 = phi_4780_;
param_110 = _e372;
let _e373 = render_f((&param_110));
let _e374 = max(_e373, vec3<f32>(0f, 0f, 0f));
phi_4781_ = _e374;
if _e369 {
param_111 = _e374;
param_112 = _e361;
let _e375 = worldColour_f((&param_111), (&param_112));
phi_4781_ = _e375;
}
let _e377 = phi_4781_;
param_113 = _e377;
let _e379 = given.uHue;
param_114 = _e379;
let _e380 = hueShift_f((&param_113), (&param_114));
param_115 = _e380;
let _e381 = grade_f((&param_115));
let _e383 = given.uTime;
param_116 = (_e355 + vec2((fract(_e383) * 91.7f)));
let _e388 = hash21_f((&param_116));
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
