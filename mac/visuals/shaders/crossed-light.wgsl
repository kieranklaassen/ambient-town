const table_0: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.26f, -0.13f, 0.5f, 0.92f), vec4<f32>(0.5f, 0f, -1.16f, 0.6f), vec4<f32>(-0.52f, 0.27f, -0.4f, 0.5f), vec4<f32>(0.24f, -0.42f, 0.02f, 0.34f), vec4<f32>(0.05f, 0.4f, 2.75f, 0.17f), vec4<f32>(0.8f, -0.4f, 0.5f, 0.2f), vec4<f32>(1.1f, 0.26f, 0.8f, 0.4f), vec4<f32>(-1.12f, -0.2f, 1.1f, 0.4f));
const table_1: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(0.5f, 0.056f, 0f, 0f), vec4<f32>(0.46f, 0.034f, 0f, 1f), vec4<f32>(0.4f, 0.024f, 0.001f, 3f), vec4<f32>(0.42f, 0.02f, 0f, 2f), vec4<f32>(0.5f, 0.018f, 0.001f, 4f), vec4<f32>(0.56f, 0.018f, 0.001f, 2f), vec4<f32>(0.5f, 0.02f, 0.003f, 3f), vec4<f32>(0.5f, 0.02f, 0.003f, 1f));
const table_2: array<vec4<f32>, 15> = array<vec4<f32>, 15>(vec4<f32>(-0.34f, -0.1f, 0.6f, 0f), vec4<f32>(0.37f, 0.2f, 0.43f, 1f), vec4<f32>(0.3f, -0.36f, 0.34f, 2f), vec4<f32>(-0.78f, 0.36f, 0.42f, 3f), vec4<f32>(-0.13f, 0.5f, 0.3f, 4f), vec4<f32>(0.8f, -0.14f, 0.4f, 0f), vec4<f32>(0.05f, -0.24f, 0.2f, 3f), vec4<f32>(0.58f, -0.47f, 0.24f, 1f), vec4<f32>(-0.88f, -0.36f, 0.36f, 2f), vec4<f32>(0.86f, 0.47f, 0.36f, 3f), vec4<f32>(0.13f, 0.47f, 0.17f, 2f), vec4<f32>(-0.07f, -0.56f, 0.24f, 1f), vec4<f32>(1.2f, 0.16f, 0.36f, 4f), vec4<f32>(-1.22f, 0.05f, 0.4f, 1f), vec4<f32>(1.18f, -0.46f, 0.4f, 2f));
const table_3: array<vec2<f32>, 4> = array<vec2<f32>, 4>(vec2<f32>(0.16f, 0.14f), vec2<f32>(-0.5f, 0.24f), vec2<f32>(0.56f, -0.16f), vec2<f32>(-0.2f, -0.34f));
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
var<private> clWorld: f32;
var<private> clPx: f32;
var<private> clAng: f32;
var<private> clFat: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e379 = (*p);
(*p) = fract((_e379 * vec2<f32>(105.354f, 406.228f)));
let _e382 = (*p);
let _e383 = (*p);
let _e386 = (*p);
(*p) = (_e386 + vec2(dot(_e382, (_e383 + vec2<f32>(47.04f, 47.04f)))));
let _e390 = (*p)[0u];
let _e392 = (*p)[1u];
return fract((_e390 * _e392));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e379 = (*c);
let _e387 = (*c)[2u];
let _e391 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e379.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e391)) * _e387);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e381 = (*c_1);
let _e386 = (*c_1);
let _e392 = (*c_1)[2u];
let _e394 = (*c_1)[1u];
let _e397 = mix(vec4<f32>(_e381.z, _e381.y, -1f, 0.6666667f), vec4<f32>(_e386.y, _e386.z, 0f, -0.33333334f), vec4(step(_e392, _e394)));
q = _e397;
let _e400 = (*c_1)[0u];
let _e405 = (*c_1)[0u];
let _e410 = q[0u];
let _e411 = (*c_1)[0u];
r = mix(vec4<f32>(_e397.x, _e397.y, _e397.w, _e400), vec4<f32>(_e405, _e397.y, _e397.z, _e397.x), vec4(step(_e410, _e411)));
let _e416 = r[0u];
let _e418 = r[3u];
let _e420 = r[1u];
let _e422 = (_e416 - min(_e418, _e420));
let _e424 = r[2u];
let _e425 = r[3u];
let _e426 = r[1u];
let _e433 = r[0u];
let _e436 = r[0u];
return vec3<f32>(abs((_e424 + ((_e425 - _e426) / ((6f * _e422) + 0.000001f)))), (_e422 / (_e433 + 0.000001f)), _e436);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4291_: bool;
let _e383 = given.uCalm;
let _e384 = (_e383 <= 0f);
phi_4291_ = _e384;
if _e384 {
let _e386 = given.uPull;
phi_4291_ = (_e386 <= 0f);
}
let _e389 = phi_4291_;
if _e389 {
let _e390 = (*c_2);
return _e390;
}
let _e391 = (*c_2);
param = _e391;
let _e392 = gradeToHsv_f((&param));
h = _e392;
let _e394 = given.uArcMid;
let _e396 = given.uArcWide;
let _e398 = h[0u];
let _e406 = h[1u];
let _e409 = h[2u];
param_1 = vec3<f32>(fract((_e394 + (_e396 * sin((6.2831855f * (_e398 - 0.32f)))))), (_e406 * 0.9f), _e409);
let _e411 = gradeToRgb_f((&param_1));
let _e412 = (*c_2);
let _e414 = given.uPull;
(*c_2) = mix(_e412, _e411, vec3(_e414));
let _e417 = (*c_2);
let _e419 = (*c_2);
(*c_2) = mix(_e419, vec3(dot(_e417, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e383));
let _e423 = min(_e383, 0.5f);
let _e424 = (*c_2);
return ((_e424 * (1f - (0.2f * _e423))) + vec3((0.024f * _e423)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e380 = (*turn);
let _e381 = (_e380 * 6.2831855f);
let _e382 = cos(_e381);
let _e383 = (*c_3);
let _e385 = (*c_3);
let _e390 = (*c_3);
return (((_e383 * _e382) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e385) * sin(_e381))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e390)) * (1f - _e382)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e379 = (*c_4);
return dot(_e379, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4828_: f32;
var phi_4829_: vec3<f32>;
var phi_4830_: f32;
let _e383 = (*c_5);
let _e387 = given.uTouch[0u];
(*c_5) = (min(_e383, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e387)));
let _e391 = (*c_5);
let _e394 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e391, vec3((1f + (select(1.1f, 0.7f, (_e394 < 0f)) * _e394)))), vec3<f32>(0f, 0f, 0f));
let _e402 = (*c_5);
param_2 = _e402;
let _e403 = worldLight_f((&param_2));
let _e406 = given.uTouch[3u];
phi_4828_ = _e403;
if (_e406 > 0f) {
let _e408 = (*c_5);
(*c_5) = max((_e408 + vec3((_e406 * (1f - (2f * min(_e403, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e416 = (*c_5);
param_3 = _e416;
let _e417 = worldLight_f((&param_3));
phi_4828_ = _e417;
}
let _e419 = phi_4828_;
let _e421 = given.uToned;
if (_e421 > 0f) {
let _e423 = clamp(_e419, 0f, 1f);
if (_e423 < 0.5f) {
let _e427 = given.uTones[0i];
let _e430 = given.uTones[1i];
phi_4829_ = mix(_e427, _e430, vec3(smoothstep(0f, 0.5f, _e423)));
} else {
let _e436 = given.uTones[1i];
let _e439 = given.uTones[2i];
phi_4829_ = mix(_e436, _e439, vec3(smoothstep(0.5f, 1f, _e423)));
}
let _e444 = phi_4829_;
let _e445 = (*c_5);
(*c_5) = mix(_e445, _e444, vec3(_e421));
}
let _e448 = (*c_5);
param_4 = _e448;
let _e449 = worldLight_f((&param_4));
let _e451 = (*c_5);
let _e454 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e449), _e451, vec3((1f + (select(1.2f, 1f, (_e454 < 0f)) * _e454)))), vec3<f32>(0f, 0f, 0f));
let _e464 = given.uMist[3u];
if (_e464 > 0f) {
let _e467 = (*p_1)[1u];
let _e469 = clamp((0.5f + _e467), 0f, 1f);
let _e471 = given.uMistFrom;
if (_e471 < 0f) {
phi_4830_ = mix(1f, (1f - _e469), -(_e471));
} else {
phi_4830_ = mix(1f, _e469, _e471);
}
let _e478 = phi_4830_;
let _e479 = (*c_5);
let _e481 = given.uMist;
(*c_5) = mix(_e479, _e481.xyz, vec3(clamp((_e464 * mix(1f, (1.4f * _e478), abs(_e471))), 0f, 1f)));
}
let _e490 = (*c_5);
let _e492 = given.uEdge;
let _e493 = (*p_1);
return (_e490 * (1f - (_e492 * smoothstep(0.3f, 1.05f, length((_e493 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e379 = (*light);
(*light) = max(_e379, vec3<f32>(0f, 0f, 0f));
let _e381 = (*light);
let _e382 = (*light);
let _e386 = (*light);
(*light) = ((_e381 * (vec3<f32>(1f, 1f, 1f) + (_e382 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e386));
let _e389 = (*light);
return pow(_e389, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e379 = (*a);
let _e380 = cos(_e379);
let _e381 = (*a);
let _e382 = sin(_e381);
return mat2x2<f32>(vec2<f32>(_e380, -(_e382)), vec2<f32>(_e382, _e380));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e384 = (*p_2);
let _e385 = floor(_e384);
let _e386 = (*p_2);
let _e387 = fract(_e386);
f = ((_e387 * _e387) * (vec2<f32>(3f, 3f) - (_e387 * 2f)));
param_5 = _e385;
let _e392 = hash21_f((&param_5));
param_6 = (_e385 + vec2<f32>(1f, 0f));
let _e394 = hash21_f((&param_6));
let _e396 = f[0u];
param_7 = (_e385 + vec2<f32>(0f, 1f));
let _e399 = hash21_f((&param_7));
param_8 = (_e385 + vec2<f32>(1f, 1f));
let _e401 = hash21_f((&param_8));
let _e402 = f[0u];
let _e405 = f[1u];
return mix(mix(_e392, _e394, _e396), mix(_e399, _e401, _e402), _e405);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_4465_: f32;
var phi_4464_: f32;
var phi_4463_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4465_ = 0.5f;
phi_4464_ = 0f;
phi_4463_ = 0i;
loop {
let _e382 = phi_4465_;
let _e384 = phi_4464_;
let _e386 = phi_4463_;
local = _e384;
if (_e386 < 5i) {
let _e388 = (*p_3);
param_9 = _e388;
let _e389 = noise_f((&param_9));
param_10 = 0.5f;
let _e392 = rot_f((&param_10));
let _e393 = (*p_3);
(*p_3) = (((_e392 * _e393) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e382 * 0.5f);
local_2 = (_e384 + (_e382 * _e389));
continue;
} else {
break;
}
continuing {
let _e403 = local_1;
phi_4465_ = _e403;
let _e406 = local_2;
phi_4464_ = _e406;
phi_4463_ = (_e386 + 1i);
}
}
let _e400 = local;
return _e400;
}
fn clGround_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var phi_4466_: vec3<f32>;
var phi_4467_: vec3<f32>;
let _e383 = given.uOwn[2i];
phi_4466_ = vec3<f32>(0.0012f, 0.0017f, 0.0027f);
if (_e383 > 0f) {
let _e385 = (*p_4);
let _e386 = (*p_4);
let _e391 = (*p_4);
param_11 = (_e391 * 140f);
let _e393 = noise_f((&param_11));
phi_4466_ = mix(vec3<f32>(0.0012f, 0.0017f, 0.0027f), ((vec3<f32>(1f, 0.97f, 0.9f) * (0.8f - (0.25f * dot(_e385, _e386)))) * (0.96f + (0.06f * _e393))), vec3(_e383));
}
let _e400 = phi_4466_;
phi_4467_ = _e400;
if (_e383 < 0f) {
let _e402 = (*p_4);
let _e403 = (_e402 - vec2<f32>(0.18f, 0.12f));
let _e404 = dot(_e403, _e403);
let _e408 = (*p_4);
let _e411 = given.uTime;
param_12 = ((_e408 * 1.6f) + vec2((_e411 * 0.01f)));
let _e415 = fbm_f((&param_12));
let _e418 = given.uKind[1i];
let _e425 = given.uLevel;
let _e431 = given.uKind[0i];
phi_4467_ = mix(_e400, (((((_e418 * _e418) * exp((_e404 * -2.2f))) * (0.24f + (0.14f * _e415))) * (0.8f + (0.4f * _e425))) + ((_e431 * _e431) * (0.05f + (0.08f * _e415)))), vec3(-(_e383)));
}
let _e441 = phi_4467_;
return _e441;
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e381 = (*p_5);
param_13 = _e381;
let _e382 = hash21_f((&param_13));
let _e383 = (*p_5);
param_14 = ((_e383 + vec2(_e382)) + vec2<f32>(17.3f, 17.3f));
let _e387 = hash21_f((&param_14));
return vec2<f32>(_e382, _e387);
}
fn clBright_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e379 = (*c_6);
return dot(_e379, vec3<f32>(0.3f, 0.6f, 0.1f));
}
fn clStuff_f(c_7: ptr<function, vec3<f32>>, kind: ptr<function, vec3<f32>>, ax: ptr<function, vec2<f32>>, tex: ptr<function, f32>, dome: ptr<function, f32>, swell: ptr<function, f32>) -> vec3<f32> {
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var phi_4468_: f32;
var phi_4469_: f32;
let _e387 = (*c_7);
param_15 = _e387;
let _e388 = clBright_f((&param_15));
let _e389 = (_e388 * 1.9f);
let _e390 = (*kind);
let _e392 = (*kind)[0u];
let _e394 = (*kind)[1u];
let _e397 = (*kind)[2u];
let _e401 = (_e390 / vec3((max(max(_e392, _e394), _e397) + 0.001f)));
let _e402 = (*c_7);
let _e403 = (*c_7);
param_16 = _e403;
let _e404 = clBright_f((&param_16));
let _e406 = (*swell);
let _e413 = (*c_7);
let _e416 = clWorld;
(*c_7) = mix(_e402, (((mix(vec3<f32>(1f, 1f, 1f), (_e401 * _e401), vec3((0.5f + (0.3f * _e406)))) * _e404) * 1.15f) + (_e413 * 0.15f)), vec3((0.9f * _e416)));
let _e422 = given.uOwn[3i];
phi_4468_ = _e389;
if (_e422 > 0f) {
let _e424 = (*ax);
let _e425 = dot(_e424, vec2<f32>(-0.6f, 0.8f));
let _e429 = sqrt(max((1f - (_e425 * _e425)), 0f));
let _e431 = (*kind);
let _e432 = (*kind);
let _e434 = (*swell);
let _e438 = (*tex);
let _e444 = (*dome);
let _e448 = (*kind);
let _e451 = (*tex);
let _e453 = (*tex);
let _e455 = (*swell);
let _e459 = ((((_e431 * _e432) * (0.05f + (((0.3f + (0.5f * _e434)) * _e429) * (0.25f + (1.1f * _e438))))) * (0.65f + (0.8f * _e444))) + ((((mix(_e448, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f)) * pow(_e429, 14f)) * _e451) * _e453) * (0.35f + (0.5f * _e455))));
let _e460 = (*c_7);
(*c_7) = mix(_e460, _e459, vec3(_e422));
param_17 = _e459;
let _e463 = clBright_f((&param_17));
phi_4468_ = mix(_e389, (_e463 * 1.6f), _e422);
}
let _e467 = phi_4468_;
phi_4469_ = _e467;
if (_e422 < 0f) {
let _e469 = clPx;
let _e472 = clPx;
let _e475 = (*tex);
let _e481 = smoothstep((-0.07f - (8f * _e469)), (0.07f + (8f * _e472)), ((_e475 - 0.92f) + (0.72f * clamp((_e467 * 0.8f), 0f, 1f))));
let _e482 = (*c_7);
let _e485 = (*swell);
let _e489 = -(_e422);
(*c_7) = mix(_e482, ((mix(_e401, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e481) * (0.35f + (0.35f * _e485))), vec3(_e489));
phi_4469_ = mix(_e467, (_e481 * 0.8f), _e489);
}
let _e495 = phi_4469_;
let _e498 = given.uOwn[2i];
if (_e498 > 0f) {
let _e500 = (*kind);
let _e501 = (*swell);
let _e507 = (*kind);
let _e508 = (*kind);
let _e511 = (*c_7);
(*c_7) = mix(_e511, mix(((_e507 * _e508) * 0.3f), (mix(vec3<f32>(0.9f, 0.87f, 0.8f), _e500, vec3((0.35f + (0.35f * _e501)))) * 0.85f), vec3(clamp((_e495 * 0.95f), 0f, 1f))), vec3(_e498));
}
let _e518 = (*c_7);
return _e518;
}
fn clHue_f(ret: ptr<function, f32>) -> vec3<f32> {
let _e379 = (*ret);
let _e383 = sin((vec3((3.1415927f * _e379)) * vec3<f32>(0.0015625f, 0.0018348624f, 0.0021978023f)));
let _e384 = (_e383 * _e383);
return max(mix(vec3(dot(_e384, vec3<f32>(0.3f, 0.6f, 0.1f))), _e384, vec3<f32>(1.35f, 1.35f, 1.35f)), vec3<f32>(0f, 0f, 0f));
}
fn clCap_f(ret_1: ptr<function, f32>) -> f32 {
let _e379 = (*ret_1);
let _e380 = max(_e379, 0f);
return (430f * (1f - exp((_e380 * -0.003030303f))));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e379 = (*x);
let _e381 = (clamp(_e379, 0f, 1f) * 15f);
let _e383 = i32(floor(_e381));
let _e386 = given.uBands[_e383];
let _e391 = given.uBands[min((_e383 + 1i), 15i)];
return mix(_e386, _e391, fract(_e381));
}
fn clKind_f(k: ptr<function, i32>) -> f32 {
var phi_4470_: f32;
var phi_4471_: f32;
var phi_4472_: f32;
var phi_4473_: f32;
let _e379 = (*k);
if (_e379 == 0i) {
let _e382 = given.uDrone;
phi_4473_ = _e382;
} else {
let _e383 = (*k);
if (_e383 == 1i) {
let _e386 = given.uPad;
phi_4472_ = _e386;
} else {
let _e387 = (*k);
if (_e387 == 2i) {
let _e390 = given.uTexture;
phi_4471_ = _e390;
} else {
let _e391 = (*k);
if (_e391 == 3i) {
let _e394 = given.uPhrase;
phi_4470_ = _e394;
} else {
let _e396 = given.uHits;
phi_4470_ = (_e396 * 0.6f);
}
let _e399 = phi_4470_;
phi_4471_ = _e399;
}
let _e401 = phi_4471_;
phi_4472_ = _e401;
}
let _e403 = phi_4472_;
phi_4473_ = _e403;
}
let _e405 = phi_4473_;
return _e405;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_361_: bool;
var phi_368_: bool;
var phi_375_: bool;
let _e380 = (*uv)[0u];
let _e381 = (_e380 < 0f);
phi_361_ = _e381;
if !(_e381) {
let _e383 = (*uv)[0u];
phi_361_ = (_e383 > 1f);
}
let _e386 = phi_361_;
phi_368_ = _e386;
if !(_e386) {
let _e389 = (*uv)[1u];
phi_368_ = (_e389 < 0f);
}
let _e392 = phi_368_;
phi_375_ = _e392;
if !(_e392) {
let _e395 = (*uv)[1u];
phi_375_ = (_e395 > 1f);
}
let _e398 = phi_375_;
if _e398 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e399 = (*uv);
let _e400 = textureSample(uMapT, uMapS, _e399);
return _e400;
}
fn clNeedles_f(p_6: ptr<function, vec2<f32>>, P: ptr<function, f32>) -> vec3<f32> {
var param_18: f32;
var A: vec4<f32>;
var B: vec4<f32>;
var ax_1: vec2<f32>;
var m: vec4<f32>;
var param_19: vec2<f32>;
var param_20: i32;
var kc: vec3<f32>;
var h_1: vec3<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: vec2<f32>;
var d: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var w: vec2<f32>;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var phi_4642_: f32;
var phi_4669_: f32;
var phi_4643_: f32;
var phi_4647_: vec2<f32>;
var phi_4744_: vec3<f32>;
var phi_4660_: vec2<f32>;
var phi_4649_: f32;
var phi_4648_: i32;
var phi_4659_: vec2<f32>;
var phi_4692_: f32;
var phi_4655_: f32;
var phi_4672_: f32;
var phi_2867_: bool;
var phi_4737_: vec3<f32>;
var phi_4700_: f32;
var phi_4673_: i32;
var phi_2961_: bool;
var phi_4675_: f32;
var phi_4676_: f32;
var phi_4677_: f32;
var phi_4681_: f32;
var phi_4726_: f32;
var phi_4708_: f32;
var phi_4709_: f32;
var phi_4710_: vec3<f32>;
var phi_4716_: vec3<f32>;
var phi_4812_: vec3<f32>;
var phi_4809_: f32;
var phi_4810_: vec3<f32>;
var phi_4775_: f32;
var local_3: f32;
var local_4: vec3<f32>;
var phi_4774_: vec3<f32>;
var local_5: f32;
var local_6: vec2<f32>;
var local_7: vec3<f32>;
var local_8: f32;
let _e410 = (*p_6);
let _e412 = given.uSpace;
let _e417 = given.uTravel;
let _e426 = ((_e410 / vec2(mix(1.1f, 0.92f, _e412))) + vec2<f32>((0.02f * sin((_e417 * 0.021f))), (0.013f * sin(((_e417 * 0.017f) + 1f)))));
let _e428 = given.uEnergy;
let _e429 = (0.55f + _e428);
let _e431 = given.uCue;
let _e439 = given.uOwn[1i];
phi_4669_ = 1f;
if (_e439 != 0f) {
if (_e439 > 0f) {
phi_4642_ = (1f - (0.94f * _e439));
} else {
phi_4642_ = (1f - (2.2f * _e439));
}
let _e447 = phi_4642_;
phi_4669_ = _e447;
}
let _e449 = phi_4669_;
let _e452 = given.uOwn[0i];
phi_4647_ = _e426;
if (_e452 != 0f) {
if (_e452 > 0f) {
phi_4643_ = (1f + (0.35f * _e452));
} else {
phi_4643_ = (1f + (0.42f * _e452));
}
let _e460 = phi_4643_;
phi_4647_ = (_e426 * _e460);
}
let _e463 = phi_4647_;
phi_4744_ = vec3<f32>(0f, 0f, 0f);
phi_4660_ = _e463;
phi_4649_ = 1f;
phi_4648_ = 0i;
loop {
let _e467 = phi_4744_;
let _e469 = phi_4660_;
let _e471 = phi_4649_;
let _e473 = phi_4648_;
local_3 = _e471;
local_4 = _e467;
local_5 = _e471;
if (_e473 < select(8i, 16i, (_e452 > 0f))) {
if (_e471 < 0.06f) {
break;
}
let _e482 = (_e473 - (i32(floor((f32(_e473) / f32(8i)))) * 8i));
phi_4659_ = _e469;
if (_e473 == 8i) {
param_18 = 2.3f;
let _e484 = rot_f((&param_18));
phi_4659_ = (((_e484 * _e463) * 1.3f) + vec2<f32>(0.21f, -0.12f));
}
let _e489 = phi_4659_;
local_6 = _e489;
phi_4692_ = 1f;
if (_e473 >= 8i) {
phi_4692_ = _e452;
}
let _e492 = phi_4692_;
let _e494 = table_0[_e482];
A = _e494;
let _e496 = table_1[_e482];
B = _e496;
let _e499 = given.uOwn[5i];
if (_e499 != 0f) {
if (_e499 > 0f) {
phi_4655_ = (1f + (1.6f * _e499));
} else {
phi_4655_ = (1f + (0.5f * _e499));
}
let _e507 = phi_4655_;
let _e509 = B[1u];
B[1u] = (_e509 * _e507);
}
if (_e439 > 0f) {
let _e515 = B[1u];
B[1u] = (_e515 * (1f + (1.1f * _e439)));
let _e518 = A[2u];
A[2u] = mix(_e518, (1.35f + (0.18f * sin((f32(_e482) * 2.4f)))), (0.75f * _e439));
}
let _e527 = A[2u];
let _e529 = A[2u];
let _e531 = vec2<f32>(cos(_e527), sin(_e529));
ax_1 = _e531;
let _e533 = ax_1[1u];
let _e536 = ax_1[0u];
let _e537 = vec2<f32>(-(_e533), _e536);
let _e538 = A;
let _e540 = (_e489 - _e538.xy);
let _e541 = dot(_e540, _e531);
let _e542 = dot(_e540, _e537);
let _e543 = abs(_e541);
let _e546 = given.uOwn[6i];
phi_4672_ = _e542;
if (_e546 > 0f) {
let _e565 = given.uTime;
phi_4672_ = (_e542 + (_e546 * ((((0.65f * _e541) * _e541) * ((f32((_e482 - (i32(floor((f32(_e482) / f32(2i)))) * 2i))) * 2f) - 1f)) + (0.05f * sin((((_e541 * 7f) + f32(_e482)) + (_e565 * 0.09f)))))));
}
let _e574 = phi_4672_;
let _e576 = B[0u];
let _e578 = (_e541 > 0f);
let _e580 = ((_e576 * _e449) * select(0.72f, 1f, _e578));
let _e582 = B[1u];
let _e583 = B[1u];
let _e589 = sqrt(((_e582 * _e583) + (((_e580 * _e580) * _e541) * _e541)));
let _e590 = (_e574 / _e589);
let _e592 = A[3u];
let _e593 = (_e543 > _e592);
phi_2867_ = _e593;
if !(_e593) {
phi_2867_ = (abs(_e590) > 1f);
}
let _e598 = phi_2867_;
if _e598 {
phi_4810_ = _e467;
phi_4775_ = _e471;
continue;
}
let _e602 = ((((_e590 * _e580) * _e580) * _e541) / _e589);
let _e605 = inverseSqrt((1f + (_e602 * _e602)));
let _e607 = B[3u];
let _e608 = i32(_e607);
let _e610 = (*p_6)[0u];
let _e612 = A[0u];
let _e617 = (*p_6)[1u];
let _e619 = A[1u];
param_19 = clamp(vec2<f32>(((mix(_e610, _e612, 0.5f) * 0.5555556f) + 0.5f), (0.5f - mix(_e617, _e619, 0.5f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e624 = piece_f((&param_19));
m = _e624;
param_20 = _e608;
let _e625 = clKind_f((&param_20));
let _e628 = m[3u];
let _e632 = clamp((((0.65f * _e625) + (0.6f * _e628)) * _e429), 0f, 1f);
let _e635 = given.uKind[_e608];
kc = _e635;
let _e638 = kc[0u];
let _e640 = kc[1u];
let _e643 = kc[2u];
kc = mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + ((_e635 * 0.6f) / vec3((max(max(_e638, _e640), _e643) + 0.001f)))), vec3((0.3f * _e632)));
phi_4737_ = _e467;
phi_4700_ = _e471;
phi_4673_ = 0i;
loop {
let _e653 = phi_4737_;
let _e655 = phi_4700_;
let _e657 = phi_4673_;
local_7 = _e653;
local_8 = _e655;
if (_e657 < 3i) {
let _e659 = (_e657 == 2i);
phi_2961_ = _e659;
if _e659 {
let _e660 = A[3u];
phi_2961_ = (_e660 < 0.25f);
}
let _e663 = phi_2961_;
if _e663 {
break;
}
let _e664 = f32(_e657);
let _e665 = (_e657 == 0i);
if _e665 {
phi_4675_ = 6f;
} else {
phi_4675_ = select(19f, 11f, (_e657 == 1i));
}
let _e669 = phi_4675_;
phi_4676_ = _e669;
if (_e546 < 0f) {
phi_4676_ = max(floor((_e669 * (1f + (0.55f * _e546)))), 2f);
}
let _e677 = phi_4676_;
phi_4677_ = _e677;
if (_e499 < 0f) {
phi_4677_ = max(floor((_e677 * (1f + (0.5f * _e499)))), 2f);
}
let _e685 = phi_4677_;
let _e687 = (_e664 * 0.37f);
let _e688 = ((_e590 * _e685) + _e687);
let _e689 = floor(_e688);
if ((abs(((_e689 + 0.5f) - _e687)) + 0.5f) > _e685) {
phi_4812_ = _e653;
phi_4809_ = _e655;
continue;
}
let _e696 = (_e689 + (40f * _e664));
let _e697 = f32(_e482);
param_21 = vec2<f32>(_e696, ((_e697 * 7f) + select(2f, 1f, _e578)));
let _e702 = hash21_f((&param_21));
param_22 = vec2<f32>((_e696 + 13f), ((_e697 * 5f) + 3f));
let _e707 = hash21_f((&param_22));
h_1 = vec3<f32>(_e702, _e707, 0f);
let _e710 = h_1[1u];
h_1[2u] = fract((_e710 * 57f));
let _e714 = (_e589 / _e685);
let _e717 = h_1[1u];
let _e722 = (((((_e688 - _e689) - 0.5f) - (0.24f * (_e717 - 0.5f))) * _e714) * _e605);
if _e665 {
phi_4681_ = 0.024f;
} else {
phi_4681_ = select(0.0045f, 0.01f, (_e657 == 1i));
}
let _e726 = phi_4681_;
let _e727 = h_1[1u];
let _e731 = A[3u];
let _e735 = clFat;
let _e739 = min((((_e726 * (0.35f + (0.9f * _e727))) * ((0.5f * _e731) + 0.5f)) * _e735), ((_e714 * _e605) * 0.42f));
let _e740 = A[3u];
let _e742 = h_1[0u];
let _e753 = h_1[2u];
let _e757 = (((((_e740 * (0.3f + (0.7f * _e742))) * (1f - ((0.45f * _e590) * _e590))) * select(0.8f, 1f, _e578)) - _e543) + (((_e753 - 0.5f) * 4f) * _e722));
let _e764 = ((_e739 * min(1f, (_e757 / ((_e739 * 3.5f) + 0.012f)))) - abs(_e722));
let _e765 = clPx;
let _e767 = B[2u];
let _e768 = (_e765 + _e767);
let _e771 = given.uOwn[3i];
phi_4726_ = _e655;
if ((_e771 > 0f) && (_e764 > -0.03f)) {
phi_4726_ = (_e655 * (1f - ((((0.3f * _e771) * _e492) * smoothstep(-0.03f, 0f, _e764)) * (1f - smoothstep(0f, _e768, _e764)))));
}
let _e785 = phi_4726_;
let _e786 = -(_e768);
if (_e764 < _e786) {
phi_4812_ = _e653;
phi_4809_ = _e785;
continue;
}
let _e789 = h_1[2u];
param_23 = _e789;
let _e790 = band_f((&param_23));
let _e792 = h_1[1u];
let _e796 = h_1[2u];
param_24 = vec2<f32>(((_e541 * 7f) + (_e792 * 50f)), ((_e722 * 300f) + (_e796 * 90f)));
let _e800 = noise_f((&param_24));
let _e802 = h_1[2u];
let _e805 = ((_e722 / _e739) * select(-1f, 1f, (_e802 < 0.5f)));
let _e815 = h_1[1u];
let _e817 = h_1[2u];
let _e824 = given.uLow;
let _e829 = h_1[2u];
let _e840 = ((_e531 + (_e537 * _e602)) * _e605);
d = _e840;
let _e841 = (*P);
let _e842 = h_1[2u];
let _e845 = given.uTexture;
let _e851 = (2f * (_e841 + ((_e842 - 0.5f) * (0.55f + ((0.6f * _e845) * _e429)))));
let _e853 = d[0u];
let _e856 = d[1u];
let _e860 = d[0u];
let _e861 = d[0u];
let _e863 = d[1u];
let _e864 = d[1u];
let _e869 = ((((2f * _e853) * _e856) * cos(_e851)) - (((_e860 * _e861) - (_e863 * _e864)) * sin(_e851)));
let _e872 = given.uOwn[7i];
phi_4708_ = _e869;
if (_e872 > 0f) {
let _e878 = h_1[2u];
let _e882 = given.uTime;
phi_4708_ = mix(abs(_e869), (((0.3f * _e869) * _e869) + (0.75f * sin((((_e543 * 55f) + (_e878 * 9f)) - (_e882 * 0.06f))))), _e872);
}
let _e890 = phi_4708_;
phi_4709_ = _e890;
if (_e872 < 0f) {
phi_4709_ = mix(abs(_e890), (0.85f + ((0.15f * _e890) * _e890)), -(_e872));
}
let _e899 = phi_4709_;
param_25 = ((0.25f + (0.75f * (clamp((_e764 / ((_e739 * 0.5f) + 0.001f)), 0f, 1f) * mix(1f, 0.5f, smoothstep(0.1f, 0.16f, _e805))))) * (((((70f + ((290f * _e815) * _e817)) + (60f * (_e800 - 0.5f))) + ((50f * _e824) * _e429)) + ((400f * _e632) * (0.08f + (0.92f * _e829)))) + ((70f * _e790) * _e429)));
let _e900 = clCap_f((&param_25));
param_26 = _e900;
let _e901 = clHue_f((&param_26));
let _e903 = given.uMic;
let _e917 = kc;
let _e921 = ((((_e901 * ((0.012f + (0.07f * _e903)) + ((_e899 * _e899) * ((0.7f + (0.25f * _e632)) + (0.15f * _e790))))) * (0.55f + (0.8f * _e800))) * _e917) * (1f - (0.22f * _e664)));
let _e922 = clPx;
let _e925 = (1f - smoothstep(0f, (0.0022f + _e922), _e764));
let _e926 = clWorld;
phi_4710_ = _e921;
if (_e926 > 0f) {
let _e942 = h_1[2u];
param_27 = _e921;
param_28 = _e635;
param_29 = _e840;
param_30 = clamp((((_e800 * 1.1f) - 0.1f) + ((0.25f * _e925) * max(-(_e771), 0f))), 0f, 1f);
param_31 = clamp((0.5f + ((select(0.3f, -0.35f, (_e805 > 0.1f)) * sign((dot(_e537, vec2<f32>(-0.6f, 0.8f)) + 0.0001f))) * select(-1f, 1f, (_e942 < 0.5f)))), 0f, 1f);
param_32 = _e632;
let _e948 = clStuff_f((&param_27), (&param_28), (&param_29), (&param_30), (&param_31), (&param_32));
phi_4710_ = (_e948 * (1f - (0.15f * _e664)));
}
let _e953 = phi_4710_;
let _e955 = B[2u];
let _e960 = (_e953 * (1f - ((0.6f * _e925) * (1f - smoothstep(0f, 0.004f, _e955)))));
phi_4716_ = _e960;
if (_e482 == 0i) {
let _e968 = given.uHits;
let _e971 = (_e543 - ((1f - _e968) * 0.6f));
let _e974 = given.uKind[4i];
phi_4716_ = ((_e960 + (((vec3<f32>(1f, 0.86f, 0.6f) * ((_e431 * 0.5f) + ((2f * _e431) * (1f - _e431)))) * _e925) * select(0.05f, 0.6f, _e665))) + ((((mix(vec3<f32>(1f, 1f, 1f), _e974, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e968) * exp(((-(_e971) * _e971) * 200f))) * (0.1f + _e800)) * select(0.8f, 1.8f, _e665)));
}
let _e988 = phi_4716_;
let _e990 = given.uKeys;
let _e1000 = B[2u];
let _e1004 = ((_e492 * smoothstep(_e786, _e768, _e764)) * (0.9f - (0.25f * smoothstep(0f, 0.006f, _e1000))));
phi_4812_ = (_e653 + ((_e988 + (((vec3<f32>(1f, 0.95f, 0.85f) * _e990) * exp(((-(_e757) * _e757) * 1111.1111f))) * 0.5f)) * (_e785 * _e1004)));
phi_4809_ = (_e785 * (1f - _e1004));
continue;
} else {
break;
}
continuing {
let _e1011 = phi_4812_;
let _e1013 = phi_4809_;
phi_4737_ = _e1011;
phi_4700_ = _e1013;
phi_4673_ = (_e657 + 1i);
}
}
let _e1122 = local_7;
phi_4810_ = _e1122;
let _e1125 = local_8;
phi_4775_ = _e1125;
continue;
} else {
break;
}
continuing {
let _e1016 = phi_4810_;
let _e1018 = phi_4775_;
phi_4744_ = _e1016;
let _e1097 = local_6;
phi_4660_ = _e1097;
phi_4649_ = _e1018;
phi_4648_ = (_e473 + 1i);
}
}
let _e1020 = (_e463 * 19f);
let _e1021 = floor(_e1020);
param_33 = _e1021;
let _e1024 = hash22_f((&param_33));
param_34 = (_e1021 + vec2<f32>(5f, 5f));
let _e1029 = hash21_f((&param_34));
let _e1030 = (_e1029 * 40f);
param_35 = _e1030;
let _e1031 = rot_f((&param_35));
w = (_e1031 * ((fract(_e1020) - vec2<f32>(0.5f, 0.5f)) - ((_e1024 - vec2<f32>(0.5f, 0.5f)) * 0.5f)));
param_36 = ((_e463 * 3f) + vec2<f32>(4f, 4f));
let _e1035 = noise_f((&param_36));
let _e1039 = clPx;
let _e1043 = w[1u];
let _e1046 = w[0u];
let _e1053 = w[0u];
let _e1058 = (*P);
let _e1061 = sin((2f * (_e1030 + _e1058)));
let _e1063 = local_3;
let _e1067 = given.uOwn[2i];
let _e1078 = local_4;
let _e1080 = clWorld;
if (_e1080 > 0f) {
let _e1082 = (*p_6);
param_37 = _e1082;
let _e1083 = clGround_f((&param_37));
phi_4774_ = _e1083;
} else {
phi_4774_ = vec3<f32>(0.0012f, 0.0017f, 0.0027f);
}
let _e1085 = phi_4774_;
let _e1087 = local_5;
return ((_e1078 + (((((vec3<f32>(0.05f, 0.07f, 0.1f) * _e1063) * (1f - (2f * max(_e1067, 0f)))) * (((smoothstep(0.5f, 0.75f, _e1035) * step(0.4f, _e1029)) * (1f - smoothstep(0f, (0.03f + (19f * _e1039)), (abs(_e1043) + (0.2f * abs(_e1046)))))) * (1f - smoothstep(0.05f, 0.2f, abs(_e1053))))) * (0.05f + (_e1061 * _e1061))) * _e1029)) + (_e1085 * _e1087));
}
fn clRing_f(x_1: ptr<function, f32>, y: ptr<function, f32>, n: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
let _e386 = (*x_1);
let _e387 = floor(_e386);
let _e388 = (*y);
let _e389 = floor(_e388);
let _e390 = (*x_1);
let _e391 = (_e390 - _e387);
let _e392 = (*y);
let _e393 = (_e392 - _e389);
let _e397 = ((_e391 * _e391) * (3f - (2f * _e391)));
let _e402 = (*n);
let _e406 = (_e387 - (floor((_e387 / _e402)) * _e402));
let _e407 = (_e387 + 1f);
let _e408 = (*n);
let _e412 = (_e407 - (floor((_e407 / _e408)) * _e408));
let _e413 = (*s);
param_38 = vec2<f32>((_e406 + _e413), _e389);
let _e416 = hash21_f((&param_38));
let _e417 = (*s);
param_39 = vec2<f32>((_e412 + _e417), _e389);
let _e420 = hash21_f((&param_39));
let _e422 = (*s);
let _e424 = (_e389 + 1f);
param_40 = vec2<f32>((_e406 + _e422), _e424);
let _e426 = hash21_f((&param_40));
let _e427 = (*s);
param_41 = vec2<f32>((_e412 + _e427), _e424);
let _e430 = hash21_f((&param_41));
return mix(mix(_e416, _e420, _e397), mix(_e426, _e430, _e397), ((_e393 * _e393) * (3f - (2f * _e393))));
}
fn clFib_f(turn_1: ptr<function, f32>, r_1: ptr<function, f32>, wide: ptr<function, f32>, along: ptr<function, f32>, s_1: ptr<function, f32>) -> f32 {
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
let _e391 = (*r_1);
let _e394 = (*wide);
let _e398 = max(log2(((max(_e391, 0.0001f) * 6.2831855f) / (_e394 * 12f))), 0f);
let _e399 = floor(_e398);
let _e401 = exp2(_e399);
let _e402 = (12f * _e401);
let _e403 = (*turn_1);
let _e405 = (*r_1);
let _e406 = (*along);
let _e408 = (_e399 * 7f);
param_42 = (_e403 * _e402);
param_43 = ((_e405 / _e406) + _e408);
param_44 = _e402;
let _e410 = (*s_1);
param_45 = _e410;
let _e411 = clRing_f((&param_42), (&param_43), (&param_44), (&param_45));
let _e412 = (*turn_1);
let _e415 = (*r_1);
let _e416 = (*along);
param_46 = ((_e412 * _e402) * 2f);
param_47 = (((_e415 / _e416) + _e408) + 7f);
param_48 = (_e401 * 24f);
let _e421 = (*s_1);
param_49 = _e421;
let _e422 = clRing_f((&param_46), (&param_47), (&param_48), (&param_49));
return mix(_e411, _e422, smoothstep(0.15f, 0.85f, (_e398 - _e399)));
}
fn clFan_f(v: ptr<function, vec2<f32>>, id: ptr<function, f32>, turnAt: ptr<function, f32>, fray: ptr<function, f32>) -> vec4<f32> {
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var phi_4474_: f32;
var phi_4475_: f32;
var phi_4479_: f32;
var phi_4477_: f32;
var phi_4480_: f32;
var phi_4481_: f32;
let _e399 = (*v);
let _e400 = length(_e399);
phi_4474_ = _e400;
if (_e400 < 0.0001f) {
(*v) = vec2<f32>(0.0001f, 0f);
phi_4474_ = 0.0001f;
}
let _e403 = phi_4474_;
let _e404 = (*v);
let _e406 = (*id);
param_50 = ((_e404 * 2.6f) + vec2((_e406 * 9.7f)));
let _e410 = noise_f((&param_50));
let _e413 = (*v)[1u];
let _e415 = (*v)[0u];
let _e420 = (atan2(_e413, _e415) + (((_e410 - 0.5f) * 0.36f) * smoothstep(0f, 0.5f, _e403)));
let _e423 = given.uOwn[6i];
phi_4475_ = _e420;
if (_e423 > 0f) {
let _e428 = (*v);
let _e430 = (*id);
param_51 = ((_e428 * 4.2f) + vec2((_e430 * 3.1f)));
let _e434 = noise_f((&param_51));
phi_4475_ = (_e420 + (_e423 * (((1.9f * _e403) / (0.25f + _e403)) + ((1.3f * (_e434 - 0.5f)) * smoothstep(0f, 0.3f, _e403)))));
}
let _e443 = phi_4475_;
let _e445 = ((_e443 * 0.15915494f) + 1f);
let _e446 = (*id);
param_52 = _e445;
param_53 = _e403;
param_54 = 0.032f;
param_55 = 0.3f;
param_56 = (_e446 * 31f);
let _e448 = clFib_f((&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
let _e449 = (*id);
param_57 = _e445;
param_58 = _e403;
param_59 = 0.0056f;
param_60 = 0.15f;
param_61 = ((_e449 * 17f) + 5f);
let _e452 = clFib_f((&param_57), (&param_58), (&param_59), (&param_60), (&param_61));
phi_4479_ = _e448;
phi_4477_ = _e452;
if (_e423 < 0f) {
let _e454 = (*id);
param_62 = _e445;
param_63 = _e403;
param_64 = 0.13f;
param_65 = 3f;
param_66 = ((_e454 * 13f) + 2f);
let _e457 = clFib_f((&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
let _e459 = -(_e423);
phi_4479_ = mix(_e448, smoothstep(0.35f, 0.65f, _e457), _e459);
phi_4477_ = mix(_e452, ((0.35f + (0.5f * _e457)) + (0.2f * (_e452 - 0.5f))), _e459);
}
let _e468 = phi_4479_;
let _e470 = phi_4477_;
let _e471 = clPx;
let _e473 = mix(_e470, 0.5f, smoothstep(0.003f, 0.012f, _e471));
let _e478 = (*fray);
let _e480 = ((_e443 + ((_e468 - 0.5f) * 0.42f)) + ((_e473 - 0.5f) * _e478));
clAng = _e480;
let _e481 = (*turnAt);
let _e484 = sin((2f * (_e480 - _e481)));
let _e487 = given.uOwn[7i];
phi_4480_ = _e484;
if (_e487 > 0f) {
let _e489 = (*turnAt);
phi_4480_ = mix(_e484, sin((6f * (_e480 - _e489))), _e487);
}
let _e495 = phi_4480_;
phi_4481_ = _e495;
if (_e487 < 0f) {
phi_4481_ = sqrt(mix((_e495 * _e495), (0.7f + ((0.3f * _e495) * _e495)), -(_e487)));
}
let _e505 = phi_4481_;
return vec4<f32>((_e505 * _e505), _e403, _e468, _e473);
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e379 = (*n_1);
return fract((sin((_e379 * 127.1f)) * 43758.547f));
}
fn clFilm_f(p_7: ptr<function, vec2<f32>>, P_1: ptr<function, f32>) -> vec3<f32> {
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var Si: vec4<f32>;
var S: vec4<f32>;
var h_2: vec2<f32>;
var param_73: vec2<f32>;
var Si_1: vec3<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: i32;
var m_1: vec4<f32>;
var param_77: vec2<f32>;
var v_1: vec2<f32>;
var f_1: vec4<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var q6_: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: vec3<f32>;
var hf: vec4<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var phi_4494_: vec2<f32>;
var phi_4541_: i32;
var phi_4509_: vec3<f32>;
var phi_4502_: f32;
var phi_4498_: f32;
var phi_4491_: i32;
var phi_4490_: vec3<f32>;
var phi_4489_: i32;
var phi_4574_: f32;
var phi_4576_: f32;
var phi_4621_: i32;
var phi_4612_: vec3<f32>;
var phi_4608_: f32;
var phi_4620_: i32;
var phi_4611_: vec3<f32>;
var phi_4609_: f32;
var phi_4607_: f32;
var phi_4603_: i32;
var phi_4601_: vec3<f32>;
var local_9: i32;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var phi_1435_: bool;
var phi_4542_: i32;
var phi_4513_: i32;
var phi_4510_: vec3<f32>;
var phi_4506_: vec3<f32>;
var phi_4503_: f32;
var phi_4499_: f32;
var phi_4495_: i32;
var phi_4570_: vec3<f32>;
var phi_4569_: i32;
var phi_4568_: f32;
var phi_4567_: f32;
var phi_4563_: i32;
var phi_4626_: i32;
var phi_4617_: vec3<f32>;
var phi_4637_: f32;
var phi_4628_: i32;
var phi_4619_: vec3<f32>;
var phi_4640_: vec3<f32>;
var phi_4638_: i32;
var phi_4636_: f32;
var phi_4634_: f32;
var phi_4627_: i32;
var phi_4618_: vec3<f32>;
var phi_4539_: i32;
var phi_4511_: i32;
var phi_4507_: vec3<f32>;
var phi_4504_: vec3<f32>;
var phi_4500_: f32;
var phi_4496_: f32;
var phi_4514_: f32;
var phi_4515_: f32;
var phi_4516_: f32;
var phi_4550_: f32;
var phi_4523_: f32;
var phi_4522_: f32;
var phi_4525_: f32;
var phi_4524_: f32;
var phi_4544_: vec3<f32>;
var phi_4545_: vec3<f32>;
var phi_4553_: vec3<f32>;
var phi_4554_: vec3<f32>;
var phi_4551_: i32;
var phi_4555_: f32;
var phi_4561_: vec3<f32>;
var phi_2436_: bool;
var phi_4629_: vec3<f32>;
var phi_4552_: vec3<f32>;
var local_13: i32;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: i32;
var local_18: vec3<f32>;
var local_19: i32;
var local_20: i32;
var local_21: i32;
var local_22: i32;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: i32;
var local_33: f32;
var local_34: f32;
var local_35: i32;
var local_36: vec3<f32>;
var local_37: i32;
var local_38: i32;
var local_39: i32;
var local_40: i32;
var local_41: vec3<f32>;
var local_42: vec3<f32>;
var local_43: vec3<f32>;
var local_44: vec3<f32>;
var local_45: f32;
var local_46: f32;
var local_47: f32;
var local_48: f32;
var local_49: vec3<f32>;
let _e426 = (*p_7);
let _e428 = given.uSpace;
let _e433 = given.uTravel;
let _e442 = ((_e426 / vec2(mix(1.12f, 0.92f, _e428))) + vec2<f32>((0.022f * sin((_e433 * 0.021f))), (0.014f * sin(((_e433 * 0.017f) + 1f)))));
let _e443 = (_e442 * 60f);
param_67 = _e443;
let _e444 = noise_f((&param_67));
param_68 = (_e443 + vec2<f32>(31f, 31f));
let _e446 = noise_f((&param_68));
let _e450 = (_e442 + ((vec2<f32>(_e444, _e446) - vec2<f32>(0.5f, 0.5f)) * 0.0045f));
let _e453 = given.uOwn[5i];
let _e454 = (_e453 > 0f);
phi_4494_ = _e450;
if _e454 {
let _e455 = (_e442 * 8f);
param_69 = _e455;
let _e456 = noise_f((&param_69));
param_70 = (_e455 + vec2<f32>(60f, 60f));
let _e458 = noise_f((&param_70));
let _e462 = (_e442 * 31f);
param_71 = _e462;
let _e463 = noise_f((&param_71));
param_72 = (_e462 + vec2<f32>(60f, 60f));
let _e465 = noise_f((&param_72));
phi_4494_ = (_e450 + ((((vec2<f32>(_e456, _e458) - vec2<f32>(0.5f, 0.5f)) * 0.15f) + ((vec2<f32>(_e463, _e465) - vec2<f32>(0.5f, 0.5f)) * 0.05f)) * _e453));
}
let _e473 = phi_4494_;
phi_4541_ = 0i;
phi_4509_ = vec3<f32>(0f, 0f, 0f);
phi_4502_ = 1000f;
phi_4498_ = 1000f;
phi_4491_ = 0i;
phi_4490_ = vec3<f32>(0f, 0f, 0f);
phi_4489_ = 0i;
loop {
let _e475 = phi_4541_;
let _e477 = phi_4509_;
let _e479 = phi_4502_;
let _e481 = phi_4498_;
let _e483 = phi_4491_;
let _e485 = phi_4490_;
let _e487 = phi_4489_;
local_9 = _e483;
local_10 = _e485;
local_11 = _e485;
local_12 = _e485;
local_19 = _e475;
local_21 = _e483;
local_23 = _e477;
local_25 = _e485;
local_27 = _e479;
local_29 = _e481;
local_37 = _e475;
local_39 = _e483;
local_41 = _e477;
local_43 = _e485;
local_45 = _e479;
local_47 = _e481;
if (_e487 < 15i) {
let _e490 = table_2[_e487];
Si = _e490;
let _e493 = given.uOwn[0i];
if (_e493 > 0f) {
let _e498 = Si[2u];
Si[2u] = (_e498 * (1f - (0.95f * _e493)));
}
if (_e493 < 0f) {
let _e501 = (_e487 == 0i);
if _e501 {
phi_4574_ = (1f + (0.8f * _e493));
} else {
phi_4574_ = (1f - (0.22f * _e493));
}
let _e507 = phi_4574_;
let _e508 = Si;
let _e510 = (_e508.xy * _e507);
Si[0u] = _e510.x;
Si[1u] = _e510.y;
if _e501 {
phi_4576_ = (1f - (0.15f * _e493));
} else {
phi_4576_ = (1f + (0.45f * _e493));
}
let _e520 = phi_4576_;
let _e522 = Si[2u];
Si[2u] = (_e522 * _e520);
}
let _e524 = Si;
let _e526 = (_e473 - _e524.xy);
let _e529 = Si[2u];
let _e530 = Si[2u];
let _e532 = (dot(_e526, _e526) - (_e529 * _e530));
if (_e532 < _e479) {
let _e534 = Si;
phi_4620_ = _e483;
phi_4611_ = _e485;
phi_4609_ = _e532;
phi_4607_ = _e479;
phi_4603_ = _e487;
phi_4601_ = _e534.xyz;
} else {
phi_4621_ = _e475;
phi_4612_ = _e477;
phi_4608_ = _e481;
if (_e532 < _e481) {
let _e537 = Si;
phi_4621_ = _e487;
phi_4612_ = _e537.xyz;
phi_4608_ = _e532;
}
let _e540 = phi_4621_;
let _e542 = phi_4612_;
let _e544 = phi_4608_;
phi_4620_ = _e540;
phi_4611_ = _e542;
phi_4609_ = _e479;
phi_4607_ = _e544;
phi_4603_ = _e483;
phi_4601_ = _e485;
}
let _e546 = phi_4620_;
let _e548 = phi_4611_;
let _e550 = phi_4609_;
let _e552 = phi_4607_;
let _e554 = phi_4603_;
let _e556 = phi_4601_;
local_13 = _e546;
local_14 = _e548;
local_15 = _e550;
local_16 = _e552;
local_17 = _e554;
local_18 = _e556;
continue;
} else {
break;
}
continuing {
let _e1318 = local_13;
phi_4541_ = _e1318;
let _e1321 = local_14;
phi_4509_ = _e1321;
let _e1324 = local_15;
phi_4502_ = _e1324;
let _e1327 = local_16;
phi_4498_ = _e1327;
let _e1330 = local_17;
phi_4491_ = _e1330;
let _e1333 = local_18;
phi_4490_ = _e1333;
phi_4489_ = (_e487 + 1i);
}
}
let _e559 = local_9;
let _e562 = table_2[_e559][3u];
let _e564 = local_10;
let _e567 = local_11;
let _e570 = local_12;
S = vec4<f32>(_e564.x, _e567.y, _e570.z, _e562);
let _e575 = given.uOwn[0i];
let _e576 = (_e575 > 0f);
phi_1435_ = _e576;
if !(_e576) {
let _e580 = given.uOwn[4i];
phi_1435_ = (_e580 > 0f);
}
let _e583 = phi_1435_;
let _e1412 = local_37;
phi_4539_ = _e1412;
let _e1417 = local_39;
phi_4511_ = _e1417;
let _e1422 = local_41;
phi_4507_ = _e1422;
let _e1427 = local_43;
phi_4504_ = _e1427;
let _e1432 = local_45;
phi_4500_ = _e1432;
let _e1437 = local_47;
phi_4496_ = _e1437;
if _e583 {
let _e1353 = local_19;
phi_4542_ = _e1353;
let _e1358 = local_21;
phi_4513_ = _e1358;
let _e1363 = local_23;
phi_4510_ = _e1363;
let _e1368 = local_25;
phi_4506_ = _e1368;
let _e1373 = local_27;
phi_4503_ = _e1373;
let _e1378 = local_29;
phi_4499_ = _e1378;
phi_4495_ = -1i;
loop {
let _e587 = phi_4542_;
let _e589 = phi_4513_;
let _e591 = phi_4510_;
let _e593 = phi_4506_;
let _e595 = phi_4503_;
let _e597 = phi_4499_;
let _e599 = phi_4495_;
local_38 = _e587;
local_40 = _e589;
local_42 = _e591;
local_44 = _e593;
local_46 = _e595;
local_48 = _e597;
if (_e599 <= 1i) {
phi_4570_ = _e593;
phi_4569_ = _e589;
phi_4568_ = _e597;
phi_4567_ = _e595;
phi_4563_ = -1i;
phi_4626_ = _e587;
phi_4617_ = _e591;
loop {
let _e602 = phi_4570_;
let _e604 = phi_4569_;
let _e606 = phi_4568_;
let _e608 = phi_4567_;
let _e610 = phi_4563_;
let _e612 = phi_4626_;
let _e614 = phi_4617_;
local_20 = _e612;
local_22 = _e604;
local_24 = _e614;
local_26 = _e602;
local_28 = _e608;
local_30 = _e606;
if (_e610 <= 1i) {
let _e619 = (floor((_e473 * vec2<f32>(4.7619047f, 4.7619047f))) + vec2<f32>(f32(_e610), f32(_e599)));
param_73 = (_e619 + vec2<f32>(3.7f, 3.7f));
let _e621 = hash22_f((&param_73));
h_2 = _e621;
let _e626 = (((_e619 + vec2<f32>(0.5f, 0.5f)) + ((_e621 - vec2<f32>(0.5f, 0.5f)) * 0.72f)) * 0.21f);
Si_1 = vec3<f32>(_e626.x, _e626.y, 0f);
let _e632 = given.uOwn[4i];
let _e634 = Si_1[1u];
let _e637 = Si_1[0u];
let _e646 = h_2[1u];
Si_1[2u] = ((max(_e575, (_e632 * smoothstep(0.35f, 0.6f, max(abs(_e634), (abs(_e637) - 0.8f))))) * 0.21f) * (0.62f + (0.5f * _e646)));
let _e651 = Si_1;
let _e653 = (_e473 - _e651.xy);
let _e655 = Si_1[2u];
let _e656 = Si_1[2u];
let _e658 = (dot(_e653, _e653) - (_e655 * _e656));
param_74 = _e619;
let _e659 = hash21_f((&param_74));
let _e662 = (20i + i32((_e659 * 900f)));
if (_e658 < _e608) {
let _e664 = Si_1;
let _e666 = h_2[0u];
S = vec4<f32>(_e664.x, _e664.y, _e664.z, floor((_e666 * 4.999f)));
phi_4640_ = _e664;
phi_4638_ = _e662;
phi_4636_ = _e608;
phi_4634_ = _e658;
phi_4627_ = _e604;
phi_4618_ = _e602;
} else {
phi_4637_ = _e606;
phi_4628_ = _e612;
phi_4619_ = _e614;
if (_e658 < _e606) {
let _e674 = Si_1;
phi_4637_ = _e658;
phi_4628_ = _e662;
phi_4619_ = _e674;
}
let _e676 = phi_4637_;
let _e678 = phi_4628_;
let _e680 = phi_4619_;
phi_4640_ = _e602;
phi_4638_ = _e604;
phi_4636_ = _e676;
phi_4634_ = _e608;
phi_4627_ = _e678;
phi_4618_ = _e680;
}
let _e682 = phi_4640_;
let _e684 = phi_4638_;
let _e686 = phi_4636_;
let _e688 = phi_4634_;
let _e690 = phi_4627_;
let _e692 = phi_4618_;
local_31 = _e682;
local_32 = _e684;
local_33 = _e686;
local_34 = _e688;
local_35 = _e690;
local_36 = _e692;
continue;
} else {
break;
}
continuing {
let _e1384 = local_31;
phi_4570_ = _e1384;
let _e1387 = local_32;
phi_4569_ = _e1387;
let _e1390 = local_33;
phi_4568_ = _e1390;
let _e1393 = local_34;
phi_4567_ = _e1393;
phi_4563_ = (_e610 + 1i);
let _e1397 = local_35;
phi_4626_ = _e1397;
let _e1400 = local_36;
phi_4617_ = _e1400;
}
}
continue;
} else {
break;
}
continuing {
let _e1355 = local_20;
phi_4542_ = _e1355;
let _e1360 = local_22;
phi_4513_ = _e1360;
let _e1365 = local_24;
phi_4510_ = _e1365;
let _e1370 = local_26;
phi_4506_ = _e1370;
let _e1375 = local_28;
phi_4503_ = _e1375;
let _e1380 = local_30;
phi_4499_ = _e1380;
phi_4495_ = (_e599 + 1i);
}
}
let _e1414 = local_38;
phi_4539_ = _e1414;
let _e1419 = local_40;
phi_4511_ = _e1419;
let _e1424 = local_42;
phi_4507_ = _e1424;
let _e1429 = local_44;
phi_4504_ = _e1429;
let _e1434 = local_46;
phi_4500_ = _e1434;
let _e1439 = local_48;
phi_4496_ = _e1439;
}
let _e696 = phi_4539_;
let _e698 = phi_4511_;
let _e700 = phi_4507_;
let _e702 = phi_4504_;
let _e704 = phi_4500_;
let _e706 = phi_4496_;
let _e714 = ((_e706 - _e704) / ((2f * length((_e702.xy - _e700.xy))) + 0.0001f));
let _e716 = S[3u];
let _e717 = i32(_e716);
let _e718 = f32(_e698);
param_75 = (_e718 + 3f);
let _e720 = hash11_f((&param_75));
param_76 = _e717;
let _e721 = clKind_f((&param_76));
let _e723 = (*p_7)[0u];
let _e725 = S[0u];
let _e730 = (*p_7)[1u];
let _e732 = S[1u];
param_77 = clamp(vec2<f32>(((mix(_e723, _e725, 0.5f) * 0.5555556f) + 0.5f), (0.5f - mix(_e730, _e732, 0.5f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e737 = piece_f((&param_77));
m_1 = _e737;
let _e739 = given.uEnergy;
let _e740 = (0.55f + _e739);
let _e743 = m_1[3u];
let _e747 = clamp((((0.65f * _e721) + (0.6f * _e743)) * _e740), 0f, 1f);
let _e748 = S;
let _e750 = (_e442 - _e748.xy);
v_1 = _e750;
let _e752 = given.uTexture;
let _e756 = (*P_1);
param_78 = _e750;
param_79 = _e718;
param_80 = (_e756 + ((_e720 - 0.5f) * 0.3f));
param_81 = (0.25f + ((0.4f * _e752) * _e740));
let _e760 = clFan_f((&param_78), (&param_79), (&param_80), (&param_81));
f_1 = _e760;
let _e762 = f_1[1u];
let _e764 = S[2u];
let _e766 = f_1[1u];
let _e769 = f_1[2u];
let _e772 = (_e720 * 20f);
param_82 = (_e762 / _e764);
let _e775 = band_f((&param_82));
let _e780 = (_e720 * 37f);
let _e785 = S[2u];
let _e790 = f_1[2u];
let _e795 = f_1[3u];
let _e800 = given.uLow;
phi_4515_ = 1f;
if (_e453 != 0f) {
if _e454 {
phi_4514_ = (1f + (0.8f * _e453));
} else {
phi_4514_ = (1f + (0.42f * _e453));
}
let _e825 = phi_4514_;
phi_4515_ = _e825;
}
let _e827 = phi_4515_;
let _e828 = S[2u];
if (_e717 == 4i) {
phi_4516_ = 0f;
} else {
phi_4516_ = (0.05f * _e747);
}
let _e833 = phi_4516_;
let _e836 = f_1[2u];
let _e839 = f_1[3u];
let _e841 = f_1[3u];
let _e845 = f_1[1u];
let _e846 = ((((_e828 * _e827) * (0.92f + _e833)) * ((0.68f + (0.36f * _e836)) + ((0.5f * _e839) * _e841))) - _e845);
let _e847 = smoothstep(-0.004f, 0.014f, _e846);
let _e850 = given.uOwn[1i];
let _e851 = (_e850 < 0f);
phi_4550_ = _e847;
if _e851 {
let _e853 = v_1[1u];
let _e855 = v_1[0u];
let _e858 = (atan2(_e853, _e855) + (_e720 * 6f));
let _e864 = abs(((_e858 - (floor((_e858 / 1.0471976f)) * 1.0471976f)) - 0.5235988f));
let _e865 = f_1[1u];
q6_ = (vec2<f32>(cos(_e864), sin(_e864)) * _e865);
let _e870 = S[2u];
let _e872 = ((_e870 * _e827) * 1.05f);
let _e874 = q6_[0u];
let _e877 = clamp((1f - (_e874 / _e872)), 0f, 1f);
let _e879 = q6_[1u];
param_83 = (_e750 * 30f);
let _e883 = noise_f((&param_83));
let _e889 = (0.024f + (0.02f * _e720));
let _e890 = q6_[0u];
let _e891 = q6_[1u];
let _e893 = (_e890 - (0.577f * _e891));
let _e895 = ((_e893 / _e889) + _e720);
param_84 = (_e750 * 40f);
let _e901 = noise_f((&param_84));
let _e905 = q6_[1u];
param_85 = vec2<f32>((floor(_e895) * 1.7f), (floor(((_e858 - (floor((_e858 / 6.2831855f)) * 6.2831855f)) * 0.95492965f)) + (_e720 * 30f)));
let _e921 = noise_f((&param_85));
let _e927 = min((_e879 - ((0.004f + (0.012f * _e877)) * (0.6f + (0.8f * _e883)))), max(((abs((fract(_e895) - 0.5f)) * _e889) - (0.0045f * (0.6f + _e901))), (_e905 - (((0.03f + (_e893 * 0.35999998f)) * _e877) * (0.5f + (0.9f * _e921))))));
let _e928 = clPx;
let _e931 = clPx;
let _e934 = q6_[0u];
let _e937 = max(_e927, 0f);
let _e943 = q6_[0u];
phi_4550_ = mix(_e847, (((1f - smoothstep((_e928 * -1.5f), _e931, _e927)) * step(_e934, _e872)) + (((0.1f * exp((_e937 * -60f))) * _e877) * step(_e943, _e872))), -(_e850));
}
let _e950 = phi_4550_;
let _e952 = f_1[0u];
let _e955 = given.uTone;
let _e958 = mix(_e952, (_e952 * _e952), (0.25f + (0.5f * _e955)));
let _e962 = (((((((((85f + ((190f * _e720) * _e720)) + (90f * (_e790 - 0.5f))) + (80f * (_e795 - 0.5f))) + ((50f * _e800) * _e740)) + ((300f * _e747) * (0.4f + (0.9f * _e720)))) * (1f + (0.75f * (dot(_e750, vec2<f32>(cos(_e780), sin(_e780))) / _e785)))) * (1f + (0.25f * (sin((((_e766 * 120f) + (_e769 * 5f)) + _e772)) * (0.05f + ((0.4f * _e775) * _e740)))))) * ((smoothstep(-0.004f, 0.02f, _e714) * 0.5f) + 0.5f)) * (0.3f + (0.7f * smoothstep(0f, 0.09f, _e846))));
phi_4523_ = _e958;
phi_4522_ = _e962;
if (_e850 > 0f) {
let _e964 = f_1[1u];
let _e966 = f_1[2u];
let _e972 = given.uTime;
let _e977 = (0.5f + (0.5f * sin(((((_e964 * 100f) + (6f * (_e966 - 0.5f))) + _e772) - (_e972 * 0.05f)))));
let _e978 = (1.1f * _e977);
let _e986 = f_1[3u];
let _e989 = f_1[3u];
f_1[3u] = mix(_e986, ((0.3f + (0.5f * _e977)) + (0.3f * (_e989 - 0.5f))), (0.7f * _e850));
phi_4523_ = (_e958 * mix(1f, (0.15f + _e978), _e850));
phi_4522_ = (_e962 * (1f + (_e850 * (_e978 - 0.5f))));
}
let _e996 = phi_4523_;
let _e998 = phi_4522_;
phi_4525_ = _e998;
phi_4524_ = _e996;
if _e851 {
let _e1000 = -(_e850);
let _e1005 = f_1[3u];
f_1[3u] = mix(_e1005, 0.75f, (-0.8f * _e850));
phi_4525_ = mix(_e998, max(_e998, 190f), _e1000);
phi_4524_ = mix(_e996, (0.45f + (0.55f * _e996)), _e1000);
}
let _e1009 = phi_4525_;
let _e1011 = phi_4524_;
let _e1012 = (*P_1);
param_86 = _e1009;
let _e1022 = clCap_f((&param_86));
param_87 = _e1022;
let _e1023 = clHue_f((&param_87));
let _e1025 = given.uMic;
let _e1033 = f_1[3u];
let _e1035 = f_1[3u];
let _e1038 = f_1[2u];
let _e1044 = given.uKind[_e717];
let _e1048 = given.uKind[_e717][0u];
let _e1052 = given.uKind[_e717][1u];
let _e1057 = given.uKind[_e717][2u];
let _e1071 = ((((_e1023 * ((0.008f + (0.06f * _e1025)) + ((_e1011 * (0.45f + (0.55f * (0.5f + (0.5f * sin(((4f * _e1012) + (_e720 * 50f)))))))) * (0.5f + (0.35f * _e747))))) * ((0.35f + ((1.6f * _e1033) * _e1035)) + (0.3f * _e1038))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + ((_e1044 / vec3((max(max(_e1048, _e1052), _e1057) + 0.001f))) * 0.6f)), vec3((0.3f * _e747)))) * (0.3f + (0.7f * smoothstep(0.0005f, 0.0045f, _e714))));
let _e1072 = clWorld;
phi_4544_ = _e1071;
if (_e1072 > 0f) {
let _e1074 = clAng;
let _e1076 = clAng;
let _e1079 = f_1[2u];
let _e1081 = f_1[3u];
let _e1087 = S[2u];
let _e1090 = f_1[1u];
let _e1091 = S[2u];
param_88 = _e1071;
param_89 = _e1044;
param_90 = vec2<f32>(cos(_e1074), sin(_e1076));
param_91 = clamp(((0.2f * _e1079) + (0.95f * _e1081)), 0f, 1f);
param_92 = (clamp(((0.5f + ((0.7f * dot(_e750, vec2<f32>(-0.6459423f, 0.7633863f))) / _e1087)) + (0.3f * (1f - (_e1090 / _e1091)))), 0f, 1f) * smoothstep(0f, 0.012f, _e714));
param_93 = _e747;
let _e1099 = clStuff_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
let _e1105 = given.uOwn[2i];
let _e1108 = given.uOwn[3i];
phi_4544_ = (_e1099 * mix(1f, (0.35f + (0.65f * smoothstep(0.0005f, 0.005f, _e714))), max(_e1105, _e1108)));
}
let _e1113 = phi_4544_;
let _e1115 = given.uCue;
phi_4545_ = _e1113;
if ((_e698 == 0i) || (_e696 == 0i)) {
let _e1132 = f_1[3u];
phi_4545_ = (_e1113 + (((vec3<f32>(1f, 0.86f, 0.6f) * ((_e1115 * 0.5f) + ((2f * _e1115) * (1f - _e1115)))) * 0.9f) * (exp((_e714 * -166.66667f)) + ((0.25f * exp((_e714 * -25f))) * _e1132))));
}
let _e1138 = phi_4545_;
let _e1140 = given.uKeys;
let _e1142 = f_1[3u];
let _e1145 = f_1[1u];
let _e1152 = ((_e1138 + ((((vec3<f32>(1f, 0.95f, 0.85f) * _e1140) * smoothstep(0.8f, 0.95f, _e1142)) * exp((_e1145 * -7.142857f))) * 1.2f)) * _e950);
let _e1153 = clWorld;
if (_e1153 > 0f) {
let _e1155 = (*p_7);
param_94 = _e1155;
let _e1156 = clGround_f((&param_94));
let _e1159 = given.uOwn[2i];
phi_4553_ = (_e1152 + (_e1156 * (1f - (_e950 * mix(0.85f, 1f, max(_e1159, 0f))))));
} else {
phi_4553_ = (_e1152 + vec3<f32>(0.0012f, 0.0017f, 0.0027f));
}
let _e1168 = phi_4553_;
let _e1170 = given.uHits;
phi_4552_ = _e1168;
if (_e1170 > 0.01f) {
let _e1173 = given.uLoop;
let _e1176 = (fract((_e1173 + 0.06f)) * 4f);
let _e1177 = i32(_e1176);
let _e1186 = smoothstep(0.8f, 1f, fract(_e1176));
let _e1187 = (1f - _e1170);
phi_4554_ = _e1168;
phi_4551_ = 0i;
loop {
let _e1189 = phi_4554_;
let _e1191 = phi_4551_;
local_49 = _e1189;
if (_e1191 < 2i) {
if (_e1191 == 0i) {
phi_4555_ = (1f - _e1186);
} else {
phi_4555_ = _e1186;
}
let _e1196 = phi_4555_;
let _e1197 = ((_e1177 - (i32(floor((f32(_e1177) / f32(4i)))) * 4i)) + _e1191);
let _e1204 = (_e1197 - (i32(floor((f32(_e1197) / f32(4i)))) * 4i));
let _e1206 = table_3[_e1204];
let _e1207 = (_e442 - _e1206);
let _e1208 = clWorld;
phi_4561_ = _e1189;
if (_e1208 > 0f) {
let _e1212 = (length(_e1207) - (0.5f * _e1187));
let _e1213 = clWorld;
let _e1226 = given.uKind[4i];
param_95 = _e1189;
let _e1227 = clBright_f((&param_95));
let _e1233 = given.uOwn[2i];
phi_4561_ = mix(_e1189, mix(((_e1189 * 1.8f) + vec3<f32>(0.03f, 0.03f, 0.03f)), (_e1226 * (0.25f + (0.55f * _e1227))), vec3((0.35f + (0.35f * max(_e1233, 0f))))), vec3((0.85f * (((_e1213 * _e1196) * clamp(_e1170, 0f, 1f)) * exp(((-(_e1212) * _e1212) * 60f))))));
}
let _e1243 = phi_4561_;
let _e1244 = (_e1196 < 0.01f);
phi_2436_ = _e1244;
if !(_e1244) {
phi_2436_ = (dot(_e1207, _e1207) > 0.12f);
}
let _e1249 = phi_2436_;
if _e1249 {
phi_4629_ = _e1243;
continue;
}
param_96 = _e1207;
param_97 = (40f + f32(_e1204));
let _e1252 = (*P_1);
param_98 = _e1252;
param_99 = 0.4f;
let _e1253 = clFan_f((&param_96), (&param_97), (&param_98), (&param_99));
hf = _e1253;
let _e1259 = hf[2u];
let _e1263 = hf[3u];
let _e1265 = hf[3u];
let _e1270 = hf[1u];
let _e1273 = hf[3u];
let _e1277 = hf[2u];
param_100 = ((240f + (130f * (_e1273 - 0.5f))) + (60f * _e1277));
let _e1280 = clHue_f((&param_100));
let _e1282 = hf[0u];
let _e1285 = hf[3u];
let _e1291 = given.uKind[4i];
let _e1304 = hf[1u];
phi_4629_ = (mix(_e1243, ((((_e1280 * (0.02f + _e1282)) * (0.3f + _e1285)) * 1.3f) * mix(vec3<f32>(1f, 1f, 1f), _e1291, vec3<f32>(0.2f, 0.2f, 0.2f))), vec3((((smoothstep(0f, 0.03f, (((0.05f + ((0.19f * _e1187) * (_e1170 + 1f))) * ((0.45f + (0.25f * _e1259)) + ((0.7f * _e1263) * _e1265))) - _e1270)) * 0.9f) * clamp((_e1170 * 1.4f), 0f, 1f)) * _e1196))) + ((((vec3<f32>(1f, 0.9f, 0.7f) * _e1196) * _e1170) * 1.5f) * exp((_e1304 * -83.333336f))));
continue;
} else {
break;
}
continuing {
let _e1311 = phi_4629_;
phi_4554_ = _e1311;
phi_4551_ = (_e1191 + 1i);
}
}
let _e1459 = local_49;
phi_4552_ = _e1459;
}
let _e1314 = phi_4552_;
return _e1314;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_101: vec2<f32>;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: vec3<f32>;
var phi_4816_: f32;
var phi_4824_: f32;
var phi_4818_: vec3<f32>;
var phi_4817_: vec3<f32>;
var phi_4826_: vec3<f32>;
let _e387 = given.uRes[1u];
clPx = (1f / _e387);
let _e390 = given.uLoop;
let _e393 = given.uTravel;
let _e398 = given.uVar;
let _e400 = ((((1.5707964f * _e390) + (0.012f * _e393)) + 0.35f) + (0.35f * _e398));
let _e403 = given.uOwn[0i];
let _e406 = given.uOwn[1i];
let _e409 = given.uOwn[2i];
let _e412 = given.uOwn[3i];
let _e413 = vec4<f32>(_e403, _e406, _e409, _e412);
let _e416 = given.uOwn[4i];
let _e419 = given.uOwn[5i];
let _e422 = given.uOwn[6i];
let _e425 = given.uOwn[7i];
let _e426 = vec4<f32>(_e416, _e419, _e422, _e425);
clWorld = clamp((2f * (dot(_e413, _e413) + dot(_e426, _e426))), 0f, 1f);
clFat = ((1f + (1.5f * max(-(_e422), 0f))) + (0.6f * max(_e419, 0f)));
let _e439 = (*p_8);
phi_4816_ = 0f;
if (_e416 > 0f) {
let _e442 = (*p_8)[1u];
let _e443 = (0.24f - _e442);
let _e444 = max(_e443, 0.03f);
let _e447 = (*p_8)[0u];
let _e453 = (*p_8);
(*p_8) = mix(_e453, vec2<f32>(((_e447 * (1f / _e444)) * 0.6f), ((0.55f / _e444) - 0.95f)), vec2((_e416 * _e416)));
let _e462 = clPx;
clPx = (_e462 * mix(1f, (0.9f / _e444), _e416));
phi_4816_ = (_e416 * (1f - smoothstep(0f, 0.2f, _e443)));
}
let _e465 = phi_4816_;
phi_4824_ = 1f;
if (_e416 < 0f) {
let _e467 = (*p_8);
let _e468 = length(_e467);
let _e469 = (_e468 * 2.2222223f);
let _e472 = -(_e416);
let _e478 = (*p_8);
(*p_8) = (_e478 * mix(1f, (0.8f + ((_e468 * 0.7777778f) * _e469)), _e472));
phi_4824_ = mix(1f, (1f - smoothstep(0.985f, 1f, _e469)), _e472);
}
let _e481 = phi_4824_;
phi_4818_ = vec3<f32>(0f, 0f, 0f);
if (_e398 < 0.5f) {
let _e483 = (*p_8);
param_101 = _e483;
param_102 = _e400;
let _e484 = clFilm_f((&param_101), (&param_102));
phi_4818_ = _e484;
}
let _e486 = phi_4818_;
phi_4817_ = _e486;
if (_e398 >= 0.5f) {
let _e488 = (*p_8);
param_103 = _e488;
param_104 = _e400;
let _e489 = clNeedles_f((&param_103), (&param_104));
phi_4817_ = _e489;
}
let _e491 = phi_4817_;
(*p_8) = _e439;
phi_4826_ = _e491;
if (_e465 > 0f) {
let _e493 = (*p_8);
param_105 = _e493;
let _e494 = clGround_f((&param_105));
let _e498 = given.uKind[1i];
let _e501 = (*p_8)[1u];
let _e503 = max((_e501 - 0.24f), 0f);
phi_4826_ = mix(_e491, mix((_e494 * 1.2f), ((_e498 * _e498) * (0.06f + (0.5f * exp((_e503 * -8f))))), vec3((0.8f * (1f - max(_e409, 0f))))), vec3(_e465));
}
let _e518 = phi_4826_;
let _e520 = (*p_8);
let _e521 = (_e520 - vec2<f32>(-0.12f, 0.08f));
let _e522 = dot(_e521, _e521);
let _e531 = given.uTone;
param_106 = ((((_e518 * _e481) * (1.15f - ((0.62f * _e522) / (1f + (0.5f * _e522))))) * 1.9f) * (0.85f + (0.3f * _e531)));
let _e535 = screenOf_f((&param_106));
return _e535;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_107: f32;
var phi_4827_: f32;
let _e382 = given.uStand[0u];
param_107 = _e382;
let _e383 = rot_f((&param_107));
let _e384 = (*p_9);
(*p_9) = (_e383 * _e384);
let _e388 = given.uBend[0u];
if (_e388 > 1.5f) {
let _e390 = (6.2831855f / _e388);
let _e391 = (*p_9);
let _e392 = length(_e391);
if (_e392 > 0.00001f) {
let _e395 = (*p_9)[1u];
let _e397 = (*p_9)[0u];
phi_4827_ = atan2(_e395, _e397);
} else {
phi_4827_ = 0f;
}
let _e400 = phi_4827_;
let _e407 = abs(((_e400 - (floor((_e400 / _e390)) * _e390)) - (3.1415927f / _e388)));
(*p_9) = (vec2<f32>(cos(_e407), sin(_e407)) * _e392);
}
let _e414 = given.uBend[1u];
let _e416 = (*p_9);
let _e417 = (*p_9);
let _e422 = (*p_9);
(*p_9) = (_e422 * max(0.2f, (1f + ((0.55f * _e414) * dot(_e416, _e417)))));
let _e426 = given.uBend[2u];
let _e429 = (*p_9)[1u];
let _e432 = given.uTime;
let _e436 = (*p_9)[1u];
let _e444 = (*p_9)[0u];
let _e449 = (*p_9)[0u];
let _e458 = (*p_9);
(*p_9) = (_e458 + (vec2<f32>((sin(((_e429 * 9f) + (_e432 * 0.53f))) + (0.6f * sin(((_e436 * 21f) - (_e432 * 0.71f))))), (sin(((_e444 * 8f) - (_e432 * 0.47f))) + (0.6f * sin(((_e449 * 19f) + (_e432 * 0.67f)))))) * (0.02f * _e426)));
let _e460 = (*p_9);
let _e463 = given.uStand[3u];
let _e467 = given.uStand;
return ((_e460 / vec2(_e463)) + _e467.yz);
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
var phi_4461_: vec2<f32>;
var phi_4462_: vec3<f32>;
let _e387 = gl_FragCoord_1[0u];
let _e390 = given.uRes[1u];
let _e392 = gl_FragCoord_1[1u];
let _e394 = gl_FragCoord_1;
let _e399 = vec4<f32>(_e387, (_e390 - _e392), _e394.z, _e394.w).xy;
let _e401 = given.uRes;
let _e405 = ((_e399 - (_e401 * 0.5f)) / vec2(_e390));
let _e407 = given.uSize;
let _e410 = (_e405 / vec2((0.5f + _e407)));
let _e412 = given.uWorld;
let _e413 = (_e412 > 0.5f);
phi_4461_ = _e410;
if _e413 {
param_108 = _e410;
let _e414 = worldStand_f((&param_108));
phi_4461_ = _e414;
}
let _e416 = phi_4461_;
param_109 = _e416;
let _e417 = render_f((&param_109));
let _e418 = max(_e417, vec3<f32>(0f, 0f, 0f));
phi_4462_ = _e418;
if _e413 {
param_110 = _e418;
param_111 = _e405;
let _e419 = worldColour_f((&param_110), (&param_111));
phi_4462_ = _e419;
}
let _e421 = phi_4462_;
param_112 = _e421;
let _e423 = given.uHue;
param_113 = _e423;
let _e424 = hueShift_f((&param_112), (&param_113));
param_114 = _e424;
let _e425 = grade_f((&param_114));
let _e427 = given.uTime;
param_115 = (_e399 + vec2((fract(_e427) * 91.7f)));
let _e432 = hash21_f((&param_115));
let _e437 = clamp((_e425 + vec3(((_e432 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e437.x, _e437.y, _e437.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
