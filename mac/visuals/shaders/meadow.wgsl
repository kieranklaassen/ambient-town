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
var<private> mDay: f32;
var<private> mSnow: f32;
var<private> mNight: f32;
var<private> mDye: f32;
var<private> mAir: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e385 = (*p);
(*p) = fract((_e385 * vec2<f32>(105.354f, 406.228f)));
let _e388 = (*p);
let _e389 = (*p);
let _e392 = (*p);
(*p) = (_e392 + vec2(dot(_e388, (_e389 + vec2<f32>(47.04f, 47.04f)))));
let _e396 = (*p)[0u];
let _e398 = (*p)[1u];
return fract((_e396 * _e398));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e385 = (*c);
let _e393 = (*c)[2u];
let _e397 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e385.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e397)) * _e393);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e387 = (*c_1);
let _e392 = (*c_1);
let _e398 = (*c_1)[2u];
let _e400 = (*c_1)[1u];
let _e403 = mix(vec4<f32>(_e387.z, _e387.y, -1f, 0.6666667f), vec4<f32>(_e392.y, _e392.z, 0f, -0.33333334f), vec4(step(_e398, _e400)));
q = _e403;
let _e406 = (*c_1)[0u];
let _e411 = (*c_1)[0u];
let _e416 = q[0u];
let _e417 = (*c_1)[0u];
r = mix(vec4<f32>(_e403.x, _e403.y, _e403.w, _e406), vec4<f32>(_e411, _e403.y, _e403.z, _e403.x), vec4(step(_e416, _e417)));
let _e422 = r[0u];
let _e424 = r[3u];
let _e426 = r[1u];
let _e428 = (_e422 - min(_e424, _e426));
let _e430 = r[2u];
let _e431 = r[3u];
let _e432 = r[1u];
let _e439 = r[0u];
let _e442 = r[0u];
return vec3<f32>(abs((_e430 + ((_e431 - _e432) / ((6f * _e428) + 0.000001f)))), (_e428 / (_e439 + 0.000001f)), _e442);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4618_: bool;
let _e389 = given.uCalm;
let _e390 = (_e389 <= 0f);
phi_4618_ = _e390;
if _e390 {
let _e392 = given.uPull;
phi_4618_ = (_e392 <= 0f);
}
let _e395 = phi_4618_;
if _e395 {
let _e396 = (*c_2);
return _e396;
}
let _e397 = (*c_2);
param = _e397;
let _e398 = gradeToHsv_f((&param));
h = _e398;
let _e400 = given.uArcMid;
let _e402 = given.uArcWide;
let _e404 = h[0u];
let _e412 = h[1u];
let _e415 = h[2u];
param_1 = vec3<f32>(fract((_e400 + (_e402 * sin((6.2831855f * (_e404 - 0.32f)))))), (_e412 * 0.9f), _e415);
let _e417 = gradeToRgb_f((&param_1));
let _e418 = (*c_2);
let _e420 = given.uPull;
(*c_2) = mix(_e418, _e417, vec3(_e420));
let _e423 = (*c_2);
let _e425 = (*c_2);
(*c_2) = mix(_e425, vec3(dot(_e423, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e389));
let _e429 = min(_e389, 0.5f);
let _e430 = (*c_2);
return ((_e430 * (1f - (0.2f * _e429))) + vec3((0.024f * _e429)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e386 = (*turn);
let _e387 = (_e386 * 6.2831855f);
let _e388 = cos(_e387);
let _e389 = (*c_3);
let _e391 = (*c_3);
let _e396 = (*c_3);
return (((_e389 * _e388) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e391) * sin(_e387))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e396)) * (1f - _e388)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e385 = (*c_4);
return dot(_e385, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5544_: f32;
var phi_5545_: vec3<f32>;
var phi_5546_: f32;
let _e389 = (*c_5);
let _e393 = given.uTouch[0u];
(*c_5) = (min(_e389, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e393)));
let _e397 = (*c_5);
let _e400 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e397, vec3((1f + (select(1.1f, 0.7f, (_e400 < 0f)) * _e400)))), vec3<f32>(0f, 0f, 0f));
let _e408 = (*c_5);
param_2 = _e408;
let _e409 = worldLight_f((&param_2));
let _e412 = given.uTouch[3u];
phi_5544_ = _e409;
if (_e412 > 0f) {
let _e414 = (*c_5);
(*c_5) = max((_e414 + vec3((_e412 * (1f - (2f * min(_e409, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e422 = (*c_5);
param_3 = _e422;
let _e423 = worldLight_f((&param_3));
phi_5544_ = _e423;
}
let _e425 = phi_5544_;
let _e427 = given.uToned;
if (_e427 > 0f) {
let _e429 = clamp(_e425, 0f, 1f);
if (_e429 < 0.5f) {
let _e433 = given.uTones[0i];
let _e436 = given.uTones[1i];
phi_5545_ = mix(_e433, _e436, vec3(smoothstep(0f, 0.5f, _e429)));
} else {
let _e442 = given.uTones[1i];
let _e445 = given.uTones[2i];
phi_5545_ = mix(_e442, _e445, vec3(smoothstep(0.5f, 1f, _e429)));
}
let _e450 = phi_5545_;
let _e451 = (*c_5);
(*c_5) = mix(_e451, _e450, vec3(_e427));
}
let _e454 = (*c_5);
param_4 = _e454;
let _e455 = worldLight_f((&param_4));
let _e457 = (*c_5);
let _e460 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e455), _e457, vec3((1f + (select(1.2f, 1f, (_e460 < 0f)) * _e460)))), vec3<f32>(0f, 0f, 0f));
let _e470 = given.uMist[3u];
if (_e470 > 0f) {
let _e473 = (*p_1)[1u];
let _e475 = clamp((0.5f + _e473), 0f, 1f);
let _e477 = given.uMistFrom;
if (_e477 < 0f) {
phi_5546_ = mix(1f, (1f - _e475), -(_e477));
} else {
phi_5546_ = mix(1f, _e475, _e477);
}
let _e484 = phi_5546_;
let _e485 = (*c_5);
let _e487 = given.uMist;
(*c_5) = mix(_e485, _e487.xyz, vec3(clamp((_e470 * mix(1f, (1.4f * _e484), abs(_e477))), 0f, 1f)));
}
let _e496 = (*c_5);
let _e498 = given.uEdge;
let _e499 = (*p_1);
return (_e496 * (1f - (_e498 * smoothstep(0.3f, 1.05f, length((_e499 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e385 = (*light);
(*light) = max(_e385, vec3<f32>(0f, 0f, 0f));
let _e387 = (*light);
let _e388 = (*light);
let _e392 = (*light);
(*light) = ((_e387 * (vec3<f32>(1f, 1f, 1f) + (_e388 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e392));
let _e395 = (*light);
return pow(_e395, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e385 = (*a);
let _e386 = cos(_e385);
let _e387 = (*a);
let _e388 = sin(_e387);
return mat2x2<f32>(vec2<f32>(_e386, -(_e388)), vec2<f32>(_e388, _e386));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e385 = (*n);
return fract((sin((_e385 * 127.1f)) * 43758.547f));
}
fn mFall_f(p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_5: f32;
var v: vec2<f32>;
var param_6: vec2<f32>;
var param_7: f32;
var phi_4793_: vec3<f32>;
var phi_4792_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
phi_4793_ = vec3<f32>(0f, 0f, 0f);
phi_4792_ = 0i;
loop {
let _e391 = phi_4793_;
let _e393 = phi_4792_;
local = _e391;
if (_e393 < 4i) {
let _e395 = f32(_e393);
let _e398 = (*p_2);
let _e401 = given.uTime;
let _e407 = (*p_2)[1u];
q_1 = ((_e398 * (17f - (4f * _e395))) + vec2<f32>(((_e401 * (0.25f + (0.12f * _e395))) + (0.6f * sin((((_e401 * 0.21f) + (_e407 * 3f)) + _e395)))), ((_e401 * (0.7f + (0.25f * _e395))) + (_e395 * 7.7f))));
let _e422 = q_1[0u];
let _e423 = floor(_e422);
param_5 = ((_e423 * 1.7f) + (_e395 * 31f));
let _e427 = hash11_f((&param_5));
let _e430 = q_1[1u];
q_1[1u] = (_e430 + (_e427 * 9f));
let _e432 = q_1[1u];
let _e433 = floor(_e432);
let _e439 = q_1;
v = (fract(_e439) - vec2<f32>(0.5f, 0.5f));
param_6 = (vec2<f32>(_e423, (_e433 - (floor((_e433 / 4096f)) * 4096f))) + vec2((_e395 * 13f)));
let _e445 = hash21_f((&param_6));
let _e451 = ((_e401 * (0.5f + _e445)) + (_e445 * 40f));
param_7 = _e451;
let _e452 = rot_f((&param_7));
let _e453 = v;
v = (_e452 * (_e453 - ((vec2<f32>(fract((_e445 * 77.7f)), fract((_e445 * 331f))) - vec2<f32>(0.5f, 0.5f)) * 0.5f)));
let _e465 = mSnow;
let _e468 = v[1u];
v[1u] = (_e468 * mix((1.2f + (0.9f * sin((_e451 * 1.3f)))), 1f, _e465));
let _e473 = v;
let _e480 = given.uKind[2i];
let _e482 = mSnow;
local_1 = (_e391 + ((mix(vec3<f32>(0.95f, 0.95f, 0.95f), (_e480 * 1.1f), vec3(mix(0.75f, 0.05f, _e482))) * (smoothstep(0.13f, (0.08f - (_e395 * 0.020000001f)), length(_e473)) * step(0.45f, _e445))) * (0.35f + (0.2f * _e395))));
continue;
} else {
break;
}
continuing {
let _e496 = local_1;
phi_4793_ = _e496;
phi_4792_ = (_e393 + 1i);
}
}
let _e493 = local;
return _e493;
}
fn mMotes_f(p_3: ptr<function, vec2<f32>>, n_1: ptr<function, f32>, seed: ptr<function, f32>, much: ptr<function, f32>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_8: vec2<f32>;
let _e390 = (*p_3);
let _e391 = (*n_1);
let _e394 = given.uTime;
let _e398 = (*seed);
let _e402 = ((_e390 * _e391) + vec2<f32>((_e394 * 0.03f), ((_e394 * -0.018f) * (1f + _e398))));
let _e406 = (*seed);
param_8 = (floor(_e402) + vec2((_e406 * 13.1f)));
let _e410 = hash21_f((&param_8));
let _e412 = fract((_e410 * 91.7f));
let _e414 = fract((_e410 * 517.3f));
let _e430 = length(((fract(_e402) - vec2<f32>(0.5f, 0.5f)) - (((vec2<f32>(_e410, _e412) - vec2<f32>(0.5f, 0.5f)) * 0.44f) + (vec2<f32>(sin(((_e394 * 0.31f) + (_e410 * 40f))), cos(((_e394 * 0.27f) + (_e412 * 40f)))) * 0.08f))));
let _e431 = (*n_1);
let _e435 = max((1f - (_e430 * 5f)), 0f);
let _e443 = (0.5f + (0.5f * sin(((_e394 * (0.5f + (0.7f * _e410))) + (_e412 * 50f)))));
let _e457 = (*much);
let _e461 = (*tint);
return (mix(vec3<f32>(1f, 0.8f, 0.3f), _e461, vec3((0.6f * step(0.5f, _e412)))) * (((((2.2f * smoothstep(0.0055f, 0.002f, (_e430 / _e431))) * (0.4f + (0.6f * _e414))) + (((0.35f * _e435) * _e435) * _e435)) * (0.25f + ((0.75f * _e443) * _e443))) * step((1f - _e457), _e414)));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e385 = (*k);
(*k) = clamp(_e385, 0f, 4f);
let _e387 = (*k);
let _e389 = i32(floor(_e387));
let _e392 = given.uKind[_e389];
let _e397 = given.uKind[min((_e389 + 1i), 4i)];
let _e398 = (*k);
return mix(_e392, _e397, vec3(fract(_e398)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_232_: bool;
var phi_239_: bool;
var phi_246_: bool;
let _e386 = (*uv)[0u];
let _e387 = (_e386 < 0f);
phi_232_ = _e387;
if !(_e387) {
let _e389 = (*uv)[0u];
phi_232_ = (_e389 > 1f);
}
let _e392 = phi_232_;
phi_239_ = _e392;
if !(_e392) {
let _e395 = (*uv)[1u];
phi_239_ = (_e395 < 0f);
}
let _e398 = phi_239_;
phi_246_ = _e398;
if !(_e398) {
let _e401 = (*uv)[1u];
phi_246_ = (_e401 > 1f);
}
let _e404 = phi_246_;
if _e404 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e405 = (*uv);
let _e406 = textureSample(uMapT, uMapS, _e405);
return _e406;
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e390 = (*p_4);
let _e391 = floor(_e390);
let _e392 = (*p_4);
let _e393 = fract(_e392);
f = ((_e393 * _e393) * (vec2<f32>(3f, 3f) - (_e393 * 2f)));
param_9 = _e391;
let _e398 = hash21_f((&param_9));
param_10 = (_e391 + vec2<f32>(1f, 0f));
let _e400 = hash21_f((&param_10));
let _e402 = f[0u];
param_11 = (_e391 + vec2<f32>(0f, 1f));
let _e405 = hash21_f((&param_11));
param_12 = (_e391 + vec2<f32>(1f, 1f));
let _e407 = hash21_f((&param_12));
let _e408 = f[0u];
let _e411 = f[1u];
return mix(mix(_e398, _e400, _e402), mix(_e405, _e407, _e408), _e411);
}
fn mHour_f(was: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, e: ptr<function, f32>, sun: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var q_2: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var phi_4791_: vec3<f32>;
var phi_4790_: i32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e396 = (*p_5);
let _e397 = (*sun);
let _e399 = length((_e396 - _e397));
let _e400 = mDay;
if (_e400 > 0f) {
let _e402 = (*e);
let _e407 = given.uLevel;
let _e412 = (*p_5)[0u];
let _e415 = given.uTime;
let _e418 = (*e);
let _e421 = vec2<f32>(((_e412 * 1.5f) + (_e415 * 0.008f)), ((_e418 * 5f) + 1f));
param_13 = _e421;
let _e422 = noise_f((&param_13));
param_14 = ((_e421 * 2.2f) + vec2<f32>(7f, 7f));
let _e426 = noise_f((&param_14));
param_15 = (_e421 * 5.1f);
let _e430 = noise_f((&param_15));
let _e432 = (((0.55f * _e422) + (0.3f * _e426)) + (0.15f * _e430));
let _e438 = (*e);
let _e452 = (*was);
let _e453 = mSnow;
let _e456 = mDay;
(*was) = mix(_e452, ((mix((mix(vec3<f32>(1.35f, 1.38f, 1.3f), vec3<f32>(0.3f, 0.6f, 1f), vec3(smoothstep(0f, 0.55f, _e402))) * (0.88f + (0.35f * _e407))), (vec3<f32>(1.8f, 1.78f, 1.75f) - vec3((0.9f * smoothstep(0.55f, 0.9f, _e432)))), vec3(((smoothstep(0.45f, 0.72f, _e432) * smoothstep(0.02f, 0.14f, _e438)) * 0.8f))) + ((vec3<f32>(0.5f, 0.45f, 0.35f) * exp((_e399 * -2.5f))) * (0.4f + (1.6f * _e407)))) * mix(1f, 0.82f, _e453)), vec3(_e456));
}
let _e459 = mNight;
if (_e459 > 0f) {
let _e461 = (*e);
let _e470 = given.uLevel;
let _e476 = given.uOwn[5i];
phi_4791_ = (mix(vec3<f32>(0.03f, 0.055f, 0.085f), vec3<f32>(0.004f, 0.008f, 0.02f), vec3(smoothstep(0f, 0.45f, _e461))) + (((vec3<f32>(0.07f, 0.09f, 0.12f) * exp((_e399 * -3.5f))) * (0.6f + (0.8f * _e470))) * (1f - smoothstep(0.1f, 0.6f, -(_e476)))));
phi_4790_ = 0i;
loop {
let _e483 = phi_4791_;
let _e485 = phi_4790_;
local_2 = _e483;
if (_e485 < 2i) {
let _e487 = (*p_5);
let _e488 = f32(_e485);
let _e494 = ((_e487 * (19f + (17f * _e488))) + vec2((_e488 * 5.3f)));
param_16 = (floor(_e494) + vec2<f32>(3f, 3f));
let _e499 = hash21_f((&param_16));
let _e501 = fract((_e499 * 91.3f));
let _e517 = given.uTime;
let _e526 = (*e);
local_3 = (_e483 + (((((vec3<f32>(0.8f, 0.88f, 1f) * smoothstep(0.075f, 0f, length(((fract(_e494) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e501, fract((_e499 * 517f))) - vec2<f32>(0.5f, 0.5f)) * 0.6f))))) * step(0.55f, _e499)) * (0.15f + (_e501 * _e501))) * (0.75f + (0.25f * sin(((_e517 * (0.4f + _e501)) + (_e499 * 40f)))))) * smoothstep(0.03f, 0.25f, _e526)));
continue;
} else {
break;
}
continuing {
let _e638 = local_3;
phi_4791_ = _e638;
phi_4790_ = (_e485 + 1i);
}
}
let _e531 = (*was);
let _e532 = mNight;
let _e535 = local_2;
(*was) = mix(_e531, _e535, vec3(_e532));
}
let _e539 = given.uOwn[5i];
if (_e539 < 0f) {
let _e541 = (*p_5);
let _e543 = (*sun)[0u];
let _e546 = (*sun)[1u];
let _e550 = -(_e539);
let _e555 = ((_e541 - vec2<f32>((-0.75f * _e543), (_e546 + 0.2f))) / vec2(((0.24f * smoothstep(0f, 0.6f, _e550)) + 0.01f)));
q_2 = _e555;
let _e556 = dot(_e555, _e555);
let _e560 = smoothstep(1.01f, 0.985f, _e556);
let _e565 = q_2[0u];
param_17 = (_e555 * 2.5f);
let _e568 = noise_f((&param_17));
let _e572 = q_2[1u];
let _e574 = q_2[0u];
param_18 = vec2<f32>(((_e565 * 1.4f) + (2f * _e568)), (((_e572 * 5f) + (_e574 * 1.2f)) + 7f));
let _e579 = noise_f((&param_18));
param_19 = ((_e555 * 2.1f) + vec2<f32>(11f, 11f));
let _e582 = noise_f((&param_19));
let _e583 = (*sun)[0u];
let _e594 = given.uKind[3i];
let _e604 = given.uLevel;
let _e608 = (*was);
let _e609 = mDay;
let _e612 = (*was);
let _e613 = mDay;
(*was) = mix(_e608, (((((mix(vec3<f32>(0.85f, 0.82f, 0.75f), _e594, vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.55f + (0.35f * _e579)) + (0.25f * _e582))) * (0.1f + clamp(((dot(vec3<f32>(_e555.x, _e555.y, sqrt(max((1f - _e556), 0f))), normalize(vec3<f32>(select(-0.6f, 0.6f, (_e583 > 0f)), 0.3f, 0.6f))) * 1.1f) + 0.08f), 0f, 1f))) * (0.7f + (0.8f * _e604))) * mix(0.75f, 1.3f, _e609)) + (_e612 * mix(0.35f, 0.75f, _e613))), vec3((_e560 * smoothstep(0f, 0.15f, _e550))));
let _e629 = mDay;
let _e633 = (*was);
(*was) = (_e633 + ((((vec3<f32>(0.08f, 0.0768f, 0.0672f) * exp((-3f * max((sqrt(_e556) - 1f), 0f)))) * (1f - _e560)) * (1f - _e629)) * _e550));
}
let _e635 = (*was);
return _e635;
}
fn mSky_f(p_6: ptr<function, vec2<f32>>, e_1: ptr<function, f32>, sun_1: ptr<function, vec2<f32>>, reeds: ptr<function, f32>) -> vec3<f32> {
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec3<f32>;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: vec2<f32>;
var phi_1082_: bool;
let _e394 = (*reeds);
let _e397 = (*reeds);
let _e400 = (*reeds);
let _e403 = (*reeds);
let _e405 = (*e_1);
let _e409 = (*reeds);
let _e412 = (*e_1);
let _e416 = (*e_1);
let _e420 = (*p_6);
let _e421 = (*sun_1);
let _e424 = length(((_e420 - _e421) * vec2<f32>(1f, 1.25f)));
let _e429 = (*reeds);
let _e437 = given.uLevel;
let _e441 = (*reeds);
let _e447 = (*reeds);
let _e450 = ((mix(mix(mix(mix(vec3<f32>(0.9f, 0.32f, 0.055f), vec3<f32>(0.85f, 0.3f, 0.12f), vec3(_e394)), mix(vec3<f32>(0.21f, 0.05f, 0.065f), vec3<f32>(0.13f, 0.03f, 0.1f), vec3(_e397)), vec3(smoothstep(0f, mix(0.16f, 0.13f, _e403), _e405))), mix(vec3<f32>(0.03f, 0.022f, 0.075f), vec3<f32>(0.016f, 0.011f, 0.055f), vec3(_e409)), vec3(smoothstep(0.07f, 0.27f, _e412))), mix(vec3<f32>(0.004f, 0.014f, 0.045f), vec3<f32>(0.002f, 0.006f, 0.028f), vec3(_e400)), vec3(smoothstep(0.18f, 0.56f, _e416))) + (((vec3<f32>(1f, 0.5f, 0.15f) * ((0.5f * exp((_e424 * -5.5f))) + (mix(0.1f, 0.04f, _e429) * exp((_e424 * -2.4f))))) * (0.7f + (0.6f * _e437))) * mix(1f, 1.25f, _e441))) + ((vec3<f32>(2.6f, 1.5f, 0.5f) * smoothstep(0.05f, 0.04f, _e424)) * (1f - _e447)));
let _e452 = (*p_6)[0u];
let _e455 = given.uTime;
let _e458 = (*e_1);
let _e461 = vec2<f32>(((_e452 * 1.2f) + (_e455 * 0.006f)), ((_e458 * 9f) + 3f));
param_20 = _e461;
let _e462 = noise_f((&param_20));
param_21 = ((_e461 * 2.3f) + vec2<f32>(5f, 5f));
let _e466 = noise_f((&param_21));
let _e468 = ((0.62f * _e462) + (0.38f * _e466));
let _e470 = (*e_1);
let _e473 = (*e_1);
let _e475 = ((smoothstep(0.5f, 0.78f, _e468) * smoothstep(0.04f, 0.13f, _e470)) * smoothstep(0.5f, 0.2f, _e473));
let _e482 = (mix(vec3<f32>(1f, 0.33f, 0.13f), vec3<f32>(0.05f, 0.025f, 0.06f), vec3(smoothstep(0.55f, 0.85f, _e468))) * (0.2f + exp((_e424 * -1.7f))));
let _e485 = given.uOwn[2i];
let _e486 = (_e485 != 0f);
phi_1082_ = _e486;
if !(_e486) {
let _e490 = given.uOwn[5i];
phi_1082_ = (_e490 < 0f);
}
let _e493 = phi_1082_;
if _e493 {
let _e494 = (*reeds);
param_22 = mix(_e450, _e482, vec3((_e475 * mix(0.7f, 0.45f, _e494))));
let _e499 = (*p_6);
param_23 = _e499;
let _e500 = (*e_1);
param_24 = _e500;
let _e501 = (*sun_1);
param_25 = _e501;
let _e502 = mHour_f((&param_22), (&param_23), (&param_24), (&param_25));
return _e502;
}
let _e503 = (*reeds);
return mix(_e450, _e482, vec3((_e475 * mix(0.7f, 0.45f, _e503))));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var sun_2: vec2<f32>;
var param_26: vec2<f32>;
var ps: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var m: vec4<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var m_1: vec4<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var v_1: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: vec3<f32>;
var param_60: vec2<f32>;
var param_61: vec3<f32>;
var phi_4795_: f32;
var phi_4794_: f32;
var phi_4796_: vec3<f32>;
var phi_4816_: vec3<f32>;
var phi_4797_: vec3<f32>;
var phi_4798_: vec3<f32>;
var phi_4806_: vec3<f32>;
var phi_4817_: vec3<f32>;
var phi_4804_: i32;
var phi_5321_: f32;
var phi_5320_: f32;
var phi_5316_: f32;
var phi_5315_: i32;
var local_4: f32;
var local_5: f32;
var phi_4812_: vec3<f32>;
var phi_4808_: vec3<f32>;
var phi_4818_: vec3<f32>;
var phi_4881_: vec3<f32>;
var phi_4825_: vec3<f32>;
var phi_4826_: vec3<f32>;
var phi_4833_: vec3<f32>;
var phi_4831_: vec3<f32>;
var phi_4835_: vec3<f32>;
var phi_4866_: vec3<f32>;
var phi_4836_: vec3<f32>;
var phi_4871_: vec3<f32>;
var phi_2056_: bool;
var phi_4867_: vec3<f32>;
var phi_4872_: vec3<f32>;
var phi_4884_: vec3<f32>;
var phi_2287_: bool;
var phi_4902_: vec3<f32>;
var phi_4901_: vec3<f32>;
var phi_4896_: i32;
var phi_4910_: f32;
var phi_4912_: f32;
var phi_4913_: f32;
var phi_4914_: f32;
var phi_4916_: f32;
var phi_5022_: f32;
var phi_4989_: vec3<f32>;
var phi_4931_: f32;
var phi_4918_: vec3<f32>;
var phi_4917_: i32;
var phi_5021_: f32;
var phi_5020_: f32;
var phi_5024_: f32;
var phi_5025_: f32;
var phi_5029_: f32;
var phi_5031_: f32;
var phi_5032_: f32;
var phi_5037_: f32;
var phi_5061_: f32;
var phi_5056_: f32;
var phi_5184_: f32;
var phi_5149_: f32;
var phi_5076_: f32;
var phi_5058_: f32;
var phi_5072_: f32;
var phi_5073_: f32;
var phi_5195_: f32;
var phi_5134_: f32;
var phi_3205_: bool;
var phi_5082_: f32;
var phi_5091_: vec3<f32>;
var phi_5097_: vec3<f32>;
var phi_5098_: vec3<f32>;
var phi_5099_: vec3<f32>;
var phi_5105_: vec3<f32>;
var phi_5107_: vec3<f32>;
var phi_5109_: vec3<f32>;
var phi_5111_: vec3<f32>;
var phi_5264_: f32;
var phi_5263_: vec3<f32>;
var local_6: vec3<f32>;
var local_7: f32;
var phi_4982_: f32;
var phi_4967_: vec3<f32>;
var phi_4942_: f32;
var phi_4970_: f32;
var phi_4943_: f32;
var phi_4962_: f32;
var local_8: vec3<f32>;
var phi_4991_: vec3<f32>;
var phi_4899_: vec3<f32>;
var local_9: vec3<f32>;
var phi_4903_: vec3<f32>;
var local_10: vec3<f32>;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: vec3<f32>;
let _e427 = given.uVar;
let _e428 = step(0.5f, _e427);
let _e431 = given.uRes[0u];
let _e434 = given.uRes[1u];
let _e435 = (_e431 / _e434);
let _e436 = mix(-0.07f, -0.1f, _e428);
let _e437 = mix(0.4f, 0.5f, _e428);
let _e440 = given.uOwn[2i];
mDay = max(_e440, 0f);
mNight = max(-(_e440), 0f);
let _e446 = given.uOwn[3i];
mSnow = max(_e446, 0f);
mDye = max(-(_e446), 0f);
let _e450 = mDay;
let _e453 = mNight;
mAir = mix(mix(vec3<f32>(0.34f, 0.25f, 0.21f), vec3<f32>(1.25f, 1.2f, 1.1f), vec3(_e450)), vec3<f32>(0.075f, 0.1f, 0.15f), vec3(_e453));
let _e458 = given.uOwn[4i];
phi_4795_ = _e437;
phi_4794_ = _e436;
if (_e458 != 0f) {
phi_4795_ = (_e437 * exp2((_e458 * 1.1f)));
phi_4794_ = (_e436 + (select(0.27f, 0.36f, (_e458 > 0f)) * _e458));
}
let _e468 = phi_4795_;
let _e470 = phi_4794_;
let _e476 = mix(vec2<f32>(0.3f, (_e470 + 0.085f)), vec2<f32>(-0.3f, (_e470 - 0.05f)), vec2(_e428));
sun_2 = _e476;
let _e478 = given.uHits;
let _e480 = given.uCue;
let _e481 = max(_e478, _e480);
let _e484 = (*p_7)[1u];
let _e486 = (_e428 * step(_e484, _e470));
let _e487 = (_e468 * 0.9f);
let _e488 = (*p_7)[1u];
let _e491 = (_e487 / max((_e470 - _e488), 0.004f));
let _e493 = (*p_7)[0u];
let _e494 = (_e493 * _e491);
let _e501 = (1f - _e481);
let _e504 = (length(vec2<f32>(((_e494 * 1.1111112f) - 0.5f), ((_e491 - 3.2f) * 0.8f))) - (_e501 * 3.6f));
let _e512 = (((_e486 * _e481) * sin((_e504 * 11f))) * exp(-(pow((_e504 * 1.4f), 2f))));
let _e515 = given.uTime;
let _e518 = (_e494 * 2.2222223f);
param_26 = vec2<f32>(_e518, (_e491 * 5f));
let _e521 = noise_f((&param_26));
let _e524 = sin((((_e491 * 21f) + (_e515 * 0.5f)) + (2f * _e521)));
let _e525 = (*p_7);
let _e526 = (*p_7)[0u];
let _e532 = (*p_7)[1u];
let _e538 = mix(_e525, vec2<f32>(((_e526 + (0.002f * _e524)) + (0.02f * _e512)), (((2f * _e470) - _e532) + (0.03f * _e512))), vec2(_e486));
ps = _e538;
let _e540 = ps[1u];
param_27 = _e538;
param_28 = max((_e540 - _e470), 0f);
param_29 = _e476;
param_30 = _e428;
let _e543 = mSky_f((&param_27), (&param_28), (&param_29), (&param_30));
let _e547 = (_e543 * mix(1f, (0.6f + (0.3f * _e512)), _e486));
let _e548 = (*p_7)[0u];
let _e550 = sun_2[0u];
let _e552 = abs((_e548 - _e550));
let _e555 = exp((_e552 * -1.6f));
let _e556 = (_e486 > 0f);
let _e557 = mSnow;
phi_4796_ = _e547;
if (_e556 && (_e557 > 0f)) {
let _e560 = mAir;
param_31 = vec2<f32>(_e518, (_e491 * 3f));
let _e564 = noise_f((&param_31));
param_32 = (vec2<f32>((_e494 * 1.2222223f), (_e491 * 1.3f)) + vec2<f32>(5f, 5f));
let _e571 = noise_f((&param_32));
let _e578 = mSnow;
phi_4796_ = mix(_e547, ((_e560 * vec3<f32>(0.62f, 0.72f, 0.82f)) * ((0.75f + (0.4f * _e564)) - (0.35f * smoothstep(0.03f, 0f, abs((_e571 - 0.5f)))))), vec3((0.7f * _e578)));
}
let _e583 = phi_4796_;
let _e584 = mDye;
phi_4816_ = _e583;
if (_e556 && (_e584 > 0f)) {
let _e589 = given.uKind[0i];
let _e592 = mDye;
phi_4816_ = (_e583 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e589 * 1f)), vec3(_e592)));
}
let _e597 = phi_4816_;
let _e602 = (mix(vec3<f32>(0.2f, 0.085f, 0.028f), vec3<f32>(0.035f, 0.018f, 0.035f), vec3(_e428)) * (0.6f + (0.9f * _e555)));
let _e603 = (_e440 != 0f);
phi_4797_ = _e602;
if _e603 {
let _e604 = mDay;
let _e610 = mNight;
phi_4797_ = mix(mix(_e602, vec3<f32>(0.95f, 1f, 1.02f), vec3(_e604)), (vec3<f32>(0.025f, 0.042f, 0.065f) * (0.7f + (0.5f * _e555))), vec3(_e610));
}
let _e614 = phi_4797_;
let _e617 = given.uOwn[6i];
let _e618 = (_e617 > 0f);
phi_4798_ = _e614;
if _e618 {
let _e619 = mAir;
phi_4798_ = mix(_e614, (_e619 * mix(vec3<f32>(0.95f, 0.95f, 1f), vec3<f32>(1.2f, 0.95f, 0.8f), vec3(((1f - abs(_e440)) * _e555)))), vec3((0.8f * _e617)));
}
let _e630 = phi_4798_;
let _e631 = mSnow;
phi_4806_ = _e630;
if (_e631 > 0f) {
let _e633 = mAir;
let _e635 = mSnow;
phi_4806_ = mix(_e630, (_e633 * vec3<f32>(0.8f, 0.88f, 1f)), vec3((0.6f * _e635)));
}
let _e640 = phi_4806_;
let _e641 = (*p_7)[1u];
let _e643 = abs((_e641 - _e470));
let _e645 = ps[0u];
param_33 = vec2<f32>(((_e645 * 2.6f) + 4f), 1f);
let _e649 = noise_f((&param_33));
let _e652 = ps[0u];
param_34 = vec2<f32>((_e652 * 17f), 5f);
let _e655 = noise_f((&param_34));
let _e657 = ((0.012f + (0.03f * _e649)) + (0.016f * _e655));
let _e663 = given.uOwn[5i];
phi_4812_ = _e597;
if (_e663 > 0f) {
phi_4817_ = _e597;
phi_4804_ = 0i;
loop {
let _e666 = phi_4817_;
let _e668 = phi_4804_;
local_14 = _e666;
if (_e668 < 2i) {
let _e670 = f32(_e668);
let _e671 = ps[0u];
phi_5321_ = (((_e671 * (1.5f + (0.9f * _e670))) + 3f) + (_e670 * 9f));
phi_5320_ = 0.5f;
phi_5316_ = 0f;
phi_5315_ = 0i;
loop {
let _e679 = phi_5321_;
let _e681 = phi_5320_;
let _e683 = phi_5316_;
let _e685 = phi_5315_;
local_4 = _e683;
local_5 = _e683;
if (_e685 < 4i) {
param_35 = vec2<f32>(_e679, (3f + (_e670 * 5f)));
let _e690 = noise_f((&param_35));
local_11 = ((_e679 * 2.1f) + 1.7f);
local_12 = (_e681 * 0.45f);
local_13 = (_e683 + (_e681 * (1f - abs(((2f * _e690) - 1f)))));
continue;
} else {
break;
}
continuing {
let _e2197 = local_11;
phi_5321_ = _e2197;
let _e2200 = local_12;
phi_5320_ = _e2200;
let _e2203 = local_13;
phi_5316_ = _e2203;
phi_5315_ = (_e685 + 1i);
}
}
let _e705 = local_4;
let _e708 = local_5;
let _e710 = ((((_e663 * (0.36f - (0.17f * _e670))) * _e705) * _e708) * 2.1f);
let _e715 = ps[0u];
param_36 = vec2<f32>(((_e715 * 34f) + (_e643 * 60f)), ((_e643 * 25f) + (_e670 * 7f)));
let _e723 = noise_f((&param_36));
let _e725 = (_e643 / max(_e710, 0.01f));
let _e730 = mSnow;
let _e733 = mAir;
let _e738 = mAir;
let _e746 = mSnow;
let _e747 = mDay;
local_10 = mix(_e666, mix(mix(((_e733 * vec3<f32>(0.16f, 0.2f, 0.27f)) * (0.7f + (0.6f * _e723))), ((_e738 * vec3<f32>(0.75f, 0.8f, 0.9f)) * (0.65f + (0.5f * _e723))), vec3((((smoothstep(0.35f, 0.7f, (_e725 + (0.35f * (_e723 - 0.5f)))) * mix(0.35f, 1f, _e730)) * (1f - (0.6f * _e670))) * mix(0.5f, 1f, max(_e746, _e747))))), _e640, vec3(((0.5f - (0.22f * _e670)) * (1.1f - (0.9f * clamp(_e725, 0f, 1f)))))), vec3(((smoothstep(0.003f, -0.003f, (_e643 - _e710)) * step(0.0001f, _e710)) * mix(1f, 0.75f, _e486))));
continue;
} else {
break;
}
continuing {
let _e2193 = local_10;
phi_4817_ = _e2193;
phi_4804_ = (_e668 + 1i);
}
}
let _e2209 = local_14;
phi_4812_ = _e2209;
}
let _e767 = phi_4812_;
let _e771 = mix((_e640 * 0.45f), vec3<f32>(0.02f, 0.02f, 0.045f), vec3((_e428 * 0.6f)));
let _e772 = mSnow;
phi_4808_ = _e771;
if (_e603 || (_e772 > 0f)) {
let _e775 = mAir;
let _e777 = mSnow;
let _e783 = mDay;
let _e784 = mNight;
let _e786 = mSnow;
phi_4808_ = mix(_e771, (((_e775 * vec3<f32>(0.16f, 0.2f, 0.19f)) * (1f - (0.3f * _e777))) + (_e640 * 0.25f)), vec3(max(max(_e783, _e784), _e786)));
}
let _e791 = phi_4808_;
phi_4818_ = _e791;
if _e618 {
phi_4818_ = mix(_e791, _e640, vec3((0.75f * _e617)));
}
let _e796 = phi_4818_;
let _e800 = mix(_e767, _e796, vec3((smoothstep((_e657 + 0.004f), (_e657 - 0.004f), _e643) * mix(1f, 0.8f, _e486))));
let _e804 = mSnow;
let _e806 = mDye;
let _e808 = clamp((((abs(_e440) + abs(_e617)) + _e804) + _e806), 0f, 1f);
let _e809 = (_e808 > 0f);
phi_4881_ = _e800;
if (_e556 && _e809) {
let _e811 = (*p_7)[0u];
let _e815 = (*p_7)[1u];
param_37 = vec2<f32>((((_e811 / _e435) * 0.94f) + 0.5f), clamp((0.1f + ((0.9f * (_e470 - _e815)) / (0.5f + _e470))), 0f, 1f));
let _e823 = piece_f((&param_37));
m = _e823;
let _e826 = m[3u];
let _e830 = mAir;
let _e835 = m[3u];
let _e837 = given.uEnergy;
phi_4881_ = mix(_e800, ((_e823.xyz / vec3(max(_e826, 0.03f))) * ((_e830 * 0.6f) + vec3<f32>(0.12f, 0.12f, 0.12f))), vec3((((_e808 * 0.42f) * clamp((_e835 * (0.65f + (0.6f * _e837))), 0f, 1f)) * (0.8f + (0.2f * _e524)))));
}
let _e849 = phi_4881_;
let _e852 = given.uOwn[7i];
let _e853 = abs(_e852);
let _e854 = mSnow;
let _e859 = clamp((max(max(_e853, _e854), max(_e458, 0f)) * 1.6f), 0f, 1f);
let _e860 = (_e640 * vec3<f32>(0.45f, 0.6f, 0.3f));
let _e863 = given.uKind[0i];
let _e864 = (_e863 * _e863);
phi_4825_ = vec3<f32>(0.005f, 0.016f, 0.008f);
if _e603 {
let _e865 = mAir;
let _e866 = mNight;
let _e870 = mDay;
let _e871 = mNight;
phi_4825_ = mix(vec3<f32>(0.005f, 0.016f, 0.008f), (_e865 * mix(vec3<f32>(0.1f, 0.17f, 0.05f), vec3<f32>(0.05f, 0.07f, 0.06f), vec3(_e866))), vec3(max(_e870, _e871)));
}
let _e876 = phi_4825_;
let _e877 = (_e852 != 0f);
phi_4826_ = _e876;
if _e877 {
let _e878 = mAir;
phi_4826_ = mix(_e876, (_e878 * vec3<f32>(0.15f, 0.1f, 0.07f)), vec3((0.8f * _e853)));
}
let _e884 = phi_4826_;
let _e885 = mDye;
phi_4833_ = _e884;
phi_4831_ = _e860;
if (_e885 > 0f) {
let _e887 = mAir;
let _e889 = mDay;
let _e892 = mDye;
let _e895 = mAir;
let _e898 = mDye;
phi_4833_ = mix(_e884, ((_e887 * _e864) * mix(0.28f, 0.8f, _e889)), vec3(_e892));
phi_4831_ = mix(_e860, mix(_e640, (_e895 * _e864), vec3<f32>(0.7f, 0.7f, 0.7f)), vec3(_e898));
}
let _e902 = phi_4833_;
let _e904 = phi_4831_;
phi_4835_ = _e904;
if _e603 {
let _e907 = mDay;
let _e908 = mNight;
phi_4835_ = mix(_e904, mix(_e640, (_e902 * 2.5f), vec3<f32>(0.7f, 0.7f, 0.7f)), vec3(max(_e907, _e908)));
}
let _e913 = phi_4835_;
let _e914 = mSnow;
phi_4866_ = _e902;
phi_4836_ = _e913;
if (_e914 > 0f) {
let _e916 = mAir;
let _e918 = mSnow;
let _e921 = mAir;
let _e923 = mSnow;
phi_4866_ = mix(_e902, (_e916 * vec3<f32>(0.78f, 0.86f, 1f)), vec3(_e918));
phi_4836_ = mix(_e913, (_e921 * vec3<f32>(0.8f, 0.88f, 1f)), vec3(_e923));
}
let _e927 = phi_4866_;
let _e929 = phi_4836_;
phi_4871_ = _e929;
if _e618 {
phi_4871_ = mix(_e929, _e640, vec3(_e617));
}
let _e933 = phi_4871_;
let _e935 = (_e859 > 0f);
let _e936 = ((_e428 < 0.5f) && _e935);
phi_2056_ = _e936;
if _e936 {
let _e937 = (*p_7)[1u];
phi_2056_ = (_e937 < _e470);
}
let _e940 = phi_2056_;
phi_4884_ = _e933;
if _e940 {
let _e941 = (*p_7)[1u];
let _e944 = (_e487 / max((_e470 - _e941), 0.004f));
let _e945 = (*p_7)[0u];
let _e946 = (_e945 * _e944);
let _e950 = exp((_e944 * -0.22f));
param_38 = vec2<f32>((_e946 * 1.7777779f), (_e944 * 2.2f));
let _e954 = noise_f((&param_38));
param_39 = vec2<f32>((_e946 * 15.555556f), (_e944 * 19f));
let _e961 = noise_f((&param_39));
let _e965 = (_e927 * mix(1f, ((0.75f + (0.35f * _e954)) + ((0.25f * _e950) * _e961)), _e950));
phi_4867_ = _e965;
if (_e852 > 0f) {
let _e968 = ((_e946 * 1.1111112f) + 0.35f);
phi_4867_ = (_e965 * (1f - (((0.45f * _e852) * cos(((_e968 * 10.134171f) + 3.1415927f))) * exp((_e944 * -0.12f)))));
}
let _e980 = phi_4867_;
phi_4872_ = _e980;
if (_e852 < 0f) {
param_40 = vec2<f32>(((_e946 * 0.7777778f) + 3f), (_e944 * 1.3f));
let _e987 = noise_f((&param_40));
phi_4872_ = (_e980 * (1f - ((0.35f * _e852) * (_e987 - 0.4f))));
}
let _e993 = phi_4872_;
phi_4884_ = mix(_e933, mix(_e993, _e933, vec3((1f - exp((-(_e944) * mix(0.09f, 0.4f, max(_e617, 0f))))))), vec3(_e859));
}
let _e1004 = phi_4884_;
let _e1005 = (1f - _e428);
let _e1006 = (*p_7)[1u];
let _e1010 = mix(_e849, _e1004, vec3((_e1005 * step(_e1006, _e470))));
let _e1013 = given.uOwn[0i];
let _e1014 = -(_e1013);
let _e1015 = (_e1013 > 0f);
let _e1021 = given.uOwn[1i];
let _e1023 = max(-(_e1021), 0f);
let _e1024 = max(_e1021, 0f);
let _e1025 = max(_e852, 0f);
let _e1027 = max(-(_e852), 0f);
let _e1028 = (*p_7);
let _e1029 = sun_2[0u];
let _e1031 = sun_2[1u];
let _e1038 = exp((-2.6f * length((_e1028 - vec2<f32>(_e1029, max(_e1031, (_e470 + 0.03f)))))));
let _e1039 = (*p_7)[1u];
let _e1040 = (_e1039 - _e470);
let _e1041 = (*p_7)[0u];
let _e1048 = vec2<f32>(((_e1041 * 1.6f) - (_e515 * 0.012f)), ((_e1040 * 9f) + (_e515 * 0.008f)));
let _e1054 = abs(_e1040);
param_41 = _e1048;
let _e1060 = noise_f((&param_41));
param_42 = ((_e1048 * 2.1f) + vec2<f32>(4f, 4f));
let _e1064 = noise_f((&param_42));
let _e1069 = given.uSpace;
phi_2287_ = _e618;
if _e618 {
let _e1075 = (*p_7)[1u];
phi_2287_ = (_e1075 > _e470);
}
let _e1078 = phi_2287_;
phi_4902_ = _e1010;
if _e1078 {
let _e1079 = (*p_7)[1u];
let _e1080 = (_e1079 - _e470);
phi_4902_ = mix(_e1010, _e640, vec3(((_e617 * exp((_e1080 * -1.8f))) * 0.95f)));
}
let _e1089 = phi_4902_;
phi_4901_ = _e1089;
phi_4896_ = 0i;
loop {
let _e1091 = phi_4901_;
let _e1093 = phi_4896_;
local_9 = _e1091;
if (_e1093 < 8i) {
let _e1095 = f32(_e1093);
let _e1096 = (_e1095 * 0.14285715f);
let _e1101 = mix((13f * pow(0.665f, _e1095)), (6.5f * pow(0.75f, _e1095)), _e428);
let _e1102 = (0.9f / _e1101);
let _e1103 = (*p_7)[1u];
let _e1107 = (((_e1103 - _e470) + (_e468 * _e1102)) / _e1102);
let _e1109 = (_e428 * step(_e1107, 0f));
let _e1114 = mix(_e1107, ((_e1107 * -1.05f) + (0.25f * _e512)), _e1109);
let _e1115 = (*p_7)[0u];
let _e1117 = (_e1095 * 17.3f);
let _e1124 = (((_e1115 / _e1102) + _e1117) + ((((0.006f * _e524) * _e1114) + (0.1f * _e512)) * _e1109));
let _e1129 = given.uTravel;
let _e1131 = (((_e1124 * 0.4f) + (_e1101 * 0.8f)) - (_e1129 * 0.5f));
let _e1139 = (0.5f + (0.5f * sin((_e1131 + (1.3f * sin(((_e1131 * 0.37f) + 1.7f)))))));
let _e1141 = (1f - _e1096);
let _e1144 = (*p_7)[0u];
let _e1145 = (_e1144 - (mix(-1.15f, 1.2f, _e501) - (0.22f * _e1141)));
let _e1151 = (sqrt(_e481) * exp(((_e1145 * -3f) * (_e1145 * 3f))));
let _e1153 = given.uEnergy;
let _e1157 = given.uLow;
let _e1166 = ((((0.04f + (0.08f * _e1153)) + (((0.05f + (0.5f * _e1157)) * _e1139) * _e1139)) + (0.7f * _e1151)) * mix(1f, 0.4f, _e428));
let _e1167 = (_e1013 != 0f);
phi_4912_ = _e1166;
if _e1167 {
if (_e1013 < 0f) {
phi_4910_ = (1f + (0.88f * _e1013));
} else {
phi_4910_ = (1f + (0.5f * _e1013));
}
let _e1174 = phi_4910_;
phi_4912_ = (_e1166 * _e1174);
}
let _e1177 = phi_4912_;
let _e1178 = (_e1023 > 0f);
phi_4913_ = _e1177;
if _e1178 {
phi_4913_ = (_e1177 + ((0.1f * _e1023) * sin(((_e1124 * 1.9f) + (2f * sin((_e1124 * 0.6f)))))));
}
let _e1189 = phi_4913_;
let _e1195 = (_e1124 - (((_e1189 * _e1114) * _e1114) / (1f + (0.3f * _e1114))));
let _e1196 = smoothstep(0.7f, 1f, _e1096);
let _e1199 = mix(mix(0.055f, 0.1f, _e1096), mix(0.09f, 0.17f, _e1096), _e428);
phi_4916_ = _e1199;
if _e1167 {
if _e1015 {
phi_4914_ = (1f - (0.45f * _e1013));
} else {
phi_4914_ = (1f - (1.1f * _e1013));
}
let _e1205 = phi_4914_;
phi_4916_ = (_e1199 * _e1205);
}
let _e1208 = phi_4916_;
let _e1213 = (_e1208 * ((1f + (0.7f * _e1024)) + (0.9f * _e1023)));
let _e1217 = (_e1195 / _e1213);
let _e1218 = floor(_e1217);
let _e1223 = (*p_7)[0u];
param_43 = vec2<f32>((((_e1223 / _e435) * 0.94f) + 0.5f), (0.04f + (_e1095 * 0.13142858f)));
let _e1230 = piece_f((&param_43));
m_1 = _e1230;
let _e1232 = m_1[3u];
let _e1236 = clamp((_e1232 * (0.65f + (0.6f * _e1153))), 0f, 1f);
let _e1237 = _e1230.xyz;
let _e1238 = m_1[3u];
let _e1241 = (_e1237 / vec3(max(_e1238, 0.03f)));
let _e1245 = (((_e1241 * _e1241) * (vec3<f32>(0.6f, 0.6f, 0.6f) + _e1241)) * 1.5f);
let _e1253 = max(_e1023, _e1024);
let _e1258 = (((1.2f / _e434) + (((mix(0.028f, 0.016f, _e428) * max(((1f / _e1101) - 0.6f), 0f)) + (0.004f * _e1109)) * (1f - (0.7f * _e1253)))) / _e1102);
let _e1273 = (*p_7)[0u];
let _e1276 = (_e1095 * 0.085714296f);
let _e1284 = mix(1f, (smoothstep(0f, 0.1f, (((sin(((_e1124 * mix(1.1f, 0.5f, _e1096)) + (_e1095 * 3.2857144f))) * sin(((_e1124 * 0.37f) + (_e1095 * 1.2857144f)))) + 0.25f) - (_e1095 * 0.071428575f))) * smoothstep(0.4f, 0.5f, ((abs((_e1273 + 0.1f)) * (0.35f + _e1276)) + ((0.55f * _e1141) * _e1141)))), _e428);
phi_5022_ = 1f;
phi_4989_ = vec3<f32>(0f, 0f, 0f);
phi_4931_ = 0f;
phi_4918_ = vec3<f32>(0f, 0f, 0f);
phi_4917_ = 0i;
loop {
let _e1286 = phi_5022_;
let _e1288 = phi_4989_;
let _e1290 = phi_4931_;
let _e1292 = phi_4918_;
let _e1294 = phi_4917_;
local_6 = _e1292;
local_7 = _e1290;
local_8 = _e1288;
if (_e1294 < 2i) {
let _e1298 = (_e1218 + (f32(_e1294) * ((step(0.5f, (_e1217 - _e1218)) * 2f) - 1f)));
param_44 = vec2<f32>(((_e1298 * 0.731f) + 0.17f), (((_e1095 * 7.13f) + 3.3f) + (_e428 * 9f)));
let _e1306 = hash21_f((&param_44));
let _e1308 = fract((_e1306 * 57.31f));
let _e1310 = fract((_e1306 * 131.7f));
let _e1312 = fract((_e1306 * 717.3f));
let _e1321 = ((mix(mix(0.5f, 1.15f, (_e1308 * _e1308)), mix(1.1f, 2f, _e1308), _e428) * (1f + ((0.5f * _e1196) * _e1005))) * exp2((_e1014 * select(1.7f, 1.15f, _e1015))));
phi_5021_ = _e1286;
if (_e1025 > 0f) {
let _e1326 = ((((_e1298 + 0.5f) * _e1213) - _e1117) + 0.35f);
phi_5021_ = mix(1f, smoothstep(0.1f, 0.55f, (0.5f + (0.5f * cos((_e1326 * 10.134171f))))), _e1025);
}
let _e1335 = phi_5021_;
phi_5020_ = _e1335;
if (_e1027 > 0f) {
param_45 = vec2<f32>((((_e1298 + 0.5f) * _e1213) * 1.15f), (_e1095 * 5.3f));
let _e1342 = noise_f((&param_45));
phi_5020_ = mix(1f, (smoothstep(0.36f, 0.7f, _e1342) * 1.25f), _e1027);
}
let _e1347 = phi_5020_;
local_16 = _e1347;
phi_5024_ = _e1114;
if _e935 {
phi_5024_ = (_e1114 + ((((_e859 * _e1005) * _e468) * 0.55f) * (fract((_e1306 * 913.7f)) - 0.5f)));
}
let _e1357 = phi_5024_;
phi_5025_ = _e1321;
if _e877 {
phi_5025_ = max((_e1321 * mix(1f, _e1347, 0.75f)), 0.02f);
}
let _e1362 = phi_5025_;
let _e1363 = (_e1357 / _e1362);
let _e1364 = clamp(_e1363, 0f, 1f);
let _e1376 = (_e1195 - (((_e1298 + 0.5f) + ((((_e1306 - 0.5f) * 0.4f) + ((((_e1310 - 0.5f) * 0.8f) * _e1364) * _e1364)) * (1f - (0.6f * max(_e1024, _e1023))))) * _e1213));
let _e1387 = (mix((0.011f + (0.011f * _e1312)), (0.012f + (0.008f * _e1312)), _e428) * ((1f + (_e1095 * 0.11428572f)) + ((0.6f * _e1196) * _e428)));
phi_5031_ = _e1387;
if _e1167 {
if _e1015 {
phi_5029_ = (1f - (0.4f * _e1013));
} else {
phi_5029_ = (1f - (0.75f * _e1013));
}
let _e1393 = phi_5029_;
phi_5031_ = (_e1387 * _e1393);
}
let _e1396 = phi_5031_;
let _e1397 = (_e1364 * _e1364);
let _e1403 = ((_e1396 * (1f - _e1397)) * (0.45f + (0.55f * (1f - _e1364))));
let _e1404 = (_e1013 < 0f);
phi_5032_ = _e1403;
if _e1404 {
phi_5032_ = mix(_e1403, (_e1396 * (1f - (0.3f * _e1364))), _e1014);
}
let _e1410 = phi_5032_;
phi_5037_ = _e1410;
if _e1178 {
phi_5037_ = mix(_e1410, min((((_e1396 * 2.7f) * (0.16f + (1.5f * _e1364))) * (1f - (_e1397 * _e1364))), (0.4f * _e1213)), _e1023);
}
let _e1422 = phi_5037_;
let _e1423 = (_e1024 > 0f);
phi_5061_ = _e1422;
if _e1423 {
phi_5061_ = mix(_e1422, ((_e1396 * 0.45f) * (1f - (0.5f * _e1364))), _e1024);
}
let _e1430 = phi_5061_;
let _e1435 = (step(mix(0.55f, 0.4f, _e428), _e1312) * (1f - (_e1196 * _e1005)));
phi_5056_ = _e1435;
if _e1178 {
phi_5056_ = (_e1435 * (1f - smoothstep(0f, 0.7f, _e1023)));
}
let _e1440 = phi_5056_;
phi_5184_ = 0f;
phi_5149_ = 9f;
phi_5076_ = 0f;
phi_5058_ = _e1440;
if _e1423 {
let _e1448 = (_e1024 * min(((_e1396 * (3.6f + (2f * _e1308))) * mix(1f, 1.9f, _e428)), (0.58f * _e1213)));
let _e1453 = vec2<f32>(_e1376, ((_e1357 - _e1362) * (1.15f + (0.5f * _e1310))));
v_1 = _e1453;
let _e1455 = v_1[1u];
let _e1457 = v_1[0u];
let _e1462 = (length(_e1453) / max(_e1448, 0.0001f));
let _e1465 = (_e1258 / max(_e1448, 0.001f));
phi_5184_ = _e1448;
phi_5149_ = _e1462;
phi_5076_ = (step(0.15f, _e1312) * smoothstep((1f + _e1465), (0.94f - _e1465), (_e1462 + (0.16f * (0.5f - (0.5f * cos(((atan2(_e1455, (_e1457 + 0.00001f)) * (5f + floor((3f * _e1310)))) + (_e1306 * 30f)))))))));
phi_5058_ = (_e1440 * (1f - smoothstep(0f, 0.5f, _e1024)));
}
let _e1486 = phi_5184_;
let _e1488 = phi_5149_;
let _e1490 = phi_5076_;
let _e1492 = phi_5058_;
let _e1493 = mix(0.74f, 0.66f, _e428);
let _e1495 = (1f - _e1493);
let _e1497 = clamp(((_e1363 - _e1493) / _e1495), 0f, 1f);
let _e1500 = ((4f * _e1497) * (1f - _e1497));
let _e1508 = ((((_e1396 * mix(1.5f, 2.3f, _e428)) * sqrt(_e1500)) * (1f - (0.4f * _e1497))) * _e1492);
let _e1509 = max(_e1430, _e1508);
let _e1511 = (_e1258 + (0.45f * _e1508));
let _e1514 = abs(_e1376);
let _e1526 = (((smoothstep((_e1509 + _e1511), (_e1509 - _e1511), _e1514) * smoothstep(1f, 0.985f, _e1363)) * step(0f, _e1357)) * mix(1f, step((mix(0.6f, 0.3f, _e428) * (1f - (0.6f * _e1253))), _e1310), _e1196));
phi_5072_ = _e1526;
if _e877 {
phi_5072_ = (_e1526 * smoothstep(0.05f, 0.3f, _e1347));
}
let _e1530 = phi_5072_;
phi_5073_ = _e1530;
if _e935 {
phi_5073_ = (_e1530 * mix(1f, smoothstep(0f, 0.09f, _e1357), (_e859 * _e1005)));
}
let _e1536 = phi_5073_;
phi_5195_ = _e1536;
phi_5134_ = _e1490;
if (_e458 > 0f) {
let _e1543 = step(((0.85f * _e458) * _e1196), (fract((_e1306 * 37.7f)) + 0.001f));
phi_5195_ = (_e1536 * _e1543);
phi_5134_ = (_e1490 * _e1543);
}
let _e1547 = phi_5195_;
let _e1549 = phi_5134_;
let _e1550 = (_e1306 * _e1306);
let _e1554 = vec3(_e1364);
let _e1562 = max(_e1430, 0.0001f);
let _e1563 = ((0.5f * _e1376) / _e1562);
let _e1564 = sun_2[0u];
let _e1565 = (*p_7)[0u];
let _e1571 = clamp((0.5f + (_e1563 * sign(((_e1564 - _e1565) + 0.001f)))), 0f, 1f);
phi_3205_ = _e1178;
if !(_e1178) {
phi_3205_ = _e1404;
}
let _e1574 = phi_3205_;
phi_5082_ = _e1571;
if _e1574 {
let _e1575 = sun_2[0u];
let _e1576 = (*p_7)[0u];
phi_5082_ = mix(_e1571, clamp((0.5f + (_e1563 * clamp(((_e1575 - _e1576) * 5f), -1f, 1f))), 0f, 1f), max(_e1023, clamp(_e1014, 0f, 1f)));
}
let _e1587 = phi_5082_;
let _e1610 = (_e1139 * _e1139);
let _e1622 = ((((mix(mix(vec3<f32>(0.006f, 0.026f, 0.011f), mix(vec3<f32>(0.035f, 0.11f, 0.02f), vec3<f32>(0.15f, 0.105f, 0.026f), vec3((_e1550 * 0.9f))), _e1554), (vec3<f32>(0.008f, 0.018f, 0.012f) + (vec3<f32>(0.02f, 0.03f, 0.012f) * _e1364)), vec3((_e428 * 0.85f))) * (0.5f + (0.65f * _e1587))) + ((((vec3<f32>(0.45f, 0.26f, 0.05f) * smoothstep(0.55f, 1f, _e1587)) * _e1364) * (0.12f + (0.5f * _e1038))) * (1f - (0.6f * _e428)))) + ((((vec3<f32>(0.7f, 0.36f, 0.05f) * _e1038) * _e1364) * (0.3f + (0.7f * _e1587))) * (0.9f + (0.6f * _e1151)))) + (((vec3<f32>(0.15f, 0.14f, 0.05f) * (_e1151 + ((_e1610 * (0.15f + (0.6f * _e1157))) * (1f - _e1276)))) * _e1364) * (1f - (0.7f * _e428))));
let _e1630 = (0.5f + (0.5f * sin((((_e1363 * 7f) - (_e515 * 1.1f)) + (_e1308 * 40f)))));
let _e1631 = (_e1630 * _e1630);
let _e1632 = (_e1631 * _e1631);
phi_5091_ = _e1622;
if _e1178 {
phi_5091_ = (_e1622 * ((1f - ((0.45f * _e1023) * smoothstep(0.16f, 0f, (_e1514 / _e1562)))) + (((0.25f * _e1023) * sin(((_e1376 / _e1562) * 22f))) * (1f - (_e1095 * 0.042857148f)))));
}
let _e1650 = phi_5091_;
phi_5097_ = _e1650;
if _e1404 {
phi_5097_ = (_e1650 * (1f + ((_e1013 * 0.5f) * smoothstep(0.03f, 0f, abs((fract(((_e1357 * 1.9f) + _e1308)) - 0.5f))))));
}
let _e1662 = phi_5097_;
phi_5099_ = _e1662;
if _e603 {
let _e1663 = mAir;
let _e1670 = ((_e1663 * mix(vec3<f32>(0.05f, 0.1f, 0.03f), mix(vec3<f32>(0.2f, 0.42f, 0.09f), vec3<f32>(0.55f, 0.46f, 0.16f), vec3(_e1550)), _e1554)) * (0.45f + (0.75f * _e1587)));
phi_5098_ = _e1670;
if _e1178 {
phi_5098_ = (_e1670 * (1f - ((0.4f * _e1023) * smoothstep(0.16f, 0f, (_e1514 / _e1562)))));
}
let _e1678 = phi_5098_;
let _e1679 = mNight;
let _e1683 = mAir;
let _e1690 = mDay;
let _e1691 = mNight;
phi_5099_ = mix(_e1662, ((_e1678 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.7f, 0.95f, 1.1f), vec3(_e1679))) + (((_e1683 * 0.16f) * (_e1151 + (_e1610 * 0.5f))) * _e1364)), vec3(max(_e1690, _e1691)));
}
let _e1696 = phi_5099_;
let _e1697 = mDye;
phi_5105_ = _e1696;
if (_e1697 > 0f) {
let _e1699 = mAir;
let _e1702 = mDay;
let _e1705 = mNight;
let _e1712 = given.uKind[1i];
let _e1715 = given.uKind[2i];
let _e1737 = mDye;
phi_5105_ = mix(_e1696, ((((((_e1699 * 0.85f) + (((vec3<f32>(0.5f, 0.36f, 0.2f) * _e1038) * (1f - _e1702)) * (1f - _e1705))) * mix((_e864 * 0.35f), (mix(_e1712, _e1715, vec3((_e1310 * _e1310))) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1712 * 0.5f))), _e1554)) * (0.45f + (0.8f * _e1587))) * (vec3<f32>(1f, 1f, 1f) + (_e1245 * (0.9f * _e1236)))) * (1f - ((0.4f * _e1023) * smoothstep(0.16f, 0f, (_e1514 / _e1562))))), vec3(_e1737));
}
let _e1741 = phi_5105_;
phi_5107_ = _e1741;
if _e1178 {
phi_5107_ = (_e1741 + ((((_e1245 * _e1023) * _e1236) * (0.1f + (0.4f * _e1364))) * (0.5f + (0.5f * _e1587))));
}
let _e1752 = phi_5107_;
let _e1753 = mSnow;
phi_5109_ = _e1752;
if (_e1753 > 0f) {
let _e1762 = mAir;
let _e1766 = mSnow;
phi_5109_ = mix(_e1752, (_e1762 * mix(vec3<f32>(0.16f, 0.15f, 0.15f), vec3<f32>(0.95f, 1f, 1.08f), vec3(smoothstep(0.35f, 0.75f, (((_e1587 * 0.6f) + (0.5f * _e1364)) + (0.3f * (_e1308 - 0.5f))))))), vec3((_e1766 * 0.9f)));
}
let _e1771 = phi_5109_;
let _e1776 = given.uHigh;
let _e1786 = m_1[3u];
let _e1801 = (((vec3<f32>(0.13f, 0.08f, 0.025f) * (0.4f + (2.2f * _e1038))) * (1f - (0.8f * clamp((_e1786 * 3f), 0f, 1f)))) + (((_e1245 * (0.06f + (1.25f * _e1236))) * (0.5f + (0.5f * _e1500))) * (0.6f + (0.4f * _e1587))));
let _e1802 = mSnow;
phi_5111_ = _e1801;
if (_e603 || (_e1802 > 0f)) {
let _e1805 = mAir;
let _e1811 = mSnow;
let _e1818 = mAir;
let _e1825 = m_1[3u];
let _e1833 = mDay;
let _e1834 = mNight;
let _e1836 = mSnow;
phi_5111_ = mix(_e1801, (mix(((_e1805 * mix(vec3<f32>(0.62f, 0.52f, 0.3f), mix(vec3<f32>(0.5f, 0.44f, 0.36f), vec3<f32>(1f, 1f, 1f), vec3(clamp(((_e1587 + _e1497) - 0.6f), 0f, 1f))), vec3(_e1811))) * (0.5f + (0.5f * _e1587))), (_e1245 * (((_e1818 * 0.5f) + vec3<f32>(0.1f, 0.1f, 0.1f)) + vec3((0.7f * _e1236)))), vec3(clamp((_e1825 * 2.5f), 0f, 1f))) * (0.7f + (0.3f * _e1500))), vec3(max(max(_e1833, _e1834), _e1836)));
}
let _e1841 = phi_5111_;
let _e1845 = mix((_e1771 + ((((vec3<f32>(1f, 0.85f, 0.5f) * (_e1632 * _e1632)) * smoothstep(0.3f, 0.9f, _e1587)) * (0.04f + (0.8f * _e1776))) * (0.25f + _e1038))), _e1841, vec3((_e1492 * smoothstep(0f, 0.12f, _e1497))));
phi_5264_ = _e1547;
phi_5263_ = _e1845;
if (_e1549 > 0f) {
let _e1849 = given.uKind[1i];
let _e1852 = given.uKind[2i];
let _e1858 = given.uKind[3i];
let _e1862 = m_1[3u];
let _e1866 = m_1[3u];
let _e1871 = mix(mix(mix(_e1849, _e1852, vec3(step(0.5f, _e1308))), _e1858, vec3(step(0.8f, _e1310))), (_e1237 / vec3(max(_e1862, 0.03f))), vec3((0.7f * clamp((_e1866 * 2f), 0f, 1f))));
let _e1876 = mAir;
let _e1894 = mAir;
let _e1902 = mAir;
let _e1904 = mSnow;
phi_5264_ = max(_e1547, _e1549);
phi_5263_ = mix(_e1845, mix(mix((((((_e1871 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1871 * 0.75f))) * 1.15f) * (((_e1876 * (0.75f + (0.5f * _e1587))) + vec3((0.25f * _e1038))) + vec3((0.9f * _e1236)))) * (0.55f + (0.45f * smoothstep(0.1f, 0.9f, _e1488)))) * (0.85f + (0.3f * _e1151))), (_e1894 * mix(vec3<f32>(0.12f, 0.09f, 0.03f), vec3<f32>(0.6f, 0.45f, 0.12f), vec3(step(0.5f, _e1306)))), vec3(smoothstep(0.27f, 0.2f, _e1488))), (_e1902 * vec3<f32>(0.95f, 1f, 1.08f)), vec3(((_e1904 * 0.7f) * smoothstep(0.2f, 0.6f, (((_e1357 - _e1362) / max(_e1486, 0.001f)) + 0.3f))))), vec3(_e1549));
}
let _e1918 = phi_5264_;
let _e1920 = phi_5263_;
let _e1922 = (_e1376 / (_e1213 * 0.42f));
let _e1926 = (((_e1363 - 0.5f) - (0.5f * _e1493)) / _e1495);
let _e1931 = max(((1f - (_e1922 * _e1922)) - (_e1926 * _e1926)), 0f);
local_17 = (_e1288 + ((((((_e1245 * _e1236) * _e1492) * _e1931) * _e1931) * _e1931) * 0.6f));
local_18 = max(_e1290, _e1918);
local_19 = mix(_e1292, _e1920, vec3(_e1918));
continue;
} else {
break;
}
continuing {
let _e2238 = local_16;
phi_5022_ = _e2238;
let _e2241 = local_17;
phi_4989_ = _e2241;
let _e2244 = local_18;
phi_4931_ = _e2244;
let _e2247 = local_19;
phi_4918_ = _e2247;
phi_4917_ = (_e1294 + 1i);
}
}
let _e1946 = ((smoothstep(0.1f, 0f, _e1114) * _e1005) * (1f - _e859));
let _e1949 = local_6;
let _e1952 = local_7;
phi_4982_ = _e1284;
if ((_e1025 > 0f) || (_e1027 > 0f)) {
phi_4982_ = mix(_e1284, 1f, clamp((2f * max(_e1025, _e1027)), 0f, 1f));
}
let _e1962 = phi_4982_;
phi_4967_ = _e640;
if _e809 {
let _e1965 = mAir;
phi_4967_ = (_e640 + ((((_e1245 * _e808) * _e1236) * (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e1965 * 0.4f))) * max(0.35f, max(_e617, 0f))));
}
let _e1974 = phi_4967_;
let _e1979 = (1f - exp((-(_e1101) * mix(0.11f, 0.07f, _e428))));
phi_4942_ = _e1979;
if _e618 {
phi_4942_ = mix(_e1979, (1f - exp((_e1101 * -0.5f))), _e617);
}
let _e1985 = phi_4942_;
let _e1986 = mDay;
phi_4970_ = _e1985;
if (_e1986 > 0f) {
let _e1988 = mDay;
phi_4970_ = (_e1985 * (1f - ((0.45f * _e1988) * (1f - max(_e617, 0f)))));
}
let _e1996 = phi_4970_;
let _e1999 = mix(1f, 0.5f, _e1109);
let _e2003 = ((mix(1f, mix(0.3f, 0.15f, _e428), _e1196) * _e1999) * (1f - (0.35f * _e428)));
let _e2004 = mSnow;
phi_4943_ = _e2003;
if (_e603 || (_e2004 > 0f)) {
let _e2010 = mDay;
let _e2011 = mNight;
let _e2013 = mSnow;
phi_4943_ = mix(_e2003, (mix(1f, 0.55f, _e1109) * mix(1f, 0.72f, _e1196)), max(max(_e2010, _e2011), _e2013));
}
let _e2017 = phi_4943_;
phi_4962_ = _e2017;
if (_e1178 || (_e1024 > 0f)) {
phi_4962_ = mix(_e2017, max(_e2017, (0.75f * _e1999)), _e1253);
}
let _e2024 = phi_4962_;
let _e2036 = local_8;
let _e2045 = given.uLevel;
let _e2050 = ((vec3<f32>(0.1f, 0.07f, 0.11f) * (0.8f + (0.6f * _e2045))) + (_e543 * 0.3f));
let _e2051 = mSnow;
phi_4991_ = _e2050;
if (_e603 || (_e2051 > 0f)) {
let _e2054 = mAir;
let _e2058 = mDay;
let _e2059 = mNight;
let _e2061 = mSnow;
phi_4991_ = mix(_e2050, ((_e2054 * vec3<f32>(0.6f, 0.62f, 0.65f)) + (_e543 * 0.25f)), vec3(max(max(_e2058, _e2059), _e2061)));
}
let _e2066 = phi_4991_;
let _e2067 = mDay;
local_15 = mix((mix(_e1091, mix((mix(_e1949, _e927, vec3(_e1946)) * _e2024), _e1974, vec3((_e1996 * mix(0.9f, 0.8f, _e428)))), vec3(((max(_e1952, _e1946) * _e1962) * mix(1f, 0.8f, _e1109)))) + (((_e2036 * _e1962) * (1f - (0.5f * _e1996))) * mix(1f, 0.6f, _e1109))), _e2066, vec3(((((0.8f - (0.5f * _e2067)) * (_e428 * clamp(((((exp(-(pow((_e1040 * 20f), 2f))) * 0.8f) + (0.25f * exp((_e1054 * -7.142857f)))) * (0.3f + ((2.6f * _e1060) * _e1064))) * (0.7f + (0.5f * _e1069))), 0f, 1f))) * step(3.5f, _e1095)) * step(_e1095, 4.5f))));
continue;
} else {
break;
}
continuing {
let _e2229 = local_15;
phi_4901_ = _e2229;
phi_4896_ = (_e1093 + 1i);
}
}
let _e2080 = (*p_7)[0u];
let _e2086 = (sqrt(_e481) * exp(-(pow(((_e2080 - mix(-1.15f, 1.2f, _e501)) * 2.2f), 2f))));
let _e2088 = given.uLevel;
let _e2092 = given.uTexture;
let _e2096 = (((0.04f + (0.1f * _e2088)) + (0.08f * _e2092)) + (0.32f * _e2086));
let _e2097 = (*p_7)[1u];
let _e2099 = (0.6f * _e2088);
let _e2104 = (*p_7)[0u];
let _e2105 = (*p_7)[1u];
let _e2106 = (*p_7)[1u];
let _e2111 = vec2<f32>(_e2104, mix(_e2105, (_e470 + abs((_e2106 - _e470))), _e428));
param_46 = -0.25f;
let _e2112 = rot_f((&param_46));
param_47 = 2f;
let _e2114 = kindColour_f((&param_47));
param_48 = (_e2111 * _e2112);
param_49 = 8f;
param_50 = 1f;
param_51 = _e2096;
param_52 = _e2114;
let _e2115 = mMotes_f((&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
param_53 = 0.4f;
let _e2116 = rot_f((&param_53));
param_54 = 3f;
let _e2119 = kindColour_f((&param_54));
param_55 = ((_e2111 * _e2116) + vec2<f32>(3f, 3f));
param_56 = 15f;
param_57 = 2f;
param_58 = _e2096;
param_59 = _e2119;
let _e2120 = mMotes_f((&param_55), (&param_56), (&param_57), (&param_58), (&param_59));
let _e2122 = (_e2115 + (_e2120 * 0.7f));
let _e2123 = mDay;
phi_4899_ = _e2122;
if (_e2123 > 0f) {
let _e2125 = mDay;
phi_4899_ = (_e2122 * (1f - (0.6f * _e2125)));
}
let _e2130 = phi_4899_;
let _e2135 = local_9;
let _e2136 = (_e2135 + ((_e2130 * (smoothstep(0.42f, -0.05f, _e2097) * ((0.5f + _e2099) + (1.2f * _e2086)))) * mix(1f, 0.5f, _e486)));
phi_4903_ = _e2136;
if (_e617 < 0f) {
let _e2138 = (*p_7);
param_60 = _e2138;
let _e2139 = mFall_f((&param_60));
let _e2144 = ((_e2139 * -(_e617)) * (0.8f + (1.5f * _e2086)));
let _e2145 = mAir;
let _e2146 = mSnow;
phi_4903_ = mix(_e2136, ((_e2144 * (_e2145 + vec3(mix(0.12f, 0.5f, _e2146)))) * 1.1f), vec3(clamp(dot(_e2144, vec3<f32>(0.5f, 0.5f, 0.5f)), 0f, 1f)));
}
let _e2157 = phi_4903_;
let _e2158 = (*p_7);
let _e2168 = mDay;
let _e2169 = mNight;
let _e2175 = (*p_7);
let _e2176 = (*p_7);
param_61 = (((_e2157 + ((((vec3<f32>(0.14f, 0.0588f, 0.0126f) * exp((-4.5f * length(((_e2158 - _e476) * vec2<f32>(1f, 1.5f)))))) * _e1005) * (0.7f + _e2099)) * (1f - (0.75f * max(_e2168, _e2169))))) / vec3((1f + (0.7f * dot(_e2175, _e2176))))) * 1.05f);
let _e2183 = screenOf_f((&param_61));
return _e2183;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_62: f32;
var phi_5543_: f32;
let _e388 = given.uStand[0u];
param_62 = _e388;
let _e389 = rot_f((&param_62));
let _e390 = (*p_8);
(*p_8) = (_e389 * _e390);
let _e394 = given.uBend[0u];
if (_e394 > 1.5f) {
let _e396 = (6.2831855f / _e394);
let _e397 = (*p_8);
let _e398 = length(_e397);
if (_e398 > 0.00001f) {
let _e401 = (*p_8)[1u];
let _e403 = (*p_8)[0u];
phi_5543_ = atan2(_e401, _e403);
} else {
phi_5543_ = 0f;
}
let _e406 = phi_5543_;
let _e413 = abs(((_e406 - (floor((_e406 / _e396)) * _e396)) - (3.1415927f / _e394)));
(*p_8) = (vec2<f32>(cos(_e413), sin(_e413)) * _e398);
}
let _e420 = given.uBend[1u];
let _e422 = (*p_8);
let _e423 = (*p_8);
let _e428 = (*p_8);
(*p_8) = (_e428 * max(0.2f, (1f + ((0.55f * _e420) * dot(_e422, _e423)))));
let _e432 = given.uBend[2u];
let _e435 = (*p_8)[1u];
let _e438 = given.uTime;
let _e442 = (*p_8)[1u];
let _e450 = (*p_8)[0u];
let _e455 = (*p_8)[0u];
let _e464 = (*p_8);
(*p_8) = (_e464 + (vec2<f32>((sin(((_e435 * 9f) + (_e438 * 0.53f))) + (0.6f * sin(((_e442 * 21f) - (_e438 * 0.71f))))), (sin(((_e450 * 8f) - (_e438 * 0.47f))) + (0.6f * sin(((_e455 * 19f) + (_e438 * 0.67f)))))) * (0.02f * _e432)));
let _e466 = (*p_8);
let _e469 = given.uStand[3u];
let _e473 = given.uStand;
return ((_e466 / vec2(_e469)) + _e473.yz);
}
fn main_1() {
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec3<f32>;
var param_66: vec2<f32>;
var param_67: vec3<f32>;
var param_68: f32;
var param_69: vec3<f32>;
var param_70: vec2<f32>;
var phi_4788_: vec2<f32>;
var phi_4789_: vec3<f32>;
let _e393 = gl_FragCoord_1[0u];
let _e396 = given.uRes[1u];
let _e398 = gl_FragCoord_1[1u];
let _e400 = gl_FragCoord_1;
let _e405 = vec4<f32>(_e393, (_e396 - _e398), _e400.z, _e400.w).xy;
let _e407 = given.uRes;
let _e411 = ((_e405 - (_e407 * 0.5f)) / vec2(_e396));
let _e413 = given.uSize;
let _e416 = (_e411 / vec2((0.5f + _e413)));
let _e418 = given.uWorld;
let _e419 = (_e418 > 0.5f);
phi_4788_ = _e416;
if _e419 {
param_63 = _e416;
let _e420 = worldStand_f((&param_63));
phi_4788_ = _e420;
}
let _e422 = phi_4788_;
param_64 = _e422;
let _e423 = render_f((&param_64));
let _e424 = max(_e423, vec3<f32>(0f, 0f, 0f));
phi_4789_ = _e424;
if _e419 {
param_65 = _e424;
param_66 = _e411;
let _e425 = worldColour_f((&param_65), (&param_66));
phi_4789_ = _e425;
}
let _e427 = phi_4789_;
param_67 = _e427;
let _e429 = given.uHue;
param_68 = _e429;
let _e430 = hueShift_f((&param_67), (&param_68));
param_69 = _e430;
let _e431 = grade_f((&param_69));
let _e433 = given.uTime;
param_70 = (_e405 + vec2((fract(_e433) * 91.7f)));
let _e438 = hash21_f((&param_70));
let _e443 = clamp((_e431 + vec3(((_e438 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e443.x, _e443.y, _e443.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
