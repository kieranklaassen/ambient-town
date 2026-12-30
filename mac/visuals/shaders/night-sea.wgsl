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
var<private> seMoon: vec3<f32>;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> seWorldly: bool;
var<private> oDune: f32;
var<private> seRing: vec3<f32>;
var<private> oCalm: f32;
var<private> oWild: f32;
var<private> oIce: f32;
var<private> oUp: f32;
var<private> oDay: f32;
var<private> oDusk: f32;
var<private> oRain: f32;
var<private> oDisc: f32;
var<private> oLamps: f32;
var<private> oCloud: f32;
var<private> oHills: f32;
var<private> oShoal: f32;
var<private> oDots: f32;
var<private> oRules: f32;
var<private> oDown: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e361 = (*p);
(*p) = fract((_e361 * vec2<f32>(105.354f, 406.228f)));
let _e364 = (*p);
let _e365 = (*p);
let _e368 = (*p);
(*p) = (_e368 + vec2(dot(_e364, (_e365 + vec2<f32>(47.04f, 47.04f)))));
let _e372 = (*p)[0u];
let _e374 = (*p)[1u];
return fract((_e372 * _e374));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e361 = (*c);
let _e369 = (*c)[2u];
let _e373 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e361.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e373)) * _e369);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e363 = (*c_1);
let _e368 = (*c_1);
let _e374 = (*c_1)[2u];
let _e376 = (*c_1)[1u];
let _e379 = mix(vec4<f32>(_e363.z, _e363.y, -1f, 0.6666667f), vec4<f32>(_e368.y, _e368.z, 0f, -0.33333334f), vec4(step(_e374, _e376)));
q = _e379;
let _e382 = (*c_1)[0u];
let _e387 = (*c_1)[0u];
let _e392 = q[0u];
let _e393 = (*c_1)[0u];
r = mix(vec4<f32>(_e379.x, _e379.y, _e379.w, _e382), vec4<f32>(_e387, _e379.y, _e379.z, _e379.x), vec4(step(_e392, _e393)));
let _e398 = r[0u];
let _e400 = r[3u];
let _e402 = r[1u];
let _e404 = (_e398 - min(_e400, _e402));
let _e406 = r[2u];
let _e407 = r[3u];
let _e408 = r[1u];
let _e415 = r[0u];
let _e418 = r[0u];
return vec3<f32>(abs((_e406 + ((_e407 - _e408) / ((6f * _e404) + 0.000001f)))), (_e404 / (_e415 + 0.000001f)), _e418);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4761_: bool;
let _e365 = given.uCalm;
let _e366 = (_e365 <= 0f);
phi_4761_ = _e366;
if _e366 {
let _e368 = given.uPull;
phi_4761_ = (_e368 <= 0f);
}
let _e371 = phi_4761_;
if _e371 {
let _e372 = (*c_2);
return _e372;
}
let _e373 = (*c_2);
param = _e373;
let _e374 = gradeToHsv_f((&param));
h = _e374;
let _e376 = given.uArcMid;
let _e378 = given.uArcWide;
let _e380 = h[0u];
let _e388 = h[1u];
let _e391 = h[2u];
param_1 = vec3<f32>(fract((_e376 + (_e378 * sin((6.2831855f * (_e380 - 0.32f)))))), (_e388 * 0.9f), _e391);
let _e393 = gradeToRgb_f((&param_1));
let _e394 = (*c_2);
let _e396 = given.uPull;
(*c_2) = mix(_e394, _e393, vec3(_e396));
let _e399 = (*c_2);
let _e401 = (*c_2);
(*c_2) = mix(_e401, vec3(dot(_e399, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e365));
let _e405 = min(_e365, 0.5f);
let _e406 = (*c_2);
return ((_e406 * (1f - (0.2f * _e405))) + vec3((0.024f * _e405)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e362 = (*turn);
let _e363 = (_e362 * 6.2831855f);
let _e364 = cos(_e363);
let _e365 = (*c_3);
let _e367 = (*c_3);
let _e372 = (*c_3);
return (((_e365 * _e364) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e367) * sin(_e363))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e372)) * (1f - _e364)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e361 = (*c_4);
return dot(_e361, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5056_: f32;
var phi_5057_: vec3<f32>;
var phi_5058_: f32;
let _e365 = (*c_5);
let _e369 = given.uTouch[0u];
(*c_5) = (min(_e365, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e369)));
let _e373 = (*c_5);
let _e376 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e373, vec3((1f + (select(1.1f, 0.7f, (_e376 < 0f)) * _e376)))), vec3<f32>(0f, 0f, 0f));
let _e384 = (*c_5);
param_2 = _e384;
let _e385 = worldLight_f((&param_2));
let _e388 = given.uTouch[3u];
phi_5056_ = _e385;
if (_e388 > 0f) {
let _e390 = (*c_5);
(*c_5) = max((_e390 + vec3((_e388 * (1f - (2f * min(_e385, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e398 = (*c_5);
param_3 = _e398;
let _e399 = worldLight_f((&param_3));
phi_5056_ = _e399;
}
let _e401 = phi_5056_;
let _e403 = given.uToned;
if (_e403 > 0f) {
let _e405 = clamp(_e401, 0f, 1f);
if (_e405 < 0.5f) {
let _e409 = given.uTones[0i];
let _e412 = given.uTones[1i];
phi_5057_ = mix(_e409, _e412, vec3(smoothstep(0f, 0.5f, _e405)));
} else {
let _e418 = given.uTones[1i];
let _e421 = given.uTones[2i];
phi_5057_ = mix(_e418, _e421, vec3(smoothstep(0.5f, 1f, _e405)));
}
let _e426 = phi_5057_;
let _e427 = (*c_5);
(*c_5) = mix(_e427, _e426, vec3(_e403));
}
let _e430 = (*c_5);
param_4 = _e430;
let _e431 = worldLight_f((&param_4));
let _e433 = (*c_5);
let _e436 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e431), _e433, vec3((1f + (select(1.2f, 1f, (_e436 < 0f)) * _e436)))), vec3<f32>(0f, 0f, 0f));
let _e446 = given.uMist[3u];
if (_e446 > 0f) {
let _e449 = (*p_1)[1u];
let _e451 = clamp((0.5f + _e449), 0f, 1f);
let _e453 = given.uMistFrom;
if (_e453 < 0f) {
phi_5058_ = mix(1f, (1f - _e451), -(_e453));
} else {
phi_5058_ = mix(1f, _e451, _e453);
}
let _e460 = phi_5058_;
let _e461 = (*c_5);
let _e463 = given.uMist;
(*c_5) = mix(_e461, _e463.xyz, vec3(clamp((_e446 * mix(1f, (1.4f * _e460), abs(_e453))), 0f, 1f)));
}
let _e472 = (*c_5);
let _e474 = given.uEdge;
let _e475 = (*p_1);
return (_e472 * (1f - (_e474 * smoothstep(0.3f, 1.05f, length((_e475 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e361 = (*light);
(*light) = max(_e361, vec3<f32>(0f, 0f, 0f));
let _e363 = (*light);
let _e364 = (*light);
let _e368 = (*light);
(*light) = ((_e363 * (vec3<f32>(1f, 1f, 1f) + (_e364 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e368));
let _e371 = (*light);
return pow(_e371, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e361 = (*n);
return fract((sin((_e361 * 127.1f)) * 43758.547f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e361 = (*a);
let _e362 = cos(_e361);
let _e363 = (*a);
let _e364 = sin(_e363);
return mat2x2<f32>(vec2<f32>(_e362, -(_e364)), vec2<f32>(_e364, _e362));
}
fn seStreaks_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var g: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: vec2<f32>;
var phi_5033_: f32;
var phi_5032_: i32;
var local: f32;
var local_1: f32;
phi_5033_ = 0f;
phi_5032_ = 0i;
loop {
let _e366 = phi_5033_;
let _e368 = phi_5032_;
local = _e366;
if (_e368 < 3i) {
let _e370 = f32(_e368);
let _e371 = (*p_2);
param_5 = 0.05f;
let _e372 = rot_f((&param_5));
let _e381 = given.uTime;
let _e384 = (_e381 * (3.2f + (0.7f * _e370)));
g = (((_e371 * _e372) * vec2<f32>((46f + (30f * _e370)), (2.6f + _e370))) + vec2<f32>((_e370 * 9f), (_e384 - (floor((_e384 / 1024f)) * 1024f))));
let _e392 = g[0u];
let _e393 = floor(_e392);
param_6 = (_e393 + (_e370 * 41f));
let _e396 = hash11_f((&param_6));
let _e399 = g[1u];
g[1u] = (_e399 + (17f * _e396));
let _e401 = g[1u];
param_7 = (vec2<f32>(_e393, floor(_e401)) + vec2((_e370 * 3f)));
let _e407 = hash21_f((&param_7));
let _e408 = g[1u];
let _e409 = fract(_e408);
let _e411 = g[0u];
local_1 = (_e366 + ((((step(0.72f, _e407) * smoothstep(0.5f, 0.1f, abs((fract(_e411) - 0.5f)))) * smoothstep(0f, 0.15f, _e409)) * smoothstep(0.75f, 0.3f, _e409)) * (0.5f - (0.1f * _e370))));
continue;
} else {
break;
}
continuing {
let _e430 = local_1;
phi_5033_ = _e430;
phi_5032_ = (_e368 + 1i);
}
}
let _e427 = local;
return _e427;
}
fn seAir_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e363 = given.uKind[0i];
let _e364 = (_e363 * _e363);
let _e367 = given.uKind[1i];
let _e368 = (_e367 * _e367);
let _e371 = given.uKind[4i];
let _e374 = (*rd)[1u];
let _e375 = max(_e374, 0f);
let _e376 = (*rd);
let _e380 = seMoon;
let _e384 = oDay;
let _e394 = given.uLevel;
let _e408 = oDusk;
return (((mix(mix(vec3<f32>(0.98f, 0.95f, 0.88f), (_e368 * 1.2f), vec3<f32>(0.4f, 0.4f, 0.4f)), ((_e364 * 1.5f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3(smoothstep(0f, 0.42f, _e375))) * _e384) * (0.75f + (0.25f * _e394))) + ((mix(mix(((_e371 * _e371) * (0.5f + (0.7f * pow((0.5f + (0.5f * dot(normalize((_e376.xz + vec2<f32>(0.0001f, 0.0001f))), normalize(_e380.xz)))), 6f)))), (_e368 * 0.45f), vec3(smoothstep(0f, 0.16f, _e375))), (_e364 * 0.16f), vec3(smoothstep(0.06f, 0.5f, _e375))) * _e408) * (0.5f + (0.7f * _e394))));
}
fn seDrawn_f(c_6: ptr<function, vec3<f32>>, q_1: ptr<function, vec3<f32>>, t: ptr<function, f32>, h0_: ptr<function, f32>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_8: vec3<f32>;
var phi_5013_: f32;
var phi_5012_: i32;
var phi_5024_: f32;
var phi_5026_: f32;
var phi_5030_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var phi_5015_: f32;
var phi_5014_: i32;
var phi_5016_: f32;
var phi_5018_: f32;
var phi_5022_: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
let _e366 = (*t);
let _e368 = log2(max(_e366, 1f));
let _e369 = fract(_e368);
let _e372 = exp2((4.6f - floor(_e368)));
let _e373 = (*c_6);
let _e374 = dot(_e373, vec3<f32>(0.3f, 0.5f, 0.2f));
let _e375 = oDay;
let _e377 = (*t);
param_8 = vec3<f32>(0f, 0.2f, 1f);
let _e384 = seAir_f((&param_8));
let _e386 = oDusk;
let _e388 = (((vec3<f32>(0.9f, 0.87f, 0.8f) * _e375) * (0.55f + (0.45f * exp((_e377 * -0.01f))))) + ((_e384 * 0.25f) * _e386));
let _e389 = oDots;
if (_e389 > 0f) {
phi_5013_ = 0f;
phi_5012_ = 0i;
loop {
let _e392 = phi_5013_;
let _e394 = phi_5012_;
local_2 = _e392;
local_3 = _e392;
local_4 = _e392;
if (_e394 < 2i) {
let _e396 = (_e394 == 0i);
if _e396 {
phi_5024_ = _e372;
} else {
phi_5024_ = (_e372 * 0.5f);
}
let _e399 = phi_5024_;
let _e400 = (*q_1);
let _e412 = oDay;
let _e416 = oDay;
if _e396 {
phi_5026_ = (1f - _e369);
} else {
phi_5026_ = (0.5f + (0.5f * _e369));
}
let _e426 = phi_5026_;
let _e427 = (((0.17f + ((0.3f * sqrt(clamp((_e374 * 1.6f), 0f, 1f))) * (1f - _e412))) + ((0.2f * _e416) * clamp((1f - _e374), 0f, 1f))) * _e426);
if _e396 {
phi_5030_ = smoothstep(1f, 0.6f, _e369);
} else {
phi_5030_ = 1f;
}
let _e434 = phi_5030_;
local_8 = max(_e392, (smoothstep((_e427 + 0.07f), (_e427 - 0.05f), length(abs((fract((((_e400.xz * _e399) * vec2<f32>(1f, 0.5f)) + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))))) * _e434));
continue;
} else {
break;
}
continuing {
let _e551 = local_8;
phi_5013_ = _e551;
phi_5012_ = (_e394 + 1i);
}
}
let _e438 = (*c_6);
let _e439 = (*c_6);
let _e441 = oDay;
let _e445 = (*c_6);
let _e449 = given.uKind[0i];
let _e452 = (*h0_);
let _e456 = (*c_6);
let _e458 = oDay;
let _e462 = local_2;
let _e464 = local_3;
let _e466 = local_4;
let _e469 = oDots;
(*c_6) = mix(_e438, mix((_e388 + ((_e439 * 0.06f) * (1f - _e441))), mix(((_e445 * 2.6f) + (((_e449 * _e449) * 0.07f) * (0.5f + _e452))), (_e456 * 0.5f), vec3(_e458)), vec3<f32>(_e462, _e464, _e466)), vec3(_e469));
}
let _e472 = oRules;
if (_e472 > 0f) {
phi_5015_ = 0f;
phi_5014_ = 0i;
loop {
let _e475 = phi_5015_;
let _e477 = phi_5014_;
local_5 = _e475;
local_6 = _e475;
local_7 = _e475;
if (_e477 < 2i) {
let _e479 = (_e477 == 0i);
if _e479 {
phi_5016_ = _e372;
} else {
phi_5016_ = (_e372 * 0.5f);
}
let _e482 = phi_5016_;
let _e483 = (_e482 * 0.55f);
let _e485 = (*q_1)[2u];
let _e487 = (*h0_);
let _e488 = (0.6f * _e487);
let _e499 = oDay;
if _e479 {
phi_5018_ = (1f - _e369);
} else {
phi_5018_ = (0.5f + (0.5f * _e369));
}
let _e507 = phi_5018_;
let _e508 = ((0.1f + (0.14f * mix(clamp(_e374, 0f, 1f), clamp((1f - _e374), 0f, 1f), _e499))) * _e507);
if _e479 {
phi_5022_ = smoothstep(1f, 0.6f, _e369);
} else {
phi_5022_ = 1f;
}
let _e514 = phi_5022_;
local_9 = max(_e475, (smoothstep((_e508 + 0.06f), (_e508 - 0.05f), abs((fract(((_e483 * (_e485 + _e488)) + 0.5f)) - 0.5f))) * _e514));
continue;
} else {
break;
}
continuing {
let _e561 = local_9;
phi_5015_ = _e561;
phi_5014_ = (_e477 + 1i);
}
}
let _e518 = (*c_6);
let _e519 = (*c_6);
let _e521 = oDay;
let _e525 = (*c_6);
let _e527 = (*h0_);
let _e532 = (*c_6);
let _e534 = oDay;
let _e538 = local_5;
let _e540 = local_6;
let _e542 = local_7;
let _e545 = oRules;
(*c_6) = mix(_e518, mix((_e388 + ((_e519 * 0.08f) * (1f - _e521))), mix(((_e525 * 2.4f) + vec3((0.012f * (0.5f + _e527)))), (_e532 * 0.12f), vec3(_e534)), vec3<f32>(_e538, _e540, _e542)), vec3(_e545));
}
let _e548 = (*c_6);
return _e548;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e363 = (*p_3);
param_9 = _e363;
let _e364 = hash21_f((&param_9));
let _e365 = (*p_3);
param_10 = ((_e365 + vec2(_e364)) + vec2<f32>(17.3f, 17.3f));
let _e369 = hash21_f((&param_10));
return vec2<f32>(_e364, _e369);
}
fn sePlate_f(x: ptr<function, vec2<f32>>) -> vec2<f32> {
var mine: vec2<f32>;
var h_1: vec2<f32>;
var param_11: vec2<f32>;
var phi_4986_: f32;
var phi_4985_: f32;
var phi_4984_: i32;
var phi_4990_: f32;
var phi_4989_: f32;
var phi_4987_: i32;
var phi_4994_: f32;
var phi_4993_: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e364 = (*x);
let _e366 = (*x);
mine = vec2<f32>(0f, 0f);
phi_4986_ = 9f;
phi_4985_ = 9f;
phi_4984_ = -1i;
loop {
let _e369 = phi_4986_;
let _e371 = phi_4985_;
let _e373 = phi_4984_;
local_10 = _e371;
local_11 = _e369;
if (_e373 <= 1i) {
phi_4990_ = _e371;
phi_4989_ = _e369;
phi_4987_ = -1i;
loop {
let _e376 = phi_4990_;
let _e378 = phi_4989_;
let _e380 = phi_4987_;
local_12 = _e378;
local_13 = _e376;
if (_e380 <= 1i) {
let _e384 = vec2<f32>(f32(_e380), f32(_e373));
param_11 = (floor(_e364) + _e384);
let _e386 = hash22_f((&param_11));
h_1 = _e386;
let _e392 = given.uTime;
let _e401 = ((((_e384 + vec2<f32>(0.5f, 0.5f)) + ((_e386 - vec2<f32>(0.5f, 0.5f)) * 0.8f)) + (sin((vec2((_e392 * 0.2f)) + (_e386.yx * 20f))) * 0.04f)) - fract(_e366));
let _e404 = h_1[0u];
let _e406 = (dot(_e401, _e401) - (0.16f * _e404));
if (_e406 < _e378) {
mine = _e386;
phi_4994_ = _e378;
phi_4993_ = _e406;
} else {
phi_4994_ = min(_e376, _e406);
phi_4993_ = _e378;
}
let _e410 = phi_4994_;
let _e412 = phi_4993_;
local_14 = _e410;
local_15 = _e412;
continue;
} else {
break;
}
continuing {
let _e437 = local_14;
phi_4990_ = _e437;
let _e440 = local_15;
phi_4989_ = _e440;
phi_4987_ = (_e380 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e430 = local_12;
phi_4986_ = _e430;
let _e433 = local_13;
phi_4985_ = _e433;
phi_4984_ = (_e373 + 1i);
}
}
let _e416 = local_10;
let _e418 = local_11;
let _e421 = mine[0u];
let _e424 = mine[1u];
return vec2<f32>((_e416 - _e418), fract(((_e421 * 7.7f) + _e424)));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e366 = (*p_4);
let _e367 = floor(_e366);
let _e368 = (*p_4);
let _e369 = fract(_e368);
f = ((_e369 * _e369) * (vec2<f32>(3f, 3f) - (_e369 * 2f)));
param_12 = _e367;
let _e374 = hash21_f((&param_12));
param_13 = (_e367 + vec2<f32>(1f, 0f));
let _e376 = hash21_f((&param_13));
let _e378 = f[0u];
param_14 = (_e367 + vec2<f32>(0f, 1f));
let _e381 = hash21_f((&param_14));
param_15 = (_e367 + vec2<f32>(1f, 1f));
let _e383 = hash21_f((&param_15));
let _e384 = f[0u];
let _e387 = f[1u];
return mix(mix(_e374, _e376, _e378), mix(_e381, _e383, _e384), _e387);
}
fn seFbm_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e365 = (*p_5);
param_16 = _e365;
let _e366 = noise_f((&param_16));
let _e368 = (*p_5);
param_17 = ((_e368 * 2.03f) + vec2<f32>(7.1f, 7.1f));
let _e371 = noise_f((&param_17));
let _e374 = (*p_5);
param_18 = ((_e374 * 4.1f) + vec2<f32>(3.7f, 3.7f));
let _e377 = noise_f((&param_18));
let _e380 = (*p_5);
param_19 = ((_e380 * 8.3f) + vec2<f32>(1.1f, 1.1f));
let _e383 = noise_f((&param_19));
return ((((0.5f * _e366) + (0.25f * _e371)) + (0.14f * _e377)) + (0.07f * _e383));
}
fn seSkin_f(was: ptr<function, vec3<f32>>, q_2: ptr<function, vec3<f32>>, ro: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, t_1: ptr<function, f32>, h0_1: ptr<function, f32>, fres: ptr<function, f32>, hue: ptr<function, vec3<f32>>, loud: ptr<function, f32>) -> vec3<f32> {
var param_20: vec3<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var in: vec3<f32>;
var w: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var pl: vec2<f32>;
var param_37: vec2<f32>;
var near: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var m: vec3<f32>;
var param_44: vec2<f32>;
var h_2: vec2<f32>;
var param_45: vec2<f32>;
var phi_4995_: vec3<f32>;
var phi_4998_: vec3<f32>;
var phi_5000_: vec3<f32>;
var phi_5003_: vec3<f32>;
var phi_5004_: vec3<f32>;
var phi_5007_: vec3<f32>;
var phi_5005_: f32;
var phi_5010_: vec3<f32>;
var phi_5008_: i32;
var phi_5009_: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
let _e404 = given.uKind[0i];
let _e405 = (_e404 * _e404);
let _e408 = given.uKind[2i];
let _e409 = (_e408 * _e408);
let _e410 = (*was);
param_20 = vec3<f32>(0f, 0.35f, 0.9f);
let _e411 = seAir_f((&param_20));
let _e412 = seMoon;
let _e416 = given.uLevel;
let _e419 = oDay;
let _e422 = oDusk;
let _e424 = (((0.2f + (0.12f * _e416)) + (0.95f * _e419)) + (0.45f * _e422));
let _e425 = (*t_1);
let _e428 = exp((_e425 * -0.06f));
let _e429 = oDay;
phi_4995_ = _e410;
if (_e429 > 0f) {
let _e431 = (*h0_1);
let _e436 = (*n_1);
let _e437 = (*rd_2);
let _e444 = oDay;
let _e446 = (*fres);
phi_4995_ = (_e410 + (((((_e405 * (0.1f + (0.6f * clamp(_e431, 0f, 1f)))) * (0.4f + (1.2f * clamp(dot(_e436, -(_e437)), 0f, 1f)))) * _e444) * (1f - _e446)) * (0.7f + (0.5f * _e416))));
}
let _e454 = phi_4995_;
let _e455 = oWild;
phi_4998_ = _e454;
if (_e455 > 0f) {
let _e457 = (*q_2);
let _e461 = given.uTime;
param_21 = ((_e457.xz * 1.7f) + vec2((_e461 * 0.1f)));
let _e465 = noise_f((&param_21));
let _e467 = (*q_2);
param_22 = (_e467.xz * 6f);
let _e470 = noise_f((&param_22));
let _e473 = (*q_2);
param_23 = (_e473.xz * 17f);
let _e476 = noise_f((&param_23));
let _e479 = (((_e465 * 0.6f) + (_e470 * 0.5f)) + ((0.25f * _e476) * _e428));
let _e480 = (*h0_1);
let _e485 = given.uHigh;
let _e489 = (*q_2);
param_24 = 0.7f;
let _e491 = rot_f((&param_24));
let _e494 = (*q_2);
param_25 = (_e494.xz * 1.3f);
let _e497 = seFbm_f((&param_25));
param_26 = (((_e489.xz * _e491) * 2.6f) + vec2((1.6f * _e497)));
let _e501 = seFbm_f((&param_26));
let _e505 = (*h0_1);
let _e514 = (*n_1)[1u];
let _e524 = oWild;
phi_4998_ = mix(_e454, (((_e411 * 0.8f) + (vec3<f32>(0.5f, 0.56f, 0.64f) * _e424)) * ((0.3f + (0.5f * clamp(_e514, 0f, 1f))) + ((0.45f * _e479) * (0.4f + (0.6f * _e428))))), vec3(((_e524 * clamp((smoothstep(1.3f, 1.95f, ((_e480 + (0.9f * (_e479 - 0.6f))) + (0.3f * _e485))) + (((smoothstep(0.035f, 0f, abs((_e501 - 0.48f))) * smoothstep(0.2f, 1.2f, _e505)) * 0.4f) * _e428)), 0f, 1f)) * 0.85f)));
}
let _e532 = phi_4998_;
let _e533 = oShoal;
phi_5000_ = _e532;
if (_e533 > 0f) {
let _e535 = (*rd_2);
let _e536 = (*n_1);
let _e539 = refract(_e535, normalize(mix(vec3<f32>(0f, 1f, 0f), _e536, vec3<f32>(0.5f, 0.5f, 0.5f))), 0.75f);
in = _e539;
let _e540 = (*q_2);
let _e544 = in[1u];
let _e549 = (*h0_1);
let _e553 = (_e540.xz + ((_e539.xz / vec2(max(-(_e544), 0.2f))) * (0.35f + (0.3f * _e549))));
let _e554 = (_e553 * 1.1f);
param_27 = _e554;
let _e555 = noise_f((&param_27));
param_28 = (_e554 + vec2<f32>(20f, 20f));
let _e557 = noise_f((&param_28));
w = (_e553 + (vec2<f32>(_e555, _e557) * 0.35f));
let _e562 = w[1u];
param_29 = (_e553 * 0.6f);
let _e565 = noise_f((&param_29));
param_30 = (_e553 * 24f);
let _e572 = noise_f((&param_30));
let _e575 = (_e553 * 1.9f);
let _e577 = given.uTime;
param_31 = (_e575 + vec2((_e577 * 0.22f)));
let _e581 = noise_f((&param_31));
param_32 = ((_e575 - vec2((_e577 * 0.19f))) + vec2<f32>(11f, 11f));
let _e586 = noise_f((&param_32));
let _e589 = ((_e553 * 1.6f) + (vec2<f32>(_e581, _e586) * 0.6f));
param_33 = _e589;
let _e590 = noise_f((&param_33));
param_34 = (((_e589 * 1.3f) + vec2<f32>(8f, 8f)) + vec2((_e577 * 0.1f)));
let _e600 = noise_f((&param_34));
let _e606 = pow(((1f - abs(((2f * _e590) - 1f))) * (1f - abs(((2f * _e600) - 1f)))), 4f);
let _e620 = ((mix(vec3<f32>(0.75f, 0.68f, 0.55f), (_e409 * 1.2f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.5f + (0.4f * (0.5f + (0.5f * sin(((_e562 * 9f) + (2.5f * _e565))))))) + (0.25f * (_e572 * _e428)))) * (0.6f + ((_e606 * 2.4f) * (0.4f + (0.6f * max(_e424, 0.3f))))));
let _e624 = (*t_1);
let _e632 = (*hue);
let _e633 = (*hue);
let _e635 = (*loud);
let _e641 = (*fres);
let _e646 = oShoal;
phi_5000_ = mix(_e532, mix(((mix(_e620, (_e620 * ((_e405 * 1.5f) + vec3<f32>(0.15f, 0.15f, 0.15f))), vec3(clamp((0.25f + (0.04f * _e624)), 0f, 1f))) * (0.1f + _e424)) + (((_e632 * _e633) * _e635) * (0.25f + (_e606 * 1.8000001f)))), _e532, vec3(clamp((_e641 * 1.4f), 0f, 1f))), vec3(_e646));
}
let _e650 = phi_5000_;
let _e651 = oIce;
phi_5003_ = _e650;
if (_e651 > 0f) {
let _e653 = (*q_2);
let _e655 = (*q_2);
param_35 = (_e655.xz * 0.3f);
let _e658 = noise_f((&param_35));
let _e659 = (*q_2);
param_36 = ((_e659.xz * 0.3f) + vec2<f32>(8f, 8f));
let _e663 = noise_f((&param_36));
let _e667 = ((_e653.xz + (vec2<f32>(_e658, _e663) * 1.5f)) * 0.42f);
param_37 = _e667;
let _e668 = sePlate_f((&param_37));
pl = _e668;
let _e669 = (*rd_2);
param_38 = (_e667 - (normalize((_e669.xz + vec2<f32>(0.0001f, 0.0001f))) * 0.05f));
let _e675 = sePlate_f((&param_38));
near = _e675;
let _e677 = pl[1u];
let _e679 = pl[1u];
let _e682 = (0.28f * fract((_e679 * 9f)));
let _e683 = (0.1f + _e682);
let _e684 = (_e682 + 0.14f);
let _e685 = (*t_1);
let _e689 = pl[0u];
let _e693 = near[0u];
let _e696 = near[1u];
let _e699 = (*q_2);
param_39 = (_e699.xz * 1.3f);
let _e702 = noise_f((&param_39));
let _e705 = (*q_2);
param_40 = (_e705.xz * 9f);
let _e708 = noise_f((&param_40));
let _e723 = pl[1u];
let _e729 = given.uKind[4i];
let _e731 = (*rd_2);
let _e733 = seMoon;
let _e739 = (*hue);
let _e740 = (*hue);
let _e742 = (*loud);
let _e745 = ((((((_e411 * 0.75f) + ((vec3<f32>(0.52f, 0.6f, 0.72f) * _e424) * (0.5f + (0.8f * clamp((normalize((_e412 + vec3<f32>(-0.25f, 0.14f, -0.2f))).y + 0.2f), 0f, 1f))))) * ((0.75f + (0.3f * _e702)) + ((0.2f * (_e708 - 0.5f)) * _e428))) * (0.85f + (0.25f * _e723))) + ((_e729 * 0.12f) * pow(clamp(dot(reflect(_e731, vec3<f32>(0f, 1f, 0f)), _e733), 0f, 1f), 12f))) + (((_e739 * _e740) * _e742) * 0.35f));
let _e754 = oIce;
phi_5003_ = mix(_e650, mix(_e745, (((_e745 * vec3<f32>(0.4f, 0.55f, 0.65f)) * 0.6f) + (_e405 * 0.05f)), vec3(((1f - (smoothstep(_e683, _e684, _e693) * step(0.16f, _e696))) * 0.8f))), vec3((_e754 * max((smoothstep(_e683, (_e684 + (0.002f * _e685)), _e689) * step(0.16f, _e677)), 0f))));
}
let _e760 = phi_5003_;
let _e761 = oDune;
phi_5007_ = _e760;
phi_5005_ = _e424;
if (_e761 > 0f) {
let _e763 = (*q_2);
param_41 = 0.25f;
let _e765 = rot_f((&param_41));
let _e768 = (*q_2);
param_42 = (_e768.xz * 0.9f);
let _e771 = noise_f((&param_42));
param_43 = (((_e763.xz * _e765) * vec2<f32>(2f, 17f)) + vec2((3f * _e771)));
let _e775 = noise_f((&param_43));
let _e776 = (*n_1);
let _e783 = normalize(((_e776 * vec3<f32>(1.6f, 1f, 1.6f)) + vec3<f32>(0f, 0f, ((0.9f * (_e775 - 0.5f)) * _e428))));
m = _e783;
let _e785 = clamp(dot(_e783, vec3<f32>(-0.83f, 0.36f, 0.42f)), 0f, 1f);
let _e787 = m[2u];
let _e791 = oDay;
let _e794 = oDusk;
let _e797 = (_e424 + ((0.4f * (1f - _e791)) * (1f - _e794)));
let _e799 = (*q_2);
param_44 = (_e799.xz * 30f);
let _e802 = noise_f((&param_44));
let _e806 = (mix(_e409, _e408, vec3<f32>(0.15f, 0.15f, 0.15f)) * (0.85f + ((0.3f * _e802) * _e428)));
let _e808 = oDay;
let _e809 = oDusk;
let _e822 = given.uKind[4i];
let _e824 = oDusk;
let _e831 = (*hue);
let _e832 = (*hue);
let _e834 = (*loud);
let _e840 = (((_e806 * ((_e411 * 0.35f) + ((mix(vec3<f32>(0.62f, 0.74f, 1f), vec3<f32>(1f, 0.92f, 0.8f), vec3(max(_e808, _e809))) * _e797) * (0.07f + ((1.9f * _e785) * _e785))))) + (((((_e822 * _e822) * _e824) * 0.4f) * (1f - clamp((0.5f + (0.5f * _e787)), 0f, 1f))) * _e785)) + ((((_e831 * _e832) * _e834) * (0.2f + (0.8f * _e785))) * 0.8f));
let _e842 = given.uVar;
phi_5004_ = _e840;
if (_e842 > 0.5f) {
let _e844 = (*was);
phi_5004_ = (_e840 + ((_e844 * 0.5f) * _e806));
}
let _e849 = phi_5004_;
let _e850 = oDune;
phi_5007_ = mix(_e760, _e849, vec3(_e850));
phi_5005_ = _e797;
}
let _e854 = phi_5007_;
let _e856 = phi_5005_;
let _e857 = (*q_2);
let _e859 = seRing;
let _e864 = seRing[2u];
let _e865 = (length((_e857.xz - _e859.xy)) - _e864);
let _e868 = given.uKind[4i];
let _e871 = given.uHits;
let _e873 = given.uCue;
let _e884 = (_e854 + (((mix(_e868, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)) * max(_e871, _e873)) * exp(((-(_e865) * _e865) * 0.5f))) * (0.15f + (0.5f * _e856))));
let _e885 = oRain;
phi_5009_ = _e884;
if (_e885 > 0f) {
phi_5010_ = _e884;
phi_5008_ = 0i;
loop {
let _e888 = phi_5010_;
let _e890 = phi_5008_;
local_17 = _e888;
if (_e890 < 2i) {
let _e892 = (*q_2);
let _e894 = f32(_e890);
let _e900 = ((_e892.xz * (2.2f + (1.7f * _e894))) + vec2((9f * _e894)));
param_45 = (floor(_e900) + vec2((_e894 * 5f)));
let _e905 = hash22_f((&param_45));
h_2 = _e905;
let _e907 = given.uTime;
let _e910 = h_2[0u];
let _e913 = fract(((_e907 * 0.55f) + (_e910 * 9f)));
let _e919 = length(((fract(_e900) - vec2<f32>(0.5f, 0.5f)) - ((_e905 - vec2<f32>(0.5f, 0.5f)) * 0.3f)));
let _e920 = oRain;
let _e937 = (*hue);
local_16 = (_e888 + ((((_e411 * 0.25f) + vec3((0.1f * _e856))) + (_e937 * 0.1f)) * ((((_e920 * exp(-(pow(((_e919 - (0.45f * _e913)) * 22f), 2f)))) * (1f - _e913)) * smoothstep(0.5f, 0.35f, _e919)) * _e428)));
continue;
} else {
break;
}
continuing {
let _e954 = local_16;
phi_5010_ = _e954;
phi_5008_ = (_e890 + 1i);
}
}
let _e958 = local_17;
phi_5009_ = _e958;
}
let _e944 = phi_5009_;
return _e944;
}
fn seFade_f(uv: ptr<function, vec2<f32>>) -> f32 {
var d: vec2<f32>;
let _e362 = (*uv);
d = (vec2<f32>(0.5f, 0.5f) - abs((_e362 - vec2<f32>(0.5f, 0.5f))));
let _e367 = d[0u];
let _e370 = d[1u];
let _e373 = oUp;
let _e374 = oDay;
let _e375 = oWild;
let _e376 = oDune;
return mix(1f, (smoothstep(0f, 0.16f, _e367) * smoothstep(0f, 0.16f, _e370)), max(_e373, max(_e374, max(_e375, _e376))));
}
fn piece_f(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_348_: bool;
var phi_355_: bool;
var phi_362_: bool;
let _e362 = (*uv_1)[0u];
let _e363 = (_e362 < 0f);
phi_348_ = _e363;
if !(_e363) {
let _e365 = (*uv_1)[0u];
phi_348_ = (_e365 > 1f);
}
let _e368 = phi_348_;
phi_355_ = _e368;
if !(_e368) {
let _e371 = (*uv_1)[1u];
phi_355_ = (_e371 < 0f);
}
let _e374 = phi_355_;
phi_362_ = _e374;
if !(_e374) {
let _e377 = (*uv_1)[1u];
phi_362_ = (_e377 > 1f);
}
let _e380 = phi_362_;
if _e380 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e381 = (*uv_1);
let _e382 = textureSample(uMapT, uMapS, _e381);
return _e382;
}
fn seWhere_f(under: ptr<function, vec2<f32>>, uv_2: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e362 = (*uv_2);
let _e364 = (*under)[0u];
let _e366 = (*under)[1u];
let _e373 = (*under)[1u];
let _e378 = oUp;
return mix(_e362, vec2<f32>((((_e364 / (9f + (0.55f * max(_e366, 0f)))) * 0.5f) + 0.5f), (1f - ((_e373 - 0.5f) * 0.041666668f))), vec2(_e378));
}
fn seWave_f(x_1: ptr<function, vec2<f32>>, f_1: ptr<function, f32>, t_2: ptr<function, f32>, sharp: ptr<function, f32>) -> f32 {
var param_46: vec2<f32>;
var param_47: vec2<f32>;
let _e366 = (*x_1);
let _e367 = (*f_1);
param_46 = ((_e366 * _e367) * 0.35f);
let _e370 = noise_f((&param_46));
let _e371 = (*x_1);
let _e372 = (*f_1);
param_47 = (((_e371 * _e372) * 0.35f) + vec2<f32>(9f, 9f));
let _e376 = noise_f((&param_47));
let _e380 = (*f_1);
let _e383 = (*x_1);
(*x_1) = (_e383 + (((vec2<f32>(_e370, _e376) - vec2<f32>(0.5f, 0.5f)) * 1.6f) / vec2(_e380)));
let _e386 = (*x_1)[0u];
let _e387 = (*f_1);
let _e389 = (*t_2);
let _e393 = (*x_1)[1u];
let _e394 = (*f_1);
let _e397 = (*t_2);
let _e404 = (*sharp);
return pow((0.5f + (0.25f * (sin(((_e386 * _e387) + _e389)) + sin((((_e393 * _e394) * 0.83f) - (_e397 * 0.7f)))))), _e404);
}
fn seHeight_f(x_2: ptr<function, vec2<f32>>, n_2: ptr<function, i32>) -> f32 {
var param_48: f32;
var param_49: vec2<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var w_1: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var phi_4936_: f32;
var phi_4938_: f32;
var phi_4937_: f32;
var phi_4941_: f32;
var phi_4943_: f32;
var phi_4942_: f32;
let _e393 = given.uTime;
let _e394 = (_e393 * 0.6f);
let _e396 = given.uVar;
let _e397 = seWorldly;
phi_4936_ = _e394;
if _e397 {
let _e398 = oDune;
phi_4936_ = (_e394 * (1f - (0.93f * _e398)));
}
let _e403 = phi_4936_;
let _e405 = given.uLow;
let _e406 = (0.5f * _e405);
let _e409 = given.uEnergy;
let _e412 = (*x_2);
param_48 = 0.3f;
let _e413 = rot_f((&param_48));
param_49 = (_e412 * _e413);
param_50 = 0.33f;
param_51 = _e403;
param_52 = mix(1.7f, 1.2f, _e396);
let _e416 = seWave_f((&param_49), (&param_50), (&param_51), (&param_52));
let _e419 = given.uMid;
let _e422 = (*x_2);
param_53 = -0.9f;
let _e423 = rot_f((&param_53));
param_54 = ((_e422 * _e423) + vec2<f32>(5f, 5f));
param_55 = 0.85f;
param_56 = (_e403 * 1.3f);
param_57 = mix(2f, 1.2f, _e396);
let _e428 = seWave_f((&param_54), (&param_55), (&param_56), (&param_57));
let _e430 = ((((0.2f + _e406) + (0.1f * _e409)) * _e416) + ((0.16f + (0.12f * _e419)) * _e428));
let _e431 = (*n_2);
phi_4937_ = _e430;
if (_e431 > 2i) {
let _e435 = (*x_2);
param_58 = 1.9f;
let _e436 = rot_f((&param_58));
param_59 = ((_e435 * _e436) + vec2<f32>(11f, 11f));
param_60 = 2.2f;
param_61 = (_e403 * 1.9f);
param_62 = 2.2f;
let _e440 = seWave_f((&param_59), (&param_60), (&param_61), (&param_62));
let _e444 = given.uHigh;
let _e449 = (*x_2);
param_63 = 0.7f;
let _e450 = rot_f((&param_63));
param_64 = ((_e449 * _e450) + vec2<f32>(3f, 3f));
param_65 = 5.9f;
param_66 = (_e403 * 2.6f);
param_67 = 2f;
let _e454 = seWave_f((&param_64), (&param_65), (&param_66), (&param_67));
let _e456 = ((_e430 + ((0.075f * mix(1f, 0.8f, _e396)) * _e440)) + (((0.024f + (0.02f * _e444)) * mix(1f, 0.5f, _e396)) * _e454));
let _e457 = (*n_2);
phi_4938_ = _e456;
if (_e457 > 4i) {
let _e461 = (*x_2);
param_68 = 2.6f;
let _e462 = rot_f((&param_68));
param_69 = ((_e461 * _e462) + vec2<f32>(7f, 7f));
param_70 = 15f;
param_71 = (_e403 * 3.5f);
param_72 = 2f;
let _e466 = seWave_f((&param_69), (&param_70), (&param_71), (&param_72));
phi_4938_ = (_e456 + ((0.008f * (1f - _e396)) * _e466));
}
let _e470 = phi_4938_;
phi_4937_ = _e470;
}
let _e472 = phi_4937_;
let _e473 = (*x_2);
let _e474 = seRing;
let _e477 = length((_e473 - _e474.xy));
let _e480 = seRing[2u];
let _e485 = seRing[2u];
let _e493 = given.uHits;
let _e495 = given.uCue;
let _e498 = seRing[2u];
let _e502 = (_e472 + (((((0.12f * _e396) * sin(((_e477 - _e480) * 5f))) * exp(-(pow(((_e477 - _e485) * 0.9f), 2f)))) * max(_e493, _e495)) / (1f + (0.25f * _e498))));
let _e503 = seWorldly;
phi_4942_ = _e502;
if _e503 {
let _e504 = oCalm;
let _e507 = (_e502 * (1f - (0.96f * _e504)));
let _e509 = (*x_2);
param_73 = ((_e509 * 0.1f) + vec2<f32>(4f, 4f));
let _e512 = noise_f((&param_73));
let _e515 = oDune;
let _e517 = mix(_e507, ((0.5f * _e507) + (0.45f * _e512)), (_e515 * 0.6f));
let _e518 = oWild;
phi_4941_ = _e517;
if (_e518 > 0f) {
let _e520 = (*x_2);
let _e521 = (*x_2);
param_74 = (_e521 * 0.16f);
let _e523 = noise_f((&param_74));
let _e524 = (*x_2);
param_75 = ((_e524 * 0.16f) + vec2<f32>(30f, 30f));
let _e527 = noise_f((&param_75));
w_1 = (_e520 + (vec2<f32>(_e523, _e527) * 1.6f));
let _e532 = w_1[1u];
let _e535 = w_1[0u];
let _e539 = oDune;
let _e546 = (0.5f + (0.5f * sin((((_e532 * 0.72f) + (0.26f * _e535)) + ((_e403 * 1.1f) * (1f - (0.2f * _e539)))))));
let _e547 = oWild;
let _e555 = (*x_2);
param_76 = ((_e555 * vec2<f32>(0.13f, 0.07f)) + vec2<f32>(9f, 9f));
let _e558 = noise_f((&param_76));
let _e562 = oWild;
phi_4941_ = (_e517 + ((((_e547 * (1.1f + _e406)) * ((_e546 * _e546) * (0.55f + (0.45f * _e546)))) * (0.55f + (0.6f * _e558))) - (0.25f * _e562)));
}
let _e567 = phi_4941_;
let _e568 = oIce;
phi_4943_ = _e567;
if (_e568 > 0f) {
let _e570 = oIce;
phi_4943_ = (_e567 * (1f - (0.9f * _e570)));
}
let _e575 = phi_4943_;
phi_4942_ = _e575;
}
let _e577 = phi_4942_;
return _e577;
}
fn seHeap_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_77: vec2<f32>;
var param_78: f32;
var phi_4948_: f32;
var phi_4947_: f32;
var phi_4946_: i32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
phi_4948_ = 0.52f;
phi_4947_ = 0f;
phi_4946_ = 0i;
loop {
let _e364 = phi_4948_;
let _e366 = phi_4947_;
let _e368 = phi_4946_;
local_18 = _e366;
if (_e368 < 4i) {
let _e370 = (*p_6);
param_77 = _e370;
let _e371 = noise_f((&param_77));
param_78 = 0.4f;
let _e377 = rot_f((&param_78));
let _e378 = (*p_6);
(*p_6) = (((_e377 * _e378) * 2.1f) + vec2<f32>(5.3f, 5.3f));
local_19 = (_e364 * 0.46f);
local_20 = (_e366 + (_e364 * abs(((2f * _e371) - 1f))));
continue;
} else {
break;
}
continuing {
let _e389 = local_19;
phi_4948_ = _e389;
let _e392 = local_20;
phi_4947_ = _e392;
phi_4946_ = (_e368 + 1i);
}
}
let _e385 = local_18;
return (_e385 * 1.35f);
}
fn seGlowSky_f(rd_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var lv: array<f32, 5>;
var phi_4945_: vec3<f32>;
var phi_4944_: i32;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
let _e363 = (*rd_3)[0u];
let _e365 = (*rd_3)[2u];
let _e368 = (*rd_3)[1u];
let _e371 = given.uDrone;
let _e373 = given.uPad;
let _e375 = given.uTexture;
let _e377 = given.uPhrase;
let _e379 = given.uHits;
lv = array<f32, 5>(_e371, _e373, _e375, _e377, _e379);
phi_4945_ = vec3<f32>(0f, 0f, 0f);
phi_4944_ = 0i;
loop {
let _e382 = phi_4945_;
let _e384 = phi_4944_;
local_21 = _e382;
if (_e384 < 5i) {
let _e386 = f32(_e384);
let _e390 = given.uTime;
let _e397 = (atan2(_e363, _e365) - ((-0.62f + (0.31f * _e386)) + (0.06f * sin(((_e390 * 0.07f) + (_e386 * 2f))))));
let _e399 = lv[_e384];
let _e401 = (0.03f + (0.22f * _e399));
let _e403 = (-(_e397) * _e397);
let _e410 = -(max(_e368, 0f));
let _e424 = given.uKind[_e384];
let _e430 = lv[_e384];
local_22 = (_e382 + (((((_e424 * _e424) * 2.2f) + (_e424 * 0.1f)) * (((exp((_e403 * 420f)) + (0.8f * exp((_e403 * 6000f)))) * exp((_e410 / _e401))) + ((0.1f * exp((_e403 * 30f))) * exp((_e410 / (_e401 * 0.4f)))))) * (0.03f + (2.2f * _e430))));
continue;
} else {
break;
}
continuing {
let _e440 = local_22;
phi_4945_ = _e440;
phi_4944_ = (_e384 + 1i);
}
}
let _e437 = local_21;
return _e437;
}
fn seStars_f(p_7: ptr<function, vec2<f32>>, n_3: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var h_3: vec2<f32>;
var param_79: vec2<f32>;
let _e365 = (*p_7);
let _e366 = (*n_3);
let _e367 = (_e365 * _e366);
let _e371 = (*seed);
param_79 = (floor(_e367) + vec2(_e371));
let _e374 = hash22_f((&param_79));
h_3 = _e374;
let _e380 = h_3[0u];
let _e383 = given.uTime;
let _e385 = h_3[1u];
let _e389 = h_3[1u];
return (((pow(_e380, 14f) * (0.7f + (0.3f * sin(((_e383 * (0.8f + (2f * _e385))) + (_e389 * 40f)))))) * smoothstep(0.08f, 0f, length(((fract(_e367) - vec2<f32>(0.5f, 0.5f)) - ((_e374 - vec2<f32>(0.5f, 0.5f)) * 0.7f))))) * 3f);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e361 = (*k);
(*k) = clamp(_e361, 0f, 4f);
let _e363 = (*k);
let _e365 = i32(floor(_e363));
let _e368 = given.uKind[_e365];
let _e373 = given.uKind[min((_e365 + 1i), 4i)];
let _e374 = (*k);
return mix(_e368, _e373, vec3(fract(_e374)));
}
fn fbm_f(p_8: ptr<function, vec2<f32>>) -> f32 {
var param_80: vec2<f32>;
var param_81: f32;
var phi_4935_: f32;
var phi_4934_: f32;
var phi_4933_: i32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
phi_4935_ = 0.5f;
phi_4934_ = 0f;
phi_4933_ = 0i;
loop {
let _e364 = phi_4935_;
let _e366 = phi_4934_;
let _e368 = phi_4933_;
local_23 = _e366;
if (_e368 < 5i) {
let _e370 = (*p_8);
param_80 = _e370;
let _e371 = noise_f((&param_80));
param_81 = 0.5f;
let _e374 = rot_f((&param_81));
let _e375 = (*p_8);
(*p_8) = (((_e374 * _e375) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_24 = (_e364 * 0.5f);
local_25 = (_e366 + (_e364 * _e371));
continue;
} else {
break;
}
continuing {
let _e385 = local_24;
phi_4935_ = _e385;
let _e388 = local_25;
phi_4934_ = _e388;
phi_4933_ = (_e368 + 1i);
}
}
let _e382 = local_23;
return _e382;
}
fn seSky_f(rd_4: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var param_82: vec2<f32>;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: f32;
let _e371 = (*rd_4);
let _e372 = seMoon;
let _e373 = dot(_e371, _e372);
let _e376 = (*soft);
let _e379 = clamp(_e373, 0f, 1f);
let _e388 = (*rd_4)[1u];
let _e394 = (*rd_4);
let _e397 = (*rd_4)[2u];
let _e400 = (_e394.xy / vec2(max(_e397, 0.05f)));
let _e402 = (*rd_4)[0u];
let _e403 = (*rd_4)[2u];
let _e404 = atan2(_e402, _e403);
let _e407 = given.uTime;
let _e410 = (*rd_4)[1u];
param_82 = vec2<f32>(((_e404 * 3f) + (_e407 * 0.004f)), (_e410 * 13f));
let _e413 = fbm_f((&param_82));
let _e414 = (*rd_4)[1u];
let _e416 = (_e413 * smoothstep(0.26f, 0.02f, _e414));
let _e419 = (smoothstep(0.3f, 0.42f, _e416) * smoothstep(0.62f, 0.45f, _e416));
let _e420 = smoothstep(0.3f, 0.55f, _e416);
let _e443 = (*rd_4)[1u];
param_83 = 4f;
let _e448 = kindColour_f((&param_83));
let _e451 = given.uHits;
param_84 = _e400;
param_85 = 24f;
param_86 = 1f;
let _e460 = seStars_f((&param_84), (&param_85), (&param_86));
param_87 = 0.3f;
let _e461 = rot_f((&param_87));
param_88 = ((_e400 * _e461) + vec2<f32>(4f, 4f));
param_89 = 51f;
param_90 = 3f;
let _e464 = seStars_f((&param_88), (&param_89), (&param_90));
let _e470 = (*soft);
let _e473 = (*rd_4)[1u];
return ((((((vec3<f32>(0.9f, 0.95f, 1f) * ((((smoothstep(0.99955f, 0.9997f, _e373) * 2.5f) * (1f - _e376)) + (0.25f * pow(_e379, 900f))) + (0.006f * pow(_e379, 60f)))) + (vec3<f32>(0.002f, 0.004f, 0.009f) * pow((1f - clamp(_e388, 0f, 1f)), 8f))) * (1f - (0.9f * _e420))) + ((vec3<f32>(0.4f, 0.47f, 0.6f) * ((_e419 * 0.1f) + (_e420 * 0.004f))) * (0.08f + (2.5f * pow(_e379, 8f))))) + (((mix(vec3<f32>(0.75f, 0.8f, 1f), _e448, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e451) * (exp(-(pow(((_e404 - ((0.55f * sin(((_e407 * 0.19f) + 0.5f))) + 0.25f)) * 6.5f), 2f))) * exp((_e443 * -9f)))) * ((0.25f + (2.2f * _e420)) + (2f * _e419)))) + ((((vec3<f32>(0.8f, 0.88f, 1f) * (_e460 + (0.5f * _e464))) * (1f - _e420)) * (1f - _e470)) * smoothstep(0f, 0.1f, _e473)));
}
fn seSkyOf_f(rd_5: ptr<function, vec3<f32>>, soft_1: ptr<function, f32>) -> vec3<f32> {
var param_91: vec3<f32>;
var param_92: f32;
var param_93: vec3<f32>;
var lv_1: array<f32, 5>;
var v: vec2<f32>;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var phi_4949_: vec3<f32>;
var phi_4952_: vec3<f32>;
var phi_4950_: i32;
var phi_4959_: vec3<f32>;
var phi_4958_: vec3<f32>;
var phi_4954_: i32;
var phi_4983_: vec3<f32>;
var local_26: vec3<f32>;
var phi_4953_: vec3<f32>;
var phi_4960_: vec3<f32>;
var phi_1732_: bool;
var phi_4962_: vec3<f32>;
var phi_4968_: vec3<f32>;
var phi_4969_: vec3<f32>;
var phi_4963_: i32;
var phi_4967_: vec3<f32>;
var phi_2146_: bool;
var phi_4970_: vec3<f32>;
var phi_4964_: i32;
var phi_4971_: f32;
var phi_4972_: f32;
var phi_4973_: f32;
var phi_4965_: vec3<f32>;
var local_27: vec3<f32>;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
var local_30: vec3<f32>;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
let _e378 = (*rd_5);
let _e379 = seMoon;
let _e380 = dot(_e378, _e379);
let _e382 = (*rd_5)[0u];
let _e384 = (*rd_5)[2u];
let _e385 = atan2(_e382, _e384);
let _e387 = (*rd_5)[1u];
let _e388 = max(_e387, 0f);
let _e389 = oDay;
let _e390 = oDusk;
let _e391 = max(_e389, _e390);
let _e393 = given.uVar;
let _e394 = (_e393 < 0.5f);
if _e394 {
let _e395 = (*rd_5);
param_91 = _e395;
let _e396 = (*soft_1);
param_92 = _e396;
let _e397 = seSky_f((&param_91), (&param_92));
phi_4949_ = _e397;
} else {
let _e398 = (*rd_5);
param_93 = _e398;
let _e399 = seGlowSky_f((&param_93));
phi_4949_ = _e399;
}
let _e401 = phi_4949_;
let _e402 = seWorldly;
if !(_e402) {
return _e401;
}
if _e394 {
let _e404 = oDay;
let _e405 = oDusk;
let _e410 = oRain;
phi_4960_ = (_e401 * ((1f - (0.9f * max(_e404, (0.45f * _e405)))) * (1f - (0.9f * _e410))));
} else {
let _e415 = oDisc;
let _e416 = oLamps;
phi_4953_ = _e401;
if ((_e415 + _e416) > 0f) {
let _e420 = given.uDrone;
let _e422 = given.uPad;
let _e424 = given.uTexture;
let _e426 = given.uPhrase;
let _e428 = given.uHits;
lv_1 = array<f32, 5>(_e420, _e422, _e424, _e426, _e428);
phi_4952_ = vec3<f32>(0f, 0f, 0f);
phi_4950_ = 0i;
loop {
let _e431 = phi_4952_;
let _e433 = phi_4950_;
local_26 = _e431;
if (_e433 < 5i) {
let _e435 = f32(_e433);
let _e438 = given.uKind[_e433];
let _e442 = (((_e438 * _e438) * 2.2f) + (_e438 * 0.1f));
let _e443 = oDisc;
phi_4959_ = _e431;
if (_e443 > 0f) {
let _e449 = given.uTime;
let _e456 = (*rd_5)[1u];
let _e464 = lv_1[_e433];
let _e467 = vec2<f32>((((_e385 + 0.64f) - (0.32f * _e435)) - (0.05f * sin(((_e449 * 0.07f) + (_e435 * 2f))))), (((_e456 - 0.1f) - (0.06f * fract(((_e435 * 0.618f) + 0.2f)))) - (0.07f * _e464)));
v = _e467;
let _e468 = lv_1[_e433];
let _e470 = (0.03f + (0.055f * _e468));
let _e472 = (length(_e467) - _e470);
let _e473 = oDisc;
let _e475 = lv_1[_e433];
let _e481 = v[1u];
let _e489 = max(_e472, 0f);
phi_4959_ = (_e431 + (((_e442 * _e473) * (0.05f + (0.75f * _e475))) * ((smoothstep(0.006f, -0.006f, _e472) * (0.65f + (0.5f * clamp((0.5f - ((0.5f * _e481) / _e470)), 0f, 1f)))) + (0.35f * exp((_e489 * -22f))))));
}
let _e498 = phi_4959_;
let _e499 = oLamps;
phi_4983_ = _e498;
if (_e499 > 0f) {
phi_4958_ = _e498;
phi_4954_ = 0i;
loop {
let _e502 = phi_4958_;
let _e504 = phi_4954_;
local_29 = _e502;
if (_e504 < 2i) {
let _e506 = f32(_e504);
let _e508 = (3f + (2f * _e506));
let _e513 = (((_e385 * _e508) + (0.37f * _e435)) + (5f * _e506));
param_94 = ((floor(_e513) + (_e435 * 13f)) + (40f * _e506));
let _e519 = hash11_f((&param_94));
let _e521 = (fract(_e513) - 0.5f);
let _e525 = ((_e521 - (0.3f * (_e519 - 0.5f))) / _e508);
let _e530 = lv_1[_e433];
let _e532 = (0.02f + ((0.05f + ((0.5f * _e519) * _e519)) * _e530));
let _e533 = oLamps;
let _e535 = lv_1[_e433];
let _e540 = (-(_e525) * _e525);
local_28 = (_e502 + (((((_e442 * _e533) * (0.02f + (1.3f * _e535))) * (exp((_e540 * 60000f)) + (0.16f * exp((_e540 * 900f))))) * smoothstep(0.5f, 0.2f, abs(_e521))) * smoothstep((_e532 * 1.6f), (_e532 * 0.4f), _e388)));
continue;
} else {
break;
}
continuing {
let _e929 = local_28;
phi_4958_ = _e929;
phi_4954_ = (_e504 + 1i);
}
}
let _e933 = local_29;
phi_4983_ = _e933;
}
let _e558 = phi_4983_;
local_27 = _e558;
continue;
} else {
break;
}
continuing {
let _e924 = local_27;
phi_4952_ = _e924;
phi_4950_ = (_e433 + 1i);
}
}
let _e560 = oDisc;
let _e561 = oLamps;
let _e565 = local_26;
phi_4953_ = mix(_e401, _e565, vec3((_e560 + _e561)));
}
let _e568 = phi_4953_;
let _e569 = oDay;
phi_4960_ = (_e568 * (1f - (0.45f * _e569)));
}
let _e574 = phi_4960_;
let _e575 = (*rd_5);
param_95 = _e575;
let _e576 = seAir_f((&param_95));
let _e577 = (_e574 + _e576);
let _e578 = oDisc;
let _e579 = (_e578 > 0f);
phi_1732_ = _e579;
if _e579 {
phi_1732_ = _e394;
}
let _e581 = phi_1732_;
phi_4962_ = _e577;
if _e581 {
let _e582 = oDisc;
let _e583 = mix(0.9997f, 0.982f, _e582);
let _e587 = (*rd_5);
let _e589 = seMoon;
let _e595 = given.uKind[4i];
let _e597 = oDusk;
let _e598 = oDay;
param_96 = ((((_e587.xy - _e589.xy) * 14f) * 1.4f) + vec2<f32>(3f, 3f));
let _e607 = seFbm_f((&param_96));
let _e612 = ((mix(_e595, vec3<f32>(1f, 0.96f, 0.9f), vec3<f32>(0.4f, 0.4f, 0.4f)) * mix(vec3<f32>(0.558f, 0.589f, 0.62f), vec3<f32>(2.4f, 2.4f, 2.4f), vec3(max(_e597, _e598)))) * ((0.6f + (0.4f * _e391)) + ((0.75f * _e607) * (1f - _e391))));
let _e617 = given.uLevel;
let _e621 = oDisc;
let _e633 = oDisc;
phi_4962_ = (mix(_e577, (_e612 * ((0.55f + (0.45f * smoothstep(0f, 0.2f, _e388))) + (0.3f * _e617))), vec3(((smoothstep((_e583 - 0.0006f), (_e583 + 0.0006f), _e380) * min((_e621 * 3f), 1f)) * smoothstep(0.004f, 0.012f, _e388)))) + (((_e612 * 0.12f) * pow(clamp(_e380, 0f, 1f), 24f)) * _e633));
}
let _e637 = phi_4962_;
let _e638 = oCloud;
phi_4968_ = _e637;
if (_e638 > 0f) {
let _e642 = given.uTime;
let _e646 = vec2<f32>(((_e385 * 1.5f) + (_e642 * 0.006f)), (_e388 * 3.4f));
param_97 = _e646;
let _e647 = seHeap_f((&param_97));
param_98 = (_e646 + vec2<f32>(-0.05f, 0.11f));
let _e649 = seHeap_f((&param_98));
let _e658 = oCloud;
let _e660 = (*soft_1);
let _e669 = clamp(((0.45f + ((_e647 - _e649) * 3.2f)) + (0.5f * _e388)), 0f, 1f);
let _e670 = oDay;
let _e675 = given.uKind[1i];
let _e678 = given.uLevel;
let _e683 = oDay;
let _e692 = given.uKind[4i];
let _e707 = given.uHits;
phi_4968_ = mix(_e637, (mix(((_e576 * mix(0.4f, 0.72f, _e670)) + ((_e675 * _e675) * (0.02f + (0.06f * _e678)))), ((((_e576 + vec3((_e683 * 0.55f))) + (vec3<f32>(0.08f, 0.0896f, 0.1088f) * (1f - _e391))) + (((_e692 * _e692) * 0.35f) * _e391)) * (0.7f + (1.2f * pow(clamp(_e380, 0f, 1f), 6f)))), vec3((_e669 * _e669))) + ((((mix(vec3<f32>(0.75f, 0.8f, 1f), _e692, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e707) * 0.5f) * _e669) * exp(-(pow(((_e385 - 0.3f) * 2.5f), 2f))))), vec3(((smoothstep(0.5f, 0.56f, (((_e647 + 0.09f) - (0.34f * smoothstep(0.12f, 0.5f, _e388))) + (0.1f * smoothstep(0.1f, 0.02f, _e388)))) * _e658) * (1f - (0.55f * _e660)))));
}
let _e721 = phi_4968_;
let _e722 = oHills;
phi_4967_ = _e721;
if (_e722 > 0f) {
phi_4969_ = _e721;
phi_4963_ = 0i;
loop {
let _e725 = phi_4969_;
let _e727 = phi_4963_;
local_31 = _e725;
if (_e727 < 3i) {
let _e729 = f32(_e727);
let _e735 = (((_e385 * (2.4f + (1.3f * _e729))) + (_e729 * 17f)) + 4f);
param_99 = vec2<f32>(_e735, _e729);
let _e737 = noise_f((&param_99));
param_100 = vec2<f32>((_e735 * 2.3f), (_e729 + 5f));
let _e746 = noise_f((&param_100));
param_101 = vec2<f32>((_e735 * 6.1f), _e729);
let _e754 = noise_f((&param_101));
param_102 = vec2<f32>((_e735 * 15f), _e729);
let _e759 = noise_f((&param_102));
let _e769 = oHills;
let _e774 = (2f - _e729);
let _e781 = ((((_e769 * (0.5f - (0.11f * _e729))) * ((((0.5f * (1f - abs(((2f * _e737) - 1f)))) + (0.22f * abs(((2f * _e746) - 1f)))) + (0.1f * _e754)) + (0.05f * _e759))) * mix((0.25f + (0.75f * smoothstep(0.02f, 0.5f, abs((_e385 + (0.1f * (_e729 - 1f))))))), 1f, (_e774 * 0.125f))) * (0.75f + (0.1f * _e729)));
let _e784 = (*rd_5)[1u];
let _e789 = given.uKind[0i];
let _e806 = (*rd_5)[1u];
let _e812 = (*rd_5)[1u];
param_103 = vec2<f32>((_e735 * 9f), (_e812 * 60f));
let _e815 = noise_f((&param_103));
let _e828 = oHills;
local_30 = mix(_e725, mix((mix(((((_e789 * _e789) * 0.12f) * (0.15f + (1.6f * _e391))) + vec3<f32>(0.002f, 0.002f, 0.002f)), ((_e576 * 0.85f) + (vec3<f32>(0.03f, 0.04f, 0.06f) * (1f - _e391))), vec3((0.2f + (_e774 * 0.275f)))) + (((((_e576 * 0.35f) + vec3<f32>(0.05f, 0.06f, 0.09f)) * smoothstep(0.03f, 0f, (_e781 - _e806))) * 0.5f) * (0.4f + _e815))), ((_e576 * 0.9f) + vec3<f32>(0.012f, 0.012f, 0.012f)), vec3(((0.6f * exp((_e388 * -30f))) * (_e774 * 0.5f)))), vec3((smoothstep((_e781 + 0.0015f), (_e781 - 0.0015f), _e784) * min((_e828 * 2f), 1f))));
continue;
} else {
break;
}
continuing {
let _e942 = local_30;
phi_4969_ = _e942;
phi_4963_ = (_e727 + 1i);
}
}
let _e946 = local_31;
phi_4967_ = _e946;
}
let _e836 = phi_4967_;
let _e837 = oLamps;
let _e838 = (_e837 > 0f);
phi_2146_ = _e838;
if _e838 {
phi_2146_ = _e394;
}
let _e840 = phi_2146_;
phi_4965_ = _e836;
if _e840 {
phi_4970_ = _e836;
phi_4964_ = 0i;
loop {
let _e842 = phi_4970_;
let _e844 = phi_4964_;
local_33 = _e842;
if (_e844 < 2i) {
let _e846 = f32(_e844);
let _e848 = (34f + (27f * _e846));
let _e851 = ((_e385 * _e848) + (_e846 * 7.3f));
param_104 = (floor(_e851) + (3f * _e846));
let _e855 = hash11_f((&param_104));
let _e857 = fract((_e855 * 37.7f));
let _e859 = (fract(_e851) - 0.5f);
let _e864 = (*rd_5)[1u];
let _e870 = vec2<f32>(((_e859 - (0.24f * (_e855 - 0.5f))) / _e848), ((_e864 - 0.006f) - (((0.05f * _e857) * _e857) * _e857)));
let _e872 = i32((_e857 * 3.99f));
if (_e872 == 0i) {
let _e875 = given.uDrone;
phi_4973_ = _e875;
} else {
if (_e872 == 1i) {
let _e878 = given.uPad;
phi_4972_ = _e878;
} else {
if (_e872 == 2i) {
let _e881 = given.uTexture;
phi_4971_ = _e881;
} else {
let _e883 = given.uPhrase;
phi_4971_ = _e883;
}
let _e885 = phi_4971_;
phi_4972_ = _e885;
}
let _e887 = phi_4972_;
phi_4973_ = _e887;
}
let _e889 = phi_4973_;
let _e892 = given.uKind[_e872];
let _e893 = oLamps;
let _e905 = ((-(dot(_e870, _e870)) * _e848) * _e848);
local_32 = (_e842 + ((((((_e892 * _e892) + vec3<f32>(0.05f, 0.05f, 0.05f)) * (_e893 * step(0.3f, _e855))) * (0.35f + (2.6f * _e889))) * ((exp((_e905 * 110f)) * 3f) + (0.3f * exp((_e905 * 22f))))) * smoothstep(0.5f, 0.25f, abs(_e859))));
continue;
} else {
break;
}
continuing {
let _e950 = local_32;
phi_4970_ = _e950;
phi_4964_ = (_e844 + 1i);
}
}
let _e957 = local_33;
phi_4965_ = _e957;
}
let _e920 = phi_4965_;
return _e920;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var rd_6: vec3<f32>;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: f32;
var q_3: vec3<f32>;
var param_108: vec2<f32>;
var param_109: i32;
var param_110: vec2<f32>;
var param_111: i32;
var param_112: vec2<f32>;
var param_113: i32;
var param_114: vec2<f32>;
var param_115: i32;
var rf: vec3<f32>;
var param_116: vec3<f32>;
var param_117: f32;
var hh: vec2<f32>;
var param_118: vec2<f32>;
var r2_: vec3<f32>;
var under_1: vec2<f32>;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var pc: vec4<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: f32;
var under_2: vec2<f32>;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var pc_1: vec4<f32>;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: vec3<f32>;
var phi_5034_: f32;
var phi_5036_: f32;
var phi_5035_: i32;
var local_34: f32;
var phi_5038_: vec2<f32>;
var phi_5043_: vec3<f32>;
var phi_5041_: vec2<f32>;
var phi_5051_: vec3<f32>;
var phi_5050_: vec3<f32>;
var phi_5053_: vec3<f32>;
var phi_5052_: vec3<f32>;
var phi_5054_: vec3<f32>;
var local_35: f32;
let _e416 = given.uVar;
let _e419 = given.uOwn[0i];
oUp = max(_e419, 0f);
oDown = max(-(_e419), 0f);
let _e425 = given.uOwn[1i];
oDay = max(_e425, 0f);
oDusk = max(-(_e425), 0f);
let _e431 = given.uOwn[2i];
oWild = max(_e431, 0f);
oCalm = max(-(_e431), 0f);
let _e437 = given.uOwn[3i];
oDisc = max(_e437, 0f);
oLamps = max(-(_e437), 0f);
let _e443 = given.uOwn[4i];
oHills = max(_e443, 0f);
oIce = max(-(_e443), 0f);
let _e449 = given.uOwn[5i];
oDots = max(_e449, 0f);
oRules = max(-(_e449), 0f);
let _e455 = given.uOwn[6i];
oCloud = max(_e455, 0f);
oRain = max(-(_e455), 0f);
let _e461 = given.uOwn[7i];
oShoal = max(_e461, 0f);
oDune = max(-(_e461), 0f);
let _e465 = oUp;
let _e466 = oDown;
let _e468 = oDay;
let _e470 = oDusk;
let _e472 = oWild;
let _e474 = oCalm;
let _e476 = oDisc;
let _e478 = oLamps;
let _e480 = oHills;
let _e482 = oIce;
let _e484 = oDots;
let _e486 = oRules;
let _e488 = oCloud;
let _e490 = oRain;
let _e492 = oShoal;
let _e494 = oDune;
seWorldly = ((((((((((((((((_e465 + _e466) + _e468) + _e470) + _e472) + _e474) + _e476) + _e478) + _e480) + _e482) + _e484) + _e486) + _e488) + _e490) + _e492) + _e494) > 0f);
let _e498 = given.uTravel;
ro_1 = vec3<f32>(0f, 1.3f, (_e498 * 0.5f));
let _e502 = (*p_9)[0u];
let _e504 = (*p_9)[1u];
rd_6 = normalize(vec3<f32>(_e502, (_e504 - 0.12f), 1f));
let _e508 = seWorldly;
if _e508 {
let _e509 = oDisc;
if (_e509 > 0f) {
let _e511 = seMoon;
let _e512 = oDisc;
seMoon = normalize(mix(_e511, vec3<f32>(-0.12f, 0.13f, 1f), vec3(_e512)));
}
let _e516 = oLamps;
if (_e516 > 0f) {
let _e518 = seMoon;
let _e519 = oLamps;
seMoon = normalize(mix(_e518, vec3<f32>(-0.9f, 0.5f, 0.4f), vec3(_e519)));
}
let _e523 = oWild;
let _e525 = oUp;
let _e529 = oUp;
let _e532 = oDown;
let _e534 = oWild;
let _e539 = ro_1[1u];
ro_1[1u] = (_e539 + ((((1.1f * _e523) * (1f - (0.4f * _e525))) + (6.5f * _e529)) - ((0.35f * _e532) * (1f - _e534))));
let _e541 = oDown;
let _e543 = oUp;
param_105 = ((0.33f * _e541) - (0.72f * _e543));
let _e546 = rot_f((&param_105));
let _e547 = rd_6;
let _e549 = (_e546 * _e547.yz);
rd_6[1u] = _e549.x;
rd_6[2u] = _e549.y;
}
let _e555 = ro_1[0u];
let _e557 = given.uTime;
let _e563 = ro_1[2u];
let _e570 = given.uHits;
let _e572 = given.uCue;
seRing = vec3<f32>((_e555 + (2.5f * sin((_e557 * 0.21f)))), ((_e563 + 8f) + (2f * cos((_e557 * 0.17f)))), ((1f - max(_e570, (_e572 * 0.999f))) * mix(4f, 9f, step(_e570, _e572))));
let _e581 = given.uLow;
let _e583 = (1f + (0.6f * _e581));
let _e584 = seWorldly;
phi_5034_ = _e583;
if _e584 {
let _e585 = oCalm;
let _e586 = oIce;
let _e590 = oWild;
phi_5034_ = (mix(_e583, 0.25f, max(_e585, (0.85f * _e586))) + (1.7f * _e590));
}
let _e594 = phi_5034_;
let _e596 = rd_6[1u];
if (_e596 > 0f) {
let _e598 = rd_6;
param_106 = _e598;
param_107 = 0f;
let _e599 = seSkyOf_f((&param_106), (&param_107));
phi_5052_ = _e599;
} else {
let _e601 = ro_1[1u];
let _e603 = rd_6[1u];
phi_5036_ = max(((_e601 - _e594) / -(_e603)), 0.2f);
phi_5035_ = 0i;
loop {
let _e608 = phi_5036_;
let _e610 = phi_5035_;
local_34 = _e608;
if (_e610 < 30i) {
let _e612 = ro_1;
let _e613 = rd_6;
let _e615 = (_e612 + (_e613 * _e608));
q_3 = _e615;
let _e617 = q_3[1u];
param_108 = _e615.xz;
param_109 = 2i;
let _e619 = seHeight_f((&param_108), (&param_109));
let _e620 = (_e617 - _e619);
if ((_e620 < (0.003f * _e608)) || (_e608 > 90f)) {
break;
}
local_35 = (_e608 + ((_e620 * 0.85f) + (0.005f * _e608)));
continue;
} else {
break;
}
continuing {
let _e957 = local_35;
phi_5036_ = _e957;
phi_5035_ = (_e610 + 1i);
}
}
let _e631 = local_34;
let _e632 = min(_e631, 120f);
let _e633 = ro_1;
let _e634 = rd_6;
let _e636 = (_e633 + (_e634 * _e632));
let _e638 = (0.01f + (0.012f * _e632));
let _e639 = _e636.xz;
param_110 = _e639;
param_111 = 5i;
let _e640 = seHeight_f((&param_110), (&param_111));
param_112 = (_e639 + vec2<f32>(_e638, 0f));
param_113 = 5i;
let _e643 = seHeight_f((&param_112), (&param_113));
param_114 = (_e639 + vec2<f32>(0f, _e638));
param_115 = 5i;
let _e647 = seHeight_f((&param_114), (&param_115));
let _e655 = normalize(mix(normalize(vec3<f32>((_e640 - _e643), _e638, (_e640 - _e647))), vec3<f32>(0f, 1f, 0f), vec3(clamp((_e632 * 0.009090909f), 0f, 1f))));
let _e656 = rd_6;
rf = reflect(_e656, _e655);
let _e659 = rf[1u];
rf[1u] = abs(_e659);
let _e666 = (0.97f * pow((1f - clamp(dot(-(_e656), _e655), 0f, 1f)), 5f));
let _e667 = (0.03f + _e666);
if (_e416 < 0.5f) {
let _e669 = rf;
param_116 = _e669;
param_117 = 1f;
let _e670 = seSkyOf_f((&param_116), (&param_117));
let _e673 = rf;
let _e674 = seMoon;
let _e676 = clamp(dot(_e673, _e674), 0f, 1f);
let _e684 = given.uHigh;
let _e693 = (_e639 * (64f / exp2(floor(log2(max(_e632, 1f))))));
param_118 = floor(_e693);
let _e695 = hash22_f((&param_118));
hh = _e695;
let _e697 = hh[0u];
let _e700 = hh[1u];
let _e708 = rd_6;
r2_ = reflect(_e708, normalize((_e655 + (vec3<f32>((_e697 - 0.5f), 0f, (_e700 - 0.5f)) * (0.3f + (0.5f * _e684))))));
let _e711 = r2_[1u];
r2_[1u] = abs(_e711);
let _e713 = r2_;
let _e714 = seMoon;
let _e725 = hh[0u];
let _e727 = hh[1u];
let _e739 = hh[0u];
let _e743 = hh[1u];
let _e754 = ro_1[0u];
let _e755 = ro_1[2u];
let _e757 = ((_e639 + (_e655.xz * 1.2f)) - vec2<f32>(_e754, _e755));
under_1 = _e757;
let _e759 = under_1[0u];
let _e761 = under_1[1u];
let _e767 = under_1[1u];
let _e771 = vec2<f32>((((_e759 / (2.4f + (0.52f * _e761))) * 0.5f) + 0.5f), (1f - ((_e767 - 2f) * 0.033333335f)));
let _e772 = oUp;
phi_5038_ = _e771;
if (_e772 > 0f) {
param_119 = _e757;
param_120 = _e771;
let _e774 = seWhere_f((&param_119), (&param_120));
phi_5038_ = _e774;
}
let _e776 = phi_5038_;
param_121 = _e776;
let _e777 = piece_f((&param_121));
pc = _e777;
let _e778 = seWorldly;
if _e778 {
param_122 = _e776;
let _e779 = seFade_f((&param_122));
let _e780 = pc;
pc = (_e780 * _e779);
}
let _e782 = pc;
let _e785 = pc[3u];
let _e788 = (_e782.xyz / vec3(max(_e785, 0.02f)));
let _e789 = (0.97f - _e666);
let _e790 = rd_6;
param_123 = ((_e639 * 0.7f) + vec2<f32>(0f, (_e557 * 0.05f)));
let _e801 = noise_f((&param_123));
let _e806 = pc[3u];
let _e808 = pc[3u];
phi_5043_ = ((((((_e670 * _e667) * 1.3f) + ((vec3<f32>(0.85f, 0.92f, 1f) * ((0.5f * pow(_e676, 400f)) + (0.03f * pow(_e676, 20f)))) * (0.6f + _e684))) + ((((vec3<f32>(1f, 0.98f, 0.95f) * pow(clamp(dot(_e713, _e714), 0f, 1f), 60f)) * (smoothstep(0.32f, 0.05f, length(((fract(_e693) - vec2<f32>(0.5f, 0.5f)) - ((_e695.yx - vec2<f32>(0.5f, 0.5f)) * 0.55f)))) * step(0.45f, fract(((_e725 * 7.3f) + (_e727 * 3.1f)))))) * (2f + (4f * _e684))) * (0.5f + (0.5f * sin(((_e557 * (1f + (2f * _e739))) + (_e743 * 50f))))))) + (((((((_e788 * _e788) * 2f) * _e806) * (0.1f + (1.6f * _e808))) * (_e789 * clamp((0.25f + (2.2f * dot(_e655, -(_e790)))), 0f, 1f))) * (0.35f + (0.65f * _e801))) * (0.25f + (1.6f * _e640)))) + ((vec3<f32>(0.002f, 0.007f, 0.012f) * (0.3f + (2f * _e640))) * _e789));
} else {
let _e823 = rf;
param_124 = _e823;
param_125 = 1f;
let _e824 = seSkyOf_f((&param_124), (&param_125));
let _e827 = rd_6;
let _e835 = given.uLevel;
phi_5043_ = ((_e824 * mix(0.8f, 1f, _e667)) + ((vec3<f32>(0.021f, 0.02275f, 0.028f) * pow((1f - clamp(dot(-(_e827), _e655), 0f, 1f)), 3f)) * (0.4f + (0.6f * _e835))));
}
let _e841 = phi_5043_;
let _e842 = seWorldly;
phi_5050_ = _e841;
if _e842 {
let _e846 = ro_1[0u];
let _e847 = ro_1[2u];
let _e849 = ((_e639 + (_e655.xz * 1.2f)) - vec2<f32>(_e846, _e847));
under_2 = _e849;
let _e851 = under_2[0u];
let _e853 = under_2[1u];
let _e859 = under_2[1u];
let _e863 = vec2<f32>((((_e851 / (2.4f + (0.52f * _e853))) * 0.5f) + 0.5f), (1f - ((_e859 - 2f) * 0.033333335f)));
let _e864 = oUp;
phi_5041_ = _e863;
if (_e864 > 0f) {
param_126 = _e849;
param_127 = _e863;
let _e866 = seWhere_f((&param_126), (&param_127));
phi_5041_ = _e866;
}
let _e868 = phi_5041_;
param_128 = _e868;
let _e869 = piece_f((&param_128));
param_129 = _e868;
let _e870 = seFade_f((&param_129));
let _e871 = (_e869 * _e870);
pc_1 = _e871;
let _e874 = pc_1[3u];
let _e878 = pc_1[3u];
let _e879 = pc_1[3u];
param_130 = _e841;
param_131 = _e636;
let _e882 = ro_1;
param_132 = _e882;
let _e883 = rd_6;
param_133 = _e883;
param_134 = _e655;
param_135 = _e632;
param_136 = _e640;
param_137 = _e667;
param_138 = (_e871.xyz / vec3(max(_e874, 0.02f)));
param_139 = (_e878 * (0.1f + _e879));
let _e884 = seSkin_f((&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139));
let _e885 = oDots;
let _e886 = oRules;
phi_5051_ = _e884;
if ((_e885 + _e886) > 0f) {
param_140 = _e884;
param_141 = _e636;
param_142 = _e632;
param_143 = _e640;
let _e889 = rd_6;
param_144 = _e889;
let _e890 = seDrawn_f((&param_140), (&param_141), (&param_142), (&param_143), (&param_144));
phi_5051_ = _e890;
}
let _e892 = phi_5051_;
phi_5050_ = _e892;
}
let _e894 = phi_5050_;
let _e900 = rd_6[0u];
let _e902 = rd_6[2u];
param_145 = vec3<f32>(_e900, 0.004f, _e902);
param_146 = 1f;
let _e904 = seSkyOf_f((&param_145), (&param_146));
let _e907 = mix((_e894 * exp((_e632 * -0.004f))), _e904, vec3(smoothstep(50f, 110f, _e632)));
let _e908 = seWorldly;
phi_5053_ = _e907;
if _e908 {
let _e912 = oDay;
let _e913 = oDusk;
let _e916 = oDots;
let _e917 = oRules;
let _e922 = oUp;
phi_5053_ = mix(_e907, _e904, vec3(((((1f - exp((_e632 * -0.012f))) * max(_e912, _e913)) * (1f - (0.7f * max(_e916, _e917)))) * (1f - (0.6f * _e922)))));
}
let _e929 = phi_5053_;
phi_5052_ = _e929;
}
let _e931 = phi_5052_;
let _e932 = oRain;
phi_5054_ = _e931;
if (_e932 > 0f) {
let _e934 = oRain;
let _e935 = (*p_9);
param_147 = _e935;
let _e936 = seStreaks_f((&param_147));
let _e938 = oDay;
let _e941 = oDusk;
let _e945 = given.uLevel;
phi_5054_ = (_e931 + vec3(((_e934 * _e936) * (((0.03f + (0.25f * _e938)) + (0.12f * _e941)) + (0.05f * _e945)))));
}
let _e952 = phi_5054_;
param_148 = _e952;
let _e953 = screenOf_f((&param_148));
return _e953;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_149: f32;
var phi_5055_: f32;
let _e364 = given.uStand[0u];
param_149 = _e364;
let _e365 = rot_f((&param_149));
let _e366 = (*p_10);
(*p_10) = (_e365 * _e366);
let _e370 = given.uBend[0u];
if (_e370 > 1.5f) {
let _e372 = (6.2831855f / _e370);
let _e373 = (*p_10);
let _e374 = length(_e373);
if (_e374 > 0.00001f) {
let _e377 = (*p_10)[1u];
let _e379 = (*p_10)[0u];
phi_5055_ = atan2(_e377, _e379);
} else {
phi_5055_ = 0f;
}
let _e382 = phi_5055_;
let _e389 = abs(((_e382 - (floor((_e382 / _e372)) * _e372)) - (3.1415927f / _e370)));
(*p_10) = (vec2<f32>(cos(_e389), sin(_e389)) * _e374);
}
let _e396 = given.uBend[1u];
let _e398 = (*p_10);
let _e399 = (*p_10);
let _e404 = (*p_10);
(*p_10) = (_e404 * max(0.2f, (1f + ((0.55f * _e396) * dot(_e398, _e399)))));
let _e408 = given.uBend[2u];
let _e411 = (*p_10)[1u];
let _e414 = given.uTime;
let _e418 = (*p_10)[1u];
let _e426 = (*p_10)[0u];
let _e431 = (*p_10)[0u];
let _e440 = (*p_10);
(*p_10) = (_e440 + (vec2<f32>((sin(((_e411 * 9f) + (_e414 * 0.53f))) + (0.6f * sin(((_e418 * 21f) - (_e414 * 0.71f))))), (sin(((_e426 * 8f) - (_e414 * 0.47f))) + (0.6f * sin(((_e431 * 19f) + (_e414 * 0.67f)))))) * (0.02f * _e408)));
let _e442 = (*p_10);
let _e445 = given.uStand[3u];
let _e449 = given.uStand;
return ((_e442 / vec2(_e445)) + _e449.yz);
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
var phi_4931_: vec2<f32>;
var phi_4932_: vec3<f32>;
seMoon = vec3<f32>(-0.2357f, 0.2828f, 0.9299f);
let _e369 = gl_FragCoord_1[0u];
let _e372 = given.uRes[1u];
let _e374 = gl_FragCoord_1[1u];
let _e376 = gl_FragCoord_1;
let _e381 = vec4<f32>(_e369, (_e372 - _e374), _e376.z, _e376.w).xy;
let _e383 = given.uRes;
let _e387 = ((_e381 - (_e383 * 0.5f)) / vec2(_e372));
let _e389 = given.uSize;
let _e392 = (_e387 / vec2((0.5f + _e389)));
let _e394 = given.uWorld;
let _e395 = (_e394 > 0.5f);
phi_4931_ = _e392;
if _e395 {
param_150 = _e392;
let _e396 = worldStand_f((&param_150));
phi_4931_ = _e396;
}
let _e398 = phi_4931_;
param_151 = _e398;
let _e399 = render_f((&param_151));
let _e400 = max(_e399, vec3<f32>(0f, 0f, 0f));
phi_4932_ = _e400;
if _e395 {
param_152 = _e400;
param_153 = _e387;
let _e401 = worldColour_f((&param_152), (&param_153));
phi_4932_ = _e401;
}
let _e403 = phi_4932_;
param_154 = _e403;
let _e405 = given.uHue;
param_155 = _e405;
let _e406 = hueShift_f((&param_154), (&param_155));
param_156 = _e406;
let _e407 = grade_f((&param_156));
let _e409 = given.uTime;
param_157 = (_e381 + vec2((fract(_e409) * 91.7f)));
let _e414 = hash21_f((&param_157));
let _e419 = clamp((_e407 + vec3(((_e414 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e419.x, _e419.y, _e419.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
