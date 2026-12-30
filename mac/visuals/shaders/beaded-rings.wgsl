struct BrHit {
ball: vec4<f32>,
ax: vec3<f32>,
t: f32,
cov: f32,
j: f32,
r: f32,
f: i32,
what: i32,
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
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> brG1_: vec2<f32>;
var<private> brG2_: vec2<f32>;
var<private> brN: vec3<f32>;
var<private> brM: mat3x3<f32>;
var<private> brSinL: vec4<f32>;
var<private> brCosL: vec4<f32>;
var<private> brLine: vec3<f32>;
var<private> brR: vec4<f32>;
var<private> brR2_: vec2<f32>;
var<private> brI: i32;
var<private> brLineF: vec4<f32>;
var<private> brCh: array<f32, 6>;
var<private> brSh: array<f32, 6>;
var<private> brBd: array<f32, 6>;
var<private> brCreep: f32;
var<private> brBig: array<f32, 6>;
var<private> brSmall: array<f32, 6>;
var<private> brPx: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> brThr: f32;
var<private> brG: vec3<f32>;
var<private> brA0_: vec3<f32>;
var<private> brA1_: vec3<f32>;
var<private> brAG: vec3<f32>;
var<private> brLv: array<f32, 6>;
var<private> brL: vec3<f32>;
var<private> brKey: vec3<f32>;
var<private> brSky: vec3<f32>;
var<private> brFog: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e333 = (*p);
(*p) = fract((_e333 * vec2<f32>(105.354f, 406.228f)));
let _e336 = (*p);
let _e337 = (*p);
let _e340 = (*p);
(*p) = (_e340 + vec2(dot(_e336, (_e337 + vec2<f32>(47.04f, 47.04f)))));
let _e344 = (*p)[0u];
let _e346 = (*p)[1u];
return fract((_e344 * _e346));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e333 = (*c);
let _e341 = (*c)[2u];
let _e345 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e333.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e345)) * _e341);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e335 = (*c_1);
let _e340 = (*c_1);
let _e346 = (*c_1)[2u];
let _e348 = (*c_1)[1u];
let _e351 = mix(vec4<f32>(_e335.z, _e335.y, -1f, 0.6666667f), vec4<f32>(_e340.y, _e340.z, 0f, -0.33333334f), vec4(step(_e346, _e348)));
q = _e351;
let _e354 = (*c_1)[0u];
let _e359 = (*c_1)[0u];
let _e364 = q[0u];
let _e365 = (*c_1)[0u];
r = mix(vec4<f32>(_e351.x, _e351.y, _e351.w, _e354), vec4<f32>(_e359, _e351.y, _e351.z, _e351.x), vec4(step(_e364, _e365)));
let _e370 = r[0u];
let _e372 = r[3u];
let _e374 = r[1u];
let _e376 = (_e370 - min(_e372, _e374));
let _e378 = r[2u];
let _e379 = r[3u];
let _e380 = r[1u];
let _e387 = r[0u];
let _e390 = r[0u];
return vec3<f32>(abs((_e378 + ((_e379 - _e380) / ((6f * _e376) + 0.000001f)))), (_e376 / (_e387 + 0.000001f)), _e390);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3720_: bool;
let _e337 = given.uCalm;
let _e338 = (_e337 <= 0f);
phi_3720_ = _e338;
if _e338 {
let _e340 = given.uPull;
phi_3720_ = (_e340 <= 0f);
}
let _e343 = phi_3720_;
if _e343 {
let _e344 = (*c_2);
return _e344;
}
let _e345 = (*c_2);
param = _e345;
let _e346 = gradeToHsv_f((&param));
h = _e346;
let _e348 = given.uArcMid;
let _e350 = given.uArcWide;
let _e352 = h[0u];
let _e360 = h[1u];
let _e363 = h[2u];
param_1 = vec3<f32>(fract((_e348 + (_e350 * sin((6.2831855f * (_e352 - 0.32f)))))), (_e360 * 0.9f), _e363);
let _e365 = gradeToRgb_f((&param_1));
let _e366 = (*c_2);
let _e368 = given.uPull;
(*c_2) = mix(_e366, _e365, vec3(_e368));
let _e371 = (*c_2);
let _e373 = (*c_2);
(*c_2) = mix(_e373, vec3(dot(_e371, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e337));
let _e377 = min(_e337, 0.5f);
let _e378 = (*c_2);
return ((_e378 * (1f - (0.2f * _e377))) + vec3((0.024f * _e377)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e334 = (*turn);
let _e335 = (_e334 * 6.2831855f);
let _e336 = cos(_e335);
let _e337 = (*c_3);
let _e339 = (*c_3);
let _e344 = (*c_3);
return (((_e337 * _e336) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e339) * sin(_e335))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e344)) * (1f - _e336)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e333 = (*c_4);
return dot(_e333, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4067_: f32;
var phi_4068_: vec3<f32>;
var phi_4069_: f32;
let _e337 = (*c_5);
let _e341 = given.uTouch[0u];
(*c_5) = (min(_e337, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e341)));
let _e345 = (*c_5);
let _e348 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e345, vec3((1f + (select(1.1f, 0.7f, (_e348 < 0f)) * _e348)))), vec3<f32>(0f, 0f, 0f));
let _e356 = (*c_5);
param_2 = _e356;
let _e357 = worldLight_f((&param_2));
let _e360 = given.uTouch[3u];
phi_4067_ = _e357;
if (_e360 > 0f) {
let _e362 = (*c_5);
(*c_5) = max((_e362 + vec3((_e360 * (1f - (2f * min(_e357, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e370 = (*c_5);
param_3 = _e370;
let _e371 = worldLight_f((&param_3));
phi_4067_ = _e371;
}
let _e373 = phi_4067_;
let _e375 = given.uToned;
if (_e375 > 0f) {
let _e377 = clamp(_e373, 0f, 1f);
if (_e377 < 0.5f) {
let _e381 = given.uTones[0i];
let _e384 = given.uTones[1i];
phi_4068_ = mix(_e381, _e384, vec3(smoothstep(0f, 0.5f, _e377)));
} else {
let _e390 = given.uTones[1i];
let _e393 = given.uTones[2i];
phi_4068_ = mix(_e390, _e393, vec3(smoothstep(0.5f, 1f, _e377)));
}
let _e398 = phi_4068_;
let _e399 = (*c_5);
(*c_5) = mix(_e399, _e398, vec3(_e375));
}
let _e402 = (*c_5);
param_4 = _e402;
let _e403 = worldLight_f((&param_4));
let _e405 = (*c_5);
let _e408 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e403), _e405, vec3((1f + (select(1.2f, 1f, (_e408 < 0f)) * _e408)))), vec3<f32>(0f, 0f, 0f));
let _e418 = given.uMist[3u];
if (_e418 > 0f) {
let _e421 = (*p_1)[1u];
let _e423 = clamp((0.5f + _e421), 0f, 1f);
let _e425 = given.uMistFrom;
if (_e425 < 0f) {
phi_4069_ = mix(1f, (1f - _e423), -(_e425));
} else {
phi_4069_ = mix(1f, _e423, _e425);
}
let _e432 = phi_4069_;
let _e433 = (*c_5);
let _e435 = given.uMist;
(*c_5) = mix(_e433, _e435.xyz, vec3(clamp((_e418 * mix(1f, (1.4f * _e432), abs(_e425))), 0f, 1f)));
}
let _e444 = (*c_5);
let _e446 = given.uEdge;
let _e447 = (*p_1);
return (_e444 * (1f - (_e446 * smoothstep(0.3f, 1.05f, length((_e447 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e333 = (*light);
(*light) = max(_e333, vec3<f32>(0f, 0f, 0f));
let _e335 = (*light);
let _e336 = (*light);
let _e340 = (*light);
(*light) = ((_e335 * (vec3<f32>(1f, 1f, 1f) + (_e336 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e340));
let _e343 = (*light);
return pow(_e343, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn brMap_f(x: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> f32 {
var v: vec4<f32>;
var a: vec4<f32>;
var q_1: vec2<f32>;
var o: vec2<f32>;
var c_6: vec4<f32>;
var c2_: vec2<f32>;
var phi_3894_: f32;
var phi_3895_: f32;
var phi_3896_: f32;
var phi_3897_: f32;
var phi_3898_: f32;
let _e340 = (*k);
let _e341 = (*x);
let _e342 = (_e341 * _e340);
let _e343 = (*k);
let _e348 = vec4<f32>(_e342.x, _e342.y, _e342.z, (1f - _e343));
v = _e348;
a = (_e348 * _e348);
let _e350 = brM;
let _e352 = v[0u];
let _e354 = v[2u];
let _e357 = v[1u];
let _e359 = v[3u];
let _e363 = v[0u];
let _e364 = v[3u];
let _e366 = v[1u];
let _e367 = v[2u];
let _e372 = a[0u];
let _e374 = a[1u];
let _e377 = a[2u];
let _e380 = a[3u];
brN = (_e350 * vec3<f32>((2f * ((_e352 * _e354) + (_e357 * _e359))), (2f * ((_e363 * _e364) - (_e366 * _e367))), (((_e372 + _e374) - _e377) - _e380)));
let _e384 = brN;
q_1 = abs(_e384.xy);
let _e388 = q_1[0u];
let _e390 = q_1[1u];
let _e392 = q_1[0u];
let _e393 = q_1[1u];
let _e396 = vec2<f32>(max(_e388, _e390), ((_e392 + _e393) * 0.70711f));
o = _e396;
let _e398 = brSinL;
let _e401 = brN[2u];
let _e402 = brCosL;
let _e407 = max((vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f) - (((_e396.xxyx * _e398) + (_e402 * _e401)) * 0.5f)), vec4<f32>(0f, 0f, 0f, 0f));
let _e409 = o[1u];
let _e411 = brSinL[3u];
let _e413 = brN[2u];
let _e415 = brCosL[3u];
let _e420 = brN;
let _e421 = brLine;
let _e426 = max(vec2<f32>((0.5f - (0.5f * ((_e409 * _e411) + (_e413 * _e415)))), (0.5f - (0.5f * dot(_e420, _e421)))), vec2<f32>(0f, 0f));
let _e431 = brR;
c_6 = ((sqrt(_e407) * (vec4<f32>(1f, 1f, 1f, 1f) + (_e407 * 0.1667f))) - _e431);
let _e437 = brR2_;
c2_ = ((sqrt(_e426) * (vec2<f32>(1f, 1f) + (_e426 * 0.1667f))) - _e437);
let _e440 = c_6[0u];
brI = 0i;
let _e442 = c_6[1u];
phi_3894_ = _e440;
if (_e442 < _e440) {
let _e444 = c_6[1u];
brI = 1i;
phi_3894_ = _e444;
}
let _e446 = phi_3894_;
let _e448 = c_6[2u];
phi_3895_ = _e446;
if (_e448 < _e446) {
let _e450 = c_6[2u];
brI = 2i;
phi_3895_ = _e450;
}
let _e452 = phi_3895_;
let _e454 = c_6[3u];
phi_3896_ = _e452;
if (_e454 < _e452) {
let _e456 = c_6[3u];
brI = 3i;
phi_3896_ = _e456;
}
let _e458 = phi_3896_;
let _e460 = c2_[0u];
phi_3897_ = _e458;
if (_e460 < _e458) {
let _e462 = c2_[0u];
brI = 4i;
phi_3897_ = _e462;
}
let _e464 = phi_3897_;
let _e466 = c2_[1u];
phi_3898_ = _e464;
if (_e466 < _e464) {
let _e468 = c2_[1u];
brI = 5i;
phi_3898_ = _e468;
}
let _e470 = phi_3898_;
return _e470;
}
fn brOpen_f(x_1: ptr<function, vec3<f32>>) -> f32 {
var param_5: vec3<f32>;
var param_6: f32;
let _e335 = (*x_1);
let _e336 = (*x_1);
let _e340 = (*x_1);
param_5 = _e340;
param_6 = (2f / (1f + dot(_e335, _e336)));
let _e341 = brMap_f((&param_5), (&param_6));
return _e341;
}
fn brPaint_f(k_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e333 = (*k_1);
let _e334 = (*k_1);
(*k_1) = (_e334 * _e333);
let _e336 = (*k_1);
let _e337 = dot(_e336, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e339 = (*k_1);
return (((clamp(mix(vec3(_e337), _e339, vec3<f32>(0.8f, 0.8f, 0.8f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * vec3<f32>(1f, 0.86f, 0.72f)) * 0.24f) / vec3(max(0.24f, (_e337 + 0.05f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_185_: bool;
var phi_192_: bool;
var phi_199_: bool;
let _e334 = (*uv)[0u];
let _e335 = (_e334 < 0f);
phi_185_ = _e335;
if !(_e335) {
let _e337 = (*uv)[0u];
phi_185_ = (_e337 > 1f);
}
let _e340 = phi_185_;
phi_192_ = _e340;
if !(_e340) {
let _e343 = (*uv)[1u];
phi_192_ = (_e343 < 0f);
}
let _e346 = phi_192_;
phi_199_ = _e346;
if !(_e346) {
let _e349 = (*uv)[1u];
phi_199_ = (_e349 > 1f);
}
let _e352 = phi_199_;
if _e352 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e353 = (*uv);
let _e354 = textureSample(uMapT, uMapS, _e353);
return _e354;
}
fn brShade_f(h_1: ptr<function, BrHit>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_7: vec2<f32>;
var here: vec4<f32>;
var param_8: vec2<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var phi_3910_: vec3<f32>;
var phi_3911_: f32;
var phi_3955_: vec3<f32>;
var phi_3926_: f32;
var phi_3912_: i32;
var phi_3913_: i32;
var phi_3914_: i32;
var phi_3915_: vec3<f32>;
var phi_1546_: bool;
var phi_3918_: vec3<f32>;
var phi_3916_: vec3<f32>;
var phi_3917_: vec3<f32>;
var phi_3920_: vec3<f32>;
var phi_3919_: vec3<f32>;
var phi_3933_: vec3<f32>;
var phi_3935_: vec3<f32>;
var phi_1731_: bool;
var phi_3944_: vec3<f32>;
var phi_3943_: vec3<f32>;
var phi_3941_: f32;
var phi_3964_: vec3<f32>;
var phi_3965_: vec3<f32>;
let _e346 = (*ro);
let _e347 = (*rd);
let _e349 = (*h_1).t;
let _e351 = (_e346 + (_e347 * _e349));
let _e353 = (*h_1).what;
if (_e353 == 3i) {
let _e356 = (*h_1).ax;
let _e357 = (*rd);
let _e358 = (*h_1).ax;
let _e361 = (*rd);
phi_3910_ = ((_e356 * dot(_e357, _e358)) - _e361);
} else {
let _e364 = (*h_1).ball;
phi_3910_ = (_e351 - _e364.xyz);
}
let _e368 = phi_3910_;
let _e369 = normalize(_e368);
let _e370 = (*h_1).what;
let _e371 = (_e370 == 3i);
let _e372 = (*h_1).what;
let _e373 = (_e372 == 2i);
if _e371 {
phi_3911_ = 0f;
} else {
let _e375 = (*h_1).ax;
phi_3911_ = abs(dot(_e369, _e375));
}
let _e379 = phi_3911_;
let _e381 = (*h_1).j;
let _e384 = (*h_1).r;
let _e387 = (*h_1).f;
param_7 = vec2<f32>((_e381 + 3f), (((_e384 * 3f) + f32(_e387)) + 11f));
let _e392 = hash21_f((&param_7));
let _e395 = given.uOwn[7i];
let _e396 = (2f * _e395);
let _e398 = clamp((_e396 - 1f), 0f, 1f);
phi_3955_ = _e369;
phi_3926_ = _e379;
if ((_e398 > 0f) && !(_e371)) {
let _e403 = (*h_1).ball;
let _e405 = (_e351 - _e403.xyz);
let _e407 = (*h_1).ax;
let _e408 = dot(_e405, _e407);
let _e411 = (1f - (0.66f * _e398));
let _e414 = (*h_1).ball[3u];
let _e419 = (*h_1).ax;
phi_3955_ = normalize(((_e405 + (_e419 * (_e408 * ((1f / (_e411 * _e411)) - 1f)))) + vec3<f32>(0.000001f, 0.000001f, 0.000001f)));
phi_3926_ = ((abs(_e408) / max((_e411 * _e414), 0.0001f)) * 0.97f);
}
let _e429 = phi_3955_;
let _e431 = phi_3926_;
let _e432 = (*h_1).f;
if (_e432 == 0i) {
phi_3914_ = 0i;
} else {
let _e434 = (*h_1).f;
if (_e434 == 1i) {
phi_3913_ = 1i;
} else {
let _e436 = (*h_1).f;
if (_e436 == 3i) {
phi_3912_ = 2i;
} else {
let _e438 = (*h_1).f;
phi_3912_ = select(4i, 3i, (_e438 == 2i));
}
let _e442 = phi_3912_;
phi_3913_ = _e442;
}
let _e444 = phi_3913_;
phi_3914_ = _e444;
}
let _e446 = phi_3914_;
let _e447 = (*h_1).f;
let _e449 = brLv[_e447];
let _e452 = given.uOwn[2i];
let _e454 = max(-(_e452), 0f);
let _e455 = max(_e452, 0f);
let _e456 = vec3(_e454);
let _e458 = vec3(_e455);
let _e459 = mix(mix(vec3<f32>(0.68f, 0.57f, 0.42f), vec3<f32>(0.035f, 0.032f, 0.036f), _e456), vec3<f32>(0.2f, 0.56f, 0.5f), _e458);
let _e461 = mix(mix(vec3<f32>(0.36f, 0.075f, 0.025f), vec3<f32>(0.62f, 0.15f, 0.09f), _e456), vec3<f32>(0.75f, 0.74f, 0.66f), _e458);
let _e463 = mix(mix(vec3<f32>(0.06f, 0.085f, 0.11f), vec3<f32>(0.6f, 0.52f, 0.4f), _e456), vec3<f32>(0.02f, 0.15f, 0.3f), _e458);
let _e464 = (*h_1).f;
if (_e464 == 1i) {
phi_3915_ = _e463;
} else {
let _e466 = (*h_1).f;
phi_3915_ = select(_e459, _e461, vec3(((_e466 == 2i) && (_e392 > 0.75f))));
}
let _e473 = phi_3915_;
phi_3918_ = _e473;
if _e373 {
let _e474 = (*h_1).f;
let _e475 = (_e474 == 3i);
phi_1546_ = _e475;
if !(_e475) {
let _e477 = (*h_1).f;
phi_1546_ = (_e477 == 0i);
}
let _e480 = phi_1546_;
phi_3918_ = select(_e461, _e463, vec3(_e480));
}
let _e484 = phi_3918_;
let _e485 = (*h_1).f;
phi_3917_ = _e484;
if (_e485 == 4i) {
if _e373 {
phi_3916_ = _e459;
} else {
phi_3916_ = mix(_e461, _e463, vec3(step(0.5f, _e392)));
}
let _e491 = phi_3916_;
phi_3917_ = _e491;
}
let _e493 = phi_3917_;
let _e494 = (*h_1).j;
let _e495 = (*h_1).f;
let _e497 = brBd[_e495];
let _e500 = (*h_1).f;
param_8 = vec2<f32>((_e494 / (2f * _e497)), ((f32(_e500) + 0.6f) * 0.16666667f));
let _e505 = piece_f((&param_8));
here = _e505;
let _e508 = given.uKind[_e446];
param_9 = _e508;
let _e509 = brPaint_f((&param_9));
let _e516 = here[3u];
param_10 = (_e505.xyz / vec3(max(_e516, 0.05f)));
let _e520 = brPaint_f((&param_10));
let _e521 = here[3u];
let _e529 = (mix(mix(_e493, _e509, vec3((select(0.2f, 0.42f, _e373) * _e449))), _e520, vec3((0.45f * _e521))) * (0.84f + (0.3f * fract((_e392 * 7f)))));
let _e530 = clamp(_e396, 0f, 1f);
phi_3935_ = _e529;
if (_e530 > 0f) {
param_11 = _e508;
let _e532 = brPaint_f((&param_11));
let _e536 = ((_e446 + 1i) + i32((_e392 * 2f)));
let _e546 = given.uKind[(_e536 - (i32(floor((f32(_e536) / f32(5i)))) * 5i))];
param_12 = _e546;
let _e547 = brPaint_f((&param_12));
let _e548 = (*h_1).f;
phi_3920_ = _e532;
phi_3919_ = _e547;
if (_e548 == 5i) {
let _e552 = given.uKind[3i];
param_13 = _e552;
let _e553 = brPaint_f((&param_13));
let _e556 = given.uKind[4i];
param_14 = _e556;
let _e557 = brPaint_f((&param_14));
phi_3920_ = _e553;
phi_3919_ = _e557;
}
let _e559 = phi_3920_;
let _e561 = phi_3919_;
let _e569 = mix(select(_e559, _e561, vec3(_e373)), vec3<f32>(0.78f, 0.72f, 0.6f), vec3((step(0.86f, fract((_e392 * 13f))) * 0.85f)));
phi_3933_ = _e569;
if !(_e373) {
phi_3933_ = mix(_e569, mix(_e561, vec3<f32>(0.8f, 0.74f, 0.62f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((0.8f * smoothstep(0.02f, 0.07f, (0.15f - abs((_e431 - 0.52f))))) * step(0.45f, fract((_e392 * 5f))))));
}
let _e584 = phi_3933_;
let _e587 = here[3u];
phi_3935_ = mix(_e529, (_e584 * ((0.75f + (0.45f * _e449)) + (0.3f * _e587))), vec3((_e530 * 0.94f)));
}
let _e595 = phi_3935_;
let _e596 = (*h_1).f;
let _e597 = (_e596 == 5i);
phi_1731_ = _e597;
if _e597 {
let _e599 = given.uVar;
phi_1731_ = (_e599 > 0.5f);
}
let _e602 = phi_1731_;
phi_3944_ = _e595;
if _e602 {
let _e606 = given.uKeys;
let _e609 = given.uMic;
phi_3944_ = mix(_e595, select(_e461, _e463, vec3(_e373)), vec3((0.9f * clamp(((1.2f * _e606) + _e609), 0f, 1f))));
}
let _e616 = phi_3944_;
phi_3943_ = _e616;
if _e371 {
phi_3943_ = vec3<f32>(0.1f, 0.085f, 0.07f);
}
let _e618 = phi_3943_;
let _e621 = (0.5f * (1f + dot(_e351, _e351)));
if _e373 {
phi_3941_ = 0f;
} else {
phi_3941_ = ((1f - smoothstep(0.045f, 0.075f, _e431)) * step(0.72f, fract((_e392 * 3f))));
}
let _e629 = phi_3941_;
let _e632 = (_e618 * (1f - (0.45f * _e629)));
let _e633 = smoothstep(2.5f, 7f, _e621);
param_15 = (_e351 + ((_e429 * 0.26f) * _e621));
let _e640 = brOpen_f((&param_15));
let _e645 = ((1f - (0.75f * smoothstep(0.6f, 1f, _e431))) * mix(clamp((0.25f + (_e640 * 4.166667f)), 0f, 1f), 0.8f, _e633));
let _e646 = brL;
param_16 = (_e351 + ((((_e646 * 0.75f) + (_e429 * 0.25f)) * 0.34f) * _e621));
let _e653 = brOpen_f((&param_16));
let _e657 = mix(clamp((0.12f + (_e653 * 5.882353f)), 0f, 1f), 0.8f, _e633);
let _e658 = brL;
let _e661 = given.uTone;
let _e663 = brKey;
let _e671 = brSky;
let _e679 = (*rd);
let _e681 = (1f + dot(_e429, _e679));
let _e683 = brAG;
let _e686 = (*rd);
let _e687 = brG;
let _e694 = brL;
let _e695 = (*rd);
let _e699 = max(dot(_e429, normalize((_e694 - _e695))), 0f);
let _e700 = (_e699 * _e699);
let _e701 = (_e700 * _e700);
let _e702 = (_e701 * _e701);
let _e703 = brKey;
let _e711 = (((((0.5f * _e455) + (0.15f * _e454)) * _e702) * _e702) * _e702);
let _e718 = (((_e632 * ((((_e663 * smoothstep(-(mix(0.4f, 0.12f, _e661)), 1f, dot(_e429, _e658))) * _e657) * (0.4f + (0.6f * _e645))) + ((_e671 * (0.55f + (0.45f * _e429.z))) * _e645))) + (((((_e632 * _e683) * (_e681 * _e681)) * max(dot(_e686, _e687), 0f)) * 0.9f) * _e645)) + (((_e703 * _e657) * (_e702 * (0.02f + _e711))) * select(1f, 0f, _e371)));
let _e719 = (*h_1).f;
phi_3964_ = _e718;
if (_e719 == 1i) {
let _e721 = (*h_1).j;
let _e723 = brBd[1i];
let _e726 = brCreep;
let _e730 = given.uHits;
let _e735 = fract(((((_e721 / (2f * _e723)) + (_e726 * 0.15915494f)) - (0.5f * (1f - _e730))) + 0.02f));
let _e739 = given.uKind[4i];
let _e747 = given.uOwn[3i];
let _e749 = max(-(_e747), 0f);
let _e755 = given.uOwn[0i];
let _e757 = max(-(_e755), 0f);
let _e767 = (*rd);
phi_3964_ = (_e718 + (((((mix(_e739, vec3<f32>(1f, 0.8f, 0.5f), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e730) * exp((((((0.5f - _e735) * (_e735 - 0.5f)) * 600f) * (1f - (0.93f * _e749))) * (1f - (0.85f * _e757))))) * 1.7f) * ((1f + _e749) + _e757)) * max((0.15f - (0.85f * dot(_e429, _e767))), 0f)));
}
let _e775 = phi_3964_;
let _e776 = (*h_1).f;
phi_3965_ = _e775;
if (_e776 == 5i) {
let _e779 = given.uKeys;
let _e782 = given.uMic;
let _e786 = given.uVar;
let _e789 = given.uCue;
phi_3965_ = (_e775 + ((_e632 * (mix(((_e779 * 0.8f) + (_e782 * 0.5f)), 0f, _e786) + (_e789 * 0.6f))) * vec3<f32>(1.2f, 1f, 0.75f)));
}
let _e796 = phi_3965_;
return _e796;
}
fn brAir_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e333 = (*rd_1);
let _e334 = brG;
let _e336 = max(dot(_e333, _e334), 0f);
let _e337 = (_e336 * _e336);
let _e338 = (_e337 * _e337);
let _e339 = brA0_;
let _e340 = brA1_;
let _e342 = (*rd_1)[1u];
let _e346 = brAG;
let _e349 = ((0.84f * _e338) * _e338);
return (mix(_e339, _e340, vec3(smoothstep(-0.7f, 0.7f, _e342))) + (_e346 * (_e338 * (0.16f + _e349))));
}
fn brMul_f(a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e335 = (*a_1)[0u];
let _e337 = (*b)[0u];
let _e340 = (*a_1)[1u];
let _e342 = (*b)[1u];
let _e345 = (*a_1)[0u];
let _e346 = (*b)[1u];
let _e348 = (*a_1)[1u];
let _e349 = (*b)[0u];
return vec2<f32>(((_e335 * _e337) - (_e340 * _e342)), ((_e345 * _e346) + (_e348 * _e349)));
}
fn brBack_f(v_1: ptr<function, vec4<f32>>) -> vec4<f32> {
var param_17: vec2<f32>;
var param_18: vec2<f32>;
let _e336 = brG2_[0u];
let _e338 = brG2_[1u];
let _e341 = (*v_1);
param_17 = _e341.zw;
param_18 = vec2<f32>(_e336, -(_e338));
let _e343 = brMul_f((&param_17), (&param_18));
(*v_1)[2u] = _e343.x;
(*v_1)[3u] = _e343.y;
let _e349 = brG1_[0u];
let _e350 = (*v_1);
let _e354 = brG1_[1u];
let _e355 = (*v_1);
let _e358 = ((_e350.xy * _e349) + (_e355.zw * _e354));
let _e359 = brG1_[1u];
let _e361 = (*v_1);
let _e364 = brG1_[0u];
let _e365 = (*v_1);
let _e368 = ((_e361.xy * -(_e359)) + (_e365.zw * _e364));
return vec4<f32>(_e358.x, _e358.y, _e368.x, _e368.y);
}
fn brTo_f(v_2: ptr<function, vec4<f32>>) -> vec4<f32> {
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e336 = brG1_[0u];
let _e337 = (*v_2);
let _e341 = brG1_[1u];
let _e342 = (*v_2);
let _e345 = ((_e337.xy * _e336) - (_e342.zw * _e341));
let _e346 = brG1_[1u];
let _e347 = (*v_2);
let _e350 = brG1_[0u];
let _e351 = (*v_2);
let _e354 = ((_e347.xy * _e346) + (_e351.zw * _e350));
(*v_2) = vec4<f32>(_e345.x, _e345.y, _e354.x, _e354.y);
let _e360 = (*v_2);
param_19 = _e360.zw;
let _e362 = brG2_;
param_20 = _e362;
let _e363 = brMul_f((&param_19), (&param_20));
(*v_2)[2u] = _e363.x;
(*v_2)[3u] = _e363.y;
let _e368 = (*v_2);
return _e368;
}
fn brTest_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, t: ptr<function, f32>, k_2: ptr<function, f32>) -> BrHit {
var h_2: BrHit;
var param_21: vec4<f32>;
var fb: vec4<f32>;
var a_2: vec2<f32>;
var sg: vec2<f32>;
var e: vec2<f32>;
var w: vec2<f32>;
var c_7: vec4<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var b_1: vec4<f32>;
var param_26: vec4<f32>;
var pa: vec4<f32>;
var param_27: vec4<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec4<f32>;
var param_33: vec4<f32>;
var phi_3899_: vec2<f32>;
var phi_3900_: vec2<f32>;
var phi_3901_: f32;
var phi_3906_: f32;
var phi_3904_: f32;
var phi_3902_: f32;
var phi_3907_: f32;
var phi_991_: bool;
var phi_1163_: bool;
var phi_1179_: bool;
var phi_1202_: bool;
let _e358 = brI;
h_2.f = _e358;
h_2.what = 0i;
h_2.r = 0f;
let _e362 = (*k_2);
let _e363 = (*ro_1);
let _e364 = (*rd_2);
let _e365 = (*t);
let _e368 = ((_e363 + (_e364 * _e365)) * _e362);
let _e369 = (*k_2);
param_21 = vec4<f32>(_e368.x, _e368.y, _e368.z, (1f - _e369));
let _e375 = brTo_f((&param_21));
let _e376 = brLineF;
fb = _e376;
let _e377 = brI;
if (_e377 < 5i) {
let _e379 = brN;
a_2 = abs(_e379.xy);
let _e383 = brN[0u];
let _e387 = brN[1u];
let _e390 = vec2<f32>(select(1f, -1f, (_e383 < 0f)), select(1f, -1f, (_e387 < 0f)));
sg = _e390;
let _e391 = brI;
let _e393 = brI;
if ((_e391 == 2i) || (_e393 == 4i)) {
phi_3900_ = (_e390 * 0.70711f);
} else {
let _e398 = a_2[0u];
let _e400 = a_2[1u];
if (_e398 > _e400) {
let _e403 = sg[0u];
phi_3899_ = vec2<f32>(_e403, 0f);
} else {
let _e406 = sg[1u];
phi_3899_ = vec2<f32>(0f, _e406);
}
let _e409 = phi_3899_;
phi_3900_ = _e409;
}
let _e411 = phi_3900_;
e = _e411;
let _e413 = e[0u];
let _e416 = e[1u];
h_2.r = ((_e413 * 2f) + _e416);
let _e418 = brI;
let _e420 = brCh[_e418];
let _e421 = brI;
let _e423 = brSh[_e421];
let _e424 = (_e411 * _e423);
fb = vec4<f32>(_e420, 0f, _e424.x, _e424.y);
}
let _e428 = fb;
let _e431 = fb[1u];
let _e434 = fb[0u];
let _e436 = fb[3u];
let _e439 = fb[2u];
let _e442 = vec2<f32>(dot(_e375, _e428), dot(_e375, vec4<f32>(-(_e431), _e434, -(_e436), _e439)));
w = _e442;
let _e443 = brI;
let _e445 = brBd[_e443];
let _e446 = (3.1415927f / _e445);
let _e448 = w[1u];
let _e450 = w[0u];
let _e452 = brCreep;
let _e454 = ((atan2(_e448, _e450) - _e452) / _e446);
let _e458 = (2f * floor(((_e454 * 0.5f) + 0.5f)));
let _e459 = brI;
let _e461 = brBig[_e459];
let _e462 = brI;
let _e464 = brSmall[_e462];
let _e467 = (_e461 + _e464);
let _e469 = (abs((_e454 - _e458)) > (_e461 / _e467));
phi_3901_ = _e458;
if _e469 {
phi_3901_ = (_e458 + select(-1f, 1f, (_e454 > _e458)));
}
let _e474 = phi_3901_;
let _e475 = select(_e461, _e464, _e469);
let _e477 = brCreep;
let _e478 = ((_e474 * _e446) + _e477);
let _e481 = vec2<f32>(cos(_e478), sin(_e478));
let _e482 = fb;
param_22 = _e482.xy;
param_23 = _e481;
let _e484 = brMul_f((&param_22), (&param_23));
let _e485 = fb;
param_24 = _e485.zw;
param_25 = _e481;
let _e487 = brMul_f((&param_24), (&param_25));
let _e492 = vec4<f32>(_e484.x, _e484.y, _e487.x, _e487.y);
c_7 = _e492;
param_26 = _e492;
let _e493 = brBack_f((&param_26));
b_1 = _e493;
let _e494 = c_7;
let _e495 = cos(_e475);
let _e498 = c_7[1u];
let _e501 = c_7[0u];
let _e503 = c_7[3u];
let _e506 = c_7[2u];
let _e508 = sin(_e475);
param_27 = ((_e494 * _e495) + (vec4<f32>(-(_e498), _e501, -(_e503), _e506) * _e508));
let _e511 = brBack_f((&param_27));
pa = _e511;
let _e512 = b_1;
let _e519 = b_1[3u];
h_2.ball = (vec4<f32>(_e512.x, _e512.y, _e512.z, _e508) / vec4(max((_e495 - _e519), 0.02f)));
let _e525 = h_2.ball;
let _e527 = (*ro_1);
let _e528 = (_e525.xyz - _e527);
let _e531 = pa[3u];
let _e536 = h_2.ball;
h_2.ax = normalize((((_e511.xyz / vec3(max((1f - _e531), 0.001f))) - _e536.xyz) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e542 = (*rd_2);
let _e543 = dot(_e528, _e542);
let _e547 = brPx;
let _e548 = (*t);
let _e549 = (_e547 * _e548);
let _e552 = h_2.ball[3u];
let _e555 = given.uOwn[7i];
let _e558 = clamp(((2f * _e555) - 1f), 0f, 1f);
let _e559 = (_e558 > 0f);
phi_3906_ = _e543;
phi_3904_ = 1f;
phi_3902_ = (dot(_e528, _e528) - (_e543 * _e543));
if _e559 {
let _e560 = h_2.ax;
let _e561 = h_2.ax;
let _e566 = ((1f / (1f - (0.66f * _e558))) - 1f);
let _e569 = (_e528 + (_e560 * (dot(_e528, _e561) * _e566)));
let _e570 = (*rd_2);
let _e571 = h_2.ax;
let _e572 = (*rd_2);
let _e573 = h_2.ax;
let _e577 = (_e570 + (_e571 * (dot(_e572, _e573) * _e566)));
let _e578 = dot(_e577, _e577);
let _e580 = (dot(_e569, _e577) / _e578);
phi_3906_ = _e580;
phi_3904_ = _e578;
phi_3902_ = (dot(_e569, _e569) - ((_e580 * _e580) * _e578));
}
let _e586 = phi_3906_;
let _e588 = phi_3904_;
let _e590 = phi_3902_;
let _e593 = (_e549 * 0.6f);
h_2.cov = (1f - smoothstep((_e552 - (_e549 * 0.9f)), (_e552 + _e593), sqrt(max(_e590, 0f))));
let _e600 = brI;
let _e602 = brBd[_e600];
let _e603 = (2f * _e602);
h_2.j = (_e474 - (floor((_e474 / _e603)) * _e603));
let _e612 = sqrt(max(((_e552 * _e552) - _e590), 0f));
phi_3907_ = _e612;
if _e559 {
phi_3907_ = (_e612 / sqrt(_e588));
}
let _e616 = phi_3907_;
h_2.t = (_e586 - _e616);
let _e619 = h_2.cov;
let _e620 = (_e619 > 0.04f);
phi_991_ = _e620;
if _e620 {
let _e621 = h_2.t;
phi_991_ = (_e621 > 0.35f);
}
let _e624 = phi_991_;
if _e624 {
h_2.what = select(1i, 2i, _e469);
let _e626 = h_2;
return _e626;
}
let _e631 = (1f - (0.66f * _e558));
if ((abs((_e454 - _e474)) * _e446) > ((0.85f * _e631) * _e475)) {
let _e638 = (_e442 / vec2(max(length(_e442), 0.0001f)));
let _e639 = fb;
param_28 = _e639.xy;
param_29 = _e638;
let _e641 = brMul_f((&param_28), (&param_29));
let _e642 = fb;
param_30 = _e642.zw;
param_31 = _e638;
let _e644 = brMul_f((&param_30), (&param_31));
let _e649 = vec4<f32>(_e641.x, _e641.y, _e644.x, _e644.y);
c_7 = _e649;
param_32 = _e649;
let _e650 = brBack_f((&param_32));
b_1 = _e650;
let _e651 = c_7;
let _e652 = c_7[1u];
let _e654 = c_7[0u];
let _e655 = c_7[3u];
let _e657 = c_7[2u];
param_33 = (_e651 + (vec4<f32>(-(_e652), _e654, -(_e655), _e657) * 0.02f));
let _e661 = brBack_f((&param_33));
pa = _e661;
let _e662 = b_1;
let _e664 = b_1[3u];
let _e669 = (*ro_1);
let _e670 = ((_e662.xyz / vec3(max((1f - _e664), 0.001f))) - _e669);
let _e673 = pa[3u];
let _e679 = (*ro_1);
h_2.ax = normalize(((((_e661.xyz / vec3(max((length(_e661) - _e673), 0.001f))) - _e670) - _e679) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e683 = (*rd_2);
let _e684 = h_2.ax;
let _e685 = cross(_e683, _e684);
let _e686 = (*rd_2);
let _e687 = h_2.ax;
let _e688 = (*rd_2);
let _e689 = h_2.ax;
let _e692 = (_e686 - (_e687 * dot(_e688, _e689)));
let _e693 = brThr;
let _e694 = (*k_2);
let _e697 = max((_e693 / _e694), (0.7f * _e549));
h_2.cov = (1f - smoothstep((_e697 - _e593), (_e697 + _e593), (abs(dot(_e670, _e685)) / max(length(_e685), 0.001f))));
h_2.t = (dot(_e670, _e692) / max(dot(_e692, _e692), 0.001f));
let _e711 = (*ro_1);
let _e712 = (*rd_2);
let _e713 = h_2.t;
let _e716 = h_2.ball;
let _e719 = length(((_e711 + (_e712 * _e713)) - _e716.xyz));
let _e720 = h_2.cov;
let _e721 = (_e720 > 0.04f);
phi_1163_ = _e721;
if _e721 {
let _e722 = h_2.t;
phi_1163_ = (_e722 > 0.35f);
}
let _e725 = phi_1163_;
phi_1179_ = _e725;
if _e725 {
phi_1179_ = (_e719 > ((0.96f * _e631) * _e552));
}
let _e730 = phi_1179_;
phi_1202_ = _e730;
if _e730 {
let _e736 = (*k_2);
phi_1202_ = (_e719 < (_e552 + (((1.2f * max(((_e446 - _e461) - _e464), 0f)) * _e475) / (_e467 * _e736))));
}
let _e742 = phi_1202_;
if _e742 {
h_2.what = 3i;
}
}
let _e743 = h_2;
return _e743;
}
fn render_f(p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 6>;
var bd: array<f32, 6>;
var lat: array<f32, 6>;
var R: array<f32, 6>;
var param_34: vec4<f32>;
var param_35: vec3<f32>;
var A: BrHit;
var B: BrHit;
var param_36: vec3<f32>;
var param_37: f32;
var h_3: BrHit;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: BrHit;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: BrHit;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var phi_3966_: i32;
var phi_3967_: i32;
var phi_3968_: i32;
var phi_3969_: i32;
var phi_4039_: f32;
var phi_4038_: f32;
var phi_4049_: f32;
var phi_4046_: f32;
var phi_4043_: f32;
var phi_2380_: bool;
var phi_4054_: f32;
var phi_4053_: f32;
var phi_2429_: bool;
var phi_3970_: f32;
var phi_3971_: f32;
var phi_3977_: vec3<f32>;
var phi_3973_: vec3<f32>;
var phi_3972_: vec3<f32>;
var phi_3975_: vec3<f32>;
var phi_3974_: vec3<f32>;
var phi_3978_: vec3<f32>;
var phi_3979_: f32;
var phi_3990_: f32;
var phi_3982_: i32;
var phi_3980_: i32;
var phi_3989_: f32;
var phi_3981_: i32;
var phi_3997_: f32;
var phi_3993_: bool;
var phi_3996_: f32;
var phi_3992_: bool;
var local: f32;
var phi_3110_: bool;
var phi_3120_: bool;
var phi_3130_: bool;
var phi_3157_: bool;
var local_1: f32;
var local_2: f32;
var phi_4065_: f32;
var phi_4020_: i32;
var phi_4019_: f32;
var phi_4033_: vec3<f32>;
var phi_4032_: vec3<f32>;
var phi_4031_: vec3<f32>;
var phi_4037_: vec3<f32>;
var local_3: f32;
var local_4: i32;
var local_5: f32;
var local_6: f32;
var local_7: bool;
var local_8: i32;
var local_9: i32;
var local_10: i32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
let _e357 = given.uVar;
let _e358 = (_e357 > 0.5f);
let _e361 = given.uRes[0u];
let _e364 = given.uRes[1u];
let _e367 = clamp((1.25f / (_e361 / _e364)), 1f, 1.7f);
let _e369 = given.uDrone;
let _e371 = given.uPad;
let _e373 = given.uPhrase;
let _e375 = given.uTexture;
let _e377 = given.uHits;
let _e380 = given.uHigh;
let _e385 = given.uKeys;
let _e388 = given.uMic;
let _e393 = given.uLevel;
lv = array<f32, 6>(_e369, _e371, _e373, _e375, (0.5f * (_e377 + _e380)), ((0.6f * (_e385 + _e388)) + (0.4f * _e393)));
bd = array<f32, 6>(30f, 34f, 34f, 30f, 30f, 36f);
lat = array<f32, 6>(0.5f, 1.2f, 1.2f, 2f, 2f, 0f);
if _e358 {
lat = array<f32, 6>(0.35f, 0.75f, 0.75f, 1.2f, 1.2f, 0f);
}
let _e398 = given.uCue;
let _e401 = ((4f * _e398) * (1f - _e398));
let _e404 = lat[0i];
lat[0i] = (_e404 - (0.1f * _e401));
let _e406 = (0.12f * _e401);
let _e408 = lat[3i];
lat[3i] = (_e408 + _e406);
let _e411 = lat[4i];
lat[4i] = (_e411 + _e406);
phi_3966_ = 0i;
loop {
let _e414 = phi_3966_;
if (_e414 < 5i) {
let _e418 = given.uOwn[1i];
let _e423 = lat[_e414];
lat[_e414] = (_e423 * (1f - (0.45f * max(_e418, 0f))));
continue;
} else {
break;
}
continuing {
phi_3966_ = (_e414 + 1i);
}
}
let _e428 = given.uOwn[7i];
let _e429 = (-2f * _e428);
let _e431 = clamp((_e429 - 1f), 0f, 1f);
if (_e431 > 0f) {
phi_3967_ = 0i;
loop {
let _e434 = phi_3967_;
if (_e434 < 6i) {
let _e437 = bd[_e434];
bd[_e434] = floor((mix(_e437, select(15f, 20f, (_e434 == 5i)), _e431) + 0.5f));
continue;
} else {
break;
}
continuing {
phi_3967_ = (_e434 + 1i);
}
}
}
let _e444 = (2f * _e428);
let _e446 = clamp((_e444 - 1f), 0f, 1f);
let _e447 = (_e446 > 0f);
if _e447 {
phi_3968_ = 0i;
loop {
let _e449 = phi_3968_;
if (_e449 < 6i) {
let _e452 = bd[_e449];
bd[_e449] = floor(((_e452 * (1f + (0.9f * _e446))) + 0.5f));
continue;
} else {
break;
}
continuing {
phi_3968_ = (_e449 + 1i);
}
}
}
let _e461 = given.uOwn[3i];
let _e463 = max(-(_e461), 0f);
let _e464 = max(_e461, 0f);
phi_3969_ = 0i;
loop {
let _e466 = phi_3969_;
if (_e466 < 6i) {
let _e469 = bd[_e466];
let _e470 = (3.1415927f / _e469);
let _e474 = given.uBands[(_e466 * 3i)];
let _e476 = lv[_e466];
let _e477 = clamp(_e476, 0f, 1f);
let _e479 = given.uEnergy;
let _e486 = min(((_e477 * (0.6f + (0.8f * _e479))) / (0.4f + (0.6f * _e477))), 1f);
brLv[_e466] = _e486;
let _e489 = (0.45f + (0.2f * _e486));
let _e494 = ((0.25f + (0.04f * _e486)) + (0.1f * min(_e474, 1f)));
let _e495 = (_e466 == 5i);
phi_4039_ = _e494;
phi_4038_ = _e489;
if (_e358 && _e495) {
phi_4039_ = (_e494 + (0.12f * _e486));
phi_4038_ = (_e489 + (0.15f * _e486));
}
let _e502 = phi_4039_;
let _e504 = phi_4038_;
let _e508 = mix(mix(_e504, (0.23f + (0.12f * _e486)), _e463), 0.51f, _e464);
let _e514 = mix(mix(_e502, (0.1f + (0.06f * _e474)), _e463), (0.36f + (0.15f * _e486)), _e464);
phi_4049_ = _e514;
phi_4046_ = _e508;
if _e447 {
phi_4049_ = (_e514 * (1f + (0.5f * _e446)));
phi_4046_ = (_e508 * (1f + (0.65f * _e446)));
}
let _e522 = phi_4049_;
let _e524 = phi_4046_;
let _e525 = clamp(_e429, 0f, 1f);
let _e535 = given.uOwn[6i];
let _e536 = (_e535 > 0f);
phi_4043_ = (_e525 * select(0f, 1f, (((_e466 == 0i) || (_e466 == 2i)) || (_e466 == 4i))));
if (_e536 && _e495) {
phi_4043_ = min((1.6f * _e535), 1f);
}
let _e541 = phi_4043_;
let _e542 = (_e525 > 0f);
let _e543 = !(_e542);
phi_2380_ = _e542;
if _e543 {
phi_2380_ = _e536;
}
let _e545 = phi_2380_;
phi_4054_ = _e522;
phi_4053_ = _e524;
if _e545 {
let _e546 = (1f - _e541);
phi_4054_ = (_e522 * _e546);
phi_4053_ = (_e524 * _e546);
}
let _e550 = phi_4054_;
let _e552 = phi_4053_;
let _e553 = bd[_e466];
brBd[_e466] = _e553;
brBig[_e466] = (_e470 * _e552);
brSmall[_e466] = (_e470 * _e550);
let _e559 = brBig[_e466];
let _e560 = brSmall[_e466];
R[_e466] = (max(_e559, _e560) + 0.002f);
phi_2429_ = _e542;
if _e543 {
phi_2429_ = _e536;
}
let _e565 = phi_2429_;
if _e565 {
let _e567 = max((_e541 - 0.9f), 0f);
let _e570 = R[_e466];
R[_e466] = (_e570 - (_e567 * 3f));
}
let _e573 = lat[_e466];
brCh[_e466] = cos((0.5f * _e573));
let _e577 = lat[_e466];
brSh[_e466] = sin((0.5f * _e577));
continue;
} else {
break;
}
continuing {
phi_3969_ = (_e466 + 1i);
}
}
let _e583 = R[0i];
let _e585 = R[1i];
let _e587 = R[2i];
let _e589 = R[3i];
brR = vec4<f32>(_e583, _e585, _e587, _e589);
let _e592 = R[4i];
let _e594 = R[5i];
brR2_ = vec2<f32>(_e592, _e594);
let _e596 = lat[0i];
let _e598 = lat[1i];
let _e600 = lat[2i];
let _e601 = lat[3i];
let _e602 = vec4<f32>(_e596, _e598, _e600, _e601);
brSinL = sin(_e602);
brCosL = cos(_e602);
brThr = (0.0045f * (1f - (0.5f * _e463)));
let _e609 = given.uTravel;
let _e612 = given.uTime;
let _e614 = ((0.006f * _e609) + (0.004f * _e612));
brCreep = (_e614 - (floor((_e614 / 6.2831855f)) * 6.2831855f));
if _e358 {
let _e619 = (0.012f * _e612);
phi_3970_ = (0.3f + (_e619 - (floor((_e619 / 6.2831855f)) * 6.2831855f)));
} else {
phi_3970_ = (0.3f + (0.1f * sin((0.031f * _e612))));
}
let _e630 = phi_3970_;
let _e633 = given.uLoop;
let _e644 = given.uOwn[1i];
let _e647 = (((select(0.29f, 0.62f, _e358) + (0.045f * sin((6.2831855f * _e633)))) + (0.03f * sin((0.05f * _e612)))) + (0.3f * min(_e644, 0f)));
let _e650 = given.uOwn[6i];
phi_3971_ = _e647;
if (_e650 != 0f) {
phi_3971_ = mix(_e647, ((0.2f * _e647) + 0.03f), abs(_e650));
}
let _e657 = phi_3971_;
brG1_ = vec2<f32>(cos(_e657), sin(_e657));
brG2_ = vec2<f32>(cos(_e630), sin(_e630));
let _e664 = (2f * _e657);
let _e665 = cos(_e664);
let _e666 = sin(_e664);
let _e668 = brG2_[0u];
let _e670 = brG2_[1u];
let _e671 = brG2_[1u];
let _e673 = brG2_[0u];
brM = (mat3x3<f32>(vec3<f32>(_e668, _e670, 0f), vec3<f32>(-(_e671), _e673, 0f), vec3<f32>(0f, 0f, 1f)) * mat3x3<f32>(vec3<f32>(_e665, 0f, -(_e666)), vec3<f32>(0f, 1f, 0f), vec3<f32>(_e666, 0f, _e665)));
let _e682 = brM;
brLine = (_e682 * vec3<f32>(0f, 0f, -1f));
param_34 = vec4<f32>(0f, 0f, 0f, 1f);
let _e684 = brTo_f((&param_34));
brLineF = _e684;
let _e685 = vec3(_e358);
let _e687 = select(vec3<f32>(-0.96f, -0.2f, 0f), vec3<f32>(0f, -0.8f, 0.2f), _e685);
let _e691 = given.uOwn[4i];
let _e694 = (select(1.1f, 1.7f, _e358) * exp2((-0.5f * _e691)));
let _e697 = (select(vec3<f32>(0.63f, -0.51f, 2.37f), vec3<f32>(-5f, 1.2f, 1.8f), _e685) * (1f - (0.22f * _e691)));
phi_3977_ = vec3<f32>(0f, 0f, 1f);
phi_3973_ = _e687;
phi_3972_ = _e697;
if (_e650 > 0f) {
let _e700 = vec3(_e650);
phi_3977_ = normalize(mix(vec3<f32>(0f, 0f, 1f), vec3<f32>(-0.5f, 0.86f, 0f), _e700));
phi_3973_ = mix(_e687, vec3<f32>(0f, 0f, 0f), _e700);
phi_3972_ = mix(_e697, select(vec3<f32>(0.35f, -0.3f, 3.9f), vec3<f32>(0.9f, -1.1f, 5.6f), _e685), _e700);
}
let _e706 = phi_3977_;
let _e708 = phi_3973_;
let _e710 = phi_3972_;
phi_3975_ = _e710;
phi_3974_ = _e708;
if (_e650 < 0f) {
let _e714 = vec3(-(_e650));
phi_3975_ = mix(_e710, select(vec3<f32>(-0.8f, -6.6f, 1f), vec3<f32>(-0.6f, -5.2f, -0.5f), _e685), _e714);
phi_3974_ = mix(_e708, vec3<f32>(0f, 0f, 0f), _e714);
}
let _e718 = phi_3975_;
let _e720 = phi_3974_;
let _e722 = normalize((_e720 - _e718));
let _e724 = normalize(cross(_e722, _e706));
let _e725 = cross(_e724, _e722);
brPx = (_e367 / (_e364 * _e694));
let _e730 = (*p_2)[0u];
let _e733 = (*p_2)[1u];
let _e738 = normalize(((_e722 * _e694) + (((_e724 * _e730) + (_e725 * _e733)) * _e367)));
brG = normalize(((_e722 + (_e724 * 0.42f)) - (_e725 * 0.3f)));
if _e358 {
phi_3978_ = (((_e725 * 0.8f) - (_e724 * 0.6f)) - (_e722 * 0.5f));
} else {
let _e754 = brG;
phi_3978_ = ((((_e725 * 0.6f) - (_e724 * 0.35f)) - (_e722 * 0.1f)) + (_e754 * 0.3f));
}
let _e758 = phi_3978_;
brL = normalize(_e758);
let _e762 = given.uOwn[0i];
let _e764 = max(-(_e762), 0f);
let _e765 = max(_e762, 0f);
let _e766 = (0.5f * _e398);
let _e768 = (0.25f * _e393);
let _e771 = (((1f + _e766) + _e768) + (0.2f * _e388));
if _e358 {
let _e772 = vec3(_e764);
let _e774 = vec3(_e765);
brA0_ = mix(mix(vec3<f32>(0.72f, 0.66f, 0.56f), vec3<f32>(0.3f, 0.09f, 0.05f), _e772), vec3<f32>(0.16f, 0.2f, 0.23f), _e774);
brA1_ = mix(mix(vec3<f32>(1.02f, 0.95f, 0.83f), vec3<f32>(0.46f, 0.16f, 0.09f), _e772), vec3<f32>(0.3f, 0.36f, 0.4f), _e774);
brAG = (vec3<f32>(0.16f, 0.12f, 0.07f) * _e771);
brKey = (vec3<f32>(2.4f, 2.1f, 1.7f) * ((1f + (0.2f * _e393)) + _e766));
brSky = vec3<f32>(0.4f, 0.37f, 0.33f);
brFog = 0.065f;
} else {
let _e783 = vec3(_e764);
let _e785 = vec3(_e765);
brA0_ = mix(mix(vec3<f32>(0.085f, 0.09f, 0.096f), vec3<f32>(0.006f, 0.009f, 0.016f), _e783), vec3<f32>(0.62f, 0.66f, 0.7f), _e785);
brA1_ = mix(mix(vec3<f32>(0.155f, 0.168f, 0.182f), vec3<f32>(0.018f, 0.026f, 0.045f), _e783), vec3<f32>(0.8f, 0.84f, 0.88f), _e785);
brAG = (mix(mix(vec3<f32>(0.8f, 0.47f, 0.22f), vec3<f32>(0.75f, 0.36f, 0.11f), _e783), vec3<f32>(0.25f, 0.17f, 0.08f), _e785) * _e771);
brKey = (mix(vec3<f32>(2.7f, 2.1f, 1.5f), vec3<f32>(0.75f, 0.55f, 0.4f), _e783) * (1f + _e768));
brSky = mix(mix(vec3<f32>(0.24f, 0.275f, 0.325f), vec3<f32>(0.06f, 0.08f, 0.13f), _e783), vec3<f32>(0.6f, 0.64f, 0.7f), _e785);
brFog = 0.22f;
}
let _e797 = clamp(_e444, 0f, 1f);
if (_e797 > 0f) {
let _e801 = given.uKind[0i];
param_35 = _e801;
let _e802 = brPaint_f((&param_35));
let _e807 = min((_e802 / vec3(max(dot(_e802, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.03f))), vec3<f32>(2.4f, 2.4f, 2.4f));
let _e808 = brA0_;
let _e809 = brA0_;
brA0_ = mix(_e808, ((_e807 * dot(_e809, vec3<f32>(0.3f, 0.59f, 0.11f))) * 0.85f), vec3((0.75f * _e797)));
let _e816 = brA1_;
let _e817 = brA1_;
brA1_ = mix(_e816, (_e807 * dot(_e817, vec3<f32>(0.3f, 0.59f, 0.11f))), vec3((0.6f * _e797)));
}
let _e824 = given.uSpace;
let _e831 = given.uOwn[5i];
let _e835 = brFog;
brFog = (_e835 * ((mix(1.25f, 0.8f, _e824) * (1f - (0.25f * _e401))) * exp2((-1.4f * _e831))));
let _e840 = brFog;
brFog = (_e840 * (1f - (0.6f * abs(_e650))));
if _e358 {
phi_3979_ = 9f;
} else {
phi_3979_ = ((7f + max(_e650, 0f)) + (4f * max(-(_e650), 0f)));
}
let _e849 = phi_3979_;
B.what = 0i;
A.what = 0i;
phi_3990_ = 0.1f;
phi_3982_ = 0i;
phi_3980_ = 0i;
loop {
let _e853 = phi_3990_;
let _e855 = phi_3982_;
let _e857 = phi_3980_;
phi_4020_ = _e855;
phi_4019_ = _e853;
if (_e857 < 12i) {
phi_3989_ = _e853;
phi_3981_ = _e855;
phi_3997_ = 1f;
phi_3993_ = false;
loop {
let _e860 = phi_3989_;
let _e862 = phi_3981_;
let _e864 = phi_3997_;
let _e866 = phi_3993_;
local_4 = _e862;
local = _e860;
local_1 = _e860;
local_2 = _e860;
local_8 = _e862;
local_9 = _e862;
local_10 = _e862;
local_11 = _e860;
local_12 = _e860;
local_13 = _e860;
phi_3996_ = _e864;
phi_3992_ = _e866;
if (_e862 < 66i) {
let _e869 = (_e718 + (_e738 * _e860));
let _e870 = dot(_e869, _e869);
let _e871 = (1f + _e870);
let _e872 = (2f / _e871);
param_36 = _e869;
param_37 = _e872;
let _e873 = brMap_f((&param_36), (&param_37));
let _e877 = (_e873 < (0.003f + ((0.005f * _e860) * _e872)));
local_6 = _e872;
local_7 = _e877;
if (_e877 || (_e860 > _e849)) {
phi_3996_ = _e872;
phi_3992_ = _e877;
break;
}
let _e883 = ((0.5f * _e873) + min((_e873 * 0.15f), 0.02f));
local_5 = (_e860 + (((_e883 * _e871) / (1f + (sqrt(_e870) * _e883))) + (0.002f * _e860)));
continue;
} else {
break;
}
continuing {
let _e1079 = local_5;
phi_3989_ = _e1079;
phi_3981_ = (_e862 + 1i);
let _e1083 = local_6;
phi_3997_ = _e1083;
let _e1086 = local_7;
phi_3993_ = _e1086;
}
}
let _e894 = phi_3996_;
let _e896 = phi_3992_;
if !(_e896) {
let _e1099 = local_8;
phi_4020_ = _e1099;
let _e1106 = local_11;
phi_4019_ = _e1106;
break;
}
param_38 = _e718;
param_39 = _e738;
let _e899 = local;
param_40 = _e899;
param_41 = _e894;
let _e900 = brTest_f((&param_38), (&param_39), (&param_40), (&param_41));
h_3 = _e900;
let _e902 = h_3.what;
if (_e902 > 0i) {
let _e904 = A.what;
let _e905 = h_3.what;
let _e906 = (_e904 == _e905);
phi_3110_ = _e906;
if _e906 {
let _e908 = A.f;
let _e910 = h_3.f;
phi_3110_ = (_e908 == _e910);
}
let _e913 = phi_3110_;
phi_3120_ = _e913;
if _e913 {
let _e915 = A.j;
let _e917 = h_3.j;
phi_3120_ = (abs((_e915 - _e917)) < 0.5f);
}
let _e922 = phi_3120_;
phi_3130_ = _e922;
if _e922 {
let _e924 = A.r;
let _e926 = h_3.r;
phi_3130_ = (abs((_e924 - _e926)) < 0.5f);
}
let _e931 = phi_3130_;
let _e932 = A.what;
if ((_e932 == 0i) || _e931) {
A = _e900;
let _e936 = h_3.cov;
if (_e936 > 0.96f) {
let _e1101 = local_9;
phi_4020_ = _e1101;
let _e1108 = local_12;
phi_4019_ = _e1108;
break;
}
} else {
let _e938 = B.what;
let _e939 = (_e938 == 0i);
phi_3157_ = _e939;
if !(_e939) {
let _e942 = h_3.cov;
let _e944 = B.cov;
phi_3157_ = (_e942 > _e944);
}
let _e947 = phi_3157_;
if _e947 {
B = _e900;
let _e949 = h_3.cov;
if (_e949 > 0.5f) {
let _e1103 = local_10;
phi_4020_ = _e1103;
let _e1110 = local_13;
phi_4019_ = _e1110;
break;
}
}
}
let _e952 = h_3.t;
let _e954 = local_1;
let _e957 = h_3.f;
let _e959 = brBig[_e957];
phi_4065_ = (max(_e954, _e952) + ((0.5f * _e959) / _e894));
} else {
let _e964 = h_3.f;
let _e966 = brBig[_e964];
let _e970 = local_2;
phi_4065_ = (_e970 + ((0.7f * _e966) / _e894));
}
let _e973 = phi_4065_;
local_3 = _e973;
continue;
} else {
break;
}
continuing {
let _e1072 = local_3;
phi_3990_ = _e1072;
let _e1075 = local_4;
phi_3982_ = _e1075;
phi_3980_ = (_e857 + 1i);
}
}
let _e976 = phi_4020_;
let _e978 = phi_4019_;
param_42 = _e738;
let _e979 = brAir_f((&param_42));
let _e980 = B.what;
if (_e980 > 0i) {
let _e982 = B;
param_43 = _e982;
param_44 = _e718;
param_45 = _e738;
let _e983 = brShade_f((&param_43), (&param_44), (&param_45));
let _e985 = B.cov;
let _e986 = brFog;
let _e989 = B.t;
let _e994 = B.t;
phi_4031_ = mix(_e979, _e983, vec3(((_e985 * exp((-(_e986) * _e989))) * (1f - smoothstep((0.5f * _e849), _e849, _e994)))));
} else {
let _e1000 = A.what;
let _e1002 = (_e978 < _e849);
if ((_e1000 > 0i) && _e1002) {
phi_4032_ = (_e979 * 0.6f);
} else {
let _e1005 = A.what;
phi_4033_ = _e979;
if (((_e1005 == 0i) && _e1002) && (_e976 >= 66i)) {
let _e1010 = brFog;
phi_4033_ = (_e979 * (1f - (0.4f * exp((-(_e1010) * _e978)))));
}
let _e1018 = phi_4033_;
phi_4032_ = _e1018;
}
let _e1020 = phi_4032_;
phi_4031_ = _e1020;
}
let _e1022 = phi_4031_;
let _e1023 = A.what;
phi_4037_ = _e1022;
if (_e1023 > 0i) {
let _e1025 = A;
param_46 = _e1025;
param_47 = _e718;
param_48 = _e738;
let _e1026 = brShade_f((&param_46), (&param_47), (&param_48));
let _e1027 = brFog;
let _e1030 = A.t;
let _e1034 = A.t;
let _e1041 = A.cov;
phi_4037_ = mix(_e1022, mix(_e979, _e1026, vec3((exp((-(_e1027) * _e1030)) * (1f - smoothstep((0.5f * _e849), _e849, _e1034))))), vec3(_e1041));
}
let _e1045 = phi_4037_;
param_49 = (_e1045 * 1.4f);
let _e1047 = screenOf_f((&param_49));
return _e1047;
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e333 = (*a_3);
let _e334 = cos(_e333);
let _e335 = (*a_3);
let _e336 = sin(_e335);
return mat2x2<f32>(vec2<f32>(_e334, -(_e336)), vec2<f32>(_e336, _e334));
}
fn worldStand_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_50: f32;
var phi_4066_: f32;
let _e336 = given.uStand[0u];
param_50 = _e336;
let _e337 = rot_f((&param_50));
let _e338 = (*p_3);
(*p_3) = (_e337 * _e338);
let _e342 = given.uBend[0u];
if (_e342 > 1.5f) {
let _e344 = (6.2831855f / _e342);
let _e345 = (*p_3);
let _e346 = length(_e345);
if (_e346 > 0.00001f) {
let _e349 = (*p_3)[1u];
let _e351 = (*p_3)[0u];
phi_4066_ = atan2(_e349, _e351);
} else {
phi_4066_ = 0f;
}
let _e354 = phi_4066_;
let _e361 = abs(((_e354 - (floor((_e354 / _e344)) * _e344)) - (3.1415927f / _e342)));
(*p_3) = (vec2<f32>(cos(_e361), sin(_e361)) * _e346);
}
let _e368 = given.uBend[1u];
let _e370 = (*p_3);
let _e371 = (*p_3);
let _e376 = (*p_3);
(*p_3) = (_e376 * max(0.2f, (1f + ((0.55f * _e368) * dot(_e370, _e371)))));
let _e380 = given.uBend[2u];
let _e383 = (*p_3)[1u];
let _e386 = given.uTime;
let _e390 = (*p_3)[1u];
let _e398 = (*p_3)[0u];
let _e403 = (*p_3)[0u];
let _e412 = (*p_3);
(*p_3) = (_e412 + (vec2<f32>((sin(((_e383 * 9f) + (_e386 * 0.53f))) + (0.6f * sin(((_e390 * 21f) - (_e386 * 0.71f))))), (sin(((_e398 * 8f) - (_e386 * 0.47f))) + (0.6f * sin(((_e403 * 19f) + (_e386 * 0.67f)))))) * (0.02f * _e380)));
let _e414 = (*p_3);
let _e417 = given.uStand[3u];
let _e421 = given.uStand;
return ((_e414 / vec2(_e417)) + _e421.yz);
}
fn main_1() {
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec3<f32>;
var param_54: vec2<f32>;
var param_55: vec3<f32>;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: vec2<f32>;
var phi_3892_: vec2<f32>;
var phi_3893_: vec3<f32>;
let _e341 = gl_FragCoord_1[0u];
let _e344 = given.uRes[1u];
let _e346 = gl_FragCoord_1[1u];
let _e348 = gl_FragCoord_1;
let _e353 = vec4<f32>(_e341, (_e344 - _e346), _e348.z, _e348.w).xy;
let _e355 = given.uRes;
let _e359 = ((_e353 - (_e355 * 0.5f)) / vec2(_e344));
let _e361 = given.uSize;
let _e364 = (_e359 / vec2((0.5f + _e361)));
let _e366 = given.uWorld;
let _e367 = (_e366 > 0.5f);
phi_3892_ = _e364;
if _e367 {
param_51 = _e364;
let _e368 = worldStand_f((&param_51));
phi_3892_ = _e368;
}
let _e370 = phi_3892_;
param_52 = _e370;
let _e371 = render_f((&param_52));
let _e372 = max(_e371, vec3<f32>(0f, 0f, 0f));
phi_3893_ = _e372;
if _e367 {
param_53 = _e372;
param_54 = _e359;
let _e373 = worldColour_f((&param_53), (&param_54));
phi_3893_ = _e373;
}
let _e375 = phi_3893_;
param_55 = _e375;
let _e377 = given.uHue;
param_56 = _e377;
let _e378 = hueShift_f((&param_55), (&param_56));
param_57 = _e378;
let _e379 = grade_f((&param_57));
let _e381 = given.uTime;
param_58 = (_e353 + vec2((fract(_e381) * 91.7f)));
let _e386 = hash21_f((&param_58));
let _e391 = clamp((_e379 + vec3(((_e386 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e391.x, _e391.y, _e391.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
