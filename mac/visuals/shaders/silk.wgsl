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
var<private> skMany: f32;
var<private> skTall: f32;
var<private> skTap: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e305 = (*p);
(*p) = fract((_e305 * vec2<f32>(105.354f, 406.228f)));
let _e308 = (*p);
let _e309 = (*p);
let _e312 = (*p);
(*p) = (_e312 + vec2(dot(_e308, (_e309 + vec2<f32>(47.04f, 47.04f)))));
let _e316 = (*p)[0u];
let _e318 = (*p)[1u];
return fract((_e316 * _e318));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e305 = (*c);
let _e313 = (*c)[2u];
let _e317 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e305.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e317)) * _e313);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e307 = (*c_1);
let _e312 = (*c_1);
let _e318 = (*c_1)[2u];
let _e320 = (*c_1)[1u];
let _e323 = mix(vec4<f32>(_e307.z, _e307.y, -1f, 0.6666667f), vec4<f32>(_e312.y, _e312.z, 0f, -0.33333334f), vec4(step(_e318, _e320)));
q = _e323;
let _e326 = (*c_1)[0u];
let _e331 = (*c_1)[0u];
let _e336 = q[0u];
let _e337 = (*c_1)[0u];
r = mix(vec4<f32>(_e323.x, _e323.y, _e323.w, _e326), vec4<f32>(_e331, _e323.y, _e323.z, _e323.x), vec4(step(_e336, _e337)));
let _e342 = r[0u];
let _e344 = r[3u];
let _e346 = r[1u];
let _e348 = (_e342 - min(_e344, _e346));
let _e350 = r[2u];
let _e351 = r[3u];
let _e352 = r[1u];
let _e359 = r[0u];
let _e362 = r[0u];
return vec3<f32>(abs((_e350 + ((_e351 - _e352) / ((6f * _e348) + 0.000001f)))), (_e348 / (_e359 + 0.000001f)), _e362);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4042_: bool;
let _e309 = given.uCalm;
let _e310 = (_e309 <= 0f);
phi_4042_ = _e310;
if _e310 {
let _e312 = given.uPull;
phi_4042_ = (_e312 <= 0f);
}
let _e315 = phi_4042_;
if _e315 {
let _e316 = (*c_2);
return _e316;
}
let _e317 = (*c_2);
param = _e317;
let _e318 = gradeToHsv_f((&param));
h = _e318;
let _e320 = given.uArcMid;
let _e322 = given.uArcWide;
let _e324 = h[0u];
let _e332 = h[1u];
let _e335 = h[2u];
param_1 = vec3<f32>(fract((_e320 + (_e322 * sin((6.2831855f * (_e324 - 0.32f)))))), (_e332 * 0.9f), _e335);
let _e337 = gradeToRgb_f((&param_1));
let _e338 = (*c_2);
let _e340 = given.uPull;
(*c_2) = mix(_e338, _e337, vec3(_e340));
let _e343 = (*c_2);
let _e345 = (*c_2);
(*c_2) = mix(_e345, vec3(dot(_e343, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e309));
let _e349 = min(_e309, 0.5f);
let _e350 = (*c_2);
return ((_e350 * (1f - (0.2f * _e349))) + vec3((0.024f * _e349)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e306 = (*turn);
let _e307 = (_e306 * 6.2831855f);
let _e308 = cos(_e307);
let _e309 = (*c_3);
let _e311 = (*c_3);
let _e316 = (*c_3);
return (((_e309 * _e308) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e311) * sin(_e307))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e316)) * (1f - _e308)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e305 = (*c_4);
return dot(_e305, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4618_: f32;
var phi_4619_: vec3<f32>;
var phi_4620_: f32;
let _e309 = (*c_5);
let _e313 = given.uTouch[0u];
(*c_5) = (min(_e309, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e313)));
let _e317 = (*c_5);
let _e320 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e317, vec3((1f + (select(1.1f, 0.7f, (_e320 < 0f)) * _e320)))), vec3<f32>(0f, 0f, 0f));
let _e328 = (*c_5);
param_2 = _e328;
let _e329 = worldLight_f((&param_2));
let _e332 = given.uTouch[3u];
phi_4618_ = _e329;
if (_e332 > 0f) {
let _e334 = (*c_5);
(*c_5) = max((_e334 + vec3((_e332 * (1f - (2f * min(_e329, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e342 = (*c_5);
param_3 = _e342;
let _e343 = worldLight_f((&param_3));
phi_4618_ = _e343;
}
let _e345 = phi_4618_;
let _e347 = given.uToned;
if (_e347 > 0f) {
let _e349 = clamp(_e345, 0f, 1f);
if (_e349 < 0.5f) {
let _e353 = given.uTones[0i];
let _e356 = given.uTones[1i];
phi_4619_ = mix(_e353, _e356, vec3(smoothstep(0f, 0.5f, _e349)));
} else {
let _e362 = given.uTones[1i];
let _e365 = given.uTones[2i];
phi_4619_ = mix(_e362, _e365, vec3(smoothstep(0.5f, 1f, _e349)));
}
let _e370 = phi_4619_;
let _e371 = (*c_5);
(*c_5) = mix(_e371, _e370, vec3(_e347));
}
let _e374 = (*c_5);
param_4 = _e374;
let _e375 = worldLight_f((&param_4));
let _e377 = (*c_5);
let _e380 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e375), _e377, vec3((1f + (select(1.2f, 1f, (_e380 < 0f)) * _e380)))), vec3<f32>(0f, 0f, 0f));
let _e390 = given.uMist[3u];
if (_e390 > 0f) {
let _e393 = (*p_1)[1u];
let _e395 = clamp((0.5f + _e393), 0f, 1f);
let _e397 = given.uMistFrom;
if (_e397 < 0f) {
phi_4620_ = mix(1f, (1f - _e395), -(_e397));
} else {
phi_4620_ = mix(1f, _e395, _e397);
}
let _e404 = phi_4620_;
let _e405 = (*c_5);
let _e407 = given.uMist;
(*c_5) = mix(_e405, _e407.xyz, vec3(clamp((_e390 * mix(1f, (1.4f * _e404), abs(_e397))), 0f, 1f)));
}
let _e416 = (*c_5);
let _e418 = given.uEdge;
let _e419 = (*p_1);
return (_e416 * (1f - (_e418 * smoothstep(0.3f, 1.05f, length((_e419 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e305 = (*light);
(*light) = max(_e305, vec3<f32>(0f, 0f, 0f));
let _e307 = (*light);
let _e308 = (*light);
let _e312 = (*light);
(*light) = ((_e307 * (vec3<f32>(1f, 1f, 1f) + (_e308 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e312));
let _e315 = (*light);
return pow(_e315, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn skDeep_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e305 = (*c_6);
let _e306 = (*c_6);
let _e309 = (*c_6);
return (((_e305 * _e306) * 2f) + (_e309 * 0.1f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e310 = (*p_2);
let _e311 = floor(_e310);
let _e312 = (*p_2);
let _e313 = fract(_e312);
f = ((_e313 * _e313) * (vec2<f32>(3f, 3f) - (_e313 * 2f)));
param_5 = _e311;
let _e318 = hash21_f((&param_5));
param_6 = (_e311 + vec2<f32>(1f, 0f));
let _e320 = hash21_f((&param_6));
let _e322 = f[0u];
param_7 = (_e311 + vec2<f32>(0f, 1f));
let _e325 = hash21_f((&param_7));
param_8 = (_e311 + vec2<f32>(1f, 1f));
let _e327 = hash21_f((&param_8));
let _e328 = f[0u];
let _e331 = f[1u];
return mix(mix(_e318, _e320, _e322), mix(_e325, _e327, _e328), _e331);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e305 = (*a);
let _e306 = cos(_e305);
let _e307 = (*a);
let _e308 = sin(_e307);
return mat2x2<f32>(vec2<f32>(_e306, -(_e308)), vec2<f32>(_e308, _e306));
}
fn skInk_f(x: ptr<function, vec2<f32>>, fine: ptr<function, f32>) -> f32 {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var phi_4373_: vec2<f32>;
var phi_4377_: f32;
var phi_4376_: vec2<f32>;
var phi_4375_: f32;
var phi_4374_: i32;
var local: f32;
var local_1: f32;
var local_2: vec2<f32>;
var local_3: f32;
let _e316 = (*x);
param_9 = ((_e316 * 0.8f) + vec2<f32>(3f, 3f));
let _e319 = noise_f((&param_9));
let _e320 = (*x);
param_10 = ((_e320 * 0.8f) + vec2<f32>(31f, 31f));
let _e323 = noise_f((&param_10));
let _e325 = (vec2<f32>(_e319, _e323) - vec2<f32>(0.5f, 0.5f));
let _e328 = given.uOwn[2i];
phi_4373_ = _e325;
if (_e328 > 0f) {
phi_4373_ = (_e325 * (1f - (0.8f * _e328)));
}
let _e334 = phi_4373_;
let _e336 = (*x);
(*x) = (_e336 + (_e334 * 1.8f));
let _e338 = (*x);
param_11 = ((_e338 * 1.7f) + vec2<f32>(7f, 7f));
let _e341 = noise_f((&param_11));
let _e342 = (*x);
param_12 = ((_e342 * 1.7f) + vec2<f32>(19f, 19f));
let _e345 = noise_f((&param_12));
let _e349 = (*x);
(*x) = (_e349 + ((vec2<f32>(_e341, _e345) - vec2<f32>(0.5f, 0.5f)) * 0.6f));
if (_e328 < 0f) {
let _e352 = (*x);
phi_4377_ = 0.6f;
phi_4376_ = (_e352 * 0.8f);
phi_4375_ = 0f;
phi_4374_ = 0i;
loop {
let _e355 = phi_4377_;
let _e357 = phi_4376_;
let _e359 = phi_4375_;
let _e361 = phi_4374_;
local = _e359;
if (_e361 < 3i) {
param_13 = _e357;
let _e363 = noise_f((&param_13));
let _e365 = ((2f * _e363) - 1f);
param_14 = 0.7f;
let _e372 = rot_f((&param_14));
local_1 = (_e355 * 0.42f);
local_2 = (((_e372 * _e357) * 2f) + vec2<f32>(4f, 4f));
local_3 = (_e359 + (_e355 * (1f - sqrt(((_e365 * _e365) + 0.002f)))));
continue;
} else {
break;
}
continuing {
let _e418 = local_1;
phi_4377_ = _e418;
let _e421 = local_2;
phi_4376_ = _e421;
let _e424 = local_3;
phi_4375_ = _e424;
phi_4374_ = (_e361 + 1i);
}
}
let _e378 = (*x);
param_15 = (_e378 * 1.1f);
let _e380 = noise_f((&param_15));
let _e382 = (*fine);
let _e384 = (*x);
param_16 = ((_e384 * 3.1f) + vec2<f32>(2f, 2f));
let _e387 = noise_f((&param_16));
let _e390 = (*fine);
let _e395 = local;
return mix((((_e380 * 0.85f) + ((0.15f * _e382) * _e387)) + (0.075f * (1f - _e390))), (0.75f * _e395), -(_e328));
}
let _e399 = (*x);
param_17 = (_e399 * 1.1f);
let _e401 = noise_f((&param_17));
let _e403 = (*fine);
let _e405 = (*x);
param_18 = ((_e405 * 3.1f) + vec2<f32>(2f, 2f));
let _e408 = noise_f((&param_18));
let _e411 = (*fine);
return (((_e401 * 0.85f) + ((0.15f * _e403) * _e408)) + (0.075f * (1f - _e411)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e305 = (*n);
return fract((sin((_e305 * 127.1f)) * 43758.547f));
}
fn skWater_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 5>;
var x_1: vec2<f32>;
var param_19: f32;
var param_20: f32;
var y: vec2<f32>;
var s2_: vec2<f32>;
var param_21: f32;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: vec3<f32>;
var param_33: vec2<f32>;
var param_34: vec3<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec3<f32>;
var phi_4413_: f32;
var phi_4378_: f32;
var phi_4406_: f32;
var phi_4379_: f32;
var phi_4395_: vec3<f32>;
var phi_4389_: f32;
var phi_4385_: vec3<f32>;
var phi_4380_: i32;
var phi_4423_: f32;
var phi_2529_: bool;
var phi_4416_: f32;
var phi_4415_: f32;
var phi_4447_: f32;
var phi_4438_: f32;
var phi_4431_: f32;
var phi_4432_: f32;
var phi_4439_: f32;
var phi_4448_: f32;
var phi_4457_: f32;
var phi_4451_: f32;
var phi_4453_: f32;
var phi_4458_: f32;
var phi_4459_: f32;
var phi_4467_: f32;
var phi_4462_: vec2<f32>;
var phi_4461_: f32;
var phi_4460_: i32;
var local_4: f32;
var local_5: vec2<f32>;
var local_6: f32;
var local_7: vec2<f32>;
var phi_4463_: vec2<f32>;
var phi_4478_: f32;
var phi_4508_: vec3<f32>;
var phi_4551_: f32;
var phi_4381_: f32;
var phi_4382_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var phi_4399_: vec3<f32>;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: vec2<f32>;
var local_18: f32;
var local_19: vec3<f32>;
let _e329 = given.uDrone;
let _e331 = given.uPad;
let _e333 = given.uTexture;
let _e335 = given.uPhrase;
let _e337 = given.uHits;
lv = array<f32, 5>(_e329, _e331, _e333, _e335, _e337);
let _e340 = given.uTravel;
let _e341 = (_e340 * 0.08f);
let _e343 = given.uTime;
let _e344 = (_e343 * 0.07f);
let _e353 = given.uOwn[1i];
let _e354 = max(_e353, 0f);
let _e357 = given.uOwn[3i];
let _e358 = max(_e357, 0f);
let _e360 = max(-(_e357), 0f);
let _e363 = given.uOwn[2i];
let _e364 = max(_e363, 0f);
let _e367 = given.uOwn[7i];
let _e369 = max(-(_e367), 0f);
let _e372 = given.uOwn[5i];
let _e378 = ((3.1415927f * max(_e372, 0f)) - (1.5708f * max(-(_e353), 0f)));
let _e380 = max(-(_e372), 0f);
let _e381 = (_e378 != 0f);
phi_4413_ = 1f;
phi_4378_ = 0.5f;
if _e381 {
let _e388 = ((0.5f * abs(cos(_e378))) + (0.89f * abs(sin(_e378))));
phi_4413_ = (_e388 * 2f);
phi_4378_ = _e388;
}
let _e391 = phi_4413_;
let _e393 = phi_4378_;
let _e396 = given.uOwn[6i];
let _e397 = (_e396 < 0f);
phi_4406_ = _e393;
if _e397 {
phi_4406_ = (_e393 - (0.16f * _e396));
}
let _e401 = phi_4406_;
let _e404 = given.uOwn[0i];
if (_e404 == 0f) {
phi_4379_ = 1f;
} else {
phi_4379_ = exp2((-0.9f * _e404));
}
let _e409 = phi_4379_;
let _e411 = max(-(_e404), 0f);
let _e412 = max(_e404, 0f);
phi_4395_ = vec3<f32>(0f, 0f, 0f);
phi_4389_ = 1f;
phi_4385_ = vec3<f32>(0f, 0f, 0f);
phi_4380_ = 0i;
loop {
let _e414 = phi_4395_;
let _e416 = phi_4389_;
let _e418 = phi_4385_;
let _e420 = phi_4380_;
local_8 = _e418;
local_9 = _e416;
local_10 = _e416;
local_11 = _e416;
local_12 = _e414;
local_13 = _e414;
local_19 = _e414;
if (_e420 < 10i) {
let _e422 = f32(_e420);
let _e423 = (_e422 * 0.11111111f);
let _e425 = ((_e420 * 3i) + 1i);
let _e432 = (_e425 - (i32(floor((f32(_e425) / f32(5i)))) * 5i));
let _e434 = lv[_e432];
let _e435 = (_e422 * 17.3f);
let _e436 = (_e435 + 2f);
let _e437 = (*p_3);
let _e443 = (0.75f + (_e422 * 0.1f));
let _e444 = ((_e437 + (vec2<f32>((0.06f * sin(_e344)), (0.03f * cos((_e343 * 0.05f)))) * (1f - (_e422 * 0.2777778f)))) * _e443);
x_1 = _e444;
if _e381 {
param_19 = _e378;
let _e445 = rot_f((&param_19));
let _e446 = x_1;
x_1 = (_e445 * _e446);
}
phi_4423_ = _e434;
if (_e411 > 0f) {
phi_4423_ = (_e434 * (1f - (_e411 * (1f - (step(1.5f, _e422) * step(_e422, 6.5f))))));
}
let _e457 = phi_4423_;
let _e461 = clamp((abs((_e423 - 0.4f)) * 1.3f), 0f, 1f);
let _e462 = (1f - _e461);
param_20 = _e436;
let _e463 = hash11_f((&param_20));
let _e470 = (0.06f * sin(((_e343 * 0.11f) + _e436)));
let _e471 = ((((_e463 - 0.5f) * 1.5f) * _e443) + _e470);
let _e472 = (0.5f * _e443);
let _e474 = x_1[1u];
phi_2529_ = _e381;
if !(_e381) {
phi_2529_ = _e397;
}
let _e478 = phi_2529_;
phi_4416_ = (_e472 - _e474);
phi_4415_ = _e471;
if _e478 {
let _e480 = x_1[1u];
phi_4416_ = ((_e401 * _e443) - _e480);
phi_4415_ = (_e471 * mix(1f, 0.62f, clamp((_e391 - 1f), 0f, 1f)));
}
let _e487 = phi_4416_;
let _e489 = phi_4415_;
let _e490 = (_e354 > 0f);
phi_4447_ = 1f;
phi_4438_ = _e489;
phi_4431_ = _e487;
if _e490 {
let _e491 = (_e444 - vec2<f32>(0f, 0.02f));
y = _e491;
let _e498 = y[1u];
let _e500 = y[0u];
let _e503 = (atan2(_e498, (_e500 + 0.00001f)) - ((6.2831855f * fract(((0.618f * _e422) + 0.13f))) + _e470));
let _e508 = (_e503 - (6.2831855f * floor(((_e503 * 0.15915494f) + 0.5f))));
let _e509 = length(_e491);
let _e514 = x_1;
x_1 = mix(_e514, vec2<f32>((_e508 * (0.12f + (0.5f * _e509))), -(_e509)), vec2(_e354));
phi_4447_ = mix(1f, smoothstep(3.1f, 2.2f, abs(_e508)), smoothstep(0f, 0.3f, _e354));
phi_4438_ = (_e489 * (1f - _e354));
phi_4431_ = mix(_e487, ((_e509 * 1.15f) - 0.03f), _e354);
}
let _e528 = phi_4447_;
let _e530 = phi_4438_;
let _e532 = phi_4431_;
s2_ = vec2<f32>(2f, 1.5f);
if (_e404 != 0f) {
let _e536 = s2_;
s2_ = (_e536 * exp2((_e404 * 0.75f)));
}
if (_e364 > 0f) {
let _e541 = s2_;
s2_ = (_e541 * mix(vec2<f32>(1f, 1f), vec2<f32>(3.4f, 0.22f), vec2(_e364)));
}
let _e544 = x_1[0u];
let _e546 = s2_[0u];
let _e549 = x_1[1u];
let _e551 = s2_[1u];
param_21 = (_e435 + 3f);
let _e554 = hash11_f((&param_21));
let _e558 = s2_[1u];
param_22 = vec2<f32>(((_e544 * _e546) + _e436), ((_e549 * _e551) + ((_e341 * (0.8f + (0.4f * _e554))) * (_e558 * 0.6666667f))));
param_23 = _e462;
let _e563 = skInk_f((&param_22), (&param_23));
param_24 = (_e435 + 7f);
let _e567 = hash11_f((&param_24));
let _e570 = ((0.1f + (1.15f * _e457)) * (0.75f + (0.5f * _e567)));
phi_4432_ = _e570;
if _e381 {
phi_4432_ = (_e570 * _e391);
}
let _e573 = phi_4432_;
let _e581 = (((0.035f + (0.15f * clamp((_e532 / max(_e573, 0.2f)), 0f, 1f))) + (0.04f * _e457)) * _e409);
phi_4439_ = _e581;
if _e490 {
phi_4439_ = (_e581 * (1f + (1.1f * _e354)));
}
let _e586 = phi_4439_;
let _e587 = x_1[0u];
let _e589 = (_e563 - 0.5f);
let _e592 = (((_e587 - _e530) + (_e589 * 0.3f)) / _e586);
let _e596 = (_e573 * 0.55f);
let _e597 = (_e589 * 0.4f);
let _e601 = smoothstep(-0.02f, 0.06f, _e532);
let _e602 = ((exp((-(_e592) * _e592)) * smoothstep(_e573, _e596, (_e532 + _e597))) * _e601);
phi_4448_ = _e602;
if (_e412 > 0f) {
let _e605 = (_e592 + (0.42f / _e586));
param_25 = (_e435 + 5f);
let _e607 = hash11_f((&param_25));
let _e611 = (_e592 - ((0.31f + (0.2f * _e607)) / _e586));
phi_4448_ = max(_e602, (((_e412 * (exp((-(_e605) * _e605)) + exp((-(_e611) * _e611)))) * smoothstep(_e573, _e596, ((_e532 * 1.25f) + _e597))) * _e601));
}
let _e627 = phi_4448_;
let _e628 = (_e627 * _e528);
phi_4457_ = _e628;
if (_e380 > 0f) {
let _e630 = x_1;
param_26 = (((_e630 * 1.3f) + vec2((_e436 * 3f))) + vec2((_e563 * 0.7f)));
let _e638 = noise_f((&param_26));
phi_4457_ = mix(_e628, max(_e628, (smoothstep(0.35f, 0.62f, _e638) * clamp((0.25f + (_e457 * 1.4f)), 0f, 1f))), _e380);
}
let _e647 = phi_4457_;
let _e648 = mix(6f, 11f, _e462);
phi_4451_ = _e648;
if (_e396 != 0f) {
phi_4451_ = (_e648 * exp2((_e396 * select(2.2f, 1f, (_e396 > 0f)))));
}
let _e656 = phi_4451_;
let _e658 = ((_e563 * _e656) + _e436);
let _e659 = fract(_e658);
let _e660 = x_1[0u];
let _e663 = x_1[1u];
param_27 = (vec2<f32>(((_e660 * 2.5f) + _e436), ((_e663 * 1.4f) + _e341)) + vec2((_e563 * 3f)));
let _e670 = noise_f((&param_27));
let _e671 = smoothstep(0.25f, 0.75f, _e670);
let _e683 = (((((_e659 * _e659) * _e659) + ((0.8f * pow(_e659, 16f)) * _e462)) * smoothstep(1f, mix(0.8f, 0.95f, _e462), _e659)) * (0.15f + (0.85f * _e671)));
let _e686 = given.uOwn[4i];
phi_4453_ = _e683;
if (_e686 > 0f) {
phi_4453_ = mix(_e683, (0.2f + ((0.75f * smoothstep(0.1f, 0.9f, _e563)) * smoothstep(0.2f, 0.8f, (_e671 + 0.3f)))), _e686);
}
let _e696 = phi_4453_;
let _e697 = (_e686 < 0f);
phi_4458_ = _e696;
if _e697 {
let _e698 = fwidth(_e658);
let _e699 = max(_e698, 0.0001f);
phi_4458_ = mix(_e696, ((1.2f * (1f - smoothstep((0.35f * _e699), ((1.35f * _e699) + 0.004f), abs((fract((_e658 + 0.5f)) - 0.5f))))) * smoothstep(0.9f, 0.3f, _e699)), -(_e686));
}
let _e715 = phi_4458_;
let _e718 = (_e647 * (0.04f + (0.96f * _e715)));
phi_4467_ = _e718;
if _e697 {
if (_e647 > 0f) {
phi_4459_ = (smoothstep(0.02f, 0.3f, _e647) * _e715);
} else {
phi_4459_ = 0f;
}
let _e723 = phi_4459_;
phi_4467_ = mix(_e718, _e723, -(_e686));
}
let _e727 = phi_4467_;
phi_4478_ = _e727;
if _e397 {
phi_4462_ = vec2<f32>(0f, 0f);
phi_4461_ = 0f;
phi_4460_ = 0i;
loop {
let _e729 = phi_4462_;
let _e731 = phi_4461_;
let _e733 = phi_4460_;
local_4 = _e731;
local_5 = _e729;
local_6 = _e731;
local_7 = _e729;
if (_e733 < 4i) {
let _e735 = f32(_e733);
param_28 = (_e436 + (2.7f * _e735));
let _e738 = hash11_f((&param_28));
param_29 = ((_e435 + 11.1f) + (1.3f * _e735));
let _e742 = hash11_f((&param_29));
let _e747 = fract((_e738 + (_e341 * (0.35f + (0.3f * _e742)))));
let _e759 = ((((((0.028f + ((0.1f * _e742) * _e742)) * (0.5f + (0.85f * _e457))) * _e443) * _e409) * smoothstep(0f, 0.2f, _e747)) * smoothstep(1f, 0.8f, _e747));
let _e760 = x_1;
let _e777 = (_e760 - vec2<f32>(((_e530 + (_e472 * (_e738 - 0.5f))) + (0.03f * sin(((_e343 * 0.21f) + (_e738 * 40f))))), ((mix(_e401, -(_e401), _e747) * _e443) * mix(1.15f, 0.75f, clamp(_e353, 0f, 1f)))));
let _e782 = (dot(_e777, _e777) + ((0.25f * _e759) * _e759));
let _e783 = ((_e759 * _e759) / _e782);
local_17 = (_e729 + ((_e777 * _e783) / vec2(_e782)));
local_18 = (_e731 + _e783);
continue;
} else {
break;
}
continuing {
let _e1129 = local_17;
phi_4462_ = _e1129;
let _e1132 = local_18;
phi_4461_ = _e1132;
phi_4460_ = (_e733 + 1i);
}
}
let _e791 = local_4;
let _e792 = fwidth(_e791);
let _e796 = (max(_e792, 0.001f) * (1.2f + (10f * _e461)));
let _e798 = local_5;
let _e802 = local_6;
let _e803 = (_e802 - 0.8f);
let _e806 = sqrt(clamp((_e803 * 0.3125f), 0f, 1f));
let _e809 = local_7;
let _e810 = (_e809 / vec2((length(_e798) + 0.00001f)));
phi_4463_ = _e810;
if _e381 {
param_30 = _e378;
let _e811 = rot_f((&param_30));
phi_4463_ = (_e810 * _e811);
}
let _e814 = phi_4463_;
let _e819 = (_e814 * sqrt(max((1f - (_e806 * _e806)), 0f)));
let _e824 = normalize(vec3<f32>(_e819.x, _e819.y, (_e806 + 0.05f)));
let _e828 = clamp(dot(_e824, vec3<f32>(-0.5f, 0.6f, 0.62f)), 0f, 1f);
let _e829 = (1f - _e806);
phi_4478_ = mix(_e727, (smoothstep(-(_e796), _e796, _e803) * ((((0.1f + (0.35f * _e828)) + (0.8f * smoothstep(0.93f, 0.985f, _e828))) + (0.75f * pow(clamp(dot(_e824, vec3<f32>(0.5f, -0.62f, 0.5f)), 0f, 1f), 3f))) + (((0.3f * _e829) * _e829) * _e829))), -(_e396));
}
let _e848 = phi_4478_;
let _e851 = given.uKind[_e432];
param_31 = _e851;
let _e852 = skDeep_f((&param_31));
let _e866 = x_1;
let _e881 = given.uCue;
let _e882 = max(_e337, _e881);
let _e889 = (length(((_e866 - vec2<f32>((0.4f * sin(((_e343 * 0.31f) + 1f))), (0.02f + (0.14f * cos((_e343 * 0.27f)))))) + vec2((_e589 * 0.08f)))) - ((0.4f * (1f - _e882)) * (1f + step(_e337, _e881))));
let _e892 = given.uKind[4i];
param_32 = _e892;
let _e893 = skDeep_f((&param_32));
let _e910 = ((((mix(_e852, vec3<f32>(1f, 1f, 1f), vec3(((0.25f * clamp((_e715 - 0.6f), 0f, 1f)) * _e647))) * _e848) * (0.05f + (1.7f * _e457))) * (0.45f + (0.55f * _e462))) + ((((((_e893 + vec3<f32>(0.25f, 0.25f, 0.25f)) * _e882) * exp(((-(_e889) * _e889) * 300f))) * (0.3f + _e715)) * exp(-(pow(((_e423 - 0.35f) * 4f), 2f)))) * 1.3f));
phi_4508_ = _e910;
if (_e367 > 0f) {
let _e915 = ((_e444 * 90f) + vec2<f32>(_e436, (_e340 * 4.7999997f)));
param_33 = (floor(_e915) + vec2(_e422));
let _e919 = hash21_f((&param_33));
phi_4508_ = (_e910 + (((((_e852 + vec3<f32>(0.35f, 0.35f, 0.35f)) * ((((_e367 * smoothstep(0.86f, 0.99f, _e919)) * smoothstep(0.4f, 0.1f, length((fract(_e915) - vec2<f32>(0.5f, 0.5f))))) * (0.5f + (0.5f * sin(((_e343 * (0.5f + _e919)) + (_e919 * 90f)))))) * smoothstep(0.1f, 0.7f, (_e848 + (0.5f * _e647))))) * (0.15f + (1.6f * _e457))) * _e462) * 1.6f));
}
let _e948 = phi_4508_;
local_14 = (_e414 + (_e948 * _e416));
local_16 = (_e418 + ((((vec3<f32>(1.12f, 1.12f, 1.12f) - (sqrt(_e852) * 0.95f)) * _e848) * (0.1f + (1.9f * _e457))) * (0.55f + (0.45f * _e462))));
if _e397 {
phi_4551_ = (1f - ((mix(0.6f, 0.95f, -(_e396)) * clamp((_e848 * 2f), 0f, 1f)) * clamp((_e457 * 3f), 0f, 1f)));
} else {
phi_4551_ = (1f - ((0.6f * _e848) * clamp((_e457 * 3f), 0f, 1f)));
}
let _e977 = phi_4551_;
local_15 = (_e416 * _e977);
continue;
} else {
break;
}
continuing {
let _e1103 = local_14;
phi_4395_ = _e1103;
let _e1106 = local_15;
phi_4389_ = _e1106;
let _e1109 = local_16;
phi_4385_ = _e1109;
phi_4380_ = (_e420 + 1i);
}
}
let _e980 = (_e360 > 0f);
let _e981 = (_e369 > 0f);
let _e1152 = local_19;
phi_4399_ = _e1152;
if ((_e980 || _e981) || (_e358 > 0f)) {
let _e985 = (*p_3);
if _e981 {
let _e987 = length((_e985 - vec2<f32>(0.12f, 0.06f)));
let _e990 = max((_e987 - 0.25f), 0f);
phi_4381_ = (_e369 * (smoothstep(0.262f, 0.25f, _e987) + (0.35f * exp((_e990 * -5f)))));
} else {
phi_4381_ = 0f;
}
let _e998 = phi_4381_;
phi_4382_ = vec3<f32>(0f, 0f, 0f);
if _e980 {
let _e1001 = given.uKind[0i];
param_34 = _e1001;
let _e1002 = skDeep_f((&param_34));
let _e1007 = (*p_3)[1u];
let _e1009 = (*p_3)[0u];
let _e1011 = (*p_3)[1u];
param_35 = vec2<f32>(((_e1009 * 3f) + _e1011), _e344);
let _e1014 = noise_f((&param_35));
let _e1022 = given.uLevel;
let _e1026 = (*p_3)[0u];
let _e1028 = (*p_3)[1u];
param_36 = vec2<f32>((((_e1026 * 4f) + (_e1028 * 1.6f)) + (0.05f * _e343)), (0.04f * _e343));
let _e1035 = noise_f((&param_36));
let _e1038 = (*p_3)[1u];
phi_4382_ = ((((((_e1002 * 0.5f) + vec3<f32>(0.012f, 0.012f, 0.012f)) * _e360) * (0.2f + (0.95f * smoothstep(-0.55f, 0.6f, (_e1007 + (0.12f * _e1014)))))) * (0.8f + (0.4f * _e1022))) * (0.75f + ((0.6f * smoothstep(0.35f, 0.8f, _e1035)) * smoothstep(-0.5f, 0.5f, _e1038))));
}
let _e1044 = phi_4382_;
let _e1047 = given.uKind[3i];
param_37 = _e1047;
let _e1048 = skDeep_f((&param_37));
let _e1053 = given.uLevel;
let _e1059 = local_8;
let _e1060 = -(_e1059);
let _e1063 = (*p_3);
let _e1074 = local_9;
let _e1076 = local_10;
let _e1078 = local_11;
let _e1083 = local_12;
let _e1090 = local_13;
phi_4399_ = mix((((_e1044 + ((((_e1048 * 0.6f) + vec3<f32>(0.42f, 0.4f, 0.36f)) * _e998) * (0.8f + (0.4f * _e1053)))) * mix(vec3<f32>(_e1074, _e1076, _e1078), exp((_e1060 * 1.1f)), vec3<f32>(0.6f, 0.6f, 0.6f))) + _e1083), (((((vec3<f32>(0.93f, 0.915f, 0.88f) * (0.8f + (0.3f * smoothstep(0.9f, 0f, length((_e1063 - vec2<f32>(-0.2f, 0.15f))))))) + vec3((_e998 * 0.2f))) * exp((_e1060 * 3.6f))) * 2.1f) + (_e1090 * 0.15f)), vec3(_e358));
}
let _e1096 = phi_4399_;
return _e1096;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_224_: bool;
var phi_231_: bool;
var phi_238_: bool;
let _e306 = (*uv)[0u];
let _e307 = (_e306 < 0f);
phi_224_ = _e307;
if !(_e307) {
let _e309 = (*uv)[0u];
phi_224_ = (_e309 > 1f);
}
let _e312 = phi_224_;
phi_231_ = _e312;
if !(_e312) {
let _e315 = (*uv)[1u];
phi_231_ = (_e315 < 0f);
}
let _e318 = phi_231_;
phi_238_ = _e318;
if !(_e318) {
let _e321 = (*uv)[1u];
phi_238_ = (_e321 > 1f);
}
let _e324 = phi_238_;
if _e324 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e325 = (*uv);
let _e326 = textureSample(uMapT, uMapS, _e325);
return _e326;
}
fn skCloth_f(x_2: ptr<function, vec2<f32>>) -> f32 {
var param_38: f32;
var w: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var y_1: vec2<f32>;
var param_41: f32;
var y_2: vec2<f32>;
var phi_4217_: f32;
var phi_4216_: f32;
var phi_4232_: f32;
var phi_4220_: f32;
var phi_4218_: i32;
var local_20: f32;
var phi_4221_: f32;
var phi_4228_: f32;
var phi_4224_: f32;
var phi_4231_: f32;
var phi_698_: bool;
var local_21: f32;
var local_22: f32;
let _e313 = given.uTravel;
let _e316 = given.uTime;
let _e318 = ((_e313 * 0.1f) + (_e316 * 0.02f));
let _e320 = given.uLevel;
let _e324 = given.uEnergy;
let _e326 = ((0.1f + (0.3f * _e320)) + (0.06f * _e324));
let _e327 = (*x_2);
let _e330 = given.uOwn[1i];
let _e331 = (_e330 < 0f);
if _e331 {
param_38 = (1.4f * _e330);
let _e333 = rot_f((&param_38));
let _e334 = (*x_2);
(*x_2) = ((_e333 * (_e334 - vec2<f32>(0f, 2.5f))) + vec2<f32>(0f, 2.5f));
}
let _e338 = skMany;
if (_e338 != 1f) {
let _e340 = skMany;
let _e341 = (*x_2);
(*x_2) = (_e341 * _e340);
}
let _e343 = (*x_2);
param_39 = ((_e343 * 0.3f) + vec2<f32>(_e318, 0f));
let _e347 = noise_f((&param_39));
let _e348 = (*x_2);
param_40 = ((_e348 * 0.3f) + vec2<f32>(5f, -(_e318)));
let _e353 = noise_f((&param_40));
w = vec2<f32>(_e347, _e353);
let _e357 = given.uOwn[2i];
let _e358 = max(_e357, 0f);
let _e359 = (_e358 > 0f);
if _e359 {
let _e360 = w;
w = mix(_e360, vec2<f32>(0.5f, 0.5f), vec2((0.97f * _e358)));
}
let _e365 = (*x_2)[0u];
let _e368 = (*x_2)[1u];
let _e372 = w[0u];
let _e376 = ((((_e365 * 2.6f) + (_e368 * 0.55f)) + (_e372 * 5f)) + (_e318 * 1.5f));
let _e377 = sin(_e376);
let _e378 = abs(_e377);
let _e381 = (_e378 * (1.6f - (0.6f * _e378)));
let _e382 = (*x_2)[0u];
let _e384 = (*x_2)[1u];
let _e388 = w[1u];
let _e396 = (0.5f + (0.5f * sin((((((_e382 * 6.1f) + (_e384 * 1.6f)) + (_e388 * 7f)) + (1.3f * _e377)) - _e318))));
phi_4217_ = _e396;
phi_4216_ = _e381;
if _e359 {
let _e398 = fract((_e376 * 0.31830987f));
phi_4217_ = (_e396 * (1f - _e358));
phi_4216_ = mix(_e381, (1.3f * min((_e398 * 1.25f), ((1f - _e398) * 5f))), _e358);
}
let _e408 = phi_4217_;
let _e410 = phi_4216_;
let _e411 = w[1u];
let _e415 = w[0u];
let _e420 = w[0u];
let _e421 = w[1u];
let _e425 = ((_e326 * ((_e410 * (0.5f + _e411)) + ((0.3f * _e408) * (0.25f + _e415)))) + (0.16f * ((_e420 + _e421) - 1f)));
phi_4221_ = _e425;
if (_e357 < 0f) {
let _e427 = (*x_2);
let _e429 = w;
y_1 = (((_e427 * 0.5f) + (_e429 * 0.9f)) + vec2((_e318 * 0.2f)));
phi_4232_ = 0.8f;
phi_4220_ = 0f;
phi_4218_ = 0i;
loop {
let _e436 = phi_4232_;
let _e438 = phi_4220_;
let _e440 = phi_4218_;
local_20 = _e438;
if (_e440 < 5i) {
let _e443 = y_1[1u];
let _e450 = y_1[0u];
y_1[0u] = (_e450 + (0.9f * abs((fract((_e443 * 0.8f)) - 0.5f))));
let _e452 = y_1[0u];
param_41 = 1.15f;
let _e458 = rot_f((&param_41));
let _e459 = y_1;
y_1 = (((_e458 * _e459) * 1.4f) + vec2<f32>(3.1f, 3.1f));
local_21 = (_e436 * 0.7f);
local_22 = (_e438 + (_e436 * abs((fract(_e452) - 0.5f))));
continue;
} else {
break;
}
continuing {
let _e597 = local_21;
phi_4232_ = _e597;
let _e600 = local_22;
phi_4220_ = _e600;
phi_4218_ = (_e440 + 1i);
}
}
let _e469 = local_20;
let _e472 = w[0u];
let _e473 = w[1u];
phi_4221_ = mix(_e425, ((((0.2f + (0.9f * _e326)) * 1.5f) * (_e469 - 0.35f)) + (0.16f * ((_e472 + _e473) - 1f))), -(_e357));
}
let _e481 = phi_4221_;
phi_4228_ = _e410;
phi_4224_ = _e481;
if (_e330 > 0f) {
let _e483 = (_e327 - vec2<f32>(0.15f, 1.75f));
y_2 = _e483;
let _e484 = length(_e483);
let _e487 = y_2[1u];
let _e489 = y_2[0u];
let _e491 = atan2(_e487, (_e489 + 0.00001f));
let _e495 = skMany;
let _e497 = w[0u];
let _e498 = w[1u];
let _e501 = (((4f * log((_e484 + 0.1601f))) * _e495) + (2.2f * (_e497 - _e498)));
let _e507 = abs(sin((((2f * _e491) + _e501) - (_e318 * 2f))));
let _e511 = w[1u];
let _e518 = (_e507 * (1.6f - (0.6f * _e507)));
let _e531 = skTall;
phi_4228_ = mix(_e410, _e518, _e330);
phi_4224_ = mix(_e481, (((((_e326 * smoothstep(0f, 1.1f, (_e484 + 0.0001f))) * ((1.35f * _e518) + (0.35f * abs(sin((((3f * _e491) - (1.6f * _e501)) + (2f * _e511))))))) + (0.45f * exp(((-0.0001f - _e484) * 1.1f)))) - 0.1f) / _e531), _e330);
}
let _e536 = phi_4228_;
let _e538 = phi_4224_;
let _e539 = skMany;
phi_4231_ = _e538;
if (_e539 != 1f) {
let _e541 = skTall;
phi_4231_ = (_e538 * _e541);
}
let _e544 = phi_4231_;
let _e545 = skMany;
let _e546 = (_e545 != 1f);
phi_698_ = _e546;
if !(_e546) {
phi_698_ = _e331;
}
let _e549 = phi_698_;
if _e549 {
(*x_2) = _e327;
}
let _e550 = (*x_2)[0u];
let _e552 = given.uCue;
let _e557 = (*x_2)[1u];
let _e559 = ((_e550 - (-8f + (16f * (1f - _e552)))) - (0.4f * _e557));
let _e569 = (*x_2);
let _e570 = skTap;
let _e575 = skTap[2u];
let _e576 = (length((_e569 - _e570.xy)) - _e575);
let _e578 = given.uHits;
let _e588 = skTap[2u];
return ((_e544 + (((0.3f * _e552) * exp(((-(_e559) * _e559) * 0.6f))) * (0.6f + _e536))) + ((((0.11f * _e578) * sin((_e576 * 7f))) * exp(((-(_e576) * _e576) * 1.6f))) / (1f + (0.4f * _e588))));
}
fn skSky_f(rd: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var phi_4234_: vec3<f32>;
var phi_4233_: vec3<f32>;
let _e309 = (*rd)[1u];
let _e312 = clamp(((_e309 * 2.2f) + 0.1f), 0f, 1f);
let _e315 = given.uOwn[3i];
phi_4234_ = vec3<f32>(0f, 0f, 0f);
if (_e315 > 0f) {
let _e321 = given.uLevel;
phi_4234_ = ((mix(vec3<f32>(0.8f, 0.77f, 0.73f), vec3<f32>(0.5f, 0.55f, 0.6f), vec3(_e312)) * _e315) * (0.9f + (0.2f * _e321)));
}
let _e326 = phi_4234_;
phi_4233_ = _e326;
if (_e315 < 0f) {
let _e331 = given.uKind[1i];
param_42 = _e331;
let _e332 = skDeep_f((&param_42));
let _e337 = given.uKind[0i];
param_43 = _e337;
let _e338 = skDeep_f((&param_43));
let _e345 = given.uLevel;
phi_4233_ = ((mix(((_e332 * 0.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)), (_e338 * 0.12f), vec3(sqrt(_e312))) * -(_e315)) * (0.7f + (0.4f * _e345)));
}
let _e350 = phi_4233_;
return _e350;
}
fn skSatin_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd_1: vec3<f32>;
var param_44: f32;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: vec2<f32>;
var q_1: vec3<f32>;
var param_48: vec2<f32>;
var q_2: vec3<f32>;
var param_49: vec2<f32>;
var q_3: vec3<f32>;
var param_50: vec2<f32>;
var n_1: vec3<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var y_3: vec2<f32>;
var f_1: vec2<f32>;
var param_53: vec2<f32>;
var L: vec3<f32>;
var param_54: vec2<f32>;
var pc: vec4<f32>;
var param_55: vec2<f32>;
var param_56: vec3<f32>;
var y_4: vec2<f32>;
var c_7: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec2<f32>;
var r_1: vec3<f32>;
var param_61: vec2<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec2<f32>;
var phi_4235_: f32;
var phi_4369_: f32;
var phi_4237_: f32;
var phi_4236_: i32;
var phi_4368_: f32;
var phi_4367_: f32;
var phi_4244_: f32;
var phi_4239_: f32;
var phi_4366_: f32;
var phi_4245_: f32;
var phi_4242_: i32;
var phi_4372_: f32;
var phi_4371_: f32;
var phi_4243_: f32;
var phi_4246_: f32;
var phi_4247_: f32;
var phi_4248_: f32;
var phi_4325_: f32;
var phi_4259_: f32;
var phi_4260_: f32;
var phi_4261_: f32;
var phi_4262_: vec3<f32>;
var phi_4263_: vec3<f32>;
var phi_4264_: vec3<f32>;
var phi_4253_: f32;
var phi_4254_: f32;
var phi_4255_: f32;
var phi_4256_: vec3<f32>;
var phi_4257_: vec3<f32>;
var phi_4258_: vec3<f32>;
var phi_4280_: f32;
var phi_4279_: vec3<f32>;
var phi_4278_: f32;
var phi_4314_: f32;
var phi_4313_: vec3<f32>;
var phi_4343_: vec3<f32>;
var phi_1698_: bool;
var phi_1705_: bool;
var phi_4350_: vec3<f32>;
var phi_4352_: vec3<f32>;
var phi_4355_: vec3<f32>;
var phi_4362_: vec3<f32>;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
let _e341 = given.uTime;
ro = vec3<f32>((0.5f * sin((_e341 * 0.04f))), 2.3f, -1.4f);
let _e347 = (*p_5)[0u];
let _e349 = (*p_5)[1u];
rd_1 = normalize(vec3<f32>(_e347, _e349, 1f));
let _e354 = given.uOwn[5i];
let _e355 = max(_e354, 0f);
let _e357 = max(-(_e354), 0f);
phi_4235_ = -0.66f;
if (_e354 != 0f) {
let _e368 = ro;
ro = (_e368 + vec3<f32>(0f, ((-0.75f * _e355) + (0.9f * _e357)), (3.4f * _e357)));
phi_4235_ = (-0.66f + ((0.5f * _e355) - (0.86f * _e357)));
}
let _e371 = phi_4235_;
if (_e354 == 0f) {
param_44 = -0.66f;
let _e373 = rot_f((&param_44));
let _e374 = rd_1;
let _e376 = (_e373 * _e374.yz);
rd_1[1u] = _e376.x;
rd_1[2u] = _e376.y;
} else {
param_45 = _e371;
let _e381 = rot_f((&param_45));
let _e382 = rd_1;
let _e384 = (_e381 * _e382.yz);
rd_1[1u] = _e384.x;
rd_1[2u] = _e384.y;
}
let _e396 = given.uHits;
skTap = vec3<f32>((1.4f * sin((_e341 * 0.23f))), (3f + cos((_e341 * 0.19f))), ((1f - _e396) * 3f));
let _e401 = rd_1[1u];
if (_e401 > -0.02f) {
let _e403 = rd_1;
param_46 = _e403;
let _e404 = (*p_5);
param_47 = _e404;
let _e405 = skSky_f((&param_46), (&param_47));
return _e405;
}
let _e407 = ro[1u];
let _e409 = rd_1[1u];
let _e412 = skTall;
phi_4369_ = ((_e407 - 0.7f) / -(_e409));
if (_e412 > 1f) {
let _e414 = ro[1u];
let _e415 = skTall;
let _e419 = rd_1[1u];
phi_4369_ = (max((_e414 - (0.7f * _e415)), 0.1f) / -(_e419));
}
let _e423 = phi_4369_;
phi_4237_ = _e423;
phi_4236_ = 0i;
phi_4368_ = _e423;
loop {
let _e425 = phi_4237_;
let _e427 = phi_4236_;
let _e429 = phi_4368_;
phi_4367_ = _e429;
phi_4244_ = _e425;
phi_4239_ = 0f;
if (_e427 < 40i) {
let _e431 = ro;
let _e432 = rd_1;
let _e434 = (_e431 + (_e432 * _e425));
q_1 = _e434;
let _e436 = q_1[1u];
param_48 = _e434.xz;
let _e438 = skCloth_f((&param_48));
let _e439 = (_e436 - _e438);
if (_e439 < 0f) {
phi_4367_ = _e429;
phi_4244_ = _e425;
phi_4239_ = 1f;
break;
}
let _e444 = (_e425 + max((_e439 * 0.5f), (0.008f * _e425)));
local_23 = _e444;
if (_e444 > 40f) {
phi_4367_ = _e425;
phi_4244_ = _e444;
phi_4239_ = 0f;
break;
}
continue;
} else {
break;
}
continuing {
let _e1120 = local_23;
phi_4237_ = _e1120;
phi_4236_ = (_e427 + 1i);
phi_4368_ = _e425;
}
}
let _e448 = phi_4367_;
let _e450 = phi_4244_;
let _e452 = phi_4239_;
phi_4243_ = _e450;
if (_e452 > 0.5f) {
phi_4366_ = _e448;
phi_4245_ = _e450;
phi_4242_ = 0i;
loop {
let _e455 = phi_4366_;
let _e457 = phi_4245_;
let _e459 = phi_4242_;
local_26 = _e457;
if (_e459 < 4i) {
let _e462 = (0.5f * (_e455 + _e457));
let _e463 = ro;
let _e464 = rd_1;
let _e466 = (_e463 + (_e464 * _e462));
q_2 = _e466;
let _e468 = q_2[1u];
param_49 = _e466.xz;
let _e470 = skCloth_f((&param_49));
if ((_e468 - _e470) < 0f) {
phi_4372_ = _e455;
phi_4371_ = _e462;
} else {
phi_4372_ = _e462;
phi_4371_ = _e457;
}
let _e474 = phi_4372_;
let _e476 = phi_4371_;
local_24 = _e474;
local_25 = _e476;
continue;
} else {
break;
}
continuing {
let _e1128 = local_24;
phi_4366_ = _e1128;
let _e1131 = local_25;
phi_4245_ = _e1131;
phi_4242_ = (_e459 + 1i);
}
}
let _e1137 = local_26;
phi_4243_ = _e1137;
}
let _e479 = phi_4243_;
let _e480 = ro;
let _e481 = rd_1;
let _e483 = (_e480 + (_e481 * _e479));
q_3 = _e483;
let _e485 = (0.006f + (0.003f * _e479));
let _e486 = _e483.xz;
param_50 = _e486;
let _e487 = skCloth_f((&param_50));
param_51 = (_e486 + vec2<f32>(_e485, 0f));
let _e490 = skCloth_f((&param_51));
param_52 = (_e486 + vec2<f32>(0f, _e485));
let _e494 = skCloth_f((&param_52));
n_1 = normalize(vec3<f32>((_e487 - _e490), _e485, (_e487 - _e494)));
let _e500 = given.uOwn[3i];
let _e501 = max(_e500, 0f);
let _e506 = given.uOwn[4i];
let _e507 = max(_e506, 0f);
let _e509 = max(-(_e506), 0f);
let _e512 = given.uOwn[7i];
let _e513 = max(_e512, 0f);
let _e515 = max(-(_e512), 0f);
phi_4325_ = 0f;
if (_e509 > 0f) {
let _e518 = q_3[0u];
let _e522 = q_3[2u];
let _e524 = (vec2<f32>((_e518 + (0.35f * _e487)), _e522) * 26f);
y_3 = _e524;
let _e526 = y_3[0u];
let _e529 = y_3[1u];
let _e531 = (floor(_e526) + floor(_e529));
f_1 = (fract(_e524) - vec2<f32>(0.5f, 0.5f));
let _e543 = (_e509 * (1f / (1f + (((0.02f * _e479) * _e479) * _e479))));
let _e544 = ((_e531 - (floor((_e531 / 2f)) * 2f)) < 0.5f);
if _e544 {
let _e546 = f_1[0u];
let _e550 = f_1[1u];
phi_4246_ = (cos((3.1415927f * _e546)) * (0.75f + (0.25f * cos((6.2831855f * _e550)))));
} else {
let _e557 = f_1[1u];
let _e561 = f_1[0u];
phi_4246_ = (cos((3.1415927f * _e557)) * (0.75f + (0.25f * cos((6.2831855f * _e561)))));
}
let _e568 = phi_4246_;
param_53 = (_e524 * vec2<f32>(0.13f, 1f));
let _e571 = noise_f((&param_53));
let _e576 = n_1;
if _e544 {
let _e579 = f_1[0u];
phi_4247_ = _e579;
} else {
phi_4247_ = 0f;
}
let _e581 = phi_4247_;
if _e544 {
phi_4248_ = 0f;
} else {
let _e583 = f_1[1u];
phi_4248_ = _e583;
}
let _e585 = phi_4248_;
n_1 = normalize((_e576 + (vec3<f32>(_e581, 0f, _e585) * (_e543 * 0.45f))));
phi_4325_ = (_e543 * ((_e568 - 0.55f) + (0.5f * (_e571 - 0.5f))));
}
let _e591 = phi_4325_;
L = vec3<f32>(-0.7671953f, 0.6027963f, -0.21919864f);
let _e592 = rd_1;
let _e593 = -(_e592);
let _e597 = given.uLevel;
let _e598 = (0.3f * _e597);
let _e601 = given.uEnergy;
param_54 = (_e486 + vec2<f32>(-0.15343906f, -0.04383973f));
let _e605 = skCloth_f((&param_54));
let _e608 = L[1u];
let _e613 = clamp((1f - (5f * ((_e605 - _e487) - (_e608 * 0.12f)))), 0f, 1f);
let _e617 = clamp((0.3f + ((0.9f * _e487) / ((0.1f + _e598) + (0.06f * _e601)))), 0f, 1f);
let _e619 = q_3[0u];
let _e621 = q_3[2u];
let _e627 = q_3[2u];
param_55 = vec2<f32>((((_e619 / (4.2f + (0.6f * _e621))) * 0.5f) + 0.5f), (1f - ((_e627 + 0.7f) * 0.10526316f)));
let _e632 = piece_f((&param_55));
pc = _e632;
let _e635 = pc[3u];
param_56 = (_e632.xyz / vec3(max(_e635, 0.02f)));
let _e639 = skDeep_f((&param_56));
let _e640 = pc[3u];
let _e641 = pc[3u];
let _e644 = (_e640 * (0.3f + (1.5f * _e641)));
let _e647 = given.uOwn[6i];
phi_4314_ = _e644;
phi_4313_ = _e639;
if (_e647 != 0f) {
let _e649 = q_3[0u];
let _e652 = q_3[2u];
let _e653 = vec2<f32>((_e649 + (0.4f * _e487)), _e652);
y_4 = _e653;
let _e654 = (0.02f * _e479);
if (_e647 < 0f) {
let _e658 = y_4[0u];
let _e660 = ((_e658 * 1.15f) + 20f);
let _e661 = floor(_e660);
let _e665 = (_e661 - (floor((_e661 / 4f)) * 4f));
let _e666 = fract(_e660);
let _e667 = (_e665 < 0.5f);
if _e667 {
let _e669 = given.uDrone;
phi_4261_ = _e669;
} else {
if (_e665 < 1.5f) {
let _e672 = given.uPad;
phi_4260_ = _e672;
} else {
if (_e665 < 2.5f) {
let _e675 = given.uTexture;
phi_4259_ = _e675;
} else {
let _e677 = given.uPhrase;
phi_4259_ = _e677;
}
let _e679 = phi_4259_;
phi_4260_ = _e679;
}
let _e681 = phi_4260_;
phi_4261_ = _e681;
}
let _e683 = phi_4261_;
if _e667 {
let _e686 = given.uKind[0i];
phi_4264_ = _e686;
} else {
if (_e665 < 1.5f) {
let _e690 = given.uKind[1i];
phi_4263_ = _e690;
} else {
if (_e665 < 2.5f) {
let _e694 = given.uKind[2i];
phi_4262_ = _e694;
} else {
let _e697 = given.uKind[3i];
phi_4262_ = _e697;
}
let _e699 = phi_4262_;
phi_4263_ = _e699;
}
let _e701 = phi_4263_;
phi_4264_ = _e701;
}
let _e703 = phi_4264_;
let _e709 = ((0.04f + _e654) * 0.5f);
phi_4280_ = _e683;
phi_4279_ = _e703;
phi_4278_ = (((smoothstep(0.05f, (_e654 + 0.09f), _e666) * smoothstep(0.75f, (0.71f - _e654), _e666)) + ((0.6f * smoothstep(0.82f, (0.82f + _e709), _e666)) * smoothstep(0.92f, (0.92f - _e709), _e666))) * -(_e647));
} else {
c_7 = (_e653 * 2.1f);
let _e721 = c_7[1u];
let _e722 = floor(_e721);
let _e729 = c_7[0u];
c_7[0u] = (_e729 + (0.5f * (_e722 - (floor((_e722 / 2f)) * 2f))));
let _e731 = c_7;
param_57 = (floor(_e731) + vec2<f32>(3.3f, 3.3f));
let _e736 = hash21_f((&param_57));
let _e738 = floor((_e736 * 4f));
let _e739 = (_e738 < 0.5f);
if _e739 {
let _e741 = given.uDrone;
phi_4255_ = _e741;
} else {
if (_e738 < 1.5f) {
let _e744 = given.uPad;
phi_4254_ = _e744;
} else {
if (_e738 < 2.5f) {
let _e747 = given.uTexture;
phi_4253_ = _e747;
} else {
let _e749 = given.uPhrase;
phi_4253_ = _e749;
}
let _e751 = phi_4253_;
phi_4254_ = _e751;
}
let _e753 = phi_4254_;
phi_4255_ = _e753;
}
let _e755 = phi_4255_;
if _e739 {
let _e758 = given.uKind[0i];
phi_4258_ = _e758;
} else {
if (_e738 < 1.5f) {
let _e762 = given.uKind[1i];
phi_4257_ = _e762;
} else {
if (_e738 < 2.5f) {
let _e766 = given.uKind[2i];
phi_4256_ = _e766;
} else {
let _e769 = given.uKind[3i];
phi_4256_ = _e769;
}
let _e771 = phi_4256_;
phi_4257_ = _e771;
}
let _e773 = phi_4257_;
phi_4258_ = _e773;
}
let _e775 = phi_4258_;
phi_4280_ = _e755;
phi_4279_ = _e775;
phi_4278_ = (_e647 * smoothstep((_e654 + 0.29999998f), (0.22f - _e654), length((fract(_e731) - vec2<f32>(0.5f, 0.5f)))));
}
let _e782 = phi_4280_;
let _e784 = phi_4279_;
let _e786 = phi_4278_;
let _e790 = (_e786 * exp((_e479 * -0.04f)));
param_58 = _e784;
let _e791 = skDeep_f((&param_58));
phi_4314_ = mix((_e644 * (1f - (0.55f * abs(_e647)))), max(_e644, (0.45f + (0.9f * _e782))), _e790);
phi_4313_ = mix(_e639, (_e791 * (0.8f + (0.5f * _e782))), vec3(_e790));
}
let _e806 = phi_4314_;
let _e808 = phi_4313_;
let _e809 = n_1;
let _e811 = clamp(dot(_e809, vec3<f32>(-0.7671953f, 0.6027963f, -0.21919864f)), 0f, 1f);
let _e812 = (_e808 * _e806);
let _e820 = clamp(dot(_e809, normalize((vec3<f32>(-0.7671953f, 0.6027963f, -0.21919864f) - _e592))), 0f, 1f);
let _e821 = pow(_e820, 14f);
let _e822 = pow(_e820, 90f);
let _e826 = pow((1f - clamp(dot(_e809, _e593), 0f, 1f)), 4f);
let _e828 = pc[3u];
let _e832 = mix(vec3<f32>(0.42f, 0.47f, 0.6f), mix(_e808, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(clamp((_e828 * 3f), 0f, 1f)));
let _e838 = (0.5f * _e597);
let _e853 = (((((_e812 * (0.06f + (((0.9f * _e811) * _e811) * _e613))) * _e617) + ((((_e832 * _e821) * (0.16f + (1.3f * _e806))) * _e613) * (0.7f + _e838))) + (((vec3<f32>(0.9f, 0.95f, 1f) * _e822) * (0.3f + (0.6f * _e806))) * _e613)) + (((_e832 * _e826) * (0.012f + (0.3f * _e806))) * _e617));
phi_4343_ = _e853;
if (_e357 > 0f) {
phi_4343_ = (_e853 * (1f - (0.5f * _e357)));
}
let _e859 = phi_4343_;
let _e860 = (_e500 != 0f);
phi_1698_ = _e860;
if !(_e860) {
phi_1698_ = (_e506 != 0f);
}
let _e864 = phi_1698_;
phi_1705_ = _e864;
if !(_e864) {
phi_1705_ = (_e512 != 0f);
}
let _e868 = phi_1705_;
phi_4362_ = _e859;
if _e868 {
let _e870 = clamp((1.25f * _e806), 0f, 1f);
let _e877 = given.uKind[0i];
param_59 = _e877;
let _e878 = skDeep_f((&param_59));
let _e893 = (mix(((vec3((0.02f * _e501)) + (vec3<f32>(0.8f, 0.775f, 0.735f) * _e501)) + (((_e878 * 0.55f) + vec3<f32>(0.012f, 0.012f, 0.012f)) * max(-(_e500), 0f))), mix(_e808, ((_e808 * 0.75f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(_e501)), vec3((_e870 * mix(1f, 0.85f, _e501)))) * (1f + (0.55f * _e591)));
let _e894 = n_1;
let _e898 = clamp((0.2f + (0.8f * dot(_e894, vec3<f32>(-0.7671953f, 0.6027963f, -0.21919864f)))), 0f, 1f);
let _e900 = n_1[1u];
let _e933 = mix(_e859, (((_e893 * (((((vec3<f32>(1.05f, 1f, 0.92f) * _e898) * _e898) * mix(0.25f, 1f, _e613)) * 1.25f) + (((vec3<f32>(0.62f, 0.7f, 0.82f) * (0.5f + (0.5f * _e900))) * (0.12f + (0.3f * _e501))) * (0.25f + (0.75f * _e617))))) * (0.85f + _e598)) + ((((mix(_e893, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)) * ((_e821 * 0.22f) + (_e822 * 0.3f))) * _e613) * (1f - _e509)) * (1f - _e507))), vec3(max(abs(_e500), _e509)));
phi_4350_ = _e933;
if (_e507 > 0f) {
let _e935 = n_1;
let _e938 = (1f - clamp(dot(_e935, _e593), 0f, 1f));
param_60 = (_e486 * 60f);
let _e963 = noise_f((&param_60));
phi_4350_ = mix(_e933, (((((_e893 + vec3<f32>(0.015f, 0.015f, 0.015f)) * (0.05f + (((1.9f * (((_e938 * _e938) * 1.6f) + (0.35f * pow(clamp(dot(_e935, vec3<f32>(0.6092077f, 0.5076731f, 0.6092077f)), 0f, 1f), 3f)))) * (0.3f + (0.7f * _e898))) * (0.5f + (0.5f * _e613))))) * (0.4f + (0.6f * _e617))) * (0.8f + (0.4f * _e597))) * (0.86f + (0.28f * _e963))), vec3(_e507));
}
let _e970 = phi_4350_;
phi_4352_ = _e970;
if (_e513 > 0f) {
let _e972 = rd_1;
let _e973 = n_1;
param_61 = (_e486 * 40f);
let _e979 = noise_f((&param_61));
let _e984 = reflect(_e972, (_e973 + vec3(((0.03f * exp((_e479 * -0.35f))) * (_e979 - 0.5f)))));
r_1 = _e984;
let _e992 = r_1[1u];
let _e998 = given.uKind[3i];
param_62 = _e998;
let _e999 = skDeep_f((&param_62));
let _e1002 = mix(_e999, _e808, vec3((0.7f * _e870)));
phi_4352_ = mix(_e970, (((((vec3<f32>(0.05f, 0.05f, 0.05f) + _e1002) * (0.07f + ((1.35f * ((smoothstep(0.25f, 0.75f, dot(_e984, vec3<f32>(-0.7671953f, 0.6027963f, -0.21919864f))) + (0.5f * smoothstep(0.55f, 0.95f, dot(_e984, vec3<f32>(0.8519428f, 0.3975733f, 0.3407771f))))) + (0.14f * clamp(_e992, 0f, 1f)))) * mix(0.35f, 1f, _e613)))) * (0.75f + _e838)) + ((vec3<f32>(1f, 0.97f, 0.9f) * _e822) * 0.8f)) + (_e1002 * (_e501 * 0.12f))), vec3(_e513));
}
let _e1020 = phi_4352_;
phi_4355_ = _e1020;
if (_e515 > 0f) {
let _e1022 = (*p_5);
let _e1023 = (_e1022 - vec2<f32>(0.22f, 0.14f));
let _e1024 = dot(_e1023, _e1023);
let _e1031 = ((0.16f + (1.15f * exp((_e1024 * -3.2f)))) + (0.15f * _e597));
let _e1032 = n_1[1u];
let _e1040 = given.uKind[1i];
param_63 = _e1040;
let _e1041 = skDeep_f((&param_63));
let _e1052 = mix((((_e1041 * 0.7f) + vec3<f32>(0.12f, 0.12f, 0.12f)) + vec3((0.5f * _e501))), ((_e808 * 1.5f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3(clamp((_e870 * 1.1f), 0f, 1f)));
phi_4355_ = mix(_e1020, (((((_e1052 * _e1031) * (0.12f + (0.95f * exp((-0.9f * ((1f / max(_e1032, 0.12f)) - 1f)))))) * (0.65f + (0.35f * _e617))) + (mix(_e1052, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.1f * _e821) + ((0.25f * _e826) * _e1031)))) * (1f + (0.4f * _e591))), vec3(_e515));
}
let _e1073 = phi_4355_;
phi_4362_ = _e1073;
}
let _e1075 = phi_4362_;
let _e1076 = skTap;
let _e1081 = skTap[2u];
let _e1082 = (length((_e486 - _e1076.xy)) - _e1081);
let _e1094 = (_e1075 + (((((vec3<f32>(0.6f, 0.54f, 0.51f) + _e812) * sqrt(_e396)) * exp(((-(_e1082) * _e1082) * 3f))) * 1.3f) * (0.3f + _e811)));
if _e860 {
param_64 = vec3<f32>(0f, 0f, 0f);
let _e1095 = (*p_5);
param_65 = _e1095;
let _e1096 = skSky_f((&param_64), (&param_65));
let _e1100 = smoothstep(30f, 12f, _e479);
return mix(_e1096, _e1094, vec3(mix((exp((_e479 * -0.07f)) * _e1100), (exp(((-(_e479) * _e479) * 0.006f)) * _e1100), abs(_e500))));
}
return ((_e1094 * exp((_e479 * -0.07f))) * smoothstep(30f, 12f, _e479));
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec3<f32>;
var phi_4616_: vec3<f32>;
skTall = 1f;
skMany = 1f;
let _e310 = given.uOwn[0i];
if (_e310 != 0f) {
skMany = exp2((_e310 * 1.1f));
skTall = exp2((_e310 * -0.75f));
}
let _e317 = given.uVar;
if (_e317 < 0.5f) {
let _e319 = (*p_6);
param_66 = _e319;
let _e320 = skSatin_f((&param_66));
phi_4616_ = _e320;
} else {
let _e321 = (*p_6);
param_67 = _e321;
let _e322 = skWater_f((&param_67));
phi_4616_ = _e322;
}
let _e324 = phi_4616_;
param_68 = _e324;
let _e325 = screenOf_f((&param_68));
return _e325;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_69: f32;
var phi_4617_: f32;
let _e308 = given.uStand[0u];
param_69 = _e308;
let _e309 = rot_f((&param_69));
let _e310 = (*p_7);
(*p_7) = (_e309 * _e310);
let _e314 = given.uBend[0u];
if (_e314 > 1.5f) {
let _e316 = (6.2831855f / _e314);
let _e317 = (*p_7);
let _e318 = length(_e317);
if (_e318 > 0.00001f) {
let _e321 = (*p_7)[1u];
let _e323 = (*p_7)[0u];
phi_4617_ = atan2(_e321, _e323);
} else {
phi_4617_ = 0f;
}
let _e326 = phi_4617_;
let _e333 = abs(((_e326 - (floor((_e326 / _e316)) * _e316)) - (3.1415927f / _e314)));
(*p_7) = (vec2<f32>(cos(_e333), sin(_e333)) * _e318);
}
let _e340 = given.uBend[1u];
let _e342 = (*p_7);
let _e343 = (*p_7);
let _e348 = (*p_7);
(*p_7) = (_e348 * max(0.2f, (1f + ((0.55f * _e340) * dot(_e342, _e343)))));
let _e352 = given.uBend[2u];
let _e355 = (*p_7)[1u];
let _e358 = given.uTime;
let _e362 = (*p_7)[1u];
let _e370 = (*p_7)[0u];
let _e375 = (*p_7)[0u];
let _e384 = (*p_7);
(*p_7) = (_e384 + (vec2<f32>((sin(((_e355 * 9f) + (_e358 * 0.53f))) + (0.6f * sin(((_e362 * 21f) - (_e358 * 0.71f))))), (sin(((_e370 * 8f) - (_e358 * 0.47f))) + (0.6f * sin(((_e375 * 19f) + (_e358 * 0.67f)))))) * (0.02f * _e352)));
let _e386 = (*p_7);
let _e389 = given.uStand[3u];
let _e393 = given.uStand;
return ((_e386 / vec2(_e389)) + _e393.yz);
}
fn main_1() {
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec3<f32>;
var param_73: vec2<f32>;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: vec3<f32>;
var param_77: vec2<f32>;
var phi_4214_: vec2<f32>;
var phi_4215_: vec3<f32>;
let _e313 = gl_FragCoord_1[0u];
let _e316 = given.uRes[1u];
let _e318 = gl_FragCoord_1[1u];
let _e320 = gl_FragCoord_1;
let _e325 = vec4<f32>(_e313, (_e316 - _e318), _e320.z, _e320.w).xy;
let _e327 = given.uRes;
let _e331 = ((_e325 - (_e327 * 0.5f)) / vec2(_e316));
let _e333 = given.uSize;
let _e336 = (_e331 / vec2((0.5f + _e333)));
let _e338 = given.uWorld;
let _e339 = (_e338 > 0.5f);
phi_4214_ = _e336;
if _e339 {
param_70 = _e336;
let _e340 = worldStand_f((&param_70));
phi_4214_ = _e340;
}
let _e342 = phi_4214_;
param_71 = _e342;
let _e343 = render_f((&param_71));
let _e344 = max(_e343, vec3<f32>(0f, 0f, 0f));
phi_4215_ = _e344;
if _e339 {
param_72 = _e344;
param_73 = _e331;
let _e345 = worldColour_f((&param_72), (&param_73));
phi_4215_ = _e345;
}
let _e347 = phi_4215_;
param_74 = _e347;
let _e349 = given.uHue;
param_75 = _e349;
let _e350 = hueShift_f((&param_74), (&param_75));
param_76 = _e350;
let _e351 = grade_f((&param_76));
let _e353 = given.uTime;
param_77 = (_e325 + vec2((fract(_e353) * 91.7f)));
let _e358 = hash21_f((&param_77));
let _e363 = clamp((_e351 + vec3(((_e358 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e363.x, _e363.y, _e363.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
