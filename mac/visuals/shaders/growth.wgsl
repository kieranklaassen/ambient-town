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
var<private> grWide: f32;
var<private> grK1_: vec3<f32>;
var<private> grK0_: vec3<f32>;
var<private> grK2_: vec3<f32>;
var<private> grAny: f32;
var<private> grK3_: vec3<f32>;
var<private> grK4_: vec3<f32>;
var<private> grFoot: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e392 = (*p);
(*p) = fract((_e392 * vec2<f32>(105.354f, 406.228f)));
let _e395 = (*p);
let _e396 = (*p);
let _e399 = (*p);
(*p) = (_e399 + vec2(dot(_e395, (_e396 + vec2<f32>(47.04f, 47.04f)))));
let _e403 = (*p)[0u];
let _e405 = (*p)[1u];
return fract((_e403 * _e405));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e392 = (*c);
let _e400 = (*c)[2u];
let _e404 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e392.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e404)) * _e400);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e394 = (*c_1);
let _e399 = (*c_1);
let _e405 = (*c_1)[2u];
let _e407 = (*c_1)[1u];
let _e410 = mix(vec4<f32>(_e394.z, _e394.y, -1f, 0.6666667f), vec4<f32>(_e399.y, _e399.z, 0f, -0.33333334f), vec4(step(_e405, _e407)));
q = _e410;
let _e413 = (*c_1)[0u];
let _e418 = (*c_1)[0u];
let _e423 = q[0u];
let _e424 = (*c_1)[0u];
r = mix(vec4<f32>(_e410.x, _e410.y, _e410.w, _e413), vec4<f32>(_e418, _e410.y, _e410.z, _e410.x), vec4(step(_e423, _e424)));
let _e429 = r[0u];
let _e431 = r[3u];
let _e433 = r[1u];
let _e435 = (_e429 - min(_e431, _e433));
let _e437 = r[2u];
let _e438 = r[3u];
let _e439 = r[1u];
let _e446 = r[0u];
let _e449 = r[0u];
return vec3<f32>(abs((_e437 + ((_e438 - _e439) / ((6f * _e435) + 0.000001f)))), (_e435 / (_e446 + 0.000001f)), _e449);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5374_: bool;
let _e396 = given.uCalm;
let _e397 = (_e396 <= 0f);
phi_5374_ = _e397;
if _e397 {
let _e399 = given.uPull;
phi_5374_ = (_e399 <= 0f);
}
let _e402 = phi_5374_;
if _e402 {
let _e403 = (*c_2);
return _e403;
}
let _e404 = (*c_2);
param = _e404;
let _e405 = gradeToHsv_f((&param));
h = _e405;
let _e407 = given.uArcMid;
let _e409 = given.uArcWide;
let _e411 = h[0u];
let _e419 = h[1u];
let _e422 = h[2u];
param_1 = vec3<f32>(fract((_e407 + (_e409 * sin((6.2831855f * (_e411 - 0.32f)))))), (_e419 * 0.9f), _e422);
let _e424 = gradeToRgb_f((&param_1));
let _e425 = (*c_2);
let _e427 = given.uPull;
(*c_2) = mix(_e425, _e424, vec3(_e427));
let _e430 = (*c_2);
let _e432 = (*c_2);
(*c_2) = mix(_e432, vec3(dot(_e430, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e396));
let _e436 = min(_e396, 0.5f);
let _e437 = (*c_2);
return ((_e437 * (1f - (0.2f * _e436))) + vec3((0.024f * _e436)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e393 = (*turn);
let _e394 = (_e393 * 6.2831855f);
let _e395 = cos(_e394);
let _e396 = (*c_3);
let _e398 = (*c_3);
let _e403 = (*c_3);
return (((_e396 * _e395) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e398) * sin(_e394))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e403)) * (1f - _e395)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e392 = (*c_4);
return dot(_e392, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5735_: f32;
var phi_5736_: vec3<f32>;
var phi_5737_: f32;
let _e396 = (*c_5);
let _e400 = given.uTouch[0u];
(*c_5) = (min(_e396, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e400)));
let _e404 = (*c_5);
let _e407 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e404, vec3((1f + (select(1.1f, 0.7f, (_e407 < 0f)) * _e407)))), vec3<f32>(0f, 0f, 0f));
let _e415 = (*c_5);
param_2 = _e415;
let _e416 = worldLight_f((&param_2));
let _e419 = given.uTouch[3u];
phi_5735_ = _e416;
if (_e419 > 0f) {
let _e421 = (*c_5);
(*c_5) = max((_e421 + vec3((_e419 * (1f - (2f * min(_e416, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e429 = (*c_5);
param_3 = _e429;
let _e430 = worldLight_f((&param_3));
phi_5735_ = _e430;
}
let _e432 = phi_5735_;
let _e434 = given.uToned;
if (_e434 > 0f) {
let _e436 = clamp(_e432, 0f, 1f);
if (_e436 < 0.5f) {
let _e440 = given.uTones[0i];
let _e443 = given.uTones[1i];
phi_5736_ = mix(_e440, _e443, vec3(smoothstep(0f, 0.5f, _e436)));
} else {
let _e449 = given.uTones[1i];
let _e452 = given.uTones[2i];
phi_5736_ = mix(_e449, _e452, vec3(smoothstep(0.5f, 1f, _e436)));
}
let _e457 = phi_5736_;
let _e458 = (*c_5);
(*c_5) = mix(_e458, _e457, vec3(_e434));
}
let _e461 = (*c_5);
param_4 = _e461;
let _e462 = worldLight_f((&param_4));
let _e464 = (*c_5);
let _e467 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e462), _e464, vec3((1f + (select(1.2f, 1f, (_e467 < 0f)) * _e467)))), vec3<f32>(0f, 0f, 0f));
let _e477 = given.uMist[3u];
if (_e477 > 0f) {
let _e480 = (*p_1)[1u];
let _e482 = clamp((0.5f + _e480), 0f, 1f);
let _e484 = given.uMistFrom;
if (_e484 < 0f) {
phi_5737_ = mix(1f, (1f - _e482), -(_e484));
} else {
phi_5737_ = mix(1f, _e482, _e484);
}
let _e491 = phi_5737_;
let _e492 = (*c_5);
let _e494 = given.uMist;
(*c_5) = mix(_e492, _e494.xyz, vec3(clamp((_e477 * mix(1f, (1.4f * _e491), abs(_e484))), 0f, 1f)));
}
let _e503 = (*c_5);
let _e505 = given.uEdge;
let _e506 = (*p_1);
return (_e503 * (1f - (_e505 * smoothstep(0.3f, 1.05f, length((_e506 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e394 = (*p_2);
param_5 = _e394;
let _e395 = hash21_f((&param_5));
let _e396 = (*p_2);
param_6 = ((_e396 + vec2(_e395)) + vec2<f32>(17.3f, 17.3f));
let _e400 = hash21_f((&param_6));
return vec2<f32>(_e395, _e400);
}
fn grCrack_f(c_6: ptr<function, vec2<f32>>) -> f32 {
var param_7: vec2<f32>;
var phi_5688_: f32;
var phi_5687_: f32;
var phi_5686_: i32;
var phi_5692_: f32;
var phi_5691_: f32;
var phi_5689_: i32;
var phi_5696_: f32;
var phi_5695_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
let _e393 = (*c_6);
let _e395 = (*c_6);
phi_5688_ = 8f;
phi_5687_ = 8f;
phi_5686_ = -1i;
loop {
let _e398 = phi_5688_;
let _e400 = phi_5687_;
let _e402 = phi_5686_;
local = _e400;
local_1 = _e398;
if (_e402 <= 1i) {
phi_5692_ = _e400;
phi_5691_ = _e398;
phi_5689_ = -1i;
loop {
let _e405 = phi_5692_;
let _e407 = phi_5691_;
let _e409 = phi_5689_;
local_2 = _e407;
local_3 = _e405;
if (_e409 <= 1i) {
let _e413 = vec2<f32>(f32(_e409), f32(_e402));
param_7 = (floor(_e393) + _e413);
let _e416 = hash22_f((&param_7));
let _e419 = (((_e413 + vec2<f32>(0.15f, 0.15f)) + (_e416 * 0.7f)) - fract(_e395));
let _e420 = dot(_e419, _e419);
if (_e420 < _e407) {
phi_5696_ = _e407;
phi_5695_ = _e420;
} else {
phi_5696_ = min(_e405, _e420);
phi_5695_ = _e407;
}
let _e424 = phi_5696_;
let _e426 = phi_5695_;
local_4 = _e424;
local_5 = _e426;
continue;
} else {
break;
}
continuing {
let _e445 = local_4;
phi_5692_ = _e445;
let _e448 = local_5;
phi_5691_ = _e448;
phi_5689_ = (_e409 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e438 = local_2;
phi_5688_ = _e438;
let _e441 = local_3;
phi_5687_ = _e441;
phi_5686_ = (_e402 + 1i);
}
}
let _e430 = local;
let _e433 = local_1;
return (sqrt(_e430) - sqrt(_e433));
}
fn grSq_f(x: ptr<function, f32>) -> f32 {
let _e392 = (*x);
let _e393 = (*x);
return (_e392 * _e393);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_344_: bool;
var phi_351_: bool;
var phi_358_: bool;
let _e393 = (*uv)[0u];
let _e394 = (_e393 < 0f);
phi_344_ = _e394;
if !(_e394) {
let _e396 = (*uv)[0u];
phi_344_ = (_e396 > 1f);
}
let _e399 = phi_344_;
phi_351_ = _e399;
if !(_e399) {
let _e402 = (*uv)[1u];
phi_351_ = (_e402 < 0f);
}
let _e405 = phi_351_;
phi_358_ = _e405;
if !(_e405) {
let _e408 = (*uv)[1u];
phi_358_ = (_e408 > 1f);
}
let _e411 = phi_358_;
if _e411 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e412 = (*uv);
let _e413 = textureSample(uMapT, uMapS, _e412);
return _e413;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e392 = (*a);
let _e393 = cos(_e392);
let _e394 = (*a);
let _e395 = sin(_e394);
return mat2x2<f32>(vec2<f32>(_e393, -(_e395)), vec2<f32>(_e395, _e393));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e397 = (*p_3);
let _e398 = floor(_e397);
let _e399 = (*p_3);
let _e400 = fract(_e399);
f = ((_e400 * _e400) * (vec2<f32>(3f, 3f) - (_e400 * 2f)));
param_8 = _e398;
let _e405 = hash21_f((&param_8));
param_9 = (_e398 + vec2<f32>(1f, 0f));
let _e407 = hash21_f((&param_9));
let _e409 = f[0u];
param_10 = (_e398 + vec2<f32>(0f, 1f));
let _e412 = hash21_f((&param_10));
param_11 = (_e398 + vec2<f32>(1f, 1f));
let _e414 = hash21_f((&param_11));
let _e415 = f[0u];
let _e418 = f[1u];
return mix(mix(_e405, _e407, _e409), mix(_e412, _e414, _e415), _e418);
}
fn grLand_f(P: ptr<function, vec2<f32>>, reach: ptr<function, f32>) -> f32 {
var rel: vec2<f32>;
var c_7: vec2<f32>;
var param_12: vec2<f32>;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var phi_5697_: f32;
var phi_5703_: f32;
var phi_5705_: f32;
var phi_5704_: f32;
var phi_5706_: f32;
let _e402 = (*P);
let _e403 = (_e402 - vec2<f32>(0f, -2.5f));
rel = _e403;
let _e404 = length(_e403);
let _e406 = rel[0u];
let _e408 = rel[1u];
let _e409 = atan2(_e406, _e408);
let _e412 = (*reach);
let _e414 = (*reach);
let _e417 = (smoothstep(1f, 0.45f, abs(_e409)) * smoothstep((_e412 + 2f), (_e414 - 2f), _e404));
let _e419 = given.uTime;
let _e423 = given.uOwn[6i];
let _e424 = (_e423 > 0f);
phi_5697_ = _e417;
if _e424 {
let _e425 = (*reach);
let _e427 = (*reach);
phi_5697_ = mix(_e417, smoothstep((_e425 + 6f), _e427, _e404), _e423);
}
let _e431 = phi_5697_;
let _e432 = (_e423 < 0f);
phi_5703_ = _e431;
if _e432 {
let _e439 = (*reach);
let _e441 = (*reach);
phi_5703_ = mix(_e431, (smoothstep(0.42f, 0.1f, abs((_e409 + (0.16f * sin((_e404 * 0.55f)))))) * smoothstep((_e439 + 2f), (_e441 - 2f), _e404)), -(_e423));
}
let _e448 = phi_5703_;
let _e450 = (_e404 * 0.55f);
c_7 = vec2<f32>((_e409 * 6f), _e450);
if _e424 {
let _e452 = c_7;
let _e453 = (*P);
c_7 = mix(_e452, ((_e453 * 0.62f) + vec2<f32>(1.7f, 1.7f)), vec2(_e423));
}
if _e432 {
let _e459 = c_7[0u];
c_7[0u] = mix(_e459, ((_e409 * 3.4f) + (1.1f * sin(_e450))), -(_e423));
}
let _e468 = given.uOwn[0i];
if (_e468 != 0f) {
let _e472 = c_7;
c_7 = (_e472 * exp2((_e468 * 0.8f)));
}
let _e476 = given.uOwn[2i];
if (_e476 > 0f) {
let _e480 = c_7[1u];
let _e484 = c_7[0u];
let _e489 = c_7[0u];
let _e491 = c_7[1u];
let _e498 = c_7;
c_7 = (_e498 + (vec2<f32>(sin((((_e480 * 2.3f) + 1f) + sin((_e484 * 0.9f)))), (0.8f * sin(((_e489 * 2f) + (0.5f * _e491))))) * (_e476 * 0.75f)));
}
let _e501 = c_7[1u];
let _e504 = c_7[0u];
let _e510 = c_7[0u];
let _e512 = c_7[1u];
let _e521 = c_7;
let _e522 = (_e521 + (vec2<f32>(sin(((_e501 * 1.7f) + (0.6f * sin((_e504 * 1.3f))))), sin((((_e510 * 1.9f) + (0.7f * sin((_e512 * 1.1f)))) + 2f))) * 0.4f));
c_7 = _e522;
let _e523 = (_e419 * -0.006f);
let _e524 = vec2<f32>(3.7f, _e523);
param_12 = (_e522 + _e524);
let _e526 = noise_f((&param_12));
let _e529 = (abs((_e526 - 0.5f)) * 2f);
param_13 = 0.5f;
let _e530 = rot_f((&param_13));
let _e531 = c_7;
param_14 = (((_e530 * _e531) * 2.6f) + vec2<f32>(17.1f, (_e419 * -0.0096f)));
let _e537 = noise_f((&param_14));
let _e540 = (abs((_e537 - 0.5f)) * 2f);
param_15 = 1.1f;
let _e541 = rot_f((&param_15));
let _e542 = c_7;
param_16 = (((_e541 * _e542) * 6.4f) + vec2<f32>(41.3f, (_e419 * -0.014400001f)));
let _e548 = noise_f((&param_16));
phi_5705_ = _e540;
phi_5704_ = _e529;
if (_e476 < 0f) {
let _e553 = c_7;
param_17 = ((_e553 * 0.9f) + _e524);
let _e556 = grCrack_f((&param_17));
let _e558 = -(_e476);
let _e560 = c_7;
param_18 = ((_e560 * 2.3f) + vec2<f32>(17.1f, _e523));
let _e564 = grCrack_f((&param_18));
phi_5705_ = mix(_e540, (1.3f * _e564), _e558);
phi_5704_ = mix(_e529, (1.25f * _e556), _e558);
}
let _e568 = phi_5705_;
let _e570 = phi_5704_;
let _e572 = grFoot;
let _e574 = (smoothstep(4.5f, 7.5f, _e404) * smoothstep(0.2f, 0.05f, _e572));
let _e576 = grFoot;
let _e578 = (smoothstep(7f, 11f, _e404) * smoothstep(0.07f, 0.02f, _e576));
let _e580 = (0.04f * (1f - _e448));
let _e602 = min(min(((_e570 + _e580) / ((0.2f * _e448) + 0.001f)), (((_e568 + _e580) + (0.04f * (1f - _e574))) / (((0.17f * _e448) * _e574) + 0.001f))), ((((abs((_e548 - 0.5f)) * 2f) + _e580) + (0.04f * (1f - _e578))) / (((0.14f * _e448) * _e578) + 0.001f)));
let _e605 = given.uOwn[5i];
phi_5706_ = _e602;
if (_e605 < 0f) {
phi_5706_ = (_e602 * (1f + (0.62f * _e605)));
}
let _e611 = phi_5706_;
return _e611;
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_19: vec2<f32>;
var param_20: f32;
var phi_5549_: f32;
var phi_5548_: f32;
var phi_5547_: i32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
phi_5549_ = 0.5f;
phi_5548_ = 0f;
phi_5547_ = 0i;
loop {
let _e395 = phi_5549_;
let _e397 = phi_5548_;
let _e399 = phi_5547_;
local_6 = _e397;
if (_e399 < 5i) {
let _e401 = (*p_4);
param_19 = _e401;
let _e402 = noise_f((&param_19));
param_20 = 0.5f;
let _e405 = rot_f((&param_20));
let _e406 = (*p_4);
(*p_4) = (((_e405 * _e406) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_7 = (_e395 * 0.5f);
local_8 = (_e397 + (_e395 * _e402));
continue;
} else {
break;
}
continuing {
let _e416 = local_7;
phi_5549_ = _e416;
let _e419 = local_8;
phi_5548_ = _e419;
phi_5547_ = (_e399 + 1i);
}
}
let _e413 = local_6;
return _e413;
}
fn grRange_f(sk: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, toSun: ptr<function, f32>, pale: ptr<function, f32>) -> vec3<f32> {
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var phi_5707_: i32;
let _e398 = (*rd)[0u];
let _e400 = (*rd)[2u];
let _e402 = (_e398 / max(_e400, 0.2f));
phi_5707_ = 0i;
loop {
let _e404 = phi_5707_;
if (_e404 < 3i) {
let _e406 = f32(_e404);
let _e411 = given.uOwn[7i];
param_21 = vec2<f32>((((_e402 * (2.2f + (1.3f * _e406))) + (7f * _e406)) + 2f), (3f * _e406));
let _e421 = fbm_f((&param_21));
let _e423 = (((0.34f - (0.11f * _e406)) * _e411) * (0.2f + _e421));
let _e427 = (*rd)[1u];
let _e430 = (*rd)[1u];
let _e435 = (*rd)[1u];
param_22 = vec2<f32>((((_e402 * 14f) + (_e430 * 40f)) + (9f * _e406)), ((_e435 * 26f) - (_e402 * 9f)));
let _e440 = noise_f((&param_22));
let _e441 = grK0_;
let _e442 = grK1_;
let _e448 = (*toSun);
let _e452 = grK2_;
let _e454 = (2f - _e406);
let _e456 = (*toSun);
let _e462 = given.uKind[0i];
let _e471 = (*pale);
let _e474 = (*sk);
let _e475 = (*sk);
let _e477 = (*rd)[1u];
(*sk) = mix(_e474, mix(mix((((mix(_e441, _e442, vec3(_e440)) * mix(0.5f, 0.14f, (_e406 * 0.5f))) * (0.5f + (0.7f * _e448))) + (((_e452 * 0.12f) * _e454) * (0.3f + _e456))), (mix(vec3<f32>(1.2f, 1.2f, 1.2f), (_e462 * 0.8f), vec3((0.4f + (0.2f * _e406)))) * (0.75f + (0.35f * _e440))), vec3(_e471)), _e475, vec3(((0.2f * _e454) * smoothstep(0.06f, 0f, _e477)))), vec3(smoothstep((_e423 + 0.003f), (_e423 - 0.003f), _e427)));
continue;
} else {
break;
}
continuing {
phi_5707_ = (_e404 + 1i);
}
}
let _e485 = (*sk);
return _e485;
}
fn grSky_f(y: ptr<function, f32>, toSun_1: ptr<function, f32>) -> vec3<f32> {
var phi_5681_: vec3<f32>;
var phi_5684_: vec3<f32>;
var phi_5685_: vec3<f32>;
let _e393 = (*y);
let _e397 = (*y);
let _e401 = (*y);
let _e405 = (*toSun_1);
let _e409 = (*toSun_1);
let _e412 = (*y);
let _e418 = ((mix(mix(mix(vec3<f32>(0.85f, 0.33f, 0.07f), vec3<f32>(0.42f, 0.12f, 0.2f), vec3(smoothstep(0f, 0.08f, _e393))), vec3<f32>(0.09f, 0.06f, 0.2f), vec3(smoothstep(0.04f, 0.2f, _e397))), vec3<f32>(0.01f, 0.025f, 0.08f), vec3(smoothstep(0.14f, 0.5f, _e401))) * (0.25f + (0.75f * _e405))) + (((vec3<f32>(1f, 0.72f, 0.36f) * pow(_e409, 6f)) * exp((_e412 * -14f))) * 1.1f));
let _e419 = grAny;
phi_5685_ = _e418;
if (_e419 > 0f) {
let _e421 = grK2_;
let _e422 = grK1_;
let _e424 = (*y);
let _e428 = grK0_;
let _e430 = (*y);
let _e434 = (*toSun_1);
let _e438 = grK4_;
let _e439 = (*toSun_1);
let _e442 = (*y);
let _e448 = ((mix(mix(_e421, (_e422 * 0.7f), vec3(smoothstep(0f, 0.1f, _e424))), (_e428 * 0.35f), vec3(smoothstep(0.05f, 0.42f, _e430))) * (0.35f + (0.65f * _e434))) + (((_e438 * pow(_e439, 6f)) * exp((_e442 * -14f))) * 0.9f));
let _e451 = given.uOwn[3i];
phi_5681_ = _e448;
if (_e451 < 0f) {
phi_5681_ = (_e448 * (1f + (0.94f * _e451)));
}
let _e457 = phi_5681_;
phi_5684_ = _e457;
if (_e451 > 0f) {
let _e461 = given.uKind[2i];
let _e466 = given.uKind[0i];
let _e469 = (*y);
phi_5684_ = mix(_e457, mix((mix(vec3<f32>(1f, 0.98f, 0.95f), _e461, vec3<f32>(0.25f, 0.25f, 0.25f)) * 1.6f), (mix(vec3<f32>(1f, 1f, 1f), _e466, vec3<f32>(0.55f, 0.55f, 0.55f)) * 1f), vec3(smoothstep(0f, 0.45f, _e469))), vec3(_e451));
}
let _e476 = phi_5684_;
let _e477 = grAny;
phi_5685_ = mix(_e418, _e476, vec3(_e477));
}
let _e481 = phi_5685_;
return _e481;
}
fn grDelta_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_1: vec3<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var st: vec2<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var P_1: vec2<f32>;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var rel_1: vec2<f32>;
var m: vec4<f32>;
var param_45: vec2<f32>;
var param_46: f32;
var nrm: vec3<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: f32;
var hs: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var phi_5708_: f32;
var phi_5710_: f32;
var phi_5729_: vec3<f32>;
var phi_5730_: vec3<f32>;
var phi_5731_: vec3<f32>;
var phi_5733_: vec3<f32>;
var phi_5732_: vec3<f32>;
var phi_5712_: vec3<f32>;
var phi_5714_: vec3<f32>;
var phi_5715_: vec3<f32>;
var phi_5716_: vec3<f32>;
var phi_5717_: vec3<f32>;
var phi_5726_: vec3<f32>;
var phi_5727_: vec3<f32>;
var phi_5728_: vec3<f32>;
let _e443 = (*p_5)[0u];
let _e445 = (*p_5)[1u];
rd_1 = normalize(vec3<f32>(_e443, _e445, 1.3f));
let _e450 = given.uOwn[1i];
let _e451 = (_e450 > 0f);
phi_5708_ = 1.6f;
if _e451 {
phi_5708_ = (1.6f + (5.2f * _e450));
}
let _e455 = phi_5708_;
phi_5710_ = _e455;
if (_e450 < 0f) {
phi_5710_ = (_e455 + (0.85f * _e450));
}
let _e460 = phi_5710_;
param_23 = ((-0.22f - (1.12f * max(_e450, 0f))) + (0.1f * max(-(_e450), 0f)));
let _e468 = rot_f((&param_23));
let _e469 = rd_1;
let _e471 = (_e468 * _e469.yz);
rd_1[1u] = _e471.x;
rd_1[2u] = _e471.y;
let _e478 = given.uOwn[3i];
let _e479 = max(_e478, 0f);
let _e481 = max(-(_e478), 0f);
let _e484 = given.uOwn[4i];
let _e485 = max(_e484, 0f);
let _e487 = max(-(_e484), 0f);
let _e489 = rd_1[0u];
let _e490 = rd_1[2u];
let _e493 = normalize(vec2<f32>(0.28722933f, 0.9574311f));
let _e496 = pow(clamp(dot(normalize(vec2<f32>(_e489, _e490)), _e493), 0f, 1f), 5f);
let _e498 = given.uLevel;
let _e499 = smoothstep(0.3f, 1f, _e498);
let _e501 = (0.4f + (0.5f * _e499));
let _e502 = rd_1[1u];
if (_e502 > 0f) {
let _e504 = rd_1[1u];
param_24 = _e504;
param_25 = _e496;
let _e505 = grSky_f((&param_24), (&param_25));
let _e506 = rd_1[0u];
let _e509 = given.uTime;
let _e512 = rd_1[1u];
param_26 = vec2<f32>(((_e506 * 2.5f) + (_e509 * 0.004f)), (_e512 * 34f));
let _e515 = noise_f((&param_26));
let _e516 = rd_1[0u];
let _e519 = rd_1[1u];
param_27 = vec2<f32>(((_e516 * 7f) + 3f), ((_e519 * 60f) + 5f));
let _e523 = noise_f((&param_27));
let _e526 = rd_1[1u];
let _e528 = (smoothstep(0.22f, 0.5f, (_e515 * _e523)) * smoothstep(0f, 0.05f, _e526));
let _e531 = rd_1[1u];
let _e538 = mix(_e505, ((_e505 * 0.55f) + ((vec3<f32>(0.225f, 0.0875f, 0.03f) * _e496) * exp((_e531 * -9f)))), vec3(_e528));
let _e539 = grAny;
phi_5732_ = _e538;
if (_e539 > 0f) {
phi_5729_ = _e538;
if (_e481 > 0f) {
let _e542 = rd_1;
let _e544 = rd_1[2u];
let _e548 = ((_e542.xy / vec2(max(_e544, 0.2f))) * 34f);
param_28 = floor(_e548);
let _e550 = hash22_f((&param_28));
st = _e550;
let _e551 = rd_1[1u];
param_29 = _e551;
param_30 = _e496;
let _e552 = grSky_f((&param_29), (&param_30));
let _e554 = st[0u];
phi_5729_ = mix(_e538, (_e552 + vec3(((pow(_e554, 16f) * smoothstep(0.1f, 0f, length(((fract(_e548) - vec2<f32>(0.5f, 0.5f)) - ((_e550 - vec2<f32>(0.5f, 0.5f)) * 0.6f))))) * 2f))), vec3(_e481));
}
let _e570 = phi_5729_;
phi_5730_ = _e570;
if (_e479 > 0f) {
let _e572 = rd_1[1u];
param_31 = _e572;
param_32 = _e496;
let _e573 = grSky_f((&param_31), (&param_32));
phi_5730_ = mix(_e570, (mix(_e573, vec3<f32>(1.7f, 1.7f, 1.7f), vec3((0.5f * _e528))) / vec3(_e501)), vec3(_e479));
}
let _e582 = phi_5730_;
let _e585 = given.uOwn[7i];
phi_5731_ = _e582;
if (_e585 > 0f) {
param_33 = _e582;
let _e587 = rd_1;
param_34 = _e587;
param_35 = _e496;
param_36 = _e479;
let _e588 = grRange_f((&param_33), (&param_34), (&param_35), (&param_36));
phi_5731_ = _e588;
}
let _e590 = phi_5731_;
phi_5733_ = _e590;
if (_e585 < 0f) {
param_37 = 0f;
param_38 = _e496;
let _e592 = grSky_f((&param_37), (&param_38));
let _e595 = rd_1[1u];
phi_5733_ = mix(_e590, (_e592 * 1.1f), vec3(((-(_e585) * exp((_e595 * -9f))) * 0.9f)));
}
let _e604 = phi_5733_;
phi_5732_ = _e604;
}
let _e606 = phi_5732_;
return (_e606 * _e501);
}
let _e608 = grAny;
if (_e608 > 0f) {
let _e610 = rd_1[1u];
rd_1[1u] = min(_e610, -0.0001f);
}
let _e612 = rd_1[1u];
let _e614 = (_e460 / -(_e612));
let _e615 = rd_1;
let _e619 = given.uTime;
P_1 = ((_e615.xz * _e614) + vec2<f32>((0.15f * sin((_e619 * 0.05f))), 0f));
if _e451 {
let _e627 = P_1[1u];
P_1[1u] = (_e627 + (4.2f * _e450));
}
let _e632 = given.uCue;
let _e634 = ((8.5f + (8f * _e499)) + (2f * _e632));
let _e639 = given.uRes[1u];
let _e641 = ((_e614 * _e614) / ((_e460 * 1.3f) * _e639));
let _e643 = max(0.012f, (_e641 * 0.6f));
grFoot = _e641;
let _e644 = P_1;
param_39 = _e644;
param_40 = _e634;
let _e645 = grLand_f((&param_39), (&param_40));
let _e646 = P_1;
param_41 = (_e646 + vec2<f32>(_e643, 0f));
param_42 = _e634;
let _e649 = grLand_f((&param_41), (&param_42));
let _e650 = P_1;
param_43 = (_e650 + vec2<f32>(0f, _e643));
param_44 = _e634;
let _e653 = grLand_f((&param_43), (&param_44));
let _e655 = P_1[1u];
let _e656 = smoothstep(15f, 22f, _e655);
let _e657 = (4f * _e641);
let _e662 = max(smoothstep((_e657 + 1.2f), (0.8f - _e657), _e645), _e656);
let _e663 = P_1;
let _e664 = (_e663 - vec2<f32>(0f, -2.5f));
rel_1 = _e664;
let _e665 = length(_e664);
let _e667 = rel_1[0u];
let _e669 = rel_1[1u];
let _e670 = atan2(_e667, _e669);
let _e671 = (_e665 - 4f);
let _e674 = sqrt(clamp((_e671 * 0.071428575f), 0f, 1f));
let _e676 = given.uLoop;
param_45 = vec2<f32>(fract((_e676 - (_e674 * 0.97f))), clamp((0.5f + (_e670 * 0.75f)), 0f, 1f));
let _e684 = piece_f((&param_45));
m = _e684;
let _e686 = m[3u];
if (_e686 > 0.004f) {
let _e689 = m[3u];
phi_5712_ = (pow((_e684.xyz / vec3(_e689)), vec3<f32>(1.4f, 1.4f, 1.4f)) * 1.3f);
} else {
phi_5712_ = vec3<f32>(0.5f, 0.5f, 0.5f);
}
let _e695 = phi_5712_;
let _e696 = m[3u];
let _e700 = (clamp((_e696 * 1.6f), 0f, 1f) * smoothstep(1f, 0.7f, _e674));
let _e702 = given.uHits;
let _e704 = clamp((_e702 * 1.3f), 0f, 1f);
param_46 = ((_e671 - ((1f - _e704) * 9f)) / (0.3f + (0.05f * _e665)));
let _e711 = grSq_f((&param_46));
let _e714 = (_e704 * exp(-(_e711)));
let _e716 = min(_e645, 2.6f);
let _e724 = normalize(vec3<f32>(-((min(_e649, 2.6f) - _e716)), (_e643 * 5f), -((min(_e653, 2.6f) - _e716))));
nrm = _e724;
let _e729 = smoothstep(5f, 1f, _e645);
let _e730 = P_1;
param_47 = (_e730 * 9f);
let _e732 = noise_f((&param_47));
let _e734 = smoothstep(0.08f, 0.01f, _e641);
let _e753 = given.uTravel;
param_48 = vec2<f32>((_e670 * 70f), ((_e665 * 2.5f) - (_e753 * 0.6f)));
let _e757 = noise_f((&param_48));
let _e759 = mix(0.5f, _e757, smoothstep(0.25f, 0.03f, _e641));
let _e760 = rd_1[1u];
param_49 = (-(_e760) * (0.45f + (0.3f * _e759)));
param_50 = _e496;
let _e765 = grSky_f((&param_49), (&param_50));
let _e772 = rd_1[1u];
let _e777 = given.uHigh;
let _e782 = (*p_5)[0u];
let _e788 = (_e619 * 0.02f);
param_51 = vec2<f32>(((_e782 * 5f) + (_e619 * 0.01f)), ((log(_e614) * 16f) - _e788));
let _e791 = noise_f((&param_51));
let _e795 = (((_e765 * _e501) + (((((((vec3<f32>(1f, 0.75f, 0.4f) * _e496) * _e496) * _e759) * _e759) * _e759) * exp((_e772 * 6f))) * (0.5f + (1.2f * _e777)))) * (0.9f + ((0.2f * _e791) * _e656)));
let _e796 = rd_1[1u];
let _e809 = (_e695 * _e695);
let _e810 = (_e809 * _e700);
let _e816 = ((_e810 * (0.3f + (1.3f * _e700))) * (1f - (0.7f * _e656)));
let _e821 = (0.6f * _e759);
let _e822 = (0.7f + _e821);
let _e827 = given.uKind[4i];
let _e834 = (((((_e795 * (0.5f + (0.5f * exp((_e796 * 4f))))) * (0.45f + (0.55f * smoothstep(1.1f, 0.3f, _e645)))) * (0.8f + (0.4f * _e759))) + ((_e816 * (0.35f + (0.65f * smoothstep(1.2f, 0.2f, _e645)))) * _e822)) + ((mix(vec3<f32>(1f, 0.7f, 0.4f), ((_e827 * _e827) * 2.5f), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e714) * (0.5f + _e821)));
let _e835 = vec3(_e662);
let _e839 = (((_e695 * _e700) * _e700) * 0.1f);
let _e842 = (1f - _e662);
let _e844 = (mix(((vec3<f32>(0.012f, 0.011f, 0.014f) * (0.4f + ((0.8f * _e732) * _e734))) + ((((((vec3<f32>(1f, 0.5f, 0.22f) * clamp((dot(_e724.xz, _e493) * 2.2f), 0f, 1f)) * 0.1f) * smoothstep(1.9f, 1.15f, _e645)) * (0.3f + (0.7f * _e496))) * _e501) + ((vec3<f32>(0.02f, 0.016f, 0.03f) * _e729) * _e501))), _e834, _e835) + ((_e839 * smoothstep(7f, 1f, _e645)) * _e842));
let _e845 = grAny;
phi_5727_ = _e844;
if (_e845 > 0f) {
let _e848 = nrm[0u];
let _e851 = nrm[2u];
let _e856 = clamp((0.5f + (2.6f * ((_e848 * -0.8f) + (_e851 * -0.1f)))), 0f, 1f);
let _e857 = P_1;
param_52 = (_e857 * 9f);
let _e859 = noise_f((&param_52));
let _e861 = P_1;
param_53 = (_e861 * 26f);
let _e863 = noise_f((&param_53));
let _e866 = mix(0.5f, ((_e859 * 0.6f) + (_e863 * 0.4f)), _e734);
let _e867 = grK2_;
let _e868 = grK0_;
let _e874 = (0.8f * _e866);
let _e880 = (_e816 * _e822);
let _e884 = (mix((((_e867 * (0.04f + (((0.3f * _e856) * _e856) * _e501))) * (0.55f + _e874)) * (1f - (0.5f * _e729))), _e834, _e835) + ((_e839 * _e729) * _e842));
phi_5714_ = _e884;
if (_e487 > 0f) {
let _e888 = (smoothstep(1.25f, 0.1f, _e645) * (1f - _e656));
let _e897 = given.uKind[0i];
let _e912 = grK4_;
phi_5714_ = mix(_e884, mix((((((_e867 * (0.1f + ((0.75f * _e856) * _e856))) * (0.5f + _e874)) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e897 * 0.4f)), vec3(_e888))) * (1f - ((0.7f * _e888) * (1f - _e856)))) + (((_e810 * _e888) * (0.25f + (0.5f * _e866))) + (((_e912 * _e714) * _e888) * 0.7f))), (_e867 * 0.4f), vec3(_e656)), vec3(_e487));
}
let _e924 = phi_5714_;
phi_5715_ = _e924;
if (_e485 > 0f) {
let _e926 = P_1;
param_54 = (_e926 * 1.6f);
let _e928 = grCrack_f((&param_54));
let _e929 = P_1;
param_55 = ((_e929 * 4.3f) + vec2<f32>(9f, 9f));
let _e932 = grCrack_f((&param_55));
let _e939 = (smoothstep((0.05f + (_e641 * 3f)), 0f, min(_e928, (1.6f * _e932))) * smoothstep(0.2f, 0.03f, _e641));
let _e942 = given.uKind[1i];
let _e963 = grK4_;
phi_5715_ = mix(_e924, mix((((mix(vec3<f32>(0.9f, 0.95f, 1f), _e942, vec3<f32>(0.25f, 0.25f, 0.25f)) * (0.4f + (0.75f * _e856))) * (0.85f + (0.3f * _e866))) * (0.5f + (0.7f * _e501))), (((mix(((_e868 * 0.35f) + vec3<f32>(0.02f, 0.02f, 0.02f)), _e795, vec3<f32>(0.35f, 0.35f, 0.35f)) + (_e880 * 0.8f)) + ((vec3<f32>(0.75f, 0.85f, 0.95f) * _e939) * (0.16f + (0.4f * _e700)))) + ((_e963 * _e714) * (0.4f + _e939))), _e835), vec3(_e485));
}
let _e972 = phi_5715_;
phi_5716_ = _e972;
if (_e479 > 0f) {
let _e976 = given.uKind[2i];
let _e986 = given.uKind[0i];
phi_5716_ = mix(_e972, ((mix(((mix(vec3<f32>(1.05f, 1f, 0.93f), _e976, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.75f + (0.6f * _e856))) * (0.93f + (0.12f * _e866))), ((mix(mix((mix(vec3<f32>(0.95f, 0.95f, 0.95f), _e986, vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.75f + (0.35f * _e759))), (mix(vec3<f32>(1f, 1f, 1f), _e986, vec3<f32>(0.4f, 0.4f, 0.4f)) * 1.2f), vec3(_e656)), (((vec3<f32>(0.15f, 0.15f, 0.15f) + _e695) * _e695) * 1.5f), vec3((clamp((_e700 * 1.1f), 0f, 1f) * (1f - _e656)))) * mix(vec3<f32>(1f, 1f, 1f), _e827, vec3(clamp(_e714, 0f, 1f)))) * (0.75f + (0.25f * smoothstep(1.1f, 0.6f, _e645)))), vec3((_e662 * (1f - (0.6f * _e487))))) / vec3(max(_e501, 0.3f))) * 0.62f), vec3(_e479));
}
let _e1024 = phi_5716_;
let _e1027 = given.uOwn[5i];
phi_5717_ = _e1024;
if (_e1027 > 0f) {
param_56 = 0.5f;
let _e1029 = rot_f((&param_56));
let _e1030 = P_1;
let _e1037 = (((_e1029 * _e1030) * 2f) + (sin((_e1030.yx * 3f)) * 0.25f));
param_57 = floor(_e1037);
let _e1039 = hash22_f((&param_57));
hs = _e1039;
let _e1044 = ((fract(_e1037) - vec2<f32>(0.5f, 0.5f)) - ((_e1039 - vec2<f32>(0.5f, 0.5f)) * 0.2f));
let _e1046 = hs[0u];
let _e1050 = (0.28f + (0.14f * fract((_e1046 * 17.3f))));
let _e1060 = (0.5f + (0.5f * dot((_e1044 / vec2(_e1050)), vec2<f32>(-0.8f, 0.4f))));
let _e1070 = grK2_;
let _e1072 = grK3_;
let _e1082 = P_1;
param_58 = (_e1082 * 14f);
let _e1084 = noise_f((&param_58));
let _e1087 = (((mix((_e1070 * 0.5f), _e1072, vec3((_e1060 * _e1060))) * (0.1f + (0.9f * _e1060))) * (0.35f + (0.6f * _e501))) * (0.6f + (0.7f * _e1084)));
phi_5717_ = mix(_e1024, mix(_e1087, ((_e1087 * 1.5f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(_e479)), vec3(((((smoothstep(1.35f, 2.1f, _e645) * (1f - _e656)) * smoothstep(0f, (0.12f + (_e641 * 4f)), max((1f - (dot(_e1044, _e1044) / (_e1050 * _e1050))), 0f))) * smoothstep(0.35f, 0.1f, _e641)) * _e1027)));
}
let _e1096 = phi_5717_;
phi_5726_ = _e1096;
if (_e481 > 0f) {
param_59 = ((abs((_e645 - 1f)) / max((length(vec2<f32>((_e649 - _e645), (_e653 - _e645))) / _e643), 0.6f)) / (0.012f + (_e641 * 0.9f)));
let _e1110 = grSq_f((&param_59));
let _e1112 = exp(-(_e1110));
let _e1113 = grK0_;
let _e1129 = grK4_;
phi_5726_ = mix(_e1096, ((((((mix((_e1113 * 0.8f), (_e809 * 1.6f), vec3(clamp((_e700 * 2f), 0f, 1f))) * (0.5f + (1.6f * _e700))) * _e1112) * (1f - _e656)) + ((_e880 * _e662) * 0.35f)) + ((_e1129 * _e714) * (_e1112 + (0.3f * _e662)))) + (_e795 * _e656)), vec3(_e481));
}
let _e1140 = phi_5726_;
let _e1141 = grAny;
phi_5727_ = mix(_e844, _e1140, vec3(_e1141));
}
let _e1145 = phi_5727_;
let _e1149 = (1f - exp((_e614 * -0.006f)));
param_60 = 0f;
param_61 = _e496;
let _e1150 = grSky_f((&param_60), (&param_61));
let _e1155 = mix(_e1145, ((_e1150 * _e501) * 0.7f), vec3((_e1149 * _e1149)));
let _e1158 = given.uOwn[7i];
phi_5728_ = _e1155;
if (_e1158 < 0f) {
let _e1161 = P_1[0u];
let _e1164 = P_1[1u];
param_62 = vec2<f32>(((_e1161 * 0.35f) + _e788), (_e1164 * 0.5f));
let _e1167 = noise_f((&param_62));
let _e1169 = P_1;
param_63 = ((_e1169 * 1.1f) - vec2((_e619 * 0.015f)));
let _e1174 = noise_f((&param_63));
let _e1176 = ((_e1167 * 0.6f) + (0.4f * _e1174));
param_64 = 0f;
param_65 = _e496;
let _e1177 = grSky_f((&param_64), (&param_65));
phi_5728_ = mix(_e1155, ((_e1177 * _e501) * mix(0.75f, 1.1f, _e1176)), vec3((-(_e1158) * clamp(((1f - exp((_e614 * -0.09f))) * (0.35f + (1.1f * _e1176))), 0f, 1f))));
}
let _e1193 = phi_5728_;
return _e1193;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e392 = (*light);
(*light) = max(_e392, vec3<f32>(0f, 0f, 0f));
let _e394 = (*light);
let _e395 = (*light);
let _e399 = (*light);
(*light) = ((_e394 * (vec3<f32>(1f, 1f, 1f) + (_e395 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e399));
let _e402 = (*light);
return pow(_e402, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn grNow_f() -> vec3<f32> {
let _e393 = given.uKind[0i];
let _e395 = given.uDrone;
let _e399 = given.uKind[1i];
let _e401 = given.uPad;
let _e406 = given.uKind[2i];
let _e408 = given.uTexture;
let _e413 = given.uKind[3i];
let _e415 = given.uPhrase;
let _e420 = given.uKind[4i];
let _e422 = given.uHits;
return ((((((_e393 * _e395) + (_e399 * _e401)) + (_e406 * _e408)) + (_e413 * _e415)) + (_e420 * _e422)) / vec3(max(((((_e395 + _e401) + _e408) + _e415) + _e422), 0.3f)));
}
fn grDeep_f(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e392 = (*c_8);
let _e393 = (*c_8);
return (((_e392 * _e393) * 1.15f) + vec3<f32>(0.004f, 0.004f, 0.004f));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e392 = (*k);
(*k) = clamp(_e392, 0f, 4f);
let _e394 = (*k);
let _e396 = i32(floor(_e394));
let _e399 = given.uKind[_e396];
let _e404 = given.uKind[min((_e396 + 1i), 4i)];
let _e405 = (*k);
return mix(_e399, _e404, vec3(fract(_e405)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e392 = (*n);
return fract((sin((_e392 * 127.1f)) * 43758.547f));
}
fn grStuff_f(was: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>, n_1: ptr<function, f32>, fr: ptr<function, f32>, l: ptr<function, f32>, lateS: ptr<function, f32>, grainD: ptr<function, f32>, fine: ptr<function, f32>, Q: ptr<function, vec2<f32>>, rh: ptr<function, vec2<f32>>, pale_1: ptr<function, f32>, glass: ptr<function, f32>, clay: ptr<function, f32>) -> vec3<f32> {
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec3<f32>;
var param_70: f32;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var phi_5551_: vec3<f32>;
var phi_5552_: vec3<f32>;
var phi_5553_: vec3<f32>;
let _e416 = (*was);
let _e417 = (*glass);
phi_5551_ = _e416;
if (_e417 > 0f) {
let _e419 = (*n_1);
param_66 = (_e419 - (floor((_e419 / 251f)) * 251f));
let _e424 = hash11_f((&param_66));
let _e425 = (*n_1);
let _e426 = (_e425 + 1f);
param_67 = (_e426 - (floor((_e426 / 251f)) * 251f));
let _e431 = hash11_f((&param_67));
param_68 = (_e424 * 3f);
let _e433 = kindColour_f((&param_68));
param_69 = _e433;
let _e434 = grDeep_f((&param_69));
param_70 = (_e431 * 3f);
let _e436 = kindColour_f((&param_70));
param_71 = _e436;
let _e437 = grDeep_f((&param_71));
let _e438 = (*fr);
let _e442 = (*n_1);
param_72 = ((_e442 - (floor((_e442 / 251f)) * 251f)) + 0.5f);
let _e448 = hash11_f((&param_72));
let _e452 = (*fr);
let _e459 = (*fine);
let _e464 = (*fr);
let _e467 = (*fine);
let _e471 = (*Q);
param_73 = ((_e471 * 4f) + vec2<f32>(9f, 9f));
let _e474 = noise_f((&param_73));
let _e478 = (*hue);
let _e479 = (*hue);
let _e482 = (*l);
let _e486 = (*glass);
phi_5551_ = mix(_e416, mix(((((mix(_e434, _e437, vec3(smoothstep(0.2f, 1f, _e438))) * (0.45f + (0.75f * _e448))) * (0.72f + (0.28f * mix(0.5f, ((sin(((_e452 * 19f) + (_e424 * 30f))) * 0.5f) + 0.5f), _e459)))) + vec3(((0.16f * smoothstep(0.12f, 0f, _e464)) * _e467))) * (0.85f + (0.3f * _e474))), ((_e478 * _e479) * 1.2f), vec3((0.55f * _e482))), vec3(_e486));
}
let _e490 = phi_5551_;
let _e491 = (*clay);
phi_5552_ = _e490;
if (_e491 > 0f) {
let _e493 = grK1_;
let _e495 = grK0_;
let _e497 = (*grainD);
let _e501 = (*hue);
let _e502 = (*hue);
let _e505 = (*l);
let _e509 = (*Q);
param_74 = (_e509 * 33f);
let _e511 = noise_f((&param_74));
let _e514 = (*Q);
param_75 = (_e514 * 90f);
let _e516 = noise_f((&param_75));
let _e520 = (*clay);
phi_5552_ = mix(_e490, (mix(mix((_e493 * 0.8f), (_e495 * 0.6f), vec3(smoothstep(0.1f, 0.9f, _e497))), ((_e501 * _e502) * 0.9f), vec3((0.6f * _e505))) * ((0.8f + (0.25f * _e511)) + (0.2f * _e516))), vec3(_e520));
}
let _e524 = phi_5552_;
let _e525 = (*pale_1);
phi_5553_ = _e524;
if (_e525 > 0f) {
let _e527 = (*lateS);
let _e528 = (*grainD);
let _e530 = (*grainD);
let _e535 = given.uKind[1i];
let _e537 = (*Q);
param_76 = (_e537 * 60f);
let _e539 = noise_f((&param_76));
let _e543 = (*rh);
param_77 = (_e543 * 46f);
let _e545 = noise_f((&param_77));
let _e549 = grK0_;
let _e552 = (*hue);
let _e553 = (*hue);
let _e556 = (*l);
let _e561 = (*glass);
let _e564 = (*fine);
let _e570 = (*hue);
let _e573 = (*l);
let _e578 = (*glass);
let _e582 = (*pale_1);
phi_5553_ = mix(_e524, ((mix((((mix(vec3<f32>(1.05f, 1f, 0.94f), _e535, vec3<f32>(0.18f, 0.18f, 0.18f)) * (0.95f + (0.08f * _e539))) * (0.92f + (0.08f * _e545))) * mix(1f, 0.6f, _e561)), mix(((_e549 * 0.25f) + vec3<f32>(0.02f, 0.02f, 0.02f)), ((_e552 * _e553) * 0.8f), vec3(clamp((_e556 * 1.4f), 0f, 1f))), vec3((max(_e527, ((0.8f * _e528) * _e530)) * (0.35f + (0.65f * _e564))))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e570 * 0.8f)), vec3((0.45f * _e573)))) + (_e524 * (0.2f * _e578))), vec3(_e582));
}
let _e586 = phi_5553_;
return _e586;
}
fn grBand_f(fr_1: ptr<function, f32>, l_1: ptr<function, f32>) -> f32 {
let _e393 = (*l_1);
let _e395 = (0.3f + (0.55f * _e393));
let _e396 = (*fr_1);
let _e399 = (*fr_1);
return (smoothstep(0f, 0.12f, _e396) * smoothstep(_e395, (_e395 * 0.3f), _e399));
}
fn grHeight_f(xr: ptr<function, f32>, l_2: ptr<function, f32>) -> f32 {
var param_78: f32;
var param_79: f32;
let _e395 = (*xr);
let _e396 = fract(_e395);
param_78 = _e396;
let _e397 = (*l_2);
param_79 = _e397;
let _e398 = grBand_f((&param_78), (&param_79));
let _e400 = (*l_2);
let _e404 = (1f - _e396);
let _e412 = (*xr);
return (((((0.65f * _e398) * (0.3f + (0.7f * _e400))) + ((0.35f * _e404) * _e404)) + (0.05f * sin((_e396 * 25f)))) * step(0f, _e412));
}
fn grBent_f(Q_1: ptr<function, vec2<f32>>, jac: ptr<function, f32>) -> vec2<f32> {
(*jac) = 1f;
let _e395 = given.uOwn[6i];
if (_e395 > 0f) {
let _e400 = (*Q_1)[1u];
(*Q_1)[1u] = (_e400 * (1f + (0.12f * _e395)));
let _e403 = (*Q_1)[0u];
let _e404 = (*Q_1)[0u];
let _e406 = (*Q_1)[1u];
let _e407 = (*Q_1)[1u];
let _e410 = (*Q_1)[0u];
let _e412 = (*Q_1)[1u];
let _e416 = (*Q_1);
(*jac) = length(((((_e416 * 2f) * _e395) * vec2<f32>(1.6129032f, 1.6129032f)) + vec2<f32>((1f - _e395), 0f)));
let _e424 = (*Q_1);
(*Q_1) = mix(_e424, ((vec2<f32>(((_e403 * _e404) - (_e406 * _e407)), ((2f * _e410) * _e412)) - vec2<f32>(0.2f, 0f)) * vec2<f32>(1.6129032f, 1.6129032f)), vec2(_e395));
}
let _e428 = (_e395 < 0f);
if _e428 {
let _e429 = (*Q_1);
let _e430 = (*Q_1);
(*Q_1) = mix(_e429, ((_e430 + vec2<f32>(1.35f, -0.45f)) * 0.32f), vec2(-(_e395)));
}
if _e428 {
(*jac) = (1f + (0.68f * _e395));
}
let _e438 = (*Q_1);
return _e438;
}
fn grRing_f(Q_2: ptr<function, vec2<f32>>, d: ptr<function, f32>, a01_: ptr<function, f32>, r_1: ptr<function, f32>) -> f32 {
var param_80: vec2<f32>;
var param_81: f32;
var q_1: vec2<f32>;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var phi_5550_: f32;
let _e403 = given.uOwn[6i];
if (_e403 != 0f) {
let _e405 = (*Q_2);
param_80 = _e405;
let _e406 = grBent_f((&param_80), (&param_81));
(*Q_2) = _e406;
}
let _e407 = (*Q_2);
(*r_1) = length(_e407);
let _e409 = (*Q_2);
let _e410 = (*r_1);
let _e416 = given.uOwn[2i];
if (_e416 > 0f) {
let _e418 = (*r_1);
if (_e418 > 0.0001f) {
let _e421 = (*Q_2)[1u];
let _e423 = (*Q_2)[0u];
phi_5550_ = atan2(_e421, _e423);
} else {
phi_5550_ = 0f;
}
let _e426 = phi_5550_;
let _e428 = (*r_1);
let _e431 = (*r_1);
let _e443 = (*r_1);
let _e447 = (*r_1);
(*r_1) = (_e447 * (1f - (((_e416 * 0.3f) * (sqrt((abs(cos((((_e426 * 4f) + (2.2f * _e428)) + (0.4f * sin((_e431 * 9f)))))) + 0.02f)) - 0.75f)) * smoothstep(0f, 0.5f, _e443))));
}
if (_e416 < 0f) {
param_82 = 0.12f;
let _e450 = rot_f((&param_82));
let _e451 = (*Q_2);
q_1 = abs((_e450 * _e451));
let _e454 = (*r_1);
let _e456 = q_1[0u];
let _e457 = q_1[0u];
let _e460 = q_1[1u];
(*r_1) = mix(_e454, (max(_e456, ((0.5f * _e457) + (0.866f * _e460))) * 1.07f), -(_e416));
}
let _e468 = (*Q_2)[1u];
let _e470 = (*Q_2)[0u];
(*a01_) = fract(((atan2(_e468, _e470) * 0.15915494f) + 0.25f));
let _e475 = (*r_1);
let _e480 = grWide;
let _e481 = (-(log((max(_e475, 0.0001f) * 1.25f))) / _e480);
param_83 = (((_e409 / vec2(max(_e410, 0.0001f))) * 1.7f) + vec2<f32>(3f, 3f));
let _e484 = noise_f((&param_83));
let _e487 = (*Q_2);
param_84 = ((_e487 * 2.3f) + vec2<f32>(11f, 11f));
let _e490 = noise_f((&param_84));
let _e496 = (_e481 + ((0.5f * (_e484 - 0.5f)) + ((0.5f * (_e490 - 0.5f)) * smoothstep(0f, 4f, _e481))));
let _e498 = given.uTime;
let _e500 = ((_e498 * 0.0625f) - _e496);
let _e502 = (*a01_);
let _e511 = (*a01_);
let _e522 = given.uLoop;
let _e523 = (*a01_);
(*d) = fract((_e522 - _e523));
let _e526 = (*d);
return ((_e496 + ((0.2f * sin(((_e500 * 2.31f) + (2f * sin((_e502 * 6.2831855f)))))) + (0.25f * sin((((_e500 * 0.83f) + 1f) + sin(((_e511 * 12.566371f) + 1f))))))) - _e526);
}
fn grHill_f(P_2: ptr<function, vec2<f32>>) -> f32 {
let _e392 = (*P_2);
let _e397 = clamp((1f - (length((_e392 - vec2<f32>(0.05f, 0f))) * 0.98039216f)), 0f, 1f);
let _e400 = given.uOwn[7i];
return (((_e400 * select(0.75f, 0.46f, (_e400 > 0f))) * _e397) * (0.45f + (0.55f * _e397)));
}
fn grRings_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var f_1: vec3<f32>;
var rd_2: vec3<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: f32;
var m_1: vec4<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var L: vec3<f32>;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var tdir: vec2<f32>;
var cv: vec2<f32>;
var phi_5554_: vec3<f32>;
var phi_5555_: vec3<f32>;
var phi_5556_: vec3<f32>;
var phi_5557_: f32;
var phi_5559_: f32;
var phi_5561_: f32;
var phi_5560_: i32;
var phi_5676_: f32;
var phi_5674_: f32;
var phi_5564_: f32;
var phi_5563_: i32;
var phi_5680_: f32;
var phi_5679_: f32;
var phi_5566_: f32;
var phi_5570_: f32;
var phi_5567_: vec3<f32>;
var phi_5571_: vec3<f32>;
var phi_5572_: vec3<f32>;
var phi_1718_: bool;
var phi_1725_: bool;
var phi_5582_: f32;
var phi_5579_: vec3<f32>;
var phi_5576_: vec3<f32>;
var phi_5575_: vec3<f32>;
var phi_5577_: vec3<f32>;
var phi_5588_: vec3<f32>;
var phi_5592_: vec3<f32>;
var phi_5605_: vec3<f32>;
var phi_5607_: vec3<f32>;
var phi_5606_: vec3<f32>;
var phi_5609_: vec3<f32>;
var phi_5608_: f32;
var phi_5658_: vec3<f32>;
var phi_5610_: f32;
var phi_5666_: f32;
var phi_5638_: vec3<f32>;
var phi_5665_: f32;
var phi_5637_: vec3<f32>;
var phi_5669_: vec3<f32>;
var phi_5668_: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
ro = vec3<f32>(0f, 0.62f, -0.82f);
f_1 = vec3<f32>(0f, -0.637147f, 0.7707423f);
let _e471 = f_1[2u];
let _e473 = f_1[1u];
let _e478 = given.uOwn[1i];
phi_5556_ = vec3<f32>(0f, _e471, -(_e473));
if (_e478 != 0f) {
let _e480 = (_e478 > 0f);
if _e480 {
let _e481 = ro;
phi_5554_ = mix(_e481, vec3<f32>(0.04f, 1.55f, -0.02f), vec3(_e478));
} else {
let _e484 = ro;
phi_5554_ = mix(_e484, vec3<f32>(0f, 0.36f, -0.86f), vec3(-(_e478)));
}
let _e489 = phi_5554_;
ro = _e489;
if _e480 {
let _e490 = f_1;
phi_5555_ = mix(_e490, vec3<f32>(0f, -1f, 0f), vec3(_e478));
} else {
let _e493 = f_1;
phi_5555_ = mix(_e493, vec3<f32>(0f, -0.4f, 0.9f), vec3(-(_e478)));
}
let _e498 = phi_5555_;
f_1 = normalize(_e498);
let _e500 = f_1[2u];
let _e501 = f_1[1u];
phi_5556_ = vec3<f32>(0f, _e500, -(_e501));
}
let _e505 = phi_5556_;
let _e506 = f_1;
let _e509 = (*p_6)[0u];
let _e513 = (*p_6)[1u];
let _e516 = normalize((((_e506 * 0.85f) + (vec3<f32>(1f, 0f, 0f) * _e509)) + (_e505 * _e513)));
rd_2 = _e516;
let _e519 = given.uOwn[3i];
let _e520 = max(_e519, 0f);
let _e522 = max(-(_e519), 0f);
let _e525 = given.uOwn[4i];
let _e526 = max(_e525, 0f);
let _e528 = max(-(_e525), 0f);
let _e529 = max(_e520, _e528);
let _e530 = grK2_;
let _e536 = vec3(_e520);
let _e537 = mix(((((_e530 * 0.22f) + vec3<f32>(0.01f, 0.01f, 0.01f)) * _e528) * (1f - _e522)), vec3<f32>(1.35f, 1.3f, 1.22f), _e536);
let _e539 = rd_2[1u];
if (_e539 > -0.03f) {
return _e537;
}
let _e542 = ro[1u];
let _e544 = rd_2[1u];
let _e545 = (-(_e542) / _e544);
let _e548 = given.uOwn[7i];
let _e549 = (_e548 != 0f);
phi_5566_ = _e545;
if _e549 {
let _e550 = (_e548 > 0f);
if _e550 {
let _e551 = ro[1u];
let _e553 = rd_2[1u];
phi_5557_ = max(((0.5f - _e551) / _e553), 0f);
} else {
phi_5557_ = _e545;
}
let _e557 = phi_5557_;
if _e550 {
phi_5559_ = _e545;
} else {
let _e558 = ro[1u];
let _e560 = rd_2[1u];
phi_5559_ = ((-0.76f - _e558) / _e560);
}
let _e563 = phi_5559_;
phi_5561_ = _e557;
phi_5560_ = 0i;
phi_5676_ = _e557;
loop {
let _e565 = phi_5561_;
let _e567 = phi_5560_;
let _e569 = phi_5676_;
local_10 = _e569;
local_12 = _e565;
if (_e567 < 40i) {
let _e571 = ro[1u];
let _e572 = rd_2[1u];
let _e575 = ro;
param_85 = (_e575 + (_e516 * _e565)).xz;
let _e579 = grHill_f((&param_85));
if ((_e571 + (_e572 * _e565)) < _e579) {
break;
}
local_9 = min(((_e565 + 0.035f) + (0.02f * _e565)), _e563);
continue;
} else {
break;
}
continuing {
let _e1494 = local_9;
phi_5561_ = _e1494;
phi_5560_ = (_e567 + 1i);
phi_5676_ = _e565;
}
}
let _e1499 = local_10;
phi_5674_ = _e1499;
let _e1504 = local_12;
phi_5564_ = _e1504;
phi_5563_ = 0i;
loop {
let _e587 = phi_5674_;
let _e589 = phi_5564_;
let _e591 = phi_5563_;
local_14 = _e589;
if (_e591 < 6i) {
let _e594 = (0.5f * (_e587 + _e589));
let _e595 = ro[1u];
let _e596 = rd_2[1u];
let _e599 = ro;
param_86 = (_e599 + (_e516 * _e594)).xz;
let _e603 = grHill_f((&param_86));
if ((_e595 + (_e596 * _e594)) < _e603) {
phi_5680_ = _e587;
phi_5679_ = _e594;
} else {
phi_5680_ = _e594;
phi_5679_ = _e589;
}
let _e606 = phi_5680_;
let _e608 = phi_5679_;
local_11 = _e606;
local_13 = _e608;
continue;
} else {
break;
}
continuing {
let _e1501 = local_11;
phi_5674_ = _e1501;
let _e1506 = local_13;
phi_5564_ = _e1506;
phi_5563_ = (_e591 + 1i);
}
}
let _e1512 = local_14;
phi_5566_ = _e1512;
}
let _e611 = phi_5566_;
let _e612 = ro;
let _e615 = (_e612 + (_e516 * _e611)).xz;
let _e617 = ro[1u];
let _e621 = given.uRes[1u];
let _e623 = ((_e611 * _e611) / ((_e617 * 0.85f) * _e621));
let _e625 = given.uTime;
let _e634 = (_e615 - vec2<f32>((0.05f + (0.02f * sin((_e625 * 0.07f)))), (0.03f * cos((_e625 * 0.05f)))));
param_87 = _e634;
let _e635 = grRing_f((&param_87), (&param_88), (&param_89), (&param_90));
let _e636 = param_88;
let _e637 = param_89;
let _e638 = param_90;
let _e641 = (_e634 / vec2(max(_e638, 0.0001f)));
let _e642 = grWide;
let _e644 = (_e642 * max(_e638, 0.04f));
let _e647 = given.uOwn[6i];
let _e648 = (_e647 != 0f);
phi_5570_ = _e644;
if _e648 {
param_91 = _e634;
let _e649 = grBent_f((&param_91), (&param_92));
let _e650 = param_92;
phi_5570_ = (_e644 / max(_e650, 0.12f));
}
let _e654 = phi_5570_;
let _e655 = floor(_e635);
let _e656 = (_e635 - _e655);
let _e666 = mix(0.05f, 0.95f, (1f - abs(((fract(((((_e625 * 0.0625f) - _e636) - _e655) * 0.083333336f)) * 2f) - 1f))));
param_93 = vec2<f32>(_e637, _e666);
let _e668 = piece_f((&param_93));
m_1 = _e668;
let _e670 = min(_e637, (1f - _e637));
if (_e670 < 0.02f) {
param_94 = vec2<f32>(0.004f, _e666);
let _e673 = piece_f((&param_94));
param_95 = vec2<f32>(0.996f, _e666);
let _e675 = piece_f((&param_95));
let _e678 = m_1;
m_1 = mix(((_e673 + _e675) * 0.5f), _e678, vec4(smoothstep(0f, 0.02f, _e670)));
}
let _e683 = m_1[3u];
let _e685 = clamp((_e683 * 2.2f), 0f, 1f);
let _e686 = m_1[3u];
if (_e686 > 0.004f) {
let _e688 = m_1;
let _e690 = m_1[3u];
phi_5567_ = (pow((_e688.xyz / vec3(_e690)), vec3<f32>(1.3f, 1.3f, 1.3f)) * 1.2f);
} else {
phi_5567_ = vec3<f32>(0.6f, 0.45f, 0.3f);
}
let _e696 = phi_5567_;
let _e697 = m_1[3u];
let _e698 = smoothstep(0.35f, 1f, _e697);
let _e700 = smoothstep(1.2f, 4f, (_e654 / _e623));
L = vec3<f32>(-0.7771192f, 0.32379967f, 0.5396661f);
let _e703 = ((0.07f * _e654) + (_e623 * 0.5f));
param_96 = _e635;
param_97 = _e685;
let _e704 = grHeight_f((&param_96), (&param_97));
param_98 = (_e634 + vec2<f32>(_e703, 0f));
let _e707 = grRing_f((&param_98), (&param_99), (&param_100), (&param_101));
param_102 = _e707;
param_103 = _e685;
let _e708 = grHeight_f((&param_102), (&param_103));
param_104 = (_e634 + vec2<f32>(0f, _e703));
let _e711 = grRing_f((&param_104), (&param_105), (&param_106), (&param_107));
param_108 = _e711;
param_109 = _e685;
let _e712 = grHeight_f((&param_108), (&param_109));
let _e713 = normalize(vec2<f32>(-0.7771192f, 0.5396661f));
param_110 = (_e634 + ((_e713 * 0.3f) * _e654));
let _e717 = grRing_f((&param_110), (&param_111), (&param_112), (&param_113));
param_114 = _e717;
param_115 = _e685;
let _e718 = grHeight_f((&param_114), (&param_115));
let _e721 = (((0.3f * _e654) / _e703) * _e700);
let _e724 = (-((_e708 - _e704)) * _e721);
let _e727 = (-((_e712 - _e704)) * _e721);
let _e729 = normalize(vec3<f32>(_e724, 1f, _e727));
let _e730 = (_e528 > 0f);
phi_5571_ = _e729;
if _e730 {
phi_5571_ = normalize(mix(_e729, normalize(vec3<f32>((_e724 * 1.8f), 1f, (_e727 * 1.8f))), vec3(_e528)));
}
let _e739 = phi_5571_;
phi_5572_ = _e739;
if _e549 {
param_116 = _e615;
let _e740 = grHill_f((&param_116));
param_117 = (_e615 + vec2<f32>(0.02f, 0f));
let _e742 = grHill_f((&param_117));
param_118 = (_e615 + vec2<f32>(0f, 0.02f));
let _e745 = grHill_f((&param_118));
phi_5572_ = normalize((_e739 + (vec3<f32>((_e740 - _e742), 0f, (_e740 - _e745)) * 38f)));
}
let _e752 = phi_5572_;
let _e758 = (1f - ((0.8f * clamp(((_e718 - _e704) * 2.5f), 0f, 1f)) * _e700));
let _e762 = L[1u];
let _e764 = ((clamp(dot(_e752, vec3<f32>(-0.7771192f, 0.32379967f, 0.5396661f)), 0f, 1f) / _e762) * _e758);
let _e771 = (_e615 - vec2<f32>(-0.4f, 0.05f));
let _e772 = dot(_e771, _e771);
let _e775 = exp((_e772 * -1.5f));
let _e776 = (_e529 > 0f);
phi_1718_ = _e776;
if !(_e776) {
phi_1718_ = _e648;
}
let _e779 = phi_1718_;
phi_1725_ = _e779;
if !(_e779) {
phi_1725_ = _e549;
}
let _e782 = phi_1725_;
phi_5582_ = _e775;
if (_e782 || (_e478 > 0f)) {
phi_5582_ = mix(_e775, (0.35f + (0.45f * sqrt(_e775))), max(max(_e529, abs(_e647)), max(abs(_e548), max(_e478, 0f))));
}
let _e796 = phi_5582_;
let _e797 = (_e638 * 1.25f);
let _e798 = smoothstep(0f, 0.8f, _e797);
let _e799 = vec3(_e798);
let _e800 = mix(vec3<f32>(0.16f, 0.055f, 0.025f), vec3<f32>(0.34f, 0.165f, 0.055f), _e799);
let _e801 = mix(vec3<f32>(0.04f, 0.014f, 0.008f), vec3<f32>(0.085f, 0.03f, 0.012f), _e799);
let _e802 = grAny;
phi_5579_ = vec3<f32>(1f, 0.82f, 0.58f);
phi_5576_ = _e801;
phi_5575_ = _e800;
if (_e802 > 0f) {
let _e804 = grK1_;
let _e807 = grAny;
let _e810 = grK0_;
let _e813 = grAny;
let _e818 = given.uKind[1i];
let _e820 = grAny;
phi_5579_ = mix(vec3<f32>(1f, 0.82f, 0.58f), mix(vec3<f32>(1f, 1f, 1f), _e818, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(_e820));
phi_5576_ = mix(_e801, (_e810 * mix(0.08f, 0.16f, _e798)), vec3(_e813));
phi_5575_ = mix(_e800, (_e804 * mix(0.28f, 0.5f, _e798)), vec3(_e807));
}
let _e824 = phi_5579_;
let _e826 = phi_5576_;
let _e828 = phi_5575_;
param_119 = _e656;
param_120 = _e685;
let _e829 = grBand_f((&param_119), (&param_120));
let _e833 = ((_e829 * _e700) + (0.35f * (1f - _e700)));
let _e834 = (1f - _e656);
let _e845 = mix(0.4f, ((max(_e829, pow(_e834, 2.5f)) * 0.85f) + ((0.15f * (0.5f + (0.5f * sin((_e656 * 25f))))) * _e834)), _e700);
param_121 = ((_e634 * 3.1f) + vec2<f32>(5f, 5f));
let _e850 = noise_f((&param_121));
let _e866 = ((_e641 * 46f) + vec2((_e635 * 0.2f)));
param_122 = _e866;
let _e867 = noise_f((&param_122));
param_123 = (_e634 * 70f);
let _e872 = noise_f((&param_123));
let _e905 = (((mix((mix(_e828, _e826, vec3(_e845)) * (0.75f + (0.5f * _e850))), (_e696 * (0.25f + (0.4f * _e685))), vec3(((_e833 * clamp((_e685 * 1.4f), 0f, 1f)) * 0.85f))) * (0.74f + (0.5f * _e867))) * (0.88f + (0.24f * _e872))) * (1f - ((0.8f * clamp((1f - (((min(abs((fract(((_e637 - 0.37f) + (0.012f * sin((_e635 * 2f))))) - 0.5f)), abs((fract(((_e637 - 0.83f) + (0.008f * sin(((_e635 * 3.1f) + 1f))))) - 0.5f))) * 6.2831855f) * _e638) / (0.003f + (0.014f * _e638)))), 0f, 1f)) * smoothstep(0.8f, 0.3f, _e797))));
let _e906 = grAny;
phi_5577_ = _e905;
if (_e906 > 0f) {
param_124 = _e905;
param_125 = _e696;
param_126 = _e655;
param_127 = _e656;
param_128 = _e685;
param_129 = _e833;
param_130 = _e845;
param_131 = _e700;
param_132 = _e634;
param_133 = _e641;
param_134 = _e520;
param_135 = _e526;
param_136 = _e528;
let _e908 = grStuff_f((&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136));
phi_5577_ = _e908;
}
let _e910 = phi_5577_;
let _e911 = (_e910 * _e824);
let _e920 = ((_e911 * (0.03f + (_e796 * (0.06f + (1.5f * _e764))))) + (((vec3<f32>(1f, 0.8f, 0.55f) * (pow(clamp(dot(_e752, normalize((vec3<f32>(-0.7771192f, 0.32379967f, 0.5396661f) - _e516))), 0f, 1f), 24f) * _e758)) * 0.3f) * _e796));
let _e921 = grAny;
phi_5606_ = _e920;
if (_e921 > 0f) {
phi_5588_ = _e920;
if (_e526 > 0f) {
let _e926 = reflect(_e516, normalize((_e752 * vec3<f32>(0.25f, 1f, 0.25f))));
let _e945 = given.uLevel;
phi_5588_ = mix(_e920, ((((_e910 * ((0.35f + (0.5f * _e796)) + (0.6f * _e685))) * _e824) * 1.1f) + (((vec3<f32>(1f, 0.98f, 0.95f) * (pow(clamp(dot(_e926, vec3<f32>(0.34238118f, 0.733674f, 0.58693916f)), 0f, 1f), 26f) + (0.35f * pow(clamp(dot(_e926, vec3<f32>(-0.75373465f, 0.5383819f, 0.37686732f)), 0f, 1f), 10f)))) * 0.5f) * (0.6f + (0.6f * _e945)))), vec3(_e526));
}
let _e953 = phi_5588_;
phi_5592_ = _e953;
if _e730 {
phi_5592_ = mix(_e953, (_e911 * (0.1f + (((0.9f * _e796) * _e764) * _e758))), vec3((_e528 * (1f - _e520))));
}
let _e964 = phi_5592_;
phi_5605_ = _e964;
if (_e520 > 0f) {
phi_5605_ = mix(_e964, ((_e910 * (0.35f + (0.85f * clamp(_e764, 0f, 1f)))) * mix(1f, 1.25f, _e796)), vec3((_e520 * (1f - (0.75f * _e526)))));
}
let _e978 = phi_5605_;
phi_5607_ = _e978;
if (_e522 > 0f) {
let _e982 = ((_e623 * 1.2f) / max(_e654, 0.001f));
let _e983 = min(_e656, _e834);
let _e996 = grK0_;
let _e997 = grK1_;
param_137 = vec2<f32>((_e655 * 0.7f), 3f);
let _e1000 = noise_f((&param_137));
param_138 = ((_e641 * 2f) + vec2((_e655 * 0.37f)));
let _e1007 = noise_f((&param_138));
phi_5607_ = mix(_e978, ((mix((mix(_e996, _e997, vec3(_e1000)) * (0.2f + (0.5f * _e1007))), ((_e696 * _e696) * 1.6f), vec3(clamp((_e685 * 1.3f), 0f, 1f))) * ((smoothstep((0.05f + _e982), 0.03f, _e983) * clamp((0.14f / (_e982 + 0.05f)), 0f, 1f)) + ((0.05f * exp((_e983 * -9f))) * _e700))) * (1.1f + (1.4f * _e685))), vec3(_e522));
}
let _e1024 = phi_5607_;
phi_5606_ = _e1024;
}
let _e1026 = phi_5606_;
let _e1035 = (_e696 * _e698);
let _e1040 = ((_e1026 + (((((_e696 * _e696) * _e698) * _e833) * (0.3f + (0.7f * _e798))) * 1.5f)) + (((_e1035 * 0.14f) * (1f - _e833)) * _e798));
let _e1042 = given.uCue;
param_139 = ((_e635 - ((1f - _e1042) * 12f)) * 0.7692308f);
let _e1047 = grSq_f((&param_139));
let _e1050 = (_e1042 * exp(-(_e1047)));
let _e1051 = grAny;
phi_5609_ = _e1040;
phi_5608_ = _e1050;
if (_e1051 > 0f) {
let _e1053 = grAny;
let _e1056 = given.uHits;
param_140 = (((_e635 - 3f) - ((1f - _e1056) * 7f)) * 0.7692308f);
let _e1063 = grSq_f((&param_140));
let _e1067 = (_e1050 + (((0.5f * _e1053) * _e1056) * exp(-(_e1063))));
let _e1070 = given.uKind[4i];
phi_5609_ = (_e1040 * mix(vec3<f32>(1f, 1f, 1f), (_e1070 * 0.8f), vec3((clamp(_e1067, 0f, 1f) * _e520))));
phi_5608_ = _e1067;
}
let _e1078 = phi_5609_;
let _e1080 = phi_5608_;
let _e1083 = given.uKind[4i];
let _e1093 = (1f - (0.7f * _e520));
let _e1094 = grNow_f();
let _e1101 = ((0.07f * exp((_e636 * -5f))) + exp((_e636 * -45f)));
let _e1102 = step(_e655, 0.5f);
let _e1108 = (0.5f * _e1101);
let _e1110 = given.uLevel;
param_141 = _e866;
let _e1121 = noise_f((&param_141));
let _e1127 = min(_e636, (1f - _e636));
let _e1133 = max((_e635 - 0.5f), 0f);
let _e1139 = (((_e1078 + ((mix(vec3<f32>(1f, 0.7f, 0.4f), ((_e1083 * _e1083) * 2.5f), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1080) * (0.08f + (0.5f * _e829)))) + (((((mix(vec3<f32>(0.4f, 0.7f, 0.12f), ((_e1094 * _e1094) * 2.4f), vec3<f32>(0.65f, 0.65f, 0.65f)) * _e1093) * _e1102) * (0.03f + (_e1108 * (0.3f + (0.7f * _e1110))))) * (0.05f + exp((_e656 * -7f)))) * (0.6f + (0.8f * _e1121)))) + (((_e1094 * exp((_e1127 * -260f))) * exp((_e1133 * -1.1f))) * 0.5f));
let _e1140 = (_e520 > 0f);
phi_5658_ = _e1139;
if _e1140 {
phi_5658_ = mix(_e1139, (_e1139 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e1094 * 0.6f))), vec3((_e520 * clamp((((_e1102 * _e1101) * 4f) + (exp((_e1127 * -160f)) * exp(-(_e1133)))), 0f, 1f))));
}
let _e1156 = phi_5658_;
let _e1157 = -(_e635);
let _e1160 = given.uOwn[0i];
phi_5610_ = _e1157;
if ((_e1160 != 0f) || _e1140) {
let _e1163 = grWide;
phi_5610_ = (_e1157 * mix((_e1163 * 8.333334f), 2.2f, (0.6f * _e520)));
}
let _e1169 = phi_5610_;
param_142 = (_e641 * 17f);
let _e1171 = noise_f((&param_142));
param_143 = (_e641 * 60f);
let _e1175 = noise_f((&param_143));
let _e1178 = smoothstep(1.55f, 1.4f, ((_e1169 + (0.6f * _e1171)) + (0.25f * _e1175)));
param_144 = vec2<f32>((_e637 * 110f), (_e1169 * 1.5f));
let _e1182 = noise_f((&param_144));
param_145 = (_e634 * 40f);
let _e1185 = noise_f((&param_145));
let _e1187 = ((0.6f * _e1182) + (0.4f * _e1185));
param_146 = ((_e634 * 13f) + vec2<f32>(7f, 7f));
let _e1190 = noise_f((&param_146));
let _e1192 = (_e634 * 60f);
param_147 = _e1192;
let _e1193 = noise_f((&param_147));
let _e1207 = (0.3f + (1.2f * _e796));
let _e1208 = dot(_e641, _e713);
let _e1216 = ((mix((vec3<f32>(0.16f, 0.085f, 0.05f) * (0.05f + (((2f * _e1187) * _e1187) * _e1187))), (vec3<f32>(0.1f, 0.24f, 0.05f) * (0.3f + _e1187)), vec3((smoothstep(0.5f, 0.75f, _e1190) * (0.5f + (0.5f * _e1193))))) * (0.05f + (_e1207 * clamp((0.35f + (0.9f * _e1208)), 0f, 1f)))) * smoothstep(-0.1f, 0.4f, _e1169));
let _e1217 = grAny;
phi_5665_ = _e1178;
phi_5637_ = _e1216;
if (_e1217 > 0f) {
let _e1219 = grK0_;
let _e1220 = grK1_;
let _e1233 = given.uKind[0i];
let _e1243 = given.uOwn[5i];
let _e1251 = grAny;
let _e1253 = mix(_e1216, (mix(mix(((mix(_e1219, _e1220, vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.12f + (0.5f * _e1187))) * (0.15f + (_e1207 * clamp((0.5f + (0.8f * _e1208)), 0f, 1f)))), (((_e1233 * 0.5f) + vec3<f32>(0.08f, 0.08f, 0.08f)) * (0.3f + ((1.1f * _e1187) * _e1187))), _e536), _e1216, vec3((clamp(_e1243, 0f, 1f) * 0.6f))) * (1f - (0.85f * _e522))), vec3(_e1251));
phi_5666_ = _e1178;
phi_5638_ = _e1253;
if _e776 {
let _e1260 = grK2_;
param_148 = (_e634 * 22f);
let _e1265 = noise_f((&param_148));
param_149 = _e1192;
let _e1269 = noise_f((&param_149));
phi_5666_ = mix(_e1178, 1f, _e529);
phi_5638_ = mix(_e1253, mix(_e1253, mix((mix(((_e1260 * (0.1f + (0.5f * _e796))) * (0.6f + (0.6f * _e1265))), (vec3<f32>(1.35f, 1.3f, 1.22f) * (0.97f + (0.05f * _e1269))), _e536) * (1f - (0.65f * (smoothstep(2.6f, 0.3f, _e1169) * clamp((0.6f + (0.6f * dot(_e641, vec2<f32>(0.82136995f, -0.5703958f)))), 0f, 1f))))), _e537, vec3(smoothstep(1.2f, 3.5f, _e611))), vec3((1f - _e1178))), vec3(_e529));
}
let _e1287 = phi_5666_;
let _e1289 = phi_5638_;
phi_5665_ = _e1287;
phi_5637_ = _e1289;
}
let _e1291 = phi_5665_;
let _e1293 = phi_5637_;
let _e1297 = max(_e1169, 0f);
let _e1307 = given.uOwn[5i];
phi_5668_ = _e1156;
if (_e1307 != 0f) {
if (_e1307 > 0f) {
param_150 = 0.6f;
let _e1310 = rot_f((&param_150));
param_151 = (((_e1310 * _e634) * 5f) + vec2<f32>(3f, 3f));
let _e1314 = fbm_f((&param_151));
param_152 = (_e634 * 90f);
let _e1320 = noise_f((&param_152));
param_153 = (_e634 * 41f);
let _e1323 = noise_f((&param_153));
let _e1325 = ((_e1320 * 0.6f) + (_e1323 * 0.4f));
let _e1326 = grK2_;
let _e1327 = grK3_;
param_154 = ((_e634 * 8f) + vec2<f32>(20f, 20f));
let _e1331 = noise_f((&param_154));
phi_5669_ = mix(_e1156, ((((mix(_e1326, (_e1327 * 0.8f), vec3(smoothstep(0.4f, 0.8f, _e1331))) * (0.1f + ((0.9f * _e1325) * _e1325))) * mix((0.15f + (0.9f * _e796)), 1.7f, _e520)) * (1f - (0.8f * _e522))) + ((_e1035 * _e833) * 0.2f)), vec3((smoothstep(0.36f, 0.5f, (_e1314 + (0.34f * (_e797 - 0.7f)))) * _e1307)));
} else {
param_155 = ((_e641 * 2.3f) + vec2<f32>(5f, 5f));
let _e1354 = noise_f((&param_155));
let _e1357 = (0.288f * (0.92f + (0.16f * _e1354)));
let _e1366 = clamp(((_e1357 - _e638) / _e1357), 0f, 1f);
let _e1369 = clamp((0.5f - (0.7f * _e1208)), 0f, 1f);
phi_5669_ = mix(_e1156, mix((((_e911 * 0.25f) * exp((_e1366 * -5f))) * _e1369), (_e537 * (0.35f + (0.65f * smoothstep(0.05f, 0.6f, (_e1366 * (0.5f + _e1369)))))), vec3(_e529)), vec3((smoothstep(((_e1357 + 0.006f) + _e623), (_e1357 - 0.006f), _e638) * -(_e1307))));
}
let _e1387 = phi_5669_;
phi_5668_ = _e1387;
}
let _e1389 = phi_5668_;
let _e1395 = given.uLoop;
let _e1397 = ((_e1395 - 0.25f) * 6.2831855f);
let _e1400 = vec2<f32>(cos(_e1397), sin(_e1397));
tdir = _e1400;
let _e1402 = (_e634 - (_e1400 * 0.8f));
let _e1403 = dot(_e1402, _e1400);
let _e1405 = tdir[1u];
let _e1408 = tdir[0u];
let _e1410 = dot(_e1402, vec2<f32>(-(_e1405), _e1408));
let _e1412 = given.uHits;
let _e1416 = clamp(((_e1412 * 1.4f) + (0.8f * _e1042)), 0f, 1f);
let _e1418 = (0.03f + (0.13f * _e1416));
let _e1433 = vec2<f32>((_e1403 - _e1418), ((_e1410 - (0.25f * _e1418)) - 0.035f));
cv = _e1433;
let _e1434 = length(_e1433);
let _e1436 = cv[1u];
let _e1438 = cv[0u];
let _e1457 = dot(_e1402, _e1402);
let _e1465 = (mix(((_e1293 + (((mix(vec3<f32>(0.5f, 0.75f, 0.2f), (_e1094 * 1.5f), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1093) * exp((_e1297 * -22f))) * (0.03f + _e1108))) * _e1291), _e1389, vec3(smoothstep(-0.03f, 0.03f, _e635))) + ((mix(vec3<f32>(0.45f, 0.9f, 0.25f), (_e1083 * 1.6f), vec3<f32>(0.4f, 0.4f, 0.4f)) * ((max(((smoothstep(0.008f, 0.002f, abs((_e1410 - (((0.25f * _e1403) * _e1403) / _e1418)))) * step(0f, _e1403)) * step(_e1403, _e1418)), (smoothstep(0.006f, 0.002f, (abs((fract(((((_e1434 * 45.454544f) - (atan2(_e1436, _e1438) * 0.15915494f)) + 0.25f) + (0.8f * _e1416))) - 0.5f)) * 0.022f)) * smoothstep(0.037f, 0.03f, _e1434))) * 1.5f) + (0.45f * exp((_e1457 * -100f))))) * _e1416));
let _e1466 = grAny;
if (_e1466 > 0f) {
let _e1470 = max((_e611 - 1f), 0f);
return ((_e1465 * 1.15f) * mix(exp((_e1470 * -0.35f)), 1f, max(max(_e520, (_e528 * 0.6f)), max(_e478, 0f))));
}
let _e1482 = max((_e611 - 1f), 0f);
return ((_e1465 * 1.15f) * exp((_e1482 * -0.35f)));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_156: vec3<f32>;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: vec3<f32>;
var param_161: vec2<f32>;
var param_162: vec3<f32>;
var param_163: vec2<f32>;
var param_164: vec3<f32>;
let _e403 = given.uKind[0i];
param_156 = _e403;
let _e404 = grDeep_f((&param_156));
grK0_ = _e404;
let _e407 = given.uKind[1i];
param_157 = _e407;
let _e408 = grDeep_f((&param_157));
grK1_ = _e408;
let _e411 = given.uKind[2i];
param_158 = _e411;
let _e412 = grDeep_f((&param_158));
grK2_ = _e412;
let _e415 = given.uKind[3i];
param_159 = _e415;
let _e416 = grDeep_f((&param_159));
grK3_ = _e416;
let _e419 = given.uKind[4i];
param_160 = _e419;
let _e420 = grDeep_f((&param_160));
grK4_ = _e420;
let _e423 = given.uOwn[0i];
let _e427 = given.uOwn[1i];
let _e432 = given.uOwn[2i];
let _e436 = given.uOwn[3i];
let _e442 = given.uOwn[4i];
let _e446 = given.uOwn[5i];
let _e451 = given.uOwn[6i];
let _e455 = given.uOwn[7i];
grAny = clamp((4f * max(max(max(abs(_e423), abs(_e427)), max(abs(_e432), abs(_e436))), max(max(abs(_e442), abs(_e446)), max(abs(_e451), abs(_e455))))), 0f, 1f);
grWide = (0.12f * exp2((-(_e423) * select(1.35f, 1.1f, (_e423 > 0f)))));
let _e469 = given.uVar;
if (_e469 < 0.5f) {
let _e471 = (*p_7);
param_161 = _e471;
let _e472 = grRings_f((&param_161));
param_162 = _e472;
let _e473 = screenOf_f((&param_162));
return _e473;
}
let _e474 = (*p_7);
param_163 = _e474;
let _e475 = grDelta_f((&param_163));
param_164 = _e475;
let _e476 = screenOf_f((&param_164));
return _e476;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_165: f32;
var phi_5734_: f32;
let _e395 = given.uStand[0u];
param_165 = _e395;
let _e396 = rot_f((&param_165));
let _e397 = (*p_8);
(*p_8) = (_e396 * _e397);
let _e401 = given.uBend[0u];
if (_e401 > 1.5f) {
let _e403 = (6.2831855f / _e401);
let _e404 = (*p_8);
let _e405 = length(_e404);
if (_e405 > 0.00001f) {
let _e408 = (*p_8)[1u];
let _e410 = (*p_8)[0u];
phi_5734_ = atan2(_e408, _e410);
} else {
phi_5734_ = 0f;
}
let _e413 = phi_5734_;
let _e420 = abs(((_e413 - (floor((_e413 / _e403)) * _e403)) - (3.1415927f / _e401)));
(*p_8) = (vec2<f32>(cos(_e420), sin(_e420)) * _e405);
}
let _e427 = given.uBend[1u];
let _e429 = (*p_8);
let _e430 = (*p_8);
let _e435 = (*p_8);
(*p_8) = (_e435 * max(0.2f, (1f + ((0.55f * _e427) * dot(_e429, _e430)))));
let _e439 = given.uBend[2u];
let _e442 = (*p_8)[1u];
let _e445 = given.uTime;
let _e449 = (*p_8)[1u];
let _e457 = (*p_8)[0u];
let _e462 = (*p_8)[0u];
let _e471 = (*p_8);
(*p_8) = (_e471 + (vec2<f32>((sin(((_e442 * 9f) + (_e445 * 0.53f))) + (0.6f * sin(((_e449 * 21f) - (_e445 * 0.71f))))), (sin(((_e457 * 8f) - (_e445 * 0.47f))) + (0.6f * sin(((_e462 * 19f) + (_e445 * 0.67f)))))) * (0.02f * _e439)));
let _e473 = (*p_8);
let _e476 = given.uStand[3u];
let _e480 = given.uStand;
return ((_e473 / vec2(_e476)) + _e480.yz);
}
fn main_1() {
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
var param_169: vec2<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: vec2<f32>;
var phi_5545_: vec2<f32>;
var phi_5546_: vec3<f32>;
let _e400 = gl_FragCoord_1[0u];
let _e403 = given.uRes[1u];
let _e405 = gl_FragCoord_1[1u];
let _e407 = gl_FragCoord_1;
let _e412 = vec4<f32>(_e400, (_e403 - _e405), _e407.z, _e407.w).xy;
let _e414 = given.uRes;
let _e418 = ((_e412 - (_e414 * 0.5f)) / vec2(_e403));
let _e420 = given.uSize;
let _e423 = (_e418 / vec2((0.5f + _e420)));
let _e425 = given.uWorld;
let _e426 = (_e425 > 0.5f);
phi_5545_ = _e423;
if _e426 {
param_166 = _e423;
let _e427 = worldStand_f((&param_166));
phi_5545_ = _e427;
}
let _e429 = phi_5545_;
param_167 = _e429;
let _e430 = render_f((&param_167));
let _e431 = max(_e430, vec3<f32>(0f, 0f, 0f));
phi_5546_ = _e431;
if _e426 {
param_168 = _e431;
param_169 = _e418;
let _e432 = worldColour_f((&param_168), (&param_169));
phi_5546_ = _e432;
}
let _e434 = phi_5546_;
param_170 = _e434;
let _e436 = given.uHue;
param_171 = _e436;
let _e437 = hueShift_f((&param_170), (&param_171));
param_172 = _e437;
let _e438 = grade_f((&param_172));
let _e440 = given.uTime;
param_173 = (_e412 + vec2((fract(_e440) * 91.7f)));
let _e445 = hash21_f((&param_173));
let _e450 = clamp((_e438 + vec3(((_e445 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e450.x, _e450.y, _e450.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
