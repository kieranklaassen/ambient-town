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
var<private> wwEve: f32;
var<private> wwNight: f32;
var<private> wwFwd: vec3<f32>;
var<private> wwRgt: vec3<f32>;
var<private> wwTop: vec3<f32>;
var<private> wwLens: f32;
var<private> wwEye: vec3<f32>;
@group(0) @binding(0)
var<storage> given: U;
var<private> wwS: f32;
var<private> wwV0_: f32;
var<private> wwE: f32;
var<private> wwV: f32;
var<private> wwH: f32;
var<private> wwJ: f32;
var<private> wwF: f32;
var<private> wwN: f32;
var<private> wwIdx: f32;
var<private> wwDs: f32;
var<private> wwWs: f32;
var<private> wwUp: f32;
var<private> wwGap: f32;
var<private> wwTh: f32;
var<private> wwWeave: f32;
var<private> wwL: vec3<f32>;
var<private> wwSunC: vec3<f32>;
var<private> wwPx: f32;
var<private> wwCane: vec3<f32>;
var<private> wwBark: vec3<f32>;
var<private> wwSky: vec3<f32>;
var<private> wwR0_: f32;
var<private> wwSt: f32;
var<private> wwEnd: f32;
var<private> wwDay: vec3<f32>;
var<private> wwMouthS: f32;
var<private> wwMouthR: f32;
var<private> wwFk: f32;
var<private> wwBright: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e478 = (*p);
(*p) = fract((_e478 * vec2<f32>(105.354f, 406.228f)));
let _e481 = (*p);
let _e482 = (*p);
let _e485 = (*p);
(*p) = (_e485 + vec2(dot(_e481, (_e482 + vec2<f32>(47.04f, 47.04f)))));
let _e489 = (*p)[0u];
let _e491 = (*p)[1u];
return fract((_e489 * _e491));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e478 = (*c);
let _e486 = (*c)[2u];
let _e490 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e478.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e490)) * _e486);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e480 = (*c_1);
let _e485 = (*c_1);
let _e491 = (*c_1)[2u];
let _e493 = (*c_1)[1u];
let _e496 = mix(vec4<f32>(_e480.z, _e480.y, -1f, 0.6666667f), vec4<f32>(_e485.y, _e485.z, 0f, -0.33333334f), vec4(step(_e491, _e493)));
q = _e496;
let _e499 = (*c_1)[0u];
let _e504 = (*c_1)[0u];
let _e509 = q[0u];
let _e510 = (*c_1)[0u];
r = mix(vec4<f32>(_e496.x, _e496.y, _e496.w, _e499), vec4<f32>(_e504, _e496.y, _e496.z, _e496.x), vec4(step(_e509, _e510)));
let _e515 = r[0u];
let _e517 = r[3u];
let _e519 = r[1u];
let _e521 = (_e515 - min(_e517, _e519));
let _e523 = r[2u];
let _e524 = r[3u];
let _e525 = r[1u];
let _e532 = r[0u];
let _e535 = r[0u];
return vec3<f32>(abs((_e523 + ((_e524 - _e525) / ((6f * _e521) + 0.000001f)))), (_e521 / (_e532 + 0.000001f)), _e535);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7037_: bool;
let _e482 = given.uCalm;
let _e483 = (_e482 <= 0f);
phi_7037_ = _e483;
if _e483 {
let _e485 = given.uPull;
phi_7037_ = (_e485 <= 0f);
}
let _e488 = phi_7037_;
if _e488 {
let _e489 = (*c_2);
return _e489;
}
let _e490 = (*c_2);
param = _e490;
let _e491 = gradeToHsv_f((&param));
h = _e491;
let _e493 = given.uArcMid;
let _e495 = given.uArcWide;
let _e497 = h[0u];
let _e505 = h[1u];
let _e508 = h[2u];
param_1 = vec3<f32>(fract((_e493 + (_e495 * sin((6.2831855f * (_e497 - 0.32f)))))), (_e505 * 0.9f), _e508);
let _e510 = gradeToRgb_f((&param_1));
let _e511 = (*c_2);
let _e513 = given.uPull;
(*c_2) = mix(_e511, _e510, vec3(_e513));
let _e516 = (*c_2);
let _e518 = (*c_2);
(*c_2) = mix(_e518, vec3(dot(_e516, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e482));
let _e522 = min(_e482, 0.5f);
let _e523 = (*c_2);
return ((_e523 * (1f - (0.2f * _e522))) + vec3((0.024f * _e522)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e479 = (*turn);
let _e480 = (_e479 * 6.2831855f);
let _e481 = cos(_e480);
let _e482 = (*c_3);
let _e484 = (*c_3);
let _e489 = (*c_3);
return (((_e482 * _e481) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e484) * sin(_e480))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e489)) * (1f - _e481)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e478 = (*c_4);
return dot(_e478, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7484_: f32;
var phi_7485_: vec3<f32>;
var phi_7486_: f32;
let _e482 = (*c_5);
let _e486 = given.uTouch[0u];
(*c_5) = (min(_e482, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e486)));
let _e490 = (*c_5);
let _e493 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e490, vec3((1f + (select(1.1f, 0.7f, (_e493 < 0f)) * _e493)))), vec3<f32>(0f, 0f, 0f));
let _e501 = (*c_5);
param_2 = _e501;
let _e502 = worldLight_f((&param_2));
let _e505 = given.uTouch[3u];
phi_7484_ = _e502;
if (_e505 > 0f) {
let _e507 = (*c_5);
(*c_5) = max((_e507 + vec3((_e505 * (1f - (2f * min(_e502, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e515 = (*c_5);
param_3 = _e515;
let _e516 = worldLight_f((&param_3));
phi_7484_ = _e516;
}
let _e518 = phi_7484_;
let _e520 = given.uToned;
if (_e520 > 0f) {
let _e522 = clamp(_e518, 0f, 1f);
if (_e522 < 0.5f) {
let _e526 = given.uTones[0i];
let _e529 = given.uTones[1i];
phi_7485_ = mix(_e526, _e529, vec3(smoothstep(0f, 0.5f, _e522)));
} else {
let _e535 = given.uTones[1i];
let _e538 = given.uTones[2i];
phi_7485_ = mix(_e535, _e538, vec3(smoothstep(0.5f, 1f, _e522)));
}
let _e543 = phi_7485_;
let _e544 = (*c_5);
(*c_5) = mix(_e544, _e543, vec3(_e520));
}
let _e547 = (*c_5);
param_4 = _e547;
let _e548 = worldLight_f((&param_4));
let _e550 = (*c_5);
let _e553 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e548), _e550, vec3((1f + (select(1.2f, 1f, (_e553 < 0f)) * _e553)))), vec3<f32>(0f, 0f, 0f));
let _e563 = given.uMist[3u];
if (_e563 > 0f) {
let _e566 = (*p_1)[1u];
let _e568 = clamp((0.5f + _e566), 0f, 1f);
let _e570 = given.uMistFrom;
if (_e570 < 0f) {
phi_7486_ = mix(1f, (1f - _e568), -(_e570));
} else {
phi_7486_ = mix(1f, _e568, _e570);
}
let _e577 = phi_7486_;
let _e578 = (*c_5);
let _e580 = given.uMist;
(*c_5) = mix(_e578, _e580.xyz, vec3(clamp((_e563 * mix(1f, (1.4f * _e577), abs(_e570))), 0f, 1f)));
}
let _e589 = (*c_5);
let _e591 = given.uEdge;
let _e592 = (*p_1);
return (_e589 * (1f - (_e591 * smoothstep(0.3f, 1.05f, length((_e592 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e478 = (*light);
(*light) = max(_e478, vec3<f32>(0f, 0f, 0f));
let _e480 = (*light);
let _e481 = (*light);
let _e485 = (*light);
(*light) = ((_e480 * (vec3<f32>(1f, 1f, 1f) + (_e481 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e485));
let _e488 = (*light);
return pow(_e488, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn wwProj_f(q_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e478 = wwEye;
let _e479 = (*q_1);
(*q_1) = (_e479 - _e478);
let _e481 = (*q_1);
let _e482 = wwFwd;
let _e483 = dot(_e481, _e482);
let _e484 = (*q_1);
let _e485 = wwRgt;
let _e487 = (*q_1);
let _e488 = wwTop;
let _e491 = wwLens;
let _e495 = ((vec2<f32>(dot(_e484, _e485), dot(_e487, _e488)) * _e491) / vec2(max(_e483, 0.05f)));
return vec3<f32>(_e495.x, _e495.y, _e483);
}
fn wwBeam_f(q_2: ptr<function, vec3<f32>>) -> f32 {
var u: vec2<f32>;
let _e479 = (*q_2);
let _e481 = wwL;
let _e484 = wwL[2u];
let _e488 = (*q_2)[2u];
u = (_e479.xy - ((_e481.xy / vec2(_e484)) * _e488));
let _e492 = u[0u];
let _e495 = given.uTime;
let _e501 = u[0u];
let _e506 = ((0.5f + (0.25f * sin(((_e492 * 11f) + (0.1f * _e495))))) + (0.25f * sin(((_e501 * 23f) + 2f))));
let _e509 = u[1u];
return ((_e506 * _e506) * (0.3f + (0.7f * smoothstep(0.1f, 0.25f, abs((fract((_e509 * 1.5625f)) - 0.5f))))));
}
fn wwIn_f(w: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
let _e479 = (*d);
let _e480 = (*w);
return clamp((0.5f - (_e479 / _e480)), 0f, 1f);
}
fn wwHour_f(day: ptr<function, vec3<f32>>, eve: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e480 = (*day);
let _e481 = (*eve);
let _e482 = wwEve;
let _e485 = (*night);
let _e486 = wwNight;
return mix(mix(_e480, _e481, vec3(_e482)), _e485, vec3(_e486));
}
fn wwPair_f(o: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, R: ptr<function, f32>, s: ptr<function, f32>) -> vec2<f32> {
var phi_782_: bool;
let _e481 = (*d_1);
let _e483 = (*d_1);
let _e486 = (*s);
let _e487 = (*s);
let _e490 = (*d_1)[1u];
let _e492 = (*d_1)[1u];
let _e494 = (dot(_e481.xz, _e483.xz) - (((_e486 * _e487) * _e490) * _e492));
let _e495 = (*o);
let _e497 = (*d_1);
let _e500 = (*s);
let _e501 = (*R);
let _e503 = (*d_1)[1u];
let _e505 = (dot(_e495.xz, _e497.xz) - ((_e500 * _e501) * _e503));
let _e507 = (*o);
let _e509 = (*o);
let _e512 = (*R);
let _e513 = (*R);
let _e517 = ((_e505 * _e505) - (_e494 * (dot(_e507.xz, _e509.xz) - (_e512 * _e513))));
let _e518 = (_e517 <= 0f);
phi_782_ = _e518;
if !(_e518) {
phi_782_ = (abs(_e494) < 0.00001f);
}
let _e523 = phi_782_;
if _e523 {
return vec2<f32>(-1f, -1f);
}
let _e524 = sqrt(_e517);
return (vec2<f32>((-(_e505) - _e524), (_e524 - _e505)) / vec2(_e494));
}
fn wwNet_f(x: ptr<function, vec2<f32>>) -> f32 {
let _e478 = (*x);
let _e482 = given.uTime;
let _e490 = (*x);
(*x) = (_e490 + (sin(((_e478.yx * 1.7f) + vec2<f32>((_e482 * 0.31f), (_e482 * -0.27f)))) * 0.35f));
let _e493 = (*x)[0u];
let _e496 = (*x)[1u];
let _e504 = (*x)[1u];
let _e506 = (*x)[0u];
return pow((1f - (abs(sin(((_e493 * 2.1f) + sin(((_e496 * 1.9f) + (_e482 * 0.23f)))))) * abs(sin(((_e504 * 2.3f) + sin(((_e506 * 1.6f) - (_e482 * 0.29f)))))))), 5f);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e483 = (*p_2);
let _e484 = floor(_e483);
let _e485 = (*p_2);
let _e486 = fract(_e485);
f = ((_e486 * _e486) * (vec2<f32>(3f, 3f) - (_e486 * 2f)));
param_5 = _e484;
let _e491 = hash21_f((&param_5));
param_6 = (_e484 + vec2<f32>(1f, 0f));
let _e493 = hash21_f((&param_6));
let _e495 = f[0u];
param_7 = (_e484 + vec2<f32>(0f, 1f));
let _e498 = hash21_f((&param_7));
param_8 = (_e484 + vec2<f32>(1f, 1f));
let _e500 = hash21_f((&param_8));
let _e501 = f[0u];
let _e504 = f[1u];
return mix(mix(_e491, _e493, _e495), mix(_e498, _e500, _e501), _e504);
}
fn wwOff_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e480 = (*a);
let _e481 = (*b);
let _e482 = (*x_1);
return (1f - smoothstep(_e480, _e481, _e482));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e478 = (*n);
return fract((sin((_e478 * 127.1f)) * 43758.547f));
}
fn wwBars_f(a_1: ptr<function, f32>, s_1: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var phi_7343_: f32;
var phi_7344_: f32;
var phi_7345_: f32;
var phi_7347_: f32;
var phi_7349_: f32;
let _e503 = wwR0_;
let _e504 = wwSt;
let _e505 = (*s_1);
let _e507 = (_e503 + (_e504 * _e505));
let _e510 = given.uOwn[2i];
let _e511 = max(_e510, 0f);
let _e513 = max(-(_e510), 0f);
let _e514 = (*a_1);
let _e517 = given.uOwn[7i];
let _e518 = max(_e517, 0f);
let _e519 = (0.3f * _e518);
let _e520 = (*s_1);
let _e522 = (*a_1);
(*a_1) = (_e522 + (_e519 * _e520));
let _e524 = (*a_1);
let _e527 = floor(((_e524 * 6.3661976f) + 0.5f));
let _e528 = (_e527 + 80f);
wwIdx = (_e528 - (floor((_e528 / 40f)) * 40f));
let _e533 = wwIdx;
param_9 = (_e533 + 5f);
let _e535 = hash11_f((&param_9));
let _e536 = wwIdx;
let _e543 = given.uBands[i32((abs((_e536 - 20f)) * 0.75f))];
let _e546 = (*s_1);
let _e553 = (*a_1);
wwDs = ((_e553 - ((_e527 + (((_e535 - 0.5f) * 0.3f) + (0.1f * sin(((_e546 * 1.3f) + (_e535 * 40f)))))) * 0.15707964f)) * _e507);
let _e558 = wwIdx;
if ((_e558 - (floor((_e558 / 2f)) * 2f)) > 0.5f) {
phi_7343_ = max(((1f - (1.25f * _e513)) - _e518), 0f);
} else {
phi_7343_ = (1f + (0.5f * _e513));
}
let _e571 = phi_7343_;
let _e572 = (*s_1);
wwF = abs((fract(((_e572 * 1.9f) + (_e535 * 7f))) - 0.5f));
let _e586 = ((_e507 * 0.15707964f) * (((0.2f + (0.07f * _e535)) + (0.06f * _e543)) - (0.05f * _e511)));
param_10 = 0f;
param_11 = 0.06f;
let _e588 = wwF;
param_12 = _e588;
let _e589 = wwOff_f((&param_10), (&param_11), (&param_12));
let _e590 = (0.004f * _e589);
wwWs = (_e571 * (_e586 + _e590));
let _e595 = max(-(_e517), 0f);
let _e596 = (_e595 > 0f);
phi_7344_ = _e571;
if _e596 {
let _e597 = wwIdx;
param_13 = (_e597 + 57f);
let _e599 = hash11_f((&param_13));
let _e603 = mix(5f, (0.4f + ((4.4f * _e599) * _e599)), _e595);
let _e604 = wwIdx;
param_14 = (_e604 + 91f);
let _e606 = hash11_f((&param_14));
param_15 = _e603;
param_16 = (_e603 + 0.03f);
let _e613 = (*s_1);
param_17 = _e613;
let _e614 = wwOff_f((&param_15), (&param_16), (&param_17));
phi_7344_ = (_e571 * (clamp((((_e606 - (0.5f * _e595)) * 9f) + 1f), 0f, 1f) * _e614));
}
let _e618 = phi_7344_;
if (_e618 > 0f) {
let _e620 = wwDs;
let _e622 = wwWs;
let _e624 = (*w_1);
param_18 = _e624;
param_19 = (abs(_e620) - _e622);
let _e625 = wwIn_f((&param_18), (&param_19));
phi_7345_ = _e625;
} else {
phi_7345_ = 0f;
}
let _e627 = phi_7345_;
let _e628 = wwEnd;
let _e630 = wwEnd;
param_20 = _e630;
param_21 = (_e628 + 0.02f);
let _e631 = (*s_1);
param_22 = _e631;
let _e632 = wwOff_f((&param_20), (&param_21), (&param_22));
phi_7347_ = _e627;
if (_e518 > 0f) {
let _e634 = (*s_1);
let _e636 = (_e514 - (_e519 * _e634));
let _e638 = floor((_e636 * 3.1830988f));
let _e642 = ((_e636 - ((_e638 + 0.5f) * 0.31415927f)) * _e507);
let _e644 = ((_e507 * 0.03141593f) * _e518);
let _e647 = (*w_1);
param_23 = _e647;
param_24 = (abs(_e642) - _e644);
let _e648 = wwIn_f((&param_23), (&param_24));
if (_e648 > _e627) {
wwDs = _e642;
wwWs = _e644;
let _e650 = (_e638 + 80f);
wwIdx = (_e650 - (floor((_e650 / 40f)) * 40f));
}
phi_7347_ = max(_e627, _e648);
}
let _e657 = phi_7347_;
(*a_1) = _e514;
phi_7349_ = _e657;
if (_e511 > 0f) {
let _e659 = (*a_1);
let _e660 = (*a_1);
let _e666 = ((_e659 - ((floor((_e660 * 6.3661976f)) + 0.5f) * 0.15707964f)) * _e507);
let _e668 = ((_e507 * 0.023561947f) * _e511);
let _e671 = (*w_1);
param_25 = _e671;
param_26 = (abs(_e666) - _e668);
let _e672 = wwIn_f((&param_25), (&param_26));
if (_e672 > _e657) {
wwDs = _e666;
wwWs = _e668;
}
phi_7349_ = max(_e657, _e672);
}
let _e676 = phi_7349_;
wwUp = (_e676 * _e632);
let _e678 = (*s_1);
let _e680 = floor((_e678 * 1.5625f));
let _e681 = (*s_1);
let _e684 = (((_e681 * 1.5625f) - _e680) - 0.5f);
let _e686 = (_e684 * 18.823528f);
wwJ = floor((_e686 + 0.5f));
let _e689 = wwJ;
wwTh = ((_e686 - _e689) * 2f);
let _e694 = (*w_1);
param_27 = _e694;
param_28 = (abs((_e684 * 0.64f)) - 0.119f);
let _e695 = wwIn_f((&param_27), (&param_28));
let _e696 = wwTh;
let _e700 = (*w_1);
param_29 = _e700;
param_30 = ((abs(_e696) - 0.94f) * 0.017f);
let _e701 = wwIn_f((&param_29), (&param_30));
wwWeave = ((_e695 * _e701) * _e632);
if _e596 {
let _e704 = (*a_1);
param_31 = vec2<f32>(((_e704 * 2.2f) + 9f), (_e680 * 3.7f));
let _e709 = noise_f((&param_31));
let _e713 = wwWeave;
wwWeave = (_e713 * (1f - (_e595 * smoothstep(0.45f, 0.5f, _e709))));
}
let _e715 = (*a_1);
let _e717 = wwJ;
wwV = cos(((20f * _e715) + (3.1415927f * (_e717 + _e680))));
let _e722 = wwUp;
let _e724 = wwWeave;
return ((1f - _e722) * (1f - _e724));
}
fn wwThrough_f(q_3: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> f32 {
var s_2: vec3<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
let _e483 = (*q_3);
let _e484 = wwL;
let _e485 = (*t);
s_2 = (_e483 + (_e484 * _e485));
let _e489 = s_2[0u];
let _e491 = s_2[2u];
let _e493 = (*t);
let _e495 = given.uTone;
param_32 = atan2(_e489, _e491);
let _e500 = s_2[1u];
param_33 = _e500;
param_34 = (0.01f + (_e493 * mix(0.03f, 0.012f, _e495)));
let _e501 = wwBars_f((&param_32), (&param_33), (&param_34));
return _e501;
}
fn wwInk_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e478 = (*c_6);
let _e479 = (*c_6);
let _e481 = (*c_6);
return ((((_e478 * _e479) * sqrt(_e481)) * 1.15f) + vec3<f32>(0.012f, 0.012f, 0.012f));
}
fn wwDye_f(c_7: ptr<function, vec4<f32>>) -> vec3<f32> {
var param_35: vec3<f32>;
let _e479 = (*c_7);
let _e482 = (*c_7)[3u];
param_35 = (_e479.xyz / vec3(max(_e482, 0.05f)));
let _e486 = wwInk_f((&param_35));
return _e486;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_488_: bool;
var phi_495_: bool;
var phi_502_: bool;
let _e479 = (*uv)[0u];
let _e480 = (_e479 < 0f);
phi_488_ = _e480;
if !(_e480) {
let _e482 = (*uv)[0u];
phi_488_ = (_e482 > 1f);
}
let _e485 = phi_488_;
phi_495_ = _e485;
if !(_e485) {
let _e488 = (*uv)[1u];
phi_495_ = (_e488 < 0f);
}
let _e491 = phi_495_;
phi_502_ = _e491;
if !(_e491) {
let _e494 = (*uv)[1u];
phi_502_ = (_e494 > 1f);
}
let _e497 = phi_502_;
if _e497 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e498 = (*uv);
let _e499 = textureSample(uMapT, uMapS, _e498);
return _e499;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_36: vec2<f32>;
var param_37: vec2<f32>;
let _e480 = (*p_3);
param_36 = _e480;
let _e481 = hash21_f((&param_36));
let _e482 = (*p_3);
param_37 = ((_e482 + vec2(_e481)) + vec2<f32>(17.3f, 17.3f));
let _e486 = hash21_f((&param_37));
return vec2<f32>(_e481, _e486);
}
fn wwBed_f(q_4: ptr<function, vec3<f32>>, sun: ptr<function, vec3<f32>>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var pc: vec4<f32>;
var param_40: vec2<f32>;
var param_41: vec4<f32>;
var t_1: vec2<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: vec2<f32>;
var phi_7356_: f32;
var phi_7355_: vec2<f32>;
var phi_7354_: f32;
var phi_7353_: f32;
var phi_7352_: i32;
var phi_7362_: f32;
var phi_7361_: f32;
var phi_7359_: i32;
var phi_7368_: f32;
var phi_7365_: vec2<f32>;
var phi_7376_: f32;
var phi_7375_: f32;
var phi_7373_: f32;
var phi_7369_: f32;
var phi_7366_: vec2<f32>;
var local: f32;
var local_1: f32;
var local_2: vec2<f32>;
var local_3: f32;
var local_4: f32;
var phi_7357_: f32;
var local_5: f32;
var local_6: vec2<f32>;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: vec2<f32>;
let _e495 = (*q_4);
let _e497 = (_e495.xy * 2.2f);
let _e498 = floor(_e497);
phi_7356_ = 0f;
phi_7355_ = vec2<f32>(0f, 0f);
phi_7354_ = 9f;
phi_7353_ = 9f;
phi_7352_ = -1i;
loop {
let _e501 = phi_7356_;
let _e503 = phi_7355_;
let _e505 = phi_7354_;
let _e507 = phi_7353_;
let _e509 = phi_7352_;
local = _e507;
local_1 = _e505;
local_2 = _e503;
local_3 = _e501;
local_4 = _e501;
if (_e509 <= 1i) {
phi_7362_ = _e507;
phi_7361_ = _e505;
phi_7359_ = -1i;
phi_7368_ = _e501;
phi_7365_ = _e503;
loop {
let _e512 = phi_7362_;
let _e514 = phi_7361_;
let _e516 = phi_7359_;
let _e518 = phi_7368_;
let _e520 = phi_7365_;
local_5 = _e518;
local_6 = _e520;
local_7 = _e514;
local_8 = _e512;
if (_e516 <= 1i) {
let _e524 = vec2<f32>(f32(_e509), f32(_e516));
param_38 = (_e498 + _e524);
let _e526 = hash22_f((&param_38));
h_1 = _e526;
let _e530 = (((_e524 + vec2<f32>(0.15f, 0.15f)) + (_e526 * 0.7f)) - (_e497 - _e498));
let _e533 = h_1[1u];
let _e536 = (dot(_e530, _e530) * (0.8f + (0.8f * _e533)));
if (_e536 < _e514) {
let _e539 = h_1[0u];
phi_7375_ = _e514;
phi_7373_ = _e536;
phi_7369_ = _e539;
phi_7366_ = _e530;
} else {
phi_7376_ = _e512;
if (_e536 < _e512) {
phi_7376_ = _e536;
}
let _e542 = phi_7376_;
phi_7375_ = _e542;
phi_7373_ = _e514;
phi_7369_ = _e518;
phi_7366_ = _e520;
}
let _e544 = phi_7375_;
let _e546 = phi_7373_;
let _e548 = phi_7369_;
let _e550 = phi_7366_;
local_9 = _e544;
local_10 = _e546;
local_11 = _e548;
local_12 = _e550;
continue;
} else {
break;
}
continuing {
let _e667 = local_9;
phi_7362_ = _e667;
let _e670 = local_10;
phi_7361_ = _e670;
phi_7359_ = (_e516 + 1i);
let _e674 = local_11;
phi_7368_ = _e674;
let _e677 = local_12;
phi_7365_ = _e677;
}
}
continue;
} else {
break;
}
continuing {
let _e654 = local_5;
phi_7356_ = _e654;
let _e657 = local_6;
phi_7355_ = _e657;
let _e660 = local_7;
phi_7354_ = _e660;
let _e663 = local_8;
phi_7353_ = _e663;
phi_7352_ = (_e509 + 1i);
}
}
let _e554 = local;
let _e557 = local_1;
let _e560 = smoothstep(0.02f, 0.5f, (sqrt(_e554) - sqrt(_e557)));
let _e562 = local_2;
let _e566 = (-(_e562) * (1.1f - (0.4f * _e560)));
let _e572 = local_3;
let _e577 = local_4;
let _e581 = (*q_4);
param_39 = (_e581.xy * 13f);
let _e584 = noise_f((&param_39));
let _e589 = (*q_4)[1u];
let _e592 = (*q_4)[0u];
param_40 = vec2<f32>((_e589 * 0.23809525f), (0.5f + (_e592 * 0.2f)));
let _e596 = piece_f((&param_40));
pc = _e596;
param_41 = _e596;
let _e597 = wwDye_f((&param_41));
let _e600 = pc[3u];
let _e606 = wwR0_;
let _e607 = wwSt;
let _e608 = (*q_4)[1u];
let _e611 = (*q_4);
param_42 = _e611;
let _e612 = wwL;
param_43 = _e612;
param_44 = (_e606 + (_e607 * _e608));
let _e613 = wwSt;
param_45 = _e613;
let _e614 = wwPair_f((&param_42), (&param_43), (&param_44), (&param_45));
t_1 = _e614;
let _e616 = t_1[1u];
if (_e616 > 0f) {
let _e618 = (*q_4);
param_46 = _e618;
let _e620 = t_1[0u];
param_47 = _e620;
let _e621 = wwThrough_f((&param_46), (&param_47));
let _e622 = (*q_4);
param_48 = _e622;
let _e623 = t_1[1u];
param_49 = _e623;
let _e624 = wwThrough_f((&param_48), (&param_49));
let _e627 = given.uCue;
phi_7357_ = mix((_e621 * _e624), 1f, (0.3f * _e627));
} else {
phi_7357_ = 1f;
}
let _e631 = phi_7357_;
let _e635 = (*sun);
let _e637 = wwL;
let _e641 = (*q_4);
param_50 = (_e641.xy * 1.6f);
let _e644 = wwNet_f((&param_50));
let _e648 = wwDay;
return ((mix((mix(vec3<f32>(0.2f, 0.22f, 0.17f), mix(vec3<f32>(0.42f, 0.36f, 0.25f), vec3<f32>(0.3f, 0.34f, 0.32f), vec3(step(0.6f, _e572))), vec3(smoothstep(0.1f, 0.6f, _e577))) * (0.6f + (0.7f * _e584))), (_e597 * 0.6f), vec3((0.6f * clamp((_e600 * 1.3f), 0f, 1f)))) * (0.15f + (0.85f * _e560))) * ((((_e635 * _e631) * clamp(dot(normalize(vec3<f32>(_e566.x, _e566.y, 0.75f)), _e637), 0f, 1f)) * (0.75f + (1.3f * _e644))) + (_e648 * 0.22f)));
}
fn wwBell_f(x_2: ptr<function, f32>) -> f32 {
let _e478 = (*x_2);
let _e480 = (*x_2);
return exp((-(_e478) * _e480));
}
fn wwWrap_f(a_2: ptr<function, f32>) -> f32 {
let _e478 = (*a_2);
let _e479 = (*a_2);
return (_e478 - (6.2831855f * floor(((_e479 * 0.15915494f) + 0.5f))));
}
fn wwRound_f(I: ptr<function, vec3<f32>>, T: ptr<function, vec3<f32>>, x_3: ptr<function, f32>) -> vec3<f32> {
let _e480 = (*I);
let _e481 = (*x_3);
let _e482 = (*x_3);
let _e488 = (*T);
let _e489 = (*x_3);
return normalize((((_e480 * sqrt(max((1f - (_e481 * _e482)), 0f))) + (_e488 * _e489)) + vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
}
fn wwTrapSun_f(q_5: ptr<function, vec3<f32>>) -> f32 {
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: vec3<f32>;
var param_56: f32;
var phi_7350_: f32;
let _e484 = wwR0_;
let _e485 = wwSt;
let _e487 = (*q_5)[1u];
let _e490 = (*q_5);
param_51 = _e490;
let _e491 = wwL;
param_52 = _e491;
param_53 = (_e484 + (_e485 * _e487));
let _e492 = wwSt;
param_54 = _e492;
let _e493 = wwPair_f((&param_51), (&param_52), (&param_53), (&param_54));
if (_e493.y > 0f) {
let _e496 = (*q_5);
param_55 = _e496;
param_56 = _e493.y;
let _e497 = wwThrough_f((&param_55), (&param_56));
let _e499 = given.uCue;
phi_7350_ = mix(_e497, 1f, (0.3f * _e499));
} else {
phi_7350_ = 1f;
}
let _e503 = phi_7350_;
return _e503;
}
fn wwCone_f(o_1: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, r_1: ptr<function, f32>, s_3: ptr<function, f32>) -> f32 {
var phi_7214_: f32;
var phi_7213_: f32;
let _e481 = (*r_1);
let _e482 = (*s_3);
let _e484 = (*o_1)[1u];
let _e486 = (_e481 + (_e482 * _e484));
let _e487 = (*d_2);
let _e489 = (*d_2);
let _e492 = (*s_3);
let _e493 = (*s_3);
let _e496 = (*d_2)[1u];
let _e498 = (*d_2)[1u];
let _e500 = (dot(_e487.xz, _e489.xz) - (((_e492 * _e493) * _e496) * _e498));
let _e501 = (*o_1);
let _e503 = (*d_2);
let _e506 = (*s_3);
let _e508 = (*d_2)[1u];
let _e510 = (dot(_e501.xz, _e503.xz) - ((_e506 * _e486) * _e508));
let _e511 = (*o_1);
let _e513 = (*o_1);
let _e517 = (dot(_e511.xz, _e513.xz) - (_e486 * _e486));
let _e520 = ((_e510 * _e510) - (_e500 * _e517));
if (_e520 < 0f) {
return 1000f;
}
let _e522 = sqrt(_e520);
if (_e510 < 0f) {
if (_e500 > 0.00001f) {
phi_7214_ = min(((_e522 - _e510) / _e500), 1000f);
} else {
phi_7214_ = 1000f;
}
let _e529 = phi_7214_;
return _e529;
}
let _e530 = (_e510 + _e522);
if (_e530 > 0.00001f) {
phi_7213_ = min((max(-(_e517), 0f) / _e530), 1000f);
} else {
phi_7213_ = 1000f;
}
let _e537 = phi_7213_;
return _e537;
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e478 = (*a_3);
let _e479 = cos(_e478);
let _e480 = (*a_3);
let _e481 = sin(_e480);
return mat2x2<f32>(vec2<f32>(_e479, -(_e481)), vec2<f32>(_e481, _e479));
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_57: vec2<f32>;
var param_58: f32;
var phi_7212_: f32;
var phi_7211_: f32;
var phi_7210_: i32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
phi_7212_ = 0.5f;
phi_7211_ = 0f;
phi_7210_ = 0i;
loop {
let _e481 = phi_7212_;
let _e483 = phi_7211_;
let _e485 = phi_7210_;
local_13 = _e483;
if (_e485 < 5i) {
let _e487 = (*p_4);
param_57 = _e487;
let _e488 = noise_f((&param_57));
param_58 = 0.5f;
let _e491 = rot_f((&param_58));
let _e492 = (*p_4);
(*p_4) = (((_e491 * _e492) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_14 = (_e481 * 0.5f);
local_15 = (_e483 + (_e481 * _e488));
continue;
} else {
break;
}
continuing {
let _e502 = local_14;
phi_7212_ = _e502;
let _e505 = local_15;
phi_7211_ = _e505;
phi_7210_ = (_e485 + 1i);
}
}
let _e499 = local_13;
return _e499;
}
fn wwOutside_f(rd: ptr<function, vec3<f32>>, cloud: ptr<function, bool>) -> vec3<f32> {
var param_59: vec2<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var phi_7219_: vec3<f32>;
var phi_7217_: f32;
let _e491 = (*rd)[1u];
let _e493 = vec3(smoothstep(0f, 0.7f, _e491));
let _e497 = wwEve;
let _e503 = wwNight;
let _e505 = mix(mix((mix(vec3<f32>(0.75f, 0.88f, 0.97f), vec3<f32>(0.2f, 0.46f, 0.84f), _e493) * 1.4f), mix(vec3<f32>(1.9f, 0.85f, 0.36f), vec3<f32>(0.45f, 0.36f, 0.55f), _e493), vec3(_e497)), mix(vec3<f32>(0.07f, 0.1f, 0.17f), vec3<f32>(0.015f, 0.025f, 0.06f), vec3(smoothstep(0f, 0.8f, _e491))), vec3(_e503));
let _e506 = (*cloud);
phi_7219_ = _e505;
if (_e506 && (_e491 > 0.05f)) {
let _e509 = (*rd);
let _e515 = given.uTime;
let _e521 = ((_e509.xz / vec2((_e491 + 0.35f))) - vec2<f32>((0.52f + (0.1f * sin((_e515 * 0.011f)))), 1.02f));
param_59 = ((((_e521 * vec2<f32>(1f, 1.5f)) * 3.2f) + vec2<f32>(4f, 4f)) + vec2<f32>((_e515 * 0.004f), 0f));
let _e528 = fbm_f((&param_59));
let _e530 = length((_e521 * vec2<f32>(1f, 2.1f)));
param_60 = vec3<f32>(2.6f, 2.5f, 2.3f);
param_61 = vec3<f32>(2.3f, 1f, 0.55f);
param_62 = vec3<f32>(0.16f, 0.19f, 0.27f);
let _e537 = wwHour_f((&param_60), (&param_61), (&param_62));
phi_7219_ = mix(_e505, (_e537 * (0.75f + (0.4f * _e528))), vec3((smoothstep(0f, 0.35f, ((_e528 - 0.1f) - (((1.1f * _e530) * _e530) * 1.6f))) * 0.9f)));
}
let _e545 = phi_7219_;
param_63 = vec3<f32>(1.15f, 1.05f, 0.45f);
param_64 = vec3<f32>(1.2f, 0.5f, 0.22f);
param_65 = vec3<f32>(0.05f, 0.07f, 0.11f);
let _e546 = wwHour_f((&param_63), (&param_64), (&param_65));
let _e548 = (*rd)[2u];
if (_e548 > 0f) {
let _e551 = (*rd)[0u];
let _e552 = (*rd)[2u];
phi_7217_ = (_e551 / _e552);
} else {
phi_7217_ = 0f;
}
let _e555 = phi_7217_;
param_66 = vec2<f32>((_e555 * 4f), 2.5f);
let _e558 = noise_f((&param_66));
param_67 = -0.006f;
param_68 = 0.006f;
param_69 = (_e491 - (0.02f + (0.05f * _e558)));
let _e564 = wwOff_f((&param_67), (&param_68), (&param_69));
let _e565 = (*rd)[2u];
return mix((_e546 * (0.8f + (0.2f * smoothstep(-0.3f, 0f, _e491)))), mix(_e545, mix((_e546 * vec3<f32>(0.25f, 0.4f, 0.35f)), _e545, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((_e564 * smoothstep(0f, 0.2f, _e565)))), vec3(smoothstep(-0.04f, 0.02f, _e491)));
}
fn wwWater_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_70: vec3<f32>;
var param_71: bool;
var phi_7351_: vec3<f32>;
let _e481 = (*rd_1)[2u];
let _e483 = ((_e481 * 0.5f) + 0.5f);
let _e484 = (*rd_1);
let _e485 = wwL;
let _e498 = given.uLow;
let _e502 = given.uCue;
let _e505 = (mix(mix(vec3<f32>(0.008f, 0.03f, 0.022f), vec3<f32>(0.045f, 0.16f, 0.09f), vec3(smoothstep(0.1f, 0.6f, _e483))), vec3<f32>(0.62f, 0.86f, 0.42f), vec3((smoothstep(0.6f, 1f, _e483) * 0.75f))) + ((vec3<f32>(0.9f, 1f, 0.5f) * pow(clamp(dot(_e484, _e485), 0f, 1f), 10f)) * ((0.6f + (0.6f * _e498)) + _e502)));
let _e508 = wwEve;
let _e511 = mix(_e505, (_e505.yyy * vec3<f32>(1.35f, 0.72f, 0.25f)), vec3((0.9f * _e508)));
let _e514 = wwNight;
let _e516 = mix(_e511, ((_e511 * vec3<f32>(0.06f, 0.16f, 0.3f)) * 1.2f), vec3(_e514));
let _e519 = given.uOwn[6i];
let _e521 = max(-(_e519), 0f);
if (_e521 > 0f) {
let _e523 = (*rd_1);
param_70 = _e523.xzy;
param_71 = true;
let _e525 = wwOutside_f((&param_70), (&param_71));
phi_7351_ = mix(_e516, _e525, vec3(_e521));
} else {
phi_7351_ = _e516;
}
let _e529 = phi_7351_;
return _e529;
}
fn wwRay_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e478 = wwFwd;
let _e479 = wwLens;
let _e481 = wwRgt;
let _e483 = (*p_5)[0u];
let _e486 = wwTop;
let _e488 = (*p_5)[1u];
return normalize((((_e478 * _e479) + (_e481 * _e483)) + (_e486 * _e488)));
}
fn wwLook_f(yaw: ptr<function, f32>, pitch: ptr<function, f32>) {
let _e479 = (*yaw);
let _e481 = (*pitch);
let _e484 = (*pitch);
let _e486 = (*yaw);
let _e488 = (*pitch);
wwFwd = vec3<f32>((sin(_e479) * cos(_e481)), sin(_e484), (cos(_e486) * cos(_e488)));
let _e492 = (*yaw);
let _e494 = (*yaw);
wwRgt = vec3<f32>(cos(_e492), 0f, -(sin(_e494)));
let _e498 = wwFwd;
let _e499 = wwRgt;
wwTop = cross(_e498, _e499);
return;
}
fn wwTrap_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var eye: vec3<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var rd_2: vec3<f32>;
var param_75: vec2<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var q_6: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var I_1: vec3<f32>;
var param_86: vec3<f32>;
var param_87: f32;
var n_1: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var pc_1: vec4<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: vec4<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var o_2: vec3<f32>;
var h2_: vec2<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: f32;
var hs: vec2<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var q_7: vec3<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var n_2: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var n_3: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var nq: vec2<f32>;
var m2_: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var lv: array<f32, 5>;
var param_146: f32;
var param_147: f32;
var fc: vec3<f32>;
var c_8: vec3<f32>;
var param_148: vec3<f32>;
var x_4: vec2<f32>;
var param_149: vec3<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: vec3<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var c_9: vec3<f32>;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: vec3<f32>;
var phi_7377_: f32;
var phi_7379_: f32;
var phi_7385_: vec3<f32>;
var phi_7384_: vec3<f32>;
var phi_7382_: f32;
var phi_7387_: vec3<f32>;
var phi_7413_: vec3<f32>;
var phi_5236_: bool;
var phi_5243_: bool;
var phi_7389_: f32;
var phi_5257_: bool;
var phi_5264_: bool;
var phi_5271_: bool;
var phi_7419_: f32;
var phi_7415_: vec3<f32>;
var phi_5355_: bool;
var phi_7435_: vec3<f32>;
var phi_7425_: f32;
var phi_7452_: f32;
var phi_7434_: vec3<f32>;
var phi_7453_: f32;
var phi_7436_: vec3<f32>;
var phi_7429_: i32;
var phi_7462_: f32;
var phi_7463_: f32;
var phi_7464_: f32;
var phi_7465_: f32;
var phi_7478_: f32;
var phi_7475_: vec3<f32>;
var phi_7451_: f32;
var phi_7433_: vec3<f32>;
var phi_7431_: f32;
var phi_7430_: i32;
var local_16: f32;
var phi_7440_: vec3<f32>;
var phi_7437_: i32;
var phi_6155_: bool;
var phi_6163_: bool;
var phi_7456_: f32;
var phi_7476_: vec3<f32>;
var phi_7439_: vec3<f32>;
var phi_7438_: i32;
var phi_6457_: bool;
var phi_7442_: f32;
var phi_7477_: vec3<f32>;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: vec3<f32>;
let _e590 = given.uTime;
let _e593 = given.uOwn[3i];
wwSt = (0.16f * _e593);
wwR0_ = (1f - (0.1f * _e593));
let _e599 = given.uOwn[4i];
wwEnd = (3.1f * exp2((-0.55f * _e599)));
let _e603 = wwEnd;
wwMouthS = (_e603 - 1.05f);
wwMouthR = (0.27f + (0.12f * _e599));
let _e607 = wwR0_;
let _e608 = wwSt;
let _e609 = wwEnd;
let _e612 = wwMouthR;
let _e614 = wwEnd;
let _e615 = wwMouthS;
wwFk = (((_e607 + (_e608 * _e609)) - _e612) / (_e614 - _e615));
let _e619 = given.uDrone;
wwL = normalize(vec3<f32>((-0.5f + (0.3f * _e619)), ((0.25f + (0.05f * sin((_e590 * 0.019f)))) + (0.12f * _e619)), 0.95f));
let _e630 = wwSunC;
let _e633 = given.uOwn[6i];
let _e635 = max(-(_e633), 0f);
let _e636 = vec3(_e635);
let _e640 = given.uLevel;
let _e644 = given.uCue;
let _e647 = ((_e630 * mix(vec3<f32>(0.85f, 1.05f, 0.65f), vec3<f32>(1f, 1f, 1f), _e636)) * ((0.9f + (0.4f * _e640)) + (0.5f * _e644)));
let _e654 = given.uOwn[5i];
let _e665 = vec3<f32>((0.22f + (0.03f * sin((_e590 * 0.023f)))), (0.05f + (0.58f * _e654)), ((0.1f + (0.05f * sin((_e590 * 0.031f)))) - ((0.5f * _e654) * abs(_e654))));
eye = _e665;
wwEye = _e665;
wwLens = 0.6f;
let _e667 = given.uTravel;
param_72 = (0.2f + (0.06f * sin((_e667 * 0.011f))));
param_73 = ((0.25f * _e654) - 0.14f);
wwLook_f((&param_72), (&param_73));
let _e674 = wwFwd;
wwFwd = _e674.xzy;
let _e676 = wwRgt;
wwRgt = _e676.xzy;
let _e678 = wwTop;
wwTop = _e678.xzy;
param_74 = (0.1f + (0.02f * sin((_e590 * 0.027f))));
let _e684 = rot_f((&param_74));
let _e685 = (*p_6);
let _e686 = (_e684 * _e685);
param_75 = _e686;
let _e687 = wwRay_f((&param_75));
rd_2 = _e687;
param_76 = _e687;
let _e688 = wwWater_f((&param_76));
param_77 = vec3<f32>(0f, 0f, 1f);
let _e689 = wwWater_f((&param_77));
wwDay = _e689;
let _e690 = wwL;
param_78 = _e690;
let _e691 = wwWater_f((&param_78));
wwBright = _e691;
let _e693 = given.uSpace;
let _e699 = ((0.13f * (1f + (0.6f * _e693))) * (1f - (0.9f * _e635)));
param_79 = _e665;
param_80 = _e687;
let _e700 = wwR0_;
param_81 = _e700;
let _e701 = wwSt;
param_82 = _e701;
let _e702 = wwCone_f((&param_79), (&param_80), (&param_81), (&param_82));
phi_7384_ = _e688;
phi_7382_ = 1f;
if (_e702 < 30f) {
let _e705 = (_e665 + (_e687 * _e702));
q_6 = _e705;
if (length(_e705.xz) > 0.001f) {
let _e710 = q_6[0u];
let _e712 = q_6[2u];
phi_7377_ = atan2(_e710, _e712);
} else {
phi_7377_ = 0f;
}
let _e715 = phi_7377_;
let _e716 = wwPx;
let _e717 = (_e702 * _e716);
param_83 = _e715;
let _e721 = q_6[1u];
param_84 = _e721;
param_85 = (_e717 * 2.1666665f);
let _e722 = wwBars_f((&param_83), (&param_84), (&param_85));
let _e723 = wwUp;
let _e724 = wwWeave;
let _e725 = wwDs;
let _e726 = wwWs;
let _e727 = wwIdx;
let _e728 = wwF;
let _e729 = wwTh;
let _e730 = wwV;
let _e731 = q_6[1u];
let _e733 = floor((_e731 * 1.5625f));
let _e734 = wwJ;
phi_7385_ = _e688;
if (_e722 < 0.998f) {
let _e736 = cos(_e715);
let _e737 = sin(_e715);
let _e739 = vec3<f32>(_e736, 0f, -(_e737));
let _e741 = -(vec3<f32>(_e737, 0f, _e736));
I_1 = _e741;
let _e742 = wwL;
if (dot(_e741, _e742) > -0.5f) {
param_86 = (_e705 + (_e741 * 0.03f));
let _e747 = wwTrapSun_f((&param_86));
phi_7379_ = _e747;
} else {
phi_7379_ = 0f;
}
let _e749 = phi_7379_;
let _e750 = q_6[1u];
let _e752 = wwEnd;
let _e755 = given.uHits;
let _e757 = ((_e750 - 0.5f) - ((_e752 - 0.8f) * _e755));
let _e760 = clamp((_e725 / max(_e726, 0.001f)), -1f, 1f);
param_87 = (_e727 + 9f);
let _e762 = hash11_f((&param_87));
param_88 = _e741;
param_89 = _e739;
param_90 = _e760;
let _e763 = wwRound_f((&param_88), (&param_89), (&param_90));
n_1 = _e763;
let _e764 = wwCane;
let _e765 = wwBark;
let _e770 = q_6[1u];
param_91 = vec2<f32>((_e770 * 5f), (_e727 * 3.1f));
let _e774 = noise_f((&param_91));
let _e780 = (((mix(_e764, _e765, vec3((_e762 * 0.6f))) * vec3<f32>(0.85f, 1.05f, 0.8f)) * (0.75f + (0.35f * _e774))) * mix(0.5f, 1f, smoothstep(0f, 0.05f, _e728)));
let _e782 = given.uTexture;
let _e786 = q_6[1u];
param_92 = vec2<f32>((_e715 * 1.6f), (_e786 * 2.6f));
let _e789 = wwNet_f((&param_92));
let _e791 = (0.65f + ((0.6f + (0.7f * _e782)) * _e789));
let _e792 = wwDay;
let _e794 = n_1[2u];
let _e800 = ((_e792 * (0.02f + (0.15f * clamp(_e794, 0f, 1f)))) + (_e688 * 0.08f));
let _e801 = (_e647 * _e749);
let _e802 = wwL;
let _e810 = wwBright;
let _e816 = I_1[2u];
let _e825 = ((cos((40f * _e715)) * 0.5f) + 0.5f);
let _e838 = q_6[1u];
let _e839 = wwEnd;
param_93 = vec2<f32>((_e838 / _e839), (0.5f + (_e715 * 0.15278873f)));
let _e845 = piece_f((&param_93));
pc_1 = _e845;
let _e846 = wwBark;
let _e848 = wwCane;
param_94 = (_e733 + _e734);
let _e851 = hash11_f((&param_94));
param_95 = _e845;
let _e857 = wwDye_f((&param_95));
let _e860 = pc_1[3u];
param_96 = vec2<f32>((_e715 * 30f), ((_e729 * 3f) + (_e734 * 5f)));
let _e871 = noise_f((&param_96));
let _e874 = (mix((mix((_e846 * 1.3f), (_e848 * 1.35f), vec3((0.55f + (0.35f * _e851)))) * vec3<f32>(1f, 0.98f, 0.75f)), (_e857 * 0.8f), vec3((0.6f * clamp((_e860 * 1.4f), 0f, 1f)))) * (0.7f + (0.5f * _e871)));
let _e882 = ((1f - ((0.55f * _e729) * _e729)) * mix(1f, (0.45f + (0.55f * smoothstep(-0.8f, 0.5f, _e730))), _e825));
let _e884 = wwL;
let _e893 = given.uLoop;
let _e895 = (_e715 - (6.2831855f * _e893));
param_97 = _e895;
let _e896 = wwWrap_f((&param_97));
param_98 = (_e896 * 2.2f);
let _e898 = wwBell_f((&param_98));
let _e903 = given.uEnergy;
let _e907 = pc_1[3u];
let _e910 = wwNight;
let _e916 = given.uKind[3i];
param_99 = _e916;
let _e917 = wwInk_f((&param_99));
let _e920 = given.uPhrase;
let _e923 = q_6[1u];
param_100 = 0f;
param_101 = 0.2f;
param_102 = abs((_e923 - 1.6f));
let _e926 = wwOff_f((&param_100), (&param_101), (&param_102));
param_103 = _e895;
let _e929 = wwWrap_f((&param_103));
let _e937 = given.uKind[4i];
let _e953 = given.uKeys;
param_104 = vec2<f32>(_e727, ((_e733 * 3f) + _e734));
let _e958 = hash21_f((&param_104));
phi_7385_ = mix(_e688, mix((((_e780 * ((((_e801 * clamp(dot(_e763, _e802), 0f, 1f)) * _e791) * 1.7f) + _e800)) + (((_e780 * _e810) * pow(abs(_e760), 4f)) * clamp((0.16f - (0.24f * _e816)), 0f, 1f))) + ((((_e780 * (_e647 + (_e937 * 2f))) * _e755) * exp(((-(_e757) * _e757) * 14f))) * (1f - ((0.8f * _e760) * _e760)))), (((((_e874 * _e882) * ((((_e801 * clamp(dot(normalize(((_e741 + vec3<f32>(0f, (_e729 * 0.8f), 0f)) + ((_e739 * 0.5f) * sin(((20f * _e715) + (3.1415927f * (_e734 + _e733))))))), _e884), 0f, 1f)) * _e791) * 1.7f) + _e800)) + ((((((_e874 + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e882) * _e898) * (0.1f + (0.4f * _e903))) * (1f + _e907)) * mix(1f, 0.4f, _e910))) + (((((_e917 * _e882) * _e920) * 0.7f) * _e926) * smoothstep(0f, 0.3f, ((_e920 * 3.2f) - abs(_e929))))) + (((((vec3<f32>(0.9f, 1f, 0.6f) * _e953) * step(0.8f, _e958)) * _e825) * _e825) * (1f - (_e729 * _e729)))), vec3(clamp(((_e724 * smoothstep(-0.25f, 0.25f, ((_e730 + 2f) - (2f * _e723)))) / max((1f - _e722), 0.01f)), 0f, 1f))), vec3(exp((-(_e702) * _e699))));
}
let _e984 = phi_7385_;
phi_7384_ = _e984;
phi_7382_ = _e722;
}
let _e986 = phi_7384_;
let _e988 = phi_7382_;
phi_7413_ = _e986;
if (_e988 > 0.002f) {
let _e991 = eye[2u];
let _e994 = rd_2[2u];
let _e997 = ((_e991 + 1.45f) / max(-(_e994), 0.02f));
param_105 = 6f;
param_106 = 9f;
param_107 = _e997;
let _e1002 = wwOff_f((&param_105), (&param_106), (&param_107));
let _e1003 = (exp(((-(_e997) * _e699) * 1.3f)) * _e1002);
if (_e1003 > 0f) {
param_108 = (_e665 + (_e687 * _e997));
param_109 = _e647;
let _e1007 = wwBed_f((&param_108), (&param_109));
phi_7387_ = mix(_e688, _e1007, vec3(_e1003));
} else {
phi_7387_ = _e688;
}
let _e1011 = phi_7387_;
phi_7413_ = mix(_e986, _e1011, vec3(_e988));
}
let _e1015 = phi_7413_;
let _e1016 = wwMouthS;
let _e1018 = (_e665 - vec3<f32>(0f, _e1016, 0f));
o_2 = _e1018;
let _e1019 = wwMouthR;
let _e1020 = wwFk;
let _e1022 = o_2[1u];
param_110 = _e1018;
param_111 = _e687;
param_112 = (_e1019 + (_e1020 * _e1022));
let _e1025 = wwFk;
param_113 = _e1025;
let _e1026 = wwPair_f((&param_110), (&param_111), (&param_112), (&param_113));
h2_ = _e1026;
let _e1027 = o_2[1u];
let _e1029 = rd_2[1u];
hs = (vec2(_e1027) + (_e1026 * _e1029));
let _e1033 = wwEnd;
let _e1034 = wwMouthS;
let _e1035 = (_e1033 - _e1034);
let _e1036 = wwMouthR;
let _e1037 = wwFk;
let _e1040 = max(-0.1f, (0.02f - (_e1036 / _e1037)));
let _e1042 = h2_[0u];
let _e1043 = (_e1042 > 0f);
phi_5236_ = _e1043;
if _e1043 {
let _e1045 = hs[0u];
phi_5236_ = (_e1045 > _e1040);
}
let _e1048 = phi_5236_;
phi_5243_ = _e1048;
if _e1048 {
let _e1050 = hs[0u];
phi_5243_ = (_e1050 < _e1035);
}
let _e1053 = phi_5243_;
phi_7389_ = 1000f;
if _e1053 {
let _e1054 = h2_[0u];
phi_7389_ = _e1054;
}
let _e1056 = phi_7389_;
let _e1058 = h2_[1u];
let _e1059 = (_e1058 > 0f);
phi_5257_ = _e1059;
if _e1059 {
let _e1060 = h2_[1u];
phi_5257_ = (_e1060 < _e1056);
}
let _e1063 = phi_5257_;
phi_5264_ = _e1063;
if _e1063 {
let _e1065 = hs[1u];
phi_5264_ = (_e1065 > _e1040);
}
let _e1068 = phi_5264_;
phi_5271_ = _e1068;
if _e1068 {
let _e1070 = hs[1u];
phi_5271_ = (_e1070 < _e1035);
}
let _e1073 = phi_5271_;
phi_7419_ = _e1056;
if _e1073 {
let _e1074 = h2_[1u];
phi_7419_ = _e1074;
}
let _e1076 = phi_7419_;
let _e1077 = wwEnd;
let _e1079 = eye[1u];
let _e1081 = rd_2[1u];
let _e1083 = ((_e1077 - _e1079) / max(_e1081, 0.05f));
let _e1087 = (_e665.xz + (_e687.xz * _e1083));
let _e1088 = dot(_e1087, _e1087);
let _e1091 = exp((_e1088 * -0.9f));
let _e1093 = given.uMid;
param_114 = vec3<f32>(1f, 1f, 1f);
param_115 = vec3<f32>(1.4f, 0.7f, 0.3f);
param_116 = vec3<f32>(0.1f, 0.2f, 0.36f);
let _e1099 = wwHour_f((&param_114), (&param_115), (&param_116));
let _e1100 = ((vec3<f32>(0.5f, 0.8f, 0.36f) * ((1.1f + (0.5f * _e1093)) + (0.8f * _e644))) * _e1099);
let _e1102 = wwR0_;
let _e1104 = wwSt;
let _e1105 = wwEnd;
param_117 = -0.02f;
param_118 = 0.02f;
param_119 = ((length(_e1087) - _e1102) - (_e1104 * _e1105));
let _e1108 = wwOff_f((&param_117), (&param_118), (&param_119));
phi_7415_ = _e1100;
if (_e635 > 0f) {
phi_7415_ = mix(_e1100, _e688, _e636);
}
let _e1112 = phi_7415_;
let _e1113 = (_e702 > _e1083);
phi_5355_ = _e1113;
if _e1113 {
let _e1114 = rd_2[1u];
phi_5355_ = (_e1114 > 0.05f);
}
let _e1117 = phi_5355_;
phi_7435_ = _e1015;
if _e1117 {
phi_7435_ = mix(_e1015, (_e1112 * (0.25f + (0.95f * _e1091))), vec3(_e1108));
}
let _e1124 = phi_7435_;
phi_7452_ = _e702;
phi_7434_ = _e1124;
if (_e1076 < _e702) {
let _e1127 = (_e665 + (_e687 * _e1076));
q_7 = _e1127;
let _e1129 = q_7[1u];
let _e1130 = wwMouthS;
let _e1131 = (_e1129 - _e1130);
if (length(_e1127.xz) > 0.001f) {
let _e1136 = q_7[0u];
let _e1138 = q_7[2u];
phi_7425_ = atan2(_e1136, _e1138);
} else {
phi_7425_ = 0f;
}
let _e1141 = phi_7425_;
let _e1142 = wwMouthR;
let _e1143 = wwFk;
let _e1145 = (_e1142 + (_e1143 * _e1131));
let _e1148 = floor(((_e1141 * 4.1380286f) + 0.5f));
let _e1149 = (_e1148 + 52f);
param_120 = ((_e1149 - (floor((_e1149 / 26f)) * 26f)) + 21f);
let _e1155 = hash11_f((&param_120));
let _e1161 = ((_e1141 - ((_e1148 + (0.25f * (_e1155 - 0.5f))) * 0.24166097f)) * _e1145);
let _e1163 = ((0.55f * _e1155) * _e1155);
let _e1172 = (((_e1145 * 0.24166097f) * mix(0.2f, 0.4f, smoothstep(0f, 0.9f, _e1131))) * smoothstep((_e1163 + -0.09f), (_e1163 + 0.089999996f), _e1131));
let _e1173 = wwPx;
let _e1174 = (_e1076 * _e1173);
param_121 = (_e1174 * 1.6666666f);
param_122 = (abs((_e1131 - 0.62f)) - 0.022f);
let _e1179 = wwIn_f((&param_121), (&param_122));
param_123 = (_e1174 * 2.3333333f);
param_124 = (abs(_e1161) - _e1172);
let _e1183 = wwIn_f((&param_123), (&param_124));
let _e1187 = cos(_e1141);
let _e1188 = sin(_e1141);
let _e1191 = wwFk;
param_125 = normalize(vec3<f32>(_e1188, -(_e1191), _e1187));
param_126 = vec3<f32>(_e1187, 0f, -(_e1188));
param_127 = clamp((_e1161 / max(_e1172, 0.001f)), -1f, 1f);
let _e1198 = wwRound_f((&param_125), (&param_126), (&param_127));
n_2 = _e1198;
param_128 = _e1127;
let _e1199 = wwTrapSun_f((&param_128));
let _e1200 = wwCane;
let _e1202 = wwBark;
param_129 = vec2<f32>((_e1131 * 14f), (_e1148 * 2.3f));
let _e1212 = noise_f((&param_129));
let _e1217 = wwL;
let _e1222 = wwDay;
let _e1224 = n_2[2u];
param_130 = 0f;
param_131 = 0.5f;
param_132 = _e1131;
let _e1230 = wwOff_f((&param_130), (&param_131), (&param_132));
phi_7452_ = _e1076;
phi_7434_ = mix(((_e1112 * (0.25f + (0.95f * _e1091))) * mix(1f, 0.35f, smoothstep(0.2f, 0.9f, _e1131))), mix(_e688, (((mix((_e1200 * 1.1f), _e1202, vec3(((_e1155 * 0.35f) + (0.5f * _e1179)))) * vec3<f32>(0.9f, 1f, 0.75f)) * (0.75f + (0.4f * _e1212))) * (((((_e647 * _e1199) * clamp(dot(_e1198, _e1217), 0f, 1f)) * 1.2f) + (_e1222 * (0.12f + (0.22f * clamp(_e1224, 0f, 1f))))) + (_e1112 * (0.1f + (0.5f * _e1230))))), vec3(exp((-(_e1076) * _e699)))), vec3(max((_e1183 * step(0.0005f, _e1172)), _e1179)));
}
let _e1250 = phi_7452_;
let _e1252 = phi_7434_;
let _e1253 = max(_e633, 0f);
phi_7451_ = _e1250;
phi_7433_ = _e1252;
if (_e1253 > 0f) {
phi_7453_ = _e1250;
phi_7436_ = _e1252;
phi_7429_ = 0i;
loop {
let _e1256 = phi_7453_;
let _e1258 = phi_7436_;
let _e1260 = phi_7429_;
local_18 = _e1256;
local_19 = _e1258;
if (_e1260 < 5i) {
let _e1262 = f32(_e1260);
param_133 = (_e1262 + 12f);
let _e1264 = hash11_f((&param_133));
param_134 = ((_e1262 * 3f) + 1f);
let _e1267 = hash11_f((&param_134));
let _e1270 = (_e1253 * (0.14f + (0.1f * _e1267)));
param_135 = (_e1262 + 4f);
let _e1286 = hash11_f((&param_135));
let _e1297 = vec3<f32>((select(-1f, 1f, ((_e1260 - (i32(floor((f32(_e1260) / f32(2i)))) * 2i)) == 0i)) * (0.2f + (0.25f * _e1264))), (0.8f + (0.2f * _e1262)), ((0.24f - (0.5f * _e1286)) + (0.03f * sin(((_e590 * (0.21f + (0.1f * _e1264))) + (_e1262 * 2f))))));
let _e1298 = (_e665 - _e1297);
let _e1299 = dot(_e1298, _e687);
let _e1304 = (((_e1299 * _e1299) - dot(_e1298, _e1298)) + (_e1270 * _e1270));
if (_e1304 < 0f) {
phi_7478_ = _e1256;
phi_7475_ = _e1258;
continue;
}
let _e1307 = sqrt(_e1304);
let _e1308 = (-(_e1299) - _e1307);
if ((_e1308 < 0f) || (_e1308 > _e1256)) {
phi_7478_ = _e1256;
phi_7475_ = _e1258;
continue;
}
let _e1316 = (((_e665 + (_e687 * _e1308)) - _e1297) / vec3(_e1270));
n_3 = _e1316;
let _e1319 = clamp(-(dot(_e1316, _e687)), 0f, 1f);
if (_e1260 == 0i) {
phi_7465_ = _e619;
} else {
if (_e1260 == 1i) {
let _e1325 = given.uPad;
phi_7464_ = _e1325;
} else {
if (_e1260 == 2i) {
let _e1328 = given.uTexture;
phi_7463_ = _e1328;
} else {
if (_e1260 == 3i) {
let _e1331 = given.uPhrase;
phi_7462_ = _e1331;
} else {
let _e1333 = given.uHits;
phi_7462_ = _e1333;
}
let _e1335 = phi_7462_;
phi_7463_ = _e1335;
}
let _e1337 = phi_7463_;
phi_7464_ = _e1337;
}
let _e1339 = phi_7464_;
phi_7465_ = _e1339;
}
let _e1341 = phi_7465_;
let _e1344 = given.uKind[_e1260];
param_136 = _e1344;
let _e1345 = wwInk_f((&param_136));
param_137 = normalize((refract(_e687, _e1316, 0.8f) + vec3<f32>(0f, 0f, 0.001f)));
let _e1349 = wwWater_f((&param_137));
let _e1351 = n_3[0u];
let _e1353 = n_3[1u];
let _e1357 = n_3[2u];
nq = vec2<f32>((atan2(_e1351, _e1353) * 2.2f), (_e1357 * 3.4f));
let _e1361 = nq[0u];
let _e1363 = nq[1u];
let _e1365 = nq[0u];
let _e1366 = nq[1u];
m2_ = abs((fract(vec2<f32>((_e1361 + _e1363), (_e1365 - _e1366))) - vec2<f32>(0.5f, 0.5f)));
let _e1373 = m2_[0u];
let _e1375 = m2_[1u];
param_138 = 0f;
param_139 = 0.02f;
param_140 = (min(_e1373, _e1375) - 0.04f);
let _e1378 = wwOff_f((&param_138), (&param_139), (&param_140));
let _e1387 = wwDay;
param_141 = _e1297;
let _e1390 = wwBeam_f((&param_141));
let _e1395 = wwBright;
let _e1402 = given.uEnergy;
let _e1411 = wwL;
let _e1417 = wwL;
let _e1425 = wwBark;
let _e1427 = wwL;
let _e1431 = wwDay;
phi_7478_ = _e1308;
phi_7475_ = mix(_e1258, mix(_e688, mix((((((mix((_e1258 * 0.8f), (_e1349 * 0.8f), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((_e1345 * 1.8f) + vec3<f32>(0.12f, 0.12f, 0.12f))) + (_e1345 * ((_e1387 * 0.35f) + ((_e647 * 0.1f) * _e1390)))) + ((_e1395 * pow((1f - _e1319), 2.5f)) * 0.55f)) + ((((_e1345 + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e1341) * (0.35f + (0.5f * _e1402))) * (0.5f + _e1319))) + ((_e647 + vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.8f * pow(clamp(dot(reflect(_e687, _e1316), _e1411), 0f, 1f), 40f)) + (0.25f * pow(clamp(dot(refract(_e687, _e1316, 0.7f), _e1417), 0f, 1f), 9f))))), (_e1425 * ((((_e647 * 0.5f) * clamp(dot(_e1316, _e1427), 0f, 1f)) + (_e1431 * 0.5f)) + vec3<f32>(0.02f, 0.02f, 0.02f))), vec3(((_e1378 * step(_e1264, 0.6f)) * 0.85f))), vec3(exp((-(_e1308) * _e699)))), vec3(clamp((_e1307 / (_e1270 * 0.05f)), 0f, 1f)));
continue;
} else {
break;
}
continuing {
let _e1450 = phi_7478_;
let _e1452 = phi_7475_;
phi_7453_ = _e1450;
phi_7436_ = _e1452;
phi_7429_ = (_e1260 + 1i);
}
}
let _e1875 = local_18;
phi_7451_ = _e1875;
let _e1878 = local_19;
phi_7433_ = _e1878;
}
let _e1455 = phi_7451_;
let _e1457 = phi_7433_;
phi_7431_ = 0f;
phi_7430_ = 0i;
loop {
let _e1459 = phi_7431_;
let _e1461 = phi_7430_;
local_16 = _e1459;
if (_e1461 < 2i) {
let _e1464 = (0.9f * f32(_e1461));
let _e1465 = (0.6f + _e1464);
let _e1467 = (_e665 + (_e687 * _e1465));
param_142 = _e1467;
let _e1474 = wwBeam_f((&param_142));
param_143 = 0.3f;
param_144 = 1.1f;
param_145 = length(_e1467.xz);
let _e1478 = wwOff_f((&param_143), (&param_144), (&param_145));
local_20 = (_e1459 + (((smoothstep(0f, 0.12f, (_e1455 - _e1465)) * exp(((-0.6f - _e1464) * 0.35f))) * _e1474) * _e1478));
continue;
} else {
break;
}
continuing {
let _e1881 = local_20;
phi_7431_ = _e1881;
phi_7430_ = (_e1461 + 1i);
}
}
let _e1484 = local_16;
let _e1489 = given.uPad;
let _e1497 = given.uTexture;
let _e1499 = given.uPhrase;
lv = array<f32, 5>(_e619, _e1489, _e1497, _e1499, 0f);
phi_7440_ = (_e1457 + (((_e647 * vec3<f32>(0.45f, 0.75f, 0.35f)) * (_e1484 * (1f - _e635))) * ((0.03f + (0.04f * _e1489)) + (0.06f * _e644))));
phi_7437_ = 0i;
loop {
let _e1502 = phi_7440_;
let _e1504 = phi_7437_;
local_21 = _e1502;
if (_e1504 < 5i) {
let _e1506 = f32(_e1504);
param_146 = (_e1506 + 2f);
let _e1508 = hash11_f((&param_146));
param_147 = (_e1506 + 31f);
let _e1510 = hash11_f((&param_147));
let _e1520 = (((_e590 * (0.09f + (0.07f * _e1508))) + (_e1508 * 6.2831855f)) + (0.5f * sin(((_e590 * 0.13f) + _e1506))));
let _e1531 = sin(_e1520);
let _e1534 = wwEnd;
let _e1546 = vec3<f32>((((0.2f * _e1510) - 0.1f) + ((0.45f * cos(_e1520)) * (0.6f + (0.5f * _e1510)))), (((0.95f + (0.75f * _e1510)) + (0.2f * _e1531)) * min((_e1534 * 0.33f), 1.2f)), ((-0.06f + (0.5f * (_e1508 - 0.5f))) + (0.06f * sin((_e1520 + (_e1510 * 6f))))));
fc = _e1546;
let _e1547 = (_e1506 * 2.4f);
let _e1553 = given.uHits;
let _e1558 = (_e1546.xz + (((vec2<f32>(cos(_e1547), sin(_e1547)) * 0.88f) * _e1553) * (1f - _e1553)));
fc[0u] = _e1558.x;
fc[2u] = _e1558.y;
let _e1563 = fc;
param_148 = _e1563;
let _e1564 = wwProj_f((&param_148));
c_8 = _e1564;
let _e1566 = c_8[2u];
let _e1571 = ((0.6f / max(_e1566, 0.1f)) * (0.11f + (0.05f * _e1508)));
let _e1572 = -(_e1531);
x_4 = ((_e686 - _e1564.xy) / vec2(_e1571));
let _e1577 = abs(_e1572);
let _e1584 = x_4[0u];
x_4[0u] = (_e1584 / ((0.35f + (0.65f * _e1577)) * select(1f, -1f, (_e1572 < 0f))));
let _e1586 = (_e635 > 0.5f);
phi_6155_ = _e1586;
if !(_e1586) {
let _e1588 = x_4[0u];
phi_6155_ = (abs(_e1588) > 1.6f);
}
let _e1592 = phi_6155_;
phi_6163_ = _e1592;
if !(_e1592) {
let _e1595 = x_4[1u];
phi_6163_ = (abs(_e1595) > 0.8f);
}
let _e1599 = phi_6163_;
if (_e1599 || (_e1566 > _e1455)) {
phi_7476_ = _e1502;
continue;
}
let _e1602 = x_4[0u];
let _e1610 = x_4[0u];
let _e1615 = x_4[1u];
x_4[1u] = (_e1615 + (((0.06f * sin((((_e1602 * 2.6f) + (_e590 * 3.1f)) + (_e1506 * 2f)))) * (1f - _e1610)) * 0.5f));
let _e1617 = x_4[0u];
let _e1620 = clamp(((_e1617 + 1f) * 0.5f), 0f, 1f);
let _e1626 = x_4[1u];
let _e1629 = x_4[0u];
let _e1634 = x_4[0u];
let _e1640 = x_4[1u];
let _e1643 = x_4[0u];
let _e1645 = x_4[1u];
let _e1650 = x_4[0u];
let _e1658 = wwPx;
let _e1661 = clamp((0.5f + ((max(((((0.52f * pow(_e1620, 0.6f)) * sqrt((1f - _e1620))) - abs(_e1626)) - max((abs(_e1629) - 1f), 0f)), ((((min(((0.05f + (0.26f * clamp(((-0.78f - _e1634) * 2.5f), 0f, 1f))) - abs(_e1640)), ((_e1643 + 1.06f) + (0.4f * abs(_e1645)))) - step(-0.78f, _e1650)) + 0.04f) * _e1577) - 0.04f)) * _e1571) / _e1658)), 0f, 1f);
if (_e1661 <= 0f) {
phi_7476_ = _e1502;
continue;
}
if (_e1504 < 3i) {
phi_7456_ = 1f;
} else {
let _e1672 = lv[(_e1504 - (i32(floor((f32(_e1504) / f32(5i)))) * 5i))];
phi_7456_ = smoothstep(0.02f, 0.3f, _e1672);
}
let _e1675 = phi_7456_;
let _e1685 = given.uKind[(_e1504 - (i32(floor((f32(_e1504) / f32(5i)))) * 5i))];
param_149 = _e1685;
let _e1686 = wwInk_f((&param_149));
param_150 = -0.05f;
param_151 = 0.2f;
let _e1689 = x_4[1u];
param_152 = _e1689;
let _e1690 = wwOff_f((&param_150), (&param_151), (&param_152));
let _e1693 = fc;
param_153 = _e1693;
let _e1694 = wwBeam_f((&param_153));
param_154 = -0.2f;
param_155 = 0.12f;
let _e1700 = x_4[1u];
param_156 = _e1700;
let _e1701 = wwOff_f((&param_154), (&param_155), (&param_156));
let _e1705 = wwDay;
let _e1709 = x_4;
let _e1715 = wwPx;
phi_7476_ = mix(_e1502, mix(_e688, ((mix(vec3<f32>(0.05f, 0.08f, 0.05f), mix(vec3<f32>(0.55f, 0.62f, 0.5f), (_e1686 + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(_e1690)) * (((_e647 * ((0.15f + (0.7f * _e1694)) + (1.6f * _e1553))) * (1f - (0.3f * _e1701))) + (_e1705 * 0.3f))) * (1f - clamp((0.5f - (((length((_e1709 - vec2<f32>(0.68f, 0.05f))) - (0.065f * _e1577)) * _e1571) / _e1715)), 0f, 1f))), vec3(exp((-(_e1566) * _e699)))), vec3((_e1661 * _e1675)));
continue;
} else {
break;
}
continuing {
let _e1730 = phi_7476_;
phi_7440_ = _e1730;
phi_7437_ = (_e1504 + 1i);
}
}
let _e1892 = local_21;
phi_7439_ = _e1892;
phi_7438_ = 0i;
loop {
let _e1733 = phi_7439_;
let _e1735 = phi_7438_;
local_17 = _e1733;
if (_e1735 < 8i) {
let _e1737 = f32(_e1735);
param_157 = ((_e1737 * 3.3f) + 1f);
let _e1740 = hash11_f((&param_157));
param_158 = (_e1737 + 77f);
let _e1742 = hash11_f((&param_158));
let _e1747 = fract(((_e590 * (0.035f + (0.03f * _e1740))) + _e1742));
let _e1752 = (select(1f, -1f, (_e1735 < 5i)) * (2.6f - (1.9f * _e1747)));
param_159 = vec3<f32>(((sin(_e1752) * 0.93f) + (0.02f * sin(((_e590 * 1.3f) + _e1737)))), (0.6f + (1.6f * _e1740)), (cos(_e1752) * 0.93f));
let _e1765 = wwProj_f((&param_159));
c_9 = _e1765;
let _e1767 = c_9[2u];
let _e1772 = (((0.01f + (0.014f * _e1742)) * 0.6f) / max(_e1767, 0.15f));
let _e1774 = (_e686 - _e1765.xy);
let _e1776 = (length(_e1774) / _e1772);
let _e1779 = ((_e635 > 0.5f) || (_e1776 > 1.3f));
phi_6457_ = _e1779;
if !(_e1779) {
let _e1781 = c_9[2u];
phi_6457_ = (_e1781 < 0.15f);
}
let _e1784 = phi_6457_;
if _e1784 {
phi_7477_ = _e1733;
continue;
}
param_160 = 0.85f;
param_161 = 1f;
param_162 = _e1747;
let _e1786 = wwOff_f((&param_160), (&param_161), (&param_162));
if ((_e1735 - (i32(floor((f32(_e1735) / f32(3i)))) * 3i)) == 0i) {
phi_7442_ = 0.8f;
} else {
phi_7442_ = smoothstep(0.02f, 0.3f, _e1497);
}
let _e1798 = phi_7442_;
let _e1802 = wwPx;
let _e1808 = ((_e1774 / vec2(_e1772)) - vec2<f32>(-0.3f, 0.35f));
let _e1809 = wwBright;
let _e1815 = dot(_e1808, _e1808);
let _e1820 = wwNight;
phi_7477_ = mix(_e1733, ((_e1733 * 0.7f) + ((_e1809 * (0.1f + (0.7f * pow(clamp(_e1776, 0f, 1f), 4f)))) + ((vec3<f32>(1.2f, 1.2f, 1.2f) * exp((_e1815 * -14f))) * mix(1f, 0.3f, _e1820)))), vec3((clamp((0.5f + (((1f - _e1776) * _e1772) / _e1802)), 0f, 1f) * ((smoothstep(0f, 0.1f, _e1747) * _e1786) * _e1798))));
continue;
} else {
break;
}
continuing {
let _e1830 = phi_7477_;
phi_7439_ = _e1830;
phi_7438_ = (_e1735 + 1i);
}
}
let _e1833 = given.uTone;
let _e1837 = given.uMic;
let _e1841 = local_17;
param_163 = (_e1841 * ((1.05f + (0.3f * _e1833)) + (0.15f * _e1837)));
let _e1843 = screenOf_f((&param_163));
return _e1843;
}
fn hash31_f(p_7: ptr<function, vec3<f32>>) -> f32 {
let _e478 = (*p_7);
(*p_7) = fract((_e478 * 0.1031f));
let _e481 = (*p_7);
let _e482 = (*p_7);
let _e486 = (*p_7);
(*p_7) = (_e486 + vec3(dot(_e481, (_e482.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e490 = (*p_7)[0u];
let _e492 = (*p_7)[1u];
let _e495 = (*p_7)[2u];
return fract(((_e490 + _e492) * _e495));
}
fn noise_ff(p_8: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_164: vec3<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: vec3<f32>;
let _e487 = (*p_8);
let _e488 = floor(_e487);
let _e489 = (*p_8);
let _e490 = fract(_e489);
f_1 = ((_e490 * _e490) * (vec3<f32>(3f, 3f, 3f) - (_e490 * 2f)));
param_164 = _e488;
let _e495 = hash31_f((&param_164));
param_165 = (_e488 + vec3<f32>(1f, 0f, 0f));
let _e497 = hash31_f((&param_165));
let _e499 = f_1[0u];
param_166 = (_e488 + vec3<f32>(0f, 1f, 0f));
let _e502 = hash31_f((&param_166));
param_167 = (_e488 + vec3<f32>(1f, 1f, 0f));
let _e504 = hash31_f((&param_167));
let _e505 = f_1[0u];
let _e508 = f_1[1u];
param_168 = (_e488 + vec3<f32>(0f, 0f, 1f));
let _e511 = hash31_f((&param_168));
param_169 = (_e488 + vec3<f32>(1f, 0f, 1f));
let _e513 = hash31_f((&param_169));
let _e514 = f_1[0u];
param_170 = (_e488 + vec3<f32>(0f, 1f, 1f));
let _e517 = hash31_f((&param_170));
param_171 = (_e488 + vec3<f32>(1f, 1f, 1f));
let _e519 = hash31_f((&param_171));
let _e520 = f_1[0u];
let _e522 = f_1[1u];
let _e525 = f_1[2u];
return mix(mix(mix(_e495, _e497, _e499), mix(_e502, _e504, _e505), _e508), mix(mix(_e511, _e513, _e514), mix(_e517, _e519, _e520), _e522), _e525);
}
fn wwBearing_f() -> f32 {
var param_172: f32;
let _e479 = given.uLoop;
param_172 = (6.2831855f * (_e479 - 0.42f));
let _e482 = wwWrap_f((&param_172));
return _e482;
}
fn wwNest_f(i: ptr<function, i32>) -> vec3<f32> {
var phi_7220_: vec3<f32>;
var phi_7221_: vec3<f32>;
var phi_7222_: vec3<f32>;
let _e478 = (*i);
if (_e478 == 0i) {
phi_7222_ = vec3<f32>(-0.4f, 0.31f, 0.1f);
} else {
let _e480 = (*i);
if (_e480 == 1i) {
phi_7221_ = vec3<f32>(0.25f, 0.35f, 0.3f);
} else {
let _e482 = (*i);
if (_e482 == 2i) {
phi_7220_ = vec3<f32>(-0.18f, 0.26f, 0.68f);
} else {
let _e484 = (*i);
phi_7220_ = select(vec3<f32>(-0.8f, 0.22f, 0.42f), vec3<f32>(0.66f, 0.24f, -0.12f), vec3((_e484 == 3i)));
}
let _e489 = phi_7220_;
phi_7221_ = _e489;
}
let _e491 = phi_7221_;
phi_7222_ = _e491;
}
let _e493 = phi_7222_;
return _e493;
}
fn wwOpen_f(a_4: ptr<function, f32>, y: ptr<function, f32>, w_2: ptr<function, f32>) -> f32 {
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
var phi_7216_: f32;
let _e493 = wwS;
let _e494 = (*y);
let _e497 = wwE;
let _e498 = (*a_4);
let _e504 = (*a_4);
let _e510 = (*a_4);
let _e512 = (*a_4);
wwV0_ = (((_e497 + (0.8f * sin(((_e498 * 2.3f) + 1f)))) + (0.5f * sin(((_e504 * 6.1f) + 4f)))) + (0.3f * sin(((_e510 * 15f) + (2f * sin((_e512 * 3f)))))));
let _e520 = wwV0_;
let _e522 = given.uPhrase;
let _e524 = (*a_4);
let _e525 = wwBearing_f();
param_173 = (_e524 - _e525);
let _e527 = wwWrap_f((&param_173));
wwV = (_e520 + smoothstep(0f, 0.25f, ((_e522 * 2.4f) - abs(_e527))));
let _e532 = (*y);
let _e533 = wwH;
let _e535 = (*a_4);
let _e540 = given.uOwn[7i];
let _e541 = max(_e540, 0f);
let _e545 = given.uOwn[2i];
let _e549 = ((_e541 * 0.5f) / (0.044f * exp2((-0.7f * _e545))));
let _e550 = (*a_4);
let _e552 = (((_e532 / _e533) - (_e535 * 0.15915494f)) - (_e549 * _e550));
let _e553 = (*y);
let _e554 = wwV0_;
let _e555 = wwH;
let _e558 = max((_e553 - (_e554 * _e555)), 0f);
wwJ = floor(_e552);
let _e560 = wwJ;
wwF = ((_e552 - _e560) - 0.5f);
let _e563 = (*a_4);
let _e565 = (*y);
let _e567 = (_e563 + ((0.5f * _e541) * _e565));
let _e568 = wwN;
let _e569 = (_e568 * 0.15915494f);
let _e572 = floor(((_e567 * _e569) + 0.5f));
param_174 = (_e572 + 3f);
let _e574 = hash11_f((&param_174));
wwIdx = _e572;
let _e577 = (_e572 + 16f);
let _e588 = given.uBands[min(i32(abs(((_e577 - (floor((_e577 / 32f)) * 32f)) - 16f))), 15i)];
param_175 = (_e572 + 140f);
let _e599 = hash11_f((&param_175));
let _e603 = given.uSpace;
let _e606 = ((0.35f + (0.6f * _e599)) * (1f + (0.3f * _e603)));
wwDs = (((_e567 - (_e572 / _e569)) - (((((_e574 - 0.5f) * 0.25f) + ((_e588 * 0.55f) * select(-1f, 1f, (_e574 > 0.5f)))) * min((_e558 * _e558), 0.6f)) / _e569)) * (1f + (_e493 * _e494)));
wwWs = ((((0.075f + (0.02f * _e574)) / _e569) * (1f - (0.7f * clamp((_e558 / _e606), 0f, 1f)))) + 0.002f);
let _e620 = wwDs;
let _e622 = wwWs;
let _e624 = (*w_2);
param_176 = _e624;
param_177 = (abs(_e620) - _e622);
let _e625 = wwIn_f((&param_176), (&param_177));
let _e626 = (*w_2);
param_178 = max(_e626, 0.004f);
param_179 = (_e558 - _e606);
let _e629 = wwIn_f((&param_178), (&param_179));
wwUp = (_e625 * _e629);
let _e631 = wwN;
let _e635 = (0.5f + (0.5f * cos((_e567 * _e631))));
let _e636 = wwV;
let _e637 = wwJ;
let _e640 = (*a_4);
let _e643 = (*a_4);
let _e647 = clamp((((((_e636 - _e637) - 0.5f) - (_e640 * 0.15915494f)) - (_e549 * _e643)) * 3f), 0f, 1f);
let _e648 = (*a_4);
let _e650 = wwJ;
let _e653 = wwJ;
param_180 = vec2<f32>(((_e648 * 2.3f) + (_e650 * 3.7f)), ((_e653 * 1.37f) + 0.5f));
let _e657 = noise_f((&param_180));
let _e658 = wwV;
let _e659 = wwJ;
param_181 = 0f;
param_182 = 7f;
param_183 = (_e658 - _e659);
let _e661 = wwOff_f((&param_181), (&param_182), (&param_183));
let _e662 = wwGap;
let _e673 = (*y);
wwTh = ((0.49f - min(((((_e662 * ((0.1f + ((1.6f * _e657) * _e657)) + (0.28f * _e661))) * (1f - ((0.55f * _e635) * _e635))) * (0.7f + (0.4f * smoothstep(0f, 1f, _e673)))) + (0.22f * _e541)), 0.4f)) * sqrt(_e647));
let _e686 = wwF;
wwF = (_e686 + ((_e657 - 0.5f) * 0.12f));
if (_e647 > 0f) {
let _e689 = wwF;
let _e691 = wwTh;
let _e693 = wwH;
let _e695 = (*w_2);
param_184 = _e695;
param_185 = ((abs(_e689) - _e691) * _e693);
let _e696 = wwIn_f((&param_184), (&param_185));
let _e697 = wwTh;
let _e701 = (*w_2);
let _e702 = wwH;
phi_7216_ = mix(_e696, max((0.02f + (2f * _e697)), 0.1f), smoothstep(0.5f, 1.6f, (_e701 / _e702)));
} else {
phi_7216_ = 0f;
}
let _e707 = phi_7216_;
wwWeave = _e707;
let _e708 = wwUp;
let _e710 = wwWeave;
return ((1f - _e708) * (1f - _e710));
}
fn wwSunAt_f(q_8: ptr<function, vec3<f32>>) -> f32 {
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: f32;
var s_4: vec3<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
let _e486 = (*q_8);
param_186 = _e486;
let _e487 = wwL;
param_187 = _e487;
param_188 = 1f;
let _e488 = wwS;
param_189 = _e488;
let _e489 = wwCone_f((&param_186), (&param_187), (&param_188), (&param_189));
if (_e489 > 20f) {
return 1f;
}
let _e491 = (*q_8);
let _e492 = wwL;
s_4 = (_e491 + (_e492 * _e489));
let _e496 = s_4[0u];
let _e498 = s_4[2u];
let _e501 = given.uTone;
param_190 = atan2(_e496, _e498);
let _e506 = s_4[1u];
param_191 = _e506;
param_192 = (0.004f + (_e489 * mix(0.018f, 0.006f, _e501)));
let _e507 = wwOpen_f((&param_190), (&param_191), (&param_192));
let _e509 = given.uCue;
return mix(_e507, 1f, (0.5f * _e509));
}
fn wwBasket_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_193: f32;
var param_194: f32;
var rd_3: vec3<f32>;
var param_195: vec2<f32>;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: f32;
var param_199: f32;
var q_9: vec3<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var pc_2: vec4<f32>;
var param_210: vec2<f32>;
var param_211: vec4<f32>;
var nn: vec3<f32>;
var c_10: vec3<f32>;
var param_212: i32;
var sl: vec2<f32>;
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var rf: vec3<f32>;
var param_220: vec3<f32>;
var param_221: vec3<f32>;
var param_222: f32;
var param_223: f32;
var s_5: vec3<f32>;
var param_224: vec3<f32>;
var param_225: bool;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var ph: vec4<f32>;
var param_230: vec2<f32>;
var param_231: vec4<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var U_1: vec3<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var nn_1: vec3<f32>;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var pc_3: vec4<f32>;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: vec4<f32>;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec3<f32>;
var param_250: f32;
var param_251: f32;
var param_252: vec2<f32>;
var nu: vec3<f32>;
var param_253: vec3<f32>;
var param_254: vec3<f32>;
var param_255: f32;
var param_256: f32;
var param_257: vec2<f32>;
var param_258: vec3<f32>;
var param_259: bool;
var c_11: vec3<f32>;
var param_260: i32;
var param_261: f32;
var n_4: vec3<f32>;
var param_262: vec3<f32>;
var param_263: vec3<f32>;
var param_264: vec3<f32>;
var param_265: vec2<f32>;
var param_266: vec3<f32>;
var c2_: vec3<f32>;
var param_267: i32;
var h_2: vec2<f32>;
var param_268: vec2<f32>;
var param_269: vec3<f32>;
var param_270: f32;
var b0_: vec3<f32>;
var param_271: vec3<f32>;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var b3_: vec3<f32>;
var param_274: vec3<f32>;
var e: vec2<f32>;
var w_3: vec2<f32>;
var param_275: f32;
var param_276: f32;
var param_277: vec3<f32>;
var phi_7223_: f32;
var phi_7225_: f32;
var phi_7229_: f32;
var phi_7227_: vec3<f32>;
var phi_7259_: f32;
var phi_7257_: f32;
var phi_7253_: i32;
var phi_7258_: f32;
var phi_7256_: f32;
var phi_7262_: vec3<f32>;
var phi_7285_: vec3<f32>;
var phi_7244_: vec3<f32>;
var phi_2854_: bool;
var phi_2868_: bool;
var phi_7249_: vec3<f32>;
var phi_7286_: vec3<f32>;
var phi_7284_: vec3<f32>;
var phi_7287_: vec3<f32>;
var phi_7279_: f32;
var phi_7277_: i32;
var phi_7297_: f32;
var phi_7298_: f32;
var phi_7299_: f32;
var phi_7300_: f32;
var phi_7302_: f32;
var phi_7301_: i32;
var phi_7338_: f32;
var phi_7337_: f32;
var local_22: f32;
var phi_7332_: vec3<f32>;
var phi_7324_: f32;
var local_23: f32;
var phi_7283_: vec3<f32>;
var phi_7280_: f32;
var phi_3282_: bool;
var phi_3289_: bool;
var phi_7293_: vec3<f32>;
var phi_7295_: vec2<f32>;
var phi_7291_: f32;
var phi_7290_: f32;
var phi_7289_: f32;
var phi_7288_: i32;
var phi_7335_: f32;
var phi_7334_: f32;
var phi_7333_: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var phi_7294_: vec3<f32>;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: vec3<f32>;
var local_36: vec2<f32>;
var local_37: f32;
var local_38: f32;
var local_39: f32;
let _e585 = given.uTime;
let _e588 = given.uOwn[3i];
let _e593 = given.uOwn[7i];
let _e595 = max(-(_e593), 0f);
wwS = ((0.3f + (0.45f * _e588)) - (0.6f * _e595));
let _e600 = given.uOwn[2i];
let _e602 = max(_e593, 0f);
let _e603 = (0.7f * _e602);
wwN = (43f * exp2(((0.6f * _e600) - _e603)));
let _e609 = (0.044f * exp2((-0.7f * _e600)));
wwH = (_e609 * (1f + _e603));
let _e614 = given.uOwn[4i];
let _e618 = ((1.02f + (0.5f * _e614)) + (0.75f * _e595));
let _e619 = wwH;
let _e622 = given.uLoop;
wwE = (((_e618 / _e619) + (3f * (0.5f - (0.5f * cos((6.2831855f * _e622)))))) - 1.5f);
let _e631 = given.uPad;
wwGap = (0.13f + (0.1f * _e631));
let _e635 = given.uDrone;
let _e640 = given.uOwn[0i];
let _e643 = ((0.35f + (0.13f * _e635)) - (0.14f * max(_e640, 0f)));
let _e647 = (-1.25f + (0.05f * sin((_e585 * 0.017f))));
let _e649 = cos(_e643);
wwL = vec3<f32>((sin(_e647) * _e649), sin(_e643), (cos(_e647) * _e649));
let _e657 = given.uOwn[5i];
let _e659 = (0.5f + (0.3f * _e657));
let _e660 = wwS;
wwEye = vec3<f32>(0.1f, _e659, (-0.86f * (1f + (_e660 * _e659))));
wwLens = 0.72f;
let _e666 = given.uTravel;
param_193 = (((0.16f * sin((_e666 * 0.013f))) + (0.03f * sin((_e585 * 0.021f)))) - 0.1f);
param_194 = ((-0.05f - (0.32f * _e657)) + (0.42f * _e595));
wwLook_f((&param_193), (&param_194));
let _e679 = (*p_9);
param_195 = _e679;
let _e680 = wwRay_f((&param_195));
rd_3 = _e680;
let _e681 = wwEye;
param_196 = _e681;
param_197 = _e680;
param_198 = 1f;
let _e682 = wwS;
param_199 = _e682;
let _e683 = wwCone_f((&param_196), (&param_197), (&param_198), (&param_199));
let _e685 = rd_3[1u];
if (_e685 < -0.0001f) {
let _e688 = wwEye[1u];
let _e691 = given.uOwn[6i];
let _e697 = rd_3[1u];
phi_7223_ = (-((_e688 - (0.09f * max(-(_e691), 0f)))) / _e697);
} else {
phi_7223_ = 1000f;
}
let _e700 = phi_7223_;
let _e701 = wwSunC;
let _e703 = given.uLevel;
let _e706 = (_e701 * (0.85f + (0.35f * _e703)));
let _e707 = (_e700 < _e683);
let _e710 = (!(_e707) && (_e683 < 20f));
let _e711 = wwEye;
let _e712 = min(_e683, _e700);
let _e715 = (_e711 + (_e680 * min(_e712, 20f)));
q_9 = _e715;
let _e716 = _e715.xz;
let _e717 = length(_e716);
if (_e717 > 0.001f) {
let _e720 = q_9[0u];
let _e722 = q_9[2u];
phi_7225_ = atan2(_e720, _e722);
} else {
phi_7225_ = 0f;
}
let _e725 = phi_7225_;
let _e726 = wwPx;
let _e727 = (_e683 * _e726);
param_200 = _e725;
let _e730 = q_9[1u];
param_201 = _e730;
param_202 = (_e727 * 1.3f);
let _e731 = wwOpen_f((&param_200), (&param_201), (&param_202));
let _e732 = !(_e710);
phi_7229_ = _e731;
if _e732 {
phi_7229_ = 1f;
}
let _e734 = phi_7229_;
let _e735 = wwUp;
let _e736 = wwWeave;
let _e737 = wwF;
let _e738 = wwTh;
let _e739 = wwJ;
let _e740 = wwDs;
let _e741 = wwWs;
let _e742 = wwIdx;
let _e743 = wwV0_;
let _e744 = wwV;
let _e745 = cos(_e725);
let _e746 = sin(_e725);
let _e747 = -(_e746);
let _e748 = vec3<f32>(_e745, 0f, _e747);
let _e749 = wwS;
let _e752 = normalize(vec3<f32>(_e747, _e749, -(_e745)));
if _e707 {
phi_7227_ = _e715;
} else {
phi_7227_ = (_e715 + (_e752 * 0.01f));
}
let _e756 = phi_7227_;
param_203 = _e756;
let _e757 = wwSunAt_f((&param_203));
if _e707 {
let _e758 = wwH;
let _e759 = (_e758 * 1.05f);
let _e761 = (_e725 * 0.15915494f);
let _e762 = ((_e717 / _e759) - _e761);
let _e763 = wwPx;
let _e765 = rd_3[1u];
let _e768 = ((_e700 * _e763) / max(-(_e765), 0.1f));
let _e769 = floor(_e762);
let _e771 = ((_e762 - _e769) - 0.5f);
let _e773 = ((_e769 + 0.5f) + _e761);
let _e776 = (((_e758 * 3.2986722f) * _e773) * _e773);
let _e782 = ((select(11.5f, 22.5f, ((_e773 * _e759) > 0.5f)) * _e725) + (3.1415927f * _e769));
param_204 = 0.4f;
param_205 = 1.3f;
param_206 = (_e768 / _e759);
let _e785 = wwOff_f((&param_204), (&param_205), (&param_206));
param_207 = vec2<f32>((_e776 * 7f), 1.5f);
let _e788 = noise_f((&param_207));
let _e789 = wwCane;
let _e790 = wwBark;
param_208 = vec2<f32>((_e773 * 1.3f), 4.5f);
let _e793 = noise_f((&param_208));
param_209 = vec2<f32>((_e776 * 26f), (_e771 * 9f));
let _e803 = noise_f((&param_209));
param_210 = vec2<f32>((0.5f + (_e725 * 0.22727272f)), (0.5f - (0.45f * _e717)));
let _e814 = piece_f((&param_210));
pc_2 = _e814;
param_211 = _e814;
let _e815 = wwDye_f((&param_211));
let _e818 = pc_2[3u];
let _e835 = normalize((vec3<f32>(0f, 1f, 0f) + ((((vec3<f32>(_e746, 0f, _e745) * _e771) * 1.5f) + ((_e748 * sin(_e782)) * 0.35f)) * _e785)));
nn = _e835;
let _e844 = mix(0.75f, ((1f - (0.6f * smoothstep(0.3f, 0.5f, abs(_e771)))) * (0.62f + (0.38f * smoothstep(-1f, 0.4f, cos(_e782))))), _e785);
let _e847 = given.uOwn[6i];
let _e848 = max(_e847, 0f);
phi_7258_ = _e757;
phi_7256_ = _e844;
if (_e848 > 0f) {
phi_7259_ = _e757;
phi_7257_ = _e844;
phi_7253_ = 0i;
loop {
let _e851 = phi_7259_;
let _e853 = phi_7257_;
let _e855 = phi_7253_;
local_32 = _e851;
local_33 = _e853;
if (_e855 < 5i) {
param_212 = _e855;
let _e857 = wwNest_f((&param_212));
c_10 = _e857;
let _e859 = c_10[1u];
let _e861 = wwL;
let _e863 = wwL;
local_30 = (_e851 * mix(1f, smoothstep((_e859 * 0.8f), (_e859 * 1.06f), length(((_e715 + (_e863 * max(dot((_e857 - _e715), _e861), 0f))) - _e857))), _e848));
local_31 = (_e853 * mix(1f, smoothstep((_e859 * 0.1f), (_e859 * 1.25f), length((_e716 - _e857.xz))), (0.8f * _e848)));
continue;
} else {
break;
}
continuing {
let _e1835 = local_30;
phi_7259_ = _e1835;
let _e1838 = local_31;
phi_7257_ = _e1838;
phi_7253_ = (_e855 + 1i);
}
}
let _e1842 = local_32;
phi_7258_ = _e1842;
let _e1845 = local_33;
phi_7256_ = _e1845;
}
let _e885 = phi_7258_;
let _e887 = phi_7256_;
let _e890 = wwL;
let _e895 = wwSky;
let _e897 = nn[2u];
let _e907 = ((mix((mix(_e789, _e790, vec3((smoothstep(0.45f, 0.75f, _e793) * 0.6f))) * ((0.72f + (0.35f * _e788)) + ((0.2f * (_e803 - 0.5f)) * _e785))), (_e815 * 0.7f), vec3(((0.35f * clamp(_e818, 0f, 1f)) * step(abs(_e725), 2.2f)))) * _e887) * ((((_e706 * _e885) * clamp(dot(_e835, _e890), 0f, 1f)) * 1.7f) + ((_e895 * (0.55f + (0.3f * _e897))) * (0.26f + (0.49f * smoothstep(0f, 0.5f, (1f - _e717)))))));
let _e909 = max(-(_e847), 0f);
phi_7285_ = _e907;
if (_e909 > 0f) {
let _e911 = (_e716 * vec2<f32>(9f, 13f));
let _e914 = (_e911 + vec2<f32>((_e585 * 0.25f), 0f));
param_213 = (_e914 + vec2<f32>(0.5f, 0f));
let _e916 = noise_f((&param_213));
param_214 = _e914;
let _e917 = noise_f((&param_214));
let _e922 = ((_e911 * 1.3f) - vec2((_e585 * 0.2f)));
param_215 = (_e922 + vec2<f32>(0f, 0.5f));
let _e924 = noise_f((&param_215));
param_216 = _e922;
let _e925 = noise_f((&param_216));
let _e929 = given.uLow;
param_217 = 0.6f;
param_218 = 3f;
param_219 = (_e768 * 90f);
let _e934 = wwOff_f((&param_217), (&param_218), (&param_219));
sl = ((vec2<f32>((_e916 - _e917), (_e924 - _e925)) * (0.05f + (0.07f * _e929))) * _e934);
let _e937 = sl[0u];
let _e939 = sl[1u];
let _e941 = normalize(vec3<f32>(_e937, 1f, _e939));
rf = reflect(_e680, _e941);
let _e944 = rf[1u];
rf[1u] = (abs(_e944) + 0.001f);
param_220 = _e715;
let _e947 = rf;
param_221 = _e947;
param_222 = 1f;
let _e948 = wwS;
param_223 = _e948;
let _e949 = wwCone_f((&param_220), (&param_221), (&param_222), (&param_223));
let _e957 = rf;
s_5 = (_e715 + (_e957 * min(_e949, 20f)));
param_224 = _e957;
param_225 = true;
let _e961 = wwOutside_f((&param_224), (&param_225));
phi_7262_ = _e961;
if (_e949 < 20f) {
let _e964 = s_5[0u];
let _e966 = s_5[2u];
let _e967 = atan2(_e964, _e966);
let _e969 = wwPx;
param_226 = _e967;
let _e973 = s_5[1u];
param_227 = _e973;
param_228 = (((_e700 + _e949) * _e969) * 2f);
let _e974 = wwOpen_f((&param_226), (&param_227), (&param_228));
let _e975 = s_5[1u];
let _e978 = clamp((_e975 / max(_e618, 0.2f)), 0f, 1f);
let _e979 = wwCane;
let _e980 = wwBark;
let _e981 = wwJ;
param_229 = (_e981 + 11f);
let _e983 = hash11_f((&param_229));
let _e994 = wwL;
let _e1000 = wwSky;
param_230 = vec2<f32>((0.5f + (_e967 * 0.2777778f)), (1f - (0.95f * _e978)));
let _e1012 = piece_f((&param_230));
ph = _e1012;
param_231 = _e1012;
let _e1013 = wwDye_f((&param_231));
let _e1014 = wwSky;
let _e1019 = ph[3u];
phi_7262_ = mix(mix((mix(_e979, _e980, vec3((0.25f + (0.5f * step(0.6f, _e983))))) * ((_e706 * (0.12f + (0.5f * clamp(dot(vec3<f32>(-(sin(_e967)), 0.1f, -(cos(_e967))), _e994), 0f, 1f)))) + (_e1000 * (0.1f + ((0.4f * _e978) * _e978))))), (_e1013 * (_e1014 + (_e706 * 0.2f))), vec3((0.7f * clamp(_e1019, 0f, 1f)))), _e961, vec3(_e974));
}
let _e1027 = phi_7262_;
let _e1028 = rf;
let _e1030 = length((_e1028 - vec3<f32>(0.083929956f, 0.53715175f, 0.83929956f)));
let _e1031 = wwNight;
param_232 = 0.075f;
param_233 = 0.085f;
param_234 = _e1030;
let _e1032 = wwOff_f((&param_232), (&param_233), (&param_234));
let _e1042 = given.uKeys;
let _e1045 = rf;
let _e1046 = wwL;
phi_7285_ = mix(_e907, mix((_e907 * 0.3f), ((_e1027 + (((vec3<f32>(2.25f, 2.3f, 2.125f) * _e1032) + (vec3<f32>(0.3f, 0.36f, 0.45f) * exp((_e1030 * -5f)))) * _e1031)) + ((_e706 * (0.2f + _e1042)) * pow(clamp(dot(_e1045, _e1046), 0f, 1f), 60f))), vec3((0.12f + (0.88f * pow((1f - clamp(-(dot(_e680, _e941)), 0f, 1f)), 2.2f))))), vec3(_e909));
}
let _e1058 = phi_7285_;
phi_7284_ = _e1058;
} else {
phi_7244_ = vec3<f32>(0f, 0f, 0f);
if (_e734 < 0.998f) {
U_1 = cross(_e748, _e752);
let _e1062 = U_1[1u];
if (_e1062 < 0f) {
let _e1064 = U_1;
U_1 = -(_e1064);
}
let _e1067 = q_9[1u];
let _e1069 = (_e725 + ((0.5f * _e602) * _e1067));
let _e1070 = wwN;
let _e1074 = (((0.5f * _e1070) * _e1069) + (3.1415927f * _e739));
let _e1075 = cos(_e1074);
let _e1076 = wwN;
let _e1080 = (0.5f + (0.5f * cos((_e1069 * _e1076))));
let _e1081 = wwH;
param_235 = 0.35f;
param_236 = 1.2f;
param_237 = (_e727 / _e1081);
let _e1083 = wwOff_f((&param_235), (&param_236), (&param_237));
let _e1084 = q_9[1u];
let _e1087 = clamp((_e1084 / max(_e618, 0.2f)), 0f, 1f);
let _e1090 = (0.08f + ((0.36f * _e1087) * _e1087));
let _e1091 = wwCane;
let _e1094 = given.uCue;
let _e1099 = (((_e706 * _e1091) * (0.09f + (0.05f * _e1094))) * (1.2f - _e1087));
let _e1102 = clamp((_e737 / max(_e738, 0.05f)), -1f, 1f);
let _e1103 = U_1;
let _e1112 = normalize((_e752 + ((((_e1103 * _e1102) * 0.85f) + ((_e748 * sin(_e1074)) * 0.75f)) * _e1083)));
nn_1 = _e1112;
let _e1113 = wwCane;
let _e1114 = wwBark;
param_238 = (_e739 + 11f);
let _e1116 = hash11_f((&param_238));
param_239 = (_e739 * 1.7f);
let _e1122 = hash11_f((&param_239));
let _e1126 = q_9[1u];
let _e1127 = wwH;
param_240 = vec2<f32>((_e725 * 34f), ((_e1126 / _e1127) * 5f));
let _e1131 = noise_f((&param_240));
param_241 = vec2<f32>((0.5f + (_e725 * 0.2777778f)), (1f - (0.95f * _e1087)));
let _e1142 = piece_f((&param_241));
pc_3 = _e1142;
let _e1144 = pc_3[3u];
param_242 = (_e739 + 5f);
let _e1148 = hash11_f((&param_242));
param_243 = _e1142;
let _e1152 = wwDye_f((&param_243));
let _e1157 = wwBearing_f();
param_244 = (_e725 - _e1157);
let _e1159 = wwWrap_f((&param_244));
param_245 = (_e1159 * 2.6f);
let _e1161 = wwBell_f((&param_245));
let _e1164 = (_e725 * 0.15915494f);
let _e1168 = (((_e602 * 0.5f) / _e609) * _e725);
param_246 = 0.6f;
param_247 = 2.6f;
param_248 = ((((_e744 - _e739) - 0.5f) - _e1164) - _e1168);
let _e1170 = wwOff_f((&param_246), (&param_247), (&param_248));
let _e1177 = given.uPhrase;
let _e1178 = (step((_e743 - 0.5f), ((_e739 + _e1164) + _e1168)) * _e1177);
let _e1181 = given.uKind[3i];
param_249 = _e1181;
let _e1182 = wwInk_f((&param_249));
let _e1185 = mix(mix((mix(_e1113, _e1114, vec3((smoothstep(0.62f, 0.8f, _e1116) * 0.75f))) * ((0.7f + (0.3f * _e1122)) + ((0.4f * (_e1131 - 0.5f)) * _e1083))), (_e1152 * 0.8f), vec3(((clamp((_e1144 * 1.5f), 0f, 1f) * (0.45f + (0.55f * _e1148))) * 0.92f))), (_e1182 * 1.1f), vec3(_e1178));
let _e1195 = mix(0.75f, ((1f - (0.7f * smoothstep(0.55f, 1f, abs(_e1102)))) * mix(1f, (0.2f + (0.8f * smoothstep(-0.9f, 0.6f, _e1075))), _e1080)), _e1083);
let _e1197 = wwL;
let _e1202 = wwSky;
let _e1205 = nn_1[1u];
let _e1211 = wwL;
let _e1224 = given.uEnergy;
let _e1233 = wwNight;
let _e1240 = given.uKind[4i];
let _e1244 = given.uHits;
param_250 = ((_e725 - 0.62f) + (2.2f * (1f - _e1244)));
let _e1250 = wwWrap_f((&param_250));
param_251 = (_e1250 * 2.2f);
let _e1252 = wwBell_f((&param_251));
let _e1255 = q_9[1u];
let _e1256 = wwH;
let _e1262 = given.uKeys;
let _e1264 = wwN;
param_252 = vec2<f32>(floor((((_e1069 * _e1264) * 0.15915494f) + 0.5f)), _e739);
let _e1270 = hash21_f((&param_252));
param_253 = _e752;
param_254 = _e748;
param_255 = clamp((_e740 / _e741), -1f, 1f);
let _e1283 = wwRound_f((&param_253), (&param_254), (&param_255));
nu = _e1283;
let _e1284 = q_9[1u];
let _e1285 = wwH;
let _e1288 = smoothstep(-0.5f, 1.5f, ((_e1284 / _e1285) - _e743));
let _e1289 = wwBark;
let _e1290 = wwCane;
param_256 = _e742;
let _e1291 = hash11_f((&param_256));
let _e1297 = q_9[1u];
param_257 = vec2<f32>((_e742 * 3f), (_e1297 * 9f));
let _e1300 = noise_f((&param_257));
let _e1306 = wwL;
let _e1311 = wwSky;
let _e1316 = nu[1u];
phi_7244_ = mix((((((_e1185 * _e1195) * ((((((_e706 * _e757) * clamp(dot(_e1112, _e1197), 0f, 1f)) * 1.5f) + ((_e1202 * _e1090) * (0.75f + (0.45f * _e1205)))) + _e1099) + (((_e706 * clamp(-(dot(_e752, _e1211)), 0f, 1f)) * 0.2f) * (1f + _e1094)))) + ((((_e1185 + vec3<f32>(0.15f, 0.15f, 0.15f)) * (((_e1161 * _e1170) * (0.35f + _e1224)) + (_e1178 * 0.4f))) * (0.5f + (0.5f * _e1195))) * mix(1f, 0.4f, _e1233))) + (((((_e1185 * 2.5f) + (_e1240 * 0.2f)) * _e1244) * _e1252) * smoothstep((_e744 - 14f), _e744, (_e1255 / _e1256)))) + (((((((vec3<f32>(1f, 0.85f, 0.6f) * _e1262) * step(0.93f, _e1270)) * _e1080) * _e1080) * _e1080) * (1f - (_e1102 * _e1102))) * 1.5f)), ((mix(_e1289, _e1290, vec3((0.35f + (0.3f * _e1291)))) * (0.8f + (0.3f * _e1300))) * (((((_e706 * mix(_e757, 1f, _e1288)) * clamp(dot(_e1283, _e1306), 0f, 1f)) * 1.5f) + ((_e1311 * (_e1090 + (0.4f * _e1288))) * (0.5f + (0.3f * _e1316)))) + _e1099)), vec3(clamp(((_e735 * (1f - (smoothstep(-0.2f, 0.25f, _e1075) * _e736))) / max((1f - _e734), 0.01f)), 0f, 1f)));
}
let _e1334 = phi_7244_;
phi_7286_ = _e1334;
if (_e734 > 0.002f) {
phi_2854_ = _e732;
if !(_e732) {
let _e1337 = q_9[1u];
let _e1339 = wwH;
phi_2854_ = (_e1337 > ((_e743 + 1f) * _e1339));
}
let _e1343 = phi_2854_;
param_258 = _e680;
param_259 = _e1343;
let _e1344 = wwOutside_f((&param_258), (&param_259));
phi_2868_ = _e710;
if _e710 {
let _e1345 = q_9[1u];
let _e1346 = wwH;
phi_2868_ = (_e1345 < (_e743 * _e1346));
}
let _e1350 = phi_2868_;
phi_7249_ = _e1344;
if _e1350 {
let _e1351 = wwL;
let _e1358 = given.uCue;
phi_7249_ = (_e1344 * (mix(vec3<f32>(1.2f, 1.2f, 1.2f), vec3<f32>(1.9f, 1.6f, 1.1f), vec3(pow(clamp(dot(_e680, _e1351), 0f, 1f), 2f))) * (1f + (1.2f * _e1358))));
}
let _e1364 = phi_7249_;
phi_7286_ = mix(_e1334, _e1364, vec3(_e734));
}
let _e1368 = phi_7286_;
phi_7284_ = _e1368;
}
let _e1370 = phi_7284_;
let _e1373 = given.uOwn[6i];
let _e1374 = max(_e1373, 0f);
phi_7283_ = _e1370;
phi_7280_ = _e683;
if (_e1374 > 0f) {
phi_7287_ = _e1370;
phi_7279_ = _e712;
phi_7277_ = 0i;
loop {
let _e1377 = phi_7287_;
let _e1379 = phi_7279_;
let _e1381 = phi_7277_;
local_23 = _e1379;
local_35 = _e1377;
if (_e1381 < 5i) {
param_260 = _e1381;
let _e1383 = wwNest_f((&param_260));
c_11 = _e1383;
let _e1385 = c_11[1u];
let _e1386 = (_e1385 * _e1374);
param_261 = (f32(_e1381) + 3f);
let _e1389 = hash11_f((&param_261));
let _e1390 = (_e1389 * 6.2831855f);
c_11[1u] = _e1386;
let _e1396 = wwEye;
let _e1397 = c_11;
let _e1399 = dot((_e1396 - _e1397), _e680);
let _e1400 = wwEye;
let _e1402 = wwEye;
let _e1408 = ((_e1399 * _e1399) - (dot((_e1400 - _e1397), (_e1402 - _e1397)) - (_e1386 * _e1386)));
if (_e1408 < 0f) {
phi_7332_ = _e1377;
phi_7324_ = _e1379;
continue;
}
let _e1411 = sqrt(_e1408);
let _e1412 = (-(_e1399) - _e1411);
if ((_e1412 < 0f) || (_e1412 > _e1379)) {
phi_7332_ = _e1377;
phi_7324_ = _e1379;
continue;
}
let _e1416 = wwEye;
let _e1418 = (_e1416 + (_e680 * _e1412));
let _e1419 = c_11;
let _e1422 = ((_e1418 - _e1419) / vec3(_e1386));
n_4 = _e1422;
param_262 = ((_e1422 * 9f) + vec3((_e1389 * 70f)));
let _e1428 = noise_ff((&param_262));
param_263 = (_e1422 * 31f);
let _e1430 = noise_ff((&param_263));
let _e1435 = given.uKind[_e1381];
param_264 = _e1435;
let _e1436 = wwInk_f((&param_264));
param_265 = (_e1422.xz * 5f);
let _e1440 = noise_f((&param_265));
let _e1444 = wwBark;
let _e1451 = mix((mix(_e1436, vec3<f32>(0.8f, 0.78f, 0.7f), vec3<f32>(0.25f, 0.25f, 0.25f)) * (0.85f + (0.15f * _e1440))), (_e1444 * 0.6f), vec3((smoothstep(0.95f, 1.02f, ((_e1428 + (0.45f * _e1430)) + (0.16f * dot(_e1422, vec3<f32>((cos(_e1390) * 0.95f), 0.3f, (sin(_e1390) * 0.95f)))))) * 0.8f)));
if (_e1381 == 0i) {
phi_7300_ = _e635;
} else {
if (_e1381 == 1i) {
phi_7299_ = _e631;
} else {
if (_e1381 == 2i) {
let _e1456 = given.uTexture;
phi_7298_ = _e1456;
} else {
if (_e1381 == 3i) {
let _e1459 = given.uPhrase;
phi_7297_ = _e1459;
} else {
let _e1461 = given.uHits;
phi_7297_ = _e1461;
}
let _e1463 = phi_7297_;
phi_7298_ = _e1463;
}
let _e1465 = phi_7298_;
phi_7299_ = _e1465;
}
let _e1467 = phi_7299_;
phi_7300_ = _e1467;
}
let _e1469 = phi_7300_;
param_266 = (_e1418 + (_e1422 * 0.01f));
let _e1472 = wwSunAt_f((&param_266));
phi_7302_ = _e1472;
phi_7301_ = 0i;
loop {
let _e1474 = phi_7302_;
let _e1476 = phi_7301_;
local_22 = _e1474;
if (_e1476 < 5i) {
phi_7337_ = _e1474;
if (_e1476 != _e1381) {
param_267 = _e1476;
let _e1479 = wwNest_f((&param_267));
c2_ = _e1479;
let _e1481 = wwL;
let _e1482 = dot((_e1479 - _e1418), _e1481);
phi_7338_ = _e1474;
if (_e1482 > 0f) {
let _e1485 = c2_[1u];
let _e1487 = c2_[1u];
let _e1489 = wwL;
phi_7338_ = (_e1474 * smoothstep((_e1485 * 0.8f), (_e1487 * 1.06f), length(((_e1418 + (_e1489 * _e1482)) - _e1479))));
}
let _e1497 = phi_7338_;
phi_7337_ = _e1497;
}
let _e1499 = phi_7337_;
local_34 = _e1499;
continue;
} else {
break;
}
continuing {
let _e1863 = local_34;
phi_7302_ = _e1863;
phi_7301_ = (_e1476 + 1i);
}
}
let _e1502 = local_22;
let _e1503 = (_e706 * _e1502);
let _e1504 = wwL;
let _e1509 = wwSky;
let _e1511 = n_4[1u];
let _e1519 = wwCane;
let _e1522 = n_4[1u];
let _e1529 = n_4[1u];
let _e1537 = given.uEnergy;
let _e1541 = n_4[1u];
let _e1549 = wwL;
phi_7332_ = mix(_e1377, (((_e1451 * ((((_e1503 * clamp(dot(_e1422, _e1504), 0f, 1f)) * 1.25f) + (_e1509 * (0.2f + (0.5f * clamp((0.5f + (0.5f * _e1511)), 0f, 1f))))) + (((_e706 * _e1519) * 0.14f) * clamp((0.6f - (0.6f * _e1522)), 0f, 1f)))) * (0.45f + (0.55f * smoothstep(-1f, -0.2f, _e1529)))) + (((((_e1451 + vec3<f32>(0.05f, 0.05f, 0.05f)) * _e1469) * (0.14f + (0.25f * _e1537))) * (0.4f + (0.6f * clamp((_e1541 + 0.3f), 0f, 1f)))) + ((_e1503 * 0.12f) * pow(clamp(dot(reflect(_e680, _e1422), _e1549), 0f, 1f), 18f)))), vec3(clamp((_e1411 / (_e1386 * 0.06f)), 0f, 1f)));
phi_7324_ = _e1412;
continue;
} else {
break;
}
continuing {
let _e1562 = phi_7332_;
let _e1564 = phi_7324_;
phi_7287_ = _e1562;
phi_7279_ = _e1564;
phi_7277_ = (_e1381 + 1i);
}
}
let _e1567 = local_23;
let _e1873 = local_35;
phi_7283_ = _e1873;
phi_7280_ = min(_e683, _e1567);
}
let _e1570 = phi_7283_;
let _e1572 = phi_7280_;
let _e1573 = (*p_9);
let _e1576 = ((_e1573 * 18f) + (vec2<f32>(0.05f, 0.03f) * _e585));
param_268 = floor(_e1576);
let _e1578 = hash22_f((&param_268));
h_2 = _e1578;
let _e1584 = (length(((fract(_e1576) - vec2<f32>(0.2f, 0.2f)) - (_e1578 * 0.6f))) * 0.055555556f);
let _e1586 = given.uTexture;
let _e1590 = h_2[0u];
let _e1592 = (0.0009f + ((0.001f + (0.002f * _e1586)) * _e1590));
let _e1594 = h_2[1u];
let _e1596 = (0.5f + (1.1f * _e1594));
let _e1597 = wwEye;
let _e1601 = (_e1584 < (_e1592 * 2.5f));
phi_3282_ = _e1601;
if _e1601 {
phi_3282_ = (_e1596 < min(_e1572, _e700));
}
let _e1605 = phi_3282_;
phi_3289_ = _e1605;
if _e1605 {
let _e1606 = q_9[1u];
phi_3289_ = (_e1606 < _e618);
}
let _e1609 = phi_3289_;
phi_7293_ = _e1570;
if _e1609 {
param_269 = (_e1597 + (_e680 * _e1596));
let _e1610 = wwSunAt_f((&param_269));
let _e1612 = wwNight;
param_270 = (_e1584 / _e1592);
let _e1616 = wwBell_f((&param_270));
let _e1619 = h_2[0u];
phi_7293_ = (_e1570 + (((((_e706 * _e1610) + (vec3<f32>(1f, 0.7f, 0.2f) * _e1612)) * _e1616) * (0.5f + (0.5f * sin(((_e585 * 0.4f) + (_e1619 * 40f)))))) * (0.1f + (1.2f * _e1586))));
}
let _e1631 = phi_7293_;
let _e1633 = given.uHits;
let _e1636 = ((4f * _e1633) * (1f - _e1633));
let _e1643 = ((0.03f * sin((_e585 * 0.23f))) + (0.02f * sin((_e585 * 0.37f))));
let _e1644 = wwS;
let _e1650 = ((vec3<f32>(0.65938467f, -0f, 0.7518057f) * (1f + (_e1644 * _e618))) + vec3<f32>(0f, (_e618 - 0.02f), 0f));
param_271 = _e1650;
let _e1651 = wwProj_f((&param_271));
b0_ = _e1651;
param_272 = (_e1650 + vec3<f32>(0.069386564f, 0.38f, -0.19386983f));
let _e1655 = wwProj_f((&param_272));
param_273 = (((_e1650 + (vec3<f32>(-0.65938467f, 0f, -0.7518057f) * (0.55f + _e1643))) + (vec3<f32>(0.7518057f, 0f, -0.65938467f) * (0.1f + _e1643))) + vec3<f32>(0f, (0.5f + (0.3f * _e1636)), 0f));
let _e1666 = wwProj_f((&param_273));
let _e1671 = (0.35f * _e1636);
param_274 = (((_e1650 + (vec3<f32>(-0.65938467f, 0f, -0.7518057f) * (0.62f + (2f * _e1643)))) - (vec3<f32>(0.7518057f, 0f, -0.65938467f) * (0.12f + _e1671))) + vec3<f32>(0f, (-0.42f + _e1671), 0f));
let _e1678 = wwProj_f((&param_274));
b3_ = _e1678;
let _e1679 = (*p_9);
let _e1680 = _e1651.xy;
let _e1681 = _e1666.xy;
let _e1686 = _e1655.xy;
let _e1687 = _e1678.xy;
phi_7294_ = _e1631;
if (length((_e1679 - ((_e1680 + _e1681) * 0.5f))) < (length((_e1686 - _e1687)) + 0.05f)) {
phi_7295_ = _e1680;
phi_7291_ = 1f;
phi_7290_ = 0f;
phi_7289_ = 0f;
phi_7288_ = 1i;
loop {
let _e1693 = phi_7295_;
let _e1695 = phi_7291_;
let _e1697 = phi_7290_;
let _e1699 = phi_7289_;
let _e1701 = phi_7288_;
local_24 = _e1699;
local_25 = _e1699;
local_26 = _e1697;
local_27 = _e1695;
local_28 = _e1699;
local_29 = _e1695;
if (_e1701 <= 16i) {
let _e1703 = f32(_e1701);
let _e1704 = (_e1703 * 0.0625f);
let _e1705 = (1f - _e1704);
let _e1709 = (3f * _e1705);
let _e1721 = ((((_e1680 * ((_e1705 * _e1705) * _e1705)) + (_e1686 * ((_e1709 * _e1705) * _e1704))) + (_e1681 * ((_e1709 * _e1704) * _e1704))) + (_e1687 * ((_e1704 * _e1704) * _e1704)));
let _e1722 = (_e1721 - _e1693);
e = _e1722;
let _e1723 = (*p_9);
let _e1724 = (_e1723 - _e1693);
w_3 = _e1724;
let _e1729 = clamp((dot(_e1724, _e1722) / max(dot(_e1722, _e1722), 0.0000001f)), 0f, 1f);
let _e1732 = length((_e1724 - (_e1722 * _e1729)));
local_36 = _e1721;
phi_7335_ = _e1695;
phi_7334_ = _e1697;
phi_7333_ = _e1699;
if (_e1732 < _e1695) {
let _e1738 = e[0u];
let _e1740 = w_3[1u];
let _e1743 = e[1u];
let _e1745 = w_3[0u];
phi_7335_ = _e1732;
phi_7334_ = sign(((_e1738 * _e1740) - (_e1743 * _e1745)));
phi_7333_ = (((_e1703 - 1f) + _e1729) * 0.0625f);
}
let _e1750 = phi_7335_;
let _e1752 = phi_7334_;
let _e1754 = phi_7333_;
local_37 = _e1750;
local_38 = _e1752;
local_39 = _e1754;
continue;
} else {
break;
}
continuing {
let _e1880 = local_36;
phi_7295_ = _e1880;
let _e1883 = local_37;
phi_7291_ = _e1883;
let _e1886 = local_38;
phi_7290_ = _e1886;
let _e1889 = local_39;
phi_7289_ = _e1889;
phi_7288_ = (_e1701 + 1i);
}
}
let _e1756 = wwLens;
let _e1759 = b0_[2u];
let _e1761 = b3_[2u];
let _e1763 = local_24;
let _e1767 = local_25;
let _e1770 = (((0.0135f * _e1756) / mix(_e1759, _e1761, _e1763)) * (1f - (0.45f * _e1767)));
let _e1772 = local_26;
let _e1774 = local_27;
let _e1777 = clamp(((_e1772 * _e1774) / _e1770), -1f, 1f);
let _e1778 = wwCane;
let _e1786 = wwSky;
let _e1796 = given.uKind[4i];
let _e1802 = local_28;
let _e1804 = wwCane;
let _e1806 = given.uPhrase;
let _e1815 = local_29;
let _e1817 = wwPx;
param_275 = _e1817;
param_276 = (_e1815 - _e1770);
let _e1818 = wwIn_f((&param_275), (&param_276));
phi_7294_ = mix(_e1631, (((_e1778 * (((_e706 * (0.25f + (0.75f * clamp((0.5f + (0.7f * _e1777)), 0f, 1f)))) * 0.75f) + (_e1786 * 0.5f))) * (1f - ((0.5f * _e1777) * _e1777))) + ((((((vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1796 * 0.5f)) * _e1633) * 2f) * _e1802) + ((_e1804 * _e1806) * 0.3f)) * (1f - (_e1777 * _e1777)))), vec3(_e1818));
}
let _e1822 = phi_7294_;
let _e1824 = given.uTone;
param_277 = (_e1822 * (0.95f + (0.25f * _e1824)));
let _e1828 = screenOf_f((&param_277));
return _e1828;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_278: vec3<f32>;
var param_279: vec3<f32>;
var param_280: vec3<f32>;
var param_281: vec3<f32>;
var param_282: vec3<f32>;
var param_283: vec3<f32>;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var phi_7482_: vec3<f32>;
var phi_7481_: vec3<f32>;
let _e488 = given.uRes[1u];
wwPx = (1f / _e488);
let _e492 = given.uOwn[0i];
wwNight = max(-(_e492), 0f);
wwEve = max(_e492, 0f);
param_278 = vec3<f32>(2.6f, 2.2f, 1.55f);
param_279 = vec3<f32>(2.9f, 1.15f, 0.4f);
param_280 = vec3<f32>(0.42f, 0.56f, 0.85f);
let _e496 = wwHour_f((&param_278), (&param_279), (&param_280));
wwSunC = _e496;
param_281 = vec3<f32>(0.42f, 0.5f, 0.6f);
param_282 = vec3<f32>(0.42f, 0.28f, 0.36f);
param_283 = vec3<f32>(0.045f, 0.065f, 0.12f);
let _e497 = wwHour_f((&param_281), (&param_282), (&param_283));
wwSky = _e497;
let _e500 = given.uOwn[1i];
let _e504 = vec3(max(-(_e500), 0f));
let _e506 = vec3(max(_e500, 0f));
wwCane = mix(mix(vec3<f32>(0.6f, 0.37f, 0.14f), vec3<f32>(0.8f, 0.77f, 0.7f), _e504), vec3<f32>(0.2f, 0.1f, 0.07f), _e506);
wwBark = mix(mix(vec3<f32>(0.3f, 0.15f, 0.07f), vec3<f32>(0.5f, 0.46f, 0.4f), _e504), vec3<f32>(0.07f, 0.05f, 0.05f), _e506);
let _e511 = given.uVar;
phi_7482_ = vec3<f32>(0f, 0f, 0f);
if (_e511 < 0.5f) {
let _e513 = (*p_10);
param_284 = _e513;
let _e514 = wwBasket_f((&param_284));
phi_7482_ = _e514;
}
let _e516 = phi_7482_;
phi_7481_ = _e516;
if (_e511 >= 0.5f) {
let _e518 = (*p_10);
param_285 = _e518;
let _e519 = wwTrap_f((&param_285));
phi_7481_ = _e519;
}
let _e521 = phi_7481_;
return _e521;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_286: f32;
var phi_7483_: f32;
let _e481 = given.uStand[0u];
param_286 = _e481;
let _e482 = rot_f((&param_286));
let _e483 = (*p_11);
(*p_11) = (_e482 * _e483);
let _e487 = given.uBend[0u];
if (_e487 > 1.5f) {
let _e489 = (6.2831855f / _e487);
let _e490 = (*p_11);
let _e491 = length(_e490);
if (_e491 > 0.00001f) {
let _e494 = (*p_11)[1u];
let _e496 = (*p_11)[0u];
phi_7483_ = atan2(_e494, _e496);
} else {
phi_7483_ = 0f;
}
let _e499 = phi_7483_;
let _e506 = abs(((_e499 - (floor((_e499 / _e489)) * _e489)) - (3.1415927f / _e487)));
(*p_11) = (vec2<f32>(cos(_e506), sin(_e506)) * _e491);
}
let _e513 = given.uBend[1u];
let _e515 = (*p_11);
let _e516 = (*p_11);
let _e521 = (*p_11);
(*p_11) = (_e521 * max(0.2f, (1f + ((0.55f * _e513) * dot(_e515, _e516)))));
let _e525 = given.uBend[2u];
let _e528 = (*p_11)[1u];
let _e531 = given.uTime;
let _e535 = (*p_11)[1u];
let _e543 = (*p_11)[0u];
let _e548 = (*p_11)[0u];
let _e557 = (*p_11);
(*p_11) = (_e557 + (vec2<f32>((sin(((_e528 * 9f) + (_e531 * 0.53f))) + (0.6f * sin(((_e535 * 21f) - (_e531 * 0.71f))))), (sin(((_e543 * 8f) - (_e531 * 0.47f))) + (0.6f * sin(((_e548 * 19f) + (_e531 * 0.67f)))))) * (0.02f * _e525)));
let _e559 = (*p_11);
let _e562 = given.uStand[3u];
let _e566 = given.uStand;
return ((_e559 / vec2(_e562)) + _e566.yz);
}
fn main_1() {
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: vec3<f32>;
var param_290: vec2<f32>;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: vec3<f32>;
var param_294: vec2<f32>;
var phi_7208_: vec2<f32>;
var phi_7209_: vec3<f32>;
let _e486 = gl_FragCoord_1[0u];
let _e489 = given.uRes[1u];
let _e491 = gl_FragCoord_1[1u];
let _e493 = gl_FragCoord_1;
let _e498 = vec4<f32>(_e486, (_e489 - _e491), _e493.z, _e493.w).xy;
let _e500 = given.uRes;
let _e504 = ((_e498 - (_e500 * 0.5f)) / vec2(_e489));
let _e506 = given.uSize;
let _e509 = (_e504 / vec2((0.5f + _e506)));
let _e511 = given.uWorld;
let _e512 = (_e511 > 0.5f);
phi_7208_ = _e509;
if _e512 {
param_287 = _e509;
let _e513 = worldStand_f((&param_287));
phi_7208_ = _e513;
}
let _e515 = phi_7208_;
param_288 = _e515;
let _e516 = render_f((&param_288));
let _e517 = max(_e516, vec3<f32>(0f, 0f, 0f));
phi_7209_ = _e517;
if _e512 {
param_289 = _e517;
param_290 = _e504;
let _e518 = worldColour_f((&param_289), (&param_290));
phi_7209_ = _e518;
}
let _e520 = phi_7209_;
param_291 = _e520;
let _e522 = given.uHue;
param_292 = _e522;
let _e523 = hueShift_f((&param_291), (&param_292));
param_293 = _e523;
let _e524 = grade_f((&param_293));
let _e526 = given.uTime;
param_294 = (_e498 + vec2((fract(_e526) * 91.7f)));
let _e531 = hash21_f((&param_294));
let _e536 = clamp((_e524 + vec3(((_e531 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e536.x, _e536.y, _e536.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
