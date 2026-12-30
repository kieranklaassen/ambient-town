const table_0: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0.95f, 0.58f, 0.07f), vec3<f32>(0.95f, 0.76f, 0.22f), vec3<f32>(0.95f, 0.38f, 0.05f), vec3<f32>(0.96f, 0.26f, 0.03f), vec3<f32>(0.36f, 0.13f, 0.62f));
const table_1: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0f, 1f, 0f), vec3<f32>(0f, 0.25f, 1f), vec3<f32>(0.16f, 0f, 0f), vec3<f32>(0.34f, 0f, 0f), vec3<f32>(0.22f, 0f, 0f));
const table_2: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(-0.78f, -0.85f, -0.32f, -0.04f), vec4<f32>(-0.14f, -0.8f, 0.02f, 0.26f), vec4<f32>(0.26f, -0.75f, 0.25f, 0.1f), vec4<f32>(0.66f, -0.75f, 0.4f, -0.16f), vec4<f32>(-1.5f, -0.2f, -0.68f, 0.27f));
const table_3: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.07f, 0.075f, 0.27f, -0.3f), vec4<f32>(0.05f, 0.036f, 0.15f, 0.3f), vec4<f32>(-0.05f, 0.026f, 0.11f, -0.25f), vec4<f32>(0.06f, 0.04f, 0.165f, 0.55f), vec4<f32>(0.1f, 0.034f, 0.14f, -0.7f));
const table_4: array<vec3<f32>, 9> = array<vec3<f32>, 9>(vec3<f32>(-0.21f, -0.07f, 0.155f), vec3<f32>(0.55f, 0.17f, 0.1f), vec3<f32>(0.06f, 0.28f, 0.066f), vec3<f32>(0.25f, -0.21f, 0.072f), vec3<f32>(0.62f, -0.23f, 0.058f), vec3<f32>(-0.47f, 0.24f, 0.11f), vec3<f32>(0.34f, 0.36f, 0.08f), vec3<f32>(-0.45f, -0.31f, 0.085f), vec3<f32>(0.36f, 0.03f, 0.06f));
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
var<private> pfK: i32;
var<private> pfOn: f32;
var<private> pfL: vec3<f32>;
var<private> pfFill: vec3<f32>;
var<private> pfLamp: vec3<f32>;
var<private> pfQ: vec2<f32>;
var<private> pfR: f32;
var<private> pfPx: f32;
var<private> pfRoll: f32;
var<private> pfP: vec2<f32>;
var<private> pfComb: f32;
var<private> pfH: vec2<f32>;
var<private> pfSway: f32;
var<private> pfSide: f32;
var<private> pfCoat: vec3<f32>;
var<private> pfPower: f32;
var<private> pfAir: vec3<f32>;
var<private> pfSun: vec2<f32>;
var<private> pfDay: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e487 = (*p);
(*p) = fract((_e487 * vec2<f32>(105.354f, 406.228f)));
let _e490 = (*p);
let _e491 = (*p);
let _e494 = (*p);
(*p) = (_e494 + vec2(dot(_e490, (_e491 + vec2<f32>(47.04f, 47.04f)))));
let _e498 = (*p)[0u];
let _e500 = (*p)[1u];
return fract((_e498 * _e500));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e487 = (*c);
let _e495 = (*c)[2u];
let _e499 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e487.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e499)) * _e495);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e489 = (*c_1);
let _e494 = (*c_1);
let _e500 = (*c_1)[2u];
let _e502 = (*c_1)[1u];
let _e505 = mix(vec4<f32>(_e489.z, _e489.y, -1f, 0.6666667f), vec4<f32>(_e494.y, _e494.z, 0f, -0.33333334f), vec4(step(_e500, _e502)));
q = _e505;
let _e508 = (*c_1)[0u];
let _e513 = (*c_1)[0u];
let _e518 = q[0u];
let _e519 = (*c_1)[0u];
r = mix(vec4<f32>(_e505.x, _e505.y, _e505.w, _e508), vec4<f32>(_e513, _e505.y, _e505.z, _e505.x), vec4(step(_e518, _e519)));
let _e524 = r[0u];
let _e526 = r[3u];
let _e528 = r[1u];
let _e530 = (_e524 - min(_e526, _e528));
let _e532 = r[2u];
let _e533 = r[3u];
let _e534 = r[1u];
let _e541 = r[0u];
let _e544 = r[0u];
return vec3<f32>(abs((_e532 + ((_e533 - _e534) / ((6f * _e530) + 0.000001f)))), (_e530 / (_e541 + 0.000001f)), _e544);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5520_: bool;
let _e491 = given.uCalm;
let _e492 = (_e491 <= 0f);
phi_5520_ = _e492;
if _e492 {
let _e494 = given.uPull;
phi_5520_ = (_e494 <= 0f);
}
let _e497 = phi_5520_;
if _e497 {
let _e498 = (*c_2);
return _e498;
}
let _e499 = (*c_2);
param = _e499;
let _e500 = gradeToHsv_f((&param));
h = _e500;
let _e502 = given.uArcMid;
let _e504 = given.uArcWide;
let _e506 = h[0u];
let _e514 = h[1u];
let _e517 = h[2u];
param_1 = vec3<f32>(fract((_e502 + (_e504 * sin((6.2831855f * (_e506 - 0.32f)))))), (_e514 * 0.9f), _e517);
let _e519 = gradeToRgb_f((&param_1));
let _e520 = (*c_2);
let _e522 = given.uPull;
(*c_2) = mix(_e520, _e519, vec3(_e522));
let _e525 = (*c_2);
let _e527 = (*c_2);
(*c_2) = mix(_e527, vec3(dot(_e525, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e491));
let _e531 = min(_e491, 0.5f);
let _e532 = (*c_2);
return ((_e532 * (1f - (0.2f * _e531))) + vec3((0.024f * _e531)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e488 = (*turn);
let _e489 = (_e488 * 6.2831855f);
let _e490 = cos(_e489);
let _e491 = (*c_3);
let _e493 = (*c_3);
let _e498 = (*c_3);
return (((_e491 * _e490) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e493) * sin(_e489))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e498)) * (1f - _e490)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e487 = (*c_4);
return dot(_e487, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5832_: f32;
var phi_5833_: vec3<f32>;
var phi_5834_: f32;
let _e491 = (*c_5);
let _e495 = given.uTouch[0u];
(*c_5) = (min(_e491, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e495)));
let _e499 = (*c_5);
let _e502 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e499, vec3((1f + (select(1.1f, 0.7f, (_e502 < 0f)) * _e502)))), vec3<f32>(0f, 0f, 0f));
let _e510 = (*c_5);
param_2 = _e510;
let _e511 = worldLight_f((&param_2));
let _e514 = given.uTouch[3u];
phi_5832_ = _e511;
if (_e514 > 0f) {
let _e516 = (*c_5);
(*c_5) = max((_e516 + vec3((_e514 * (1f - (2f * min(_e511, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e524 = (*c_5);
param_3 = _e524;
let _e525 = worldLight_f((&param_3));
phi_5832_ = _e525;
}
let _e527 = phi_5832_;
let _e529 = given.uToned;
if (_e529 > 0f) {
let _e531 = clamp(_e527, 0f, 1f);
if (_e531 < 0.5f) {
let _e535 = given.uTones[0i];
let _e538 = given.uTones[1i];
phi_5833_ = mix(_e535, _e538, vec3(smoothstep(0f, 0.5f, _e531)));
} else {
let _e544 = given.uTones[1i];
let _e547 = given.uTones[2i];
phi_5833_ = mix(_e544, _e547, vec3(smoothstep(0.5f, 1f, _e531)));
}
let _e552 = phi_5833_;
let _e553 = (*c_5);
(*c_5) = mix(_e553, _e552, vec3(_e529));
}
let _e556 = (*c_5);
param_4 = _e556;
let _e557 = worldLight_f((&param_4));
let _e559 = (*c_5);
let _e562 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e557), _e559, vec3((1f + (select(1.2f, 1f, (_e562 < 0f)) * _e562)))), vec3<f32>(0f, 0f, 0f));
let _e572 = given.uMist[3u];
if (_e572 > 0f) {
let _e575 = (*p_1)[1u];
let _e577 = clamp((0.5f + _e575), 0f, 1f);
let _e579 = given.uMistFrom;
if (_e579 < 0f) {
phi_5834_ = mix(1f, (1f - _e577), -(_e579));
} else {
phi_5834_ = mix(1f, _e577, _e579);
}
let _e586 = phi_5834_;
let _e587 = (*c_5);
let _e589 = given.uMist;
(*c_5) = mix(_e587, _e589.xyz, vec3(clamp((_e572 * mix(1f, (1.4f * _e586), abs(_e579))), 0f, 1f)));
}
let _e598 = (*c_5);
let _e600 = given.uEdge;
let _e601 = (*p_1);
return (_e598 * (1f - (_e600 * smoothstep(0.3f, 1.05f, length((_e601 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e487 = (*light);
(*light) = max(_e487, vec3<f32>(0f, 0f, 0f));
let _e489 = (*light);
let _e490 = (*light);
let _e494 = (*light);
(*light) = ((_e489 * (vec3<f32>(1f, 1f, 1f) + (_e490 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e494));
let _e497 = (*light);
return pow(_e497, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn pfOff_f(lo: ptr<function, f32>, hi: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e489 = (*lo);
let _e490 = (*hi);
let _e491 = (*x);
return (1f - smoothstep(_e489, _e490, _e491));
}
fn pfDust_f(p_2: ptr<function, vec2<f32>>, n: ptr<function, f32>) -> f32 {
var param_5: vec2<f32>;
var param_6: f32;
var param_7: f32;
var param_8: f32;
let _e492 = (*p_2);
let _e493 = (*n);
let _e495 = (*n);
let _e498 = given.uTime;
let _e500 = ((_e492 * _e493) + ((vec2<f32>(0.006f, -0.004f) * _e495) * _e498));
let _e501 = floor(_e500);
let _e502 = (*n);
param_5 = (_e501 + vec2(_e502));
let _e505 = hash21_f((&param_5));
let _e507 = fract((_e505 * 91f));
let _e523 = pfPx;
let _e524 = (*n);
param_6 = 0f;
param_7 = ((0.03f + (0.07f * _e507)) + (_e523 * _e524));
param_8 = length((_e500 - ((_e501 + vec2<f32>(0.5f, 0.5f)) + (vec2<f32>(sin(((_e498 * 0.21f) + (_e505 * 40f))), cos(((_e498 * 0.17f) + (_e507 * 40f)))) * 0.28f))));
let _e528 = pfOff_f((&param_6), (&param_7), (&param_8));
let _e530 = given.uTexture;
return ((_e528 * smoothstep(0f, 0.2f, ((0.06f + (0.3f * _e530)) - _e505))) * (0.4f + _e507));
}
fn pfSq_f(x_1: ptr<function, f32>) -> f32 {
let _e487 = (*x_1);
let _e488 = (*x_1);
return (_e487 * _e488);
}
fn pfIn_f(x_2: ptr<function, f32>, edge: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
let _e489 = (*edge);
let _e490 = (*b);
let _e492 = (*x_2);
let _e494 = (*b);
(*x_2) = clamp((((_e489 + _e490) - _e492) / (2f * _e494)), 0f, 1f);
let _e498 = (*x_2);
let _e499 = (*x_2);
let _e501 = (*x_2);
return ((_e498 * _e499) * (3f - (2f * _e501)));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e487 = (*n_1);
return fract((sin((_e487 * 127.1f)) * 43758.547f));
}
fn pfHair_f(col: ptr<function, vec3<f32>>, hair: ptr<function, vec4<f32>>, seed: ptr<function, f32>, barb: ptr<function, f32>) {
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
let _e504 = pfComb;
let _e505 = (*barb);
(*barb) = (_e505 * _e504);
let _e508 = pfH[1u];
let _e509 = (_e508 + 0.56f);
let _e511 = (*hair)[2u];
let _e512 = pfSway;
let _e513 = (_e511 + _e512);
let _e515 = pfH[0u];
let _e517 = (*hair)[0u];
let _e520 = (*hair)[1u];
let _e525 = (((_e515 - _e517) - (_e520 * _e509)) - ((_e513 * _e509) * _e509));
let _e526 = (*hair)[1u];
let _e529 = (_e526 + ((2f * _e513) * _e509));
let _e532 = inverseSqrt((1f + (_e529 * _e529)));
let _e533 = (_e525 * _e532);
let _e537 = ((_e509 / _e532) + ((_e525 * _e529) * _e532));
let _e539 = (*hair)[3u];
let _e543 = (_e539 * max((1.15f - (0.6f * _e509)), 0.2f));
let _e544 = abs(_e533);
let _e546 = clamp((_e533 / _e543), -1f, 1f);
let _e547 = (0.6f * _e543);
let _e548 = (*barb);
let _e552 = pfPx;
if (_e544 > max((_e547 + max((1.36f * _e548), 0.005f)), (_e543 + _e552))) {
return;
}
let _e557 = select(0f, 1f, (_e533 > 0f));
let _e559 = max((_e544 - _e547), 0f);
let _e560 = (*barb);
let _e562 = ((0.22f * _e560) + 0.011f);
let _e564 = (*seed);
let _e570 = (0.4f * sin((((_e537 * 8f) + (_e564 * 40f)) + (_e557 * 2f))));
let _e578 = (*barb);
let _e585 = (*seed);
let _e587 = (((((_e537 - (_e559 * (1f + _e570))) + ((((0.5f * (1f - _e570)) * _e559) * _e559) / max(_e578, 0.01f))) / _e562) + (0.5f * _e557)) + (_e585 * 7.3f));
let _e588 = floor(_e587);
let _e589 = (*seed);
param_9 = ((_e588 + (_e589 * 37f)) + (_e557 * 0.37f));
let _e594 = hash11_f((&param_9));
let _e595 = (*barb);
let _e605 = clamp((_e559 / max((_e595 * (0.35f + (_e594 * (0.6f + (0.4f * fract((_e594 * 19f))))))), 0.005f)), 0f, 1f);
let _e613 = (*barb);
let _e616 = ((min(((0.16f * _e543) + 0.0016f), (0.3f * _e562)) * sqrt((1f - _e605))) * clamp((_e613 * 60f), 0f, 1f));
let _e625 = (((((_e587 - _e588) - 0.5f) - (0.5f * (fract((_e594 * 31f)) - 0.5f))) * _e562) * 0.72f);
param_10 = abs(_e625);
param_11 = _e616;
let _e627 = pfPx;
param_12 = _e627;
let _e628 = pfIn_f((&param_10), (&param_11), (&param_12));
param_13 = 0.9f;
param_14 = 1f;
param_15 = _e605;
let _e629 = pfOff_f((&param_13), (&param_14), (&param_15));
let _e632 = pfPx;
let _e637 = pfSide;
let _e639 = smoothstep(-0.5f, 1f, (_e546 * _e637));
let _e640 = pfCoat;
let _e641 = pfLamp;
let _e643 = pfPower;
param_16 = ((_e546 * _e546) * _e546);
let _e651 = pfSq_f((&param_16));
let _e658 = pfCoat;
let _e659 = pfFill;
let _e661 = pfSide;
param_17 = -1f;
param_18 = -0.2f;
param_19 = (_e546 * _e661);
let _e663 = pfOff_f((&param_17), (&param_18), (&param_19));
let _e665 = pfAir;
let _e670 = pfCoat;
let _e671 = pfLamp;
let _e673 = pfPower;
let _e685 = pfFill;
let _e689 = given.uTexture;
let _e696 = pfLamp;
let _e698 = given.uKeys;
let _e705 = (*col);
param_20 = _e544;
param_21 = _e543;
let _e708 = pfPx;
param_22 = _e708;
let _e709 = pfIn_f((&param_20), (&param_21), (&param_22));
(*col) = mix(mix(_e705, (((((((_e670 * _e671) * _e673) * (0.35f + (0.8f * _e605))) * (0.6f + (0.6f * smoothstep((-0.0001f - _e616), (_e616 + 0.0001f), _e625)))) + (_e685 * 0.12f)) * (1f + ((1.4f * _e689) * (0.4f + (0.6f * _e594))))) + ((((_e696 * _e698) * smoothstep(0.82f, 0.95f, _e594)) * _e605) * 0.9f)), vec3(((_e628 * _e629) * min(1f, (((_e616 + 0.0005f) / _e632) * 1.4f))))), ((((_e640 * _e641) * _e643) * ((0.015f + (((0.32f * _e639) * _e639) * _e639)) + ((2f * _e651) * (0.06f + (0.94f * _e639))))) + (_e658 * (((_e659 * 0.14f) * _e663) + (_e665 * 0.012f)))), vec3(_e709));
return;
}
fn pfBefore_f(col_1: ptr<function, vec3<f32>>) {
var param_23: vec3<f32>;
var param_24: vec4<f32>;
var param_25: f32;
var param_26: f32;
var param_27: vec3<f32>;
var param_28: vec4<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: vec4<f32>;
var param_33: f32;
var param_34: f32;
let _e499 = (*col_1);
param_23 = _e499;
param_24 = vec4<f32>(-0.27f, 0.05f, -0.22f, 0.01f);
param_25 = 0.91f;
param_26 = 0.04f;
pfHair_f((&param_23), (&param_24), (&param_25), (&param_26));
let _e500 = param_23;
(*col_1) = _e500;
let _e501 = (*col_1);
param_27 = _e501;
param_28 = vec4<f32>(0.42f, 0.06f, 0.04f, 0.011f);
param_29 = 0.61f;
param_30 = 0.05f;
pfHair_f((&param_27), (&param_28), (&param_29), (&param_30));
let _e502 = param_27;
(*col_1) = _e502;
let _e503 = (*col_1);
param_31 = _e503;
param_32 = vec4<f32>(-0.76f, 0.1f, -0.04f, 0.085f);
param_33 = 0.47f;
param_34 = 0.13f;
pfHair_f((&param_31), (&param_32), (&param_33), (&param_34));
let _e504 = param_31;
(*col_1) = _e504;
return;
}
fn pfPuff_f(d: ptr<function, vec2<f32>>) -> f32 {
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var phi_5761_: f32;
var phi_5760_: f32;
var local: f32;
let _e492 = given.uHits;
let _e494 = max((1f - _e492), 0f);
let _e495 = (*d);
let _e496 = (*d);
param_35 = (0.07f + (0.11f * _e494));
let _e501 = pfSq_f((&param_35));
phi_5761_ = (0.5f * exp((-(dot(_e495, _e496)) / _e501)));
phi_5760_ = 0f;
loop {
let _e506 = phi_5761_;
let _e508 = phi_5760_;
let _e512 = (_e508 * 2.4f);
let _e526 = (*d);
param_36 = 0.003f;
param_37 = 0.012f;
param_38 = distance(_e526, ((vec2<f32>(cos(_e512), (0.8f * sin(_e512))) * (0.05f + ((0.06f + (0.16f * fract(((_e508 * 0.618f) + 0.3f)))) * sqrt(_e494)))) - ((vec2<f32>(0.02f, 0.05f) * _e494) * _e494)));
let _e528 = pfOff_f((&param_36), (&param_37), (&param_38));
let _e530 = (_e506 + (1.4f * _e528));
local = _e530;
continue;
continuing {
let _e531 = (_e508 + 1f);
phi_5761_ = _e530;
phi_5760_ = _e531;
break if !((_e531 < 10f));
}
}
let _e535 = local;
return (_e535 * _e492);
}
fn pfLit_f(n_2: ptr<function, vec3<f32>>, q_1: ptr<function, vec2<f32>>, skin: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e489 = pfL;
let _e491 = pfL;
let _e496 = (_e489.xy / vec2((length(_e491.xy) + 0.001f)));
let _e498 = (*n_2)[2u];
let _e500 = (1f - clamp(_e498, 0f, 1f));
let _e501 = (*skin);
let _e502 = pfFill;
let _e504 = (*n_2)[1u];
let _e508 = pfLamp;
let _e509 = (*n_2);
let _e510 = pfL;
let _e518 = (*skin);
let _e519 = (*skin);
let _e521 = pfLamp;
let _e524 = (*q_1);
let _e529 = pfLamp;
let _e534 = (*n_2);
let _e539 = (*skin);
return (((_e501 * ((_e502 * (0.65f + (0.35f * _e504))) + (_e508 * clamp(((dot(_e509, _e510) * 0.63f) + 0.22f), 0f, 1f)))) + ((((_e518 * _e519) * _e521) * 0.5f) * smoothstep(-1.1f, 1.2f, dot(_e524, _e496)))) + ((((((_e529 * _e500) * _e500) * sqrt(_e500)) * smoothstep(-0.7f, 0.8f, dot(_e534.xy, _e496))) * mix(vec3<f32>(0.6f, 0.6f, 0.6f), _e539, vec3<f32>(0.6f, 0.6f, 0.6f))) * 1.1f));
}
fn pfDye_f() -> vec3<f32> {
var phi_5699_: vec3<f32>;
let _e490 = given.uOwn[7i];
if (_e490 != 0f) {
let _e492 = pfK;
let _e494 = table_0[_e492];
let _e495 = pfK;
let _e498 = given.uKind[_e495];
let _e499 = pfK;
let _e502 = given.uKind[_e499];
phi_5699_ = mix(_e494, ((_e498 * _e502) * 1.1f), vec3((0.85f * abs(_e490))));
} else {
let _e509 = pfK;
let _e511 = table_0[_e509];
phi_5699_ = _e511;
}
let _e513 = phi_5699_;
return _e513;
}
fn pfFire_f() -> vec3<f32> {
let _e486 = pfDye_f();
let _e487 = pfK;
let _e490 = given.uKind[_e487];
let _e492 = pfK;
let _e495 = given.uKind[_e492];
let _e499 = pfOn;
let _e502 = given.uEnergy;
return (((_e486 * mix(vec3<f32>(1f, 1f, 1f), ((_e490 * 2f) * _e495), vec3<f32>(0.35f, 0.35f, 0.35f))) * _e499) * (0.3f + (0.9f * _e502)));
}
fn pfTint_f() -> vec3<f32> {
let _e486 = pfDye_f();
let _e487 = pfK;
let _e490 = given.uKind[_e487];
let _e492 = pfK;
let _e495 = given.uKind[_e492];
let _e498 = pfOn;
return (_e486 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + ((_e490 * 1.4f) * _e495)), vec3((0.35f * _e498))));
}
fn pfWorld_f(o: ptr<function, f32>, low: ptr<function, vec3<f32>>, here: ptr<function, vec3<f32>>, high: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5693_: vec3<f32>;
let _e490 = (*o);
if (_e490 < 0f) {
let _e492 = (*here);
let _e493 = (*low);
let _e494 = (*o);
phi_5693_ = mix(_e492, _e493, vec3(-(_e494)));
} else {
let _e498 = (*here);
let _e499 = (*high);
let _e500 = (*o);
phi_5693_ = mix(_e498, _e499, vec3(_e500));
}
let _e504 = phi_5693_;
return _e504;
}
fn pfGrain_f(col_2: ptr<function, vec3<f32>>) {
var make: vec3<f32>;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var C: vec2<f32>;
var S: vec2<f32>;
var o_1: vec3<f32>;
var body: vec3<f32>;
var param_46: f32;
var param_47: vec2<f32>;
var s: vec3<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: vec2<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec2<f32>;
var param_56: vec3<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var phi_5700_: f32;
var phi_5701_: f32;
var phi_5702_: vec3<f32>;
var phi_5715_: f32;
var phi_5710_: vec3<f32>;
var phi_5708_: f32;
var phi_5706_: f32;
var phi_5703_: i32;
var phi_5757_: f32;
var phi_5751_: f32;
var phi_5745_: vec3<f32>;
var phi_5740_: vec3<f32>;
var phi_5704_: f32;
var phi_5738_: vec3<f32>;
var phi_5730_: f32;
var phi_5737_: vec3<f32>;
var phi_5733_: vec3<f32>;
var phi_5729_: f32;
var phi_5725_: f32;
var phi_5711_: f32;
var phi_5759_: f32;
var phi_5753_: f32;
var phi_5747_: f32;
var phi_5741_: vec3<f32>;
var local_1: f32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
let _e515 = pfQ;
let _e516 = pfR;
let _e519 = (_e515 / vec2(max(_e516, 0.001f)));
let _e520 = length(_e519);
if (_e520 > 1.9f) {
return;
}
let _e522 = pfPx;
let _e524 = pfR;
let _e526 = ((1.2f * _e522) / max(_e524, 0.001f));
let _e527 = pfK;
if (_e527 == 1i) {
phi_5700_ = 13f;
} else {
let _e529 = pfK;
phi_5700_ = select(8f, 11f, (_e529 == 2i));
}
let _e533 = phi_5700_;
let _e534 = (3.1415927f / _e533);
let _e535 = pfK;
let _e538 = given.uOwn[3i];
param_39 = _e538;
param_40 = vec3<f32>(0f, 0f, 1f);
let _e540 = table_1[_e535];
param_41 = _e540;
param_42 = vec3<f32>(0.36f, 0.15f, 0f);
let _e541 = pfWorld_f((&param_39), (&param_40), (&param_41), (&param_42));
make = _e541;
let _e542 = pfTint_f();
let _e543 = pfFire_f();
let _e544 = pfOn;
let _e548 = given.uTone;
let _e553 = make[0u];
make[0u] = (_e553 * ((1f + (0.5f * _e544)) + (0.5f * (_e548 - 0.5f))));
param_43 = 1f;
param_44 = 1.75f;
param_45 = _e520;
let _e561 = pfOff_f((&param_43), (&param_44), (&param_45));
let _e563 = pfR;
let _e566 = (*col_2);
(*col_2) = (_e566 + ((((_e543 * 0.2f) * exp(((-(_e520) * _e520) * 0.77f))) * _e561) * smoothstep(0f, 0.02f, _e563)));
let _e568 = pfK;
let _e572 = pfK;
if (_e572 == 1i) {
phi_5701_ = -0.5f;
} else {
let _e574 = pfK;
phi_5701_ = (0.5f + f32(_e574));
}
let _e578 = phi_5701_;
let _e579 = pfRoll;
let _e581 = vec2<f32>((0.6f + (1.3f * f32(_e568))), (_e578 - _e579));
C = cos(_e581);
S = sin(_e581);
let _e585 = C[0u];
let _e587 = S[0u];
let _e589 = S[0u];
let _e591 = S[1u];
let _e594 = C[1u];
let _e595 = C[0u];
let _e596 = S[1u];
let _e598 = S[0u];
let _e599 = C[1u];
let _e601 = S[1u];
let _e603 = C[0u];
let _e604 = C[1u];
let _e609 = mat3x3<f32>(vec3<f32>(_e585, 0f, -(_e587)), vec3<f32>((_e589 * _e591), _e594, (_e595 * _e596)), vec3<f32>((_e598 * _e599), -(_e601), (_e603 * _e604)));
let _e610 = make[0u];
let _e612 = (1f + (0.45f * _e610));
let _e614 = (_e520 * _e520);
o_1 = (normalize(vec3<f32>(_e519.x, _e519.y, (sqrt(max(((_e612 * _e612) - _e614), 0f)) + 0.0001f))) * _e609);
if (_e520 < 1f) {
phi_5702_ = vec3<f32>(_e519.x, _e519.y, sqrt((1f - _e614)));
} else {
let _e629 = (_e519 / vec2(_e520));
phi_5702_ = vec3<f32>(_e629.x, _e629.y, 0f);
}
let _e634 = phi_5702_;
body = _e634;
let _e636 = o_1[1u];
let _e638 = acos(clamp(_e636, -1f, 1f));
let _e640 = o_1[2u];
let _e642 = o_1[0u];
let _e644 = atan2(_e640, (_e642 + 0.00001f));
phi_5715_ = -2f;
phi_5710_ = vec3<f32>(0f, 0f, 0f);
phi_5708_ = 4f;
phi_5706_ = 4f;
phi_5703_ = 0i;
phi_5757_ = 0f;
phi_5751_ = 0f;
phi_5745_ = vec3<f32>(0f, 0f, 1f);
phi_5740_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e649 = phi_5715_;
let _e651 = phi_5710_;
let _e653 = phi_5708_;
let _e655 = phi_5706_;
let _e657 = phi_5703_;
let _e659 = phi_5757_;
let _e661 = phi_5751_;
let _e663 = phi_5745_;
let _e665 = phi_5740_;
let _e671 = clamp(((floor(((_e638 * 0.31830987f) * _e533)) - 1f) + f32((_e657 / 2i))), 0f, (_e533 - 1f));
let _e673 = ((_e671 + 0.5f) * _e534);
let _e679 = max(floor((((2f * _e533) * sin(_e673)) + 0.5f)), 3f);
param_46 = (_e671 + 2f);
let _e681 = hash11_f((&param_46));
let _e684 = (((_e644 * 0.15915494f) * _e679) + _e681);
if ((_e657 - (i32(floor((f32(_e657) / f32(2i)))) * 2i)) == 0i) {
phi_5704_ = 0f;
} else {
phi_5704_ = select(1f, -1f, (fract(_e684) < 0.5f));
}
let _e698 = phi_5704_;
let _e699 = (floor(_e684) + _e698);
param_47 = (vec2<f32>((_e699 - (floor((_e699 / _e679)) * _e679)), _e671) + vec2<f32>(0.5f, 0.5f));
let _e706 = hash21_f((&param_47));
let _e713 = (((((_e699 + 0.5f) + (0.4f * (_e706 - 0.5f))) - _e681) / _e679) * 6.2831855f);
let _e719 = (_e673 + ((0.3f * (fract((_e706 * 57f)) - 0.5f)) * _e534));
let _e720 = sin(_e719);
let _e727 = (_e609 * vec3<f32>((_e720 * cos(_e713)), cos(_e719), (_e720 * sin(_e713))));
s = _e727;
let _e730 = (2f - (2f * dot(_e727, _e634)));
if (_e730 < _e655) {
phi_5737_ = _e651;
phi_5733_ = _e727;
phi_5729_ = _e655;
phi_5725_ = _e730;
} else {
phi_5738_ = _e665;
phi_5730_ = _e653;
if ((_e730 < _e653) && (_e730 > _e655)) {
phi_5738_ = _e727;
phi_5730_ = _e730;
}
let _e736 = phi_5738_;
let _e738 = phi_5730_;
phi_5737_ = _e736;
phi_5733_ = _e651;
phi_5729_ = _e738;
phi_5725_ = _e655;
}
let _e740 = phi_5737_;
let _e742 = phi_5733_;
let _e744 = phi_5729_;
let _e746 = phi_5725_;
let _e747 = make[0u];
let _e752 = (_e747 * (0.85f + (0.3f * fract((_e706 * 13f)))));
let _e753 = _e727.xy;
let _e754 = (_e753 * _e752);
let _e756 = (_e519 - (_e753 * 0.97f));
let _e761 = clamp((dot(_e756, _e754) / (dot(_e754, _e754) + 0.0001f)), 0f, 1f);
let _e762 = (1f - _e761);
let _e768 = make[0u];
let _e771 = ((0.12f * (0.1f + ((0.9f * _e762) * sqrt(_e762)))) * clamp((_e768 * 12f), 0f, 1f));
let _e773 = (_e756 - (_e754 * _e761));
let _e774 = length(_e773);
param_48 = _e774;
param_49 = _e771;
param_50 = _e526;
let _e775 = pfIn_f((&param_48), (&param_49), (&param_50));
let _e776 = make[0u];
let _e780 = s[2u];
local_1 = _e746;
local_2 = _e744;
local_3 = _e742;
local_4 = _e740;
local_5 = _e742;
if (_e780 < 0f) {
phi_5711_ = smoothstep((1f - _e526), (1f + _e526), _e520);
} else {
phi_5711_ = 1f;
}
let _e786 = phi_5711_;
let _e787 = ((_e775 * step(0.015f, _e776)) * _e786);
let _e788 = s[2u];
let _e791 = (_e788 * (1f + (_e752 * _e761)));
phi_5759_ = _e649;
phi_5753_ = _e659;
phi_5747_ = _e661;
phi_5741_ = _e663;
if ((_e787 > 0.02f) && (_e791 > _e649)) {
let _e798 = (_e773 / vec2(max(_e771, (_e774 + 0.0001f))));
phi_5759_ = _e791;
phi_5753_ = _e787;
phi_5747_ = _e761;
phi_5741_ = (vec3<f32>(_e798.x, _e798.y, (sqrt(max((1f - dot(_e798, _e798)), 0f)) + 0.1f)) + (_e727 * 0.5f));
}
let _e810 = phi_5759_;
let _e812 = phi_5753_;
let _e814 = phi_5747_;
let _e816 = phi_5741_;
local_6 = _e816;
local_7 = _e814;
local_8 = _e814;
local_9 = _e812;
local_10 = _e812;
local_11 = _e812;
local_12 = _e812;
continue;
continuing {
let _e817 = (_e657 + 1i);
phi_5715_ = _e810;
phi_5710_ = _e742;
phi_5708_ = _e744;
phi_5706_ = _e746;
phi_5703_ = _e817;
phi_5757_ = _e812;
phi_5751_ = _e814;
phi_5745_ = _e816;
phi_5740_ = _e740;
break if !((_e817 < 6i));
}
}
let _e821 = local_1;
let _e823 = sqrt(max(_e821, 0f));
let _e825 = local_2;
let _e830 = smoothstep(0f, (1.3194689f / _e533), (sqrt(max(_e825, 0f)) - _e823));
let _e831 = (1f - _e830);
let _e832 = sin(_e638);
let _e835 = ((0.2f * smoothstep(0.25f, 0.95f, _e832)) + 0.001f);
let _e837 = make[2u];
let _e843 = abs((fract((_e644 * 0.4774648f)) - 0.5f));
let _e849 = (_e837 * (1f - smoothstep((0.35f * _e835), (_e835 + _e526), ((_e843 * 2.0943952f) * _e832))));
let _e851 = local_3;
let _e853 = local_4;
let _e856 = make[1u];
let _e865 = local_5;
let _e868 = make[2u];
let _e874 = make[1u];
let _e886 = make[0u];
let _e891 = pfL;
param_51 = normalize(((_e634 + (((((((_e851 - _e853) * _e856) * 0.55f) * smoothstep(0f, 0.5f, _e831)) * (1f - smoothstep(0.6f, 1f, _e831))) + (((_e634 - _e865) * 0.5f) * _e868)) / vec3(_e534))) + vec3<f32>(0f, 0f, 0.001f)));
param_52 = _e519;
param_53 = (((_e542 * (1f - ((0.55f * _e874) * _e830))) * (1f - (0.75f * _e849))) * mix(1f, (0.5f + (0.5f * smoothstep(0.1f, 0.5f, (_e823 / _e534)))), clamp((_e886 * 6f), 0f, 1f)));
let _e902 = pfLit_f((&param_51), (&param_52), (&param_53));
let _e903 = (_e543 * (0.25f + (0.75f * smoothstep(-0.9f, 1f, dot(_e634, vec3<f32>(_e891.x, _e891.y, 0.5f))))));
let _e905 = body[2u];
let _e911 = make[1u];
let _e919 = local_6;
let _e922 = local_7;
param_54 = normalize(_e919);
param_55 = _e519;
param_56 = (_e542 * (0.85f + (0.6f * _e922)));
let _e926 = pfLit_f((&param_54), (&param_55), (&param_56));
let _e928 = local_8;
let _e933 = (*col_2);
let _e935 = local_9;
let _e937 = local_10;
let _e939 = local_11;
param_57 = _e520;
param_58 = 1f;
param_59 = _e526;
let _e942 = pfIn_f((&param_57), (&param_58), (&param_59));
let _e944 = local_12;
let _e946 = pfR;
(*col_2) = mix(_e933, mix((_e902 + (((_e903 * (0.25f + (0.75f * _e905))) * mix(1f, (0.3f + (1.1f * _e831)), _e911)) * (1f - (0.6f * _e849)))), (_e926 + (_e903 * (0.3f + (0.9f * _e928)))), vec3<f32>(_e935, _e937, _e939)), vec3((max(_e942, _e944) * step(0.003f, _e946))));
return;
}
fn pfBig_f() -> f32 {
let _e488 = given.uOwn[3i];
return exp2((0.4f * _e488));
}
fn pfWorld_ff(o_2: ptr<function, f32>, low_1: ptr<function, f32>, here_1: ptr<function, f32>, high_1: ptr<function, f32>) -> f32 {
var phi_5694_: f32;
let _e490 = (*o_2);
if (_e490 < 0f) {
let _e492 = (*here_1);
let _e493 = (*low_1);
let _e494 = (*o_2);
phi_5694_ = mix(_e492, _e493, -(_e494));
} else {
let _e497 = (*here_1);
let _e498 = (*high_1);
let _e499 = (*o_2);
phi_5694_ = mix(_e497, _e498, _e499);
}
let _e502 = phi_5694_;
return _e502;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
let _e492 = (*p_3);
let _e493 = floor(_e492);
let _e494 = (*p_3);
let _e495 = fract(_e494);
f = ((_e495 * _e495) * (vec2<f32>(3f, 3f) - (_e495 * 2f)));
param_60 = _e493;
let _e500 = hash21_f((&param_60));
param_61 = (_e493 + vec2<f32>(1f, 0f));
let _e502 = hash21_f((&param_61));
let _e504 = f[0u];
param_62 = (_e493 + vec2<f32>(0f, 1f));
let _e507 = hash21_f((&param_62));
param_63 = (_e493 + vec2<f32>(1f, 1f));
let _e509 = hash21_f((&param_63));
let _e510 = f[0u];
let _e513 = f[1u];
return mix(mix(_e500, _e502, _e504), mix(_e507, _e509, _e510), _e513);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e487 = (*a);
let _e488 = cos(_e487);
let _e489 = (*a);
let _e490 = sin(_e489);
return mat2x2<f32>(vec2<f32>(_e488, -(_e490)), vec2<f32>(_e490, _e488));
}
fn pfHead_f(col_3: ptr<function, vec3<f32>>, d_1: ptr<function, vec2<f32>>, build: ptr<function, vec4<f32>>) {
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var g: vec2<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var y: vec2<f32>;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: vec2<f32>;
var param_84: vec3<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var phi_5794_: f32;
var phi_5795_: f32;
var phi_5796_: vec2<f32>;
var phi_5797_: vec2<f32>;
var phi_5798_: vec2<f32>;
let _e521 = pfK;
let _e522 = f32(_e521);
let _e524 = (*build)[2u];
let _e526 = (*build)[3u];
param_64 = -(_e526);
let _e528 = rot_f((&param_64));
let _e529 = (*d_1);
(*d_1) = ((_e528 * _e529) / vec2(_e524));
let _e533 = (*d_1);
let _e535 = (*d_1)[1u];
let _e537 = (*d_1)[1u];
let _e541 = (*d_1)[0u];
(*d_1)[0u] = (_e541 + (((0.3f * _e535) * _e537) - 0.08f));
let _e543 = (_e528 * vec2<f32>(-0.66f, 0.7f));
pfL = normalize(vec3<f32>(_e543.x, _e543.y, 0.3f));
let _e548 = (*d_1)[1u];
let _e549 = clamp(_e548, -0.74f, 0.74f);
param_65 = (_e549 + 0.1f);
let _e551 = pfSq_f((&param_65));
let _e554 = pfOn;
let _e561 = (0.27f * sqrt((1f - ((0.8f * _e549) * _e549))));
let _e562 = (*d_1)[0u];
let _e565 = (*d_1)[1u];
let _e569 = (vec2<f32>((abs(_e562) - ((0.21f + (0.07f * _e551)) + (0.04f * _e554))), (_e565 - _e549)) / vec2(_e561));
let _e570 = length(_e569);
let _e571 = pfPx;
param_66 = _e570;
param_67 = 1f;
param_68 = (_e571 / (_e524 * _e561));
let _e574 = pfIn_f((&param_66), (&param_67), (&param_68));
let _e575 = (*d_1)[0u];
let _e578 = (*d_1)[0u];
let _e582 = (_e569 * vec2<f32>(select(-1f, 1f, (_e578 > 0f)), 1f));
let _e590 = pfTint_f();
let _e591 = pfFire_f();
let _e592 = pfL;
param_69 = clamp(((dot(vec3<f32>(_e582.x, _e582.y, sqrt(max((1f - (_e570 * _e570)), 0f))), _e592) * 0.7f) + 0.4f), 0f, 1f);
let _e597 = pfSq_f((&param_69));
let _e602 = ((0.18f + (1.4f * _e597)) * (0.45f + (0.55f * smoothstep(0f, 0.2f, abs(_e575)))));
let _e603 = (*col_3);
let _e606 = pfLamp;
(*col_3) = mix(_e603, (((_e590 * vec3<f32>(0.3f, 0.18f, 0.16f)) * _e602) * _e606), vec3(_e574));
let _e611 = (*d_1);
param_70 = ((_e611 * 3.3f) + vec2((_e522 * 5f)));
let _e616 = noise_f((&param_70));
param_71 = 0.98f;
param_72 = 1.12f;
param_73 = _e570;
let _e621 = pfOff_f((&param_71), (&param_72), (&param_73));
let _e625 = given.uOwn[2i];
param_74 = _e625;
param_75 = 0.1f;
param_76 = 1f;
param_77 = 1.5f;
let _e626 = pfWorld_ff((&param_74), (&param_75), (&param_76), (&param_77));
let _e627 = (((1.25f - (smoothstep(0.55f, 1f, _e570) * (0.2f + (0.75f * _e616)))) * _e621) * _e626);
if (_e570 < 1.12f) {
phi_5794_ = 0f;
loop {
let _e630 = phi_5794_;
let _e633 = pfBig_f();
param_78 = _e633;
let _e634 = pfSq_f((&param_78));
let _e635 = ((11f - (3f * _e630)) / _e634);
param_79 = (0.5f * _e630);
let _e637 = rot_f((&param_79));
let _e638 = (*d_1);
g = ((((_e637 * _e638) * _e635) + vec2((_e522 * 3.7f))) + vec2(_e630));
let _e647 = g[1u];
let _e648 = floor(_e647);
let _e655 = g[0u];
g[0u] = (_e655 + (0.5f * (_e648 - (floor((_e648 / 2f)) * 2f))));
let _e657 = g;
param_80 = (floor(_e657) + vec2(_e522));
let _e661 = hash21_f((&param_80));
let _e668 = (0.4f * _e630);
let _e673 = max(((0.36f + (0.13f * fract((_e661 * 43f)))) * smoothstep((_e661 - 0.1f), (_e661 + 0.15f), (_e627 * (1f - _e668)))), 0.05f);
let _e674 = pfPx;
let _e678 = g;
let _e690 = (((fract(_e678) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(fract((_e661 * 61f)), fract((_e661 * 91f))) - vec2<f32>(0.5f, 0.5f)) * 0.26f)) / vec2(_e673));
param_81 = (_e661 * 3f);
let _e692 = rot_f((&param_81));
y = (_e692 * _e690);
let _e694 = dot(_e690, _e690);
let _e697 = y[0u];
let _e699 = y[0u];
let _e702 = y[1u];
let _e704 = y[1u];
let _e710 = (sqrt(_e694) * (1f + (((((0.6f * _e697) * _e699) * _e702) * _e704) / ((_e694 * _e694) + 0.01f))));
let _e714 = sqrt(max((1f - (_e710 * _e710)), 0f));
param_82 = vec3<f32>(_e690.x, _e690.y, _e714);
param_83 = _e690;
param_84 = ((_e590 * (0.6f + _e668)) * (0.7f + (0.5f * fract((_e661 * 17f)))));
let _e725 = pfLit_f((&param_82), (&param_83), (&param_84));
let _e733 = pfLamp;
let _e735 = given.uKeys;
let _e740 = given.uTexture;
param_85 = fract((_e661 * 29f));
let _e743 = pfSq_f((&param_85));
param_86 = _e743;
let _e744 = pfSq_f((&param_86));
let _e751 = (*col_3);
param_87 = _e710;
param_88 = 1f;
param_89 = ((_e674 * _e635) / (_e524 * _e673));
let _e753 = pfIn_f((&param_87), (&param_88), (&param_89));
(*col_3) = mix(_e751, ((((_e725 * (0.3f + (0.7f * _e714))) + ((_e591 * _e714) * (0.3f + _e661))) + ((_e733 * (((_e735 * step(0.86f, _e661)) * 0.5f) + ((_e740 * _e744) * 0.35f))) * _e714)) * _e602), vec3(((_e753 * step(0.06f, _e673)) * step(0.02f, _e627))));
continue;
continuing {
let _e760 = (_e630 + 1f);
phi_5794_ = _e760;
break if !((_e760 < 2f));
}
}
}
let _e763 = pfK;
if (_e763 == 3i) {
let _e766 = given.uTravel;
phi_5795_ = (0.4f * sin((_e766 * 0.16f)));
} else {
phi_5795_ = 0f;
}
let _e771 = phi_5795_;
let _e772 = pfK;
let _e775 = pfOn;
param_90 = _e625;
param_91 = 0f;
param_92 = 1f;
param_93 = 1.15f;
let _e779 = pfWorld_ff((&param_90), (&param_91), (&param_92), (&param_93));
let _e781 = pfBig_f();
let _e782 = (((select(0.36f, 0.24f, (_e772 == 2i)) * (1f + (0.1f * _e775))) * _e779) * _e781);
let _e783 = pfK;
if (_e783 == 0i) {
phi_5798_ = vec2<f32>(0.22f, 0.34f);
} else {
let _e785 = pfK;
if (_e785 == 1i) {
phi_5797_ = vec2<f32>(-0.26f, 0.42f);
} else {
let _e787 = pfK;
if (_e787 == 3i) {
phi_5796_ = vec2<f32>((0.1f - ((0.3f * _e771) * _e771)), _e771);
} else {
phi_5796_ = vec2<f32>(-0.1f, 0.4f);
}
let _e794 = phi_5796_;
phi_5797_ = _e794;
}
let _e796 = phi_5797_;
phi_5798_ = _e796;
}
let _e798 = phi_5798_;
let _e799 = (_e533 - _e798);
let _e813 = (*col_3);
(*col_3) = (_e813 * (1f - (((0.6f * exp(((-(dot(_e799, _e799)) / ((_e782 * _e782) + 0.001f)) * 0.6f))) * _e574) * clamp((_e782 * 9f), 0f, 1f))));
pfQ = (_e799 * _e524);
pfR = (_e782 * _e524);
pfRoll = (_e771 * 2.7777777f);
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_364_: bool;
var phi_371_: bool;
var phi_378_: bool;
let _e488 = (*uv)[0u];
let _e489 = (_e488 < 0f);
phi_364_ = _e489;
if !(_e489) {
let _e491 = (*uv)[0u];
phi_364_ = (_e491 > 1f);
}
let _e494 = phi_364_;
phi_371_ = _e494;
if !(_e494) {
let _e497 = (*uv)[1u];
phi_371_ = (_e497 < 0f);
}
let _e500 = phi_371_;
phi_378_ = _e500;
if !(_e500) {
let _e503 = (*uv)[1u];
phi_378_ = (_e503 > 1f);
}
let _e506 = phi_378_;
if _e506 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e507 = (*uv);
let _e508 = textureSample(uMapT, uMapS, _e507);
return _e508;
}
fn pfHear_f(k: ptr<function, i32>, at: ptr<function, vec2<f32>>) {
var param_94: vec2<f32>;
var phi_5695_: f32;
var phi_5696_: f32;
var phi_5697_: f32;
var phi_5698_: f32;
let _e489 = (*k);
if (_e489 == 0i) {
let _e492 = given.uDrone;
phi_5698_ = _e492;
} else {
let _e493 = (*k);
if (_e493 == 1i) {
let _e496 = given.uPad;
phi_5697_ = _e496;
} else {
let _e497 = (*k);
if (_e497 == 2i) {
let _e500 = given.uTexture;
phi_5696_ = _e500;
} else {
let _e501 = (*k);
if (_e501 == 3i) {
let _e504 = given.uPhrase;
phi_5695_ = _e504;
} else {
let _e506 = given.uHits;
let _e508 = given.uCue;
phi_5695_ = clamp((_e506 + (0.5f * _e508)), 0f, 1f);
}
let _e513 = phi_5695_;
phi_5696_ = _e513;
}
let _e515 = phi_5696_;
phi_5697_ = _e515;
}
let _e517 = phi_5697_;
phi_5698_ = _e517;
}
let _e519 = phi_5698_;
let _e520 = (*k);
pfK = _e520;
let _e523 = (*at)[0u];
let _e527 = (*at)[1u];
param_94 = vec2<f32>((0.5f + (_e523 * 0.5555556f)), (0.5f - _e527));
let _e530 = piece_f((&param_94));
pfOn = clamp(((0.75f * _e519) + (0.4f * _e530.w)), 0f, 1f);
return;
}
fn pfFilament_f(col_4: ptr<function, vec3<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, build_1: ptr<function, vec4<f32>>) {
var ab: vec2<f32>;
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
var param_105: f32;
let _e502 = (*b_1);
let _e503 = (*a_1);
let _e504 = (_e502 - _e503);
ab = _e504;
let _e506 = ab[1u];
let _e509 = ab[0u];
let _e510 = vec2<f32>(-(_e506), _e509);
let _e511 = pfP;
let _e512 = (*a_1);
let _e513 = (_e511 - _e512);
let _e515 = (*build_1)[0u];
let _e516 = (*build_1)[0u];
let _e520 = given.uOwn[4i];
param_95 = _e520;
param_96 = -(_e516);
param_97 = 0f;
param_98 = 0.2f;
let _e521 = pfWorld_ff((&param_95), (&param_96), (&param_97), (&param_98));
let _e522 = (_e515 + _e521);
let _e523 = (4f * _e522);
let _e524 = dot(_e504, _e504);
let _e527 = clamp((dot(_e513, _e504) / _e524), 0f, 1f);
let _e540 = clamp((_e527 - (((_e522 * 2f) * (1f - (2f * _e527))) * (((_e523 * _e527) * (1f - _e527)) - (dot(_e513, _e510) / _e524)))), 0f, 1f);
let _e547 = (_e513 - ((_e504 * _e540) + (((_e510 * _e523) * _e540) * (1f - _e540))));
let _e549 = (*build_1)[1u];
let _e551 = (_e549 * mix(1.6f, 0.65f, _e540));
let _e556 = clamp((dot(_e547, _e510) / (sqrt(_e524) * _e551)), -1f, 1f);
param_99 = -1f;
param_100 = 1f;
param_101 = _e556;
let _e557 = pfOff_f((&param_99), (&param_100), (&param_101));
let _e558 = pfCoat;
let _e559 = pfFill;
let _e560 = pfLamp;
let _e571 = (_e558 * (_e559 + (_e560 * ((0.04f + ((0.36f * _e557) * _e557)) + ((((0.75f * _e556) * _e556) * _e556) * _e556)))));
let _e572 = pfAir;
let _e575 = pfAir;
let _e584 = pfLamp;
param_102 = ((_e556 + 0.5f) * 6f);
let _e588 = pfSq_f((&param_102));
let _e594 = (*col_4);
param_103 = length(_e547);
param_104 = _e551;
let _e596 = pfPx;
param_105 = _e596;
let _e597 = pfIn_f((&param_103), (&param_104), (&param_105));
(*col_4) = mix(_e594, (mix(_e571, (((_e571 * _e572) * 1.5f) + (_e575 * 0.12f)), vec3((1f - smoothstep(0.2f, 1f, (_e540 - (0.15f * _e556)))))) + (((_e584 * 0.5f) * exp(-(_e588))) * _e540)), vec3(_e597));
return;
}
fn pfVisitor_f(col_5: ptr<function, vec3<f32>>) {
var param_106: f32;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var b_2: vec2<f32>;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var phi_5805_: f32;
let _e505 = pfP;
let _e508 = given.uOwn[7i];
let _e516 = given.uTime;
let _e525 = ((_e505 - vec2<f32>((0.66f + (1.2f * max(-(_e508), 0f))), 0.15f)) - vec2<f32>((0.012f * sin((_e516 * 0.23f))), (0.018f * sin(((_e516 * 0.31f) + 1f)))));
let _e528 = given.uOwn[1i];
param_106 = _e528;
param_107 = vec3<f32>(0.85f, 0.86f, 0.82f);
param_108 = vec3<f32>(0.98f, 0.5f, 0.06f);
param_109 = vec3<f32>(0.85f, 0.16f, 0.03f);
let _e529 = pfWorld_f((&param_106), (&param_107), (&param_108), (&param_109));
let _e531 = given.uCue;
phi_5805_ = 0f;
loop {
let _e541 = phi_5805_;
param_110 = (((0.5f + ((1.2f * _e531) * (1f - _e531))) + (0.02f * sin((_e516 * 0.9f)))) + (0.7f * _e541));
let _e544 = rot_f((&param_110));
let _e549 = length((((_e544 * (_e525 - vec2<f32>(-0.02f, 0.14f))) - vec2<f32>(0f, 0.24f)) * vec2<f32>(11.764706f, 3.7037036f)));
let _e550 = (*col_5);
let _e551 = (*col_5);
let _e553 = pfLamp;
param_111 = ((_e549 - 0.9f) * 4f);
let _e556 = pfSq_f((&param_111));
let _e562 = pfDay;
param_112 = 0.6f;
param_113 = 1.3f;
param_114 = _e549;
let _e566 = pfOff_f((&param_112), (&param_113), (&param_114));
let _e567 = pfDay;
(*col_5) = mix(_e550, ((_e551 * 0.6f) + ((_e553 * (0.22f + (0.5f * exp(-(_e556))))) * (0.7f + _e562))), vec3((_e566 * (0.45f + (0.3f * _e567)))));
continue;
continuing {
let _e573 = (_e541 + 1f);
phi_5805_ = _e573;
break if !((_e573 < 2f));
}
}
param_115 = 0.62f;
let _e576 = rot_f((&param_115));
b_2 = (_e576 * _e525);
let _e579 = b_2[0u];
let _e581 = b_2[0u];
let _e584 = b_2[1u];
b_2[1u] = (_e584 + ((0.5f * _e579) * _e581));
let _e586 = b_2[0u];
let _e587 = (_e586 * 2.5f);
let _e588 = b_2[1u];
let _e591 = (_e588 / (0.26f - (_e586 * 0.065f)));
let _e594 = b_2;
param_116 = ((_e594 * 13f) / vec2((length(_e594) + 0.1f)));
let _e600 = noise_f((&param_116));
let _e603 = (length(vec2<f32>(_e587, _e591)) + (0.05f * (_e600 - 0.5f)));
let _e606 = (_e587 + ((0.12f * _e591) * _e591));
param_117 = 0f;
param_118 = 0.28f;
param_119 = _e606;
let _e611 = pfOff_f((&param_117), (&param_118), (&param_119));
let _e617 = pfFill;
let _e618 = pfLamp;
let _e635 = pfLamp;
let _e644 = (*col_5);
param_120 = 0.7f;
param_121 = 1.25f;
param_122 = _e603;
let _e645 = pfOff_f((&param_120), (&param_121), (&param_122));
(*col_5) = mix(_e644, ((mix(mix(vec3<f32>(0.95f, 0.82f, 0.6f), vec3<f32>(0.02f, 0.01f, 0.01f), vec3(smoothstep(-0.8f, -0.46f, _e606))), _e529, vec3(((smoothstep(-0.36f, -0.08f, _e606) * _e611) + smoothstep(0.42f, 0.7f, _e606)))) * (_e617 + (_e618 * (0.06f + (0.8f * clamp((((0.4f - (_e586 * 0.85f)) + (0.62f * _e591)) + (0.2f * sqrt(max((1f - (_e603 * _e603)), 0f)))), 0f, 1f)))))) + ((((_e635 * _e529) * 0.8f) * smoothstep(0.62f, 1.05f, _e603)) * smoothstep(-0.5f, 0.8f, (_e591 - _e586)))), vec3(_e645));
return;
}
fn pfPetal_f(col_6: ptr<function, vec3<f32>>, polar: ptr<function, vec2<f32>>, shape: ptr<function, vec3<f32>>, deep: ptr<function, vec3<f32>>, pale: ptr<function, vec3<f32>>, seed_1: ptr<function, f32>) {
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
let _e510 = (*seed_1);
let _e512 = (0.02f + (0.004f * _e510));
let _e514 = (*polar)[1u];
let _e516 = (*shape)[2u];
let _e517 = (_e514 / _e516);
let _e519 = (*polar)[0u];
let _e521 = (*shape)[0u];
let _e524 = (*shape)[1u];
let _e526 = (*polar)[1u];
let _e528 = (*seed_1);
let _e533 = (((_e519 - _e521) / _e524) + (0.05f * sin(((_e526 * 7f) + (_e528 * 5f)))));
param_123 = min(_e517, 1f);
let _e535 = pfSq_f((&param_123));
param_124 = _e535;
let _e536 = pfSq_f((&param_124));
let _e539 = (sqrt((1f - _e536)) + 0.001f);
let _e541 = (abs(_e533) / _e539);
let _e542 = (*shape)[1u];
let _e543 = (*polar)[1u];
let _e547 = (_e512 / (((_e542 * _e543) * _e539) + 0.02f));
param_125 = _e541;
param_126 = 1f;
param_127 = _e547;
let _e548 = pfIn_f((&param_125), (&param_126), (&param_127));
param_128 = _e517;
param_129 = 1f;
param_130 = _e512;
let _e549 = pfIn_f((&param_128), (&param_129), (&param_130));
let _e552 = (*seed_1);
let _e555 = (*polar)[1u];
let _e560 = (0.5f + (0.5f * sin((((_e533 * 4.5f) + (_e552 * 3f)) + (_e555 * 1.5f)))));
let _e567 = (*deep);
let _e568 = (*pale);
param_131 = smoothstep(0.46f, 1.06f, (_e517 + (0.1f * _e560)));
let _e572 = pfSq_f((&param_131));
param_132 = 0.5f;
param_133 = 1.1f;
param_134 = _e517;
let _e579 = pfOff_f((&param_132), (&param_133), (&param_134));
let _e583 = (*seed_1);
let _e587 = (*pale);
param_135 = 1f;
param_136 = (1.4f + _e547);
param_137 = _e541;
let _e595 = pfOff_f((&param_135), (&param_136), (&param_137));
param_138 = 0.97f;
param_139 = 1.02f;
param_140 = _e517;
let _e597 = pfOff_f((&param_138), (&param_139), (&param_140));
let _e600 = (*col_6);
(*col_6) = (_e600 * (1f - ((0.45f * _e595) * _e597)));
let _e602 = (*col_6);
(*col_6) = mix(_e602, ((((mix(_e567, _e568, vec3(_e572)) * (0.6f + (0.4f * _e560))) * (1f - ((0.14f * (0.5f + (0.5f * sin(((_e533 * 47f) + (3f * _e560)))))) * _e579))) * select(1f, 0.82f, (_e583 > 2.5f))) + (((_e587 * 0.5f) * smoothstep(0.8f, 0.99f, _e541)) * smoothstep(0.3f, 0.9f, _e517))), vec3((_e548 * _e549)));
return;
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e487 = (*k_1);
(*k_1) = clamp(_e487, 0f, 4f);
let _e489 = (*k_1);
let _e491 = i32(floor(_e489));
let _e494 = given.uKind[_e491];
let _e499 = given.uKind[min((_e491 + 1i), 4i)];
let _e500 = (*k_1);
return mix(_e494, _e499, vec3(fract(_e500)));
}
fn pfLights_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_141: f32;
var param_142: f32;
var param_143: f32;
var d_2: vec2<f32>;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var phi_5763_: vec3<f32>;
var phi_5762_: f32;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e498 = given.uKind[0i];
let _e503 = given.uKind[1i];
param_141 = -0.5f;
param_142 = 0.45f;
let _e507 = (*p_4)[1u];
param_143 = _e507;
let _e508 = pfOff_f((&param_141), (&param_142), (&param_143));
phi_5763_ = mix(((_e498 * _e498) * 0.12f), ((_e503 * _e503) * 0.5f), vec3(_e508));
phi_5762_ = 0f;
loop {
let _e512 = phi_5763_;
let _e514 = phi_5762_;
local_13 = _e512;
if (_e514 < 17f) {
let _e523 = (0.035f + (0.1f * fract(((_e514 * 0.381f) + 0.1f))));
let _e524 = (*p_4);
let _e534 = given.uTime;
let _e544 = ((_e524 - vec2<f32>(((1.9f * fract(((_e514 * 0.618f) + 0.2f))) - 0.95f), ((0.85f * fract((_e514 * 0.7549f))) - 0.36f))) - (vec2<f32>(sin(((_e534 * 0.11f) + _e514)), cos(((_e534 * 0.09f) + (2f * _e514)))) * 0.03f));
d_2 = _e544;
let _e545 = length(_e544);
param_144 = (fract((_e514 * 0.43f)) * 4f);
let _e553 = kindColour_f((&param_144));
let _e557 = given.uPad;
let _e561 = (*p_4)[0u];
let _e563 = d_2[0u];
let _e567 = (*p_4)[1u];
let _e570 = d_2[1u];
param_145 = vec2<f32>((0.5f + ((_e561 - _e563) * 0.5555556f)), ((0.5f - _e567) + _e570));
let _e573 = piece_f((&param_145));
param_146 = _e545;
param_147 = _e523;
param_148 = 0.006f;
let _e578 = pfIn_f((&param_146), (&param_147), (&param_148));
local_14 = (_e512 + (((((_e553 * _e553) * (0.3f + (0.7f * fract((_e514 * 0.291f))))) * ((0.85f + (0.5f * _e557)) + (1.2f * _e573.w))) * _e578) * (0.45f + (0.5f * smoothstep((0.6f * _e523), _e523, _e545)))));
continue;
} else {
break;
}
continuing {
let _e591 = local_14;
phi_5763_ = _e591;
phi_5762_ = (_e514 + 1f);
}
}
let _e588 = local_13;
return _e588;
}
fn pfZoom_f(near: ptr<function, vec3<f32>>, far: ptr<function, vec3<f32>>) {
var z: vec3<f32>;
var param_149: f32;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
let _e495 = given.uOwn[5i];
param_149 = _e495;
let _e496 = (*near);
param_150 = _e496;
param_151 = vec3<f32>(0f, 0f, 1f);
let _e497 = (*far);
param_152 = _e497;
let _e498 = pfWorld_f((&param_149), (&param_150), (&param_151), (&param_152));
z = _e498;
let _e499 = pfP;
let _e501 = z[2u];
pfP = ((_e499 / vec2(_e501)) + _e498.xy);
let _e508 = given.uRes[1u];
let _e509 = z[2u];
pfPx = (0.8f / (_e508 * _e509));
return;
}
fn pfInFlower_f(col_7: ptr<function, vec3<f32>>) {
var param_153: vec3<f32>;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: vec3<f32>;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var param_162: vec3<f32>;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var d_3: vec2<f32>;
var param_177: vec3<f32>;
var param_178: vec2<f32>;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: f32;
var param_183: vec3<f32>;
var param_184: vec2<f32>;
var param_185: vec3<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: vec2<f32>;
var param_191: vec3<f32>;
var param_192: vec3<f32>;
var param_193: vec3<f32>;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: vec2<f32>;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: vec3<f32>;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: vec2<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: vec3<f32>;
var param_208: vec2<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: f32;
var param_213: vec3<f32>;
var b_3: vec2<f32>;
var param_214: vec3<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec4<f32>;
var param_218: i32;
var param_219: vec2<f32>;
var param_220: vec3<f32>;
var param_221: vec2<f32>;
var param_222: vec4<f32>;
var phi_5808_: vec3<f32>;
var phi_5807_: vec3<f32>;
var phi_5806_: vec3<f32>;
var phi_5809_: f32;
var phi_5819_: f32;
var phi_5818_: i32;
var phi_5824_: vec2<f32>;
var phi_5822_: i32;
var phi_5825_: f32;
var phi_5823_: vec2<f32>;
var phi_5821_: i32;
var local_15: i32;
var local_16: vec2<f32>;
var local_17: vec2<f32>;
var local_18: i32;
param_153 = vec3<f32>(-0.26f, 0.06f, 1.5f);
param_154 = vec3<f32>(0.04f, -0.03f, 0.76f);
pfZoom_f((&param_153), (&param_154));
let _e564 = pfP;
let _e567 = given.uOwn[0i];
param_155 = _e567;
param_156 = vec3<f32>(0.36f, 0.46f, 0.85f);
param_157 = vec3<f32>(1.5f, 1.2f, 0.8f);
param_158 = vec3<f32>(1.5f, 1.42f, 1.25f);
let _e568 = pfWorld_f((&param_155), (&param_156), (&param_157), (&param_158));
let _e570 = given.uPad;
let _e574 = given.uLevel;
let _e578 = pfDay;
pfLamp = ((_e568 * ((0.95f + (0.25f * _e570)) + (0.1f * _e574))) + (vec3<f32>(0.3f, 0.3f, 0.3f) * _e578));
param_159 = _e567;
param_160 = vec3<f32>(0.04f, 0.05f, 0.12f);
param_161 = vec3<f32>(0.16f, 0.065f, 0.085f);
param_162 = vec3<f32>(0.42f, 0.36f, 0.36f);
let _e581 = pfWorld_f((&param_159), (&param_160), (&param_161), (&param_162));
let _e582 = pfDay;
pfFill = (_e581 + (vec3<f32>(0.06f, 0.06f, 0.06f) * _e582));
pfCoat = vec3<f32>(0.86f, 0.9f, 0.58f);
param_163 = _e567;
param_164 = vec3<f32>(0.06f, 0.1f, 0.26f);
param_165 = vec3<f32>(2f, 1.45f, 0.85f);
param_166 = vec3<f32>(2.2f, 2.2f, 2.1f);
let _e585 = pfWorld_f((&param_163), (&param_164), (&param_165), (&param_166));
let _e586 = pfLamp;
let _e587 = (_e586 * 0.8f);
let _e590 = given.uOwn[1i];
param_167 = _e590;
param_168 = vec3<f32>(0.03f, 0.08f, 0.1f);
param_169 = vec3<f32>(0.13f, 0.004f, 0.04f);
param_170 = vec3<f32>(0.14f, 0.006f, 0.003f);
let _e591 = pfWorld_f((&param_167), (&param_168), (&param_169), (&param_170));
let _e592 = (_e591 * _e587);
param_171 = _e590;
param_172 = vec3<f32>(0.9f, 0.98f, 0.9f);
param_173 = vec3<f32>(1.22f, 0.33f, 0.48f);
param_174 = vec3<f32>(1f, 0.17f, 0.04f);
let _e593 = pfWorld_f((&param_171), (&param_172), (&param_173), (&param_174));
let _e594 = (_e593 * _e587);
let _e597 = given.uOwn[7i];
phi_5808_ = _e585;
phi_5807_ = _e594;
phi_5806_ = _e592;
if (_e597 != 0f) {
let _e601 = given.uKind[0i];
let _e602 = (_e601 * _e601);
let _e605 = given.uKind[1i];
let _e609 = abs(_e597);
let _e611 = vec3((0.9f * _e609));
let _e616 = pfLamp;
let _e619 = given.uKind[3i];
let _e622 = vec3(max(_e597, 0f));
pfLamp = mix(_e616, mix(vec3<f32>(1.25f, 1.18f, 1.05f), (_e619 * 1.4f), _e622), vec3((0.7f * _e609)));
let _e627 = pfFill;
pfFill = mix(_e627, mix(vec3<f32>(0.5f, 0.47f, 0.44f), ((_e602 * 0.2f) + vec3<f32>(0.02f, 0.02f, 0.02f)), _e622), vec3((0.8f * _e609)));
phi_5808_ = mix(_e585, vec3<f32>(1.75f, 1.6f, 1.36f), vec3(max(-(_e597), 0f)));
phi_5807_ = mix(_e594, (((_e605 * _e605) * 1.3f) * _e587), _e611);
phi_5806_ = mix(_e592, ((_e602 * 0.45f) * _e587), _e611);
}
let _e639 = phi_5808_;
let _e641 = phi_5807_;
let _e643 = phi_5806_;
pfAir = mix(_e643, _e641, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e646 = length((_e564 - vec2<f32>(0.3f, 0.35f)));
(*col_7) = (_e639 * (0.55f + (0.6f * exp((_e646 * -2f)))));
if (_e597 > 0f) {
let _e654 = (*col_7);
param_175 = _e564;
let _e655 = pfLights_f((&param_175));
(*col_7) = mix(_e654, _e655, vec3(max(_e597, 0f)));
}
if (_e597 < 0f) {
let _e660 = (*col_7);
param_176 = (_e564 * 130f);
let _e662 = noise_f((&param_176));
(*col_7) = mix(_e660, (vec3<f32>(1.75f, 1.6f, 1.36f) * (0.9f + (0.1f * _e662))), vec3(max(-(_e597), 0f)));
}
let _e670 = (_e564 - vec2<f32>(0.02f, -1.05f));
d_3 = _e670;
let _e672 = d_3[0u];
let _e674 = d_3[1u];
let _e678 = given.uTime;
let _e684 = given.uLow;
let _e686 = (_e678 * 0.47f);
let _e691 = vec2<f32>(((atan2(_e672, (_e674 + 0.00001f)) - (0.012f * sin((_e678 * 0.19f)))) - ((0.02f * _e684) * sin(_e686))), length(_e670));
let _e694 = given.uOwn[6i];
if (_e694 > 0f) {
phi_5809_ = 0f;
loop {
let _e697 = phi_5809_;
if (_e697 < 7f) {
let _e716 = (*col_7);
param_177 = _e716;
param_178 = _e691;
param_179 = vec3<f32>(((-0.95f + (0.31f * _e697)) + (0.1f * sin((_e697 * 5f)))), (0.12f * max(_e694, 0f)), (1.45f + (0.2f * sin((_e697 * 2.4f)))));
param_180 = (_e643 * 0.75f);
param_181 = (_e641 * 0.75f);
param_182 = (6f + (0.3f * _e697));
pfPetal_f((&param_177), (&param_178), (&param_179), (&param_180), (&param_181), (&param_182));
let _e717 = param_177;
(*col_7) = _e717;
continue;
} else {
break;
}
continuing {
phi_5809_ = (_e697 + 1f);
}
}
}
let _e719 = max(_e694, 0f);
let _e728 = vec3<f32>(1f, (1f - (0.66f * _e719)), ((1f + (0.04f * _e719)) - (0.62f * max(-(_e694), 0f))));
let _e730 = (*col_7);
param_183 = _e730;
param_184 = _e691;
param_185 = (vec3<f32>(0.62f, 0.34f, 1.4f) * _e728);
param_186 = _e643;
param_187 = _e641;
param_188 = 4f;
pfPetal_f((&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188));
let _e731 = param_183;
(*col_7) = _e731;
let _e733 = (*col_7);
param_189 = _e733;
param_190 = _e691;
param_191 = (vec3<f32>(-0.12f, 0.4f, 1.6f) * _e728);
param_192 = _e643;
param_193 = _e641;
param_194 = 3f;
pfPetal_f((&param_189), (&param_190), (&param_191), (&param_192), (&param_193), (&param_194));
let _e734 = param_189;
(*col_7) = _e734;
let _e736 = (*col_7);
param_195 = _e736;
param_196 = _e691;
param_197 = (vec3<f32>(0.27f, 0.25f, 1.16f) * _e728);
param_198 = _e643;
param_199 = _e641;
param_200 = 2f;
pfPetal_f((&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200));
let _e737 = param_195;
(*col_7) = _e737;
let _e739 = (*col_7);
param_201 = _e739;
param_202 = _e691;
param_203 = (vec3<f32>(-0.62f, 0.42f, 1.75f) * _e728);
param_204 = _e643;
param_205 = _e641;
param_206 = 1f;
pfPetal_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206));
let _e740 = param_201;
(*col_7) = _e740;
let _e742 = (*col_7);
param_207 = _e742;
param_208 = _e691;
param_209 = (vec3<f32>(1.02f, 0.34f, 1.6f) * _e728);
param_210 = _e643;
param_211 = _e641;
param_212 = 5f;
pfPetal_f((&param_207), (&param_208), (&param_209), (&param_210), (&param_211), (&param_212));
let _e743 = param_207;
(*col_7) = _e743;
let _e744 = pfLamp;
let _e747 = pfDay;
let _e756 = (*col_7);
(*col_7) = (_e756 + ((_e744 * ((0.05f + (0.07f * _e570)) + (0.4f * _e747))) * exp((-2f * length((_e564 - vec2<f32>(-0.62f, 0.7f)))))));
let _e758 = (*col_7);
param_213 = _e758;
pfVisitor_f((&param_213));
let _e759 = param_213;
(*col_7) = _e759;
phi_5819_ = 1000f;
phi_5818_ = 4i;
phi_5824_ = vec2<f32>(0f, 0f);
phi_5822_ = 0i;
loop {
let _e761 = phi_5819_;
let _e763 = phi_5818_;
let _e765 = phi_5824_;
let _e767 = phi_5822_;
let _e768 = f32(_e763);
let _e770 = table_2[_e763];
b_3 = _e770.zw;
let _e780 = given.uBands[(3i * _e763)];
let _e789 = given.uPhrase;
let _e797 = given.uDrone;
let _e805 = b_3[0u];
b_3[0u] = (_e805 + ((((0.007f * sin(((_e678 * 0.27f) + (_e768 * 1.7f)))) + ((0.025f * _e780) * sin(((_e678 * 0.71f) + (_e768 * 2.1f))))) + ((0.014f * _e789) * sin((_e686 - (_e768 * 1.3f))))) + ((0.0015f * _e797) * sin(((_e678 * 5.1f) + _e768)))));
let _e807 = (*col_7);
param_214 = _e807;
let _e809 = table_2[_e763];
param_215 = _e809.xy;
let _e811 = b_3;
param_216 = _e811;
let _e813 = table_3[_e763];
param_217 = _e813;
pfFilament_f((&param_214), (&param_215), (&param_216), (&param_217));
let _e814 = param_214;
(*col_7) = _e814;
let _e815 = b_3;
let _e819 = table_3[_e763][2u];
let _e820 = (distance(_e564, _e815) / _e819);
phi_5825_ = _e761;
phi_5823_ = _e765;
phi_5821_ = _e767;
if (_e820 < _e761) {
let _e822 = b_3;
phi_5825_ = _e820;
phi_5823_ = _e822;
phi_5821_ = _e763;
}
let _e824 = phi_5825_;
let _e826 = phi_5823_;
let _e828 = phi_5821_;
local_15 = _e828;
local_16 = _e826;
local_17 = _e826;
local_18 = _e828;
continue;
continuing {
let _e829 = (_e763 - 1i);
phi_5819_ = _e824;
phi_5818_ = _e829;
phi_5824_ = _e826;
phi_5822_ = _e828;
break if !((_e829 >= 0i));
}
}
let _e833 = local_15;
param_218 = _e833;
let _e835 = local_16;
param_219 = _e835;
pfHear_f((&param_218), (&param_219));
let _e837 = local_17;
let _e839 = (*col_7);
param_220 = _e839;
param_221 = (_e564 - _e837);
let _e841 = local_18;
let _e843 = table_3[_e841];
param_222 = _e843;
pfHead_f((&param_220), (&param_221), (&param_222));
let _e844 = param_220;
(*col_7) = _e844;
return;
}
fn pfRanks_f(col_8: ptr<function, vec3<f32>>, air: ptr<function, vec3<f32>>) {
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var phi_5764_: f32;
var phi_5765_: f32;
let _e496 = given.uTravel;
let _e497 = (_e496 * 0.02f);
let _e499 = pfH[1u];
let _e500 = (_e499 + 0.56f);
phi_5764_ = 0f;
loop {
let _e502 = phi_5764_;
let _e504 = (_e502 + fract(_e497));
let _e505 = (_e504 * 0.2f);
let _e507 = (_e502 - floor(_e497));
let _e512 = ((_e507 - (floor((_e507 / 61f)) * 61f)) + 1f);
param_223 = 0.8f;
param_224 = 1f;
param_225 = _e505;
let _e514 = pfOff_f((&param_223), (&param_224), (&param_225));
let _e518 = given.uOwn[7i];
let _e523 = (_e505 * _e505);
let _e527 = given.uOwn[4i];
let _e530 = (mix(0.07f, 0.3f, _e523) / (1f + (0.4f * _e527)));
let _e533 = pfH[0u];
let _e534 = pfH[0u];
let _e541 = pfSway;
let _e547 = ((_e533 - ((((((0.2f * _e534) + 0.12f) + (0.16f * sin((_e512 * 2.4f)))) + _e541) * _e500) * _e500)) + (_e512 * 0.371f));
let _e550 = floor(((_e547 / _e530) - 0.5f));
phi_5765_ = _e550;
loop {
let _e553 = phi_5765_;
param_226 = vec2<f32>(_e553, _e512);
let _e555 = hash21_f((&param_226));
let _e557 = fract((_e555 * 57.3f));
let _e576 = ((_e547 - ((((_e553 + 0.5f) + (0.4f * (_e555 - 0.5f))) + (((0.5f * (_e557 - 0.5f)) * _e500) * _e500)) * _e530)) / ((mix(0.0055f, 0.032f, _e523) * (0.6f + (0.8f * _e557))) * (1.15f - (0.5f * min(_e500, 1.6f)))));
let _e577 = pfSide;
let _e579 = smoothstep(-1.2f, 1.2f, (_e576 * _e577));
let _e580 = (*air);
let _e584 = pfCoat;
let _e585 = (*air);
let _e591 = pfLamp;
let _e600 = (*col_8);
param_227 = abs(_e576);
param_228 = 1f;
param_229 = mix(0.9f, 0.35f, _e505);
let _e603 = pfIn_f((&param_227), (&param_228), (&param_229));
(*col_8) = mix(_e600, mix((_e580 * (0.5f + (0.6f * _e579))), (_e584 * ((_e585 * (0.04f + (((1.3f * _e579) * _e579) * _e579))) + ((_e591 * 0.018f) * _e579))), vec3((0.35f + (_e504 * 0.120000005f)))), vec3((((smoothstep(0f, 0.2f, _e505) * _e514) * (1f - (0.6f * max(_e518, 0f)))) * max((0.82f * _e603), ((0.12f + (_e504 * 0.024f)) / (1f + ((0.2f * _e576) * _e576)))))));
continue;
continuing {
let _e615 = (_e553 + 1f);
phi_5765_ = _e615;
break if !((_e615 < (_e550 + 1.5f)));
}
}
continue;
continuing {
let _e618 = (_e502 + 1f);
phi_5764_ = _e618;
break if !((_e618 < 5f));
}
}
return;
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e487 = (*x_3);
let _e489 = (clamp(_e487, 0f, 1f) * 15f);
let _e491 = i32(floor(_e489));
let _e494 = given.uBands[_e491];
let _e499 = given.uBands[min((_e491 + 1i), 15i)];
return mix(_e494, _e499, fract(_e489));
}
fn pfInCoat_f(col_9: ptr<function, vec3<f32>>) {
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var p_5: vec2<f32>;
var f_1: vec2<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: vec3<f32>;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: f32;
var param_241: vec3<f32>;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: f32;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: f32;
var param_249: vec3<f32>;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: f32;
var d_4: vec2<f32>;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var at_1: vec2<f32>;
var pc: vec4<f32>;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: vec3<f32>;
var param_266: vec3<f32>;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: vec4<f32>;
var param_274: f32;
var param_275: f32;
var param_276: vec3<f32>;
var param_277: vec4<f32>;
var param_278: f32;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: vec4<f32>;
var param_282: f32;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: vec4<f32>;
var param_286: f32;
var param_287: f32;
var g_1: vec3<f32>;
var at_2: vec3<f32>;
var param_288: i32;
var param_289: vec2<f32>;
var phi_5767_: vec3<f32>;
var phi_5768_: vec3<f32>;
var phi_5769_: f32;
var phi_5773_: vec3<f32>;
var phi_5774_: f32;
var phi_5777_: f32;
var phi_5775_: i32;
var phi_5783_: i32;
var phi_5793_: f32;
var phi_5781_: i32;
var local_19: f32;
var phi_3164_: bool;
var local_20: i32;
var local_21: i32;
var local_22: i32;
var phi_5784_: i32;
var local_23: i32;
var local_24: f32;
var local_25: f32;
var phi_5786_: f32;
var phi_5787_: f32;
var local_26: i32;
var phi_5790_: f32;
var local_27: i32;
param_230 = vec3<f32>(0f, -0.12f, 1.35f);
param_231 = vec3<f32>(0f, 0.2f, 0.78f);
pfZoom_f((&param_230), (&param_231));
let _e555 = pfP;
p_5 = _e555;
pfH = _e555;
let _e558 = given.uOwn[6i];
let _e559 = (_e558 > 0f);
if _e559 {
let _e560 = (_e555 - vec2<f32>(0.06f, -0.6f));
f_1 = _e560;
let _e562 = f_1[0u];
let _e564 = f_1[1u];
pfH = mix(_e555, vec2<f32>(((atan2(_e562, _e564) * 0.6f) + 0.04f), (length(_e560) - 0.5f)), vec2(max(_e558, 0f)));
}
let _e574 = (_e558 < 0f);
if _e574 {
let _e579 = pfH[0u];
pfH[0u] = (_e579 + (0.42f * max(-(_e558), 0f)));
}
let _e583 = given.uOwn[0i];
param_232 = _e583;
param_233 = 0.2f;
param_234 = -0.03f;
param_235 = 0.3f;
let _e584 = pfWorld_ff((&param_232), (&param_233), (&param_234), (&param_235));
pfSun = vec2<f32>(0.33f, _e584);
param_236 = _e583;
param_237 = vec3<f32>(0.34f, 0.5f, 0.78f);
param_238 = vec3<f32>(1.55f, 0.86f, 0.26f);
param_239 = vec3<f32>(1.5f, 1.35f, 1f);
let _e586 = pfWorld_f((&param_236), (&param_237), (&param_238), (&param_239));
let _e588 = given.uPad;
let _e592 = given.uLevel;
let _e596 = pfDay;
pfLamp = ((_e586 * ((1f + (0.35f * _e588)) + (0.15f * _e592))) + (vec3<f32>(0.35f, 0.42f, 0.5f) * _e596));
param_240 = _e583;
param_241 = vec3<f32>(0.05f, 0.1f, 0.19f);
param_242 = vec3<f32>(0.8f, 0.36f, 0.07f);
param_243 = vec3<f32>(0.8f, 0.76f, 0.56f);
let _e599 = pfWorld_f((&param_240), (&param_241), (&param_242), (&param_243));
pfAir = _e599;
param_244 = _e583;
param_245 = vec3<f32>(0.03f, 0.05f, 0.1f);
param_246 = vec3<f32>(0.075f, 0.05f, 0.055f);
param_247 = vec3<f32>(0.28f, 0.3f, 0.32f);
let _e600 = pfWorld_f((&param_244), (&param_245), (&param_246), (&param_247));
let _e601 = pfDay;
pfFill = (_e600 + (vec3<f32>(0.18f, 0.22f, 0.28f) * _e601));
let _e606 = given.uOwn[1i];
param_248 = _e606;
param_249 = vec3<f32>(0.85f, 0.9f, 0.88f);
param_250 = vec3<f32>(0.95f, 0.6f, 0.2f);
param_251 = vec3<f32>(0.75f, 0.17f, 0.06f);
let _e607 = pfWorld_f((&param_248), (&param_249), (&param_250), (&param_251));
pfCoat = _e607;
let _e610 = given.uOwn[7i];
if (_e610 != 0f) {
let _e612 = pfCoat;
let _e615 = given.uKind[1i];
let _e616 = (_e615 * _e615);
let _e618 = abs(_e610);
pfCoat = mix(_e612, (_e616 * 1.2f), vec3((0.75f * _e618)));
let _e622 = pfLamp;
let _e625 = given.uKind[3i];
let _e628 = vec3(max(_e610, 0f));
pfLamp = mix(_e622, mix(vec3<f32>(1f, 0.95f, 0.85f), (_e625 * 1.3f), _e628), vec3((0.8f * _e618)));
let _e633 = pfAir;
let _e636 = vec3(_e618);
pfAir = mix(_e633, mix(vec3<f32>(0.9f, 0.9f, 0.9f), (_e616 * 0.7f), _e628), _e636);
let _e638 = pfFill;
let _e641 = given.uKind[0i];
pfFill = mix(_e638, mix(vec3<f32>(0.5f, 0.48f, 0.45f), (_e641 * 0.14f), _e628), _e636);
}
let _e646 = p_5[0u];
let _e649 = clamp((0.5f + (_e646 * 0.5263158f)), 0f, 1f);
let _e651 = given.uTime;
let _e653 = p_5[0u];
param_252 = _e649;
let _e658 = band_f((&param_252));
let _e667 = given.uDrone;
let _e671 = p_5[1u];
let _e674 = p_5[0u];
pfSway = (((0.012f * sin(((_e651 * 0.31f) + (_e653 * 2.3f)))) + ((0.05f * _e658) * sin(((_e651 * 0.83f) + (_e649 * 13f))))) + ((0.003f * _e667) * sin((((_e651 * 5.3f) + (_e671 * 21f)) + (_e674 * 9f)))));
if _e574 {
let _e683 = p_5[0u];
let _e690 = pfSway;
pfSway = (_e690 + (max(-(_e558), 0f) * (0.8f + (0.06f * sin(((_e651 * 0.43f) + (_e683 * 3f)))))));
}
let _e692 = pfSun;
let _e693 = (_e555 - _e692);
d_4 = _e693;
let _e695 = length((_e693 * vec2<f32>(0.9f, 1.15f)));
param_253 = (((_e693 / vec2((length(_e693) + 0.02f))) * 5f) + vec2((_e651 * 0.02f)));
let _e704 = noise_f((&param_253));
param_254 = _e704;
let _e705 = pfSq_f((&param_254));
let _e708 = exp((_e695 * -1.7f));
let _e710 = d_4[0u];
pfSide = clamp((_e710 * -9f), -1f, 1f);
pfPower = (0.12f + (1.25f * _e708));
let _e716 = pfAir;
let _e730 = pfLamp;
let _e740 = pfDay;
let _e742 = p_5[1u];
let _e743 = p_5[0u];
let _e751 = (((((_e716 * ((0.04f + (1.3f * exp((_e695 * -3f)))) + (((0.2f + (0.9f * _e588)) * _e705) * _e708))) * (0.9f + (0.25f * _e592))) + ((_e730 * 0.6f) * exp(((-(_e695) * _e695) * 34f)))) * mix(vec3<f32>(1f, 0.5f, 0.36f), vec3<f32>(1f, 1f, 1f), vec3(_e708))) + (((vec3<f32>(0.26f, 0.34f, 0.42f) * _e740) * smoothstep(-0.2f, 0.6f, (_e742 + (0.3f * _e743)))) * (0.4f + (1.2f * _e705))));
let _e752 = (_e610 < 0f);
phi_5767_ = _e751;
if _e752 {
param_255 = (_e555 * 130f);
let _e757 = noise_f((&param_255));
let _e762 = max(-(_e610), 0f);
let _e767 = pfPower;
pfPower = (_e767 * (1f - (0.6f * _e762)));
phi_5767_ = mix(_e751, ((vec3<f32>(1.75f, 1.6f, 1.36f) * (0.8f + (0.2f * _e708))) * (0.97f + (0.06f * _e757))), vec3(_e762));
}
let _e770 = phi_5767_;
phi_5768_ = _e770;
if (_e610 > 0f) {
param_256 = _e555;
let _e772 = pfLights_f((&param_256));
phi_5768_ = mix(_e770, _e772, vec3(max(_e610, 0f)));
}
let _e777 = phi_5768_;
let _e780 = pfLamp;
param_257 = 0.055f;
param_258 = 0.075f;
param_259 = _e695;
let _e782 = pfOff_f((&param_257), (&param_258), (&param_259));
(*col_9) = (_e777 + (((_e780 * (1f - abs(_e610))) * _e782) * 0.9f));
phi_5769_ = 0f;
loop {
let _e787 = phi_5769_;
let _e803 = vec2<f32>((-0.7f + (1.55f * fract(((_e787 * 0.618f) + 0.33f)))), ((-0.2f + (0.56f * fract(((_e787 * 0.381f) + 0.45f)))) + (0.006f * sin(((_e651 * 0.23f) + _e787)))));
at_1 = _e803;
let _e805 = at_1[0u];
let _e809 = at_1[1u];
param_260 = vec2<f32>((0.5f + (_e805 * 0.5555556f)), (0.5f - _e809));
let _e812 = piece_f((&param_260));
pc = _e812;
let _e816 = pc[3u];
let _e821 = given.uOwn[2i];
let _e828 = pfBig_f();
param_261 = _e828;
let _e829 = pfSq_f((&param_261));
let _e830 = (((((0.026f + (0.005f * _e787)) + (0.014f * _e816)) * smoothstep(-1f, -0.2f, _e821)) * (1f + (0.5f * max(_e821, 0f)))) * _e829);
let _e831 = pfCoat;
let _e833 = pfFill;
let _e835 = pfLamp;
let _e836 = p_5[0u];
let _e837 = at_1[0u];
let _e847 = (*col_9);
let _e848 = _e812.xyz;
let _e851 = given.uEnergy;
param_262 = distance(_e555, _e803);
param_263 = _e830;
param_264 = 0.01f;
let _e856 = pfIn_f((&param_262), (&param_263), (&param_264));
(*col_9) = mix(_e847, ((mix(_e831, vec3<f32>(0.9f, 0.36f, 0.06f), vec3<f32>(0.6f, 0.6f, 0.6f)) * ((_e833 * 0.6f) + (_e835 * (0.14f + (0.6f * smoothstep(-0.8f, 1.2f, ((_e836 - _e837) / (_e830 + 0.001f)))))))) + ((_e848 * _e848) * (0.3f + _e851))), vec3((_e856 * clamp((_e830 * 80f), 0f, 1f))));
local_19 = _e821;
local_24 = _e821;
local_25 = _e821;
continue;
continuing {
let _e862 = (_e787 + 1f);
phi_5769_ = _e862;
break if !((_e862 < 6f));
}
}
let _e865 = (*col_9);
param_265 = _e865;
param_266 = _e777;
pfRanks_f((&param_265), (&param_266));
let _e866 = param_265;
(*col_9) = _e866;
let _e867 = p_5[0u];
let _e873 = p_5[0u];
let _e876 = p_5[1u];
let _e877 = (((-0.37f + (0.05f * cos(((_e867 * 2.1f) - 0.5f)))) - (0.03f * _e873)) - _e876);
let _e878 = max(_e877, 0f);
let _e879 = p_5[0u];
let _e881 = p_5[0u];
let _e889 = p_5[0u];
let _e895 = ((0.5f + (0.5f * sin(((_e879 * 41f) + (2f * sin((_e881 * 17f))))))) * (0.5f + (0.5f * sin(((_e889 * 11f) + 1f)))));
let _e896 = pfLamp;
let _e897 = pfAir;
let _e899 = d_4[0u];
param_267 = (_e899 * 2.2f);
let _e901 = pfSq_f((&param_267));
let _e908 = exp((_e878 * -24f));
let _e915 = (vec3<f32>(0.004f, 0.003f, 0.004f) + (((_e896 * _e897) * exp(-(_e901))) * (((0.8f * _e895) * _e908) + (0.5f * exp((_e878 * -60f))))));
phi_5773_ = _e915;
if _e752 {
phi_5773_ = mix(_e915, (vec3<f32>(0.875f, 0.8f, 0.68f) * (0.75f + ((0.5f * _e895) * _e908))), vec3(max(-(_e610), 0f)));
}
let _e925 = phi_5773_;
phi_5774_ = _e877;
if _e559 {
let _e928 = (_e555 - vec2<f32>(0.06f, 0f));
phi_5774_ = (_e877 - ((0.3f * max(_e558, 0f)) * dot(_e928, _e928)));
}
let _e933 = phi_5774_;
let _e934 = (*col_9);
(*col_9) = mix(_e934, _e925, vec3(smoothstep(-0.005f, 0.005f, _e933)));
let _e940 = given.uOwn[4i];
param_268 = _e940;
param_269 = 0f;
param_270 = 1f;
param_271 = 1.7f;
let _e941 = pfWorld_ff((&param_268), (&param_269), (&param_270), (&param_271));
pfComb = _e941;
let _e942 = (*col_9);
param_272 = _e942;
param_273 = vec4<f32>(-0.5f, 0f, 0.34f, 0.016f);
param_274 = 0.13f;
param_275 = 0.055f;
pfHair_f((&param_272), (&param_273), (&param_274), (&param_275));
let _e943 = param_272;
(*col_9) = _e943;
let _e944 = (*col_9);
param_276 = _e944;
param_277 = vec4<f32>(-0.08f, 0.02f, 0.17f, 0.012f);
param_278 = 0.37f;
param_279 = 0.05f;
pfHair_f((&param_276), (&param_277), (&param_278), (&param_279));
let _e945 = param_276;
(*col_9) = _e945;
let _e946 = (*col_9);
param_280 = _e946;
param_281 = vec4<f32>(0.17f, 0.02f, 0.36f, 0.016f);
param_282 = 0.71f;
param_283 = 0.055f;
pfHair_f((&param_280), (&param_281), (&param_282), (&param_283));
let _e947 = param_280;
(*col_9) = _e947;
let _e948 = (*col_9);
param_284 = _e948;
param_285 = vec4<f32>(0.62f, 0.02f, 0.12f, 0.018f);
param_286 = 0.53f;
param_287 = 0.06f;
pfHair_f((&param_284), (&param_285), (&param_286), (&param_287));
let _e949 = param_284;
(*col_9) = _e949;
g_1 = vec3<f32>(0f, 0f, 1f);
let _e951 = given.uTravel;
let _e953 = sin((_e951 * 0.16f));
let _e954 = (0.09f * _e953);
phi_5777_ = 1000f;
phi_5775_ = 0i;
phi_5783_ = 0i;
loop {
let _e956 = phi_5777_;
let _e958 = phi_5775_;
let _e960 = phi_5783_;
let _e962 = table_4[_e958];
at_2 = _e962;
if (_e958 == 3i) {
let _e967 = at_2;
let _e969 = (_e967.xy + vec2<f32>(_e954, ((_e953 * 0.045f) * _e954)));
at_2[0u] = _e969.x;
at_2[1u] = _e969.y;
}
let _e974 = at_2;
let _e978 = at_2[2u];
let _e979 = (distance(_e555, _e974.xy) / _e978);
phi_5793_ = _e956;
phi_5781_ = _e960;
if (_e979 < _e956) {
let _e981 = at_2;
g_1 = _e981;
phi_5793_ = _e979;
phi_5781_ = _e958;
}
let _e983 = phi_5793_;
let _e985 = phi_5781_;
local_20 = _e985;
local_21 = _e985;
local_22 = _e985;
local_27 = _e985;
local_23 = _e985;
local_26 = _e985;
continue;
continuing {
let _e986 = (_e958 + 1i);
let _e989 = given.uOwn[3i];
let _e990 = (_e989 > 0f);
phi_3164_ = _e990;
if _e990 {
let _e992 = local_19;
phi_3164_ = (_e992 <= 0f);
}
let _e995 = phi_3164_;
phi_5777_ = _e983;
phi_5775_ = _e986;
phi_5783_ = _e985;
break if !((_e986 < select(9i, 5i, _e995)));
}
}
let _e1000 = local_20;
let _e1001 = f32(_e1000);
let _e1003 = local_21;
let _e1004 = (_e1003 < 5i);
if _e1004 {
let _e1076 = local_27;
phi_5784_ = _e1076;
} else {
let _e1006 = local_22;
phi_5784_ = (_e1006 - 4i);
}
let _e1009 = phi_5784_;
param_288 = _e1009;
let _e1010 = g_1;
param_289 = _e1010.xy;
pfHear_f((&param_288), (&param_289));
let _e1013 = g_1[2u];
let _e1014 = pfBig_f();
let _e1016 = pfOn;
let _e1021 = local_23;
if (_e1021 == 0i) {
phi_5787_ = 1f;
} else {
if _e1004 {
let _e1024 = local_24;
phi_5786_ = smoothstep(-1f, -0.5f, _e1024);
} else {
let _e1026 = (0.1f * _e1001);
let _e1029 = local_25;
phi_5786_ = smoothstep((_e1026 - 0.5f), _e1026, _e1029);
}
let _e1032 = phi_5786_;
phi_5787_ = _e1032;
}
let _e1034 = phi_5787_;
pfR = (((_e1013 * _e1014) * (1f + (0.1f * _e1016))) * _e1034);
let _e1037 = local_26;
if (_e1037 == 3i) {
let _e1039 = g_1[2u];
phi_5790_ = (_e954 / _e1039);
} else {
phi_5790_ = 0f;
}
let _e1042 = phi_5790_;
pfRoll = _e1042;
let _e1043 = g_1;
let _e1044 = _e1043.xy;
pfQ = ((_e555 - _e1044) - vec2((0.004f * sin(((_e651 * 0.37f) + (_e1001 * 2f))))));
let _e1053 = pfSun;
let _e1054 = (_e1053 - _e1044);
pfL = normalize(vec3<f32>(_e1054.x, _e1054.y, -0.28f));
return;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_290: vec3<f32>;
var param_291: vec3<f32>;
var param_292: vec3<f32>;
var at_3: vec2<f32>;
var param_293: vec2<f32>;
var param_294: vec3<f32>;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: vec3<f32>;
var phi_5826_: vec3<f32>;
var phi_5049_: bool;
var phi_5829_: vec3<f32>;
var phi_5830_: vec3<f32>;
let _e496 = (*p_6);
pfP = _e496;
let _e498 = given.uCue;
let _e500 = given.uEnergy;
pfDay = (_e498 * (0.6f + (0.4f * _e500)));
let _e505 = given.uVar;
let _e506 = (_e505 < 0.5f);
if _e506 {
param_290 = vec3<f32>(0f, 0f, 0f);
pfInCoat_f((&param_290));
let _e507 = param_290;
phi_5826_ = _e507;
} else {
param_291 = vec3<f32>(0f, 0f, 0f);
pfInFlower_f((&param_291));
let _e508 = param_291;
phi_5826_ = _e508;
}
let _e510 = phi_5826_;
param_292 = _e510;
pfGrain_f((&param_292));
let _e511 = param_292;
at_3 = select(vec2<f32>(-0.67f, 0.32f), vec2<f32>(0.62f, -0.23f), vec2(_e506));
let _e516 = given.uOwn[5i];
if (_e516 < 0f) {
let _e521 = at_3[0u];
at_3[0u] = (_e521 * (1f + (0.7f * _e516)));
}
let _e523 = pfP;
let _e524 = at_3;
param_293 = (_e523 - _e524);
let _e526 = pfPuff_f((&param_293));
let _e529 = given.uOwn[7i];
let _e534 = given.uOwn[6i];
let _e538 = max(max(-(_e529), 0f), (_e505 * max(-(_e534), 0f)));
let _e539 = pfLamp;
let _e543 = given.uKind[4i];
let _e544 = (_e543 * _e543);
let _e553 = (_e511 + (((((_e539 * 0.4f) + (_e544 * 0.8f)) * (1f + (0.5f * _e505))) * _e526) * (1f - _e538)));
let _e554 = (_e529 < 0f);
phi_5049_ = _e554;
if !(_e554) {
phi_5049_ = (_e534 < 0f);
}
let _e558 = phi_5049_;
phi_5829_ = _e553;
if _e558 {
let _e562 = given.uHits;
let _e564 = pfP;
let _e565 = at_3;
let _e567 = pfP;
let _e569 = dot((_e564 - _e565), (_e567 - _e565));
phi_5829_ = mix(_e553, (_e544 * 0.5f), vec3((_e538 * clamp(((_e526 * 1.3f) + ((0.6f * _e562) * exp((_e569 * -18f)))), 0f, 1f))));
}
let _e580 = phi_5829_;
phi_5830_ = _e580;
if _e506 {
param_294 = _e580;
pfBefore_f((&param_294));
let _e581 = param_294;
phi_5830_ = _e581;
}
let _e583 = phi_5830_;
let _e584 = pfLamp;
let _e586 = pfP;
param_295 = _e586;
param_296 = 12f;
let _e587 = pfDust_f((&param_295), (&param_296));
param_297 = (_e583 + (((_e584 * vec3<f32>(0.4f, 0.3f, 0.13f)) * _e587) * (1f + _e505)));
let _e592 = screenOf_f((&param_297));
return _e592;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_298: f32;
var phi_5831_: f32;
let _e490 = given.uStand[0u];
param_298 = _e490;
let _e491 = rot_f((&param_298));
let _e492 = (*p_7);
(*p_7) = (_e491 * _e492);
let _e496 = given.uBend[0u];
if (_e496 > 1.5f) {
let _e498 = (6.2831855f / _e496);
let _e499 = (*p_7);
let _e500 = length(_e499);
if (_e500 > 0.00001f) {
let _e503 = (*p_7)[1u];
let _e505 = (*p_7)[0u];
phi_5831_ = atan2(_e503, _e505);
} else {
phi_5831_ = 0f;
}
let _e508 = phi_5831_;
let _e515 = abs(((_e508 - (floor((_e508 / _e498)) * _e498)) - (3.1415927f / _e496)));
(*p_7) = (vec2<f32>(cos(_e515), sin(_e515)) * _e500);
}
let _e522 = given.uBend[1u];
let _e524 = (*p_7);
let _e525 = (*p_7);
let _e530 = (*p_7);
(*p_7) = (_e530 * max(0.2f, (1f + ((0.55f * _e522) * dot(_e524, _e525)))));
let _e534 = given.uBend[2u];
let _e537 = (*p_7)[1u];
let _e540 = given.uTime;
let _e544 = (*p_7)[1u];
let _e552 = (*p_7)[0u];
let _e557 = (*p_7)[0u];
let _e566 = (*p_7);
(*p_7) = (_e566 + (vec2<f32>((sin(((_e537 * 9f) + (_e540 * 0.53f))) + (0.6f * sin(((_e544 * 21f) - (_e540 * 0.71f))))), (sin(((_e552 * 8f) - (_e540 * 0.47f))) + (0.6f * sin(((_e557 * 19f) + (_e540 * 0.67f)))))) * (0.02f * _e534)));
let _e568 = (*p_7);
let _e571 = given.uStand[3u];
let _e575 = given.uStand;
return ((_e568 / vec2(_e571)) + _e575.yz);
}
fn main_1() {
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var param_301: vec3<f32>;
var param_302: vec2<f32>;
var param_303: vec3<f32>;
var param_304: f32;
var param_305: vec3<f32>;
var param_306: vec2<f32>;
var phi_5691_: vec2<f32>;
var phi_5692_: vec3<f32>;
let _e495 = gl_FragCoord_1[0u];
let _e498 = given.uRes[1u];
let _e500 = gl_FragCoord_1[1u];
let _e502 = gl_FragCoord_1;
let _e507 = vec4<f32>(_e495, (_e498 - _e500), _e502.z, _e502.w).xy;
let _e509 = given.uRes;
let _e513 = ((_e507 - (_e509 * 0.5f)) / vec2(_e498));
let _e515 = given.uSize;
let _e518 = (_e513 / vec2((0.5f + _e515)));
let _e520 = given.uWorld;
let _e521 = (_e520 > 0.5f);
phi_5691_ = _e518;
if _e521 {
param_299 = _e518;
let _e522 = worldStand_f((&param_299));
phi_5691_ = _e522;
}
let _e524 = phi_5691_;
param_300 = _e524;
let _e525 = render_f((&param_300));
let _e526 = max(_e525, vec3<f32>(0f, 0f, 0f));
phi_5692_ = _e526;
if _e521 {
param_301 = _e526;
param_302 = _e513;
let _e527 = worldColour_f((&param_301), (&param_302));
phi_5692_ = _e527;
}
let _e529 = phi_5692_;
param_303 = _e529;
let _e531 = given.uHue;
param_304 = _e531;
let _e532 = hueShift_f((&param_303), (&param_304));
param_305 = _e532;
let _e533 = grade_f((&param_305));
let _e535 = given.uTime;
param_306 = (_e507 + vec2((fract(_e535) * 91.7f)));
let _e540 = hash21_f((&param_306));
let _e545 = clamp((_e533 + vec3(((_e540 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e545.x, _e545.y, _e545.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
