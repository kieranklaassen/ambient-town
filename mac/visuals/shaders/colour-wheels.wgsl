const table_0: array<vec3<f32>, 12> = array<vec3<f32>, 12>(vec3<f32>(0.93f, 0.79f, 0.33f), vec3<f32>(0.92f, 0.64f, 0.24f), vec3<f32>(0.87f, 0.45f, 0.2f), vec3<f32>(0.78f, 0.27f, 0.19f), vec3<f32>(0.66f, 0.19f, 0.26f), vec3<f32>(0.48f, 0.19f, 0.38f), vec3<f32>(0.28f, 0.2f, 0.42f), vec3<f32>(0.16f, 0.21f, 0.43f), vec3<f32>(0.17f, 0.36f, 0.6f), vec3<f32>(0.2f, 0.51f, 0.58f), vec3<f32>(0.22f, 0.5f, 0.38f), vec3<f32>(0.58f, 0.66f, 0.3f));
const table_1: array<f32, 8> = array<f32, 8>(7f, 4f, 4f, 3f, 3f, 3f, 4f, 34f);
const table_2: array<f32, 8> = array<f32, 8>(2.25f, 0.55f, 1.2f, 0.3f, 0f, 2.6f, 1f, 0f);
const table_3: array<i32, 8> = array<i32, 8>(0i, 1i, 2i, 3i, 4i, 3i, 1i, 2i);
const table_4: array<i32, 8> = array<i32, 8>(8i, 5i, 1i, 10i, 3i, 7i, 0i, 5i);
const table_5: array<f32, 5> = array<f32, 5>(0.34f, 0.205f, 0.29f, 0.165f, 0.25f);
const table_6: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0.13f, 0.17f, 0.29f), vec3<f32>(0.84f, 0.77f, 0.64f), vec3<f32>(0.55f, 0.22f, 0.17f), vec3<f32>(0.64f, 0.66f, 0.62f), vec3<f32>(0.15f, 0.22f, 0.21f));
const table_7: array<i32, 5> = array<i32, 5>(8i, 4i, 1i, 10i, 3i);
const table_8: array<vec3<f32>, 8> = array<vec3<f32>, 8>(vec3<f32>(0.56f, -0.36f, 0.84f), vec3<f32>(-0.53f, 0.2f, 0.5f), vec3<f32>(-0.46f, -0.62f, 0.46f), vec3<f32>(0.16f, 0.5f, 0.36f), vec3<f32>(-0.1f, -0.2f, 0.17f), vec3<f32>(1.05f, 0.5f, 0.4f), vec3<f32>(-1.22f, 0.4f, 0.42f), vec3<f32>(-1f, 1.3f, 9f));
const table_9: array<vec3<f32>, 8> = array<vec3<f32>, 8>(vec3<f32>(0f, 0f, 0.24f), vec3<f32>(-0.43f, 0f, 0.16f), vec3<f32>(0.43f, 0f, 0.16f), vec3<f32>(-0.7f, 0f, 0.09f), vec3<f32>(0.7f, 0f, 0.09f), vec3<f32>(-0.85f, 0f, 0.045f), vec3<f32>(0.85f, 0f, 0.045f), vec3<f32>(-1f, 1.3f, 9f));
const table_10: array<vec3<f32>, 8> = array<vec3<f32>, 8>(vec3<f32>(0f, 0f, 0.46f), vec3<f32>(-0.7f, 0.31f, 0.13f), vec3<f32>(-0.73f, -0.27f, 0.17f), vec3<f32>(0.7f, 0.3f, 0.16f), vec3<f32>(0f, 0f, 0.085f), vec3<f32>(0.69f, -0.33f, 0.1f), vec3<f32>(-0.93f, 0.03f, 0.06f), vec3<f32>(-1f, 1.3f, 9f));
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
var<private> cwBare: bool;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> cwW: array<vec3<f32>, 8>;
var<private> cwWorld: f32;
var<private> cwLv: array<f32, 8>;
var<private> cwA: f32;
var<private> cwHue: vec3<f32>;
var<private> cwSlope: vec2<f32>;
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
var phi_4010_: bool;
let _e384 = given.uCalm;
let _e385 = (_e384 <= 0f);
phi_4010_ = _e385;
if _e385 {
let _e387 = given.uPull;
phi_4010_ = (_e387 <= 0f);
}
let _e390 = phi_4010_;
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
var phi_4494_: f32;
var phi_4495_: vec3<f32>;
var phi_4496_: f32;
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
phi_4494_ = _e404;
if (_e407 > 0f) {
let _e409 = (*c_5);
(*c_5) = max((_e409 + vec3((_e407 * (1f - (2f * min(_e404, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e417 = (*c_5);
param_3 = _e417;
let _e418 = worldLight_f((&param_3));
phi_4494_ = _e418;
}
let _e420 = phi_4494_;
let _e422 = given.uToned;
if (_e422 > 0f) {
let _e424 = clamp(_e420, 0f, 1f);
if (_e424 < 0.5f) {
let _e428 = given.uTones[0i];
let _e431 = given.uTones[1i];
phi_4495_ = mix(_e428, _e431, vec3(smoothstep(0f, 0.5f, _e424)));
} else {
let _e437 = given.uTones[1i];
let _e440 = given.uTones[2i];
phi_4495_ = mix(_e437, _e440, vec3(smoothstep(0.5f, 1f, _e424)));
}
let _e445 = phi_4495_;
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
phi_4496_ = mix(1f, (1f - _e470), -(_e472));
} else {
phi_4496_ = mix(1f, _e470, _e472);
}
let _e479 = phi_4496_;
let _e480 = (*c_5);
let _e482 = given.uMist;
(*c_5) = mix(_e480, _e482.xyz, vec3(clamp((_e465 * mix(1f, (1.4f * _e479), abs(_e472))), 0f, 1f)));
}
let _e491 = (*c_5);
let _e493 = given.uEdge;
let _e494 = (*p_1);
return (_e491 * (1f - (_e493 * smoothstep(0.3f, 1.05f, length((_e494 * vec2<f32>(0.8f, 1.1f)))))));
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
fn cwStuff_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, edge: ptr<function, f32>, brush: ptr<function, vec3<f32>>, st2_: ptr<function, f32>, patchy: ptr<function, f32>, px: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e391 = (*px);
let _e394 = (*edge);
let _e396 = (1f - smoothstep(0.0014f, (0.0014f + (_e391 * 1.3f)), _e394));
let _e399 = given.uOwn[5i];
if (_e399 > 0f) {
let _e401 = (*p_3);
param_9 = (_e401 * 260f);
let _e403 = noise_f((&param_9));
let _e405 = (*p_3);
param_10 = (_e405 * 90f);
let _e407 = noise_f((&param_10));
let _e409 = (_e403 + _e407);
let _e411 = cwA;
let _e413 = (*patchy);
let _e416 = (*edge);
let _e425 = (vec3<f32>(0.94f, 0.92f, 0.87f) * (0.96f + (_e409 * 0.03f)));
let _e426 = (*c_6);
let _e435 = cwHue;
let _e438 = (*p_3);
param_11 = (_e438 * 23f);
let _e440 = noise_f((&param_11));
let _e444 = cwA;
let _e450 = (*c_6);
(*c_6) = mix(_e450, mix(mix(_e425, (_e425 * mix(vec3<f32>(1f, 1f, 1f), (_e426 * 1.25f), vec3<f32>(0.85f, 0.85f, 0.85f))), vec3(clamp((0.07f + (0.93f * (smoothstep(0f, 0.5f, _e411) * ((0.55f + (0.3f * _e413)) + (0.25f * exp((_e416 * -60f))))))), 0f, 1f))), ((_e435 * 0.22f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(((_e396 * (0.5f + (0.5f * _e440))) * (0.6f + (0.4f * _e444))))), vec3(_e399));
}
if (_e399 < 0f) {
let _e454 = (*c_6);
let _e455 = (*c_6);
let _e458 = cwA;
let _e462 = cwHue;
let _e463 = cwA;
let _e467 = (*edge);
let _e472 = cwA;
let _e477 = cwHue;
let _e480 = cwA;
let _e485 = (*c_6);
let _e486 = (*px);
let _e488 = (*edge);
(*c_6) = mix(_e485, (((((_e454 * mix(_e455, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f))) * (0.05f + (0.82f * _e458))) + (((_e462 * (0.05f + (0.5f * _e463))) * exp((_e467 * -130f))) * (0.35f + (0.5f * _e472)))) + (((_e477 + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e396) * (0.28f + (0.3f * _e480)))) * (0.25f + (0.75f * smoothstep(0f, (1.3f * _e486), _e488)))), vec3(-(_e399)));
}
let _e498 = given.uOwn[4i];
if (_e498 > 0f) {
let _e500 = (*p_3);
let _e502 = (*p_3);
let _e504 = dot((_e500 - vec2<f32>(-0.15f, 0.1f)), (_e502 - vec2<f32>(-0.15f, 0.1f)));
let _e509 = (0.4f + (0.7f * exp((_e504 * -1.6f))));
let _e510 = (*p_3);
let _e513 = (*brush)[2u];
param_12 = ((_e510 * 26f) + vec2(_e513));
let _e516 = noise_f((&param_12));
let _e519 = (*st2_);
let _e522 = (*c_6);
let _e523 = (*c_6);
let _e528 = cwA;
let _e532 = (*edge);
let _e540 = (*px);
let _e543 = (*edge);
let _e546 = (*edge);
let _e555 = (*c_6);
(*c_6) = mix(_e555, mix(((((((_e522 * mix(vec3<f32>(1f, 1f, 1f), _e523, vec3<f32>(0.6f, 0.6f, 0.6f))) * _e509) * ((0.8f + (0.35f * _e516)) + (0.15f * _e519))) * (0.55f + (0.75f * _e528))) * (1f - (0.35f * exp((_e532 * -45f))))) * 1.35f), (vec3<f32>(0.03f, 0.032f, 0.035f) + vec3(((0.07f * (1f - smoothstep(0f, 0.004f, _e546))) * _e509))), vec3((1f - smoothstep(0.0045f, (0.0045f + (2f * _e540)), _e543)))), vec3(_e498));
}
if (_e498 < 0f) {
let _e559 = cwSlope;
let _e564 = (*edge);
let _e566 = (1f - smoothstep(0f, 0.034f, _e564));
let _e567 = (_e566 * _e566);
let _e569 = (dot((_e559 / vec2(max(length(_e559), 1f))), vec2<f32>(0.637147f, -0.7707423f)) * _e567);
let _e571 = (*brush)[0u];
let _e574 = (*brush)[1u];
let _e577 = (*brush)[2u];
param_13 = vec2<f32>((_e571 * 130f), ((_e574 * 6f) + _e577));
let _e580 = noise_f((&param_13));
let _e583 = (*c_6);
let _e584 = (*c_6);
let _e585 = (*c_6);
let _e596 = (*edge);
let _e609 = (*p_3)[0u];
let _e611 = (*p_3)[1u];
let _e618 = (*c_6);
(*c_6) = mix(_e618, (((((mix(_e583, ((_e584 * _e585) * 1.3f), vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.85f + (0.3f * _e580))) * ((0.72f + (0.62f * _e569)) + (0.16f * (1f - _e567)))) * (1f - (0.6f * exp((_e596 * -210f))))) + ((vec3<f32>(1f, 0.96f, 0.9f) * pow(max(_e569, 0f), 2.5f)) * 0.4f)) * (1.12f - (0.55f * smoothstep(-0.5f, 1.2f, (_e609 - (_e611 * 0.9f)))))), vec3(-(_e498)));
}
let _e622 = (*c_6);
return _e622;
}
fn cwLum_f(c_7: ptr<function, vec3<f32>>) -> f32 {
let _e380 = (*c_7);
return dot(_e380, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn cwRich_f(c_8: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
var param_14: vec3<f32>;
let _e382 = (*c_8);
param_14 = _e382;
let _e383 = cwLum_f((&param_14));
let _e385 = (*c_8);
let _e386 = (*k);
return max(mix(vec3(_e383), _e385, vec3(_e386)), vec3<f32>(0f, 0f, 0f));
}
fn cwPiece_f(c_9: ptr<function, vec3<f32>>, m: ptr<function, vec4<f32>>) -> vec3<f32> {
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: f32;
let _e384 = (*c_9);
param_15 = _e384;
let _e385 = cwLum_f((&param_15));
let _e387 = (0.25f + (0.6f * _e385));
let _e388 = (*c_9);
let _e391 = (*m)[3u];
let _e396 = (*m);
param_16 = _e396.xyz;
param_17 = 1.5f;
let _e398 = cwRich_f((&param_16), (&param_17));
return ((_e388 * (1f - ((0.28f * _e387) * _e391))) + (_e398 * (0.4f * _e387)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_322_: bool;
var phi_329_: bool;
var phi_336_: bool;
let _e381 = (*uv)[0u];
let _e382 = (_e381 < 0f);
phi_322_ = _e382;
if !(_e382) {
let _e384 = (*uv)[0u];
phi_322_ = (_e384 > 1f);
}
let _e387 = phi_322_;
phi_329_ = _e387;
if !(_e387) {
let _e390 = (*uv)[1u];
phi_329_ = (_e390 < 0f);
}
let _e393 = phi_329_;
phi_336_ = _e393;
if !(_e393) {
let _e396 = (*uv)[1u];
phi_336_ = (_e396 > 1f);
}
let _e399 = phi_336_;
if _e399 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e400 = (*uv);
let _e401 = textureSample(uMapT, uMapS, _e400);
return _e401;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e380 = (*x);
let _e382 = (clamp(_e380, 0f, 1f) * 15f);
let _e384 = i32(floor(_e382));
let _e387 = given.uBands[_e384];
let _e392 = given.uBands[min((_e384 + 1i), 15i)];
return mix(_e387, _e392, fract(_e382));
}
fn cwBand_f(c_10: ptr<function, vec3<f32>>, f_1: ptr<function, f32>, lv: ptr<function, f32>, a: ptr<function, f32>) -> vec3<f32> {
var param_18: f32;
let _e384 = (*c_10);
let _e385 = (*c_10);
let _e388 = (*c_10);
let _e391 = (*f_1);
param_18 = _e391;
let _e392 = band_f((&param_18));
let _e394 = (*a);
let _e396 = (*lv);
return (_e384 + ((((((vec3<f32>(1f, 1f, 1f) - min(_e385, vec3<f32>(1f, 1f, 1f))) * _e388) * 0.4f) * _e392) * _e394) * (0.3f + (0.7f * _e396))));
}
fn cwSound_f(c_11: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) -> vec3<f32> {
var param_19: vec3<f32>;
var param_20: f32;
var param_21: vec3<f32>;
var param_22: f32;
let _e385 = (*c_11);
param_19 = _e385;
param_20 = 0.68f;
let _e386 = cwRich_f((&param_19), (&param_20));
let _e390 = given.uEnergy;
let _e393 = (*c_11);
param_21 = _e393;
param_22 = (1.08f + (0.4f * _e390));
let _e394 = cwRich_f((&param_21), (&param_22));
let _e396 = (*a_1);
return mix((mix(_e386, vec3<f32>(0.54f, 0.5f, 0.45f), vec3<f32>(0.17f, 0.17f, 0.17f)) * 0.96f), (_e394 * 1.07f), vec3(_e396));
}
fn cwLight_f(f_2: ptr<function, f32>, lv_1: ptr<function, f32>, ring: ptr<function, f32>) -> f32 {
var phi_4187_: f32;
let _e382 = (*f_2);
let _e384 = (*f_2);
let _e386 = (*lv_1);
let _e388 = (*lv_1);
let _e391 = (*lv_1);
let _e395 = given.uEnergy;
let _e399 = (*ring);
if (_e399 < 0.5f) {
let _e402 = given.uMic;
phi_4187_ = _e402;
} else {
phi_4187_ = 0f;
}
let _e404 = phi_4187_;
return clamp(max(((smoothstep((_e382 - 0.35f), (_e384 + 0.2f), ((1.3f * _e386) * _e388)) * smoothstep(0f, 0.2f, _e391)) * (0.6f + (0.6f * _e395))), _e404), 0f, 1f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e380 = (*n);
return fract((sin((_e380 * 127.1f)) * 43758.547f));
}
fn cwPaint_f(kind: ptr<function, i32>, b: ptr<function, i32>, j: ptr<function, i32>) -> vec3<f32> {
var param_23: vec3<f32>;
var param_24: f32;
let _e388 = (*kind);
let _e391 = given.uKind[_e388];
let _e392 = (*b);
if (_e392 < 0i) {
let _e394 = (*j);
if (_e394 == 0i) {
return _e391;
}
let _e396 = (*j);
if (_e396 == 1i) {
return mix(vec3<f32>(0.9f, 0.85f, 0.75f), _e391, vec3<f32>(0.25f, 0.25f, 0.25f));
}
let _e399 = (*j);
if (_e399 == 2i) {
let _e401 = (*kind);
let _e402 = (_e401 + 1i);
let _e412 = given.uKind[(_e402 - (i32(floor((f32(_e402) / f32(5i)))) * 5i))];
return _e412;
}
let _e413 = (*j);
if (_e413 == 3i) {
return ((_e391 * 0.3f) + vec3<f32>(0.02f, 0.02f, 0.02f));
}
let _e417 = (*j);
if (_e417 == 4i) {
let _e419 = (*kind);
let _e420 = (_e419 + 2i);
let _e430 = given.uKind[(_e420 - (i32(floor((f32(_e420) / f32(5i)))) * 5i))];
return (_e430 * 0.9f);
}
let _e432 = (*kind);
let _e433 = (_e432 + 3i);
let _e443 = given.uKind[(_e433 - (i32(floor((f32(_e433) / f32(5i)))) * 5i))];
return mix(_e443, _e391, vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e445 = (*j);
if (_e445 == 0i) {
let _e447 = (*b);
let _e449 = table_0[_e447];
param_23 = _e391;
param_24 = 0.9f;
let _e450 = cwRich_f((&param_23), (&param_24));
return (mix(_e449, _e450, vec3<f32>(0.45f, 0.45f, 0.45f)) * 0.97f);
}
let _e453 = (*j);
if (_e453 == 1i) {
return mix(vec3<f32>(0.9f, 0.85f, 0.75f), _e391, vec3<f32>(0.14f, 0.14f, 0.14f));
}
let _e456 = (*j);
if (_e456 == 2i) {
let _e458 = (*b);
let _e459 = (_e458 + 6i);
let _e468 = table_0[(_e459 - (i32(floor((f32(_e459) / f32(12i)))) * 12i))];
return mix(_e468, _e391, vec3<f32>(0.1f, 0.1f, 0.1f));
}
let _e470 = (*j);
if (_e470 == 3i) {
return mix(vec3<f32>(0.1f, 0.11f, 0.19f), _e391, vec3<f32>(0.18f, 0.18f, 0.18f));
}
let _e473 = (*j);
if (_e473 == 4i) {
let _e475 = (*b);
let _e476 = (_e475 + 3i);
let _e485 = table_0[(_e476 - (i32(floor((f32(_e476) / f32(12i)))) * 12i))];
return mix(_e485, _e391, vec3<f32>(0.2f, 0.2f, 0.2f));
}
let _e487 = (*b);
let _e488 = (_e487 + 8i);
let _e497 = table_0[(_e488 - (i32(floor((f32(_e488) / f32(12i)))) * 12i))];
return (mix(_e497, _e391, vec3<f32>(0.15f, 0.15f, 0.15f)) * 0.9f);
}
fn cwPatch_f(kind_1: ptr<function, i32>, b_1: ptr<function, i32>, j_1: ptr<function, i32>) -> vec3<f32> {
var param_25: i32;
var param_26: i32;
var param_27: i32;
var param_28: i32;
var param_29: i32;
var param_30: i32;
var phi_4186_: vec3<f32>;
let _e388 = (*kind_1);
param_25 = _e388;
let _e389 = (*b_1);
param_26 = _e389;
let _e390 = (*j_1);
param_27 = _e390;
let _e391 = cwPaint_f((&param_25), (&param_26), (&param_27));
let _e392 = cwWorld;
if (_e392 > 0f) {
let _e394 = (*kind_1);
param_28 = _e394;
param_29 = -1i;
let _e395 = (*j_1);
param_30 = _e395;
let _e396 = cwPaint_f((&param_28), (&param_29), (&param_30));
let _e397 = cwWorld;
phi_4186_ = mix(_e391, _e396, vec3(_e397));
} else {
phi_4186_ = _e391;
}
let _e401 = phi_4186_;
return _e401;
}
fn cwLen_f(d: ptr<function, vec2<f32>>) -> f32 {
var z: vec2<f32>;
var z2_: vec2<f32>;
var phi_4184_: f32;
var phi_4185_: f32;
let _e382 = (*d);
let _e383 = length(_e382);
let _e386 = given.uOwn[3i];
phi_4184_ = _e383;
if (_e386 > 0f) {
let _e388 = (*d);
let _e389 = (*d);
let _e390 = (_e388 * _e389);
phi_4184_ = mix(_e383, (sqrt(sqrt((dot(_e390, _e390) + 0.000000001f))) * 1.03f), _e386);
}
let _e398 = phi_4184_;
phi_4185_ = _e398;
if ((_e386 < 0f) && (_e398 > 0.0001f)) {
let _e402 = (*d);
z = (_e402 / vec2(_e398));
let _e406 = z[0u];
let _e407 = z[0u];
let _e410 = z[1u];
let _e411 = z[1u];
let _e414 = z[0u];
let _e416 = z[1u];
z2_ = vec2<f32>(((_e406 * _e407) - (_e410 * _e411)), ((2f * _e414) * _e416));
let _e420 = z2_[0u];
let _e421 = z[0u];
let _e424 = z2_[1u];
let _e425 = z[1u];
let _e427 = ((_e420 * _e421) - (_e424 * _e425));
phi_4185_ = (_e398 * (1f - ((0.17f * _e386) * (((2f * _e427) * _e427) - 1f))));
}
let _e436 = phi_4185_;
return _e436;
}
fn cwWaver_f(d_1: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> vec2<f32> {
var param_31: vec2<f32>;
var param_32: vec2<f32>;
let _e383 = (*d_1);
let _e385 = (*d_1);
let _e388 = given.uOwn[7i];
let _e391 = (*d_1);
let _e393 = (*seed);
param_31 = ((_e391 * 5f) + vec2(_e393));
let _e396 = noise_f((&param_31));
let _e399 = (*d_1);
let _e401 = (*seed);
param_32 = ((_e399 * 17f) + vec2(_e401));
let _e404 = noise_f((&param_32));
return (_e385 * (1f - ((_e388 * smoothstep(0f, 0.12f, length(_e383))) * ((0.3f * (_e396 - 0.5f)) + (0.07f * (_e404 - 0.5f))))));
}
fn cwAt_f(k_1: ptr<function, i32>) -> vec3<f32> {
let _e380 = (*k_1);
let _e382 = cwW[_e380];
return _e382;
}
fn cwDiscs_f(p_4: ptr<function, vec2<f32>>, brush_1: ptr<function, vec3<f32>>, edge_1: ptr<function, f32>) -> vec3<f32> {
var at: vec3<f32>;
var param_33: i32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: vec2<f32>;
var ao: vec2<f32>;
var param_37: i32;
var ab: vec2<f32>;
var ato: vec3<f32>;
var param_38: i32;
var d_2: vec2<f32>;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: i32;
var param_45: i32;
var param_46: i32;
var param_47: i32;
var param_48: i32;
var param_49: i32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: vec3<f32>;
var param_62: vec4<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var phi_4212_: i32;
var phi_4189_: i32;
var phi_4188_: i32;
var phi_4310_: vec2<f32>;
var phi_4319_: i32;
var phi_4321_: i32;
var phi_4318_: i32;
var phi_4320_: i32;
var phi_4317_: i32;
var local: i32;
var local_1: i32;
var local_2: i32;
var local_3: i32;
var local_4: i32;
var local_5: i32;
var phi_4191_: f32;
var phi_1150_: bool;
var phi_4195_: f32;
var phi_1167_: bool;
var phi_4217_: f32;
var local_6: i32;
var phi_4201_: f32;
var phi_4202_: f32;
var local_7: i32;
var local_8: i32;
var local_9: i32;
var phi_4220_: i32;
var phi_4219_: i32;
var local_10: i32;
var phi_4223_: f32;
var phi_4225_: f32;
var local_11: i32;
var local_12: i32;
var phi_1373_: bool;
var phi_1404_: bool;
var phi_4233_: f32;
var phi_4237_: f32;
var phi_4238_: f32;
var local_13: i32;
var local_14: i32;
var local_15: i32;
var local_16: i32;
var local_17: i32;
var phi_4263_: vec3<f32>;
var phi_4258_: f32;
var phi_4264_: f32;
var phi_4282_: vec3<f32>;
var local_18: i32;
var phi_4277_: f32;
var local_19: i32;
var phi_4279_: vec3<f32>;
var phi_4290_: vec3<f32>;
var local_20: i32;
var phi_4291_: vec3<f32>;
var local_21: i32;
var local_22: i32;
(*edge_1) = 1f;
phi_4212_ = 0i;
phi_4189_ = 7i;
phi_4188_ = 0i;
loop {
let _e427 = phi_4212_;
let _e429 = phi_4189_;
let _e431 = phi_4188_;
local = _e429;
local_1 = _e429;
local_2 = _e429;
local_3 = _e429;
local_4 = _e429;
local_5 = _e429;
local_6 = _e429;
local_7 = _e429;
local_8 = _e429;
local_9 = _e427;
local_21 = _e427;
local_22 = _e427;
local_10 = _e427;
local_11 = _e429;
local_12 = _e429;
local_13 = _e429;
local_14 = _e429;
local_15 = _e427;
local_16 = _e429;
local_17 = _e429;
local_18 = _e429;
local_19 = _e429;
local_20 = _e429;
if (_e431 < 7i) {
param_33 = _e431;
let _e433 = cwAt_f((&param_33));
at = _e433;
let _e434 = (*p_4);
let _e435 = _e433.xy;
let _e436 = (_e434 - _e435);
let _e439 = given.uOwn[7i];
phi_4310_ = _e436;
if (_e439 < 0f) {
param_34 = _e436;
param_35 = (f32(_e431) * 7f);
let _e443 = cwWaver_f((&param_34), (&param_35));
phi_4310_ = _e443;
}
let _e445 = phi_4310_;
let _e447 = at[2u];
param_36 = _e445;
let _e448 = cwLen_f((&param_36));
let _e449 = (_e447 - _e448);
let _e450 = (*edge_1);
(*edge_1) = min(_e450, abs(_e449));
if (_e449 < 0f) {
phi_4320_ = _e427;
phi_4317_ = _e429;
continue;
}
let _e454 = (_e429 == 7i);
if (_e454 || (_e431 == 4i)) {
phi_4321_ = (_e427 + select(1i, 0i, _e454));
phi_4318_ = _e431;
} else {
param_37 = _e429;
let _e460 = cwAt_f((&param_37));
let _e461 = _e460.xy;
ao = _e461;
let _e462 = (_e435 - _e461);
ab = _e462;
let _e464 = ab[0u];
let _e466 = (*p_4)[1u];
let _e468 = ao[1u];
let _e472 = ab[1u];
let _e474 = (*p_4)[0u];
let _e476 = ao[0u];
let _e482 = (((_e464 * (_e466 - _e468)) - (_e472 * (_e474 - _e476))) / max(length(_e462), 0.001f));
let _e483 = (*edge_1);
(*edge_1) = min(_e483, abs(_e482));
phi_4319_ = _e429;
if (_e482 > 0f) {
phi_4319_ = _e431;
}
let _e488 = phi_4319_;
phi_4321_ = (_e427 + 1i);
phi_4318_ = _e488;
}
let _e490 = phi_4321_;
let _e492 = phi_4318_;
phi_4320_ = _e490;
phi_4317_ = _e492;
continue;
} else {
break;
}
continuing {
let _e494 = phi_4320_;
let _e496 = phi_4317_;
phi_4212_ = _e494;
phi_4189_ = _e496;
phi_4188_ = (_e431 + 1i);
}
}
let _e499 = local;
param_38 = _e499;
let _e500 = cwAt_f((&param_38));
ato = _e500;
let _e501 = (*p_4);
d_2 = (_e501 - _e500.xy);
let _e506 = given.uOwn[7i];
let _e509 = local_1;
if ((_e506 < 0f) && (_e509 < 7i)) {
let _e513 = local_2;
let _e516 = d_2;
param_39 = _e516;
param_40 = (f32(_e513) * 7f);
let _e517 = cwWaver_f((&param_39), (&param_40));
d_2 = _e517;
}
let _e519 = local_3;
let _e520 = (_e519 == 7i);
let _e522 = local_4;
let _e523 = f32(_e522);
let _e525 = ato[2u];
let _e527 = local_5;
let _e529 = table_1[_e527];
if _e520 {
let _e530 = d_2;
phi_4191_ = length(_e530);
} else {
let _e532 = d_2;
param_41 = _e532;
let _e533 = cwLen_f((&param_41));
phi_4191_ = _e533;
}
let _e535 = phi_4191_;
let _e536 = !(_e520);
phi_1150_ = _e536;
if _e536 {
let _e539 = given.uOwn[2i];
phi_1150_ = (_e539 != 0f);
}
let _e542 = phi_1150_;
phi_4195_ = _e529;
if _e542 {
let _e545 = given.uOwn[2i];
phi_4195_ = max((_e529 * exp2((1.25f * _e545))), 1f);
}
let _e551 = phi_4195_;
phi_1167_ = _e520;
if _e520 {
let _e554 = given.uOwn[2i];
phi_1167_ = (_e554 < 0f);
}
let _e557 = phi_1167_;
phi_4217_ = _e551;
if _e557 {
let _e560 = given.uOwn[2i];
phi_4217_ = (_e551 * exp2((0.8f * _e560)));
}
let _e565 = phi_4217_;
let _e571 = select(-1f, 1f, ((_e523 - (floor((_e523 / 2f)) * 2f)) < 0.5f));
if _e520 {
phi_4202_ = 0f;
} else {
let _e580 = given.uTime;
let _e586 = local_6;
if (_e586 == 0i) {
let _e589 = given.uLoop;
phi_4201_ = (0.11f * sin((6.2831855f * _e589)));
} else {
phi_4201_ = 0f;
}
let _e594 = phi_4201_;
phi_4202_ = ((((((_e571 * (0.003f + (0.0008f * _e523))) * (1f + (9f * max(_e506, 0f)))) * _e580) + (_e523 * 0.83f)) + 0.3f) + _e594);
}
let _e597 = phi_4202_;
let _e599 = local_7;
if (_e536 && (_e599 != 4i)) {
let _e603 = local_8;
let _e605 = table_2[_e603];
let _e607 = (_e605 + (_e597 * 0.35f));
let _e609 = d_2[0u];
let _e613 = d_2[1u];
let _e616 = ((_e609 * sin(_e607)) - (_e613 * cos(_e607)));
let _e617 = (*edge_1);
let _e621 = given.uOwn[6i];
(*edge_1) = min(_e617, (abs(_e616) + (0.5f * max(-(_e621), 0f))));
let _e981 = local_21;
phi_4220_ = _e981;
if (_e616 > 0f) {
let _e629 = local_9;
phi_4220_ = (_e629 + 1i);
}
let _e632 = phi_4220_;
phi_4219_ = _e632;
} else {
let _e984 = local_22;
phi_4219_ = _e984;
}
let _e634 = phi_4219_;
if _e520 {
phi_4223_ = 0f;
} else {
let _e648 = given.uOwn[6i];
let _e652 = local_10;
phi_4223_ = ((0.5f * f32((_e634 - (i32(floor((f32(_e634) / f32(2i)))) * 2i)))) + ((0.5f * min(_e648, 0f)) * f32((_e634 - _e652))));
}
let _e658 = phi_4223_;
let _e659 = (((_e535 / _e525) * _e565) + _e658);
let _e663 = ((5f * _e659) + ((_e523 * 2f) + 0.5f));
let _e667 = (_e659 + (0.12f * (1f + sin(_e663))));
let _e673 = floor(_e667);
let _e674 = (_e667 - _e673);
let _e675 = (*edge_1);
if ((_e674 > 0.5f) || (_e673 < 0.5f)) {
phi_4225_ = (1f - _e674);
} else {
phi_4225_ = _e674;
}
let _e681 = phi_4225_;
(*edge_1) = min(_e675, (_e681 / (((1f + (0.6f * cos(_e663))) * _e565) / _e525)));
param_42 = vec2<f32>(_e673, (_e523 * 7.3f));
let _e686 = hash21_f((&param_42));
let _e688 = local_11;
let _e691 = ((_e688 == 4i) && (_e673 == 1f));
phi_1373_ = _e691;
if !(_e691) {
let _e694 = local_12;
phi_1373_ = ((_e694 == 0i) && (_e673 == 4f));
}
let _e699 = phi_1373_;
let _e700 = select(0f, 1f, _e699);
let _e702 = d_2[1u];
let _e704 = d_2[0u];
let _e713 = cwWorld;
let _e715 = ((_e713 > 0f) && _e536);
phi_1404_ = _e715;
if _e715 {
phi_1404_ = (_e673 == floor((_e565 * 0.55f)));
}
let _e720 = phi_1404_;
phi_4233_ = _e700;
if _e720 {
let _e721 = cwWorld;
phi_4233_ = max(_e700, (_e721 * 0.8f));
}
let _e725 = phi_4233_;
let _e728 = given.uHits;
let _e732 = (((atan2(_e702, (_e704 + 0.000001f)) - _e597) - (((_e686 - 0.5f) * 0.6f) * step(1f, _e673))) - (((_e725 * 1.2f) * _e728) * (1f - _e728)));
phi_4237_ = _e732;
if ((_e506 > 0f) && _e536) {
phi_4237_ = (_e732 - ((((_e571 * _e506) * 2.1f) * _e535) / _e525));
}
let _e741 = phi_4237_;
let _e745 = given.uOwn[6i];
phi_4238_ = select(4f, 10f, _e520);
if ((_e745 > 0f) && _e536) {
phi_4238_ = (4f + (2f * floor(((_e745 * 7f) + 0.5f))));
}
let _e754 = phi_4238_;
let _e755 = (_e741 * 0.15915494f);
let _e756 = (_e755 * _e754);
let _e760 = (_e756 - (floor((_e756 / _e754)) * _e754));
let _e761 = floor(_e760);
let _e762 = (_e760 - _e761);
let _e763 = (*edge_1);
let _e764 = (1f - _e762);
let _e769 = -(_e745);
(*edge_1) = min(_e763, ((((min(_e762, _e764) / _e754) * 6.2831855f) * _e535) + (0.5f * max(_e769, 0f))));
let _e774 = cwBare;
if _e774 {
return vec3<f32>(0f, 0f, 0f);
}
let _e776 = (i32(_e673) * 2i);
let _e780 = ((_e776 + i32(_e761)) + (_e634 * 3i));
let _e787 = (_e780 - (i32(floor((f32(_e780) / f32(6i)))) * 6i));
param_43 = vec2<f32>(((_e673 * 3.1f) + _e523), (_e761 + 5f));
let _e792 = hash21_f((&param_43));
let _e794 = local_13;
let _e796 = table_3[_e794];
param_44 = _e796;
let _e798 = local_14;
let _e800 = table_4[_e798];
param_45 = _e800;
param_46 = _e787;
let _e801 = cwPatch_f((&param_44), (&param_45), (&param_46));
let _e804 = (_e801 * (0.92f + (0.14f * _e792)));
let _e805 = (_e745 < 0f);
phi_4263_ = _e804;
if _e805 {
let _e807 = local_15;
let _e809 = (_e776 + (_e807 * 3i));
let _e818 = local_16;
let _e820 = table_3[_e818];
param_47 = _e820;
let _e822 = local_17;
let _e824 = table_4[_e822];
param_48 = _e824;
param_49 = (_e809 - (i32(floor((f32(_e809) / f32(6i)))) * 6i));
let _e825 = cwPatch_f((&param_47), (&param_48), (&param_49));
param_50 = (_e673 + (_e523 * 3f));
let _e828 = hash11_f((&param_50));
phi_4263_ = mix(_e804, (_e825 * (0.92f + (0.14f * _e828))), vec3(_e769));
}
let _e835 = phi_4263_;
if (_e792 > 0.5f) {
phi_4258_ = _e762;
} else {
phi_4258_ = _e764;
}
let _e838 = phi_4258_;
phi_4264_ = _e838;
if _e805 {
phi_4264_ = mix(_e838, (0.25f + (0.5f * abs((fract((_e755 + _e686)) - 0.5f)))), _e769);
}
let _e847 = phi_4264_;
let _e855 = mix(_e835, mix(vec3<f32>(0.86f, 0.8f, 0.69f), _e835.yzx, vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(((select(0.34f, 0.14f, (_e787 == 3i)) * _e847) * _e847)));
phi_4282_ = _e855;
if _e520 {
let _e858 = given.uKind[2i];
let _e861 = cwWorld;
let _e865 = cwWorld;
phi_4282_ = mix(_e855, mix(vec3<f32>(0.74f, 0.69f, 0.6f), ((_e858 * 0.75f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((0.8f * _e861))), vec3((0.6f + (0.25f * _e865))));
}
let _e871 = phi_4282_;
let _e873 = ((_e673 + 0.5f) / _e565);
param_51 = _e873;
let _e875 = local_18;
let _e877 = cwLv[_e875];
param_52 = _e877;
param_53 = _e673;
let _e878 = cwLight_f((&param_51), (&param_52), (&param_53));
if _e520 {
phi_4277_ = (_e878 * 0.35f);
} else {
phi_4277_ = _e878;
}
let _e881 = phi_4277_;
cwA = _e881;
if _e520 {
let _e884 = given.uKind[2i];
phi_4279_ = (_e884 * 0.5f);
} else {
let _e887 = local_19;
let _e889 = table_3[_e887];
let _e892 = given.uKind[_e889];
phi_4279_ = _e892;
}
let _e894 = phi_4279_;
cwHue = _e894;
param_54 = _e871;
param_55 = _e878;
let _e895 = cwSound_f((&param_54), (&param_55));
phi_4290_ = _e895;
if _e536 {
param_56 = _e895;
param_57 = _e873;
let _e896 = cwLv[_e875];
param_58 = _e896;
param_59 = _e878;
let _e897 = cwBand_f((&param_56), (&param_57), (&param_58), (&param_59));
phi_4290_ = _e897;
}
let _e899 = phi_4290_;
let _e901 = local_20;
phi_4291_ = _e899;
if (_e901 == 0i) {
param_60 = vec2<f32>(fract(_e755), (0.95f - ((0.9f * _e535) / _e525)));
let _e908 = piece_f((&param_60));
param_61 = _e899;
param_62 = _e908;
let _e909 = cwPiece_f((&param_61), (&param_62));
phi_4291_ = mix(_e899, _e909, vec3<f32>(0.7f, 0.7f, 0.7f));
}
let _e912 = phi_4291_;
let _e915 = given.uKind[4i];
param_63 = _e915;
param_64 = 1.2f;
let _e916 = cwRich_f((&param_63), (&param_64));
let _e918 = ((_e916 * 1.05f) + vec3<f32>(0.04f, 0.04f, 0.04f));
let _e926 = given.uCue;
let _e931 = fract((((((_e761 + 0.5f) / _e754) + _e926) + 0.5f) + (_e523 * 0.21f)));
(*brush_1) = vec3<f32>(_e535, (((_e762 * 6.2831855f) / _e754) * max(_e535, 0.05f)), (((_e761 * 3.7f) + (_e673 * 11.3f)) + (_e523 * 23f)));
return mix(mix(_e912, _e918, vec3(((_e725 * _e728) * 0.75f))), _e918, vec3((((0.75f * _e926) * exp((((0.5f - _e931) * (_e931 - 0.5f)) * 70f))) * select(1f, 0f, _e520))));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e380 = (*a_2);
let _e381 = cos(_e380);
let _e382 = (*a_2);
let _e383 = sin(_e382);
return mat2x2<f32>(vec2<f32>(_e381, -(_e383)), vec2<f32>(_e383, _e381));
}
fn cwHalf_f(p_5: ptr<function, vec2<f32>>, brush_2: ptr<function, vec3<f32>>, edge_2: ptr<function, f32>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_65: f32;
var param_66: f32;
var e: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: i32;
var param_78: i32;
var param_79: i32;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: vec3<f32>;
var param_88: vec4<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var phi_4323_: f32;
var phi_4339_: f32;
var phi_4326_: f32;
var phi_4325_: i32;
var phi_4324_: i32;
var local_23: i32;
var local_24: i32;
var local_25: f32;
var local_26: f32;
var local_27: i32;
var phi_2032_: bool;
var phi_4330_: bool;
var phi_4354_: f32;
var phi_4344_: f32;
var phi_4340_: f32;
var phi_4346_: f32;
var phi_4348_: f32;
var local_28: i32;
var local_29: i32;
var phi_4367_: f32;
var phi_2267_: bool;
var phi_4377_: f32;
var phi_4379_: f32;
var phi_4381_: f32;
var phi_4409_: f32;
var phi_4408_: f32;
var phi_4395_: f32;
var local_30: i32;
var phi_4462_: f32;
var local_31: i32;
var local_32: i32;
var local_33: i32;
var phi_4454_: vec3<f32>;
var phi_4412_: i32;
var local_34: i32;
var local_35: i32;
var phi_4413_: f32;
var phi_4414_: f32;
var phi_4415_: f32;
var phi_4435_: f32;
var local_36: i32;
var phi_4424_: vec3<f32>;
var phi_4425_: vec3<f32>;
var phi_4430_: vec3<f32>;
var phi_4479_: vec3<f32>;
var phi_4471_: f32;
var local_37: i32;
var phi_4481_: f32;
var phi_4482_: vec3<f32>;
var local_38: f32;
var local_39: i32;
var local_40: f32;
let _e418 = given.uOwn[1i];
let _e424 = given.uOwn[0i];
if (_e424 == 0f) {
phi_4323_ = 1f;
} else {
phi_4323_ = exp2((-0.9f * _e424));
}
let _e429 = phi_4323_;
param_65 = 0.2f;
let _e430 = rot_f((&param_65));
let _e431 = (*p_5);
q_1 = (_e430 * _e431);
if (_e418 != 0f) {
param_66 = (0.2f * (1f - abs(_e418)));
let _e434 = rot_f((&param_66));
let _e435 = (*p_5);
q_1 = (_e434 * _e435);
}
if (_e424 != 0f) {
let _e438 = q_1;
q_1 = (_e438 / vec2(_e429));
}
let _e441 = max(_e418, 0f);
let _e443 = max(-(_e418), 0f);
phi_4339_ = 0f;
if (_e441 > 0f) {
let _e445 = (0.62f / _e441);
let _e446 = (_e445 - 0.62f);
let _e447 = (*p_5);
let _e451 = ((_e447 / vec2(_e429)) + vec2<f32>(0f, _e446));
e = _e451;
let _e454 = e[0u];
let _e456 = e[1u];
q_1 = vec2<f32>((atan2(_e454, (_e456 + 0.000001f)) * (_e445 + -0.01999998f)), ((length(_e451) - _e446) - (0.6f * (1f - _e441))));
let _e466 = smoothstep(0.85f, 1f, _e441);
let _e468 = q_1[1u];
let _e469 = q_1[1u];
q_1[1u] = mix(_e468, (_e469 - 0.5f), _e466);
phi_4339_ = _e466;
}
let _e473 = phi_4339_;
let _e476 = given.uOwn[7i];
if (_e476 < 0f) {
let _e479 = q_1;
param_67 = (_e479 * 4f);
let _e481 = noise_f((&param_67));
let _e482 = q_1;
param_68 = ((_e482 * 4f) + vec2<f32>(40f, 40f));
let _e485 = noise_f((&param_68));
let _e490 = q_1;
param_69 = (_e490 * 19f);
let _e492 = noise_f((&param_69));
let _e493 = q_1;
param_70 = ((_e493 * 19f) + vec2<f32>(40f, 40f));
let _e496 = noise_f((&param_70));
let _e501 = q_1;
q_1 = (_e501 + (((vec2<f32>(_e481, _e485) - vec2<f32>(0.5f, 0.5f)) * (_e476 * 0.13f)) + ((vec2<f32>(_e492, _e496) - vec2<f32>(0.5f, 0.5f)) * (_e476 * 0.02f))));
}
let _e504 = q_1[1u];
let _e505 = (_e504 + 0.6f);
let _e507 = floor((_e505 * 0.8f));
phi_4326_ = (_e505 - (_e507 * 1.25f));
phi_4325_ = 0i;
phi_4324_ = 0i;
loop {
let _e511 = phi_4326_;
let _e513 = phi_4325_;
let _e515 = phi_4324_;
local_23 = _e513;
local_24 = _e513;
local_25 = _e511;
local_26 = _e511;
local_27 = _e513;
local_40 = _e511;
local_28 = _e513;
local_29 = _e513;
local_30 = _e513;
local_31 = _e513;
local_32 = _e513;
local_33 = _e513;
local_34 = _e513;
local_35 = _e513;
local_36 = _e513;
local_37 = _e513;
if (_e515 < 4i) {
let _e518 = table_5[_e513];
let _e519 = mix(_e518, 0.25f, _e443);
if (_e511 < _e519) {
break;
}
local_38 = (_e511 - _e519);
local_39 = (_e513 + 1i);
continue;
} else {
break;
}
continuing {
let _e1023 = local_38;
phi_4326_ = _e1023;
let _e1026 = local_39;
phi_4325_ = _e1026;
phi_4324_ = (_e515 + 1i);
}
}
let _e525 = local_23;
let _e526 = f32(_e525);
let _e528 = local_24;
let _e530 = table_5[_e528];
let _e531 = mix(_e530, 0.25f, _e443);
let _e533 = local_25;
let _e536 = local_26;
let _e537 = (_e531 - _e536);
(*edge_2) = min(abs(_e533), abs(_e537));
let _e541 = local_27;
let _e548 = (_e541 - (i32(floor((f32(_e541) / f32(2i)))) * 2i));
let _e549 = (_e548 == 1i);
let _e550 = (_e443 > 0.5f);
phi_2032_ = _e550;
if _e550 {
phi_2032_ = ((_e507 - (floor((_e507 / 2f)) * 2f)) > 0.5f);
}
let _e557 = phi_2032_;
phi_4330_ = _e549;
if _e557 {
phi_4330_ = !(_e549);
}
let _e560 = phi_4330_;
let _e1037 = local_40;
phi_4354_ = _e1037;
if _e560 {
phi_4354_ = _e537;
}
let _e562 = phi_4354_;
phi_4344_ = 1f;
if (_e473 > 0f) {
let _e565 = (1.88495f / _e531);
let _e568 = max(floor((_e565 + 0.5f)), 3f);
let _e572 = q_1[0u];
q_1[0u] = (_e572 * mix(1f, (_e568 / _e565), _e473));
phi_4344_ = _e568;
}
let _e575 = phi_4344_;
let _e577 = q_1[0u];
let _e578 = (_e526 * 0.37f);
let _e580 = (_e507 * 0.5f);
let _e583 = given.uTime;
let _e591 = given.uLoop;
let _e597 = ((((_e577 + _e578) + _e580) + (0.03f * sin(((_e583 * 0.021f) + (_e526 * 1.9f))))) + (0.015f * sin(((6.2831855f * _e591) + (_e526 * 2.6f)))));
phi_4340_ = _e597;
if (_e443 > 0f) {
phi_4340_ = (_e597 + (_e443 * (((floor(((((_e507 * 5f) + _e526) + 0.5f) * 0.5f)) * 0.25f) - _e578) - _e580)));
}
let _e610 = phi_4340_;
let _e613 = floor((_e610 / (2f * _e531)));
let _e617 = (_e610 - (((_e613 + 0.5f) * 2f) * _e531));
phi_4346_ = _e613;
if (_e473 > 0.99f) {
phi_4346_ = (_e613 - (floor((_e613 / _e575)) * _e575));
}
let _e624 = phi_4346_;
let _e625 = q_1[0u];
let _e630 = ((_e526 + (_e507 * 7f)) + 2f);
param_71 = vec2<f32>((_e624 + 11f), _e630);
let _e632 = hash21_f((&param_71));
let _e634 = select(-1f, 1f, (_e617 > 0f));
let _e637 = given.uOwn[6i];
let _e643 = (_e632 < ((0.42f - (0.4f * _e637)) - (0.2f * min(_e637, 0f))));
let _e647 = (0.76f + (0.3f * max(-(_e637), 0f)));
let _e648 = (_e632 > _e647);
param_72 = vec2<f32>(((_e624 + _e634) + 11f), _e630);
let _e652 = hash21_f((&param_72));
if (_e648 || (_e652 > _e647)) {
let _e655 = (*edge_2);
(*edge_2) = min(_e655, (_e531 - abs(_e617)));
}
phi_4348_ = _e617;
if _e648 {
phi_4348_ = (_e634 * (_e531 - abs(_e617)));
}
let _e663 = phi_4348_;
param_73 = vec2<f32>(_e663, _e562);
let _e665 = cwLen_f((&param_73));
let _e667 = local_28;
let _e670 = local_29;
let _e671 = (_e670 == 2i);
let _e673 = select(3f, 4f, ((_e667 == 0i) || _e671));
let _e676 = given.uOwn[2i];
phi_4367_ = _e673;
if (_e676 != 0f) {
phi_4367_ = max(floor(((_e673 * exp2((1.25f * _e676))) + 0.5f)), 1f);
}
let _e685 = phi_4367_;
let _e686 = (_e665 > _e531);
let _e687 = !(_e643);
phi_2267_ = _e687;
if _e687 {
phi_2267_ = !((_e686 && !(_e648)));
}
let _e692 = phi_2267_;
if _e692 {
let _e693 = (*edge_2);
(*edge_2) = min(_e693, abs(_e663));
}
let _e696 = (*edge_2);
(*edge_2) = min(_e696, abs((_e665 - _e531)));
let _e700 = (_e526 * 2f);
let _e701 = (_e665 / _e531);
let _e702 = (_e701 * _e685);
let _e704 = !(_e686);
phi_4377_ = _e702;
if ((_e476 > 0f) && _e704) {
let _e707 = atan2(_e562, (_e663 + 0.000001f));
phi_4377_ = (_e702 + ((_e476 * (((_e707 * 0.5092958f) - 0.8f) + (0.4f * sin((((_e583 * 0.11f) + _e624) + _e526))))) * smoothstep(0f, 0.3f, _e701)));
}
let _e722 = phi_4377_;
let _e731 = (_e722 + (0.12f * (sin(((4f * _e722) + _e700)) - sin(((4f * _e685) + _e700)))));
if _e686 {
phi_4379_ = 9f;
} else {
phi_4379_ = clamp(floor(_e731), 0f, (_e685 - 1f));
}
let _e736 = phi_4379_;
let _e737 = (_e731 - _e736);
if _e704 {
let _e738 = (*edge_2);
if ((_e737 > 0.5f) || (_e736 < 0.5f)) {
phi_4381_ = (1f - _e737);
} else {
phi_4381_ = _e737;
}
let _e744 = phi_4381_;
(*edge_2) = min(_e738, ((_e744 * _e531) / (_e685 * (1f + (0.48f * cos(((((4f * _e665) / _e531) * _e685) + _e700)))))));
}
let _e757 = atan2(_e562, (_e663 + 0.000001f));
let _e758 = (_e757 * 0.31830987f);
phi_4408_ = 0f;
if ((_e637 > 0f) && _e704) {
let _e764 = (2f * floor(((_e637 * 5f) + 0.5f)));
phi_4409_ = 0f;
if (_e764 > 0.5f) {
let _e770 = ((_e758 + (((_e476 * 0.35f) * _e665) / _e531)) * _e764);
let _e771 = floor(_e770);
let _e772 = (_e770 - _e771);
let _e773 = (*edge_2);
(*edge_2) = min(_e773, (((min(_e772, (1f - _e772)) / _e764) * 3.1415927f) * _e665));
phi_4409_ = _e771;
}
let _e781 = phi_4409_;
phi_4408_ = _e781;
}
let _e783 = phi_4408_;
let _e784 = cwBare;
if _e784 {
return vec3<f32>(0f, 0f, 0f);
}
if _e686 {
phi_4395_ = 1f;
} else {
phi_4395_ = ((_e736 + 0.5f) / _e685);
}
let _e788 = phi_4395_;
param_74 = _e788;
let _e790 = local_30;
let _e792 = cwLv[_e790];
param_75 = _e792;
param_76 = _e736;
let _e793 = cwLight_f((&param_74), (&param_75), (&param_76));
phi_4462_ = _e793;
if _e648 {
let _e795 = given.uKeys;
phi_4462_ = max(_e793, (0.85f * _e795));
}
let _e799 = phi_4462_;
if _e686 {
let _e801 = local_31;
let _e803 = table_6[_e801];
if (_e548 == 0i) {
let _e807 = local_32;
let _e809 = given.uKind[_e807];
phi_4454_ = (((_e809 * _e809) * 0.45f) + vec3<f32>(0.03f, 0.03f, 0.03f));
} else {
let _e815 = local_33;
let _e817 = given.uKind[_e815];
phi_4454_ = mix(vec3<f32>(0.84f, 0.78f, 0.68f), _e817, vec3<f32>(0.3f, 0.3f, 0.3f));
}
let _e820 = phi_4454_;
let _e821 = cwWorld;
(*brush_2) = vec3<f32>(_e562, _e610, _e526);
phi_4479_ = mix(_e803, _e820, vec3(_e821));
} else {
let _e826 = ((_e634 > 0f) && _e687);
let _e827 = i32(_e736);
let _e833 = (_e632 * 5f);
let _e843 = (((((_e827 * 2i) + (_e827 / 2i)) + select(0i, 3i, _e826)) + (i32(_e833) * 2i)) + (i32((_e783 - (floor((_e783 / 2f)) * 2f))) * 3i));
let _e850 = (_e843 - (i32(floor((f32(_e843) / f32(6i)))) * 6i));
phi_4412_ = _e850;
if (_e850 < 0i) {
phi_4412_ = (_e850 + 6i);
}
let _e854 = phi_4412_;
let _e856 = local_34;
let _e858 = table_7[_e856];
let _e860 = i32((_e632 * 17f));
let _e868 = (_e858 + (_e860 - (i32(floor((f32(_e860) / f32(3i)))) * 3i)));
let _e875 = (_e868 - (i32(floor((f32(_e868) / f32(12i)))) * 12i));
let _e877 = local_35;
param_77 = _e877;
param_78 = _e875;
param_79 = _e854;
let _e878 = cwPatch_f((&param_77), (&param_78), (&param_79));
if _e643 {
phi_4414_ = _e758;
} else {
if _e826 {
phi_4413_ = (1f - (_e757 * 0.63661975f));
} else {
phi_4413_ = (2f - (_e757 * 0.63661975f));
}
let _e884 = phi_4413_;
phi_4414_ = _e884;
}
let _e886 = phi_4414_;
if _e648 {
phi_4415_ = (1f - abs(_e886));
} else {
phi_4415_ = abs(_e886);
}
let _e891 = phi_4415_;
let _e892 = clamp(_e891, 0f, 1f);
phi_4435_ = _e892;
if (fract((_e632 * 31f)) > 0.5f) {
phi_4435_ = (1f - _e892);
}
let _e898 = phi_4435_;
if (_e854 == 3i) {
let _e902 = local_36;
let _e904 = given.uKind[_e902];
phi_4430_ = mix(_e878, _e904, vec3<f32>(0.5f, 0.5f, 0.5f));
} else {
if (_e854 == 1i) {
let _e907 = (_e875 + 11i);
let _e916 = table_0[(_e907 - (i32(floor((f32(_e907) / f32(12i)))) * 12i))];
phi_4425_ = mix(_e878, _e916, vec3<f32>(0.6f, 0.6f, 0.6f));
} else {
if ((_e833 - floor(_e833)) > 0.4f) {
phi_4424_ = mix(_e878, vec3<f32>(0.92f, 0.86f, 0.75f), vec3<f32>(0.62f, 0.62f, 0.62f));
} else {
let _e923 = ((_e875 + _e854) + 4i);
let _e932 = table_0[(_e923 - (i32(floor((f32(_e923) / f32(12i)))) * 12i))];
phi_4424_ = mix(_e878, (_e932 * 0.7f), vec3<f32>(0.6f, 0.6f, 0.6f));
}
let _e936 = phi_4424_;
phi_4425_ = _e936;
}
let _e938 = phi_4425_;
phi_4430_ = _e938;
}
let _e940 = phi_4430_;
(*brush_2) = vec3<f32>(_e665, (_e757 * _e665), ((((_e624 * 3.7f) + (_e736 * 11.3f)) + (_e526 * 23f)) + select(0f, 5f, _e826)));
phi_4479_ = mix(_e878, _e940, vec3(smoothstep(0.1f, 1f, _e898)));
}
let _e954 = phi_4479_;
if _e686 {
phi_4471_ = (0.25f * _e799);
} else {
phi_4471_ = _e799;
}
let _e957 = phi_4471_;
cwA = _e957;
let _e960 = local_37;
let _e962 = given.uKind[_e960];
cwHue = (_e962 * select(1f, 0.4f, _e686));
param_80 = _e954;
param_81 = _e799;
let _e965 = cwSound_f((&param_80), (&param_81));
phi_4482_ = _e965;
if _e704 {
param_82 = _e965;
param_83 = _e788;
let _e966 = cwLv[_e790];
param_84 = _e966;
param_85 = _e799;
let _e967 = cwBand_f((&param_82), (&param_83), (&param_84), (&param_85));
let _e969 = (*p_5)[0u];
let _e973 = (*p_5)[1u];
param_86 = vec2<f32>(((_e969 * 0.56179774f) + 0.5f), (0.5f - _e973));
let _e976 = piece_f((&param_86));
param_87 = _e967;
param_88 = _e976;
let _e977 = cwPiece_f((&param_87), (&param_88));
let _e980 = given.uKind[4i];
param_89 = _e980;
param_90 = 1.2f;
let _e981 = cwRich_f((&param_89), (&param_90));
let _e983 = ((_e981 * 1.05f) + vec3<f32>(0.04f, 0.04f, 0.04f));
let _e984 = (*p_5)[0u];
let _e987 = given.uHits;
let _e989 = ((_e984 - 0.5f) + (0.8f * _e987));
if (_e671 && (_e736 == 1f)) {
phi_4481_ = ((0.85f * _e987) * exp(((-(_e989) * _e989) * 14f)));
} else {
phi_4481_ = 0f;
}
let _e999 = phi_4481_;
let _e1006 = given.uCue;
let _e1008 = ((((_e625 - _e617) + (0.35f * _e788)) - 1.2f) + (1.9f * _e1006));
phi_4482_ = mix(mix(_e977, _e983, vec3(_e999)), _e983, vec3(((0.75f * _e1006) * exp(((-(_e1008) * _e1008) * 12f)))));
}
let _e1018 = phi_4482_;
return _e1018;
}
fn cwSet_f(k_2: ptr<function, i32>) -> vec3<f32> {
var w: vec3<f32>;
var phi_4183_: f32;
let _e384 = (*k_2);
let _e386 = table_8[_e384];
w = _e386;
let _e387 = (*k_2);
if (_e387 == 7i) {
let _e389 = w;
return _e389;
}
let _e392 = given.uOwn[1i];
if (_e392 > 0f) {
let _e394 = w;
let _e395 = (*k_2);
let _e397 = table_9[_e395];
w = mix(_e394, _e397, vec3(_e392));
}
if (_e392 < 0f) {
let _e401 = w;
let _e402 = (*k_2);
let _e404 = table_10[_e402];
w = mix(_e401, _e404, vec3(-(_e392)));
}
let _e410 = given.uOwn[0i];
if (_e410 > 0f) {
phi_4183_ = exp2((-0.95f * _e410));
} else {
phi_4183_ = (1f - ((0.7f * _e410) * (1f - (0.45f * abs(_e392)))));
}
let _e421 = phi_4183_;
let _e423 = w[2u];
w[2u] = (_e423 * _e421);
let _e425 = w;
return _e425;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: i32;
var brush_3: vec3<f32>;
var param_94: vec2<f32>;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: vec2<f32>;
var param_98: vec3<f32>;
var param_99: f32;
var a_3: vec2<f32>;
var e_1: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: vec2<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: vec2<f32>;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var thread: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: vec3<f32>;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var phi_4483_: i32;
var phi_4485_: f32;
var phi_4484_: vec3<f32>;
var phi_3559_: bool;
var phi_4492_: vec3<f32>;
let _e420 = given.uDrone;
let _e422 = given.uPad;
let _e424 = given.uTexture;
let _e426 = given.uPhrase;
let _e428 = given.uHits;
let _e430 = given.uKeys;
let _e432 = given.uMic;
let _e434 = given.uLevel;
cwLv = array<f32, 8>(_e420, _e422, _e424, _e426, _e428, _e430, _e432, (0.3f * smoothstep(0.35f, 0.9f, _e434)));
let _e440 = given.uRes[1u];
let _e441 = (1f / _e440);
let _e444 = given.uOwn[0i];
let _e447 = given.uOwn[1i];
let _e450 = given.uOwn[2i];
let _e453 = given.uOwn[3i];
let _e454 = vec4<f32>(_e444, _e447, _e450, _e453);
let _e457 = given.uOwn[4i];
let _e460 = given.uOwn[5i];
let _e463 = given.uOwn[6i];
let _e466 = given.uOwn[7i];
let _e467 = vec4<f32>(_e457, _e460, _e463, _e466);
cwWorld = clamp((2f * (dot(_e454, _e454) + dot(_e467, _e467))), 0f, 1f);
let _e473 = (*p_6);
let _e474 = (*p_6);
param_91 = (_e474 * 11f);
let _e476 = noise_f((&param_91));
let _e477 = (*p_6);
param_92 = ((_e477 * 11f) + vec2<f32>(40f, 40f));
let _e480 = noise_f((&param_92));
let _e484 = (_e473 + ((vec2<f32>(_e476, _e480) - vec2<f32>(0.5f, 0.5f)) * 0.005f));
let _e486 = given.uVar;
if (_e486 < 0.5f) {
phi_4483_ = 0i;
loop {
let _e489 = phi_4483_;
if (_e489 < 8i) {
param_93 = _e489;
let _e491 = cwSet_f((&param_93));
cwW[_e489] = _e491;
continue;
} else {
break;
}
continuing {
phi_4483_ = (_e489 + 1i);
}
}
}
cwSlope = vec2<f32>(0f, 0f);
let _e494 = (_e486 > 0.5f);
if _e494 {
param_94 = _e484;
let _e495 = cwHalf_f((&param_94), (&param_95), (&param_96));
let _e496 = param_95;
brush_3 = _e496;
let _e497 = param_96;
phi_4485_ = _e497;
phi_4484_ = _e495;
} else {
param_97 = _e484;
let _e498 = cwDiscs_f((&param_97), (&param_98), (&param_99));
let _e499 = param_98;
brush_3 = _e499;
let _e500 = param_99;
phi_4485_ = _e500;
phi_4484_ = _e498;
}
let _e502 = phi_4485_;
let _e504 = phi_4484_;
if ((_e457 < 0f) && (_e502 < 0.036f)) {
let _e510 = vec2<f32>(max((1.2f / _e440), 0.0025f), 0f);
a_3 = _e510;
cwBare = true;
if _e494 {
param_100 = (_e484 + _e510);
let _e512 = cwHalf_f((&param_100), (&param_101), (&param_102));
let _e513 = param_102;
e_1[0u] = _e513;
param_103 = (_e484 + _e510.yx);
let _e517 = cwHalf_f((&param_103), (&param_104), (&param_105));
let _e518 = param_105;
e_1[1u] = _e518;
} else {
param_106 = (_e484 + _e510);
let _e521 = cwDiscs_f((&param_106), (&param_107), (&param_108));
let _e522 = param_108;
e_1[0u] = _e522;
param_109 = (_e484 + _e510.yx);
let _e526 = cwDiscs_f((&param_109), (&param_110), (&param_111));
let _e527 = param_111;
e_1[1u] = _e527;
}
let _e529 = e_1;
let _e533 = a_3[0u];
cwSlope = ((_e529 - vec2(_e502)) / vec2(_e533));
cwBare = false;
}
let _e537 = brush_3[1u];
let _e540 = brush_3[2u];
let _e543 = brush_3[0u];
param_112 = vec2<f32>(((_e537 * 14f) + _e540), (_e543 * 9f));
let _e546 = noise_f((&param_112));
let _e548 = brush_3[0u];
brush_3[0u] = (_e548 + (0.006f * _e546));
let _e550 = brush_3[0u];
let _e552 = brush_3[1u];
let _e554 = brush_3[2u];
param_113 = vec2<f32>((_e550 * 210f), ((_e552 * 15f) + _e554));
let _e557 = noise_f((&param_113));
let _e558 = brush_3[0u];
let _e561 = brush_3[1u];
let _e563 = brush_3[2u];
param_114 = vec2<f32>(((_e558 * 60f) + 31f), ((_e561 * 13f) + (_e563 * 1.7f)));
let _e567 = noise_f((&param_114));
let _e568 = brush_3[0u];
let _e570 = brush_3[1u];
let _e573 = brush_3[2u];
param_115 = (vec2<f32>((_e568 * 17f), (_e570 * 9f)) + vec2(_e573));
let _e576 = noise_f((&param_115));
let _e577 = (*p_6);
let _e579 = (*p_6);
param_116 = (_e579.yy * vec2<f32>(30f, 7f));
let _e582 = noise_f((&param_116));
let _e583 = (*p_6);
param_117 = (_e583.xx * vec2<f32>(30f, 7f));
let _e586 = noise_f((&param_117));
thread = ((_e577 * 640f) + (vec2<f32>(_e582, _e586) * 1.6f));
let _e591 = thread[0u];
let _e594 = thread[1u];
let _e599 = ((sin(_e591) * sin(_e594)) * (1f - smoothstep(0.002f, 0.004f, _e441)));
let _e606 = given.uSpace;
let _e610 = smoothstep(0.5f, 1f, ((((0.35f * _e557) + (0.4f * _e567)) + (0.45f * _e576)) + (0.1f * (_e606 - 0.5f))));
let _e617 = given.uTone;
let _e643 = (*p_6);
param_118 = ((_e643 * 9f) + vec2<f32>(3f, 3f));
let _e646 = noise_f((&param_118));
let _e647 = smoothstep(0.3f, 0.95f, _e646);
let _e654 = (0.0022f * _e647);
let _e660 = mix(((mix(_e504, vec3<f32>(0.86f, 0.8f, 0.69f), vec3(((0.14f + (0.16f * _e606)) * _e610))) * ((((1f + ((0.04f + (0.08f * _e617)) * (_e557 - 0.5f))) + (0.12f * (_e567 - 0.5f))) + (0.16f * (_e576 - 0.5f))) + ((0.012f + (0.034f * _e610)) * _e599))) * ((0.94f + (0.12f * _e617)) * (1.03f - (0.12f * exp((_e502 * -110f)))))), mix(vec3<f32>(0.36f, 0.33f, 0.32f), (vec3<f32>(0.86f, 0.8f, 0.69f) * (0.9f + (0.05f * _e599))), vec3(smoothstep(0.1f, 0.8f, _e647))), vec3((1f - smoothstep(_e654, ((1.1f / _e440) + _e654), _e502))));
let _e661 = (_e457 != 0f);
phi_3559_ = _e661;
if !(_e661) {
phi_3559_ = (_e460 != 0f);
}
let _e665 = phi_3559_;
phi_4492_ = _e660;
if _e665 {
param_119 = _e660;
let _e666 = (*p_6);
param_120 = _e666;
param_121 = _e502;
let _e667 = brush_3;
param_122 = _e667;
param_123 = _e567;
param_124 = _e576;
param_125 = _e441;
let _e668 = cwStuff_f((&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125));
phi_4492_ = _e668;
}
let _e670 = phi_4492_;
let _e672 = (*p_6)[0u];
let _e674 = (*p_6)[1u];
return clamp((_e670 * (1.08f - (0.26f * smoothstep(-0.7f, 1.3f, (_e672 - (_e674 * 0.8f)))))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_126: f32;
var phi_4493_: f32;
let _e383 = given.uStand[0u];
param_126 = _e383;
let _e384 = rot_f((&param_126));
let _e385 = (*p_7);
(*p_7) = (_e384 * _e385);
let _e389 = given.uBend[0u];
if (_e389 > 1.5f) {
let _e391 = (6.2831855f / _e389);
let _e392 = (*p_7);
let _e393 = length(_e392);
if (_e393 > 0.00001f) {
let _e396 = (*p_7)[1u];
let _e398 = (*p_7)[0u];
phi_4493_ = atan2(_e396, _e398);
} else {
phi_4493_ = 0f;
}
let _e401 = phi_4493_;
let _e408 = abs(((_e401 - (floor((_e401 / _e391)) * _e391)) - (3.1415927f / _e389)));
(*p_7) = (vec2<f32>(cos(_e408), sin(_e408)) * _e393);
}
let _e415 = given.uBend[1u];
let _e417 = (*p_7);
let _e418 = (*p_7);
let _e423 = (*p_7);
(*p_7) = (_e423 * max(0.2f, (1f + ((0.55f * _e415) * dot(_e417, _e418)))));
let _e427 = given.uBend[2u];
let _e430 = (*p_7)[1u];
let _e433 = given.uTime;
let _e437 = (*p_7)[1u];
let _e445 = (*p_7)[0u];
let _e450 = (*p_7)[0u];
let _e459 = (*p_7);
(*p_7) = (_e459 + (vec2<f32>((sin(((_e430 * 9f) + (_e433 * 0.53f))) + (0.6f * sin(((_e437 * 21f) - (_e433 * 0.71f))))), (sin(((_e445 * 8f) - (_e433 * 0.47f))) + (0.6f * sin(((_e450 * 19f) + (_e433 * 0.67f)))))) * (0.02f * _e427)));
let _e461 = (*p_7);
let _e464 = given.uStand[3u];
let _e468 = given.uStand;
return ((_e461 / vec2(_e464)) + _e468.yz);
}
fn main_1() {
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: vec3<f32>;
var param_130: vec2<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: vec2<f32>;
var phi_4181_: vec2<f32>;
var phi_4182_: vec3<f32>;
cwBare = false;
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
phi_4181_ = _e411;
if _e414 {
param_127 = _e411;
let _e415 = worldStand_f((&param_127));
phi_4181_ = _e415;
}
let _e417 = phi_4181_;
param_128 = _e417;
let _e418 = render_f((&param_128));
let _e419 = max(_e418, vec3<f32>(0f, 0f, 0f));
phi_4182_ = _e419;
if _e414 {
param_129 = _e419;
param_130 = _e406;
let _e420 = worldColour_f((&param_129), (&param_130));
phi_4182_ = _e420;
}
let _e422 = phi_4182_;
param_131 = _e422;
let _e424 = given.uHue;
param_132 = _e424;
let _e425 = hueShift_f((&param_131), (&param_132));
param_133 = _e425;
let _e426 = grade_f((&param_133));
let _e428 = given.uTime;
param_134 = (_e400 + vec2((fract(_e428) * 91.7f)));
let _e433 = hash21_f((&param_134));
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
