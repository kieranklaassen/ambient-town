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
var<private> soFew: i32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> soSlide: vec2<f32>;
var<private> soSwell: f32;
var<private> soDeep: f32;
var<private> soTongue: f32;
var<private> soB: f32;
var<private> soH: f32;
var<private> soEdge: f32;
var<private> soHit: vec3<f32>;
var<private> soCol: vec3<f32>;
var<private> soSun: vec3<f32>;
var<private> soV: f32;
var<private> soVw: f32;
var<private> soMan: vec3<f32>;
var<private> soBoat: vec3<f32>;
var<private> soEye: f32;
var<private> soHz: f32;
var<private> soInk: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e508 = (*p);
(*p) = fract((_e508 * vec2<f32>(105.354f, 406.228f)));
let _e511 = (*p);
let _e512 = (*p);
let _e515 = (*p);
(*p) = (_e515 + vec2(dot(_e511, (_e512 + vec2<f32>(47.04f, 47.04f)))));
let _e519 = (*p)[0u];
let _e521 = (*p)[1u];
return fract((_e519 * _e521));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e508 = (*c);
let _e516 = (*c)[2u];
let _e520 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e508.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e520)) * _e516);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e510 = (*c_1);
let _e515 = (*c_1);
let _e521 = (*c_1)[2u];
let _e523 = (*c_1)[1u];
let _e526 = mix(vec4<f32>(_e510.z, _e510.y, -1f, 0.6666667f), vec4<f32>(_e515.y, _e515.z, 0f, -0.33333334f), vec4(step(_e521, _e523)));
q = _e526;
let _e529 = (*c_1)[0u];
let _e534 = (*c_1)[0u];
let _e539 = q[0u];
let _e540 = (*c_1)[0u];
r = mix(vec4<f32>(_e526.x, _e526.y, _e526.w, _e529), vec4<f32>(_e534, _e526.y, _e526.z, _e526.x), vec4(step(_e539, _e540)));
let _e545 = r[0u];
let _e547 = r[3u];
let _e549 = r[1u];
let _e551 = (_e545 - min(_e547, _e549));
let _e553 = r[2u];
let _e554 = r[3u];
let _e555 = r[1u];
let _e562 = r[0u];
let _e565 = r[0u];
return vec3<f32>(abs((_e553 + ((_e554 - _e555) / ((6f * _e551) + 0.000001f)))), (_e551 / (_e562 + 0.000001f)), _e565);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6207_: bool;
let _e512 = given.uCalm;
let _e513 = (_e512 <= 0f);
phi_6207_ = _e513;
if _e513 {
let _e515 = given.uPull;
phi_6207_ = (_e515 <= 0f);
}
let _e518 = phi_6207_;
if _e518 {
let _e519 = (*c_2);
return _e519;
}
let _e520 = (*c_2);
param = _e520;
let _e521 = gradeToHsv_f((&param));
h = _e521;
let _e523 = given.uArcMid;
let _e525 = given.uArcWide;
let _e527 = h[0u];
let _e535 = h[1u];
let _e538 = h[2u];
param_1 = vec3<f32>(fract((_e523 + (_e525 * sin((6.2831855f * (_e527 - 0.32f)))))), (_e535 * 0.9f), _e538);
let _e540 = gradeToRgb_f((&param_1));
let _e541 = (*c_2);
let _e543 = given.uPull;
(*c_2) = mix(_e541, _e540, vec3(_e543));
let _e546 = (*c_2);
let _e548 = (*c_2);
(*c_2) = mix(_e548, vec3(dot(_e546, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e512));
let _e552 = min(_e512, 0.5f);
let _e553 = (*c_2);
return ((_e553 * (1f - (0.2f * _e552))) + vec3((0.024f * _e552)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e509 = (*turn);
let _e510 = (_e509 * 6.2831855f);
let _e511 = cos(_e510);
let _e512 = (*c_3);
let _e514 = (*c_3);
let _e519 = (*c_3);
return (((_e512 * _e511) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e514) * sin(_e510))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e519)) * (1f - _e511)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e508 = (*c_4);
return dot(_e508, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6646_: f32;
var phi_6647_: vec3<f32>;
var phi_6648_: f32;
let _e512 = (*c_5);
let _e516 = given.uTouch[0u];
(*c_5) = (min(_e512, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e516)));
let _e520 = (*c_5);
let _e523 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e520, vec3((1f + (select(1.1f, 0.7f, (_e523 < 0f)) * _e523)))), vec3<f32>(0f, 0f, 0f));
let _e531 = (*c_5);
param_2 = _e531;
let _e532 = worldLight_f((&param_2));
let _e535 = given.uTouch[3u];
phi_6646_ = _e532;
if (_e535 > 0f) {
let _e537 = (*c_5);
(*c_5) = max((_e537 + vec3((_e535 * (1f - (2f * min(_e532, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e545 = (*c_5);
param_3 = _e545;
let _e546 = worldLight_f((&param_3));
phi_6646_ = _e546;
}
let _e548 = phi_6646_;
let _e550 = given.uToned;
if (_e550 > 0f) {
let _e552 = clamp(_e548, 0f, 1f);
if (_e552 < 0.5f) {
let _e556 = given.uTones[0i];
let _e559 = given.uTones[1i];
phi_6647_ = mix(_e556, _e559, vec3(smoothstep(0f, 0.5f, _e552)));
} else {
let _e565 = given.uTones[1i];
let _e568 = given.uTones[2i];
phi_6647_ = mix(_e565, _e568, vec3(smoothstep(0.5f, 1f, _e552)));
}
let _e573 = phi_6647_;
let _e574 = (*c_5);
(*c_5) = mix(_e574, _e573, vec3(_e550));
}
let _e577 = (*c_5);
param_4 = _e577;
let _e578 = worldLight_f((&param_4));
let _e580 = (*c_5);
let _e583 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e578), _e580, vec3((1f + (select(1.2f, 1f, (_e583 < 0f)) * _e583)))), vec3<f32>(0f, 0f, 0f));
let _e593 = given.uMist[3u];
if (_e593 > 0f) {
let _e596 = (*p_1)[1u];
let _e598 = clamp((0.5f + _e596), 0f, 1f);
let _e600 = given.uMistFrom;
if (_e600 < 0f) {
phi_6648_ = mix(1f, (1f - _e598), -(_e600));
} else {
phi_6648_ = mix(1f, _e598, _e600);
}
let _e607 = phi_6648_;
let _e608 = (*c_5);
let _e610 = given.uMist;
(*c_5) = mix(_e608, _e610.xyz, vec3(clamp((_e593 * mix(1f, (1.4f * _e607), abs(_e600))), 0f, 1f)));
}
let _e619 = (*c_5);
let _e621 = given.uEdge;
let _e622 = (*p_1);
return (_e619 * (1f - (_e621 * smoothstep(0.3f, 1.05f, length((_e622 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e508 = (*light);
(*light) = max(_e508, vec3<f32>(0f, 0f, 0f));
let _e510 = (*light);
let _e511 = (*light);
let _e515 = (*light);
(*light) = ((_e510 * (vec3<f32>(1f, 1f, 1f) + (_e511 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e515));
let _e518 = (*light);
return pow(_e518, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn soDrop_f(c_6: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, w: ptr<function, vec3<f32>>, r_1: ptr<function, f32>, on: ptr<function, f32>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
let _e515 = (*w)[2u];
let _e516 = (0.92f / _e515);
let _e517 = (*r_1);
let _e518 = (_e517 * _e516);
let _e519 = (*p_2);
let _e521 = (*w)[0u];
let _e524 = (*w)[1u];
let _e525 = soEye;
let _e528 = soHz;
q_1 = ((_e519 - vec2<f32>((_e521 * _e516), (((_e524 - _e525) * _e516) + _e528))) / vec2(_e518));
let _e535 = q_1[1u];
q_1[1u] = (_e535 * 0.88f);
let _e537 = q_1;
let _e538 = length(_e537);
let _e541 = given.uRes[1u];
let _e543 = (1f / (_e518 * _e541));
let _e548 = (*on);
let _e549 = ((1f - smoothstep((1f - _e543), (1f + _e543), _e538)) * _e548);
if (_e549 <= 0f) {
let _e551 = (*c_6);
return _e551;
}
let _e552 = soB;
let _e556 = soB;
let _e559 = select(vec3<f32>(1.6f, 0.75f, 0.48f), vec3<f32>(1.9f, 1.8f, 1.45f), vec3((_e556 < 0.5f)));
let _e560 = q_1[1u];
let _e562 = q_1[0u];
let _e564 = q_1[0u];
let _e566 = q_1[1u];
let _e570 = (_e538 * _e538);
let _e580 = (*tint);
let _e583 = q_1;
let _e594 = q_1[1u];
let _e601 = (*c_6);
return mix(_e601, (((mix(select(vec3<f32>(0.1f, 0.12f, 0.2f), vec3<f32>(0.1f, 0.55f, 0.55f), vec3((_e552 < 0.5f))), (_e559 * 0.75f), vec3(smoothstep(-0.35f, 0.8f, (_e560 + (((0.45f * _e562) * _e564) * sign(_e566)))))) * (1f - (((0.6f * _e570) * _e570) * _e570))) * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e580)) + (_e559 * ((1.2f * (1f - smoothstep(0.06f, 0.2f, length((_e583 - vec2<f32>(-0.34f, 0.42f)))))) + (((0.7f * smoothstep(0.5f, 0.85f, _e538)) * (1f - smoothstep(0.85f, 0.98f, _e538))) * (1f - smoothstep(-0.9f, 0.3f, _e594)))))), vec3((_e549 * (0.5f + ((0.5f * _e570) * _e538)))));
}
fn soLum_f(c_7: ptr<function, vec3<f32>>) -> f32 {
let _e508 = (*c_7);
return dot(_e508, vec3<f32>(0.3f, 0.55f, 0.15f));
}
fn soCap_f(q_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, ra: ptr<function, f32>, rb: ptr<function, f32>) -> f32 {
let _e512 = (*b);
let _e513 = (*a);
let _e514 = (_e512 - _e513);
let _e515 = (*q_2);
let _e516 = (*a);
let _e521 = clamp((dot((_e515 - _e516), _e514) / dot(_e514, _e514)), 0f, 1f);
let _e522 = (*q_2);
let _e523 = (*a);
let _e528 = (*ra);
let _e529 = (*rb);
return (length(((_e522 - _e523) - (_e514 * _e521))) - mix(_e528, _e529, _e521));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e508 = (*a_1);
let _e509 = cos(_e508);
let _e510 = (*a_1);
let _e511 = sin(_e510);
return mat2x2<f32>(vec2<f32>(_e509, -(_e511)), vec2<f32>(_e511, _e509));
}
fn soBoatAt_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var param_5: f32;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: f32;
var param_10: f32;
let _e515 = given.uTime;
param_5 = (0.06f * sin((_e515 * 0.4f)));
let _e519 = rot_f((&param_5));
let _e520 = (*q_3);
(*q_3) = (_e519 * _e520);
let _e523 = (*q_3)[1u];
let _e528 = (*q_3)[0u];
let _e530 = (*q_3)[0u];
let _e532 = (*q_3)[1u];
let _e536 = (*q_3)[0u];
let _e538 = (*q_3)[1u];
let _e541 = (*q_3)[0u];
let _e544 = (*q_3)[1u];
let _e550 = (*q_3);
param_6 = _e550;
param_7 = vec2<f32>(0.3f, 0.3f);
param_8 = vec2<f32>(0.3f, 5f);
param_9 = 0.045f;
param_10 = 0.025f;
let _e551 = soCap_f((&param_6), (&param_7), (&param_8), (&param_9), (&param_10));
let _e553 = (*q_3)[1u];
let _e555 = (*q_3)[1u];
let _e556 = (_e555 - 0.8f);
let _e558 = (*q_3)[0u];
let _e561 = (*q_3)[0u];
let _e564 = (*q_3)[0u];
let _e566 = ((_e553 - 0.72f) * 0.24390244f);
let _e578 = (*q_3)[0u];
let _e583 = (*q_3)[0u];
return min(min((max(((abs((_e523 - 0.06f)) - 0.36f) - (((0.06f * _e528) * _e530) * step(0.06f, _e532))), max(((_e536 - 1.8f) - (1.1f * _e538)), ((-1.75f - _e541) - (0.3f * _e544)))) * 0.75f), _e551), min((max(max(((0.72f - _e553) - (0.05f * _e558)), (_e561 - 0.22f)), ((-(_e564) - (1.9f * (1f - _e566))) - (0.2f * sin((clamp(_e566, 0f, 1f) * 3.1415927f))))) * 0.85f), (max(max((0.8f - _e555), ((0.5f - _e578) - (0.06f * _e556))), ((_e583 - 0.36f) - (1.75f * (1f - (_e556 * 0.3125f))))) * 0.8f)));
}
fn soHang_f(x: ptr<function, vec2<f32>>, n: ptr<function, i32>, fine: ptr<function, f32>, g: ptr<function, vec2<f32>>) -> f32 {
var phi_6384_: f32;
var phi_6383_: f32;
var phi_6382_: vec2<f32>;
var phi_6381_: f32;
var phi_6380_: f32;
var phi_6379_: i32;
var phi_6385_: f32;
var phi_6397_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: vec2<f32>;
var local_4: f32;
var local_5: f32;
let _e511 = (*x);
let _e512 = soSlide;
let _e516 = given.uOwn[0i];
let _e520 = soSwell;
(*g) = vec2<f32>(0f, 0f);
phi_6384_ = (0.95f * _e520);
phi_6383_ = (0.36f * exp2(-(_e516)));
phi_6382_ = (_e511 + _e512);
phi_6381_ = 0.22f;
phi_6380_ = 0f;
phi_6379_ = 0i;
loop {
let _e523 = phi_6384_;
let _e525 = phi_6383_;
let _e527 = phi_6382_;
let _e529 = phi_6381_;
let _e531 = phi_6380_;
let _e533 = phi_6379_;
local = _e531;
let _e534 = (*n);
if (_e533 < _e534) {
let _e538 = vec2<f32>(sin(_e529), cos(_e529));
let _e542 = given.uTime;
let _e548 = (((dot(_e538, _e527) * _e525) + ((_e542 * 0.85f) * sqrt(_e525))) + (_e529 * 3f));
let _e553 = (_e523 * exp((1.35f * (sin(_e548) - 1f))));
let _e558 = (_e538 * ((_e553 * 1.35f) * cos(_e548)));
let _e560 = (*g);
(*g) = (_e560 + (_e558 * _e525));
local_2 = (_e525 * 1.56f);
local_3 = (_e527 - (_e558 * 0.75f));
local_5 = (_e531 + _e553);
if (_e533 == 4i) {
let _e566 = (*fine);
phi_6385_ = (0.6f * _e566);
} else {
phi_6385_ = 0.585f;
}
let _e569 = phi_6385_;
let _e570 = (_e523 * _e569);
phi_6397_ = _e570;
if (_e516 > 0f) {
phi_6397_ = (_e570 * (1f - (0.1f * _e516)));
}
let _e576 = phi_6397_;
local_1 = _e576;
local_4 = (_e529 + select(1.41f, -0.83f, ((_e533 - (i32(floor((f32(_e533) / f32(2i)))) * 2i)) == 0i)));
continue;
} else {
break;
}
continuing {
let _e613 = local_1;
phi_6384_ = _e613;
let _e616 = local_2;
phi_6383_ = _e616;
let _e619 = local_3;
phi_6382_ = _e619;
let _e622 = local_4;
phi_6381_ = _e622;
let _e625 = local_5;
phi_6380_ = _e625;
phi_6379_ = (_e533 + 1i);
}
}
let _e588 = (*x);
let _e590 = given.uTime;
let _e597 = ((_e588 - vec2<f32>(((2.6f * sin((_e590 * 0.047f))) - 2f), 13f)) * vec2<f32>(0.29411763f, 0.4761905f));
let _e598 = soDeep;
let _e602 = (_e598 * exp(-(dot(_e597, _e597))));
soTongue = _e602;
let _e606 = (*g);
(*g) = (_e606 - ((_e597 * (2f * _e602)) * vec2<f32>(0.29411763f, 0.4761905f)));
let _e609 = local;
return (_e609 + _e602);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e508 = (*x_1);
let _e510 = (clamp(_e508, 0f, 1f) * 15f);
let _e512 = i32(floor(_e510));
let _e515 = given.uBands[_e512];
let _e520 = given.uBands[min((_e512 + 1i), 15i)];
return mix(_e515, _e520, fract(_e510));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e508 = (*k);
(*k) = clamp(_e508, 0f, 4f);
let _e510 = (*k);
let _e512 = i32(floor(_e510));
let _e515 = given.uKind[_e512];
let _e520 = given.uKind[min((_e512 + 1i), 4i)];
let _e521 = (*k);
return mix(_e515, _e520, vec3(fract(_e521)));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e508 = (*n_1);
return fract((sin((_e508 * 127.1f)) * 43758.547f));
}
fn soBody_f(q_4: ptr<function, vec2<f32>>, bird: ptr<function, f32>) -> f32 {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
let _e549 = soB;
if (_e549 < 0.5f) {
let _e551 = (*q_4);
param_11 = _e551;
param_12 = vec2<f32>(-0.1f, 0.05f);
param_13 = vec2<f32>(-0.06f, 0.7f);
param_14 = 0.06f;
param_15 = 0.1f;
let _e552 = soCap_f((&param_11), (&param_12), (&param_13), (&param_14), (&param_15));
let _e553 = (*q_4);
param_16 = _e553;
param_17 = vec2<f32>(0.11f, 0.05f);
param_18 = vec2<f32>(0.06f, 0.7f);
param_19 = 0.06f;
param_20 = 0.1f;
let _e554 = soCap_f((&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
let _e556 = (*q_4);
param_21 = _e556;
param_22 = vec2<f32>(0f, 0.62f);
param_23 = vec2<f32>(0f, 1.34f);
param_24 = 0.27f;
param_25 = 0.17f;
let _e557 = soCap_f((&param_21), (&param_22), (&param_23), (&param_24), (&param_25));
let _e559 = (*q_4);
return min(min(min(_e552, _e554), _e557), (length(((_e559 - vec2<f32>(0.01f, 1.64f)) * vec2<f32>(1.15f, 1f))) - 0.125f));
}
let _e566 = (*q_4)[1u];
let _e569 = (*q_4)[0u];
(*q_4)[0u] = (_e569 - (_e566 * 0.05f));
let _e571 = (*q_4);
param_26 = _e571;
param_27 = vec2<f32>(0f, 0f);
param_28 = vec2<f32>(0f, 3.46f);
param_29 = 0.14f;
param_30 = 0.11f;
let _e572 = soCap_f((&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
let _e573 = (*bird);
if (_e573 < 0.5f) {
return _e572;
}
let _e575 = (*q_4);
(*q_4) = (_e575 - vec2<f32>(0.02f, 3.5f));
let _e577 = (*q_4);
param_31 = _e577;
param_32 = vec2<f32>(-0.13f, 0.22f);
param_33 = vec2<f32>(0.15f, 0.17f);
param_34 = 0.13f;
param_35 = 0.07f;
let _e578 = soCap_f((&param_31), (&param_32), (&param_33), (&param_34), (&param_35));
let _e580 = (*q_4);
param_36 = _e580;
param_37 = vec2<f32>(0.15f, 0.17f);
param_38 = vec2<f32>(0.36f, 0.1f);
param_39 = 0.06f;
param_40 = 0.02f;
let _e581 = soCap_f((&param_36), (&param_37), (&param_38), (&param_39), (&param_40));
let _e583 = (*q_4);
param_41 = _e583;
param_42 = vec2<f32>(-0.2f, 0.42f);
param_43 = vec2<f32>(-0.16f, 0.3f);
param_44 = 0.085f;
param_45 = 0.07f;
let _e584 = soCap_f((&param_41), (&param_42), (&param_43), (&param_44), (&param_45));
let _e586 = (*q_4);
param_46 = _e586;
param_47 = vec2<f32>(-0.22f, 0.42f);
param_48 = vec2<f32>(-0.38f, 0.39f);
param_49 = 0.03f;
param_50 = 0.005f;
let _e587 = soCap_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50));
return min(min(min(min(_e572, _e578), _e581), _e584), _e587);
}
fn soHour_f(c_8: ptr<function, vec3<f32>>, y: ptr<function, f32>) -> vec3<f32> {
var param_51: vec3<f32>;
let _e512 = given.uOwn[5i];
if (_e512 > 0f) {
let _e514 = (*c_8);
let _e517 = given.uKind[1i];
let _e521 = (*y);
let _e527 = given.uPad;
(*c_8) = mix(_e514, (vec3<f32>(0.012f, 0.022f, 0.05f) + (((((_e517 * 0.35f) * _e517) + vec3<f32>(0.03f, 0.03f, 0.03f)) * exp((_e521 * -7f))) * (0.28f + (0.8f * _e527)))), vec3(_e512));
}
if (_e512 < 0f) {
let _e535 = (*c_8);
let _e536 = (*c_8);
param_51 = _e536;
let _e537 = soLum_f((&param_51));
let _e541 = (*y);
(*c_8) = mix(_e535, ((vec3<f32>(0.5f, 0.56f, 0.6f) * (0.35f + (0.65f * _e537))) * mix(1f, 0.55f, smoothstep(0f, 0.3f, _e541))), vec3(-(_e512)));
}
let _e548 = (*c_8);
return _e548;
}
fn soDye_f(c_9: ptr<function, vec3<f32>>, k_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_52: vec3<f32>;
let _e512 = given.uOwn[7i];
if (_e512 >= 0f) {
let _e514 = (*c_9);
return _e514;
}
let _e515 = (*c_9);
param_52 = _e515;
let _e516 = soLum_f((&param_52));
let _e517 = (*c_9);
let _e523 = (*k_1);
let _e525 = (*k_1);
return mix(_e517, ((_e523 * (((_e516 * 1.5f) / (0.8f + (0.35f * _e516))) + 0.015f)) * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e525 * 0.95f))), vec3(-(_e512)));
}
fn soAir_f(r_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_53: vec3<f32>;
var param_54: f32;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var phi_6409_: vec3<f32>;
var phi_6410_: vec3<f32>;
let _e513 = (*r_2)[1u];
let _e514 = abs(_e513);
let _e516 = (*r_2)[0u];
let _e518 = (*r_2)[2u];
let _e520 = (_e516 / max(_e518, 0.1f));
let _e521 = soB;
if (_e521 < 0.5f) {
let _e528 = given.uKind[1i];
let _e532 = given.uPad;
phi_6409_ = (mix(vec3<f32>(1.9f, 1.75f, 1.4f), vec3<f32>(0.62f, 1.05f, 1.12f), vec3(smoothstep(0f, 0.1f, _e514))) + ((((vec3<f32>(0.5f, 0.42f, 0.2f) + (_e528 * 0.9f)) * _e532) * exp((_e514 * -26f))) * (0.6f + (0.6f * exp(((-(_e520) * _e520) * 3f))))));
} else {
let _e546 = (_e520 + 0.42f);
let _e557 = (_e514 - 0.03f);
let _e561 = ((_e546 * _e546) + ((_e557 * _e557) * 3f));
let _e569 = given.uKind[1i];
let _e573 = given.uPad;
phi_6409_ = (((mix(vec3<f32>(1.5f, 0.62f, 0.42f), vec3<f32>(0.42f, 0.2f, 0.36f), vec3(smoothstep(0f, 0.12f, _e514))) * (0.45f + (0.8f * exp((((-0.42f - _e520) * _e546) * 2.2f))))) + (vec3<f32>(1.9f, 0.9f, 0.38f) * exp((_e561 * -26f)))) + (((vec3<f32>(0.5f, 0.22f, 0.12f) + (_e569 * 0.7f)) * _e573) * exp((_e514 * -22f))));
}
let _e581 = phi_6409_;
let _e584 = given.uOwn[5i];
phi_6410_ = _e581;
if (_e584 != 0f) {
param_53 = _e581;
param_54 = _e514;
let _e586 = soHour_f((&param_53), (&param_54));
phi_6410_ = _e586;
}
let _e588 = phi_6410_;
let _e591 = given.uKind[1i];
let _e594 = given.uKind[3i];
param_55 = _e588;
param_56 = mix(_e591, _e594, vec3(exp((_e514 * -9f))));
let _e600 = soDye_f((&param_55), (&param_56));
return _e600;
}
fn soSand_f(l: ptr<function, f32>) -> vec3<f32> {
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var phi_6411_: vec3<f32>;
let _e510 = soB;
if (_e510 < 0.5f) {
let _e512 = (*l);
phi_6411_ = (vec3<f32>(0.92f, 0.81f, 0.63f) * _e512);
} else {
let _e514 = (*l);
phi_6411_ = (vec3<f32>(0.42f, 0.31f, 0.33f) * _e514);
}
let _e517 = phi_6411_;
let _e520 = given.uKind[2i];
param_57 = _e517;
param_58 = (_e520 + vec3<f32>(0.12f, 0.12f, 0.12f));
let _e522 = soDye_f((&param_57), (&param_58));
return _e522;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_307_: bool;
var phi_314_: bool;
var phi_321_: bool;
let _e509 = (*uv)[0u];
let _e510 = (_e509 < 0f);
phi_307_ = _e510;
if !(_e510) {
let _e512 = (*uv)[0u];
phi_307_ = (_e512 > 1f);
}
let _e515 = phi_307_;
phi_314_ = _e515;
if !(_e515) {
let _e518 = (*uv)[1u];
phi_314_ = (_e518 < 0f);
}
let _e521 = phi_314_;
phi_321_ = _e521;
if !(_e521) {
let _e524 = (*uv)[1u];
phi_321_ = (_e524 > 1f);
}
let _e527 = phi_321_;
if _e527 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e528 = (*uv);
let _e529 = textureSample(uMapT, uMapS, _e528);
return _e529;
}
fn soPiece_f(w_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_59: vec2<f32>;
let _e510 = (*w_1)[0u];
let _e513 = (*w_1)[1u];
let _e515 = (((0.92f * _e510) / _e513) * 0.58823526f);
let _e517 = (*w_1)[1u];
let _e525 = max((abs(_e515) - 0.49f), 0f);
param_59 = vec2<f32>(clamp((_e515 + 0.5f), 0.01f, 0.99f), clamp((1f - (log((max(_e517, 1f) * 0.14285715f)) * 0.5342445f)), 0.02f, 0.97f));
let _e529 = piece_f((&param_59));
return (_e529 * exp(((-(_e525) * _e525) * 90f)));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_60: vec2<f32>;
var param_61: vec2<f32>;
let _e510 = (*p_3);
param_60 = _e510;
let _e511 = hash21_f((&param_60));
let _e512 = (*p_3);
param_61 = ((_e512 + vec2(_e511)) + vec2<f32>(17.3f, 17.3f));
let _e516 = hash21_f((&param_61));
return vec2<f32>(_e511, _e516);
}
fn soNet_f(x_2: ptr<function, vec2<f32>>) -> f32 {
var h_1: vec2<f32>;
var param_62: vec2<f32>;
var phi_6400_: f32;
var phi_6399_: f32;
var phi_6398_: i32;
var phi_6404_: f32;
var phi_6403_: f32;
var phi_6401_: i32;
var phi_6408_: f32;
var phi_6407_: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
let _e510 = (*x_2);
let _e514 = given.uTime;
let _e519 = (*x_2);
let _e527 = (*x_2);
let _e534 = (*x_2);
(*x_2) = (_e534 + (((sin(((_e510.yx * 2.3f) + (vec2<f32>(0.31f, -0.27f) * _e514))) * 0.2f) + (sin(((_e519.yx * vec2<f32>(5.3f, 4.7f)) - (vec2<f32>(0.43f, 0.37f) * _e514))) * 0.11f)) + (sin(((_e527.yx * 0.7f) + vec2<f32>(1f, 1f))) * 0.35f)));
let _e536 = (*x_2);
let _e537 = floor(_e536);
let _e538 = (*x_2);
phi_6400_ = 9f;
phi_6399_ = 9f;
phi_6398_ = -1i;
loop {
let _e541 = phi_6400_;
let _e543 = phi_6399_;
let _e545 = phi_6398_;
local_6 = _e543;
local_7 = _e541;
if (_e545 <= 1i) {
phi_6404_ = _e543;
phi_6403_ = _e541;
phi_6401_ = -1i;
loop {
let _e548 = phi_6404_;
let _e550 = phi_6403_;
let _e552 = phi_6401_;
local_8 = _e550;
local_9 = _e548;
if (_e552 <= 1i) {
let _e556 = vec2<f32>(f32(_e552), f32(_e545));
let _e557 = (_e537 + _e556);
param_62 = ((_e557 - (floor((_e557 / vec2<f32>(311f, 311f))) * vec2<f32>(311f, 311f))) + vec2<f32>(40f, 40f));
let _e563 = hash22_f((&param_62));
h_1 = _e563;
let _e566 = h_1[1u];
let _e576 = (((_e556 + vec2<f32>(0.5f, 0.5f)) + (sin((vec2((_e514 * (0.35f + (0.3f * _e566)))) + (_e563 * 6.2831855f))) * 0.42f)) - (_e538 - _e537));
let _e577 = dot(_e576, _e576);
if (_e577 < _e550) {
phi_6408_ = _e550;
phi_6407_ = _e577;
} else {
phi_6408_ = min(_e548, _e577);
phi_6407_ = _e550;
}
let _e581 = phi_6408_;
let _e583 = phi_6407_;
local_10 = _e581;
local_11 = _e583;
continue;
} else {
break;
}
continuing {
let _e602 = local_10;
phi_6404_ = _e602;
let _e605 = local_11;
phi_6403_ = _e605;
phi_6401_ = (_e552 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e595 = local_8;
phi_6400_ = _e595;
let _e598 = local_9;
phi_6399_ = _e598;
phi_6398_ = (_e545 + 1i);
}
}
let _e587 = local_6;
let _e590 = local_7;
return (sqrt(_e587) - sqrt(_e590));
}
fn soN_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
let _e513 = (*p_4);
let _e514 = floor(_e513);
let _e515 = (*p_4);
let _e516 = (_e515 - _e514);
f = ((_e516 * _e516) * (vec2<f32>(3f, 3f) - (_e516 * 2f)));
let _e521 = (_e514 + vec2<f32>(1f, 1f));
let _e526 = vec4<f32>(_e514.x, _e514.y, _e521.x, _e521.y);
let _e530 = (_e526 - (floor((_e526 / vec4<f32>(311f, 311f, 311f, 311f))) * vec4<f32>(311f, 311f, 311f, 311f)));
param_63 = _e530.xy;
let _e532 = hash21_f((&param_63));
param_64 = _e530.zy;
let _e534 = hash21_f((&param_64));
let _e536 = f[0u];
param_65 = _e530.xw;
let _e539 = hash21_f((&param_65));
param_66 = _e530.zw;
let _e541 = hash21_f((&param_66));
let _e542 = f[0u];
let _e545 = f[1u];
return mix(mix(_e532, _e534, _e536), mix(_e539, _e541, _e542), _e545);
}
fn soFloor_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var x_3: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var pc: vec4<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: vec3<f32>;
var phi_6480_: vec3<f32>;
var phi_6482_: vec3<f32>;
var phi_6483_: vec3<f32>;
var phi_6484_: f32;
var phi_6485_: f32;
var phi_6489_: vec3<f32>;
var phi_6491_: vec3<f32>;
var phi_6490_: i32;
var phi_6492_: f32;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
let _e540 = (*ro)[1u];
let _e542 = (*rd)[1u];
let _e545 = (_e540 / max(-(_e542), 0.001f));
let _e546 = (*ro);
let _e547 = (*rd);
let _e550 = (_e546 + (_e547 * _e545)).xz;
x_3 = _e550;
let _e551 = (*px);
let _e554 = (*ro)[1u];
let _e555 = (((_e551 * _e545) * _e545) / _e554);
let _e557 = x_3[1u];
param_67 = (_e550 * 0.7f);
let _e560 = soN_f((&param_67));
let _e564 = x_3[0u];
param_68 = (_e550 * 2.3f);
let _e568 = soN_f((&param_68));
let _e570 = ((((_e557 * 5.2f) + (1.6f * _e560)) + (_e564 * 0.8f)) + (0.8f * _e568));
let _e575 = (sin(_e570) * exp((_e555 * -5f)));
param_69 = (_e550 * 60f);
let _e577 = soN_f((&param_69));
param_70 = (_e550 * 9f);
let _e583 = soN_f((&param_70));
param_71 = ((_e550 * 0.22f) + vec2<f32>(3f, 3f));
let _e591 = soN_f((&param_71));
param_72 = (_e550 * vec2<f32>(0.6f, 0.9f));
let _e594 = soN_f((&param_72));
let _e596 = ((_e591 * 0.6f) + (_e594 * 0.4f));
let _e597 = soSlide;
let _e603 = soB;
let _e607 = (((_e550 + (_e597 * 0.35f)) + vec2<f32>(0f, (_e575 * 0.03f))) * select(vec2<f32>(0.5f, 0.8f), vec2<f32>(0.85f, 0.8f), vec2((_e603 < 0.5f))));
param_73 = _e607;
let _e608 = soNet_f((&param_73));
let _e611 = given.uTime;
param_74 = ((_e607 * 1.9f) + vec2((_e611 * 0.11f)));
let _e615 = soN_f((&param_74));
let _e618 = given.uTone;
let _e637 = soSlide;
param_75 = (((_e550 * 0.3f) + (_e637 * 0.4f)) + vec2((_e611 * 0.02f)));
let _e643 = soN_f((&param_75));
let _e647 = (mix(0.38f, (((1.15f * exp((-(_e608) / (mix(0.12f, 0.06f, _e618) * (0.35f + (1.5f * _e615)))))) * (0.35f + (0.9f * _e615))) + (0.6f * exp((_e608 * -3.4f)))), exp((_e555 * -2.6f))) * (0.15f + (1.5f * smoothstep(0.1f, 0.9f, _e643))));
param_76 = _e550;
let _e648 = soPiece_f((&param_76));
pc = _e648;
let _e651 = pc[3u];
let _e654 = (_e648.xyz / vec3(max(_e651, 0.02f)));
let _e655 = pc[3u];
let _e657 = clamp((_e655 * 1.3f), 0f, 1f);
let _e659 = given.uTexture;
let _e664 = (1f + (((0.25f + (1.2f * _e659)) * (((_e577 - 0.5f) * exp((_e555 * -60f))) + ((_e583 - 0.5f) * exp((_e555 * -9f))))) * 0.5f));
let _e665 = soB;
if (_e665 < 0.5f) {
let _e668 = (vec3<f32>(0.66f, 0.65f, 0.58f) + (vec3<f32>(1.9f, 1.75f, 1.3f) * _e647));
param_77 = 1f;
let _e678 = soSand_f((&param_77));
phi_6480_ = ((((_e678 * (0.88f + (0.24f * _e596))) * (1f + (0.1f * _e575))) * _e664) * mix(_e668, ((_e668 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e654 * 1.1f))) + ((_e654 * _e647) * 0.7f)), vec3((0.85f * _e657))));
} else {
let _e687 = x_3[0u];
let _e688 = x_3[1u];
let _e690 = (_e687 / max(_e688, 1f));
let _e708 = ((vec3<f32>(0.11f, 0.12f, 0.22f) + (((vec3<f32>(1.75f, 0.68f, 0.38f) * clamp((0.5f + (0.6f * _e575)), 0f, 1f)) * smoothstep(0.15f, 0.85f, _e596)) * (0.35f + (1.1f * exp((((-0.42f - _e690) * (_e690 + 0.42f)) * 2.5f)))))) + ((vec3<f32>(0.7f, 0.42f, 0.38f) * _e647) * 0.6f));
param_78 = 1f;
let _e719 = soSand_f((&param_78));
phi_6480_ = ((_e719 * _e664) * mix(_e708, ((_e708 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e654 * 1.1f))) + (_e654 * (0.15f + (_e647 * 0.5f)))), vec3((0.75f * _e657))));
}
let _e723 = phi_6480_;
let _e726 = given.uOwn[5i];
phi_6482_ = _e723;
if (_e726 > 0f) {
param_79 = 1f;
let _e728 = soSand_f((&param_79));
let _e735 = given.uKind[0i];
phi_6482_ = mix(_e723, (_e728 * (((vec3<f32>(0.02f, 0.026f, 0.04f) + ((_e654 * 0.02f) * _e657)) * _e664) + (((_e735 * 0.06f) + ((_e654 * 0.08f) * _e657)) * (0.5f + (_e647 * 0.6f))))), vec3(_e726));
}
let _e748 = phi_6482_;
phi_6483_ = _e748;
if (_e726 < 0f) {
param_80 = _e748;
let _e750 = soLum_f((&param_80));
phi_6483_ = mix(_e748, (vec3<f32>(0.3f, 0.32f, 0.33f) * (0.35f + (0.8f * _e750))), vec3(-(_e726)));
}
let _e758 = phi_6483_;
let _e761 = given.uKind[2i];
param_81 = _e758;
param_82 = (_e761 + vec3<f32>(0.12f, 0.12f, 0.12f));
let _e763 = soDye_f((&param_81), (&param_82));
let _e766 = given.uOwn[6i];
let _e768 = smoothstep(0.1f, 0.7f, -(_e766));
let _e769 = soMan;
let _e771 = (_e550 - _e769.xz);
let _e772 = soB;
if (_e772 < 0.5f) {
param_83 = _e771;
param_84 = vec2<f32>(0f, 0f);
param_85 = vec2<f32>(-1.9f, -1.5f);
param_86 = 0.34f;
param_87 = 0.24f;
let _e774 = soCap_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
phi_6484_ = _e774;
} else {
param_88 = _e771;
param_89 = vec2<f32>(0f, 0f);
param_90 = vec2<f32>(5.4f, -11f);
param_91 = 0.13f;
param_92 = 0.26f;
let _e775 = soCap_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
phi_6484_ = _e775;
}
let _e777 = phi_6484_;
let _e780 = (_e555 * 0.5f);
let _e785 = soB;
if (_e785 < 0.5f) {
phi_6485_ = 1f;
} else {
let _e787 = length(_e771);
phi_6485_ = exp((_e787 * -0.06f));
}
let _e792 = phi_6485_;
let _e801 = (_e763 * (1f - ((((0.8f * (1f - smoothstep((-0.1f - (_e555 * 0.2f)), (0.12f + _e780), _e777))) * _e792) * (1f - _e768)) * (1f - (0.8f * max(_e726, 0f))))));
phi_6489_ = _e801;
if (_e768 > 0f) {
let _e803 = soBoat;
let _e807 = (((_e550 - _e803.xz) - vec2<f32>(0f, 1f)) * vec2<f32>(0.3125f, 0.6666667f));
let _e809 = dot(_e807, _e807);
phi_6489_ = (_e801 * (1f - ((0.45f * _e768) * exp((_e809 * -1.6f)))));
}
let _e817 = phi_6489_;
let _e820 = given.uOwn[7i];
if (_e820 > 0f) {
soV = ((_e570 * 0.5263158f) + (_e575 * 0.2f));
soVw = (_e555 * 2.7f);
}
let _e826 = soB;
let _e831 = given.uMic;
let _e834 = dot(_e771, _e771);
phi_6491_ = (_e817 + (((select(vec3<f32>(1.2f, 0.6f, 0.3f), vec3<f32>(1.1f, 0.9f, 0.5f), vec3((_e826 < 0.5f))) * _e831) * 1.1f) * exp((_e834 * -0.06f))));
phi_6490_ = 0i;
loop {
let _e841 = phi_6491_;
let _e843 = phi_6490_;
local_12 = _e841;
if (_e843 < 2i) {
let _e845 = (_e843 == 0i);
if _e845 {
let _e847 = given.uHits;
phi_6492_ = _e847;
} else {
let _e849 = given.uCue;
phi_6492_ = _e849;
}
let _e851 = phi_6492_;
let _e852 = soHit;
let _e853 = soCol;
let _e858 = length((_e550 - select(_e853, _e852, vec3(_e845)).xz));
let _e865 = (((_e858 - (select(3.6f, 2.2f, _e845) * (1f - _e851))) - 0.35f) / (0.16f + _e780));
local_13 = (_e841 * (1f + (_e851 * ((0.8f * exp((-(_e865) * _e865))) + (0.55f * exp(((-(_e858) * _e858) * 0.16f)))))));
continue;
} else {
break;
}
continuing {
let _e905 = local_13;
phi_6491_ = _e905;
phi_6490_ = (_e843 + 1i);
}
}
let _e881 = (*rd)[0u];
let _e883 = (*rd)[2u];
param_93 = vec3<f32>(_e881, 0f, _e883);
let _e885 = soAir_f((&param_93));
let _e888 = given.uSpace;
let _e895 = local_12;
return mix(_e895, _e885, vec3((1f - exp((-(_e545) * mix(0.012f, 0.02f, _e888))))));
}
fn soEnv_f(r_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_94: vec3<f32>;
var param_95: f32;
let _e510 = (*r_3);
param_94 = _e510;
let _e511 = soAir_f((&param_94));
let _e513 = (*r_3)[1u];
if (_e513 > 0f) {
return (_e511 * 0.6f);
}
let _e516 = (*r_3)[1u];
let _e518 = max(-(_e516), 0.02f);
let _e520 = soB;
param_95 = select(0.6f, 1.05f, (_e520 < 0.5f));
let _e523 = soSand_f((&param_95));
let _e527 = (*r_3)[1u];
return mix(_e511, _e523, vec3((exp((-0.072f / _e518)) * smoothstep(0f, 0.12f, -(_e527)))));
}
fn soSlab_f(x_4: ptr<function, vec2<f32>>, like: ptr<function, vec2<f32>>) -> f32 {
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var phi_6414_: f32;
var phi_6413_: f32;
var phi_6412_: i32;
var phi_6418_: f32;
var phi_6417_: f32;
var phi_6415_: i32;
var phi_6422_: f32;
var phi_6421_: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
let _e512 = (*x_4);
param_96 = (_e512 * 1.3f);
let _e514 = soN_f((&param_96));
let _e515 = (*x_4);
param_97 = ((_e515 * 1.3f) + vec2<f32>(9f, 9f));
let _e518 = soN_f((&param_97));
let _e522 = (*x_4);
(*x_4) = (_e522 + ((vec2<f32>(_e514, _e518) - vec2<f32>(0.5f, 0.5f)) * 0.35f));
let _e524 = (*x_4);
let _e525 = floor(_e524);
let _e526 = (*x_4);
(*like) = vec2<f32>(0.5f, 0.5f);
phi_6414_ = 9f;
phi_6413_ = 9f;
phi_6412_ = -1i;
loop {
let _e529 = phi_6414_;
let _e531 = phi_6413_;
let _e533 = phi_6412_;
local_14 = _e531;
local_15 = _e529;
if (_e533 <= 1i) {
phi_6418_ = _e531;
phi_6417_ = _e529;
phi_6415_ = -1i;
loop {
let _e536 = phi_6418_;
let _e538 = phi_6417_;
let _e540 = phi_6415_;
local_16 = _e538;
local_17 = _e536;
if (_e540 <= 1i) {
let _e544 = vec2<f32>(f32(_e540), f32(_e533));
let _e545 = (_e525 + _e544);
param_98 = ((_e545 - (floor((_e545 / vec2<f32>(311f, 311f))) * vec2<f32>(311f, 311f))) + vec2<f32>(40f, 40f));
let _e551 = hash22_f((&param_98));
let _e556 = (((_e544 + vec2<f32>(0.5f, 0.5f)) + ((_e551 - vec2<f32>(0.5f, 0.5f)) * 0.8f)) - (_e526 - _e525));
let _e557 = dot(_e556, _e556);
if (_e557 < _e538) {
(*like) = _e551;
phi_6422_ = _e538;
phi_6421_ = _e557;
} else {
phi_6422_ = min(_e536, _e557);
phi_6421_ = _e538;
}
let _e561 = phi_6422_;
let _e563 = phi_6421_;
local_18 = _e561;
local_19 = _e563;
continue;
} else {
break;
}
continuing {
let _e582 = local_18;
phi_6418_ = _e582;
let _e585 = local_19;
phi_6417_ = _e585;
phi_6415_ = (_e540 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e575 = local_16;
phi_6414_ = _e575;
let _e578 = local_17;
phi_6413_ = _e578;
phi_6412_ = (_e533 + 1i);
}
}
let _e567 = local_14;
let _e570 = local_15;
return (sqrt(_e567) - sqrt(_e570));
}
fn soUp_f(x_5: ptr<function, f32>) -> f32 {
let _e508 = (*x_5);
return max(_e508, 0f);
}
fn soSea_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, px_1: ptr<function, f32>, cover: ptr<function, f32>) -> vec3<f32> {
var q_5: vec3<f32>;
var g_1: vec2<f32>;
var param_99: vec2<f32>;
var param_100: i32;
var param_101: f32;
var param_102: vec2<f32>;
var q_6: vec3<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: i32;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
var like_1: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var n_2: vec3<f32>;
var pc_1: vec4<f32>;
var param_112: vec2<f32>;
var param_113: vec3<f32>;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec2<f32>;
var param_123: vec3<f32>;
var param_124: vec2<f32>;
var param_125: vec3<f32>;
var param_126: f32;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: vec3<f32>;
var param_132: vec3<f32>;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: f32;
var param_145: vec3<f32>;
var phi_6424_: f32;
var phi_6423_: i32;
var phi_6431_: f32;
var phi_6428_: f32;
var phi_6426_: f32;
var phi_6425_: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var phi_6432_: f32;
var phi_6455_: f32;
var phi_6445_: f32;
var phi_6433_: i32;
var phi_6475_: f32;
var phi_6434_: vec3<f32>;
var phi_6435_: vec3<f32>;
var phi_6436_: vec3<f32>;
var phi_6437_: vec3<f32>;
var phi_6439_: vec3<f32>;
var local_24: f32;
var local_25: f32;
var phi_6447_: vec3<f32>;
var phi_6470_: vec3<f32>;
var phi_6457_: f32;
var phi_6473_: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
let _e564 = soH;
let _e566 = soH;
let _e567 = soSwell;
let _e570 = soDeep;
let _e571 = ((_e566 - (1.75f * _e567)) - _e570);
let _e573 = (*ro_1)[1u];
let _e576 = (*rd_1)[1u];
let _e577 = ((_e571 - _e573) / _e576);
let _e578 = (*ro_1)[1u];
let _e580 = (*rd_1)[1u];
let _e581 = (((_e564 - 0.02f) - _e578) / _e580);
(*cover) = 0f;
let _e582 = soEdge;
if (_e577 > _e582) {
return vec3<f32>(0f, 0f, 0f);
}
let _e584 = max(_e577, 2.5f);
let _e585 = soH;
phi_6424_ = _e584;
phi_6423_ = 0i;
phi_6431_ = (_e571 - _e585);
phi_6428_ = _e584;
phi_6426_ = 0f;
loop {
let _e588 = phi_6424_;
let _e590 = phi_6423_;
let _e592 = phi_6431_;
let _e594 = phi_6428_;
let _e596 = phi_6426_;
local_20 = _e592;
local_21 = _e592;
local_22 = _e594;
local_23 = _e588;
local_29 = _e588;
let _e597 = soFew;
phi_6425_ = _e596;
if (_e590 < (20i - (9i * _e597))) {
let _e601 = (*ro_1);
let _e602 = (*rd_1);
let _e604 = (_e601 + (_e602 * _e588));
q_5 = _e604;
let _e606 = q_5[1u];
let _e607 = soH;
param_99 = _e604.xz;
param_100 = 3i;
param_101 = 1f;
let _e610 = soHang_f((&param_99), (&param_100), (&param_101), (&param_102));
let _e611 = param_102;
g_1 = _e611;
let _e613 = soSwell;
let _e615 = (((_e606 - _e607) + _e610) + (0.06f * _e613));
local_27 = _e615;
local_28 = _e615;
if ((_e615 > 0f) || (_e588 > _e581)) {
phi_6425_ = _e615;
break;
}
let _e620 = (*rd_1)[1u];
local_26 = (_e588 + max((-(_e615) / (_e620 + 0.7f)), (0.004f * _e588)));
continue;
} else {
break;
}
continuing {
let _e1358 = local_26;
phi_6424_ = _e1358;
phi_6423_ = (_e590 + 1i);
let _e1362 = local_27;
phi_6431_ = _e1362;
phi_6428_ = _e588;
let _e1366 = local_28;
phi_6426_ = _e1366;
}
}
let _e628 = phi_6425_;
let _e1374 = local_29;
phi_6432_ = _e1374;
if (_e628 > 0f) {
let _e631 = local_20;
let _e635 = local_21;
let _e639 = local_22;
let _e641 = local_23;
phi_6432_ = mix(_e639, _e641, clamp((_e635 / min((_e631 - _e628), -0.0001f)), 0f, 1f));
}
let _e644 = phi_6432_;
let _e645 = min(_e644, _e581);
let _e646 = (*ro_1);
let _e647 = (*rd_1);
let _e649 = (_e646 + (_e647 * _e645));
q_6 = _e649;
let _e650 = soEdge;
let _e652 = q_6[0u];
let _e655 = given.uTime;
let _e661 = q_6[0u];
let _e667 = ((_e650 + (1.6f * sin(((_e652 * 0.31f) + (_e655 * 0.11f))))) + (0.9f * sin(((_e661 * 0.83f) - (_e655 * 0.15f)))));
let _e669 = q_6[2u];
let _e671 = (*px_1);
let _e672 = q_6[2u];
let _e674 = q_6[2u];
let _e676 = soH;
(*cover) = smoothstep(0f, 1f, ((_e667 - _e669) / (0.2f + ((((_e671 * _e672) * _e674) / _e676) * 1.2f))));
let _e682 = (*cover);
if (_e682 <= 0f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e684 = soFew;
let _e687 = soB;
let _e690 = given.uHigh;
let _e697 = _e649.xz;
let _e699 = soSlide;
param_103 = (((_e697 * 0.19f) - (_e699 * 0.2f)) + vec2((_e655 * 0.02f)));
let _e705 = soN_f((&param_103));
param_104 = _e697;
param_105 = (9i - (3i * _e684));
param_106 = (((mix(0.4f, 0.75f, _e687) + (1.1f * _e690)) / (1f + ((0.0025f * _e645) * _e645))) * (0.3f + (1.6f * smoothstep(0.25f, 0.8f, _e705))));
let _e710 = soHang_f((&param_104), (&param_105), (&param_106), (&param_107));
let _e711 = param_107;
let _e715 = (1f / (1f + ((0.0011f * _e645) * _e645)));
let _e716 = soTongue;
let _e717 = (_e710 - _e716);
g_1 = (_e711 * mix(0.5f, 1f, _e715));
let _e722 = given.uOwn[1i];
param_108 = _e722;
let _e723 = soUp_f((&param_108));
param_109 = -(_e722);
let _e725 = soUp_f((&param_109));
like_1 = vec2<f32>(0.5f, 0.5f);
let _e726 = (_e723 > 0f);
phi_6455_ = 0f;
if _e726 {
let _e727 = soSlide;
param_110 = ((_e697 + _e727) * 0.22f);
let _e730 = soSlab_f((&param_110), (&param_111));
let _e731 = param_111;
like_1 = _e731;
let _e733 = like_1[0u];
let _e736 = given.uLow;
let _e738 = ((0.04f * _e733) * (0.5f + _e736));
let _e741 = (*px_1);
let _e747 = (_e723 * (1f - smoothstep((0.012f + _e738), ((_e738 + 0.037f) + ((_e741 * _e645) * 0.5f)), _e730)));
let _e748 = g_1;
g_1 = mix(_e748, (((_e731 - vec2<f32>(0.5f, 0.5f)) * 0.42f) + (_e748 * 0.12f)), vec2((_e723 * (1f - (0.7f * _e747)))));
phi_6455_ = _e747;
}
let _e759 = phi_6455_;
phi_6445_ = 0f;
phi_6433_ = 0i;
loop {
let _e761 = phi_6445_;
let _e763 = phi_6433_;
local_24 = _e761;
local_25 = _e761;
if (_e763 < 2i) {
let _e765 = (_e763 == 0i);
if _e765 {
let _e767 = given.uHits;
phi_6475_ = _e767;
} else {
let _e769 = given.uCue;
phi_6475_ = _e769;
}
let _e771 = phi_6475_;
let _e772 = soHit;
let _e773 = soCol;
let _e777 = (_e697 - select(_e773, _e772, vec3(_e765)).xz);
let _e778 = length(_e777);
let _e779 = (_e778 + 0.001f);
let _e783 = (_e779 - (select(5.5f, 3.2f, _e765) * (1f - _e771)));
let _e784 = (_e783 - 0.3f);
let _e804 = g_1;
g_1 = (_e804 + (((((_e777 / vec2(_e779)) * 0.6f) * _e771) * sin((_e784 * 3.4f))) * exp((((0.3f - _e783) * _e784) * 1.2f))));
local_30 = (_e761 + (_e771 * exp((((-0.001f - _e778) * _e779) * select(0.07f, 0.16f, _e765)))));
continue;
} else {
break;
}
continuing {
let _e1378 = local_30;
phi_6445_ = _e1378;
phi_6433_ = (_e763 + 1i);
}
}
let _e807 = (*rd_1);
let _e809 = (*rd_1);
let _e813 = (_e807.xz / vec2(length(_e809.xz)));
let _e814 = g_1;
let _e815 = dot(_e814, _e813);
let _e816 = (*rd_1)[1u];
let _e818 = (*rd_1);
let _e822 = (((0.6f * _e816) / length(_e818.xz)) + 0.01f);
if (_e815 < 0f) {
let _e832 = g_1;
g_1 = (_e832 + (_e813 * ((_e815 / sqrt((1f + ((_e815 * _e815) / (_e822 * _e822))))) - _e815)));
}
let _e835 = g_1[0u];
let _e837 = g_1[1u];
let _e840 = -(normalize(vec3<f32>(_e835, 1f, _e837)));
n_2 = _e840;
let _e841 = (*rd_1);
let _e844 = clamp(-(dot(_e841, _e840)), 0f, 1f);
let _e847 = max(_e844, (0.15f * (1f - _e715)));
let _e848 = (1f - _e847);
let _e855 = (*rd_1);
let _e857 = (*rd_1);
let _e858 = reflect(_e857, _e840);
let _e859 = soSun;
let _e861 = clamp(dot(refract(_e855, _e840, 0.75f), _e859), 0f, 1f);
let _e862 = (_e861 * _e861);
let _e865 = (((_e862 * _e862) * _e862) * _e862);
let _e868 = (((_e865 * _e865) * _e865) * _e865);
let _e869 = soSwell;
let _e871 = soTongue;
let _e874 = smoothstep(0.35f, 1.5f, ((_e717 / _e869) + (0.25f * _e871)));
let _e875 = g_1;
param_112 = (_e697 + (_e875 * 2f));
let _e878 = soPiece_f((&param_112));
pc_1 = _e878;
let _e881 = pc_1[3u];
let _e884 = (_e878.xyz / vec3(max(_e881, 0.02f)));
let _e885 = soB;
if (_e885 < 0.5f) {
phi_6434_ = ((mix(vec3<f32>(0f, 0.11f, 0.15f), vec3<f32>(0.06f, 0.55f, 0.55f), vec3(_e865)) + (((vec3<f32>(0.75f, 1f, 0.8f) * _e868) * 0.7f) + ((((vec3<f32>(1.6f, 1.6f, 1.3f) * _e868) * _e868) * _e868) * _e868))) + ((vec3<f32>(0.05f, 0.42f, 0.33f) * _e874) * (0.35f + (0.65f * _e848))));
} else {
let _e907 = clamp(((dot(_e840, vec3<f32>(0.5f, -0.1f, -0.86f)) * 1.9f) - 0.1f), 0f, 1f);
let _e910 = soSwell;
let _e912 = soTongue;
let _e922 = clamp(dot(_e858, vec3<f32>(-0.42f, -0.02f, 0.907f)), 0f, 1f);
let _e925 = (((_e922 * _e922) * _e922) * _e922);
let _e928 = (((_e925 * _e925) * _e925) * _e925);
phi_6434_ = (((mix(vec3<f32>(0.006f, 0.038f, 0.06f), vec3<f32>(0.05f, 0.19f, 0.235f), vec3(_e865)) + ((((vec3<f32>(2.6f, 0.62f, 0.36f) * smoothstep(0.85f, 1.75f, ((_e717 / _e910) + (0.45f * _e912)))) * ((_e907 * _e907) + 0.08f)) * _e848) * _e848)) + ((vec3<f32>(1.3f, 0.5f, 0.34f) * (((0.1f * _e925) * _e925) + ((2.2f * _e928) * _e928))) * (1.15f - _e847))) + ((vec3<f32>(0.03f, 0.2f, 0.19f) * _e874) * (0.3f + (0.7f * _e848))));
}
let _e944 = phi_6434_;
let _e947 = given.uOwn[5i];
phi_6435_ = _e944;
if (_e947 > 0f) {
let _e949 = soSwell;
let _e951 = soTongue;
let _e954 = smoothstep(0.5f, 1.6f, ((_e717 / _e949) + (0.5f * _e951)));
let _e957 = given.uKind[0i];
let _e961 = pc_1[3u];
let _e970 = soB;
let _e984 = given.uEnergy;
phi_6435_ = mix(_e944, (((vec3<f32>(0.004f, 0.012f, 0.026f) + (vec3<f32>(0.02f, 0.05f, 0.08f) * _e865)) + (((vec3<f32>(0.6f, 0.75f, 0.85f) * _e868) * (0.2f + (0.8f * _e868))) * (1f - (0.6f * _e970)))) + ((((_e957 * (vec3<f32>(0.35f, 0.35f, 0.35f) + _e957)) + ((_e884 * _e884) * _e961)) * (((_e954 * _e954) * (0.5f + (1.1f * _e848))) + ((0.07f * _e848) * _e848))) * (0.6f + (0.8f * _e984)))), vec3(_e947));
}
let _e992 = phi_6435_;
phi_6436_ = _e992;
if (_e947 < 0f) {
param_113 = _e992;
let _e994 = soLum_f((&param_113));
phi_6436_ = mix(_e992, (vec3<f32>(0.2f, 0.26f, 0.29f) * ((0.25f + (0.9f * _e994)) + ((0.6f * _e848) * _e874))), vec3(-(_e947)));
}
let _e1005 = phi_6436_;
let _e1008 = given.uKind[0i];
let _e1011 = given.uKind[1i];
let _e1013 = soSlide;
param_114 = ((_e697 * 0.09f) + (_e1013 * 0.1f));
let _e1016 = soN_f((&param_114));
let _e1022 = given.uKind[3i];
param_115 = _e1005;
param_116 = mix(mix(_e1008, _e1011, vec3(smoothstep(0.25f, 0.8f, _e1016))), _e1022, vec3((_e874 * 0.55f)));
let _e1026 = soDye_f((&param_115), (&param_116));
phi_6439_ = _e1026;
if _e726 {
let _e1028 = like_1[1u];
let _e1035 = soSlide;
param_117 = ((_e697 * 1.7f) + (_e1035 * 1.7f));
let _e1038 = soN_f((&param_117));
let _e1041 = ((mix(vec3<f32>(0.16f, 0.4f, 0.46f), vec3<f32>(0.62f, 0.78f, 0.78f), vec3(_e1028)) * (0.35f + (0.75f * _e862))) * (0.8f + (0.4f * _e1038)));
let _e1042 = soB;
phi_6437_ = _e1041;
if (_e1042 > 0.5f) {
phi_6437_ = ((_e1041.zxy * vec3<f32>(0.8f, 0.55f, 0.65f)) * 0.75f);
}
let _e1048 = phi_6437_;
let _e1049 = like_1[1u];
param_118 = _e1048;
param_119 = (0.5f - (0.5f * _e1049));
let _e1052 = soHour_f((&param_118), (&param_119));
let _e1057 = like_1[1u];
param_120 = (_e1052 + (_e1048 * (max(_e947, 0f) * 0.05f)));
param_121 = mix(_e1008, _e1011, vec3(_e1057));
let _e1060 = soDye_f((&param_120), (&param_121));
phi_6439_ = mix(_e1026, _e1060, vec3((0.8f * _e723)));
}
let _e1065 = phi_6439_;
let _e1066 = pc_1[3u];
let _e1070 = soSlide;
param_122 = ((_e697 * 0.3f) + (_e1070 * 0.3f));
let _e1073 = soN_f((&param_122));
let _e1076 = (clamp((_e1066 * 1.3f), 0f, 1f) * (0.55f + (0.45f * _e1073)));
let _e1082 = given.uEnergy;
let _e1090 = soB;
let _e1096 = given.uKind[4i];
let _e1100 = local_24;
let _e1103 = (mix(_e1065, ((_e1065 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e884 * 1.1f))) + ((_e884 * _e884) * (0.2f + (0.6f * _e1082)))), vec3((0.85f * _e1076))) + (((select(vec3<f32>(0.7f, 0.3f, 0.22f), vec3<f32>(0.45f, 0.8f, 0.65f), vec3((_e1090 < 0.5f))) * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e1096)) * _e1100) * 0.7f));
param_123 = _e858;
let _e1104 = soEnv_f((&param_123));
let _e1106 = mix(_e1103, _e1104, vec3((0.02f + (((((0.98f * _e848) * _e848) * _e848) * _e848) * _e848))));
phi_6447_ = _e1106;
if (_e725 > 0f) {
let _e1108 = soB;
let _e1115 = clamp((0.22f + (1.4f * dot(_e840, select(vec3<f32>(-0.75f, -0.2f, 0.63f), vec3<f32>(0.62f, -0.55f, 0.56f), vec3((_e1108 < 0.5f)))))), 0f, 1f);
let _e1116 = soSlide;
param_124 = ((_e697 + _e1116) * 14f);
let _e1119 = soN_f((&param_124));
let _e1123 = soB;
let _e1132 = soB;
let _e1137 = n_2[1u];
param_125 = (((select(vec3<f32>(0.95f, 0.46f, 0.36f), vec3<f32>(1.25f, 1.02f, 0.74f), vec3((_e1123 < 0.5f))) * (((_e1115 * _e1115) * 1.05f) + 0.12f)) * (0.85f + ((0.3f * _e1119) * _e715))) + ((select(vec3<f32>(0.07f, 0.05f, 0.13f), vec3<f32>(0.1f, 0.17f, 0.2f), vec3((_e1132 < 0.5f))) * clamp(-(_e1137), 0f, 1f)) * 0.5f));
param_126 = 0.1f;
let _e1143 = soHour_f((&param_125), (&param_126));
let _e1145 = n_2[0u];
param_127 = _e1143;
param_128 = mix(_e1008, _e1011, vec3((0.5f + (0.5f * _e1145))));
let _e1150 = soDye_f((&param_127), (&param_128));
let _e1161 = local_25;
phi_6447_ = mix(_e1106, (mix(_e1150, ((_e1150 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e884 * 1.2f))) + ((_e884 * 0.3f) * _e884)), vec3((0.75f * _e1076))) + (_e1096 * (_e1161 * 0.4f))), vec3(_e725));
}
let _e1168 = phi_6447_;
phi_6470_ = _e1168;
if _e726 {
let _e1172 = soB;
param_129 = select(vec3<f32>(2.1f, 0.9f, 0.55f), vec3<f32>(1.5f, 1.75f, 1.6f), vec3((_e1172 < 0.5f)));
param_130 = 0f;
let _e1176 = soHour_f((&param_129), (&param_130));
param_131 = _e1176;
param_132 = (_e1022 + vec3<f32>(0.15f, 0.15f, 0.15f));
let _e1178 = soDye_f((&param_131), (&param_132));
param_133 = ((_e697 * 0.25f) + vec2((_e655 * 0.05f)));
let _e1184 = soN_f((&param_133));
phi_6470_ = ((mix(_e1168, _e1103, vec3((0.75f * _e723))) + (((_e1178 * _e759) * (0.35f + (0.65f * _e1184))) * (1f + max(_e947, 0f)))) + (((_e884 * _e759) * _e1076) * 0.6f));
}
let _e1197 = phi_6470_;
let _e1198 = soSwell;
let _e1201 = (smoothstep(0.75f, 1.35f, (_e717 / _e1198)) * _e715);
phi_6457_ = _e1201;
if (_e722 != 0f) {
phi_6457_ = (_e1201 * (1f - abs(_e722)));
}
let _e1207 = phi_6457_;
let _e1210 = given.uOwn[3i];
let _e1213 = given.uOwn[4i];
let _e1218 = (_e1207 * (1f - clamp((1.6f * max(_e1210, _e1213)), 0f, 1f)));
phi_6473_ = _e1197;
if (_e1218 > 0.01f) {
let _e1220 = soSlide;
let _e1222 = g_1;
let _e1224 = ((_e697 + _e1220) + (_e1222 * 0.7f));
let _e1225 = _e1224.yx;
let _e1234 = (_e1224 + ((sin(((_e1225 * vec2<f32>(2.3f, 2.9f)) + vec2<f32>(1f, 1f))) * 0.17f) + (sin((_e1225 * vec2<f32>(6.1f, 5.3f))) * 0.07f)));
param_134 = 1.1f;
let _e1235 = rot_f((&param_134));
param_135 = ((_e1235 * _e1234) * 3.8f);
let _e1238 = soN_f((&param_135));
param_136 = 0.5f;
let _e1240 = rot_f((&param_136));
param_137 = (((_e1240 * _e1234) * 9f) + vec2<f32>(7f, 7f));
let _e1244 = soN_f((&param_137));
let _e1247 = (0.5f * (_e1238 + _e1244));
let _e1248 = (*px_1);
let _e1263 = soB;
param_138 = select(vec3<f32>(1.3f, 0.66f, 0.52f), vec3<f32>(1.4f, 1.45f, 1.3f), vec3((_e1263 < 0.5f)));
param_139 = (_e1022 + vec3<f32>(0.2f, 0.2f, 0.2f));
let _e1268 = soDye_f((&param_138), (&param_139));
param_140 = (_e1234 * 0.8f);
let _e1276 = soN_f((&param_140));
let _e1279 = soB;
phi_6473_ = mix(_e1197, (_e1268 * mix(vec3<f32>(1f, 1f, 1f), (_e1008 * 0.8f), vec3(max(_e947, 0f)))), vec3((((_e1218 * mix((((1f - smoothstep(0f, 0.07f, abs((_e1247 - 0.5f)))) * 0.6f) + (0.15f * smoothstep(0.46f, 0.75f, _e1247))), 0.26f, smoothstep(0.1f, 0.5f, (((4.2f * _e1248) * _e645) / max(_e844, 0.05f))))) * smoothstep(0.25f, 0.65f, _e1276)) * select(0.34f, 0.6f, (_e1279 < 0.5f)))));
}
let _e1286 = phi_6473_;
let _e1289 = given.uOwn[7i];
if (_e1289 > 0f) {
let _e1291 = q_6[2u];
let _e1293 = soSlide[1u];
let _e1298 = q_6[0u];
soV = ((((_e1291 + _e1293) * 1.1f) + (2.6f * _e710)) + (0.25f * _e1298));
let _e1301 = (*px_1);
let _e1305 = soH;
let _e1306 = (*ro_1)[1u];
soVw = ((((_e1301 * _e645) * _e645) * 1.1f) / (_e1305 - _e1306));
}
let _e1309 = q_6[2u];
param_141 = -(_e1213);
let _e1313 = soUp_f((&param_141));
let _e1318 = soB;
param_142 = select(vec3<f32>(1.6f, 0.7f, 0.4f), vec3<f32>(0.5f, 1f, 0.85f), vec3((_e1318 < 0.5f)));
param_143 = _e1022;
let _e1322 = soDye_f((&param_142), (&param_143));
let _e1329 = (*rd_1)[0u];
let _e1332 = (*rd_1)[2u];
param_144 = (0.5f + (((0.92f * _e1329) / _e1332) * 0.5714286f));
let _e1336 = band_f((&param_144));
let _e1341 = (*rd_1)[0u];
let _e1342 = (*rd_1)[1u];
let _e1344 = (*rd_1)[2u];
param_145 = vec3<f32>(_e1341, clamp(_e1342, 0.04f, 0.3f), _e1344);
let _e1346 = soAir_f((&param_145));
let _e1349 = given.uSpace;
return mix((_e1286 + (((_e1322 * (1f - (0.6f * max(_e947, 0f)))) * exp((-((_e667 - _e1309)) * (0.22f + (1.2f * _e1313))))) * (0.15f + (0.7f * _e1336)))), _e1346, vec3((1f - exp((-(_e645) * mix(0.006f, 0.014f, _e1349))))));
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_146: f32;
var rd_2: vec3<f32>;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: f32;
var param_151: vec3<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec3<f32>;
var param_156: vec3<f32>;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var x_6: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec3<f32>;
var param_164: vec3<f32>;
var param_165: f32;
var param_166: f32;
var param_167: vec3<f32>;
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var k_2: vec2<f32>;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: vec3<f32>;
var param_179: f32;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var mq: vec2<f32>;
var param_188: vec2<f32>;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var o: vec2<f32>;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: i32;
var param_200: f32;
var param_201: vec2<f32>;
var o_1: vec2<f32>;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: vec3<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec3<f32>;
var param_210: vec2<f32>;
var param_211: vec3<f32>;
var param_212: f32;
var param_213: f32;
var param_214: vec3<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec3<f32>;
var param_221: vec2<f32>;
var param_222: vec3<f32>;
var param_223: f32;
var param_224: f32;
var param_225: vec3<f32>;
var param_226: vec3<f32>;
var phi_3670_: bool;
var phi_3677_: bool;
var phi_3684_: bool;
var phi_6496_: vec3<f32>;
var phi_6495_: vec3<f32>;
var phi_6497_: vec3<f32>;
var phi_6498_: vec3<f32>;
var phi_6502_: vec3<f32>;
var phi_6508_: f32;
var phi_6501_: vec3<f32>;
var phi_6504_: vec3<f32>;
var phi_6499_: i32;
var phi_6615_: f32;
var phi_6617_: vec3<f32>;
var phi_6623_: vec3<f32>;
var phi_6503_: vec3<f32>;
var phi_6500_: vec3<f32>;
var phi_6521_: vec3<f32>;
var phi_4595_: bool;
var phi_6515_: f32;
var phi_6512_: vec3<f32>;
var phi_6522_: vec3<f32>;
var phi_4711_: bool;
var phi_6523_: bool;
var phi_4713_: bool;
var phi_6533_: vec3<f32>;
var phi_6524_: i32;
var phi_6568_: f32;
var phi_6569_: f32;
var phi_4813_: bool;
var phi_6571_: f32;
var phi_4849_: bool;
var phi_6594_: f32;
var phi_6577_: f32;
var phi_6590_: vec3<f32>;
var phi_6628_: vec3<f32>;
var phi_6627_: vec3<f32>;
var phi_6529_: vec3<f32>;
var phi_6534_: vec3<f32>;
var phi_6525_: i32;
var phi_6560_: f32;
var phi_6562_: f32;
var phi_6630_: vec3<f32>;
var phi_6629_: vec3<f32>;
var phi_6528_: vec3<f32>;
var phi_6526_: vec3<f32>;
var phi_6538_: vec3<f32>;
var phi_6537_: vec3<f32>;
var phi_6539_: vec3<f32>;
var phi_6535_: i32;
var phi_6536_: vec3<f32>;
var phi_6541_: f32;
var phi_6540_: i32;
var phi_6548_: f32;
var local_31: f32;
var phi_6543_: vec3<f32>;
var phi_6546_: vec3<f32>;
var phi_6547_: vec3<f32>;
var phi_6544_: i32;
var phi_6545_: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
var local_36: vec3<f32>;
var local_37: vec3<f32>;
var local_38: f32;
var local_39: vec3<f32>;
var local_40: vec3<f32>;
let _e596 = given.uVar;
soB = step(0.5f, _e596);
let _e600 = given.uRes[1u];
let _e602 = (1.0869565f / _e600);
let _e604 = given.uTime;
let _e608 = soB;
soHz = select(-0.22f, -0.17f, (_e608 < 0.5f));
let _e611 = soB;
soEye = select(1.6f, 1.75f, (_e611 < 0.5f));
let _e616 = given.uOwn[3i];
if (_e616 > 0f) {
let _e619 = soHz;
soHz = (_e619 - (0.4f * _e616));
}
let _e621 = (_e616 < 0f);
if _e621 {
let _e623 = soHz;
soHz = (_e623 - (0.5f * _e616));
let _e626 = soEye;
soEye = (_e626 - (1.3f * _e616));
}
let _e628 = soB;
let _e632 = given.uDrone;
soH = ((select(6.4f, 7.6f, (_e628 < 0.5f)) - (1.1f * _e632)) + (0.12f * sin((_e604 * 0.19f))));
let _e636 = soB;
soEdge = select(56f, 78f, (_e636 < 0.5f));
let _e641 = given.uOwn[4i];
let _e642 = (_e641 > 0f);
if _e642 {
let _e643 = soH;
let _e644 = soEye;
let _e645 = soH;
let _e646 = soEye;
soH = mix(_e643, (_e644 + (0.46f * (_e645 - _e646))), _e641);
}
let _e651 = (_e641 < 0f);
if _e651 {
let _e654 = soEdge;
soEdge = (_e654 * exp2((2.6f * _e641)));
}
let _e656 = soB;
let _e660 = given.uLow;
soSwell = (select(1f, 0.8f, (_e656 < 0.5f)) * (0.8f + (0.6f * _e660)));
let _e666 = given.uOwn[0i];
let _e667 = (_e666 != 0f);
phi_3670_ = _e667;
if !(_e667) {
let _e671 = given.uOwn[1i];
phi_3670_ = (_e671 > 0f);
}
let _e674 = phi_3670_;
phi_3677_ = _e674;
if !(_e674) {
phi_3677_ = _e621;
}
let _e677 = phi_3677_;
phi_3684_ = _e677;
if !(_e677) {
phi_3684_ = _e642;
}
let _e680 = phi_3684_;
if _e680 {
let _e687 = given.uOwn[1i];
param_146 = _e687;
let _e688 = soUp_f((&param_146));
let _e692 = soSwell;
soSwell = (_e692 * (exp2((_e666 * select(0.75f, 1.15f, (_e666 > 0f)))) * (1f - (0.6f * _e688))));
let _e694 = soH;
let _e695 = soEye;
let _e700 = soSwell;
let _e701 = soSwell;
soSwell = max(0.06f, (_e700 / pow((1f + pow((_e701 / max(0.12f, (((_e694 - _e695) - 0.5f) * 0.5714286f))), 4f)), 0.25f)));
}
let _e709 = given.uPhrase;
let _e710 = soH;
let _e711 = soEye;
let _e713 = soSwell;
soDeep = (_e709 * min(2.2f, max(0f, (0.8f * (((_e710 - _e711) - (1.5f * _e713)) - 0.3f)))));
let _e722 = given.uTravel;
soSlide = (vec2<f32>(0.1f, 0.06f) * _e722);
soSun = vec3<f32>(0.19710413f, 0.84754777f, 0.49276033f);
soHit = vec3<f32>((0.6f + (1.3f * sin((_e604 * 0.11f)))), 0.3f, 9.5f);
let _e729 = soH;
let _e732 = given.uHits;
soHit[1u] = mix(0.3f, (_e729 - 0.8f), ((1f - _e732) * (1f - (0.25f * _e732))));
soCol = vec3<f32>(-3f, 0f, 12.5f);
let _e739 = soB;
soMan = select(vec3<f32>(3.7f, 0f, 14f), vec3<f32>(4.3f, 0f, 19f), vec3((_e739 < 0.5f)));
let _e743 = soEye;
let _e744 = vec3<f32>(0f, _e743, 0f);
let _e746 = (*p_5)[0u];
let _e748 = (*p_5)[1u];
let _e749 = soHz;
let _e752 = normalize(vec3<f32>(_e746, (_e748 - _e749), 0.92f));
rd_2 = _e752;
let _e753 = (*p_5)[1u];
let _e754 = soHz;
soV = ((_e753 - _e754) * 46f);
soVw = (55.2f / _e600);
let _e762 = soH;
soBoat = vec3<f32>((-1.6f + (0.8f * sin((_e604 * 0.05f)))), _e762, 13f);
let _e765 = rd_2[1u];
if (_e765 > 0f) {
param_147 = _e744;
param_148 = _e752;
param_149 = _e602;
let _e767 = soSea_f((&param_147), (&param_148), (&param_149), (&param_150));
let _e768 = param_150;
param_151 = _e752;
let _e769 = soAir_f((&param_151));
phi_6495_ = _e769;
if _e651 {
let _e770 = rd_2[1u];
let _e771 = smoothstep(0.02f, 0.5f, _e770);
let _e772 = (*p_5)[0u];
let _e776 = rd_2[1u];
param_152 = vec2<f32>(((_e772 * 2.2f) + (_e604 * 0.01f)), (_e776 * 16f));
let _e779 = soN_f((&param_152));
let _e781 = (*p_5)[0u];
let _e785 = rd_2[1u];
param_153 = vec2<f32>(((_e781 * 6f) - (_e604 * 0.012f)), (_e785 * 40f));
let _e788 = soN_f((&param_153));
let _e799 = (_e769 * (1f - (_e641 * (((0.5f * smoothstep(0.45f, 0.8f, ((_e779 * 0.6f) + (0.4f * _e788)))) * (1f - _e771)) - (0.55f * _e771)))));
let _e802 = given.uOwn[5i];
phi_6496_ = _e799;
if (_e802 > 0f) {
let _e804 = (*p_5);
let _e807 = (*p_5);
param_154 = (floor((_e804 * 110f)) + vec2<f32>(70f, 70f));
let _e812 = hash21_f((&param_154));
let _e822 = rd_2[1u];
phi_6496_ = (_e799 + (((vec3<f32>(0.8f, 0.85f, 1f) * ((_e802 * step(0.985f, _e812)) * smoothstep(0.3f, 0f, length((fract((_e807 * 110f)) - vec2<f32>(0.5f, 0.5f)))))) * fract((_e812 * 977f))) * smoothstep(0f, 0.2f, _e822)));
}
let _e827 = phi_6496_;
phi_6495_ = _e827;
}
let _e829 = phi_6495_;
let _e832 = rd_2[2u];
let _e836 = soB;
phi_6497_ = _e829;
if (_e836 > 0.5f) {
param_155 = vec3<f32>(3f, 1.9f, 0.9f);
let _e840 = given.uKind[4i];
param_156 = _e840;
let _e841 = soDye_f((&param_155), (&param_156));
let _e844 = given.uOwn[5i];
phi_6497_ = (_e829 + ((mix(_e841, vec3<f32>(1.5f, 1.5f, 1.35f), vec3(max(_e844, 0f))) * (1f - (0.8f * max(-(_e844), 0f)))) * smoothstep((-1.0869565f / _e600), _e602, (0.026f - length(((_e752.xy / vec2(_e832)) + vec2<f32>(0.42f, -0.034f)))))));
}
let _e860 = phi_6497_;
phi_6498_ = mix(_e860, _e767, vec3(_e768));
} else {
param_157 = _e744;
param_158 = _e752;
param_159 = _e602;
let _e863 = soFloor_f((&param_157), (&param_158), (&param_159));
phi_6498_ = _e863;
}
let _e865 = phi_6498_;
let _e866 = (*p_5)[1u];
let _e867 = soHz;
let _e869 = abs((_e866 - _e867));
let _e870 = (*p_5)[1u];
let _e871 = soHz;
let _e873 = select(0f, 1f, (_e870 < _e871));
let _e876 = given.uOwn[2i];
let _e877 = (_e876 > 0f);
phi_6508_ = 0f;
phi_6501_ = _e865;
if (_e877 && (_e873 > 0.5f)) {
let _e880 = soEye;
let _e881 = rd_2[1u];
let _e884 = (_e880 / max(-(_e881), 0.001f));
let _e887 = (_e744 + (_e752 * _e884)).xz;
x_6 = _e887;
param_160 = ((_e887 * vec2<f32>(0.22f, 0.3f)) + vec2<f32>(5f, 5f));
let _e890 = soN_f((&param_160));
param_161 = (_e887 * vec2<f32>(0.6f, 0.9f));
let _e893 = soN_f((&param_161));
let _e900 = clamp((((((_e890 * 0.7f) + (_e893 * 0.3f)) - 1f) + (1.36f * _e876)) * 8.333334f), 0f, 1f);
phi_6502_ = _e865;
if (_e900 > 0f) {
let _e902 = soV;
let _e903 = soVw;
let _e910 = given.uHigh;
let _e913 = ((0.012f * exp((((-1.0869565f / _e600) * _e884) * _e884))) * (1f + (2f * _e910)));
let _e914 = (*p_5)[0u];
let _e916 = x_6[1u];
param_162 = _e887;
let _e920 = soN_f((&param_162));
let _e927 = x_6[0u];
let _e929 = x_6[1u];
let _e938 = normalize(vec3<f32>((_e914 + (_e913 * sin((((_e916 * 3.1f) + (_e604 * 0.7f)) + (2f * _e920))))), (_e869 + (_e913 * sin((((_e927 * 1.7f) + (_e929 * 2.3f)) - (_e604 * 0.6f))))), 0.92f));
soFew = 1i;
let _e939 = soEye;
param_163 = vec3<f32>(0f, -(_e939), 0f);
param_164 = _e938;
param_165 = _e602;
let _e942 = soSea_f((&param_163), (&param_164), (&param_165), (&param_166));
let _e943 = param_166;
param_167 = _e938;
let _e944 = soAir_f((&param_167));
let _e950 = (1f - (_e869 / length(vec2<f32>(_e869, 0.92f))));
let _e959 = soV;
let _e960 = step(0.5f, _e900);
soV = mix(_e902, _e959, _e960);
let _e962 = soVw;
soVw = mix(_e903, _e962, _e960);
phi_6502_ = mix(_e865, (mix(_e944, _e942, vec3(_e943)) * (0.55f + (((0.4f * _e950) * _e950) * _e950))), vec3((_e900 * 0.93f)));
}
let _e965 = phi_6502_;
phi_6508_ = _e900;
phi_6501_ = _e965;
}
let _e967 = phi_6508_;
let _e969 = phi_6501_;
phi_6500_ = _e969;
if (_e876 < 0f) {
phi_6503_ = _e969;
if (_e873 < 0.5f) {
phi_6504_ = _e969;
phi_6499_ = 0i;
loop {
let _e974 = phi_6504_;
let _e976 = phi_6499_;
local_33 = _e974;
if (_e976 < 4i) {
let _e978 = f32(_e976);
let _e979 = (*p_5)[0u];
let _e986 = (((_e979 * (2f + (0.9f * (3f - _e978)))) + (_e978 * 17.3f)) + 5f);
let _e987 = (*p_5)[0u];
let _e988 = (_e978 - 1.5f);
param_168 = vec2<f32>(_e986, _e978);
let _e995 = soN_f((&param_168));
param_169 = vec2<f32>((_e986 * 4.3f), 3f);
let _e1000 = soN_f((&param_169));
param_170 = vec2<f32>((_e986 * 17f), 7f);
let _e1005 = soN_f((&param_170));
let _e1015 = (*p_5)[0u];
param_171 = vec2<f32>(((_e869 * 9f) + (_e978 * 3f)), sign(_e1015));
let _e1018 = soN_f((&param_171));
let _e1023 = (0.2f * _e978);
param_172 = vec2<f32>(((_e986 * 0.8f) + 9f), 2f);
let _e1029 = soN_f((&param_172));
let _e1040 = smoothstep(-0.6f, 0.6f, (((((((((0.035f + (0.02f * _e978)) * (0.35f + _e995)) + (0.02f * _e1000)) + (0.006f * _e1005)) + ((smoothstep((0.3f + (0.07f * _e978)), (0.62f + (0.1f * _e978)), (abs((_e987 + (0.05f * _e988))) + (0.06f * (_e1018 - 0.5f)))) * (0.16f + _e1023)) * (0.7f + (0.6f * _e1029)))) * -(_e876)) - (0.012f * (_e876 + 1f))) - _e869) * _e600));
phi_6623_ = _e974;
if (_e1040 > 0f) {
let _e1042 = (*p_5)[0u];
let _e1047 = vec2<f32>(((_e1042 * 13f) + (_e978 * 5f)), (_e869 * 5f));
k_2 = _e1047;
param_173 = (_e1047 * 1.1f);
let _e1049 = soN_f((&param_173));
let _e1050 = k_2;
param_174 = _e1050.yx;
let _e1052 = soN_f((&param_174));
let _e1055 = k_2;
let _e1056 = (_e1055 + (vec2<f32>(_e1049, _e1052) * 1.2f));
k_2 = _e1056;
param_175 = _e1056;
let _e1057 = soN_f((&param_175));
let _e1059 = k_2;
param_176 = (_e1059 * vec2<f32>(2.7f, 3.1f));
let _e1061 = soN_f((&param_176));
let _e1063 = ((_e1057 * 0.65f) + (_e1061 * 0.35f));
let _e1065 = k_2[0u];
param_177 = vec2<f32>((_e1065 * 0.5f), ((_e869 * 70f) + (5f * _e1063)));
let _e1071 = soN_f((&param_177));
let _e1072 = soB;
let _e1082 = soB;
if (_e1082 < 0.5f) {
let _e1084 = (*p_5)[0u];
let _e1085 = (*p_5)[0u];
phi_6615_ = (0.6f + (0.9f * smoothstep(-0.6f, 0.6f, (_e1084 * select(-1.2f, 1f, (_e1085 > 0f))))));
} else {
let _e1092 = (*p_5)[0u];
let _e1094 = abs((_e1092 + 0.4f));
phi_6615_ = (0.55f + (1.1f * exp((_e1094 * -2.5f))));
}
let _e1101 = phi_6615_;
let _e1102 = ((select(vec3<f32>(0.2f, 0.11f, 0.14f), vec3<f32>(0.5f, 0.4f, 0.31f), vec3((_e1072 < 0.5f))) * ((0.25f + (0.3f * _e1071)) + ((1.5f * _e1063) * _e1063))) * _e1101);
let _e1105 = given.uOwn[5i];
if (_e1105 > 0f) {
let _e1109 = given.uKind[0i];
phi_6617_ = mix(_e1102, (_e1102 * (vec3<f32>(0.07f, 0.07f, 0.07f) + (((_e1109 * 0.35f) * _e1063) * smoothstep(0f, 0.4f, _e869)))), vec3(_e1105));
} else {
param_178 = _e1102;
param_179 = 0.3f;
let _e1118 = soHour_f((&param_178), (&param_179));
phi_6617_ = _e1118;
}
let _e1120 = phi_6617_;
let _e1123 = given.uKind[2i];
param_180 = _e1120;
param_181 = (_e1123 + vec3<f32>(0.05f, 0.05f, 0.05f));
let _e1125 = soDye_f((&param_180), (&param_181));
let _e1127 = rd_2[0u];
let _e1131 = rd_2[2u];
param_182 = vec3<f32>(_e1127, (0.02f + (0.3f * _e869)), _e1131);
let _e1133 = soAir_f((&param_182));
let _e1147 = (*p_5)[0u];
soV = (((_e1147 * _e988) * 40f) + (_e869 * 90f));
soVw = (110f / _e600);
phi_6623_ = mix(_e974, mix(_e1133, _e1125, vec3(((0.25f + _e1023) * (1f - (0.75f * exp((-(_e869) * (60f - (12f * _e978))))))))), vec3(_e1040));
}
let _e1154 = phi_6623_;
local_32 = _e1154;
continue;
} else {
break;
}
continuing {
let _e1999 = local_32;
phi_6504_ = _e1999;
phi_6499_ = (_e976 + 1i);
}
}
let _e2006 = local_33;
phi_6503_ = _e2006;
}
let _e1157 = phi_6503_;
phi_6500_ = _e1157;
}
let _e1159 = phi_6500_;
let _e1160 = (*p_5)[1u];
let _e1161 = soHz;
let _e1162 = (_e1160 - _e1161);
let _e1164 = given.uTexture;
phi_6521_ = _e1159;
if ((_e1164 > 0.01f) && (_e1162 < 0.06f)) {
let _e1168 = (*p_5)[0u];
let _e1173 = (*p_5)[0u];
param_183 = vec2<f32>(((_e1173 * 1.7f) - (_e604 * 0.07f)), 3f);
let _e1178 = soN_f((&param_183));
param_184 = vec2<f32>(((_e1168 * 2.6f) - (_e604 * 0.16f)), ((_e1162 * 34f) + (2f * _e1178)));
let _e1182 = soN_f((&param_184));
let _e1184 = (*p_5)[0u];
param_185 = vec2<f32>(((_e1184 * 7f) - (_e604 * 0.4f)), (_e1162 * 90f));
let _e1190 = soN_f((&param_185));
let _e1195 = max(_e1162, 0f);
let _e1205 = max((-0.03f - _e1162), 0f);
let _e1210 = soB;
let _e1216 = given.uOwn[5i];
let _e1223 = given.uKind[2i];
param_186 = (select(vec3<f32>(1.4f, 0.65f, 0.45f), vec3<f32>(1.9f, 1.7f, 1.3f), vec3((_e1210 < 0.5f))) * (1f - (0.95f * max(_e1216, 0f))));
param_187 = (_e1223 + vec3<f32>(0.1f, 0.1f, 0.1f));
let _e1225 = soDye_f((&param_186), (&param_187));
phi_6521_ = mix(_e1159, (_e1225 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1223 * 0.8f))), vec3((0.85f * ((((_e1164 * smoothstep(0.3f, 0.8f, ((_e1182 * 0.6f) + (0.4f * _e1190)))) * exp((_e1195 * -55f))) * (1f - smoothstep(0.02f, 0.06f, _e1162))) * exp((_e1205 * -9f))))));
}
let _e1233 = phi_6521_;
let _e1235 = soMan[2u];
let _e1236 = (0.92f / _e1235);
let _e1237 = (*p_5);
let _e1239 = soMan[0u];
let _e1241 = soHz;
let _e1242 = soEye;
mq = ((_e1237 - vec2<f32>((_e1239 * _e1236), (_e1241 - (_e1242 * _e1236)))) / vec2(_e1236));
let _e1251 = given.uOwn[6i];
let _e1253 = smoothstep(0.1f, 0.7f, -(_e1251));
phi_4595_ = _e877;
if _e877 {
let _e1255 = mq[1u];
phi_4595_ = (_e1255 < 0f);
}
let _e1258 = phi_4595_;
phi_6515_ = 1f;
if _e1258 {
let _e1261 = mq[1u];
mq[1u] = -(_e1261);
phi_6515_ = (0.7f * _e967);
}
let _e1264 = phi_6515_;
let _e1265 = mq;
param_188 = _e1265;
param_189 = 1f;
let _e1266 = soBody_f((&param_188), (&param_189));
let _e1269 = soB;
if (_e1269 < 0.5f) {
let _e1272 = mq[1u];
let _e1274 = mq[1u];
phi_6512_ = mix(vec3<f32>(0.035f, 0.05f, 0.06f), vec3<f32>(0.3f, 0.07f, 0.05f), vec3((smoothstep(0.55f, 0.65f, _e1272) * (1f - smoothstep(1.4f, 1.5f, _e1274)))));
} else {
phi_6512_ = vec3<f32>(0.05f, 0.03f, 0.05f);
}
let _e1281 = phi_6512_;
let _e1284 = given.uOwn[7i];
let _e1286 = soB;
phi_6522_ = _e1281;
if ((_e1284 < 0f) && (_e1286 < 0.5f)) {
let _e1291 = given.uKind[4i];
let _e1296 = mq[1u];
let _e1299 = mq[1u];
phi_6522_ = mix(_e1281, ((_e1291 * _e1291) * 0.6f), vec3(((-(_e1284) * smoothstep(0.55f, 0.65f, _e1296)) * (1f - smoothstep(1.4f, 1.5f, _e1299)))));
}
let _e1306 = phi_6522_;
soInk = (((1f - smoothstep(-0.7f, 0.7f, ((_e1266 * _e1236) * _e600))) * _e1264) * (1f - _e1253));
let _e1312 = soInk;
let _e1314 = mix(_e1233, _e1306, vec3(_e1312));
let _e1315 = (_e1251 > 0f);
phi_4713_ = _e1315;
if _e1315 {
let _e1316 = soB;
if (_e1316 < 0.5f) {
let _e1318 = (*p_5)[1u];
let _e1319 = soHz;
phi_6523_ = (abs(((_e1318 - _e1319) + 0.1f)) < 0.36f);
} else {
let _e1324 = (*p_5)[0u];
let _e1327 = (abs((_e1324 - 0.14f)) < 0.42f);
phi_4711_ = _e1327;
if _e1327 {
let _e1328 = (*p_5)[1u];
let _e1329 = soHz;
phi_4711_ = (abs((_e1328 - _e1329)) < 0.6f);
}
let _e1334 = phi_4711_;
phi_6523_ = _e1334;
}
let _e1336 = phi_6523_;
phi_4713_ = _e1336;
}
let _e1338 = phi_4713_;
phi_6529_ = _e1314;
if _e1338 {
phi_6533_ = _e1314;
phi_6524_ = 0i;
loop {
let _e1340 = phi_6533_;
let _e1342 = phi_6524_;
local_34 = _e1340;
if (_e1342 < 16i) {
let _e1345 = f32((15i - _e1342));
let _e1348 = clamp(((_e1251 * 18f) - _e1345), 0f, 1f);
param_190 = (_e1345 + 3.3f);
let _e1350 = hash11_f((&param_190));
param_191 = ((_e1345 * 1.7f) + 8.1f);
let _e1353 = hash11_f((&param_191));
let _e1356 = soB;
if (_e1356 < 0.5f) {
phi_6568_ = ((11f + (_e1345 * 2.125f)) + (3f * _e1353));
} else {
phi_6568_ = (9f * exp2((floor((_e1345 * 0.5f)) * 0.36f)));
}
let _e1367 = phi_6568_;
let _e1368 = soB;
if (_e1368 < 0.5f) {
phi_6569_ = (((fract(((_e1345 * 0.618f) + 0.13f)) - 0.5f) * 1.5f) * _e1367);
} else {
phi_6569_ = (select(-0.9f, 3.7f, ((_e1345 - (floor((_e1345 / 2f)) * 2f)) < 0.5f)) + (0.35f * (_e1350 - 0.5f)));
}
let _e1386 = phi_6569_;
let _e1387 = soB;
let _e1388 = (_e1387 < 0.5f);
phi_4813_ = _e1388;
if _e1388 {
let _e1390 = soMan[0u];
let _e1391 = soMan[2u];
phi_4813_ = (abs(((_e1386 / _e1367) - (_e1390 / _e1391))) < 0.06f);
}
let _e1397 = phi_4813_;
phi_6571_ = _e1386;
if _e1397 {
phi_6571_ = (_e1386 - (0.12f * _e1367));
}
let _e1401 = phi_6571_;
let _e1402 = (0.92f / _e1367);
let _e1403 = (*p_5);
let _e1405 = soHz;
let _e1406 = soEye;
o = ((_e1403 - vec2<f32>((_e1401 * _e1402), (_e1405 - (_e1406 * _e1402)))) / vec2(_e1402));
let _e1414 = o[0u];
let _e1416 = (abs(_e1414) > 2.6f);
phi_4849_ = _e1416;
if !(_e1416) {
let _e1419 = o[1u];
phi_4849_ = (abs(_e1419) > 4.3f);
}
let _e1423 = phi_4849_;
if _e1423 {
phi_6627_ = _e1340;
continue;
}
let _e1425 = o[1u];
phi_6594_ = _e1348;
if (_e1425 < 0f) {
if (_e876 <= 0f) {
phi_6627_ = _e1340;
continue;
}
let _e1430 = o[1u];
o[1u] = -(_e1430);
phi_6594_ = (_e1348 * (0.7f * _e967));
}
let _e1433 = phi_6594_;
let _e1434 = soB;
if (_e1434 < 0.5f) {
phi_6577_ = (0.9f + (0.35f * _e1353));
} else {
phi_6577_ = 1f;
}
let _e1439 = phi_6577_;
let _e1440 = o;
o = (_e1440 * _e1439);
if (_e1350 > 0.5f) {
let _e1443 = o[0u];
o[0u] = -(_e1443);
}
let _e1446 = o;
param_192 = _e1446;
param_193 = step(0.7f, _e1353);
let _e1447 = soBody_f((&param_192), (&param_193));
let _e1450 = soB;
phi_6590_ = _e1306;
if (_e1450 < 0.5f) {
let _e1452 = (4f * _e1350);
param_194 = _e1452;
let _e1453 = kindColour_f((&param_194));
param_195 = _e1452;
let _e1454 = kindColour_f((&param_195));
let _e1457 = o[1u];
let _e1459 = o[1u];
phi_6590_ = mix(vec3<f32>(0.035f, 0.05f, 0.06f), ((_e1453 * _e1454) * 0.4f), vec3((smoothstep(0.55f, 0.65f, _e1457) * (1f - smoothstep(1.4f, 1.5f, _e1459)))));
}
let _e1466 = phi_6590_;
let _e1468 = rd_2[0u];
let _e1470 = rd_2[2u];
param_196 = vec3<f32>(_e1468, 0f, _e1470);
let _e1472 = soAir_f((&param_196));
let _e1481 = ((1f - smoothstep(-0.7f, 0.7f, ((_e1447 * _e1402) * _e600))) * _e1433);
let _e1483 = mix(_e1340, mix(_e1466, _e1472, vec3((1f - exp((_e1367 * -0.005f))))), vec3(_e1481));
let _e1484 = soInk;
soInk = max(_e1484, (_e1481 * 0.8f));
let _e1489 = given.uOwn[5i];
phi_6628_ = _e1483;
if (_e1489 > 0f) {
let _e1491 = o;
let _e1492 = soB;
let _e1496 = (_e1491 - select(vec2<f32>(0.2f, 3.75f), vec2<f32>(0.34f, 0.95f), vec2((_e1492 < 0.5f))));
let _e1497 = dot(_e1496, _e1496);
let _e1501 = given.uKind[3i];
param_197 = (_e1345 * 0.06666667f);
let _e1505 = band_f((&param_197));
phi_6628_ = (_e1483 + ((((_e1501 + vec3<f32>(0.3f, 0.16f, 0.05f)) * (_e1489 * _e1433)) * (0.55f + (0.6f * _e1505))) * ((0.012f / (_e1497 + 0.006f)) * exp((_e1497 * -1.5f)))));
}
let _e1518 = phi_6628_;
phi_6627_ = _e1518;
continue;
} else {
break;
}
continuing {
let _e1520 = phi_6627_;
phi_6533_ = _e1520;
phi_6524_ = (_e1342 + 1i);
}
}
let _e2030 = local_34;
phi_6529_ = _e2030;
}
let _e1523 = phi_6529_;
phi_6528_ = _e1523;
if (_e1253 > 0f) {
let _e1526 = soBoat[2u];
let _e1527 = (0.92f / _e1526);
let _e1528 = soH;
let _e1529 = soBoat;
param_198 = _e1529.xz;
param_199 = 3i;
param_200 = 1f;
let _e1531 = soHang_f((&param_198), (&param_199), (&param_200), (&param_201));
let _e1533 = (_e1528 - (0.6f * _e1531));
let _e1534 = soEye;
let _e1539 = (min(1f, (((_e1533 - _e1534) + 0.9f) * 0.1923077f)) * 0.9f);
phi_6534_ = _e1523;
phi_6525_ = select(0i, 1i, _e877);
loop {
let _e1542 = phi_6534_;
let _e1544 = phi_6525_;
local_35 = _e1542;
if (_e1544 >= 0i) {
let _e1546 = (_e1544 > 0i);
if _e1546 {
phi_6560_ = (0.7f * _e967);
} else {
phi_6560_ = 1f;
}
let _e1549 = phi_6560_;
let _e1550 = (_e1253 * _e1549);
let _e1551 = (*p_5)[1u];
let _e1552 = soHz;
let _e1555 = soEye;
let _e1556 = (((_e1551 - _e1552) / _e1527) + _e1555);
let _e1557 = (*p_5)[0u];
let _e1560 = soBoat[0u];
if _e1546 {
phi_6562_ = -(_e1556);
} else {
phi_6562_ = _e1556;
}
let _e1564 = phi_6562_;
let _e1568 = (vec2<f32>(((_e1557 / _e1527) - _e1560), (_e1533 - _e1564)) / vec2(_e1539));
o_1 = _e1568;
let _e1570 = o_1[0u];
if ((abs(_e1570) > 3.2f) || (_e1550 <= 0f)) {
phi_6629_ = _e1542;
continue;
}
param_202 = _e1568;
let _e1575 = soBoatAt_f((&param_202));
let _e1583 = o_1[1u];
let _e1585 = (((1f - smoothstep(-0.7f, 0.7f, (((_e1575 * _e1527) * _e1539) * _e600))) * _e1550) * smoothstep(-0.15f, 0.1f, _e1583));
let _e1588 = given.uKind[4i];
let _e1590 = o_1[0u];
let _e1599 = given.uOwn[5i];
let _e1606 = given.uKind[2i];
let _e1609 = o_1[1u];
let _e1611 = o_1[0u];
let _e1619 = mix(_e1542, mix((vec3<f32>(0.04f, 0.035f, 0.04f) + (_e1606 * 0.05f)), (((_e1588 * _e1588) * (0.5f + (0.5f * clamp(((_e1590 * 0.5f) + 0.7f), 0f, 1f)))) * (1f - (0.75f * max(_e1599, 0f)))), vec3((smoothstep(0.62f, 0.7f, _e1609) * step(0.05f, abs((_e1611 - 0.3f)))))), vec3(_e1585));
phi_6630_ = _e1619;
if (_e1599 > 0f) {
let _e1621 = (_e1568 - vec2<f32>(1.9f, 0.75f));
let _e1622 = dot(_e1621, _e1621);
let _e1626 = given.uKind[3i];
phi_6630_ = (_e1619 + (((((_e1626 + vec3<f32>(0.3f, 0.16f, 0.05f)) * (_e1599 * _e1550)) * 0.03f) / vec3((_e1622 + 0.02f))) * exp(-(_e1622))));
}
let _e1638 = phi_6630_;
let _e1639 = soInk;
soInk = max(_e1639, (_e1585 * 0.7f));
phi_6629_ = _e1638;
continue;
} else {
break;
}
continuing {
let _e1643 = phi_6629_;
phi_6534_ = _e1643;
phi_6525_ = (_e1544 - 1i);
}
}
let _e2039 = local_35;
phi_6528_ = _e2039;
}
let _e1646 = phi_6528_;
let _e1648 = given.uCue;
let _e1651 = ((4f * _e1648) * (1f - _e1648));
phi_6537_ = _e1646;
if (_e1651 > 0.004f) {
let _e1654 = soCol[2u];
let _e1655 = (0.92f / _e1654);
let _e1656 = (*p_5)[1u];
let _e1657 = soHz;
let _e1660 = soEye;
let _e1661 = (((_e1656 - _e1657) / _e1655) + _e1660);
let _e1662 = soH;
let _e1663 = (_e1662 - 0.5f);
let _e1664 = mix(_e1663, 0.3f, _e1651);
let _e1669 = clamp(((_e1661 - _e1664) / max((_e1663 - _e1664), 0.01f)), 0f, 1f);
let _e1670 = (_e1669 * _e1669);
let _e1671 = (*p_5)[0u];
let _e1674 = soCol[0u];
let _e1692 = ((((0.06f + (0.34f * _e1669)) + (((1.5f * _e1670) * _e1670) * _e1669)) * sqrt(_e1651)) + 0.01f);
let _e1693 = ((((_e1671 / _e1655) - _e1674) - ((0.16f * sin(((_e1661 * 1.7f) - (_e604 * 2.1f)))) * (1f - _e1669))) / _e1692);
let _e1695 = ((_e1692 * _e1655) * _e600);
let _e1709 = ((smoothstep((-1f / _e1695), (1f / _e1695), (1f - abs(_e1693))) * smoothstep((_e1664 - 0.05f), (_e1664 + 0.05f), _e1661)) * (1f - smoothstep((_e1662 - 1.4f), (_e1662 + -0.19999999f), _e1661)));
phi_6538_ = _e1646;
if (_e1709 > 0f) {
let _e1720 = (0.5f + (0.5f * sin((((asin(clamp(_e1693, -1f, 1f)) * 2f) + (_e1661 * 3.2f)) - (_e604 * 4f)))));
let _e1723 = (((_e1693 * _e1693) * _e1693) * _e1693);
let _e1724 = soB;
if (_e1724 < 0.5f) {
phi_6526_ = mix(vec3<f32>(0.02f, 0.3f, 0.34f), vec3<f32>(0.4f, 0.95f, 0.85f), vec3(_e1720));
} else {
phi_6526_ = mix(vec3<f32>(0.06f, 0.07f, 0.12f), vec3<f32>(0.95f, 0.42f, 0.33f), vec3((_e1720 * (0.6f - (0.4f * _e1693)))));
}
let _e1734 = phi_6526_;
let _e1735 = soB;
let _e1740 = pow(_e1720, 12f);
phi_6538_ = mix(_e1646, (_e1734 + (select(vec3<f32>(1f, 0.5f, 0.4f), vec3<f32>(1.2f, 1.3f, 1.1f), vec3((_e1735 < 0.5f))) * (0.5f * (_e1723 + _e1740)))), vec3((_e1709 * (0.62f + (0.35f * _e1723)))));
}
let _e1752 = phi_6538_;
phi_6537_ = _e1752;
}
let _e1754 = phi_6537_;
let _e1757 = given.uOwn[5i];
phi_6536_ = _e1754;
if (_e1757 < 0f) {
phi_6539_ = _e1754;
phi_6535_ = 0i;
loop {
let _e1760 = phi_6539_;
let _e1762 = phi_6535_;
local_37 = _e1760;
if (_e1762 < 3i) {
let _e1764 = f32(_e1762);
let _e1766 = (18f + (17f * _e1764));
let _e1767 = (*p_5)[0u];
let _e1771 = (*p_5)[1u];
let _e1775 = (((_e1767 * _e1766) + (_e1764 * 7.7f)) + (_e1771 * (0.8f + (0.2f * _e1764))));
let _e1776 = floor(_e1775);
param_203 = ((_e1776 - (floor((_e1776 / 173f)) * 173f)) + (_e1764 * 31f));
let _e1783 = hash11_f((&param_203));
let _e1784 = (*p_5)[1u];
let _e1794 = fract((((_e1784 * (0.75f + (0.25f * _e1764))) - (_e604 * (0.34f + (0.1f * _e1783)))) + (_e1783 * 7f)));
let _e1798 = ((((_e1775 - _e1776) - 0.5f) / _e1766) * _e600);
let _e1817 = given.uKind[1i];
let _e1820 = given.uPad;
let _e1825 = given.uHigh;
local_36 = (_e1760 + (((vec3<f32>(0.75f, 0.85f, 0.9f) + ((_e1817 * 0.8f) * _e1820)) * ((-(_e1757) * (((exp(((-(_e1798) * _e1798) * 1.6f)) * smoothstep(0f, 0.3f, _e1794)) * (1f - smoothstep(0.36f, 0.4f, _e1794))) * step(0.3f, _e1783))) * (0.16f - (0.035f * _e1764)))) * (0.7f + (0.5f * _e1825))));
continue;
} else {
break;
}
continuing {
let _e2045 = local_36;
phi_6539_ = _e2045;
phi_6535_ = (_e1762 + 1i);
}
}
let _e2049 = local_37;
phi_6536_ = _e2049;
}
let _e1832 = phi_6536_;
phi_6543_ = _e1832;
if (_e1284 > 0f) {
param_204 = _e1832;
let _e1834 = soLum_f((&param_204));
param_205 = _e1832;
let _e1835 = soLum_f((&param_205));
let _e1839 = soB;
let _e1843 = clamp(((_e1834 / (0.75f + (0.25f * _e1835))) * select(1.1f, 0.42f, (_e1839 < 0.5f))), 0f, 1f);
let _e1846 = soVw;
let _e1848 = log2((_e1846 * 5.263158f));
let _e1849 = floor(_e1848);
let _e1850 = (1f - mix(_e1843, smoothstep(0.02f, 0.75f, _e1843), 0.7f));
let _e1853 = (0.03f + ((0.85f * _e1850) * _e1850));
phi_6541_ = 0f;
phi_6540_ = 0i;
loop {
let _e1855 = phi_6541_;
let _e1857 = phi_6540_;
local_31 = _e1855;
if (_e1857 < 2i) {
let _e1862 = exp2((-(_e1849) - f32(_e1857)));
let _e1863 = soVw;
let _e1865 = ((1.4f * _e1863) * _e1862);
let _e1866 = soV;
if (_e1857 == 0i) {
phi_6548_ = ((1f - _e1848) + _e1849);
} else {
phi_6548_ = (_e1848 - _e1849);
}
let _e1877 = phi_6548_;
local_38 = (_e1855 + (_e1877 * (1f - smoothstep((_e1853 - _e1865), (_e1853 + _e1865), (abs((fract((_e1866 * _e1862)) - 0.5f)) * 2f)))));
continue;
} else {
break;
}
continuing {
let _e2052 = local_38;
phi_6541_ = _e2052;
phi_6540_ = (_e1857 + 1i);
}
}
let _e1885 = soInk;
let _e1887 = local_31;
param_206 = _e1832;
let _e1889 = soLum_f((&param_206));
let _e1892 = (_e1832 / vec3((_e1889 + 0.06f)));
let _e1893 = (*p_5);
param_207 = (_e1893 * 220f);
let _e1895 = soN_f((&param_207));
let _e1898 = (vec3<f32>(1.75f, 1.6f, 1.36f) * (0.96f + (0.06f * _e1895)));
let _e1901 = given.uKind[0i];
let _e1913 = (*p_5);
param_208 = (_e1913 * 90f);
let _e1915 = soN_f((&param_208));
phi_6543_ = mix(_e1832, mix(mix(_e1898, (_e1898 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (min(_e1892, vec3<f32>(2f, 2f, 2f)) * 0.6f))), vec3<f32>(0.3f, 0.3f, 0.3f)), ((vec3<f32>(0.045f, 0.045f, 0.045f) + ((_e1901 * 0.1f) * _e1901)) * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e1892 * 0.6f))), vec3((max(_e1887, _e1885) * (0.93f - (0.1f * _e1915))))), vec3(_e1284));
}
let _e1924 = phi_6543_;
phi_6546_ = _e1924;
if (_e732 > 0.01f) {
let _e1929 = given.uKind[4i];
param_209 = _e1924;
let _e1931 = (*p_5);
param_210 = _e1931;
let _e1932 = soHit;
param_211 = _e1932;
param_212 = 0.3f;
param_213 = smoothstep(0.02f, 0.12f, _e732);
param_214 = (vec3<f32>(0.5f, 0.5f, 0.5f) + _e1929);
let _e1933 = soDrop_f((&param_209), (&param_210), (&param_211), (&param_212), (&param_213), (&param_214));
phi_6546_ = _e1933;
}
let _e1935 = phi_6546_;
let _e1937 = given.uKeys;
phi_6545_ = _e1935;
if (_e1937 > 0.01f) {
phi_6547_ = _e1935;
phi_6544_ = 0i;
loop {
let _e1940 = phi_6547_;
let _e1942 = phi_6544_;
local_40 = _e1940;
if (_e1942 < 6i) {
let _e1944 = f32(_e1942);
param_215 = _e1944;
let _e1945 = hash11_f((&param_215));
param_216 = (_e1944 + 7f);
let _e1950 = hash11_f((&param_216));
let _e1952 = fract(((_e604 * (0.14f + (0.03f * _e1945))) + _e1950));
param_217 = (_e1944 + 3f);
let _e1954 = hash11_f((&param_217));
let _e1958 = soH;
param_218 = (_e1944 + 5f);
let _e1961 = hash11_f((&param_218));
param_219 = (_e1944 + 9f);
let _e1966 = hash11_f((&param_219));
param_220 = _e1940;
let _e1976 = (*p_5);
param_221 = _e1976;
param_222 = vec3<f32>(((_e1954 - 0.5f) * 11f), ((_e1952 * _e1952) * _e1958), (10f + (4f * _e1961)));
param_223 = (0.2f + (0.1f * _e1966));
param_224 = ((clamp((2f * _e1937), 0f, 1f) * smoothstep(0f, 0.1f, _e1952)) * (1f - smoothstep(0.8f, 0.97f, _e1952)));
param_225 = vec3<f32>(1f, 1f, 1f);
let _e1977 = soDrop_f((&param_220), (&param_221), (&param_222), (&param_223), (&param_224), (&param_225));
local_39 = _e1977;
continue;
} else {
break;
}
continuing {
let _e2060 = local_39;
phi_6547_ = _e2060;
phi_6544_ = (_e1942 + 1i);
}
}
let _e2064 = local_40;
phi_6545_ = _e2064;
}
let _e1980 = phi_6545_;
let _e1982 = given.uTone;
param_226 = (_e1980 * (0.85f + (0.3f * _e1982)));
let _e1986 = screenOf_f((&param_226));
return _e1986;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_227: f32;
var phi_6645_: f32;
let _e511 = given.uStand[0u];
param_227 = _e511;
let _e512 = rot_f((&param_227));
let _e513 = (*p_6);
(*p_6) = (_e512 * _e513);
let _e517 = given.uBend[0u];
if (_e517 > 1.5f) {
let _e519 = (6.2831855f / _e517);
let _e520 = (*p_6);
let _e521 = length(_e520);
if (_e521 > 0.00001f) {
let _e524 = (*p_6)[1u];
let _e526 = (*p_6)[0u];
phi_6645_ = atan2(_e524, _e526);
} else {
phi_6645_ = 0f;
}
let _e529 = phi_6645_;
let _e536 = abs(((_e529 - (floor((_e529 / _e519)) * _e519)) - (3.1415927f / _e517)));
(*p_6) = (vec2<f32>(cos(_e536), sin(_e536)) * _e521);
}
let _e543 = given.uBend[1u];
let _e545 = (*p_6);
let _e546 = (*p_6);
let _e551 = (*p_6);
(*p_6) = (_e551 * max(0.2f, (1f + ((0.55f * _e543) * dot(_e545, _e546)))));
let _e555 = given.uBend[2u];
let _e558 = (*p_6)[1u];
let _e561 = given.uTime;
let _e565 = (*p_6)[1u];
let _e573 = (*p_6)[0u];
let _e578 = (*p_6)[0u];
let _e587 = (*p_6);
(*p_6) = (_e587 + (vec2<f32>((sin(((_e558 * 9f) + (_e561 * 0.53f))) + (0.6f * sin(((_e565 * 21f) - (_e561 * 0.71f))))), (sin(((_e573 * 8f) - (_e561 * 0.47f))) + (0.6f * sin(((_e578 * 19f) + (_e561 * 0.67f)))))) * (0.02f * _e555)));
let _e589 = (*p_6);
let _e592 = given.uStand[3u];
let _e596 = given.uStand;
return ((_e589 / vec2(_e592)) + _e596.yz);
}
fn main_1() {
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec3<f32>;
var param_231: vec2<f32>;
var param_232: vec3<f32>;
var param_233: f32;
var param_234: vec3<f32>;
var param_235: vec2<f32>;
var phi_6377_: vec2<f32>;
var phi_6378_: vec3<f32>;
soFew = 0i;
let _e516 = gl_FragCoord_1[0u];
let _e519 = given.uRes[1u];
let _e521 = gl_FragCoord_1[1u];
let _e523 = gl_FragCoord_1;
let _e528 = vec4<f32>(_e516, (_e519 - _e521), _e523.z, _e523.w).xy;
let _e530 = given.uRes;
let _e534 = ((_e528 - (_e530 * 0.5f)) / vec2(_e519));
let _e536 = given.uSize;
let _e539 = (_e534 / vec2((0.5f + _e536)));
let _e541 = given.uWorld;
let _e542 = (_e541 > 0.5f);
phi_6377_ = _e539;
if _e542 {
param_228 = _e539;
let _e543 = worldStand_f((&param_228));
phi_6377_ = _e543;
}
let _e545 = phi_6377_;
param_229 = _e545;
let _e546 = render_f((&param_229));
let _e547 = max(_e546, vec3<f32>(0f, 0f, 0f));
phi_6378_ = _e547;
if _e542 {
param_230 = _e547;
param_231 = _e534;
let _e548 = worldColour_f((&param_230), (&param_231));
phi_6378_ = _e548;
}
let _e550 = phi_6378_;
param_232 = _e550;
let _e552 = given.uHue;
param_233 = _e552;
let _e553 = hueShift_f((&param_232), (&param_233));
param_234 = _e553;
let _e554 = grade_f((&param_234));
let _e556 = given.uTime;
param_235 = (_e528 + vec2((fract(_e556) * 91.7f)));
let _e561 = hash21_f((&param_235));
let _e566 = clamp((_e554 + vec3(((_e561 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e566.x, _e566.y, _e566.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
