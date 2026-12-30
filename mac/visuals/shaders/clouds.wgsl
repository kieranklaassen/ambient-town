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
var<private> clEdge: f32;
var<private> clBase: f32;
var<private> clAll: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e418 = (*p);
(*p) = fract((_e418 * vec2<f32>(105.354f, 406.228f)));
let _e421 = (*p);
let _e422 = (*p);
let _e425 = (*p);
(*p) = (_e425 + vec2(dot(_e421, (_e422 + vec2<f32>(47.04f, 47.04f)))));
let _e429 = (*p)[0u];
let _e431 = (*p)[1u];
return fract((_e429 * _e431));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e418 = (*c);
let _e426 = (*c)[2u];
let _e430 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e418.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e430)) * _e426);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e420 = (*c_1);
let _e425 = (*c_1);
let _e431 = (*c_1)[2u];
let _e433 = (*c_1)[1u];
let _e436 = mix(vec4<f32>(_e420.z, _e420.y, -1f, 0.6666667f), vec4<f32>(_e425.y, _e425.z, 0f, -0.33333334f), vec4(step(_e431, _e433)));
q = _e436;
let _e439 = (*c_1)[0u];
let _e444 = (*c_1)[0u];
let _e449 = q[0u];
let _e450 = (*c_1)[0u];
r = mix(vec4<f32>(_e436.x, _e436.y, _e436.w, _e439), vec4<f32>(_e444, _e436.y, _e436.z, _e436.x), vec4(step(_e449, _e450)));
let _e455 = r[0u];
let _e457 = r[3u];
let _e459 = r[1u];
let _e461 = (_e455 - min(_e457, _e459));
let _e463 = r[2u];
let _e464 = r[3u];
let _e465 = r[1u];
let _e472 = r[0u];
let _e475 = r[0u];
return vec3<f32>(abs((_e463 + ((_e464 - _e465) / ((6f * _e461) + 0.000001f)))), (_e461 / (_e472 + 0.000001f)), _e475);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5975_: bool;
let _e422 = given.uCalm;
let _e423 = (_e422 <= 0f);
phi_5975_ = _e423;
if _e423 {
let _e425 = given.uPull;
phi_5975_ = (_e425 <= 0f);
}
let _e428 = phi_5975_;
if _e428 {
let _e429 = (*c_2);
return _e429;
}
let _e430 = (*c_2);
param = _e430;
let _e431 = gradeToHsv_f((&param));
h = _e431;
let _e433 = given.uArcMid;
let _e435 = given.uArcWide;
let _e437 = h[0u];
let _e445 = h[1u];
let _e448 = h[2u];
param_1 = vec3<f32>(fract((_e433 + (_e435 * sin((6.2831855f * (_e437 - 0.32f)))))), (_e445 * 0.9f), _e448);
let _e450 = gradeToRgb_f((&param_1));
let _e451 = (*c_2);
let _e453 = given.uPull;
(*c_2) = mix(_e451, _e450, vec3(_e453));
let _e456 = (*c_2);
let _e458 = (*c_2);
(*c_2) = mix(_e458, vec3(dot(_e456, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e422));
let _e462 = min(_e422, 0.5f);
let _e463 = (*c_2);
return ((_e463 * (1f - (0.2f * _e462))) + vec3((0.024f * _e462)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e419 = (*turn);
let _e420 = (_e419 * 6.2831855f);
let _e421 = cos(_e420);
let _e422 = (*c_3);
let _e424 = (*c_3);
let _e429 = (*c_3);
return (((_e422 * _e421) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e424) * sin(_e420))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e429)) * (1f - _e421)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e418 = (*c_4);
return dot(_e418, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6523_: f32;
var phi_6524_: vec3<f32>;
var phi_6525_: f32;
let _e422 = (*c_5);
let _e426 = given.uTouch[0u];
(*c_5) = (min(_e422, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e426)));
let _e430 = (*c_5);
let _e433 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e430, vec3((1f + (select(1.1f, 0.7f, (_e433 < 0f)) * _e433)))), vec3<f32>(0f, 0f, 0f));
let _e441 = (*c_5);
param_2 = _e441;
let _e442 = worldLight_f((&param_2));
let _e445 = given.uTouch[3u];
phi_6523_ = _e442;
if (_e445 > 0f) {
let _e447 = (*c_5);
(*c_5) = max((_e447 + vec3((_e445 * (1f - (2f * min(_e442, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e455 = (*c_5);
param_3 = _e455;
let _e456 = worldLight_f((&param_3));
phi_6523_ = _e456;
}
let _e458 = phi_6523_;
let _e460 = given.uToned;
if (_e460 > 0f) {
let _e462 = clamp(_e458, 0f, 1f);
if (_e462 < 0.5f) {
let _e466 = given.uTones[0i];
let _e469 = given.uTones[1i];
phi_6524_ = mix(_e466, _e469, vec3(smoothstep(0f, 0.5f, _e462)));
} else {
let _e475 = given.uTones[1i];
let _e478 = given.uTones[2i];
phi_6524_ = mix(_e475, _e478, vec3(smoothstep(0.5f, 1f, _e462)));
}
let _e483 = phi_6524_;
let _e484 = (*c_5);
(*c_5) = mix(_e484, _e483, vec3(_e460));
}
let _e487 = (*c_5);
param_4 = _e487;
let _e488 = worldLight_f((&param_4));
let _e490 = (*c_5);
let _e493 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e488), _e490, vec3((1f + (select(1.2f, 1f, (_e493 < 0f)) * _e493)))), vec3<f32>(0f, 0f, 0f));
let _e503 = given.uMist[3u];
if (_e503 > 0f) {
let _e506 = (*p_1)[1u];
let _e508 = clamp((0.5f + _e506), 0f, 1f);
let _e510 = given.uMistFrom;
if (_e510 < 0f) {
phi_6525_ = mix(1f, (1f - _e508), -(_e510));
} else {
phi_6525_ = mix(1f, _e508, _e510);
}
let _e517 = phi_6525_;
let _e518 = (*c_5);
let _e520 = given.uMist;
(*c_5) = mix(_e518, _e520.xyz, vec3(clamp((_e503 * mix(1f, (1.4f * _e517), abs(_e510))), 0f, 1f)));
}
let _e529 = (*c_5);
let _e531 = given.uEdge;
let _e532 = (*p_1);
return (_e529 * (1f - (_e531 * smoothstep(0.3f, 1.05f, length((_e532 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e423 = (*p_2);
let _e424 = floor(_e423);
let _e425 = (*p_2);
let _e426 = fract(_e425);
f = ((_e426 * _e426) * (vec2<f32>(3f, 3f) - (_e426 * 2f)));
param_5 = _e424;
let _e431 = hash21_f((&param_5));
param_6 = (_e424 + vec2<f32>(1f, 0f));
let _e433 = hash21_f((&param_6));
let _e435 = f[0u];
param_7 = (_e424 + vec2<f32>(0f, 1f));
let _e438 = hash21_f((&param_7));
param_8 = (_e424 + vec2<f32>(1f, 1f));
let _e440 = hash21_f((&param_8));
let _e441 = f[0u];
let _e444 = f[1u];
return mix(mix(_e431, _e433, _e435), mix(_e438, _e440, _e441), _e444);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e418 = (*light);
(*light) = max(_e418, vec3<f32>(0f, 0f, 0f));
let _e420 = (*light);
let _e421 = (*light);
let _e425 = (*light);
(*light) = ((_e420 * (vec3<f32>(1f, 1f, 1f) + (_e421 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e425));
let _e428 = (*light);
return pow(_e428, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn clUp_f(x: ptr<function, f32>) -> f32 {
let _e418 = (*x);
return max(_e418, 0f);
}
fn clFirs_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: f32;
var param_14: vec2<f32>;
var phi_6173_: f32;
var phi_6172_: i32;
var local: f32;
var local_1: f32;
phi_6173_ = 0f;
phi_6172_ = 0i;
loop {
let _e425 = phi_6173_;
let _e427 = phi_6172_;
local = _e425;
if (_e427 < 2i) {
let _e429 = f32(_e427);
let _e431 = (9f + (6f * _e429));
let _e433 = (*p_3)[0u];
let _e436 = ((_e433 * _e431) + (3.7f * _e429));
let _e437 = floor(_e436);
param_9 = vec2<f32>(_e437, (_e429 + 2f));
let _e440 = hash21_f((&param_9));
param_10 = vec2<f32>(_e437, (_e429 + 7f));
let _e443 = hash21_f((&param_10));
param_11 = vec2<f32>((((_e437 / _e431) * 1.3f) + 4f), (3f + _e429));
let _e452 = noise_f((&param_11));
let _e459 = (((0.12f + ((0.34f * _e440) * _e440)) * (0.35f + (0.9f * smoothstep(0.25f, 0.75f, _e452)))) * (1f - (0.25f * _e429)));
let _e461 = (*p_3)[1u];
let _e464 = ((_e461 + 0.53f) / max(_e459, 0.01f));
let _e472 = given.uTime;
let _e492 = (*p_3)[1u];
param_12 = vec2<f32>((_e436 * 5f), (_e492 * 70f));
let _e495 = noise_f((&param_12));
param_13 = (1f - _e464);
let _e500 = clUp_f((&param_13));
let _e512 = given.uRes[1u];
local_1 = max(_e425, (smoothstep((1.2f / _e512), (-1.2f / _e512), ((abs((((fract(_e436) - 0.5f) - (0.25f * (_e443 - 0.5f))) - ((0.02f * _e464) * sin(((_e472 * 0.4f) + _e437))))) / _e431) - (min(((((0.085f * _e459) * _e500) * (1f - (0.45f * smoothstep(0.35f, 0f, _e464)))) * ((0.5f + (0.35f * fract((((-(_e464) * (9f + (6f * _e443))) * (0.6f + _e459)) + (0.5f * _e440))))) + (0.55f * _e495))), (0.42f / _e431)) + 0.0014f))) * step(_e464, 1f)));
continue;
} else {
break;
}
continuing {
let _e536 = local_1;
phi_6173_ = _e536;
phi_6172_ = (_e427 + 1i);
}
}
let _e522 = (*p_3)[1u];
let _e524 = (*p_3)[0u];
param_14 = vec2<f32>((_e524 * 9f), 1f);
let _e527 = noise_f((&param_14));
let _e532 = local;
return max(_e532, smoothstep(-0.46f, -0.48f, (_e522 + (0.02f * _e527))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e418 = (*n);
return fract((sin((_e418 * 127.1f)) * 43758.547f));
}
fn clLv_f(k: ptr<function, i32>) -> f32 {
var phi_6150_: f32;
var phi_6151_: f32;
var phi_6152_: f32;
var phi_6153_: f32;
let _e418 = (*k);
if (_e418 == 0i) {
let _e421 = given.uDrone;
phi_6153_ = _e421;
} else {
let _e422 = (*k);
if (_e422 == 1i) {
let _e425 = given.uPad;
phi_6152_ = _e425;
} else {
let _e426 = (*k);
if (_e426 == 2i) {
let _e429 = given.uTexture;
phi_6151_ = _e429;
} else {
let _e430 = (*k);
if (_e430 == 3i) {
let _e433 = given.uPhrase;
phi_6150_ = _e433;
} else {
let _e435 = given.uHits;
phi_6150_ = _e435;
}
let _e437 = phi_6150_;
phi_6151_ = _e437;
}
let _e439 = phi_6151_;
phi_6152_ = _e439;
}
let _e441 = phi_6152_;
phi_6153_ = _e441;
}
let _e443 = phi_6153_;
return _e443;
}
fn clH1_f(n_1: ptr<function, f32>) -> f32 {
let _e418 = (*n_1);
(*n_1) = fract((_e418 * 0.1031f));
let _e421 = (*n_1);
let _e423 = (*n_1);
(*n_1) = (_e423 * (_e421 + 33.33f));
let _e425 = (*n_1);
let _e426 = (*n_1);
let _e428 = (*n_1);
(*n_1) = (_e428 * (_e425 + _e426));
let _e430 = (*n_1);
return fract(_e430);
}
fn clN1_f(x_1: ptr<function, f32>) -> f32 {
var param_15: f32;
var param_16: f32;
let _e420 = (*x_1);
let _e421 = floor(_e420);
let _e422 = (*x_1);
let _e423 = fract(_e422);
param_15 = _e421;
let _e428 = clH1_f((&param_15));
param_16 = (_e421 + 1f);
let _e430 = clH1_f((&param_16));
return mix(_e428, _e430, ((_e423 * _e423) * (3f - (2f * _e423))));
}
fn clRange_f(p_4: ptr<function, vec2<f32>>, seed: ptr<function, f32>, high: ptr<function, f32>, light_1: ptr<function, vec3<f32>>, dark: ptr<function, vec3<f32>>, air: ptr<function, vec3<f32>>, far: ptr<function, f32>) -> vec4<f32> {
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var phi_6167_: f32;
var phi_6166_: f32;
var phi_6165_: f32;
var phi_6164_: i32;
var phi_6171_: f32;
var phi_6170_: f32;
var phi_6169_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
let _e436 = given.uRes[1u];
let _e438 = (*high);
let _e439 = (_e438 * 1.05f);
let _e441 = (*p_4)[0u];
let _e444 = (*p_4)[0u];
let _e445 = (*high);
let _e447 = (*p_4)[0u];
let _e450 = (*p_4)[1u];
let _e453 = (*high);
let _e456 = (*seed);
param_17 = ((vec2<f32>((_e447 * 2f), (_e450 * 6f)) / vec2(_e453)) + vec2(_e456));
let _e459 = noise_f((&param_17));
let _e463 = (*high);
let _e465 = (*p_4)[0u];
let _e467 = (*high);
let _e469 = (*seed);
param_18 = (((_e465 * 5f) / _e467) + _e469);
let _e471 = clN1_f((&param_18));
let _e474 = (*high);
let _e476 = (*p_4)[0u];
let _e478 = (*high);
let _e480 = (*seed);
param_19 = (((_e476 * 17f) / _e478) + _e480);
let _e482 = clN1_f((&param_19));
phi_6167_ = 0f;
phi_6166_ = 0f;
phi_6165_ = 0f;
phi_6164_ = -2i;
loop {
let _e487 = phi_6167_;
let _e489 = phi_6166_;
let _e491 = phi_6165_;
let _e493 = phi_6164_;
local_2 = _e491;
local_3 = _e491;
local_4 = _e489;
local_5 = _e487;
local_6 = _e487;
if (_e493 <= 2i) {
let _e496 = (floor((_e441 / _e439)) + f32(_e493));
let _e497 = (*seed);
param_20 = (_e496 + _e497);
let _e499 = clH1_f((&param_20));
let _e502 = (*seed);
param_21 = (((_e496 * 1.7f) + _e502) + 40f);
let _e505 = clH1_f((&param_21));
let _e509 = (((_e496 + 0.5f) + (0.7f * (_e505 - 0.5f))) * _e439);
let _e510 = (*high);
let _e513 = (_e510 * (0.45f + (0.55f * _e499)));
let _e516 = (*seed);
param_22 = ((_e496 + _e516) + 9f);
let _e519 = clH1_f((&param_22));
let _e523 = (_e513 - (abs(((_e444 + ((0.22f * _e445) * (_e459 - 0.5f))) - _e509)) * (0.6f + (0.3f * _e519))));
phi_6171_ = _e487;
phi_6170_ = _e489;
phi_6169_ = _e491;
if (_e523 > _e491) {
phi_6171_ = _e509;
phi_6170_ = _e513;
phi_6169_ = _e523;
}
let _e526 = phi_6171_;
let _e528 = phi_6170_;
let _e530 = phi_6169_;
local_7 = _e526;
local_8 = _e528;
local_9 = _e530;
continue;
} else {
break;
}
continuing {
let _e662 = local_7;
phi_6167_ = _e662;
let _e665 = local_8;
phi_6166_ = _e665;
let _e668 = local_9;
phi_6165_ = _e668;
phi_6164_ = (_e493 + 1i);
}
}
let _e533 = local_2;
let _e537 = local_3;
let _e539 = max((_e537 + ((((0.16f * _e463) * (_e471 - 0.5f)) + ((0.07f * _e474) * (_e482 - 0.5f))) * smoothstep(0f, 0.1f, _e533))), 0f);
let _e541 = (*p_4)[1u];
let _e543 = smoothstep((1.2f / _e436), (-1.2f / _e436), (_e541 - _e539));
if ((_e543 <= 0f) || (_e539 <= 0f)) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e547 = (*p_4)[1u];
let _e549 = local_4;
let _e550 = (_e549 - _e547);
let _e551 = (*p_4)[0u];
let _e553 = (*high);
let _e555 = (*p_4)[1u];
let _e557 = (*high);
let _e560 = (*p_4)[1u];
let _e562 = (*high);
let _e564 = (*seed);
param_23 = vec2<f32>((((_e551 * 9f) / _e553) + ((_e555 * 6f) / _e557)), (((_e560 * 12f) / _e562) + _e564));
let _e567 = noise_f((&param_23));
let _e569 = (*p_4);
let _e571 = (*high);
param_24 = ((_e569 * 24f) / vec2(_e571));
let _e574 = noise_f((&param_24));
let _e577 = (*p_4);
let _e579 = (*high);
param_25 = ((_e577 * 61f) / vec2(_e579));
let _e582 = noise_f((&param_25));
let _e584 = (((0.5f * _e567) + (0.28f * _e574)) + (0.22f * _e582));
let _e587 = (*high);
let _e590 = local_5;
param_26 = vec2<f32>(((_e550 * 7f) / _e587), (_e590 * 9f));
let _e593 = noise_f((&param_26));
let _e597 = local_6;
let _e599 = (*high);
let _e601 = (_e584 - 0.5f);
let _e604 = (*high);
let _e606 = (*high);
let _e608 = (*p_4)[0u];
let _e610 = (*high);
let _e614 = smoothstep((0.04f * _e604), (-0.04f * _e606), ((_e608 - ((_e597 + ((_e550 * 0.5f) * (_e593 - 0.4f))) + ((0.1f * _e599) * _e601))) + ((0.12f * _e610) * _e601)));
let _e615 = (*high);
let _e620 = smoothstep(0.1f, -0.1f, (((_e550 / _e615) - 0.34f) + (0.42f * _e601)));
let _e621 = (*dark);
let _e625 = (*light_1);
let _e627 = (*light_1);
let _e638 = (*dark);
let _e645 = (*air);
let _e646 = (*far);
let _e647 = (*high);
let _e649 = (*p_4)[1u];
let _e655 = mix(mix((mix((_e621 * (0.5f + (0.6f * _e584))), mix((_e625 * 0.2f), (_e627 * 0.6f), vec3(_e620)), vec3((0.1f + (0.9f * _e614)))) * (0.6f + (0.4f * _e584))), (_e638 * 1.7f), vec3(((_e620 * (1f - _e614)) * 0.6f))), _e645, vec3(clamp((_e646 + (0.6f * smoothstep((0.3f * _e647), 0f, _e649))), 0f, 1f)));
return vec4<f32>(_e655.x, _e655.y, _e655.z, _e543);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e418 = (*a);
let _e419 = cos(_e418);
let _e420 = (*a);
let _e421 = sin(_e420);
return mat2x2<f32>(vec2<f32>(_e419, -(_e421)), vec2<f32>(_e421, _e419));
}
fn fbm_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_27: vec2<f32>;
var param_28: f32;
var phi_6149_: f32;
var phi_6148_: f32;
var phi_6147_: i32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
phi_6149_ = 0.5f;
phi_6148_ = 0f;
phi_6147_ = 0i;
loop {
let _e421 = phi_6149_;
let _e423 = phi_6148_;
let _e425 = phi_6147_;
local_10 = _e423;
if (_e425 < 5i) {
let _e427 = (*p_5);
param_27 = _e427;
let _e428 = noise_f((&param_27));
param_28 = 0.5f;
let _e431 = rot_f((&param_28));
let _e432 = (*p_5);
(*p_5) = (((_e431 * _e432) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_11 = (_e421 * 0.5f);
local_12 = (_e423 + (_e421 * _e428));
continue;
} else {
break;
}
continuing {
let _e442 = local_11;
phi_6149_ = _e442;
let _e445 = local_12;
phi_6148_ = _e445;
phi_6147_ = (_e425 + 1i);
}
}
let _e439 = local_10;
return _e439;
}
fn hash22_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_29: vec2<f32>;
var param_30: vec2<f32>;
let _e420 = (*p_6);
param_29 = _e420;
let _e421 = hash21_f((&param_29));
let _e422 = (*p_6);
param_30 = ((_e422 + vec2(_e421)) + vec2<f32>(17.3f, 17.3f));
let _e426 = hash21_f((&param_30));
return vec2<f32>(_e421, _e426);
}
fn clStars_f(p_7: ptr<function, vec2<f32>>) -> f32 {
var h_1: vec2<f32>;
var param_31: vec2<f32>;
let _e420 = (*p_7);
let _e421 = (_e420 * 46f);
param_31 = floor(_e421);
let _e423 = hash22_f((&param_31));
h_1 = _e423;
let _e431 = h_1[0u];
let _e436 = h_1[1u];
let _e441 = given.uTime;
let _e442 = h_1[1u];
let _e445 = h_1[0u];
return (((step(0.8f, _e431) * smoothstep(0.11f, 0f, length(((fract(_e421) - vec2<f32>(0.5f, 0.5f)) - ((_e423 - vec2<f32>(0.5f, 0.5f)) * 0.6f))))) * (0.3f + (0.7f * _e436))) * (0.75f + (0.25f * sin(((_e441 * (0.5f + _e442)) + (40f * _e445))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_337_: bool;
var phi_344_: bool;
var phi_351_: bool;
let _e419 = (*uv)[0u];
let _e420 = (_e419 < 0f);
phi_337_ = _e420;
if !(_e420) {
let _e422 = (*uv)[0u];
phi_337_ = (_e422 > 1f);
}
let _e425 = phi_337_;
phi_344_ = _e425;
if !(_e425) {
let _e428 = (*uv)[1u];
phi_344_ = (_e428 < 0f);
}
let _e431 = phi_344_;
phi_351_ = _e431;
if !(_e431) {
let _e434 = (*uv)[1u];
phi_351_ = (_e434 > 1f);
}
let _e437 = phi_351_;
if _e437 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e438 = (*uv);
let _e439 = textureSample(uMapT, uMapS, _e438);
return _e439;
}
fn clRows_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var w: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
let _e423 = (*q_1);
let _e424 = (*q_1);
param_32 = ((_e424 * 0.9f) + vec2<f32>(3f, 3f));
let _e427 = noise_f((&param_32));
let _e428 = (*q_1);
param_33 = ((_e428 * 0.9f) + vec2<f32>(17f, 17f));
let _e431 = noise_f((&param_33));
let _e434 = (_e423 + (vec2<f32>(_e427, _e431) * 0.35f));
w = _e434;
let _e436 = w[1u];
let _e439 = w[0u];
let _e447 = w[0u];
let _e449 = w[1u];
param_34 = (_e434 * 0.8f);
let _e456 = noise_f((&param_34));
let _e465 = (*q_1);
param_35 = (_e465 * 5f);
let _e467 = noise_f((&param_35));
let _e471 = w[1u];
let _e473 = w[0u];
return vec2<f32>((((0.5f + (0.5f * sin(((_e436 * 7.5f) + (1.2f * sin((_e439 * 0.7f))))))) * (0.45f + (0.55f * (0.5f + (0.5f * sin((((_e447 * 5f) + (2.2f * floor((_e449 * 1.193662f)))) + (5f * _e456)))))))) + (0.3f * (_e467 - 0.5f))), cos(((_e471 * 7.5f) + (1.2f * sin((_e473 * 0.7f))))));
}
fn clBroad_f(q_2: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> f32 {
var param_36: vec2<f32>;
var phi_6163_: f32;
var phi_6162_: f32;
var phi_6161_: i32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
phi_6163_ = 0.5f;
phi_6162_ = 0f;
phi_6161_ = 0i;
loop {
let _e421 = phi_6163_;
let _e423 = phi_6162_;
let _e425 = phi_6161_;
local_13 = _e423;
if (_e425 < 3i) {
let _e427 = (*q_2);
let _e428 = (*t);
param_36 = (_e427 + vec2(_e428));
let _e431 = noise_f((&param_36));
let _e437 = (*q_2);
(*q_2) = ((mat2x2<f32>(vec2<f32>(1.73f, 1.19f), vec2<f32>(-1.19f, 1.73f)) * _e437) + vec2<f32>(3.3f, 3.3f));
let _e441 = (*t);
(*t) = (_e441 * -1.6f);
local_14 = (_e421 * 0.5f);
local_15 = (_e423 + (_e421 * abs(((2f * _e431) - 1f))));
continue;
} else {
break;
}
continuing {
let _e450 = local_14;
phi_6163_ = _e450;
let _e453 = local_15;
phi_6162_ = _e453;
phi_6161_ = (_e425 + 1i);
}
}
let _e446 = local_13;
return (_e446 * 1.1f);
}
fn clLumps_f(q_3: ptr<function, vec2<f32>>, t_1: ptr<function, f32>) -> vec2<f32> {
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var phi_6160_: f32;
var phi_6156_: f32;
var phi_6155_: i32;
var local_16: f32;
var phi_6159_: f32;
var phi_6158_: f32;
var phi_6157_: i32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
phi_6160_ = 0.5f;
phi_6156_ = 0f;
phi_6155_ = 0i;
loop {
let _e422 = phi_6160_;
let _e424 = phi_6156_;
let _e426 = phi_6155_;
local_16 = _e424;
local_20 = _e422;
local_22 = _e424;
if (_e426 < 3i) {
let _e428 = (*q_3);
let _e429 = (*t_1);
param_37 = (_e428 + vec2(_e429));
let _e432 = noise_f((&param_37));
let _e438 = (*q_3);
(*q_3) = ((mat2x2<f32>(vec2<f32>(1.73f, 1.19f), vec2<f32>(-1.19f, 1.73f)) * _e438) + vec2<f32>(3.3f, 3.3f));
let _e442 = (*t_1);
(*t_1) = (_e442 * -1.6f);
local_18 = (_e422 * 0.5f);
local_19 = (_e424 + (_e422 * abs(((2f * _e432) - 1f))));
continue;
} else {
break;
}
continuing {
let _e479 = local_18;
phi_6160_ = _e479;
let _e482 = local_19;
phi_6156_ = _e482;
phi_6155_ = (_e426 + 1i);
}
}
let _e447 = local_16;
let _e487 = local_20;
phi_6159_ = _e487;
let _e492 = local_22;
phi_6158_ = _e492;
phi_6157_ = 0i;
loop {
let _e450 = phi_6159_;
let _e452 = phi_6158_;
let _e454 = phi_6157_;
local_17 = _e452;
if (_e454 < 2i) {
let _e456 = (*q_3);
let _e457 = (*t_1);
param_38 = (_e456 + vec2(_e457));
let _e460 = noise_f((&param_38));
let _e466 = (*q_3);
(*q_3) = ((mat2x2<f32>(vec2<f32>(1.73f, 1.19f), vec2<f32>(-1.19f, 1.73f)) * _e466) + vec2<f32>(3.3f, 3.3f));
let _e470 = (*t_1);
(*t_1) = (_e470 * -1.6f);
local_21 = (_e450 * 0.5f);
local_23 = (_e452 + (_e450 * abs(((2f * _e460) - 1f))));
continue;
} else {
break;
}
continuing {
let _e489 = local_21;
phi_6159_ = _e489;
let _e494 = local_23;
phi_6158_ = _e494;
phi_6157_ = (_e454 + 1i);
}
}
let _e475 = local_17;
return vec2<f32>(_e475, (_e447 * 1.1f));
}
fn clHue_f(k_1: ptr<function, vec3<f32>>, much: ptr<function, f32>) -> vec3<f32> {
let _e419 = (*k_1);
let _e420 = (*k_1);
(*k_1) = (_e420 * _e419);
let _e422 = (*k_1);
let _e423 = (*k_1);
let _e428 = (*much);
let _e429 = clAll;
return mix(vec3<f32>(1f, 1f, 1f), (_e422 / vec3(max(dot(_e423, vec3<f32>(0.3f, 0.5f, 0.2f)), 0.02f))), vec3((_e428 * _e429)));
}
fn clDay_f(a_1: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_6154_: vec3<f32>;
let _e421 = given.uTone;
if (_e421 < 0.5f) {
let _e423 = (*a_1);
let _e424 = (*b);
phi_6154_ = mix(_e423, _e424, vec3((_e421 * 2f)));
} else {
let _e428 = (*b);
let _e429 = (*c_6);
phi_6154_ = mix(_e428, _e429, vec3(((_e421 * 2f) - 1f)));
}
let _e435 = phi_6154_;
return _e435;
}
fn clRain_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: f32;
var param_59: vec3<f32>;
var param_60: f32;
var param_61: vec3<f32>;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var uv_1: vec2<f32>;
var rolls: vec2<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: f32;
var g: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var w_1: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: f32;
var m1_: vec4<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var m2_: vec4<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: i32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var g_1: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var rh: vec2<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var phi_6380_: vec3<f32>;
var phi_6365_: vec3<f32>;
var phi_6363_: vec3<f32>;
var phi_6361_: f32;
var phi_6372_: f32;
var phi_6370_: f32;
var phi_6368_: vec2<f32>;
var phi_6367_: f32;
var phi_6366_: i32;
var phi_6500_: vec2<f32>;
var phi_6499_: f32;
var phi_6497_: i32;
var local_24: f32;
var local_25: vec2<f32>;
var phi_6374_: f32;
var phi_6373_: f32;
var phi_6382_: f32;
var phi_6375_: f32;
var phi_6396_: vec3<f32>;
var phi_6398_: vec3<f32>;
var phi_6414_: vec3<f32>;
var phi_6406_: vec3<f32>;
var phi_6415_: f32;
var phi_6411_: vec3<f32>;
var phi_6424_: vec3<f32>;
var phi_6423_: vec3<f32>;
var phi_6422_: i32;
var phi_6457_: f32;
var phi_6458_: f32;
var phi_6466_: f32;
var phi_6463_: f32;
var phi_6467_: f32;
var phi_6469_: f32;
var phi_6494_: f32;
var local_26: vec3<f32>;
var phi_6437_: vec3<f32>;
var phi_6441_: vec3<f32>;
var phi_6443_: vec3<f32>;
var phi_6446_: f32;
var phi_6450_: vec3<f32>;
var phi_6448_: i32;
var phi_6449_: vec3<f32>;
var phi_6456_: vec3<f32>;
var local_27: vec2<f32>;
var local_28: f32;
var local_29: vec2<f32>;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
let _e512 = given.uLevel;
let _e515 = given.uRes[1u];
let _e516 = (1.2f / _e515);
let _e519 = given.uOwn[3i];
param_39 = _e519;
let _e520 = clUp_f((&param_39));
param_40 = -(_e519);
let _e522 = clUp_f((&param_40));
let _e525 = given.uOwn[1i];
param_41 = _e525;
let _e526 = clUp_f((&param_41));
param_42 = -(_e525);
let _e528 = clUp_f((&param_42));
let _e531 = given.uOwn[4i];
param_43 = -(_e531);
let _e533 = clUp_f((&param_43));
let _e536 = given.uOwn[7i];
param_44 = _e536;
let _e537 = clUp_f((&param_44));
param_45 = -(_e536);
let _e539 = clUp_f((&param_45));
let _e542 = given.uOwn[2i];
param_46 = _e542;
let _e543 = clUp_f((&param_46));
let _e544 = -(_e542);
param_47 = _e544;
let _e545 = clUp_f((&param_47));
param_48 = vec3<f32>(0.85f, 0.9f, 0.8f);
param_49 = vec3<f32>(1f, 0.64f, 0.28f);
param_50 = vec3<f32>(1f, 0.33f, 0.17f);
let _e551 = clDay_f((&param_48), (&param_49), (&param_50));
let _e552 = (_e551 * 1.15f);
param_51 = vec3<f32>(0.1f, 0.2f, 0.26f);
param_52 = vec3<f32>(0.07f, 0.15f, 0.17f);
param_53 = vec3<f32>(0.11f, 0.07f, 0.14f);
let _e553 = clDay_f((&param_51), (&param_52), (&param_53));
param_54 = vec3<f32>(0.018f, 0.03f, 0.055f);
param_55 = vec3<f32>(0.018f, 0.024f, 0.05f);
param_56 = vec3<f32>(0.028f, 0.018f, 0.045f);
let _e554 = clDay_f((&param_54), (&param_55), (&param_56));
let _e555 = clAll;
phi_6380_ = _e554;
phi_6365_ = _e553;
phi_6363_ = _e552;
if (_e555 > 0f) {
let _e557 = vec3(_e520);
let _e559 = vec3(_e522);
let _e563 = given.uKind[3i];
param_57 = _e563;
param_58 = 0.5f;
let _e564 = clHue_f((&param_57), (&param_58));
let _e570 = given.uKind[0i];
param_59 = _e570;
param_60 = 0.6f;
let _e571 = clHue_f((&param_59), (&param_60));
let _e577 = given.uKind[1i];
param_61 = _e577;
param_62 = 0.5f;
let _e578 = clHue_f((&param_61), (&param_62));
phi_6380_ = (mix(mix(_e554, vec3<f32>(0.2f, 0.23f, 0.28f), _e557), vec3<f32>(0.006f, 0.009f, 0.018f), _e559) * _e578);
phi_6365_ = (mix(mix(_e553, vec3<f32>(0.5f, 0.62f, 0.72f), _e557), vec3<f32>(0.015f, 0.025f, 0.05f), _e559) * _e571);
phi_6363_ = (mix(mix(_e552, vec3<f32>(1.25f, 1.25f, 1.2f), _e557), vec3<f32>(0.16f, 0.2f, 0.28f), _e559) * _e564);
}
let _e581 = phi_6380_;
let _e583 = phi_6365_;
let _e585 = phi_6363_;
let _e587 = given.uTravel;
let _e590 = given.uTime;
let _e591 = (_e590 * 0.004f);
let _e592 = ((_e587 * 0.02f) + _e591);
let _e594 = given.uHits;
let _e596 = given.uCue;
let _e599 = (*p_8)[1u];
let _e600 = (((-0.14f - (0.17f * max(_e537, _e545))) + (0.16f * _e543)) - _e599);
let _e601 = max(_e600, 0.002f);
let _e602 = (0.05f / _e601);
let _e604 = (*p_8)[0u];
let _e607 = (_e592 * 4f);
param_63 = vec2<f32>((((_e604 * _e602) * 5f) + _e607), ((0.8f / _e601) + (_e590 * 0.12f)));
let _e613 = noise_f((&param_63));
let _e614 = (_e613 - 0.5f);
let _e615 = step(0f, _e600);
if (_e615 > 0.5f) {
phi_6361_ = ((_e600 * 1.05f) + ((_e614 * 0.07f) * clamp((_e600 * 5f), 0f, 1f)));
} else {
phi_6361_ = -(_e600);
}
let _e625 = phi_6361_;
let _e626 = max(_e625, 0f);
let _e627 = (*p_8)[0u];
let _e630 = (_e627 + ((_e615 * _e614) * 0.02f));
let _e635 = exp(-(pow(((_e630 + 0.3f) * 1.15f), 2f)));
param_64 = vec2<f32>(((_e630 * 1.9f) + _e592), 3f);
let _e642 = noise_f((&param_64));
let _e647 = (_e592 * 2f);
param_65 = vec2<f32>(((_e630 * 8f) + _e647), 7f);
let _e650 = noise_f((&param_65));
let _e652 = (((mix(0.21f, 0.14f, _e512) - (0.07f * _e630)) + (0.05f * (_e642 - 0.5f))) + (0.016f * _e650));
let _e655 = exp((_e626 * -11f));
let _e657 = (0.1f + (0.9f * _e635));
let _e672 = (0.5f * _e512);
let _e675 = ((((_e585 * _e657) * (0.5f + (0.6f * _e512))) * (_e655 + (0.6f * exp((_e626 * -60f))))) + (((_e583 * (1f - _e655)) * (0.5f + (0.5f * _e635))) * (0.7f + _e672)));
uv_1 = ((vec2<f32>(_e630, 1f) / vec2(max(_e626, 0.03f))) * 0.4f);
let _e682 = uv_1[0u];
uv_1[0u] = (_e682 + _e647);
let _e684 = uv_1;
param_66 = (_e684 * vec2<f32>(0.7f, 1.3f));
param_67 = _e591;
let _e686 = clLumps_f((&param_66), (&param_67));
rolls = _e686;
let _e688 = rolls[0u];
let _e689 = uv_1;
param_68 = ((_e689 + vec2<f32>(0f, 0.14f)) * vec2<f32>(0.7f, 1.3f));
param_69 = _e591;
let _e692 = clBroad_f((&param_68), (&param_69));
phi_6372_ = _e692;
phi_6370_ = _e688;
if (_e528 > 0f) {
let _e694 = uv_1[0u];
let _e697 = uv_1[1u];
let _e699 = uv_1[0u];
let _e701 = uv_1[1u];
param_70 = vec2<f32>((_e699 * 0.5f), _e701);
let _e703 = noise_f((&param_70));
g = vec2<f32>((_e694 * 0.1f), ((_e697 * 3.6f) + (0.35f * _e703)));
let _e708 = g[1u];
let _e712 = (0.5f + (0.5f * sin((_e708 * 5f))));
let _e713 = g[1u];
let _e722 = uv_1;
param_71 = (_e722 * vec2<f32>(0.8f, 3f));
let _e724 = noise_f((&param_71));
let _e730 = rolls[1u];
rolls[1u] = mix(_e730, _e712, _e528);
phi_6372_ = mix(_e692, (0.5f + (0.5f * sin(((_e713 + 0.2f) * 5f)))), _e528);
phi_6370_ = mix(_e688, ((0.15f + ((0.7f * _e712) * _e712)) + (0.2f * (_e724 - 0.5f))), _e528);
}
let _e734 = phi_6372_;
let _e736 = phi_6370_;
phi_6374_ = _e734;
phi_6373_ = _e736;
if (_e526 > 0f) {
let _e738 = uv_1;
param_72 = (_e738 * 0.9f);
let _e741 = noise_f((&param_72));
let _e742 = uv_1;
param_73 = ((_e742 * 0.9f) + vec2<f32>(9f, 9f));
let _e745 = noise_f((&param_73));
let _e749 = ((_e738 * vec2<f32>(3.6f, 4f)) + ((vec2<f32>(_e741, _e745) - vec2<f32>(0.5f, 0.5f)) * 0.25f));
phi_6368_ = vec2<f32>(0f, 0f);
phi_6367_ = 0f;
phi_6366_ = -1i;
loop {
let _e752 = phi_6368_;
let _e754 = phi_6367_;
let _e756 = phi_6366_;
local_24 = _e754;
local_25 = _e752;
if (_e756 <= 1i) {
phi_6500_ = _e752;
phi_6499_ = _e754;
phi_6497_ = -1i;
loop {
let _e759 = phi_6500_;
let _e761 = phi_6499_;
let _e763 = phi_6497_;
local_27 = _e759;
local_28 = _e761;
if (_e763 <= 1i) {
let _e768 = (floor(_e749) + vec2<f32>(f32(_e763), f32(_e756)));
param_74 = _e768;
let _e769 = hash22_f((&param_74));
let _e774 = (((_e768 + vec2<f32>(0.5f, 0.5f)) + ((_e769 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) - _e749);
let _e777 = exp((-6f * dot(_e774, _e774)));
local_29 = (_e759 + (_e774 * _e777));
local_30 = (_e761 + _e777);
continue;
} else {
break;
}
continuing {
let _e1603 = local_29;
phi_6500_ = _e1603;
let _e1606 = local_30;
phi_6499_ = _e1606;
phi_6497_ = (_e763 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1596 = local_27;
phi_6368_ = _e1596;
let _e1599 = local_28;
phi_6367_ = _e1599;
phi_6366_ = (_e756 + 1i);
}
}
let _e784 = local_24;
let _e785 = max(_e784, 0.0001f);
let _e789 = clamp((1f + (log(_e785) * 0.7692308f)), 0f, 1f);
let _e792 = local_25;
let _e798 = rolls[1u];
rolls[1u] = mix(_e798, 0.35f, _e526);
let _e800 = dot((_e792 / vec2(_e785)), vec2<f32>(-0.5f, 0.85f));
phi_6374_ = mix(_e734, (0.35f + ((_e800 * 0.484f) * _e789)), _e526);
phi_6373_ = mix(_e736, (0.12f + (0.75f * _e789)), _e526);
}
let _e807 = phi_6374_;
let _e809 = phi_6373_;
let _e810 = (_e533 > 0f);
phi_6382_ = _e809;
phi_6375_ = _e807;
if _e810 {
let _e811 = uv_1;
param_75 = (_e811 * 2.4f);
let _e813 = clRows_f((&param_75));
w_1 = _e813;
let _e815 = w_1[0u];
let _e820 = rolls[1u];
rolls[1u] = mix(_e820, 0.4f, _e533);
let _e823 = w_1[1u];
phi_6382_ = mix(_e809, (0.1f + (0.8f * _e815)), _e533);
phi_6375_ = mix(_e807, (0.4f + (0.14f * _e823)), _e533);
}
let _e828 = phi_6382_;
let _e830 = phi_6375_;
let _e831 = uv_1;
param_76 = ((_e831 * vec2<f32>(0.3f, 0.8f)) + vec2<f32>(4f, 4f));
let _e834 = noise_f((&param_76));
let _e836 = rolls[1u];
let _e840 = clamp((0.5f + ((_e830 - _e836) * 3.5f)), 0f, 1f);
let _e841 = (_e626 - _e652);
let _e842 = max(_e841, 0f);
let _e871 = (((_e581 * (((0.2f + ((1.6f * _e834) * _e828)) + (0.8f * _e828)) + ((1.6f * _e840) * _e828))) * mix(1.15f, 0.5f, clamp((_e626 * 1.5f), 0f, 1f))) + (((mix(_e585, (_e583 * 3f), vec3<f32>(0.4f, 0.4f, 0.4f)) * _e657) * (0.25f + _e672)) * (((0.2f * _e840) * exp((_e842 * -9f))) + (0.45f * exp((_e842 * -30f))))));
let _e875 = smoothstep(-0.015f, 0.02f, (_e841 + (0.05f * (_e828 - 0.35f))));
phi_6396_ = _e871;
if _e810 {
phi_6396_ = mix(_e871, mix(((_e583 * 1.3f) + (_e675 * 0.3f)), ((_e871 * 1.4f) + ((_e585 * 0.12f) * _e635)), vec3(smoothstep(0.2f, 0.6f, _e828))), vec3(_e533));
}
let _e889 = phi_6396_;
phi_6398_ = _e889;
if (_e539 > 0f) {
let _e891 = uv_1;
param_77 = ((_e891 * vec2<f32>(0.5f, 0.9f)) + vec2<f32>(0f, (3f + (_e590 * 0.02f))));
let _e897 = noise_f((&param_77));
let _e899 = exp((_e842 * -2.6f));
let _e902 = given.uKind[4i];
let _e916 = given.uKind[2i];
let _e920 = given.uTexture;
phi_6398_ = (_e889 + ((((((_e902 * _e902) * (0.4f + (1.1f * _e512))) * ((0.3f * _e840) + ((0.9f * _e828) * smoothstep(0.35f, 0.8f, _e897)))) * _e899) + ((((((_e916 * _e916) * 0.4f) * _e920) * _e828) * _e897) * _e899)) * _e539));
}
let _e929 = phi_6398_;
let _e930 = clAll;
phi_6414_ = _e929;
if (_e930 > 0f) {
param_78 = vec2<f32>(clamp((0.5f + (_e630 * 0.56f)), 0f, 1f), clamp((0.75f - (_e626 * 1.4f)), 0f, 1f));
let _e939 = piece_f((&param_78));
let _e940 = clAll;
let _e941 = _e939.xyz;
phi_6414_ = (_e929 + (((((((_e941 * _e941) * 0.4f) + (_e941 * 0.05f)) * _e940) * _e828) * _e828) * (0.5f + _e520)));
}
let _e953 = phi_6414_;
phi_6406_ = _e675;
if (_e522 > 0f) {
param_79 = vec2<f32>(_e630, _e626);
let _e957 = clStars_f((&param_79));
phi_6406_ = (_e675 + ((((vec3<f32>(0.7f, 0.8f, 1f) * _e522) * _e957) * smoothstep(0.02f, 0.1f, _e626)) * 0.8f));
}
let _e964 = phi_6406_;
phi_6415_ = _e875;
phi_6411_ = _e964;
if (_e537 > 0f) {
let _e968 = vec2<f32>((_e630 + 0.2f), (_e626 - 0.17f));
let _e970 = (length(_e968) * 3.7037036f);
let _e971 = smoothstep(1.02f, 0.99f, _e970);
let _e974 = given.uKind[3i];
param_80 = (_e968 * 9f);
let _e981 = fbm_f((&param_80));
let _e984 = ((mix(_e585, ((_e974 * _e974) * 1.5f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (1.1f + _e672)) * (0.85f + (0.2f * _e981)));
param_81 = (_e970 - 1f);
let _e991 = clUp_f((&param_81));
phi_6415_ = (_e875 * (1f - ((0.3f * _e537) * _e971)));
phi_6411_ = (mix(_e964, _e984, vec3((_e971 * _e537))) + ((((_e984 * _e537) * 0.35f) * exp((_e991 * -3f))) * (1f - _e971)));
}
let _e1004 = phi_6415_;
let _e1006 = phi_6411_;
let _e1008 = mix(_e1006, _e953, vec3(_e1004));
phi_6424_ = _e1008;
if (_e542 < 0f) {
param_82 = vec2<f32>((((_e630 * 1.4f) + 0.3f) + (_e592 * 0.2f)), _e626);
param_83 = 13.3f;
param_84 = 0.46f;
param_85 = _e585;
param_86 = (_e581 * 1.5f);
param_87 = _e1006;
param_88 = 0.5f;
let _e1016 = clRange_f((&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
m1_ = _e1016;
param_89 = vec2<f32>((_e630 + (_e592 * 0.4f)), _e626);
param_90 = 4.3f;
param_91 = 0.24f;
param_92 = _e585;
param_93 = _e581;
param_94 = _e1006;
param_95 = 0.2f;
let _e1020 = clRange_f((&param_89), (&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95));
m2_ = _e1020;
let _e1023 = m1_[3u];
let _e1029 = m2_[3u];
phi_6424_ = mix(mix(_e1008, _e1016.xyz, vec3((_e1023 * _e544))), _e1020.xyz, vec3((_e1029 * _e544)));
}
let _e1034 = phi_6424_;
phi_6423_ = _e1034;
phi_6422_ = 0i;
loop {
let _e1036 = phi_6423_;
let _e1038 = phi_6422_;
local_26 = _e1036;
local_32 = _e1036;
if (_e1038 < 6i) {
let _e1040 = f32(_e1038);
let _e1041 = (_e1040 * 0.2f);
let _e1042 = min(_e1038, 4i);
if (_e1038 == 5i) {
phi_6457_ = 0f;
} else {
param_96 = _e1042;
let _e1044 = clLv_f((&param_96));
phi_6457_ = _e1044;
}
let _e1046 = phi_6457_;
let _e1049 = given.uKind[_e1042];
param_97 = (_e1040 + 2f);
let _e1061 = hash11_f((&param_97));
let _e1064 = (mix(0.07f, 0.34f, (_e1041 * _e1041)) * (0.75f + (0.5f * _e1061)));
let _e1066 = (0.5f * _e626);
let _e1069 = (_e626 * (0.45f + _e1066));
let _e1072 = given.uOwn[0i];
let _e1073 = (_e1072 > 0f);
phi_6458_ = _e1064;
if _e1073 {
phi_6458_ = (_e1064 * mix(1f, 0.3f, _e1072));
}
let _e1077 = phi_6458_;
let _e1078 = (_e1072 < 0f);
phi_6466_ = _e1077;
if _e1078 {
phi_6466_ = mix(_e1077, select(_e1077, 0.42f, (_e1038 == 3i)), -(_e1072));
}
let _e1084 = phi_6466_;
let _e1085 = (_e630 - _e1069);
let _e1087 = (_e626 * 5f);
let _e1090 = (_e590 * 0.05f);
param_98 = vec2<f32>((_e1087 + (_e1040 * 9f)), _e1090);
let _e1092 = noise_f((&param_98));
let _e1095 = ((_e1085 - ((fract(((0.37f + (_e1040 * 0.39f)) + (_e592 * mix(0.1f, 0.3f, _e1041)))) * 2.6f) - 1f)) + (0.05f * (_e1092 - 0.5f)));
phi_6463_ = _e1095;
if _e1073 {
let _e1098 = mix(5f, (0.4f + (_e1040 * 0.060000002f)), _e1072);
phi_6463_ = ((fract(((_e1095 / _e1098) + 0.5f)) - 0.5f) * _e1098);
}
let _e1105 = phi_6463_;
let _e1106 = (_e1038 == 3i);
phi_6467_ = _e1105;
if (_e1078 && _e1106) {
param_99 = vec2<f32>(_e1087, _e1090);
let _e1115 = noise_f((&param_99));
phi_6467_ = mix(_e1105, ((((_e630 - (_e1069 * 0.6f)) - 0.22f) - (0.1f * sin(_e592))) + (0.05f * (_e1115 - 0.5f))), -(_e1072));
}
let _e1122 = phi_6467_;
param_100 = vec2<f32>((_e1085 * mix(170f, 70f, _e1041)), (((_e626 * 1.2f) - (_e590 * mix(0.2f, 0.5f, _e1041))) + _e1040));
let _e1131 = noise_f((&param_100));
param_101 = vec2<f32>(((_e1085 * mix(18f, 6f, _e1041)) + (_e1040 * 3f)), ((_e626 * 0.9f) - _e1090));
let _e1139 = noise_f((&param_101));
let _e1161 = ((((smoothstep(_e1084, (_e1084 * 0.1f), abs(_e1122)) * (0.45f + (0.55f * _e1139))) * (0.7f + (0.3f * _e1131))) * smoothstep(0f, 0.012f, _e626)) * ((((0.55f + (0.45f * _e512)) + (0.5f * _e1046)) * mix(1f, 0.7f, _e1041)) * smoothstep((_e652 + 0.16f), (_e652 - 0.04f), _e626)));
phi_6494_ = _e1161;
if _e1078 {
if _e1106 {
phi_6469_ = (1f - (0.9f * _e1072));
} else {
phi_6469_ = (1f + _e1072);
}
let _e1166 = phi_6469_;
phi_6494_ = (_e1161 * _e1166);
}
let _e1169 = phi_6494_;
local_31 = mix(_e1036, (((_e581 * (0.75f + (0.5f * _e1131))) + (_e1006 * 0.12f)) + (((((((_e1049 * _e1049) * 1.4f) + (_e1049 * 0.3f)) * _e1046) * 0.45f) * exp((_e626 * -5f))) * (0.3f + (0.7f * _e1139)))), vec3(clamp(_e1169, 0f, 1f)));
continue;
} else {
break;
}
continuing {
let _e1623 = local_31;
phi_6423_ = _e1623;
phi_6422_ = (_e1038 + 1i);
}
}
let _e1192 = (_e531 > 0f);
let _e1635 = local_32;
phi_6437_ = _e1635;
if _e1192 {
param_102 = vec2<f32>(((_e630 * 1.6f) + _e647), 4f);
let _e1197 = noise_f((&param_102));
param_103 = vec2<f32>(((_e630 * 5f) - _e592), (_e590 * 0.03f));
let _e1204 = noise_f((&param_103));
param_104 = _e626;
let _e1208 = clUp_f((&param_104));
let _e1213 = exp((-(_e1208) / max((0.35f * ((0.5f * _e531) * ((0.6f + (0.7f * _e1197)) + (0.3f * _e1204)))), 0.01f)));
param_105 = vec2<f32>(((_e630 * 2f) + _e592), (_e626 * 14f));
let _e1223 = noise_f((&param_105));
let _e1233 = local_26;
param_106 = vec2<f32>(clamp((0.5f + (_e630 * 0.56f)), 0f, 1f), clamp((0.9f - (_e626 * 2f)), 0f, 1f));
let _e1242 = piece_f((&param_106));
let _e1243 = _e1242.xyz;
phi_6437_ = (mix(_e1233, ((((_e1006 * 0.3f) + (_e583 * 0.8f)) + (_e585 * 0.35f)) * (0.8f + (0.3f * _e1223))), vec3(((_e531 * clamp((_e1213 * 1.3f), 0f, 1f)) * 0.92f))) + (((((_e1243 * _e1243) * 0.5f) + (_e1243 * 0.12f)) * _e531) * (0.3f + _e1213)));
}
let _e1253 = phi_6437_;
let _e1276 = (*p_8)[0u];
let _e1278 = (_e592 * 0.6f);
param_107 = vec2<f32>(((_e1276 * 9f) + _e1278), 1f);
let _e1281 = noise_f((&param_107));
let _e1283 = (*p_8)[0u];
param_108 = vec2<f32>(((_e1283 * 2.6f) + _e1278), 5f);
let _e1287 = noise_f((&param_108));
let _e1291 = (*p_8)[0u];
param_109 = vec2<f32>((_e1291 * 40f), 2f);
let _e1294 = noise_f((&param_109));
let _e1298 = (vec3<f32>(0.008f, 0.012f, 0.012f) + (_e1006 * 0.05f));
phi_6441_ = _e1298;
if _e1192 {
phi_6441_ = mix(_e1298, (((_e1006 * 0.3f) + (_e583 * 0.8f)) + (_e585 * 0.3f)), vec3((_e531 * 0.8f)));
}
let _e1308 = phi_6441_;
let _e1309 = (-1.2f / _e515);
let _e1316 = (*p_8)[0u];
let _e1318 = (_e592 * 1.5f);
param_110 = vec2<f32>((((_e1316 * 1.4f) + _e1318) + 9f), 2f);
let _e1322 = noise_f((&param_110));
let _e1325 = (*p_8)[0u];
param_111 = vec2<f32>(((_e1325 * 6f) + _e1318), 8f);
let _e1329 = noise_f((&param_111));
let _e1336 = (2.4f / _e515);
let _e1341 = (*p_8)[0u];
let _e1343 = (_e592 * 2.6f);
param_112 = vec2<f32>((((_e1341 * 0.9f) + _e1343) + 3f), 6f);
let _e1347 = noise_f((&param_112));
let _e1353 = (*p_8)[0u];
param_113 = vec2<f32>(((_e1353 * 9f) + _e1343), 1.5f);
let _e1357 = noise_f((&param_113));
let _e1365 = mix(mix(mix((_e1253 + (((((_e585 * max(_e594, _e596)) * 0.4f) * exp(-(pow((((_e630 - (0.3f + (0.3f * sin((_e590 * 0.05f))))) + (_e626 * 0.3f)) * 6f), 2f)))) * smoothstep(0.6f, 0f, _e626)) * (0.4f + (0.6f * exp((_e626 * -8f)))))), _e1308, vec3(smoothstep(_e516, _e1309, (abs((_e600 + 0.001f)) - ((0.004f + ((0.012f * _e1281) * smoothstep(0.3f, 0.6f, _e1287))) + (0.003f * _e1294)))))), _e1308, vec3(smoothstep(_e516, _e1309, ((abs((_e600 - 0.045f)) - ((smoothstep(0.52f, 0.62f, _e1322) * 0.014f) * smoothstep(0f, 0.3f, (_e1329 + 0.3f)))) + _e1336)))), (_e1308 * 0.8f), vec3(smoothstep(_e516, _e1309, ((abs((_e600 - 0.13f)) - ((smoothstep(0.5f, 0.64f, _e1347) * 0.03f) * (0.7f + (0.3f * _e1357)))) + _e1336))));
let _e1367 = clamp((_e600 * 2.6f), 0f, 1f);
phi_6443_ = _e1365;
if (_e543 > 0f) {
let _e1369 = (*p_8)[0u];
let _e1374 = vec2<f32>((((_e1369 * _e602) * 7f) + _e607), (0.45000002f / _e601));
g_1 = _e1374;
param_114 = (_e1374 * vec2<f32>(0.25f, 0.5f));
let _e1376 = noise_f((&param_114));
let _e1381 = g_1[1u];
let _e1384 = g_1[0u];
param_115 = (_e1374 * 0.6f);
let _e1388 = noise_f((&param_115));
let _e1396 = given.uKind[2i];
let _e1411 = (((mix((_e1396 * _e1396), vec3<f32>(0.4f, 0.33f, 0.24f), vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.12f + (0.35f * _e512)) + (0.9f * _e520))) * ((0.55f + (0.6f * _e1376)) + (0.22f * (sin((((_e1381 * 9f) + (_e1384 * 1.2f)) + (5f * _e1388))) * smoothstep(0.02f, 0.14f, _e600))))) * (0.5f + (0.7f * _e635)));
phi_6443_ = mix(_e1365, mix(_e1411, ((_e1006 * 0.6f) + (_e1411 * 0.4f)), vec3((exp((_e600 * -14f)) * 0.8f))), vec3((_e543 * smoothstep(_e1309, _e516, _e600))));
}
let _e1423 = phi_6443_;
let _e1425 = (_e615 * (1f - _e543));
phi_6446_ = _e1425;
if _e1192 {
phi_6446_ = (_e1425 * (1f - (0.8f * _e531)));
}
let _e1437 = phi_6446_;
let _e1438 = (*p_8)[0u];
let _e1444 = vec2<f32>((((_e1438 * _e602) * 26f) + (_e592 * 20f)), (1.3000001f / _e601));
param_116 = floor(_e1444);
let _e1446 = hash22_f((&param_116));
rh = _e1446;
let _e1448 = rh[0u];
let _e1453 = rh[1u];
let _e1456 = fract(((_e590 * (0.2f + (0.15f * _e1448))) + (_e1453 * 9f)));
let _e1469 = rh[0u];
let _e1482 = given.uHigh;
let _e1485 = (mix(_e1423, ((_e1423 * mix(vec3<f32>(0.8f, 0.85f, 0.85f), vec3<f32>(0.3f, 0.42f, 0.45f), vec3(_e1367))) + (vec3<f32>(0f, 0.004f, 0.006f) * _e1367)), vec3(_e1425)) + (((((((_e1006 * 0.45f) + vec3<f32>(0.015f, 0.022f, 0.028f)) * ((smoothstep(0.09f, 0f, abs((length(((fract(_e1444) - vec2<f32>(0.5f, 0.5f)) - ((_e1446 - vec2<f32>(0.5f, 0.5f)) * 0.5f))) - (_e1456 * 0.3f)))) * (1f - _e1456)) * step(0.55f, _e1469))) * _e1437) * smoothstep(0.015f, 0.1f, _e600)) * (0.3f + (0.7f * _e512))) * (0.4f + _e1482)));
let _e1488 = given.uOwn[5i];
param_117 = -(_e1488);
let _e1490 = clUp_f((&param_117));
param_118 = _e1488;
let _e1491 = clUp_f((&param_118));
let _e1494 = (1f - max(_e1490, max(_e543, _e1491)));
phi_6449_ = _e1485;
if (_e1494 > 0f) {
phi_6450_ = _e1485;
phi_6448_ = 0i;
loop {
let _e1497 = phi_6450_;
let _e1499 = phi_6448_;
local_34 = _e1497;
if (_e1499 < 2i) {
let _e1501 = f32(_e1499);
let _e1503 = (21f + (13f * _e1501));
let _e1504 = (*p_8)[0u];
let _e1508 = (*p_8)[0u];
param_119 = vec2<f32>((_e1508 * 3f), _e1501);
let _e1511 = noise_f((&param_119));
let _e1513 = (((_e1504 * _e1503) + (_e1501 * 3.7f)) + (1.5f * _e1511));
let _e1514 = floor(_e1513);
param_120 = vec2<f32>(_e1514, (_e1501 + 3f));
let _e1517 = hash21_f((&param_120));
param_121 = vec2<f32>(_e1514, (_e1501 + 9f));
let _e1520 = hash21_f((&param_121));
param_122 = vec2<f32>(((((_e1514 / _e1503) * 1.6f) + 2f) + _e1501), 9f);
let _e1529 = noise_f((&param_122));
let _e1531 = ((0.04f + ((0.26f * _e1517) * _e1517)) * smoothstep(0.3f, 0.62f, _e1529));
let _e1532 = (*p_8)[1u];
let _e1536 = (max((_e1532 + 0.52f), 0f) / max(_e1531, 0.001f));
let _e1551 = ((0.11f * (1f - _e1536)) + 0.012f);
local_33 = mix(_e1497, vec3<f32>(0.004f, 0.007f, 0.006f), vec3(((smoothstep(_e1551, (_e1551 - ((0.9f * _e1503) / _e515)), abs((((fract(_e1513) - 0.5f) - ((_e1517 - 0.5f) * 0.5f)) - ((((_e1536 * _e1536) * _e1531) * _e1503) * (((_e1520 - 0.5f) * 1.6f) + (0.25f * sin(((_e590 * 0.45f) + (_e1514 * 1.3f))))))))) * step(_e1536, 1f)) * _e1494)));
continue;
} else {
break;
}
continuing {
let _e1641 = local_33;
phi_6450_ = _e1641;
phi_6448_ = (_e1499 + 1i);
}
}
let _e1645 = local_34;
phi_6449_ = _e1645;
}
let _e1570 = phi_6449_;
let _e1571 = (*p_8)[1u];
let _e1574 = mix(_e1570, vec3<f32>(0.004f, 0.007f, 0.006f), vec3(smoothstep(-0.52f, -0.6f, _e1571)));
phi_6456_ = _e1574;
if (_e1488 > 0f) {
let _e1581 = (*p_8);
param_123 = _e1581;
let _e1582 = clFirs_f((&param_123));
phi_6456_ = mix(_e1574, (vec3<f32>(0.004f, 0.007f, 0.006f) + ((_e583 * 0.02f) * (1f + (2f * _e520)))), vec3((_e1582 * _e1488)));
}
let _e1587 = phi_6456_;
return _e1587;
}
fn clBank_f(q_4: ptr<function, vec2<f32>>, seed_1: ptr<function, f32>, tall: ptr<function, f32>, lumps: ptr<function, f32>) -> f32 {
let _e421 = (*tall);
let _e423 = min(1f, (_e421 * 5f));
let _e424 = (*tall);
let _e426 = (*q_4)[1u];
let _e429 = (*lumps);
clEdge = ((((_e424 - _e426) * 1.6666666f) + (((min(_e429, 0.61f) - 0.36f) * 1.35f) * _e423)) - (0.1f * (1f - _e423)));
let _e438 = (*q_4)[1u];
let _e439 = (*lumps);
let _e442 = (*seed_1);
clBase = ((_e438 + (0.09f * _e439)) + _e442);
let _e444 = clEdge;
let _e445 = clBase;
return min(_e444, (_e445 * 4.5f));
}
fn clTall_f(x_2: ptr<function, f32>, seed_2: ptr<function, f32>, cover: ptr<function, f32>, swell: ptr<function, f32>) -> f32 {
var param_124: f32;
var param_125: f32;
var param_126: f32;
let _e424 = (*x_2);
let _e426 = (*seed_2);
param_124 = ((_e424 * 0.42f) + _e426);
let _e428 = clN1_f((&param_124));
let _e429 = (*x_2);
let _e431 = (*seed_2);
param_125 = ((_e429 * 1.1f) + (_e431 * 3f));
let _e434 = clN1_f((&param_125));
let _e437 = (*cover);
let _e438 = (*cover);
let _e440 = smoothstep(_e437, (_e438 + 0.3f), (_e428 + (0.3f * _e434)));
let _e443 = (*x_2);
let _e445 = (*seed_2);
param_126 = ((_e443 * 0.8f) + (_e445 * 5f));
let _e448 = clN1_f((&param_126));
let _e453 = (*swell);
return max((((((_e440 * (2f - _e440)) * (0.5f + (0.55f * _e448))) * 0.84f) * _e453) - 0.05f), 0f);
}
fn clHeaps_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var sun: vec2<f32>;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: f32;
var param_153: vec3<f32>;
var param_154: f32;
var param_155: vec3<f32>;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: f32;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var rows: vec2<f32>;
var param_170: vec2<f32>;
var k_2: vec2<f32>;
var param_171: i32;
var param_172: i32;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var q_5: vec2<f32>;
var m: vec4<f32>;
var param_177: i32;
var param_178: vec2<f32>;
var param_179: f32;
var param_180: f32;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: vec3<f32>;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var lumps_1: vec2<f32>;
var param_195: vec2<f32>;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var q2_: vec2<f32>;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: i32;
var param_223: f32;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var g_2: vec2<f32>;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: f32;
var q_6: vec2<f32>;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: f32;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var phi_6191_: vec3<f32>;
var phi_6181_: vec3<f32>;
var phi_6179_: vec3<f32>;
var phi_6177_: vec3<f32>;
var phi_6175_: vec3<f32>;
var phi_6183_: vec3<f32>;
var phi_6187_: vec3<f32>;
var phi_6198_: vec3<f32>;
var phi_6229_: vec2<f32>;
var phi_6196_: vec3<f32>;
var phi_6192_: i32;
var phi_2250_: bool;
var phi_6318_: vec3<f32>;
var phi_6239_: f32;
var phi_6242_: f32;
var phi_6240_: vec2<f32>;
var phi_6244_: f32;
var phi_6255_: vec2<f32>;
var phi_6260_: f32;
var phi_6259_: f32;
var phi_6261_: f32;
var phi_6322_: f32;
var phi_6304_: vec3<f32>;
var phi_6305_: vec3<f32>;
var phi_6329_: vec3<f32>;
var local_35: vec3<f32>;
var phi_6205_: vec3<f32>;
var phi_6208_: vec3<f32>;
var phi_6211_: vec3<f32>;
var phi_6212_: vec3<f32>;
var phi_6209_: i32;
var phi_6349_: vec3<f32>;
var phi_6210_: vec3<f32>;
var phi_6223_: vec3<f32>;
var local_36: vec3<f32>;
var local_37: vec3<f32>;
let _e537 = given.uLevel;
let _e540 = given.uOwn[3i];
param_127 = _e540;
let _e541 = clUp_f((&param_127));
param_128 = -(_e540);
let _e543 = clUp_f((&param_128));
let _e546 = given.uOwn[4i];
param_129 = _e546;
let _e547 = clUp_f((&param_129));
param_130 = -(_e546);
let _e549 = clUp_f((&param_130));
let _e552 = given.uOwn[7i];
param_131 = _e552;
let _e553 = clUp_f((&param_131));
param_132 = -(_e552);
let _e555 = clUp_f((&param_132));
let _e558 = given.uOwn[1i];
param_133 = _e558;
let _e559 = clUp_f((&param_133));
param_134 = -(_e558);
let _e561 = clUp_f((&param_134));
let _e563 = given.uTone;
sun = vec2<f32>(-0.5f, mix(0.02f, -0.2f, _e563));
let _e568 = given.uOwn[2i];
param_135 = _e568;
let _e569 = clUp_f((&param_135));
let _e570 = (0.22f * _e569);
let _e571 = (-0.4f + _e570);
param_136 = vec3<f32>(1f, 0.9f, 0.72f);
param_137 = vec3<f32>(1f, 0.6f, 0.28f);
param_138 = vec3<f32>(1f, 0.32f, 0.15f);
let _e572 = clDay_f((&param_136), (&param_137), (&param_138));
let _e573 = (_e572 * 1.4f);
param_139 = vec3<f32>(0.008f, 0.04f, 0.15f);
param_140 = vec3<f32>(0.006f, 0.022f, 0.1f);
param_141 = vec3<f32>(0.01f, 0.01f, 0.055f);
let _e574 = clDay_f((&param_139), (&param_140), (&param_141));
param_142 = vec3<f32>(0.03f, 0.11f, 0.26f);
param_143 = vec3<f32>(0.035f, 0.085f, 0.19f);
param_144 = vec3<f32>(0.085f, 0.045f, 0.14f);
let _e575 = clDay_f((&param_142), (&param_143), (&param_144));
param_145 = vec3<f32>(0.16f, 0.28f, 0.4f);
param_146 = vec3<f32>(0.46f, 0.3f, 0.15f);
param_147 = vec3<f32>(0.45f, 0.14f, 0.1f);
let _e576 = clDay_f((&param_145), (&param_146), (&param_147));
param_148 = vec3<f32>(0.03f, 0.055f, 0.12f);
param_149 = vec3<f32>(0.028f, 0.04f, 0.1f);
param_150 = vec3<f32>(0.04f, 0.025f, 0.075f);
let _e577 = clDay_f((&param_148), (&param_149), (&param_150));
let _e578 = clAll;
phi_6191_ = _e577;
phi_6181_ = _e573;
phi_6179_ = _e574;
phi_6177_ = _e575;
phi_6175_ = _e576;
if (_e578 > 0f) {
let _e580 = vec3(_e541);
let _e582 = vec3(_e543);
let _e586 = given.uKind[3i];
param_151 = _e586;
param_152 = 0.35f;
let _e587 = clHue_f((&param_151), (&param_152));
let _e593 = given.uKind[0i];
param_153 = _e593;
param_154 = 0.7f;
let _e594 = clHue_f((&param_153), (&param_154));
param_155 = _e593;
param_156 = 0.5f;
let _e598 = clHue_f((&param_155), (&param_156));
let _e604 = given.uKind[2i];
param_157 = _e604;
param_158 = 0.6f;
let _e605 = clHue_f((&param_157), (&param_158));
let _e611 = given.uKind[1i];
param_159 = _e611;
param_160 = 0.5f;
let _e612 = clHue_f((&param_159), (&param_160));
let _e614 = sun;
sun = mix(mix(mix(_e614, vec2<f32>(-0.42f, 0.36f), vec2(_e541)), vec2<f32>(-0.34f, 0.22f), vec2(_e543)), vec2<f32>(0.16f, 0.1f), vec2(_e553));
phi_6191_ = (mix(mix(_e577, vec3<f32>(0.26f, 0.31f, 0.4f), _e580), vec3<f32>(0.008f, 0.012f, 0.025f), _e582) * _e612);
phi_6181_ = (mix(mix(_e573, vec3<f32>(1.5f, 1.45f, 1.35f), _e580), vec3<f32>(0.3f, 0.34f, 0.42f), _e582) * _e587);
phi_6179_ = (mix(mix(_e574, vec3<f32>(0.05f, 0.16f, 0.4f), _e580), vec3<f32>(0.003f, 0.006f, 0.016f), _e582) * _e594);
phi_6177_ = (mix(mix(_e575, vec3<f32>(0.22f, 0.42f, 0.66f), _e580), vec3<f32>(0.012f, 0.022f, 0.05f), _e582) * _e598);
phi_6175_ = (mix(mix(_e576, vec3<f32>(0.75f, 0.85f, 0.9f), _e580), vec3<f32>(0.04f, 0.055f, 0.085f), _e582) * _e605);
}
let _e622 = phi_6191_;
let _e624 = phi_6181_;
let _e626 = phi_6179_;
let _e628 = phi_6177_;
let _e630 = phi_6175_;
let _e632 = (*p_9)[1u];
let _e633 = (_e571 - _e632);
let _e634 = (*p_9);
let _e635 = (_e569 > 0f);
if (_e635 && (_e633 > 0f)) {
let _e638 = max(_e633, 0.002f);
let _e641 = (*p_9)[0u];
let _e646 = given.uTime;
param_161 = vec2<f32>(((_e641 * (0.05f / _e638)) * 6f), ((0.90000004f / _e638) + (_e646 * 0.12f)));
let _e650 = noise_f((&param_161));
let _e651 = (_e650 - 0.5f);
let _e652 = (*p_9)[0u];
(*p_9) = vec2<f32>((_e652 + (_e651 * 0.03f)), ((_e571 + (_e633 * 1.9f)) + ((_e651 * 0.09f) * clamp((_e633 * 6f), 0f, 1f))));
}
let _e663 = (*p_9)[1u];
let _e666 = clamp(((_e663 - _e571) * 1.3f), 0f, 1f);
let _e673 = (*p_9);
let _e674 = sun;
let _e676 = length((_e673 - _e674));
let _e678 = given.uHits;
let _e680 = given.uCue;
let _e681 = max(_e678, _e680);
let _e688 = ((_e624 * (0.9f + (0.5f * _e681))) * exp((_e676 * -11f)));
let _e689 = mix(_e624, vec3<f32>(0.7f, 0.85f, 0.9f), vec3<f32>(0.55f, 0.55f, 0.55f));
let _e699 = (mix(mix(_e630, _e628, vec3(smoothstep(0f, 0.3f, _e666))), _e626, vec3(smoothstep(0.2f, 0.9f, _e666))) + (((_e689 * 0.26f) * exp((_e676 * -2f))) + ((_e624 * 0.3f) * exp((_e676 * -4.5f)))));
let _e701 = (_e699 + (_e688 * 0.4f));
phi_6183_ = _e699;
if (_e543 > 0f) {
let _e704 = (*p_9);
param_162 = _e704;
let _e705 = clStars_f((&param_162));
phi_6183_ = (_e699 + (((vec3<f32>(0.8f, 0.85f, 1f) * _e543) * _e705) * smoothstep(0f, 0.5f, _e666)));
}
let _e711 = phi_6183_;
let _e720 = (_e711 + (_e688 + ((_e624 * ((5f * (1f - _e553)) + (3f * _e543))) * smoothstep(0.034f, 0.03f, _e676))));
phi_6187_ = _e720;
if (_e553 > 0f) {
let _e722 = (*p_9);
let _e723 = sun;
let _e724 = (_e722 - _e723);
let _e726 = (length(_e724) * 4f);
let _e729 = given.uRes[1u];
let _e731 = (12f / _e729);
let _e734 = smoothstep((1f + _e731), (1f - _e731), _e726);
param_163 = ((_e724 * 7f) + vec2<f32>(3f, 3f));
let _e737 = fbm_f((&param_163));
param_164 = (1f - (_e726 * _e726));
let _e740 = clUp_f((&param_164));
let _e744 = given.uKind[3i];
let _e756 = (((mix(_e624, ((_e744 * _e744) * 1.6f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.5f + (0.5f * sqrt(_e740)))) * (0.75f + (0.5f * _e737))) * (0.8f + (0.3f * _e537)));
let _e757 = (*p_9)[1u];
param_165 = (_e726 - 1f);
let _e769 = clUp_f((&param_165));
phi_6187_ = (mix(_e720, mix(_e756, _e701, vec3((0.25f + (0.45f * smoothstep(0.1f, -0.35f, _e757))))), vec3((_e734 * _e553))) + ((((_e756 * _e553) * 0.3f) * exp((_e769 * -5f))) * (1f - _e734)));
}
let _e778 = phi_6187_;
let _e780 = (*p_9)[0u];
let _e783 = given.uTime;
let _e786 = (*p_9)[1u];
let _e788 = (*p_9)[0u];
let _e791 = vec2<f32>(((_e780 * 1.5f) + (_e783 * 0.003f)), ((_e786 * 7f) + (_e788 * 1.2f)));
param_166 = _e791;
let _e792 = noise_f((&param_166));
param_167 = ((_e791 * 2.1f) + vec2<f32>(5f, 5f));
let _e796 = noise_f((&param_167));
param_168 = ((_e791 * 4.3f) + vec2<f32>(9f, 9f));
let _e801 = noise_f((&param_168));
let _e807 = (*p_9)[1u];
let _e811 = (_e778 + (((mix(_e630, _e624, vec3<f32>(0.5f, 0.5f, 0.5f)) * smoothstep(0.5f, 0.85f, (((0.55f * _e792) + (0.3f * _e796)) + (0.15f * _e801)))) * smoothstep(0f, 0.3f, _e807)) * 0.1f));
let _e812 = (_e549 > 0f);
phi_6198_ = _e811;
if _e812 {
let _e813 = (*p_9)[1u];
param_169 = (_e813 - _e571);
let _e815 = clUp_f((&param_169));
let _e816 = (_e815 + 0.06f);
let _e818 = (*p_9)[0u];
let _e821 = given.uTravel;
let _e831 = given.uOwn[0i];
let _e835 = ((vec2<f32>(((_e818 * (0.5f / _e816)) + (((_e821 * 0.02f) + (_e783 * 0.004f)) * 2f)), (0.65f / _e816)) * (1f + (0.5f * _e831))) * 3.6f);
param_170 = _e835;
let _e836 = clRows_f((&param_170));
rows = _e836;
param_171 = 1i;
let _e837 = clLv_f((&param_171));
param_172 = 2i;
let _e838 = clLv_f((&param_172));
k_2 = vec2<f32>(_e837, _e838);
let _e841 = rows[0u];
param_173 = ((_e835 * 0.35f) + vec2<f32>(8f, 8f));
let _e844 = noise_f((&param_173));
let _e851 = given.uLow;
let _e854 = smoothstep(0.28f, 0.8f, (((_e841 + (0.55f * (_e844 - 0.45f))) + (0.18f * _e537)) + (0.12f * _e851)));
let _e855 = (*p_9)[0u];
param_174 = vec2<f32>(clamp((0.5f + (_e855 * 0.56f)), 0f, 1f), clamp((0.95f - (_e815 * 1.1f)), 0f, 1f));
let _e863 = piece_f((&param_174));
let _e867 = given.uKind[1i];
let _e871 = k_2[0u];
let _e884 = rows[1u];
let _e892 = _e863.xyz;
phi_6198_ = mix(_e811, (((_e622 * 1.4f) + ((((mix(_e624, ((_e867 * _e867) * 1.5f), vec3((0.3f * _e871))) * (0.28f + (0.3f * _e537))) + ((_e624 * 0.9f) * exp((_e676 * -2.2f)))) * (0.55f + (0.45f * _e884))) * (1.2f - (0.5f * _e854)))) + (((_e892 * _e892) * 0.5f) + (_e892 * 0.1f))), vec3((((_e549 * _e854) * smoothstep(0.03f, 0.2f, _e815)) * 0.92f)));
}
let _e905 = phi_6198_;
let _e906 = (*p_9)[1u];
let _e908 = sun[1u];
let _e910 = (*p_9)[0u];
let _e912 = sun[0u];
let _e914 = atan2((_e906 - _e908), (_e910 - _e912));
param_175 = vec2<f32>((_e914 * 5f), (_e783 * 0.02f));
let _e918 = noise_f((&param_175));
param_176 = vec2<f32>(((_e914 * 13f) + 4f), (_e783 * 0.035f));
let _e923 = noise_f((&param_176));
let _e929 = mix(-0.2f, -0.5f, (0.5f + (0.5f * sin((_e783 * 0.05f)))));
let _e930 = (_e914 - _e929);
let _e947 = given.uTravel;
let _e950 = ((_e947 * 0.02f) + (_e783 * 0.004f));
let _e951 = mix(0.67f, 0.5f, _e537);
let _e953 = given.uLow;
let _e955 = (0.96f + (0.32f * _e953));
let _e956 = sun;
let _e957 = (*p_9);
let _e960 = normalize(((_e956 - _e957) + vec2<f32>(0.00001f, 0f)));
let _e961 = (_e555 > 0f);
phi_6229_ = _e960;
if _e961 {
phi_6229_ = mix(_e960, vec2<f32>(0f, -1f), vec2((_e555 * 0.9f)));
}
let _e966 = phi_6229_;
let _e968 = exp((_e676 * -3f));
phi_6196_ = _e905;
phi_6192_ = 0i;
loop {
let _e970 = phi_6196_;
let _e972 = phi_6192_;
local_35 = _e970;
if (_e972 < 5i) {
let _e974 = f32(_e972);
let _e979 = ((1f + (0.36f * _e974)) + ((0.06f * _e974) * _e974));
let _e980 = (7f / _e979);
let _e982 = ((_e974 * 7.3f) + 1f);
let _e983 = (*p_9)[0u];
let _e985 = ((_e950 / _e980) * 4f);
let _e987 = (*p_9)[1u];
let _e989 = (0.07857143f * _e979);
q_5 = (vec2<f32>((_e983 + _e985), ((_e987 - _e571) - _e989)) * _e980);
let _e993 = (_e568 < 0f);
phi_2250_ = _e993;
if _e993 {
phi_2250_ = ((_e972 == 2i) || (_e972 == 4i));
}
let _e998 = phi_2250_;
phi_6318_ = _e970;
if _e998 {
let _e1000 = select(0f, 1f, (_e972 == 2i));
let _e1001 = (*p_9)[0u];
let _e1011 = (*p_9)[1u];
param_177 = 2i;
let _e1017 = clLv_f((&param_177));
let _e1020 = given.uKind[2i];
param_178 = vec2<f32>((((_e1001 * (1f + (0.5f * _e1000))) + (0.3f * _e1000)) + ((_e950 * 0.15f) * (2f - _e1000))), (_e1011 - _e571));
param_179 = (4.3f + (9f * _e1000));
param_180 = mix(0.16f, 0.5f, _e1000);
param_181 = _e624;
param_182 = (_e622 + (((_e1020 * _e1017) * _e1020) * 0.08f));
param_183 = _e701;
param_184 = (0.1f + (0.2f * _e1000));
let _e1027 = clRange_f((&param_178), (&param_179), (&param_180), (&param_181), (&param_182), (&param_183), (&param_184));
m = _e1027;
let _e1030 = m[3u];
phi_6318_ = mix(_e970, _e1027.xyz, vec3((_e1030 * -(_e568))));
}
let _e1036 = phi_6318_;
let _e1039 = given.uOwn[0i];
if (_e1039 != 0f) {
let _e1041 = (_e1039 > 0f);
let _e1046 = (*p_9)[0u];
let _e1048 = (*p_9)[1u];
if _e1041 {
phi_6239_ = mix(_e989, (0.1f + (0.13f * _e974)), _e1039);
} else {
phi_6239_ = (0.057142857f * _e979);
}
let _e1055 = phi_6239_;
q_5 = (vec2<f32>((_e1046 + _e985), ((_e1048 - _e571) - _e1055)) * (_e980 * exp2((_e1039 * select(0.75f, 1.1f, _e1041)))));
}
let _e1059 = (_e561 > 0f);
if _e1059 {
let _e1061 = q_5[1u];
let _e1063 = q_5;
param_185 = ((_e1063 * vec2<f32>(1.2f, 2f)) + vec2(_e982));
let _e1067 = noise_f((&param_185));
let _e1071 = q_5[0u];
param_186 = vec2<f32>((_e1071 * 2f), _e982);
let _e1074 = noise_f((&param_186));
let _e1078 = q_5;
q_5 = (_e1078 + (vec2<f32>(((0.9f * _e1061) + (0.25f * _e1067)), (0.1f * _e1074)) * _e561));
}
let _e1082 = q_5[0u];
param_187 = _e1082;
param_188 = _e982;
param_189 = _e951;
param_190 = _e955;
let _e1083 = clTall_f((&param_187), (&param_188), (&param_189), (&param_190));
let _e1084 = (_e559 > 0f);
phi_6242_ = _e1083;
if _e1084 {
let _e1085 = q_5[0u];
param_191 = (_e1085 * 0.85f);
param_192 = _e982;
param_193 = (_e951 - 0.05f);
param_194 = 1f;
let _e1088 = clTall_f((&param_191), (&param_192), (&param_193), (&param_194));
phi_6242_ = mix(_e1083, ((0.62f * _e1088) * (0.95f + (0.1f * _e953))), _e559);
}
let _e1095 = phi_6242_;
let _e1097 = mix(vec2<f32>(1.45f, 1.45f), vec2<f32>(0.5f, 3.4f), vec2(_e561));
let _e1098 = clAll;
if (_e1098 > 0f) {
let _e1100 = q_5;
phi_6240_ = ((_e1100 * _e1097) + vec2(_e982));
} else {
let _e1104 = q_5;
phi_6240_ = ((_e1104 * 1.45f) + vec2(_e982));
}
let _e1109 = phi_6240_;
let _e1110 = ((_e783 * 0.006f) + _e982);
param_195 = _e1109;
param_196 = _e1110;
let _e1111 = clLumps_f((&param_195), (&param_196));
lumps_1 = _e1111;
if _e1084 {
let _e1113 = q_5[1u];
let _e1115 = q_5[0u];
param_197 = ((_e1115 * 0.7f) + _e982);
let _e1118 = clN1_f((&param_197));
let _e1123 = lumps_1;
lumps_1 = mix(_e1123, vec2((0.34f + ((0.12f * sin(((_e1113 * 34f) + (2f * _e1118)))) * _e1095))), vec2(_e559));
}
let _e1129 = q_5[0u];
param_198 = ((_e1129 * 2.3f) + _e982);
let _e1132 = clN1_f((&param_198));
let _e1133 = (0.05f * _e1132);
let _e1135 = lumps_1[0u];
phi_6244_ = _e1133;
if _e1084 {
phi_6244_ = mix(_e1133, ((0.5f * _e1095) - 0.06f), _e559);
}
let _e1140 = phi_6244_;
let _e1141 = q_5;
param_199 = _e1141;
param_200 = _e1140;
param_201 = _e1095;
param_202 = _e1135;
let _e1142 = clBank_f((&param_199), (&param_200), (&param_201), (&param_202));
let _e1143 = clEdge;
let _e1144 = clBase;
let _e1145 = q_5;
param_203 = _e1145;
param_204 = _e1140;
param_205 = _e1095;
let _e1147 = lumps_1[1u];
param_206 = _e1147;
let _e1148 = clBank_f((&param_203), (&param_204), (&param_205), (&param_206));
let _e1150 = q_5;
let _e1152 = (_e1150 + (_e966 * 0.13f));
q2_ = _e1152;
let _e1154 = q2_[0u];
param_207 = _e1154;
param_208 = _e982;
param_209 = _e951;
param_210 = _e955;
let _e1155 = clTall_f((&param_207), (&param_208), (&param_209), (&param_210));
let _e1156 = clAll;
if (_e1156 > 0f) {
phi_6255_ = ((_e1152 * _e1097) + vec2(_e982));
} else {
phi_6255_ = ((_e1152 * 1.45f) + vec2(_e982));
}
let _e1165 = phi_6255_;
param_211 = _e1165;
param_212 = _e1110;
let _e1166 = clBroad_f((&param_211), (&param_212));
phi_6260_ = _e1166;
phi_6259_ = _e1155;
if _e1084 {
let _e1167 = q2_[0u];
param_213 = (_e1167 * 0.85f);
param_214 = _e982;
param_215 = (_e951 - 0.05f);
param_216 = 1f;
let _e1170 = clTall_f((&param_213), (&param_214), (&param_215), (&param_216));
let _e1172 = mix(_e1155, (0.62f * _e1170), _e559);
let _e1175 = q2_[1u];
let _e1177 = q2_[0u];
param_217 = ((_e1177 * 0.7f) + _e982);
let _e1180 = clN1_f((&param_217));
phi_6260_ = mix(_e1166, (0.34f + ((0.12f * _e1172) * sin(((_e1175 * 34f) + (2f * _e1180))))), _e559);
phi_6259_ = _e1172;
}
let _e1188 = phi_6260_;
let _e1190 = phi_6259_;
param_218 = _e1152;
param_219 = _e1140;
param_220 = _e1190;
param_221 = _e1188;
let _e1191 = clBank_f((&param_218), (&param_219), (&param_220), (&param_221));
let _e1195 = (smoothstep(0f, 0.07f, _e1143) * smoothstep(0f, 0.1f, _e1144));
phi_6261_ = _e1195;
if _e1059 {
phi_6261_ = mix(_e1195, ((smoothstep(-0.25f, 0.9f, (_e1143 + (0.5f * (_e1135 - 0.4f)))) * smoothstep(-0.15f, 0.4f, _e1144)) * 0.9f), _e561);
}
let _e1205 = phi_6261_;
phi_6322_ = _e1205;
if _e812 {
phi_6322_ = (_e1205 * (1f - _e549));
}
let _e1209 = phi_6322_;
let _e1211 = q_5[1u];
let _e1213 = clamp((_e1211 * 1.8181818f), 0f, 1f);
param_222 = _e972;
let _e1229 = clLv_f((&param_222));
let _e1232 = given.uKind[_e972];
let _e1233 = (_e1232 * _e1232);
let _e1239 = clAll;
let _e1245 = (0.4f * _e537);
let _e1247 = (mix(_e624, ((((_e1233 * 1.6f) + (_e1232 * 0.6f)) + vec3<f32>(0.15f, 0.15f, 0.15f)) * 1.3f), vec3(((0.22f + (0.3f * _e1239)) * _e1229))) * (0.9f + _e1245));
let _e1263 = q_5[1u];
let _e1267 = ((((_e622 + ((_e1233 * _e1229) * 0.09f)) * (0.25f + (1.1f * _e1213))) + (((_e1247 * smoothstep(0.15f, 1.25f, (((0.22f + (((1f / (1f + (3.2f * max(_e1191, 0f)))) - (1f / (1f + (3.2f * max(_e1148, 0f))))) * 3.6f)) + clamp(((_e1095 - _e1190) * 2.6f), -0.35f, 0.35f)) + (0.3f * _e1213)))) * (0.4f + (0.6f * _e1213))) * (0.55f + (1.1f * _e1135)))) * (0.6f + (0.4f * smoothstep(-0.02f, 0.2f, _e1263))));
let _e1268 = max(_e1143, 0f);
phi_6304_ = _e1267;
if _e961 {
let _e1274 = given.uKind[4i];
let _e1283 = q_5[1u];
param_223 = (_e1283 + (0.2f * (_e1135 - 0.5f)));
let _e1287 = clUp_f((&param_223));
phi_6304_ = (mix(_e1267, (_e1267 * 0.2f), vec3(_e555)) + (((((mix((_e1274 * _e1274), _e1233, vec3<f32>(0.25f, 0.25f, 0.25f)) * _e555) * ((0.2f + (0.5f * _e537)) + (0.6f * _e1229))) * exp((_e1287 * -7.5f))) * (0.15f + ((1.7f * _e1135) * _e1135))) * 1.3f));
}
let _e1299 = phi_6304_;
phi_6305_ = _e1299;
if (_e555 < 1f) {
phi_6305_ = (_e1299 + ((((_e1247 * (1f - _e555)) * ((1.6f / ((1f + (5f * _e1268)) + ((9f * _e1268) * _e1268))) + (2f / (1f + ((300f * _e1268) * _e1268))))) * smoothstep(0f, 0.4f, ((_e1142 - _e1143) + 0.4f))) * _e968));
}
let _e1322 = phi_6305_;
let _e1331 = mix(_e1036, mix(_e701, _e1322, vec3((0.2f + (0.8f * exp((-1.4f / _e979)))))), vec3(_e1209));
phi_6329_ = _e1331;
if (_e972 == 1i) {
phi_6329_ = (_e1331 + (((((_e689 * (0.2f + _e1245)) * (_e918 * _e923)) * 0.7f) * _e968) * (1f - max(_e555, max(_e553, (0.8f * _e541))))));
}
let _e1345 = phi_6329_;
local_36 = _e1345;
continue;
} else {
break;
}
continuing {
let _e1655 = local_36;
phi_6196_ = _e1655;
phi_6192_ = (_e972 + 1i);
}
}
let _e1352 = (*p_9)[1u];
let _e1356 = local_35;
let _e1357 = (_e1356 + ((((_e624 * (((_e681 * (exp(-(pow((_e930 * 7f), 2f))) + (0.4f * exp(-(pow((_e930 * 2.5f), 2f)))))) * step(-1.6f, _e914)) * step(_e914, 1.6f))) * 0.5f) * exp((_e676 * -0.9f))) * step(_e571, _e1352)));
let _e1360 = given.uRes[1u];
let _e1361 = (1.2f / _e1360);
let _e1362 = (*p_9)[0u];
let _e1364 = (_e1362 + (_e950 * 0.3f));
let _e1365 = (*p_9)[0u];
let _e1366 = sun[0u];
let _e1368 = abs((_e1365 - _e1366));
let _e1371 = exp((_e1368 * -1.5f));
param_224 = vec2<f32>((_e1364 * 7f), 1f);
let _e1375 = noise_f((&param_224));
param_225 = vec2<f32>((_e1364 * 31f), 2f);
let _e1380 = noise_f((&param_225));
(*p_9) = _e634;
let _e1385 = (_e688 * 0.3f);
let _e1388 = (-1.2f / _e1360);
let _e1389 = (*p_9)[1u];
let _e1394 = (*p_9)[1u];
let _e1396 = max((_e571 - _e1394), 0.002f);
let _e1403 = vec2<f32>((((_e1364 * (0.05f / _e1396)) * 3f) + (_e950 * 2f)), (0.1f / _e1396));
g_2 = _e1403;
param_226 = (_e1403 * vec2<f32>(0.45f, 1f));
let _e1405 = noise_f((&param_226));
let _e1406 = smoothstep(0.42f, 0.75f, _e1405);
let _e1408 = g_2[0u];
let _e1411 = g_2[1u];
param_227 = vec2<f32>((_e1408 * 2f), (floor((_e1411 * 6f)) * 3.1f));
let _e1416 = noise_f((&param_227));
let _e1418 = (0.6f + (0.4f * _e1416));
let _e1428 = sun[0u];
let _e1431 = sun[1u];
let _e1441 = (*p_9)[0u];
let _e1449 = (*p_9)[1u];
let _e1450 = (_e571 - _e1449);
let _e1458 = (*p_9)[1u];
let _e1459 = (_e571 - _e1458);
let _e1465 = mix(((((_e622 * 0.22f) * _e1418) + (((((_e624 * vec3<f32>(0.5f, 0.42f, 0.2f)) * 0.12f) * _e1406) * _e1418) * (0.5f + _e537))) + ((((((_e624 * vec3<f32>(0.6f, 0.5f, 0.25f)) * 0.5f) * _e681) * exp(-(pow(((_e1441 - (_e1428 + ((cos(_e929) * ((_e570 + -0.44f) - _e1431)) / sin(min(_e929, -0.05f))))) * 3f), 2f)))) * _e1418) * exp((_e1450 * -5f)))), ((_e630 * 0.5f) + _e1385), vec3((exp((_e1459 * -40f)) * 0.7f)));
phi_6205_ = _e1465;
if _e961 {
let _e1468 = given.uKind[4i];
phi_6205_ = (_e1465 + (((((_e1468 * _e555) * _e1468) * (0.3f + _e537)) * exp((_e633 * -9f))) * (0.4f + (_e1418 * _e1406))));
}
let _e1482 = phi_6205_;
phi_6208_ = _e1482;
if _e635 {
phi_6208_ = mix(_e1482, (_e1357 * mix(vec3<f32>(0.82f, 0.86f, 0.88f), vec3<f32>(0.4f, 0.48f, 0.52f), vec3(clamp((_e633 * 5f), 0f, 1f)))), vec3(_e569));
}
let _e1491 = phi_6208_;
let _e1494 = given.uOwn[5i];
param_228 = -(_e1494);
let _e1496 = clUp_f((&param_228));
let _e1497 = (*p_9)[1u];
let _e1501 = mix(mix(_e1357, mix((_e622 * 0.7f), ((_e630 * 0.6f) + _e1385), vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(smoothstep(_e1388, _e1361, ((((_e570 + -0.396f) + (0.012f * _e1375)) + (0.006f * _e1380)) - _e1389)))), _e1491, vec3(smoothstep(_e1388, _e1361, (_e571 - _e1497))));
phi_6211_ = _e1501;
if (_e1496 > 0f) {
phi_6211_ = mix(_e1501, _e1357, vec3(_e1496));
}
let _e1506 = phi_6211_;
phi_6210_ = _e1506;
if (_e547 > 0f) {
phi_6212_ = _e1506;
phi_6209_ = 0i;
loop {
let _e1511 = phi_6212_;
let _e1513 = phi_6209_;
local_37 = _e1511;
if (_e1513 < 7i) {
let _e1515 = f32(_e1513);
let _e1516 = (_e1515 * 0.16666667f);
let _e1520 = given.uOwn[0i];
let _e1523 = exp2((mix(4.2f, 1.5f, _e1516) + (0.5f * _e1520)));
let _e1529 = (*p_9)[0u];
let _e1536 = (*p_9)[1u];
let _e1540 = vec2<f32>((((_e1529 * _e1523) + (_e950 * (3f + _e1515))) + (_e1515 * 5.3f)), (((_e1536 - (((_e571 + (0.31f * _e547)) - ((_e1515 * 0.05666667f) * _e1516)) - (0.012f * _e1515))) * _e1523) * 1.15f));
q_6 = _e1540;
let _e1542 = q_6[1u];
if (_e1542 > 1f) {
phi_6349_ = _e1511;
continue;
}
let _e1545 = vec2(_e1515);
let _e1547 = (_e783 * 0.006f);
param_229 = ((_e1540 * 1.1f) + _e1545);
param_230 = _e1547;
let _e1548 = clBroad_f((&param_229), (&param_230));
param_231 = (((_e1540 + (_e966 * 0.16f)) * 1.1f) + _e1545);
param_232 = _e1547;
let _e1553 = clBroad_f((&param_231), (&param_232));
let _e1556 = q_6[0u];
param_233 = ((_e1556 * 0.7f) + (_e1515 * 3f));
let _e1560 = clN1_f((&param_233));
let _e1565 = q_6[1u];
let _e1566 = (((0.6f * (_e1548 + _e1560)) - 0.3f) - _e1565);
if (_e1566 < 0f) {
phi_6349_ = _e1511;
continue;
}
let _e1568 = (*p_9)[0u];
param_234 = vec2<f32>(clamp((0.5f + (_e1568 * 0.56f)), 0f, 1f), clamp((0.1f + _e1516), 0f, 1f));
let _e1575 = piece_f((&param_234));
let _e1585 = (0.8f * _e1548);
let _e1587 = ((clamp((0.42f + ((_e1548 - _e1553) * 2.4f)), 0f, 1f) * (0.3f + (0.7f * exp((-1.1f * _e1566))))) * (0.5f + _e1585));
let _e1601 = _e1575.xyz;
let _e1615 = (1f - _e1516);
phi_6349_ = mix(_e1511, mix((((((_e622 * (1.5f - (_e1515 * 0.10000001f))) * (0.6f + _e1585)) + (((_e624 * (0.5f + (0.35f * _e537))) + ((_e624 * 0.9f) * _e1371)) * _e1587)) + ((((_e1601 * _e1601) * 0.6f) + (_e1601 * 0.15f)) * (0.2f + _e1587))) + ((((_e624 * 0.5f) * exp((_e1566 * -14f))) * _e1371) * _e1615)), ((_e701 * 0.8f) + (_e630 * 0.2f)), vec3(((0.75f * _e1615) * _e1615))), vec3((_e547 * smoothstep(0f, 0.09f, _e1566))));
continue;
} else {
break;
}
continuing {
let _e1630 = phi_6349_;
phi_6212_ = _e1630;
phi_6209_ = (_e1513 + 1i);
}
}
let _e1680 = local_37;
phi_6210_ = _e1680;
}
let _e1633 = phi_6210_;
phi_6223_ = _e1633;
if (_e1494 > 0f) {
param_235 = _e634;
let _e1638 = clFirs_f((&param_235));
phi_6223_ = mix(_e1633, ((_e622 * 0.12f) + (_e630 * 0.015f)), vec3((_e1638 * _e1494)));
}
let _e1643 = phi_6223_;
return _e1643;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var param_238: vec3<f32>;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var phi_6521_: vec3<f32>;
let _e427 = given.uOwn[0i];
let _e431 = given.uOwn[1i];
let _e436 = given.uOwn[2i];
let _e441 = given.uOwn[3i];
let _e446 = given.uOwn[4i];
let _e451 = given.uOwn[5i];
let _e456 = given.uOwn[6i];
let _e461 = given.uOwn[7i];
clAll = clamp((2f * (((((((abs(_e427) + abs(_e431)) + abs(_e436)) + abs(_e441)) + abs(_e446)) + abs(_e451)) + abs(_e456)) + abs(_e461))), 0f, 1f);
let _e467 = given.uVar;
if (_e467 < 0.5f) {
let _e469 = (*p_10);
param_236 = _e469;
let _e470 = clHeaps_f((&param_236));
phi_6521_ = _e470;
} else {
let _e471 = (*p_10);
param_237 = _e471;
let _e472 = clRain_f((&param_237));
phi_6521_ = _e472;
}
let _e474 = phi_6521_;
param_238 = _e474;
let _e475 = screenOf_f((&param_238));
if (_e456 == 0f) {
return _e475;
}
let _e478 = max(dot(_e475, vec3<f32>(0.3f, 0.55f, 0.15f)), 0.001f);
if (_e456 > 0f) {
let _e481 = (*p_10)[1u];
let _e483 = (*p_10);
param_239 = (_e483 * vec2<f32>(2f, 5f));
let _e485 = noise_f((&param_239));
let _e491 = (*p_10)[0u];
let _e493 = (*p_10)[1u];
let _e497 = (*p_10);
param_240 = ((_e497 * 4f) + vec2<f32>(9f, 9f));
let _e500 = noise_f((&param_240));
let _e505 = given.uRes[1u];
let _e506 = (93f / _e505);
let _e510 = min(clamp((0.98f - (_e478 * 1.12f)), 0f, 1f), 0.74f);
let _e511 = (_e510 * 0.52f);
let _e519 = ((_e510 - 0.55f) * 0.9f);
let _e529 = vec3(_e478);
let _e535 = (*p_10);
param_241 = (_e535 * 90f);
let _e537 = noise_f((&param_241));
return mix(_e475, mix((mix(vec3<f32>(0.93f, 0.9f, 0.83f), (vec3<f32>(0.93f, 0.9f, 0.83f) * (vec3<f32>(0.45f, 0.45f, 0.45f) + (((_e475 * 0.6f) / _e529) * 0.9f))), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.97f + (0.06f * _e537))), mix(vec3<f32>(0.09f, 0.09f, 0.11f), ((_e475 / _e529) * 0.16f), vec3<f32>(0.6f, 0.6f, 0.6f)), vec3((max((smoothstep((_e511 + _e506), (_e511 - _e506), abs((fract((((_e481 * 58f) + (1.6f * _e485)) + (3.5f * _e478))) - 0.5f))) * smoothstep(0.02f, 0.12f, _e510)), (smoothstep((_e519 + _e506), (_e519 - _e506), abs((fract(((((_e491 * 0.8f) + (_e493 * 0.6f)) * 62f) + (1.2f * _e500))) - 0.5f))) * smoothstep(0.5f, 0.6f, _e510))) * 0.92f))), vec3(_e456));
}
let _e552 = (_e478 * 5.5f);
let _e553 = floor(_e552);
let _e554 = fwidth(_e552);
let _e556 = fwidth(_e552);
let _e566 = (*p_10);
param_242 = (_e566 * 120f);
let _e568 = noise_f((&param_242));
return mix(_e475, (((_e475 / vec3(_e478)) * mix(((_e553 + smoothstep((0.5f - _e554), (0.5f + _e556), (_e552 - _e553))) * 0.18181819f), _e478, 0.12f)) * (0.97f + (0.06f * _e568))), vec3(-(_e456)));
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_243: f32;
var phi_6522_: f32;
let _e421 = given.uStand[0u];
param_243 = _e421;
let _e422 = rot_f((&param_243));
let _e423 = (*p_11);
(*p_11) = (_e422 * _e423);
let _e427 = given.uBend[0u];
if (_e427 > 1.5f) {
let _e429 = (6.2831855f / _e427);
let _e430 = (*p_11);
let _e431 = length(_e430);
if (_e431 > 0.00001f) {
let _e434 = (*p_11)[1u];
let _e436 = (*p_11)[0u];
phi_6522_ = atan2(_e434, _e436);
} else {
phi_6522_ = 0f;
}
let _e439 = phi_6522_;
let _e446 = abs(((_e439 - (floor((_e439 / _e429)) * _e429)) - (3.1415927f / _e427)));
(*p_11) = (vec2<f32>(cos(_e446), sin(_e446)) * _e431);
}
let _e453 = given.uBend[1u];
let _e455 = (*p_11);
let _e456 = (*p_11);
let _e461 = (*p_11);
(*p_11) = (_e461 * max(0.2f, (1f + ((0.55f * _e453) * dot(_e455, _e456)))));
let _e465 = given.uBend[2u];
let _e468 = (*p_11)[1u];
let _e471 = given.uTime;
let _e475 = (*p_11)[1u];
let _e483 = (*p_11)[0u];
let _e488 = (*p_11)[0u];
let _e497 = (*p_11);
(*p_11) = (_e497 + (vec2<f32>((sin(((_e468 * 9f) + (_e471 * 0.53f))) + (0.6f * sin(((_e475 * 21f) - (_e471 * 0.71f))))), (sin(((_e483 * 8f) - (_e471 * 0.47f))) + (0.6f * sin(((_e488 * 19f) + (_e471 * 0.67f)))))) * (0.02f * _e465)));
let _e499 = (*p_11);
let _e502 = given.uStand[3u];
let _e506 = given.uStand;
return ((_e499 / vec2(_e502)) + _e506.yz);
}
fn main_1() {
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: vec3<f32>;
var param_247: vec2<f32>;
var param_248: vec3<f32>;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec2<f32>;
var phi_6145_: vec2<f32>;
var phi_6146_: vec3<f32>;
let _e426 = gl_FragCoord_1[0u];
let _e429 = given.uRes[1u];
let _e431 = gl_FragCoord_1[1u];
let _e433 = gl_FragCoord_1;
let _e438 = vec4<f32>(_e426, (_e429 - _e431), _e433.z, _e433.w).xy;
let _e440 = given.uRes;
let _e444 = ((_e438 - (_e440 * 0.5f)) / vec2(_e429));
let _e446 = given.uSize;
let _e449 = (_e444 / vec2((0.5f + _e446)));
let _e451 = given.uWorld;
let _e452 = (_e451 > 0.5f);
phi_6145_ = _e449;
if _e452 {
param_244 = _e449;
let _e453 = worldStand_f((&param_244));
phi_6145_ = _e453;
}
let _e455 = phi_6145_;
param_245 = _e455;
let _e456 = render_f((&param_245));
let _e457 = max(_e456, vec3<f32>(0f, 0f, 0f));
phi_6146_ = _e457;
if _e452 {
param_246 = _e457;
param_247 = _e444;
let _e458 = worldColour_f((&param_246), (&param_247));
phi_6146_ = _e458;
}
let _e460 = phi_6146_;
param_248 = _e460;
let _e462 = given.uHue;
param_249 = _e462;
let _e463 = hueShift_f((&param_248), (&param_249));
param_250 = _e463;
let _e464 = grade_f((&param_250));
let _e466 = given.uTime;
param_251 = (_e438 + vec2((fract(_e466) * 91.7f)));
let _e471 = hash21_f((&param_251));
let _e476 = clamp((_e464 + vec3(((_e471 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e476.x, _e476.y, _e476.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
