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
var<private> cwE: f32;
var<private> cwHot: f32;
var<private> cwPlain: f32;
var<private> cwPx: f32;
var<private> cwNight: f32;
var<private> cwNoon: f32;
var<private> cwVp: vec2<f32>;
var<private> cwDye: vec3<f32>;
var<private> cwFall: f32;
var<private> cwZ: f32;
var<private> cwG: vec2<f32>;
var<private> cwBr: vec2<f32>;
var<private> cwRad: f32;
var<private> cwA: f32;
var<private> cwTop: f32;
var<private> cwNoz: f32;
var<private> cwScale: f32;
var<private> cwR: f32;
var<private> cwV: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e471 = (*p);
(*p) = fract((_e471 * vec2<f32>(105.354f, 406.228f)));
let _e474 = (*p);
let _e475 = (*p);
let _e478 = (*p);
(*p) = (_e478 + vec2(dot(_e474, (_e475 + vec2<f32>(47.04f, 47.04f)))));
let _e482 = (*p)[0u];
let _e484 = (*p)[1u];
return fract((_e482 * _e484));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e471 = (*c);
let _e479 = (*c)[2u];
let _e483 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e471.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e483)) * _e479);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e473 = (*c_1);
let _e478 = (*c_1);
let _e484 = (*c_1)[2u];
let _e486 = (*c_1)[1u];
let _e489 = mix(vec4<f32>(_e473.z, _e473.y, -1f, 0.6666667f), vec4<f32>(_e478.y, _e478.z, 0f, -0.33333334f), vec4(step(_e484, _e486)));
q = _e489;
let _e492 = (*c_1)[0u];
let _e497 = (*c_1)[0u];
let _e502 = q[0u];
let _e503 = (*c_1)[0u];
r = mix(vec4<f32>(_e489.x, _e489.y, _e489.w, _e492), vec4<f32>(_e497, _e489.y, _e489.z, _e489.x), vec4(step(_e502, _e503)));
let _e508 = r[0u];
let _e510 = r[3u];
let _e512 = r[1u];
let _e514 = (_e508 - min(_e510, _e512));
let _e516 = r[2u];
let _e517 = r[3u];
let _e518 = r[1u];
let _e525 = r[0u];
let _e528 = r[0u];
return vec3<f32>(abs((_e516 + ((_e517 - _e518) / ((6f * _e514) + 0.000001f)))), (_e514 / (_e525 + 0.000001f)), _e528);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5677_: bool;
let _e475 = given.uCalm;
let _e476 = (_e475 <= 0f);
phi_5677_ = _e476;
if _e476 {
let _e478 = given.uPull;
phi_5677_ = (_e478 <= 0f);
}
let _e481 = phi_5677_;
if _e481 {
let _e482 = (*c_2);
return _e482;
}
let _e483 = (*c_2);
param = _e483;
let _e484 = gradeToHsv_f((&param));
h = _e484;
let _e486 = given.uArcMid;
let _e488 = given.uArcWide;
let _e490 = h[0u];
let _e498 = h[1u];
let _e501 = h[2u];
param_1 = vec3<f32>(fract((_e486 + (_e488 * sin((6.2831855f * (_e490 - 0.32f)))))), (_e498 * 0.9f), _e501);
let _e503 = gradeToRgb_f((&param_1));
let _e504 = (*c_2);
let _e506 = given.uPull;
(*c_2) = mix(_e504, _e503, vec3(_e506));
let _e509 = (*c_2);
let _e511 = (*c_2);
(*c_2) = mix(_e511, vec3(dot(_e509, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e475));
let _e515 = min(_e475, 0.5f);
let _e516 = (*c_2);
return ((_e516 * (1f - (0.2f * _e515))) + vec3((0.024f * _e515)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e472 = (*turn);
let _e473 = (_e472 * 6.2831855f);
let _e474 = cos(_e473);
let _e475 = (*c_3);
let _e477 = (*c_3);
let _e482 = (*c_3);
return (((_e475 * _e474) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e477) * sin(_e473))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e482)) * (1f - _e474)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e471 = (*c_4);
return dot(_e471, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5953_: f32;
var phi_5954_: vec3<f32>;
var phi_5955_: f32;
let _e475 = (*c_5);
let _e479 = given.uTouch[0u];
(*c_5) = (min(_e475, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e479)));
let _e483 = (*c_5);
let _e486 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e483, vec3((1f + (select(1.1f, 0.7f, (_e486 < 0f)) * _e486)))), vec3<f32>(0f, 0f, 0f));
let _e494 = (*c_5);
param_2 = _e494;
let _e495 = worldLight_f((&param_2));
let _e498 = given.uTouch[3u];
phi_5953_ = _e495;
if (_e498 > 0f) {
let _e500 = (*c_5);
(*c_5) = max((_e500 + vec3((_e498 * (1f - (2f * min(_e495, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e508 = (*c_5);
param_3 = _e508;
let _e509 = worldLight_f((&param_3));
phi_5953_ = _e509;
}
let _e511 = phi_5953_;
let _e513 = given.uToned;
if (_e513 > 0f) {
let _e515 = clamp(_e511, 0f, 1f);
if (_e515 < 0.5f) {
let _e519 = given.uTones[0i];
let _e522 = given.uTones[1i];
phi_5954_ = mix(_e519, _e522, vec3(smoothstep(0f, 0.5f, _e515)));
} else {
let _e528 = given.uTones[1i];
let _e531 = given.uTones[2i];
phi_5954_ = mix(_e528, _e531, vec3(smoothstep(0.5f, 1f, _e515)));
}
let _e536 = phi_5954_;
let _e537 = (*c_5);
(*c_5) = mix(_e537, _e536, vec3(_e513));
}
let _e540 = (*c_5);
param_4 = _e540;
let _e541 = worldLight_f((&param_4));
let _e543 = (*c_5);
let _e546 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e541), _e543, vec3((1f + (select(1.2f, 1f, (_e546 < 0f)) * _e546)))), vec3<f32>(0f, 0f, 0f));
let _e556 = given.uMist[3u];
if (_e556 > 0f) {
let _e559 = (*p_1)[1u];
let _e561 = clamp((0.5f + _e559), 0f, 1f);
let _e563 = given.uMistFrom;
if (_e563 < 0f) {
phi_5955_ = mix(1f, (1f - _e561), -(_e563));
} else {
phi_5955_ = mix(1f, _e561, _e563);
}
let _e570 = phi_5955_;
let _e571 = (*c_5);
let _e573 = given.uMist;
(*c_5) = mix(_e571, _e573.xyz, vec3(clamp((_e556 * mix(1f, (1.4f * _e570), abs(_e563))), 0f, 1f)));
}
let _e582 = (*c_5);
let _e584 = given.uEdge;
let _e585 = (*p_1);
return (_e582 * (1f - (_e584 * smoothstep(0.3f, 1.05f, length((_e585 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e471 = (*light);
(*light) = max(_e471, vec3<f32>(0f, 0f, 0f));
let _e473 = (*light);
let _e474 = (*light);
let _e478 = (*light);
(*light) = ((_e473 * (vec3<f32>(1f, 1f, 1f) + (_e474 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e478));
let _e481 = (*light);
return pow(_e481, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e476 = (*p_2);
let _e477 = floor(_e476);
let _e478 = (*p_2);
let _e479 = fract(_e478);
f = ((_e479 * _e479) * (vec2<f32>(3f, 3f) - (_e479 * 2f)));
param_5 = _e477;
let _e484 = hash21_f((&param_5));
param_6 = (_e477 + vec2<f32>(1f, 0f));
let _e486 = hash21_f((&param_6));
let _e488 = f[0u];
param_7 = (_e477 + vec2<f32>(0f, 1f));
let _e491 = hash21_f((&param_7));
param_8 = (_e477 + vec2<f32>(1f, 1f));
let _e493 = hash21_f((&param_8));
let _e494 = f[0u];
let _e497 = f[1u];
return mix(mix(_e484, _e486, _e488), mix(_e491, _e493, _e494), _e497);
}
fn cwPane_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e471 = (*p_3);
return (((_e471 - vec2<f32>(0.02f, 0.03f)) * vec2<f32>(2.5f, 2.2727273f)) + vec2<f32>(0.5f, 0.5f));
}
fn cwBell_f(x: ptr<function, f32>) -> f32 {
let _e471 = (*x);
let _e473 = (*x);
return exp((-(_e471) * _e473));
}
fn cwS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e473 = (*x_1);
let _e474 = (*a);
let _e476 = (*b);
let _e477 = (*a);
(*x_1) = clamp(((_e473 - _e474) / (_e476 - _e477)), 0f, 1f);
let _e481 = (*x_1);
let _e482 = (*x_1);
let _e484 = (*x_1);
return ((_e481 * _e482) * (3f - (2f * _e484)));
}
fn cwCar_f(p_4: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var g: vec2<f32>;
var param_13: vec2<f32>;
var dd: vec2<f32>;
var w: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var n2_: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var phi_5949_: f32;
var phi_5950_: vec3<f32>;
let _e510 = (*p_4)[0u];
let _e511 = cwA;
let _e513 = ((_e510 / _e511) + 0.15f);
let _e515 = (*p_4)[1u];
let _e522 = given.uOwn[6i];
let _e523 = abs(_e522);
let _e526 = (*p_4)[0u];
let _e527 = cwA;
let _e531 = (*p_4)[1u];
let _e534 = cwA;
let _e540 = max(-((((_e515 + 0.425f) + ((0.05f * _e513) * _e513)) + (0.4f * _e523))), ((((_e526 - (_e527 * 0.86f)) * 0.93f) + (((_e531 - 0.1f) * 0.36f) * _e534)) - (0.9f * _e523)));
param_9 = -0.006f;
param_10 = 0.006f;
param_11 = _e540;
let _e541 = cwS_f((&param_9), (&param_10), (&param_11));
let _e542 = (*p_4)[0u];
let _e544 = cwVp[0u];
param_12 = ((_e542 - _e544) * 4.5454545f);
let _e547 = cwBell_f((&param_12));
let _e550 = max(_e540, 0f);
let _e561 = (*col);
(*col) = (_e561 * (1f - (0.5f * exp((min(_e540, 0f) * 26f)))));
let _e563 = (*col);
(*col) = mix(_e563, (vec3<f32>(0.007f, 0.007f, 0.011f) + (mix(vec3<f32>(0.012f, 0.03f, 0.06f), vec3<f32>(0.06f, 0.05f, 0.05f), vec3(_e547)) * exp((_e550 * -34f)))), vec3(_e541));
let _e568 = given.uKind[0i];
let _e571 = cwNoon;
let _e575 = cwNoon;
let _e578 = cwNight;
let _e581 = ((mix(mix((_e568 * _e568), vec3<f32>(0.5f, 0.5f, 0.5f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3<f32>(0.8f, 0.8f, 0.8f), vec3((0.5f * _e571))) * mix(0.16f, 0.55f, _e575)) * (1f - (0.7f * _e578)));
if (_e522 < 0f) {
let _e583 = (*p_4);
param_13 = _e583;
let _e584 = cwPane_f((&param_13));
g = _e584;
dd = ((vec2<f32>(0.5f, 0.5f) - abs((fract(_e584) - vec2<f32>(0.5f, 0.5f)))) * vec2<f32>(0.4f, 0.44f));
let _e590 = -(_e522);
w = (vec2<f32>(0.016f, 0.018f) * _e590);
let _e593 = dd[0u];
let _e595 = w[0u];
let _e598 = dd[1u];
let _e600 = w[1u];
let _e602 = min((_e593 - _e595), (_e598 - _e600));
let _e603 = cwPx;
let _e605 = cwPx;
param_14 = (1.5f * _e603);
param_15 = (-1.5f * _e605);
param_16 = _e602;
let _e607 = cwS_f((&param_14), (&param_15), (&param_16));
let _e608 = dd[0u];
let _e609 = w[0u];
let _e611 = dd[1u];
let _e612 = w[1u];
if ((_e608 - _e609) < (_e611 - _e612)) {
let _e616 = g[0u];
phi_5949_ = sign((fract(_e616) - 0.5f));
} else {
let _e621 = g[1u];
phi_5949_ = sign((0.5f - fract(_e621)));
}
let _e626 = phi_5949_;
let _e627 = max(_e602, 0f);
let _e634 = (*col);
(*col) = (_e634 * (1f - ((0.55f * exp((_e627 * -60f))) * _e590)));
let _e636 = (*col);
param_17 = -0.004f;
param_18 = -0.01f;
param_19 = _e602;
let _e638 = cwS_f((&param_17), (&param_18), (&param_19));
param_20 = -0.017f;
param_21 = -0.011f;
param_22 = _e602;
let _e640 = cwS_f((&param_20), (&param_21), (&param_22));
let _e643 = (*p_4);
param_23 = (_e643 * vec2<f32>(90f, 90f));
let _e645 = noise_f((&param_23));
param_24 = -0.003f;
param_25 = 0f;
param_26 = _e602;
let _e649 = cwS_f((&param_24), (&param_25), (&param_26));
(*col) = mix(_e636, ((_e581 * ((0.7f + (((0.5f * _e626) * _e638) * _e640)) + (0.25f * _e645))) + vec3((0.05f * _e649))), vec3(_e607));
}
if (_e522 > 0f) {
let _e658 = (0.43f + (1.1f * (1f - _e522)));
let _e659 = (*p_4);
let _e660 = length(_e659);
let _e661 = (*p_4)[1u];
let _e662 = (*p_4)[0u];
let _e664 = atan2(_e661, (_e662 + 0.00001f));
let _e665 = (_e660 - _e658);
let _e666 = (_e665 * 10.526316f);
let _e667 = (*p_4);
let _e670 = (_e667 / vec2(max(_e660, 0.001f)));
n2_ = _e670;
let _e673 = clamp(((_e665 * 21.052631f) - 1f), -1f, 1f);
let _e674 = (_e670 * _e673);
let _e686 = max((_e658 - _e660), 0f);
let _e692 = (*col);
(*col) = (_e692 * (1f - (0.6f * exp((_e686 * -30f)))));
let _e694 = max(dot(normalize(vec3<f32>(_e674.x, _e674.y, (sqrt(max((1f - (_e673 * _e673)), 0f)) + 0.2f))), vec3<f32>(-0.37686732f, 0.75373465f, 0.5383819f)), 0f);
let _e706 = (fract((_e664 * 1.9098592f)) - 0.5f);
let _e712 = length(vec2<f32>(((_e706 * 0.5235988f) * _e660), (_e665 - 0.0475f)));
param_27 = 0.016f;
param_28 = 0.012f;
param_29 = _e712;
let _e713 = cwS_f((&param_27), (&param_28), (&param_29));
param_30 = 0.008f;
param_31 = 0.012f;
param_32 = _e712;
let _e715 = cwS_f((&param_30), (&param_31), (&param_32));
param_33 = 0.012f;
param_34 = 0.004f;
param_35 = _e712;
let _e718 = cwS_f((&param_33), (&param_34), (&param_35));
let _e721 = (((_e581 * (0.25f + (1.1f * _e694))) + ((vec3<f32>(0.3f, 0.3f, 0.3f) + _e581) * (0.9f * pow(_e694, 14f)))) * ((1f - ((0.5f * _e713) * _e715)) + (0.25f * _e718)));
let _e722 = (*p_4)[1u];
let _e727 = max((_e666 - 1f), 0f);
let _e733 = n2_[1u];
let _e739 = (*col);
if (_e666 > 1f) {
let _e741 = cwPx;
param_36 = 1f;
param_37 = (1f + (_e741 * 21.052631f));
param_38 = _e666;
let _e745 = cwS_f((&param_36), (&param_37), (&param_38));
phi_5950_ = mix(_e721, ((_e581 * (0.55f + (0.25f * _e722))) * (1f - ((0.5f * exp((_e727 * -1.2f))) * (1f - (0.5f * _e733))))), vec3(_e745));
} else {
phi_5950_ = _e721;
}
let _e749 = phi_5950_;
let _e750 = cwPx;
let _e752 = cwPx;
param_39 = (-1.5f * _e750);
param_40 = (1.5f * _e752);
param_41 = _e665;
let _e754 = cwS_f((&param_39), (&param_40), (&param_41));
(*col) = mix(_e739, _e749, vec3(_e754));
}
let _e757 = (*col);
return _e757;
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e471 = (*x_2);
let _e473 = (clamp(_e471, 0f, 1f) * 15f);
let _e475 = i32(floor(_e473));
let _e478 = given.uBands[_e475];
let _e483 = given.uBands[min((_e475 + 1i), 15i)];
return mix(_e478, _e483, fract(_e473));
}
fn cwRich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e472 = (*c_6);
let _e473 = (*c_6);
(*c_6) = (_e473 * _e472);
let _e475 = (*c_6);
let _e478 = (*c_6);
let _e479 = (*k);
(*c_6) = max(mix(vec3(dot(_e475, vec3<f32>(0.3f, 0.59f, 0.11f))), _e478, vec3(_e479)), vec3<f32>(0f, 0f, 0f));
let _e483 = (*c_6);
let _e485 = (*c_6)[0u];
let _e487 = (*c_6)[1u];
let _e489 = (*c_6)[2u];
return (_e483 / vec3(max(max(_e485, max(_e487, _e489)), 0.05f)));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_42: vec2<f32>;
var param_43: vec2<f32>;
let _e473 = (*p_5);
param_42 = _e473;
let _e474 = hash21_f((&param_42));
let _e475 = (*p_5);
param_43 = ((_e475 + vec2(_e474)) + vec2<f32>(17.3f, 17.3f));
let _e479 = hash21_f((&param_43));
return vec2<f32>(_e474, _e479);
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e471 = (*k_1);
(*k_1) = clamp(_e471, 0f, 4f);
let _e473 = (*k_1);
let _e475 = i32(floor(_e473));
let _e478 = given.uKind[_e475];
let _e483 = given.uKind[min((_e475 + 1i), 4i)];
let _e484 = (*k_1);
return mix(_e478, _e483, vec3(fract(_e484)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_355_: bool;
var phi_362_: bool;
var phi_369_: bool;
let _e472 = (*uv)[0u];
let _e473 = (_e472 < 0f);
phi_355_ = _e473;
if !(_e473) {
let _e475 = (*uv)[0u];
phi_355_ = (_e475 > 1f);
}
let _e478 = phi_355_;
phi_362_ = _e478;
if !(_e478) {
let _e481 = (*uv)[1u];
phi_362_ = (_e481 < 0f);
}
let _e484 = phi_362_;
phi_369_ = _e484;
if !(_e484) {
let _e487 = (*uv)[1u];
phi_369_ = (_e487 > 1f);
}
let _e490 = phi_369_;
if _e490 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e491 = (*uv);
let _e492 = textureSample(uMapT, uMapS, _e491);
return _e492;
}
fn cwBeyond_f(p_6: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var pc: vec4<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var q_1: vec2<f32>;
var id: vec2<f32>;
var h_1: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var q_2: vec2<f32>;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var phi_5857_: vec3<f32>;
var phi_5854_: i32;
var phi_5858_: f32;
var phi_5856_: vec3<f32>;
var phi_5855_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e534 = (*p_6)[0u];
let _e539 = (*p_6)[1u];
param_44 = vec2<f32>(clamp(((_e534 * 0.56179774f) + 0.5f), 0f, 1f), clamp((0.5f - _e539), 0f, 1f));
let _e543 = piece_f((&param_44));
pc = _e543;
let _e546 = given.uOwn[7i];
if (_e546 < 0f) {
let _e548 = (*p_6)[1u];
let _e550 = abs((_e548 + 0.04f));
let _e553 = exp((_e550 * -5f));
let _e557 = (*p_6)[0u];
param_45 = (2f + (1.7f * sin(((_e557 * 3f) + 1f))));
let _e563 = kindColour_f((&param_45));
let _e568 = given.uLevel;
let _e571 = (*soft);
let _e576 = _e543.xyz;
let _e580 = (((vec3<f32>(0.006f, 0.009f, 0.018f) * (1f + (2f * _e553))) + (((((_e563 * 0.1f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * _e553) * (0.6f + _e568)) * (1f + (2f * _e571)))) + (((_e576 * _e576) * 0.5f) * _e553));
let _e581 = (*soft);
phi_5856_ = _e580;
if (_e581 < 0.12f) {
phi_5857_ = _e580;
phi_5854_ = 0i;
loop {
let _e584 = phi_5857_;
let _e586 = phi_5854_;
local_1 = _e584;
if (_e586 < 3i) {
let _e588 = f32(_e586);
let _e589 = (0.06f * _e588);
let _e590 = (0.105f + _e589);
let _e591 = (*p_6)[1u];
let _e592 = (0.03f * _e588);
let _e594 = step(_e591, (-0.12f - _e592));
let _e595 = (*p_6);
q_1 = _e595;
if (_e594 > 0.5f) {
let _e598 = (*p_6)[1u];
phi_5858_ = ((((-0.24f - _e589) - _e598) * 0.55f) - 0.02f);
} else {
let _e602 = (*p_6)[1u];
phi_5858_ = _e602;
}
let _e604 = phi_5858_;
q_1[1u] = _e604;
let _e607 = (*p_6)[1u];
let _e612 = q_1[0u];
q_1[0u] = (_e612 + ((0.004f * _e594) * sin((_e607 * 160f))));
let _e614 = q_1[0u];
let _e616 = given.uTravel;
let _e621 = q_1[1u];
let _e626 = (7.7f * _e588);
let _e628 = ((vec2<f32>((_e614 + ((_e616 * 0.0012f) * (1f + _e588))), (_e621 - 0.03f)) / vec2(_e590)) + vec2(_e626));
let _e629 = floor(_e628);
id = _e629;
param_46 = (((_e629 - (floor((_e629 / vec2<f32>(711f, 711f))) * vec2<f32>(711f, 711f))) + vec2<f32>(31f, 31f)) + vec2(_e588));
let _e637 = hash22_f((&param_46));
h_1 = _e637;
let _e644 = id[1u];
let _e647 = (((_e644 + 0.5f) - _e626) * _e590);
let _e649 = (*soft);
let _e654 = h_1[0u];
let _e657 = min(((0.1f + ((0.8f * _e649) / _e590)) + (0.1f * _e654)), 0.31f);
let _e661 = length(((((_e628 - _e629) - vec2<f32>(0.5f, 0.5f)) - ((_e637 - vec2<f32>(0.5f, 0.5f)) * 0.3f)) * mix(vec2<f32>(1f, 1f), vec2<f32>(1.25f, 0.85f), vec2(_e594))));
let _e663 = h_1[1u];
let _e667 = abs((_e647 + 0.01f));
param_47 = 0.72f;
param_48 = 0.9f;
param_49 = ((fract((_e663 * 7.3f)) + (0.62f * exp((_e667 * -5f)))) - (0.12f * _e588));
let _e675 = cwS_f((&param_47), (&param_48), (&param_49));
let _e676 = h_1[1u];
param_50 = floor((_e676 * 4.99f));
let _e679 = kindColour_f((&param_50));
param_51 = _e679;
param_52 = 1.25f;
let _e680 = cwRich_f((&param_51), (&param_52));
let _e681 = h_1[0u];
let _e686 = (*p_6)[1u];
param_53 = 0f;
param_54 = 0.05f;
param_55 = abs(((_e686 + 0.12f) + _e592));
let _e690 = cwS_f((&param_53), (&param_54), (&param_55));
let _e698 = cwE;
let _e700 = h_1[0u];
param_56 = _e700;
let _e701 = band_f((&param_56));
let _e706 = cwPx;
let _e709 = (_e657 - 0.02f);
param_57 = ((_e657 + 0.04f) + (_e706 / _e590));
param_58 = (_e709 - (_e709 * _e594));
param_59 = _e661;
let _e712 = cwS_f((&param_57), (&param_58), (&param_59));
param_60 = (0.4f * _e657);
param_61 = _e657;
param_62 = _e661;
let _e715 = cwS_f((&param_60), (&param_61), (&param_62));
local = (_e584 + (((((((mix(_e680, vec3<f32>(1f, 0.78f, 0.45f), vec3((0.45f * step(0.5f, _e681)))) * (_e675 * _e690)) * (1f - (0.72f * _e594))) * ((0.25f + (0.5f * _e568)) + ((1.5f * _e698) * _e701))) * _e712) * (0.55f + (0.45f * _e715))) * 0.05f) / vec3((((_e657 * _e657) * 0.6f) + 0.03f))));
continue;
} else {
break;
}
continuing {
let _e919 = local;
phi_5857_ = _e919;
phi_5854_ = (_e586 + 1i);
}
}
let _e924 = local_1;
phi_5856_ = _e924;
}
let _e728 = phi_5856_;
phi_5855_ = _e728;
} else {
let _e729 = (*soft);
let _e730 = (_e729 * 0.6f);
let _e731 = (0.003f + _e730);
let _e732 = (*p_6)[1u];
let _e733 = (_e732 + 0.03f);
let _e736 = given.uKind[1i];
param_63 = _e736;
param_64 = 0.8f;
let _e737 = cwRich_f((&param_63), (&param_64));
let _e738 = mix(_e737, vec3<f32>(1f, 0.93f, 0.82f), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e741 = given.uKind[0i];
let _e743 = mix((_e741 * _e741), vec3<f32>(0.5f, 0.66f, 0.8f), vec3<f32>(0.4f, 0.4f, 0.4f));
param_65 = -0.02f;
param_66 = 0.5f;
let _e746 = (*p_6)[1u];
param_67 = _e746;
let _e747 = cwS_f((&param_65), (&param_66), (&param_67));
let _e750 = cwNight;
let _e753 = (*p_6);
let _e754 = (_e753 - vec2<f32>(0.08f, 0.075f));
q_2 = _e754;
let _e755 = length(_e754);
let _e757 = q_2[0u];
let _e759 = q_2[0u];
let _e770 = given.uKind[3i];
param_68 = _e770;
param_69 = 1f;
let _e771 = cwRich_f((&param_68), (&param_69));
let _e772 = mix(vec3<f32>(1f, 0.86f, 0.6f), _e771, vec3<f32>(0.4f, 0.4f, 0.4f));
param_70 = (_e730 + 0.063f);
param_71 = (0.057f - _e730);
param_72 = _e755;
let _e775 = cwS_f((&param_70), (&param_71), (&param_72));
let _e782 = given.uLevel;
let _e790 = cwNight;
let _e793 = (*p_6)[0u];
let _e796 = given.uTravel;
let _e799 = (*p_6)[1u];
param_73 = vec2<f32>(((_e793 * 2.4f) + (_e796 * 0.004f)), (_e799 * 12f));
let _e802 = noise_f((&param_73));
param_74 = 0.35f;
param_75 = 0.75f;
param_76 = _e802;
let _e803 = cwS_f((&param_74), (&param_75), (&param_76));
param_77 = 0.02f;
param_78 = 0.2f;
let _e805 = (*p_6)[1u];
param_79 = _e805;
let _e806 = cwS_f((&param_77), (&param_78), (&param_79));
let _e810 = (*p_6)[0u];
let _e812 = min(_e733, 0f);
let _e813 = (0.05f - _e812);
let _e820 = given.uTime;
let _e821 = (_e820 * 0.25f);
param_80 = vec2<f32>(((((_e810 * 5f) / _e813) * 0.12f) + 40f), ((3f / (0.03f - _e812)) + (_e821 - (floor((_e821 / 64f)) * 64f))));
let _e828 = noise_f((&param_80));
let _e829 = (*soft);
let _e833 = mix(0.5f, _e828, exp(((-4.5f * _e829) / _e813)));
let _e843 = cwNight;
param_81 = 0.45f;
param_82 = 0.75f;
param_83 = (_e833 + (0.25f * exp((_e733 * 10f))));
let _e851 = cwS_f((&param_81), (&param_82), (&param_83));
let _e857 = (-0.003f - _e730);
param_84 = _e731;
param_85 = _e857;
param_86 = _e733;
let _e858 = cwS_f((&param_84), (&param_85), (&param_86));
let _e861 = (*p_6)[0u];
param_87 = vec2<f32>(((_e861 * 6f) + 3f), 1f);
let _e865 = noise_f((&param_87));
param_88 = -0.55f;
param_89 = -0.1f;
let _e868 = (*p_6)[0u];
param_90 = _e868;
let _e869 = cwS_f((&param_88), (&param_89), (&param_90));
param_91 = _e731;
param_92 = _e857;
param_93 = (_e733 - (((0.035f + (0.05f * _e865)) - (0.16f * _e869)) - 0.02f));
let _e877 = cwS_f((&param_91), (&param_92), (&param_93));
param_94 = _e857;
param_95 = _e731;
param_96 = (_e732 + 0.033999998f);
let _e879 = cwS_f((&param_94), (&param_95), (&param_96));
param_97 = -0.1f;
param_98 = -0.3f;
let _e881 = (*p_6)[0u];
param_99 = _e881;
let _e882 = cwS_f((&param_97), (&param_98), (&param_99));
let _e885 = mix(mix(mix(((mix((_e738 * 1.5f), (_e743 * 1f), vec3(_e747)) * mix(1f, 0.5f, _e750)) + (_e772 * ((2.6f * _e775) + ((0.9f * exp((_e755 * -7f))) * (0.7f + (0.6f * _e782)))))), ((_e738 * 0.6f) * mix(1f, 0.6f, _e790)), vec3(((0.7f * _e803) * _e806))), (((mix((_e743 * 0.34f), (_e738 * 0.62f), vec3(exp((_e733 * 7f)))) * (0.75f + (0.5f * _e833))) * mix(1f, 0.6f, _e843)) + (((_e772 * exp((((-(_e757) * _e759) * 60f) / (1f + (5f * max((-0.03f - _e732), 0f)))))) * _e851) * (0.9f + (0.8f * _e782)))), vec3(_e858)), ((_e743 * 0.22f) + (_e738 * 0.05f)), vec3(((_e877 * _e879) * _e882)));
let _e889 = pc[3u];
let _e895 = pc[3u];
let _e898 = cwE;
let _e902 = mix(_e885, (_e885 * (vec3<f32>(0.3f, 0.3f, 0.3f) + ((_e543.xyz * 1.1f) / vec3(max(_e889, 0.02f))))), vec3(((clamp(_e895, 0f, 1f) * 0.55f) * clamp(_e898, 0f, 1f))));
let _e906 = cwNoon;
let _e911 = given.uMic;
phi_5855_ = (mix(_e902, (vec3(dot(_e902, vec3<f32>(0.35f, 0.35f, 0.35f))) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((0.6f * _e906))) * (1f + (0.5f * _e911)));
}
let _e916 = phi_5855_;
return _e916;
}
fn cwLamp_f(left: ptr<function, f32>) -> vec3<f32> {
var param_100: vec3<f32>;
var param_101: f32;
var param_102: vec3<f32>;
var param_103: f32;
let _e477 = given.uKind[1i];
param_100 = _e477;
param_101 = 1.3f;
let _e478 = cwRich_f((&param_100), (&param_101));
let _e481 = given.uPad;
let _e483 = cwE;
let _e489 = given.uKind[0i];
param_102 = _e489;
param_103 = 1.3f;
let _e490 = cwRich_f((&param_102), (&param_103));
let _e493 = given.uDrone;
let _e495 = cwE;
let _e499 = (*left);
let _e501 = mix((mix(vec3<f32>(0.02f, 0.55f, 0.85f), _e490, vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.35f + ((1.5f * _e493) * _e495))), (mix(vec3<f32>(0.95f, 0.12f, 0.5f), _e478, vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.35f + ((1.5f * _e481) * _e483))), vec3(_e499));
let _e505 = cwHot;
let _e507 = mix(_e501, ((_e501.yzx * 0.6f) + vec3<f32>(0.4f, 0.15f, 0f)), vec3(_e505));
let _e510 = cwPlain;
return mix(_e507, (vec3<f32>(0.8f, 0.86f, 0.9f) * dot(_e507, vec3<f32>(0.6f, 0.6f, 0.6f))), vec3((0.8f * _e510)));
}
fn cwDay_f(q_3: ptr<function, vec2<f32>>, soft_1: ptr<function, f32>) -> vec3<f32> {
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var pc_1: vec4<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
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
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var phi_5887_: vec3<f32>;
let _e528 = (*soft_1);
let _e529 = (0.003f + _e528);
let _e530 = cwTop;
let _e532 = (*q_3)[0u];
let _e535 = (*q_3)[0u];
let _e536 = cwA;
let _e540 = cwA;
let _e543 = (abs((_e535 + (0.06f * _e536))) - (0.5f * min(_e540, 0.95f)));
let _e545 = (*q_3)[1u];
let _e546 = (_e545 - (_e530 + (0.1f * _e532)));
param_104 = 0.02f;
param_105 = 0.4f;
let _e547 = (*q_3)[1u];
param_106 = _e547;
let _e548 = cwS_f((&param_104), (&param_105), (&param_106));
param_107 = 0f;
param_108 = 0.3f;
let _e551 = (*q_3)[1u];
param_109 = _e551;
let _e552 = cwS_f((&param_107), (&param_108), (&param_109));
let _e556 = cwNight;
param_110 = 0f;
param_111 = 0.35f;
let _e559 = (*q_3)[1u];
param_112 = _e559;
let _e560 = cwS_f((&param_110), (&param_111), (&param_112));
let _e563 = cwHot;
let _e565 = cwNight;
let _e571 = cwNight;
param_113 = (-0.093f - _e528);
param_114 = (_e528 + -0.067f);
let _e577 = (*q_3)[1u];
param_115 = _e577;
let _e578 = cwS_f((&param_113), (&param_114), (&param_115));
let _e581 = (*q_3)[0u];
let _e587 = (*q_3)[0u];
let _e592 = cwHot;
let _e595 = cwNight;
let _e598 = (-0.003f - _e528);
let _e599 = (*q_3)[1u];
param_116 = _e529;
param_117 = _e598;
param_118 = (_e599 - ((-0.015f + (0.035f * sin(((_e581 * 7f) + 1f)))) + (0.018f * sin((_e587 * 19f)))));
let _e601 = cwS_f((&param_116), (&param_117), (&param_118));
let _e602 = (*q_3)[1u];
param_119 = _e598;
param_120 = _e529;
param_121 = (_e602 + 0.08f);
let _e604 = cwS_f((&param_119), (&param_120), (&param_121));
let _e607 = cwPlain;
let _e612 = cwNight;
let _e616 = cwPlain;
let _e619 = mix(mix(mix((vec3<f32>(0.66f, 0.67f, 0.66f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.36f, 0.42f), vec3(_e571))), mix(mix(mix(vec3<f32>(1f, 1f, 0.98f), vec3<f32>(0.5f, 0.72f, 0.98f), vec3(_e548)), (mix(vec3<f32>(1f, 0.46f, 0.16f), vec3<f32>(0.12f, 0.16f, 0.42f), vec3(_e552)) * 0.75f), vec3(_e556)), mix(vec3<f32>(1f, 0.86f, 0.55f), vec3<f32>(1f, 0.5f, 0.36f), vec3(_e560)), vec3(((0.8f * _e563) * (1f - (0.6f * _e565))))), vec3(_e578)), (mix(vec3<f32>(0.1f, 0.26f, 0.12f), vec3<f32>(0.62f, 0.22f, 0.04f), vec3(_e592)) * mix(1f, 0.35f, _e595)), vec3((((_e601 * _e604) * 0.9f) * (1f - _e607)))), (vec3<f32>(0.9f, 0.93f, 0.95f) * (1f - (0.5f * _e612))), vec3((0.85f * _e616)));
let _e620 = (*q_3)[0u];
let _e624 = (*q_3)[1u];
param_122 = vec2<f32>(clamp(((_e620 * 0.8333333f) + 0.5f), 0f, 1f), clamp((0.45f - (1.3f * _e624)), 0f, 1f));
let _e629 = piece_f((&param_122));
pc_1 = _e629;
let _e632 = pc_1[3u];
let _e635 = (_e629.xyz / vec3(max(_e632, 0.02f)));
let _e640 = pc_1[3u];
let _e644 = cwE;
let _e649 = cwNoon;
let _e653 = given.uLevel;
let _e657 = (mix(_e619, (_e619 * (vec3<f32>(0.25f, 0.25f, 0.25f) + ((_e635 * 0.9f) * _e635))), vec3(((clamp((_e640 * 1.1f), 0f, 1f) * 0.75f) * clamp(_e644, 0f, 1f)))) * ((1.8f + (0.5f * _e649)) * (0.92f + (0.12f * _e653))));
let _e658 = cwNoon;
let _e661 = (*q_3)[1u];
let _e664 = (*q_3)[1u];
let _e668 = (*soft_1);
param_123 = _e529;
param_124 = _e598;
param_125 = _e543;
let _e675 = cwS_f((&param_123), (&param_124), (&param_125));
param_126 = _e598;
param_127 = _e529;
param_128 = _e546;
let _e677 = cwS_f((&param_126), (&param_127), (&param_128));
let _e681 = given.uCue;
param_129 = (_e528 + 0.025f);
param_130 = (0.019f - _e528);
param_131 = abs((_e546 - 0.02f));
let _e689 = cwS_f((&param_129), (&param_130), (&param_131));
param_132 = _e529;
param_133 = _e598;
param_134 = _e543;
let _e691 = cwS_f((&param_132), (&param_133), (&param_134));
let _e696 = (*soft_1);
let _e699 = ((_e543 - 0.1f) / (0.018f + (_e696 * 0.7f)));
let _e702 = (*q_3)[1u];
param_135 = (_e528 + 0.42299998f);
param_136 = (0.35700002f - _e528);
param_137 = abs((_e702 - 0.05f));
let _e705 = cwS_f((&param_135), (&param_136), (&param_137));
let _e706 = (*q_3)[0u];
param_138 = step(_e706, 0f);
let _e708 = cwLamp_f((&param_138));
let _e716 = (*soft_1);
let _e721 = given.uSpace;
let _e726 = abs(_e699);
param_139 = -0.12f;
param_140 = 0f;
param_141 = _e543;
let _e733 = cwS_f((&param_139), (&param_140), (&param_141));
param_142 = -0.2f;
param_143 = -0.27f;
let _e737 = (*q_3)[1u];
param_144 = _e737;
let _e738 = cwS_f((&param_142), (&param_143), (&param_144));
let _e740 = max(_e543, 0f);
let _e743 = (*q_3)[1u];
param_145 = _e529;
param_146 = _e598;
param_147 = _e543;
let _e750 = cwS_f((&param_145), (&param_146), (&param_147));
param_148 = _e529;
param_149 = _e598;
param_150 = _e546;
let _e751 = cwS_f((&param_148), (&param_149), (&param_150));
let _e753 = (*q_3)[1u];
param_151 = _e598;
param_152 = _e529;
param_153 = (_e753 + 0.23f);
let _e755 = cwS_f((&param_151), (&param_152), (&param_153));
let _e761 = max(max(_e543, _e546), 0f);
let _e766 = (mix((((((mix(vec3<f32>(0.02f, 0.03f, 0.045f), vec3<f32>(0.22f, 0.25f, 0.27f), vec3(_e658)) * (1f + _e661)) + (((vec3<f32>(0.05f, 0.055f, 0.06f) * (0.6f + ((0.4f * sin((_e664 * 120f))) * exp((_e668 * -60f))))) * _e675) * _e677)) + ((((vec3<f32>(0.85f, 0.5f, 0.05f) * (1f + (5f * _e681))) * _e689) * _e691) * 0.55f)) + (((_e708 * _e705) * (((exp((-(_e699) * _e699)) * (0.35f + (0.5f * _e681))) / (0.35f + (4f * _e716))) + (((0.06f + (0.08f * _e721)) + (0.25f * _e681)) * exp((_e726 * -0.35f))))) * _e733)) + (((_e657 * 0.35f) * _e738) * exp(((_e740 * -9f) + ((_e743 + 0.2f) * 4f))))), _e657, vec3(((_e750 * _e751) * _e755))) + ((_e657 * 0.05f) * exp((_e761 * -7f))));
let _e769 = given.uOwn[7i];
phi_5887_ = _e766;
if (_e769 != 0f) {
let _e771 = (*q_3);
param_154 = _e771;
let _e772 = (*soft_1);
param_155 = _e772;
let _e773 = cwBeyond_f((&param_154), (&param_155));
param_156 = 0f;
param_157 = 0.8f;
param_158 = abs(_e769);
let _e775 = cwS_f((&param_156), (&param_157), (&param_158));
phi_5887_ = mix(_e766, _e773, vec3(_e775));
}
let _e779 = phi_5887_;
return _e779;
}
fn cwDrop_f(u: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed: ptr<function, f32>, some: ptr<function, f32>, long: ptr<function, f32>, noz: ptr<function, f32>) -> f32 {
var h_2: vec2<f32>;
var param_159: vec2<f32>;
var c_7: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var v: vec2<f32>;
let _e486 = (*u);
let _e487 = (*cell);
let _e489 = (_e486 / vec2(_e487));
let _e490 = floor(_e489);
let _e495 = (*seed);
param_159 = ((_e490 - (floor((_e490 / vec2<f32>(711f, 711f))) * vec2<f32>(711f, 711f))) + vec2(_e495));
let _e498 = hash22_f((&param_159));
h_2 = _e498;
c_7 = (_e490 + vec2<f32>(0.5f, 0.5f));
let _e500 = (*noz);
let _e502 = c_7[1u];
let _e504 = h_2[0u];
let _e507 = h_2[1u];
let _e513 = (*cell);
let _e515 = cwNoz;
let _e516 = cwScale;
param_160 = 0.07f;
param_161 = -0.02f;
param_162 = (((_e502 + (2f * (fract(((_e504 * 23.7f) + _e507)) - 0.5f))) * _e513) - (_e515 / _e516));
let _e519 = cwS_f((&param_160), (&param_161), (&param_162));
let _e521 = (*some);
(*some) = (_e521 - (_e500 * _e519));
let _e523 = (*some);
let _e525 = h_2[1u];
let _e528 = (*some);
param_163 = _e528;
param_164 = (_e523 - 0.12f);
param_165 = fract((_e525 * 11.7f));
let _e529 = cwS_f((&param_163), (&param_164), (&param_165));
let _e531 = given.uTime;
let _e532 = h_2[1u];
let _e535 = h_2[0u];
let _e541 = given.uHigh;
let _e544 = (*long);
let _e547 = c_7[0u];
c_7[0u] = (_e547 + (((0.035f * sin(((_e531 * (1.3f + _e532)) + (_e535 * 40f)))) * (0.25f + _e541)) * _e544));
let _e549 = h_2[0u];
let _e551 = h_2[0u];
let _e552 = ((0.28f * _e549) * _e551);
let _e561 = c_7;
c_7 = (_e561 + (((fract((_e498 * 23.7f)) - vec2<f32>(0.5f, 0.5f)) * 2f) * max((0.26999998f - _e552), 0f)));
let _e563 = ((0.12f + _e552) * _e529);
let _e564 = (*cell);
cwR = (_e564 * _e563);
let _e567 = cwR;
let _e568 = cwPx;
if ((_e563 < 0.02f) || (_e567 < _e568)) {
return 1000000000f;
}
let _e571 = c_7;
let _e574 = ((_e489 - _e571) / vec2(_e563));
v = _e574;
let _e576 = v[1u];
let _e578 = h_2[0u];
let _e583 = v[0u];
let _e585 = h_2[1u];
v = (_e574 + (vec2<f32>(sin(((_e576 * 2.3f) + (_e578 * 20f))), sin(((_e583 * 2.1f) + (_e585 * 31f)))) * 0.14f));
let _e592 = v[1u];
let _e594 = (*long);
let _e597 = v[0u];
v[0u] = (_e597 * (1f - ((0.16f * _e592) * _e594)));
let _e599 = v;
cwV = _e599;
return length(_e599);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e471 = (*n);
return fract((sin((_e471 * 127.1f)) * 43758.547f));
}
fn cwDrops_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var V: vec2<f32>;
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
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var v_1: vec2<f32>;
var param_189: vec2<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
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
var phi_5921_: f32;
var phi_5909_: f32;
var phi_5901_: f32;
var phi_5891_: f32;
var phi_5888_: i32;
var phi_4249_: bool;
var phi_5929_: f32;
var phi_5947_: f32;
var phi_5935_: f32;
var phi_5908_: f32;
var phi_5889_: i32;
var local_2: f32;
var phi_5892_: f32;
var phi_5893_: f32;
var phi_5896_: f32;
var local_3: f32;
var phi_5903_: f32;
var phi_5919_: f32;
var phi_5916_: f32;
var phi_5926_: f32;
var phi_5917_: f32;
var phi_5918_: f32;
var phi_5915_: f32;
var local_4: f32;
var phi_5927_: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
let _e528 = (*p_7)[1u];
let _e529 = cwNoz;
let _e530 = (_e528 - _e529);
let _e531 = max(_e530, 0f);
let _e536 = given.uLow;
let _e543 = given.uOwn[1i];
let _e544 = (0.34f * _e543);
let _e548 = given.uOwn[2i];
cwScale = pow(2f, (0.8f * _e548));
let _e552 = (*p_7)[0u];
let _e557 = (*p_7)[1u];
let _e564 = cwScale;
V = vec2<f32>(0f, 0f);
let _e567 = (*p_7)[0u];
phi_5921_ = 0.1f;
phi_5909_ = 9f;
phi_5901_ = 0f;
phi_5891_ = 9f;
phi_5888_ = -1i;
loop {
let _e571 = phi_5921_;
let _e573 = phi_5909_;
let _e575 = phi_5901_;
let _e577 = phi_5891_;
let _e579 = phi_5888_;
local_9 = _e573;
local_2 = _e577;
local_3 = _e575;
local_11 = _e571;
local_12 = _e577;
local_4 = _e575;
if (_e579 <= 1i) {
let _e582 = (floor((_e567 * 6.896552f)) + f32(_e579));
param_166 = (_e582 + 3f);
let _e584 = hash11_f((&param_166));
param_167 = (_e582 + 77f);
let _e586 = hash11_f((&param_167));
let _e588 = given.uTime;
let _e593 = fract(((_e588 / (34f + (24f * _e584))) + _e586));
let _e594 = cwNoz;
let _e595 = cwNoz;
let _e598 = (_e594 + ((1.25f - _e595) * _e593));
let _e600 = (*p_7)[0u];
let _e605 = (*p_7)[1u];
let _e612 = (*p_7)[1u];
let _e617 = (_e584 * 9f);
let _e622 = given.uHigh;
let _e628 = (_e600 - (((((_e582 + 0.3f) + (0.4f * _e584)) * 0.145f) + (0.016f * sin(((_e605 * 9f) + (_e584 * 30f))))) + (0.006f * sin((((_e612 * 27f) + (_e586 * 9f)) + ((0.6f * sin(((_e588 * 2.1f) + _e617))) * _e622))))));
let _e634 = (*p_7)[1u];
let _e636 = max((((_e598 - 0.26f) - (0.12f * _e584)) - _e634), 0f);
let _e641 = ((0.055f * (0.4f + _e586)) * (1f - exp((_e636 * -7f))));
let _e642 = (*p_7)[1u];
let _e643 = ((_e598 - 0.1f) - _e642);
let _e645 = (abs(_e628) - _e641);
let _e646 = max(_e643, 0f);
let _e652 = (*p_7)[1u];
let _e660 = given.uKeys;
let _e662 = given.uPhrase;
param_168 = 0f;
param_169 = 0.06f;
param_170 = _e593;
let _e669 = cwS_f((&param_168), (&param_169), (&param_170));
param_171 = 0.55f;
param_172 = 0.25f;
param_173 = _e643;
let _e671 = cwS_f((&param_171), (&param_172), (&param_173));
param_174 = -0.03f;
param_175 = 0.03f;
param_176 = _e530;
let _e672 = cwS_f((&param_174), (&param_175), (&param_176));
let _e675 = ((((((0.0125f * exp((_e646 * -14f))) + 0.0052f) * (0.75f + (0.35f * sin(((_e652 * 47f) + _e617))))) * (1f + ((0.5f * max(_e660, _e662)) * step(0.5f, _e586)))) * _e669) * ((_e671 * _e672) + 0.001f));
let _e680 = (length(vec2<f32>(_e645, max(-(_e643), 0f))) / _e675);
param_177 = 0f;
param_178 = 0.004f;
param_179 = _e675;
let _e685 = cwS_f((&param_177), (&param_178), (&param_179));
let _e689 = cwPx;
let _e693 = (_e680 < (1f + ((2f * _e689) / _e675)));
local_6 = min(_e573, _e680);
local_7 = max(_e575, (exp(((-(_e680) * _e680) * 0.03f)) * _e685));
phi_4249_ = _e693;
if _e693 {
let _e694 = cwPx;
phi_4249_ = (_e675 > (0.5f * _e694));
}
let _e698 = phi_4249_;
phi_5947_ = _e571;
phi_5935_ = _e577;
if (_e698 && (_e680 < _e577)) {
if (_e641 > 0.012f) {
phi_5929_ = (_e645 * sign(_e628));
} else {
phi_5929_ = _e628;
}
let _e705 = phi_5929_;
V = vec2<f32>((_e705 / _e675), (0.5f - (0.4f * exp((_e646 * -30f)))));
phi_5947_ = _e675;
phi_5935_ = _e680;
}
let _e713 = phi_5947_;
let _e715 = phi_5935_;
local_5 = _e713;
local_8 = _e715;
continue;
} else {
break;
}
continuing {
let _e953 = local_5;
phi_5921_ = _e953;
let _e956 = local_6;
phi_5909_ = _e956;
let _e959 = local_7;
phi_5901_ = _e959;
let _e962 = local_8;
phi_5891_ = _e962;
phi_5888_ = (_e579 + 1i);
}
}
let _e970 = local_9;
phi_5908_ = _e970;
phi_5889_ = 0i;
loop {
let _e718 = phi_5908_;
let _e720 = phi_5889_;
let _e723 = local_2;
let _e982 = local_11;
phi_5919_ = _e982;
let _e985 = local_12;
phi_5916_ = _e985;
if ((_e720 < 4i) && (_e723 > 1f)) {
let _e726 = f32(_e720);
let _e727 = (_e720 == 0i);
if _e727 {
phi_5893_ = 0.16f;
} else {
if (_e720 == 1i) {
phi_5892_ = 0.074f;
} else {
phi_5892_ = select(0.0165f, 0.034f, (_e720 == 2i));
}
let _e732 = phi_5892_;
phi_5893_ = _e732;
}
let _e734 = phi_5893_;
if _e727 {
phi_5896_ = (_e544 + 0.40000004f);
} else {
phi_5896_ = ((0.6f + _e544) + (0.06f * _e726));
}
let _e744 = phi_5896_;
if (_e720 > 1i) {
let _e747 = local_3;
let _e751 = given.uTexture;
phi_5903_ = (((1.2f * _e747) + 0.12f) - (0.25f * _e751));
} else {
phi_5903_ = 0f;
}
let _e755 = phi_5903_;
param_180 = ((vec2<f32>(((_e552 - 0.05f) * (1.15f - (0.35f * _e530))), (_e557 - (0.115f * (1f - exp((_e531 * -5.5555553f)))))) / vec2(_e564)) + vec2<f32>((0.17f * _e726), 0f));
param_181 = _e734;
param_182 = (3f + (13f * _e726));
param_183 = (_e744 - _e755);
param_184 = (0.35f + (exp((_e531 * -4.5454545f)) * (0.75f + (0.35f * _e536))));
param_185 = select(0.22f, 1f, (_e720 < 2i));
let _e759 = cwDrop_f((&param_180), (&param_181), (&param_182), (&param_183), (&param_184), (&param_185));
param_186 = 1.45f;
param_187 = 1.05f;
param_188 = _e718;
let _e760 = cwS_f((&param_186), (&param_187), (&param_188));
let _e762 = (_e759 + (1.5f * _e760));
let _e764 = cwPx;
let _e766 = cwR;
local_10 = min(_e718, _e759);
if (_e762 < (1f + min(((2f * _e764) / max(_e766, 0.00001f)), 0.6f))) {
let _e772 = cwV;
V = _e772;
let _e773 = cwR;
phi_5919_ = _e773;
phi_5916_ = _e762;
break;
}
continue;
} else {
break;
}
continuing {
let _e972 = local_10;
phi_5908_ = _e972;
phi_5889_ = (_e720 + 1i);
}
}
let _e776 = phi_5919_;
let _e778 = phi_5916_;
let _e780 = given.uHits;
phi_5918_ = _e776;
phi_5915_ = _e778;
if (_e780 > 0.01f) {
let _e783 = (0.065f * sqrt(_e780));
let _e784 = (*p_7);
let _e786 = given.uLoop;
let _e787 = (6.2831855f * _e786);
let _e791 = cwA;
v_1 = ((_e784 - vec2<f32>((((0.34f * cos(_e787)) - 0.05f) * _e791), ((0.1f + (0.09f * sin(_e787))) + (0.06f * (1f - _e780))))) / vec2(_e783));
let _e804 = v_1[1u];
let _e808 = v_1[0u];
v_1[0u] = (_e808 * (1f - (0.2f * _e804)));
let _e810 = v_1;
let _e815 = (_e810 + (sin((_e810.yx * 2.6f)) * 0.1f));
v_1 = _e815;
let _e816 = length(_e815);
let _e817 = cwPx;
phi_5926_ = _e776;
phi_5917_ = _e778;
if (_e816 < (1f + ((2f * _e817) / _e783))) {
let _e822 = v_1;
V = _e822;
phi_5926_ = _e783;
phi_5917_ = _e816;
}
let _e824 = phi_5926_;
let _e826 = phi_5917_;
phi_5918_ = _e824;
phi_5915_ = _e826;
}
let _e828 = phi_5918_;
let _e830 = phi_5915_;
let _e832 = given.uTone;
let _e834 = (*p_7);
param_189 = _e834;
param_190 = mix(0.075f, 0.04f, _e832);
let _e835 = cwDay_f((&param_189), (&param_190));
let _e837 = (*p_7)[0u];
let _e840 = (((_e530 + 0.055f) + (0.04f * _e837)) * 18.181818f);
param_191 = 1.35f;
param_192 = 0.75f;
param_193 = abs(_e840);
let _e842 = cwS_f((&param_191), (&param_192), (&param_193));
let _e843 = (*p_7)[0u];
let _e844 = cwA;
param_194 = 0.62f;
param_195 = 0.5f;
param_196 = (_e843 / _e844);
let _e846 = cwS_f((&param_194), (&param_195), (&param_196));
let _e850 = given.uOwn[6i];
let _e854 = given.uOwn[7i];
param_197 = ((_e840 - 0.35f) * 2.6f);
let _e863 = cwBell_f((&param_197));
let _e870 = local_4;
let _e873 = (mix(_e835, (vec3<f32>(0.02f, 0.026f, 0.034f) + (vec3<f32>(0.2f, 0.24f, 0.28f) * _e863)), vec3((0.93f * ((_e842 * _e846) * (1f - min((1.5f * max(abs(_e850), abs(_e854))), 1f)))))) * (1f - (0.1f * _e870)));
phi_5927_ = _e873;
if (_e830 < 9f) {
let _e877 = (*p_7)[0u];
let _e881 = V;
let _e887 = cwPx;
param_198 = (vec2<f32>(((_e877 * 0.2f) - 0.03f), 0.02f) - ((_e881 * vec2<f32>(0.6f, 0.4f)) * (0.7f + (0.45f * min((_e830 * _e830), 1f)))));
param_199 = (0.012f + min(((_e887 / _e828) * 0.5f), 0.1f));
let _e892 = cwDay_f((&param_198), (&param_199));
param_200 = 0.55f;
param_201 = 1f;
param_202 = _e830;
let _e893 = cwS_f((&param_200), (&param_201), (&param_202));
param_203 = -0.9f;
param_204 = 0.5f;
let _e895 = V[1u];
param_205 = _e895;
let _e896 = cwS_f((&param_203), (&param_204), (&param_205));
let _e901 = V;
let _e902 = (_e901 - vec2<f32>(-0.3f, 0.48f));
param_206 = (((_e530 - 0.05f) - (0.75f * (1f - _e780))) * 10f);
let _e908 = cwBell_f((&param_206));
let _e910 = dot(_e902, _e902);
let _e916 = (*p_7)[0u];
param_207 = clamp(((_e916 * 0.625f) + 0.5f), 0f, 1f);
let _e920 = band_f((&param_207));
let _e922 = cwE;
param_208 = 0.4f;
param_209 = 1f;
param_210 = _e830;
let _e926 = cwS_f((&param_208), (&param_209), (&param_210));
param_211 = 0.0015f;
param_212 = 0.007f;
param_213 = _e828;
let _e932 = cwS_f((&param_211), (&param_212), (&param_213));
param_214 = 1f;
param_215 = 1.25f;
param_216 = _e830;
let _e937 = cwS_f((&param_214), (&param_215), (&param_216));
let _e940 = cwPx;
let _e943 = cwPx;
param_217 = (1f + (_e940 / _e828));
param_218 = (1f - (_e943 / _e828));
param_219 = _e830;
let _e946 = cwS_f((&param_217), (&param_218), (&param_219));
phi_5927_ = mix((_e873 * mix(0.75f, 1f, _e937)), mix(_e873, ((_e892 * (mix(1f, 0.28f, (_e893 * _e896)) * 1.05f)) + vec3(((exp((_e910 * -40f)) * ((0.2f + (0.5f * _e832)) + ((1.5f * _e920) * _e922))) + (((_e780 * _e908) * _e926) * 1.6f)))), vec3((0.35f + (0.65f * _e932)))), vec3(_e946));
}
let _e950 = phi_5927_;
return _e950;
}
fn cwBub_f(g_1: ptr<function, vec2<f32>>, seed_1: ptr<function, f32>, some_1: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var h_3: vec2<f32>;
var param_220: vec2<f32>;
var v_2: vec2<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var phi_2205_: bool;
let _e489 = (*g_1);
let _e490 = floor(_e489);
let _e495 = (*seed_1);
param_220 = ((_e490 - (floor((_e490 / vec2<f32>(711f, 711f))) * vec2<f32>(711f, 711f))) + vec2(_e495));
let _e498 = hash22_f((&param_220));
h_3 = _e498;
let _e499 = (*g_1);
let _e504 = ((fract(_e499) - vec2<f32>(0.5f, 0.5f)) - ((_e498 - vec2<f32>(0.5f, 0.5f)) * 0.4f));
v_2 = _e504;
let _e506 = h_3[0u];
let _e509 = (*some_1);
let _e511 = h_3[1u];
param_221 = 0f;
param_222 = 0.5f;
param_223 = (_e509 - _e511);
let _e513 = cwS_f((&param_221), (&param_222), (&param_223));
let _e514 = ((0.28f * sqrt(_e506)) * _e513);
let _e515 = length(_e504);
let _e516 = (*px);
let _e517 = (_e514 < _e516);
phi_2205_ = _e517;
if !(_e517) {
let _e519 = (*px);
phi_2205_ = (_e515 > (_e514 + _e519));
}
let _e523 = phi_2205_;
if _e523 {
return 0f;
}
let _e524 = (*px);
param_224 = (_e514 + _e524);
param_225 = _e514;
param_226 = _e515;
let _e526 = cwS_f((&param_224), (&param_225), (&param_226));
param_227 = (0.55f * _e514);
param_228 = (0.97f * _e514);
param_229 = _e515;
let _e529 = cwS_f((&param_227), (&param_228), (&param_229));
let _e532 = v_2[1u];
let _e539 = (*px);
param_230 = ((0.22f * _e514) + _e539);
param_231 = 0f;
param_232 = length((_e504 - (vec2<f32>(-0.35f, 0.45f) * _e514)));
let _e544 = cwS_f((&param_230), (&param_231), (&param_232));
return (((_e526 * _e529) * (0.25f + ((0.75f * abs(_e532)) / _e514))) + (0.9f * _e544));
}
fn cwTunnel_f(p_8: ptr<function, vec2<f32>>, soft_2: ptr<function, f32>) -> vec3<f32> {
var q_4: vec2<f32>;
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
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: vec2<f32>;
var k_2: vec2<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var phi_5861_: vec3<f32>;
let _e506 = (*p_8);
let _e507 = cwVp;
let _e508 = (_e506 - _e507);
q_4 = _e508;
let _e510 = q_4[0u];
let _e512 = (abs(_e510) * 0.75f);
let _e514 = q_4[1u];
let _e515 = (_e514 * 1.3f);
let _e517 = q_4[1u];
let _e519 = max(max(_e512, _e515), -(_e517));
let _e520 = (_e519 + 0.02f);
let _e521 = (0.26f / _e520);
let _e523 = given.uTravel;
let _e526 = fract((_e521 + (_e523 * 0.015f)));
let _e528 = q_4[0u];
let _e529 = q_4[1u];
let _e531 = q_4[0u];
param_233 = 0.05f;
param_234 = -0.05f;
param_235 = (_e528 / ((abs(_e529) + abs(_e531)) + 0.02f));
let _e536 = cwS_f((&param_233), (&param_234), (&param_235));
param_236 = 5f;
param_237 = 1.5f;
param_238 = _e521;
let _e537 = cwS_f((&param_236), (&param_237), (&param_238));
let _e538 = (*soft_2);
let _e539 = (_e538 * 1.3f);
let _e540 = (0.07f + _e539);
let _e544 = (*soft_2);
param_239 = -0.1f;
param_240 = 0.15f;
param_241 = (((_e512 - abs(_e515)) / _e520) + (0.5f * _e544));
let _e547 = cwS_f((&param_239), (&param_240), (&param_241));
let _e557 = q_4[1u];
param_242 = -0.75f;
param_243 = -0.2f;
param_244 = (_e557 / _e520);
let _e559 = cwS_f((&param_242), (&param_243), (&param_244));
param_245 = 0f;
param_246 = 0.3f;
param_247 = ((_e515 - _e512) / _e520);
let _e563 = cwS_f((&param_245), (&param_246), (&param_247));
param_248 = _e536;
let _e567 = cwLamp_f((&param_248));
let _e569 = (*p_8)[1u];
let _e571 = (*p_8)[0u];
param_249 = -0.2f;
param_250 = 0.5f;
param_251 = (_e569 - (0.4f * _e571));
let _e574 = cwS_f((&param_249), (&param_250), (&param_251));
let _e577 = cwNight;
let _e582 = given.uLevel;
param_252 = ((_e519 + -0.32f) * 4.5454545f);
let _e588 = cwBell_f((&param_252));
let _e595 = ((mix(vec3<f32>(0.01f, 0.022f, 0.05f), vec3<f32>(0.06f, 0.016f, 0.07f), vec3(_e574)) * (1f - (0.6f * _e577))) + (_e567 * ((((((exp((((0.5f - _e526) * (_e526 - 0.5f)) / (_e540 * _e540))) * 0.13f) / (_e539 + 0.1f)) * _e537) * ((_e547 * _e559) + (0.5f * _e563))) * (0.8f + (0.5f * _e582))) + ((0.16f * _e588) * (0.4f + (0.6f * _e547))))));
let _e598 = cwNoon;
let _e602 = (*p_8)[0u];
let _e606 = (*p_8)[1u];
param_253 = vec2<f32>(clamp(((_e602 * 0.56179774f) + 0.5f), 0f, 1f), clamp((0.5f - _e606), 0f, 1f));
let _e610 = piece_f((&param_253));
let _e611 = _e610.xyz;
let _e614 = cwE;
let _e620 = cwNight;
let _e623 = cwNoon;
let _e627 = given.uMic;
let _e630 = (mix(mix(vec3<f32>(1f, 0.94f, 0.84f), vec3<f32>(1f, 0.42f, 0.1f), vec3(_e620)), vec3<f32>(1f, 1f, 1f), vec3(_e623)) * (3.2f + (1.5f * _e627)));
let _e632 = (abs(_e508) - vec2<f32>(0.05f, 0.042f));
k_2 = _e632;
let _e636 = k_2[0u];
let _e638 = k_2[1u];
let _e641 = (length(max(_e632, vec2<f32>(0f, 0f))) + min(max(_e636, _e638), 0f));
let _e642 = (*soft_2);
let _e643 = (_e642 * 0.22f);
let _e645 = q_4[1u];
param_254 = 0.03f;
param_255 = 0.07f;
param_256 = -(_e645);
let _e647 = cwS_f((&param_254), (&param_255), (&param_256));
param_257 = (0.004f + _e643);
param_258 = (-0.004f - _e643);
param_259 = _e641;
let _e649 = cwS_f((&param_257), (&param_258), (&param_259));
let _e651 = (*soft_2);
let _e657 = max(_e641, 0f);
let _e663 = given.uSpace;
let _e671 = q_4[0u];
let _e673 = q_4[0u];
let _e676 = q_4[1u];
let _e681 = q_4[1u];
let _e688 = (((mix(_e595, ((_e595 * 0.6f) + vec3<f32>(0.46f, 0.52f, 0.58f)), vec3((_e598 * 0.8f))) + ((((_e611 * _e611) * 0.4f) * _e614) * (0.3f + (0.7f * _e537)))) + ((_e630 * _e649) / vec3((1f + (18f * _e651))))) + (_e630 * (((0.055f * exp((_e657 * -22f))) + ((0.025f + (0.04f * _e663)) * exp((_e657 * -5.5f)))) + ((0.1f * _e647) * exp(((((-(_e671) * _e673) * 220f) / (1f - (9f * min(_e676, 0f)))) + (_e681 * 4f)))))));
let _e691 = given.uOwn[7i];
phi_5861_ = _e688;
if (_e691 != 0f) {
let _e693 = (*p_8);
param_260 = _e693;
let _e694 = (*soft_2);
param_261 = _e694;
let _e695 = cwBeyond_f((&param_260), (&param_261));
param_262 = 0f;
param_263 = 0.8f;
param_264 = abs(_e691);
let _e697 = cwS_f((&param_262), (&param_263), (&param_264));
phi_5861_ = mix(_e688, _e695, vec3(_e697));
}
let _e701 = phi_5861_;
return _e701;
}
fn cwLumps_f(g_2: ptr<function, vec2<f32>>, cell_1: ptr<function, f32>, d: ptr<function, f32>, dg: ptr<function, vec2<f32>>, big: ptr<function, f32>, seed_2: ptr<function, f32>) {
var h_4: vec2<f32>;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var phi_5871_: i32;
var phi_5872_: i32;
let _e481 = (*g_2);
cwZ = -1f;
cwG = vec2<f32>(0f, 0f);
phi_5871_ = -1i;
loop {
let _e484 = phi_5871_;
if (_e484 <= 1i) {
phi_5872_ = -1i;
loop {
let _e487 = phi_5872_;
if (_e487 <= 1i) {
let _e492 = (floor(_e481) + vec2<f32>(f32(_e487), f32(_e484)));
let _e497 = (*seed_2);
param_265 = ((_e492 - (floor((_e492 / vec2<f32>(711f, 711f))) * vec2<f32>(711f, 711f))) + vec2(_e497));
let _e500 = hash22_f((&param_265));
h_4 = _e500;
let _e501 = (*g_2);
let _e506 = (_e501 - ((_e492 + vec2<f32>(0.5f, 0.5f)) + ((_e500 - vec2<f32>(0.5f, 0.5f)) * 0.75f)));
let _e507 = (*d);
let _e508 = (*dg);
let _e510 = (*cell_1);
let _e513 = (*big);
let _e515 = h_4[0u];
let _e519 = (*cell_1);
let _e521 = (*cell_1);
param_266 = (-0.2f * _e519);
param_267 = (0.9f * _e521);
param_268 = (_e507 - (dot(_e508, _e506) * _e510));
let _e523 = cwS_f((&param_266), (&param_267), (&param_268));
let _e524 = ((_e513 * (0.62f + (0.38f * _e515))) * _e523);
if (_e524 < 0.06f) {
continue;
}
let _e530 = (_e524 * (1f - (dot(_e506, _e506) / (_e524 * _e524))));
let _e531 = cwZ;
let _e532 = (_e530 - _e531);
let _e536 = clamp((0.5f + (_e532 * 1.6666666f)), 0f, 1f);
let _e537 = cwZ;
cwZ = (mix(_e537, _e530, _e536) + ((0.3f * _e536) * (1f - _e536)));
let _e543 = cwG;
cwG = mix(_e543, ((_e506 * -2f) / vec2(_e524)), vec2(_e536));
continue;
} else {
break;
}
continuing {
phi_5872_ = (_e487 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5871_ = (_e484 + 1i);
}
}
return;
}
fn cwSmax_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e473 = (*k_3);
let _e474 = (*a_1);
let _e475 = (*b_1);
let _e480 = (*k_3);
let _e481 = (max((_e473 - abs((_e474 - _e475))), 0f) / _e480);
let _e482 = (*a_1);
let _e483 = (*b_1);
let _e486 = (*k_3);
return (max(_e482, _e483) + (((_e481 * _e481) * _e486) * 0.25f));
}
fn cwSoap_f(n_1: ptr<function, f32>) -> vec3<f32> {
var param_269: f32;
var param_270: vec3<f32>;
var param_271: f32;
var phi_5850_: vec3<f32>;
var phi_5851_: vec3<f32>;
var phi_5853_: vec3<f32>;
let _e474 = (*n_1);
let _e478 = (_e474 - (floor((_e474 / 3f)) * 3f));
let _e479 = (_e478 < 0.5f);
if _e479 {
phi_5850_ = vec3<f32>(0.96f, 0.3f, 0.5f);
} else {
phi_5850_ = select(vec3<f32>(0.28f, 0.62f, 0.95f), vec3<f32>(1f, 0.7f, 0.2f), vec3((_e478 < 1.5f)));
}
let _e484 = phi_5850_;
if _e479 {
phi_5851_ = vec3<f32>(0.5f, 0.2f, 0.86f);
} else {
phi_5851_ = select(vec3<f32>(1f, 0.42f, 0.14f), vec3<f32>(0.2f, 0.82f, 0.55f), vec3((_e478 < 1.5f)));
}
let _e489 = phi_5851_;
let _e490 = cwHot;
let _e492 = mix(_e484, _e489, vec3(_e490));
let _e495 = given.uOwn[6i];
let _e499 = given.uOwn[7i];
let _e503 = min((1.5f * max(abs(_e495), abs(_e499))), 1f);
phi_5853_ = _e492;
if (_e503 > 0f) {
let _e505 = (*n_1);
let _e506 = (_e505 * 2f);
param_269 = (_e506 - (floor((_e506 / 5f)) * 5f));
let _e511 = kindColour_f((&param_269));
param_270 = _e511;
param_271 = 1.1f;
let _e512 = cwRich_f((&param_270), (&param_271));
phi_5853_ = mix(_e492, _e512, vec3((0.85f * _e503)));
}
let _e517 = phi_5853_;
let _e518 = cwPlain;
return mix(_e517, vec3<f32>(0.82f, 0.86f, 0.9f), vec3((0.9f * _e518)));
}
fn cwDens_f(p_9: ptr<function, vec2<f32>>, dye: ptr<function, bool>) -> f32 {
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var phi_5866_: f32;
var phi_5863_: f32;
var phi_5862_: i32;
var phi_5870_: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
let _e492 = given.uOwn[3i];
let _e494 = (*p_9)[1u];
let _e496 = (*p_9)[1u];
let _e504 = (*p_9)[0u];
(*p_9)[0u] = (_e504 + (_e492 * ((0.5f * _e494) + (0.1f * sin(((_e496 * 5f) + 1f))))));
let _e507 = given.uTime;
let _e508 = (*dye);
if _e508 {
cwDye = vec3<f32>(0f, 0f, 0f);
}
let _e509 = (*p_9)[0u];
let _e512 = (*p_9)[1u];
let _e513 = cwFall;
let _e514 = (_e512 + _e513);
phi_5866_ = -1f;
phi_5863_ = 0f;
phi_5862_ = -1i;
loop {
let _e516 = phi_5866_;
let _e518 = phi_5863_;
let _e520 = phi_5862_;
local_13 = _e518;
local_14 = _e518;
local_15 = _e518;
local_16 = _e516;
if (_e520 <= 1i) {
let _e523 = (floor((_e509 * 4.878049f)) + f32(_e520));
param_272 = (_e523 + 41f);
let _e525 = hash11_f((&param_272));
param_273 = ((_e523 * 1.7f) + 11.3f);
let _e528 = hash11_f((&param_273));
param_274 = ((_e523 * 2.3f) + 5.1f);
let _e531 = hash11_f((&param_274));
param_275 = clamp(((_e523 + 4.5f) * 0.11111111f), 0f, 1f);
let _e535 = band_f((&param_275));
let _e536 = cwE;
let _e537 = (_e535 * _e536);
let _e543 = (*p_9)[1u];
let _e552 = (*p_9)[1u];
let _e570 = given.uOwn[1i];
let _e572 = (((mix(-0.46f, 0.36f, _e528) + (0.03f * sin(((_e507 * 0.05f) + (_e525 * 20f))))) - (0.16f * _e537)) - (0.3f * _e570));
let _e594 = (*p_9)[1u];
param_276 = (((_e594 - _e572) - 0.03f) * 18.181818f);
let _e598 = cwBell_f((&param_276));
param_277 = 0.1f;
param_278 = 0.5f;
let _e600 = (*p_9)[1u];
param_279 = _e600;
let _e601 = cwS_f((&param_277), (&param_278), (&param_279));
let _e605 = (*p_9)[0u];
let _e607 = (*p_9)[1u];
let _e612 = ((((((0.205f * (0.1f + ((0.3f * _e531) * _e531))) * (1f + (0.4f * _e537))) + (0.045f * _e570)) * (1f + ((0.34f * sin(((_e514 * 11f) + (_e525 * 30f)))) * sin(((_e514 * 4.7f) + (_e528 * 20f)))))) + ((0.022f * _e598) + (0.03f * _e601))) - length(vec2<f32>((_e605 - (((((_e523 + 0.5f) + ((_e525 - 0.5f) * 0.6f)) * 0.205f) + (0.035f * sin((((_e543 * 4.3f) + (_e525 * 40f)) + (_e507 * 0.04f))))) + (0.01f * sin(((_e552 * 13f) + (_e528 * 30f)))))), max((_e572 - _e607), 0f))));
let _e613 = (*dye);
phi_5870_ = _e518;
if _e613 {
let _e617 = (exp(clamp((_e612 * 55f), -60f, 30f)) + 0.000000000000000000000000001f);
param_280 = _e523;
let _e618 = cwSoap_f((&param_280));
let _e620 = cwDye;
cwDye = (_e620 + (_e618 * _e617));
phi_5870_ = (_e518 + _e617);
}
let _e624 = phi_5870_;
param_281 = _e516;
param_282 = _e612;
param_283 = 0.05f;
let _e625 = cwSmax_f((&param_281), (&param_282), (&param_283));
local_17 = _e625;
local_18 = _e624;
continue;
} else {
break;
}
continuing {
let _e689 = local_17;
phi_5866_ = _e689;
let _e692 = local_18;
phi_5863_ = _e692;
phi_5862_ = (_e520 + 1i);
}
}
let _e627 = (*dye);
if _e627 {
let _e628 = cwDye;
let _e630 = local_13;
let _e632 = local_14;
let _e634 = local_15;
cwDye = (_e628 / vec3<f32>(_e630, _e632, _e634));
}
let _e637 = (*p_9)[0u];
let _e643 = (*p_9)[0u];
let _e648 = ((sin(((_e637 * 7f) + (_e507 * 0.03f))) * 0.5f) + (sin(((_e643 * 17f) + 1f)) * 0.25f));
let _e649 = (*p_9)[0u];
let _e651 = (*p_9)[0u];
let _e653 = (*p_9)[1u];
let _e671 = given.uOwn[1i];
let _e676 = local_16;
param_284 = _e676;
param_285 = ((((((_e653 - 0.36f) + (0.2f * exp((((-0.24f - _e649) * (_e649 + 0.24f)) * 30f)))) + (0.09f * exp((((0.6f - _e651) * (_e651 - 0.6f)) * 50f)))) + (0.045f * _e648)) + (0.09f * _e671)) * 0.8f);
param_286 = 0.08f;
let _e677 = cwSmax_f((&param_284), (&param_285), (&param_286));
let _e678 = (*p_9)[1u];
let _e683 = given.uLevel;
param_287 = _e677;
param_288 = (((-0.35f - _e678) + (0.05f * _e648)) + (0.03f * _e683));
param_289 = 0.08f;
let _e686 = cwSmax_f((&param_287), (&param_288), (&param_289));
return _e686;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e471 = (*a_2);
let _e472 = cos(_e471);
let _e473 = (*a_2);
let _e474 = sin(_e473);
return mat2x2<f32>(vec2<f32>(_e472, -(_e474)), vec2<f32>(_e474, _e472));
}
fn cwBrush_f(p_10: ptr<function, vec2<f32>>, cover: ptr<function, f32>) -> vec3<f32> {
var q_5: vec2<f32>;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
let _e482 = (*p_10);
let _e483 = cwBr;
let _e484 = (_e482 - _e483);
q_5 = _e484;
let _e485 = length(_e484);
let _e487 = q_5[1u];
let _e489 = q_5[0u];
let _e491 = atan2(_e487, (_e489 - 0.0001f));
let _e493 = given.uTime;
let _e497 = ((_e491 * 7f) + (1.6f * _e485));
let _e508 = (0.5f + (0.5f * sin(((_e497 + (_e493 * 0.49f)) + (1.2f * sin(((_e491 * 3f) + (_e493 * 0.21000001f))))))));
param_290 = 0.12f;
param_291 = 0.55f;
param_292 = _e485;
let _e518 = cwS_f((&param_290), (&param_291), (&param_292));
let _e519 = mix(0.5f, _e508, _e518);
let _e520 = mix(0.5f, (0.5f + (0.5f * sin(((((_e497 * 2f) + (_e493 * 0.98f)) + 2f) + (2f * _e508))))), _e518);
let _e521 = cwRad;
let _e526 = (_e521 * ((0.95f + (0.045f * _e519)) + (0.02f * _e520)));
param_293 = (_e526 + 0.05f);
param_294 = (_e526 - 0.13f);
param_295 = _e485;
let _e529 = cwS_f((&param_293), (&param_294), (&param_295));
(*cover) = _e529;
param_296 = _e526;
param_297 = (_e526 - 0.3f);
param_298 = _e485;
let _e531 = cwS_f((&param_296), (&param_297), (&param_298));
let _e544 = (*p_10)[1u];
let _e550 = given.uCue;
let _e552 = cwE;
return (max((mix(((mix(vec3<f32>(0.006f, 0.035f, 0.22f), vec3<f32>(0.04f, 0.25f, 0.85f), vec3((((_e519 * _e520) * 0.9f) + (0.2f * _e520)))) * 1.15f) + vec3<f32>(0.02f, 0.08f, 0.14f)), vec3<f32>(0.004f, 0.018f, 0.12f), vec3((_e531 * 0.85f))) * (0.8f + (0.9f * _e544))), vec3<f32>(0f, 0f, 0f)) * (1f + ((1.4f * _e550) * _e552)));
}
fn cwFoamView_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_299: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var f_1: vec2<f32>;
var param_304: f32;
var param_305: vec2<f32>;
var pv: vec2<f32>;
var param_306: vec2<f32>;
var param_307: vec2<f32>;
var param_308: vec2<f32>;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: bool;
var param_318: vec2<f32>;
var param_319: bool;
var param_320: vec2<f32>;
var param_321: bool;
var gp: vec2<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var s: vec2<f32>;
var param_325: vec2<f32>;
var param_326: f32;
var param_327: f32;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: vec2<f32>;
var param_334: f32;
var param_335: f32;
var param_336: vec2<f32>;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: vec2<f32>;
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: vec2<f32>;
var param_357: f32;
var param_358: vec2<f32>;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: vec2<f32>;
var param_368: vec2<f32>;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: vec2<f32>;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: vec2<f32>;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: vec2<f32>;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var phi_5877_: f32;
var phi_5881_: f32;
var phi_5884_: vec3<f32>;
var phi_5879_: f32;
var phi_5878_: vec2<f32>;
var phi_5885_: vec2<f32>;
let _e583 = (*p_11);
param_299 = _e583;
let _e584 = cwBrush_f((&param_299), (&param_300));
let _e585 = param_300;
let _e586 = (*p_11);
let _e587 = cwBr;
let _e588 = (_e586 - _e587);
let _e590 = cwRad;
let _e592 = cwRad;
param_301 = (_e590 + 0.2f);
param_302 = (_e592 - 0.12f);
param_303 = length(_e588);
let _e594 = cwS_f((&param_301), (&param_302), (&param_303));
let _e595 = cwBr;
param_304 = (_e594 * 0.5f);
let _e597 = rot_f((&param_304));
let _e599 = (_e595 + (_e597 * _e588));
f_1 = _e599;
let _e601 = f_1[1u];
let _e604 = given.uTime;
let _e609 = f_1[0u];
f_1 = (_e599 + (vec2<f32>(sin(((_e601 * 9f) + (_e604 * 0.05f))), sin(((_e609 * 8f) - (_e604 * 0.04f)))) * 0.012f));
let _e617 = (*p_11);
let _e618 = cwVp;
let _e619 = (_e617 - _e618);
let _e622 = given.uOwn[6i];
phi_5877_ = 0f;
if (_e622 < 0f) {
let _e624 = (*p_11);
param_305 = _e624;
let _e625 = cwPane_f((&param_305));
let _e626 = floor(_e625);
let _e627 = (*p_11);
param_306 = _e627;
let _e628 = cwPane_f((&param_306));
pv = ((_e628 - _e626) - vec2<f32>(0.5f, 0.5f));
param_307 = (_e626 + vec2<f32>(5f, 5f));
let _e632 = hash21_f((&param_307));
let _e634 = (_e632 - 0.5f);
let _e636 = f_1[1u];
f_1[1u] = (_e636 + ((_e622 * 0.5f) * _e634));
let _e640 = f_1[0u];
f_1[0u] = (_e640 + ((_e622 * 0.4f) * _e632));
let _e645 = pv;
let _e646 = (_e645 - vec2<f32>((0.75f * sign(_e634)), -0.6f));
pv = _e646;
let _e652 = pv[1u];
let _e654 = pv[0u];
param_308 = vec2<f32>((atan2(_e652, (_e654 + 0.0001f)) * 12f), (_e632 * 9f));
let _e660 = noise_f((&param_308));
param_309 = 0.26f;
param_310 = 0.16f;
param_311 = abs(((length(_e646) - 0.75f) - (0.06f * _e660)));
let _e664 = cwS_f((&param_309), (&param_310), (&param_311));
param_312 = 0.2f;
param_313 = 0.35f;
param_314 = _e632;
let _e666 = cwS_f((&param_312), (&param_313), (&param_314));
phi_5877_ = (((_e622 * -0.2f) * _e664) * _e666);
}
let _e669 = phi_5877_;
let _e670 = (_e622 > 0f);
phi_5881_ = 0f;
if _e670 {
let _e671 = (*p_11);
let _e677 = (_e622 * ((2.6f * (0.5f - length(_e671))) + (_e604 * 0.025f)));
param_315 = _e677;
let _e678 = rot_f((&param_315));
let _e679 = f_1;
f_1 = (_e678 * (_e679 - vec2<f32>(0f, -0.02f)));
phi_5881_ = _e677;
}
let _e683 = phi_5881_;
let _e684 = dot(_e619, _e619);
let _e687 = exp((_e684 * -41.666668f));
let _e691 = given.uLow;
let _e696 = f_1;
param_316 = _e696;
param_317 = true;
let _e697 = cwDens_f((&param_316), (&param_317));
let _e698 = f_1;
param_318 = (_e698 + vec2<f32>(0.008f, 0f));
param_319 = false;
let _e700 = cwDens_f((&param_318), (&param_319));
let _e702 = f_1;
param_320 = (_e702 + vec2<f32>(0f, 0.008f));
param_321 = false;
let _e704 = cwDens_f((&param_320), (&param_321));
let _e711 = ((vec2<f32>((_e700 - _e697), (_e704 - _e697)) * vec2<f32>(124.99999f, 124.99999f)) + ((_e619 * (_e687 * 0.26f)) * vec2<f32>(41.666668f, 41.666668f)));
let _e713 = ((_e697 - ((0.13f * _e687) + ((0.2f * _e585) * (1f - (0.5f * _e691))))) - _e669);
let _e714 = cwDye;
let _e716 = given.uHits;
phi_5884_ = _e714;
phi_5879_ = _e713;
phi_5878_ = _e711;
if (_e716 > 0.01f) {
let _e718 = (*p_11);
let _e720 = given.uLoop;
let _e721 = (6.2831855f * _e720);
let _e725 = cwA;
let _e734 = (_e718 - vec2<f32>((((0.3f * cos(_e721)) - 0.1f) * _e725), ((0.02f + (0.12f * sin(_e721))) - (0.05f * (1f - _e716)))));
gp = _e734;
let _e737 = length(_e734);
let _e739 = gp[1u];
let _e741 = gp[0u];
let _e752 = given.uOwn[1i];
let _e756 = abs(_e622);
let _e759 = (((0.14f * sqrt(_e716)) - (_e737 * (1f + (0.09f * sin((atan2(_e739, (_e741 + 0.0001f)) * 5f)))))) * ((1f + (2f * max(_e752, 0f))) + (1.5f * _e756)));
param_322 = -0.02f;
param_323 = 0.02f;
param_324 = (_e759 - _e713);
let _e761 = cwS_f((&param_322), (&param_323), (&param_324));
let _e764 = given.uKind[4i];
let _e767 = given.uOwn[7i];
let _e772 = cwPlain;
phi_5884_ = mix(_e714, mix(vec3<f32>(1f, 1f, 1f), _e764, vec3((0.5f + (0.4f * max(min((1.5f * max(_e756, abs(_e767))), 1f), _e772))))), vec3(_e761));
phi_5879_ = max(_e713, _e759);
phi_5878_ = mix(_e711, (-(_e734) / vec2((_e737 + 0.0001f))), vec2(_e761));
}
let _e788 = phi_5884_;
let _e790 = phi_5879_;
let _e792 = phi_5878_;
let _e795 = given.uOwn[2i];
let _e797 = pow(2f, (1.1f * _e795));
let _e798 = f_1;
let _e799 = cwFall;
let _e801 = (_e798 + vec2<f32>(0f, _e799));
s = _e801;
let _e802 = (0.085f * _e797);
let _e803 = (0.036f * _e797);
param_325 = ((_e801 * vec2<f32>(1f, 0.72f)) / vec2(_e802));
param_326 = _e802;
param_327 = _e790;
param_328 = (_e792 * vec2<f32>(1f, 1.39f));
param_329 = 0.8f;
param_330 = 3f;
cwLumps_f((&param_325), (&param_326), (&param_327), (&param_328), (&param_329), (&param_330));
let _e808 = cwZ;
let _e809 = cwG;
param_331 = 0.6f;
let _e810 = rot_f((&param_331));
param_332 = -0.6f;
let _e814 = rot_f((&param_332));
param_333 = ((_e810 * _e801) / vec2(_e803));
param_334 = _e803;
param_335 = _e790;
param_336 = (_e792 * _e814);
param_337 = 0.74f;
param_338 = 17f;
cwLumps_f((&param_333), (&param_334), (&param_335), (&param_336), (&param_337), (&param_338));
let _e816 = cwZ;
let _e817 = cwG;
param_339 = 0.6f;
let _e818 = rot_f((&param_339));
let _e820 = cwPx;
param_340 = 0f;
param_341 = (((3f * _e820) / _e802) + 0.06f);
param_342 = _e808;
let _e824 = cwS_f((&param_340), (&param_341), (&param_342));
let _e825 = cwPx;
param_343 = 0f;
param_344 = (((3f * _e825) / _e803) + 0.1f);
param_345 = _e816;
let _e829 = cwS_f((&param_343), (&param_344), (&param_345));
let _e831 = max(_e790, 0f);
let _e834 = exp((_e831 * -22.222221f));
let _e835 = max(_e808, 0f);
let _e836 = max(_e816, 0f);
let _e839 = exp((_e835 * -4.5f));
let _e842 = exp((_e836 * -4.5f));
let _e843 = f_1[0u];
let _e846 = s[1u];
let _e848 = vec2<f32>((_e843 * 30f), (_e846 * 1.6f));
param_346 = _e848;
let _e849 = noise_f((&param_346));
param_347 = (_e848 + vec2<f32>(0.25f, 0f));
let _e851 = noise_f((&param_347));
let _e852 = f_1[0u];
let _e854 = s[1u];
param_348 = vec2<f32>((_e852 * 85f), (_e854 * 3.5f));
let _e857 = noise_f((&param_348));
let _e858 = (_e857 - 0.5f);
let _e873 = given.uTexture;
let _e877 = (_e851 - _e849);
let _e882 = f_1[1u];
param_349 = -0.1f;
param_350 = 0.5f;
param_351 = (_e882 - 0.1f);
let _e884 = cwS_f((&param_349), (&param_350), (&param_351));
let _e886 = (((((_e792 * _e834) * 1.5f) + ((_e809 * step(0f, _e808)) * (0.1f + (0.34f * _e839)))) + ((((_e817 * _e818) * step(0f, _e816)) * (0.05f + (0.34f * _e842))) * (0.5f + _e873))) + (vec2<f32>(((_e877 * 1.1f) + (_e858 * 0.5f)), 0f) * _e884));
phi_5885_ = _e886;
if _e670 {
param_352 = _e683;
let _e887 = rot_f((&param_352));
phi_5885_ = (_e886 * _e887);
}
let _e890 = phi_5885_;
let _e891 = (1f - _e834);
let _e897 = ((_e891 + (0.35f * (1f - _e839))) + (0.2f * (1f - _e842)));
param_353 = -0.1f;
param_354 = 0.01f;
param_355 = _e790;
let _e898 = cwS_f((&param_353), (&param_354), (&param_355));
let _e900 = (_e898 * (1f - _e585));
let _e909 = (*p_11);
param_356 = (_e909 + (vec2<f32>(((_e877 * 0.1f) + (_e858 * 0.02f)), ((_e849 - 0.5f) * 0.02f)) * (0.4f + _e900)));
param_357 = (0.035f + (0.08f * _e900));
let _e913 = cwTunnel_f((&param_356), (&param_357));
let _e914 = vec3(_e585);
let _e916 = (*p_11);
param_358 = _e916;
param_359 = 0.22f;
let _e917 = cwTunnel_f((&param_358), (&param_359));
let _e920 = mix(_e917, ((_e584 * 1.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)), _e914);
let _e921 = dot(_e920, vec3<f32>(0.4f, 0.4f, 0.4f));
param_360 = 0.35f;
param_361 = 0.9f;
param_362 = _e849;
let _e925 = cwS_f((&param_360), (&param_361), (&param_362));
let _e931 = -(_e890);
let _e935 = normalize(vec3<f32>(_e931.x, _e931.y, 1f));
let _e939 = clamp((0.35f + (0.65f * dot(_e935, vec3<f32>(-0.31066823f, 0.8284486f, 0.46600235f)))), 0f, 1f);
let _e940 = cwNight;
param_363 = 0f;
param_364 = 0.03f;
param_365 = _e790;
let _e949 = cwS_f((&param_363), (&param_364), (&param_365));
param_366 = 0.3f;
let _e972 = rot_f((&param_366));
let _e974 = (0.0125f * _e797);
param_367 = (_e801 * 14f);
let _e979 = noise_f((&param_367));
let _e982 = cwPx;
param_368 = ((_e972 * _e801) / vec2(_e974));
param_369 = 7f;
param_370 = (((1.5f * _e851) * _e979) + 0.1f);
param_371 = ((1.2f * _e982) / _e974);
let _e985 = cwBub_f((&param_368), (&param_369), (&param_370), (&param_371));
param_372 = 1.2f;
let _e986 = rot_f((&param_372));
let _e988 = (0.0075f * _e797);
let _e992 = cwPx;
param_373 = ((_e986 * _e801) / vec2(_e988));
param_374 = 8f;
param_375 = (1.6f * _e849);
param_376 = ((1.2f * _e992) / _e988);
let _e995 = cwBub_f((&param_373), (&param_374), (&param_375), (&param_376));
let _e996 = (_e985 + _e995);
let _e1007 = given.uKeys;
let _e1016 = given.uPhrase;
param_377 = 0.45f;
param_378 = 0.75f;
param_379 = _e808;
let _e1020 = cwS_f((&param_377), (&param_378), (&param_379));
let _e1032 = given.uTone;
param_380 = 0.3f;
param_381 = 0.9f;
param_382 = _e897;
let _e1034 = cwS_f((&param_380), (&param_381), (&param_382));
param_383 = 0.055f;
param_384 = 0f;
param_385 = _e790;
let _e1037 = cwS_f((&param_383), (&param_384), (&param_385));
param_386 = 0.12f;
param_387 = 0.45f;
param_388 = _e816;
let _e1038 = cwS_f((&param_386), (&param_387), (&param_388));
param_389 = 0.25f;
param_390 = 0.6f;
param_391 = _e808;
let _e1040 = cwS_f((&param_389), (&param_390), (&param_391));
param_392 = 0.03f;
param_393 = 0f;
param_394 = _e790;
let _e1041 = cwS_f((&param_392), (&param_393), (&param_394));
let _e1045 = (1f - max((_e1038 * 0.85f), ((_e1040 * _e1041) * 0.8f)));
param_395 = -0.055f;
param_396 = 0f;
param_397 = _e790;
let _e1060 = cwS_f((&param_395), (&param_396), (&param_397));
let _e1063 = (_e1060 * (0.3f + (0.7f * _e849)));
let _e1065 = vec2(_e797);
let _e1067 = cwPx;
param_398 = ((_e801 * vec2<f32>(50f, 50f)) / _e1065);
param_399 = 5f;
param_400 = _e1063;
param_401 = ((1.5f * _e1067) / (0.02f * _e797));
let _e1071 = cwBub_f((&param_398), (&param_399), (&param_400), (&param_401));
param_402 = 0.8f;
let _e1072 = rot_f((&param_402));
let _e1077 = cwPx;
param_403 = (((_e1072 * _e801) * vec2<f32>(90.90909f, 90.90909f)) / _e1065);
param_404 = 9f;
param_405 = (_e1063 * _e1063);
param_406 = ((1.5f * _e1077) / (0.011f * _e797));
let _e1081 = cwBub_f((&param_403), (&param_404), (&param_405), (&param_406));
let _e1082 = (_e1071 + _e1081);
return mix((((mix(_e913, _e584, _e914) + (((((_e788 * 0.16f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e900) * _e925) * (0.2f + (1.5f * _e921)))) * (1f - (0.25f * clamp(_e1082, 0f, 1f)))) + ((((_e788 * 0.4f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1082) * ((((0.12f + (0.8f * _e921)) + (0.3f * _e873)) + (3.5f * _e1007)) + (0.8f * _e1016)))), ((((((((mix(_e788, vec3<f32>(1f, 1f, 1f), vec3((0.12f + ((0.4f * _e939) * _e939)))) * ((1f - ((0.3f * _e839) * _e949)) - ((0.14f * _e842) * _e891))) * ((vec3<f32>(0.02f, 0.02f, 0.06f) + ((((mix(vec3<f32>(0.92f, 0.88f, 1f), vec3<f32>(0.42f, 0.36f, 0.62f), vec3(_e940)) * 0.8f) * _e939) * _e939) * _e939)) + (_e920 * (0.6f + (3.2f * exp((_e897 * -1.2f))))))) * (1f + (0.2f * _e858))) * (0.93f + (0.25f * _e996))) + ((mix(_e788, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)) * _e996) * (((0.03f + (0.25f * _e921)) * (0.4f + _e873)) + (0.8f * _e1007)))) + (((((_e788 * 0.6f) + vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.9f * _e1007) + (0.12f * _e1016))) * _e1020) * (1f - (0.6f * _e585)))) + ((((vec3<f32>(1f, 0.97f, 0.95f) * pow(clamp(dot(_e935, vec3<f32>(-0.1987616f, 0.496904f, 0.8447368f)), 0f, 1f), 50f)) * 0.6f) * _e1032) * _e1034)) + (((_e788 * _e1037) * (0.1f + (0.9f * _e921))) * _e1045)), vec3((max(_e824, _e829) * (mix(1f, _e1045, _e1037) * mix((0.55f + (0.45f * _e849)), 1f, clamp((_e897 * 1.1f), 0f, 1f))))));
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: vec2<f32>;
var param_420: vec2<f32>;
var param_421: vec2<f32>;
var param_422: vec3<f32>;
var param_423: vec3<f32>;
var phi_5951_: vec3<f32>;
let _e490 = given.uRes[1u];
cwPx = (1f / _e490);
let _e494 = given.uOwn[0i];
param_407 = 0f;
param_408 = 1f;
param_409 = -(_e494);
let _e496 = cwS_f((&param_407), (&param_408), (&param_409));
cwNight = _e496;
param_410 = 0f;
param_411 = 1f;
param_412 = _e494;
let _e497 = cwS_f((&param_410), (&param_411), (&param_412));
cwNoon = _e497;
let _e500 = given.uOwn[5i];
param_413 = 0f;
param_414 = 1f;
param_415 = -(_e500);
let _e502 = cwS_f((&param_413), (&param_414), (&param_415));
cwPlain = _e502;
param_416 = 0f;
param_417 = 1f;
param_418 = _e500;
let _e503 = cwS_f((&param_416), (&param_417), (&param_418));
cwHot = _e503;
let _e506 = given.uRes[0u];
cwA = min(((0.5f * _e506) / _e490), 1.2f);
let _e511 = given.uEnergy;
cwE = (0.35f + (1.3f * _e511));
let _e515 = given.uTime;
let _e518 = given.uTravel;
cwFall = ((_e515 * 0.003f) + (_e518 * 0.006f));
let _e521 = cwA;
cwVp = vec2<f32>((0.22f * _e521), 0.015f);
let _e525 = given.uCue;
let _e528 = ((4f * _e525) * (1f - _e525));
let _e529 = cwA;
let _e533 = cwA;
cwBr = vec2<f32>(((-0.34f - _e529) + ((0.5f * _e528) * _e533)), 0.02f);
let _e537 = cwA;
let _e541 = given.uLow;
let _e550 = given.uOwn[4i];
cwRad = ((((0.34f + (0.52f * _e537)) + (0.06f * _e541)) + (0.02f * sin((_e515 * 0.11f)))) + (0.35f * _e550));
cwTop = (((0.2f + (0.02f * sin((_e515 * 0.05f)))) + (0.23f * _e550)) + (0.1f * _e528));
let _e567 = given.uOwn[3i];
cwNoz = (((-0.22f + (0.04f * sin((_e515 * 0.04f)))) + (0.24f * _e567)) + (0.05f * _e528));
let _e573 = given.uVar;
if (_e573 < 0.5f) {
let _e575 = (*p_12);
param_419 = _e575;
let _e576 = cwFoamView_f((&param_419));
phi_5951_ = _e576;
} else {
let _e577 = (*p_12);
param_420 = _e577;
let _e578 = cwDrops_f((&param_420));
phi_5951_ = _e578;
}
let _e580 = phi_5951_;
let _e581 = (*p_12);
param_421 = _e581;
param_422 = _e580;
let _e582 = cwCar_f((&param_421), (&param_422));
let _e583 = (*p_12);
let _e584 = (*p_12);
param_423 = (_e582 * (1f - (0.3f * dot(_e583, _e584))));
let _e589 = screenOf_f((&param_423));
let _e593 = max(mix(vec3(dot(_e589, vec3<f32>(0.3f, 0.5f, 0.2f))), _e589, vec3<f32>(1.2f, 1.2f, 1.2f)), vec3<f32>(0f, 0f, 0f));
return mix(_e593, ((_e593 * _e593) * (vec3<f32>(3f, 3f, 3f) - (_e593 * 2f))), vec3<f32>(0.6f, 0.6f, 0.6f));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_424: f32;
var phi_5952_: f32;
let _e474 = given.uStand[0u];
param_424 = _e474;
let _e475 = rot_f((&param_424));
let _e476 = (*p_13);
(*p_13) = (_e475 * _e476);
let _e480 = given.uBend[0u];
if (_e480 > 1.5f) {
let _e482 = (6.2831855f / _e480);
let _e483 = (*p_13);
let _e484 = length(_e483);
if (_e484 > 0.00001f) {
let _e487 = (*p_13)[1u];
let _e489 = (*p_13)[0u];
phi_5952_ = atan2(_e487, _e489);
} else {
phi_5952_ = 0f;
}
let _e492 = phi_5952_;
let _e499 = abs(((_e492 - (floor((_e492 / _e482)) * _e482)) - (3.1415927f / _e480)));
(*p_13) = (vec2<f32>(cos(_e499), sin(_e499)) * _e484);
}
let _e506 = given.uBend[1u];
let _e508 = (*p_13);
let _e509 = (*p_13);
let _e514 = (*p_13);
(*p_13) = (_e514 * max(0.2f, (1f + ((0.55f * _e506) * dot(_e508, _e509)))));
let _e518 = given.uBend[2u];
let _e521 = (*p_13)[1u];
let _e524 = given.uTime;
let _e528 = (*p_13)[1u];
let _e536 = (*p_13)[0u];
let _e541 = (*p_13)[0u];
let _e550 = (*p_13);
(*p_13) = (_e550 + (vec2<f32>((sin(((_e521 * 9f) + (_e524 * 0.53f))) + (0.6f * sin(((_e528 * 21f) - (_e524 * 0.71f))))), (sin(((_e536 * 8f) - (_e524 * 0.47f))) + (0.6f * sin(((_e541 * 19f) + (_e524 * 0.67f)))))) * (0.02f * _e518)));
let _e552 = (*p_13);
let _e555 = given.uStand[3u];
let _e559 = given.uStand;
return ((_e552 / vec2(_e555)) + _e559.yz);
}
fn main_1() {
var param_425: vec2<f32>;
var param_426: vec2<f32>;
var param_427: vec3<f32>;
var param_428: vec2<f32>;
var param_429: vec3<f32>;
var param_430: f32;
var param_431: vec3<f32>;
var param_432: vec2<f32>;
var phi_5848_: vec2<f32>;
var phi_5849_: vec3<f32>;
let _e479 = gl_FragCoord_1[0u];
let _e482 = given.uRes[1u];
let _e484 = gl_FragCoord_1[1u];
let _e486 = gl_FragCoord_1;
let _e491 = vec4<f32>(_e479, (_e482 - _e484), _e486.z, _e486.w).xy;
let _e493 = given.uRes;
let _e497 = ((_e491 - (_e493 * 0.5f)) / vec2(_e482));
let _e499 = given.uSize;
let _e502 = (_e497 / vec2((0.5f + _e499)));
let _e504 = given.uWorld;
let _e505 = (_e504 > 0.5f);
phi_5848_ = _e502;
if _e505 {
param_425 = _e502;
let _e506 = worldStand_f((&param_425));
phi_5848_ = _e506;
}
let _e508 = phi_5848_;
param_426 = _e508;
let _e509 = render_f((&param_426));
let _e510 = max(_e509, vec3<f32>(0f, 0f, 0f));
phi_5849_ = _e510;
if _e505 {
param_427 = _e510;
param_428 = _e497;
let _e511 = worldColour_f((&param_427), (&param_428));
phi_5849_ = _e511;
}
let _e513 = phi_5849_;
param_429 = _e513;
let _e515 = given.uHue;
param_430 = _e515;
let _e516 = hueShift_f((&param_429), (&param_430));
param_431 = _e516;
let _e517 = grade_f((&param_431));
let _e519 = given.uTime;
param_432 = (_e491 + vec2((fract(_e519) * 91.7f)));
let _e524 = hash21_f((&param_432));
let _e529 = clamp((_e517 + vec3(((_e524 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e529.x, _e529.y, _e529.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
