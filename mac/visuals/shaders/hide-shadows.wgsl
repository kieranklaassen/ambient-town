const table_0: array<vec4<f32>, 8> = array<vec4<f32>, 8>(vec4<f32>(-0.72f, -0.1f, 0.72f, 1.05f), vec4<f32>(-9f, -0.2f, 9f, 0.7f), vec4<f32>(-0.6f, -0.2f, 0.6f, 0.2f), vec4<f32>(-1.3f, -0.8f, 1.3f, 1.1f), vec4<f32>(-1f, -1.2f, 1.3f, 1.75f), vec4<f32>(-1.1f, -0.35f, 1.15f, 1.2f), vec4<f32>(-1.1f, -0.6f, 0.9f, 0.6f), vec4<f32>(-1.1f, -0.6f, 0.9f, 0.6f));
const table_1: array<i32, 8> = array<i32, 8>(0i, 1i, 1i, 4i, 2i, 3i, 2i, 3i);
const table_2: array<vec3<f32>, 10> = array<vec3<f32>, 10>(vec3<f32>(0.05f, 0.2f, 0.06f), vec3<f32>(0.45f, 0.05f, 0.02f), vec3<f32>(0.06f, 0.13f, 0.36f), vec3<f32>(0.55f, 0.22f, 0.03f), vec3<f32>(0.85f, 0.42f, 0.06f), vec3<f32>(0.5f, 0.06f, 0.02f), vec3<f32>(0.05f, 0.3f, 0.2f), vec3<f32>(0.75f, 0.1f, 0.04f), vec3<f32>(0.66f, 0.05f, 0.02f), vec3<f32>(0.06f, 0.28f, 0.09f));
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
var<private> hsWide: f32;
var<private> hsHole: f32;
var<private> hsInk: f32;
var<private> hsTone: f32;
var<private> hsD: f32;
var<private> hsBeat: f32;
var<private> hsPr: array<f32, 5>;
var<private> hsPx: f32;
var<private> hsSharp: f32;
var<private> hsLamp: vec2<f32>;
var<private> hsSway: vec2<f32>;
var<private> hsThere: f32;
var<private> hsFade: f32;
var<private> hsThrough: vec3<f32>;
var<private> hsCol: vec3<f32>;
var<private> hsGlow: f32;
var<private> hsClear: f32;
var<private> hsSheet: vec3<f32>;
var<private> hsSkin: f32;
var<private> hsBack: f32;
var<private> hsPower: f32;
var<private> hsR: f32;
var<private> hsFlare: f32;
var<private> hsThread: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e510 = (*p);
(*p) = fract((_e510 * vec2<f32>(105.354f, 406.228f)));
let _e513 = (*p);
let _e514 = (*p);
let _e517 = (*p);
(*p) = (_e517 + vec2(dot(_e513, (_e514 + vec2<f32>(47.04f, 47.04f)))));
let _e521 = (*p)[0u];
let _e523 = (*p)[1u];
return fract((_e521 * _e523));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e510 = (*c);
let _e518 = (*c)[2u];
let _e522 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e510.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e522)) * _e518);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e512 = (*c_1);
let _e517 = (*c_1);
let _e523 = (*c_1)[2u];
let _e525 = (*c_1)[1u];
let _e528 = mix(vec4<f32>(_e512.z, _e512.y, -1f, 0.6666667f), vec4<f32>(_e517.y, _e517.z, 0f, -0.33333334f), vec4(step(_e523, _e525)));
q = _e528;
let _e531 = (*c_1)[0u];
let _e536 = (*c_1)[0u];
let _e541 = q[0u];
let _e542 = (*c_1)[0u];
r = mix(vec4<f32>(_e528.x, _e528.y, _e528.w, _e531), vec4<f32>(_e536, _e528.y, _e528.z, _e528.x), vec4(step(_e541, _e542)));
let _e547 = r[0u];
let _e549 = r[3u];
let _e551 = r[1u];
let _e553 = (_e547 - min(_e549, _e551));
let _e555 = r[2u];
let _e556 = r[3u];
let _e557 = r[1u];
let _e564 = r[0u];
let _e567 = r[0u];
return vec3<f32>(abs((_e555 + ((_e556 - _e557) / ((6f * _e553) + 0.000001f)))), (_e553 / (_e564 + 0.000001f)), _e567);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5557_: bool;
let _e514 = given.uCalm;
let _e515 = (_e514 <= 0f);
phi_5557_ = _e515;
if _e515 {
let _e517 = given.uPull;
phi_5557_ = (_e517 <= 0f);
}
let _e520 = phi_5557_;
if _e520 {
let _e521 = (*c_2);
return _e521;
}
let _e522 = (*c_2);
param = _e522;
let _e523 = gradeToHsv_f((&param));
h = _e523;
let _e525 = given.uArcMid;
let _e527 = given.uArcWide;
let _e529 = h[0u];
let _e537 = h[1u];
let _e540 = h[2u];
param_1 = vec3<f32>(fract((_e525 + (_e527 * sin((6.2831855f * (_e529 - 0.32f)))))), (_e537 * 0.9f), _e540);
let _e542 = gradeToRgb_f((&param_1));
let _e543 = (*c_2);
let _e545 = given.uPull;
(*c_2) = mix(_e543, _e542, vec3(_e545));
let _e548 = (*c_2);
let _e550 = (*c_2);
(*c_2) = mix(_e550, vec3(dot(_e548, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e514));
let _e554 = min(_e514, 0.5f);
let _e555 = (*c_2);
return ((_e555 * (1f - (0.2f * _e554))) + vec3((0.024f * _e554)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e511 = (*turn);
let _e512 = (_e511 * 6.2831855f);
let _e513 = cos(_e512);
let _e514 = (*c_3);
let _e516 = (*c_3);
let _e521 = (*c_3);
return (((_e514 * _e513) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e516) * sin(_e512))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e521)) * (1f - _e513)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e510 = (*c_4);
return dot(_e510, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5782_: f32;
var phi_5783_: vec3<f32>;
var phi_5784_: f32;
let _e514 = (*c_5);
let _e518 = given.uTouch[0u];
(*c_5) = (min(_e514, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e518)));
let _e522 = (*c_5);
let _e525 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e522, vec3((1f + (select(1.1f, 0.7f, (_e525 < 0f)) * _e525)))), vec3<f32>(0f, 0f, 0f));
let _e533 = (*c_5);
param_2 = _e533;
let _e534 = worldLight_f((&param_2));
let _e537 = given.uTouch[3u];
phi_5782_ = _e534;
if (_e537 > 0f) {
let _e539 = (*c_5);
(*c_5) = max((_e539 + vec3((_e537 * (1f - (2f * min(_e534, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e547 = (*c_5);
param_3 = _e547;
let _e548 = worldLight_f((&param_3));
phi_5782_ = _e548;
}
let _e550 = phi_5782_;
let _e552 = given.uToned;
if (_e552 > 0f) {
let _e554 = clamp(_e550, 0f, 1f);
if (_e554 < 0.5f) {
let _e558 = given.uTones[0i];
let _e561 = given.uTones[1i];
phi_5783_ = mix(_e558, _e561, vec3(smoothstep(0f, 0.5f, _e554)));
} else {
let _e567 = given.uTones[1i];
let _e570 = given.uTones[2i];
phi_5783_ = mix(_e567, _e570, vec3(smoothstep(0.5f, 1f, _e554)));
}
let _e575 = phi_5783_;
let _e576 = (*c_5);
(*c_5) = mix(_e576, _e575, vec3(_e552));
}
let _e579 = (*c_5);
param_4 = _e579;
let _e580 = worldLight_f((&param_4));
let _e582 = (*c_5);
let _e585 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e580), _e582, vec3((1f + (select(1.2f, 1f, (_e585 < 0f)) * _e585)))), vec3<f32>(0f, 0f, 0f));
let _e595 = given.uMist[3u];
if (_e595 > 0f) {
let _e598 = (*p_1)[1u];
let _e600 = clamp((0.5f + _e598), 0f, 1f);
let _e602 = given.uMistFrom;
if (_e602 < 0f) {
phi_5784_ = mix(1f, (1f - _e600), -(_e602));
} else {
phi_5784_ = mix(1f, _e600, _e602);
}
let _e609 = phi_5784_;
let _e610 = (*c_5);
let _e612 = given.uMist;
(*c_5) = mix(_e610, _e612.xyz, vec3(clamp((_e595 * mix(1f, (1.4f * _e609), abs(_e602))), 0f, 1f)));
}
let _e621 = (*c_5);
let _e623 = given.uEdge;
let _e624 = (*p_1);
return (_e621 * (1f - (_e623 * smoothstep(0.3f, 1.05f, length((_e624 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e510 = (*light);
(*light) = max(_e510, vec3<f32>(0f, 0f, 0f));
let _e512 = (*light);
let _e513 = (*light);
let _e517 = (*light);
(*light) = ((_e512 * (vec3<f32>(1f, 1f, 1f) + (_e513 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e517));
let _e520 = (*light);
return pow(_e520, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hsHoop_f(p_2: ptr<function, vec2<f32>>) -> f32 {
let _e510 = (*p_2);
return (length((_e510 - vec2<f32>(0f, 0.02f))) - 0.46f);
}
fn hsIn_f(d: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
let _e511 = (*s);
let _e513 = (*s);
let _e514 = (*d);
return smoothstep(-(_e511), _e513, -(_e514));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e515 = (*p_3);
let _e516 = floor(_e515);
let _e517 = (*p_3);
let _e518 = fract(_e517);
f = ((_e518 * _e518) * (vec2<f32>(3f, 3f) - (_e518 * 2f)));
param_5 = _e516;
let _e523 = hash21_f((&param_5));
param_6 = (_e516 + vec2<f32>(1f, 0f));
let _e525 = hash21_f((&param_6));
let _e527 = f[0u];
param_7 = (_e516 + vec2<f32>(0f, 1f));
let _e530 = hash21_f((&param_7));
param_8 = (_e516 + vec2<f32>(1f, 1f));
let _e532 = hash21_f((&param_8));
let _e533 = f[0u];
let _e536 = f[1u];
return mix(mix(_e523, _e525, _e527), mix(_e530, _e532, _e533), _e536);
}
fn hsLog_f(p_4: ptr<function, vec2<f32>>, y: ptr<function, f32>, light_1: ptr<function, vec3<f32>>) -> vec4<f32> {
var param_9: vec2<f32>;
var param_10: f32;
var param_11: f32;
let _e515 = (*y);
let _e517 = (*p_4)[1u];
let _e519 = max((_e515 - _e517), 0f);
let _e521 = (*p_4);
param_9 = (_e521 * vec2<f32>(9f, 120f));
let _e523 = noise_f((&param_9));
let _e524 = (*light_1);
let _e537 = (vec3<f32>(0.0045f, 0.002f, 0.001f) + ((((((_e524 * vec3<f32>(0.9f, 0.7f, 0.45f)) * exp((_e519 * -32f))) * 0.26f) * _e523) * _e523) * (0.5f + exp((_e519 * -144f)))));
let _e538 = (*p_4)[1u];
let _e539 = (*y);
let _e541 = hsPx;
param_10 = (_e538 - _e539);
param_11 = (_e541 * 1.5f);
let _e543 = hsIn_f((&param_10), (&param_11));
return vec4<f32>(_e537.x, _e537.y, _e537.z, _e543);
}
fn hsBands_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var c_6: vec3<f32>;
var param_14: vec2<f32>;
let _e515 = (*p_5)[1u];
let _e517 = (*p_5)[0u];
param_12 = vec2<f32>((_e517 * 2.3f), 3f);
let _e520 = noise_f((&param_12));
let _e524 = (*p_5)[0u];
let _e526 = (*p_5)[1u];
param_13 = vec2<f32>((_e524 * 9f), (_e526 * 40f));
let _e529 = noise_f((&param_13));
let _e532 = ((_e515 + (0.03f * (_e520 - 0.5f))) + (0.025f * (_e529 - 0.5f)));
let _e535 = given.uKind[0i];
let _e538 = given.uKind[3i];
let _e544 = given.uKind[2i];
let _e550 = given.uKind[1i];
let _e553 = mix(mix(mix(_e535, _e538, vec3(smoothstep(-0.34f, -0.16f, _e532))), _e544, vec3(smoothstep(-0.12f, 0.1f, _e532))), _e550, vec3(smoothstep(0.12f, 0.42f, _e532)));
c_6 = _e553;
let _e555 = c_6[0u];
let _e557 = c_6[1u];
let _e559 = c_6[2u];
let _e564 = (_e553 / vec3(max(max(_e555, max(_e557, _e559)), 0.05f)));
c_6 = _e564;
let _e565 = (*p_5);
param_14 = (_e565 * vec2<f32>(5f, 30f));
let _e567 = noise_f((&param_14));
return (mix(vec3<f32>(1f, 1f, 1f), (_e564 * (0.8f + (0.25f * _e567))), vec3<f32>(0.9f, 0.9f, 0.9f)) * vec3<f32>(1f, 1.1f, 1.35f));
}
fn hsHour_f(c_7: ptr<function, vec3<f32>>, y_1: ptr<function, f32>) -> vec3<f32> {
let _e513 = given.uOwn[0i];
let _e515 = max(-(_e513), 0f);
let _e516 = (*c_7);
let _e520 = (*y_1);
(*c_7) = ((_e516 * (1f - (0.75f * _e515))) + ((vec3<f32>(0.34f, 0.42f, 0.5f) * (0.75f + (0.6f * _e520))) * _e515));
let _e526 = (*c_7);
let _e527 = (*c_7);
return mix(_e526, (vec3<f32>(1.15f, 0.2f, 0.035f) * dot(_e527, vec3<f32>(0.4f, 0.5f, 0.1f))), vec3((0.85f * max(_e513, 0f))));
}
fn hsFlame_f(v: ptr<function, vec2<f32>>, size: ptr<function, f32>) -> f32 {
let _e512 = hsSway[0u];
let _e515 = (*v)[1u];
let _e519 = (*v)[0u];
(*v)[0u] = (_e519 - ((_e512 * 1.6f) * (_e515 + 0.03f)));
let _e521 = (*v)[0u];
let _e522 = (*v)[1u];
let _e528 = (*v)[1u];
let _e531 = (*size);
return (length(vec2<f32>((_e521 * mix(2.6f, 5f, clamp(((_e522 * 9f) + 0.3f), 0f, 1f))), _e528)) - _e531);
}
fn hsWipe_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_15: f32;
var param_16: f32;
let _e513 = given.uCue;
let _e516 = (*p_6)[0u];
(*p_6)[0u] = (_e516 - mix(-1.6f, 1.6f, _e513));
let _e518 = (*p_6)[0u];
let _e522 = (*p_6)[1u];
param_15 = (length(vec2<f32>((abs(_e518) + 0.35f), ((_e522 * 0.75f) + 0.075f))) - 0.66f);
param_16 = 0.09f;
let _e528 = hsIn_f((&param_15), (&param_16));
return (_e528 * smoothstep(0f, 0.3f, _e513));
}
fn hsFront_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: vec3<f32>;
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: f32;
var wood: vec4<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: vec3<f32>;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var phi_5776_: vec3<f32>;
var phi_5777_: vec3<f32>;
let _e533 = (*p_7);
param_17 = _e533;
let _e534 = hsWipe_f((&param_17));
let _e537 = hsThrough;
hsThrough = (_e537 * (1f - (0.85f * _e534)));
let _e539 = hsPower;
let _e540 = hsR;
let _e541 = hsR;
let _e546 = (_e539 / pow((1f + ((_e540 * _e541) * 5.5f)), 2.1f));
let _e552 = hsR;
let _e554 = hsR;
let _e560 = given.uHits;
let _e565 = given.uCue;
let _e567 = hsR;
let _e569 = hsR;
let _e576 = (*p_7);
let _e577 = hsLamp;
param_18 = (_e576 - _e577);
param_19 = 0.045f;
let _e579 = hsFlame_f((&param_18), (&param_19));
param_20 = _e579;
param_21 = 0.03f;
let _e580 = hsIn_f((&param_20), (&param_21));
let _e583 = hsFlare;
param_22 = (((((mix(vec3<f32>(0.9f, 0.17f, 0.012f), vec3<f32>(1.2f, 0.55f, 0.11f), vec3(smoothstep(0f, 0.65f, _e546))) * _e546) * 1.7f) + (((vec3<f32>(1.2f, 0.75f, 0.3f) * exp(((-(_e552) * _e554) * 45f))) * (1f + (0.6f * _e560))) + ((vec3<f32>(0.5f, 0.22f, 0.05f) * _e565) * exp(((-(_e567) * _e569) * 9f))))) + (vec3<f32>(2.4f, 1.9f, 1f) * _e580)) * (1f + _e583));
let _e587 = (*p_7)[1u];
param_23 = _e587;
let _e588 = hsHour_f((&param_22), (&param_23));
let _e591 = given.uOwn[7i];
let _e593 = max(-(_e591), 0f);
phi_5776_ = _e588;
if (_e593 > 0f) {
let _e595 = (*p_7);
param_24 = _e595;
let _e596 = hsBands_f((&param_24));
phi_5776_ = (_e588 * mix(vec3<f32>(1f, 1f, 1f), _e596, vec3(_e593)));
}
let _e601 = phi_5776_;
let _e603 = (*p_7)[0u];
let _e605 = (*p_7)[1u];
let _e608 = (*p_7)[1u];
param_25 = vec2<f32>(((_e603 * 9f) + (_e605 * 1.5f)), (_e608 * 0.8f));
let _e611 = noise_f((&param_25));
let _e614 = (*p_7)[1u];
let _e618 = hsThrough;
let _e621 = hsThread;
let _e626 = given.uOwn[4i];
let _e628 = (*p_7)[0u];
let _e631 = (*p_7)[1u];
let _e634 = hsPx;
param_26 = max((abs(_e628) - 1.12f), (_e631 - 0.56f));
param_27 = (_e634 * 2f);
let _e636 = hsIn_f((&param_26), (&param_27));
let _e641 = (*p_7)[1u];
let _e647 = (*p_7);
param_28 = _e647;
param_29 = -0.405f;
param_30 = _e601;
let _e648 = hsLog_f((&param_28), (&param_29), (&param_30));
wood = _e648;
let _e649 = max(_e591, 0f);
let _e652 = wood[3u];
wood[3u] = (_e652 * (1f - _e649));
let _e655 = (*p_7)[0u];
let _e656 = (_e655 + 0.04f);
let _e662 = (*p_7)[1u];
let _e667 = hsPx;
param_31 = (length(vec2<f32>(((_e656 - (floor((_e656 / 0.16f)) * 0.16f)) - 0.08f), (_e662 + 0.427f))) - 0.006f);
param_32 = (_e667 * 1.5f);
let _e669 = hsIn_f((&param_31), (&param_32));
let _e671 = wood;
let _e673 = (_e671.xyz + ((_e601 * 0.5f) * _e669));
wood[0u] = _e673.x;
wood[1u] = _e673.y;
wood[2u] = _e673.z;
let _e680 = wood;
let _e682 = wood[3u];
let _e684 = mix(((((_e601 * (_e618 + vec3<f32>(0.02f, 0.011f, 0.006f))) * (_e621 - ((0.3f * (_e611 - 0.4f)) * (1f - smoothstep(-0.45f, 0.15f, _e614))))) * mix(1f, (0.06f + (0.94f * _e636)), clamp(_e626, 0f, 1f))) * (0.35f + (0.65f * smoothstep(0f, 0.03f, (_e641 + 0.405f))))), _e680.xyz, vec3(_e682));
phi_5777_ = _e684;
if (_e649 > 0f) {
let _e686 = (*p_7);
param_33 = _e686;
let _e687 = hsHoop_f((&param_33));
let _e690 = (*p_7)[1u];
let _e691 = (*p_7)[0u];
param_34 = vec2<f32>((atan2(_e690, (_e691 + 0.00001f)) * 30f), (_e687 * 300f));
let _e697 = noise_f((&param_34));
let _e704 = hsPx;
param_35 = (abs((_e687 - 0.012f)) - 0.012f);
param_36 = (_e704 * 2f);
let _e706 = hsIn_f((&param_35), (&param_36));
let _e713 = hsPx;
param_37 = _e687;
param_38 = (_e713 * 1.5f);
let _e715 = hsIn_f((&param_37), (&param_38));
let _e724 = max(_e687, 0f);
phi_5777_ = mix(_e684, ((((_e684 * _e715) * (0.55f + (0.45f * (1f - smoothstep(-0.05f, 0f, _e687))))) + (((((_e601 * 0.35f) + vec3<f32>(0.02f, 0.009f, 0.004f)) * (0.4f + (0.7f * _e697))) * _e706) * (0.35f + (0.65f * (1f - smoothstep(0f, 0.024f, _e687)))))) + ((_e601 * 0.03f) * exp((_e724 * -9f)))), vec3(_e649));
}
let _e733 = phi_5777_;
return _e733;
}
fn hsCut_f(d_1: ptr<function, f32>, r_1: ptr<function, f32>, s_1: ptr<function, f32>) -> f32 {
var param_39: f32;
var param_40: f32;
let _e514 = (*d_1);
param_39 = _e514;
let _e515 = (*s_1);
param_40 = _e515;
let _e516 = hsIn_f((&param_39), (&param_40));
let _e517 = (*r_1);
let _e519 = (*s_1);
return (_e516 * clamp((((1.7f * _e517) / _e519) - 0.35f), 0f, 1f));
}
fn hsFish_f(q_1: ptr<function, vec2<f32>>, s_2: ptr<function, f32>) {
var c_8: vec2<f32>;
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
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
let _e533 = (*q_1)[0u];
let _e536 = given.uTime;
let _e541 = (*q_1)[0u];
let _e546 = (*q_1)[1u];
(*q_1)[1u] = (_e546 + ((0.07f * sin(((_e533 * 2.6f) - (_e536 * 0.9f)))) * (0.75f - (0.6f * _e541))));
let _e548 = (*q_1)[0u];
let _e550 = (*q_1)[1u];
let _e553 = length(vec2<f32>((_e548 - 0.12f), (_e550 * 2.35f)));
let _e554 = (_e553 - 0.74f);
let _e555 = (*q_1)[0u];
let _e557 = (-0.5f - _e555);
let _e558 = (*q_1)[1u];
let _e570 = (*q_1)[1u];
let _e574 = (*q_1)[1u];
let _e582 = (max(max(((abs(_e558) - 0.05f) - ((0.85f * max(_e557, 0f)) * (1f - (0.3f * _e557)))), (_e555 - -0.5f)), ((-1f - _e555) + (((0.75f * (0.4f - abs(_e570))) * step(0f, (0.4f - abs(_e574)))) * 0.5f))) * 0.75f);
let _e583 = (*q_1)[0u];
let _e586 = (*q_1)[1u];
let _e592 = (*q_1)[0u];
let _e597 = (0.74f - _e553);
let _e602 = (_e554 * 0.46f);
let _e604 = min(min(_e602, _e582), (max(((length(vec2<f32>(((_e583 * 0.8f) + 0.02f), (abs(_e586) - 0.2f))) - 0.3f) + (0.28f * clamp((_e592 * 1.6f), 0f, 1f))), ((_e597 * 0.4f) - 0.02f)) * 0.8f));
hsD = _e604;
let _e605 = (*q_1)[0u];
let _e607 = (*q_1)[1u];
c_8 = vec2<f32>((_e605 * 7.692308f), (_e607 * 11.764706f));
let _e611 = c_8[1u];
let _e612 = floor(_e611);
let _e618 = c_8[0u];
let _e623 = c_8[1u];
let _e632 = (*q_1)[0u];
let _e635 = (*q_1);
let _e639 = (*q_1)[1u];
let _e656 = (*q_1);
let _e662 = (*q_1)[1u];
param_41 = (length(((vec2<f32>((fract((_e618 + (0.5f * (_e612 - (floor((_e612 / 2f)) * 2f))))) - 0.5f), (fract(_e623) - 0.5f)) * vec2<f32>(0.13f, 0.085f)) * 1.3f)) - 0.03f);
param_42 = 0.024f;
let _e667 = (*s_2);
param_43 = _e667;
let _e668 = hsCut_f((&param_41), (&param_42), (&param_43));
param_44 = max(((_e554 * 0.5f) + 0.07f), (_e632 - 0.42f));
param_45 = 0.01f;
let _e669 = hsIn_f((&param_44), (&param_45));
param_46 = (length((_e635 - vec2<f32>(0.6f, 0.05f))) - 0.034f);
param_47 = 0.03f;
let _e671 = (*s_2);
param_48 = _e671;
let _e672 = hsCut_f((&param_46), (&param_47), (&param_48));
param_49 = max(((abs((fract(((abs(_e639) / max((-0.4f - _e555), 0.05f)) * 7f)) - 0.5f)) * 0.05f) - 0.012f), max((abs((-0.7f - _e555)) - 0.12f), (_e582 + 0.02f)));
param_50 = 0.012f;
let _e674 = (*s_2);
param_51 = _e674;
let _e675 = hsCut_f((&param_49), (&param_50), (&param_51));
param_52 = max((abs((length((_e656 - vec2<f32>(0.75f, 0f))) - 0.32f)) - 0.012f), (abs(_e662) - 0.16f));
param_53 = 0.012f;
let _e676 = (*s_2);
param_54 = _e676;
let _e677 = hsCut_f((&param_52), (&param_53), (&param_54));
hsHole = max(max((_e668 * _e669), _e672), max(_e675, _e677));
let _e682 = (*s_2);
param_55 = (-0.022f - _e604);
param_56 = ((_e682 * 0.7f) + 0.006f);
let _e685 = hsIn_f((&param_55), (&param_56));
param_57 = (abs((_e602 + 0.03f)) - 0.006f);
let _e689 = (*s_2);
param_58 = _e689;
let _e690 = hsIn_f((&param_57), (&param_58));
hsInk = max(_e685, (_e690 * step(_e554, 0f)));
param_59 = (_e597 * 0.46f);
param_60 = 0.01f;
let _e695 = hsIn_f((&param_59), (&param_60));
let _e696 = (*q_1)[1u];
hsTone = clamp((_e695 + (0.8f * smoothstep(0.02f, 0.2f, _e696))), 0f, 1f);
return;
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e512 = (*b);
let _e513 = (*a);
let _e516 = (*k);
let _e519 = clamp((0.5f + ((0.5f * (_e512 - _e513)) / _e516)), 0f, 1f);
let _e520 = (*b);
let _e521 = (*a);
let _e523 = (*k);
return (mix(_e520, _e521, _e519) - ((_e523 * _e519) * (1f - _e519)));
}
fn hsLimb_f(p_8: ptr<function, vec2<f32>>, ab: ptr<function, vec4<f32>>, ra: ptr<function, f32>, rb: ptr<function, f32>) -> f32 {
let _e513 = (*ab);
let _e515 = (*ab);
let _e517 = (_e513.zw - _e515.xy);
let _e518 = (*p_8);
let _e519 = (*ab);
let _e521 = (_e518 - _e519.xy);
let _e525 = clamp((dot(_e521, _e517) / dot(_e517, _e517)), 0f, 1f);
let _e529 = (*ra);
let _e530 = (*rb);
return (length((_e521 - (_e517 * _e525))) - mix(_e529, _e530, _e525));
}
fn hsHeron_f(q_2: ptr<function, vec2<f32>>, s_3: ptr<function, f32>, lift: ptr<function, f32>) {
var param_61: vec2<f32>;
var param_62: vec4<f32>;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: vec4<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: vec4<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: vec4<f32>;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: vec4<f32>;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: vec4<f32>;
var param_89: f32;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: vec4<f32>;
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
var param_103: f32;
var param_104: f32;
var v_1: vec2<f32>;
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
var param_122: f32;
var phi_5738_: f32;
var phi_5736_: i32;
var local: f32;
var local_1: f32;
let _e575 = (*q_2);
param_61 = _e575;
param_62 = vec4<f32>(-0.3f, -0.03f, 0.14f, 0.03f);
param_63 = 0.045f;
param_64 = 0.13f;
let _e576 = hsLimb_f((&param_61), (&param_62), (&param_63), (&param_64));
let _e577 = (*q_2);
param_65 = _e577;
param_66 = vec4<f32>(0.16f, 0.04f, 0.45f, 0.02f);
param_67 = 0.11f;
param_68 = 0.06f;
let _e578 = hsLimb_f((&param_65), (&param_66), (&param_67), (&param_68));
param_69 = _e576;
param_70 = _e578;
param_71 = 0.08f;
let _e579 = smin_f((&param_69), (&param_70), (&param_71));
let _e580 = (*q_2);
param_72 = _e580;
param_73 = vec4<f32>(0.45f, 0.02f, 0.62f, 0.17f);
param_74 = 0.06f;
param_75 = 0.045f;
let _e581 = hsLimb_f((&param_72), (&param_73), (&param_74), (&param_75));
param_76 = _e579;
param_77 = _e581;
param_78 = 0.05f;
let _e582 = smin_f((&param_76), (&param_77), (&param_78));
let _e583 = (*q_2);
param_79 = _e583;
param_80 = vec4<f32>(0.64f, 0.19f, 0.72f, 0.2f);
param_81 = 0.065f;
param_82 = 0.045f;
let _e584 = hsLimb_f((&param_79), (&param_80), (&param_81), (&param_82));
let _e586 = (*q_2);
param_83 = _e586;
param_84 = vec4<f32>(0.7f, 0.2f, 1.06f, 0.15f);
param_85 = 0.045f;
param_86 = 0.006f;
let _e587 = hsLimb_f((&param_83), (&param_84), (&param_85), (&param_86));
let _e589 = (*q_2);
param_87 = _e589;
param_88 = vec4<f32>(0.62f, 0.24f, 0.28f, 0.31f);
param_89 = 0.022f;
param_90 = 0.004f;
let _e590 = hsLimb_f((&param_87), (&param_88), (&param_89), (&param_90));
let _e593 = (*q_2)[0u];
let _e595 = (*q_2)[1u];
let _e596 = (*q_2)[0u];
param_91 = vec2<f32>(_e593, (abs(((_e595 - (0.13f * _e596)) + 0.03f)) - 0.06f));
param_92 = vec4<f32>(-0.22f, -0.04f, -0.96f, 0f);
param_93 = 0.024f;
param_94 = 0.014f;
let _e603 = hsLimb_f((&param_91), (&param_92), (&param_93), (&param_94));
let _e604 = min(min(min(min(_e582, _e584), _e587), _e590), _e603);
let _e605 = (*q_2);
param_95 = (length((_e605 - vec2<f32>(0.67f, 0.205f))) - 0.02f);
param_96 = 0.02f;
let _e609 = (*s_3);
param_97 = _e609;
let _e610 = hsCut_f((&param_95), (&param_96), (&param_97));
hsHole = _e610;
let _e611 = (*q_2)[0u];
let _e617 = hsHole;
let _e618 = (*q_2)[1u];
let _e620 = (*q_2)[0u];
let _e626 = (*q_2)[0u];
param_98 = max((length(vec2<f32>(((_e611 - (floor((_e611 / 0.085f)) * 0.085f)) - 0.0425f), ((_e618 - 0.02f) - (0.06f * _e620)))) - 0.024f), (abs((_e626 - 0.05f)) - 0.3f));
param_99 = 0.024f;
let _e631 = (*s_3);
param_100 = _e631;
let _e632 = hsCut_f((&param_98), (&param_99), (&param_100));
hsHole = max(_e617, _e632);
let _e636 = (*s_3);
param_101 = (-0.022f - _e604);
param_102 = ((_e636 * 0.7f) + 0.006f);
let _e639 = hsIn_f((&param_101), (&param_102));
param_103 = _e604;
let _e640 = (*s_3);
param_104 = _e640;
let _e641 = hsIn_f((&param_103), (&param_104));
hsInk = (_e639 * _e641);
hsTone = 0f;
phi_5738_ = 9f;
phi_5736_ = 0i;
loop {
let _e644 = phi_5738_;
let _e646 = phi_5736_;
local = _e644;
if (_e646 < 2i) {
let _e648 = f32(_e646);
let _e649 = (*q_2);
let _e652 = (_e649 - vec2<f32>(mix(0.1f, 0.04f, _e648), 0.05f));
v_1 = _e652;
let _e653 = length(_e652);
let _e655 = v_1[1u];
let _e657 = v_1[0u];
let _e661 = (*lift);
let _e667 = ((atan2(_e655, (_e657 + 0.00001f)) - (mix(1.05f, 1.9f, _e648) + ((_e661 * mix(-0.7f, 0.8f, _e648)) * 0.6f))) + 3.1415927f);
let _e675 = ((((_e667 - (floor((_e667 / 6.2831855f)) * 6.2831855f)) - 3.1415927f) * 1.0869565f) + (0.14f * _e653));
let _e676 = (_e675 * 8f);
let _e678 = clamp(floor(_e676), 0f, 7f);
let _e680 = ((_e676 - _e678) - 0.5f);
let _e687 = ((mix(1f, 0.86f, _e648) * (1f - (0.085f * _e678))) - ((0.22f * _e680) * _e680));
let _e694 = max(((max(-(_e675), (_e675 - 1f)) * _e653) * 0.8f), (_e653 - _e687));
let _e696 = abs(_e680);
param_105 = max((((_e696 * _e653) * 0.1f) - 0.011f), (abs((_e653 - (0.74f * _e687))) - (0.16f * _e687)));
param_106 = 0.011f;
let _e706 = (*s_3);
param_107 = _e706;
let _e707 = hsCut_f((&param_105), (&param_106), (&param_107));
param_108 = (length(vec2<f32>(((_e680 * _e653) * 0.115f), (_e653 - (0.42f * _e687)))) - 0.026f);
param_109 = 0.024f;
let _e715 = (*s_3);
param_110 = _e715;
let _e716 = hsCut_f((&param_108), (&param_109), (&param_110));
param_111 = _e694;
let _e718 = (*s_3);
param_112 = _e718;
let _e719 = hsIn_f((&param_111), (&param_112));
param_113 = _e604;
let _e720 = (*s_3);
param_114 = _e720;
let _e721 = hsIn_f((&param_113), (&param_114));
let _e722 = hsHole;
let _e723 = hsHole;
hsHole = mix(_e722, max(max(_e707, _e716), (_e723 * _e721)), (_e719 * (1f - _e721)));
let _e729 = hsInk;
let _e733 = (*s_3);
param_115 = (0.43f - _e696);
param_116 = ((_e733 * 6f) + 0.05f);
let _e736 = hsIn_f((&param_115), (&param_116));
let _e737 = (0.52f * _e687);
param_117 = (abs((_e653 - _e737)) - 0.012f);
let _e741 = (*s_3);
param_118 = _e741;
let _e742 = hsIn_f((&param_117), (&param_118));
hsInk = max((_e729 * _e721), (_e719 * max(_e736, _e742)));
let _e746 = hsTone;
param_119 = (_e737 - _e653);
let _e748 = (*s_3);
param_120 = _e748;
let _e749 = hsIn_f((&param_119), (&param_120));
hsTone = max(_e746, _e749);
local_1 = min(_e644, _e694);
continue;
} else {
break;
}
continuing {
let _e762 = local_1;
phi_5738_ = _e762;
phi_5736_ = (_e646 + 1i);
}
}
param_121 = _e604;
let _e752 = (*s_3);
param_122 = _e752;
let _e753 = hsIn_f((&param_121), (&param_122));
let _e755 = hsTone;
hsTone = (_e755 * (1f - _e753));
let _e758 = local;
hsD = min(_e604, _e758);
return;
}
fn hsFlower_f(q_3: ptr<function, vec2<f32>>, r_2: ptr<function, f32>) -> f32 {
let _e511 = (*q_3);
let _e512 = length(_e511);
let _e514 = (*q_3)[1u];
let _e516 = (*q_3)[0u];
let _e519 = (atan2(_e514, (_e516 + 0.00001f)) + 0.3926991f);
let _e526 = (*r_2);
let _e534 = (*r_2);
let _e537 = (*r_2);
return min((((abs((_e512 - (0.66f * _e526))) * 0.55f) + ((_e512 * abs(((_e519 - (floor((_e519 / 0.7853982f)) * 0.7853982f)) - 0.3926991f))) * 1.15f)) - (0.2f * _e534)), (_e512 - (0.2f * _e537)));
}
fn hsDeer_f(q_4: ptr<function, vec2<f32>>, s_4: ptr<function, f32>) {
var param_123: vec2<f32>;
var param_124: vec4<f32>;
var param_125: f32;
var param_126: f32;
var param_127: vec2<f32>;
var param_128: vec4<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec4<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: vec4<f32>;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: vec4<f32>;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: vec4<f32>;
var param_151: f32;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: vec4<f32>;
var param_155: f32;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: vec4<f32>;
var param_159: f32;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: vec4<f32>;
var param_163: f32;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: vec4<f32>;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec4<f32>;
var param_171: f32;
var param_172: f32;
var param_173: vec2<f32>;
var param_174: vec4<f32>;
var param_175: f32;
var param_176: f32;
var param_177: vec2<f32>;
var param_178: vec4<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: vec4<f32>;
var param_186: f32;
var param_187: f32;
var param_188: vec2<f32>;
var param_189: vec4<f32>;
var param_190: f32;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: vec4<f32>;
var param_194: f32;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: vec4<f32>;
var param_198: f32;
var param_199: f32;
var param_200: vec2<f32>;
var param_201: f32;
var n: vec2<f32>;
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
let _e606 = (*q_4);
param_123 = _e606;
param_124 = vec4<f32>(-0.4f, 0.02f, 0.36f, 0.05f);
param_125 = 0.28f;
param_126 = 0.25f;
let _e607 = hsLimb_f((&param_123), (&param_124), (&param_125), (&param_126));
let _e608 = (*q_4);
param_127 = _e608;
param_128 = vec4<f32>(0.46f, 0.14f, 0.8f, 0.74f);
param_129 = 0.2f;
param_130 = 0.085f;
let _e609 = hsLimb_f((&param_127), (&param_128), (&param_129), (&param_130));
param_131 = _e607;
param_132 = _e609;
param_133 = 0.16f;
let _e610 = smin_f((&param_131), (&param_132), (&param_133));
let _e611 = (*q_4);
param_134 = _e611;
param_135 = vec4<f32>(0.8f, 0.79f, 1.16f, 0.64f);
param_136 = 0.115f;
param_137 = 0.05f;
let _e612 = hsLimb_f((&param_134), (&param_135), (&param_136), (&param_137));
param_138 = _e610;
param_139 = _e612;
param_140 = 0.05f;
let _e613 = smin_f((&param_138), (&param_139), (&param_140));
let _e614 = (*q_4);
param_141 = _e614;
param_142 = vec4<f32>(0.72f, 0.85f, 0.42f, 0.97f);
param_143 = 0.055f;
param_144 = 0.012f;
let _e615 = hsLimb_f((&param_141), (&param_142), (&param_143), (&param_144));
let _e617 = (*q_4);
param_145 = _e617;
param_146 = vec4<f32>(-0.63f, 0.14f, -0.86f, 0f);
param_147 = 0.075f;
param_148 = 0.02f;
let _e618 = hsLimb_f((&param_145), (&param_146), (&param_147), (&param_148));
let _e620 = (*q_4);
param_149 = _e620;
param_150 = vec4<f32>(0.44f, -0.08f, 0.47f, -0.58f);
param_151 = 0.115f;
param_152 = 0.05f;
let _e621 = hsLimb_f((&param_149), (&param_150), (&param_151), (&param_152));
let _e622 = (*q_4);
param_153 = _e622;
param_154 = vec4<f32>(0.47f, -0.58f, 0.42f, -1.12f);
param_155 = 0.05f;
param_156 = 0.038f;
let _e623 = hsLimb_f((&param_153), (&param_154), (&param_155), (&param_156));
let _e625 = (*q_4);
param_157 = _e625;
param_158 = vec4<f32>(0.4f, -0.06f, 0.78f, -0.4f);
param_159 = 0.11f;
param_160 = 0.05f;
let _e626 = hsLimb_f((&param_157), (&param_158), (&param_159), (&param_160));
let _e627 = (*q_4);
param_161 = _e627;
param_162 = vec4<f32>(0.78f, -0.4f, 0.68f, -0.82f);
param_163 = 0.05f;
param_164 = 0.036f;
let _e628 = hsLimb_f((&param_161), (&param_162), (&param_163), (&param_164));
let _e631 = (*q_4);
param_165 = _e631;
param_166 = vec4<f32>(-0.52f, -0.04f, -0.66f, -0.52f);
param_167 = 0.19f;
param_168 = 0.055f;
let _e632 = hsLimb_f((&param_165), (&param_166), (&param_167), (&param_168));
let _e633 = (*q_4);
param_169 = _e633;
param_170 = vec4<f32>(-0.66f, -0.52f, -0.56f, -1.12f);
param_171 = 0.055f;
param_172 = 0.038f;
let _e634 = hsLimb_f((&param_169), (&param_170), (&param_171), (&param_172));
let _e637 = (*q_4);
param_173 = _e637;
param_174 = vec4<f32>(-0.42f, -0.1f, -0.36f, -0.55f);
param_175 = 0.17f;
param_176 = 0.05f;
let _e638 = hsLimb_f((&param_173), (&param_174), (&param_175), (&param_176));
let _e639 = (*q_4);
param_177 = _e639;
param_178 = vec4<f32>(-0.36f, -0.55f, -0.2f, -1.04f);
param_179 = 0.05f;
param_180 = 0.036f;
let _e640 = hsLimb_f((&param_177), (&param_178), (&param_179), (&param_180));
let _e642 = min(min(min(min(_e621, _e623), min(_e626, _e628)), min(_e632, _e634)), min(_e638, _e640));
param_181 = min(min(_e613, _e615), _e618);
param_182 = _e642;
param_183 = 0.05f;
let _e643 = smin_f((&param_181), (&param_182), (&param_183));
let _e645 = (*q_4)[0u];
let _e649 = (*q_4)[1u];
let _e650 = vec2<f32>(abs((_e645 - 0.76f)), _e649);
param_184 = _e650;
param_185 = vec4<f32>(0.02f, 0.86f, 0.28f, 1.2f);
param_186 = 0.035f;
param_187 = 0.03f;
let _e651 = hsLimb_f((&param_184), (&param_185), (&param_186), (&param_187));
param_188 = _e650;
param_189 = vec4<f32>(0.28f, 1.2f, 0.2f, 1.66f);
param_190 = 0.03f;
param_191 = 0.012f;
let _e652 = hsLimb_f((&param_188), (&param_189), (&param_190), (&param_191));
param_192 = _e650;
param_193 = vec4<f32>(0.15f, 1.03f, 0.06f, 1.3f);
param_194 = 0.026f;
param_195 = 0.01f;
let _e654 = hsLimb_f((&param_192), (&param_193), (&param_194), (&param_195));
param_196 = _e650;
param_197 = vec4<f32>(0.28f, 1.22f, 0.5f, 1.48f);
param_198 = 0.026f;
param_199 = 0.01f;
let _e655 = hsLimb_f((&param_196), (&param_197), (&param_198), (&param_199));
hsD = min(_e643, min(min(_e651, _e652), min(_e654, _e655)));
let _e659 = (*q_4)[0u];
let _e663 = clamp(floor(((_e659 * 2.7777777f) + 0.5f)), -1f, 1f);
let _e664 = (*q_4);
param_200 = (_e664 - vec2<f32>((_e663 * 0.36f), (0.05f + (0.02f * _e663))));
param_201 = 0.165f;
let _e670 = hsFlower_f((&param_200), (&param_201));
let _e671 = (*q_4);
n = (mat2x2<f32>(vec2<f32>(0.49f, 0.87f), vec2<f32>(0.87f, -0.49f)) * (_e671 - vec2<f32>(0.48f, 0.2f)));
let _e674 = (*q_4)[0u];
let _e680 = (*q_4)[1u];
let _e682 = (*q_4)[0u];
let _e688 = (*q_4)[0u];
let _e693 = n[0u];
let _e701 = n[1u];
let _e706 = n[0u];
let _e712 = (*q_4);
param_202 = _e670;
param_203 = 0.03f;
let _e716 = (*s_4);
param_204 = _e716;
let _e717 = hsCut_f((&param_202), (&param_203), (&param_204));
param_205 = min(max((length(vec2<f32>(((_e674 - (floor((_e674 / 0.1f)) * 0.1f)) - 0.05f), ((_e680 + 0.18f) - (0.03f * _e682)))) - 0.027f), (abs(_e688) - 0.5f)), max(((abs(((_e693 - (floor((_e693 / 0.11f)) * 0.11f)) - 0.055f)) + (abs(_e701) * 0.6f)) - 0.036f), (abs((_e706 - 0.28f)) - 0.26f)));
param_206 = 0.024f;
let _e718 = (*s_4);
param_207 = _e718;
let _e719 = hsCut_f((&param_205), (&param_206), (&param_207));
param_208 = (length((_e712 - vec2<f32>(0.87f, 0.79f))) - 0.026f);
param_209 = 0.026f;
let _e721 = (*s_4);
param_210 = _e721;
let _e722 = hsCut_f((&param_208), (&param_209), (&param_210));
hsHole = max(max(_e717, _e719), _e722);
let _e726 = (*s_4);
param_211 = (-0.035f - _e643);
param_212 = ((_e726 * 0.7f) + 0.008f);
let _e729 = hsIn_f((&param_211), (&param_212));
param_213 = (abs((_e670 - 0.02f)) - 0.012f);
let _e733 = (*s_4);
param_214 = _e733;
let _e734 = hsIn_f((&param_213), (&param_214));
hsInk = max(_e729, _e734);
param_215 = (_e642 + 0.02f);
param_216 = 0.06f;
let _e737 = hsIn_f((&param_215), (&param_216));
hsTone = _e737;
return;
}
fn hsBoat_f(q_5: ptr<function, vec2<f32>>, s_5: ptr<function, f32>) {
var param_217: vec2<f32>;
var param_218: vec4<f32>;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: vec4<f32>;
var param_223: f32;
var param_224: f32;
var c_9: vec2<f32>;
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
let _e533 = (*q_5)[0u];
let _e534 = (*q_5)[0u];
let _e535 = (_e533 * _e534);
let _e536 = (*q_5)[0u];
let _e537 = abs(_e536);
let _e538 = (0.2f * _e535);
let _e542 = ((0.02f + _e538) + ((0.14f * _e535) * _e535));
let _e546 = ((-0.2f + _e538) + ((0.3f * _e535) * _e535));
let _e548 = (*q_5)[1u];
let _e550 = (*q_5)[1u];
let _e556 = (*q_5)[1u];
let _e557 = vec2<f32>(_e537, _e556);
param_217 = _e557;
param_218 = vec4<f32>(0.95f, 0.3f, 1.13f, 0.6f);
param_219 = 0.055f;
param_220 = 0.045f;
let _e558 = hsLimb_f((&param_217), (&param_218), (&param_219), (&param_220));
param_221 = _e557;
param_222 = vec4<f32>(1.13f, 0.6f, 1.06f, 0.84f);
param_223 = 0.045f;
param_224 = 0.035f;
let _e559 = hsLimb_f((&param_221), (&param_222), (&param_223), (&param_224));
let _e569 = (*q_5)[0u];
let _e571 = (*q_5)[1u];
c_9 = vec2<f32>((_e569 + 0.12f), (_e571 - 0.05f));
let _e575 = c_9[0u];
let _e577 = c_9[0u];
let _e579 = (0.34f - ((0.55f * _e575) * _e577));
let _e581 = c_9[1u];
let _e585 = c_9[0u];
let _e589 = c_9[0u];
let _e592 = c_9[1u];
let _e594 = c_9[1u];
let _e598 = min(max((abs((_e581 - _e579)) - 0.05f), (abs(_e585) - 0.52f)), max((abs(_e589) - 0.42f), max((_e592 - _e579), -(_e594))));
let _e601 = given.uTime;
let _e606 = (*q_5)[0u];
let _e607 = (*q_5)[1u];
let _e609 = (_e606 + (_e607 * (0.5f + (0.1f * sin((_e601 * 0.8f))))));
let _e613 = clamp(floor(((_e609 * 9f) + 8f)), 0f, 15f);
let _e617 = given.uBands[i32(_e613)];
let _e618 = (0.3f * _e617);
let _e626 = (*q_5)[1u];
let _e634 = (*q_5)[1u];
let _e636 = (*q_5)[1u];
let _e641 = min(min(min(min(max((max((_e548 - _e542), (_e546 - _e550)) * 0.85f), (_e537 - 1.02f)), (min(_e558, _e559) * 0.9f)), (abs((length((_e557 - vec2<f32>(0.96f, 0.83f))) - 0.1f)) - 0.03f)), _e598), (max(((abs((_e609 - ((_e613 + -7.5f) * 0.11111111f))) - 0.011f) - (0.02f * (1f - smoothstep(0.12f, 0.17f, abs(((_e626 + (0.36f + _e618)) - 0.02f)))))), max(_e634, ((-0.36f - _e618) - _e636))) * 0.85f));
hsD = _e641;
let _e642 = (*q_5)[1u];
let _e646 = ((_e642 - _e546) / max((_e542 - _e546), 0.02f));
let _e647 = (*q_5)[0u];
let _e662 = (*q_5)[0u];
let _e663 = (_e662 + 0.07f);
let _e676 = c_9[0u];
let _e677 = (_e676 + 0.07f);
let _e685 = c_9[1u];
let _e689 = c_9[0u];
let _e690 = (_e689 + 0.07f);
let _e700 = c_9[0u];
param_225 = min(max((((abs(((_e647 - (floor((_e647 / 0.14f)) * 0.14f)) - 0.07f)) * 0.9f) + (abs((_e646 - 0.62f)) * 0.13f)) - 0.04f), (_e537 - 0.86f)), max(max((abs(((_e677 - (floor((_e677 / 0.14f)) * 0.14f)) - 0.07f)) - 0.045f), ((abs((_e685 - 0.14f)) - 0.075f) + (0.3f * abs(((_e690 - (floor((_e690 / 0.14f)) * 0.14f)) - 0.07f))))), (abs(_e700) - 0.35f)));
param_226 = 0.035f;
let _e705 = (*s_5);
param_227 = _e705;
let _e706 = hsCut_f((&param_225), (&param_226), (&param_227));
param_228 = max((length(vec2<f32>(((_e663 - (floor((_e663 / 0.07f)) * 0.07f)) - 0.035f), ((_e646 - 0.22f) * 0.16f))) - 0.016f), (_e537 - 0.8f));
param_229 = 0.016f;
let _e707 = (*s_5);
param_230 = _e707;
let _e708 = hsCut_f((&param_228), (&param_229), (&param_230));
hsHole = max(_e706, _e708);
let _e712 = (*s_5);
param_231 = (-0.02f - _e641);
param_232 = ((_e712 * 0.7f) + 0.006f);
let _e715 = hsIn_f((&param_231), (&param_232));
param_233 = ((abs((_e646 - 0.4f)) * 0.2f) - 0.006f);
let _e720 = (*s_5);
param_234 = _e720;
let _e721 = hsIn_f((&param_233), (&param_234));
hsInk = max(_e715, (_e721 * step(_e537, 0.9f)));
param_235 = _e598;
let _e725 = (*s_5);
param_236 = _e725;
let _e726 = hsIn_f((&param_235), (&param_236));
hsTone = _e726;
return;
}
fn hsCloud_f(q_6: ptr<function, vec2<f32>>, s_6: ptr<function, f32>) {
var near: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var phi_5754_: f32;
var phi_5753_: f32;
var phi_5752_: i32;
var phi_5757_: f32;
var phi_5756_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e522 = (*q_6)[0u];
near = vec2<f32>(0f, 0f);
phi_5754_ = 0.1f;
phi_5753_ = 9f;
phi_5752_ = -1i;
loop {
let _e528 = phi_5754_;
let _e530 = phi_5753_;
let _e532 = phi_5752_;
local_2 = _e530;
local_3 = _e528;
local_4 = _e528;
local_5 = _e530;
if (_e532 <= 1i) {
let _e536 = clamp((clamp(floor(((_e522 * 6.6666665f) + 0.5f)), -2f, 2f) + f32(_e532)), -2f, 2f);
let _e543 = ((0.098f - (0.015f * abs(_e536))) + (0.012f * sin((_e536 * 5f))));
let _e544 = (*q_6);
let _e551 = (_e544 - vec2<f32>((_e536 * 0.15f), (0.03f * sin(((_e536 * 2.1f) + 1f)))));
let _e553 = (length(_e551) - _e543);
phi_5757_ = _e528;
phi_5756_ = _e530;
if (_e553 < _e530) {
near = _e551;
phi_5757_ = _e543;
phi_5756_ = _e553;
}
let _e556 = phi_5757_;
let _e558 = phi_5756_;
local_6 = _e556;
local_7 = _e558;
continue;
} else {
break;
}
continuing {
let _e623 = local_6;
phi_5754_ = _e623;
let _e626 = local_7;
phi_5753_ = _e626;
phi_5752_ = (_e532 + 1i);
}
}
let _e561 = (*q_6)[1u];
let _e563 = (*q_6)[0u];
let _e569 = (*q_6)[0u];
let _e570 = (*q_6)[0u];
let _e578 = local_2;
hsD = min(_e578, ((abs(((_e561 + 0.06f) + (0.03f * sin((_e563 * 7f))))) - (0.034f * (1f - ((_e569 * _e570) * 3f)))) * 0.8f));
let _e581 = near[1u];
let _e583 = near[0u];
let _e587 = near;
let _e590 = local_3;
let _e598 = local_4;
param_237 = (((abs((fract((((length(_e587) / _e590) * 2.6f) - (atan2(_e581, (_e583 + 0.00001f)) * 0.15915494f))) - 0.5f)) * _e598) * 0.3846154f) - 0.005f);
param_238 = 0.005f;
let _e602 = (*s_6);
param_239 = _e602;
let _e603 = hsCut_f((&param_237), (&param_238), (&param_239));
let _e605 = local_5;
param_240 = (_e605 + 0.02f);
let _e607 = (*s_6);
param_241 = _e607;
let _e608 = hsIn_f((&param_240), (&param_241));
let _e610 = near;
param_242 = (0.018f - length(_e610));
let _e613 = (*s_6);
param_243 = _e613;
let _e614 = hsIn_f((&param_242), (&param_243));
hsHole = ((_e603 * _e608) * _e614);
let _e616 = hsD;
param_244 = (-0.008f - _e616);
let _e619 = (*s_6);
param_245 = _e619;
let _e620 = hsIn_f((&param_244), (&param_245));
hsInk = _e620;
hsTone = 0f;
return;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e510 = (*x);
let _e512 = (clamp(_e510, 0f, 1f) * 15f);
let _e514 = i32(floor(_e512));
let _e517 = given.uBands[_e514];
let _e522 = given.uBands[min((_e514 + 1i), 15i)];
return mix(_e517, _e522, fract(_e512));
}
fn hsHill_f(q_7: ptr<function, vec2<f32>>, s_7: ptr<function, f32>, steep: ptr<function, f32>) {
var c_10: vec2<f32>;
var param_246: vec2<f32>;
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
var phi_5742_: f32;
var phi_5741_: f32;
var phi_5740_: f32;
var phi_5739_: i32;
var phi_5743_: bool;
var phi_5750_: f32;
var phi_5748_: f32;
var phi_5746_: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
let _e527 = (*steep);
let _e528 = max(_e527, 0f);
let _e529 = (*steep);
let _e531 = max(-(_e529), 0f);
let _e533 = (*q_7)[0u];
let _e565 = given.uTime;
let _e572 = (*q_7);
let _e575 = (*q_7)[1u];
c_10 = ((_e572 * vec2<f32>(10.810811f, 29.377203f)) * mix((vec2<f32>(0.8f, 0.8f) + (vec2<f32>(1.3f, 0.9f) * max(_e575, 0f))), vec2<f32>(1f, 1f), vec2(_e531)));
phi_5742_ = 0f;
phi_5741_ = 0f;
phi_5740_ = 9f;
phi_5739_ = 0i;
loop {
let _e583 = phi_5742_;
let _e585 = phi_5741_;
let _e587 = phi_5740_;
let _e589 = phi_5739_;
local_8 = _e587;
local_9 = _e587;
local_10 = _e585;
local_11 = _e587;
local_12 = _e585;
local_13 = _e583;
if (_e589 < 2i) {
let _e592 = c_10[1u];
let _e596 = ((floor(_e592) - 1f) + f32(_e589));
let _e600 = (_e596 - (floor((_e596 / 2f)) * 2f));
let _e602 = c_10[0u];
let _e612 = ((_e602 + (0.5f * _e600)) + (((_e565 * 0.012f) + (0.1f * sin(((_e565 * 0.4f) + _e596)))) * _e531));
let _e615 = c_10[1u];
let _e620 = (length(vec2<f32>((fract(_e612) - 0.5f), ((_e615 - _e596) * 0.3f))) - 0.56f);
if (_e589 == 0i) {
phi_5743_ = (_e620 < 0f);
} else {
phi_5743_ = (_e587 > 8f);
}
let _e625 = phi_5743_;
phi_5750_ = _e583;
phi_5748_ = _e585;
phi_5746_ = _e587;
if _e625 {
param_246 = vec2<f32>(floor(_e612), (_e596 + 3f));
let _e629 = hash21_f((&param_246));
phi_5750_ = _e600;
phi_5748_ = _e629;
phi_5746_ = _e620;
}
let _e631 = phi_5750_;
let _e633 = phi_5748_;
let _e635 = phi_5746_;
local_14 = _e631;
local_15 = _e633;
local_16 = _e635;
continue;
} else {
break;
}
continuing {
let _e699 = local_14;
phi_5742_ = _e699;
let _e702 = local_15;
phi_5741_ = _e702;
let _e705 = local_16;
phi_5740_ = _e705;
phi_5739_ = (_e589 + 1i);
}
}
let _e637 = (*q_7)[1u];
let _e645 = (*q_7)[1u];
hsD = max((((_e637 - mix((((((0.27f * exp(((-(_e533) * _e533) * mix(14f, 22f, _e528)))) * (1f + (0.45f * _e528))) + ((0.15f + (0.32f * _e528)) * exp((((0.34f - _e533) * (_e533 - 0.34f)) * 26f)))) + (0.16f * exp((((-0.33f - _e533) * (_e533 + 0.33f)) * 20f)))) - (0.14f * smoothstep(0.3f, 0.62f, abs(_e533)))), (0.085f + (0.02f * sin(((_e533 * 4f) + (_e565 * 0.3f))))), _e531)) - (0.012f * abs(sin((_e533 * 42f))))) * 0.7f), (-0.1f - _e645));
let _e650 = local_8;
param_247 = ((abs((_e650 + 0.13f)) - 0.045f) * 0.074f);
param_248 = 0.004f;
let _e655 = (*s_7);
param_249 = _e655;
let _e656 = hsCut_f((&param_247), (&param_248), (&param_249));
let _e658 = local_9;
let _e662 = local_10;
param_250 = _e662;
let _e663 = band_f((&param_250));
param_251 = ((abs((_e658 + 0.28f)) - (0.05f * _e663)) * 0.074f);
param_252 = 0.004f;
let _e667 = (*s_7);
param_253 = _e667;
let _e668 = hsCut_f((&param_251), (&param_252), (&param_253));
let _e670 = hsD;
param_254 = (_e670 + 0.015f);
let _e672 = (*s_7);
param_255 = _e672;
let _e673 = hsIn_f((&param_254), (&param_255));
hsHole = (max(_e656, _e668) * _e673);
let _e675 = hsD;
param_256 = (-0.008f - _e675);
let _e678 = (*s_7);
param_257 = _e678;
let _e679 = hsIn_f((&param_256), (&param_257));
let _e681 = local_11;
let _e684 = (*s_7);
param_258 = (abs(_e681) - 0.05f);
param_259 = ((_e684 * 8f) + 0.02f);
let _e687 = hsIn_f((&param_258), (&param_259));
hsInk = max(_e679, _e687);
let _e690 = local_12;
let _e694 = local_13;
hsTone = clamp((_e694 + (0.7f * (_e690 - 0.5f))), 0f, 1f);
return;
}
fn hsTree_f(q_8: ptr<function, vec2<f32>>, s_8: ptr<function, f32>, bloom: ptr<function, f32>) {
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var v_2: vec2<f32>;
var param_269: vec2<f32>;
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
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var phi_5735_: i32;
let _e546 = (*q_8)[1u];
let _e550 = (0.028f * sin(((_e546 * 8f) + 0.4f)));
let _e551 = (*q_8)[1u];
let _e552 = max(_e551, 0f);
let _e557 = (0.03f + (0.08f * exp((_e552 * -15f))));
let _e559 = (*q_8)[0u];
let _e563 = (*q_8)[1u];
let _e565 = (*q_8)[1u];
let _e568 = max((abs((_e559 - _e550)) - _e557), max(-(_e563), (_e565 - 0.36f)));
let _e569 = (_e568 * 0.85f);
let _e570 = (*q_8)[1u];
let _e572 = (*q_8)[0u];
let _e581 = (*q_8)[0u];
param_260 = max(((abs((fract(((_e570 * 17f) + ((_e572 - _e550) * 9f))) - 0.5f)) * 0.05882353f) - 0.006f), (abs((_e581 - _e550)) - (_e557 * 0.5f)));
param_261 = 0.006f;
let _e587 = (*s_8);
param_262 = _e587;
let _e588 = hsCut_f((&param_260), (&param_261), (&param_262));
let _e589 = (*q_8)[1u];
param_263 = (_e589 - 0.28f);
param_264 = 0.01f;
let _e591 = hsIn_f((&param_263), (&param_264));
let _e593 = (*q_8)[1u];
param_265 = (0.03f - _e593);
param_266 = 0.01f;
let _e595 = hsIn_f((&param_265), (&param_266));
hsHole = ((_e588 * _e591) * _e595);
param_267 = ((_e568 * -0.85f) - 0.008f);
let _e599 = (*s_8);
param_268 = _e599;
let _e600 = hsIn_f((&param_267), (&param_268));
hsInk = _e600;
hsTone = 0.6f;
let _e601 = (*q_8);
let _e603 = (*bloom);
let _e606 = ((_e601 - vec2<f32>(0.012f, 0.36f)) * (1f - (0.24f * _e603)));
v_2 = _e606;
let _e607 = length(_e606);
let _e610 = (1f + (0.45f * min(_e607, 0.7f)));
hsD = min(_e569, (_e607 - 0.05f));
let _e614 = v_2[0u];
let _e616 = v_2[1u];
let _e622 = given.uTravel;
phi_5735_ = 0i;
loop {
let _e630 = phi_5735_;
if (_e630 < 2i) {
let _e632 = f32(_e630);
let _e634 = (((atan2(_e614, (_e616 + 0.00001f)) * _e610) + ((0.05f * _e607) * sin(((_e622 * 0.6f) + (5f * _e607))))) + (0.21f * _e632));
let _e639 = clamp(floor(((_e634 * 2.3809524f) + 0.5f)), (-5f + _e632), 5f);
let _e643 = (((_e634 - (_e639 * 0.42f)) * _e607) / _e610);
let _e645 = ((_e639 * 2f) - _e632);
let _e654 = ((mix(0.4f, 0.5f, _e632) + (0.03f * sin(((_e645 * 2.3f) + 1f)))) - ((0.0016f * _e645) * _e645));
let _e655 = abs(_e643);
let _e660 = (_e607 - _e654);
let _e664 = (*bloom);
let _e674 = (((((0.2352f * _e607) / _e610) * (1f + (0.86f * min(_e664, 0f)))) * sqrt(clamp(((_e654 - _e607) * 5f), 0f, 1f))) + 0.001f);
let _e675 = (_e655 / _e674);
let _e677 = select(0f, 0.5f, (_e643 > 0f));
let _e681 = (((_e607 - (0.75f * _e655)) * 19.230768f) + _e677);
let _e684 = (fract(_e681) - 0.5f);
param_269 = vec2<f32>(((_e645 * 2f) + _e677), (floor(_e681) + 9f));
let _e689 = hash21_f((&param_269));
let _e690 = abs(_e684);
let _e695 = (_e690 - ((1.2f * sqrt(_e675)) * (1f - _e675)));
let _e698 = max((_e695 * 0.039f), _e660);
let _e707 = (*bloom);
let _e713 = (((max((length(vec2<f32>((_e684 * 0.052f), ((_e675 - 0.55f) * _e674))) - 0.024f), _e660) + 0.03f) - (0.03f * clamp((_e707 * 2f), 0f, 1f))) + step(_e689, 0.4f));
let _e715 = min(max((_e655 - mix(0.01f, 0.0025f, clamp((_e607 / _e654), 0f, 1f))), _e660), min(_e698, _e713));
let _e722 = given.uKeys;
param_270 = max((((_e690 * 0.052f) - (0.0032f * clamp((_e674 * 40f), 0f, 1f))) - ((0.009f * _e722) * step(0.72f, _e689))), ((abs((_e675 - 0.42f)) - 0.28f) * _e674));
param_271 = 0.0032f;
let _e732 = (*s_8);
param_272 = _e732;
let _e733 = hsCut_f((&param_270), (&param_271), (&param_272));
param_273 = (0.1f - _e607);
param_274 = 0.02f;
let _e735 = hsIn_f((&param_273), (&param_274));
let _e737 = -(_e713);
param_275 = _e737;
let _e738 = (*s_8);
param_276 = _e738;
let _e739 = hsIn_f((&param_275), (&param_276));
param_277 = (abs((_e713 + 0.012f)) - 0.0028f);
param_278 = 0.0028f;
let _e744 = (*s_8);
param_279 = _e744;
let _e745 = hsCut_f((&param_277), (&param_278), (&param_279));
let _e746 = (*bloom);
param_280 = _e715;
let _e751 = (*s_8);
param_281 = _e751;
let _e752 = hsIn_f((&param_280), (&param_281));
let _e753 = hsHole;
param_282 = abs(_e569);
param_283 = 0.01f;
let _e755 = hsIn_f((&param_282), (&param_283));
let _e756 = (*q_8)[1u];
hsHole = mix(_e753, (max(((_e733 * _e735) * _e739), (_e745 * clamp((_e746 * 2f), 0f, 1f))) * (1f - (_e755 * step(_e756, 0.34f)))), _e752);
let _e762 = hsInk;
param_284 = (_e655 - 0.006f);
let _e764 = (*s_8);
param_285 = _e764;
let _e765 = hsIn_f((&param_284), (&param_285));
let _e768 = (*s_8);
param_286 = (abs(_e698) - 0.0012f);
param_287 = (_e768 + 0.001f);
let _e770 = hsIn_f((&param_286), (&param_287));
param_288 = _e737;
let _e772 = (*s_8);
param_289 = _e772;
let _e773 = hsIn_f((&param_288), (&param_289));
hsInk = mix(_e762, max(_e765, ((0.75f * _e770) * _e773)), _e752);
let _e777 = hsTone;
param_290 = _e713;
let _e778 = (*s_8);
param_291 = _e778;
let _e779 = hsIn_f((&param_290), (&param_291));
hsTone = mix(_e777, max(_e779, (0.5f + (0.5f * sin((_e645 * 2.6f))))), _e752);
let _e786 = hsD;
hsD = min(_e786, _e715);
continue;
} else {
break;
}
continuing {
phi_5735_ = (_e630 + 1i);
}
}
return;
}
fn hsLook_f(w: ptr<function, i32>, q_9: ptr<function, vec2<f32>>, s_9: ptr<function, f32>) -> bool {
var param_292: vec2<f32>;
var param_293: f32;
var param_294: f32;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: f32;
var param_298: vec2<f32>;
var param_299: f32;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: vec2<f32>;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: vec2<f32>;
var param_308: f32;
var phi_2654_: bool;
let _e530 = (*w);
let _e532 = table_0[_e530];
let _e533 = (*q_9);
let _e534 = (*s_9);
let _e539 = any(((_e533 + vec2(_e534)) < _e532.xy));
phi_2654_ = _e539;
if !(_e539) {
let _e541 = (*q_9);
let _e542 = (*s_9);
phi_2654_ = any(((_e541 - vec2(_e542)) > _e532.zw));
}
let _e549 = phi_2654_;
if _e549 {
return false;
}
let _e550 = (*w);
if (_e550 == 0i) {
let _e552 = (*q_9);
param_292 = _e552;
let _e553 = (*s_9);
param_293 = _e553;
let _e556 = given.uOwn[1i];
param_294 = _e556;
hsTree_f((&param_292), (&param_293), (&param_294));
} else {
let _e557 = (*w);
if (_e557 == 1i) {
let _e559 = (*q_9);
param_295 = _e559;
let _e560 = (*s_9);
param_296 = _e560;
let _e563 = given.uOwn[5i];
param_297 = _e563;
hsHill_f((&param_295), (&param_296), (&param_297));
} else {
let _e564 = (*w);
if (_e564 == 2i) {
let _e566 = (*q_9);
param_298 = _e566;
let _e567 = (*s_9);
param_299 = _e567;
hsCloud_f((&param_298), (&param_299));
} else {
let _e568 = (*w);
if (_e568 == 3i) {
let _e570 = (*q_9);
param_300 = _e570;
let _e571 = (*s_9);
param_301 = _e571;
hsBoat_f((&param_300), (&param_301));
} else {
let _e572 = (*w);
if (_e572 == 4i) {
let _e574 = (*q_9);
param_302 = _e574;
let _e575 = (*s_9);
param_303 = _e575;
hsDeer_f((&param_302), (&param_303));
} else {
let _e576 = (*w);
if (_e576 == 5i) {
let _e578 = (*q_9);
param_304 = _e578;
let _e579 = (*s_9);
param_305 = _e579;
let _e580 = hsBeat;
param_306 = _e580;
hsHeron_f((&param_304), (&param_305), (&param_306));
} else {
let _e581 = (*q_9);
param_307 = _e581;
let _e582 = (*s_9);
param_308 = _e582;
hsFish_f((&param_307), (&param_308));
}
}
}
}
}
}
return true;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e510 = (*a_1);
let _e511 = cos(_e510);
let _e512 = (*a_1);
let _e513 = sin(_e512);
return mat2x2<f32>(vec2<f32>(_e511, -(_e513)), vec2<f32>(_e513, _e511));
}
fn hsRod_f(v_3: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, sag: ptr<function, f32>) -> f32 {
let _e513 = (*v_3)[1u];
let _e515 = (*b_1)[1u];
let _e517 = clamp((_e513 / _e515), 0f, 1f);
let _e519 = (*v_3)[0u];
let _e521 = (*b_1)[0u];
let _e524 = (*sag);
let _e532 = (*v_3)[1u];
let _e533 = (*b_1)[1u];
let _e534 = (*v_3)[1u];
return max((abs(((_e519 - (_e521 * _e517)) - (((_e524 * 4f) * _e517) * (1f - _e517)))) - 0.0026f), max(_e532, (_e533 - _e534)));
}
fn hsPut_f(w_1: ptr<function, i32>, m: ptr<function, i32>, p_9: ptr<function, vec2<f32>>, a_2: ptr<function, vec4<f32>>, h_1: ptr<function, f32>, there: ptr<function, f32>, b_2: ptr<function, vec4<f32>>) {
var param_309: vec2<f32>;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: i32;
var param_318: vec2<f32>;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var phi_5758_: f32;
var phi_5759_: f32;
var phi_5761_: f32;
var phi_5765_: f32;
let _e535 = given.uVar;
let _e536 = (_e535 < 0.5f);
let _e537 = (*w_1);
let _e539 = table_1[_e537];
let _e541 = hsPr[_e539];
let _e542 = hsPx;
let _e544 = (*h_1);
let _e547 = hsSharp;
let _e549 = !(_e536);
phi_5761_ = (((_e542 * 1.2f) + (0.11f * _e544)) * _e547);
if _e549 {
let _e550 = (*b_2);
(*a_2) = _e550;
(*there) = 1f;
(*h_1) = 0f;
let _e551 = (*m);
if (_e551 == 1i) {
let _e553 = (*p_9);
let _e554 = hsLamp;
let _e559 = hsSway;
let _e561 = (*a_2);
let _e563 = (_e561.xy + ((((_e553 - _e554) * mix(0.09f, 0.035f, _e541)) + vec2<f32>(0f, -0.012f)) + _e559));
(*a_2)[0u] = _e563.x;
(*a_2)[1u] = _e563.y;
(*h_1) = 0.04f;
}
let _e568 = (*m);
if (_e568 == 1i) {
let _e571 = hsSharp;
phi_5759_ = (mix(0.02f, 0.005f, _e541) * _e571);
} else {
let _e573 = (*m);
if (_e573 == 3i) {
let _e575 = hsSharp;
phi_5758_ = (0.004f * _e575);
} else {
let _e577 = hsPx;
phi_5758_ = (_e577 * 1.2f);
}
let _e580 = phi_5758_;
phi_5759_ = _e580;
}
let _e582 = phi_5759_;
phi_5761_ = _e582;
}
let _e584 = phi_5761_;
let _e585 = (*w_1);
if (_e585 > 3i) {
let _e587 = hsThere;
let _e588 = (*there);
(*there) = (_e588 * _e587);
}
let _e590 = hsFade;
let _e591 = (*there);
(*there) = (_e591 * _e590);
let _e594 = (*a_2)[2u];
let _e595 = (*there);
if ((_e595 * _e594) < 0.001f) {
return;
}
let _e598 = (*p_9);
let _e599 = (*a_2);
let _e602 = (*h_1);
let _e605 = hsSway;
let _e606 = (*h_1);
let _e609 = (((_e598 - _e599.xy) * (1f - _e602)) - ((_e605 * _e606) * 2.5f));
let _e610 = (*w_1);
let _e612 = (*m);
if ((_e610 > 2i) && (_e612 < 3i)) {
let _e615 = (*w_1);
let _e620 = (*w_1);
param_309 = _e609;
param_310 = select(vec2<f32>(0.03f, -0.46f), vec2<f32>(-0.2f, -0.5f), vec2(((_e615 == 4i) && _e549)));
param_311 = select(0.004f, -0.05f, (_e620 == 4i));
let _e623 = hsRod_f((&param_309), (&param_310), (&param_311));
if _e536 {
let _e624 = (*there);
param_312 = _e623;
param_313 = _e584;
let _e626 = hsIn_f((&param_312), (&param_313));
let _e632 = hsThrough;
hsThrough = (_e632 * (1f - (((0.6f * _e624) * _e626) * min(1f, (0.004f / _e584)))));
} else {
let _e634 = (*m);
if (_e634 == 2i) {
let _e636 = hsCol;
let _e637 = hsGlow;
param_314 = _e623;
param_315 = _e584;
let _e640 = hsIn_f((&param_314), (&param_315));
let _e641 = (*there);
hsCol = mix(_e636, ((vec3<f32>(0.3f, 0.13f, 0.04f) * _e637) + vec3<f32>(0.006f, 0.006f, 0.006f)), vec3((_e640 * _e641)));
}
}
}
let _e645 = (_e584 / _e594);
let _e647 = (*a_2)[3u];
param_316 = _e647;
let _e648 = rot_f((&param_316));
let _e652 = (*w_1);
param_317 = _e652;
param_318 = ((_e648 * _e609) / vec2(_e594));
param_319 = _e645;
let _e653 = hsLook_f((&param_317), (&param_318), (&param_319));
if !(_e653) {
return;
}
let _e655 = hsD;
param_320 = _e655;
param_321 = _e645;
let _e656 = hsIn_f((&param_320), (&param_321));
let _e657 = (*there);
let _e658 = (_e656 * _e657);
let _e659 = (2i * _e539);
let _e661 = table_2[_e659];
let _e664 = table_2[(_e659 + 1i)];
let _e665 = hsTone;
let _e670 = given.uKind[_e539];
let _e672 = hsTone;
let _e677 = mix(mix(_e661, _e664, vec3(_e665)), (_e670 * _e670), vec3((0.3f * (1f - (0.6f * _e672)))));
if _e536 {
let _e681 = hsClear;
let _e683 = (*w_1);
if (_e683 == 0i) {
let _e687 = given.uOwn[1i];
phi_5765_ = (0.6f + (0.6f * max(_e687, 0f)));
} else {
phi_5765_ = 1f;
}
let _e692 = phi_5765_;
let _e696 = hsInk;
let _e705 = given.uHigh;
let _e709 = hsHole;
let _e717 = hsThrough;
hsThrough = (_e717 * mix(vec3<f32>(1f, 1f, 1f), mix((mix(vec3<f32>(0.03f, 0.012f, 0.006f), _e677, vec3(((clamp(((_e541 * 1.25f) - 0.2f), 0f, 1f) * _e681) * _e692))) * (1f - ((0.92f * _e696) * clamp(((2f * _e541) - 0.6f), 0f, 1f)))), vec3((1f + (0.35f * _e705))), vec3(_e709)), vec3((_e658 * mix(0.3f, 1f, smoothstep(0f, 0.75f, _e541))))));
} else {
let _e719 = (*m);
if (_e719 == 1i) {
let _e721 = hsHole;
let _e726 = hsCol;
hsCol = (_e726 * (1f - ((0.68f - (0.4f * _e721)) * _e658)));
} else {
let _e728 = (*m);
if (_e728 == 3i) {
let _e730 = hsSheet;
let _e736 = hsClear;
let _e738 = hsClear;
let _e741 = hsInk;
let _e745 = hsCol;
let _e746 = hsHole;
hsCol = mix(_e745, (vec3<f32>(0.006f, 0.003f, 0.002f) + ((((((_e677 * _e730) * (0.04f + ((0.9f * _e541) * _e541))) * _e736) * _e738) * 1.4f) * (1f - _e741))), vec3((_e658 * (1f - (0.85f * _e746)))));
} else {
let _e752 = hsClear;
let _e754 = (_e677 * (_e752 * 1.3888888f));
let _e757 = hsSheet;
let _e759 = hsGlow;
let _e766 = hsInk;
let _e770 = hsSkin;
let _e775 = hsGlow;
let _e778 = hsD;
let _e779 = hsPx;
let _e784 = hsPx;
param_322 = (abs((_e778 + ((1.6f * _e779) / _e594))) - ((0.8f * _e784) / _e594));
param_323 = _e645;
let _e788 = hsIn_f((&param_322), (&param_323));
let _e792 = hsClear;
let _e795 = hsCol;
let _e796 = hsHole;
hsCol = mix(_e795, (((((((_e754 * _e754) * 1.6f) * ((_e757 * 0.3f) + vec3((_e759 * (0.06f + (1.4f * _e541)))))) * (1f - (0.95f * _e766))) * (0.55f + (0.9f * _e770))) + vec3<f32>(0.005f, 0.003f, 0.002f)) + (((((vec3<f32>(0.9f, 0.5f, 0.16f) * _e775) * 0.3f) * _e788) * (0.4f + _e541)) * _e792)), vec3((_e658 * (1f - (0.92f * _e796)))));
}
}
}
return;
}
fn hsX_f(tall: ptr<function, f32>, wide: ptr<function, f32>) -> f32 {
let _e511 = (*tall);
let _e512 = (*wide);
let _e513 = hsWide;
return mix(_e511, _e512, _e513);
}
fn hsPlay_f(p_10: ptr<function, vec2<f32>>) {
var param_324: f32;
var param_325: f32;
var b_3: vec4<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: i32;
var param_333: i32;
var param_334: vec2<f32>;
var param_335: vec4<f32>;
var param_336: f32;
var param_337: f32;
var param_338: vec4<f32>;
var param_339: f32;
var param_340: f32;
var param_341: i32;
var param_342: i32;
var param_343: vec2<f32>;
var param_344: vec4<f32>;
var param_345: f32;
var param_346: f32;
var param_347: vec4<f32>;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: i32;
var param_353: i32;
var param_354: vec2<f32>;
var param_355: vec4<f32>;
var param_356: f32;
var param_357: f32;
var param_358: vec4<f32>;
var param_359: f32;
var param_360: f32;
var param_361: i32;
var param_362: i32;
var param_363: vec2<f32>;
var param_364: vec4<f32>;
var param_365: f32;
var param_366: f32;
var param_367: vec4<f32>;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: i32;
var param_373: i32;
var param_374: vec2<f32>;
var param_375: vec4<f32>;
var param_376: f32;
var param_377: f32;
var param_378: vec4<f32>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: i32;
var param_384: i32;
var param_385: vec2<f32>;
var param_386: vec4<f32>;
var param_387: f32;
var param_388: f32;
var param_389: vec4<f32>;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: i32;
var param_401: i32;
var param_402: vec2<f32>;
var param_403: vec4<f32>;
var param_404: f32;
var param_405: f32;
var param_406: vec4<f32>;
var param_407: f32;
var param_408: f32;
var param_409: i32;
var param_410: i32;
var param_411: vec2<f32>;
var param_412: vec4<f32>;
var param_413: f32;
var param_414: f32;
var param_415: vec4<f32>;
var a_3: vec4<f32>;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: i32;
var param_423: i32;
var param_424: vec2<f32>;
var param_425: vec4<f32>;
var param_426: f32;
var param_427: f32;
var param_428: vec4<f32>;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: i32;
var param_434: i32;
var param_435: vec2<f32>;
var param_436: vec4<f32>;
var param_437: f32;
var param_438: f32;
var param_439: vec4<f32>;
var param_440: i32;
var param_441: i32;
var param_442: vec2<f32>;
var param_443: vec4<f32>;
var param_444: f32;
var param_445: f32;
var param_446: vec4<f32>;
var param_447: f32;
var param_448: f32;
var param_449: i32;
var param_450: i32;
var param_451: vec2<f32>;
var param_452: vec4<f32>;
var param_453: f32;
var param_454: f32;
var param_455: vec4<f32>;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: i32;
var param_461: i32;
var param_462: vec2<f32>;
var param_463: vec4<f32>;
var param_464: f32;
var param_465: f32;
var param_466: vec4<f32>;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: i32;
var param_474: i32;
var param_475: vec2<f32>;
var param_476: vec4<f32>;
var param_477: f32;
var param_478: f32;
var param_479: vec4<f32>;
var phi_5766_: i32;
var phi_5767_: i32;
var phi_5768_: i32;
let _e670 = given.uOwn[5i];
let _e673 = given.uOwn[3i];
let _e674 = max(_e673, 0f);
let _e676 = (1f + (0.5f * _e674));
let _e678 = given.uLoop;
let _e680 = sin((6.2831855f * _e678));
let _e681 = hsBack;
let _e683 = hsPr[3i];
let _e685 = (_e681 * (1f - _e683));
let _e688 = given.uOwn[6i];
let _e690 = max(-(_e688), 0f);
let _e691 = (1f - _e690);
hsFade = _e691;
param_324 = 0.08f;
param_325 = 0.13f;
let _e692 = hsX_f((&param_324), (&param_325));
let _e695 = given.uTime;
let _e697 = sin((_e695 * 0.31f));
let _e702 = (vec2<f32>(_e692, 0.25f) + (vec2<f32>(_e697, cos((_e695 * 0.27f))) * 0.012f));
param_326 = 0.1f;
param_327 = 0.4f;
let _e703 = hsX_f((&param_326), (&param_327));
let _e704 = hsPr[3i];
param_328 = 0.15f;
param_329 = 0.24f;
let _e707 = hsX_f((&param_328), (&param_329));
let _e709 = hsPr[3i];
b_3 = vec4<f32>(_e703, (0.08f + (0.12f * _e704)), (_e707 * _e676), ((0.16f - (0.26f * _e709)) + (0.03f * _e697)));
let _e715 = (_e702 + vec2<f32>(-0.16f, -0.18f));
param_330 = 0.07f;
param_331 = 0.11f;
let _e716 = hsX_f((&param_330), (&param_331));
param_332 = 5i;
param_333 = 1i;
let _e721 = (*p_10);
param_334 = _e721;
param_335 = vec4<f32>(_e715.x, _e715.y, (_e716 * _e676), -0.22f);
param_336 = _e685;
param_337 = 1f;
let _e722 = b_3;
param_338 = _e722;
hsPut_f((&param_332), (&param_333), (&param_334), (&param_335), (&param_336), (&param_337), (&param_338));
param_339 = 0.13f;
param_340 = 0.2f;
let _e723 = hsX_f((&param_339), (&param_340));
param_341 = 5i;
param_342 = 2i;
let _e728 = (*p_10);
param_343 = _e728;
param_344 = vec4<f32>(_e702.x, _e702.y, (_e723 * _e676), -0.16f);
param_345 = _e685;
param_346 = 1f;
let _e729 = b_3;
param_347 = _e729;
hsPut_f((&param_341), (&param_342), (&param_343), (&param_344), (&param_345), (&param_346), (&param_347));
let _e730 = max(_e688, 0f);
let _e731 = (_e730 > 0f);
if _e731 {
phi_5766_ = 0i;
loop {
let _e733 = phi_5766_;
if (_e733 < 3i) {
let _e735 = f32(_e733);
hsFade = _e730;
param_348 = -0.14f;
param_349 = -0.27f;
let _e736 = hsX_f((&param_348), (&param_349));
let _e749 = ((_e702 + vec2<f32>((_e736 * (_e735 + 0.9f)), (0.05f + (0.035f * _e735)))) + vec2((0.01f * sin(((_e695 * 0.3f) + (_e735 * 2f))))));
param_350 = 0.08f;
param_351 = 0.13f;
let _e750 = hsX_f((&param_350), (&param_351));
let _e757 = b_3;
let _e764 = (_e757.xy + vec2<f32>((-0.3f * (_e735 + 1f)), (0.06f + (0.03f * _e735))));
let _e766 = b_3[2u];
let _e771 = b_3[3u];
param_352 = 5i;
param_353 = 2i;
let _e775 = (*p_10);
param_354 = _e775;
param_355 = vec4<f32>(_e749.x, _e749.y, (_e750 * (1f - (0.16f * _e735))), -0.16f);
param_356 = _e685;
param_357 = 1f;
param_358 = vec4<f32>(_e764.x, _e764.y, (_e766 * (0.75f - (0.1f * _e735))), _e771);
hsPut_f((&param_352), (&param_353), (&param_354), (&param_355), (&param_356), (&param_357), (&param_358));
continue;
} else {
break;
}
continuing {
phi_5766_ = (_e733 + 1i);
}
}
}
let _e777 = (_e690 > 0f);
if _e777 {
phi_5767_ = 0i;
loop {
let _e779 = phi_5767_;
if (_e779 < 4i) {
let _e781 = f32(_e779);
hsFade = _e690;
param_359 = 0.6f;
param_360 = 1f;
let _e790 = hsX_f((&param_359), (&param_360));
let _e810 = vec4<f32>((mix(-1.2f, 1.2f, fract((((_e695 * (0.006f + (0.002f * _e781))) + (_e781 * 0.29f)) + 0.34f))) * _e790), ((0.16f - (0.15f * _e781)) + (0.03f * sin(((_e695 * 0.21f) + (_e781 * 2f))))), (0.1f + (0.03f * (_e781 - (floor((_e781 / 2f)) * 2f)))), (0.05f * sin(((_e695 * 0.3f) + _e781))));
param_361 = 7i;
param_362 = 2i;
let _e811 = (*p_10);
param_363 = _e811;
param_364 = _e810;
param_365 = _e685;
param_366 = 1f;
param_367 = _e810;
hsPut_f((&param_361), (&param_362), (&param_363), (&param_364), (&param_365), (&param_366), (&param_367));
continue;
} else {
break;
}
continuing {
phi_5767_ = (_e779 + 1i);
}
}
}
hsFade = (1f - _e730);
let _e814 = hsBack;
let _e816 = hsPr[4i];
let _e818 = (_e814 * (1f - _e816));
param_368 = 0f;
param_369 = 0.27f;
let _e819 = hsX_f((&param_368), (&param_369));
let _e822 = hsPr[4i];
param_370 = 0.16f;
param_371 = 0.25f;
let _e827 = hsX_f((&param_370), (&param_371));
let _e828 = hsPr[4i];
let _e832 = sin((_e695 * 0.43f));
let _e835 = vec4<f32>((_e819 + (0.05f * _e680)), ((-0.2f + (0.06f * _e822)) + (0.36f * _e690)), _e827, ((0.12f - (0.1f * _e828)) + (0.02f * _e832)));
b_3 = _e835;
param_372 = 3i;
param_373 = 1i;
let _e836 = (*p_10);
param_374 = _e836;
param_375 = vec4<f32>(0f, 0f, 0f, 0f);
param_376 = _e818;
param_377 = 0f;
param_378 = _e835;
hsPut_f((&param_372), (&param_373), (&param_374), (&param_375), (&param_376), (&param_377), (&param_378));
param_379 = 0.06f;
param_380 = 0.13f;
let _e837 = hsX_f((&param_379), (&param_380));
param_381 = 0.15f;
param_382 = 0.22f;
let _e846 = hsX_f((&param_381), (&param_382));
param_383 = 3i;
param_384 = 2i;
let _e849 = (*p_10);
param_385 = _e849;
param_386 = vec4<f32>((0.02f + (_e837 * _e680)), ((-0.14f + (0.008f * sin((_e695 * 0.5f)))) + (0.4f * _e690)), _e846, (0.03f * _e832));
param_387 = _e818;
param_388 = 1f;
let _e850 = b_3;
param_389 = _e850;
hsPut_f((&param_383), (&param_384), (&param_385), (&param_386), (&param_387), (&param_388), (&param_389));
hsFade = _e691;
let _e851 = hsBack;
let _e853 = hsPr[2i];
let _e855 = (_e851 * (1f - _e853));
param_390 = 0.4f;
param_391 = 0.94f;
let _e856 = hsX_f((&param_390), (&param_391));
let _e857 = (0.15f * _e670);
param_392 = -0.17f;
param_393 = -0.49f;
let _e861 = hsX_f((&param_392), (&param_393));
param_394 = -0.015f;
param_395 = 0.026f;
let _e862 = hsX_f((&param_394), (&param_395));
let _e867 = ((vec2<f32>(_e856, (-0.275f - _e857)) * _e730) + vec2<f32>(_e861, ((_e862 + _e857) + (_e674 * 0.07f))));
param_396 = -0.08f;
param_397 = -0.31f;
let _e868 = hsX_f((&param_396), (&param_397));
let _e869 = hsPr[2i];
param_398 = 0.12f;
param_399 = 0.17f;
let _e872 = hsX_f((&param_398), (&param_399));
let _e874 = hsPr[2i];
let _e877 = (_e695 * 0.6f);
let _e881 = vec4<f32>(_e868, (-0.14f + (0.14f * _e869)), (_e872 * _e676), ((0.2f - (0.2f * _e874)) + (0.03f * sin(_e877))));
b_3 = _e881;
param_400 = 4i;
param_401 = 1i;
let _e882 = (*p_10);
param_402 = _e882;
param_403 = vec4<f32>(0f, 0f, 0f, 0f);
param_404 = _e855;
param_405 = 0f;
param_406 = _e881;
hsPut_f((&param_400), (&param_401), (&param_402), (&param_403), (&param_404), (&param_405), (&param_406));
param_407 = 0.1f;
param_408 = 0.14f;
let _e883 = hsX_f((&param_407), (&param_408));
param_409 = 4i;
param_410 = 2i;
let _e891 = (*p_10);
param_411 = _e891;
param_412 = vec4<f32>(_e867.x, _e867.y, (_e883 * _e676), (0.025f * sin((_e877 + 2f))));
param_413 = _e855;
param_414 = 1f;
let _e892 = b_3;
param_415 = _e892;
hsPut_f((&param_409), (&param_410), (&param_411), (&param_412), (&param_413), (&param_414), (&param_415));
if _e731 {
phi_5768_ = 0i;
loop {
let _e894 = phi_5768_;
if (_e894 < 3i) {
let _e896 = f32(_e894);
hsFade = _e730;
param_416 = -0.2f;
param_417 = -0.29f;
let _e897 = hsX_f((&param_416), (&param_417));
let _e898 = (_e896 + 1f);
let _e901 = (_e867 + vec2<f32>((_e897 * _e898), 0f));
param_418 = 0.1f;
param_419 = 0.14f;
let _e902 = hsX_f((&param_418), (&param_419));
a_3 = vec4<f32>(_e901.x, _e901.y, ((_e902 * _e676) * (0.92f - (0.13f * (_e896 - (floor((_e896 / 2f)) * 2f))))), (0.025f * sin((_e877 + (4f * _e896)))));
param_420 = 0.1f;
param_421 = 0.14f;
let _e918 = hsX_f((&param_420), (&param_421));
let _e921 = a_3[2u];
let _e925 = a_3[1u];
a_3[1u] = (_e925 - (1.12f * ((_e918 * _e676) - _e921)));
let _e927 = b_3;
let _e932 = (_e927.xy + vec2<f32>((0.36f * _e898), (-0.02f * _e896)));
let _e934 = b_3[2u];
let _e939 = b_3[3u];
param_422 = 4i;
param_423 = 2i;
let _e943 = (*p_10);
param_424 = _e943;
let _e944 = a_3;
param_425 = _e944;
param_426 = _e855;
param_427 = 1f;
param_428 = vec4<f32>(_e932.x, _e932.y, (_e934 * (0.95f - (0.12f * _e896))), _e939);
hsPut_f((&param_422), (&param_423), (&param_424), (&param_425), (&param_426), (&param_427), (&param_428));
continue;
} else {
break;
}
continuing {
phi_5768_ = (_e894 + 1i);
}
}
}
if _e777 {
hsFade = _e690;
param_429 = 0f;
param_430 = -0.16f;
let _e946 = hsX_f((&param_429), (&param_430));
param_431 = 0.24f;
param_432 = 0.36f;
let _e955 = hsX_f((&param_431), (&param_432));
let _e960 = vec4<f32>((_e946 + (0.03f * sin((_e695 * 0.11f)))), (-0.05f + (0.02f * sin((_e695 * 0.17f)))), (_e955 * _e676), (0.05f * sin((_e695 * 0.23f))));
b_3 = _e960;
param_433 = 6i;
param_434 = 1i;
let _e961 = (*p_10);
param_435 = _e961;
param_436 = vec4<f32>(0f, 0f, 0f, 0f);
param_437 = _e855;
param_438 = 0f;
param_439 = _e960;
hsPut_f((&param_433), (&param_434), (&param_435), (&param_436), (&param_437), (&param_438), (&param_439));
param_440 = 6i;
param_441 = 2i;
let _e962 = (*p_10);
param_442 = _e962;
let _e963 = b_3;
param_443 = _e963;
param_444 = _e855;
param_445 = 1f;
param_446 = _e963;
hsPut_f((&param_440), (&param_441), (&param_442), (&param_443), (&param_444), (&param_445), (&param_446));
}
hsFade = _e691;
let _e964 = hsBack;
let _e966 = hsPr[1i];
let _e968 = (_e964 * (1f - _e966));
param_447 = -0.16f;
param_448 = -0.58f;
let _e969 = hsX_f((&param_447), (&param_448));
param_449 = 2i;
param_450 = 3i;
let _e978 = (*p_10);
param_451 = _e978;
param_452 = vec4<f32>(((_e969 + (1.1f * _e730)) + (0.02f * sin((_e695 * 0.05f)))), 0.375f, 1f, 0f);
param_453 = (0.7f * _e968);
param_454 = 1f;
param_455 = vec4<f32>(0f, 0f, 0f, 0f);
hsPut_f((&param_449), (&param_450), (&param_451), (&param_452), (&param_453), (&param_454), (&param_455));
hsFade = 1f;
param_456 = -0.22f;
param_457 = -0.47f;
let _e979 = hsX_f((&param_456), (&param_457));
param_458 = 0.5f;
param_459 = 0.86f;
let _e984 = hsX_f((&param_458), (&param_459));
let _e991 = abs(_e670);
param_460 = 1i;
param_461 = 3i;
let _e997 = (*p_10);
param_462 = _e997;
param_463 = vec4<f32>((_e979 + (1.36f * _e730)), -0.405f, 1f, 0f);
param_464 = (0.5f * _e968);
param_465 = 1f;
param_466 = vec4<f32>(((_e984 * (1f - (1.95f * _e730))) - (0.12f * max(_e670, 0f))), (-0.56f + (0.16f * _e991)), (1.15f + (0.3f * _e991)), 0f);
hsPut_f((&param_460), (&param_461), (&param_462), (&param_463), (&param_464), (&param_465), (&param_466));
param_467 = 0.42f;
param_468 = 0.68f;
let _e998 = hsX_f((&param_467), (&param_468));
param_469 = 0.84f;
param_470 = 1.4f;
let _e999 = hsX_f((&param_469), (&param_470));
let _e1003 = hsSway[0u];
let _e1006 = (*p_10)[1u];
let _e1011 = hsPr[0i];
param_471 = -0.6f;
param_472 = -0.93f;
let _e1014 = hsX_f((&param_471), (&param_472));
let _e1018 = hsSway[0u];
param_473 = 0i;
param_474 = 3i;
let _e1022 = (*p_10);
param_475 = _e1022;
param_476 = vec4<f32>(((_e998 - (_e999 * _e730)) + ((_e1003 * 0.35f) * _e1006)), -0.42f, 1.05f, 0f);
param_477 = (0.12f * (1f - _e1011));
param_478 = 1f;
param_479 = vec4<f32>(((_e1014 * (1f - (2f * _e730))) - (_e1018 * 0.4f)), -0.72f, 1.45f, 0f);
hsPut_f((&param_473), (&param_474), (&param_475), (&param_476), (&param_477), (&param_478), (&param_479));
return;
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e510 = (*n_1);
return fract((sin((_e510 * 127.1f)) * 43758.547f));
}
fn hsBehind_f(p_11: ptr<function, vec2<f32>>) {
var param_480: f32;
var v_4: vec2<f32>;
var param_481: f32;
var param_482: f32;
var param_483: vec3<f32>;
var param_484: f32;
var param_485: vec2<f32>;
var param_486: vec2<f32>;
var param_487: f32;
var param_488: f32;
var param_489: vec2<f32>;
var param_490: f32;
var param_491: f32;
var param_492: vec2<f32>;
var wood_1: vec4<f32>;
var param_493: vec2<f32>;
var param_494: f32;
var param_495: vec3<f32>;
var v_5: vec2<f32>;
var param_496: f32;
var param_497: f32;
var param_498: vec2<f32>;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: vec2<f32>;
var phi_5779_: f32;
var phi_5778_: i32;
var local_17: f32;
var local_18: f32;
let _e536 = hsPower;
let _e537 = hsR;
let _e538 = hsR;
let _e544 = hsFlare;
hsGlow = ((_e536 / pow((1f + ((_e537 * _e538) * 5f)), 1.8f)) * (1f + _e544));
let _e547 = hsGlow;
let _e551 = hsGlow;
let _e554 = (*p_11)[1u];
hsSheet = ((mix(vec3<f32>(0.55f, 0.22f, 0.07f), vec3<f32>(1f, 0.77f, 0.42f), vec3(smoothstep(0f, 0.8f, _e547))) * _e551) + (vec3<f32>(0.016f, 0.034f, 0.055f) * (1f - smoothstep(-0.3f, 0.3f, _e554))));
phi_5779_ = 0f;
phi_5778_ = 0i;
loop {
let _e560 = phi_5779_;
let _e562 = phi_5778_;
local_17 = _e560;
if (_e562 < 2i) {
let _e564 = f32(_e562);
let _e566 = (*p_11)[0u];
let _e569 = ((_e566 * 5.882353f) + (0.37f * _e564));
let _e570 = floor(_e569);
param_480 = ((_e570 + (7f * _e564)) + 3f);
let _e574 = hash11_f((&param_480));
let _e581 = (*p_11)[1u];
let _e587 = given.uTime;
v_4 = vec2<f32>(((((_e569 - _e570) - 0.5f) - (0.3f * (_e574 - 0.5f))) * 0.17f), (((_e581 - mix(-0.14f, -0.21f, _e564)) - (0.06f * _e574)) - (0.004f * sin(((_e587 * 0.3f) + (_e574 * 20f))))));
let _e596 = v_4[0u];
let _e599 = v_4[1u];
let _e600 = v_4[1u];
param_481 = (length(vec2<f32>((_e596 * 1.1f), max(_e599, (_e600 * -0.28f)))) - 0.05f);
param_482 = 0.018f;
let _e606 = hsIn_f((&param_481), (&param_482));
local_18 = max(_e560, (_e606 * mix(0.6f, 1f, _e564)));
continue;
} else {
break;
}
continuing {
let _e788 = local_18;
phi_5779_ = _e788;
phi_5778_ = (_e562 + 1i);
}
}
let _e611 = hsSheet;
param_483 = _e611;
let _e612 = (*p_11)[1u];
param_484 = _e612;
let _e613 = hsHour_f((&param_483), (&param_484));
let _e615 = local_17;
let _e619 = hsThread;
hsSheet = ((_e613 * (1f - (0.72f * _e615))) * _e619);
let _e623 = given.uOwn[7i];
let _e625 = max(-(_e623), 0f);
if (_e625 > 0f) {
let _e627 = (*p_11);
param_485 = _e627;
let _e628 = hsBands_f((&param_485));
let _e631 = hsSheet;
hsSheet = (_e631 * mix(vec3<f32>(1f, 1f, 1f), _e628, vec3(_e625)));
}
let _e633 = max(_e623, 0f);
if (_e633 > 0f) {
let _e635 = (*p_11);
param_486 = _e635;
let _e636 = hsHoop_f((&param_486));
let _e637 = hsSheet;
let _e638 = hsSheet;
let _e639 = hsPx;
param_487 = _e636;
param_488 = (_e639 * 1.5f);
let _e641 = hsIn_f((&param_487), (&param_488));
let _e643 = hsGlow;
let _e645 = (*p_11);
param_489 = (_e645 * vec2<f32>(160f, 60f));
let _e647 = noise_f((&param_489));
let _e654 = hsPx;
param_490 = (abs((_e636 - 0.012f)) - 0.012f);
param_491 = (_e654 * 2f);
let _e656 = hsIn_f((&param_490), (&param_491));
hsSheet = mix(_e637, ((_e638 * _e641) + (vec3<f32>(0.012f, 0.012f, 0.016f) + (((vec3<f32>(0.35f, 0.15f, 0.05f) * _e643) * (0.3f + (0.7f * _e647))) * _e656))), vec3(_e633));
}
let _e662 = hsSheet;
let _e663 = (*p_11);
param_492 = _e663;
let _e664 = hsWipe_f((&param_492));
hsCol = (_e662 * (1f - (0.6f * _e664)));
let _e668 = hsGlow;
let _e670 = hsSheet;
let _e672 = (*p_11);
param_493 = _e672;
param_494 = -0.355f;
param_495 = ((vec3<f32>(0.8f, 0.55f, 0.22f) * _e668) + _e670);
let _e673 = hsLog_f((&param_493), (&param_494), (&param_495));
wood_1 = _e673;
let _e674 = hsCol;
let _e675 = (*p_11)[1u];
let _e682 = wood_1[3u];
hsCol = mix((_e674 * (0.4f + (0.6f * smoothstep(-0.355f, -0.32f, _e675)))), _e673.xyz, vec3(_e682));
let _e685 = (*p_11);
let _e686 = hsLamp;
let _e688 = ((_e685 - _e686) + vec2<f32>(0f, 0.05f));
v_5 = _e688;
let _e693 = v_5[1u];
let _e696 = v_5[0u];
let _e698 = v_5[1u];
let _e705 = v_5[1u];
let _e708 = hsCol;
let _e709 = v_5[0u];
let _e710 = v_5[1u];
let _e716 = hsPx;
param_496 = min(max((length((_e688 * vec2<f32>(1f, 1.7f))) - 0.062f), _e693), max((abs((abs(_e696) - (0.06f * (1f - (_e698 * 3f))))) - 0.0018f), -(_e705)));
param_497 = (_e716 * 1.3f);
let _e718 = hsIn_f((&param_496), (&param_497));
hsCol = mix(_e708, (vec3<f32>(0.05f, 0.022f, 0.008f) + (vec3<f32>(0.45f, 0.22f, 0.06f) * smoothstep(0.02f, 0.06f, (_e709 - _e710)))), vec3(_e718));
let _e721 = hsR;
let _e723 = hsR;
let _e728 = given.uHits;
let _e733 = given.uCue;
let _e735 = hsR;
let _e737 = hsR;
let _e744 = hsCol;
hsCol = (_e744 + (vec3<f32>(1f, 0.55f, 0.18f) * ((exp(((-(_e721) * _e723) * 40f)) * (0.5f + (0.5f * _e728))) + ((0.35f * _e733) * exp(((-(_e735) * _e737) * 9f))))));
let _e746 = hsCol;
let _e747 = (*p_11);
let _e748 = hsLamp;
param_498 = (_e747 - _e748);
param_499 = 0.042f;
let _e750 = hsFlame_f((&param_498), (&param_499));
param_500 = _e750;
param_501 = 0.008f;
let _e751 = hsIn_f((&param_500), (&param_501));
hsCol = mix(_e746, vec3<f32>(5f, 3.6f, 1.8f), vec3(_e751));
let _e754 = v_5[0u];
let _e755 = v_5[1u];
let _e758 = given.uTime;
param_502 = vec2<f32>(((_e755 * 7f) - (_e758 * 0.25f)), 3f);
let _e762 = noise_f((&param_502));
let _e765 = v_5[1u];
let _e769 = (_e754 - ((0.035f * (_e762 - 0.5f)) * clamp((_e765 * 9f), 0f, 1f)));
let _e773 = v_5[1u];
let _e780 = v_5[1u];
let _e784 = hsCol;
hsCol = (_e784 * (1f - ((0.3f * exp((((-(_e769) * _e769) * 6000f) / (1f + (60f * max(_e773, 0f)))))) * smoothstep(0.1f, 0.16f, _e780))));
return;
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_503: f32;
var param_504: f32;
var param_505: vec2<f32>;
var param_506: vec2<f32>;
var loud: vec4<f32>;
var param_507: vec2<f32>;
var param_508: vec2<f32>;
var param_509: vec2<f32>;
var param_510: vec2<f32>;
var param_511: vec3<f32>;
var phi_5780_: i32;
let _e522 = given.uRes[1u];
hsPx = (1f / _e522);
let _e526 = given.uRes[0u];
let _e532 = given.uOwn[7i];
hsWide = (smoothstep(0.28f, 0.85f, ((0.5f * _e526) / _e522)) * (1f - max(_e532, 0f)));
let _e537 = given.uTone;
hsSharp = mix(1.5f, 0.6f, _e537);
let _e540 = given.uSpace;
hsBack = (0.36f * mix(0.75f, 1.2f, _e540));
let _e545 = given.uOwn[4i];
let _e547 = exp2((0.7f * _e545));
let _e548 = (*p_12);
(*p_12) = (((_e548 * _e547) + (vec2<f32>(0.16f, -0.06f) * max(-(_e545), 0f))) + (vec2<f32>(0f, 0.12f) * max(_e545, 0f)));
let _e557 = hsPx;
hsPx = (_e557 * _e547);
let _e560 = given.uTime;
let _e574 = given.uHits;
let _e576 = (1f - _e574);
hsSway = (vec2<f32>(((0.016f * sin((_e560 * 0.23f))) + (0.007f * sin(((_e560 * 0.71f) + 1f)))), (0.006f * sin((_e560 * 0.37f)))) + (vec2<f32>(0.05f, 0.02f) * ((4f * _e574) * _e576)));
param_503 = -0.06f;
param_504 = -0.2f;
let _e580 = hsX_f((&param_503), (&param_504));
let _e582 = hsWide;
let _e586 = given.uVar;
let _e590 = hsSway;
hsLamp = (mix(vec2<f32>(_e580, 0.2f), vec2<f32>((-0.06f * _e582), 0.3f), vec2(step(0.5f, _e586))) + _e590);
let _e592 = (*p_12);
let _e593 = hsLamp;
hsR = length(((_e592 - _e593) * vec2<f32>(0.82f, 1f)));
let _e598 = given.uLevel;
let _e601 = given.uEnergy;
let _e606 = given.uMic;
hsPower = (((0.95f + ((0.35f * _e598) * (0.5f + _e601))) + (0.12f * _e606)) + ((0.03f * sin((_e560 * 1.1f))) * sin((_e560 * 0.7f))));
let _e616 = hsR;
let _e618 = (_e616 - (0.9f * _e576));
let _e624 = hsR;
hsFlare = ((((0.9f * exp(((_e618 * -10f) * (_e618 * 10f)))) + (0.3f * exp((_e624 * -5f)))) * _e574) * (0.6f + (0.6f * _e601)));
hsFade = 1f;
let _e634 = (*p_12);
param_505 = (_e634 * vec2<f32>(60f, 420f));
let _e636 = noise_f((&param_505));
let _e637 = (*p_12);
param_506 = ((_e637 * vec2<f32>(420f, 46f)) + vec2<f32>(7f, 7f));
let _e640 = noise_f((&param_506));
hsThread = (0.86f + (0.13f * (_e636 + _e640)));
let _e645 = given.uDrone;
let _e647 = given.uPad;
let _e649 = given.uTexture;
let _e651 = given.uPhrase;
loud = vec4<f32>(_e645, _e647, _e649, _e651);
phi_5780_ = 0i;
loop {
let _e654 = phi_5780_;
if (_e654 < 4i) {
let _e657 = loud[_e654];
let _e661 = mix(vec4<f32>(0.4f, 0.75f, 0.98f, 0.98f), vec4<f32>(0.9f, 0.9f, 0.9f, 0.9f), vec4(_e586));
hsPr[_e654] = (1f - (exp((-2.6f * _e657)) * select(select(select(_e661[0i], _e661[1i], (1i == _e654)), _e661[2i], (2i == _e654)), _e661[3i], (3i == _e654))));
continue;
} else {
break;
}
continuing {
phi_5780_ = (_e654 + 1i);
}
}
let _e682 = given.uLow;
let _e685 = given.uMid;
hsPr[4i] = (1f - (mix(0.64f, 0.9f, _e586) * exp((((-1.3f * _e682) - _e685) - (0.8f * _e598)))));
hsBeat = ((0.12f + (0.4f * _e651)) * sin((_e560 * 0.9f)));
let _e700 = given.uOwn[3i];
hsThere = (1f + min(_e700, 0f));
hsThrough = vec3<f32>(1f, 1f, 1f);
let _e703 = (*p_12);
param_507 = (_e703 * 34f);
let _e705 = noise_f((&param_507));
hsSkin = _e705;
let _e708 = given.uOwn[2i];
hsClear = (0.72f + (select(0.7f, 0.72f, (_e708 < 0f)) * _e708));
if (_e586 > 0.5f) {
let _e714 = (*p_12);
param_508 = _e714;
hsBehind_f((&param_508));
}
let _e715 = (*p_12);
param_509 = _e715;
hsPlay_f((&param_509));
if (_e586 < 0.5f) {
let _e717 = (*p_12);
param_510 = _e717;
let _e718 = hsFront_f((&param_510));
hsCol = _e718;
}
let _e719 = hsCol;
param_511 = (_e719 * 1.2f);
let _e721 = screenOf_f((&param_511));
return _e721;
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_512: f32;
var phi_5781_: f32;
let _e513 = given.uStand[0u];
param_512 = _e513;
let _e514 = rot_f((&param_512));
let _e515 = (*p_13);
(*p_13) = (_e514 * _e515);
let _e519 = given.uBend[0u];
if (_e519 > 1.5f) {
let _e521 = (6.2831855f / _e519);
let _e522 = (*p_13);
let _e523 = length(_e522);
if (_e523 > 0.00001f) {
let _e526 = (*p_13)[1u];
let _e528 = (*p_13)[0u];
phi_5781_ = atan2(_e526, _e528);
} else {
phi_5781_ = 0f;
}
let _e531 = phi_5781_;
let _e538 = abs(((_e531 - (floor((_e531 / _e521)) * _e521)) - (3.1415927f / _e519)));
(*p_13) = (vec2<f32>(cos(_e538), sin(_e538)) * _e523);
}
let _e545 = given.uBend[1u];
let _e547 = (*p_13);
let _e548 = (*p_13);
let _e553 = (*p_13);
(*p_13) = (_e553 * max(0.2f, (1f + ((0.55f * _e545) * dot(_e547, _e548)))));
let _e557 = given.uBend[2u];
let _e560 = (*p_13)[1u];
let _e563 = given.uTime;
let _e567 = (*p_13)[1u];
let _e575 = (*p_13)[0u];
let _e580 = (*p_13)[0u];
let _e589 = (*p_13);
(*p_13) = (_e589 + (vec2<f32>((sin(((_e560 * 9f) + (_e563 * 0.53f))) + (0.6f * sin(((_e567 * 21f) - (_e563 * 0.71f))))), (sin(((_e575 * 8f) - (_e563 * 0.47f))) + (0.6f * sin(((_e580 * 19f) + (_e563 * 0.67f)))))) * (0.02f * _e557)));
let _e591 = (*p_13);
let _e594 = given.uStand[3u];
let _e598 = given.uStand;
return ((_e591 / vec2(_e594)) + _e598.yz);
}
fn main_1() {
var param_513: vec2<f32>;
var param_514: vec2<f32>;
var param_515: vec3<f32>;
var param_516: vec2<f32>;
var param_517: vec3<f32>;
var param_518: f32;
var param_519: vec3<f32>;
var param_520: vec2<f32>;
var phi_5733_: vec2<f32>;
var phi_5734_: vec3<f32>;
let _e518 = gl_FragCoord_1[0u];
let _e521 = given.uRes[1u];
let _e523 = gl_FragCoord_1[1u];
let _e525 = gl_FragCoord_1;
let _e530 = vec4<f32>(_e518, (_e521 - _e523), _e525.z, _e525.w).xy;
let _e532 = given.uRes;
let _e536 = ((_e530 - (_e532 * 0.5f)) / vec2(_e521));
let _e538 = given.uSize;
let _e541 = (_e536 / vec2((0.5f + _e538)));
let _e543 = given.uWorld;
let _e544 = (_e543 > 0.5f);
phi_5733_ = _e541;
if _e544 {
param_513 = _e541;
let _e545 = worldStand_f((&param_513));
phi_5733_ = _e545;
}
let _e547 = phi_5733_;
param_514 = _e547;
let _e548 = render_f((&param_514));
let _e549 = max(_e548, vec3<f32>(0f, 0f, 0f));
phi_5734_ = _e549;
if _e544 {
param_515 = _e549;
param_516 = _e536;
let _e550 = worldColour_f((&param_515), (&param_516));
phi_5734_ = _e550;
}
let _e552 = phi_5734_;
param_517 = _e552;
let _e554 = given.uHue;
param_518 = _e554;
let _e555 = hueShift_f((&param_517), (&param_518));
param_519 = _e555;
let _e556 = grade_f((&param_519));
let _e558 = given.uTime;
param_520 = (_e530 + vec2((fract(_e558) * 91.7f)));
let _e563 = hash21_f((&param_520));
let _e568 = clamp((_e556 + vec3(((_e563 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e568.x, _e568.y, _e568.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
