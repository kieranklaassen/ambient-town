const table_0: array<f32, 5> = array<f32, 5>(0.059f, -0.018f, -0.033f, 0.065f, -0.063f);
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
var<private> baCl: vec3<f32>;
var<private> baRow: f32;
var<private> baF: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> baTwist: f32;
var<private> baAir: f32;
var<private> baB: bool;
var<private> baSag: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> baN: array<vec3<f32>, 5>;
var<private> baC: array<f32, 5>;
var<private> baH: array<f32, 5>;
var<private> baT: array<f32, 5>;
var<private> baSide: f32;
var<private> baPx: f32;
var<private> baWr: f32;
var<private> baSnap: f32;
var<private> baGain: f32;
var<private> baK: array<vec4<f32>, 5>;
var<private> baSwing: array<f32, 5>;
var<private> baL: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e475 = (*p);
(*p) = fract((_e475 * vec2<f32>(105.354f, 406.228f)));
let _e478 = (*p);
let _e479 = (*p);
let _e482 = (*p);
(*p) = (_e482 + vec2(dot(_e478, (_e479 + vec2<f32>(47.04f, 47.04f)))));
let _e486 = (*p)[0u];
let _e488 = (*p)[1u];
return fract((_e486 * _e488));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e475 = (*c);
let _e483 = (*c)[2u];
let _e487 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e475.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e487)) * _e483);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e477 = (*c_1);
let _e482 = (*c_1);
let _e488 = (*c_1)[2u];
let _e490 = (*c_1)[1u];
let _e493 = mix(vec4<f32>(_e477.z, _e477.y, -1f, 0.6666667f), vec4<f32>(_e482.y, _e482.z, 0f, -0.33333334f), vec4(step(_e488, _e490)));
q = _e493;
let _e496 = (*c_1)[0u];
let _e501 = (*c_1)[0u];
let _e506 = q[0u];
let _e507 = (*c_1)[0u];
r = mix(vec4<f32>(_e493.x, _e493.y, _e493.w, _e496), vec4<f32>(_e501, _e493.y, _e493.z, _e493.x), vec4(step(_e506, _e507)));
let _e512 = r[0u];
let _e514 = r[3u];
let _e516 = r[1u];
let _e518 = (_e512 - min(_e514, _e516));
let _e520 = r[2u];
let _e521 = r[3u];
let _e522 = r[1u];
let _e529 = r[0u];
let _e532 = r[0u];
return vec3<f32>(abs((_e520 + ((_e521 - _e522) / ((6f * _e518) + 0.000001f)))), (_e518 / (_e529 + 0.000001f)), _e532);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6470_: bool;
let _e479 = given.uCalm;
let _e480 = (_e479 <= 0f);
phi_6470_ = _e480;
if _e480 {
let _e482 = given.uPull;
phi_6470_ = (_e482 <= 0f);
}
let _e485 = phi_6470_;
if _e485 {
let _e486 = (*c_2);
return _e486;
}
let _e487 = (*c_2);
param = _e487;
let _e488 = gradeToHsv_f((&param));
h = _e488;
let _e490 = given.uArcMid;
let _e492 = given.uArcWide;
let _e494 = h[0u];
let _e502 = h[1u];
let _e505 = h[2u];
param_1 = vec3<f32>(fract((_e490 + (_e492 * sin((6.2831855f * (_e494 - 0.32f)))))), (_e502 * 0.9f), _e505);
let _e507 = gradeToRgb_f((&param_1));
let _e508 = (*c_2);
let _e510 = given.uPull;
(*c_2) = mix(_e508, _e507, vec3(_e510));
let _e513 = (*c_2);
let _e515 = (*c_2);
(*c_2) = mix(_e515, vec3(dot(_e513, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e479));
let _e519 = min(_e479, 0.5f);
let _e520 = (*c_2);
return ((_e520 * (1f - (0.2f * _e519))) + vec3((0.024f * _e519)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e476 = (*turn);
let _e477 = (_e476 * 6.2831855f);
let _e478 = cos(_e477);
let _e479 = (*c_3);
let _e481 = (*c_3);
let _e486 = (*c_3);
return (((_e479 * _e478) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e481) * sin(_e477))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e486)) * (1f - _e478)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e475 = (*c_4);
return dot(_e475, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7545_: f32;
var phi_7546_: vec3<f32>;
var phi_7547_: f32;
let _e479 = (*c_5);
let _e483 = given.uTouch[0u];
(*c_5) = (min(_e479, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e483)));
let _e487 = (*c_5);
let _e490 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e487, vec3((1f + (select(1.1f, 0.7f, (_e490 < 0f)) * _e490)))), vec3<f32>(0f, 0f, 0f));
let _e498 = (*c_5);
param_2 = _e498;
let _e499 = worldLight_f((&param_2));
let _e502 = given.uTouch[3u];
phi_7545_ = _e499;
if (_e502 > 0f) {
let _e504 = (*c_5);
(*c_5) = max((_e504 + vec3((_e502 * (1f - (2f * min(_e499, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e512 = (*c_5);
param_3 = _e512;
let _e513 = worldLight_f((&param_3));
phi_7545_ = _e513;
}
let _e515 = phi_7545_;
let _e517 = given.uToned;
if (_e517 > 0f) {
let _e519 = clamp(_e515, 0f, 1f);
if (_e519 < 0.5f) {
let _e523 = given.uTones[0i];
let _e526 = given.uTones[1i];
phi_7546_ = mix(_e523, _e526, vec3(smoothstep(0f, 0.5f, _e519)));
} else {
let _e532 = given.uTones[1i];
let _e535 = given.uTones[2i];
phi_7546_ = mix(_e532, _e535, vec3(smoothstep(0.5f, 1f, _e519)));
}
let _e540 = phi_7546_;
let _e541 = (*c_5);
(*c_5) = mix(_e541, _e540, vec3(_e517));
}
let _e544 = (*c_5);
param_4 = _e544;
let _e545 = worldLight_f((&param_4));
let _e547 = (*c_5);
let _e550 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e545), _e547, vec3((1f + (select(1.2f, 1f, (_e550 < 0f)) * _e550)))), vec3<f32>(0f, 0f, 0f));
let _e560 = given.uMist[3u];
if (_e560 > 0f) {
let _e563 = (*p_1)[1u];
let _e565 = clamp((0.5f + _e563), 0f, 1f);
let _e567 = given.uMistFrom;
if (_e567 < 0f) {
phi_7547_ = mix(1f, (1f - _e565), -(_e567));
} else {
phi_7547_ = mix(1f, _e565, _e567);
}
let _e574 = phi_7547_;
let _e575 = (*c_5);
let _e577 = given.uMist;
(*c_5) = mix(_e575, _e577.xyz, vec3(clamp((_e560 * mix(1f, (1.4f * _e574), abs(_e567))), 0f, 1f)));
}
let _e586 = (*c_5);
let _e588 = given.uEdge;
let _e589 = (*p_1);
return (_e586 * (1f - (_e588 * smoothstep(0.3f, 1.05f, length((_e589 * vec2<f32>(0.8f, 1.1f)))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_460_: bool;
var phi_467_: bool;
var phi_474_: bool;
let _e476 = (*uv)[0u];
let _e477 = (_e476 < 0f);
phi_460_ = _e477;
if !(_e477) {
let _e479 = (*uv)[0u];
phi_460_ = (_e479 > 1f);
}
let _e482 = phi_460_;
phi_467_ = _e482;
if !(_e482) {
let _e485 = (*uv)[1u];
phi_467_ = (_e485 < 0f);
}
let _e488 = phi_467_;
phi_474_ = _e488;
if !(_e488) {
let _e491 = (*uv)[1u];
phi_474_ = (_e491 > 1f);
}
let _e494 = phi_474_;
if _e494 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e495 = (*uv);
let _e496 = textureSample(uMapT, uMapS, _e495);
return _e496;
}
fn baSkew_f(q_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e475 = (*q_1);
let _e477 = (*q_1);
let _e479 = (*q_1);
return vec3<f32>(dot(_e475, vec3<f32>(0.6f, 0.5f, 0.62f)), dot(_e477, vec3<f32>(-0.71f, 0.7f, 0.1f)), dot(_e479, vec3<f32>(-0.37f, -0.5f, 0.78f)));
}
fn hash31_f(p_2: ptr<function, vec3<f32>>) -> f32 {
let _e475 = (*p_2);
(*p_2) = fract((_e475 * 0.1031f));
let _e478 = (*p_2);
let _e479 = (*p_2);
let _e483 = (*p_2);
(*p_2) = (_e483 + vec3(dot(_e478, (_e479.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e487 = (*p_2)[0u];
let _e489 = (*p_2)[1u];
let _e492 = (*p_2)[2u];
return fract(((_e487 + _e489) * _e492));
}
fn noise_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_5: vec3<f32>;
var param_6: vec3<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
let _e484 = (*p_3);
let _e485 = floor(_e484);
let _e486 = (*p_3);
let _e487 = fract(_e486);
f = ((_e487 * _e487) * (vec3<f32>(3f, 3f, 3f) - (_e487 * 2f)));
param_5 = _e485;
let _e492 = hash31_f((&param_5));
param_6 = (_e485 + vec3<f32>(1f, 0f, 0f));
let _e494 = hash31_f((&param_6));
let _e496 = f[0u];
param_7 = (_e485 + vec3<f32>(0f, 1f, 0f));
let _e499 = hash31_f((&param_7));
param_8 = (_e485 + vec3<f32>(1f, 1f, 0f));
let _e501 = hash31_f((&param_8));
let _e502 = f[0u];
let _e505 = f[1u];
param_9 = (_e485 + vec3<f32>(0f, 0f, 1f));
let _e508 = hash31_f((&param_9));
param_10 = (_e485 + vec3<f32>(1f, 0f, 1f));
let _e510 = hash31_f((&param_10));
let _e511 = f[0u];
param_11 = (_e485 + vec3<f32>(0f, 1f, 1f));
let _e514 = hash31_f((&param_11));
param_12 = (_e485 + vec3<f32>(1f, 1f, 1f));
let _e516 = hash31_f((&param_12));
let _e517 = f[0u];
let _e519 = f[1u];
let _e522 = f[2u];
return mix(mix(mix(_e492, _e494, _e496), mix(_e499, _e501, _e502), _e505), mix(mix(_e508, _e510, _e511), mix(_e514, _e516, _e517), _e519), _e522);
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e477 = (*b);
let _e478 = (*a);
let _e481 = (*k);
let _e484 = clamp((0.5f + ((0.5f * (_e477 - _e478)) / _e481)), 0f, 1f);
let _e485 = (*b);
let _e486 = (*a);
let _e488 = (*k);
return (mix(_e485, _e486, _e484) - ((_e488 * _e484) * (1f - _e484)));
}
fn baWalls_f(q_2: ptr<function, vec3<f32>>) -> f32 {
var a_1: vec3<f32>;
let _e477 = (*q_2)[0u];
let _e479 = (*q_2)[0u];
let _e482 = (*q_2)[1u];
let _e486 = (*q_2)[2u];
a_1 = max(vec3<f32>((_e477 - -0.97f), (0.9f - _e479), (0.64f - _e482)), (vec3<f32>(-1.26f, -1.3f, -1.2f) - vec3(_e486)));
let _e491 = a_1[0u];
let _e493 = a_1[1u];
let _e496 = a_1[2u];
return min(min(_e491, _e493), _e496);
}
fn baBag_f(q_3: ptr<function, vec3<f32>>, y0_: ptr<function, f32>, P: ptr<function, f32>) -> f32 {
var r_1: vec3<f32>;
var a_2: vec3<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var phi_6641_: vec3<f32>;
var phi_6642_: f32;
var phi_6643_: f32;
let _e482 = baAir;
let _e483 = (*q_3);
(*q_3) = (_e483 / vec3(_e482));
let _e487 = (*q_3)[0u];
let _e488 = (_e487 * 1.6f);
let _e494 = (*q_3)[1u];
let _e497 = baB;
if _e497 {
phi_6641_ = vec3<f32>(1.46f, 1.12f, 1.33f);
} else {
let _e499 = (*q_3)[1u];
let _e502 = (*q_3)[0u];
let _e505 = (*q_3)[1u];
phi_6641_ = vec3<f32>((1.1f + ((0.3f * (_e488 / sqrt((1f + (_e488 * _e488))))) * _e499)), (1.06f + ((0.16f * (_e502 - 0.3f)) * clamp((_e505 * 1.5f), 0f, 1f))), 1f);
}
let _e512 = phi_6641_;
r_1 = _e512;
let _e513 = baSag;
let _e519 = (_e512.xz * (1f + ((0.12f + (0.2f * _e513)) * clamp((-0.15f - _e494), 0f, 1f))));
r_1[0u] = _e519.x;
r_1[2u] = _e519.y;
let _e524 = baSag;
let _e528 = r_1[1u];
r_1[1u] = (_e528 * (1f - (0.06f * _e524)));
let _e532 = given.uOwn[0i];
if (_e532 > 0f) {
let _e535 = (*q_3)[1u];
let _e537 = baB;
let _e542 = r_1;
let _e544 = (_e542.xz * (1f - ((0.42f * _e532) * clamp((_e535 - 0.1f), select(-0.5f, -0.1f, _e537), 1f))));
r_1[0u] = _e544.x;
r_1[2u] = _e544.y;
}
let _e547 = (*q_3);
let _e548 = r_1;
let _e549 = (_e547 / _e548);
let _e550 = (_e549 * _e549);
a_2 = _e550;
let _e552 = a_2[0u];
let _e554 = a_2[1u];
let _e557 = a_2[2u];
let _e565 = (*P);
let _e566 = (((sqrt(mix(((_e552 + _e554) + _e557), sqrt(dot(_e550, _e550)), 0.6f)) - 1f) * 0.95f) * _e565);
let _e569 = given.uOwn[1i];
phi_6642_ = _e566;
if (_e569 > 0f) {
let _e571 = (*q_3);
let _e573 = length(_e571.xz);
let _e574 = (*q_3)[0u];
let _e576 = (*q_3)[2u];
let _e581 = abs(sin((4.5f * atan2(_e574, (_e576 + 0.00001f)))));
phi_6642_ = ((_e566 - ((((0.15f * _e569) * (sqrt(((((_e581 * _e581) * 0.4f) + (_e581 * 0.6f)) + 0.02f)) - 0.75f)) * _e573) / (_e573 + 0.3f))) * (1f - (0.2f * _e569)));
}
let _e599 = phi_6642_;
phi_6643_ = _e599;
if (_e569 < 0f) {
let _e601 = a_2;
let _e603 = (_e601 * (_e601 * 2.2f));
a_2 = _e603;
let _e611 = (*P);
phi_6643_ = mix(_e599, (((sqrt(sqrt(sqrt((dot(_e603, _e603) + 0.000001f)))) - 1f) * 0.9f) * _e611), -(_e569));
}
let _e616 = phi_6643_;
let _e618 = (*y0_);
let _e619 = baF;
param_13 = -(_e616);
param_14 = (_e618 - _e619);
param_15 = 0.16f;
let _e621 = smin_f((&param_13), (&param_14), (&param_15));
return -(_e621);
}
fn baTie_f(q_4: ptr<function, vec3<f32>>, P_1: ptr<function, f32>, o: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, c_6: ptr<function, f32>, h_1: ptr<function, f32>, tight: ptr<function, f32>) {
let _e481 = (*n);
let _e482 = (*o);
let _e483 = dot(_e481, _e482);
let _e484 = (*c_6);
let _e487 = (*h_1);
let _e492 = (1f / (1f + (6f * max((abs((_e483 - _e484)) - _e487), 0f))));
let _e493 = (*tight);
let _e495 = ((_e493 * _e492) * _e492);
let _e496 = (*o);
let _e497 = (*n);
let _e503 = (*q_4);
(*q_4) = (_e503 + ((_e496 - (_e497 * _e483)) * (_e495 + (_e495 * _e495))));
let _e505 = (*P_1);
(*P_1) = min(_e505, (1f - _e495));
return;
}
fn baTurn_f(q_5: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e475 = baTwist;
let _e477 = (*q_5)[1u];
let _e478 = (_e475 * _e477);
let _e479 = (*q_5);
let _e482 = (*q_5)[2u];
let _e485 = (*q_5)[0u];
let _e492 = ((_e479.xz + (vec2<f32>(-(_e482), _e485) * _e478)) * (1f - ((0.5f * _e478) * _e478)));
(*q_5)[0u] = _e492.x;
(*q_5)[2u] = _e492.y;
let _e495 = (*q_5);
return _e495;
}
fn baBody_f(q0_: ptr<function, vec3<f32>>) -> f32 {
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: f32;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: vec3<f32>;
var param_25: f32;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec3<f32>;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: vec3<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var phi_6644_: f32;
let _e518 = (*q0_);
param_16 = _e518;
let _e519 = baTurn_f((&param_16));
param_17 = _e519;
param_18 = 1f;
param_19 = _e519;
let _e521 = baN[0i];
param_20 = _e521;
let _e523 = baC[0i];
param_21 = _e523;
let _e525 = baH[0i];
param_22 = _e525;
let _e527 = baT[0i];
param_23 = _e527;
baTie_f((&param_17), (&param_18), (&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
let _e528 = param_17;
let _e529 = param_18;
param_24 = _e528;
param_25 = _e529;
param_26 = _e519;
let _e531 = baN[1i];
param_27 = _e531;
let _e533 = baC[1i];
param_28 = _e533;
let _e535 = baH[1i];
param_29 = _e535;
let _e537 = baT[1i];
param_30 = _e537;
baTie_f((&param_24), (&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
let _e538 = param_24;
let _e539 = param_25;
param_31 = _e538;
param_32 = _e539;
param_33 = _e519;
let _e541 = baN[2i];
param_34 = _e541;
let _e543 = baC[2i];
param_35 = _e543;
let _e545 = baH[2i];
param_36 = _e545;
let _e547 = baT[2i];
param_37 = _e547;
baTie_f((&param_31), (&param_32), (&param_33), (&param_34), (&param_35), (&param_36), (&param_37));
let _e548 = param_31;
let _e549 = param_32;
param_38 = _e548;
param_39 = _e549;
param_40 = _e519;
let _e551 = baN[3i];
param_41 = _e551;
let _e553 = baC[3i];
param_42 = _e553;
let _e555 = baH[3i];
param_43 = _e555;
let _e557 = baT[3i];
param_44 = _e557;
baTie_f((&param_38), (&param_39), (&param_40), (&param_41), (&param_42), (&param_43), (&param_44));
let _e558 = param_38;
let _e559 = param_39;
param_45 = _e558;
param_46 = _e559;
param_47 = _e519;
let _e561 = baN[4i];
param_48 = _e561;
let _e563 = baC[4i];
param_49 = _e563;
let _e565 = baH[4i];
param_50 = _e565;
let _e567 = baT[4i];
param_51 = _e567;
baTie_f((&param_45), (&param_46), (&param_47), (&param_48), (&param_49), (&param_50), (&param_51));
let _e568 = param_45;
let _e569 = param_46;
param_52 = _e568;
let _e571 = (*q0_)[1u];
param_53 = _e571;
param_54 = _e569;
let _e572 = baBag_f((&param_52), (&param_53), (&param_54));
let _e573 = baB;
if _e573 {
let _e575 = (*q0_);
param_55 = _e575;
let _e576 = baWalls_f((&param_55));
param_56 = -(_e572);
param_57 = (_e576 - 0.012f);
param_58 = 0.14f;
let _e578 = smin_f((&param_56), (&param_57), (&param_58));
phi_6644_ = -(_e578);
} else {
phi_6644_ = _e572;
}
let _e581 = phi_6644_;
return _e581;
}
fn baShade_f(q_6: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> f32 {
var param_59: vec3<f32>;
var phi_6681_: f32;
var phi_6680_: f32;
var phi_6679_: i32;
var phi_6682_: f32;
var local: f32;
var local_1: f32;
phi_6681_ = 0.06f;
phi_6680_ = 1f;
phi_6679_ = 0i;
loop {
let _e478 = phi_6681_;
let _e480 = phi_6680_;
let _e482 = phi_6679_;
phi_6682_ = _e480;
if (_e482 < 5i) {
let _e484 = (*q_6);
let _e485 = baL;
param_59 = (_e484 + (_e485 * _e478));
let _e488 = baBody_f((&param_59));
let _e490 = (*soft);
let _e494 = min(_e480, (0.5f + (((0.5f * _e488) * _e490) / _e478)));
local_1 = _e494;
if (_e494 < 0.02f) {
phi_6682_ = _e494;
break;
}
local = (_e478 * 1.87f);
continue;
} else {
break;
}
continuing {
let _e503 = local;
phi_6681_ = _e503;
let _e506 = local_1;
phi_6680_ = _e506;
phi_6679_ = (_e482 + 1i);
}
}
let _e499 = phi_6682_;
return smoothstep(0f, 1f, _e499);
}
fn baStrap_f(k_1: ptr<function, i32>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, soft_1: ptr<function, f32>, uv_1: ptr<function, vec3<f32>>) -> f32 {
var b_1: vec4<f32>;
var q_7: vec3<f32>;
var phi_1730_: bool;
var phi_1740_: bool;
var phi_6676_: f32;
var phi_6675_: i32;
var local_2: f32;
var local_3: f32;
let _e482 = (*k_1);
let _e484 = baK[_e482];
b_1 = _e484;
let _e486 = b_1[2u];
let _e488 = (*ro)[2u];
let _e491 = (*ro)[1u];
let _e493 = b_1[1u];
let _e498 = (*rd)[2u];
let _e500 = (*rd)[1u];
let _e503 = (((_e486 - _e488) + (0.16f * (_e491 - _e493))) / (_e498 - (0.16f * _e500)));
let _e504 = (*ro);
let _e505 = (*rd);
q_7 = (_e504 + (_e505 * _e503));
let _e508 = b_1[1u];
let _e510 = q_7[1u];
let _e511 = (_e508 - _e510);
let _e513 = q_7[0u];
let _e515 = b_1[0u];
(*uv_1) = vec3<f32>(0f, _e511, (_e513 - _e515));
let _e520 = ((_e503 > 0f) && (_e511 > -0.03f));
phi_1730_ = _e520;
if _e520 {
let _e522 = b_1[3u];
phi_1730_ = (_e511 < (_e522 + 0.1f));
}
let _e526 = phi_1730_;
phi_1740_ = _e526;
if _e526 {
let _e527 = q_7[0u];
let _e528 = b_1[0u];
phi_1740_ = (abs((_e527 - _e528)) < 0.26f);
}
let _e533 = phi_1740_;
phi_6676_ = 0f;
phi_6675_ = select(0i, 1i, _e533);
loop {
let _e536 = phi_6676_;
let _e538 = phi_6675_;
local_2 = _e536;
if (_e538 > 0i) {
let _e540 = (*k_1);
let _e541 = f32(_e540);
let _e543 = b_1[3u];
let _e544 = (_e511 / _e543);
let _e545 = (_e544 * _e544);
let _e546 = q_7[0u];
let _e547 = b_1[0u];
let _e549 = (*k_1);
let _e551 = table_0[_e549];
let _e554 = (*k_1);
let _e556 = baSwing[_e554];
let _e563 = ((((_e546 - _e547) - (_e551 * _e511)) - (_e545 * _e556)) - (0.03f * sin(((_e511 * 5f) + _e541))));
let _e564 = (*k_1);
let _e566 = baH[_e564];
let _e573 = (_e566 * (0.49f + (0.25f * cos((_e545 * (1.2f + (0.4f * _e541)))))));
(*uv_1)[0u] = (_e563 / _e573);
let _e578 = b_1[3u];
let _e583 = q_7[1u];
let _e584 = baF;
let _e589 = (*soft_1);
local_3 = clamp((0.5f + ((0.5f * min(min((_e573 - abs(_e563)), ((_e578 - _e511) - (0.3f * _e563))), min(_e511, (_e583 - _e584)))) / _e589)), 0f, 1f);
continue;
} else {
break;
}
continuing {
let _e600 = local_3;
phi_6676_ = _e600;
phi_6675_ = (_e538 - 1i);
}
}
let _e595 = local_2;
return _e595;
}
fn baDye_f(k_2: ptr<function, i32>) -> vec3<f32> {
let _e475 = (*k_2);
let _e478 = given.uKind[_e475];
let _e482 = max(mix(vec3(dot(_e478, vec3<f32>(0.3f, 0.59f, 0.11f))), _e478, vec3<f32>(1.2f, 1.2f, 1.2f)), vec3<f32>(0f, 0f, 0f));
let _e484 = (*k_2);
return (((_e482 * _e482) * select(0.5f, 0.2f, (_e484 == 2i))) + vec3<f32>(0.015f, 0.015f, 0.015f));
}
fn baTuft_f(q_8: ptr<function, vec3<f32>>) -> vec4<f32> {
let _e475 = (*q_8);
let _e477 = baSide;
let _e479 = (*q_8);
let _e483 = (*q_8)[1u];
let _e485 = (*q_8)[2u];
let _e490 = ((atan2(_e483, (0.0001f - _e485)) + 1.1f) * 6.451613f);
let _e492 = clamp(floor(_e490), 0f, 15f);
let _e494 = ((_e490 - _e492) - 0.5f);
let _e497 = cos((3.1415927f * clamp(_e494, -0.5f, 0.5f)));
return vec4<f32>((dot(_e475, vec3<f32>(0.982f, -0.19f, 0f)) + _e477), ((_e494 * 0.155f) * length(_e479.yz)), _e492, (((_e497 * _e497) * _e497) * _e497));
}
fn noise_ff(p_4: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
let _e480 = (*p_4);
let _e481 = floor(_e480);
let _e482 = (*p_4);
let _e483 = fract(_e482);
f_1 = ((_e483 * _e483) * (vec2<f32>(3f, 3f) - (_e483 * 2f)));
param_60 = _e481;
let _e488 = hash21_f((&param_60));
param_61 = (_e481 + vec2<f32>(1f, 0f));
let _e490 = hash21_f((&param_61));
let _e492 = f_1[0u];
param_62 = (_e481 + vec2<f32>(0f, 1f));
let _e495 = hash21_f((&param_62));
param_63 = (_e481 + vec2<f32>(1f, 1f));
let _e497 = hash21_f((&param_63));
let _e498 = f_1[0u];
let _e501 = f_1[1u];
return mix(mix(_e488, _e490, _e492), mix(_e495, _e497, _e498), _e501);
}
fn baFold_f(h_2: ptr<function, f32>, bare: ptr<function, f32>, up: ptr<function, f32>, q_9: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, c_7: ptr<function, f32>, wide: ptr<function, f32>, tight_1: ptr<function, f32>, seed: ptr<function, f32>) {
var e: vec3<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var phi_6646_: f32;
var phi_6645_: i32;
var phi_6649_: f32;
var phi_6647_: i32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
let _e486 = (*n_1);
let _e487 = (*q_9);
let _e489 = (*c_7);
let _e490 = (dot(_e486, _e487) - _e489);
let _e492 = (*wide);
let _e493 = (abs(_e490) - _e492);
phi_6646_ = _e493;
phi_6645_ = select(0i, 1i, (_e493 < 0.32f));
loop {
let _e497 = phi_6646_;
let _e499 = phi_6645_;
if (_e499 > 0i) {
let _e504 = (*bare);
(*bare) = (_e504 * clamp(((_e497 + 0.004f) * 60f), 0f, 1f));
let _e506 = (*up);
let _e507 = baPx;
(*up) = max(_e506, clamp((0.5f - (_e497 / max(0.0083f, (1.5f * _e507)))), 0f, 1f));
let _e514 = max(_e497, 0f);
let _e515 = (*q_9);
let _e516 = (*n_1);
let _e518 = (_e515 - (_e516 * _e490));
e = (_e518 / vec3((length(_e518) + 0.001f)));
let _e524 = e[0u];
let _e526 = (*n_1)[1u];
let _e529 = e[1u];
let _e531 = (*n_1)[0u];
let _e535 = e[2u];
let _e537 = (*seed);
let _e543 = ((vec2<f32>(((_e524 * _e526) - (_e529 * _e531)), _e535) + vec2(_e537)) + vec2(select(0f, 3.1f, (_e490 > 0f))));
param_64 = ((_e543 * 5.5f) + vec2((_e490 * 0.8f)));
let _e548 = noise_ff((&param_64));
let _e550 = ((2f * _e548) - 1f);
local_5 = _e514;
phi_6649_ = 0f;
phi_6647_ = select(0i, 1i, (_e514 < 0.15f));
loop {
let _e557 = phi_6649_;
let _e559 = phi_6647_;
local_4 = _e557;
if (_e559 > 0i) {
param_65 = ((_e543 * 12f) + vec2<f32>(5f, 5f));
let _e563 = noise_ff((&param_65));
local_6 = ((abs(((2f * _e563) - 1f)) - 0.4f) * (1f - (6.7f * _e514)));
continue;
} else {
break;
}
continuing {
let _e603 = local_6;
phi_6649_ = _e603;
phi_6647_ = (_e559 - 1i);
}
}
let _e572 = (*tight_1);
let _e575 = baWr;
let _e583 = (1f / (1f + (_e514 * 8f)));
let _e588 = local_4;
let _e594 = (*h_2);
(*h_2) = (_e594 + (((((0.45f + (1.6f * _e572)) + (0.4f * _e575)) * (1f - (3.12f * _e514))) * _e583) * ((0.09f * (sqrt(((_e550 * _e550) + 0.012f)) - 0.4f)) + (((0.05f * _e588) * _e583) * _e583))));
continue;
} else {
break;
}
continuing {
let _e599 = local_5;
phi_6646_ = _e599;
phi_6645_ = (_e499 - 1i);
}
}
return;
}
fn baFine_f(q0_1: ptr<function, vec3<f32>>) -> f32 {
var q_10: vec3<f32>;
var param_66: vec3<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec2<f32>;
var u: vec4<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var param_120: vec3<f32>;
var phi_6651_: f32;
var phi_6653_: f32;
var phi_6652_: i32;
var local_7: f32;
var phi_6658_: f32;
var phi_6655_: i32;
var phi_6657_: f32;
var phi_6656_: i32;
var phi_6671_: f32;
var phi_6670_: i32;
var local_8: f32;
var local_9: f32;
var phi_6659_: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e532 = (*q0_1);
param_66 = _e532;
let _e533 = baTurn_f((&param_66));
q_10 = _e533;
let _e535 = baN[4i];
let _e538 = baC[4i];
let _e540 = abs((dot(_e535, _e533) - _e538));
param_67 = 0f;
param_68 = 1f;
param_69 = 0f;
param_70 = _e533;
let _e542 = baN[0i];
param_71 = _e542;
let _e544 = baC[0i];
param_72 = _e544;
let _e546 = baH[0i];
param_73 = _e546;
let _e548 = baT[0i];
param_74 = _e548;
param_75 = 0f;
baFold_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
let _e549 = param_67;
let _e550 = param_68;
let _e551 = param_69;
param_76 = _e549;
param_77 = _e550;
param_78 = _e551;
param_79 = _e533;
let _e553 = baN[1i];
param_80 = _e553;
let _e555 = baC[1i];
param_81 = _e555;
let _e557 = baH[1i];
param_82 = _e557;
let _e559 = baT[1i];
param_83 = _e559;
param_84 = 7.3f;
baFold_f((&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
let _e560 = param_76;
let _e561 = param_77;
let _e562 = param_78;
param_85 = _e560;
param_86 = _e561;
param_87 = _e562;
param_88 = _e533;
let _e564 = baN[2i];
param_89 = _e564;
let _e566 = baC[2i];
param_90 = _e566;
let _e568 = baH[2i];
param_91 = _e568;
let _e570 = baT[2i];
param_92 = _e570;
param_93 = 14.6f;
baFold_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
let _e571 = param_85;
let _e572 = param_86;
let _e573 = param_87;
param_94 = _e571;
param_95 = _e572;
param_96 = _e573;
param_97 = _e533;
let _e575 = baN[3i];
param_98 = _e575;
let _e577 = baC[3i];
param_99 = _e577;
let _e579 = baH[3i];
param_100 = _e579;
let _e581 = baT[3i];
param_101 = _e581;
param_102 = 21.9f;
baFold_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
let _e582 = param_94;
let _e583 = param_95;
let _e584 = param_96;
param_103 = _e582;
param_104 = _e583;
param_105 = _e584;
param_106 = _e533;
let _e585 = baN[4i];
param_107 = _e585;
let _e586 = baC[4i];
param_108 = _e586;
let _e588 = baH[4i];
param_109 = _e588;
let _e590 = baT[4i];
param_110 = _e590;
param_111 = 29.2f;
baFold_f((&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
let _e591 = param_103;
let _e592 = param_104;
let _e593 = param_105;
let _e594 = baB;
if _e594 {
let _e595 = (*q0_1);
param_112 = _e595;
let _e596 = baWalls_f((&param_112));
phi_6651_ = (1f - (1.4f * _e596));
} else {
phi_6651_ = 0f;
}
let _e600 = phi_6651_;
phi_6653_ = _e591;
phi_6652_ = select(0i, 1i, (_e600 > 0f));
loop {
let _e604 = phi_6653_;
let _e606 = phi_6652_;
local_7 = _e604;
if (_e606 > 0i) {
let _e609 = (*q0_1)[1u];
let _e611 = (*q0_1)[0u];
let _e615 = (*q0_1)[2u];
param_113 = vec2<f32>(((_e609 + _e611) * 5f), (_e615 - (0.7f * _e600)));
let _e619 = noise_ff((&param_113));
let _e621 = ((2f * _e619) - 1f);
let _e622 = baWr;
local_10 = (_e604 + (((((0.07f + (0.05f * _e622)) * (sqrt(((_e621 * _e621) + 0.02f)) - 0.4f)) * _e600) * _e600) * _e600));
continue;
} else {
break;
}
continuing {
let _e781 = local_10;
phi_6653_ = _e781;
phi_6652_ = (_e606 - 1i);
}
}
let _e635 = baSag;
let _e640 = q_10[0u];
let _e643 = q_10[2u];
let _e647 = q_10[1u];
let _e649 = q_10[1u];
let _e650 = q_10[0u];
let _e657 = local_7;
let _e659 = baSnap;
phi_6658_ = (_e657 + (((0.05f + (0.02f * _e635)) * 0.36f) * sin((((_e640 * 6f) + (_e643 * 5f)) + ((7f * _e647) * (_e649 - _e650))))));
phi_6655_ = select(0i, 1i, (_e659 > 0f));
loop {
let _e663 = phi_6658_;
let _e665 = phi_6655_;
local_12 = _e663;
if (_e665 > 0i) {
let _e667 = baSnap;
let _e671 = given.uHits;
local_11 = (_e663 + (((0.02f * _e667) * sin(((_e540 * 26f) - (_e671 * 14f)))) * exp((_e540 * -2.5f))));
continue;
} else {
break;
}
continuing {
let _e786 = local_11;
phi_6658_ = _e786;
phi_6655_ = (_e665 - 1i);
}
}
let _e682 = q_10[2u];
let _e790 = local_12;
phi_6657_ = _e790;
phi_6656_ = select(0i, 1i, (_e682 < 0f));
loop {
let _e686 = phi_6657_;
let _e688 = phi_6656_;
local_9 = _e686;
local_15 = _e686;
if (_e688 > 0i) {
let _e691 = baSide;
let _e693 = abs((dot(_e533, vec3<f32>(0.982f, -0.19f, 0f)) + _e691));
let _e697 = length((_e533 - (vec3<f32>(-0.76f, 0.28f, -0.585f) * dot(_e533, vec3<f32>(-0.76f, 0.28f, -0.585f)))));
phi_6671_ = _e686;
phi_6670_ = select(0i, 1i, (_e693 < 0.2f));
loop {
let _e701 = phi_6671_;
let _e703 = phi_6670_;
local_8 = _e701;
if (_e703 > 0i) {
param_114 = _e533;
let _e705 = baTuft_f((&param_114));
u = _e705;
let _e712 = u[2u];
let _e716 = given.uBands[i32(_e712)];
let _e718 = baGain;
let _e722 = u[0u];
let _e724 = u[0u];
let _e730 = u[3u];
local_14 = (_e701 - ((0.016f * exp(((-(_e693) * _e693) * 900f))) + (((0.012f + ((0.22f * _e716) * _e718)) * exp(((-(_e722) * _e724) * 120f))) * _e730)));
continue;
} else {
break;
}
continuing {
let _e796 = local_14;
phi_6671_ = _e796;
phi_6670_ = (_e703 - 1i);
}
}
let _e747 = local_8;
local_13 = (_e747 + (((0.03f * (1f - smoothstep(0.062f, 0.075f, _e697))) - (0.012f * (1f - smoothstep(0.036f, 0.045f, _e697)))) + (0.03f * (1f - smoothstep(0.02f, 0.026f, _e697)))));
continue;
} else {
break;
}
continuing {
let _e792 = local_13;
phi_6657_ = _e792;
phi_6656_ = (_e688 - 1i);
}
}
let _e752 = given.uOwn[4i];
let _e802 = local_15;
phi_6659_ = _e802;
if (_e752 < 0f) {
param_115 = (_e533 * 14f);
let _e755 = baSkew_f((&param_115));
param_116 = _e755;
let _e756 = noise_f((&param_116));
param_117 = (_e533 * 31f);
let _e759 = baSkew_f((&param_117));
param_118 = _e759;
let _e760 = noise_f((&param_118));
param_119 = (_e533 * 73f);
let _e764 = baSkew_f((&param_119));
param_120 = _e764;
let _e765 = noise_f((&param_120));
let _e770 = local_9;
phi_6659_ = (_e770 - (_e752 * (((0.034f * _e756) + (0.017f * _e760)) + (0.007f * _e765))));
}
let _e773 = phi_6659_;
return (((_e773 * _e592) * 0.85f) + (_e593 * 0.014f));
}
fn baSky_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_121: vec2<f32>;
let _e478 = given.uKind[3i];
let _e483 = given.uKind[1i];
let _e486 = (*rd_1)[1u];
let _e487 = (*rd_1);
let _e490 = (*rd_1);
let _e494 = (*rd_1)[2u];
param_121 = ((_e490.xy * vec2<f32>(2f, 9f)) / vec2(_e494));
let _e497 = noise_ff((&param_121));
return mix((sqrt(_e478) * 0.95f), (_e483 * _e483), vec3(smoothstep(-0.02f, 0.28f, ((_e486 / length(_e487)) + (0.06f * _e497)))));
}
fn baDn_f(x: ptr<function, f32>) -> f32 {
let _e475 = (*x);
return max(-(_e475), 0f);
}
fn baUp_f(x_1: ptr<function, f32>) -> f32 {
let _e475 = (*x_1);
return max(_e475, 0f);
}
fn baLightAt_f(n_2: ptr<function, vec3<f32>>, sun: ptr<function, f32>, ao: ptr<function, f32>) -> vec3<f32> {
var param_122: f32;
var param_123: f32;
let _e480 = given.uTone;
let _e484 = given.uLevel;
let _e489 = (*n_2)[1u];
let _e494 = given.uMic;
let _e499 = (*n_2)[0u];
let _e504 = (*n_2)[1u];
let _e511 = given.uOwn[5i];
param_122 = _e511;
let _e512 = baUp_f((&param_122));
let _e517 = given.uOwn[6i];
param_123 = _e517;
let _e518 = baDn_f((&param_123));
let _e531 = (*n_2);
let _e532 = baL;
let _e538 = (*sun);
let _e542 = (*ao);
return (((((mix(vec3<f32>(1.5f, 1.34f, 1.12f), vec3<f32>(1.5f, 1.47f, 1.4f), vec3(_e480)) * (0.88f + (0.12f * _e484))) * (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.25f, 0.88f, 0.55f), vec3(_e512)) * (1f - (0.75f * _e518)))) * clamp(((dot(_e531, _e532) * 0.9f) + 0.1f), 0f, 1f)) * _e538) + ((((((vec3<f32>(0.3f, 0.33f, 0.38f) * (0.6f + (0.4f * _e489))) * (1f + (0.3f * _e494))) * (1f - (0.88f * _e512))) + ((vec3<f32>(0.12f, 0.125f, 0.13f) * clamp((0.5f + (0.5f * _e499)), 0f, 1f)) * (1f - _e512))) + ((vec3<f32>(0.26f, 0.23f, 0.18f) * clamp((0.4f - (0.6f * _e504)), 0f, 1f)) * (1f - (0.9f * _e512)))) * _e542));
}
fn baCast_f(q_11: ptr<function, vec3<f32>>, t: ptr<function, f32>, far: ptr<function, f32>, soft_2: ptr<function, f32>) -> f32 {
var param_124: vec3<f32>;
var param_125: f32;
var param_126: f32;
var phi_6684_: f32;
var phi_6683_: i32;
var local_16: f32;
var local_17: f32;
let _e481 = (*far);
let _e482 = (*t);
let _e483 = (_e481 - _e482);
let _e486 = (*t);
(*t) = (_e486 + (_e483 * 0.083333336f));
phi_6684_ = 1f;
phi_6683_ = 0i;
loop {
let _e489 = phi_6684_;
let _e491 = phi_6683_;
local_16 = _e489;
if (_e491 < 6i) {
let _e493 = (*q_11);
let _e494 = baL;
let _e495 = (*t);
param_124 = (_e493 + (_e494 * _e495));
param_125 = 1f;
param_126 = 0.95f;
let _e498 = baBag_f((&param_124), (&param_125), (&param_126));
let _e500 = (*soft_2);
let _e502 = (*t);
let _e507 = (*t);
(*t) = (_e507 + (_e483 * 0.16666667f));
local_17 = min(_e489, (0.5f + (((0.5f * _e498) * _e500) / clamp(_e502, 0.4f, 1.4f))));
continue;
} else {
break;
}
continuing {
let _e515 = local_17;
phi_6684_ = _e515;
phi_6683_ = (_e491 + 1i);
}
}
let _e511 = local_16;
return smoothstep(0f, 1f, _e511);
}
fn baShut_f(q_12: ptr<function, vec3<f32>>) -> f32 {
let _e476 = (*q_12)[0u];
let _e480 = baL[0u];
let _e483 = (max((_e476 - -0.97f), 0f) / max(-(_e480), 0.05f));
let _e485 = (*q_12)[1u];
let _e489 = baL[1u];
let _e491 = (max((0.64f - _e485), 0f) / max(_e489, 0.05f));
let _e493 = (*q_12)[2u];
let _e496 = baL[2u];
let _e504 = (*q_12)[2u];
let _e506 = baL[2u];
return (clamp((0.5f + (((-1.26f - _e493) - (_e496 * _e483)) / (0.04f + (0.2f * _e483)))), 0f, 1f) * clamp((0.5f + (((-1.2f - _e504) - (_e506 * _e491)) / (0.04f + (0.2f * _e491)))), 0f, 1f));
}
fn baWeb_f(k_3: ptr<function, i32>, u_1: ptr<function, f32>, along: ptr<function, f32>, lit: ptr<function, f32>) -> vec3<f32> {
var param_127: i32;
var phi_6685_: f32;
let _e479 = (*k_3);
param_127 = _e479;
let _e480 = baDye_f((&param_127));
let _e481 = (*along);
let _e487 = baPx;
let _e492 = (_e480 * (1f - ((0.2f * (0.5f + (0.5f * sin((_e481 * 190f))))) * (1f - smoothstep(0.003f, 0.012f, _e487)))));
let _e494 = (*u_1);
let _e500 = (*lit);
let _e506 = (*lit);
let _e510 = (*u_1);
let _e516 = (*k_3);
if (_e516 == 4i) {
let _e519 = given.uHits;
phi_6685_ = (1f + (2.5f * _e519));
} else {
phi_6685_ = 1f;
}
let _e523 = phi_6685_;
let _e526 = given.uCue;
return ((((mix(_e492, mix(_e492, vec3<f32>(0.75f, 0.7f, 0.58f), vec3<f32>(0.7f, 0.7f, 0.7f)), vec3(((1f - smoothstep(0.06f, 0.12f, abs((abs(_e494) - 0.55f)))) * (0.2f + (0.8f * _e500))))) * (0.85f + (0.45f * _e506))) * (1f - (0.4f * smoothstep(0.75f, 1f, abs(_e510))))) * _e523) * (1f + (0.8f * _e526)));
}
fn baFace_f(t_1: ptr<function, f32>, n_3: ptr<function, vec3<f32>>, alb: ptr<function, vec3<f32>>, s: ptr<function, f32>, m: ptr<function, vec3<f32>>, a_3: ptr<function, f32>) {
let _e480 = (*s);
let _e481 = (*t_1);
if (_e480 < _e481) {
let _e483 = (*s);
(*t_1) = _e483;
let _e484 = (*m);
(*n_3) = _e484;
let _e485 = (*a_3);
(*alb) = vec3(_e485);
}
return;
}
fn baRoom_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, q_13: ptr<function, vec3<f32>>, n_4: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var tz: vec3<f32>;
var h_3: vec3<f32>;
var s_1: vec3<f32>;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: f32;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: vec3<f32>;
var param_161: f32;
var param_162: f32;
var param_163: vec3<f32>;
var param_164: vec3<f32>;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var phi_6686_: f32;
var phi_6690_: f32;
var phi_6687_: i32;
var phi_6693_: vec3<f32>;
var phi_6689_: f32;
var phi_6688_: i32;
var phi_6699_: vec3<f32>;
var phi_6698_: f32;
var phi_6701_: vec3<f32>;
var phi_6700_: f32;
var phi_6703_: vec3<f32>;
var phi_6702_: f32;
var phi_6705_: vec3<f32>;
var phi_6704_: f32;
var phi_6707_: vec3<f32>;
var phi_6706_: f32;
var phi_6715_: vec3<f32>;
var phi_6714_: f32;
var local_18: f32;
var phi_6691_: f32;
var local_19: vec3<f32>;
var phi_6695_: vec3<f32>;
var local_20: vec3<f32>;
var phi_6696_: vec3<f32>;
var phi_6697_: vec3<f32>;
var local_21: f32;
var local_22: vec3<f32>;
var local_23: f32;
var local_24: f32;
var local_25: vec3<f32>;
let _e526 = (*rd_2)[1u];
if (_e526 < 0f) {
let _e528 = baF;
let _e530 = (*ro_1)[1u];
let _e532 = (*rd_2)[1u];
phi_6686_ = ((_e528 - _e530) / min(_e532, -0.0001f));
} else {
phi_6686_ = 60f;
}
let _e536 = phi_6686_;
(*n_4) = vec3<f32>(0f, 1f, 0f);
let _e537 = baB;
phi_6690_ = _e536;
phi_6687_ = select(0i, 1i, !(_e537));
loop {
let _e541 = phi_6690_;
let _e543 = phi_6687_;
local_23 = _e541;
if (_e543 > 0i) {
let _e547 = given.uOwn[5i];
param_128 = _e547;
let _e548 = baDn_f((&param_128));
let _e552 = (*ro_1)[2u];
let _e555 = (*rd_2)[2u];
let _e556 = (((3.4f + (60f * _e548)) - _e552) / _e555);
param_129 = _e541;
param_130 = _e556;
param_131 = 1.2f;
let _e559 = smin_f((&param_129), (&param_130), (&param_131));
let _e560 = (*n_4);
(*n_4) = normalize(mix(_e560, vec3<f32>(0f, 0f, -1f), vec3(smoothstep(-1.2f, 1.2f, (_e541 - _e556)))));
local_21 = _e559;
continue;
} else {
break;
}
continuing {
let _e767 = local_21;
phi_6690_ = _e767;
phi_6687_ = (_e543 - 1i);
}
}
let _e565 = baB;
phi_6693_ = vec3<f32>(0.8f, 0.8f, 0.795f);
let _e774 = local_23;
phi_6689_ = _e774;
phi_6688_ = select(0i, 1i, _e565);
loop {
let _e568 = phi_6693_;
let _e570 = phi_6689_;
let _e572 = phi_6688_;
local_18 = _e570;
local_19 = _e568;
local_20 = _e568;
local_25 = _e568;
if (_e572 > 0i) {
let _e575 = (*ro_1)[2u];
let _e579 = (*rd_2)[2u];
let _e581 = ((vec3<f32>(-1.26f, -1.3f, -1.2f) - vec3(_e575)) / vec3(_e579));
tz = _e581;
let _e582 = (*ro_1);
let _e584 = (*rd_2);
h_3 = (_e582.xxy + (_e584.xxy * _e581));
let _e588 = (*ro_1);
let _e591 = (*rd_2);
let _e594 = (*rd_2)[0u];
let _e597 = (*rd_2)[0u];
let _e600 = (*rd_2)[1u];
s_1 = ((vec3<f32>(-0.97f, 0.9f, 0.64f) - _e588.xxy) / mix(vec3<f32>(-0.0001f, 0.0001f, 0.0001f), _e591.xxy, vec3<f32>(select(0f, 1f, (_e594 < 0f)), select(0f, 1f, (_e597 > 0f)), select(0f, 1f, (_e600 > 0f)))));
let _e607 = h_3[0u];
phi_6699_ = vec3<f32>(0.6f, 0.59f, 0.57f);
phi_6698_ = _e570;
if (_e607 < -0.97f) {
param_132 = _e570;
let _e609 = (*n_4);
param_133 = _e609;
param_134 = vec3<f32>(0.6f, 0.59f, 0.57f);
let _e611 = tz[0u];
param_135 = _e611;
param_136 = vec3<f32>(0f, 0f, -1f);
param_137 = 0.745f;
baFace_f((&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137));
let _e612 = param_132;
let _e613 = param_133;
(*n_4) = _e613;
let _e614 = param_134;
phi_6699_ = _e614;
phi_6698_ = _e612;
}
let _e616 = phi_6699_;
let _e618 = phi_6698_;
let _e620 = h_3[1u];
phi_6701_ = _e616;
phi_6700_ = _e618;
if (_e620 > 0.9f) {
param_138 = _e618;
let _e622 = (*n_4);
param_139 = _e622;
param_140 = _e616;
let _e624 = tz[1u];
param_141 = _e624;
param_142 = vec3<f32>(0f, 0f, -1f);
param_143 = 0.525f;
baFace_f((&param_138), (&param_139), (&param_140), (&param_141), (&param_142), (&param_143));
let _e625 = param_138;
let _e626 = param_139;
(*n_4) = _e626;
let _e627 = param_140;
phi_6701_ = _e627;
phi_6700_ = _e625;
}
let _e629 = phi_6701_;
let _e631 = phi_6700_;
let _e633 = h_3[2u];
phi_6703_ = _e629;
phi_6702_ = _e631;
if (_e633 > 0.64f) {
param_144 = _e631;
let _e635 = (*n_4);
param_145 = _e635;
param_146 = _e629;
let _e637 = tz[2u];
param_147 = _e637;
param_148 = vec3<f32>(0f, 0f, -1f);
param_149 = 0.63f;
baFace_f((&param_144), (&param_145), (&param_146), (&param_147), (&param_148), (&param_149));
let _e638 = param_144;
let _e639 = param_145;
(*n_4) = _e639;
let _e640 = param_146;
phi_6703_ = _e640;
phi_6702_ = _e638;
}
let _e642 = phi_6703_;
let _e644 = phi_6702_;
let _e646 = s_1[0u];
let _e648 = tz[0u];
phi_6705_ = _e642;
phi_6704_ = _e644;
if (_e646 > _e648) {
param_150 = _e644;
let _e650 = (*n_4);
param_151 = _e650;
param_152 = _e642;
let _e651 = s_1[0u];
param_153 = _e651;
param_154 = vec3<f32>(1f, 0f, 0f);
param_155 = 0.6f;
baFace_f((&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155));
let _e652 = param_150;
let _e653 = param_151;
(*n_4) = _e653;
let _e654 = param_152;
phi_6705_ = _e654;
phi_6704_ = _e652;
}
let _e656 = phi_6705_;
let _e658 = phi_6704_;
let _e660 = s_1[1u];
let _e662 = tz[1u];
phi_6707_ = _e656;
phi_6706_ = _e658;
if (_e660 > _e662) {
param_156 = _e658;
let _e664 = (*n_4);
param_157 = _e664;
param_158 = _e656;
let _e665 = s_1[1u];
param_159 = _e665;
param_160 = vec3<f32>(-1f, 0f, 0f);
param_161 = 0.6f;
baFace_f((&param_156), (&param_157), (&param_158), (&param_159), (&param_160), (&param_161));
let _e666 = param_156;
let _e667 = param_157;
(*n_4) = _e667;
let _e668 = param_158;
phi_6707_ = _e668;
phi_6706_ = _e666;
}
let _e670 = phi_6707_;
let _e672 = phi_6706_;
let _e674 = s_1[2u];
let _e676 = tz[2u];
phi_6715_ = _e670;
phi_6714_ = _e672;
if (_e674 > _e676) {
param_162 = _e672;
let _e678 = (*n_4);
param_163 = _e678;
param_164 = _e670;
let _e679 = s_1[2u];
param_165 = _e679;
param_166 = vec3<f32>(0f, -1f, 0f);
param_167 = 0.6f;
baFace_f((&param_162), (&param_163), (&param_164), (&param_165), (&param_166), (&param_167));
let _e680 = param_162;
let _e681 = param_163;
(*n_4) = _e681;
let _e682 = param_164;
phi_6715_ = _e682;
phi_6714_ = _e680;
}
let _e684 = phi_6715_;
let _e686 = phi_6714_;
local_22 = _e684;
local_24 = _e686;
continue;
} else {
break;
}
continuing {
let _e771 = local_22;
phi_6693_ = _e771;
let _e776 = local_24;
phi_6689_ = _e776;
phi_6688_ = (_e572 - 1i);
}
}
let _e688 = (*ro_1);
let _e689 = (*rd_2);
let _e691 = local_18;
(*q_13) = (_e688 + (_e689 * _e691));
let _e696 = given.uOwn[5i];
let _e797 = local_25;
phi_6696_ = _e797;
if (_e696 < 0f) {
let _e700 = given.uKind[0i];
let _e702 = baB;
if _e702 {
let _e703 = (*q_13);
let _e704 = baRow;
param_168 = ((_e703 + vec3<f32>(_e704, 0f, 0f)) * 2.5f);
let _e708 = noise_f((&param_168));
let _e710 = (*q_13);
param_169 = (_e710 * 17f);
let _e712 = noise_f((&param_169));
phi_6691_ = ((0.6f * _e708) + (0.4f * _e712));
} else {
let _e715 = (*q_13);
let _e717 = baRow;
let _e721 = (*q_13);
let _e723 = baRow;
param_170 = (_e721.xz + vec2<f32>(_e723, 0f));
let _e726 = noise_ff((&param_170));
param_171 = (((_e715.xz + vec2<f32>(_e717, 0f)) * vec2<f32>(1.2f, 3.5f)) + vec2(_e726));
let _e729 = noise_ff((&param_171));
phi_6691_ = _e729;
}
let _e731 = phi_6691_;
let _e732 = baB;
if _e732 {
let _e734 = local_19;
phi_6695_ = (_e734 * 1.5f);
} else {
phi_6695_ = vec3<f32>(1.1f, 1.1f, 1.1f);
}
let _e737 = phi_6695_;
let _e746 = local_20;
phi_6696_ = mix(_e746, ((((_e700 * _e700) * _e737) * (0.75f + (0.5f * _e731))) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(-(_e696)));
}
let _e749 = phi_6696_;
let _e750 = baB;
phi_6697_ = _e749;
if _e750 {
let _e752 = (*q_13)[2u];
let _e756 = (*n_4)[2u];
phi_6697_ = (_e749 * (1f - ((0.8f * smoothstep(-0.3f, 0.8f, _e752)) * step(abs(_e756), 0.5f))));
}
let _e763 = phi_6697_;
return _e763;
}
fn hash11_f(n_5: ptr<function, f32>) -> f32 {
let _e475 = (*n_5);
return fract((sin((_e475 * 127.1f)) * 43758.547f));
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e475 = (*a_4);
let _e476 = cos(_e475);
let _e477 = (*a_4);
let _e478 = sin(_e477);
return mat2x2<f32>(vec2<f32>(_e476, -(_e478)), vec2<f32>(_e478, _e476));
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var lv: array<f32, 5>;
var sway: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var ro_2: vec3<f32>;
var rd_3: vec3<f32>;
var param_182: f32;
var tw: vec3<f32>;
var h_4: vec3<f32>;
var param_183: vec3<f32>;
var param_184: vec3<f32>;
var param_185: f32;
var param_186: f32;
var param_187: vec3<f32>;
var hang: vec2<f32>;
var q_14: vec3<f32>;
var n_6: vec3<f32>;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var param_191: vec3<f32>;
var param_192: vec2<f32>;
var b_2: vec4<f32>;
var param_193: i32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: f32;
var param_199: f32;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: vec3<f32>;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: vec3<f32>;
var q_15: vec3<f32>;
var n0_: vec3<f32>;
var param_212: vec3<f32>;
var hf: vec3<f32>;
var o_1: vec3<f32>;
var param_213: vec3<f32>;
var param_214: f32;
var w: vec3<f32>;
var param_215: vec3<f32>;
var param_216: vec2<f32>;
var u_2: vec4<f32>;
var param_217: vec3<f32>;
var param_218: i32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: i32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: i32;
var param_227: vec3<f32>;
var uv_2: vec3<f32>;
var param_228: i32;
var param_229: vec3<f32>;
var param_230: vec3<f32>;
var param_231: f32;
var param_232: vec3<f32>;
var param_233: i32;
var param_234: vec3<f32>;
var param_235: vec3<f32>;
var param_236: f32;
var param_237: vec3<f32>;
var param_238: i32;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: i32;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: f32;
var param_247: vec3<f32>;
var param_248: i32;
var param_249: vec3<f32>;
var param_250: vec3<f32>;
var param_251: f32;
var param_252: vec3<f32>;
var param_253: vec3<f32>;
var param_254: vec3<f32>;
var param_255: f32;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: f32;
var rf: vec3<f32>;
var param_259: vec3<f32>;
var param_260: f32;
var param_261: vec3<f32>;
var param_262: vec3<f32>;
var param_263: vec2<f32>;
var s_2: vec3<f32>;
var a_5: vec2<f32>;
var param_264: vec3<f32>;
var param_265: f32;
var param_266: f32;
var at: vec2<f32>;
var o_2: vec2<f32>;
var param_267: i32;
var param_268: vec3<f32>;
var param_269: vec3<f32>;
var param_270: f32;
var param_271: vec3<f32>;
var param_272: i32;
var param_273: vec3<f32>;
var param_274: vec3<f32>;
var param_275: f32;
var param_276: vec3<f32>;
var param_277: i32;
var param_278: vec3<f32>;
var param_279: vec3<f32>;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: i32;
var param_283: vec3<f32>;
var param_284: vec3<f32>;
var param_285: f32;
var param_286: vec3<f32>;
var param_287: i32;
var param_288: vec3<f32>;
var param_289: vec3<f32>;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: i32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: vec3<f32>;
var param_297: f32;
var param_298: f32;
var d: vec2<f32>;
var a_6: vec2<f32>;
var phi_6716_: f32;
var phi_6717_: f32;
var phi_6718_: f32;
var phi_6719_: f32;
var phi_6720_: f32;
var phi_6721_: f32;
var phi_6722_: f32;
var phi_6723_: f32;
var phi_6724_: f32;
var phi_6725_: f32;
var phi_6726_: f32;
var phi_6727_: f32;
var phi_6728_: i32;
var phi_6729_: f32;
var phi_6730_: f32;
var phi_6731_: f32;
var phi_6732_: f32;
var phi_6746_: f32;
var phi_3597_: bool;
var phi_3598_: bool;
var phi_6744_: f32;
var phi_6734_: f32;
var phi_6733_: i32;
var phi_6750_: f32;
var phi_6753_: f32;
var phi_6749_: f32;
var phi_6748_: i32;
var phi_6867_: f32;
var phi_6879_: f32;
var phi_6770_: f32;
var phi_6764_: f32;
var phi_6866_: f32;
var phi_6769_: f32;
var phi_6771_: f32;
var phi_6864_: f32;
var phi_6852_: f32;
var phi_6773_: f32;
var phi_3736_: bool;
var phi_6782_: vec3<f32>;
var phi_6774_: i32;
var phi_7248_: vec3<f32>;
var phi_7190_: i32;
var phi_3805_: bool;
var phi_3815_: bool;
var phi_3821_: bool;
var phi_7264_: f32;
var phi_7244_: vec3<f32>;
var phi_7212_: f32;
var phi_7191_: i32;
var phi_3964_: bool;
var phi_7337_: f32;
var phi_7227_: f32;
var phi_3989_: bool;
var phi_7197_: f32;
var phi_7193_: i32;
var phi_4020_: bool;
var phi_7195_: f32;
var phi_7194_: i32;
var local_26: f32;
var phi_7201_: f32;
var phi_7199_: f32;
var phi_7202_: f32;
var local_27: f32;
var phi_4084_: bool;
var phi_7273_: f32;
var phi_7253_: f32;
var phi_7217_: i32;
var phi_4120_: bool;
var phi_4131_: bool;
var phi_4132_: bool;
var phi_7250_: f32;
var phi_7229_: i32;
var local_28: f32;
var local_29: f32;
var local_30: vec3<f32>;
var local_31: f32;
var local_32: vec3<f32>;
var phi_7302_: vec3<f32>;
var phi_7442_: vec3<f32>;
var phi_6883_: f32;
var phi_6781_: vec3<f32>;
var phi_6779_: vec2<f32>;
var phi_6777_: vec3<f32>;
var phi_6776_: i32;
var phi_6892_: i32;
var phi_7003_: f32;
var phi_6894_: i32;
var phi_6895_: vec3<f32>;
var phi_4520_: bool;
var phi_6981_: vec3<f32>;
var phi_6951_: f32;
var phi_6896_: i32;
var phi_6980_: vec3<f32>;
var phi_6950_: f32;
var phi_6897_: i32;
var phi_6935_: f32;
var phi_7123_: f32;
var phi_6922_: f32;
var phi_6906_: f32;
var phi_6933_: f32;
var phi_7121_: f32;
var phi_7110_: i32;
var phi_6920_: f32;
var phi_6908_: f32;
var phi_6931_: f32;
var phi_7119_: f32;
var phi_7108_: i32;
var phi_6918_: f32;
var phi_6910_: f32;
var phi_6929_: f32;
var phi_7117_: f32;
var phi_7106_: i32;
var phi_6916_: f32;
var phi_6912_: f32;
var phi_6927_: f32;
var phi_7115_: f32;
var phi_7104_: i32;
var phi_6937_: f32;
var phi_6914_: f32;
var phi_7009_: vec3<f32>;
var phi_6969_: vec3<f32>;
var phi_6939_: f32;
var phi_6924_: i32;
var phi_7424_: vec2<f32>;
var local_33: f32;
var phi_5185_: bool;
var phi_6960_: f32;
var phi_6957_: i32;
var phi_6964_: f32;
var phi_6959_: f32;
var phi_6958_: i32;
var local_34: f32;
var phi_6962_: f32;
var local_35: f32;
var local_36: vec3<f32>;
var local_37: vec3<f32>;
var local_38: vec3<f32>;
var local_39: vec3<f32>;
var local_40: f32;
var local_41: f32;
var local_42: vec3<f32>;
var phi_7031_: vec3<f32>;
var local_43: vec3<f32>;
var local_44: f32;
var phi_7035_: vec3<f32>;
var phi_7049_: vec3<f32>;
var local_45: vec3<f32>;
var local_46: f32;
var local_47: vec2<f32>;
var local_48: vec3<f32>;
var local_49: vec3<f32>;
var phi_6786_: vec3<f32>;
var phi_6783_: i32;
var phi_6855_: vec2<f32>;
var phi_6856_: vec2<f32>;
var local_50: f32;
var phi_6885_: f32;
var phi_6785_: vec3<f32>;
var phi_6784_: i32;
var phi_6847_: f32;
var phi_6846_: f32;
var phi_6796_: i32;
var phi_6807_: i32;
var phi_6844_: f32;
var phi_6794_: i32;
var phi_6805_: i32;
var phi_6842_: f32;
var phi_6792_: i32;
var phi_6803_: i32;
var phi_6840_: f32;
var phi_6790_: i32;
var phi_6801_: i32;
var phi_6838_: f32;
var phi_6788_: i32;
var phi_6799_: i32;
var phi_6824_: vec3<f32>;
var phi_6797_: i32;
var phi_6823_: vec3<f32>;
var phi_6809_: i32;
var local_51: vec3<f32>;
var local_52: f32;
var local_53: f32;
var local_54: f32;
var local_55: f32;
var local_56: vec3<f32>;
var local_57: vec3<f32>;
var local_58: f32;
var local_59: vec3<f32>;
var local_60: vec3<f32>;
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
var local_72: vec3<f32>;
var local_73: vec3<f32>;
var local_74: vec2<f32>;
var local_75: vec3<f32>;
var local_76: vec3<f32>;
var local_77: f32;
var local_78: vec3<f32>;
var local_79: vec3<f32>;
var local_80: f32;
var local_81: f32;
var local_82: vec3<f32>;
var local_83: vec3<f32>;
var local_84: vec3<f32>;
var local_85: f32;
var local_86: f32;
var local_87: vec2<f32>;
var local_88: f32;
var local_89: f32;
var local_90: f32;
var local_91: f32;
var local_92: f32;
var local_93: vec3<f32>;
var local_94: vec3<f32>;
var local_95: vec3<f32>;
var local_96: f32;
var local_97: vec3<f32>;
var local_98: vec3<f32>;
var local_99: vec3<f32>;
let _e628 = given.uOwn[7i];
param_172 = _e628;
let _e629 = baUp_f((&param_172));
param_173 = _e628;
let _e630 = baDn_f((&param_173));
let _e633 = given.uOwn[0i];
let _e635 = (*p_5);
param_174 = _e633;
let _e637 = baUp_f((&param_174));
param_175 = _e633;
let _e640 = baDn_f((&param_175));
param_176 = _e633;
let _e643 = baUp_f((&param_176));
param_177 = _e633;
let _e646 = baDn_f((&param_177));
(*p_5) = (((_e635 - vec2<f32>(0f, -0.4f)) / vec2<f32>(((1f - (0.3f * _e637)) + (0.35f * _e640)), ((1f + (0.1f * _e643)) - (0.36f * _e646)))) + vec2<f32>(0f, -0.4f));
let _e654 = given.uOwn[1i];
let _e659 = given.uOwn[2i];
let _e664 = given.uOwn[3i];
let _e669 = given.uOwn[4i];
let _e674 = given.uOwn[5i];
let _e679 = given.uOwn[6i];
let _e686 = baCl;
let _e689 = given.uKind[2i];
let _e693 = vec3(clamp((6f * ((((((((abs(_e633) + abs(_e654)) + abs(_e659)) + abs(_e664)) + abs(_e669)) + abs(_e674)) + abs(_e679)) + _e629) + _e630)), 0f, 1f));
baCl = mix(_e686, (((_e689 * _e689) * 0.8f) + vec3<f32>(0.015f, 0.015f, 0.015f)), _e693);
baF = (-0.9f - (0.75f * _e630));
let _e698 = given.uVar;
baB = (_e698 > 0.5f);
let _e700 = baB;
baSide = select(0.42f, -0.36f, _e700);
let _e703 = given.uEnergy;
baGain = (0.4f + (1.3f * _e703));
let _e706 = baGain;
let _e708 = given.uCue;
let _e713 = given.uHits;
baSnap = ((4f * _e713) * (1f - _e713));
let _e718 = given.uLevel;
let _e721 = given.uDrone;
baSag = (1f - clamp(((1.4f * _e718) + (0.3f * _e721)), 0f, 1f));
let _e727 = given.uTime;
let _e737 = given.uLow;
baAir = ((((1f + (0.012f * sin((_e727 * 0.628f)))) + (0.06f * _e718)) + (0.035f * _e721)) + (0.03f * _e737));
let _e744 = given.uPhrase;
baTwist = ((0.05f * sin((_e727 * 0.11f))) + (((0.32f * _e744) * _e706) * sin(((_e727 * 0.19f) + 0.8f))));
let _e752 = baB;
if _e752 {
let _e753 = baTwist;
baTwist = (_e753 * 0.5f);
}
let _e756 = given.uTexture;
let _e757 = (_e756 * _e706);
baWr = _e757;
let _e761 = given.uPad;
let _e768 = baSnap;
lv = array<f32, 5>(clamp((_e721 * _e706), 0f, 1f), clamp((_e761 * _e706), 0f, 1f), clamp(_e757, 0f, 1f), (0.85f * clamp((_e744 * _e706), 0f, 1f)), (0.8f * _e768));
sway = (sin((vec2<f32>(0.31f, 0.23f) * _e727)) * 0.05f);
param_178 = _e664;
let _e774 = baUp_f((&param_178));
param_179 = _e664;
let _e777 = baDn_f((&param_179));
let _e779 = ((1f + (1.1f * _e774)) - (0.92f * _e777));
if (_e659 == 0f) {
phi_6717_ = 1f;
} else {
if (_e659 > 0f) {
phi_6716_ = (1f + (1.3f * _e659));
} else {
phi_6716_ = (1f + (0.8f * _e659));
}
let _e787 = phi_6716_;
phi_6717_ = _e787;
}
let _e789 = phi_6717_;
let _e790 = baB;
baN[0i] = select(vec3<f32>(0.122f, 0.985f, 0.122f), vec3<f32>(0.359f, 0.928f, 0.1f), vec3(_e790));
baC[0i] = -0.5f;
let _e796 = baB;
baH[0i] = select(0.07f, 0.075f, _e796);
let _e800 = lv[0i];
let _e803 = (0.07f * ((4f * _e708) * (1f - _e708)));
let _e805 = baB;
baT[0i] = ((((0.1f + (0.18f * _e800)) + _e803) * select(1f, 0.72f, _e805)) * _e779);
let _e810 = (_e664 > 0f);
if _e810 {
let _e811 = baT[0i];
baT[0i] = min(_e811, 0.48f);
}
let _e813 = baH[0i];
baH[0i] = (_e813 * _e789);
let _e815 = baB;
baK[0i] = select(vec4<f32>(0.12f, -0.417f, -0.972f, 0.6f), vec4<f32>(0.36f, -0.586f, -1.134f, 0.6f), vec4(_e815));
let _e821 = baK[0i][2u];
let _e822 = baAir;
let _e824 = baT[0i];
baK[0i][2u] = (((_e821 * _e822) * (1f - _e824)) - 0.03f);
if true {
phi_6719_ = 0f;
} else {
if true {
let _e829 = sway[0u];
phi_6718_ = _e829;
} else {
let _e831 = sway[1u];
phi_6718_ = _e831;
}
let _e833 = phi_6718_;
phi_6719_ = _e833;
}
let _e835 = phi_6719_;
baSwing[0i] = _e835;
let _e837 = baB;
baN[1i] = select(vec3<f32>(-0.202f, 0.969f, -0.141f), vec3<f32>(-0.141f, 0.985f, -0.101f), vec3(_e837));
let _e841 = baB;
baC[1i] = select(-0.12f, 0f, _e841);
let _e844 = baB;
baH[1i] = select(0.082f, 0.085f, _e844);
let _e848 = lv[1i];
let _e852 = baB;
baT[1i] = ((((0.1f + (0.18f * _e848)) + _e803) * select(1f, 0.72f, _e852)) * _e779);
if _e810 {
let _e857 = baT[1i];
baT[1i] = min(_e857, 0.48f);
}
let _e859 = baH[1i];
baH[1i] = (_e859 * _e789);
let _e861 = baB;
baK[1i] = select(vec4<f32>(0.56f, -0.131f, -0.955f, 0.6f), vec4<f32>(-0.14f, -0.107f, -1.176f, 0.62f), vec4(_e861));
let _e867 = baK[1i][2u];
let _e868 = baAir;
let _e870 = baT[1i];
baK[1i][2u] = (((_e867 * _e868) * (1f - _e870)) - 0.03f);
if false {
phi_6721_ = 0f;
} else {
if true {
let _e875 = sway[0u];
phi_6720_ = _e875;
} else {
let _e877 = sway[1u];
phi_6720_ = _e877;
}
let _e879 = phi_6720_;
phi_6721_ = _e879;
}
let _e881 = phi_6721_;
baSwing[1i] = _e881;
let _e883 = baB;
baN[2i] = select(vec3<f32>(0.162f, 0.982f, 0.101f), vec3<f32>(0.55f, 0.829f, 0.1f), vec3(_e883));
let _e887 = baB;
baC[2i] = select(0.36f, 0.6f, _e887);
let _e890 = baB;
baH[2i] = select(0.042f, 0.045f, _e890);
let _e894 = lv[2i];
let _e898 = baB;
baT[2i] = ((((0.1f + (0.18f * _e894)) + _e803) * select(1f, 0.72f, _e898)) * _e779);
if _e810 {
let _e903 = baT[2i];
baT[2i] = min(_e903, 0.48f);
}
let _e905 = baH[2i];
baH[2i] = (_e905 * _e789);
let _e907 = baB;
baK[2i] = select(vec4<f32>(-0.5f, 0.537f, -0.942f, 0.5f), vec4<f32>(0.24f, 0.667f, -1.112f, 0.5f), vec4(_e907));
let _e913 = baK[2i][2u];
let _e914 = baAir;
let _e916 = baT[2i];
baK[2i][2u] = (((_e913 * _e914) * (1f - _e916)) - 0.03f);
if false {
phi_6723_ = 0f;
} else {
if true {
let _e921 = sway[0u];
phi_6722_ = _e921;
} else {
let _e923 = sway[1u];
phi_6722_ = _e923;
}
let _e925 = phi_6722_;
phi_6723_ = _e925;
}
let _e927 = phi_6723_;
baSwing[2i] = _e927;
let _e929 = baB;
baN[3i] = select(vec3<f32>(-0.9f, 0.42f, 0.12f), vec3<f32>(-0.756f, 0.647f, 0.099f), vec3(_e929));
let _e933 = baB;
baC[3i] = select(0.04f, -0.12f, _e933);
let _e936 = baB;
baH[3i] = select(0.055f, 0.06f, _e936);
let _e940 = lv[3i];
let _e944 = baB;
baT[3i] = ((((0.1f + (0.18f * _e940)) + _e803) * select(1f, 0.72f, _e944)) * _e779);
if _e810 {
let _e949 = baT[3i];
baT[3i] = min(_e949, 0.48f);
}
let _e951 = baH[3i];
baH[3i] = (_e951 * _e789);
let _e953 = baB;
baK[3i] = select(vec4<f32>(0.12f, 0.595f, -0.948f, 1f), vec4<f32>(0.46f, 0.482f, -1.146f, 0.8f), vec4(_e953));
let _e959 = baK[3i][2u];
let _e960 = baAir;
let _e962 = baT[3i];
baK[3i][2u] = (((_e959 * _e960) * (1f - _e962)) - 0.03f);
if false {
phi_6725_ = 0f;
} else {
if false {
let _e967 = sway[0u];
phi_6724_ = _e967;
} else {
let _e969 = sway[1u];
phi_6724_ = _e969;
}
let _e971 = phi_6724_;
phi_6725_ = _e971;
}
let _e973 = phi_6725_;
baSwing[3i] = _e973;
let _e975 = baB;
baN[4i] = select(vec3<f32>(-0.08f, 0.984f, 0.163f), vec3<f32>(0.975f, 0.223f, 0f), vec3(_e975));
let _e979 = baB;
baC[4i] = select(0.57f, -0.6f, _e979);
let _e982 = baB;
baH[4i] = select(0.05f, 0.055f, _e982);
let _e986 = lv[4i];
let _e990 = baB;
baT[4i] = ((((0.1f + (0.18f * _e986)) + _e803) * select(1f, 0.72f, _e990)) * _e779);
if _e810 {
let _e995 = baT[4i];
baT[4i] = min(_e995, 0.48f);
}
let _e997 = baH[4i];
baH[4i] = (_e997 * _e789);
let _e999 = baB;
baK[4i] = select(vec4<f32>(0.5f, 0.761f, -0.863f, 0.4f), vec4<f32>(-0.66f, 0.195f, -1.115f, 0.55f), vec4(_e999));
let _e1005 = baK[4i][2u];
let _e1006 = baAir;
let _e1008 = baT[4i];
baK[4i][2u] = (((_e1005 * _e1006) * (1f - _e1008)) - 0.03f);
if false {
phi_6727_ = 0f;
} else {
if false {
let _e1013 = sway[0u];
phi_6726_ = _e1013;
} else {
let _e1015 = sway[1u];
phi_6726_ = _e1015;
}
let _e1017 = phi_6726_;
phi_6727_ = _e1017;
}
let _e1019 = phi_6727_;
baSwing[4i] = _e1019;
let _e1021 = baB;
baL = normalize(select(vec3<f32>(-0.8f, 0.66f, -0.36f), vec3<f32>(-0.7f, 0.62f, -0.6f), vec3(_e1021)));
let _e1025 = baL;
param_180 = _e674;
let _e1027 = baUp_f((&param_180));
baL = normalize((_e1025 + vec3<f32>(0f, ((1.3f * _e629) - (0.34f * _e1027)), 0f)));
let _e1033 = baB;
let _e1036 = given.uLoop;
param_181 = (select(0.3f, 0.16f, _e1033) * sin((6.2831855f * _e1036)));
let _e1040 = rot_f((&param_181));
let _e1041 = baL;
let _e1043 = (_e1041.xz * _e1040);
baL[0u] = _e1043.x;
baL[2u] = _e1043.y;
let _e1050 = given.uRes[0u];
let _e1053 = given.uRes[1u];
let _e1055 = baB;
let _e1061 = (select(6.6f, 4.6f, _e1055) * ((1f + (0.65f * _e629)) + (0.12f * _e630)));
let _e1062 = baB;
let _e1065 = given.uSpace;
let _e1069 = (select(2.34f, 1.7f, _e1062) * min(mix(1.06f, 0.94f, _e1065), ((_e1050 / _e1053) * 0.85f)));
let _e1073 = baB;
let _e1075 = ((0.1f * sin((_e727 * 0.037f))) + select(0.08f, 0.26f, _e1073));
let _e1076 = baB;
let _e1078 = select(vec3<f32>(0.1f, 0.06f, 0f), vec3<f32>(-0.16f, -0.02f, -0.4f), vec3(_e1076));
let _e1081 = baB;
let _e1087 = (_e1078 + vec3<f32>((sin(_e1075) * _e1061), select(0.7f, 0.1f, _e1081), (-(cos(_e1075)) * _e1061)));
ro_2 = _e1087;
let _e1089 = normalize((_e1078 - _e1087));
let _e1091 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e1089));
let _e1095 = (*p_5)[0u];
let _e1099 = (*p_5)[1u];
let _e1102 = normalize((((_e1089 * _e1069) + (_e1091 * _e1095)) + (cross(_e1089, _e1091) * _e1099)));
rd_3 = _e1102;
let _e1103 = (_e629 > 0f);
if _e1103 {
let _e1104 = baB;
let _e1106 = mix(9f, select(2.75f, 2.5f, _e1104), _e629);
let _e1108 = ro_2[0u];
let _e1110 = rd_3[0u];
let _e1111 = baB;
let _e1114 = ro_2[2u];
let _e1118 = rd_3[2u];
let _e1123 = floor((((_e1108 + ((_e1110 * (select(0f, -1.25f, _e1111) - _e1114)) / _e1118)) / _e1106) + 0.5f));
baRow = (_e1123 * _e1106);
let _e1125 = baRow;
let _e1126 = ro_2[0u];
ro_2[0u] = (_e1126 - _e1125);
if (_e1123 != 0f) {
param_182 = _e1123;
let _e1129 = hash11_f((&param_182));
let _e1132 = baAir;
baAir = (_e1132 * (0.86f + (0.22f * _e1129)));
let _e1136 = baTwist;
baTwist = (_e1136 + ((_e1129 - 0.5f) * 0.5f));
phi_6728_ = 0i;
loop {
let _e1139 = phi_6728_;
if (_e1139 < 5i) {
let _e1141 = baB;
if !(_e1141) {
let _e1147 = baN[_e1139][0u];
baN[_e1139][0u] = (_e1147 * (1.4f - (2.2f * _e1129)));
let _e1150 = baN[_e1139];
baN[_e1139] = normalize(_e1150);
}
continue;
} else {
break;
}
continuing {
phi_6728_ = (_e1139 + 1i);
}
}
}
}
baPx = (_e1061 / (_e1069 * _e1053));
let _e1155 = baB;
let _e1157 = select(vec3<f32>(0.57f, 0.69f, 0.6f), vec3<f32>(0.55f, 0.66f, 0.56f), vec3(_e1155));
let _e1158 = ro_2;
let _e1159 = (_e1158 * _e1157);
let _e1160 = (_e1102 * _e1157);
let _e1161 = dot(_e1160, _e1160);
let _e1163 = (dot(_e1159, _e1160) / _e1161);
let _e1168 = ((_e1163 * _e1163) - ((dot(_e1159, _e1159) - 1f) / _e1161));
let _e1170 = ro_2[2u];
let _e1174 = rd_3[2u];
let _e1176 = ((vec3<f32>(-1.26f, -1.3f, -1.2f) - vec3(_e1170)) / vec3(_e1174));
tw = _e1176;
let _e1180 = (_e1158.xxy + (_e1102.xxy * _e1176));
h_4 = _e1180;
phi_6864_ = 1000f;
phi_6852_ = 1f;
phi_6773_ = 0f;
if (_e1168 > 0f) {
let _e1182 = -(_e1163);
let _e1183 = sqrt(_e1168);
let _e1185 = (_e1182 + _e1183);
let _e1187 = rd_3[1u];
phi_6729_ = _e1185;
if (_e1187 < 0f) {
let _e1189 = baF;
let _e1191 = ro_2[1u];
let _e1193 = rd_3[1u];
phi_6729_ = min(_e1185, ((_e1189 - _e1191) / _e1193));
}
let _e1197 = phi_6729_;
let _e1198 = baB;
phi_6746_ = _e1197;
if _e1198 {
let _e1200 = h_4[0u];
if (_e1200 < -0.97f) {
let _e1203 = tw[0u];
phi_6730_ = _e1203;
} else {
phi_6730_ = 99f;
}
let _e1205 = phi_6730_;
let _e1208 = h_4[1u];
if (_e1208 > 0.9f) {
let _e1211 = tw[1u];
phi_6731_ = _e1211;
} else {
phi_6731_ = 99f;
}
let _e1213 = phi_6731_;
let _e1215 = h_4[2u];
if (_e1215 > 0.64f) {
let _e1218 = tw[2u];
phi_6732_ = _e1218;
} else {
phi_6732_ = 99f;
}
let _e1220 = phi_6732_;
phi_6746_ = min(min(_e1197, _e1205), min(_e1213, _e1220));
}
let _e1224 = phi_6746_;
let _e1225 = baB;
phi_3598_ = _e1225;
if _e1225 {
let _e1227 = h_4[0u];
let _e1228 = (_e1227 < -1.17f);
phi_3597_ = _e1228;
if !(_e1228) {
let _e1231 = h_4[1u];
phi_3597_ = (_e1231 > 1.1f);
}
let _e1234 = phi_3597_;
phi_3598_ = _e1234;
}
let _e1236 = phi_3598_;
phi_6744_ = _e1224;
if _e1236 {
phi_6744_ = 0f;
}
let _e1238 = phi_6744_;
phi_6734_ = (_e1182 - _e1183);
phi_6733_ = 0i;
loop {
let _e1240 = phi_6734_;
let _e1242 = phi_6733_;
phi_6750_ = _e1240;
if ((_e1242 < 9i) && (_e1240 < _e1238)) {
let _e1246 = ro_2;
param_183 = (_e1246 + (_e1102 * _e1240));
let _e1249 = baTurn_f((&param_183));
param_184 = _e1249;
param_185 = 1f;
param_186 = 1f;
let _e1250 = baBag_f((&param_184), (&param_185), (&param_186));
let _e1252 = (_e1240 + max(_e1250, 0.004f));
local_52 = _e1252;
if (_e1250 < 0.02f) {
phi_6750_ = _e1252;
break;
}
continue;
} else {
break;
}
continuing {
let _e2874 = local_52;
phi_6734_ = _e2874;
phi_6733_ = (_e1242 + 1i);
}
}
let _e1256 = phi_6750_;
let _e1258 = select(20i, 60i, (_e654 > 0f));
phi_6753_ = 1f;
phi_6749_ = _e1256;
phi_6748_ = 0i;
phi_6867_ = 1000f;
loop {
let _e1260 = phi_6753_;
let _e1262 = phi_6749_;
let _e1264 = phi_6748_;
let _e1266 = phi_6867_;
phi_6866_ = _e1266;
phi_6769_ = _e1260;
if ((_e1264 < _e1258) && (_e1262 < _e1238)) {
let _e1270 = ro_2;
param_187 = (_e1270 + (_e1102 * _e1262));
let _e1273 = baBody_f((&param_187));
phi_6879_ = _e1266;
phi_6770_ = _e1260;
if (_e1273 < _e1260) {
phi_6879_ = _e1262;
phi_6770_ = _e1273;
}
let _e1276 = phi_6879_;
let _e1278 = phi_6770_;
local_53 = _e1278;
local_55 = _e1276;
if (_e1273 < 0.001f) {
phi_6866_ = _e1276;
phi_6769_ = _e1278;
break;
}
if (_e1258 > 20i) {
let _e1282 = baPx;
phi_6764_ = max(0.004f, (1.2f * _e1282));
} else {
phi_6764_ = 0.004f;
}
let _e1286 = phi_6764_;
local_54 = (_e1262 + max((_e1273 * 0.88f), _e1286));
continue;
} else {
break;
}
continuing {
let _e2879 = local_53;
phi_6753_ = _e2879;
let _e2882 = local_54;
phi_6749_ = _e2882;
phi_6748_ = (_e1264 + 1i);
let _e2886 = local_55;
phi_6867_ = _e2886;
}
}
let _e1291 = phi_6866_;
let _e1293 = phi_6769_;
if (_e1293 < 0.001f) {
phi_6771_ = 1f;
} else {
let _e1295 = baPx;
phi_6771_ = (1f - smoothstep(0f, 0.8f, (_e1293 / _e1295)));
}
let _e1300 = phi_6771_;
phi_6864_ = _e1291;
phi_6852_ = _e1293;
phi_6773_ = _e1300;
}
let _e1302 = phi_6864_;
let _e1304 = phi_6852_;
let _e1306 = phi_6773_;
let _e1307 = ro_2;
let _e1310 = ro_2[2u];
let _e1313 = rd_3[2u];
hang = ((_e1307.xy + ((_e1102.xy * (-1.05f - _e1310)) / vec2(_e1313))) + vec2<f32>(0.06f, -0.05f));
let _e1319 = hang[0u];
let _e1321 = (abs(_e1319) < 0.95f);
phi_3736_ = _e1321;
if _e1321 {
let _e1323 = hang[1u];
phi_3736_ = (abs((_e1323 + 0.15f)) < 1.3f);
}
let _e1328 = phi_3736_;
phi_6782_ = vec3<f32>(0f, 0f, 0f);
phi_6774_ = select(0i, 1i, (_e1306 < 1f));
loop {
let _e1332 = phi_6782_;
let _e1334 = phi_6774_;
local_72 = _e1332;
if (_e1334 > 0i) {
let _e1336 = ro_2;
param_188 = _e1336;
param_189 = _e1102;
let _e1337 = baRoom_f((&param_188), (&param_189), (&param_190), (&param_191));
let _e1338 = param_190;
q_14 = _e1338;
let _e1339 = param_191;
n_6 = _e1339;
let _e1341 = n_6[1u];
phi_7248_ = _e1337;
phi_7190_ = select(0i, 1i, (_e1341 > 0.5f));
loop {
let _e1345 = phi_7248_;
let _e1347 = phi_7190_;
local_59 = _e1345;
if (_e1347 > 0i) {
param_192 = (_e1338.xz * vec2<f32>(2f, 5f));
let _e1351 = noise_ff((&param_192));
local_57 = (_e1345 * (0.97f + (0.05f * _e1351)));
continue;
} else {
break;
}
continuing {
let _e2903 = local_57;
phi_7248_ = _e2903;
phi_7190_ = (_e1347 - 1i);
}
}
let _e1357 = (_e1328 && (_e630 == 0f));
phi_3805_ = _e1357;
if _e1357 {
let _e1358 = n_6[1u];
phi_3805_ = (_e1358 > 0.5f);
}
let _e1361 = phi_3805_;
phi_3815_ = _e1361;
if _e1361 {
let _e1363 = q_14[0u];
let _e1366 = baK[0i][0u];
phi_3815_ = (abs((_e1363 - _e1366)) < 0.5f);
}
let _e1371 = phi_3815_;
phi_3821_ = _e1371;
if _e1371 {
let _e1373 = q_14[2u];
phi_3821_ = (_e1373 < -0.8f);
}
let _e1376 = phi_3821_;
phi_7264_ = 1f;
let _e2913 = local_59;
phi_7244_ = _e2913;
phi_7212_ = 1f;
phi_7191_ = select(0i, 1i, _e1376);
loop {
let _e1379 = phi_7264_;
let _e1381 = phi_7244_;
let _e1383 = phi_7212_;
let _e1385 = phi_7191_;
local_27 = _e1383;
local_67 = _e1379;
local_30 = _e1381;
local_32 = _e1381;
if (_e1385 > 0i) {
let _e1387 = baK[0i];
b_2 = _e1387;
let _e1389 = b_2[1u];
let _e1390 = baF;
let _e1391 = (_e1389 - _e1390);
let _e1393 = b_2[2u];
let _e1397 = q_14[2u];
let _e1398 = ((_e1393 - (0.16f * _e1391)) - _e1397);
let _e1400 = q_14[0u];
let _e1402 = b_2[0u];
let _e1416 = (((((_e1400 - _e1402) - (0.059f * _e1391)) - (0.03f * sin((_e1391 * 5f)))) + ((0.5f * _e1398) * _e1398)) + (0.05f * sin((_e1398 * 8f))));
let _e1417 = baH[0i];
let _e1418 = (_e1417 * 0.66f);
let _e1419 = baPx;
let _e1421 = baPx;
let _e1428 = baPx;
let _e1430 = baPx;
let _e1436 = (((1f - smoothstep(-(_e1419), _e1421, (abs(_e1416) - _e1418))) * step(0f, _e1398)) * (1f - smoothstep((0.55f - _e1428), (0.55f + _e1430), (_e1398 + (0.3f * _e1416)))));
param_193 = 0i;
param_194 = (_e1416 / _e1418);
param_195 = _e1398;
param_196 = 0.3f;
let _e1452 = baWeb_f((&param_193), (&param_194), (&param_195), (&param_196));
local_58 = (_e1379 * (1f - (((0.5f * (1f - smoothstep(-0.01f, 0.03f, (abs((_e1416 - 0.025f)) - _e1418)))) * smoothstep(-0.05f, 0f, _e1398)) * (1f - smoothstep(0.54f, 0.58f, _e1398)))));
local_60 = mix(_e1381, _e1452, vec3(_e1436));
local_61 = mix(1f, 1.4f, _e1436);
continue;
} else {
break;
}
continuing {
let _e2910 = local_58;
phi_7264_ = _e2910;
let _e2915 = local_60;
phi_7244_ = _e2915;
let _e2918 = local_61;
phi_7212_ = _e2918;
phi_7191_ = (_e1385 - 1i);
}
}
let _e1456 = baL;
let _e1457 = dot(_e1338, _e1456);
let _e1458 = dot(_e1338, _e1338);
let _e1459 = (_e1458 - 2.5f);
let _e1461 = ((_e1457 * _e1457) - _e1459);
let _e1462 = (_e1459 < 0f);
phi_3964_ = _e1462;
if !(_e1462) {
phi_3964_ = ((_e1457 < 0f) && (_e1461 > 0f));
}
let _e1468 = phi_3964_;
phi_7337_ = 0.05f;
phi_7227_ = 0f;
if _e1468 {
let _e1470 = sqrt(max(_e1461, 0f));
let _e1471 = -(_e1457);
phi_7337_ = max((_e1471 - _e1470), 0.03f);
phi_7227_ = (_e1471 + _e1470);
}
let _e1476 = phi_7337_;
let _e1478 = phi_7227_;
let _e1479 = baB;
let _e1480 = !(_e1479);
phi_3989_ = _e1480;
if _e1480 {
phi_3989_ = (_e1458 < 7f);
}
let _e1483 = phi_3989_;
phi_7197_ = 1f;
phi_7193_ = select(0i, 1i, _e1483);
loop {
let _e1486 = phi_7197_;
let _e1488 = phi_7193_;
local_63 = _e1486;
if (_e1488 > 0i) {
param_197 = ((_e1338 + (_e1339 * 0.22f)) * vec3<f32>(1.14f, 1f, 1.14f));
param_198 = 1f;
param_199 = 1f;
let _e1493 = baBag_f((&param_197), (&param_198), (&param_199));
local_62 = _e1493;
continue;
} else {
break;
}
continuing {
let _e2926 = local_62;
phi_7197_ = _e2926;
phi_7193_ = (_e1488 - 1i);
}
}
let _e1495 = baB;
phi_4020_ = _e1495;
if _e1495 {
phi_4020_ = (_e1458 < 3.6f);
}
let _e1498 = phi_4020_;
let _e2931 = local_63;
phi_7195_ = _e2931;
phi_7194_ = select(0i, 1i, _e1498);
loop {
let _e1501 = phi_7195_;
let _e1503 = phi_7194_;
local_26 = _e1501;
local_65 = _e1501;
if (_e1503 > 0i) {
param_200 = (_e1338 + (_e1339 * 0.22f));
let _e1507 = baBody_f((&param_200));
local_64 = _e1507;
continue;
} else {
break;
}
continuing {
let _e2933 = local_64;
phi_7195_ = _e2933;
phi_7194_ = (_e1503 - 1i);
}
}
let _e1509 = baB;
let _e2938 = local_65;
phi_7201_ = _e2938;
if _e1509 {
let _e1513 = local_26;
phi_7201_ = mix(1f, _e1513, (1f - smoothstep(2.2f, 3.6f, _e1458)));
}
let _e1516 = phi_7201_;
if _e1103 {
let _e1518 = q_14[0u];
phi_7199_ = mix(1f, (1f - smoothstep(0.75f, 1.25f, abs(_e1518))), _e629);
} else {
phi_7199_ = 1f;
}
let _e1524 = phi_7199_;
phi_7202_ = _e1516;
if _e1103 {
phi_7202_ = mix(1f, _e1516, _e1524);
}
let _e1527 = phi_7202_;
let _e1528 = (_e1527 * 2f);
let _e1532 = local_27;
let _e1534 = baB;
phi_4084_ = _e1534;
if _e1534 {
let _e1536 = n_6[2u];
phi_4084_ = (abs(_e1536) < 0.5f);
}
let _e1540 = phi_4084_;
phi_7273_ = (clamp((0.3f + _e1528), 0.06f, 1f) * _e1532);
let _e2948 = local_67;
phi_7253_ = _e2948;
phi_7217_ = select(0i, 1i, _e1540);
loop {
let _e1543 = phi_7273_;
let _e1545 = phi_7253_;
let _e1547 = phi_7217_;
local_69 = _e1545;
local_29 = _e1543;
local_31 = _e1543;
if (_e1547 > 0i) {
param_201 = (_e1338 + (_e1339 * 0.01f));
let _e1551 = baShut_f((&param_201));
let _e1554 = q_14[2u];
local_66 = (_e1543 * (1f - (0.5f * smoothstep(-1.1f, -0.1f, _e1554))));
local_68 = (_e1545 * _e1551);
continue;
} else {
break;
}
continuing {
let _e2945 = local_66;
phi_7273_ = _e2945;
let _e2950 = local_68;
phi_7253_ = _e2950;
phi_7217_ = (_e1547 - 1i);
}
}
let _e1560 = (_e1478 > 0f);
phi_4120_ = _e1560;
if _e1560 {
let _e1561 = n_6[1u];
phi_4120_ = (_e1561 > -0.5f);
}
let _e1564 = phi_4120_;
phi_4132_ = _e1564;
if _e1564 {
let _e1565 = baB;
let _e1566 = !(_e1565);
phi_4131_ = _e1566;
if !(_e1566) {
let _e1568 = n_6[1u];
phi_4131_ = (_e1568 > 0.5f);
}
let _e1571 = phi_4131_;
phi_4132_ = _e1571;
}
let _e1573 = phi_4132_;
let _e2957 = local_69;
phi_7250_ = _e2957;
phi_7229_ = select(0i, 1i, _e1573);
loop {
let _e1576 = phi_7250_;
let _e1578 = phi_7229_;
local_28 = _e1576;
if (_e1578 > 0i) {
let _e1581 = given.uTone;
param_202 = _e1338;
param_203 = _e1476;
param_204 = _e1478;
param_205 = mix(4f, 11f, _e1581);
let _e1583 = baCast_f((&param_202), (&param_203), (&param_204), (&param_205));
local_70 = (_e1576 * mix(1f, _e1583, (smoothstep(0f, 1f, (_e1478 - _e1476)) * _e1524)));
continue;
} else {
break;
}
continuing {
let _e2959 = local_70;
phi_7250_ = _e2959;
phi_7229_ = (_e1578 - 1i);
}
}
param_206 = _e1339;
let _e1591 = local_28;
param_207 = _e1591;
let _e1593 = local_29;
param_208 = _e1593;
let _e1594 = baLightAt_f((&param_206), (&param_207), (&param_208));
let _e1596 = local_30;
let _e1601 = q_14[0u];
let _e1606 = baCl;
let _e1613 = local_31;
param_209 = _e679;
let _e1615 = baDn_f((&param_209));
let _e1620 = _e1338.yz;
param_210 = _e674;
let _e1627 = baUp_f((&param_210));
let _e1629 = ((((_e1596 * _e1594) * (1f - ((0.14f * (1f - _e629)) * smoothstep(-2f, 3f, _e1601)))) + (((mix(vec3<f32>(0.1f, 0.05f, 0.01f), (_e1606 * 0.2f), _e693) * (1f - clamp(_e1528, 0f, 1f))) * _e1613) * (1f + (5f * _e1615)))) * mix(1f, (0.05f + (0.95f * exp((-0.2f * mix(_e1458, dot(_e1620, _e1620), _e629))))), _e1627));
phi_7302_ = _e1629;
if (_e679 < 0f) {
let _e1631 = baCl;
let _e1634 = local_32;
phi_7302_ = (_e1629 - (((((_e1631 * _e679) * _e1634) * (0.5f + _e761)) * exp(((-0.5f * _e1458) + 0.6f))) * _e1524));
}
let _e1645 = phi_7302_;
let _e1647 = baB;
phi_7442_ = _e1645;
if ((_e674 < 0f) && !(_e1647)) {
param_211 = _e1102;
let _e1650 = baSky_f((&param_211));
let _e1652 = ro_2;
phi_7442_ = mix(_e1645, _e1650, vec3((-(_e674) * smoothstep(9f, 34f, length((_e1338 - _e1652))))));
}
let _e1660 = phi_7442_;
local_56 = _e1660;
continue;
} else {
break;
}
continuing {
let _e2899 = local_56;
phi_6782_ = _e2899;
phi_6774_ = (_e1334 - 1i);
}
}
phi_6883_ = _e1306;
let _e2973 = local_72;
phi_6781_ = _e2973;
phi_6779_ = vec2<f32>(0f, 0f);
phi_6777_ = vec3<f32>(0f, 0f, 0f);
phi_6776_ = select(0i, 1i, (_e1306 > 0f));
loop {
let _e1665 = phi_6883_;
let _e1667 = phi_6781_;
let _e1669 = phi_6779_;
let _e1671 = phi_6777_;
let _e1673 = phi_6776_;
local_47 = _e1669;
local_48 = _e1671;
local_49 = _e1667;
local_50 = _e1665;
if (_e1673 > 0i) {
let _e1675 = ro_2;
let _e1677 = (_e1675 + (_e1102 * _e1302));
q_15 = _e1677;
n0_ = vec3<f32>(0f, 0.0000001f, 0f);
phi_6892_ = 0i;
loop {
let _e1679 = phi_6892_;
if (_e1679 < 3i) {
let _e1687 = vec3<f32>(select(0f, 1f, (_e1679 == 0i)), select(0f, 1f, (_e1679 == 1i)), select(0f, 1f, (_e1679 == 2i)));
param_212 = (_e1677 + (_e1687 * 0.006f));
let _e1690 = baBody_f((&param_212));
let _e1693 = n0_;
n0_ = (_e1693 + (_e1687 * (_e1690 - _e1304)));
continue;
} else {
break;
}
continuing {
phi_6892_ = (_e1679 + 1i);
}
}
phi_7003_ = _e1665;
if (_e1304 > 0.001f) {
let _e1698 = baPx;
let _e1699 = n0_;
phi_7003_ = (1f - smoothstep(0f, 0.8f, ((_e1304 * 0.006f) / (_e1698 * max(length(_e1699), 0.00001f)))));
}
let _e1707 = phi_7003_;
let _e1708 = n0_;
let _e1709 = normalize(_e1708);
n0_ = _e1709;
let _e1711 = normalize(cross(_e1709, vec3<f32>(0.13f, 0.31f, 0.94f)));
let _e1712 = cross(_e1709, _e1711);
hf = vec3<f32>(0f, 0f, 0f);
local_71 = _e1707;
phi_6894_ = 0i;
loop {
let _e1714 = phi_6894_;
if (_e1714 < 3i) {
let _e1722 = vec3<f32>(select(0f, 1f, (_e1714 == 0i)), select(0f, 1f, (_e1714 == 1i)), select(0f, 1f, (_e1714 == 2i)));
o_1 = _e1722;
let _e1724 = o_1[1u];
let _e1727 = o_1[2u];
param_213 = (_e1677 + (((_e1711 * _e1724) + (_e1712 * _e1727)) * 0.006f));
let _e1732 = baFine_f((&param_213));
let _e1734 = hf;
hf = (_e1734 + (_e1722 * _e1732));
continue;
} else {
break;
}
continuing {
phi_6894_ = (_e1714 + 1i);
}
}
let _e1738 = hf[0u];
let _e1739 = n0_;
let _e1741 = hf[1u];
let _e1745 = hf[2u];
param_214 = _e669;
let _e1749 = baUp_f((&param_214));
let _e1755 = normalize((_e1739 - ((((_e1711 * (_e1741 - _e1738)) + (_e1712 * (_e1745 - _e1738))) * (1f - (0.45f * _e1749))) * vec3<f32>(166.66667f, 166.66667f, 166.66667f))));
param_215 = _e1677;
let _e1756 = baTurn_f((&param_215));
w = _e1756;
let _e1757 = baCl;
let _e1762 = w[2u];
param_216 = (((_e1756.xy * 1.7f) + vec2<f32>(8f, 8f)) + vec2(_e1762));
let _e1765 = noise_ff((&param_216));
let _e1768 = (_e1757 * (0.84f + (0.32f * _e1765)));
let _e1770 = baSide;
let _e1771 = (dot(_e1756, vec3<f32>(0.982f, -0.19f, 0f)) + _e1770);
let _e1773 = ((_e1771 * 1.7857143f) + 0.5f);
let _e1779 = abs(((abs((fract(_e1773) - 0.5f)) * 0.56f) - 0.28f));
phi_6895_ = _e1768;
if (_e679 > 0f) {
let _e1783 = given.uKind[3i];
phi_6895_ = mix(_e1768, (((_e1783 * _e1783) * 0.85f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((_e679 * smoothstep(-0.06f, 0.06f, sin(((3.1415927f * _e1773) + 0.001f))))));
}
let _e1795 = phi_6895_;
let _e1796 = baPx;
let _e1811 = w[2u];
let _e1812 = (_e1811 < 0f);
phi_4520_ = _e1812;
if _e1812 {
phi_4520_ = (abs(_e1771) < 0.15f);
}
let _e1816 = phi_4520_;
phi_6981_ = (_e1795 * ((1f - (0.3f * clamp((1f - (_e1779 / (0.004f + _e1796))), 0f, 1f))) + (0.08f * clamp((1f - (abs((_e1779 - 0.022f)) * 50f)), 0f, 1f))));
phi_6951_ = 0f;
phi_6896_ = select(0i, 1i, _e1816);
loop {
let _e1819 = phi_6981_;
let _e1821 = phi_6951_;
let _e1823 = phi_6896_;
local_78 = _e1819;
local_80 = _e1821;
if (_e1823 > 0i) {
param_217 = _e1756;
let _e1825 = baTuft_f((&param_217));
u_2 = _e1825;
let _e1826 = baPx;
let _e1829 = u_2[0u];
let _e1836 = u_2[1u];
let _e1848 = baPx;
let _e1850 = u_2[0u];
let _e1858 = length(_e1825.xy);
let _e1859 = baPx;
let _e1861 = baPx;
let _e1864 = (1f - smoothstep((0.027f - _e1859), (0.027f + _e1861), _e1858));
let _e1865 = baCl;
let _e1868 = given.uKeys;
let _e1879 = baCl;
let _e1885 = u_2[2u];
let _e1889 = given.uBands[i32(_e1885)];
local_76 = mix((((mix(_e1819, mix(vec3<f32>(0.75f, 0.55f, 0.28f), (_e1819 * 1.5f), _e693), vec3((0.6f * ((1f - smoothstep(0.004f, (0.007f + _e1826), abs((abs(_e1829) - 0.026f)))) * smoothstep(0.1f, 0.3f, abs((fract((_e1836 * 26f)) - 0.5f))))))) * (1f - (0.6f * (1f - smoothstep(0.002f, (0.005f + _e1848), abs(_e1850)))))) + ((mix(vec3<f32>(0.5f, 0.3f, 0.1f), _e1865, _e693) * _e1868) * (1f - smoothstep(0.02f, 0.15f, _e1858)))) * (1f - (0.4f * (1f - smoothstep(0.02f, 0.05f, _e1858))))), (mix(vec3<f32>(0.2f, 0.075f, 0.03f), (_e1879 * 0.35f), _e693) * ((1f + (9f * _e1868)) + (3f * _e1889))), vec3(_e1864));
local_77 = _e1864;
continue;
} else {
break;
}
continuing {
let _e2990 = local_76;
phi_6981_ = _e2990;
let _e2993 = local_77;
phi_6951_ = _e2993;
phi_6896_ = (_e1823 - 1i);
}
}
let _e1900 = w[2u];
let _e1902 = (length((_e1756 - (vec3<f32>(-0.76f, 0.28f, -0.585f) * dot(_e1756, vec3<f32>(-0.76f, 0.28f, -0.585f))))) + step(0f, _e1900));
let _e2997 = local_78;
phi_6980_ = _e2997;
let _e3002 = local_80;
phi_6950_ = _e3002;
phi_6897_ = select(0i, 1i, (_e1902 < 0.12f));
loop {
let _e1906 = phi_6980_;
let _e1908 = phi_6950_;
let _e1910 = phi_6897_;
local_83 = _e1906;
local_85 = _e1908;
if (_e1910 > 0i) {
let _e1912 = baPx;
let _e1914 = baPx;
let _e1917 = (1f - smoothstep((0.072f - _e1912), (0.072f + _e1914), _e1902));
local_79 = mix((_e1906 * (1f - (0.3f * (1f - smoothstep(0.07f, 0.1f, _e1902))))), mix(vec3<f32>(0.17f, 0.16f, 0.15f), vec3<f32>(0.4f, 0.38f, 0.34f), vec3((1f - smoothstep(0.024f, 0.03f, _e1902)))), vec3(_e1917));
local_81 = max(_e1908, _e1917);
continue;
} else {
break;
}
continuing {
let _e2999 = local_79;
phi_6980_ = _e2999;
let _e3004 = local_81;
phi_6950_ = _e3004;
phi_6897_ = (_e1910 - 1i);
}
}
let _e1931 = baN[0i];
let _e1933 = baC[0i];
let _e1934 = (dot(_e1931, _e1756) - _e1933);
let _e1935 = baN[0i];
let _e1936 = n0_;
let _e1937 = dot(_e1935, _e1936);
let _e1944 = baH[0i];
let _e1945 = ((abs(_e1934) * inverseSqrt(max((1f - (_e1937 * _e1937)), 0.07f))) - _e1944);
let _e1947 = baPx;
let _e1950 = clamp((0.5f - ((0.5f * _e1945) / _e1947)), 0f, 1f);
let _e1951 = max(_e1945, 0f);
let _e1954 = clamp((1f - (_e1951 * 5f)), 0f, 1f);
let _e1962 = (1f - ((((0.5f * _e1954) * _e1954) * _e1954) * clamp(((_e1945 + 0.01f) * 70f), 0f, 1f)));
phi_6935_ = 0f;
if false {
phi_6935_ = (exp((_e1951 * -5f)) * (1f - _e1950));
}
let _e1969 = phi_6935_;
phi_7123_ = 0f;
phi_6922_ = 0f;
phi_6906_ = _e1962;
if (_e1950 > 0f) {
let _e1971 = baH[0i];
phi_7123_ = (_e1934 / _e1971);
phi_6922_ = _e1950;
phi_6906_ = mix(_e1962, 1f, _e1950);
}
let _e1975 = phi_7123_;
let _e1977 = phi_6922_;
let _e1979 = phi_6906_;
let _e1980 = baN[1i];
let _e1982 = baC[1i];
let _e1983 = (dot(_e1980, _e1756) - _e1982);
let _e1984 = baN[1i];
let _e1985 = n0_;
let _e1986 = dot(_e1984, _e1985);
let _e1993 = baH[1i];
let _e1994 = ((abs(_e1983) * inverseSqrt(max((1f - (_e1986 * _e1986)), 0.07f))) - _e1993);
let _e1996 = baPx;
let _e1999 = clamp((0.5f - ((0.5f * _e1994) / _e1996)), 0f, 1f);
let _e2000 = max(_e1994, 0f);
let _e2003 = clamp((1f - (_e2000 * 5f)), 0f, 1f);
let _e2012 = (_e1979 * (1f - ((((0.5f * _e2003) * _e2003) * _e2003) * clamp(((_e1994 + 0.01f) * 70f), 0f, 1f))));
phi_6933_ = _e1969;
if false {
phi_6933_ = (exp((_e2000 * -5f)) * (1f - _e1999));
}
let _e2019 = phi_6933_;
phi_7121_ = _e1975;
phi_7110_ = 0i;
phi_6920_ = _e1977;
phi_6908_ = _e2012;
if (_e1999 > 0f) {
let _e2021 = baH[1i];
phi_7121_ = (_e1983 / _e2021);
phi_7110_ = 1i;
phi_6920_ = _e1999;
phi_6908_ = mix(_e2012, 1f, _e1999);
}
let _e2025 = phi_7121_;
let _e2027 = phi_7110_;
let _e2029 = phi_6920_;
let _e2031 = phi_6908_;
let _e2032 = baN[2i];
let _e2034 = baC[2i];
let _e2035 = (dot(_e2032, _e1756) - _e2034);
let _e2036 = baN[2i];
let _e2037 = n0_;
let _e2038 = dot(_e2036, _e2037);
let _e2045 = baH[2i];
let _e2046 = ((abs(_e2035) * inverseSqrt(max((1f - (_e2038 * _e2038)), 0.07f))) - _e2045);
let _e2048 = baPx;
let _e2051 = clamp((0.5f - ((0.5f * _e2046) / _e2048)), 0f, 1f);
let _e2052 = max(_e2046, 0f);
let _e2055 = clamp((1f - (_e2052 * 5f)), 0f, 1f);
let _e2064 = (_e2031 * (1f - ((((0.5f * _e2055) * _e2055) * _e2055) * clamp(((_e2046 + 0.01f) * 70f), 0f, 1f))));
phi_6931_ = _e2019;
if false {
phi_6931_ = (exp((_e2052 * -5f)) * (1f - _e2051));
}
let _e2071 = phi_6931_;
phi_7119_ = _e2025;
phi_7108_ = _e2027;
phi_6918_ = _e2029;
phi_6910_ = _e2064;
if (_e2051 > 0f) {
let _e2073 = baH[2i];
phi_7119_ = (_e2035 / _e2073);
phi_7108_ = 2i;
phi_6918_ = _e2051;
phi_6910_ = mix(_e2064, 1f, _e2051);
}
let _e2077 = phi_7119_;
let _e2079 = phi_7108_;
let _e2081 = phi_6918_;
let _e2083 = phi_6910_;
let _e2084 = baN[3i];
let _e2086 = baC[3i];
let _e2087 = (dot(_e2084, _e1756) - _e2086);
let _e2088 = baN[3i];
let _e2089 = n0_;
let _e2090 = dot(_e2088, _e2089);
let _e2097 = baH[3i];
let _e2098 = ((abs(_e2087) * inverseSqrt(max((1f - (_e2090 * _e2090)), 0.07f))) - _e2097);
let _e2100 = baPx;
let _e2103 = clamp((0.5f - ((0.5f * _e2098) / _e2100)), 0f, 1f);
let _e2104 = max(_e2098, 0f);
let _e2107 = clamp((1f - (_e2104 * 5f)), 0f, 1f);
let _e2116 = (_e2083 * (1f - ((((0.5f * _e2107) * _e2107) * _e2107) * clamp(((_e2098 + 0.01f) * 70f), 0f, 1f))));
phi_6929_ = _e2071;
if false {
phi_6929_ = (exp((_e2104 * -5f)) * (1f - _e2103));
}
let _e2123 = phi_6929_;
phi_7117_ = _e2077;
phi_7106_ = _e2079;
phi_6916_ = _e2081;
phi_6912_ = _e2116;
if (_e2103 > 0f) {
let _e2125 = baH[3i];
phi_7117_ = (_e2087 / _e2125);
phi_7106_ = 3i;
phi_6916_ = _e2103;
phi_6912_ = mix(_e2116, 1f, _e2103);
}
let _e2129 = phi_7117_;
let _e2131 = phi_7106_;
let _e2133 = phi_6916_;
let _e2135 = phi_6912_;
let _e2136 = baN[4i];
let _e2138 = baC[4i];
let _e2139 = (dot(_e2136, _e1756) - _e2138);
let _e2140 = baN[4i];
let _e2141 = n0_;
let _e2142 = dot(_e2140, _e2141);
let _e2149 = baH[4i];
let _e2150 = ((abs(_e2139) * inverseSqrt(max((1f - (_e2142 * _e2142)), 0.07f))) - _e2149);
let _e2152 = baPx;
let _e2155 = clamp((0.5f - ((0.5f * _e2150) / _e2152)), 0f, 1f);
let _e2156 = max(_e2150, 0f);
let _e2159 = clamp((1f - (_e2156 * 5f)), 0f, 1f);
let _e2168 = (_e2135 * (1f - ((((0.5f * _e2159) * _e2159) * _e2159) * clamp(((_e2150 + 0.01f) * 70f), 0f, 1f))));
phi_6927_ = _e2123;
if true {
phi_6927_ = (exp((_e2156 * -5f)) * (1f - _e2155));
}
let _e2175 = phi_6927_;
phi_7115_ = _e2129;
phi_7104_ = _e2131;
phi_6937_ = _e2168;
phi_6914_ = _e2133;
if (_e2155 > 0f) {
let _e2177 = baH[4i];
phi_7115_ = (_e2139 / _e2177);
phi_7104_ = 4i;
phi_6937_ = mix(_e2168, 1f, _e2155);
phi_6914_ = _e2155;
}
let _e2181 = phi_7115_;
let _e2183 = phi_7104_;
let _e2185 = phi_6937_;
let _e2187 = phi_6914_;
phi_7009_ = _e1671;
let _e3035 = local_83;
phi_6969_ = _e3035;
let _e3040 = local_85;
phi_6939_ = _e3040;
phi_6924_ = select(0i, 1i, (_e2187 > 0f));
phi_7424_ = _e1669;
loop {
let _e2191 = phi_7009_;
let _e2193 = phi_6969_;
let _e2195 = phi_6939_;
let _e2197 = phi_6924_;
let _e2199 = phi_7424_;
local_74 = _e2199;
local_33 = _e2195;
local_36 = _e2193;
local_37 = _e2191;
local_38 = _e2193;
local_39 = _e2193;
local_42 = _e2193;
local_43 = _e2193;
local_45 = _e2193;
local_46 = _e2195;
if (_e2197 > 0i) {
let _e2201 = w[2u];
let _e2203 = w[0u];
let _e2206 = baN[_e2183][1u];
let _e2209 = w[1u];
let _e2212 = baN[_e2183][0u];
let _e2216 = atan2(_e2201, (((_e2203 * _e2206) - (_e2209 * _e2212)) + 0.00001f));
param_218 = _e2183;
param_219 = _e2181;
param_220 = _e2216;
param_221 = 0f;
let _e2224 = baWeb_f((&param_218), (&param_219), (&param_220), (&param_221));
param_222 = _e2183;
param_223 = _e2181;
param_224 = _e2216;
param_225 = 1f;
let _e2225 = baWeb_f((&param_222), (&param_223), (&param_224), (&param_225));
local_82 = ((_e2225 - _e2224) * _e2187);
local_84 = mix(_e2193, _e2224, vec3(_e2187));
local_86 = (_e2195 * (1f - _e2187));
local_87 = vec2<f32>(fract(((_e2216 * 0.15915494f) + 0.5f)), (0.1f + (0.2f * f32(_e2183))));
continue;
} else {
break;
}
continuing {
let _e3032 = local_82;
phi_7009_ = _e3032;
let _e3037 = local_84;
phi_6969_ = _e3037;
let _e3042 = local_86;
phi_6939_ = _e3042;
phi_6924_ = (_e2197 - 1i);
let _e3046 = local_87;
phi_7424_ = _e3046;
}
}
param_226 = 4i;
let _e2233 = baDye_f((&param_226));
let _e2240 = local_33;
let _e2245 = (_e2185 * clamp((1f + (((_e1738 * 8f) * (1f - _e2187)) * (1f - _e2240))), 0f, 1f));
let _e2247 = n0_;
param_227 = (_e1677 + (_e2247 * 0.22f));
let _e2250 = baBody_f((&param_227));
let _e2251 = n0_;
let _e2252 = baL;
let _e2254 = (dot(_e2251, _e2252) > -0.1f);
phi_5185_ = _e2254;
if _e2254 {
let _e2256 = n0_[2u];
phi_5185_ = (_e2256 < 0f);
}
let _e2259 = phi_5185_;
phi_6960_ = mix(0.35f, 1f, _e2185);
phi_6957_ = select(0i, 1i, _e2259);
loop {
let _e2262 = phi_6960_;
let _e2264 = phi_6957_;
local_90 = _e2262;
if (_e2264 > 0i) {
let _e2266 = n0_;
param_228 = 0i;
param_229 = (_e1677 + (_e2266 * 0.01f));
let _e2269 = baL;
param_230 = _e2269;
param_231 = 0.02f;
let _e2270 = baStrap_f((&param_228), (&param_229), (&param_230), (&param_231), (&param_232));
let _e2271 = param_232;
uv_2 = _e2271;
let _e2275 = n0_;
param_233 = 1i;
param_234 = (_e1677 + (_e2275 * 0.01f));
let _e2278 = baL;
param_235 = _e2278;
param_236 = 0.02f;
let _e2279 = baStrap_f((&param_233), (&param_234), (&param_235), (&param_236), (&param_237));
let _e2280 = param_237;
uv_2 = _e2280;
let _e2284 = n0_;
param_238 = 2i;
param_239 = (_e1677 + (_e2284 * 0.01f));
let _e2287 = baL;
param_240 = _e2287;
param_241 = 0.02f;
let _e2288 = baStrap_f((&param_238), (&param_239), (&param_240), (&param_241), (&param_242));
let _e2289 = param_242;
uv_2 = _e2289;
let _e2293 = n0_;
param_243 = 3i;
param_244 = (_e1677 + (_e2293 * 0.01f));
let _e2296 = baL;
param_245 = _e2296;
param_246 = 0.02f;
let _e2297 = baStrap_f((&param_243), (&param_244), (&param_245), (&param_246), (&param_247));
let _e2298 = param_247;
uv_2 = _e2298;
let _e2302 = n0_;
param_248 = 4i;
param_249 = (_e1677 + (_e2302 * 0.01f));
let _e2305 = baL;
param_250 = _e2305;
param_251 = 0.02f;
let _e2306 = baStrap_f((&param_248), (&param_249), (&param_250), (&param_251), (&param_252));
let _e2307 = param_252;
uv_2 = _e2307;
local_88 = (((((_e2262 * (1f - (0.7f * _e2270))) * (1f - (0.7f * _e2279))) * (1f - (0.7f * _e2288))) * (1f - (0.7f * _e2297))) * (1f - (0.7f * _e2306)));
continue;
} else {
break;
}
continuing {
let _e3051 = local_88;
phi_6960_ = _e3051;
phi_6957_ = (_e2264 - 1i);
}
}
let _e2316 = baB;
phi_6964_ = (clamp((0.35f + (_e2250 * 3.3333333f)), 0f, 1f) * _e2245);
let _e3058 = local_90;
phi_6959_ = _e3058;
phi_6958_ = select(0i, 1i, _e2316);
loop {
let _e2319 = phi_6964_;
let _e2321 = phi_6959_;
let _e2323 = phi_6958_;
local_34 = _e2321;
local_92 = _e2321;
local_35 = _e2319;
local_40 = _e2319;
local_41 = _e2319;
local_44 = _e2319;
if (_e2323 > 0i) {
let _e2325 = n0_;
param_253 = (_e1677 + (_e2325 * 0.01f));
let _e2328 = baShut_f((&param_253));
let _e2331 = q_15[2u];
local_89 = (_e2319 * (1f - (0.5f * smoothstep(-1.1f, -0.1f, _e2331))));
local_91 = (_e2321 * _e2328);
continue;
} else {
break;
}
continuing {
let _e3055 = local_89;
phi_6964_ = _e3055;
let _e3060 = local_91;
phi_6959_ = _e3060;
phi_6958_ = (_e2323 - 1i);
}
}
let _e2337 = n0_;
let _e2338 = baL;
let _e3065 = local_92;
phi_6962_ = _e3065;
if (dot(_e2337, _e2338) > -0.1f) {
let _e2341 = n0_;
let _e2345 = given.uTone;
param_254 = (_e1677 + (_e2341 * 0.03f));
param_255 = mix(5.5f, 15f, _e2345);
let _e2347 = baShade_f((&param_254), (&param_255));
let _e2349 = local_34;
phi_6962_ = (_e2349 * _e2347);
}
let _e2352 = phi_6962_;
param_256 = _e1755;
param_257 = _e2352;
let _e2354 = local_35;
param_258 = _e2354;
let _e2355 = baLightAt_f((&param_256), (&param_257), (&param_258));
let _e2357 = local_36;
let _e2361 = local_37;
let _e2364 = local_38;
let _e2366 = local_39;
let _e2370 = local_40;
let _e2375 = ((_e2357 * _e2355) + ((((_e2364 * _e2366) * 0.6f) * (1f - _e2370)) * (0.3f + _e2352)));
local_75 = (_e2361 * (_e2355 * _e1707));
phi_7031_ = _e2375;
if (_e669 > 0f) {
let _e2377 = normalize(_e1102);
let _e2378 = reflect(_e2377, _e1755);
rf = _e2378;
let _e2379 = baL;
let _e2380 = dot(_e2378, _e2379);
let _e2382 = (1f + dot(_e2377, _e1755));
let _e2384 = rf[1u];
param_259 = (_e2378 * 3f);
let _e2386 = noise_f((&param_259));
let _e2392 = rf[0u];
let _e2394 = rf[1u];
param_260 = _e674;
let _e2399 = baUp_f((&param_260));
let _e2404 = local_41;
let _e2416 = local_42;
let _e2420 = (((0.5f * _e2382) * _e2382) * _e2382);
phi_7031_ = mix(_e2375, (((((sqrt(_e2416) * (1f - _e2420)) + vec3(_e2420)) * ((((mix(0.12f, 0.62f, smoothstep(-0.35f, 0.25f, (_e2384 + (0.25f * _e2386)))) + (0.5f * smoothstep(0.3f, 0.9f, ((_e2392 * 0.6f) + _e2394)))) * (1f - (0.75f * _e2399))) * _e2404) + (((0.7f * smoothstep(0.55f, 0.8f, _e2380)) + (2.5f * smoothstep(0.93f, 0.97f, _e2380))) * (0.25f + (0.75f * _e2352))))) * 1.25f) * vec3<f32>(1f, 0.98f, 0.95f)), vec3((_e669 * (1f - (0.8f * _e2187)))));
}
let _e2434 = phi_7031_;
phi_7035_ = _e2434;
if (_e669 < 0f) {
let _e2437 = n0_;
let _e2439 = (1f + dot(normalize(_e1102), _e2437));
param_261 = (_e1756 * 23f);
let _e2441 = baSkew_f((&param_261));
param_262 = _e2441;
let _e2442 = noise_f((&param_262));
let _e2447 = local_43;
let _e2454 = local_44;
phi_7035_ = mix(_e2434, ((_e2434 * (0.85f + (0.3f * _e2442))) + (((((_e2447 * _e2439) * _e2439) * (0.5f + _e2352)) * 0.9f) * _e2454)), vec3(-(_e669)));
}
let _e2461 = phi_7035_;
phi_7049_ = _e2461;
if (_e679 < 0f) {
let _e2466 = clamp(-(dot(normalize(_e1102), _e1755)), 0f, 1f);
let _e2467 = baCl;
let _e2472 = baCl;
let _e2474 = baCl;
phi_7049_ = mix(_e2461, ((((_e2467 * (0.35f + ((1.9f * _e2466) * _e2466))) + (((((_e2472 * 0.5f) * _e2474) * _e2466) * _e2466) * _e2466)) * (((0.7f + (0.6f * _e761)) + (0.4f * _e718)) + (0.3f * _e708))) * (0.4f + (0.6f * _e2245))), vec3((-(_e679) * (1f - (0.85f * _e2187)))));
}
let _e2497 = phi_7049_;
let _e2499 = local_45;
let _e2503 = local_46;
let _e2505 = baL;
local_73 = mix(_e1667, (_e2497 + (((_e2499 * ((_e2233 * _e713) * _e2175)) * 3f) + vec3((((0.5f * _e2503) * pow(clamp(dot(_e1755, normalize((_e2505 - _e1102))), 0f, 1f), 40f)) * _e2352)))), vec3(_e1707));
continue;
} else {
break;
}
continuing {
let _e2970 = local_71;
phi_6883_ = _e2970;
let _e2975 = local_73;
phi_6781_ = _e2975;
let _e2978 = local_74;
phi_6779_ = _e2978;
let _e2981 = local_75;
phi_6777_ = _e2981;
phi_6776_ = (_e1673 - 1i);
}
}
let _e2520 = local_47;
param_263 = _e2520;
let _e2521 = piece_f((&param_263));
let _e2526 = local_48;
let _e2529 = local_49;
let _e2531 = baB;
phi_6786_ = (_e2529 + (_e2526 * clamp((_e2521.w * _e706), 0f, 1f)));
phi_6783_ = select(0i, 1i, _e2531);
loop {
let _e2534 = phi_6786_;
let _e2536 = phi_6783_;
local_94 = _e2534;
if (_e2536 > 0i) {
let _e2539 = h_4[0u];
let _e2542 = (vec2<f32>(0.9f, 0.64f) - _e1180.yz);
s_2 = vec3<f32>((_e2539 - -0.97f), _e2542.x, _e2542.y);
let _e2547 = s_2[0u];
let _e2549 = s_2[1u];
let _e2552 = s_2[2u];
let _e2553 = min(min(_e2547, _e2549), _e2552);
let _e2554 = s_2[0u];
if (_e2553 == _e2554) {
let _e2557 = tw[0u];
phi_6856_ = vec2<f32>(0.745f, _e2557);
} else {
let _e2559 = s_2[1u];
if (_e2553 == _e2559) {
let _e2562 = tw[1u];
phi_6855_ = vec2<f32>(0.525f, _e2562);
} else {
let _e2565 = tw[2u];
phi_6855_ = vec2<f32>(0.63f, _e2565);
}
let _e2568 = phi_6855_;
phi_6856_ = _e2568;
}
let _e2570 = phi_6856_;
a_5 = _e2570;
let _e2571 = baPx;
let _e2578 = baF;
let _e2580 = ro_2[1u];
let _e2582 = rd_3[1u];
let _e2584 = a_5[1u];
let _e2589 = a_5[1u];
if (_e1302 < _e2589) {
let _e2592 = local_50;
phi_6885_ = (1f - _e2592);
} else {
phi_6885_ = 1f;
}
let _e2595 = phi_6885_;
let _e2598 = a_5[0u];
param_264 = vec3<f32>(0f, 0f, -1f);
param_265 = 1f;
param_266 = 0.9f;
let _e2599 = baLightAt_f((&param_264), (&param_265), (&param_266));
let _e2601 = h_4[0u];
local_93 = mix(_e2534, ((_e2599 * _e2598) * (1f - (0.14f * smoothstep(-2f, 3f, _e2601)))), vec3((((clamp((1f - (_e2553 / (0.75f * _e2571))), 0f, 1f) * step(0f, _e2553)) * step(_e2578, (_e2580 + (_e2582 * _e2584)))) * _e2595)));
continue;
} else {
break;
}
continuing {
let _e3086 = local_93;
phi_6786_ = _e3086;
phi_6783_ = (_e2536 - 1i);
}
}
let _e3094 = local_94;
phi_6785_ = _e3094;
phi_6784_ = select(0i, 1i, _e1328);
phi_6847_ = _e1304;
loop {
let _e2611 = phi_6785_;
let _e2613 = phi_6784_;
let _e2615 = phi_6847_;
local_51 = _e2611;
if (_e2613 > 0i) {
at = vec2<f32>(0f, 0f);
o_2 = vec2<f32>(0f, 0f);
param_267 = 0i;
let _e2617 = ro_2;
param_268 = _e2617;
param_269 = _e1102;
let _e2618 = baPx;
param_270 = _e2618;
let _e2619 = baStrap_f((&param_267), (&param_268), (&param_269), (&param_270), (&param_271));
let _e2620 = param_271;
uv_2 = _e2620;
phi_6846_ = _e2615;
phi_6796_ = -1i;
if (_e2619 > 0f) {
let _e2622 = uv_2;
at = _e2622.xy;
phi_6846_ = _e2619;
phi_6796_ = 0i;
}
let _e2625 = phi_6846_;
let _e2627 = phi_6796_;
let _e2628 = uv_2;
let _e2629 = _e2628.yz;
phi_6807_ = -1i;
if (dot(_e2629, _e2629) < 0.03f) {
let _e2633 = uv_2[2u];
let _e2635 = uv_2[1u];
o_2 = vec2<f32>(_e2633, -(_e2635));
phi_6807_ = 0i;
}
let _e2639 = phi_6807_;
param_272 = 1i;
let _e2640 = ro_2;
param_273 = _e2640;
param_274 = _e1102;
let _e2641 = baPx;
param_275 = _e2641;
let _e2642 = baStrap_f((&param_272), (&param_273), (&param_274), (&param_275), (&param_276));
let _e2643 = param_276;
uv_2 = _e2643;
phi_6844_ = _e2625;
phi_6794_ = _e2627;
if (_e2642 > 0f) {
let _e2645 = uv_2;
at = _e2645.xy;
phi_6844_ = _e2642;
phi_6794_ = 1i;
}
let _e2648 = phi_6844_;
let _e2650 = phi_6794_;
let _e2651 = uv_2;
let _e2652 = _e2651.yz;
phi_6805_ = _e2639;
if (dot(_e2652, _e2652) < 0.03f) {
let _e2656 = uv_2[2u];
let _e2658 = uv_2[1u];
o_2 = vec2<f32>(_e2656, -(_e2658));
phi_6805_ = 1i;
}
let _e2662 = phi_6805_;
param_277 = 2i;
let _e2663 = ro_2;
param_278 = _e2663;
param_279 = _e1102;
let _e2664 = baPx;
param_280 = _e2664;
let _e2665 = baStrap_f((&param_277), (&param_278), (&param_279), (&param_280), (&param_281));
let _e2666 = param_281;
uv_2 = _e2666;
phi_6842_ = _e2648;
phi_6792_ = _e2650;
if (_e2665 > 0f) {
let _e2668 = uv_2;
at = _e2668.xy;
phi_6842_ = _e2665;
phi_6792_ = 2i;
}
let _e2671 = phi_6842_;
let _e2673 = phi_6792_;
let _e2674 = uv_2;
let _e2675 = _e2674.yz;
phi_6803_ = _e2662;
if (dot(_e2675, _e2675) < 0.03f) {
let _e2679 = uv_2[2u];
let _e2681 = uv_2[1u];
o_2 = vec2<f32>(_e2679, -(_e2681));
phi_6803_ = 2i;
}
let _e2685 = phi_6803_;
param_282 = 3i;
let _e2686 = ro_2;
param_283 = _e2686;
param_284 = _e1102;
let _e2687 = baPx;
param_285 = _e2687;
let _e2688 = baStrap_f((&param_282), (&param_283), (&param_284), (&param_285), (&param_286));
let _e2689 = param_286;
uv_2 = _e2689;
phi_6840_ = _e2671;
phi_6790_ = _e2673;
if (_e2688 > 0f) {
let _e2691 = uv_2;
at = _e2691.xy;
phi_6840_ = _e2688;
phi_6790_ = 3i;
}
let _e2694 = phi_6840_;
let _e2696 = phi_6790_;
let _e2697 = uv_2;
let _e2698 = _e2697.yz;
phi_6801_ = _e2685;
if (dot(_e2698, _e2698) < 0.03f) {
let _e2702 = uv_2[2u];
let _e2704 = uv_2[1u];
o_2 = vec2<f32>(_e2702, -(_e2704));
phi_6801_ = 3i;
}
let _e2708 = phi_6801_;
param_287 = 4i;
let _e2709 = ro_2;
param_288 = _e2709;
param_289 = _e1102;
let _e2710 = baPx;
param_290 = _e2710;
let _e2711 = baStrap_f((&param_287), (&param_288), (&param_289), (&param_290), (&param_291));
let _e2712 = param_291;
uv_2 = _e2712;
phi_6838_ = _e2694;
phi_6788_ = _e2696;
if (_e2711 > 0f) {
let _e2714 = uv_2;
at = _e2714.xy;
phi_6838_ = _e2711;
phi_6788_ = 4i;
}
let _e2717 = phi_6838_;
let _e2719 = phi_6788_;
let _e2720 = uv_2;
let _e2721 = _e2720.yz;
local_96 = _e2717;
phi_6799_ = _e2708;
if (dot(_e2721, _e2721) < 0.03f) {
let _e2725 = uv_2[2u];
let _e2727 = uv_2[1u];
o_2 = vec2<f32>(_e2725, -(_e2727));
phi_6799_ = 4i;
}
let _e2731 = phi_6799_;
phi_6824_ = _e2611;
phi_6797_ = select(0i, 1i, (_e2719 >= 0i));
loop {
let _e2735 = phi_6824_;
let _e2737 = phi_6797_;
local_98 = _e2735;
if (_e2737 > 0i) {
param_292 = _e2719;
let _e2740 = at[0u];
param_293 = _e2740;
let _e2742 = at[1u];
param_294 = _e2742;
param_295 = 0.3f;
let _e2743 = baWeb_f((&param_292), (&param_293), (&param_294), (&param_295));
let _e2744 = at[0u];
param_296 = normalize(vec3<f32>((0.3f * _e2744), 0.15f, -1f));
param_297 = 0.9f;
param_298 = 0.9f;
let _e2748 = baLightAt_f((&param_296), (&param_297), (&param_298));
local_97 = mix(_e2735, (_e2743 * _e2748), vec3(_e2717));
continue;
} else {
break;
}
continuing {
let _e3118 = local_97;
phi_6824_ = _e3118;
phi_6797_ = (_e2737 - 1i);
}
}
let _e3122 = local_98;
phi_6823_ = _e3122;
phi_6809_ = select(0i, 1i, (_e2731 >= 0i));
loop {
let _e2756 = phi_6823_;
let _e2758 = phi_6809_;
local_95 = _e2756;
if (_e2758 > 0i) {
let _e2762 = baN[_e2731][1u];
let _e2765 = baN[_e2731][0u];
let _e2768 = normalize(vec2<f32>(_e2762, -(_e2765)));
d = _e2768;
let _e2769 = o_2;
let _e2772 = d[1u];
let _e2775 = d[0u];
let _e2778 = vec2<f32>(dot(_e2769, _e2768), dot(_e2769, vec2<f32>(-(_e2772), _e2775)));
o_2 = _e2778;
let _e2780 = baH[_e2731];
let _e2781 = (_e2780 * 1.12f);
let _e2786 = ((abs(_e2778) - vec2<f32>((_e2780 * 0.80640006f), _e2781)) + vec2<f32>(0.018f, 0.018f));
a_6 = _e2786;
let _e2790 = a_6[0u];
let _e2792 = a_6[1u];
let _e2795 = (length(max(_e2786, vec2<f32>(0f, 0f))) + min(max(_e2790, _e2792), 0f));
let _e2797 = baPx;
let _e2799 = baPx;
let _e2805 = baPx;
let _e2807 = baPx;
let _e2809 = o_2[1u];
let _e2813 = o_2[0u];
let _e2820 = max((1f - smoothstep(-(_e2797), _e2799, (abs((_e2795 + -0.009f)) - 0.011f))), (1f - smoothstep(-(_e2805), _e2807, max((abs(_e2809) - 0.007f), (abs(_e2813) - (_e2780 * 0.73920006f))))));
let _e2830 = o_2[0u];
let _e2831 = o_2[1u];
local_99 = mix((_e2756 * (1f - ((0.35f * (1f - smoothstep(-0.01f, 0.02f, abs((_e2795 + -0.007999999f))))) * (1f - _e2820)))), mix(vec3<f32>(0.26f, 0.23f, 0.19f), vec3<f32>(1f, 0.95f, 0.85f), vec3((smoothstep(0.2f, 1f, (0.5f - (((_e2830 - _e2831) / _e2781) * 0.5f))) * 0.7f))), vec3(_e2820));
continue;
} else {
break;
}
continuing {
let _e3124 = local_99;
phi_6823_ = _e3124;
phi_6809_ = (_e2758 - 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e3096 = local_95;
phi_6785_ = _e3096;
phi_6784_ = (_e2613 - 1i);
let _e3100 = local_96;
phi_6847_ = _e3100;
}
}
let _e2845 = local_51;
return pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e2845, vec3<f32>(0f, 0f, 0f)) * -1.4f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_299: f32;
var phi_7544_: f32;
let _e478 = given.uStand[0u];
param_299 = _e478;
let _e479 = rot_f((&param_299));
let _e480 = (*p_6);
(*p_6) = (_e479 * _e480);
let _e484 = given.uBend[0u];
if (_e484 > 1.5f) {
let _e486 = (6.2831855f / _e484);
let _e487 = (*p_6);
let _e488 = length(_e487);
if (_e488 > 0.00001f) {
let _e491 = (*p_6)[1u];
let _e493 = (*p_6)[0u];
phi_7544_ = atan2(_e491, _e493);
} else {
phi_7544_ = 0f;
}
let _e496 = phi_7544_;
let _e503 = abs(((_e496 - (floor((_e496 / _e486)) * _e486)) - (3.1415927f / _e484)));
(*p_6) = (vec2<f32>(cos(_e503), sin(_e503)) * _e488);
}
let _e510 = given.uBend[1u];
let _e512 = (*p_6);
let _e513 = (*p_6);
let _e518 = (*p_6);
(*p_6) = (_e518 * max(0.2f, (1f + ((0.55f * _e510) * dot(_e512, _e513)))));
let _e522 = given.uBend[2u];
let _e525 = (*p_6)[1u];
let _e528 = given.uTime;
let _e532 = (*p_6)[1u];
let _e540 = (*p_6)[0u];
let _e545 = (*p_6)[0u];
let _e554 = (*p_6);
(*p_6) = (_e554 + (vec2<f32>((sin(((_e525 * 9f) + (_e528 * 0.53f))) + (0.6f * sin(((_e532 * 21f) - (_e528 * 0.71f))))), (sin(((_e540 * 8f) - (_e528 * 0.47f))) + (0.6f * sin(((_e545 * 19f) + (_e528 * 0.67f)))))) * (0.02f * _e522)));
let _e556 = (*p_6);
let _e559 = given.uStand[3u];
let _e563 = given.uStand;
return ((_e556 / vec2(_e559)) + _e563.yz);
}
fn main_1() {
var param_300: vec2<f32>;
var param_301: vec2<f32>;
var param_302: vec3<f32>;
var param_303: vec2<f32>;
var param_304: vec3<f32>;
var param_305: f32;
var param_306: vec3<f32>;
var param_307: vec2<f32>;
var phi_6639_: vec2<f32>;
var phi_6640_: vec3<f32>;
baCl = vec3<f32>(0.57f, 0.26f, 0.045f);
baRow = 0f;
baF = -0.9f;
let _e483 = gl_FragCoord_1[0u];
let _e486 = given.uRes[1u];
let _e488 = gl_FragCoord_1[1u];
let _e490 = gl_FragCoord_1;
let _e495 = vec4<f32>(_e483, (_e486 - _e488), _e490.z, _e490.w).xy;
let _e497 = given.uRes;
let _e501 = ((_e495 - (_e497 * 0.5f)) / vec2(_e486));
let _e503 = given.uSize;
let _e506 = (_e501 / vec2((0.5f + _e503)));
let _e508 = given.uWorld;
let _e509 = (_e508 > 0.5f);
phi_6639_ = _e506;
if _e509 {
param_300 = _e506;
let _e510 = worldStand_f((&param_300));
phi_6639_ = _e510;
}
let _e512 = phi_6639_;
param_301 = _e512;
let _e513 = render_f((&param_301));
let _e514 = max(_e513, vec3<f32>(0f, 0f, 0f));
phi_6640_ = _e514;
if _e509 {
param_302 = _e514;
param_303 = _e501;
let _e515 = worldColour_f((&param_302), (&param_303));
phi_6640_ = _e515;
}
let _e517 = phi_6640_;
param_304 = _e517;
let _e519 = given.uHue;
param_305 = _e519;
let _e520 = hueShift_f((&param_304), (&param_305));
param_306 = _e520;
let _e521 = grade_f((&param_306));
let _e523 = given.uTime;
param_307 = (_e495 + vec2((fract(_e523) * 91.7f)));
let _e528 = hash21_f((&param_307));
let _e533 = clamp((_e521 + vec3(((_e528 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e533.x, _e533.y, _e533.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
