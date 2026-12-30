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
var<private> gsHor: f32;
var<private> gsVx: f32;
var<private> gsC: f32;
var<private> gsK: f32;
var<private> gsGap: f32;
var<private> gsBay: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> gsIn: f32;
var<private> gsWh: f32;
var<private> gsCell: vec2<f32>;
var<private> gsD: f32;
var<private> gsE: f32;
var<private> gsF: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e454 = (*p);
(*p) = fract((_e454 * vec2<f32>(105.354f, 406.228f)));
let _e457 = (*p);
let _e458 = (*p);
let _e461 = (*p);
(*p) = (_e461 + vec2(dot(_e457, (_e458 + vec2<f32>(47.04f, 47.04f)))));
let _e465 = (*p)[0u];
let _e467 = (*p)[1u];
return fract((_e465 * _e467));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e454 = (*c);
let _e462 = (*c)[2u];
let _e466 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e454.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e466)) * _e462);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e456 = (*c_1);
let _e461 = (*c_1);
let _e467 = (*c_1)[2u];
let _e469 = (*c_1)[1u];
let _e472 = mix(vec4<f32>(_e456.z, _e456.y, -1f, 0.6666667f), vec4<f32>(_e461.y, _e461.z, 0f, -0.33333334f), vec4(step(_e467, _e469)));
q = _e472;
let _e475 = (*c_1)[0u];
let _e480 = (*c_1)[0u];
let _e485 = q[0u];
let _e486 = (*c_1)[0u];
r = mix(vec4<f32>(_e472.x, _e472.y, _e472.w, _e475), vec4<f32>(_e480, _e472.y, _e472.z, _e472.x), vec4(step(_e485, _e486)));
let _e491 = r[0u];
let _e493 = r[3u];
let _e495 = r[1u];
let _e497 = (_e491 - min(_e493, _e495));
let _e499 = r[2u];
let _e500 = r[3u];
let _e501 = r[1u];
let _e508 = r[0u];
let _e511 = r[0u];
return vec3<f32>(abs((_e499 + ((_e500 - _e501) / ((6f * _e497) + 0.000001f)))), (_e497 / (_e508 + 0.000001f)), _e511);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6119_: bool;
let _e458 = given.uCalm;
let _e459 = (_e458 <= 0f);
phi_6119_ = _e459;
if _e459 {
let _e461 = given.uPull;
phi_6119_ = (_e461 <= 0f);
}
let _e464 = phi_6119_;
if _e464 {
let _e465 = (*c_2);
return _e465;
}
let _e466 = (*c_2);
param = _e466;
let _e467 = gradeToHsv_f((&param));
h = _e467;
let _e469 = given.uArcMid;
let _e471 = given.uArcWide;
let _e473 = h[0u];
let _e481 = h[1u];
let _e484 = h[2u];
param_1 = vec3<f32>(fract((_e469 + (_e471 * sin((6.2831855f * (_e473 - 0.32f)))))), (_e481 * 0.9f), _e484);
let _e486 = gradeToRgb_f((&param_1));
let _e487 = (*c_2);
let _e489 = given.uPull;
(*c_2) = mix(_e487, _e486, vec3(_e489));
let _e492 = (*c_2);
let _e494 = (*c_2);
(*c_2) = mix(_e494, vec3(dot(_e492, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e458));
let _e498 = min(_e458, 0.5f);
let _e499 = (*c_2);
return ((_e499 * (1f - (0.2f * _e498))) + vec3((0.024f * _e498)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e455 = (*turn);
let _e456 = (_e455 * 6.2831855f);
let _e457 = cos(_e456);
let _e458 = (*c_3);
let _e460 = (*c_3);
let _e465 = (*c_3);
return (((_e458 * _e457) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e460) * sin(_e456))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e465)) * (1f - _e457)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e454 = (*c_4);
return dot(_e454, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6525_: f32;
var phi_6526_: vec3<f32>;
var phi_6527_: f32;
let _e458 = (*c_5);
let _e462 = given.uTouch[0u];
(*c_5) = (min(_e458, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e462)));
let _e466 = (*c_5);
let _e469 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e466, vec3((1f + (select(1.1f, 0.7f, (_e469 < 0f)) * _e469)))), vec3<f32>(0f, 0f, 0f));
let _e477 = (*c_5);
param_2 = _e477;
let _e478 = worldLight_f((&param_2));
let _e481 = given.uTouch[3u];
phi_6525_ = _e478;
if (_e481 > 0f) {
let _e483 = (*c_5);
(*c_5) = max((_e483 + vec3((_e481 * (1f - (2f * min(_e478, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e491 = (*c_5);
param_3 = _e491;
let _e492 = worldLight_f((&param_3));
phi_6525_ = _e492;
}
let _e494 = phi_6525_;
let _e496 = given.uToned;
if (_e496 > 0f) {
let _e498 = clamp(_e494, 0f, 1f);
if (_e498 < 0.5f) {
let _e502 = given.uTones[0i];
let _e505 = given.uTones[1i];
phi_6526_ = mix(_e502, _e505, vec3(smoothstep(0f, 0.5f, _e498)));
} else {
let _e511 = given.uTones[1i];
let _e514 = given.uTones[2i];
phi_6526_ = mix(_e511, _e514, vec3(smoothstep(0.5f, 1f, _e498)));
}
let _e519 = phi_6526_;
let _e520 = (*c_5);
(*c_5) = mix(_e520, _e519, vec3(_e496));
}
let _e523 = (*c_5);
param_4 = _e523;
let _e524 = worldLight_f((&param_4));
let _e526 = (*c_5);
let _e529 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e524), _e526, vec3((1f + (select(1.2f, 1f, (_e529 < 0f)) * _e529)))), vec3<f32>(0f, 0f, 0f));
let _e539 = given.uMist[3u];
if (_e539 > 0f) {
let _e542 = (*p_1)[1u];
let _e544 = clamp((0.5f + _e542), 0f, 1f);
let _e546 = given.uMistFrom;
if (_e546 < 0f) {
phi_6527_ = mix(1f, (1f - _e544), -(_e546));
} else {
phi_6527_ = mix(1f, _e544, _e546);
}
let _e553 = phi_6527_;
let _e554 = (*c_5);
let _e556 = given.uMist;
(*c_5) = mix(_e554, _e556.xyz, vec3(clamp((_e539 * mix(1f, (1.4f * _e553), abs(_e546))), 0f, 1f)));
}
let _e565 = (*c_5);
let _e567 = given.uEdge;
let _e568 = (*p_1);
return (_e565 * (1f - (_e567 * smoothstep(0.3f, 1.05f, length((_e568 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e454 = (*light);
(*light) = max(_e454, vec3<f32>(0f, 0f, 0f));
let _e456 = (*light);
let _e457 = (*light);
let _e461 = (*light);
(*light) = ((_e456 * (vec3<f32>(1f, 1f, 1f) + (_e457 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e461));
let _e464 = (*light);
return pow(_e464, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e456 = (*p_2);
param_5 = _e456;
let _e457 = hash21_f((&param_5));
let _e458 = (*p_2);
param_6 = ((_e458 + vec2(_e457)) + vec2<f32>(17.3f, 17.3f));
let _e462 = hash21_f((&param_6));
return vec2<f32>(_e457, _e462);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e454 = (*a);
let _e455 = cos(_e454);
let _e456 = (*a);
let _e457 = sin(_e456);
return mat2x2<f32>(vec2<f32>(_e455, -(_e457)), vec2<f32>(_e457, _e455));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e459 = (*p_3);
let _e460 = floor(_e459);
let _e461 = (*p_3);
let _e462 = fract(_e461);
f = ((_e462 * _e462) * (vec2<f32>(3f, 3f) - (_e462 * 2f)));
param_7 = _e460;
let _e467 = hash21_f((&param_7));
param_8 = (_e460 + vec2<f32>(1f, 0f));
let _e469 = hash21_f((&param_8));
let _e471 = f[0u];
param_9 = (_e460 + vec2<f32>(0f, 1f));
let _e474 = hash21_f((&param_9));
param_10 = (_e460 + vec2<f32>(1f, 1f));
let _e476 = hash21_f((&param_10));
let _e477 = f[0u];
let _e480 = f[1u];
return mix(mix(_e467, _e469, _e471), mix(_e474, _e476, _e477), _e480);
}
fn gsS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e456 = (*x);
let _e457 = (*a_1);
let _e459 = (*b);
let _e460 = (*a_1);
(*x) = clamp(((_e456 - _e457) / (_e459 - _e460)), 0f, 1f);
let _e464 = (*x);
let _e465 = (*x);
let _e467 = (*x);
return ((_e464 * _e465) * (3f - (2f * _e467)));
}
fn gsSplash_f(v: ptr<function, vec2<f32>>, t: ptr<function, f32>, reach: ptr<function, f32>, tall: ptr<function, f32>, g: ptr<function, f32>) -> f32 {
var w: vec2<f32>;
var param_11: vec2<f32>;
var phi_6491_: f32;
var phi_6490_: i32;
var local: f32;
var local_1: f32;
let _e460 = (*v);
let _e461 = (*g);
let _e462 = (*t);
let _e464 = (*t);
let _e468 = (*tall);
let _e470 = ((_e460 + vec2<f32>(0f, ((_e461 * _e462) * _e464))) / vec2<f32>(1f, _e468));
w = _e470;
let _e472 = (length(_e470) + 0.0001f);
let _e474 = w[1u];
let _e476 = w[0u];
phi_6491_ = 0f;
phi_6490_ = 0i;
loop {
let _e481 = phi_6491_;
let _e483 = phi_6490_;
local = _e481;
if (_e483 < 4i) {
let _e485 = f32(_e483);
let _e487 = (23f + (14f * _e485));
let _e490 = (((atan2(_e474, (_e476 + 0.00001f)) * 0.15915494f) * _e487) + (_e485 * 0.37f));
let _e491 = floor(_e490);
param_11 = vec2<f32>((_e491 - (floor((_e491 / _e487)) * _e487)), ((_e485 * 7f) + 1f));
let _e499 = hash21_f((&param_11));
let _e501 = fract((_e499 * 73f));
let _e502 = (*reach);
let _e507 = (*t);
let _e509 = (*t);
let _e514 = given.uRes[1u];
let _e518 = ((0.9f / _e514) + ((0.0011f * _e501) * _e501));
let _e528 = (vec2<f32>(((((((_e490 - _e491) - 0.3f) - (0.4f * _e501)) * 6.2831855f) * _e472) / _e487), (_e472 - (((_e502 * (0.1f + ((0.9f * _e499) * _e499))) * _e507) * (2f - _e509)))) * vec2<f32>(1f, 0.8f));
local_1 = (_e481 + (exp((-(dot(_e528, _e528)) / (_e518 * _e518))) * (0.4f + _e501)));
continue;
} else {
break;
}
continuing {
let _e542 = local_1;
phi_6491_ = _e542;
phi_6490_ = (_e483 + 1i);
}
}
let _e539 = local;
return _e539;
}
fn gsGlow_f(i: ptr<function, f32>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_6298_: vec3<f32>;
var phi_6299_: vec3<f32>;
let _e455 = (*i);
(*i) = max(_e455, 0f);
let _e457 = (*i);
let _e458 = (*i);
let _e460 = (*i);
let _e462 = ((_e457 * _e458) / (0.6f + _e460));
let _e463 = (*i);
let _e465 = (*tint);
let _e468 = given.uTone;
let _e473 = (*tint);
let _e477 = (*i);
let _e482 = ((((vec3<f32>(0.006f, 0.1f, 0.46f) * _e463) * _e465) + ((vec3<f32>(0.02f, (0.5f + (0.12f * _e468)), 0.62f) * _e462) * mix(vec3<f32>(1f, 1f, 1f), _e473, vec3<f32>(0.5f, 0.5f, 0.5f)))) + (vec3<f32>(0.3f, 0.24f, 0.12f) * (_e462 * max((_e477 - 0.9f), 0f))));
let _e483 = gsIn;
phi_6298_ = _e482;
if (_e483 > 0f) {
let _e485 = (*tint);
let _e486 = (*tint);
let _e488 = (*i);
let _e493 = (*tint);
let _e497 = gsIn;
phi_6298_ = mix(_e482, (((_e485 * _e486) * ((0.16f * _e488) + (0.4f * _e462))) + (_e493 * (0.2f * _e462))), vec3(_e497));
}
let _e501 = phi_6298_;
let _e502 = gsWh;
phi_6299_ = _e501;
if (_e502 > 0f) {
let _e504 = (*i);
let _e509 = gsWh;
phi_6299_ = mix(_e501, (vec3<f32>(0.5f, 0.54f, 0.56f) * ((0.12f * _e504) + (0.75f * _e462))), vec3(_e509));
}
let _e513 = phi_6299_;
return _e513;
}
fn gsAt_f() -> f32 {
let _e454 = given.uTime;
return (0.42f * sin(((_e454 * 0.07f) + 2.5f)));
}
fn gsHoles_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_12: vec2<f32>;
var phi_6306_: f32;
var phi_6305_: f32;
var phi_6304_: i32;
var phi_6310_: f32;
var phi_6309_: f32;
var phi_6307_: i32;
var phi_6314_: f32;
var phi_6313_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e455 = (*q_1);
let _e456 = floor(_e455);
let _e457 = (*q_1);
phi_6306_ = 2f;
phi_6305_ = 2f;
phi_6304_ = -1i;
loop {
let _e460 = phi_6306_;
let _e462 = phi_6305_;
let _e464 = phi_6304_;
local_2 = _e462;
local_3 = _e460;
if (_e464 <= 1i) {
phi_6310_ = _e462;
phi_6309_ = _e460;
phi_6307_ = -1i;
loop {
let _e467 = phi_6310_;
let _e469 = phi_6309_;
let _e471 = phi_6307_;
local_4 = _e469;
local_5 = _e467;
if (_e471 <= 1i) {
let _e475 = vec2<f32>(f32(_e471), f32(_e464));
let _e476 = (_e456 + _e475);
param_12 = _e476;
let _e477 = hash21_f((&param_12));
let _e484 = (((_e475 + vec2<f32>(0.15f, 0.15f)) + (vec2<f32>(_e477, fract((_e477 * 91.7f))) * 0.7f)) - (_e457 - _e456));
let _e485 = dot(_e484, _e484);
if (_e485 < _e469) {
gsCell = _e476;
phi_6314_ = _e469;
phi_6313_ = _e485;
} else {
phi_6314_ = min(_e467, _e485);
phi_6313_ = _e469;
}
let _e489 = phi_6314_;
let _e491 = phi_6313_;
local_6 = _e489;
local_7 = _e491;
continue;
} else {
break;
}
continuing {
let _e510 = local_6;
phi_6310_ = _e510;
let _e513 = local_7;
phi_6309_ = _e513;
phi_6307_ = (_e471 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e503 = local_4;
phi_6306_ = _e503;
let _e506 = local_5;
phi_6305_ = _e506;
phi_6304_ = (_e464 + 1i);
}
}
let _e495 = local_2;
let _e498 = local_3;
return (sqrt(_e495) - sqrt(_e498));
}
fn gsFoam_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, q_2: ptr<function, vec2<f32>>, more: ptr<function, f32>) -> f32 {
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: vec2<f32>;
var phi_6315_: f32;
let _e471 = given.uOwn[4i];
if (_e471 > 0f) {
let _e473 = (*q_2);
param_13 = (_e473 * (1f - (0.5f * _e471)));
let _e477 = gsHoles_f((&param_13));
let _e478 = (*more);
let _e479 = (_e477 + _e478);
let _e480 = (*a_2);
param_14 = _e480;
let _e481 = (*b_1);
param_15 = _e481;
param_16 = _e479;
let _e482 = gsS_f((&param_14), (&param_15), (&param_16));
param_17 = 0.04f;
param_18 = 0.2f;
param_19 = _e479;
let _e483 = gsS_f((&param_17), (&param_18), (&param_19));
let _e484 = (*b_1);
return mix(_e482, ((_e483 * clamp((_e484 * 5f), 0f, 1f)) * 1.2f), _e471);
}
let _e490 = (*q_2);
param_20 = _e490;
let _e491 = gsHoles_f((&param_20));
let _e492 = (*more);
let _e494 = (*a_2);
param_21 = _e494;
let _e495 = (*b_1);
param_22 = _e495;
param_23 = (_e491 + _e492);
let _e496 = gsS_f((&param_21), (&param_22), (&param_23));
if (_e471 < 0f) {
let _e498 = (*b_1);
let _e502 = (*q_2);
param_24 = (_e502 * 1.7f);
let _e504 = noise_f((&param_24));
phi_6315_ = mix(_e496, (clamp(((_e498 * 4.5f) - 0.1f), 0f, 1f) * (0.75f + (0.5f * _e504))), -(_e471));
} else {
phi_6315_ = _e496;
}
let _e511 = phi_6315_;
return _e511;
}
fn gsFloes_f(c_6: ptr<function, vec3<f32>>, q_3: ptr<function, vec2<f32>>, on: ptr<function, f32>, life: ptr<function, f32>, tint_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
let _e476 = (*q_3);
param_25 = (_e476 * 2.3f);
let _e478 = noise_f((&param_25));
let _e479 = (*q_3);
param_26 = ((_e479 * 2.3f) + vec2<f32>(8f, 8f));
let _e482 = noise_f((&param_26));
let _e486 = (*q_3);
(*q_3) = (_e486 + ((vec2<f32>(_e478, _e482) - vec2<f32>(0.5f, 0.5f)) * 0.5f));
let _e488 = (*q_3);
param_27 = _e488;
let _e489 = gsHoles_f((&param_27));
let _e490 = (*q_3);
param_28 = (_e490 * 7f);
let _e492 = noise_f((&param_28));
let _e494 = (*q_3);
param_29 = (_e494 * 19f);
let _e496 = noise_f((&param_29));
let _e498 = ((_e492 * 0.6f) + (_e496 * 0.4f));
param_30 = 0.6f;
let _e499 = rot_f((&param_30));
let _e500 = gsCell;
param_31 = (((_e499 * _e500) * 0.37f) + vec2<f32>(2f, 2f));
let _e504 = noise_f((&param_31));
param_32 = 0.35f;
param_33 = 0.5f;
param_34 = _e504;
let _e505 = gsS_f((&param_32), (&param_33), (&param_34));
let _e506 = gsF;
param_35 = 0.25f;
param_36 = 0.05f;
param_37 = _e489;
let _e510 = gsS_f((&param_35), (&param_36), (&param_37));
let _e514 = (*life);
param_38 = (_e514 * 0.5f);
let _e516 = (*tint_1);
param_39 = _e516;
let _e517 = gsGlow_f((&param_38), (&param_39));
let _e522 = (((vec3<f32>(0.0078f, 0.0138f, 0.0188f) * _e506) * ((0.6f + (0.5f * _e498)) + (0.5f * _e510))) + (_e517 * exp((_e489 * -9f))));
let _e523 = (*tint_1);
let _e525 = (*tint_1);
let _e528 = gsD;
let _e529 = (*life);
let _e535 = (*c_6);
let _e536 = (*on);
let _e540 = given.uOwn[4i];
let _e544 = (*on);
param_40 = 0.03f;
param_41 = 0.1f;
param_42 = ((_e489 + (0.05f * _e498)) - 0.02f);
let _e550 = gsS_f((&param_40), (&param_41), (&param_42));
return mix((_e535 * (1f - ((0.5f * _e536) * _e540))), mix(_e522, (((_e522 * _e523) * _e525) * 1.15f), vec3(clamp(((_e528 * _e529) * 0.9f), 0f, 1f))), vec3((((_e540 * _e544) * _e505) * _e550)));
}
fn gsDust_f(p_4: ptr<function, vec2<f32>>, n: ptr<function, f32>, many: ptr<function, f32>) -> f32 {
var param_43: f32;
var h_1: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var phi_6493_: f32;
var phi_6492_: i32;
var local_8: f32;
var local_9: f32;
phi_6493_ = 0f;
phi_6492_ = 0i;
loop {
let _e463 = phi_6493_;
let _e465 = phi_6492_;
local_8 = _e463;
if (_e465 < 2i) {
let _e467 = f32(_e465);
param_43 = (0.6f + _e467);
let _e469 = rot_f((&param_43));
let _e470 = (*p_4);
let _e472 = (*n);
let _e476 = (((_e469 * _e470) * _e472) + vec2((_e467 * 17f)));
let _e477 = floor(_e476);
param_44 = (_e477 - (floor((_e477 / vec2<f32>(1009f, 1009f))) * vec2<f32>(1009f, 1009f)));
let _e482 = hash22_f((&param_44));
h_1 = _e482;
let _e487 = (*n);
let _e489 = (((fract(_e476) - vec2<f32>(0.2f, 0.2f)) - (_e482 * 0.6f)) / vec2(_e487));
let _e491 = h_1[0u];
let _e493 = fract((_e491 * 71f));
let _e496 = given.uRes[1u];
let _e502 = ((0.6f / _e496) + ((((0.0017f * _e493) * _e493) * _e493) * _e493));
let _e504 = given.uTime;
let _e505 = h_1[0u];
let _e510 = h_1[1u];
let _e515 = (0.5f + (0.5f * sin(((_e504 * (0.5f + (1.5f * _e505))) + (_e510 * 80f)))));
let _e516 = (*many);
let _e517 = h_1[1u];
param_45 = 0f;
param_46 = 0.1f;
param_47 = (_e516 - fract((_e517 * 19f)));
let _e521 = gsS_f((&param_45), (&param_46), (&param_47));
let _e534 = (*n);
(*n) = (_e534 * 1.7f);
local_9 = (_e463 + (((_e521 * exp((-(dot(_e489, _e489)) / (_e502 * _e502)))) * (0.25f + (_e515 * _e515))) * (0.4f + _e493)));
continue;
} else {
break;
}
continuing {
let _e541 = local_9;
phi_6493_ = _e541;
phi_6492_ = (_e465 + 1i);
}
}
let _e538 = local_8;
return _e538;
}
fn gsTo_f(k: ptr<function, i32>) -> vec3<f32> {
let _e454 = (*k);
let _e457 = given.uKind[_e454];
let _e458 = (*k);
let _e461 = given.uKind[_e458];
return (_e457 * _e461);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_413_: bool;
var phi_420_: bool;
var phi_427_: bool;
let _e455 = (*uv)[0u];
let _e456 = (_e455 < 0f);
phi_413_ = _e456;
if !(_e456) {
let _e458 = (*uv)[0u];
phi_413_ = (_e458 > 1f);
}
let _e461 = phi_413_;
phi_420_ = _e461;
if !(_e461) {
let _e464 = (*uv)[1u];
phi_420_ = (_e464 < 0f);
}
let _e467 = phi_420_;
phi_427_ = _e467;
if !(_e467) {
let _e470 = (*uv)[1u];
phi_427_ = (_e470 > 1f);
}
let _e473 = phi_427_;
if _e473 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e474 = (*uv);
let _e475 = textureSample(uMapT, uMapS, _e474);
return _e475;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e454 = (*x_1);
let _e456 = (clamp(_e454, 0f, 1f) * 15f);
let _e458 = i32(floor(_e456));
let _e461 = given.uBands[_e458];
let _e466 = given.uBands[min((_e458 + 1i), 15i)];
return mix(_e461, _e466, fract(_e456));
}
fn gsKind_f(k_1: ptr<function, i32>) -> f32 {
var phi_6295_: f32;
var phi_6296_: f32;
var phi_6297_: f32;
let _e454 = (*k_1);
if (_e454 == 0i) {
let _e457 = given.uDrone;
phi_6297_ = _e457;
} else {
let _e458 = (*k_1);
if (_e458 == 1i) {
let _e461 = given.uPad;
phi_6296_ = _e461;
} else {
let _e462 = (*k_1);
if (_e462 == 2i) {
let _e465 = given.uTexture;
phi_6295_ = _e465;
} else {
let _e467 = given.uPhrase;
phi_6295_ = _e467;
}
let _e469 = phi_6295_;
phi_6296_ = _e469;
}
let _e471 = phi_6296_;
phi_6297_ = _e471;
}
let _e473 = phi_6297_;
return _e473;
}
fn gsLife_f(x_2: ptr<function, f32>, place: ptr<function, vec2<f32>>, tint_2: ptr<function, vec3<f32>>) -> f32 {
var param_48: i32;
var param_49: f32;
var pc: vec4<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var phi_6303_: f32;
var phi_6302_: f32;
var phi_6301_: vec3<f32>;
var phi_6300_: i32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
phi_6303_ = 0f;
phi_6302_ = 0.4f;
phi_6301_ = vec3<f32>(0.4f, 0.4f, 0.4f);
phi_6300_ = 0i;
loop {
let _e464 = phi_6303_;
let _e466 = phi_6302_;
let _e468 = phi_6301_;
let _e470 = phi_6300_;
local_10 = _e466;
local_11 = _e466;
local_12 = _e466;
local_13 = _e468;
local_14 = _e464;
if (_e470 < 4i) {
let _e472 = f32(_e470);
let _e476 = given.uTime;
let _e483 = (*x_2);
let _e484 = (_e483 - ((-0.6f + (0.4f * _e472)) + (0.08f * sin(((_e476 * 0.05f) + (_e472 * 2.1f))))));
param_48 = _e470;
let _e486 = gsKind_f((&param_48));
let _e490 = (_e486 * exp(((_e484 * -4f) * (_e484 * 4f))));
let _e494 = given.uKind[_e470];
let _e499 = given.uKind[_e470][0u];
let _e503 = given.uKind[_e470][1u];
let _e507 = given.uKind[_e470][2u];
local_15 = (_e464 + _e490);
local_16 = (_e466 + _e490);
local_17 = (_e468 + ((_e494 * _e490) / vec3(max(max(_e499, max(_e503, _e507)), 0.1f))));
continue;
} else {
break;
}
continuing {
let _e571 = local_15;
phi_6303_ = _e571;
let _e574 = local_16;
phi_6302_ = _e574;
let _e577 = local_17;
phi_6301_ = _e577;
phi_6300_ = (_e470 + 1i);
}
}
let _e517 = local_10;
let _e519 = local_11;
let _e521 = local_12;
let _e524 = local_13;
let _e527 = gsIn;
(*tint_2) = mix(vec3<f32>(1f, 1f, 1f), ((_e524 / vec3<f32>(_e517, _e519, _e521)) * 1.25f), vec3((0.45f + (0.5f * _e527))));
let _e532 = (*x_2);
param_49 = clamp(((_e532 * 0.58823526f) + 0.5f), 0f, 1f);
let _e536 = band_f((&param_49));
let _e538 = (*place)[0u];
let _e542 = (*place)[1u];
param_50 = vec2<f32>(((_e538 * 0.56179774f) + 0.5f), _e542);
let _e544 = piece_f((&param_50));
pc = _e544;
let _e546 = given.uEnergy;
let _e550 = local_14;
let _e555 = pc[3u];
let _e557 = (*place)[0u];
param_51 = 0.89f;
param_52 = 0.7f;
param_53 = abs(_e557);
let _e559 = gsS_f((&param_51), (&param_52), (&param_53));
let _e562 = ((0.4f + (1.3f * _e546)) * (((0.75f * _e550) + (0.45f * _e536)) + ((0.5f * _e555) * _e559)));
return (0.05f + (1.6f * (1f - exp((_e562 * -0.72f)))));
}
fn gsGrain_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var i_1: vec2<f32>;
var f_1: vec2<f32>;
var j: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
let _e461 = (*p_5);
let _e462 = floor(_e461);
let _e463 = (*p_5);
let _e464 = (_e463 - _e462);
let _e465 = (_e462 + vec2<f32>(1f, 1f));
let _e469 = (_e465 - (floor((_e465 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f)));
j = _e469;
f_1 = ((_e464 * _e464) * (vec2<f32>(3f, 3f) - (_e464 * 2f)));
let _e477 = (_e462 - (floor((_e462 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f)));
i_1 = _e477;
param_54 = _e477;
let _e478 = hash21_f((&param_54));
let _e480 = j[0u];
let _e482 = i_1[1u];
param_55 = vec2<f32>(_e480, _e482);
let _e484 = hash21_f((&param_55));
let _e486 = f_1[0u];
let _e489 = i_1[0u];
let _e491 = j[1u];
param_56 = vec2<f32>(_e489, _e491);
let _e493 = hash21_f((&param_56));
param_57 = _e469;
let _e494 = hash21_f((&param_57));
let _e495 = f_1[0u];
let _e498 = f_1[1u];
return mix(mix(_e478, _e484, _e486), mix(_e493, _e494, _e495), _e498);
}
fn gsWade_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var q_4: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var q0_: vec2<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: vec3<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: i32;
var param_106: i32;
var param_107: i32;
var param_108: i32;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: f32;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: vec2<f32>;
var param_137: vec3<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: vec3<f32>;
var param_154: f32;
var param_155: vec3<f32>;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: vec3<f32>;
var phi_6494_: vec2<f32>;
var phi_6495_: i32;
var phi_6496_: f32;
var phi_6501_: f32;
var phi_6500_: f32;
var phi_6502_: vec3<f32>;
var phi_6503_: vec3<f32>;
var phi_6504_: vec3<f32>;
var phi_6505_: vec3<f32>;
var phi_6506_: vec3<f32>;
let _e561 = given.uOwn[1i];
let _e563 = exp2((0.7f * _e561));
let _e564 = (0.36f * _e563);
let _e566 = exp2((0.8f * _e561));
let _e567 = (*p_6);
let _e570 = given.uTime;
param_58 = ((_e567 * 3f) + vec2<f32>((_e570 * 0.09f), (_e570 * -0.05f)));
let _e576 = gsGrain_f((&param_58));
let _e577 = (*p_6);
param_59 = (((_e577 * 7f) - vec2<f32>((_e570 * 0.11f), (_e570 * 0.13f))) + vec2<f32>(9f, 9f));
let _e584 = gsGrain_f((&param_59));
let _e586 = (vec2<f32>(_e576, _e584) - vec2<f32>(0.5f, 0.5f));
let _e596 = (*p_6);
let _e597 = (_e596 - vec2<f32>((0.3f * sin((_e570 * 0.06f))), (-0.08f + (0.14f * cos((_e570 * 0.047f))))));
let _e599 = (length(_e597) + 0.001f);
let _e601 = given.uHits;
let _e602 = (1f - _e601);
let _e605 = ((_e599 - (_e602 * 0.3f)) - 0.012f);
let _e606 = (_e605 * 100f);
let _e609 = exp(((_e605 * -100f) * _e606));
let _e611 = (_e597 / vec2(_e599));
param_60 = (((_e611 * 4f) + vec2((_e599 * 9f))) + vec2<f32>(20f, 20f));
let _e617 = noise_f((&param_60));
param_61 = 0.35f;
param_62 = 0.65f;
param_63 = _e617;
let _e618 = gsS_f((&param_61), (&param_62), (&param_63));
let _e627 = given.uTravel;
let _e628 = (_e627 * 0.09f);
let _e633 = given.uOwn[2i];
if (_e633 > 0f) {
let _e636 = (*p_6);
let _e637 = (*p_6);
let _e638 = dot(_e636, _e637);
param_64 = ((5.5f * _e633) * exp((_e638 * -4.5f)));
let _e643 = rot_f((&param_64));
let _e644 = (*p_6);
phi_6494_ = (_e643 * _e644);
} else {
let _e646 = (*p_6);
phi_6494_ = _e646;
}
let _e648 = phi_6494_;
let _e649 = (_e648 - vec2<f32>(0.96f, -0.45f));
q_4 = vec2<f32>(dot(_e649, vec2<f32>(-0.891f, 0.454f)), dot(_e649, vec2<f32>(-0.454f, -0.891f)));
let _e654 = q_4[0u];
param_65 = 0f;
param_66 = 0.5f;
let _e661 = q_4[0u];
param_67 = _e661;
let _e662 = gsS_f((&param_65), (&param_66), (&param_67));
let _e665 = q_4[1u];
q_4[1u] = (_e665 - ((0.07f * sin((((_e654 * 3.4f) + 0.5f) + (_e570 * 0.03f)))) * _e662));
param_68 = 0f;
param_69 = 0.6f;
let _e668 = q_4[0u];
param_70 = _e668;
let _e669 = gsS_f((&param_68), (&param_69), (&param_70));
let _e671 = q_4;
let _e672 = (_e671 + ((_e586 * 0.05f) * _e669));
q_4 = _e672;
q0_ = _e672;
phi_6495_ = 0i;
loop {
let _e674 = phi_6495_;
if (_e674 < 7i) {
let _e676 = f32(_e674);
let _e678 = ((_e676 + fract(_e628)) * _e564);
let _e679 = (_e676 - floor(_e628));
let _e685 = select(-1f, 1f, ((_e679 - (floor((_e679 / 2f)) * 2f)) < 0.5f));
let _e688 = ((0.04f + (0.045f * _e678)) * _e566);
let _e689 = q_4;
let _e695 = (_e689 - vec2<f32>(_e678, ((_e685 * (0.025f + (0.055f * _e678))) * _e566)));
let _e696 = length(_e695);
let _e697 = -(_e696);
param_71 = (_e563 * 2.52f);
param_72 = (_e563 * 2.16f);
param_73 = _e678;
let _e711 = gsS_f((&param_71), (&param_72), (&param_73));
param_74 = -((((((_e685 * 5.2f) * (1f - exp((_e678 * -3.2f)))) * _e711) * exp(((_e697 / _e688) * 0.7f))) * exp(((_e697 * _e696) / ((_e688 * _e688) * 2.6f)))));
let _e719 = rot_f((&param_74));
let _e721 = q_4;
q_4 = ((_e719 * _e695) + (_e721 - _e695));
continue;
} else {
break;
}
continuing {
phi_6495_ = (_e674 + 1i);
}
}
let _e725 = q_4[0u];
let _e726 = max(_e725, 0f);
if (_e633 < 0f) {
phi_6496_ = (_e633 * -0.16f);
} else {
phi_6496_ = 0f;
}
let _e738 = phi_6496_;
let _e740 = q_4[1u];
let _e741 = (_e740 / (((0.006f + ((0.06f * sqrt(_e726)) * _e566)) + ((0.045f * _e726) * _e566)) + _e738));
let _e742 = q_4[0u];
let _e744 = (_e742 - (_e628 * _e564));
let _e746 = (-(_e741) * _e741);
param_75 = -0.03f;
param_76 = 0.06f;
let _e749 = q_4[0u];
param_77 = _e749;
let _e750 = gsS_f((&param_75), (&param_76), (&param_77));
let _e755 = ((exp((_e746 * 0.9f)) * _e750) * exp((_e726 * -0.4f)));
param_78 = vec2<f32>((_e744 * 5f), (_e741 * 5f));
let _e759 = gsGrain_f((&param_78));
param_79 = vec2<f32>((_e744 * 13f), ((_e741 * 15f) + 4f));
let _e765 = gsGrain_f((&param_79));
let _e767 = ((_e759 * 0.55f) + (_e765 * 0.45f));
let _e768 = abs(_e741);
param_80 = 0.35f;
param_81 = 0.8f;
param_82 = _e767;
let _e778 = gsS_f((&param_80), (&param_81), (&param_82));
let _e787 = (*p_6)[0u];
let _e789 = (*p_6)[1u];
param_83 = clamp((_e741 * 0.4f), -0.8f, 0.8f);
param_84 = vec2<f32>(_e787, clamp((0.5f - _e789), 0f, 1f));
let _e793 = gsLife_f((&param_83), (&param_84), (&param_85));
let _e794 = param_85;
let _e796 = given.uCue;
let _e798 = ((1f - _e796) * 2.2f);
let _e800 = q0_[0u];
let _e803 = q0_[0u];
let _e810 = dot(_e597, _e597);
let _e817 = (_e601 * exp(((_e810 * -55f) / (0.35f + (1.5f * _e602)))));
let _e821 = (((_e793 + ((_e796 * exp(((-((_e800 - _e798)) * (_e803 - _e798)) * 9f))) * 1.8f)) + 0.13f) + (1.3f * _e817));
let _e822 = (*p_6);
let _e828 = ((_e822 + (((_e586 * 0.022f) + ((((_e611 * _e606) * _e609) * _e601) * 0.012f)) * 1.5f)) + ((vec2<f32>(-0.891f, 0.454f) * -(_e627)) * 0.012f));
param_86 = (_e828 * 2.1f);
let _e830 = noise_f((&param_86));
param_87 = ((_e828 * 5.3f) + vec2<f32>(3f, 3f));
let _e834 = noise_f((&param_87));
param_88 = (_e828 * 14f);
let _e838 = noise_f((&param_88));
let _e842 = (dot(_e828, vec2<f32>(52f, 71f)) + (((_e830 * 7f) + (_e834 * 3.4f)) + (_e838 * 0.8f)));
param_89 = ((_e828 * 3.1f) + vec2<f32>(20f, 20f));
let _e845 = noise_f((&param_89));
param_90 = 0.25f;
param_91 = 0.7f;
param_92 = _e845;
let _e846 = gsS_f((&param_90), (&param_91), (&param_92));
let _e848 = (0.35f + (0.65f * _e846));
let _e851 = (_e842 + (0.7f * sin(_e842)));
let _e853 = (sin(_e851) * _e848);
let _e855 = (cos(_e851) * _e848);
let _e858 = given.uOwn[5i];
phi_6501_ = _e853;
phi_6500_ = _e855;
if (_e858 > 0f) {
let _e861 = (_e828 * 5f);
param_93 = _e861;
let _e862 = noise_f((&param_93));
param_94 = (_e861 + vec2<f32>(9f, 9f));
let _e864 = noise_f((&param_94));
let _e867 = ((_e828 * 7f) + (vec2<f32>(_e862, _e864) * 0.8f));
param_95 = _e867;
let _e868 = gsHoles_f((&param_95));
param_96 = (_e867 + vec2<f32>(-0.2f, 0.24f));
let _e870 = gsHoles_f((&param_96));
param_97 = 0f;
param_98 = 0.35f;
param_99 = _e868;
let _e871 = gsS_f((&param_97), (&param_98), (&param_99));
param_100 = (_e867 * 0.8f);
let _e875 = noise_f((&param_100));
phi_6501_ = mix(_e853, (((2.2f * _e871) - 1.15f) + (1.3f * (_e875 - 0.4f))), _e858);
phi_6500_ = mix(_e855, clamp(((_e868 - _e870) * 4f), -1f, 1f), _e858);
}
let _e885 = phi_6501_;
let _e887 = phi_6500_;
let _e889 = q0_[1u];
let _e891 = q0_[1u];
let _e893 = q0_[0u];
let _e898 = given.uSpace;
param_101 = -0.35f;
param_102 = 0.2f;
let _e903 = q0_[0u];
param_103 = _e903;
let _e904 = gsS_f((&param_101), (&param_102), (&param_103));
let _e906 = q0_[0u];
let _e907 = max(_e906, 0f);
let _e911 = ((exp(((-(_e889) * _e891) / ((0.02f + (0.05f * max(_e893, 0f))) + (0.03f * _e898)))) * _e904) * exp((_e907 * -0.3f)));
let _e913 = q0_[1u];
let _e920 = given.uRes[1u];
param_104 = ((_e828 * _e920) * 0.35f);
let _e923 = gsGrain_f((&param_104));
let _e926 = (_e923 - 0.5f);
let _e931 = ((vec3<f32>(0.0014f, 0.0046f, 0.0078f) * ((0.8f + (0.42f * _e885)) + (0.6f * _e926))) * (0.5f + _e576));
let _e934 = given.uOwn[0i];
phi_6502_ = _e931;
if (_e934 != 0f) {
param_105 = 2i;
let _e936 = gsTo_f((&param_105));
param_106 = 0i;
let _e944 = gsTo_f((&param_106));
let _e951 = gsD;
let _e954 = gsE;
param_107 = 3i;
let _e955 = gsTo_f((&param_107));
let _e964 = (*p_6);
let _e966 = (*p_6);
let _e968 = dot((_e964 - vec2<f32>(0.7f, 0.5f)), (_e966 - vec2<f32>(0.7f, 0.5f)));
let _e973 = gsE;
param_108 = 1i;
let _e974 = gsTo_f((&param_108));
phi_6502_ = (mix(_e931, (((_e936 * (((0.75f + (0.3f * _e885)) + (0.18f * _e887)) + (0.3f * _e926))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.3f, 0.3f, 0.3f) + _e944), vec3<f32>(0.55f, 0.55f, 0.55f))) * (0.75f + (0.5f * _e576))), vec3(_e951)) + ((((_e955 * _e954) * max(((0.2f + (0.16f * _e885)) + (0.4f * max(_e887, 0f))), 0.04f)) * exp((_e968 * -1.1f))) + (((_e974 * _e973) * 0.05f) * (0.6f + (0.6f * _e885)))));
}
let _e983 = phi_6502_;
phi_6503_ = _e983;
if (_e858 < 0f) {
let _e987 = ((_e828 * 4.2f) + (_e586 * 1.1f));
param_109 = (_e987 + vec2<f32>((_e570 * 0.08f), 0f));
let _e991 = gsGrain_f((&param_109));
let _e994 = abs(((2f * _e991) - 1f));
param_110 = 0.9f;
let _e995 = rot_f((&param_110));
param_111 = (((_e995 * _e987) * 1.3f) - vec2<f32>(0f, (_e570 * 0.1f)));
let _e1001 = gsGrain_f((&param_111));
let _e1004 = abs(((2f * _e1001) - 1f));
let _e1011 = (exp((_e994 * -8f)) + exp((_e1004 * -8f)));
param_112 = (0.16f * _e793);
param_113 = _e794;
let _e1016 = gsGlow_f((&param_112), (&param_113));
phi_6503_ = (_e983 - (((_e983 * ((_e1011 * 1.3f) - 0.4f)) + (((vec3<f32>(0.006f, 0.014f, 0.017f) + _e1016) * _e1011) * _e1011)) * _e858));
}
let _e1024 = phi_6503_;
param_114 = ((_e821 * _e911) * 0.3f);
param_115 = _e794;
let _e1027 = gsGlow_f((&param_114), (&param_115));
let _e1034 = (_e1024 + ((_e1027 * (0.12f + (0.95f * (0.5f + ((0.5f * _e887) * clamp((_e913 * 8f), -1f, 1f)))))) * (0.6f + (0.8f * _e923))));
let _e1035 = (*p_6);
let _e1038 = (_e1035 - ((vec2<f32>(-0.891f, 0.454f) * _e628) * _e564));
param_116 = (_e1038 * 110f);
let _e1040 = gsGrain_f((&param_116));
param_117 = 0.7f;
let _e1042 = rot_f((&param_117));
param_118 = ((_e1042 * _e1038) * 240f);
let _e1045 = gsGrain_f((&param_118));
let _e1047 = (_e1040 + _e1045);
let _e1048 = (0.5f * _e1047);
let _e1049 = (_e755 * ((_e778 * 0.9f) + ((exp((((0.75f - _e768) * (_e768 - 0.75f)) * 16f)) + (0.6f * exp((_e746 * 30f)))) * (0.4f + (0.9f * _e767)))));
let _e1055 = gsD;
phi_6504_ = _e1034;
if (_e1055 > 0f) {
let _e1057 = gsD;
phi_6504_ = (_e1034 * exp(((((vec3<f32>(1.1f, 1.1f, 1.1f) - (_e794 * 0.75f)) * (_e1057 * -1.9f)) * min(_e821, 1.6f)) * (_e1049 + (0.25f * _e755)))));
}
let _e1071 = phi_6504_;
let _e1072 = gsD;
param_119 = (((_e821 * _e1049) * (0.5f + ((_e1047 * 0.8f) * _e1048))) * (1f + (0.9f * exp((((0.75f - _e726) * (_e726 - 0.75f)) * 4f)))));
param_120 = _e794;
let _e1083 = gsGlow_f((&param_119), (&param_120));
param_121 = ((_e821 * _e755) * 0.12f);
param_122 = _e794;
let _e1087 = gsGlow_f((&param_121), (&param_122));
param_123 = 1f;
param_124 = _e794;
let _e1090 = gsGlow_f((&param_123), (&param_124));
let _e1095 = given.uHigh;
let _e1097 = given.uKeys;
param_125 = _e1038;
param_126 = 70f;
param_127 = (((0.05f + (0.6f * _e1049)) + ((0.15f * _e911) * (_e1095 + _e1097))) + (0.6f * _e817));
let _e1103 = gsDust_f((&param_125), (&param_126), (&param_127));
let _e1115 = ((_e1071 + ((_e1083 * (1f - (0.55f * _e1072))) + _e1087)) + (((_e1090 * _e1103) * (0.1f + _e821)) * (((0.12f + (1.3f * _e1049)) + ((0.5f * _e1095) * _e911)) + (1.2f * _e817))));
let _e1118 = given.uOwn[4i];
phi_6505_ = _e1115;
if (_e1118 > 0f) {
let _e1120 = (*p_6);
param_128 = _e1115;
param_129 = ((_e1120 * 3.6f) + vec2<f32>((_e570 * 0.008f), 4f));
param_130 = 1f;
param_131 = (((1.2f * _e821) * (_e755 + _e911)) + (0.2f * _e793));
param_132 = _e794;
let _e1130 = gsFloes_f((&param_128), (&param_129), (&param_130), (&param_131), (&param_132));
phi_6505_ = _e1130;
}
let _e1132 = phi_6505_;
let _e1133 = (*p_6);
let _e1138 = given.uOwn[3i];
let _e1145 = (*p_6);
param_133 = ((_e1145 * 2.6f) + vec2<f32>(0f, (_e570 * 0.02f)));
let _e1150 = noise_f((&param_133));
let _e1154 = (*p_6);
param_134 = ((_e1154 * 8f) + vec2<f32>(4f, 4f));
let _e1157 = noise_f((&param_134));
let _e1160 = (((((dot(_e1133, vec2<f32>(0.62f, 0.785f)) - 0.52f) + (0.5f * _e1138)) - (0.05f * sin((_e570 * 0.21f)))) - (0.16f * (_e1150 - 0.5f))) - (0.05f * (_e1157 - 0.5f)));
phi_6506_ = _e1132;
if (_e1160 > -0.06f) {
let _e1162 = (*p_6)[1u];
let _e1163 = (*p_6)[0u];
let _e1167 = (*p_6)[0u];
let _e1168 = (*p_6)[1u];
param_135 = ((0.6f * (_e1162 - _e1163)) + 0.2f);
param_136 = vec2<f32>(_e1167, clamp((0.5f - _e1168), 0f, 1f));
let _e1172 = gsLife_f((&param_135), (&param_136), (&param_137));
let _e1173 = param_137;
let _e1176 = given.uMic;
let _e1179 = (_e1172 + ((_e796 * 1.2f) + (0.4f * _e1176)));
let _e1186 = exp((-(max(_e1160, 0f)) * (6f - (3.5f * max(_e1138, 0f)))));
param_138 = 0f;
param_139 = 0.006f;
param_140 = _e1160;
let _e1187 = gsS_f((&param_138), (&param_139), (&param_140));
let _e1193 = (*p_6);
let _e1195 = (*p_6);
param_141 = ((_e1195 * 9f) + vec2<f32>(2f, 2f));
let _e1198 = noise_f((&param_141));
param_142 = (0.1f + ((0.6f * _e1186) * _e1186));
param_143 = (0.02f + (0.25f * _e1186));
param_144 = ((_e1193 * 25f) + ((vec2<f32>(_e584, _e1198) - vec2<f32>(0.5f, 0.5f)) * 2.5f));
param_145 = 0f;
let _e1203 = gsFoam_f((&param_142), (&param_143), (&param_144), (&param_145));
let _e1205 = (*p_6);
param_146 = ((_e1205 * 6f) + vec2<f32>(30f, 30f));
let _e1208 = noise_f((&param_146));
param_147 = 0.35f;
param_148 = 0.7f;
param_149 = (_e1208 + (0.3f * _e1186));
let _e1211 = gsS_f((&param_147), (&param_148), (&param_149));
let _e1215 = (*p_6);
param_150 = (_e1215 * 85f);
let _e1217 = noise_f((&param_150));
let _e1219 = (*p_6);
param_151 = (_e1219 * 190f);
let _e1221 = noise_f((&param_151));
let _e1223 = (_e1217 + _e1221);
let _e1229 = abs(_e1160);
let _e1241 = gsF;
let _e1245 = (((0.8f * (((_e1203 * _e1187) * (0.1f + (0.9f * _e1211))) * (0.2f + ((_e1223 * 0.8f) * (0.5f * _e1223))))) * _e1186) + (exp((-(_e1229) * select(300f, 90f, (_e1160 > 0f)))) * (0.3f + (_e1223 * 0.7f))));
param_152 = (_e1179 * (_e1245 + (0.1f * exp((_e1229 * -16f)))));
param_153 = _e1173;
let _e1252 = gsGlow_f((&param_152), (&param_153));
param_154 = 1f;
param_155 = _e1173;
let _e1255 = gsGlow_f((&param_154), (&param_155));
let _e1258 = (*p_6);
param_156 = _e1258;
param_157 = 60f;
param_158 = ((0.4f * _e1186) * _e1187);
let _e1259 = gsDust_f((&param_156), (&param_157), (&param_158));
phi_6506_ = ((mix(_e1132, (_e1132 * 0.7f), vec3(_e1187)) + (((vec3<f32>(0.009f, 0.013f, 0.017f) * _e1241) * _e1245) + _e1252)) + (((_e1255 * _e1259) * (0.1f + _e1179)) * _e1186));
}
let _e1266 = phi_6506_;
param_159 = 1f;
param_160 = _e794;
let _e1267 = gsGlow_f((&param_159), (&param_160));
return (_e1266 + (_e1267 * (((0.8f * ((_e609 * _e618) * _e601)) * (0.1f + ((_e1047 * 0.7f) * _e1048))) + (_e817 * (((_e1047 * 0.45f) * _e1048) + 0.12f)))));
}
fn gsBreak_f(u: ptr<function, f32>, k_2: ptr<function, f32>, n_1: ptr<function, f32>) -> f32 {
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
let _e462 = (*u);
let _e464 = (*n_1);
let _e470 = (*u);
let _e472 = (*n_1);
param_161 = 3.6f;
param_162 = 1.1f;
let _e478 = (*k_2);
param_163 = _e478;
let _e479 = gsS_f((&param_161), (&param_162), (&param_163));
let _e480 = (*k_2);
let _e483 = (*k_2);
param_164 = -0.06f;
param_165 = 0.18f;
param_166 = ((((_e479 + (0.5f * exp((((5.2f - _e480) * (_e483 - 5.2f)) * 3f)))) * 1.3f) - ((0.4f + (0.2f * sin(((_e462 * 0.37f) + (_e464 * 3.7f))))) + (0.05f * sin(((_e470 * 0.83f) + (_e472 * 2.3f)))))) - 0.08f);
let _e493 = gsS_f((&param_164), (&param_165), (&param_166));
return _e493;
}
fn gsBend_f(u_1: ptr<function, f32>, k_3: ptr<function, f32>, n_2: ptr<function, f32>) -> f32 {
var param_167: vec2<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
let _e460 = (*u_1);
let _e462 = (*n_2);
let _e467 = (*u_1);
let _e469 = (*n_2);
let _e475 = (*u_1);
let _e477 = (*n_2);
let _e480 = (*n_2);
param_167 = vec2<f32>(((_e475 * 1.1f) + (_e477 * 2.3f)), (_e480 + 9f));
let _e483 = noise_f((&param_167));
param_168 = 5f;
param_169 = 1f;
let _e486 = (*k_3);
param_170 = _e486;
let _e487 = gsS_f((&param_168), (&param_169), (&param_170));
return (((0.11f * sin(((_e460 * 0.47f) + (_e462 * 2.4f)))) + (0.06f * sin(((_e467 * 0.93f) + (_e469 * 5.1f))))) + (((_e483 - 0.5f) * 0.2f) * _e487));
}
fn hash11_f(n_3: ptr<function, f32>) -> f32 {
let _e454 = (*n_3);
return fract((sin((_e454 * 127.1f)) * 43758.547f));
}
fn gsSparks_f(p_7: ptr<function, vec2<f32>>, d: ptr<function, f32>, many_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var g_1: vec2<f32>;
var param_171: f32;
var h_2: vec2<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
let _e469 = (*p_7)[0u];
let _e471 = (*d);
let _e475 = (*seed);
g_1 = (vec2<f32>((_e469 * 95f), (log(_e471) * 32f)) + vec2(_e475));
let _e479 = g_1[1u];
param_171 = floor(_e479);
let _e481 = hash11_f((&param_171));
let _e484 = g_1[0u];
g_1[0u] = (_e484 + (13f * _e481));
let _e486 = g_1;
let _e487 = floor(_e486);
param_172 = _e487;
let _e488 = hash22_f((&param_172));
h_2 = _e488;
let _e489 = g_1;
let _e494 = (*d);
let _e497 = (((fract(_e489) - vec2<f32>(0.15f, 0.15f)) - (_e488 * 0.7f)) * vec2<f32>(0.010526316f, (_e494 * 0.03125f)));
let _e499 = h_2[1u];
let _e502 = (*many_1);
if (fract((_e499 * 19f)) > (_e502 * 1.7f)) {
return 0f;
}
let _e506 = h_2[0u];
let _e508 = fract((_e506 * 71f));
let _e511 = given.uRes[1u];
let _e518 = (*d);
let _e521 = ((0.6f / _e511) + (((0.0001f + ((((0.0017f * _e508) * _e508) * _e508) * _e508)) * _e518) * 2f));
let _e523 = given.uTime;
let _e524 = h_2[0u];
let _e528 = h_2[1u];
let _e533 = (0.5f + (0.5f * sin(((_e523 * (0.6f + (1.6f * _e524))) + (_e528 * 80f)))));
let _e534 = (*many_1);
param_173 = (_e487 * 0.13f);
let _e536 = noise_f((&param_173));
param_174 = 0.35f;
param_175 = 0.75f;
param_176 = _e536;
let _e537 = gsS_f((&param_174), (&param_175), (&param_176));
let _e541 = h_2[1u];
param_177 = 0f;
param_178 = 0.05f;
param_179 = ((_e534 * (0.3f + (1.4f * _e537))) - fract((_e541 * 19f)));
let _e545 = gsS_f((&param_177), (&param_178), (&param_179));
return (((_e545 * exp((-(dot(_e497, _e497)) / (_e521 * _e521)))) * (0.3f + (_e533 * _e533))) * (0.4f + _e508));
}
fn gsDisc_f() -> vec3<f32> {
var param_180: i32;
param_180 = 3i;
let _e454 = gsTo_f((&param_180));
let _e457 = gsE;
return mix(vec3<f32>(0.62f, 0.66f, 0.64f), (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e454 * 1.6f)), vec3(_e457));
}
fn gsAir_f(e: ptr<function, f32>) -> vec3<f32> {
var param_181: i32;
var param_182: i32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: i32;
var param_187: i32;
let _e461 = gsD;
param_181 = 1i;
let _e462 = gsTo_f((&param_181));
param_182 = 1i;
let _e465 = gsTo_f((&param_182));
param_183 = 0f;
param_184 = 0.5f;
let _e467 = (*e);
param_185 = _e467;
let _e468 = gsS_f((&param_183), (&param_184), (&param_185));
let _e472 = gsE;
param_186 = 3i;
let _e473 = gsTo_f((&param_186));
let _e475 = (*e);
param_187 = 1i;
let _e480 = gsTo_f((&param_187));
let _e482 = (*e);
return ((mix((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e462 * 0.75f)), (_e465 * 0.9f), vec3(_e468)) * _e461) + ((((_e473 * 0.95f) * exp((_e475 * -5.5f))) + ((_e480 * 0.3f) * exp((_e482 * -1.6f)))) * _e472));
}
fn fbm_f(p_8: ptr<function, vec2<f32>>) -> f32 {
var param_188: vec2<f32>;
var param_189: f32;
var phi_6294_: f32;
var phi_6293_: f32;
var phi_6292_: i32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
phi_6294_ = 0.5f;
phi_6293_ = 0f;
phi_6292_ = 0i;
loop {
let _e457 = phi_6294_;
let _e459 = phi_6293_;
let _e461 = phi_6292_;
local_18 = _e459;
if (_e461 < 5i) {
let _e463 = (*p_8);
param_188 = _e463;
let _e464 = noise_f((&param_188));
param_189 = 0.5f;
let _e467 = rot_f((&param_189));
let _e468 = (*p_8);
(*p_8) = (((_e467 * _e468) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_19 = (_e457 * 0.5f);
local_20 = (_e459 + (_e457 * _e464));
continue;
} else {
break;
}
continuing {
let _e478 = local_19;
phi_6294_ = _e478;
let _e481 = local_20;
phi_6293_ = _e481;
phi_6292_ = (_e461 + 1i);
}
}
let _e475 = local_18;
return _e475;
}
fn gsSky_f(p_9: ptr<function, vec2<f32>>, e_1: ptr<function, f32>) -> vec3<f32> {
var param_190: f32;
var param_191: f32;
var param_192: f32;
var m: vec2<f32>;
var param_193: f32;
var param_194: vec2<f32>;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: f32;
var h_3: vec2<f32>;
var param_201: vec2<f32>;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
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
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var phi_6318_: vec3<f32>;
var phi_6317_: vec3<f32>;
var phi_6316_: i32;
var phi_6323_: f32;
var local_21: vec3<f32>;
var phi_6320_: vec3<f32>;
var phi_6322_: f32;
var phi_6321_: f32;
var local_22: vec3<f32>;
let _e522 = given.uOwn[5i];
let _e524 = max(-(_e522), 0f);
let _e525 = max(_e522, 0f);
let _e526 = gsD;
let _e528 = gsE;
param_190 = -0.02f;
param_191 = 0.25f;
let _e535 = (*e_1);
param_192 = _e535;
let _e536 = gsS_f((&param_190), (&param_191), (&param_192));
param_193 = -0.95f;
let _e539 = rot_f((&param_193));
let _e540 = (*p_9);
let _e542 = (_e539 * (_e540 - vec2<f32>(-0.42f, 0.36f)));
m = _e542;
let _e544 = m[1u];
let _e546 = m[1u];
param_194 = (_e542 * 9f);
let _e551 = noise_f((&param_194));
param_195 = 0f;
param_196 = 0.16f;
let _e555 = (*e_1);
param_197 = _e555;
let _e556 = gsS_f((&param_195), (&param_196), (&param_197));
let _e557 = ((exp(((-(_e544) * _e546) * 34f)) * (0.45f + (0.9f * _e551))) * _e556);
let _e559 = (mix(vec3<f32>(0.007f, 0.023f, 0.04f), vec3<f32>(0.0006f, 0.0016f, 0.0075f), vec3(_e536)) + (vec3<f32>(0.0075f, 0.0105f, 0.016f) * _e557));
let _e562 = given.uOwn[0i];
phi_6318_ = _e559;
if (_e562 != 0f) {
let _e564 = gsD;
let _e567 = (*e_1);
param_198 = _e567;
let _e568 = gsAir_f((&param_198));
let _e569 = (*p_9);
let _e572 = given.uTime;
param_199 = ((_e569 * vec2<f32>(2f, 7f)) + vec2<f32>((_e572 * 0.01f), 0f));
let _e576 = fbm_f((&param_199));
phi_6318_ = ((_e559 * (1f - _e564)) + (_e568 * (0.93f + (0.14f * _e576))));
}
let _e582 = phi_6318_;
phi_6317_ = _e582;
phi_6316_ = 0i;
loop {
let _e584 = phi_6317_;
let _e586 = phi_6316_;
local_21 = _e584;
if (_e586 < 2i) {
let _e588 = (_e586 == 0i);
let _e589 = select(95f, 19f, _e588);
let _e590 = f32(_e586);
param_200 = (0.5f + _e590);
let _e592 = rot_f((&param_200));
let _e593 = (*p_9);
let _e596 = ((_e592 * (_e593 + vec2<f32>(3.1f, 3.1f))) * _e589);
param_201 = (floor(_e596) + vec2((_e590 * 31f)));
let _e601 = hash22_f((&param_201));
h_3 = _e601;
let _e603 = h_3[0u];
let _e605 = fract((_e603 * 57.3f));
let _e611 = (length(((fract(_e596) - vec2<f32>(0.2f, 0.2f)) - (_e601 * 0.6f))) / _e589);
let _e618 = given.uRes[1u];
let _e624 = (((0.5f + ((select(0.15f, 0.8f, _e588) * _e605) * _e605)) / _e618) + (((select(0f, 0.0005f, _e588) * _e605) * _e605) * _e605));
let _e626 = h_3[1u];
param_202 = 0.02f;
param_203 = 0f;
param_204 = ((fract((_e626 * 37.7f)) - select(0.1f, 0.3f, _e588)) - (0.35f * _e557));
let _e633 = gsS_f((&param_202), (&param_203), (&param_204));
let _e634 = h_3[0u];
if _e588 {
phi_6323_ = (0.06f + (((((0.8f * _e605) * _e605) * _e605) * _e605) * _e605));
} else {
phi_6323_ = (0.03f + ((0.12f * _e605) * _e605));
}
let _e654 = phi_6323_;
param_205 = 0f;
param_206 = 0.1f;
let _e656 = (*e_1);
param_207 = _e656;
let _e657 = gsS_f((&param_205), (&param_206), (&param_207));
let _e660 = given.uTime;
let _e661 = h_3[0u];
let _e664 = h_3[1u];
local_22 = (_e584 + ((((((mix(vec3<f32>(0.6f, 0.8f, 1f), vec3<f32>(1f, 0.86f, 0.7f), vec3(_e634)) * _e633) * exp(((-(_e611) * _e611) / (_e624 * _e624)))) * _e654) * _e657) * (0.85f + (0.15f * sin(((_e660 * (0.5f + _e661)) + (_e664 * 60f)))))) * (((1f - _e526) * (1f - (0.75f * _e528))) * (1f - (0.6f * _e524)))));
continue;
} else {
break;
}
continuing {
let _e863 = local_22;
phi_6317_ = _e863;
phi_6316_ = (_e586 + 1i);
}
}
let _e676 = given.uRes[1u];
let _e677 = (1.5f / _e676);
let _e679 = (*p_9)[0u];
let _e681 = (*e_1);
let _e686 = gsD;
let _e690 = local_21;
let _e691 = (_e690 + (((vec3<f32>(0.01f, 0.019f, 0.028f) * _e525) * exp((_e681 * -6f))) * (1f - _e686)));
phi_6320_ = _e691;
if (_e524 > 0f) {
let _e693 = (*p_9)[0u];
let _e695 = (*e_1);
let _e697 = gsE;
let _e700 = vec2<f32>((_e693 + 0.28f), ((_e695 - 0.125f) + (0.1f * _e697)));
let _e701 = length(_e700);
let _e702 = gsDisc_f();
param_208 = 0.1005f;
param_209 = 0.0985f;
param_210 = _e701;
let _e704 = gsS_f((&param_208), (&param_209), (&param_210));
param_211 = ((_e700 * 14f) + vec2<f32>(3f, 3f));
let _e707 = fbm_f((&param_211));
let _e712 = given.uMic;
phi_6320_ = (_e691 + ((_e702 * _e524) * ((_e704 * (0.55f + (0.75f * _e707))) + ((0.1f + (0.1f * _e712)) * exp((_e701 * -7f))))));
}
let _e723 = phi_6320_;
let _e724 = (*e_1);
if (_e724 > (0.17f + (0.3f * _e525))) {
return _e723;
}
param_212 = 0f;
param_213 = 0.15f;
param_214 = _e679;
let _e728 = gsS_f((&param_212), (&param_213), (&param_214));
param_215 = vec2<f32>((_e679 * 27f), 1f);
let _e731 = noise_f((&param_215));
param_216 = vec2<f32>((_e679 * 90f), 5f);
let _e735 = noise_f((&param_216));
let _e738 = (_e728 * ((0.006f * _e731) + (0.003f * _e735)));
param_217 = 0.1f;
param_218 = 0.5f;
param_219 = _e679;
let _e739 = gsS_f((&param_217), (&param_218), (&param_219));
param_220 = 0.03f;
param_221 = 0.2f;
param_222 = _e679;
let _e746 = gsS_f((&param_220), (&param_221), (&param_222));
let _e750 = (((((0.052f * _e739) * (1f + (0.2f * sin((_e679 * 9f))))) + (0.018f * _e746)) + _e738) - 0.006f);
param_223 = 0.42f;
param_224 = 0.86f;
param_225 = _e679;
let _e751 = gsS_f((&param_223), (&param_224), (&param_225));
param_226 = 0.36f;
param_227 = 0.5f;
param_228 = _e679;
let _e753 = gsS_f((&param_226), (&param_227), (&param_228));
let _e763 = ((((0.075f * _e751) + ((0.02f * _e753) * (1f + (0.3f * sin((_e679 * 17f)))))) + (_e738 * 1.5f)) - 0.006f);
phi_6322_ = _e763;
phi_6321_ = _e750;
if (_e522 != 0f) {
param_229 = vec2<f32>((_e679 * 5f), 2f);
let _e767 = noise_f((&param_229));
param_230 = vec2<f32>((_e679 * 13f), 7f);
let _e771 = noise_f((&param_230));
param_231 = vec2<f32>((_e679 * 41f), 4f);
let _e776 = noise_f((&param_231));
let _e778 = (((_e767 * 0.6f) + (_e771 * 0.28f)) + (_e776 * 0.12f));
let _e779 = (*e_1);
param_232 = vec2<f32>((_e779 * 60f), 1f);
let _e782 = noise_f((&param_232));
let _e784 = (_e679 + (0.014f * _e782));
param_233 = 0f;
param_234 = 0.8f;
param_235 = abs((_e679 + 0.22f));
let _e788 = gsS_f((&param_233), (&param_234), (&param_235));
let _e792 = (0.1f * _e524);
param_236 = 0.3f;
param_237 = 0.62f;
param_238 = _e679;
let _e795 = gsS_f((&param_236), (&param_237), (&param_238));
param_239 = 0.045f;
param_240 = 0.02f;
param_241 = abs((_e784 + 0.5f));
let _e801 = gsS_f((&param_239), (&param_240), (&param_241));
param_242 = 0.028f;
param_243 = 0.012f;
param_244 = abs((_e784 + 0.39f));
let _e805 = gsS_f((&param_242), (&param_243), (&param_244));
phi_6322_ = (_e763 + ((_e525 * ((_e795 * (0.06f + (0.2f * _e778))) + max((0.17f * _e801), (0.075f * _e805)))) - _e792));
phi_6321_ = (_e750 + ((_e525 * (0.04f + ((0.3f * _e778) * _e788))) - _e792));
}
let _e813 = phi_6322_;
let _e815 = phi_6321_;
let _e816 = gsD;
let _e817 = gsE;
param_245 = 0.1f;
let _e821 = gsAir_f((&param_245));
let _e824 = gsD;
let _e827 = (*e_1);
let _e832 = ((_e821 * (0.62f * (_e816 + (0.6f * _e817)))) + (((vec3<f32>(0.004f, 0.008f, 0.013f) * _e525) * (1f - _e824)) * exp((_e827 * -9f))));
let _e837 = (-1.5f / _e676);
let _e838 = (*e_1);
param_246 = _e677;
param_247 = _e837;
param_248 = (_e838 - _e815);
let _e840 = gsS_f((&param_246), (&param_247), (&param_248));
let _e844 = gsD;
let _e847 = (*e_1);
param_249 = vec2<f32>((_e679 * 60f), (_e847 * 22f));
let _e850 = noise_f((&param_249));
let _e855 = (*e_1);
param_250 = _e677;
param_251 = _e837;
param_252 = (_e855 - _e813);
let _e857 = gsS_f((&param_250), (&param_251), (&param_252));
return mix(mix(_e723, ((vec3<f32>(0.0035f, 0.0085f, 0.013f) * (1f - (_e525 * 0.4f))) + _e832), vec3(_e840)), (vec3<f32>(0.0014f, 0.003f, 0.005f) + ((_e832 * 0.35f) * (0.7f + ((0.6f * _e844) * _e850)))), vec3(_e857));
}
fn gsTide_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_253: vec2<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: vec3<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: i32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: i32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: vec2<f32>;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: i32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: vec2<f32>;
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var param_301: vec2<f32>;
var param_302: f32;
var param_303: vec2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: vec2<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: vec2<f32>;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: i32;
var param_340: i32;
var param_341: f32;
var param_342: vec3<f32>;
var param_343: f32;
var param_344: vec3<f32>;
var param_345: f32;
var param_346: vec3<f32>;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: vec2<f32>;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: vec2<f32>;
var param_383: vec2<f32>;
var param_384: vec2<f32>;
var param_385: vec2<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: i32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: vec3<f32>;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: vec3<f32>;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: vec3<f32>;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: vec3<f32>;
var param_431: f32;
var param_432: vec3<f32>;
var param_433: f32;
var param_434: f32;
var param_435: vec2<f32>;
var param_436: f32;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: vec3<f32>;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: vec3<f32>;
var param_449: vec2<f32>;
var param_450: f32;
var param_451: f32;
var param_452: vec3<f32>;
var param_453: f32;
var param_454: vec3<f32>;
var param_455: vec2<f32>;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var phi_6329_: vec3<f32>;
var phi_6327_: vec3<f32>;
var phi_6331_: vec3<f32>;
var phi_6332_: vec3<f32>;
var phi_6351_: f32;
var phi_6348_: f32;
var phi_6345_: f32;
var phi_6336_: f32;
var phi_6333_: i32;
var phi_6334_: f32;
var phi_6342_: f32;
var phi_6364_: vec3<f32>;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var phi_6402_: f32;
var phi_6381_: vec3<f32>;
var phi_6380_: vec3<f32>;
var phi_6379_: f32;
var phi_6378_: f32;
var phi_6375_: i32;
var phi_2973_: bool;
var phi_3015_: bool;
var phi_3029_: bool;
var phi_6394_: f32;
var phi_6415_: f32;
var phi_6416_: f32;
var phi_6417_: f32;
var phi_6418_: f32;
var phi_6434_: vec3<f32>;
var phi_6475_: f32;
var phi_6472_: f32;
var phi_6448_: vec3<f32>;
var phi_6447_: f32;
var phi_6446_: f32;
var phi_6477_: vec3<f32>;
var phi_6474_: f32;
var phi_6471_: f32;
var phi_6476_: vec3<f32>;
var phi_6473_: f32;
var phi_6470_: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: vec3<f32>;
var phi_6383_: f32;
var phi_6388_: vec3<f32>;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
let _e660 = gsK;
let _e661 = gsHor;
let _e663 = (*p_10)[1u];
let _e665 = (_e660 * (_e661 - _e663));
let _e668 = given.uRes[1u];
if (_e665 <= 0f) {
let _e672 = (*p_10);
param_253 = _e672;
param_254 = -(_e665);
let _e673 = gsSky_f((&param_253), (&param_254));
return _e673;
}
let _e674 = max(_e665, 0.0015f);
let _e675 = gsVx;
let _e677 = (*p_10)[0u];
let _e679 = max((_e675 - _e677), 0.05f);
let _e680 = gsC;
let _e682 = gsBay;
let _e684 = (*p_10)[0u];
let _e686 = (*p_10)[0u];
let _e689 = ((_e680 * _e679) * exp(((-(_e682) * _e684) * _e686)));
let _e690 = (_e689 / _e674);
let _e691 = (*p_10)[0u];
let _e692 = gsVx;
let _e695 = (((_e691 * _e692) + 1f) / _e679);
let _e696 = (_e695 * _e690);
let _e699 = gsGap;
let _e700 = (log((_e690 * 0.32258067f)) / _e699);
let _e702 = given.uTime;
let _e703 = (_e702 * 0.1f);
let _e704 = fract(_e703);
let _e705 = floor(_e703);
let _e709 = (_e705 - (floor((_e705 / 256f)) * 256f));
let _e710 = (*p_10)[0u];
param_255 = 0f;
param_256 = 0.5f;
param_257 = _e674;
let _e711 = gsS_f((&param_255), (&param_256), (&param_257));
let _e713 = (*p_10)[0u];
param_258 = _e713;
param_259 = vec2<f32>(_e710, _e711);
let _e714 = gsLife_f((&param_258), (&param_259), (&param_260));
let _e715 = param_260;
param_261 = vec2<f32>(((_e696 * 0.6f) + _e703), ((_e690 * 1.6f) + (_e702 * 0.25f)));
let _e722 = gsGrain_f((&param_261));
let _e723 = (*p_10)[0u];
let _e727 = log(_e674);
param_262 = vec2<f32>(((_e723 * 24f) + (_e702 * 0.12f)), ((_e727 * 34f) - (_e702 * 0.3f)));
let _e732 = gsGrain_f((&param_262));
let _e734 = (*p_10)[0u];
param_263 = vec2<f32>(((_e734 * 61f) - (_e702 * 0.2f)), ((_e727 * 77f) - (_e702 * 0.5f)));
let _e742 = gsGrain_f((&param_263));
let _e744 = ((_e732 * 0.62f) + (_e742 * 0.38f));
param_264 = 0.004f;
param_265 = 0.05f;
param_266 = _e674;
let _e745 = gsS_f((&param_264), (&param_265), (&param_266));
param_267 = 0f;
param_268 = 0.2f;
param_269 = _e674;
let _e746 = gsS_f((&param_267), (&param_268), (&param_269));
param_270 = 0.05f;
param_271 = 0.5f;
let _e757 = (*p_10)[0u];
param_272 = _e757;
let _e758 = gsS_f((&param_270), (&param_271), (&param_272));
param_273 = 0.05f;
param_274 = 0f;
param_275 = _e674;
let _e760 = gsS_f((&param_273), (&param_274), (&param_275));
let _e763 = ((mix(vec3<f32>(0.009f, 0.027f, 0.04f), vec3<f32>(0.0022f, 0.0062f, 0.012f), vec3(_e746)) * (0.75f + (_e745 * (((0.7f * _e744) - 0.1f) + (0.5f * (_e722 - 0.5f)))))) * (1f - ((0.6f * _e758) * _e760)));
let _e766 = given.uOwn[0i];
let _e767 = (_e766 != 0f);
phi_6329_ = vec3<f32>(0f, 0f, 0f);
phi_6327_ = _e763;
if _e767 {
param_276 = (0.02f + _e674);
let _e769 = gsAir_f((&param_276));
param_277 = 0i;
let _e770 = gsTo_f((&param_277));
param_278 = 2.6f;
param_279 = 0f;
param_280 = _e700;
let _e777 = gsS_f((&param_278), (&param_279), (&param_280));
param_281 = 0i;
let _e778 = gsTo_f((&param_281));
let _e783 = gsD;
let _e786 = gsE;
phi_6329_ = _e769;
phi_6327_ = (mix(_e763, (((_e770 * (0.4f + ((0.75f * _e744) * _e745))) + (_e769 * 0.2f)) + (((vec3<f32>(0.3f, 0.3f, 0.3f) + _e778) * _e777) * 0.35f)), vec3(_e783)) + ((_e769 * _e786) * (0.25f + _e744)));
}
let _e792 = phi_6329_;
let _e794 = phi_6327_;
let _e797 = given.uOwn[5i];
phi_6331_ = _e794;
if (_e797 < 0f) {
let _e799 = (*p_10)[0u];
let _e801 = gsDisc_f();
param_282 = 0.45f;
param_283 = 0.75f;
param_284 = (_e744 + (0.12f * exp((_e674 * -8f))));
let _e815 = gsS_f((&param_282), (&param_283), (&param_284));
phi_6331_ = (_e794 - (((_e801 * _e797) * exp((((-0.28f - _e799) * (_e799 + 0.28f)) / (0.004f + (0.05f * _e674))))) * ((_e815 * 0.8f) + 0.04f)));
}
let _e821 = phi_6331_;
phi_6402_ = 0f;
phi_6381_ = _e821;
if (_e700 < 0.6f) {
let _e823 = (*p_10);
param_285 = ((_e823 * _e668) * 0.45f);
let _e826 = noise_f((&param_285));
param_286 = vec2<f32>((_e696 * 2.2f), (_e690 * 5f));
let _e831 = noise_f((&param_286));
let _e833 = (_e826 + _e831);
let _e834 = (0.5f * _e833);
param_287 = vec2<f32>((_e696 * 0.7f), 3f);
let _e837 = noise_f((&param_287));
param_288 = -2.6f;
param_289 = -0.7f;
param_290 = (_e700 + (0.4f * _e837));
let _e840 = gsS_f((&param_288), (&param_289), (&param_290));
let _e841 = (0.5f + _e834);
let _e846 = vec3(_e840);
let _e847 = mix((vec3<f32>(0.0062f, 0.0061f, 0.0068f) * _e841), (vec3<f32>(0.0028f, 0.0062f, 0.0105f) * (0.85f + (_e833 * 0.15f))), _e846);
phi_6332_ = _e847;
if _e767 {
param_291 = 2i;
let _e848 = gsTo_f((&param_291));
let _e852 = ((_e848 * 1.35f) * (0.8f + (_e833 * 0.175f)));
let _e857 = gsD;
let _e860 = gsE;
phi_6332_ = (mix(_e847, mix(_e852, ((_e852 * 0.5f) + (_e792 * 0.12f)), _e846), vec3(_e857)) + (((_e792 * _e860) * (0.03f + (0.5f * _e840))) * _e841));
}
let _e868 = phi_6332_;
param_292 = 0.3f;
param_293 = 0f;
param_294 = _e700;
let _e869 = gsS_f((&param_292), (&param_293), (&param_294));
param_295 = 0.6f;
param_296 = 0.2f;
param_297 = _e700;
let _e872 = gsS_f((&param_295), (&param_296), (&param_297));
let _e873 = vec2<f32>(_e696, _e690);
param_298 = (_e873 * 21f);
let _e875 = noise_f((&param_298));
param_299 = vec2<f32>((_e696 * 43f), (_e690 * 34f));
let _e880 = noise_f((&param_299));
let _e882 = (_e875 + _e880);
let _e884 = (_e873 * 2.2f);
param_300 = _e884;
let _e885 = noise_f((&param_300));
param_301 = (_e884 + vec2<f32>(7f, 7f));
let _e887 = noise_f((&param_301));
phi_6351_ = 0f;
phi_6348_ = 0f;
phi_6345_ = 0f;
phi_6336_ = 0f;
phi_6333_ = 0i;
loop {
let _e892 = phi_6351_;
let _e894 = phi_6348_;
let _e896 = phi_6345_;
let _e898 = phi_6336_;
let _e900 = phi_6333_;
local_23 = _e898;
local_24 = _e896;
local_25 = _e898;
local_26 = _e894;
local_27 = _e892;
local_28 = _e892;
local_29 = _e898;
if (_e900 < 2i) {
let _e902 = f32(_e900);
let _e903 = (_e704 + _e902);
let _e904 = (_e709 - _e902);
let _e908 = (_e904 - (floor((_e904 / 256f)) * 256f));
if (_e903 > 1.55f) {
break;
}
param_302 = (_e908 + 0.5f);
let _e911 = hash11_f((&param_302));
let _e913 = (0.95f + (0.5f * _e911));
param_303 = vec2<f32>(((_e696 * 2.9f) + _e908), 5f);
let _e928 = noise_f((&param_303));
let _e931 = (((0.18f * sin(((_e696 * 1.1f) + (_e908 * 3.3f)))) + (0.11f * sin(((_e696 * 2.3f) + (_e908 * 1.9f))))) + ((_e928 - 0.5f) * 0.22f));
if (_e903 < 0.775f) {
phi_6334_ = (1f - pow((1f - (_e903 * 1.2903227f)), 2f));
} else {
phi_6334_ = (1f - pow(((_e903 * 1.2903227f) - 1f), 2f));
}
let _e944 = phi_6334_;
let _e948 = (_e700 - (-(_e944) * (_e913 + _e931)));
param_304 = 1.55f;
param_305 = 1.2f;
param_306 = _e903;
let _e952 = gsS_f((&param_304), (&param_305), (&param_306));
param_307 = 0f;
param_308 = 0.03f;
param_309 = _e948;
let _e954 = gsS_f((&param_307), (&param_308), (&param_309));
param_310 = 1.55f;
param_311 = 1.3f;
param_312 = _e903;
let _e955 = gsS_f((&param_310), (&param_311), (&param_312));
let _e958 = max(_e948, 0f);
param_313 = 1.55f;
param_314 = 1.1f;
param_315 = _e903;
let _e964 = gsS_f((&param_313), (&param_314), (&param_315));
param_316 = 0f;
param_317 = 0.15f;
param_318 = _e903;
let _e966 = gsS_f((&param_316), (&param_317), (&param_318));
let _e968 = (((exp(((_e958 * -1.1f) - (0.5f * _e903))) * _e964) * _e966) * _e872);
local_41 = max(_e898, (_e954 * _e955));
phi_6342_ = 0f;
if ((_e954 > 0f) && (_e968 > 0.05f)) {
let _e979 = (((vec2<f32>(_e696, (_e690 + (_e944 * 0.6f))) * 5.5f) + vec2((_e908 * 11f))) + ((vec2<f32>(_e885, _e887) - vec2<f32>(0.5f, 0.5f)) * 2.2f));
let _e983 = (0.3f * _e968);
param_319 = (0.1f + ((0.75f * _e968) * _e968));
param_320 = (0.02f + _e983);
param_321 = _e979;
param_322 = 0f;
let _e985 = gsFoam_f((&param_319), (&param_320), (&param_321), (&param_322));
param_323 = 0.03f;
param_324 = 0.4f;
param_325 = _e968;
let _e987 = gsS_f((&param_323), (&param_324), (&param_325));
param_326 = ((_e979 * 0.45f) + vec2<f32>(3f, 3f));
let _e991 = noise_f((&param_326));
param_327 = 0.38f;
param_328 = 0.72f;
param_329 = (_e991 + _e983);
let _e993 = gsS_f((&param_327), (&param_328), (&param_329));
phi_6342_ = ((((_e985 * _e954) * _e987) * (0.12f + (0.88f * _e993))) * (0.25f + ((_e882 * 0.75f) * (0.5f * _e882))));
}
let _e1002 = phi_6342_;
param_330 = 0f;
param_331 = 0.08f;
param_332 = _e903;
let _e1009 = gsS_f((&param_330), (&param_331), (&param_332));
let _e1010 = ((exp(((-(abs(_e948)) * _e674) * 130f)) * (exp((_e903 * -1.1f)) * _e952)) * _e1009);
let _e1028 = ((_e700 + _e913) + _e931);
param_333 = 0.3f;
param_334 = 0.8f;
param_335 = _e903;
let _e1033 = gsS_f((&param_333), (&param_334), (&param_335));
param_336 = 1.55f;
param_337 = 1f;
param_338 = _e903;
let _e1035 = gsS_f((&param_336), (&param_337), (&param_338));
local_38 = (_e892 + (((exp(((-(_e1028) * _e1028) * 9f)) * _e1033) * _e1035) + ((_e954 * _e968) * 0.6f)));
local_39 = (_e894 + (((_e1002 * exp((_e948 * -0.9f))) + (_e1010 * (0.35f + (_e882 * 0.75f)))) + ((0.08f * _e954) * _e968)));
local_40 = (_e896 + ((_e1002 * 0.6f) + (_e1010 * 0.5f)));
continue;
} else {
break;
}
continuing {
let _e1601 = local_38;
phi_6351_ = _e1601;
let _e1604 = local_39;
phi_6348_ = _e1604;
let _e1607 = local_40;
phi_6345_ = _e1607;
let _e1610 = local_41;
phi_6336_ = _e1610;
phi_6333_ = (_e900 + 1i);
}
}
let _e1044 = (vec3<f32>(0.0035f, 0.009f, 0.015f) * (0.8f + (0.4f * _e744)));
phi_6364_ = _e1044;
if _e767 {
param_339 = 2i;
let _e1045 = gsTo_f((&param_339));
param_340 = 0i;
let _e1047 = gsTo_f((&param_340));
let _e1052 = gsD;
let _e1055 = gsE;
phi_6364_ = (mix(_e1044, (((_e1045 * 0.4f) + (_e1047 * 0.3f)) + (_e792 * 0.2f)), vec3(_e1052)) + ((_e792 * _e1055) * 0.6f));
}
let _e1060 = phi_6364_;
let _e1062 = local_23;
let _e1067 = gsF;
let _e1070 = local_24;
param_341 = ((_e714 * 0.16f) * exp((min(_e700, 0f) * 1.5f)));
param_342 = _e715;
let _e1078 = gsGlow_f((&param_341), (&param_342));
let _e1084 = local_25;
let _e1089 = local_26;
param_343 = (_e1089 * _e714);
param_344 = _e715;
let _e1091 = gsGlow_f((&param_343), (&param_344));
param_345 = 1f;
param_346 = _e715;
let _e1093 = gsGlow_f((&param_345), (&param_346));
let _e1096 = local_27;
let _e1099 = given.uHigh;
let _e1103 = (*p_10);
param_347 = _e1103;
param_348 = _e674;
param_349 = (0.08f + ((0.4f * _e1096) * (0.6f + _e1099)));
param_350 = 3f;
let _e1104 = gsSparks_f((&param_347), (&param_348), (&param_349), (&param_350));
let _e1107 = local_28;
let _e1113 = given.uKeys;
let _e1118 = local_29;
phi_6402_ = (((0.4f * _e1118) + (0.5f * _e840)) * _e872);
phi_6381_ = ((((mix(mix(_e821, _e868, vec3(_e869)), _e1060, vec3(((_e1062 * 0.75f) * _e872))) + ((vec3<f32>(0.009f, 0.016f, 0.022f) * _e1067) * _e1070)) + ((_e1078 * (0.3f + ((_e833 * 0.6f) * _e834))) * (1f - _e1084))) + _e1091) + (((((_e1093 * 1.8f) * _e1104) * _e1107) * (0.12f + _e714)) * ((0.5f + _e1099) + _e1113)));
}
let _e1124 = phi_6402_;
let _e1126 = phi_6381_;
let _e1130 = (*p_10)[0u];
let _e1131 = gsAt_f();
let _e1132 = (_e1130 - _e1131);
phi_6380_ = _e1126;
phi_6379_ = 0f;
phi_6378_ = 0f;
phi_6375_ = 0i;
loop {
let _e1134 = phi_6380_;
let _e1136 = phi_6379_;
let _e1138 = phi_6378_;
let _e1140 = phi_6375_;
local_30 = _e1138;
local_31 = _e1138;
local_32 = _e1138;
local_33 = _e1138;
local_34 = _e1138;
local_35 = _e1136;
local_36 = _e1134;
local_37 = _e1138;
if (_e1140 < 4i) {
let _e1144 = ((max(floor((_e700 + _e704)), 0f) + 2f) - f32(_e1140));
if ((_e1144 < -0.5f) || (_e1144 > 9f)) {
phi_6476_ = _e1134;
phi_6473_ = _e1136;
phi_6470_ = _e1138;
continue;
}
let _e1148 = (_e1144 + _e709);
let _e1152 = (_e1148 - (floor((_e1148 / 256f)) * 256f));
let _e1153 = (_e1144 - _e704);
let _e1154 = (9f - _e1153);
let _e1157 = gsGap;
let _e1160 = ((_e695 * 3.1f) * exp((_e1157 * _e1153)));
param_351 = _e1160;
param_352 = _e1153;
param_353 = _e1152;
let _e1161 = gsBend_f((&param_351), (&param_352), (&param_353));
let _e1162 = (_e1153 + _e1161);
let _e1163 = gsGap;
let _e1167 = (_e689 / (3.1f * exp((_e1163 * _e1162))));
let _e1170 = given.uOwn[1i];
let _e1175 = (_e1167 > (_e674 * (2.4f + (4f * max(_e1170, 0f)))));
phi_2973_ = _e1175;
if !(_e1175) {
phi_2973_ = (_e1167 < (_e674 * 0.44f));
}
let _e1180 = phi_2973_;
if _e1180 {
phi_6476_ = _e1134;
phi_6473_ = _e1136;
phi_6470_ = _e1138;
continue;
}
param_354 = -0.2f;
param_355 = 0.7f;
param_356 = _e1153;
let _e1188 = gsS_f((&param_354), (&param_355), (&param_356));
let _e1192 = (((0.05f + (0.33f * exp((((1.9f - _e1153) * (_e1153 - 1.9f)) * 0.45f)))) * _e1188) * exp2((0.8f * _e1170)));
let _e1193 = (_e700 - _e1162);
let _e1194 = (_e1193 > 1.2f);
phi_3015_ = _e1194;
if _e1194 {
phi_3015_ = ((_e1167 - _e674) > ((3f * _e1192) * _e1167));
}
let _e1200 = phi_3015_;
phi_3029_ = _e1200;
if !(_e1200) {
phi_3029_ = ((_e674 - _e1167) > (9f * max((_e1192 * _e1167), 0.0012f)));
}
let _e1208 = phi_3029_;
if _e1208 {
phi_6476_ = _e1134;
phi_6473_ = _e1136;
phi_6470_ = _e1138;
continue;
}
param_357 = 8.5f;
param_358 = 6.5f;
param_359 = _e1153;
let _e1209 = gsS_f((&param_357), (&param_358), (&param_359));
param_360 = 0f;
param_361 = 0.3f;
param_362 = _e1153;
let _e1210 = gsS_f((&param_360), (&param_361), (&param_362));
param_363 = 2f;
param_364 = 1.6f;
param_365 = (_e700 - _e1153);
let _e1212 = gsS_f((&param_363), (&param_364), (&param_365));
let _e1213 = (_e1210 * _e1212);
let _e1221 = (0.5f + (0.35f * sin((((_e1160 * 0.9f) + (_e1152 * 2.7f)) + (_e1154 * 2f)))));
param_366 = _e1160;
param_367 = _e1153;
param_368 = _e1152;
let _e1222 = gsBreak_f((&param_366), (&param_367), (&param_368));
let _e1223 = (_e1222 > 0f);
phi_6394_ = _e1167;
if _e1223 {
param_369 = vec2<f32>(((_e695 * 18f) + _e1152), (_e1154 * 3f));
let _e1228 = noise_f((&param_369));
phi_6394_ = (_e1167 * (1f + (_e1222 * (0.08f * _e1228))));
}
let _e1234 = phi_6394_;
let _e1239 = max(((_e1192 * (0.8f + (0.4f * _e1221))) * _e1234), 0.0012f);
let _e1241 = ((_e1234 - _e674) / _e1239);
let _e1242 = (*p_10)[0u];
let _e1245 = given.uCue;
let _e1248 = ((_e1242 + 0.9f) - (1.8f * (1f - _e1245)));
let _e1267 = given.uHits;
let _e1272 = (_e1153 - 1.5f);
let _e1280 = given.uMic;
let _e1290 = (((((_e714 * (0.7f + (0.6f * _e1221))) + ((_e1245 * exp((((1.6f - _e1153) * (_e1153 - 1.6f)) * 2.5f))) * (0.9f + (1.4f * exp(((-(_e1248) * _e1248) * 7f)))))) + ((1.7f * _e1267) * exp((((-(_e1132) * _e1132) * 45f) - ((_e1272 * _e1272) * 1.5f))))) + ((0.22f + (0.6f * _e1280)) * exp((((5f - _e1153) * (_e1153 - 5f)) * 2f)))) * _e1209);
if (_e1241 > 0f) {
param_370 = 0.6f;
param_371 = 0.9f;
param_372 = _e1241;
let _e1292 = gsS_f((&param_370), (&param_371), (&param_372));
param_373 = _e1160;
param_374 = _e700;
param_375 = _e1152;
let _e1293 = gsBreak_f((&param_373), (&param_374), (&param_375));
param_376 = 1.2f;
param_377 = 0.8f;
param_378 = _e1193;
let _e1299 = gsS_f((&param_376), (&param_377), (&param_378));
param_379 = -0.1f;
param_380 = 0.3f;
param_381 = _e700;
let _e1301 = gsS_f((&param_379), (&param_380), (&param_381));
let _e1302 = ((((_e1292 * _e1293) * exp((_e1193 * -2.2f))) * _e1299) * _e1301);
let _e1303 = max(_e1138, _e1302);
let _e1305 = max(_e1136, (_e1302 * _e1290));
phi_6475_ = _e1305;
phi_6472_ = _e1303;
phi_6448_ = _e1134;
phi_6447_ = 0f;
phi_6446_ = 1f;
if (_e1241 < 1.5f) {
let _e1313 = vec2<f32>(((_e695 * 15f) + (_e1152 * 3f)), ((_e1241 * 1.7f) - (_e1154 * 3f)));
if _e1223 {
param_382 = _e1313;
let _e1314 = noise_f((&param_382));
phi_6415_ = _e1314;
} else {
phi_6415_ = 0.5f;
}
let _e1316 = phi_6415_;
let _e1317 = (_e1222 <= 0f);
if _e1317 {
phi_6416_ = 0.5f;
} else {
param_383 = (((_e1313 * 1.6f) + vec2((_e1316 * 1.5f))) + vec2<f32>(5f, 5f));
let _e1323 = noise_f((&param_383));
phi_6416_ = abs(((2f * _e1323) - 1f));
}
let _e1328 = phi_6416_;
if _e1317 {
phi_6417_ = 0.5f;
} else {
param_384 = ((_e1313 * vec2<f32>(4.1f, 2.6f)) + vec2((_e1316 * 2f)));
let _e1333 = noise_f((&param_384));
phi_6417_ = abs(((2f * _e1333) - 1f));
}
let _e1338 = phi_6417_;
if _e1317 {
phi_6418_ = 0.5f;
} else {
param_385 = (_e1313 * vec2<f32>(11f, 5f));
let _e1340 = noise_f((&param_385));
phi_6418_ = _e1340;
}
let _e1342 = phi_6418_;
let _e1350 = mix(1f, (((0.62f + (0.45f * _e1316)) + (0.22f * _e1328)) + (0.18f * (_e1342 - 0.5f))), _e1222);
let _e1351 = ((1f / _e668) / _e1239);
param_386 = (_e1350 + _e1351);
param_387 = (_e1350 - _e1351);
param_388 = _e1241;
let _e1354 = gsS_f((&param_386), (&param_387), (&param_388));
let _e1356 = ((_e1354 * _e1209) * _e1213);
param_389 = 0f;
param_390 = 0.7f;
param_391 = _e1241;
let _e1357 = gsS_f((&param_389), (&param_390), (&param_391));
let _e1359 = (_e1134 * mix(1f, 0.4f, _e1357));
let _e1360 = gsD;
phi_6434_ = _e1359;
if (_e1360 > 0f) {
param_392 = 0i;
let _e1362 = gsTo_f((&param_392));
param_393 = 0.2f;
param_394 = 1f;
param_395 = _e1241;
let _e1363 = gsS_f((&param_393), (&param_394), (&param_395));
let _e1369 = gsD;
phi_6434_ = mix(_e1359, ((_e1362 * (0.3f + (0.9f * _e1363))) + (_e792 * 0.1f)), vec3(_e1369));
}
let _e1373 = phi_6434_;
param_396 = 0.7f;
param_397 = 1f;
param_398 = _e1241;
let _e1374 = gsS_f((&param_396), (&param_397), (&param_398));
param_399 = 0.55f;
param_400 = 1f;
param_401 = _e1241;
let _e1378 = gsS_f((&param_399), (&param_400), (&param_401));
param_402 = 4f;
param_403 = 2f;
param_404 = _e1162;
let _e1380 = gsS_f((&param_402), (&param_403), (&param_404));
param_405 = (((_e1290 * 0.35f) * _e1378) * _e1380);
param_406 = _e715;
let _e1382 = gsGlow_f((&param_405), (&param_406));
param_407 = -0.35f;
param_408 = 0.65f;
param_409 = _e1328;
let _e1385 = gsS_f((&param_407), (&param_408), (&param_409));
let _e1394 = (0.2f + ((((1.1f * _e1385) * (0.25f + _e1316)) + (0.4f * _e1338)) * (0.5f + (0.8f * _e1342))));
let _e1395 = gsF;
param_410 = 0.5f;
param_411 = 1f;
param_412 = (_e1241 / _e1350);
let _e1405 = gsS_f((&param_410), (&param_411), (&param_412));
param_413 = ((_e1290 * _e1394) * (((1.3f * exp((_e1241 * -2.2f))) + 0.45f) + (0.4f * _e1405)));
param_414 = _e715;
let _e1409 = gsGlow_f((&param_413), (&param_414));
let _e1411 = (1f - _e1356);
param_415 = -0.2f;
param_416 = 0.2f;
param_417 = ((((_e1241 - 1f) + (_e1222 * 1.6f)) + (0.35f * (_e1316 - 0.5f))) + (0.25f * (_e1328 - 0.5f)));
let _e1423 = gsS_f((&param_415), (&param_416), (&param_417));
param_418 = 0f;
param_419 = 0.15f;
param_420 = _e1222;
let _e1424 = gsS_f((&param_418), (&param_419), (&param_420));
let _e1425 = (_e1423 * _e1424);
param_421 = 0f;
param_422 = 0.5f;
param_423 = _e1241;
let _e1428 = gsS_f((&param_421), (&param_422), (&param_423));
phi_6475_ = (_e1305 * _e1411);
phi_6472_ = (_e1303 * _e1411);
phi_6448_ = mix(_e1134, mix((_e1373 + (((vec3<f32>(0.006f, 0.014f, 0.02f) * _e1374) * 0.7f) + _e1382)), (((vec3<f32>(0.0115f, 0.0205f, 0.029f) * _e1395) * _e1394) + _e1409), vec3(_e1425)), vec3((_e1356 * mix(_e1428, 1f, _e1425))));
phi_6447_ = _e1356;
phi_6446_ = _e1350;
}
let _e1434 = phi_6475_;
let _e1436 = phi_6472_;
let _e1438 = phi_6448_;
let _e1440 = phi_6447_;
let _e1442 = phi_6446_;
let _e1446 = max((_e1241 - _e1442), 0f);
param_424 = ((((_e1290 * _e1222) * 0.1f) * exp((_e1446 * -2f))) * (1f - _e1440));
param_425 = _e715;
let _e1453 = gsGlow_f((&param_424), (&param_425));
let _e1456 = given.uSpace;
phi_6477_ = (_e1438 + ((_e1453 * _e1213) * (0.6f + (0.8f * _e1456))));
phi_6474_ = _e1434;
phi_6471_ = _e1436;
} else {
let _e1472 = given.uSpace;
param_426 = 0.44f;
param_427 = 0.7f;
param_428 = (_e1234 / _e674);
let _e1480 = gsS_f((&param_426), (&param_427), (&param_428));
let _e1483 = (_e1290 * _e1222);
param_429 = _e1483;
param_430 = _e715;
let _e1484 = gsGlow_f((&param_429), (&param_430));
param_431 = (_e1483 * 0.8f);
param_432 = _e715;
let _e1489 = gsGlow_f((&param_431), (&param_432));
phi_6477_ = ((_e1134 + ((_e1484 * (((((0.35f + (0.5f * _e1124)) * exp((_e1241 * 0.9f))) * (0.25f + ((1.6f * _e744) * _e744))) + (0.07f * exp((_e1241 * (0.5f - (0.25f * _e1472)))))) * (_e1480 * _e1213))) * 0.8f)) + ((_e1489 * _e1213) * exp((_e1241 * 9f))));
phi_6474_ = _e1136;
phi_6471_ = _e1138;
}
let _e1496 = phi_6477_;
let _e1498 = phi_6474_;
let _e1500 = phi_6471_;
phi_6476_ = _e1496;
phi_6473_ = _e1498;
phi_6470_ = _e1500;
continue;
} else {
break;
}
continuing {
let _e1502 = phi_6476_;
let _e1504 = phi_6473_;
let _e1506 = phi_6470_;
phi_6380_ = _e1502;
phi_6379_ = _e1504;
phi_6378_ = _e1506;
phi_6375_ = (_e1140 + 1i);
}
}
let _e1508 = (*p_10)[0u];
let _e1518 = local_30;
let _e1521 = local_31;
let _e1525 = local_32;
param_433 = (0.08f + ((0.7f * _e1518) * _e1521));
param_434 = (0.02f + (0.3f * _e1525));
param_435 = ((mat2x2<f32>(vec2<f32>(0.83f, -0.56f), vec2<f32>(0.56f, 0.83f)) * vec2<f32>((_e1508 * 26f), (_e727 * 11f))) + ((vec2<f32>(_e722, _e744) - vec2<f32>(0.5f, 0.5f)) * 1.6f));
param_436 = (0.2f * (_e744 - 0.5f));
let _e1530 = gsFoam_f((&param_433), (&param_434), (&param_435), (&param_436));
param_437 = 0.02f;
param_438 = 0.08f;
let _e1532 = local_33;
param_439 = _e1532;
let _e1533 = gsS_f((&param_437), (&param_438), (&param_439));
let _e1534 = (_e1530 * _e1533);
let _e1535 = gsF;
let _e1539 = local_34;
let _e1544 = local_35;
param_440 = (_e1544 * ((_e1534 * 0.7f) + 0.05f));
param_441 = _e715;
let _e1546 = gsGlow_f((&param_440), (&param_441));
let _e1549 = local_36;
let _e1550 = (_e1549 + ((((vec3<f32>(0.006f, 0.009f, 0.012f) * _e1535) * _e1534) * _e1539) + _e1546));
let _e1553 = given.uOwn[4i];
phi_6388_ = _e1550;
if (_e1553 > 0f) {
if (_e700 < 0f) {
param_442 = -1.1f;
param_443 = -0.2f;
param_444 = _e700;
let _e1560 = gsS_f((&param_442), (&param_443), (&param_444));
phi_6383_ = _e1560;
} else {
param_445 = 7f;
param_446 = 2f;
param_447 = _e700;
let _e1561 = gsS_f((&param_445), (&param_446), (&param_447));
phi_6383_ = _e1561;
}
let _e1563 = phi_6383_;
let _e1565 = given.uHits;
let _e1568 = given.uCue;
param_448 = _e1550;
param_449 = (vec2<f32>((_e696 + (_e702 * 0.02f)), _e690) * 1.1f);
param_450 = _e1563;
param_451 = (_e714 + (((2f * _e1565) + _e1568) * exp(((-(_e1132) * _e1132) * 9f))));
param_452 = _e715;
let _e1576 = gsFloes_f((&param_448), (&param_449), (&param_450), (&param_451), (&param_452));
phi_6388_ = _e1576;
}
let _e1578 = phi_6388_;
param_453 = 1f;
param_454 = _e715;
let _e1579 = gsGlow_f((&param_453), (&param_454));
let _e1581 = given.uHigh;
let _e1584 = (*p_10);
param_455 = _e1584;
param_456 = _e674;
param_457 = (0.25f + (0.4f * _e1581));
param_458 = 1f;
let _e1585 = gsSparks_f((&param_455), (&param_456), (&param_457), (&param_458));
let _e1588 = local_37;
return (_e1578 + ((((_e1579 * _e1585) * _e1588) * (0.1f + _e714)) * (0.5f + _e1581)));
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_459: i32;
var param_460: vec2<f32>;
var param_461: vec2<f32>;
var v_1: vec2<f32>;
var param_462: f32;
var param_463: vec3<f32>;
var param_464: vec2<f32>;
var param_465: f32;
var param_466: f32;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: vec2<f32>;
var param_473: f32;
var h_4: vec2<f32>;
var param_474: vec2<f32>;
var h_5: vec2<f32>;
var param_475: vec2<f32>;
var param_476: f32;
var param_477: f32;
var param_478: f32;
var param_479: vec3<f32>;
var phi_6507_: vec3<f32>;
var phi_5371_: bool;
var phi_6514_: vec3<f32>;
var phi_6513_: vec3<f32>;
var phi_6509_: f32;
var phi_6515_: f32;
var phi_6510_: i32;
var phi_6520_: f32;
var local_42: f32;
var phi_6518_: vec3<f32>;
var phi_6519_: vec3<f32>;
var phi_6516_: i32;
var phi_6517_: vec3<f32>;
var local_43: f32;
var local_44: vec3<f32>;
var local_45: vec3<f32>;
let _e480 = given.uOwn[2i];
let _e483 = given.uOwn[0i];
gsD = max(_e483, 0f);
gsE = max(-(_e483), 0f);
let _e489 = given.uOwn[6i];
gsIn = max(_e489, 0f);
gsWh = max(-(_e489), 0f);
let _e493 = gsD;
let _e496 = gsE;
param_459 = 3i;
let _e497 = gsTo_f((&param_459));
let _e502 = gsWh;
gsF = (((vec3<f32>(1f, 1f, 1f) + (vec3<f32>(95f, 56f, 42f) * _e493)) + ((vec3<f32>(0.5f, 0.5f, 0.5f) + (_e497 * vec3<f32>(9f, 6f, 5f))) * _e496)) + (vec3<f32>(9f, 6.5f, 5f) * _e502));
gsHor = (0.2f + (select(0.3f, 0.64f, (_e480 > 0f)) * _e480));
gsK = (1f - (0.58f * max(_e480, 0f)));
let _e514 = given.uOwn[3i];
let _e515 = abs(_e514);
gsVx = (1.7f * exp2((1.6f * _e515)));
gsC = (0.507f * exp2((-1.6f * _e515)));
gsBay = (0.75f * max(-(_e514), 0f));
let _e527 = given.uOwn[1i];
gsGap = (0.4f * exp2((0.8f * _e527)));
let _e532 = given.uVar;
let _e533 = (_e532 < 0.5f);
if _e533 {
let _e534 = (*p_11);
param_460 = _e534;
let _e535 = gsTide_f((&param_460));
phi_6507_ = _e535;
} else {
let _e536 = (*p_11);
param_461 = _e536;
let _e537 = gsWade_f((&param_461));
phi_6507_ = _e537;
}
let _e539 = phi_6507_;
phi_5371_ = _e533;
if _e533 {
let _e541 = given.uHits;
phi_5371_ = (_e541 > 0.005f);
}
let _e544 = phi_5371_;
phi_6513_ = _e539;
if _e544 {
let _e545 = gsAt_f();
let _e547 = given.uHits;
let _e548 = (1f - _e547);
let _e549 = (*p_11);
let _e550 = gsHor;
let _e552 = gsC;
let _e553 = gsVx;
let _e556 = gsBay;
let _e562 = gsK;
let _e567 = (_e549 - vec2<f32>(_e545, ((_e550 + 0.02f) - (((_e552 * (_e553 - _e545)) * exp(((-(_e556) * _e545) * _e545))) / (5.27f * _e562)))));
v_1 = _e567;
let _e569 = v_1[0u];
phi_6514_ = _e539;
if (abs(_e569) < 0.4f) {
param_462 = 1.1f;
param_463 = vec3<f32>(1f, 1f, 1f);
let _e572 = gsGlow_f((&param_462), (&param_463));
param_464 = _e567;
param_465 = _e548;
param_466 = 0.2f;
param_467 = 0.7f;
param_468 = 0.08f;
let _e574 = gsSplash_f((&param_464), (&param_465), (&param_466), (&param_467), (&param_468));
param_469 = -0.03f;
param_470 = 0f;
let _e577 = v_1[1u];
param_471 = _e577;
let _e578 = gsS_f((&param_469), (&param_470), (&param_471));
let _e580 = v_1[0u];
let _e582 = v_1[0u];
let _e588 = v_1[1u];
let _e589 = v_1[1u];
param_472 = ((_e567 * vec2<f32>(70f, 130f)) + vec2<f32>(40f, 40f));
let _e597 = noise_f((&param_472));
let _e601 = v_1[0u];
let _e603 = v_1[0u];
let _e606 = v_1[1u];
let _e607 = v_1[1u];
phi_6514_ = (_e539 + ((_e572 * _e547) * ((((2.2f * _e574) * _e578) + ((1.4f * exp(((((-(_e580) * _e582) * 110f) / (0.3f + (2f * _e548))) - ((_e588 * _e589) * 2600f)))) * (0.4f + _e597))) + (0.3f * exp((((-(_e601) * _e603) * 60f) - ((_e606 * _e607) * 500f)))))));
}
let _e617 = phi_6514_;
phi_6513_ = _e617;
}
let _e619 = phi_6513_;
let _e622 = given.uOwn[7i];
phi_6518_ = _e619;
if (_e622 > 0f) {
if _e533 {
let _e624 = gsK;
let _e625 = gsHor;
let _e627 = (*p_11)[1u];
phi_6509_ = (clamp(-(log2(max((_e624 * (_e625 - _e627)), 0.03f))), 0.5f, 4f) + 3.7f);
} else {
phi_6509_ = 5.3f;
}
let _e636 = phi_6509_;
let _e637 = floor(_e636);
phi_6515_ = 0f;
phi_6510_ = 0i;
loop {
let _e639 = phi_6515_;
let _e641 = phi_6510_;
local_42 = _e639;
if (_e641 < 2i) {
param_473 = 0.4f;
let _e643 = rot_f((&param_473));
let _e644 = (*p_11);
let _e649 = ((_e643 * _e644) * exp2((_e637 + f32(_e641))));
param_474 = floor(_e649);
let _e651 = hash22_f((&param_474));
h_4 = _e651;
let _e655 = ((fract(_e649) - vec2<f32>(0.3f, 0.3f)) - (_e651 * 0.4f));
let _e659 = h_4[0u];
let _e665 = h_4[1u];
if (_e641 == 0i) {
phi_6520_ = ((1f - _e636) + _e637);
} else {
phi_6520_ = (_e636 - _e637);
}
let _e673 = phi_6520_;
local_43 = (_e639 + ((exp((-(dot(_e655, _e655)) * (22f + (30f * _e659)))) * (0.5f + _e665)) * _e673));
continue;
} else {
break;
}
continuing {
let _e766 = local_43;
phi_6515_ = _e766;
phi_6510_ = (_e641 + 1i);
}
}
let _e678 = local_42;
phi_6518_ = mix(_e619, (_e619 * (0.1f + (4.2f * _e678))), vec3(_e622));
}
let _e685 = phi_6518_;
phi_6517_ = _e685;
if (_e622 < 0f) {
phi_6519_ = _e685;
phi_6516_ = 0i;
loop {
let _e688 = phi_6519_;
let _e690 = phi_6516_;
local_45 = _e688;
if (_e690 < 4i) {
let _e692 = f32(_e690);
let _e697 = (0.13f - (0.016f * _e692));
let _e698 = (*p_11);
let _e701 = given.uTime;
let _e705 = (*p_11)[1u];
let _e717 = (((_e698 * (7f * exp2((0.62f * _e692)))) + vec2<f32>(((0.35f * sin((((_e701 * 0.2f) + _e692) + (_e705 * 2f)))) + (_e701 * 0.12f)), (_e701 * 0.5f))) + vec2((_e692 * 7.3f)));
let _e718 = floor(_e717);
param_475 = (_e718 - (floor((_e718 / vec2<f32>(503f, 503f))) * vec2<f32>(503f, 503f)));
let _e723 = hash22_f((&param_475));
h_5 = _e723;
let _e729 = given.uLevel;
let _e732 = gsD;
let _e737 = h_5[0u];
let _e741 = h_5[0u];
param_476 = (_e697 * (0.4f + _e737));
param_477 = ((_e697 * 0.2f) * _e741);
param_478 = length(((fract(_e717) - vec2<f32>(0.25f, 0.25f)) - (_e723 * 0.5f)));
let _e744 = gsS_f((&param_476), (&param_477), (&param_478));
let _e747 = h_5[1u];
local_44 = mix(_e688, (vec3<f32>(0.5f, 0.56f, 0.6f) * ((0.4f + (0.6f * _e729)) + _e732)), vec3((((-(_e622) * _e744) * step(0.45f, fract((_e747 * 9f)))) * 0.75f)));
continue;
} else {
break;
}
continuing {
let _e773 = local_44;
phi_6519_ = _e773;
phi_6516_ = (_e690 + 1i);
}
}
let _e777 = local_45;
phi_6517_ = _e777;
}
let _e757 = phi_6517_;
param_479 = _e757;
let _e758 = screenOf_f((&param_479));
return _e758;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_480: f32;
var phi_6524_: f32;
let _e457 = given.uStand[0u];
param_480 = _e457;
let _e458 = rot_f((&param_480));
let _e459 = (*p_12);
(*p_12) = (_e458 * _e459);
let _e463 = given.uBend[0u];
if (_e463 > 1.5f) {
let _e465 = (6.2831855f / _e463);
let _e466 = (*p_12);
let _e467 = length(_e466);
if (_e467 > 0.00001f) {
let _e470 = (*p_12)[1u];
let _e472 = (*p_12)[0u];
phi_6524_ = atan2(_e470, _e472);
} else {
phi_6524_ = 0f;
}
let _e475 = phi_6524_;
let _e482 = abs(((_e475 - (floor((_e475 / _e465)) * _e465)) - (3.1415927f / _e463)));
(*p_12) = (vec2<f32>(cos(_e482), sin(_e482)) * _e467);
}
let _e489 = given.uBend[1u];
let _e491 = (*p_12);
let _e492 = (*p_12);
let _e497 = (*p_12);
(*p_12) = (_e497 * max(0.2f, (1f + ((0.55f * _e489) * dot(_e491, _e492)))));
let _e501 = given.uBend[2u];
let _e504 = (*p_12)[1u];
let _e507 = given.uTime;
let _e511 = (*p_12)[1u];
let _e519 = (*p_12)[0u];
let _e524 = (*p_12)[0u];
let _e533 = (*p_12);
(*p_12) = (_e533 + (vec2<f32>((sin(((_e504 * 9f) + (_e507 * 0.53f))) + (0.6f * sin(((_e511 * 21f) - (_e507 * 0.71f))))), (sin(((_e519 * 8f) - (_e507 * 0.47f))) + (0.6f * sin(((_e524 * 19f) + (_e507 * 0.67f)))))) * (0.02f * _e501)));
let _e535 = (*p_12);
let _e538 = given.uStand[3u];
let _e542 = given.uStand;
return ((_e535 / vec2(_e538)) + _e542.yz);
}
fn main_1() {
var param_481: vec2<f32>;
var param_482: vec2<f32>;
var param_483: vec3<f32>;
var param_484: vec2<f32>;
var param_485: vec3<f32>;
var param_486: f32;
var param_487: vec3<f32>;
var param_488: vec2<f32>;
var phi_6290_: vec2<f32>;
var phi_6291_: vec3<f32>;
gsHor = 0.2f;
gsVx = 1.7f;
gsC = 0.507f;
gsK = 1f;
gsGap = 0.4f;
gsBay = 0f;
let _e462 = gl_FragCoord_1[0u];
let _e465 = given.uRes[1u];
let _e467 = gl_FragCoord_1[1u];
let _e469 = gl_FragCoord_1;
let _e474 = vec4<f32>(_e462, (_e465 - _e467), _e469.z, _e469.w).xy;
let _e476 = given.uRes;
let _e480 = ((_e474 - (_e476 * 0.5f)) / vec2(_e465));
let _e482 = given.uSize;
let _e485 = (_e480 / vec2((0.5f + _e482)));
let _e487 = given.uWorld;
let _e488 = (_e487 > 0.5f);
phi_6290_ = _e485;
if _e488 {
param_481 = _e485;
let _e489 = worldStand_f((&param_481));
phi_6290_ = _e489;
}
let _e491 = phi_6290_;
param_482 = _e491;
let _e492 = render_f((&param_482));
let _e493 = max(_e492, vec3<f32>(0f, 0f, 0f));
phi_6291_ = _e493;
if _e488 {
param_483 = _e493;
param_484 = _e480;
let _e494 = worldColour_f((&param_483), (&param_484));
phi_6291_ = _e494;
}
let _e496 = phi_6291_;
param_485 = _e496;
let _e498 = given.uHue;
param_486 = _e498;
let _e499 = hueShift_f((&param_485), (&param_486));
param_487 = _e499;
let _e500 = grade_f((&param_487));
let _e502 = given.uTime;
param_488 = (_e474 + vec2((fract(_e502) * 91.7f)));
let _e507 = hash21_f((&param_488));
let _e512 = clamp((_e500 + vec3(((_e507 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e512.x, _e512.y, _e512.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
