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
var<private> hitAt: vec2<f32>;
var<private> RH: f32;
var<private> kH: f32;
var<private> cueAt: vec2<f32>;
var<private> RC: f32;
var<private> kC: f32;
var<private> rpS: f32;
var<private> rpAny: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e327 = (*p);
(*p) = fract((_e327 * vec2<f32>(105.354f, 406.228f)));
let _e330 = (*p);
let _e331 = (*p);
let _e334 = (*p);
(*p) = (_e334 + vec2(dot(_e330, (_e331 + vec2<f32>(47.04f, 47.04f)))));
let _e338 = (*p)[0u];
let _e340 = (*p)[1u];
return fract((_e338 * _e340));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e327 = (*c);
let _e335 = (*c)[2u];
let _e339 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e327.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e339)) * _e335);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e329 = (*c_1);
let _e334 = (*c_1);
let _e340 = (*c_1)[2u];
let _e342 = (*c_1)[1u];
let _e345 = mix(vec4<f32>(_e329.z, _e329.y, -1f, 0.6666667f), vec4<f32>(_e334.y, _e334.z, 0f, -0.33333334f), vec4(step(_e340, _e342)));
q = _e345;
let _e348 = (*c_1)[0u];
let _e353 = (*c_1)[0u];
let _e358 = q[0u];
let _e359 = (*c_1)[0u];
r = mix(vec4<f32>(_e345.x, _e345.y, _e345.w, _e348), vec4<f32>(_e353, _e345.y, _e345.z, _e345.x), vec4(step(_e358, _e359)));
let _e364 = r[0u];
let _e366 = r[3u];
let _e368 = r[1u];
let _e370 = (_e364 - min(_e366, _e368));
let _e372 = r[2u];
let _e373 = r[3u];
let _e374 = r[1u];
let _e381 = r[0u];
let _e384 = r[0u];
return vec3<f32>(abs((_e372 + ((_e373 - _e374) / ((6f * _e370) + 0.000001f)))), (_e370 / (_e381 + 0.000001f)), _e384);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4701_: bool;
let _e331 = given.uCalm;
let _e332 = (_e331 <= 0f);
phi_4701_ = _e332;
if _e332 {
let _e334 = given.uPull;
phi_4701_ = (_e334 <= 0f);
}
let _e337 = phi_4701_;
if _e337 {
let _e338 = (*c_2);
return _e338;
}
let _e339 = (*c_2);
param = _e339;
let _e340 = gradeToHsv_f((&param));
h = _e340;
let _e342 = given.uArcMid;
let _e344 = given.uArcWide;
let _e346 = h[0u];
let _e354 = h[1u];
let _e357 = h[2u];
param_1 = vec3<f32>(fract((_e342 + (_e344 * sin((6.2831855f * (_e346 - 0.32f)))))), (_e354 * 0.9f), _e357);
let _e359 = gradeToRgb_f((&param_1));
let _e360 = (*c_2);
let _e362 = given.uPull;
(*c_2) = mix(_e360, _e359, vec3(_e362));
let _e365 = (*c_2);
let _e367 = (*c_2);
(*c_2) = mix(_e367, vec3(dot(_e365, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e331));
let _e371 = min(_e331, 0.5f);
let _e372 = (*c_2);
return ((_e372 * (1f - (0.2f * _e371))) + vec3((0.024f * _e371)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e328 = (*turn);
let _e329 = (_e328 * 6.2831855f);
let _e330 = cos(_e329);
let _e331 = (*c_3);
let _e333 = (*c_3);
let _e338 = (*c_3);
return (((_e331 * _e330) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e333) * sin(_e329))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e338)) * (1f - _e330)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e327 = (*c_4);
return dot(_e327, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5245_: f32;
var phi_5246_: vec3<f32>;
var phi_5247_: f32;
let _e331 = (*c_5);
let _e335 = given.uTouch[0u];
(*c_5) = (min(_e331, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e335)));
let _e339 = (*c_5);
let _e342 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e339, vec3((1f + (select(1.1f, 0.7f, (_e342 < 0f)) * _e342)))), vec3<f32>(0f, 0f, 0f));
let _e350 = (*c_5);
param_2 = _e350;
let _e351 = worldLight_f((&param_2));
let _e354 = given.uTouch[3u];
phi_5245_ = _e351;
if (_e354 > 0f) {
let _e356 = (*c_5);
(*c_5) = max((_e356 + vec3((_e354 * (1f - (2f * min(_e351, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e364 = (*c_5);
param_3 = _e364;
let _e365 = worldLight_f((&param_3));
phi_5245_ = _e365;
}
let _e367 = phi_5245_;
let _e369 = given.uToned;
if (_e369 > 0f) {
let _e371 = clamp(_e367, 0f, 1f);
if (_e371 < 0.5f) {
let _e375 = given.uTones[0i];
let _e378 = given.uTones[1i];
phi_5246_ = mix(_e375, _e378, vec3(smoothstep(0f, 0.5f, _e371)));
} else {
let _e384 = given.uTones[1i];
let _e387 = given.uTones[2i];
phi_5246_ = mix(_e384, _e387, vec3(smoothstep(0.5f, 1f, _e371)));
}
let _e392 = phi_5246_;
let _e393 = (*c_5);
(*c_5) = mix(_e393, _e392, vec3(_e369));
}
let _e396 = (*c_5);
param_4 = _e396;
let _e397 = worldLight_f((&param_4));
let _e399 = (*c_5);
let _e402 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e397), _e399, vec3((1f + (select(1.2f, 1f, (_e402 < 0f)) * _e402)))), vec3<f32>(0f, 0f, 0f));
let _e412 = given.uMist[3u];
if (_e412 > 0f) {
let _e415 = (*p_1)[1u];
let _e417 = clamp((0.5f + _e415), 0f, 1f);
let _e419 = given.uMistFrom;
if (_e419 < 0f) {
phi_5247_ = mix(1f, (1f - _e417), -(_e419));
} else {
phi_5247_ = mix(1f, _e417, _e419);
}
let _e426 = phi_5247_;
let _e427 = (*c_5);
let _e429 = given.uMist;
(*c_5) = mix(_e427, _e429.xyz, vec3(clamp((_e412 * mix(1f, (1.4f * _e426), abs(_e419))), 0f, 1f)));
}
let _e438 = (*c_5);
let _e440 = given.uEdge;
let _e441 = (*p_1);
return (_e438 * (1f - (_e440 * smoothstep(0.3f, 1.05f, length((_e441 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ringTintOf_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e327 = (*c_6);
let _e329 = (*c_6)[0u];
let _e331 = (*c_6)[1u];
let _e333 = (*c_6)[2u];
return (_e327 / vec3(max(max(_e329, max(_e331, _e333)), 0.001f)));
}
fn pondUV_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e328 = (*q_1)[0u];
let _e331 = given.uRes[0u];
let _e334 = given.uRes[1u];
let _e339 = (*q_1)[1u];
return vec2<f32>(((_e328 / (_e331 / _e334)) + 0.5f), (0.5f - _e339));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_257_: bool;
var phi_264_: bool;
var phi_271_: bool;
let _e328 = (*uv)[0u];
let _e329 = (_e328 < 0f);
phi_257_ = _e329;
if !(_e329) {
let _e331 = (*uv)[0u];
phi_257_ = (_e331 > 1f);
}
let _e334 = phi_257_;
phi_264_ = _e334;
if !(_e334) {
let _e337 = (*uv)[1u];
phi_264_ = (_e337 < 0f);
}
let _e340 = phi_264_;
phi_271_ = _e340;
if !(_e340) {
let _e343 = (*uv)[1u];
phi_271_ = (_e343 > 1f);
}
let _e346 = phi_271_;
if _e346 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e347 = (*uv);
let _e348 = textureSample(uMapT, uMapS, _e347);
return _e348;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e329 = (*p_2);
param_5 = _e329;
let _e330 = hash21_f((&param_5));
let _e331 = (*p_2);
param_6 = ((_e331 + vec2(_e330)) + vec2<f32>(17.3f, 17.3f));
let _e335 = hash21_f((&param_6));
return vec2<f32>(_e330, _e335);
}
fn pond_f(q_2: ptr<function, vec2<f32>>, grad: ptr<function, vec2<f32>>, tint: ptr<function, vec3<f32>>) -> f32 {
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var m: vec4<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var phi_4878_: f32;
var phi_4877_: i32;
var phi_4885_: f32;
var phi_4881_: i32;
var phi_4883_: vec2<f32>;
var local: f32;
var phi_4880_: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
(*grad) = vec2<f32>(0f, 0f);
(*tint) = vec3<f32>(0f, 0f, 0f);
let _e334 = (*q_2);
let _e335 = rpS;
if (_e335 != 1f) {
let _e337 = rpS;
let _e338 = (*q_2);
(*q_2) = (_e338 / vec2(_e337));
}
let _e341 = (*q_2);
phi_4878_ = 0f;
phi_4877_ = -1i;
loop {
let _e345 = phi_4878_;
let _e347 = phi_4877_;
local = _e345;
local_3 = _e345;
if (_e347 <= 1i) {
phi_4885_ = _e345;
phi_4881_ = -1i;
loop {
let _e350 = phi_4885_;
let _e352 = phi_4881_;
local_1 = _e350;
if (_e352 <= 1i) {
let _e357 = (floor((_e341 * vec2<f32>(2.7777777f, 2.7777777f))) + vec2<f32>(f32(_e352), f32(_e347)));
let _e359 = given.uTime;
param_7 = _e357;
let _e360 = hash21_f((&param_7));
let _e364 = ((_e359 + (_e360 * 21f)) * 0.33333334f);
let _e365 = floor(_e364);
let _e366 = (_e364 - _e365);
param_8 = (_e357 + vec2((_e365 * 7.31f)));
let _e371 = hash22_f((&param_8));
let _e374 = (((_e357 + vec2<f32>(0.15f, 0.15f)) + (_e371 * 0.7f)) * 0.36f);
let _e375 = rpS;
if (_e375 == 1f) {
phi_4883_ = _e374;
} else {
let _e377 = rpS;
phi_4883_ = (_e374 * _e377);
}
let _e380 = phi_4883_;
param_9 = _e380;
let _e381 = pondUV_f((&param_9));
param_10 = _e381;
let _e382 = piece_f((&param_10));
m = _e382;
let _e384 = given.uLevel;
let _e388 = m[3u];
let _e391 = rpAny;
let _e396 = given.uOwn[7i];
let _e401 = (*q_2);
let _e402 = (_e401 - _e374);
let _e404 = (length(_e402) + 0.0001f);
let _e406 = (_e404 - (0.3024f * _e366));
let _e407 = (1f - _e366);
let _e416 = (_e406 * 52f);
let _e417 = cos(_e416);
let _e419 = ((((((((0.2f + (0.3f * _e384)) + clamp(_e388, 0f, 1f)) + (0.12f * _e391)) + (0.3f * max(-(_e396), 0f))) * _e407) * _e407) * smoothstep(0f, 0.12f, _e366)) * exp(((-(_e406) * _e406) * 220f)));
let _e430 = (*grad);
(*grad) = (_e430 + ((_e402 * (_e419 * (((-440f * _e406) * _e417) - (52f * sin(_e416))))) / vec2(_e404)));
let _e433 = m[3u];
let _e437 = m[3u];
let _e443 = (*tint);
(*tint) = (_e443 + (mix(vec3<f32>(0.5f, 0.65f, 0.8f), (_e382.xyz / vec3(max(_e433, 0.001f))), vec3(smoothstep(0.03f, 0.12f, _e437))) * abs(_e419)));
local_2 = (_e350 + (_e419 * _e417));
continue;
} else {
break;
}
continuing {
let _e535 = local_2;
phi_4885_ = _e535;
phi_4881_ = (_e352 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e531 = local_1;
phi_4878_ = _e531;
phi_4877_ = (_e347 + 1i);
}
}
let _e447 = rpS;
let _e541 = local_3;
phi_4880_ = _e541;
if (_e447 != 1f) {
(*q_2) = _e334;
let _e449 = rpS;
let _e452 = local;
let _e454 = rpS;
let _e456 = (*grad);
(*grad) = (_e456 / vec2(sqrt(_e454)));
phi_4880_ = (_e452 * sqrt(_e449));
}
let _e460 = phi_4880_;
let _e461 = (*q_2);
let _e462 = hitAt;
let _e463 = (_e461 - _e462);
let _e465 = (length(_e463) + 0.0001f);
let _e466 = RH;
let _e467 = (_e465 - _e466);
let _e468 = kH;
let _e474 = ((_e468 * 1.5f) * exp(((-(_e467) * _e467) * 120f)));
let _e475 = (_e467 * 40f);
let _e476 = cos(_e475);
let _e488 = (*grad);
(*grad) = (_e488 + ((_e463 * (_e474 * (((-240f * _e467) * _e476) - (40f * sin(_e475))))) / vec2(_e465)));
let _e492 = given.uKind[4i];
let _e495 = (*tint);
(*tint) = (_e495 + ((_e492 * 1.4f) * _e474));
let _e497 = (*q_2);
let _e498 = cueAt;
let _e499 = (_e497 - _e498);
let _e501 = (length(_e499) + 0.0001f);
let _e502 = RC;
let _e503 = (_e501 - _e502);
let _e504 = kC;
let _e510 = ((_e504 * 1.6f) * exp(((-(_e503) * _e503) * 70f)));
let _e511 = (_e503 * 30f);
let _e512 = cos(_e511);
let _e524 = (*grad);
(*grad) = (_e524 + ((_e499 * (_e510 * (((-140f * _e503) * _e512) - (30f * sin(_e511))))) / vec2(_e501)));
let _e527 = (*tint);
(*tint) = (_e527 + (vec3<f32>(1.2f, 1.02f, 0.72f) * _e510));
return ((_e460 + (_e474 * _e476)) + (_e510 * _e512));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e327 = (*light);
(*light) = max(_e327, vec3<f32>(0f, 0f, 0f));
let _e329 = (*light);
let _e330 = (*light);
let _e334 = (*light);
(*light) = ((_e329 * (vec3<f32>(1f, 1f, 1f) + (_e330 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e334));
let _e337 = (*light);
return pow(_e337, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rpDeep_f(k: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e327 = (*k);
let _e328 = (*k);
let _e331 = (*k);
return (((_e327 * _e328) * 0.85f) + (_e331 * 0.1f));
}
fn rpBody_f(lit: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>, loud: ptr<function, f32>, crest: ptr<function, f32>, l: ptr<function, vec2<f32>>, lamp: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_11: vec3<f32>;
var s: vec3<f32>;
var param_12: vec3<f32>;
var phi_4888_: vec3<f32>;
let _e337 = given.uOwn[3i];
let _e338 = max(_e337, 0f);
let _e341 = given.uOwn[4i];
let _e342 = max(_e341, 0f);
let _e343 = (*lit);
let _e344 = (*hue);
param_11 = _e344;
let _e345 = rpDeep_f((&param_11));
let _e346 = (*loud);
let _e350 = (*lit);
let _e357 = mix(_e343, ((_e345 * (0.28f + (0.4f * _e346))) + (clamp((_e350 - vec3<f32>(0.3f, 0.3f, 0.3f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.2f)), vec3((_e338 * 0.9f)));
phi_4888_ = _e357;
if (_e342 > 0f) {
let _e359 = (*l);
let _e360 = (*l);
let _e364 = sqrt(max((1f - dot(_e359, _e360)), 0f));
let _e365 = (*l);
s = vec3<f32>(-0.5f, 0.62f, 0.6f);
let _e369 = dot(vec3<f32>(_e365.x, _e365.y, _e364), vec3<f32>(-0.5f, 0.62f, 0.6f));
let _e370 = clamp(_e369, 0f, 1f);
let _e374 = s[2u];
let _e378 = (*hue);
param_12 = _e378;
let _e379 = rpDeep_f((&param_12));
let _e380 = (*hue);
let _e381 = mix(_e379, _e380, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e384 = (*loud);
let _e390 = (*crest);
let _e395 = (*loud);
let _e399 = (*lamp);
let _e403 = (*lit);
phi_4888_ = mix(_e357, ((((_e381 * (((0.07f + (0.12f * _e338)) + (((0.75f + (0.5f * _e384)) * _e370) * _e370)) + ((0.3f * _e390) * _e370))) + ((_e381 * _e395) * 0.25f)) + ((_e399 * pow(clamp((((2f * _e369) * _e364) - _e374), 0f, 1f), 22f)) * 0.6f)) + (_e403 * 0.12f)), vec3(_e342));
}
let _e409 = phi_4888_;
return _e409;
}
fn rpBend_f(x: ptr<function, f32>) -> f32 {
let _e329 = given.uOwn[2i];
let _e332 = (*x);
let _e334 = (*x);
let _e336 = (*x);
let _e338 = (*x);
let _e342 = (*x);
return (-(min(_e329, 0f)) * ((((0.7f * _e332) * _e334) / (1f + ((0.45f * _e336) * _e338))) + (0.12f * cos((_e342 * 5.2f)))));
}
fn rpWater_f(n: ptr<function, vec3<f32>>, away: ptr<function, f32>, hue_1: ptr<function, vec3<f32>>, loud_1: ptr<function, f32>, sky: ptr<function, vec3<f32>>, lamp_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
let _e337 = given.uKind[0i];
param_13 = _e337;
let _e338 = rpDeep_f((&param_13));
param_14 = _e337;
let _e340 = rpDeep_f((&param_14));
let _e345 = given.uOwn[3i];
let _e349 = (*hue_1);
param_15 = _e349;
let _e350 = rpDeep_f((&param_15));
let _e351 = (*loud_1);
let _e353 = (*loud_1);
let _e358 = (*n);
let _e360 = dot(_e358.xy, vec2<f32>(-0.6f, 0.8f));
let _e364 = (*sky);
let _e365 = (*lamp_1);
let _e368 = (*away);
let _e377 = (*lamp_1);
let _e387 = (*hue_1);
return ((mix(((mix((_e338 * 0.3f), ((_e340 * 0.4f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(max(_e345, 0f))) + ((_e350 * _e351) * (0.35f + (0.9f * _e353)))) * (1f + (1.5f * _e360))), (_e364 + (_e365 * 0.1f)), vec3(clamp(((0.08f + (0.8f * _e368)) + (0.35f * max(_e360, 0f))), 0f, 1f))) + (_e377 * ((0.9f * pow(clamp((_e360 * 1.5f), 0f, 1f), 4f)) + (0.1f * clamp(_e360, 0f, 1f))))) + ((mix(vec3<f32>(0.5f, 0.5f, 0.5f), _e387, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.12f) * clamp((_e360 * -1.4f), 0f, 1f)));
}
fn sea_f(c_7: ptr<function, vec2<f32>>, ringH: ptr<function, f32>, ringC: ptr<function, f32>) -> f32 {
var phi_4875_: f32;
var phi_4876_: f32;
let _e330 = given.uTravel;
let _e332 = given.uLow;
let _e336 = (*c_7)[0u];
let _e339 = (*c_7)[1u];
let _e346 = (*c_7)[1u];
let _e348 = (*c_7)[0u];
let _e356 = ((0.22f + (0.78f * _e332)) * ((0.6f * sin((((_e336 * 2.3f) + (_e339 * 3.1f)) - (_e330 * 1.4f)))) + (0.4f * sin(((((_e346 * 5.6f) - (_e348 * 1.7f)) - _e330) + 1.7f)))));
let _e359 = given.uOwn[7i];
phi_4875_ = _e356;
if (_e359 > 0f) {
let _e362 = (*c_7)[1u];
let _e364 = (*c_7)[0u];
let _e373 = (*c_7)[1u];
let _e375 = (*c_7)[0u];
phi_4875_ = mix(_e356, ((1.2f + _e332) * (sin((((_e362 * 2.2f) + (0.7f * sin(((_e364 * 0.9f) + 1f)))) - (_e330 * 0.7f))) + (0.25f * sin((((_e373 * 4.9f) + (_e375 * 1.3f)) - (_e330 * 0.9f)))))), _e359);
}
let _e386 = phi_4875_;
phi_4876_ = _e386;
if (_e359 < 0f) {
phi_4876_ = (_e386 * (1f + (0.85f * _e359)));
}
let _e392 = phi_4876_;
let _e393 = (*c_7);
let _e394 = hitAt;
let _e397 = RH;
let _e398 = (length((_e393 - _e394)) - _e397);
let _e399 = kH;
(*ringH) = ((_e399 * exp(((-(_e398) * _e398) * 26f))) * cos((_e398 * 20f)));
let _e408 = (*c_7);
let _e409 = cueAt;
let _e412 = RC;
let _e413 = (length((_e408 - _e409)) - _e412);
let _e414 = kC;
(*ringC) = ((_e414 * exp(((-(_e413) * _e413) * 14f))) * cos((_e413 * 15f)));
let _e423 = (*ringH);
let _e426 = (*ringC);
return ((_e392 + (1.7f * _e423)) + (1.9f * _e426));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e332 = (*p_3);
let _e333 = floor(_e332);
let _e334 = (*p_3);
let _e335 = fract(_e334);
f = ((_e335 * _e335) * (vec2<f32>(3f, 3f) - (_e335 * 2f)));
param_16 = _e333;
let _e340 = hash21_f((&param_16));
param_17 = (_e333 + vec2<f32>(1f, 0f));
let _e342 = hash21_f((&param_17));
let _e344 = f[0u];
param_18 = (_e333 + vec2<f32>(0f, 1f));
let _e347 = hash21_f((&param_18));
param_19 = (_e333 + vec2<f32>(1f, 1f));
let _e349 = hash21_f((&param_19));
let _e350 = f[0u];
let _e353 = f[1u];
return mix(mix(_e340, _e342, _e344), mix(_e347, _e349, _e350), _e353);
}
fn rpSky_f(h_1: ptr<function, f32>) -> vec3<f32> {
var param_20: vec3<f32>;
var param_21: vec3<f32>;
let _e329 = (*h_1);
let _e331 = clamp((_e329 * 1.9f), 0f, 1f);
let _e334 = given.uKind[0i];
param_20 = _e334;
let _e335 = rpDeep_f((&param_20));
let _e338 = given.uKind[1i];
param_21 = _e338;
let _e339 = rpDeep_f((&param_21));
let _e358 = given.uOwn[3i];
return mix((mix(((_e339 * 1.35f) + (_e335 * 0.1f)), (_e335 * 0.13f), vec3(smoothstep(0f, 0.85f, sqrt(_e331)))) * -(min(_e358, 0f))), (mix(((_e339 * 1.15f) + vec3<f32>(0.42f, 0.42f, 0.42f)), ((_e335 * 0.95f) + vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(smoothstep(0f, 1f, _e331))) * 1.05f), vec3(max(_e358, 0f)));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var ta: vec3<f32>;
var rt: vec3<f32>;
var rd: vec3<f32>;
var lp: vec2<f32>;
var param_22: f32;
var dc: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec3<f32>;
var q_3: vec3<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: vec3<f32>;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var m_1: vec4<f32>;
var param_43: vec2<f32>;
var fine: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var n_1: vec3<f32>;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: f32;
var q2_: vec2<f32>;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var c_8: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var v: vec3<f32>;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var m_2: vec4<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var sp: vec2<f32>;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: vec3<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec3<f32>;
var g: vec2<f32>;
var fr: vec2<f32>;
var qc: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var m_3: vec4<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var tc: vec3<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec3<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec2<f32>;
var param_95: vec3<f32>;
var mw: vec4<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec2<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var fp: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: vec3<f32>;
var phi_4889_: f32;
var phi_4890_: f32;
var phi_4992_: f32;
var phi_4993_: vec3<f32>;
var phi_4999_: vec3<f32>;
var phi_5209_: vec3<f32>;
var phi_5002_: vec3<f32>;
var phi_5021_: vec3<f32>;
var phi_5020_: vec3<f32>;
var phi_1710_: bool;
var phi_5022_: vec3<f32>;
var phi_5003_: i32;
var phi_5018_: vec3<f32>;
var phi_5010_: vec3<f32>;
var phi_5047_: vec3<f32>;
var phi_5046_: vec3<f32>;
var phi_2205_: bool;
var phi_5012_: i32;
var phi_5049_: vec3<f32>;
var phi_5042_: f32;
var phi_5034_: vec3<f32>;
var phi_5026_: vec3<f32>;
var phi_5013_: i32;
var phi_5184_: vec3<f32>;
var phi_5166_: vec3<f32>;
var phi_5145_: f32;
var phi_5130_: vec3<f32>;
var phi_5052_: i32;
var phi_5054_: i32;
var phi_5056_: f32;
var phi_5058_: f32;
var phi_5057_: f32;
var phi_5061_: f32;
var phi_5062_: f32;
var phi_5063_: f32;
var phi_5153_: f32;
var phi_5073_: vec3<f32>;
var phi_5079_: vec3<f32>;
var phi_5115_: vec3<f32>;
var phi_5118_: f32;
var phi_5242_: vec3<f32>;
var phi_5240_: f32;
var phi_5238_: vec3<f32>;
var phi_5243_: vec3<f32>;
var phi_5241_: vec3<f32>;
var phi_5239_: f32;
var phi_5237_: vec3<f32>;
var phi_5043_: vec3<f32>;
var phi_5035_: f32;
var phi_5027_: vec3<f32>;
var phi_5014_: vec3<f32>;
var phi_5051_: vec3<f32>;
var phi_5050_: vec3<f32>;
var phi_4913_: f32;
var phi_4912_: f32;
var phi_4891_: f32;
var phi_4895_: f32;
var phi_4894_: f32;
var phi_4893_: vec2<f32>;
var phi_4892_: i32;
var phi_4990_: f32;
var phi_4989_: f32;
var phi_4987_: i32;
var phi_5211_: vec2<f32>;
var phi_5217_: f32;
var phi_5216_: f32;
var phi_5212_: vec2<f32>;
var local_4: f32;
var local_5: f32;
var local_6: vec2<f32>;
var local_7: vec2<f32>;
var phi_4931_: f32;
var phi_4899_: vec2<f32>;
var phi_4929_: f32;
var phi_4897_: vec2<f32>;
var phi_4900_: f32;
var phi_4901_: f32;
var phi_4902_: f32;
var phi_4903_: f32;
var phi_4921_: f32;
var phi_4917_: f32;
var phi_4918_: f32;
var phi_4932_: f32;
var phi_4934_: f32;
var phi_4935_: vec3<f32>;
var phi_4945_: vec3<f32>;
var phi_4955_: f32;
var phi_4951_: vec3<f32>;
var phi_4953_: vec3<f32>;
var phi_4969_: vec3<f32>;
var phi_4982_: vec3<f32>;
var phi_4983_: vec3<f32>;
var phi_4986_: vec3<f32>;
var phi_4985_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
var local_20: vec2<f32>;
var local_21: f32;
var local_22: f32;
var local_23: vec2<f32>;
var local_24: vec2<f32>;
let _e449 = given.uOwn[0i];
let _e453 = given.uOwn[1i];
let _e458 = given.uOwn[2i];
let _e462 = given.uOwn[3i];
let _e463 = abs(_e462);
let _e468 = given.uOwn[4i];
let _e472 = given.uOwn[5i];
let _e477 = given.uOwn[6i];
let _e478 = abs(_e477);
let _e481 = given.uOwn[7i];
rpAny = smoothstep(0f, 0.4f, max(max(max(abs(_e449), abs(_e453)), max(abs(_e458), _e463)), max(max(abs(_e468), abs(_e472)), max(_e478, abs(_e481)))));
if (_e481 == 0f) {
phi_4889_ = 1f;
} else {
phi_4889_ = exp2((_e481 * select(0.75f, 0.95f, (_e481 > 0f))));
}
let _e493 = phi_4889_;
rpS = _e493;
let _e494 = (_e449 == 0f);
if _e494 {
phi_4890_ = 1f;
} else {
phi_4890_ = exp2((_e449 * select(1.25f, 0.8f, (_e449 > 0f))));
}
let _e500 = phi_4890_;
let _e501 = max(_e453, 0f);
let _e503 = max(-(_e453), 0f);
let _e504 = max(_e458, 0f);
let _e506 = max(-(_e458), 0f);
let _e507 = max(_e468, 0f);
let _e509 = clamp(max(_e463, _e507), 0f, 1f);
let _e511 = max(-(_e468), 0f);
let _e512 = max(_e462, 0f);
let _e515 = given.uKind[0i];
let _e518 = rpAny;
let _e520 = mix(vec3<f32>(0.4f, 0.5f, 0.65f), ((_e515 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(_e518));
let _e523 = rpAny;
let _e525 = mix(vec3<f32>(0.3f, 0.42f, 0.6f), ((_e515 * 0.75f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(_e523));
let _e527 = given.uHits;
let _e529 = clamp((_e527 * 1.3f), 0f, 1f);
kH = sqrt(_e529);
let _e532 = given.uCue;
kC = sqrt(_e532);
let _e536 = given.uRes[1u];
let _e537 = (1f / _e536);
let _e539 = given.uVar;
if (_e539 < 0.5f) {
let _e542 = log(max(_e529, 0.03f));
RH = (0.12f + (_e542 * -0.5f));
let _e547 = log(max(_e532, 0.03f));
RC = (0.1f + (_e547 * -0.8f));
if _e494 {
phi_4992_ = 0.06f;
} else {
phi_4992_ = (0.06f / _e500);
}
let _e553 = phi_4992_;
let _e555 = given.uLoop;
hitAt = vec2<f32>(((_e555 - 0.5f) * 1.8f), 1.96f);
cueAt = vec2<f32>(0.25f, 1f);
let _e559 = rpAny;
let _e561 = hitAt[1u];
hitAt[1u] = (_e561 - _e559);
let _e564 = given.uTime;
ro = vec3<f32>((0.1f * sin((_e564 * 0.09f))), (0.5f + (0.03f * sin((_e564 * 0.2f)))), -0.6f);
ta = vec3<f32>(0f, 0f, 1.6f);
if (_e477 != 0f) {
let _e579 = ta[1u];
ta[1u] = (_e579 + ((0.42f * _e478) * min((1f + _e472), 1f)));
}
let _e581 = (_e472 > 0f);
if _e581 {
let _e582 = ro;
let _e584 = ro[0u];
let _e586 = vec3(_e472);
ro = mix(_e582, vec3<f32>(_e584, 0.24f, -0.35f), _e586);
let _e588 = ta;
ta = mix(_e588, vec3<f32>(0f, 0.06f, 1.6f), _e586);
}
if (_e472 < 0f) {
let _e591 = ro;
let _e593 = vec3(-(_e472));
ro = mix(_e591, vec3<f32>(0f, 2.15f, 0.55f), _e593);
let _e595 = ta;
ta = mix(_e595, vec3<f32>(0f, 0f, 1.62f), _e593);
}
let _e597 = ta;
let _e598 = ro;
let _e600 = normalize((_e597 - _e598));
let _e602 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e600));
rt = _e602;
let _e603 = cross(_e600, _e602);
let _e606 = (*p_4)[0u];
let _e610 = (*p_4)[1u];
let _e613 = normalize((((_e600 * 1.1f) + (_e602 * _e606)) + (_e603 * _e610)));
rd = _e613;
let _e620 = ((vec2<f32>(dot(vec3<f32>(0.23335707f, 0.011667853f, 0.9723211f), _e602), dot(vec3<f32>(0.23335707f, 0.011667853f, 0.9723211f), _e603)) * 1.1f) / vec2(dot(vec3<f32>(0.23335707f, 0.011667853f, 0.9723211f), _e600)));
lp = _e620;
let _e623 = given.uKind[1i];
let _e626 = given.uPad;
let _e631 = given.uLevel;
let _e634 = (mix(vec3<f32>(1f, 0.86f, 0.66f), (_e623 + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3((0.35f * _e626))) * (0.45f + (0.9f * _e631)));
let _e635 = rpAny;
phi_4993_ = _e634;
if (_e635 > 0f) {
let _e639 = given.uKind[3i];
let _e645 = rpAny;
phi_4993_ = mix(_e634, (((_e639 * 0.85f) + vec3<f32>(0.15f, 0.15f, 0.15f)) * (0.6f + (0.6f * _e631))), vec3(_e645));
}
let _e649 = phi_4993_;
let _e653 = ((1.1f * _e603.z) / _e600.z);
let _e654 = (*p_4);
let _e657 = length(((_e654 - _e620) * vec2<f32>(1f, 1.6f)));
let _e658 = (*p_4)[1u];
let _e659 = (_e653 - 0.004f);
phi_4999_ = vec3<f32>(0f, 0f, 0f);
if (_e658 > _e659) {
let _e670 = (*p_4)[1u];
let _e672 = abs((_e670 - _e653));
let _e676 = (*p_4)[0u];
let _e678 = lp[0u];
let _e680 = abs((_e676 - _e678));
phi_4999_ = (_e649 * (((exp(((-(_e657) * _e657) * 2600f)) * 3f) + (exp((_e657 * -26f)) * 0.16f)) + ((exp((_e672 * -90f)) * exp((_e680 * -4f))) * 0.08f)));
}
let _e689 = phi_4999_;
phi_5209_ = vec3<f32>(0f, 0f, 0f);
phi_5002_ = _e689;
if (_e462 != 0f) {
let _e691 = (*p_4)[1u];
param_22 = (_e691 - _e653);
let _e693 = rpSky_f((&param_22));
phi_5209_ = _e693;
phi_5002_ = mix(_e689, (_e693 + (_e689 * mix(1f, 0.25f, _e512))), vec3(_e463));
}
let _e700 = phi_5209_;
let _e702 = phi_5002_;
phi_5020_ = _e702;
if (_e477 > 0f) {
let _e704 = (*p_4);
let _e707 = ((_e704 - _e620) - (vec2<f32>(-0.1f, 0.08f) * _e477));
dc = _e707;
let _e710 = (length(_e707) - (0.2f * _e477));
let _e713 = given.uKind[3i];
let _e722 = dc[1u];
let _e726 = (mix((mix(_e649, (_e713 * 1.5f), vec3<f32>(0.5f, 0.5f, 0.5f)) * 1.15f), ((_e713 * _e713) * 1.7f), vec3(_e512)) * (0.75f + (0.25f * smoothstep(-0.2f, 0.2f, _e722))));
let _e727 = (*p_4)[1u];
phi_5021_ = _e702;
if (_e727 > _e659) {
let _e736 = max(_e710, 0f);
phi_5021_ = (mix(_e702, _e726, vec3((smoothstep(0.002f, -0.002f, _e710) * smoothstep(0f, 0.1f, _e477)))) + ((((_e726 * 0.12f) * _e477) * exp((_e736 * -9f))) * (1f - _e512)));
}
let _e745 = phi_5021_;
phi_5020_ = _e745;
}
let _e747 = phi_5020_;
let _e748 = (_e477 < 0f);
phi_1710_ = _e748;
if _e748 {
let _e749 = (*p_4)[1u];
phi_1710_ = (_e749 > _e659);
}
let _e752 = phi_1710_;
phi_5018_ = _e747;
if _e752 {
phi_5022_ = _e747;
phi_5003_ = 0i;
loop {
let _e754 = phi_5022_;
let _e756 = phi_5003_;
local_9 = _e754;
if (_e756 < 3i) {
let _e758 = f32(_e756);
let _e759 = (*p_4)[0u];
let _e766 = ro[0u];
let _e768 = (((_e759 * (1.5f + (_e758 * 0.5f))) + (_e758 * 7.3f)) + (0.1f * _e766));
param_23 = vec2<f32>((_e768 * 1.9f), ((_e758 * 3f) + 1.5f));
let _e773 = noise_f((&param_23));
param_24 = vec2<f32>((_e768 * 4.3f), _e758);
let _e777 = noise_f((&param_24));
param_25 = vec2<f32>((_e768 * 11f), _e758);
let _e787 = noise_f((&param_25));
param_26 = vec2<f32>((_e768 * 29f), _e758);
let _e792 = noise_f((&param_26));
let _e795 = ((-(_e477) * smoothstep(0.4f, 1f, ((_e773 * 0.8f) + (0.25f * _e777)))) * (((0.34f - (0.1f * _e758)) + (0.05f * _e787)) + (0.02f * _e792)));
let _e798 = given.uKind[2i];
param_27 = _e798;
let _e799 = rpDeep_f((&param_27));
let _e808 = (*p_4)[1u];
let _e812 = (*p_4)[1u];
local_8 = mix(_e754, (mix((_e799 * mix(0.4f, 0.5f, _e512)), _e700, vec3((0.5f - (0.2f * _e758)))) + (_e649 * 0.02f)), vec3(((smoothstep(0.0025f, -0.0025f, ((_e808 - _e653) - _e795)) * step(0f, ((_e812 - _e653) + 0.004f))) * smoothstep(0.001f, 0.006f, _e795))));
continue;
} else {
break;
}
continuing {
let _e2224 = local_8;
phi_5022_ = _e2224;
phi_5003_ = (_e756 + 1i);
}
}
let _e2228 = local_9;
phi_5018_ = _e2228;
}
let _e823 = phi_5018_;
let _e825 = rd[1u];
phi_5050_ = _e823;
if (_e825 < -0.004f) {
let _e828 = ro[1u];
let _e830 = rd[1u];
let _e831 = (-(_e828) / _e830);
let _e832 = ro;
let _e834 = (_e832 + (_e613 * _e831));
q_3 = _e834;
let _e836 = ((_e509 + _e511) > 0f);
phi_5046_ = vec3<f32>(0f, 0f, 0f);
if _e836 {
let _e840 = exp((-(_e831) * mix(0.2f, 0.14f, _e511)));
let _e841 = (*p_4)[0u];
let _e843 = lp[0u];
let _e848 = (*p_4)[1u];
let _e855 = exp(-(pow(((_e841 - _e843) / ((0.05f + (0.12f * max(_e477, 0f))) + (0.3f * (_e653 - _e848)))), 2f)));
let _e856 = _e834.xz;
param_28 = _e856;
let _e857 = sea_f((&param_28), (&param_29), (&param_30));
let _e859 = (0.012f + (0.01f * _e831));
param_31 = ((_e856 * vec2<f32>(1.3f, 1.9f)) + vec2<f32>(4f, 4f));
let _e862 = noise_f((&param_31));
param_32 = (_e856 * vec2<f32>(4f, 6f));
let _e865 = noise_f((&param_32));
let _e868 = smoothstep(0.35f, 0.8f, ((0.75f * _e862) + (0.3f * _e865)));
param_33 = _e515;
let _e869 = rpDeep_f((&param_33));
param_34 = _e515;
let _e872 = rpDeep_f((&param_34));
let _e877 = given.uKind[2i];
param_35 = _e877;
let _e878 = rpDeep_f((&param_35));
param_36 = 0.02f;
let _e888 = rpSky_f((&param_36));
let _e889 = (1f - _e840);
let _e899 = ((mix((mix((_e869 * mix(0.25f, 0.4f, _e868)), mix(((_e872 * 0.7f) + vec3<f32>(0.3f, 0.3f, 0.3f)), ((_e878 * 0.6f) + vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e868)), vec3(_e512)) * (1f + (0.1f * _e857))), _e888, vec3(_e889)) * max(_e463, _e511)) + (((_e649 * _e855) * 0.16f) * (1f - (0.6f * _e512))));
phi_5047_ = _e899;
if (_e511 > 0f) {
param_37 = (_e856 + vec2<f32>(_e859, 0f));
let _e903 = sea_f((&param_37), (&param_38), (&param_39));
let _e904 = (_e903 - _e857);
param_40 = (_e856 + vec2<f32>(0f, _e859));
let _e907 = sea_f((&param_40), (&param_41), (&param_42));
let _e908 = (_e907 - _e857);
let _e910 = q_3[0u];
let _e914 = q_3[2u];
param_43 = vec2<f32>(((_e910 * 0.5555556f) + 0.5f), (1f - ((_e914 - 0.1f) * 0.33333334f)));
let _e919 = piece_f((&param_43));
m_1 = _e919;
let _e921 = m_1[3u];
let _e923 = given.uEnergy;
let _e928 = q_3[0u];
let _e933 = q_3[2u];
let _e938 = exp((_e831 * -0.35f));
param_44 = ((_e856 * vec2<f32>(9f, 22f)) + vec2<f32>(0f, (_e564 * 0.5f)));
let _e943 = noise_f((&param_44));
param_45 = ((_e856 * vec2<f32>(13f, 31f)) - vec2<f32>((_e564 * 0.4f), 0f));
let _e948 = noise_f((&param_45));
fine = (vec2<f32>(_e943, _e948) - vec2<f32>(0.5f, 0.5f));
let _e955 = fine[0u];
let _e963 = fine[1u];
let _e968 = normalize(vec3<f32>((((_e904 * -0.15f) / _e859) + ((_e955 * 0.5f) * _e938)), (((_e908 * -0.17f) / _e859) + ((_e963 * 0.7f) * _e938)), 1f));
n_1 = _e968;
let _e969 = rd[1u];
let _e975 = m_1[3u];
if (_e975 > 0.004f) {
let _e978 = m_1[3u];
phi_5010_ = (_e919.xyz / vec3(_e978));
} else {
phi_5010_ = _e520;
}
let _e982 = phi_5010_;
let _e984 = n_1[1u];
param_46 = (0.12f + (0.3f * _e984));
let _e987 = rpSky_f((&param_46));
param_47 = _e515;
let _e988 = rpDeep_f((&param_47));
param_48 = _e623;
let _e990 = rpDeep_f((&param_48));
param_49 = _e968;
param_50 = (0.75f * pow((1f - clamp(-(_e969), 0f, 1f)), 3f));
param_51 = _e982;
param_52 = ((clamp((_e921 * (0.65f + (0.6f * _e923))), 0f, 1f) * smoothstep(1f, 0.72f, (abs(_e928) * 1.1111112f))) * smoothstep(0f, 0.5f, (_e933 - 0.05f)));
param_53 = mix(_e987, ((_e988 * 0.1f) + (_e990 * 0.12f)), vec3((1f - _e463)));
param_54 = ((_e649 * (0.25f + (1.6f * _e855))) * (1f - (0.5f * _e512)));
let _e1002 = rpWater_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
param_55 = 0.02f;
let _e1003 = rpSky_f((&param_55));
phi_5047_ = mix(_e899, (mix(_e1002, _e1003, vec3((_e889 * _e463))) * mix(_e840, 1f, _e463)), vec3(_e511));
}
let _e1012 = phi_5047_;
phi_5046_ = _e1012;
}
let _e1014 = phi_5046_;
let _e1015 = _e834.xz;
q2_ = _e1015;
let _e1016 = (_e481 > 0f);
phi_2205_ = _e1016;
if !(_e1016) {
phi_2205_ = _e581;
}
let _e1019 = phi_2205_;
let _e1020 = select(0i, 1i, _e1019);
if _e1016 {
phi_5012_ = 0i;
loop {
let _e1022 = phi_5012_;
if (_e1022 < 4i) {
let _e1025 = q2_[1u];
let _e1027 = q_3[2u];
let _e1028 = q2_;
param_56 = _e1028;
let _e1029 = sea_f((&param_56), (&param_57), (&param_58));
let _e1035 = ro[1u];
q2_[1u] = mix(_e1025, (_e1027 - (((_e1029 * (0.034f + (0.03f * _e481))) * min(1.3f, _e831)) / _e1035)), 0.75f);
continue;
} else {
break;
}
continuing {
phi_5012_ = (_e1022 + 1i);
}
}
}
let _e1040 = q2_;
let _e1042 = q_3[0u];
param_59 = _e1042;
let _e1043 = rpBend_f((&param_59));
phi_5043_ = _e1014;
phi_5035_ = 0f;
phi_5027_ = vec3<f32>(0f, 0f, 0f);
phi_5014_ = _e823;
if (_e511 < 1f) {
phi_5049_ = _e1014;
phi_5042_ = 0f;
phi_5034_ = vec3<f32>(0f, 0f, 0f);
phi_5026_ = _e823;
phi_5013_ = (-2i - _e1020);
loop {
let _e1052 = phi_5049_;
let _e1054 = phi_5042_;
let _e1056 = phi_5034_;
let _e1058 = phi_5026_;
let _e1060 = phi_5013_;
local_14 = _e1052;
local_15 = _e1054;
local_16 = _e1056;
local_17 = _e1058;
if (_e1060 <= (1i + select(0i, _e1020, _e1016))) {
phi_5184_ = _e1058;
phi_5166_ = _e1056;
phi_5145_ = _e1054;
phi_5130_ = _e1052;
phi_5052_ = -1i;
loop {
let _e1065 = phi_5184_;
let _e1067 = phi_5166_;
let _e1069 = phi_5145_;
let _e1071 = phi_5130_;
let _e1073 = phi_5052_;
local_10 = _e1071;
local_11 = _e1069;
local_12 = _e1067;
local_13 = _e1065;
if (_e1073 <= 1i) {
let _e1075 = (_e1073 != 0i);
if (_e1075 && (_e501 > 0.99f)) {
phi_5243_ = _e1065;
phi_5241_ = _e1067;
phi_5239_ = _e1069;
phi_5237_ = _e1071;
continue;
}
let _e1081 = (floor(((_e1040 - vec2<f32>(0f, _e1043)) / vec2(_e553))) + vec2<f32>(f32(_e1073), f32(_e1060)));
c_8 = ((_e1081 + vec2<f32>(0.5f, 0.5f)) * _e553);
let _e1084 = rpAny;
if (_e1084 > 0f) {
if (_e504 > 0f) {
param_60 = (_e1081 + vec2<f32>(3f, 3f));
let _e1088 = hash22_f((&param_60));
let _e1093 = c_8;
c_8 = (_e1093 + ((((_e1088 - vec2<f32>(0.5f, 0.5f)) * 0.85f) * _e553) * _e504));
}
let _e1096 = c_8[1u];
let _e1098 = c_8[0u];
param_61 = _e1098;
let _e1099 = rpBend_f((&param_61));
c_8[1u] = (_e1096 + _e1099);
if (_e501 > 0f) {
let _e1102 = c_8[0u];
phi_5054_ = 0i;
loop {
let _e1104 = phi_5054_;
if (_e1104 < 3i) {
let _e1106 = c_8[0u];
let _e1107 = c_8[1u];
let _e1109 = ro;
let _e1110 = (vec3<f32>(_e1106, 0f, _e1107) - _e1109);
let _e1113 = (*p_4)[0u];
let _e1119 = rt[0u];
let _e1122 = c_8[0u];
c_8[0u] = (_e1122 + ((((_e1113 * max(dot(_e1110, _e600), 0.15f)) * 0.9090909f) - dot(_e1110, _e602)) / max(_e1119, 0.5f)));
let _e1124 = c_8[0u];
param_62 = _e1124;
let _e1125 = rpBend_f((&param_62));
c_8[1u] = (_e1096 + _e1125);
continue;
} else {
break;
}
continuing {
phi_5054_ = (_e1104 + 1i);
}
}
let _e1128 = c_8[0u];
c_8[0u] = mix(_e1102, _e1128, _e501);
let _e1130 = c_8[0u];
param_63 = _e1130;
let _e1131 = rpBend_f((&param_63));
c_8[1u] = (_e1096 + _e1131);
}
}
let _e1134 = c_8[0u];
let _e1136 = c_8[1u];
let _e1138 = ro;
let _e1139 = (vec3<f32>(_e1134, 0f, _e1136) - _e1138);
v = _e1139;
let _e1140 = dot(_e1139, _e600);
if (_e1140 < 0.15f) {
phi_5243_ = _e1065;
phi_5241_ = _e1067;
phi_5239_ = _e1069;
phi_5237_ = _e1071;
continue;
}
let _e1142 = (*p_4)[0u];
let _e1143 = v;
let _e1149 = (1.1f * _e553);
if (abs((_e1142 - ((1.1f * dot(_e1143, _e602)) / _e1140))) > (((_e1149 * (0.82f + (0.5f * _e504))) / _e1140) + _e537)) {
phi_5243_ = _e1065;
phi_5241_ = _e1067;
phi_5239_ = _e1069;
phi_5237_ = _e1071;
continue;
}
let _e1156 = c_8;
param_64 = _e1156;
let _e1157 = sea_f((&param_64), (&param_65), (&param_66));
let _e1158 = param_65;
let _e1159 = param_66;
let _e1160 = c_8[0u];
let _e1163 = c_8[1u];
param_67 = vec2<f32>(((_e1160 * 0.5555556f) + 0.5f), (1f - ((_e1163 - 0.1f) * 0.33333334f)));
let _e1168 = piece_f((&param_67));
m_2 = _e1168;
let _e1170 = m_2[3u];
let _e1172 = given.uEnergy;
let _e1176 = clamp((_e1170 * (0.65f + (0.6f * _e1172))), 0f, 1f);
let _e1178 = (_e1176 * smoothstep(0f, 0.07f, _e1176));
let _e1179 = rpAny;
phi_5056_ = _e1178;
if (_e1179 > 0f) {
let _e1181 = c_8[0u];
let _e1185 = c_8[1u];
let _e1189 = rpAny;
phi_5056_ = (_e1178 * mix(1f, (smoothstep(1f, 0.72f, (abs(_e1181) * 1.1111112f)) * smoothstep(0f, 0.5f, (_e1185 - 0.05f))), _e1189));
}
let _e1193 = phi_5056_;
param_68 = _e1081;
let _e1194 = hash21_f((&param_68));
param_69 = (_e1081 + vec2<f32>(17f, 17f));
let _e1196 = hash21_f((&param_69));
let _e1197 = (_e501 > 0f);
phi_5058_ = _e1196;
phi_5057_ = _e1194;
if _e1197 {
phi_5058_ = mix(_e1196, 0.5f, _e501);
phi_5057_ = mix(_e1194, 0.5f, _e501);
}
let _e1201 = phi_5058_;
let _e1203 = phi_5057_;
let _e1205 = (1f - _e501);
let _e1213 = (_e1157 + (((_e1193 * 0.5f) * _e1205) * sin(((_e564 * (1.2f + _e1203)) + (_e1201 * 6.2831855f)))));
let _e1222 = v[1u];
v[1u] = (_e1222 + ((_e1213 * (0.034f + (0.03f * max(_e481, 0f)))) * min(1f, (1.3f / _e1140))));
let _e1224 = v;
let _e1230 = ((vec2<f32>(dot(_e1224, _e602), dot(_e1224, _e603)) * 1.1f) / vec2(_e1140));
sp = _e1230;
let _e1232 = clamp((_e1213 * 0.6f), 0f, 1f);
let _e1236 = (0.2f * _e1232);
let _e1238 = abs(_e1158);
let _e1243 = (((0.13f + (0.33f * sqrt(_e1193))) + _e1236) + (0.1f * clamp((_e1238 + abs(_e1159)), 0f, 1f)));
phi_5061_ = _e1243;
if (_e504 > 0f) {
phi_5061_ = (_e1243 * mix(1f, (0.5f + (0.8f * _e1201)), _e504));
}
let _e1250 = phi_5061_;
phi_5062_ = _e1250;
if ((_e503 + (_e449 * _e449)) > 0f) {
phi_5062_ = (_e1250 + (0.06f * max(_e503, -(_e449))));
}
let _e1259 = phi_5062_;
let _e1270 = ((_e1149 * (((_e1259 * (1f - (0.58f * _e501))) + ((0.06f * _e501) * _e512)) + ((0.1f * _e509) * _e1205))) / _e1140);
let _e1271 = (*p_4);
let _e1274 = (length((_e1271 - _e1230)) - _e1270);
phi_5063_ = _e1274;
if (_e503 > 0f) {
phi_5063_ = mix(_e1274, (abs((_e1274 + (_e1270 * 0.22f))) - max((_e1270 * 0.2f), (0.6f / _e536))), _e503);
}
let _e1285 = phi_5063_;
let _e1291 = min(1f, ((_e1270 * _e1270) / (_e537 * _e537)));
let _e1292 = (smoothstep(_e537, (-1f / _e536), _e1285) * _e1291);
phi_5153_ = _e1292;
if _e1075 {
phi_5153_ = (_e1292 * _e1205);
}
let _e1295 = phi_5153_;
let _e1296 = m_2[3u];
if (_e1296 > 0.004f) {
let _e1299 = m_2[3u];
phi_5073_ = (pow((_e1168.xyz / vec3(_e1299)), vec3<f32>(1.3f, 1.3f, 1.3f)) * 1.15f);
} else {
phi_5073_ = _e520;
}
let _e1305 = phi_5073_;
let _e1306 = (_e468 > 0f);
phi_5079_ = _e1305;
if _e1306 {
let _e1311 = given.uKind[i32((_e1201 * 3.99f))];
let _e1313 = m_2[3u];
phi_5079_ = mix(_e1305, _e1311, vec3(((_e468 * 0.8f) * (1f - smoothstep(0f, 0.35f, _e1313)))));
}
let _e1320 = phi_5079_;
let _e1323 = (_e1320 * _e1193);
let _e1327 = (0.6f * _e1232);
let _e1330 = ((_e525 * (0.035f + _e1236)) + ((_e1323 * (0.5f + (1.2f * _e1193))) * (0.7f + _e1327)));
phi_5115_ = _e1330;
if _e1197 {
phi_5115_ = (_e1330 * (1f - ((0.45f * _e501) * smoothstep(0.1f, 0.7f, (_e1193 * (0.5f + _e1232))))));
}
let _e1339 = phi_5115_;
let _e1341 = sp[0u];
let _e1343 = lp[0u];
let _e1349 = sp[1u];
let _e1375 = given.uKind[4i];
let _e1377 = clamp(_e1158, 0f, 1f);
let _e1379 = clamp(_e1159, 0f, 1f);
let _e1382 = ((_e1339 + ((_e649 * exp(-(pow(((_e1341 - _e1343) / ((0.035f + (0.1f * max(_e477, 0f))) + (0.3f * (_e653 - _e1349)))), 2f)))) * ((0.12f + ((0.9f * _e1232) * _e1232)) + (0.45f * (0.5f + (0.5f * sin(((_e564 * (1f + (2f * _e1203))) + (_e1201 * 40f))))))))) + (((_e1375 * 1.5f) * _e1377) + (vec3<f32>(1f, 0.85f, 0.6f) * _e1379)));
let _e1385 = exp((_e1140 * -0.3f));
phi_5242_ = _e1067;
phi_5240_ = _e1069;
phi_5238_ = _e1071;
if (_e509 > 0f) {
let _e1391 = (*p_4);
let _e1393 = max(_e1270, _e537);
param_70 = (_e1382 + (((_e525 * 0.1f) * _e468) * _e468));
param_71 = _e1320;
param_72 = _e1193;
param_73 = _e1232;
param_74 = ((_e1391 - _e1230) / vec2(_e1393));
param_75 = _e649;
let _e1396 = rpBody_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
let _e1399 = given.uKind[2i];
param_76 = _e1399;
let _e1400 = rpDeep_f((&param_76));
param_77 = 0.02f;
let _e1407 = rpSky_f((&param_77));
if _e1306 {
let _e1423 = (*p_4);
phi_5118_ = (_e468 * exp(((-(max((length((((_e1423 - _e1230) - (vec2<f32>(0.55f, -0.75f) * _e1270)) * vec2<f32>(1f, 1.7f))) - (_e1270 * 0.7f)), 0f)) / _e1393) * 3f)));
} else {
phi_5118_ = 0f;
}
let _e1438 = phi_5118_;
let _e1444 = ((1f - _e1069) * _e1295);
phi_5242_ = (_e1067 + (mix((mix((_e1396 + (((_e1400 * _e501) * (0.3f + _e1327)) * (1f - _e512))), _e1407, vec3(((1f - exp((_e1140 * -0.15f))) * _e463))) * mix(_e1385, 1f, _e463)), (_e1375 * 0.85f), vec3(((0.85f * clamp((_e1238 * 1.3f), 0f, 1f)) * _e463))) * _e1444));
phi_5240_ = (_e1069 + _e1444);
phi_5238_ = (_e1071 * (1f - ((0.5f * _e1438) * _e1291)));
}
let _e1449 = phi_5242_;
let _e1451 = phi_5240_;
let _e1453 = phi_5238_;
phi_5243_ = ((_e1065 + ((_e1382 * _e1385) * _e1295)) + ((((((((_e1323 * _e1193) * 0.5f) + (_e1375 * _e1377)) + (vec3<f32>(0.8f, 0.68f, 0.48f) * _e1379)) * _e1385) * exp(((-(max(_e1285, 0f)) / max(_e1270, _e537)) * 2.2f))) * 0.2f) * _e1291));
phi_5241_ = _e1449;
phi_5239_ = _e1451;
phi_5237_ = _e1453;
continue;
} else {
break;
}
continuing {
let _e1475 = phi_5243_;
let _e1477 = phi_5241_;
let _e1479 = phi_5239_;
let _e1481 = phi_5237_;
phi_5184_ = _e1475;
phi_5166_ = _e1477;
phi_5145_ = _e1479;
phi_5130_ = _e1481;
phi_5052_ = (_e1073 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e2236 = local_10;
phi_5049_ = _e2236;
let _e2239 = local_11;
phi_5042_ = _e2239;
let _e2242 = local_12;
phi_5034_ = _e2242;
let _e2245 = local_13;
phi_5026_ = _e2245;
phi_5013_ = (_e1060 + 1i);
}
}
let _e2273 = local_14;
phi_5043_ = _e2273;
let _e2276 = local_15;
phi_5035_ = _e2276;
let _e2279 = local_16;
phi_5027_ = _e2279;
let _e2282 = local_17;
phi_5014_ = _e2282;
}
let _e1485 = phi_5043_;
let _e1487 = phi_5035_;
let _e1489 = phi_5027_;
let _e1491 = phi_5014_;
phi_5051_ = _e1491;
if _e836 {
let _e1499 = hitAt;
let _e1502 = RH;
let _e1503 = (length((_e1015 - _e1499)) - _e1502);
let _e1506 = given.uKind[4i];
let _e1508 = kH;
phi_5051_ = mix(mix(mix(_e1491, (_e1489 + (_e1485 * (1f - _e1487))), vec3(_e509)), _e1485, vec3(_e511)), (_e1506 * 0.9f), vec3((((0.72f * _e1508) * exp(((-(_e1503) * _e1503) * 13f))) * max(_e463, _e511))));
}
let _e1520 = phi_5051_;
phi_5050_ = _e1520;
}
let _e1522 = phi_5050_;
param_78 = (_e1522 * 1.25f);
let _e1524 = screenOf_f((&param_78));
return _e1524;
}
let _e1526 = log(max(_e529, 0.03f));
RH = (0.05f + (_e1526 * -0.5f));
let _e1531 = log(max(_e532, 0.03f));
RC = (0.05f + (_e1531 * -0.8f));
let _e1537 = given.uRes[0u];
let _e1538 = (_e1537 / _e536);
let _e1540 = given.uLoop;
hitAt = vec2<f32>(((_e1540 - 0.5f) * _e1538), 0.2f);
cueAt = vec2<f32>((0.12f * _e1538), 0.1f);
let _e1546 = (_e472 > 0f);
phi_4913_ = 1f;
if _e1546 {
let _e1549 = (*p_4)[1u];
let _e1552 = max((1f - ((1.35f * _e472) * _e1549)), 0.2f);
let _e1553 = (*p_4);
(*p_4) = (_e1553 / vec2(_e1552));
phi_4913_ = _e1552;
}
let _e1557 = phi_4913_;
phi_4912_ = _e1557;
if (_e472 < 0f) {
let _e1560 = (1f - (1.1f * _e472));
let _e1561 = (*p_4);
(*p_4) = (_e1561 / vec2(_e1560));
phi_4912_ = _e1560;
}
let _e1565 = phi_4912_;
let _e1566 = (*p_4);
param_79 = _e1566;
let _e1567 = pond_f((&param_79), (&param_80), (&param_81));
let _e1568 = param_80;
let _e1569 = param_81;
if _e494 {
phi_4891_ = 38f;
} else {
phi_4891_ = (38f * _e500);
}
let _e1572 = phi_4891_;
let _e1573 = (*p_4);
g = ((_e1573 - (_e1568 * 0.00028f)) * _e1572);
if (_e506 > 0f) {
let _e1580 = g[0u];
let _e1582 = g[0u];
let _e1586 = g[1u];
g[1u] = (_e1586 - ((((_e506 * 0.5f) * _e1580) * _e1582) / _e1572));
}
let _e1588 = g;
let _e1590 = (floor(_e1588) + vec2<f32>(0.5f, 0.5f));
fr = (_e1588 - _e1590);
let _e1592 = vec2(_e1572);
qc = (_e1590 / _e1592);
let _e1594 = rpAny;
phi_4929_ = 9f;
phi_4897_ = _e1590;
if (_e1594 > 0f) {
phi_4931_ = 9f;
phi_4899_ = _e1590;
if (_e504 > 0f) {
phi_4895_ = 9f;
phi_4894_ = 9f;
phi_4893_ = _e1590;
phi_4892_ = -1i;
loop {
let _e1598 = phi_4895_;
let _e1600 = phi_4894_;
let _e1602 = phi_4893_;
let _e1604 = phi_4892_;
local_4 = _e1600;
local_5 = _e1598;
local_6 = _e1602;
local_7 = _e1602;
local_24 = _e1602;
if (_e1604 <= 1i) {
phi_4990_ = _e1600;
phi_4989_ = _e1598;
phi_4987_ = -1i;
phi_5211_ = _e1602;
loop {
let _e1607 = phi_4990_;
let _e1609 = phi_4989_;
let _e1611 = phi_4987_;
let _e1613 = phi_5211_;
local_18 = _e1609;
local_19 = _e1607;
local_20 = _e1613;
if (_e1611 <= 1i) {
let _e1618 = (_e1590 + vec2<f32>(f32(_e1611), f32(_e1604)));
param_82 = (_e1618 + vec2<f32>(3f, 3f));
let _e1620 = hash22_f((&param_82));
let _e1625 = g;
param_83 = (_e1618 + vec2<f32>(71f, 71f));
let _e1630 = hash21_f((&param_83));
let _e1632 = (length((_e1625 - (_e1618 + (((_e1620 - vec2<f32>(0.5f, 0.5f)) * 0.8f) * _e504)))) - ((0.22f * _e504) * _e1630));
if (_e1632 < _e1609) {
phi_5217_ = _e1609;
phi_5216_ = _e1632;
phi_5212_ = _e1618;
} else {
phi_5217_ = min(_e1607, _e1632);
phi_5216_ = _e1609;
phi_5212_ = _e1613;
}
let _e1636 = phi_5217_;
let _e1638 = phi_5216_;
let _e1640 = phi_5212_;
local_21 = _e1636;
local_22 = _e1638;
local_23 = _e1640;
continue;
} else {
break;
}
continuing {
let _e2300 = local_21;
phi_4990_ = _e2300;
let _e2303 = local_22;
phi_4989_ = _e2303;
phi_4987_ = (_e1611 + 1i);
let _e2307 = local_23;
phi_5211_ = _e2307;
}
}
continue;
} else {
break;
}
continuing {
let _e2290 = local_18;
phi_4895_ = _e2290;
let _e2293 = local_19;
phi_4894_ = _e2293;
let _e2296 = local_20;
phi_4893_ = _e2296;
phi_4892_ = (_e1604 + 1i);
}
}
let _e1644 = local_4;
let _e1646 = local_5;
let _e1650 = local_6;
param_84 = (_e1650 + vec2<f32>(3f, 3f));
let _e1652 = hash22_f((&param_84));
let _e1657 = local_7;
let _e1658 = (_e1657 + (((_e1652 - vec2<f32>(0.5f, 0.5f)) * 0.8f) * _e504));
let _e1659 = g;
fr = (_e1659 - _e1658);
qc = (_e1658 / _e1592);
phi_4931_ = (0.5f * (_e1644 - _e1646));
let _e2318 = local_24;
phi_4899_ = _e2318;
}
let _e1663 = phi_4931_;
let _e1665 = phi_4899_;
if (_e501 > 0f) {
let _e1668 = qc[0u];
let _e1670 = (*p_4)[0u];
qc[0u] = mix(_e1668, _e1670, _e501);
let _e1674 = fr[0u];
fr[0u] = (_e1674 * (1f - _e501));
}
let _e1678 = qc[0u];
let _e1680 = qc[0u];
let _e1683 = qc[1u];
qc[1u] = (_e1683 + (((_e506 * 0.5f) * _e1678) * _e1680));
phi_4929_ = _e1663;
phi_4897_ = _e1665;
}
let _e1686 = phi_4929_;
let _e1688 = phi_4897_;
let _e1689 = qc;
param_85 = _e1689;
let _e1690 = pondUV_f((&param_85));
param_86 = _e1690;
let _e1691 = piece_f((&param_86));
m_3 = _e1691;
let _e1693 = m_3[3u];
let _e1695 = given.uEnergy;
let _e1697 = (0.65f + (0.6f * _e1695));
let _e1699 = clamp((_e1693 * _e1697), 0f, 1f);
let _e1701 = (_e1699 * smoothstep(0f, 0.07f, _e1699));
let _e1702 = qc;
param_87 = _e1702;
let _e1703 = pond_f((&param_87), (&param_88), (&param_89));
let _e1704 = param_88;
let _e1705 = param_89;
tc = _e1705;
let _e1707 = clamp((_e1703 * 1.2f), 0f, 1f);
let _e1710 = clamp((_e1703 * -1.2f), 0f, 1f);
let _e1718 = min((((0.1f + (0.4f * sqrt(_e1701))) + (0.3f * _e1707)) - (0.06f * _e1710)), 0.56f);
let _e1719 = (_e468 > 0f);
phi_4900_ = _e1718;
if _e1719 {
phi_4900_ = min((_e1718 + (0.14f * _e468)), (0.5f + (0.1f * _e504)));
}
let _e1726 = phi_4900_;
let _e1727 = (_e504 > 0f);
phi_4901_ = _e1726;
if _e1727 {
param_90 = (_e1688 + vec2<f32>(71f, 71f));
let _e1729 = hash21_f((&param_90));
phi_4901_ = (_e1726 * mix(1f, (0.75f + (0.5f * _e1729)), _e504));
}
let _e1735 = phi_4901_;
phi_4902_ = _e1735;
if ((_e449 < 0f) && (_e504 == 0f)) {
phi_4902_ = min(_e1735, (0.56f + (0.08f * _e449)));
}
let _e1743 = phi_4902_;
phi_4903_ = _e1743;
if (_e501 > 0f) {
phi_4903_ = mix(_e1743, min((_e1743 * 0.75f), 0.42f), _e501);
}
let _e1749 = phi_4903_;
let _e1750 = (_e503 > 0f);
phi_4921_ = _e1749;
if _e1750 {
phi_4921_ = (_e1749 + (0.06f * _e503));
}
let _e1754 = phi_4921_;
let _e1755 = rpAny;
if (_e1755 > 0f) {
if _e1546 {
phi_4917_ = (_e1565 * _e1565);
} else {
phi_4917_ = _e1565;
}
let _e1761 = phi_4917_;
phi_4918_ = (((_e1572 * _e537) * 1.1f) / _e1761);
} else {
phi_4918_ = ((_e1572 * _e537) * 1.1f);
}
let _e1766 = phi_4918_;
let _e1767 = fr;
let _e1769 = (length(_e1767) - _e1754);
phi_4932_ = _e1769;
if _e1727 {
phi_4932_ = max(_e1769, (0.04f - _e1686));
}
let _e1773 = phi_4932_;
phi_4934_ = _e1773;
if _e1750 {
phi_4934_ = mix(_e1773, (abs((_e1773 + (_e1754 * 0.22f))) - (_e1754 * 0.2f)), _e503);
}
let _e1781 = phi_4934_;
let _e1783 = smoothstep(_e1766, -(_e1766), _e1781);
let _e1784 = m_3[3u];
if (_e1784 > 0.004f) {
let _e1787 = m_3[3u];
phi_4935_ = (pow((_e1691.xyz / vec3(_e1787)), vec3<f32>(1.3f, 1.3f, 1.3f)) * 1.15f);
} else {
phi_4935_ = _e520;
}
let _e1793 = phi_4935_;
phi_4945_ = _e1793;
if _e1719 {
param_91 = (_e1688 + vec2<f32>(13f, 13f));
let _e1795 = hash21_f((&param_91));
let _e1800 = given.uKind[i32((_e1795 * 3.99f))];
let _e1802 = m_3[3u];
phi_4945_ = mix(_e1793, _e1800, vec3(((_e468 * 0.8f) * (1f - smoothstep(0f, 0.35f, _e1802)))));
}
let _e1809 = phi_4945_;
let _e1811 = tc[0u];
let _e1813 = tc[1u];
let _e1815 = tc[2u];
let _e1820 = (_e1705 / vec3(max(max(_e1811, max(_e1813, _e1815)), 0.001f)));
let _e1821 = dot(_e1704, vec2<f32>(-0.70710677f, 0.70710677f));
let _e1824 = (_e1809 * _e1701);
let _e1833 = (_e1821 * -0.02f);
let _e1849 = fr;
let _e1860 = (((((_e525 * 0.06f) + (_e1824 * (0.45f + (1.1f * _e1701)))) * (((1f + (1.4f * _e1707)) - (0.65f * _e1710)) * (1f + clamp(_e1833, -0.5f, 1.2f)))) + (_e1820 * ((_e1707 * 0.8f) + (clamp(_e1833, 0f, 1f) * 0.6f)))) + (((vec3<f32>(1f, 0.96f, 0.9f) * pow(clamp((_e1821 * -0.022f), 0f, 1f), 3f)) * 0.9f) * pow(clamp((1f - (length(((_e1849 / vec2(max(_e1754, 0.01f))) - vec2<f32>(-0.3f, 0.3f))) * 1.3f)), 0f, 1f), 2f)));
let _e1867 = max(_e1781, 0f);
let _e1872 = (1f - _e1783);
let _e1873 = (((((_e1824 * _e1701) * 0.4f) + ((_e1820 * _e1707) * 0.5f)) * exp((_e1867 * -6f))) * _e1872);
let _e1875 = ((_e1860 * _e1783) + (_e1873 * 0.5f));
let _e1876 = rpAny;
phi_4985_ = _e1875;
if (_e1876 > 0f) {
let _e1880 = given.uKind[3i];
let _e1885 = given.uLevel;
let _e1888 = (mix(vec3<f32>(1f, 0.96f, 0.9f), ((_e1880 * 0.8f) + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3<f32>(0.7f, 0.7f, 0.7f)) * (0.6f + (0.5f * _e1885)));
let _e1889 = dot(_e1568, vec2<f32>(-0.7f, 0.7f));
phi_4955_ = 0f;
if (_e477 > 0f) {
let _e1892 = (*p_4);
phi_4955_ = ((_e477 * smoothstep(0.012f, -0.012f, (length(((_e1892 - (_e1568 * 0.0016f)) - vec2<f32>(0.18f, 0.04f))) - (0.3f * _e477)))) * smoothstep(0f, 0.1f, _e477));
}
let _e1904 = phi_4955_;
param_92 = _e515;
let _e1905 = rpDeep_f((&param_92));
param_93 = _e515;
let _e1907 = rpDeep_f((&param_93));
let _e1913 = (_e1889 * -0.02f);
let _e1917 = (*p_4);
param_94 = ((_e1917 * 2.2f) + vec2<f32>(3f, 3f));
let _e1920 = noise_f((&param_94));
param_95 = _e1569;
let _e1926 = ringTintOf_f((&param_95));
let _e1931 = (((mix((_e1905 * 0.28f), ((_e1907 * 0.65f) + vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e512)) * _e463) * (((1f + (0.3f * clamp(_e1913, -1f, 1.2f))) + (0.25f * _e1920)) - 0.12f)) + (((_e1926 * mix(0.03f, 0.06f, _e512)) * clamp(_e1913, 0f, 1f)) * _e463));
phi_4953_ = _e1931;
if (_e511 > 0f) {
let _e1933 = (*p_4);
param_96 = (_e1933 - (_e1568 * 0.0012f));
let _e1936 = pondUV_f((&param_96));
param_97 = _e1936;
let _e1937 = piece_f((&param_97));
mw = _e1937;
let _e1939 = (-(_e1568) * 0.028f);
let _e1945 = mw[3u];
if (_e1945 > 0.004f) {
let _e1948 = mw[3u];
phi_4951_ = (_e1937.xyz / vec3(_e1948));
} else {
phi_4951_ = _e520;
}
let _e1952 = phi_4951_;
let _e1953 = mw[3u];
let _e1958 = given.uKind[1i];
param_98 = _e1958;
let _e1959 = rpDeep_f((&param_98));
param_99 = normalize(vec3<f32>(_e1939.x, _e1939.y, 1f));
param_100 = 0.12f;
param_101 = _e1952;
param_102 = clamp((_e1953 * _e1697), 0f, 1f);
param_103 = ((_e1959 * mix(0.3f, 0.7f, _e463)) + vec3((0.5f * _e512)));
param_104 = _e1888;
let _e1965 = rpWater_f((&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
phi_4953_ = mix(_e1931, _e1965, vec3(_e511));
}
let _e1969 = phi_4953_;
let _e1974 = (*p_4);
param_105 = ((_e1974 * 5f) + vec2<f32>(2f, 2f));
let _e1977 = noise_f((&param_105));
let _e1983 = mix(_e1969, mix(_e1969, ((((_e1880 * _e1880) + vec3<f32>(0.12f, 0.12f, 0.12f)) * mix(0.95f, 1.25f, _e512)) * (0.82f + (0.3f * _e1977))), vec3<f32>(0.85f, 0.85f, 0.85f)), vec3(_e1904));
let _e1986 = fr;
param_106 = (_e1860 + (_e525 * 0.08f));
param_107 = _e1809;
param_108 = _e1701;
param_109 = _e1707;
param_110 = (_e1986 / vec2(max(_e1754, 0.02f)));
param_111 = _e1888;
let _e1990 = rpBody_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
let _e1991 = fr;
let _e1996 = max((length((_e1991 - vec2<f32>(0.2f, -0.22f))) - (_e1754 * 0.8f)), 0f);
let _e2004 = (1f - _e512);
phi_4969_ = _e1875;
if (_e509 == 0f) {
phi_4969_ = (_e1875 + ((_e1983 * _e1872) + (((_e1888 * _e1904) * _e1783) * 0.2f)));
}
let _e2022 = phi_4969_;
let _e2026 = mix(mix(_e2022, (mix((_e1983 * (1f - (0.5f * (_e507 * exp((_e1996 * -9f)))))), (_e1990 * mix(1f, (1.25f * _e2004), (0.5f * _e1904))), vec3(_e1783)) + ((_e1873 * 0.3f) * _e2004)), vec3(_e509)), _e1983, vec3(_e511));
phi_4982_ = _e2026;
if ((_e509 + _e511) > 0f) {
let _e2029 = (*p_4);
let _e2030 = hitAt;
let _e2033 = RH;
let _e2034 = (length((_e2029 - _e2030)) - _e2033);
let _e2037 = given.uKind[4i];
let _e2040 = kH;
phi_4982_ = mix(_e2026, (_e2037 * 0.9f), vec3((((mix(0.5f, 0.9f, _e512) * _e2040) * exp(((-(_e2034) * _e2034) * mix(160f, 70f, _e512)))) * max(_e463, _e511))));
}
let _e2053 = phi_4982_;
phi_4983_ = _e2053;
if (_e477 < 0f) {
let _e2055 = (*p_4);
let _e2057 = given.uTime;
let _e2067 = (*p_4)[0u];
let _e2069 = floor((_e2067 * 3.3333333f));
let _e2076 = ((((_e2055 + vec2((0.006f * sin((_e2057 * 0.13f))))) + (_e1568 * 0.00006f)) * vec2<f32>(3.3333333f, 3.3333333f)) + vec2<f32>(0f, (0.5f * (_e2069 - (floor((_e2069 / 2f)) * 2f)))));
let _e2077 = floor(_e2076);
param_112 = (_e2077 + vec2<f32>(5f, 5f));
let _e2079 = hash21_f((&param_112));
param_113 = (_e2077 + vec2<f32>(61f, 61f));
let _e2088 = hash21_f((&param_113));
let _e2090 = (((0.17f + (0.26f * _e2079)) * smoothstep(0f, (0.3f + (0.7f * _e2079)), -(_e477))) * step(0.3f, _e2088));
param_114 = (_e2077 + vec2<f32>(9f, 9f));
let _e2094 = hash22_f((&param_114));
let _e2100 = (((_e2076 - _e2077) - vec2<f32>(0.5f, 0.5f)) - (((_e2094 - vec2<f32>(0.5f, 0.5f)) * (0.96f - (2f * _e2090))) * 0.6f));
fp = _e2100;
let _e2103 = fp[1u];
let _e2105 = fp[0u];
let _e2115 = ((atan2(_e2103, (_e2105 + 0.00001f)) + (_e2079 * 6.2831855f)) + (0.1f * sin(((_e2057 * 0.1f) + (_e2079 * 9f)))));
let _e2116 = length(_e2100);
let _e2127 = ((4.333333f / _e536) / _e1565);
let _e2139 = step(0.02f, _e2090);
let _e2149 = given.uKind[2i];
param_115 = _e2149;
let _e2150 = rpDeep_f((&param_115));
let _e2153 = given.uKind[1i];
param_116 = _e2153;
let _e2154 = rpDeep_f((&param_116));
param_117 = (_e2077 + vec2<f32>(23f, 23f));
let _e2156 = hash21_f((&param_117));
phi_4983_ = mix((_e2053 * (1f - ((0.45f * _e2139) * smoothstep(0.05f, -0.05f, (length((_e2100 + vec2<f32>(-0.05f, 0.06f))) - _e2090))))), (((mix(_e2150, _e2154, vec3((0.35f * _e2156))) * mix(0.75f, 1f, _e512)) * (((0.65f + (0.35f * clamp((0.5f + dot(_e2100, vec2<f32>(-1.2f, 1.2f))), 0f, 1f))) * (1f - (0.25f * exp((_e2116 * -9f))))) + (0.14f * exp(((-(abs(sin((_e2115 * 7f)))) * _e2116) * 60f))))) + (((_e1888 * 0.1f) * smoothstep((_e2090 * 0.8f), _e2090, _e2116)) * clamp(dot((_e2100 / vec2(max(_e2116, 0.001f))), vec2<f32>(-0.7f, 0.7f)), 0f, 1f))), vec3((smoothstep(_e2127, -(_e2127), (_e2116 - ((_e2090 * (0.25f + (0.75f * smoothstep(0f, 0.07f, (abs(((_e2115 - (floor((_e2115 / 6.2831855f)) * 6.2831855f)) - 3.1415927f)) * 0.31830987f))))) * (0.97f + (0.03f * sin((_e2115 * 9f))))))) * _e2139)));
}
let _e2198 = phi_4983_;
phi_4986_ = _e2198;
if _e1546 {
param_118 = 0f;
let _e2199 = rpSky_f((&param_118));
phi_4986_ = mix(_e2198, (_e2199 + (_e525 * 0.01f)), vec3((smoothstep(0.75f, 0.3f, _e1565) * 0.75f)));
}
let _e2207 = phi_4986_;
phi_4985_ = _e2207;
}
let _e2209 = phi_4985_;
param_119 = (_e2209 * 1.3f);
let _e2211 = screenOf_f((&param_119));
return _e2211;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e327 = (*a);
let _e328 = cos(_e327);
let _e329 = (*a);
let _e330 = sin(_e329);
return mat2x2<f32>(vec2<f32>(_e328, -(_e330)), vec2<f32>(_e330, _e328));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_120: f32;
var phi_5244_: f32;
let _e330 = given.uStand[0u];
param_120 = _e330;
let _e331 = rot_f((&param_120));
let _e332 = (*p_5);
(*p_5) = (_e331 * _e332);
let _e336 = given.uBend[0u];
if (_e336 > 1.5f) {
let _e338 = (6.2831855f / _e336);
let _e339 = (*p_5);
let _e340 = length(_e339);
if (_e340 > 0.00001f) {
let _e343 = (*p_5)[1u];
let _e345 = (*p_5)[0u];
phi_5244_ = atan2(_e343, _e345);
} else {
phi_5244_ = 0f;
}
let _e348 = phi_5244_;
let _e355 = abs(((_e348 - (floor((_e348 / _e338)) * _e338)) - (3.1415927f / _e336)));
(*p_5) = (vec2<f32>(cos(_e355), sin(_e355)) * _e340);
}
let _e362 = given.uBend[1u];
let _e364 = (*p_5);
let _e365 = (*p_5);
let _e370 = (*p_5);
(*p_5) = (_e370 * max(0.2f, (1f + ((0.55f * _e362) * dot(_e364, _e365)))));
let _e374 = given.uBend[2u];
let _e377 = (*p_5)[1u];
let _e380 = given.uTime;
let _e384 = (*p_5)[1u];
let _e392 = (*p_5)[0u];
let _e397 = (*p_5)[0u];
let _e406 = (*p_5);
(*p_5) = (_e406 + (vec2<f32>((sin(((_e377 * 9f) + (_e380 * 0.53f))) + (0.6f * sin(((_e384 * 21f) - (_e380 * 0.71f))))), (sin(((_e392 * 8f) - (_e380 * 0.47f))) + (0.6f * sin(((_e397 * 19f) + (_e380 * 0.67f)))))) * (0.02f * _e374)));
let _e408 = (*p_5);
let _e411 = given.uStand[3u];
let _e415 = given.uStand;
return ((_e408 / vec2(_e411)) + _e415.yz);
}
fn main_1() {
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec3<f32>;
var param_124: vec2<f32>;
var param_125: vec3<f32>;
var param_126: f32;
var param_127: vec3<f32>;
var param_128: vec2<f32>;
var phi_4873_: vec2<f32>;
var phi_4874_: vec3<f32>;
let _e335 = gl_FragCoord_1[0u];
let _e338 = given.uRes[1u];
let _e340 = gl_FragCoord_1[1u];
let _e342 = gl_FragCoord_1;
let _e347 = vec4<f32>(_e335, (_e338 - _e340), _e342.z, _e342.w).xy;
let _e349 = given.uRes;
let _e353 = ((_e347 - (_e349 * 0.5f)) / vec2(_e338));
let _e355 = given.uSize;
let _e358 = (_e353 / vec2((0.5f + _e355)));
let _e360 = given.uWorld;
let _e361 = (_e360 > 0.5f);
phi_4873_ = _e358;
if _e361 {
param_121 = _e358;
let _e362 = worldStand_f((&param_121));
phi_4873_ = _e362;
}
let _e364 = phi_4873_;
param_122 = _e364;
let _e365 = render_f((&param_122));
let _e366 = max(_e365, vec3<f32>(0f, 0f, 0f));
phi_4874_ = _e366;
if _e361 {
param_123 = _e366;
param_124 = _e353;
let _e367 = worldColour_f((&param_123), (&param_124));
phi_4874_ = _e367;
}
let _e369 = phi_4874_;
param_125 = _e369;
let _e371 = given.uHue;
param_126 = _e371;
let _e372 = hueShift_f((&param_125), (&param_126));
param_127 = _e372;
let _e373 = grade_f((&param_127));
let _e375 = given.uTime;
param_128 = (_e347 + vec2((fract(_e375) * 91.7f)));
let _e380 = hash21_f((&param_128));
let _e385 = clamp((_e373 + vec3(((_e380 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e385.x, _e385.y, _e385.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
