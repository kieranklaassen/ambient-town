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
var<private> ssMr: f32;
var<private> ssMoon: vec2<f32>;
var<private> ssGain: f32;
var<private> ssOff: vec2<f32>;
var<private> ssZ: f32;
var<private> ssPx: f32;
var<private> ssLone: f32;
var<private> ssRip: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e380 = (*p);
(*p) = fract((_e380 * vec2<f32>(105.354f, 406.228f)));
let _e383 = (*p);
let _e384 = (*p);
let _e387 = (*p);
(*p) = (_e387 + vec2(dot(_e383, (_e384 + vec2<f32>(47.04f, 47.04f)))));
let _e391 = (*p)[0u];
let _e393 = (*p)[1u];
return fract((_e391 * _e393));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e380 = (*c);
let _e388 = (*c)[2u];
let _e392 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e380.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e392)) * _e388);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e382 = (*c_1);
let _e387 = (*c_1);
let _e393 = (*c_1)[2u];
let _e395 = (*c_1)[1u];
let _e398 = mix(vec4<f32>(_e382.z, _e382.y, -1f, 0.6666667f), vec4<f32>(_e387.y, _e387.z, 0f, -0.33333334f), vec4(step(_e393, _e395)));
q = _e398;
let _e401 = (*c_1)[0u];
let _e406 = (*c_1)[0u];
let _e411 = q[0u];
let _e412 = (*c_1)[0u];
r = mix(vec4<f32>(_e398.x, _e398.y, _e398.w, _e401), vec4<f32>(_e406, _e398.y, _e398.z, _e398.x), vec4(step(_e411, _e412)));
let _e417 = r[0u];
let _e419 = r[3u];
let _e421 = r[1u];
let _e423 = (_e417 - min(_e419, _e421));
let _e425 = r[2u];
let _e426 = r[3u];
let _e427 = r[1u];
let _e434 = r[0u];
let _e437 = r[0u];
return vec3<f32>(abs((_e425 + ((_e426 - _e427) / ((6f * _e423) + 0.000001f)))), (_e423 / (_e434 + 0.000001f)), _e437);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4287_: bool;
let _e384 = given.uCalm;
let _e385 = (_e384 <= 0f);
phi_4287_ = _e385;
if _e385 {
let _e387 = given.uPull;
phi_4287_ = (_e387 <= 0f);
}
let _e390 = phi_4287_;
if _e390 {
let _e391 = (*c_2);
return _e391;
}
let _e392 = (*c_2);
param = _e392;
let _e393 = gradeToHsv_f((&param));
h = _e393;
let _e395 = given.uArcMid;
let _e397 = given.uArcWide;
let _e399 = h[0u];
let _e407 = h[1u];
let _e410 = h[2u];
param_1 = vec3<f32>(fract((_e395 + (_e397 * sin((6.2831855f * (_e399 - 0.32f)))))), (_e407 * 0.9f), _e410);
let _e412 = gradeToRgb_f((&param_1));
let _e413 = (*c_2);
let _e415 = given.uPull;
(*c_2) = mix(_e413, _e412, vec3(_e415));
let _e418 = (*c_2);
let _e420 = (*c_2);
(*c_2) = mix(_e420, vec3(dot(_e418, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e384));
let _e424 = min(_e384, 0.5f);
let _e425 = (*c_2);
return ((_e425 * (1f - (0.2f * _e424))) + vec3((0.024f * _e424)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e381 = (*turn);
let _e382 = (_e381 * 6.2831855f);
let _e383 = cos(_e382);
let _e384 = (*c_3);
let _e386 = (*c_3);
let _e391 = (*c_3);
return (((_e384 * _e383) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e386) * sin(_e382))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e391)) * (1f - _e383)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e380 = (*c_4);
return dot(_e380, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4677_: f32;
var phi_4678_: vec3<f32>;
var phi_4679_: f32;
let _e384 = (*c_5);
let _e388 = given.uTouch[0u];
(*c_5) = (min(_e384, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e388)));
let _e392 = (*c_5);
let _e395 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e392, vec3((1f + (select(1.1f, 0.7f, (_e395 < 0f)) * _e395)))), vec3<f32>(0f, 0f, 0f));
let _e403 = (*c_5);
param_2 = _e403;
let _e404 = worldLight_f((&param_2));
let _e407 = given.uTouch[3u];
phi_4677_ = _e404;
if (_e407 > 0f) {
let _e409 = (*c_5);
(*c_5) = max((_e409 + vec3((_e407 * (1f - (2f * min(_e404, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e417 = (*c_5);
param_3 = _e417;
let _e418 = worldLight_f((&param_3));
phi_4677_ = _e418;
}
let _e420 = phi_4677_;
let _e422 = given.uToned;
if (_e422 > 0f) {
let _e424 = clamp(_e420, 0f, 1f);
if (_e424 < 0.5f) {
let _e428 = given.uTones[0i];
let _e431 = given.uTones[1i];
phi_4678_ = mix(_e428, _e431, vec3(smoothstep(0f, 0.5f, _e424)));
} else {
let _e437 = given.uTones[1i];
let _e440 = given.uTones[2i];
phi_4678_ = mix(_e437, _e440, vec3(smoothstep(0.5f, 1f, _e424)));
}
let _e445 = phi_4678_;
let _e446 = (*c_5);
(*c_5) = mix(_e446, _e445, vec3(_e422));
}
let _e449 = (*c_5);
param_4 = _e449;
let _e450 = worldLight_f((&param_4));
let _e452 = (*c_5);
let _e455 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e450), _e452, vec3((1f + (select(1.2f, 1f, (_e455 < 0f)) * _e455)))), vec3<f32>(0f, 0f, 0f));
let _e465 = given.uMist[3u];
if (_e465 > 0f) {
let _e468 = (*p_1)[1u];
let _e470 = clamp((0.5f + _e468), 0f, 1f);
let _e472 = given.uMistFrom;
if (_e472 < 0f) {
phi_4679_ = mix(1f, (1f - _e470), -(_e472));
} else {
phi_4679_ = mix(1f, _e470, _e472);
}
let _e479 = phi_4679_;
let _e480 = (*c_5);
let _e482 = given.uMist;
(*c_5) = mix(_e480, _e482.xyz, vec3(clamp((_e465 * mix(1f, (1.4f * _e479), abs(_e472))), 0f, 1f)));
}
let _e491 = (*c_5);
let _e493 = given.uEdge;
let _e494 = (*p_1);
return (_e491 * (1f - (_e493 * smoothstep(0.3f, 1.05f, length((_e494 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ssPegged_f(x: ptr<function, f32>) -> f32 {
var phi_2891_: bool;
let _e380 = (*x);
let _e382 = (*x);
let _e384 = ((_e380 < -0.15f) || (_e382 > 0.64f));
phi_2891_ = _e384;
if !(_e384) {
let _e386 = (*x);
phi_2891_ = (abs((_e386 - 0.23f)) < 0.33f);
}
let _e391 = phi_2891_;
return select(0f, 1f, _e391);
}
fn ssPeg0_f(seed: ptr<function, f32>) -> f32 {
var phi_4627_: f32;
let _e380 = (*seed);
if (_e380 < 2f) {
phi_4627_ = -0.19f;
} else {
let _e382 = (*seed);
phi_4627_ = select(0.68f, -0.07f, (_e382 < 5f));
}
let _e386 = phi_4627_;
return _e386;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e385 = (*p_2);
let _e386 = floor(_e385);
let _e387 = (*p_2);
let _e388 = fract(_e387);
f = ((_e388 * _e388) * (vec2<f32>(3f, 3f) - (_e388 * 2f)));
param_5 = _e386;
let _e393 = hash21_f((&param_5));
param_6 = (_e386 + vec2<f32>(1f, 0f));
let _e395 = hash21_f((&param_6));
let _e397 = f[0u];
param_7 = (_e386 + vec2<f32>(0f, 1f));
let _e400 = hash21_f((&param_7));
param_8 = (_e386 + vec2<f32>(1f, 1f));
let _e402 = hash21_f((&param_8));
let _e403 = f[0u];
let _e406 = f[1u];
return mix(mix(_e393, _e395, _e397), mix(_e400, _e402, _e403), _e406);
}
fn ssS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e382 = (*x_1);
let _e383 = (*a);
let _e385 = (*b);
let _e386 = (*a);
(*x_1) = clamp(((_e382 - _e383) / (_e385 - _e386)), 0f, 1f);
let _e390 = (*x_1);
let _e391 = (*x_1);
let _e393 = (*x_1);
return ((_e390 * _e391) * (3f - (2f * _e393)));
}
fn ssFold_f(x_2: ptr<function, vec2<f32>>, seed_1: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var phi_4628_: f32;
var phi_4634_: f32;
var phi_4632_: f32;
var phi_4629_: f32;
var phi_4630_: f32;
let _e391 = (*x_2)[1u];
let _e393 = max((0.36f - _e391), 0f);
let _e399 = (*x_2)[0u];
let _e400 = (*x_2)[1u];
let _e402 = (*seed_1);
let _e406 = (_e399 + (0.03f * sin(((_e400 * 4f) + _e402))));
let _e408 = given.uLow;
let _e410 = (0.5f + (0.8f * _e408));
let _e411 = (*x_2)[0u];
let _e412 = (*seed_1);
param_9 = _e412;
let _e413 = ssPeg0_f((&param_9));
let _e416 = fract(((_e411 - _e413) * 5f));
let _e419 = (min(_e416, (1f - _e416)) * 0.2f);
if (_e393 > 0.5f) {
phi_4628_ = 0f;
} else {
param_10 = 0.1f;
param_11 = 0.05f;
param_12 = _e419;
let _e428 = ssS_f((&param_10), (&param_11), (&param_12));
param_13 = 0.5f;
param_14 = 0.4f;
param_15 = _e393;
let _e430 = ssS_f((&param_13), (&param_14), (&param_15));
phi_4628_ = (((cos(((_e419 / (_e393 + 0.06f)) * 10f)) * exp((_e393 * -8f))) * _e428) * _e430);
}
let _e433 = phi_4628_;
let _e436 = (*seed_1);
let _e441 = (0.5f * _e410);
let _e443 = given.uTime;
let _e444 = (_e443 * 0.31f);
let _e445 = (*x_2)[1u];
let _e450 = (((_e406 * 23f) + (1.6f * sin(((_e406 * 4.3f) + _e436)))) + (_e441 * sin((_e444 + (_e445 * 2f)))));
let _e455 = sin((_e450 + (0.6f * sin((_e450 + 0.5f)))));
let _e457 = (_e406 * 9f);
let _e458 = (*seed_1);
let _e463 = (*x_2)[1u];
let _e466 = sin((((_e406 * 51f) + (2f * sin((_e457 - _e458)))) + (_e463 * 3f)));
let _e468 = (*x_2)[1u];
let _e473 = (*seed_1);
let _e475 = sin(((((_e406 * 5.1f) - (_e468 * 1.3f)) - (_e443 * 0.43f)) + _e473));
let _e478 = given.uOwn[3i];
phi_4634_ = _e466;
phi_4632_ = _e475;
phi_4629_ = _e455;
if (_e478 > 0f) {
let _e481 = (*x_2)[1u];
let _e489 = asin((0.97f * sin(((_e406 * 92f) + (_e441 * sin((_e444 + (_e481 * 2f))))))));
phi_4634_ = (_e466 * (1f - _e478));
phi_4632_ = (_e475 * (1f - (0.6f * _e478)));
phi_4629_ = mix(_e455, (_e489 * 0.8214286f), _e478);
}
let _e499 = phi_4634_;
let _e501 = phi_4632_;
let _e503 = phi_4629_;
phi_4630_ = _e503;
if (_e478 < 0f) {
let _e505 = (*x_2)[1u];
param_16 = vec2<f32>(_e457, ((_e505 * 34f) + (0.1f * _e443)));
let _e510 = noise_f((&param_16));
let _e513 = (*x_2)[1u];
param_17 = vec2<f32>(((_e406 * 21f) + 5f), (_e513 * 80f));
let _e516 = noise_f((&param_17));
phi_4630_ = mix(_e503, ((0.45f * _e503) + (0.5f * ((_e510 + (0.6f * _e516)) - 0.8f))), -(_e478));
}
let _e526 = phi_4630_;
return ((0.014f * _e433) + ((1f - exp((_e393 * -5f))) * ((((0.024f * _e526) * (0.65f + (0.35f * _e501))) + ((0.004f * _e499) * (0.5f + (0.5f * _e526)))) + (((0.03f * _e410) * _e501) * _e393))));
}
fn ssCloth_f(p_3: ptr<function, vec2<f32>>, x0_: ptr<function, f32>, x1_: ptr<function, f32>, y0_: ptr<function, f32>, seed_2: ptr<function, f32>) -> vec2<f32> {
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
let _e391 = (*p_3)[1u];
let _e392 = (0.36f - _e391);
let _e395 = given.uRes[1u];
let _e396 = (1f / _e395);
let _e398 = given.uLow;
let _e400 = (0.5f + (0.8f * _e398));
let _e401 = (0.02f * _e392);
let _e404 = given.uTime;
let _e405 = (_e404 * 0.43f);
let _e406 = (*p_3)[1u];
let _e409 = (*seed_2);
let _e412 = ((_e401 * _e400) * sin(((_e405 + (_e406 * 5f)) + _e409)));
let _e414 = (*p_3)[0u];
let _e415 = (*x0_);
let _e420 = (*x1_);
let _e423 = (*p_3)[0u];
let _e426 = (*p_3)[1u];
let _e427 = (*y0_);
let _e429 = (*p_3)[0u];
let _e431 = (*p_3)[0u];
let _e433 = (*seed_2);
let _e442 = (*p_3)[0u];
let _e445 = (*seed_2);
let _e449 = (((_e426 - _e427) - (0.008f * sin(((_e429 * 21f) + (1.6f * sin(((_e431 * 4.3f) + _e433))))))) - ((0.01f * _e400) * sin((((_e442 * 5.1f) - _e405) + _e445))));
let _e452 = (-1f / _e395);
param_18 = _e452;
param_19 = _e396;
param_20 = min(min((((_e414 - _e415) - _e412) - (0.015f * _e392)), (((_e420 + (_e412 * 0.8f)) - _e423) - _e401)), _e449);
let _e453 = ssS_f((&param_18), (&param_19), (&param_20));
param_21 = _e452;
param_22 = _e396;
param_23 = _e392;
let _e454 = ssS_f((&param_21), (&param_22), (&param_23));
return vec2<f32>((_e453 * _e454), _e449);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e380 = (*light);
(*light) = max(_e380, vec3<f32>(0f, 0f, 0f));
let _e382 = (*light);
let _e383 = (*light);
let _e387 = (*light);
(*light) = ((_e382 * (vec3<f32>(1f, 1f, 1f) + (_e383 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e387));
let _e390 = (*light);
return pow(_e390, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e380 = (*n);
return fract((sin((_e380 * 127.1f)) * 43758.547f));
}
fn ssTrunks_f(p_4: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var phi_4636_: vec3<f32>;
var phi_4635_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e398 = given.uOwn[5i];
let _e400 = (*p_4)[1u];
let _e404 = (1f - ((_e398 * (_e400 + 0.5f)) * 1.3888888f));
let _e407 = given.uKind[0i];
let _e411 = given.uOwn[4i];
let _e413 = vec3(abs(_e411));
let _e417 = given.uKind[3i];
let _e420 = given.uKind[1i];
let _e421 = mix(_e417, _e420, vec3<f32>(0.3f, 0.3f, 0.3f));
let _e426 = given.uOwn[2i];
let _e427 = max(_e426, 0f);
let _e435 = (*p_4)[0u];
let _e437 = (*p_4)[1u];
let _e440 = given.uTime;
param_24 = vec2<f32>((_e435 * 3f), ((_e437 * 4f) + (0.02f * _e440)));
let _e444 = noise_f((&param_24));
let _e448 = (mix(vec3<f32>(0.9f, 0.82f, 0.64f), (_e421 * _e421), _e413) * ((mix(0.62f, 0.05f, _e427) * (1f + (0.6f * max(-(_e426), 0f)))) * (0.8f + (0.4f * _e444))));
let _e450 = ((0.72f / _e398) - 0.5f);
phi_4636_ = _e448;
phi_4635_ = 0i;
loop {
let _e452 = phi_4636_;
let _e454 = phi_4635_;
local = _e452;
if (_e454 < 3i) {
let _e456 = f32(_e454);
let _e458 = (9f - (2.6f * _e456));
let _e459 = (*p_4)[0u];
let _e463 = (*p_4)[1u];
let _e469 = (((_e459 * _e458) + (_e456 * 3.7f)) + (0.12f * sin(((_e463 * 2f) + (_e456 * 5f)))));
let _e470 = floor(_e469);
param_25 = (_e470 + (_e456 * 17f));
let _e473 = hash11_f((&param_25));
let _e484 = (*p_4)[1u];
let _e486 = max((_e484 - _e450), 0f);
param_26 = 0.02f;
param_27 = -0.02f;
param_28 = (((abs((((_e469 - _e470) - 0.5f) - (0.4f * (_e473 - 0.5f)))) - ((0.09f + (0.11f * fract((_e473 * 37f)))) * (1f + (0.25f * exp((_e486 * -12f)))))) / _e458) * 8f);
let _e496 = ssS_f((&param_26), (&param_27), (&param_28));
let _e501 = (*p_4)[1u];
let _e506 = (*p_4)[0u];
param_29 = vec2<f32>((_e506 * 40f), _e456);
let _e509 = noise_f((&param_29));
param_30 = -0.006f;
param_31 = 0.006f;
param_32 = (((_e501 - _e450) + ((0.05f * _e456) * _e398)) - (0.012f * (_e509 - 0.3f)));
let _e513 = ssS_f((&param_30), (&param_31), (&param_32));
let _e514 = ((_e496 * step(0.25f, fract((_e473 * 7.3f)))) * _e513);
let _e525 = mix(_e452, mix((_e448 * 0.75f), ((mix(vec3<f32>(0.42f, 0.4f, 0.33f), (_e407 * _e407), _e413) * 0.1f) * (1f - (0.85f * _e427))), vec3(((_e456 + 1f) * 0.33333334f))), vec3(_e514));
let _e526 = (*col);
let _e527 = (*p_4)[1u];
(*col) = mix(_e526, _e525, vec3(((_e514 * step(_e527, _e450)) * step(0.5f, _e456))));
local_1 = _e525;
continue;
} else {
break;
}
continuing {
let _e547 = local_1;
phi_4636_ = _e547;
phi_4635_ = (_e454 + 1i);
}
}
param_33 = 0.34f;
param_34 = 0.02f;
param_35 = _e404;
let _e535 = ssS_f((&param_33), (&param_34), (&param_35));
let _e537 = (*col);
param_36 = 0.02f;
param_37 = 0f;
param_38 = _e404;
let _e539 = ssS_f((&param_36), (&param_37), (&param_38));
let _e543 = local;
return mix(_e537, _e543, vec3(max(((_e535 * _e398) * 0.9f), _e539)));
}
fn ssOn_f(albedo: ptr<function, vec3<f32>>, suns: ptr<function, vec3<f32>>, shade: ptr<function, f32>) -> vec3<f32> {
var all_: vec3<f32>;
var phi_4618_: vec3<f32>;
var phi_2268_: bool;
var phi_4620_: vec3<f32>;
var phi_4626_: vec3<f32>;
var phi_4623_: vec3<f32>;
var phi_4624_: vec3<f32>;
let _e383 = (*suns);
let _e384 = ssGain;
let _e385 = (_e383 * _e384);
all_ = _e385;
let _e386 = (*suns);
let _e388 = ssGain;
(*suns) = ((vec3<f32>(1f, 1f, 1f) - exp(((_e386 * -0.9f) * _e388))) * 2.5f);
let _e395 = given.uOwn[4i];
let _e396 = (_e395 != 0f);
if _e396 {
let _e398 = all_[0u];
let _e400 = all_[1u];
let _e402 = all_[2u];
let _e405 = (max(_e398, max(_e400, _e402)) + 0.0001f);
let _e406 = (*suns);
(*suns) = mix(_e406, (((_e385 / vec3(_e405)) * 2.2f) * (1f - exp((-0.8f * _e405)))), vec3((0.85f * abs(_e395))));
}
let _e420 = given.uKind[3i];
let _e423 = given.uPhrase;
let _e427 = (mix(vec3<f32>(1f, 1f, 1f), (_e420 * 1.2f), vec3((0.25f * _e423))) * 3.6f);
phi_4618_ = _e427;
if _e396 {
phi_4618_ = mix(_e427, ((_e420 * _e420) * 2.4f), vec3(abs(_e395)));
}
let _e434 = phi_4618_;
let _e435 = (*suns);
let _e436 = ssLone;
(*suns) = mix(_e435, _e434, vec3((_e436 * (0.2f + (0.8f * _e423)))));
let _e444 = given.uOwn[2i];
let _e445 = (_e444 != 0f);
phi_2268_ = _e445;
if !(_e445) {
phi_2268_ = _e396;
}
let _e448 = phi_2268_;
if _e448 {
let _e450 = max(_e444, 0f);
let _e453 = mix(vec3<f32>(1f, 0.8f, 0.52f), vec3<f32>(1f, 0.93f, 0.84f), vec3(max(abs(_e395), _e450)));
let _e454 = (_e395 < 0f);
if _e454 {
let _e455 = (*suns);
let _e456 = (*suns);
let _e461 = (*suns);
(*suns) = mix(_e455, (vec3((1.75f * exp((-1.9f * dot(_e456, vec3<f32>(0.35f, 0.4f, 0.25f)))))) + (_e461 * 0.16f)), vec3(-(_e395)));
}
phi_4620_ = vec3<f32>(0.27f, 0.262f, 0.318f);
if (_e444 > 0f) {
phi_4620_ = (vec3<f32>(0.27f, 0.262f, 0.318f) * (1f - (0.9f * _e444)));
}
let _e473 = phi_4620_;
phi_4626_ = _e453;
phi_4623_ = _e473;
if (_e444 < 0f) {
phi_4626_ = (_e453 * (1f + (0.3f * _e444)));
phi_4623_ = mix(_e473, vec3<f32>(0.86f, 0.89f, 0.97f), vec3(-(_e444)));
}
let _e482 = phi_4626_;
let _e484 = phi_4623_;
phi_4624_ = _e484;
if _e454 {
let _e487 = given.uKind[1i];
phi_4624_ = mix(_e484, ((_e487 * _e487) * 0.75f), vec3((-0.8f * _e395)));
}
let _e494 = phi_4624_;
let _e495 = (*albedo);
let _e497 = (*shade);
let _e499 = (*albedo);
let _e503 = (*suns);
let _e507 = given.uMic;
return (((_e495 * _e494) * _e497) + (((mix(_e499, vec3<f32>(0.8f, 0.8f, 0.8f), vec3((0.8f * _e450))) * _e503) * _e482) * (1f + (0.2f * _e507))));
}
let _e512 = (*albedo);
let _e513 = (*shade);
let _e515 = (*suns);
let _e518 = given.uMic;
return (_e512 * ((vec3<f32>(0.27f, 0.262f, 0.318f) * _e513) + ((_e515 * vec3<f32>(1f, 0.8f, 0.52f)) * (1f + (0.2f * _e518)))));
}
fn ssSun_f(d: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, s: ptr<function, f32>) -> vec3<f32> {
var param_39: f32;
var param_40: f32;
var param_41: f32;
var b_1: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var phi_4459_: f32;
var phi_4458_: f32;
var phi_4461_: f32;
let _e398 = (*d);
let _e399 = length(_e398);
let _e400 = (*d);
let _e401 = ssMoon;
let _e402 = (*r_1);
let _e406 = ssMr;
let _e407 = (*r_1);
let _e409 = (*s);
let _e411 = ssMr;
let _e412 = (*r_1);
let _e414 = (*s);
param_39 = ((_e406 * _e407) - _e409);
param_40 = ((_e411 * _e412) + _e414);
param_41 = length((_e400 - (_e401 * _e402)));
let _e416 = ssS_f((&param_39), (&param_40), (&param_41));
let _e419 = given.uOwn[1i];
phi_4459_ = _e416;
phi_4458_ = _e399;
if (_e419 < 0f) {
let _e421 = (*d);
let _e423 = (*d)[1u];
b_1 = (abs((_e421 + vec2<f32>((0.22f * _e423), 0f))) * vec2<f32>(1.2f, 0.92f));
let _e430 = b_1[0u];
let _e432 = b_1[1u];
let _e434 = -(_e419);
let _e436 = (*r_1);
let _e438 = (*r_1);
let _e440 = (*s);
let _e443 = (*r_1);
param_42 = (0.03f * _e436);
param_43 = (((0.03f * _e438) + (0.8f * _e440)) + (0.07f * _e443));
let _e446 = b_1[0u];
param_44 = _e446;
let _e447 = ssS_f((&param_42), (&param_43), (&param_44));
let _e448 = (*r_1);
let _e450 = (*r_1);
let _e452 = (*s);
let _e455 = (*r_1);
param_45 = (0.03f * _e448);
param_46 = (((0.03f * _e450) + (0.8f * _e452)) + (0.07f * _e455));
let _e458 = b_1[1u];
param_47 = _e458;
let _e459 = ssS_f((&param_45), (&param_46), (&param_47));
phi_4459_ = mix(_e416, (_e447 * _e459), _e434);
phi_4458_ = mix(_e399, max(_e430, _e432), _e434);
}
let _e463 = phi_4459_;
let _e465 = phi_4458_;
let _e466 = (*r_1);
let _e467 = (*s);
let _e469 = (*r_1);
let _e470 = (*s);
param_48 = (_e466 + _e467);
param_49 = (_e469 - _e470);
param_50 = _e465;
let _e472 = ssS_f((&param_48), (&param_49), (&param_50));
let _e473 = (_e472 * _e463);
let _e476 = given.uOwn[7i];
phi_4461_ = _e473;
if (_e476 > 0f) {
let _e479 = (*r_1);
let _e481 = (*r_1);
let _e483 = (*s);
param_51 = (_e479 * 0.94f);
param_52 = ((_e481 * 0.76f) - _e483);
param_53 = _e465;
let _e485 = ssS_f((&param_51), (&param_52), (&param_53));
phi_4461_ = (_e473 * (1f - ((_e476 * 0.93f) * _e485)));
}
let _e490 = phi_4461_;
let _e491 = (*r_1);
let _e493 = clamp((_e465 / _e491), 0f, 1f);
return (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.92f, 0.72f, 0.5f), vec3(((_e493 * _e493) * _e493))) * _e490);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_339_: bool;
var phi_346_: bool;
var phi_353_: bool;
let _e381 = (*uv)[0u];
let _e382 = (_e381 < 0f);
phi_339_ = _e382;
if !(_e382) {
let _e384 = (*uv)[0u];
phi_339_ = (_e384 > 1f);
}
let _e387 = phi_339_;
phi_346_ = _e387;
if !(_e387) {
let _e390 = (*uv)[1u];
phi_346_ = (_e390 < 0f);
}
let _e393 = phi_346_;
phi_353_ = _e393;
if !(_e393) {
let _e396 = (*uv)[1u];
phi_353_ = (_e396 > 1f);
}
let _e399 = phi_353_;
if _e399 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e400 = (*uv);
let _e401 = textureSample(uMapT, uMapS, _e400);
return _e401;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e380 = (*a_1);
let _e381 = cos(_e380);
let _e382 = (*a_1);
let _e383 = sin(_e382);
return mat2x2<f32>(vec2<f32>(_e381, -(_e383)), vec2<f32>(_e383, _e381));
}
fn ssPlace_f(c_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_54: f32;
var param_55: f32;
var phi_679_: bool;
let _e384 = given.uOwn[3i];
if (_e384 < 0f) {
let _e389 = (*c_6)[1u];
(*c_6)[1u] = (_e389 / (1f + (0.5f * _e384)));
}
let _e392 = given.uVar;
let _e393 = (_e392 < 0.5f);
phi_679_ = _e393;
if _e393 {
let _e396 = given.uOwn[5i];
phi_679_ = (_e396 < 0f);
}
let _e399 = phi_679_;
if _e399 {
let _e401 = (*c_6)[0u];
let _e404 = (*c_6)[1u];
let _e407 = (*c_6)[1u];
let _e409 = (*c_6)[0u];
(*c_6) = vec2<f32>(((0.9131f * _e401) + (0.4078f * _e404)), ((0.9131f * _e407) - (0.4078f * _e409)));
let _e415 = given.uOwn[5i];
let _e422 = (*c_6);
(*c_6) = (_e422 * vec2<f32>((1f - (2.4f * _e415)), (1f / (1f - (0.25f * _e415)))));
let _e424 = (*c_6)[0u];
let _e426 = (*c_6)[1u];
let _e429 = (*c_6)[1u];
let _e431 = (*c_6)[0u];
(*c_6) = vec2<f32>(((0.9131f * _e424) - (0.4078f * _e426)), ((0.9131f * _e429) + (0.4078f * _e431)));
}
param_54 = 0.5f;
let _e435 = rot_f((&param_54));
let _e436 = (*c_6);
(*c_6) = (_e435 * _e436);
let _e439 = (*c_6)[0u];
(*c_6)[0u] = (_e439 * 1.2195122f);
param_55 = -0.5f;
let _e441 = rot_f((&param_55));
let _e442 = (*c_6);
(*c_6) = (_e441 * _e442);
if (_e392 > 0.5f) {
let _e445 = (*c_6);
let _e446 = ssOff;
let _e448 = ssZ;
(*c_6) = ((_e445 - _e446) / vec2(_e448));
} else {
let _e453 = given.uOwn[5i];
if (_e453 > 0f) {
let _e457 = (*c_6)[1u];
let _e462 = (1f / (1f + ((_e453 * 1.3888888f) * max((_e457 + 0.5f), 0f))));
let _e463 = (*c_6)[0u];
let _e465 = (*c_6)[1u];
(*c_6) = vec2<f32>((_e463 * _e462), (((_e465 + 0.5f) * _e462) - 0.5f));
}
}
let _e470 = (*c_6)[0u];
let _e474 = (*c_6)[1u];
return clamp(vec2<f32>(((_e470 * 0.56179774f) + 0.5f), (0.5f - _e474)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e380 = (*x_3);
let _e382 = (clamp(_e380, 0f, 1f) * 15f);
let _e384 = i32(floor(_e382));
let _e387 = given.uBands[_e384];
let _e392 = given.uBands[min((_e384 + 1i), 15i)];
return mix(_e387, _e392, fract(_e382));
}
fn ssSuns_f(q_1: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, pm: ptr<function, vec4<f32>>, blur: ptr<function, f32>) -> vec3<f32> {
var param_56: vec2<f32>;
var c_7: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var hc: vec2<f32>;
var pc: vec4<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: f32;
var phi_4465_: mat2x2<f32>;
var phi_4464_: f32;
var phi_4463_: vec3<f32>;
var phi_4462_: i32;
var phi_4466_: f32;
var phi_4467_: f32;
var phi_4468_: f32;
var phi_4472_: vec3<f32>;
var phi_4473_: vec3<f32>;
var phi_4486_: f32;
var phi_4488_: f32;
var phi_4490_: f32;
var phi_4492_: f32;
var phi_4498_: f32;
var phi_4548_: vec3<f32>;
var phi_4496_: i32;
var phi_4514_: f32;
var phi_4516_: f32;
var phi_4517_: f32;
var phi_4540_: f32;
var phi_4518_: vec3<f32>;
var phi_4519_: vec3<f32>;
var phi_4538_: vec3<f32>;
var phi_4605_: vec3<f32>;
var phi_4570_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: mat2x2<f32>;
var local_4: f32;
var local_5: vec3<f32>;
let _e401 = given.uRes[1u];
let _e403 = ssPx;
let _e404 = ((1.2f / _e401) * _e403);
let _e406 = given.uTone;
let _e407 = mix(1.5f, 0.6f, _e406);
let _e409 = given.uLow;
let _e413 = given.uSpace;
let _e415 = ((0.35f + (0.9f * _e409)) + (0.4f * _e413));
let _e418 = given.uOwn[6i];
let _e419 = -(_e418);
let _e423 = given.uHits;
let _e427 = given.uCue;
let _e430 = (_e423 * (1f - (0.9f * _e427)));
let _e433 = given.uOwn[0i];
let _e437 = ssZ;
let _e440 = given.uLevel;
let _e443 = (*pm)[3u];
let _e446 = (*q_1);
let _e449 = given.uTime;
let _e457 = (*pm);
let _e460 = (*pm)[0u];
let _e462 = (*pm)[1u];
let _e464 = (*pm)[2u];
let _e470 = (*pm)[3u];
let _e475 = max(_e418, 0f);
let _e478 = given.uOwn[4i];
let _e479 = abs(_e478);
let _e482 = given.uOwn[1i];
let _e484 = max(-(_e482), 0f);
let _e496 = given.uOwn[7i];
let _e499 = ssZ;
phi_4465_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_4464_ = ((0.62f * exp2(-(_e433))) * _e437);
phi_4463_ = vec3<f32>(0f, 0f, 0f);
phi_4462_ = 0i;
loop {
let _e504 = phi_4465_;
let _e506 = phi_4464_;
let _e508 = phi_4463_;
let _e510 = phi_4462_;
local_2 = _e508;
let _e511 = (*blur);
if (_e510 < select(6i, 3i, (_e511 > 0f))) {
let _e515 = f32(_e510);
let _e516 = (_e506 * 0.655f);
let _e517 = (mat2x2<f32>(vec2<f32>(0.737f, 0.676f), vec2<f32>(-0.676f, 0.737f)) * _e504);
local_3 = _e517;
local_4 = _e516;
if (_e510 == 0i) {
let _e520 = given.uDrone;
phi_4468_ = _e520;
} else {
if (_e510 == 1i) {
let _e523 = given.uPad;
phi_4467_ = _e523;
} else {
if (_e510 < 4i) {
phi_4466_ = clamp(((0.5f * _e440) + _e443), 0f, 1f);
} else {
let _e526 = given.uTexture;
phi_4466_ = _e526;
}
let _e528 = phi_4466_;
phi_4467_ = _e528;
}
let _e530 = phi_4467_;
phi_4468_ = _e530;
}
let _e532 = phi_4468_;
if (_e510 < 2i) {
let _e536 = given.uKind[_e510];
phi_4473_ = _e536;
} else {
if (_e510 < 4i) {
phi_4472_ = mix(vec3<f32>(0.8f, 0.8f, 0.8f), (_e457.xyz / vec3((max(_e460, max(_e462, _e464)) + 0.02f))), vec3(clamp((4f * _e470), 0f, 1f)));
} else {
let _e540 = given.uKind[2i];
phi_4472_ = _e540;
}
let _e542 = phi_4472_;
phi_4473_ = _e542;
}
let _e544 = phi_4473_;
let _e546 = given.uEnergy;
let _e548 = (_e532 * (0.4f + _e546));
let _e555 = (*at)[0u];
let _e563 = (*at)[1u];
let _e579 = (((_e517 * ((_e446 + (vec2<f32>(sin((_e449 * 0.29f)), cos((_e449 * 0.37f))) * (_e415 * 0.006f))) + ((vec2<f32>(sin((((_e449 * 0.47f) + (_e515 * 1.1f)) + (_e555 * 1.3f))), (0.6f * sin((((_e449 * 0.61f) + (_e515 * 2f)) + (_e563 * 1.7f))))) * ((_e415 * _e516) * 0.1f)) + ((vec2<f32>(-0.012f, 0.034f) * ((max(-(_e496), 0f) * _e499) * _e449)) * (1.25f - (0.1f * _e515)))))) / vec2(_e516)) + (vec2<f32>(7.31f, 3.77f) * _e515));
let _e582 = (_e510 > 3i);
if _e582 {
phi_4486_ = (0.4f + (0.24f * _e532));
} else {
phi_4486_ = (0.66f + (0.4f * _e532));
}
let _e588 = phi_4486_;
let _e589 = (_e510 > 4i);
if _e589 {
let _e591 = given.uKeys;
phi_4488_ = (0.35f * _e591);
} else {
phi_4488_ = 0f;
}
let _e594 = phi_4488_;
let _e596 = (0.75f * _e427);
if (_e510 == 2i) {
phi_4490_ = 1f;
} else {
phi_4490_ = (1f - _e475);
}
let _e602 = phi_4490_;
if (_e510 < 3i) {
phi_4492_ = 1f;
} else {
phi_4492_ = (1f - _e484);
}
let _e606 = phi_4492_;
let _e607 = (_e602 * _e606);
if (_e607 <= 0f) {
phi_4570_ = _e508;
continue;
}
let _e610 = ((((_e588 + _e594) + _e596) + 0.07f) + (2f * _e475));
let _e611 = (_e418 < 0f);
phi_4498_ = _e610;
if _e611 {
phi_4498_ = (_e610 - (0.7f * _e418));
}
let _e615 = phi_4498_;
phi_4548_ = _e508;
phi_4496_ = 0i;
loop {
let _e617 = phi_4548_;
let _e619 = phi_4496_;
local_5 = _e617;
if (_e619 < 4i) {
let _e627 = (floor((_e579 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e619 & 1i)), f32((_e619 >> u32(1i)))));
param_56 = (_e627 + vec2((_e515 * 19.7f)));
let _e631 = hash21_f((&param_56));
let _e633 = fract((_e631 * 311.7f));
if (_e633 >= _e615) {
phi_4605_ = _e617;
continue;
}
let _e636 = fract((_e631 * 57.31f));
let _e638 = fract((_e631 * 131.7f));
let _e640 = fract((_e631 * 717.3f));
let _e648 = (((_e579 - _e627) - vec2<f32>(0.5f, 0.5f)) - (((vec2<f32>(_e631, _e636) - vec2<f32>(0.5f, 0.5f)) * 0.7f) * (1f - _e475)));
let _e649 = dot(_e648, _e648);
if (_e649 > 0.4225f) {
phi_4605_ = _e617;
continue;
}
let _e659 = mix((mix(0.17f, 0.45f, (_e638 * _e638)) * mix(0.88f, 1.08f, _e413)), ((0.3f + (0.05f * _e532)) + (0.05f * _e638)), _e475);
let _e669 = (*blur);
let _e674 = min((((((_e659 * mix(0.05f, 0.3f, _e640)) * (1.6f - (0.2f * _e515))) * _e407) * (0.7f + (0.6f * _e413))) + ((_e404 + _e669) / _e516)), (0.65f - _e659));
let _e678 = (_e659 * (1f - (0.3f * _e484)));
let _e681 = ((_e659 + _e674) * (1f + (0.15f * _e484)));
if (_e649 > (_e681 * _e681)) {
phi_4605_ = _e617;
continue;
}
let _e684 = (_e648 * _e517);
let _e685 = (*q_1);
let _e687 = (_e685 - (_e684 * _e516));
c_7 = _e687;
let _e689 = c_7[0u];
let _e692 = c_7[1u];
let _e699 = c_7[0u];
let _e701 = c_7[1u];
let _e705 = c_7[1u];
let _e713 = clamp(((0.42f + (0.5f * sin((((_e689 * 2.3f) + (_e692 * 3.7f)) + 1f)))) + (0.34f * sin(((((_e699 * 5.3f) - (_e701 * 4.1f)) + 0.6f) + (1.6f * sin((_e705 * 3f))))))), 0f, 1f);
if _e582 {
phi_4514_ = (0.04f + (0.2f * _e713));
} else {
phi_4514_ = (0.08f + (0.32f * _e713));
}
let _e721 = phi_4514_;
if _e589 {
let _e725 = given.uKeys;
phi_4516_ = (0.35f * _e725);
} else {
phi_4516_ = 0f;
}
let _e728 = phi_4516_;
let _e733 = ((((((_e713 * select(0.66f, 0.4f, _e582)) + (_e721 * _e532)) + _e728) + _e596) - 0.03f) + (_e475 * 1.2f));
phi_4517_ = _e733;
if _e611 {
let _e734 = ssOff;
let _e736 = ssZ;
let _e739 = (((_e687 - _e734) / vec2(_e736)) - vec2<f32>((0.17f + (0.1f * sin((_e449 * 0.037f)))), ((0.03f * sin((_e449 * 0.051f))) - 0.03f)));
let _e740 = dot(_e739, _e739);
phi_4517_ = (_e733 + (_e419 * ((1.3f * exp((_e740 * -7.5f))) - 0.62f)));
}
let _e749 = phi_4517_;
param_57 = -0.1f;
param_58 = 0.12f;
param_59 = (_e749 - _e633);
let _e751 = ssS_f((&param_57), (&param_58), (&param_59));
if (_e751 <= 0f) {
phi_4605_ = _e617;
continue;
}
param_60 = (((_e515 + 0.95f) - (2f * _e678)) * 0.18181819f);
let _e757 = band_f((&param_60));
phi_4540_ = _e751;
if (_e430 > 0.004f) {
let _e759 = ssOff;
let _e761 = ssZ;
hc = ((_e687 - _e759) / vec2(_e761));
let _e765 = hc[0u];
let _e768 = hc[1u];
let _e771 = (((_e765 * 0.9f) + (_e768 * 0.35f)) - mix((-0.6f + clamp(_e419, 0f, 0.55f)), 1f, (1f - _e423)));
phi_4540_ = (_e751 * (1f - ((0.95f * _e430) * exp(((_e771 * -4.5454545f) * (_e771 * 4.5454545f))))));
}
let _e781 = phi_4540_;
let _e801 = mix(vec3<f32>(1f, 1f, 1f), (_e544 * 1.3f), vec3(((0.75f * clamp(_e548, 0f, 1f)) * step(0.35f, _e640))));
phi_4538_ = _e801;
if (_e479 > 0f) {
param_61 = _e687;
let _e803 = ssPlace_f((&param_61));
param_62 = _e803;
let _e804 = piece_f((&param_62));
pc = _e804;
if (_e636 > 0.93f) {
let _e808 = given.uKind[3i];
phi_4519_ = _e808;
} else {
if (_e640 > 0.385f) {
let _e812 = given.uKind[2i];
phi_4518_ = _e812;
} else {
let _e815 = given.uKind[1i];
phi_4518_ = _e815;
}
let _e817 = phi_4518_;
phi_4519_ = _e817;
}
let _e819 = phi_4519_;
let _e822 = pc[0u];
let _e824 = pc[1u];
let _e826 = pc[2u];
let _e833 = pc[3u];
let _e838 = pc[3u];
let _e843 = mix(_e819, mix(vec3<f32>(0.8f, 0.8f, 0.8f), (_e804.xyz / vec3((max(_e822, max(_e824, _e826)) + 0.02f))), vec3(clamp((4f * _e833), 0f, 1f))), vec3((0.65f * clamp((3f * _e838), 0f, 1f))));
phi_4538_ = mix(_e801, ((_e843 * _e843) * 1.8f), vec3(_e479));
}
let _e849 = phi_4538_;
param_63 = _e684;
param_64 = _e678;
param_65 = _e674;
let _e850 = ssSun_f((&param_63), (&param_64), (&param_65));
phi_4605_ = (_e617 + (((((_e850 * _e607) * _e849) * _e781) * ((mix((0.26f + ((0.3f * _e532) * step(_e515, 0.5f))), 0.85f, (_e515 * 0.2f)) * (1.2f - (1.3f * (_e678 - 0.17f)))) * (0.4f + (1.1f * _e636)))) * ((0.95f + (0.4f * _e548)) + ((0.5f * _e757) * _e546))));
continue;
} else {
break;
}
continuing {
let _e863 = phi_4605_;
phi_4548_ = _e863;
phi_4496_ = (_e619 + 1i);
}
}
let _e926 = local_5;
phi_4570_ = _e926;
continue;
} else {
break;
}
continuing {
let _e866 = phi_4570_;
let _e898 = local_3;
phi_4465_ = _e898;
let _e901 = local_4;
phi_4464_ = _e901;
phi_4463_ = _e866;
phi_4462_ = (_e510 + 1i);
}
}
let _e878 = ssZ;
let _e880 = ssOff;
let _e882 = (*q_1);
let _e884 = ssZ;
let _e887 = ssZ;
let _e890 = (*blur);
param_66 = (_e882 - ((vec2<f32>(((0.54f * sin(((_e449 * 0.093f) - 2.3f))) - 0.1f), ((0.26f * sin((_e449 * 0.131f))) - 0.02f)) * _e878) + _e880));
param_67 = (0.066f * _e884);
param_68 = ((((0.009f * _e407) * _e887) + _e404) + _e890);
let _e892 = ssSun_f((&param_66), (&param_67), (&param_68));
ssLone = _e892.x;
let _e895 = local_2;
return _e895;
}
fn ssWater_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
let _e384 = given.uTime;
let _e386 = (*p_5)[1u];
let _e387 = (*p_5)[1u];
let _e392 = (*p_5)[0u];
let _e395 = vec2<f32>((_e392 * 1.7f), ((_e386 * (1f + (0.5f * _e387))) * 7f));
param_69 = ((_e395 * 3.1f) + vec2<f32>((0.11f * _e384), (0.23f * _e384)));
let _e401 = noise_f((&param_69));
let _e402 = (_e401 - 0.5f);
param_70 = ((_e395 * 7.3f) + vec2<f32>((-0.19f * _e384), (0.31f * _e384)));
let _e408 = noise_f((&param_70));
param_71 = ((_e395 * 1.3f) - vec2<f32>((0.05f * _e384), (0.12f * _e384)));
let _e415 = noise_f((&param_71));
let _e425 = given.uLow;
return (vec2<f32>(((0.042f * _e402) + (0.026f * (_e408 - 0.5f))), ((0.05f * (_e415 - 0.5f)) + (0.03f * _e402))) * (0.75f + (0.5f * _e425)));
}
fn smin_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e382 = (*b_2);
let _e383 = (*a_2);
let _e386 = (*k);
let _e389 = clamp((0.5f + ((0.5f * (_e382 - _e383)) / _e386)), 0f, 1f);
let _e390 = (*b_2);
let _e391 = (*a_2);
let _e393 = (*k);
return (mix(_e390, _e391, _e389) - ((_e393 * _e389) * (1f - _e389)));
}
fn ssWall_f(p_6: ptr<function, vec2<f32>>, relief: ptr<function, f32>) -> vec3<f32> {
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var g2_: vec2<f32>;
var param_80: f32;
var param_81: vec2<f32>;
var b_3: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var w: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var phi_1861_: bool;
var phi_1868_: bool;
var phi_4617_: f32;
var phi_4611_: vec3<f32>;
var phi_4612_: vec3<f32>;
var phi_4613_: vec3<f32>;
let _e412 = (*p_6);
param_72 = ((_e412 * 4f) + vec2<f32>(3f, 3f));
let _e415 = noise_f((&param_72));
let _e416 = (*p_6);
param_73 = (_e416 * vec2<f32>(17f, 23f));
let _e418 = noise_f((&param_73));
let _e419 = (*p_6);
param_74 = (_e419 * 330f);
let _e421 = noise_f((&param_74));
param_75 = 0.9f;
let _e422 = rot_f((&param_75));
let _e423 = (*p_6);
let _e425 = ((_e422 * _e423) * 70f);
param_76 = _e425;
let _e426 = noise_f((&param_76));
param_77 = (_e425 + vec2<f32>(0.4f, 0.2f));
let _e428 = noise_f((&param_77));
let _e434 = (_e418 - 0.5f);
(*relief) = (((0.95f * (_e426 - _e428)) + (0.3f * (_e421 - 0.5f))) + (0.35f * _e434));
let _e439 = (0.1f * _e418);
let _e441 = (mix(vec3<f32>(0.86f, 0.75f, 0.6f), vec3<f32>(0.84f, 0.79f, 0.7f), vec3(_e415)) * (0.95f + _e439));
let _e443 = (*p_6)[1u];
let _e448 = (*p_6)[0u];
let _e452 = (((_e443 + 0.285f) + (0.003f * _e434)) - (0.005f * sin((_e448 * 2f))));
let _e455 = given.uRes[1u];
let _e456 = (0.8f / _e455);
let _e459 = given.uOwn[3i];
let _e460 = (_e459 != 0f);
phi_1861_ = _e460;
if !(_e460) {
let _e464 = given.uOwn[4i];
phi_1861_ = (_e464 != 0f);
}
let _e467 = phi_1861_;
phi_1868_ = _e467;
if !(_e467) {
let _e471 = given.uOwn[5i];
phi_1868_ = (_e471 > 0f);
}
let _e474 = phi_1868_;
phi_4617_ = _e452;
if _e474 {
let _e478 = given.uOwn[4i];
let _e482 = given.uOwn[5i];
phi_4617_ = mix(_e452, 1f, clamp((4f * max(abs(_e459), max(abs(_e478), _e482))), 0f, 1f));
}
let _e489 = phi_4617_;
let _e492 = given.uOwn[4i];
phi_4611_ = _e441;
if (_e492 != 0f) {
let _e496 = given.uKind[0i];
phi_4611_ = mix(_e441, ((_e496 * _e496) * ((0.82f + (0.3f * _e415)) + _e439)), vec3(abs(_e492)));
}
let _e506 = phi_4611_;
phi_4612_ = _e506;
if (_e459 > 0f) {
let _e508 = (*p_6);
let _e509 = (*p_6);
param_78 = (_e509 * 7f);
let _e511 = noise_f((&param_78));
let _e513 = (*p_6);
param_79 = ((_e513 * 7f) + vec2<f32>(31f, 31f));
let _e516 = noise_f((&param_79));
g2_ = ((_e508 + ((vec2<f32>((_e511 - 0.5f), (_e516 - 0.5f)) * 0.012f) * 2f)) * vec2<f32>(4.7619047f, 7.4074073f));
let _e524 = g2_[1u];
let _e525 = floor(_e524);
param_80 = (_e525 + 3f);
let _e532 = hash11_f((&param_80));
let _e537 = g2_[0u];
g2_[0u] = (_e537 + ((0.5f * (_e525 - (floor((_e525 / 2f)) * 2f))) + (0.3f * (_e532 - 0.5f))));
let _e539 = g2_;
let _e542 = (fract(_e539) - vec2<f32>(0.5f, 0.5f));
param_81 = (floor(_e539) + vec2<f32>(5f, 5f));
let _e544 = hash21_f((&param_81));
let _e546 = fract((_e544 * 91.7f));
b_3 = ((vec2<f32>(0.5f, 0.5f) - abs(_e542)) * vec2<f32>(0.21f, 0.135f));
let _e551 = b_3[0u];
param_82 = _e551;
let _e553 = b_3[1u];
param_83 = _e553;
param_84 = 0.03f;
let _e554 = smin_f((&param_82), (&param_83), (&param_84));
let _e558 = ((min(_e554, 0.06f) - 0.004f) - (0.004f * _e418));
param_85 = 0f;
param_86 = 0.03f;
param_87 = _e558;
let _e559 = ssS_f((&param_85), (&param_86), (&param_87));
let _e560 = ssPx;
param_88 = -0.002f;
param_89 = (0.005f + (0.001f * _e560));
param_90 = _e558;
let _e563 = ssS_f((&param_88), (&param_89), (&param_90));
let _e572 = (*p_6);
param_91 = ((_e572 * 46f) + vec2((_e544 * 9f)));
let _e577 = noise_f((&param_91));
let _e581 = (*relief);
let _e582 = (*relief);
(*relief) = mix(_e581, ((dot((((_e542 * vec2<f32>(0.9f, 1f)) * (1f - _e559)) + ((vec2<f32>(_e544, _e546) - vec2<f32>(0.5f, 0.5f)) * 0.16f)), vec2<f32>(-1.1f, 1.5f)) + (0.4f * (_e577 - 0.5f))) + (0.5f * _e582)), _e459);
let _e592 = (*p_6);
param_92 = ((_e592 * 23f) + vec2((_e544 * 40f)));
let _e597 = noise_f((&param_92));
phi_4612_ = mix(_e506, mix((_e506 * 0.2f), (((_e506 * (0.62f + (0.5f * _e544))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.05f, 0.97f, 0.9f), vec3(_e546))) * (0.8f + (0.3f * _e597))), vec3(_e563)), vec3(_e459));
}
let _e607 = phi_4612_;
phi_4613_ = _e607;
if (_e459 < 0f) {
let _e609 = (*p_6);
param_93 = _e609;
let _e610 = ssWater_f((&param_93));
ssRip = _e610;
w = _e610;
let _e611 = (*relief);
let _e613 = w[0u];
let _e615 = -(_e459);
(*relief) = mix(_e611, (_e613 * 9f), _e615);
let _e617 = w[0u];
phi_4613_ = mix(_e607, (_e607 * (0.3f + (2.6f * max(_e617, 0f)))), vec3(_e615));
}
let _e625 = phi_4613_;
param_94 = (-0.8f / _e455);
param_95 = _e456;
param_96 = _e489;
let _e632 = ssS_f((&param_94), (&param_95), (&param_96));
param_97 = (0.0025f + _e456);
param_98 = (0.0025f - _e456);
param_99 = abs((_e489 - 0.001f));
let _e639 = ssS_f((&param_97), (&param_98), (&param_99));
return (mix(mix(vec3<f32>(0.52f, 0.31f, 0.235f), vec3<f32>(0.62f, 0.41f, 0.31f), vec3(((0.6f * _e415) + (0.4f * _e418)))), _e625, vec3(_e632)) * (1f - ((0.35f * _e639) * (0.5f + (0.5f * _e418)))));
}
fn ssSlant_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var q_2: vec2<f32>;
var param_100: f32;
var param_101: f32;
var phi_2425_: bool;
let _e384 = given.uLoop;
let _e385 = (6.2831855f * _e384);
param_100 = 0.5f;
let _e387 = rot_f((&param_100));
let _e388 = (*p_7);
q_2 = (_e387 * _e388);
let _e393 = q_2[0u];
q_2[0u] = (_e393 * (0.82f + (0.02f * cos(_e385))));
param_101 = -0.5f;
let _e395 = rot_f((&param_101));
let _e396 = q_2;
q_2 = (_e395 * _e396);
let _e399 = given.uVar;
let _e400 = (_e399 < 0.5f);
phi_2425_ = _e400;
if _e400 {
let _e403 = given.uOwn[5i];
phi_2425_ = (_e403 < 0f);
}
let _e406 = phi_2425_;
if _e406 {
let _e407 = q_2[0u];
let _e410 = q_2[1u];
let _e413 = q_2[1u];
let _e415 = q_2[0u];
let _e421 = given.uOwn[5i];
q_2 = (vec2<f32>(((0.9131f * _e407) + (0.4078f * _e410)), ((0.9131f * _e413) - (0.4078f * _e415))) * vec2<f32>((1f / (1f - (2.4f * _e421))), (1f - (0.25f * _e421))));
let _e429 = q_2[0u];
let _e431 = q_2[1u];
let _e434 = q_2[1u];
let _e436 = q_2[0u];
q_2 = vec2<f32>(((0.9131f * _e429) - (0.4078f * _e431)), ((0.9131f * _e434) + (0.4078f * _e436)));
}
let _e442 = given.uOwn[3i];
if (_e442 < 0f) {
let _e444 = q_2;
q_2 = mix(_e444, (_e444 * vec2<f32>(1f, 0.5f)), vec2(-(_e442)));
}
let _e449 = q_2;
return (_e449 + (vec2<f32>(0.012f, 0.005f) * sin(_e385)));
}
fn ssEclipse_f() {
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
let _e384 = given.uTravel;
let _e385 = (_e384 * 0.0033333334f);
let _e386 = floor(_e385);
let _e389 = ((fract(_e385) * 2f) - 1f);
ssMr = 0.93f;
param_102 = (0.75f - (1.2f * (_e386 - (floor((_e386 / 3f)) * 3f))));
let _e405 = rot_f((&param_102));
ssMoon = (_e405 * vec2<f32>(((4.5f * _e389) * (0.22f + ((0.78f * _e389) * _e389))), mix(0.015f, 0.32f, (_e386 - (floor((_e386 / 2f)) * 2f)))));
let _e411 = given.uOwn[1i];
if (_e411 > 0f) {
let _e414 = given.uTime;
let _e416 = (0.6f + (_e414 * 0.021f));
let _e417 = ssMoon;
ssMoon = mix(_e417, (vec2<f32>(cos(_e416), sin(_e416)) * (0.34f + (0.12f * sin((_e414 * 0.043f))))), vec2(_e411));
}
let _e428 = ssMoon;
param_103 = 1.9f;
param_104 = 0f;
param_105 = length(_e428);
let _e430 = ssS_f((&param_103), (&param_104), (&param_105));
ssGain = (1f + (1.6f * _e430));
return;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_106: vec2<f32>;
var eye: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec4<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var hang: vec3<f32>;
var c_8: vec2<f32>;
var param_123: vec2<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec4<f32>;
var param_144: f32;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var k_1: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: vec3<f32>;
var phi_3167_: bool;
var phi_3201_: bool;
var phi_4669_: vec2<f32>;
var phi_4670_: f32;
var phi_3278_: bool;
var phi_4671_: vec3<f32>;
var phi_4675_: vec3<f32>;
var phi_4638_: f32;
var phi_4639_: vec3<f32>;
var phi_4640_: vec3<f32>;
var phi_4652_: vec3<f32>;
var phi_4649_: f32;
var phi_4659_: f32;
var phi_4653_: vec2<f32>;
var phi_4647_: vec2<f32>;
var phi_4656_: vec3<f32>;
var phi_4654_: f32;
var phi_4665_: vec3<f32>;
var phi_4664_: vec3<f32>;
var phi_4666_: f32;
ssEclipse_f();
ssZ = 1f;
ssPx = 1f;
ssOff = vec2<f32>(0f, 0f);
let _e456 = (*p_8)[0u];
let _e460 = (*p_8)[1u];
param_106 = clamp(vec2<f32>(((_e456 * 0.56179774f) + 0.5f), (0.5f - _e460)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e464 = piece_f((&param_106));
let _e465 = (*p_8);
eye = _e465;
let _e467 = given.uVar;
let _e468 = (_e467 < 0.5f);
phi_3167_ = _e468;
if _e468 {
let _e471 = given.uOwn[5i];
phi_3167_ = (_e471 > 0f);
}
let _e474 = phi_3167_;
if _e474 {
let _e477 = given.uOwn[5i];
let _e478 = (*p_8)[1u];
let _e483 = max((1f - ((_e477 * (_e478 + 0.5f)) * 1.3888888f)), 0.03f);
let _e484 = (*p_8)[0u];
let _e486 = (*p_8)[1u];
(*p_8) = vec2<f32>((_e484 / _e483), (((_e486 + 0.5f) / _e483) - 0.5f));
ssPx = (1f / _e483);
}
let _e492 = (_e467 > 0.5f);
phi_3201_ = _e492;
if _e492 {
let _e495 = given.uOwn[5i];
phi_3201_ = (_e495 > 0f);
}
let _e498 = phi_3201_;
if _e498 {
let _e501 = given.uOwn[5i];
ssZ = mix(1f, 0.355f, _e501);
ssOff = (vec2<f32>(0.235f, -0.015f) * _e501);
let _e504 = ssZ;
ssPx = _e504;
let _e505 = (*p_8);
let _e506 = ssZ;
let _e508 = ssOff;
(*p_8) = ((_e505 * _e506) + _e508);
}
let _e510 = (*p_8);
param_107 = _e510;
let _e511 = ssSlant_f((&param_107));
if _e468 {
let _e512 = (*p_8);
param_108 = _e512;
let _e513 = ssWall_f((&param_108), (&param_109));
let _e514 = param_109;
let _e517 = given.uOwn[3i];
let _e518 = (_e517 < 0f);
phi_4669_ = _e511;
if _e518 {
let _e519 = ssRip;
phi_4669_ = (_e511 - (_e519 * _e517));
}
let _e523 = phi_4669_;
let _e526 = given.uOwn[5i];
let _e527 = (_e526 > 0f);
phi_4670_ = _e514;
if _e527 {
let _e528 = ssPx;
phi_4670_ = (_e514 * clamp((1.6f / _e528), 0f, 1f));
}
let _e533 = phi_4670_;
param_110 = _e523;
param_111 = _e465;
param_112 = _e464;
param_113 = 0f;
let _e534 = ssSuns_f((&param_110), (&param_111), (&param_112), (&param_113));
let _e537 = (_e534 * (1f + (0.5f * _e533)));
phi_3278_ = _e518;
if _e518 {
let _e540 = given.uOwn[4i];
phi_3278_ = (_e540 >= 0f);
}
let _e543 = phi_3278_;
phi_4671_ = vec3<f32>(0f, 0f, 0f);
if _e543 {
let _e547 = given.uOwn[2i];
let _e553 = ssGain;
phi_4671_ = (((vec3<f32>(1f, 1f, 1f) - exp(((_e537 * -0.9f) * _e553))) * (-(_e517) * (0.55f - (0.45f * max(_e547, 0f))))) * vec3<f32>(1f, 0.92f, 0.8f));
}
let _e560 = phi_4671_;
param_114 = -0.9f;
param_115 = 0.9f;
let _e564 = eye[0u];
param_116 = _e564;
let _e565 = ssS_f((&param_114), (&param_115), (&param_116));
param_117 = _e513;
param_118 = _e537;
param_119 = ((0.95f + (0.2f * _e533)) * (0.8f + (0.25f * _e565)));
let _e569 = ssOn_f((&param_117), (&param_118), (&param_119));
let _e570 = (_e560 + _e569);
phi_4675_ = _e570;
if _e527 {
param_120 = _e465;
param_121 = _e570;
let _e571 = ssTrunks_f((&param_120), (&param_121));
phi_4675_ = _e571;
}
let _e573 = phi_4675_;
param_122 = _e573;
let _e574 = screenOf_f((&param_122));
return _e574;
}
let _e577 = given.uRes[1u];
let _e578 = (1f / _e577);
let _e579 = (*p_8)[0u];
let _e580 = (*p_8)[0u];
let _e585 = (*p_8)[1u];
(*p_8)[1u] = (_e585 - (0.012f * (((_e579 * _e580) * 2f) - 0.5f)));
let _e587 = (*p_8)[0u];
if (_e587 < -0.13f) {
phi_4638_ = 1f;
} else {
let _e589 = (*p_8)[0u];
phi_4638_ = select(7f, 4f, (_e589 < 0.61f));
}
let _e593 = phi_4638_;
let _e594 = (_e593 < 2f);
if _e594 {
phi_4639_ = vec3<f32>(-1.7f, -0.17f, -0.8f);
} else {
phi_4639_ = select(vec3<f32>(0.66f, 1.7f, -0.8f), vec3<f32>(-0.09f, 0.56f, -0.31f), vec3((_e593 < 5f)));
}
let _e599 = phi_4639_;
hang = _e599;
let _e602 = given.uOwn[5i];
let _e603 = (_e602 < 0f);
if _e603 {
let _e604 = hang;
if _e594 {
phi_4640_ = vec3<f32>(-0.62f, -0.36f, 0.02f);
} else {
phi_4640_ = select(vec3<f32>(0.7f, 0.83f, 0.08f), vec3<f32>(0.08f, 0.31f, -0.08f), vec3((_e593 < 5f)));
}
let _e609 = phi_4640_;
hang = mix(_e604, _e609, vec3(-(_e602)));
}
let _e613 = (*p_8);
param_123 = _e613;
let _e615 = hang[0u];
param_124 = _e615;
let _e617 = hang[1u];
param_125 = _e617;
let _e619 = hang[2u];
param_126 = _e619;
param_127 = _e593;
let _e620 = ssCloth_f((&param_123), (&param_124), (&param_125), (&param_126), (&param_127));
c_8 = _e620;
let _e622 = c_8[0u];
let _e623 = (*p_8);
param_128 = ((_e623 * 4f) + vec2<f32>(3f, 3f));
let _e626 = noise_f((&param_128));
param_129 = -0.31f;
param_130 = -0.25f;
let _e627 = (*p_8)[1u];
param_131 = _e627;
let _e628 = ssS_f((&param_129), (&param_130), (&param_131));
let _e633 = (mix(vec3<f32>(0.34f, 0.2f, 0.15f), vec3<f32>(0.6f, 0.53f, 0.44f), vec3(_e628)) * (0.8f + (0.25f * _e626)));
let _e636 = given.uOwn[4i];
let _e637 = (_e636 != 0f);
phi_4652_ = _e633;
if _e637 {
let _e640 = given.uKind[0i];
let _e643 = given.uKind[1i];
let _e644 = mix(_e640, _e643, vec3<f32>(0.8f, 0.8f, 0.8f));
phi_4652_ = mix(_e633, (((_e644 * _e644) * 0.45f) * (0.8f + (0.3f * _e626))), vec3(abs(_e636)));
}
let _e654 = phi_4652_;
let _e655 = (*p_8)[0u];
let _e658 = (*p_8)[0u];
let _e661 = (*p_8)[1u];
let _e664 = (*p_8)[1u];
param_132 = 0.06f;
param_133 = -0.06f;
param_134 = max(max((-0.1f - _e655), (_e658 - 0.62f)), max((-0.36f - _e661), (_e664 - 0.32f)));
let _e668 = ssS_f((&param_132), (&param_133), (&param_134));
phi_4649_ = _e668;
if (_e602 != 0f) {
phi_4649_ = (_e668 * (1f - abs(_e602)));
}
let _e674 = phi_4649_;
let _e675 = (_e622 > 0f);
phi_4659_ = 0f;
phi_4653_ = vec2<f32>(0f, 0f);
phi_4647_ = _e511;
if _e675 {
let _e676 = (*p_8);
param_135 = _e676;
param_136 = _e593;
let _e677 = ssFold_f((&param_135), (&param_136));
let _e678 = (*p_8);
param_137 = (_e678 + vec2<f32>(0.004f, 0f));
param_138 = _e593;
let _e680 = ssFold_f((&param_137), (&param_138));
let _e682 = (*p_8);
param_139 = (_e682 + vec2<f32>(0f, 0.008f));
param_140 = _e593;
let _e684 = ssFold_f((&param_139), (&param_140));
phi_4659_ = _e677;
phi_4653_ = (vec2<f32>((_e680 - _e677), (_e684 - _e677)) * vec2<f32>(249.99998f, 124.99999f));
phi_4647_ = (_e511 + (vec2<f32>(0.8f, 0.5f) * _e677));
}
let _e691 = phi_4659_;
let _e693 = phi_4653_;
let _e695 = phi_4647_;
param_141 = _e695;
let _e697 = (*p_8);
param_142 = _e697;
param_143 = _e464;
param_144 = select(0.03f, 0f, _e675);
let _e698 = ssSuns_f((&param_141), (&param_142), (&param_143), (&param_144));
param_145 = _e654;
param_146 = (_e698 * (1f - (0.7f * _e674)));
param_147 = (0.85f - (0.25f * _e674));
let _e704 = ssOn_f((&param_145), (&param_146), (&param_147));
phi_4665_ = _e698;
phi_4664_ = _e704;
if _e675 {
let _e705 = -(_e693);
let _e709 = normalize(vec3<f32>(_e705.x, _e705.y, 1f));
let _e714 = (0.5f + (0.5f * dot(_e709, vec3<f32>(-0.7894737f, 0.5263158f, 0.31578946f))));
let _e715 = (*p_8);
param_148 = (_e715 * vec2<f32>(300f, 420f));
let _e717 = noise_f((&param_148));
let _e718 = (_e717 - 0.5f);
let _e721 = (vec3<f32>(0.93f, 0.9f, 0.86f) * (1f + (0.05f * _e718)));
phi_4656_ = _e721;
if _e637 {
let _e724 = given.uKind[0i];
phi_4656_ = mix(_e721, ((_e724 * _e724) * (1f + (0.1f * _e718))), vec3(abs(_e636)));
}
let _e733 = phi_4656_;
if (_e593 == 4f) {
param_149 = (0.03f + _e578);
param_150 = (0.03f - _e578);
let _e738 = c_8[1u];
param_151 = _e738;
let _e739 = ssS_f((&param_149), (&param_150), (&param_151));
phi_4654_ = _e739;
} else {
phi_4654_ = 0f;
}
let _e741 = phi_4654_;
let _e746 = c_8[1u];
param_152 = (2f / _e577);
param_153 = 0f;
param_154 = abs((_e746 - 0.03f));
let _e749 = ssS_f((&param_152), (&param_153), (&param_154));
let _e757 = (*p_8)[1u];
let _e759 = (*p_8)[0u];
let _e762 = (*p_8)[0u];
let _e764 = (*p_8)[0u];
param_155 = 0.015f;
param_156 = 0f;
param_157 = abs(((((_e757 - 0.16f) + (0.22f * _e759)) - ((0.05f * _e762) * _e764)) + (0.7f * _e691)));
let _e770 = ssS_f((&param_155), (&param_156), (&param_157));
let _e773 = (_e698 * (1f - (0.7f * _e770)));
param_158 = (_e733 * ((1f - (0.06f * _e741)) - (((0.1f * _e749) * step(3.5f, _e593)) * step(_e593, 4.5f))));
param_159 = (_e773 * (0.2f + (1.1f * clamp(dot(_e709, vec3<f32>(0.58484423f, 0.43863317f, 0.6823183f)), 0f, 1f))));
param_160 = (0.16f + ((2.1f * _e714) * _e714));
let _e780 = ssOn_f((&param_158), (&param_159), (&param_160));
phi_4665_ = _e773;
phi_4664_ = mix(_e704, _e780, vec3(_e622));
}
let _e784 = phi_4665_;
let _e786 = phi_4664_;
let _e789 = (*p_8)[1u];
param_161 = (0.0022f + _e578);
param_162 = (0.0022f - _e578);
param_163 = abs((_e789 - 0.362f));
let _e792 = ssS_f((&param_161), (&param_162), (&param_163));
let _e795 = (*p_8)[0u];
param_164 = _e593;
let _e796 = ssPeg0_f((&param_164));
let _e803 = (*p_8)[1u];
let _e806 = (*p_8)[0u];
let _e811 = (*p_8)[1u];
k_1 = vec2<f32>((((fract((((_e795 - _e796) * 5f) + 0.5f)) - 0.5f) * 0.2f) + ((0.06f * (_e803 - 0.36f)) * sin((_e806 * 17f)))), (_e811 - 0.357f));
let _e815 = k_1[0u];
let _e819 = k_1[1u];
let _e823 = k_1[1u];
param_165 = -0.006f;
param_166 = 0.006f;
let _e827 = k_1[0u];
param_167 = _e827;
let _e828 = ssS_f((&param_165), (&param_166), (&param_167));
param_168 = _e578;
param_169 = (-1f / _e577);
param_170 = max(((abs(_e815) - 0.0065f) + (0.04f * max(_e819, 0f))), (abs(_e823) - 0.021f));
let _e837 = ssS_f((&param_168), (&param_169), (&param_170));
if _e603 {
let _e838 = (*p_8)[0u];
param_171 = _e838;
let _e839 = ssPegged_f((&param_171));
let _e840 = hang[0u];
let _e841 = (*p_8)[0u];
let _e843 = (*p_8)[0u];
let _e844 = hang[1u];
param_172 = 0f;
param_173 = 0.2f;
param_174 = -(_e602);
let _e848 = ssS_f((&param_172), (&param_173), (&param_174));
phi_4666_ = mix(_e839, (step(_e840, _e841) * step(_e843, _e844)), _e848);
} else {
let _e850 = (*p_8)[0u];
param_175 = _e850;
let _e851 = ssPegged_f((&param_175));
phi_4666_ = _e851;
}
let _e853 = phi_4666_;
param_176 = mix(mix(_e786, vec3<f32>(0.1f, 0.09f, 0.085f), vec3(_e792)), (vec3<f32>(0.42f, 0.29f, 0.17f) * ((0.35f + (0.5f * _e828)) + (0.5f * clamp(dot(_e784, vec3<f32>(0.4f, 0.4f, 0.4f)), 0f, 1f)))), vec3((_e837 * _e853)));
let _e857 = screenOf_f((&param_176));
return _e857;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_177: f32;
var phi_4676_: f32;
let _e383 = given.uStand[0u];
param_177 = _e383;
let _e384 = rot_f((&param_177));
let _e385 = (*p_9);
(*p_9) = (_e384 * _e385);
let _e389 = given.uBend[0u];
if (_e389 > 1.5f) {
let _e391 = (6.2831855f / _e389);
let _e392 = (*p_9);
let _e393 = length(_e392);
if (_e393 > 0.00001f) {
let _e396 = (*p_9)[1u];
let _e398 = (*p_9)[0u];
phi_4676_ = atan2(_e396, _e398);
} else {
phi_4676_ = 0f;
}
let _e401 = phi_4676_;
let _e408 = abs(((_e401 - (floor((_e401 / _e391)) * _e391)) - (3.1415927f / _e389)));
(*p_9) = (vec2<f32>(cos(_e408), sin(_e408)) * _e393);
}
let _e415 = given.uBend[1u];
let _e417 = (*p_9);
let _e418 = (*p_9);
let _e423 = (*p_9);
(*p_9) = (_e423 * max(0.2f, (1f + ((0.55f * _e415) * dot(_e417, _e418)))));
let _e427 = given.uBend[2u];
let _e430 = (*p_9)[1u];
let _e433 = given.uTime;
let _e437 = (*p_9)[1u];
let _e445 = (*p_9)[0u];
let _e450 = (*p_9)[0u];
let _e459 = (*p_9);
(*p_9) = (_e459 + (vec2<f32>((sin(((_e430 * 9f) + (_e433 * 0.53f))) + (0.6f * sin(((_e437 * 21f) - (_e433 * 0.71f))))), (sin(((_e445 * 8f) - (_e433 * 0.47f))) + (0.6f * sin(((_e450 * 19f) + (_e433 * 0.67f)))))) * (0.02f * _e427)));
let _e461 = (*p_9);
let _e464 = given.uStand[3u];
let _e468 = given.uStand;
return ((_e461 / vec2(_e464)) + _e468.yz);
}
fn main_1() {
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: vec3<f32>;
var param_181: vec2<f32>;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: vec3<f32>;
var param_185: vec2<f32>;
var phi_4456_: vec2<f32>;
var phi_4457_: vec3<f32>;
let _e388 = gl_FragCoord_1[0u];
let _e391 = given.uRes[1u];
let _e393 = gl_FragCoord_1[1u];
let _e395 = gl_FragCoord_1;
let _e400 = vec4<f32>(_e388, (_e391 - _e393), _e395.z, _e395.w).xy;
let _e402 = given.uRes;
let _e406 = ((_e400 - (_e402 * 0.5f)) / vec2(_e391));
let _e408 = given.uSize;
let _e411 = (_e406 / vec2((0.5f + _e408)));
let _e413 = given.uWorld;
let _e414 = (_e413 > 0.5f);
phi_4456_ = _e411;
if _e414 {
param_178 = _e411;
let _e415 = worldStand_f((&param_178));
phi_4456_ = _e415;
}
let _e417 = phi_4456_;
param_179 = _e417;
let _e418 = render_f((&param_179));
let _e419 = max(_e418, vec3<f32>(0f, 0f, 0f));
phi_4457_ = _e419;
if _e414 {
param_180 = _e419;
param_181 = _e406;
let _e420 = worldColour_f((&param_180), (&param_181));
phi_4457_ = _e420;
}
let _e422 = phi_4457_;
param_182 = _e422;
let _e424 = given.uHue;
param_183 = _e424;
let _e425 = hueShift_f((&param_182), (&param_183));
param_184 = _e425;
let _e426 = grade_f((&param_184));
let _e428 = given.uTime;
param_185 = (_e400 + vec2((fract(_e428) * 91.7f)));
let _e433 = hash21_f((&param_185));
let _e438 = clamp((_e426 + vec3(((_e433 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e438.x, _e438.y, _e438.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
