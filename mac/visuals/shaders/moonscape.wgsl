const table_0: array<vec3<f32>, 9> = array<vec3<f32>, 9>(vec3<f32>(-0.6f, 0.2f, 0.19f), vec3<f32>(0.62f, 0.24f, 0.22f), vec3<f32>(-0.3f, 0.13f, 0.085f), vec3<f32>(0.36f, 0.14f, 0.11f), vec3<f32>(-0.82f, 0.26f, 0.12f), vec3<f32>(0.1f, 0.12f, 0.035f), vec3<f32>(-0.2f, 0.11f, 0.1f), vec3<f32>(-0.36f, 0.13f, 0.15f), vec3<f32>(-0.52f, 0.12f, 0.07f));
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
var<private> msMany: f32;
var<private> msFlip: f32;
var<private> msKeep: f32;
var<private> msLevel: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> msAt: f32;
var<private> msRim: f32;
var<private> msOut: f32;
var<private> msQ: vec2<f32>;
var<private> msR: f32;
var<private> msCell: vec2<f32>;
var<private> msSun: vec2<f32>;
var<private> msTan: f32;
var<private> msPit: f32;
var<private> msHump: f32;
var<private> msEye: f32;
var<private> msGo: vec2<f32>;
var<private> msBall: f32;
var<private> msAlt: f32;
var<private> msLight: vec3<f32>;
var<private> msHitAt: vec2<f32>;
var<private> msEmber: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e407 = (*p);
(*p) = fract((_e407 * vec2<f32>(105.354f, 406.228f)));
let _e410 = (*p);
let _e411 = (*p);
let _e414 = (*p);
(*p) = (_e414 + vec2(dot(_e410, (_e411 + vec2<f32>(47.04f, 47.04f)))));
let _e418 = (*p)[0u];
let _e420 = (*p)[1u];
return fract((_e418 * _e420));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e407 = (*c);
let _e415 = (*c)[2u];
let _e419 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e407.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e419)) * _e415);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e409 = (*c_1);
let _e414 = (*c_1);
let _e420 = (*c_1)[2u];
let _e422 = (*c_1)[1u];
let _e425 = mix(vec4<f32>(_e409.z, _e409.y, -1f, 0.6666667f), vec4<f32>(_e414.y, _e414.z, 0f, -0.33333334f), vec4(step(_e420, _e422)));
q = _e425;
let _e428 = (*c_1)[0u];
let _e433 = (*c_1)[0u];
let _e438 = q[0u];
let _e439 = (*c_1)[0u];
r = mix(vec4<f32>(_e425.x, _e425.y, _e425.w, _e428), vec4<f32>(_e433, _e425.y, _e425.z, _e425.x), vec4(step(_e438, _e439)));
let _e444 = r[0u];
let _e446 = r[3u];
let _e448 = r[1u];
let _e450 = (_e444 - min(_e446, _e448));
let _e452 = r[2u];
let _e453 = r[3u];
let _e454 = r[1u];
let _e461 = r[0u];
let _e464 = r[0u];
return vec3<f32>(abs((_e452 + ((_e453 - _e454) / ((6f * _e450) + 0.000001f)))), (_e450 / (_e461 + 0.000001f)), _e464);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5466_: bool;
let _e411 = given.uCalm;
let _e412 = (_e411 <= 0f);
phi_5466_ = _e412;
if _e412 {
let _e414 = given.uPull;
phi_5466_ = (_e414 <= 0f);
}
let _e417 = phi_5466_;
if _e417 {
let _e418 = (*c_2);
return _e418;
}
let _e419 = (*c_2);
param = _e419;
let _e420 = gradeToHsv_f((&param));
h = _e420;
let _e422 = given.uArcMid;
let _e424 = given.uArcWide;
let _e426 = h[0u];
let _e434 = h[1u];
let _e437 = h[2u];
param_1 = vec3<f32>(fract((_e422 + (_e424 * sin((6.2831855f * (_e426 - 0.32f)))))), (_e434 * 0.9f), _e437);
let _e439 = gradeToRgb_f((&param_1));
let _e440 = (*c_2);
let _e442 = given.uPull;
(*c_2) = mix(_e440, _e439, vec3(_e442));
let _e445 = (*c_2);
let _e447 = (*c_2);
(*c_2) = mix(_e447, vec3(dot(_e445, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e411));
let _e451 = min(_e411, 0.5f);
let _e452 = (*c_2);
return ((_e452 * (1f - (0.2f * _e451))) + vec3((0.024f * _e451)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e408 = (*turn);
let _e409 = (_e408 * 6.2831855f);
let _e410 = cos(_e409);
let _e411 = (*c_3);
let _e413 = (*c_3);
let _e418 = (*c_3);
return (((_e411 * _e410) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e413) * sin(_e409))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e418)) * (1f - _e410)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e407 = (*c_4);
return dot(_e407, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5991_: f32;
var phi_5992_: vec3<f32>;
var phi_5993_: f32;
let _e411 = (*c_5);
let _e415 = given.uTouch[0u];
(*c_5) = (min(_e411, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e415)));
let _e419 = (*c_5);
let _e422 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e419, vec3((1f + (select(1.1f, 0.7f, (_e422 < 0f)) * _e422)))), vec3<f32>(0f, 0f, 0f));
let _e430 = (*c_5);
param_2 = _e430;
let _e431 = worldLight_f((&param_2));
let _e434 = given.uTouch[3u];
phi_5991_ = _e431;
if (_e434 > 0f) {
let _e436 = (*c_5);
(*c_5) = max((_e436 + vec3((_e434 * (1f - (2f * min(_e431, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e444 = (*c_5);
param_3 = _e444;
let _e445 = worldLight_f((&param_3));
phi_5991_ = _e445;
}
let _e447 = phi_5991_;
let _e449 = given.uToned;
if (_e449 > 0f) {
let _e451 = clamp(_e447, 0f, 1f);
if (_e451 < 0.5f) {
let _e455 = given.uTones[0i];
let _e458 = given.uTones[1i];
phi_5992_ = mix(_e455, _e458, vec3(smoothstep(0f, 0.5f, _e451)));
} else {
let _e464 = given.uTones[1i];
let _e467 = given.uTones[2i];
phi_5992_ = mix(_e464, _e467, vec3(smoothstep(0.5f, 1f, _e451)));
}
let _e472 = phi_5992_;
let _e473 = (*c_5);
(*c_5) = mix(_e473, _e472, vec3(_e449));
}
let _e476 = (*c_5);
param_4 = _e476;
let _e477 = worldLight_f((&param_4));
let _e479 = (*c_5);
let _e482 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e477), _e479, vec3((1f + (select(1.2f, 1f, (_e482 < 0f)) * _e482)))), vec3<f32>(0f, 0f, 0f));
let _e492 = given.uMist[3u];
if (_e492 > 0f) {
let _e495 = (*p_1)[1u];
let _e497 = clamp((0.5f + _e495), 0f, 1f);
let _e499 = given.uMistFrom;
if (_e499 < 0f) {
phi_5993_ = mix(1f, (1f - _e497), -(_e499));
} else {
phi_5993_ = mix(1f, _e497, _e499);
}
let _e506 = phi_5993_;
let _e507 = (*c_5);
let _e509 = given.uMist;
(*c_5) = mix(_e507, _e509.xyz, vec3(clamp((_e492 * mix(1f, (1.4f * _e506), abs(_e499))), 0f, 1f)));
}
let _e518 = (*c_5);
let _e520 = given.uEdge;
let _e521 = (*p_1);
return (_e518 * (1f - (_e520 * smoothstep(0.3f, 1.05f, length((_e521 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e407 = (*light);
(*light) = max(_e407, vec3<f32>(0f, 0f, 0f));
let _e409 = (*light);
let _e410 = (*light);
let _e414 = (*light);
(*light) = ((_e409 * (vec3<f32>(1f, 1f, 1f) + (_e410 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e414));
let _e417 = (*light);
return pow(_e417, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e412 = (*p_2);
let _e413 = floor(_e412);
let _e414 = (*p_2);
let _e415 = fract(_e414);
f = ((_e415 * _e415) * (vec2<f32>(3f, 3f) - (_e415 * 2f)));
param_5 = _e413;
let _e420 = hash21_f((&param_5));
param_6 = (_e413 + vec2<f32>(1f, 0f));
let _e422 = hash21_f((&param_6));
let _e424 = f[0u];
param_7 = (_e413 + vec2<f32>(0f, 1f));
let _e427 = hash21_f((&param_7));
param_8 = (_e413 + vec2<f32>(1f, 1f));
let _e429 = hash21_f((&param_8));
let _e430 = f[0u];
let _e433 = f[1u];
return mix(mix(_e420, _e422, _e424), mix(_e427, _e429, _e430), _e433);
}
fn msNoise_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var u: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e412 = (*p_3);
let _e413 = floor(_e412);
let _e414 = (*p_3);
let _e415 = (_e414 - _e413);
let _e419 = ((_e415 * _e415) * (vec2<f32>(3f, 3f) - (_e415 * 2f)));
u = _e419;
param_9 = _e413;
let _e423 = hash21_f((&param_9));
param_10 = (_e413 + vec2<f32>(1f, 0f));
let _e425 = hash21_f((&param_10));
param_11 = (_e413 + vec2<f32>(0f, 1f));
let _e427 = hash21_f((&param_11));
param_12 = (_e413 + vec2<f32>(1f, 1f));
let _e429 = hash21_f((&param_12));
let _e432 = (((_e423 - _e425) - _e427) + _e429);
let _e433 = (_e425 - _e423);
let _e435 = u[0u];
let _e438 = (_e427 - _e423);
let _e440 = u[1u];
let _e443 = u[0u];
let _e445 = u[1u];
let _e452 = (((_e415 * 6f) * (vec2<f32>(1f, 1f) - _e415)) * (vec2<f32>(_e433, _e438) + (_e419.yx * _e432)));
return vec3<f32>((((_e423 + (_e433 * _e435)) + (_e438 * _e440)) + ((_e432 * _e443) * _e445)), _e452.x, _e452.y);
}
fn msHill_f(q_1: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, tall: ptr<function, f32>, px: ptr<function, f32>) -> vec4<f32> {
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var g1_: vec3<f32>;
var param_16: vec2<f32>;
var g2_: vec3<f32>;
var param_17: vec2<f32>;
var g3_: vec3<f32>;
var param_18: vec2<f32>;
var n: vec3<f32>;
var phi_1587_: bool;
var phi_5666_: f32;
var phi_5667_: f32;
var phi_5668_: f32;
let _e421 = (*q_1)[0u];
let _e423 = (*c_6)[0u];
let _e426 = (*c_6)[1u];
let _e427 = ((_e421 - _e423) / _e426);
let _e429 = (*q_1)[1u];
let _e430 = (_e429 + 0.02f);
let _e432 = (abs(_e427) > 2.2f);
phi_1587_ = _e432;
if !(_e432) {
let _e434 = (*tall);
phi_1587_ = (_e430 > (_e434 * 1.3f));
}
let _e438 = phi_1587_;
if _e438 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e440 = (*c_6)[0u];
param_13 = vec2<f32>(((_e427 * 2.2f) + (_e440 * 31f)), 0.5f);
let _e444 = noise_f((&param_13));
let _e446 = (*c_6)[0u];
param_14 = vec2<f32>(((_e427 * 6.5f) + (_e446 * 17f)), 3.5f);
let _e450 = noise_f((&param_14));
let _e454 = (*c_6)[0u];
param_15 = vec2<f32>((_e427 * 19f), (_e454 * 70f));
let _e457 = noise_f((&param_15));
let _e460 = (((_e444 + (0.45f * _e450)) + (0.16f * _e457)) - 0.8f);
let _e461 = (*tall);
let _e468 = exp(((-(_e427) * _e427) * 1.1f));
let _e469 = ((_e461 * (1f + (0.34f * _e460))) * _e468);
let _e472 = given.uOwn[6i];
phi_5666_ = _e469;
if (_e472 > 0f) {
let _e474 = (*tall);
let _e478 = (*c_6)[0u];
phi_5666_ = (_e469 + ((((_e472 * _e474) * 0.5f) * (abs((fract((((_e427 * 1.7f) + (_e478 * 5f)) + (0.4f * _e460))) - 0.5f)) - 0.25f)) * _e468));
}
let _e491 = phi_5666_;
let _e492 = (_e472 < 0f);
phi_5667_ = _e491;
if _e492 {
let _e493 = (*tall);
let _e494 = (*c_6)[0u];
phi_5667_ = mix(_e491, min((_e491 * 1.5f), ((_e493 * (0.5f + (0.06f * floor((3f * fract((_e494 * 7.7f))))))) + (0.004f * _e460))), -(_e472));
}
let _e509 = phi_5667_;
let _e510 = (*px);
let _e512 = (*px);
let _e514 = smoothstep(-(_e510), _e512, (_e509 - _e430));
if (_e514 <= 0f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
phi_5668_ = _e509;
if _e492 {
let _e516 = (*tall);
phi_5668_ = mix(_e509, ((_e516 * (1.6f + (0.3f * _e460))) * _e468), -(_e472));
}
let _e524 = phi_5668_;
let _e530 = sqrt(max(log((max(_e524, 0.0001f) / max(_e430, 0.001f))), 0f));
let _e532 = atan2(_e427, (_e530 + 0.2f));
let _e533 = (*tall);
let _e534 = (_e430 / _e533);
let _e536 = (*c_6)[0u];
param_16 = vec2<f32>((((_e532 * 4f) + (_e536 * 9f)) + _e534), (_e534 * 2.2f));
let _e542 = msNoise_f((&param_16));
g1_ = _e542;
let _e547 = (*c_6)[0u];
param_17 = vec2<f32>(((_e532 * 10f) - (2f * _e534)), ((_e534 * 7f) + (_e547 * 5f)));
let _e551 = msNoise_f((&param_17));
g2_ = _e551;
let _e554 = g1_[0u];
param_18 = vec2<f32>(((_e427 * 17f) + _e554), (_e534 * 19f));
let _e558 = msNoise_f((&param_18));
g3_ = _e558;
let _e559 = (*tall);
let _e561 = (*c_6)[1u];
let _e562 = ((1.1f * _e559) / _e561);
n = vec3<f32>((((2.2f * _e427) * _e534) * _e562), 0.62f, ((((-2f * _e530) * _e534) * _e562) - 0.12f));
let _e572 = g1_[1u];
let _e575 = g2_[1u];
let _e579 = g3_[1u];
let _e583 = n[0u];
n[0u] = (_e583 - (((0.5f * _e572) + (0.3f * _e575)) + (0.16f * _e579)));
let _e586 = g2_[2u];
let _e589 = g3_[2u];
let _e593 = n[1u];
n[1u] = (_e593 + ((0.25f * _e586) + (0.14f * _e589)));
let _e595 = n;
let _e596 = normalize(_e595);
return vec4<f32>(_e596.x, _e596.y, _e596.z, _e514);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e407 = (*a);
let _e408 = cos(_e407);
let _e409 = (*a);
let _e410 = sin(_e409);
return mat2x2<f32>(vec2<f32>(_e408, -(_e410)), vec2<f32>(_e410, _e408));
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_19: vec2<f32>;
var param_20: f32;
var phi_5642_: f32;
var phi_5641_: f32;
var phi_5640_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5642_ = 0.5f;
phi_5641_ = 0f;
phi_5640_ = 0i;
loop {
let _e410 = phi_5642_;
let _e412 = phi_5641_;
let _e414 = phi_5640_;
local = _e412;
if (_e414 < 5i) {
let _e416 = (*p_4);
param_19 = _e416;
let _e417 = noise_f((&param_19));
param_20 = 0.5f;
let _e420 = rot_f((&param_20));
let _e421 = (*p_4);
(*p_4) = (((_e420 * _e421) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e410 * 0.5f);
local_2 = (_e412 + (_e410 * _e417));
continue;
} else {
break;
}
continuing {
let _e431 = local_1;
phi_5642_ = _e431;
let _e434 = local_2;
phi_5641_ = _e434;
phi_5640_ = (_e414 + 1i);
}
}
let _e428 = local;
return _e428;
}
fn msAir_f(el: ptr<function, f32>) -> vec3<f32> {
let _e409 = given.uKind[3i];
let _e413 = given.uKind[2i];
let _e417 = (*el);
let _e422 = given.uLevel;
return (mix((_e409 * _e409), ((mix(_e413, _e409, vec3<f32>(0.25f, 0.25f, 0.25f)) * _e413) * 0.8f), vec3(smoothstep(0f, 0.34f, _e417))) * (0.85f + (0.3f * _e422)));
}
fn msHash_f(c_7: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e407 = (*c_7);
let _e411 = fract(((_e407.xyx + vec3<f32>(41f, 41f, 41f)) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
let _e416 = (_e411 + vec3(dot(_e411, (_e411.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
return fract(((_e416.xxy + _e416.yzz) * _e416.zyx));
}
fn msSky_f(p_5: ptr<function, vec2<f32>>, q_2: ptr<function, vec2<f32>>, b: ptr<function, bool>) -> vec3<f32> {
var sh: vec3<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var c_8: vec2<f32>;
var k: vec2<f32>;
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: vec2<f32>;
var d: vec2<f32>;
var c_9: vec3<f32>;
var h_1: vec4<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: vec2<f32>;
var phi_5843_: vec3<f32>;
var phi_5842_: vec3<f32>;
var phi_5841_: vec3<f32>;
var phi_5832_: bool;
var phi_5873_: f32;
var phi_5875_: f32;
var phi_5840_: vec3<f32>;
var phi_5833_: bool;
var phi_5839_: vec3<f32>;
var phi_5834_: bool;
var phi_3831_: bool;
var phi_5837_: vec3<f32>;
var phi_5835_: i32;
var phi_3845_: bool;
var phi_5847_: f32;
var phi_5851_: vec3<f32>;
var phi_5852_: vec3<f32>;
var phi_5853_: vec3<f32>;
var phi_5854_: vec3<f32>;
var phi_5855_: vec3<f32>;
var phi_5870_: vec3<f32>;
var phi_5876_: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
let _e433 = given.uRes[1u];
let _e434 = (1f / _e433);
let _e437 = given.uOwn[4i];
let _e438 = max(_e437, 0f);
let _e440 = max(-(_e437), 0f);
let _e441 = (*b);
let _e442 = (_e440 > 0f);
phi_5842_ = vec3<f32>(0f, 0f, 0f);
if (_e441 || _e442) {
let _e444 = (*p_5);
let _e446 = floor((_e444 * 40f));
param_21 = _e446;
let _e447 = msHash_f((&param_21));
sh = _e447;
let _e448 = (*p_5);
let _e457 = (*p_5)[1u];
let _e460 = (*p_5)[0u];
let _e462 = ((_e457 - 0.36f) - (0.42f * _e460));
let _e467 = (*p_5);
param_22 = (_e467 * 3f);
let _e469 = noise_f((&param_22));
let _e472 = (exp(((-(_e462) * _e462) * 18f)) * (0.5f + (0.5f * _e469)));
let _e474 = sh[2u];
let _e475 = pow(_e474, 16f);
let _e485 = ((((vec3<f32>(0.75f, 0.85f, 1f) * _e475) * (1f - smoothstep(0.02f, (0.05f + (0.06f * _e475)), length(((((_e448 * 40f) - _e446) - vec2<f32>(0.15f, 0.15f)) - (_e447.xy * 0.7f)))))) * (0.35f + _e472)) + (vec3<f32>(0.0015f, 0.0035f, 0.009f) * _e472));
let _e486 = (*b);
phi_5843_ = _e485;
if !(_e486) {
phi_5843_ = (_e485 * _e440);
}
let _e490 = phi_5843_;
phi_5842_ = _e490;
}
let _e492 = phi_5842_;
phi_5841_ = _e492;
phi_5832_ = _e442;
loop {
let _e494 = phi_5841_;
let _e496 = phi_5832_;
local_5 = _e494;
if _e496 {
let _e497 = (*q_2);
let _e498 = (*b);
let _e500 = (*b);
let _e505 = ((_e497 - vec2<f32>(select(-0.2f, 0.26f, _e498), mix(-0.5f, select(0.13f, 0.2f, _e500), _e440))) * vec2<f32>(3.7037036f, 3.7037036f));
c_8 = _e505;
param_23 = 0.38f;
let _e506 = rot_f((&param_23));
let _e507 = (_e506 * _e505);
k = _e507;
let _e508 = length(_e505);
let _e510 = (7.4074073f / _e433);
let _e517 = given.uKind[4i];
let _e518 = (_e517 * _e517);
let _e521 = given.uKind[1i];
let _e524 = k[1u];
param_24 = (_e507 * vec2<f32>(1.5f, 5f));
let _e527 = noise_f((&param_24));
let _e534 = k[0u];
let _e537 = given.uTime;
let _e540 = k[1u];
param_25 = vec2<f32>(((_e534 * 2f) + (_e537 * 0.01f)), (_e540 * 17f));
let _e543 = noise_f((&param_25));
let _e549 = mix(_e518, (_e521 * _e521), vec3(smoothstep(0.3f, 0.7f, ((0.5f + (0.25f * sin(((_e524 * 13f) + (1.5f * _e527))))) + (0.5f * (_e543 - 0.5f))))));
let _e553 = (*b);
let _e563 = smoothstep((1f - _e510), (1f + _e510), _e508);
let _e566 = given.uPad;
let _e575 = max((_e508 - 1f), 0f);
let _e582 = (*b);
if _e582 {
let _e584 = c_8[0u];
phi_5873_ = -(_e584);
} else {
let _e587 = c_8[0u];
phi_5873_ = _e587;
}
let _e589 = phi_5873_;
let _e595 = length((_e507 * vec2<f32>(1f, 4.2f)));
param_26 = vec2<f32>((_e595 * 24f), 3f);
let _e602 = noise_f((&param_26));
let _e617 = given.uLevel;
let _e622 = k[1u];
if (_e622 < 0f) {
phi_5875_ = 1f;
} else {
phi_5875_ = _e563;
}
let _e625 = phi_5875_;
local_4 = mix((mix(_e494, (_e549 * ((clamp(((dot(vec3<f32>(_e505.x, _e505.y, sqrt(max((1f - (_e508 * _e508)), 0f))), normalize(vec3<f32>(select(0.8f, -0.75f, _e553), 0.45f, 0.35f))) * 1.1f) + 0.06f), 0f, 1f) * (0.85f + (0.5f * _e566))) + 0.004f)), vec3((1f - _e563))) + ((((_e549 * exp((_e575 * -12f))) * 0.12f) * _e563) * clamp((0.4f + _e589), 0f, 1f))), (((_e518 * 0.6f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * (0.6f + (0.6f * _e617))), vec3((((((smoothstep(1.32f, 1.38f, _e595) * (1f - smoothstep(2.05f, 2.15f, _e595))) * (0.35f + (0.65f * _e602))) * (1f - (0.8f * exp((((1.78f - _e595) * (_e595 - 1.78f)) * 900f))))) * 0.75f) * _e625)));
continue;
} else {
break;
}
continuing {
let _e1014 = local_4;
phi_5841_ = _e1014;
phi_5832_ = false;
}
}
let _e629 = (_e438 > 0f);
let _e1020 = local_5;
phi_5840_ = _e1020;
phi_5833_ = _e629;
loop {
let _e631 = phi_5840_;
let _e633 = phi_5833_;
local_7 = _e631;
if _e633 {
let _e635 = (*q_2)[1u];
let _e636 = max(_e635, 0f);
param_27 = _e636;
let _e637 = msAir_f((&param_27));
let _e639 = (*q_2)[0u];
let _e642 = given.uTime;
param_28 = vec2<f32>(((_e639 * 1.6f) - (_e642 * 0.004f)), (_e636 * 9f));
let _e647 = fbm_f((&param_28));
local_6 = mix(_e631, (_e637 * (0.94f + (0.16f * smoothstep(0.35f, 0.8f, _e647)))), vec3(_e438));
continue;
} else {
break;
}
continuing {
let _e1022 = local_6;
phi_5840_ = _e1022;
phi_5833_ = false;
}
}
let _e656 = given.uOwn[7i];
let _e1026 = local_7;
phi_5839_ = _e1026;
phi_5834_ = (_e656 < 0f);
loop {
let _e659 = phi_5839_;
let _e661 = phi_5834_;
local_9 = _e659;
if _e661 {
let _e662 = (*q_2);
let _e664 = msSun[0u];
let _e666 = msSun[1u];
let _e669 = -(_e656);
let _e672 = (_e662 - vec2<f32>(atan2(_e664, max(_e666, 0.05f)), mix(-0.12f, 0.075f, _e669)));
d = _e672;
let _e673 = length(_e672);
let _e674 = msLight;
let _e678 = given.uKind[4i];
let _e693 = d[1u];
let _e694 = abs(_e693);
let _e698 = d[0u];
local_8 = (_e659 + ((((_e674 * 0.6f) + (_e678 * _e678)) * _e669) * ((((1f - smoothstep((0.042f - _e434), (0.045f + _e434), _e673)) * 1.6f) + (0.35f * exp((_e673 * -7f)))) + (0.2f * exp(((_e694 * -20f) - (abs(_e698) * 2.5f)))))));
continue;
} else {
break;
}
continuing {
let _e1028 = local_8;
phi_5839_ = _e1028;
phi_5834_ = false;
}
}
let _e707 = (*b);
phi_3831_ = _e707;
if !(_e707) {
let _e711 = given.uOwn[6i];
phi_3831_ = (_e711 != 0f);
}
let _e714 = phi_3831_;
let _e1033 = local_9;
phi_5837_ = _e1033;
phi_5835_ = select(6i, 0i, _e714);
loop {
let _e717 = phi_5837_;
let _e719 = phi_5835_;
local_3 = _e717;
let _e720 = (*b);
phi_3845_ = _e720;
if _e720 {
let _e723 = given.uOwn[6i];
phi_3845_ = (_e723 <= 0f);
}
let _e726 = phi_3845_;
if (_e719 < select(9i, 6i, _e726)) {
let _e730 = table_0[_e719];
c_9 = _e730;
let _e733 = given.uOwn[6i];
if (_e733 > 0f) {
let _e737 = (*b);
let _e742 = c_9;
let _e744 = (_e742.yz * vec2<f32>((1f - (0.2f * _e733)), (1f + (select(0.9f, 1.1f, _e737) * _e733))));
c_9[1u] = _e744.x;
c_9[2u] = _e744.y;
}
let _e749 = (_e733 < 0f);
if _e749 {
let _e753 = c_9[2u];
let _e759 = c_9;
let _e761 = (_e759.yz * vec2<f32>((1f - (0.15f * _e733)), (1f - (select(0.9f, 0.1f, (_e753 > 0.16f)) * _e733))));
c_9[1u] = _e761.x;
c_9[2u] = _e761.y;
}
let _e765 = (*b);
if (!(_e765) && (_e719 < 6i)) {
let _e771 = c_9[2u];
c_9[2u] = (_e771 * abs(_e733));
}
if (_e733 == 0f) {
let _e775 = c_9[2u];
phi_5847_ = _e775;
} else {
let _e777 = c_9[2u];
phi_5847_ = (_e777 + 0.0001f);
}
let _e780 = phi_5847_;
let _e781 = (*q_2);
param_29 = _e781;
let _e782 = c_9;
param_30 = _e782.xy;
param_31 = _e780;
param_32 = _e434;
let _e784 = msHill_f((&param_29), (&param_30), (&param_31), (&param_32));
h_1 = _e784;
let _e786 = h_1[3u];
if (_e786 <= 0f) {
phi_5876_ = _e717;
continue;
}
let _e789 = (*q_2)[1u];
let _e792 = c_9[2u];
let _e793 = ((_e789 + 0.02f) / _e792);
let _e794 = (*b);
if _e794 {
let _e795 = msLight;
let _e796 = _e784.xyz;
let _e804 = given.uLow;
let _e814 = h_1[0u];
let _e818 = h_1[1u];
let _e823 = c_9[2u];
let _e828 = given.uCue;
let _e832 = given.uMic;
phi_5851_ = (((_e795 * (((0.34f * pow((clamp(dot(_e796, vec3<f32>(-0.8f, 0.45f, -0.39f)), 0f, 1f) + 0.001f), 1.3f)) + 0.012f) + (0.02f * _e804))) * (0.35f + (0.65f * _e793))) + ((vec3<f32>(1f, 0.56f, 0.24f) * ((clamp(dot(_e796, vec3<f32>(0.94f, 0.28f, -0.2f)), 0f, 1f) * smoothstep(0.6f, 0.85f, ((_e793 + (0.16f * _e814)) + (0.1f * _e818)))) * step(0.16f, _e823))) * ((0.5f + (1.6f * _e828)) + (0.5f * _e832))));
} else {
let _e837 = msLight;
let _e845 = h_1[0u];
let _e851 = given.uMic;
phi_5851_ = (((((_e837 * clamp((dot(_e784.xyz, vec3<f32>(0.97f, 0.22f, 0.1f)) - 0.14f), 0f, 1f)) * 1.5f) * smoothstep(0.2f, 0.75f, (_e793 + (0.25f * _e845)))) * (1f + (0.6f * _e851))) + vec3<f32>(0.002f, 0.003f, 0.005f));
}
let _e857 = phi_5851_;
phi_5852_ = _e857;
if _e749 {
let _e861 = (*q_2)[0u];
param_33 = vec2<f32>((_e861 * 9f), (_e793 * 3f));
let _e865 = noise_f((&param_33));
phi_5852_ = (_e857 * (1f - ((0.3f * _e733) * sin((((_e793 * 26f) + (2f * _e865)) + f32(_e719))))));
}
let _e875 = phi_5852_;
let _e878 = given.uOwn[5i];
let _e879 = (_e878 > 0f);
phi_5853_ = _e875;
if _e879 {
let _e882 = given.uKind[0i];
let _e885 = given.uKind[1i];
let _e888 = mix(_e882, _e885, vec3(clamp(_e793, 0f, 1f)));
phi_5853_ = (_e875 * mix(vec3<f32>(1f, 1f, 1f), ((_e888 * _e888) * 2f), vec3(_e878)));
}
let _e895 = phi_5853_;
phi_5854_ = _e895;
if (_e878 < 0f) {
phi_5854_ = (_e895 * (1f - (0.7f * _e878)));
}
let _e901 = phi_5854_;
phi_5870_ = _e901;
if _e629 {
if _e879 {
let _e904 = given.uKind[0i];
let _e907 = given.uKind[1i];
phi_5855_ = (mix(_e904, _e907, vec3(clamp(_e793, 0f, 1f))) * _e904);
} else {
phi_5855_ = vec3<f32>(0.2f, 0.2f, 0.2f);
}
let _e913 = phi_5855_;
let _e916 = msSun[0u];
param_34 = 0f;
let _e923 = msAir_f((&param_34));
phi_5870_ = mix(_e901, mix((_e913 * (0.35f + (0.9f * clamp(dot(_e784.xyz, vec3<f32>(_e916, 0.5f, -0.4f)), 0f, 1f)))), _e923, vec3(((0.35f + (0.35f * fract((f32(_e719) * 0.618f)))) * (1f - (0.55f * max(_e733, 0f)))))), vec3(_e438));
}
let _e938 = phi_5870_;
let _e939 = h_1[3u];
phi_5876_ = mix(_e717, _e938, vec3(_e939));
continue;
} else {
break;
}
continuing {
let _e943 = phi_5876_;
phi_5837_ = _e943;
phi_5835_ = (_e719 + 1i);
}
}
let _e946 = (*q_2)[1u];
let _e947 = max(_e946, 0f);
let _e949 = (*q_2)[0u];
let _e950 = (*b);
let _e952 = (_e949 - select(0.25f, 0.1f, _e950));
let _e955 = given.uSpace;
let _e959 = (*q_2)[0u];
let _e962 = given.uTime;
param_35 = vec2<f32>(((_e959 * 7f) - (_e962 * 0.01f)), ((_e947 * 34f) + (_e962 * 0.015f)));
let _e969 = noise_f((&param_35));
let _e972 = msLight;
let _e975 = given.uHigh;
let _e978 = given.uEnergy;
let _e984 = local_3;
let _e986 = (*b);
let _e987 = msLight;
let _e991 = given.uCue;
return ((_e984 + ((_e972 * (exp((-(_e947) * mix(60f, 22f, _e955))) * (0.4f + _e969))) * (0.006f + ((0.14f * _e975) * (0.5f + _e978))))) + ((((select(_e987, vec3<f32>(1f, 0.66f, 0.36f), vec3(_e986)) * _e991) * 1.6f) * ((0.6f * exp((_e947 * -60f))) + exp((_e947 * -300f)))) * exp(((-(_e952) * _e952) / (0.03f + (0.5f * (1f - _e991)))))));
}
fn hash22_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_36: vec2<f32>;
var param_37: vec2<f32>;
let _e409 = (*p_6);
param_36 = _e409;
let _e410 = hash21_f((&param_36));
let _e411 = (*p_6);
param_37 = ((_e411 + vec2(_e410)) + vec2<f32>(17.3f, 17.3f));
let _e415 = hash21_f((&param_37));
return vec2<f32>(_e410, _e415);
}
fn msLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_5643_: f32;
var phi_5644_: f32;
var phi_5645_: f32;
var phi_5646_: f32;
let _e407 = (*k_1);
if (_e407 == 0i) {
let _e410 = given.uDrone;
phi_5646_ = _e410;
} else {
let _e411 = (*k_1);
if (_e411 == 1i) {
let _e414 = given.uPad;
phi_5645_ = _e414;
} else {
let _e415 = (*k_1);
if (_e415 == 2i) {
let _e418 = given.uTexture;
phi_5644_ = _e418;
} else {
let _e419 = (*k_1);
if (_e419 == 3i) {
let _e422 = given.uPhrase;
phi_5643_ = _e422;
} else {
let _e424 = given.uHits;
phi_5643_ = _e424;
}
let _e426 = phi_5643_;
phi_5644_ = _e426;
}
let _e428 = phi_5644_;
phi_5645_ = _e428;
}
let _e430 = phi_5645_;
phi_5646_ = _e430;
}
let _e432 = phi_5646_;
return _e432;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e407 = (*x);
let _e409 = (clamp(_e407, 0f, 1f) * 15f);
let _e411 = i32(floor(_e409));
let _e414 = given.uBands[_e411];
let _e419 = given.uBands[min((_e411 + 1i), 15i)];
return mix(_e414, _e419, fract(_e409));
}
fn msInk_f(k_2: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e407 = (*k_2);
let _e408 = (*k_2);
(*k_2) = (_e408 * _e407);
let _e410 = (*k_2);
let _e412 = (*k_2)[0u];
let _e414 = (*k_2)[1u];
let _e416 = (*k_2)[2u];
return (_e410 / vec3(max(max(_e412, max(_e414, _e416)), 0.05f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_377_: bool;
var phi_384_: bool;
var phi_391_: bool;
let _e408 = (*uv)[0u];
let _e409 = (_e408 < 0f);
phi_377_ = _e409;
if !(_e409) {
let _e411 = (*uv)[0u];
phi_377_ = (_e411 > 1f);
}
let _e414 = phi_377_;
phi_384_ = _e414;
if !(_e414) {
let _e417 = (*uv)[1u];
phi_384_ = (_e417 < 0f);
}
let _e420 = phi_384_;
phi_391_ = _e420;
if !(_e420) {
let _e423 = (*uv)[1u];
phi_391_ = (_e423 > 1f);
}
let _e426 = phi_391_;
if _e426 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e427 = (*uv);
let _e428 = textureSample(uMapT, uMapS, _e427);
return _e428;
}
fn msDune_f(x_1: ptr<function, vec2<f32>>) -> f32 {
let _e408 = (*x_1)[1u];
let _e411 = (*x_1)[0u];
let _e416 = (*x_1)[0u];
let _e418 = (*x_1)[1u];
let _e423 = (((_e408 * 1.7f) + (1.1f * sin((_e411 * 0.47f)))) + (0.6f * sin(((_e416 * 1.13f) + (_e418 * 0.31f)))));
let _e424 = (*x_1)[1u];
let _e426 = (*x_1)[0u];
let _e429 = (*x_1)[0u];
let _e431 = (*x_1)[1u];
let _e441 = abs(sin((_e423 + (0.5f * sin((_e423 + 0.6f))))));
let _e452 = (*x_1)[0u];
let _e454 = (*x_1)[1u];
let _e463 = given.uOwn[3i];
return ((((0.31f * (1f - sqrt(((_e441 * _e441) + 0.0012f)))) + (0.05f * (1f - abs(sin((((_e424 * 3.1f) - (_e426 * 1.4f)) + (0.8f * sin(((_e429 * 1.7f) + _e431))))))))) * (0.55f + (0.45f * sin(((_e452 * 0.33f) + (_e454 * 0.21f)))))) * max(_e463, 0f));
}
fn msBowl_f(x_2: ptr<function, vec2<f32>>, cell: ptr<function, f32>, few: ptr<function, f32>) -> f32 {
var h_2: vec3<f32>;
var param_38: vec2<f32>;
var v: vec2<f32>;
var d_1: vec2<f32>;
var d2_: vec2<f32>;
var hh: vec2<f32>;
var phi_5660_: f32;
var phi_5659_: bool;
var local_10: f32;
var phi_1219_: bool;
var local_11: f32;
var local_12: f32;
let _e415 = (*x_2);
let _e416 = floor(_e415);
let _e417 = (*cell);
param_38 = (_e416 + vec2((_e417 * 7f)));
let _e421 = msHash_f((&param_38));
h_2 = _e421;
let _e423 = h_2[2u];
let _e425 = h_2[2u];
let _e427 = (0.34f + ((0.66f * _e423) * _e425));
let _e428 = (0.27f * _e427);
let _e429 = (*x_2);
let _e433 = (_e421.xy - vec2<f32>(0.5f, 0.5f));
let _e438 = (((_e429 - _e416) - vec2<f32>(0.5f, 0.5f)) - ((_e433 * 2f) * (0.5f - (_e427 * 0.47250003f))));
let _e442 = given.uOwn[2i];
phi_5660_ = dot(_e438, _e438);
phi_5659_ = (_e442 < 0f);
loop {
let _e445 = phi_5660_;
let _e447 = phi_5659_;
local_10 = _e445;
local_11 = _e445;
if _e447 {
let _e448 = (_e438 * _e438);
let _e449 = (_e448 * _e448);
v = (_e449 * _e449);
let _e453 = v[0u];
let _e455 = v[1u];
let _e462 = mix(sqrt(_e445), sqrt(sqrt(sqrt(((_e453 + _e455) + 0.000000000000000000000001f)))), -(_e442));
local_12 = (_e462 * _e462);
continue;
} else {
break;
}
continuing {
let _e569 = local_12;
phi_5660_ = _e569;
phi_5659_ = false;
}
}
let _e467 = local_10;
let _e468 = (_e467 > ((_e427 * 1.3068001f) * _e428));
phi_1219_ = _e468;
if !(_e468) {
let _e471 = h_2[1u];
let _e473 = h_2[2u];
let _e477 = (*few);
phi_1219_ = (fract(((_e471 * 23f) + (_e473 * 3f))) < _e477);
}
let _e480 = phi_1219_;
if _e480 {
return 0f;
}
let _e482 = local_11;
let _e484 = max(sqrt(_e482), 0.0001f);
let _e488 = clamp((0.1f + (_e427 * 0.28000003f)), 0f, 1f);
let _e490 = h_2[0u];
let _e492 = h_2[2u];
let _e496 = mix(0.35f, 1f, fract(((_e490 * 17f) + (_e492 * 5f))));
d_1 = (_e438 / vec2(_e484));
let _e500 = d_1[0u];
let _e501 = d_1[0u];
let _e504 = d_1[1u];
let _e505 = d_1[1u];
let _e508 = d_1[0u];
let _e510 = d_1[1u];
let _e512 = vec2<f32>(((_e500 * _e501) - (_e504 * _e505)), ((2f * _e508) * _e510));
d2_ = _e512;
hh = _e433;
let _e517 = d2_[0u];
let _e518 = d_1[0u];
let _e521 = d2_[1u];
let _e522 = d_1[1u];
let _e527 = hh[1u];
let _e530 = d2_[0u];
let _e531 = d2_[0u];
let _e533 = d2_[1u];
let _e534 = d2_[1u];
let _e539 = hh[0u];
let _e542 = (_e428 * (((1f + (0.1f * dot(_e512, _e433))) + ((0.12f * ((_e517 * _e518) - (_e521 * _e522))) * _e527)) + ((0.1f * ((_e530 * _e531) - (_e533 * _e534))) * _e539)));
let _e543 = (_e484 / _e542);
if (_e543 < 1f) {
let _e548 = clamp(((_e543 - _e488) / (1f - _e488)), 0f, 1f);
let _e555 = (*cell);
return ((((((0.265f * _e548) * (1f + _e548)) - 0.4f) * _e496) * _e542) * _e555);
}
let _e558 = max((1.7f - _e543), 0f);
let _e559 = (_e558 * 1.4285715f);
let _e565 = (*cell);
return ((((((_e558 * 0.18571429f) * _e559) * _e559) * _e496) * _e542) * _e565);
}
fn msWave_f(x_3: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e407 = (*x_3);
return ((_e407.yx * vec2<f32>(0.83f, 0.71f)) + vec2<f32>(0.4f, 2.1f));
}
fn msGround_f(x_4: ptr<function, vec2<f32>>) -> f32 {
var w: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: vec2<f32>;
var phi_5665_: f32;
var phi_5664_: bool;
var local_13: f32;
var local_14: f32;
let _e416 = (*x_4);
param_39 = _e416;
let _e417 = msWave_f((&param_39));
let _e418 = sin(_e417);
w = _e418;
let _e420 = (*x_4);
(*x_4) = (_e420 + (_e418 * 0.3f));
let _e422 = (*x_4);
let _e423 = msMany;
let _e424 = (_e422 * _e423);
param_40 = ((mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f)) * _e424) * vec2<f32>(0.23809525f, 0.23809525f));
param_41 = 4.2f;
param_42 = 0.15f;
let _e427 = msBowl_f((&param_40), (&param_41), (&param_42));
param_43 = ((mat2x2<f32>(vec2<f32>(0.777f, -0.629f), vec2<f32>(0.629f, 0.777f)) * _e424) * vec2<f32>(0.6666667f, 0.6666667f));
param_44 = 1.5f;
param_45 = 0.12f;
let _e430 = msBowl_f((&param_43), (&param_44), (&param_45));
let _e432 = msFlip;
let _e434 = msKeep;
let _e436 = msMany;
msPit = ((((_e427 + _e430) * _e432) * _e434) / _e436);
let _e438 = msHump;
let _e440 = w[0u];
let _e443 = w[1u];
let _e445 = msPit;
let _e449 = given.uOwn[3i];
phi_5665_ = (((_e438 * _e440) * _e443) + _e445);
phi_5664_ = (_e449 > 0f);
loop {
let _e452 = phi_5665_;
let _e454 = phi_5664_;
local_13 = _e452;
if _e454 {
let _e455 = (*x_4);
param_46 = _e455;
let _e456 = msDune_f((&param_46));
local_14 = (_e452 + _e456);
continue;
} else {
break;
}
continuing {
let _e464 = local_14;
phi_5665_ = _e464;
phi_5664_ = false;
}
}
let _e458 = msLevel;
let _e460 = local_13;
return max(_e460, _e458);
}
fn msCast_f(x_5: ptr<function, vec2<f32>>, h_3: ptr<function, f32>) -> f32 {
var param_47: vec2<f32>;
var phi_5671_: f32;
var phi_5670_: f32;
var phi_5669_: i32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
phi_5671_ = 0.09f;
phi_5670_ = 0f;
phi_5669_ = 0i;
loop {
let _e410 = phi_5671_;
let _e412 = phi_5670_;
let _e414 = phi_5669_;
local_15 = _e412;
if (_e414 < 7i) {
let _e416 = (*x_5);
let _e417 = msSun;
param_47 = (_e416 + (_e417 * _e410));
let _e420 = msGround_f((&param_47));
let _e421 = (*h_3);
let _e423 = msTan;
local_16 = (_e410 * 1.6f);
local_17 = max(_e412, (((_e420 - _e421) - (_e423 * _e410)) / (0.02f + (0.1f * _e410))));
continue;
} else {
break;
}
continuing {
let _e438 = local_16;
phi_5671_ = _e438;
let _e441 = local_17;
phi_5670_ = _e441;
phi_5669_ = (_e414 + 1i);
}
}
let _e433 = local_15;
return (1f - smoothstep(0f, 1f, _e433));
}
fn msShade_f(turn_1: ptr<function, mat2x2<f32>>, y: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var s: vec2<f32>;
var phi_5658_: f32;
let _e410 = msRim;
let _e412 = msAt;
if ((_e410 <= 0f) || (_e412 > 1.8f)) {
return 1f;
}
let _e415 = (*turn_1);
let _e416 = msSun;
let _e417 = (_e415 * _e416);
s = _e417;
let _e418 = msQ;
let _e419 = dot(_e418, _e417);
let _e421 = msQ[0u];
let _e423 = s[1u];
let _e426 = msQ[1u];
let _e428 = s[0u];
let _e430 = ((_e421 * _e423) - (_e426 * _e428));
let _e432 = (1f - (_e430 * _e430));
if (_e432 <= 0f) {
return 1f;
}
let _e434 = sqrt(_e432);
let _e435 = msRim;
let _e436 = (*y);
let _e437 = msR;
let _e439 = (_e435 - (_e436 / _e437));
let _e441 = (-(_e419) - _e434);
let _e442 = (*soft);
let _e446 = msTan;
let _e450 = msOut;
let _e452 = (smoothstep(0f, (2f * _e442), (_e439 - (max((_e434 - _e419), 0f) * _e446))) * (1f - _e450));
phi_5658_ = _e452;
if (_e441 > 0f) {
let _e454 = (*soft);
let _e456 = msTan;
let _e460 = msOut;
phi_5658_ = (_e452 + (smoothstep(0f, (2f * _e454), (_e439 - (_e441 * _e456))) * _e460));
}
let _e464 = phi_5658_;
let _e465 = msAt;
return (1f - (_e464 * (1f - smoothstep(1.5f, 1.8f, _e465))));
}
fn msCrater_f(x_6: ptr<function, vec2<f32>>, turn_2: ptr<function, mat2x2<f32>>, cell_1: ptr<function, f32>, most: ptr<function, f32>, few_1: ptr<function, f32>) -> vec3<f32> {
var h_4: vec3<f32>;
var param_48: vec2<f32>;
var v_1: vec2<f32>;
var d_2: vec2<f32>;
var d2_1: vec2<f32>;
var hh_1: vec2<f32>;
var phi_5650_: vec2<f32>;
var phi_5648_: f32;
var phi_5647_: bool;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: vec2<f32>;
var local_22: f32;
var phi_5653_: f32;
var phi_974_: bool;
var phi_5657_: f32;
var phi_5656_: f32;
var local_23: vec2<f32>;
var local_24: f32;
let _e417 = (*turn_2);
let _e418 = (*x_6);
let _e420 = (*cell_1);
(*x_6) = ((_e417 * _e418) / vec2(_e420));
let _e423 = (*x_6);
let _e424 = floor(_e423);
let _e425 = (*cell_1);
param_48 = (_e424 + vec2((_e425 * 7f)));
let _e429 = msHash_f((&param_48));
h_4 = _e429;
let _e430 = (*most);
let _e432 = h_4[2u];
let _e434 = h_4[2u];
let _e437 = (_e430 * (0.34f + ((0.66f * _e432) * _e434)));
let _e439 = h_4[0u];
let _e441 = h_4[2u];
let _e446 = (*few_1);
let _e448 = h_4[1u];
let _e450 = h_4[2u];
let _e455 = (mix(0.35f, 1f, fract(((_e439 * 17f) + (_e441 * 5f)))) * step(_e446, fract(((_e448 * 23f) + (_e450 * 3f)))));
let _e456 = (*x_6);
let _e460 = (_e429.xy - vec2<f32>(0.5f, 0.5f));
let _e465 = (((_e456 - _e424) - vec2<f32>(0.5f, 0.5f)) - ((_e460 * 2f) * (0.5f - (1.75f * _e437))));
let _e470 = given.uOwn[2i];
let _e471 = (_e470 < 0f);
phi_5650_ = vec2<f32>(0f, 0f);
phi_5648_ = max(length(_e465), 0.0001f);
phi_5647_ = _e471;
loop {
let _e473 = phi_5650_;
let _e475 = phi_5648_;
let _e477 = phi_5647_;
local_18 = _e475;
local_19 = _e475;
local_20 = _e475;
local_21 = _e473;
local_22 = _e475;
if _e477 {
let _e478 = (_e465 * _e465);
let _e479 = (_e478 * _e478);
v_1 = (_e479 * _e479);
let _e482 = v_1[0u];
let _e484 = v_1[1u];
let _e490 = max(sqrt(sqrt(sqrt(((_e482 + _e484) + 0.000000000000000000000001f)))), 0.0001f);
let _e492 = (_e465 / vec2(_e490));
local_23 = ((((((_e492 * _e492) * _e492) * _e492) * _e492) * _e492) * _e492);
local_24 = mix(_e475, _e490, -(_e470));
continue;
} else {
break;
}
continuing {
let _e651 = local_23;
phi_5650_ = _e651;
let _e654 = local_24;
phi_5648_ = _e654;
phi_5647_ = false;
}
}
let _e503 = local_18;
if (_e503 > (2.2f * _e437)) {
msAt = 3f;
msRim = 0f;
msOut = 1f;
return vec3<f32>(0f, 0f, 0f);
}
let _e506 = local_19;
let _e508 = local_20;
d_2 = (_e465 / vec2<f32>(_e506, _e508));
let _e512 = d_2[0u];
let _e513 = d_2[0u];
let _e516 = d_2[1u];
let _e517 = d_2[1u];
let _e520 = d_2[0u];
let _e522 = d_2[1u];
let _e524 = vec2<f32>(((_e512 * _e513) - (_e516 * _e517)), ((2f * _e520) * _e522));
d2_1 = _e524;
if _e471 {
let _e525 = d_2;
let _e529 = local_21;
d_2 = mix(_e525, _e529, vec2(-(_e470)));
}
hh_1 = _e460;
let _e532 = (*most);
let _e535 = clamp((0.1f + ((0.28f * _e437) / _e532)), 0f, 1f);
let _e540 = d2_1[0u];
let _e541 = d_2[0u];
let _e544 = d2_1[1u];
let _e545 = d_2[1u];
let _e550 = hh_1[1u];
let _e553 = d2_1[0u];
let _e554 = d2_1[0u];
let _e556 = d2_1[1u];
let _e557 = d2_1[1u];
let _e562 = hh_1[0u];
let _e565 = (_e437 * (((1f + (0.1f * dot(_e524, _e460))) + ((0.12f * ((_e540 * _e541) - (_e544 * _e545))) * _e550)) + ((0.1f * ((_e553 * _e554) - (_e556 * _e557))) * _e562)));
let _e567 = local_22;
let _e568 = (_e567 / _e565);
let _e569 = (*cell_1);
let _e570 = (_e569 * _e565);
let _e571 = (0.13f * _e455);
let _e572 = (0.4f * _e455);
msQ = (_e465 / vec2(_e565));
msR = _e570;
msRim = _e571;
msCell = _e424;
msAt = _e568;
msOut = 1f;
if (_e568 > 1.7f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e577 = (1f - _e535);
let _e579 = clamp(((_e568 - _e535) / _e577), 0f, 1f);
let _e582 = min(((1.7f - _e568) * 1.4285715f), 1f);
msOut = step(1f, _e568);
if (_e568 < 1f) {
phi_5653_ = ((((_e572 + _e571) * _e579) * (0.5f + (0.5f * _e579))) - _e572);
} else {
phi_5653_ = (((_e571 * _e582) * _e582) * _e582);
}
let _e595 = phi_5653_;
let _e609 = msOut;
let _e610 = mix(((((_e572 + _e571) * (0.5f + _e579)) / _e577) * smoothstep((_e535 - 0.03f), (_e535 + 0.03f), _e568)), ((((_e455 * -0.39f) * _e582) * _e582) * 1.4285715f), _e609);
let _e611 = (_e470 != 0f);
phi_974_ = _e611;
if !(_e611) {
let _e615 = given.uOwn[3i];
phi_974_ = (_e615 != 0f);
}
let _e618 = phi_974_;
phi_5657_ = _e610;
phi_5656_ = _e595;
if _e618 {
let _e619 = msFlip;
let _e620 = msKeep;
let _e623 = msFlip;
let _e624 = msKeep;
let _e627 = msFlip;
let _e629 = msKeep;
let _e635 = msRim;
msRim = (_e635 * ((max(_e627, 0f) * _e629) * (1f + (0.9f * min(_e470, 0f)))));
phi_5657_ = (_e610 * (_e623 * _e624));
phi_5656_ = (_e595 * (_e619 * _e620));
}
let _e638 = phi_5657_;
let _e640 = phi_5656_;
let _e642 = d_2;
let _e644 = (*turn_2);
let _e645 = ((_e642 * _e638) * _e644);
return vec3<f32>((_e640 * _e570), _e645.x, _e645.y);
}
fn msLand_f(p_7: ptr<function, vec2<f32>>, rd: ptr<function, vec3<f32>>, t: ptr<function, f32>, b_1: ptr<function, bool>) -> vec3<f32> {
var at: vec2<f32>;
var w_1: vec2<f32>;
var param_49: vec2<f32>;
var sw: vec2<f32>;
var x_7: vec2<f32>;
var c2_: vec3<f32>;
var param_50: vec2<f32>;
var param_51: mat2x2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: mat2x2<f32>;
var param_56: f32;
var param_57: f32;
var kq: vec2<f32>;
var kc: vec2<f32>;
var param_58: vec2<f32>;
var c1_: vec3<f32>;
var param_59: vec2<f32>;
var param_60: mat2x2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: mat2x2<f32>;
var param_65: f32;
var param_66: f32;
var g: vec3<f32>;
var c3_: vec3<f32>;
var param_67: vec2<f32>;
var param_68: mat2x2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: mat2x2<f32>;
var param_73: f32;
var param_74: f32;
var c4_: vec3<f32>;
var param_75: vec2<f32>;
var param_76: mat2x2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: mat2x2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var n1_: vec3<f32>;
var param_88: vec2<f32>;
var n2_: vec3<f32>;
var param_89: vec2<f32>;
var n3_: vec3<f32>;
var param_90: vec2<f32>;
var n4_: vec3<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var N: vec3<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var pc: vec4<f32>;
var param_96: vec2<f32>;
var param_97: vec3<f32>;
var param_98: f32;
var R: vec3<f32>;
var param_99: f32;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: i32;
var far4_: vec4<f32>;
var hd: vec2<f32>;
var gh: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var phi_5672_: f32;
var phi_5675_: f32;
var phi_5764_: f32;
var phi_2156_: bool;
var phi_5779_: f32;
var phi_5762_: f32;
var phi_5682_: f32;
var phi_5690_: f32;
var phi_2260_: bool;
var phi_5814_: f32;
var phi_5698_: f32;
var phi_5693_: f32;
var phi_5688_: f32;
var phi_5683_: bool;
var phi_5823_: f32;
var phi_5820_: bool;
var phi_5824_: f32;
var phi_5821_: bool;
var local_25: f32;
var local_26: f32;
var phi_5684_: vec3<f32>;
var phi_5685_: vec3<f32>;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var phi_5708_: vec3<f32>;
var phi_5704_: f32;
var phi_5705_: f32;
var phi_5709_: f32;
var phi_5716_: vec3<f32>;
var phi_5719_: vec3<f32>;
var phi_5748_: vec3<f32>;
var phi_5728_: f32;
var phi_5727_: bool;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: vec3<f32>;
var phi_5788_: vec3<f32>;
var phi_5787_: vec3<f32>;
var phi_5783_: bool;
var local_41: f32;
var local_42: f32;
var local_43: vec3<f32>;
var phi_5789_: vec3<f32>;
var phi_5790_: vec3<f32>;
var local_44: f32;
var local_45: f32;
var local_46: f32;
var local_47: f32;
var local_48: f32;
var local_49: f32;
var local_50: vec3<f32>;
var local_51: f32;
var local_52: vec3<f32>;
let _e489 = given.uRes[1u];
let _e492 = given.uTone;
let _e494 = (*rd);
let _e496 = (*t);
let _e497 = (_e494.xz * _e496);
at = _e497;
let _e498 = msGo;
param_49 = (_e497 + _e498);
let _e500 = msWave_f((&param_49));
w_1 = _e500;
let _e501 = sin(_e500);
sw = _e501;
let _e502 = msGo;
x_7 = ((_e497 + _e502) + (_e501 * 0.3f));
let _e506 = (*rd);
let _e507 = -(_e506);
let _e509 = at[0u];
let _e510 = msBall;
let _e513 = at[1u];
let _e514 = msBall;
let _e517 = normalize(vec3<f32>((_e509 / _e510), 1f, (_e513 / _e514)));
let _e518 = (*t);
let _e520 = dot(_e507, _e517);
let _e522 = ((_e518 * (1f / _e489)) / max(_e520, 0.08f));
let _e523 = (*b_1);
let _e525 = (select(0.02f, 0.22f, _e523) * mix(1.7f, 0.5f, _e492));
let _e526 = msAlt;
let _e527 = (*b_1);
phi_5672_ = _e526;
if !(_e527) {
let _e529 = at[0u];
let _e533 = given.uOwn[7i];
let _e539 = given.uOwn[4i];
phi_5672_ = max((_e526 + (((0.026f * _e529) * (1f - abs(_e533))) * (1f - (0.8f * max(_e539, 0f))))), 0.012f);
}
let _e547 = phi_5672_;
msTan = tan(_e547);
let _e550 = msSun[0u];
let _e551 = cos(_e547);
let _e555 = msSun[1u];
let _e557 = vec3<f32>((_e550 * _e551), sin(_e547), (_e555 * _e551));
let _e558 = x_7;
let _e561 = given.uOwn[0i];
if (_e561 != 0f) {
let _e563 = msMany;
let _e564 = x_7;
x_7 = (_e564 * _e563);
}
let _e566 = x_7;
param_50 = _e566;
param_51 = mat2x2<f32>(vec2<f32>(0.777f, -0.629f), vec2<f32>(0.629f, 0.777f));
param_52 = 1.5f;
param_53 = 0.27f;
param_54 = 0.12f;
let _e567 = msCrater_f((&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
c2_ = _e567;
param_55 = mat2x2<f32>(vec2<f32>(0.777f, -0.629f), vec2<f32>(0.629f, 0.777f));
let _e569 = c2_[0u];
param_56 = _e569;
param_57 = _e525;
let _e570 = msShade_f((&param_55), (&param_56), (&param_57));
let _e571 = msAt;
let _e574 = msAt;
let _e578 = msRim;
let _e581 = msQ;
kq = (_e581 * mat2x2<f32>(vec2<f32>(0.777f, -0.629f), vec2<f32>(0.629f, 0.777f)));
let _e583 = msCell;
kc = _e583;
let _e584 = msAt;
let _e585 = msRim;
if (_e585 > 0f) {
let _e587 = msCell;
param_58 = (_e587 + vec2<f32>(5f, 5f));
let _e589 = hash21_f((&param_58));
phi_5675_ = (0.8f * step(0.2f, _e589));
} else {
phi_5675_ = 0f;
}
let _e593 = phi_5675_;
let _e594 = x_7;
param_59 = _e594;
param_60 = mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f));
param_61 = 4.2f;
param_62 = 0.27f;
param_63 = 0.15f;
let _e595 = msCrater_f((&param_59), (&param_60), (&param_61), (&param_62), (&param_63));
c1_ = _e595;
let _e597 = c1_[0u];
let _e598 = c2_[0u];
param_64 = mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f));
param_65 = (_e597 + _e598);
param_66 = (_e525 * 0.6f);
let _e601 = msShade_f((&param_64), (&param_65), (&param_66));
let _e602 = (_e570 * _e601);
let _e603 = msAt;
let _e606 = msAt;
let _e610 = msRim;
let _e616 = given.uOwn[2i];
let _e617 = (_e616 > 0f);
phi_5764_ = _e593;
if (_e617 && (_e584 < 1.7f)) {
phi_5764_ = (0.8f * _e616);
}
let _e622 = phi_5764_;
let _e623 = msRim;
let _e624 = (_e623 > 0f);
phi_2156_ = _e624;
if !(_e624) {
phi_2156_ = _e617;
}
let _e627 = phi_2156_;
let _e628 = msAt;
phi_5779_ = _e584;
phi_5762_ = _e622;
if (_e627 && (_e628 < 1.7f)) {
let _e631 = msQ;
kq = (_e631 * mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f)));
let _e633 = msAt;
let _e634 = msCell;
kc = _e634;
phi_5779_ = _e633;
phi_5762_ = 1f;
}
let _e636 = phi_5779_;
let _e638 = phi_5762_;
g = (_e595 + _e567);
let _e641 = (1f - smoothstep(0.02f, 0.1f, _e522));
let _e643 = (1f - smoothstep(0.008f, 0.035f, _e522));
phi_5682_ = _e602;
if (_e641 > 0f) {
let _e645 = x_7;
param_67 = _e645;
param_68 = mat2x2<f32>(vec2<f32>(0.36f, 0.933f), vec2<f32>(-0.933f, 0.36f));
param_69 = 0.56f;
param_70 = 0.26f;
param_71 = 0.1f;
let _e646 = msCrater_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
let _e647 = (_e646 * _e641);
c3_ = _e647;
let _e648 = g;
g = (_e648 + _e647);
param_72 = mat2x2<f32>(vec2<f32>(0.36f, 0.933f), vec2<f32>(-0.933f, 0.36f));
let _e652 = c3_[0u];
param_73 = _e652;
param_74 = (_e525 * 2f);
let _e653 = msShade_f((&param_72), (&param_73), (&param_74));
phi_5682_ = (_e602 * mix(1f, _e653, _e641));
}
let _e657 = phi_5682_;
phi_5690_ = _e657;
if (_e643 > 0f) {
let _e659 = x_7;
param_75 = _e659;
param_76 = mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f));
param_77 = 0.21f;
param_78 = 0.25f;
param_79 = 0.1f;
let _e660 = msCrater_f((&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
let _e661 = (_e660 * _e643);
c4_ = _e661;
let _e662 = g;
g = (_e662 + _e661);
param_80 = mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f));
let _e666 = c4_[0u];
param_81 = _e666;
param_82 = (_e525 * 3f);
let _e667 = msShade_f((&param_80), (&param_81), (&param_82));
phi_5690_ = (_e657 * mix(1f, _e667, _e643));
}
let _e671 = phi_5690_;
x_7 = _e558;
let _e672 = (_e616 != 0f);
phi_2260_ = _e672;
if !(_e672) {
let _e676 = given.uOwn[3i];
phi_2260_ = (_e676 != 0f);
}
let _e679 = phi_2260_;
phi_5814_ = 0f;
phi_5698_ = 0f;
phi_5693_ = 0f;
phi_5688_ = _e671;
phi_5683_ = _e679;
loop {
let _e681 = phi_5814_;
let _e683 = phi_5698_;
let _e685 = phi_5693_;
let _e687 = phi_5688_;
let _e689 = phi_5683_;
local_27 = _e687;
local_28 = _e685;
local_29 = _e685;
local_30 = _e685;
local_31 = _e683;
local_32 = _e681;
local_33 = _e685;
local_34 = _e685;
local_35 = _e685;
local_36 = _e685;
local_37 = _e681;
local_38 = _e681;
local_41 = _e685;
local_42 = _e683;
if _e689 {
let _e690 = msHump;
let _e692 = sw[0u];
let _e695 = sw[1u];
let _e697 = c1_[0u];
let _e698 = c2_[0u];
let _e700 = msMany;
let _e705 = given.uOwn[3i];
phi_5823_ = (((_e690 * _e692) * _e695) + ((_e697 + _e698) / _e700));
phi_5820_ = (_e705 > 0f);
loop {
let _e708 = phi_5823_;
let _e710 = phi_5820_;
local_45 = _e708;
local_25 = _e708;
local_26 = _e708;
if _e710 {
let _e711 = x_7;
param_83 = _e711;
let _e712 = msDune_f((&param_83));
let _e714 = (0.012f + (0.5f * _e522));
let _e715 = x_7;
param_84 = (_e715 + vec2<f32>(_e714, 0f));
let _e718 = msDune_f((&param_84));
let _e720 = x_7;
param_85 = (_e720 + vec2<f32>(0f, _e714));
let _e723 = msDune_f((&param_85));
let _e728 = g;
let _e730 = (_e728.yz + (vec2<f32>((_e718 - _e712), (_e723 - _e712)) / vec2(_e714)));
g[1u] = _e730.x;
g[2u] = _e730.y;
local_48 = (_e708 + _e712);
continue;
} else {
break;
}
continuing {
let _e1510 = local_48;
phi_5823_ = _e1510;
phi_5820_ = false;
}
}
let _e738 = max(abs(_e616), max(_e705, 0f));
phi_5824_ = _e687;
phi_5821_ = (_e738 > 0f);
loop {
let _e741 = phi_5824_;
let _e743 = phi_5821_;
local_47 = _e741;
if _e743 {
let _e744 = msGo;
let _e747 = local_25;
param_86 = (_e497 + _e744);
param_87 = (_e747 + 0.004f);
let _e749 = msCast_f((&param_86), (&param_87));
local_49 = (_e741 * mix(1f, _e749, _e738));
continue;
} else {
break;
}
continuing {
let _e1514 = local_49;
phi_5824_ = _e1514;
phi_5821_ = false;
}
}
let _e752 = msLevel;
let _e754 = local_26;
let _e755 = (_e752 - _e754);
local_44 = _e755;
local_46 = smoothstep(0f, (0.012f + (0.3f * _e522)), _e755);
continue;
} else {
break;
}
continuing {
let _e1497 = local_44;
phi_5814_ = _e1497;
let _e1500 = local_45;
phi_5698_ = _e1500;
let _e1503 = local_46;
phi_5693_ = _e1503;
let _e1506 = local_47;
phi_5688_ = _e1506;
phi_5683_ = false;
}
}
let _e759 = x_7;
param_88 = (_e759 * 2.1f);
let _e761 = msNoise_f((&param_88));
n1_ = _e761;
let _e762 = x_7;
param_89 = (_e762 * 7f);
let _e764 = msNoise_f((&param_89));
n2_ = _e764;
if (_e522 < 0.06f) {
let _e766 = x_7;
param_90 = (_e766 * 23f);
let _e768 = msNoise_f((&param_90));
phi_5684_ = _e768;
} else {
phi_5684_ = vec3<f32>(0.5f, 0f, 0f);
}
let _e770 = phi_5684_;
n3_ = _e770;
if (_e522 < 0.02f) {
let _e772 = x_7;
param_91 = (_e772 * 67f);
let _e774 = msNoise_f((&param_91));
phi_5685_ = _e774;
} else {
phi_5685_ = vec3<f32>(0.5f, 0f, 0f);
}
let _e776 = phi_5685_;
n4_ = _e776;
let _e797 = g;
let _e799 = (_e797.yz + ((((_e761.yz * 0.05f) + ((_e764.yz * 0.05f) * (1f - smoothstep(0.05f, 0.2f, _e522)))) + ((_e770.yz * 0.045f) * (1f - smoothstep(0.015f, 0.06f, _e522)))) + ((_e776.yz * 0.06f) * (1f - smoothstep(0.006f, 0.02f, _e522)))));
g[1u] = _e799.x;
g[2u] = _e799.y;
let _e804 = msHump;
let _e806 = w_1[1u];
let _e810 = sw[0u];
let _e813 = w_1[0u];
let _e817 = sw[1u];
let _e821 = g;
let _e823 = (_e821.yz + (vec2<f32>(((0.71f * cos(_e806)) * _e810), ((0.83f * cos(_e813)) * _e817)) * _e804));
g[1u] = _e823.x;
g[2u] = _e823.y;
let _e826 = (*b_1);
let _e828 = smoothstep(0.02f, select(0.16f, 0.06f, _e826), _e520);
let _e831 = local_27;
let _e832 = mix(_e831, 0.75f, (1f - _e828));
let _e834 = local_28;
let _e835 = (_e834 > 0f);
if _e835 {
let _e836 = g;
let _e838 = x_7;
let _e841 = given.uTime;
param_92 = ((_e838 * 9f) + vec2((_e841 * 0.11f)));
let _e845 = msNoise_f((&param_92));
let _e847 = x_7;
param_93 = ((_e847 * 4f) - vec2((_e841 * 0.07f)));
let _e852 = msNoise_f((&param_93));
let _e860 = local_29;
let _e862 = local_30;
let _e864 = mix(_e836.yz, (((_e845.yz + _e852.yz) * 0.02f) * (1f - smoothstep(0.02f, 0.2f, _e522))), vec2<f32>(_e860, _e862));
g[1u] = _e864.x;
g[2u] = _e864.y;
}
let _e867 = g[1u];
let _e869 = g[2u];
let _e874 = normalize((_e517 + (vec3<f32>(-(_e867), 0f, -(_e869)) * _e828)));
let _e880 = normalize((_e874 + (_e507 * max((0.04f - dot(_e874, _e507)), 0f))));
N = _e880;
let _e882 = clamp(dot(_e880, _e557), 0f, 1f);
let _e883 = dot(_e880, _e507);
let _e887 = (_e882 / ((_e882 + max(_e883, 0.06f)) + 0.05f));
let _e888 = x_7;
param_94 = ((_e888 * 0.33f) + vec2<f32>(4f, 4f));
let _e891 = noise_f((&param_94));
let _e896 = n1_[0u];
let _e898 = n2_[0u];
let _e901 = n3_[0u];
let _e906 = ((0.62f + (0.62f * smoothstep(0.25f, 0.7f, _e891))) * (0.9f + (0.25f * ((_e896 * _e898) - (0.4f * _e901)))));
let _e909 = given.uOwn[5i];
phi_5708_ = vec3<f32>(1f, 1f, 1f);
if (_e909 > 0f) {
let _e913 = given.uKind[0i];
let _e917 = given.uKind[1i];
let _e919 = x_7;
param_95 = ((_e919 * 0.45f) + vec2<f32>(9f, 9f));
let _e922 = noise_f((&param_95));
let _e924 = n1_[0u];
let _e928 = local_31;
let _e932 = N[0u];
phi_5708_ = mix(vec3<f32>(1f, 1f, 1f), ((mix((_e913 * _e913), (_e917 * _e917), vec3(smoothstep(0.3f, 0.7f, ((((_e922 * 0.6f) + (0.25f * _e924)) + (0.5f * _e928)) + (0.12f * _e932))))) * 2.1f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e909));
}
let _e943 = phi_5708_;
phi_5704_ = _e906;
if (_e909 < 0f) {
let _e945 = n2_[0u];
phi_5704_ = mix(_e906, (1.35f + (0.25f * _e945)), -(_e909));
}
let _e951 = phi_5704_;
let _e953 = (*p_7)[0u];
let _e956 = (*t);
param_96 = clamp(vec2<f32>(((_e953 * 0.5681818f) + 0.5f), (1f - (_e956 * 0.11111111f))), vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e961 = piece_f((&param_96));
pc = _e961;
param_97 = (_e961.xyz + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e964 = msInk_f((&param_97));
let _e968 = pc[3u];
let _e973 = msLight;
let _e977 = (*b_1);
if _e977 {
phi_5705_ = (1.15f * pow((_e887 + 0.001f), 2.5f));
} else {
phi_5705_ = (1.75f * _e887);
}
let _e983 = phi_5705_;
let _e986 = given.uLevel;
let _e989 = (((((_e973 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.6f, 0.6f, 0.6f) + (_e964 * 0.8f)), vec3((0.22f * clamp(_e968, 0f, 1f))))) * _e832) * _e951) * _e983) * (0.9f + (0.2f * _e986)));
let _e992 = given.uOwn[4i];
let _e993 = max(_e992, 0f);
let _e995 = max(-(_e909), 0f);
let _e997 = (_e993 > 0f);
phi_5716_ = _e989;
if ((_e909 != 0f) || _e997) {
let _e999 = (*b_1);
if _e999 {
phi_5709_ = (0.75f / max((1.15f * pow((_e887 + 0.001f), 1.5f)), 0.2f));
} else {
phi_5709_ = 0.75f;
}
let _e1006 = phi_5709_;
param_98 = 0.35f;
let _e1010 = msAir_f((&param_98));
let _e1015 = (*b_1);
let _e1019 = given.uLow;
let _e1024 = N[1u];
let _e1034 = msLight;
let _e1036 = (*rd);
phi_5716_ = (((_e989 * (_e943 * mix(1f, _e1006, _e993))) + (((((((_e1010 * _e993) * _e943) * 0.17f) + (((vec3<f32>(0.03f, 0.075f, 0.13f) * _e995) * select(1f, 0.6f, _e1015)) * (1f + _e1019))) * (0.45f + (0.55f * _e1024))) * _e951) * mix(1f, (0.75f + (0.5f * _e832)), _e993))) + ((((_e1034 * _e995) * pow(clamp(dot(reflect(_e1036, _e880), _e557), 0f, 1f), 14f)) * _e832) * 0.25f));
}
let _e1046 = phi_5716_;
let _e1047 = (*b_1);
phi_5719_ = _e1046;
if _e1047 {
let _e1048 = (*t);
phi_5719_ = (_e1046 * mix((0.25f + (0.75f * smoothstep(0.6f, 4.5f, _e1048))), 1f, _e993));
}
let _e1055 = phi_5719_;
let _e1056 = (*b_1);
let _e1060 = given.uLow;
let _e1065 = N[1u];
let _e1071 = pc[3u];
phi_5748_ = (_e1055 + ((((select(vec3<f32>(0.004f, 0.0055f, 0.009f), vec3<f32>(0.004f, 0.011f, 0.034f), vec3(_e1056)) * (0.6f + (0.6f * _e1060))) * (0.4f + (0.6f * _e1065))) * _e951) * (vec3<f32>(1f, 1f, 1f) + ((_e964 * 1.3f) * _e1071))));
phi_5728_ = max(((exp(((-50f * (_e571 - 1f)) * (_e574 - 1f))) * _e578) * 7f), ((exp(((-90f * (_e603 - 1f)) * (_e606 - 1f))) * _e610) * 7f));
phi_5727_ = _e835;
loop {
let _e1077 = phi_5748_;
let _e1079 = phi_5728_;
let _e1081 = phi_5727_;
local_39 = _e1079;
local_40 = _e1077;
if _e1081 {
let _e1082 = (*rd);
let _e1083 = reflect(_e1082, _e880);
R = _e1083;
let _e1086 = given.uKind[2i];
let _e1087 = (_e1086 * _e1086);
let _e1088 = msLight;
let _e1091 = R[1u];
let _e1092 = abs(_e1091);
let _e1098 = R[1u];
param_99 = max(_e1098, 0f);
let _e1100 = msAir_f((&param_99));
let _e1110 = local_32;
let _e1111 = max(_e1110, 0f);
let _e1116 = given.uTexture;
let _e1135 = pc[3u];
let _e1142 = msLight;
let _e1144 = clamp(dot(_e1083, _e557), 0f, 1f);
let _e1154 = (*b_1);
let _e1161 = local_33;
let _e1163 = local_34;
let _e1165 = local_35;
let _e1169 = local_36;
let _e1173 = local_37;
let _e1176 = local_38;
let _e1184 = given.uMid;
local_50 = (mix(_e1077, ((((mix((_e1087 * mix((0.035f + (0.175f * _e1116)), (0.55f + (0.35f * _e1116)), _e993)), ((_e1087 + (_e943 * 0.3f)) * mix(0.12f, 0.7f, _e993)), vec3((exp((_e1111 * -16f)) * 0.7f))) * (0.6f + (0.4f * _e832))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.7f, 0.7f, 0.7f) + (_e964 * 0.5f)), vec3((0.5f * _e1135)))) + (mix((vec3<f32>(0.004f, 0.007f, 0.014f) + ((_e1088 * 0.1f) * exp((_e1092 * -9f)))), (_e1100 * 0.9f), vec3(_e993)) * (0.04f + (0.96f * pow((1f - clamp(_e883, 0f, 1f)), 5f))))) + (((_e1142 * ((pow(_e1144, 220f) * 3f) + (0.35f * pow(_e1144, 24f)))) * (0.5f + (0.5f * _e832))) * select(1f, 0.6f, (_e1154 && (_e993 < 1f))))), vec3<f32>(_e1161, _e1163, _e1165)) + (((_e1087 * exp(((-(_e1173) * _e1176) * 1800f))) * mix(0.06f, 0.3f, _e993)) * (0.5f + _e1184)));
local_51 = (_e1079 * (1f - _e1169));
continue;
} else {
break;
}
continuing {
let _e1533 = local_50;
phi_5748_ = _e1533;
let _e1536 = local_51;
phi_5728_ = _e1536;
phi_5727_ = false;
}
}
let _e1188 = (*t);
let _e1190 = given.uCue;
let _e1192 = (_e1188 - (11f * _e1190));
let _e1193 = msLight;
let _e1195 = local_39;
let _e1201 = (*t);
param_100 = clamp(((_e1201 - 1.5f) * 0.11111111f), 0f, 1f);
let _e1205 = band_f((&param_100));
let _e1207 = given.uEnergy;
let _e1208 = (0.5f + _e1207);
let _e1219 = local_40;
let _e1220 = (_e1219 + (((_e1193 * _e1195) * (0.012f + ((0.6f * _e887) * _e832))) * ((_e1205 * _e1208) + ((1.5f * _e1190) * exp(((-(_e1192) * _e1192) * 0.3f))))));
phi_5788_ = _e1220;
if ((_e638 > 0f) && (_e636 < 1.7f)) {
let _e1225 = kc[0u];
let _e1229 = kc[1u];
let _e1232 = (((i32(_e1225) * 2i) + i32(_e1229)) + 500000i);
let _e1239 = (_e1232 - (i32(floor((f32(_e1232) / f32(5i)))) * 5i));
let _e1241 = kq[0u];
let _e1244 = kq[1u];
let _e1249 = clamp(dot(_e880, normalize(vec3<f32>(-(_e1241), 0.3f, -(_e1244)))), 0f, 1f);
let _e1253 = (1f / (1f + ((7f * _e636) * _e636)));
let _e1255 = (1f - smoothstep(0.5f, 1.7f, _e636));
let _e1258 = given.uKind[_e1239];
param_101 = _e1258;
let _e1259 = msInk_f((&param_101));
let _e1260 = (*b_1);
let _e1263 = mix(_e1259, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(select(0.2f, 0.36f, _e1260)));
param_102 = _e1239;
let _e1284 = msLv_f((&param_102));
let _e1287 = (*b_1);
let _e1290 = (*b_1);
let _e1292 = (*b_1);
let _e1294 = (*t);
let _e1298 = n2_[0u];
let _e1302 = n4_[0u];
phi_5788_ = (_e1220 + ((((((((_e1263 * ((((_e1253 * _e1253) * 0.5f) + (((_e1249 * _e1249) * 0.26f) * (1f - smoothstep(0.35f, 1.04f, _e636)))) + ((0.1f * _e1255) * _e1255))) + (((vec3<f32>(0.2f, 0.2f, 0.2f) + _e1263) * 0.25f) * exp(((-(_e636) * _e636) * 22f)))) * _e1284) * _e638) * select(1.4f, 2.3f, _e1287)) * smoothstep(select(1.2f, 0.7f, _e1290), select(2.8f, 1.8f, _e1292), _e1294)) * _e1208) * ((0.7f + (0.4f * _e1298)) + (0.2f * _e1302))));
}
let _e1308 = phi_5788_;
let _e1311 = given.uOwn[3i];
let _e1316 = max(max(_e1311, 0f), max(_e616, (0.5f * max(_e993, _e995))));
phi_5787_ = _e1308;
phi_5783_ = (_e1316 > 0f);
loop {
let _e1319 = phi_5787_;
let _e1321 = phi_5783_;
local_43 = _e1319;
if _e1321 {
let _e1323 = x_7[1u];
let _e1326 = x_7[0u];
let _e1334 = given.uDrone;
let _e1336 = given.uPad;
let _e1338 = given.uTexture;
let _e1340 = given.uPhrase;
far4_ = (clamp(sin((vec4(((_e1323 * 0.8f) + (_e1326 * 0.45f))) + vec4<f32>(0f, 1.57f, 3.14f, 4.71f))), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f)) * vec4<f32>(_e1334, _e1336, _e1338, _e1340));
let _e1345 = given.uKind[0i];
let _e1347 = far4_[0u];
let _e1351 = given.uKind[1i];
let _e1353 = far4_[1u];
let _e1358 = given.uKind[2i];
let _e1360 = far4_[2u];
let _e1365 = given.uKind[3i];
let _e1367 = far4_[3u];
let _e1369 = ((((_e1345 * _e1347) + (_e1351 * _e1353)) + (_e1358 * _e1360)) + (_e1365 * _e1367));
let _e1371 = local_41;
let _e1372 = (1f - _e1371);
let _e1377 = local_42;
let _e1386 = (*b_1);
let _e1394 = pc[3u];
local_52 = ((_e1319 + ((((((_e1369 * (_e1316 * _e1372)) * _e1369) * (0.05f + (0.55f * smoothstep(0.06f, 0.4f, _e1377)))) * mix(0.7f, 1f, _e832)) * (0.4f + _e1207)) * select(1f, 0.5f, (_e1386 && (_e993 < 1f))))) * (1f + (((_e1316 * 0.3f) * _e1372) * _e1394)));
continue;
} else {
break;
}
continuing {
let _e1550 = local_52;
phi_5787_ = _e1550;
phi_5783_ = false;
}
}
let _e1398 = msHitAt;
let _e1399 = (_e497 - _e1398);
hd = _e1399;
let _e1400 = msEmber;
let _e1402 = given.uHits;
let _e1405 = dot(_e1399, _e1399);
let _e1411 = hd[0u];
let _e1414 = hd[1u];
let _e1425 = local_43;
let _e1426 = (_e1425 + (((((_e1400 * _e1402) * 2.6f) * exp((_e1405 * -3.4f))) * (0.15f + (0.85f * clamp(dot(_e880, normalize(vec3<f32>(-(_e1411), 0.35f, -(_e1414)))), 0f, 1f)))) * _e951));
let _e1428 = given.uKeys;
phi_5789_ = _e1426;
if ((_e1428 > 0.01f) && (_e522 < 0.04f)) {
let _e1432 = x_7;
let _e1434 = floor((_e1432 * 11f));
param_103 = _e1434;
let _e1435 = hash22_f((&param_103));
gh = _e1435;
let _e1436 = x_7;
let _e1442 = length(((((_e1436 * 11f) - _e1434) - vec2<f32>(0.2f, 0.2f)) - (_e1435 * 0.6f)));
let _e1443 = msLight;
let _e1445 = gh[0u];
let _e1451 = gh[1u];
phi_5789_ = (_e1426 + (((((mix(vec3<f32>(1f, 0.6f, 0.25f), _e1443, vec3(_e1445)) * 1.6f) * _e1428) * step(0.6f, _e1451)) * exp(((-(_e1442) * _e1442) * 110f))) * (1f - smoothstep(0.012f, 0.04f, _e522))));
}
let _e1464 = phi_5789_;
phi_5790_ = _e1464;
if _e997 {
param_104 = 0f;
let _e1465 = msAir_f((&param_104));
let _e1466 = (*t);
let _e1471 = given.uSpace;
let _e1475 = given.uHigh;
phi_5790_ = mix(_e1464, _e1465, vec3((_e993 * (1f - exp(((-(max((_e1466 - 1.5f), 0f)) * mix(0.03f, 0.09f, _e1471)) * (0.8f + (0.5f * _e1475))))))));
}
let _e1485 = phi_5790_;
return _e1485;
}
fn msClear_f(rd_1: ptr<function, vec3<f32>>, t_1: ptr<function, f32>, a_1: ptr<function, f32>) -> f32 {
var param_105: vec2<f32>;
let _e410 = msEye;
let _e412 = (*rd_1)[1u];
let _e413 = (*t_1);
let _e416 = (*a_1);
let _e417 = (*t_1);
let _e419 = (*t_1);
let _e422 = (*rd_1);
let _e424 = (*t_1);
let _e426 = msGo;
param_105 = ((_e422.xz * _e424) + _e426);
let _e428 = msGround_f((&param_105));
return (((_e410 + (_e412 * _e413)) + ((_e416 * _e417) * _e419)) - _e428);
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_106: vec3<f32>;
var param_107: f32;
var rd_2: vec3<f32>;
var crestIn: vec2<f32>;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: f32;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: f32;
var m: vec2<f32>;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: f32;
var param_117: vec3<f32>;
var param_118: f32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: bool;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: bool;
var param_127: vec2<f32>;
var param_128: vec3<f32>;
var param_129: f32;
var param_130: bool;
var f_1: vec3<f32>;
var q_3: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec3<f32>;
var phi_5877_: f32;
var phi_5878_: f32;
var phi_5886_: f32;
var phi_5898_: f32;
var phi_5899_: vec2<f32>;
var phi_4644_: bool;
var phi_5917_: f32;
var phi_5913_: f32;
var phi_5911_: f32;
var phi_5910_: f32;
var phi_5909_: f32;
var phi_5908_: i32;
var phi_5965_: f32;
var phi_5923_: f32;
var phi_5973_: f32;
var phi_5918_: f32;
var phi_5922_: f32;
var phi_5967_: f32;
var phi_5963_: f32;
var phi_5961_: f32;
var phi_5948_: f32;
var phi_5926_: i32;
var phi_5968_: f32;
var phi_5988_: f32;
var phi_5986_: f32;
var phi_5984_: f32;
var phi_5981_: f32;
var local_53: f32;
var phi_5949_: f32;
var phi_5938_: f32;
var phi_5947_: f32;
var phi_5936_: f32;
var local_54: f32;
var phi_5933_: f32;
var phi_5931_: i32;
var phi_5932_: f32;
var phi_5953_: f32;
var phi_5945_: f32;
var phi_5934_: f32;
var phi_5954_: vec3<f32>;
var phi_5956_: vec3<f32>;
var phi_4982_: bool;
var phi_5958_: vec3<f32>;
var phi_5957_: vec3<f32>;
var local_55: f32;
var local_56: f32;
var local_57: f32;
var local_58: f32;
var local_59: f32;
var local_60: f32;
var local_61: f32;
var local_62: f32;
var local_63: f32;
var local_64: f32;
var local_65: f32;
var local_66: f32;
var local_67: f32;
var local_68: f32;
var local_69: f32;
var local_70: f32;
var local_71: f32;
var local_72: f32;
let _e440 = given.uVar;
let _e441 = (_e440 > 0.5f);
let _e444 = given.uRes[1u];
let _e446 = select(1.05f, 1.15f, _e441);
msHump = select(0.12f, 0.16f, _e441);
msBall = select(38f, 60f, _e441);
let _e449 = msHump;
msEye = select(1.9f, 0.85f, _e441);
if _e441 {
phi_5877_ = 0.3f;
} else {
let _e453 = given.uLoop;
phi_5877_ = (0.132f + (0.02f * cos((6.2831855f * _e453))));
}
let _e459 = phi_5877_;
msAlt = _e459;
let _e462 = given.uLoop;
let _e465 = (0.1f * sin((6.2831855f * _e462)));
let _e466 = (select(0.3f, 2.7f, _e441) + _e465);
msSun = vec2<f32>(cos(_e466), sin(_e466));
let _e470 = msAlt;
msTan = tan(_e470);
msLight = select(vec3<f32>(1f, 0.93f, 0.83f), vec3<f32>(0.25f, 0.48f, 1f), vec3(_e441));
let _e476 = given.uKind[4i];
param_106 = _e476;
let _e477 = msInk_f((&param_106));
msEmber = mix(vec3<f32>(1f, 0.93f, 0.85f), _e477, vec3<f32>(0.45f, 0.45f, 0.45f));
let _e480 = given.uTime;
let _e485 = given.uTravel;
msGo = vec2<f32>((0.5f * sin((_e480 * 0.013f))), (_e485 * 0.035f));
let _e488 = select(-0.52f, -0.12f, _e441);
let _e491 = given.uOwn[0i];
if (_e491 != 0f) {
msMany = exp2((1.15f * _e491));
}
let _e497 = given.uOwn[2i];
let _e498 = max(_e497, 0f);
msFlip = (1f - (2.2f * _e498));
let _e503 = given.uOwn[3i];
let _e504 = max(_e503, 0f);
msKeep = (1f - _e504);
if (_e503 < 0f) {
let _e507 = (-2f * _e503);
if (_e507 < 1f) {
phi_5878_ = mix(-0.9f, -0.09f, _e507);
} else {
phi_5878_ = mix(-0.09f, 0.028f, (_e507 - 1f));
}
let _e513 = phi_5878_;
msLevel = _e513;
let _e516 = msHump;
msHump = (_e516 * (1f + (0.75f * _e503)));
}
let _e519 = msMany;
let _e522 = (0.45f * _e504);
let _e531 = (((((0.85f * _e498) / max(_e519, 0.6f)) + _e522) + (0.2f * max(-(_e491), 0f))) + (0.1f * max(-(_e497), 0f)));
let _e532 = ((_e449 + 0.2f) + _e531);
let _e534 = msEye;
msEye = (_e534 + (0.8f * _e531));
let _e538 = given.uOwn[1i];
phi_5886_ = _e488;
if (_e538 > 0f) {
let _e542 = msEye;
msEye = (_e542 + (select(3.4f, 2.6f, _e441) * _e538));
phi_5886_ = (_e488 - (select(0.5f, 0.62f, _e441) * _e538));
}
let _e548 = phi_5886_;
phi_5898_ = _e548;
if (_e538 < 0f) {
let _e552 = msEye;
msEye = (_e552 + (select(0.95f, 0.22f, _e441) * _e538));
phi_5898_ = (_e548 - (select(0.42f, 0.12f, _e441) * _e538));
}
let _e558 = phi_5898_;
let _e561 = given.uOwn[4i];
if (_e561 > 0f) {
let _e563 = msLight;
msLight = mix(_e563, ((_e476 * 0.45f) + vec3<f32>(0.65f, 0.65f, 0.65f)), vec3(_e561));
}
let _e570 = given.uOwn[7i];
if (_e570 > 0f) {
let _e572 = msAlt;
msAlt = mix(_e572, 0.85f, _e570);
}
if (_e570 < 0f) {
let _e576 = -(_e570);
let _e577 = mix(_e466, (1.5f + _e465), _e576);
msSun = vec2<f32>(cos(_e577), sin(_e577));
let _e581 = msAlt;
msAlt = mix(_e581, 0.2f, _e576);
}
if (_e570 != 0f) {
let _e584 = msAlt;
msTan = tan(_e584);
}
param_107 = _e558;
let _e586 = rot_f((&param_107));
let _e587 = (*p_8);
let _e591 = normalize(vec3<f32>(_e587.x, _e587.y, _e446));
rd_2 = _e591;
let _e593 = (_e586 * _e591.yz);
rd_2[1u] = _e593.x;
rd_2[2u] = _e593.y;
if _e441 {
phi_5899_ = vec2<f32>((0.9f + (0.5f * sin((_e480 * 0.11f)))), 3.6f);
} else {
phi_5899_ = vec2<f32>((-0.2f + (1.1f * sin((_e480 * 0.09f)))), 4.2f);
}
let _e609 = phi_5899_;
msHitAt = _e609;
let _e612 = rd_2;
let _e613 = _e612.xz;
let _e615 = msBall;
let _e617 = (dot(_e613, _e613) / (2f * _e615));
let _e618 = rd_2[1u];
let _e619 = rd_2[1u];
let _e622 = msEye;
let _e625 = ((_e618 * _e619) - ((4f * _e617) * (_e622 - _e532)));
let _e626 = rd_2[1u];
let _e630 = (max(-(_e626), 0f) / (2f * _e617));
let _e631 = rd_2[1u];
let _e632 = msEye;
let _e634 = msBall;
let _e639 = (_e631 + (sqrt(((2f * _e632) / _e634)) * length(_e613)));
crestIn = vec2<f32>(0f, 0f);
let _e640 = (_e625 > 0f);
phi_4644_ = _e640;
if _e640 {
let _e641 = rd_2[1u];
phi_4644_ = (_e641 < 0f);
}
let _e644 = phi_4644_;
if _e644 {
let _e645 = msEye;
let _e648 = rd_2[1u];
let _e652 = ((2f * (_e645 - _e532)) / (-(_e648) + sqrt(_e625)));
phi_5917_ = _e652;
phi_5913_ = _e652;
phi_5911_ = 1000f;
phi_5910_ = 1000f;
phi_5909_ = _e652;
phi_5908_ = 0i;
phi_5965_ = 1f;
phi_5923_ = 0f;
loop {
let _e656 = phi_5917_;
let _e658 = phi_5913_;
let _e660 = phi_5911_;
let _e662 = phi_5910_;
let _e664 = phi_5909_;
let _e666 = phi_5908_;
let _e668 = phi_5965_;
let _e670 = phi_5923_;
local_61 = _e668;
local_63 = _e656;
local_65 = _e664;
local_53 = _e664;
local_67 = _e664;
local_54 = _e660;
local_69 = _e660;
local_71 = _e660;
phi_5922_ = _e670;
if (_e666 < 30i) {
let _e672 = rd_2;
param_108 = _e672;
param_109 = _e664;
param_110 = _e617;
let _e673 = msClear_f((&param_108), (&param_109), (&param_110));
local_58 = _e673;
local_59 = _e673;
if ((_e673 < 0f) || (_e664 > (_e630 * select(1.02f, 1.45f, _e441)))) {
phi_5922_ = _e673;
break;
}
let _e677 = (_e673 / _e664);
local_56 = _e677;
phi_5973_ = _e660;
if ((_e677 > _e662) && (_e662 < _e660)) {
crestIn = vec2<f32>(_e658, _e664);
phi_5973_ = _e662;
}
let _e683 = phi_5973_;
let _e685 = msPit;
local_55 = _e683;
if (_e685 < 0f) {
phi_5918_ = 0.65f;
} else {
phi_5918_ = select(0.3f, 0.24f, _e441);
}
let _e689 = phi_5918_;
let _e691 = rd_2[1u];
local_57 = (_e664 + max(((_e673 * 0.85f) / (((_e689 + (_e522 + (0.75f * _e498))) - _e691) - ((1.4f * _e617) * _e664))), (0.008f * _e664)));
continue;
} else {
break;
}
continuing {
phi_5917_ = _e664;
phi_5913_ = _e656;
let _e911 = local_55;
phi_5911_ = _e911;
let _e914 = local_56;
phi_5910_ = _e914;
let _e917 = local_57;
phi_5909_ = _e917;
phi_5908_ = (_e666 + 1i);
let _e921 = local_58;
phi_5965_ = _e921;
let _e924 = local_59;
phi_5923_ = _e924;
}
}
let _e702 = phi_5922_;
if (_e702 < 0f) {
phi_5967_ = _e702;
let _e933 = local_61;
phi_5963_ = _e933;
let _e938 = local_63;
phi_5961_ = _e938;
let _e943 = local_65;
phi_5948_ = _e943;
phi_5926_ = 0i;
loop {
let _e705 = phi_5967_;
let _e707 = phi_5963_;
let _e709 = phi_5961_;
let _e711 = phi_5948_;
let _e713 = phi_5926_;
local_68 = _e711;
if (_e713 < 4i) {
if (_e713 < 3i) {
phi_5968_ = 0.5f;
} else {
phi_5968_ = (_e707 / max((_e707 - _e705), 0.000001f));
}
let _e720 = phi_5968_;
let _e721 = mix(_e709, _e711, _e720);
let _e722 = rd_2;
param_111 = _e722;
param_112 = _e721;
param_113 = _e617;
let _e723 = msClear_f((&param_111), (&param_112), (&param_113));
if (_e723 < 0f) {
phi_5988_ = _e723;
phi_5986_ = _e707;
phi_5984_ = _e709;
phi_5981_ = _e721;
} else {
phi_5988_ = _e705;
phi_5986_ = _e723;
phi_5984_ = _e721;
phi_5981_ = _e711;
}
let _e726 = phi_5988_;
let _e728 = phi_5986_;
let _e730 = phi_5984_;
let _e732 = phi_5981_;
local_60 = _e726;
local_62 = _e728;
local_64 = _e730;
local_66 = _e732;
continue;
} else {
break;
}
continuing {
let _e930 = local_60;
phi_5967_ = _e930;
let _e935 = local_62;
phi_5963_ = _e935;
let _e940 = local_64;
phi_5961_ = _e940;
let _e945 = local_66;
phi_5948_ = _e945;
phi_5926_ = (_e713 + 1i);
}
}
let _e959 = local_68;
phi_5947_ = _e959;
phi_5936_ = 1f;
} else {
let _e955 = local_67;
phi_5949_ = _e955;
phi_5938_ = 0f;
if (_e639 < -0.004f) {
let _e736 = local_53;
phi_5949_ = min(_e736, _e630);
phi_5938_ = 1f;
}
let _e739 = phi_5949_;
let _e741 = phi_5938_;
phi_5947_ = _e739;
phi_5936_ = _e741;
}
let _e743 = phi_5947_;
let _e745 = phi_5936_;
let _e748 = local_54;
let _e970 = local_71;
phi_5932_ = _e970;
if (_e748 < (4f / _e444)) {
let _e964 = local_69;
phi_5933_ = _e964;
phi_5931_ = 0i;
loop {
let _e751 = phi_5933_;
let _e753 = phi_5931_;
local_72 = _e751;
if (_e753 < 4i) {
let _e755 = crestIn;
m = mix(_e755.xx, _e755.yy, vec2<f32>(0.38f, 0.62f));
let _e759 = rd_2;
param_114 = _e759;
let _e761 = m[0u];
param_115 = _e761;
param_116 = _e617;
let _e762 = msClear_f((&param_114), (&param_115), (&param_116));
let _e763 = m[0u];
let _e764 = (_e762 / _e763);
let _e765 = rd_2;
param_117 = _e765;
let _e767 = m[1u];
param_118 = _e767;
param_119 = _e617;
let _e768 = msClear_f((&param_117), (&param_118), (&param_119));
let _e769 = m[1u];
let _e770 = (_e768 / _e769);
if (_e764 < _e770) {
let _e772 = m[1u];
crestIn[1u] = _e772;
} else {
let _e774 = m[0u];
crestIn[0u] = _e774;
}
local_70 = min(_e751, min(_e764, _e770));
continue;
} else {
break;
}
continuing {
let _e966 = local_70;
phi_5933_ = _e966;
phi_5931_ = (_e753 + 1i);
}
}
let _e972 = local_72;
phi_5932_ = _e972;
}
let _e780 = phi_5932_;
phi_5953_ = (1f - smoothstep(0f, (1.2f / _e444), _e780));
phi_5945_ = _e743;
phi_5934_ = _e745;
} else {
phi_5953_ = 0f;
phi_5945_ = 0f;
phi_5934_ = 0f;
}
let _e785 = phi_5953_;
let _e787 = phi_5945_;
let _e789 = phi_5934_;
if (_e789 > 0f) {
let _e791 = (*p_8);
param_120 = _e791;
let _e792 = rd_2;
param_121 = _e792;
param_122 = _e787;
param_123 = _e441;
let _e793 = msLand_f((&param_120), (&param_121), (&param_122), (&param_123));
phi_5954_ = _e793;
} else {
let _e795 = rd_2[0u];
let _e796 = rd_2[2u];
let _e800 = (*p_8);
param_124 = _e800;
param_125 = vec2<f32>(atan2(_e795, max(_e796, 0.001f)), _e639);
param_126 = _e441;
let _e801 = msSky_f((&param_124), (&param_125), (&param_126));
phi_5954_ = _e801;
}
let _e803 = phi_5954_;
phi_5956_ = _e803;
if (_e785 > 0.01f) {
let _e806 = crestIn[0u];
let _e809 = (*p_8);
param_127 = _e809;
let _e810 = rd_2;
param_128 = _e810;
param_129 = (_e806 * select(0.99f, 0.975f, _e441));
param_130 = _e441;
let _e811 = msLand_f((&param_127), (&param_128), (&param_129), (&param_130));
phi_5956_ = mix(_e803, _e811, vec3(_e785));
}
let _e815 = phi_5956_;
let _e817 = given.uHits;
phi_5957_ = _e815;
if (_e817 > 0.01f) {
let _e820 = msHitAt[0u];
let _e821 = msEye;
let _e823 = msHitAt;
let _e824 = msHitAt;
let _e826 = msBall;
let _e831 = msHitAt[1u];
let _e832 = vec3<f32>(_e820, (-(_e821) - (dot(_e823, _e824) / (2f * _e826))), _e831);
f_1 = _e832;
let _e834 = (_e832.yz * _e586);
f_1[1u] = _e834.x;
f_1[2u] = _e834.y;
let _e839 = (*p_8);
let _e840 = f_1;
let _e842 = f_1[2u];
let _e846 = (_e839 - ((_e840.xy / vec2(_e842)) * _e446));
q_3 = _e846;
let _e847 = length(_e846);
let _e848 = (1f - _e817);
let _e850 = (0.07f + (0.13f * _e848));
let _e851 = (_e847 < 0.25f);
phi_4982_ = _e851;
if _e851 {
let _e853 = q_3[1u];
phi_4982_ = (_e853 > -0.02f);
}
let _e856 = phi_4982_;
phi_5958_ = _e815;
if _e856 {
let _e858 = q_3[0u];
let _e860 = q_3[1u];
let _e862 = atan2(_e858, max(_e860, 0.0001f));
let _e863 = abs(_e862);
param_131 = vec2<f32>((_e862 * 13f), ((_e847 * 34f) - (2f * _e848)));
let _e883 = noise_f((&param_131));
let _e887 = q_3[1u];
let _e891 = msEmber;
phi_5958_ = (_e815 + (((_e891 * ((exp((((0.5f - _e863) * (_e863 - 0.5f)) * 26f)) + (0.4f * exp(((-(_e862) * _e862) * 5f)))) * (((1f - smoothstep((_e850 * 0.25f), _e850, _e847)) * (0.4f + (1.1f * _e883))) * smoothstep(-0.012f, 0.012f, _e887)))) * _e817) * 1.1f));
}
let _e897 = phi_5958_;
phi_5957_ = _e897;
}
let _e899 = phi_5957_;
param_132 = _e899;
let _e900 = screenOf_f((&param_132));
return _e900;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_133: f32;
var phi_5990_: f32;
let _e410 = given.uStand[0u];
param_133 = _e410;
let _e411 = rot_f((&param_133));
let _e412 = (*p_9);
(*p_9) = (_e411 * _e412);
let _e416 = given.uBend[0u];
if (_e416 > 1.5f) {
let _e418 = (6.2831855f / _e416);
let _e419 = (*p_9);
let _e420 = length(_e419);
if (_e420 > 0.00001f) {
let _e423 = (*p_9)[1u];
let _e425 = (*p_9)[0u];
phi_5990_ = atan2(_e423, _e425);
} else {
phi_5990_ = 0f;
}
let _e428 = phi_5990_;
let _e435 = abs(((_e428 - (floor((_e428 / _e418)) * _e418)) - (3.1415927f / _e416)));
(*p_9) = (vec2<f32>(cos(_e435), sin(_e435)) * _e420);
}
let _e442 = given.uBend[1u];
let _e444 = (*p_9);
let _e445 = (*p_9);
let _e450 = (*p_9);
(*p_9) = (_e450 * max(0.2f, (1f + ((0.55f * _e442) * dot(_e444, _e445)))));
let _e454 = given.uBend[2u];
let _e457 = (*p_9)[1u];
let _e460 = given.uTime;
let _e464 = (*p_9)[1u];
let _e472 = (*p_9)[0u];
let _e477 = (*p_9)[0u];
let _e486 = (*p_9);
(*p_9) = (_e486 + (vec2<f32>((sin(((_e457 * 9f) + (_e460 * 0.53f))) + (0.6f * sin(((_e464 * 21f) - (_e460 * 0.71f))))), (sin(((_e472 * 8f) - (_e460 * 0.47f))) + (0.6f * sin(((_e477 * 19f) + (_e460 * 0.67f)))))) * (0.02f * _e454)));
let _e488 = (*p_9);
let _e491 = given.uStand[3u];
let _e495 = given.uStand;
return ((_e488 / vec2(_e491)) + _e495.yz);
}
fn main_1() {
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec3<f32>;
var param_137: vec2<f32>;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec2<f32>;
var phi_5638_: vec2<f32>;
var phi_5639_: vec3<f32>;
msMany = 1f;
msFlip = 1f;
msKeep = 1f;
msLevel = -9f;
let _e415 = gl_FragCoord_1[0u];
let _e418 = given.uRes[1u];
let _e420 = gl_FragCoord_1[1u];
let _e422 = gl_FragCoord_1;
let _e427 = vec4<f32>(_e415, (_e418 - _e420), _e422.z, _e422.w).xy;
let _e429 = given.uRes;
let _e433 = ((_e427 - (_e429 * 0.5f)) / vec2(_e418));
let _e435 = given.uSize;
let _e438 = (_e433 / vec2((0.5f + _e435)));
let _e440 = given.uWorld;
let _e441 = (_e440 > 0.5f);
phi_5638_ = _e438;
if _e441 {
param_134 = _e438;
let _e442 = worldStand_f((&param_134));
phi_5638_ = _e442;
}
let _e444 = phi_5638_;
param_135 = _e444;
let _e445 = render_f((&param_135));
let _e446 = max(_e445, vec3<f32>(0f, 0f, 0f));
phi_5639_ = _e446;
if _e441 {
param_136 = _e446;
param_137 = _e433;
let _e447 = worldColour_f((&param_136), (&param_137));
phi_5639_ = _e447;
}
let _e449 = phi_5639_;
param_138 = _e449;
let _e451 = given.uHue;
param_139 = _e451;
let _e452 = hueShift_f((&param_138), (&param_139));
param_140 = _e452;
let _e453 = grade_f((&param_140));
let _e455 = given.uTime;
param_141 = (_e427 + vec2((fract(_e455) * 91.7f)));
let _e460 = hash21_f((&param_141));
let _e465 = clamp((_e453 + vec3(((_e460 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e465.x, _e465.y, _e465.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
