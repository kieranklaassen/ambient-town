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
var<private> krSun: vec3<f32>;
var<private> krTR: f32;
var<private> krThin: f32;
var<private> krReach: f32;
var<private> krRight: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> krZ: f32;
var<private> krRow: f32;
var<private> krN: vec3<f32>;
var<private> krEdge: f32;
var<private> krPx: f32;
var<private> krIn: vec2<f32>;
var<private> krA: bool;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e416 = (*p);
(*p) = fract((_e416 * vec2<f32>(105.354f, 406.228f)));
let _e419 = (*p);
let _e420 = (*p);
let _e423 = (*p);
(*p) = (_e423 + vec2(dot(_e419, (_e420 + vec2<f32>(47.04f, 47.04f)))));
let _e427 = (*p)[0u];
let _e429 = (*p)[1u];
return fract((_e427 * _e429));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e416 = (*c);
let _e424 = (*c)[2u];
let _e428 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e416.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e428)) * _e424);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e418 = (*c_1);
let _e423 = (*c_1);
let _e429 = (*c_1)[2u];
let _e431 = (*c_1)[1u];
let _e434 = mix(vec4<f32>(_e418.z, _e418.y, -1f, 0.6666667f), vec4<f32>(_e423.y, _e423.z, 0f, -0.33333334f), vec4(step(_e429, _e431)));
q = _e434;
let _e437 = (*c_1)[0u];
let _e442 = (*c_1)[0u];
let _e447 = q[0u];
let _e448 = (*c_1)[0u];
r = mix(vec4<f32>(_e434.x, _e434.y, _e434.w, _e437), vec4<f32>(_e442, _e434.y, _e434.z, _e434.x), vec4(step(_e447, _e448)));
let _e453 = r[0u];
let _e455 = r[3u];
let _e457 = r[1u];
let _e459 = (_e453 - min(_e455, _e457));
let _e461 = r[2u];
let _e462 = r[3u];
let _e463 = r[1u];
let _e470 = r[0u];
let _e473 = r[0u];
return vec3<f32>(abs((_e461 + ((_e462 - _e463) / ((6f * _e459) + 0.000001f)))), (_e459 / (_e470 + 0.000001f)), _e473);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5698_: bool;
let _e420 = given.uCalm;
let _e421 = (_e420 <= 0f);
phi_5698_ = _e421;
if _e421 {
let _e423 = given.uPull;
phi_5698_ = (_e423 <= 0f);
}
let _e426 = phi_5698_;
if _e426 {
let _e427 = (*c_2);
return _e427;
}
let _e428 = (*c_2);
param = _e428;
let _e429 = gradeToHsv_f((&param));
h = _e429;
let _e431 = given.uArcMid;
let _e433 = given.uArcWide;
let _e435 = h[0u];
let _e443 = h[1u];
let _e446 = h[2u];
param_1 = vec3<f32>(fract((_e431 + (_e433 * sin((6.2831855f * (_e435 - 0.32f)))))), (_e443 * 0.9f), _e446);
let _e448 = gradeToRgb_f((&param_1));
let _e449 = (*c_2);
let _e451 = given.uPull;
(*c_2) = mix(_e449, _e448, vec3(_e451));
let _e454 = (*c_2);
let _e456 = (*c_2);
(*c_2) = mix(_e456, vec3(dot(_e454, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e420));
let _e460 = min(_e420, 0.5f);
let _e461 = (*c_2);
return ((_e461 * (1f - (0.2f * _e460))) + vec3((0.024f * _e460)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e417 = (*turn);
let _e418 = (_e417 * 6.2831855f);
let _e419 = cos(_e418);
let _e420 = (*c_3);
let _e422 = (*c_3);
let _e427 = (*c_3);
return (((_e420 * _e419) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e422) * sin(_e418))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e427)) * (1f - _e419)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e416 = (*c_4);
return dot(_e416, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6600_: f32;
var phi_6601_: vec3<f32>;
var phi_6602_: f32;
let _e420 = (*c_5);
let _e424 = given.uTouch[0u];
(*c_5) = (min(_e420, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e424)));
let _e428 = (*c_5);
let _e431 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e428, vec3((1f + (select(1.1f, 0.7f, (_e431 < 0f)) * _e431)))), vec3<f32>(0f, 0f, 0f));
let _e439 = (*c_5);
param_2 = _e439;
let _e440 = worldLight_f((&param_2));
let _e443 = given.uTouch[3u];
phi_6600_ = _e440;
if (_e443 > 0f) {
let _e445 = (*c_5);
(*c_5) = max((_e445 + vec3((_e443 * (1f - (2f * min(_e440, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e453 = (*c_5);
param_3 = _e453;
let _e454 = worldLight_f((&param_3));
phi_6600_ = _e454;
}
let _e456 = phi_6600_;
let _e458 = given.uToned;
if (_e458 > 0f) {
let _e460 = clamp(_e456, 0f, 1f);
if (_e460 < 0.5f) {
let _e464 = given.uTones[0i];
let _e467 = given.uTones[1i];
phi_6601_ = mix(_e464, _e467, vec3(smoothstep(0f, 0.5f, _e460)));
} else {
let _e473 = given.uTones[1i];
let _e476 = given.uTones[2i];
phi_6601_ = mix(_e473, _e476, vec3(smoothstep(0.5f, 1f, _e460)));
}
let _e481 = phi_6601_;
let _e482 = (*c_5);
(*c_5) = mix(_e482, _e481, vec3(_e458));
}
let _e485 = (*c_5);
param_4 = _e485;
let _e486 = worldLight_f((&param_4));
let _e488 = (*c_5);
let _e491 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e486), _e488, vec3((1f + (select(1.2f, 1f, (_e491 < 0f)) * _e491)))), vec3<f32>(0f, 0f, 0f));
let _e501 = given.uMist[3u];
if (_e501 > 0f) {
let _e504 = (*p_1)[1u];
let _e506 = clamp((0.5f + _e504), 0f, 1f);
let _e508 = given.uMistFrom;
if (_e508 < 0f) {
phi_6602_ = mix(1f, (1f - _e506), -(_e508));
} else {
phi_6602_ = mix(1f, _e506, _e508);
}
let _e515 = phi_6602_;
let _e516 = (*c_5);
let _e518 = given.uMist;
(*c_5) = mix(_e516, _e518.xyz, vec3(clamp((_e501 * mix(1f, (1.4f * _e515), abs(_e508))), 0f, 1f)));
}
let _e527 = (*c_5);
let _e529 = given.uEdge;
let _e530 = (*p_1);
return (_e527 * (1f - (_e529 * smoothstep(0.3f, 1.05f, length((_e530 * vec2<f32>(0.8f, 1.1f)))))));
}
fn krCrimp_f(s: ptr<function, f32>, d: ptr<function, f32>, A: ptr<function, f32>, k: ptr<function, f32>) -> vec2<f32> {
var phi_6514_: f32;
var phi_6513_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
let _e419 = (*s);
phi_6514_ = _e419;
phi_6513_ = 0i;
loop {
let _e421 = phi_6514_;
let _e423 = phi_6513_;
local = _e421;
local_1 = _e421;
local_2 = _e421;
if (_e423 < 3i) {
let _e425 = (*A);
let _e426 = (*k);
let _e429 = (_e425 * sin((_e426 * _e421)));
let _e430 = (*A);
let _e431 = (*k);
let _e433 = (*k);
let _e436 = ((_e430 * _e431) * cos((_e433 * _e421)));
let _e437 = (*s);
let _e439 = (*d);
let _e445 = (*d);
let _e447 = (*k);
let _e449 = (*k);
local_3 = (_e421 - clamp((((_e421 - _e437) + ((_e429 - _e439) * _e436)) / max(((1f + (_e436 * _e436)) - ((((_e429 - _e445) * _e447) * _e449) * _e429)), 0.5f)), -0.012f, 0.012f));
continue;
} else {
break;
}
continuing {
let _e482 = local_3;
phi_6514_ = _e482;
phi_6513_ = (_e423 + 1i);
}
}
let _e458 = (*A);
let _e459 = (*k);
let _e461 = local;
let _e464 = (_e458 * sin((_e459 * _e461)));
let _e465 = (*d);
let _e468 = (*s);
let _e470 = local_1;
let _e472 = (*d);
let _e478 = local_2;
return vec2<f32>(_e478, (sign((_e465 - _e464)) * length(vec2<f32>((_e468 - _e470), (_e472 - _e464)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_352_: bool;
var phi_359_: bool;
var phi_366_: bool;
let _e417 = (*uv)[0u];
let _e418 = (_e417 < 0f);
phi_352_ = _e418;
if !(_e418) {
let _e420 = (*uv)[0u];
phi_352_ = (_e420 > 1f);
}
let _e423 = phi_352_;
phi_359_ = _e423;
if !(_e423) {
let _e426 = (*uv)[1u];
phi_359_ = (_e426 < 0f);
}
let _e429 = phi_359_;
phi_366_ = _e429;
if !(_e429) {
let _e432 = (*uv)[1u];
phi_366_ = (_e432 > 1f);
}
let _e435 = phi_366_;
if _e435 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e436 = (*uv);
let _e437 = textureSample(uMapT, uMapS, _e436);
return _e437;
}
fn krLay_f(q_1: ptr<function, vec2<f32>>, h_1: ptr<function, f32>, xl: ptr<function, f32>, xr: ptr<function, f32>) -> vec3<f32> {
var e: vec2<f32>;
var e_1: vec2<f32>;
var phi_6515_: vec3<f32>;
let _e422 = (*q_1)[1u];
let _e423 = (*h_1);
let _e425 = floor((_e422 / _e423));
let _e426 = (*xr);
let _e427 = (*xl);
let _e428 = (_e426 - _e427);
let _e429 = (*h_1);
let _e430 = (_e429 * 0.5f);
let _e432 = (_e428 + (_e429 * 1.5707964f));
let _e440 = (*q_1)[0u];
let _e441 = (*xr);
if (_e440 > _e441) {
let _e443 = (*h_1);
let _e444 = (*q_1)[1u];
let _e445 = (*h_1);
let _e452 = (*q_1)[1u];
let _e453 = (*h_1);
let _e458 = (*q_1)[0u];
let _e459 = (*xr);
let _e461 = (*q_1)[1u];
let _e463 = vec2<f32>((_e458 - _e459), (_e461 - (_e443 * ((2f * floor((_e444 / (2f * _e445)))) + 1f))));
e = _e463;
let _e467 = e[1u];
let _e469 = e[0u];
let _e477 = e[0u];
let _e478 = e[1u];
return vec3<f32>(((((2f * floor((_e452 / (2f * _e453)))) * _e432) + _e428) + (_e430 * (atan2(_e467, (_e469 + 0.0001f)) + 1.5707964f))), (length(_e463) - _e430), atan2(_e477, -(_e478)));
}
let _e482 = (*q_1)[0u];
let _e483 = (*xl);
if (_e482 < _e483) {
let _e485 = (*q_1)[1u];
let _e486 = (*h_1);
let _e490 = floor(((_e485 / (2f * _e486)) + 0.5f));
let _e491 = (*h_1);
let _e494 = (*xl);
let _e495 = (*q_1)[0u];
let _e497 = (*q_1)[1u];
let _e499 = vec2<f32>((_e494 - _e495), (_e497 - ((_e491 * 2f) * _e490)));
e_1 = _e499;
let _e505 = e_1[1u];
let _e507 = e_1[0u];
let _e516 = e_1[0u];
let _e517 = e_1[1u];
return vec3<f32>((((((2f * _e490) - 1f) * _e432) + _e428) + (_e430 * (atan2(_e505, (_e507 + 0.0001f)) + 1.5707964f))), -((length(_e499) - _e430)), (3.1415927f - atan2(_e516, -(_e517))));
}
let _e522 = (*q_1)[1u];
let _e524 = (*h_1);
let _e526 = (_e522 - ((_e425 + 0.5f) * _e524));
if (select(0f, 1f, ((_e425 - (floor((_e425 / 2f)) * 2f)) < 0.5f)) > 0.5f) {
let _e529 = (*q_1)[0u];
let _e531 = (*xl);
phi_6515_ = vec3<f32>((((_e425 * _e432) + _e529) - _e531), -(_e526), 0f);
} else {
let _e536 = (*xr);
let _e538 = (*q_1)[0u];
phi_6515_ = vec3<f32>((((_e425 * _e432) + _e536) - _e538), _e526, 3.1415927f);
}
let _e542 = phi_6515_;
return _e542;
}
fn krWarp_f(p_2: ptr<function, vec2<f32>>, n: ptr<function, f32>) -> vec2<f32> {
var phi_6516_: vec2<f32>;
let _e418 = given.uTime;
let _e419 = (_e418 * 0.05f);
let _e420 = (*p_2);
let _e421 = (*n);
if (_e421 < 0.5f) {
let _e424 = (*p_2)[1u];
let _e430 = (*p_2)[0u];
let _e437 = (*p_2)[0u];
phi_6516_ = vec2<f32>((0.05f * sin(((_e424 * 7f) + _e419))), ((0.05f * sin((((_e430 * 4.3f) + (_e418 * 0.065f)) + 1f))) + (0.02f * sin(((_e437 * 9f) - _e419)))));
} else {
let _e445 = (*p_2)[1u];
let _e452 = (*p_2)[0u];
phi_6516_ = vec2<f32>((0.07f * sin((((_e445 * 5f) - _e419) + 2f))), (0.07f * sin((((_e452 * 3.1f) - _e419) + 3f))));
}
let _e460 = phi_6516_;
return (_e420 + _e460);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e416 = (*a);
let _e417 = cos(_e416);
let _e418 = (*a);
let _e419 = sin(_e418);
return mat2x2<f32>(vec2<f32>(_e417, -(_e419)), vec2<f32>(_e419, _e417));
}
fn krSkein_f(p_3: ptr<function, vec2<f32>>, n_1: ptr<function, f32>, soft: ptr<function, bool>) -> vec3<f32> {
var q_2: vec2<f32>;
var param_5: f32;
var param_6: vec2<f32>;
var param_7: f32;
var w: vec3<f32>;
var param_8: vec2<f32>;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var c_6: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var phi_3617_: bool;
let _e432 = (*n_1);
param_5 = select(-0.3f, 0.22f, (_e432 < 0.5f));
let _e435 = rot_f((&param_5));
let _e436 = (*p_3);
param_6 = _e436;
let _e437 = (*n_1);
param_7 = _e437;
let _e438 = krWarp_f((&param_6), (&param_7));
q_2 = (_e435 * _e438);
let _e440 = (*n_1);
let _e442 = select(0.27f, 0.19f, (_e440 < 0.5f));
let _e443 = (*n_1);
let _e445 = select(0.62f, 0.5f, (_e443 < 0.5f));
let _e449 = ((_e445 + 0.62f) + (_e442 * 1.5707964f));
let _e450 = (*n_1);
let _e453 = given.uTravel;
let _e454 = (_e453 * 0.0015f);
let _e455 = (2f * _e442);
let _e462 = q_2[1u];
q_2[1u] = (_e462 + ((_e450 * 0.07f) - (_e454 - (floor((_e454 / _e455)) * _e455))));
let _e464 = q_2;
param_8 = _e464;
param_9 = _e442;
param_10 = -0.62f;
param_11 = _e445;
let _e465 = krLay_f((&param_8), (&param_9), (&param_10), (&param_11));
w = _e465;
let _e469 = ((6.2831855f * floor((_e449 * 13.69863f))) / _e449);
let _e470 = (*n_1);
let _e472 = select(0.0095f, 0.0112f, (_e470 < 0.5f));
let _e473 = (*soft);
phi_3617_ = _e473;
if !(_e473) {
let _e476 = w[1u];
phi_3617_ = (abs(_e476) > 0.04f);
}
let _e480 = phi_3617_;
if _e480 {
let _e482 = w[1u];
let _e484 = w[0u];
return vec3<f32>(0f, ((_e482 - (_e472 * sin((_e469 * _e484)))) * 0.8f), 0f);
}
let _e492 = w[0u];
param_12 = _e492;
let _e494 = w[1u];
param_13 = _e494;
param_14 = _e472;
param_15 = _e469;
let _e495 = krCrimp_f((&param_12), (&param_13), (&param_14), (&param_15));
c_6 = _e495;
let _e497 = c_6[0u];
let _e498 = (2f * _e449);
c_6[0u] = (_e497 - (floor((_e497 / _e498)) * _e498));
let _e503 = c_6;
let _e505 = w[2u];
let _e507 = c_6[0u];
return vec3<f32>(_e503.x, _e503.y, (_e505 + atan(((_e472 * _e469) * cos((_e469 * _e507))))));
}
fn krS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e418 = (*x);
let _e419 = (*a_1);
let _e421 = (*b);
let _e422 = (*a_1);
(*x) = clamp(((_e418 - _e419) / (_e421 - _e422)), 0f, 1f);
let _e426 = (*x);
let _e427 = (*x);
let _e429 = (*x);
return ((_e426 * _e427) * (3f - (2f * _e429)));
}
fn krLit_f(wool: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, shade: ptr<function, f32>, sun: ptr<function, f32>) -> vec3<f32> {
var param_16: f32;
var param_17: f32;
var param_18: f32;
var phi_5884_: vec3<f32>;
let _e422 = (*n_2);
(*n_2) = normalize(_e422);
let _e424 = (*n_2);
let _e425 = krSun;
let _e429 = clamp(((dot(_e424, _e425) * 0.62f) + 0.42f), 0f, 1f);
let _e433 = given.uTone;
let _e436 = mix(_e429, ((_e429 * _e429) * 1.1f), (0.2f + (0.6f * _e433)));
let _e437 = (*wool);
let _e438 = (*wool);
let _e441 = (*wool);
let _e445 = (*sun);
let _e449 = mix(((_e437 * _e438) * vec3<f32>(0.5f, 0.37f, 0.31f)), (_e441 * (1.06f + (0.12f * _e436))), vec3(clamp((_e436 * _e445), 0f, 1f)));
let _e452 = given.uOwn[7i];
phi_5884_ = _e449;
if (_e452 > 0f) {
let _e455 = (*n_2)[2u];
let _e457 = (1f - clamp(_e455, 0f, 1f));
let _e458 = (*wool);
let _e459 = (*wool);
phi_5884_ = mix(_e449, (((_e458 * _e459) * ((0.2f + ((1.6f * _e457) * _e457)) + (0.2f * _e436))) + vec3(((0.12f * _e457) * _e457))), vec3(_e452));
}
let _e474 = phi_5884_;
let _e477 = given.uOwn[5i];
if (_e477 > 0f) {
let _e479 = (*n_2);
let _e480 = krSun;
let _e484 = clamp(dot(_e479, normalize((_e480 + vec3<f32>(0f, 0f, 1f)))), 0f, 1f);
let _e486 = (*n_2)[1u];
let _e489 = clamp(((_e486 * 0.6f) + 0.4f), 0f, 1f);
let _e490 = (_e484 * _e484);
let _e491 = (_e490 * _e490);
let _e492 = (_e491 * _e491);
let _e494 = (*wool);
let _e495 = (*wool);
let _e503 = (*wool);
let _e508 = (*n_2)[0u];
let _e510 = (*n_2)[1u];
param_16 = 0.55f;
param_17 = 0.9f;
param_18 = ((_e508 * 0.5f) - (_e510 * 0.6f));
let _e513 = krS_f((&param_16), (&param_17), (&param_18));
let _e518 = (*sun);
let _e524 = (*shade);
return (mix(_e474, ((((_e494 * _e495) * ((0.1f + ((0.55f * _e489) * _e489)) + (0.25f * _e436))) + ((vec3<f32>(0.4f, 0.4f, 0.4f) + (_e503 * 0.6f)) * (((_e492 * _e492) * 1.1f) + (0.25f * _e513)))) * (0.5f + (0.5f * _e518))), vec3(_e477)) * mix(0.25f, 1f, _e524));
}
let _e527 = (*shade);
return (_e474 * mix(vec3<f32>(0.4f, 0.29f, 0.24f), vec3<f32>(1f, 1f, 1f), vec3(_e527)));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e421 = (*p_4);
let _e422 = floor(_e421);
let _e423 = (*p_4);
let _e424 = fract(_e423);
f = ((_e424 * _e424) * (vec2<f32>(3f, 3f) - (_e424 * 2f)));
param_19 = _e422;
let _e429 = hash21_f((&param_19));
param_20 = (_e422 + vec2<f32>(1f, 0f));
let _e431 = hash21_f((&param_20));
let _e433 = f[0u];
param_21 = (_e422 + vec2<f32>(0f, 1f));
let _e436 = hash21_f((&param_21));
param_22 = (_e422 + vec2<f32>(1f, 1f));
let _e438 = hash21_f((&param_22));
let _e439 = f[0u];
let _e442 = f[1u];
return mix(mix(_e429, _e431, _e433), mix(_e436, _e438, _e439), _e442);
}
fn krPly_f(s_1: ptr<function, f32>, a_2: ptr<function, f32>, seed: ptr<function, f32>, U_1: ptr<function, vec2<f32>>) -> f32 {
var param_23: vec2<f32>;
let _e420 = (*s_1);
let _e422 = (*a_2);
let _e425 = (*seed);
let _e426 = (((_e420 * 60.60606f) + (0.55f * _e422)) + _e425);
let _e427 = (6.2831855f * _e426);
let _e429 = (*s_1);
let _e431 = (*a_2);
let _e434 = (*seed);
param_23 = vec2<f32>((_e426 * 11f), (((_e429 * 45f) - (_e431 * 2.2f)) + (_e434 * 90f)));
let _e438 = noise_f((&param_23));
let _e439 = (_e438 - 0.5f);
let _e440 = (*U_1);
let _e443 = (*a_2);
let _e445 = (*a_2);
let _e452 = krN;
let _e454 = (_e452.xy + (_e440 * (((sin(_e427) * 0.26f) * (1f - ((0.5f * _e443) * _e445))) + (_e439 * 0.5f))));
krN[0u] = _e454.x;
krN[1u] = _e454.y;
return ((0.5f + (0.5f * cos(_e427))) + (0.9f * _e439));
}
fn krBump_f(x_1: ptr<function, f32>) -> f32 {
let _e416 = (*x_1);
let _e418 = (*x_1);
return exp((-(_e416) * _e418));
}
fn krDyed_f(wool_1: ptr<function, vec3<f32>>, m: ptr<function, vec4<f32>>, keep: ptr<function, f32>) -> vec3<f32> {
var hue: vec3<f32>;
let _e419 = (*m);
let _e422 = (*m)[3u];
let _e425 = (_e419.xyz / vec3(max(_e422, 0.03f)));
hue = _e425;
let _e427 = hue[0u];
let _e429 = hue[1u];
let _e431 = hue[2u];
let _e438 = (*keep);
let _e440 = (mix(vec3<f32>(0.8f, 0.75f, 0.67f), (_e425 / vec3(max(max(_e427, max(_e429, _e431)), 0.05f))), vec3<f32>(0.7f, 0.7f, 0.7f)) * mix(0.62f, 0.9f, _e438));
hue = _e440;
let _e441 = (*wool_1);
let _e442 = (*wool_1);
let _e446 = (*m)[3u];
return mix(_e441, (_e440 * (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e442 * 0.45f))), vec3((clamp(((_e446 * 1.7f) - 0.04f), 0f, 1f) * 0.86f)));
}
fn krPiece_f(row: ptr<function, f32>, x_2: ptr<function, f32>) -> vec4<f32> {
var param_24: vec2<f32>;
let _e418 = (*row);
let _e421 = (*x_2);
param_24 = vec2<f32>(fract((_e418 * 0.1f)), clamp(((_e421 + 0.84f) * 0.5952381f), 0.02f, 0.98f));
let _e426 = piece_f((&param_24));
return _e426;
}
fn krYarn_f(q_3: ptr<function, vec2<f32>>, A_1: ptr<function, vec2<f32>>, U_2: ptr<function, vec2<f32>>, len: ptr<function, f32>, r_1: ptr<function, f32>, lift: ptr<function, f32>, arch: ptr<function, f32>, side: ptr<function, f32>, row_1: ptr<function, f32>) {
var d_1: vec2<f32>;
let _e425 = (*q_3);
let _e426 = (*A_1);
let _e427 = (_e425 - _e426);
d_1 = _e427;
let _e428 = (*U_2);
let _e430 = (*len);
let _e433 = (((dot(_e427, _e428) / _e430) * 2f) - 1f);
let _e436 = (*r_1);
if ((abs(_e433) >= 1f) || (_e436 < 0.0008f)) {
return;
}
let _e440 = (*U_2)[1u];
let _e442 = d_1[0u];
let _e445 = (*U_2)[0u];
let _e447 = d_1[1u];
let _e450 = (_e433 * _e433);
let _e452 = (1f - _e450);
let _e455 = (*r_1);
let _e459 = (_e455 * sqrt((1f - (_e450 * _e450))));
let _e460 = ((((_e440 * _e442) - (_e445 * _e447)) - ((0.008f * _e433) * _e452)) / _e459);
let _e461 = abs(_e460);
if (_e461 >= 1f) {
return;
}
let _e465 = sqrt((1f - (_e460 * _e460)));
let _e466 = (*lift);
let _e467 = (*arch);
let _e471 = ((_e466 + (_e467 * _e452)) + (_e459 * _e465));
let _e472 = krZ;
if (_e471 <= _e472) {
return;
}
krZ = _e471;
let _e474 = (*row_1);
krRow = _e474;
let _e475 = (*U_2)[1u];
let _e476 = (*U_2)[0u];
let _e480 = (*U_2);
let _e481 = (*arch);
let _e483 = (*len);
let _e491 = (*side);
let _e493 = (((vec2<f32>(_e475, -(_e476)) * _e460) + (_e480 * ((((3f * _e481) / _e483) * _e433) + ((0.25f * _e433) * _e450)))) * vec2<f32>(_e491, 1f));
krN = vec3<f32>(_e493.x, _e493.y, (_e465 + 0.05f));
let _e500 = krPx;
krEdge = (((1f - _e461) * _e459) / _e500);
let _e502 = (*len);
let _e505 = (*side);
krIn = vec2<f32>(((_e433 * _e502) * 0.5f), (_e460 * _e505));
return;
}
fn krHash_f(n_3: ptr<function, vec2<f32>>) -> f32 {
var q_4: vec3<f32>;
let _e417 = (*n_3);
let _e420 = fract((_e417.xyx * 0.1031f));
q_4 = (_e420 + vec3(dot(_e420, (_e420.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
let _e427 = q_4[0u];
let _e429 = q_4[1u];
let _e432 = q_4[2u];
return fract(((_e427 + _e429) * _e432));
}
fn krShadeStrand_f(w_1: ptr<function, vec3<f32>>, r_2: ptr<function, f32>, wool_2: ptr<function, vec3<f32>>, cov: ptr<function, f32>) -> vec3<f32> {
var T: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: f32;
var param_35: f32;
var phi_3730_: bool;
var phi_6518_: f32;
let _e432 = (*w_1)[1u];
let _e433 = (*r_2);
let _e435 = clamp((_e432 / _e433), -1f, 1f);
let _e436 = (*r_2);
let _e437 = (*w_1)[1u];
let _e440 = krPx;
(*cov) = clamp((((_e436 - abs(_e437)) / _e440) + 0.5f), 0f, 1f);
let _e445 = (*w_1)[2u];
let _e447 = (*w_1)[2u];
let _e449 = vec2<f32>(cos(_e445), sin(_e447));
T = _e449;
let _e451 = T[1u];
let _e454 = T[0u];
let _e456 = -(_e435);
let _e457 = (vec2<f32>(-(_e451), _e454) * _e456);
let _e461 = (sqrt((1f - (_e435 * _e435))) + 0.08f);
krN = vec3<f32>(_e457.x, _e457.y, _e461);
let _e466 = (*w_1)[0u];
param_25 = _e466;
param_26 = _e435;
param_27 = 0f;
param_28 = _e449;
let _e467 = krPly_f((&param_25), (&param_26), (&param_27), (&param_28));
let _e470 = given.uOwn[3i];
let _e471 = (_e470 > 0f);
phi_3730_ = _e471;
if !(_e471) {
let _e475 = given.uOwn[5i];
phi_3730_ = (_e475 != 0f);
}
let _e478 = phi_3730_;
phi_6518_ = _e467;
if _e478 {
let _e483 = given.uOwn[5i];
let _e485 = max((0.8f * max(_e470, 0f)), abs(_e483));
let _e486 = krN;
let _e487 = T[1u];
let _e489 = T[0u];
let _e491 = (vec2<f32>(-(_e487), _e489) * _e456);
krN = mix(_e486, vec3<f32>(_e491.x, _e491.y, _e461), vec3(_e485));
phi_6518_ = mix(_e467, 0.7f, _e485);
}
let _e499 = phi_6518_;
param_29 = 1f;
param_30 = 0.55f;
param_31 = abs(_e435);
let _e503 = krS_f((&param_29), (&param_30), (&param_31));
let _e507 = (*wool_2);
param_32 = _e507;
let _e508 = krN;
param_33 = _e508;
param_34 = ((0.7f + (0.3f * _e499)) * (0.6f + (0.4f * _e503)));
param_35 = 1f;
let _e509 = krLit_f((&param_32), (&param_33), (&param_34), (&param_35));
return _e509;
}
fn krCream_f(h_2: ptr<function, f32>) -> vec3<f32> {
let _e416 = (*h_2);
return mix(vec3<f32>(0.93f, 0.87f, 0.755f), vec3<f32>(0.965f, 0.915f, 0.83f), vec3(_e416));
}
fn krWool_f(h_3: ptr<function, f32>, row_2: ptr<function, f32>, c_7: ptr<function, f32>) -> vec3<f32> {
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var phi_5871_: vec3<f32>;
var phi_5872_: vec3<f32>;
var phi_5873_: vec3<f32>;
var phi_5874_: vec3<f32>;
var phi_5875_: vec3<f32>;
var phi_5882_: vec3<f32>;
var phi_5883_: vec3<f32>;
let _e422 = (*h_3);
param_36 = _e422;
let _e423 = krCream_f((&param_36));
let _e426 = given.uOwn[6i];
phi_5883_ = _e423;
if (_e426 != 0f) {
let _e428 = (*row_2);
let _e432 = (_e428 - (floor((_e428 / 10f)) * 10f));
if (_e426 > 0f) {
let _e434 = (*c_7);
let _e446 = floor((((abs(((_e434 - (floor((_e434 / 10f)) * 10f)) - 5f)) + abs((_e432 - 5f))) * 0.5f) + 0.1f));
if (_e446 < 0.5f) {
let _e450 = given.uKind[4i];
phi_5875_ = _e450;
} else {
if (_e446 < 1.5f) {
let _e454 = given.uKind[3i];
phi_5874_ = _e454;
} else {
if (_e446 < 2.5f) {
let _e458 = given.uKind[0i];
phi_5873_ = _e458;
} else {
if (_e446 < 3.5f) {
let _e462 = given.uKind[1i];
phi_5872_ = _e462;
} else {
if (_e446 < 4.5f) {
let _e466 = given.uKind[0i];
phi_5871_ = _e466;
} else {
let _e469 = given.uKind[2i];
phi_5871_ = _e469;
}
let _e471 = phi_5871_;
phi_5872_ = _e471;
}
let _e473 = phi_5872_;
phi_5873_ = _e473;
}
let _e475 = phi_5873_;
phi_5874_ = _e475;
}
let _e477 = phi_5874_;
phi_5875_ = _e477;
}
let _e479 = phi_5875_;
phi_5882_ = _e479;
} else {
let _e482 = given.uKind[2i];
let _e485 = given.uKind[3i];
let _e488 = (*c_7);
param_37 = 0.15f;
param_38 = 0.85f;
param_39 = (0.5f + (0.5f * sin(((_e432 * 0.62831855f) + (_e488 * 0.55f)))));
let _e494 = krS_f((&param_37), (&param_38), (&param_39));
phi_5882_ = mix(_e482, _e485, vec3(_e494));
}
let _e498 = phi_5882_;
let _e499 = (*h_3);
phi_5883_ = mix(_e423, ((_e498 * (0.85f + (0.25f * _e499))) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((0.92f * abs(_e426))));
}
let _e509 = phi_5883_;
return _e509;
}
fn krGround_f(was: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
let _e425 = (*was);
let _e426 = dot(_e425, vec3<f32>(0.36f, 0.36f, 0.36f));
let _e429 = given.uOwn[4i];
if (_e429 > 0f) {
let _e431 = (*was);
let _e434 = given.uKind[0i];
param_40 = -0.7f;
param_41 = 0.6f;
let _e437 = (*p_5)[1u];
param_42 = _e437;
let _e438 = krS_f((&param_40), (&param_41), (&param_42));
(*was) = mix(_e431, ((vec3<f32>(0.02f, 0.022f, 0.03f) + ((_e434 * 0.13f) * _e438)) * (0.3f + _e426)), vec3(_e429));
}
if (_e429 < 0f) {
let _e446 = (*was);
let _e449 = given.uKind[0i];
let _e452 = given.uKind[1i];
let _e454 = (*p_5)[1u];
let _e455 = (*p_5);
param_43 = ((_e455 * vec2<f32>(1.6f, 3.2f)) + vec2<f32>(5f, 5f));
let _e458 = noise_f((&param_43));
let _e459 = (*p_5);
param_44 = (_e459 * vec2<f32>(4f, 9f));
let _e461 = noise_f((&param_44));
param_45 = -0.25f;
param_46 = 0.55f;
param_47 = (_e454 + (0.35f * ((_e458 + (0.5f * _e461)) - 0.75f)));
let _e467 = krS_f((&param_45), (&param_46), (&param_47));
(*was) = mix(_e446, (mix(_e449, _e452, vec3(_e467)) * (0.5f + (0.62f * _e426))), vec3(-(_e429)));
}
let _e478 = given.uOwn[7i];
if (_e478 > 0f) {
let _e480 = (*p_5);
let _e482 = (*p_5);
let _e484 = dot((_e480 - vec2<f32>(0.1f, 0.1f)), (_e482 - vec2<f32>(0.1f, 0.1f)));
let _e492 = (*was);
(*was) = (_e492 * (1f + (_e478 * ((0.45f * exp((_e484 * -2.2f))) - 0.1f))));
}
if (_e478 < 0f) {
let _e495 = (*p_5);
let _e497 = (*p_5);
let _e499 = dot((_e495 - vec2<f32>(-0.5f, -0.1f)), (_e497 - vec2<f32>(-0.5f, -0.1f)));
let _e507 = (*was);
(*was) = (_e507 * mix(1f, (0.12f + (1.1f * exp((_e499 * -3f)))), -(_e478)));
}
let _e509 = (*was);
return _e509;
}
fn krWindow_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
let _e426 = (*p_6)[0u];
let _e429 = (*p_6)[1u];
let _e433 = given.uTime;
let _e437 = (((_e426 * 0.9f) + (_e429 * 0.55f)) + (0.05f * sin((_e433 * 0.021f))));
let _e439 = given.uSpace;
let _e440 = (0.04f * _e439);
param_48 = -0.95f;
param_49 = -0.8f;
param_50 = _e437;
let _e442 = krS_f((&param_48), (&param_49), (&param_50));
param_51 = (0.13000001f - _e440);
param_52 = (_e440 + 0.23f);
param_53 = _e437;
let _e445 = krS_f((&param_51), (&param_52), (&param_53));
param_54 = 0.03f;
param_55 = 0f;
param_56 = (abs((_e437 + 0.22f)) - 0.012f);
let _e452 = krS_f((&param_54), (&param_55), (&param_56));
return ((_e442 * (1f - (_e445 * 0.75f))) * (1f - (0.5f * _e452)));
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e416 = (*x_3);
let _e418 = (clamp(_e416, 0f, 1f) * 15f);
let _e420 = i32(floor(_e418));
let _e423 = given.uBands[_e420];
let _e428 = given.uBands[min((_e420 + 1i), 15i)];
return mix(_e423, _e428, fract(_e418));
}
fn krEdgeY_f(x_4: ptr<function, f32>) -> f32 {
let _e416 = (*x_4);
let _e419 = given.uLoop;
let _e423 = ((_e416 - 0.16f) - (0.05f * sin((6.2831855f * _e419))));
let _e425 = (*x_4);
let _e428 = (*x_4);
return (((0.085f - (0.05f * _e425)) + (0.012f * sin(((_e428 * 7f) + 1f)))) - (0.15f * exp(((_e423 * -4.166667f) * (_e423 * 4.166667f)))));
}
fn krNeedleY_f(x_5: ptr<function, f32>) -> f32 {
let _e416 = (*x_5);
return (0.192f + (0.035f * _e416));
}
fn krCloth_f(p_7: ptr<function, vec2<f32>>) -> vec4<f32> {
var p0_: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var g: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var T_1: vec2<f32>;
var q_5: vec2<f32>;
var mp: vec4<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: vec4<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: vec2<f32>;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: f32;
var param_192: vec3<f32>;
var param_193: vec2<f32>;
var phi_6311_: f32;
var phi_6104_: f32;
var phi_5885_: f32;
var phi_5886_: f32;
var phi_5887_: f32;
var phi_6252_: f32;
var phi_5888_: f32;
var phi_5889_: f32;
var phi_5890_: f32;
var phi_5921_: f32;
var phi_5893_: f32;
var phi_5920_: f32;
var phi_5892_: f32;
var phi_1623_: bool;
var phi_1634_: bool;
var phi_5895_: bool;
var phi_5973_: f32;
var phi_5957_: f32;
var phi_5944_: f32;
var phi_5907_: f32;
var phi_5968_: f32;
var phi_5956_: f32;
var phi_5939_: f32;
var phi_5908_: f32;
var phi_5902_: f32;
var phi_5924_: f32;
var phi_6199_: f32;
var phi_5987_: f32;
var phi_5934_: i32;
var phi_6324_: f32;
var phi_1949_: bool;
var phi_6330_: f32;
var phi_6328_: f32;
var phi_6331_: f32;
var phi_6470_: f32;
var phi_6431_: f32;
var phi_6464_: f32;
var phi_6425_: f32;
var phi_6350_: f32;
var phi_6337_: f32;
var phi_2081_: bool;
var phi_2129_: bool;
var phi_5935_: f32;
var phi_5949_: f32;
var phi_5962_: f32;
var phi_6074_: f32;
var phi_5981_: f32;
var phi_5979_: f32;
var phi_6134_: f32;
var phi_5989_: f32;
var local_4: f32;
var phi_2318_: bool;
var phi_6040_: bool;
var local_5: f32;
var phi_6003_: f32;
var phi_6004_: f32;
var phi_6006_: f32;
var phi_6007_: vec3<f32>;
var phi_6033_: vec3<f32>;
var phi_6046_: vec3<f32>;
var phi_6043_: vec2<f32>;
var phi_6049_: f32;
var phi_6169_: vec3<f32>;
var phi_6050_: f32;
var phi_6151_: f32;
var phi_6161_: f32;
var phi_6159_: f32;
var phi_6172_: vec3<f32>;
var phi_6174_: f32;
var local_6: f32;
var phi_6204_: f32;
var phi_6213_: f32;
var phi_6212_: f32;
var phi_3143_: bool;
var phi_3150_: bool;
var phi_6270_: f32;
var phi_6268_: vec3<f32>;
var local_7: f32;
var local_8: f32;
var local_9: f32;
let _e559 = given.uTravel;
let _e561 = krPx;
let _e562 = (*p_7);
p0_ = _e562;
let _e565 = given.uOwn[0i];
let _e566 = (_e565 > 0f);
phi_6311_ = 1f;
phi_6104_ = 0f;
if _e566 {
let _e568 = (*p_7)[0u];
let _e569 = krTR;
let _e570 = (_e568 / _e569);
if (abs(_e570) >= 0.999f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e575 = sqrt((1f - (_e570 * _e570)));
let _e576 = krTR;
let _e577 = (*p_7)[0u];
let _e580 = krPx;
let _e584 = krTR;
let _e588 = (*p_7)[1u];
(*p_7) = vec2<f32>((_e584 * asin(_e570)), (_e588 + ((0.09f * _e565) * (1f - _e575))));
let _e595 = krPx;
krPx = (_e595 / max(_e575, 0.25f));
phi_6311_ = clamp((((_e576 - abs(_e577)) / _e580) - 0.5f), 0f, 1f);
phi_6104_ = _e570;
}
let _e598 = phi_6311_;
let _e600 = phi_6104_;
let _e601 = (_e565 < 0f);
phi_6252_ = 0f;
if _e601 {
let _e602 = -(_e565);
let _e603 = krA;
if _e603 {
let _e605 = (*p_7)[0u];
param_57 = _e605;
let _e606 = krNeedleY_f((&param_57));
phi_5885_ = _e606;
} else {
phi_5885_ = 0.1f;
}
let _e608 = phi_5885_;
let _e610 = (*p_7)[1u];
let _e614 = (*p_7)[0u];
let _e618 = (*p_7)[0u];
let _e620 = (*p_7)[1u];
let _e627 = (*p_7)[1u];
param_58 = 0f;
param_59 = 0.25f;
param_60 = (_e608 - _e627);
let _e629 = krS_f((&param_58), (&param_59), (&param_60));
let _e631 = ((_e608 - _e610) + (((_e565 * -0.03f) * (sin(((_e614 * 5f) + 1f)) + (0.6f * sin(((_e618 * 11f) + (_e620 * 9f)))))) * _e629));
let _e634 = max((0.32f + (1.15f * _e631)), 0.32f);
let _e636 = mix(1f, (1f / _e634), _e602);
if (_e631 > 0f) {
phi_5886_ = (log((_e634 * 3.125f)) * 0.86956525f);
} else {
phi_5886_ = (_e631 * 3.1f);
}
let _e643 = phi_5886_;
let _e645 = (*p_7)[0u];
(*p_7)[0u] = (_e645 * _e636);
let _e647 = krA;
if _e647 {
let _e648 = (*p_7)[0u];
param_61 = _e648;
let _e649 = krNeedleY_f((&param_61));
phi_5887_ = _e649;
} else {
phi_5887_ = 0.1f;
}
let _e651 = phi_5887_;
(*p_7)[1u] = (_e651 - mix(_e631, _e643, _e602));
let _e653 = krPx;
krPx = (_e653 * _e636);
let _e655 = max(_e631, 0f);
phi_6252_ = (_e602 * exp((_e655 * -5.5f)));
}
let _e661 = phi_6252_;
let _e662 = (*p_7);
g = _e662;
let _e664 = (*p_7)[1u];
let _e669 = (*p_7)[1u];
let _e674 = (*p_7)[0u];
let _e681 = g[0u];
g[0u] = (_e681 + ((0.006f * sin(((_e664 * 6f) + (_e559 * 0.22f)))) + (0.004f * sin((((_e669 * 13f) - (_e559 * 0.154f)) + (_e674 * 4f))))));
let _e683 = krA;
if _e683 {
let _e684 = (*p_7)[0u];
param_62 = _e684;
let _e685 = krNeedleY_f((&param_62));
phi_5888_ = _e685;
} else {
let _e686 = (*p_7)[0u];
param_63 = _e686;
let _e687 = krEdgeY_f((&param_63));
phi_5888_ = _e687;
}
let _e689 = phi_5888_;
let _e690 = krA;
if _e690 {
phi_5889_ = _e689;
} else {
let _e691 = (*p_7)[0u];
phi_5889_ = (0.085f - (0.02f * _e691));
}
let _e695 = phi_5889_;
let _e697 = g[1u];
let _e700 = max(((_e695 - _e697) * 19.607843f), -6f);
let _e701 = max(_e700, 0f);
let _e706 = (*p_7)[0u];
param_64 = ((_e706 + 0.85f) * 0.58823526f);
let _e709 = band_f((&param_64));
let _e712 = given.uEnergy;
let _e716 = given.uPad;
let _e718 = (*p_7)[0u];
let _e721 = given.uTime;
let _e727 = (*p_7)[0u];
let _e735 = (_e700 + ((1f - exp((_e701 * -0.35f))) * ((((0.32f * _e709) * (0.5f + _e712)) + ((_e716 * 0.4f) * sin(((_e718 * 8f) + (_e721 * 0.17f))))) + (0.22f * sin(((_e727 * 5.3f) + (_e559 * 0.176f)))))));
let _e737 = given.uLoop;
let _e738 = (_e737 * 10f);
let _e739 = krA;
if _e739 {
phi_5890_ = (_e738 - _e735);
} else {
phi_5890_ = -((_e738 + _e735));
}
let _e744 = phi_5890_;
let _e745 = g[0u];
let _e746 = (_e745 * 12.5f);
let _e747 = g[0u];
let _e749 = ((_e747 + 0.32f) * 12.5f);
let _e752 = given.uOwn[2i];
phi_5920_ = 0f;
phi_5892_ = _e749;
if (_e752 > 0f) {
let _e756 = floor(((_e749 + 3.5f) * 0.14285715f));
phi_5921_ = 0f;
phi_5893_ = _e749;
if (abs(_e756) < ((12f * _e752) + 0.5f)) {
phi_5921_ = _e756;
phi_5893_ = (_e749 - (7f * _e756));
}
let _e764 = phi_5921_;
let _e766 = phi_5893_;
phi_5920_ = _e764;
phi_5892_ = _e766;
}
let _e768 = phi_5920_;
let _e770 = phi_5892_;
let _e771 = krA;
phi_1623_ = _e771;
if !(_e771) {
phi_1623_ = (_e752 > 0.05f);
}
let _e775 = phi_1623_;
phi_1634_ = _e775;
if _e775 {
phi_1634_ = (abs(_e770) < (3f + (6f * min(_e752, 0f))));
}
let _e782 = phi_1634_;
phi_5968_ = 0f;
phi_5956_ = 1f;
phi_5939_ = 0f;
phi_5908_ = 0f;
phi_5902_ = _e746;
if _e782 {
let _e783 = (_e744 * 0.2f);
param_65 = 0.12f;
param_66 = 0.88f;
param_67 = fract(_e783);
let _e786 = krS_f((&param_65), (&param_66), (&param_67));
let _e788 = (3.1415927f * (floor(_e783) + _e786));
let _e790 = (cos(_e788) * 0.96f);
let _e791 = sin(_e788);
let _e793 = given.uPhrase;
let _e796 = (_e770 / (1f - (0.06f * _e793)));
let _e797 = (_e796 - _e790);
let _e798 = (_e796 + _e790);
let _e799 = (_e791 > 0f);
if _e799 {
phi_5895_ = (abs(_e797) < 1.02f);
} else {
phi_5895_ = (abs(_e798) >= 1.02f);
}
let _e805 = phi_5895_;
let _e806 = select(_e798, _e797, _e805);
let _e811 = abs(_e806);
if (_e811 < 1.04f) {
let _e814 = abs(_e791);
param_68 = 0.95f;
param_69 = 1.5f;
param_70 = abs(select(_e797, _e798, _e805));
let _e815 = krS_f((&param_68), (&param_69), (&param_70));
param_71 = 1.04f;
param_72 = 0.75f;
param_73 = _e811;
let _e818 = krS_f((&param_71), (&param_72), (&param_73));
phi_5973_ = _e806;
phi_5957_ = (mix(1f, mix(_e815, 1f, select(0f, 1f, (_e805 == _e799))), _e814) * mix(1f, (0.55f + (0.45f * _e818)), (0.5f + (0.5f * _e814))));
phi_5944_ = 0f;
phi_5907_ = (_e806 + 40f);
} else {
phi_5973_ = 0f;
phi_5957_ = 1f;
phi_5944_ = 1f;
phi_5907_ = _e770;
}
let _e826 = phi_5973_;
let _e828 = phi_5957_;
let _e830 = phi_5944_;
let _e832 = phi_5907_;
phi_5968_ = _e826;
phi_5956_ = _e828;
phi_5939_ = _e830;
phi_5908_ = 1f;
phi_5902_ = _e832;
}
let _e834 = phi_5968_;
let _e836 = phi_5956_;
let _e838 = phi_5939_;
let _e840 = phi_5908_;
let _e842 = phi_5902_;
let _e843 = floor(_e842);
let _e845 = ((_e842 - _e843) - 0.5f);
let _e846 = (_e845 * 0.08f);
let _e848 = select(1f, -1f, (_e846 < 0f));
let _e850 = floor(_e744);
let _e851 = (_e840 > 0f);
if _e851 {
phi_5924_ = ((floor(_e770) + 31f) + (7f * _e768));
} else {
phi_5924_ = _e843;
}
let _e857 = phi_5924_;
krZ = -1f;
krEdge = 0f;
krRow = _e850;
krN = vec3<f32>(0f, 0f, 1f);
krIn = vec2<f32>(0f, 0f);
let _e859 = given.uDrone;
let _e862 = krThin;
let _e865 = given.uHits;
let _e869 = (*p_7)[0u];
let _e871 = krReach;
param_74 = ((_e869 - (0.5f - (1.3f * (1f - _e865)))) / (0.15f + (0.025f * _e871)));
let _e875 = krBump_f((&param_74));
let _e877 = krReach;
param_75 = (5.5f + _e877);
param_76 = 1f;
param_77 = abs((_e735 - 0.5f));
let _e881 = krS_f((&param_75), (&param_76), (&param_77));
let _e882 = ((_e865 * _e875) * _e881);
let _e886 = krA;
let _e888 = (_e843 == select(-5f, 3f, _e886));
let _e890 = given.uCue;
let _e894 = (((4f * _e890) * (1f - _e890)) * 8f);
let _e895 = normalize(vec2<f32>(0.031999998f, 0.081f));
let _e896 = length(vec2<f32>(0.031999998f, 0.081f));
phi_6199_ = 0f;
phi_5987_ = 1f;
phi_5934_ = -1i;
loop {
let _e898 = phi_6199_;
let _e900 = phi_5987_;
let _e902 = phi_5934_;
local_4 = _e900;
local_5 = _e900;
local_6 = _e898;
local_9 = _e898;
if (_e902 <= 1i) {
let _e905 = (_e850 + f32(_e902));
let _e909 = (_e905 - (floor((_e905 / 10f)) * 10f));
param_78 = vec2<f32>(_e909, _e857);
let _e911 = krHash_f((&param_78));
let _e916 = given.uKeys;
param_79 = 0.86f;
param_80 = 0.95f;
param_81 = _e911;
let _e918 = krS_f((&param_79), (&param_80), (&param_81));
let _e921 = (((((0.0168f + (0.0022f * _e859)) * _e862) * (1f - (0.16f * _e882))) * (0.95f + (0.1f * _e911))) * (1f + ((0.3f * _e916) * _e918)));
let _e922 = krA;
if _e922 {
phi_6324_ = ((_e738 - _e905) - 0.5f);
} else {
phi_6324_ = ((-(_e905) - _e738) - 0.5f);
}
let _e929 = phi_6324_;
let _e932 = ((_e752 < 0f) && (_e840 < 0.5f));
phi_1949_ = _e932;
if _e932 {
let _e939 = (abs(((_e843 - (floor((_e843 / 10f)) * 10f)) - 5f)) + _e909);
phi_1949_ = ((_e939 - (floor((_e939 / 5f)) * 5f)) < 0.5f);
}
let _e946 = phi_1949_;
phi_6330_ = _e921;
if _e946 {
phi_6330_ = (_e921 * (1f + (0.95f * _e752)));
}
let _e951 = phi_6330_;
phi_6331_ = _e951;
if _e888 {
let _e954 = krA;
if _e954 {
phi_6328_ = 0f;
} else {
phi_6328_ = ((_e689 - _e695) * 19.607843f);
}
let _e958 = phi_6328_;
param_82 = (_e894 - 0.6f);
param_83 = (_e894 + 0.4f);
param_84 = (_e929 + _e958);
let _e960 = krS_f((&param_82), (&param_83), (&param_84));
phi_6331_ = (_e951 * _e960);
}
let _e963 = phi_6331_;
let _e964 = krA;
phi_6464_ = _e898;
phi_6425_ = _e900;
phi_6350_ = _e963;
phi_6337_ = 1f;
if !(_e964) {
let _e971 = ((_e929 - ((_e695 - _e689) * 19.607843f)) + ((_e911 - 0.5f) * 0.5f));
param_85 = -0.4f;
param_86 = 0.8f;
param_87 = _e971;
let _e972 = krS_f((&param_85), (&param_86), (&param_87));
param_88 = 0f;
param_89 = 0.2f;
param_90 = _e972;
let _e973 = krS_f((&param_88), (&param_89), (&param_90));
phi_6470_ = _e898;
phi_6431_ = _e900;
if (_e902 == 0i) {
let _e978 = krPx;
param_91 = 0.4f;
param_92 = 0.9f;
param_93 = _e971;
let _e981 = krS_f((&param_91), (&param_92), (&param_93));
phi_6470_ = clamp((((_e971 - 1.3f) * 0.051f) / _e978), 0f, 1f);
phi_6431_ = _e981;
}
let _e983 = phi_6470_;
let _e985 = phi_6431_;
phi_6464_ = _e983;
phi_6425_ = _e985;
phi_6350_ = (_e963 * _e973);
phi_6337_ = _e972;
}
let _e987 = phi_6464_;
let _e989 = phi_6425_;
let _e991 = phi_6350_;
let _e993 = phi_6337_;
let _e998 = (((_e744 - _e905) * 0.051f) + ((1f - _e993) * 0.058f));
let _e1000 = (0.022f * (_e993 - 1f));
local_7 = _e987;
local_8 = _e989;
if (_e838 < 0.5f) {
param_94 = vec2<f32>(abs(_e846), (_e998 + (0.001f * (_e911 - 0.5f))));
param_95 = vec2<f32>(0.0025f, -0.023f);
param_96 = _e895;
param_97 = _e896;
param_98 = _e991;
param_99 = _e1000;
param_100 = 0.014f;
param_101 = _e848;
param_102 = _e905;
krYarn_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
}
let _e1006 = krA;
let _e1007 = !(_e1006);
phi_2081_ = _e1007;
if _e1007 {
phi_2081_ = (_e929 < (((_e695 - _e689) * 19.607843f) + 2.6f));
}
let _e1013 = phi_2081_;
if (_e1013 && (_e993 > 0.05f)) {
T_1 = (vec2<f32>(0.0025f, -0.023f) + (_e895 * _e896));
let _e1019 = T_1[1u];
let _e1022 = vec2<f32>(_e846, ((_e998 - _e1019) + 0.012f));
q_5 = _e1022;
let _e1023 = length(_e1022);
let _e1028 = T_1[0u];
let _e1032 = (((_e1023 - _e1028) + 0.011f) / (_e991 + 0.0001f));
let _e1034 = q_5[1u];
let _e1035 = (_e1034 > -0.004f);
phi_2129_ = _e1035;
if _e1035 {
phi_2129_ = (abs(_e1032) < 1f);
}
let _e1039 = phi_2129_;
if _e1039 {
let _e1042 = sqrt((1f - (_e1032 * _e1032)));
let _e1045 = ((0.003f + _e1000) + (_e991 * _e1042));
let _e1046 = krZ;
if (_e1045 > _e1046) {
krZ = _e1045;
krRow = _e905;
let _e1048 = ((_e1022 / vec2(max(_e1023, 0.001f))) * _e1032);
krN = vec3<f32>(_e1048.x, _e1048.y, _e1042);
let _e1055 = krPx;
krEdge = (((1f - abs(_e1032)) * _e991) / _e1055);
let _e1058 = q_5[0u];
let _e1059 = q_5[1u];
let _e1062 = T_1[0u];
krIn = vec2<f32>((atan2(_e1058, (_e1059 + 0.01f)) * _e1062), _e1032);
}
}
}
continue;
} else {
break;
}
continuing {
let _e1654 = local_7;
phi_6199_ = _e1654;
let _e1657 = local_8;
phi_5987_ = _e1657;
phi_5934_ = (_e902 + 1i);
}
}
let _e1066 = (_e850 + _e843);
let _e1071 = krA;
if _e1071 {
phi_5935_ = (_e850 + 0.5f);
} else {
phi_5935_ = (-0.5f - _e850);
}
let _e1076 = phi_5935_;
param_103 = _e1076;
let _e1077 = (*p_7)[0u];
param_104 = _e1077;
let _e1078 = krPiece_f((&param_103), (&param_104));
mp = _e1078;
let _e1079 = (_e838 > 0.5f);
if _e1079 {
phi_5949_ = 1f;
} else {
param_105 = 0.3f;
param_106 = 0.75f;
let _e1081 = mp[3u];
param_107 = _e1081;
let _e1082 = krS_f((&param_105), (&param_106), (&param_107));
phi_5949_ = (_e1082 * select((_e1066 - (floor((_e1066 / 2f)) * 2f)), 0f, _e851));
}
let _e1086 = phi_5949_;
let _e1089 = given.uOwn[1i];
let _e1090 = (_e1089 > 0f);
let _e1091 = (_e838 < 0.5f);
let _e1093 = (_e840 < 0.5f);
phi_6074_ = _e834;
phi_5981_ = _e836;
phi_5979_ = _e1086;
if ((_e1090 && _e1091) && _e1093) {
let _e1100 = select(0f, 1f, ((_e843 - (floor((_e843 / 4f)) * 4f)) > 1.5f));
if (_e1100 > 0.5f) {
phi_5962_ = 0f;
} else {
phi_5962_ = ((1.5f * _e1089) * ((_e842 - (floor((_e842 / 4f)) * 4f)) - 1f));
}
let _e1116 = phi_5962_;
phi_6074_ = (_e834 + _e1116);
phi_5981_ = (_e836 * (1f - ((0.45f * _e1089) * _e1100)));
phi_5979_ = max(_e1086, (_e1100 * _e1089));
}
let _e1119 = phi_6074_;
let _e1121 = phi_5981_;
let _e1123 = phi_5979_;
phi_6134_ = _e1121;
phi_5989_ = _e1123;
if (((_e1089 < 0f) && _e1091) && _e1093) {
let _e1130 = (_e850 - (floor((_e850 / 2f)) * 2f));
phi_6134_ = (_e1121 * (1f + ((0.4f * _e1089) * (1f - _e1130))));
phi_5989_ = max(_e1123, (-(_e1089) * _e1130));
}
let _e1140 = phi_6134_;
let _e1142 = phi_5989_;
let _e1144 = local_4;
let _e1145 = (_e1142 * _e1144);
let _e1146 = (_e1145 > 0.01f);
phi_2318_ = _e1146;
if _e1146 {
phi_2318_ = !((_e888 && (_e894 > 0.3f)));
}
let _e1151 = phi_2318_;
phi_6040_ = false;
if _e1151 {
let _e1152 = krZ;
if _e1079 {
let _e1154 = ((_e744 - _e850) * 2f);
let _e1155 = floor(_e1154);
let _e1163 = ((_e1154 - _e1155) - 0.5f);
let _e1172 = krThin;
param_108 = vec2<f32>(_e846, ((_e1163 * 0.0255f) + ((((_e1155 - (floor((_e1155 / 2f)) * 2f)) * 2f) - 1f) * (((_e845 * 0.35999998f) * _e846) - 0.004f))));
param_109 = vec2<f32>(-0.052f, 0f);
param_110 = vec2<f32>(1f, 0f);
param_111 = 0.104f;
param_112 = (0.01581f * _e1172);
param_113 = -0.014f;
param_114 = 0.012f;
param_115 = 1f;
param_116 = _e850;
krYarn_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114), (&param_115), (&param_116));
} else {
let _e1184 = krThin;
param_117 = vec2<f32>(_e846, ((((_e744 - _e850) - 0.55f) * 0.051f) + ((_e845 * 0.56f) * _e846)));
param_118 = vec2<f32>(-0.0336f, 0f);
param_119 = vec2<f32>(1f, 0f);
param_120 = 0.0672f;
param_121 = ((0.02193f * (0.6f + (0.4f * _e1145))) * _e1184);
param_122 = ((0.021f * _e1145) - 0.014f);
param_123 = (0.016f * _e1145);
param_124 = 1f;
param_125 = _e850;
krYarn_f((&param_117), (&param_118), (&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125));
}
let _e1189 = krZ;
phi_6040_ = (_e1189 > _e1152);
}
let _e1192 = phi_6040_;
let _e1193 = krZ;
let _e1197 = local_5;
let _e1199 = ((_e888 && (_e1193 < 0f)) && (_e1197 > 0.5f));
if _e1199 {
param_126 = vec2<f32>(_e846, ((((_e744 - _e850) - 0.4f) * 0.051f) - ((_e845 * 0.32f) * _e846)));
param_127 = vec2<f32>(-0.07f, 0f);
param_128 = vec2<f32>(1f, 0f);
param_129 = 0.14f;
param_130 = 0.0105f;
param_131 = -0.02f;
param_132 = 0.004f;
param_133 = 1f;
param_134 = _e850;
krYarn_f((&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131), (&param_132), (&param_133), (&param_134));
}
let _e1207 = krZ;
let _e1209 = select(1f, 0f, (_e1207 > -0.9f));
let _e1210 = krRow;
param_135 = vec2<f32>((_e1210 - (floor((_e1210 / 10f)) * 10f)), (_e857 + (7f * _e848)));
let _e1218 = krHash_f((&param_135));
let _e1219 = krA;
if _e1219 {
let _e1220 = krRow;
phi_6003_ = (_e1220 + 0.5f);
} else {
let _e1222 = krRow;
phi_6003_ = (-0.5f - _e1222);
}
let _e1226 = phi_6003_;
if _e851 {
let _e1227 = (*p_7)[0u];
phi_6004_ = _e1227;
} else {
phi_6004_ = ((floor(_e746) + 0.5f) * 0.08f);
}
let _e1232 = phi_6004_;
param_136 = _e1226;
param_137 = _e1232;
let _e1233 = krPiece_f((&param_136), (&param_137));
let _e1236 = given.uOwn[6i];
if (_e1236 == 0f) {
param_138 = _e1218;
let _e1238 = krCream_f((&param_138));
phi_6007_ = _e1238;
} else {
if _e851 {
phi_6006_ = floor(_e746);
} else {
phi_6006_ = _e843;
}
let _e1241 = phi_6006_;
param_139 = _e1218;
let _e1242 = krRow;
param_140 = _e1242;
param_141 = _e1241;
let _e1243 = krWool_f((&param_139), (&param_140), (&param_141));
phi_6007_ = _e1243;
}
let _e1245 = phi_6007_;
param_142 = _e1245;
param_143 = _e1233;
param_144 = _e1218;
let _e1246 = krDyed_f((&param_142), (&param_143), (&param_144));
let _e1250 = given.uKind[4i];
let _e1255 = mix(_e1246, ((_e1246 * 0.4f) + (_e1250 * 0.6f)), vec3((0.88f * _e882)));
phi_6033_ = _e1255;
if _e888 {
param_145 = (_e894 + 2.5f);
param_146 = _e894;
param_147 = abs((_e735 - _e894));
let _e1261 = krS_f((&param_145), (&param_146), (&param_147));
param_148 = (_e894 - 1f);
param_149 = _e894;
param_150 = _e735;
let _e1264 = krS_f((&param_148), (&param_149), (&param_150));
phi_6033_ = mix(_e1255, ((_e1250 * 0.7f) + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3((_e890 * max((0.7f * _e1261), (0.5f * _e1264)))));
}
let _e1271 = phi_6033_;
let _e1272 = (_e851 && _e1091);
phi_6046_ = _e1271;
if _e1272 {
let _e1275 = given.uKind[3i];
let _e1278 = given.uPhrase;
phi_6046_ = mix(_e1271, mix(vec3<f32>(0.85f, 0.8f, 0.72f), _e1275, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3((_e1278 * 0.35f)));
}
let _e1283 = phi_6046_;
let _e1284 = krN;
if _e1192 {
phi_6043_ = vec2<f32>(1f, 0f);
} else {
phi_6043_ = (_e895 * vec2<f32>(_e848, 1f));
}
let _e1288 = phi_6043_;
let _e1290 = krIn[0u];
param_151 = _e1290;
let _e1292 = krIn[1u];
param_152 = _e1292;
param_153 = _e1218;
param_154 = _e1288;
let _e1293 = krPly_f((&param_151), (&param_152), (&param_153), (&param_154));
let _e1296 = given.uOwn[3i];
let _e1301 = given.uOwn[5i];
let _e1302 = abs(_e1301);
let _e1303 = max((0.8f * max(_e1296, 0f)), _e1302);
phi_6049_ = _e1293;
if (_e1303 > 0f) {
let _e1305 = krN;
krN = mix(_e1305, _e1284, vec3(_e1303));
phi_6049_ = mix(_e1293, 0.7f, _e1303);
}
let _e1310 = phi_6049_;
phi_6169_ = _e1283;
if (_e1301 < 0f) {
let _e1312 = (*p_7);
param_155 = (_e1312 * 190f);
let _e1314 = noise_f((&param_155));
let _e1316 = (*p_7);
param_156 = (_e1316 * 61f);
let _e1318 = noise_f((&param_156));
let _e1319 = ((_e1314 * 0.6f) + _e1318);
let _e1322 = (*p_7);
param_157 = ((_e1322 * 150f) + vec2<f32>(40f, 40f));
let _e1325 = noise_f((&param_157));
let _e1330 = krN;
let _e1332 = (_e1330.xy + ((vec2<f32>(_e1319, (_e1325 + 0.3f)) - vec2<f32>(0.8f, 0.8f)) * (_e1301 * -0.5f)));
krN[0u] = _e1332.x;
krN[1u] = _e1332.y;
phi_6169_ = mix(_e1283, (mix(vec3(dot(_e1283, vec3<f32>(0.33f, 0.33f, 0.33f))), _e1283, vec3<f32>(0.55f, 0.55f, 0.55f)) * (0.62f + (0.36f * _e1319))), vec3(-(_e1301)));
}
let _e1346 = phi_6169_;
param_158 = -0.004f;
param_159 = 0.02f;
let _e1347 = krZ;
param_160 = _e1347;
let _e1348 = krS_f((&param_158), (&param_159), (&param_160));
phi_6050_ = ((_e1348 * 0.75f) + 0.25f);
if _e1199 {
phi_6050_ = 0.8f;
}
let _e1352 = phi_6050_;
let _e1356 = krPx;
param_161 = 0f;
param_162 = (2.2f + (0.004f / _e1356));
let _e1359 = krEdge;
param_163 = _e1359;
let _e1360 = krS_f((&param_161), (&param_162), (&param_163));
let _e1364 = (*p_7)[0u];
let _e1366 = (*p_7)[1u];
let _e1374 = (*p_7)[0u];
let _e1376 = (*p_7)[1u];
let _e1387 = krN[0u];
krN[0u] = (_e1387 + ((0.32f * cos((((_e1364 * 4.2f) + (0.8f * sin(((_e1366 * 2.2f) + (_e559 * 0.088f))))) + 0.4f))) + (0.12f * cos((((_e1374 * 9f) - (_e1376 * 3f)) + (_e559 * 0.066f))))));
let _e1389 = (*p_7)[1u];
let _e1391 = (*p_7)[0u];
let _e1399 = krN[1u];
krN[1u] = (_e1399 + (0.14f * cos((((_e1389 * 5f) + (_e1391 * 2f)) + (_e559 * 0.11f)))));
if _e1272 {
let _e1402 = given.uPhrase;
let _e1406 = krN[0u];
krN[0u] = (_e1406 + (_e1119 * (0.55f + (0.35f * _e1402))));
} else {
if _e1090 {
let _e1409 = krN[0u];
krN[0u] = (_e1409 + (_e1119 * 0.55f));
}
}
if _e566 {
let _e1417 = krN[0u];
krN[0u] = (_e1417 + (((1.5f * _e565) * _e600) / sqrt((1.02f - (_e600 * _e600)))));
}
if _e601 {
let _e1421 = p0_[0u];
let _e1424 = p0_[1u];
let _e1430 = krN[1u];
krN[1u] = (_e1430 + ((_e565 * 0.6f) * sin((((_e1421 * 5f) + (_e1424 * 14f)) + 1f))));
}
phi_6151_ = _e1140;
if _e1079 {
phi_6151_ = (_e1140 * 0.74f);
}
let _e1434 = phi_6151_;
let _e1435 = (*p_7)[0u];
let _e1437 = (*p_7)[1u];
param_164 = -0.2f;
param_165 = 1.1f;
param_166 = ((_e1435 * 0.6f) - (_e1437 * 0.9f));
let _e1440 = krS_f((&param_164), (&param_165), (&param_166));
param_167 = _e562;
let _e1443 = krWindow_f((&param_167));
let _e1445 = ((1f - (0.25f * _e1440)) * mix(0.72f, 1.06f, _e1443));
let _e1448 = given.uOwn[7i];
let _e1449 = (_e1448 < 0f);
phi_6161_ = _e1445;
if _e1449 {
let _e1450 = (_e562 - vec2<f32>(-0.45f, -0.18f));
let _e1451 = dot(_e1450, _e1450);
phi_6161_ = (_e1445 * mix(1f, (0.1f + (1.5f * exp((_e1451 * -3.4f)))), -(_e1448)));
}
let _e1461 = phi_6161_;
let _e1462 = krA;
phi_6159_ = _e1434;
if _e1462 {
param_168 = 0.1f;
param_169 = 1.3f;
param_170 = _e735;
let _e1463 = krS_f((&param_168), (&param_169), (&param_170));
let _e1466 = krRight;
let _e1467 = g[0u];
let _e1469 = ((_e1466 - _e1467) * 12.5f);
param_171 = 0.7f;
param_172 = 0f;
param_173 = _e1469;
let _e1470 = krS_f((&param_171), (&param_172), (&param_173));
let _e1472 = krN[0u];
krN[0u] = (_e1472 + (0.9f * _e1470));
param_174 = 0f;
param_175 = 0.6f;
param_176 = _e1469;
let _e1474 = krS_f((&param_174), (&param_175), (&param_176));
phi_6159_ = ((_e1434 * mix(0.5f, 1f, _e1463)) * (0.7f + (0.3f * _e1474)));
}
let _e1479 = phi_6159_;
let _e1480 = (*p_7);
param_177 = (_e1480 * 120f);
let _e1482 = noise_f((&param_177));
let _e1483 = (*p_7);
let _e1484 = (*p_7);
let _e1487 = (*p_7);
let _e1497 = ((_e1483 + (sin(((_e1484.yx * vec2<f32>(71f, 63f)) + (sin((_e1487 * 29f)) * 3f))) * 0.006f)) + vec2((0.002f * _e1482)));
param_178 = 0.7f;
let _e1498 = rot_f((&param_178));
param_179 = ((_e1498 * _e1497) * vec2<f32>(38f, 120f));
let _e1501 = noise_f((&param_179));
param_180 = 0.026f;
param_181 = 0f;
param_182 = abs((_e1501 - 0.5f));
let _e1504 = krS_f((&param_180), (&param_181), (&param_182));
param_183 = -0.5f;
let _e1505 = rot_f((&param_183));
param_184 = ((_e1505 * _e1497) * vec2<f32>(130f, 34f));
let _e1508 = noise_f((&param_184));
param_185 = 0.026f;
param_186 = 0f;
param_187 = abs((_e1508 - 0.5f));
let _e1511 = krS_f((&param_185), (&param_186), (&param_187));
param_188 = _e1346;
let _e1517 = krN;
param_189 = _e1517;
param_190 = (((_e1352 * (0.78f + (0.22f * _e1310))) * (0.35f + (0.65f * _e1360))) * (0.93f + (0.14f * _e1482)));
param_191 = (_e1479 * _e1461);
let _e1518 = krLit_f((&param_188), (&param_189), (&param_190), (&param_191));
phi_6172_ = _e1518;
if (_e1301 > 0f) {
let _e1524 = krN[2u];
phi_6172_ = (_e1518 + ((_e1250 * ((_e1301 * 0.25f) * _e882)) * (0.3f + (0.7f * clamp(_e1524, 0f, 1f)))));
}
let _e1531 = phi_6172_;
if _e1449 {
phi_6174_ = mix(1f, min(_e1461, 1f), -(_e1448));
} else {
phi_6174_ = 1f;
}
let _e1545 = phi_6174_;
let _e1548 = given.uTexture;
let _e1558 = mix(mix((vec3<f32>(0.4f, 0.29f, 0.235f) * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e1346 * 0.55f))), _e1531, vec3((1f - _e1209))), ((_e1346 * (0.75f + (0.25f * _e1461))) * _e1545), vec3((((max(_e1504, _e1511) * (0.06f + (0.5f * _e1548))) * (1f - _e1302)) * (1f - (0.4f * _e1209)))));
let _e1559 = krA;
if _e1559 {
let _e1560 = krRight;
let _e1561 = g[0u];
let _e1567 = krPx;
phi_6213_ = clamp(((((_e1560 - _e1561) + (0.002f * sin((_e744 * 6.2831855f)))) / _e1567) + 0.5f), 0f, 1f);
} else {
if (_e1209 > 0.5f) {
let _e1702 = local_9;
phi_6204_ = _e1702;
} else {
let _e1572 = krEdge;
let _e1575 = local_6;
phi_6204_ = max(_e1575, clamp(_e1572, 0f, 1f));
}
let _e1578 = phi_6204_;
phi_6213_ = _e1578;
}
let _e1580 = phi_6213_;
phi_6212_ = _e1580;
if (_e735 < -5f) {
phi_6212_ = 0f;
}
let _e1583 = phi_6212_;
let _e1584 = (_e1296 < 0f);
phi_3143_ = _e1584;
if !(_e1584) {
phi_3143_ = (_e752 < 0f);
}
let _e1588 = phi_3143_;
phi_3150_ = _e1588;
if !(_e1588) {
phi_3150_ = (_e1448 > 0f);
}
let _e1592 = phi_3150_;
phi_6270_ = _e1583;
if _e1592 {
let _e1598 = clamp((1.6f * max(max(-(_e1296), -(_e752)), _e1448)), 0f, 1f);
let _e1602 = krEdge;
phi_6270_ = ((_e1583 * (1f - (_e1598 * _e1209))) * mix(1f, clamp((_e1602 + _e1209), 0f, 1f), _e1598));
}
let _e1608 = phi_6270_;
phi_6268_ = _e1558;
if (_e661 > 0f) {
let _e1610 = krA;
let _e1614 = p0_[0u];
param_192 = select(vec3<f32>(0.75f, 0.61f, 0.515f), vec3<f32>(0.885f, 0.8f, 0.705f), vec3(_e1610));
param_193 = vec2<f32>(_e1614, 0.35f);
let _e1616 = krGround_f((&param_192), (&param_193));
phi_6268_ = mix(_e1558, _e1616, vec3(_e661));
}
let _e1620 = phi_6268_;
krPx = _e561;
return vec4<f32>(_e1620.x, _e1620.y, _e1620.z, (_e1608 * _e598));
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_194: f32;
var param_195: f32;
var cloth: vec4<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: vec3<f32>;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: f32;
var param_232: vec3<f32>;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var q_6: vec2<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: vec2<f32>;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: vec3<f32>;
var param_252: vec4<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var s_2: vec3<f32>;
var param_270: vec2<f32>;
var param_271: f32;
var param_272: bool;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var w_2: vec3<f32>;
var param_276: vec2<f32>;
var param_277: f32;
var param_278: bool;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec3<f32>;
var param_284: vec4<f32>;
var param_285: f32;
var param_286: f32;
var param_287: vec3<f32>;
var param_288: f32;
var param_289: vec3<f32>;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var q_7: vec2<f32>;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var w_3: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: vec2<f32>;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: vec3<f32>;
var param_310: vec4<f32>;
var param_311: f32;
var param_312: f32;
var param_313: vec3<f32>;
var param_314: f32;
var param_315: vec3<f32>;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var phi_6522_: f32;
var phi_6521_: f32;
var phi_6519_: f32;
var phi_3920_: bool;
var phi_3921_: bool;
var phi_6524_: vec4<f32>;
var phi_3939_: bool;
var phi_3946_: bool;
var phi_3953_: bool;
var phi_3968_: bool;
var phi_3986_: bool;
var phi_4004_: bool;
var phi_4005_: bool;
var phi_6525_: bool;
var phi_6526_: bool;
var phi_4084_: bool;
var phi_6528_: vec3<f32>;
var phi_6565_: f32;
var phi_4159_: bool;
var phi_4166_: bool;
var phi_6566_: f32;
var phi_6571_: f32;
var phi_6580_: vec3<f32>;
var phi_6577_: f32;
var phi_4431_: bool;
var phi_6589_: vec3<f32>;
var phi_4524_: bool;
var phi_4540_: bool;
var phi_4541_: bool;
var phi_6594_: vec3<f32>;
var phi_6593_: vec3<f32>;
var phi_6592_: vec3<f32>;
var phi_6529_: f32;
var phi_6533_: vec3<f32>;
var phi_6530_: i32;
var phi_6542_: vec3<f32>;
var phi_6543_: vec3<f32>;
var phi_6596_: vec3<f32>;
var phi_6531_: f32;
var local_10: vec3<f32>;
var phi_6539_: vec3<f32>;
var phi_6535_: i32;
var phi_6536_: vec2<f32>;
var phi_6598_: vec3<f32>;
var phi_6597_: vec3<f32>;
var phi_6595_: vec3<f32>;
var phi_6591_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
let _e549 = given.uVar;
krA = (_e549 < 0.5f);
let _e553 = given.uRes[1u];
krPx = (1f / _e553);
let _e557 = given.uOwn[0i];
let _e558 = max(_e557, 0f);
let _e560 = max(-(_e557), 0f);
let _e561 = krRight;
let _e564 = given.uOwn[3i];
let _e568 = -(_e564);
krThin = ((1f + (0.28f * max(_e564, 0f))) - (0.5f * max(_e568, 0f)));
let _e575 = given.uOwn[6i];
let _e579 = given.uOwn[5i];
let _e585 = given.uOwn[2i];
let _e589 = given.uOwn[1i];
let _e594 = given.uOwn[7i];
krReach = (11f * max(max(abs(_e557), max(abs(_e575), abs(_e579))), max(max(abs(_e585), abs(_e589)), abs(_e594))));
let _e600 = krReach;
krReach = (_e600 + (11f * _e560));
let _e602 = (_e594 < 0f);
if _e602 {
let _e603 = krSun;
krSun = normalize(mix(_e603, vec3<f32>(-0.8f, -0.35f, 0.42f), vec3(-(_e594))));
}
let _e608 = (_e558 > 0f);
phi_6522_ = _e561;
if _e608 {
krTR = (0.42f / _e558);
let _e610 = krTR;
let _e611 = krRight;
let _e612 = krTR;
let _e617 = krRight;
let _e618 = krTR;
krRight = min(_e617, (1.5f * _e618));
phi_6522_ = (_e610 * sin(min((_e611 / _e612), 1.5f)));
}
let _e622 = phi_6522_;
let _e623 = (_e560 > 0f);
phi_6521_ = _e622;
if _e623 {
let _e625 = krRight;
krRight = (_e625 + (5f * _e560));
let _e627 = krRight;
phi_6521_ = _e627;
}
let _e629 = phi_6521_;
let _e630 = krA;
if _e630 {
let _e632 = (*p_8)[0u];
param_194 = _e632;
let _e633 = krNeedleY_f((&param_194));
phi_6519_ = (_e633 + 0.03f);
} else {
let _e636 = (*p_8)[0u];
param_195 = _e636;
let _e637 = krEdgeY_f((&param_195));
phi_6519_ = (_e637 + 0.07f);
}
let _e640 = phi_6519_;
let _e642 = (*p_8)[1u];
let _e643 = (_e642 < _e640);
phi_3921_ = _e643;
if _e643 {
let _e644 = krA;
let _e645 = !(_e644);
phi_3920_ = _e645;
if !(_e645) {
let _e648 = (*p_8)[0u];
phi_3920_ = (_e648 < (_e629 + 0.02f));
}
let _e652 = phi_3920_;
phi_3921_ = _e652;
}
let _e654 = phi_3921_;
if _e654 {
let _e655 = (*p_8);
param_196 = _e655;
let _e656 = krCloth_f((&param_196));
phi_6524_ = _e656;
} else {
phi_6524_ = vec4<f32>(0f, 0f, 0f, 0f);
}
let _e658 = phi_6524_;
cloth = _e658;
let _e659 = (_e557 != 0f);
phi_3939_ = _e659;
if !(_e659) {
phi_3939_ = (_e585 < 0f);
}
let _e663 = phi_3939_;
phi_3946_ = _e663;
if !(_e663) {
phi_3946_ = (_e564 < 0f);
}
let _e667 = phi_3946_;
phi_3953_ = _e667;
if !(_e667) {
phi_3953_ = (_e594 > 0f);
}
let _e671 = phi_3953_;
if _e671 {
let _e673 = cloth[3u];
let _e674 = (_e673 > 0.995f);
phi_3968_ = _e674;
if _e674 {
let _e675 = (*p_8)[1u];
phi_3968_ = (_e675 < (_e640 - 0.2f));
}
let _e679 = phi_3968_;
phi_6526_ = _e679;
} else {
let _e680 = krA;
if _e680 {
let _e681 = (*p_8)[1u];
let _e683 = (_e681 < (_e640 - 0.1f));
phi_3986_ = _e683;
if _e683 {
let _e685 = (*p_8)[0u];
let _e686 = krRight;
phi_3986_ = (_e685 < (_e686 - 0.03f));
}
let _e690 = phi_3986_;
phi_6525_ = _e690;
} else {
let _e691 = (*p_8)[1u];
let _e693 = (_e691 < (_e640 - 0.18f));
phi_4005_ = _e693;
if _e693 {
let _e694 = (*p_8)[1u];
let _e695 = (_e694 < -0.1f);
phi_4004_ = _e695;
if !(_e695) {
let _e698 = (*p_8)[0u];
phi_4004_ = (_e698 < -0.2f);
}
let _e701 = phi_4004_;
phi_4005_ = _e701;
}
let _e703 = phi_4005_;
phi_6525_ = _e703;
}
let _e705 = phi_6525_;
phi_6526_ = _e705;
}
let _e707 = phi_6526_;
if _e707 {
return _e658.xyz;
}
let _e709 = (*p_8);
param_197 = 1.25f;
param_198 = -0.1f;
param_199 = length(((_e709 - vec2<f32>(-0.55f, 0.55f)) * vec2<f32>(0.75f, 1f)));
let _e713 = krS_f((&param_197), (&param_198), (&param_199));
let _e714 = krA;
let _e720 = (*p_8);
param_200 = (_e720 * vec2<f32>(26f, 19f));
let _e722 = noise_f((&param_200));
let _e724 = (*p_8);
param_201 = (_e724 * 5f);
let _e726 = noise_f((&param_201));
let _e729 = (*p_8);
param_202 = (_e729 * 190f);
let _e731 = noise_f((&param_202));
let _e735 = (*p_8);
param_203 = _e735;
let _e736 = krWindow_f((&param_203));
let _e739 = (((select(vec3<f32>(0.75f, 0.61f, 0.515f), vec3<f32>(0.885f, 0.8f, 0.705f), vec3(_e714)) * mix(vec3<f32>(0.74f, 0.69f, 0.67f), vec3<f32>(1.07f, 1.06f, 1.04f), vec3(_e713))) * ((0.985f + ((0.03f * _e722) * _e726)) + (0.015f * _e731))) * mix(vec3<f32>(0.86f, 0.84f, 0.86f), vec3<f32>(1.05f, 1.03f, 0.99f), vec3(_e736)));
let _e742 = given.uOwn[4i];
let _e743 = (_e742 != 0f);
phi_4084_ = _e743;
if !(_e743) {
phi_4084_ = (_e594 != 0f);
}
let _e747 = phi_4084_;
phi_6528_ = _e739;
if _e747 {
param_204 = _e739;
let _e748 = (*p_8);
param_205 = _e748;
let _e749 = krGround_f((&param_204), (&param_205));
phi_6528_ = _e749;
}
let _e751 = phi_6528_;
let _e753 = given.uSpace;
let _e755 = (0.7f + (0.6f * _e753));
let _e756 = krA;
if _e756 {
let _e758 = (*p_8)[0u];
param_206 = _e758;
let _e759 = krNeedleY_f((&param_206));
let _e760 = (*p_8)[0u];
let _e761 = (0.035f * _e755);
param_207 = 0.05f;
param_208 = -0.02f;
param_209 = ((_e760 - _e761) - _e629);
let _e764 = krS_f((&param_207), (&param_208), (&param_209));
let _e765 = (*p_8)[1u];
param_210 = 0.03f;
param_211 = -0.02f;
param_212 = ((_e765 - _e759) + 0.05f);
let _e768 = krS_f((&param_210), (&param_211), (&param_212));
let _e769 = (_e764 * _e768);
phi_6565_ = _e769;
if _e608 {
let _e770 = krTR;
let _e773 = krTR;
let _e776 = (*p_8)[0u];
param_213 = (-0.05f - _e770);
param_214 = (0.02f - _e773);
param_215 = (_e776 - _e761);
let _e778 = krS_f((&param_213), (&param_214), (&param_215));
phi_6565_ = (_e769 * _e778);
}
let _e781 = phi_6565_;
let _e782 = (_e585 < 0f);
phi_4159_ = _e782;
if !(_e782) {
phi_4159_ = (_e564 < 0f);
}
let _e786 = phi_4159_;
phi_4166_ = _e786;
if !(_e786) {
phi_4166_ = (_e594 > 0f);
}
let _e790 = phi_4166_;
phi_6566_ = _e781;
if _e790 {
phi_6566_ = (_e781 * (1f - (0.75f * max(max((-0.6f * _e585), _e568), _e594))));
}
let _e798 = phi_6566_;
let _e799 = (*p_8)[1u];
param_216 = 0.03f;
param_217 = 0f;
param_218 = (abs(((_e799 + _e761) - _e759)) - 0.012f);
let _e804 = krS_f((&param_216), (&param_217), (&param_218));
param_219 = 0.84f;
param_220 = 0.74f;
let _e806 = (*p_8)[0u];
param_221 = _e806;
let _e807 = krS_f((&param_219), (&param_220), (&param_221));
let _e809 = (1f - _e560);
let _e811 = max(_e798, (((0.8f * _e804) * _e807) * _e809));
let _e812 = (*p_8)[0u];
let _e813 = (_e812 - _e629);
let _e814 = (_e813 + 0.02f);
let _e816 = given.uHits;
let _e818 = (1f - _e816);
param_222 = _e629;
let _e820 = krNeedleY_f((&param_222));
let _e827 = given.uTime;
let _e829 = (_e814 * 4f);
let _e834 = given.uMic;
let _e850 = (-1.35f + (3.5f * _e814));
let _e853 = inverseSqrt((1f + (_e850 * _e850)));
let _e855 = (_e814 - (0.03f * _e755));
param_223 = _e629;
let _e856 = krNeedleY_f((&param_223));
phi_6571_ = _e811;
if (_e855 > 0f) {
let _e865 = (*p_8)[1u];
param_224 = 0.022f;
param_225 = 0f;
param_226 = ((abs((_e865 - (((_e856 - (1.35f * _e855)) + ((1.75f * _e855) * _e855)) - (0.045f * _e755)))) * _e853) - 0.006f);
let _e870 = krS_f((&param_224), (&param_225), (&param_226));
phi_6571_ = max(_e811, (0.75f * _e870));
}
let _e874 = phi_6571_;
let _e881 = cloth[3u];
let _e882 = (*p_8)[1u];
let _e884 = krPx;
let _e889 = mix((_e751 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.5f, 0.46f), vec3((_e874 * 0.85f)))), _e658.xyz, vec3((_e881 * clamp(((_e759 - _e882) / _e884), 0f, 1f))));
phi_6580_ = _e889;
if (_e814 > 0f) {
let _e892 = (*p_8)[1u];
let _e897 = krThin;
param_227 = 0.6f;
param_228 = 0f;
param_229 = 0f;
let _e899 = krWool_f((&param_227), (&param_228), (&param_229));
let _e902 = given.uKind[4i];
param_230 = vec3<f32>((_e814 / _e853), ((_e892 - ((((_e820 - (1.35f * _e814)) + ((1.75f * _e814) * _e814)) + (((0.012f * sin(((_e827 * 0.31f) + _e829))) + ((0.02f * _e834) * sin(((_e814 * 30f) + _e827)))) * clamp((_e814 * 6f), 0f, 1f))) + ((0.06f * ((4f * _e816) * _e818)) * clamp(_e829, 0f, 1f)))) * _e853), atan(_e850));
param_231 = (0.0125f * _e897);
param_232 = mix(_e899, _e902, vec3(((0.5f * _e816) * exp(((-0.02f - _e813) * 3f)))));
let _e910 = krShadeStrand_f((&param_230), (&param_231), (&param_232), (&param_233));
let _e911 = param_233;
phi_6580_ = mix(_e889, _e910, vec3(_e911));
}
let _e915 = phi_6580_;
let _e916 = (0.0225f * _e809);
let _e917 = (*p_8)[0u];
let _e923 = (*p_8)[0u];
phi_6577_ = (_e916 * sqrt(clamp(((0.775f - _e917) * 7.692308f), 0f, 1f)));
if (_e923 < 0.645f) {
phi_6577_ = _e916;
}
let _e926 = phi_6577_;
let _e927 = (*p_8)[1u];
let _e930 = ((_e927 - _e759) / max(_e926, 0.0005f));
let _e931 = (*p_8)[0u];
let _e932 = (_e931 < 0.775f);
phi_4431_ = _e932;
if _e932 {
phi_4431_ = (abs(_e930) < 1f);
}
let _e936 = phi_4431_;
phi_6589_ = _e915;
if _e936 {
let _e939 = sqrt((1f - (_e930 * _e930)));
let _e940 = (*p_8)[0u];
param_234 = vec2<f32>((_e940 * 9f), ((_e930 * 5f) + 3f));
let _e945 = noise_f((&param_234));
let _e947 = (*p_8)[0u];
param_235 = vec2<f32>((_e947 * 40f), (_e930 * 14f));
let _e951 = noise_f((&param_235));
let _e976 = krPx;
phi_6589_ = mix(_e915, ((mix(vec3<f32>(0.78f, 0.6f, 0.4f), vec3<f32>(0.9f, 0.755f, 0.56f), vec3(((_e945 * 0.6f) + (0.4f * _e951)))) * (0.34f + (0.78f * clamp((0.62f * (_e930 + _e939)), 0f, 1f)))) + vec3((0.22f * pow(clamp((1f - (abs((_e930 - 0.5f)) * 2.4f)), 0f, 1f), 3f)))), vec3(clamp((((1f - abs(_e930)) * _e926) / _e976), 0f, 1f)));
}
let _e982 = phi_6589_;
let _e983 = (*p_8)[0u];
let _e984 = (_e983 * 12.5f);
let _e985 = floor(_e984);
let _e988 = (_e985 < ((_e629 * 12.5f) - 0.5f));
phi_4524_ = _e988;
if _e988 {
let _e989 = (*p_8)[1u];
phi_4524_ = (abs((_e989 - _e759)) < 0.06f);
}
let _e994 = phi_4524_;
let _e996 = (_e994 && (_e560 < 0.5f));
phi_4541_ = _e996;
if _e996 {
let _e997 = (_e558 == 0f);
phi_4540_ = _e997;
if !(_e997) {
let _e999 = (*p_8)[0u];
let _e1001 = krTR;
phi_4540_ = (abs(_e999) < _e1001);
}
let _e1004 = phi_4540_;
phi_4541_ = _e1004;
}
let _e1006 = phi_4541_;
phi_6592_ = _e982;
if _e1006 {
krZ = -1f;
param_236 = vec2<f32>(_e985, 5f);
let _e1008 = krHash_f((&param_236));
let _e1012 = (*p_8)[1u];
let _e1014 = vec2<f32>((((_e984 - _e985) - 0.5f) * 0.08f), (_e1012 - _e759));
q_6 = _e1014;
let _e1021 = normalize(vec2<f32>((0.28f + (0.06f * _e1008)), 1f));
let _e1023 = given.uDrone;
let _e1026 = krThin;
param_237 = _e1014;
param_238 = vec2<f32>((-0.014f + (0.004f * _e1008)), -0.038f);
param_239 = _e1021;
param_240 = 0.077f;
param_241 = ((0.0165f + (0.002f * _e1023)) * _e1026);
param_242 = 0f;
param_243 = 0.012f;
param_244 = 1f;
param_245 = 0f;
krYarn_f((&param_237), (&param_238), (&param_239), (&param_240), (&param_241), (&param_242), (&param_243), (&param_244), (&param_245));
let _e1028 = krZ;
if (_e1028 > -0.5f) {
let _e1031 = q_6[1u];
let _e1034 = krN[1u];
krN[1u] = (_e1034 + (_e1031 * 24f));
let _e1037 = given.uLoop;
let _e1038 = (_e1037 * 10f);
param_246 = _e1038;
param_247 = ((_e985 + 0.5f) * 0.08f);
let _e1041 = krPiece_f((&param_246), (&param_247));
param_248 = _e1008;
param_249 = floor(_e1038);
param_250 = _e985;
let _e1043 = krWool_f((&param_248), (&param_249), (&param_250));
param_251 = _e1043;
param_252 = _e1041;
param_253 = _e1008;
let _e1044 = krDyed_f((&param_251), (&param_252), (&param_253));
let _e1047 = (*p_8)[0u];
param_254 = ((_e1047 - (0.5f - (1.3f * _e818))) * 6.6666665f);
let _e1050 = krBump_f((&param_254));
let _e1055 = given.uKind[4i];
let _e1062 = krIn[0u];
param_255 = _e1062;
let _e1064 = krIn[1u];
param_256 = _e1064;
param_257 = _e1008;
param_258 = _e1021;
let _e1065 = krPly_f((&param_255), (&param_256), (&param_257), (&param_258));
param_259 = mix(_e1044, ((_e1044 * 0.4f) + (_e1055 * 0.6f)), vec3((0.88f * (_e816 * _e1050))));
let _e1068 = krN;
param_260 = _e1068;
param_261 = (0.7f + (0.3f * _e1065));
param_262 = 1f;
let _e1069 = krLit_f((&param_259), (&param_260), (&param_261), (&param_262));
let _e1071 = krEdge;
phi_6593_ = mix((_e982 * 0.8f), _e1069, vec3(clamp(_e1071, 0f, 1f)));
} else {
let _e1075 = (*p_8)[1u];
phi_6594_ = _e982;
if (abs((_e1075 - _e759)) < 0.0235f) {
let _e1080 = q_6[0u];
let _e1082 = q_6[1u];
param_263 = 0.027f;
param_264 = 0.012f;
param_265 = abs(((_e1080 - (_e1082 * 0.3f)) - 0.008f));
let _e1087 = krS_f((&param_263), (&param_264), (&param_265));
phi_6594_ = (_e982 * (1f - (0.3f * _e1087)));
}
let _e1092 = phi_6594_;
phi_6593_ = _e1092;
}
let _e1094 = phi_6593_;
phi_6592_ = _e1094;
}
let _e1096 = phi_6592_;
phi_6591_ = _e1096;
} else {
let _e1098 = (*p_8)[0u];
param_266 = _e1098;
let _e1099 = krEdgeY_f((&param_266));
let _e1100 = (vec2<f32>(-0.018f, 0.03f) * _e755);
if _e623 {
let _e1101 = (*p_8)[1u];
param_267 = 0.11f;
param_268 = 0.035f;
param_269 = (_e1101 - _e1099);
let _e1103 = krS_f((&param_267), (&param_268), (&param_269));
phi_6529_ = (1f - (_e560 * _e1103));
} else {
phi_6529_ = 1f;
}
let _e1107 = phi_6529_;
phi_6533_ = _e751;
phi_6530_ = 1i;
loop {
let _e1109 = phi_6533_;
let _e1111 = phi_6530_;
local_10 = _e1109;
if (_e1111 >= 0i) {
let _e1113 = f32(_e1111);
let _e1115 = given.uDrone;
let _e1118 = krThin;
let _e1119 = ((0.012f + (0.0015f * _e1115)) * _e1118);
let _e1120 = (*p_8);
param_270 = (_e1120 + (_e1100 * (1.3f - (0.5f * _e1113))));
param_271 = _e1113;
param_272 = true;
let _e1125 = krSkein_f((&param_270), (&param_271), (&param_272));
s_2 = _e1125;
let _e1127 = s_2[1u];
param_273 = 0.02f;
param_274 = 0f;
param_275 = (abs(_e1127) - (0.4f * _e1119));
let _e1131 = krS_f((&param_273), (&param_274), (&param_275));
let _e1136 = (_e1109 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.5f, 0.46f), vec3(((0.75f * _e1131) * _e1107))));
let _e1137 = (*p_8);
param_276 = _e1137;
param_277 = _e1113;
param_278 = false;
let _e1138 = krSkein_f((&param_276), (&param_277), (&param_278));
w_2 = _e1138;
let _e1140 = w_2[1u];
phi_6596_ = _e1136;
if (abs(_e1140) < (_e1119 + 0.01f)) {
let _e1144 = (*p_8)[1u];
let _e1151 = given.uLoop;
let _e1154 = (*p_8)[0u];
param_279 = vec2<f32>(fract((_e1151 - ((max((_e1144 - _e1099), 0f) * 0.9f) + (_e1113 * 0.2f)))), clamp(((_e1154 + 0.84f) * 0.5952381f), 0.02f, 0.98f));
let _e1159 = piece_f((&param_279));
let _e1161 = w_2[0u];
let _e1162 = (_e1161 * 6.849315f);
param_280 = 0.5f;
param_281 = floor((_e1162 - (floor((_e1162 / 10f)) * 10f)));
param_282 = 2f;
let _e1168 = krWool_f((&param_280), (&param_281), (&param_282));
param_283 = _e1168;
param_284 = _e1159;
param_285 = 0.6f;
let _e1169 = krDyed_f((&param_283), (&param_284), (&param_285));
let _e1170 = krReach;
phi_6542_ = _e1169;
if (_e1170 > 0f) {
let _e1175 = given.uKind[4i];
let _e1178 = krReach;
let _e1182 = given.uHits;
let _e1184 = (*p_8)[0u];
param_286 = (((_e1184 - 0.5f) + (1.3f * (1f - _e1182))) * 2.857143f);
let _e1190 = krBump_f((&param_286));
phi_6542_ = mix(_e1169, ((_e1169 * 0.4f) + (_e1175 * 0.6f)), vec3((((0.9f * min(_e1178, 1f)) * _e1182) * _e1190)));
}
let _e1195 = phi_6542_;
phi_6543_ = _e1195;
if _e602 {
let _e1196 = (*p_8);
let _e1198 = (*p_8);
let _e1200 = dot((_e1196 - vec2<f32>(-0.45f, 0f)), (_e1198 - vec2<f32>(-0.45f, 0f)));
phi_6543_ = (_e1195 * mix(1f, (0.25f + (1.2f * exp((_e1200 * -2.5f)))), -(_e594)));
}
let _e1210 = phi_6543_;
param_287 = _e1138;
param_288 = _e1119;
param_289 = _e1210;
let _e1211 = krShadeStrand_f((&param_287), (&param_288), (&param_289), (&param_290));
let _e1212 = param_290;
phi_6596_ = mix(_e1136, (_e1211 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.8f, 0.75f, 0.73f), vec3(_e1113))), vec3((_e1212 * _e1107)));
}
let _e1220 = phi_6596_;
local_11 = _e1220;
continue;
} else {
break;
}
continuing {
let _e1473 = local_11;
phi_6533_ = _e1473;
phi_6530_ = (_e1111 - 1i);
}
}
let _e1222 = (*p_8)[0u];
param_291 = (_e1222 - (0.03f * _e755));
let _e1225 = krEdgeY_f((&param_291));
let _e1227 = given.uLoop;
let _e1230 = (0.05f * sin((6.2831855f * _e1227)));
let _e1232 = (*p_8)[1u];
param_292 = 0.02f;
param_293 = -0.06f;
param_294 = ((_e1232 - _e1225) + (0.04f * _e755));
let _e1236 = krS_f((&param_292), (&param_293), (&param_294));
if _e608 {
let _e1240 = krTR;
let _e1242 = krTR;
let _e1244 = (*p_8)[0u];
param_295 = (_e1240 + 0.06f);
param_296 = (_e1242 - 0.02f);
param_297 = abs((_e1244 - 0.03f));
let _e1247 = krS_f((&param_295), (&param_296), (&param_297));
phi_6531_ = _e1247;
} else {
phi_6531_ = 1f;
}
let _e1249 = phi_6531_;
let _e1261 = local_10;
let _e1265 = cloth[3u];
let _e1267 = mix((_e1261 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.5f, 0.46f), vec3(((((0.9f * _e1236) * (1f - _e560)) * _e1249) * (1f - (0.75f * max(max(max(_e568, (-0.6f * _e585)), _e594), 0f))))))), _e658.xyz, vec3(_e1265));
let _e1268 = (*p_8)[1u];
phi_6595_ = _e1267;
if (_e1268 > -0.09f) {
let _e1270 = (*p_8)[1u];
let _e1271 = (_e1270 + 0.09f);
let _e1273 = given.uDrone;
let _e1276 = krThin;
let _e1277 = ((0.0125f + (0.0015f * _e1273)) * _e1276);
phi_6539_ = _e1267;
phi_6535_ = 0i;
loop {
let _e1282 = phi_6539_;
let _e1284 = phi_6535_;
local_12 = _e1282;
if (_e1284 < 2i) {
let _e1286 = (_e1284 == 0i);
if _e1286 {
let _e1287 = (*p_8);
phi_6536_ = (_e1287 + ((_e1100 * 0.9f) * vec2(clamp((_e1271 * 8f), 0f, 1f))));
} else {
let _e1294 = (*p_8);
phi_6536_ = _e1294;
}
let _e1296 = phi_6536_;
q_7 = _e1296;
let _e1298 = q_7[1u];
let _e1299 = (_e1298 + 0.09f);
let _e1302 = given.uTime;
let _e1304 = ((_e1299 * 7f) + (_e1302 * 0.13f));
let _e1310 = given.uMic;
let _e1318 = (((_e1230 + 0.12f) + ((0.3f * _e1299) * _e1299)) + (((0.05f + (0.03f * _e1310)) * sin(_e1304)) * clamp((_e1299 * 5f), 0f, 1f)));
let _e1322 = ((0.6f * _e1299) + (0.35f * cos(_e1304)));
let _e1325 = inverseSqrt((1f + (_e1322 * _e1322)));
let _e1327 = (0.004f + (0.0075f * exp(((-0.09f - _e1270) * 1.3f))));
let _e1329 = q_7[0u];
if ((abs((_e1318 - _e1329)) * _e1325) > 0.06f) {
phi_6597_ = _e1282;
continue;
}
if _e1286 {
let _e1334 = q_7[0u];
let _e1337 = q_7[1u];
param_298 = 0.02f;
param_299 = 0f;
param_300 = ((abs((((_e1318 - _e1334) * _e1325) - (_e1327 * sin((86.07103f * _e1337))))) * 0.8f) - (0.4f * _e1277));
let _e1346 = krS_f((&param_298), (&param_299), (&param_300));
phi_6597_ = (_e1282 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.5f, 0.46f), vec3(((0.7f * _e1346) * clamp((_e1271 * 8f), 0f, 1f)))));
continue;
}
let _e1354 = q_7[0u];
let _e1357 = q_7[1u];
param_301 = _e1357;
param_302 = ((_e1318 - _e1354) * _e1325);
param_303 = _e1327;
param_304 = 86.07103f;
let _e1358 = krCrimp_f((&param_301), (&param_302), (&param_303), (&param_304));
w_3 = _e1358;
let _e1360 = w_3[1u];
phi_6598_ = _e1282;
if (abs(_e1360) < (_e1277 + 0.01f)) {
let _e1367 = (*p_8)[0u];
param_305 = vec2<f32>(fract((_e1227 - (_e1271 * 0.5f))), clamp(((_e1367 + 0.84f) * 0.5952381f), 0.02f, 0.98f));
let _e1372 = piece_f((&param_305));
let _e1377 = w_3[0u];
let _e1386 = w_3[0u];
let _e1387 = (_e1386 * 6.849315f);
param_306 = 0.8f;
param_307 = floor((_e1387 - (floor((_e1387 / 10f)) * 10f)));
param_308 = 2f;
let _e1393 = krWool_f((&param_306), (&param_307), (&param_308));
param_309 = _e1393;
param_310 = _e1372;
param_311 = 0.7f;
let _e1394 = krDyed_f((&param_309), (&param_310), (&param_311));
let _e1397 = given.uKind[3i];
let _e1401 = given.uPhrase;
let _e1407 = given.uKind[4i];
let _e1411 = given.uHits;
param_312 = ((_e1271 - (0.65f * (1f - _e1411))) * 8.333334f);
let _e1416 = krBump_f((&param_312));
param_313 = vec3<f32>(_e1358.x, _e1358.y, ((1.5707964f - atan(_e1322)) + atan(((_e1327 * 86.07103f) * cos((86.07103f * _e1377))))));
param_314 = _e1277;
param_315 = mix(mix(_e1394, ((_e1397 * 0.8f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3((0.6f * _e1401))), ((_e1407 * 0.7f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((_e1411 * _e1416)));
let _e1420 = krShadeStrand_f((&param_313), (&param_314), (&param_315), (&param_316));
let _e1421 = param_316;
let _e1422 = cloth[3u];
param_317 = 0.16f;
param_318 = 0.12f;
param_319 = _e1271;
let _e1423 = krS_f((&param_317), (&param_318), (&param_319));
phi_6598_ = mix(_e1282, _e1420, vec3((_e1421 * (1f - (_e1422 * _e1423)))));
}
let _e1430 = phi_6598_;
phi_6597_ = _e1430;
continue;
} else {
break;
}
continuing {
let _e1432 = phi_6597_;
phi_6539_ = _e1432;
phi_6535_ = (_e1284 + 1i);
}
}
let _e1487 = local_12;
phi_6595_ = _e1487;
}
let _e1435 = phi_6595_;
phi_6591_ = _e1435;
}
let _e1437 = phi_6591_;
return _e1437;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_320: f32;
var phi_6599_: f32;
let _e419 = given.uStand[0u];
param_320 = _e419;
let _e420 = rot_f((&param_320));
let _e421 = (*p_9);
(*p_9) = (_e420 * _e421);
let _e425 = given.uBend[0u];
if (_e425 > 1.5f) {
let _e427 = (6.2831855f / _e425);
let _e428 = (*p_9);
let _e429 = length(_e428);
if (_e429 > 0.00001f) {
let _e432 = (*p_9)[1u];
let _e434 = (*p_9)[0u];
phi_6599_ = atan2(_e432, _e434);
} else {
phi_6599_ = 0f;
}
let _e437 = phi_6599_;
let _e444 = abs(((_e437 - (floor((_e437 / _e427)) * _e427)) - (3.1415927f / _e425)));
(*p_9) = (vec2<f32>(cos(_e444), sin(_e444)) * _e429);
}
let _e451 = given.uBend[1u];
let _e453 = (*p_9);
let _e454 = (*p_9);
let _e459 = (*p_9);
(*p_9) = (_e459 * max(0.2f, (1f + ((0.55f * _e451) * dot(_e453, _e454)))));
let _e463 = given.uBend[2u];
let _e466 = (*p_9)[1u];
let _e469 = given.uTime;
let _e473 = (*p_9)[1u];
let _e481 = (*p_9)[0u];
let _e486 = (*p_9)[0u];
let _e495 = (*p_9);
(*p_9) = (_e495 + (vec2<f32>((sin(((_e466 * 9f) + (_e469 * 0.53f))) + (0.6f * sin(((_e473 * 21f) - (_e469 * 0.71f))))), (sin(((_e481 * 8f) - (_e469 * 0.47f))) + (0.6f * sin(((_e486 * 19f) + (_e469 * 0.67f)))))) * (0.02f * _e463)));
let _e497 = (*p_9);
let _e500 = given.uStand[3u];
let _e504 = given.uStand;
return ((_e497 / vec2(_e500)) + _e504.yz);
}
fn main_1() {
var param_321: vec2<f32>;
var param_322: vec2<f32>;
var param_323: vec3<f32>;
var param_324: vec2<f32>;
var param_325: vec3<f32>;
var param_326: f32;
var param_327: vec3<f32>;
var param_328: vec2<f32>;
var phi_5869_: vec2<f32>;
var phi_5870_: vec3<f32>;
krSun = vec3<f32>(-0.52f, 0.6f, 0.607f);
krTR = 9f;
krThin = 1f;
krReach = 0f;
krRight = 0.56f;
let _e424 = gl_FragCoord_1[0u];
let _e427 = given.uRes[1u];
let _e429 = gl_FragCoord_1[1u];
let _e431 = gl_FragCoord_1;
let _e436 = vec4<f32>(_e424, (_e427 - _e429), _e431.z, _e431.w).xy;
let _e438 = given.uRes;
let _e442 = ((_e436 - (_e438 * 0.5f)) / vec2(_e427));
let _e444 = given.uSize;
let _e447 = (_e442 / vec2((0.5f + _e444)));
let _e449 = given.uWorld;
let _e450 = (_e449 > 0.5f);
phi_5869_ = _e447;
if _e450 {
param_321 = _e447;
let _e451 = worldStand_f((&param_321));
phi_5869_ = _e451;
}
let _e453 = phi_5869_;
param_322 = _e453;
let _e454 = render_f((&param_322));
let _e455 = max(_e454, vec3<f32>(0f, 0f, 0f));
phi_5870_ = _e455;
if _e450 {
param_323 = _e455;
param_324 = _e442;
let _e456 = worldColour_f((&param_323), (&param_324));
phi_5870_ = _e456;
}
let _e458 = phi_5870_;
param_325 = _e458;
let _e460 = given.uHue;
param_326 = _e460;
let _e461 = hueShift_f((&param_325), (&param_326));
param_327 = _e461;
let _e462 = grade_f((&param_327));
let _e464 = given.uTime;
param_328 = (_e436 + vec2((fract(_e464) * 91.7f)));
let _e469 = hash21_f((&param_328));
let _e474 = clamp((_e462 + vec3(((_e469 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e474.x, _e474.y, _e474.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
