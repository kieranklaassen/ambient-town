const table_0: array<vec3<f32>, 9> = array<vec3<f32>, 9>(vec3<f32>(0.76f, 0.67f, 0.52f), vec3<f32>(0.66f, 0.53f, 0.36f), vec3<f32>(0.43f, 0.27f, 0.135f), vec3<f32>(0.21f, 0.105f, 0.05f), vec3<f32>(0.07f, 0.042f, 0.032f), vec3<f32>(0.46f, 0.125f, 0.045f), vec3<f32>(0.05f, 0.085f, 0.2f), vec3<f32>(0.17f, 0.27f, 0.4f), vec3<f32>(0.55f, 0.31f, 0.075f));
const table_1: array<i32, 34> = array<i32, 34>(0i, 55i, 11i, 0i, 99i, 22i, 33i, 0i, 44i, 99i, 66i, 0i, 66i, 60i, 11i, 99i, 55i, 0i, 22i, 55i, 3i, 33i, 99i, 0i, 77i, 0i, 66i, 11i, 99i, 88i, 0i, 55i, 22i, 0i);
struct Kc {
x: f32,
r: f32,
len: f32,
hand: f32,
t: f32,
i: f32,
from_: f32,
main: f32,
code: i32,
}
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
var<private> kcMid: vec2<f32>;
var<private> kcArc: f32;
var<private> kcStep: f32;
var<private> kcGap: f32;
var<private> kcTop: f32;
var<private> kcThick: f32;
var<private> kcRound: f32;
var<private> kcBead: f32;
var<private> kcLamp: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> kcPx: f32;
var<private> kcA: bool;
var<private> kcN: f32;
var<private> kcAmp: f32;
var<private> kcZ: f32;
var<private> kcD: f32;
var<private> kcNo: vec3<f32>;
var<private> kcDim: f32;
var<private> kcPly: f32;
var<private> kcGrain: vec2<f32>;
var<private> kcSz: f32;
var<private> kcKn: vec3<f32>;
var<private> kcLong: bool;
var<private> kcAx: vec2<f32>;
var<private> kcDn: vec2<f32>;
var<private> kcSun: vec3<f32>;
var<private> kcSunC: vec3<f32>;
var<private> kcSunIn: f32;
var<private> kcAirC: vec3<f32>;
var<private> kcFill: vec3<f32>;
var<private> kcNear: f32;
var<private> kcAcc: vec3<f32>;
var<private> kcAl: f32;
var<private> kcFall: vec2<f32>;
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
var phi_5053_: bool;
let _e411 = given.uCalm;
let _e412 = (_e411 <= 0f);
phi_5053_ = _e412;
if _e412 {
let _e414 = given.uPull;
phi_5053_ = (_e414 <= 0f);
}
let _e417 = phi_5053_;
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
var phi_5431_: f32;
var phi_5432_: vec3<f32>;
var phi_5433_: f32;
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
phi_5431_ = _e431;
if (_e434 > 0f) {
let _e436 = (*c_5);
(*c_5) = max((_e436 + vec3((_e434 * (1f - (2f * min(_e431, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e444 = (*c_5);
param_3 = _e444;
let _e445 = worldLight_f((&param_3));
phi_5431_ = _e445;
}
let _e447 = phi_5431_;
let _e449 = given.uToned;
if (_e449 > 0f) {
let _e451 = clamp(_e447, 0f, 1f);
if (_e451 < 0.5f) {
let _e455 = given.uTones[0i];
let _e458 = given.uTones[1i];
phi_5432_ = mix(_e455, _e458, vec3(smoothstep(0f, 0.5f, _e451)));
} else {
let _e464 = given.uTones[1i];
let _e467 = given.uTones[2i];
phi_5432_ = mix(_e464, _e467, vec3(smoothstep(0.5f, 1f, _e451)));
}
let _e472 = phi_5432_;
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
phi_5433_ = mix(1f, (1f - _e497), -(_e499));
} else {
phi_5433_ = mix(1f, _e497, _e499);
}
let _e506 = phi_5433_;
let _e507 = (*c_5);
let _e509 = given.uMist;
(*c_5) = mix(_e507, _e509.xyz, vec3(clamp((_e492 * mix(1f, (1.4f * _e506), abs(_e499))), 0f, 1f)));
}
let _e518 = (*c_5);
let _e520 = given.uEdge;
let _e521 = (*p_1);
return (_e518 * (1f - (_e520 * smoothstep(0.3f, 1.05f, length((_e521 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e409 = (*p_2);
param_5 = _e409;
let _e410 = hash21_f((&param_5));
let _e411 = (*p_2);
param_6 = ((_e411 + vec2(_e410)) + vec2<f32>(17.3f, 17.3f));
let _e415 = hash21_f((&param_6));
return vec2<f32>(_e410, _e415);
}
fn kcS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e409 = (*x);
let _e410 = (*a);
let _e412 = (*b);
let _e413 = (*a);
(*x) = clamp(((_e409 - _e410) / (_e412 - _e413)), 0f, 1f);
let _e417 = (*x);
let _e418 = (*x);
let _e420 = (*x);
return ((_e417 * _e418) * (3f - (2f * _e420)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e412 = (*p_3);
let _e413 = floor(_e412);
let _e414 = (*p_3);
let _e415 = fract(_e414);
f = ((_e415 * _e415) * (vec2<f32>(3f, 3f) - (_e415 * 2f)));
param_7 = _e413;
let _e420 = hash21_f((&param_7));
param_8 = (_e413 + vec2<f32>(1f, 0f));
let _e422 = hash21_f((&param_8));
let _e424 = f[0u];
param_9 = (_e413 + vec2<f32>(0f, 1f));
let _e427 = hash21_f((&param_9));
param_10 = (_e413 + vec2<f32>(1f, 1f));
let _e429 = hash21_f((&param_10));
let _e430 = f[0u];
let _e433 = f[1u];
return mix(mix(_e420, _e422, _e424), mix(_e427, _e429, _e430), _e433);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e407 = (*a_1);
let _e408 = cos(_e407);
let _e409 = (*a_1);
let _e410 = sin(_e409);
return mat2x2<f32>(vec2<f32>(_e408, -(_e410)), vec2<f32>(_e410, _e408));
}
fn kcWall_f(p_4: ptr<function, vec2<f32>>, bump: ptr<function, f32>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var u: vec2<f32>;
var h_1: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var phi_5251_: vec3<f32>;
let _e421 = (*p_4);
param_11 = 0.5f;
let _e422 = rot_f((&param_11));
q_1 = ((_e421 * _e422) * vec2<f32>(2.1f, 6.3f));
let _e426 = q_1[0u];
let _e432 = q_1[1u];
q_1[1u] = (_e432 + (0.7f * sin(((_e426 * 0.8f) + 1f))));
let _e434 = q_1;
param_12 = _e434;
let _e435 = noise_f((&param_12));
let _e436 = q_1;
param_13 = (_e436 + vec2<f32>(-0.06f, 0.12f));
let _e438 = noise_f((&param_13));
let _e440 = (*p_4);
param_14 = ((_e440 * mat2x2<f32>(vec2<f32>(33f, 27f), vec2<f32>(-29f, 36f))) + vec2<f32>(3f, 3f));
let _e443 = noise_f((&param_14));
let _e444 = (*p_4);
param_15 = (_e444 * mat2x2<f32>(vec2<f32>(151f, 113f), vec2<f32>(-127f, 173f)));
let _e446 = noise_f((&param_15));
let _e451 = (_e446 - 0.5f);
(*bump) = ((((_e435 - _e438) * 0.7f) + ((_e443 - 0.5f) * 0.1f)) + (_e451 * 0.16f));
let _e454 = kcA;
let _e456 = select(vec3<f32>(0.42f, 0.25f, 0.135f), vec3<f32>(0.71f, 0.605f, 0.465f), vec3(_e454));
param_16 = 0.8f;
param_17 = 0.93f;
param_18 = _e443;
let _e457 = kcS_f((&param_16), (&param_17), (&param_18));
let _e459 = (*bump);
(*bump) = (_e459 - (_e457 * 0.14f));
let _e461 = kcA;
phi_5251_ = _e456;
if !(_e461) {
let _e463 = (*p_4);
let _e464 = (_e463 * 17f);
u = _e464;
let _e465 = floor(_e464);
param_19 = _e465;
let _e466 = hash22_f((&param_19));
h_1 = _e466;
let _e467 = u;
let _e474 = h_1[0u];
param_20 = (_e474 * 6.3f);
let _e476 = rot_f((&param_20));
u = ((((_e467 - _e465) - vec2<f32>(0.5f, 0.5f)) - ((_e466 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * _e476);
let _e479 = u[1u];
let _e481 = u[0u];
let _e483 = u[0u];
let _e488 = u[0u];
let _e492 = h_1[1u];
let _e497 = kcPx;
let _e502 = h_1[1u];
let _e506 = (clamp((0.5f - ((max((abs((_e479 + ((0.5f * _e481) * _e483))) - 0.014f), ((abs(_e488) - 0.05f) - (0.25f * _e492))) * 0.05882353f) / max(_e497, 0.0008f))), 0f, 1f) * step(0.45f, fract((_e502 * 37f))));
let _e511 = (*bump);
(*bump) = (_e511 + (_e506 * 0.03f));
phi_5251_ = mix(_e456, vec3<f32>(0.6f, 0.42f, 0.2f), vec3((_e506 * 0.5f)));
}
let _e514 = phi_5251_;
return (_e514 * ((0.9f + (0.2f * _e435)) + (0.06f * _e451)));
}
fn kcKnotCell_f() -> f32 {
let _e407 = kcKn[2u];
let _e409 = ((_e407 - 1f) * 0.5f);
let _e411 = kcKn[0u];
let _e413 = kcKn[1u];
let _e418 = kcKn[2u];
let _e422 = kcKn[0u];
let _e424 = kcKn[1u];
return (_e422 - ((clamp(floor((((_e411 / _e413) + _e409) + 0.5f)), 0f, max((_e418 - 1f), 0f)) - _e409) * _e424));
}
fn kcBlob_f(X: ptr<function, f32>) -> f32 {
var phi_5243_: f32;
let _e407 = kcKnotCell_f();
let _e408 = kcSz;
let _e410 = kcLong;
let _e411 = select(1.05f, 0.6f, _e410);
let _e414 = given.uOwn[2i];
let _e416 = kcSz;
if ((_e414 > 0f) && (_e416 >= 0.02f)) {
let _e419 = (*X);
let _e422 = (*X);
let _e425 = kcSz;
return min((abs(_e419) - 0.95f), (length(vec2<f32>(_e422, _e407)) - ((2.05f * min(_e425, 1f)) * _e414)));
}
let _e431 = kcSz;
if (_e431 < 0.02f) {
let _e433 = (*X);
phi_5243_ = (abs(_e433) - 0.95f);
} else {
let _e436 = (*X);
let _e439 = (*X);
phi_5243_ = min((abs(_e436) - 0.95f), max(((abs(_e439) - mix(0.15f, 0.92f, _e408)) - (0.5f * sqrt(max((1f - ((_e407 * _e407) / (_e411 * _e411))), 0f)))), (abs(_e407) - _e411)));
}
let _e455 = phi_5243_;
return _e455;
}
fn kcHidden_f(c_6: ptr<function, Kc>, f_1: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> f32 {
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
let _e413 = (*soft);
let _e416 = (*c_6).x;
let _e418 = (*c_6).r;
param_21 = (_e416 / _e418);
let _e420 = kcBlob_f((&param_21));
let _e421 = (*c_6).r;
let _e424 = (*f_1)[1u];
let _e426 = (*c_6).len;
let _e428 = (*c_6).x;
let _e429 = (*c_6).r;
let _e433 = (*c_6).t;
let _e440 = (*soft);
param_22 = _e440;
param_23 = -(_e413);
param_24 = max((_e420 * _e421), ((_e424 - _e426) + (0.007f * sin((((_e428 / _e429) * 4f) + (_e433 * 90f))))));
let _e441 = kcS_f((&param_22), (&param_23), (&param_24));
return _e441;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_374_: bool;
var phi_381_: bool;
var phi_388_: bool;
let _e408 = (*uv)[0u];
let _e409 = (_e408 < 0f);
phi_374_ = _e409;
if !(_e409) {
let _e411 = (*uv)[0u];
phi_374_ = (_e411 > 1f);
}
let _e414 = phi_374_;
phi_381_ = _e414;
if !(_e414) {
let _e417 = (*uv)[1u];
phi_381_ = (_e417 < 0f);
}
let _e420 = phi_381_;
phi_388_ = _e420;
if !(_e420) {
let _e423 = (*uv)[1u];
phi_388_ = (_e423 > 1f);
}
let _e426 = phi_388_;
if _e426 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e427 = (*uv);
let _e428 = textureSample(uMapT, uMapS, _e427);
return _e428;
}
fn kcH_f(n: ptr<function, f32>) -> f32 {
let _e407 = (*n);
(*n) = fract(((_e407 * 0.1031f) + 0.137f));
let _e411 = (*n);
let _e413 = (*n);
(*n) = (_e413 * (_e411 + 33.33f));
let _e415 = (*n);
let _e416 = (*n);
let _e418 = (*n);
(*n) = (_e418 * (_e415 + _e416));
let _e420 = (*n);
return fract(_e420);
}
fn kcKnot_f(c_7: ptr<function, Kc>, s: ptr<function, f32>) -> vec4<f32> {
var param_25: f32;
var m: vec4<f32>;
var param_26: vec2<f32>;
var phi_1292_: bool;
var phi_1308_: bool;
var phi_1309_: bool;
var phi_5230_: f32;
var phi_5231_: f32;
var phi_5232_: f32;
var phi_5237_: f32;
let _e411 = kcA;
let _e412 = select(0.13f, 0.155f, _e411);
let _e414 = (*c_7).r;
let _e415 = (*s);
let _e418 = floor(((_e415 - 0.05f) / _e412));
let _e420 = (*c_7).i;
param_25 = ((_e420 * 7.1f) + (_e418 * 3.3f));
let _e424 = kcH_f((&param_25));
let _e425 = (_e418 < 0f);
phi_1292_ = _e425;
if !(_e425) {
let _e431 = (*c_7).len;
phi_1292_ = ((((_e418 + 1f) * _e412) + 0.05f) > _e431);
}
let _e434 = phi_1292_;
phi_1309_ = _e434;
if !(_e434) {
let _e437 = (*c_7).main;
let _e438 = (_e437 < 0f);
phi_1308_ = _e438;
if _e438 {
let _e439 = (*s);
let _e441 = (*c_7).from_;
phi_1308_ = (_e439 < (_e441 + 0.04f));
}
let _e445 = phi_1308_;
phi_1309_ = _e445;
}
let _e447 = phi_1309_;
if _e447 {
kcSz = 0f;
kcKn = vec3<f32>(9f, 1f, 0f);
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e448 = (_e418 + 0.5f);
let _e455 = fract((_e424 * 31.7f));
let _e457 = fract((_e424 * 173.3f));
let _e459 = (*c_7).t;
let _e460 = kcA;
param_26 = vec2<f32>(_e459, (_e448 / select(6f, 5f, _e460)));
let _e464 = piece_f((&param_26));
m = _e464;
let _e466 = select(0f, 0.8f, (_e457 > 0.72f));
if (_e455 < 0.12f) {
phi_5230_ = 0f;
} else {
let _e471 = (3f * fract((_e424 * 919f)));
let _e475 = m[3u];
phi_5230_ = (_e466 + ((1.2f - _e466) * (1f - exp(((-1.2f - _e471) * _e475)))));
}
let _e482 = phi_5230_;
kcSz = _e482;
kcLong = (_e455 > 0.55f);
let _e484 = kcLong;
if _e484 {
phi_5231_ = (2f + floor((fract((_e424 * 77f)) * 4f)));
} else {
phi_5231_ = (1f + floor((_e455 * 5.4f)));
}
let _e494 = phi_5231_;
let _e495 = kcLong;
let _e496 = select(3.1f, 1.02f, _e495);
let _e499 = given.uOwn[2i];
phi_5237_ = _e496;
if (_e499 > 0f) {
let _e502 = kcSz;
if (_e455 < 0.35f) {
phi_5232_ = 0f;
} else {
phi_5232_ = (0.5f + (0.4f * _e457));
}
let _e507 = phi_5232_;
kcSz = max(_e502, (_e499 * _e507));
phi_5237_ = mix(_e496, 4f, _e499);
}
let _e511 = phi_5237_;
if (_e499 < 0f) {
let _e514 = kcSz;
kcSz = (_e514 * (1f + _e499));
}
let _e522 = (*s);
kcKn = vec3<f32>(((_e522 - (0.05f + (_e412 * (_e448 + (0.36f * (_e424 - 0.5f)))))) / _e414), _e511, min(_e494, max(floor((((_e412 * 0.6f) / _e414) / _e511)), 1f)));
return _e464;
}
fn kcPaint_f(was: ptr<function, vec3<f32>>, i: ptr<function, f32>, ply: ptr<function, f32>) -> vec3<f32> {
var param_27: f32;
var param_28: f32;
var param_29: f32;
let _e414 = given.uOwn[4i];
if (_e414 == 0f) {
let _e416 = (*was);
return _e416;
}
if (_e414 > 0f) {
let _e418 = (*i);
param_27 = ((_e418 * 5.3f) + 2f);
let _e421 = kcH_f((&param_27));
let _e423 = (*ply);
let _e424 = (*i);
param_28 = (_e424 * 2.9f);
let _e426 = kcH_f((&param_28));
let _e431 = floor(((_e421 * 11f) + ((_e423 * step(0.6f, _e426)) * 2f)));
let _e439 = given.uKind[i32((_e431 - (floor((_e431 / 5f)) * 5f)))];
let _e440 = (*was);
return mix(_e440, ((_e439 * _e439) * 0.85f), vec3(_e414));
}
let _e445 = (*was);
let _e448 = given.uKind[3i];
let _e450 = (*i);
param_29 = (_e450 * 9.1f);
let _e452 = kcH_f((&param_29));
let _e456 = (*ply);
return mix(_e445, (((_e448 * _e448) * (0.7f + (0.3f * _e452))) * (1f - (0.2f * _e456))), vec3(-(_e414)));
}
fn kcRope_f(X_1: ptr<function, f32>, S: ptr<function, f32>, n_1: ptr<function, i32>, hand: ptr<function, f32>) {
var param_30: f32;
var param_31: f32;
var param_32: f32;
var phi_5228_: i32;
let _e413 = (*n_1);
let _e415 = select(1.6f, 1.05f, (_e413 > 2i));
let _e416 = (*n_1);
let _e418 = select(0.5f, 0.54f, (_e416 > 2i));
let _e419 = (*n_1);
let _e421 = select(0.56f, 0.52f, (_e419 > 2i));
kcZ = -9f;
kcD = 9f;
kcNo = vec3<f32>(0f, 0f, 1f);
kcDim = 1f;
phi_5228_ = 0i;
loop {
let _e423 = phi_5228_;
let _e424 = (*n_1);
if (_e423 < _e424) {
let _e426 = (*S);
let _e428 = (*hand);
let _e432 = (*n_1);
let _e435 = (((_e415 * _e426) * _e428) + ((f32(_e423) * 6.2831855f) / f32(_e432)));
let _e438 = (*hand);
let _e440 = sin(_e435);
let _e441 = (((-(_e418) * _e415) * _e438) * _e440);
let _e444 = inverseSqrt((1f + (_e441 * _e441)));
let _e445 = (*X_1);
let _e449 = ((_e445 - (_e418 * cos(_e435))) * _e444);
let _e451 = clamp((_e449 / _e421), -1f, 1f);
let _e454 = sqrt((1f - (_e451 * _e451)));
let _e459 = (abs(_e449) - _e421);
let _e462 = (((_e418 * _e440) + (_e421 * _e454)) - (3f * max(_e459, 0f)));
let _e463 = kcD;
kcD = min(_e463, _e459);
let _e465 = kcZ;
if (_e462 > _e465) {
kcZ = _e462;
kcNo = vec3<f32>((_e451 * _e444), ((-(_e451) * _e444) * _e441), _e454);
kcPly = f32((_e423 & 1i));
let _e474 = (*S);
kcGrain = vec2<f32>(_e451, _e474);
}
continue;
} else {
break;
}
continuing {
phi_5228_ = (_e423 + 1i);
}
}
param_30 = -0.45f;
param_31 = 0.5f;
let _e477 = kcZ;
param_32 = _e477;
let _e478 = kcS_f((&param_30), (&param_31), (&param_32));
kcDim = _e478;
let _e479 = (*X_1);
let _e482 = kcNo[0u];
kcNo[0u] = (_e482 + (0.55f * _e479));
let _e486 = given.uOwn[5i];
let _e488 = (*n_1);
if ((_e486 < 0f) && (_e488 < 3i)) {
let _e493 = given.uOwn[2i];
let _e496 = (1f - (0.6f * max(_e493, 0f)));
let _e497 = (*X_1);
let _e498 = (_e497 / _e496);
let _e502 = sqrt(max((1f - (_e498 * _e498)), 0f));
let _e503 = kcNo;
let _e505 = -(_e486);
kcNo = mix(_e503, vec3<f32>(_e498, 0f, _e502), vec3(_e505));
let _e508 = kcD;
let _e509 = (*X_1);
kcD = mix(_e508, (abs(_e509) - _e496), _e505);
let _e513 = kcZ;
kcZ = mix(_e513, _e502, _e505);
let _e515 = kcDim;
kcDim = mix(_e515, 1f, _e505);
let _e518 = kcPly;
kcPly = (_e518 * (1f + _e486));
}
return;
}
fn kcCov_f(d: ptr<function, f32>) -> f32 {
let _e407 = (*d);
let _e408 = kcPx;
return clamp((0.5f - (_e407 / _e408)), 0f, 1f);
}
fn kcCueAt_f(t: ptr<function, f32>) -> f32 {
let _e407 = (*t);
let _e410 = given.uCue;
let _e412 = ((_e407 - 1.1f) + (1.1f * _e410));
return exp(((_e412 * -4.5f) * (_e412 * 4.5f)));
}
fn kcAtHead_f(t_1: ptr<function, f32>) -> f32 {
var phi_5227_: f32;
let _e407 = (*t_1);
let _e409 = given.uLoop;
let _e415 = kcN;
let _e416 = (abs((fract(((_e407 - _e409) + 0.5f)) - 0.5f)) * _e415);
let _e419 = given.uOwn[0i];
phi_5227_ = _e416;
if (_e419 < 0f) {
phi_5227_ = (_e416 * exp2((1.3f * _e419)));
}
let _e425 = phi_5227_;
return exp(((-(_e425) * _e425) * 0.9f));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e407 = (*k);
(*k) = clamp(_e407, 0f, 4f);
let _e409 = (*k);
let _e411 = i32(floor(_e409));
let _e414 = given.uKind[_e411];
let _e419 = given.uKind[min((_e411 + 1i), 4i)];
let _e420 = (*k);
return mix(_e414, _e419, vec3(fract(_e420)));
}
fn kcBeadDye_f(n_2: ptr<function, f32>) -> vec3<f32> {
var param_33: f32;
var param_34: f32;
let _e409 = (*n_2);
param_33 = _e409;
let _e410 = kcH_f((&param_33));
param_34 = floor((_e410 * 4.99f));
let _e413 = kindColour_f((&param_34));
return (((_e413 * _e413) * 1.1f) + vec3<f32>(0.01f, 0.01f, 0.01f));
}
fn kcCoil_f(X_2: ptr<function, f32>, Y: ptr<function, f32>, tilt: ptr<function, f32>, R: ptr<function, f32>, m_1: ptr<function, f32>) {
var param_35: f32;
var param_36: f32;
var param_37: f32;
let _e414 = (*Y);
let _e415 = (*tilt);
let _e416 = (*X_2);
let _e419 = (*m_1);
let _e420 = ((_e414 - (_e415 * _e416)) / _e419);
let _e424 = sqrt(max((1f - (_e420 * _e420)), 0f));
let _e425 = (*R);
let _e426 = (*m_1);
let _e428 = (_e425 + (_e426 * _e424));
let _e429 = (*X_2);
let _e432 = abs(_e420);
let _e434 = (*m_1);
let _e437 = max((abs(_e429) - _e428), (((_e432 - 1f) * _e434) * 0.8f));
let _e438 = (_e428 * _e428);
let _e439 = (*X_2);
let _e440 = (*X_2);
let _e447 = (sqrt(max((_e438 - (_e439 * _e440)), 0f)) - (3f * max(_e437, 0f)));
let _e448 = kcD;
kcD = min(_e448, _e437);
let _e450 = kcZ;
if (_e447 > _e450) {
kcZ = _e447;
let _e452 = (*X_2);
let _e454 = (_e424 + 0.1f);
let _e456 = (*X_2);
let _e457 = (*X_2);
kcNo = vec3<f32>(((_e452 / _e428) * _e454), _e420, (sqrt(max((1f - ((_e456 * _e457) / _e438)), 0f)) * _e454));
let _e465 = (*X_2);
kcPly = step(0f, sin(((_e465 * 2.4f) + (_e420 * 1.6f))));
let _e471 = (*X_2);
kcGrain = vec2<f32>(_e420, (_e471 * 1.3f));
param_35 = 1f;
param_36 = 0.55f;
param_37 = _e432;
let _e474 = kcS_f((&param_35), (&param_36), (&param_37));
kcDim = (0.35f + (0.65f * _e474));
}
return;
}
fn kcTie_f(X_3: ptr<function, f32>) {
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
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
var phi_5242_: f32;
var phi_5241_: f32;
let _e422 = kcSz;
if (_e422 < 0.02f) {
return;
}
let _e424 = kcKnotCell_f();
let _e425 = kcSz;
let _e426 = mix(0.15f, 0.92f, _e425);
let _e427 = kcSz;
let _e429 = mix(0.3f, 0.62f, min(_e427, 1f));
let _e432 = given.uOwn[2i];
phi_5242_ = _e429;
phi_5241_ = _e426;
if (_e432 > 0f) {
let _e434 = kcSz;
let _e437 = ((2.05f * min(_e434, 1f)) * _e432);
let _e438 = (*X_3);
let _e439 = (*X_3);
let _e442 = ((_e438 * _e439) + (_e424 * _e424));
let _e443 = (_e437 * _e437);
let _e446 = sqrt(max((_e443 - _e442), 0f));
let _e447 = kcD;
kcD = min(_e447, (sqrt(_e442) - _e437));
let _e452 = kcZ;
if ((_e442 < _e443) && (_e446 > _e452)) {
kcZ = _e446;
let _e455 = (*X_3);
kcNo = (vec3<f32>(_e455, _e424, _e446) / vec3(_e437));
kcPly = 0f;
let _e459 = (*X_3);
kcGrain = (vec2<f32>(_e459, _e424) * 0.4f);
kcDim = 1f;
kcBead = 1f;
}
phi_5242_ = (_e429 * (1f - (0.7f * _e432)));
phi_5241_ = (_e426 * (1f - _e432));
}
let _e468 = phi_5242_;
let _e470 = phi_5241_;
let _e471 = kcLong;
if _e471 {
let _e474 = (*X_3);
param_38 = _e474;
param_39 = _e424;
param_40 = 0.12f;
param_41 = (_e470 * 0.95f);
param_42 = min(_e468, 0.56f);
kcCoil_f((&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
} else {
let _e477 = (*X_3);
param_43 = _e477;
param_44 = (_e424 - 0.12f);
param_45 = -0.42f;
param_46 = (_e470 * 0.85f);
param_47 = _e468;
kcCoil_f((&param_43), (&param_44), (&param_45), (&param_46), (&param_47));
let _e479 = (*X_3);
param_48 = _e479;
param_49 = (_e424 + 0.12f);
param_50 = 0.42f;
param_51 = _e470;
param_52 = _e468;
kcCoil_f((&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
}
return;
}
fn kcLay_f(c_8: ptr<function, Kc>, s_1: ptr<function, f32>) {
var m_2: vec4<f32>;
var param_53: Kc;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: i32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var n_3: vec3<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var phi_5252_: f32;
var phi_5253_: f32;
var phi_5254_: f32;
var phi_5257_: f32;
var phi_5258_: i32;
var phi_5259_: vec3<f32>;
var phi_5260_: f32;
var phi_5269_: vec3<f32>;
var phi_5271_: vec3<f32>;
var phi_5299_: f32;
var phi_5279_: vec3<f32>;
var phi_5298_: f32;
var phi_5278_: vec3<f32>;
var phi_5280_: vec3<f32>;
var phi_5286_: vec3<f32>;
var phi_5294_: vec3<f32>;
let _e461 = (*c_8);
param_53 = _e461;
let _e462 = (*s_1);
param_54 = _e462;
let _e463 = kcKnot_f((&param_53), (&param_54));
m_2 = _e463;
let _e465 = (*c_8).i;
let _e467 = (*c_8).from_;
let _e469 = (*c_8).main;
if (_e469 < 0f) {
phi_5252_ = 0.02f;
} else {
phi_5252_ = (0.012f * (_e465 - (floor((_e465 / 2f)) * 2f)));
}
let _e477 = phi_5252_;
let _e479 = (*c_8).x;
let _e481 = (*c_8).r;
let _e482 = (_e479 / _e481);
let _e483 = (*s_1);
let _e484 = (*c_8).r;
let _e485 = (_e483 / _e484);
let _e487 = (*c_8).len;
param_55 = (_e487 - 0.028f);
let _e489 = (*c_8).len;
param_56 = _e489;
let _e490 = (*s_1);
param_57 = _e490;
let _e491 = kcS_f((&param_55), (&param_56), (&param_57));
param_58 = (_e482 / (1f + (0.6f * _e491)));
param_59 = _e485;
param_60 = 2i;
let _e496 = (*c_8).hand;
param_61 = _e496;
kcRope_f((&param_58), (&param_59), (&param_60), (&param_61));
kcBead = 0f;
param_62 = _e482;
kcTie_f((&param_62));
let _e497 = (*s_1);
let _e499 = (*c_8).r;
param_63 = _e482;
param_64 = ((_e497 - _e467) / _e499);
param_65 = 0.2f;
param_66 = 0.75f;
param_67 = 0.6f;
kcCoil_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
let _e501 = (*s_1);
let _e502 = (*c_8).len;
let _e503 = (_e501 - _e502);
phi_5253_ = _e503;
if (_e503 > -0.03f) {
param_68 = vec2<f32>((_e482 * 4f), _e465);
let _e507 = noise_f((&param_68));
phi_5253_ = (_e503 + (0.02f * _e507));
}
let _e511 = phi_5253_;
let _e512 = kcD;
phi_5254_ = 0f;
if (_e512 > -0.06f) {
param_69 = 0.4f;
param_70 = -0.05f;
let _e514 = kcD;
param_71 = _e514;
let _e515 = kcS_f((&param_69), (&param_70), (&param_71));
let _e518 = (*c_8).hand;
param_72 = vec2<f32>(((_e485 * 2.6f) + ((_e482 * 2f) * _e518)), ((_e482 * 1.5f) + (_e465 * 7f)));
let _e525 = noise_f((&param_72));
param_73 = 0.6f;
param_74 = 0.8f;
param_75 = _e525;
let _e526 = kcS_f((&param_73), (&param_74), (&param_75));
param_76 = _e511;
let _e529 = kcCov_f((&param_76));
phi_5254_ = (((_e515 * _e526) * 0.7f) * _e529);
}
let _e532 = phi_5254_;
let _e535 = given.uOwn[5i];
let _e536 = abs(_e535);
let _e539 = kcD;
let _e540 = (*c_8).r;
param_77 = max((_e539 * _e540), _e511);
let _e543 = kcCov_f((&param_77));
let _e544 = max(_e543, (_e532 * (1f - _e536)));
if (_e469 > 0f) {
let _e546 = (*s_1);
let _e550 = (*c_8).r;
param_78 = ((-(_e546) - (_e469 * 0.9f)) - ((_e550 * 0.9f) * sqrt(max((1f - (_e482 * _e482)), 0f))));
let _e558 = kcCov_f((&param_78));
phi_5257_ = (_e544 * _e558);
} else {
let _e560 = (*s_1);
let _e562 = (*c_8).r;
param_79 = ((_e467 - _e560) - (_e562 * (0.5f + (0.8f * sqrt(max((1f - (_e482 * _e482)), 0f))))));
let _e571 = kcCov_f((&param_79));
phi_5257_ = (_e544 * _e571);
}
let _e574 = phi_5257_;
if (_e574 <= 0f) {
return;
}
let _e576 = kcPly;
if (_e576 > 0.5f) {
let _e579 = (*c_8).code;
phi_5258_ = (_e579 / 10i);
} else {
let _e582 = (*c_8).code;
phi_5258_ = (_e582 - (i32(floor((f32(_e582) / f32(10i)))) * 10i));
}
let _e591 = phi_5258_;
let _e593 = table_0[_e591];
let _e596 = m_2[3u];
let _e599 = (_e463.xyz / vec3(max(_e596, 0.05f)));
let _e603 = max(mix(vec3(dot(_e599, vec3<f32>(0.3f, 0.59f, 0.11f))), _e599, vec3<f32>(1.2f, 1.2f, 1.2f)), vec3<f32>(0.01f, 0.01f, 0.01f));
let _e604 = (_e603 * _e603);
param_80 = _e593;
param_81 = _e465;
let _e609 = kcPly;
param_82 = _e609;
let _e610 = kcPaint_f((&param_80), (&param_81), (&param_82));
let _e612 = kcKn[1u];
let _e614 = kcKn[2u];
let _e616 = ((_e612 * _e614) * 0.5f);
let _e620 = kcKn[0u];
param_83 = (_e616 + 2f);
param_84 = (_e616 - 0.5f);
param_85 = abs(_e620);
let _e622 = kcS_f((&param_83), (&param_84), (&param_85));
let _e623 = m_2[3u];
let _e626 = given.uEnergy;
let _e632 = kcSz;
let _e637 = mix(_e610, (_e604 * (0.17f / max(dot(_e604, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.03f))), vec3((((_e622 * clamp(((1.5f * _e623) * (0.5f + _e626)), 0f, 1f)) * 0.8f) * clamp((_e632 * 1.6f), 0f, 1f))));
let _e638 = kcBead;
phi_5259_ = _e637;
if (_e638 > 0.5f) {
let _e642 = (*s_1);
let _e643 = kcKnotCell_f();
let _e644 = (*c_8).r;
param_86 = ((floor(_e465) * 3.1f) + floor((((_e642 - (_e643 * _e644)) * 90f) + 0.5f)));
let _e651 = kcBeadDye_f((&param_86));
let _e652 = m_2[3u];
let _e659 = given.uOwn[4i];
phi_5259_ = mix(_e637, _e651, vec3(((0.85f * (1f - clamp((1.5f * _e652), 0f, 1f))) * step(0f, _e659))));
}
let _e665 = phi_5259_;
let _e666 = kcPx;
let _e667 = (*c_8).r;
param_87 = 2.2f;
param_88 = 0.6f;
param_89 = ((_e666 / _e667) * 6f);
let _e670 = kcS_f((&param_87), (&param_88), (&param_89));
let _e671 = kcBead;
let _e674 = (_e670 * (1f - max(_e536, _e671)));
let _e676 = kcGrain[0u];
let _e679 = kcGrain[1u];
let _e681 = (*c_8).hand;
let _e686 = kcGrain[1u];
let _e688 = kcPly;
let _e691 = vec2<f32>((((_e676 * 3.2f) - ((_e679 * 2.6f) * _e681)) + (_e465 * 7f)), ((_e686 * 0.55f) + (_e688 * 5f)));
param_90 = _e691;
let _e692 = noise_f((&param_90));
param_91 = ((_e691 * vec2<f32>(2.3f, 1.7f)) + vec2<f32>(9f, 9f));
let _e695 = noise_f((&param_91));
let _e698 = ((_e692 + (0.6f * _e695)) - 0.8f);
let _e711 = (_e665 * ((1f + ((0.75f * _e698) * _e674)) + (0.13f * sin((((_e485 * 0.31f) + (_e465 * 9f)) + sin((_e485 * 0.13f)))))));
let _e715 = kcNo[1u];
kcNo[1u] = (_e715 + ((0.5f * _e698) * _e674));
let _e717 = (*s_1);
let _e723 = (clamp(((_e717 + (_e469 * 0.1f)) / _e469), -1f, 0f) * step(0f, _e469));
let _e725 = kcNo[1u];
kcNo[1u] = (_e725 + (_e723 * 1.6f));
let _e730 = kcNo[2u];
kcNo[2u] = (_e730 * (1f + (_e723 * 0.6f)));
let _e732 = kcAx;
let _e734 = kcNo[0u];
let _e736 = kcDn;
let _e737 = kcNo[1u];
let _e739 = ((_e732 * _e734) + (_e736 * _e737));
let _e740 = kcNo[2u];
let _e745 = normalize(vec3<f32>(_e739.x, _e739.y, max(_e740, 0.02f)));
n_3 = _e745;
let _e746 = kcSun;
param_92 = (_e469 * 3f);
param_93 = (_e469 * 2f);
let _e753 = (*s_1);
param_94 = _e753;
let _e754 = kcS_f((&param_92), (&param_93), (&param_94));
param_95 = _e469;
param_96 = (_e469 * 1.5f);
let _e756 = (*s_1);
param_97 = _e756;
let _e757 = kcS_f((&param_95), (&param_96), (&param_97));
let _e759 = kcSunC;
let _e760 = kcSunIn;
let _e767 = kcAirC;
let _e769 = n_3[1u];
let _e774 = kcFill;
let _e775 = n_3[1u];
let _e779 = n_3[2u];
let _e785 = kcDim;
let _e788 = (*c_8).t;
param_98 = _e788;
let _e789 = kcAtHead_f((&param_98));
let _e791 = given.uHits;
let _e795 = (*c_8).t;
param_99 = _e795;
let _e796 = kcCueAt_f((&param_99));
let _e798 = given.uCue;
if ((_e465 - (floor((_e465 / 3f)) * 3f)) < 0.5f) {
let _e808 = given.uKeys;
let _e810 = kcSz;
phi_5260_ = ((_e808 * 0.6f) * clamp(_e810, 0f, 1f));
} else {
phi_5260_ = 0f;
}
let _e814 = phi_5260_;
let _e817 = (((((((_e759 * _e760) * clamp(((dot(_e745, _e746) * 0.85f) + 0.15f), 0f, 1f)) * 1.15f) * (1f - (0.85f * (_e754 * _e757)))) + (_e767 * (0.75f + (0.35f * _e769)))) + (_e774 * ((0.5f - (0.5f * _e775)) + (0.4f * (1f - _e779))))) * (mix(0.32f, 1f, _e785) * (((1f + ((_e789 * _e791) * 0.8f)) + ((_e796 * _e798) * 0.4f)) + _e814)));
let _e818 = kcZ;
let _e819 = (*c_8).r;
let _e821 = (_e477 + (_e818 * _e819));
let _e822 = (_e711 * _e817);
let _e823 = (_e535 != 0f);
let _e824 = kcBead;
phi_5298_ = _e574;
phi_5278_ = _e822;
if (_e823 || (_e824 > 0.5f)) {
let _e827 = kcSun;
let _e831 = clamp(dot(_e745, normalize((_e827 + vec3<f32>(0f, 0f, 1.2f)))), 0f, 1f);
let _e832 = n_3[1u];
let _e835 = clamp((0.5f + (0.6f * _e832)), 0f, 1f);
let _e836 = n_3[2u];
let _e838 = (1f - clamp(_e836, 0f, 1f));
let _e839 = kcSunIn;
let _e841 = (0.3f + (0.7f * _e839));
let _e842 = (_e831 * _e831);
let _e843 = (_e842 * _e842);
let _e844 = (_e843 * _e843);
let _e845 = (_e844 * _e844);
let _e846 = (_e845 * _e845);
let _e847 = kcBead;
phi_5269_ = _e822;
if (_e847 > 0.5f) {
let _e849 = kcSunC;
phi_5269_ = (_e822 + (((_e849 * _e841) * _e846) * 0.7f));
}
let _e855 = phi_5269_;
phi_5271_ = _e855;
if (_e535 > 0f) {
let _e872 = kcDim;
phi_5271_ = mix(_e855, ((((_e711 * (0.14f + (((1.1f * _e835) * _e835) * _e835))) + ((vec3<f32>(0.25f, 0.25f, 0.25f) + _e711) * ((_e846 * 1.5f) + ((((0.35f * _e831) * _e831) * _e831) * _e831)))) * _e841) * mix(0.3f, 1f, _e872)), vec3(_e535));
}
let _e878 = phi_5271_;
phi_5299_ = _e574;
phi_5279_ = _e878;
if (_e535 < 0f) {
let _e881 = kcSun;
let _e885 = kcSun;
let _e891 = clamp((0.45f - ((0.9f * dot(_e745.xy, _e881.xy)) / (length(_e885.xy) + 0.01f))), 0f, 1f);
let _e900 = kcAirC;
let _e906 = kcSunC;
let _e911 = -(_e535);
phi_5299_ = min((_e574 * mix(1f, ((0.5f + (0.5f * _e838)) + (0.4f * _e846)), _e911)), 1f);
phi_5279_ = mix(_e878, ((((_e711 * (0.12f + (((1.25f * _e891) * _e891) * (0.35f + (0.65f * _e838))))) * _e841) + (((vec3<f32>(0.15f, 0.15f, 0.15f) + (_e900 * 0.5f)) * _e838) * _e838)) + (((_e906 * _e841) * _e846) * 1.3f)), vec3(_e911));
}
let _e922 = phi_5299_;
let _e924 = phi_5279_;
phi_5298_ = _e922;
phi_5278_ = _e924;
}
let _e926 = phi_5298_;
let _e928 = phi_5278_;
phi_5280_ = _e928;
if _e823 {
let _e929 = (*c_8).t;
param_100 = _e929;
let _e930 = kcAtHead_f((&param_100));
let _e934 = (*c_8).t;
param_101 = _e934;
let _e935 = kcCueAt_f((&param_101));
phi_5280_ = (_e928 * ((1f + ((_e930 * _e791) * 0.8f)) + ((_e935 * _e798) * 0.4f)));
}
let _e941 = phi_5280_;
let _e944 = given.uOwn[4i];
phi_5286_ = _e941;
if (_e944 != 0f) {
let _e948 = given.uKind[4i];
let _e957 = (*c_8).t;
param_102 = _e957;
let _e958 = kcAtHead_f((&param_102));
phi_5286_ = mix(_e941, ((_e948 * _e948) * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e817 * 1.1f))), vec3(((min((1.5f * abs(_e944)), 0.8f) * _e791) * _e958)));
}
let _e963 = phi_5286_;
let _e966 = given.uOwn[7i];
phi_5294_ = _e963;
if (_e966 < 0f) {
let _e968 = kcLamp;
phi_5294_ = (_e963 * _e968);
}
let _e971 = phi_5294_;
let _e972 = kcNear;
if (_e821 > _e972) {
let _e974 = kcAcc;
kcAcc = ((_e974 * (1f - _e926)) + (_e971 * _e926));
kcNear = _e821;
} else {
let _e980 = kcAl;
let _e983 = kcAcc;
kcAcc = (_e983 + ((_e971 * _e926) * (1f - _e980)));
}
let _e985 = kcAl;
kcAl = (_e926 + (_e985 * (1f - _e926)));
return;
}
fn kcSide_f(c_9: ptr<function, Kc>, s_2: ptr<function, f32>) -> bool {
var param_103: f32;
var phi_3153_: bool;
var phi_3154_: bool;
var phi_5303_: i32;
var phi_5304_: i32;
var phi_5305_: i32;
let _e410 = (*c_9).i;
param_103 = ((_e410 * 3.7f) + 41f);
let _e413 = kcH_f((&param_103));
let _e420 = (0.34f * fract((_e413 * 57f)));
let _e421 = (0.1f + _e420);
let _e422 = (*s_2);
let _e423 = (_e422 - _e421);
let _e424 = kcA;
let _e428 = ((_e424 || (_e413 > 0.62f)) || (_e423 < -0.02f));
phi_3154_ = _e428;
if !(_e428) {
let _e432 = given.uOwn[6i];
let _e433 = (_e432 < 0f);
phi_3153_ = _e433;
if _e433 {
let _e436 = (*c_9).len;
phi_3153_ = ((_e420 + 0.16f) > _e436);
}
let _e439 = phi_3153_;
phi_3154_ = _e439;
}
let _e441 = phi_3154_;
if _e441 {
return false;
}
let _e442 = max(_e423, 0f);
let _e448 = kcAmp;
let _e450 = given.uPhrase;
let _e454 = given.uTime;
let _e465 = (*c_9).x;
(*c_9).x = (_e465 - (select(-1f, 1f, (fract((_e413 * 17f)) > 0.3f)) * ((0.031f * (1f - exp((_e442 * -26f)))) + (_e442 * (0.012f + (((_e448 * _e450) * 0.065f) * sin(((_e454 * 1.15f) + (_e410 * 0.8f)))))))));
let _e475 = (*c_9).x;
(*c_9).x = (_e475 - ((0.004f * sin(((_e442 * 19f) + (_e413 * 30f)))) * clamp((_e442 * 9f), 0f, 1f)));
let _e477 = (*c_9).i;
(*c_9).i = (_e477 + 0.37f);
(*c_9).from_ = _e421;
(*c_9).main = -1f;
let _e482 = (*c_9).r;
(*c_9).r = (_e482 * 0.6f);
let _e490 = given.uOwn[6i];
(*c_9).len = ((_e420 + 0.3f) + ((0.26f * fract((_e413 * 91f))) * (1f + (0.6f * min(_e490, 0f)))));
if (_e413 < 0.16f) {
phi_5305_ = 0i;
} else {
if (_e413 < 0.3f) {
phi_5304_ = 55i;
} else {
if (_e413 < 0.42f) {
phi_5303_ = 11i;
} else {
phi_5303_ = select(22i, 66i, (_e413 < 0.52f));
}
let _e503 = phi_5303_;
phi_5304_ = _e503;
}
let _e505 = phi_5304_;
phi_5305_ = _e505;
}
let _e507 = phi_5305_;
(*c_9).code = _e507;
return true;
}
fn kcKeep_f(c_10: ptr<function, Kc>, a_2: ptr<function, Kc>, b_1: ptr<function, Kc>) {
let _e410 = (*c_10).x;
let _e413 = (*c_10).r;
let _e414 = (abs(_e410) / _e413);
let _e416 = (*a_2).x;
let _e419 = (*a_2).r;
let _e420 = (abs(_e416) / _e419);
let _e422 = (*b_1).x;
let _e425 = (*b_1).r;
let _e426 = (abs(_e422) / _e425);
if (_e420 < _e426) {
if (_e414 < _e426) {
let _e429 = (*c_10);
(*b_1) = _e429;
}
} else {
if (_e414 < _e420) {
let _e431 = (*c_10);
(*a_2) = _e431;
}
}
return;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e407 = (*x_1);
let _e409 = (clamp(_e407, 0f, 1f) * 15f);
let _e411 = i32(floor(_e409));
let _e414 = given.uBands[_e411];
let _e419 = given.uBands[min((_e411 + 1i), 15i)];
return mix(_e414, _e419, fract(_e409));
}
fn kcTime_f(i_1: ptr<function, f32>) -> f32 {
let _e407 = (*i_1);
let _e409 = kcN;
return ((_e407 + 0.5f) / _e409);
}
fn kcCord_f(i_2: ptr<function, f32>, f_2: ptr<function, vec2<f32>>, per: ptr<function, f32>, lean: ptr<function, f32>) -> Kc {
var param_104: f32;
var c_11: Kc;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var phi_5244_: i32;
var phi_5245_: i32;
var phi_1768_: bool;
var phi_1780_: bool;
var phi_5246_: f32;
var phi_1825_: bool;
var phi_5248_: f32;
var phi_5249_: f32;
var phi_5250_: f32;
let _e420 = (*i_2);
let _e421 = kcRound;
if (_e421 > 0.5f) {
let _e423 = (*i_2);
let _e424 = kcN;
(*i_2) = (_e423 - (floor((_e423 / _e424)) * _e424));
}
let _e429 = (*i_2);
param_104 = ((_e429 * 1.7f) + 5f);
let _e432 = kcH_f((&param_104));
let _e433 = (*i_2);
c_11.i = _e433;
let _e435 = (*i_2);
param_105 = _e435;
let _e436 = kcTime_f((&param_105));
c_11.t = _e436;
let _e438 = kcA;
if _e438 {
let _e439 = (*i_2);
let _e441 = (*i_2);
let _e442 = kcN;
if ((_e439 < 0f) || (_e441 >= _e442)) {
phi_5244_ = 99i;
} else {
let _e445 = (*i_2);
let _e446 = (_e445 + 0.5f);
let _e453 = table_1[i32((_e446 - (floor((_e446 / 34f)) * 34f)))];
phi_5244_ = _e453;
}
let _e455 = phi_5244_;
phi_5245_ = _e455;
} else {
let _e456 = (*i_2);
let _e457 = (_e456 + 10f);
let _e464 = table_1[i32((_e457 - (floor((_e457 / 34f)) * 34f)))];
phi_5245_ = _e464;
}
let _e466 = phi_5245_;
c_11.code = _e466;
let _e468 = kcA;
let _e469 = !(_e468);
phi_1768_ = _e469;
if _e469 {
let _e472 = given.uOwn[1i];
phi_1768_ = (_e472 > 0.2f);
}
let _e475 = phi_1768_;
phi_1780_ = _e475;
if _e475 {
let _e476 = (*i_2);
let _e478 = kcN;
let _e482 = kcN;
phi_1780_ = (abs(((_e476 + 0.5f) - (_e478 * 0.5f))) > (_e482 * 0.5f));
}
let _e486 = phi_1780_;
if _e486 {
c_11.code = 99i;
}
let _e488 = (*f_2)[1u];
let _e489 = max(_e488, 0f);
let _e490 = kcA;
let _e497 = kcA;
let _e502 = kcA;
if _e502 {
phi_5246_ = ((0.03f * (_e432 - 0.5f)) * _e489);
} else {
phi_5246_ = 0f;
}
let _e507 = phi_5246_;
let _e508 = ((((select(0.016f, 0.07f, _e490) * (fract((_e432 * 29.3f)) - 0.5f)) * _e489) * (1f - (select(3f, 2f, _e497) * _e489))) + _e507);
let _e509 = kcA;
phi_1825_ = _e509;
if _e509 {
let _e510 = (*i_2);
phi_1825_ = ((_e510 - (floor((_e510 / 3f)) * 3f)) < 0.5f);
}
let _e517 = phi_1825_;
phi_5248_ = _e508;
if _e517 {
let _e519 = given.uPhrase;
let _e520 = kcAmp;
let _e524 = given.uTime;
let _e526 = (*i_2);
param_106 = 0.25f;
param_107 = 0.7f;
param_108 = _e489;
let _e531 = kcS_f((&param_106), (&param_107), (&param_108));
phi_5248_ = (_e508 + ((((_e519 * _e520) * 0.022f) * sin(((_e524 * 1.15f) + (_e526 * 0.8f)))) * _e531));
}
let _e535 = phi_5248_;
let _e536 = kcAmp;
let _e537 = c_11.t;
param_109 = _e537;
let _e538 = band_f((&param_109));
let _e545 = given.uTime;
let _e553 = (*lean);
(*lean) = (_e553 + ((((_e536 * _e538) * 0.022f) + ((0.004f * _e432) * _e432)) * sin(((_e545 * (1f + (0.7f * _e432))) + (_e432 * 40f)))));
let _e555 = (*lean);
let _e557 = (_e535 + (_e555 * _e489));
let _e559 = given.uHits;
phi_5249_ = _e557;
if (_e559 > 0.001f) {
let _e561 = c_11.t;
param_110 = _e561;
let _e562 = kcAtHead_f((&param_110));
phi_5249_ = (_e557 + (((((_e562 * _e559) * (1f - _e559)) * 0.08f) * sin((_e559 * 16f))) * sin(min((_e489 * 3.5f), 3.1415927f))));
}
let _e576 = phi_5249_;
let _e578 = (*f_2)[0u];
let _e581 = kcA;
let _e586 = (*per);
c_11.x = (((((_e578 - _e420) - 0.5f) - (select(0.25f, 0.16f, _e581) * (_e432 - 0.5f))) / _e586) - _e576);
let _e590 = kcA;
let _e597 = kcThick;
c_11.r = ((select(0.0155f, 0.0115f, _e590) * (0.85f + (0.3f * fract((_e432 * 13.7f))))) * _e597);
let _e600 = kcA;
if _e600 {
phi_5250_ = (0.48f + (0.5f * fract((_e432 * 71.3f))));
} else {
phi_5250_ = 1.6f;
}
let _e606 = phi_5250_;
c_11.len = _e606;
let _e610 = given.uOwn[6i];
if (_e610 > 0f) {
let _e613 = c_11.len;
c_11.len = (_e613 + (1.4f * _e610));
}
if (_e610 < 0f) {
let _e616 = c_11.len;
let _e617 = kcA;
let _e619 = kcA;
let _e621 = (*i_2);
let _e623 = kcN;
c_11.len = mix(_e616, ((select(0.34f, 0.25f, _e617) + (select(0.16f, 0.07f, _e619) * sin((((_e621 * 17f) / _e623) + 1f)))) + (0.05f * (fract((_e432 * 71.3f)) - 0.5f))), -(_e610));
}
let _e636 = kcA;
c_11.main = select(0.022f, 0.024f, _e636);
let _e639 = c_11.main;
let _e640 = c_11.r;
c_11.from_ = (_e639 + (_e640 * 0.5f));
c_11.hand = select(-1f, 1f, (fract((_e432 * 39f)) > 0.3f));
let _e649 = c_11;
return _e649;
}
fn kcLean_f(i_3: ptr<function, f32>) -> f32 {
var param_111: f32;
var param_112: f32;
var phi_5226_: f32;
let _e409 = (*i_3);
param_111 = _e409;
let _e410 = kcTime_f((&param_111));
let _e411 = kcAmp;
let _e412 = kcA;
if _e412 {
phi_5226_ = 0f;
} else {
let _e414 = given.uDrone;
let _e417 = given.uTime;
phi_5226_ = ((_e414 * 0.016f) * sin((_e417 * 0.61f)));
}
let _e422 = phi_5226_;
let _e424 = given.uPad;
let _e427 = given.uTime;
let _e429 = (*i_3);
let _e436 = given.uTexture;
let _e439 = (*i_3);
let _e447 = given.uMic;
let _e456 = given.uCue;
param_112 = _e410;
let _e460 = kcCueAt_f((&param_112));
return (((_e411 * ((_e422 + ((_e424 * 0.022f) * sin(((_e427 * 0.9f) - (_e429 * 0.22f))))) + ((_e436 * 0.018f) * sin(((_e427 * 1.37f) + (_e439 * 0.5f)))))) + ((_e447 * 0.02f) * sin(((_e427 * 1.05f) - (_e410 * 5f))))) + (((0.26f * _e456) * (1f - _e456)) * _e460));
}
fn kcField_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var d_1: vec2<f32>;
var param_113: f32;
var param_114: f32;
var phi_487_: bool;
var phi_5225_: f32;
let _e410 = kcA;
let _e411 = !(_e410);
phi_487_ = _e411;
if _e411 {
let _e414 = given.uOwn[1i];
phi_487_ = (_e414 != 0f);
}
let _e417 = phi_487_;
if _e417 {
let _e418 = kcTop;
let _e420 = (*p_5)[1u];
let _e422 = max((_e418 - _e420), 0f);
let _e423 = (_e422 - 0.46f);
let _e427 = given.uOwn[1i];
if (_e427 > 0f) {
let _e430 = (*p_5)[0u];
(*p_5)[0u] = (((_e430 + 0.04f) / (1f - ((0.74f * _e427) * exp(((_e423 * -3f) * (_e423 * 3f)))))) - 0.04f);
} else {
let _e444 = given.uTime;
let _e452 = (*p_5)[0u];
(*p_5)[0u] = (_e452 + ((_e427 * _e422) * ((0.85f * _e422) + (0.04f * sin(((_e422 * 7f) - (_e444 * 0.4f)))))));
}
}
let _e454 = kcA;
if !(_e454) {
let _e457 = (*p_5)[0u];
let _e458 = kcGap;
let _e461 = given.uOwn[0i];
if (_e461 == 0f) {
phi_5225_ = 10f;
} else {
let _e463 = kcN;
phi_5225_ = (_e463 * 0.5f);
}
let _e466 = phi_5225_;
let _e469 = kcGap;
let _e471 = kcTop;
let _e473 = (*p_5)[1u];
return vec2<f32>(((_e457 + (_e458 * _e466)) / _e469), (_e471 - _e473));
}
let _e476 = (*p_5);
let _e477 = kcMid;
let _e478 = (_e476 - _e477);
d_1 = _e478;
let _e480 = kcArc;
let _e481 = (length(_e478) - _e480);
let _e482 = max(_e481, 0f);
let _e485 = given.uOwn[1i];
if (_e485 < 0f) {
let _e488 = (0.9f * _e482);
let _e494 = given.uTime;
param_113 = (_e485 * ((_e482 * (1.5f + _e488)) + (0.02f * sin(((_e482 * 8f) - (_e494 * 0.4f))))));
let _e501 = rot_f((&param_113));
let _e502 = d_1;
d_1 = (_e502 * _e501);
}
let _e504 = kcRound;
if (_e504 > 0.5f) {
let _e507 = given.uTime;
param_114 = (_e507 * 0.011f);
let _e509 = rot_f((&param_114));
let _e510 = d_1;
d_1 = (_e510 * _e509);
}
if (_e485 > 0f) {
let _e514 = d_1[0u];
let _e516 = d_1[1u];
let _e522 = d_1[0u];
let _e524 = d_1[0u];
let _e526 = d_1;
let _e534 = kcStep;
let _e536 = kcN;
return vec2<f32>((((atan2(_e514, max((-(_e516) - ((((((0.3f * (1f - _e485)) * _e482) * _e482) * _e522) * _e524) / (dot(_e526, _e526) + 0.01f))), mix(0.01f, -9f, _e485))) / _e534) + (_e536 * 0.5f)) - 1.5f), _e481);
}
let _e544 = d_1[0u];
let _e546 = d_1[0u];
let _e548 = d_1;
let _e553 = d_1[1u];
d_1[1u] = (_e553 + (((((0.3f * _e482) * _e482) * _e544) * _e546) / (dot(_e548, _e548) + 0.01f)));
let _e555 = d_1[0u];
let _e556 = d_1[1u];
let _e560 = kcStep;
let _e562 = kcN;
return vec2<f32>((((atan2(_e555, max(-(_e556), 0.01f)) / _e560) + (_e562 * 0.5f)) - 1.5f), _e481);
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_115: f32;
var f_3: vec2<f32>;
var param_116: vec2<f32>;
var fs: vec2<f32>;
var param_117: vec2<f32>;
var ax: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var c_12: Kc;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: Kc;
var param_128: Kc;
var param_129: Kc;
var param_130: Kc;
var param_131: f32;
var param_132: Kc;
var param_133: Kc;
var param_134: Kc;
var param_135: Kc;
var param_136: f32;
var n_4: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: i32;
var param_141: f32;
var param_142: f32;
var n_5: vec3<f32>;
var param_143: vec3<f32>;
var param_144: f32;
var param_145: f32;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var n_6: vec3<f32>;
var param_150: f32;
var c_13: Kc;
var param_151: f32;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: Kc;
var param_156: f32;
var param_157: Kc;
var param_158: vec2<f32>;
var param_159: f32;
var param_160: Kc;
var param_161: f32;
var param_162: Kc;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: vec3<f32>;
var param_185: f32;
var param_186: f32;
var phi_3348_: bool;
var phi_5306_: vec2<f32>;
var phi_5307_: vec2<f32>;
var phi_5308_: f32;
var phi_5312_: vec2<f32>;
var phi_5313_: vec2<f32>;
var phi_5380_: f32;
var phi_5348_: f32;
var phi_5315_: vec2<f32>;
var phi_5316_: f32;
var phi_5374_: Kc;
var phi_5371_: Kc;
var phi_5320_: i32;
var phi_5317_: i32;
var phi_3770_: bool;
var phi_5389_: i32;
var phi_5387_: Kc;
var phi_5385_: Kc;
var phi_3814_: bool;
var phi_5424_: Kc;
var phi_5421_: Kc;
var phi_5396_: i32;
var phi_5423_: Kc;
var phi_5420_: Kc;
var phi_5395_: i32;
var phi_5373_: Kc;
var phi_5318_: i32;
var local: i32;
var phi_5372_: Kc;
var phi_5321_: i32;
var phi_3868_: bool;
var phi_5357_: f32;
var phi_5358_: f32;
var phi_3940_: bool;
var phi_3946_: bool;
var phi_5359_: f32;
var phi_4189_: bool;
var phi_5323_: f32;
var phi_5322_: i32;
var phi_4341_: bool;
var phi_5351_: f32;
var phi_4389_: bool;
var phi_5399_: f32;
var phi_5398_: f32;
var local_1: f32;
var phi_5324_: f32;
var phi_5325_: vec3<f32>;
var phi_5329_: f32;
var phi_5328_: vec3<f32>;
var phi_5336_: vec3<f32>;
var phi_5335_: f32;
var phi_5334_: vec3<f32>;
var phi_5333_: f32;
var phi_5337_: vec3<f32>;
var phi_5339_: vec3<f32>;
var phi_5338_: vec3<f32>;
var local_2: Kc;
var local_3: Kc;
var local_4: Kc;
let _e488 = given.uVar;
kcA = (_e488 < 0.5f);
let _e490 = kcA;
kcN = select(20f, 34f, _e490);
let _e493 = (*p_6)[1u];
let _e494 = fwidth(_e493);
kcPx = max(_e494, 0.00001f);
let _e497 = given.uEnergy;
kcAmp = (0.6f + (0.75f * _e497));
let _e502 = given.uOwn[0i];
if (_e502 != 0f) {
let _e505 = exp2((_e502 * 0.85f));
let _e506 = kcN;
kcN = floor(((_e506 / _e505) + 0.5f));
kcThick = _e505;
let _e510 = kcN;
kcStep = (2.04f / _e510);
let _e512 = kcN;
kcGap = (1.74f / _e512);
}
let _e514 = kcA;
phi_3348_ = _e514;
if _e514 {
let _e517 = given.uOwn[1i];
phi_3348_ = (_e517 > 0f);
}
let _e520 = phi_3348_;
if _e520 {
let _e521 = kcMid;
let _e524 = given.uOwn[1i];
kcMid = mix(_e521, vec2<f32>(0f, 0f), vec2(_e524));
let _e527 = kcArc;
kcArc = mix(_e527, 0.13f, _e524);
let _e529 = kcStep;
let _e530 = kcN;
kcStep = mix(_e529, (6.2831855f / _e530), _e524);
kcRound = step(0.99f, _e524);
}
let _e534 = kcA;
if !(_e534) {
let _e538 = given.uOwn[6i];
let _e541 = kcTop;
kcTop = (_e541 + (0.34f * max(_e538, 0f)));
}
let _e544 = given.uTravel;
let _e546 = sin((_e544 * 0.013f));
let _e548 = given.uSpace;
let _e550 = (0.75f + (0.5f * _e548));
let _e551 = kcA;
if _e551 {
let _e552 = (0.006f * _e546);
phi_5306_ = vec2<f32>((0.034f + _e552), (-0.03f + _e552));
} else {
phi_5306_ = vec2<f32>((0.04f + (0.004f * _e546)), (-0.02f + (0.006f * _e546)));
}
let _e562 = phi_5306_;
kcFall = (_e562 * _e550);
let _e564 = kcFall;
let _e567 = (-(_e564) / vec2(_e550));
kcSun = normalize(vec3<f32>(_e567.x, _e567.y, 0.034f));
let _e573 = given.uDrone;
let _e575 = kcAmp;
let _e579 = given.uTime;
let _e583 = (*p_6);
let _e584 = kcA;
phi_5307_ = _e583;
if _e584 {
let _e585 = kcMid;
let _e586 = (*p_6);
let _e587 = kcMid;
param_115 = ((0.0015f + ((0.016f * _e573) * _e575)) * sin((_e579 * 0.61f)));
let _e589 = rot_f((&param_115));
phi_5307_ = (_e585 + ((_e586 - _e587) * _e589));
}
let _e593 = phi_5307_;
let _e596 = given.uOwn[7i];
let _e597 = max(_e596, 0f);
let _e598 = kcFall;
let _e599 = (_e593 - _e598);
let _e600 = (_e597 > 0f);
phi_5312_ = _e599;
if _e600 {
let _e601 = kcA;
if _e601 {
let _e603 = kcMid[1u];
phi_5308_ = _e603;
} else {
let _e604 = kcTop;
phi_5308_ = _e604;
}
let _e606 = phi_5308_;
let _e607 = vec2<f32>(0f, _e606);
phi_5312_ = mix(_e599, ((_e607 + (((_e593 - _e607) - vec2<f32>(0.05f, -0.06f)) * 1.6f)) + vec2<f32>(0.013f, 0f)), vec2(_e597));
}
let _e616 = phi_5312_;
param_116 = _e593;
let _e617 = kcField_f((&param_116));
f_3 = _e617;
param_117 = _e616;
let _e618 = kcField_f((&param_117));
fs = _e618;
let _e620 = f_3[0u];
let _e621 = dpdx(_e620);
let _e622 = f_3[0u];
let _e623 = dpdy(_e622);
let _e626 = kcPx;
let _e628 = (vec2<f32>(_e621, -(_e623)) / vec2(_e626));
let _e632 = fs[0u];
let _e633 = dpdx(_e632);
let _e634 = fs[0u];
let _e635 = dpdy(_e634);
let _e639 = kcPx;
let _e641 = clamp((length(vec2<f32>(_e633, -(_e635))) / _e639), 1f, 60f);
let _e642 = kcRound;
phi_5380_ = clamp(length(_e628), 1f, 60f);
phi_5348_ = _e641;
phi_5315_ = _e628;
if (_e642 > 0.5f) {
let _e644 = f_3[0u];
let _e645 = kcN;
let _e647 = (_e644 + (_e645 * 0.5f));
let _e648 = kcN;
let _e652 = (_e647 - (floor((_e647 / _e648)) * _e648));
let _e653 = fs[0u];
let _e654 = kcN;
let _e656 = (_e653 + (_e654 * 0.5f));
let _e657 = kcN;
let _e661 = (_e656 - (floor((_e656 / _e657)) * _e657));
let _e662 = dpdx(_e652);
let _e663 = dpdy(_e652);
let _e666 = kcPx;
let _e668 = (vec2<f32>(_e662, -(_e663)) / vec2(_e666));
let _e669 = dpdx(_e661);
let _e670 = dpdy(_e661);
let _e673 = kcPx;
phi_5313_ = _e628;
if (dot(_e668, _e668) < dot(_e628, _e628)) {
phi_5313_ = _e668;
}
let _e680 = phi_5313_;
phi_5380_ = clamp(length(_e680), 1f, 60f);
phi_5348_ = clamp(min(_e641, length((vec2<f32>(_e669, -(_e670)) / vec2(_e673)))), 1f, 60f);
phi_5315_ = _e680;
}
let _e687 = phi_5380_;
let _e689 = phi_5348_;
let _e691 = phi_5315_;
let _e695 = (_e691 / vec2(max(length(_e691), 0.0001f)));
ax = _e695;
let _e697 = ax[1u];
let _e699 = ax[0u];
let _e701 = vec2<f32>(_e697, -(_e699));
let _e703 = given.uTone;
let _e705 = kcPx;
let _e706 = (mix(0.007f, 0.0016f, _e703) + _e705);
let _e707 = kcA;
let _e708 = select(0.022f, 0.024f, _e707);
let _e709 = f_3[0u];
param_118 = (_e709 - 0.5f);
let _e711 = kcLean_f((&param_118));
let _e712 = fs[0u];
param_119 = (_e712 - 0.5f);
let _e714 = kcLean_f((&param_119));
let _e715 = kcA;
if _e715 {
let _e716 = (*p_6)[1u];
let _e719 = (*p_6)[0u];
phi_5316_ = (((_e716 - 0.62f) + (0.5f * _e719)) + (0.03f * _e546));
} else {
let _e725 = (*p_6)[0u];
let _e728 = (*p_6)[1u];
phi_5316_ = (((-0.425f - (0.2f * _e725)) - _e728) + (0.03f * _e546));
}
let _e733 = phi_5316_;
param_120 = -0.012f;
param_121 = 0.012f;
param_122 = _e733;
let _e734 = kcS_f((&param_120), (&param_121), (&param_122));
kcSunIn = (1f - (0.95f * _e734));
let _e738 = given.uLevel;
kcSunC = (vec3<f32>(1f, 0.9f, 0.74f) * (0.95f + (0.1f * _e738)));
kcAirC = vec3<f32>(0.12f, 0.21f, 0.4f);
let _e742 = kcA;
kcFill = select(vec3<f32>(0.15f, 0.085f, 0.045f), vec3<f32>(0.15f, 0.12f, 0.085f), vec3(_e742));
let _e745 = (_e596 < 0f);
if _e745 {
let _e746 = (*p_6);
let _e747 = (_e746 - vec2<f32>(-0.4f, -0.05f));
let _e748 = dot(_e747, _e747);
let _e754 = -(_e596);
kcLamp = mix(1f, (0.06f + (1.5f * exp((_e748 * -3.2f)))), _e754);
let _e756 = kcSunIn;
kcSunIn = mix(_e756, 1f, _e754);
}
let _e760 = given.uOwn[3i];
let _e763 = kcRound;
if (((_e760 != 0f) || _e600) || (_e763 > 0.5f)) {
let _e766 = kcSunIn;
let _e769 = kcRound;
kcSunIn = mix(_e766, 1f, max(max(abs(_e760), _e597), _e769));
}
kcAcc = vec3<f32>(0f, 0f, 0f);
kcAl = 0f;
kcNear = -9f;
kcAx = _e695;
kcDn = _e701;
phi_5374_ = Kc(9f, 1f, 1f, 1f, 0f, 0f, 0f, 0f, 99i);
phi_5371_ = Kc(9f, 1f, 1f, 1f, 0f, 0f, 0f, 0f, 99i);
phi_5320_ = 0i;
phi_5317_ = 0i;
loop {
let _e773 = phi_5374_;
let _e775 = phi_5371_;
let _e777 = phi_5320_;
let _e779 = phi_5317_;
local_2 = _e773;
local = _e777;
local_4 = _e775;
if (_e779 < 2i) {
let _e781 = f_3[0u];
let _e783 = f_3[1u];
param_123 = (floor(((_e781 - ((_e711 * max(_e783, 0f)) * _e687)) - 0.5f)) + f32(_e779));
param_124 = _e617;
param_125 = _e687;
param_126 = _e711;
let _e792 = kcCord_f((&param_123), (&param_124), (&param_125), (&param_126));
c_12 = _e792;
let _e794 = c_12.code;
let _e795 = (_e794 == 99i);
phi_3770_ = _e795;
if !(_e795) {
let _e797 = f_3[1u];
phi_3770_ = (_e797 < (_e708 * -1.6f));
}
let _e802 = phi_3770_;
if _e802 {
phi_5423_ = _e773;
phi_5420_ = _e775;
phi_5395_ = _e777;
continue;
}
let _e804 = c_12.x;
let _e807 = c_12.r;
let _e809 = kcPx;
phi_5389_ = _e777;
phi_5387_ = _e775;
phi_5385_ = _e773;
if (abs(_e804) < ((_e807 * 2.4f) + _e809)) {
let _e812 = c_12;
param_127 = _e812;
param_128 = _e773;
param_129 = _e775;
kcKeep_f((&param_127), (&param_128), (&param_129));
let _e813 = param_128;
let _e814 = param_129;
phi_5389_ = (_e777 + 1i);
phi_5387_ = _e814;
phi_5385_ = _e813;
}
let _e817 = phi_5389_;
let _e819 = phi_5387_;
let _e821 = phi_5385_;
let _e822 = c_12;
param_130 = _e822;
let _e823 = f_3[1u];
param_131 = _e823;
let _e824 = kcSide_f((&param_130), (&param_131));
let _e825 = param_130;
c_12 = _e825;
phi_3814_ = _e824;
if _e824 {
let _e826 = c_12.x;
let _e828 = c_12.r;
let _e830 = kcPx;
phi_3814_ = (abs(_e826) < ((_e828 * 2.4f) + _e830));
}
let _e834 = phi_3814_;
phi_5424_ = _e821;
phi_5421_ = _e819;
phi_5396_ = _e817;
if _e834 {
let _e835 = c_12;
param_132 = _e835;
param_133 = _e821;
param_134 = _e819;
kcKeep_f((&param_132), (&param_133), (&param_134));
let _e836 = param_133;
let _e837 = param_134;
phi_5424_ = _e836;
phi_5421_ = _e837;
phi_5396_ = (_e817 + 1i);
}
let _e840 = phi_5424_;
let _e842 = phi_5421_;
let _e844 = phi_5396_;
phi_5423_ = _e840;
phi_5420_ = _e842;
phi_5395_ = _e844;
continue;
} else {
break;
}
continuing {
let _e846 = phi_5423_;
let _e848 = phi_5420_;
let _e850 = phi_5395_;
phi_5374_ = _e846;
phi_5371_ = _e848;
phi_5320_ = _e850;
phi_5317_ = (_e779 + 1i);
}
}
let _e1395 = local_2;
phi_5373_ = _e1395;
phi_5318_ = 0i;
loop {
let _e853 = phi_5373_;
let _e855 = phi_5318_;
let _e857 = local;
if (_e855 < min(_e857, 2i)) {
phi_5372_ = _e853;
if (_e855 > 0i) {
let _e1402 = local_4;
phi_5372_ = _e1402;
}
let _e862 = phi_5372_;
param_135 = _e862;
let _e864 = f_3[1u];
param_136 = _e864;
kcLay_f((&param_135), (&param_136));
local_3 = _e862;
continue;
} else {
break;
}
continuing {
let _e1397 = local_3;
phi_5373_ = _e1397;
phi_5318_ = (_e855 + 1i);
}
}
phi_5321_ = 0i;
loop {
let _e867 = phi_5321_;
let _e868 = (_e867 < 1i);
phi_3868_ = _e868;
if _e868 {
let _e870 = f_3[1u];
phi_3868_ = (abs((_e870 + 0.03f)) < 0.07f);
}
let _e875 = phi_3868_;
if _e875 {
let _e877 = (*p_6)[0u];
let _e878 = (_e877 + 0.39f);
let _e879 = (*p_6)[0u];
phi_5357_ = _e878;
if (abs((_e879 - 0.2175f)) < abs(_e878)) {
let _e884 = (*p_6)[0u];
phi_5357_ = (_e884 - 0.2175f);
}
let _e887 = phi_5357_;
let _e888 = (*p_6)[0u];
phi_5358_ = _e887;
if (abs((_e888 - 0.74f)) < abs(_e887)) {
let _e893 = (*p_6)[0u];
phi_5358_ = (_e893 - 0.74f);
}
let _e896 = phi_5358_;
let _e898 = f_3[1u];
let _e902 = ((_e896 + (0.12f * (_e898 + 0.029f))) * 95.2381f);
let _e905 = clamp(floor((_e902 + 2f)), 0f, 3f);
let _e907 = ((_e902 + 1.5f) - _e905);
let _e908 = (_e907 * 2f);
let _e909 = f_3[1u];
let _e914 = ((_e909 + 0.029f) + (0.003f * sin((_e905 * 2.4f))));
let _e915 = (_e914 * 19.230768f);
let _e916 = kcA;
let _e917 = !(_e916);
phi_3940_ = _e917;
if _e917 {
phi_3940_ = (abs(_e908) < 1.3f);
}
let _e921 = phi_3940_;
phi_3946_ = _e921;
if _e921 {
phi_3946_ = (abs(_e915) < 1.3f);
}
let _e925 = phi_3946_;
if _e925 {
let _e929 = sqrt(max((1f - (_e908 * _e908)), 0f));
let _e947 = normalize(vec3<f32>((_e907 * 1.8f), ((((_e914 * -19.230768f) * _e915) * _e915) * 1.2f), ((_e929 * 0.8f) + 0.2f)));
n_4 = _e947;
let _e955 = kcSunC;
let _e956 = kcSunIn;
let _e958 = kcSun;
let _e965 = kcAirC;
let _e967 = n_4[1u];
let _e972 = kcFill;
param_137 = max(((abs(_e908) - 1f) * 0.005f), (((abs(_e915) - 0.86f) - (0.16f * _e929)) * 0.052f));
let _e979 = kcCov_f((&param_137));
let _e980 = kcAl;
let _e982 = (_e979 * (1f - _e980));
let _e983 = kcLamp;
let _e986 = kcAcc;
kcAcc = (_e986 + (((((vec3<f32>(0.66f, 0.53f, 0.36f) * (1f + (0.2f * sin(((_e914 * 653.8461f) + (_e907 * 4f)))))) * (((((_e955 * _e956) * clamp(((dot(_e947, _e958) * 0.85f) + 0.15f), 0f, 1f)) * 1.1f) + (_e965 * (0.8f + (0.3f * _e967)))) + (_e972 * 0.5f))) * (0.3f + (0.7f * _e929))) * _e983) * _e982));
let _e988 = kcAl;
kcAl = (_e988 + _e982);
}
let _e990 = f_3[1u];
if (abs(_e990) < (_e708 + 0.004f)) {
let _e994 = f_3[0u];
let _e995 = kcA;
if _e995 {
let _e996 = kcStep;
let _e997 = kcArc;
phi_5359_ = (_e996 * _e997);
} else {
let _e999 = kcGap;
phi_5359_ = _e999;
}
let _e1001 = phi_5359_;
let _e1002 = (_e994 * _e1001);
let _e1003 = f_3[1u];
param_138 = (_e1003 / _e708);
param_139 = (_e1002 / _e708);
param_140 = 3i;
param_141 = 1f;
kcRope_f((&param_138), (&param_139), (&param_140), (&param_141));
let _e1006 = kcD;
param_142 = (_e1006 * _e708);
let _e1008 = kcCov_f((&param_142));
let _e1010 = kcNo[0u];
let _e1013 = kcNo[1u];
let _e1015 = ((_e701 * _e1010) + (_e695 * _e1013));
let _e1017 = kcNo[2u];
let _e1022 = normalize(vec3<f32>(_e1015.x, _e1015.y, max(_e1017, 0.02f)));
n_5 = _e1022;
let _e1023 = kcPly;
param_143 = select(vec3<f32>(0.66f, 0.53f, 0.36f), vec3<f32>(0.43f, 0.27f, 0.135f), vec3((_e1023 > 0.5f)));
param_144 = 3f;
let _e1027 = kcPly;
param_145 = _e1027;
let _e1028 = kcPaint_f((&param_143), (&param_144), (&param_145));
let _e1030 = kcGrain[1u];
let _e1033 = kcGrain[0u];
let _e1040 = f_3[1u];
param_146 = vec2<f32>((_e1002 * 90f), (_e1040 * 200f));
let _e1043 = noise_f((&param_146));
let _e1048 = kcSunC;
let _e1049 = kcSunIn;
let _e1051 = kcSun;
let _e1058 = kcAirC;
let _e1060 = n_5[1u];
let _e1065 = kcFill;
let _e1069 = kcDim;
let _e1072 = kcLamp;
let _e1075 = kcAl;
let _e1078 = kcAcc;
kcAcc = (_e1078 + ((((((_e1028 * ((1f + (0.12f * sin(((_e1030 * 6f) + (_e1033 * 4f))))) + (0.25f * (_e1043 - 0.5f)))) * (((((_e1048 * _e1049) * clamp(((dot(_e1022, _e1051) * 0.9f) + 0.1f), 0f, 1f)) * 1.2f) + (_e1058 * (0.8f + (0.3f * _e1060)))) + (_e1065 * 0.5f))) * mix(0.35f, 1f, _e1069)) * _e1072) * _e1008) * (1f - _e1075)));
let _e1080 = kcAl;
kcAl = max(_e1080, _e1008);
}
let _e1082 = f_3[1u];
let _e1084 = (*p_6)[0u];
let _e1089 = ((_e1082 + 0.05f) + (0.004f * sin(((_e1084 * 5f) + 1f))));
let _e1090 = (_e1089 * 33.333336f);
let _e1091 = kcA;
let _e1092 = !(_e1091);
phi_4189_ = _e1092;
if _e1092 {
phi_4189_ = (abs(_e1090) < 1.2f);
}
let _e1096 = phi_4189_;
if _e1096 {
let _e1097 = (*p_6)[0u];
let _e1100 = (*p_6);
param_147 = (_e1100 * 9f);
let _e1102 = noise_f((&param_147));
param_148 = vec2<f32>((_e1097 * 7f), ((_e1089 * 166.66669f) + (_e1102 * 2f)));
let _e1106 = noise_f((&param_148));
let _e1107 = (*p_6)[0u];
param_149 = vec2<f32>((_e1107 * 22f), (_e1089 * 566.6667f));
let _e1111 = noise_f((&param_149));
let _e1124 = normalize((vec3<f32>(0f, (_e1089 * -31.666668f), (sqrt(max((1f - (_e1090 * _e1090)), 0f)) + 0.03f)) + (vec3<f32>(0f, (_e1111 - 0.5f), 0f) * 0.5f)));
n_6 = _e1124;
let _e1130 = kcSunC;
let _e1131 = kcSunIn;
let _e1133 = kcSun;
let _e1138 = kcAirC;
let _e1140 = n_6[1u];
let _e1145 = kcFill;
let _e1146 = n_6[1u];
param_150 = ((abs(_e1090) - 1f) * 0.03f);
let _e1155 = kcCov_f((&param_150));
let _e1156 = kcAl;
let _e1158 = (_e1155 * (1f - _e1156));
let _e1159 = kcLamp;
let _e1162 = kcAcc;
kcAcc = (_e1162 + ((((mix(vec3<f32>(0.13f, 0.075f, 0.042f), vec3<f32>(0.3f, 0.2f, 0.13f), vec3(_e1106)) * (0.7f + (0.5f * _e1111))) * (((((_e1130 * _e1131) * clamp(dot(_e1124, _e1133), 0f, 1f)) * 1.3f) + (_e1138 * (0.8f + (0.4f * _e1140)))) + (_e1145 * (0.5f - (0.5f * _e1146))))) * _e1159) * _e1158));
let _e1164 = kcAl;
kcAl = (_e1164 + _e1158);
}
continue;
} else {
break;
}
continuing {
phi_5321_ = (_e867 + 1i);
}
}
let _e1167 = kcAl;
phi_5338_ = vec3<f32>(0f, 0f, 0f);
if (_e1167 < 0.995f) {
phi_5323_ = 0f;
phi_5322_ = 0i;
loop {
let _e1170 = phi_5323_;
let _e1172 = phi_5322_;
local_1 = _e1170;
if (_e1172 < 2i) {
let _e1174 = fs[0u];
let _e1176 = fs[1u];
param_151 = (floor(((_e1174 - ((_e714 * max(_e1176, 0f)) * _e689)) - 0.5f)) + f32(_e1172));
param_152 = _e618;
param_153 = _e689;
param_154 = _e714;
let _e1185 = kcCord_f((&param_151), (&param_152), (&param_153), (&param_154));
c_13 = _e1185;
let _e1187 = c_13.code;
let _e1188 = (_e1187 == 99i);
phi_4341_ = _e1188;
if !(_e1188) {
let _e1190 = fs[1u];
phi_4341_ = (_e1190 < -0.01f);
}
let _e1193 = phi_4341_;
if _e1193 {
phi_5398_ = _e1170;
continue;
}
let _e1195 = c_13.x;
let _e1198 = c_13.r;
phi_5351_ = _e1170;
if (abs(_e1195) < ((_e1198 * 2.4f) + _e706)) {
let _e1202 = c_13;
param_155 = _e1202;
let _e1203 = fs[1u];
param_156 = _e1203;
let _e1204 = kcKnot_f((&param_155), (&param_156));
let _e1205 = c_13;
param_157 = _e1205;
param_158 = _e618;
param_159 = _e706;
let _e1206 = kcHidden_f((&param_157), (&param_158), (&param_159));
phi_5351_ = max(_e1170, _e1206);
}
let _e1209 = phi_5351_;
let _e1210 = c_13;
param_160 = _e1210;
let _e1211 = fs[1u];
param_161 = _e1211;
let _e1212 = kcSide_f((&param_160), (&param_161));
let _e1213 = param_160;
c_13 = _e1213;
phi_4389_ = _e1212;
if _e1212 {
let _e1214 = c_13.x;
let _e1216 = c_13.r;
phi_4389_ = (abs(_e1214) < ((_e1216 * 2.4f) + _e706));
}
let _e1221 = phi_4389_;
phi_5399_ = _e1209;
if _e1221 {
kcSz = 0f;
let _e1222 = c_13;
param_162 = _e1222;
param_163 = _e618;
param_164 = _e706;
let _e1223 = kcHidden_f((&param_162), (&param_163), (&param_164));
phi_5399_ = max(_e1209, _e1223);
}
let _e1226 = phi_5399_;
phi_5398_ = _e1226;
continue;
} else {
break;
}
continuing {
let _e1228 = phi_5398_;
phi_5323_ = _e1228;
phi_5322_ = (_e1172 + 1i);
}
}
let _e1230 = -(_e706);
let _e1232 = fs[1u];
param_165 = _e706;
param_166 = _e1230;
param_167 = (abs(_e1232) - _e708);
let _e1235 = kcS_f((&param_165), (&param_166), (&param_167));
let _e1237 = local_1;
let _e1238 = max(_e1237, _e1235);
let _e1239 = kcA;
phi_5324_ = _e1238;
if !(_e1239) {
let _e1241 = fs[1u];
param_168 = _e706;
param_169 = _e1230;
param_170 = (abs((_e1241 + 0.05f)) - 0.03f);
let _e1245 = kcS_f((&param_168), (&param_169), (&param_170));
phi_5324_ = max(_e1238, _e1245);
}
let _e1248 = phi_5324_;
let _e1249 = (*p_6);
param_171 = _e1249;
let _e1250 = kcWall_f((&param_171), (&param_172));
let _e1251 = param_172;
let _e1252 = kcA;
if _e1252 {
phi_5325_ = vec3<f32>(0.1f, 0.2f, 0.42f);
} else {
let _e1253 = kcSunIn;
param_173 = 0f;
param_174 = 0.9f;
param_175 = (_e1253 * (1f - _e1248));
let _e1256 = kcS_f((&param_173), (&param_174), (&param_175));
phi_5325_ = mix(vec3<f32>(0.11f, 0.26f, 0.74f), vec3<f32>(0.12f, 0.18f, 0.26f), vec3(_e1256));
}
let _e1260 = phi_5325_;
phi_5329_ = _e1251;
phi_5328_ = _e1250;
if (_e760 > 0f) {
let _e1264 = given.uKind[0i];
param_176 = -0.6f;
param_177 = 0.6f;
let _e1267 = (*p_6)[1u];
param_178 = _e1267;
let _e1268 = kcS_f((&param_176), (&param_177), (&param_178));
phi_5329_ = (_e1251 * (1f - (0.6f * _e760)));
phi_5328_ = mix(_e1250, (vec3<f32>(0.006f, 0.007f, 0.01f) + (((_e1264 * 0.06f) * _e1264) * _e1268)), vec3(_e760));
}
let _e1277 = phi_5329_;
let _e1279 = phi_5328_;
phi_5336_ = _e1260;
phi_5335_ = _e1277;
phi_5334_ = _e1279;
phi_5333_ = _e1248;
if (_e760 < 0f) {
let _e1283 = given.uKind[0i];
let _e1286 = given.uKind[1i];
let _e1287 = (*p_6)[1u];
let _e1288 = (*p_6);
param_179 = ((_e1288 * vec2<f32>(1.5f, 3.4f)) + vec2<f32>(7f, 7f));
let _e1291 = noise_f((&param_179));
let _e1292 = (*p_6);
param_180 = (_e1292 * vec2<f32>(3.7f, 8f));
let _e1294 = noise_f((&param_180));
param_181 = -0.5f;
param_182 = 0.5f;
param_183 = (_e1287 + (0.3f * ((_e1291 + (0.5f * _e1294)) - 0.75f)));
let _e1300 = kcS_f((&param_181), (&param_182), (&param_183));
let _e1302 = mix(_e1283, _e1286, vec3(_e1300));
let _e1306 = vec3(-(_e760));
phi_5336_ = mix(_e1260, vec3<f32>(0.12f, 0.12f, 0.12f), _e1306);
phi_5335_ = (_e1277 * (1f + (0.95f * _e760)));
phi_5334_ = mix(_e1279, ((_e1302 * _e1302) * 0.95f), _e1306);
phi_5333_ = (_e1248 * (1f + ((0.85f * _e760) * (1f - _e597))));
}
let _e1318 = phi_5336_;
let _e1320 = phi_5335_;
let _e1322 = phi_5334_;
let _e1324 = phi_5333_;
let _e1327 = kcSunC;
let _e1328 = kcSunIn;
let _e1339 = (_e1322 * (((((_e1327 * _e1328) * (1f - (_e1324 * (1f - _e597)))) * (0.86f + _e1320)) + (_e1318 * (1f + (0.4f * _e1320)))) + vec3<f32>(0.03f, 0.02f, 0.01f)));
phi_5337_ = _e1339;
if _e600 {
let _e1340 = fs[0u];
param_184 = vec3<f32>(0.2f, 0.2f, 0.2f);
param_185 = floor(_e1340);
param_186 = 0f;
let _e1342 = kcPaint_f((&param_184), (&param_185), (&param_186));
phi_5337_ = mix(_e1339, ((_e1339 * 0.42f) + (_e1342 * 0.22f)), vec3(((_e1324 * _e597) * 0.9f)));
}
let _e1351 = phi_5337_;
phi_5339_ = _e1351;
if _e745 {
let _e1352 = kcLamp;
phi_5339_ = (_e1351 * _e1352);
}
let _e1355 = phi_5339_;
phi_5338_ = _e1355;
}
let _e1357 = phi_5338_;
let _e1358 = kcAl;
let _e1361 = kcAcc;
let _e1362 = ((_e1357 * (1f - _e1358)) + _e1361);
return pow(clamp((_e1362 * (vec3<f32>(1f, 1f, 1f) + (_e1362 * 0.12f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_187: f32;
var phi_5430_: f32;
let _e410 = given.uStand[0u];
param_187 = _e410;
let _e411 = rot_f((&param_187));
let _e412 = (*p_7);
(*p_7) = (_e411 * _e412);
let _e416 = given.uBend[0u];
if (_e416 > 1.5f) {
let _e418 = (6.2831855f / _e416);
let _e419 = (*p_7);
let _e420 = length(_e419);
if (_e420 > 0.00001f) {
let _e423 = (*p_7)[1u];
let _e425 = (*p_7)[0u];
phi_5430_ = atan2(_e423, _e425);
} else {
phi_5430_ = 0f;
}
let _e428 = phi_5430_;
let _e435 = abs(((_e428 - (floor((_e428 / _e418)) * _e418)) - (3.1415927f / _e416)));
(*p_7) = (vec2<f32>(cos(_e435), sin(_e435)) * _e420);
}
let _e442 = given.uBend[1u];
let _e444 = (*p_7);
let _e445 = (*p_7);
let _e450 = (*p_7);
(*p_7) = (_e450 * max(0.2f, (1f + ((0.55f * _e442) * dot(_e444, _e445)))));
let _e454 = given.uBend[2u];
let _e457 = (*p_7)[1u];
let _e460 = given.uTime;
let _e464 = (*p_7)[1u];
let _e472 = (*p_7)[0u];
let _e477 = (*p_7)[0u];
let _e486 = (*p_7);
(*p_7) = (_e486 + (vec2<f32>((sin(((_e457 * 9f) + (_e460 * 0.53f))) + (0.6f * sin(((_e464 * 21f) - (_e460 * 0.71f))))), (sin(((_e472 * 8f) - (_e460 * 0.47f))) + (0.6f * sin(((_e477 * 19f) + (_e460 * 0.67f)))))) * (0.02f * _e454)));
let _e488 = (*p_7);
let _e491 = given.uStand[3u];
let _e495 = given.uStand;
return ((_e488 / vec2(_e491)) + _e495.yz);
}
fn main_1() {
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec3<f32>;
var param_191: vec2<f32>;
var param_192: vec3<f32>;
var param_193: f32;
var param_194: vec3<f32>;
var param_195: vec2<f32>;
var phi_5223_: vec2<f32>;
var phi_5224_: vec3<f32>;
kcMid = vec2<f32>(-0.14f, 0.95f);
kcArc = 0.63f;
kcStep = 0.06f;
kcGap = 0.087f;
kcTop = 0.33f;
kcThick = 1f;
kcRound = 0f;
kcBead = 0f;
kcLamp = 1f;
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
phi_5223_ = _e438;
if _e441 {
param_188 = _e438;
let _e442 = worldStand_f((&param_188));
phi_5223_ = _e442;
}
let _e444 = phi_5223_;
param_189 = _e444;
let _e445 = render_f((&param_189));
let _e446 = max(_e445, vec3<f32>(0f, 0f, 0f));
phi_5224_ = _e446;
if _e441 {
param_190 = _e446;
param_191 = _e433;
let _e447 = worldColour_f((&param_190), (&param_191));
phi_5224_ = _e447;
}
let _e449 = phi_5224_;
param_192 = _e449;
let _e451 = given.uHue;
param_193 = _e451;
let _e452 = hueShift_f((&param_192), (&param_193));
param_194 = _e452;
let _e453 = grade_f((&param_194));
let _e455 = given.uTime;
param_195 = (_e427 + vec2((fract(_e455) * 91.7f)));
let _e460 = hash21_f((&param_195));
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
