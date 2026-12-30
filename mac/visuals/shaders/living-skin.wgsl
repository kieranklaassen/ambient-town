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
var<private> lsPig: array<vec3<f32>, 3>;
var<private> lsShut: f32;
var<private> lsE: f32;
var<private> lsDay: f32;
var<private> lsSun: vec3<f32>;
var<private> lsEm: vec3<f32>;
var<private> lsHue: vec3<f32>;
var<private> lsTone: vec3<f32>;
var<private> lsPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e483 = (*p);
(*p) = fract((_e483 * vec2<f32>(105.354f, 406.228f)));
let _e486 = (*p);
let _e487 = (*p);
let _e490 = (*p);
(*p) = (_e490 + vec2(dot(_e486, (_e487 + vec2<f32>(47.04f, 47.04f)))));
let _e494 = (*p)[0u];
let _e496 = (*p)[1u];
return fract((_e494 * _e496));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e483 = (*c);
let _e491 = (*c)[2u];
let _e495 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e483.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e495)) * _e491);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e485 = (*c_1);
let _e490 = (*c_1);
let _e496 = (*c_1)[2u];
let _e498 = (*c_1)[1u];
let _e501 = mix(vec4<f32>(_e485.z, _e485.y, -1f, 0.6666667f), vec4<f32>(_e490.y, _e490.z, 0f, -0.33333334f), vec4(step(_e496, _e498)));
q = _e501;
let _e504 = (*c_1)[0u];
let _e509 = (*c_1)[0u];
let _e514 = q[0u];
let _e515 = (*c_1)[0u];
r = mix(vec4<f32>(_e501.x, _e501.y, _e501.w, _e504), vec4<f32>(_e509, _e501.y, _e501.z, _e501.x), vec4(step(_e514, _e515)));
let _e520 = r[0u];
let _e522 = r[3u];
let _e524 = r[1u];
let _e526 = (_e520 - min(_e522, _e524));
let _e528 = r[2u];
let _e529 = r[3u];
let _e530 = r[1u];
let _e537 = r[0u];
let _e540 = r[0u];
return vec3<f32>(abs((_e528 + ((_e529 - _e530) / ((6f * _e526) + 0.000001f)))), (_e526 / (_e537 + 0.000001f)), _e540);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5350_: bool;
let _e487 = given.uCalm;
let _e488 = (_e487 <= 0f);
phi_5350_ = _e488;
if _e488 {
let _e490 = given.uPull;
phi_5350_ = (_e490 <= 0f);
}
let _e493 = phi_5350_;
if _e493 {
let _e494 = (*c_2);
return _e494;
}
let _e495 = (*c_2);
param = _e495;
let _e496 = gradeToHsv_f((&param));
h = _e496;
let _e498 = given.uArcMid;
let _e500 = given.uArcWide;
let _e502 = h[0u];
let _e510 = h[1u];
let _e513 = h[2u];
param_1 = vec3<f32>(fract((_e498 + (_e500 * sin((6.2831855f * (_e502 - 0.32f)))))), (_e510 * 0.9f), _e513);
let _e515 = gradeToRgb_f((&param_1));
let _e516 = (*c_2);
let _e518 = given.uPull;
(*c_2) = mix(_e516, _e515, vec3(_e518));
let _e521 = (*c_2);
let _e523 = (*c_2);
(*c_2) = mix(_e523, vec3(dot(_e521, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e487));
let _e527 = min(_e487, 0.5f);
let _e528 = (*c_2);
return ((_e528 * (1f - (0.2f * _e527))) + vec3((0.024f * _e527)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e484 = (*turn);
let _e485 = (_e484 * 6.2831855f);
let _e486 = cos(_e485);
let _e487 = (*c_3);
let _e489 = (*c_3);
let _e494 = (*c_3);
return (((_e487 * _e486) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e489) * sin(_e485))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e494)) * (1f - _e486)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e483 = (*c_4);
return dot(_e483, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5659_: f32;
var phi_5660_: vec3<f32>;
var phi_5661_: f32;
let _e487 = (*c_5);
let _e491 = given.uTouch[0u];
(*c_5) = (min(_e487, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e491)));
let _e495 = (*c_5);
let _e498 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e495, vec3((1f + (select(1.1f, 0.7f, (_e498 < 0f)) * _e498)))), vec3<f32>(0f, 0f, 0f));
let _e506 = (*c_5);
param_2 = _e506;
let _e507 = worldLight_f((&param_2));
let _e510 = given.uTouch[3u];
phi_5659_ = _e507;
if (_e510 > 0f) {
let _e512 = (*c_5);
(*c_5) = max((_e512 + vec3((_e510 * (1f - (2f * min(_e507, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e520 = (*c_5);
param_3 = _e520;
let _e521 = worldLight_f((&param_3));
phi_5659_ = _e521;
}
let _e523 = phi_5659_;
let _e525 = given.uToned;
if (_e525 > 0f) {
let _e527 = clamp(_e523, 0f, 1f);
if (_e527 < 0.5f) {
let _e531 = given.uTones[0i];
let _e534 = given.uTones[1i];
phi_5660_ = mix(_e531, _e534, vec3(smoothstep(0f, 0.5f, _e527)));
} else {
let _e540 = given.uTones[1i];
let _e543 = given.uTones[2i];
phi_5660_ = mix(_e540, _e543, vec3(smoothstep(0.5f, 1f, _e527)));
}
let _e548 = phi_5660_;
let _e549 = (*c_5);
(*c_5) = mix(_e549, _e548, vec3(_e525));
}
let _e552 = (*c_5);
param_4 = _e552;
let _e553 = worldLight_f((&param_4));
let _e555 = (*c_5);
let _e558 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e553), _e555, vec3((1f + (select(1.2f, 1f, (_e558 < 0f)) * _e558)))), vec3<f32>(0f, 0f, 0f));
let _e568 = given.uMist[3u];
if (_e568 > 0f) {
let _e571 = (*p_1)[1u];
let _e573 = clamp((0.5f + _e571), 0f, 1f);
let _e575 = given.uMistFrom;
if (_e575 < 0f) {
phi_5661_ = mix(1f, (1f - _e573), -(_e575));
} else {
phi_5661_ = mix(1f, _e573, _e575);
}
let _e582 = phi_5661_;
let _e583 = (*c_5);
let _e585 = given.uMist;
(*c_5) = mix(_e583, _e585.xyz, vec3(clamp((_e568 * mix(1f, (1.4f * _e582), abs(_e575))), 0f, 1f)));
}
let _e594 = (*c_5);
let _e596 = given.uEdge;
let _e597 = (*p_1);
return (_e594 * (1f - (_e596 * smoothstep(0.3f, 1.05f, length((_e597 * vec2<f32>(0.8f, 1.1f)))))));
}
fn lsSq_f(x: ptr<function, f32>) -> f32 {
let _e483 = (*x);
let _e484 = (*x);
return (_e483 * _e484);
}
fn lsFin_f(v: ptr<function, f32>, r_1: ptr<function, f32>, reach: ptr<function, f32>, rays: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
let _e487 = (*v);
let _e491 = (*r_1);
let _e494 = given.uLow;
let _e503 = (*rays);
let _e509 = given.uKind[0i];
let _e512 = given.uDrone;
let _e515 = (*reach);
let _e516 = (*v);
param_5 = ((_e515 - _e516) * 9f);
let _e519 = lsSq_f((&param_5));
let _e524 = lsSun;
let _e526 = (*v);
let _e527 = max(_e526, 0f);
return (((((mix(vec3<f32>(0.42f, 0.46f, 0.38f), vec3<f32>(0.72f, 0.84f, 0.74f), vec3(clamp(_e487, 0f, 1f))) * (0.1f + (0.5f * clamp((0.5f + ((0.5f * _e491) * (0.55f + (0.75f * _e494)))), 0f, 1f)))) * (0.8f + (0.3f * _e503))) + ((vec3<f32>(0.35f, 0.35f, 0.35f) + ((_e509 * 0.3f) * _e512)) * exp(-(_e519)))) * _e524) * (1f - (0.6f * exp((_e527 * -7f)))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e488 = (*p_2);
let _e489 = floor(_e488);
let _e490 = (*p_2);
let _e491 = fract(_e490);
f = ((_e491 * _e491) * (vec2<f32>(3f, 3f) - (_e491 * 2f)));
param_6 = _e489;
let _e496 = hash21_f((&param_6));
param_7 = (_e489 + vec2<f32>(1f, 0f));
let _e498 = hash21_f((&param_7));
let _e500 = f[0u];
param_8 = (_e489 + vec2<f32>(0f, 1f));
let _e503 = hash21_f((&param_8));
param_9 = (_e489 + vec2<f32>(1f, 1f));
let _e505 = hash21_f((&param_9));
let _e506 = f[0u];
let _e509 = f[1u];
return mix(mix(_e496, _e498, _e500), mix(_e503, _e505, _e506), _e509);
}
fn lsS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e485 = (*x_1);
let _e486 = (*a);
let _e488 = (*b);
let _e489 = (*a);
let _e492 = clamp(((_e485 - _e486) / (_e488 - _e489)), 0f, 1f);
return ((_e492 * _e492) * (3f - (2f * _e492)));
}
fn lsEye_f(res: ptr<function, vec3<f32>>, k: ptr<function, vec2<f32>>, px: ptr<function, f32>, net: ptr<function, f32>) {
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var pd: vec2<f32>;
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
let _e517 = (*k)[0u];
let _e519 = (*k)[1u];
let _e520 = (*k)[1u];
let _e525 = length(vec2<f32>(_e517, (_e519 * select(1.4f, 1.95f, (_e520 > 0f)))));
let _e526 = (_e525 - 1f);
if (_e526 > 1.6f) {
return;
}
param_10 = -0.2f;
param_11 = 0.3f;
let _e528 = (*k)[1u];
param_12 = _e528;
let _e529 = lsS_f((&param_10), (&param_11), (&param_12));
let _e530 = max(_e526, 0f);
let _e532 = (*k);
param_13 = (_e532 * 3f);
let _e534 = noise_f((&param_13));
param_14 = 0f;
param_15 = 0.2f;
param_16 = _e526;
let _e543 = lsS_f((&param_14), (&param_15), (&param_16));
let _e546 = (*res);
(*res) = (_e546 * (1f + (((0.22f * sin(((_e526 * 26f) + (2f * _e534)))) * exp((_e530 * -2.6f))) * _e543)));
let _e555 = (*res);
(*res) = (_e555 * (1f - ((0.6f * exp((-(_e530) * mix(5f, 2.2f, _e529)))) * mix(0.9f, 0.45f, _e529))));
let _e558 = (_e526 / mix(0.07f, 0.46f, _e529));
let _e560 = lsPig[1i];
let _e564 = given.uOwn[5i];
let _e566 = clamp(-(_e564), 0f, 1f);
let _e570 = lsSun;
param_17 = ((_e558 - 0.42f) * 3.2f);
let _e574 = lsSq_f((&param_17));
let _e581 = (*net);
let _e586 = (*k);
param_18 = (_e586 * 15f);
let _e588 = noise_f((&param_18));
let _e592 = (*res);
param_19 = 1.3f;
param_20 = 0.5f;
param_21 = _e558;
let _e593 = lsS_f((&param_19), (&param_20), (&param_21));
(*res) = mix(_e592, (((mix(vec3<f32>(0.8f, 0.52f, 0.16f), mix(vec3<f32>(0.5f, 0.6f, 0.7f), _e560, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.8f * _e566))) * _e570) * ((0.1f + ((0.85f * exp(-(_e574))) * mix(0.35f, 1f, _e529))) + ((0.5f * _e581) * _e529))) * (0.75f + (0.4f * _e588))), vec3((_e593 * 0.94f)));
let _e597 = (*k);
let _e598 = length(_e597);
let _e599 = (*k);
param_22 = (((_e599 / vec2((_e598 + 0.001f))) * 10f) + vec2((_e598 * 2f)));
let _e607 = noise_f((&param_22));
let _e609 = (*k);
param_23 = (_e609 * 9f);
let _e611 = noise_f((&param_23));
param_24 = 1.05f;
param_25 = 0.2f;
param_26 = _e525;
let _e614 = lsS_f((&param_24), (&param_25), (&param_26));
let _e617 = mix(vec3<f32>(0.1f, 0.085f, 0.03f), vec3<f32>(0.62f, 0.5f, 0.22f), vec3((((_e607 * 0.6f) + (_e611 * 0.4f)) * _e614)));
let _e623 = (*k)[0u];
let _e625 = clamp((_e623 * 1.4285715f), -1f, 1f);
let _e626 = (6.2831855f * _e625);
let _e637 = (((0.34f * _e625) - (0.377f * sin(_e626))) * 1.4285715f);
let _e638 = (*k)[1u];
let _e646 = (*k)[0u];
let _e649 = vec2<f32>(((abs((_e638 - (((0.06f * cos(_e626)) + ((0.17f * _e625) * _e625)) - 0.2f))) / sqrt((1f + (_e637 * _e637)))) - 0.02f), (abs(_e646) - 0.6f));
pd = _e649;
let _e653 = pd[0u];
let _e655 = pd[1u];
let _e661 = given.uMic;
let _e666 = given.uOwn[0i];
let _e670 = ((((length(max(_e649, vec2<f32>(0f, 0f))) + min(max(_e653, _e655), 0f)) - 0.115f) - (0.06f * _e661)) - (0.04f * clamp(-(_e666), 0f, 1f)));
let _e671 = max(_e670, 0f);
let _e678 = lsSun;
let _e680 = (*k)[1u];
param_27 = -0.05f;
param_28 = 0.6f;
param_29 = ((1f - _e525) - (0.5f * max(_e680, 0f)));
let _e684 = lsS_f((&param_27), (&param_28), (&param_29));
let _e688 = (*net);
let _e693 = (*px);
let _e695 = (*px);
param_30 = _e695;
param_31 = -(_e693);
param_32 = _e670;
let _e696 = lsS_f((&param_30), (&param_31), (&param_32));
let _e699 = (*k);
let _e701 = given.uTime;
let _e708 = lsDay;
param_33 = 0.17f;
param_34 = 0.07f;
param_35 = length(((_e699 - vec2<f32>((-0.32f + (0.02f * sin((_e701 * 0.2f)))), 0.16f)) * vec2<f32>(0.62f, 1.5f)));
let _e712 = lsS_f((&param_33), (&param_34), (&param_35));
let _e714 = given.uHits;
let _e720 = (*res);
let _e721 = (*px);
let _e723 = (*px);
param_36 = _e723;
param_37 = -(_e721);
param_38 = _e526;
let _e724 = lsS_f((&param_36), (&param_37), (&param_38));
(*res) = mix(_e720, (mix(((mix(_e617, (_e617.zyx * vec3<f32>(0.8f, 1f, 1.3f)), vec3((0.7f * _e566))) + ((vec3<f32>(0.5f, 0.45f, 0.25f) * exp((_e671 * -26f))) * 0.5f)) * ((_e678 * (0.2f + (0.8f * _e684))) * (0.8f + (0.8f * _e688)))), vec3<f32>(0.003f, 0.004f, 0.006f), vec3(_e696)) + ((vec3<f32>(0.7f, 0.95f, 0.95f) * _e708) * (_e712 * (0.8f + (0.5f * _e714))))), vec3(_e724));
return;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_39: vec2<f32>;
var param_40: vec2<f32>;
let _e485 = (*p_3);
param_39 = _e485;
let _e486 = hash21_f((&param_39));
let _e487 = (*p_3);
param_40 = ((_e487 + vec2(_e486)) + vec2<f32>(17.3f, 17.3f));
let _e491 = hash21_f((&param_40));
return vec2<f32>(_e486, _e491);
}
fn lsDots_f(ground: ptr<function, vec3<f32>>, uv: ptr<function, vec2<f32>>, tone: ptr<function, vec3<f32>>, blur: ptr<function, f32>, loud: ptr<function, f32>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_41: vec2<f32>;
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
var param_54: f32;
var param_55: f32;
var param_56: f32;
var phi_5525_: i32;
var phi_5526_: f32;
var phi_5528_: vec2<f32>;
var phi_5529_: vec2<f32>;
var phi_5533_: f32;
var phi_5532_: i32;
var local: f32;
var phi_5535_: i32;
var local_1: f32;
lsEm = vec3<f32>(0f, 0f, 0f);
phi_5525_ = 0i;
loop {
let _e505 = phi_5525_;
if (_e505 < 3i) {
let _e507 = (_e505 == 0i);
if _e507 {
phi_5526_ = 1f;
} else {
phi_5526_ = select(1.5f, 1.22f, (_e505 == 1i));
}
let _e511 = phi_5526_;
let _e512 = f32(_e505);
if _e507 {
let _e513 = (*uv);
phi_5529_ = _e513;
} else {
if (_e505 == 1i) {
let _e515 = (*uv);
phi_5528_ = (mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e515);
} else {
let _e517 = (*uv);
phi_5528_ = (mat2x2<f32>(vec2<f32>(0.6f, -0.8f), vec2<f32>(0.8f, 0.6f)) * _e517);
}
let _e520 = phi_5528_;
phi_5529_ = _e520;
}
let _e522 = phi_5529_;
let _e526 = ((_e522 * _e511) + vec2((_e512 * 19.3f)));
let _e527 = (*blur);
let _e530 = min(((_e527 + 0.02f) * _e511), 0.62f);
let _e532 = (*tone)[_e505];
let _e534 = floor((_e526 - vec2<f32>(0.5f, 0.5f)));
phi_5533_ = 0f;
phi_5532_ = 0i;
loop {
let _e538 = phi_5533_;
let _e540 = phi_5532_;
local = _e538;
if (_e540 < 4i) {
let _e547 = vec2<f32>(f32((_e540 & 1i)), f32((_e540 >> u32(1i))));
param_41 = ((_e534 + _e547) + vec2((7f * _e512)));
let _e552 = hash22_f((&param_41));
h_1 = _e552;
let _e556 = ((((_e526 - _e534) - vec2<f32>(0.5f, 0.5f)) - _e547) - ((_e552 - vec2<f32>(0.5f, 0.5f)) * 0.52f));
let _e557 = length(_e556);
let _e562 = (dot(_e556, normalize((_e552 - vec2<f32>(0.503f, 0.503f)))) / (_e557 + 0.0001f));
let _e564 = h_1[0u];
let _e567 = h_1[1u];
let _e570 = fract(((_e564 * 7.31f) + (_e567 * 3.7f)));
let _e572 = given.uTime;
let _e573 = h_1[1u];
let _e583 = h_1[0u];
let _e586 = (_e570 * 0.62f);
param_42 = _e586;
param_43 = (_e586 + 0.5f);
param_44 = (_e532 + (0.5f * (clamp(((sin(((_e572 * (0.16f + (0.22f * _e573))) + (_e570 * 40f))) * 14f) - 13.1f), 0f, 1f) * step(0.45f, _e583))));
let _e590 = lsS_f((&param_42), (&param_43), (&param_44));
let _e591 = h_1[1u];
let _e603 = (((0.055f + (0.04f * _e591)) + (0.47f * _e590)) * (1f + (((0.06f * _e562) * (((4f * _e562) * _e562) - 3f)) * _e590)));
let _e604 = (_e603 * _e603);
param_45 = (_e603 + _e530);
param_46 = (_e603 - _e530);
param_47 = _e557;
let _e611 = lsS_f((&param_45), (&param_46), (&param_47));
param_48 = 0.1f;
param_49 = 0.9f;
param_50 = (_e557 / _e603);
let _e614 = lsS_f((&param_48), (&param_49), (&param_50));
local_1 = max(_e538, (((_e604 / (_e604 + ((0.35f * _e530) * _e530))) * _e611) * mix(1f, (0.78f + (0.22f * _e614)), _e590)));
continue;
} else {
break;
}
continuing {
let _e694 = local_1;
phi_5533_ = _e694;
phi_5532_ = (_e540 + 1i);
}
}
param_51 = 0.05f;
param_52 = 0.95f;
param_53 = _e532;
let _e621 = lsS_f((&param_51), (&param_52), (&param_53));
let _e623 = (0.075f + (0.45f * _e621));
param_54 = 0.34f;
param_55 = 0.62f;
param_56 = _e530;
let _e627 = lsS_f((&param_54), (&param_55), (&param_56));
let _e629 = local;
let _e630 = mix(_e629, min(((3.1f * _e623) * _e623), 0.76f), _e627);
let _e633 = given.uOwn[6i];
if (_e633 > 0f) {
if _e507 {
phi_5535_ = 0i;
} else {
phi_5535_ = select(1i, 3i, (_e505 == 1i));
}
let _e638 = phi_5535_;
let _e641 = given.uKind[_e638];
let _e642 = (_e641 * _e641);
let _e647 = lsHue;
let _e649 = (*loud);
let _e662 = given.uEnergy;
let _e665 = lsEm;
lsEm = (_e665 + (((((((_e642 / vec3(max(dot(_e642, vec3<f32>(0.4f, 0.4f, 0.2f)), 0.08f))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.3f, 0.3f, 0.3f) + _e647), vec3((_e649 * 0.5f)))) * _e630) * _e630) * _e630) * (0.02f + ((0.07f * _e532) * _e532))) * (0.5f + _e662)));
}
let _e668 = lsPig[_e505];
let _e669 = lsPig[_e505];
let _e670 = lsHue;
let _e673 = (*loud);
let _e678 = given.uCue;
let _e684 = (*ground);
(*ground) = (_e684 * mix(vec3<f32>(1f, 1f, 1f), mix(_e668, (_e669 * (vec3<f32>(0.35f, 0.35f, 0.35f) + _e670)), vec3((_e673 * 0.55f))), vec3((_e630 * (1f - (0.45f * _e678))))));
continue;
} else {
break;
}
continuing {
phi_5525_ = (_e505 + 1i);
}
}
let _e687 = (*ground);
return _e687;
}
fn pal_f(t: ptr<function, f32>, a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e487 = (*a_1);
let _e488 = (*b_1);
let _e489 = (*c_6);
let _e490 = (*t);
let _e492 = (*d);
return (_e487 + (_e488 * cos((((_e489 * _e490) + _e492) * 6.2831855f))));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e483 = (*x_2);
let _e485 = (clamp(_e483, 0f, 1f) * 15f);
let _e487 = i32(floor(_e485));
let _e490 = given.uBands[_e487];
let _e495 = given.uBands[min((_e487 + 1i), 15i)];
return mix(_e490, _e495, fract(_e485));
}
fn piece_f(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_379_: bool;
var phi_386_: bool;
var phi_393_: bool;
let _e484 = (*uv_1)[0u];
let _e485 = (_e484 < 0f);
phi_379_ = _e485;
if !(_e485) {
let _e487 = (*uv_1)[0u];
phi_379_ = (_e487 > 1f);
}
let _e490 = phi_379_;
phi_386_ = _e490;
if !(_e490) {
let _e493 = (*uv_1)[1u];
phi_386_ = (_e493 < 0f);
}
let _e496 = phi_386_;
phi_393_ = _e496;
if !(_e496) {
let _e499 = (*uv_1)[1u];
phi_393_ = (_e499 > 1f);
}
let _e502 = phi_393_;
if _e502 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e503 = (*uv_1);
let _e504 = textureSample(uMapT, uMapS, _e503);
return _e504;
}
fn lsSkin_f(uv_2: ptr<function, vec2<f32>>, th: ptr<function, f32>, x_3: ptr<function, f32>, coat: ptr<function, f32>, far: ptr<function, f32>, f_1: ptr<function, f32>, blur_1: ptr<function, f32>) -> vec3<f32> {
var pc: vec4<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: f32;
var gh: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var phi_5540_: vec3<f32>;
let _e532 = (*x_3);
let _e533 = (*th);
param_57 = clamp(vec2<f32>(_e532, (0.5f - (_e533 * 0.41666666f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e538 = piece_f((&param_57));
param_58 = -0.08f;
param_59 = 0.02f;
let _e539 = (*x_3);
param_60 = _e539;
let _e540 = lsS_f((&param_58), (&param_59), (&param_60));
param_61 = 1.08f;
param_62 = 0.98f;
let _e542 = (*x_3);
param_63 = _e542;
let _e543 = lsS_f((&param_61), (&param_62), (&param_63));
let _e544 = ((_e538 * _e540) * _e543);
pc = _e544;
let _e547 = pc[3u];
lsHue = (_e544.xyz / vec3(max(_e547, 0.03f)));
let _e551 = (*uv_2);
param_64 = ((_e551 * 2.2f) + vec2<f32>(31f, 31f));
let _e554 = noise_f((&param_64));
let _e555 = (*uv_2);
param_65 = ((_e555 * 5f) + vec2<f32>(13f, 13f));
let _e558 = noise_f((&param_65));
let _e559 = pc[3u];
let _e562 = (*x_3);
let _e565 = given.uTravel;
let _e568 = (*th);
let _e572 = (((_e562 * 1.35f) - (_e565 * 0.045f)) + (0.1f * sin((_e568 * 2f))));
param_66 = abs(((fract(_e572) * 2f) - 1f));
let _e577 = band_f((&param_66));
param_67 = -0.9f;
param_68 = -0.2f;
let _e584 = (*th);
param_69 = _e584;
let _e585 = lsS_f((&param_67), (&param_68), (&param_69));
let _e586 = ((_e577 * (0.5f + (0.5f * cos((_e572 * 25.132742f))))) * _e585);
let _e587 = (*x_3);
let _e589 = given.uLoop;
param_70 = ((_e587 - _e589) * 7f);
let _e592 = lsSq_f((&param_70));
let _e598 = (*far);
let _e600 = given.uHits;
let _e601 = (1f - _e600);
let _e603 = (_e598 - (1.35f * _e601));
let _e610 = given.uOwn[3i];
let _e616 = (_e600 * exp((((-(_e603) * _e603) * mix(80f, 18f, _e601)) * (1f - (0.8f * max(_e610, 0f))))));
let _e617 = (*coat);
let _e622 = (*coat);
let _e628 = lsE;
let _e630 = given.uDrone;
let _e632 = (*coat);
let _e637 = given.uPhrase;
let _e639 = (*coat);
let _e645 = given.uPad;
let _e647 = (*coat);
let _e654 = pc[3u];
let _e655 = lsE;
let _e663 = given.uOwn[1i];
param_71 = 0.1f;
param_72 = -1.1f;
let _e668 = (*th);
param_73 = _e668;
let _e669 = lsS_f((&param_71), (&param_72), (&param_73));
let _e671 = (*coat);
let _e677 = (((vec3<f32>((0.1f + (0.4f * _e617)), ((0.18f + (0.24f * _e554)) + (0.1f * _e622)), (0.24f + (0.3f * _e558))) + (vec3<f32>((((0.3f * _e630) * _e632) + (0.45f * _e586)), (((0.4f * _e637) * (1f - _e639)) + (0.2f * _e586)), ((0.42f * _e645) * (0.4f + (0.6f * _e647)))) * _e628)) + (((vec3<f32>(0.4f, 0.38f, 0.34f) * (_e654 * _e655)) + vec3(((exp(-(_e592)) * sin((3.1415927f * _e589))) * 0.12f))) + (vec3<f32>(1f, 0.75f, 0.6f) * (0.4f * _e663)))) * (mix(1f, 0.5f, _e669) * mix(1f, (0.12f + (1.15f * _e671)), abs(_e610))));
let _e680 = given.uOwn[6i];
phi_5540_ = _e677;
if (_e680 > 0f) {
phi_5540_ = (_e677 - vec3((0.12f * max(_e680, 0f))));
}
let _e687 = phi_5540_;
let _e689 = lsShut;
let _e692 = ((max(_e687, vec3<f32>(0f, 0f, 0f)) * _e689) + (vec3<f32>(1.1f, 0.7f, 0.2f) * _e616));
lsTone = _e692;
let _e694 = (*th);
let _e697 = (*x_3);
let _e701 = given.uTime;
let _e703 = (*x_3);
let _e709 = (*uv_2);
param_74 = (_e709 * vec2<f32>(30f, 22f));
let _e711 = noise_f((&param_74));
param_75 = 0.52f;
param_76 = 0.8f;
param_77 = _e711;
let _e712 = lsS_f((&param_75), (&param_76), (&param_77));
param_78 = 0.35f;
param_79 = 0.1f;
let _e713 = (*blur_1);
param_80 = _e713;
let _e714 = lsS_f((&param_78), (&param_79), (&param_80));
let _e715 = (_e712 * _e714);
param_81 = ((((_e558 * 0.7f) + (0.5f * _e694)) + (0.3f * _e697)) + (0.2f * sin(((_e701 * 0.05f) + (_e703 * 3f)))));
param_82 = vec3<f32>(0.44f, 0.58f, 0.56f);
param_83 = vec3<f32>(0.2f, 0.16f, 0.16f);
param_84 = vec3<f32>(1f, 1f, 1f);
param_85 = vec3<f32>(0.55f, 0.36f, 0.2f);
let _e716 = pal_f((&param_81), (&param_82), (&param_83), (&param_84), (&param_85));
let _e723 = given.uVar;
let _e727 = given.uTexture;
let _e729 = lsE;
let _e733 = given.uHigh;
let _e738 = given.uCue;
let _e743 = (*uv_2);
let _e744 = (*f_1);
param_86 = (mix(vec3<f32>(0.7f, 0.71f, 0.62f), _e716, vec3((0.46f + (0.3f * _e715)))) + (((vec3<f32>(0.03f, 0.26f, 0.24f) * _e715) * ((0.25f + (((1.8f + (2.2f * _e723)) * _e727) * _e729)) + (0.3f * _e733))) + vec3((_e738 * 0.12f))));
param_87 = (_e743 * _e744);
param_88 = _e692;
let _e746 = (*blur_1);
param_89 = _e746;
param_90 = clamp((_e559 * 1.4f), 0f, 1f);
let _e747 = lsDots_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
let _e751 = (*uv_2);
let _e753 = ((_e751 * 2.3f) + vec2<f32>(0.4f, 0.4f));
param_91 = (floor(_e753) + vec2<f32>(40f, 40f));
let _e756 = hash22_f((&param_91));
gh = _e756;
let _e758 = given.uKeys;
let _e760 = gh[1u];
param_92 = 0f;
param_93 = 1f;
param_94 = (_e758 * (0.5f + _e760));
let _e763 = lsS_f((&param_92), (&param_93), (&param_94));
let _e766 = gh[0u];
let _e768 = ((0.33f * _e763) * step(0.35f, _e766));
let _e769 = (*blur_1);
let _e770 = (*f_1);
let _e773 = (((_e769 / _e770) * 2.3f) + 0.015f);
let _e775 = lsPig[1i];
param_95 = (_e768 + _e773);
param_96 = (_e768 - _e773);
param_97 = length(((fract(_e753) - vec2<f32>(0.5f, 0.5f)) - ((_e756 - vec2<f32>(0.5f, 0.5f)) * 0.26f)));
let _e786 = lsS_f((&param_95), (&param_96), (&param_97));
return ((_e747 * (1f - (0.4f * _e616))) * mix(vec3<f32>(1f, 1f, 1f), (_e775 * 0.75f), vec3((step(0.001f, _e768) * _e786))));
}
fn lsCoat_f(u: ptr<function, vec2<f32>>, lean: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
let _e496 = (*u);
let _e499 = given.uTime;
param_98 = ((_e496 * 1.1f) + (vec2<f32>(sin((_e499 * 0.021f)), cos((_e499 * 0.017f))) * 0.4f));
let _e507 = noise_f((&param_98));
let _e508 = (*u);
param_99 = ((_e508 * 2.7f) + vec2<f32>(9f, 9f));
let _e511 = noise_f((&param_99));
let _e514 = given.uOwn[3i];
let _e521 = given.uDrone;
let _e524 = (*lean);
let _e534 = given.uPad;
let _e538 = given.uPhrase;
let _e541 = (*lean);
let _e551 = given.uTexture;
let _e556 = (*soft);
let _e559 = (*soft);
param_100 = (0.33f - (0.3f * _e556));
param_101 = (0.67f + (0.3f * _e559));
param_102 = mix(((_e507 * 0.6f) + (_e511 * 0.4f)), _e511, clamp(-(_e514), 0f, 1f));
let _e568 = lsS_f((&param_100), (&param_101), (&param_102));
let _e569 = (*soft);
let _e571 = (*soft);
let _e574 = (*u)[0u];
let _e579 = (*u)[1u];
param_103 = (-0.35f - _e569);
param_104 = (0.55f + _e571);
param_105 = sin(((((_e574 * 5.2f) + (3.6f * _e507)) + (1.2f * sin(((_e579 * 1.4f) + 0.5f)))) - (0.2f * sin((_e499 * 0.1f)))));
let _e590 = lsS_f((&param_103), (&param_104), (&param_105));
let _e591 = (*u)[0u];
let _e594 = (*u)[1u];
param_106 = -0.3f;
param_107 = 0.3f;
param_108 = (sin((_e591 * 4.4f)) * sin((_e594 * 4.4f)));
let _e598 = lsS_f((&param_106), (&param_107), (&param_108));
return clamp((max((clamp(((((0.62f + (0.3f * sin(((_e499 * 0.023f) + 4f)))) + (0.4f * _e521)) - _e524) - (1.2f * _e514)), 0f, 1f) * _e568), (clamp((((((0.3f + (0.35f * sin((_e499 * 0.037f)))) + (0.4f * _e534)) + (0.3f * _e538)) + _e541) + _e514), 0f, 1f) * _e590)) + ((0.2f * clamp(((0.3f + (0.6f * sin(((_e499 * 0.029f) + 2f)))) + (0.7f * _e551)), 0f, 1f)) * (_e598 - 0.5f))), 0f, 1f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e483 = (*n);
return fract((sin((_e483 * 127.1f)) * 43758.547f));
}
fn lsBody_f(x_4: ptr<function, f32>) -> vec2<f32> {
var param_109: f32;
var param_110: f32;
var param_111: f32;
let _e486 = (*x_4);
let _e489 = clamp(((_e486 + 0.46f) * 1.7857143f), 0f, 1f);
let _e490 = (*x_4);
let _e493 = clamp(((_e490 - 0.1f) * 4.6511626f), 0f, 1f);
let _e507 = (*x_4);
param_109 = 0.06f;
param_110 = 0.13f;
let _e512 = (*x_4);
param_111 = _e512;
let _e513 = lsS_f((&param_109), (&param_110), (&param_111));
return vec2<f32>((0.012f * sin(((_e507 * 3f) + 1f))), mix(((0.162f * pow(_e489, 0.6f)) * (1.16f - ((0.38f * _e489) * _e489))), (0.094f * sqrt((1f - ((((0.96f * _e493) * _e493) * _e493) * _e493)))), _e513));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e483 = (*a_2);
let _e484 = cos(_e483);
let _e485 = (*a_2);
let _e486 = sin(_e485);
return mat2x2<f32>(vec2<f32>(_e484, -(_e486)), vec2<f32>(_e486, _e484));
}
fn lsNet_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_112: vec2<f32>;
var param_113: vec2<f32>;
let _e485 = (*q_1);
let _e487 = given.uTime;
param_112 = (_e485 + (vec2<f32>(0.1f, 0.08f) * _e487));
let _e490 = noise_f((&param_112));
let _e491 = (*q_1);
param_113 = (((_e491 * 1.7f) - (vec2<f32>(0.07f, -0.09f) * _e487)) + vec2<f32>(5f, 5f));
let _e496 = noise_f((&param_113));
let _e501 = clamp((1f - (abs((_e490 - _e496)) * 2.2f)), 0f, 1f);
return ((_e501 * _e501) * _e501);
}
fn smin_f(a_3: ptr<function, f32>, b_2: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e485 = (*b_2);
let _e486 = (*a_3);
let _e489 = (*k_1);
let _e492 = clamp((0.5f + ((0.5f * (_e485 - _e486)) / _e489)), 0f, 1f);
let _e493 = (*b_2);
let _e494 = (*a_3);
let _e496 = (*k_1);
return (mix(_e493, _e494, _e492) - ((_e496 * _e492) * (1f - _e492)));
}
fn lsStones_f(g: ptr<function, vec2<f32>>) -> vec4<f32> {
var hb: vec2<f32>;
var h_2: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var phi_5560_: vec2<f32>;
var phi_5559_: f32;
var phi_5558_: f32;
var phi_5557_: i32;
var phi_5564_: vec2<f32>;
var phi_5563_: f32;
var phi_5562_: f32;
var local_2: f32;
var local_3: f32;
var local_4: vec2<f32>;
var local_5: vec2<f32>;
var local_6: vec2<f32>;
var local_7: f32;
var local_8: f32;
let _e489 = (*g);
let _e490 = floor(_e489);
let _e491 = (*g);
hb = vec2<f32>(0f, 0f);
phi_5560_ = vec2<f32>(0f, 0f);
phi_5559_ = 9f;
phi_5558_ = 9f;
phi_5557_ = 0i;
loop {
let _e494 = phi_5560_;
let _e496 = phi_5559_;
let _e498 = phi_5558_;
let _e500 = phi_5557_;
local_2 = _e498;
local_3 = _e496;
local_4 = _e494;
local_5 = _e494;
if (_e500 < 9i) {
let _e512 = vec2<f32>(f32((_e500 - (i32(floor((f32(_e500) / f32(3i)))) * 3i))), f32((_e500 / 3i)));
param_114 = (_e490 + (_e512 - vec2<f32>(1f, 1f)));
let _e515 = hash22_f((&param_114));
h_2 = _e515;
let _e520 = (((_e512 + vec2<f32>(-0.5f, -0.5f)) + ((_e515 - vec2<f32>(0.5f, 0.5f)) * 0.62f)) - (_e491 - _e490));
let _e523 = h_2[1u];
let _e526 = (dot(_e520, _e520) * (0.62f + (0.85f * _e523)));
if (_e526 < _e498) {
hb = _e515;
phi_5564_ = _e520;
phi_5563_ = _e498;
phi_5562_ = _e526;
} else {
phi_5564_ = _e494;
phi_5563_ = min(_e496, _e526);
phi_5562_ = _e498;
}
let _e530 = phi_5564_;
let _e532 = phi_5563_;
let _e534 = phi_5562_;
local_6 = _e530;
local_7 = _e532;
local_8 = _e534;
continue;
} else {
break;
}
continuing {
let _e558 = local_6;
phi_5560_ = _e558;
let _e561 = local_7;
phi_5559_ = _e561;
let _e564 = local_8;
phi_5558_ = _e564;
phi_5557_ = (_e500 + 1i);
}
}
let _e537 = local_2;
let _e538 = sqrt(_e537);
let _e540 = local_3;
param_115 = ((sqrt(_e540) - _e538) * 0.9f);
param_116 = ((0.6f - _e538) * 1.1f);
param_117 = 0.12f;
let _e546 = smin_f((&param_115), (&param_116), (&param_117));
let _e548 = hb[0u];
let _e550 = local_4;
let _e553 = local_5;
return vec4<f32>(_e546, _e550.x, _e553.y, _e548);
}
fn lsWater_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_118: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var phi_5523_: vec3<f32>;
var phi_5524_: vec3<f32>;
let _e491 = given.uOwn[0i];
let _e493 = vec3(clamp(_e491, 0f, 1f));
let _e497 = vec3(clamp(-(_e491), 0f, 1f));
let _e502 = (*p_4)[0u];
let _e505 = (*p_4)[1u];
let _e509 = given.uTime;
param_118 = vec2<f32>((((_e502 * 3f) + (_e505 * 1.4f)) + (0.5f * sin((_e509 * 0.03f)))), (2f + (_e509 * 0.04f)));
let _e517 = noise_f((&param_118));
let _e518 = (*p_4)[1u];
let _e522 = (*p_4)[0u];
param_119 = -0.5f;
param_120 = 0.6f;
param_121 = ((_e518 + (0.5f * (_e517 - 0.5f))) - (0.35f * _e522));
let _e525 = lsS_f((&param_119), (&param_120), (&param_121));
let _e529 = given.uLevel;
let _e532 = (mix(mix(mix(vec3<f32>(0.002f, 0.016f, 0.022f), vec3<f32>(0.06f, 0.26f, 0.27f), _e493), vec3<f32>(0.002f, 0.005f, 0.012f), _e497), mix(mix(vec3<f32>(0.05f, 0.19f, 0.17f), vec3<f32>(0.4f, 0.7f, 0.62f), _e493), vec3<f32>(0.014f, 0.045f, 0.07f), _e497), vec3(_e525)) * (0.85f + (0.3f * _e529)));
let _e535 = given.uOwn[6i];
phi_5523_ = _e532;
if (_e535 > 0f) {
phi_5523_ = (_e532 * (1f - (0.85f * max(_e535, 0f))));
}
let _e542 = phi_5523_;
phi_5524_ = _e542;
if (_e535 < 0f) {
let _e544 = (*p_4);
param_122 = (_e544 * vec2<f32>(90f, 260f));
let _e546 = noise_f((&param_122));
let _e549 = (*p_4);
param_123 = ((_e549 * 2.3f) + vec2<f32>(4f, 4f));
let _e552 = noise_f((&param_123));
phi_5524_ = mix(_e542, (vec3<f32>(0.92f, 0.82f, 0.64f) * ((0.94f + (0.07f * _e546)) + (0.08f * _e552))), vec3(max(-(_e535), 0f)));
}
let _e561 = phi_5524_;
return _e561;
}
fn lsGravel_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_124: f32;
var param_125: f32;
var param_126: f32;
var C: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var w: vec2<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var st: vec4<f32>;
var param_143: vec2<f32>;
var mid: vec2<f32>;
var pc_1: vec4<f32>;
var param_144: vec2<f32>;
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
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var sh: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var at: vec3<f32>;
var m: vec2<f32>;
var param_196: f32;
var b_3: vec2<f32>;
var param_197: f32;
var param_198: f32;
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
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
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
var param_230: f32;
var param_231: f32;
var param_232: f32;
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
var param_243: vec3<f32>;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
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
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var phi_5565_: vec3<f32>;
var phi_5566_: vec3<f32>;
var phi_5567_: vec3<f32>;
var phi_5576_: vec3<f32>;
var phi_5571_: i32;
var phi_5572_: i32;
var phi_5581_: i32;
var phi_5583_: vec3<f32>;
var phi_5584_: vec3<f32>;
var phi_5617_: f32;
var phi_5592_: f32;
var phi_5590_: vec2<f32>;
var phi_4030_: bool;
var phi_5596_: f32;
var phi_5595_: f32;
var phi_5594_: i32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var phi_5597_: f32;
var local_12: f32;
var local_13: f32;
var phi_5607_: vec3<f32>;
var phi_5608_: vec3<f32>;
var phi_5642_: vec3<f32>;
var phi_5641_: vec3<f32>;
var phi_5631_: vec3<f32>;
var phi_5632_: vec3<f32>;
var phi_5655_: vec3<f32>;
var phi_5574_: vec3<f32>;
var phi_5573_: i32;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: f32;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
let _e653 = given.uRes[0u];
let _e656 = given.uRes[1u];
let _e657 = (_e653 / _e656);
let _e660 = given.uOwn[7i];
let _e662 = max(-(_e660), 0f);
let _e663 = (0.72f * _e662);
let _e664 = (0.36f - _e663);
param_124 = 0.5f;
param_125 = 1.5f;
param_126 = _e657;
let _e665 = lsS_f((&param_124), (&param_125), (&param_126));
let _e667 = (1f - _e662);
let _e670 = given.uTime;
let _e676 = max(_e660, 0f);
let _e680 = (vec2<f32>(((-0.1f * _e665) * _e667), (0.055f + (0.01f * sin((_e670 * 0.23f))))) + ((vec2<f32>(0.12f, -0.12f) * _e676) + (vec2<f32>(-0.04f, -0.07f) * _e662)));
C = _e680;
let _e685 = given.uOwn[4i];
let _e690 = (((1.24f - (0.3f * _e676)) * exp2((0.5f * _e685))) * mix(0.5f, 1f, _e665));
let _e692 = (*p_5)[0u];
let _e695 = (*p_5)[1u];
param_127 = vec2<f32>((_e692 * 0.6f), ((_e695 * 1.2f) - 0.1f));
let _e699 = lsWater_f((&param_127));
let _e701 = (*p_5)[1u];
let _e704 = (*p_5)[0u];
param_128 = vec2<f32>(((_e704 * 3.2f) + 4f), 1f);
let _e708 = noise_f((&param_128));
param_129 = 0.03f;
param_130 = -0.02f;
param_131 = (((_e701 - _e664) - 0.02f) - (0.13f * _e708));
let _e711 = lsS_f((&param_129), (&param_130), (&param_131));
let _e715 = lsSun;
let _e717 = (*p_5)[0u];
let _e719 = (*p_5)[1u];
param_132 = vec2<f32>((((_e717 * 4f) + (_e719 * 2f)) + (0.4f * sin((_e670 * 0.04f)))), (_e670 * 0.05f));
let _e728 = noise_f((&param_132));
param_133 = 0.3f;
param_134 = 0.9f;
param_135 = _e728;
let _e729 = lsS_f((&param_133), (&param_134), (&param_135));
param_136 = -0.2f;
param_137 = 0.5f;
let _e731 = (*p_5)[1u];
param_138 = _e731;
let _e732 = lsS_f((&param_136), (&param_137), (&param_138));
let _e734 = (((_e699 * vec3<f32>(0.6f, 0.78f, 0.55f)) * (1f - (0.45f * _e711))) + (((_e715 * vec3<f32>(0.05f, 0.09f, 0.07f)) * _e729) * _e732));
let _e735 = (*p_5)[1u];
let _e737 = max((_e664 - _e735), 0.012f);
let _e738 = (0.36f / _e737);
let _e744 = given.uOwn[0i];
let _e749 = given.uSpace;
let _e753 = exp(((-(max((_e738 - 0.5f), 0f)) * mix(0.5f, 0.22f, clamp(_e744, 0f, 1f))) * (0.7f + (0.6f * _e749))));
let _e755 = (*p_5)[0u];
let _e760 = given.uTravel;
let _e762 = vec2<f32>((_e760 * 0.004f), 0f);
let _e763 = (vec2<f32>((_e755 * _e738), (0.21600002f / _e737)) + _e762);
w = _e763;
param_139 = ((_e763 * 1.1f) + vec2<f32>(3f, 3f));
let _e766 = noise_f((&param_139));
let _e768 = (*p_5)[0u];
let _e773 = given.uOwn[1i];
param_140 = -0.12f;
param_141 = 0.2f;
param_142 = (((_e766 - 0.62f) + (0.4f * _e768)) - (0.8f * _e773));
let _e776 = lsS_f((&param_140), (&param_141), (&param_142));
let _e779 = given.uOwn[2i];
let _e782 = (15f * exp2((-0.5f * _e779)));
let _e784 = ((_e738 / _e656) * _e782);
let _e785 = (_e763 * _e782);
param_143 = _e785;
let _e786 = lsStones_f((&param_143));
st = _e786;
mid = ((_e763 + (_e786.yz / vec2(_e782))) - _e762);
let _e793 = mid[1u];
mid[1u] = max((_e793 * 1.6666666f), 0.2f);
let _e797 = mid[0u];
let _e798 = mid[1u];
let _e802 = mid[1u];
param_144 = vec2<f32>((((_e797 / _e798) * 0.625f) + 0.5f), (0.41860464f / _e802));
let _e806 = piece_f((&param_144));
pc_1 = _e806;
let _e808 = st[3u];
let _e810 = fract((_e808 * 17.3f));
let _e811 = st[3u];
let _e813 = fract((_e811 * 91.7f));
param_145 = 0f;
param_146 = 0.3f;
let _e815 = st[0u];
param_147 = _e815;
let _e816 = lsS_f((&param_145), (&param_146), (&param_147));
param_148 = 0.2f;
param_149 = 0.6f;
param_150 = _e810;
let _e817 = lsS_f((&param_148), (&param_149), (&param_150));
param_151 = 0.5f;
param_152 = 0.8f;
param_153 = _e813;
let _e820 = lsS_f((&param_151), (&param_152), (&param_153));
let _e823 = st[3u];
let _e834 = st[3u];
param_154 = ((_e785 * 4f) + vec2((_e834 * 30f)));
let _e838 = noise_f((&param_154));
param_155 = (_e785 * 19f);
let _e842 = noise_f((&param_155));
let _e844 = (1f + _e784);
let _e847 = ((mix(mix(mix(mix(vec3<f32>(0.17f, 0.16f, 0.14f), vec3<f32>(0.4f, 0.3f, 0.2f), vec3(_e817)), vec3<f32>(0.15f, 0.2f, 0.22f), vec3(_e820)), vec3<f32>(0.7f, 0.66f, 0.56f), vec3(step(0.84f, _e823))), vec3<f32>(0.34f, 0.14f, 0.08f), vec3(step(0.88f, _e813))) * (0.4f + (0.9f * _e810))) * ((0.6f + (0.5f * _e838)) + ((0.4f * _e842) / _e844)));
let _e848 = _e806.xyz;
let _e851 = pc_1[3u];
let _e859 = pc_1[3u];
let _e864 = mix(_e847, ((_e847 * (vec3<f32>(0.4f, 0.4f, 0.4f) + ((_e848 * 2.6f) / vec3(max(_e851, 0.03f))))) + (_e848 * 0.06f)), vec3((clamp((_e859 * 1.5f), 0f, 1f) * 0.55f)));
let _e866 = lsPig[1i];
let _e872 = given.uOwn[5i];
let _e873 = abs(_e872);
let _e880 = st[2u];
let _e884 = st[1u];
let _e891 = (_e784 * 2f);
param_156 = (_e785 * 7f);
let _e898 = noise_f((&param_156));
param_157 = -0.01f;
param_158 = (0.05f + _e784);
let _e902 = st[0u];
param_159 = _e902;
let _e903 = lsS_f((&param_157), (&param_158), (&param_159));
let _e907 = w[1u];
param_160 = (_e763 * vec2<f32>(3f, 2.4f));
let _e910 = noise_f((&param_160));
let _e914 = w[0u];
let _e922 = given.uOwn[3i];
param_161 = (_e763 * vec2<f32>(190f, 320f));
let _e928 = noise_f((&param_161));
let _e936 = st[0u];
let _e942 = (((_e776 * 1.35f) - 0.06f) - (clamp((_e936 * 2f), 0f, 1f) * (0.75f + (0.25f * _e810))));
param_162 = 0.25f;
param_163 = 0f;
param_164 = _e942;
let _e943 = lsS_f((&param_162), (&param_163), (&param_164));
let _e945 = st[0u];
param_165 = 0.05f;
param_166 = 0.3f;
param_167 = (_e945 + 0.2f);
let _e947 = lsS_f((&param_165), (&param_166), (&param_167));
param_168 = -0.03f;
param_169 = 0.03f;
param_170 = _e942;
let _e951 = lsS_f((&param_168), (&param_169), (&param_170));
let _e953 = mix(mix((vec3<f32>(0.1f, 0.085f, 0.06f) * (0.3f + _e898)), mix((mix(_e864, ((_e866 * dot(_e864, vec3<f32>(0.9f, 0.9f, 0.9f))) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3((0.45f * _e873))) * (0.1f + (1.1f * clamp((((0.15f + (0.8f * _e816)) - (1.1f * _e880)) + (0.5f * _e884)), 0f, 1f)))), vec3<f32>(0.19f, 0.175f, 0.15f), vec3((clamp((_e891 - 0.15f), 0f, 1f) * 0.8f))), vec3(_e903)), ((vec3<f32>(0.58f, 0.5f, 0.36f) * ((0.74f + ((0.15f + (0.15f * _e922)) * (sin((((_e907 * 50f) + (5f * _e910)) + (_e914 * 5f))) / (1f + _e891)))) + ((0.3f * (_e928 - 0.5f)) / _e844))) * (1f - ((0.4f * _e943) * _e947))), vec3(_e951));
let _e954 = (*p_5);
let _e956 = C[0u];
sh = ((_e954 - vec2<f32>((_e956 - (0.05f * _e690)), (-0.25f - (0.14f * (_e690 - 1f))))) / vec2(_e690));
param_171 = (_e763 * vec2<f32>(3f, 4f));
let _e967 = lsNet_f((&param_171));
let _e970 = sh[0u];
let _e973 = sh[1u];
let _e974 = sh[0u];
param_172 = 1.3f;
param_173 = 0.3f;
param_174 = length(vec2<f32>((_e970 * 2.2222223f), (_e973 / (0.075f - (0.05f * _e974)))));
let _e980 = lsS_f((&param_172), (&param_173), (&param_174));
let _e981 = (_e980 * _e667);
let _e984 = given.uOwn[6i];
let _e985 = (_e984 > 0f);
phi_5565_ = _e953;
if _e985 {
let _e990 = given.uEnergy;
phi_5565_ = (_e953 + (((_e848 * 0.12f) * max(_e984, 0f)) * (0.3f + _e990)));
}
let _e995 = phi_5565_;
let _e996 = (_e984 < 0f);
phi_5566_ = _e995;
if _e996 {
let _e998 = st[0u];
param_175 = (0.06f + _e784);
param_176 = 0f;
param_177 = abs((_e998 - 0.02f));
let _e1001 = lsS_f((&param_175), (&param_176), (&param_177));
param_178 = 1.6f;
param_179 = 0.6f;
param_180 = _e738;
let _e1004 = lsS_f((&param_178), (&param_179), (&param_180));
phi_5566_ = mix(_e995, mix(vec3<f32>(0.95f, 0.85f, 0.68f), vec3<f32>(0.2f, 0.15f, 0.12f), vec3((((_e1001 * (1f - _e776)) * _e1004) + (0.35f * _e981)))), vec3(max(-(_e984), 0f)));
}
let _e1015 = phi_5566_;
let _e1016 = lsSun;
let _e1019 = given.uLevel;
let _e1020 = (0.5f * _e1019);
let _e1029 = (*p_5);
param_181 = 1.35f;
param_182 = 0.2f;
param_183 = length(((_e1029 * vec2<f32>(0.8f, 1.3f)) - vec2<f32>(0.05f, -0.05f)));
let _e1033 = lsS_f((&param_181), (&param_182), (&param_183));
let _e1035 = (_e1015 * ((((_e1016 * (0.46f + ((0.8f * (_e967 * _e753)) * (0.6f + _e1020)))) * (1f - (0.88f * _e981))) * vec3<f32>(0.82f, 1f, 0.88f)) * _e1033));
phi_5567_ = _e1035;
if _e996 {
let _e1037 = st[0u];
param_184 = (0.06f + _e784);
param_185 = 0f;
param_186 = abs((_e1037 - 0.02f));
let _e1040 = lsS_f((&param_184), (&param_185), (&param_186));
param_187 = 2.2f;
param_188 = 0.6f;
param_189 = _e738;
let _e1043 = lsS_f((&param_187), (&param_188), (&param_189));
let _e1047 = (*p_5)[0u];
let _e1048 = (*p_5)[1u];
param_190 = 0.3f;
param_191 = 0.7f;
param_192 = (abs((fract(((_e1047 + (_e1048 * 2f)) * 70f)) - 0.5f)) * 2f);
let _e1056 = lsS_f((&param_190), (&param_191), (&param_192));
phi_5567_ = mix(_e1035, mix(vec3<f32>(0.92f, 0.82f, 0.64f), vec3<f32>(0.2f, 0.15f, 0.12f), vec3(clamp(((((_e1040 * (1f - _e776)) * _e1043) * 0.7f) + ((0.45f * _e981) * _e1056)), 0f, 1f))), vec3(max(-(_e984), 0f)));
}
let _e1067 = phi_5567_;
param_193 = (0.24000001f - _e663);
param_194 = (0.35000002f - _e663);
let _e1070 = (*p_5)[1u];
param_195 = _e1070;
let _e1071 = lsS_f((&param_193), (&param_194), (&param_195));
phi_5576_ = mix(_e1067, _e734, vec3(max((1f - _e753), _e1071)));
phi_5571_ = 0i;
loop {
let _e1076 = phi_5576_;
let _e1078 = phi_5571_;
local_18 = _e1076;
let _e1079 = (_e660 > 0f);
if _e1079 {
phi_5572_ = (1i + i32(((4f * _e660) + 0.5f)));
} else {
phi_5572_ = 1i;
}
let _e1085 = phi_5572_;
if (_e1078 < _e1085) {
if _e1079 {
phi_5581_ = (1i + i32(((4f * _e660) + 0.5f)));
} else {
phi_5581_ = 1i;
}
let _e1092 = phi_5581_;
phi_5617_ = 0f;
phi_5592_ = _e690;
phi_5590_ = _e680;
if (_e1078 < (_e1092 - 1i)) {
if (_e1078 == 0i) {
phi_5584_ = vec3<f32>(-0.5f, 0.235f, 0.34f);
} else {
if (_e1078 == 1i) {
phi_5583_ = vec3<f32>(0.22f, 0.245f, 0.42f);
} else {
phi_5583_ = select(vec3<f32>(0.52f, 0.09f, 0.6f), vec3<f32>(-0.62f, 0.05f, 0.52f), vec3((_e1078 == 2i)));
}
let _e1101 = phi_5583_;
phi_5584_ = _e1101;
}
let _e1103 = phi_5584_;
at = _e1103;
let _e1109 = at[0u];
let _e1114 = at[0u];
let _e1122 = at[2u];
phi_5617_ = (0.66f - (0.14f * f32(_e1078)));
phi_5592_ = (_e690 * _e1122);
phi_5590_ = ((_e1103.xy * vec2<f32>(_e665, 1f)) + (vec2<f32>(sin(((_e670 * 0.07f) + (_e1109 * 9f))), sin(((_e670 * 0.2f) + (_e1114 * 5f)))) * 0.012f));
}
let _e1128 = phi_5617_;
let _e1130 = phi_5592_;
let _e1132 = phi_5590_;
let _e1133 = (*p_5);
m = ((mat2x2<f32>(vec2<f32>(0.9968f, -0.08f), vec2<f32>(0.08f, 0.9968f)) * (_e1133 - _e1132)) / vec2(_e1130));
if (_e660 < 0f) {
param_196 = ((1.15f * _e662) + ((0.04f * sin((_e670 * 0.11f))) * _e662));
let _e1145 = rot_f((&param_196));
let _e1146 = m;
m = (_e1145 * _e1146);
}
let _e1148 = lsPx;
let _e1149 = (_e1148 / _e1130);
let _e1151 = m[0u];
let _e1153 = (abs(_e1151) < 0.62f);
phi_4030_ = _e1153;
if _e1153 {
let _e1155 = m[1u];
phi_4030_ = (abs(_e1155) < 0.36f);
}
let _e1159 = phi_4030_;
phi_5655_ = _e1076;
if _e1159 {
let _e1160 = m[0u];
param_197 = _e1160;
let _e1161 = lsBody_f((&param_197));
b_3 = _e1161;
let _e1163 = b_3[1u];
let _e1164 = max(_e1163, 0.001f);
let _e1166 = m[1u];
let _e1168 = b_3[0u];
let _e1169 = (_e1166 - _e1168);
let _e1172 = asin(clamp((_e1169 / _e1164), -1f, 1f));
let _e1174 = max(cos(_e1172), 0.12f);
let _e1179 = (abs(_e1169) - _e1164);
param_198 = (_e1149 * 1.3f);
param_199 = (_e1149 * -1.3f);
param_200 = _e1179;
let _e1180 = lsS_f((&param_198), (&param_199), (&param_200));
param_201 = -0.46f;
param_202 = -0.45f;
let _e1181 = m[0u];
param_203 = _e1181;
let _e1182 = lsS_f((&param_201), (&param_202), (&param_203));
param_204 = 0.306f;
param_205 = 0.314f;
let _e1184 = m[0u];
param_206 = _e1184;
let _e1185 = lsS_f((&param_204), (&param_205), (&param_206));
let _e1187 = ((_e1180 * _e1182) * (1f - _e1185));
phi_5596_ = 0f;
phi_5595_ = 0f;
phi_5594_ = 4i;
loop {
let _e1189 = phi_5596_;
let _e1191 = phi_5595_;
let _e1193 = phi_5594_;
local_9 = _e1191;
local_10 = _e1189;
local_11 = _e1191;
local_12 = _e1189;
local_13 = _e1189;
if (_e1193 >= 0i) {
let _e1195 = f32(_e1193);
let _e1196 = m[0u];
param_207 = _e1195;
let _e1200 = hash11_f((&param_207));
let _e1204 = clamp(((_e1196 - 0.2f) / ((0.33f - (0.02f * _e1195)) - (0.03f * _e1200))), 0f, 1f);
let _e1205 = (_e1204 * _e1204);
let _e1221 = (((0.046f - ((0.03f * _e1195) * (1f - (0.7f * _e1204)))) - (0.09f * _e1205)) + ((0.012f * sin((((_e1204 * 5f) - (_e670 * 0.35f)) + (_e1195 * 1.7f)))) * _e1205));
let _e1227 = ((0.03f * sqrt((1f - _e1204))) * (1f - (0.45f * _e1204)));
let _e1228 = m[1u];
param_208 = _e1149;
param_209 = -(_e1149);
param_210 = (abs((_e1228 - _e1221)) - _e1227);
let _e1232 = lsS_f((&param_208), (&param_209), (&param_210));
param_211 = 0.26f;
param_212 = 0.28f;
let _e1233 = m[0u];
param_213 = _e1233;
let _e1234 = lsS_f((&param_211), (&param_212), (&param_213));
let _e1237 = ((_e1232 * _e1234) * step(_e1204, 0.999f));
let _e1238 = m[1u];
local_16 = mix(_e1189, (clamp(((_e1238 - _e1221) / max(_e1227, 0.0005f)), -1f, 1f) - (0.15f * _e1195)), _e1237);
local_17 = max(_e1191, _e1237);
continue;
} else {
break;
}
continuing {
let _e1654 = local_16;
phi_5596_ = _e1654;
let _e1657 = local_17;
phi_5595_ = _e1657;
phi_5594_ = (_e1193 - 1i);
}
}
let _e1249 = local_9;
let _e1250 = max(_e1187, _e1249);
let _e1252 = local_10;
let _e1257 = local_11;
phi_5597_ = mix((_e1252 * 0.6f), _e1172, _e1187);
if ((_e922 != 0f) && (_e1257 == 0f)) {
phi_5597_ = _e1172;
}
let _e1261 = phi_5597_;
phi_5641_ = _e1076;
if (_e1250 > 0f) {
let _e1263 = m[0u];
let _e1269 = (18f * exp2((-0.6f * _e779)));
let _e1270 = m;
let _e1276 = clamp((0.42f + (0.62f * sin(_e1261))), 0f, 1f);
let _e1277 = m[0u];
param_214 = vec2<f32>((_e1277 * 9f), (_e1261 * 1.6f));
let _e1281 = lsNet_f((&param_214));
let _e1282 = m[0u];
let _e1285 = m[0u];
param_215 = vec2<f32>((_e1285 * 9f), (_e1261 * 1.4f));
param_216 = 0.15f;
param_217 = 0f;
let _e1289 = lsCoat_f((&param_215), (&param_216), (&param_217));
param_218 = vec2<f32>((_e1263 * 5f), (_e1261 * 0.8f));
param_219 = _e1261;
param_220 = ((_e1282 + 0.45f) * 1.1111112f);
param_221 = _e1289;
param_222 = length((_e1270 - vec2<f32>(0.2f, 0.03f)));
param_223 = _e1269;
param_224 = (((_e1149 * _e1269) * max(5f, (0.8f / (_e1164 * _e1174)))) * 0.9f);
let _e1296 = lsSkin_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
let _e1297 = lsSun;
let _e1306 = lsDay;
let _e1313 = m[0u];
let _e1320 = (((_e1313 - 0.085f) - (0.02f * cos((_e1172 * 1.4f)))) - (0.02f * _e1172));
param_225 = 0.004f;
param_226 = -0.004f;
param_227 = _e1320;
let _e1321 = lsS_f((&param_225), (&param_226), (&param_227));
param_228 = -0.004f;
param_229 = 0.004f;
param_230 = _e1320;
let _e1327 = lsS_f((&param_228), (&param_229), (&param_230));
let _e1329 = max(_e1320, 0f);
let _e1340 = lsSun;
let _e1350 = (((_e1296 * (((_e1297 * (0.07f + ((_e1276 * _e1276) * (0.9f + ((0.5f * _e1281) * (0.7f + _e1020)))))) + (((vec3<f32>(0.04f, 0.08f, 0.07f) * _e1306) + (_e734 * 0.1f)) * (1f - _e1276))) * (1f + (_e1187 * (((0.4f * _e1321) * exp((min(_e1320, 0f) * 70f))) - ((0.7f * _e1327) * exp((_e1329 * -32f)))))))) * 1.25f) + (((_e1340 * pow(clamp(cos((_e1261 - 0.75f)), 0f, 1f), 26f)) * (0.05f + (0.12f * _e1281))) * _e1187));
phi_5607_ = _e1350;
if _e996 {
let _e1351 = m[0u];
let _e1352 = m[1u];
param_231 = 0.25f;
param_232 = 0.75f;
param_233 = (abs((fract(((_e1351 + (_e1352 * 0.6f)) * 95f)) - 0.5f)) * 2f);
let _e1360 = lsS_f((&param_231), (&param_232), (&param_233));
param_234 = 0.7f;
param_235 = 0.05f;
param_236 = _e1276;
let _e1364 = lsS_f((&param_234), (&param_235), (&param_236));
let _e1370 = max(-(_e984), 0f);
param_237 = 0.006f;
param_238 = 0.003f;
param_239 = abs(_e1179);
let _e1374 = lsS_f((&param_237), (&param_238), (&param_239));
let _e1378 = local_12;
let _e1384 = local_13;
param_240 = 0.75f;
param_241 = 0.95f;
param_242 = abs((_e1384 + (0.15f * floor((0.5f - (_e1378 * 1.6666666f))))));
let _e1387 = lsS_f((&param_240), (&param_241), (&param_242));
phi_5607_ = mix(mix(_e1350, ((vec3<f32>(0.95f, 0.86f, 0.7f) * (vec3<f32>(0.14f, 0.14f, 0.14f) + (_e1296 * 1.15f))) * (1f - ((0.75f * _e1364) * _e1360))), vec3(_e1370)), vec3<f32>(0.06f, 0.045f, 0.04f), vec3(((_e1370 * max((_e1187 * _e1374), ((1f - _e1187) * _e1387))) * 0.9f)));
}
let _e1395 = phi_5607_;
phi_5608_ = _e1395;
if _e985 {
let _e1396 = lsEm;
phi_5608_ = (_e1395 + (((_e1396 * (0.35f + (0.65f * clamp(_e1174, 0f, 1f)))) * 2.4f) * max(_e984, 0f)));
}
let _e1406 = phi_5608_;
let _e1407 = vec3(_e1128);
let _e1410 = mix(_e1076, mix(_e1406, _e734, _e1407), vec3(_e1250));
let _e1411 = m;
param_243 = _e1410;
param_244 = ((mat2x2<f32>(vec2<f32>(0.98f, 0.199f), vec2<f32>(-0.199f, 0.98f)) * (_e1411 - vec2<f32>(0.195f, 0.026f))) * vec2<f32>(25f, 25f));
param_245 = (_e1149 * 27f);
param_246 = _e1281;
lsEye_f((&param_243), (&param_244), (&param_245), (&param_246));
let _e1416 = param_243;
phi_5642_ = _e1416;
if _e1079 {
phi_5642_ = mix(_e1416, _e1410, _e1407);
}
let _e1419 = phi_5642_;
phi_5641_ = _e1419;
}
let _e1421 = phi_5641_;
let _e1422 = m[0u];
let _e1425 = clamp(((_e1422 + 0.48f) * 1.6666666f), 0f, 1f);
param_247 = 0f;
param_248 = 0.14f;
param_249 = _e1425;
let _e1426 = lsS_f((&param_247), (&param_248), (&param_249));
param_250 = 0.8f;
param_251 = 1f;
param_252 = _e1425;
let _e1427 = lsS_f((&param_250), (&param_251), (&param_252));
let _e1429 = (_e1426 * (1f - _e1427));
let _e1430 = b_3[0u];
let _e1433 = m[1u];
let _e1434 = ((_e1430 - (0.5f * _e1164)) - _e1433);
let _e1435 = (_e1434 * 15.151515f);
let _e1436 = m[0u];
let _e1438 = m[0u];
let _e1444 = (((_e1436 * 47f) + (0.8f * sin((_e1438 * 13f)))) + (_e670 * 0.6f));
let _e1447 = sin((_e1444 + (_e1434 * 24.242424f)));
let _e1449 = given.uLow;
let _e1456 = (_e1429 * (0.85f + ((0.1f + (0.18f * _e1449)) * sin((_e1444 + 1.6f)))));
let _e1457 = (_e1149 * 20f);
let _e1458 = m[0u];
param_253 = _e1435;
param_254 = _e1447;
param_255 = _e1456;
param_256 = (0.5f + (0.2f * sin(((_e1458 * 300f) + (2f * _e1447)))));
let _e1465 = lsFin_f((&param_253), (&param_254), (&param_255), (&param_256));
let _e1470 = lsPig[2i];
let _e1471 = lsPig[1i];
param_257 = -0.1f;
param_258 = 0.5f;
param_259 = _e1435;
let _e1474 = lsS_f((&param_257), (&param_258), (&param_259));
let _e1477 = (((_e1465 * 0.6f) + (_e734 * 0.2f)) * mix(((_e1470 * _e1471) + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3<f32>(1f, 1f, 1f), vec3(_e1474)));
phi_5631_ = _e1477;
if _e985 {
let _e1478 = max(_e984, 0f);
let _e1484 = given.uKind[2i];
let _e1487 = given.uKind[1i];
param_260 = ((_e1456 - _e1435) * 6f);
let _e1494 = lsSq_f((&param_260));
let _e1501 = given.uTexture;
phi_5631_ = ((_e1477 * (1f - (0.7f * _e1478))) + (((mix(_e1484, _e1487, vec3(clamp(_e1435, 0f, 1f))) * _e1478) * (0.06f + (0.5f * exp(-(_e1494))))) * (0.4f + (0.8f * _e1501))));
}
let _e1507 = phi_5631_;
phi_5632_ = _e1507;
if _e996 {
param_261 = 0.1f;
param_262 = 0.03f;
param_263 = abs(((_e1456 - _e1435) - 0.05f));
let _e1511 = lsS_f((&param_261), (&param_262), (&param_263));
let _e1512 = m[0u];
param_264 = 0.6f;
param_265 = 1f;
param_266 = sin((_e1512 * 300f));
let _e1515 = lsS_f((&param_264), (&param_265), (&param_266));
phi_5632_ = mix(_e1507, mix(vec3<f32>(0.95f, 0.86f, 0.7f), vec3<f32>(0.06f, 0.045f, 0.04f), vec3((_e1511 + (0.5f * _e1515)))), vec3(max(-(_e984), 0f)));
}
let _e1525 = phi_5632_;
param_267 = 0f;
param_268 = 0.12f;
param_269 = _e1435;
let _e1528 = lsS_f((&param_267), (&param_268), (&param_269));
param_270 = (_e1456 + _e1457);
param_271 = (_e1456 - _e1457);
param_272 = _e1435;
let _e1531 = lsS_f((&param_270), (&param_271), (&param_272));
param_273 = 0f;
param_274 = 0.1f;
param_275 = _e1429;
let _e1533 = lsS_f((&param_273), (&param_274), (&param_275));
phi_5655_ = mix(_e1421, mix(_e1525, _e734, vec3(_e1128)), vec3((((_e1528 * _e1531) * _e1533) * (0.92f - ((0.6f * clamp(_e1435, 0f, 1f)) * (0.6f - (0.4f * _e1447)))))));
}
let _e1545 = phi_5655_;
local_15 = _e1545;
continue;
} else {
break;
}
continuing {
let _e1642 = local_15;
phi_5576_ = _e1642;
phi_5571_ = (_e1078 + 1i);
}
}
let _e1674 = local_18;
phi_5574_ = _e1674;
phi_5573_ = 0i;
loop {
let _e1548 = phi_5574_;
let _e1550 = phi_5573_;
local_14 = _e1548;
if (_e1550 < 5i) {
let _e1552 = f32(_e1550);
param_276 = (_e1552 + 2f);
let _e1554 = hash11_f((&param_276));
let _e1555 = (0.3f * _e1554);
let _e1557 = (*p_5)[1u];
let _e1561 = clamp(((_e1557 + 0.62f) / (0.98f - _e1555)), 0f, 1f);
let _e1591 = (*p_5)[1u];
let _e1595 = (*p_5)[1u];
let _e1604 = (*p_5)[0u];
let _e1605 = (_e1604 - (((max((0.5f * _e657), 0.36f) - (0.042f * _e1552)) + 0.04f) + (((0.02f + (0.07f * _e1561)) * _e1561) * sin((((_e670 * (0.21f + (0.02f * _e1552))) + (_e1552 * 2f)) - (_e1561 * 3f))))));
let _e1606 = lsPig[1i];
let _e1619 = abs(_e1605);
param_277 = 0.0035f;
param_278 = 0.001f;
param_279 = _e1619;
let _e1620 = lsS_f((&param_277), (&param_278), (&param_279));
let _e1624 = lsSun;
param_280 = 0.005f;
param_281 = -0.004f;
param_282 = (_e1619 - (((0.024f + (0.008f * sin((_e1552 * 3f)))) * sqrt(max(sin((3.1415927f * ((_e1561 * 0.9f) + 0.1f))), 0f))) * (1f + (0.25f * sin((((_e1591 * 37f) + (_e1552 * 9f)) + (2f * sin((_e1595 * 11f)))))))));
let _e1629 = lsS_f((&param_280), (&param_281), (&param_282));
local_19 = mix(_e1548, ((((mix(vec3<f32>(0.02f, 0.05f, 0.015f), mix(vec3<f32>(0.22f, 0.22f, 0.035f), (_e1606 * 0.4f), vec3(_e873)), vec3(clamp((0.5f + (_e1605 * 33.333336f)), 0f, 1f))) * (0.1f + ((0.75f * _e1561) * _e1561))) * (1f - (0.4f * _e1620))) * _e1624) + (_e734 * 0.1f)), vec3((_e1629 * step(_e1561, 0.999f))));
continue;
} else {
break;
}
continuing {
let _e1676 = local_19;
phi_5574_ = _e1676;
phi_5573_ = (_e1550 + 1i);
}
}
let _e1636 = local_14;
return _e1636;
}
fn lsFlank_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var E: vec2<f32>;
var m_1: vec2<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: vec2<f32>;
var ev: vec2<f32>;
var param_290: vec2<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var bh: vec2<f32>;
var param_297: vec2<f32>;
var bd: vec2<f32>;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: vec2<f32>;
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
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: vec2<f32>;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: vec3<f32>;
var param_357: vec2<f32>;
var param_358: vec3<f32>;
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
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: vec3<f32>;
var param_375: vec2<f32>;
var param_376: f32;
var param_377: f32;
var phi_5542_: f32;
var phi_5541_: f32;
var phi_5543_: vec3<f32>;
var phi_5544_: vec3<f32>;
var phi_2850_: bool;
var phi_2856_: bool;
var phi_5549_: vec3<f32>;
var phi_5554_: vec3<f32>;
var phi_5555_: vec3<f32>;
var phi_5556_: vec3<f32>;
let _e585 = given.uRes[0u];
let _e588 = given.uRes[1u];
let _e592 = given.uOwn[4i];
let _e598 = given.uOwn[7i];
let _e599 = max(_e598, 0f);
let _e602 = exp2(((_e592 * select(-0.4f, -0.6f, (_e592 > 0f))) - (1.25f * _e599)));
E = vec2<f32>(-0.69f, -0.26f);
let _e604 = E[0u];
let _e610 = (*p_6)[0u];
(*p_6)[0u] = (_e610 + (_e604 + min(0.69f, ((0.5f * (_e585 / _e588)) - 0.12f))));
let _e614 = max(-(_e598), 0f);
let _e617 = (*p_6);
(*p_6) = (_e617 + ((vec2<f32>(-0.66f, -0.25f) * _e599) + (vec2<f32>(0.82f, 0.24f) * _e614)));
let _e619 = (*p_6);
(*p_6) = (((_e619 - vec2<f32>(-0.69f, -0.26f)) * _e602) + vec2<f32>(-0.69f, -0.26f));
let _e623 = lsPx;
lsPx = (_e623 * _e602);
let _e625 = (*p_6);
m_1 = (mat2x2<f32>(vec2<f32>(0.921f, -0.389f), vec2<f32>(0.389f, 0.921f)) * (_e625 - vec2<f32>(0.06f, -0.19f)));
let _e629 = m_1[0u];
let _e631 = m_1[1u];
let _e634 = max((0.56f - (0.29f * _e629)), 0.09f);
phi_5542_ = _e631;
phi_5541_ = _e634;
if (_e598 < 0f) {
phi_5542_ = (_e631 + ((0.1f * _e614) * sin((_e629 * 2.4f))));
phi_5541_ = mix(_e634, (0.84f - (0.06f * _e629)), _e614);
}
let _e645 = phi_5542_;
let _e647 = phi_5541_;
param_283 = -0.56f;
param_284 = -0.2f;
param_285 = _e629;
let _e648 = lsS_f((&param_283), (&param_284), (&param_285));
let _e662 = ((_e647 * ((1f - (0.15f * (1f - _e648))) + (0.07f * exp(((-(_e629) * _e629) * 7f))))) + (0.005f * sin((_e629 * 17f))));
param_286 = 0.1f;
param_287 = 1.15f;
param_288 = _e629;
let _e663 = lsS_f((&param_286), (&param_287), (&param_288));
let _e670 = given.uSpace;
let _e675 = given.uTone;
let _e679 = lsPx;
let _e680 = ((((0.0025f + ((0.02f * _e663) * (1f - (0.9f * _e614)))) * (0.5f + (0.8f * _e670))) * (1.25f - (0.5f * _e675))) + _e679);
let _e681 = (*p_6);
param_289 = _e681;
let _e682 = lsWater_f((&param_289));
let _e685 = asin(clamp((_e645 / _e662), -1f, 1f));
let _e687 = max(cos(_e685), 0.12f);
let _e692 = mix(((6.9f / sqrt(_e647)) - 9.2f), (_e629 * 1.35f), _e614);
let _e693 = vec2<f32>(_e692, _e685);
let _e694 = (*p_6);
let _e695 = (_e694 - vec2<f32>(-0.69f, -0.26f));
ev = _e695;
let _e696 = length(_e695);
let _e697 = (_e696 * 3.7037036f);
param_290 = (_e693 * vec2<f32>(2.2f, 1.7f));
let _e699 = lsNet_f((&param_290));
param_291 = -0.5f;
param_292 = 0.6f;
param_293 = _e685;
let _e700 = lsS_f((&param_291), (&param_292), (&param_293));
param_294 = 0.2f;
param_295 = 0.8f;
param_296 = _e629;
let _e702 = lsS_f((&param_294), (&param_295), (&param_296));
let _e705 = ((_e699 * _e700) * (1f - (0.5f * _e702)));
let _e707 = ((_e693 * 3.1f) + vec2<f32>(3f, 3f));
param_297 = (floor(_e707) + vec2<f32>(2f, 2f));
let _e710 = hash22_f((&param_297));
bh = _e710;
let _e715 = ((fract(_e707) - vec2<f32>(0.5f, 0.5f)) - ((_e710 - vec2<f32>(0.5f, 0.5f)) * 0.4f));
bd = _e715;
let _e717 = bh[0u];
param_298 = 0f;
param_299 = 0.28f;
param_300 = length(_e715);
let _e720 = lsS_f((&param_298), (&param_299), (&param_300));
param_301 = 1.1f;
param_302 = 1.6f;
param_303 = _e697;
let _e723 = lsS_f((&param_301), (&param_302), (&param_303));
let _e724 = ((step(0.5f, _e717) * (1f - _e720)) * _e723);
let _e726 = bd[1u];
let _e727 = (_e724 * _e726);
let _e731 = given.uOwn[2i];
let _e734 = (12.5f * exp2((-0.8f * _e731)));
let _e743 = (((_e680 * _e734) * max(pow(_e647, -1.5f), (1f / (_e662 * _e687)))) * 0.8f);
param_304 = 0.1f;
param_305 = 1f;
param_306 = _e629;
let _e748 = lsS_f((&param_304), (&param_305), (&param_306));
param_307 = (_e693 * 1.5f);
param_308 = 0f;
param_309 = (1.2f * _e748);
let _e750 = lsCoat_f((&param_307), (&param_308), (&param_309));
let _e752 = (*p_6);
param_310 = (_e693 + ((_e715 * _e724) * 0.25f));
param_311 = _e685;
param_312 = ((_e629 + 0.75f) * 0.625f);
param_313 = _e750;
param_314 = mix((_e696 - 0.12f), (length((_e752 - vec2<f32>(0.12f, -0.03f))) - 0.08f), _e614);
param_315 = _e734;
param_316 = _e743;
let _e757 = lsSkin_f((&param_310), (&param_311), (&param_312), (&param_313), (&param_314), (&param_315), (&param_316));
let _e758 = lsEm;
let _e763 = clamp((0.45f + (0.6f * sin((_e685 + 0.1f)))), 0f, 1f);
let _e772 = (((_e629 + 0.36f) - ((0.45f * _e645) * _e645)) - (0.03f * sin(((_e645 * 8f) + 1f))));
param_317 = 0.006f;
param_318 = -0.006f;
param_319 = _e772;
let _e773 = lsS_f((&param_317), (&param_318), (&param_319));
let _e777 = (_e773 * exp((min(_e772, 0f) * 10f)));
param_320 = 0f;
param_321 = 0.02f;
param_322 = _e772;
let _e778 = lsS_f((&param_320), (&param_321), (&param_322));
let _e779 = max(_e772, 0f);
let _e784 = lsSun;
let _e789 = given.uLevel;
let _e795 = given.uOwn[0i];
let _e806 = lsDay;
param_323 = ((_e697 - 1.1f) * 1.7f);
let _e813 = lsSq_f((&param_323));
let _e817 = ev[1u];
let _e832 = lsSun;
let _e835 = (_e727 * 0.6f);
let _e845 = ((((_e757 * (((_e784 * (0.06f + ((_e763 * _e763) * ((0.85f + (_e727 * 1.8000001f)) + ((_e705 * (0.5f + (0.5f * _e789))) * (0.8f + (0.4f * clamp(_e795, 0f, 1f)))))))) + (((vec3<f32>(0.03f, 0.1f, 0.11f) * (1f - _e763)) * _e806) + (_e682 * 0.2f))) * ((1f + ((exp(-(_e813)) * clamp((_e817 * 5f), -1.2f, 1.2f)) * 0.5f)) + ((0.35f * (_e778 * exp((_e779 * -22f)))) * _e763)))) * (1f - (0.75f * _e777))) * 1.2f) + (((_e832 * vec3<f32>(0.8f, 1f, 0.95f)) * pow(clamp(cos(((_e685 - 0.7f) - _e835)), 0f, 1f), 24f)) * ((0.06f + (0.2f * _e705)) + _e835)));
let _e850 = lsDay;
param_324 = 0.4f;
param_325 = 0f;
param_326 = _e687;
let _e853 = lsS_f((&param_324), (&param_325), (&param_326));
param_327 = 0.2f;
param_328 = 1.2f;
param_329 = _e629;
let _e857 = lsS_f((&param_327), (&param_328), (&param_329));
let _e864 = mix(mix(_e845, (((_e845 * 0.5f) + (_e682 * 0.6f)) + ((vec3<f32>(0.16f, 0.13f, 0.08f) * _e763) * _e850)), vec3((_e853 * 0.6f))), _e682, vec3(((_e857 * (0.15f + (0.25f * _e670))) * (1f - _e614))));
let _e867 = given.uOwn[6i];
let _e868 = (_e867 < 0f);
phi_5543_ = _e864;
if _e868 {
let _e873 = (*p_6);
param_330 = (_e873 * 9f);
let _e875 = noise_f((&param_330));
param_331 = 0.25f;
param_332 = 0.75f;
param_333 = (abs((fract(((((_e629 * 0.9f) + (_e645 * 0.5f)) * 62f) + (0.6f * _e875))) - 0.5f)) * 2f);
let _e882 = lsS_f((&param_331), (&param_332), (&param_333));
param_334 = 0.75f;
param_335 = 0.05f;
param_336 = _e763;
let _e883 = lsS_f((&param_334), (&param_335), (&param_336));
let _e895 = max(-(_e867), 0f);
param_337 = 0.012f;
param_338 = 0.006f;
param_339 = abs((_e662 - abs(_e645)));
let _e901 = lsS_f((&param_337), (&param_338), (&param_339));
phi_5543_ = mix(mix(_e864, ((vec3<f32>(0.95f, 0.86f, 0.7f) * (vec3<f32>(0.14f, 0.14f, 0.14f) + (_e757 * 1.15f))) * (1f - ((0.75f * clamp((_e883 + (0.8f * _e777)), 0f, 1f)) * _e882))), vec3(_e895)), vec3<f32>(0.06f, 0.045f, 0.04f), vec3((_e895 * _e901)));
}
let _e906 = phi_5543_;
let _e907 = (_e867 > 0f);
phi_5544_ = _e906;
if _e907 {
param_340 = 0.3f;
param_341 = 1.2f;
param_342 = _e629;
let _e919 = lsS_f((&param_340), (&param_341), (&param_342));
phi_5544_ = (_e906 + (((((_e758 * (0.3f + (0.7f * clamp((_e687 + 0.2f), 0f, 1f)))) * (1f - (0.6f * _e777))) * 2.2f) * max(_e867, 0f)) * (1f - (0.4f * _e919))));
}
let _e925 = phi_5544_;
param_343 = -(_e680);
param_344 = _e680;
param_345 = (_e662 - abs(_e645));
let _e929 = lsS_f((&param_343), (&param_344), (&param_345));
let _e931 = mix(_e682, _e925, vec3(_e929));
param_346 = -0.4f;
param_347 = 0f;
param_348 = _e629;
let _e933 = lsS_f((&param_346), (&param_347), (&param_348));
let _e935 = max(((0.34f * _e647) * _e933), 0.002f);
let _e939 = (((_e662 * -0.8f) - _e645) / _e935);
let _e942 = given.uTime;
let _e944 = ((_e692 * 5.2f) - (_e942 * 0.55f));
let _e947 = sin((_e944 + (1.2f * _e939)));
let _e949 = given.uLow;
let _e955 = (0.78f + ((0.11f + (0.15f * _e949)) * sin((_e944 + 1.2f))));
let _e956 = (_e680 / _e935);
let _e957 = (_e939 > -0.03f);
phi_2850_ = _e957;
if _e957 {
phi_2850_ = (_e939 < (1.4f + _e956));
}
let _e961 = phi_2850_;
phi_2856_ = _e961;
if _e961 {
phi_2856_ = (_e598 > -0.5f);
}
let _e964 = phi_2856_;
phi_5555_ = _e931;
if _e964 {
param_349 = 0.02f;
param_350 = 0.004f;
param_351 = _e680;
let _e970 = lsS_f((&param_349), (&param_350), (&param_351));
param_352 = _e939;
param_353 = _e947;
param_354 = _e955;
param_355 = (0.5f + ((0.5f * sin(((_e692 * 70f) + (3f * _e947)))) * _e970));
let _e973 = lsFin_f((&param_352), (&param_353), (&param_354), (&param_355));
let _e977 = lsTone;
let _e978 = clamp(_e939, 0f, 1f);
param_356 = _e973;
param_357 = (((_e693 * _e734) * 1.1f) + vec2<f32>(50f, 50f));
param_358 = (_e977 * (0.9f - (0.8f * _e978)));
param_359 = _e743;
param_360 = 0.3f;
let _e982 = lsDots_f((&param_356), (&param_357), (&param_358), (&param_359), (&param_360));
phi_5549_ = _e982;
if _e907 {
let _e983 = lsEm;
let _e985 = max(_e867, 0f);
let _e989 = given.uKind[2i];
param_361 = ((_e955 - _e939) * 9f);
let _e994 = lsSq_f((&param_361));
let _e999 = given.uTexture;
phi_5549_ = (_e982 + (((_e983 * 1.2f) * _e985) + ((((_e989 * _e985) * 0.5f) * exp(-(_e994))) * (0.3f + _e999))));
}
let _e1005 = phi_5549_;
phi_5554_ = _e1005;
if _e868 {
param_362 = 0.06f;
param_363 = 0.02f;
param_364 = abs(((_e955 - _e939) - 0.03f));
let _e1011 = lsS_f((&param_362), (&param_363), (&param_364));
phi_5554_ = mix(_e1005, vec3<f32>(0.06f, 0.045f, 0.04f), vec3((max(-(_e867), 0f) * _e1011)));
}
let _e1016 = phi_5554_;
param_365 = -0.02f;
param_366 = 0.05f;
param_367 = _e939;
let _e1017 = lsS_f((&param_365), (&param_366), (&param_367));
param_368 = (_e955 + _e956);
param_369 = (_e955 - _e956);
param_370 = _e939;
let _e1020 = lsS_f((&param_368), (&param_369), (&param_370));
param_371 = 0.004f;
param_372 = 0.03f;
param_373 = _e935;
let _e1022 = lsS_f((&param_371), (&param_372), (&param_373));
phi_5555_ = mix(_e931, _e1016, vec3((((_e1017 * _e1020) * _e1022) * (0.92f - (0.3f * _e978)))));
}
let _e1030 = phi_5555_;
phi_5556_ = _e1030;
if (_e598 > -0.5f) {
let _e1034 = lsPx;
param_374 = _e1030;
param_375 = ((mat2x2<f32>(vec2<f32>(0.94f, -0.342f), vec2<f32>(0.342f, 0.94f)) * _e695) * vec2<f32>(4.6511626f, 4.6511626f));
param_376 = (_e1034 * 6f);
param_377 = _e705;
lsEye_f((&param_374), (&param_375), (&param_376), (&param_377));
let _e1036 = param_374;
phi_5556_ = _e1036;
}
let _e1038 = phi_5556_;
return _e1038;
}
fn lsMix_f() {
let _e484 = given.uOwn[5i];
let _e490 = given.uOwn[0i];
let _e491 = vec3(clamp(_e484, 0f, 1f));
let _e493 = vec3(clamp(-(_e484), 0f, 1f));
lsPig[0i] = mix(mix(vec3<f32>(0.15f, 0.062f, 0.04f), vec3<f32>(0.3f, 0.02f, 0.26f), _e491), vec3<f32>(0.04f, 0.06f, 0.15f), _e493);
lsPig[1i] = mix(mix(vec3<f32>(0.78f, 0.23f, 0.07f), vec3<f32>(1f, 0.14f, 0.34f), _e491), vec3<f32>(0.2f, 0.34f, 0.62f), _e493);
lsPig[2i] = mix(mix(vec3<f32>(0.97f, 0.73f, 0.22f), vec3<f32>(1f, 0.8f, 0.1f), _e491), vec3<f32>(0.56f, 0.88f, 0.8f), _e493);
let _e504 = given.uKind[0i];
let _e507 = lsPig[0i];
lsPig[0i] = (_e507 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + _e504), vec3<f32>(0.5f, 0.5f, 0.5f)));
let _e511 = given.uKind[3i];
let _e515 = lsPig[1i];
lsPig[1i] = (_e515 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e511 * 0.9f)), vec3<f32>(0.4f, 0.4f, 0.4f)));
let _e519 = given.uKind[1i];
let _e523 = lsPig[2i];
lsPig[2i] = (_e523 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e519 * 0.7f)), vec3<f32>(0.4f, 0.4f, 0.4f)));
let _e526 = given.uCue;
lsShut = (1f - ((3.8f * _e526) * (1f - _e526)));
let _e532 = given.uEnergy;
lsE = (0.5f + _e532);
lsDay = mix(1f, select(0.62f, 1.25f, (_e490 > 0f)), abs(_e490));
let _e543 = given.uTone;
let _e547 = lsDay;
lsSun = (mix(mix(vec3<f32>(1f, 0.95f, 0.84f), vec3<f32>(1f, 0.72f, 0.42f), vec3(clamp(-(_e490), 0f, 1f))), vec3<f32>(1f, 0.9f, 0.76f), vec3((_e543 * 0.4f))) * _e547);
let _e551 = given.uOwn[6i];
if (_e551 > 0f) {
let _e556 = lsSun;
lsSun = (_e556 * (1f - (0.94f * max(_e551, 0f))));
}
if (_e551 < 0f) {
let _e559 = lsSun;
lsSun = mix(_e559, vec3<f32>(1.05f, 1f, 0.9f), vec3((0.7f * max(-(_e551), 0f))));
}
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_378: vec2<f32>;
var param_379: vec2<f32>;
var phi_5657_: vec3<f32>;
let _e487 = given.uRes[1u];
lsPx = (1f / _e487);
lsMix_f();
let _e490 = given.uVar;
if (_e490 < 0.5f) {
let _e492 = (*p_7);
param_378 = _e492;
let _e493 = lsFlank_f((&param_378));
phi_5657_ = _e493;
} else {
let _e494 = (*p_7);
param_379 = _e494;
let _e495 = lsGravel_f((&param_379));
phi_5657_ = _e495;
}
let _e497 = phi_5657_;
return pow((vec3<f32>(1f, 1f, 1f) - exp((-(max(_e497, vec3<f32>(0f, 0f, 0f))) * 1.7f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_380: f32;
var phi_5658_: f32;
let _e486 = given.uStand[0u];
param_380 = _e486;
let _e487 = rot_f((&param_380));
let _e488 = (*p_8);
(*p_8) = (_e487 * _e488);
let _e492 = given.uBend[0u];
if (_e492 > 1.5f) {
let _e494 = (6.2831855f / _e492);
let _e495 = (*p_8);
let _e496 = length(_e495);
if (_e496 > 0.00001f) {
let _e499 = (*p_8)[1u];
let _e501 = (*p_8)[0u];
phi_5658_ = atan2(_e499, _e501);
} else {
phi_5658_ = 0f;
}
let _e504 = phi_5658_;
let _e511 = abs(((_e504 - (floor((_e504 / _e494)) * _e494)) - (3.1415927f / _e492)));
(*p_8) = (vec2<f32>(cos(_e511), sin(_e511)) * _e496);
}
let _e518 = given.uBend[1u];
let _e520 = (*p_8);
let _e521 = (*p_8);
let _e526 = (*p_8);
(*p_8) = (_e526 * max(0.2f, (1f + ((0.55f * _e518) * dot(_e520, _e521)))));
let _e530 = given.uBend[2u];
let _e533 = (*p_8)[1u];
let _e536 = given.uTime;
let _e540 = (*p_8)[1u];
let _e548 = (*p_8)[0u];
let _e553 = (*p_8)[0u];
let _e562 = (*p_8);
(*p_8) = (_e562 + (vec2<f32>((sin(((_e533 * 9f) + (_e536 * 0.53f))) + (0.6f * sin(((_e540 * 21f) - (_e536 * 0.71f))))), (sin(((_e548 * 8f) - (_e536 * 0.47f))) + (0.6f * sin(((_e553 * 19f) + (_e536 * 0.67f)))))) * (0.02f * _e530)));
let _e564 = (*p_8);
let _e567 = given.uStand[3u];
let _e571 = given.uStand;
return ((_e564 / vec2(_e567)) + _e571.yz);
}
fn main_1() {
var param_381: vec2<f32>;
var param_382: vec2<f32>;
var param_383: vec3<f32>;
var param_384: vec2<f32>;
var param_385: vec3<f32>;
var param_386: f32;
var param_387: vec3<f32>;
var param_388: vec2<f32>;
var phi_5521_: vec2<f32>;
var phi_5522_: vec3<f32>;
let _e491 = gl_FragCoord_1[0u];
let _e494 = given.uRes[1u];
let _e496 = gl_FragCoord_1[1u];
let _e498 = gl_FragCoord_1;
let _e503 = vec4<f32>(_e491, (_e494 - _e496), _e498.z, _e498.w).xy;
let _e505 = given.uRes;
let _e509 = ((_e503 - (_e505 * 0.5f)) / vec2(_e494));
let _e511 = given.uSize;
let _e514 = (_e509 / vec2((0.5f + _e511)));
let _e516 = given.uWorld;
let _e517 = (_e516 > 0.5f);
phi_5521_ = _e514;
if _e517 {
param_381 = _e514;
let _e518 = worldStand_f((&param_381));
phi_5521_ = _e518;
}
let _e520 = phi_5521_;
param_382 = _e520;
let _e521 = render_f((&param_382));
let _e522 = max(_e521, vec3<f32>(0f, 0f, 0f));
phi_5522_ = _e522;
if _e517 {
param_383 = _e522;
param_384 = _e509;
let _e523 = worldColour_f((&param_383), (&param_384));
phi_5522_ = _e523;
}
let _e525 = phi_5522_;
param_385 = _e525;
let _e527 = given.uHue;
param_386 = _e527;
let _e528 = hueShift_f((&param_385), (&param_386));
param_387 = _e528;
let _e529 = grade_f((&param_387));
let _e531 = given.uTime;
param_388 = (_e503 + vec2((fract(_e531) * 91.7f)));
let _e536 = hash21_f((&param_388));
let _e541 = clamp((_e529 + vec3(((_e536 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e541.x, _e541.y, _e541.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
